-- @verifies CRM-113 (docs/BACKLOG.md) — tranche T1 : le générateur de workflow connaît les champs natifs de l'affaire et
--           réutilise le catalogue sous un libellé surchargé — la base
-- @verifies CRM-113 tranche T5 — révision de la décision 679 : clés `label` et `probability`, enveloppe `key` des
--           codes nouveaux, libellés comparés sans la casse (création, modification, surcharge vivante gardée)
-- @verifies docs/SPEC-ia.md §14.3 (la forme de `label` et `probability` d'une étape, `step_probability_invalid`, la
--           règle d'écriture des surcharges à la création et à la modification), §14.4 (la composition vivante rend
--           les noms effectifs), §14.5 (`native_field` par la clé et par le libellé normalisé, comparaison exacte, un
--           champ vivant conservé épargné ; `app.reserved_native_fields()`) ; docs/SCHEMA.md « Migration `0102` » ;
--           docs/JOURNAL.md décisions 646, 677 et 679
-- @verifies CLAUDE.md §10 (la règle d'écriture n'est pas exposée aux clients ; la liste réservée ne l'est pas à `anon`)
--
-- Tout se joue dans une transaction annulée, sur un espace créé ici : la création, puis une modification du
-- workflow créé, sans aucune affaire.

begin;

create extension if not exists pgtap with schema extensions;

select plan(35);

create or replace function pg_temp.endosser(utilisateur uuid)
returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims',
		jsonb_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;

create temporary table ids (name text primary key, valeur uuid not null) on commit drop;
insert into ids values
	('W',   '0c113000-0000-4000-8000-0000000000e1'),
	('ADM', '0c113000-0000-4000-8000-000000000011');
grant select on ids to authenticated, service_role;
create or replace function pg_temp.id(name text) returns uuid
language sql stable as $$ select valeur from ids where ids.name = $1 $$;

create temporary table mesures (key text primary key, valeur text) on commit drop;
grant all on mesures to authenticated, service_role;
create or replace function pg_temp.m(key text) returns uuid
language sql stable as $$ select valeur::uuid from mesures where mesures.key = $1 $$;

insert into public.workspaces (id, name, slug) values (pg_temp.id('W'), 'Espace 0093', 'espace-0093');
insert into public.profiles (id, full_name) values (pg_temp.id('ADM'), 'Administratrice 0093');
insert into public.workspace_members (workspace_id, user_id, role) values (pg_temp.id('W'), pg_temp.id('ADM'), 'admin');

-- Le catalogue de l'espace : trois nœuds vivants, avec leur probabilité par défaut.
insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability) values
	(pg_temp.id('W'), 'prospection', 'Prospection', 'open', 'brand', 30),
	(pg_temp.id('W'), 'gagne', 'Gagné', 'won', 'success', 100),
	(pg_temp.id('W'), 'relance', 'Relance', 'open', 'brand', 20);

-- Une création : une étape du catalogue renommée, une étape du catalogue sous son propre nom (espaces de bord
-- compris), une étape d'un nœud proposé dont le libellé ne diffère que par la casse (décision 679 : aucune surcharge).
create or replace function pg_temp.base() returns jsonb language sql immutable as $$
	select '{"version": 2, "workflow": {"name": "Ventes 0093"},
	  "nodes": [{"key": "perdu-x", "label": "Perdu", "nature": "lost", "probability": 0}],
	  "steps": [{"node": "prospection", "is_initial": true, "label": "Qualification", "probability": 40},
	             {"node": "gagne", "is_initial": false, "label": "  Gagné  ", "probability": 100},
	             {"node": "perdu-x", "is_initial": false, "label": "perdu"}],
	  "transitions": [{"from": "prospection", "to": "gagne", "label": "Gagner", "require_comment": false},
	                  {"from": "prospection", "to": "perdu-x", "label": "Perdre", "require_comment": true}],
	  "fields": [{"key": "canal", "label": "Canal", "type": "text", "options": null, "currency": null, "help_text": null}],
	  "rules": [], "required_fields": []}'::jsonb
$$;
create or replace function pg_temp.codes(p jsonb, workflow uuid default null) returns text language sql as $$
	select coalesce(string_agg(d ->> 'code', ',' order by o), '')
	  from jsonb_array_elements(app.ai_proposal_defects(pg_temp.id('W'), p, workflow)) with ordinality as x(d, o)
$$;
create or replace function pg_temp.plus(p jsonb, liste text, element jsonb) returns jsonb language sql immutable as $$
	select jsonb_set(p, array[liste], (p -> liste) || jsonb_build_array(element))
