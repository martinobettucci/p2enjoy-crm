# Spécification — `INC-286` lot 7 : les codes d'erreur en anglais

*Écrite le 2026-12-01 par la session `p2enjoy-crm-30` (d5b44a2d), **avant tout code** (`CLAUDE.md` §5), à la demande de la
session de livraison (c2). Unité : `docs/BACKLOG.md` « Lot M — `INC-286` lot 7 ». Documents liés : `docs/DAT.md` §12 bis (règles 5
et 10), `docs/SPEC-fonctions-publiques-anglais.md` (le lot 6, modèle de méthode), `docs/JOURNAL.md` décisions 1076 (jamais un
domaine à demi converti), 1091 (« une URL, une valeur de donnée, un mot lu dans un texte ne sont pas des identifiants »), 1107
(le plan d'`INC-286`), 1118 (cette spécification), **1119 (les réponses du responsable, §4), 1120 (leur mise en œuvre)**.*

## 1. Ce que le lot fait, et ce qu'il ne fait pas

`docs/DAT.md` §12 bis règle 5 : un **code d'erreur** est écrit en anglais, `<objet>_<état>` ; **le code est un contrat**, le message
lu par la personne est une traduction de la webapp. Le plan d'`INC-286` (décision 1107) inscrit ce lot **après le lot 6** et en donne la
mesure d'origine : « les ~35 codes français ou mixtes » et « les messages d'exception partagés » que le lot 4 lui a laissés
(`authentification requise`, `workflow archive`).

**Le lot 6 ne change aucun code d'erreur** (confirmé par sa session, p2enjoy-crm-06 : la `0215` ne modifie aucun `raise exception` ;
tous les codes levés par les 36 fonctions renommées restent tels quels et **comptent pour ce lot**). **Le lot 7 n'ouvre donc aucun
chantier avant la livraison du lot 6** : cette spécification est écrite maintenant, son code après.

Ce lot ne touche ni aux noms de fonctions, de colonnes ou de valeurs (lots 1 à 6 et 7 bis), ni aux **textes affichés** (les traductions
de la webapp restent en français : seul le code qui les sélectionne change), ni aux noms des contraintes `check` et des index.

## 2. Le relevé (mesuré le 2026-12-01 sur le catalogue de la base de développement et sur les sources)

**Méthode.** Le catalogue (`pg_proc`, schémas `public` et `app`) est lu **tel que la base le sert** (les migrations successives
redéfinissent les fonctions : seule la définition courante compte). Un code est levé par l'une de deux formes : `raise exception '<code>'`
(256 littéraux distincts dans 181 corps de fonction) ou `perform app.raise_http_error(<statut>, '<code>')` (29 codes dans 57 corps, un
refus d'accès rendu en 404/403 par PostgREST). Aucune autre forme (`raise exception using`, `raise sqlstate` hors l'assistant) n'est
employée. Les bruts du relevé sont gardés hors dépôt (`/var/tmp/p2enjoy-crm-30/inc286-l7/`) et **refaits à la tranche T1**, qui est le relevé
qui fait foi : la base de développement d'un autre poste ou d'un autre jour peut en différer.

**Trois familles se distinguent, et la première seule est celle du plan d'origine.**

### 2.1 Famille A — codes de forme `snake_case`, français ou mixtes : 34 codes, 33 corps de fonction

*Plan d'origine (« ~35 codes »). Consommateurs : webapp (tables de traduction), e2e, pgTAP, service `mcp` (4 fichiers pour
`rentabilite_reservee`).*

