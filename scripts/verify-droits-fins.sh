#!/usr/bin/env bash
# @verifies CRM-012 (docs/BACKLOG.md) — Definition of Done des droits fins par track et channel
# @verifies docs/SPEC-permissions-rls.md §2.2 (matrice), §3.3 (fonctions can_*), §3.4 (appui),
#           §3.5 (une politique ne relit pas sa table), §4.1 (politiques), §4.2 (contrat d'API),
#           §7 (preuves de refus n° 3, 4 et 11)
# @verifies docs/SPEC-seed.md §2.11 (droits fins seedés)
# @verifies docs/SCHEMA.md §1, §9 ; docs/PROD_MIGRATIONS.md §3
# @verifies docs/JOURNAL.md décisions 103 à 108
# @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §13 — tranche T4 : jetons par la vraie
#           connexion LeLabs et l'échangeur de session, plus par GoTrue
# @verifies docs/BACKLOG.md « Correctifs arbitrés », INC-250 ; docs/JOURNAL.md décisions 592 et 594 —
#           le §2 rejoue la chaîne 0010 → 0034 → 0063 ; docs/SPEC-test-harness.md §3.5
# @verifies CRM-111 (docs/BACKLOG.md) — tranche T1 ter.4, INC-304 (décision 701) : la sortie de chaque sous-harnais de
#           la section 8 est gardée, et sa fin est citée sur un échec
#
# @verifies INC-387 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — la section 9 ne rejoue que les specs de l'unité par défaut (`--suites-completes` pour l'entier), et garde la sortie
#           d'une suite en échec (docs/SPEC-test-harness.md §3.27 (b) ; docs/JOURNAL.md décision 1081)
#
# Rejoue les preuves exigées par la Definition of Done de `CRM-012` :
#
#   1. la suite pgTAP `supabase/tests/0011_droits_fins.test.sql` est verte ;
#   2. la migration est **rejouable et convergente** : réappliquée sur une base déjà migrée, elle
#      réussit ; suivie des migrations qui en ont depuis repris l'autorité — `0034`, `0063` —, elle
#      rend l'empreinte à l'octet près (INC-250) ; une politique retirée est réparée ;
#   3. le seed est convergent : rejoué, il laisse exactement quatre droits fins ;
#   4. la matrice est mesurée **contre l'API**, avec les jetons réels des trois profils seedés ;
#   5. les scénarios d'API, d'interface, les tests unitaires et le build sont verts ;
#   6. le harnais est **non complaisant** : chaque affaiblissement volontaire du produit le fait
#      échouer, et la restauration est **constatée**, pas supposée.
#
# ---------------------------------------------------------------------------------------------
# Ce que ce harnais ne prouve pas, et le dit.
# ---------------------------------------------------------------------------------------------
# Il ne prouve rien d'un écran : la webapp n'a aucun parcours de connexion (INC-021), son client
# est anonyme, et aucune donnée métier ne peut lui apparaître. Un droit fin est par nature invisible
# à un appelant anonyme — il n'a déjà aucun accès. C'est une limite du **produit**, nommée dans
# `docs/BACKLOG.md` plutôt que masquée par une preuve qui n'en serait pas une.
#
# Il ne prouve pas non plus `app.can_read_card` : `cards` arrive à `CRM-040` (INC-013).
#
# Le script ne démarre ni n'arrête rien : la pile de développement doit déjà tourner
# (`./runDev.sh`) et le seed être appliqué (`supabase/seed/apply-seed.sh`).
#
# Usage :
#   scripts/verify-droits-fins.sh
#   scripts/verify-droits-fins.sh --rapide   n'exécute ni Playwright ni le build
#   scripts/verify-droits-fins.sh --suites-completes   rejoue `e2e:api` et `e2e:ui` ENTIERS (≈ 1 h 30), au lieu des seules specs de l'unité (INC-387)

set -euo pipefail

cd "$(dirname "$0")/.."

# @spec CRM-115 (docs/BACKLOG.md) tranche T4 — docs/SPEC-pile-par-session.md §3 : les fichiers de travail vivent dans le
# `P2ENJOY_TMP` de l'emplacement de la pile, jamais dans un `/tmp` que deux sessions partageraient.
# shellcheck source=scripts/lib/emplacement.sh
source scripts/lib/emplacement.sh
P2ENJOY_TMP=$(emplacement_tmp "${P2ENJOY_ENV_FILE:-.env}")
# shellcheck source=scripts/lib/reconstruction.sh
source scripts/lib/reconstruction.sh

# shellcheck source=scripts/lib/node.sh
source scripts/lib/node.sh
# shellcheck source=scripts/lib/sso.sh
source scripts/lib/sso.sh
sso_env_charger .env
node_toolchain_prepare "$PWD/.nvmrc" || exit 1

TEST_FILE=supabase/tests/0011_droits_fins.test.sql
MIGRATION_FILE=supabase/migrations/0010_droits_fins.sql
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)

