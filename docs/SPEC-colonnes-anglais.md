# Spécification — `INC-286` lot 7 bis : les colonnes de tables restées françaises

*Écrite le 2026-12-01 par la session `p2enjoy-crm-30` (d5b44a2d), **avant tout code** (`CLAUDE.md` §5), à la demande de la session de livraison (c2). Unité : `docs/BACKLOG.md` « Lot N — `INC-286` lot 7 bis ».
Documents liés : `docs/DAT.md` §12 bis (règles 2 et 10), `docs/SPEC-fonctions-publiques-anglais.md` §7 (le lot 6, qui a relevé la colonne et renvoyé ici), `docs/SPEC-codes-erreur-anglais.md` (le lot 7, migration `0217`),
`docs/JOURNAL.md` décisions 1076 (jamais un domaine à demi converti), 1107 (le lot 7 bis inscrit au plan), 1127 (cette spécification), **1128 (les réponses du responsable, §4), 1129 (leur mise en œuvre)**.*

## 1. Ce que le lot fait, et ce qu'il ne fait pas

Le plan d'`INC-286` (décision 1107) inscrit ce lot **après le lot 7** : « les colonnes de tables que ni les lots 1 à 7 ni 8 à 10 ne couvrent, relevées au catalogue par un balayage de `information_schema.columns` — par exemple
`mail_sequence_steps.delai_jours` ; liste complète à relever à la spécification ». Règle 2 de `docs/DAT.md` §12 bis : une colonne est nommée en anglais, `snake_case`, **une notion garde un seul nom partout**.

**Ce que le relevé trouve est plus petit, et un peu différent, que ce que le plan attendait** (§2) : **une seule colonne de table** est française ; en revanche **cent noms de contraintes et d'index** et **deux clés JSON stockées** le sont,
et aucun lot du plan ne les couvre. Ils sont proposés ici au responsable (§4), pas décidés.

**Hors de ce lot** : les paramètres et les colonnes rendues des fonctions (lots 6 et 8), les déclencheurs (lot 8), les politiques (lot 9), les codes d'erreur (lot 7), les valeurs d'énumération (lots 1 à 5), le code applicatif (lot 10).

## 2. Le relevé (mesuré le 2026-12-01 sur le catalogue de la base de développement)

**Méthode.** Toutes les relations de `public` et de `app` (99 tables, 1 vue ; aucune vue matérialisée, aucun type composite ni énuméré), `information_schema.columns` **et** `pg_attribute` : **899 colonnes, 319 noms distincts**, relus un à un. Les noms de tables sont tous anglais. Les
noms de contraintes et d'index : 648 contraintes et 282 index relus par jetons. Les clés des 14 colonnes `jsonb`, à tous les niveaux. Les bruts sont gardés hors dépôt (`/var/tmp/p2enjoy-crm-30/inc286-l7b/`) et **refaits à la tranche T1**.

### 2.1 Les colonnes de tables : une seule

