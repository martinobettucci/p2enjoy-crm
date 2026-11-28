-- @verifies CRM-130 (docs/BACKLOG.md) — tranche T1 : les couloirs du board, en base
-- @verifies docs/SPEC-couloirs.md §3 (la règle et ses clés), §4 (les trois tables, l'exclusivité, le changement de channel),
--           §5.1 (le départage), §5.2 et §5.4 (les fonctions, leurs droits et leurs refus), §8 (qui lit, qui écrit)
-- @verifies docs/SPEC-permissions-rls.md §7 (preuves de refus par requête directe) ; docs/JOURNAL.md décisions 860 à 864, 1009, 1028 ;
--           CLAUDE.md §10 (aucun contrôle d'interface ne suffit)
--
-- Joué sous les rôles réels : Camille (administratrice), Driss (business developer : écrit « Grands comptes » et « Prospection »,
-- n'administre pas), Farida (lectrice : lit « Prospection », ne lit pas « Grands comptes »). La transaction est annulée à la fin.

begin;

create extension if not exists pgtap with schema extensions;

select plan(96);

create or replace function pg_temp.endosser(utilisateur uuid) returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims', json_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;
create or replace function pg_temp.redevenir_proprietaire() returns void language plpgsql as $$
begin
	execute 'reset role';
	perform set_config('request.jwt.claims', '', true);
end;
$$;

create temporary table pg_temp_ref (nom text primary key, valeur text);
grant all on pg_temp_ref to authenticated, service_role;
create or replace function pg_temp.ref(n text) returns text language sql as $$ select valeur from pg_temp_ref where nom = n; $$;
create or replace function pg_temp.id(n text) returns uuid language sql as $$ select valeur::uuid from pg_temp_ref where nom = n; $$;
-- Garde une valeur calculée sous un rôle, lisible ensuite par tous.
create or replace function pg_temp.garder(n text, v text) returns void language plpgsql as $$
begin
	insert into pg_temp_ref values (n, v) on conflict (nom) do update set valeur = excluded.valeur;
end;
$$;
grant execute on function pg_temp.garder(text, text) to authenticated, service_role;

\set camille '\'5eed0000-0000-4000-8000-000000000011\''
\set driss '\'5eed0000-0000-4000-8000-000000000012\''
\set farida '\'5eed0000-0000-4000-8000-000000000013\''
\set ws '\'5eed0000-0000-4000-8000-000000000001\''
\set grands '\'5eed0000-0000-4000-8000-000000000032\''
\set prospection '\'5eed0000-0000-4000-8000-000000000031\''
\set refonte '\'5eed0000-0000-4000-8000-000000000034\''

insert into pg_temp_ref values
	('camille', '5eed0000-0000-4000-8000-000000000011'), ('driss', '5eed0000-0000-4000-8000-000000000012'),
	('farida', '5eed0000-0000-4000-8000-000000000013'), ('ws', '5eed0000-0000-4000-8000-000000000001'),
	('grands', '5eed0000-0000-4000-8000-000000000032'), ('prospection', '5eed0000-0000-4000-8000-000000000031'),
	('refonte', '5eed0000-0000-4000-8000-000000000034');
insert into pg_temp_ref select 'track_conseil', t.id::text from public.channels c join public.tracks t on t.id = c.track_id where c.id = :grands;
-- Les rattachements de « Grands comptes » : l'étape la plus peuplée, deux affaires qui y sont (p1, pa), trois qui n'y sont pas (p2 à p4).
create temporary table pg_temp_pl as
	select p.id, p.current_step_id, p.card_id
	  from public.card_placements p join public.cards a on a.id = p.card_id
	 where p.channel_id = :grands and p.archived_at is null and a.deleted_at is null;
insert into pg_temp_ref select 'etape_p1', current_step_id::text from pg_temp_pl group by current_step_id order by count(*) desc, current_step_id limit 1;
insert into pg_temp_ref select 'p1', id::text from pg_temp_pl where current_step_id = pg_temp.id('etape_p1') order by id limit 1;
insert into pg_temp_ref select 'pa', id::text from pg_temp_pl where current_step_id = pg_temp.id('etape_p1') order by id offset 1 limit 1;
insert into pg_temp_ref select 'p' || (n + 1), id::text
  from (select id, row_number() over (order by id) n from pg_temp_pl where current_step_id <> pg_temp.id('etape_p1')) x where n <= 3;
-- Une affaire de « Grands comptes » qui n'est pas aussi rattachée à « Refonte » : elle peut y changer de channel (même workflow).
insert into pg_temp_ref select 'pm', id::text from pg_temp_pl l
 where not exists (select 1 from public.card_placements x where x.card_id = l.card_id and x.channel_id = :refonte) order by id limit 1;
insert into pg_temp_ref select 'q1', p.id::text from public.card_placements p join public.cards a on a.id = p.card_id
 where p.channel_id = :prospection and p.archived_at is null and a.deleted_at is null order by p.id limit 1;
-- Le seed ne porte aucun couloir ; la preuve part d'une table vide, dans la transaction.
delete from public.lanes;
select ok((select count(*) from pg_temp_ref where nom in ('etape_p1', 'p1', 'pa', 'p2', 'p3', 'p4', 'pm', 'q1')) = 8,
	'0 — précondition : le seed offre deux affaires à une même étape, trois à d''autres étapes, une affaire qui peut changer de channel, et un channel voisin');

-- =============================================================================================
-- 1. Le contrat des tables et des fonctions
-- =============================================================================================

select ok((select bool_and(relrowsecurity) from pg_class where oid in ('public.lanes'::regclass, 'public.channel_lanes'::regclass, 'public.lane_members'::regclass)),
	'1 — la RLS est activée sur les trois tables');
select ok(
	not has_table_privilege('authenticated', 'public.lanes', 'INSERT') and not has_table_privilege('authenticated', 'public.lanes', 'UPDATE')
	and not has_table_privilege('authenticated', 'public.lanes', 'DELETE')
	and not has_table_privilege('authenticated', 'public.channel_lanes', 'INSERT') and not has_table_privilege('authenticated', 'public.channel_lanes', 'UPDATE')
	and not has_table_privilege('authenticated', 'public.lane_members', 'INSERT') and not has_table_privilege('authenticated', 'public.lane_members', 'DELETE'),
	'2 — aucune écriture directe pour `authenticated` : les écritures passent par les fonctions');
select ok(
	has_table_privilege('authenticated', 'public.lanes', 'SELECT') and has_table_privilege('authenticated', 'public.channel_lanes', 'SELECT')
	and has_table_privilege('authenticated', 'public.lane_members', 'SELECT')
	and not has_table_privilege('anon', 'public.lanes', 'SELECT') and not has_table_privilege('anon', 'public.channel_lanes', 'SELECT')
	and not has_table_privilege('anon', 'public.lane_members', 'SELECT'),
	'3 — la lecture est ouverte à `authenticated` seul ; l''anonyme ne lit rien');
select ok(
	(select bool_and(not has_function_privilege('anon', p.oid, 'EXECUTE') and has_function_privilege('authenticated', p.oid, 'EXECUTE'))
	   from pg_proc p where p.pronamespace = 'public'::regnamespace
	    and p.proname in ('board_lanes', 'board_lane_assignment', 'lane_rule_preview', 'lane_import_candidates', 'lane_create', 'lane_update',
	                      'lane_delete', 'lane_import', 'lane_unlink', 'lane_reorder', 'lane_set_collapsed', 'lane_place', 'lane_unplace')),
	'4 — les treize fonctions publiques : `authenticated` les exécute, `anon` aucune');
select ok(
	(select bool_and(p.prosecdef and p.proowner = 'postgres'::regrole and p.proconfig @> array['search_path=""'])
	   from pg_proc p where p.pronamespace = 'public'::regnamespace
	    and p.proname in ('lane_create', 'lane_update', 'lane_delete', 'lane_import', 'lane_unlink', 'lane_reorder', 'lane_set_collapsed', 'lane_place', 'lane_unplace')),
	'5 — les neuf écritures sont `security definer`, propriétaire `postgres`, `search_path` vidé');
select ok(
	(select bool_and(not p.prosecdef) from pg_proc p where p.pronamespace = 'public'::regnamespace
	  and p.proname in ('board_lanes', 'board_lane_assignment', 'lane_rule_preview', 'lane_import_candidates')),
	'6 — les quatre lectures sont `security invoker` : la RLS de la personne décide');

-- =============================================================================================
-- 2. La règle d'un couloir — §3
-- =============================================================================================

select ok(app.lane_rule_valid('{"inactive_for_days": 180}') and app.lane_rule_valid(jsonb_build_object('step_id', pg_temp.ref('etape_p1')))
          and app.lane_rule_valid('{"search": "lyon", "inactive_for_days": 30}'),
	'7 — des règles bien formées sont acceptées');
select ok(not app.lane_rule_valid('{}') and not app.lane_rule_valid('{"time_zone": "Europe/Paris"}'),
	'8 — une règle vide, ou qui ne porte que le fuseau, est refusée : elle retiendrait tout');
select ok(not app.lane_rule_valid('{"sort": "amount", "search": "x"}') and not app.lane_rule_valid('{"snoozed": "shown", "search": "x"}')
          and not app.lane_rule_valid('{"direction": "asc", "search": "x"}') and not app.lane_rule_valid('{"page": 2}'),
	'9 — le tri et le sommeil de la vue liste, et toute clé inconnue, sont refusés');
select ok(not app.lane_rule_valid('{"inactive_for_days": 0}') and not app.lane_rule_valid('{"inactive_for_days": 3651}')
          and not app.lane_rule_valid('{"inactive_for_days": "30"}') and not app.lane_rule_valid('{"inactive_for_days": 1.5}')
          and app.lane_rule_valid('{"inactive_for_days": 1}') and app.lane_rule_valid('{"inactive_for_days": 3650}'),
	'10 — `inactive_for_days` : un entier de 1 à 3650, bornes comprises, jamais un texte ni un décimal');
select ok(not app.lane_rule_valid('{"step_id": "pas-un-uuid"}') and not app.lane_rule_valid(jsonb_build_object('search', repeat('x', 201)))
          and not app.lane_rule_valid('[1]') and not app.lane_rule_valid('"x"'),
	'11 — une étape mal formée, une recherche trop longue, une règle qui n''est pas un objet sont refusées');

-- =============================================================================================
-- 3. Créer — Camille, administratrice, sur « Grands comptes »
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select lives_ok(format($$select pg_temp.garder('r1', public.lane_create('channel', %L, 'rule', 'Meme etape', jsonb_build_object('step_id', %L))::text)$$,
	pg_temp.ref('grands'), pg_temp.ref('etape_p1')), '12 — Camille crée un couloir par règle dans « Grands comptes »');
select pg_temp.redevenir_proprietaire();
select is((select l.scope || '|' || l.kind || '|' || l.name || '|' || l.workspace_id::text from public.lanes l where l.id = pg_temp.id('r1')),
	'channel|rule|Meme etape|5eed0000-0000-4000-8000-000000000001',
	'13 — la base pose l''espace (celui du channel) ; la portée et la nature sont celles qui ont été demandées');
select is((select cl.position::text || '|' || cl.collapsed::text from public.channel_lanes cl where cl.lane_id = pg_temp.id('r1') and cl.channel_id = pg_temp.id('grands')),
	'1|false', '14 — le lien du channel naît avec le couloir, en première position, déplié');

select pg_temp.endosser(pg_temp.id('camille'));
select throws_ok(format($$select public.lane_create('channel', %L, 'rule', '  MEME etape ', jsonb_build_object('search', 'x'))$$, pg_temp.ref('grands')),
	'23505', 'lane_name_taken', '15 — un second nom identique, à la casse et aux blancs près, est refusé');
select throws_ok(format($$select public.lane_create('channel', %L, 'rule', 'Vide', '{}')$$, pg_temp.ref('grands')),
	'22023', 'invalid_rule', '16 — une règle vide est refusée en base');
select throws_ok(format($$select public.lane_create('channel', %L, 'rule', 'Tri', '{"sort": "amount", "search": "x"}')$$, pg_temp.ref('grands')),
	'22023', 'invalid_rule', '17 — une règle qui porte un tri est refusée en base');
select throws_ok(format($$select public.lane_create('channel', %L, 'rule', 'Fuseau', '{"time_zone": "Mars/Olympus", "search": "x"}')$$, pg_temp.ref('grands')),
	'22023', 'invalid_rule', '18 — un fuseau que PostgreSQL ne connaît pas est refusé');
select throws_ok(format($$select public.lane_create('channel', %L, 'manual', 'Manuel avec règle', '{"search": "x"}')$$, pg_temp.ref('grands')),
	'22023', 'rule_on_manual_lane', '19 — un couloir manuel ne porte aucune règle');
select throws_ok(format($$select public.lane_create('channel', %L, 'manual', '   ')$$, pg_temp.ref('grands')),
	'22023', 'invalid_name', '20 — un nom vide est refusé');
select throws_ok(format($$select public.lane_create('channel', %L, 'manual', %L)$$, pg_temp.ref('grands'), repeat('x', 61)),
	'22023', 'invalid_name', '21 — un nom de plus de 60 caractères est refusé');
select throws_ok(format($$select public.lane_create('planete', %L, 'manual', 'Autre')$$, pg_temp.ref('grands')),
	'22023', 'invalid_scope', '22 — une portée inconnue est refusée');
select throws_ok(format($$select public.lane_create('channel', %L, 'rule', 'Avec membres', '{"search": "x"}', array[%L]::uuid[])$$, pg_temp.ref('grands'), pg_temp.ref('p1')),
	'22023', 'placement_not_in_channel', '23 — des affaires ne se rangent à la création que dans un couloir manuel');
select lives_ok(format($$select pg_temp.garder('m1', public.lane_create('channel', %L, 'manual', 'À suivre', null, array[%L, %L]::uuid[])::text)$$,
	pg_temp.ref('grands'), pg_temp.ref('p1'), pg_temp.ref('p2')), '24 — un couloir manuel se crée avec ses deux premières affaires');
select pg_temp.redevenir_proprietaire();
select is((select count(*)::int from public.lane_members where lane_id = pg_temp.id('m1')), 2, '25 — les deux affaires sont membres, la base les a rangées');

-- =============================================================================================
-- 4. Les droits — par requête directe, avec les vrais rôles (§8)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('driss'));
select lives_ok(format($$select pg_temp.garder('d1', public.lane_create('channel', %L, 'rule', 'De Driss', '{"search": "contrat"}')::text)$$, pg_temp.ref('grands')),
	'26 — Driss, qui écrit les affaires du channel sans administrer l''espace, crée un couloir de portée `channel`');
select throws_ok(format($$select public.lane_create('track', %L, 'rule', 'Général', '{"search": "x"}')$$, pg_temp.ref('track_conseil')),
	'42501', null, '27 — mais pas un couloir de portée `track` : l''administrateur seul');
select throws_ok(format($$select public.lane_create('workspace', %L, 'rule', 'Général', '{"search": "x"}')$$, pg_temp.ref('ws')),
	'42501', null, '28 — ni de portée `workspace`');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('farida'));
select throws_ok(format($$select public.lane_create('channel', %L, 'rule', 'De Farida', '{"search": "x"}')$$, pg_temp.ref('refonte')),
	'42501', null, '29 — la lectrice, qui lit « Refonte » sans l''écrire, n''y crée aucun couloir');
select throws_like(format($$select public.lane_create('channel', %L, 'rule', 'De Farida', '{"search": "x"}')$$, pg_temp.ref('grands')),
	'%channel_not_found%', '30 — et sur « Grands comptes », qu''elle ne lit pas, le channel n''existe pas pour elle');
select throws_like(format($$select * from public.board_lanes(%L)$$, pg_temp.ref('grands')), '%channel_not_found%',
	'31 — elle ne lit pas non plus les couloirs d''un channel qu''elle ne lit pas');
select is((select count(*)::int from public.lanes where scope = 'channel' and channel_id = pg_temp.id('grands')), 0,
	'32 — la RLS ne lui rend aucun couloir de « Grands comptes »');
select throws_ok(format($$select public.lane_place(%L, array[%L]::uuid[])$$, pg_temp.ref('m1'), pg_temp.ref('p3')),
	null, null, '33 — elle ne range aucune affaire dans un couloir qu''elle ne lit pas');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('driss'));
