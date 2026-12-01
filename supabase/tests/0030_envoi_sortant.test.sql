-- @verifies CRM-144 (docs/BACKLOG.md) — tranche T5 : l'identité de Camille lue par défaut, le seed en portant trois
--           (docs/SPEC-seed.md §42 ; décision 913)
-- @verifies CRM-058 (docs/BACKLOG.md) — la garde de la file d'envoi et son quota
-- @verifies CRM-058 (docs/BACKLOG.md) — tranche 2 : assertion révisée par les migrations 106 et 107 (docs/SPEC-mail-subsystem.md §19 bis.3)
-- @verifies docs/SPEC-mail-subsystem.md §19.4 (les six refus, le quota), §19.5 (les trois effets),
--           §19.8 (limites figées)
-- @verifies docs/SPEC-permissions-rls.md §4 ; docs/JOURNAL.md décision 330
-- @verifies CRM-111 T2.4.4 (docs/BACKLOG.md) — les colonnes de rattachement se lisent et se mettent à jour sur
--           `card_placements` (docs/SPEC-rattachements.md §3.2, §5)
-- @verifies INC-335 (docs/BACKLOG.md, correctif de la décision 805, T1) — l'identité de service ne s'emprunte plus,
--           administratrice comprise (docs/SPEC-mail-subsystem.md §14.2, §19.4) ; le chemin nominal de
--           l'administratrice passe par SA identité (docs/SPEC-seed.md §2.18)
--
-- LA GARDE EST ÉPROUVÉE PAR SES REFUS, un par un et dans l'ordre où elle les oppose : un refus qui
-- surviendrait pour la mauvaise raison — la card avant l'identité, par exemple — renseignerait
-- l'appelant sur l'existence d'objets qu'il n'a pas le droit de voir.

begin;

create extension if not exists pgtap with schema extensions;

select plan(23);

create or replace function pg_temp.endosser(utilisateur uuid)
returns void language plpgsql as $$
begin
	perform set_config('request.jwt.claims',
		json_build_object('sub', utilisateur::text, 'role', 'authenticated')::text, true);
	execute 'set local role authenticated';
end;
$$;
create or replace function pg_temp.redevenir_proprietaire()
returns void language plpgsql as $$
begin
	execute 'reset role';
	perform set_config('request.jwt.claims', '', true);
end;
$$;

create temporary table pg_temp_ref (nom text primary key, valeur text);
grant all on pg_temp_ref to authenticated, service_role;

insert into pg_temp_ref
select 'identite_service', id::text from public.mail_outbound_identities where owner_id is null;
insert into pg_temp_ref
select 'identite_driss', id::text from public.mail_outbound_identities
 where owner_id = '5eed0000-0000-4000-8000-000000000012';
-- RÉVISÉ PAR `CRM-144` T5 (décision 913), non relâché : Camille porte en plus les deux identités de démonstration de
-- l'outbox (docs/SPEC-seed.md §42) ; sa lecture vise son identité PAR DÉFAUT, celle que cette preuve a toujours employée.
insert into pg_temp_ref
select 'identite_camille', id::text from public.mail_outbound_identities
 where owner_id = '5eed0000-0000-4000-8000-000000000011' and is_default;
insert into pg_temp_ref values ('card', '5eed0000-0000-4000-8000-0000000000c1');
insert into pg_temp_ref
-- RÉVISÉ PAR LA CAMPAGNE DE LIVRAISON DU 2026-11-04 (décision 51) : depuis `CRM-111`, une affaire a plusieurs
-- rattachements, et un rattachement archivé ne fait plus une affaire archivée. L'affaire retenue n'a AUCUN rattachement
-- actif. *Trouvé sur une base fraîchement semée* : le `limit 1` d'avant y prenait une affaire du §36 de `docs/SPEC-seed.md`
-- dont un autre rattachement est actif — elle reçoit et envoie, à bon droit.
select 'card_archivee', p.card_id::text from public.card_placements p
 where p.archived_at is not null
   and not exists (select 1 from public.card_placements q where q.card_id = p.card_id and q.archived_at is null)
 order by p.card_id limit 1;

-- TÉMOIN : sans lui, « la garde refuse » serait vrai aussi si les objets manquaient.
select is(
	(select count(*) from pg_temp_ref where nom in ('identite_service', 'identite_driss', 'identite_camille', 'card')),
	4::bigint,
	'1 — TÉMOIN : les trois identités et la card du seed existent');

-- =============================================================================================
-- 1. Ce que la migration a posé
-- =============================================================================================

select has_table('public', 'mail_outbox', '2 — la file d''envoi existe');

