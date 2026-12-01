-- @verifies INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot L » du backlog, décisions 658, 1050, 1056, 1076 et 1107) : les fonctions publiques restantes en anglais, DE BOUT EN BOUT — les quarante-deux signatures
--           (trente-huit noms) sous leurs noms nouveaux, AUCUN ancien nom (fonctions, corps, commentaires), les paramètres et les colonnes rendues renommés, les droits, le propriétaire, `security definer`
--           et la volatilité de chacune IDENTIQUES à ceux d'avant, les cinq colonnes calculées lisibles par la notation d'attribut (ce que PostgREST emploie), les anciens noms qui répondent en erreur
-- @verifies docs/SPEC-fonctions-publiques-anglais.md (§3 les correspondances, §4 la migration, §6 les preuves) ; docs/SCHEMA.md « Migration `0216` » ; docs/DAT.md §12 bis (règles 2, 3 et 10) ; CLAUDE.md §10
--
-- La RÉFÉRENCE est INDÉPENDANTE de la migration : les listes ci-dessous sont GÉNÉRÉES de `scripts/lib/fonctions-anglais-noms.txt` et du relevé du catalogue d'avant (droits, propriétaire, volatilité, signatures), jamais
-- calculées par le SQL de la migration qu'elles éprouvent. Le RENOMMAGE lui-même (rien d'autre ne bouge ; le rejeu est sans effet ; l'inverse est identique à l'octet) est prouvé à l'application, sur une copie jetable
-- (`docs/JOURNAL.md`, décision de clôture du lot ; `docs/PROD_MIGRATIONS.md`). Les règles de chaque fonction sont éprouvées par les suites de leur propre unité (`0034`, `0051`, `0065`, `0068`, `0075`…), mises à jour
-- aux noms nouveaux dans le même changement. Les lignes qui CITENT un ancien nom portent le marqueur `fonctions-anglais: ancien nom`.
--
-- Tout se joue dans une transaction annulée : rien ne subsiste.

begin;

create extension if not exists pgtap with schema extensions;

select plan(93);

