-- @verifies INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot H » du backlog, décisions 658, 1050 point 4 et 1053) : la plateforme en anglais — la table du journal et
--           ses colonnes nouvelles, AUCUN ancien nom (table, colonnes, contraintes, fonctions, corps de fonction), la contrainte d'action qui refuse l'ancienne
--           valeur et accepte la nouvelle, les déclencheurs d'ajout seul qui lisent les colonnes NOUVELLES (l'`ON DELETE SET NULL` d'un profil passe), les
--           privilèges des vingt-huit fonctions renommées, la forme de réponse des lectures, les clés du détail que chaque geste écrit
-- @verifies docs/SPEC-plateforme.md §13 ; docs/SCHEMA.md « Migration `0211` » ; docs/DAT.md §12 bis (règles 1 à 6) ; docs/JOURNAL.md décision 1053 ; CLAUDE.md §10
--
-- CE QUE CETTE SUITE PROUVE, ET DANS QUEL ORDRE.
-- 1. La forme : la table, les colonnes, les contraintes, l'index, la séquence, les déclencheurs et leurs arguments ; aucun ancien nom nulle part.
-- 2. Les fonctions : les vingt-huit nouvelles existent, les anciennes non, aucun corps n'en cite une ; leurs privilèges égalent la liste relevée avant la
--    migration ; la forme de réponse des lectures est celle de docs/SPEC-plateforme.md §13.2.
-- 3. Le journal : la contrainte d'action ; l'ajout seul ; l'effacement d'un profil passe l'acteur à `null` seul ; chaque geste écrit son action nouvelle
--    avec les clés nouvelles de son détail. La purge d'un an et les gestes de bout en bout sont prouvés par les suites `0111` et `0084`, mises à jour.
--
-- La suite pose ses propres fixtures et fait `rollback`.

begin;

create extension if not exists pgtap with schema extensions;

select plan(51);

-- Le journal est en ajout seul : la suite ne lit que les entrées nées dans SA transaction, au-delà de ce point de départ.
create temporary table depart_journal on commit drop as select coalesce(max(id), 0) as id from public.platform_events;
grant select on depart_journal to authenticated;

create or replace function pg_temp.endosser(utilisateur uuid, admin_domaine boolean default false)
returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims',
		json_build_object('sub', utilisateur::text, 'role', 'authenticated', 'lelabs_admin', admin_domaine)::text, true);
	execute 'set local role authenticated';
end;
$$;

create or replace function pg_temp.redevenir_proprietaire()
returns void language plpgsql as $$
begin
	execute 'reset role';
	perform set_config('request.jwt.claims', '', true);
end;
$$;

-- =============================================================================================
-- 1. La forme
-- =============================================================================================

select has_table('public', 'platform_events', 'la table du journal porte son nom nouveau');
select hasnt_table('public', 'plateforme_journal', 'l''ancienne table n''existe plus');
select has_table('public', 'superadmins', 'la table du drapeau garde son nom');

select columns_are('public', 'platform_events', array['id', 'actor_id', 'action', 'workspace_id', 'details', 'created_at'],
	'platform_events : les six colonnes, en anglais');
select columns_are('public', 'superadmins', array['sub', 'granted_by', 'granted_at'], 'superadmins : sub, granted_by, granted_at');

select is((select array_agg(c.conname::text order by c.conname)
             from pg_constraint c where c.conrelid in ('public.platform_events'::regclass, 'public.superadmins'::regclass)),
	array['platform_events_action_check', 'platform_events_actor_id_fkey', 'platform_events_pkey', 'superadmins_granted_by_fkey', 'superadmins_pkey', 'superadmins_sub_fkey'],
	'les contraintes portent leurs noms nouveaux, aucune n''est perdue');

select is((select array_agg(indexname::text order by indexname) from pg_indexes where schemaname = 'public' and tablename in ('platform_events', 'superadmins')),
	array['platform_events_pkey', 'platform_events_recent', 'superadmins_pkey'], 'les index portent leurs noms nouveaux');

select is((select pg_get_serial_sequence('public.platform_events', 'id')), 'public.platform_events_id_seq', 'la séquence d''identité suit la table');

-- Les déclencheurs d'ajout seul lisent les colonnes PAR LEUR NOM : sans eux reposés, la purge et l'`ON DELETE SET NULL` casseraient.
select is((select array_agg(t.tgname || ':' || encode(t.tgargs, 'escape') order by t.tgname)
             from pg_trigger t where t.tgrelid = 'public.platform_events'::regclass and not t.tgisinternal),
	array['platform_events_refuse_change:created_at' || E'\\000' || 'actor_id' || E'\\000', 'platform_events_refuse_truncate:created_at' || E'\\000' || 'actor_id' || E'\\000'],
	'les deux déclencheurs d''ajout seul portent les colonnes NOUVELLES en arguments');