select lives_ok(format($$select public.lane_update(%L, 'À suivre de près')$$, pg_temp.ref('m1')),
	'34 — Driss renomme un couloir de portée `channel` du channel qu''il écrit');
select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 5. L'appartenance — le départage (§5.1) et l'aperçu
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select is((select count(*)::int from public.board_lane_assignment(pg_temp.id('grands')) where lane_id = pg_temp.id('m1')), 2,
	'35 — les deux affaires rangées à la main sont dans le couloir manuel (le manuel prime sur l''automatique qui les retiendrait)');
select is((select count(*)::int from public.board_lane_assignment(pg_temp.id('grands')) a join public.card_placements p on p.id = a.placement_id
            where a.lane_id = pg_temp.id('r1') and p.current_step_id = pg_temp.id('etape_p1')),
	(select count(*)::int from public.card_placements p join public.cards c on c.id = p.card_id
	  where p.channel_id = pg_temp.id('grands') and p.archived_at is null and c.deleted_at is null and p.current_step_id = pg_temp.id('etape_p1')
	    and p.id not in (select placement_id from public.lane_members)),
	'36 — le couloir par règle retient les affaires de l''étape qui ne sont pas rangées à la main');
select is((select count(*)::int from public.board_lane_assignment(pg_temp.id('grands'))),
	(select count(*)::int from public.card_placements p join public.cards c on c.id = p.card_id
	  where p.channel_id = pg_temp.id('grands') and p.archived_at is null and c.deleted_at is null),
	'37 — chaque rattachement actif du channel figure une fois, couloir ou non');
