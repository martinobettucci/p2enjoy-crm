-- @verifies CRM-130 (docs/BACKLOG.md) — tranche T4 : la lecture des couloirs d'un channel s'évalue par ensemble (migration 0210, INC-381)
-- @verifies docs/SPEC-couloirs.md §5.1 (le départage : le manuel prime, puis l'ordre du channel), §5.2 et §5.3 (une réponse pour l'écran et le connecteur)
-- @verifies docs/SCHEMA.md « Migration `0210` » ; docs/PROD_MIGRATIONS.md §2.90 ; docs/INCONSISTENCY_REPORT.md INC-381 ; docs/JOURNAL.md décision 1054 ;
--           CLAUDE.md §21 (une optimisation prouve que le résultat est identique), §10 (la RLS de la personne décide de ce qu'elle lit)
--
-- LA PREUVE « MÊMES APPARTENANCES AVANT ET APRÈS ». La référence est l'ancienne `app.lane_assignment` de la migration 0209, recopiée ici à la lettre :
-- elle appelle `app.lane_rule_matches` UNE FOIS PAR COUPLE (rattachement, couloir de règle) — la fonction par rattachement que la 0210 laisse en
-- place, justement pour servir de référence. La nouvelle `app.lane_assignment` évalue chaque règle une fois, par ensemble (`app.lane_rule_set`). Les
-- deux doivent rendre EXACTEMENT les mêmes couples (rattachement, couloir), dans les deux sens, sous les trois rôles réels, sur tous les channels que
-- le rôle lit — y compris le channel « Couloirs » de la démonstration quand le seed l'a posé — et sur des couloirs synthétiques qui exercent chaque
-- clé de la règle (étape, étiquette, recherche, champs communs, inactivité), un couloir manuel et le départage par l'ordre.
-- La mesure du temps n'est pas une assertion (elle serait instable) : elle est consignée dans `docs/INCONSISTENCY_REPORT.md` INC-381 ; l'assertion
-- structurelle 12 garde seulement que la lecture n'appelle plus la fonction par rattachement. La transaction est annulée à la fin.

begin;

create extension if not exists pgtap with schema extensions;

select plan(36);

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
create or replace function pg_temp.garder(n text, v text) returns void language plpgsql as $$
begin
	insert into pg_temp_ref values (n, v) on conflict (nom) do update set valeur = excluded.valeur;
end;
$$;
grant execute on function pg_temp.garder(text, text) to authenticated, service_role;

-- La RÉFÉRENCE : l'attribution de la migration 0209, à la lettre (une évaluation de `app.lane_rule_matches` par couple).
create or replace function pg_temp.attribution_ancienne(p_channel uuid)
returns table (placement_id uuid, lane_id uuid)
language sql stable set search_path = '' as $$
	select p.id,
	       coalesce(
	           (select m.lane_id
	              from public.lane_members m
	              join public.channel_lanes cl on cl.lane_id = m.lane_id and cl.channel_id = p.channel_id
	             where m.placement_id = p.id
	             limit 1),
	           (select l.id
	              from public.channel_lanes cl
	              join public.lanes l on l.id = cl.lane_id
	             where cl.channel_id = p.channel_id and l.kind = 'rule' and app.lane_rule_matches(p.id, l.rule)
	             order by cl.position
	             limit 1))
	  from public.card_placements p
	  join public.cards a on a.id = p.card_id
	 where p.channel_id = p_channel and p.archived_at is null and a.deleted_at is null;
$$;
grant execute on function pg_temp.attribution_ancienne(uuid) to authenticated, service_role;

-- Les couples sur lesquels l'ancienne et la nouvelle attribution diffèrent, pour tous les channels que le rôle courant lit (dans les deux sens).
create or replace function pg_temp.ecart_attribution_total() returns bigint language sql stable as $$
	select (select count(*) from (
	    select c.id as channel_id, x.placement_id, x.lane_id
	      from public.channels c cross join lateral pg_temp.attribution_ancienne(c.id) x where c.deleted_at is null
	    except
	    select c.id, y.placement_id, y.lane_id
	      from public.channels c cross join lateral app.lane_assignment(c.id) y where c.deleted_at is null) a)
	     + (select count(*) from (
	    select c.id, y.placement_id, y.lane_id
	      from public.channels c cross join lateral app.lane_assignment(c.id) y where c.deleted_at is null
	    except
	    select c.id, x.placement_id, x.lane_id
	      from public.channels c cross join lateral pg_temp.attribution_ancienne(c.id) x where c.deleted_at is null) b);
$$;
grant execute on function pg_temp.ecart_attribution_total() to authenticated, service_role;

insert into pg_temp_ref values
	('camille', '5eed0000-0000-4000-8000-000000000011'), ('driss', '5eed0000-0000-4000-8000-000000000012'),
	('farida', '5eed0000-0000-4000-8000-000000000013'), ('ws', '5eed0000-0000-4000-8000-000000000001'),
	('grands', '5eed0000-0000-4000-8000-000000000032'), ('prospection', '5eed0000-0000-4000-8000-000000000031');
create temporary table pg_temp_pl as
	select p.id, p.current_step_id, p.card_id, a.title
	  from public.card_placements p join public.cards a on a.id = p.card_id
	 where p.channel_id = pg_temp.id('grands') and p.archived_at is null and a.deleted_at is null;
grant select on pg_temp_pl to authenticated, service_role;
insert into pg_temp_ref select 'etape', current_step_id::text from pg_temp_pl group by current_step_id order by count(*) desc, current_step_id limit 1;
insert into pg_temp_ref select 'p_etape', id::text from pg_temp_pl where current_step_id = pg_temp.id('etape') order by id limit 1;
insert into pg_temp_ref select 'p_autre', id::text from pg_temp_pl where current_step_id <> pg_temp.id('etape') order by id limit 1;
insert into pg_temp_ref select 'carte_froide', card_id::text from pg_temp_pl where current_step_id <> pg_temp.id('etape') order by id limit 1;
insert into pg_temp_ref select 'mot', coalesce((select (regexp_match(title, '[[:alpha:]]{5,}'))[1] from pg_temp_pl order by id limit 1), 'affaire');
insert into pg_temp_ref select 'etiquette', cl.label_id::text from public.card_labels cl join pg_temp_pl l on l.card_id = cl.card_id order by cl.label_id limit 1;
insert into pg_temp_ref select 'champ_siret', id::text from public.card_common_fields where key = 'siret' and workspace_id = pg_temp.id('ws');
select ok((select count(*) from pg_temp_ref where nom in ('etape', 'p_etape', 'p_autre', 'carte_froide', 'mot', 'etiquette', 'champ_siret')) = 7,
	'0 — précondition : le seed offre une étape peuplée, deux affaires d''étapes différentes, un mot de titre, une étiquette posée et le champ commun SIRET');

-- Les affaires de « Grands comptes » qui portent un SIRET (deux) et une affaire sans événement depuis 200 jours (la « froide »), posées en propriétaire.
insert into public.card_common_field_values (card_id, field_id, workspace_id, value)
select l.card_id, pg_temp.id('champ_siret'), pg_temp.id('ws'), to_jsonb('552100554'::text) from (select card_id from pg_temp_pl order by id limit 2) l
on conflict (card_id, field_id) do update set value = excluded.value;
set local session_replication_role = replica;
update public.card_events set created_at = now() - interval '200 days' where card_id = pg_temp.id('carte_froide');
update public.cards set created_at = now() - interval '200 days' where id = pg_temp.id('carte_froide');
set local session_replication_role = origin;

create temporary table pg_temp_regles (nom text primary key, regle jsonb not null);
grant select on pg_temp_regles to authenticated, service_role;
insert into pg_temp_regles values
	('etape',     jsonb_build_object('step_id', pg_temp.ref('etape'))),
	('etiquette', jsonb_build_object('label_id', pg_temp.ref('etiquette'))),
	('recherche', jsonb_build_object('search', pg_temp.ref('mot'))),
	('froide',    '{"inactive_for_days": 180}'),
	('commun',    '{"common_fields": {"siret": {"contains": "5521"}}}'),
	('combinee',  jsonb_build_object('step_id', pg_temp.ref('etape'), 'search', pg_temp.ref('mot'))),
	('vide',      '{"search": "zzzinexistantzzz"}');

-- =============================================================================================
-- 1. La nouvelle fonction : son contrat et ses droits
-- =============================================================================================

select has_function('app', 'lane_rule_set', array['uuid', 'jsonb'], '1 — `app.lane_rule_set(channel, règle)` existe');
select is((select pg_get_userbyid(proowner)::text from pg_proc where oid = 'app.lane_rule_set(uuid, jsonb)'::regprocedure), 'postgres',
	'2 — elle appartient à `postgres`');
select ok(not has_function_privilege('anon', 'app.lane_rule_set(uuid, jsonb)', 'execute')
          and has_function_privilege('authenticated', 'app.lane_rule_set(uuid, jsonb)', 'execute')
          and has_function_privilege('service_role', 'app.lane_rule_set(uuid, jsonb)', 'execute'),
	'3 — `anon` ne l''exécute pas ; `authenticated` et `service_role` l''exécutent');
select ok(not (select p.prosecdef from pg_proc p where p.oid = 'app.lane_rule_set(uuid, jsonb)'::regprocedure),
	'4 — elle est `security invoker` : la RLS de la personne décide de ce qu''elle lit');

-- =============================================================================================
-- 2. Une règle, par ensemble ou par rattachement : les mêmes rattachements (Camille, « Grands comptes »)
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select is((select count(*) from (
        (select s from app.lane_rule_set(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = 'etape')) s
         except select p.id from public.card_placements p join public.cards a on a.id = p.card_id
          where p.channel_id = pg_temp.id('grands') and p.archived_at is null and a.deleted_at is null
            and app.lane_rule_matches(p.id, (select regle from pg_temp_regles where nom = 'etape')))
        union all
        (select p.id from public.card_placements p join public.cards a on a.id = p.card_id
          where p.channel_id = pg_temp.id('grands') and p.archived_at is null and a.deleted_at is null
            and app.lane_rule_matches(p.id, (select regle from pg_temp_regles where nom = 'etape'))
         except select s from app.lane_rule_set(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = 'etape')) s)) e), 0::bigint,
	'5 — règle « étape » : l''ensemble et le calcul par rattachement retiennent les mêmes rattachements (écart nul, dans les deux sens)');
