-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot I » du backlog, décisions 658, 1004, 1050 et 1056) : le temps et le coût du personnel en anglais — les deux tables
--       (`saisies_temps` -> `time_entries`, `couts_personnel` -> `staff_costs`), leurs quatre colonnes françaises, leurs index, contraintes et déclencheurs, leurs sept
--       politiques RLS, les six fonctions d'appui `app.*` du domaine, `public.temps_valorise` -> `public.valued_time`, et la référence seule dans les sept fonctions qui les citent
-- @spec docs/SPEC-temps.md §12 ; docs/SCHEMA.md, « Migration `0212` » ; docs/DAT.md §12 bis (règles 1 à 4 et 7) ; docs/PROD_MIGRATIONS.md ;
--       docs/JOURNAL.md décision 1073 ; CLAUDE.md §10 (les fonctions gardent leurs droits, une politique garde son expression)
--
-- CE QUE CETTE MIGRATION FAIT, DANS UNE SEULE TRANSACTION (le runner la rejoue en bloc ; REJOUABLE : une garde d'ensemble, voir §1, la rend sans effet sur une base où elle est acquise) :
--   1. relève les deux tables (nombre de lignes et EMPREINTE des lignes) et refuse une base à demi migrée ;
--   2. renomme les tables, les quatre colonnes, les index, les contraintes (dont les clés étrangères que la webapp et le connecteur NOMMENT) et les déclencheurs ;
--   3. renomme les sept politiques RLS, après avoir renommé `app.saisie_temps_permise` : les deux politiques qui l'appellent la suivent par identifiant, aucune n'est supprimée ;
--   4. renomme les cinq fonctions de déclencheur et reprend leur corps (les colonnes nouvelles) ; recrée `public.temps_valorise` en `public.valued_time` (deux paramètres et deux colonnes
--      de réponse changent de nom : `drop` puis `create`), mêmes propriétaire, `security invoker`, `search_path` vide, volatilité et PRIVILÈGES ;
--   5. reprend, par `create or replace`, les sept fonctions qui gardent leur nom et dont le corps citait un ancien nom (la référence seule change) ;
--   6. VÉRIFIE : mêmes comptes, MÊME EMPREINTE des lignes, aucun ancien nom dans le catalogue ni dans un corps de fonction ; sinon la migration échoue et rien n'est appliqué.
--
-- Aucune valeur n'est convertie : le domaine ne stocke ni énumération française ni détail JSON (docs/SPEC-temps.md §12.1). Le verrou consultatif du plafond garde sa chaîne (`'saisies_temps:'`) :
-- c'est une valeur, pas un identifiant stocké. Les messages des `raise exception` (`'plafond journalier'`…) sont des codes d'erreur : lot 7.
--
-- RETOUR ARRIÈRE : `supabase/rollback/0212_temps_cout_anglais.inverse.sql` (hors du runner), avec la webapp, le service `mcp` et le seed précédents ; un renommage est une bijection, rien n'est perdu.

-- =============================================================================================
-- 1. Le relevé, et le refus d'une base à demi migrée
-- =============================================================================================

-- INC-374 (docs/SPEC-test-harness.md §3.24, R3 ; décisions 1056 et 1066) — GARDE D'ENSEMBLE : le corps de ce fichier ne se joue que si son effet n'est pas encore acquis (`public.saisies_temps` existe encore).
-- Sur une base où il est acquis — un rejeu, une adoption —, il ne change RIEN ; sur une base qui précède, il s'applique tel qu'il l'a toujours fait. Le runner joue chaque fichier par
-- `psql --single-transaction --file` : les commandes `\if` y sont de règle.
select pg_catalog.to_regclass('public.saisies_temps') is not null as a_appliquer \gset
\if :a_appliquer
do $$
declare
	n_temps  integer;
	n_couts  integer;
	f_temps  text;
	f_couts  text;
begin
	if pg_catalog.to_regclass('public.time_entries') is not null or pg_catalog.to_regclass('public.staff_costs') is not null
	   or pg_catalog.to_regclass('public.couts_personnel') is null then
		raise exception 'inc286_etat_inattendu' using errcode = '22023',
			detail = 'une table nouvelle existe déjà, ou une table ancienne manque : base à demi migrée';
	end if;
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg(s::text, '|' order by s.id)), '') into n_temps, f_temps from public.saisies_temps s;
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg(c::text, '|' order by c.id)), '') into n_couts, f_couts from public.couts_personnel c;
	perform pg_catalog.set_config('inc286.l3_n_temps', n_temps::text, true);
	perform pg_catalog.set_config('inc286.l3_n_couts', n_couts::text, true);
	perform pg_catalog.set_config('inc286.l3_f_temps', f_temps, true);
	perform pg_catalog.set_config('inc286.l3_f_couts', f_couts, true);
end;
$$;

-- =============================================================================================
-- 2. Les tables, les colonnes, les index, les contraintes
-- =============================================================================================

alter table public.saisies_temps rename to time_entries;
alter table public.couts_personnel rename to staff_costs;

alter table public.time_entries rename column jour to worked_on;
alter table public.staff_costs rename column date_effet to effective_on;
alter table public.staff_costs rename column cout_quart to day_quarter_cost;
alter table public.staff_costs rename column devise to currency;

-- Les contraintes (leur index suit) ; `saisies_temps_{card,channel,track}_fkey` sont nommées par PostgREST dans les lectures plongées de la webapp et du connecteur : leur nom est un contrat.
alter table public.time_entries rename constraint saisies_temps_pkey to time_entries_pkey;
alter table public.time_entries rename constraint saisies_temps_card_fkey to time_entries_card_fkey;
alter table public.time_entries rename constraint saisies_temps_channel_fkey to time_entries_channel_fkey;
alter table public.time_entries rename constraint saisies_temps_track_fkey to time_entries_track_fkey;
alter table public.time_entries rename constraint saisies_temps_cible_check to time_entries_target_check;
alter table public.time_entries rename constraint saisies_temps_created_by_fkey to time_entries_created_by_fkey;
alter table public.time_entries rename constraint saisies_temps_minutes_check to time_entries_minutes_check;
alter table public.time_entries rename constraint saisies_temps_profile_id_fkey to time_entries_profile_id_fkey;
alter table public.time_entries rename constraint saisies_temps_updated_by_fkey to time_entries_updated_by_fkey;
alter table public.time_entries rename constraint saisies_temps_workspace_id_fkey to time_entries_workspace_id_fkey;
alter table public.staff_costs rename constraint couts_personnel_pkey to staff_costs_pkey;
alter table public.staff_costs rename constraint couts_personnel_version_key to staff_costs_version_key;
alter table public.staff_costs rename constraint couts_personnel_cout_quart_check to staff_costs_day_quarter_cost_check;
alter table public.staff_costs rename constraint couts_personnel_devise_check to staff_costs_currency_check;
alter table public.staff_costs rename constraint couts_personnel_created_by_fkey to staff_costs_created_by_fkey;
alter table public.staff_costs rename constraint couts_personnel_profile_id_fkey to staff_costs_profile_id_fkey;
alter table public.staff_costs rename constraint couts_personnel_workspace_id_fkey to staff_costs_workspace_id_fkey;

