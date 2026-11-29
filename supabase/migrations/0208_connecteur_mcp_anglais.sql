-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot E » du backlog, décisions 992 et 1004) : le connecteur MCP en anglais — les trois tables du
--       registre, leurs colonnes, leurs index, contraintes et déclencheurs, les huit fonctions `mcp_*`, leurs paramètres et les clés de leurs réponses,
--       les valeurs des familles, des actions et des issues ; les droits accordés et les lignes du journal sont CONVERTIS, jamais révoqués
-- @spec docs/SPEC-mcp.md §19 ; docs/SCHEMA.md §9 quinquies, « Migration `0208` » ; docs/DAT.md §12 bis (règles 1 à 6 et 8) ; docs/PROD_MIGRATIONS.md §2.88 ;
--       docs/JOURNAL.md décision 1004 ; CLAUDE.md §10 (les fonctions gardent leurs droits)
--
-- CE QUE CETTE MIGRATION FAIT, DANS UNE SEULE TRANSACTION (le runner la rejoue en bloc) :
--   1. relève ce qu'elle va convertir et REFUSE une valeur hors des listes fermées actuelles : une case d'un état que la contrainte aurait dû interdire
--      ne se convertit pas en silence ;
--   2. renomme les tables, les colonnes, les index, les contraintes et la séquence ;
--   3. convertit les valeurs (`mcp_grants.family`, `.action`, `mcp_calls.outcome`) — une BIJECTION, vérifiée par les comptes avant et après —, puis repose
--      les trois contraintes de liste fermée avec les valeurs nouvelles ;
--   4. remplace les huit fonctions `mcp_*` (un paramètre ou une colonne de retour ne se renomme pas par `create or replace` : `drop` puis `create`), avec les
--      mêmes propriétaire, `security definer`, `search_path` vide et privilèges ;
--   5. reprend les deux fonctions qui citent le registre par son nom — `public.plateforme_utilisateurs` (la dernière activité au connecteur) et
--      `app.purge_audit_logs` (la purge du journal des appels) —, la référence seule changeant ;
--   6. repose les déclencheurs d'ajout seul de `mcp_calls` : ils portent le NOM de la colonne de date en argument (`cree_le`), qui devient `created_at` ;
--   7. dit ce qu'elle a fait (`raise notice`).
--
-- `mcp_calls` est tenue en ajout seul par déclencheur (`0115`) : la conversion des issues désactive ses déclencheurs, ne change QUE `outcome`, et les rétablit
-- dans la même transaction ; c'est la seule écriture permise sur ce journal, un renommage de libellé. Le journal de la plateforme (`plateforme_journal`) n'est
-- PAS touché : son geste `mcp_droits_poses` et le détail des gestes déjà écrits (les paires famille/action d'avant et d'après, que l'écran ne fait que compter)
-- gardent leurs mots — lot 2 d'INC-286. Les codes d'erreur (`famille_inconnue`, `droit_invalide`…) restent : lot 7.
--
-- RETOUR ARRIÈRE : `supabase/rollback/0208_connecteur_mcp_anglais.inverse.sql` (hors du runner), avec le service `mcp` et la webapp précédents ; la
-- conversion est une bijection, rien n'est perdu.

-- =============================================================================================
-- 1. Le relevé, et le refus d'une valeur inconnue
-- =============================================================================================

-- INC-374 (docs/SPEC-test-harness.md §3.24, R3 ; décisions 1056 et 1066) — GARDE D'ENSEMBLE : le corps de ce fichier ne se joue que si son effet n'est pas encore acquis (`public.mcp_comptes` existe encore — ce fichier la renomme).
-- Sur une base où il est acquis — un rejeu, une adoption —, il ne change RIEN ; sur une base qui précède, il s'applique tel qu'il l'a toujours fait. Le runner joue chaque fichier par
-- `psql --single-transaction --file` : les commandes `\if` y sont de règle.
select pg_catalog.to_regclass('public.mcp_comptes') is not null as a_appliquer \gset
\if :a_appliquer
do $$
declare
	n_comptes integer;
	n_droits  integer;
	n_appels  integer;
	hors      integer;
begin
	select pg_catalog.count(*) into n_comptes from public.mcp_comptes;
	select pg_catalog.count(*) into n_droits from public.mcp_droits;
	select pg_catalog.count(*) into n_appels from public.mcp_journal;
	select pg_catalog.count(*) into hors from public.mcp_droits
	 where famille not in ('structure', 'workflows', 'affaires', 'contacts', 'organizations', 'budgets', 'recettes', 'temps', 'objectifs', 'messagerie')
	    or action not in ('consulter', 'ajouter', 'modifier', 'supprimer');
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s droit(s) hors des listes fermées', hors);
	end if;
	select pg_catalog.count(*) into hors from public.mcp_journal where issue not in ('ok', 'refus_matrice', 'refus_crm', 'erreur', 'trop_volumineux');
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s appel(s) d''issue inconnue', hors);
	end if;
	perform pg_catalog.set_config('inc286.comptes', n_comptes::text, true);
	perform pg_catalog.set_config('inc286.droits', n_droits::text, true);
	perform pg_catalog.set_config('inc286.appels', n_appels::text, true);
end;
$$;

-- =============================================================================================
-- 2. Les noms : tables, colonnes, index, contraintes, séquence
-- =============================================================================================

alter table public.mcp_droits drop constraint mcp_droits_famille;
alter table public.mcp_droits drop constraint mcp_droits_action;
alter table public.mcp_journal drop constraint mcp_journal_issue;

alter table public.mcp_comptes rename to mcp_accounts;
alter table public.mcp_droits rename to mcp_grants;
alter table public.mcp_journal rename to mcp_calls;

alter table public.mcp_accounts rename column nom to name;
alter table public.mcp_accounts rename column premiere_connexion to first_connected_at;
alter table public.mcp_accounts rename column derniere_activite to last_active_at;
alter table public.mcp_grants rename column famille to family;
alter table public.mcp_grants rename column accorde_par to granted_by;
alter table public.mcp_grants rename column accorde_le to granted_at;
alter table public.mcp_calls rename column outil to tool;
alter table public.mcp_calls rename column issue to outcome;
alter table public.mcp_calls rename column duree_ms to duration_ms;
alter table public.mcp_calls rename column cree_le to created_at;

alter table public.mcp_accounts rename constraint mcp_comptes_pkey to mcp_accounts_pkey;
alter table public.mcp_accounts rename constraint mcp_comptes_email_forme to mcp_accounts_email_form;
alter table public.mcp_accounts rename constraint mcp_comptes_nom_borne to mcp_accounts_name_bounded;
alter table public.mcp_grants rename constraint mcp_droits_pkey to mcp_grants_pkey;
alter table public.mcp_grants rename constraint mcp_droits_sub_fkey to mcp_grants_sub_fkey;
alter table public.mcp_grants rename constraint mcp_droits_workspace_id_fkey to mcp_grants_workspace_id_fkey;
alter table public.mcp_grants rename constraint mcp_droits_accorde_par_fkey to mcp_grants_granted_by_fkey;
alter table public.mcp_calls rename constraint mcp_journal_pkey to mcp_calls_pkey;
alter table public.mcp_calls rename constraint mcp_journal_duree to mcp_calls_duration_check;
alter table public.mcp_calls rename constraint mcp_journal_outil to mcp_calls_tool_check;

alter index public.mcp_droits_par_espace rename to mcp_grants_by_workspace;
alter index public.mcp_journal_recents rename to mcp_calls_recent;
alter index public.mcp_journal_par_compte rename to mcp_calls_by_account;
alter sequence public.mcp_journal_id_seq rename to mcp_calls_id_seq;

-- =============================================================================================
-- 3. Les valeurs : une bijection, puis les contraintes de liste fermée
-- =============================================================================================

update public.mcp_grants
   set family = case family when 'affaires' then 'cards' when 'recettes' then 'revenues' when 'temps' then 'time'
                            when 'objectifs' then 'goals' when 'messagerie' then 'mail' else family end,
       action = case action when 'consulter' then 'read' when 'ajouter' then 'create' when 'modifier' then 'update' when 'supprimer' then 'delete' else action end;

-- Le journal est en ajout seul : ses déclencheurs sont suspendus le temps de ce renommage de libellé, et rétablis plus bas (§6).
alter table public.mcp_calls disable trigger user;
update public.mcp_calls
   set outcome = case outcome when 'refus_matrice' then 'matrix_denied' when 'refus_crm' then 'crm_denied' when 'erreur' then 'error'
                              when 'trop_volumineux' then 'too_large' else outcome end;
alter table public.mcp_calls enable trigger user;

alter table public.mcp_grants add constraint mcp_grants_family_check
	check (family in ('structure', 'workflows', 'cards', 'contacts', 'organizations', 'budgets', 'revenues', 'time', 'goals', 'mail'));
alter table public.mcp_grants add constraint mcp_grants_action_check
	check (action in ('read', 'create', 'update', 'delete'));
alter table public.mcp_calls add constraint mcp_calls_outcome_check
	check (outcome in ('ok', 'matrix_denied', 'crm_denied', 'error', 'too_large'));

do $$
declare
	n_comptes integer;
	n_droits  integer;
	n_appels  integer;
begin
	select pg_catalog.count(*) into n_comptes from public.mcp_accounts;
	select pg_catalog.count(*) into n_droits from public.mcp_grants;
	select pg_catalog.count(*) into n_appels from public.mcp_calls;
	if n_comptes::text <> pg_catalog.current_setting('inc286.comptes')
	   or n_droits::text <> pg_catalog.current_setting('inc286.droits')
	   or n_appels::text <> pg_catalog.current_setting('inc286.appels') then
		raise exception 'inc286_comptes_differents' using errcode = 'P0001',
			detail = pg_catalog.format('comptes %s/%s, droits %s/%s, appels %s/%s (après/avant)', n_comptes, pg_catalog.current_setting('inc286.comptes'),
			                           n_droits, pg_catalog.current_setting('inc286.droits'), n_appels, pg_catalog.current_setting('inc286.appels'));
	end if;
	raise notice 'INC-286 lot 1 : % compte(s), % droit(s), % appel(s) convertis ou renommés, aucun perdu', n_comptes, n_droits, n_appels;
end;
$$;

-- =============================================================================================
-- 4. Les huit fonctions
-- =============================================================================================

drop function public.mcp_autorise(uuid, text, text);
drop function public.mcp_inscrire_compte(uuid, text, text, text[], boolean);
drop function public.mcp_etat_compte(uuid, boolean);
drop function public.mcp_journaliser(uuid, text, uuid, text, integer);
drop function public.mcp_comptes_liste(integer);
drop function public.mcp_compte(uuid);
drop function public.mcp_poser_droits(uuid, uuid, jsonb);
drop function public.mcp_journal_liste(uuid, text, bigint, integer);

-- Une famille ou une action hors liste lève `22023` et ne rend jamais `false` : une erreur de déclaration d'un outil se voit (SPEC-mcp §6.3).
create function public.mcp_is_allowed(p_ws uuid, p_family text, p_action text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	if p_family is null or p_family not in ('structure', 'workflows', 'cards', 'contacts', 'organizations', 'budgets', 'revenues', 'time', 'goals', 'mail') then
		raise exception 'famille_inconnue' using errcode = '22023';
	end if;
	if p_action is null or p_action not in ('read', 'create', 'update', 'delete') then
		raise exception 'action_inconnue' using errcode = '22023';
	end if;
	return app.est_superadmin()
	    or exists (
		select 1 from public.mcp_grants d
		 where d.sub = (select auth.uid())
		   and d.workspace_id = p_ws
		   and d.family = p_family
		   and d.action = p_action
	);
end;
$$;

create function public.mcp_register_account(
	p_sub uuid, p_email text, p_name text, p_initial_superadmins text[] default '{}', p_admin_lelabs boolean default false
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
	adresse text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	nom     text := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_name, ''), '[[:space:]]+', ' ', 'g'));
