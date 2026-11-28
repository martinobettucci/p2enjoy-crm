#!/usr/bin/env bash
# @verifies INC-375 (docs/BACKLOG.md « Correctif — INC-375 ») — décision 1011 : en développement, aucun service ne redémarre de lui-même ;
#           la production et la cellule Spark gardent leur politique de redémarrage
# @verifies docs/SPEC-test-harness.md §3.21 ; docs/INCONSISTENCY_REPORT.md INC-375 ; docs/JOURNAL.md décisions 1011 et 1012
# @verifies docs/DAT.md §13 (après un redémarrage de la machine, relancer ./runDev.sh), README.md
#
# Rejoue, SANS PILE, ce que la décision 1011 exige : la configuration RÉSOLUE (`docker compose … config`) — la seule qui dit ce que Docker fera
# au démarrage de la machine — porte `restart: "no"` pour CHAQUE service de développement ; celle de la production (base + prod) et de la cellule
# Spark (base + prod + spark) est égale à sa carte de référence ci-dessous. Un changement de politique de production est un geste délibéré : il met
# la carte à jour dans le même commit.
#
# Les cartes sont résolues avec `.env.example` (aucun secret, déterministe) : le harnais ne dépend d'aucun `.env` ni d'aucun conteneur.
#
# Usage : scripts/verify-restart.sh
#   RESTART_SURCOUCHE_DEV=<fichier>  remplace docker-compose.dev.yml : pour l'éprouver sur une surcouche donnée
#   RESTART_RACINE=<dossier>         la racine du dépôt à lire : pour jouer le harnais depuis une copie de travail
set -euo pipefail
cd "${RESTART_RACINE:-$(dirname "$0")/..}"

SURCOUCHE_DEV=${RESTART_SURCOUCHE_DEV:-docker-compose.dev.yml}
ENV_EXEMPLE=.env.example

# Les cartes de référence (docs/SPEC-test-harness.md §3.21). « service=politique », triées.
CARTE_PROD="caddy=always
db=always
functions=always
kong=always
mail-sync=always
migrations-runner=no
realtime=always
rest=always
storage=always"
CARTE_SPARK="caddy=always
clamav=always
db=always
functions=always
kong=always
mail-sync=always
migrations-runner=no
minio=always
minio-createbucket=no
realtime=always
rest=always
storage=always"

