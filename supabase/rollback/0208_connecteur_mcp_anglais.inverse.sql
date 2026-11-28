-- INC-286 lot 1 — MIGRATION INVERSE de `0208_connecteur_mcp_anglais.sql` (docs/PROD_MIGRATIONS.md ; docs/SPEC-mcp.md §19.3). NON APPLIQUÉE par le runner :
-- elle vit hors de `supabase/migrations/`. À jouer, dans une transaction, SEULEMENT avec le service `mcp` et la webapp de la révision d'avant redéployés,
-- après une sauvegarde. Mêmes gestes que la migration, correspondances renversées ; la conversion des valeurs est une bijection, rien n'est perdu.
-- Les définitions des fonctions sont celles d'AVANT : `0129` (mcp_autorise), `0090`, `0094`, `0143` (mcp_compte, mcp_poser_droits), `0093`, `0115`.

begin;

drop function public.mcp_is_allowed(uuid, text, text);
drop function public.mcp_register_account(uuid, text, text, text[], boolean);
drop function public.mcp_account_state(uuid, boolean);
drop function public.mcp_log_call(uuid, text, uuid, text, integer);
drop function public.mcp_list_accounts(integer);
drop function public.mcp_account(uuid);
drop function public.mcp_set_grants(uuid, uuid, jsonb);
drop function public.mcp_list_calls(uuid, text, bigint, integer);

alter table public.mcp_grants drop constraint mcp_grants_family_check;
alter table public.mcp_grants drop constraint mcp_grants_action_check;
alter table public.mcp_calls drop constraint mcp_calls_outcome_check;
drop trigger mcp_calls_refuse_change on public.mcp_calls;
drop trigger mcp_calls_refuse_truncate on public.mcp_calls;

alter table public.mcp_accounts rename to mcp_comptes;
alter table public.mcp_grants rename to mcp_droits;
alter table public.mcp_calls rename to mcp_journal;

alter table public.mcp_comptes rename column name to nom;
alter table public.mcp_comptes rename column first_connected_at to premiere_connexion;
alter table public.mcp_comptes rename column last_active_at to derniere_activite;
alter table public.mcp_droits rename column family to famille;
alter table public.mcp_droits rename column granted_by to accorde_par;
alter table public.mcp_droits rename column granted_at to accorde_le;
alter table public.mcp_journal rename column tool to outil;
alter table public.mcp_journal rename column outcome to issue;
alter table public.mcp_journal rename column duration_ms to duree_ms;
alter table public.mcp_journal rename column created_at to cree_le;

alter table public.mcp_comptes rename constraint mcp_accounts_pkey to mcp_comptes_pkey;
alter table public.mcp_comptes rename constraint mcp_accounts_email_form to mcp_comptes_email_forme;
alter table public.mcp_comptes rename constraint mcp_accounts_name_bounded to mcp_comptes_nom_borne;
alter table public.mcp_droits rename constraint mcp_grants_pkey to mcp_droits_pkey;
alter table public.mcp_droits rename constraint mcp_grants_sub_fkey to mcp_droits_sub_fkey;
alter table public.mcp_droits rename constraint mcp_grants_workspace_id_fkey to mcp_droits_workspace_id_fkey;
alter table public.mcp_droits rename constraint mcp_grants_granted_by_fkey to mcp_droits_accorde_par_fkey;
alter table public.mcp_journal rename constraint mcp_calls_pkey to mcp_journal_pkey;
alter table public.mcp_journal rename constraint mcp_calls_duration_check to mcp_journal_duree;
alter table public.mcp_journal rename constraint mcp_calls_tool_check to mcp_journal_outil;
alter index public.mcp_grants_by_workspace rename to mcp_droits_par_espace;
alter index public.mcp_calls_recent rename to mcp_journal_recents;
alter index public.mcp_calls_by_account rename to mcp_journal_par_compte;
alter sequence public.mcp_calls_id_seq rename to mcp_journal_id_seq;

update public.mcp_droits
   set famille = case famille when 'cards' then 'affaires' when 'revenues' then 'recettes' when 'time' then 'temps' when 'goals' then 'objectifs' when 'mail' then 'messagerie' else famille end,
       action = case action when 'read' then 'consulter' when 'create' then 'ajouter' when 'update' then 'modifier' when 'delete' then 'supprimer' else action end;
alter table public.mcp_journal disable trigger user;
update public.mcp_journal
   set issue = case issue when 'matrix_denied' then 'refus_matrice' when 'crm_denied' then 'refus_crm' when 'error' then 'erreur' when 'too_large' then 'trop_volumineux' else issue end;
