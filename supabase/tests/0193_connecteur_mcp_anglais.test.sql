-- @verifies INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot E » du backlog, décisions 992 et 1004) : le connecteur MCP en anglais — les trois tables et leurs colonnes
--           nouvelles, AUCUN ancien nom (tables, colonnes, fonctions, corps de fonction), les contraintes de famille, d'action et d'issue qui refusent
--           l'ancienne valeur et acceptent la nouvelle, la matrice qui lève `22023` pour une ancienne valeur, les privilèges des huit fonctions,
--           le journal des appels toujours en ajout seul et sa purge d'un an qui lit la colonne `created_at`
-- @verifies docs/SPEC-mcp.md §19 ; docs/SCHEMA.md « Migration `0208` » ; docs/DAT.md §12 bis (règles 1 à 6) ; docs/JOURNAL.md décision 1004 ; CLAUDE.md §10
--
-- La CONVERSION des valeurs (droits et lignes de journal posés dans l'ancien état, relus dans le nouveau) n'est pas rejouable ici : la migration est
-- appliquée. Elle est prouvée à l'application, sur une copie jetable posée dans l'ancien état (`docs/PROD_MIGRATIONS.md` §2.88 ; décision 1004).
-- Les fonctions du registre elles-mêmes sont éprouvées par `0085_connecteur_mcp.test.sql`.

begin;

create extension if not exists pgtap with schema extensions;

select plan(41);

-- 1. Les tables : les nouvelles existent, les anciennes ont disparu.
select has_table('public', 'mcp_accounts', 'la table des comptes porte son nom anglais');
select has_table('public', 'mcp_grants', 'la matrice porte son nom anglais');
select has_table('public', 'mcp_calls', 'le journal des appels porte son nom anglais');
select is((select pg_catalog.count(*)::integer from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relname in ('mcp_comptes', 'mcp_droits', 'mcp_journal')),
	0, 'aucune des trois anciennes tables ne subsiste');

-- 2. Les colonnes.
select columns_are('public', 'mcp_accounts', array['sub', 'email', 'name', 'first_connected_at', 'last_active_at'], 'colonnes des comptes');
select columns_are('public', 'mcp_grants', array['sub', 'workspace_id', 'family', 'action', 'granted_by', 'granted_at'], 'colonnes de la matrice');
select columns_are('public', 'mcp_calls', array['id', 'sub', 'tool', 'workspace_id', 'outcome', 'duration_ms', 'created_at'], 'colonnes du journal des appels');

-- 3. Les fonctions : les huit nouvelles, aucune des anciennes.
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname in ('mcp_is_allowed', 'mcp_register_account', 'mcp_account_state', 'mcp_log_call',
                                                          'mcp_list_accounts', 'mcp_account', 'mcp_set_grants', 'mcp_list_calls')),
	8, 'les huit fonctions portent leurs noms anglais');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname in ('mcp_autorise', 'mcp_inscrire_compte', 'mcp_etat_compte', 'mcp_journaliser',
                                                          'mcp_comptes_liste', 'mcp_compte', 'mcp_poser_droits', 'mcp_journal_liste')),
	0, 'aucune des huit anciennes fonctions ne subsiste (aucun alias)');
select is((select pg_catalog.count(*)::integer from pg_proc p
            where p.prosrc ~ '\m(mcp_comptes|mcp_droits|mcp_journal|mcp_autorise|mcp_compte|mcp_comptes_liste|mcp_etat_compte|mcp_inscrire_compte|mcp_journaliser|mcp_poser_droits|mcp_journal_liste)\M'),
	0, 'le corps d''aucune fonction ne cite un ancien nom du registre');

