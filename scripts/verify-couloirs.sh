#!/usr/bin/env bash
# @verifies CRM-130 (docs/BACKLOG.md) — tranche T4 : le harnais des couloirs du board d'un channel
# @verifies docs/SPEC-couloirs.md §5 (le calcul en base), §6 (le board), §7 (les gestes), §9 (le connecteur), §10 (le jeu de démonstration), §11 (les preuves)
# @verifies docs/SPEC-seed.md §59 (le channel « Couloirs » : dix affaires, quatre couloirs, la répartition 2 / 3 / 1 / 0 / 4, le quatrième replié)
# @verifies docs/SPEC-test-harness.md §7.2 (non-complaisance : une dégradation du jeu fait réellement échouer le constat, restaurée et constatée)
# @verifies docs/JOURNAL.md décisions 1034 (le manuel), 1054 (la lecture par ensemble, migration 0210)
#
# Rejoue les preuves des couloirs :
#
#   1. les fichiers de l'unité sont livrés et portent leur traçabilité (@spec / @verifies CRM-130) ;
#   2. le jeu de démonstration tient le contrat du §59 : le channel « Couloirs » porte dix affaires actives et quatre couloirs,
#      dans l'ordre, de la nature, de la portée et de l'état replié que le §59.1 déclare, et la répartition rendue par la base
#      — `board_lanes` et `board_lane_assignment`, sous le jeton de l'administratrice — est 2 / 3 / 1 / 0, quatre hors couloir ;
#   3. la suite pgTAP des couloirs (`0194`, `0195`, `0196`), la preuve d'API (`e2e/api/couloirs.spec.ts`), les suites unitaires
#      de la webapp et les trois scénarios d'interface (le board, les gestes, le connecteur) sont verts ;
#   4. le harnais est **non complaisant** : le constat du §59 est rejoué sur une base DÉGRADÉE dans une transaction annulée
#      (les rangements manuels et l'état replié retirés) — il doit échouer —, puis sur la base intacte, où il doit réussir.
#
# Ce que ce harnais ne prouve pas, et le dit :
#   - les six outils du connecteur (`mcp/crm_mcp/outils/couloirs.py`) : leurs unitaires et leurs scénarios d'intégration sont
#     ceux de `scripts/verify-mcp.sh` (image `mcp` reconstruite), non rejoués ici ;
#   - le manuel : `scripts/verify-manual.sh` ; la migration appliquée à une base vierge : `scripts/verify-migrations.sh` ;
#   - la campagne COMPLÈTE (quatre paliers, souris et clavier de tout le produit) : celle de la session de livraison
#     (`CLAUDE.md` §12, décision 830).
#
# Le script ne démarre ni n'arrête rien : la pile de développement doit déjà tourner (`./runDev.sh`) et le seed être appliqué
# (`supabase/seed/apply-seed.sh`). Il n'écrit rien en base : la dégradation du §4 vit dans une transaction annulée.
#
# Usage :
#   scripts/verify-couloirs.sh
#   scripts/verify-couloirs.sh --rapide   n'exécute ni Playwright ni le typecheck

set -euo pipefail

cd "$(dirname "$0")/.."

# shellcheck source=scripts/lib/entete.sh
source scripts/lib/entete.sh
# shellcheck source=scripts/lib/node.sh
source scripts/lib/node.sh
node_toolchain_prepare "$PWD/.nvmrc" || exit 1
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)

# `docs/SPEC-seed.md` §2.3 et §59 — les identifiants sont stables, et c'est leur raison d'être.
CAMILLE=5eed0000-0000-4000-8000-000000000011
CHANNEL_COULOIRS=5eed0000-0000-4000-8000-0000000c7041

# Le constat du §59.1 : quatre couloirs dans l'ordre (nom : nature : portée : importé : replié : effectif), puis les affaires hors couloir et le total.
CONSTAT_ATTENDU='À traiter cette semaine:manual:channel:false:false:2 | Négociations:rule:channel:false:false:3 | Prioritaires:rule:track:true:false:1 | Silencieuses depuis 30 jours:rule:channel:false:true:0 || hors couloir 4 / actives 10'

FICHIERS_CODE=(
	supabase/migrations/0209_couloirs.sql
	supabase/migrations/0210_couloirs_lecture_par_ensemble.sql
	supabase/rollback/0209_couloirs.inverse.sql
	supabase/rollback/0210_couloirs_lecture_par_ensemble.inverse.sql
	mcp/crm_mcp/outils/couloirs.py
	webapp/src/lib/couloirs.ts
	webapp/src/lib/couloirs-ecriture.ts
	webapp/src/app/FormulaireCouloir.tsx
	webapp/src/app/ImportCouloir.tsx
	webapp/src/app/MenuCouloirs.tsx
	webapp/src/app/BarreSelection.tsx
	e2e/ui/couloirs-jetable.ts
)
FICHIERS_TEST=(
	supabase/tests/0194_couloirs.test.sql
	supabase/tests/0195_couloirs_deplacement_track.test.sql
	supabase/tests/0196_couloirs_lecture_par_ensemble.test.sql
	e2e/api/couloirs.spec.ts
	e2e/ui/couloirs-board.spec.ts
	e2e/ui/couloirs-gestes.spec.ts
	e2e/ui/connecteur-couloirs.spec.ts
	mcp/tests/test_couloirs.py
	mcp/tests/test_integration_couloirs.py
	webapp/src/lib/couloirs.test.ts
	webapp/src/lib/couloirs-ecriture.test.ts
	webapp/src/app/FormulaireCouloir.test.tsx
	webapp/src/app/ImportCouloir.test.tsx
	webapp/src/app/MenuCouloirs.test.tsx
	webapp/src/app/BoardCouloirsGestes.test.tsx
)
SUITES_UNITE="couloirs couloirs-ecriture FormulaireCouloir ImportCouloir MenuCouloirs BoardCouloirsGestes BarreSelection Board"

