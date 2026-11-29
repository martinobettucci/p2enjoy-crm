-- @spec CRM-130 (docs/BACKLOG.md) — tranche T4 : la lecture des couloirs d'un channel s'évalue PAR ENSEMBLE, une fois par règle
-- @spec docs/SPEC-couloirs.md §5.1 (la règle de départage, inchangée), §5.2 et §5.3 (une réponse, pour l'écran et pour le connecteur) ;
--       docs/SCHEMA.md « Migration `0210` » ; docs/PROD_MIGRATIONS.md §2.90 ; docs/INCONSISTENCY_REPORT.md INC-381 ; docs/JOURNAL.md décision 1054
--
-- POURQUOI. `app.lane_assignment` appelait `app.lane_rule_matches` UNE FOIS PAR COUPLE (rattachement, couloir de règle), et chaque appel
-- relisait la carte sous la RLS de l'appelant : MESURÉ (2026-11-29, `psql`, rôle `authenticated`), un appel isolé coûte 5,5 ms parce que le
-- sous-plan haché de la RLS se réinitialise à chaque appel, contre 24 ms pour UNE passe sur les 28 rattachements. Et `board_lanes` recalculait
-- l'attribution entière pour CHAQUE couloir. Un channel de cent affaires et cinq couloirs de règle : `board_lanes` 31,6 s et
-- `board_lane_assignment` 31,4 s ; le channel de démonstration « Couloirs » (10 affaires, quatre couloirs) : 880 ms ; sans couloir : 4 ms.
-- En production aucun couloir n'existe : le défaut naissait à la première règle créée.
--
-- CE QUI CHANGE. (1) `app.lane_rule_set(channel, règle)` rend les rattachements du channel qu'une règle retient, PAR UNE REQUÊTE — les mêmes
-- prédicats que `app.lane_rule_matches`, qui reste la référence par rattachement (la preuve pgTAP `0196` les compare). (2) `app.lane_assignment`
-- évalue chaque couloir de règle une fois, puis départage (le manuel prime, puis l'ordre du channel, puis l'identifiant du couloir — un ordre
-- total, là où l'ancien ne départageait pas deux rangs égaux). (3) `board_lanes` calcule l'attribution UNE fois et en tire l'effectif de chaque
-- couloir. (4) `lane_rule_preview` compte la règle par ensemble. MESURÉ après, sur les mêmes cas : cent affaires et cinq règles, 152 ms et
-- 135 ms ; « Couloirs », 79 ms ; l'attribution et les effectifs sont IDENTIQUES à ceux d'avant (écart nul dans les deux sens).
--
-- AUCUNE signature publique ne change, aucune table, aucun droit : les types générés restent ceux d'avant.
-- sans effet de types : aucune signature publique, table ni colonne ne change ; `app.lane_rule_set` est dans le schéma `app`, que le contrat de types n'expose pas (`npm run types:check` vert).
--
-- Retour arrière : `supabase/rollback/0210_couloirs_lecture_par_ensemble.inverse.sql` (hors du runner) — rend leur définition d'avant à
-- `app.lane_assignment`, `board_lanes` et `lane_rule_preview`, et retire `app.lane_rule_set`.

-- Les rattachements actifs d'un channel qu'une règle retient. `security invoker`, comme `app.lane_rule_matches` : la RLS de la personne décide de
-- ce qu'elle lit — mais UNE fois pour la requête, non une fois par rattachement. Les prédicats sont ceux de `app.lane_rule_matches` (étape,
-- étiquette, recherche, champs communs, `inactive_for_days`), à la lettre.
create or replace function app.lane_rule_set(p_channel uuid, p_rule jsonb)
returns setof uuid
language sql
stable
set search_path = ''
as $$
	select p.id
	  from public.card_placements p
	  join public.cards a on a.id = p.card_id
	 where p.channel_id = p_channel and p.archived_at is null and a.deleted_at is null
	   and (p_rule ->> 'step_id' is null or p.current_step_id = (p_rule ->> 'step_id')::uuid)
	   and (p_rule ->> 'label_id' is null or exists (
	        select 1 from public.card_labels cl where cl.card_id = a.id and cl.label_id = (p_rule ->> 'label_id')::uuid))
	   and (p_rule ->> 'search' is null
	        or a.search_tsv @@ pg_catalog.plainto_tsquery('app.francais_sans_accent'::regconfig, p_rule ->> 'search'))
	   and (not p_rule ? 'common_fields'
	        or app.card_common_filters_match(a.id, p_rule -> 'common_fields', coalesce(p_rule ->> 'time_zone', 'UTC')))
	   and (not p_rule ? 'inactive_for_days'
	        or coalesce((select max(e.created_at) from public.card_events e where e.card_id = a.id), a.created_at)
	           <= pg_catalog.now() - pg_catalog.make_interval(days => (p_rule ->> 'inactive_for_days')::integer));
$$;

alter function app.lane_rule_set(uuid, jsonb) owner to postgres;
revoke all on function app.lane_rule_set(uuid, jsonb) from public, anon;
grant execute on function app.lane_rule_set(uuid, jsonb) to authenticated, service_role;

comment on function app.lane_rule_set(uuid, jsonb) is
	'CRM-130 T4 (INC-381) — les rattachements actifs du channel qu''une règle de couloir retient, par une requête ; mêmes prédicats que app.lane_rule_matches (la référence par rattachement).';

-- La règle de départage (§5.1, décision 863), inchangée : le couloir MANUEL du rattachement prime ; sinon le premier couloir AUTOMATIQUE, dans
-- l'ordre du channel, dont la règle le retient ; sinon hors couloir (`lane_id` nul). Chaque règle est évaluée UNE fois, par ensemble.
create or replace function app.lane_assignment(p_channel uuid)
returns table (placement_id uuid, lane_id uuid)
language sql
stable
set search_path = ''
as $$
	with regles as (
	    select cl.position, l.id as lane_id, l.rule
	      from public.channel_lanes cl
	      join public.lanes l on l.id = cl.lane_id
	     where cl.channel_id = p_channel and l.kind = 'rule'),
	retenus as materialized (
	    select s.placement as placement_id, r.lane_id, r.position
	      from regles r
	     cross join lateral app.lane_rule_set(p_channel, r.rule) as s(placement)),
	premiers as (
	    select distinct on (f.placement_id) f.placement_id, f.lane_id
	      from retenus f
	     order by f.placement_id, f.position, f.lane_id)
	select p.id,
	       coalesce(
	           (select m.lane_id
	              from public.lane_members m
	              join public.channel_lanes cl on cl.lane_id = m.lane_id and cl.channel_id = p.channel_id
	             where m.placement_id = p.id
	             limit 1),
	           (select f.lane_id from premiers f where f.placement_id = p.id))
	  from public.card_placements p
	  join public.cards a on a.id = p.card_id
	 where p.channel_id = p_channel and p.archived_at is null and a.deleted_at is null;
$$;

-- L'effectif de chaque couloir se tire d'UNE attribution, non d'une par couloir.
create or replace function public.board_lanes(p_channel uuid)
returns table (
	lane_id       uuid,
	name          text,
	kind          text,
	scope         text,
	"position"    numeric,
	collapsed     boolean,
	is_imported   boolean,
	channel_count integer,
	member_count  integer)
language plpgsql
stable
set search_path = ''
as $$
begin
	perform app.lane_exiger_channel(p_channel);
	return query
	with attribution as materialized (select x.lane_id from app.lane_assignment(p_channel) x)
	select l.id, l.name, l.kind, l.scope, cl.position, cl.collapsed, l.scope <> 'channel',
	       app.lane_channel_count(l.id),
	       (select pg_catalog.count(*)::integer from attribution a where a.lane_id = l.id)
	  from public.channel_lanes cl
	  join public.lanes l on l.id = cl.lane_id
	 where cl.channel_id = p_channel
	 order by cl.position, l.id;
end;
$$;

-- L'aperçu compte la règle par ensemble.
create or replace function public.lane_rule_preview(p_channel uuid, p_rule jsonb)
returns integer
language plpgsql
stable
set search_path = ''
as $$
declare
	v_fuseau text;
begin
	perform app.lane_exiger_channel(p_channel);
	if p_rule is null or not app.lane_rule_valid(p_rule) then
		raise exception 'invalid_rule' using errcode = '22023';
	end if;
	v_fuseau := coalesce(p_rule ->> 'time_zone', 'UTC');
	if not exists (select 1 from pg_catalog.pg_timezone_names z where z.name = v_fuseau) then
		raise exception 'invalid_rule' using errcode = '22023';
	end if;
	return (select pg_catalog.count(*)::integer from app.lane_rule_set(p_channel, p_rule));
end;
$$;