alter table public.mcp_journal enable trigger user;

alter table public.mcp_droits add constraint mcp_droits_famille
	check (famille in ('structure', 'workflows', 'affaires', 'contacts', 'organizations', 'budgets', 'recettes', 'temps', 'objectifs', 'messagerie'));
alter table public.mcp_droits add constraint mcp_droits_action check (action in ('consulter', 'ajouter', 'modifier', 'supprimer'));
alter table public.mcp_journal add constraint mcp_journal_issue check (issue in ('ok', 'refus_matrice', 'refus_crm', 'erreur', 'trop_volumineux'));

create trigger mcp_journal_refuse_change before update or delete on public.mcp_journal
	for each row execute function app.journal_refuse_change('cree_le', '');
create trigger mcp_journal_refuse_truncate before truncate on public.mcp_journal
	for each statement execute function app.journal_refuse_change('cree_le', '');

create or replace function public.mcp_autorise(p_ws uuid, p_famille text, p_action text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	if p_famille is null or p_famille not in ('structure', 'workflows', 'affaires', 'contacts', 'organizations', 'budgets', 'recettes', 'temps', 'objectifs', 'messagerie') then
		raise exception 'famille_inconnue' using errcode = '22023';
	end if;
	if p_action is null or p_action not in ('consulter', 'ajouter', 'modifier', 'supprimer') then
		raise exception 'action_inconnue' using errcode = '22023';
	end if;
	return app.est_superadmin()
	    or exists (
		select 1 from public.mcp_droits d
		 where d.sub = (select auth.uid())
		   and d.workspace_id = p_ws
		   and d.famille = p_famille
		   and d.action = p_action
	);
end;
$$;

create or replace function public.mcp_inscrire_compte(
	p_sub uuid, p_email text, p_nom text, p_superadmins_initiaux text[] default '{}', p_admin_lelabs boolean default false
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
	adresse text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	nom     text := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_nom, ''), '[[:space:]]+', ' ', 'g'));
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

	insert into public.mcp_comptes (sub, email, nom)
	values (p_sub, adresse, nom)
	on conflict (sub) do update
	   set email = excluded.email, nom = excluded.nom, derniere_activite = pg_catalog.now();

	perform app.amorcer_superadmin(p_sub, adresse, nom, p_superadmins_initiaux);

	return pg_catalog.jsonb_build_object(
		'superadmin', app.est_superadmin_pour(p_sub, p_admin_lelabs),
		'droits', (select pg_catalog.count(*) from public.mcp_droits d where d.sub = p_sub)
	);
end;
$$;

create or replace function public.mcp_etat_compte(p_sub uuid, p_admin_lelabs boolean default false)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
	select pg_catalog.jsonb_build_object(
		'superadmin', app.est_superadmin_pour(p_sub, p_admin_lelabs),
		'droits', coalesce((
			select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('workspace_id', d.workspace_id, 'famille', d.famille, 'action', d.action)
			                            order by d.workspace_id, d.famille, d.action)
			  from public.mcp_droits d where d.sub = p_sub), '[]'::jsonb));
$$;

create or replace function public.mcp_journaliser(p_sub uuid, p_outil text, p_ws uuid, p_issue text, p_duree_ms integer)
returns void
language sql
volatile
security definer
set search_path = ''
as $$
	insert into public.mcp_journal (sub, outil, workspace_id, issue, duree_ms)
	values (p_sub, p_outil, p_ws, p_issue, greatest(coalesce(p_duree_ms, 0), 0));
$$;