-- 1. Les quarante-deux signatures existent sous leur nom nouveau (types des arguments d'avant : seul le nom change).
select has_function('public', 'effective_member_access', array['uuid', 'uuid']::name[], 'effective_member_access(uuid, uuid) existe');
select has_function('public', 'is_administrable', array['workspaces']::name[], 'is_administrable(workspaces) existe');
select has_function('public', 'arm_follow_up_sequence', array['uuid', 'uuid', 'uuid']::name[], 'arm_follow_up_sequence(uuid, uuid, uuid) existe');
select has_function('public', 'stale_cards', array[]::name[], 'stale_cards() existe');
select has_function('public', 'card_folder_path', array['uuid']::name[], 'card_folder_path(uuid) existe');
select has_function('public', 'entity_folder_path', array['text', 'uuid']::name[], 'entity_folder_path(text, uuid) existe');
select has_function('public', 'auto_classify_message', array['uuid', 'text', 'text[]']::name[], 'auto_classify_message(uuid, text, text[]) existe');
select has_function('public', 'create_card', array['uuid', 'text', 'uuid']::name[], 'create_card(uuid, text, uuid) existe');
select has_function('public', 'create_starter_workflow', array['uuid']::name[], 'create_starter_workflow(uuid) existe');
select has_function('public', 'set_notification_preference', array['text', 'boolean']::name[], 'set_notification_preference(text, boolean) existe');
select has_function('public', 'abandoned_outbound_uploads', array['interval']::name[], 'abandoned_outbound_uploads(interval) existe');
select has_function('public', 'folders_to_rename', array['uuid']::name[], 'folders_to_rename(uuid) existe');
select has_function('public', 'is_writable', array['card_placements']::name[], 'is_writable(card_placements) existe');
select has_function('public', 'is_writable', array['cards']::name[], 'is_writable(cards) existe');
select has_function('public', 'is_writable', array['channels']::name[], 'is_writable(channels) existe');
select has_function('public', 'is_writable', array['goal_boards']::name[], 'is_writable(goal_boards) existe');
select has_function('public', 'is_editable', array['workspaces']::name[], 'is_editable(workspaces) existe');
select has_function('public', 'conversion_funnel', array[]::name[], 'conversion_funnel() existe');
select has_function('public', 'mailbox_status', array[]::name[], 'mailbox_status() existe');
select has_function('public', 'stop_follow_up_sequence', array['uuid']::name[], 'stop_follow_up_sequence(uuid) existe');
select has_function('public', 'mail_folder_map_reparent', array['uuid', 'text', 'text']::name[], 'mail_folder_map_reparent(uuid, text, text) existe');
select has_function('public', 'mail_template_workspace_variables', array['uuid']::name[], 'mail_template_workspace_variables(uuid) existe');
select has_function('public', 'mark_outbound_email_failed', array['uuid', 'text']::name[], 'mark_outbound_email_failed(uuid, text) existe');
select has_function('public', 'mark_outbound_email_sent', array['uuid', 'text', 'text[]', 'jsonb']::name[], 'mark_outbound_email_sent(uuid, text, text[], jsonb) existe');
select has_function('public', 'mark_message_filed', array['uuid']::name[], 'mark_message_filed(uuid) existe');
select has_function('public', 'mentionable_people', array['uuid']::name[], 'mentionable_people(uuid) existe');
select has_function('public', 'messages_to_file', array['uuid']::name[], 'messages_to_file(uuid) existe');
select has_function('public', 'my_workspace_role', array['uuid']::name[], 'my_workspace_role(uuid) existe');
select has_function('public', 'workflow_occupancy', array['uuid']::name[], 'workflow_occupancy(uuid) existe');
select has_function('public', 'is_manageable', array['mail_outbox']::name[], 'is_manageable(mail_outbox) existe');
select has_function('public', 'preview_requirement', array['uuid', 'uuid', 'uuid']::name[], 'preview_requirement(uuid, uuid, uuid) existe');
select has_function('public', 'is_writable', array['card_revenues']::name[], 'is_writable(card_revenues) existe');
select has_function('public', 'global_search', array['text', 'integer']::name[], 'global_search(text, integer) existe');
select has_function('public', 'is_actual_writable', array['card_costs']::name[], 'is_actual_writable(card_costs) existe');
select has_function('public', 'render_email_template', array['uuid', 'uuid', 'uuid', 'uuid', 'uuid']::name[], 'render_email_template(uuid, uuid, uuid, uuid, uuid) existe');
select has_function('public', 'card_profitability', array['date', 'date', 'uuid']::name[], 'card_profitability(date, date, uuid) existe');
select has_function('public', 'reorder_sequence_steps', array['uuid', 'uuid[]']::name[], 'reorder_sequence_steps(uuid, uuid[]) existe');
select has_function('public', 'resume_orphaned_outbound_emails', array['integer']::name[], 'resume_orphaned_outbound_emails(integer) existe');
select has_function('public', 'reschedule_outbound_email', array['uuid', 'text', 'integer']::name[], 'reschedule_outbound_email(uuid, text, integer) existe');
select has_function('public', 'claim_outbound_emails', array['integer']::name[], 'claim_outbound_emails(integer) existe');
select has_function('public', 'inbox_tree', array['uuid', 'boolean']::name[], 'inbox_tree(uuid, boolean) existe');
select has_function('public', 'search_hidden_mail_counts', array['text']::name[], 'search_hidden_mail_counts(text) existe');

-- 2. AUCUN ancien nom ne subsiste : ni fonction publique, ni corps de fonction (public et app), ni commentaire.
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = any (array['acces_effectif_membre', 'administration_permise', 'armer_sequence_relance', 'cards_figees', 'chemin_dossier_card', 'chemin_dossier_entite', 'classer_message_automatiquement', 'creer_affaire', 'creer_workflow_de_depart', 'definir_preference_notification', 'depots_envoi_abandonnes', 'dossiers_a_renommer', 'ecriture_permise', 'edition_permise', 'entonnoir_conversion', 'etat_messagerie', 'inbox_arborescence', 'interrompre_sequence_relance', 'mail_folder_map_reparenter', 'mail_template_variables_espace', 'marquer_envoi_echoue', 'marquer_envoi_reussi', 'marquer_message_range', 'mentionnables', 'messages_a_ranger', 'mon_role_espace', 'occupation_du_workflow', 'outbox_gestes_permis', 'previsualiser_exigence', 'recette_saisissable', 'recherche_globale', 'reel_saisissable', 'rendre_modele_email', 'rentabilite_affaires', 'reordonner_paliers_sequence', 'reprendre_envois_orphelins', 'reprogrammer_envoi', 'reserver_envois'])),
	0, 'aucune des quarante-deux signatures n''existe plus sous son ancien nom (aucun alias)'); -- fonctions-anglais: ancien nom
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace cross join unnest(array['acces_effectif_membre', 'administration_permise', 'armer_sequence_relance', 'cards_figees', 'chemin_dossier_card', 'chemin_dossier_entite', 'classer_message_automatiquement', 'creer_affaire', 'creer_workflow_de_depart', 'definir_preference_notification', 'depots_envoi_abandonnes', 'dossiers_a_renommer', 'ecriture_permise', 'edition_permise', 'entonnoir_conversion', 'etat_messagerie', 'inbox_arborescence', 'interrompre_sequence_relance', 'mail_folder_map_reparenter', 'mail_template_variables_espace', 'marquer_envoi_echoue', 'marquer_envoi_reussi', 'marquer_message_range', 'mentionnables', 'messages_a_ranger', 'mon_role_espace', 'occupation_du_workflow', 'outbox_gestes_permis', 'previsualiser_exigence', 'recette_saisissable', 'recherche_globale', 'reel_saisissable', 'rendre_modele_email', 'rentabilite_affaires', 'reordonner_paliers_sequence', 'reprendre_envois_orphelins', 'reprogrammer_envoi', 'reserver_envois']) as m(nom)
	 where n.nspname in ('public', 'app') and p.prokind in ('f', 'p') and p.prosrc ~ ('(public\.|[^[:alnum:]_.])' || m.nom || '\s*\(') and p.prosrc !~ 'fonctions-anglais: ancien nom'),
	0, 'le corps d''aucune fonction (public, app) n''appelle un ancien nom'); -- fonctions-anglais: ancien nom
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace cross join unnest(array['acces_effectif_membre', 'administration_permise', 'armer_sequence_relance', 'cards_figees', 'chemin_dossier_card', 'chemin_dossier_entite', 'classer_message_automatiquement', 'creer_affaire', 'creer_workflow_de_depart', 'definir_preference_notification', 'depots_envoi_abandonnes', 'dossiers_a_renommer', 'ecriture_permise', 'edition_permise', 'entonnoir_conversion', 'etat_messagerie', 'inbox_arborescence', 'interrompre_sequence_relance', 'mail_folder_map_reparenter', 'mail_template_variables_espace', 'marquer_envoi_echoue', 'marquer_envoi_reussi', 'marquer_message_range', 'mentionnables', 'messages_a_ranger', 'mon_role_espace', 'occupation_du_workflow', 'outbox_gestes_permis', 'previsualiser_exigence', 'recette_saisissable', 'recherche_globale', 'reel_saisissable', 'rendre_modele_email', 'rentabilite_affaires', 'reordonner_paliers_sequence', 'reprendre_envois_orphelins', 'reprogrammer_envoi', 'reserver_envois']) as m(nom)
	 where n.nspname in ('public', 'app') and pg_catalog.obj_description(p.oid, 'pg_proc') ~ ('(^|[^[:alnum:]_])' || m.nom || '([^[:alnum:]_]|$)')),
	0, 'aucun commentaire de fonction ne cite un ancien nom'); -- fonctions-anglais: ancien nom
