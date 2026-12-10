#!/usr/bin/env bash
# @verifies INC-403 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — `scripts/lib/restauration-vivante.sh` : capturer la définition VIVANTE d'un objet de base, la dégrader, la rendre — et la rendre IDENTIQUE, y compris après un arrêt forcé
# @verifies docs/SPEC-test-harness.md §3.35 (preuves 1 et 2) ; docs/JOURNAL.md décisions 1161 et 1162 ; CLAUDE.md §9 (vérifier la cible avant d'altérer), §18 (ne pas masquer une erreur)
#
# Rejoue les preuves de la bibliothèque `restauration-vivante.sh` SUR LA BASE RÉELLE (la pile doit tourner, sous le verrou de campagne) :
#
#   1. la capture est IDEMPOTENTE — recapturer un objet intact rend le même SQL — pour les quatre genres d'objet : fonction, politique, déclencheur, droits de table ;
#   2. ROUGE D'ABORD : l'ANCIENNE méthode — rejouer le texte de la migration d'ORIGINE d'une fonction redéfinie depuis — rend une définition DIFFÉRENTE de la vivante ; c'est le défaut d'`INC-403` ;
#   3. la NOUVELLE méthode — capturer, dégrader la capture, rendre la capture — rend l'objet IDENTIQUE, pour chaque genre ;
#   4. une substitution dont le motif est absent de la définition vivante est REFUSÉE (rien n'est dégradé à l'aveugle) ;
#   5. un arrêt FORCÉ (TERM) entre la dégradation et la restauration laisse la base IDENTIQUE, par le `trap` de secours.
#
# Le harnais ALTÈRE brièvement des objets de la base de développement (puis les rend, et le constate) : il refuse de tourner hors du verrou de campagne (`campagne_garde`).
#
# Usage :
#   scripts/lib/campagne.sh ouvrir -- scripts/verify-restauration-vivante.sh

set -euo pipefail

cd "$(dirname "$0")/.."

# shellcheck source=scripts/lib/campagne.sh
source scripts/lib/campagne.sh
campagne_garde verify-restauration-vivante || exit $?
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
DB_CONTAINER=$(conteneur db)
TRAVAIL=$(mktemp -d)
# shellcheck source=scripts/lib/restauration-vivante.sh
source scripts/lib/restauration-vivante.sh

