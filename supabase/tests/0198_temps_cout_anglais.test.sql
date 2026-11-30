-- @verifies INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot I » du backlog, décisions 658, 1004, 1050 et 1073) : le temps et le coût du personnel en anglais — les deux tables et
--           leurs colonnes nouvelles, AUCUN ancien nom (tables, colonnes, fonctions, contraintes, index, déclencheurs, politiques, corps de fonction), les sept politiques sous leurs
--           noms nouveaux, les six fonctions d'appui et `public.valued_time` (paramètres, colonnes de réponse, privilèges un par un), le verrou consultatif du plafond qui garde sa chaîne
-- @verifies docs/SPEC-temps.md §12 ; docs/SCHEMA.md « Migration `0212` » ; docs/DAT.md §12 bis (règles 1 à 4 et 7) ; docs/JOURNAL.md décision 1073 ; CLAUDE.md §10
--
-- Le RENOMMAGE (les lignes d'avant, relues dans le nouvel état, à l'empreinte près) n'est pas rejouable ici : la migration est appliquée. Il est prouvé à l'application, sur une copie
-- jetable posée dans l'ancien état (`docs/PROD_MIGRATIONS.md` ; décision 1073). Les règles du domaine elles-mêmes — plafond, versions de coût, valorisation, RLS — sont éprouvées par
-- `0082_saisie_temps`, `0188_temps_valorise_espace` et `0189_plafond_journalier_tous_espaces`, mis à jour aux noms nouveaux dans le même changement.

begin;

create extension if not exists pgtap with schema extensions;

select plan(43);

-- 1. Les tables : les nouvelles existent, les anciennes ont disparu.
select has_table('public', 'time_entries', 'la table des saisies de temps porte son nom anglais');
select has_table('public', 'staff_costs', 'la table des coûts du personnel porte son nom anglais');
select is((select pg_catalog.count(*)::integer from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relname ~ '^(saisies_temps|couts_personnel)'),
	0, 'aucune des deux anciennes tables (ni index, ni séquence) ne subsiste');

-- 2. Les colonnes.
select columns_are('public', 'time_entries',
	array['id', 'workspace_id', 'profile_id', 'worked_on', 'minutes', 'track_id', 'channel_id', 'card_id', 'created_by', 'updated_by', 'created_at', 'updated_at'],
	'colonnes des saisies de temps : `jour` est devenue `worked_on`');
select columns_are('public', 'staff_costs',
	array['id', 'workspace_id', 'profile_id', 'effective_on', 'day_quarter_cost', 'currency', 'created_by', 'created_at'],
	'colonnes des coûts : `date_effet`, `cout_quart` et `devise` sont devenues `effective_on`, `day_quarter_cost` et `currency`');
select col_type_is('public', 'time_entries', 'worked_on', 'date', '`worked_on` est une date');
select col_type_is('public', 'staff_costs', 'day_quarter_cost', 'numeric(10,2)', '`day_quarter_cost` est un nombre (le coût d''un quart de JOURNÉE, 105 minutes)');
select col_default_is('public', 'staff_costs', 'currency', 'EUR', '`currency` garde son défaut « EUR »');

-- 3. Les fonctions : les sept nouvelles, aucune des anciennes.
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where (n.nspname, p.proname) in (('public', 'valued_time'), ('app', 'can_write_time_entry'), ('app', 'time_entries_set_author'), ('app', 'time_entries_enforce_cap'),
                                              ('app', 'staff_costs_before_insert'), ('app', 'staff_costs_before_delete'), ('app', 'staff_costs_refuse_update'))),
	7, 'la fonction publique et les six fonctions d''appui portent leurs noms anglais');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app')
              and p.proname in ('temps_valorise', 'saisie_temps_permise', 'saisies_temps_auteur', 'saisies_temps_plafond', 'couts_personnel_avant_insertion',
                                'couts_personnel_avant_suppression', 'couts_personnel_immuable')),
	0, 'aucune des sept anciennes fonctions ne subsiste (aucun alias)');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app')
              and p.prosrc ~ '\m(couts_personnel|temps_valorise|saisie_temps_permise|cout_quart|date_effet)\M|\msaisies_temps\M(?!:)'),
	0, 'le corps d''aucune fonction ne cite un ancien nom du domaine (hors la chaîne du verrou du plafond)');
