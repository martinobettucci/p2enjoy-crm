-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot H » du backlog) : la migration INVERSE de `0211_plateforme_anglais.sql` — hors du runner.
-- @spec docs/SPEC-plateforme.md §13.3 (retour arrière) ; docs/PROD_MIGRATIONS.md ; CLAUDE.md §9, §12
--
-- Rend le journal, le drapeau et les fonctions à l'état d'AVANT : les actions et les clés du détail reviennent aux mots d'avant (une paire du connecteur
-- écrite en anglais avant le lot revient, elle aussi, aux mots d'avant : le détail reste lisible, aux mots près), les tables et colonnes reprennent
-- leurs anciens noms, les anciennes fonctions sont recréées à l'identique avec leurs privilèges, les nouvelles supprimées. Elle suppose la webapp et le
-- seed précédents. Une seule transaction ; À JOUER PAR UN HUMAIN, jamais par le runner.

begin;

-- Les déclencheurs d'ajout seul et la contrainte d'action s'effacent le temps de la conversion, dans la même transaction.
alter table public.platform_events drop constraint platform_events_action_check;
drop trigger platform_events_refuse_change on public.platform_events;
drop trigger platform_events_refuse_truncate on public.platform_events;

do $$
declare
	hors integer;
begin
	select pg_catalog.count(*) into hors from public.platform_events
	 where action not in ('superadmin_bootstrapped', 'superadmin_granted', 'superadmin_revoked', 'workspace_created', 'workspace_updated', 'workspace_deleted', 'member_set', 'member_removed', 'invitation_created', 'invitation_removed', 'mcp_grants_set', 'logs_purged', 'card_addresses_regenerated', 'track_moved', 'connector_instructions_set');
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s ligne(s) du journal d''action inconnue', hors);
	end if;
end;
$$;

create function pg_temp.inc286l2_cles(d jsonb, m jsonb) returns jsonb language sql immutable as $f$
	select coalesce(pg_catalog.jsonb_object_agg(coalesce(m ->> k.key, k.key), k.value), '{}'::pg_catalog.jsonb)
	  from pg_catalog.jsonb_each(d) k
$f$;

create function pg_temp.inc286l2_paires(a jsonb) returns jsonb language sql immutable as $f$
	select case when pg_catalog.jsonb_typeof(a) = 'array' then coalesce((
		select pg_catalog.jsonb_agg(
			case when pg_catalog.jsonb_typeof(e.value) = 'array' then
				case when pg_catalog.jsonb_array_length(e.value) = 2
				     then pg_catalog.jsonb_build_array(coalesce(f.ancien, e.value ->> 0), coalesce(c.ancien, e.value ->> 1))
				     else e.value end
			else e.value end order by e.ord)
		  from pg_catalog.jsonb_array_elements(a) with ordinality as e (value, ord)
		  left join (values ('affaires', 'cards'), ('recettes', 'revenues'), ('temps', 'time'), ('objectifs', 'goals'), ('messagerie', 'mail')) f (ancien, nouveau)
		    on f.nouveau = e.value ->> 0
		  left join (values ('consulter', 'read'), ('ajouter', 'create'), ('modifier', 'update'), ('supprimer', 'delete')) c (ancien, nouveau)
		    on c.nouveau = e.value ->> 1
	), '[]'::pg_catalog.jsonb) else a end
$f$;

create function pg_temp.inc286l2_espace_modifie(d jsonb) returns jsonb language plpgsql immutable as $f$
declare
	r jsonb := pg_temp.inc286l2_cles(d, '{"before": "avant", "after": "apres"}');
	m constant jsonb := '{"name": "nom", "inbound_domain": "domaine_entrant"}';
begin
	if r ? 'avant' and pg_catalog.jsonb_typeof(r -> 'avant') = 'object' then
		r := pg_catalog.jsonb_set(r, '{avant}', pg_temp.inc286l2_cles(r -> 'avant', m));
	end if;
	if r ? 'apres' and pg_catalog.jsonb_typeof(r -> 'apres') = 'object' then
		r := pg_catalog.jsonb_set(r, '{apres}', pg_temp.inc286l2_cles(r -> 'apres', m));
	end if;
	return r;
end;
$f$;

create function pg_temp.inc286l2_droits(d jsonb) returns jsonb language plpgsql immutable as $f$
declare
	r jsonb := pg_temp.inc286l2_cles(d, '{"user_name": "nom", "workspace_name": "espace", "before": "avant", "after": "apres"}');
begin
	if r ? 'avant' then r := pg_catalog.jsonb_set(r, '{avant}', pg_temp.inc286l2_paires(r -> 'avant')); end if;
	if r ? 'apres' then r := pg_catalog.jsonb_set(r, '{apres}', pg_temp.inc286l2_paires(r -> 'apres')); end if;
	return r;
end;
$f$;

update public.platform_events e set
	action = case e.action
		when 'superadmin_bootstrapped' then 'superadmin_amorce'
		when 'superadmin_granted' then 'superadmin_accorde'
		when 'superadmin_revoked' then 'superadmin_retire'
		when 'workspace_created' then 'espace_cree'
		when 'workspace_updated' then 'espace_modifie'
		when 'workspace_deleted' then 'espace_supprime'
		when 'member_set' then 'membre_pose'
		when 'member_removed' then 'membre_retire'
		when 'invitation_created' then 'attente_inscrite'
		when 'invitation_removed' then 'attente_retiree'
		when 'mcp_grants_set' then 'mcp_droits_poses'
		else e.action end,
	details = case e.action
		when 'superadmin_bootstrapped' then pg_temp.inc286l2_cles(e.details, '{"user_name": "nom"}')
		when 'superadmin_granted' then pg_temp.inc286l2_cles(e.details, '{"user_name": "nom"}')
		when 'superadmin_revoked' then pg_temp.inc286l2_cles(e.details, '{"user_name": "nom"}')
		when 'workspace_created' then pg_temp.inc286l2_cles(e.details, '{"name": "nom", "inbound_domain": "domaine_entrant"}')
		when 'workspace_updated' then pg_temp.inc286l2_espace_modifie(e.details)
		when 'workspace_deleted' then pg_temp.inc286l2_cles(e.details, '{"name": "nom", "members": "membres", "cards": "affaires"}')
		when 'member_set' then pg_temp.inc286l2_cles(e.details, '{"user_name": "nom", "workspace_name": "espace", "before": "avant", "after": "apres"}')
		when 'member_removed' then pg_temp.inc286l2_cles(e.details, '{"user_name": "nom", "workspace_name": "espace"}')
		when 'invitation_created' then pg_temp.inc286l2_cles(e.details, '{"workspace_name": "espace", "before": "avant", "after": "apres"}')
		when 'invitation_removed' then pg_temp.inc286l2_cles(e.details, '{"workspace_name": "espace"}')
		when 'mcp_grants_set' then pg_temp.inc286l2_droits(e.details)
		else e.details end
 where e.action in ('superadmin_bootstrapped', 'superadmin_granted', 'superadmin_revoked', 'workspace_created', 'workspace_updated', 'workspace_deleted', 'member_set', 'member_removed', 'invitation_created', 'invitation_removed', 'mcp_grants_set');

drop function pg_temp.inc286l2_droits(jsonb);
drop function pg_temp.inc286l2_espace_modifie(jsonb);
drop function pg_temp.inc286l2_paires(jsonb);
drop function pg_temp.inc286l2_cles(jsonb, jsonb);

alter table public.superadmins rename constraint superadmins_granted_by_fkey to superadmins_accorde_par_fkey;
alter table public.superadmins rename column granted_at to accorde_le;
alter table public.superadmins rename column granted_by to accorde_par;

alter sequence public.platform_events_id_seq rename to plateforme_journal_id_seq;
alter index public.platform_events_recent rename to plateforme_journal_recents;
alter table public.platform_events rename constraint platform_events_actor_id_fkey to plateforme_journal_acteur_fkey;
alter table public.platform_events rename constraint platform_events_pkey to plateforme_journal_pkey;
alter table public.platform_events rename column created_at to cree_le;
alter table public.platform_events rename column details to cible;
alter table public.platform_events rename column action to geste;
alter table public.platform_events rename column actor_id to acteur;
alter table public.platform_events rename to plateforme_journal;

