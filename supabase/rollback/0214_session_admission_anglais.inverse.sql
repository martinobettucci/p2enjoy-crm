-- INC-286 lot 5 — MIGRATION INVERSE de `0214_session_admission_anglais.sql` (docs/PROD_MIGRATIONS.md ; docs/SPEC-session-sso.md §17.3). NON APPLIQUÉE par le runner : elle vit hors de `supabase/migrations/`.
-- À jouer, dans une transaction, SEULEMENT avec la fonction edge `session`, la webapp, le service `mcp`, le seed et l'ancienne variable de la révision d'avant redéployés, après une sauvegarde. Mêmes gestes que la migration,
-- correspondances renversées ; une bijection (les trois motifs se renversent un à un), rien n'est perdu. Les définitions des fonctions sont celles d'AVANT, relevées au catalogue après la `0212`/`0213`.
-- ORDRE : les fonctions nouvelles tombent d'abord, les noms reprennent leur forme ancienne sous les noms NOUVEAUX des tables, puis les tables ; les corps d'avant ne sont recréés qu'APRÈS (ils citent les tables anciennes).

begin;

drop trigger sso_sessions_audit on public.sso_sessions;

drop function public.open_sso_session(uuid, text, text, boolean);
drop function public.open_server_session(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]);
drop function public.read_server_session(bytea);
drop function public.renew_server_session(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]);
drop function public.close_server_session(bytea);
drop function public.log_admission_refusal(text, text);
drop function public.create_invitation(uuid, text, text);
drop function app.purge_admission_refusals();
drop function app.sso_sessions_audit();

alter table public.admission_refusals drop constraint admission_refusals_reason_check;
update public.admission_refusals set refusal_reason = 'adresse_non_verifiee' where refusal_reason = 'address_unverified';
update public.admission_refusals set refusal_reason = 'attente_verification' where refusal_reason = 'awaiting_verification';
update public.admission_refusals set refusal_reason = 'attente_administrateur' where refusal_reason = 'awaiting_administrator';

alter policy admission_refusals_select_admin on public.admission_refusals rename to admission_refus_lecture_admin;
alter index public.sso_sessions_expires_at_idx rename to sessions_sso_expire_le_idx;
alter index public.sso_sessions_sub_idx rename to sessions_sso_sub_idx;
alter table public.sso_sessions rename constraint sso_sessions_pkey to sessions_sso_pkey;
alter table public.sso_sessions rename constraint sso_sessions_handle_fingerprint_key to sessions_sso_poignee_empreinte_key;
alter table public.sso_sessions rename constraint sso_sessions_fingerprint_check to sessions_sso_empreinte_check;
alter table public.sso_sessions rename constraint sso_sessions_refresh_token_check to sessions_sso_rafraichissement_check;
alter table public.sso_sessions rename constraint sso_sessions_sub_fkey to sessions_sso_sub_fkey;
alter table public.admission_refusals rename constraint admission_refusals_pkey to admission_refus_pkey;
alter table public.admission_refusals rename constraint admission_refusals_invitation_fkey to admission_refus_attente_fkey;
alter table public.admission_refusals rename constraint admission_refusals_dates_check to admission_refus_dates_check;
alter table public.admission_refusals rename constraint admission_refusals_refusal_count_check to admission_refus_refus_check;
alter table public.sso_sessions rename column handle_fingerprint to poignee_empreinte;
alter table public.sso_sessions rename column refresh_token to rafraichissement;
alter table public.sso_sessions rename column expires_at to expire_le;
alter table public.sso_sessions rename column created_at to cree_le;
alter table public.sso_sessions rename column renewed_at to renouvele_le;
alter table public.admission_refusals rename column refusal_reason to motif;
alter table public.admission_refusals rename column first_refused_at to premier_refus;
alter table public.admission_refusals rename column last_refused_at to dernier_refus;
alter table public.admission_refusals rename column refusal_count to refus;
alter table public.sso_sessions rename to sessions_sso;
alter table public.admission_refusals rename to admission_refus;
alter table public.admission_refus add constraint admission_refus_motif_check
	check (motif = any (array['adresse_non_verifiee', 'attente_verification', 'attente_administrateur']));

-- Le registre du runner reprend son ancien nom
alter table app.applied_migrations rename constraint applied_migrations_pkey to migrations_appliquees_pkey;
alter table app.applied_migrations rename constraint applied_migrations_file_check to migrations_appliquees_fichier_check;
alter table app.applied_migrations rename constraint applied_migrations_fingerprint_check to migrations_appliquees_empreinte_check;
alter table app.applied_migrations rename constraint applied_migrations_mode_check to migrations_appliquees_mode_check;
alter table app.applied_migrations rename column file to fichier;
alter table app.applied_migrations rename column fingerprint to empreinte;
alter table app.applied_migrations rename column registered_at to inscrite_le;
alter table app.applied_migrations rename to migrations_appliquees;