WS_SEED=5eed0000-0000-4000-8000-000000000001
TRACK_CONSEIL=5eed0000-0000-4000-8000-000000000021
TRACK_STUDIO=5eed0000-0000-4000-8000-000000000022
CH_PROSPECTION=5eed0000-0000-4000-8000-000000000031
CH_GRANDS_COMPTES=5eed0000-0000-4000-8000-000000000032

U_ADMIN=5eed0000-0000-4000-8000-000000000011
U_BIZDEV=5eed0000-0000-4000-8000-000000000012
U_VIEWER=5eed0000-0000-4000-8000-000000000013

MAIL_ADMIN=admin@p2enjoy.test
MAIL_BIZDEV=bizdev@p2enjoy.test
MAIL_VIEWER=viewer@p2enjoy.test

RAPIDE=false
# INC-387 (docs/SPEC-test-harness.md §3.27 b ; décision 1081) : la section 9 rejouait `npm run e2e:api` et `npm run e2e:ui` ENTIERS (≈ 1 h 30 sous le verrou, relevé par la session de livraison le 2026-11-30) et jetait
# leur sortie. Elle ne joue plus, par défaut, que les specs de SON unité — comme `verify-tracks.sh` (INC-376) ; `--suites-completes` rétablit les suites entières, pour un jeu isolé sur base fraîche.
SUITES_COMPLETES=false
SPECS_API_UNITE=(e2e/api/droits-fins.spec.ts e2e/api/droits-interface.spec.ts)
SPECS_UI_UNITE=(e2e/ui/droits-fins.spec.ts e2e/ui/droits-fins-croises.spec.ts e2e/ui/droits-interface.spec.ts)
while [ $# -gt 0 ]; do
	case "$1" in
		--rapide) RAPIDE=true ;;
		--suites-completes) SUITES_COMPLETES=true ;;
		--help|-h) sed -n '2,36p' "$0"; exit 0 ;;
		*) echo "option inconnue « $1 »." >&2; exit 1 ;;
	esac
	shift
done

if [ ! -f .env ]; then
	echo "ERREUR : fichier .env absent. Lancez ./runDev.sh, qui l'amorce depuis .env.example." >&2
	exit 1
fi

env_value() {
	sed -n "s/^[[:space:]]*$1=//p" .env | tail -n 1 \
		| sed -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}

require_env() {
	local value
	value=$(env_value "$1")
	if [ -z "$value" ]; then
		echo "ERREUR : variable '$1' absente ou vide dans .env." >&2
		exit 1
	fi
	printf '%s' "$value"
}

KONG_HTTP_PORT=$(require_env KONG_HTTP_PORT)
ANON_KEY=$(require_env ANON_KEY)
SERVICE_ROLE_KEY=$(require_env SERVICE_ROLE_KEY)
API="http://127.0.0.1:${KONG_HTTP_PORT}"

