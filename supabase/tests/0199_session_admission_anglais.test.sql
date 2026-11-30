-- @verifies INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot K — INC-286 lot 5 » du backlog, tranche 5b ; décisions 658, 1004, 1050, 1056, 1057, 1086, 1087 et 1088) : la session et l'admission en
--           anglais — les deux tables et leurs colonnes nouvelles, AUCUN ancien nom (tables, colonnes, fonctions, contraintes, index, déclencheur, politique, corps de fonction), les neuf
--           fonctions (paramètres, privilèges un par un), la contrainte et la conversion des trois motifs, les cinq clés de la réponse d'admission, la purge de 90 jours, la tâche `pg_cron`,
--           le registre du runner renommé ; les anciens noms répondent en erreur
-- @verifies docs/SPEC-session-sso.md §17 (§17.2, §17.3, §17.4, §17.9) ; docs/SCHEMA.md « Migration `0214` » ; docs/DAT.md §12 bis (règles 1 à 4, 6, 7 et 10) ; CLAUDE.md §10
--
-- Le RENOMMAGE (les lignes d'avant, relues dans le nouvel état, à l'empreinte près ; une session ouverte avant, relue et renouvelée après) n'est pas rejouable ici : la migration est
-- appliquée. Il est prouvé à l'application, sur une copie jetable posée dans l'ancien état (`docs/JOURNAL.md`, décision de clôture du lot ; `docs/PROD_MIGRATIONS.md`). Les règles du
-- domaine — admission, session, refus, purge — sont éprouvées par `0069`, `0070`, `0072`, `0073`, `0084`, `0089`, `0090` et leurs voisins, mis à jour aux noms nouveaux dans le même changement.
--
-- Tout se joue dans une transaction annulée : rien ne subsiste.

begin;

create extension if not exists pgtap with schema extensions;

select plan(48);

-- 1. Les tables : les nouvelles existent, les anciennes ont disparu (ni index, ni séquence, ni contrainte).
select has_table('public', 'sso_sessions', 'la table des sessions du client confidentiel porte son nom anglais');
select has_table('public', 'admission_refusals', 'la table des refus d''admission porte son nom anglais');
select is((select pg_catalog.count(*)::integer from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relname ~ '^(sessions_sso|admission_refus($|_))'),
	0, 'aucune des deux anciennes tables (ni index, ni séquence) ne subsiste');
select is((select pg_catalog.count(*)::integer from pg_constraint where connamespace = 'public'::regnamespace and conname ~ '^(sessions_sso|admission_refus($|_))'),
	0, 'aucune ancienne contrainte ne subsiste');

-- 2. Les colonnes.
select columns_are('public', 'sso_sessions',
	array['id', 'sub', 'handle_fingerprint', 'refresh_token', 'expires_at', 'created_at', 'renewed_at'],
	'colonnes des sessions : poignée, jeton, échéance, création et renouvellement en anglais');
select columns_are('public', 'admission_refusals',
	array['workspace_id', 'email', 'refusal_reason', 'first_refused_at', 'last_refused_at', 'refusal_count'],
	'colonnes des refus : motif, premier et dernier refus, compte — les noms que `platform_list_invitations` rend déjà');
select col_is_unique('public', 'sso_sessions', 'handle_fingerprint', 'une empreinte de poignée désigne une seule session');
select col_type_is('public', 'sso_sessions', 'expires_at', 'timestamp with time zone', '`expires_at` est un horodatage');
select col_type_is('public', 'admission_refusals', 'refusal_count', 'integer', '`refusal_count` est un entier');

-- 3. Le déclencheur d'audit et la politique de lecture : sous leurs noms nouveaux, aucun ancien.
select is((select pg_catalog.count(*)::integer from pg_trigger g where g.tgrelid = 'public.sso_sessions'::regclass and not g.tgisinternal and g.tgname = 'sso_sessions_audit'),
	1, 'le déclencheur d''audit des sessions porte son nom anglais');
select policies_are('public', 'admission_refusals', array['admission_refusals_select_admin'],
	'la seule politique des refus (lecture par l''administrateur de l''espace) porte son nom anglais');
select is((select pg_catalog.count(*)::integer from pg_policies where tablename = 'admission_refusals' and qual like '%last_refused_at%' and cmd = 'SELECT'), 1,
	'et son expression suit la colonne renommée : les traces de plus de 90 jours ne se lisent plus');