select has_function('app', 'outbox_gestes_permis', array['mail_outbox'], 'la fonction INTERNE `app.outbox_gestes_permis` n''est PAS du lot : elle reste, pour le lot 8 (DAT §12 bis)');

-- 3. Les PARAMÈTRES nommés (un paramètre est un contrat : PostgREST les lit par nom).
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.create_card(uuid, text, uuid)'::regprocedure),
	'p_channel uuid, p_title text, p_template uuid', 'create_card : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_writable(card_placements)'::regprocedure),
	'p card_placements', 'is_writable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_writable(cards)'::regprocedure),
	'c cards', 'is_writable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_writable(channels)'::regprocedure),
	'ch channels', 'is_writable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_writable(goal_boards)'::regprocedure),
	'board goal_boards', 'is_writable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.mail_folder_map_reparent(uuid, text, text)'::regprocedure),
	'p_account_id uuid, p_old_prefix text, p_new_prefix text', 'mail_folder_map_reparent : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.mark_outbound_email_sent(uuid, text, text[], jsonb)'::regprocedure),
	'p_outbox_id uuid, p_rfc822_message_id text, p_references text[], p_parts jsonb', 'mark_outbound_email_sent : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_manageable(mail_outbox)'::regprocedure),
	'p_outbox_row mail_outbox', 'is_manageable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_writable(card_revenues)'::regprocedure),
	'line card_revenues', 'is_writable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.global_search(text, integer)'::regprocedure),
	'p_term text, p_limit integer', 'global_search : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.is_actual_writable(card_costs)'::regprocedure),
	'line card_costs', 'is_actual_writable : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.card_profitability(date, date, uuid)'::regprocedure),
	'p_from date, p_to date, p_card uuid', 'card_profitability : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.reorder_sequence_steps(uuid, uuid[])'::regprocedure),
	'p_sequence_id uuid, p_steps uuid[]', 'reorder_sequence_steps : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.resume_orphaned_outbound_emails(integer)'::regprocedure),
	'p_threshold_minutes integer', 'resume_orphaned_outbound_emails : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.reschedule_outbound_email(uuid, text, integer)'::regprocedure),
	'p_outbox_id uuid, p_code text, p_delay_seconds integer', 'reschedule_outbound_email : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.claim_outbound_emails(integer)'::regprocedure),
	'p_limit integer', 'claim_outbound_emails : les paramètres portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_identity_arguments(p.oid) from pg_proc p where p.oid = 'public.search_hidden_mail_counts(text)'::regprocedure),
	'p_term text', 'search_hidden_mail_counts : les paramètres portent leurs noms anglais, dans l''ordre');