| Colonne | Type | Lue ou écrite par | Proposé |
|---|---|---|---|
| `mail_sequence_steps.delai_jours` | `integer not null`, `check (delai_jours between 1 and 365)` | les fonctions `app.executer_sequences_relance()` et `move_track` (le calcul de l'échéance d'un palier), la webapp (`sequences-relance.ts`, `ApercuModeleExemple.tsx`, `database.types.ts`, leurs tests), `scripts/verify-sequences-relance.sh`, le seed, 4 fichiers pgTAP, 2 specs `e2e/api` | **`delay_days`** (le patron des colonnes d'une durée : `stale_after_days`, `backfill_months`, `duration_minutes`) |

La contrainte de cette colonne, `mail_sequence_steps_delai_borne`, suit le sort des noms de la §2.2. **Aucune autre** des 899 colonnes n'est française : les lots 1 à 5 ont converti leurs tables, et les colonnes des autres tables étaient déjà anglaises.

### 2.2 Les noms de contraintes et d'index : cent

Une contrainte ou un index dont le nom porte un mot français (`borne`, `coherent`, `statut`, `securite`, `recherche`, `non_soldees`, `au_moins_un_rattachement`…) : **64 contraintes, 33 index et 3 contraintes d'unicité qui portent leur index** — **100 objets** dans 38
tables, dont 11 pour `mail_outbound_identities`, 11 pour `mail_inbound_accounts`, 10 pour `mail_drafts`. **Aucune règle de `docs/DAT.md` §12 bis ne les nomme** ; les lots 1 à 5 les ont convertis pour leurs seules tables. **Ils sont un contrat** : le nom d'une contrainte sort dans le message d'une violation
(`new row for relation "…" violates check constraint "mail_templates_body_variables"`) et **64 fichiers de consommateurs** (webapp 27, supabase 16, scripts 12, e2e 5, `mail-sync` 3, `mcp` 1) en citent. La table complète est en annexe (§8), générée d'un dictionnaire de mots (borne → `bounds`, coherent → `consistent`, statut → `status`, recherche → `search`,
rattachement → `placement`, ligne → `line`, solde → `settled`…).

### 2.3 Les clés JSON stockées : deux

`card_events.payload` des événements `stalled` porte `seuil_jours` et `retard_jours`, écrites par `app.relancer_cards_figees` et lues par la webapp (`timeline.ts`, `affaires-figees.ts`) et par le service `mcp` (`affaires.py`, qui les présente DÉJÀ à l'assistant sous `threshold_days`
et `overdue_days`). **Le lot 6 les a laissées françaises par décision** (« une donnée stockée : migration de données, hors de ce lot ») alors qu'il renomme les colonnes rendues de `stale_cards` en `threshold_days`, `days_in_step`, `days_overdue` : **la même notion
aurait deux noms** (règle 2). Proposé : **`threshold_days`** et **`days_overdue`**, les noms que le lot 6 retient. C'est une **migration de données** : les lignes des événements sont réécrites (4 dans la base de développement ; la production le dira par le geste 0 du contrat) ;
`card_events` est tenu immuable par le déclencheur `card_events_refuser_maj` : comme le lot 4 pour ses révisions, la conversion est la SEULE écriture permise, le déclencheur est absent le temps de la conversion, dans la même transaction.

### 2.4 Ce que le relevé n'a pas trouvé

Aucune colonne française dans une vue ; aucune relation française ; aucune clé JSON française ailleurs que ces deux-là (14 colonnes `jsonb`, tous niveaux) ; les noms de paramètres français des fonctions (`p_ligne`, `p_valeur`, `p_titre`, `couts_prevus`…) existent encore : ils sont
des lots 6 (les fonctions publiques) et 8 (les internes), **pas** de celui-ci.

## 3. Mécanisme

Une migration, **la `0218`** (décision 1128 : après la `0217` du lot 7) :