begin
	if p_sub is null then
		raise exception 'sub_requis' using errcode = '22023';
	end if;
	if adresse !~ '^[^@[:space:]]+@[^@[:space:]]+$' then
		raise exception 'adresse_invalide' using errcode = '22023';
	end if;
	if nom = '' then
		nom := pg_catalog.split_part(adresse, '@', 1);
	end if;
	nom := pg_catalog.btrim(pg_catalog.left(nom, 120));
	if nom = '' then
		nom := 'Utilisateur ' || pg_catalog.left(p_sub::text, 8);
	end if;

	insert into public.mcp_accounts (sub, email, name)
	values (p_sub, adresse, nom)
	on conflict (sub) do update
	   set email = excluded.email, name = excluded.name, last_active_at = pg_catalog.now();

	perform app.amorcer_superadmin(p_sub, adresse, nom, p_initial_superadmins);

	return pg_catalog.jsonb_build_object(
		'superadmin', app.est_superadmin_pour(p_sub, p_admin_lelabs),
		'grants', (select pg_catalog.count(*) from public.mcp_grants d where d.sub = p_sub)
	);
end;
$$;

create function public.mcp_account_state(p_sub uuid, p_admin_lelabs boolean default false)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
	select pg_catalog.jsonb_build_object(
		'superadmin', app.est_superadmin_pour(p_sub, p_admin_lelabs),
		'grants', coalesce((
			select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('workspace_id', d.workspace_id, 'family', d.family, 'action', d.action)
			                            order by d.workspace_id, d.family, d.action)
			  from public.mcp_grants d where d.sub = p_sub), '[]'::jsonb));