-- Les index uniques partiels et l'index d'espace et de jour (ce ne sont pas des contraintes).
alter index public.saisies_temps_card_key rename to time_entries_card_key;
alter index public.saisies_temps_channel_key rename to time_entries_channel_key;
alter index public.saisies_temps_track_key rename to time_entries_track_key;
alter index public.saisies_temps_espace_jour_idx rename to time_entries_workspace_worked_on_idx;

-- =============================================================================================
-- 3. Les politiques RLS (sept), après la fonction d'appui qu'elles appellent
-- =============================================================================================

-- `alter function … rename` garde l'identifiant : les deux politiques qui appellent la fonction (`insertion` et `maj`) la suivent sans être supprimées, aucun instant sans règle.
alter function app.saisie_temps_permise(uuid, uuid, uuid, uuid, uuid) rename to can_write_time_entry;

alter policy saisies_temps_lecture on public.time_entries rename to time_entries_select;
alter policy saisies_temps_insertion on public.time_entries rename to time_entries_insert;
alter policy saisies_temps_maj on public.time_entries rename to time_entries_update;
alter policy saisies_temps_suppression on public.time_entries rename to time_entries_delete;
alter policy couts_personnel_lecture on public.staff_costs rename to staff_costs_select;
alter policy couts_personnel_insertion_admin on public.staff_costs rename to staff_costs_insert_admin;
alter policy couts_personnel_suppression_admin on public.staff_costs rename to staff_costs_delete_admin;

-- =============================================================================================
-- 4. Les fonctions de déclencheur et les déclencheurs
-- =============================================================================================

alter function app.saisies_temps_auteur() rename to time_entries_set_author;
alter function app.saisies_temps_plafond() rename to time_entries_enforce_cap;
alter function app.couts_personnel_avant_insertion() rename to staff_costs_before_insert;
alter function app.couts_personnel_avant_suppression() rename to staff_costs_before_delete;
alter function app.couts_personnel_immuable() rename to staff_costs_refuse_update;

alter trigger saisies_temps_auteur on public.time_entries rename to time_entries_set_author;
alter trigger saisies_temps_plafond on public.time_entries rename to time_entries_enforce_cap;
alter trigger saisies_temps_set_updated_at on public.time_entries rename to time_entries_set_updated_at;
alter trigger couts_personnel_avant_insertion on public.staff_costs rename to staff_costs_before_insert;
alter trigger couts_personnel_avant_suppression on public.staff_costs rename to staff_costs_before_delete;
alter trigger couts_personnel_immuable on public.staff_costs rename to staff_costs_refuse_update;

-- Leurs corps, repris : les colonnes nouvelles ; la logique ne change pas (`security definer` ou `invoker`, `search_path` vide, privilèges conservés par `create or replace`).
CREATE OR REPLACE FUNCTION app.time_entries_set_author()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
	-- `CRM-162` (décision 969) : sous le drapeau du déplacement d'un track, que seule `public.move_track` pose pour sa
	-- transaction, cette garde laisse passer ; le déplacement écrit son propre événement.
	if pg_catalog.current_setting('app.track_move', true) = 'on' then
		return case when tg_op = 'DELETE' then old else new end;
	end if;
	if tg_op = 'INSERT' then
		new.created_by := coalesce((select auth.uid()), new.created_by);
		new.updated_by := new.created_by;
	else
		if coalesce(pg_catalog.current_setting('app.trash_purge', true), '') = 'on'
		   and (new.workspace_id, new.profile_id, new.worked_on, new.minutes, new.created_by, new.created_at)
		       is not distinct from
		       (old.workspace_id, old.profile_id, old.worked_on, old.minutes, old.created_by, old.created_at) then
			return new;
		end if;
		if (new.workspace_id, new.profile_id, new.worked_on, new.track_id, new.channel_id, new.card_id, new.created_by,
		    new.created_at)
		   is distinct from
		   (old.workspace_id, old.profile_id, old.worked_on, old.track_id, old.channel_id, old.card_id, old.created_by,
		    old.created_at) then
			raise exception 'seules les minutes d''une saisie changent' using errcode = 'P0001';
		end if;
		new.updated_by := coalesce((select auth.uid()), new.updated_by);
	end if;
	return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app.time_entries_enforce_cap()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	deja integer;
begin
	-- `CRM-162` (décision 969) : sous le drapeau du déplacement d'un track, que seule `public.move_track` pose pour sa
	-- transaction, cette garde laisse passer ; le déplacement écrit son propre événement.
	if pg_catalog.current_setting('app.track_move', true) = 'on' then
		return case when tg_op = 'DELETE' then old else new end;
	end if;
	-- Une valeur hors de la forme du §2 est laissée à la contrainte `time_entries_minutes_check`, plus précise.
	if new.minutes is null or new.minutes <= 0 or new.minutes > 420 or new.minutes % 15 <> 0 then
		return new;
	end if;
	-- `CRM-161` T3.d (décisions 981 et 989) : une personne et un jour, TOUS ESPACES CONFONDUS.
	perform pg_advisory_xact_lock(
		hashtextextended('saisies_temps:' || new.profile_id::text || ':' || new.worked_on::text, 0));
	select coalesce(sum(s.minutes), 0) into deja
	  from public.time_entries s
	 where s.profile_id = new.profile_id
	   and s.worked_on = new.worked_on
	   and s.id <> new.id;
	if deja + new.minutes > 420 then
		raise exception 'plafond journalier' using errcode = 'P0001',
			detail = 'la journée de cette personne dépasserait 420 minutes';
	end if;
	return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app.staff_costs_before_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	new.created_by := coalesce((select auth.uid()), new.created_by);
	if not exists (select 1 from public.workspace_members m
	                where m.workspace_id = new.workspace_id and m.user_id = new.profile_id)
	   and not exists (select 1 from public.time_entries s
	                    where s.workspace_id = new.workspace_id and s.profile_id = new.profile_id) then
		raise exception 'personne hors de l''espace' using errcode = 'P0001';
	end if;
	if new.effective_on < current_date
	   and exists (select 1 from public.staff_costs v
	                where v.workspace_id = new.workspace_id and v.profile_id = new.profile_id) then
		raise exception 'version retroactive' using errcode = 'P0001';
	end if;
	return new;
end;
$function$;

CREATE OR REPLACE FUNCTION app.staff_costs_before_delete()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	if old.effective_on <= current_date
	   and exists (select 1 from public.workspaces w where w.id = old.workspace_id) then
		raise exception 'version en vigueur' using errcode = 'P0001';
	end if;
	return old;
