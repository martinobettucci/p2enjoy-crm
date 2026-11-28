#!/usr/bin/env bash
# @verifies CRM-111 (docs/BACKLOG.md) — tranche T2.3.2 : les colonnes de rattachement s'écrivent sur le rattachement
#           (docs/SPEC-rattachements.md §3.2, §5)
# @verifies CRM-040 (docs/BACKLOG.md) — Definition of Done des cards
# @verifies docs/SPEC-cards.md §2 (modèle et clés composites), §3 (adresse générée),
#           §4 (archivage et corbeille), §5 (« active »), §6 (autorisations), §7 (garde
#           d'archivage d'un nœud occupé), §8 (contrat d'API), §9 (seed), §10 (points ouverts),
#           §11 (preuves attendues)
# @verifies docs/SPEC-permissions-rls.md §3 (fonctions), §4 (politiques), §7 (preuves n° 3, 4, 11)
# @verifies docs/SPEC-workflow-engine.md §2.6 (archivage d'un nœud occupé), §5 (`move_card`)
# @verifies docs/INCONSISTENCY_REPORT.md INC-013 (close), INC-021 (aucun écran),
#           INC-031 (close par la garde), INC-046 (le workflow d'un channel occupé)
# @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §13 — tranche T4 : jetons par la vraie
#           connexion LeLabs et l'échangeur de session, plus par GoTrue
# @verifies CRM-111 T2.4.4 (docs/BACKLOG.md) — les colonnes de rattachement se lisent et s'écrivent sur card_placements
#           (docs/SPEC-rattachements.md §3.2, §5)
# @verifies CRM-111 T2.4.5 (docs/BACKLOG.md) — un utilisateur crée par `creer_affaire` ; la clé de service pose l'affaire
#           puis son rattachement ; les clés, la politique de mise à jour et leurs dégradations sont celles du
#           rattachement (docs/SPEC-rattachements.md §3.1, §3.2, §4 ; décisions 746, 768, 770)
#
# Rejoue les preuves exigées par la Definition of Done de `CRM-040` :
#
#   1. la suite pgTAP `supabase/tests/0012_cards.test.sql` est verte ;
#   2. la migration est **rejouable** : réappliquée sur une base déjà migrée, elle réussit sans
#      modifier la table, ses contraintes, ses politiques ni ses triggers ;
#   3. elle est **convergente** : une contrainte retirée à la main est rétablie par un rejeu, et
#      une clé composite **dégradée en clé simple** sous le même nom est réparée (décisions 57, 78) ;
#   4. l'adresse de la card est réellement générée, unique, et la valeur du client ignorée ;
#   5. les refus tiennent contre l'API, avec les jetons réels des trois profils seedés, chaque
#      refus de mise à jour **relisant la ligne** pour la constater inchangée ;
#   6. la garde d'archivage d'un nœud occupé refuse ce qu'elle doit refuser, et laisse passer ce
#      qu'elle doit laisser passer — INC-031 ;
#   7. le seed est conforme au contrat du §9 et **convergent** ;
#   8. le harnais est **non complaisant** : chaque affaiblissement volontaire du produit le fait
#      échouer, et la restauration est constatée, pas supposée.
#
# ---------------------------------------------------------------------------------------------
# Ce que ce harnais ne prouve pas, et le dit.
# ---------------------------------------------------------------------------------------------
# Il ne prouve rien d'une interface. La webapp reste un appelant **anonyme** faute d'écran de
# connexion (INC-021), et une card est par construction invisible à un anonyme : il n'existe ni
# écran ni capture à produire pour cette unité. Les règles sont livrées et prouvées **en base et
# par l'API**, ce que `CLAUDE.md` §10 exige de toute façon.
#
# Il ne prouve rien non plus de `move_card` (`CRM-034`) ni de la protection de colonne de
# `CRM-013` : ni l'une ni l'autre n'est livrée, et l'écart est **figé par des assertions** de la
# suite pgTAP plutôt que couvert ici.
#
# Le script ne démarre ni n'arrête rien : la pile de développement doit déjà tourner
# (`./runDev.sh`) et le seed être appliqué (`supabase/seed/apply-seed.sh`).
#
# Usage :
#   scripts/verify-cards.sh
#   scripts/verify-cards.sh --rapide   n'exécute pas les suites Playwright ni le build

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

TEST_FILE=supabase/tests/0012_cards.test.sql
# RESTAURER, C'EST RAMENER LA BASE À L'ÉTAT QUE LE RUNNER PRODUIT — et le runner rejoue TOUT le
# répertoire, dans l'ordre (docs/JOURNAL.md décision 20). Rejouer `0011` SEUL rend à
# `authenticated` le `grant update on public.cards` de sa section 7, ce que `0012` retire
# précisément pour rendre `move_card` incontournable, et ce que `0013` complète.
#
# DÉFAUT RÉEL, MESURÉ LE 2026-08-05 — INC-055 : ce harnais laissait la base dans un état que le
# runner ne produit JAMAIS. MESURÉ, avant et après son passage sur une base saine :
# `has_table_privilege('authenticated', 'public.cards', 'update')` passait de `false` à `true`, et
# `npm run test:sql` de « aucune anomalie » à **huit assertions en échec** réparties sur
# `0012_cards.test.sql` et `0013_move_card.test.sql`. La garde centrale de `CRM-034` était donc
# désactivée pour tout ce qui s'exécutait ensuite, sans qu'aucun message ne le signale.
# La 14 s'y ajoute depuis `CRM-013` : elle referme `cards.email_local_part`, que la section 2 de
# la 12 rend au contraire OUVERTE. Rejouer 11 → 12 → 13 sans elle rouvrirait cette colonne — même
# mode de défaillance, un cran plus loin (décisions 143 et 145).
#
# DÉFAUT RÉEL, MESURÉ LE 2026-08-09 — décision 309, INC-080 : même une liste manuelle des
# migrations suivantes devient fausse. Elle omettait la 20, qui rend la FK card/channel/workflow
# différable ; SQL et API devenaient rouges après le harnais. Le vrai runner est la seule liste
# exhaustive et le seul ordre autorisés. `run --rm` attend son code avant toute mesure suivante.
TRAVAIL=$(mktemp -d)

