-- @verifies CRM-130 (docs/BACKLOG.md) — tranche T1 : le sort des couloirs au déplacement d'un track (docs/SPEC-couloirs.md §5.5)
-- @verifies CRM-162 (docs/BACKLOG.md) — `move_track` met à jour les tables nouvelles qui portent `workspace_id` (docs/SPEC-deplacement-track.md §3.1)
-- @verifies docs/JOURNAL.md décision 1028
--
-- Le track « Formation » porte un couloir de chaque portée ; le super-administrateur le déplace dans un espace d'arrivée. Les couloirs de
-- portée `channel` et `track` suivent ; celui de portée `workspace` reste, et ses liens vers les channels déplacés sont retirés. La
-- transaction est annulée à la fin.

begin;

create extension if not exists pgtap with schema extensions;

select plan(14);

create or replace function pg_temp.endosser(utilisateur uuid) returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims',
		jsonb_build_object('sub', utilisateur::text, 'role', 'authenticated', 'iss', 'p2enjoy-crm/session')::text, true);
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
insert into pg_temp_ref values
	('depart', '5eed0000-0000-4000-8000-000000000001'), ('arrivee', 'e1620000-0000-4000-8000-000000000001'),
	('track', '5eed0000-0000-4000-8000-000000000023'), ('camille', '5eed0000-0000-4000-8000-000000000011'),
	('driss', '5eed0000-0000-4000-8000-000000000012'), ('sabine', '5eed0000-0000-4000-8000-000000000018'),
	('canal', '5eed0000-0000-4000-8000-000000000036'), ('autre_canal', '5eed0000-0000-4000-8000-000000000031');
create or replace function pg_temp.ref(n text) returns text language sql as $$ select valeur from pg_temp_ref where nom = n; $$;
create or replace function pg_temp.id(n text) returns uuid language sql as $$ select valeur::uuid from pg_temp_ref where nom = n; $$;
create or replace function pg_temp.garder(n text, v text) returns void language plpgsql as $$
begin
	insert into pg_temp_ref values (n, v) on conflict (nom) do update set valeur = excluded.valeur;
end;
$$;
grant execute on function pg_temp.garder(text, text) to authenticated, service_role;

insert into public.workspaces (id, name, slug) values (pg_temp.id('arrivee'), 'Sonde 130', 'sonde-130');
insert into public.workspace_members (workspace_id, user_id, role) values
	(pg_temp.id('arrivee'), pg_temp.id('camille'), 'admin'), (pg_temp.id('arrivee'), pg_temp.id('driss'), 'business_developer');
delete from public.lanes;

-- Trois couloirs dans « Inter-entreprises » (track « Formation ») : un du channel, un du track, un de l'espace — ce dernier
-- aussi importé dans un channel d'un autre track, qui reste.
select pg_temp.endosser(pg_temp.id('camille'));
select pg_temp.garder('p', (select p.id::text from public.card_placements p join public.cards a on a.id = p.card_id
                             where p.channel_id = pg_temp.id('canal') and p.archived_at is null and a.deleted_at is null order by p.id limit 1));
select pg_temp.garder('lc', public.lane_create('channel', pg_temp.id('canal'), 'manual', 'Du channel')::text);
select pg_temp.garder('lt', public.lane_create('track', pg_temp.id('track'), 'rule', 'Du track', '{"search": "formation"}')::text);
select pg_temp.garder('lw', public.lane_create('workspace', pg_temp.id('depart'), 'manual', 'De l''espace')::text);
select public.lane_import(pg_temp.id('canal'), pg_temp.id('lt'));
select public.lane_import(pg_temp.id('canal'), pg_temp.id('lw'));
select public.lane_import(pg_temp.id('autre_canal'), pg_temp.id('lw'));
select public.lane_place(pg_temp.id('lc'), array[pg_temp.id('p')]);
select pg_temp.redevenir_proprietaire();

select is((select count(*)::int from public.channel_lanes where channel_id = pg_temp.id('canal')), 3, '1 — avant le déplacement : trois couloirs dans le channel');
select pg_temp.garder('placee_workspace', '0');
-- Un rattachement de ce channel est aussi rangé dans le couloir de l'espace, que le couloir du channel lui a fait quitter : on le range d'abord.
select pg_temp.endosser(pg_temp.id('camille'));
select public.lane_unplace(array[pg_temp.id('p')]);
select public.lane_place(pg_temp.id('lw'), array[pg_temp.id('p')]);
select pg_temp.redevenir_proprietaire();
select is((select count(*)::int from public.lane_members where lane_id = pg_temp.id('lw') and placement_id = pg_temp.id('p')), 1,
	'2 — un rattachement du channel est rangé dans le couloir de l''espace');
select pg_temp.endosser(pg_temp.id('camille'));
select public.lane_place(pg_temp.id('lc'), array[pg_temp.id('p')]);
select pg_temp.redevenir_proprietaire();
select is((select count(*)::int from public.lane_members where placement_id = pg_temp.id('p')), 1,
	'3 — le couloir du channel lui a fait quitter celui de l''espace : un seul membre');

select pg_temp.endosser(pg_temp.id('sabine'));
select lives_ok(format($$select public.move_track(%L, %L, 'Formation')$$, pg_temp.ref('track'), pg_temp.ref('arrivee')),
	'4 — le super-administrateur déplace le track : la transaction passe avec des couloirs (les clés composites tiennent)');
select pg_temp.redevenir_proprietaire();

select is((select workspace_id from public.tracks where id = pg_temp.id('track')), pg_temp.id('arrivee'), '5 — le track est à l''arrivée');
select is((select l.workspace_id from public.lanes l where l.id = pg_temp.id('lc')), pg_temp.id('arrivee'), '6 — le couloir du channel a suivi');
select is((select l.workspace_id from public.lanes l where l.id = pg_temp.id('lt')), pg_temp.id('arrivee'), '7 — le couloir du track a suivi');
select is((select l.workspace_id from public.lanes l where l.id = pg_temp.id('lw')), pg_temp.id('depart'), '8 — le couloir de l''espace est resté à l''espace de départ');
select is((select string_agg(cl.workspace_id::text, ',') from public.channel_lanes cl where cl.channel_id = pg_temp.id('canal')),
	pg_temp.ref('arrivee') || ',' || pg_temp.ref('arrivee'),
	'9 — les deux liens qui restent dans le channel déplacé sont à l''arrivée');
select is((select count(*)::int from public.channel_lanes where channel_id = pg_temp.id('canal') and lane_id = pg_temp.id('lw')), 0,
	'10 — le lien du couloir de l''espace vers le channel déplacé est retiré');
select is((select count(*)::int from public.channel_lanes where channel_id = pg_temp.id('autre_canal') and lane_id = pg_temp.id('lw')), 1,
	'11 — son lien vers le channel qui n''a pas bougé reste');
select is((select lm.workspace_id from public.lane_members lm where lm.lane_id = pg_temp.id('lc') and lm.placement_id = pg_temp.id('p')), pg_temp.id('arrivee'),
	'12 — l''affectation du couloir du channel a suivi, la même affaire y est toujours rangée');
select is((select count(*)::int from public.lane_members where lane_id = pg_temp.id('lw')), 0,
	'13 — aucune affectation du couloir de l''espace ne traverse deux espaces');
select pg_temp.endosser(pg_temp.id('camille'));
select is((select count(*)::int from public.board_lanes(pg_temp.id('canal'))), 2,
	'14 — le board du channel déplacé lit ses deux couloirs, celui de l''espace n''en fait plus partie');
select pg_temp.redevenir_proprietaire();

select * from finish();
rollback;