select pg_temp.redevenir_proprietaire();

-- Les six autres règles, d'un coup : pour chacune, l'écart est nul ET l'ensemble n'est pas vide (sauf la règle « vide », qui ne retient rien).
create or replace function pg_temp.ecart_regle(n text) returns bigint language sql stable as $$
	select (select count(*) from (
	    select s from app.lane_rule_set(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = n)) s
	    except
	    select p.id from public.card_placements p join public.cards a on a.id = p.card_id
	     where p.channel_id = pg_temp.id('grands') and p.archived_at is null and a.deleted_at is null
	       and app.lane_rule_matches(p.id, (select regle from pg_temp_regles where nom = n))) a)
	     + (select count(*) from (
	    select p.id from public.card_placements p join public.cards a on a.id = p.card_id
	     where p.channel_id = pg_temp.id('grands') and p.archived_at is null and a.deleted_at is null
	       and app.lane_rule_matches(p.id, (select regle from pg_temp_regles where nom = n))
	    except
	    select s from app.lane_rule_set(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = n)) s) b);
$$;
grant execute on function pg_temp.ecart_regle(text) to authenticated, service_role;
create or replace function pg_temp.taille_regle(n text) returns bigint language sql stable as $$
	select count(*) from app.lane_rule_set(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = n));
