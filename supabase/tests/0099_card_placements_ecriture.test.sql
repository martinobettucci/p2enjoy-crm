-- @verifies CRM-111 (docs/BACKLOG.md) — tranche T8 : les comptes et les invariants révisés sur le seed enrichi
-- @verifies CRM-130 (docs/BACKLOG.md) — tranche T1 : un septième déclencheur sur le rattachement (docs/SPEC-couloirs.md §4.3 ; révision, décision 51)
--           (docs/SPEC-seed.md §36, décision 51)
-- @verifies CRM-068 (docs/BACKLOG.md) tranche T1 — révision d'un garde-fou de compte (docs/SPEC-checklists.md §3), décision 51
-- @verifies CRM-111 (docs/BACKLOG.md) — tranche T2.3, étape 0 : la fondation des écritures par rattachement. La timeline
--           d'un rattachement est écrite par `card_placements`, un miroir inverse tient l'affaire égale, et un client
--           écrit les sept colonnes ouvertes du rattachement s'il écrit son channel
-- @verifies docs/SPEC-rattachements.md §4 (écrire un rattachement), §5 (timeline), §14 ; docs/SCHEMA.md « Migration
--           `0110` » ; docs/JOURNAL.md décisions 661, 670, 705
--
-- CE QUE CETTE SUITE PROUVE, sur le seed migré :
--   1. la FORME : déclencheurs, politique, privilèges, et la disparition des déclencheurs d'événements de `cards` ;
--   2. les DEUX CHEMINS écrivent UN événement, et un seul : une écriture de `cards` (chemin des gestes actuels) et une
--      écriture directe du rattachement ; l'affaire et son rattachement restent égaux ;
--   3. la RLS d'écriture sous les rôles réels : la lectrice et le business developer `viewer` ne modifient rien ;
--      les colonnes fermées restent fermées.
--
-- Tout se joue dans une transaction annulée.

begin;

create extension if not exists pgtap with schema extensions;

select plan(27);

create or replace function pg_temp.endosser(utilisateur uuid)
returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims',
		json_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;

create or replace function pg_temp.proprietaire()
returns void language plpgsql as $$
begin
	execute 'reset role';
	perform set_config('request.jwt.claims', '', true);
end;
$$;

-- RÉVISÉE PAR `CRM-111` T2.4.5 : l'affaire ne porte plus de colonnes de rattachement, et les miroirs sont retirés ; la
-- mesure compte les affaires qui n'ont pas exactement UN rattachement.
create or replace function pg_temp.divergences()
returns bigint language sql stable as $$
	-- RÉVISÉE PAR `CRM-111` T8 (décision 51) : « exactement un » était l'invariant de T2.1, levé par T3. Les deux affaires
	-- du §36 de docs/SPEC-seed.md en portent plusieurs, et elles seules : toute autre affaire en garde UN, et aucune
	-- n'en a zéro. Un doublon inattendu reste donc compté.
	select count(*)
	  from public.cards c
	 where (select count(*) from public.card_placements q where q.card_id = c.id)
	       <> case c.title when 'Plateforme de billetterie — Musée des Confluences' then 2
	                       when 'Infogérance applicative — Groupe Ardent' then 3
	                       else 1 end;
$$;

create temp table t_debut as select clock_timestamp() as t;
grant select on t_debut to authenticated;

-- Les événements écrits depuis le début de la transaction, pour une affaire.
create or replace function pg_temp.evenements(p_card uuid)
returns table (type text, placement_id uuid) language sql stable as $$
	select e.type, e.placement_id from public.card_events e
	 where e.card_id = p_card and e.created_at >= (select t from t_debut)
	 order by e.created_at, e.id;
$$;

-- …0c4 : `refonte` (…034), que l'administratrice et le business developer écrivent.
-- …0c5 : `maintenance` (…035), où le business developer n'est que `viewer`.

-- =============================================================================================
-- 1. La forme
-- =============================================================================================

select is(
	(select array_agg(tgname::text order by tgname) from pg_trigger
	  where tgrelid = 'public.card_placements'::regclass and not tgisinternal),
	-- RÉVISÉ PAR `CRM-130` T1 (migration 0209, décision 51), non relâché : `card_placements_lane_members_channel` retire les
	-- affectations d'un rattachement qui change de channel (docs/SPEC-couloirs.md §4.3) ; `pgTAP 0194` l'éprouve.
	array['card_placements_add_step_items', 'card_placements_attribuer_position',
	      'card_placements_au_moins_un_rattachement', 'card_placements_evenement_creation',
	      'card_placements_lane_members_channel', 'card_placements_set_updated_at', 'card_placements_write_events'],
	'sept déclencheurs sur le rattachement (le septième, `CRM-130` T1, sort un rattachement qui change de channel de ses couloirs manuels) : la timeline, l''horodatage, l''ajout des points de checklist de l''étape '
	'(`CRM-068` T1) et, depuis `CRM-111` T2.4.5, le rang, l''invariant « au moins un rattachement » et l''événement '
	'`created` ; le miroir inverse est retiré');
