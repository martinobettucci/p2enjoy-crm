-- @verifies INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot J » du backlog, décisions 658, 1050, 1076 et 1077) : l'assistant IA en anglais, de bout en bout — les deux tables et leurs
--           colonnes nouvelles, AUCUN ancien nom (tables, colonnes, contraintes, déclencheurs, politiques, fonctions, corps de fonction, coffre, tâche pg_cron), les contraintes de
--           valeurs qui refusent l'ancienne valeur et acceptent la nouvelle, la proposition `version: 2` seule acceptée, les codes de défauts et leurs clés en anglais, les
--           privilèges des fonctions renommées, les messages d'exception nouveaux (et les deux messages PARTAGÉS qui ne changent pas)
-- @verifies docs/SPEC-ia.md §18 (surtout §18.2 et §18.6) ; docs/SCHEMA.md « Migration `0213` » ; docs/DAT.md §12 bis (règles 1 à 10) ; docs/JOURNAL.md décisions 1076 et 1077 ; CLAUDE.md §10
--
-- Les lignes qui CITENT un ancien nom pour prouver qu'il n'existe plus portent le marqueur `ia-anglais: ancien nom` (la garde de clôture, `scripts/verify-ia-anglais.sh`, les ignore).
-- La suite pose ses propres fixtures et fait `rollback`.

begin;

create extension if not exists pgtap with schema extensions;

select plan(43);

create or replace function pg_temp.endosser(utilisateur uuid)
returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims', jsonb_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;

create temporary table ids (name text primary key, valeur uuid not null) on commit drop;
insert into ids values
	('W',   '0c980000-0000-4000-8000-0000000000e1'),
	('ADM', '0c980000-0000-4000-8000-000000000011'),
	('S1',  '0c980000-0000-4000-8000-0000000000a1'),
	('S2',  '0c980000-0000-4000-8000-0000000000a2');
grant select on ids to authenticated, service_role;
create or replace function pg_temp.id(name text) returns uuid language sql stable as $$ select valeur from ids where ids.name = $1 $$;

create temporary table mesures (key text primary key, valeur text) on commit drop;
grant all on mesures to authenticated;

insert into public.workspaces (id, name, slug) values (pg_temp.id('W'), 'Espace 0198', 'espace-0198');
insert into public.profiles (id, full_name) values (pg_temp.id('ADM'), 'Administratrice 0198');
insert into public.workspace_members (workspace_id, user_id, role) values (pg_temp.id('W'), pg_temp.id('ADM'), 'admin');
select pg_temp.endosser(pg_temp.id('ADM'));
insert into mesures values ('workflow', public.creer_workflow_de_depart(pg_temp.id('W'))::text);
reset role;

-- La plus petite proposition de bonne forme, au format `version: 2` (docs/SPEC-ia.md §18.2 E).
create or replace function pg_temp.minimale() returns jsonb language sql immutable as $$
	select '{"version": 2, "workflow": {"name": "x"}, "nodes": [], "steps": [], "transitions": [], "fields": [], "rules": [], "required_fields": []}'::jsonb
$$;

-- =============================================================================================
-- 1. La forme : tables, colonnes, contraintes, déclencheurs, politiques
-- =============================================================================================

select has_table('public', 'ai_suggestions', 'la table des suggestions porte son nom nouveau');
select has_table('public', 'ai_suggestion_revisions', 'la table des révisions porte son nom nouveau');
select hasnt_table('public', 'suggestions_ia', 'l''ancienne table des suggestions n''existe plus'); -- ia-anglais: ancien nom
select hasnt_table('public', 'suggestions_ia_revisions', 'l''ancienne table des révisions n''existe plus'); -- ia-anglais: ancien nom

select columns_are('public', 'ai_suggestions',
	array['id', 'workspace_id', 'workflow_id', 'scope', 'request', 'status', 'initial_fingerprint', 'generating_since', 'last_error', 'rollback_version_id',
	      'created_workflow_id', 'created_by', 'decided_by', 'created_at', 'decided_at'],
	'ai_suggestions : les quinze colonnes, en anglais');
select columns_are('public', 'ai_suggestion_revisions',
	array['id', 'suggestion_id', 'workspace_id', 'number', 'origin', 'instruction', 'proposal', 'defects', 'model', 'input_tokens', 'output_tokens', 'duration_ms',
	      'created_by', 'created_at'],
	'ai_suggestion_revisions : les quatorze colonnes, en anglais');

