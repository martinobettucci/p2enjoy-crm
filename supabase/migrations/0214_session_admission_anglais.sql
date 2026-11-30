-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot K » du backlog, décisions 658, 1004, 1050, 1056 et 1057) : la session et l'admission en anglais — les deux tables
--       (`sessions_sso` -> `sso_sessions`, `admission_refus` -> `admission_refusals`), leurs colonnes, index, contraintes, déclencheur et politique, les sept fonctions publiques,
--       les deux fonctions d'appui `app.*`, la commande de la tâche `pg_cron` de purge, les trois motifs stockés (CONVERTIS), les cinq clés de la réponse d'admission
--       et le registre du runner (`app.migrations_appliquees` -> `app.applied_migrations`)
-- @spec docs/SPEC-session-sso.md §17 ; docs/SCHEMA.md, « Migration `0214` » ; docs/DAT.md §12 bis (règles 1 à 4, 6 et 7) ; docs/PROD_MIGRATIONS.md ;
--       docs/JOURNAL.md décision 1086 ; CLAUDE.md §10 (les fonctions gardent leurs droits, une politique garde son expression)
--
-- CE QUE CETTE MIGRATION FAIT, DANS UNE SEULE TRANSACTION (le runner la rejoue en bloc ; REJOUABLE : une garde d'ensemble, voir §1) :
--   1. relève les deux tables (comptes, EMPREINTE des colonnes qui ne changent pas de valeur, comptes par motif) et refuse une base à demi migrée ou un motif hors des trois valeurs ;
--   2. retire la contrainte de motif, renomme les tables, les colonnes, les index, les contraintes, le déclencheur et la politique ;
--   3. convertit les trois motifs (une BIJECTION) puis repose la contrainte avec les valeurs nouvelles ;
--   4. remplace les sept fonctions publiques et les deux fonctions d'appui (un nom de paramètre ou de colonne de retour ne se renomme pas par `create or replace` : `drop` puis `create`),
--      mêmes propriétaire, `security definer`, `search_path` vide et PRIVILÈGES ; les clés de la réponse d'admission deviennent anglaises ;
--   5. reprend, par `create or replace`, les deux fonctions dont le corps cite un ancien nom (la référence seule change) ;
--   6. réécrit la COMMANDE de la tâche `pg_cron` de purge (son nom et son horaire ne changent pas) ;
--   7. renomme le registre du runner et ses colonnes, contraintes et commentaire (docs/SPEC-session-sso.md §17.4) ;
--   8. VÉRIFIE : mêmes comptes, MÊME empreinte, motifs convertis un à un, aucun ancien nom dans le catalogue ni dans un corps de fonction ; sinon la migration échoue et rien n'est appliqué.
--
-- UNE SESSION OUVERTE SURVIT : `sso_sessions` n'est que renommée (aucune ligne touchée : même empreinte de poignée, même jeton de rafraîchissement chiffré, mêmes échéances).
-- Les codes d'erreur (`motif_invalide`, `sub_requis`…) et le dictionnaire de refus de l'échangeur restent : lot 7.
--
-- RETOUR ARRIÈRE : `supabase/rollback/0214_session_admission_anglais.inverse.sql` (hors du runner), avec la fonction edge, la webapp, le service `mcp` et le seed précédents ;
-- une bijection, rien n'est perdu.

-- =============================================================================================
-- 1. Le relevé, et le refus d'une base à demi migrée ou d'un motif inconnu
-- =============================================================================================

-- INC-374 (docs/SPEC-test-harness.md §3.24, R3 ; décisions 1056 et 1066) — GARDE D'ENSEMBLE : le corps de ce fichier ne se joue que si son effet n'est pas encore acquis (`public.sessions_sso` existe encore).
select pg_catalog.to_regclass('public.sessions_sso') is not null as a_appliquer \gset
\if :a_appliquer
do $$
declare
	n_sessions integer;
	n_refus    integer;
	f_sessions text;
	f_refus    text;
	hors       integer;
begin
	if pg_catalog.to_regclass('public.sso_sessions') is not null or pg_catalog.to_regclass('public.admission_refusals') is not null
	   or pg_catalog.to_regclass('public.admission_refus') is null then
		raise exception 'inc286_etat_inattendu' using errcode = '22023',
			detail = 'une table nouvelle existe déjà, ou une table ancienne manque : base à demi migrée';
	end if;
	select pg_catalog.count(*) into hors from public.admission_refus
	 where motif not in ('adresse_non_verifiee', 'attente_verification', 'attente_administrateur');
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s motif(s) hors des trois valeurs de la liste fermée', hors);
	end if;
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg(s::text, '|' order by s.id)), '') into n_sessions, f_sessions from public.sessions_sso s;
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg((r.workspace_id, r.email, r.premier_refus, r.dernier_refus, r.refus)::text, '|' order by r.workspace_id, r.email)), '')
	  into n_refus, f_refus from public.admission_refus r;
	perform pg_catalog.set_config('inc286.l5_n_sessions', n_sessions::text, true);
	perform pg_catalog.set_config('inc286.l5_n_refus', n_refus::text, true);
	perform pg_catalog.set_config('inc286.l5_f_sessions', f_sessions, true);
	perform pg_catalog.set_config('inc286.l5_f_refus', f_refus, true);
	perform pg_catalog.set_config('inc286.l5_motif_a', (select pg_catalog.count(*) from public.admission_refus where motif = 'adresse_non_verifiee')::text, true);
	perform pg_catalog.set_config('inc286.l5_motif_b', (select pg_catalog.count(*) from public.admission_refus where motif = 'attente_verification')::text, true);
	perform pg_catalog.set_config('inc286.l5_motif_c', (select pg_catalog.count(*) from public.admission_refus where motif = 'attente_administrateur')::text, true);
