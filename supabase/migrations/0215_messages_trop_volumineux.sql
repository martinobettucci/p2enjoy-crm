-- @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : un message annoncé au-dessus de la borne `MAIL_MAX_MESSAGE_MB` s'enregistre sans corps,
--       la raison et la taille ANNONCÉE écrites avec lui
-- @spec docs/SPEC-mail-subsystem.md §38.5 (en-têtes seuls), §38.6 (ce que la base garde) ; docs/SCHEMA.md « Migration `0215` » ; docs/JOURNAL.md décision 1107 ;
--       docs/DAT.md §12 bis (noms anglais : un objet stocké ou exposé) ; CLAUDE.md §10 (la base décide)

-- =============================================================================================
-- 1. Pourquoi le corps d'un message manque, et de quelle taille il était
-- =============================================================================================
--
-- Deux colonnes, et jamais l'une sans l'autre : `body_skip_reason` (liste fermée, `too_large` aujourd'hui) et `raw_size_bytes` (la taille ANNONCÉE du message, `RFC822.SIZE`, que le service a
-- lue AVANT de décider de ne pas le télécharger). Aucune reprise de l'existant : aucun message n'est `too_large` avant cette migration. Les deux colonnes sont nulles par défaut — l'image
-- `mail-sync` d'avant ignore leur existence et continue d'écrire des messages ordinaires, ce qui rend la migration compatible avec la livraison dans l'ordre du contrat (migration, puis image).

alter table public.mail_messages add column if not exists body_skip_reason text;
alter table public.mail_messages add column if not exists raw_size_bytes bigint;

alter table public.mail_messages drop constraint if exists mail_messages_body_skip_reason_valid;
alter table public.mail_messages add constraint mail_messages_body_skip_reason_valid
	check (body_skip_reason is null or body_skip_reason in ('too_large'));

alter table public.mail_messages drop constraint if exists mail_messages_raw_size_positive;
alter table public.mail_messages add constraint mail_messages_raw_size_positive
	check (raw_size_bytes is null or raw_size_bytes > 0);

alter table public.mail_messages drop constraint if exists mail_messages_body_skip_coherent;
alter table public.mail_messages add constraint mail_messages_body_skip_coherent
	check ((body_skip_reason is null) = (raw_size_bytes is null));

comment on column public.mail_messages.body_skip_reason is
	'INC-393 : pourquoi le corps du message n''a pas été lu — `too_large` (annoncé au-dessus de MAIL_MAX_MESSAGE_MB : seuls les en-têtes sont gardés, ni corps ni pièce). Nulle pour un message lu en entier. '
	'Écrite par le service (service_role) seul. docs/SPEC-mail-subsystem.md §38.6.';

comment on column public.mail_messages.raw_size_bytes is
	'INC-393 : la taille ANNONCÉE (RFC822.SIZE) d''un message dont le corps n''a pas été lu ; nulle si `body_skip_reason` l''est, et jamais l''une sans l''autre (mail_messages_body_skip_coherent). '
	'docs/SPEC-mail-subsystem.md §38.6.';

-- AUCUN DROIT À AJOUTER : `authenticated` n'a que `select` sur `mail_messages` (0024), `anon` rien ; `service_role` a tous les droits. Les deux colonnes se lisent sous les politiques de la table
-- (qui voit le message voit son état) et ne s'écrivent que par le service — la preuve est `supabase/tests/0215_messages_trop_volumineux.test.sql` et `e2e/api/messages-trop-volumineux.spec.ts`.