alter table public.plateforme_journal add constraint plateforme_journal_geste_check
	check (geste = any (array['superadmin_amorce', 'superadmin_accorde', 'superadmin_retire', 'espace_cree', 'espace_modifie', 'espace_supprime', 'membre_pose', 'membre_retire', 'attente_inscrite', 'attente_retiree', 'mcp_droits_poses', 'logs_purged', 'card_addresses_regenerated', 'track_moved', 'connector_instructions_set']));
create trigger plateforme_journal_refuse_change
	before delete or update on public.plateforme_journal
	for each row execute function app.journal_refuse_change('cree_le', 'acteur');
create trigger plateforme_journal_refuse_truncate
	before truncate on public.plateforme_journal
	for each statement execute function app.journal_refuse_change('cree_le', 'acteur');

comment on table public.plateforme_journal is 'CRM-101 — docs/SPEC-plateforme.md §5.2. Journal des gestes de la plateforme et du connecteur, ajout seul.';
comment on table public.superadmins is 'CRM-101 — docs/SPEC-plateforme.md §5.1. Drapeau superadministrateur en base ; aucune lecture par l''API.';

-- ---- 5a. (inverse) les nouveaux noms supprimés, les anciens recréés à l'identique ----
drop function app.bootstrap_superadmin(uuid,text,text,text[]);
CREATE FUNCTION app.amorcer_superadmin(p_sub uuid, p_email text, p_nom text, p_liste text[])
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	nom     text;
begin
	if p_sub is null or adresse = '' or p_liste is null or pg_catalog.cardinality(p_liste) = 0 then
		return false;
	end if;

	perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('p2enjoy-crm/superadmins'));

	if exists (select 1 from public.superadmins) then
		return false;
	end if;
	if not exists (
		select 1 from pg_catalog.unnest(p_liste) as l (entree)
		 where pg_catalog.lower(pg_catalog.btrim(l.entree)) = adresse
	) then
		return false;
	end if;

	-- Le profil, s'il manque : même chaîne de repli que `ouvrir_session_sso` (docs/SPEC-session-sso.md §6.2, point 3).
	nom := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_nom, ''), '[[:space:]]+', ' ', 'g'));
	if nom = '' then
		nom := pg_catalog.split_part(adresse, '@', 1);
	end if;
	nom := pg_catalog.btrim(pg_catalog.left(nom, 120));
	if nom = '' then
		nom := 'Utilisateur ' || pg_catalog.left(p_sub::text, 8);
	end if;
	insert into public.profiles (id, full_name) values (p_sub, nom) on conflict (id) do nothing;

	insert into public.superadmins (sub, accorde_par) values (p_sub, null);
	insert into public.plateforme_journal (acteur, geste, cible)
	values (null, 'superadmin_amorce', pg_catalog.jsonb_build_object('sub', p_sub, 'nom', app.plateforme_nom_profil(p_sub)));
	return true;
end;
$function$;
revoke all on function app.amorcer_superadmin(uuid,text,text,text[]) from public, anon, authenticated, service_role;
comment on function app.amorcer_superadmin(uuid,text,text,text[]) is 'CRM-101 — docs/SPEC-plateforme.md §3. Amorçage unique, sous verrou consultatif, tant que superadmins est vide.';

drop function app.is_superadmin_for(uuid,boolean);
CREATE FUNCTION app.est_superadmin_pour(p_sub uuid, p_admin_lelabs boolean)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select coalesce(p_admin_lelabs, false)
	    or exists (select 1 from public.superadmins s where s.sub = p_sub);
$function$;
revoke all on function app.est_superadmin_pour(uuid,boolean) from public, anon, authenticated, service_role;
grant execute on function app.est_superadmin_pour(uuid,boolean) to service_role;

drop function app.is_superadmin();
CREATE FUNCTION app.est_superadmin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select (select app.est_admin_lelabs())
	    or exists (select 1 from public.superadmins s where s.sub = (select auth.uid()));
$function$;
revoke all on function app.est_superadmin() from public, anon, authenticated, service_role;
grant execute on function app.est_superadmin() to authenticated, service_role;
comment on function app.est_superadmin() is 'CRM-101 — docs/SPEC-plateforme.md §2, §5.3. Porteur de lelabs_admin, ou ligne de public.superadmins pour l''appelant.';

drop function app.require_superadmin();
CREATE FUNCTION app.exiger_superadmin()
 RETURNS void
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	if not app.est_superadmin() then
		raise exception 'reserve_aux_superadministrateurs' using errcode = '42501';
	end if;
end;
$function$;
revoke all on function app.exiger_superadmin() from public, anon, authenticated, service_role;

drop function app.log_platform_event(text,uuid,jsonb);
CREATE FUNCTION app.journaliser_plateforme(p_geste text, p_ws uuid, p_cible jsonb)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
	insert into public.plateforme_journal (acteur, geste, workspace_id, cible)
	values ((select auth.uid()), p_geste, p_ws, coalesce(p_cible, '{}'::jsonb));
$function$;
revoke all on function app.journaliser_plateforme(text,uuid,jsonb) from public, anon, authenticated, service_role;

drop function app.platform_domain(text);
CREATE FUNCTION app.plateforme_domaine(p_domaine text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
declare
	domaine text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_domaine, '')));
begin
	if domaine = '' then
		return null;
	end if;
	if pg_catalog.char_length(domaine) > 253
	   or domaine !~ '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$' then
		raise exception 'domaine_invalide' using errcode = '22023';
	end if;
	return domaine;
end;
$function$;
revoke all on function app.plateforme_domaine(text) from public, anon, authenticated, service_role;

drop function app.platform_workspace_exists(uuid);
CREATE FUNCTION app.plateforme_espace_existe(p_ws uuid)
 RETURNS void
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	if p_ws is null or not exists (select 1 from public.workspaces w where w.id = p_ws) then
		perform app.raise_http_error(404, 'espace_introuvable');
	end if;
end;
$function$;
revoke all on function app.plateforme_espace_existe(uuid) from public, anon, authenticated, service_role;

drop function app.platform_workspace_name(uuid);
CREATE FUNCTION app.plateforme_nom_espace(p_ws uuid)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select w.name from public.workspaces w where w.id = p_ws;
$function$;
revoke all on function app.plateforme_nom_espace(uuid) from public, anon, authenticated, service_role;

drop function app.platform_profile_name(uuid);
CREATE FUNCTION app.plateforme_nom_profil(p_user uuid)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select p.full_name from public.profiles p where p.id = p_user;
$function$;
revoke all on function app.plateforme_nom_profil(uuid) from public, anon, authenticated, service_role;

drop function app.platform_name(text);
CREATE FUNCTION app.plateforme_nom(p_nom text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
declare
	nom text := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_nom, ''), '[[:space:]]+', ' ', 'g'));
begin
	if nom = '' or pg_catalog.char_length(nom) > 120 then
		raise exception 'nom_invalide' using errcode = '22023';
	end if;
	return nom;
end;
$function$;
revoke all on function app.plateforme_nom(text) from public, anon, authenticated, service_role;