$$;
grant execute on function pg_temp.taille_regle(text) to authenticated, service_role;

select pg_temp.endosser(pg_temp.id('camille'));
select is(pg_temp.ecart_regle('etiquette'), 0::bigint, '6 — règle « étiquette » : écart nul');
select is(pg_temp.ecart_regle('recherche'), 0::bigint, '7 — règle « recherche » : écart nul');
select is(pg_temp.ecart_regle('froide'), 0::bigint, '8 — règle « inactive_for_days » : écart nul');
select is(pg_temp.ecart_regle('commun'), 0::bigint, '9 — règle « champs communs » : écart nul');
select is(pg_temp.ecart_regle('combinee') + pg_temp.ecart_regle('vide'), 0::bigint, '10 — règle combinée (étape et recherche) et règle qui ne retient rien : écart nul');
select ok(pg_temp.taille_regle('etape') > 0 and pg_temp.taille_regle('etiquette') > 0 and pg_temp.taille_regle('recherche') > 0
          and pg_temp.taille_regle('froide') > 0 and pg_temp.taille_regle('commun') > 0 and pg_temp.taille_regle('vide') = 0,
	'11 — la preuve n''est pas creuse : chaque règle retient au moins un rattachement, sauf « vide », qui n''en retient aucun');
select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 3. La lecture n'appelle plus la fonction par rattachement (la garde structurelle de la performance)
-- =============================================================================================