-- 4. Les COLONNES rendues (règle 2).
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.effective_member_access(uuid, uuid)'::regprocedure),
	'TABLE(kind text, id uuid, track_id uuid, name text, is_archived boolean, granted_access text, effective_access text, is_readable_by_a_channel boolean)', 'effective_member_access : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.stale_cards()'::regprocedure),
	'TABLE(card_id uuid, workspace_id uuid, channel_id uuid, title text, owner_id uuid, step_id uuid, entered_step_at timestamp with time zone, threshold_days integer, days_in_step integer, days_overdue integer)', 'stale_cards : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.folders_to_rename(uuid)'::regprocedure),
	'TABLE(entity_type text, entity_id uuid, depth integer, actual_path text, requested_path text, new_path text)', 'folders_to_rename : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.conversion_funnel()'::regprocedure),
	'TABLE(workspace_id uuid, track_id uuid, channel_id uuid, node_id uuid, node_key text, node_label text, node_kind text, node_position numeric, currency text, cards_count integer, cards_without_amount integer, cards_without_probability integer, amount numeric, weighted_amount numeric)', 'conversion_funnel : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.mailbox_status()'::regprocedure),
	'TABLE(account_id uuid, label text, status text, last_error text, last_sync_at timestamp with time zone, pending_count bigint, failed_count bigint)', 'mailbox_status : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.preview_requirement(uuid, uuid, uuid)'::regprocedure),
	'TABLE(in_step bigint, entering bigint)', 'preview_requirement : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.global_search(text, integer)'::regprocedure),
	'TABLE(kind text, id uuid, workspace_id uuid, title text, subtitle text, excerpt text, rank real)', 'global_search : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.render_email_template(uuid, uuid, uuid, uuid, uuid)'::regprocedure),
	'TABLE(subject text, body_text text, null_variables text[])', 'render_email_template : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.card_profitability(date, date, uuid)'::regprocedure),
	'TABLE(workspace_id uuid, track_id uuid, channel_id uuid, card_id uuid, node_kind text, is_archived boolean, currency text, planned_revenues numeric, actual_revenues numeric, revenue_lines integer, revenue_lines_without_actual integer, planned_costs numeric, actual_costs numeric, cost_lines integer, cost_lines_without_actual integer, staff_cost numeric, minutes bigint, unvalued_minutes bigint, shared boolean)', 'card_profitability : les colonnes rendues portent leurs noms anglais, dans l''ordre');