$$;

create function public.mcp_log_call(p_sub uuid, p_tool text, p_ws uuid, p_outcome text, p_duration_ms integer)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
	insert into public.mcp_calls (sub, tool, workspace_id, outcome, duration_ms)
	values (p_sub, p_tool, p_ws, p_outcome, greatest(coalesce(p_duration_ms, 0), 0));
$$;

create function public.mcp_list_accounts(p_limit integer default 200)
returns table (
	sub                uuid,
	name               text,
	email              text,
	first_connected_at timestamptz,
	last_active_at     timestamptz,
	open_workspaces    integer,
	superadmin         boolean,
	has_profile        boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	perform app.exiger_superadmin();
	return query
	select c.sub, coalesce(p.full_name, c.name), c.email, c.first_connected_at, c.last_active_at,
	       (select pg_catalog.count(distinct d.workspace_id)::integer from public.mcp_grants d where d.sub = c.sub),
	       exists (select 1 from public.superadmins s where s.sub = c.sub),
	       p.id is not null
	  from public.mcp_accounts c
	  left join public.profiles p on p.id = c.sub
	 order by c.last_active_at desc, c.sub
	 limit least(greatest(coalesce(p_limit, 200), 1), 200);
end;
$$;

create function public.mcp_account(p_sub uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
	familles constant text[] := array['structure', 'workflows', 'cards', 'contacts', 'organizations', 'budgets', 'revenues', 'time', 'goals', 'mail'];
	actions  constant text[] := array['read', 'create', 'update', 'delete'];
	profil   public.profiles%rowtype;
	compte   public.mcp_accounts%rowtype;
begin
	perform app.exiger_superadmin();
	select * into profil from public.profiles p where p.id = p_sub;
	select * into compte from public.mcp_accounts c where c.sub = p_sub;
	if profil.id is null and compte.sub is null then
		perform app.raise_http_error(404, 'profil_introuvable');
	end if;
	return pg_catalog.jsonb_build_object(
		'sub', p_sub,
		'name', coalesce(profil.full_name, compte.name),
		'email', compte.email,
		'has_profile', profil.id is not null,
		'is_connected', compte.sub is not null,
		'first_connected_at', compte.first_connected_at,
		'last_active_at', compte.last_active_at,
		'superadmin', exists (select 1 from public.superadmins s where s.sub = p_sub),
		'workspaces', coalesce((
			select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
			         'workspace_id', w.id,
			         'slug', w.slug,
			         'name', w.name,
			         'role', (select m.role from public.workspace_members m where m.workspace_id = w.id and m.user_id = p_sub),
			         'grants', coalesce((
			           select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_array(d.family, d.action)
			                    order by pg_catalog.array_position(familles, d.family),
			                             pg_catalog.array_position(actions, d.action))
			             from public.mcp_grants d
			            where d.sub = p_sub and d.workspace_id = w.id), '[]'::jsonb))
			       order by w.name, w.slug)
			  from public.workspaces w), '[]'::jsonb));
