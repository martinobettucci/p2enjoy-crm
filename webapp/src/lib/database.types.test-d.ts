// @verifies CRM-153 (docs/BACKLOG.md) — tranche T1 : les quatre tables d'une organisation au témoin des tables, `organization_list` remplacée sans changer le compte (docs/SPEC-organisations.md §9.1, §9.2)
// @verifies CRM-161 (docs/BACKLOG.md) — tranche T3.c : `organization_list` remplacée (`p_workspace_ids`, `workspace_id` rendu, `p_workspace_id` facultatif) et `temps_valorise` qui rend `workspace_id`, sans changer le compte (docs/SPEC-espace-courant.md §16.8.1, §16.8.2 ; docs/SCHEMA.md « Migrations `0201` et `0202` »)
// @verifies CRM-154 (docs/BACKLOG.md) — tranche T2 : `reorder_channels` au témoin des fonctions (docs/SPEC-administration-arborescence.md §15.2)
// @verifies CRM-149 (docs/BACKLOG.md) — tranche T1 : la table `mcp_prompts` au témoin des types générés (docs/SPEC-mcp.md §17.2)
// @verifies CRM-141 (docs/BACKLOG.md) — tranches T1 et T2 : les trois tables et les cinq fonctions des pastilles d'un mail dans
//           les types générés (docs/SPEC-mail-subsystem.md §31.2 à §31.5 ; docs/SPEC-ia.md §15.4)
// @verifies CRM-123 (docs/BACKLOG.md) — tranche T2 : `platform_regenerate_card_addresses` au témoin des fonctions (docs/SPEC-cards.md §3.6 point 7)
// @verifies CRM-073 (docs/BACKLOG.md) — tranche T1 : les deux tables et les cinq fonctions des webhooks aux témoins (docs/SPEC-webhooks.md §4)
// @verifies CRM-071 (docs/BACKLOG.md) — tranche T6 : `import_cards` au témoin des fonctions (docs/SPEC-vues-import-export.md §6.3 bis)
// @verifies CRM-071 (docs/BACKLOG.md) — tranche T4 : `export_cards` et `export_contacts` au témoin des fonctions
// @verifies CRM-071 (docs/BACKLOG.md) — tranche T1 : `saved_views` au témoin des tables (docs/SPEC-vues-import-export.md §2)
// @verifies CRM-069 (docs/BACKLOG.md) — tranches T1 et T4 : `labels`, `card_labels`, `digest_subscriptions` et `digest_runs` au témoin des tables (docs/SPEC-etiquettes-digest.md §2)
// @verifies CRM-093 (docs/BACKLOG.md) — tranche T1 : les trois surcharges de `is_writable`, docs/SCHEMA.md §9 bis.8 ter
// @verifies CRM-006 (docs/BACKLOG.md) — contrat des types générés depuis le schéma
// @verifies docs/SPEC-types.md §5 (fichier produit), §7 (ce que les types n'expriment pas)
// @verifies docs/SCHEMA.md §1 (socle d'identité) ; docs/INCONSISTENCY_REPORT.md INC-010
// @verifies CRM-094 (docs/BACKLOG.md) tranche T1 — `create_starter_workflow` au témoin des fonctions
//           (docs/SPEC-workflow-engine.md §7 quater)
// @verifies CRM-118 (docs/BACKLOG.md) tranche T1.b — `set_default_workflow` au témoin des fonctions
//           (docs/SPEC-workflow-engine.md §7 quinquies.1)
// @verifies CRM-095 (docs/BACKLOG.md) tranche T1 — `create_card` au témoin des fonctions
//           (docs/SPEC-cards.md §18.2)
// @verifies CRM-097 (docs/BACKLOG.md) tranches T1 et T2 — `suggestions_ia`, `suggestions_ia_revisions` et
//           `accepter_suggestion_ia` aux témoins (docs/SPEC-ia.md §5, §12.3 ; décisions 617 et 618)
// @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §7.2 — `workspace_invitations` et
//           `ouvrir_session_sso` dans le contrat de types (tranche T1) ; §5.6 — `sessions_sso` et
//           ses quatre fonctions de service (tranche T3 bis, témoin rattrapé en T4)
// @verifies CRM-098 (docs/BACKLOG.md) tranche T1 — `couts_personnel`, `saisies_temps` et `temps_valorise` aux
//           témoins (docs/SPEC-temps.md §3, §6.2 ; décision 621)
// @verifies CRM-099 (docs/BACKLOG.md) tranche T1 — `card_cost_actuals` au témoin des tables (docs/SPEC-costs.md
//           §2.3 bis ; décision 622)
// @verifies CRM-111 (docs/BACKLOG.md) tranche T4.1 — `temps_valorise` rend `shared` (docs/SPEC-rattachements.md §6,
//           docs/SPEC-temps.md §6.2 ; décision 814)
// @verifies CRM-111 (docs/BACKLOG.md) tranche T5.1 — `card_profitability` rend `shared` (docs/SPEC-recettes.md §5 ;
//           décision 643)
// @verifies CRM-128 (docs/BACKLOG.md) tranche T2 — `mail_drafts`, `prepare_email`, `send_email_draft`, `discard_email_draft`
//           (docs/SPEC-mails-prepares.md §3)
// @verifies CRM-143 (docs/BACKLOG.md) tranche T4 — `mail_attachment_risk_acknowledgments`, `acknowledge_unscanned_attachment`,
//           `mail_attachments_to_rescan`, `mail_attachment_record_scan`, `mail_attachments.av_skip_reason`,
//           `mail_drafts.attachments` (docs/SPEC-pieces-jointes.md §17.3, §17.5, §17.6 ; docs/SCHEMA.md « Migration `0173` »)
//
// Test **unitaire** du contrat de types. Il ne s'exécute pas : il se compile. Chaque assertion
// ci-dessous est une contrainte que `tsc --noEmit` vérifie, et qui fait échouer la compilation
// dès qu'elle cesse d'être vraie — parce qu'une migration a changé le schéma, ou parce que le
// fichier généré a été édité à la main.
//
// Vérifier : npm run typecheck
//
// Ce fichier ne remplace pas la garde anti-dérive (`npm run types:check`) : celle-ci prouve que
// le fichier versionné correspond à la base, celui-ci prouve que son contenu dit ce que le
// produit attend. Les deux sont nécessaires — un fichier fidèle à un schéma faux passerait la
// première et devrait échouer ici.

import type {
  Database,
  Json,
  Tables,
  TablesInsert,
  TablesUpdate,
} from './database.types.js'

// --- Outillage d'assertion ---------------------------------------------------------------------
// `Equal` compare deux types de façon **exacte** : ni l'un ni l'autre ne peut être plus large.
// Une simple contrainte `extends` accepterait `any`, ce qui laisserait passer précisément ce que
// ces types sont censés empêcher.

type Equal<A, B> =
  (<T>() => T extends A ? 1 : 2) extends <T>() => T extends B ? 1 : 2 ? true : false

type Expect<T extends true> = T

// --- 1. Les tables du socle d'identité, et elles seules -----------------------------------------
// docs/SCHEMA.md §1. Une table ajoutée sans régénération, ou régénérée sans que ce test soit
// étendu, casse ici.
//
// RÉVISÉ PAR `CRM-058`, qui livre `mail_outbox` — la file d'envoi. Le client la LIT (la lecture
// suit la card) et n'y écrit jamais : `queue_outbound_email` est la seule porte.
//
// RÉVISÉ PAR `CRM-078`, qui livre `workflow_versions` — les photographies immuables d'un workflow.
// Le client la LIT et n'y écrit JAMAIS : `publish_workflow_version` est la seule porte, et la mise
// à jour est refusée jusque sous la clé de service (docs/SPEC-workflow-engine.md §7 ter.4). Le
// type généré, lui, expose `Insert` et `Update` comme pour n'importe quelle table : le générateur
// ne lit ni les politiques, ni les privilèges, ni les triggers. C'est la même limite qu'INC-027,
// et elle est nommée ici plutôt que laissée à la surprise du prochain lecteur.
//
// RÉVISÉ PAR `CRM-081`, tranche 2 e, qui régénère le contrat laissé en arrière par la tranche 2 c :
// `mail_thread_snoozes` — l'état de sommeil d'un fil de messagerie, livré par la migration `0048`.
// Le client la LIT et n'y écrit JAMAIS : `snooze_thread` et `wake_thread` sont la seule porte, et
// la fermeture est tenue par le PRIVILÈGE plutôt que par une politique (docs/SPEC-cards.md
// §16.14.6) — un `POST` direct rend `42501`, mesuré au point J du §16.15.1. Le type généré expose
// pourtant `Insert` et `Update`, exactement la limite déjà nommée ci-dessus pour
// `workflow_versions`.
//
// RÉVISÉ PAR `CRM-082`, qui livre le tableau d'objectifs : `goal_boards`, `goal_blocks` et
// `goal_links` (migration `0049`, `docs/SCHEMA.md` §9 bis.1 à §9 bis.3). Vingt-neuf tables
// deviennent TRENTE-DEUX.
//
// Contrairement aux deux révisions précédentes, le client ÉCRIT DIRECTEMENT dans ces trois
// tables : le tableau d'objectifs n'a AUCUNE RPC, et c'est un choix de la spécification, pas un
// oubli. Poser un bloc, le déplacer, régler son remplissage et tracer une flèche sont des gestes
// de composition libre dont la règle tient entièrement dans les politiques — y compris
// l'asymétrie du `using` et du `with check` qui laisse RETIRER un lien sans laisser le REPOSER
// (`docs/SPEC-goals.md` §4.2). `Insert` et `Update` sont donc ici des portes réelles, et non la
// limite du générateur nommée ci-dessus.
//
// LES QUATRE FONCTIONS D'APPUI DE CETTE UNITÉ N'APPARAISSENT PAS dans `_fonctions` plus bas, et
// c'est attendu : `app.can_read_goal_board`, `app.can_write_goal_board`, `app.can_read_goal_block`
// et `app.can_write_goal_block` vivent dans le schéma `app`, que PostgREST n'expose pas. Le compte
// de fonctions appelables en RPC reste donc inchangé.

// RÉVISÉ PAR `CRM-084`, qui livre les enveloppes budgétaires : `budgets` et `budget_occurrences`
// (migration `0050`, `docs/SCHEMA.md` §9 bis.4 et §9 bis.5). Trente-deux tables deviennent
// TRENTE-QUATRE.
//
// Le client y ÉCRIT DIRECTEMENT, comme pour les objectifs et pour la même raison : créer, doter,
// rendre récurrent ou clôturer un budget sont des mises à jour ordinaires dont la règle tient
// entièrement dans les politiques — `admin` du workspace pour l'écriture, `app.can_read_track`
// pour la lecture (`docs/SPEC-costs.md` §3). Aucune RPC n'est nécessaire, et en poser une
// masquerait la règle au lieu de la porter.
//
// `Insert` ET `Update` EXPOSENT POURTANT DES CHEMINS QUE LA BASE REFUSE, et c'est la limite du
// générateur déjà nommée plus haut, ici sous deux formes : le type autorise une occurrence sur un
// budget non récurrent, que `app.budget_occurrences_verifier_recurrence` refuse, et il autorise à
// remettre `is_recurrent` à faux sous des occurrences existantes, que `app.budgets_verifier_
// recurrence` refuse. Le générateur ne lit ni les triggers ni les politiques ; c'est le code de
// l'écran qui doit traduire ces refus, et `e2e/api/budgets.spec.ts` qui en fixe les codes.
//
// LES DEUX FONCTIONS D'APPUI DE CETTE UNITÉ N'APPARAISSENT PAS non plus dans `_fonctions` :
// `app.can_read_budget` et `app.can_write_budget` vivent dans le schéma `app`, que PostgREST
// n'expose pas. Le compte de fonctions appelables en RPC reste inchangé.

// `card_costs`, LIVRÉE PAR `CRM-085`, ENTRE ICI POUR LA MÊME RAISON ET AVEC LA MÊME LIMITE. Le
// générateur voit `actual_cost: number | null` — nul n'est PAS zéro (`docs/SPEC-costs.md` §2.3), et
// c'est la seule des trois règles de cette table qu'un type puisse porter. Les deux autres lui
// échappent entièrement :
//
//   * `occurrence_id` est exigée SI ET SEULEMENT SI le budget est récurrent. Aucun type ne relie
//     deux tables par la valeur d'une colonne de l'une ; `Insert` l'expose donc comme facultative
//     dans les deux cas, et c'est `app.card_costs_verifier_rattachement` qui tranche ;
//   * `Update` autorise à réécrire `budget_id` et `occurrence_id`, que le même trigger refuse dès
//     qu'un côté est clôturé — alors qu'il laisse passer `actual_cost` et `label`. C'est la
//     frontière du §2.3, et elle est INVISIBLE au générateur.
//
// `app.budget_est_ouvert` n'apparaît pas davantage dans `_fonctions` : elle vit dans le schéma
// `app`. Le compte de fonctions appelables en RPC reste inchangé.