$$;
-- Les surcharges d'une étape du workflow, lues par la clé de son nœud.
create or replace function pg_temp.surcharges(workflow uuid, node_key text) returns text language sql as $$
	select coalesce(s.label_override, '∅') || '|' || coalesce(s.probability_override::int::text, '∅')
	  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
	 where s.workflow_id = workflow and n.key = node_key
$$;

-- =============================================================================================
-- 1. La liste réservée, en un seul endroit
-- =============================================================================================

select is(
	(select count(*)::text || '|' || count(distinct native_field)::text from app.reserved_native_fields()),
	'35|10', '1 — la liste réservée : trente-cinq clés pour dix informations natives (§14.5)');
select is(
	(select string_agg(key || '>' || native_field, ',' order by key) from app.reserved_native_fields()
	  where key in ('montant', 'societe', 'echeance', 'interlocuteur', 'nom')), -- ia-anglais: ancien nom (clé RÉSERVÉE d'un champ natif de l'espace, une donnée d'un autre domaine)
	'echeance>next_action_at,interlocuteur>contacts,montant>amount,nom>title,societe>organization',
	'2 — chaque clé nomme l''information native qu''elle doublonne');
select ok(
	(select provolatile = 'i' from pg_proc where oid = 'app.reserved_native_fields()'::regprocedure)
	and has_function_privilege('authenticated', 'app.reserved_native_fields()', 'EXECUTE')
	and not has_function_privilege('anon', 'app.reserved_native_fields()', 'EXECUTE'),
	'3 — une donnée statique (`immutable`), lisible des membres authentifiés, fermée à `anon`');
select ok(
	not has_function_privilege('authenticated', 'app.ai_step_overrides(uuid, jsonb, text, numeric, boolean)', 'EXECUTE')
	and not has_function_privilege('anon', 'app.ai_step_overrides(uuid, jsonb, text, numeric, boolean)', 'EXECUTE'),
	'4 — la règle d''écriture des surcharges n''est appelable que par les gestes d''acceptation');

-- =============================================================================================
-- 2. La forme : `label` et `probability` d'une étape, facultatifs
-- =============================================================================================

select is(pg_temp.codes(pg_temp.base()), '', '5 — la proposition de base, qui porte les deux clés, ne porte aucun défaut');
select is(
	pg_temp.codes(jsonb_set(pg_temp.base(), '{steps}', (select jsonb_agg(e - 'label' - 'probability' order by o)
		from jsonb_array_elements(pg_temp.base() -> 'steps') with ordinality x(e, o)))),
	'', '6 — une révision `version: 1` antérieure, sans les deux clés, reste valide');
select is(
	pg_temp.codes(jsonb_set(jsonb_set(pg_temp.base(), '{steps,0,label}', 'null'), '{steps,0,probability}', 'null')),
	'', '7 — `null` est admis pour les deux clés');
select throws_ok($$select app.ai_proposal_defects(pg_temp.id('W'), jsonb_set(pg_temp.base(), '{steps,0,label}', '12'))$$,
	'22023', 'proposal_malformed', '8 — un libellé d''étape qui n''est pas un texte est une forme invalide');
select throws_ok($$select app.ai_proposal_defects(pg_temp.id('W'), jsonb_set(pg_temp.base(), '{steps,0,probability}', '"40"'))$$,
	'22023', 'proposal_malformed', '9 — une probabilité d''étape qui n''est pas un nombre est une forme invalide');

-- =============================================================================================
-- 3. `step_probability_invalid`
-- =============================================================================================

select is(app.ai_proposal_defects(pg_temp.id('W'), jsonb_set(pg_temp.base(), '{steps,0,probability}', '140')),
	'[{"code": "step_probability_invalid", "path": "steps[0].probability", "values": {"key": "prospection"}}]'::jsonb,
	'10 — step_probability_invalid : son chemin et la clé de l''étape');
select is(pg_temp.codes(jsonb_set(pg_temp.base(), '{steps,2,probability}', '-1')), 'step_probability_invalid',
	'11 — step_probability_invalid, sous zéro');
select is(pg_temp.codes(jsonb_set(jsonb_set(pg_temp.base(), '{steps,1,is_initial}', 'true'), '{steps,0,probability}', '101')),
	'initial_step_count,step_probability_invalid', '12 — rendu APRÈS initial_step_count');

-- =============================================================================================
-- 4. `native_field`
-- =============================================================================================

select is(app.ai_proposal_defects(pg_temp.id('W'), pg_temp.plus(pg_temp.base(), 'fields',
		'{"key": "montant", "label": "Montant", "type": "money", "options": null, "currency": "EUR", "help_text": null}')),
	'[{"code": "native_field", "path": "fields[1]", "values": {"key": "montant", "native": "amount"}}]'::jsonb,
	'13 — native_field par la clé : son chemin, la clé et l''information native');
select is(app.ai_proposal_defects(pg_temp.id('W'), pg_temp.plus(pg_temp.base(), 'fields',
		'{"key": "client-final", "label": "  Société ", "type": "text", "options": null, "currency": null, "help_text": null}')),
	'[{"code": "native_field", "path": "fields[1]", "values": {"key": "client-final", "native": "organization"}}]'::jsonb,
	'14 — native_field par le libellé mis à la forme des clés (« Société » → societe)');
select is(pg_temp.codes(pg_temp.plus(pg_temp.plus(pg_temp.base(), 'fields',
		'{"key": "montant-ht", "label": "Montant HT", "type": "number", "options": null, "currency": null, "help_text": null}'), 'fields',
		'{"key": "valeur-a-vie", "label": "Valeur à vie", "type": "number", "options": null, "currency": null, "help_text": null}')),
	'', '15 — la comparaison est EXACTE : montant-ht et valeur-a-vie passent');
select is(pg_temp.codes(pg_temp.plus(pg_temp.plus(pg_temp.base(), 'fields',
		'{"key": "currency", "label": "Devise", "type": "text", "options": null, "currency": null, "help_text": null}'), 'fields',
		'{"key": "currency", "label": "Monnaie", "type": "text", "options": null, "currency": null, "help_text": null}')),
	'native_field,field_duplicate,native_field', '16 — rendu APRÈS field_duplicate, pour chaque champ');

-- =============================================================================================
-- 5. Accepter une création : les surcharges posées, l'égalité qui rend `null`
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('ADM'));
with cree as (insert into public.ai_suggestions (workspace_id, scope, request) values (pg_temp.id('W'), 'workflow', 'Création 0093') returning id)
insert into mesures select 'SC', id::text from cree;
insert into public.ai_suggestion_revisions (suggestion_id, origin, proposal) values (pg_temp.m('SC'), 'correction', pg_temp.base());
insert into mesures select 'WF', public.accept_ai_suggestion(pg_temp.m('SC'))::text;
reset role;