create or replace function public.mcp_comptes_liste(p_limite integer default 200)
returns table (
	sub                uuid,
	nom                text,
	email              text,
	premiere_connexion timestamptz,
	derniere_activite  timestamptz,
	espaces_ouverts    integer,
	superadmin         boolean,
	avec_profil        boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	perform app.exiger_superadmin();
	return query
	select c.sub, coalesce(p.full_name, c.nom), c.email, c.premiere_connexion, c.derniere_activite,
	       (select pg_catalog.count(distinct d.workspace_id)::integer from public.mcp_droits d where d.sub = c.sub),
	       exists (select 1 from public.superadmins s where s.sub = c.sub),
	       p.id is not null
	  from public.mcp_comptes c
	  left join public.profiles p on p.id = c.sub
	 order by c.derniere_activite desc, c.sub
	 limit least(greatest(coalesce(p_limite, 200), 1), 200);
end;
$$;

create or replace function public.mcp_journal_liste(
	p_sub uuid default null, p_issue text default null, p_avant bigint default null, p_limite integer default 50
)
returns table (
	id           bigint,
	sub          uuid,
	nom          text,
	outil        text,
	workspace_id uuid,
	espace_nom   text,
	issue        text,
	duree_ms     integer,
	cree_le      timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	perform app.exiger_superadmin();
	if p_issue is not null and p_issue not in ('ok', 'refus_matrice', 'refus_crm', 'erreur', 'trop_volumineux') then
		raise exception 'issue_invalide' using errcode = '22023';
	end if;
	return query
	select j.id, j.sub, coalesce(p.full_name, c.nom), j.outil, j.workspace_id, w.name, j.issue, j.duree_ms, j.cree_le
	  from public.mcp_journal j
	  left join public.profiles p on p.id = j.sub
	  left join public.mcp_comptes c on c.sub = j.sub
	  left join public.workspaces w on w.id = j.workspace_id
	 where (p_sub is null or j.sub = p_sub)
	   and (p_issue is null or j.issue = p_issue)
	   and (p_avant is null or j.id < p_avant)
	 order by j.id desc
	 limit least(greatest(coalesce(p_limite, 50), 1), 200);
end;
$$;

create or replace function public.mcp_compte(p_sub uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	familles constant text[] := array['structure', 'workflows', 'affaires', 'contacts', 'organizations', 'budgets', 'recettes', 'temps', 'objectifs', 'messagerie'];
	actions  constant text[] := array['consulter', 'ajouter', 'modifier', 'supprimer'];
	profil   public.profiles%rowtype;
	compte   public.mcp_comptes%rowtype;
begin
	perform app.exiger_superadmin();
	select * into profil from public.profiles p where p.id = p_sub;
	select * into compte from public.mcp_comptes c where c.sub = p_sub;
	if profil.id is null and compte.sub is null then
		perform app.raise_http_error(404, 'profil_introuvable');
	end if;
	return pg_catalog.jsonb_build_object(
		'sub', p_sub,
		'nom', coalesce(profil.full_name, compte.nom),
		'email', compte.email,
		'avec_profil', profil.id is not null,
		'connecte', compte.sub is not null,
		'premiere_connexion', compte.premiere_connexion,
		'derniere_activite', compte.derniere_activite,
		'superadmin', exists (select 1 from public.superadmins s where s.sub = p_sub),
		'espaces', coalesce((
			select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
			         'workspace_id', w.id,
			         'slug', w.slug,
			         'nom', w.name,
			         'role', (select m.role from public.workspace_members m where m.workspace_id = w.id and m.user_id = p_sub),
			         'droits', coalesce((
			           select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_array(d.famille, d.action)
			                    order by pg_catalog.array_position(familles, d.famille),
			                             pg_catalog.array_position(actions, d.action))
			             from public.mcp_droits d
			            where d.sub = p_sub and d.workspace_id = w.id), '[]'::jsonb))
			       order by w.name, w.slug)
			  from public.workspaces w), '[]'::jsonb));
end;
$function$
;

create or replace function public.mcp_poser_droits(p_sub uuid, p_ws uuid, p_droits jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	familles constant text[] := array['structure', 'workflows', 'affaires', 'contacts', 'organizations', 'budgets', 'recettes', 'temps', 'objectifs', 'messagerie'];
	actions  constant text[] := array['consulter', 'ajouter', 'modifier', 'supprimer'];
	couple   jsonb;
	avant    jsonb;
	apres    jsonb;
begin
	perform app.exiger_superadmin();
	if p_sub is null or not exists (select 1 from public.profiles p where p.id = p_sub) then
		perform app.raise_http_error(404, 'profil_introuvable');
	end if;
	perform app.plateforme_espace_existe(p_ws);
	if p_droits is null or pg_catalog.jsonb_typeof(p_droits) <> 'array' then
		raise exception 'droit_invalide' using errcode = '22023';
	end if;
	for couple in select e.value from pg_catalog.jsonb_array_elements(p_droits) e loop
		if pg_catalog.jsonb_typeof(couple) <> 'array' or pg_catalog.jsonb_array_length(couple) <> 2
		   or pg_catalog.jsonb_typeof(couple -> 0) <> 'string' or pg_catalog.jsonb_typeof(couple -> 1) <> 'string'
		   or not ((couple ->> 0) = any (familles)) or not ((couple ->> 1) = any (actions)) then
			raise exception 'droit_invalide' using errcode = '22023';
		end if;
	end loop;

	select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_array(d.famille, d.action)
	                  order by pg_catalog.array_position(familles, d.famille), pg_catalog.array_position(actions, d.action)),
	                '[]'::jsonb)
	  into avant
	  from public.mcp_droits d where d.sub = p_sub and d.workspace_id = p_ws;
	select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_array(x.famille, x.action)
	                  order by pg_catalog.array_position(familles, x.famille), pg_catalog.array_position(actions, x.action)),
	                '[]'::jsonb)
	  into apres
	  from (select distinct e.value ->> 0 as famille, e.value ->> 1 as action
	          from pg_catalog.jsonb_array_elements(p_droits) e) x;
	if avant = apres then
		return;
	end if;

	delete from public.mcp_droits d
	 where d.sub = p_sub and d.workspace_id = p_ws
	   and not exists (select 1 from pg_catalog.jsonb_array_elements(p_droits) e
	                    where e.value ->> 0 = d.famille and e.value ->> 1 = d.action);
	insert into public.mcp_droits (sub, workspace_id, famille, action, accorde_par)
	select distinct p_sub, p_ws, e.value ->> 0, e.value ->> 1, (select auth.uid())
	  from pg_catalog.jsonb_array_elements(p_droits) e
	on conflict (sub, workspace_id, famille, action) do nothing;

	perform app.journaliser_plateforme('mcp_droits_poses', p_ws, pg_catalog.jsonb_build_object(
		'nom', app.plateforme_nom_profil(p_sub),
		'espace', app.plateforme_nom_espace(p_ws),
		'avant', avant,
		'apres', apres));