// `card_templates`, LIVRÉE PAR `CRM-068` T4a (migration `0131`) : les modèles d'affaires. CE QUI ÉCHAPPE AU GÉNÉRATEUR :
// `field_values` est un `Json` dont chaque clé doit répondre à une question NON archivée du workflow et chaque valeur passer
// la règle d'une valeur d'affaire (`app.card_templates_valider`, `22023 template_field_unknown`, `invalid_field_value`) ;
// `id` et `created_by` sont fermés au client par privilège de colonne ; aucune suppression n'est ouverte.
// `webhook_endpoints` et `webhook_deliveries`, LIVRÉES PAR `CRM-073` T1 (migration `0139`) : les webhooks sortants. CE QUI
// ÉCHAPPE AU GÉNÉRATEUR : `events` est un `string[]` borné à la liste fermée du §3 de `docs/SPEC-webhooks.md`, sans doublon,
// sans événement de contact quand `channel_id` est posé (`23514`) ; `url` exige `https://` ; aucune insertion n'est ouverte
// au client — la création passe par `create_webhook_endpoint` — et `webhook_deliveries` ne s'écrit que par la base et la
// clé de service.
// `mail_drafts`, LIVRÉE PAR `CRM-128` T2 (migration `0162`) : les mails préparés. CE QUI ÉCHAPPE AU GÉNÉRATEUR : la RLS
// ne rend que ceux de la personne ; `authenticated` n'a que `SELECT` — toute écriture passe par `prepare_email`,
// `send_email_draft` et `discard_email_draft` (docs/SPEC-mails-prepares.md §3).
// `mail_attachment_risk_acknowledgments`, LIVRÉE PAR `CRM-143` T1 (migration `0173`) : la confirmation du risque d'une pièce
// non analysée. CE QUI ÉCHAPPE AU GÉNÉRATEUR : la RLS ne rend que les siennes ; `authenticated` n'a que `SELECT` — la pose
// passe par `acknowledge_unscanned_attachment` (docs/SPEC-pieces-jointes.md §17.3).
// `mail_trash_moves`, LIVRÉE PAR `CRM-138` T1 (migration `0180`) : les déplacements IMAP d'un message effacé. CE QUI ÉCHAPPE
// AU GÉNÉRATEUR : `state` est une liste fermée — `pending`, `done`, `failed`, `cancelled` — ; la RLS ne rend que les lignes
// d'un message de la corbeille visible ; `authenticated` n'a que `SELECT` — tout passe par `delete_message`,
// `restore_message` et, pour la clé de service, `trash_move_record` (docs/SPEC-mail-subsystem.md §29.2).
// `mail_labels`, `mail_message_labels` et `mail_label_evaluations`, LIVRÉES PAR `CRM-141` T1 (migration `0183`) : les
// pastilles d'un mail. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `color` est un des cinq jetons, `source` vaut `llm` ou `manual`, `state`
// `pending`, `done` ou `failed`, `last_error` une liste fermée ; une ligne `llm` est toujours posée ; `authenticated` n'écrit
// que `mail_labels` (administrateurs) — les deux autres passent par `set_message_label`, `request_label_evaluation` et la
// passe (docs/SPEC-mail-subsystem.md §31.2, §31.3).
// `mcp_prompts`, LIVRÉE PAR `CRM-149` T1 (migration `0185`) : les prompts du connecteur, par espace. CE QUI ÉCHAPPE AU
// GÉNÉRATEUR : `key` suit `^[a-z0-9]+(-[a-z0-9]+)*$` (2 à 40) et est unique dans l'espace ; `created_by` et `updated_by`
// sont posés par la base ; `authenticated` écrit `key`, `title`, `description` et `body` — l'administrateur seul, par la
// RLS — et supprime (docs/SPEC-mcp.md §17.2, §17.3).
// `mail_message_transfers` et `mail_blocked_senders`, LIVRÉES PAR `CRM-156` T2 (migration `0190`) : le transfert d'un mail
// à un membre, et les expéditeurs bloqués d'un espace. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `authenticated` ne les écrit pas — les
// fonctions `transfer_message`, `remove_message_transfer`, `block_sender` et `unblock_sender` sont les seuls chemins ;
// `address` est en minuscules, sans blancs (docs/SPEC-mail-subsystem.md §32.7, §32.8).
// `card_address_aliases` et `track_moves`, LIVRÉES PAR `CRM-162` T1 (migration `0197`) : l'ancienne adresse d'une affaire
// déplacée, et la trace de chaque déplacement d'un track. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `authenticated` n'écrit ni l'une
// ni l'autre — `move_track` est le seul chemin — et ne lit pas les alias ; il lit un déplacement s'il lit le track
// (docs/SPEC-deplacement-track.md §8, §10).
// `connector_instructions`, LIVRÉE PAR `CRM-165` T1 (migration `0200`) : les consignes de la plateforme, une ligne. CE QUI
// ÉCHAPPE AU GÉNÉRATEUR : aucun client ne la lit ni ne l'écrit — les fonctions `platform_connector_instructions`,
// `platform_set_connector_instructions`, `connector_instructions_text` et `connector_instructions_publish_base` sont les
// seuls chemins ; `body` tient en 4 000 caractères (docs/SPEC-mcp.md §18.2, §18.3).
type _tables = Expect<
  Equal<
    keyof Database['public']['Tables'],
    | 'card_address_aliases'
    | 'track_moves'
    | 'connector_instructions'
    | 'mail_message_transfers'
    | 'mail_blocked_senders'
    | 'mcp_prompts'
    | 'mail_labels'
    | 'mail_message_labels'
    | 'mail_label_evaluations'
    | 'mail_trash_moves'
    | 'mail_attachment_risk_acknowledgments'
    | 'mail_drafts'
    | 'budget_occurrences'
    | 'budgets'
    | 'webhook_endpoints'
    | 'webhook_deliveries'
    // `0063` de `CRM-064` tranche 1 ajoute `card_comment_mentions`, ET LE TÉMOIN L'A VU CETTE
    // FOIS-CI. C'est la première fois de la série : les trois occurrences ci-dessous ont toutes
    // pour cause une migration livrée sans que `scripts/generate-types.sh` soit rejoué, au motif
    // que la tranche ne touchait aucun écran. `CRM-064` tranche 1 n'en touche aucun non plus, et
    // régénère quand même — la règle formulée plus bas, appliquée.
    // `0125` de `CRM-068` TRANCHE T1 ajoute `card_checklist_items`, `workflow_step_checklist_items` et
    // `workflow_transition_required_checklist_items` (docs/SPEC-checklists.md §3). CE QUI ÉCHAPPE AU GÉNÉRATEUR : le
    // client n'écrit ni `checked_at`, ni `checked_by`, ni `placement_id` (privilèges de colonne) ; un point d'étape ne se
    // renomme ni ne se retire (`step_item_locked`) ; une exigence ne vise que l'étape de départ de sa transition.
    | 'card_checklist_items'
    // `0152` de `CRM-112` TRANCHE T1 ajoute `card_common_fields` et `card_common_field_values` (docs/SPEC-champs-communs.md
    // §3, §4). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `key` et `type` d'une définition ne se réécrivent pas, et rien ne se supprime
    // (privilèges de colonne) ; `position` et `updated_by` sont posés par la base ; une valeur passe la règle de son type
    // (`invalid_field_value`) et n'appartient qu'à un champ de l'espace de son affaire (clés composites par `workspace_id`).
    | 'card_common_field_values'
    | 'card_common_fields'
    | 'card_templates'
    // `0132` de `CRM-069` TRANCHE T1 ajoute `labels` et `card_labels` (docs/SPEC-etiquettes-digest.md §2). CE QUI ÉCHAPPE
    // AU GÉNÉRATEUR : `card_labels.Insert` expose `workspace_id` et `created_by`, que la base pose (privilèges de colonne,
    // `app.card_labels_avant`) ; une étiquette archivée est refusée (`22023 label_archived`) ; le catalogue ne se supprime
    // pas.
    | 'labels'
    | 'card_labels'
    // `0133` de `CRM-069` TRANCHE T4 ajoute `digest_subscriptions` et `digest_runs` (docs/SPEC-etiquettes-digest.md §5). CE
    // QUI ÉCHAPPE AU GÉNÉRATEUR : `digest_subscriptions.Insert` expose `profile_id`, que la base pose (l'appelant) ;
    // `digest_runs` est fermée à tout client.
    | 'digest_subscriptions'
    | 'digest_runs'
    // `0135` de `CRM-071` TRANCHE T1 ajoute `saved_views` (docs/SPEC-vues-import-export.md §2). CE QUI ÉCHAPPE AU
    // GÉNÉRATEUR : `Insert` expose `workspace_id` et `owner_id`, que la base pose (l'espace du channel, l'appelant) ;
    // `filters` est un `Json` libre, que `app.saved_view_filters_valid` borne à six clés ; une vue publiée ne redevient pas
    // privée (`22023 saved_view_cannot_be_unpublished`).
    | 'saved_views'
    // `0209` de `CRM-130` TRANCHE T1 ajoute `lanes`, `channel_lanes` et `lane_members` — les couloirs du board d'un channel
    // (docs/SPEC-couloirs.md §4). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `Insert` et `Update` sont exposés alors que la base les refuse à
    // `authenticated` (aucun privilège d'écriture : les fonctions de couloir sont l'unique chemin) ; `lanes.rule` est un `Json` libre que
    // `app.lane_rule_valid` borne à six clés ; l'exclusivité d'un rattachement dans un seul couloir manuel d'un channel est tenue par un
    // déclencheur.
    | 'lanes'
    | 'channel_lanes'
    | 'lane_members'
    | 'card_comment_mentions'
    | 'card_comments'
    // `0088` de `CRM-099` TRANCHE T1 ajoute `card_cost_actuals` — les réels d'une ligne de coût, dont la base tient la
    // somme dans `card_costs.actual_cost` (docs/SPEC-costs.md §2.3 bis, décision 622). CE QUI ÉCHAPPE AU GÉNÉRATEUR :
    // `card_costs.Update` expose toujours `actual_cost`, qu'un déclencheur refuse d'écrire (« reel derive »).
    | 'card_cost_actuals'
    | 'card_contacts'
    | 'card_events'
    | 'card_costs'
    // `0095` de `CRM-108` TRANCHE T2 ajoute `card_revenues` et `card_revenue_actuals` — les lignes de recette d'une
    // affaire et leurs réels (docs/SPEC-recettes.md §2, décision 632). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `Update` expose
    // `actual_amount`, qu'un déclencheur refuse d'écrire (« reel derive »), et `card_id`, qui ne change jamais.
    | 'card_revenues'
    | 'card_revenue_actuals'
    | 'card_field_values'
    // `0060` de `CRM-063` sous-tranche 4b ajoute `card_sequence_enrollments`, et LE TÉMOIN NE L'A
    // PAS VU EN SON TEMPS : la sous-tranche ne livrait aucune ligne de TypeScript, donc aucune
    // raison de régénérer. C'est la TROISIÈME occurrence du même défaut de chaîne — après
    // `stale_cards` et `mail_templates` —, et sa répétition dit que la règle ne peut pas dépendre
    // du fait qu'une sous-tranche touche ou non l'interface : une migration qui ajoute un objet au
    // schéma exposé régénère les types DANS LE MÊME CHANGEMENT, écran ou pas.
    | 'card_sequence_enrollments'
    // `0108` de `CRM-111` TRANCHE T2.1 ajoute `card_placements` — le rattachement d'une affaire à un channel
    // (docs/SPEC-rattachements.md §3.1). Le type montre un `Insert` et un `Update` que la base refuse à TOUS les rôles,
    // `service_role` compris : pendant la transition, le miroir de `cards` est le seul écrivain (décision 705).
    | 'card_placements'
    | 'cards'
    | 'channel_members'
    | 'channels'
    | 'contacts'
    | 'form_field_rules'
    | 'form_fields'
    | 'goal_blocks'
    | 'goal_boards'
    | 'goal_links'
    | 'mail_attachments'
    | 'mail_folder_map'
    | 'mail_inbound_accounts'
    | 'mail_message_occurrences'
    // `0105` de `CRM-057` TRANCHE 2 ajoute `mail_message_reads` — les lectures PERSONNELLES de l'inbox
    // (docs/SPEC-mail-subsystem.md §18 bis.3). Le type montre un `Insert` que la base refuse à `authenticated` : la table
    // n'est écrite que par `mark_messages_read` et `mark_message_unread`.
    | 'mail_message_reads'
    | 'mail_messages'
    | 'mail_outbound_identities'
    | 'mail_outbox'
    // `0059` de `CRM-063` sous-tranche 4a — même défaut de chaîne que juste au-dessus, et même
    // cause : 4a ne livrait aucun écran.
    | 'mail_sequence_steps'
    | 'mail_sequences'
    // `0055` de `CRM-063` tranche 1 ajoute `mail_templates`, et LE TÉMOIN NE L'A PAS VU EN SON
    // TEMPS — même défaut de chaîne que celui décrit plus bas pour `stale_cards`, et pour la
    // même cause : la migration a été livrée sans que `scripts/generate-types.sh` soit rejoué. Le
    // fichier généré ignorait la table, ce témoin comparait donc deux états également périmés, et
    // il est resté VERT. Il n'a rougi qu'à la régénération, faite par la sous-tranche 2b parce que
    // son écran lit cette table. La leçon reste celle de la chaîne : une migration qui ajoute un
    // objet au schéma exposé régénère les types DANS LE MÊME CHANGEMENT.
    | 'mail_templates'
    | 'mail_thread_snoozes'
    // `0064` de `CRM-064` tranche 2 ajoute `notifications`, ET LE TÉMOIN L'A VUE DÈS SA NAISSANCE
    // — deuxième fois consécutive, après `card_comment_mentions`. La tranche 2 ne touche aucun
    // écran non plus, et régénère quand même : c'est la règle formulée plus bas, appliquée.
    //
    // CE QUE LE GÉNÉRATEUR VOIT, ET CE QUI LUI ÉCHAPPE. Il voit `read_at: string | null` — l'état
    // lu / non lu —, et c'est la seule des règles de cette table qu'un type puisse porter. Les
    // autres lui échappent entièrement :
    //
    //   * `Insert` expose toutes les colonnes comme si un client pouvait poser une ligne. AUCUN
    //     ne le peut : le refus est DOUBLE — ni privilège `INSERT`, ni politique — et le seul
    //     chemin est le trigger `app.notifications_apres_mention`
    //     (`docs/SPEC-notifications.md` §15.3) ;
    //   * `Update` expose les huit colonnes, alors qu'un privilège de COLONNE borne le geste à
    //     `read_at` seule. C'est un `42501` que le type ne saura jamais annoncer (§15.2) ;
    //   * la date de lecture est imposée par la base : `read_at` envoyé est remplacé par `now()`,
    //     ce qu'aucun type ne dit (§15.1).
    //
    // `app.notifications_apres_mention` et `app.notifications_avant_maj` n'apparaissent pas dans
    // `_fonctions` : elles vivent dans le schéma `app`, que PostgREST n'expose pas. Le compte de
    // fonctions appelables en RPC reste inchangé.
    | 'notifications'
    // `0067` de `CRM-064` TRANCHE 4 ajoute `notification_preferences`, et le témoin l'a vue dans
    // le même changement — la chaîne tient pour la quatrième fois consécutive, l'écran des
    // préférences étant livré par la même tranche que la table qu'il lit.
    //
    // CE QUE LE TYPE PORTE, ET CE QU'IL NE PORTERA JAMAIS. `Insert` et `Update` sont EXPOSÉS par
    // le générateur alors que les deux sont IMPOSSIBLES par la vraie route : la table n'accorde
    // à `authenticated` ni `insert`, ni `update`, ni `delete` (§46.2), et n'a aucune politique
    // d'écriture. Le seul chemin est la RPC `set_notification_preference` ci-dessous. Un
    // générateur ne lit ni les privilèges, ni les politiques : c'est exactement la même frontière
    // que pour `notifications`, et elle se prouve par le contrat d'API, jamais par un type.
    //
    // De même, `updated_at` apparaît facultatif à l'insertion parce qu'il a un défaut — mais une
    // valeur envoyée ne survit PAS : le trigger `app.preferences_notifications_avant_ecriture` la
    // remplace par `now()` (§43.2). Aucun type ne dit cela.
    //
    // `app.notification_consentie` n'apparaît pas dans `_fonctions` : elle vit dans le schéma
    // `app`, que PostgREST n'expose pas.
    | 'notification_preferences'
    | 'organizations'
    // `0188` de `CRM-153` TRANCHE T1 ajoute les quatre tables d'une organisation (docs/SPEC-organisations.md §9.1, §9.2) et la
    // colonne `notifications.subject_organization_id`. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `Insert` et `Update` montrent toutes les
    // colonnes, alors que des privilèges de colonne les bornent — `name`, `color` à la création d'une catégorie (et son
    // espace), `name`, `color`, `archived_at` à sa modification ; `organization_id`, `category_id` à la pose ; `body`,
    // `deleted_at` à la modification d'un commentaire ; aucune suppression d'une catégorie ni d'un commentaire. Les refus
    // nommés `category_archived`, `category_other_workspace` (22023), `comment_deleted`, `comment_immutable_column`,
    // `comment_moderation_limitee`, `mention_destinataire_sans_acces` (P0001) ne se lisent que dans le contrat d'API.
    | 'organization_categories'
    | 'organization_category_links'
    | 'organization_comments'
    | 'organization_comment_mentions'
    // `0089` de `CRM-101` TRANCHE T1 ajoute `plateforme_journal` (devenu `platform_events` par la `0211`, `INC-286` lot 2) et `superadmins` (docs/SPEC-plateforme.md §5, décision
    // 627). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les deux tables sont FERMÉES à l'API — RLS sans politique, aucun privilège
    // client —, et `Row`, `Insert`, `Update` décrivent des gestes qu'aucun jeton de la webapp ne peut faire ; tout passe
    // par les fonctions `plateforme_*`, gardées.
    | 'platform_events'
    // `0090` de `CRM-102` TRANCHE T1 ajoute `mcp_accounts`, `mcp_grants` et `mcp_calls` — le registre du connecteur MCP
    // (docs/SPEC-mcp.md §7.1, décision 627). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les trois tables sont FERMÉES à l'API — RLS
    // sans politique, aucun privilège client — ; seul le service `mcp`, sous la clé de service, les touche par ses RPC.
    | 'mcp_accounts'
    | 'mcp_grants'
    | 'mcp_calls'
    | 'profiles'
    // `0076` de `CRM-092` TRANCHE T3 BIS ajoute `sessions_sso`, ET LE TÉMOIN NE L'A PAS VUE EN SON
    // TEMPS : la tranche a été committée sans que `scripts/generate-types.sh` soit rejoué, et le
    // fichier généré comme ce témoin sont restés également périmés, donc VERTS. C'est la quatrième
    // occurrence du défaut de chaîne décrit plus haut ; T4 régénère et le témoin rougit, ce qui est
    // exactement son rôle. Le type n'ouvre rien : la table n'accorde AUCUN privilège à `anon` ni
    // à `authenticated`, seule la clé de service de l'échangeur la lit (docs/SPEC-session-sso.md §5.6).
    | 'sso_sessions'
    | 'superadmins'
    // `0087` de `CRM-098` TRANCHE T1 ajoute `couts_personnel` et `saisies_temps` — le coût d'un quart versionné par
    // date d'effet, et le temps passé en minutes (docs/SPEC-temps.md §3, décision 621). CE QUI ÉCHAPPE AU
    // GÉNÉRATEUR : `Update` expose toutes les colonnes de `saisies_temps`, quand le privilège de colonne n'ouvre que
    // `minutes` ; et `couts_personnel` n'accorde aucune mise à jour, ce que son type `Update` ne dit pas non plus.
    | 'staff_costs'
    | 'time_entries'
    // `0083` de `CRM-097` TRANCHE T1 ajoute `suggestions_ia` et `suggestions_ia_revisions` — l'assistant IA,
    // ses suggestions et leur historique (docs/SPEC-ia.md §5, décision 617). Le témoin ne les voit qu'à la
    // régénération de T2, la première tranche dont la webapp les lit. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `defauts`
    // est écrit par la base pour toute révision (décision 618) et `Insert` l'expose pourtant ; le privilège de
    // colonne le refuse au client, et le type n'en dit rien.
    | 'ai_suggestions'
    | 'ai_suggestion_revisions'
    | 'track_members'
    | 'tracks'
    | 'workflow_nodes_catalog'
    | 'workflow_steps'
    | 'workflow_step_checklist_items'
    | 'workflow_transition_required_checklist_items'
    | 'workflow_transition_required_fields'
    | 'workflow_transitions'
    | 'workflow_versions'
    | 'workflows'
    // `0075` de `CRM-092` tranche T1 ajoute `workspace_invitations`, les attentes d'un espace
    // (docs/SPEC-session-sso.md §7.2), et le témoin la voit dans le même changement.
    | 'workspace_invitations'
    // `0098` de `CRM-109` TRANCHE T1 ajoute `admission_refus` — la trace du dernier refus d'admission d'une adresse
    // attendue (docs/SPEC-refus-admission.md §3, décisions 640 et 644). CE QUI ÉCHAPPE AU GÉNÉRATEUR : aucune écriture
    // cliente (`Insert` et `Update` décrivent des gestes qu'aucun jeton de la webapp ne peut faire, seule
    // `journaliser_refus_admission` écrit, sous la clé de service) ; la lecture est réservée à l'administrateur de
    // l'espace et bornée à 90 jours ; `motif` est un texte libre pour le type, une liste fermée de trois pour la base.
    | 'admission_refusals'
    // `0100` de `CRM-067` TRANCHE T1 ajoute `card_activities` et `card_activity_participants` (docs/SPEC-activites.md §3,
    // décisions 647 à 650). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `workspace_id`, `author_id`, les dates et la pierre tombale
    // sont posés par les triggers, jamais par le client, et les privilèges de colonne l'imposent ; la date jamais
    // future et la borne de la modération sont des triggers ; un participant porte EXACTEMENT un de `contact_id` ou
    // `profile_id`, que le type laisse tous deux facultatifs.
    | 'card_activities'
    | 'card_activity_participants'
    // `0115` de `CRM-072` TRANCHE T1 ajoute `audit_log`, le journal d'audit d'un espace (docs/SPEC-audit.md §3, décisions
    // 725 et 726). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `Insert` et `Update` décrivent des gestes qu'AUCUN rôle ne peut faire
    // — ni privilège ni politique, et un déclencheur refuse même au propriétaire de modifier une entrée ; la lecture est
    // réservée aux administrateurs de l'espace ; `family`, `action` et `entity_type` sont des textes libres pour le type,
    // des listes fermées pour la base ; `entity_label` est toujours nul pour un contact.
    | 'audit_log'
    | 'workspace_members'
    | 'workspaces'
    // `0155` de `CRM-112` TRANCHE T2.a ajoute `workflow_transition_required_common_fields` (docs/SPEC-champs-communs.md §5,
    // décision 819). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `workspace_id` est posé depuis la transition (ni le client ni `Insert`
    // ne le choisissent vraiment) ; un champ archivé est refusé (`common_field_archived`) ; aucune mise à jour n'est ouverte.
    | 'workflow_transition_required_common_fields'
  >