-- 4. Les motifs : la contrainte refuse les anciennes valeurs et accepte les trois nouvelles.
insert into public.workspaces (id, name, slug) values ('0c990000-0000-4000-8000-000000000001', 'Preuve 0199', 'preuve-0199');
insert into public.workspace_invitations (workspace_id, email, role) values
	('0c990000-0000-4000-8000-000000000001', 'attendue-0199@exemple.test', 'viewer'),
	('0c990000-0000-4000-8000-000000000001', 'deuxieme-0199@exemple.test', 'viewer'),
	('0c990000-0000-4000-8000-000000000001', 'troisieme-0199@exemple.test', 'viewer'),
	('0c990000-0000-4000-8000-000000000001', 'ancienne-0199@exemple.test', 'viewer');
select throws_ok($$insert into public.admission_refusals (workspace_id, email, refusal_reason)
	values ('0c990000-0000-4000-8000-000000000001', 'ancienne-0199@exemple.test', 'adresse_non_verifiee')$$,
	'23514', null, 'un motif d''avant (`adresse_non_verifiee`) est refusé par la contrainte');
select lives_ok($$insert into public.admission_refusals (workspace_id, email, refusal_reason) values
	('0c990000-0000-4000-8000-000000000001', 'attendue-0199@exemple.test', 'address_unverified'),
	('0c990000-0000-4000-8000-000000000001', 'deuxieme-0199@exemple.test', 'awaiting_verification'),
	('0c990000-0000-4000-8000-000000000001', 'troisieme-0199@exemple.test', 'awaiting_administrator')$$,
	'les trois motifs nouveaux sont acceptés');

-- 5. Les fonctions : les neuf nouvelles, aucune des anciennes ; aucun corps ne cite un ancien nom.
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where (n.nspname, p.proname) in (('public', 'open_sso_session'), ('public', 'open_server_session'), ('public', 'read_server_session'), ('public', 'renew_server_session'),
                                              ('public', 'close_server_session'), ('public', 'log_admission_refusal'), ('public', 'create_invitation'),
                                              ('app', 'purge_admission_refusals'), ('app', 'sso_sessions_audit'))),
	9, 'les sept fonctions publiques et les deux fonctions d''appui portent leurs noms anglais');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app')
              and p.proname in ('ouvrir_session_sso', 'ouvrir_session_serveur', 'lire_session_serveur', 'renouveler_session_serveur', 'fermer_session_serveur',
                                'journaliser_refus_admission', 'inscrire_attente', 'purger_refus_admission', 'audit_sessions_sso')),
	0, 'aucune des neuf anciennes fonctions ne subsiste (aucun alias)');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app')
              and p.prosrc ~ '\m(sessions_sso|admission_refus|poignee_empreinte|premier_refus|dernier_refus|ouvrir_session_sso|ouvrir_session_serveur|lire_session_serveur|renouveler_session_serveur|fermer_session_serveur|journaliser_refus_admission|inscrire_attente|purger_refus_admission|audit_sessions_sso)\M'),
	0, 'le corps d''aucune fonction ne cite un ancien nom du domaine');

-- 6. Les paramètres : les noms anglais, dans l'ordre.
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'open_server_session'),
	'p_sub uuid, p_email text, p_name text, p_fingerprint bytea, p_refresh_token text, p_expires_at timestamp with time zone, p_admin_lelabs boolean, p_initial_superadmins text[]',
	'open_server_session : p_name, p_fingerprint, p_refresh_token, p_expires_at, p_initial_superadmins');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'renew_server_session'),
	'p_fingerprint bytea, p_sub uuid, p_email text, p_name text, p_refresh_token text, p_expires_at timestamp with time zone, p_admin_lelabs boolean, p_initial_superadmins text[]',
	'renew_server_session : les mêmes noms');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'log_admission_refusal'),
	'p_email text, p_reason text', 'log_admission_refusal : p_reason');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'read_server_session'),
	'TABLE(sub uuid, refresh_token text)', 'read_server_session rend `sub` et `refresh_token`');

