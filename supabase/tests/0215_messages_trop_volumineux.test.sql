-- @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : les deux colonnes d'un message trop volumineux — les deux ou aucune, la liste fermée, la taille strictement positive ;
--           écriture réservée au service, lecture sous les politiques de la table
-- @verifies docs/SPEC-mail-subsystem.md §38.6 (ce que la base garde ; preuve 2) ; docs/SCHEMA.md « Migration `0215` » ; docs/JOURNAL.md décision 1107 ; CLAUDE.md §10 (la base décide)
--
-- Le message de la preuve est inséré SOUS `service_role` (le rôle du service `mail-sync`) ; les refus d'écriture sont éprouvés sous `authenticated` et `anon`. Le `rollback` final rend la base intacte.

begin;

create extension if not exists pgtap with schema extensions;

select plan(16);

create or replace function pg_temp.refus(p_sql text) returns text[] language plpgsql as $$
declare
	v_etat text; v_message text;
begin
	execute p_sql;
	return array['aucun refus'];
exception when others then
	get stacked diagnostics v_etat = returned_sqlstate, v_message = message_text;
	return array[v_etat, v_message];
end;
$$;
grant execute on function pg_temp.refus(text) to anon, authenticated, service_role;

create or replace function pg_temp.endosser(utilisateur uuid) returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims', json_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;

-- Un message de la preuve : écrit en service, comme le fait `mail-sync`.
create or replace function pg_temp.message(p_id text, p_raison text, p_taille bigint) returns uuid language plpgsql as $$
declare
	v_id uuid;
begin
	insert into public.mail_messages (workspace_id, rfc822_message_id, from_address, subject, body_skip_reason, raw_size_bytes)
	values ('5eed0000-0000-4000-8000-000000000001', '<tst-inc393-' || p_id || '@exemple.test>', 'expediteur@exemple.test', 'Gros message ' || p_id, p_raison, p_taille)
	returning id into v_id;
	return v_id;
end;
$$;
grant execute on function pg_temp.message(text, text, bigint) to service_role;

set local role service_role;

-- 1. Les colonnes existent, nulles par défaut ; un message ordinaire s'écrit comme avant
select has_column('public', 'mail_messages', 'body_skip_reason', '1 — `mail_messages.body_skip_reason` existe');
select has_column('public', 'mail_messages', 'raw_size_bytes', '2 — `mail_messages.raw_size_bytes` existe');

create temp table pg_temp.ids (nom text primary key, id uuid);
grant select on pg_temp.ids to anon, authenticated, service_role;
insert into pg_temp.ids values ('ordinaire', pg_temp.message('ordinaire', null, null));
select ok(
	(select body_skip_reason is null and raw_size_bytes is null from public.mail_messages where id = (select id from pg_temp.ids where nom = 'ordinaire')),
	'3 — un message ordinaire s''écrit sans raison ni taille (les colonnes sont nulles par défaut)');

-- 2. Un message trop volumineux : les deux, ensemble
insert into pg_temp.ids values ('gros', pg_temp.message('gros', 'too_large', 47185920));
select is(
	(select body_skip_reason || ':' || raw_size_bytes from public.mail_messages where id = (select id from pg_temp.ids where nom = 'gros')),
	'too_large:47185920',
	'4 — un message trop volumineux porte sa raison et sa taille annoncée');

-- 3. Les contraintes
select is((pg_temp.refus($$ select pg_temp.message('sans-taille', 'too_large', null) $$))[1], '23514', '5 — la raison sans la taille est refusée (mail_messages_body_skip_coherent)');
select is((pg_temp.refus($$ select pg_temp.message('sans-raison', null, 47185920) $$))[1], '23514', '6 — la taille sans la raison est refusée (mail_messages_body_skip_coherent)');
select is((pg_temp.refus($$ select pg_temp.message('raison-inconnue', 'trop_beau', 100) $$))[1], '23514', '7 — une raison hors de la liste fermée est refusée');
select is((pg_temp.refus($$ select pg_temp.message('taille-nulle', 'too_large', 0) $$))[1], '23514', '8 — une taille nulle est refusée (strictement positive)');
select is((pg_temp.refus($$ select pg_temp.message('taille-negative', 'too_large', -5) $$))[1], '23514', '9 — une taille négative est refusée');
select is(
	(pg_temp.refus($$ update public.mail_messages set body_skip_reason = null where id = (select id from pg_temp.ids where nom = 'gros') $$))[1],
	'23514',
	'10 — on n''efface pas la raison en gardant la taille');

-- 4. L'écriture est réservée au service
set local role authenticated;
select is(
	(pg_temp.refus($$ update public.mail_messages set body_skip_reason = 'too_large', raw_size_bytes = 10 where id = (select id from pg_temp.ids where nom = 'ordinaire') $$))[1],
	'42501',
	'11 — `authenticated` ne peut pas poser la raison et la taille d''un message (privilège refusé)');
select is(
	(pg_temp.refus($$ update public.mail_messages set body_skip_reason = null, raw_size_bytes = null where id = (select id from pg_temp.ids where nom = 'gros') $$))[1],
	'42501',
	'12 — `authenticated` ne peut pas effacer la raison et la taille d''un message trop volumineux');
select is((pg_temp.refus($$ insert into public.mail_messages (workspace_id, rfc822_message_id, from_address, body_skip_reason, raw_size_bytes) values ('5eed0000-0000-4000-8000-000000000001', '<tst-inc393-auth@exemple.test>', 'a@exemple.test', 'too_large', 10) $$))[1], '42501', '13 — `authenticated` ne peut pas insérer un message trop volumineux');
reset role;

set local role anon;
select is((pg_temp.refus($$ update public.mail_messages set body_skip_reason = 'too_large', raw_size_bytes = 10 $$))[1], '42501', '14 — `anon` ne peut rien écrire de ces colonnes');
reset role;

-- 5. La lecture suit les politiques de la table : une personne authentifiée lit les deux colonnes (le message qu'elle voit porte son état)
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');
select lives_ok(
	$$ select body_skip_reason, raw_size_bytes from public.mail_messages limit 1 $$,
	'15 — `authenticated` peut LIRE les deux colonnes (sous les politiques de la table)');
reset role;

-- Le seed porte désormais UN message trop volumineux, déposé par le vrai chemin (docs/SPEC-seed.md §60) : la preuve de « rien n'a été repris de l'existant » compte les messages `too_large` qui n'ont ni cet
-- identifiant de preuve ni celui du seed — il n'y en a aucun.
select is(
	(select count(*)::int from public.mail_messages
	  where body_skip_reason is not null
	    and id <> (select id from pg_temp.ids where nom = 'gros')
	    and rfc822_message_id <> '<seed-message-trop-volumineux@p2enjoy.test>'),
	0,
	'16 — aucun autre message n''est « trop volumineux » : rien n''a été repris de l''existant');

select * from finish();
rollback;