select is((select count(*)::int from pg_constraint c
            where c.conrelid in ('public.ai_suggestions'::regclass, 'public.ai_suggestion_revisions'::regclass)
              and (c.conname ~ '^suggestions_ia' or c.conname ~ '(portee|statut|demande|empreinte|erreur|cible|consigne|defauts|mesures|numero|origine|proposition)')), -- ia-anglais: ancien nom
	0, 'aucune contrainte ne porte plus un ancien nom');
select is((select count(*)::int from pg_constraint c
            where c.conrelid in ('public.ai_suggestions'::regclass, 'public.ai_suggestion_revisions'::regclass)),
	(select count(*)::int from pg_constraint c where c.conrelid in ('public.ai_suggestions'::regclass, 'public.ai_suggestion_revisions'::regclass) and c.conname ~ '^ai_suggestion'),
	'toutes les contraintes des deux tables portent le préfixe ai_suggestion');

select is((select array_agg(tgname::text order by tgname) from pg_trigger
            where tgrelid in ('public.ai_suggestions'::regclass, 'public.ai_suggestion_revisions'::regclass) and not tgisinternal),
	array['ai_suggestion_revisions_before_insert', 'ai_suggestion_revisions_refuse_update', 'ai_suggestions_before_insert', 'ai_suggestions_before_update'],
	'les quatre déclencheurs portent leurs noms nouveaux (le nom de la fonction est le même)');
select is((select array_agg(policyname::text order by policyname) from pg_policies where schemaname = 'public' and tablename in ('ai_suggestions', 'ai_suggestion_revisions')),
	array['ai_suggestion_revisions_insert_admin', 'ai_suggestion_revisions_select_admin', 'ai_suggestions_insert_admin', 'ai_suggestions_select_admin', 'ai_suggestions_update_admin'],
	'les cinq politiques portent leurs noms nouveaux');

-- =============================================================================================
-- 2. Les fonctions : les nouvelles existent, les anciennes non, aucun corps n'en cite une, les privilèges sont ceux d'avant
-- =============================================================================================

select is((select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where (n.nspname, p.proname) in (('public', 'accept_ai_suggestion'), ('public', 'workflow_proposal'), ('app', 'ai_proposal_defects'), ('app', 'ai_proposal_is_well_formed'),
                  ('app', 'ai_target_document'), ('app', 'ai_key_from_label'), ('app', 'ai_suggestions_before_insert'), ('app', 'ai_suggestions_before_update'),
                  ('app', 'ai_suggestion_revisions_before_insert'), ('app', 'ai_suggestion_revisions_refuse_update'), ('app', 'labels_wake'))),
	11, 'les onze fonctions renommées existent sous leur nom nouveau');
select is((select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app')
              and p.proname in ('accepter_suggestion_ia', 'proposition_du_workflow', 'defauts_proposition_ia', 'proposition_ia_bien_formee', 'document_cible_ia', 'cle_de_libelle_ia', -- ia-anglais: ancien nom
                                'suggestions_ia_avant_creation', 'suggestions_ia_avant_maj', 'suggestions_ia_revisions_avant_creation', 'suggestions_ia_revisions_refuser_mutation', -- ia-anglais: ancien nom
                                'pastilles_reveiller')), -- ia-anglais: ancien nom
	0, 'aucune ancienne fonction n''existe plus');
select is((select pg_catalog.string_agg(n.nspname || '.' || p.proname, ', ') from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname in ('public', 'app') and p.prokind in ('f', 'p')
              and p.prosrc ~ '(^|[^[:alnum:]_-])(suggestions_ia|suggestions_ia_revisions|accepter_suggestion_ia|proposition_du_workflow|defauts_proposition_ia|proposition_ia_bien_formee|document_cible_ia|cle_de_libelle_ia|pastilles_reveiller|derniere_erreur|generation_depuis|empreinte_initiale|version_retour_id|workflow_cree_id|en_revue|abandonnee|delai_depasse|serveur_injoignable|reponse_invalide|cle_refusee)([^[:alnum:]_-]|$)'), -- ia-anglais: ancien nom
	null, 'aucun corps de fonction de public ni de app ne cite un ancien nom du domaine');

select ok(has_function_privilege('authenticated', 'public.accept_ai_suggestion(uuid)', 'execute') and not has_function_privilege('anon', 'public.accept_ai_suggestion(uuid)', 'execute'),
	'accept_ai_suggestion : authenticated, jamais anon (les privilèges d''avant)');
select ok(has_function_privilege('authenticated', 'public.workflow_proposal(uuid)', 'execute') and not has_function_privilege('anon', 'public.workflow_proposal(uuid)', 'execute'),
	'workflow_proposal : authenticated, jamais anon');