failures=0
checks=0

ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n\033[1m%s\033[0m\n' "$1"; }

psql_db() { docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA "$@"; }

CORPS=$P2ENJOY_TMP/p2enjoy-droits-fins-body
http() {
	local method=$1 url=$2
	shift 2
	curl -s -o "$CORPS" -w '%{http_code}' -X "$method" "$url" "$@"
}

lire() {
	# $1 = chemin REST, $2 = jeton (vide pour l'anonyme)
	if [ -n "${2:-}" ]; then
		http GET "$API/rest/v1/$1" -H "apikey: $ANON_KEY" -H "Authorization: Bearer $2" >/dev/null
	else
		http GET "$API/rest/v1/$1" -H "apikey: $ANON_KEY" >/dev/null
	fi
	jq -r 'length' < "$CORPS"
}
# INC-339 (1) (docs/SPEC-test-harness.md §3.20 a) : les tracks sont NOMMÉS, non comptés. `legacy-2023` est EN CORBEILLE dans le seed, et la dixième tranche de `CRM-077` (docs/SPEC-corbeille.md §8.4)
# ne la rend lisible qu'à l'administratrice et à l'auteur du retrait : la lectrice et le business developer lisent QUATRE tracks, l'administratrice CINQ.
# `$1` = chemin REST (`tracks?select=slug&…`), `$2` = jeton.
lire_noms() {
	http GET "$API/rest/v1/$1" -H "apikey: $ANON_KEY" -H "Authorization: Bearer $2" >/dev/null
	jq -r 'map(.slug) | sort | join(",")' < "$CORPS"
}
TRACKS_HORS_CORBEILLE="conseil-ia,formation,pipeline-2024,studio-web"
TRACKS_AVEC_CORBEILLE="conseil-ia,formation,legacy-2023,pipeline-2024,studio-web"

# `CRM-092` T4 (docs/SPEC-session-sso.md §13) : le jeton est le jeton INTERNE, obtenu par la vraie
# connexion LeLabs et l'échangeur de session (`scripts/lib/sso.sh`), comme celui de la webapp. Il vit
# 300 s au plus ; une connexion refusée rend un jeton vide, que l'appelant constate.
jeton_de() {
	sso_jeton_interne "$API" "$ANON_KEY" "$1" 2>/dev/null || true
}

# Le ménage est posé avant toute création : une interruption ne doit jamais laisser un droit fin de
# preuve derrière elle. Il ne touche **que** les lignes du harnais — celles du seed portent des
# identifiants stables et distincts, et les détruire fausserait le contrat (décision 108).
menage() {
	psql_db -c "delete from public.track_members
	             where track_id = '$TRACK_STUDIO' and user_id = '$U_BIZDEV';" >/dev/null 2>&1 || true
	psql_db -c "delete from public.channel_members
	             where channel_id = '$CH_GRANDS_COMPTES' and user_id = '$U_BIZDEV';" >/dev/null 2>&1 || true
}
# `CRM-111` T1 ter.4 (INC-304, décision 701) : la section 2 rejoue la 10 ; la garde d'empreinte constate à la sortie que la
# structure de public et app est celle d'ouverture, et reconstruit sinon (docs/SPEC-test-harness.md §3.8).
# shellcheck source=scripts/lib/empreinte.sh
source scripts/lib/empreinte.sh
empreinte_relever
trap 'menage; rm -f "$CORPS"; empreinte_garantir' EXIT
menage

titre "1. Suite pgTAP"

sortie=$(psql_db -v ON_ERROR_STOP=1 -f - < "$TEST_FILE" 2>&1 || true)
if printf '%s' "$sortie" | grep -q '^not ok'; then
	fail "la suite pgTAP signale au moins une anomalie"
	printf '%s\n' "$sortie" | grep '^not ok' | head -5
else
	assertions=$(printf '%s' "$sortie" | grep -c '^ok ' || true)
	ok "suite pgTAP verte — $assertions assertions"
fi

titre "2. La migration est rejouable, et convergente"

empreinte() {
	psql_db -c "
		select string_agg(x, '|' order by x) from (
			select 'fn:' || p.proname || ':' || md5(pg_get_functiondef(p.oid)) as x
			  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
			 where n.nspname = 'app'
			   and p.proname in ('can_read_track', 'can_read_channel', 'can_write_channel',
			                     'track_workspace', 'channel_workspace',
			                     'resolve_track_access', 'resolve_channel_access')
			union all
			select 'pol:' || p.polname || ':' || md5(pg_get_expr(p.polqual, p.polrelid))
			  from pg_policy p
			 where p.polrelid in ('public.track_members'::regclass,
			                      'public.channel_members'::regclass,
			                      'public.tracks'::regclass,
			                      'public.channels'::regclass)
			   and p.polqual is not null
		) t;
	"
}

# Le retour à l'état courant appelle le `migrations-runner` sur TOUT le répertoire, et jamais une
# réapplication isolée de la migration 10 : c'est le §3.5 de `docs/SPEC-test-harness.md`, et c'est
# la restauration que `verify-copie-workflow.sh` et `verify-transition-required-fields.sh`
# emploient depuis INC-195 et INC-199. `--force-recreate` est nécessaire — le runner est un
# conteneur à usage unique —, et l'appel porte `--env-file` et les DEUX fichiers de composition
# (`docs/CloudWorker.md` §2.2 bis, décisions 471 et 497) : un appel nu recréerait `storage` et `db`
# sans les surcharges `dev`.
restaurer_etat_courant() {
	# RÉVISÉ PAR `CRM-111` T1 bis (décision 682, INC-289) : rejouer le répertoire sur la base peuplée ne
	# restaure plus — c'est rouge depuis `0099`. La base de développement et ses dérivés sont RECONSTRUITS
	# (`scripts/lib/reconstruction.sh`, docs/SPEC-test-harness.md §3.6), puis seedés.
	# INC-339 (3), INC-371 (docs/SPEC-test-harness.md §3.18, §3.20) : le jeton interne d'un script vaut 300 s au plus ; une reconstruction dure plus longtemps. Les jetons déjà
	# obtenus sont REDEMANDÉS ici, sans quoi l'écriture suivante rend 401 « JWT expired » au lieu du 403 attendu.
	local statut=0
	reconstruire_base_dev || statut=$?
	if [ -n "${T_ADMIN:-}" ]; then
		T_ADMIN=$(jeton_de "$MAIL_ADMIN")
		T_BIZDEV=$(jeton_de "$MAIL_BIZDEV")
		T_VIEWER=$(jeton_de "$MAIL_VIEWER")
	fi
	return "$statut"
}

# Rend le NOM des éléments d'empreinte qui diffèrent entre deux relevés. Comparer deux sommes
# globales dit qu'il y a eu dérive ; nommer l'élément dit LAQUELLE, et c'est ce qui empêche une
# dérive inattendue de se cacher derrière une dérive attendue.
elements_derives() {
	comm -3 <(printf '%s' "$1" | tr '|' '\n' | sort) <(printf '%s' "$2" | tr '|' '\n' | sort) \
		| sed 's/^[[:space:]]*//' | cut -d: -f1-2 | sort -u | paste -sd, -
}

avant=$(empreinte)
if psql_db -v ON_ERROR_STOP=1 -f - < "$MIGRATION_FILE" >/dev/null 2>&1; then
	ok "la migration se réapplique sans erreur sur une base déjà migrée"
else
	fail "la migration échoue au rejeu — l'idempotence n'est pas acquise"
fi

# LA CHAÎNE 0010 → 0034 → 0063 EST RETIRÉE — `CRM-111` T1 ter.4, INC-304 (décision 51). Ce contrôle rejouait la 10 puis
# les migrations qui en avaient repris l'autorité (la 34, la 63 : INC-213, INC-250, décision 592), pour que l'empreinte
# revienne à l'octet près. MESURÉ le 2026-11-01 : la 63 ne se rejoue plus sur la base courante (« column c.channel_id does
# not exist », la 134 ayant retiré les colonnes de rattachement de `cards`), et la 134 est désormais la dernière autorité
# de `channels_lecture_membre` et de `tracks_lecture_membre`. Une chaîne de rejeux n'est plus le moyen de rendre la base :
# c'est la reconstruction, juste après (docs/SPEC-test-harness.md §3.6), et l'empreinte y est comparée. Le rejeu de la 10,
# sujet de cette section, et sa convergence restent éprouvés.
psql_db -c "drop policy track_members_suppression_admin on public.track_members;" >/dev/null
psql_db -v ON_ERROR_STOP=1 -f - < "$MIGRATION_FILE" >/dev/null 2>&1 || true
[ "$(psql_db -c "select count(*) from pg_policies
                  where tablename = 'track_members'
                    and policyname = 'track_members_suppression_admin';")" = "1" ] \
	&& ok "une politique retirée à la main est **rétablie** par un rejeu : la migration répare" \
	|| fail "la politique retirée n'est pas rétablie"

# Second temps de la mesure : le rejeu COMPLET du répertoire doit rendre l'empreinte à l'octet
# près. Sans ce retour, tout ce qui s'exécute derrière ce harnais — les sections suivantes
# comprises, et les harnais suivants d'une série — mesurerait un produit dont la lecture
# transitive d'un track est amputée.
restaurer_etat_courant >/dev/null
apres=$(empreinte)
[ "$avant" = "$apres" ] \
	&& ok "la reconstruction rend l'empreinte à l'octet près : sept fonctions et quatre politiques" \
	|| fail "l'empreinte reste dérivée APRÈS reconstruction de la base : « $(elements_derives "$avant" "$apres") »"

titre "3. Le seed est convergent, et pose exactement quatre droits fins"

compte_droits() {
	psql_db -c "select (select count(*) from public.track_members)::text || '/' ||
	                   (select count(*) from public.channel_members)::text;"
}
avant_seed=$(compte_droits)
./supabase/seed/apply-seed.sh >"${P2ENJOY_TMP:-/tmp}/p2enjoy-seed-rejeu.log" 2>&1 \
	|| fail "le seed échoue — fin du journal du seed : $(tail -n 4 "${P2ENJOY_TMP:-/tmp}/p2enjoy-seed-rejeu.log" | sed 's/\x1b\[[0-9;]*m//g' | tr '\n' ' ')"
apres_seed=$(compte_droits)
[ "$avant_seed" = "$apres_seed" ] && [ "$apres_seed" = "2/2" ] \
	&& ok "le seed est convergent : 2 droits de track, 2 de channel, avant comme après (§2.11)" \
	|| fail "droits fins avant « $avant_seed », après « $apres_seed », attendu « 2/2 »"

# Convergence de la valeur, et non seulement du nombre : un `access` faussé doit être corrigé.
psql_db -c "update public.track_members set access = 'member'
             where track_id = '$TRACK_CONSEIL' and user_id = '$U_VIEWER';" >/dev/null
supabase/seed/apply-seed.sh >/dev/null 2>&1 || true
[ "$(psql_db -c "select access from public.track_members
                  where track_id = '$TRACK_CONSEIL' and user_id = '$U_VIEWER';")" = "none" ] \
	&& ok "un \`access\` faussé à la main est **corrigé** par un rejeu du seed, pas seulement laissé" \
	|| fail "l'\`access\` faussé n'a pas été corrigé"

titre "4. La matrice mesurée contre l'API, avec les jetons réels"

T_ADMIN=$(jeton_de "$MAIL_ADMIN")
T_BIZDEV=$(jeton_de "$MAIL_BIZDEV")
T_VIEWER=$(jeton_de "$MAIL_VIEWER")
[ -n "$T_ADMIN" ] && [ -n "$T_BIZDEV" ] && [ -n "$T_VIEWER" ] \
	&& ok "jetons des trois profils obtenus par la véritable route de connexion" \
	|| fail "connexion d'un compte seedé impossible — le seed est-il appliqué ?"

# CONDITION DE VALIDITÉ DE TOUT CE QUI SUIT (décision 50) : les lignes existent. Sans elle,
# « zéro ligne » serait vrai que la politique refuse ou que la table soit vide.
n_service=$(http GET "$API/rest/v1/tracks?select=id&workspace_id=eq.$WS_SEED" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" >/dev/null; \
	jq -r 'length' < "$CORPS")
# RÉVISÉ PAR `CRM-077` : cinq tracks depuis que le seed en pose un en corbeille
# (docs/SPEC-seed.md §10). La corbeille ne restreint PAS la lecture (docs/SPEC-corbeille.md §2.2) :
# tous les profils la voient, comme ils voient l'archivé.
[ "$n_service" = "5" ] \
	&& ok "les cinq tracks du seed existent, vus par la clé de service" \
	|| fail "la clé de service ne voit que $n_service tracks : le seed est-il appliqué ?"

# RÉVISÉ PAR `CRM-077` : « 3 sur 4 » devient « 4 sur 5 ». Le track en corbeille est visible du
# `viewer` comme de tous — la corbeille ne restreint pas la lecture (docs/SPEC-corbeille.md §2.2) —,
# et le seul track qui lui reste masqué est toujours `conseil-ia`.
#
# CE COMPTE MESURAIT UN PRODUIT D'UNE ARBITRATION EN ARRIÈRE, ET IL EST RÉVISÉ — INC-213.
# L'ancien commentaire de ces lignes le disait lui-même, au nom d'INC-113 : « le §3 ci-dessus rejoue
# 0010 SEULE, ce qui retire la transitivité livrée par 0034_lecture_track_transitive.sql ; sur une
# base à jour, ce même viewer voit les CINQ tracks ». Autrement dit, ce contrôle n'était vert que
# parce que le harnais avait lui-même amputé la base juste avant — et il rougissait dès que la
# restauration devenait correcte. Un contrôle qui dépend d'une dégradation du harnais pour passer
# ne mesure pas le produit : c'est le faux vert que `CLAUDE.md` §17 proscrit, et INC-115 avait déjà
# tranché le fond en retirant la preuve n° 13, qui exigeait elle aussi que la lectrice ne lise PAS
# `conseil-ia`.
#
# Le compte devient CINQ, et la preuve n° 4 n'est pas perdue : elle est portée par les deux lignes
# suivantes, là où le refus tient réellement. Le droit fin de la lectrice ne masque plus le track —
# `prospection` le lui rouvre, et un track invisible rendrait ce channel injoignable —, mais il
# masque toujours `grands-comptes`. Le refus se mesure donc au CHANNEL, et il y est plus strict
# qu'un track manquant : six channels sur huit.
[ "$(lire_noms "tracks?select=slug&workspace_id=eq.$WS_SEED" "$T_VIEWER")" = "$TRACKS_HORS_CORBEILLE" ] \
	&& ok "la lectrice lit les quatre tracks hors corbeille : son droit fin ferme \`conseil-ia\`, et son channel rouvert le rend de nouveau visible (migration 34) ; \`legacy-2023\`, en corbeille, ne lui est pas lisible" \
	|| fail "la lectrice lit « $(lire_noms "tracks?select=slug&workspace_id=eq.$WS_SEED" "$T_VIEWER") », attendu « $TRACKS_HORS_CORBEILLE »"

[ "$(lire_noms "tracks?select=slug&workspace_id=eq.$WS_SEED" "$T_ADMIN")" = "$TRACKS_AVEC_CORBEILLE" ] \
	&& ok "RÈGLE 2 — l'administratrice porte le **même** droit fin et voit les 5, la corbeille comprise : jamais restreinte" \
	|| fail "l'administratrice est restreinte par un droit fin, ce que le §2.2 interdit"

# PREUVE N° 4, à l'endroit où le refus est réellement opposable depuis la migration 34.
[ "$(lire "channels?select=id&id=eq.$CH_GRANDS_COMPTES" "$T_VIEWER")" = "0" ] \
	&& ok "PREUVE N° 4 — le droit fin de **track** masque ses channels, sans ligne \`channel_members\`" \
	|| fail "un channel du track fermé reste visible au viewer"

# Et le compte global, sans lequel « zéro sur ce channel-ci » ne dirait pas combien restent fermés.
# RÉVISÉ PAR `CRM-130` T4 (décision 1065) : SEPT — le channel « Couloirs » du seed (docs/SPEC-seed.md §59) est dans `studio-web`,
# que le droit fin de la lectrice laisse ouvert : il s'ajoute aux six qu'elle lisait. Les deux fermetures qui font la preuve,
# `grands-comptes` et `appels-offres`, sont inchangées, et nommées dans la ligne ci-dessous. Le compte suit la donnée.
[ "$(lire "channels?select=id" "$T_VIEWER")" = "7" ] \
	&& ok "PREUVE N° 4 (compte) — la lectrice lit 7 channels, « Couloirs » compris : \`grands-comptes\` et \`appels-offres\` lui restent fermés" \
	|| fail "la lectrice lit $(lire "channels?select=id" "$T_VIEWER") channels, attendu 7"

[ "$(lire "channels?select=id&id=eq.$CH_PROSPECTION" "$T_VIEWER")" = "1" ] \
	&& ok "et un \`channel_members = 'member'\` **rouvre** ce channel-là : le plus spécifique gagne" \
	|| fail "le channel rouvert par un droit fin n'est pas visible"

[ "$(lire 'track_members?select=user_id' '')" = "0" ] \
	&& ok "PREUVE N° 11 — l'anonyme ne lit aucun droit fin, et reçoit 200, non une erreur" \
	|| fail "l'anonyme lit des droits fins"

[ "$(lire 'track_members?select=user_id' "$T_VIEWER")" = "1" ] \
	&& ok "le \`viewer\` ne lit que **sa** ligne : un droit fin n'est pas une donnée d'équipe" \
	|| fail "le viewer lit des lignes qui ne le concernent pas"

[ "$(lire 'track_members?select=user_id' "$T_ADMIN")" = "2" ] \
	&& ok "l'administratrice lit les deux lignes de son workspace" \
	|| fail "l'administratrice ne lit pas toutes les lignes de droits fins"

titre "5. Ce que la base refuse, mesuré contre l'API"

code=$(http POST "$API/rest/v1/track_members" -H "apikey: $ANON_KEY" \
	-H "Authorization: Bearer $T_BIZDEV" -H 'Content-Type: application/json' \
	-d "$(jq -nc --arg t "$TRACK_STUDIO" --arg u "$U_BIZDEV" \
	   '{track_id: $t, user_id: $u, access: "none"}')")
[ "$code" = "403" ] && [ "$(jq -r '.code' < "$CORPS")" = "42501" ] \
	&& ok "un \`business_developer\` ne pose aucun droit fin : 403, code 42501" \
	|| fail "pose d'un droit fin par un business_developer : code $code"

# DÉCISION 106 — LE CONTRÔLE LE PLUS FACILE À RATER DE CE HARNAIS.
# Un `USING` de politique `for delete` **filtre** : la commande réussit, rien n'est supprimé,
# aucune erreur n'est levée. Le refus se prouve en **relisant la ligne**, jamais par un code.
code=$(http DELETE "$API/rest/v1/track_members?track_id=eq.$TRACK_CONSEIL&user_id=eq.$U_VIEWER" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_VIEWER")
survivante=$(psql_db -c "select count(*) from public.track_members
                          where track_id = '$TRACK_CONSEIL' and user_id = '$U_VIEWER';")
[ "$survivante" = "1" ] \
	&& ok "le \`viewer\` ne lève pas sa propre restriction — la commande rend $code **sans erreur**, "\
"et la ligne est intacte : c'est la relecture qui le prouve (décision 106)" \
	|| fail "la restriction du viewer a été supprimée par lui-même"

# DÉCISION 107 — la régression qui a réellement eu lieu : `insert … returning` doit passer.
http DELETE "$API/rest/v1/tracks?slug=eq.tst-crm012-retour" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" >/dev/null
code=$(http POST "$API/rest/v1/tracks" -H "apikey: $ANON_KEY" \
	-H "Authorization: Bearer $T_ADMIN" -H 'Content-Type: application/json' \
	-H 'Prefer: return=representation' \
	-d "$(jq -nc --arg ws "$WS_SEED" '{workspace_id: $ws, name: "Retour", slug: "tst-crm012-retour"}')")
[ "$code" = "201" ] \
	&& ok "DÉCISION 107 — \`insert … returning\` sur \`tracks\` rend 201 : la politique n'évalue "\
"que les colonnes de la ligne, jamais une relecture de la table" \
	|| fail "insert … returning sur tracks rend $code : la politique relit-elle sa table ?"
http DELETE "$API/rest/v1/tracks?slug=eq.tst-crm012-retour" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" >/dev/null

titre "6. Le harnais est non complaisant — trois dégradations réelles"

# --- Dégradation 1 : la politique de `tracks` revient à ignorer les droits fins ----------------
psql_db -c "
	drop policy tracks_lecture_membre on public.tracks;
	create policy tracks_lecture_membre on public.tracks for select to anon, authenticated
		using (app.is_workspace_member(workspace_id));
" >/dev/null
# INC-339 (1), MESURÉ le 2026-11-29 (transaction annulée, rôle `authenticated`, lectrice) : sous la politique réelle la lectrice lit `conseil-ia, formation, pipeline-2024, studio-web` ; sous
# `is_workspace_member` elle lit ces quatre ET `legacy-2023`. La dégradation DISCRIMINE donc — mais ce qu'elle rouvre est le track EN CORBEILLE, non « le track masqué » : depuis la migration 34 son channel
# rouvert rend `conseil-ia` visible dans les deux états. Elle prouve que la politique des tracks porte le filtre de corbeille (docs/SPEC-corbeille.md §8.4) ; le masque du droit fin se prouve par
# la DÉGRADATION 2 (le business developer, sans droit fin, tombe à zéro) et, au niveau des channels, par les six sur huit du §4.
[ "$(lire_noms "tracks?select=slug&workspace_id=eq.$WS_SEED" "$T_VIEWER")" = "$TRACKS_AVEC_CORBEILLE" ] \
	&& ok "DÉGRADATION 1 — la politique revenue à \`is_workspace_member\` rouvre \`legacy-2023\`, en corbeille : "\
"le contrôle du §4 (quatre tracks hors corbeille) aurait donc bien échoué" \
	|| fail "la dégradation 1 n'a rien changé : le contrôle du §4 ne prouve pas ce qu'il annonce"

# La politique des tracks est rétablie avant la dégradation suivante : sans cela, la dégradation 2
# porterait sur une fonction que la politique n'appelle plus, et le contrôle serait vert **sans
# rien prouver**. Mesuré : c'est exactement ce qui s'est produit à la première écriture de ce
# harnais.
psql_db -c "
	drop policy tracks_lecture_membre on public.tracks;
	create policy tracks_lecture_membre on public.tracks for select to anon, authenticated
		using (app.resolve_track_access(workspace_id, id) <> 'none');
" >/dev/null

# --- Dégradation 2 : `resolve_track_access` en jointure interne (décision 104) -----------------
# La faute la plus vraisemblable : un `left join` transformé en jointure interne, ou la condition
# déplacée dans le `where`. Le produit se ferme alors par défaut, silencieusement.
psql_db -c "
	create or replace function app.resolve_track_access(ws uuid, track uuid)
	returns text language sql stable security definer set search_path = '' as \$\$
		select app.resolve_access(app.workspace_role(ws), tm.access, null)
		  from public.track_members tm
		 where tm.track_id = track and tm.user_id = (select auth.uid());
	\$\$;
" >/dev/null
[ "$(lire "tracks?select=id&workspace_id=eq.$WS_SEED" "$T_BIZDEV")" = "0" ] \
	&& ok "DÉGRADATION 2 — la jointure interne **ferme tout** au \`business_developer\`, qui ne "\
"porte aucun droit fin : la décision 104 décrit un défaut réel, pas une précaution" \
	|| fail "la dégradation 2 n'a rien changé : la distinction NULL / 'none' n'est pas prouvée"

# --- Dégradation 3 : la politique de lecture des droits fins ouverte à tout membre -------------
psql_db -c "
	drop policy track_members_lecture on public.track_members;
	create policy track_members_lecture on public.track_members for select to anon, authenticated
		using (app.is_workspace_member(app.track_workspace(track_id)));
" >/dev/null
[ "$(lire 'track_members?select=user_id' "$T_VIEWER")" = "2" ] \
	&& ok "DÉGRADATION 3 — la lecture ouverte à tout membre montre au \`viewer\` la ligne de sa "\
"collègue : la règle de la décision 105 est bien celle qui l'en empêche" \
	|| fail "la dégradation 3 n'a rien changé : la restriction de lecture n'est pas prouvée"

titre "7. Restauration constatée, et non supposée"

# LA RESTAURATION PASSE PAR LE RUNNER, PLUS PAR UN REJEU ISOLÉ DE LA MIGRATION 10 — INC-213.
# Rejouer la 10 seule laissait `tracks_lecture_membre` amputée de la lecture transitive de la
# migration 34, et cette section CERTIFIAIT cet état : son contrôle de prédicat cherche
# `resolve_track_access`, présent des deux côtés, et son contrôle de compte attendait le nombre
# que SEUL l'état amputé produit. Une restauration qui se déclare réussie sur l'état qu'elle a
# elle-même dégradé n'est pas une restauration ; c'est le faux vert que `CLAUDE.md` §17 proscrit.
restaurer_etat_courant >/dev/null

restaure=$(psql_db -c "
	select (select case when pg_get_expr(polqual, polrelid) like '%resolve_track_access%'
	                    then 'fine' else 'large' end
	          from pg_policy where polname = 'tracks_lecture_membre')
	    || '/' ||
	       (select case when pg_get_functiondef(p.oid) like '%left join%'
	                     or pg_get_functiondef(p.oid) like '%select tm.access from%'
	                    then 'externe' else 'interne' end
	          from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	         where n.nspname = 'app' and p.proname = 'resolve_track_access')
	    || '/' ||
	       (select case when pg_get_expr(polqual, polrelid) like '%is_workspace_admin%'
	                    then 'admin' else 'membre' end
	          from pg_policy where polname = 'track_members_lecture');
")
[ "$restaure" = "fine/externe/admin" ] \
	&& ok "restauration constatée : la politique des tracks applique de nouveau le droit fin, la "\
"résolution est de nouveau tolérante à l'absence de ligne, et la lecture est de nouveau réservée" \
	|| fail "restauration incomplète : « $restaure », attendu « fine/externe/admin »"

# CE COMPTE EST RÉVISÉ, JAMAIS RELÂCHÉ — mécanisme de la décision 51, et son motif est MESURÉ.
# Il attendait « 4 tracks sur 5 » pour la lectrice, et ce nombre était celui de l'état AMPUTÉ que
# la restauration isolée laissait derrière elle. Dans l'état que le runner produit, la lectrice en
# lit **cinq** : le seed lui ferme `conseil-ia` au niveau du track, puis lui ROUVRE le channel
# `prospection`, et la migration 34 rend alors le track visible — sans quoi un channel joignable
# vivrait dans un track invisible.
[ "$(lire_noms "tracks?select=slug&workspace_id=eq.$WS_SEED" "$T_VIEWER")" = "$TRACKS_HORS_CORBEILLE" ] \
	&& ok "et la lectrice lit de nouveau les quatre tracks hors corbeille : son channel rouvert rend son track visible (migration 34)" \
	|| fail "après restauration, la lectrice ne retrouve pas la lecture transitive de son track"

# LE REFUS N'EST PAS PERDU AU PASSAGE, IL EST MESURÉ LÀ OÙ IL TIENT ENCORE — et il y est plus
# strict. Le droit fin de la lectrice ne masque plus le track, mais il masque toujours les DEUX
# autres channels de `conseil-ia`, `grands-comptes` et `appels-offres` : elle lit six channels sur
# huit. Sans cette ligne, réviser le compte au-dessus aurait retiré une preuve de refus au lieu de
# la déplacer, ce que `CLAUDE.md` §18 interdit.
# RÉVISÉ PAR `CRM-130` T4 (décision 1065) : SEPT, comme au contrôle de la preuve n° 4 plus haut — « Couloirs » (§59) s'ajoute.
[ "$(lire "channels?select=id" "$T_VIEWER")" = "7" ] \
	&& ok "et le refus reste opposé à la lectrice là où il tient : 7 channels, \`grands-comptes\` et \`appels-offres\` masqués" \
	|| fail "après restauration, le droit fin de la lectrice ne masque plus ses deux channels"

[ "$(lire_noms "tracks?select=slug&workspace_id=eq.$WS_SEED" "$T_BIZDEV")" = "$TRACKS_HORS_CORBEILLE" ] \
	&& ok "et le \`business_developer\`, qu'aucun droit fin ne ferme, voit de nouveau les quatre tracks hors corbeille" \
	|| fail "après restauration, le business_developer reste fermé"

titre "8. Non-régression des unités précédentes"

# `CRM-111` T1 ter.4 (INC-304, décision 701) : la sortie de chaque sous-harnais est GARDÉE dans un fichier de
# l'emplacement, et sa fin citée sur un échec — un « ECHEC verify-copie-workflow.sh » sans cause obligeait à le
# reproduire. Un sous-harnais vert ne laisse rien ; un rouge laisse son journal, dont le chemin est donné.
SORTIES_SOUS_HARNAIS=$(mktemp -d "$P2ENJOY_TMP/p2enjoy-droits-fins-sous-harnais.XXXXXX")
for harnais in verify-stack verify-migrations verify-authz verify-seed verify-tracks \
               verify-channels verify-catalogue verify-workflows verify-copie-workflow \
               verify-coherence-workflow verify-champs-formulaire; do
	journal="$SORTIES_SOUS_HARNAIS/$harnais.log"
	if scripts/$harnais.sh --rapide >"$journal" 2>&1; then
		ok "$harnais.sh --rapide"
		rm -f -- "$journal"
	else
		fail "$harnais.sh --rapide — journal : $journal"
		tail -n 12 "$journal" | sed 's/\x1b\[[0-9;]*m//g; s/^/        /'
	fi
done
rmdir -- "$SORTIES_SOUS_HARNAIS" 2>/dev/null || true

titre "9. Suites, tests unitaires et build"

if [ "$RAPIDE" = true ]; then
	printf '  (ignorés : --rapide)\n'
else
	# INC-387 : la sortie de chaque suite est GARDÉE dans un fichier de l'emplacement, et sa fin citée sur un échec (comme la section 8) ; une suite verte ne laisse rien.
	SORTIES_SUITES=$(mktemp -d "$P2ENJOY_TMP/p2enjoy-droits-fins-suites.XXXXXX")
	suite() { # <nom> <commande…>
		local nom=$1 journal
		journal="$SORTIES_SUITES/$(printf '%s' "$1" | tr -c 'a-z0-9' '-').log"
		shift
		if "$@" >"$journal" 2>&1; then
			ok "$nom"
			rm -f -- "$journal"
		else
			fail "$nom — journal : $journal"
			tail -n 12 "$journal" | sed 's/\x1b\[[0-9;]*m//g; s/^/        /'
		fi
	}
	suite "npm run test:sql" npm run test:sql
	suite "npm run test:unit" npm run test:unit
	suite "npm run typecheck" npm run typecheck
	suite "npm run types:check" npm run types:check
	suite "npm run build" npm run build
	if [ "$SUITES_COMPLETES" = true ]; then
		suite "npm run e2e:api (entier)" npm run e2e:api
		suite "npm run e2e:ui (entier)" npm run e2e:ui
	else
		suite "e2e:api, specs de l'unité (${#SPECS_API_UNITE[@]})" env E2E_PROJETS=api npx playwright test --config e2e/playwright.config.ts --project=api "${SPECS_API_UNITE[@]}"
		suite "e2e:ui, specs de l'unité (${#SPECS_UI_UNITE[@]})" env E2E_PROJETS=ui npx playwright test --config e2e/playwright.config.ts --project=ui "${SPECS_UI_UNITE[@]}"
	fi
	rmdir -- "$SORTIES_SUITES" 2>/dev/null || true
fi

titre "Résultat"
if [ "$failures" -eq 0 ]; then
	printf '  \033[32m%d contrôles, aucune anomalie.\033[0m\n\n' "$checks"
else
	printf '  \033[31m%d contrôles, %d en échec.\033[0m\n\n' "$checks" "$failures"
	exit 1
fi