select ok((select c.relrowsecurity from pg_class c where c.oid = 'public.platform_events'::regclass)
          and not exists (select 1 from pg_policies where tablename in ('platform_events', 'superadmins')),
	'la RLS reste activée SANS politique (le journal et le drapeau ne se lisent pas par l''API)');

select ok(not has_table_privilege('authenticated', 'public.platform_events', 'select')
          and not has_table_privilege('anon', 'public.platform_events', 'select')
          and has_table_privilege('service_role', 'public.platform_events', 'select'),
	'les privilèges de la table sont ceux d''avant : aucun pour anon et authenticated');

-- =============================================================================================
-- 2. Les fonctions
-- =============================================================================================

select is((select count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app')
              and p.proname in ('est_superadmin', 'est_superadmin_pour', 'exiger_superadmin', 'amorcer_superadmin', 'journaliser_plateforme',
                                'plateforme_domaine', 'plateforme_espace_existe', 'plateforme_nom', 'plateforme_nom_espace', 'plateforme_nom_profil',
                                'plateforme_role', 'plateforme_attentes', 'plateforme_creer_espace', 'plateforme_espaces', 'plateforme_inviter',
                                'plateforme_journal_liste', 'plateforme_membres', 'plateforme_modifier_espace', 'plateforme_poser_membre',
                                'plateforme_poser_superadmin', 'plateforme_profils', 'plateforme_retirer_attente', 'plateforme_retirer_membre',
                                'plateforme_superadmins', 'plateforme_supprimer_espace', 'plateforme_tracks', 'plateforme_utilisateurs')),
	0, 'aucune des vingt-huit anciennes fonctions n''existe plus (aucun alias, décision 658 règle 10)');

select is((select count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where (n.nspname, p.proname) in (
              ('app', 'is_superadmin'), ('app', 'is_superadmin_for'), ('app', 'require_superadmin'), ('app', 'bootstrap_superadmin'), ('app', 'log_platform_event'),
              ('app', 'platform_domain'), ('app', 'platform_workspace_exists'), ('app', 'platform_name'), ('app', 'platform_workspace_name'),
              ('app', 'platform_profile_name'), ('app', 'platform_role'), ('public', 'is_superadmin'), ('public', 'platform_list_invitations'),
              ('public', 'platform_create_workspace'), ('public', 'platform_list_workspaces'), ('public', 'platform_create_invitation'),
              ('public', 'platform_list_events'), ('public', 'platform_list_members'), ('public', 'platform_update_workspace'),
              ('public', 'platform_set_member'), ('public', 'platform_set_superadmin'), ('public', 'platform_list_profiles'),
              ('public', 'platform_remove_invitation'), ('public', 'platform_remove_member'), ('public', 'platform_list_superadmins'),
              ('public', 'platform_delete_workspace'), ('public', 'platform_list_tracks'), ('public', 'platform_list_users'))),
	28, 'les vingt-huit fonctions nouvelles existent, chacune une fois');

select is((select count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app') and p.prokind in ('f', 'p')
              and p.prosrc ~ '\m(plateforme_journal|exiger_superadmin|amorcer_superadmin|journaliser_plateforme|est_superadmin|est_superadmin_pour|plateforme_[a-z_]+)\M'),
	0, 'aucun corps de fonction ne cite plus un ancien nom');

