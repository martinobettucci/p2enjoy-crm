#!/usr/bin/env bash
# @verifies CRM-101 (docs/BACKLOG.md) — tranche T4 : le harnais de la plateforme
# @verifies docs/SPEC-plateforme.md §2 à §9 ; docs/SCHEMA.md §1 bis ; docs/DESIGN_SYSTEM.md §5.56 ;
#           docs/SPEC-seed.md §19 ; CLAUDE.md §10 (refus prouvés hors interface), §15, §18 (preuves non complaisantes)
# @verifies CRM-123 (docs/BACKLOG.md) — tranche T2 : `platform_list_workspaces` est désormais définie par `0144`
#           (docs/SPEC-cards.md §3.6 point 7) ; sa dégradation extrait son bloc de cette migration
#
# Rejoue les preuves de la plateforme sur la pile de développement, puis DÉGRADE réellement la base et exige que les
# preuves rougissent, avant de la restaurer et de CONSTATER la restauration par une empreinte du catalogue.
#
#   1. traçabilité : chaque fichier de l'unité porte son `@spec` ou son `@verifies` ;
#   2. le catalogue, MESURÉ : tables fermées, fonctions `SECURITY DEFINER` à `search_path` vide, `anon` exclu ;
#   3. le seed : Sabine Plateforme, seule superadministratrice, sans appartenance ;
#   4. les suites : pgTAP (0003, 0070, 0084), unitaires (webapp et fonction `session`), API, interface ;
#   5. trois dégradations réelles de la migration — garde, amorçage unique, dernier superadministrateur —, chacune
#      rouge, puis la restauration constatée.
#
# Le script ne démarre ni n'arrête rien : la pile doit tourner (`./runDev.sh`) et le seed être appliqué.
#
# Usage :
#   scripts/verify-plateforme.sh             tout
#   scripts/verify-plateforme.sh --rapide    sans les preuves Playwright (API et interface), et le dit
#   scripts/verify-plateforme.sh --help

set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=scripts/lib/entete.sh
source scripts/lib/entete.sh

# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# shellcheck source=scripts/lib/node.sh
source scripts/lib/node.sh
node_toolchain_prepare "$PWD/.nvmrc" || exit 1

RAPIDE=false
for argument in "$@"; do
	case "$argument" in
		--rapide) RAPIDE=true ;;
		--help | -h)
			sed -n '/^# Usage :/,/^$/p' "${BASH_SOURCE[0]}" | sed 's/^#\{0,1\} \{0,1\}//'
			exit 0
			;;
		*)
			echo "option inconnue : $argument" >&2
			exit 2
			;;
	esac
done