end;
$$;

-- =============================================================================================
-- 2. Les tables, les colonnes, les index, les contraintes, le déclencheur, la politique
-- =============================================================================================

alter table public.admission_refus drop constraint admission_refus_motif_check;

alter table public.sessions_sso rename to sso_sessions;
alter table public.admission_refus rename to admission_refusals;

alter table public.sso_sessions rename column poignee_empreinte to handle_fingerprint;
alter table public.sso_sessions rename column rafraichissement to refresh_token;
alter table public.sso_sessions rename column expire_le to expires_at;
alter table public.sso_sessions rename column cree_le to created_at;
alter table public.sso_sessions rename column renouvele_le to renewed_at;
alter table public.admission_refusals rename column motif to refusal_reason;
alter table public.admission_refusals rename column premier_refus to first_refused_at;
alter table public.admission_refusals rename column dernier_refus to last_refused_at;
alter table public.admission_refusals rename column refus to refusal_count;

alter table public.sso_sessions rename constraint sessions_sso_pkey to sso_sessions_pkey;
alter table public.sso_sessions rename constraint sessions_sso_poignee_empreinte_key to sso_sessions_handle_fingerprint_key;
alter table public.sso_sessions rename constraint sessions_sso_empreinte_check to sso_sessions_fingerprint_check;
alter table public.sso_sessions rename constraint sessions_sso_rafraichissement_check to sso_sessions_refresh_token_check;
alter table public.sso_sessions rename constraint sessions_sso_sub_fkey to sso_sessions_sub_fkey;
alter table public.admission_refusals rename constraint admission_refus_pkey to admission_refusals_pkey;
alter table public.admission_refusals rename constraint admission_refus_attente_fkey to admission_refusals_invitation_fkey;
alter table public.admission_refusals rename constraint admission_refus_dates_check to admission_refusals_dates_check;
alter table public.admission_refusals rename constraint admission_refus_refus_check to admission_refusals_refusal_count_check;
alter index public.sessions_sso_expire_le_idx rename to sso_sessions_expires_at_idx;
alter index public.sessions_sso_sub_idx rename to sso_sessions_sub_idx;
alter trigger sessions_sso_audit on public.sso_sessions rename to sso_sessions_audit;
alter policy admission_refus_lecture_admin on public.admission_refusals rename to admission_refusals_select_admin;

-- =============================================================================================
-- 3. Les trois motifs : une bijection, puis la contrainte avec les valeurs nouvelles
-- =============================================================================================