select is(public.lane_rule_preview(pg_temp.id('grands'), jsonb_build_object('step_id', pg_temp.ref('etape_p1'))),
	(select count(*)::int from public.card_placements p join public.cards c on c.id = p.card_id
	  where p.channel_id = pg_temp.id('grands') and p.archived_at is null and c.deleted_at is null and p.current_step_id = pg_temp.id('etape_p1')),
	'38 — l''aperçu compte les rattachements du channel que la règle retient');
select throws_ok(format($$select public.lane_rule_preview(%L, '{}')$$, pg_temp.ref('grands')), '22023', 'invalid_rule',
	'39 — l''aperçu refuse une règle invalide');

-- L'ordre départage deux couloirs automatiques : le premier retient, le second ne voit rien.
select lives_ok(format($$select pg_temp.garder('r2', public.lane_create('channel', %L, 'rule', 'Meme etape, doublon', jsonb_build_object('step_id', %L))::text)$$,
	pg_temp.ref('grands'), pg_temp.ref('etape_p1')), '40 — un second couloir par règle, identique, naît en dernière position');
select is((select count(*)::int from public.board_lane_assignment(pg_temp.id('grands')) where lane_id = pg_temp.id('r2')), 0,
	'41 — il ne retient rien : l''ordre donne le premier couloir automatique');
