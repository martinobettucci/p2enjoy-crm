# Spécification — les fonctions publiques restantes en anglais, de bout en bout (`INC-286` lot 6)

*Écrite le 2026-11-30, avant le code, par la session `p2enjoy-crm-06` (4891a451), après la livraison du lot 4 (décision 1094). Unité : `docs/BACKLOG.md`, **Lot L**. Plan : `docs/INCONSISTENCY_REPORT.md` INC-286, ligne 6. Règles : `docs/DAT.md` §12 bis (règles 2, 3 et 10). Précédents : lot 1 (`docs/SPEC-mcp.md`), lot 2 (`docs/SPEC-plateforme.md`), lot 3 (`docs/SPEC-temps.md` §12), lot 4 (`docs/SPEC-ia.md` §18).*

> **Statut : implémentée et vérifiée en développement (décisions 1125, 1147 et 1159) ; reste la livraison.** La migration est la **`0216`** (la `0215` est celle d'`INC-393`, la `0217` celle du lot 7) ; le relevé complet du T1 a ajouté quatre éléments à la liste (§10). Les noms de la §3 sont **retenus par le responsable, sans relecture préalable** (2026-12-01, décision 1107) ; la table de correspondances reste la **source unique** (§9, T1 ; `scripts/lib/fonctions-anglais-noms.txt`). Les harnais qui rejouent une migration passée la rejouent à travers `scripts/lib/rejeu_renomme.py` (§6).

## 1. Ce que l'unité fait, et ce qu'elle ne fait pas

**Elle fait** : renommer **toutes les fonctions publiques (`/rpc`) encore nommées en français** — leurs **paramètres**, les **colonnes de ce qu'elles rendent**, les **valeurs** qu'elles rendent quand une valeur est un nom du domaine — et les **cinq colonnes calculées** que PostgREST expose (`ecriture_permise`, `edition_permise`, `administration_permise`, `reel_saisissable`, `recette_saisissable`, règle 2 de §12 bis) ; puis **tout ce qui les emploie, de bout en bout** (règle 10 : « jamais un domaine à demi converti, ni deux vocabulaires pour un même mot ») : la webapp, le service `mail-sync` (**son image est livrée dans le même lot**), le service `mcp` (**son image aussi**), les fonctions edge, le seed, les scripts, les tests (pgTAP, unitaires, API, interface, manuel), les documents.

**Elle ne fait pas** :
- les **codes d'erreur** (`reserve_aux_administrateurs`, `paliers_requis`…) : **lot 7** (`Lot M`) — les corps de ces fonctions les lèvent encore ; ils ne changent pas ici ;
- les fonctions **internes** (`app.*`) et les déclencheurs : lot 8 ; les **politiques RLS** : lot 9 ; le **code applicatif** : lot 10 ;
- la session et l'admission (`ouvrir_session_*`, `lire_session_serveur`, `renouveler_session_serveur`, `fermer_session_serveur`, `inscrire_attente`, `journaliser_refus_admission`) : **lot 5** (p2enjoy-crm-30, migration `0214`) ;
- les **colonnes de tables** encore françaises (par exemple `mail_sequence_steps.delai_jours`) : elles ne figurent pas dans le plan de ce lot ; **relevées en §7** pour arbitrage, jamais renommées au passage.

## 2. Le relevé (catalogue de développement à la `0213`, 2026-11-30)

Trente-six noms de fonctions publiques françaises ou mixtes, dont **quatre surcharges** de `ecriture_permise` (sur `cards`, `channels`, `card_placements`, `goal_boards`) — **quarante signatures**. Relevées au catalogue (`pg_proc`, `pg_get_function_identity_arguments`, `pg_get_function_result`) **et au code** (consommateurs : décompte par zone, occurrences de chaque nom, hors historique `supabase/migrations/` et documents) :

| Famille | Fonctions | Consommateurs principaux (occurrences hors docs et migrations) |
|---|---|---|
| **Affaires et analytique** | `creer_affaire`, `cards_figees`, `entonnoir_conversion`, `rentabilite_affaires`, `recherche_globale`, `mentionnables` | webapp, e2e (41 pour `creer_affaire`), pgTAP (59 pour `recherche_globale`), scripts, **mcp** (9 pour `creer_affaire`) |
| **Workflows** | `occupation_du_workflow`, `previsualiser_exigence`, `creer_workflow_de_depart` | webapp, **fonction edge `ai`** (`occupation_du_workflow`), mcp, seed |
| **Droits et espaces** | `acces_effectif_membre`, `mon_role_espace`, `definir_preference_notification` | webapp, pgTAP, e2e |
| **Colonnes calculées** | `ecriture_permise` ×4, `edition_permise`, `administration_permise`, `reel_saisissable`, `recette_saisissable`, `outbox_gestes_permis` | **webapp (58 pour `ecriture_permise`)**, e2e (26), **mcp (11)**, pgTAP, seed (8 pour `reel_saisissable`) |
| **Séquences de relance** | `armer_sequence_relance`, `interrompre_sequence_relance`, `reordonner_paliers_sequence` | webapp, pgTAP, scripts, mcp |
| **Modèles d'emails** | `rendre_modele_email`, `mail_template_variables_espace` | webapp, pgTAP (33), scripts |
| **Messagerie (`mail-sync`)** | `chemin_dossier_card`, `chemin_dossier_entite`, `dossiers_a_renommer`, `mail_folder_map_reparenter`, `classer_message_automatiquement`, `marquer_message_range`, `messages_a_ranger`, `etat_messagerie` | **mail-sync** (appels RPC), webapp, scripts |
| **Envoi (`mail-sync`)** | `reserver_envois`, `marquer_envoi_reussi`, `marquer_envoi_echoue`, `reprogrammer_envoi`, `reprendre_envois_orphelins`, `depots_envoi_abandonnes` | **mail-sync**, pgTAP, mcp |

**Le périmètre de ce que le lot touche, mesuré** : quelques centaines de lignes de code hors documents et plus d'un millier de références en pgTAP, scripts et E2E — **le plus gros lot du plan après le lot 4**. Aucune de ces fonctions ne porte de donnée française en valeur **sauf** `recherche_globale` (`objet` : `affaire`, `contact`, `organisation`) et `acces_effectif_membre` (`objet`, `acces_pose`, `acces_effectif`) ; le relevé des littéraux des corps ne trouve aucun autre mot de domaine français (les clés `prospection`, `relance`, `perdu` de `creer_workflow_de_depart` sont des **données** du workflow de départ, pas des contrats : elles ne changent pas).

## 3. Les correspondances (propositions, à relire)

### 3.1 Les fonctions (règle 3 : un geste `<verbe>_<objet>`, une lecture par ce qu'elle rend)

| Avant | Après | Remarque |
|---|---|---|
| `creer_affaire(p_channel, p_titre, p_template)` | `create_card(p_channel, p_title, p_template)` | « affaire » est le mot de l'interface ; en base la table est `cards` |
| `cards_figees()` | `stale_cards()` | l'exemple de la règle 3 |
| `entonnoir_conversion()` | `conversion_funnel()` | |
| `rentabilite_affaires(p_debut, p_fin, p_card)` | `card_profitability(p_from, p_to, p_card)` | `p_from`, `p_to` : comme `valued_time` (lot 3) |
| `recherche_globale(p_terme, p_limite)` | `global_search(p_term, p_limit)` | |
| `mentionnables(card_id)` | `mentionable_people(card_id)` | |
| `occupation_du_workflow(p_workflow)` | `workflow_occupancy(p_workflow)` | lue par la fonction edge `ai` |
| `previsualiser_exigence(p_field_id, p_step_id, p_transition_id)` | `preview_requirement(…)` | voisine de `preview_common_field_requirement` |
| `creer_workflow_de_depart(p_workspace)` | `create_starter_workflow(p_workspace)` | |
| `acces_effectif_membre(p_ws, p_user)` | `effective_member_access(p_ws, p_user)` | |
| `mon_role_espace(ws)` | `my_workspace_role(ws)` | |
| `definir_preference_notification(p_type, p_in_app)` | `set_notification_preference(p_type, p_in_app)` | |
| `armer_sequence_relance(p_placement, p_sequence_id, p_identity_id)` | `arm_follow_up_sequence(…)` | « relance » = *follow-up* (la table est `card_sequence_enrollments`) |
| `interrompre_sequence_relance(p_enrollment_id)` | `stop_follow_up_sequence(p_enrollment_id)` | |
| `reordonner_paliers_sequence(p_sequence_id, p_paliers)` | `reorder_sequence_steps(p_sequence_id, p_steps)` | la table des paliers est `mail_sequence_steps` |
| `rendre_modele_email(p_template_id, p_card_id, p_contact_id, p_identity_id, p_placement_id)` | `render_email_template(…)` | |
| `mail_template_variables_espace(p_workspace)` | `mail_template_workspace_variables(p_workspace)` | |
| `chemin_dossier_card(p_card_id)` | `card_folder_path(p_card_id)` | |
| `chemin_dossier_entite(p_type, p_id)` | `entity_folder_path(p_type, p_id)` | |
| `dossiers_a_renommer(p_account_id)` | `folders_to_rename(p_account_id)` | |
| `mail_folder_map_reparenter(p_account_id, p_ancien_prefixe, p_nouveau_prefixe)` | `mail_folder_map_reparent(p_account_id, p_old_prefix, p_new_prefix)` | |
| `classer_message_automatiquement(p_message_id, p_in_reply_to, p_references)` | `auto_classify_message(…)` | voisine de `classify_message` |
| `marquer_message_range(p_message_id)` | `mark_message_filed(p_message_id)` | « rangé dans le dossier de sa card » |
| `messages_a_ranger(p_account_id)` | `messages_to_file(p_account_id)` | |
| `etat_messagerie()` | `mailbox_status()` | |
| `reserver_envois(p_limite)` | `claim_outbound_emails(p_limit)` | `claim_*` : `claim_attachment_texts`, `claim_label_evaluations` |
| `marquer_envoi_reussi(p_outbox_id, p_rfc822_message_id, p_references, p_pieces)` | `mark_outbound_email_sent(p_outbox_id, p_rfc822_message_id, p_references, p_parts)` | |
| `marquer_envoi_echoue(p_outbox_id, p_code)` | `mark_outbound_email_failed(p_outbox_id, p_code)` | |
| `reprogrammer_envoi(p_outbox_id, p_code, p_delai_secondes)` | `reschedule_outbound_email(p_outbox_id, p_code, p_delay_seconds)` | |
| `reprendre_envois_orphelins(p_seuil_minutes)` | `resume_orphaned_outbound_emails(p_threshold_minutes)` | |
| `depots_envoi_abandonnes(p_age)` | `abandoned_outbound_uploads(p_age)` | |

### 3.2 Les colonnes calculées (PostgREST : `?select=…`, `.select('…')`)

| Avant (table) | Après | Remarque |
|---|---|---|
| `ecriture_permise` (`cards`, `channels`, `card_placements`, `goal_boards`) | `is_writable` | une notion, un nom, quatre surcharges |
| `edition_permise` (`workspaces`) | `is_editable` | |
| `administration_permise` (`workspaces`) | `is_administrable` | |
| `reel_saisissable` (`card_costs`) | `is_actual_writable` | le droit d'écrire le réel de la ligne |
| `recette_saisissable` (`card_revenues`) | `is_writable` | une ligne de recette |
| `outbox_gestes_permis` (`mail_outbox`) | `is_manageable` | annuler ou réessayer l'envoi |

### 3.3 Les colonnes rendues (règle 2)

| Fonction | Avant → Après |
|---|---|
| `stale_cards` | `seuil_jours` → `threshold_days` ; `jours_dans_etape` → `days_in_step` ; `retard_jours` → `days_overdue` |
| `conversion_funnel` | `affaires` → `cards_count` ; `affaires_sans_montant` → `cards_without_amount` ; `affaires_sans_probabilite` → `cards_without_probability` ; `montant` → `amount` ; `montant_pondere` → `weighted_amount` |
| `card_profitability` | `archivee` → `is_archived` ; `recettes_prevues` → `planned_revenues` ; `recettes_reelles` → `actual_revenues` ; `lignes_recette` → `revenue_lines` ; `lignes_recette_sans_reel` → `revenue_lines_without_actual` ; `couts_prevus` → `planned_costs` ; `couts_reels` → `actual_costs` ; `lignes_cout` → `cost_lines` ; `lignes_cout_sans_reel` → `cost_lines_without_actual` ; `personnel` → `staff_cost` ; `minutes_non_valorisees` → `unvalued_minutes` |
| `global_search` | `objet` → `kind` (valeurs `affaire`, `contact`, `organisation` → `card`, `contact`, `organization`) ; `titre` → `title` ; `sous_titre` → `subtitle` ; `extrait` → `excerpt` ; `rang` → `rank` |
| `effective_member_access` | `objet` → `kind` ; `nom` → `name` ; `archive` → `is_archived` ; `acces_pose` → `granted_access` ; `acces_effectif` → `effective_access` ; `lisible_par_un_channel` → `is_readable_by_a_channel` |
| `preview_requirement` | `sur_place` → `in_step` ; `a_l_entree` → `entering` |
| `render_email_template` | `variables_nulles` → `null_variables` |
| `folders_to_rename` | `profondeur` → `depth` ; `nouveau_chemin` → `new_path` |
| `mailbox_status` | `en_attente` → `pending_count` ; `en_echec` → `failed_count` |

*Les valeurs de `acces_pose` et `acces_effectif`, et le contenu de `kind` de `effective_member_access`, sont relevés **dans le corps** à la première tranche (le relevé des littéraux n'en trouve pas de français : à confirmer sur les données, §6).*

## 4. La migration `0216` — le dessin

**Numéro** : **`0216`** (la `0215` est celle d'`INC-393`, poussée par `dd` le 2026-12-01 ; la `0217` est celle du lot 7) — posé **après synchronisation** (jamais avant). **Une transaction**, **rejouable** (garde d'ensemble R3, `docs/SPEC-test-harness.md` §3.24), **inverse hors du runner**, conformément au modèle du lot 4 :
1. **Relève et refus** : les valeurs de `kind` et les clés inconnues lèvent `inc286_valeur_inconnue` (le même refus franc).
2. **Fonctions** : `alter function … rename to …` quand seul le **nom** change (les dépendants — politiques, colonnes calculées, vues — suivent) ; **drop + create** avec **reprise des privilèges relevés au catalogue** quand un **paramètre** ou une **colonne rendue** change (PostgreSQL refuse `create or replace` qui change un nom de paramètre ou de colonne rendue). Chaque fonction repose son **commentaire**.
3. **Colonnes calculées** : la fonction est renommée ; la surcharge `(cards)` → `is_writable(cards)` est la **même signature** que les trois autres : relevé des dépendances (`pg_depend`) à la première tranche.
4. **Corps de fonctions** qui appellent une fonction renommée (les fonctions de `app.*` du lot 8 restent françaises ailleurs, mais **leurs appels** aux noms nouveaux suivent) : repris au corps, comme au lot 4 (`create or replace`, signature inchangée).
5. **Valeurs** : `global_search.kind` ; garde finale `inc286_ancien_nom` (un corps ou une signature qui porte encore un ancien nom).
6. **Aucune donnée stockée** n'est touchée (aucune table ne porte ces noms) : la migration est un **renommage de contrat**, comme le lot 3.

**La livraison** (contrat de déploiement, à écrire avec la migration) : la migration, **les images `mail-sync` et `mcp`** recréées, la webapp, les fonctions edge — **dans une même fenêtre**, dans cet ordre ; **entre la migration et la recréation des images**, les appels `mail-sync` (envoi, classement, rangement) échouent en `404` (la fonction n'existe plus sous l'ancien nom) : les envois restent `queued`, **rien n'est perdu** — la même discipline que le lot 4 pour la passe des pastilles.

## 5. Les consommateurs — le balayage de bout en bout (règle 10 et leçon de la décision 1091)

La leçon du lot 4 : **un convertisseur par noms ne voit ni une URL, ni une valeur de donnée, ni un mot lu dans un texte**. Pour ce lot, les formes à balayer sont **explicitement** :
- les **appels** `supabase.rpc('creer_affaire', …)`, `.rpc(…)` de `mail-sync` et du service `mcp` (`/rest/v1/rpc/<nom>`), les **URL** `/rpc/<nom>` des scripts et des E2E (**un nom dans une URL est un contrat**, §3 de la décision 1091) ;
- les **paramètres nommés** des appels (`{ p_titre: … }`, `json={"p_debut": …}`), les **colonnes rendues** lues par clé (`ligne.seuil_jours`) et les **colonnes calculées** dans `select=` (`select=id,ecriture_permise`) et dans les types générés (`database.types.ts`, régénéré après la migration) ;
- les **tableaux de types** de PostgREST (`Database['public']['Functions']`), les **noms de fonction dans les politiques et pgTAP** (`has_function_privilege('anon', 'public.creer_affaire(…)')`), les listes de **fonctions « introuvable »** du garde de `0016`/`0133` (compte des fonctions refusant l'inconnu) ;
- les **valeurs** (`kind` de la recherche) et leurs traductions i18n ;
- les **documents** : SCHEMA, DAT, SPEC-* ; les journaux conservent l'historique.

**Une garde de clôture par balayage**, sur le modèle de `scripts/verify-ia-anglais.sh` (**nouvelle**, `scripts/verify-fonctions-anglais.sh`, ou le script du lot 4 **généralisé** à une table de correspondances par lot — décision de la première tranche) : le **catalogue** (noms, paramètres, colonnes rendues, corps, privilèges conservés) **et** les fichiers (appels RPC, paramètres nommés, `select=`, URL, littéraux de valeur) ; rouge sur l'ancien état, verte à la clôture.

## 6. Preuves

- **Rouge avant** : la garde de clôture et le pgTAP du lot sont écrits **avant** la migration et rouges contre l'ancien état.
- **Répétition sur copie jetable** de la base de développement (jamais la base partagée) : la migration appliquée, **rejouée sans effet**, **son inverse identique à l'octet** (schéma public et `app`) ; les **privilèges** de chaque fonction renommée **identiques** à ceux d'avant ; les **commentaires** conservés.
- **pgTAP** : chaque nouveau nom existe, aucun ancien ne subsiste, **les privilèges sont ceux d'avant** (`anon` refusé, `authenticated` selon la fonction, `service_role` pour les fonctions de `mail-sync`), chaque colonne calculée rend la même valeur qu'avant (comparée au prédicat des politiques) ; les suites existantes (plusieurs dizaines de fichiers : `creer_affaire` 33, `recherche_globale` 59, `cards_figees` 45 références) sont **converties**.
- **Unitaires** : webapp (Vitest), `mail-sync` (pytest), `mcp` (pytest) ; types régénérés propres ; **aucun ancien nom dans aucun jeu de test**.
- **API et interface** : chaque fonction par **requête directe** (jetons réels : l'accès refusé comme avant), puis à la souris et au clavier pour les écrans qui les emploient (board, liste, recherche, rentabilité, fiche, séquences, modèles d'emails, réglages) ; **captures observées, identiques à l'œil** (renommage pur).
- **La fenêtre sur la pile réelle** (la leçon de la décision 1091 — la garde ne s'y substitue pas) : migration par le vrai runner, **images `mail-sync` et `mcp` recréées**, `functions` rejouée, **un envoi d'email réel par le véritable mécanisme local** (Stalwart) pour prouver `claim_outbound_emails`/`mark_outbound_email_sent` de bout en bout, **un classement et un rangement** de message (`auto_classify_message`, `mark_message_filed`), `verify-mcp.sh`, `verify-mail*`, puis le seed rejoué.
- **Onglet ancien** : une webapp d'avant ouverte pendant la fenêtre voit ses appels `rpc/<ancien nom>` refusés en `404` (écrans « erreur » habituels, **aucune écriture n'aboutit**) ; **observé en développement avant la livraison**.

## 7. Écarts relevés, hors lot (arbitrage du responsable)

- **Colonnes de tables encore françaises** relevées en passant : `mail_sequence_steps.delai_jours` (et d'autres, à relever au catalogue par un balayage `information_schema.columns`) : **hors de ce lot**, inscrites au plan par le responsable comme **un lot nouveau, le lot 7 bis** (`Lot N`, après le lot 7 ; décision 1107).
- **Surcharges** de `ecriture_permise` : si PostgREST refusait la même colonne calculée sur quatre tables après le renommage, la proposition `is_writable` se scinderait par table (`is_card_writable`…) ; **mesuré à la première tranche** sur la pile.

## 8. Décisions de cette spécification, à relire

1. **Le périmètre est « tout »** (règle 10) : les 36 noms, leurs paramètres, leurs colonnes rendues, les cinq colonnes calculées **et** tous les consommateurs, **images `mail-sync` et `mcp` comprises**, en **une** migration et **une** livraison. **Rejeté** : une migration par famille (deux vocabulaires pour un même mot entre deux livraisons ; plusieurs fenêtres sur la pile partagée) ; reporter les paramètres et les colonnes rendues au lot 10 (ce sont des **contrats**, PostgREST les expose).
2. **« affaire » → `card`, « relance » → `follow_up`, « palier » → `step`, « envoi » → `outbound_email`** : le vocabulaire de la base (`cards`, `card_sequence_enrollments`, `mail_sequence_steps`, `mail_outbox`) — **à relire** : ce sont des choix de la spécification.
3. **Les colonnes calculées prennent `is_*`** (règle 2) et **une seule** (`is_writable`) pour quatre tables ; si PostgREST l'interdit, la scission par table (§7).
4. **Les noms de paramètres changent avec les fonctions** (`p_titre` → `p_title`) : un paramètre nommé est un contrat (PostgREST et les appels `rpc` en passent par nom).
5. **Le lot 7 (codes d'erreur) vient après** : les corps lèvent encore des codes français ; la migration **ne les touche pas**, la garde de clôture du lot 6 **ne les balaie pas** (elle les nomme en exclusion).
6. **Connecteur MCP** (`CLAUDE.md`, « Toute fonctionnalité pose la question du connecteur MCP ») : **les deux questions ne se posent pas** — aucune fonctionnalité nouvelle ni modifiée, aucune famille nouvelle (précédents des lots 1 à 5). **Le service `mcp` est impacté** : il appelle plusieurs des fonctions renommées (`creer_affaire`, `cards_figees`, `armer_sequence_relance`, `previsualiser_exigence`, `recherche_globale`, `rentabilite_affaires`, les colonnes calculées…) et lit des colonnes calculées ; **son image est livrée dans le même lot**, comme au lot 3.

## 9. Tranches

| Tranche | Contenu |
|---|---|
| **T1** | Le **relevé complet au catalogue et au code** (le balayage de §5 ; le tableau de toutes les occurrences) ; la table de correspondances en **source unique** (`scripts/lib/…-noms.txt`) ; la **garde de clôture rouge** sur l'ancien état ; la migration `0215` et son inverse, **répétées sur copie jetable** (privilèges, commentaires, rejeu, inverse identique) ; le pgTAP du lot, rouge avant. |
| **T2** | Les consommateurs : `mail-sync`, `mcp`, la webapp (appels, `select=`, types générés), les fonctions edge, le seed, les scripts, les tests ; les types régénérés ; la **fenêtre sur la pile réelle** (§6) ; la garde **verte**. |
| **T3** | Les documents vivants, le contrat de déploiement (**un geste de production** : sauvegarde, migration, **images `mail-sync` et `mcp` recréées**, fonctions edge, webapp, constat), le changelog, le backlog. |

## 10. Le relevé complet du T1 — ce que la liste de la §2 n'avait pas nommé (2026-12-01)

Le **relevé complet** que la première tranche prescrit (catalogue **après** migration : *tous* les noms de fonctions publiques, *tous* leurs paramètres et *toutes* leurs colonnes rendues) a trouvé **quatre éléments français que le relevé par nom de fonction n'avait pas vus**. Aucun mélange n'est toléré dans le domaine (décisions 1076 et 1077, règle 10) : ils entrent dans **le même lot**, sous les mêmes règles, et la garde de clôture les nomme.

| Élément | Avant | Après | Pourquoi |
|---|---|---|---|
| **Fonction** | `inbox_arborescence(p_workspace_id, p_only_me)` | `inbox_tree(p_workspace_id, p_only_me)` | `arborescence` est un mot français ; la fonction rend le **dossier** de l'inbox par affaire (« arbre ») ; ses voisines sont `inbox_messages`, `inbox_hidden_counts`, `inbox_bulk_*` |
| **Colonne rendue** de cette fonction | `nombre` | `message_count` | le compte de messages du dossier ; `unread_count` (déjà anglais) est son voisin, `message_count` existe déjà ailleurs dans le contrat |
| **Paramètre** | `search_hidden_mail_counts(p_terme)` | `search_hidden_mail_counts(p_term)` | **le nom de la fonction est déjà anglais**, son paramètre est resté français — le **même mot** que `global_search(p_term)` ; la migration la recrée sous le **même nom** (`drop` puis `create` : PostgreSQL refuse `create or replace` qui change un nom de paramètre) |
| **Valeur** de `global_search.kind` | `commentaire` | `comment` | la colonne rend **cinq** valeurs et la §3.3 n'en nommait que trois : `affaire`→`card`, `contact`→`contact`, `organisation`→`organization`, **`commentaire`→`comment`**, `message`→`message` (identique) ; **une colonne ne mélange pas deux langues** |

**Fonctions appelantes reprises au corps** : à la liste des sept s'ajoute `public.inbox_unread_by_workspace(boolean)` (elle appelle `inbox_arborescence`) — **huit** reprises ; et **trois commentaires** de fonctions hors lot qui citaient un ancien nom (`app.relancer_cards_figees`, `search_hidden_mail_counts`, `inbox_unread_by_workspace`) sont reposés au nom nouveau (les corps de `app.relancer_cards_figees` et de `search_hidden_mail_counts` ne changent pas ou changent par leur paramètre). **Quarante-deux signatures** sont donc recréées (quarante et une renommées, une au nom inchangé).

**Ce qui reste français, par décision de cette spécification** : les **clés `seuil_jours` et `retard_jours`** de la **charge** des événements `stalled` (une **donnée stockée**, écrite par `app.relancer_cards_figees` et lue par la webapp et le connecteur MCP) : les convertir est une **migration de données**, hors de ce lot ; **relevées** pour le lot de données (§7).

**Le connecteur MCP** : les **valeurs** que l'outil de recherche rend (`kind` : `card`, `comment`, `organization`…) suivent celles de la base — une **conséquence du renommage**, pas une fonctionnalité ; elle est notée dans `docs/SPEC-mcp.md` (§9.2) et dans le contrat de déploiement (**l'image `mcp` est recréée dans la même fenêtre**).