end;
$function$
;

-- `plateforme_utilisateurs` d'avant (`0093`) et `app.purge_audit_logs` d'avant (`0115`).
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
	       -- Les appartenances, dans l'ordre des noms d'espace : chaque entrée mène à la fiche de l'espace (§5.56).
	       coalesce((
	         select pg_catalog.jsonb_agg(
	                  pg_catalog.jsonb_build_object('slug', w.slug, 'nom', w.name, 'role', m.role)
	                  order by w.name, w.slug)
	           from public.workspace_members m
	           join public.workspaces w on w.id = m.workspace_id
	          where m.user_id = p.id
	       ), '[]'::jsonb),
	       (select c.derniere_activite from public.mcp_comptes c where c.sub = p.id)
	  from public.profiles p
	 -- `unaccent` à deux arguments, dictionnaire qualifié, comme `plateforme_profils` : sous `search_path` vide, la forme
	 -- à un argument ne trouve pas son dictionnaire. Les métacaractères de `ilike` saisis sont échappés.
	 where motif = ''
	    or extensions.unaccent('extensions.unaccent'::regdictionary, p.full_name) ilike
	       '%' || pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(
	                 extensions.unaccent('extensions.unaccent'::regdictionary, motif),
	                 '\', '\\'), '%', '\%'), '_', '\_') || '%'
	 order by p.full_name, p.id
	 limit limite;
end;
$$;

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
	with purgees as (delete from public.mcp_journal j where j.cree_le < avant returning 1)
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

do $$
declare
	f text;
begin
	foreach f in array array[
		'public.mcp_autorise(uuid, text, text)',
		'public.mcp_inscrire_compte(uuid, text, text, text[], boolean)',
		'public.mcp_etat_compte(uuid, boolean)',
		'public.mcp_journaliser(uuid, text, uuid, text, integer)'
	] loop
		execute pg_catalog.format('alter function %s owner to postgres', f);
		execute pg_catalog.format('revoke all on function %s from public, anon, authenticated, service_role', f);
	end loop;
	foreach f in array array[
		'public.mcp_comptes_liste(integer)',
		'public.mcp_compte(uuid)',
		'public.mcp_poser_droits(uuid, uuid, jsonb)',
		'public.mcp_journal_liste(uuid, text, bigint, integer)'
	] loop
		execute pg_catalog.format('alter function %s owner to postgres', f);
		execute pg_catalog.format('revoke all on function %s from public, anon, authenticated', f);
	end loop;
end;
$$;
grant execute on function public.mcp_autorise(uuid, text, text) to authenticated;
grant execute on function public.mcp_inscrire_compte(uuid, text, text, text[], boolean) to service_role;
grant execute on function public.mcp_etat_compte(uuid, boolean) to service_role;
grant execute on function public.mcp_journaliser(uuid, text, uuid, text, integer) to service_role;
grant execute on function public.mcp_comptes_liste(integer) to authenticated;
grant execute on function public.mcp_compte(uuid) to authenticated;
grant execute on function public.mcp_poser_droits(uuid, uuid, jsonb) to authenticated;
grant execute on function public.mcp_journal_liste(uuid, text, bigint, integer) to authenticated;

commit;