-- 7. Les privilèges, un par un : ceux d'avant.
select ok((select bool_and(has_function_privilege('service_role', f, 'EXECUTE') and not has_function_privilege('anon', f, 'EXECUTE') and not has_function_privilege('authenticated', f, 'EXECUTE'))
             from unnest(array[
	'public.open_sso_session(uuid, text, text, boolean)',
	'public.open_server_session(uuid, text, text, bytea, text, timestamptz, boolean, text[])',
	'public.read_server_session(bytea)',
	'public.renew_server_session(bytea, uuid, text, text, text, timestamptz, boolean, text[])',
	'public.close_server_session(bytea)',
	'public.log_admission_refusal(text, text)']) as f),
	'les six fonctions de session et de journal sont réservées à la clé de service');
select ok(has_function_privilege('authenticated', 'public.create_invitation(uuid, text, text)', 'EXECUTE')
          and has_function_privilege('service_role', 'public.create_invitation(uuid, text, text)', 'EXECUTE')
          and not has_function_privilege('anon', 'public.create_invitation(uuid, text, text)', 'EXECUTE'),
	'create_invitation, renommée, garde ses droits : `authenticated` et `service_role`, jamais `anon`');
select ok(not has_function_privilege('authenticated', 'app.purge_admission_refusals()', 'EXECUTE') and not has_function_privilege('service_role', 'app.purge_admission_refusals()', 'EXECUTE')
          and not has_function_privilege('anon', 'app.purge_admission_refusals()', 'EXECUTE'),
	'la purge n''est exécutable par aucun rôle client');
select ok(not has_function_privilege('authenticated', 'app.sso_sessions_audit()', 'EXECUTE') and not has_function_privilege('anon', 'app.sso_sessions_audit()', 'EXECUTE'),
	'la fonction du déclencheur d''audit n''est exécutable par aucun rôle client');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.proname in ('open_sso_session', 'open_server_session', 'read_server_session', 'renew_server_session', 'close_server_session', 'log_admission_refusal')
              and p.prosecdef and pg_get_userbyid(p.proowner) = 'postgres' and p.proconfig = array['search_path=""']),
	6, 'les six fonctions restent SECURITY DEFINER, propriétaire postgres, search_path vide');

-- 8. Les anciens noms répondent en erreur.
select throws_ok('select * from public.sessions_sso', '42P01', null, 'l''ancienne table des sessions est introuvable (42P01)');
select throws_ok('select * from public.admission_refus', '42P01', null, 'l''ancienne table des refus est introuvable (42P01)');
select throws_ok('select poignee_empreinte from public.sso_sessions', '42703', null, 'l''ancienne colonne `poignee_empreinte` est introuvable (42703)');
select throws_ok('select motif from public.admission_refusals', '42703', null, 'l''ancienne colonne `motif` est introuvable (42703)');
select throws_ok($$select public.ouvrir_session_sso('0c990000-0000-4000-8000-000000000002', 'x@exemple.test', 'X')$$, '42883', null, 'l''ancienne `ouvrir_session_sso` est introuvable (42883)');
select throws_ok($$select public.inscrire_attente('0c990000-0000-4000-8000-000000000001', 'x@exemple.test', 'viewer')$$, '42883', null, 'l''ancienne `inscrire_attente` est introuvable (42883)');
select throws_ok($$select app.purger_refus_admission()$$, '42883', null, 'l''ancienne `purger_refus_admission` est introuvable (42883)');

-- 9. La réponse d'admission : les cinq clés nouvelles, aucune ancienne ; les règles d'avant (un refus de motif inconnu garde son code).
create temporary table resultat (etape text primary key, valeur jsonb) on commit drop;
insert into public.workspace_invitations (workspace_id, email, role) values ('0c990000-0000-4000-8000-000000000001', 'camille-0199@exemple.test', 'viewer');
insert into public.profiles (id, full_name) values ('0c990000-0000-4000-8000-000000000021', 'Admin Preuve');
insert into public.workspace_members (workspace_id, user_id, role) values ('0c990000-0000-4000-8000-000000000001', '0c990000-0000-4000-8000-000000000021', 'admin');
insert into resultat select 'admise', public.open_sso_session('0c990000-0000-4000-8000-000000000022', 'camille-0199@exemple.test', 'Camille Preuve');
insert into resultat select 'refusee', public.open_sso_session('0c990000-0000-4000-8000-000000000023', 'personne-0199@exemple.test', 'Personne');
select is((select array(select jsonb_object_keys(valeur) order by 1) from resultat where etape = 'admise'),
	array['admitted', 'joined', 'name', 'pending', 'workspaces'], 'la réponse d''admission porte les cinq clés anglaises, et elles seules');