select is(pg_temp.surcharges(pg_temp.m('WF'), 'prospection'), 'Qualification|40',
	'17 — une étape du catalogue renommée : son nom et sa probabilité en surcharge');
select is(pg_temp.surcharges(pg_temp.m('WF'), 'gagne'), '∅|∅',
	'18 — le libellé et la probabilité du nœud, espaces de bord retirés : aucune surcharge');
-- RÉVISÉE PAR LA DÉCISION 679 : la décision 677 faisait surcharger un libellé qui ne diffère que par la casse ; le
-- responsable l'a refusé (« juste changer la casse ne peut pas suffire à faire une nouvelle entrée »).
select is(pg_temp.surcharges(pg_temp.m('WF'), 'perdu-x'), '∅|∅',
	'19 — un libellé qui ne diffère que par la casse ne surcharge rien ; une probabilité absente non plus');

-- =============================================================================================
-- 6. La composition vivante rend les noms effectifs
-- =============================================================================================

select is(
	(select jsonb_agg(jsonb_build_object('node', e ->> 'node', 'label', e ->> 'label', 'probability', (e ->> 'probability')::numeric::int) order by o)
	   from jsonb_array_elements(public.workflow_proposal(pg_temp.m('WF')) -> 'steps') with ordinality x(e, o)),
	'[{"node": "prospection", "label": "Qualification", "probability": 40},
	  {"node": "gagne", "label": "Gagné", "probability": 100},
	  {"node": "perdu-x", "label": "Perdu", "probability": 0}]'::jsonb,
	'20 — chaque étape porte son nom et sa probabilité effectifs, surcharge sinon nœud');
select is(pg_temp.codes(public.workflow_proposal(pg_temp.m('WF')), pg_temp.m('WF')), '',
	'21 — la composition vivante, relue comme une cible, ne porte aucun défaut');

-- Un champ vivant qui doublonne une information native — posé à la main, comme un workflow existant peut en porter.
insert into public.form_fields (workflow_id, workspace_id, key, label, type, options, position)
values (pg_temp.m('WF'), pg_temp.id('W'), 'montant', 'Montant', 'number', '{}', 2);

select is(pg_temp.codes(public.workflow_proposal(pg_temp.m('WF')), pg_temp.m('WF')), '',
	'22 — un champ vivant conservé n''est jamais relevé, même s''il doublonne une information native');
select is(pg_temp.codes(pg_temp.plus(public.workflow_proposal(pg_temp.m('WF')), 'fields',
		'{"key": "responsable", "label": "Responsable", "type": "user", "options": null, "currency": null, "help_text": null}'), pg_temp.m('WF')),
	'native_field', '23 — dans la même modification, un champ NOUVEAU qui doublonne est relevé');