RAPIDE=false
while [ $# -gt 0 ]; do
	case "$1" in
		--rapide) RAPIDE=true ;;
		--help|-h) sed -n '2,36p' "$0"; exit 0 ;;
		*) echo "option inconnue « $1 »." >&2; exit 1 ;;
	esac
	shift
done

failures=0
checks=0

ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n\033[1m%s\033[0m\n' "$1"; }

psql_db() { docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA "$@"; }

TRAVAIL=$(mktemp -d)
trap 'rm -rf "$TRAVAIL"' EXIT

# Le constat du §59.1, lu SOUS LE JETON de l'administratrice (la RLS de la personne décide de ce qu'elle lit) ; `degrader` est
# une instruction SQL jouée avant la lecture, dans la même transaction, annulée à la fin.
constat() {
	local degrader="${1:-select 1}"
	psql_db <<SQL
begin;
${degrader};
set local role authenticated;
select set_config('request.jwt.claims', json_build_object('sub', '${CAMILLE}', 'role', 'authenticated')::text, true);
select coalesce((select string_agg(name || ':' || kind || ':' || scope || ':' || is_imported::text || ':' || collapsed::text || ':' || member_count::text, ' | ' order by "position")
                   from public.board_lanes('${CHANNEL_COULOIRS}')), 'aucun couloir')
       || ' || hors couloir ' || (select count(*) from public.board_lane_assignment('${CHANNEL_COULOIRS}') where lane_id is null)
       || ' / actives ' || (select count(*) from public.board_lane_assignment('${CHANNEL_COULOIRS}'));
rollback;
SQL
}

# --- 1. Les fichiers livrés et leur traçabilité --------------------------------------------------

titre "1. Fichiers livrés et traçabilité"

for fichier in "${FICHIERS_CODE[@]}"; do
	if [ ! -f "$fichier" ]; then fail "$fichier est ABSENT"; continue; fi
	if entete_fichier "$fichier" | grep -q '@spec .*CRM-130'; then
		ok "$(basename "$fichier") porte son commentaire @spec CRM-130"
	else
		fail "$(basename "$fichier") ne cite pas CRM-130 dans son commentaire de portée"
	fi
done
for fichier in "${FICHIERS_TEST[@]}"; do
	if [ ! -f "$fichier" ]; then fail "$fichier est ABSENT"; continue; fi
	if entete_fichier "$fichier" | grep -q '@verifies .*CRM-130'; then
		ok "$(basename "$fichier") porte son commentaire @verifies CRM-130"
	else
		fail "$(basename "$fichier") ne cite pas CRM-130 dans son @verifies"
	fi
done

# Les fonctions de lecture n'appellent plus la fonction par rattachement (aucun APPEL `lane_rule_matches(` hors commentaire) : la garde structurelle de la `0210`.
if ! grep -vE '^[[:space:]]*--' supabase/migrations/0210_couloirs_lecture_par_ensemble.sql | grep -q 'lane_rule_matches('; then
	ok "la migration 0210 n'appelle jamais app.lane_rule_matches (lecture par ensemble)"
else
	fail "la migration 0210 appelle encore app.lane_rule_matches : la lecture redevient par rattachement (INC-381)"
fi

# --- 2. Le jeu de démonstration — docs/SPEC-seed.md §59 ------------------------------------------

titre "2. Le jeu de démonstration (§59) : le channel « Couloirs »"

reel=$(constat | tr -d '\r' | tail -n 1)
if [ "$reel" = "$CONSTAT_ATTENDU" ]; then
	ok "le channel « Couloirs » porte quatre couloirs (ordre, nature, portée, import, repli, effectif) et quatre affaires hors couloir sur dix"
else
	fail "le constat du §59.1 diffère :
        attendu : $CONSTAT_ATTENDU
        rendu   : $reel"
fi

# La contre-épreuve du §4 est jouée ici, tout de suite après le constat qu'elle met à l'épreuve.
degrade=$(constat "delete from public.lane_members; update public.channel_lanes set collapsed = false where channel_id = '${CHANNEL_COULOIRS}'" | tr -d '\r' | tail -n 1)
if [ "$degrade" != "$CONSTAT_ATTENDU" ]; then
	ok "NON-COMPLAISANCE : sans rangements manuels ni repli, le constat échoue (« $degrade »)"
else
	fail "NON-COMPLAISANCE : le constat reste vert sur une base dégradée — il ne prouve rien"
fi
apres=$(constat | tr -d '\r' | tail -n 1)
if [ "$apres" = "$CONSTAT_ATTENDU" ]; then
	ok "la base est intacte après la dégradation (transaction annulée) : le constat redevient vert"
else
	fail "la dégradation a LAISSÉ la base modifiée : $apres"
fi

# Aucune preuve n'a laissé de reste (docs/SPEC-seed.md §59.4) : les gestes qui écrivent travaillent sur un channel JETABLE, retiré avec ses affaires et ses couloirs
# préfixés (« ZZ 130 ») ; une base où il en reste un a été laissée par une preuve interrompue, et le constat ci-dessus n'en répond plus.
restes=$(psql_db -c "select (select count(*) from public.channels where slug like 'essai-couloirs%') + (select count(*) from public.lanes where name like 'ZZ 130%')")
if [ "${restes:-1}" = "0" ]; then
	ok "aucun reste de preuve : ni channel jetable « essai-couloirs », ni couloir préfixé « ZZ 130 » (§59.4)"
else
	fail "$restes reste(s) de preuve (channel jetable ou couloir « ZZ 130 ») : une preuve interrompue a laissé la base modifiée"
fi

# Rien n'a été forgé à la main : les trois tables ne sont écrites que par les fonctions (§59.2), constaté par les créateurs.
hors_fonction=$(psql_db -c "select count(*) from public.lanes where created_by is null")
if [ "${hors_fonction:-1}" = "0" ]; then
	ok "chaque couloir du jeu porte un auteur : il est né par lane_create, non par un insert à la main (§59.2)"
else
	fail "$hors_fonction couloir(s) sans auteur : ils n'ont pas été créés par les fonctions du §5.2"
fi

# --- 3. Les preuves ------------------------------------------------------------------------------

titre "3. Les preuves : pgTAP, API, unitaires, interface"

if scripts/run-sql-tests.sh supabase/tests/0194_couloirs.test.sql supabase/tests/0195_couloirs_deplacement_track.test.sql \
	supabase/tests/0196_couloirs_lecture_par_ensemble.test.sql > "$TRAVAIL/pgtap.log" 2>&1; then
	ok "pgTAP 0194, 0195 et 0196 : vertes (les couloirs, le déplacement d'un track, la lecture par ensemble)"
else
	fail "pgTAP des couloirs : ROUGE — voir $TRAVAIL/pgtap.log"
	cp "$TRAVAIL/pgtap.log" /tmp/verify-couloirs-pgtap.log
fi

# shellcheck disable=SC2086 # la liste des suites est un jeu de motifs de chemin pour Vitest
if npm run test:unit --silent -- $SUITES_UNITE > "$TRAVAIL/unit.log" 2>&1; then
	ok "unitaires de la webapp (couloirs, formulaire, import, menu, barre de sélection, board) : verts"
else
	fail "unitaires de la webapp : ROUGES — voir $TRAVAIL/unit.log"
	cp "$TRAVAIL/unit.log" /tmp/verify-couloirs-unit.log
fi

if [ "$RAPIDE" = true ]; then
	printf '  \033[33mIGNORÉ\033[0m preuves Playwright et typecheck (--rapide)\n'
else
	if E2E_PROJETS=api npx playwright test --config e2e/playwright.config.ts --project=api e2e/api/couloirs.spec.ts \
		> "$TRAVAIL/api.log" 2>&1; then
		ok "e2e/api/couloirs.spec.ts : vert contre la pile réelle, jetons des trois profils (refus par requête directe)"
	else
		fail "e2e/api/couloirs.spec.ts : ROUGE — voir $TRAVAIL/api.log"
		cp "$TRAVAIL/api.log" /tmp/verify-couloirs-api.log
	fi

	if E2E_PROJETS=ui npx playwright test --config e2e/playwright.config.ts --project=ui \
		e2e/ui/couloirs-board.spec.ts e2e/ui/couloirs-gestes.spec.ts e2e/ui/connecteur-couloirs.spec.ts \
		> "$TRAVAIL/ui.log" 2>&1; then
		ok "couloirs-board, couloirs-gestes et connecteur-couloirs : verts sur session réelle, souris et clavier, quatre paliers"
	else
		fail "scénarios d'interface des couloirs : ROUGES — voir $TRAVAIL/ui.log"
		cp "$TRAVAIL/ui.log" /tmp/verify-couloirs-ui.log
	fi

	if npm run typecheck > "$TRAVAIL/typecheck.log" 2>&1; then
		ok "npm run typecheck : vert"
	else
		fail "npm run typecheck : ROUGE — voir $TRAVAIL/typecheck.log"
	fi
fi

# --- Verdict -------------------------------------------------------------------------------------

printf '\n'
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%s contrôle(s), aucune anomalie.\033[0m\n' "$checks"
	exit 0
fi
printf '\033[31m%s anomalie(s) sur %s contrôle(s).\033[0m\n' "$failures" "$checks"
exit 1