select is((select valeur ->> 'admitted' from resultat where etape = 'admise'), 'true', 'une personne attendue est admise');
select is((select valeur from resultat where etape = 'refusee'), '{"admitted": false, "workspaces": 0, "joined": 0, "pending": 0, "name": null}'::jsonb,
	'une personne ni membre ni attendue n''est pas admise : les cinq clés, valeurs d''avant');
select is((select valeur -> 'joined' from resultat where etape = 'admise'), '1'::jsonb, 'son attente est consommée par la même fonction (`joined`)');

-- 10. Le journal des refus : la fonction écrit les motifs nouveaux, refuse les anciens (le code d'erreur reste français : lot 7), et la purge lit `last_refused_at`.
create or replace function pg_temp.endosser_role(nom text)
returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims', json_build_object('role', nom)::text, true);
	execute pg_catalog.format('set local role %I', nom);
end;
$$;
create or replace function pg_temp.redevenir_proprietaire()
returns void language plpgsql as $$
begin
	execute 'reset role';
	perform set_config('request.jwt.claims', '', true);
end;
$$;
grant execute on function pg_temp.redevenir_proprietaire() to public;

select pg_temp.endosser_role('service_role');
select lives_ok($$select public.log_admission_refusal('attendue-0199@exemple.test', 'awaiting_verification')$$, 'service_role journalise un refus sous un motif nouveau');
select throws_ok($$select public.log_admission_refusal('attendue-0199@exemple.test', 'attente_verification')$$, '22023', 'motif_invalide',
	'un motif d''avant est refusé, sous le code d''erreur d''avant (`motif_invalide`)');
select pg_temp.redevenir_proprietaire();
select is((select refusal_reason || '/' || refusal_count from public.admission_refusals where email = 'attendue-0199@exemple.test'), 'awaiting_verification/2',
	'le dernier motif est le nouveau, et le compte a suivi (la ligne posée plus haut puis ce refus)');

update public.admission_refusals set first_refused_at = now() - interval '100 days', last_refused_at = now() - interval '91 days' where email = 'deuxieme-0199@exemple.test';
select app.purge_admission_refusals();
select is((select pg_catalog.count(*)::integer from public.admission_refusals where email = 'deuxieme-0199@exemple.test'), 0, 'la purge lit `last_refused_at` : une trace de plus de 90 jours est retirée');
select is((select pg_catalog.count(*)::integer from public.admission_refusals where email in ('attendue-0199@exemple.test', 'troisieme-0199@exemple.test')), 2,
	'et celles de moins de 90 jours restent');
select is((select command from cron.job where jobname = 'p2enjoy-purge-refus-admission'), 'select app.purge_admission_refusals();',
	'la tâche `pg_cron` appelle la fonction renommée (son nom et son horaire ne changent pas)');

-- 11. Le registre du runner (docs/SPEC-session-sso.md §17.4) : la table, ses colonnes, ses contraintes ; aucun ancien nom.
select has_table('app', 'applied_migrations', 'le registre du runner porte son nom anglais');
select columns_are('app', 'applied_migrations', array['file', 'fingerprint', 'mode', 'registered_at'], 'colonnes du registre : `file`, `fingerprint`, `mode` (inchangée), `registered_at`');
select hasnt_table('app', 'migrations_appliquees', 'l''ancien registre n''existe plus');
select is((select pg_catalog.count(*)::integer from pg_constraint where conrelid = 'app.applied_migrations'::regclass and conname in
	('applied_migrations_pkey', 'applied_migrations_file_check', 'applied_migrations_fingerprint_check', 'applied_migrations_mode_check')),
	4, 'ses quatre contraintes portent leurs noms anglais');
select is((select pg_catalog.count(*)::integer from pg_constraint where conrelid = 'app.applied_migrations'::regclass and conname ~ '^migrations_appliquees'), 0, 'aucune ancienne contrainte ne subsiste');

select * from finish();

rollback;