select ok(pg_get_functiondef('app.lane_assignment(uuid)'::regprocedure) !~ 'lane_rule_matches'
          and pg_get_functiondef('public.lane_rule_preview(uuid, jsonb)'::regprocedure) !~ 'lane_rule_matches'
          and pg_get_functiondef('app.lane_assignment(uuid)'::regprocedure) ~ 'lane_rule_set',
	'12 — `app.lane_assignment` et `lane_rule_preview` passent par l''ensemble, non par la fonction par rattachement');

-- =============================================================================================
-- 4. Des couloirs synthétiques sur deux channels : l'attribution est identique, sous les trois rôles
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select pg_temp.garder('c_etape', public.lane_create('channel', pg_temp.id('grands'), 'rule', 'Par étape', (select regle from pg_temp_regles where nom = 'etape'))::text);
select pg_temp.garder('c_recherche', public.lane_create('channel', pg_temp.id('grands'), 'rule', 'Par recherche', (select regle from pg_temp_regles where nom = 'recherche'))::text);
select pg_temp.garder('c_froide', public.lane_create('channel', pg_temp.id('grands'), 'rule', 'Froides', (select regle from pg_temp_regles where nom = 'froide'))::text);
select pg_temp.garder('c_commun', public.lane_create('channel', pg_temp.id('grands'), 'rule', 'Avec SIRET', (select regle from pg_temp_regles where nom = 'commun'))::text);
select pg_temp.garder('c_etiquette', public.lane_create('channel', pg_temp.id('grands'), 'rule', 'Étiquetées', (select regle from pg_temp_regles where nom = 'etiquette'))::text);
select pg_temp.garder('c_manuel', public.lane_create('channel', pg_temp.id('grands'), 'manual', 'À la main')::text);
select pg_temp.garder('c_prospection', public.lane_create('channel', pg_temp.id('prospection'), 'rule', 'Prospection par étape',
	jsonb_build_object('step_id', (select current_step_id::text from public.card_placements where channel_id = pg_temp.id('prospection') and archived_at is null order by id limit 1)))::text);
select is(public.lane_place(pg_temp.id('c_manuel'), array[pg_temp.id('p_etape')]), 1, '13 — une affaire que la règle « étape » retient est rangée à la main : le manuel prime');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('camille'));
select is(pg_temp.ecart_attribution_total(), 0::bigint, '14 — Camille : l''ancienne et la nouvelle attribution rendent les mêmes couples, sur tous les channels qu''elle lit');
select is((select lane_id from app.lane_assignment(pg_temp.id('grands')) where placement_id = pg_temp.id('p_etape')), pg_temp.id('c_manuel'),
	'15 — l''affaire rangée à la main reste dans le couloir manuel, bien que la règle « étape » la retienne');
select ok((select count(*) from app.lane_assignment(pg_temp.id('grands')) where lane_id is not null) >= 3
          and (select count(distinct lane_id) from app.lane_assignment(pg_temp.id('grands')) where lane_id is not null) >= 3,
	'16 — l''attribution n''est pas creuse : au moins trois affaires rangées, dans au moins trois couloirs distincts');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('driss'));
select is(pg_temp.ecart_attribution_total(), 0::bigint, '17 — Driss (business developer) : mêmes couples, avant et après');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('farida'));
select is(pg_temp.ecart_attribution_total(), 0::bigint, '18 — Farida (lectrice) : mêmes couples, avant et après');
select is((select count(*) from app.lane_assignment(pg_temp.id('grands'))), 0::bigint,
	'19 — Farida ne lit pas « Grands comptes » : la nouvelle attribution n''y rend aucun rattachement (la RLS de la personne décide, comme avant)');
select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 5. Le départage par l'ordre du channel, et par l'identifiant à ordre égal
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select is((select lane_id from app.lane_assignment(pg_temp.id('grands')) where placement_id = pg_temp.id('p_autre')),
	(select lane_id from pg_temp.attribution_ancienne(pg_temp.id('grands')) where placement_id = pg_temp.id('p_autre')),
	'20 — une affaire retenue par plusieurs couloirs de règle va au même couloir qu''avant (le premier de l''ordre du channel)');