drop function app.platform_role(text);
CREATE FUNCTION app.plateforme_role(p_role text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
begin
	if p_role is null or p_role not in ('admin', 'business_developer', 'viewer') then
		raise exception 'role_invalide' using errcode = '22023';
	end if;
	return p_role;
end;
$function$;
revoke all on function app.plateforme_role(text) from public, anon, authenticated, service_role;

drop function public.is_superadmin();
CREATE FUNCTION public.est_superadmin()
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select app.est_superadmin();
$function$;
revoke all on function public.est_superadmin() from public, anon, authenticated, service_role;
grant execute on function public.est_superadmin() to authenticated, service_role;
comment on function public.est_superadmin() is 'CRM-101 — docs/SPEC-plateforme.md §5.3. Aide d''interface ; chaque fonction de la plateforme refait sa garde.';

drop function public.platform_list_invitations(uuid);
CREATE FUNCTION public.plateforme_attentes(p_ws uuid)
 RETURNS TABLE(email text, role text, invite_par text, depuis timestamp with time zone, refus_motif text, refus_premier timestamp with time zone, refus_dernier timestamp with time zone, refus_nombre integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_ws);
	return query
	select i.email, i.role, p.full_name, i.created_at, r.motif, r.premier_refus, r.dernier_refus, r.refus
	  from public.workspace_invitations i
	  left join public.profiles p on p.id = i.invited_by
	  left join public.admission_refus r
	    on r.workspace_id = i.workspace_id
	   and r.email = i.email
	   and r.dernier_refus > now() - interval '90 days'
	 where i.workspace_id = p_ws
	 order by i.email;
end;
$function$;
revoke all on function public.plateforme_attentes(uuid) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_attentes(uuid) to authenticated, service_role;
comment on function public.plateforme_attentes(uuid) is 'CRM-101 — docs/SPEC-plateforme.md §6.4 ; CRM-109 — docs/SPEC-refus-admission.md §3. Les attentes d''un espace, avec la trace de leur dernier refus d''admission (90 jours au plus). Réservée au superadministrateur.';

drop function public.platform_create_workspace(text,text,text);
CREATE FUNCTION public.plateforme_creer_espace(p_nom text, p_slug text, p_domaine_entrant text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	nom        text;
	slug       text := pg_catalog.btrim(coalesce(p_slug, ''));
	domaine    text;
	cree       uuid;
	contrainte text;
begin
	perform app.exiger_superadmin();
	nom := app.plateforme_nom(p_nom);
	if pg_catalog.char_length(slug) not between 2 and 63 or slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' then
		raise exception 'identifiant_invalide' using errcode = '22023';
	end if;
	domaine := app.plateforme_domaine(p_domaine_entrant);

	begin
		insert into public.workspaces (name, slug, inbound_domain, settings)
		values (nom, slug, domaine, '{}'::jsonb)
		returning id into cree;
	exception
		when unique_violation then
			raise exception 'identifiant_pris' using errcode = '23505';
		when check_violation then
			-- `CRM-161` (§15.1) : le slug d'une route globale, nommé ; toute autre contrainte garde son refus d'origine.
			get stacked diagnostics contrainte = constraint_name;
			if contrainte = 'workspaces_slug_not_reserved' then
				raise exception 'identifiant_reserve' using errcode = '23514';
			end if;
			raise;
	end;

	perform app.journaliser_plateforme('espace_cree', cree,
		pg_catalog.jsonb_build_object('nom', nom, 'slug', slug, 'domaine_entrant', domaine));
	return cree;
end;
$function$;
revoke all on function public.plateforme_creer_espace(text,text,text) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_creer_espace(text,text,text) to authenticated, service_role;

drop function public.platform_list_workspaces();
CREATE FUNCTION public.plateforme_espaces()
 RETURNS TABLE(id uuid, nom text, slug text, domaine_entrant text, membres integer, administrateurs integer, attentes integer, cree_le timestamp with time zone, card_address_prefix text, card_addresses_to_regenerate integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	return query
	select w.id, w.name, w.slug, w.inbound_domain,
	       (select pg_catalog.count(*)::integer from public.workspace_members m where m.workspace_id = w.id),
	       (select pg_catalog.count(*)::integer from public.workspace_members m
	         where m.workspace_id = w.id and m.role = 'admin'),
	       (select pg_catalog.count(*)::integer from public.workspace_invitations i where i.workspace_id = w.id),
	       w.created_at,
	       w.card_address_prefix,
	       (select pg_catalog.count(*)::integer from public.cards c
	         where c.workspace_id = w.id and not app.card_address_has_prefix(c.email_local_part, w.card_address_prefix))
	  from public.workspaces w
	 order by w.name, w.slug;
end;
$function$;
revoke all on function public.plateforme_espaces() from public, anon, authenticated, service_role;
grant execute on function public.plateforme_espaces() to authenticated, service_role;

drop function public.platform_create_invitation(uuid,text,text);
CREATE FUNCTION public.plateforme_inviter(p_ws uuid, p_email text, p_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse    text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	role_voulu text;
	role_avant text;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_ws);
	role_voulu := app.plateforme_role(p_role);

	delete from public.workspace_invitations i
	 where i.workspace_id = p_ws and i.email = adresse
	returning i.role into role_avant;

	begin
		insert into public.workspace_invitations (workspace_id, email, role, invited_by)
		values (p_ws, adresse, role_voulu, (select auth.uid()));
	exception when check_violation or not_null_violation then
		raise exception 'adresse_invalide' using errcode = '22023';
	end;

	perform app.journaliser_plateforme('attente_inscrite', p_ws, pg_catalog.jsonb_build_object(
		'email', adresse, 'espace', app.plateforme_nom_espace(p_ws), 'avant', role_avant, 'apres', role_voulu));
end;
$function$;
revoke all on function public.plateforme_inviter(uuid,text,text) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_inviter(uuid,text,text) to authenticated, service_role;

drop function public.platform_list_events(bigint,integer);
CREATE FUNCTION public.plateforme_journal_liste(p_avant bigint DEFAULT NULL::bigint, p_limite integer DEFAULT 50)
 RETURNS TABLE(id bigint, acteur_nom text, geste text, workspace_id uuid, cible jsonb, cree_le timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	limite integer := least(greatest(coalesce(p_limite, 50), 1), 200);
begin
	perform app.exiger_superadmin();
	return query
	select j.id, p.full_name, j.geste, j.workspace_id, j.cible, j.cree_le
	  from public.plateforme_journal j
	  left join public.profiles p on p.id = j.acteur
	 where p_avant is null or j.id < p_avant
	 order by j.id desc
	 limit limite;
end;
$function$;
revoke all on function public.plateforme_journal_liste(bigint,integer) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_journal_liste(bigint,integer) to authenticated, service_role;

drop function public.platform_list_members(uuid);
CREATE FUNCTION public.plateforme_membres(p_ws uuid)
 RETURNS TABLE(user_id uuid, nom text, role text, superadmin boolean, depuis timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_ws);
	return query
	select m.user_id, p.full_name, m.role,
	       exists (select 1 from public.superadmins s where s.sub = m.user_id),
	       m.created_at
	  from public.workspace_members m
	  join public.profiles p on p.id = m.user_id
	 where m.workspace_id = p_ws
	 order by (m.role = 'admin') desc, p.full_name, m.user_id;
end;
$function$;
revoke all on function public.plateforme_membres(uuid) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_membres(uuid) to authenticated, service_role;

drop function public.platform_update_workspace(uuid,text,text,text);
CREATE FUNCTION public.plateforme_modifier_espace(p_id uuid, p_nom text, p_domaine_entrant text, p_card_address_prefix text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	nom     text;
	domaine text;
	prefixe text;
	avant   public.workspaces;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_id);
	nom := app.plateforme_nom(p_nom);
	domaine := app.plateforme_domaine(p_domaine_entrant);

	select * into avant from public.workspaces w where w.id = p_id for update;
	prefixe := case when p_card_address_prefix is null then avant.card_address_prefix
	                else app.card_address_prefix_normalize(p_card_address_prefix) end;
	update public.workspaces w set name = nom, inbound_domain = domaine, card_address_prefix = prefixe where w.id = p_id;

	perform app.journaliser_plateforme('espace_modifie', p_id, pg_catalog.jsonb_build_object(
		'avant', pg_catalog.jsonb_build_object('nom', avant.name, 'domaine_entrant', avant.inbound_domain,
		                                       'card_address_prefix', avant.card_address_prefix),
		'apres', pg_catalog.jsonb_build_object('nom', nom, 'domaine_entrant', domaine,
		                                       'card_address_prefix', prefixe)));
end;
$function$;
revoke all on function public.plateforme_modifier_espace(uuid,text,text,text) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_modifier_espace(uuid,text,text,text) to authenticated, service_role;

drop function public.platform_set_member(uuid,uuid,text);
CREATE FUNCTION public.plateforme_poser_membre(p_ws uuid, p_user uuid, p_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	role_voulu  text;
	role_avant  text;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_ws);
	role_voulu := app.plateforme_role(p_role);
	if p_user is null or not exists (select 1 from public.profiles p where p.id = p_user) then
		perform app.raise_http_error(404, 'profil_introuvable');
	end if;

	select m.role into role_avant
	  from public.workspace_members m
	 where m.workspace_id = p_ws and m.user_id = p_user
	   for update;

	if role_avant is null then
		insert into public.workspace_members (workspace_id, user_id, role) values (p_ws, p_user, role_voulu);
	elsif role_avant is distinct from role_voulu then
		update public.workspace_members m set role = role_voulu
		 where m.workspace_id = p_ws and m.user_id = p_user;
	else
		return;
	end if;

	perform app.journaliser_plateforme('membre_pose', p_ws, pg_catalog.jsonb_build_object(
		'user_id', p_user, 'nom', app.plateforme_nom_profil(p_user), 'espace', app.plateforme_nom_espace(p_ws),
		'avant', role_avant, 'apres', role_voulu));
end;
$function$;
revoke all on function public.plateforme_poser_membre(uuid,uuid,text) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_poser_membre(uuid,uuid,text) to authenticated, service_role;

drop function public.platform_set_superadmin(uuid,boolean);
CREATE FUNCTION public.plateforme_poser_superadmin(p_user uuid, p_actif boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	if p_user is null or not exists (select 1 from public.profiles p where p.id = p_user) then
		perform app.raise_http_error(404, 'profil_introuvable');
	end if;
	perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('p2enjoy-crm/superadmins'));

	if coalesce(p_actif, false) then
		insert into public.superadmins (sub, accorde_par) values (p_user, (select auth.uid()))
		on conflict (sub) do nothing;
		if found then
			perform app.journaliser_plateforme('superadmin_accorde', null,
				pg_catalog.jsonb_build_object('sub', p_user, 'nom', app.plateforme_nom_profil(p_user)));
		end if;
	else
		if not exists (select 1 from public.superadmins s where s.sub = p_user) then
			return;
		end if;
		if (select pg_catalog.count(*) from public.superadmins) <= 1 then
			raise exception 'dernier_superadministrateur' using errcode = 'P0001';
		end if;
		delete from public.superadmins s where s.sub = p_user;
		perform app.journaliser_plateforme('superadmin_retire', null,
			pg_catalog.jsonb_build_object('sub', p_user, 'nom', app.plateforme_nom_profil(p_user)));
	end if;
end;
$function$;
revoke all on function public.plateforme_poser_superadmin(uuid,boolean) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_poser_superadmin(uuid,boolean) to authenticated, service_role;

drop function public.platform_list_profiles(text,integer);
CREATE FUNCTION public.plateforme_profils(p_recherche text DEFAULT NULL::text, p_limite integer DEFAULT 50)
 RETURNS TABLE(id uuid, nom text, espaces integer, superadmin boolean, cree_le timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	motif  text := pg_catalog.btrim(coalesce(p_recherche, ''));
	limite integer := least(greatest(coalesce(p_limite, 50), 1), 200);
begin
	perform app.exiger_superadmin();
	return query
	select p.id, p.full_name,
	       (select pg_catalog.count(*)::integer from public.workspace_members m where m.user_id = p.id),
	       exists (select 1 from public.superadmins s where s.sub = p.id),
	       p.created_at
	  from public.profiles p
	 -- `unaccent` à deux arguments, dictionnaire qualifié : sous `search_path` vide, la forme à un argument ne trouve
	 -- pas son dictionnaire. Les métacaractères de `ilike` saisis sont échappés : la recherche est littérale.
	 where motif = ''
	    or extensions.unaccent('extensions.unaccent'::regdictionary, p.full_name) ilike
	       '%' || pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(
	                 extensions.unaccent('extensions.unaccent'::regdictionary, motif),
	                 '\', '\\'), '%', '\%'), '_', '\_') || '%'
	 order by p.full_name, p.id
	 limit limite;
end;
$function$;
revoke all on function public.plateforme_profils(text,integer) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_profils(text,integer) to authenticated, service_role;

drop function public.platform_remove_invitation(uuid,text);
CREATE FUNCTION public.plateforme_retirer_attente(p_ws uuid, p_email text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse    text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	role_avant text;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_ws);

	delete from public.workspace_invitations i
	 where i.workspace_id = p_ws and i.email = adresse
	returning i.role into role_avant;
	if role_avant is null then
		return;
	end if;

	perform app.journaliser_plateforme('attente_retiree', p_ws, pg_catalog.jsonb_build_object(
		'email', adresse, 'espace', app.plateforme_nom_espace(p_ws), 'role', role_avant));
end;
$function$;
revoke all on function public.plateforme_retirer_attente(uuid,text) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_retirer_attente(uuid,text) to authenticated, service_role;

drop function public.platform_remove_member(uuid,uuid);
CREATE FUNCTION public.plateforme_retirer_membre(p_ws uuid, p_user uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	role_avant text;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_ws);

	delete from public.workspace_members m
	 where m.workspace_id = p_ws and m.user_id = p_user
	returning m.role into role_avant;
	if role_avant is null then
		return;
	end if;

	delete from public.track_members tm
	 using public.tracks t
	 where tm.track_id = t.id and t.workspace_id = p_ws and tm.user_id = p_user;
	delete from public.channel_members cm
	 using public.channels c
	 where cm.channel_id = c.id and c.workspace_id = p_ws and cm.user_id = p_user;

	perform app.journaliser_plateforme('membre_retire', p_ws, pg_catalog.jsonb_build_object(
		'user_id', p_user, 'nom', app.plateforme_nom_profil(p_user), 'espace', app.plateforme_nom_espace(p_ws),
		'role', role_avant));
end;
$function$;
revoke all on function public.plateforme_retirer_membre(uuid,uuid) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_retirer_membre(uuid,uuid) to authenticated, service_role;

drop function public.platform_list_superadmins();
CREATE FUNCTION public.plateforme_superadmins()
 RETURNS TABLE(sub uuid, nom text, accorde_par_nom text, accorde_le timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	return query
	select s.sub, p.full_name, a.full_name, s.accorde_le
	  from public.superadmins s
	  join public.profiles p on p.id = s.sub
	  left join public.profiles a on a.id = s.accorde_par
	 order by p.full_name, s.sub;
end;
$function$;
revoke all on function public.plateforme_superadmins() from public, anon, authenticated, service_role;
grant execute on function public.plateforme_superadmins() to authenticated, service_role;

drop function public.platform_delete_workspace(uuid,text);
CREATE FUNCTION public.plateforme_supprimer_espace(p_id uuid, p_slug_confirme text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	espace  public.workspaces;
	trace   jsonb;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_id);
	select * into espace from public.workspaces w where w.id = p_id for update;
	if coalesce(p_slug_confirme, '') is distinct from espace.slug then
		raise exception 'confirmation_incorrecte' using errcode = '22023';
	end if;

	trace := pg_catalog.jsonb_build_object(
		'nom', espace.name,
		'slug', espace.slug,
		'membres', (select pg_catalog.count(*) from public.workspace_members m where m.workspace_id = p_id),
		'tracks', (select pg_catalog.count(*) from public.tracks t where t.workspace_id = p_id),
		'affaires', (select pg_catalog.count(*) from public.cards c where c.workspace_id = p_id));

	delete from public.workspaces w where w.id = p_id;
	perform app.journaliser_plateforme('espace_supprime', p_id, trace);
end;
$function$;
revoke all on function public.plateforme_supprimer_espace(uuid,text) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_supprimer_espace(uuid,text) to authenticated, service_role;

drop function public.platform_list_tracks(uuid);
CREATE FUNCTION public.plateforme_tracks(p_ws uuid)
 RETURNS TABLE(id uuid, name text, slug text, channels integer, cards integer, trashed boolean)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	return query
	select t.id, t.name, t.slug,
	       (select count(*)::integer from public.channels c where c.track_id = t.id and c.deleted_at is null),
	       (select count(distinct pl.card_id)::integer
	          from public.card_placements pl join public.channels c on c.id = pl.channel_id
	         where c.track_id = t.id),
	       t.deleted_at is not null
	  from public.tracks t
	 where t.workspace_id = p_ws
	 order by t.deleted_at is not null, t.position, t.name, t.id;
end;
$function$;
revoke all on function public.plateforme_tracks(uuid) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_tracks(uuid) to authenticated, service_role;
comment on function public.plateforme_tracks(uuid) is 'CRM-162 §13 — les tracks d''un espace, leurs channels et leurs affaires, pour le bloc « Tracks » de la fiche d''un espace. Super-administrateur seul.';

drop function public.platform_list_users(text,integer);
CREATE FUNCTION public.plateforme_utilisateurs(p_recherche text DEFAULT NULL::text, p_limite integer DEFAULT 200)
 RETURNS TABLE(id uuid, nom text, cree_le timestamp with time zone, superadmin boolean, espaces jsonb, connecteur_derniere_activite timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;
revoke all on function public.plateforme_utilisateurs(text,integer) from public, anon, authenticated, service_role;
grant execute on function public.plateforme_utilisateurs(text,integer) to authenticated, service_role;

-- ---- 6. (inverse) les corps d'avant ----
CREATE OR REPLACE FUNCTION app.purge_audit_logs()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.mcp_account_state(p_sub uuid, p_admin_lelabs boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select pg_catalog.jsonb_build_object(
		'superadmin', app.est_superadmin_pour(p_sub, p_admin_lelabs),
		'grants', coalesce((
			select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('workspace_id', d.workspace_id, 'family', d.family, 'action', d.action)
			                            order by d.workspace_id, d.family, d.action)
			  from public.mcp_grants d where d.sub = p_sub), '[]'::jsonb));
$function$;

CREATE OR REPLACE FUNCTION public.mcp_account(p_sub uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.mcp_is_allowed(p_ws uuid, p_family text, p_action text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.mcp_list_accounts(p_limit integer DEFAULT 200)
 RETURNS TABLE(sub uuid, name text, email text, first_connected_at timestamp with time zone, last_active_at timestamp with time zone, open_workspaces integer, superadmin boolean, has_profile boolean)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.mcp_list_calls(p_sub uuid DEFAULT NULL::uuid, p_outcome text DEFAULT NULL::text, p_before bigint DEFAULT NULL::bigint, p_limit integer DEFAULT 50)
 RETURNS TABLE(id bigint, sub uuid, name text, tool text, workspace_id uuid, workspace_name text, outcome text, duration_ms integer, created_at timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.mcp_register_account(p_sub uuid, p_email text, p_name text, p_initial_superadmins text[] DEFAULT '{}'::text[], p_admin_lelabs boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.mcp_set_grants(p_sub uuid, p_ws uuid, p_grants jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

CREATE OR REPLACE FUNCTION public.move_track(p_track_id uuid, p_target_workspace_id uuid, p_confirm_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track  public.tracks%rowtype;
	v_from   uuid;
	v        record;
	v_refus  jsonb;
	r        record;
	v_new    uuid;
	v_cle    text;
	v_bilan  jsonb;
	v_acteur uuid;
	v_claims text;
	v_noms   jsonb;
begin
	perform app.exiger_superadmin();
	v_acteur := auth.uid();
	select * into v_track from public.tracks t where t.id = p_track_id for update;
	if v_track.id is null then
		perform app.raise_http_error(404, 'track_not_found');
	end if;
	if not exists (select 1 from public.workspaces w where w.id = p_target_workspace_id) then
		perform app.raise_http_error(404, 'workspace_not_found');
	end if;
	if app.btrim_blancs(coalesce(p_confirm_name, '')) is distinct from app.btrim_blancs(v_track.name) then
		raise exception 'confirmation_mismatch' using errcode = '22023';
	end if;
	v_from := v_track.workspace_id;
	select * into v from app.track_move_scope(p_track_id);

	-- Les verrous : rien ne se crée entre l'aperçu et l'écriture que l'aperçu n'a pas vu.
	perform 1 from public.channels c where c.id = any (v.channel_ids) order by c.id for update;
	perform 1 from public.cards c where c.id = any (v.card_ids) order by c.id for update;

	v_refus := app.track_move_refusals(p_track_id, p_target_workspace_id);
	if jsonb_array_length(v_refus) > 0 then
		raise exception 'track_move_refused' using errcode = '22023', detail = v_refus::text;
	end if;

	-- Le drapeau de la transaction (décision 969), et les clés composites différées. LES LIGNES DÉPLACÉES S'ÉCRIVENT SANS
	-- IDENTITÉ DE REQUÊTE : un déclencheur qui pose son auteur (`updated_by := v_acteur`) les attribuerait sinon au
	-- super-administrateur, qui deviendrait une « personne citée » et bloquerait le retour (relevé au premier essai). L'acteur
	-- est gardé, et le journal le nomme.
	v_claims := pg_catalog.current_setting('request.jwt.claims', true);
	perform pg_catalog.set_config('request.jwt.claims', '', true);
	perform pg_catalog.set_config('app.track_move', 'on', true);
	set constraints all deferred;

	-- Les tables de travail de la transaction ; un second déplacement dans la même transaction les recrée.
	drop table if exists pg_temp.tm_map;
	drop table if exists pg_temp.tm_matches;
	create temporary table tm_map (family text, source_id uuid, target_id uuid, primary key (family, source_id)) on commit drop;
	create temporary table tm_matches on commit drop as
	select * from app.track_move_matches(p_track_id, p_target_workspace_id);
	insert into pg_temp.tm_map
	select m.family, m.source_id, m.target_id from pg_temp.tm_matches m where m.action = 'reuse' and m.family <> 'workflow';

	-- Les référentiels créés, dans l'ordre de leurs dépendances (§7).
	for r in select * from pg_temp.tm_matches m where m.family = 'node' and m.action = 'create' loop
		insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability,
		                                           default_stale_after_days, position, description)
		select p_target_workspace_id, n.key, n.label, n.kind, n.color, n.default_probability, n.default_stale_after_days,
		       n.position, n.description
		  from public.workflow_nodes_catalog n where n.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('node', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'common_field' and m.action = 'create' loop
		select f.key into v_cle from public.card_common_fields f where f.id = r.source_id;
		if exists (select 1 from public.card_common_fields t where t.workspace_id = p_target_workspace_id and t.key = v_cle) then
			v_cle := v_cle || '-' || substr(md5(r.source_id::text), 1, 4);
		end if;
		insert into public.card_common_fields (workspace_id, key, label, type, options, help_text, is_listed, position)
		select p_target_workspace_id, v_cle, f.label, f.type, f.options, f.help_text, f.is_listed, f.position
		  from public.card_common_fields f where f.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('common_field', r.source_id, v_new);
	end loop;
	-- Un champ de liste réutilisé reçoit les choix absents (§7.1) : une valeur déplacée y reste valide.
	update public.card_common_fields t
	   set options = jsonb_set(t.options, '{choices}',
	         coalesce(t.options -> 'choices', '[]'::jsonb) || coalesce((
	           select jsonb_agg(c) from jsonb_array_elements(f.options -> 'choices') c
	            where not exists (select 1 from jsonb_array_elements(t.options -> 'choices') d where d ->> 'key' = c ->> 'key')),
	           '[]'::jsonb))
	  from pg_temp.tm_matches m
	  join public.card_common_fields f on f.id = m.source_id
	 where m.family = 'common_field' and m.action = 'reuse' and t.id = m.target_id
	   and jsonb_typeof(f.options -> 'choices') = 'array';

	for r in select * from pg_temp.tm_matches m where m.family = 'label' and m.action = 'create' loop
		insert into public.labels (workspace_id, name, color, created_by)
		select p_target_workspace_id, l.name, l.color, v_acteur from public.labels l where l.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('label', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'organization' and m.action = 'create' loop
		insert into public.organizations (workspace_id, name, domain, website)
		select p_target_workspace_id, o.name, o.domain, o.website from public.organizations o where o.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('organization', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'contact' and m.action = 'create' loop
		insert into public.contacts (workspace_id, organization_id, full_name, email, phone, role_title, source)
		select p_target_workspace_id,
		       (select x.target_id from pg_temp.tm_map x where x.family = 'organization' and x.source_id = c.organization_id),
		       c.full_name, c.email, c.phone, c.role_title, c.source
		  from public.contacts c where c.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('contact', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'mail_label' and m.action = 'create' loop
		insert into public.mail_labels (workspace_id, name, color, description, hidden, archived_at, created_by)
		select p_target_workspace_id, l.name, l.color, l.description, l.hidden, l.archived_at, v_acteur
		  from public.mail_labels l where l.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('mail_label', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'template' and m.action = 'create' loop
		insert into public.mail_templates (workspace_id, name, subject, body_text, created_by)
		select p_target_workspace_id, t.name, t.subject, t.body_text, v_acteur from public.mail_templates t where t.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('template', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'sequence' and m.action = 'create' loop
		insert into public.mail_sequences (workspace_id, name, created_by)
		select p_target_workspace_id, s.name, v_acteur from public.mail_sequences s where s.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('sequence', r.source_id, v_new);
		insert into public.mail_sequence_steps (workspace_id, sequence_id, position, delai_jours, template_id)
		select p_target_workspace_id, v_new, st.position, st.delai_jours,
		       coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'template' and x.source_id = st.template_id),
		                st.template_id)
		  from public.mail_sequence_steps st where st.sequence_id = r.source_id;
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'workflow' loop
		if r.action = 'reuse' then
			perform app.track_move_map_workflow(r.source_id, r.target_id);
		else
			perform app.track_move_copy_workflow(r.source_id, p_target_workspace_id, r.target_name);
		end if;
	end loop;

	-- Les lignes déplacées (§3.1), des parents aux enfants ; les clés composites se contrôlent à la fin.
	update public.tracks set workspace_id = p_target_workspace_id where id = p_track_id;
	update public.channels c
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = c.workflow_id),
	                              c.workflow_id)
	 where c.id = any (v.channel_ids);

	update public.workflows set workspace_id = p_target_workspace_id where id = any (v.workflow_ids);
	update public.workflow_steps s
	   set workspace_id = p_target_workspace_id,
	       node_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'node' and x.source_id = s.node_id), s.node_id)
	 where s.workflow_id = any (v.workflow_ids);
	update public.workflow_transitions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_versions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.form_fields set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.form_field_rules set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_step_checklist_items set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_transition_required_common_fields q
	   set workspace_id = p_target_workspace_id,
	       common_field_id = coalesce((select x.target_id from pg_temp.tm_map x
	                                    where x.family = 'common_field' and x.source_id = q.common_field_id), q.common_field_id)
	 where q.transition_id in (select t.id from public.workflow_transitions t where t.workflow_id = any (v.workflow_ids));
	update public.card_templates set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.suggestions_ia_revisions set workspace_id = p_target_workspace_id
	 where suggestion_id in (select s.id from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids));
	update public.suggestions_ia set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);

	update public.cards set workspace_id = p_target_workspace_id where id = any (v.card_ids);
	update public.card_placements p
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = p.workflow_id),
	                              p.workflow_id),
	       current_step_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'step' and x.source_id = p.current_step_id),
	                                  p.current_step_id)
	 where p.card_id = any (v.card_ids);
	update public.card_field_values f
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = f.workflow_id),
	                              f.workflow_id),
	       field_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'field' and x.source_id = f.field_id),
	                           f.field_id)
	 where f.card_id = any (v.card_ids);
	update public.card_checklist_items i
	   set workspace_id = p_target_workspace_id,
	       step_item_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'step_item' and x.source_id = i.step_item_id),
	                               i.step_item_id)
	 where i.card_id = any (v.card_ids);
	update public.card_common_field_values f
	   set workspace_id = p_target_workspace_id,
	       field_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'common_field' and x.source_id = f.field_id),
	                           f.field_id)
	 where f.card_id = any (v.card_ids);
	update public.card_labels l
	   set workspace_id = p_target_workspace_id,
	       label_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'label' and x.source_id = l.label_id), l.label_id)
	 where l.card_id = any (v.card_ids);
	update public.card_contacts c
	   set workspace_id = p_target_workspace_id,
	       contact_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'contact' and x.source_id = c.contact_id),
	                             c.contact_id)
	 where c.card_id = any (v.card_ids);
	update public.card_comment_mentions m set workspace_id = p_target_workspace_id
	 where m.comment_id in (select c.id from public.card_comments c where c.card_id = any (v.card_ids));
	update public.card_comments set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_activity_participants p
	   set contact_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'contact' and x.source_id = p.contact_id),
	                             p.contact_id)
	 where p.activity_id in (select a.id from public.card_activities a where a.card_id = any (v.card_ids)) and p.contact_id is not null;
	update public.card_activities set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_events set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_sequence_enrollments e
	   set workspace_id = p_target_workspace_id,
	       sequence_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'sequence' and x.source_id = e.sequence_id),
	                              e.sequence_id)
	 where e.card_id = any (v.card_ids);
	update public.saisies_temps set workspace_id = p_target_workspace_id
	 where track_id = p_track_id or channel_id = any (v.channel_ids) or card_id = any (v.card_ids);
	update public.saved_views set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);
	-- `CRM-130` T1 (docs/SPEC-couloirs.md §5.5) : les couloirs de portée `channel` et `track` suivent ; ceux de portée `workspace`
	-- restent dans l'espace de départ, et leurs liens vers les channels déplacés, avec les affectations des rattachements
	-- déplacés, sont retirés — un couloir général ne traverse pas deux espaces.
	delete from public.lane_members m
	 using public.lanes l
	 where l.id = m.lane_id and l.scope = 'workspace'
	   and m.placement_id in (select p.id from public.card_placements p where p.channel_id = any (v.channel_ids));
	delete from public.channel_lanes cl
	 using public.lanes l
	 where l.id = cl.lane_id and l.scope = 'workspace' and cl.channel_id = any (v.channel_ids);
	update public.lanes set workspace_id = p_target_workspace_id
	 where (scope = 'channel' and channel_id = any (v.channel_ids)) or (scope = 'track' and track_id = p_track_id);
	update public.channel_lanes set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);
	update public.lane_members set workspace_id = p_target_workspace_id
	 where placement_id in (select p.id from public.card_placements p where p.channel_id = any (v.channel_ids));
	update public.webhook_deliveries set workspace_id = p_target_workspace_id
	 where endpoint_id in (select w.id from public.webhook_endpoints w where w.channel_id = any (v.channel_ids));
	update public.webhook_endpoints set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);

	-- Les mails déjà présents à l'arrivée (décision 972) : l'exemplaire d'arrivée est gardé, classé dans l'affaire s'il ne
	-- l'est nulle part ; les envois qui citent l'exemplaire de départ le citent désormais, puis il est retiré.
	for r in select m.id as depart, t.id as arrivee, t.card_id as carte_arrivee, m.card_id, m.classification, m.classified_at
	           from public.mail_messages m
	           join public.mail_messages t on t.workspace_id = p_target_workspace_id and t.rfc822_message_id = m.rfc822_message_id
	          where m.id = any (v.message_ids) loop
		if r.carte_arrivee is null then
			update public.mail_messages set card_id = r.card_id, classification = r.classification,
			       classified_at = coalesce(r.classified_at, now())
			 where id = r.arrivee;
		end if;
		update public.mail_outbox set sent_message_id = r.arrivee where sent_message_id = r.depart;
		update public.mail_outbox set in_reply_to_message_id = r.arrivee where in_reply_to_message_id = r.depart;
		update public.mail_drafts set in_reply_to_message_id = r.arrivee where in_reply_to_message_id = r.depart;
		delete from public.mail_messages where id = r.depart;
	end loop;

	update public.mail_thread_snoozes z set workspace_id = p_target_workspace_id
	 where z.workspace_id = v_from
	   and z.thread_key in (select app.cle_fil(m.references_ids, m.rfc822_message_id) from public.mail_messages m
	                         where m.id = any (v.message_ids))
	   and not exists (select 1 from public.mail_thread_snoozes y where y.workspace_id = p_target_workspace_id and y.thread_key = z.thread_key);
	update public.mail_message_labels l
	   set workspace_id = p_target_workspace_id,
	       label_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'mail_label' and x.source_id = l.label_id),
	                           l.label_id)
	 where l.message_id = any (v.message_ids);
	update public.mail_label_evaluations set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_message_transfers set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_trash_moves set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_messages set workspace_id = p_target_workspace_id where id = any (v.message_ids);
	update public.mail_outbox set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.mail_drafts set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.notifications set workspace_id = p_target_workspace_id where subject_card_id = any (v.card_ids);

	-- Les adresses (§8) : l'ancienne aboutit par l'alias de l'espace quitté ; revenir dans un espace retire son alias.
	delete from public.card_address_aliases a where a.workspace_id = p_target_workspace_id and a.card_id = any (v.card_ids);
	insert into public.card_address_aliases (workspace_id, email_local_part, card_id)
	select v_from, c.email_local_part, c.id from public.cards c where c.id = any (v.card_ids) and c.email_local_part is not null
	on conflict (workspace_id, email_local_part) do update set card_id = excluded.card_id;

	-- Les clés différées se contrôlent ici, pour un refus lisible plutôt qu'un échec au commit.
	set constraints all immediate;
	perform pg_catalog.set_config('app.track_move', 'off', true);
	perform pg_catalog.set_config('request.jwt.claims', coalesce(v_claims, ''), true);

	-- Le journal (§10). `CRM-162` T2 (migration 0198) : les NOMS des deux espaces y sont écrits, pour que le journal de la
	-- plateforme et l'historique d'une affaire les disent sans relire un espace qui a pu changer de nom depuis.
	select jsonb_build_object('from_name', (select w.name from public.workspaces w where w.id = v_from),
	                          'to_name', (select w.name from public.workspaces w where w.id = p_target_workspace_id))
	  into v_noms;
	v_bilan := jsonb_build_object(
		'channels', pg_catalog.cardinality(v.channel_ids),
		'cards', pg_catalog.cardinality(v.card_ids),
		'messages', pg_catalog.cardinality(v.message_ids),
		'reused', (select count(*) from pg_temp.tm_matches m where m.action = 'reuse'),
		'created', (select count(*) from pg_temp.tm_matches m where m.action = 'create'));
	insert into public.track_moves (track_id, track_slug, from_workspace_id, to_workspace_id, moved_by)
	values (p_track_id, v_track.slug, v_from, p_target_workspace_id, v_acteur);
	insert into public.plateforme_journal (acteur, geste, workspace_id, cible)
	values (v_acteur, 'track_moved', p_target_workspace_id,
	        jsonb_build_object('track_id', p_track_id, 'track_name', v_track.name, 'from', v_from, 'to', p_target_workspace_id)
	        || v_noms || v_bilan);
	insert into public.card_events (card_id, workspace_id, type, actor_id, payload)
	select c.id, p_target_workspace_id, 'track_moved', v_acteur,
	       jsonb_build_object('track', v_track.name, 'from', v_from, 'to', p_target_workspace_id) || v_noms
	  from public.cards c where c.id = any (v.card_ids);

	return v_bilan || jsonb_build_object('track_id', p_track_id, 'from', v_from, 'to', p_target_workspace_id);