end;
$$;

-- Le geste `mcp_droits_poses` et les clés de son détail (`nom`, `espace`, `avant`, `apres`) restent ceux de la plateforme (lot 2 d'INC-286).
create function public.mcp_set_grants(p_sub uuid, p_ws uuid, p_grants jsonb)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
	familles constant text[] := array['structure', 'workflows', 'cards', 'contacts', 'organizations', 'budgets', 'revenues', 'time', 'goals', 'mail'];
	actions  constant text[] := array['read', 'create', 'update', 'delete'];
	couple   jsonb;
	avant    jsonb;
	apres    jsonb;
begin
	perform app.exiger_superadmin();
	if p_sub is null or not exists (select 1 from public.profiles p where p.id = p_sub) then
		perform app.raise_http_error(404, 'profil_introuvable');
	end if;
	perform app.plateforme_espace_existe(p_ws);
	if p_grants is null or pg_catalog.jsonb_typeof(p_grants) <> 'array' then
		raise exception 'droit_invalide' using errcode = '22023';
	end if;
	for couple in select e.value from pg_catalog.jsonb_array_elements(p_grants) e loop
		if pg_catalog.jsonb_typeof(couple) <> 'array' or pg_catalog.jsonb_array_length(couple) <> 2
		   or pg_catalog.jsonb_typeof(couple -> 0) <> 'string' or pg_catalog.jsonb_typeof(couple -> 1) <> 'string'
		   or not ((couple ->> 0) = any (familles)) or not ((couple ->> 1) = any (actions)) then
			raise exception 'droit_invalide' using errcode = '22023';
		end if;
	end loop;

	select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_array(d.family, d.action)
	                  order by pg_catalog.array_position(familles, d.family), pg_catalog.array_position(actions, d.action)),
	                '[]'::jsonb)
	  into avant
	  from public.mcp_grants d where d.sub = p_sub and d.workspace_id = p_ws;
	select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_array(x.family, x.action)
	                  order by pg_catalog.array_position(familles, x.family), pg_catalog.array_position(actions, x.action)),
	                '[]'::jsonb)
	  into apres
	  from (select distinct e.value ->> 0 as family, e.value ->> 1 as action
	          from pg_catalog.jsonb_array_elements(p_grants) e) x;
	if avant = apres then
		return;
	end if;

	delete from public.mcp_grants d
	 where d.sub = p_sub and d.workspace_id = p_ws
	   and not exists (select 1 from pg_catalog.jsonb_array_elements(p_grants) e
	                    where e.value ->> 0 = d.family and e.value ->> 1 = d.action);
	insert into public.mcp_grants (sub, workspace_id, family, action, granted_by)
	select distinct p_sub, p_ws, e.value ->> 0, e.value ->> 1, (select auth.uid())
	  from pg_catalog.jsonb_array_elements(p_grants) e
	on conflict (sub, workspace_id, family, action) do nothing;

	perform app.journaliser_plateforme('mcp_droits_poses', p_ws, pg_catalog.jsonb_build_object(
		'nom', app.plateforme_nom_profil(p_sub),
		'espace', app.plateforme_nom_espace(p_ws),
		'avant', avant,
		'apres', apres));