>

// --- 2. `profiles` : colonnes, nullabilité, défauts ----------------------------------------------

type _profilesColonnes = Expect<
  Equal<
    keyof Tables<'profiles'>,
    // `email` — `CRM-069` T4, décision 773 : l'adresse vérifiée du SSO, posée par la base à chaque connexion ; aucun
    // client ne l'écrit (privilège de colonne), ce que le type d'`Update` ne dit pas.
    'avatar_url' | 'created_at' | 'email' | 'full_name' | 'id' | 'locale' | 'updated_at'
  >
>

// `full_name` est `not null` : le type ne doit pas admettre `null`, sans quoi l'interface
// afficherait des noms vides sans que rien ne l'en avertisse (docs/SCHEMA.md §1).
type _fullNameNonNul = Expect<Equal<Tables<'profiles'>['full_name'], string>>

// `avatar_url` est la seule colonne nullable de la table.
type _avatarNullable = Expect<Equal<Tables<'profiles'>['avatar_url'], string | null>>

// À l'insertion, `id` et `full_name` sont exigés ; tout ce qui a un défaut en base est
// facultatif. C'est ce qui distingue `Insert` de `Row`, et ce que la webapp exploitera.
type _insertRequis = Expect<
  Equal<
    { [K in keyof TablesInsert<'profiles'> as {} extends Pick<TablesInsert<'profiles'>, K> ? never : K]: true },
    { full_name: true; id: true }
  >
>

// À la mise à jour, aucune colonne n'est exigée.
type _updateToutFacultatif = Expect<Equal<{} extends TablesUpdate<'profiles'> ? true : false, true>>

// --- 3. `workspaces` : le JSON reste du JSON -----------------------------------------------------
// `settings` est un `jsonb` non nul, de défaut `{}` (docs/SCHEMA.md §1).

type _settingsJson = Expect<Equal<Tables<'workspaces'>['settings'], Json>>
type _inboundNullable = Expect<Equal<Tables<'workspaces'>['inbound_domain'], string | null>>

// --- 4. Limite assumée : une contrainte CHECK ne survit pas à la génération ----------------------
// docs/SPEC-types.md §7. `role` est contraint en base à ('admin', 'business_developer',
// 'viewer'), et le type généré dit `string`. Cette assertion **fige la limite** : le jour où le
// schéma passerait à un type énuméré PostgreSQL, elle échouerait, et la limite documentée devrait
// être révisée dans le même changement plutôt que de survivre à sa cause.

type _roleEstUneChaine = Expect<Equal<Tables<'workspace_members'>['role'], string>>
type _accesTrackEstUneChaine = Expect<Equal<Tables<'track_members'>['access'], string>>
type _accesChannelEstUneChaine = Expect<Equal<Tables<'channel_members'>['access'], string>>

// Corollaire, énoncé pour qu'il ne soit pas déduit à tort : le type **n'exclut pas** une valeur
// hors vocabulaire. Seule la base la refuse.
type _roleNEstPasLUnion = Expect<
  Equal<Equal<Tables<'workspace_members'>['role'], 'admin' | 'business_developer' | 'viewer'>, false>
>

// --- 5. INC-010 : les deux moitiés sont closes --------------------------------------------------
// L'assertion sur `track_members` affirmait l'absence de clé étrangère vers `tracks`, « ce qui
// fera échouer cette assertion à CRM-020, et c'est le signal voulu ». Le signal s'est produit :
// elle a **réellement échoué** à la livraison de `CRM-020`, et elle a été révisée.
// Celle de `channel_members` a échoué à son tour à la livraison de `CRM-021`, et est révisée ici.
// Les deux signaux ont fonctionné, à un chunk d'intervalle.

type _relationsTrackMembers = Expect<
  Equal<
    Database['public']['Tables']['track_members']['Relationships'][number]['foreignKeyName'],
    'track_members_track_id_fkey' | 'track_members_user_id_fkey'
  >
>

type _relationsChannelMembers = Expect<
  Equal<
    Database['public']['Tables']['channel_members']['Relationships'][number]['foreignKeyName'],
    'channel_members_channel_id_fkey' | 'channel_members_user_id_fkey'
  >
>

// --- 5 bis. `channels` : le cloisonnement est **composite**, et INC-029 est visible dans le type -
// `CRM-021`. La clé étrangère de `channels` porte sur le couple `(track_id, workspace_id)` et non
// sur `track_id` seul : c'est elle qui empêche le `workspace_id` dénormalisé de mentir à la RLS
// (docs/SPEC-channels.md §2.4). Aucune clé simple sur `track_id` ne doit apparaître ici.

type _relationsChannels = Expect<
  Equal<
    Database['public']['Tables']['channels']['Relationships'][number]['foreignKeyName'],
    // RÉVISÉ PAR `CRM-077` (décision 398) : la corbeille ajoute `deleted_by`, dont la clé étrangère
    // vers `profiles` apparaît ici comme toute autre. Le cloisonnement composite décrit ci-dessus
    // est INCHANGÉ — aucune clé simple sur `track_id` n'apparaît, et c'est ce que l'assertion garde.
    | 'channels_deleted_by_fkey'
    | 'channels_track_id_workspace_id_fkey'
    | 'channels_workflow_id_workspace_id_fkey'
    | 'channels_workspace_id_fkey'
  >
>

// INC-029 EST SOLDÉE PAR `CRM-033`, ET L'ASSERTION EST RÉVISÉE, NON SUPPRIMÉE. Elle constatait la
// colonne **nullable** et annonçait qu'elle deviendrait rouge le jour où la contrainte `NOT NULL`
// serait posée. Ce jour est venu : `docs/SCHEMA.md` §2 est enfin tenu à la lettre, la clé étrangère
// composite est visible ci-dessus, et le type le dit — troisième occurrence du mécanisme de la
// décision 51 sur ce seul fichier.
type _workflowIdObligatoire = Expect<
  Equal<Database['public']['Tables']['channels']['Row']['workflow_id'], string>
>

// INC-027 se reproduit à l'identique sur `channels` : `position` est renseignée par un trigger,
// que le générateur ignore, et le type l'exige donc à l'insertion alors que l'API l'accepte omise.
// Le constat est figé plutôt que corrigé — le fichier est **généré**, et le retoucher ferait
// échouer la garde anti-dérive de `CRM-006`.
//
// `workflow_id` rejoint la liste avec `CRM-033`, mais pour une **autre** raison, et il faut les
// distinguer : elle y figure parce que la colonne est réellement obligatoire, non parce que le
// générateur ignore un trigger. Le type dit ici la vérité du produit.
type _channelsInsertRequis = Expect<
  Equal<
    {
      [C in keyof Database['public']['Tables']['channels']['Insert'] as Record<string, never> extends
        Pick<Database['public']['Tables']['channels']['Insert'], C>
        ? never
        : C]: true
    },
    {
      name: true
      position: true
      slug: true
      track_id: true
      workflow_id: true
      workspace_id: true
    }
  >
>

// --- 5 quater. `workflows`, `workflow_steps`, `workflow_transitions`, livrées par `CRM-031` -----
// docs/SPEC-workflow-engine.md §3.2 à §3.4. Les colonnes sont figées comme celles du catalogue
// l'ont été : une migration qui en ajouterait ou en retirerait une sans régénérer les types casse
// ici, avant d'atteindre le produit.

type _workflowsColonnes = Expect<
  Equal<
    keyof Database['public']['Tables']['workflows']['Row'],
    | 'archived_at'
    | 'created_at'
    | 'derived_at'
    | 'derived_from_workflow_id'
    | 'id'
    | 'is_default'
    | 'name'
    | 'scope'
    | 'source_composition_fingerprint'
    | 'track_id'
    | 'updated_at'
    | 'workspace_id'
  >
>

type _etapesColonnes = Expect<
  Equal<
    keyof Database['public']['Tables']['workflow_steps']['Row'],
    | 'created_at'
    // `0174` de `CRM-133` (docs/SPEC-workflow-engine.md §7 sexies) ; entrée aux types par la régénération de `CRM-143` T4.
    | 'description_override'
    | 'id'
    | 'is_initial'
    | 'label_override'
    | 'node_id'
    | 'position'
    | 'probability_override'
    | 'stale_after_days'
    | 'updated_at'
    | 'workflow_id'
    | 'workspace_id'
  >
>

type _transitionsColonnes = Expect<
  Equal<
    keyof Database['public']['Tables']['workflow_transitions']['Row'],
    | 'created_at'
    | 'from_step_id'
    | 'id'
    | 'label'
    | 'require_comment'
    | 'to_step_id'
    | 'updated_at'
    | 'workflow_id'
    | 'workspace_id'
  >
>

// `scope` est un `text` avec contrainte `CHECK`, non un type énuméré : le générateur ne peut donc
// pas en faire une union. La limite est **figée**, comme elle l'est pour `role`, `color` et `kind`
// (INC-006 du §5 ter) : le client qui affiche un workflow ne tient pas la vérité de ce champ.
type _scopeEstUneChaine = Expect<
  Equal<Database['public']['Tables']['workflows']['Row']['scope'], string>
>

// Les surcharges d'une étape sont nullables, et `null` signifie « prendre la valeur du catalogue »
// — jamais zéro (docs/SPEC-workflow-engine.md §3.3).
type _surchargesNullables = Expect<
  Equal<Database['public']['Tables']['workflow_steps']['Row']['label_override'], string | null> &
    Equal<
      Database['public']['Tables']['workflow_steps']['Row']['probability_override'],
      number | null
    >
>

// INC-033 EST CORRIGÉE PAR `CRM-018` : le type expose une relation exacte à deux colonnes, là où
// l'ancien tableau ne pouvait porter aucune clé étrangère.
type _liaisonsChampsExigesColonnes = Expect<
  Equal<keyof Tables<'workflow_transition_required_fields'>, 'field_id' | 'transition_id'>
>

type _relationsLiaisonsChampsExiges = Expect<
  Equal<
    Database['public']['Tables']['workflow_transition_required_fields']['Relationships'][number]['foreignKeyName'],
    | 'workflow_transition_required_fields_field_id_fkey'
    | 'workflow_transition_required_fields_transition_id_fkey'
  >
>

// Les clés étrangères des transitions sont **composites** : c'est ce qui empêche une arête de
// sortir de son workflow (décision 73). Aucune clé simple sur `from_step_id` ou `to_step_id`.
type _relationsTransitions = Expect<
  Equal<
    Database['public']['Tables']['workflow_transitions']['Relationships'][number]['foreignKeyName'],
    | 'workflow_transitions_from_step_fkey'
    | 'workflow_transitions_to_step_fkey'
    | 'workflow_transitions_workflow_id_workspace_id_fkey'
  >
>

// INC-027, QUATRIÈME OCCURRENCE : `position` est renseignée par un trigger, que le générateur
// ignore, et le type l'exige donc à l'insertion alors que l'API l'accepte omise. Le constat est
// figé plutôt que corrigé — le fichier est **généré**.
type _etapesInsertRequis = Expect<
  Equal<
    {
      [C in keyof Database['public']['Tables']['workflow_steps']['Insert'] as Record<
        string,
        never
      > extends Pick<Database['public']['Tables']['workflow_steps']['Insert'], C>
        ? never
        : C]: true
    },
    { node_id: true; position: true; workflow_id: true; workspace_id: true }
  >
>

// --- 5 quater. `form_fields` et `form_field_rules`, livrées par `CRM-035` ------------------------
// docs/SCHEMA.md §4, docs/SPEC-form-composer.md §2.2 et §3.2.

type _champsColonnes = Expect<
  Equal<
    keyof Tables<'form_fields'>,
    | 'archived_at'
    | 'created_at'
    | 'help_text'
    | 'id'
    | 'key'
    | 'label'
    | 'options'
    | 'position'
    | 'type'
    | 'updated_at'
    | 'workflow_id'
    | 'workspace_id'
  >
>