-- 4. Les paramètres et les colonnes de retour.
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname = 'mcp_set_grants'),
	'p_sub uuid, p_ws uuid, p_grants jsonb', 'mcp_set_grants : p_grants');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname = 'mcp_log_call'),
	'p_sub uuid, p_tool text, p_ws uuid, p_outcome text, p_duration_ms integer', 'mcp_log_call : p_tool, p_outcome, p_duration_ms');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname = 'mcp_list_calls'),
	'p_sub uuid, p_outcome text, p_before bigint, p_limit integer', 'mcp_list_calls : p_outcome, p_before, p_limit');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname = 'mcp_list_accounts'),
	'TABLE(sub uuid, name text, email text, first_connected_at timestamp with time zone, last_active_at timestamp with time zone, open_workspaces integer, superadmin boolean, has_profile boolean)',
	'mcp_list_accounts rend ses colonnes en anglais');

-- 5. Les contraintes de liste fermée : l'ancienne valeur est refusée, la nouvelle acceptée.
select throws_ok(
	$$insert into public.mcp_grants (sub, workspace_id, family, action) values ('5eed0000-0000-4000-8000-000000000012', '5eed0000-0000-4000-8000-000000000001', 'affaires', 'read')$$,
	'23514', null, 'l''ancienne famille « affaires » est refusée');
select throws_ok(
	$$insert into public.mcp_grants (sub, workspace_id, family, action) values ('5eed0000-0000-4000-8000-000000000012', '5eed0000-0000-4000-8000-000000000001', 'cards', 'consulter')$$,
	'23514', null, 'l''ancienne action « consulter » est refusée');
select lives_ok(
	$$insert into public.mcp_grants (sub, workspace_id, family, action) values ('5eed0000-0000-4000-8000-000000000012', '5eed0000-0000-4000-8000-000000000001', 'cards', 'read')
	  on conflict do nothing$$,
	'la famille « cards » et l''action « read » sont acceptées');
select throws_ok(
	$$select public.mcp_log_call('5eed0000-0000-4000-8000-000000000012', 'crm_workspace_list', null, 'refus_matrice', 1)$$,
	'23514', null, 'l''ancienne issue « refus_matrice » est refusée');
select lives_ok($$select public.mcp_log_call('5eed0000-0000-4000-8000-000000000012', 'crm_workspace_list', null, 'matrix_denied', 1)$$, 'l''issue « matrix_denied » est acceptée');
select lives_ok($$select public.mcp_log_call('5eed0000-0000-4000-8000-000000000012', 'crm_workspace_list', null, 'crm_denied', 1)$$, 'l''issue « crm_denied » est acceptée');
select lives_ok($$select public.mcp_log_call('5eed0000-0000-4000-8000-000000000012', 'crm_workspace_list', null, 'error', 1)$$, 'l''issue « error » est acceptée');
select lives_ok($$select public.mcp_log_call('5eed0000-0000-4000-8000-000000000012', 'crm_workspace_list', null, 'too_large', 1)$$, 'l''issue « too_large » est acceptée');

-- 6. La matrice : une ancienne valeur lève 22023, jamais `false`.
select throws_ok($$select public.mcp_is_allowed('5eed0000-0000-4000-8000-000000000001', 'affaires', 'read')$$, '22023', 'famille_inconnue',
	'mcp_is_allowed : l''ancienne famille lève 22023');
select throws_ok($$select public.mcp_is_allowed('5eed0000-0000-4000-8000-000000000001', 'cards', 'consulter')$$, '22023', 'action_inconnue',
	'mcp_is_allowed : l''ancienne action lève 22023');
select is(public.mcp_is_allowed('5eed0000-0000-4000-8000-000000000001', 'cards', 'read'), false,
	'mcp_is_allowed : sans identité, une valeur nouvelle rend false');

-- 7. L'état d'un compte : les clés de la réponse.
select ok(exists (select 1 from pg_catalog.jsonb_array_elements(public.mcp_account_state('5eed0000-0000-4000-8000-000000000012', false) -> 'grants') g
                   where g ->> 'family' = 'cards' and g ->> 'action' = 'read'),
	'mcp_account_state rend `grants`, chaque case porte `family` et `action`');