| Code actuel | Levé par (catalogue actuel) | Proposé | Note |
|---|---|---|---|
| `action_inconnue` | `mcp_is_allowed` | `action_unknown` | |
| `adresse_invalide` | `create_invitation`, `mcp_register_account`, `open_sso_session`, `platform_create_invitation` | `invalid_email_address` | `invalid_address` existe (`app.adresse_bloquable`, l'inbox) mais **autre traduction, autre traitement** : nommé, §3 |
| `comment_moderation_limitee` | `card_comments_avant_maj`, `organization_comments_before_update` | `comment_moderation_limited` | pendant de `activity_moderation_limited` |
| `confirmation_incorrecte` | `platform_delete_workspace` | `workspace_confirmation_mismatch` | `confirmation_mismatch` existe (RGPD, déplacement de track) mais **autre traduction** : nommé, §3 |
| `delai_invalide` | `reprogrammer_envoi` | `invalid_delay` | |
| `dernier_superadministrateur` | `platform_set_superadmin` | `last_superadmin` | pendant de `last_workspace_admin` |
| `domaine_invalide` | `app.platform_domain` | `invalid_domain` | |
| `droit_invalide` | `mcp_set_grants` | `invalid_permission` | **pas** `invalid_grant` : c'est un code OAuth du service |
| `espace_introuvable` | `raise_http_error` (1 fonction : `platform_workspace_exists`) | `platform_workspace_not_found` | `workspace_not_found` existe (export, import, `mcp`) mais **autre traduction** (`platform.refus.espaceIntrouvable`) : nommé, §3 |
| `famille_inconnue` | `mcp_is_allowed` | `family_unknown` | |
| `identifiant_invalide` / `identifiant_pris` / `identifiant_reserve` | `platform_create_workspace` | `invalid_slug` / `slug_taken` / `slug_reserved` | « identifiant » = l'identifiant d'espace ; le nom anglais est celui de la colonne (à confirmer en T1) |
| `issue_invalide` | `mcp_list_calls` | `invalid_call_outcome` | `invalid_outcome` existe (`trash_move_record`, un autre domaine) : nommé, §3 |
| `mention_destinataire_sans_acces` | `card_comment_mentions_avant_insertion`, `organization_comment_mentions_before_insert` | `mention_recipient_no_access` | |
| `motif_invalide` | `log_admission_refusal` | `invalid_reason` | |
| `nom_invalide` | `app.platform_name` | `invalid_workspace_name` | `invalid_name` existe (noms de couloirs, avec sa propre explication du `mcp`) : nommé, §3 |
| `paliers_dupliques` / `paliers_incomplets` / `paliers_requis` | `reordonner_paliers_sequence` | `sequence_steps_duplicated` / `sequence_steps_incomplete` / `sequence_steps_required` | patron de `step_mapping_*` |
| `parent_en_corbeille` | `cards_restauration_verifier_parent`, `channels_restauration_verifier_parent` | `parent_in_trash` | pendant de `target_in_trash` |
| `preference_sans_session` / `preference_type_inconnu` / `preference_valeur_absente` | `definir_preference_notification` | `preference_without_session` / `preference_type_unknown` / `preference_value_missing` | |
| `previsualisation_cible` | `previsualiser_exigence` | `invalid_preview_target` | |
| `profil_introuvable` | `raise_http_error` (4 fonctions) | `profile_not_found` | |
| `relances_job_absent` | `relancer_cards_figees` | `reminders_job_absent` | pendant de `sequences_job_absent` |
| `rentabilite_reservee` | `rentabilite_affaires` | `profitability_reserved` | service `mcp` (4 fichiers) |
| `reserve_aux_administrateurs` | `acces_effectif_membre`, `create_invitation` | `reserved_to_admins` | **existe** (4 fonctions) : fusion (§3) |
| `reserve_aux_superadministrateurs` | `app.require_superadmin` | `reserved_to_superadmins` | |
| `role_invalide` | `app.platform_role`, `create_invitation` | `invalid_role` | |
| `sub_requis` | `mcp_register_account`, `open_sso_session` | `sub_required` | |
| `workflow_hors_track` | `app.channels_verifier_workflow` | `workflow_outside_track` | |
| `workflow_portee_occupee` | `app.workflows_verifier_portee_occupee` | `workflow_scope_occupied` | |

**Les messages partagés du lot 4** : `authentification requise` (9 fonctions) → **`not_authenticated`** (le code dominant : 28 fonctions ;
`authentication_required` n'en a qu'une et est un doublon, §3) ; `workflow archive` (4 fonctions) → `workflow_archived`.

### 2.2 Famille B — messages libres en français sans accent, que les consommateurs lisent COMME des codes : 38 messages, 21 corps

*Hors du plan d'origine, **découverte du relevé**. Ce ne sont pas des phrases : ce sont des codes sans forme de code
(`raise exception 'workflow introuvable'`), et la webapp les apparie à la lettre (`entete-workflow.ts`, `administration-workflows.ts`,
`saisie-temps.ts`, `creer-affaire`…, avec leurs tests). Selon la règle 10 (« jamais deux vocabulaires pour un même mot »), les laisser
laisserait le domaine des workflows, des coûts du personnel et de la création d'affaire à moitié converti.*

| Message actuel | Levé par | Proposé |
|---|---|---|
| `aucune etape initiale` | `creer_affaire` | `no_initial_step` |
| `channel ferme` | `creer_affaire` | `channel_closed_on_create` (**`channel_closed` existe mais le `mcp` les traite autrement** : nommé, §3) |
| `channel introuvable` (par `raise_http_error`) | 1 fonction | `channel_not_found` (existe) |
| `cible de remappage absente de la version` | `plan_card_remapping` | `remap_target_missing` |
| `composition inchangee` | `publish_workflow_version` | `composition_unchanged` |
| `devise verrouillee par les recettes` | `cards_devise_verrouillee` | `currency_locked_by_revenues` |
| `ligne soldee` | `card_cost_actuals_avant` | `cost_line_settled` |
| `limite invalide` | `plan_card_remapping` | `invalid_limit` |
| `noeud archive : %` | `creer_workflow_de_depart` | `node_archived` (le détail `%` passe en `detail`) |
| `noeud de catalogue introuvable` | `restore_workflow_version` | `catalogue_node_not_found` |
| `origine de remappage inconnue` | `plan_card_remapping` | `remap_origin_unknown` |
| `personne hors de l'espace` | `staff_costs_before_insert` | `person_outside_workspace` |
| `plafond journalier` | `time_entries_enforce_cap` | `daily_cap_exceeded` |
| `plan non applicable` | `restore_workflow_version` | `plan_not_applicable` |
| `plan reserve aux administrateurs` / `publication reservee aux administrateurs` / `restauration reservee aux administrateurs` / `reserve aux administrateurs` | 4 fonctions de versions de workflows | `reserved_to_admins` (existe) : fusion, §3 |
| `reel derive` | `card_costs_reel_derive` | `actual_derived` |
| `remappage ambigu` / `remappage invalide` | `plan_card_remapping` | `remap_ambiguous` / `remap_invalid` |
| `seules les minutes d'une saisie changent` | `time_entries_set_author` | `only_minutes_editable` |
| `source introuvable` | `compare_workflow_with_source` | `source_not_found` |
| `structure modifiee depuis le plan` | `restore_workflow_version` | `structure_changed_since_plan` |
| `un reel ne change pas de ligne` | `card_cost_actuals_avant` | `actual_line_immutable` |
| `une ligne de recette ne change pas d'affaire` | `card_revenues_affaire_immuable` | `revenue_card_immutable` |
| `une version publiee est immuable` | `workflow_versions_refuser_mutation` | `published_version_immutable` |
| `version de cout immuable` | `staff_costs_refuse_update` | `cost_version_immutable` |
| `version en vigueur` | `staff_costs_before_delete` | `version_in_force` |
| `version introuvable` | `compare_workflow_versions` (3 fonctions) | `version_not_found` |
| `version retroactive` | `staff_costs_before_insert` | `version_retroactive` |
| `versions de workflows differents` | `compare_workflow_versions` | `workflow_versions_differ` |
| `workflow existant` | `creer_workflow_de_depart` | `workflow_exists` |
| `workflow introuvable` (+ 1 par `raise_http_error`) | `compare_workflow_with_source`… | `workflow_not_found` (existe) |
| `workflow non derive` / `workflow non global` | `compare_workflow_with_source`, `set_default_workflow` | `workflow_not_derived` / `default_workflow_not_global` (**`workflow_not_global` existe** — `copy_workflow_to_track` — **avec une autre explication du `mcp`** : nommé, §3) |

*(Les trois messages `new row for relation "mail_templates" violates check constraint …` et `permission denied for table card_placements` sont
des messages de PostgreSQL relevés tels quels par des fonctions : ils ne sont pas des codes de l'application et restent.)*

### 2.3 Famille C — phrases lues par la personne, levées par des déclencheurs : une douzaine

Budgets, occurrences, coûts (`le budget « % » n'existe pas`, `ce budget est clôturé : il n'accepte aucun rattachement (docs/SPEC-costs.md
§2.3)`, `une occurrence n'existe que sur un budget récurrent`…), tableaux d'objectifs (`Une flèche relie deux blocs du même tableau`), plus
des messages techniques (`email_local_part : dix tirages consécutifs…`, `node_occupied : % card(s)…`, `workflow_in_use : % channel(s)`,
`workflow_copy_mapping_incomplete: …`). Ce sont des **phrases françaises dans le contrat** : la règle 5 veut un code et la traduction à la
webapp. **Une seule est lue par un consommateur** (`une occurrence n'existe que sur un budget récurrent`, 7 fichiers de la webapp). Les convertir demande
de **créer des traductions** (un texte affiché nouveau) : c'est de l'interface, pas un renommage.

### 2.4 Hors catalogue

* **Fonctions edge** : `adresse_non_verifiee`, `attente_verification`, `jeton_refuse`, `configuration_absente` (français) ; les autres sont en anglais.
* **Service `mcp`** : `adresse_non_verifiee`, `case_connexion_longue_absente`, `connexion_refusee`, `droits_absents`, `echange_refuse`, `jeton_invalide`,
  `jeton_refuse`, `journal_refuse`, `renouvellement_rejeu_refuse`, `verification_absente` — des codes que le connecteur rend à l'assistant ou consigne.
* **`mail-sync`** : des clés de journal (`corbeille_*`, `releve_echec_non_ecrit`…), **pas** des codes d'erreur : **hors lot**, domaine « journaux ».

## 3. Doublons : une notion, un seul code

Règle 10 : « jamais deux vocabulaires pour un même mot ». Le relevé trouve **des notions qui ont déjà un code anglais** et un code français :

| Notion | Codes actuels | Tranché (décision 1120) | Pourquoi |
|---|---|---|---|
| Réservé aux administrateurs | `reserve_aux_administrateurs` (2), `plan reserve…`, `publication reservee…`, `restauration reservee…`, `reserve aux administrateurs` (workflows), `reserved_to_admins` (4) | **fusion → `reserved_to_admins`** | la webapp range les quatre messages de workflows dans le même refus `administrateurs` ; le `mcp` les met dans le même ensemble de refus d'accès |
| Non authentifié | `authentification requise` (9), `authentication_required` (1, `create_webhook_endpoint`), `not_authenticated` (28) | **fusion → `not_authenticated`** | l'exemple du responsable (décision 1119) ; aucun consommateur ne distingue `authentication_required` |
| Canal introuvable | `channel introuvable` (par `raise_http_error`, `creer_affaire`), `channel_not_found` (9) | **fusion → `channel_not_found`** | le `mcp` les range dans le même tuple de refus d'accès |
| Workflow introuvable | `workflow introuvable` (3), `workflow_not_found` (2) | **fusion → `workflow_not_found`** | la webapp (`entete-workflow.ts`) et le `mcp` (`workflows_entete.py`) les traitent dans la même branche |
| Canal fermé | `channel ferme` (`creer_affaire`), `channel_closed` (`attach_card`, `import_cards`) | **deux codes** : `channel_closed_on_create`, `channel_closed` | le `mcp` rend un refus d'accès UNIFORME (« introuvable ou hors de votre périmètre ») pour la création, et une explication propre (`channel_closed — that channel is archived…`) pour le rattachement : les fusionner changerait le contrat du second |
| Workflow non global | `workflow non global` (`set_default_workflow`), `workflow_not_global` (`copy_workflow_to_track`) | **deux codes** : `default_workflow_not_global`, `workflow_not_global` | le `mcp` donne deux explications différentes (« only a global workflow can be the default » / « …can be copied to a track ») |
| Adresse invalide | `adresse_invalide` (invitations, SSO, comptes `mcp`), `invalid_address` (inbox) | **deux codes** : `invalid_email_address`, `invalid_address` | traductions et traitements distincts (formulaire d'invitation / action groupée d'inbox) |
| Confirmation | `confirmation_incorrecte` (suppression d'espace), `confirmation_mismatch` (RGPD, déplacement de track) | **deux codes** : `workspace_confirmation_mismatch`, `confirmation_mismatch` | `platform.refus.confirmation` d'un côté, le refus RGPD/déplacement de l'autre |
| Nom invalide | `nom_invalide` (plateforme), `invalid_name` (couloirs) | **deux codes** : `invalid_workspace_name`, `invalid_name` | `platform.refus.nom` ; le `mcp` explique `invalid_name` pour les couloirs |
| Espace introuvable | `espace_introuvable` (plateforme), `workspace_not_found` (export, import, `mcp`) | **deux codes** : `platform_workspace_not_found`, `workspace_not_found` | `platform.refus.espaceIntrouvable` ; export et import le rangent en « introuvable » |
| Issue invalide | `issue_invalide` (journal du connecteur), `invalid_outcome` (outbox) | **deux codes** : `invalid_call_outcome`, `invalid_outcome` | deux domaines, deux consommateurs |

**La fusion est une décision de lecture des consommateurs**, tranchée ci-dessus pour chaque couple (décision 1120) : deux codes fusionnent s'ils reçoivent la
**même traduction** dans la webapp et le **même traitement** dans le service `mcp` ; sinon ils restent distincts, **nommés** (`reserved_to_admins`,
`plan_reserved_to_admins`…) et la raison est écrite au relevé.

## 4. Les réponses du responsable (décision 1119, 2026-12-01) — les questions posées par la décision 1118

1. **Périmètre : A + B.** Les 34 codes `snake_case` français ou mixtes et les 2 messages partagés (famille A) **et** les 38 messages libres que la webapp, les tests et le service
   `mcp` apparient à la lettre (famille B) : aucun domaine à demi converti. **La famille C (phrases des déclencheurs) et les codes hors catalogue (fonctions edge, service `mcp`) vont
   à un lot 7 ter** (`docs/BACKLOG.md` « Lot O », plan d'`INC-286`, ligne 7 ter), spécifié à son tour.
2. **Doublons : fusionner quand ils sont équivalents** (même traduction, même traitement par les consommateurs) : **le code anglais existant est gardé** ; sinon, **chacun reçoit un nom
   anglais distinct**. Le §3 est tranché couple par couple à la tranche T1, sur lecture des consommateurs ; le résultat est écrit au §3 (colonne « Tranché »).
3. **Noms : la session choisit** (comme pour le lot 6, décision 1107) ; les noms des §2.1 et §2.2 sont retenus, `authentification requise` devient `not_authenticated`. **Le responsable peut en
   changer un avant la fenêtre de livraison.**
4. **Connecteur MCP** : renommage pur, aucune fonctionnalité nouvelle, aucune famille nouvelle de la matrice ; le service `mcp` est un consommateur converti dans le même lot, son contrat ne change que par les codes d'erreur.
5. **Numérotation de la migration** (arbitrée par la session de livraison) : `dd` pousse `INC-393` sous la **`0215`**, `p2enjoy-crm-06` renumérote son lot 6 en **`0216`**, **ce lot prend la `0217`**, après eux. **Le code se prépare hors de l'arbre et se pose après le push de la `0216`.**

**Connecteur MCP** (consigne de `CLAUDE.md`, deux questions) : renommage pur ; **aucune fonctionnalité nouvelle ni famille nouvelle** ; **le service `mcp`
est un consommateur** (il apparie `rentabilite_reservee`, `reserve_aux_administrateurs`, `previsualisation_cible`, `mention_destinataire_sans_acces`…) : il est
converti dans le même lot, et **les assistants qui lisent ces codes voient un contrat changer** — à dire au manuel du connecteur.

## 5. Mécanisme

* **Migration** (la **`0217`**, décision 1119 : après `INC-393` sous la `0215` et le lot 6 sous la `0216`) : pour chaque fonction qui lève un code du relevé, `create or
  replace function` dont le corps est **la définition lue au catalogue (`pg_get_functiondef`) dont le littéral est remplacé** ; le nombre de remplacements par fonction
  est **contrôlé contre le relevé** (un écart arrête la migration). **Garde de rejeu R3** (décision 1066) ; **inverse hors du runner** ; **répétition sur copie
  jetable** de la base réelle. Un code levé dans un déclencheur ou une fonction `app` est traité comme les autres (la fonction du déclencheur, pas le déclencheur).
* **Données** : relevé, en T1, des colonnes `text` et `jsonb` qui **stockent** un code (`last_error`, journaux, motifs de refus…) — la leçon de la
  décision 1091 : un mot lu dans un texte n'est pas un identifiant ; ce qui est stocké est converti avec la même garde, ce qui est cité en prose ne l'est pas.
* **Consommateurs**, convertis dans le même lot (règle 10) : tables de traduction et appariements de la webapp (`presentation-plateforme.ts`, `plateforme.ts`,
  `entete-workflow.ts`, `administration-workflows.ts`, `saisie-temps.ts`, `creer-affaire`… : la liste complète est refaite en T1), service `mcp`, tests (pgTAP, vitest, e2e,
  `pytest`), seed, documents (`docs/SPEC-*`, manuel, `docs/SPEC-mcp.md`). **Les textes affichés ne changent pas.** Les codes déjà anglais ne bougent pas.
* **Les harnais qui rejouent une migration historique** (mesuré le 2026-12-01 sur `9b2d68dbb`, décisions 1162, 1163 et 1165). Une migration passée ne se réécrit jamais, mais certains
  harnais `verify-*` rejouent le texte d'origine d'une migration qui lève un ancien code de la table du §8 : après la `0217`, ce rejeu **réinstalle des codes français** dans les fonctions
  de la base vivante, et le harnais « restaure » l'ancien état. **L'écart est mécanique** : il se rend par une table. Le lot 6 a déjà `scripts/lib/rejeu_renomme.py` (les noms de fonction,
  de paramètre, de colonne rendue) ; **le lot 7 y ajoute un étage « codes »** qui lit `scripts/lib/codes-erreur-anglais-noms.txt` (la table de la garde de clôture : une seule source) et
  remplace, dans le SQL rejoué, **exactement les deux formes que la `0217` remplace** — `raise exception '<ancien>'` et `raise_http_error(<statut>, '<ancien>')` — sans rien d'autre (une
  chaîne égale à un ancien code hors de ces deux formes ne bouge pas). L'étage lit le texte AVANT la segmentation : il voit les corps `$$…$$` et les blocs `do`. `rejeu_renomme.py` est le
  fichier du lot 6 (`06`) : il est **étendu, jamais réécrit** (un étage de plus, ses neuf cas de test intacts).
  **Mesure précisée par la lecture de chaque harnais (décision 1165 ; la décision 1163 en avait compté onze à partir d'une recherche textuelle trop large).** Des dix harnais de la liste
  d'origine : **déjà derrière le filtre** (le nouvel étage les couvre sans autre changement) — `mentions-composeur`, `relances`, `sequences-ecran` ; **à convertir par ce lot** (rejeu direct d'un
  texte qui porte un ancien code) — `coherence-workflow` (`0008`, trois rejeux) et `colonnes-protegees` (`0104`, `0051`, `0095`, quatre rejeux ; la `0095` lève des codes de recettes, et ses
  suites de la section 8 tournent après) ; **non exposés** (ils ne rejouent aucun texte d'origine sur la base) — `commentaires` (le runner complet), `corbeille` et `mail-resilience` (des
  fichiers dégradés, pgTAP joué), `mentions` et `plateforme` (la définition VIVANTE lue au catalogue). Les **motifs de dégradation restent le texte HISTORIQUE** : la conversion des
  consommateurs avait converti à tort deux motifs de `sequences-ecran` (`raise exception 'paliers_requis'` et `'paliers_dupliques'`, cherchés dans la `0062`) ; ils sont rendus par deux variables
  qui portent le marqueur `codes-erreur-anglais: ancien nom`. **Partage, une seule main par harnais** (décision 1162, `dd`) : `preferences-notifications`, `recherche`, `mail-classement` et
  `modeles-emails` sont à `dd` (`INC-403` : la définition vivante, parce que leur écart est SÉMANTIQUE — `0188`, `0190`, `0191` — et qu'aucune table ne le rend). Les hunks de
  `mentions-composeur` se partagent par commit (ce lot n'y touche pas : il passe déjà par le filtre). **Garde de couverture** : le filtre, passé sur chaque migration historique `0001`–`0216`,
  ne laisse **aucun** ancien code sous l'une des deux formes (mesuré : un seul littéral subsiste, dans un commentaire de la `0212`). Le garde de sources qui exige qu'un harnais rejoue une
  migration par le filtre OU par la capture vivante est proposé par `dd` (`INC-403`, plus tard) ; ce lot ne le promet pas.

## 6. Preuves attendues (rouge avant, vert après)

1. **Garde de clôture par balayage** : aucun code de la liste ancienne dans les corps de fonction du catalogue, dans les sources (webapp, `mcp`, `mail-sync`, edge, scripts, tests)
   ni dans les documents vivants (les migrations historiques et `docs/JOURNAL.md` sont exclues) ; un code ancien réintroduit fait rougir la garde ; **rouge** sur la révision d'avant.
2. **pgTAP** : pour chaque code converti, un cas qui lève le **code nouveau** (et jamais l'ancien) par la **vraie** fonction avec les vrais droits.
3. **webapp** : chaque appariement, sur le code nouveau ; **e2e `api`** pour les refus qui traversent PostgREST ; **`mcp`** : unitaires et intégration.
4. **Fenêtre sur la pile réelle** (la leçon de la décision 1091) : la migration sur la base de développement reconstruite, puis `verify-migrations`, `test:sql`, `e2e:api`, `verify-mcp`.
5. **Rejeu et inverse** : la migration rejouée sans effet ; l'inverse hors du runner rend l'état d'avant (empreinte du catalogue égale).
6. **Les rejeux des harnais** (décision 1163) : les cas de test de l'étage « codes » (une forme remplacée, l'autre forme, une chaîne qui n'est pas un code, la table absente laisse le filtre du lot 6 intact, un message libre à apostrophe, le détail `noeud archive : %`, l'idempotence) ; le filtre, passé sur les migrations historiques `0001`–`0216`, ne laisse aucun ancien code sous les deux formes ; **après chacun des harnais exposés ou couverts par le filtre (`coherence-workflow`, `colonnes-protegees`, `sequences-ecran`, `relances`, `mentions-composeur`), la garde `--catalogue` reste verte** (aucun code français réinstallé) — **rouge** sur la révision d'avant (un harnais qui dégrade puis restaure réinstalle l'ancien code).

## 7. Tranches

* **T1 — le relevé complet et la migration** : relevé refait au catalogue ET aux sources (famille A, B, doublons, colonnes qui stockent un code), table de correspondance arrêtée
  (fusions tranchées), garde de clôture **rouge**, migration écrite et répétée sur copie jetable, inverse. **Préparée hors de l'arbre dès la décision 1119 ; posée après le push de la `0216` (lot 6) ; livrée après la livraison du lot 6.**
* **T2 — les consommateurs et la fenêtre** : webapp, `mcp`, tests, seed ; **l'étage « codes » de `rejeu_renomme.py`, les rejeux directs de deux harnais et les motifs historiques d'un troisième (§5)** ; fenêtre sur la pile réelle ; images à livrer (`webapp`, `mcp`).
* **T3 — les documents et le contrat** : DAT, SCHEMA, manuel du connecteur, `docs/PROD_MIGRATIONS.md` (migration, images `mcp` et `webapp`), changelog.

**Dépendances** : le lot 6 (`0215`, p2enjoy-crm-06) d'abord (≈ 270 fichiers de consommateurs touchés par les deux lots) ; le lot 7 bis (colonnes françaises restantes) après celui-ci.
**Ce que cette spécification ne prouve pas** : que le relevé soit complet pour une base d'un autre poste (T1 le refait) ni que la fusion d'un couple soit sûre (le §3 la rend
dépendante des consommateurs).

## 8. Annexe — la table de correspondance

La table complète (73 lignes : 34 codes de la famille A, 2 messages partagés, les messages de la famille B, et le doublon `authentication_required`) est `scripts/lib/codes-erreur-anglais-noms.txt`,
**générée** depuis la liste de la migration `0217` et lue par la garde de clôture `scripts/verify-codes-erreur-anglais.sh` ; elle n'est jamais recopiée à la main. Classe `W` : un identifiant
`snake_case`, cherché comme mot ; classe `M` : un message libre, cherché comme littéral entre guillemets.
