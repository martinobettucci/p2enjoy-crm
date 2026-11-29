#!/usr/bin/env bash
# @spec CRM-002 (docs/BACKLOG.md) — réinitialisation des données de développement
# @spec CRM-015 (docs/BACKLOG.md) — CA facultative validée avant toute destruction
# @spec docs/JOURNAL.md décision 16 (gardes de profil et confirmation explicite)
# @spec docs/JOURNAL.md décision 99 (contrôle des ports avant destruction), décision 101
#       (destruction du cluster par conteneur jetable, points de montage de l'hôte)
# @spec CLAUDE.md §9 (opérations destructives) ; docs/DAT.md §3.8 (contraintes d'exécution de
#       l'hôte), §11 (données de développement)
# @spec README.md §5 (commandes principales), §11 (limites connues)
#
# Détruit la base locale et les volumes de la pile de développement, puis la redémarre : les
# migrations de `supabase/migrations/` sont rejouées à blanc par le conteneur
# `migrations-runner`, et le seed est appliqué s'il existe.
#
# OPÉRATION DESTRUCTIVE. Elle est bornée par deux gardes :
#   * elle refuse tout fichier d'environnement de profil autre que `dev` ;
#   * elle exige une confirmation, explicite (`--yes`) hors terminal interactif.
#
# Usage :
#   ./resetMe.sh          demande confirmation, puis réinitialise
#   ./resetMe.sh --yes    réinitialise sans demander (scripts, intégration continue)
#   ./resetMe.sh --help

set -euo pipefail

# shellcheck source=scripts/lib/env.sh
source "$(dirname "${BASH_SOURCE[0]}")/scripts/lib/env.sh"
# shellcheck source=scripts/lib/emplacement.sh
source "$REPO_ROOT/scripts/lib/emplacement.sh"

ASSUME_YES=false

usage() { print_header_help "${BASH_SOURCE[0]}"; }

while [ $# -gt 0 ]; do
	case "$1" in
		--yes|-y)  ASSUME_YES=true ;;
		--help|-h) usage; exit 0 ;;
		*)         die "option inconnue « $1 ». Voir ./resetMe.sh --help." ;;
	esac
	shift
done

# --- Gardes ------------------------------------------------------------------------------------

git_hooks_ensure

[ -f "$ENV_FILE" ] || die "fichier d'environnement $ENV_FILE absent : rien à réinitialiser. Lancez ./runDev.sh."

env_validate
# Garde principale : jamais sur un environnement qui n'est pas de développement.
env_require_profile dev
env_require_dev_ca_file NPM_CA_FILE
env_require_dev_ca_file PIP_CA_FILE
env_require_dev_inbound_domain
env_require_dev_valeurs_exigees

DB_DATA="$REPO_ROOT/supabase/docker/volumes/db/data"

say "Réinitialisation de l'environnement de développement"
info "Seront détruits :"
info "  · le cluster PostgreSQL local ($DB_DATA)"
info "  · les volumes Docker de la pile, dont les objets déposés dans MinIO"
info "Seront conservés : le dépôt, $(basename "$ENV_FILE"), et les migrations versionnées."

if [ "$ASSUME_YES" != true ]; then
	if [ ! -t 0 ]; then
		die "confirmation impossible hors terminal interactif. Relancez avec --yes si c'est bien
        l'effacement des données de développement qui est voulu."
	fi
	printf '\nTaper « oui » pour confirmer : '
	read -r answer
	[ "$answer" = "oui" ] || die "réinitialisation abandonnée. Rien n'a été détruit."
fi

require_docker
# @spec CRM-115 (docs/BACKLOG.md) tranche T4 — docs/SPEC-pile-par-session.md §4.2 : la réinitialisation repart dans
# l'emplacement de ce checkout, pris au registre comme au lancement ; elle ne détruit que la pile de ce projet.
EMPLACEMENT=$(emplacement_attribuer "$REPO_ROOT" "$ENV_FILE") || die "aucun emplacement de pile libre sur ce poste (scripts/sessions.sh liste)."
emplacement_ecrire_env "$EMPLACEMENT" "$ENV_FILE"
info "Emplacement $EMPLACEMENT — projet $(env_get "$ENV_FILE" COMPOSE_PROJECT_NAME)."
# Le contrôle des ports a lieu avant la destruction : rien ne serait plus fâcheux que d'effacer
# les données locales pour buter ensuite sur un port tenu par un autre projet.
require_free_ports compose_dev