update public.admission_refusals set refusal_reason = 'address_unverified' where refusal_reason = 'adresse_non_verifiee';
update public.admission_refusals set refusal_reason = 'awaiting_verification' where refusal_reason = 'attente_verification';
update public.admission_refusals set refusal_reason = 'awaiting_administrator' where refusal_reason = 'attente_administrateur';
alter table public.admission_refusals add constraint admission_refusals_reason_check
	check (refusal_reason = any (array['address_unverified', 'awaiting_verification', 'awaiting_administrator']));

-- =============================================================================================
-- 4. Les fonctions : sept publiques, deux d'appui (`drop` puis `create`), mêmes droits
-- =============================================================================================

-- Le déclencheur d'audit appelle la fonction d'appui par identifiant : il est recréé avec elle.
drop trigger sso_sessions_audit on public.sso_sessions;

drop function public.ouvrir_session_sso(uuid, text, text, boolean);
drop function public.ouvrir_session_serveur(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]);
drop function public.lire_session_serveur(bytea);
drop function public.renouveler_session_serveur(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]);
drop function public.fermer_session_serveur(bytea);
drop function public.journaliser_refus_admission(text, text);
drop function public.inscrire_attente(uuid, text, text);
drop function app.purger_refus_admission();
drop function app.audit_sessions_sso();

CREATE OR REPLACE FUNCTION public.open_sso_session(p_sub uuid, p_email text, p_name text, p_admin_lelabs boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse         text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	porteur_admin   boolean := coalesce(p_admin_lelabs, false);
	superadmin_base boolean;
	nom             text;
	espaces_lies    uuid[];
	roles_lies      text[];
	rattachees      integer;
	espaces         integer;
	suspendues      integer;
	nom_profil      text;
begin
	if p_sub is null then
		raise exception 'sub_requis' using errcode = '22023';
	end if;
	if adresse !~ '^[^@[:space:]]+@[^@[:space:]]+$' then
		raise exception 'adresse_invalide' using errcode = '22023';
	end if;

	-- 1. Consommer les attentes, sauf celles en suspens faute d'administrateur (décision 593).
	with consommees as (
		delete from public.workspace_invitations i
		 where i.email = adresse
		   and (
		        i.role = 'admin'
		     or exists (select 1 from public.workspace_members m
		                 where m.workspace_id = i.workspace_id and m.role = 'admin')
		     or exists (select 1 from public.workspace_members m
		                 where m.workspace_id = i.workspace_id and m.user_id = p_sub)
		   )
		returning i.workspace_id, i.role
	)
	select coalesce(pg_catalog.array_agg(c.workspace_id order by c.workspace_id), '{}'),
	       coalesce(pg_catalog.array_agg(c.role order by c.workspace_id), '{}')
	  into espaces_lies, roles_lies
	  from consommees c;
	rattachees := pg_catalog.cardinality(espaces_lies);

	select pg_catalog.count(*)::integer
	  into suspendues
	  from public.workspace_invitations i
	 where i.email = adresse;

	-- 2. Le profil : pour une personne rattachée, ET pour le porteur d'`admin` (§6.1 bis, point 3).
	if rattachees > 0 or porteur_admin then
		nom := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_name, ''), '[[:space:]]+', ' ', 'g'));
		if nom = '' then
			nom := pg_catalog.split_part(adresse, '@', 1);
		end if;
		nom := pg_catalog.btrim(pg_catalog.left(nom, 120));
		if nom = '' then
			nom := 'Utilisateur ' || pg_catalog.left(p_sub::text, 8);
		end if;

		insert into public.profiles (id, full_name)
		values (p_sub, nom)
		on conflict (id) do nothing;
	end if;

	-- 3. Une appartenance par attente consommée ; une appartenance existante garde son rôle.
	if rattachees > 0 then
		insert into public.workspace_members (workspace_id, user_id, role)
		select lie.workspace_id, p_sub, lie.role
		  from rows from (pg_catalog.unnest(espaces_lies), pg_catalog.unnest(roles_lies))
		       as lie (workspace_id, role)
		on conflict (workspace_id, user_id) do nothing;
	end if;

	-- 4. Le superadministrateur en base (docs/SPEC-plateforme.md §4) : lu APRÈS l'éventuel amorçage, que l'appelant a
	--    fait dans la même transaction.
	superadmin_base := exists (select 1 from public.superadmins s where s.sub = p_sub);

	if porteur_admin then
		select pg_catalog.count(*)::integer into espaces from public.workspaces w;
	else
		select pg_catalog.count(*)::integer
		  into espaces
		  from public.workspace_members m
		 where m.user_id = p_sub;
	end if;

	select p.full_name into nom_profil from public.profiles p where p.id = p_sub;

	return pg_catalog.jsonb_build_object(
		'admitted', porteur_admin or superadmin_base or espaces > 0,
		'workspaces', espaces,
		'joined', rattachees,
		'pending', suspendues,
		'name', nom_profil
	);