type _reglesColonnes = Expect<
  Equal<
    keyof Tables<'form_field_rules'>,
    | 'created_at'
    | 'field_id'
    | 'step_id'
    | 'updated_at'
    | 'visibility'
    | 'workflow_id'
    | 'workspace_id'
  >
>

// --- 5 quinquies. `card_field_values`, livrée par `CRM-036` --------------------------------------
// docs/SCHEMA.md §4, docs/SPEC-form-composer.md §6.2.

type _valeursColonnes = Expect<
  Equal<
    keyof Tables<'card_field_values'>,
    | 'card_id'
    | 'created_at'
    | 'field_id'
    // `0109` de `CRM-111` TRANCHE T2.2 ajoute `placement_id` — le rattachement de la valeur (docs/SPEC-rattachements.md
    // §3.3). `NOT NULL` depuis T2.3.6, qui en fait la clé avec `field_id` et passe les écritures de la webapp au
    // rattachement ; le déclencheur de la T2.2 le pose encore pour un écrivain qui l'omet.
    | 'placement_id'
    | 'updated_at'
    | 'updated_by'
    | 'value'
    | 'workflow_id'
    | 'workspace_id'
  >
>

// `value` est NULLABLE côté type, et ce n'est pas un relâchement : PostgREST convertit un `null`
// JSON en SQL NULL et ne sait produire `'null'::jsonb` par aucune écriture, si bien qu'une colonne
// `NOT NULL` rendait un champ `money` impossible à vider (INC-054, décision 133). Le type porte
// donc exactement ce que la base tient, et un client qui écrit `null` vide bien le champ.
type _valeurNullable = Expect<Equal<Tables<'card_field_values'>['value'], Json | null>>

// `CRM-111` T2.3.6 : une valeur appartient TOUJOURS à un rattachement (docs/SPEC-rattachements.md §3.3).
type _valeurDuRattachement = Expect<Equal<Tables<'card_field_values'>['placement_id'], string>>

// `CRM-111` T4.1 : une ligne de `temps_valorise` dit si la saisie est PARTAGÉE entre plusieurs channels rattachés
// lisibles — c'est ce qui permet à un total de ne la compter qu'une fois (`uneFoisChacune`, `rapport-temps.ts`).
type _tempsValorisePorteLePartage = Expect<
  Equal<Database['public']['Functions']['valued_time']['Returns'][number]['shared'], boolean>
>
// `CRM-111` T5.1 : une ligne de `card_profitability` dit si l'affaire est partagée entre plusieurs rattachements — un
// total ne compte alors ses sommes qu'une fois (`construireRapport`, `crm_profitability_report`).
type _rentabilitePorteLePartage = Expect<
  Equal<Database['public']['Functions']['card_profitability']['Returns'][number]['shared'], boolean>
>
// `CRM-161` T3.c : la liste des organisations lit plusieurs espaces et dit l'espace de chaque ligne ; `p_workspace_id`,
// gardé pour la webapp d'avant et le connecteur, devient facultatif (docs/SPEC-espace-courant.md §16.8.1).
type _organisationsPlusieursEspaces = Expect<
  Equal<Database['public']['Functions']['organization_list']['Args']['p_workspace_ids'], string[] | undefined>
>
type _organisationsUnEspaceFacultatif = Expect<
  Equal<Database['public']['Functions']['organization_list']['Args']['p_workspace_id'], string | undefined>
>
type _organisationPorteSonEspace = Expect<
  Equal<Database['public']['Functions']['organization_list']['Returns'][number]['workspace_id'], string>
>
// `CRM-161` T3.c : une ligne de `temps_valorise` dit l'espace de sa saisie — la provenance et le filtre « Espace » de
// Temps ▸ Rapport (§16.8.2).
type _tempsValorisePorteSonEspace = Expect<
  Equal<Database['public']['Functions']['valued_time']['Returns'][number]['workspace_id'], string>
>

// Les deux clés étrangères COMPOSITES sont visibles dans les types : c'est ce qui rend structurelle
// la garantie « une valeur ne répond pas à la question d'un autre workflow » (§6.3, décision 124).
// RÉVISÉ PAR `CRM-111` T2.3.6 (décision 51) : la charnière passe par le RATTACHEMENT, `(placement_id, workflow_id) →
// card_placements` (docs/SPEC-rattachements.md §3.3). Les relations sont retrouvées par leur NOM, non par leur rang : le
// générateur les range par ordre alphabétique, et un rang figé dépendrait du nom des autres.
type _relationValeur<Nom extends string> = Extract<
  Database['public']['Tables']['card_field_values']['Relationships'][number],
  { foreignKeyName: Nom }
>
type _relationsValeurs = Expect<
  Equal<_relationValeur<'card_field_values_placement_workflow_fk'>['columns'], ['placement_id', 'workflow_id']>
>
type _relationsValeursChamp = Expect<
  Equal<_relationValeur<'card_field_values_field_id_workflow_id_fkey'>['columns'], ['field_id', 'workflow_id']>
>

// `type` et `visibility` sont des `text` avec contrainte `CHECK`, non des types énumérés : le
// générateur ne peut pas en faire des unions. La limite est **figée**, comme pour `role`, `color`,
// `kind` et `scope`. Un client qui rend un formulaire ne tient pas la vérité de ces champs depuis
// le type : elle est dans `docs/SPEC-form-composer.md` §2.3 et §3.1.
type _typeChampEstUneChaine = Expect<
  Equal<Database['public']['Tables']['form_fields']['Row']['type'], string>
>
type _visibiliteEstUneChaine = Expect<
  Equal<Database['public']['Tables']['form_field_rules']['Row']['visibility'], string>
>

// `options` est un `jsonb` : le générateur en fait `Json`, qui est une union récursive. Le type ne
// dit donc **rien** de la présence de `choices` ni de `currency`, que les contraintes de la base
// exigent pourtant (décision 94). Constat figé : la vérité est côté base, pas côté type.
type _optionsEstDuJson = Expect<
  Equal<Database['public']['Tables']['form_fields']['Row']['options'], Json>
>

// Les clés étrangères des règles sont **composites** : c'est ce qui rend impossible une règle
// croisant deux workflows (décision 95). Aucune clé simple sur `field_id` ni sur `step_id`.
type _relationsRegles = Expect<
  Equal<
    Database['public']['Tables']['form_field_rules']['Relationships'][number]['foreignKeyName'],
    | 'form_field_rules_field_id_workflow_id_fkey'
    | 'form_field_rules_step_id_workflow_id_fkey'
    | 'form_field_rules_workflow_id_workspace_id_fkey'
  >
>

// INC-027, CINQUIÈME OCCURRENCE : `position` est renseignée par un trigger, que le générateur
// ignore, et le type l'exige donc à l'insertion alors que l'API l'accepte omise.
type _champsInsertRequis = Expect<
  Equal<
    {
      [C in keyof Database['public']['Tables']['form_fields']['Insert'] as Record<
        string,
        never
      > extends Pick<Database['public']['Tables']['form_fields']['Insert'], C>
        ? never
        : C]: true
    },
    { key: true; label: true; position: true; type: true; workflow_id: true; workspace_id: true }
  >
>

// --- 5 ter. `workflow_nodes_catalog`, livrée par `CRM-030` ---------------------------------------
// docs/SCHEMA.md §3, docs/SPEC-workflow-engine.md §2.2.

type _catalogueColonnes = Expect<
  Equal<
    keyof Tables<'workflow_nodes_catalog'>,
    | 'archived_at'
    | 'color'
    | 'created_at'
    | 'default_probability'
    | 'default_stale_after_days'
    // `0174` de `CRM-133` (docs/SPEC-workflow-engine.md §7 sexies) ; entrée aux types par la régénération de `CRM-143` T4.
    | 'description'
    | 'id'
    | 'key'
    | 'kind'
    | 'label'
    | 'position'
    | 'updated_at'
    | 'workspace_id'
  >
>

// Les deux valeurs par défaut sont **nullables** dans le type parce qu'elles le sont en base, et
// c'est voulu : `0` n'est pas `NULL`. « Perdu à coup sûr » et « aucune signification
// prévisionnelle » sont deux états différents (docs/SPEC-workflow-engine.md §2.5).
type _probabiliteNullable = Expect<
  Equal<Tables<'workflow_nodes_catalog'>['default_probability'], number | null>
>
type _seuilNullable = Expect<
  Equal<Tables<'workflow_nodes_catalog'>['default_stale_after_days'], number | null>
>

// `kind` et `color` restent des `string` : ce sont des colonnes `text` avec contrainte `CHECK`, que
// le générateur ne lit pas. Même limite que `tracks.color` et `workspace_members.role`, figée par
// une assertion plutôt que déplorée dans un commentaire (INC-020, `CRM-006`).
type _kindEstUneChaine = Expect<Equal<Tables<'workflow_nodes_catalog'>['kind'], string>>
type _couleurCatalogueEstUneChaine = Expect<
  Equal<Tables<'workflow_nodes_catalog'>['color'], string>
>

// Le catalogue ne porte qu'une seule clé étrangère : son workspace. Il n'a pas de parent
// intermédiaire, ce qui est précisément pourquoi sa dénormalisation ne peut pas mentir, à la
// différence de `channels` (docs/SPEC-workflow-engine.md §2.2).
type _relationsCatalogue = Expect<
  Equal<
    Database['public']['Tables']['workflow_nodes_catalog']['Relationships'][number]['foreignKeyName'],
    'workflow_nodes_catalog_workspace_id_fkey'
  >
>

// INC-027 se reproduit une troisième fois : `position` est renseignée par un trigger, que le
// générateur ignore, et le type l'exige donc à l'insertion alors que l'API l'accepte omise —
// mesuré ligne m du §2.8. Le constat est figé plutôt que corrigé : le fichier est **généré**.
type _catalogueInsertRequis = Expect<
  Equal<
    {
      [K in keyof TablesInsert<'workflow_nodes_catalog'> as {} extends Pick<
        TablesInsert<'workflow_nodes_catalog'>,
        K
      >
        ? never
        : K]: true
    },
    { key: true; label: true; position: true; workspace_id: true }
  >
>

// `workspace_members` porte au contraire ses deux clés étrangères.
type _relationsWorkspaceMembers = Expect<
  Equal<
    Database['public']['Tables']['workspace_members']['Relationships'][number]['foreignKeyName'],
    'workspace_members_user_id_fkey' | 'workspace_members_workspace_id_fkey'
  >
>

// --- 5 bis. `tracks`, livrée par `CRM-020` -------------------------------------------------------
// docs/SCHEMA.md §2, docs/SPEC-tracks.md §2.1.

type _tracksColonnes = Expect<
  Equal<
    keyof Tables<'tracks'>,
    // RÉVISÉ PAR `CRM-077` (décision 398) : `deleted_at` et `deleted_by` s'ajoutent, et
    // `docs/SPEC-tracks.md` §2.1 les porte dans le même changement. La règle prouvée est
    // inchangée : le type liste EXACTEMENT les colonnes de la spécification.
    | 'archived_at'
    | 'color'
    | 'deleted_at'
    | 'deleted_by'
    | 'created_at'
    | 'description'
    | 'icon'
    | 'id'
    | 'name'
    | 'position'
    | 'slug'
    | 'updated_at'
    | 'workspace_id'
  >
>

// `archived_at` nul signifie « actif » : c'est la seule colonne de la table dont la nullabilité
// porte une règle métier (docs/SPEC-tracks.md §4).
type _archivedAtNullable = Expect<Equal<Tables<'tracks'>['archived_at'], string | null>>

// `color` et `icon` sont des `string`, pas des unions. Les contraintes `CHECK` de la migration
// ne remontent pas dans les types : docs/SPEC-types.md pose que le générateur décrit le
// **stockage**, jamais la règle. Croire le type, ici, reviendrait à croire qu'une valeur
// inattendue est impossible — ce que `webapp/src/app/presentation-tracks.ts` traite par un repli.
type _colorEstUneChaine = Expect<Equal<Tables<'tracks'>['color'], string>>
type _iconEstUneChaine = Expect<Equal<Tables<'tracks'>['icon'], string>>

// LIMITE FIGÉE PAR UNE ASSERTION (docs/JOURNAL.md décision 51).
//
// `position` est **exigée à l'insertion** par le type généré, alors que le trigger
// `app.tracks_attribuer_position` la rend facultative : le générateur ne lit que le défaut de
// colonne, et un trigger lui est invisible. Le type est donc plus strict que le produit.
//
// L'écart est constaté ici plutôt que corrigé à la main : `webapp/src/lib/database.types.ts` est
// un fichier **généré**, et le retoucher ferait échouer la garde anti-dérive de `CRM-006`.
// Conséquence pratique : un client TypeScript devra fournir `position`, ou passer par un cast.
// Consigné en docs/INCONSISTENCY_REPORT.md, INC-027.
type _tracksInsertRequis = Expect<
  Equal<
    { [K in keyof TablesInsert<'tracks'> as {} extends Pick<TablesInsert<'tracks'>, K> ? never : K]: true },
    { name: true; position: true; slug: true; workspace_id: true }
  >
>

// --- 6. La vue et la fonction de `CRM-032` -------------------------------------------------------
// RÉVISÉ PAR `CRM-032` (mécanisme de la décision 51). Ces deux assertions disaient « aucune vue,
// aucune fonction appelable en RPC », et c'était exact jusqu'ici : les fonctions du produit vivent
// dans le schéma `app`, que PostgREST n'expose pas (docs/SPEC-types.md §3).
//
// `CRM-032` livre les deux premiers objets appelables de `public` : la RPC de copie et la vue de
// divergence (docs/SPEC-workflow-engine.md §4.2, §4.6). Les assertions sont donc **resserrées sur
// ce qui est livré**, et non supprimées : une vue ou une fonction de plus les rendrait rouges.

type _laSeuleVue = Expect<Equal<keyof Database['public']['Views'], 'workflow_derivations'>>

type _vueDerivationColonnes = Expect<
  Equal<
    keyof Database['public']['Views']['workflow_derivations']['Row'],
    | 'current_source_composition_fingerprint'
    | 'derived_at'
    | 'name'
    | 'source_archived_at'
    | 'source_composition_fingerprint'
    | 'source_modified_at'
    | 'source_modified_since_copy'
    | 'source_name'
    | 'source_workflow_id'
    | 'track_id'
    | 'workflow_id'
    | 'workspace_id'
  >
>