-- Les corps d'avant : les sept fonctions publiques et les deux d'appui, puis les deux reprises
CREATE OR REPLACE FUNCTION public.ouvrir_session_sso(p_sub uuid, p_email text, p_nom text, p_admin_lelabs boolean DEFAULT false)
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
		nom := pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_nom, ''), '[[:space:]]+', ' ', 'g'));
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
		'admis', porteur_admin or superadmin_base or espaces > 0,
		'espaces', espaces,
		'rattachees', rattachees,
		'en_suspens', suspendues,
		'nom', nom_profil
	);
end;
$function$;

alter function public.ouvrir_session_sso(uuid, text, text, boolean) owner to postgres;
revoke all on function public.ouvrir_session_sso(uuid, text, text, boolean) from public, anon, authenticated;
grant execute on function public.ouvrir_session_sso(uuid, text, text, boolean) to service_role;

CREATE OR REPLACE FUNCTION public.ouvrir_session_serveur(p_sub uuid, p_email text, p_nom text, p_empreinte bytea, p_rafraichissement text, p_expire_le timestamp with time zone, p_admin_lelabs boolean DEFAULT false, p_superadmins_initiaux text[] DEFAULT '{}'::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	admission jsonb;
begin
	perform app.bootstrap_superadmin(p_sub, p_email, p_nom, p_superadmins_initiaux);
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

alter function public.ouvrir_session_serveur(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) owner to postgres;
revoke all on function public.ouvrir_session_serveur(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) from public, anon, authenticated;
grant execute on function public.ouvrir_session_serveur(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) to service_role;

CREATE OR REPLACE FUNCTION public.lire_session_serveur(p_empreinte bytea)
 RETURNS TABLE(sub uuid, rafraichissement text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	delete from public.sessions_sso s where s.expire_le < pg_catalog.now() - interval '1 day';
	return query
		select s.sub, s.rafraichissement
		  from public.sessions_sso s
		 where s.poignee_empreinte = p_empreinte
		   and s.expire_le > pg_catalog.now();
end;
$function$;

alter function public.lire_session_serveur(bytea) owner to postgres;
revoke all on function public.lire_session_serveur(bytea) from public, anon, authenticated;
grant execute on function public.lire_session_serveur(bytea) to service_role;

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

	perform app.bootstrap_superadmin(p_sub, p_email, p_nom, p_superadmins_initiaux);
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

alter function public.renouveler_session_serveur(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) owner to postgres;
revoke all on function public.renouveler_session_serveur(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) from public, anon, authenticated;
grant execute on function public.renouveler_session_serveur(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) to service_role;

CREATE OR REPLACE FUNCTION public.fermer_session_serveur(p_empreinte bytea)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
	delete from public.sessions_sso s where s.poignee_empreinte = p_empreinte;
$function$;

alter function public.fermer_session_serveur(bytea) owner to postgres;
revoke all on function public.fermer_session_serveur(bytea) from public, anon, authenticated;
grant execute on function public.fermer_session_serveur(bytea) to service_role;

CREATE OR REPLACE FUNCTION public.journaliser_refus_admission(p_email text, p_motif text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	adresse text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_email, '')));
begin
	if p_motif is null or p_motif not in ('adresse_non_verifiee', 'attente_verification', 'attente_administrateur') then
		raise exception 'motif_invalide' using errcode = '22023';
	end if;

	-- Sans attente, aucune ligne n'est sélectionnée, rien n'est écrit, et l'appelant n'en apprend rien.
	insert into public.admission_refus as r (workspace_id, email, motif, premier_refus, dernier_refus, refus)
	select i.workspace_id, i.email, p_motif, now(), now(), 1
	  from public.workspace_invitations i
	 where i.email = adresse
	on conflict (workspace_id, email) do update
	   set motif         = excluded.motif,
	       dernier_refus = excluded.dernier_refus,
	       refus         = r.refus + 1;
end;
$function$;

alter function public.journaliser_refus_admission(text, text) owner to postgres;
revoke all on function public.journaliser_refus_admission(text, text) from public, anon, authenticated;
grant execute on function public.journaliser_refus_admission(text, text) to service_role;

CREATE OR REPLACE FUNCTION public.inscrire_attente(p_ws uuid, p_email text, p_role text)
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