select hasnt_trigger('public', 'cards', 'card_events_apres_maj_sommeil',
	'le déclencheur de sommeil de `cards` est retiré : le rattachement écrit `snoozed` et `woken`');
select has_trigger('public', 'cards', 'card_events_apres_maj',
	'`cards` garde son déclencheur pour les événements de l''AFFAIRE : la corbeille');
select policies_are('public', 'card_placements', array['card_placements_select', 'card_placements_update'],
	'deux politiques : lecture et mise à jour ; ni insertion ni suppression');
select is(
	(select array_agg(column_name::text order by column_name::text) from information_schema.column_privileges
	  where table_schema = 'public' and table_name = 'card_placements'
	    and grantee = 'authenticated' and privilege_type = 'UPDATE'),
	array['amount', 'archived_at', 'next_action', 'next_action_at', 'owner_id', 'position', 'probability_override'],
	'les sept colonnes qu''un client écrit sur l''affaire s''écrivent sur le rattachement, et elles seules');
select ok(not has_table_privilege('authenticated', 'public.card_placements', 'INSERT')
          and not has_table_privilege('authenticated', 'public.card_placements', 'DELETE'),
	'rattacher et retirer restent des fonctions (T3)');

-- =============================================================================================
-- 2. Les deux chemins : un événement, un seul, et les deux côtés égaux
-- =============================================================================================

-- 2.1 Le chemin de `cards`, que gardent le propriétaire et la clé de service (le seed) depuis T2.3.2. Le rattachement
--     suit (T2.1), et c'est LUI qui écrit l'événement. L'acteur est alors le service, et l'écriture se fait en propriétaire.
-- RÉVISÉ PAR `CRM-111` T2.4.5 : le responsable n'est plus une colonne de l'affaire ; le propriétaire l'écrit sur le
-- rattachement, et c'est toujours lui qui écrit l'événement.
update public.card_placements set owner_id = '5eed0000-0000-4000-8000-000000000011'
 where card_id = '5eed0000-0000-4000-8000-0000000000c4';
select pg_temp.proprietaire();
select results_eq(
	$$select * from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')$$,
	$$values ('assigned'::text, app.card_first_placement('5eed0000-0000-4000-8000-0000000000c4'))$$,
	'par le propriétaire : UN événement `assigned`, qui désigne le rattachement');
select is(pg_temp.divergences(), 0::bigint, '…et l''affaire garde exactement un rattachement');

-- 2.2 Le chemin nouveau : le rattachement, écrit directement. L'affaire suit par le miroir inverse.
truncate t_debut; insert into t_debut values (clock_timestamp());
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
update public.card_placements set archived_at = now(), next_action = 'Clore le dossier'
 where card_id = '5eed0000-0000-4000-8000-0000000000c4';
select pg_temp.proprietaire();
select results_eq(
	$$select * from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')$$,
	$$values ('archived'::text, app.card_first_placement('5eed0000-0000-4000-8000-0000000000c4'))$$,
	'par le rattachement : UN événement `archived`, et un seul');
select is(pg_temp.divergences(), 0::bigint, '…et l''affaire garde exactement un rattachement');
select is((select next_action from public.card_placements where card_id = '5eed0000-0000-4000-8000-0000000000c4'),
	'Clore le dossier', '(témoin) le rattachement porte bien la valeur écrite');

truncate t_debut; insert into t_debut values (clock_timestamp());
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
update public.card_placements set archived_at = null where card_id = '5eed0000-0000-4000-8000-0000000000c4';
select pg_temp.proprietaire();
select results_eq(
	$$select type from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')$$,
	$$values ('unarchived'::text)$$,
	'désarchiver le rattachement : UN événement `unarchived`');

-- 2.3 Les gestes par fonction, inchangés : `snooze_card` écrit `cards`, le rattachement écrit `snoozed`.
truncate t_debut; insert into t_debut values (clock_timestamp());
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
select public.snooze_card(app.card_first_placement('5eed0000-0000-4000-8000-0000000000c4'), now() + interval '2 days');
select pg_temp.proprietaire();
select results_eq(
	$$select type from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')$$,
	$$values ('snoozed'::text)$$,
	'`snooze_card` : UN événement `snoozed`, comme avant');