// RÉVISÉ UNE SECONDE FOIS PAR `CRM-034` (mécanisme de la décision 51, et l'assertion avait bien
// annoncé le moment : « une fonction de plus les rendrait rouges »). `move_card` est la deuxième
// fonction appelable de `public` (docs/SPEC-workflow-engine.md §5.2).
//
// RÉVISÉ UNE TROISIÈME FOIS PAR `CRM-045`, puis une quatrième par `CRM-019` : l'annonce s'est
// encore vérifiée. `change_channel_workflow` est la quatrième fonction appelable.
//
// RÉVISÉ UNE CINQUIÈME FOIS PAR `CRM-052`, et l'annonce « une cinquième la rendra rouge à son
// tour » s'est vérifiée telle quelle — septième occurrence du mécanisme de la décision 51. Les
// TROIS fonctions ajoutées vivent dans `public` parce que PostgREST n'expose que ce schéma
// (docs/SPEC-mail-subsystem.md §13.3) ; deux d'entre elles sont pourtant **inaccessibles au
// client**, leur exécution étant réservée à `service_role`. Le type les voit, la base les refuse :
// c'est la différence entre ce qui est déclaré et ce qui est consenti, et elle est mesurée par
// `e2e/api/comptes-entrants.spec.ts`.
//
// RÉVISÉ UNE SEPTIÈME FOIS PAR `CRM-055`, qui livre les deux fonctions de classement — dont une
// seule est appelable par le client, l'autre étant un constat de la relève.
//
// RÉVISÉ UNE SIXIÈME FOIS PAR `CRM-053`, qui livre les trois fonctions jumelles des sortantes.
// Même remarque : deux d'entre elles sont **inaccessibles au client**, leur exécution étant
// réservée à `service_role`.
//
// RÉVISÉ UNE HUITIÈME FOIS PAR `CRM-057` — ET LA RÉVISION EN RATTRAPE UNE AUTRE, OMISE. `CRM-056`
// avait livré `entity_folder_path` et `mail_folder_map_reparent` **sans régénérer les types**
// versionnés : cette assertion serait donc devenue rouge dès la régénération suivante, exactement
// comme elle est faite pour le faire. Elle a joué, avec un chunk de retard, et le retard est nommé
// plutôt que corrigé en silence — `scripts/verify-types.sh` mesure cet écart, mais il n'appartient
// pas au harnais global de `CRM-008`, qui ne l'exécute pas.
//
// `CRM-057` ajoute `inbox_tree`, **appelable par le client** — contrairement aux deux
// précédentes, réservées à `service_role`. C'est la première fonction de messagerie qu'un écran
// appelle vraiment.
// RÉVISÉ UNE NEUVIÈME FOIS PAR `CRM-058`, qui livre quatre fonctions d'envoi. UNE SEULE est
// appelable par le client — `queue_outbound_email` : les trois autres sont le fait du worker et
// réservées à `service_role`. Le type les voit, la base les refuse.
// RÉVISÉ UNE DIXIÈME FOIS PAR `CRM-059`, qui livre trois fonctions de résilience. Une seule est
// appelable par le client — `mailbox_status`, qui montre l'état RÉEL ; les deux autres sont le
// fait du worker.
//
// RÉVISÉ UNE ONZIÈME FOIS LE 2026-08-14, ET LE RETARD EST DE NOUVEAU NOMMÉ PLUTÔT QUE TU. La
// reprise d'INC-072 (`CRM-043`, décision 376) avait besoin de `card_comments.deleted_by` dans les
// types versionnés : la migration `0035` l'a créée sans les régénérer, et le compilateur refusait
// la colonne dans le `select` du fil. MESURÉ AVANT TOUTE MODIFICATION — `npm run types:check` est
// rouge **sur la ligne de base**, et l'écart porte sur QUATRE sources, dont trois étrangères à
// cette unité : `mail_messages.filed_at`, la colonne `attempts` du retour de `claim_outbound_emails`, et
// les deux fonctions ci-dessous. Régénérer est le seul geste honnête sur un fichier ENGENDRÉ — le
// corriger à la main pour la seule colonne due l'aurait laissé dans un état qu'aucun générateur ne
// produit —, et cette assertion a joué exactement comme elle est faite pour le faire.
//
// Les deux nouvelles sont le fait du RANGEMENT, et **aucune n'est appelable par le client** :
// `messages_to_file` et `mark_message_filed` sont réservées au worker `mail-sync`, comme
// `folders_to_rename`. Le type les voit, la base les refuse — c'est la limite que ce bloc
// répète depuis la première révision. Le nom du type suit le compte : vingt-six.
//
// RÉVISÉ UNE DOUZIÈME FOIS PAR `CRM-076`, sixième tranche (décision 390). L'assertion est devenue
// rouge parce que la RÈGLE a changé : la migration `0036` ajoute `preview_requirement`, et
// c'est la SECONDE fonction de ce fichier réellement appelable par un écran sans être réservée au
// worker. Elle est ajoutée, non contournée, et une propriété la distingue des vingt-six autres :
// elle est `SECURITY INVOKER`, si bien que le nombre qu'elle rend est borné par la RLS de son
// appelant (docs/SPEC-workflow-engine.md §7 bis.13.2). Vingt-six devient vingt-sept.
//
// RÉVISÉ UNE TREIZIÈME FOIS PAR `CRM-078`, première tranche. La règle a changé de nouveau : la
// migration `0039` ajoute `publish_workflow_version`, TROISIÈME fonction de ce fichier réellement
// appelable par un écran sans être réservée au worker — même si l'écran, lui, ne viendra qu'à la
// cinquième tranche. Elle est `SECURITY DEFINER` et vérifie donc le rôle elle-même, à la
// différence de `preview_requirement`. Vingt-sept devient vingt-huit.
//
// RÉVISÉ UNE QUATORZIÈME FOIS PAR `CRM-078`, deuxième tranche. La règle a changé de nouveau : la
// migration `0040` ajoute `compare_workflow_versions`, QUATRIÈME fonction de ce fichier appelable
// par un écran sans être réservée au worker. Elle est `SECURITY INVOKER` comme
// `preview_requirement`, et c'est un choix documenté : la politique de lecture de
// `workflow_versions` est déjà la règle d'autorisation exacte du geste
// (docs/SPEC-workflow-engine.md §7 ter.11.3). Vingt-huit devient vingt-neuf.
//
// RÉVISÉ UNE QUINZIÈME FOIS PAR `CRM-078`, troisième tranche. La règle a changé de nouveau : la
// migration `0041` ajoute `plan_card_remapping`, CINQUIÈME fonction de ce fichier appelable par un
// écran sans être réservée au worker. Elle est `SECURITY INVOKER` comme les deux précédentes, et
// pour une raison qui lui est propre : son résultat n'est EXHAUSTIF que sous un administrateur,
// qu'un droit fin ne restreint jamais, et c'est sa vérification 3 — non un emprunt de privilèges —
// qui l'assure (docs/SPEC-workflow-engine.md §7 ter.12.4). Vingt-neuf devient trente.
//
// RÉVISÉ UNE SEIZIÈME FOIS PAR `CRM-078`, quatrième tranche. La règle a changé de nouveau : la
// migration `0042` ajoute `restore_workflow_version`, qui APPLIQUE le plan des trois précédentes.
// Elle rompt avec elles sur un point, et le motif est mesuré : elle est `SECURITY DEFINER`, parce
// que déplacer une affaire exige l'`UPDATE` sur `cards.current_step_id`, qu'aucun `authenticated`
// ne détient — le privilège de colonne de `CRM-034` (docs/SPEC-workflow-engine.md §7 ter.13.6).
// Elle rejoint donc la famille de `move_card` et de `change_channel_workflow`, non celle des
// lectures. Trente devient trente et un.
//
// RÉVISÉ UNE DIX-SEPTIÈME FOIS PAR `CRM-032`, dernière tranche. La règle a changé de nouveau : la
// migration `0043` ajoute `compare_workflow_with_source`, SIXIÈME fonction de ce fichier appelable
// par un écran sans être réservée au worker. Elle est `SECURITY INVOKER` pour le motif déjà écrit
// pour `compare_workflow_versions` — la politique de lecture de `workflows` est déjà la règle
// d'autorisation exacte du geste (docs/SPEC-workflow-engine.md §4 ter.4) — et elle est `STABLE` :
// le §4.1 interdit toute réapplication automatique. Trente et un devient trente-deux.
// RÉVISÉ UNE DIX-HUITIÈME FOIS PAR `CRM-081`, tranche 1. La règle a changé de nouveau : la
// migration `0044` ajoute `snooze_card` et `wake_card`, DEUX fonctions appelables par un écran.
// Elles sont `SECURITY DEFINER` et rejoignent la famille de `move_card` : elles écrivent
// `cards.snoozed_until`, que `CRM-081` vient de fermer à `authenticated` — une fonction qui ne
// prêterait pas ses privilèges ne pourrait plus rien écrire (docs/SPEC-cards.md §16.3, §16.7).
// Trente-deux devient trente-quatre.
// RÉVISÉ UNE DIX-NEUVIÈME FOIS PAR `CRM-081`, tranche 2 e. La règle n'a pas changé : la migration
// `0048` de la tranche 2 c ajoute `snooze_thread` et `wake_thread`, DEUX fonctions appelables par un
// écran, et le contrat de types n'avait pas été régénéré dans ce changement — le témoin figé n'a
// donc pas menti, il n'a simplement pas été relu. La tranche 2 e, PREMIÈRE à les appeler depuis un
// écran (docs/SPEC-cards.md §16.15.6), le régénère. Elles sont `SECURITY DEFINER` et rejoignent la
// famille de `snooze_card` pour le motif du §16.14.4 : `mail_thread_snoozes` n'accorde AUCUNE
// écriture à `authenticated` (mesure J du §16.15.1, `42501` sur un `POST` direct), donc une fonction
// qui ne prêterait pas ses privilèges ne pourrait rien écrire.
// Trente-quatre devient TRENTE-SIX.
//
// `0052` de `CRM-086` tranche 6a ajoute `is_actual_writable`, et **ce n'est pas une RPC** : c'est une
// COLONNE CALCULÉE au sens de PostgREST (`docs/SCHEMA.md` §9 bis.8). Elle paraît néanmoins ici,
// parce que le générateur range toute fonction de la schéma exposé sous `Functions` sans distinguer
// les deux usages — et c'est tant mieux : le témoin figé est ainsi ce qui a signalé la dérive.
// **Aucun appelant ne doit l'invoquer par `client.rpc`** ; elle se demande dans un `select`, comme
// `COLONNES_LIGNE_A_SAISIR` le fait. La distinction ne vit pas dans le type, elle vit dans le
// commentaire du module et dans la migration.
// Trente-six devient TRENTE-SEPT.
//
// `0053` de `CRM-062` tranche 1 ajoute `stale_cards`, et LE TÉMOIN NE L'A PAS VU EN SON TEMPS —
// c'est le fait le plus utile de cette révision. La migration a été livrée le 2026-08-24 sans que
// `scripts/generate-types.sh` soit rejoué : le fichier généré ignorait la fonction, ce témoin
// comparait donc deux états également périmés, et il est resté VERT. Il n'a rougi qu'à la
// régénération, faite par la tranche 3c parce que son écran appelle `client.rpc('stale_cards')` —
// appel que TypeScript refusait sur des types qui ne connaissaient pas la fonction.
//
// LA LEÇON EST DANS LA CHAÎNE, PAS DANS LE TÉMOIN : un témoin figé ne mesure une dérive que si la
// source qu'il observe est elle-même à jour. Une migration qui ajoute une fonction au schéma exposé
// régénère les types DANS LE MÊME CHANGEMENT, faute de quoi le garde-fou dort avec elle.
// Trente-sept devient TRENTE-HUIT.
//
// `0056` et `0057` de `CRM-063` tranche 2 ajoutent `render_email_template` et
// `mail_template_variables`, et LE TÉMOIN NE LES A PAS VUES NON PLUS EN LEUR TEMPS : la 2a a livré
// sa fonction sans régénérer, et c'est la 2b — dont l'écran appelle les deux par `client.rpc` —
// qui a rejoué le générateur. Le défaut est le MÊME que celui de `stale_cards` décrit ci-dessus,
// et sa répétition dit que la leçon vaut pour la chaîne et non pour un cas : une migration qui
// ajoute une fonction au schéma exposé régénère les types dans le même changement.
// Trente-huit devient QUARANTE.
//
// `0060` de la sous-tranche 4b ajoute `arm_follow_up_sequence` et `stop_follow_up_sequence`,
// et `0062` de la 4c ajoute `reorder_sequence_steps`. LES DEUX PREMIÈRES N'ONT PAS ÉTÉ VUES
// EN LEUR TEMPS, pour la cause désormais habituelle : 4b ne livrait aucun écran. La 4c régénère,
// et les trois entrent ensemble. Quarante devient QUARANTE-TROIS.
//
// `0066` de `CRM-064` sous-tranche 3b ajoute `mentionable_people`, ET LE TÉMOIN L'A VUE DANS LE MÊME
// CHANGEMENT — pour la troisième fois consécutive depuis que la leçon ci-dessus a été tirée. La
// migration et la régénération des types sont dans le même commit, parce que l'écran qui appelle
// `client.rpc('mentionable_people')` est livré par la même sous-tranche : la chaîne tient quand la
// fonction naît AVEC son appelant. Quarante-trois devient QUARANTE-QUATRE.
// `0067` de `CRM-064` TRANCHE 4 ajoute `set_notification_preference`, et le témoin la voit
// dans le même changement, pour la QUATRIÈME fois consécutive. Elle est le seul chemin d'écriture
// d'une préférence, et la mesure l'a décidé plutôt que le goût : l'upsert PostgREST est refusé par
// `403 / 42501` dès que les colonnes sont figées par un privilège de colonne (§46.3, M10).
// Quarante-quatre devient QUARANTE-CINQ.
//
// `0068` de `CRM-065` TRANCHE 1 ajoute `global_search`, et le témoin la voit dans le même
// changement, pour la CINQUIÈME fois consécutive — cette fois SANS que la tranche livre le moindre
// écran. C'est ce que les cinq entrées ci-dessus réclamaient : la régénération ne suit plus
// l'arrivée d'un appelant, elle suit l'arrivée de la FONCTION. La palette qui l'appellera est la
// tranche 2, et elle trouvera son type déjà là. Quarante-cinq devient QUARANTE-SIX.
//
// `0070` de `CRM-055` TRANCHE 2 ajoute `unclassify_message`, et le témoin la voit dans le même
// changement, pour la SIXIÈME fois consécutive. Elle est l'exact inverse de `classify_message`,
// déclarée quelques lignes plus bas depuis `CRM-055` : les deux gestes d'un même couple sont
// désormais tous deux dans le contrat de types. Quarante-six devient QUARANTE-SEPT.
//
// `0071` de `CRM-083` TRANCHE 3 ajoute `is_writable`, et le témoin la voit dans le même
// changement, pour la SEPTIÈME fois consécutive. **Ce n'est pas une RPC** : c'est la seconde
// COLONNE CALCULÉE du dépôt, jumelle de `is_actual_writable` déclarée quelques lignes plus haut, et
// `supabase gen types` les range toutes deux ici — une fonction dont l'unique argument est le type
// composite d'une table reste une fonction pour le générateur. Sa présence dans cette liste ne dit
// donc PAS qu'un `client.rpc('is_writable')` existe : elle se demande dans un `select`
// (`docs/SCHEMA.md` §9 bis.8 bis). Quarante-sept devient QUARANTE-HUIT.
// `0073` de `CRM-066` TRANCHE 2 a ajoute `conversion_funnel`, et le témoin la voit dans le même
// changement, pour la HUITIÈME fois consécutive. Comme `global_search` avant elle, elle arrive
// SANS écran : la régénération suit l'arrivée de la FONCTION, jamais celle de son appelant.
// `webapp/src/lib/analytique.ts` l'appelle bien dès cette tranche, mais l'écran `/pilotage` est la
// tranche 3 et trouvera son type déjà là. Quarante-huit devient QUARANTE-NEUF.
// `0075` de `CRM-092` TRANCHE T1 ajoute `ouvrir_session_sso`, et le témoin la voit dans le même
// changement, pour la NEUVIÈME fois consécutive. **Le type n'est pas une permission** : la fonction
// n'est exécutable que par la clé de service, que la webapp ne détient jamais ; un
// `client.rpc('open_sso_session')` de la webapp compile, et le serveur le refuse en `42501`
// (docs/SPEC-session-sso.md §6.2). Quarante-neuf devient CINQUANTE.
// `0076` de `CRM-092` TRANCHE T3 BIS ajoute les quatre fonctions de la session serveur —
// `ouvrir_session_serveur`, `lire_session_serveur`, `renouveler_session_serveur`,
// `fermer_session_serveur` —, que le témoin n'a vues qu'à la régénération de T4 (même défaut de
// chaîne que `sessions_sso`). Même limite que `ouvrir_session_sso` : elles ne sont exécutables que
// par `service_role`, et le type ne dit rien de ce refus (docs/SPEC-session-sso.md §5.6).
// Cinquante devient CINQUANTE-QUATRE.
// `0079` de `CRM-092` TRANCHE T8 ajoute `my_workspace_role` — la seule fonction de la tranche que la
// webapp appelle, par `webapp/src/lib/roles.ts` : elle rend le rôle que la base applique à l'appelant,
// règle du domaine sur `admin` comprise (docs/SPEC-session-sso.md §6.1 bis, décision 597). Les trois
// fonctions de session y gagnent `p_admin_lelabs`, facultatif. Cinquante-quatre devient
// CINQUANTE-CINQ.
// `0080` de `CRM-094` TRANCHE T1 ajoute `create_starter_workflow` — le geste du guide de démarrage qui
// pose le cycle commercial d'un espace neuf (docs/SPEC-workflow-engine.md §7 quater, décision 606).
// Cinquante-cinq devient CINQUANTE-SIX.
// `0081` de `CRM-095` TRANCHE T1 ajoute `create_card` — le geste du board qui crée une affaire à
// l'étape INITIALE du workflow de son channel, avec le seul titre (docs/SPEC-cards.md §18.2, décision
// 609). SECURITY INVOKER : le type ne dit rien du refus de la lectrice, que `cards_insertion` rend en
// `42501`. Cinquante-six devient CINQUANTE-SEPT.
// `0084` de `CRM-097` TRANCHE T2 ajoute `accepter_suggestion_ia` — le geste qui crée le workflow entier d'une
// suggestion acceptée (docs/SPEC-ia.md §12.3, décision 618). SECURITY DEFINER : ses sept refus, dont
// « introuvable » en `PT404`, ne se lisent pas dans le type. Cinquante-sept devient CINQUANTE-HUIT.
// `0086` de `CRM-097` TRANCHE T3 ajoute `proposition_du_workflow` et `workflow_occupancy` — la composition
// vivante d'un workflow au format d'une proposition, et le nombre d'affaires de chacune de ses étapes, que l'écran
// et la fonction `ai` lisent avant de suggérer une modification (docs/SPEC-ia.md §13.2, décision 620). SECURITY
// INVOKER : un workflow invisible à l'appelant rend `null` et une occupation `{}`, ce que le type ne dit pas.
// Cinquante-huit devient SOIXANTE.
// `0087` de `CRM-098` TRANCHE T1 ajoute `temps_valorise` — le temps et son coût sur une période, par personne × cible
// × devise (docs/SPEC-temps.md §6.2, décision 621). SECURITY INVOKER : un montant que l'appelant ne lit pas est `null`,
// comme celui d'une saisie sans version, ce que le type ne distingue pas. Soixante devient SOIXANTE ET UNE.
// `0089` de `CRM-101` TRANCHE T1 ajoute `is_superadmin` et les quatorze fonctions `plateforme_*` — la gestion des
// espaces, des appartenances, des attentes et des superadministrateurs (docs/SPEC-plateforme.md §6, décision 627).
// SECURITY DEFINER, gardées par `app.require_superadmin()` : chacune compile pour tout jeton de la webapp, et le serveur
// la refuse en `42501 reserve_aux_superadministrateurs` à qui n'est pas superadministrateur, ce que le type ne dit pas.
// Les deux fonctions de session serveur y gagnent `p_superadmins_initiaux`, facultatif. Soixante et une devient
// SOIXANTE-SEIZE.
// `0090` de `CRM-102` TRANCHE T1 ajoute les quatre fonctions `mcp_*` du connecteur (docs/SPEC-mcp.md §6.3, §7.3, décision
// 627). CE QUE LE TYPE NE DIT PAS : `mcp_is_allowed` est la seule qu'un jeton de la webapp puisse appeler ; les trois
// autres compilent mais sont refusées en `42501` à tout rôle sauf `service_role`. Soixante-seize devient QUATRE-VINGTS.
// `0091` de `CRM-093` TRANCHE T1 n'ajoute AUCUN nom : ses deux colonnes calculées sont des surcharges de
// `is_writable`, déjà comptée. `0092` ajoute `is_administrable` et `is_editable`, les capacités de
// l'espace (docs/SPEC-droits-interface.md §2.2, décision 628). SECURITY INVOKER : une colonne CALCULÉE que PostgREST
// rend avec la ligne de `workspaces`, jamais une RPC qu'un écran appellerait. Quatre-vingts devient QUATRE-VINGT-DEUX.
// `0093` de `CRM-101` TRANCHE T6 ajoute `platform_list_users` — la liste des utilisateurs de la plateforme, leurs
// espaces, leur drapeau et leur dernière activité au connecteur (docs/SPEC-plateforme.md §6.5, décision 627, A6).
// SECURITY DEFINER, gardée comme les autres `plateforme_*` : le type ne dit pas le refus `42501` à qui n'est pas
// superadministrateur. Quatre-vingt-deux devient QUATRE-VINGT-TROIS.
// `0094` de `CRM-103` TRANCHE T1 ajoute les quatre fonctions d'administration du connecteur — `mcp_list_accounts`,
// `mcp_account`, `mcp_set_grants` et `mcp_list_calls` (docs/SPEC-mcp.md §8.2, décision 627, A5 et D9). SECURITY
// DEFINER, gardées par le drapeau : le type ne dit pas le refus `42501` à qui n'est pas superadministrateur, ni les refus
// `profil_introuvable`, `droit_invalide` et `issue_invalide`. Quatre-vingt-trois devient QUATRE-VINGT-SEPT.
// `0095` de `CRM-108` TRANCHE T2 ajoute `is_writable` — une colonne CALCULÉE de `card_revenues`, que l'onglet
// « À saisir » lit avec la ligne — et `card_profitability` (docs/SPEC-recettes.md §5, §6.4, décision 632). SECURITY
// INVOKER : le type ne dit pas le refus `42501 rentabilite_reservee` à qui n'administre aucun espace. Quatre-vingt-sept
// devient QUATRE-VINGT-NEUF.
// `0096` de `CRM-070` TRANCHE T1 ajoute `effective_member_access` — les droits posés et l'accès effectif d'un membre, par
// track et par channel (docs/SPEC-membres.md §3.3, décision 635). SECURITY DEFINER, gardée par l'administration de
// l'espace : le type ne dit pas le refus `42501 reserve_aux_administrateurs`. Quatre-vingt-neuf devient QUATRE-VINGT-DIX.
// `0097` de `CRM-070` TRANCHE T3 ajoute `inscrire_attente` — inscrire ou remplacer une attente en une transaction
// (docs/SPEC-membres.md §3.2, §5 point 3). SECURITY INVOKER : le type ne dit ni le refus `42501
// reserve_aux_administrateurs`, ni `adresse_invalide` et `role_invalide` (`22023`), ni que le rôle rendu est `null` pour
// une inscription neuve. Quatre-vingt-dix devient QUATRE-VINGT-ONZE.
// `0098` de `CRM-109` TRANCHE T1 ajoute `journaliser_refus_admission` (docs/SPEC-refus-admission.md §3). Exécutable par
// `service_role` SEUL : le type la montre à la webapp, qui ne peut pas l'appeler (`42501`) ; seul l'échangeur de
// session l'appelle, sous la clé de service. Quatre-vingt-onze devient QUATRE-VINGT-DOUZE.
// `0105` de `CRM-057` TRANCHE 2 ajoute `mark_messages_read`, `mark_message_unread` et `is_read` (docs/SPEC-mail-subsystem.md
// §18 bis.3). `is_read` est une colonne CALCULÉE de `mail_messages` à paramètre anonyme : le générateur la range aussi
// dans la ligne (`is_read: boolean | null`), ce qui type la liste sans conversion, et lui prête une signature RPC
// d'erreur que personne n'appelle. Le type ne dit ni `too_many_messages` (`22023`) ni que les messages invisibles sont
// ignorés sans erreur. Quatre-vingt-douze devient QUATRE-VINGT-QUINZE.
// `0106` de `CRM-058` TRANCHE 2 ajoute `abandoned_outbound_uploads` — les pièces à envoyer jamais mises en file, que la
// veille de `mail-sync` efface par l'API de stockage (docs/SPEC-mail-subsystem.md §19 bis.2 point 8). Exécutable par
// `service_role` SEUL : le type la montre à la webapp, qui ne peut pas l'appeler. `queue_outbound_email` gagne `p_bcc` et
// `p_attachments` ; le type ne dit pas ses trois refus nouveaux. Quatre-vingt-quinze devient QUATRE-VINGT-SEIZE.
// La migration des scores de santé de `CRM-066` TRANCHE 4 ajoute `health_momentum` et `health_commercial` — deux
// colonnes CALCULÉES de `cards` à paramètre anonyme, rangées aussi dans la ligne (docs/SPEC-analytique.md §13.5) ; leur
// signature RPC d'erreur n'est appelée par personne. Le compte s'accroît de deux.
// `0118` de `CRM-072` TRANCHE T3 ajoute `export_contact` et `anonymize_contact` — le volet RGPD d'un contact
// (docs/SPEC-audit.md §7). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les deux sont réservées aux administrateurs de l'espace
// (`42501 reserved_to_admins`), un contact invisible rend `P0002`, le nom retapé différent `22023`, un contact déjà
// anonymisé `contact_anonymized` ; l'objet exporté est un `Json` dont la forme est versionnée par son champ `format`.
// `0120` de `CRM-077` DIXIÈME TRANCHE ajoute `trash_retention_days` — la rétention de la corbeille en jours, lue par
// l'écran pour dater l'effacement (docs/SPEC-corbeille.md §8.2). CE QUI ÉCHAPPE AU GÉNÉRATEUR : le nombre vient de
// `app.trash_retention()`, unique endroit où la durée est écrite ; l'anonyme ne peut pas l'appeler.
// `0123` de `CRM-077` ONZIÈME TRANCHE ajoute `trash_blocking_costs` et `reassign_trashed_track_cost` — les dépenses qui
// bloquent l'effacement d'un track en corbeille, et leur réaffectation (docs/SPEC-corbeille.md §9). CE QUI ÉCHAPPE AU
// GÉNÉRATEUR : les deux sont réservées à l'administrateur (`42501`), un track ou une ligne hors de l'espace rend `P0002`,
// et la réaffectation porte six refus nommés avant les règles des coûts (`23514`).
// `0130` de `CRM-118` TRANCHE T1.b ajoute `set_default_workflow` — désigner le workflow par défaut en une transaction
// (docs/SPEC-workflow-engine.md §7 quinquies.1). CE QUI ÉCHAPPE AU GÉNÉRATEUR : réservée à l'administrateur (`42501`),
// un workflow invisible rend `P0002`, un workflow archivé ou propre à un track `P0001` ; l'anonyme ne peut pas
// l'appeler. Le compte s'accroît de un.
// `0136` de `CRM-071` TRANCHE T4 ajoute `export_cards` et `export_contacts` — l'export CSV de la vue liste et du carnet
// (docs/SPEC-vues-import-export.md §5). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_filters` est un `Json` libre que
// `app.saved_view_filters_valid` borne à six clés (`22023 invalid_filters`) ; un channel ou un espace illisible rend `P0002` ;
// au-delà de 5 000 lignes, `22023 export_too_large` ; chaque export est journalisé. Le compte s'accroît de deux.
// `0137` de `CRM-071` TRANCHE T5 ajoute `import_contacts` — l'import du carnet (docs/SPEC-vues-import-export.md §6). CE QUI
// ÉCHAPPE AU GÉNÉRATEUR : `p_rows` est un `Json` libre — un tableau d'objets aux clés `full_name`, `email`, `phone`,
// `role_title`, `organization_name`, `organization_domain`, `organization_website` ; `outcome` vaut `created`, `skipped` ou
// `refused`, `code` est un dictionnaire fermé (§6.2 bis) ; plus de 1 000 lignes, `22023 import_too_large`. Le compte
// s'accroît de un.
// `0138` de `CRM-071` TRANCHE T6 ajoute `import_cards` — l'import des affaires d'un channel (§6.3, §6.3 bis). CE QUI ÉCHAPPE
// AU GÉNÉRATEUR : `p_rows` est un `Json` libre — clés `title`, `step`, `owner`, `amount`, `currency`, `probability`,
// `next_action`, `next_action_at`, `contact_email`, toutes en texte ; `code` est un dictionnaire fermé (§6.3 bis) ; un channel
// illisible rend `P0002 channel_not_found`, un channel fermé `P0001 channel_closed`. Le compte s'accroît de un.
// `0139` de `CRM-073` TRANCHE T1 ajoute les webhooks sortants (docs/SPEC-webhooks.md §4, §5) : `create_webhook_endpoint`
// (administrateur, `42501 forbidden`, rend le secret une seule fois), `rotate_webhook_secret` et `redeliver_webhook`
// (`P0002` pour qui ne lit pas le webhook, `P0001 delivery_pending`, `webhook_disabled`), puis `claim_webhook_deliveries`
// et `record_webhook_attempt`, réservées à la clé de service. Le compte s'accroît de cinq.
// `0140` de `CRM-073` TRANCHE T2 ajoute `verify_webhook_dispatch`, réservée à la clé de service (le secret d'appel de la
// fonction edge, docs/SPEC-webhooks.md §13) ; le témoin l'oubliait, faute d'une régénération des types à T2. `0141` de
// `CRM-074` TRANCHE T1 ajoute `claim_attachment_texts` et `record_attachment_text`, réservées à la clé de service
// (docs/SPEC-pieces-jointes.md §3). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_status` est une liste fermée — `extracted`, `empty`,
// `unsupported`, `failed`, `retry` (`22023 invalid_text_status`) —, une pièce non prise rend `P0002 attachment_not_found`.
// Le compte s'accroît de trois. `0144` de `CRM-123` TRANCHE T2 ajoute `platform_regenerate_card_addresses` (superadministrateur
// seul, `42501 reserve_aux_superadministrateurs`) et recrée `platform_list_workspaces` et `platform_update_workspace` sous leur nom
// (docs/SPEC-cards.md §3.6). Le compte s'accroît de un.
// La migration de `CRM-125` TRANCHE T2 ajoute `render_mail_template_sample` — l'aperçu d'un modèle sur un jeu d'exemple
// (docs/SPEC-modeles-emails.md §14.2). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `signature_text` est nulle quand l'identité n'a pas
// de signature, ou qu'il n'y a pas d'identité ; un modèle illisible rend zéro ligne. Le compte s'accroît de un.
// `0148` de `CRM-111` TRANCHE T3 ajoute `attach_card` (rend le rattachement) et `detach_card` (rend `undefined`) —
// docs/SPEC-rattachements.md §5. CE QUI ÉCHAPPE AU GÉNÉRATEUR : leurs refus nommés, `card_not_found`, `channel_not_found`,
// `channel_closed`, `already_attached`, `last_placement`, `field_values_would_be_lost`, et `42501 forbidden`. Le compte
// s'accroît de deux.
// `0151` de `CRM-127` TRANCHE T2 ajoute `mail_inbound_account_record_sync` (rend l'horodatage posé par la base, réservée à la
// clé de service) et `authorize_mail_connection_test` (rend `undefined`) — docs/SPEC-mail-subsystem.md §23.2, §23.3. CE QUI
// ÉCHAPPE AU GÉNÉRATEUR : `p_target` est une liste fermée — `inbound`, `outbound` (`22023 invalid_target`) — ; ses refus
// nommés, `not_authenticated`, `not_found` (404, sans divulgation), `disabled` et `too_soon` (30 s) ; `account_not_found`
// pour la première. Le compte s'accroît de deux.
// `0161` de `CRM-112` TRANCHE T3.b ajoute `preview_common_field_requirement` — l'aperçu des effets d'une exigence de champ
// commun (docs/SPEC-champs-communs.md §7). CE QUI ÉCHAPPE AU GÉNÉRATEUR : elle rend toujours UNE ligne, `0` pour un champ
// archivé ou inconnu ; aucun refus nommé. Le compte s'accroît de un.
// `0162` de `CRM-128` TRANCHE T2 ajoute `prepare_email`, `send_email_draft` et `discard_email_draft` — les mails préparés
// (docs/SPEC-mails-prepares.md §3.3 à §3.5). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `send_email_draft` refuse le jeton du connecteur
// (`review_required`, `42501`) ; `draft_not_found` en 404, `draft_not_pending`, `draft_limit_reached` (200). Le compte
// s'accroît de trois.
// `0167` de `CRM-112` TRANCHE T5 ajoute `mail_template_workspace_variables` — les variables de la palette, natives puis une
// par champ de l'affaire actif, sous son libellé (docs/SPEC-champs-communs.md §9, précision T5). CE QUI ÉCHAPPE AU
// GÉNÉRATEUR : `label` est nul pour une variable native ; aucun refus nommé (la RLS des champs s'applique). Le compte
// s'accroît de un.
// `0172` de `CRM-137` ajoute `classification_candidates` — les affaires candidates au classement d'un message
// (docs/SPEC-mail-subsystem.md §26.2). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_limit` est ramené entre 1 et 100 ; `path` est vide
// quand le channel ou le track ne se lit pas ; `message_not_found` en 404. Le compte s'accroît de un.
// `0170` de `CRM-135` avait ajouté `mail_inbound_account_record_poll_failure` (réservée à la clé de service,
// docs/SPEC-mail-subsystem.md §24.3) sans régénérer les types ; la régénération de `CRM-137` l'y fait entrer, et elle est
// nommée ici. Le compte s'accroît de un.
// `0173` de `CRM-143` TRANCHE T1 ajoute `acknowledge_unscanned_attachment` (rend la date de la confirmation) et, réservées à
// la clé de service, `mail_attachments_to_rescan` et `mail_attachment_record_scan` (docs/SPEC-pieces-jointes.md §17.3,
// §17.5) ; `prepare_email` gagne `p_attachments`. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_status` ne vaut que `clean` ou
// `infected` (`22023 invalid_status`) ; les refus nommés de la confirmation, `attachment_not_found` (404),
// `attachment_infected`, `attachment_clean`, `attachment_not_stored`, `attachment_scanning`. Le compte s'accroît de trois.
// La migration de `CRM-139` ajoute `concerns_me`, la colonne calculée « le message concerne l'appelant »
// (docs/SPEC-mail-subsystem.md §27.2), que le générateur range aussi dans `mail_messages.Row`, comme `is_read`. CE QUI
// ÉCHAPPE AU GÉNÉRATEUR : l'identité de service et celles des autres personnes ne comptent jamais. Le compte s'accroît de un.
// `0176` de `CRM-144` TRANCHE T1 ajoute `cancel_outbound_email` (rend la date de l'annulation), `retry_outbound_email` (rend
// l'identifiant de l'envoi) et `is_manageable`, la colonne calculée « l'appelant peut annuler ou réessayer »
// (docs/SPEC-mail-subsystem.md §28.3, §28.4, §28.6). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les refus nommés, `outbox_not_found`
// (404), `forbidden` (42501), `outbox_sending`, `outbox_sent`, `outbox_failed`, `outbox_cancelled`, `outbox_queued`,
// `outbox_uncertain` (409), `card_not_available` (23514), `quota_exceeded` (23505). Le compte s'accroît de trois.
// `0177` de `CRM-146` TRANCHE T1 ajoute `organization_revenue_totals` (docs/SPEC-recettes.md §12.3), régénérée ici par
// `CRM-144` T3 ; CE QUI ÉCHAPPE AU GÉNÉRATEUR : `actual_total` est nul quand aucune ligne n'a de réel. Le compte s'accroît
// de un.
// `0180` de `CRM-138` TRANCHE T1 ajoute `delete_message` (rend l'identifiant, la date et le nombre de déplacements demandés),
// `restore_message` (rend les déplacements annulés), `trashed_messages` (la corbeille visible) et, réservées à la clé de
// service, `trash_moves_to_process`, `trash_move_record`, `mail_messages_to_purge` et `purge_mail_message`
// (docs/SPEC-mail-subsystem.md §29.3 à §29.6) ; `0181` de la TRANCHE T3 ajoute `mailbox_trash_permitted`, la colonne calculée
// « l'appelant peut l'effacer aussi dans sa boîte mail » (§29.1). Les types n'avaient pas été régénérés à T1 : ils le sont à
// T3. CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_outcome` ne vaut que `done`, `failed` ou `retry` ; les refus nommés,
// `message_not_found` (404), `forbidden` (42501), `no_writable_mailbox` (22023). Le compte s'accroît de huit.
// `0182` de la TRANCHE T4 ajoute `trashed_message_workspace`, l'espace d'un message de la corbeille visible pour l'ancre du
// connecteur (§29.8 précisé). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `NULL` pour un message inconnu, vivant ou hors de la corbeille
// visible, indiscernables. Le compte s'accroît de un.
// `0183` de `CRM-141` TRANCHE T1 ajoute `set_message_label` et `request_label_evaluation` (les gestes d'une personne) et,
// réservées à la clé de service, `claim_label_evaluations` et `record_label_evaluation` (docs/SPEC-mail-subsystem.md §31.4,
// §31.5). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_error` ne vaut que l'un des quatre motifs ; les refus nommés, `message_not_found`
// et `label_not_found` (404), `forbidden` (42501), `label_archived` et `outbound_message` (22023). Le compte s'accroît de quatre.
// `0184` de la TRANCHE T2 ajoute `verify_label_dispatch`, réservée à la clé de service : la base dit si le secret d'appel de
// la passe est le bon (docs/SPEC-ia.md §15.4). Le compte s'accroît de un.
// `0186` de CRM-152, TRANCHE T1, ajoute `organization_tracks` et `organization_list`, toutes deux SECURITY INVOKER : les
// tracks d'une organisation par ses contacts, et la liste en base, recherchée, filtrée, triée et paginée
// (docs/SPEC-organisations.md §8.1, §8.2). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `domain` et `website` peuvent être nuls ;
// `p_revenues` vaut `all`, `with` ou `without`, `p_sort` vaut `name` ou `contacts` ; les refus `invalid_revenues_filter` et
// `invalid_sort` (22023). Le compte s'accroît de deux.
// `0187` de CRM-154, TRANCHE T2, ajoute `reorder_channels`, SECURITY INVOKER : l'ordre des channels actifs d'un track, posé en
// une instruction (docs/SPEC-administration-arborescence.md §15.2). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `p_channel_ids` doit être
// exactement la liste des channels actifs du track ; les refus `channel_order_required`, `channel_order_duplicated` et
// `channel_order_incomplete` (23514), `channel_reorder_forbidden` (42501). Le compte s'accroît de un.
// `0188` de CRM-153, TRANCHE T1, REMPLACE `organization_list` : elle gagne `p_category_ids`, en dernier, l'une des catégories
// données, archivées comprises (docs/SPEC-organisations.md §9.1). L'ancienne signature est retirée. Le compte ne change pas.
// `0189` de CRM-156, TRANCHE T1, ajoute `inbox_bulk_count` et `inbox_bulk_apply`, SECURITY DEFINER : compter puis agir sur une
// sélection de l'inbox, par paquets de 2 000 (docs/SPEC-mail-subsystem.md §32.4 à §32.5 bis). CE QUI ÉCHAPPE AU GÉNÉRATEUR :
// la forme de `p_scope` et de `p_argument`, le refus `filter_required` sans filtre explicite. `0190`, TRANCHE T2, ajoute
// `transfer_message`, `remove_message_transfer`, `blocked_sender_impact`, `block_sender`, `unblock_sender` et
// `inbox_bulk_unknown_senders` (§32.7, §32.8, §32.10), et remplace `import_contacts` (`p_source` en dernier). Le compte
// s'accroît de huit.
// `0193` de CRM-159, TRANCHE T1, ajoute `inbox_messages` et `inbox_hidden_counts`, SECURITY INVOKER : la liste de l'inbox
// avec tous ses filtres et le masquage des fils d'une pastille cachée, et la mention qui les compte ; puis
// `search_hidden_mail_counts`, les mails que la recherche a écartés (docs/SPEC-mail-subsystem.md §31.13.4 à §31.13.6). CE QUI
// ÉCHAPPE AU GÉNÉRATEUR : `p_limit` est borné à 200 côté serveur ; la limite et l'ordre sont ceux de la base. Le compte
// s'accroît de trois.
// `0195` de CRM-161, TRANCHE T1, REMPLACE `inbox_messages`, `inbox_hidden_counts` et `inbox_tree` : elles gagnent
// `p_workspace_id`, EN TÊTE et EXIGÉ ; les anciennes signatures sont retirées (docs/SPEC-mail-subsystem.md §35.2). Elle
// ajoute `inbox_unread_by_workspace`, les non-lus de chaque espace (§35.4). CE QUI ÉCHAPPE AU GÉNÉRATEUR : le refus
// `workspace_required` d'un espace nul ; la portée des actions groupées exige `workspace_id` (§35.3). Le compte s'accroît
// d'une.
// `0197` de CRM-162, TRANCHE T1, ajoute `track_move_preview` et `move_track`, SECURITY DEFINER, au super-administrateur
// seul, et `track_current_address`, SECURITY INVOKER (docs/SPEC-deplacement-track.md §5, §6, §12). CE QUI ÉCHAPPE AU
// GÉNÉRATEUR : la forme des `jsonb` rendus ; les refus `forbidden`, `track_not_found`, `workspace_not_found`,
// `confirmation_mismatch` et `track_move_refused` (sa liste dans `details`). Le compte s'accroît de trois.
// `0198` de CRM-162, TRANCHE T2, ajoute `platform_list_tracks`, SECURITY DEFINER, au super-administrateur seul : les tracks d'un
// espace dont il n'est pas membre (docs/SPEC-deplacement-track.md §13). Le compte s'accroît d'une.
// `0199` de CRM-163 ajoute `release_label_pass`, réservée à la clé de service : la passe des pastilles rend son bail
// (docs/SPEC-ia.md §16.3). Le compte s'accroît d'une.
// `0200` de CRM-165, TRANCHE T1, ajoute `platform_connector_instructions` et `platform_set_connector_instructions`, au
// super-administrateur seul, puis `connector_instructions_text` et `connector_instructions_publish_base`, à la clé de service
// seule (docs/SPEC-mcp.md §18.3). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les refus `reserve_aux_superadministrateurs` (42501),
// `connector_instructions_invalid` et `connector_instructions_too_long` (22023). Le compte s'accroît de quatre.
// `0201` de CRM-161, TRANCHE T3.c, REMPLACE `organization_list` : `p_workspace_ids` en dernier, `workspace_id` rendu,
// `p_workspace_id` facultatif (docs/SPEC-espace-courant.md §16.8.1) ; `0202` REMPLACE `temps_valorise`, qui rend
// `workspace_id` (§16.8.2). Les anciennes signatures sont retirées. Le compte ne change pas.
// `0204` d'INC-216, TRANCHE T1, ajoute `workspace_set_timezone` (l'administrateur de l'espace ou un super-administrateur règle le
// fuseau de ses e-mails, `docs/SPEC-modeles-emails.md` §8.6 bis). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les refus `forbidden` (42501) et
// `invalid_timezone` (22023). Le compte s'accroît d'une.
// `0207` de CRM-166, TRANCHE T1, ajoute `inbox_assistant_threads`, `inbox_assistant_messages` et `inbox_assistant_context`, trois
// LECTURES de l'assistant de l'inbox sous la RLS (`docs/SPEC-ia.md` §17.6). CE QUI ÉCHAPPE AU GÉNÉRATEUR : `workspace_not_member` (42501) et
// `too_many_threads` (22023). Le compte s'accroît de trois.
type _lesQuatreVingtsFonctions = Expect<
  Equal<
    keyof Database['public']['Functions'],
    | 'inbox_assistant_threads'
    // `0209` de `CRM-130` TRANCHE T1 ajoute treize fonctions de couloir : `board_lanes`, `board_lane_assignment`, `lane_rule_preview` et
    // `lane_import_candidates` (lectures sous la RLS), `lane_create`, `lane_update`, `lane_delete`, `lane_import`, `lane_unlink`,
    // `lane_reorder`, `lane_set_collapsed`, `lane_place` et `lane_unplace` (écritures). CE QUI ÉCHAPPE AU GÉNÉRATEUR : les refus
    // `42501`, `22023` (`invalid_rule`, `lane_import_conflict`, `not_manual`…), `23505` (`lane_name_taken`) et les `404`.
    | 'board_lanes'
    | 'board_lane_assignment'
    | 'lane_rule_preview'
    | 'lane_import_candidates'
    | 'lane_create'
    | 'lane_update'
    | 'lane_delete'
    | 'lane_import'
    | 'lane_unlink'
    | 'lane_reorder'
    | 'lane_set_collapsed'
    | 'lane_place'
    | 'lane_unplace'
    | 'inbox_assistant_messages'
    | 'inbox_assistant_context'
    | 'workspace_set_timezone'
    | 'platform_connector_instructions'
    | 'platform_set_connector_instructions'
    | 'connector_instructions_text'
    | 'connector_instructions_publish_base'
    | 'release_label_pass'
    | 'platform_list_tracks'
    | 'track_move_preview'
    | 'move_track'
    | 'track_current_address'
    | 'inbox_messages'
    | 'inbox_hidden_counts'
    | 'inbox_unread_by_workspace'
    | 'search_hidden_mail_counts'
    | 'inbox_bulk_count'
    | 'inbox_bulk_apply'
    | 'transfer_message'
    | 'remove_message_transfer'
    | 'blocked_sender_impact'
    | 'block_sender'
    | 'unblock_sender'
    | 'inbox_bulk_unknown_senders'
    | 'reorder_channels'
    | 'organization_list'
    | 'organization_tracks'
    | 'verify_label_dispatch'
    | 'set_message_label'
    | 'request_label_evaluation'
    | 'claim_label_evaluations'
    | 'record_label_evaluation'
    | 'trashed_message_workspace'
    | 'delete_message'
    | 'restore_message'
    | 'trashed_messages'
    | 'trash_moves_to_process'
    | 'trash_move_record'
    | 'mail_messages_to_purge'
    | 'purge_mail_message'
    | 'mailbox_trash_permitted'
    | 'acknowledge_unscanned_attachment'
    | 'cancel_outbound_email'
    | 'retry_outbound_email'
    | 'is_manageable'
    | 'organization_revenue_totals'
    | 'mail_attachments_to_rescan'
    | 'mail_attachment_record_scan'
    | 'mail_template_workspace_variables'
    | 'prepare_email'
    | 'send_email_draft'
    | 'discard_email_draft'
    | 'preview_common_field_requirement'
    | 'effective_member_access'
    | 'create_invitation'
    | 'log_admission_refusal'
    | 'is_administrable'
    | 'is_editable'
    | 'mcp_is_allowed'
    | 'mcp_register_account'
    | 'mcp_account_state'
    | 'mcp_log_call'
    | 'mcp_list_accounts'
    | 'mcp_account'
    | 'mcp_set_grants'
    | 'mcp_list_calls'
    | 'is_superadmin'
    | 'platform_list_workspaces'
    | 'platform_create_workspace'
    | 'platform_update_workspace'
    | 'platform_delete_workspace'
    | 'platform_list_members'
    | 'platform_set_member'
    | 'platform_remove_member'
    | 'platform_list_invitations'
    | 'platform_create_invitation'
    | 'platform_remove_invitation'
    | 'platform_list_profiles'
    | 'platform_list_superadmins'
    | 'platform_set_superadmin'
    | 'platform_list_events'
    | 'platform_list_users'
    | 'valued_time'
    | 'accept_ai_suggestion'
    | 'workflow_proposal'
    | 'workflow_occupancy'
    | 'conversion_funnel'
    | 'is_writable'
    | 'unclassify_message'
    | 'arm_follow_up_sequence'
    | 'attach_card'
    | 'detach_card'
    | 'stale_cards'
    | 'mentionable_people'
    | 'global_search'
    | 'set_notification_preference'
    | 'stop_follow_up_sequence'
    | 'reorder_sequence_steps'
    | 'mail_template_variables'
    | 'render_mail_template_sample'
    | 'render_email_template'
    | 'is_actual_writable'
    | 'is_writable'
    | 'card_profitability'
    | 'change_channel_workflow'
    | 'compare_workflow_versions'
    | 'compare_workflow_with_source'
    | 'copy_workflow_to_track'
    | 'card_folder_path'
    | 'entity_folder_path'
    | 'auto_classify_message'
    | 'classification_candidates'
    | 'concerns_me'
    | 'mail_inbound_account_record_poll_failure'
    | 'classify_message'
    | 'folders_to_rename'
    | 'mailbox_status'
    | 'inbox_tree'
    | 'mark_outbound_email_failed'
    | 'mark_outbound_email_sent'
    | 'mail_folder_map_reparent'
    | 'mail_inbound_account_credentials'
    | 'mail_inbound_account_record_check'
    | 'mail_inbound_account_record_sync'
    | 'authorize_mail_connection_test'
    | 'mark_message_filed'
    | 'mark_messages_read'
    | 'abandoned_outbound_uploads'
    | 'health_momentum'
    | 'health_commercial'
    | 'export_cards'
    | 'export_contact'
    | 'export_contacts'
    | 'import_contacts'
    | 'import_cards'
    | 'create_webhook_endpoint'
    | 'rotate_webhook_secret'
    | 'redeliver_webhook'
    | 'claim_webhook_deliveries'
    | 'record_webhook_attempt'
    | 'verify_webhook_dispatch'
    | 'claim_attachment_texts'
    | 'record_attachment_text'
    | 'platform_regenerate_card_addresses'
    | 'anonymize_contact'
    | 'trash_retention_days'
    | 'trash_blocking_costs'
    | 'reassign_trashed_track_cost'
    // `0131` de `CRM-068` T4a — « Enregistrer comme modèle » : réservée à l'administrateur (`42501 reserved_to_admins`),
    // un rattachement illisible rend `P0002 placement_not_found` ; `create_card` gagne `p_template`, sa forme d'appel
    // à deux arguments gardée (`22023 template_workflow_mismatch`, `P0002 template_not_found`).
    | 'save_card_as_template'
    | 'mark_message_unread'
    | 'is_read'
    | 'messages_to_file'
    | 'mail_outbound_identity_credentials'
    | 'mail_outbound_identity_record_check'
    | 'move_card'
    | 'publish_workflow_version'
    | 'move_card_to_channel'
    | 'plan_card_remapping'
    | 'restore_workflow_version'
    | 'snooze_card'
    | 'preview_requirement'
    | 'open_sso_session'
    | 'my_workspace_role'
    | 'create_starter_workflow'
    | 'set_default_workflow'
    | 'create_card'
    | 'open_server_session'
    | 'read_server_session'
    | 'renew_server_session'
    | 'close_server_session'
    | 'queue_outbound_email'
    | 'resume_orphaned_outbound_emails'
    | 'reschedule_outbound_email'
    | 'claim_outbound_emails'
    | 'upsert_mail_inbound_account'
    | 'upsert_mail_outbound_identity'
    | 'wake_card'
    | 'snooze_thread'
    | 'wake_thread'
  >
