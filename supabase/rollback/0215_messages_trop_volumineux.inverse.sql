-- @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») : la migration INVERSE de `0215_messages_trop_volumineux.sql` — hors du runner.
-- @spec docs/SPEC-mail-subsystem.md §38.6 ; docs/SCHEMA.md « Migration `0215` » ; docs/PROD_MIGRATIONS.md §2.98
--
-- RETOUR ARRIÈRE des deux colonnes d'un message trop volumineux : les contraintes partent avec elles. Ce que le service a enregistré « trop volumineux » PERD sa raison et sa taille annoncée — jamais le message
-- lui-même (ses en-têtes restent, son corps n'a jamais été lu). À jouer APRÈS le retour à l'image `mail-sync` d'avant (l'image corrigée écrirait ces colonnes) ; la webapp de la tranche T2 les lit (`mail_messages` select) :
-- la révision d'avant de la webapp ne les demande pas.

begin;

alter table public.mail_messages drop constraint if exists mail_messages_body_skip_coherent;
alter table public.mail_messages drop constraint if exists mail_messages_raw_size_positive;
alter table public.mail_messages drop constraint if exists mail_messages_body_skip_reason_valid;
alter table public.mail_messages drop column if exists raw_size_bytes;
alter table public.mail_messages drop column if exists body_skip_reason;

notify pgrst, 'reload schema';

commit;