1. **`alter table public.mail_sequence_steps rename column delai_jours to delay_days`**. PostgreSQL met à jour la contrainte `check` (son expression), pas les corps de fonctions PL/pgSQL ; **les fonctions qui citent la colonne sont reprises** par le même procédé que la `0217` : le catalogue est lu (`pg_get_functiondef`),
   le mot est remplacé, `create or replace` ; **aucun nom de fonction écrit en dur** (le lot 6 renomme `armer_sequence_relance` et d'autres) ; la migration ÉCHOUE si un corps cite encore `delai_jours`.
2. **Renommages des 100 noms de la §2.2** : `alter table … rename constraint … to …` (une contrainte unique renomme son index) et `alter index … rename to …` ; un contrôle refuse un nom d'arrivée déjà pris ; **chaque ancien nom cité par le corps d'une fonction ou d'une contrainte est repris**
   (le relevé de T1 le dit).
3. **Conversion des clés JSON** de `card_events.payload` (`kind = 'stalled'`) : `seuil_jours` → `threshold_days`, `retard_jours` → `days_overdue` ; une **bijection**, vérifiée par les comptes et par la conversion inverse de chaque ligne ; `app.relancer_cards_figees` reprise pour écrire les noms nouveaux.
4. **Rejouable** (garde R3, décisions 1056 et 1066) : sans effet sur une base où la conversion est acquise ; **échoue** si un ancien nom subsiste. **Retour arrière** : `supabase/rollback/0218_colonnes_anglais.inverse.sql`, hors du runner.

**Consommateurs, convertis dans le même lot** (règle 10) : la webapp (`sequences-relance.ts`, `ApercuModeleExemple.tsx`, `timeline.ts`, `affaires-figees.ts`, `database.types.ts` régénéré, leurs tests), le service `mcp` (`affaires.py` lit `seuil_jours` et `retard_jours` du payload), les tests pgTAP, e2e et `scripts/verify-*.sh`, le
seed, les documents. **Les textes affichés ne changent pas.**

## 4. Les réponses du responsable (décision 1128, 2026-12-01) — les questions posées par la décision 1127

1. **Périmètre : (c).** La colonne `mail_sequence_steps.delai_jours` → `delay_days` ; **les cent noms** de contraintes et d'index (§2.2, annexe §8) ; **les deux clés JSON** `seuil_jours` → `threshold_days` et `retard_jours` → `days_overdue` des événements `stalled` de
   `card_events.payload`, alignées sur les noms que le lot 6 rend (une notion, un nom). La conversion réécrit des lignes de `card_events` : le déclencheur d'immuabilité est levé le temps de la conversion, comme au lot 4 ; le geste 0 du contrat compte la production en lecture seule.
2. **Règle 11 au `docs/DAT.md` §12 bis : oui.** Inscrite (décision 1129) : contraintes et index en anglais, `<table>_<colonne(s)>_<nature>` (`pkey`, `fkey`, `key`, `check`, `idx`), ou un suffixe parlant (`_bounds`, `_consistent`, `_not_empty`) quand il éclaire ; le nom d'une contrainte est un contrat.
3. **Noms : la session choisit** (comme aux lots 6 et 7) : ceux du §2.1, du §2.3 et de l'annexe sont retenus ; **le responsable peut en changer un avant la fenêtre de livraison.**
4. **Connecteur MCP** (les deux questions de `CLAUDE.md`) : **renommage pur**, aucune fonctionnalité nouvelle, aucune famille nouvelle ; le service `mcp` est un consommateur converti dans le même lot (il lit les deux clés JSON ; il ne lit pas `delai_jours`).
5. **Numérotation et ordre** : **migration `0218`**, après la `0217` (lot 7) ; **le code se prépare hors de l'arbre dès maintenant et ne se pose qu'après la livraison du lot 7** (décision 1128).

## 5. Preuves attendues (rouge avant, vert après)

1. **Garde de clôture par balayage** (comme `scripts/verify-codes-erreur-anglais.sh`) : plus aucun ancien nom — colonne, contrainte, index, clé JSON — dans le catalogue (colonnes, `pg_constraint`, `pg_indexes`, corps de fonctions) ni dans les sources, tests, seed et scripts ; **rouge** sur la révision d'avant.
2. **pgTAP** : la colonne `delay_days` existe avec sa contrainte (bornes 1 à 365), l'échéance d'un palier se calcule avec elle ; chaque contrainte renommée refuse toujours la valeur qu'elle refusait (sous le nom nouveau) ; l'événement `stalled` écrit les clés nouvelles.
3. **La conversion des clés** : comptes avant et après, bijection, conversion inverse ; l'événement le plus ancien et le plus récent relus.
4. **webapp, `mcp`, e2e** : la timeline et la liste des affaires figées lisent les clés nouvelles ; la sauvegarde d'un palier écrit `delay_days`.
5. **Fenêtre sur la pile réelle** : migration sur la base de développement reconstruite, `verify-migrations`, `test:sql`, `e2e:api`, `e2e:ui` des écrans touchés, `verify-mcp`.
6. **Rejeu et inverse** sur copie jetable (catalogue identique après l'inverse).

## 6. Tranches

* **T1** — le relevé refait, la table arrêtée, la garde **rouge**, la migration `0218` et son inverse répétées sur copie jetable. **Après la livraison du lot 7.**
* **T2** — les consommateurs et la fenêtre sur la pile réelle ; images `webapp` et `mcp`.
* **T3** — les documents et le contrat de déploiement.

**Dépendances** : le lot 6 (`0216`) et le lot 7 (`0217`) d'abord ; le lot 7 ter (codes de déclencheurs, fonctions edge, service `mcp`) est indépendant.

## 7. Ce que cette spécification ne prouve pas

Que le relevé soit complet pour une base d'un autre poste (T1 le refait) ; que la production ne porte pas d'autres lignes d'événements `stalled` (le geste 0 du contrat les compte, en lecture seule).

## 8. Annexe — les cent noms de contraintes et d'index

| Table | Genre | Actuel | Proposé |
|---|---|---|---|
| `audit_log` | contrainte | `audit_log_contact_sans_libelle` | `audit_log_contact_without_label` |
| `audit_log` | index | `audit_log_workspace_recents` | `audit_log_workspace_recent` |
| `budget_occurrences` | index | `budget_occurrences_budget_periode_idx` | `budget_occurrences_budget_period_idx` |
| `budgets` | index | `budgets_track_name_ouvert_key` | `budgets_track_name_open_key` |
| `card_comments` | index | `card_comments_recherche_idx` | `card_comments_search_idx` |
| `card_cost_actuals` | index | `card_cost_actuals_ligne_idx` | `card_cost_actuals_line_idx` |
| `card_costs` | index | `card_costs_non_soldees_idx` | `card_costs_unsettled_idx` |
| `card_placements` | contrainte | `card_placements_au_moins_un_rattachement` | `card_placements_at_least_one_placement` |
| `card_revenue_actuals` | index | `card_revenue_actuals_ligne_idx` | `card_revenue_actuals_line_idx` |
| `card_revenues` | index | `card_revenues_non_soldees_idx` | `card_revenues_unsettled_idx` |
| `card_sequence_enrollments` | contrainte | `card_sequence_enrollments_status_borne` | `card_sequence_enrollments_status_bounds` |
| `card_sequence_enrollments` | contrainte | `card_sequence_enrollments_fermeture_coherente` | `card_sequence_enrollments_closure_consistent` |
| `card_sequence_enrollments` | contrainte | `card_sequence_enrollments_progression_coherente` | `card_sequence_enrollments_progress_consistent` |
| `card_sequence_enrollments` | contrainte | `card_sequence_enrollments_motif_borne` | `card_sequence_enrollments_reason_bounds` |
| `card_sequence_enrollments` | index | `card_sequence_enrollments_actives_idx` | `card_sequence_enrollments_active_idx` |
| `cards` | contrainte | `cards_au_moins_un_rattachement` | `cards_at_least_one_placement` |
| `contacts` | index | `contacts_recherche_idx` | `contacts_search_idx` |
| `form_fields` | contrainte | `form_fields_options_objet_check` | `form_fields_options_object_check` |
| `goal_blocks` | contrainte | `goal_blocks_taille_check` | `goal_blocks_size_check` |
| `goal_links` | contrainte | `goal_links_boucle_check` | `goal_links_loop_check` |
| `mail_attachments` | contrainte | `mail_attachments_av_statut` | `mail_attachments_av_status` |
| `mail_attachments` | contrainte | `mail_attachments_sha256_forme` | `mail_attachments_sha256_format` |
| `mail_attachments` | contrainte | `mail_attachments_taille_positive` | `mail_attachments_size_positive` |
| `mail_attachments` | contrainte | `mail_attachments_nom_borne` | `mail_attachments_name_bounds` |
| `mail_attachments` | contrainte | `mail_attachments_chemin_sans_nom` | `mail_attachments_path_without_name` |
| `mail_attachments` | contrainte | `mail_attachments_content_id_borne` | `mail_attachments_content_id_bounds` |
| `mail_attachments` | index | `mail_attachments_texte_a_extraire_idx` | `mail_attachments_text_to_extract_idx` |
| `mail_drafts` | contrainte | `mail_drafts_to_bornes` | `mail_drafts_to_bounds` |
| `mail_drafts` | contrainte | `mail_drafts_cc_bornes` | `mail_drafts_cc_bounds` |
| `mail_drafts` | contrainte | `mail_drafts_bcc_bornes` | `mail_drafts_bcc_bounds` |
| `mail_drafts` | contrainte | `mail_drafts_subject_bornes` | `mail_drafts_subject_bounds` |
| `mail_drafts` | contrainte | `mail_drafts_body_bornes` | `mail_drafts_body_bounds` |
| `mail_drafts` | contrainte | `mail_drafts_sent_coherent` | `mail_drafts_sent_consistent` |
| `mail_drafts` | contrainte | `mail_drafts_discarded_coherent` | `mail_drafts_discarded_consistent` |
| `mail_drafts` | contrainte | `mail_drafts_attachments_forme` | `mail_drafts_attachments_format` |
| `mail_drafts` | index | `mail_drafts_file_personne` | `mail_drafts_file_person` |
| `mail_drafts` | index | `mail_drafts_affaire` | `mail_drafts_card` |
| `mail_folder_map` | contrainte | `mail_folder_map_entite` | `mail_folder_map_entity` |
| `mail_folder_map` | contrainte | `mail_folder_map_chemin_demande` | `mail_folder_map_requested_path` |
| `mail_folder_map` | contrainte | `mail_folder_map_chemin_reel` | `mail_folder_map_actual_path` |
| `mail_folder_map` | contrainte unique (+ son index) | `mail_folder_map_unicite` | `mail_folder_map_unique` |
| `mail_folder_map` | index | `mail_folder_map_entite_idx` | `mail_folder_map_entity_idx` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_label_borne` | `mail_inbound_accounts_label_bounds` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_host_borne` | `mail_inbound_accounts_host_bounds` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_port_borne` | `mail_inbound_accounts_port_bounds` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_securite` | `mail_inbound_accounts_security` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_username_borne` | `mail_inbound_accounts_username_bounds` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_statut` | `mail_inbound_accounts_status` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_erreur_code` | `mail_inbound_accounts_error_code` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_backfill_borne` | `mail_inbound_accounts_backfill_bounds` |
| `mail_inbound_accounts` | contrainte | `mail_inbound_accounts_watch_folders_non_vide` | `mail_inbound_accounts_watch_folders_not_empty` |
| `mail_inbound_accounts` | index | `mail_inbound_accounts_systeme_unique` | `mail_inbound_accounts_system_unique` |
| `mail_inbound_accounts` | index | `mail_inbound_accounts_personnelle_unique` | `mail_inbound_accounts_personal_unique` |
| `mail_label_evaluations` | index | `mail_label_evaluations_dues_idx` | `mail_label_evaluations_due_idx` |
| `mail_labels` | index | `mail_labels_nom_unique` | `mail_labels_name_unique` |
| `mail_message_labels` | contrainte | `mail_message_labels_retrait_manuel` | `mail_message_labels_removal_manual` |
| `mail_message_labels` | index | `mail_message_labels_filtre_idx` | `mail_message_labels_filter_idx` |
| `mail_message_occurrences` | index | `mail_occurrences_compte_idx` | `mail_occurrences_account_idx` |
| `mail_messages` | contrainte | `mail_messages_classement_coherent` | `mail_messages_classification_consistent` |
| `mail_messages` | contrainte | `mail_messages_body_skip_coherent` | `mail_messages_body_skip_consistent` |
| `mail_messages` | contrainte unique (+ son index) | `mail_messages_dedoublonnage` | `mail_messages_dedup` |
| `mail_messages` | index | `mail_messages_cle_fil_idx` | `mail_messages_thread_key_idx` |
| `mail_messages` | index | `mail_messages_recherche_idx` | `mail_messages_search_idx` |
| `mail_messages` | index | `mail_messages_corbeille_idx` | `mail_messages_trash_idx` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_port_borne` | `mail_outbound_identities_port_bounds` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_label_borne` | `mail_outbound_identities_label_bounds` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_host_borne` | `mail_outbound_identities_host_bounds` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_securite` | `mail_outbound_identities_security` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_username_borne` | `mail_outbound_identities_username_bounds` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_statut` | `mail_outbound_identities_status` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_erreur_code` | `mail_outbound_identities_error_code` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_quota_borne` | `mail_outbound_identities_quota_bounds` |
| `mail_outbound_identities` | contrainte | `mail_outbound_identities_signature_borne` | `mail_outbound_identities_signature_bounds` |
| `mail_outbound_identities` | index | `mail_outbound_identities_defaut_personne` | `mail_outbound_identities_default_person` |
| `mail_outbound_identities` | index | `mail_outbound_identities_defaut_service` | `mail_outbound_identities_default_service` |
| `mail_outbox` | contrainte | `mail_outbox_statut` | `mail_outbox_status` |
| `mail_outbox` | contrainte | `mail_outbox_destinataire` | `mail_outbox_recipient` |
| `mail_outbox` | contrainte | `mail_outbox_corps` | `mail_outbox_body` |
| `mail_outbox` | contrainte | `mail_outbox_tentatives` | `mail_outbox_attempts` |
| `mail_outbox` | contrainte unique (+ son index) | `mail_outbox_identifiant_unique` | `mail_outbox_identifier_unique` |
| `mail_outbox` | contrainte | `mail_outbox_card_par_kind` | `mail_outbox_card_per_kind` |
| `mail_outbox` | index | `mail_outbox_a_envoyer_idx` | `mail_outbox_to_send_idx` |
| `mail_sequence_steps` | contrainte | `mail_sequence_steps_position_borne` | `mail_sequence_steps_position_bounds` |
| `mail_sequence_steps` | contrainte | `mail_sequence_steps_delai_borne` | `mail_sequence_steps_delay_bounds` |
| `mail_sequences` | contrainte | `mail_sequences_name_borne` | `mail_sequences_name_bounds` |
| `mail_templates` | contrainte | `mail_templates_name_borne` | `mail_templates_name_bounds` |
| `mail_templates` | contrainte | `mail_templates_subject_borne` | `mail_templates_subject_bounds` |
| `mail_templates` | contrainte | `mail_templates_body_borne` | `mail_templates_body_bounds` |
| `mail_thread_snoozes` | contrainte | `mail_thread_snoozes_cle_non_blanche` | `mail_thread_snoozes_key_not_blank` |
| `mail_trash_moves` | index | `mail_trash_moves_a_faire_idx` | `mail_trash_moves_to_do_idx` |
| `notifications` | index | `notifications_recipient_id_non_lues_idx` | `notifications_recipient_id_unread_idx` |
| `organizations` | index | `organizations_recherche_idx` | `organizations_search_idx` |
| `track_moves` | index | `track_moves_depart_idx` | `track_moves_departure_idx` |
| `webhook_deliveries` | contrainte | `webhook_deliveries_prochain_essai` | `webhook_deliveries_next_attempt` |
| `webhook_deliveries` | index | `webhook_deliveries_dues` | `webhook_deliveries_due` |
| `webhook_deliveries` | index | `webhook_deliveries_historique` | `webhook_deliveries_history` |
| `webhook_endpoints` | contrainte | `webhook_endpoints_channel_sans_contacts` | `webhook_endpoints_channel_without_contacts` |
| `webhook_endpoints` | index | `webhook_endpoints_espace` | `webhook_endpoints_workspace` |
| `workspace_members` | contrainte | `workspace_members_garder_admin` | `workspace_members_keep_admin` |
| `workspaces` | contrainte | `workspaces_timezone_valide` | `workspaces_timezone_valid` |