-- Les privilèges : la liste RELEVÉE au catalogue avant la migration (docs/SPEC-plateforme.md §13.2), un par un.
select is((
	select count(*)::integer from (values
		('app.is_superadmin()', 'authenticated,postgres,service_role'),
		('app.is_superadmin_for(uuid,boolean)', 'postgres,service_role'),
		('app.require_superadmin()', 'postgres'),
		('app.bootstrap_superadmin(uuid,text,text,text[])', 'postgres'),
		('app.log_platform_event(text,uuid,jsonb)', 'postgres'),
		('app.platform_domain(text)', 'postgres'),
		('app.platform_workspace_exists(uuid)', 'postgres'),
		('app.platform_name(text)', 'postgres'),
		('app.platform_workspace_name(uuid)', 'postgres'),
		('app.platform_profile_name(uuid)', 'postgres'),
		('app.platform_role(text)', 'postgres'),
		('public.is_superadmin()', 'authenticated,postgres,service_role'),
		('public.platform_list_invitations(uuid)', 'authenticated,postgres,service_role'),
		('public.platform_create_workspace(text,text,text)', 'authenticated,postgres,service_role'),
		('public.platform_list_workspaces()', 'authenticated,postgres,service_role'),
		('public.platform_create_invitation(uuid,text,text)', 'authenticated,postgres,service_role'),
		('public.platform_list_events(bigint,integer)', 'authenticated,postgres,service_role'),
		('public.platform_list_members(uuid)', 'authenticated,postgres,service_role'),
		('public.platform_update_workspace(uuid,text,text,text)', 'authenticated,postgres,service_role'),
		('public.platform_set_member(uuid,uuid,text)', 'authenticated,postgres,service_role'),
		('public.platform_set_superadmin(uuid,boolean)', 'authenticated,postgres,service_role'),
		('public.platform_list_profiles(text,integer)', 'authenticated,postgres,service_role'),
		('public.platform_remove_invitation(uuid,text)', 'authenticated,postgres,service_role'),
		('public.platform_remove_member(uuid,uuid)', 'authenticated,postgres,service_role'),
		('public.platform_list_superadmins()', 'authenticated,postgres,service_role'),
		('public.platform_delete_workspace(uuid,text)', 'authenticated,postgres,service_role'),
		('public.platform_list_tracks(uuid)', 'authenticated,postgres,service_role'),
		('public.platform_list_users(text,integer)', 'authenticated,postgres,service_role')
	) as v (signature, attendu)
	where attendu is distinct from (
		select string_agg(distinct case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end, ',' order by case when a.grantee = 0 then 'PUBLIC' else a.grantee::regrole::text end)
		  from pg_proc p, aclexplode(p.proacl) a
		 where p.oid = v.signature::regprocedure and a.privilege_type = 'EXECUTE')
), 0, 'les privilèges de chacune des vingt-huit fonctions égalent la liste relevée avant la migration (jamais anon, jamais PUBLIC)');

