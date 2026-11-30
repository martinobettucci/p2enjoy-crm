-- @verifies CRM-112 (docs/BACKLOG.md) — tranche T8 : indépendante de l'exigence `siret` que pose le seed (docs/SPEC-seed.md §38)
-- @verifies CRM-112 (docs/BACKLOG.md) — tranche T2.d.2 : les exigences de champ commun d'une proposition de l'assistant —
--           leur forme, leurs trois défauts, leur rendu depuis le workflow vivant, le document cible qui les applique, et
--           l'acceptation d'une création qui les pose
-- @verifies docs/SPEC-ia.md §6.1 et §12.1 (décision 825) ; docs/SPEC-champs-communs.md §5 ; docs/SCHEMA.md « Migration `0160` »
--
-- Le workflow « Cycle commercial standard » (`…0051`) et sa transition `…0071` sont du seed ; Camille (`…0011`)
-- administre l'espace. Le `rollback` final rend la base intacte.

begin;

create extension if not exists pgtap with schema extensions;

select plan(12);

-- `CRM-112` T8 (docs/SPEC-seed.md §38, décision 855) : le seed exige `siret` vers Signature, dans le workflow par défaut et
-- sa copie. Ces preuves supposent un workflow sans exigence commune : elles retirent celles du seed, dans leur transaction.
delete from public.workflow_transition_required_common_fields
 where common_field_id in (select f.id from public.card_common_fields f
                            where f.workspace_id = '5eed0000-0000-4000-8000-000000000001' and f.key = 'siret');


create or replace function pg_temp.endosser(utilisateur uuid) returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims', json_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;

-- Les codes de défaut d'une proposition, triés, pour un workflow donné.
create or replace function pg_temp.codes(p jsonb, w uuid) returns text language sql as $$
	select coalesce(string_agg(d ->> 'code', ',' order by d ->> 'code'), '')
	  from jsonb_array_elements(app.ai_proposal_defects('5eed0000-0000-4000-8000-000000000001', p, w)) d
$$;

create temp table pg_temp.field as
with f as (
	insert into public.card_common_fields (workspace_id, key, label, type)
	values ('5eed0000-0000-4000-8000-000000000001', 'tst-siret', 'SIRET', 'text') returning id
)
select id from f;
grant select on pg_temp.field to authenticated;

-- La transition `…0071`, par les clés de ses nœuds.
create temp table pg_temp.arete as
select nd.key as from_key, nv.key as to_key
  from public.workflow_transitions t
  join public.workflow_steps sd on sd.id = t.from_step_id join public.workflow_nodes_catalog nd on nd.id = sd.node_id
  join public.workflow_steps sv on sv.id = t.to_step_id join public.workflow_nodes_catalog nv on nv.id = sv.node_id
 where t.id = '5eed0000-0000-4000-8000-000000000071';

create temp table pg_temp.vivante as select public.workflow_proposal('5eed0000-0000-4000-8000-000000000051') as p;
grant select on pg_temp.vivante, pg_temp.arete to authenticated;

-- 1. La forme
select ok(not ((select p from pg_temp.vivante) ? 'required_common_fields'),
	'1 — sans exigence de champ commun, le rendu du vivant n''a pas la clé');
select ok(app.ai_proposal_is_well_formed((select p from pg_temp.vivante) || jsonb_build_object('required_common_fields',
	jsonb_build_array(jsonb_build_object('from', 'a', 'to', 'b', 'field', 'c')))),
	'2 — une liste d''exigences communes bien formée est acceptée');
select ok(not app.ai_proposal_is_well_formed((select p from pg_temp.vivante) || '{"required_common_fields": "siret"}'::jsonb),
	'3 — une liste qui n''est pas un tableau n''a pas la forme');

-- 2. Les trois défauts
create temp table pg_temp.avec as
select (select p from pg_temp.vivante) || jsonb_build_object('required_common_fields', jsonb_build_array(
	jsonb_build_object('from', (select from_key from pg_temp.arete), 'to', (select to_key from pg_temp.arete), 'field', 'tst-siret'))) as p;
grant select on pg_temp.avec to authenticated;
select is(pg_temp.codes((select p from pg_temp.avec), '5eed0000-0000-4000-8000-000000000051'), '',
	'4 — une exigence d''un champ commun existant, sur une transition de la proposition : aucun défaut');
select is(pg_temp.codes((select p from pg_temp.vivante) || jsonb_build_object('required_common_fields', jsonb_build_array(
	jsonb_build_object('from', (select from_key from pg_temp.arete), 'to', (select to_key from pg_temp.arete), 'field', 'inconnu'))),
	'5eed0000-0000-4000-8000-000000000051'),
	'required_common_field_missing', '5 — une clé qui n''est pas un champ commun de l''espace : required_common_field_missing');