checks=0
failures=0
ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n\033[1m%s\033[0m\n' "$1"; }

TRAVAIL=$(mktemp -d)
trap 'rm -rf "$TRAVAIL"' EXIT

# La politique RÉSOLUE de chaque service : « service=politique », triée ; « absente » quand Compose n'en pose aucune.
politiques() { # fichiers de composition…
	local args=() f
	for f in "$@"; do args+=(-f "$f"); done
	docker compose --project-directory . --env-file "$ENV_EXEMPLE" "${args[@]}" config --format json \
		| python3 -c "
import json, sys
for nom, service in sorted(json.load(sys.stdin)['services'].items()):
    print(nom + '=' + str(service.get('restart', 'absente')))"
}

# Les services de développement qui ne portent PAS « no ».
fautifs_dev() { # surcouche
	politiques docker-compose.yml "$1" | grep -v '=no$' || true
}

titre "1. En développement, aucun service ne redémarre de lui-même (décision 1011)"
if [ ! -f "$SURCOUCHE_DEV" ]; then
	fail "la surcouche de développement « $SURCOUCHE_DEV » est introuvable"
else
	total=$(politiques docker-compose.yml "$SURCOUCHE_DEV" | wc -l | tr -d ' ')
	fautifs=$(fautifs_dev "$SURCOUCHE_DEV")
	if [ "$total" -eq 0 ]; then
		fail "aucun service résolu en développement : le contrôle ne mesure rien"
	elif [ -z "$fautifs" ]; then
		ok "les $total services de développement portent tous restart: \"no\""
	else
		fail "$(printf '%s\n' "$fautifs" | wc -l | tr -d ' ') service(s) de développement sur $total redémarrent d'eux-mêmes :"
		printf '%s\n' "$fautifs" | sed 's/^/        /'
	fi
fi

titre "2. La production et la cellule Spark gardent leur politique (cartes de référence)"
prod=$(politiques docker-compose.yml docker-compose.prod.yml)
if [ "$prod" = "$CARTE_PROD" ]; then
	ok "production (base + prod) : $(printf '%s\n' "$prod" | wc -l | tr -d ' ') services, politique inchangée"
else
	fail "la politique de production a changé ; écart (< référence, > résolu) :"
	diff <(printf '%s\n' "$CARTE_PROD") <(printf '%s\n' "$prod") | sed 's/^/        /' || true
fi
spark=$(politiques docker-compose.yml docker-compose.prod.yml docker-compose.spark.yml)
if [ "$spark" = "$CARTE_SPARK" ]; then
	ok "cellule Spark (base + prod + spark) : $(printf '%s\n' "$spark" | wc -l | tr -d ' ') services, politique inchangée"
else
	fail "la politique de la cellule Spark a changé ; écart (< référence, > résolu) :"
	diff <(printf '%s\n' "$CARTE_SPARK") <(printf '%s\n' "$spark") | sed 's/^/        /' || true
fi

titre "3. Non-complaisance : le contrôle échoue quand la surcouche se dégrade"
# Deux mutations d'une copie de la surcouche : un service qui perd sa politique (il prendrait celle du fichier de base), un autre qui la change.
if [ -f "$SURCOUCHE_DEV" ] && [ -z "$(fautifs_dev "$SURCOUCHE_DEV")" ]; then
	python3 - "$SURCOUCHE_DEV" "$TRAVAIL" <<'PY'
import re, sys
source, dossier = sys.argv[1], sys.argv[2]
t = open(source, encoding='utf-8').read()
def retirer(nom):
    # supprime la politique du service `nom`
    return re.sub(r'(?ms)(^  %s:\n(?:(?!^  [a-z]).*?\n)*?)    restart: "no"\n' % re.escape(nom), r'\1', t, count=1)
def changer(nom):
    return re.sub(r'(?ms)(^  %s:\n(?:(?!^  [a-z]).*?\n)*?)    restart: "no"\n' % re.escape(nom), r'\1    restart: unless-stopped\n', t, count=1)
open(dossier + '/sans-politique.yml', 'w', encoding='utf-8').write(retirer('kong'))
open(dossier + '/politique-changee.yml', 'w', encoding='utf-8').write(changer('storage'))
PY
	for cas in "sans-politique:kong" "politique-changee:storage"; do
		fichier="$TRAVAIL/${cas%%:*}.yml"; service="${cas##*:}"
		if fautifs_dev "$fichier" | grep -q "^$service="; then
			ok "surcouche mutée (${cas%%:*}) : « $service » est nommé fautif"
		else
			fail "surcouche mutée (${cas%%:*}) : le contrôle ne voit pas « $service » — il ne prouverait rien"
		fi
	done
else
	fail "la non-complaisance n'est éprouvée que sur une surcouche verte : corrigez d'abord la section 1"
fi

titre "4. La consigne est écrite : après un redémarrage de la machine, relancer ./runDev.sh"
grep -q 'redémarrage de la machine' README.md && grep -q 'runDev.sh' README.md \
	&& ok "README.md dit de relancer ./runDev.sh après un redémarrage de la machine" || fail "README.md ne dit pas de relancer ./runDev.sh après un redémarrage de la machine"
grep -q 'redémarrage de la machine' docs/DAT.md \
	&& ok "docs/DAT.md le dit aussi" || fail "docs/DAT.md ne dit pas de relancer ./runDev.sh après un redémarrage de la machine"

echo
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%s contrôles, aucune anomalie.\033[0m\n' "$checks"
else
	printf '\033[31m%s contrôles, %s en échec.\033[0m\n' "$checks" "$failures"
	exit 1
fi