# Rejoue le véritable runner complet et attend sa terminaison.
rejouer_migrations() {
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
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)

WS_SEED=5eed0000-0000-4000-8000-000000000001
WF_GLOBAL=5eed0000-0000-4000-8000-000000000051
ETAPE_PROSPECTION=5eed0000-0000-4000-8000-000000000061
CH_GRANDS_COMPTES=5eed0000-0000-4000-8000-000000000032
CH_MAINTENANCE=5eed0000-0000-4000-8000-000000000035
CARD_MAINTENANCE=5eed0000-0000-4000-8000-0000000000c5
NOEUD_LIBRE=c0400000-0000-4000-8000-00000000ff01
ETAPE_LIBRE=c0400000-0000-4000-8000-00000000ff02
CARD_NOEUD_LIBRE=c0400000-0000-4000-8000-00000000ff03
MAIL_ADMIN=admin@p2enjoy.test
MAIL_BIZDEV=bizdev@p2enjoy.test
MAIL_VIEWER=viewer@p2enjoy.test

RAPIDE=false
# INC-368 (docs/SPEC-test-harness.md §3.17) : la section « Suites » ne rejoue que les specs Playwright de CETTE unité. Une suite entière sur une base
# que la campagne a déjà accumulée coûtait 63 minutes et ne disait rien de l'unité (INC-246) ; `--suites-completes` la rétablit, pour un jeu isolé sur base fraîche.
SUITES_COMPLETES=false
SPECS_API_UNITE=(e2e/api/cards.spec.ts e2e/api/entete-card-ecriture.spec.ts e2e/api/move-card.spec.ts)
SPECS_UI_UNITE=() # CRM-040 ne livre aucun écran
while [ $# -gt 0 ]; do
	case "$1" in
		--rapide) RAPIDE=true ;;
		--suites-completes) SUITES_COMPLETES=true ;;
		--help|-h) sed -n '2,45p' "$0"; exit 0 ;;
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
SERVICE_KEY=$(require_env SERVICE_ROLE_KEY)
API="http://127.0.0.1:${KONG_HTTP_PORT}"

failures=0
checks=0

ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n\033[1m%s\033[0m\n' "$1"; }

psql_db() { docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA "$@"; }

# INSTANTANÉ D'OUVERTURE — INC-191, décision 497. La section 8 comparait l'état des fixtures `…c%`
# à la chaîne littérale « 14/1/1/14 », juste à la livraison de `CRM-040` et fausse depuis que la
# cinquième tranche de `CRM-077` a posé l'affaire `…0cf`. Le harnais rougissait donc d'un
# enrichissement du seed, pas d'un défaut des cards. Le compte est relevé ICI, avant que ce harnais
# ne crée la moindre ligne, et la section 8 vérifie qu'il l'a rendu intact.
FIXTURES_A_L_OUVERTURE=$(psql_db -c "select count(*) from public.cards where id::text like '5eed0000-0000-4000-8000-0000000000c%';")

CORPS=$P2ENJOY_TMP/p2enjoy-cards-body
http() {
	local method=$1 url=$2
	shift 2
	curl -s -o "$CORPS" -w '%{http_code}' -X "$method" "$url" "$@"
}

# `CRM-092` T4 (docs/SPEC-session-sso.md §13) : le jeton est le jeton INTERNE, obtenu par la vraie
# connexion LeLabs et l'échangeur de session (`scripts/lib/sso.sh`), comme celui de la webapp. Il vit
# 300 s au plus ; une connexion refusée rend un jeton vide, que l'appelant constate.
jeton_de() {
	sso_jeton_interne "$API" "$ANON_KEY" "$1" 2>/dev/null || true
}

# `CRM-111` T2.4.5 (décision 768) : un utilisateur crée une affaire par `creer_affaire`, dans un channel, à l'étape
# initiale de son workflow ; la fonction rend l'identifiant (`200`), ou `403` à qui n'écrit pas le channel.
creer() {
	local jeton=$1 titre=$2 channel=${3:-$CH_GRANDS_COMPTES}
	http POST "$API/rest/v1/rpc/creer_affaire" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $jeton" \
		-H 'Content-Type: application/json' \
		-d "$(jq -nc --arg c "$channel" --arg t "$titre" '{p_channel: $c, p_titre: $t}')"
}

adresse_de() {
	psql_db -c "select email_local_part from public.cards where title = '$1';"
}

# La clé de service pose une affaire PUIS son rattachement (décisions 746 et 770) : le chemin des fixtures qui
# choisissent ce que `creer_affaire` ne laisse pas choisir — l'étape, le workflow, l'adresse. Rend le code de la
# première écriture refusée, ou `201` ; le corps est celui de cette écriture. Un rattachement refusé retire l'affaire.
poser_service() {
	local charge=$1 id code
	id=$(psql_db -c "select gen_random_uuid();")
	code=$(http POST "$API/rest/v1/cards" \
		-H "apikey: $SERVICE_KEY" -H "Authorization: Bearer $SERVICE_KEY" \
		-H 'Content-Type: application/json' -H 'Prefer: return=minimal' \
		-d "$(jq -c --arg id "$id" '{id: $id, workspace_id, title} + (if has("email_local_part") then {email_local_part} else {} end)' <<<"$charge")")
	if [ "$code" != "201" ]; then printf '%s' "$code"; return; fi
	code=$(http POST "$API/rest/v1/card_placements" \
		-H "apikey: $SERVICE_KEY" -H "Authorization: Bearer $SERVICE_KEY" \
		-H 'Content-Type: application/json' -H 'Prefer: return=minimal' \
		-d "$(jq -c --arg id "$id" '{card_id: $id, workspace_id, channel_id, workflow_id, current_step_id}' <<<"$charge")")
	[ "$code" = "201" ] || psql_db -c "delete from public.cards where id = '$id';" >/dev/null
	printf '%s' "$code"
}

carte_json() {
	local titre=$1 channel=${2:-$CH_GRANDS_COMPTES} etape=${3:-$ETAPE_PROSPECTION}
	jq -nc --arg t "$titre" --arg ws "$WS_SEED" --arg ch "$channel" --arg wf "$WF_GLOBAL" \
	       --arg st "$etape" \
	  '{title: $t, workspace_id: $ws, channel_id: $ch, workflow_id: $wf, current_step_id: $st}'
}

# Le ménage est posé avant toute création : une interruption ne doit jamais laisser une card de
# preuve derrière elle. Il filtre sur le préfixe de titre, jamais sur un prédicat métier — un
# `delete` par prédicat amputerait le seed (décision 108).
menage() {
	psql_db -c "delete from public.cards where title like 'tst-crm040-%';
	              delete from public.workflow_steps where id = '$ETAPE_LIBRE';
	              delete from public.workflow_nodes_catalog where id = '$NOEUD_LIBRE';" \
		>/dev/null 2>&1 || true
}
trap 'menage; rm -f "$CORPS"; rm -rf -- "$TRAVAIL"' EXIT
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
			select 'con:' || c.conname || ':' || md5(pg_get_constraintdef(c.oid)) as x
			  from pg_constraint c
			 where c.conrelid in ('public.cards'::regclass, 'public.channels'::regclass,
			                      'public.card_placements'::regclass)
			union all
			select 'pol:' || p.polname
			  from pg_policy p where p.polrelid = 'public.cards'::regclass
			union all
			select 'trg:' || t.tgname
			  from pg_trigger t
			 where t.tgrelid in ('public.cards'::regclass, 'public.card_placements'::regclass,
			                     'public.workflow_nodes_catalog'::regclass)
			   and not t.tgisinternal
			union all
			select 'idx:' || i.indexrelid::regclass::text
			  from pg_index i where i.indrelid = 'public.cards'::regclass
			union all
			select 'fn:' || md5(pg_get_functiondef(p.oid))
			  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
			 where n.nspname = 'app'
			   and p.proname in ('can_read_card', 'card_placements_attribuer_position',
			                     'cards_generer_email_local_part',
			                     'catalogue_refuser_archivage_noeud_occupe')
		) t;
	"
}