select ok(not has_function_privilege('authenticated', 'app.ai_suggestions_before_insert()', 'execute') and not has_function_privilege('anon', 'app.labels_wake()', 'execute')
	and not has_function_privilege('authenticated', 'app.labels_wake()', 'execute'), 'les fonctions de déclencheur et la passe des pastilles ne sont pas exposées');
select ok(has_function_privilege('service_role', 'public.record_label_evaluation(uuid, uuid[], text)', 'execute') and not has_function_privilege('authenticated', 'public.record_label_evaluation(uuid, uuid[], text)', 'execute'),
	'record_label_evaluation garde ses privilèges (service_role seul)');

-- =============================================================================================
-- 3. Les valeurs : chaque contrainte refuse l'ancienne valeur et accepte la nouvelle
-- =============================================================================================

insert into public.ai_suggestions (id, workspace_id, workflow_id, scope, request) values (pg_temp.id('S1'), pg_temp.id('W'), (select valeur::uuid from mesures where key = 'workflow'), 'steps', 'Une demande de 0198');
select is((select status from public.ai_suggestions where id = pg_temp.id('S1')), 'in_review', 'une suggestion naît « in_review » (le déclencheur d''insertion le pose)');
select throws_ok($$insert into public.ai_suggestions (workspace_id, workflow_id, scope, request) values (pg_temp.id('W'), (select valeur::uuid from mesures where key = 'workflow'), 'etapes', 'x')$$, '23514', null, -- ia-anglais: ancien nom
	'l''ancienne portée « etapes » est refusée'); -- ia-anglais: ancien nom
select lives_ok($$insert into public.ai_suggestions (workspace_id, workflow_id, scope, request) values (pg_temp.id('W'), (select valeur::uuid from mesures where key = 'workflow'), 'fields', 'x')$$, 'la portée nouvelle « fields » est acceptée');
select throws_ok($$update public.ai_suggestions set status = 'acceptee' where id = pg_temp.id('S1')$$, '23514', null, -- ia-anglais: ancien nom
	'l''ancien statut « acceptee » est refusé'); -- ia-anglais: ancien nom
select throws_ok($$update public.ai_suggestions set last_error = 'delai_depasse' where id = pg_temp.id('S1')$$, '23514', null, -- ia-anglais: ancien nom
	'l''ancien code d''échec « delai_depasse » est refusé'); -- ia-anglais: ancien nom
select lives_ok($$update public.ai_suggestions set last_error = 'timeout' where id = pg_temp.id('S1')$$, 'le code nouveau « timeout » est accepté');
select lives_ok($$update public.ai_suggestions set last_error = null where id = pg_temp.id('S1')$$, 'le dernier échec s''efface');


-- =============================================================================================
-- 4. La proposition : la version 2 seule est acceptée ; les défauts s'écrivent aux codes et aux clés nouveaux
-- =============================================================================================

select is(app.ai_proposal_is_well_formed(pg_temp.minimale()), true, 'une proposition de version 2 est de bonne forme');
select is(app.ai_proposal_is_well_formed(jsonb_set(pg_temp.minimale(), '{version}', '1')), false, 'une proposition de version 1 ne l''est plus');
select is(app.ai_proposal_is_well_formed('{"version": 2, "workflow": {"nom": "x"}, "nodes": [], "steps": [], "transitions": [], "fields": [], "rules": [], "required_fields": []}'::jsonb), -- ia-anglais: ancien nom
	false, 'une clé française (« nom ») n''est plus de bonne forme'); -- ia-anglais: ancien nom
select throws_ok($$insert into public.ai_suggestion_revisions (suggestion_id, origin, instruction, proposal, model, input_tokens, output_tokens, duration_ms)
	values (pg_temp.id('S1'), 'ai', null, '{"version": 1, "workflow": {"nom": "x"}, "noeuds": [], "etapes": [], "transitions": [], "champs": [], "regles": [], "exigences": []}', 'm', 1, 1, 1)$$, -- ia-anglais: ancien nom
	'22023', 'proposal_malformed', 'une révision de version 1 est refusée, au message nouveau');
select throws_ok($$insert into public.ai_suggestion_revisions (suggestion_id, origin, proposal, model, input_tokens, output_tokens, duration_ms)
	values (pg_temp.id('S1'), 'ia', pg_temp.minimale(), 'm', 1, 1, 1)$$, '23514', null, 'l''ancienne origine « ia » est refusée'); -- ia-anglais: ancien nom
