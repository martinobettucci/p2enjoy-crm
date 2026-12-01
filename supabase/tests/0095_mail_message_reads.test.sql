-- @verifies CRM-160 (docs/BACKLOG.md) — le compte de départ suit la réponse reçue dans Vertuo du seed (docs/SPEC-seed.md §53 ;
--           révision du n° 11, décision 51)
-- @verifies CRM-159 (docs/BACKLOG.md) — tranche T4 : les comptes de départ suivent les deux mails Spam du seed (§52), masqués
--           dans « Non classés » (docs/SPEC-mail-subsystem.md §31.13.3)
-- @verifies CRM-156 (docs/BACKLOG.md) — tranche T5 : les comptes de départ suivent le mail de Nora Nouveau du seed
--           (docs/SPEC-seed.md §49 ; révision des n° 11 à 13, décision 51)
-- @verifies CRM-057 (docs/BACKLOG.md) — tranche 2 : lu / non lu dans l'inbox
-- @verifies docs/SPEC-mail-subsystem.md §18 bis.2 (état personnel, courrier reçu seul, total gardé), §18 bis.3 (la table,
--           sa RLS, `mark_messages_read`, `mark_message_unread`, `is_read`, `unread_count`) ; docs/SCHEMA.md
--           `mail_message_reads` ; docs/SPEC-permissions-rls.md §7 (la discrétion) ; docs/JOURNAL.md décisions 715, 716
-- @verifies CRM-074 (docs/BACKLOG.md) — tranche T3 : le compte des non-lus de départ suit le message aux pièces jointes du seed
--           (docs/SPEC-seed.md §35 ; révision du n° 11, décision 51)
-- @verifies CRM-143 (docs/BACKLOG.md) — tranche T6 : le compte suit le courrier « Pièces à vérifier » du seed
--           (docs/SPEC-seed.md §40 ; révision du n° 11, décision 51)
-- @verifies CRM-140 (docs/BACKLOG.md) — tranche T4 : les comptes suivent le courrier HTML non classé du seed
--           (docs/SPEC-seed.md §44 ; révision des n° 11 à 13, décision 51)
--
-- LA SUITE S'APPUIE SUR LE COURRIER DU SEED (§2.19), sans en fabriquer : Camille (admin) voit les quatre messages,
-- Driss (business_developer) les deux classés seulement. LES COMPTES DE DOSSIER SONT BORNÉS À L'AFFAIRE DU FIL
-- (« Refonte du site vitrine ») : le seed archive aussi un envoi sur une autre affaire (docs/SPEC-seed.md §2.19 ter). Les lectures sont REMISES À ZÉRO dans la transaction, pour
-- que la suite ne dépende pas de ce que le seed ou une session a déjà lu ; le `rollback` final rend la base intacte.
-- Révisé le 2026-11-21 (`CRM-161` T1, docs/SPEC-mail-subsystem.md §35.8, décision 51) : les fonctions de l'inbox prennent
--   l'espace (`p_workspace_id`, la portée `workspace_id`) ; la preuve passe celui du seed, sans changer ce qu'elle prouve.

begin;

create extension if not exists pgtap with schema extensions;

select plan(32);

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

create temporary table pg_temp_ref (nom text primary key, valeur uuid);
grant all on pg_temp_ref to authenticated, service_role;

insert into pg_temp_ref
select 'non_classe', id from public.mail_messages where rfc822_message_id = '<seed-inbox-non-classe@p2enjoy.test>';
insert into pg_temp_ref
select 'classe', id from public.mail_messages where rfc822_message_id = '<seed-inbox-classe@p2enjoy.test>';
insert into pg_temp_ref
select 'reponse', id from public.mail_messages where rfc822_message_id = '<seed-inbox-reponse@p2enjoy.test>';

delete from public.mail_message_reads;

-- TÉMOIN (décision 50) : sans les messages du seed, chaque « zéro » ci-dessous serait vrai pour une mauvaise raison.
select is((select count(*) from pg_temp_ref where valeur is not null), 3::bigint,
	'1 — TÉMOIN : les trois messages du seed employés ici existent');

-- =============================================================================================
-- 1. Les objets et leurs privilèges
-- =============================================================================================

select has_table('public', 'mail_message_reads', '2 — la table des lectures existe');
select col_is_pk('public', 'mail_message_reads', array['message_id', 'user_id'],
	'3 — une ligne par message ET par personne : l''état est personnel');
select ok((select relrowsecurity from pg_class where oid = 'public.mail_message_reads'::regclass),
	'4 — la RLS est activée sur la table');
select ok(not has_table_privilege('authenticated', 'public.mail_message_reads', 'insert'),
	'5 — aucune insertion directe : les fonctions sont les seules portes');
select ok(not has_table_privilege('authenticated', 'public.mail_message_reads', 'delete'),
	'6 — aucune suppression directe');
select ok(not has_table_privilege('anon', 'public.mail_message_reads', 'select'),
	'7 — l''anonyme ne lit rien');