end;
$function$;

CREATE OR REPLACE FUNCTION app.staff_costs_refuse_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
	raise exception 'version de cout immuable' using errcode = 'P0001';
end;
$function$;

-- =============================================================================================
-- 5. La lecture valorisée : `public.temps_valorise` -> `public.valued_time`
-- =============================================================================================

-- Le type de retour change (deux colonnes) : `drop` puis `create`. Mêmes propriétaire, `security invoker`, `stable`, `search_path` vide, et privilèges explicites (comme la `0202`) : `authenticated` et `service_role`, jamais `anon`.

drop function public.temps_valorise(date, date, uuid, uuid, uuid);
CREATE OR REPLACE FUNCTION public.valued_time(p_from date, p_to date, p_profile uuid DEFAULT NULL::uuid, p_track uuid DEFAULT NULL::uuid, p_card uuid DEFAULT NULL::uuid)
 RETURNS TABLE(profile_id uuid, track_id uuid, channel_id uuid, card_id uuid, minutes bigint, amount numeric, currency text, shared boolean, workspace_id uuid)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	with saisies as (
		select s.workspace_id, s.profile_id, s.worked_on, s.minutes, s.card_id,
		       coalesce(s.channel_id, ca.channel_id)         as channel_id,
		       coalesce(s.track_id, ch.track_id)             as track_id,
		       coalesce(ca.partagee, false)                  as shared
		  from public.time_entries s
		  -- `CRM-111` T4.1 (décision 814) : une saisie posée sur l'affaire paraît sous CHAQUE channel rattaché lisible —
		  -- une saisie n'a qu'une cible (`time_entries_target_check`), et seule une saisie d'affaire en a plusieurs —, et
		  -- `shared` le dit quand il y en a plus d'un ; la RLS de `card_placements` ne rend que les lisibles.
		  left join lateral (select pl.channel_id, count(*) over () > 1 as partagee
		                       from public.card_placements pl where pl.card_id = s.card_id) ca on true
		  left join public.channels ch on ch.id = coalesce(s.channel_id, ca.channel_id)
		 where s.worked_on between p_from and p_to
		   and (p_profile is null or s.profile_id = p_profile)
		   and (p_card is null or s.card_id = p_card)
	)
	select sa.profile_id, sa.track_id, sa.channel_id, sa.card_id,
	       sum(sa.minutes)::bigint,
	       sum(round(sa.minutes * v.day_quarter_cost / 105, 2)),
	       v.currency,
	       sa.shared,
	       sa.workspace_id
	  from saisies sa
	  left join lateral (
		select cp.day_quarter_cost, cp.currency
		  from public.staff_costs cp
		 where cp.workspace_id = sa.workspace_id
		   and cp.profile_id = sa.profile_id
		   and cp.effective_on <= sa.worked_on
		 order by cp.effective_on desc
		 limit 1) v on true
	 where p_track is null or sa.track_id = p_track
	 group by sa.profile_id, sa.track_id, sa.channel_id, sa.card_id, v.currency, sa.shared, sa.workspace_id
	 order by sa.profile_id, sa.track_id, sa.channel_id nulls first, sa.card_id nulls first, v.currency;
$function$;

alter function public.valued_time(date, date, uuid, uuid, uuid) owner to postgres;
revoke all on function public.valued_time(date, date, uuid, uuid, uuid) from public, anon;
grant execute on function public.valued_time(date, date, uuid, uuid, uuid) to authenticated, service_role;

-- =============================================================================================
-- 6. Les sept fonctions reprises (nom inchangé, la référence seule change)
-- =============================================================================================

CREATE OR REPLACE FUNCTION app.purge_trash()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	avant   timestamptz := pg_catalog.now() - app.trash_retention();
	total   integer := 0;
	o       record;
	cartes  uuid[];
	canaux  uuid[];
	compte  jsonb;
	report  integer;
	perdues integer;
begin
	perform pg_catalog.set_config('app.trash_purge', 'on', true);

	-- 1. Les TRACKS d'abord : leurs channels et leurs affaires partent avec eux, et ne sont plus là ensuite.
	for o in select t.id, t.workspace_id, t.name, t.deleted_at, t.deleted_by from public.tracks t
	          where t.deleted_at < avant order by t.deleted_at
	loop
		select coalesce(pg_catalog.array_agg(c.id), '{}') into canaux from public.channels c where c.track_id = o.id;
		cartes := app.cartes_detruites_avec_channels(canaux);
		select pg_catalog.count(*)::integer into perdues from public.time_entries s
		 where s.track_id = o.id or s.channel_id = any (canaux) or s.card_id = any (cartes);
		compte := app.trash_enumerate_cards(cartes)
		       || pg_catalog.jsonb_build_object('channels', pg_catalog.cardinality(canaux),
		                                        'budgets', (select pg_catalog.count(*) from public.budgets b
		                                                     where b.track_id = o.id),
		                                        'time_entries_moved', 0, 'time_entries_deleted', perdues);
		-- CHAQUE OBJET EST ATOMIQUE. Un objet que la base refuse de détruire — un budget du track qui porte la dépense
		-- d'une affaire d'un AUTRE track, `card_costs_budget_id_fkey` étant en `restrict` (INC-312) — reste dans la
		-- corbeille, rien de lui n'est journalisé ni effacé, et la purge continue avec les suivants.
		begin
			perform app.audit_record(o.workspace_id, 'purged', 'track', o.id, o.name,
				pg_catalog.jsonb_build_object('deleted_at', o.deleted_at, 'deleted_by', o.deleted_by, 'enumerated', compte));
			-- Les affaires d'abord : leurs lignes de coût partent avec elles, avant que la cascade n'atteigne les budgets
			-- du track, que `restrict` refuserait de détruire sous une ligne encore présente.
			delete from public.cards k where k.id = any (cartes);
			delete from public.tracks t where t.id = o.id;
			total := total + 1;
		exception when foreign_key_violation or restrict_violation then
			raise warning 'purge de la corbeille : le track % reste en corbeille (%)', o.id, sqlerrm;
		end;
	end loop;

	-- 2. Les CHANNELS : leurs saisies, et celles de leurs affaires, sont reportées sur le track (Q1, option B).
	for o in select c.id, c.workspace_id, c.name, c.track_id, c.deleted_at, c.deleted_by from public.channels c
	          where c.deleted_at < avant order by c.deleted_at
	loop
		cartes := app.cartes_detruites_avec_channels(array[o.id]);
		begin
			-- Le report est dans le bloc : un channel que la base refuse de détruire garde ses saisies.
			report := app.trash_move_time_entries(cartes, array[o.id], null, o.track_id);
			compte := app.trash_enumerate_cards(cartes)
			       || pg_catalog.jsonb_build_object('channels', 1, 'time_entries_moved', report, 'time_entries_deleted', 0);
			perform app.audit_record(o.workspace_id, 'purged', 'channel', o.id, o.name,
				pg_catalog.jsonb_build_object('deleted_at', o.deleted_at, 'deleted_by', o.deleted_by, 'enumerated', compte));
			-- `CRM-111` T2.4.5 : les affaires ne partent plus par la clé `cards → channels`, retirée ; celles que le
			-- channel emporte sont détruites ici, avant lui (décision 768).
			delete from public.cards k where k.id = any (cartes);
			delete from public.channels c where c.id = o.id;
			total := total + 1;
		exception when foreign_key_violation or restrict_violation then
			raise warning 'purge de la corbeille : le channel % reste en corbeille (%)', o.id, sqlerrm;
		end;
	end loop;

	-- 3. Les AFFAIRES : leurs saisies sont reportées sur leur channel (Q1, option B).
	for o in select k.id, k.workspace_id, k.title, (select p.channel_id from public.card_placements p where p.id = app.card_first_placement(k.id)) as channel_id, k.deleted_at,
	                k.deleted_by from public.cards k
	          where k.deleted_at < avant order by k.deleted_at
	loop
		begin
			report := app.trash_move_time_entries(array[o.id], null, o.channel_id, null);
			compte := app.trash_enumerate_cards(array[o.id])
			       || pg_catalog.jsonb_build_object('time_entries_moved', report, 'time_entries_deleted', 0);
			perform app.audit_record(o.workspace_id, 'purged', 'card', o.id, o.title,
				pg_catalog.jsonb_build_object('deleted_at', o.deleted_at, 'deleted_by', o.deleted_by, 'enumerated', compte));
			delete from public.cards k where k.id = o.id;
			total := total + 1;
		exception when foreign_key_violation or restrict_violation then
			raise warning 'purge de la corbeille : l''affaire % reste en corbeille (%)', o.id, sqlerrm;
		end;
	end loop;

	perform pg_catalog.set_config('app.trash_purge', 'off', true);
	return total;