select ok((select p.prosrc from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'app' and p.proname = 'time_entries_enforce_cap') like '%''saisies_temps:''%',
	'le verrou consultatif du plafond GARDE sa chaîne (une valeur, non un identifiant : deux verrous ne cohabitent pas pendant un déploiement)');

-- 4. `public.valued_time` : paramètres, colonnes de réponse, nature, privilèges.
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname = 'valued_time'),
	'p_from date, p_to date, p_profile uuid, p_track uuid, p_card uuid', 'valued_time : p_from et p_to');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname = 'valued_time'),
	'TABLE(profile_id uuid, track_id uuid, channel_id uuid, card_id uuid, minutes bigint, amount numeric, currency text, shared boolean, workspace_id uuid)',
	'valued_time rend `amount` et `currency`');
select is((select p.prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'valued_time'),
	false, 'valued_time reste `security invoker` : un montant que l''appelant ne lit pas reste nul');
select is((select p.provolatile::text from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'valued_time'),
	's', 'valued_time reste `stable`');
select ok(has_function_privilege('authenticated', 'public.valued_time(date, date, uuid, uuid, uuid)', 'execute')
          and has_function_privilege('service_role', 'public.valued_time(date, date, uuid, uuid, uuid)', 'execute')
          and not has_function_privilege('anon', 'public.valued_time(date, date, uuid, uuid, uuid)', 'execute'),
	'valued_time, recréée, retrouve ses droits : `authenticated` et `service_role`, jamais `anon`');
select ok(has_function_privilege('authenticated', 'app.can_write_time_entry(uuid, uuid, uuid, uuid, uuid)', 'execute')
          and has_function_privilege('service_role', 'app.can_write_time_entry(uuid, uuid, uuid, uuid, uuid)', 'execute')
          and not has_function_privilege('anon', 'app.can_write_time_entry(uuid, uuid, uuid, uuid, uuid)', 'execute'),
	'can_write_time_entry, renommée, garde ses droits : `authenticated` et `service_role`, jamais `anon`');
select ok(not has_function_privilege('authenticated', 'app.time_entries_enforce_cap()', 'execute')
          and not has_function_privilege('authenticated', 'app.time_entries_set_author()', 'execute')
          and not has_function_privilege('authenticated', 'app.staff_costs_before_insert()', 'execute')
          and not has_function_privilege('authenticated', 'app.staff_costs_before_delete()', 'execute')
          and not has_function_privilege('authenticated', 'app.staff_costs_refuse_update()', 'execute'),
	'les cinq fonctions de déclencheur ne sont exécutables par aucun rôle client');
select is((select p.prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'app' and p.proname = 'time_entries_enforce_cap'),
	true, 'le déclencheur du plafond reste `security definer` (il lit tous les espaces de la personne)');

-- 5. Les politiques RLS : sept, sous leurs noms nouveaux, aucune ancienne.
select policies_are('public', 'time_entries', array['time_entries_select', 'time_entries_insert', 'time_entries_update', 'time_entries_delete'],
	'les quatre politiques des saisies portent leurs noms anglais');
select policies_are('public', 'staff_costs', array['staff_costs_select', 'staff_costs_insert_admin', 'staff_costs_delete_admin'],
	'les trois politiques des coûts portent leurs noms anglais — et aucune politique de mise à jour (une version est immuable)');
select is((select pg_catalog.count(*)::integer from pg_policies where policyname ~ '^(saisies_temps|couts_personnel)'), 0, 'aucune ancienne politique ne subsiste');
select is((select pg_catalog.count(*)::integer from pg_policies where tablename = 'time_entries' and cmd = 'INSERT' and with_check like '%can_write_time_entry%'), 1,
	'la politique d''insertion appelle la fonction renommée (renommée, non recréée : aucun instant sans règle)');
select is((select pg_catalog.count(*)::integer from pg_policies where tablename = 'time_entries' and cmd = 'UPDATE' and with_check like '%can_write_time_entry%'), 1,
	'la politique de mise à jour appelle la fonction renommée');