select ok(not has_function_privilege('anon', 'public.mark_messages_read(uuid[])', 'execute'),
	'8 — l''anonyme ne peut pas marquer lu');
select ok(not has_function_privilege('anon', 'public.mark_message_unread(uuid)', 'execute'),
	'9 — l''anonyme ne peut pas marquer non lu');
select is((select prosecdef from pg_proc where oid = 'public.inbox_arborescence'::regproc), false,
	'10 — l''arborescence reste `SECURITY INVOKER` : ses compteurs suivent l''appelant');

-- =============================================================================================
-- 2. Camille marque lu — l'état d'une personne
-- =============================================================================================

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');  -- Camille, admin

-- RÉVISÉ par `CRM-074` T3 (décision 51) : le seed reçoit un cinquième message, « Dossier de consultation — monitoring
-- Vertuo » et ses cinq pièces jointes (docs/SPEC-seed.md §35), que personne n'ouvre.
-- RÉVISÉ par `CRM-143` T6 (décision 51), non relâché : un sixième, « Pièces à vérifier — monitoring Vertuo », l'échantillon
-- EICAR et une pièce trop volumineuse (docs/SPEC-seed.md §40), que personne n'ouvre non plus.
-- RÉVISÉ par `CRM-140` T4 (décision 51), non relâché : un septième, « Invitation — journée partenaires Sogexia », le courrier
-- HTML que Léo Marchand adresse à la boîte système (docs/SPEC-seed.md §44). Il reste NON CLASSÉ : « Non classés » en compte
-- donc trois, tous non lus pour Camille.
-- RÉVISÉ par `CRM-138` T5 (décision 51), non relâché : un huitième, « Billetterie — calendrier des expositions 2027 », classé
-- dans l'affaire du Musée des Confluences, effacé puis restauré (docs/SPEC-seed.md §45) ; ses lectures sont effacées plus
-- haut comme toutes les autres. Le courrier que le §45 efface AVEC sa boîte n'est pas compté : en corbeille, la politique de
-- lecture l'exclut (docs/SPEC-mail-subsystem.md §29.4). « Non classés » reste à trois.
-- RÉVISÉ par `CRM-156` T5 (décision 51, 2026-11-19), non relâché : un neuvième, « Demande d'information — formation IA »,
-- de Nora Nouveau, NON CLASSÉ dans la boîte de Camille et transféré à Driss (docs/SPEC-seed.md §49) : « Non classés » en
-- compte quatre, tous non lus pour Camille. Les deux mails de « Promo Flash » ne comptent pas : en corbeille, la politique
-- de lecture les exclut, comme celui du §45.
-- RÉVISÉ par `CRM-159` T4 (décision 51, 2026-11-20), non relâché : un dixième et un onzième, les deux mails Spam du seed
-- (docs/SPEC-seed.md §52), NON CLASSÉS dans la boîte système, non lus pour Camille. La table en compte donc onze ; mais
-- leurs fils sont MASQUÉS par la pastille cachée Spam (docs/SPEC-mail-subsystem.md §31.13.3) : « Non classés » reste à
-- quatre (n° 12 et 13) — les compteurs comptent ce que la liste montre sans filtre.
-- RÉVISÉ par `CRM-160` (décision 51, 2026-11-20), non relâché : un douzième, « Re: Proposition de refonte du monitoring
-- (pièce jointe) », la réponse reçue à la seule adresse de Vertuo (docs/SPEC-seed.md §53), CLASSÉE dans l'affaire et non
-- lue pour Camille. « Non classés » ne change pas (n° 12 et 13).
-- RÉVISÉ par `INC-393` T2 (décision 51, 2026-12-01), non relâché : un treizième, « Export complet de la boîte — archive trop volumineuse »
-- (docs/SPEC-seed.md §60), NON CLASSÉ dans la boîte système, non lu pour Camille, sans corps ni pièce : « Non classés » en compte cinq.
-- Révisé le 2026-11-21 (`CRM-161` T2.b, décision 51) : les messages de l'ESPACE DU SEED — « Studio Lumen » (§55) a les siens.
select is((select count(*) from public.mail_messages m where m.workspace_id = '5eed0000-0000-4000-8000-000000000001' and not public.is_read(m)), 13::bigint,
	'11 — au départ, les treize messages reçus sont non lus pour Camille : aucune lecture fabriquée');
select is((select unread_count from public.inbox_arborescence('5eed0000-0000-4000-8000-000000000001') where card_id is null), 5::bigint,
	'12 — « Non classés » : cinq non lus pour Camille, les deux fils Spam masqués');
select is((select nombre from public.inbox_arborescence('5eed0000-0000-4000-8000-000000000001') where card_id is null), 5::bigint,
	'13 — et le TOTAL suit : cinq (décision 716)');

select is(public.mark_messages_read(array[(select valeur from pg_temp_ref where nom = 'classe'),
                                          (select valeur from pg_temp_ref where nom = 'reponse')]), 2,
	'14 — ouvrir le fil « Demande de devis » marque ses deux messages lus');
select is(public.mark_messages_read(array[(select valeur from pg_temp_ref where nom = 'classe')]), 1,
	'15 — idempotente : remarquer un message lu le compte sans dupliquer');