controles=0
anomalies=0
ok()   { controles=$((controles + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { controles=$((controles + 1)); anomalies=$((anomalies + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n%s\n' "$1"; }

# Les objets éprouvés — chacun redéfini ou riche d'une clause que la migration d'origine n'a pas (les préférences de notification : `0067`, redéfinie par la `0188`, la `0190`, la `0191`).
FONCTION='fonction:public.set_notification_preference(text,boolean)'
POLITIQUE='politique:public.notifications:notifications_lecture'
DECLENCHEUR='declencheur:public.notification_preferences:preferences_notifications_avant_ecriture'
DROITS='droits-table:public.notification_preferences'
OBJETS=("$FONCTION" "$POLITIQUE" "$DECLENCHEUR" "$DROITS")

# Ce qui est dégradé en secours si ce harnais est tué : la capture de CHAQUE épreuve, rendue par le `trap`.
CAPTURE_EN_COURS=""
nettoyer() {
	local statut=$?
	trap - EXIT
	set +e
	if [ -n "$CAPTURE_EN_COURS" ] && [ -f "$CAPTURE_EN_COURS" ]; then
		rendre_vivant "$CAPTURE_EN_COURS" && printf 'restauration de secours : la capture a été rendue.\n' >&2
	fi
	rm -rf -- "$TRAVAIL"
	exit "$statut"
}
trap nettoyer EXIT

printf '\033[1mPreuves d'"'"'INC-403 — restaurer la définition vivante\033[0m\n'

titre "1. La capture est idempotente, pour les quatre genres d'objet"
if [ "$(docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" 2>/dev/null || true)" != running ]; then
	echo "ERREUR : conteneur $DB_CONTAINER absent ou arrêté. Lancez ./runDev.sh." >&2
	exit 1
fi
for objet in "${OBJETS[@]}"; do
	capturer_vivant "$TRAVAIL/une.sql" "$objet" || { fail "$objet : la capture échoue"; continue; }
	if vivant_identique "$TRAVAIL/une.sql" "$objet"; then
		ok "$objet : recapturé, le SQL est IDENTIQUE"
	else
		fail "$objet : la recapture d'un objet intact rend un autre SQL"
	fi
done

titre "2. ROUGE D'ABORD — l'ancienne méthode, le rejeu de la migration d'origine, rend une définition DIFFÉRENTE"
ORIGINE=supabase/migrations/0067_preferences_notifications.sql
# LE REJEU D'ORIGINE EST JOUÉ DANS UNE TRANSACTION QU'ON ANNULE. La première rédaction le jouait pour de bon et ne rendait que la FONCTION : la `0067` remet aussi `notification_preferences_type_check` à `['mention']` et `notifications_lecture` à sa forme
# d'avant la `0188` — et ce harnais a laissé la base ainsi faussée (relevé au rejeu des suites de préférences : pgTAP et API rouges au départ). Ce qu'il montre est la définition que le rejeu AURAIT installée ; il n'installe rien.
EMPREINTE_FONCTION="select md5(pg_get_functiondef('public.set_notification_preference(text,boolean)'::regprocedure));"
EMPREINTE_CONTRAINTE="select md5(pg_get_constraintdef(oid)) from pg_constraint where conname = 'notification_preferences_type_check';"
avant_fonction=$(docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 -c "$EMPREINTE_FONCTION")
avant_contrainte=$(docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 -c "$EMPREINTE_CONTRAINTE")
if [ -f scripts/lib/rejeu_renomme.py ]; then
	rejeu=$(python3 scripts/lib/rejeu_renomme.py "$ORIGINE")
else
	rejeu=$(cat "$ORIGINE")
fi
pendant=$(printf 'begin;\n%s\n%s\n%s\nrollback;\n' "$rejeu" "$EMPREINTE_FONCTION" "$EMPREINTE_CONTRAINTE" \
	| docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 2>/dev/null | tail -n 2)
fonction_rejouee=$(printf '%s\n' "$pendant" | sed -n 1p)
contrainte_rejouee=$(printf '%s\n' "$pendant" | sed -n 2p)
if [ -n "$fonction_rejouee" ] && [ "$fonction_rejouee" != "$avant_fonction" ]; then
	ok "le rejeu de la migration d'origine (0067) installerait une fonction DIFFÉRENTE de la vivante : le défaut d'INC-403, mesuré"
else
	fail "le rejeu de la migration d'origine (0067) aurait laissé la fonction IDENTIQUE à la vivante (« ${fonction_rejouee:-aucune empreinte} ») — la méthode ancienne ne montre plus son défaut"
fi
if [ -n "$contrainte_rejouee" ] && [ "$contrainte_rejouee" != "$avant_contrainte" ]; then
	ok "et la contrainte de la préférence : le rejeu d'origine lui ferait perdre « mail_transfer » — un second objet que la restauration par capture de la fonction seule n'aurait pas rendu"
else
	fail "le rejeu de la migration d'origine aurait laissé la contrainte IDENTIQUE — le second défaut n'est plus montré"
fi
# LA BASE N'A PAS BOUGÉ : la transaction est annulée.
if [ "$(docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -c "$EMPREINTE_FONCTION")" = "$avant_fonction" ] \
	&& [ "$(docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -c "$EMPREINTE_CONTRAINTE")" = "$avant_contrainte" ]; then
	ok "la transaction est annulée : la fonction ET la contrainte sont exactement celles d'avant — le harnais n'installe rien"
else
	fail "la base a CHANGÉ pendant la démonstration — le rejeu d'origine n'a pas été annulé"
fi

titre "3. La nouvelle méthode — dégrader la CAPTURE, rendre la capture — rend l'objet identique, pour chaque genre"
epreuve() {
	local objet=$1 avant=$2 apres=$3 libelle=$4
	capturer_vivant "$TRAVAIL/epreuve.sql" "$objet" || { fail "$libelle : capture impossible"; return; }
	CAPTURE_EN_COURS="$TRAVAIL/epreuve.sql"
	if ! degrader_vivant "$TRAVAIL/epreuve.sql" "$avant" "$apres"; then
		fail "$libelle : la dégradation de la définition vivante est IMPOSSIBLE (motif absent, ambigu, ou refusé par la base)"
		CAPTURE_EN_COURS=""
		return
	fi
	if vivant_identique "$TRAVAIL/epreuve.sql" "$objet"; then
		fail "$libelle : la dégradation n'a RIEN changé — l'épreuve serait complaisante"
	else
		ok "$libelle : la base est DÉGRADÉE (la définition vivante a changé)"
	fi
	rendre_vivant "$TRAVAIL/epreuve.sql"
	if vivant_identique "$TRAVAIL/epreuve.sql" "$objet"; then
		ok "$libelle : rendue, IDENTIQUE à la capture"
	else
		fail "$libelle : rendue, mais DIFFÉRENTE de la capture"
	fi
	CAPTURE_EN_COURS=""
}
epreuve "$POLITIQUE" '  using (' '  using (false and ' "la politique notifications_lecture (using rendu toujours faux)"
epreuve "$DECLENCHEUR" 'BEFORE INSERT OR UPDATE' 'BEFORE INSERT' "le déclencheur d'écriture d'une préférence (retiré à l'UPDATE)"
epreuve "$DROITS" 'grant SELECT on table notification_preferences to anon;' $'grant SELECT on table notification_preferences to anon;\ngrant INSERT on table notification_preferences to anon;' "les droits de notification_preferences (INSERT accordé à anon)"
# `pg_get_functiondef` écrit les attributs en majuscules, un par ligne : la dégradation RETIRE `SECURITY DEFINER` (la fonction répondrait alors pour l'appelant, non pour son propriétaire).
epreuve "$FONCTION" $' SECURITY DEFINER\n' '' "la fonction set_notification_preference (SECURITY DEFINER retiré)"

titre "4. Un motif absent de la définition vivante est REFUSÉ"
capturer_vivant "$TRAVAIL/refus.sql" "$POLITIQUE"
if degrader_vivant "$TRAVAIL/refus.sql" 'ce motif ne figure nulle part' 'x' 2>/dev/null; then
	fail "une substitution sans motif a été acceptée — une dégradation aveugle laisserait le produit intact"
else
	ok "une substitution dont le motif est absent est refusée : rien n'est dégradé à l'aveugle"
fi
if vivant_identique "$TRAVAIL/refus.sql" "$POLITIQUE"; then
	ok "et la base est restée IDENTIQUE"
else
	fail "la base a changé alors que la substitution a été refusée"
fi

titre "5. Un arrêt FORCÉ entre la dégradation et la restauration laisse la base identique"
capturer_vivant "$TRAVAIL/tue.sql" "$POLITIQUE"
# Un processus fils dégrade la politique, pose son `trap` de secours, puis reçoit TERM de lui-même avant d'avoir restauré.
bash -c '
	set -uo pipefail
	DB_CONTAINER=$1; TRAVAIL=$2; CAPTURE=$3
	source scripts/lib/restauration-vivante.sh
	trap '"'"'rendre_vivant "$CAPTURE"'"'"' EXIT
	degrader_vivant "$CAPTURE" "  using (" "  using (false and " || exit 3
	kill -TERM $$
	sleep 5
' _ "$DB_CONTAINER" "$TRAVAIL" "$TRAVAIL/tue.sql" >/dev/null 2>&1 || true
if vivant_identique "$TRAVAIL/tue.sql" "$POLITIQUE"; then
	ok "tué entre la dégradation et la restauration : le trap de secours a rendu la politique IDENTIQUE"
else
	fail "tué entre la dégradation et la restauration : la politique est restée dégradée"
	rendre_vivant "$TRAVAIL/tue.sql"
fi

echo
if [ "$anomalies" -eq 0 ]; then
	printf '\033[32m%d contrôles, aucune anomalie.\033[0m\n' "$controles"
	exit 0
fi
printf '\033[31m%d contrôles, %d anomalie(s).\033[0m\n' "$controles" "$anomalies" >&2
exit 1
