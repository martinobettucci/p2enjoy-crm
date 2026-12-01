# Spécification — `INC-286` lot 7 ter : les codes restés français après le lot 7

*Écrite le 2026-12-01 par la session `p2enjoy-crm-30` (d5b44a2d), **avant tout code** (`CLAUDE.md` §5), à la demande de la session de livraison (c2). Unité : `docs/BACKLOG.md` « Lot O — `INC-286` lot 7 ter ».
Documents liés : `docs/DAT.md` §12 bis (règles 5, 9 et 10), `docs/SPEC-codes-erreur-anglais.md` (le lot 7, qui renvoie ici la famille C et le hors-catalogue), `docs/SPEC-session-sso.md` §17.2 et §17.10 (le lot 5, qui laisse
« les codes de refus que la webapp lit » français pour ce lot), `docs/SPEC-colonnes-anglais.md` (le lot 7 bis, migration `0218`), `docs/JOURNAL.md` décisions 1076 (jamais un domaine à demi converti), 1119 (le lot 7 ter inscrit), 1131 (cette spécification), **1132, 1135 et 1138 (les réponses du responsable, §5), 1133 et 1136 (leur mise en œuvre et la correction du relevé de O3, §2.3)**.*

## 1. Ce que le lot fait, et ce qu'il ne fait pas

La décision 1119 envoie ici trois ensembles que le lot 7 a laissés : **la famille C** (des phrases françaises levées par des déclencheurs), **« 4 codes dans les fonctions edge »** et **« 10 dans le service `mcp` »**. **Le relevé complet est plus grand que ces
nombres** (§2) : la fonction edge `session` porte tout un **protocole** français (dix codes de refus, trois gestes, des clés de corps, six événements de journal), et le service `mcp` dix-huit noms d'événements de journal et cinq motifs de verdict. Le lot est donc spécifié
en **trois parties indépendantes**, que le responsable peut retenir ou non une à une (§5) : **O1** (la base : la famille C, une migration), **O2** (la fonction edge `session` et son client, sans migration), **O3** (le service `mcp`, sans migration).

**Hors de ce lot** : les codes déjà convertis par le lot 7 ; les noms de fonctions, de colonnes, de contraintes (lots 6, 7 bis, 8) ; les textes affichés (les traductions de la webapp restent en français : seul le code qui les sélectionne change) ; les journaux de `mail-sync` (§2.4, question 3).

## 2. Le relevé (mesuré le 2026-12-01 sur le catalogue de développement et sur les sources)

### 2.1 O1 — la famille C : quinze phrases levées par des déclencheurs

