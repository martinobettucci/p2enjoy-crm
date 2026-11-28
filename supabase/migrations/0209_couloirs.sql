-- @spec CRM-130 (docs/BACKLOG.md) — tranche T1 : les couloirs du board d'un channel, en base
-- @spec docs/SPEC-couloirs.md §3 (la règle, ses clés fermées), §4 (les trois tables), §5 (le calcul en base, les fonctions,
--       leurs signatures et leurs refus : §5.4), §5.5 (le déplacement d'un track), §8 (qui lit, qui écrit) ;
--       docs/SCHEMA.md « Migration `0209` » ; docs/PROD_MIGRATIONS.md ; docs/JOURNAL.md décisions 860 à 864, 1007, 1009, 1028
--
-- TROIS TABLES, DOUZE FONCTIONS, ET TOUTES LES RÈGLES EN BASE (`CLAUDE.md` §10) : l'appartenance d'une affaire à un couloir est
-- CALCULÉE ici, une fois, pour l'écran et pour le connecteur (décision 864) ; l'exclusivité d'un rattachement dans un seul
-- couloir manuel d'un channel est tenue par un déclencheur, non par l'écran ; la lecture directe passe par la RLS, les
-- écritures par les fonctions, qui vérifient le droit de l'appelant en tête.
--
-- Retour arrière : `supabase/rollback/0209_couloirs.inverse.sql` (hors du runner) — retire les trois tables, les fonctions et
-- rend à `move_track` sa définition d'avant.

-- =============================================================================================
-- 1. La règle d'un couloir automatique — §3
-- =============================================================================================

-- Clés fermées, en anglais (docs/DAT.md §12 bis) ; les clés de tri et de sommeil de la vue liste n'existent pas ici. Au moins
-- un critère est exigé : une règle vide retiendrait tout. Le reste est celui du moteur des vues (`saved_view_filters_valid`).
create or replace function app.lane_rule_valid(p_rule jsonb)
returns boolean
language sql
immutable
set search_path = ''
as $$
	select pg_catalog.jsonb_typeof(p_rule) = 'object'
	   and not exists (
	       select 1 from pg_catalog.jsonb_object_keys(p_rule) k
	        where k not in ('step_id', 'label_id', 'search', 'common_fields', 'time_zone', 'inactive_for_days'))
	   and (p_rule ? 'step_id' or p_rule ? 'label_id' or p_rule ? 'search' or p_rule ? 'common_fields' or p_rule ? 'inactive_for_days')
	   and (not p_rule ? 'inactive_for_days'
	        or case when pg_catalog.jsonb_typeof(p_rule -> 'inactive_for_days') = 'number'
	                 and (p_rule ->> 'inactive_for_days') ~ '^[0-9]{1,4}$'
	                then (p_rule ->> 'inactive_for_days')::integer between 1 and 3650
	                else false end)
	   and app.saved_view_filters_valid(p_rule - 'inactive_for_days');
$$;

alter function app.lane_rule_valid(jsonb) owner to postgres;
revoke all on function app.lane_rule_valid(jsonb) from public, anon;
grant execute on function app.lane_rule_valid(jsonb) to authenticated, service_role;

-- Une règle retient-elle ce rattachement ? Mêmes prédicats que `public.export_cards` (étape, étiquette, recherche, champs
-- communs) et la clé `inactive_for_days` : une affaire « froide » est sans événement (`card_events`) depuis ce nombre de jours,
-- à défaut depuis sa création (décision 1009, point 4). `security invoker` : la RLS de l'appelant décide de ce qu'il lit.
create or replace function app.lane_rule_matches(p_placement uuid, p_rule jsonb)
returns boolean
language sql
stable
set search_path = ''
as $$
	select exists (
	    select 1
	      from public.card_placements p
	      join public.cards a on a.id = p.card_id
	     where p.id = p_placement
	       and (p_rule ->> 'step_id' is null or p.current_step_id = (p_rule ->> 'step_id')::uuid)
	       and (p_rule ->> 'label_id' is null or exists (
	            select 1 from public.card_labels cl where cl.card_id = a.id and cl.label_id = (p_rule ->> 'label_id')::uuid))
	       and (p_rule ->> 'search' is null
	            or a.search_tsv @@ pg_catalog.plainto_tsquery('app.francais_sans_accent'::regconfig, p_rule ->> 'search'))
	       and (not p_rule ? 'common_fields'
	            or app.card_common_filters_match(a.id, p_rule -> 'common_fields', coalesce(p_rule ->> 'time_zone', 'UTC')))
	       and (not p_rule ? 'inactive_for_days'
	            or coalesce((select max(e.created_at) from public.card_events e where e.card_id = a.id), a.created_at)
	               <= pg_catalog.now() - pg_catalog.make_interval(days => (p_rule ->> 'inactive_for_days')::integer)));
$$;

alter function app.lane_rule_matches(uuid, jsonb) owner to postgres;
revoke all on function app.lane_rule_matches(uuid, jsonb) from public, anon;
grant execute on function app.lane_rule_matches(uuid, jsonb) to authenticated, service_role;

-- =============================================================================================
-- 2. Les tables — §4
-- =============================================================================================

create table if not exists public.lanes (
	id           uuid        primary key default gen_random_uuid(),
	workspace_id uuid        not null references public.workspaces (id) on delete cascade,
	scope        text        not null,
	channel_id   uuid,
	track_id     uuid,
	kind         text        not null,
	name         text        not null,
	rule         jsonb,
	created_by   uuid        references public.profiles (id) on delete set null,
	created_at   timestamptz not null default now(),
	updated_at   timestamptz not null default now(),
	constraint lanes_channel_fkey foreign key (channel_id, workspace_id)
		references public.channels (id, workspace_id) on delete cascade deferrable,
	constraint lanes_track_fkey foreign key (track_id, workspace_id)
		references public.tracks (id, workspace_id) on delete cascade deferrable,
	constraint lanes_scope_check check (scope in ('channel', 'track', 'workspace')),
	constraint lanes_kind_check check (kind in ('rule', 'manual')),
	constraint lanes_target_check check (
		(scope = 'channel' and channel_id is not null and track_id is null)
		or (scope = 'track' and track_id is not null and channel_id is null)
		or (scope = 'workspace' and channel_id is null and track_id is null)),
	constraint lanes_rule_check check (
		(kind = 'rule' and rule is not null and app.lane_rule_valid(rule)) or (kind = 'manual' and rule is null)),
	constraint lanes_name_check check (app.btrim_blancs(name) <> '' and pg_catalog.char_length(app.btrim_blancs(name)) <= 60)
);

-- Un nom par cible, sans tenir compte de la casse ni des blancs superflus (§4.1).
create unique index if not exists lanes_channel_name_key
	on public.lanes (channel_id, lower(app.btrim_blancs(name))) where scope = 'channel';
create unique index if not exists lanes_track_name_key
	on public.lanes (track_id, lower(app.btrim_blancs(name))) where scope = 'track';
create unique index if not exists lanes_workspace_name_key
	on public.lanes (workspace_id, lower(app.btrim_blancs(name))) where scope = 'workspace';
create index if not exists lanes_workspace_idx on public.lanes (workspace_id, scope);

comment on table public.lanes is
	'CRM-130 — docs/SPEC-couloirs.md §4.1. Un couloir du board d''un channel : purement visuel, par règle (`kind = rule`) ou par '
	'sélection (`kind = manual`) ; de portée `channel`, `track` ou `workspace`.';

create table if not exists public.channel_lanes (
	channel_id   uuid        not null,
	lane_id      uuid        not null references public.lanes (id) on delete cascade,
	workspace_id uuid        not null,
	position     numeric     not null,
	collapsed    boolean     not null default false,
	primary key (channel_id, lane_id),
	constraint channel_lanes_channel_fkey foreign key (channel_id, workspace_id)
		references public.channels (id, workspace_id) on delete cascade deferrable
);
create index if not exists channel_lanes_lane_idx on public.channel_lanes (lane_id);

comment on table public.channel_lanes is
	'CRM-130 — docs/SPEC-couloirs.md §4.2. Le lien d''un couloir à un channel, son rang et son état replié, propres au channel.';

create table if not exists public.lane_members (
	lane_id      uuid        not null references public.lanes (id) on delete cascade,
	placement_id uuid        not null references public.card_placements (id) on delete cascade,
	workspace_id uuid        not null,
	created_by   uuid        references public.profiles (id) on delete set null,
	created_at   timestamptz not null default now(),
	primary key (lane_id, placement_id)
);
create index if not exists lane_members_placement_idx on public.lane_members (placement_id);

comment on table public.lane_members is
	'CRM-130 — docs/SPEC-couloirs.md §4.3. Les rattachements rangés à la main dans un couloir manuel ; un rattachement est dans '
	'un seul couloir manuel parmi ceux de son channel.';

-- =============================================================================================
-- 3. Déclencheurs — les invariants que l'écran ne garde pas
-- =============================================================================================

-- Avant l'écriture d'un couloir : l'espace est celui du channel ou du track (le client ne l'envoie pas) ; la portée, la nature,
-- la cible et l'espace ne changent plus — sauf sous le drapeau de `move_track`, qui déplace l'espace entier d'un track.
create or replace function app.lanes_avant()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
	if tg_op = 'INSERT' then
		if new.scope = 'channel' then
			new.workspace_id := (select c.workspace_id from public.channels c where c.id = new.channel_id);
		elsif new.scope = 'track' then
			new.workspace_id := (select t.workspace_id from public.tracks t where t.id = new.track_id);
		end if;
		new.created_by := coalesce((select auth.uid()), new.created_by);
		new.created_at := pg_catalog.now();
	else
		if pg_catalog.current_setting('app.track_move', true) is distinct from 'on' then
			new.workspace_id := old.workspace_id;
		end if;
		if new.scope is distinct from old.scope or new.kind is distinct from old.kind
		   or new.channel_id is distinct from old.channel_id or new.track_id is distinct from old.track_id then
			raise exception 'lane_immutable' using errcode = '22023';
		end if;
		new.created_by := old.created_by;
		new.created_at := old.created_at;
	end if;
	new.updated_at := pg_catalog.now();
	return new;
