-- @verifies CRM-156 (docs/BACKLOG.md) — tranche T2 : le compte de l'assertion 5 inclut `app.transferer_message` et
-- @verifies CRM-130 (docs/BACKLOG.md) — tranche T1 : le compte de l'assertion 5 inclut neuf fonctions des couloirs (docs/SPEC-couloirs.md §5.4 ; révision, décision 51)
--           `remove_message_transfer` (docs/SPEC-mail-subsystem.md §32.7 ; révision, décision 51)
-- @verifies CRM-138 (docs/BACKLOG.md) — tranche T1 : le compte de l'assertion 5 inclut `delete_message` et `restore_message`
-- @verifies CRM-112 (docs/BACKLOG.md) — tranche T2.a : le compte des levées « introuvable » révisé (décision 51), +1
-- @verifies CRM-120 (docs/BACKLOG.md) — tranche T2 : les refus « introuvable » rendent 404 — la fonction qui lève,
--           sa forme (SQLSTATE `PGRST`, code `P0002` et message inchangés dans le corps, statut dans le détail), ses
--           privilèges, plus aucune levée de `P0002`, et deux refus réels : un 404 sous la RLS, le 409 de
--           `outbox_not_reschedulable`
-- @verifies CRM-127 (docs/BACKLOG.md) — tranche T2 : le compte de l'assertion 5 inclut ses deux fonctions (migration 0151)
-- @verifies CRM-128 (docs/BACKLOG.md) — tranche T2 : le compte de l'assertion 5 inclut ses deux fonctions (migration 0162,
--           docs/SPEC-mails-prepares.md §3.4, §3.5)
-- @verifies CRM-135 (docs/BACKLOG.md) — le compte de l'assertion 5 inclut `mail_inbound_account_record_poll_failure`
--           (migration 0170, docs/SPEC-mail-subsystem.md §24.3), et son témoin 5 bis la nomme
-- @verifies CRM-137 (docs/BACKLOG.md) — le compte de l'assertion 5 inclut `classification_candidates` (migration 0172,
--           docs/SPEC-mail-subsystem.md §26.2), et son témoin 5 ter la nomme
-- @verifies CRM-143 (docs/BACKLOG.md) — le compte de l'assertion 5 inclut `acknowledge_unscanned_attachment` (migration
--           0173, docs/SPEC-pieces-jointes.md §17.3), et son témoin 5 quater la nomme
-- @verifies CRM-144 (docs/BACKLOG.md) — tranche T1 : le compte de l'assertion 5 inclut `cancel_outbound_email` et
--           `retry_outbound_email` (migration 0176, docs/SPEC-mail-subsystem.md §28.3, §28.4), leurs témoins 5 quinquies
--           et 5 sexies les nomment, et l'assertion 6 admet `app.outbox_refuser_etat`, qui lève les refus d'état en 409
--           (décision 906)
-- @verifies docs/SPEC-refus-404.md §2, §3, §4 ; docs/JOURNAL.md décisions 762 et 797 ; CLAUDE.md §10
--
-- Le `rollback` final rend la base intacte.
-- @verifies CRM-141 (docs/BACKLOG.md) — tranche T1 : trois fonctions des pastilles lèvent leur « introuvable » par
--           `app.raise_http_error(404, …)` (docs/SPEC-mail-subsystem.md §31.4, §31.5 ; inventaire révisé, décision 51)

begin;

create extension if not exists pgtap with schema extensions;

select plan(14);

-- Le refus levé par une requête, tel que PostgREST le lit : SQLSTATE, message, détail.
create or replace function pg_temp.refus(p_sql text) returns text[] language plpgsql as $$
declare
	v_etat text; v_message text; v_detail text;
begin
	execute p_sql;
	return array['aucun refus'];
exception when others then
	get stacked diagnostics v_etat = returned_sqlstate, v_message = message_text, v_detail = pg_exception_detail;
	return array[v_etat, v_message, v_detail];
end;
$$;
grant execute on function pg_temp.refus(text) to authenticated;

create or replace function pg_temp.endosser(utilisateur uuid) returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims', json_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;

-- 1. La fonction
select has_function('app', 'raise_http_error', array['integer', 'text'], '1 — `app.raise_http_error(integer, text)` existe');

select is(
	pg_temp.refus($$ select app.raise_http_error(404, 'x_not_found') $$),
	array['PGRST', '{"code": "P0002", "message": "x_not_found"}', '{"status": 404, "headers": {}}'],
	'2 — elle lève `PGRST`, le code `P0002` et le message en JSON, le statut 404 dans le détail');