select is(pg_temp.codes((select p from pg_temp.vivante) || jsonb_build_object('required_common_fields', jsonb_build_array(
	jsonb_build_object('from', 'nulle-part', 'to', 'ailleurs', 'field', 'tst-siret'))),
	'5eed0000-0000-4000-8000-000000000051'),
	'required_common_field_transition_missing', '6 — une transition absente de la proposition : required_common_field_transition_missing');
select is(pg_temp.codes((select p from pg_temp.avec) || jsonb_build_object('required_common_fields',
	(select p -> 'required_common_fields' from pg_temp.avec) || (select p -> 'required_common_fields' from pg_temp.avec)),
	'5eed0000-0000-4000-8000-000000000051'),
	'required_common_field_duplicate', '7 — deux exigences identiques : required_common_field_duplicate');

-- 3. Le document cible applique la proposition qui porte la clé
select is(
	app.ai_target_document('5eed0000-0000-4000-8000-000000000051', (select p from pg_temp.avec)) -> 'required_common_fields',
	jsonb_build_array(jsonb_build_object('transition_id', '5eed0000-0000-4000-8000-000000000071',
	                                     'common_field_id', (select id from pg_temp.field), 'key', 'tst-siret')),
	'8 — la proposition qui exige le champ commun le pose dans le document cible, résolu dans l''espace');

insert into public.workflow_transition_required_common_fields (transition_id, common_field_id)
select '5eed0000-0000-4000-8000-000000000071', id from pg_temp.field;
select is(
	(public.workflow_proposal('5eed0000-0000-4000-8000-000000000051') -> 'required_common_fields'),
	jsonb_build_array(jsonb_build_object('from', (select from_key from pg_temp.arete), 'to', (select to_key from pg_temp.arete), 'field', 'tst-siret')),
	'9 — le rendu du vivant porte l''exigence, par clés');
select ok(
	not (app.ai_target_document('5eed0000-0000-4000-8000-000000000051',
	        (select p from pg_temp.vivante) || '{"required_common_fields": []}'::jsonb) ? 'required_common_fields'),
	'10 — une proposition qui porte une liste VIDE retire l''exigence : elle décide');
select ok(
	app.ai_target_document('5eed0000-0000-4000-8000-000000000051', (select p from pg_temp.vivante)) ? 'required_common_fields',
	'11 — une proposition sans la clé (révision antérieure) garde l''exigence vivante');

-- 4. L'acceptation d'une CRÉATION pose l'exigence sur le workflow créé
create temp table pg_temp.suggestion (id uuid);
grant select, insert on pg_temp.suggestion to authenticated;
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
with cree as (insert into public.ai_suggestions (workspace_id, scope, request)
              values ('5eed0000-0000-4000-8000-000000000001', 'workflow', 'Sonde CRM-112 T2.d.2') returning id)
insert into pg_temp.suggestion select id from cree;
-- Une CRÉATION refuse un champ qui doublonne une information native (`native_field`) : le champ `contact-principal`
-- du seed, toléré dans une modification, est retiré avec ce qui le vise.
insert into public.ai_suggestion_revisions (suggestion_id, origin, proposal)
select (select id from pg_temp.suggestion), 'correction',
       jsonb_set(jsonb_set(jsonb_set(jsonb_set((select p from pg_temp.avec), '{workflow,name}', '"Copie de preuve CRM-112"'),
         '{fields}', coalesce((select jsonb_agg(c) from jsonb_array_elements((select p from pg_temp.avec) -> 'fields') c
                                where c ->> 'key' <> 'contact-principal'), '[]'::jsonb)),
         '{rules}', coalesce((select jsonb_agg(r) from jsonb_array_elements((select p from pg_temp.avec) -> 'rules') r
                                where r ->> 'field' <> 'contact-principal'), '[]'::jsonb)),
         '{required_fields}', coalesce((select jsonb_agg(x) from jsonb_array_elements((select p from pg_temp.avec) -> 'required_fields') x
                                   where x ->> 'field' <> 'contact-principal'), '[]'::jsonb));
create temp table pg_temp.cree as select public.accept_ai_suggestion((select id from pg_temp.suggestion)) as w;
reset role;
select is(
	(select count(*)::int from public.workflow_transition_required_common_fields rc
	   join public.workflow_transitions t on t.id = rc.transition_id
	  where t.workflow_id = (select w from pg_temp.cree) and rc.common_field_id = (select id from pg_temp.field)),
	1, '12 — accepter une création pose l''exigence de champ commun sur le workflow créé');

select * from finish();
rollback;