end;
$$;

drop trigger if exists lanes_avant on public.lanes;
create trigger lanes_avant
	before insert or update on public.lanes
	for each row execute function app.lanes_avant();

-- Un couloir de portée `channel` reçoit son lien à sa création, en dernière position (§4.2).
create or replace function app.lanes_apres_creation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
	if new.scope = 'channel' then
		insert into public.channel_lanes (channel_id, lane_id, workspace_id, position)
		values (new.channel_id, new.id, new.workspace_id,
		        coalesce((select max(cl.position) from public.channel_lanes cl where cl.channel_id = new.channel_id), 0) + 1);
	end if;
	return new;
end;
$$;

drop trigger if exists lanes_apres_creation on public.lanes;
create trigger lanes_apres_creation
	after insert on public.lanes
	for each row execute function app.lanes_apres_creation();

-- Avant l'écriture d'un lien : l'espace est celui du channel, et la portée du couloir commande où il se lie (§4.2).
create or replace function app.channel_lanes_avant()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lane    public.lanes%rowtype;
	v_channel public.channels%rowtype;
begin
	if tg_op = 'UPDATE' then
		if pg_catalog.current_setting('app.track_move', true) is distinct from 'on' then
			new.workspace_id := old.workspace_id;
		end if;
		new.channel_id := old.channel_id;
		new.lane_id := old.lane_id;
		return new;
	end if;
	select * into v_lane from public.lanes l where l.id = new.lane_id;
	select * into v_channel from public.channels c where c.id = new.channel_id;
	if v_lane.id is null or v_channel.id is null then
		raise exception 'lane_scope_mismatch' using errcode = '22023';
	end if;
	new.workspace_id := v_channel.workspace_id;
	if (v_lane.scope = 'channel' and v_lane.channel_id is distinct from new.channel_id)
	   or (v_lane.scope = 'track' and v_lane.track_id is distinct from v_channel.track_id)
	   or (v_lane.scope = 'workspace' and v_lane.workspace_id is distinct from v_channel.workspace_id) then
		raise exception 'lane_scope_mismatch' using errcode = '22023';
	end if;
	return new;
end;
$$;

drop trigger if exists channel_lanes_avant on public.channel_lanes;
create trigger channel_lanes_avant
	before insert or update on public.channel_lanes
	for each row execute function app.channel_lanes_avant();

-- Avant l'écriture d'un membre : seul un couloir manuel en a ; le rattachement est d'un channel que le couloir paraît ;
-- et l'EXCLUSIVITÉ (§4.3) — le rattachement quitte tout autre couloir manuel lié à son channel, dans la même instruction.
create or replace function app.lane_members_avant()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lane    public.lanes%rowtype;
	v_channel uuid;