select ok(
	has_function_privilege('authenticated', 'app.raise_http_error(integer, text)', 'execute')
	and has_function_privilege('service_role', 'app.raise_http_error(integer, text)', 'execute')
	and not has_function_privilege('anon', 'app.raise_http_error(integer, text)', 'execute'),
	'3 — exécutable par `authenticated` et `service_role` (fonctions à droits de l''appelant), jamais par `anon`');

-- 2. L'inventaire réécrit
select is(
	(select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname in ('public', 'app') and p.prosrc ~* 'raise[^;]*errcode\s*=\s*''P0002'''),
	0,
	'4 — plus aucune fonction de `public` ni d''`app` ne lève `P0002` par `errcode` (le code ne vit plus que dans le corps)');

select is(
	(select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname in ('public', 'app') and p.prosrc ~ 'app\.raise_http_error\(404, '),
	-- RÉVISÉ PAR `CRM-127` T2 (migration 0151), non relâché : deux fonctions de plus lèvent par ce chemin,
	-- `mail_inbound_account_record_sync` et `authorize_mail_connection_test` (docs/SPEC-mail-subsystem.md §23.2, §23.3).
	-- RÉVISÉ PAR `CRM-112` T2.a (migration 0155), non relâché : `app.workflow_transition_required_common_fields_avant` refuse
	-- une transition inconnue par ce chemin (`transition_not_found`, docs/SPEC-champs-communs.md §5).
	-- RÉVISÉ PAR `CRM-135` (migration 0170), non relâché : `mail_inbound_account_record_poll_failure` refuse un compte
	-- inconnu par ce chemin (`account_not_found`, docs/SPEC-mail-subsystem.md §24.3). Le témoin 5 bis la nomme.
	-- RÉVISÉ PAR `CRM-137` (migration 0172), non relâché : `classification_candidates` refuse un message illisible ou
	-- inexistant par ce chemin (`message_not_found`, docs/SPEC-mail-subsystem.md §26.2). Le témoin 5 ter la nomme.
	-- RÉVISÉ PAR `CRM-143` (migration 0173), non relâché : `acknowledge_unscanned_attachment` refuse une pièce inconnue ou
	-- d'un message invisible par ce chemin (`attachment_not_found`, docs/SPEC-pieces-jointes.md §17.3). Le témoin 5 quater
	-- la nomme.
	-- RÉVISÉ PAR `CRM-144` T1 (migration 0176), non relâché : `cancel_outbound_email` et `retry_outbound_email` refusent un
	-- envoi inconnu, digest ou d'une affaire illisible par ce chemin (`outbox_not_found`, docs/SPEC-mail-subsystem.md
	-- §28.3, §28.4). Les témoins 5 quinquies et 5 sexies les nomment.
	-- RÉVISÉ PAR `CRM-138` T1 (migration 0180), non relâché : `delete_message` et `restore_message` refusent un message
	-- inconnu, illisible ou hors de la corbeille visible par ce chemin (`message_not_found`, docs/SPEC-mail-subsystem.md §29.3,
	-- §29.4) ; `pgTAP 0169` les éprouve.
	-- RÉVISÉ PAR `CRM-141` T1 (migration 0183), non relâché : trois fonctions de plus lèvent par ce chemin —
	-- `app.label_gesture_guard` (`message_not_found`), `set_message_label` (`label_not_found`) et
	-- `record_label_evaluation` (`evaluation_not_found`) (docs/SPEC-mail-subsystem.md §31.4, §31.5) ; `pgTAP 0172` les éprouve.
	-- RÉVISÉ PAR `CRM-156` T2 (migration 0190), non relâché : `app.transferer_message` (`message_not_found`) et
	-- `remove_message_transfer` (`transfer_not_found`) lèvent par ce chemin (docs/SPEC-mail-subsystem.md §32.7) ;
	-- `pgTAP 0178` les éprouve.
	-- RÉVISÉ PAR `CRM-162` T1 (migration 0197, décision 51), non relâché : `track_move_preview` et `move_track` refusent un track ou un espace
	-- inconnu par ce chemin (`track_not_found`, `workspace_not_found`, docs/SPEC-deplacement-track.md §5, §6) ; `pgTAP 0184`.
	-- RÉVISÉ PAR `CRM-130` T1 (migration 0209), non relâché : neuf fonctions de plus lèvent par ce chemin — `app.lane_exiger_channel`,
	-- `app.lane_exiger_droit`, `app.lane_exiger_droit_channel` et `lane_create`, `lane_update`, `lane_delete`, `lane_import`,
	-- `lane_place`, `lane_set_collapsed` (`channel_not_found`, `track_not_found`, `workspace_not_found`, `lane_not_found`,
	-- docs/SPEC-couloirs.md §5.4) ; `pgTAP 0194` les éprouve.
	55,
	'5 — les vingt-sept fonctions « introuvable » de CRM-120, les deux de CRM-127, celle de CRM-112, les deux de CRM-128 (`send_email_draft`, `discard_email_draft`), celle de CRM-135 (`mail_inbound_account_record_poll_failure`), celle de CRM-137 (`classification_candidates`) et celle de CRM-143 (`acknowledge_unscanned_attachment`) et les deux de CRM-144 (`cancel_outbound_email`, `retry_outbound_email`) et les deux de CRM-138 (`delete_message`, `restore_message`) et les trois de CRM-141 (`app.label_gesture_guard`, `set_message_label`, `record_label_evaluation`) et les deux de CRM-156 (`app.transferer_message`, `remove_message_transfer`) et les deux de CRM-162 (`track_move_preview`, `move_track`) lèvent par `app.raise_http_error(404, …)`');