>

// LA COLONNE CALCULÉE PREND UNE LIGNE DE `card_costs` ET REND UN BOOLÉEN, jamais un nullable — c'est
// le `coalesce(…, false)` d'`app.can_write_card` qui l'assure côté base (`CLAUDE.md` §10 : la
// garantie vit là, pas dans le type). `webapp/src/lib/couts-a-saisir.ts` déclare pourtant sa colonne
// `boolean | null` et replie vers le REFUS : un type ne garantit jamais une VALEUR RENDUE
// (`docs/SPEC-types.md`), et un cache de schéma PostgREST périmé rend la colonne absente. Les deux
// affirmations ne se contredisent pas — celle-ci décrit le contrat de la fonction, celle-là ce qu'un
// écran peut réellement recevoir.
type _signatureReelSaisissable = Expect<
  Equal<
    Database['public']['Functions']['is_actual_writable']['Args'],
    { line: Database['public']['Tables']['card_costs']['Row'] }
  >
>

type _retourReelSaisissable = Expect<
  Equal<Database['public']['Functions']['is_actual_writable']['Returns'], boolean>
>

// LA JUMELLE DE LA COLONNE CI-DESSUS — `CRM-083` tranche 3, `docs/SCHEMA.md` §9 bis.8 bis. Elle
// prend une ligne de `goal_boards` et rend un booléen. Comme sa jumelle, `webapp/src/lib/objectifs.ts`
// la déclare pourtant `boolean | null` et replie vers le REFUS : un type ne garantit jamais une
// valeur rendue, et un cache de schéma PostgREST périmé rend la colonne absente. Le SENS du repli
// n'est pas indifférent ici — il FERME l'écriture, il ne l'ouvre pas (`docs/SPEC-goals.md` §5.7.4,
// ligne c).
//
// TROIS SURCHARGES DEPUIS `CRM-093` T1 (migration 91, `docs/SCHEMA.md` §9 bis.8 ter) : la même colonne sur
// `channels` et sur `cards`. Le générateur les rend comme une UNION d'arguments ; chacune rend un booléen.
// Le repli, lui, diffère de celui du canevas : `docs/SPEC-droits-interface.md` §4 laisse les commandes ACTIVES
// quand la capacité est inconnue — le serveur refuse, et un défaut de lecture ne doit pas priver un
// administrateur de ses gestes.
//
// QUATRE SURCHARGES DEPUIS `CRM-111` T2.3.0 (migration 110, docs/SPEC-rattachements.md §4) : la même colonne sur
// `card_placements`, qui dit si l'appelant écrit le channel du rattachement.
type _ecriturePermisePrendUneLigne = Expect<
  Equal<
    Database['public']['Functions']['is_writable']['Args'],
    | { p: Database['public']['Tables']['card_placements']['Row'] }
    | { c: Database['public']['Tables']['cards']['Row'] }
    | { ch: Database['public']['Tables']['channels']['Row'] }
    | { board: Database['public']['Tables']['goal_boards']['Row'] }
    // la colonne calculée de `card_revenues` (ex-`recette_saisissable`, `INC-286` lot 6 ; fonctions-anglais: ancien nom) partage désormais le nom `is_writable` : une cinquième surcharge
    | { line: Database['public']['Tables']['card_revenues']['Row'] }
  >