begin
	if tg_op = 'UPDATE' then
		if pg_catalog.current_setting('app.track_move', true) is distinct from 'on' then
			new.workspace_id := old.workspace_id;
		end if;
		new.lane_id := old.lane_id;
		new.placement_id := old.placement_id;
		return new;
	end if;
	select * into v_lane from public.lanes l where l.id = new.lane_id;
	if v_lane.kind is distinct from 'manual' then
		raise exception 'not_manual' using errcode = '22023';
	end if;
	select p.channel_id into v_channel from public.card_placements p where p.id = new.placement_id;
	if v_channel is null
	   or not exists (select 1 from public.channel_lanes cl where cl.lane_id = new.lane_id and cl.channel_id = v_channel) then
		raise exception 'placement_not_linked' using errcode = '22023';
	end if;
	new.workspace_id := v_lane.workspace_id;
	new.created_by := coalesce((select auth.uid()), new.created_by);
	new.created_at := pg_catalog.now();
	delete from public.lane_members m
	 where m.placement_id = new.placement_id
	   and m.lane_id <> new.lane_id
	   and exists (select 1 from public.channel_lanes cl where cl.lane_id = m.lane_id and cl.channel_id = v_channel);
	return new;
end;
$$;

drop trigger if exists lane_members_avant on public.lane_members;
create trigger lane_members_avant
	before insert or update on public.lane_members
	for each row execute function app.lane_members_avant();

-- Un rattachement qui change de channel perd tous ses membres : il repart sans couloir manuel (§4.3).
create or replace function app.card_placements_change_de_channel()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
	delete from public.lane_members m where m.placement_id = new.id;
	return null;
end;
$$;

drop trigger if exists card_placements_lane_members_channel on public.card_placements;
create trigger card_placements_lane_members_channel
	after update of channel_id on public.card_placements
	for each row when (old.channel_id is distinct from new.channel_id)
	execute function app.card_placements_change_de_channel();

alter function app.lanes_avant() owner to postgres;
alter function app.lanes_apres_creation() owner to postgres;
alter function app.channel_lanes_avant() owner to postgres;
alter function app.lane_members_avant() owner to postgres;
alter function app.card_placements_change_de_channel() owner to postgres;
revoke all on function app.lanes_avant() from public, anon, authenticated;
revoke all on function app.lanes_apres_creation() from public, anon, authenticated;
revoke all on function app.channel_lanes_avant() from public, anon, authenticated;
revoke all on function app.lane_members_avant() from public, anon, authenticated;
revoke all on function app.card_placements_change_de_channel() from public, anon, authenticated;

-- =============================================================================================
-- 4. Droits — la RLS en lecture, les fonctions en écriture (`CLAUDE.md` §10) — §8
-- =============================================================================================

alter table public.lanes enable row level security;
alter table public.channel_lanes enable row level security;
alter table public.lane_members enable row level security;

-- Lire un couloir : qui lit son channel, son track, ou qui est membre de l'espace (§8).
drop policy if exists lanes_lecture on public.lanes;
create policy lanes_lecture on public.lanes
	for select to authenticated
	using ((scope = 'channel' and app.can_read_channel(channel_id))
	       or (scope = 'track' and app.can_read_track(track_id))
	       or (scope = 'workspace' and app.is_workspace_member(workspace_id)));

drop policy if exists channel_lanes_lecture on public.channel_lanes;
create policy channel_lanes_lecture on public.channel_lanes
	for select to authenticated
	using (app.can_read_channel(channel_id));