avant=$(empreinte)
if rejouer_migrations; then
	ok "la migration se réapplique sans erreur sur une base déjà migrée"
else
	fail "la migration échoue au rejeu — l'idempotence n'est pas acquise"
fi
apres=$(empreinte)
[ "$avant" = "$apres" ] \
	&& ok "le rejeu ne modifie ni les contraintes, ni les politiques, ni les triggers, ni les index" \
	|| fail "le rejeu a modifié quelque chose : l'empreinte diffère"

# L'outil de convergence est retiré en fin de migration : le laisser dans le schéma `app` en
# ferait une surface publique capable de reconstruire n'importe quelle contrainte.
[ "$(psql_db -c "select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'app'
                    and p.proname = 'migration_0011_converger_contrainte';")" = "0" ] \
	&& ok "l'outil de convergence est retiré en fin de migration, comme à \`CRM-031\`" \
	|| fail "\`app.migration_0011_converger_contrainte\` subsiste dans le schéma"

# Convergence, et non simple idempotence : une contrainte **retirée** est rétablie (décision 57).
psql_db -c "alter table public.cards drop constraint cards_currency_check;" >/dev/null
rejouer_migrations || true
[ "$(psql_db -c "select count(*) from pg_constraint
                  where conrelid = 'public.cards'::regclass
                    and conname = 'cards_currency_check';")" = "1" ] \
	&& ok "une contrainte retirée à la main est **rétablie** par un rejeu : la migration répare" \
	|| fail "la contrainte retirée n'est pas rétablie"

# Convergence de la forme la plus difficile (décision 78) : une clé composite dégradée en clé
# **simple** portant le même nom. Tester la présence du nom la laisserait passer. `CRM-111` T2.4.5 : la clé
# channel-workflow est celle du RATTACHEMENT, l'affaire ne portant plus ni l'un ni l'autre (migration 0134).
psql_db -c "
	alter table public.card_placements drop constraint card_placements_channel_workflow_fk;
	alter table public.card_placements
		add constraint card_placements_channel_workflow_fk
		foreign key (channel_id) references public.channels (id);
" >/dev/null
rejouer_migrations || true
definition=$(psql_db -c "select pg_get_constraintdef(oid) from pg_constraint
                          where conname = 'card_placements_channel_workflow_fk';")
case "$definition" in
	*'(channel_id, workflow_id)'*)
		ok "une clé composite **dégradée en clé simple** sous le même nom est réparée par un rejeu "\
"(décision 78) : la définition réelle est comparée, pas le nom" ;;
	*) fail "la clé dégradée n'a pas été réparée : « $definition »" ;;
esac

titre "3. L'adresse de la card — §3, décision 112"

T_ADMIN=$(jeton_de "$MAIL_ADMIN")
T_BIZDEV=$(jeton_de "$MAIL_BIZDEV")
T_VIEWER=$(jeton_de "$MAIL_VIEWER")
[ -n "$T_ADMIN" ] && ok "jeton de l'administratrice obtenu par la vraie route de connexion" \
	|| fail "connexion de l'administratrice impossible"
[ -n "$T_BIZDEV" ] && ok "jeton du business developer obtenu par la vraie route de connexion" \
	|| fail "connexion du business developer impossible"