select lives_ok(format($$select public.lane_reorder(%L, %L, null)$$, pg_temp.ref('grands'), pg_temp.ref('r2')), '42 — Camille le remonte en tête');
select ok((select count(*) from public.board_lane_assignment(pg_temp.id('grands')) where lane_id = pg_temp.id('r2')) > 0
          and (select count(*) from public.board_lane_assignment(pg_temp.id('grands')) where lane_id = pg_temp.id('r1')) = 0,
	'43 — le départage a changé : les affaires de l''étape vont au couloir devenu premier');
select is((select array_agg(lane_id order by "position") from public.board_lanes(pg_temp.id('grands')) where lane_id in (pg_temp.id('r1'), pg_temp.id('r2'), pg_temp.id('m1'))),
	array[pg_temp.id('r2'), pg_temp.id('r1'), pg_temp.id('m1')],
	'44 — `board_lanes` rend les couloirs dans l''ordre du channel');
select lives_ok(format($$select public.lane_reorder(%L, %L, %L)$$, pg_temp.ref('grands'), pg_temp.ref('r2'), pg_temp.ref('m1')), '45 — puis le descend après le dernier');
select is((select array_agg(lane_id order by "position") from public.board_lanes(pg_temp.id('grands')) where lane_id in (pg_temp.id('r1'), pg_temp.id('r2'), pg_temp.id('m1'))),
	array[pg_temp.id('r1'), pg_temp.id('m1'), pg_temp.id('r2')], '46 — « après » place le couloir juste après le voisin nommé');