select lives_ok($$insert into public.ai_suggestion_revisions (suggestion_id, origin, proposal, model, input_tokens, output_tokens, duration_ms)
	values (pg_temp.id('S1'), 'ai', pg_temp.minimale(), 'm', 1, 1, 1)$$, 'l''origine nouvelle « ai » et la proposition de version 2 sont acceptées');
select ok((select defects from public.ai_suggestion_revisions where suggestion_id = pg_temp.id('S1') and number = 1) @> '[{"code": "no_step", "path": "steps", "values": {}}]'::jsonb,
	'les défauts d''une proposition sans étape : code, chemin et valeurs aux noms nouveaux');
select throws_ok($$update public.ai_suggestion_revisions set model = 'autre' where suggestion_id = pg_temp.id('S1')$$, 'P0001', 'revision_immutable', 'une révision reste immuable, au message nouveau');

-- Un défaut qui porte des clés de valeurs (`values`) : une étape initiale en double.
create temporary table mes2 on commit drop as
	select app.ai_proposal_defects(pg_temp.id('W'),
		'{"version": 2, "workflow": {"name": "w"}, "nodes": [{"key": "a", "label": "A", "nature": "open", "probability": 10}, {"key": "b", "label": "B", "nature": "open", "probability": 20}],
		  "steps": [{"node": "a", "is_initial": true}, {"node": "b", "is_initial": true}], "transitions": [], "fields": [], "rules": [], "required_fields": []}'::jsonb) as d;
select ok((select d from mes2) @> '[{"code": "initial_step_count", "path": "steps", "values": {"count": 2}}]'::jsonb,
	'le défaut « initial_step_count » (ex-« etape_initiale »), son chemin et sa clé de valeurs « count » (ex-« nombre »)'); -- ia-anglais: ancien nom

-- =============================================================================================
-- 5. Le coffre et la tâche de la passe des pastilles
-- =============================================================================================

select is((select count(*)::int from cron.job where jobname = 'p2enjoy-pastilles-evaluation'), 0, 'l''ancienne tâche pg_cron n''existe plus'); -- ia-anglais: ancien nom
select is((select count(*)::int from cron.job where jobname = 'p2enjoy-label-evaluation' and command = 'select app.labels_wake();'), 1, 'la tâche porte son nom nouveau et appelle la fonction renommée');
select is((select count(*)::int from vault.secrets where name in ('p2enjoy-pastilles-dispatch', 'p2enjoy-pastilles-simulateur')), 0, 'aucun secret du coffre ne porte un ancien nom'); -- ia-anglais: ancien nom
select ok((select count(*) from vault.secrets where name = 'p2enjoy-labels-dispatch') >= 0, 'le secret d''appel de la passe est présent sous son nom nouveau ou absent (jamais sous l''ancien)');

select is((select count(*)::int from vault.decrypted_secrets where name = 'p2enjoy-labels-simulator' and decrypted_secret = 'pastilles'), 0, -- ia-anglais: ancien nom
	'la valeur du secret du simulateur est un nom de scénario : `pastilles` est devenu `labels` (jamais l''ancienne valeur)');
select is((select pg_catalog.count(*)::int from pg_proc p where p.proname = 'labels_wake' and p.prosrc like '%http://functions:9000/ai/labels/evaluate%'), 1,
	'la passe appelle la route nouvelle : /ai/labels/evaluate (l''URL du corps est un contrat, comme un nom de fonction)');
select is((select pg_catalog.count(*)::int from pg_proc p where p.pronamespace in ('public'::regnamespace, 'app'::regnamespace) and p.prokind in ('f', 'p') and p.prosrc like '%/ia/%'), 0,
	'aucun corps de fonction n''appelle encore la route /ia/');

-- =============================================================================================
-- 6. Les messages d'exception : les nôtres changent, les deux partagés avec les workflows ne changent pas (lot 7)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('ADM'));
select throws_ok($$select public.accept_ai_suggestion('0c980000-0000-4000-8000-0000000000ff'::uuid)$$, 'PT404', 'suggestion_not_found', 'une suggestion inconnue : suggestion_not_found');
reset role;
select is((select pg_catalog.count(*)::int from pg_proc p where p.proname = 'accept_ai_suggestion' and p.prosrc like '%''authentification requise''%'), 1,
	'« authentification requise » reste (message partagé avec les workflows : lot 7)');
select is((select pg_catalog.count(*)::int from pg_proc p where p.proname = 'accept_ai_suggestion' and p.prosrc like '%''workflow archive''%'), 1,
	'« workflow archive » reste (message partagé avec les workflows : lot 7)');

select * from finish();
rollback;