select is((select count(*) from public.mail_message_reads), 2::bigint,
	'16 — Camille lit ses deux lignes, et seulement elles');
select ok((select public.is_read(m) from public.mail_messages m
            where m.id = (select valeur from pg_temp_ref where nom = 'classe')),
	'17 — `is_read` rend vrai pour un message lu');
select is((select sum(unread_count) from public.inbox_arborescence('5eed0000-0000-4000-8000-000000000001') where card_id = '5eed0000-0000-4000-8000-0000000000c1'), 0::numeric,
	'18 — le dossier de l''affaire n''a plus de non lu pour Camille');
select is((select sum(nombre) from public.inbox_arborescence('5eed0000-0000-4000-8000-000000000001') where card_id = '5eed0000-0000-4000-8000-0000000000c1'), 2::numeric,
	'19 — son total reste à deux');

select throws_ok(
	format('select public.mark_messages_read(array(select gen_random_uuid() from generate_series(1, 201)))'),
	'22023', 'too_many_messages',
	'20 — plus de 200 identifiants : refus nommé');

select is(public.mark_messages_read(array[gen_random_uuid()]), 0,
	'21 — un identifiant inconnu est ignoré sans erreur : la discrétion');

select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 3. Driss — un autre état, et la garde de visibilité
-- =============================================================================================

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000012');  -- Driss, business_developer

select is((select count(*) from public.mail_message_reads), 0::bigint,
	'22 — Driss ne lit AUCUNE lecture de Camille');
select ok((select not public.is_read(m) from public.mail_messages m
            where m.id = (select valeur from pg_temp_ref where nom = 'classe')),
	'23 — ce que Camille a lu reste non lu pour Driss : l''état est personnel');
select is(public.mark_messages_read(array[(select valeur from pg_temp_ref where nom = 'non_classe')]), 0,
	'24 — Driss ne marque pas un message qu''il ne voit pas : zéro, sans erreur');
select throws_ok(
	format('insert into public.mail_message_reads (message_id, user_id) values (%L, %L)',
		(select valeur from pg_temp_ref where nom = 'non_classe'), '5eed0000-0000-4000-8000-000000000012'),
	'42501', null,
	'25 — l''insertion directe est refusée, même pour soi');
select is(public.mark_message_unread((select valeur from pg_temp_ref where nom = 'non_classe')), false,
	'26 — marquer non lu un message invisible rend faux');

select pg_temp.redevenir_proprietaire();

select is((select count(*) from public.mail_message_reads
            where message_id = (select valeur from pg_temp_ref where nom = 'non_classe')), 0::bigint,
	'27 — aucune lecture du message invisible n''a été posée, vu par le propriétaire de la base');

-- =============================================================================================
-- 4. Remettre non lu
-- =============================================================================================

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');

select is(public.mark_message_unread((select valeur from pg_temp_ref where nom = 'reponse')), true,
	'28 — Camille remet la réponse non lue');
select is((select sum(unread_count) from public.inbox_arborescence('5eed0000-0000-4000-8000-000000000001') where card_id = '5eed0000-0000-4000-8000-0000000000c1'), 1::numeric,
	'29 — le dossier de l''affaire porte de nouveau un non lu');
select is(public.mark_message_unread((select valeur from pg_temp_ref where nom = 'reponse')), false,
	'30 — la remettre non lue une seconde fois ne retire rien');

select pg_temp.redevenir_proprietaire();

-- =============================================================================================
-- 5. Le courrier ENVOYÉ est toujours lu — §18 bis.2 point 2
-- =============================================================================================
--
-- Le seed ne porte aucun envoi (§18 bis.1) : un message sortant JETABLE est posé dans la transaction, classé dans
-- l'affaire du fil, et disparaît au `rollback`. Il ne sert qu'à éprouver la règle, jamais à démontrer le produit.

insert into public.mail_messages (workspace_id, rfc822_message_id, card_id, classification, direction, subject,
                                  from_address, received_at)
select m.workspace_id, '<pgtap-sortant-0095@p2enjoy.test>', m.card_id, 'manual', 'outbound', 'Envoi jetable',
       'bizdev@p2enjoy.test', now()
  from public.mail_messages m
 where m.id = (select valeur from pg_temp_ref where nom = 'classe');
insert into pg_temp_ref
select 'sortant', id from public.mail_messages where rfc822_message_id = '<pgtap-sortant-0095@p2enjoy.test>';

select pg_temp.endosser('5eed0000-0000-4000-8000-000000000011');

select ok((select public.is_read(m) from public.mail_messages m
            where m.id = (select valeur from pg_temp_ref where nom = 'sortant')),
	'31 — un message ENVOYÉ est lu, sans aucune ligne de lecture');
select is(public.mark_messages_read(array[(select valeur from pg_temp_ref where nom = 'sortant')]), 0,
	'32 — le marquer lu n''écrit rien : seul le courrier reçu porte un état');

select pg_temp.redevenir_proprietaire();

select * from finish();
rollback;