-- Lire un membre : qui lit le rattachement (la RLS de `card_placements` s'applique à la sous-requête).
drop policy if exists lane_members_lecture on public.lane_members;
create policy lane_members_lecture on public.lane_members
	for select to authenticated
	using (exists (select 1 from public.card_placements p where p.id = placement_id));

revoke all on public.lanes, public.channel_lanes, public.lane_members from public, anon, authenticated;
grant select on public.lanes, public.channel_lanes, public.lane_members to authenticated;
grant all on public.lanes, public.channel_lanes, public.lane_members to service_role;

-- =============================================================================================
-- 5. Le calcul de l'appartenance et les lectures — §5.1, §5.2
-- =============================================================================================

-- Le nombre de channels qui utilisent un couloir, SANS filtre de lecture : un nombre, jamais un nom (§5.4).
create or replace function app.lane_channel_count(p_lane uuid)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
	select pg_catalog.count(*)::integer from public.channel_lanes cl where cl.lane_id = p_lane;
$$;

alter function app.lane_channel_count(uuid) owner to postgres;
revoke all on function app.lane_channel_count(uuid) from public, anon;
grant execute on function app.lane_channel_count(uuid) to authenticated, service_role;

-- La règle de départage (§5.1, décision 863) : le couloir MANUEL du rattachement prime ; sinon le premier couloir
-- AUTOMATIQUE, dans l'ordre du channel, dont la règle le retient ; sinon hors couloir (`lane_id` nul).
-- `security invoker` : la RLS de la personne décide de ce qu'elle lit.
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

alter function app.lane_assignment(uuid) owner to postgres;
revoke all on function app.lane_assignment(uuid) from public, anon;
grant execute on function app.lane_assignment(uuid) to authenticated, service_role;

-- Un channel illisible et un channel inexistant se confondent : `404 channel_not_found`, comme `export_cards`.
create or replace function app.lane_exiger_channel(p_channel uuid)
returns uuid
language plpgsql
stable
set search_path = ''
as $$
declare
	v_espace uuid;
begin
	select c.workspace_id into v_espace from public.channels c where c.id = p_channel and c.deleted_at is null;
	if v_espace is null then
		perform app.raise_http_error(404, 'channel_not_found');
	end if;
	return v_espace;
end;
$$;

alter function app.lane_exiger_channel(uuid) owner to postgres;
revoke all on function app.lane_exiger_channel(uuid) from public, anon;
grant execute on function app.lane_exiger_channel(uuid) to authenticated, service_role;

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

create or replace function public.board_lane_assignment(p_channel uuid)
returns table (placement_id uuid, lane_id uuid)
language plpgsql
stable
set search_path = ''
as $$
begin
	perform app.lane_exiger_channel(p_channel);
	return query select a.placement_id, a.lane_id from app.lane_assignment(p_channel) a;
end;
$$;

-- Le nombre de rattachements du channel qu'une règle retiendrait : l'aperçu du formulaire (§7.2).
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

-- Les couloirs généraux que ce channel peut importer et n'a pas encore liés (§7.4).
create or replace function public.lane_import_candidates(p_channel uuid)
returns table (lane_id uuid, name text, kind text, scope text, channel_count integer)
language plpgsql
stable
set search_path = ''
as $$
declare
	v_track uuid;
	v_espace uuid;
begin
	v_espace := app.lane_exiger_channel(p_channel);
	select c.track_id into v_track from public.channels c where c.id = p_channel;
	return query
	select l.id, l.name, l.kind, l.scope, app.lane_channel_count(l.id)
	  from public.lanes l
	 where ((l.scope = 'track' and l.track_id = v_track) or (l.scope = 'workspace' and l.workspace_id = v_espace))
	   and not exists (select 1 from public.channel_lanes cl where cl.lane_id = l.id and cl.channel_id = p_channel)
	 order by l.scope, pg_catalog.lower(l.name), l.id;
end;
$$;

-- =============================================================================================
-- 6. Les écritures — §5.4 (`security definer` ; le droit de l'appelant se vérifie en tête)
-- =============================================================================================

-- Le droit d'écrire un couloir d'une portée donnée sur une cible : administrateur de l'espace, ou — portée `channel` seulement —
-- qui écrit les affaires du channel (décision 1009, point 3). Un refus est `42501` ; une cible illisible, `404`.
create or replace function app.lane_exiger_droit(p_scope text, p_channel uuid, p_track uuid, p_workspace uuid)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
	if p_scope = 'channel' then
		if not app.can_read_channel(p_channel) then
			perform app.raise_http_error(404, 'channel_not_found');
		end if;
		if not (app.is_workspace_admin(p_workspace) or app.can_write_channel(p_channel)) then
			raise exception 'not_allowed' using errcode = '42501';
		end if;
	elsif p_scope = 'track' then
		if not app.can_read_track(p_track) then
			perform app.raise_http_error(404, 'track_not_found');
		end if;
		if not app.is_workspace_admin(p_workspace) then
			raise exception 'not_allowed' using errcode = '42501';
		end if;
	else
		if not app.is_workspace_member(p_workspace) then
			perform app.raise_http_error(404, 'workspace_not_found');
		end if;
		if not app.is_workspace_admin(p_workspace) then
			raise exception 'not_allowed' using errcode = '42501';
		end if;
	end if;
end;
$$;

alter function app.lane_exiger_droit(text, uuid, uuid, uuid) owner to postgres;
revoke all on function app.lane_exiger_droit(text, uuid, uuid, uuid) from public, anon;
grant execute on function app.lane_exiger_droit(text, uuid, uuid, uuid) to authenticated, service_role;

-- La règle d'un couloir : valide (clés fermées, au moins un critère) et un fuseau que PostgreSQL connaît.
create or replace function app.lane_exiger_regle(p_rule jsonb)
returns void
language plpgsql
stable
set search_path = ''
as $$
begin
	if p_rule is null or not app.lane_rule_valid(p_rule)
	   or not exists (select 1 from pg_catalog.pg_timezone_names z where z.name = coalesce(p_rule ->> 'time_zone', 'UTC')) then
		raise exception 'invalid_rule' using errcode = '22023';
	end if;
end;
$$;

alter function app.lane_exiger_regle(jsonb) owner to postgres;
revoke all on function app.lane_exiger_regle(jsonb) from public, anon;
grant execute on function app.lane_exiger_regle(jsonb) to authenticated, service_role;

create or replace function public.lane_create(
	p_scope      text,
	p_target     uuid,
	p_kind       text,
	p_name       text,
	p_rule       jsonb default null,
	p_placements uuid[] default '{}'::uuid[])
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_espace   uuid;
	v_channel  uuid;
	v_track    uuid;
	v_id       uuid;
begin
	if p_scope is null or p_scope not in ('channel', 'track', 'workspace') then
		raise exception 'invalid_scope' using errcode = '22023';
	end if;
	if p_kind is null or p_kind not in ('rule', 'manual') then
		raise exception 'invalid_kind' using errcode = '22023';
	end if;
	if p_scope = 'channel' then
		select c.workspace_id into v_espace from public.channels c where c.id = p_target and c.deleted_at is null;
		v_channel := p_target;
	elsif p_scope = 'track' then
		select t.workspace_id into v_espace from public.tracks t where t.id = p_target and t.deleted_at is null;
		v_track := p_target;
	else
		select w.id into v_espace from public.workspaces w where w.id = p_target;
	end if;
	if v_espace is null then
		perform app.raise_http_error(404, case p_scope when 'channel' then 'channel_not_found'
		                                               when 'track' then 'track_not_found' else 'workspace_not_found' end);
	end if;
	perform app.lane_exiger_droit(p_scope, v_channel, v_track, v_espace);
	if p_name is null or app.btrim_blancs(p_name) = '' or pg_catalog.char_length(app.btrim_blancs(p_name)) > 60 then
		raise exception 'invalid_name' using errcode = '22023';
	end if;
	if p_kind = 'rule' then
		perform app.lane_exiger_regle(p_rule);
	elsif p_rule is not null then
		raise exception 'rule_on_manual_lane' using errcode = '22023';
	end if;
	if pg_catalog.cardinality(coalesce(p_placements, '{}'::uuid[])) > 0 and (p_kind <> 'manual' or p_scope <> 'channel') then
		raise exception 'placement_not_in_channel' using errcode = '22023';
	end if;
	begin
		insert into public.lanes (workspace_id, scope, channel_id, track_id, kind, name, rule)
		values (v_espace, p_scope, v_channel, v_track, p_kind, app.btrim_blancs(p_name), case when p_kind = 'rule' then p_rule end)
		returning id into v_id;
	exception when unique_violation then
		raise exception 'lane_name_taken' using errcode = '23505';
	end;
	if pg_catalog.cardinality(coalesce(p_placements, '{}'::uuid[])) > 0 then
		perform public.lane_place(v_id, p_placements);
	end if;
	return v_id;
end;
$$;

create or replace function public.lane_update(p_lane uuid, p_name text default null, p_rule jsonb default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lane public.lanes%rowtype;
begin
	select * into v_lane from public.lanes l where l.id = p_lane;
	if v_lane.id is null or not (
	       (v_lane.scope = 'channel' and app.can_read_channel(v_lane.channel_id))
	       or (v_lane.scope = 'track' and app.can_read_track(v_lane.track_id))
	       or (v_lane.scope = 'workspace' and app.is_workspace_member(v_lane.workspace_id))) then
		perform app.raise_http_error(404, 'lane_not_found');
	end if;
	perform app.lane_exiger_droit(v_lane.scope, v_lane.channel_id, v_lane.track_id, v_lane.workspace_id);
	if p_name is not null and (app.btrim_blancs(p_name) = '' or pg_catalog.char_length(app.btrim_blancs(p_name)) > 60) then
		raise exception 'invalid_name' using errcode = '22023';
	end if;
	if p_rule is not null then
		if v_lane.kind <> 'rule' then
			raise exception 'rule_on_manual_lane' using errcode = '22023';
		end if;
		perform app.lane_exiger_regle(p_rule);
	end if;
	begin
		update public.lanes
		   set name = coalesce(app.btrim_blancs(p_name), name),
		       rule = coalesce(p_rule, rule)
		 where id = p_lane;
	exception when unique_violation then
		raise exception 'lane_name_taken' using errcode = '23505';
	end;
end;
$$;

create or replace function public.lane_delete(p_lane uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lane public.lanes%rowtype;
begin
	select * into v_lane from public.lanes l where l.id = p_lane;
	if v_lane.id is null or not (
	       (v_lane.scope = 'channel' and app.can_read_channel(v_lane.channel_id))
	       or (v_lane.scope = 'track' and app.can_read_track(v_lane.track_id))
	       or (v_lane.scope = 'workspace' and app.is_workspace_member(v_lane.workspace_id))) then
		perform app.raise_http_error(404, 'lane_not_found');
	end if;
	perform app.lane_exiger_droit(v_lane.scope, v_lane.channel_id, v_lane.track_id, v_lane.workspace_id);
	delete from public.lanes where id = p_lane;
end;
$$;

-- Le droit d'un geste de channel (importer, retirer, ordonner) : l'administrateur de l'espace, ou qui écrit les affaires du channel.
create or replace function app.lane_exiger_droit_channel(p_channel uuid)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
	v_espace uuid;
begin
	select c.workspace_id into v_espace from public.channels c where c.id = p_channel and c.deleted_at is null;
	if v_espace is null or not app.can_read_channel(p_channel) then
		perform app.raise_http_error(404, 'channel_not_found');
	end if;
	if not (app.is_workspace_admin(v_espace) or app.can_write_channel(p_channel)) then
		raise exception 'not_allowed' using errcode = '42501';
	end if;
	return v_espace;
end;
$$;

alter function app.lane_exiger_droit_channel(uuid) owner to postgres;
revoke all on function app.lane_exiger_droit_channel(uuid) from public, anon;
grant execute on function app.lane_exiger_droit_channel(uuid) to authenticated, service_role;

create or replace function public.lane_import(p_channel uuid, p_lane uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lane     public.lanes%rowtype;
	v_channel  public.channels%rowtype;
	v_conflits integer;
begin
	perform app.lane_exiger_droit_channel(p_channel);
	select * into v_channel from public.channels c where c.id = p_channel;
	select * into v_lane from public.lanes l where l.id = p_lane;
	if v_lane.id is null or not (
	       (v_lane.scope = 'channel' and app.can_read_channel(v_lane.channel_id))
	       or (v_lane.scope = 'track' and app.can_read_track(v_lane.track_id))
	       or (v_lane.scope = 'workspace' and app.is_workspace_member(v_lane.workspace_id))) then
		perform app.raise_http_error(404, 'lane_not_found');
	end if;
	if v_lane.scope = 'channel'
	   or (v_lane.scope = 'track' and v_lane.track_id is distinct from v_channel.track_id)
	   or (v_lane.scope = 'workspace' and v_lane.workspace_id is distinct from v_channel.workspace_id) then
		raise exception 'lane_scope_mismatch' using errcode = '22023';
	end if;
	if exists (select 1 from public.channel_lanes cl where cl.channel_id = p_channel and cl.lane_id = p_lane) then
		raise exception 'lane_already_linked' using errcode = '23505';
	end if;
	-- Décision 1009, point 1 : un couloir manuel dont des membres sont déjà dans un autre couloir manuel de ce channel est refusé.
	if v_lane.kind = 'manual' then
		select pg_catalog.count(*)::integer into v_conflits
		  from public.lane_members m
		  join public.card_placements p on p.id = m.placement_id and p.channel_id = p_channel
		 where m.lane_id = p_lane
		   and exists (select 1
		                 from public.lane_members x
		                 join public.channel_lanes cl on cl.lane_id = x.lane_id and cl.channel_id = p_channel
		                where x.placement_id = m.placement_id and x.lane_id <> p_lane);
		if v_conflits > 0 then
			raise exception 'lane_import_conflict' using errcode = '22023', detail = v_conflits::text;
		end if;
	end if;
	insert into public.channel_lanes (channel_id, lane_id, workspace_id, position)
	values (p_channel, p_lane, v_channel.workspace_id,
	        coalesce((select max(cl.position) from public.channel_lanes cl where cl.channel_id = p_channel), 0) + 1);
end;
$$;

create or replace function public.lane_unlink(p_channel uuid, p_lane uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lie   uuid;
	v_scope text;
begin
	perform app.lane_exiger_droit_channel(p_channel);
	select cl.lane_id, l.scope into v_lie, v_scope
	  from public.channel_lanes cl join public.lanes l on l.id = cl.lane_id
	 where cl.channel_id = p_channel and cl.lane_id = p_lane;
	if v_lie is null then
		raise exception 'lane_not_linked' using errcode = '22023';
	end if;
	if v_scope = 'channel' then
		raise exception 'lane_is_channel_scoped' using errcode = '22023';
	end if;
	delete from public.channel_lanes cl where cl.channel_id = p_channel and cl.lane_id = p_lane;
end;
$$;

create or replace function public.lane_reorder(p_channel uuid, p_lane uuid, p_after uuid default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_apres  numeric;
	v_suivant numeric;
	v_nouvelle numeric;
begin
	perform app.lane_exiger_droit_channel(p_channel);
	if not exists (select 1 from public.channel_lanes cl where cl.channel_id = p_channel and cl.lane_id = p_lane) then
		raise exception 'lane_not_linked' using errcode = '22023';
	end if;
	if p_after is null then
		select coalesce(pg_catalog.min(cl.position), 1) - 1 into v_nouvelle
		  from public.channel_lanes cl where cl.channel_id = p_channel and cl.lane_id <> p_lane;
	else
		select cl.position into v_apres from public.channel_lanes cl where cl.channel_id = p_channel and cl.lane_id = p_after;
		if v_apres is null or p_after = p_lane then
			raise exception 'lane_not_linked' using errcode = '22023';
		end if;
		select pg_catalog.min(cl.position) into v_suivant
		  from public.channel_lanes cl where cl.channel_id = p_channel and cl.lane_id <> p_lane and cl.position > v_apres;
		v_nouvelle := case when v_suivant is null then v_apres + 1 else (v_apres + v_suivant) / 2 end;
	end if;
	update public.channel_lanes cl set position = v_nouvelle where cl.channel_id = p_channel and cl.lane_id = p_lane;
end;
$$;

create or replace function public.lane_set_collapsed(p_channel uuid, p_lane uuid, p_collapsed boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
	if not app.can_read_channel(p_channel) then
		perform app.raise_http_error(404, 'channel_not_found');
	end if;
	if not app.can_write_channel(p_channel) then
		raise exception 'not_allowed' using errcode = '42501';
	end if;
	update public.channel_lanes cl set collapsed = coalesce(p_collapsed, false)
	 where cl.channel_id = p_channel and cl.lane_id = p_lane;
	if not found then
		raise exception 'lane_not_linked' using errcode = '22023';
	end if;
end;
$$;

-- Ranger des rattachements dans un couloir manuel : qui écrit chaque affaire ; tout ou rien ; l'exclusivité est celle du déclencheur.
create or replace function public.lane_place(p_lane uuid, p_placements uuid[])
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_lane public.lanes%rowtype;
	v_p    record;
	v_n    integer := 0;
begin
	select * into v_lane from public.lanes l where l.id = p_lane;
	if v_lane.id is null or not (
	       (v_lane.scope = 'channel' and app.can_read_channel(v_lane.channel_id))
	       or (v_lane.scope = 'track' and app.can_read_track(v_lane.track_id))
	       or (v_lane.scope = 'workspace' and app.is_workspace_member(v_lane.workspace_id))) then
		perform app.raise_http_error(404, 'lane_not_found');
	end if;
	if v_lane.kind <> 'manual' then
		raise exception 'not_manual' using errcode = '22023';
	end if;
	for v_p in
		select p.id, p.card_id, p.channel_id
		  from public.card_placements p
		 where p.id = any (coalesce(p_placements, '{}'::uuid[]))
	loop
		if not app.can_write_card(v_p.card_id) then
			raise exception 'not_allowed' using errcode = '42501';
		end if;
		if not exists (select 1 from public.channel_lanes cl where cl.lane_id = p_lane and cl.channel_id = v_p.channel_id) then
			raise exception 'placement_not_linked' using errcode = '22023';
		end if;
		insert into public.lane_members (lane_id, placement_id, workspace_id) values (p_lane, v_p.id, v_lane.workspace_id)
		on conflict (lane_id, placement_id) do nothing;
		v_n := v_n + 1;
	end loop;
	if v_n < pg_catalog.cardinality(array(select distinct x from unnest(coalesce(p_placements, '{}'::uuid[])) x)) then
		raise exception 'placement_not_linked' using errcode = '22023';
	end if;
	return v_n;
end;
$$;

create or replace function public.lane_unplace(p_placements uuid[])
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
	v_p record;
	v_n integer := 0;
begin
	for v_p in
		select p.id, p.card_id from public.card_placements p where p.id = any (coalesce(p_placements, '{}'::uuid[]))
	loop
		if not app.can_write_card(v_p.card_id) then
			raise exception 'not_allowed' using errcode = '42501';
		end if;
		delete from public.lane_members m where m.placement_id = v_p.id;
		if found then v_n := v_n + 1; end if;
	end loop;
	return v_n;
end;
$$;

do $grants$
declare
	f text;
begin
	foreach f in array array[
		'public.board_lanes(uuid)', 'public.board_lane_assignment(uuid)', 'public.lane_rule_preview(uuid, jsonb)',
		'public.lane_import_candidates(uuid)', 'public.lane_create(text, uuid, text, text, jsonb, uuid[])',
		'public.lane_update(uuid, text, jsonb)', 'public.lane_delete(uuid)', 'public.lane_import(uuid, uuid)',
		'public.lane_unlink(uuid, uuid)', 'public.lane_reorder(uuid, uuid, uuid)',
		'public.lane_set_collapsed(uuid, uuid, boolean)', 'public.lane_place(uuid, uuid[])', 'public.lane_unplace(uuid[])']
	loop
		execute format('alter function %s owner to postgres', f);
		execute format('revoke all on function %s from public, anon', f);
		execute format('grant execute on function %s to authenticated, service_role', f);
	end loop;
end;
$grants$;

-- =============================================================================================
-- 7. Le déplacement d'un track — §5.5 (`CRM-162`)
-- =============================================================================================

CREATE OR REPLACE FUNCTION public.move_track(p_track_id uuid, p_target_workspace_id uuid, p_confirm_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track  public.tracks%rowtype;
	v_from   uuid;
	v        record;
	v_refus  jsonb;
	r        record;
	v_new    uuid;
	v_cle    text;
	v_bilan  jsonb;
	v_acteur uuid;
	v_claims text;
	v_noms   jsonb;
begin
	perform app.exiger_superadmin();
	v_acteur := auth.uid();
	select * into v_track from public.tracks t where t.id = p_track_id for update;
	if v_track.id is null then
		perform app.raise_http_error(404, 'track_not_found');
	end if;
	if not exists (select 1 from public.workspaces w where w.id = p_target_workspace_id) then
		perform app.raise_http_error(404, 'workspace_not_found');
	end if;
	if app.btrim_blancs(coalesce(p_confirm_name, '')) is distinct from app.btrim_blancs(v_track.name) then
		raise exception 'confirmation_mismatch' using errcode = '22023';
	end if;
	v_from := v_track.workspace_id;
	select * into v from app.track_move_scope(p_track_id);

	-- Les verrous : rien ne se crée entre l'aperçu et l'écriture que l'aperçu n'a pas vu.
	perform 1 from public.channels c where c.id = any (v.channel_ids) order by c.id for update;
	perform 1 from public.cards c where c.id = any (v.card_ids) order by c.id for update;

	v_refus := app.track_move_refusals(p_track_id, p_target_workspace_id);
	if jsonb_array_length(v_refus) > 0 then
		raise exception 'track_move_refused' using errcode = '22023', detail = v_refus::text;
	end if;

	-- Le drapeau de la transaction (décision 969), et les clés composites différées. LES LIGNES DÉPLACÉES S'ÉCRIVENT SANS
	-- IDENTITÉ DE REQUÊTE : un déclencheur qui pose son auteur (`updated_by := v_acteur`) les attribuerait sinon au
	-- super-administrateur, qui deviendrait une « personne citée » et bloquerait le retour (relevé au premier essai). L'acteur
	-- est gardé, et le journal le nomme.
	v_claims := pg_catalog.current_setting('request.jwt.claims', true);
	perform pg_catalog.set_config('request.jwt.claims', '', true);
	perform pg_catalog.set_config('app.track_move', 'on', true);
	set constraints all deferred;

	-- Les tables de travail de la transaction ; un second déplacement dans la même transaction les recrée.
	drop table if exists pg_temp.tm_map;
	drop table if exists pg_temp.tm_matches;
	create temporary table tm_map (family text, source_id uuid, target_id uuid, primary key (family, source_id)) on commit drop;
	create temporary table tm_matches on commit drop as
	select * from app.track_move_matches(p_track_id, p_target_workspace_id);
	insert into pg_temp.tm_map
	select m.family, m.source_id, m.target_id from pg_temp.tm_matches m where m.action = 'reuse' and m.family <> 'workflow';

	-- Les référentiels créés, dans l'ordre de leurs dépendances (§7).
	for r in select * from pg_temp.tm_matches m where m.family = 'node' and m.action = 'create' loop
		insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability,
		                                           default_stale_after_days, position, description)
		select p_target_workspace_id, n.key, n.label, n.kind, n.color, n.default_probability, n.default_stale_after_days,
		       n.position, n.description
		  from public.workflow_nodes_catalog n where n.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('node', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'common_field' and m.action = 'create' loop
		select f.key into v_cle from public.card_common_fields f where f.id = r.source_id;
		if exists (select 1 from public.card_common_fields t where t.workspace_id = p_target_workspace_id and t.key = v_cle) then
			v_cle := v_cle || '-' || substr(md5(r.source_id::text), 1, 4);
		end if;
		insert into public.card_common_fields (workspace_id, key, label, type, options, help_text, is_listed, position)
		select p_target_workspace_id, v_cle, f.label, f.type, f.options, f.help_text, f.is_listed, f.position
		  from public.card_common_fields f where f.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('common_field', r.source_id, v_new);
	end loop;
	-- Un champ de liste réutilisé reçoit les choix absents (§7.1) : une valeur déplacée y reste valide.
	update public.card_common_fields t
	   set options = jsonb_set(t.options, '{choices}',
	         coalesce(t.options -> 'choices', '[]'::jsonb) || coalesce((
	           select jsonb_agg(c) from jsonb_array_elements(f.options -> 'choices') c
	            where not exists (select 1 from jsonb_array_elements(t.options -> 'choices') d where d ->> 'key' = c ->> 'key')),
	           '[]'::jsonb))
	  from pg_temp.tm_matches m
	  join public.card_common_fields f on f.id = m.source_id
	 where m.family = 'common_field' and m.action = 'reuse' and t.id = m.target_id
	   and jsonb_typeof(f.options -> 'choices') = 'array';

	for r in select * from pg_temp.tm_matches m where m.family = 'label' and m.action = 'create' loop
		insert into public.labels (workspace_id, name, color, created_by)
		select p_target_workspace_id, l.name, l.color, v_acteur from public.labels l where l.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('label', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'organization' and m.action = 'create' loop
		insert into public.organizations (workspace_id, name, domain, website)
		select p_target_workspace_id, o.name, o.domain, o.website from public.organizations o where o.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('organization', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'contact' and m.action = 'create' loop
		insert into public.contacts (workspace_id, organization_id, full_name, email, phone, role_title, source)
		select p_target_workspace_id,
		       (select x.target_id from pg_temp.tm_map x where x.family = 'organization' and x.source_id = c.organization_id),
		       c.full_name, c.email, c.phone, c.role_title, c.source
		  from public.contacts c where c.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('contact', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'mail_label' and m.action = 'create' loop
		insert into public.mail_labels (workspace_id, name, color, description, hidden, archived_at, created_by)
		select p_target_workspace_id, l.name, l.color, l.description, l.hidden, l.archived_at, v_acteur
		  from public.mail_labels l where l.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('mail_label', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'template' and m.action = 'create' loop
		insert into public.mail_templates (workspace_id, name, subject, body_text, created_by)
		select p_target_workspace_id, t.name, t.subject, t.body_text, v_acteur from public.mail_templates t where t.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('template', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'sequence' and m.action = 'create' loop
		insert into public.mail_sequences (workspace_id, name, created_by)
		select p_target_workspace_id, s.name, v_acteur from public.mail_sequences s where s.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('sequence', r.source_id, v_new);
		insert into public.mail_sequence_steps (workspace_id, sequence_id, position, delai_jours, template_id)
		select p_target_workspace_id, v_new, st.position, st.delai_jours,
		       coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'template' and x.source_id = st.template_id),
		                st.template_id)
		  from public.mail_sequence_steps st where st.sequence_id = r.source_id;
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'workflow' loop
		if r.action = 'reuse' then
			perform app.track_move_map_workflow(r.source_id, r.target_id);
		else
			perform app.track_move_copy_workflow(r.source_id, p_target_workspace_id, r.target_name);
		end if;
	end loop;

	-- Les lignes déplacées (§3.1), des parents aux enfants ; les clés composites se contrôlent à la fin.
	update public.tracks set workspace_id = p_target_workspace_id where id = p_track_id;
	update public.channels c
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = c.workflow_id),
	                              c.workflow_id)
	 where c.id = any (v.channel_ids);

	update public.workflows set workspace_id = p_target_workspace_id where id = any (v.workflow_ids);
	update public.workflow_steps s
	   set workspace_id = p_target_workspace_id,
	       node_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'node' and x.source_id = s.node_id), s.node_id)
	 where s.workflow_id = any (v.workflow_ids);
	update public.workflow_transitions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_versions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.form_fields set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.form_field_rules set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_step_checklist_items set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_transition_required_common_fields q
	   set workspace_id = p_target_workspace_id,
	       common_field_id = coalesce((select x.target_id from pg_temp.tm_map x
	                                    where x.family = 'common_field' and x.source_id = q.common_field_id), q.common_field_id)
	 where q.transition_id in (select t.id from public.workflow_transitions t where t.workflow_id = any (v.workflow_ids));
	update public.card_templates set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.suggestions_ia_revisions set workspace_id = p_target_workspace_id
	 where suggestion_id in (select s.id from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids));
	update public.suggestions_ia set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);

	update public.cards set workspace_id = p_target_workspace_id where id = any (v.card_ids);
	update public.card_placements p
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = p.workflow_id),
	                              p.workflow_id),
	       current_step_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'step' and x.source_id = p.current_step_id),
	                                  p.current_step_id)
	 where p.card_id = any (v.card_ids);
	update public.card_field_values f
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = f.workflow_id),
	                              f.workflow_id),
	       field_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'field' and x.source_id = f.field_id),
	                           f.field_id)
	 where f.card_id = any (v.card_ids);
	update public.card_checklist_items i
	   set workspace_id = p_target_workspace_id,
	       step_item_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'step_item' and x.source_id = i.step_item_id),
	                               i.step_item_id)
	 where i.card_id = any (v.card_ids);
	update public.card_common_field_values f
	   set workspace_id = p_target_workspace_id,
	       field_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'common_field' and x.source_id = f.field_id),
	                           f.field_id)
	 where f.card_id = any (v.card_ids);
	update public.card_labels l
	   set workspace_id = p_target_workspace_id,
	       label_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'label' and x.source_id = l.label_id), l.label_id)
	 where l.card_id = any (v.card_ids);
	update public.card_contacts c
	   set workspace_id = p_target_workspace_id,
	       contact_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'contact' and x.source_id = c.contact_id),
	                             c.contact_id)
	 where c.card_id = any (v.card_ids);
	update public.card_comment_mentions m set workspace_id = p_target_workspace_id
	 where m.comment_id in (select c.id from public.card_comments c where c.card_id = any (v.card_ids));
	update public.card_comments set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_activity_participants p
	   set contact_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'contact' and x.source_id = p.contact_id),
	                             p.contact_id)
	 where p.activity_id in (select a.id from public.card_activities a where a.card_id = any (v.card_ids)) and p.contact_id is not null;
	update public.card_activities set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_events set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_sequence_enrollments e
	   set workspace_id = p_target_workspace_id,
	       sequence_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'sequence' and x.source_id = e.sequence_id),
	                              e.sequence_id)
	 where e.card_id = any (v.card_ids);
	update public.saisies_temps set workspace_id = p_target_workspace_id
	 where track_id = p_track_id or channel_id = any (v.channel_ids) or card_id = any (v.card_ids);
	update public.saved_views set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);
	-- `CRM-130` T1 (docs/SPEC-couloirs.md §5.5) : les couloirs de portée `channel` et `track` suivent ; ceux de portée `workspace`
	-- restent dans l'espace de départ, et leurs liens vers les channels déplacés, avec les affectations des rattachements
	-- déplacés, sont retirés — un couloir général ne traverse pas deux espaces.
	delete from public.lane_members m
	 using public.lanes l
	 where l.id = m.lane_id and l.scope = 'workspace'
	   and m.placement_id in (select p.id from public.card_placements p where p.channel_id = any (v.channel_ids));
	delete from public.channel_lanes cl
	 using public.lanes l
	 where l.id = cl.lane_id and l.scope = 'workspace' and cl.channel_id = any (v.channel_ids);
	update public.lanes set workspace_id = p_target_workspace_id
	 where (scope = 'channel' and channel_id = any (v.channel_ids)) or (scope = 'track' and track_id = p_track_id);
	update public.channel_lanes set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);
	update public.lane_members set workspace_id = p_target_workspace_id
	 where placement_id in (select p.id from public.card_placements p where p.channel_id = any (v.channel_ids));
	update public.webhook_deliveries set workspace_id = p_target_workspace_id
	 where endpoint_id in (select w.id from public.webhook_endpoints w where w.channel_id = any (v.channel_ids));
	update public.webhook_endpoints set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);

	-- Les mails déjà présents à l'arrivée (décision 972) : l'exemplaire d'arrivée est gardé, classé dans l'affaire s'il ne
	-- l'est nulle part ; les envois qui citent l'exemplaire de départ le citent désormais, puis il est retiré.
	for r in select m.id as depart, t.id as arrivee, t.card_id as carte_arrivee, m.card_id, m.classification, m.classified_at
	           from public.mail_messages m
	           join public.mail_messages t on t.workspace_id = p_target_workspace_id and t.rfc822_message_id = m.rfc822_message_id
	          where m.id = any (v.message_ids) loop
		if r.carte_arrivee is null then
			update public.mail_messages set card_id = r.card_id, classification = r.classification,
			       classified_at = coalesce(r.classified_at, now())
			 where id = r.arrivee;
		end if;
		update public.mail_outbox set sent_message_id = r.arrivee where sent_message_id = r.depart;
		update public.mail_outbox set in_reply_to_message_id = r.arrivee where in_reply_to_message_id = r.depart;
		update public.mail_drafts set in_reply_to_message_id = r.arrivee where in_reply_to_message_id = r.depart;
		delete from public.mail_messages where id = r.depart;
	end loop;

	update public.mail_thread_snoozes z set workspace_id = p_target_workspace_id
	 where z.workspace_id = v_from
	   and z.thread_key in (select app.cle_fil(m.references_ids, m.rfc822_message_id) from public.mail_messages m
	                         where m.id = any (v.message_ids))
	   and not exists (select 1 from public.mail_thread_snoozes y where y.workspace_id = p_target_workspace_id and y.thread_key = z.thread_key);
	update public.mail_message_labels l
	   set workspace_id = p_target_workspace_id,
	       label_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'mail_label' and x.source_id = l.label_id),
	                           l.label_id)
	 where l.message_id = any (v.message_ids);
	update public.mail_label_evaluations set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_message_transfers set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_trash_moves set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_messages set workspace_id = p_target_workspace_id where id = any (v.message_ids);
	update public.mail_outbox set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.mail_drafts set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.notifications set workspace_id = p_target_workspace_id where subject_card_id = any (v.card_ids);

	-- Les adresses (§8) : l'ancienne aboutit par l'alias de l'espace quitté ; revenir dans un espace retire son alias.
	delete from public.card_address_aliases a where a.workspace_id = p_target_workspace_id and a.card_id = any (v.card_ids);
	insert into public.card_address_aliases (workspace_id, email_local_part, card_id)
	select v_from, c.email_local_part, c.id from public.cards c where c.id = any (v.card_ids) and c.email_local_part is not null
	on conflict (workspace_id, email_local_part) do update set card_id = excluded.card_id;

	-- Les clés différées se contrôlent ici, pour un refus lisible plutôt qu'un échec au commit.
	set constraints all immediate;
	perform pg_catalog.set_config('app.track_move', 'off', true);
	perform pg_catalog.set_config('request.jwt.claims', coalesce(v_claims, ''), true);

	-- Le journal (§10). `CRM-162` T2 (migration 0198) : les NOMS des deux espaces y sont écrits, pour que le journal de la
	-- plateforme et l'historique d'une affaire les disent sans relire un espace qui a pu changer de nom depuis.
	select jsonb_build_object('from_name', (select w.name from public.workspaces w where w.id = v_from),
	                          'to_name', (select w.name from public.workspaces w where w.id = p_target_workspace_id))
	  into v_noms;
	v_bilan := jsonb_build_object(
		'channels', pg_catalog.cardinality(v.channel_ids),
		'cards', pg_catalog.cardinality(v.card_ids),
		'messages', pg_catalog.cardinality(v.message_ids),
		'reused', (select count(*) from pg_temp.tm_matches m where m.action = 'reuse'),
		'created', (select count(*) from pg_temp.tm_matches m where m.action = 'create'));
	insert into public.track_moves (track_id, track_slug, from_workspace_id, to_workspace_id, moved_by)
	values (p_track_id, v_track.slug, v_from, p_target_workspace_id, v_acteur);
	insert into public.plateforme_journal (acteur, geste, workspace_id, cible)
	values (v_acteur, 'track_moved', p_target_workspace_id,
	        jsonb_build_object('track_id', p_track_id, 'track_name', v_track.name, 'from', v_from, 'to', p_target_workspace_id)
	        || v_noms || v_bilan);
	insert into public.card_events (card_id, workspace_id, type, actor_id, payload)
	select c.id, p_target_workspace_id, 'track_moved', v_acteur,
	       jsonb_build_object('track', v_track.name, 'from', v_from, 'to', p_target_workspace_id) || v_noms
	  from public.cards c where c.id = any (v.card_ids);

	return v_bilan || jsonb_build_object('track_id', p_track_id, 'from', v_from, 'to', p_target_workspace_id);
end;
$function$;