checks=0
failures=0
ok() { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n\033[1m%s\033[0m\n' "$1"; }

MIGRATION=supabase/migrations/0089_plateforme.sql
SUITE=supabase/tests/0084_plateforme.test.sql
psql_base() { docker exec -i "$(conteneur db)" psql -U postgres -v ON_ERROR_STOP=1 -qAt "$@"; }
appliquer() { psql_base -q <"$1" >/dev/null 2>&1; }
suite_verte() { scripts/run-sql-tests.sh "$SUITE" >/dev/null 2>&1; }
empreinte() {
	# Les définitions, et le droit d'EXÉCUTION de chaque rôle — non le texte des ACL. MESURÉ le 2026-10-20 : après le
	# runner, `app.is_superadmin()` porte `postgres, authenticated, service_role` ; après une réapplication par `psql`,
	# `postgres, service_role, authenticated`. Même ensemble de droits, ordre différent : une empreinte sur le texte
	# déclarait une restauration fausse là où le catalogue était équivalent.
	psql_base -c "select md5(string_agg(p.oid::regprocedure::text || pg_get_functiondef(p.oid)
	                || (select string_agg(r || ':' || has_function_privilege(r, p.oid, 'execute')::text, ',' order by r)
	                      from unnest(array['anon', 'authenticated', 'service_role']) r), '|' order by p.oid::regprocedure::text))
	                from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	               where (n.nspname = 'public' and (p.proname = any (array['platform_list_workspaces','platform_create_workspace','platform_update_workspace','platform_delete_workspace','platform_list_members','platform_set_member','platform_remove_member','platform_list_invitations','platform_create_invitation','platform_remove_invitation','platform_list_profiles','platform_list_superadmins','platform_set_superadmin','platform_list_events','platform_list_users','platform_list_tracks']) or p.proname in ('is_superadmin', 'open_sso_session', 'open_server_session', 'renew_server_session')))
	                  or (n.nspname = 'app' and (p.proname like '%superadmin%' or p.proname = any (array['platform_list_workspaces','platform_create_workspace','platform_update_workspace','platform_delete_workspace','platform_list_members','platform_set_member','platform_remove_member','platform_list_invitations','platform_create_invitation','platform_remove_invitation','platform_list_profiles','platform_list_superadmins','platform_set_superadmin','platform_list_events','platform_list_users','platform_list_tracks'])))"
}

printf '\033[1mPreuves de CRM-101 — la plateforme et son superadministrateur\033[0m\n'

titre '1. Traçabilité'
for fichier in "$MIGRATION" "$SUITE" webapp/src/lib/plateforme.ts webapp/src/lib/plateforme.test.ts \
	webapp/src/app/Plateforme.tsx webapp/src/app/PlateformeEspaces.tsx webapp/src/app/PlateformeEspace.tsx \
	webapp/src/app/PlateformeSuperadmins.tsx webapp/src/app/PlateformeJournal.tsx webapp/src/app/RecherchePersonne.tsx \
	webapp/src/app/presentation-plateforme.ts webapp/src/app/Plateforme.test.tsx webapp/src/app/PlateformeUtilisateurs.tsx \
	webapp/src/app/TableauMembres.tsx webapp/src/app/BlocAttentes.tsx \
	supabase/migrations/0093_plateforme_utilisateurs.sql e2e/api/plateforme.spec.ts \
	e2e/ui/plateforme.spec.ts; do
	if entete_fichier "$fichier" | grep -Eq '@(spec|verifies) CRM-101'; then ok "$fichier cite CRM-101"; else fail "$fichier ne cite pas CRM-101"; fi
done

titre '2. Le catalogue, mesuré'
[ "$(psql_base -c "select count(*) from pg_class where oid in ('public.superadmins'::regclass, 'public.platform_events'::regclass) and relrowsecurity")" = 2 ] \
	&& ok 'RLS activée sur superadmins et platform_events' || fail 'RLS absente d’une des deux tables'
[ "$(psql_base -c "select count(*) from pg_policies where tablename in ('superadmins', 'platform_events')")" = 0 ] \
	&& ok 'aucune politique : aucune lecture ni écriture par l’API' || fail 'une politique ouvre une table fermée'
[ "$(psql_base -c "select bool_or(has_table_privilege(r, t, 'select') or has_table_privilege(r, t, 'insert'))::text from unnest(array['anon','authenticated']) r, unnest(array['public.superadmins','public.platform_events']) t")" = false ] \
	&& ok 'aucun privilège client sur les deux tables' || fail 'un rôle client garde un privilège'
[ "$(psql_base -c "select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = any (array['platform_list_workspaces','platform_create_workspace','platform_update_workspace','platform_delete_workspace','platform_list_members','platform_set_member','platform_remove_member','platform_list_invitations','platform_create_invitation','platform_remove_invitation','platform_list_profiles','platform_list_superadmins','platform_set_superadmin','platform_list_events','platform_list_users','platform_list_tracks']) and p.prosecdef and p.proconfig @> array['search_path=\"\"'] and has_function_privilege('authenticated', p.oid, 'execute') and not has_function_privilege('anon', p.oid, 'execute')")" = 16 ] \
	&& ok 'seize fonctions platform_* : SECURITY DEFINER, search_path vide, authenticated seul (CRM-101 T6 : platform_list_users)' \
	|| fail 'une fonction platform_* s’écarte de sa forme'

titre '3. Le seed'
[ "$(psql_base -c "select string_agg(sub::text, ',') from superadmins")" = '5eed0000-0000-4000-8000-000000000018' ] \
	&& ok 'Sabine Plateforme est la seule superadministratrice' || fail 'le drapeau du seed n’est pas celui attendu (seed appliqué ?)'
[ "$(psql_base -c "select count(*) from workspace_members where user_id = '5eed0000-0000-4000-8000-000000000018'")" = 0 ] \
	&& ok 'elle n’a aucune appartenance' || fail 'la superadministratrice du seed a une appartenance'
# RÉVISÉ PAR `INC-286` lot 2 : le contrôle attendait UN espace (CRM-005) ; le seed en porte DEUX depuis `CRM-161` T2.b (docs/SPEC-seed.md §55,
# e2e/api/plateforme.spec.ts) — il était périmé avant ce lot.
[ "$(psql_base -c "select count(*) from workspaces")" = 2 ] \
	&& ok 'le seed porte ses deux espaces (CRM-161 T2.b, docs/SPEC-seed.md §55)' || fail 'le seed ne porte pas ses deux espaces'

titre '4. Les suites'
if scripts/run-sql-tests.sh supabase/tests/0003_seed_socle.test.sql supabase/tests/0070_sessions_serveur.test.sql "$SUITE" >/dev/null 2>&1; then
	ok 'pgTAP : 0003, 0070 et 0084 vertes'
else
	fail 'pgTAP : une des suites 0003, 0070, 0084 est rouge'
fi
if npm run test:unit -- webapp/src/lib/plateforme.test.ts webapp/src/app/Plateforme.test.tsx supabase/functions/session supabase/functions/main >/dev/null 2>&1; then
	ok 'unitaires : la plateforme, la fonction session et l’environnement des fonctions'
else
	fail 'unitaires : une preuve est rouge'
fi
if [ "$RAPIDE" = true ]; then
	printf '  \033[33mOMIS\033[0m  preuves Playwright (API et interface) : --rapide\n'
else
	npm run e2e:api -- e2e/api/plateforme.spec.ts >/dev/null 2>&1 && ok 'API : e2e/api/plateforme.spec.ts' || fail 'API : e2e/api/plateforme.spec.ts rouge'
	npm run e2e:ui -- e2e/ui/plateforme.spec.ts >/dev/null 2>&1 && ok 'interface : e2e/ui/plateforme.spec.ts' || fail 'interface : e2e/ui/plateforme.spec.ts rouge'
fi

titre '5. Dégradations réelles, puis restauration constatée'
AVANT=$(empreinte)
TRAVAIL=$(mktemp -d)
# RÉVISÉ LE 2026-10-25 (décision 704, INC-309, famille d'INC-289). La dégradation appliquait une copie modifiée de `0089`
# ENTIÈRE, et la restauration `0089` entière, par un `psql` sans arrêt à la première erreur. Depuis `0099`, qui recrée
# `platform_list_invitations` avec un type de retour élargi, `0089` ne se rejoue plus (« cannot change return type ») : elle
# s'appliquait EN PARTIE jusqu'à ce refus, et le harnais laissait derrière lui une base que `0089` seule ne produit pas
# — mesuré : `verify-preferences-notifications.sh`, lancé juste après, rougissait dès sa suite pgTAP, et rend 62/62
# seul sur une base reconstruite. Les trois fonctions dégradées ne sont définies QUE par `0089` : la dégradation
# extrait le seul bloc `create or replace function` qui porte le motif, et la restauration réapplique ce même bloc,
# chacune avec arrêt à la première erreur. Le `trap` restaure les trois blocs, jamais la migration entière.
# RÉVISÉ PAR `CRM-123` (2026-11-01). `0144` recrée `platform_list_workspaces` avec deux colonnes de plus : son bloc se prend
# désormais dans `0144` — le bloc de `0089` ne se rejoue plus sur le type élargi. MESURÉ le même jour : `0143` (`CRM-120`)
# a redéfini `platform_set_superadmin` (son refus 404) ; restauré depuis `0089`, le bloc défaisait `0143`, et
# l'empreinte le dénonçait. Son bloc se prend donc dans `0143`. Seul l'amorçage reste défini par `0089` seule.
appliquer_strict() { psql_base -q -v ON_ERROR_STOP=1 --single-transaction <"$1" >/dev/null 2>&1; }
bloc_de_fonction() {
	# $1 : motif ; $2 : fichier où écrire le bloc d'origine qui le porte ; $3 : la SIGNATURE de la fonction au catalogue.
	# RÉVISÉ PAR `INC-286` lot 2 (`0211`, décision 1071) : le bloc se prend désormais dans le CATALOGUE (`pg_get_functiondef`), jamais dans
	# l'un des fichiers de migration. Les trois fonctions dégradées ont changé de nom ; leur bloc d'origine, dans `0089`, `0143` et `0144`,
	# porte les anciens noms — le réappliquer recréerait une fonction à l'ancien nom (mesuré : la restauration ne rendait plus le catalogue
	# d'avant). Le catalogue est la seule source qui ne vieillit pas : ce qui est restauré est ce qui a été trouvé.
	psql_base -c "select pg_catalog.pg_get_functiondef('$3'::regprocedure) || ';'" >"$2" || return 1
	python3 - "$2" "$1" <<'PY'
import sys
fichier, motif = sys.argv[1:3]
texte = open(fichier, encoding='utf-8').read()
if texte.count(motif) != 1:
    sys.exit(f"motif introuvable ou ambigu : {motif[:60]}")
PY
}
BLOCS_ORIGINE=()
restaurer_blocs() { local bloc; for bloc in "${BLOCS_ORIGINE[@]}"; do appliquer_strict "$bloc"; done; }
trap 'restaurer_blocs; rm -rf "$TRAVAIL"' EXIT

degrader() {
	local nom=$1 avant=$2 apres=$3 signature=$4 origine="$TRAVAIL/origine-$((${#BLOCS_ORIGINE[@]} + 1)).sql"
	if ! bloc_de_fonction "$avant" "$origine" "$signature"; then
		fail "$nom : le motif ne désigne pas un seul bloc de fonction — contrôle non concluant"
		return
	fi
	BLOCS_ORIGINE+=("$origine")
	python3 - "$origine" "$TRAVAIL/degradee.sql" "$avant" "$apres" <<'PY'
import sys
source, cible, avant, apres = sys.argv[1:5]
texte = open(source, encoding='utf-8').read()
open(cible, 'w', encoding='utf-8').write(texte.replace(avant, apres))
PY
	if ! appliquer_strict "$TRAVAIL/degradee.sql"; then
		fail "$nom : la dégradation ne s'applique pas — contrôle non concluant"
		return
	fi
	if suite_verte; then fail "$nom : la suite reste verte — elle ne mord pas"; else ok "$nom : la suite rougit"; fi
	appliquer_strict "$origine" || fail "$nom : le bloc d'origine ne se réapplique pas"
}

degrader 'garde levée sur platform_list_workspaces' $'begin\n\tperform app.require_superadmin();\n\treturn query\n\tselect w.id, w.name' $'begin\n\treturn query\n\tselect w.id, w.name' \
	'public.platform_list_workspaces()'
degrader 'amorçage sans contrôle de table vide' $'\tif exists (select 1 from public.superadmins) then\n\t\treturn false;\n\tend if;\n' '' \
	'app.bootstrap_superadmin(uuid,text,text,text[])'
degrader 'dernier superadministrateur retirable' $'\t\tif (select pg_catalog.count(*) from public.superadmins) <= 1 then' $'\t\tif false then' \
	'public.platform_set_superadmin(uuid,boolean)'

APRES=$(empreinte)
[ "$AVANT" = "$APRES" ] && ok "restauration constatée : empreinte du catalogue identique ($APRES)" || fail 'la restauration n’a pas rendu le catalogue d’avant'
suite_verte && ok 'la suite 0084 est verte après restauration' || fail 'la suite 0084 reste rouge après restauration'

printf '\n'
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%d contrôles, aucune anomalie.\033[0m\n' "$checks"
else
	printf '\033[31m%d contrôles, %d en échec.\033[0m\n' "$checks" "$failures"
	exit 1
fi