select is((select pg_catalog.pg_get_function_result(p.oid) from pg_proc p where p.oid = 'public.inbox_tree(uuid, boolean)'::regprocedure),
	'TABLE(track_id uuid, track_name text, channel_id uuid, channel_name text, card_id uuid, card_title text, message_count bigint, unread_count bigint)', 'inbox_tree : les colonnes rendues portent leurs noms anglais, dans l''ordre');

-- 5. Les DROITS, un par un : ceux d'avant (relevés au catalogue de la base de développement avant la migration). Jamais `public`, `anon` seulement là où il l'avait.
select is((select pg_catalog.count(*)::integer from (values
	('public.effective_member_access(uuid, uuid)', false, true, true),
	('public.is_administrable(workspaces)', true, true, true),
	('public.arm_follow_up_sequence(uuid, uuid, uuid)', false, true, true),
	('public.stale_cards()', false, true, true),
	('public.card_folder_path(uuid)', false, false, true),
	('public.entity_folder_path(text, uuid)', false, false, true),
	('public.auto_classify_message(uuid, text, text[])', false, false, true),
	('public.create_card(uuid, text, uuid)', false, true, true),
	('public.create_starter_workflow(uuid)', false, true, true),
	('public.set_notification_preference(text, boolean)', false, true, true),
	('public.abandoned_outbound_uploads(interval)', false, false, true),
	('public.folders_to_rename(uuid)', false, false, true),
	('public.is_writable(card_placements)', true, true, true),
	('public.is_writable(cards)', true, true, true),
	('public.is_writable(channels)', true, true, true),
	('public.is_writable(goal_boards)', true, true, true),
	('public.is_editable(workspaces)', true, true, true),
	('public.conversion_funnel()', false, true, true),
	('public.mailbox_status()', false, true, true),
	('public.stop_follow_up_sequence(uuid)', false, true, true),
	('public.mail_folder_map_reparent(uuid, text, text)', false, false, true),
	('public.mail_template_workspace_variables(uuid)', true, true, true),
	('public.mark_outbound_email_failed(uuid, text)', false, false, true),
	('public.mark_outbound_email_sent(uuid, text, text[], jsonb)', false, false, true),
	('public.mark_message_filed(uuid)', false, false, true),
	('public.mentionable_people(uuid)', false, true, true),
	('public.messages_to_file(uuid)', false, false, true),
	('public.my_workspace_role(uuid)', false, true, true),
	('public.workflow_occupancy(uuid)', false, true, true),
	('public.is_manageable(mail_outbox)', false, true, true),
	('public.preview_requirement(uuid, uuid, uuid)', false, true, true),
	('public.is_writable(card_revenues)', true, true, true),
	('public.global_search(text, integer)', false, true, true),
	('public.is_actual_writable(card_costs)', true, true, true),
	('public.render_email_template(uuid, uuid, uuid, uuid, uuid)', false, true, true),
	('public.card_profitability(date, date, uuid)', false, true, true),
	('public.reorder_sequence_steps(uuid, uuid[])', false, true, true),
	('public.resume_orphaned_outbound_emails(integer)', false, false, true),
	('public.reschedule_outbound_email(uuid, text, integer)', false, false, true),
	('public.claim_outbound_emails(integer)', false, false, true),
	('public.inbox_tree(uuid, boolean)', false, true, true),
	('public.search_hidden_mail_counts(text)', false, true, true)
	) as v(sig, a, u, s)
	 where has_function_privilege('anon', v.sig, 'EXECUTE') is distinct from v.a or has_function_privilege('authenticated', v.sig, 'EXECUTE') is distinct from v.u
	    or has_function_privilege('service_role', v.sig, 'EXECUTE') is distinct from v.s),
	0, 'les droits d''exécution (anon, authenticated, service_role) des quarante-deux signatures sont ceux d''avant, un par un');