select pg_temp.redevenir_proprietaire();

-- Une affaire « froide » : sans événement depuis `inactive_for_days` jours, à défaut depuis sa création (décision 1009, point 4).
select pg_temp.garder('carte_p3', (select card_id::text from public.card_placements where id = pg_temp.id('p3')));
set local session_replication_role = replica;
update public.card_events set created_at = now() - interval '200 days' where card_id = pg_temp.id('carte_p3');
update public.cards set created_at = now() - interval '200 days' where id = pg_temp.id('carte_p3');
set local session_replication_role = origin;
select pg_temp.endosser(pg_temp.id('camille'));
select ok(app.lane_rule_matches(pg_temp.id('p3'), '{"inactive_for_days": 180}') and not app.lane_rule_matches(pg_temp.id('p3'), '{"inactive_for_days": 365}'),
	'47 — une affaire sans événement depuis 200 jours est froide à 180 jours, pas à 365');
select ok(not app.lane_rule_matches(pg_temp.id('p1'), '{"inactive_for_days": 180}'),
	'48 — une affaire qui a un événement récent ne l''est pas');
select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 6. L'exclusivité — un rattachement dans un seul couloir manuel d'un channel (§4.3)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select lives_ok(format($$select pg_temp.garder('m2', public.lane_create('channel', %L, 'manual', 'Second manuel')::text)$$, pg_temp.ref('grands')),
	'49 — un second couloir manuel naît');