end;
$function$;

alter function public.open_sso_session(uuid, text, text, boolean) owner to postgres;
revoke all on function public.open_sso_session(uuid, text, text, boolean) from public, anon, authenticated;
grant execute on function public.open_sso_session(uuid, text, text, boolean) to service_role;

CREATE OR REPLACE FUNCTION public.open_server_session(p_sub uuid, p_email text, p_name text, p_fingerprint bytea, p_refresh_token text, p_expires_at timestamp with time zone, p_admin_lelabs boolean DEFAULT false, p_initial_superadmins text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	admission jsonb;
begin
	perform app.bootstrap_superadmin(p_sub, p_email, p_name, p_initial_superadmins);
	admission := public.open_sso_session(p_sub, p_email, p_name, p_admin_lelabs);
	if (admission ->> 'admitted')::boolean then
		insert into public.sso_sessions (sub, handle_fingerprint, refresh_token, expires_at)
		values (p_sub, p_fingerprint, p_refresh_token, p_expires_at);
		-- `CRM-069`, décision 773 : l'adresse vérifiée du SSO, retenue pour le digest.
		update public.profiles p set email = pg_catalog.lower(pg_catalog.btrim(p_email))
		 where p.id = p_sub and p_email is not null and p.email is distinct from pg_catalog.lower(pg_catalog.btrim(p_email));
	end if;
	return admission;
end;
$function$;

alter function public.open_server_session(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) owner to postgres;
revoke all on function public.open_server_session(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) from public, anon, authenticated;
grant execute on function public.open_server_session(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) to service_role;

CREATE OR REPLACE FUNCTION public.read_server_session(p_fingerprint bytea)
 RETURNS TABLE(sub uuid, refresh_token text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	delete from public.sso_sessions s where s.expires_at < pg_catalog.now() - interval '1 day';
	return query
		select s.sub, s.refresh_token
		  from public.sso_sessions s
		 where s.handle_fingerprint = p_fingerprint
		   and s.expires_at > pg_catalog.now();
end;
$function$;

alter function public.read_server_session(bytea) owner to postgres;
revoke all on function public.read_server_session(bytea) from public, anon, authenticated;
grant execute on function public.read_server_session(bytea) to service_role;

CREATE OR REPLACE FUNCTION public.renew_server_session(p_fingerprint bytea, p_sub uuid, p_email text, p_name text, p_refresh_token text, p_expires_at timestamp with time zone, p_admin_lelabs boolean DEFAULT false, p_initial_superadmins text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	admission jsonb;
begin
	if not exists (
		select 1 from public.sso_sessions s
		 where s.handle_fingerprint = p_fingerprint and s.sub = p_sub
	) then
		return pg_catalog.jsonb_build_object('admitted', false, 'session', false);
	end if;

	perform app.bootstrap_superadmin(p_sub, p_email, p_name, p_initial_superadmins);
	admission := public.open_sso_session(p_sub, p_email, p_name, p_admin_lelabs);
	if (admission ->> 'admitted')::boolean then
		update public.sso_sessions s
		   set refresh_token = p_refresh_token,
		       expires_at = p_expires_at,
		       renewed_at = pg_catalog.now()
		 where s.handle_fingerprint = p_fingerprint;
		-- `CRM-069`, décision 773 : l'adresse vérifiée du SSO, retenue pour le digest.
		update public.profiles p set email = pg_catalog.lower(pg_catalog.btrim(p_email))
		 where p.id = p_sub and p_email is not null and p.email is distinct from pg_catalog.lower(pg_catalog.btrim(p_email));
	else
		delete from public.sso_sessions s where s.handle_fingerprint = p_fingerprint;
	end if;
	return admission || pg_catalog.jsonb_build_object('session', true);
end;
$function$;

alter function public.renew_server_session(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) owner to postgres;
revoke all on function public.renew_server_session(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) from public, anon, authenticated;
grant execute on function public.renew_server_session(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) to service_role;

CREATE OR REPLACE FUNCTION public.close_server_session(p_fingerprint bytea)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
	delete from public.sso_sessions s where s.handle_fingerprint = p_fingerprint;
$function$;

alter function public.close_server_session(bytea) owner to postgres;
revoke all on function public.close_server_session(bytea) from public, anon, authenticated;
grant execute on function public.close_server_session(bytea) to service_role;

CREATE OR REPLACE FUNCTION public.log_admission_refusal(p_email text, p_reason text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
begin
	if p_reason is null or p_reason not in ('address_unverified', 'awaiting_verification', 'awaiting_administrator') then
		raise exception 'motif_invalide' using errcode = '22023';
	end if;

	-- Sans attente, aucune ligne n'est sélectionnée, rien n'est écrit, et l'appelant n'en apprend rien.
	insert into public.admission_refusals as r (workspace_id, email, refusal_reason, first_refused_at, last_refused_at, refusal_count)
	select i.workspace_id, i.email, p_reason, now(), now(), 1
	  from public.workspace_invitations i
	 where i.email = adresse
	on conflict (workspace_id, email) do update
	   set refusal_reason  = excluded.refusal_reason,
	       last_refused_at  = excluded.last_refused_at,
	       refusal_count    = r.refusal_count + 1;
end;
$function$;

alter function public.log_admission_refusal(text, text) owner to postgres;
revoke all on function public.log_admission_refusal(text, text) from public, anon, authenticated;
grant execute on function public.log_admission_refusal(text, text) to service_role;

CREATE OR REPLACE FUNCTION public.create_invitation(p_ws uuid, p_email text, p_role text)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	adresse    text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	role_avant text;
begin
	if not app.is_workspace_admin(p_ws) then
		raise exception 'reserve_aux_administrateurs' using errcode = '42501';
	end if;
	if p_role is null or p_role not in ('admin', 'business_developer', 'viewer') then
		raise exception 'role_invalide' using errcode = '22023';
	end if;

	delete from public.workspace_invitations i
	 where i.workspace_id = p_ws and i.email = adresse
	returning i.role into role_avant;

	begin
		insert into public.workspace_invitations (workspace_id, email, role)
		values (p_ws, adresse, p_role);
	exception when check_violation or not_null_violation then
		raise exception 'adresse_invalide' using errcode = '22023';
	end;

	return role_avant;
end;
$function$;

alter function public.create_invitation(uuid, text, text) owner to postgres;
revoke all on function public.create_invitation(uuid, text, text) from public, anon;
grant execute on function public.create_invitation(uuid, text, text) to authenticated, service_role;

CREATE OR REPLACE FUNCTION app.purge_admission_refusals()
 RETURNS integer
 LANGUAGE sql
 SET search_path TO ''
AS $function$
	with purgees as (
		delete from public.admission_refusals where last_refused_at <= now() - interval '90 days' returning 1
	)
	select pg_catalog.count(*)::integer from purgees
$function$;

alter function app.purge_admission_refusals() owner to postgres;
revoke all on function app.purge_admission_refusals() from public, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION app.sso_sessions_audit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	espace uuid;
	nom    text := app.audit_profile_name(new.sub);
begin
	for espace in select m.workspace_id from public.workspace_members m where m.user_id = new.sub loop
		perform app.audit_record(espace, 'signed_in', 'session', new.id, nom, '{}'::jsonb, new.sub);
	end loop;
	return null;
end;
$function$;

alter function app.sso_sessions_audit() owner to postgres;
revoke all on function app.sso_sessions_audit() from public, anon, authenticated, service_role;

create trigger sso_sessions_audit after insert on public.sso_sessions
	for each row execute function app.sso_sessions_audit();

-- =============================================================================================
-- 5. Les deux fonctions reprises (nom inchangé, la référence seule change)
-- =============================================================================================

CREATE OR REPLACE FUNCTION public.platform_list_invitations(p_ws uuid)
 RETURNS TABLE(email text, role text, invited_by_name text, created_at timestamp with time zone, refusal_reason text, first_refused_at timestamp with time zone, last_refused_at timestamp with time zone, refusal_count integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	perform app.require_superadmin();
	perform app.platform_workspace_exists(p_ws);
	return query
	select i.email, i.role, p.full_name, i.created_at, r.refusal_reason, r.first_refused_at, r.last_refused_at, r.refusal_count
	  from public.workspace_invitations i
	  left join public.profiles p on p.id = i.invited_by
	  left join public.admission_refusals r
	    on r.workspace_id = i.workspace_id
	   and r.email = i.email
	   and r.last_refused_at > now() - interval '90 days'
	 where i.workspace_id = p_ws
	 order by i.email;
end;
$function$;

CREATE OR REPLACE FUNCTION app.bootstrap_superadmin(p_sub uuid, p_email text, p_name text, p_list text[])
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
	nom     text;
begin
	if p_sub is null or adresse = '' or p_list is null or pg_catalog.cardinality(p_list) = 0 then
		return false;
	end if;

	perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('p2enjoy-crm/superadmins'));

	if exists (select 1 from public.superadmins) then
		return false;
	end if;
	if not exists (
		select 1 from pg_catalog.unnest(p_list) as l (entree)
		 where pg_catalog.lower(pg_catalog.btrim(l.entree)) = adresse
	) then
		return false;
	end if;

	-- Le profil, s'il manque : même chaîne de repli que `open_sso_session` (docs/SPEC-session-sso.md §6.2, point 3).
	nom := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_name, ''), '[[:space:]]+', ' ', 'g'));
	if nom = '' then
		nom := pg_catalog.split_part(adresse, '@', 1);
	end if;
	nom := pg_catalog.btrim(pg_catalog.left(nom, 120));
	if nom = '' then
		nom := 'Utilisateur ' || pg_catalog.left(p_sub::text, 8);
	end if;
	insert into public.profiles (id, full_name) values (p_sub, nom) on conflict (id) do nothing;

	insert into public.superadmins (sub, granted_by) values (p_sub, null);
	insert into public.platform_events (actor_id, action, details)
	values (null, 'superadmin_bootstrapped', pg_catalog.jsonb_build_object('sub', p_sub, 'user_name', app.platform_profile_name(p_sub)));
	return true;
end;
$function$;

-- =============================================================================================
-- 6. La tâche `pg_cron` de purge : sa commande
-- =============================================================================================

do $$
declare
	job bigint;
begin
	if pg_catalog.to_regclass('cron.job') is null then
		raise notice 'INC-286 lot 5 : pas de pg_cron, aucune tâche à réécrire';
		return;
	end if;
	select j.jobid into job from cron.job j where j.jobname = 'p2enjoy-purge-refus-admission';
	if job is null then
		raise notice 'INC-286 lot 5 : la tâche p2enjoy-purge-refus-admission est absente, rien à réécrire';
	else
		perform cron.alter_job(job, command => 'select app.purge_admission_refusals();');
	end if;
end;
$$;

-- =============================================================================================
-- 7. Le registre du runner (docs/SPEC-session-sso.md §17.4)
-- =============================================================================================

-- Le runner livré AVANT ce lot (tranche 5a, décisions 1087 et 1088) lit et inscrit sous l'un OU l'autre nom : l'inscription de ce fichier, jouée juste après lui dans la MÊME transaction, vise le nom nouveau.
alter table app.migrations_appliquees rename to applied_migrations;
alter table app.applied_migrations rename column fichier to file;
alter table app.applied_migrations rename column empreinte to fingerprint;
alter table app.applied_migrations rename column inscrite_le to registered_at;
alter table app.applied_migrations rename constraint migrations_appliquees_pkey to applied_migrations_pkey;
alter table app.applied_migrations rename constraint migrations_appliquees_fichier_check to applied_migrations_file_check;
alter table app.applied_migrations rename constraint migrations_appliquees_empreinte_check to applied_migrations_fingerprint_check;
alter table app.applied_migrations rename constraint migrations_appliquees_mode_check to applied_migrations_mode_check;

-- =============================================================================================
-- 8. Les commentaires (docs/SPEC-session-sso.md §17)
-- =============================================================================================

comment on table public.sso_sessions is 'CRM-092 ; INC-286 lot 5 — docs/SPEC-session-sso.md §7.4, §17. Sessions du client confidentiel ; lues par les seules fonctions de session. `refresh_token` est CHIFFRÉ.';
comment on table public.admission_refusals is 'CRM-109 ; INC-286 lot 5 — docs/SPEC-refus-admission.md §3, docs/SPEC-session-sso.md §17. Le dernier refus d''admission d''une adresse attendue, par invitation : motif (`refusal_reason`), premier et dernier refus, nombre. Part avec l''invitation (cascade) et au plus tard 90 jours après le dernier refus. Écrite par l''échangeur seul (log_admission_refusal), lue par l''administrateur de l''espace.';
comment on table app.applied_migrations is 'CRM-096 ; INC-286 lot 5 — docs/SCHEMA.md §8, docs/SPEC-session-sso.md §17.4. Le registre des migrations appliquées, tenu par le runner : une ligne par fichier, son empreinte, le mode (`application` ou `adoption`).';
comment on function public.open_sso_session(uuid, text, text, boolean) is 'CRM-092, CRM-101 — docs/SPEC-session-sso.md §6.2, §6.1 bis ; docs/SPEC-plateforme.md §4. Admission ; le porteur d''admin et le superadministrateur en base sont admis d''office. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function public.open_server_session(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) is 'CRM-092, CRM-101 — docs/SPEC-session-sso.md §7.4 ; docs/SPEC-plateforme.md §3, §4. Amorçage, admission, puis session serveur. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function public.read_server_session(bytea) is 'CRM-092 — docs/SPEC-session-sso.md §7.4. Session non échue d''une empreinte ; purge les échues. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function public.renew_server_session(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) is 'CRM-092, CRM-101 — docs/SPEC-session-sso.md §7.4 ; docs/SPEC-plateforme.md §3, §4. Amorçage, admission rejouée ; sinon session supprimée. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function public.close_server_session(bytea) is 'CRM-092 — docs/SPEC-session-sso.md §7.4. Supprime la session ; sans effet si elle n''existe pas. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function public.log_admission_refusal(text, text) is 'CRM-109 — docs/SPEC-refus-admission.md §3, §4. Pose ou met à jour la trace de refus de chaque attente de l''adresse, et seulement de celles-là. Trois motifs (22023 sinon). Exécutable par service_role seul. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function public.create_invitation(uuid, text, text) is 'CRM-070 — docs/SPEC-membres.md §3.2, §5 point 3. Inscrit une attente, ou remplace celle de la même adresse, en une transaction. SECURITY INVOKER : les politiques de workspace_invitations décident ; refus nommé 42501 pour qui n''administre pas l''espace, 22023 pour une adresse ou un rôle invalide. Rend le rôle remplacé, ou null. INC-286 lot 5 (docs/SPEC-session-sso.md §17).';
comment on function app.purge_admission_refusals() is 'CRM-109 — docs/SPEC-refus-admission.md §3. Supprime les traces de refus de plus de 90 jours ; rend leur nombre. Appelée chaque jour par pg_cron (p2enjoy-purge-refus-admission). INC-286 lot 5 (docs/SPEC-session-sso.md §17).';

-- =============================================================================================
-- 9. La vérification finale : mêmes comptes, même empreinte, motifs convertis, aucun ancien nom
-- =============================================================================================

do $$
declare
	n_sessions integer;
	n_refus    integer;
	f_sessions text;
	f_refus    text;
	reste      text;
begin
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg(s::text, '|' order by s.id)), '') into n_sessions, f_sessions from public.sso_sessions s;
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg((r.workspace_id, r.email, r.first_refused_at, r.last_refused_at, r.refusal_count)::text, '|' order by r.workspace_id, r.email)), '')
	  into n_refus, f_refus from public.admission_refusals r;
	if n_sessions::text <> pg_catalog.current_setting('inc286.l5_n_sessions') or n_refus::text <> pg_catalog.current_setting('inc286.l5_n_refus') then
		raise exception 'inc286_comptes_differents' using errcode = '22023',
			detail = pg_catalog.format('sso_sessions %s / %s, admission_refusals %s / %s', n_sessions, pg_catalog.current_setting('inc286.l5_n_sessions'), n_refus, pg_catalog.current_setting('inc286.l5_n_refus'));
	end if;
	if f_sessions <> pg_catalog.current_setting('inc286.l5_f_sessions') or f_refus <> pg_catalog.current_setting('inc286.l5_f_refus') then
		raise exception 'inc286_empreinte_differente' using errcode = '22023', detail = 'une ligne a changé : le renommage doit les laisser identiques (hors les trois motifs)';
	end if;
	if (select pg_catalog.count(*) from public.admission_refusals where refusal_reason = 'address_unverified')::text <> pg_catalog.current_setting('inc286.l5_motif_a')
	   or (select pg_catalog.count(*) from public.admission_refusals where refusal_reason = 'awaiting_verification')::text <> pg_catalog.current_setting('inc286.l5_motif_b')
	   or (select pg_catalog.count(*) from public.admission_refusals where refusal_reason = 'awaiting_administrator')::text <> pg_catalog.current_setting('inc286.l5_motif_c') then
		raise exception 'inc286_motifs_differents' using errcode = '22023', detail = 'la conversion des motifs doit être une bijection';
	end if;
	select pg_catalog.string_agg(x, ', ') into reste from (
		select 'table ' || c.relname as x from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid = c.relnamespace
		 where n.nspname in ('public', 'app') and (c.relname ~ '^(sessions_sso|admission_refus$|admission_refus_|migrations_appliquees)')
		union all select 'fonction ' || n.nspname || '.' || p.proname from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
		 where n.nspname in ('public', 'app') and p.proname ~ '^(ouvrir_session_|lire_session_serveur|renouveler_session_serveur|fermer_session_serveur|journaliser_refus_admission|inscrire_attente|purger_refus_admission|audit_sessions_sso)'
		union all select 'colonne ' || a.attrelid::regclass::text || '.' || a.attname from pg_catalog.pg_attribute a
		 where a.attrelid in ('public.sso_sessions'::regclass, 'public.admission_refusals'::regclass) and not a.attisdropped and a.attname in ('poignee_empreinte', 'rafraichissement', 'expire_le', 'cree_le', 'renouvele_le', 'motif', 'premier_refus', 'dernier_refus', 'refus')
		union all select 'contrainte ' || o.conname from pg_catalog.pg_constraint o where o.conrelid in ('public.sso_sessions'::regclass, 'public.admission_refusals'::regclass) and o.conname ~ '^(sessions_sso|admission_refus_|admission_refus$)'
		union all select 'index ' || i.indexname from pg_catalog.pg_indexes i where i.schemaname = 'public' and i.tablename in ('sso_sessions', 'admission_refusals') and i.indexname ~ '^(sessions_sso|admission_refus_|admission_refus$)'
		union all select 'déclencheur ' || g.tgname from pg_catalog.pg_trigger g where g.tgrelid = 'public.sso_sessions'::regclass and not g.tgisinternal and g.tgname ~ '^sessions_sso'
		union all select 'politique ' || l.policyname from pg_catalog.pg_policies l where l.tablename in ('sso_sessions', 'admission_refusals') and l.policyname ~ '^admission_refus_'
	) q;
	if reste is not null then
		raise exception 'inc286_ancien_nom' using errcode = '22023', detail = reste;
	end if;
	select pg_catalog.string_agg(n.nspname || '.' || p.proname, ', ') into reste
	  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
	 where n.nspname in ('public', 'app')
	   and p.prosrc ~ '\m(sessions_sso|admission_refus|poignee_empreinte|premier_refus|dernier_refus|ouvrir_session_[a-z]+|lire_session_serveur|renouveler_session_serveur|fermer_session_serveur|journaliser_refus_admission|inscrire_attente|purger_refus_admission|audit_sessions_sso|p_superadmins_initiaux)\M';
	if reste is not null then
		raise exception 'inc286_corps_ancien_nom' using errcode = '22023',
			detail = pg_catalog.format('un corps cite encore un ancien nom : %s (un corps ajouté entre le relevé et l''application ?)', reste);
	end if;
	raise notice 'INC-286 lot 5 : % session(s) et % refus renommés, empreintes identiques, motifs convertis', n_sessions, n_refus;
end;
$$;
\endif