select is((select pg_catalog.count(*)::integer from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = any (array['abandoned_outbound_uploads', 'arm_follow_up_sequence', 'auto_classify_message', 'card_folder_path', 'card_profitability', 'claim_outbound_emails', 'conversion_funnel', 'create_card', 'create_starter_workflow', 'effective_member_access', 'entity_folder_path', 'folders_to_rename', 'global_search', 'inbox_tree', 'is_actual_writable', 'is_administrable', 'is_editable', 'is_manageable', 'is_writable', 'mail_folder_map_reparent', 'mail_template_workspace_variables', 'mailbox_status', 'mark_message_filed', 'mark_outbound_email_failed', 'mark_outbound_email_sent', 'mentionable_people', 'messages_to_file', 'my_workspace_role', 'preview_requirement', 'render_email_template', 'reorder_sequence_steps', 'reschedule_outbound_email', 'resume_orphaned_outbound_emails', 'search_hidden_mail_counts', 'set_notification_preference', 'stale_cards', 'stop_follow_up_sequence', 'workflow_occupancy']) and exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a where a.grantee = 0)),
	0, 'aucune des fonctions du lot n''est exécutable par `public` (le pseudo-rôle)');

-- 6. Les PROPRIÉTÉS : propriétaire, `security definer`, volatilité (relevés d'avant).
select is((select pg_catalog.count(*)::integer from (values
	('public.effective_member_access(uuid, uuid)', 'postgres', true, 's'),
	('public.is_administrable(workspaces)', 'postgres', false, 's'),
	('public.arm_follow_up_sequence(uuid, uuid, uuid)', 'postgres', true, 'v'),
	('public.stale_cards()', 'postgres', false, 's'),
	('public.card_folder_path(uuid)', 'postgres', true, 's'),
	('public.entity_folder_path(text, uuid)', 'postgres', true, 's'),
	('public.auto_classify_message(uuid, text, text[])', 'postgres', true, 'v'),
	('public.create_card(uuid, text, uuid)', 'postgres', false, 'v'),
	('public.create_starter_workflow(uuid)', 'postgres', false, 'v'),
	('public.set_notification_preference(text, boolean)', 'postgres', true, 'v'),
	('public.abandoned_outbound_uploads(interval)', 'postgres', true, 's'),
	('public.folders_to_rename(uuid)', 'postgres', true, 's'),
	('public.is_writable(card_placements)', 'postgres', false, 's'),
	('public.is_writable(cards)', 'postgres', false, 's'),
	('public.is_writable(channels)', 'postgres', false, 's'),
	('public.is_writable(goal_boards)', 'postgres', false, 's'),
	('public.is_editable(workspaces)', 'postgres', false, 's'),
	('public.conversion_funnel()', 'postgres', false, 's'),
	('public.mailbox_status()', 'postgres', false, 's'),
	('public.stop_follow_up_sequence(uuid)', 'postgres', true, 'v'),
	('public.mail_folder_map_reparent(uuid, text, text)', 'postgres', true, 'v'),
	('public.mail_template_workspace_variables(uuid)', 'postgres', false, 's'),
	('public.mark_outbound_email_failed(uuid, text)', 'postgres', true, 'v'),
	('public.mark_outbound_email_sent(uuid, text, text[], jsonb)', 'postgres', true, 'v'),
	('public.mark_message_filed(uuid)', 'postgres', true, 'v'),
	('public.mentionable_people(uuid)', 'postgres', false, 's'),
	('public.messages_to_file(uuid)', 'postgres', true, 's'),
	('public.my_workspace_role(uuid)', 'postgres', false, 's'),
	('public.workflow_occupancy(uuid)', 'postgres', false, 's'),
	('public.is_manageable(mail_outbox)', 'postgres', false, 's'),
	('public.preview_requirement(uuid, uuid, uuid)', 'postgres', false, 's'),
	('public.is_writable(card_revenues)', 'postgres', false, 's'),
	('public.global_search(text, integer)', 'postgres', false, 's'),
	('public.is_actual_writable(card_costs)', 'postgres', false, 's'),
	('public.render_email_template(uuid, uuid, uuid, uuid, uuid)', 'postgres', false, 's'),
	('public.card_profitability(date, date, uuid)', 'postgres', false, 's'),
	('public.reorder_sequence_steps(uuid, uuid[])', 'postgres', false, 'v'),
	('public.resume_orphaned_outbound_emails(integer)', 'postgres', true, 'v'),
	('public.reschedule_outbound_email(uuid, text, integer)', 'postgres', true, 'v'),
	('public.claim_outbound_emails(integer)', 'postgres', true, 'v'),
	('public.inbox_tree(uuid, boolean)', 'postgres', false, 's'),
	('public.search_hidden_mail_counts(text)', 'postgres', false, 's')
	) as v(sig, proprietaire, definer, volatilite)
	 join pg_proc p on p.oid = v.sig::regprocedure
	 where pg_get_userbyid(p.proowner) is distinct from v.proprietaire or p.prosecdef is distinct from v.definer or p.provolatile::text is distinct from v.volatilite),
	0, 'propriétaire, `security definer` et volatilité des quarante-deux signatures sont ceux d''avant, un par un');

-- 7. Les COMMENTAIRES : chaque fonction qui en portait un le garde.
select is((select pg_catalog.count(*)::integer from (values
	('public.effective_member_access(uuid, uuid)'),
	('public.is_administrable(workspaces)'),
	('public.stale_cards()'),
	('public.card_folder_path(uuid)'),
	('public.entity_folder_path(text, uuid)'),
	('public.auto_classify_message(uuid, text, text[])'),
	('public.create_starter_workflow(uuid)'),
	('public.set_notification_preference(text, boolean)'),
	('public.abandoned_outbound_uploads(interval)'),
	('public.folders_to_rename(uuid)'),
	('public.is_writable(cards)'),
	('public.is_writable(channels)'),
	('public.is_writable(goal_boards)'),
	('public.is_editable(workspaces)'),
	('public.conversion_funnel()'),
	('public.mailbox_status()'),
	('public.stop_follow_up_sequence(uuid)'),
	('public.mail_folder_map_reparent(uuid, text, text)'),
	('public.mark_outbound_email_failed(uuid, text)'),
	('public.mark_outbound_email_sent(uuid, text, text[], jsonb)'),
	('public.mark_message_filed(uuid)'),
	('public.mentionable_people(uuid)'),
	('public.messages_to_file(uuid)'),
	('public.my_workspace_role(uuid)'),
	('public.is_manageable(mail_outbox)'),
	('public.preview_requirement(uuid, uuid, uuid)'),
	('public.is_writable(card_revenues)'),
	('public.global_search(text, integer)'),
	('public.is_actual_writable(card_costs)'),
	('public.render_email_template(uuid, uuid, uuid, uuid, uuid)'),
	('public.card_profitability(date, date, uuid)'),
	('public.reorder_sequence_steps(uuid, uuid[])'),
	('public.resume_orphaned_outbound_emails(integer)'),
	('public.reschedule_outbound_email(uuid, text, integer)'),
	('public.claim_outbound_emails(integer)'),
	('public.inbox_tree(uuid, boolean)'),
	('public.search_hidden_mail_counts(text)')
	) as v(sig)
	 where pg_catalog.obj_description(v.sig::regprocedure, 'pg_proc') is null),
	0, 'les 37 fonctions qui portaient un commentaire le gardent');

-- 8. Les COLONNES CALCULÉES : la notation d'attribut (ce que PostgREST emploie pour `select=is_writable`) les résout sur chaque table.
select lives_ok($$select r.is_writable from public.cards r limit 0$$, '`cards.is_writable` se lit par la notation d''attribut');
select lives_ok($$select r.is_writable from public.channels r limit 0$$, '`channels.is_writable` se lit par la notation d''attribut');
select lives_ok($$select r.is_writable from public.card_placements r limit 0$$, '`card_placements.is_writable` se lit par la notation d''attribut');
select lives_ok($$select r.is_writable from public.goal_boards r limit 0$$, '`goal_boards.is_writable` se lit par la notation d''attribut');
select lives_ok($$select r.is_writable from public.card_revenues r limit 0$$, '`card_revenues.is_writable` se lit par la notation d''attribut');
select lives_ok($$select r.is_actual_writable from public.card_costs r limit 0$$, '`card_costs.is_actual_writable` se lit par la notation d''attribut');
select lives_ok($$select r.is_editable from public.workspaces r limit 0$$, '`workspaces.is_editable` se lit par la notation d''attribut');
select lives_ok($$select r.is_administrable from public.workspaces r limit 0$$, '`workspaces.is_administrable` se lit par la notation d''attribut');
select lives_ok($$select r.is_manageable from public.mail_outbox r limit 0$$, '`mail_outbox.is_manageable` se lit par la notation d''attribut');

-- 9. Les ANCIENS NOMS répondent en erreur : fonction (42883), colonne calculée (42703), paramètre nommé (42883).
select throws_ok($$select public.creer_affaire('00000000-0000-4000-8000-000000000000'::uuid, 'x', null)$$, '42883', null, 'l''ancienne `creer_affaire` est introuvable (42883)'); -- fonctions-anglais: ancien nom
select throws_ok($$select * from public.cards_figees()$$, '42883', null, 'l''ancienne `cards_figees` est introuvable (42883)'); -- fonctions-anglais: ancien nom
select throws_ok($$select * from public.recherche_globale('x', 5)$$, '42883', null, 'l''ancienne `recherche_globale` est introuvable (42883)'); -- fonctions-anglais: ancien nom
select throws_ok($$select r.ecriture_permise from public.cards r limit 0$$, '42703', null, 'l''ancienne colonne calculée `ecriture_permise` est introuvable (42703)'); -- fonctions-anglais: ancien nom
select throws_ok($$select r.reel_saisissable from public.card_costs r limit 0$$, '42703', null, 'l''ancienne colonne calculée `reel_saisissable` est introuvable (42703)'); -- fonctions-anglais: ancien nom
select throws_ok($$select public.create_card(p_channel => '00000000-0000-4000-8000-000000000000'::uuid, p_titre => 'x')$$, '42883', null, 'l''ancien paramètre `p_titre` est introuvable (42883)'); -- fonctions-anglais: ancien nom
select throws_ok($$select * from public.global_search(p_terme => 'x')$$, '42883', null, 'l''ancien paramètre `p_terme` est introuvable (42883)'); -- fonctions-anglais: ancien nom

select * from finish();

rollback;
