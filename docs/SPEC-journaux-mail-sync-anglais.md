# Spécification — `INC-286` lot 7 quater : les journaux de `mail-sync` en anglais

*Écrite le 2026-12-01 par la session `p2enjoy-crm-30` (d5b44a2d), **avant tout code** (`CLAUDE.md` §5), à la demande de la session de livraison (c2). Unité : `docs/BACKLOG.md` « Lot P — `INC-286` lot 7 quater ». Documents liés : `docs/DAT.md` §12 bis (règle 10 : « journaux » fait partie d'un lot de conversion) et §14 (journaux JSON sans donnée sensible),
`docs/SPEC-codes-erreur-anglais-suite.md` (le lot 7 ter, qui renvoie ici les journaux de `mail-sync`, décision 1132), `docs/SPEC-mail-subsystem.md` §12.5 et §24.2 (le journal et ses champs admis), `docs/JOURNAL.md` décisions 1076, 1132, 1134 (cette spécification), **1135 et 1141 (les réponses du responsable, §5), 1136 et 1142 (leur mise en œuvre)**.*

## 1. Ce que le lot fait, et ce qu'il ne fait pas

`mail-sync` (le service Python de relève et d'envoi des e-mails) écrit un **journal JSON** : une ligne par événement, `{"timestamp", "level", "service", "event", …champs}`. **Les quatre clés de la ligne sont déjà anglaises** ; en revanche **vingt événements sur quarante-sept** portent un nom français, et **vingt-neuf clés de champs**
aussi. Ce journal est lu par des preuves (`e2e/mail` attend `'"veille_desactivee"'` dans `docker logs`, vérifie `piece_en_echec`) et cité par le contrat de déploiement : c'est un contrat (règle 10 : « journaux »). Le lot est **sans migration** : l'image `mail-sync`.

**Hors de ce lot** : le journal du service `mcp` et celui de la fonction `session` (lot 7 ter, O2 et O3) ; les codes d'erreur de `mail-sync` rendus à la base ou à l'API (déjà anglais : `auth_failed`, `tls_failed`, `account_not_found`…) ; les textes affichés.

## 2. Le relevé (mesuré le 2026-12-01 sur les sources de `mail-sync/src`)

**Méthode.** Un balayage de l'**arbre syntaxique** de chaque module (les appels `log_event(logger, niveau, "<événement>", **champs)`, `journal("<événement>", **détails)` de `corbeille.py`, les appels de journal directs) : **47 événements** et **61 clés de champs** ; plus la liste `SAFE_FIELDS` du formateur
(`structured_logging.py`), qui est la liste fermée des champs que la ligne laisse sortir. Un champ absent de cette liste ne sort pas : **la liste est un contrat**, renommer un champ sans la mettre à jour le fait disparaître du journal en silence — c'est la garde de clôture qui le dit (§4). Aucune VALEUR de champ n'est un littéral français
(relu : les valeurs sont des identifiants internes, des entiers, des noms de classes d'exception, ou des codes déjà anglais).

### 2.1 Les vingt événements français

| Actuel | Émis par | Proposé |
|---|---|---|
| `corbeille_deplacement`, `corbeille_deplacements_echoues`, `corbeille_passe_echouee`, `corbeille_purge`, `corbeille_purge_echouee` | `corbeille.py`, `app.py` | `trash_move`, `trash_moves_failed`, `trash_pass_failed`, `trash_purge`, `trash_purge_failed` |
| `extraction_demarree`, `extraction_lot_echoue`, `extraction_lot_termine` | `extraction.py` | `extraction_started`, `extraction_batch_failed`, `extraction_batch_finished` |
| `piece_en_echec` | `ingestion.py` | `attachment_failed` |
| `rangement_repris_echoue` | `ingestion.py` | `filing_retry_failed` |
| `releve_echec_non_ecrit` | `ingestion.py` | `poll_failure_not_recorded` |
| `reprise_antivirus_demarree`, `reprise_antivirus_echouee`, `reprise_antivirus_infectee`, `reprise_antivirus_lot` | `reprise.py`, `app.py` | `antivirus_resume_started`, `antivirus_resume_failed`, `antivirus_resume_infected`, `antivirus_resume_batch` |
| `veille_compte_echoue`, `veille_demarree`, `veille_desactivee`, `veille_source_indisponible`, `veille_tour_termine` | `veille.py` | `watch_account_failed`, `watch_started`, `watch_disabled`, `watch_source_unavailable`, `watch_round_finished` |

*Les vingt-sept autres événements sont anglais (`attachment_text_*`, `inbound_*`, `outbound_*`, `outbox_*`, `message_too_large`, `request_completed`, `service_started`…) : rien à convertir. Les mots du domaine suivent ceux des lots précédents : `veille` = la veille IMAP (`watch`, comme `watch_folders`), `relève` = `poll`, `pièce` = `attachment`, `rangement` = `filing`.*

### 2.2 Les vingt-neuf clés de champs

| Actuel | Proposé | Actuel | Proposé |
|---|---|---|---|
| `analysees` | `analysed` | `panne` | `failure` |
| `saines` | `clean` | `prises` | `claimed` |
| `infectees` | `infected` | `purges` | `purged` |
| `restantes`, `restees` | `remaining` (**une seule clé : même notion**) | `releves` | `polls` |
| `echecs` | `failures` | `reprises` | `resumed` |
| `echouees`, `echoues` | `failed` (**la clé existe déjà dans `SAFE_FIELDS`** ; à vérifier : jamais deux dans un même événement) | `refus_consecutifs` | `consecutive_refusals` |
| `erreur` | `error` (**existe déjà** : fusion) | `rang` | `position` |
| `espaces` | `workspaces` | `statut` | `status` |
| `etape` | `step` | `taille_mio` | `size_mib` |
| `extraites` | `extracted` | `limite_mio` | `limit_mib` |
| `ignores` | `ignored` | `non_reconnues` | `unrecognised` |
| `intervalle_secondes` | `interval_seconds` | `objets` | `objects` |
| `issue` | `outcome` | `vides` | `empty` |
| `motif` | `reason` (**existe déjà** : fusion) | | |

**Deux conséquences que la préparation du code a mesurées (décision 1140).** (1) **Vingt-neuf clés passées aux appels ne sont JAMAIS écrites** : elles ne figurent pas dans `SAFE_FIELDS` (preuve exécutée : `log_event(…, 'corbeille_purge', purges=1, objets=2, echoues=0, panne='X')` ne rend que `panne`) ; ce défaut, qui touche aussi des clés déjà anglaises, est ouvert à part (`INC-399`) ; le lot 7 quater **renomme** les clés passées, **n'ajoute aucun champ** à la liste, et sa garde nomme comme « non émis connus » les **vingt-quatre** qui le restent après le lot (cinq noms — `echouees`, `echoues`, `erreur`, `motif` et la fusion `statut`/`status` — se rejoignent ou commencent à écrire, ci-dessous). (2) **Trois fusions font commencer l'écriture** de champs que la liste admet déjà sous leur nom anglais : `echouees` et `echoues` → `failed` (des entiers), `erreur` → `error` (un NOM de classe d'exception, `type(erreur).__name__`), `motif` → `reason` (un code d'un vocabulaire fermé : `account_not_found`, les motifs réseau) — des valeurs sûres par construction, qui sortent désormais sur `trash_purge`, `trash_pass_failed`, `extraction_batch_failed`, `extraction_batch_finished` et `trash_move`. **Acceptées par le responsable (décision 1141, 2026-12-01) : les trois fusions (`failed`, `error`, `reason`) tiennent, et les cinq champs qui commencent à s'écrire sont assumés** (l'alternative des noms distincts est abandonnée).

**Deux fusions de notions identiques** (`restantes` et `restees`, `erreur` et `error`, `motif` et `reason`, `echouees` et `echoues` avec `failed`) : la règle 10 interdit deux noms pour un même mot ; **chaque fusion est vérifiée en T1** (aucun événement ne porte les deux clés à la fois), sinon les deux noms restent distincts et nommés.

### 2.3 Consommateurs

**22 fichiers** pour les événements : `mail-sync/src/mail_sync` 8, `mail-sync/tests` 7, `e2e/mail` 6 (les specs qui attendent `"veille_desactivee"` ou `piece_en_echec` dans `docker logs`), un commentaire de `docker-compose.yml` ; les documents (`docs/SPEC-mail-subsystem.md`, `docs/SPEC-pieces-jointes.md`, `docs/DAT.md` §14) et **les lignes du contrat de déploiement qui citent ces événements**
(`docs/PROD_MIGRATIONS.md` : `veille_compte_echoue`, `reprise_antivirus_demarree`, `reprise_antivirus_lot`, `releve_echec_non_ecrit`…), **mises à jour avec le lot**, comme pour le journal du `mcp`. **Aucune supervision de production** ne les cherche (relevé de la session de livraison, décision 1135 : `scripts/spark/` n'en cite aucun).

## 3. Mécanisme

**Sans migration.** Le code de `mail-sync` (les noms d'événements, les clés de champs passées aux appels, `SAFE_FIELDS`), ses tests (`pytest`), les specs `e2e/mail`, les documents ; **l'image `mail-sync` est reconstruite et le service redémarré** : aucune donnée, aucun cookie, aucune session. Le seul effet d'une fenêtre est qu'une ligne de journal écrite avant le redémarrage porte
l'ancien nom (un journal d'avant n'est jamais réécrit). **Connecteur MCP** (les deux questions de `CLAUDE.md`) : **sans objet** — un service de messagerie, aucun outil ; aucune famille de la matrice.

## 4. Preuves attendues (rouge avant, vert après)

1. **Garde de clôture par balayage** (comme `scripts/verify-codes-erreur-anglais.sh`) : aucun ancien événement ni ancienne clé dans `mail-sync/`, `e2e/mail/` ni les scripts ; **un champ passé à un appel mais absent de `SAFE_FIELDS` fait rougir** (une clé renommée d'un côté seulement disparaîtrait du journal en silence) ; rouge sur la révision d'avant.
2. **`pytest`** : chaque événement est émis sous son nom nouveau, avec ses champs sous leurs noms nouveaux (capture du journal) ; la liste `SAFE_FIELDS` ne laisse sortir aucun ancien nom.
3. **`e2e/mail`** : les specs qui lisent `docker logs` cherchent les noms nouveaux et passent **contre les vrais serveurs de messagerie**.
4. **Fenêtre sur la pile réelle** : l'image reconstruite, `e2e:mail`, `verify-*` de la messagerie.

## 5. Les réponses du responsable (décision 1135, 2026-12-01) — les questions posées par la décision 1134

1. **Périmètre : les vingt événements ET les vingt-neuf clés de champs**, avec la liste fermée `SAFE_FIELDS` et sa garde (§4, point 1).
2. **Supervision : aucune.** Le responsable a vérifié qu'aucun outil de production (`scripts/spark/`) ne cherche ces événements ; seules des **vérifications de livraison PASSÉES du contrat** les citent (`docs/PROD_MIGRATIONS.md`, lignes 774, 782, 834 et 849 environ) : **mises à jour avec le lot**.
3. **Les noms** (§2.1, §2.2) : la session les choisit ; le responsable peut en changer un avant la fenêtre.
4. **Connecteur MCP : sans objet** (§3).
5. **Ordre** : M → N → O → P (décision 1135) ; sans migration ; le code se prépare hors de l'arbre.
6. **Les trois fusions et les cinq champs qui commencent à s'écrire : acceptés** (décision 1141, 2026-12-01).
7. **`INC-399`** (les vingt-quatre clés jamais écrites) est confiée à **dd, APRÈS le lot P, en livraison à part** (décision 1141) : le lot P ne la corrige pas — sa garde nomme les vingt-quatre qui restent.

## 6. Ordre, tranches, dépendances

* **Ordre** : après le lot 7 ter (Lot O) ; **sans migration**, donc sans numéro à prendre. Code préparé hors de l'arbre, posé après la livraison du lot O.
* **T1** — le relevé refait (arbre syntaxique, toutes les valeurs), la table arrêtée, la garde **rouge** ; **T2** — le code, les tests, les specs `e2e/mail`, l'image, la fenêtre ; **T3** — les documents et le contrat de déploiement.

## 7. Ce que cette spécification ne prouve pas

Que le relevé soit complet pour les modules ajoutés depuis ce relevé (T1 le refait) ; qu'aucune supervision ne cherche ces noms (question 2).