select ok(
	(select p.prosrc ~ 'app\.raise_http_error\(404, ''account_not_found''\)'
	   from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'mail_inbound_account_record_poll_failure'),
	'5 bis — témoin : `mail_inbound_account_record_poll_failure` (CRM-135) est l''une des 37, et refuse un compte inconnu par `app.raise_http_error(404, ''account_not_found'')`');

select ok(
	(select p.prosrc ~ 'app\.raise_http_error\(404, ''message_not_found''\)'
	   from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'classification_candidates'),
	'5 ter — témoin : `classification_candidates` (CRM-137) est l''une des 37, et refuse un message illisible par `app.raise_http_error(404, ''message_not_found'')`');

select ok(
	(select p.prosrc ~ 'app\.raise_http_error\(404, ''attachment_not_found''\)'
	   from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'acknowledge_unscanned_attachment'),
	'5 quater — témoin : `acknowledge_unscanned_attachment` (CRM-143) est l''une des 37, et refuse une pièce inconnue par `app.raise_http_error(404, ''attachment_not_found'')`');

select ok(
	(select p.prosrc ~ 'app\.raise_http_error\(404, ''outbox_not_found''\)'
	   from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'cancel_outbound_email'),
	'5 quinquies — témoin : `cancel_outbound_email` (CRM-144) est l''une des 37, et refuse un envoi inconnu par `app.raise_http_error(404, ''outbox_not_found'')`');

select ok(
	(select p.prosrc ~ 'app\.raise_http_error\(404, ''outbox_not_found''\)'
	   from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'retry_outbound_email'),
	'5 sexies — témoin : `retry_outbound_email` (CRM-144) est l''une des 37, et refuse un envoi inconnu par `app.raise_http_error(404, ''outbox_not_found'')`');

-- RÉVISÉ PAR `CRM-144` T1 (migration 0176), non relâché : `app.outbox_refuser_etat` lève les refus d'état de l'annulation
-- et de la reprise en 409 (`outbox_sending`, `outbox_sent`, `outbox_failed`, `outbox_cancelled`, `outbox_queued`,
-- `outbox_uncertain` — docs/SPEC-mail-subsystem.md §28.3, §28.4, décision 906). La liste est triée, pour ne plus dépendre
-- de l'ordre du catalogue.
select is(
	(select array_agg(p.proname::text order by p.proname) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname in ('public', 'app') and p.prosrc ~ 'app\.raise_http_error\(409, '),
	array['outbox_refuser_etat', 'reschedule_outbound_email'],
	'6 — seules `reschedule_outbound_email` (décision 797) et `app.outbox_refuser_etat` (décision 906) lèvent par `app.raise_http_error(409, …)`');

-- 3. Deux refus réels
select is(
	pg_temp.refus($$ select public.reschedule_outbound_email('00000000-0000-4000-8000-0000000000ff', 'timeout', 60) $$),
	array['PGRST', '{"code": "P0002", "message": "outbox_not_reschedulable"}', '{"status": 409, "headers": {}}'],
	'7 — un envoi absent ou qui n''est plus en cours ne se reprogramme pas : 409');

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
select is(
	pg_temp.refus($$ select public.export_contacts('00000000-0000-4000-8000-0000000000ff') $$),
	array['PGRST', '{"code": "P0002", "message": "workspace_not_found"}', '{"status": 404, "headers": {}}'],
	'8 — sous la session d''une personne, un espace qui n''est pas le sien est introuvable : 404, message inchangé');
reset role;

select is(
	pg_temp.refus($$ select public.set_default_workflow('00000000-0000-4000-8000-0000000000ff') $$),
	array['PGRST', '{"code": "P0002", "message": "workflow introuvable"}', '{"status": 404, "headers": {}}'],
	'9 — un message à espace reste tel quel (`workflow introuvable`)');

select * from finish();
rollback;