truncate t_debut; insert into t_debut values (clock_timestamp());
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
select public.wake_card(app.card_first_placement('5eed0000-0000-4000-8000-0000000000c4'));
select pg_temp.proprietaire();
select results_eq(
	$$select type from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')$$,
	$$values ('woken'::text)$$,
	'`wake_card` : UN événement `woken`');

truncate t_debut; insert into t_debut values (clock_timestamp());
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
select public.move_card(app.card_first_placement('5eed0000-0000-4000-8000-0000000000c2'), '5eed0000-0000-4000-8000-000000000063');
select pg_temp.proprietaire();
select results_eq(
	$$select type from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c2')$$,
	$$values ('moved'::text)$$,
	'`move_card` : UN événement `moved`');
select is(pg_temp.divergences(), 0::bigint, 'après les gestes, l''affaire garde exactement un rattachement');

-- 2.4 La corbeille reste un événement de l'AFFAIRE, sans rattachement.
truncate t_debut; insert into t_debut values (clock_timestamp());
update public.cards set deleted_at = now() where id = '5eed0000-0000-4000-8000-0000000000c4';
select results_eq(
	$$select * from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')$$,
	$$values ('trashed'::text, null::uuid)$$,
	'mettre à la corbeille : `trashed`, écrit par `cards`, sans rattachement');
update public.cards set deleted_at = null where id = '5eed0000-0000-4000-8000-0000000000c4';

-- 2.5 Une mise à jour sans changement n'écrit rien.
truncate t_debut; insert into t_debut values (clock_timestamp());
update public.card_placements set next_action = next_action where card_id = '5eed0000-0000-4000-8000-0000000000c4';
select is((select count(*)::int from pg_temp.evenements('5eed0000-0000-4000-8000-0000000000c4')), 0,
	'réécrire une valeur à l''identique n''écrit aucun événement');

-- =============================================================================================
-- 3. La RLS d'écriture, sous les rôles réels
-- =============================================================================================

-- Le business developer est `viewer` sur Maintenance (…035) : il lit `…0c5`, il ne l'écrit pas.
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000012');
update public.card_placements set next_action = 'interdit' where card_id = '5eed0000-0000-4000-8000-0000000000c5';
select pg_temp.proprietaire();
select isnt((select next_action from public.card_placements where card_id = '5eed0000-0000-4000-8000-0000000000c5'),
	'interdit', 'un `viewer` du channel ne modifie pas le rattachement : le `USING` filtre, aucune ligne touchée');
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000012');
select is((select p.ecriture_permise from public.card_placements p
            where p.card_id = '5eed0000-0000-4000-8000-0000000000c5'), false,
	'`ecriture_permise` du rattachement est fausse pour lui');
select is((select p.ecriture_permise from public.card_placements p
            where p.card_id = '5eed0000-0000-4000-8000-0000000000c4'), true,
	'…et vraie sur un rattachement de `refonte`, qu''il écrit');
update public.card_placements set next_action = 'Rappeler mardi' where card_id = '5eed0000-0000-4000-8000-0000000000c4';
select pg_temp.proprietaire();
select is((select next_action from public.card_placements where card_id = '5eed0000-0000-4000-8000-0000000000c4'),
	'Rappeler mardi', 'il écrit le rattachement d''un channel qu''il écrit');

-- La lectrice n'écrit rien.
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000013');
update public.card_placements set next_action = 'interdit' where card_id = '5eed0000-0000-4000-8000-0000000000c4';
select pg_temp.proprietaire();
select isnt((select next_action from public.card_placements where card_id = '5eed0000-0000-4000-8000-0000000000c4'),
	'interdit', 'la lectrice ne modifie aucun rattachement');

-- Les colonnes fermées restent fermées : l'étape, le channel et le sommeil passent par les fonctions.
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
select throws_ok($$update public.card_placements set current_step_id = current_step_id
                   where card_id = '5eed0000-0000-4000-8000-0000000000c4'$$,
	'42501', null, 'l''étape d''un rattachement ne s''écrit pas directement : `move_card`');
select throws_ok($$update public.card_placements set snoozed_until = now()
                   where card_id = '5eed0000-0000-4000-8000-0000000000c4'$$,
	'42501', null, 'son sommeil non plus : `snooze_card`');
select throws_ok($$delete from public.card_placements where card_id = '5eed0000-0000-4000-8000-0000000000c4'$$,
	'42501', null, 'retirer un rattachement n''est pas une suppression directe');
select pg_temp.proprietaire();
set local role anon;
select throws_ok($$update public.card_placements set next_action = 'x'$$, '42501', null,
	'`anon` n''écrit rien');
reset role;

select * from finish();
rollback;