end;
$function$;

CREATE OR REPLACE FUNCTION public.ouvrir_session_serveur(p_sub uuid, p_email text, p_nom text, p_empreinte bytea, p_rafraichissement text, p_expire_le timestamp with time zone, p_admin_lelabs boolean DEFAULT false, p_superadmins_initiaux text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	admission jsonb;
begin
	perform app.amorcer_superadmin(p_sub, p_email, p_nom, p_superadmins_initiaux);
	admission := public.ouvrir_session_sso(p_sub, p_email, p_nom, p_admin_lelabs);
	if (admission ->> 'admis')::boolean then
		insert into public.sessions_sso (sub, poignee_empreinte, rafraichissement, expire_le)
		values (p_sub, p_empreinte, p_rafraichissement, p_expire_le);
		-- `CRM-069`, décision 773 : l'adresse vérifiée du SSO, retenue pour le digest.
		update public.profiles p set email = pg_catalog.lower(pg_catalog.btrim(p_email))
		 where p.id = p_sub and p_email is not null and p.email is distinct from pg_catalog.lower(pg_catalog.btrim(p_email));
	end if;
	return admission;
end;
$function$;

CREATE OR REPLACE FUNCTION public.platform_connector_instructions()
 RETURNS TABLE(body text, updated_at timestamp with time zone, updated_by_name text, base text, base_published_at timestamp with time zone)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.exiger_superadmin();
	return query
	select c.body, c.updated_at, p.full_name, c.base, c.base_published_at
	  from public.connector_instructions c
	  left join public.profiles p on p.id = c.updated_by
	 where c.id;
end;
$function$;

CREATE OR REPLACE FUNCTION public.platform_regenerate_card_addresses(p_workspace_id uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	prefixe text;
	affaire uuid;
	nombre  integer := 0;
begin
	perform app.exiger_superadmin();
	perform app.plateforme_espace_existe(p_workspace_id);

	-- Le verrou de l'espace sérialise la régénération avec un changement de préfixe concurrent.
	select w.card_address_prefix into prefixe from public.workspaces w where w.id = p_workspace_id for update;

	for affaire in
		select c.id from public.cards c
		 where c.workspace_id = p_workspace_id
		   and not app.card_address_has_prefix(c.email_local_part, prefixe)
		 order by c.created_at, c.id
		   for update
	loop
		update public.cards c set email_local_part = app.card_address_draw(prefixe) where c.id = affaire;
		nombre := nombre + 1;
	end loop;

	if nombre > 0 then
		perform app.journaliser_plateforme('card_addresses_regenerated', p_workspace_id,
			pg_catalog.jsonb_build_object('card_address_prefix', prefixe, 'count', nombre));
	end if;
	return nombre;
end;
$function$;

CREATE OR REPLACE FUNCTION public.platform_set_connector_instructions(p_body text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_texte  text;
	v_avant  text;
begin
	perform app.exiger_superadmin();
	if p_body is null then
		raise exception 'connector_instructions_invalid' using errcode = '22023';
	end if;
	-- Les fins de ligne `CRLF` deviennent `LF` ; les blancs et fins de ligne des bords sont retirés.
	v_texte := pg_catalog.regexp_replace(pg_catalog.replace(p_body, E'\r\n', E'\n'), E'^\\s+|\\s+$', '', 'g');
	if pg_catalog.char_length(v_texte) > 4000 then
		raise exception 'connector_instructions_too_long' using errcode = '22023';
	end if;
	select c.body into v_avant from public.connector_instructions c where c.id for update;
	if v_avant = v_texte then
		return;
	end if;
	update public.connector_instructions c
	   set body = v_texte, updated_at = now(), updated_by = auth.uid()
	 where c.id;
	-- Le journal dit le geste et les longueurs, jamais le texte.
	insert into public.plateforme_journal (acteur, geste, workspace_id, cible)
	values (auth.uid(), 'connector_instructions_set', null,
	        pg_catalog.jsonb_build_object('length_before', pg_catalog.char_length(v_avant), 'length_after',
	                                      pg_catalog.char_length(v_texte)));
end;
$function$;

CREATE OR REPLACE FUNCTION public.renouveler_session_serveur(p_empreinte bytea, p_sub uuid, p_email text, p_nom text, p_rafraichissement text, p_expire_le timestamp with time zone, p_admin_lelabs boolean DEFAULT false, p_superadmins_initiaux text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	admission jsonb;
begin
	if not exists (
		select 1 from public.sessions_sso s
		 where s.poignee_empreinte = p_empreinte and s.sub = p_sub
	) then
		return pg_catalog.jsonb_build_object('admis', false, 'session', false);
	end if;

	perform app.amorcer_superadmin(p_sub, p_email, p_nom, p_superadmins_initiaux);
	admission := public.ouvrir_session_sso(p_sub, p_email, p_nom, p_admin_lelabs);
	if (admission ->> 'admis')::boolean then
		update public.sessions_sso s
		   set rafraichissement = p_rafraichissement,
		       expire_le = p_expire_le,
		       renouvele_le = pg_catalog.now()
		 where s.poignee_empreinte = p_empreinte;
		-- `CRM-069`, décision 773 : l'adresse vérifiée du SSO, retenue pour le digest.
		update public.profiles p set email = pg_catalog.lower(pg_catalog.btrim(p_email))
		 where p.id = p_sub and p_email is not null and p.email is distinct from pg_catalog.lower(pg_catalog.btrim(p_email));
	else
		delete from public.sessions_sso s where s.poignee_empreinte = p_empreinte;
	end if;
	return admission || pg_catalog.jsonb_build_object('session', true);
end;
$function$;

CREATE OR REPLACE FUNCTION public.track_move_preview(p_track_id uuid, p_target_workspace_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track public.tracks%rowtype;
	v_from  public.workspaces%rowtype;
	v_to    public.workspaces%rowtype;
	v       record;
	v_refs  jsonb;
	v_costs jsonb;
	v_sans  jsonb;
	v_dups  jsonb;
begin
	perform app.exiger_superadmin();
	select * into v_track from public.tracks t where t.id = p_track_id;
	if v_track.id is null then
		perform app.raise_http_error(404, 'track_not_found');
	end if;
	select * into v_to from public.workspaces w where w.id = p_target_workspace_id;
	if v_to.id is null then
		perform app.raise_http_error(404, 'workspace_not_found');
	end if;
	select * into v_from from public.workspaces w where w.id = v_track.workspace_id;
	select * into v from app.track_move_scope(p_track_id);

	select coalesce(jsonb_object_agg(f.family, f.listes), '{}'::jsonb) into v_refs
	  from (
		select m.family, jsonb_build_object(
			'reused', coalesce(jsonb_agg(jsonb_build_object('source', m.source_name, 'target', m.target_name)
			                               order by m.source_name) filter (where m.action = 'reuse'), '[]'::jsonb),
			'created', coalesce(jsonb_agg(jsonb_build_object('source', m.source_name, 'target', coalesce(m.target_name, m.source_name))
			                               order by m.source_name) filter (where m.action = 'create'), '[]'::jsonb)) as listes
		  from app.track_move_matches(p_track_id, p_target_workspace_id) m
		 group by m.family) f;

	-- La valeur des temps déplacés, au coût du départ puis de l'arrivée, par devise (décision 966) : la règle de
	-- `temps_valorise`, le coût en vigueur le jour de la saisie, pour la personne, dans l'espace dit.
	with deplaces as (
		select s.* from public.saisies_temps s
		 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)),
	valeurs as (
		select e.espace, c.devise, sum(round(d.minutes * c.cout_quart / 105, 2)) as montant
		  from deplaces d
		 cross join (values ('from', v_from.id), ('to', p_target_workspace_id)) e(espace, ws)
		  join lateral (select cp.cout_quart, cp.devise from public.couts_personnel cp
		                 where cp.workspace_id = e.ws and cp.profile_id = d.profile_id and cp.date_effet <= d.jour
		                 order by cp.date_effet desc limit 1) c on true
		 group by e.espace, c.devise)
	select jsonb_build_object(
		'minutes', (select coalesce(sum(d.minutes), 0) from deplaces d),
		'from', coalesce((select jsonb_agg(jsonb_build_object('currency', x.devise, 'amount', x.montant) order by x.devise)
		                    from valeurs x where x.espace = 'from'), '[]'::jsonb),
		'to', coalesce((select jsonb_agg(jsonb_build_object('currency', x.devise, 'amount', x.montant) order by x.devise)
		                  from valeurs x where x.espace = 'to'), '[]'::jsonb))
	  into v_costs;

	select jsonb_agg(jsonb_build_object('profile_id', p.id, 'name', p.full_name) order by p.full_name, p.id) into v_sans
	  from public.profiles p
	 where p.id in (select s.profile_id from public.saisies_temps s
	                 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids))
	   and not exists (select 1 from public.couts_personnel cp where cp.workspace_id = p_target_workspace_id and cp.profile_id = p.id);

	-- Les mails déjà présents à l'arrivée (décision 972).
	select jsonb_agg(jsonb_build_object('subject', m.subject, 'received_at', m.received_at,
	                                    'target_card', tc.title, 'kept_in_card', t.card_id is null) order by m.received_at)
	  into v_dups
	  from public.mail_messages m
	  join public.mail_messages t on t.workspace_id = p_target_workspace_id and t.rfc822_message_id = m.rfc822_message_id
	  left join public.cards tc on tc.id = t.card_id
	 where m.id = any (v.message_ids);

	return jsonb_build_object(
		'track', jsonb_build_object('id', v_track.id, 'name', v_track.name, 'slug', v_track.slug),
		'from', jsonb_build_object('id', v_from.id, 'name', v_from.name, 'slug', v_from.slug),
		'to', jsonb_build_object('id', v_to.id, 'name', v_to.name, 'slug', v_to.slug, 'inbound_domain', v_to.inbound_domain),
		'counts', jsonb_build_object(
			'channels', pg_catalog.cardinality(v.channel_ids),
			'cards', pg_catalog.cardinality(v.card_ids),
			'messages', pg_catalog.cardinality(v.message_ids),
			'attachments', (select count(*) from public.mail_attachments a where a.message_id = any (v.message_ids)),
			'comments', (select count(*) from public.card_comments c where c.card_id = any (v.card_ids) and c.deleted_at is null),
			'time_entries', (select count(*) from public.saisies_temps s
			                  where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)),
			'budgets', (select count(*) from public.budgets b where b.track_id = p_track_id),
			'costs', (select count(*) from public.card_costs c where c.card_id = any (v.card_ids)),
			'revenues', (select count(*) from public.card_revenues r where r.card_id = any (v.card_ids)),
			'webhooks', (select count(*) from public.webhook_endpoints w where w.channel_id = any (v.channel_ids)),
			'views', (select count(*) from public.saved_views s where s.channel_id = any (v.channel_ids))),
		'referentials', v_refs,
		'costs', v_costs || jsonb_build_object('without_cost', coalesce(v_sans, '[]'::jsonb)),
		'duplicates', coalesce(v_dups, '[]'::jsonb),
		'addresses', jsonb_build_object('inbound_domain', v_to.inbound_domain, 'cards', pg_catalog.cardinality(v.card_ids)),
		'refusals', app.track_move_refusals(p_track_id, p_target_workspace_id));
end;
$function$;

CREATE OR REPLACE FUNCTION public.workspace_set_timezone(p_workspace_id uuid, p_timezone text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	-- La règle est appliquée ICI, jamais dans l'écran (`CLAUDE.md` §10). Un espace inexistant et un espace étranger rendent LE MÊME refus :
	-- l'existence d'un espace ne se devine pas par la différence de deux erreurs.
	if p_workspace_id is null
	   or not (app.is_workspace_admin(p_workspace_id) or app.est_superadmin())
	   or not exists (select 1 from public.workspaces w where w.id = p_workspace_id) then
		raise exception 'forbidden' using errcode = '42501';
	end if;
	if not app.is_valid_timezone(p_timezone) then
		raise exception 'invalid_timezone' using errcode = '22023';
	end if;
	update public.workspaces w set timezone = p_timezone where w.id = p_workspace_id;
end;
$function$;


commit;