select has_function('public', 'queue_outbound_email',
	array['uuid', 'uuid', 'text[]', 'text', 'text', 'text[]', 'uuid', 'text[]', 'jsonb'],
	'3 — la garde existe, et c''est la seule porte (signature de `CRM-058` tranche 2 : `p_bcc`, `p_attachments`)');

select ok(
	(select pg_get_constraintdef(oid) from pg_constraint
	  where conrelid = 'public.card_events'::regclass and conname = 'card_events_type_check')
	  like '%mail_sent%',
	'4 — la timeline compte DOUZE types : un message envoyé est un fait de la card');

select is(
	(select count(*)::int from pg_policies
	  where schemaname = 'public' and tablename = 'mail_outbox' and cmd <> 'SELECT'),
	0,
	'5 — aucune politique d''écriture : la file se remplit par la garde, elle se vide par le worker');

select is(
	(select count(*)::int from information_schema.role_table_grants
	  where table_schema = 'public' and table_name = 'mail_outbox' and grantee = 'anon'),
	0,
	'6 — REFUS N° 11 : anon n''a rien sur la file');

-- Les trois fonctions du worker sont le fait du SERVICE : les offrir au client laisserait
-- déclarer qu'un message est parti alors qu'il ne l'est pas.
select ok(
	not has_function_privilege('authenticated', 'public.claim_outbound_emails(integer)', 'execute'),
	'7 — `claim_outbound_emails` est refusée au client');
select ok(
	not has_function_privilege('authenticated',
		'public.mark_outbound_email_sent(uuid, text, text[], jsonb)', 'execute'),
	'8 — `mark_outbound_email_sent` aussi');
select ok(
	not has_function_privilege('authenticated', 'public.mark_outbound_email_failed(uuid, text)', 'execute'),
	'9 — `mark_outbound_email_failed` aussi');

-- L'ABSENCE FIGÉE EST RETOURNÉE, ET NON RETIRÉE (décision 51) : `CRM-058` tranche 2 livre les pièces jointes à l'envoi,
-- et le seed en fait partir une (docs/SPEC-seed.md §2.19 ter). La règle qui la remplace porte sur leur FORME : toute
-- pièce en file a été relue dans le stockage par la garde — chemin, nom, type et taille —, jamais crue du client.
select is(
	(select count(*)::int
	   from public.mail_outbox o, jsonb_array_elements(o.attachments) p
	  where not (p ? 'path' and p ? 'filename' and p ? 'mime_type' and p ? 'size_bytes')),
	0,
	'10 — RETOURNÉE par `CRM-058` tranche 2 : toute pièce en file porte chemin, nom, type et taille relus par la garde');

-- =============================================================================================
-- 2. Les six refus, dans l'ordre où la garde les oppose
-- =============================================================================================

select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test']) $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_camille')),
	'42501',
	'not_authenticated',
	'11 — sans session, la garde refuse : un envoi part toujours au nom de quelqu''un');

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000013');  -- Farida, viewer

select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test']) $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_camille')),
	'42501',
	'forbidden',
	'12 — le viewer n''envoie pas : écrire au nom d''une affaire, c''est y ajouter du contenu');

select pg_temp.redevenir_proprietaire();
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000012');  -- Driss, business_developer

-- L'IDENTITÉ DE SERVICE APPARTIENT AU WORKSPACE : seuls ses administrateurs l'empruntent. Driss
-- écrit pourtant sur cette card — le refus porte donc bien sur l'identité, non sur le droit.
select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test']) $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_service')),
	'42501',
	'identity_not_available',
	'13 — un membre n''emprunte pas l''identité de service du workspace');

select pg_temp.redevenir_proprietaire();
select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');  -- Camille, admin

select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test']) $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_driss')),
	'42501',
	'identity_not_available',
	'14 — même une administratrice n''emprunte pas l''identité PERSONNELLE d''un collègue');

-- L'IDENTITÉ DE SERVICE NE SERT QU'AUX ENVOIS AUTOMATIQUES (décision 805, INC-335) : l'administratrice, qui l'empruntait
-- jusqu'ici, est refusée comme Driss l'est au 13. Elle écrit sur cette card : le refus porte sur l'identité.
select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test']) $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_service')),
	'42501',
	'identity_not_available',
	'14 bis — une administratrice n''emprunte plus l''identité de service (décision 805)');

select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test']) $$,
		(select valeur from pg_temp_ref where nom = 'card_archivee'),
		(select valeur from pg_temp_ref where nom = 'identite_camille')),
	'23514',
	'card_not_available',
	'15 — une affaire archivée n''envoie pas : elle ne recevrait pas la réponse');

select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array[]::text[]) $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_camille')),
	'23514',
	'recipient_required',
	'16 — un message sans destinataire n''est pas un message');

-- =============================================================================================
-- 3. Le quota — §19.4
-- =============================================================================================