[ -n "$T_VIEWER" ] && ok "jeton du viewer obtenu par la vraie route de connexion" \
	|| fail "connexion du viewer impossible"

code=$(creer "$T_ADMIN" 'tst-crm040-une')
adresse_une=$(adresse_de 'tst-crm040-une')
[ "$code" = "200" ] && ok "l'administratrice crée une card par \`creer_affaire\` (ligne a du §8.1)" \
	|| fail "création refusée : $code"
printf '%s' "$adresse_une" | grep -Eq '^c-[0-9abcdefghjkmnpqrstvwxyz]{8}$' \
	&& ok "l'adresse générée a la forme \`c-<8 base32 Crockford>\` : « $adresse_une »" \
	|| fail "adresse hors forme : « $adresse_une »"

code=$(creer "$T_ADMIN" 'tst-crm040-deux')
adresse_deux=$(adresse_de 'tst-crm040-deux')
[ "$adresse_une" != "$adresse_deux" ] \
	&& ok "deux cards portent deux adresses différentes (ligne b)" \
	|| fail "deux cards partagent la même adresse : « $adresse_une »"

# `creer_affaire` ne prend pas d'adresse : c'est la clé de service, qui écrit la colonne, qui la propose — et le
# déclencheur la remplace quand même, sans juger l'appelant.
charge=$(carte_json 'tst-crm040-imposee' | jq -c '. + {email_local_part: "c-00000000"}')
code=$(poser_service "$charge")
adresse_imposee=$(adresse_de 'tst-crm040-imposee')
[ "$code" = "201" ] && [ "$adresse_imposee" != "c-00000000" ] \
	&& ok "une adresse fournie à l'insertion est **ignorée et remplacée** (ligne c, §3.4)" \
	|| fail "l'adresse du client a été retenue : $code / « $adresse_imposee »"