end;
$function$;

CREATE OR REPLACE FUNCTION app.track_move_people(p_track_id uuid)
 RETURNS TABLE(profile_id uuid, source text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v record;
begin
	select * into v from app.track_move_scope(p_track_id);
	return query
	select x.pid, x.src from (
		select t.deleted_by as pid, 'tracks' as src from public.tracks t where t.id = p_track_id
		union all select c.deleted_by, 'channels' from public.channels c where c.id = any (v.channel_ids)
		union all select wv.published_by, 'workflow_versions' from public.workflow_versions wv where wv.workflow_id = any (v.workflow_ids)
		union all select i.created_by, 'workflow_step_checklist_items' from public.workflow_step_checklist_items i where i.workflow_id = any (v.workflow_ids)
		union all select ct.created_by, 'card_templates' from public.card_templates ct where ct.workflow_id = any (v.workflow_ids)
		union all select s.created_by, 'suggestions_ia' from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids)
		union all select s.decided_by, 'suggestions_ia' from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids)
		union all select r.created_by, 'suggestions_ia_revisions' from public.suggestions_ia_revisions r
		            join public.suggestions_ia s on s.id = r.suggestion_id where s.workflow_id = any (v.workflow_ids)
		union all select c.created_by, 'cards' from public.cards c where c.id = any (v.card_ids)
		union all select c.deleted_by, 'cards' from public.cards c where c.id = any (v.card_ids)
		union all select p.created_by, 'card_placements' from public.card_placements p where p.card_id = any (v.card_ids)
		union all select p.owner_id, 'card_placements' from public.card_placements p where p.card_id = any (v.card_ids)
		union all select f.updated_by, 'card_field_values' from public.card_field_values f where f.card_id = any (v.card_ids)
		union all select i.checked_by, 'card_checklist_items' from public.card_checklist_items i where i.card_id = any (v.card_ids)
		union all select i.created_by, 'card_checklist_items' from public.card_checklist_items i where i.card_id = any (v.card_ids)
		union all select f.updated_by, 'card_common_field_values' from public.card_common_field_values f where f.card_id = any (v.card_ids)
		union all select l.created_by, 'card_labels' from public.card_labels l where l.card_id = any (v.card_ids)
		union all select c.author_id, 'card_comments' from public.card_comments c where c.card_id = any (v.card_ids)
		union all select c.deleted_by, 'card_comments' from public.card_comments c where c.card_id = any (v.card_ids)
		union all select m.profile_id, 'card_comment_mentions' from public.card_comment_mentions m
		            join public.card_comments c on c.id = m.comment_id where c.card_id = any (v.card_ids)
		union all select a.author_id, 'card_activities' from public.card_activities a where a.card_id = any (v.card_ids)
		union all select a.deleted_by, 'card_activities' from public.card_activities a where a.card_id = any (v.card_ids)
		union all select p.profile_id, 'card_activity_participants' from public.card_activity_participants p
		            join public.card_activities a on a.id = p.activity_id where a.card_id = any (v.card_ids)
		-- L'auteur d'un déplacement n'est pas une personne du track : l'événement `track_moved` ne le cite pas.
		union all select e.actor_id, 'card_events' from public.card_events e
		           where e.card_id = any (v.card_ids) and e.type <> 'track_moved'
		union all select e.armed_by, 'card_sequence_enrollments' from public.card_sequence_enrollments e where e.card_id = any (v.card_ids)
		union all select s.profile_id, 'time_entries' from public.time_entries s
		           where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		union all select s.created_by, 'time_entries' from public.time_entries s
		           where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		union all select s.updated_by, 'time_entries' from public.time_entries s
		           where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		union all select sv.owner_id, 'saved_views' from public.saved_views sv where sv.channel_id = any (v.channel_ids)
		union all select w.created_by, 'webhook_endpoints' from public.webhook_endpoints w where w.channel_id = any (v.channel_ids)
		union all select m.classified_by, 'mail_messages' from public.mail_messages m where m.id = any (v.message_ids)
		union all select m.deleted_by, 'mail_messages' from public.mail_messages m where m.id = any (v.message_ids)
		union all select l.set_by, 'mail_message_labels' from public.mail_message_labels l where l.message_id = any (v.message_ids)
		union all select t.recipient_id, 'mail_message_transfers' from public.mail_message_transfers t where t.message_id = any (v.message_ids)
		union all select t.transferred_by, 'mail_message_transfers' from public.mail_message_transfers t where t.message_id = any (v.message_ids)
		union all select t.requested_by, 'mail_trash_moves' from public.mail_trash_moves t where t.message_id = any (v.message_ids)
		union all select r.user_id, 'mail_message_reads' from public.mail_message_reads r where r.message_id = any (v.message_ids)
		union all select k.user_id, 'mail_attachment_risk_acknowledgments' from public.mail_attachment_risk_acknowledgments k
		            join public.mail_attachments a on a.id = k.attachment_id where a.message_id = any (v.message_ids)
		union all select z.snoozed_by, 'mail_thread_snoozes' from public.mail_thread_snoozes z
		           where (z.workspace_id, z.thread_key) in (
				select m.workspace_id, app.cle_fil(m.references_ids, m.rfc822_message_id)
				  from public.mail_messages m where m.id = any (v.message_ids))
		union all select o.created_by, 'mail_outbox' from public.mail_outbox o where o.card_id = any (v.card_ids)
		union all select o.cancelled_by, 'mail_outbox' from public.mail_outbox o where o.card_id = any (v.card_ids)
		union all select d.created_by, 'mail_drafts' from public.mail_drafts d where d.card_id = any (v.card_ids)
		union all select n.recipient_id, 'notifications' from public.notifications n where n.subject_card_id = any (v.card_ids)
		union all select b.created_by, 'budgets' from public.budgets b where b.track_id = p_track_id
		union all select c.created_by, 'card_costs' from public.card_costs c where c.card_id = any (v.card_ids)
		union all select c.settled_by, 'card_costs' from public.card_costs c where c.card_id = any (v.card_ids)
		union all select a.created_by, 'card_cost_actuals' from public.card_cost_actuals a
		            join public.card_costs c on c.id = a.card_cost_id where c.card_id = any (v.card_ids)
		union all select r.created_by, 'card_revenues' from public.card_revenues r where r.card_id = any (v.card_ids)
		union all select r.settled_by, 'card_revenues' from public.card_revenues r where r.card_id = any (v.card_ids)
		union all select a.created_by, 'card_revenue_actuals' from public.card_revenue_actuals a
		            join public.card_revenues r on r.id = a.card_revenue_id where r.card_id = any (v.card_ids)
		union all select m.user_id, 'track_members' from public.track_members m where m.track_id = p_track_id
		union all select m.user_id, 'channel_members' from public.channel_members m where m.channel_id = any (v.channel_ids)
	) x
	where x.pid is not null;