select pg_temp.redevenir_proprietaire();

update public.mail_outbound_identities set daily_quota = 0
 where id = (select valeur::uuid from pg_temp_ref where nom = 'identite_camille');

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');

-- `0` GARDE SON SENS LITTÉRAL : cette identité n'envoie pas. C'est `NULL` qui signifie « aucun
-- plafond » depuis `CRM-058` — le défaut `0` d'origine interdisait tout envoi sans le dire.
--
-- ASSERTION RÉVISÉE PAR `CRM-063` TRANCHE 3, le 2026-08-25, ET LE MOTIF EST UN CHANGEMENT DE RÈGLE,
-- jamais un contournement (`docs/CloudWorker.md` §3.1). Elle s'appuyait sur le corps par DÉFAUT de
-- la garde — la chaîne vide —, ce qui lui était indifférent tant que rien ne regardait le corps.
-- Le §10.3 de `docs/SPEC-modeles-emails.md` a posé un SEPTIÈME refus, `body_required`, ANTÉRIEUR au
-- quota : sans lui, une signature suffirait à rendre non vide un message que personne n'a écrit, et
-- il partirait. Le corps est donc désormais RENSEIGNÉ ici, et l'assertion prouve exactement ce
-- qu'elle annonçait : le quota de zéro refuse. La preuve du refus `body_required` lui-même vit dans
-- `supabase/tests/0056_signature_identite.test.sql`, avec son témoin.
select throws_ok(
	format($$ select public.queue_outbound_email(%L::uuid, %L::uuid, array['a@b.test'],
	                                             'Objet 0030', 'Corps non vide.') $$,
		(select valeur from pg_temp_ref where nom = 'card'),
		(select valeur from pg_temp_ref where nom = 'identite_camille')),
	'23505',
	'quota_exceeded',
	'17 — un quota de zéro refuse, et le dit');

select pg_temp.redevenir_proprietaire();
update public.mail_outbound_identities set daily_quota = null
 where id = (select valeur::uuid from pg_temp_ref where nom = 'identite_camille');
-- LE RELEVÉ D'AVANT LA SONDE : le seed fait partir un envoi le jour où il est rejoué (docs/SPEC-seed.md §2.19 ter), et
-- un compte absolu dépendrait de l'heure du dernier seed.
insert into pg_temp_ref
select 'envois_avant', app.envois_du_jour((select valeur::uuid from pg_temp_ref where nom = 'identite_camille'))::text;

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');

select isnt(
	public.queue_outbound_email(
		(select valeur::uuid from pg_temp_ref where nom = 'card'),
		(select valeur::uuid from pg_temp_ref where nom = 'identite_camille'),
		array['client@exterieur.test'],
		'Sonde pgTAP',
		'Corps de sonde.'),
	null,
	'18 — sans plafond, la mise en file aboutit et rend l''identifiant de la ligne');

select pg_temp.redevenir_proprietaire();

-- LE QUOTA COMPTE LES LIGNES EN VOL AUTANT QUE PARTIES : compter les seuls `sent` laisserait
-- mettre en file mille messages qui partiraient tous.
select is(
	app.envois_du_jour((select valeur::uuid from pg_temp_ref where nom = 'identite_camille')),
	(select valeur::int + 1 from pg_temp_ref where nom = 'envois_avant'),
	'19 — une ligne `queued` compte déjà dans le quota du jour');

update public.mail_outbox set status = 'failed'
 where identity_id = (select valeur::uuid from pg_temp_ref where nom = 'identite_camille');

select is(
	app.envois_du_jour((select valeur::uuid from pg_temp_ref where nom = 'identite_camille')),
	0,
	'20 — un envoi `failed` ne consomme plus le quota : il n''est jamais parti');

-- =============================================================================================
-- 4. L'invariant du sens
-- =============================================================================================
--
-- `direction` distingue ce que nous avons ÉCRIT de ce que nous avons REÇU. Sans elle, la règle 2
-- du §4.4 pourrait rattacher une réponse à notre propre envoi comme s'il venait du correspondant.

select throws_ok(
	$$ insert into public.mail_messages (workspace_id, rfc822_message_id, from_address, direction)
	   values ('5eed0000-0000-4000-8000-000000000001', '<sens@sonde.test>', 'a@b.test', 'lateral') $$,
	'23514',
	null,
	'21 — un sens de circulation inconnu est refusé : un message va dans un sens ou dans l''autre');

-- (témoin, décision 50) l'affaire sans rattachement actif existe : sans elle, la preuve de l'affaire archivée passerait à vide.
select isnt((select valeur from pg_temp_ref where nom = 'card_archivee'), null,
	'(témoin) le seed porte une affaire dont aucun rattachement n''est actif');

select * from finish();
rollback;