>
type _ecriturePermiseRendUnBooleen = Expect<
  Equal<Database['public']['Functions']['is_writable']['Returns'], boolean>
>
// Les deux capacités de l'espace — `CRM-093` T1, migration 92, `docs/SCHEMA.md` §9 bis.8 ter : une ligne de
// `workspaces` en argument, un booléen en retour.
type _administrationPermise = Expect<
  Equal<
    Database['public']['Functions']['is_administrable'],
    { Args: { w: Database['public']['Tables']['workspaces']['Row'] }; Returns: boolean }
  >
>
type _editionPermise = Expect<
  Equal<
    Database['public']['Functions']['is_editable'],
    { Args: { w: Database['public']['Tables']['workspaces']['Row'] }; Returns: boolean }
  >
>

// L'arborescence de l'inbox prend « seulement moi », facultatif (`CRM-139`, docs/SPEC-mail-subsystem.md §27.3), et —
// `CRM-161` T1 (§35.2) — l'espace, EXIGÉ. Elle rend toujours ce que l'appelant voit, jamais ce qu'on lui demande de voir
// (§18.3) : les arguments ne font que RESTREINDRE l'affichage.
type _signatureArborescence = Expect<
  Equal<Database['public']['Functions']['inbox_tree']['Args'], { p_only_me?: boolean; p_workspace_id: string }>