end;
$function$;

CREATE OR REPLACE FUNCTION app.track_move_refusals(p_track_id uuid, p_target uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track   public.tracks%rowtype;
	v         record;
	v_refus   jsonb := '[]'::jsonb;
	v_liste   jsonb;
begin
	select * into v_track from public.tracks t where t.id = p_track_id;
	select * into v from app.track_move_scope(p_track_id);

	if v_track.workspace_id = p_target then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'same_workspace', 'items', '[]'::jsonb));
	end if;

	if v_track.deleted_at is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'track_trashed', 'items', '[]'::jsonb));
	end if;

	select jsonb_agg(jsonb_build_object('track_id', t.id, 'name', t.name, 'slug', t.slug) order by t.name) into v_liste
	  from public.tracks t
	 where t.workspace_id = p_target and t.id <> p_track_id
	   and (lower(app.btrim_blancs(t.name)) = lower(app.btrim_blancs(v_track.name)) or t.slug = v_track.slug);
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'homonym_track', 'items', v_liste));
	end if;

	select jsonb_agg(jsonb_build_object('card_id', c.id, 'title', c.title, 'other_tracks', autres.noms) order by c.title, c.id)
	  into v_liste
	  from public.cards c
	  join lateral (
		select jsonb_agg(distinct tr.name) as noms
		  from public.card_placements pl
		  join public.channels ch on ch.id = pl.channel_id
		  join public.tracks tr on tr.id = ch.track_id
		 where pl.card_id = c.id and ch.track_id <> p_track_id) autres on autres.noms is not null
	 where c.id = any (v.card_ids);
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'shared_card', 'items', v_liste));
	end if;

	select jsonb_agg(jsonb_build_object('profile_id', p.id, 'name', p.full_name, 'sources', x.sources) order by p.full_name, p.id)
	  into v_liste
	  from (select pp.profile_id, jsonb_agg(distinct pp.source) as sources
	          from app.track_move_people(p_track_id) pp
	         where not exists (select 1 from public.workspace_members m
	                            where m.workspace_id = p_target and m.user_id = pp.profile_id)
	         group by pp.profile_id) x
	  join public.profiles p on p.id = x.profile_id;
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'non_member', 'items', v_liste));
	end if;

	select jsonb_agg(jsonb_build_object('card_id', c.id, 'title', c.title, 'sequence', s.name) order by c.title, c.id) into v_liste
	  from public.card_sequence_enrollments e
	  join public.cards c on c.id = e.card_id
	  join public.mail_sequences s on s.id = e.sequence_id
	 where e.card_id = any (v.card_ids) and e.status = 'active';
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'armed_sequence', 'items', v_liste));
	end if;

	select jsonb_agg(jsonb_build_object('card_id', c.id, 'title', c.title, 'subject', o.subject) order by c.title, o.created_at)
	  into v_liste
	  from public.mail_outbox o join public.cards c on c.id = o.card_id
	 where o.card_id = any (v.card_ids) and o.status in ('queued', 'sending');
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'queued_send', 'items', v_liste));
	end if;

	select jsonb_agg(jsonb_build_object('card_id', c.id, 'title', c.title, 'subject', d.subject) order by c.title, d.created_at)
	  into v_liste
	  from public.mail_drafts d join public.cards c on c.id = d.card_id
	 where d.card_id = any (v.card_ids) and d.status = 'pending';
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'pending_draft', 'items', v_liste));
	end if;

	select jsonb_agg(jsonb_build_object('field', f.label, 'type', f.type, 'target_type', t.type) order by f.label) into v_liste
	  from app.track_move_matches(p_track_id, p_target) m
	  join public.card_common_fields f on f.id = m.source_id
	  join public.card_common_fields t on t.id = m.target_id
	 where m.family = 'common_field' and m.action = 'conflict';
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'field_type_conflict', 'items', v_liste));
	end if;

	-- Le plafond de 420 minutes par personne et par jour, à l'arrivée (décision 969).
	select jsonb_agg(jsonb_build_object('profile_id', x.profile_id, 'name', p.full_name, 'day', x.worked_on, 'minutes', x.total)
	                 order by p.full_name, x.worked_on) into v_liste
	  from (
		select s.profile_id, s.worked_on, sum(s.minutes) as total
		  from public.time_entries s
		 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		    or (s.workspace_id = p_target
		        and (s.profile_id, s.worked_on) in (
				select d.profile_id, d.worked_on from public.time_entries d
				 where d.track_id = p_track_id or d.channel_id = any (v.channel_ids) or d.card_id = any (v.card_ids)))
		 group by s.profile_id, s.worked_on
		having sum(s.minutes) > 420) x
	  join public.profiles p on p.id = x.profile_id;
	if v_liste is not null then
		v_refus := v_refus || jsonb_build_array(jsonb_build_object('code', 'daily_cap_exceeded', 'items', v_liste));
	end if;

	return v_refus;