select is(public.lane_place(pg_temp.id('m2'), array[pg_temp.id('p1')]), 1, '50 — ranger une affaire dans le second couloir en rend le nombre');
select pg_temp.redevenir_proprietaire();
select is((select string_agg(lane_id::text, ',') from public.lane_members where placement_id = pg_temp.id('p1')), pg_temp.ref('m2'),
	'51 — l''affaire a QUITTÉ le premier couloir manuel : elle n''est que dans le second');
select is((select count(*)::int from public.lane_members where lane_id = pg_temp.id('m1')), 1, '52 — le premier couloir ne garde que son autre affaire');
select pg_temp.endosser(pg_temp.id('camille'));
select is(public.lane_unplace(array[pg_temp.id('p1'), pg_temp.id('p4')]), 1, '53 — sortir deux affaires dont une seule est rangée en rend une');
select throws_ok(format($$select public.lane_place(%L, array[%L]::uuid[])$$, pg_temp.ref('r1'), pg_temp.ref('p1')), '22023', 'not_manual',
	'54 — on ne range rien à la main dans un couloir par règle');
select throws_ok(format($$select public.lane_place(%L, array[%L]::uuid[])$$, pg_temp.ref('m1'), pg_temp.ref('q1')), '22023', 'placement_not_linked',
	'55 — une affaire d''un autre channel ne se range pas dans un couloir que son channel n''a pas lié');
select pg_temp.redevenir_proprietaire();
select throws_ok(format($$insert into public.lane_members (lane_id, placement_id, workspace_id) values (%L, %L, %L)$$, pg_temp.ref('r1'), pg_temp.ref('p2'), pg_temp.ref('ws')),
	'22023', 'not_manual', '56 — la base refuse un membre dans un couloir par règle, même par insertion directe sous le propriétaire');

-- =============================================================================================
-- 7. Importer, retirer, supprimer — les couloirs généraux (§2, §7.4, décision 1009)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select lives_ok(format($$select pg_temp.garder('t1', public.lane_create('track', %L, 'rule', 'Général du track', '{"search": "contrat"}')::text)$$, pg_temp.ref('track_conseil')),
	'57 — Camille crée un couloir de portée `track`');
select lives_ok(format($$select pg_temp.garder('w1', public.lane_create('workspace', %L, 'manual', 'Général de l''espace')::text)$$, pg_temp.ref('ws')),
	'58 — et un couloir manuel de portée `workspace`');