select is(pg_temp.codes(public.workflow_proposal(pg_temp.m('WF')), null), 'native_field',
	'24 — le même champ, dans une création, est relevé : il y serait nouveau');

-- =============================================================================================
-- 7. Accepter une modification : la clé absente garde, la valeur différente pose, l'égalité retire
-- =============================================================================================

create temporary table target as select public.workflow_proposal(pg_temp.m('WF')) as p;
update target set p = jsonb_set(p, '{steps,0}', (p -> 'steps' -> 0) - 'label' || '{"probability": null}');
update target set p = jsonb_set(jsonb_set(p, '{steps,1,label}', '"Victoire"'), '{steps,1,probability}', '90');
update target set p = jsonb_set(p, '{steps,2,label}', '"PERDU"');
update target set p = jsonb_set(p, '{steps}', (p -> 'steps') || '[{"node": "relance", "is_initial": false}]');
update target set p = jsonb_set(p, '{transitions}', (p -> 'transitions')
	|| '[{"from": "prospection", "to": "relance", "label": "Relancer", "require_comment": false}]');
grant select on target to authenticated;

select is(pg_temp.codes((select p from target), pg_temp.m('WF')), '', '25 — la cible de la modification est conforme');

select pg_temp.endosser(pg_temp.id('ADM'));
with cree as (insert into public.ai_suggestions (workspace_id, workflow_id, scope, request)
              values (pg_temp.id('W'), pg_temp.m('WF'), 'steps', 'Modification 0093') returning id)
insert into mesures select 'SM', id::text from cree;
insert into public.ai_suggestion_revisions (suggestion_id, origin, proposal) values (pg_temp.m('SM'), 'correction', (select p from target));
select is(public.accept_ai_suggestion(pg_temp.m('SM')), pg_temp.m('WF'), '26 — l''administratrice accepte la modification');
reset role;

select is(pg_temp.surcharges(pg_temp.m('WF'), 'prospection'), 'Qualification|40',
	'27 — une étape conservée dont la cible ne dit rien (clé absente, `null`) garde ses surcharges');
select is(pg_temp.surcharges(pg_temp.m('WF'), 'gagne'), 'Victoire|90',
	'28 — une étape conservée dont la cible diffère du nœud reçoit la surcharge');
select is(pg_temp.surcharges(pg_temp.m('WF'), 'perdu-x'), '∅|∅',
	'29 — le libellé du nœud, à la casse près (« PERDU »), ne surcharge rien');
select is(pg_temp.surcharges(pg_temp.m('WF'), 'relance'), '∅|∅',
	'30 — une étape nouvelle sans libellé ni probabilité ne surcharge rien');
select is(
	(select string_agg(e ->> 'label', ',' order by o)
	   from jsonb_array_elements(public.workflow_proposal(pg_temp.m('WF')) -> 'steps') with ordinality x(e, o)),
	'Qualification,Victoire,Perdu,Relance', '31 — relue, la composition nomme les étapes comme l''écran les montrera');
select is(
	(select key || ':' || (archived_at is null)::text from public.form_fields where workflow_id = pg_temp.m('WF') and key = 'montant'),
	'montant:true', '32 — le champ vivant qui doublonnait est conservé, actif : l''unité n''y touche pas (§14.9)');

-- =============================================================================================
-- 8. Une seconde modification : une différence de casse seule ne change pas une surcharge vivante (décision 679)
-- =============================================================================================

create temporary table cible2 as select public.workflow_proposal(pg_temp.m('WF')) as p;
update cible2 set p = jsonb_set(p, '{steps,0,label}', '" qualification "');
update cible2 set p = jsonb_set(p, '{steps,1,label}', '"VICTOIRE"');
grant select on cible2 to authenticated;

select pg_temp.endosser(pg_temp.id('ADM'));
with cree as (insert into public.ai_suggestions (workspace_id, workflow_id, scope, request)
              values (pg_temp.id('W'), pg_temp.m('WF'), 'steps', 'Casse 0093') returning id)
insert into mesures select 'SK', id::text from cree;
insert into public.ai_suggestion_revisions (suggestion_id, origin, proposal) values (pg_temp.m('SK'), 'correction', (select p from cible2));
select is(public.accept_ai_suggestion(pg_temp.m('SK')), pg_temp.m('WF'), '33 — l''administratrice accepte la seconde modification');
reset role;

select is(pg_temp.surcharges(pg_temp.m('WF'), 'prospection'), 'Qualification|40',
	'34 — « qualification » face à la surcharge vivante « Qualification » : elle est gardée telle quelle');
select is(pg_temp.surcharges(pg_temp.m('WF'), 'gagne'), 'Victoire|90',
	'35 — « VICTOIRE » face à « Victoire » : la surcharge vivante est gardée, aucune nouvelle entrée');

select * from finish();
rollback;