end;
$$;

-- Le journal des appels, le plus récent d'abord, curseur exclusif. Une issue inconnue est refusée : une liste vide se lirait comme « aucun appel ».
create function public.mcp_list_calls(
	p_sub uuid default null, p_outcome text default null, p_before bigint default null, p_limit integer default 50
)
returns table (
	id             bigint,
	sub            uuid,
	name           text,
	tool           text,
	workspace_id   uuid,
	workspace_name text,
	outcome        text,
	duration_ms    integer,
	created_at     timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	perform app.exiger_superadmin();
	if p_outcome is not null and p_outcome not in ('ok', 'matrix_denied', 'crm_denied', 'error', 'too_large') then
		raise exception 'issue_invalide' using errcode = '22023';
	end if;
	return query
	select j.id, j.sub, coalesce(p.full_name, c.name), j.tool, j.workspace_id, w.name, j.outcome, j.duration_ms, j.created_at
	  from public.mcp_calls j
	  left join public.profiles p on p.id = j.sub
	  left join public.mcp_accounts c on c.sub = j.sub
	  left join public.workspaces w on w.id = j.workspace_id
	 where (p_sub is null or j.sub = p_sub)
	   and (p_outcome is null or j.outcome = p_outcome)
	   and (p_before is null or j.id < p_before)
	 order by j.id desc
	 limit least(greatest(coalesce(p_limit, 50), 1), 200);
end;
$$;

-- Propriétaires et privilèges : EXACTEMENT ceux des fonctions d'avant. Celles du registre et la matrice (`0090`) : fermées à `public`, `anon`, `authenticated` ET
-- `service_role`, puis rouvertes au seul rôle voulu ; celles de l'administration (`0094`) : fermées à `public`, `anon`, `authenticated`, puis ouvertes à
-- `authenticated` — `service_role` garde le droit par défaut du schéma, comme pour les fonctions `plateforme_*`.
do $$
declare
	f text;
begin
	foreach f in array array[
		'public.mcp_is_allowed(uuid, text, text)',
		'public.mcp_register_account(uuid, text, text, text[], boolean)',
		'public.mcp_account_state(uuid, boolean)',
		'public.mcp_log_call(uuid, text, uuid, text, integer)'
	] loop
		execute pg_catalog.format('alter function %s owner to postgres', f);
		execute pg_catalog.format('revoke all on function %s from public, anon, authenticated, service_role', f);
	end loop;
	foreach f in array array[
		'public.mcp_list_accounts(integer)',
		'public.mcp_account(uuid)',
		'public.mcp_set_grants(uuid, uuid, jsonb)',
		'public.mcp_list_calls(uuid, text, bigint, integer)'
	] loop
		execute pg_catalog.format('alter function %s owner to postgres', f);
		execute pg_catalog.format('revoke all on function %s from public, anon, authenticated', f);
	end loop;
end;
$$;

grant execute on function public.mcp_is_allowed(uuid, text, text) to authenticated;
grant execute on function public.mcp_register_account(uuid, text, text, text[], boolean) to service_role;
grant execute on function public.mcp_account_state(uuid, boolean) to service_role;
grant execute on function public.mcp_log_call(uuid, text, uuid, text, integer) to service_role;
grant execute on function public.mcp_list_accounts(integer) to authenticated;
grant execute on function public.mcp_account(uuid) to authenticated;
grant execute on function public.mcp_set_grants(uuid, uuid, jsonb) to authenticated;
grant execute on function public.mcp_list_calls(uuid, text, bigint, integer) to authenticated;

comment on table public.mcp_accounts is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §7.1, §19. Comptes vérifiés connectés au connecteur ; aucune lecture par l''API.';
comment on table public.mcp_grants is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §6, §7.1, §19. La matrice compte × espace × famille × action : une RESTRICTION en plus du CRM.';
comment on table public.mcp_calls is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §7.1, §11, §19. Un appel d''outil par ligne ; jamais d''argument, de contenu ni de jeton.';
comment on function public.mcp_is_allowed(uuid, text, text) is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §6.3, §19. Sous le jeton de la personne : superadministrateur, ou case de la matrice. N''ouvre rien que la RLS ferme.';
comment on function public.mcp_register_account(uuid, text, text, text[], boolean) is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §7.2, §19. Inscription d''un compte vérifié, amorçage de la plateforme ; clé de service seule.';
comment on function public.mcp_account_state(uuid, boolean) is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §7.3, §19. Drapeau et matrice d''un compte, pour la visibilité des outils ; clé de service seule.';
comment on function public.mcp_log_call(uuid, text, uuid, text, integer) is
	'CRM-102, INC-286 — docs/SPEC-mcp.md §7.1, §7.3, §19. Une ligne du journal des appels, sans argument ; clé de service seule.';

-- =============================================================================================
-- 5. Les deux fonctions qui citent le registre par son nom
-- =============================================================================================

-- Identique à `0093`, la référence au registre seule changeant : `mcp_comptes.derniere_activite` devient `mcp_accounts.last_active_at`.
-- La clé de réponse `connecteur_derniere_activite` est celle d'une fonction `plateforme_*` : elle reste (lot 2 d'INC-286).
create or replace function public.plateforme_utilisateurs(p_recherche text default null, p_limite integer default 200)
returns table (
	id                          uuid,
	nom                         text,
	cree_le                     timestamptz,
	superadmin                  boolean,
	espaces                     jsonb,
	connecteur_derniere_activite timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
	motif  text := pg_catalog.btrim(coalesce(p_recherche, ''));
	limite integer := least(greatest(coalesce(p_limite, 200), 1), 200);
begin
	perform app.exiger_superadmin();
	return query
	select p.id, p.full_name, p.created_at,
	       exists (select 1 from public.superadmins s where s.sub = p.id),
	       coalesce((
	         select pg_catalog.jsonb_agg(
	                  pg_catalog.jsonb_build_object('slug', w.slug, 'nom', w.name, 'role', m.role)
	                  order by w.name, w.slug)
	           from public.workspace_members m
	           join public.workspaces w on w.id = m.workspace_id
	          where m.user_id = p.id
	       ), '[]'::jsonb),
	       (select c.last_active_at from public.mcp_accounts c where c.sub = p.id)
	  from public.profiles p
	 where motif = ''
	    or extensions.unaccent('extensions.unaccent'::regdictionary, p.full_name) ilike
	       '%' || pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(
	                 extensions.unaccent('extensions.unaccent'::regdictionary, motif),
	                 '\', '\\'), '%', '\%'), '_', '\_') || '%'
	 order by p.full_name, p.id
	 limit limite;
end;
$$;

-- Identique à `0115` §9, le journal des appels seul changeant : `public.mcp_journal.cree_le` devient `public.mcp_calls.created_at`.
create or replace function app.purge_audit_logs()
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
	avant      timestamptz := pg_catalog.now() - interval '1 year';
	total      integer := 0;
	plateforme integer;
	connecteur integer;
	r          record;
begin
	perform pg_catalog.set_config('app.audit_purge', 'on', true);

	for r in
		with purgees as (
			delete from public.audit_log l where l.occurred_at < avant returning l.workspace_id
		)
		select p.workspace_id, pg_catalog.count(*)::integer as nombre from purgees p group by p.workspace_id
	loop
		perform app.audit_record(r.workspace_id, 'purged', 'audit_log', null, null,
			pg_catalog.jsonb_build_object('count', r.nombre, 'before', avant));
		total := total + r.nombre;
	end loop;

	with purgees as (delete from public.plateforme_journal j where j.cree_le < avant returning 1)
	select pg_catalog.count(*)::integer into plateforme from purgees;
	with purgees as (delete from public.mcp_calls j where j.created_at < avant returning 1)
	select pg_catalog.count(*)::integer into connecteur from purgees;
	if plateforme + connecteur > 0 then
		insert into public.plateforme_journal (acteur, geste, cible)
		values (null, 'logs_purged',
		        pg_catalog.jsonb_build_object('platform', plateforme, 'connector', connecteur, 'before', avant));
	end if;

	perform pg_catalog.set_config('app.audit_purge', 'off', true);
	return total + plateforme + connecteur;
end;
$$;

alter function app.purge_audit_logs() owner to postgres;
revoke all on function app.purge_audit_logs() from public, anon, authenticated, service_role;

-- =============================================================================================
-- 6. Les déclencheurs d'ajout seul de `mcp_calls`
-- =============================================================================================

-- Ils portent le NOM de la colonne de date en argument : `created_at` désormais. L'exception de la purge (une entrée de plus d'un an) lit cette colonne.
drop trigger if exists mcp_journal_refuse_change on public.mcp_calls;
drop trigger if exists mcp_journal_refuse_truncate on public.mcp_calls;
create trigger mcp_calls_refuse_change before update or delete on public.mcp_calls
	for each row execute function app.journal_refuse_change('created_at', '');
create trigger mcp_calls_refuse_truncate before truncate on public.mcp_calls
	for each statement execute function app.journal_refuse_change('created_at', '');
\endif
-- sans effet de types : INC-374 (docs/SPEC-test-harness.md §3.24) — réécriture rejouable ; aucun objet n'est livré ni modifié au premier passage (crochet pre-push d'INC-165).