# Ce qui garantit l'unicité est l'INDEX, non la boucle du trigger (décision 112). La preuve passe
# par une MISE À JOUR, et non par une insertion : le trigger de génération est `BEFORE INSERT`, il
# remplace toute valeur fournie, et une insertion en double n'atteindrait donc jamais l'index —
# MESURÉ, elle est acceptée avec une adresse neuve. La mise à jour, elle, ne réveille aucun trigger
# et met l'index en face de ses responsabilités. Elle exerce au passage le manque nommé au §3.4,
# que `CRM-013` doit combler.
conflit=$(psql_db -c "do \$\$ begin
	update public.cards set email_local_part = '$adresse_une' where title = 'tst-crm040-deux';
	raise notice 'ACCEPTE';
exception when unique_violation then raise notice 'REFUSE';
end \$\$;" 2>&1 | grep -o 'REFUSE\|ACCEPTE' | head -1)
[ "$conflit" = "REFUSE" ] \
	&& ok "l'index unique refuse une adresse déjà prise, même écrite directement : c'est LUI qui "\
"garantit, la boucle du trigger ne fait que rendre l'erreur improbable (décision 112)" \
	|| fail "une adresse en double a été acceptée : « $conflit »"

titre "4. Cohérence structurelle — §2.4, décision 109"

# `CRM-111` T2.4.5 : les clés composites sont celles du RATTACHEMENT, posé par la clé de service ; le refus est celui
# de la base, inchangé.

etape_etrangere=$(psql_db -c "select id from public.workflow_steps
                               where workflow_id <> '$WF_GLOBAL' limit 1;")
charge=$(carte_json 'tst-crm040-etape-etrangere' \
         | jq -c --arg s "$etape_etrangere" '. + {current_step_id: $s}')
code=$(poser_service "$charge")
sqlstate=$(jq -r '.code // empty' "$CORPS")
[ "$code" = "409" ] && [ "$sqlstate" = "23503" ] \
	&& ok "une étape d'un AUTRE workflow est refusée en 409 / 23503 (ligne e) — vérification n° 3 "\
"des six de \`move_card\`, acquise structurellement" \
	|| fail "étape étrangère : $code / $sqlstate, attendu 409 / 23503"

wf_etranger=$(psql_db -c "select id from public.workflows where id <> '$WF_GLOBAL' limit 1;")
charge=$(carte_json 'tst-crm040-wf-etranger' | jq -c --arg w "$wf_etranger" '. + {workflow_id: $w}')
code=$(poser_service "$charge")
[ "$code" = "409" ] \
	&& ok "un \`workflow_id\` autre que celui du channel est refusé (ligne f) — « suit le channel »" \
	|| fail "workflow étranger : $code, attendu 409"

# INC-046 : la conséquence émergente, constatée là où elle se produit.
occupe=$(psql_db -c "do \$\$ begin
	update public.channels set workflow_id = '$wf_etranger' where id = '$CH_GRANDS_COMPTES';
	raise notice 'ACCEPTE';
exception when foreign_key_violation then raise notice 'REFUSE';
end \$\$;" 2>&1 | grep -o 'REFUSE\|ACCEPTE' | head -1)
[ "$occupe" = "REFUSE" ] \
	&& ok "INC-046 : changer le workflow d'un channel OCCUPÉ est refusé — règle défendable que "\
"nulle spécification n'énonce, arbitrage attendu" \
	|| fail "le workflow d'un channel occupé a pu changer : « $occupe »"

titre "5. Autorisations, avec les jetons réels (§8.1, lignes k à s)"

code=$(creer "$T_BIZDEV" 'tst-crm040-bizdev')
[ "$code" = "200" ] && ok "le business developer crée une card là où rien ne le restreint (ligne k)" \
	|| fail "création par le business developer : $code, attendu 200"

code=$(creer "$T_BIZDEV" 'tst-crm040-bizdev-maint' "$CH_MAINTENANCE")
[ "$code" = "403" ] \
	&& ok "…et il est refusé dans \`maintenance\`, où un droit fin le met en lecture seule (ligne l)" \
	|| fail "création dans maintenance par le business developer : $code, attendu 403"

# `CRM-111` T2.4.5 (décision 768) : `creer_affaire` lit le channel avant d'éprouver l'écriture. Le refus d'écriture
# s'éprouve donc là où le `viewer` LIT — `maintenance` — et le channel qu'il ne lit pas reste introuvable, sans rien
# révéler de son existence (`P0002`, que PostgREST rend en 500 : le refus se lit à son message).
code=$(creer "$T_VIEWER" 'tst-crm040-viewer' "$CH_MAINTENANCE")
[ "$code" = "403" ] && ok "le \`viewer\` est refusé là où il lit : créer exige le droit d'ÉCRITURE (ligne m)" \
	|| fail "création par le viewer dans maintenance : $code, attendu 403"

code=$(creer "$T_VIEWER" 'tst-crm040-viewer-gc')
message=$(jq -r '.message // empty' "$CORPS")
[ "$code" != "200" ] && [ "$message" = "channel introuvable" ] \
	&& ok "…et un channel qu'il ne lit pas lui reste introuvable : « channel introuvable », rien de créé" \
	|| fail "création par le viewer dans grands-comptes : $code / « $message »"
[ "$(psql_db -c "select count(*) from public.cards where title like 'tst-crm040-viewer%';")" = "0" ] \
	&& ok "aucune affaire du \`viewer\` en base" \
	|| fail "une affaire du viewer a été créée malgré le refus"

# Preuve n° 4 sur les cards : la table N'EST PAS VIDE, constaté d'abord avec la base.
reelles=$(psql_db -c "select count(*) from public.card_placements where channel_id = '$CH_GRANDS_COMPTES';")
vues=$(http GET "$API/rest/v1/card_placements?channel_id=eq.$CH_GRANDS_COMPTES&select=id" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_VIEWER" >/dev/null; jq 'length' "$CORPS")
[ "$reelles" -gt 0 ] && [ "$vues" = "0" ] \
	&& ok "PREUVE N° 4 : $reelles cards existent dans \`grands-comptes\`, le \`viewer\` en voit 0 — "\
"zéro ligne, jamais une erreur" \
	|| fail "lecture par le viewer : $reelles réelles, $vues vues"

# Preuve n° 11 : l'anonyme.
http GET "$API/rest/v1/cards?select=id" -H "apikey: $ANON_KEY" >/dev/null
[ "$(jq 'length' "$CORPS")" = "0" ] \
	&& ok "PREUVE N° 11 : un anonyme lit zéro ligne, sans erreur (ligne q)" \
	|| fail "l'anonyme a lu des cards"

# LE REFUS DU `USING` NE LÈVE AUCUNE ERREUR : il se prouve en relisant la ligne (décision 106).
titre_avant=$(psql_db -c "select title from public.cards where id = '$CARD_MAINTENANCE';")
http PATCH "$API/rest/v1/cards?id=eq.$CARD_MAINTENANCE" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_BIZDEV" \
	-H 'Content-Type: application/json' -d '{"title":"tst-crm040-usurpe"}' >/dev/null
titre_apres=$(psql_db -c "select title from public.cards where id = '$CARD_MAINTENANCE';")
[ "$titre_avant" = "$titre_apres" ] \
	&& ok "ligne r — le \`USING\` FILTRE : aucune erreur, aucune ligne touchée, la card est relue "\
"inchangée (décision 106)" \
	|| fail "la card de maintenance a été modifiée : « $titre_avant » → « $titre_apres »"

titre "6. La garde d'archivage d'un nœud occupé — INC-031, décision 111"

noeud_occupe=$(psql_db -c "select id from public.workflow_nodes_catalog
                            where workspace_id = '$WS_SEED' and key = 'relance';")
code=$(http PATCH "$API/rest/v1/workflow_nodes_catalog?id=eq.$noeud_occupe" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_ADMIN" \
        -H 'Content-Type: application/json' -d '{"archived_at":"2026-05-01T10:00:00Z"}')
message=$(jq -r '.message // empty' "$CORPS")
[ "$code" = "403" ] && printf '%s' "$message" | grep -q 'node_occupied' \
	&& ok "ligne w — archiver un nœud qu'une card ACTIVE occupe rend 403 / node_occupied" \
	|| fail "archivage d'un nœud occupé : $code / « $message »"

[ "$(psql_db -c "select count(*) from public.workflow_nodes_catalog
                  where id = '$noeud_occupe' and archived_at is null;")" = "1" ] \
	&& ok "et le nœud est relu ACTIF : le refus n'a rien laissé passer" \
	|| fail "le nœud a été archivé malgré le refus"

# « Active » a une définition, et elle compte. Depuis CRM-046, chaque étape officielle porte une
# card active, `livre` comprise : la contre-épreuve utilise donc un nœud, une étape et une card
# ARCHIVÉE jetables, sans altérer les données de démonstration ni supposer l'absence de données
# utilisateur sur un nœud officiel.
psql_db -c "insert into public.workflow_nodes_catalog
	              (id, workspace_id, key, label, kind, color, position)
	            values ('$NOEUD_LIBRE', '$WS_SEED', 'tst-crm040-libre', 'Libre CRM-040',
	                    'open', 'neutral', 999);
	            insert into public.workflow_steps
	              (id, workflow_id, workspace_id, node_id, position, is_initial)
	            values ('$ETAPE_LIBRE', '$WF_GLOBAL', '$WS_SEED', '$NOEUD_LIBRE', 999, false);
	            begin;
	            insert into public.cards (id, workspace_id, title)
	            values ('$CARD_NOEUD_LIBRE', '$WS_SEED', 'tst-crm040-noeud-libre');
	            insert into public.card_placements
	              (card_id, workspace_id, channel_id, workflow_id, current_step_id, archived_at)
	            values ('$CARD_NOEUD_LIBRE', '$WS_SEED', '$CH_GRANDS_COMPTES', '$WF_GLOBAL', '$ETAPE_LIBRE',
	                    '2026-05-01T09:00:00Z');
	            commit;" >/dev/null
code=$(http PATCH "$API/rest/v1/workflow_nodes_catalog?id=eq.$NOEUD_LIBRE" \
	        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_ADMIN" \
	        -H 'Content-Type: application/json' -d '{"archived_at":"2026-05-01T10:00:00Z"}')
[ "$code" = "204" ] \
	&& ok "ligne x — un nœud dont les seules cards sont ARCHIVÉES reste archivable : « active » a "\
"une définition (§5)" \
	|| fail "archivage d'un nœud libre : $code, attendu 204"
psql_db -c "delete from public.cards where title = 'tst-crm040-noeud-libre';
	            delete from public.workflow_steps where id = '$ETAPE_LIBRE';
	            delete from public.workflow_nodes_catalog where id = '$NOEUD_LIBRE';" >/dev/null

titre "7. Cycle de vie et absence de suppression — §4"

code=$(creer "$T_ADMIN" 'tst-crm040-cycle')
carte_cycle=$(jq -r '. // empty' "$CORPS")
# `CRM-111` T2.3.2 : archiver est un geste sur le RATTACHEMENT de l'affaire (docs/SPEC-rattachements.md §5).
code=$(http PATCH "$API/rest/v1/card_placements?card_id=eq.$carte_cycle" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_ADMIN" \
        -H 'Content-Type: application/json' -d '{"archived_at":"2026-05-01T10:00:00Z"}')
[ "$code" = "204" ] && ok "ligne t — l'archivage d'une card est accepté" \
	|| fail "archivage d'une card : $code"

code=$(http DELETE "$API/rest/v1/cards?id=eq.$carte_cycle" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_ADMIN")
[ "$code" = "403" ] && ok "ligne v — \`DELETE\` est refusé : aucun privilège, aucune suppression "\
"physique, même pour une administratrice" \
	|| fail "DELETE sur une card : $code, attendu 403"

titre "8. Le seed est conforme et convergent — §9"

# RETOURNÉE LE 2026-08-21 — INC-191, décision 497. Cette assertion comparait l'état des fixtures à
# « 14/1/1/14 ». Trois de ces quatre nombres n'étaient qu'une même population recomptée ; le
# quatrième — les adresses distinctes — portait seul une propriété du produit. En figeant les
# quatre ensemble, le contrôle rougissait dès qu'une unité ultérieure seedait une affaire de plus,
# ce qu'a fait la cinquième tranche de `CRM-077` avec `…0cf` : MESURÉ le 2026-08-21, « 15/1/1/15 ».
#
# Les trois membres sont séparés, et chacun mesure désormais ce qu'il prétend mesurer.
#
# 1. L'UNICITÉ DES ADRESSES est le seul invariant de produit du lot, et c'est celui sur lequel
#    `docs/SCHEMA.md` §5 fonde la non-devinabilité : deux cards ne partagent jamais leur
#    `email_local_part`. Écrit en comparaison de deux comptes, il ne porte aucun littéral et ne peut
#    pas se refiger.
etat=$(psql_db -c "select count(*) || '/' || count(distinct email_local_part)
                     from public.cards
                    where id::text like '5eed0000-0000-4000-8000-0000000000c%';")
[ "${etat%/*}" = "${etat#*/}" ] \
	&& ok "les ${etat%/*} fixtures portent ${etat#*/} adresses DISTINCTES : aucune collision" \
	|| fail "collision d'adresses dans les fixtures : « $etat »"

# 2. LES DEUX ÉTATS EXCEPTIONNELS SONT NOMMÉS PAR LEUR IDENTIFIANT, et non comptés. Les scénarios
#    de ce harnais désignent `…0c8` et `…0c9` ; ce sont eux qui doivent porter l'archivage et la
#    corbeille, et un compte de « une archivée » resterait vert si l'archivage passait sur une autre
#    ligne.
[ "$(psql_db -c "select count(*) from public.card_placements
                  where card_id = '5eed0000-0000-4000-8000-0000000000c8' and archived_at is not null;")" = "1" ] \
	&& ok "\`…0c8\` est bien la card ARCHIVÉE des fixtures" \
	|| fail "\`…0c8\` n'est plus archivée : les scénarios d'archivage perdent leur objet"
[ "$(psql_db -c "select count(*) from public.cards
                  where id = '5eed0000-0000-4000-8000-0000000000c9' and deleted_at is not null;")" = "1" ] \
	&& ok "\`…0c9\` est bien la card en CORBEILLE des fixtures" \
	|| fail "\`…0c9\` n'est plus en corbeille : les scénarios de corbeille perdent leur objet"

# 3. LA POPULATION est comparée à l'instantané d'ouverture, et non à un nombre écrit ici : ce que
#    la section prétend tenir est « le seed est convergent », c'est-à-dire que CE harnais le rend
#    tel qu'il l'a trouvé — il crée des cards de sonde, et une purge de sortie incomplète est
#    exactement ce que ce contrôle doit voir.
[ "$(psql_db -c "select count(*) from public.cards where id::text like '5eed0000-0000-4000-8000-0000000000c%';")" = "$FIXTURES_A_L_OUVERTURE" ] \
	&& ok "les $FIXTURES_A_L_OUVERTURE fixtures seedées sont intactes : ce harnais n'en a ni créé ni détruit" \
	|| fail "la population des fixtures a changé pendant ce harnais"

[ "$(psql_db -c "select count(*) from public.cards c join public.card_placements cp on cp.card_id = c.id
	                  join public.workflows w on w.id = cp.workflow_id
	                 where c.id in ('5eed0000-0000-4000-8000-0000000000ca',
	                                '5eed0000-0000-4000-8000-0000000000cb')
	                   and cp.channel_id = '5eed0000-0000-4000-8000-000000000031'
	                   and w.derived_from_workflow_id = '5eed0000-0000-4000-8000-000000000051';")" = "2" ] \
	&& ok "deux cards dans \`prospection\`, toutes deux sur le workflow dérivé" \
	|| fail "\`prospection\` ne porte pas exactement ses deux fixtures dérivées"

adresses_avant=$(psql_db -c "select string_agg(email_local_part, ',' order by id)
                               from public.cards
                              where id::text like '5eed0000-0000-4000-8000-0000000000c%';")
./supabase/seed/apply-seed.sh >"${P2ENJOY_TMP:-/tmp}/p2enjoy-seed-rejeu.log" 2>&1 \
	&& ok "le seed se rejoue sans erreur sur une base déjà peuplée de cards" \
	|| fail "le seed échoue au rejeu : la convergence n'est pas acquise — fin du journal du seed : $(tail -n 4 "${P2ENJOY_TMP:-/tmp}/p2enjoy-seed-rejeu.log" | sed 's/\x1b\[[0-9;]*m//g' | tr '\n' ' ')"
adresses_apres=$(psql_db -c "select string_agg(email_local_part, ',' order by id)
                               from public.cards
                              where id::text like '5eed0000-0000-4000-8000-0000000000c%';")
[ "$adresses_avant" = "$adresses_apres" ] \
	&& ok "et les adresses des cards seedées sont **stables** d'un rejeu à l'autre : le seed ne les "\
"envoie jamais, la branche de mise à jour ne les touche donc pas" \
	|| fail "les adresses ont changé au rejeu du seed"

titre "9. Non-complaisance : le harnais échoue-t-il quand le produit se dégrade ?"

# a. La politique de lecture ramenée au cloisonnement par workspace : les droits fins cessent de
#    s'appliquer, et le `viewer` voit ce qu'il ne doit pas voir.
# `CRM-111` T2.4.5 : le channel est celui du rattachement, qui se lit par sa propre politique — c'est elle que la
# dégradation ramène au cloisonnement par espace.
psql_db -c "
	drop policy card_placements_select on public.card_placements;
	create policy card_placements_select on public.card_placements for select to authenticated
		using (app.is_workspace_member(workspace_id));" >/dev/null
http GET "$API/rest/v1/card_placements?channel_id=eq.$CH_GRANDS_COMPTES&select=id" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_VIEWER" >/dev/null
[ "$(jq 'length' "$CORPS")" -gt 0 ] \
	&& ok "dégradation a : politique ramenée à \`is_workspace_member\`, le \`viewer\` voit les cards "\
"de \`grands-comptes\` — le contrôle de la section 5 aurait échoué" \
	|| fail "dégradation a : le viewer ne voit toujours rien, la preuve n° 4 ne prouve pas la RLS"

# b. Le `WITH CHECK` de la mise à jour rendu PERMISSIF : une card peut alors être déplacée VERS un
#    channel interdit.
#
#    La dégradation ne peut pas se contenter de RETIRER la clause. MESURÉ sur la pile :
#    `pg_get_expr(polwithcheck, …)` d'une politique `for update` écrite sans `with check` rend
#    `NULL`, et PostgreSQL **réutilise alors le `USING`** pour juger la nouvelle ligne. Retirer la
#    clause ne dégrade donc rien — c'est ce qui a fait échouer cette dégradation à sa première
#    écriture, et ce qui a corrigé le §6.1 de la spécification.
# `CRM-111` T2.4.5 : déplacer, c'est écrire le channel du RATTACHEMENT ; la dégradation porte sur sa politique.
psql_db -c "
	drop policy card_placements_update on public.card_placements;
	create policy card_placements_update on public.card_placements for update to authenticated
		using (app.can_write_channel(channel_id)) with check (true);" >/dev/null
#
#    RÉVISÉE LE 2026-08-05, ET LA RÉVISION CORRIGE UN CONTRÔLE QUI PASSAIT POUR UNE MAUVAISE RAISON
#    — INC-055, second effet. `channel_id` est fermée au niveau COLONNE depuis `CRM-034`
#    (`0012_move_card.sql` §2.3), qui ne rend nommément que treize colonnes à `authenticated`. Un
#    `PATCH` sur `channel_id` est donc refusé par le PRIVILÈGE, avant que la moindre politique ne
#    soit consultée : cette dégradation ne prouvait plus rien du `WITH CHECK`. Elle ne l'exerçait
#    que parce que ce harnais rejouait `0011` SEUL et rouvrait la table entière — l'état qu'INC-055
#    décrit, et que le runner ne produit jamais.
#
#    Le contrôle est donc écrit EN DEUX TEMPS, ce qui le rend plus fort et non plus faible :
#    d'abord le refus tenu par le seul privilège, ensuite le `WITH CHECK` réellement exercé une
#    fois ce privilège rendu. Le refus est DOUBLE, et chaque barrière est mesurée séparément.
CARD_SONDE=$(psql_db -c "select id from public.cards where title = 'tst-crm040-une';")

code=$(http PATCH "$API/rest/v1/card_placements?card_id=eq.$CARD_SONDE" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_BIZDEV" \
        -H 'Content-Type: application/json' \
        -d "$(jq -nc --arg c "$CH_MAINTENANCE" '{channel_id: $c}')")
[ "$code" = "403" ] \
	&& ok "dégradation b, premier temps : le \`WITH CHECK\` rendu permissif ne suffit PAS — le "\
"privilège de colonne de \`CRM-034\` refuse encore le déplacement. Le refus est double" \
	|| fail "dégradation b : le privilège de colonne ne refuse plus le PATCH de channel_id ($code)"

psql_db -c "grant update (channel_id) on public.card_placements to authenticated;" >/dev/null
code=$(http PATCH "$API/rest/v1/card_placements?card_id=eq.$CARD_SONDE" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_BIZDEV" \
        -H 'Content-Type: application/json' \
        -d "$(jq -nc --arg c "$CH_MAINTENANCE" '{channel_id: $c}')")
[ "$code" != "403" ] \
	&& ok "dégradation b, second temps : les DEUX barrières tombées, la card se déplace vers un "\
"channel interdit ($code) — le contrôle de la ligne s du §8.1 aurait échoué" \
	|| fail "dégradation b : le refus tient avec un \`WITH CHECK\` permissif ET le privilège rendu"
psql_db -c "update public.card_placements set channel_id = '$CH_GRANDS_COMPTES' where card_id = '$CARD_SONDE';" >/dev/null 2>&1 || true

# c. La garde d'archivage retirée : un nœud occupé devient archivable.
psql_db -c "drop trigger workflow_nodes_catalog_refuser_archivage_occupe
              on public.workflow_nodes_catalog;" >/dev/null
code=$(http PATCH "$API/rest/v1/workflow_nodes_catalog?id=eq.$noeud_occupe" \
        -H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_ADMIN" \
        -H 'Content-Type: application/json' -d '{"archived_at":"2026-05-01T10:00:00Z"}')
[ "$code" = "204" ] \
	&& ok "dégradation c : garde retirée, un nœud OCCUPÉ s'archive — le contrôle de la section 6 "\
"aurait échoué" \
	|| fail "dégradation c : l'archivage est encore refusé sans la garde ($code)"
psql_db -c "update public.workflow_nodes_catalog set archived_at = null where id = '$noeud_occupe';" \
	>/dev/null

# Restauration par la migration elle-même, puis CONSTAT — jamais supposé.
rejouer_migrations || true
restaure=$(psql_db -c "select
	(select count(*) from pg_policy where polrelid = 'public.card_placements'::regclass
	   and polname = 'card_placements_update'
	   and pg_get_expr(polwithcheck, polrelid) = 'app.can_write_channel(channel_id)')::text || '/' ||
	(select count(*) from pg_trigger where tgrelid = 'public.workflow_nodes_catalog'::regclass
	   and tgname = 'workflow_nodes_catalog_refuser_archivage_occupe')::text;")
[ "$restaure" = "1/1" ] \
	&& ok "restauration constatée : le \`WITH CHECK\` est revenu et la garde d'archivage aussi" \
	|| fail "restauration incomplète : « $restaure », attendu « 1/1 »"

http GET "$API/rest/v1/card_placements?channel_id=eq.$CH_GRANDS_COMPTES&select=id" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $T_VIEWER" >/dev/null
[ "$(jq 'length' "$CORPS")" = "0" ] \
	&& ok "et le \`viewer\` ne voit de nouveau aucune card de \`grands-comptes\`" \
	|| fail "après restauration, le viewer voit encore des cards interdites"

# INC-061, décision 296 : une suite globale ne mesure jamais une base qui porte encore le jeu
# d'essai du harnais. Le trap reste la sécurité d'interruption ; ce ménage explicite est une étape
# de preuve, placée AVANT SQL/API/UI. Le seed est nommément exclu par le préfixe réservé.
menage
residus=$(psql_db -c "select
	(select count(*) from public.cards where title like 'tst-crm040-%') +
	(select count(*) from public.workflow_steps where id = '$ETAPE_LIBRE') +
	(select count(*) from public.workflow_nodes_catalog where id = '$NOEUD_LIBRE');")
[ "${residus:-1}" = "0" ] \
	&& ok "INC-061 : le jeu d'essai est retiré AVANT les suites globales" \
	|| fail "INC-061 : $residus résidu(s) de preuve subsistent avant les suites globales"

titre "10. Suites, tests unitaires et build"

if [ "$RAPIDE" = true ]; then
	printf '  (ignorés : --rapide)\n'
else
	npm run test:sql >/dev/null 2>&1 && ok "npm run test:sql" || fail "npm run test:sql"
	npm run test:unit >/dev/null 2>&1 && ok "npm run test:unit" || fail "npm run test:unit"
	npm run typecheck >/dev/null 2>&1 && ok "npm run typecheck" || fail "npm run typecheck"
	npm run types:check >/dev/null 2>&1 && ok "npm run types:check" || fail "npm run types:check"
	npm run build >/dev/null 2>&1 && ok "npm run build" || fail "npm run build"
	if [ "$SUITES_COMPLETES" = true ]; then
		npm run e2e:api >/dev/null 2>&1 && ok "npm run e2e:api" || fail "npm run e2e:api"
		npm run e2e:ui >/dev/null 2>&1 && ok "npm run e2e:ui" || fail "npm run e2e:ui"
	else
		E2E_PROJETS=api npx playwright test --config e2e/playwright.config.ts --project=api "${SPECS_API_UNITE[@]}" >/dev/null 2>&1 \
			&& ok "e2e:api, specs de l'unité (${#SPECS_API_UNITE[@]})" || fail "e2e:api, specs de l'unité : ${SPECS_API_UNITE[*]}"
		if [ "${#SPECS_UI_UNITE[@]}" -gt 0 ]; then
			E2E_PROJETS=ui npx playwright test --config e2e/playwright.config.ts --project=ui "${SPECS_UI_UNITE[@]}" >/dev/null 2>&1 \
				&& ok "e2e:ui, specs de l'unité (${#SPECS_UI_UNITE[@]})" || fail "e2e:ui, specs de l'unité : ${SPECS_UI_UNITE[*]}"
		fi
	fi
fi

titre "Résultat"
if [ "$failures" -eq 0 ]; then
	printf '  \033[32m%d contrôles, aucune anomalie.\033[0m\n\n' "$checks"
else
	printf '  \033[31m%d contrôles, %d en échec.\033[0m\n\n' "$checks" "$failures"
	exit 1
fi