select is((select count(*)::int from public.channel_lanes where lane_id in (pg_temp.id('t1'), pg_temp.id('w1'))), 0,
	'59 — un couloir général ne paraît dans aucun channel tant qu''il n''y est pas importé');
select is((select count(*)::int from public.lane_import_candidates(pg_temp.id('prospection')) where lane_id in (pg_temp.id('t1'), pg_temp.id('w1'))), 2,
	'60 — « Prospection » (même track) peut importer les deux');
select is((select count(*)::int from public.lane_import_candidates(pg_temp.id('refonte')) where lane_id in (pg_temp.id('t1'), pg_temp.id('w1'))), 1,
	'61 — « Refonte » (autre track) ne peut importer que celui de l''espace');
select lives_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('prospection'), pg_temp.ref('t1')), '62 — le couloir de track s''importe dans un channel de ce track');
select throws_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('refonte'), pg_temp.ref('t1')), '22023', 'lane_scope_mismatch',
	'63 — mais pas dans un channel d''un autre track');
select throws_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('prospection'), pg_temp.ref('t1')), '23505', 'lane_already_linked',
	'64 — ni deux fois dans le même channel');
select throws_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('prospection'), pg_temp.ref('r1')), '22023', 'lane_scope_mismatch',
	'65 — un couloir de portée `channel` ne s''importe nulle part');
select lives_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('refonte'), pg_temp.ref('w1')), '66 — le couloir de l''espace s''importe dans un channel de l''espace');
select lives_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('prospection'), pg_temp.ref('w1')), '67 — et dans un second');
select is((select app.lane_channel_count(pg_temp.id('w1'))), 2, '68 — le couloir importé sait combien de channels l''utilisent');
select ok((select is_imported and channel_count = 1 from public.board_lanes(pg_temp.id('prospection')) where lane_id = pg_temp.id('t1')),
	'69 — `board_lanes` dit qu''un couloir est importé et par combien de channels');

-- Modifier le couloir importé le modifie pour tous les channels qui l'utilisent (§2).
select lives_ok(format($$select public.lane_update(%L, 'Renommé pour tous')$$, pg_temp.ref('w1')), '70 — Camille renomme le couloir de l''espace');
select is((select name from public.board_lanes(pg_temp.id('refonte')) where lane_id = pg_temp.id('w1')), 'Renommé pour tous', '71 — le nouveau nom se lit dans le premier channel');
select is((select name from public.board_lanes(pg_temp.id('prospection')) where lane_id = pg_temp.id('w1')), 'Renommé pour tous', '72 — et dans le second');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('driss'));
select lives_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('grands'), pg_temp.ref('t1')),
	'73 — Driss, qui écrit « Grands comptes », y importe un couloir de track');
select throws_ok(format($$select public.lane_update(%L, 'Pris par Driss')$$, pg_temp.ref('t1')), '42501', null,
	'74 — mais il ne modifie pas un couloir général : l''administrateur seul');
select throws_ok(format($$select public.lane_delete(%L)$$, pg_temp.ref('w1')), '42501', null, '75 — ni ne le supprime');
select lives_ok(format($$select public.lane_unlink(%L, %L)$$, pg_temp.ref('grands'), pg_temp.ref('t1')), '76 — il peut le retirer de son channel : c''est un geste de channel');
select pg_temp.redevenir_proprietaire();
select ok(exists (select 1 from public.lanes where id = pg_temp.id('t1')) and not exists (select 1 from public.channel_lanes where lane_id = pg_temp.id('t1') and channel_id = pg_temp.id('grands')),
	'77 — le retrait ne supprime pas le couloir : il reste défini et lié aux autres channels');

select pg_temp.endosser(pg_temp.id('farida'));
select throws_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('refonte'), pg_temp.ref('t1')), '42501', null,
	'78 — la lectrice n''importe rien : le refus de droit passe avant tout autre contrôle');
select throws_ok(format($$select public.lane_set_collapsed(%L, %L, true)$$, pg_temp.ref('refonte'), pg_temp.ref('w1')), '42501', null,
	'79 — elle ne replie pas pour tout le monde : elle déplie pour sa seule session, côté écran');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('camille'));