Ce sont des phrases françaises qui **citent une règle de spécification** (`(docs/SPEC-costs.md §2.3)`) et que des consommateurs **classent par fragment** (`detail.includes('doit citer une occurrence')`) — un fragment de phrase est un code sans forme de code. Consommateurs : la webapp
(`card-costs.ts` : `FRAGMENTS_REFUS_COUT` ; `budgets.ts` : `FRAGMENT_RECURRENCE_OCCUPEE` ; `occurrences.ts` : `FRAGMENT_BUDGET_NON_RECURRENT` ; leurs tests), le service `mcp` (`budgets.py` : `FRAGMENTS_RATTACHEMENT`, qui traduit déjà chaque fragment
en un symbole ANGLAIS que l'assistant lit : `occurrence_required`, `budget_closed`…), `scripts/verify-card-costs.sh` (qui lit les fragments dans la migration `0051`), les tests pgTAP et les specs `e2e`. **Le texte affiché à la personne est une traduction de la webapp** (`i18n/fr.ts`) : il ne change pas.

| Phrase actuelle (résumée) | Levée par | SQLSTATE | Proposé | Détail |
|---|---|---|---|---|
| ce budget est clôturé : il n'accepte aucun rattachement | `card_costs_verifier_rattachement` | `23514` | `budget_closed` | — |
| ce budget est récurrent : une ligne de coût doit citer une occurrence | idem | `23514` | `occurrence_required` | — |
| ce budget n'est pas récurrent : une ligne de coût ne cite aucune occurrence | idem | `23514` | `occurrence_forbidden` | — |
| cette ligne est rattachée à un budget clôturé : son rattachement ne change plus | idem | `23514` | `cost_line_budget_closed` | — |
| cette ligne est rattachée à une occurrence clôturée : son rattachement ne change plus | idem | `23514` | `cost_line_occurrence_closed` | — |
| cette occurrence appartient à un autre budget | idem | `23514` | `occurrence_of_another_budget` | — |
| cette occurrence est clôturée : elle n'accepte aucun rattachement | idem | `23514` | `occurrence_closed` | — |
| l'occurrence « % » n'existe pas | idem | `23503` | `occurrence_not_found` | l'identifiant |
| le budget « % » n'existe pas | idem, `budget_occurrences_verifier_recurrence` | `23503` | `budget_not_found` | l'identifiant |
| une occurrence n'existe que sur un budget récurrent | `budget_occurrences_verifier_recurrence` | `23514` | `occurrence_requires_recurrent_budget` | — |
| ce budget porte % ligne(s) de coût sans occurrence : détachez-les avant de le rendre récurrent | `budgets_verifier_recurrence_lignes` | `23514` | `budget_has_lines_without_occurrence` | le nombre |
| ce budget porte % occurrence(s) : supprimez-les avant de le rendre non récurrent | `budgets_verifier_recurrence` | `23514` | `budget_has_occurrences` | le nombre |
| Une flèche relie deux blocs du même tableau | `goal_links_verifier_tableau` | `check_violation` | `goal_link_across_boards` | — |
| email_local_part : dix tirages consécutifs déjà pris… | `card_address_draw` | `unique_violation` | `card_address_draw_exhausted` | un détail anglais (anomalie : aucun consommateur) |
| node_occupied : % card(s) active(s) se trouvent encore sur ce nœud | `catalogue_refuser_archivage_noeud_occupe` | `42501` | `node_occupied` (déjà un code ; la webapp le lit et en extrait le nombre) | le détail devient anglais : `% active card(s) still on this node` |

*Le code `workflow_in_use : % channel(s)` et les six `workflow_copy_mapping_incomplete: …` sont déjà des codes anglais suivis d'un détail : ils ne bougent pas.*

### 2.2 O2 — la fonction edge `session` : un protocole français

La fonction `session` (l'échangeur de session du SSO ; `docs/SPEC-session-sso.md` §5) est le **seul** endroit des fonctions edge qui porte du français (les fonctions `webhooks`, `ai`, `mail-connection-test`, `main` et `example` sont anglaises : relu). Le relevé de
« 4 codes » du plan était une lecture partielle. **Ce que le contrat contient** :

* **Dix codes de refus** (le corps `{ "erreur": <code> }`) : `requete_invalide`, `jeton_refuse`, `session_expiree`, `adresse_non_verifiee`, `attente_verification`, `attente_espace`, `attente_administrateur`, `geste_inconnu`, `sso_injoignable`, `service_indisponible` (et `methode`).
  **Trois d'entre eux** (`adresse_non_verifiee`, `attente_verification`, `attente_administrateur`) sont, depuis le lot 5, **traduits à la frontière** par une correspondance de trois lignes (`handler.ts`) vers les motifs stockés (`address_unverified`, `awaiting_verification`, `awaiting_administrator`) : le lot 5 l'a écrit
  (`docs/SPEC-session-sso.md` §17.10, point 2) — **« retirée au lot 7 »** : ce lot la retire, et le même mot sert alors à la réponse, au motif stocké et à l'écran.
* **Trois gestes**, qui sont les segments de route (`/functions/v1/session/ouvrir`, `…/prolonger`, `…/fermer`) : aucun fichier d'infrastructure ne les cite (la route `/functions/v1/` est générique), mais le client de la webapp, les specs `e2e`, trois scripts (`scripts/lib/sso.sh`, `scripts/mesurer-perte-session.sh`,
  `scripts/spark/verifier.sh`) les emploient.
* **Les clés de corps** : requête `verificateur` (avec `code` et `redirect_uri`) ; réponse `jeton`, `expire_a`, `identite` (`id`, `adresse`, `nom`), `erreur`, `adresse` (le nom de l'adresse qui attend), et les valeurs `{ "session": "absente" | "fermee" }`.
* **Le journal de la fonction** : six événements (`session_ouverte`, `session_prolongee`, `session_fermee`, `session_absente`, `session_refusee`, `refus_non_journalise`), les raisons `configuration_absente` et `aucune`, les clés `duree_ms` et `code`.

**Correspondances proposées (O2)** :

| Genre | Actuel | Proposé |
|---|---|---|
| Codes de refus | `requete_invalide`, `jeton_refuse`, `session_expiree`, `sso_injoignable`, `service_indisponible`, `geste_inconnu`, `methode` | `invalid_request`, `token_rejected`, `session_expired`, `sso_unreachable`, `service_unavailable`, `unknown_operation`, `method_not_allowed` |
| Codes d'attente | `adresse_non_verifiee`, `attente_verification`, `attente_espace`, `attente_administrateur` | `address_unverified`, `awaiting_verification`, `awaiting_workspace`, `awaiting_administrator` (**les mots des motifs stockés du lot 5** : la correspondance de frontière disparaît) |
| Gestes (routes) | `ouvrir`, `prolonger`, `fermer` | `open`, `renew`, `close` (`prolonger` = `renew`, comme `renouveler_session_serveur` → `renew_server_session` au lot 5) |
| Clés de corps | `verificateur`, `jeton`, `expire_a`, `identite`, `adresse`, `nom`, `erreur` | `verifier`, `token`, `expires_at`, `identity`, `address`, `name`, `error` (`code`, `redirect_uri`, `id` ne bougent pas) |
| Valeurs | `{ "session": "absente" }`, `{ "session": "fermee" }` | `absent`, `closed` |
| Journal | `session_ouverte`, `session_prolongee`, `session_fermee`, `session_absente`, `session_refusee`, `refus_non_journalise` ; raisons `configuration_absente`, `aucune` ; clé `duree_ms` | `session_opened`, `session_renewed`, `session_closed`, `session_absent`, `session_refused`, `refusal_not_logged` ; `configuration_missing`, `none` ; `duration_ms` |

**Un détail local de la webapp, découvert par la garde de clôture (décision 1139, entré dans O par la décision 1138).** `configuration_absente` est aussi le **détail** que six modules de la webapp (`candidats-classement.ts`, `envoi.ts`, `inbox.ts`, `mails-prepares.ts`, `outbox.ts`, `sante.ts`) rendent quand le client Supabase n'est pas configuré
(`{ nature: 'unknown', detail: 'configuration_absente' }`) : le **même mot, la même notion** que la raison du journal de la fonction `session` (`configuration_absente` → `configuration_missing`) — **un seul nom anglais pour les deux : `configuration_missing`** (la règle 10 : une notion, un nom). Dix fichiers en tout (six sources, deux tests de la webapp, la fonction `session` et son test).

Consommateurs : **37 fichiers** pour les seuls codes et événements (webapp 20, supabase 10, e2e 3, scripts 2, `mcp` 2), plus les fichiers des gestes et des clés de corps (client de la webapp, `e2e/api/sso.ts`, les trois scripts).

### 2.3 O3 — le service `mcp` : le motif de verdict et le JOURNAL du connecteur

**Relevé CORRIGÉ le 2026-12-01 (décision 1133).** La première version de cette spécification comptait « dix-huit événements » ; un balayage de l'arbre syntaxique de `mcp/crm_mcp` (premier argument de chaque appel de journal et clés de chaque `extra={…}`) en trouve **vingt-trois**, plus le **format de la ligne** et dix-huit clés de champs : le journal du
connecteur est UN format JSON (`journalisation.py` : `{"horodatage", "niveau", "source", "evenement", …}`) et la seconde source de lignes, `journal_protocole.py` (`protocole_erreur`, `protocole_exception`), n'avait pas été vue. **Ce qui est étendu ici par rapport à ce que le responsable a retenu (décision 1132 : « les 5 motifs de verdict et les 18 événements »)** : les quatre événements de plus, les trois clés de la ligne et les dix-huit clés de champs
— **le même journal, le même contrat : le convertir à moitié laisserait une ligne `{"evenement": "protocol_error", "duree_ms": 12}`** (règle 10). **Confirmé par le responsable le 2026-12-01 (décision 1135, question 2 bis) : le FORMAT ENTIER du journal du `mcp`** — les 23 événements, les 3 clés de la ligne et les 18 clés de champs.

Le service `mcp` ne rend **aucun** de ces noms à l'assistant (les symboles que l'assistant lit sont déjà anglais : `occurrence_required`, `already_attached`…) ; ils sont **internes**.

| Famille | Actuel | Proposé |
|---|---|---|
| Motifs de verdict (5) | `jeton_invalide`, `verification_absente`, `adresse_non_verifiee`, `droits_absents`, `registre_indisponible` | `token_invalid`, `verification_missing`, `address_unverified`, `permissions_missing`, `registry_unavailable` |
| Événements — la liste d'origine (18) | `jeton_refuse`, `echange_refuse`, `connexion_refusee`, `connexion_acceptee`, `connexion_longue_demandee`, `case_connexion_longue_absente`, `renouvellement_rejeu_refuse`, `debit_oauth_depasse`, `journal_refuse`, `journal_indisponible`, `registre_indisponible`, `prompts_indisponibles`, `consignes_plateforme_indisponibles`, `crm_injoignable`, `socle_publie`, `socle_non_publie`, `etat_purge`, `etat_purge_echec` | `token_rejected`, `exchange_refused`, `connection_refused`, `connection_accepted`, `long_connection_requested`, `long_connection_grant_missing`, `renewal_replay_refused`, `oauth_rate_exceeded`, `audit_log_refused`, `audit_log_unavailable`, `registry_unavailable`, `prompts_unavailable`, `platform_instructions_unavailable`, `crm_unreachable`, `base_published`, `base_not_published`, `state_purged`, `state_purge_failed` |
| Événements — **ajoutés par le relevé corrigé** (4) | `protocole_erreur`, `protocole_exception`, `renouvellement_rejoue`, `outil` (la ligne de chaque appel d'outil) | `protocol_error`, `protocol_exception`, `renewal_replayed`, `tool_call` (`prompt` reste : un mot anglais) |
| Clés de la ligne JSON (3) | `horodatage`, `niveau`, `evenement` (`source` et `exception` restent) | `timestamp`, `level`, `event` |
| Clés de champs (18) | `adresse`, `chemin`, `delai_ms`, `duree_ms`, `erreur`, `erreur_oauth`, `espace`, `issue`, `longueur`, `methode`, `methode_http`, `motif`, `octets`, `outil`, `raison`, `statut`, `sujet`, `tentative` | `address`, `path`, `delay_ms`, `duration_ms`, `error`, `oauth_error`, `workspace`, `outcome`, `length`, `method`, `http_method`, `reason`, `bytes`, `tool`, `reason` (**`motif` et `raison` disent la même chose : une seule clé `reason`**), `status`, `subject`, `attempt` |

**Les deux lignes du contrat de déploiement qui citent le journal du connecteur** (`docs/PROD_MIGRATIONS.md`, §2 du connecteur : `grep -c '"evenement": "protocole_erreur"'` et la ligne `"evenement": "socle_publie"`) sont **mises à jour avec le lot** (`"event": "protocol_error"`, `"event": "base_published"`) — elles sont les seules à citer un événement ; aucune supervision de production n'en cherche (vérifié par la session de livraison).

Consommateurs : **20 fichiers** pour les événements et les motifs (`mcp/crm_mcp` 8, `mcp/tests` 3, `supabase/functions/session` 5, `webapp/src/lib` 2, un script, un `e2e/api`) ; **les tests de format** (`mcp/tests/test_journal_protocole.py`, `test_journalisation`) et `journalisation.py` pour la ligne et les clés ; le recoupement avec O2 est `jeton_refuse` et `adresse_non_verifiee`, que les deux services emploient.

### 2.4 Ce que le relevé laisse, et le dit

* **Les journaux de `mail-sync`** : une dizaine d'événements français (`corbeille_deplacement`, `corbeille_purge`, `corbeille_purge_echouee`, `corbeille_passe_echouee`, `veille_compte_echoue`, `rangement_repris_echoue`, `reprise_antivirus_infectee`…) mêlés à des événements anglais. Ce sont des journaux, pas des
  codes d'erreur ; **proposés hors de ce lot** (question 3).
* **Les codes déjà anglais** des fonctions edge (`webhooks`, `ai`, `mail-connection-test`, `main`) : rien à convertir.

## 3. Mécanisme

* **O1 — une migration, la `0219`** (après la `0218` du lot 7 bis ; le numéro se prend après synchronisation). **Elle ne peut pas être un simple remplacement de littéral** comme la `0217` : sept phrases portent des arguments (`%`) ou s'écrivent sur plusieurs lignes (`raise exception\n 'phrase', new.budget_id\n using errcode = '23503'`). Chaque
  `raise` converti est donc remplacé **par ancre exacte** — l'instruction entière lue au catalogue — avec un **contrôle du nombre de remplacements par fonction** contre le relevé (un écart arrête la migration) ; un argument devient un `detail` (`using errcode = '23503', detail = pg_catalog.format('%s', new.budget_id)`).
  Rejouable (garde R3) ; **échoue** si une phrase de la liste subsiste ; inverse hors du runner (les définitions d'avant, fonction par fonction). Consommateurs : les classements par fragment deviennent des égalités sur le code ; `scripts/verify-card-costs.sh` lit les codes au catalogue et non plus les fragments dans `0051`.
* **O2 — aucune migration** : le code de la fonction edge, son client (webapp), les specs `e2e`, les scripts. **Livraison** : la fonction `session` et la webapp partent **dans la même fenêtre** (un client et un serveur qui ne parlent pas le même protocole se refusent mutuellement la connexion le temps de l'écart : la fenêtre est
  d'un redémarrage de la fonction et d'une image de webapp). **Aucune session en cours n'est perdue** : le cookie, la poignée et la base ne changent pas ; seule une prolongation tombée dans l'écart se rejoue au chargement suivant.
* **O3 — aucune migration** : le code du service `mcp` et ses tests ; un redémarrage du conteneur ; aucune session perdue.

**Le connecteur MCP** (les deux questions de `CLAUDE.md`) : **renommage pur** ; aucune fonctionnalité nouvelle ni famille nouvelle de la matrice. Ce que **les assistants lisent ne change pas** (les symboles du `mcp` sont déjà anglais, O1 les aligne sur les codes de la base) ; ce qui change est **interne** (O3) ou **côté base**
(O1, dont le service `mcp` est un consommateur).

## 4. Preuves attendues (rouge avant, vert après)

1. **Gardes de clôture par balayage** (comme `scripts/verify-codes-erreur-anglais.sh`) : O1 — aucune des quinze phrases dans les corps du catalogue ni dans les sources ; O2 — aucun ancien code, geste, clé de corps ni événement dans la fonction `session`, la webapp, les specs `e2e` et les scripts ; O3 — aucun ancien motif ni événement dans `mcp/` ;
   **rouges** sur la révision d'avant.
2. **pgTAP** (O1) : chaque code est levé, par la vraie fonction, avec le SQLSTATE d'avant et le `detail` attendu ; **webapp et `mcp`** : chaque classement sur le code nouveau ; **e2e `api`** pour les refus qui traversent PostgREST.
3. **Fonction edge** (O2, tests Deno) : chaque refus rend son code anglais et son statut ; **la correspondance de frontière du lot 5 n'existe plus** ; l'ouverture, la prolongation et la fermeture se jouent sous leurs noms nouveaux ; **e2e `api`** contre le vrai SSO (Keycloak) : l'ouverture, la prolongation, la fermeture, chaque attente, le refus du jeton.
4. **`mcp`** (O3) : les événements de journal sous leurs noms nouveaux (capture du journal), les motifs de verdict.
5. **Fenêtre sur la pile réelle** : la migration (O1), la fonction `session` redémarrée et la webapp reconstruite (O2), `verify-migrations`, `test:sql`, `e2e:api`, `e2e:ui` des écrans de connexion et de coûts, `verify-mcp`.
6. **Rejeu et inverse** (O1) sur copie jetable (catalogue identique après l'inverse).

## 5. Les réponses du responsable (décision 1132, 2026-12-01) — les questions posées par la décision 1131

1. **O2 : le protocole de session entier — (c).** Les dix codes de refus (et le retrait de la correspondance de frontière du lot 5), les clés et valeurs de corps, les trois segments de route, les six événements de journal : un seul contrat ; la fonction et la webapp partent dans la même fenêtre.
2. **O3 : les cinq motifs de verdict et les dix-huit événements de journal.** Aucune supervision de production ne les cherche (relevé par la session de livraison) ; seule la vérification de livraison du contrat citée en §2.3 en cite un, mise à jour avec le lot. **2 bis (décisions 1133 et 1135) : le relevé corrigé de §2.3 ajoute quatre événements, trois clés de la ligne et dix-huit clés de champs : CONFIRMÉ par le responsable (décision 1135) — le format entier du journal du `mcp`.** Les lignes 1588 et 1619 du contrat de déploiement qui le citent sont mises à jour avec le lot.
3. **Les journaux de `mail-sync` : hors du lot**, un **lot 7 quater** (`docs/BACKLOG.md` « Lot P »), inscrit au plan d'`INC-286` ; il suit le lot O ; sa spécification est `docs/SPEC-journaux-mail-sync-anglais.md`.
4. **Les noms** de O1, O2 et O3 : la session les choisit (§2.1, §2.2, §2.3) ; le responsable peut en changer un avant la fenêtre.
5. **Connecteur MCP** (les deux questions de `CLAUDE.md`) : **renommage pur**, ni fonctionnalité ni famille nouvelles ; ce que les assistants lisent ne change pas.
6. **Ordre** : après le lot 7 bis ; **O1 porte la `0219`** ; le code se prépare hors de l'arbre (§6).
7. **`configuration_absente` entre dans O** (décision 1138, 2026-12-01) : converti avec les autres codes de la webapp, sans migration ; le nom est à la session — **`configuration_missing`**, le même que la raison du journal de la fonction `session` (décision 1139).

## 6. Ordre, tranches, dépendances

* **Ordre** : après le lot 7 (`0217`) et le lot 7 bis (`0218`) ; **O1 porte la `0219`** ; O2 et O3 sont sans migration et peuvent partir avec elle ou séparément (O2 d'un bloc : fonction `session` + webapp).
* **T1** — le relevé refait (catalogue ET sources), la table arrêtée, les gardes **rouges** ; la `0219` et son inverse répétées sur copie jetable ; **T2** — les consommateurs (O1 : webapp, `mcp`, tests, `scripts/verify-card-costs.sh` ; O2 : fonction, client, `e2e`, scripts ; O3 : `mcp`) et la fenêtre sur la pile réelle ; images `webapp`, `mcp`, redémarrage de `functions` ;
  **T3** — les documents et le contrat de déploiement (`docs/SPEC-session-sso.md` §5 et §17, `docs/SPEC-mcp.md`, `docs/DAT.md`, `docs/PROD_MIGRATIONS.md`).
* **Rien ne se code avant** la livraison du lot 7 bis ; le code se prépare hors de l'arbre.

## 7. Ce que cette spécification ne prouve pas

Que le relevé soit complet pour d'autres déploiements (T1 le refait) ; qu'aucune supervision de production ne cherche les noms d'événements du `mcp` ou de `session` (question 2) ; que l'écart d'une fenêtre sans client ni serveur synchronisés soit sans effet : il est mesuré en T2 sur la pile réelle.