>

// La signature exposée au client TypeScript est celle du contrat d'API : `new_name` facultatif,
// les deux autres exigés, et un `uuid` en retour (docs/SPEC-workflow-engine.md §4.2).
type _signatureCopie = Expect<
  Equal<
    Database['public']['Functions']['copy_workflow_to_track']['Args'],
    { new_name?: string; track_id: string; workflow_id: string }
  >
>
type _retourCopie = Expect<
  Equal<Database['public']['Functions']['copy_workflow_to_track']['Returns'], string>
>

// La signature de `move_card` exposée au client TypeScript est celle du contrat du §5.2 :
// `comment` facultatif, les deux identifiants exigés. RÉVISÉE PAR `CRM-111` T2.3.3 (migration 114) : la fonction désigne
// le RATTACHEMENT (`p_placement`), et la forme par affaire n'existe plus (docs/SPEC-rattachements.md §5, décision 661).
type _signatureDeplacement = Expect<
  Equal<
    Database['public']['Functions']['move_card']['Args'],
    { comment?: string; p_placement: string; to_step_id: string }
  >
>

// LE RETOUR EST LA LIGNE, ET LE TYPE GÉNÉRÉ LE CONFIRME : `move_card` rend un objet portant les
// colonnes du rattachement (`card_placements`, depuis `CRM-111` T2.3.3), non un `void` ni un tableau. C'est ce qui permet au client d'obtenir
// l'étape, `entered_step_at` et `position` recalculés SANS relecture — relecture qu'une politique
// pourrait, entre-temps, refuser (docs/SPEC-workflow-engine.md §5.2).
type _retourDeplacementEstUnObjet = Expect<
  Equal<Database['public']['Functions']['move_card']['Returns'] extends unknown[] ? true : false, false>
>
type _retourDeplacementPorteLEtape = Expect<
  Equal<Database['public']['Functions']['move_card']['Returns']['current_step_id'], string>
>
type _retourDeplacementPorteLInstant = Expect<
  Equal<Database['public']['Functions']['move_card']['Returns']['entered_step_at'], string>
>

// La signature de `move_card_to_channel` est celle du contrat du §6.2 : `to_step_id` et
// `discard_field_values` FACULTATIFS, les deux identifiants exigés. Le caractère facultatif du
// troisième paramètre est une propriété du produit et non un détail de génération — « si le
// workflow cible est identique, l'étape est conservée par défaut » (§6.4). Le premier identifiant désigne le
// RATTACHEMENT depuis `CRM-111` T2.3.4 (docs/SPEC-rattachements.md §5) : la forme par affaire est supprimée.
type _signatureChangementDeChannel = Expect<
  Equal<
    Database['public']['Functions']['move_card_to_channel']['Args'],
    { discard_field_values?: boolean; p_placement: string; to_channel_id: string; to_step_id?: string }
  >
>

// LE RETOUR EST LA LIGNE — celle du rattachement depuis `CRM-111` T2.3.4 —, comme pour `move_card` et pour le même motif
// mesuré : le client obtient le channel, le workflow, l'étape et `position` recalculés SANS relecture (§6.2).
type _retourChangementEstUnObjet = Expect<
  Equal<
    Database['public']['Functions']['move_card_to_channel']['Returns'] extends unknown[]
      ? true
      : false,
    false
  >
>
type _retourChangementPorteLeChannel = Expect<
  Equal<Database['public']['Functions']['move_card_to_channel']['Returns']['channel_id'], string>
>
type _retourChangementPorteLeWorkflow = Expect<
  Equal<Database['public']['Functions']['move_card_to_channel']['Returns']['workflow_id'], string>
>
type _retourChangementPorteLAffaire = Expect<
  Equal<Database['public']['Functions']['move_card_to_channel']['Returns']['card_id'], string>
>

// `CRM-111` T2.3.5 : l'armement d'une cadence désigne le RATTACHEMENT (docs/SPEC-rattachements.md §5) ; la forme par
// affaire est supprimée. Il rend toujours l'identifiant de l'inscription.
type _signatureArmement = Expect<
  Equal<
    Database['public']['Functions']['arm_follow_up_sequence']['Args'],
    { p_identity_id: string; p_placement: string; p_sequence_id: string }
  >
>

// `CRM-019` rend le lot entier : trois arguments exigés, l'opt-in destructif facultatif, JSON
// non inventé par le client et tableau de cards en retour (docs/SPEC-change-channel-workflow.md).
type _signatureChangementWorkflowChannel = Expect<
  Equal<
    Database['public']['Functions']['change_channel_workflow']['Args'],
    {
      channel_id: string
      discard_field_values?: boolean
      step_mapping: Json
      workflow_id: string
    }
  >
>
type _retourChangementWorkflowEstUnLot = Expect<
  Equal<
    Database['public']['Functions']['change_channel_workflow']['Returns'] extends unknown[]
      ? true
      : false,
    true
  >
>
type _retourChangementWorkflowPorteLEtape = Expect<
  Equal<
    Database['public']['Functions']['change_channel_workflow']['Returns'][number]['current_step_id'],
    string
  >
>

// Toutes les colonnes d'une vue sont nullables du point de vue du générateur : PostgreSQL ne porte
// aucune contrainte `NOT NULL` sur une vue, et le fait est **constaté** plutôt que contourné. Un
// client qui lit `source_modified_since_copy` doit donc traiter le cas nul, alors que la vue ne
// peut pas en produire — quatrième occurrence du même écart entre le schéma réel et son type
// généré (INC-027).
type _vueToutNullable = Expect<
  Equal<
    Database['public']['Views']['workflow_derivations']['Row']['source_modified_since_copy'],
    boolean | null
  >
>

type _aucunEnum = Expect<Equal<keyof Database['public']['Enums'], never>>
type _aucunTypeCompose = Expect<Equal<keyof Database['public']['CompositeTypes'], never>>

// --- 7. Le fichier reste utilisable comme module -------------------------------------------------
// `isolatedModules` exige que les types déclarés ici soient consommés ; cet export unique évite
// des déclarations « inutilisées » sans relâcher aucune vérification.

// `CRM-143` T1 (migration `0173`) : la raison d'une pièce non analysée, et les pièces d'un mail préparé.
type _raisonNonAnalyse = Expect<Equal<Tables<'mail_attachments'>['av_skip_reason'], string | null>>
type _piecesDuMailPrepare = Expect<Equal<Tables<'mail_drafts'>['attachments'], Json>>
type _confirmationRendUneDate = Expect<
  Equal<Database['public']['Functions']['acknowledge_unscanned_attachment']['Returns'], string>
>

export type AssertionsDuContratDeTypes = [
  _tables,
  _profilesColonnes,
  _fullNameNonNul,
  _avatarNullable,
  _insertRequis,
  _updateToutFacultatif,
  _settingsJson,
  _inboundNullable,
  _roleEstUneChaine,
  _accesTrackEstUneChaine,
  _accesChannelEstUneChaine,
  _roleNEstPasLUnion,
  _tracksColonnes,
  _archivedAtNullable,
  _colorEstUneChaine,
  _iconEstUneChaine,
  _tracksInsertRequis,
  _relationsTrackMembers,
  _relationsChannelMembers,
  _relationsChannels,
  _workflowIdObligatoire,
  _channelsInsertRequis,
  _champsColonnes,
  _reglesColonnes,
  _typeChampEstUneChaine,
  _visibiliteEstUneChaine,
  _valeursColonnes,
  _valeurNullable,
  _relationsValeurs,
  _relationsValeursChamp,
  _optionsEstDuJson,
  _relationsRegles,
  _champsInsertRequis,
  _catalogueColonnes,
  _probabiliteNullable,
  _seuilNullable,
  _kindEstUneChaine,
  _couleurCatalogueEstUneChaine,
  _relationsCatalogue,
  _catalogueInsertRequis,
  _workflowsColonnes,
  _etapesColonnes,
  _transitionsColonnes,
  _scopeEstUneChaine,
  _surchargesNullables,
  _liaisonsChampsExigesColonnes,
  _relationsLiaisonsChampsExiges,
  _relationsTransitions,
  _etapesInsertRequis,
  _relationsWorkspaceMembers,
  _laSeuleVue,
  _vueDerivationColonnes,
  _lesQuatreVingtsFonctions,
  _signatureReelSaisissable,
  _retourReelSaisissable,
  _ecriturePermisePrendUneLigne,
  _ecriturePermiseRendUnBooleen,
  _administrationPermise,
  _editionPermise,
  _signatureArborescence,
  _signatureCopie,
  _retourCopie,
  _signatureDeplacement,
  _retourDeplacementEstUnObjet,
  _retourDeplacementPorteLEtape,
  _retourDeplacementPorteLInstant,
  _signatureChangementDeChannel,
  _retourChangementEstUnObjet,
  _retourChangementPorteLeChannel,
  _retourChangementPorteLeWorkflow,
  _retourChangementPorteLAffaire,
  _signatureArmement,
  _valeurDuRattachement,
  _tempsValorisePorteLePartage,
  _rentabilitePorteLePartage,
  _organisationsPlusieursEspaces,
  _organisationsUnEspaceFacultatif,
  _organisationPorteSonEspace,
  _tempsValorisePorteSonEspace,
  _signatureChangementWorkflowChannel,
  _retourChangementWorkflowEstUnLot,
  _retourChangementWorkflowPorteLEtape,
  _vueToutNullable,
  _aucunEnum,
  _aucunTypeCompose,
  _raisonNonAnalyse,
  _piecesDuMailPrepare,
  _confirmationRendUneDate,
]