-- La forme de réponse des lectures (docs/SPEC-plateforme.md §13.2).
select is((select count(*)::integer from (values
		('platform_list_workspaces', 'TABLE(id uuid, name text, slug text, inbound_domain text, members integer, administrators integer, invitations integer, created_at timestamp with time zone, card_address_prefix text, card_addresses_to_regenerate integer)'),
		('platform_list_members', 'TABLE(user_id uuid, name text, role text, superadmin boolean, created_at timestamp with time zone)'),
		('platform_list_invitations', 'TABLE(email text, role text, invited_by_name text, created_at timestamp with time zone, refusal_reason text, first_refused_at timestamp with time zone, last_refused_at timestamp with time zone, refusal_count integer)'),
		('platform_list_profiles', 'TABLE(id uuid, name text, workspaces integer, superadmin boolean, created_at timestamp with time zone)'),
		('platform_list_superadmins', 'TABLE(sub uuid, name text, granted_by_name text, granted_at timestamp with time zone)'),
		('platform_list_events', 'TABLE(id bigint, actor_name text, action text, workspace_id uuid, details jsonb, created_at timestamp with time zone)'),
		('platform_list_users', 'TABLE(id uuid, name text, created_at timestamp with time zone, superadmin boolean, workspaces jsonb, mcp_last_active_at timestamp with time zone)'),
		('platform_list_tracks', 'TABLE(id uuid, name text, slug text, channels integer, cards integer, trashed boolean)')
	) as v (nom, forme)
	where forme is distinct from (select pg_get_function_result(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	                               where n.nspname = 'public' and p.proname = v.nom)),
	0, 'les huit lectures rendent les colonnes de docs/SPEC-plateforme.md §13.2, en anglais');

-- Les noms de paramètres (l'API les nomme : PostgREST appelle par nom).
select is((select count(*)::integer from (values
		('platform_create_workspace', array['p_name', 'p_slug', 'p_inbound_domain']),
		('platform_update_workspace', array['p_id', 'p_name', 'p_inbound_domain', 'p_card_address_prefix']),
		('platform_delete_workspace', array['p_id', 'p_confirm_slug']),
		('platform_list_profiles', array['p_search', 'p_limit']),
		('platform_list_users', array['p_search', 'p_limit']),
		('platform_list_events', array['p_before', 'p_limit']),
		('platform_set_superadmin', array['p_user', 'p_active'])
	) as v (nom, noms)
	where noms is distinct from (select (p.proargnames)[1:p.pronargs] from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	                              where n.nspname = 'public' and p.proname = v.nom)),
	0, 'les paramètres nommés portent leurs noms nouveaux');

-- Un ancien nom n'est plus appelable.
select throws_ok($$select public.plateforme_espaces()$$, '42883', null, 'plateforme_espaces() n''existe plus');
select throws_ok($$select public.est_superadmin()$$, '42883', null, 'est_superadmin() n''existe plus');

-- =============================================================================================
-- 3. Le journal
-- =============================================================================================

-- La contrainte d'action : l'ancienne valeur est refusée, la nouvelle acceptée, les quatre déjà anglaises restent.
select throws_ok($$insert into public.platform_events (action, details) values ('espace_cree', '{}')$$, '23514', null,
	'une ancienne action est refusée par la contrainte');
select lives_ok($$insert into public.platform_events (action, details) values ('workspace_created', '{}')$$, 'une action nouvelle est acceptée');
select lives_ok($$insert into public.platform_events (action, details)
	select a, '{}' from unnest(array['logs_purged', 'card_addresses_regenerated', 'track_moved', 'connector_instructions_set']) a$$,
	'les quatre actions déjà anglaises restent acceptées');

-- Ajout seul : un update et un delete sont refusés (le déclencheur est celui de `journal_refuse_change`).
select throws_ok($$update public.platform_events set action = 'workspace_deleted' where id = (select max(id) from public.platform_events)$$, 'P0001',
	'audit_log_immutable', 'un update du journal est refusé');
select throws_ok($$delete from public.platform_events where id = (select max(id) from public.platform_events)$$, 'P0001',
	'audit_log_immutable', 'un delete du journal est refusé');
select throws_ok($$truncate public.platform_events$$, 'P0001', 'audit_log_immutable', 'un truncate du journal est refusé');

-- L'effacement d'un profil : l'`ON DELETE SET NULL` passe l'acteur à null SEUL (le déclencheur lit `actor_id`, la colonne NOUVELLE).
insert into public.profiles (id, full_name) values ('a1970000-0000-4000-8000-000000000001', 'Acteur de la suite 0197');
insert into public.platform_events (actor_id, action, details) values ('a1970000-0000-4000-8000-000000000001', 'workspace_created', '{"name": "x"}');
select lives_ok($$delete from public.profiles where id = 'a1970000-0000-4000-8000-000000000001'$$,
	'l''effacement d''un profil passe : le déclencheur d''ajout seul lit la colonne actor_id');
select is((select count(*)::integer from public.platform_events where details = '{"name": "x"}'::jsonb and actor_id is null), 1,
	'… et la ligne du journal reste, son acteur passé à null seul');

-- Chaque geste écrit son action nouvelle et les clés nouvelles de son détail. La suite endosse la superadministratrice de la base
-- (fixture : un drapeau posé dans la transaction), puis lit la dernière ligne.
insert into public.profiles (id, full_name) values ('a1970000-0000-4000-8000-000000000002', 'Superadministratrice 0197'),
                                                  ('a1970000-0000-4000-8000-000000000003', 'Membre 0197');
insert into public.superadmins (sub, granted_by) values ('a1970000-0000-4000-8000-000000000002', null);

-- Des aides `security definer` : la superadministratrice de la fixture n'est membre d'aucun espace (la RLS lui cache tout) et ne lit pas le journal par l'API.
create or replace function pg_temp.dernier() returns public.platform_events language sql security definer set search_path = '' as $$
	select e from public.platform_events e order by e.id desc limit 1
$$;
create or replace function pg_temp.cles_du_dernier(attendue text) returns text language sql security definer set search_path = '' as $$
	select d.action || ':' || coalesce((select string_agg(k, ',' order by k) from pg_catalog.jsonb_object_keys(d.details) k), '')
	  from (select (pg_temp.dernier()).action as action, (pg_temp.dernier()).details as details) d
$$;
create or replace function pg_temp.espace_0197() returns uuid language sql security definer set search_path = '' as $$
	select id from public.workspaces where slug = 'suite-0197'
$$;
create or replace function pg_temp.imbrique_complet() returns boolean language sql security definer set search_path = '' as $$
	select ((pg_temp.dernier()).details -> 'before' ?& array['name', 'inbound_domain', 'card_address_prefix'])
	   and ((pg_temp.dernier()).details -> 'after' ?& array['name', 'inbound_domain', 'card_address_prefix'])
$$;
create or replace function pg_temp.nombre_d_actions(a text) returns integer language sql security definer set search_path = '' as $$
	select count(*)::integer from public.platform_events where action = a
$$;

select pg_temp.endosser('a1970000-0000-4000-8000-000000000002');

select lives_ok($$select public.platform_create_workspace('Suite 0197', 'suite-0197', 'crm.suite-0197.test')$$, 'platform_create_workspace');
select is(pg_temp.cles_du_dernier('workspace_created'), 'workspace_created:inbound_domain,name,slug', 'workspace_created : inbound_domain, name, slug');

select lives_ok($$select public.platform_update_workspace(pg_temp.espace_0197(), 'Suite 0197 bis', null)$$, 'platform_update_workspace');
select is(pg_temp.cles_du_dernier('workspace_updated'), 'workspace_updated:after,before', 'workspace_updated : before, after');
select is(pg_temp.imbrique_complet(), true, '… chacun porte name, inbound_domain, card_address_prefix');

select lives_ok($$select public.platform_set_member(pg_temp.espace_0197(), 'a1970000-0000-4000-8000-000000000003', 'admin')$$, 'platform_set_member');
select is(pg_temp.cles_du_dernier('member_set'), 'member_set:after,before,user_id,user_name,workspace_name', 'member_set : after, before, user_id, user_name, workspace_name');

select lives_ok($$select public.platform_create_invitation(pg_temp.espace_0197(), 'nouvelle-0197@exemple.test', 'viewer')$$, 'platform_create_invitation');
select is(pg_temp.cles_du_dernier('invitation_created'), 'invitation_created:after,before,email,workspace_name', 'invitation_created : after, before, email, workspace_name');

select lives_ok($$select public.platform_remove_invitation(pg_temp.espace_0197(), 'nouvelle-0197@exemple.test')$$, 'platform_remove_invitation');
select is(pg_temp.cles_du_dernier('invitation_removed'), 'invitation_removed:email,role,workspace_name', 'invitation_removed : email, role, workspace_name');

-- Le dernier membre administrateur ne se retire pas (invariant de `0021`) : on pose un second administrateur avant de retirer le premier.
select lives_ok($$select public.platform_set_member(pg_temp.espace_0197(), 'a1970000-0000-4000-8000-000000000002', 'admin')$$, 'un second administrateur est posé');
select lives_ok($$select public.platform_remove_member(pg_temp.espace_0197(), 'a1970000-0000-4000-8000-000000000003')$$, 'platform_remove_member');
select is(pg_temp.cles_du_dernier('member_removed'), 'member_removed:role,user_id,user_name,workspace_name', 'member_removed : role, user_id, user_name, workspace_name');

select lives_ok($$select public.platform_set_superadmin('a1970000-0000-4000-8000-000000000003', true)$$, 'platform_set_superadmin (accorder)');
select is(pg_temp.cles_du_dernier('superadmin_granted'), 'superadmin_granted:sub,user_name', 'superadmin_granted : sub, user_name');
select lives_ok($$select public.platform_set_superadmin('a1970000-0000-4000-8000-000000000003', false)$$, 'platform_set_superadmin (retirer)');
select is(pg_temp.cles_du_dernier('superadmin_revoked'), 'superadmin_revoked:sub,user_name', 'superadmin_revoked : sub, user_name');

select lives_ok($$select public.platform_delete_workspace(pg_temp.espace_0197(), 'suite-0197')$$, 'platform_delete_workspace');
select is(pg_temp.cles_du_dernier('workspace_deleted'), 'workspace_deleted:cards,members,name,slug,tracks', 'workspace_deleted : cards, members, name, slug, tracks');

-- La lecture du journal rend les colonnes nouvelles ; la garde reste la première chose que chaque fonction fait.
select is((select count(*)::integer from public.platform_list_events(null, 200) where action = 'workspace_deleted' and id > (select id from depart_journal)), 1, 'platform_list_events lit la colonne action');
select is((select actor_name from public.platform_list_events(null, 200) where action = 'workspace_deleted' and id > (select id from depart_journal) order by id desc limit 1), 'Superadministratrice 0197',
	'… et nomme l''acteur (actor_name)');

select pg_temp.redevenir_proprietaire();
select pg_temp.endosser('a1970000-0000-4000-8000-000000000003');
select throws_ok($$select public.platform_list_events()$$, '42501', 'reserve_aux_superadministrateurs', 'sans le drapeau, la garde refuse : 42501 reserve_aux_superadministrateurs');
select throws_ok($$select public.platform_create_workspace('Interdit', 'interdit-0197')$$, '42501', 'reserve_aux_superadministrateurs', 'même refus pour un geste');
select pg_temp.redevenir_proprietaire();

select * from finish();

rollback;
