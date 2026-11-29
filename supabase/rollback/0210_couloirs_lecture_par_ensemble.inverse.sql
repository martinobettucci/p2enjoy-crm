-- @spec CRM-130 (docs/BACKLOG.md) — tranche T4 : le retour arrière de la migration `0210` (docs/INCONSISTENCY_REPORT.md INC-381)
--
-- HORS DU RUNNER, comme `supabase/rollback/0209_couloirs.inverse.sql` : rend leur définition d'avant (celle de la `0209`, à la lettre) à
-- `app.lane_assignment`, `public.board_lanes` et `public.lane_rule_preview`, puis retire `app.lane_rule_set`. Aucune donnée n'est touchée.
-- Les lectures redeviennent correctes mais lentes (≈ 31 s sur un channel de cent affaires et cinq couloirs de règle).

begin;

create or replace function app.lane_assignment(p_channel uuid)
returns table (placement_id uuid, lane_id uuid)
language sql
stable
set search_path = ''
as $$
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
	select l.id, l.name, l.kind, l.scope, cl.position, cl.collapsed, l.scope <> 'channel',
	       app.lane_channel_count(l.id),
	       (select pg_catalog.count(*)::integer from app.lane_assignment(p_channel) a where a.lane_id = l.id)
	  from public.channel_lanes cl
	  join public.lanes l on l.id = cl.lane_id
	 where cl.channel_id = p_channel
	 order by cl.position, l.id;
end;
$$;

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
	return (select pg_catalog.count(*)::integer
	          from public.card_placements p
	          join public.cards a on a.id = p.card_id
	         where p.channel_id = p_channel and p.archived_at is null and a.deleted_at is null
	           and app.lane_rule_matches(p.id, p_rule));
end;
$$;

drop function if exists app.lane_rule_set(uuid, jsonb);

commit;