alter function public.inscrire_attente(uuid, text, text) owner to postgres;
revoke all on function public.inscrire_attente(uuid, text, text) from public, anon;
grant execute on function public.inscrire_attente(uuid, text, text) to authenticated, service_role;

CREATE OR REPLACE FUNCTION app.purger_refus_admission()
 RETURNS integer
 LANGUAGE sql
 SET search_path TO ''
AS $function$
	with purgees as (
		delete from public.admission_refus where dernier_refus <= now() - interval '90 days' returning 1
	)
	select pg_catalog.count(*)::integer from purgees
$function$;

alter function app.purger_refus_admission() owner to postgres;
revoke all on function app.purger_refus_admission() from public, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION app.audit_sessions_sso()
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

alter function app.audit_sessions_sso() owner to postgres;
revoke all on function app.audit_sessions_sso() from public, anon, authenticated, service_role;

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

	-- Le profil, s'il manque : même chaîne de repli que `ouvrir_session_sso` (docs/SPEC-session-sso.md §6.2, point 3).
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

create trigger sessions_sso_audit after insert on public.sessions_sso
	for each row execute function app.audit_sessions_sso();

do $$
declare
	job bigint;
begin
	if pg_catalog.to_regclass('cron.job') is not null then
		select j.jobid into job from cron.job j where j.jobname = 'p2enjoy-purge-refus-admission';
		if job is not null then
			perform cron.alter_job(job, command => 'select app.purger_refus_admission();');
		end if;
	end if;
end;
$$;

-- Les commentaires d'avant
comment on function public.ouvrir_session_sso(uuid, text, text, boolean) is 'CRM-092, CRM-101 — docs/SPEC-session-sso.md §6.2, §6.1 bis ; docs/SPEC-plateforme.md §4. Admission ; le porteur d''admin et le superadministrateur en base sont admis d''office.';
comment on function public.ouvrir_session_serveur(uuid, text, text, bytea, text, timestamp with time zone, boolean, text[]) is 'CRM-092, CRM-101 — docs/SPEC-session-sso.md §7.4 ; docs/SPEC-plateforme.md §3, §4. Amorçage, admission, puis session serveur.';
comment on function public.lire_session_serveur(bytea) is 'CRM-092 — docs/SPEC-session-sso.md §7.4. Session non échue d''une empreinte ; purge les échues.';
comment on function public.renouveler_session_serveur(bytea, uuid, text, text, text, timestamp with time zone, boolean, text[]) is 'CRM-092, CRM-101 — docs/SPEC-session-sso.md §7.4 ; docs/SPEC-plateforme.md §3, §4. Amorçage, admission rejouée ; sinon session supprimée.';
comment on function public.fermer_session_serveur(bytea) is 'CRM-092 — docs/SPEC-session-sso.md §7.4. Supprime la session ; sans effet si elle n''existe pas.';
comment on function public.journaliser_refus_admission(text, text) is 'CRM-109 — docs/SPEC-refus-admission.md §3, §4. Pose ou met à jour la trace de refus de chaque attente de l''adresse, et seulement de celles-là. Trois motifs (22023 sinon). Exécutable par service_role seul.';
comment on function public.inscrire_attente(uuid, text, text) is 'CRM-070 — docs/SPEC-membres.md §3.2, §5 point 3. Inscrit une attente, ou remplace celle de la même adresse, en une transaction. SECURITY INVOKER : les politiques de workspace_invitations décident ; refus nommé 42501 pour qui n''administre pas l''espace, 22023 pour une adresse ou un rôle invalide. Rend le rôle remplacé, ou null.';
comment on function app.purger_refus_admission() is 'CRM-109 — docs/SPEC-refus-admission.md §3. Supprime les traces de refus de plus de 90 jours ; rend leur nombre. Appelée chaque jour par pg_cron (p2enjoy-purge-refus-admission).';
comment on table public.sessions_sso is 'CRM-092 — docs/SPEC-session-sso.md §7.4. Sessions du client confidentiel ; lues par les seules fonctions de session.';
comment on table public.admission_refus is 'CRM-109 — docs/SPEC-refus-admission.md §3. Le dernier refus d''admission d''une adresse attendue, par attente : motif, premier et dernier refus, nombre. Part avec l''attente (cascade) et au plus tard 90 jours après le dernier refus. Écrite par l''échangeur seul (journaliser_refus_admission), lue par l''administrateur de l''espace.';

comment on table app.migrations_appliquees is 'Registre du migrations-runner : un fichier de supabase/migrations par ligne, avec l''empreinte SHA-256 de son contenu au moment de son application (docs/DAT.md §3.2 bis, décision 616).';

commit;