end;
$function$;

CREATE OR REPLACE FUNCTION app.trash_move_time_entries(p_cards uuid[], p_channels uuid[], p_to_channel uuid, p_to_track uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	s        public.time_entries;
	cible    uuid;
	nombre   integer := 0;
begin
	for s in
		select * from public.time_entries t
		 where t.card_id = any (coalesce(p_cards, '{}')) or t.channel_id = any (coalesce(p_channels, '{}'))
		 for update
	loop
		if p_to_channel is not null then
			select t.id into cible from public.time_entries t
			 where t.profile_id = s.profile_id and t.worked_on = s.worked_on and t.channel_id = p_to_channel and t.id <> s.id;
		else
			select t.id into cible from public.time_entries t
			 where t.profile_id = s.profile_id and t.worked_on = s.worked_on and t.track_id = p_to_track and t.id <> s.id;
		end if;
		if cible is not null then
			delete from public.time_entries t where t.id = s.id;
			update public.time_entries t set minutes = t.minutes + s.minutes where t.id = cible;
		else
			update public.time_entries t
			   set card_id = null,
			       channel_id = p_to_channel,
			       track_id = case when p_to_channel is null then p_to_track else null end
			 where t.id = s.id;
		end if;
		nombre := nombre + 1;
		cible := null;
	end loop;
	return nombre;
end;
$function$;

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
	perform app.require_superadmin();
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
	update public.time_entries set workspace_id = p_target_workspace_id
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
	insert into public.platform_events (actor_id, action, workspace_id, details)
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

CREATE OR REPLACE FUNCTION public.track_move_preview(p_track_id uuid, p_target_workspace_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track public.tracks%rowtype;
	v_from  public.workspaces%rowtype;
	v_to    public.workspaces%rowtype;
	v       record;
	v_refs  jsonb;
	v_costs jsonb;
	v_sans  jsonb;
	v_dups  jsonb;
begin
	perform app.require_superadmin();
	select * into v_track from public.tracks t where t.id = p_track_id;
	if v_track.id is null then
		perform app.raise_http_error(404, 'track_not_found');
	end if;
	select * into v_to from public.workspaces w where w.id = p_target_workspace_id;
	if v_to.id is null then
		perform app.raise_http_error(404, 'workspace_not_found');
	end if;
	select * into v_from from public.workspaces w where w.id = v_track.workspace_id;
	select * into v from app.track_move_scope(p_track_id);

	select coalesce(jsonb_object_agg(f.family, f.listes), '{}'::jsonb) into v_refs
	  from (
		select m.family, jsonb_build_object(
			'reused', coalesce(jsonb_agg(jsonb_build_object('source', m.source_name, 'target', m.target_name)
			                               order by m.source_name) filter (where m.action = 'reuse'), '[]'::jsonb),
			'created', coalesce(jsonb_agg(jsonb_build_object('source', m.source_name, 'target', coalesce(m.target_name, m.source_name))
			                               order by m.source_name) filter (where m.action = 'create'), '[]'::jsonb)) as listes
		  from app.track_move_matches(p_track_id, p_target_workspace_id) m
		 group by m.family) f;

	-- La valeur des temps déplacés, au coût du départ puis de l'arrivée, par devise (décision 966) : la règle de
	-- `valued_time`, le coût en vigueur le jour de la saisie, pour la personne, dans l'espace dit.
	with deplaces as (
		select s.* from public.time_entries s
		 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)),
	valeurs as (
		select e.espace, c.currency, sum(round(d.minutes * c.day_quarter_cost / 105, 2)) as montant
		  from deplaces d
		 cross join (values ('from', v_from.id), ('to', p_target_workspace_id)) e(espace, ws)
		  join lateral (select cp.day_quarter_cost, cp.currency from public.staff_costs cp
		                 where cp.workspace_id = e.ws and cp.profile_id = d.profile_id and cp.effective_on <= d.worked_on
		                 order by cp.effective_on desc limit 1) c on true
		 group by e.espace, c.currency)
	select jsonb_build_object(
		'minutes', (select coalesce(sum(d.minutes), 0) from deplaces d),
		'from', coalesce((select jsonb_agg(jsonb_build_object('currency', x.currency, 'amount', x.montant) order by x.currency)
		                    from valeurs x where x.espace = 'from'), '[]'::jsonb),
		'to', coalesce((select jsonb_agg(jsonb_build_object('currency', x.currency, 'amount', x.montant) order by x.currency)
		                  from valeurs x where x.espace = 'to'), '[]'::jsonb))
	  into v_costs;

	select jsonb_agg(jsonb_build_object('profile_id', p.id, 'name', p.full_name) order by p.full_name, p.id) into v_sans
	  from public.profiles p
	 where p.id in (select s.profile_id from public.time_entries s
	                 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids))
	   and not exists (select 1 from public.staff_costs cp where cp.workspace_id = p_target_workspace_id and cp.profile_id = p.id);

	-- Les mails déjà présents à l'arrivée (décision 972).
	select jsonb_agg(jsonb_build_object('subject', m.subject, 'received_at', m.received_at,
	                                    'target_card', tc.title, 'kept_in_card', t.card_id is null) order by m.received_at)
	  into v_dups
	  from public.mail_messages m
	  join public.mail_messages t on t.workspace_id = p_target_workspace_id and t.rfc822_message_id = m.rfc822_message_id
	  left join public.cards tc on tc.id = t.card_id
	 where m.id = any (v.message_ids);

	return jsonb_build_object(
		'track', jsonb_build_object('id', v_track.id, 'name', v_track.name, 'slug', v_track.slug),
		'from', jsonb_build_object('id', v_from.id, 'name', v_from.name, 'slug', v_from.slug),
		'to', jsonb_build_object('id', v_to.id, 'name', v_to.name, 'slug', v_to.slug, 'inbound_domain', v_to.inbound_domain),
		'counts', jsonb_build_object(
			'channels', pg_catalog.cardinality(v.channel_ids),
			'cards', pg_catalog.cardinality(v.card_ids),
			'messages', pg_catalog.cardinality(v.message_ids),
			'attachments', (select count(*) from public.mail_attachments a where a.message_id = any (v.message_ids)),
			'comments', (select count(*) from public.card_comments c where c.card_id = any (v.card_ids) and c.deleted_at is null),
			'time_entries', (select count(*) from public.time_entries s
			                  where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)),
			'budgets', (select count(*) from public.budgets b where b.track_id = p_track_id),
			'costs', (select count(*) from public.card_costs c where c.card_id = any (v.card_ids)),
			'revenues', (select count(*) from public.card_revenues r where r.card_id = any (v.card_ids)),
			'webhooks', (select count(*) from public.webhook_endpoints w where w.channel_id = any (v.channel_ids)),
			'views', (select count(*) from public.saved_views s where s.channel_id = any (v.channel_ids))),
		'referentials', v_refs,
		'costs', v_costs || jsonb_build_object('without_cost', coalesce(v_sans, '[]'::jsonb)),
		'duplicates', coalesce(v_dups, '[]'::jsonb),
		'addresses', jsonb_build_object('inbound_domain', v_to.inbound_domain, 'cards', pg_catalog.cardinality(v.card_ids)),
		'refusals', app.track_move_refusals(p_track_id, p_target_workspace_id));