select throws_ok(format($$select public.lane_unlink(%L, %L)$$, pg_temp.ref('grands'), pg_temp.ref('r1')), '22023', 'lane_is_channel_scoped',
	'80 — un couloir de portée `channel` ne se retire pas : il se supprime');
select throws_ok(format($$select public.lane_unlink(%L, %L)$$, pg_temp.ref('grands'), pg_temp.ref('t1')), '22023', 'lane_not_linked',
	'81 — retirer un couloir qui n''est pas lié est refusé');

-- Un couloir manuel dont des membres sont déjà rangés ailleurs dans le channel d'arrivée : l'import est refusé (décision 1009, point 1).
select lives_ok(format($$select public.lane_place(%L, array[%L]::uuid[])$$, pg_temp.ref('w1'), pg_temp.ref('q1')), '82 — une affaire de « Prospection » se range dans le couloir de l''espace');
select lives_ok(format($$select public.lane_unlink(%L, %L)$$, pg_temp.ref('prospection'), pg_temp.ref('w1')), '83 — le couloir de l''espace est retiré de « Prospection »');
select lives_ok(format($$select pg_temp.garder('m3', public.lane_create('channel', %L, 'manual', 'Local')::text)$$, pg_temp.ref('prospection')), '84 — un couloir manuel local y naît');
select lives_ok(format($$select public.lane_place(%L, array[%L]::uuid[])$$, pg_temp.ref('m3'), pg_temp.ref('q1')), '85 — la même affaire s''y range');
select throws_ok(format($$select public.lane_import(%L, %L)$$, pg_temp.ref('prospection'), pg_temp.ref('w1')), '22023', 'lane_import_conflict',
	'86 — réimporter le couloir de l''espace est refusé : sa seule affaire est déjà dans le couloir local');
select pg_temp.redevenir_proprietaire();
select is((select count(*)::int from public.lane_members where lane_id = pg_temp.id('w1') and placement_id = pg_temp.id('q1')), 1,
	'87 — le refus n''a rien défait : l''affectation de l''espace est intacte');
select pg_temp.endosser(pg_temp.id('camille'));
select lives_ok(format($$select public.lane_delete(%L)$$, pg_temp.ref('w1')), '88 — Camille supprime le couloir de l''espace');
select pg_temp.redevenir_proprietaire();
select is((select count(*)::int from public.channel_lanes where lane_id = pg_temp.id('w1')) + (select count(*)::int from public.lane_members where lane_id = pg_temp.id('w1')), 0,
	'89 — ses liens et ses affectations disparaissent avec lui, jamais les affaires');
select ok(exists (select 1 from public.card_placements where id = pg_temp.id('q1')), '90 — l''affaire est toujours là');

-- =============================================================================================
-- 8. Replier — l'état partagé du channel (§6.3, décision 1009 point 2)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('driss'));
select lives_ok(format($$select public.lane_set_collapsed(%L, %L, true)$$, pg_temp.ref('grands'), pg_temp.ref('r1')), '91 — Driss replie un couloir pour tout le monde');
select pg_temp.redevenir_proprietaire();
select pg_temp.endosser(pg_temp.id('camille'));
select ok((select collapsed from public.board_lanes(pg_temp.id('grands')) where lane_id = pg_temp.id('r1')), '92 — l''état replié se lit dans `board_lanes`');
select throws_ok(format($$select public.lane_set_collapsed(%L, %L, true)$$, pg_temp.ref('grands'), pg_temp.ref('t1')), '22023', 'lane_not_linked',
	'93 — replier un couloir que le channel n''a pas lié est refusé');
select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 9. Le changement de channel d'un rattachement le sort de ses couloirs manuels (§4.3)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select lives_ok(format($$select public.lane_place(%L, array[%L]::uuid[])$$, pg_temp.ref('m1'), pg_temp.ref('pm')), '94 — une affaire se range dans un couloir manuel de « Grands comptes »');
select pg_temp.redevenir_proprietaire();
update public.card_placements set channel_id = pg_temp.id('refonte') where id = pg_temp.id('pm');
select is((select count(*)::int from public.lane_members where placement_id = pg_temp.id('pm')), 0,
	'95 — rattachée à un autre channel, l''affaire repart sans couloir manuel');

select * from finish();
rollback;