select is((select relrowsecurity from pg_class where oid = 'public.time_entries'::regclass) and (select relrowsecurity from pg_class where oid = 'public.staff_costs'::regclass),
	true, 'la RLS reste activée sur les deux tables');

-- 6. Les contraintes, les index, les déclencheurs.
select is((select string_agg(conname, ',' order by conname) from pg_constraint where conrelid = 'public.time_entries'::regclass),
	'time_entries_card_fkey,time_entries_channel_fkey,time_entries_created_by_fkey,time_entries_minutes_check,time_entries_pkey,time_entries_profile_id_fkey,time_entries_target_check,time_entries_track_fkey,time_entries_updated_by_fkey,time_entries_workspace_id_fkey',
	'les dix contraintes des saisies portent leurs noms anglais (dont les clés étrangères que la webapp et le connecteur nomment)');
select is((select string_agg(conname, ',' order by conname) from pg_constraint where conrelid = 'public.staff_costs'::regclass),
	'staff_costs_created_by_fkey,staff_costs_currency_check,staff_costs_day_quarter_cost_check,staff_costs_pkey,staff_costs_profile_id_fkey,staff_costs_version_key,staff_costs_workspace_id_fkey',
	'les sept contraintes des coûts portent leurs noms anglais');
select is((select string_agg(indexname, ',' order by indexname) from pg_indexes where schemaname = 'public' and tablename = 'time_entries'),
	'time_entries_card_key,time_entries_channel_key,time_entries_pkey,time_entries_track_key,time_entries_workspace_worked_on_idx',
	'les index des saisies portent leurs noms anglais');
select triggers_are('public', 'time_entries', array['time_entries_set_author', 'time_entries_enforce_cap', 'time_entries_set_updated_at'], 'les trois déclencheurs des saisies portent leurs noms anglais');
select triggers_are('public', 'staff_costs', array['staff_costs_before_insert', 'staff_costs_before_delete', 'staff_costs_refuse_update'], 'les trois déclencheurs des coûts portent leurs noms anglais');
select is((select p.proname from pg_trigger g join pg_proc p on p.oid = g.tgfoid where g.tgrelid = 'public.time_entries'::regclass and g.tgname = 'time_entries_enforce_cap'),
	'time_entries_enforce_cap', 'le déclencheur du plafond appelle la fonction renommée, de même nom');

-- 7. Les anciens noms répondent en erreur : table, colonne, fonction.
select throws_ok($$select 1 from public.saisies_temps$$, '42P01', null, 'l''ancienne table `saisies_temps` n''existe plus');
select throws_ok($$select 1 from public.couts_personnel$$, '42P01', null, 'l''ancienne table `couts_personnel` n''existe plus');
select throws_ok($$select jour from public.time_entries$$, '42703', null, 'l''ancienne colonne `jour` n''existe plus');
select throws_ok($$select date_effet from public.staff_costs$$, '42703', null, 'l''ancienne colonne `date_effet` n''existe plus');
select throws_ok($$select cout_quart from public.staff_costs$$, '42703', null, 'l''ancienne colonne `cout_quart` n''existe plus');
select throws_ok($$select devise from public.staff_costs$$, '42703', null, 'l''ancienne colonne `devise` n''existe plus');
select throws_ok($$select * from public.temps_valorise(current_date, current_date)$$, '42883', null, 'l''ancienne fonction `temps_valorise` n''existe plus');
select throws_ok($$select * from public.valued_time(p_debut => current_date, p_fin => current_date)$$, '42883', null, 'les anciens noms de paramètre `p_debut` et `p_fin` ne sont plus acceptés');

-- 8. Les nouveaux noms répondent : la lecture valorisée rend ses colonnes nouvelles, sous la clé de service (la RLS ne s'y applique pas).
select lives_ok($$select profile_id, amount, currency, shared, workspace_id from public.valued_time(date '2000-01-01', date '2100-01-01')$$,
	'valued_time(p_from, p_to) répond, `amount` et `currency` se lisent');
select lives_ok($$select worked_on, minutes from public.time_entries limit 1$$, '`worked_on` se lit');
select lives_ok($$select effective_on, day_quarter_cost, currency from public.staff_costs limit 1$$, '`effective_on`, `day_quarter_cost` et `currency` se lisent');

select * from finish();
rollback;