# --- Destruction -------------------------------------------------------------------------------

say "Arrêt de la pile et destruction des volumes"
compose_dev down -v --remove-orphans

if [ -d "$DB_DATA" ]; then
	info "Suppression de $DB_DATA"
	# PostgreSQL crée son cluster sous son propre compte, et referme le répertoire en 0750 : sur
	# un hôte où le compte courant n'est pas celui du conteneur — le cas dès que le démon Docker
	# ne tourne pas en `userns-remap` —, `rm` ne peut même pas y descendre. La destruction est
	# donc confiée à un conteneur jetable, qui a les droits que l'hôte n'a pas. Aucun `sudo`
	# n'est demandé, et Docker est déjà un prérequis de ce script.
	if ! rm -rf "$DB_DATA" 2>/dev/null; then
		# L'image est celle du service `db`, lue dans l'assemblage : elle est déjà présente
		# localement, et le dépôt n'a pas à nommer une seconde fois une version épinglée.
		DB_IMAGE=$(compose_dev config 2>/dev/null | awk '
			/^  [a-z0-9_-]+:$/ { service = $1; sub(":", "", service) }
			service == "db" && $1 == "image:" { print $2; exit }')
		[ -n "$DB_IMAGE" ] || die "image du service db introuvable : supprimez $DB_DATA à la main."
		docker run --rm \
			-v "$(dirname "$DB_DATA"):/cible" \
			--entrypoint /bin/sh \
			"$DB_IMAGE" \
			-c "rm -rf /cible/$(basename "$DB_DATA")" \
			|| die "suppression de $DB_DATA impossible, même par conteneur."
	fi
	[ -d "$DB_DATA" ] && die "suppression de $DB_DATA sans effet : le cluster est toujours là."
fi

# --- Reconstruction ----------------------------------------------------------------------------

say "Redémarrage à froid"
ensure_host_mountpoints
compose_dev up -d --wait
info "Migrations rejouées par le conteneur migrations-runner (APPLY_MIGRATIONS=$(env_get "$ENV_FILE" APPLY_MIGRATIONS))."

# --- Seed --------------------------------------------------------------------------------------

SEED_DIR="$REPO_ROOT/supabase/seed"
# INC-379 : ./resetMe.sh EST la réparation d'une reconstruction inachevée ; son seed (garde « seed ») ne doit pas être refusé par le témoin qu'il va retirer.
export P2ENJOY_REPARATION_EN_COURS=1
if [ -x "$SEED_DIR/apply-seed.sh" ]; then
	say "Application du seed"
	P2ENJOY_ENV_FILE="$ENV_FILE" "$SEED_DIR/apply-seed.sh"
else
	echo
	warn "Seed non appliqué : $SEED_DIR/apply-seed.sh n'existe pas encore."
	warn "Le seed est l'objet de l'unité CRM-005 (docs/BACKLOG.md). La base repart donc vide,"
	warn "avec le seul schéma produit par les migrations."
fi

# INC-278 : le jour du seed qui vient de s'appliquer (le seed du jour de `campagne.sh seed-du-jour`).
[ -x "$SEED_DIR/apply-seed.sh" ] && "$REPO_ROOT/scripts/lib/campagne.sh" seed-jour-enregistrer
# INC-379 : la base vient d'être reconstruite et seedée de bout en bout — le témoin d'une reconstruction inachevée, s'il y en avait un, n'a plus d'objet.
"$REPO_ROOT/scripts/lib/campagne.sh" temoin-retirer

echo
say "Environnement réinitialisé"
info "Vérifier la pile : scripts/verify-stack.sh"