select ok(not (public.mcp_account_state('5eed0000-0000-4000-8000-000000000012', false) ? 'droits'), 'mcp_account_state ne rend plus `droits`');

-- 8. Le journal des appels reste en ajout seul, et sa purge d'un an lit `created_at`.
select has_trigger('public', 'mcp_calls', 'mcp_calls_refuse_change', 'le déclencheur d''ajout seul porte son nom anglais');
select has_trigger('public', 'mcp_calls', 'mcp_calls_refuse_truncate', 'le déclencheur de la troncature porte son nom anglais');
select hasnt_trigger('public', 'mcp_calls', 'mcp_journal_refuse_change', 'l''ancien déclencheur n''existe plus');
select hasnt_trigger('public', 'mcp_calls', 'mcp_journal_refuse_truncate', 'l''ancien déclencheur de troncature n''existe plus');
select throws_ok($$update public.mcp_calls set outcome = 'ok' where id = (select max(id) from public.mcp_calls)$$, 'P0001', 'audit_log_immutable',
	'une ligne du journal ne se modifie pas');
select throws_ok($$delete from public.mcp_calls where id = (select max(id) from public.mcp_calls)$$, 'P0001', 'audit_log_immutable',
	'une ligne récente du journal ne se supprime pas');
insert into public.mcp_calls (sub, tool, workspace_id, outcome, duration_ms, created_at)
values ('5eed0000-0000-4000-8000-000000000012', 'tst_0193_ancien', null, 'ok', 1, pg_catalog.now() - interval '2 years');
select app.purge_audit_logs();
select is((select pg_catalog.count(*)::integer from public.mcp_calls where tool = 'tst_0193_ancien'), 0,
	'la purge d''un an efface la ligne de plus d''un an : le déclencheur lit `created_at`');
select ok((select pg_catalog.count(*) from public.mcp_calls where tool = 'crm_workspace_list') >= 4, 'les lignes récentes restent');

-- 9. Les privilèges, ceux des fonctions d'avant ; les tables, fermées à l'API.
select is(
	(select pg_catalog.string_agg(p.proname || ':' || has_function_privilege('authenticated', p.oid, 'execute')::text || ':' || has_function_privilege('service_role', p.oid, 'execute')::text, ',' order by p.proname)
	   from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname in ('mcp_is_allowed', 'mcp_register_account', 'mcp_account_state', 'mcp_log_call', 'mcp_list_accounts', 'mcp_account', 'mcp_set_grants', 'mcp_list_calls')),
	'mcp_account:true:true,mcp_account_state:false:true,mcp_is_allowed:true:false,mcp_list_accounts:true:true,mcp_list_calls:true:true,mcp_log_call:false:true,mcp_register_account:false:true,mcp_set_grants:true:true',
	'privilèges des huit fonctions : ceux d''avant');
select is(
	(select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname like 'mcp\_%' and has_function_privilege('anon', p.oid, 'execute')),
	0, 'aucune fonction mcp_* n''est ouverte à anon');
select is(
	(select pg_catalog.bool_or(has_table_privilege(r, t, 'select'))::text
	   from unnest(array['anon', 'authenticated']) r, unnest(array['public.mcp_accounts', 'public.mcp_grants', 'public.mcp_calls']) t),
	'false', 'les trois tables restent fermées à l''API');

-- 10. Les index portent le nom de leur table.
select ok(exists (select 1 from pg_indexes where schemaname = 'public' and tablename = 'mcp_grants' and indexname = 'mcp_grants_by_workspace'), 'index mcp_grants_by_workspace');
select ok(exists (select 1 from pg_indexes where schemaname = 'public' and tablename = 'mcp_calls' and indexname = 'mcp_calls_recent'), 'index mcp_calls_recent');
select ok(exists (select 1 from pg_indexes where schemaname = 'public' and tablename = 'mcp_calls' and indexname = 'mcp_calls_by_account'), 'index mcp_calls_by_account');

select * from finish();
rollback;