select lives_ok(format($$select public.lane_reorder(%L, %L, null)$$, pg_temp.ref('grands'), pg_temp.ref('c_etiquette')), '21 — Camille remonte le couloir « Étiquetées » en tête');
select is(pg_temp.ecart_attribution_total(), 0::bigint, '22 — après le changement d''ordre : toujours les mêmes couples, avant et après');
select lives_ok(format($$select public.lane_reorder(%L, %L, %L)$$, pg_temp.ref('grands'), pg_temp.ref('c_froide'), pg_temp.ref('c_manuel')), '23 — puis elle descend « Froides » après « À la main »');
select is(pg_temp.ecart_attribution_total(), 0::bigint, '24 — toujours les mêmes couples');
select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 6. L'écran et le connecteur : `board_lanes`, `board_lane_assignment` et `lane_rule_preview` disent la même chose qu'avant
-- =============================================================================================

select pg_temp.endosser(pg_temp.id('camille'));
select is((select count(*) from (
        (select lane_id, count(*)::integer from pg_temp.attribution_ancienne(pg_temp.id('grands')) where lane_id is not null group by lane_id
         except select lane_id, member_count from public.board_lanes(pg_temp.id('grands')) where member_count > 0)
        union all
        (select lane_id, member_count from public.board_lanes(pg_temp.id('grands')) where member_count > 0
         except select lane_id, count(*)::integer from pg_temp.attribution_ancienne(pg_temp.id('grands')) where lane_id is not null group by lane_id)) e), 0::bigint,
	'25 — `board_lanes` : l''effectif de chaque couloir est celui que donne l''ancienne attribution (écart nul, dans les deux sens)');
select is((select count(*) from public.board_lanes(pg_temp.id('grands'))), 6::bigint, '26 — `board_lanes` rend les six couloirs du channel, même ceux que rien ne retient');
select is((select count(*) from (
        (select placement_id, lane_id from public.board_lane_assignment(pg_temp.id('grands'))
         except select placement_id, lane_id from pg_temp.attribution_ancienne(pg_temp.id('grands')))
        union all
        (select placement_id, lane_id from pg_temp.attribution_ancienne(pg_temp.id('grands'))
         except select placement_id, lane_id from public.board_lane_assignment(pg_temp.id('grands')))) e), 0::bigint,
	'27 — `board_lane_assignment` rend les mêmes couples que l''ancienne attribution');
select is(public.lane_rule_preview(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = 'recherche')),
	(select count(*)::integer from public.card_placements p join public.cards a on a.id = p.card_id
	  where p.channel_id = pg_temp.id('grands') and p.archived_at is null and a.deleted_at is null
	    and app.lane_rule_matches(p.id, (select regle from pg_temp_regles where nom = 'recherche'))),
	'28 — `lane_rule_preview` compte la même chose que le calcul par rattachement');
select is(public.lane_rule_preview(pg_temp.id('grands'), (select regle from pg_temp_regles where nom = 'vide')), 0, '29 — une règle qui ne retient rien : l''aperçu rend zéro');
select throws_ok(format($$select public.lane_rule_preview(%L, '{"inconnue": 1}')$$, pg_temp.ref('grands')), '22023', 'invalid_rule',
	'30 — une règle aux clés inconnues est toujours refusée (`invalid_rule`)');
select throws_like(format($$select public.board_lanes(%L)$$, '00000000-0000-4000-8000-00000000dead'), '%channel_not_found%',
	'31 — un channel inexistant ou illisible est toujours un `channel_not_found`');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('driss'));
select is((select count(*) from public.board_lanes(pg_temp.id('prospection'))), 1::bigint, '32 — Driss lit « Prospection » : son couloir de règle y est');
select ok((select member_count from public.board_lanes(pg_temp.id('prospection')) where lane_id = pg_temp.id('c_prospection')) > 0, '33 — et il retient au moins une affaire');
select pg_temp.redevenir_proprietaire();

select pg_temp.endosser(pg_temp.id('farida'));
select throws_like(format($$select public.board_lanes(%L)$$, pg_temp.ref('grands')), '%channel_not_found%',
	'34 — Farida ne lit pas « Grands comptes » : `board_lanes` y est refusé, comme avant');
select pg_temp.redevenir_proprietaire();

-- La nouvelle attribution tient aussi sans aucun couloir de règle (le cas de la production aujourd'hui) : rien ne change.
delete from public.lanes;
select pg_temp.endosser(pg_temp.id('camille'));
select is(pg_temp.ecart_attribution_total(), 0::bigint, '35 — sans aucun couloir : les mêmes couples, avant et après (aucun rattachement n''est rangé)');
select pg_temp.redevenir_proprietaire();

select * from finish();
rollback;