end;
$function$;

CREATE OR REPLACE FUNCTION public.rentabilite_affaires(p_debut date DEFAULT NULL::date, p_fin date DEFAULT NULL::date, p_card uuid DEFAULT NULL::uuid)
 RETURNS TABLE(workspace_id uuid, track_id uuid, channel_id uuid, card_id uuid, node_kind text, archivee boolean, currency text, recettes_prevues numeric, recettes_reelles numeric, lignes_recette integer, lignes_recette_sans_reel integer, couts_prevus numeric, couts_reels numeric, lignes_cout integer, lignes_cout_sans_reel integer, personnel numeric, minutes bigint, minutes_non_valorisees bigint, shared boolean)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
#variable_conflict use_column
declare
	espace_carte uuid;
begin
	if not exists (select 1 from public.workspaces w where app.is_workspace_admin(w.id)) then
		raise exception 'rentabilite_reservee' using errcode = '42501',
			detail = 'La rentabilité soustrait le coût de toute l''équipe : elle est réservée aux administrateurs de l''espace.';
	end if;
	if p_card is not null then
		select c.workspace_id into espace_carte
		  from public.cards c where c.id = p_card and c.deleted_at is null;
		-- Une affaire qu'il ne lit pas rend zéro ligne ; une affaire qu'il lit sans administrer son espace est refusée.
		if espace_carte is not null and not app.is_workspace_admin(espace_carte) then
			raise exception 'rentabilite_reservee' using errcode = '42501',
				detail = 'La rentabilité soustrait le coût de toute l''équipe : elle est réservée aux administrateurs de l''espace.';
		end if;
	end if;

	return query
	-- `CRM-111` T5.1 (docs/SPEC-rattachements.md §6, décision 643) : une ligne par RATTACHEMENT lisible — son chemin, son
	-- état, son archivage —, `shared` vrai quand l'affaire en a plusieurs. Les sommes de l'affaire se calculent une fois,
	-- sur `cartes`, puis se rappellent sur chacune de ses lignes : la jointure par rattachement ne les multiplie jamais.
	with affaires as (
		select c.id, c.workspace_id, ch.track_id, pl.channel_id, n.kind, pl.archived_at is not null as archivee, c.currency,
		       count(*) over (partition by c.id) > 1 as partagee
		  from public.cards c
		  join public.card_placements pl on pl.card_id = c.id
		  join public.channels ch on ch.id = pl.channel_id
		  join public.workflow_steps s on s.id = pl.current_step_id
		  join public.workflow_nodes_catalog n on n.id = s.node_id
		 where c.deleted_at is null
		   and app.is_workspace_admin(c.workspace_id)
		   and (p_card is null or c.id = p_card)
	),
	cartes as (
		select distinct a.id, a.currency from affaires a
	),
	recettes as (
		select r.card_id, a.currency,
		       sum(r.estimated_amount) as prevu,
		       count(*)::integer as lignes,
		       count(*) filter (where r.settled_at is null and r.actual_amount is null)::integer as sans_reel,
		       bool_or(r.settled_at is not null
		               and not exists (select 1 from public.card_revenue_actuals x where x.card_revenue_id = r.id)) as soldee_a_zero,
		       sum((select sum(x.amount) from public.card_revenue_actuals x
		             where x.card_revenue_id = r.id
		               and (p_debut is null or x.received_on >= p_debut)
		               and (p_fin is null or x.received_on <= p_fin))) as reel_periode
		  from public.card_revenues r
		  join cartes a on a.id = r.card_id
		 group by r.card_id, a.currency
	),
	couts as (
		select k.card_id, b.currency,
		       sum(k.estimated_cost) as prevu,
		       count(*)::integer as lignes,
		       count(*) filter (where k.settled_at is null and k.actual_cost is null)::integer as sans_reel,
		       bool_or(k.settled_at is not null
		               and not exists (select 1 from public.card_cost_actuals x where x.card_cost_id = k.id)) as soldee_a_zero,
		       sum((select sum(x.amount) from public.card_cost_actuals x
		             where x.card_cost_id = k.id
		               and (p_debut is null or x.spent_on >= p_debut)
		               and (p_fin is null or x.spent_on <= p_fin))) as reel_periode
		  from public.card_costs k
		  join cartes a on a.id = k.card_id
		  join public.budgets b on b.id = k.budget_id
		 group by k.card_id, b.currency
	),
	-- Le temps NON VALORISÉ (devise nulle) se range sous la devise de l'affaire : il n'a pas de montant, seulement des
	-- minutes, et une ligne de devise nulle laisserait l'écran sans tableau où ranger l'affaire (§5, précision de T2).
	temps as (
		select t.card_id, coalesce(t.currency, a.currency) as currency,
		       sum(t.amount) as montant,
		       sum(t.minutes)::bigint as minutes,
		       coalesce(sum(t.minutes) filter (where t.amount is null), 0)::bigint as non_valorisees
		  -- `CRM-111` T4.1 : une saisie partagée paraît sous chaque rattachement lisible ; l'affaire n'en compte qu'UNE ligne
		  -- par personne et devise (§6 : le temps de l'affaire est compté une fois). La ventilation par rattachement est T5.
		  from (select distinct on (tv.profile_id, tv.card_id, tv.currency) tv.*
		          from public.valued_time(coalesce(p_debut, '-infinity'::date), coalesce(p_fin, 'infinity'::date),
		                                     null, null, p_card) tv
		         order by tv.profile_id, tv.card_id, tv.currency, tv.channel_id) t
		  join cartes a on a.id = t.card_id
		 group by t.card_id, coalesce(t.currency, a.currency)
	),
	cles as (
		select x.card_id, x.currency from recettes x
		union select x.card_id, x.currency from couts x
		union select x.card_id, x.currency from temps x
	)
	select a.workspace_id, a.track_id, a.channel_id, a.id, a.kind, a.archivee, k.currency,
	       round(r.prevu, 2),
	       round(case when r.reel_periode is not null or r.soldee_a_zero then coalesce(r.reel_periode, 0) end, 2),
	       coalesce(r.lignes, 0),
	       coalesce(r.sans_reel, 0),
	       round(c.prevu, 2),
	       round(case when c.reel_periode is not null or c.soldee_a_zero then coalesce(c.reel_periode, 0) end, 2),
	       coalesce(c.lignes, 0),
	       coalesce(c.sans_reel, 0),
	       round(t.montant, 2),
	       coalesce(t.minutes, 0)::bigint,
	       coalesce(t.non_valorisees, 0)::bigint,
	       a.partagee
	  from cles k
	  join affaires a on a.id = k.card_id
	  left join recettes r on r.card_id = k.card_id and r.currency is not distinct from k.currency
	  left join couts c    on c.card_id = k.card_id and c.currency is not distinct from k.currency
	  left join temps t    on t.card_id = k.card_id and t.currency is not distinct from k.currency
	 order by a.track_id, a.channel_id, a.id, k.currency nulls last;
end;
$function$;

-- =============================================================================================
-- 7. Les commentaires (docs/SPEC-temps.md §12)
-- =============================================================================================

comment on table public.time_entries is 'CRM-098 ; INC-286 lot 3 — docs/SPEC-temps.md §3.2, §12. Temps passé par une personne un jour donné (`worked_on`) sur un track, un channel ou une affaire, en minutes (quart = 105, journée = 420). Plafond de 420 minutes par personne et par jour, tous espaces confondus.';
comment on table public.staff_costs is 'CRM-098 ; INC-286 lot 3 — docs/SPEC-temps.md §3.1, §12. Coût d''un quart de journée (105 minutes) d''une personne dans un espace (`day_quarter_cost`), versionné par date d''effet (`effective_on`). Immuable ; non rétroactif sauf la première version ; supprimable avant son effet.';
comment on function app.can_write_time_entry(uuid, uuid, uuid, uuid, uuid) is 'CRM-098 ; INC-286 lot 3 — docs/SPEC-temps.md §5.2, §12. L''appelant peut-il écrire cette saisie : la sienne, ou celle d''un membre s''il est administrateur, sur une cible que LA PERSONNE de la saisie lit.';
comment on function public.valued_time(date, date, uuid, uuid, uuid) is 'CRM-098 et CRM-111 T4.1 — docs/SPEC-temps.md §6.2, §12, docs/SPEC-rattachements.md §6 ; CRM-161 T3.c — docs/SPEC-espace-courant.md §16.8.2 ; INC-286 lot 3. Temps (minutes) et coût valorisé (`amount`) par la version en vigueur le jour travaillé, par personne × cible × devise (`currency`), sous la RLS de l''appelant ; `amount` null sans version lisible. Une saisie d''affaire paraît sous chaque channel rattaché lisible, `shared` vrai s''il y en a plusieurs : un total la compte une fois. workspace_id : l''espace de la saisie.';

-- =============================================================================================
-- 8. La vérification finale : mêmes comptes, même empreinte, aucun ancien nom
-- =============================================================================================

do $$
declare
	n_temps  integer;
	n_couts  integer;
	f_temps  text;
	f_couts  text;
	reste    text;
begin
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg(s::text, '|' order by s.id)), '') into n_temps, f_temps from public.time_entries s;
	select pg_catalog.count(*), coalesce(pg_catalog.md5(pg_catalog.string_agg(c::text, '|' order by c.id)), '') into n_couts, f_couts from public.staff_costs c;
	if n_temps::text <> pg_catalog.current_setting('inc286.l3_n_temps') or n_couts::text <> pg_catalog.current_setting('inc286.l3_n_couts') then
		raise exception 'inc286_comptes_differents' using errcode = '22023',
			detail = pg_catalog.format('time_entries %s / %s, staff_costs %s / %s', n_temps, pg_catalog.current_setting('inc286.l3_n_temps'), n_couts, pg_catalog.current_setting('inc286.l3_n_couts'));
	end if;
	if f_temps <> pg_catalog.current_setting('inc286.l3_f_temps') or f_couts <> pg_catalog.current_setting('inc286.l3_f_couts') then
		raise exception 'inc286_empreinte_differente' using errcode = '22023', detail = 'une ligne a changé : le renommage doit les laisser identiques';
	end if;
	-- Aucun ancien objet : tables, fonctions, colonnes, contraintes, déclencheurs, politiques.
	select pg_catalog.string_agg(x, ', ') into reste from (
		select 'table ' || c.relname as x from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid = c.relnamespace
		 where n.nspname = 'public' and (c.relname ~ '^(saisies_temps|couts_personnel)' )
		union all select 'fonction ' || n.nspname || '.' || p.proname from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
		 where n.nspname in ('public', 'app') and p.proname ~ '^(saisies_temps|couts_personnel|saisie_temps_permise|temps_valorise)'
		union all select 'colonne ' || a.attrelid::regclass::text || '.' || a.attname from pg_catalog.pg_attribute a
		 where a.attrelid in ('public.time_entries'::regclass, 'public.staff_costs'::regclass) and not a.attisdropped and a.attname in ('jour', 'date_effet', 'cout_quart', 'devise')
		union all select 'contrainte ' || o.conname from pg_catalog.pg_constraint o where o.conrelid in ('public.time_entries'::regclass, 'public.staff_costs'::regclass) and o.conname ~ '^(saisies_temps|couts_personnel)'
		union all select 'index ' || i.indexname from pg_catalog.pg_indexes i where i.schemaname = 'public' and i.tablename in ('time_entries', 'staff_costs') and i.indexname ~ '^(saisies_temps|couts_personnel)'
		union all select 'déclencheur ' || g.tgname from pg_catalog.pg_trigger g where g.tgrelid in ('public.time_entries'::regclass, 'public.staff_costs'::regclass) and not g.tgisinternal and g.tgname ~ '^(saisies_temps|couts_personnel)'
		union all select 'politique ' || l.policyname from pg_catalog.pg_policies l where l.tablename in ('time_entries', 'staff_costs') and l.policyname ~ '^(saisies_temps|couts_personnel)'
	) q;
	if reste is not null then
		raise exception 'inc286_ancien_nom' using errcode = '22023', detail = reste;
	end if;
	-- Aucun corps de fonction ne cite plus un ancien nom (le verrou consultatif du plafond garde sa chaîne : `'saisies_temps:'`).
	select pg_catalog.string_agg(n.nspname || '.' || p.proname, ', ') into reste
	  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
	 where n.nspname in ('public', 'app')
	   and p.prosrc ~ '\m(couts_personnel|temps_valorise|saisie_temps_permise|cout_quart|date_effet)\M|\msaisies_temps\M(?!:)';
	if reste is not null then
		raise exception 'inc286_corps_ancien_nom' using errcode = '22023',
			detail = pg_catalog.format('un corps cite encore un ancien nom : %s (un corps ajouté entre le relevé et l''application ?)', reste);
	end if;
	raise notice 'INC-286 lot 3 : % saisie(s) de temps et % version(s) de coût renommées, empreintes identiques', n_temps, n_couts;
end;
$$;
\endif
