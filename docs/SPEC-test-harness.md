# Spécification — Harnais de tests

**Unité :** `CRM-008` (`docs/BACKLOG.md`, chunk 2).
**Documents liés :** `docs/MASTER_PLAN.md` §4 (Definition of Done commune),
`docs/SPEC-permissions-rls.md` §7 (preuves de refus), `docs/SPEC-webapp.md` §13 (commandes),
`docs/DAT.md` §13 (commandes de lancement), `README.md` §7 (tests).

Ce document est écrit **avant** le code du harnais, et **après mesure** du comportement réel des
outils déjà épinglés par le dépôt : `postgres:17.6.1.136` et son `pgtap 1.3.3`,
`@playwright/test@1.62.1`, `vitest@4.1.10`. Les paragraphes intitulés « Mesuré » rapportent une
sortie de commande réellement obtenue le 2026-08-04 sur la pile de développement, pas un
comportement supposé d'après la documentation des outils.

---

## 1. Objet

`CRM-008` livre **l'outillage qui exécute les preuves**, pas les preuves elles-mêmes. La
distinction gouverne tout ce document : un harnais capable de lancer un scénario n'est pas un
scénario, et une commande qui rend `0` sans rien avoir exercé est pire qu'une commande absente —
elle donne une couleur verte à un périmètre vide.

Le dépôt possède déjà, à l'ouverture de cette unité :

- une suite pgTAP de **trois fichiers** dans `supabase/tests/`, exécutée aujourd'hui par trois
  scripts de vérification distincts, chacun réimplémentant sa propre lecture du TAP ;
- Vitest, livré par `CRM-007`, avec 96 tests d'interface ;
- Playwright, livré par `CRM-007`, avec un unique projet `ui` et 13 scénarios ;
- neuf harnais `scripts/verify-*.sh`, qui sont les preuves d'intégration des unités précédentes.

Ce que `CRM-008` ajoute est donc précisément ce qui manque pour que `README.md` §7 cesse de
décrire un état futur :

| Commande | État à l'ouverture de l'unité | Livrée par `CRM-008` |
|---|---|---|
| `npm run test:unit` | livrée par `CRM-007` | inchangée |
| `npm run e2e:ui` | livrée par `CRM-007` | projet nommé explicitement |
| `npm run test:sql` | absente | **oui** |
| `npm run e2e:api` | absente | **oui** |
| `npm run e2e:report` | absente | **oui** |
| `pytest mail-sync/tests` | absente | **non** — porté exclusivement par `CRM-051`, décision 277. **Livrée depuis par `CRM-051`** |
| `npm run e2e:mail` | absente | **non** — voir §8. **Livrée depuis par `CRM-050`**, voir ci-dessous |

## 2. Ce que le harnais n'invente pas

Deux des sept commandes de `README.md` §7 n'avaient **aucun sujet à exercer** avant le chunk 4 ;
les deux ont désormais le leur, et les paragraphes suivants conservent la trace de cette montée :

- `pytest mail-sync/tests` suppose le service `mail-sync`, livré par `CRM-051` ;
- `npm run e2e:mail` suppose Stalwart et un aller-retour d'email réel, livrés par `CRM-050` et
  `CRM-054`.

**Mise à jour, `CRM-050`.** Le projet `mail` est désormais **déclaré et peuplé** : `CRM-050` a
livré Stalwart, ses boîtes, Roundcube et ClamAV, et `e2e/mail/` exerce les protocoles — session
IMAP sur les trois boîtes, soumission SMTP authentifiée, remise par le catch-all et relecture,
détection réelle d'EICAR, et Roundcube à l'écran. Ce que le projet ne prouve **pas encore** est
l'aller-retour d'email **du produit**, qui suppose l'ingestion (`CRM-054`) et l'envoi (`CRM-058`).
**Mise à jour, `CRM-051`.** `pytest mail-sync/tests` a désormais son sujet : le service Python est
livré, et la commande exerce **40 cas** sans pile — configuration et refus sans fuite, état
atomique et corrompu, routes `dev`/`prod`, en-têtes, bornes de corps et journaux JSON. Le
conteneur réel, lui, est prouvé par `scripts/verify-mail-sync.sh` et `e2e/mail/mail-sync.spec.ts`,
qui l'atteignent par le réseau Compose — seul chemin existant, puisque aucun port n'est publié.

Trois conduites étaient possibles. Déclarer les projets vides : rejetée, c'est exactement
l'illusion que `e2e/playwright.config.ts` refusait déjà en toutes lettres depuis `CRM-007`.
Fabriquer un `mail-sync/` minimal pour avoir quelque chose à tester : rejetée, c'est préempter
`CRM-051` et gonfler l'unité au-delà de son énoncé (`CLAUDE.md` §1). Livrer ce qui est livrable et
**nommer** le reste : retenue.

**Arbitrage du responsable — décision 277, INC-023, option 2.** La Definition of Done de
`CRM-008` est bornée aux commandes dont le sujet existe. `pytest mail-sync/tests` appartient à
`CRM-051`; `e2e:mail` appartient aux unités qui livrent ses sujets réels. Cette répartition évite
deux faux remèdes — un projet vide ou un squelette Python sans fonction — et le double comptage
d'une même preuve dans deux unités.

## 3. `npm run test:sql` — exécuteur pgTAP

### 3.1 Ce que `psql` ne dit pas (mesuré)

Une suite pgTAP s'exécute par `psql`. Or `psql` ne connaît rien au protocole TAP : il rend `0` dès
lors que les ordres SQL se sont exécutés, **que les assertions soient vraies ou fausses**.

Mesuré le 2026-08-04, contre `p2enjoy-db` :

| Situation | Sortie TAP | Code de sortie de `psql` |
|---|---|---|
| Suite verte (`0003_seed_socle.test.sql`, 30 assertions) | `ok 1…30` | `0` |
| Une assertion fausse | `not ok 2` + `# Looks like you failed 1 test of 2` | **`0`** |
| Plan annoncé `5`, une seule assertion exécutée | `# Looks like you planned 5 tests but ran 1` | **`0`** |
| Plan annoncé `1`, `finish()` **jamais appelé** | `ok 1`, **aucun diagnostic** | **`0`** |
| Plan annoncé `3`, dernières assertions dans un `savepoint` annulé | `ok 1…3` **et** `# Looks like you planned 3 tests but ran 1` | **`0`** |
| Erreur SQL, avec `ON_ERROR_STOP=1` | message d'erreur | `3` |

Trois conséquences, qui sont la raison d'être de l'exécuteur :

1. **Le code de sortie de `psql` ne peut pas servir de verdict.** Un harnais qui s'y fierait
   rendrait vert sur une suite entièrement rouge. C'est le mode de défaillance le plus grave que
   puisse avoir un outil de test, puisqu'il est silencieux.
2. **Le diagnostic de pgTAP ne suffit pas non plus.** Sans `finish()`, pgTAP n'émet aucune ligne
   `# Looks like you planned` : une suite tronquée — par un `return` prématuré, une erreur avalée,
   un fichier coupé — passerait pour complète. L'exécuteur doit donc comparer **lui-même** l'en-tête
   de plan `1..N` au nombre de lignes `ok` et `not ok` réellement émises.
3. **`ON_ERROR_STOP=1` est obligatoire.** Sans lui, une erreur SQL au milieu d'un fichier laisse la
   suite continuer et le code de sortie reste `0`.
4. **Compter les lignes émises ne suffit pas non plus, et c'est la quatrième mesure de ce
   tableau.** pgTAP tient deux comptes distincts : la **numérotation** des lignes, portée par une
   séquence, et le **compte** que `finish()` relit, porté par une table. Un `rollback to savepoint`
   annule le second et pas le premier. Une suite dont les **dernières** assertions sont prises dans
   un savepoint annulé émet donc autant de lignes que son plan en annonce — l'exécuteur la voit
   complète — alors que pgTAP la déclare tronquée. Mesuré sur trois lignes :

   ```sql
   select plan(3);
   select ok(true, 'hors savepoint');
   savepoint s1;
   select ok(true, 'dans le savepoint');
   select ok(true, 'derniere assertion, dans le meme savepoint');
   rollback to s1;
   select * from finish();
   ```

   Sortie : `ok 1`, `ok 2`, `ok 3`, puis `# Looks like you planned 3 tests but ran 1`. Le contrôle 4
   du §3.2 compare `3` à `3` et **passe**. C'est exactement le mode de défaillance silencieux que ce
   tableau existe pour empêcher, et il visait l'exécuteur lui-même (`docs/JOURNAL.md`, décision 79).

   Les suites `0002` à `0007` restent vertes et plan tenu : toutes se terminent par au moins une
   assertion **hors savepoint**, qui remet le compte d'accord avec la numérotation. C'est la
   différence que la décision 76 avait relevée sans l'élucider.

### 3.2 Contrat de l'exécuteur

`scripts/run-sql-tests.sh`, invoqué par `npm run test:sql`.

- **Périmètre** : tous les fichiers `supabase/tests/*.test.sql`, dans l'ordre lexicographique de
  leur nom — qui est l'ordre des migrations qu'ils accompagnent.
- **Cible** : le conteneur du service `db` de la pile de développement, désigné par `conteneur db`
  (`scripts/lib/conteneur.sh`, `CRM-115` T2). L'exécuteur **ne démarre ni
  n'arrête rien** ; il échoue explicitement si le conteneur est absent, comme le font déjà les
  neuf `scripts/verify-*.sh`.
- **Verdict par fichier**, dans cet ordre :
  1. si `psql` sort en erreur (code ≠ `0`) → **échec**, la sortie brute est reproduite ;
  2. si aucune ligne `1..N` n'est trouvée → **échec** : le fichier n'a pas produit de plan, il
     n'est donc pas une suite pgTAP exécutée ;
  3. si au moins une ligne `not ok` est présente → **échec**, les lignes `not ok` et leurs
     diagnostics `#` sont reproduits ;
  4. si `N` diffère du nombre de lignes `ok` + `not ok` → **échec**, l'écart est chiffré ;
  5. si pgTAP a émis un diagnostic de plan — une ligne `# Looks like you planned` — → **échec**,
     la ligne est reproduite. Ce contrôle est **indépendant** du précédent et ne le double pas : le
     contrôle 4 compare le plan aux lignes **émises**, celui-ci au compte que pgTAP a
     **enregistré**, et les deux divergent dès qu'un `rollback to savepoint` intervient après la
     dernière assertion (§3.1, mesure 4) ;
  6. sinon → **succès**, avec le nombre d'assertions.
- **Verdict global** : `0` si et seulement si tous les fichiers réussissent ; `1` sinon.
- **Options** : un ou plusieurs chemins de fichiers en arguments restreignent le périmètre ;
  `--help` décrit l'usage. Aucune autre option — un exécuteur de tests n'a pas de mode dégradé.
- **Aucune écriture** : les suites livrées ouvrent une transaction et l'annulent. L'exécuteur ne
  crée, ne modifie et ne supprime rien par lui-même.

**Contrainte que le contrôle 5 impose aux suites.** Une suite se **termine hors savepoint**, par au
moins une assertion de fond — jamais par une assertion ajoutée pour le compte. La contrainte n'est
pas une commodité d'outillage : une suite qui finit dans un savepoint annulé n'a pas seulement un
compte faux, elle a des preuves finales que pgTAP n'a pas enregistrées.

### 3.3 Sortie

Une ligne par fichier, verte ou rouge, puis un total. Le format reprend celui des
`scripts/verify-*.sh`, afin qu'un lecteur du dépôt n'ait qu'une convention à connaître.

```
  OK    supabase/tests/0001_identite_et_cloisonnement.test.sql — 70 assertions
  OK    supabase/tests/0002_fonctions_autorisation.test.sql — 127 assertions
  OK    supabase/tests/0003_seed_socle.test.sql — 30 assertions

  3 fichiers, 227 assertions, aucune anomalie.
```

### 3.4 Ce que l'exécuteur ne fait pas

Il ne remplace pas les suites pgTAP déjà exécutées par `scripts/verify-migrations.sh`,
`verify-authz.sh` et `verify-seed.sh`. Ces trois scripts sont les preuves de `CRM-003`, `CRM-010`
et `CRM-005` ; les réécrire pour qu'ils délèguent à l'exécuteur mêlerait quatre unités dans un même
commit, contre `CLAUDE.md` §13. La duplication de lecture du TAP est donc **connue et assumée pour
l'instant** ; elle est nommée au §11 comme une limite, non masquée.

### 3.5 Restaurer une ancienne migration signifie rejouer le runner courant

Un harnais historique peut dégrader puis réappliquer la migration de son unité pour prouver sa
convergence. Dès qu'une migration ultérieure révise un objet de cette unité, cette réapplication
isolée ne constitue toutefois plus une restauration : elle laisse la base dans un état que le
runner ne produit jamais.

Le retour à l'état courant doit donc appeler le service `migrations-runner` sur **tout** le
répertoire, avec une commande synchrone qui attend son code de sortie. Une liste manuelle de
« migrations suivantes » est interdite : elle devient fausse à chaque nouvelle révision et peut
laisser les suites suivantes mesurer un état intermédiaire. Une restauration réussie est suivie
de la suite globale concernée ; le code zéro du runner seul ne suffit pas.

**Révisé par `CRM-096` T3, 2026-09-30 (décision 616).** Le runner tient désormais un registre
(`docs/DAT.md` §3.2 bis) et n'applique que les fichiers qui n'y sont pas : relancé tel quel, il
n'appliquerait **rien**, et la base resterait dégradée derrière un « 0 fichier(s) appliqué(s) avec
succès » — mesuré sur une politique de `tracks` volontairement ouverte. Toute restauration appelle
donc d'abord `rejeu_complet_au_prochain_passage` (`scripts/lib/registre.sh`), qui vide le registre de la
base de développement : le passage suivant est une **adoption**, qui rejoue tout le répertoire puis le
réinscrit. La fonction refuse d'agir si le fichier d'environnement ne porte pas le profil `dev`.

**Révisé le 2026-10-24 (décision 675, INC-289).** L'adoption ne restaure plus : rejouer le répertoire entier sur une
base peuplée échoue dès qu'une migration retire une colonne ou change une signature — mesuré, `0089` échoue déjà depuis
`0099`, et la bascule de `CRM-111` (alors numérotée `0102`, décision 677) en ferait échouer dix-neuf autres. **Un harnais qui dégrade la structure restaure la base
de développement en la RECONSTRUISANT** : base vidée, répertoire appliqué dans l'ordre, seed rejoué — le chemin de
`./resetMe.sh`. La reconstruction, comme le rejeu qu'elle remplace, est suivie de la suite globale concernée.
`rejeu_complet_au_prochain_passage` cesse d'être un moyen de restauration. **Le mode opératoire** — une pile partagée
entre sessions ne se détruit pas à chaque restauration — **est mesuré et spécifié par `CRM-111` T1 bis**, avant la
bascule T2 ; tout écart à la reconstruction à neuf revient au responsable. **Spécifié au §3.6** (décision 682).

La restauration du schéma ne remplace pas le **ménage des données d'essai**. Un harnais qui crée
des lignes réservées les retire avant toute suite globale et constate leur absence ; son
`trap EXIT` n'est qu'une sécurité d'interruption. SQL, API ou UI exécutés pendant que le jeu
d'essai subsiste mesureraient le harnais, pas le seed courant (décision 296, INC-061).

### 3.6 Reconstruire la base de développement — le mode opératoire (`CRM-111` T1 bis, décision 682)

*Mesuré le 2026-10-24 sur la pile de développement, avant le code (`docs/JOURNAL.md`, décision 682).* Le §3.5 dit **quoi**
faire — reconstruire à neuf. Ce paragraphe dit **comment**, sur une pile que plusieurs sessions partagent et qui ne se
détruit pas à chaque restauration.

**Ce qui est reconstruit, et pourquoi pas davantage.** La base, et ce qui n'est qu'un **dérivé** de la base :

| Détruit et recréé | Motif, mesuré |
|---|---|
| le cluster PostgreSQL (`supabase/docker/volumes/db/data`) | c'est la base ; elle repart des scripts d'initialisation de l'image |
| les conteneurs `db`, `migrations-runner`, `storage`, `realtime`, `rest`, `meta`, `studio`, `mail-sync` | ils tiennent une connexion, un cache de schéma ou un journal de la base détruite ; `storage` rejoue ses propres migrations sur la base neuve |
| les boîtes de Stalwart (volume `stalwart-data`), le cache de Roundcube (`roundcube-data`), avec `stalwart`, `stalwart-init` et `roundcube` | **mesuré** : conservées, elles gardent les messages du seed précédent, adressés à l'adresse générée d'une affaire qui n'existe plus ; le seed les retrouve, ne renvoie rien, et échoue sur « le message adressé à la card c1 n'a pas été classé » |
| l'état de `mail-sync` (volume `mail-sync-state`) | **mesuré** : ce sont ses curseurs de relève sur des comptes de la base détruite ; il échoue de la même façon |

**Conservés**, parce qu'ils ne dérivent pas de la base : MinIO (`minio-data` — un objet orphelin ne gêne rien), les
signatures de ClamAV (`clamav-data`, longues à retélécharger), les dépendances de la webapp (`webapp-node-modules`),
l'état chiffré du connecteur (`mcp-etat`), Keycloak, Kong, `functions`, `ollama-simulator`, `webapp`, `mcp`. Ces conteneurs
**ne sont pas recréés** : ils joignent les services recréés par leur nom sur le réseau Compose.

**La séquence**, `reconstruire_base_dev` (`scripts/lib/reconstruction.sh`), dans cet ordre :

1. **Garde de profil** : refus si le fichier d'environnement ne porte pas `P2ENJOY_ENV_PROFILE=dev` — même garde que
   `./resetMe.sh`. Rien n'est arrêté avant ce contrôle.
2. **Verrou** : `flock` sur un fichier de verrou de l'hôte (`/tmp/p2enjoy-crm-reconstruction.lock`). Deux sessions qui
   reconstruisent la même pile en même temps se suivent au lieu de se détruire l'une l'autre.
3. **Retrait** des conteneurs du tableau (`docker compose … rm -sf`), puis des trois volumes dérivés.
4. **Destruction du cluster** par un conteneur jetable de l'image du service `db`, comme `./resetMe.sh` : le répertoire
   appartient au compte du conteneur.
5. **Remontée** : `docker compose --env-file .env -f docker-compose.yml -f docker-compose.dev.yml up -d --wait --no-recreate` (`INC-298`, décision 1074 : elle ne CRÉE que ce qu'elle a retiré ; un service conservé dont l'image a été reconstruite — `verify-scripts.sh` §7 reconstruit celle de `webapp` — n'est pas recréé : il démarrerait avant `storage`, `realtime`, `meta` et `studio` et décalerait les adresses du réseau, que les workers de Kong tiennent encore). Le
   runner trouve une base sans registre : son passage est une **adoption sur base vide**, c'est-à-dire la construction
   du répertoire **dans l'ordre**. `rest` attend sa fin.
5 bis. **Kong rechargé** (`INC-298` (b), décision 1102) : `reconstruction_recharger_kong` — `kong reload` dans le conteneur Kong, qui n'est pas recréé — AVANT la sonde d'`INC-366` ; chacun de ses seize workers garde sinon l'ancienne adresse d'un amont recréé (§3.25, l'A/B du 2026-11-30). Un rechargement qui échoue fait échouer la reconstruction.
6. **Seed** : `supabase/seed/apply-seed.sh`.
6 bis. **`mcp` redémarré** (`INC-392`, décision 1106) : `reconstruction_republier_socle` — `docker restart` du conteneur `mcp` (qui n'est pas recréé), puis l'attente de `connector_instructions.base` non vide et de l'état `healthy` : le service publie son socle d'instructions À SON DÉMARRAGE, le seed ne le pose pas (`docs/SPEC-seed.md` §56), et la base neuve le porte vide.
7. **Constat** : le registre porte une ligne par fichier du répertoire, toutes en mode `adoption`, et aucun service de la
   pile n'est hors d'état `healthy`. Un constat faux rend un code non nul, avec le motif.

**Coût mesuré : 48 à 60 s**, seed compris (contre une à deux minutes pour `./resetMe.sh`, qui retélécharge en plus les
signatures de ClamAV). Juste après : `scripts/verify-seed.sh` **52 contrôles, aucune anomalie** ; `e2e/api/inbox.spec.ts`
**9/9** (stockage, pièce jointe, courrier relevé) ; les vingt conteneurs citent les deux fichiers Compose
(`docs/CloudWorker.md` §2.2 *bis*).

**Une option, et une seule** : `--sans-seed`, pour un harnais qui enchaîne lui-même une autre reconstruction ou qui
applique le seed après ses propres préparatifs. Le constat de l'étape 7 vaut alors sans le seed.

**Ce que la reconstruction efface, et ce que chaque harnais en fait.** Tout ce qui vivait dans la base — jeu d'essai
compris — disparaît. Un harnais qui reconstruit puis poursuit avec des lignes d'essai créées **avant** doit les
recréer après ; un jeton déjà obtenu reste valable (Keycloak n'est pas touché, les identifiants du seed sont stables).
Un harnais ne reconstruit que **s'il a dégradé la structure** ; une mutation de données seule se défait par son propre
ménage (§3.5, dernier alinéa).

**Ce que la reconstruction ne permet pas.** Elle n'est pas un outil de mise au point d'une migration sur une base
peuplée de données réelles : en développement, la base n'en a pas d'autres que celles du seed. Elle n'est **jamais**
appelée hors du profil `dev`.

**La preuve d'adoption de `scripts/verify-migrations.sh`** suit l'invariant du `docs/DAT.md` §3.2 révisé :

- **base neuve dans l'ordre** : une reconstruction, dont le runner journalise une adoption de `N` fichiers et inscrit
  `N` lignes en mode `adoption` ;
- **base à jour, rien appliqué** : le passage suivant rend « `0 à appliquer` » ;
- **chaque fichier se rejoue sur l'état qu'il vient de produire** : le **vrai runner**, sur une base neuve (`db` et
  `storage` seuls remontés), reçoit par `MIGRATIONS_DIR` un répertoire temporaire où chaque fichier `NNNN_nom.sql` est
  suivi de sa copie à l'identique `NNNN_nom_rejeu.sql` — l'ordre des octets place la copie immédiatement après
  l'original, avant `NNNN+1`. Un passage en `0` sur `2N` fichiers prouve l'idempotence locale de chacun. **Mesuré le
  2026-10-24 : 206 fichiers appliqués, code 0, en 29 s.** Une reconstruction normale suit, puisque le registre de
  cette base porte les copies ;
- **non-complaisance** : le même répertoire doublé, augmenté d'un fichier sentinelle qui crée une table sans `if not
  exists`, fait échouer le runner sur la copie de la sentinelle ;
- **l'ancienne preuve est retirée, et son motif reste écrit dans le fichier** : l'adoption d'une base **peuplée** est
  **rouge depuis `0099`** — mesuré le 2026-10-24, `0089_plateforme.sql` : « cannot change return type of existing
  function » — et elle n'est plus un invariant (décision 675).

**Les quinze autres harnais** remplacent leur `rejeu_complet_au_prochain_passage` suivi du runner par
`reconstruire_base_dev`, recréent après elle le jeu d'essai qu'ils emploient encore, et retirent les contrôles qui
prouvaient l'adoption sur base peuplée, avec leur motif écrit en place. `rejeu_complet_au_prochain_passage` et
`scripts/lib/registre.sh` disparaissent avec leur dernier appelant.

**Prouvé par `scripts/verify-reconstruction.sh`** : refus hors profil `dev` sans rien arrêter ; une table sentinelle
posée dans `public` disparaît ; le registre porte `N` lignes en adoption ; tous les services `healthy` ; le seed
convergent (`verify-seed.sh` sans anomalie) ; les conteneurs conservés n'ont pas été recréés (même identifiant avant et
après).

**Connecteur MCP : sans objet** — c'est de l'outillage de développement, pas une fonctionnalité du produit.

### 3.6 bis Une reconstruction ne laisse jamais une base vide en silence — INC-366

**Mesuré** (2026-11-25) : un harnais qui avait laissé un résidu a déclenché la reconstruction de garde (§3.8) ; le seed a reçu, juste après la remontée « saine » de la pile,
une page HTML 404 — le catch-all de Kong — là où il attendait la route REST, et la base est restée migrée mais vide, sans que personne le lise.
**La règle.** Avant le seed, `reconstruire_base_dev` attend (90 s au plus) qu'une route REST (`/rest/v1/workspaces`) réponde **en JSON sous un statut 2xx** — « healthy »
dit que le conteneur tourne, non que Kong sert la route. Le seed est joué ; s'il échoue, il est rejoué **une fois** après 20 s ; si les deux essais échouent, la
reconstruction écrit « **BASE NON SEEDÉE** — la base est migrée et VIDE » en rouge et rend un échec. **Preuve** : `scripts/verify-reconstruction.sh --seed-seul`, sans rien
reconstruire (une fausse API HTML refusée, une fausse API JSON acceptée, le seed qui échoue deux fois, qui réussit au second essai, qui réussit d'emblée).

### 3.7 Dégrader le seul bloc visé, depuis sa définition en base (`CRM-111` T2.3.3, INC-304, décision 704)

*Mesuré le 2026-10-26.* Un harnais qui dégradait une fonction en **rejouant une migration ancienne** la ramenait à une
version qu'une migration postérieure a redéfinie. Quand un paramètre ou un type de retour change — `move_card` passant de
`card_id` à `p_placement` par la `0114` —, le rejeu échoue en cours de fichier (« cannot change name of input
parameter »), **après en avoir appliqué une partie**, et la base sort à moitié ramenée en arrière, en silence derrière un
`|| true` : la `0013` rejouée redéfinit au passage `app.can_write_card` dans sa forme d'origine, qui lit `cards`.

**La règle.** Une **fonction** se dégrade et se restaure depuis sa définition **en base** (`pg_get_functiondef`), par
`scripts/lib/degradation.sh` : `degradation_fonction <signature> <fragment> <remplacement>` remplace un fragment qui doit
apparaître exactement une fois — sinon le contrôle est déclaré non concluant —, dans une transaction ;
`degradations_restaurer`, posé dans le `trap`, réapplique les définitions d'origine. Une **structure** dégradée —
contrainte, clé, privilège — se répare par la **reconstruction** (§3.6). Un harnais dont le **sujet** est une partie
d'une migration ancienne — la table de liaison de la `0019` — la rejoue **privée** de la fonction dont une migration
postérieure est l'autorité (`migration_sans_fonction`). Aucun harnais ne rejoue plus une migration ancienne pour
dégrader ou pour restaurer. Appliqué par T2.3.3 à `verify-move-card.sh`, `verify-valeurs-champs.sh`,
`verify-transition-required-fields.sh`, `verify-colonnes-protegees.sh` et `verify-copie-workflow.sh` ; par T2.3.4 à
`verify-move-card-to-channel.sh` et `verify-timeline.sh`, qui restauraient en rejouant les migrations 16, 17 et 20 — la 17
rejouée supprimait `move_card_to_channel` par rattachement, de mêmes types d'arguments, pour remettre la forme par
affaire ; par T2.3.5 à `verify-armement-sequences.sh`, qui dégradait en rejouant la `0060` entière ; par T2.3.7 à `verify-change-channel-workflow.sh`, dont la section 2 rejoue la `0020` — son sujet — privée de `change_channel_workflow`. `migration_sans_fonction` saute désormais les chaînes SQL : un `comment on function … is '…; …'` portait un point-virgule dans son texte et survivait au retrait. Un objet **isolé** — un index, un déclencheur — peut aussi se restaurer depuis sa définition lue en base (`pg_get_indexdef`, `pg_get_triggerdef`), à l'octet près et constaté, quand rien d'autre n'a été touché. Par T1 ter (INC-304, close) à `verify-analytique.sh`, `verify-mentions.sh`, `verify-notifications.sh`, `verify-sequences-relance.sh` et `verify-signature-identite.sh` — une contrainte, une politique, un privilège ou la publication s'y dégradent par l'instruction seule et se restaurent depuis leur définition relue en base —, à `verify-rendu-modeles-emails.sh` (dégradations lues en base — INC-366 b : la « source composée » rejouait la `0056` et déposait une seconde surcharge du rendu) et à `verify-droits-fins.sh`, dont la chaîne de rejeux est retirée ; tous portent la garde du §3.8.

### 3.8 La garde d'empreinte (`CRM-111` T1 ter, INC-304, décision 701)

*Écrite le 2026-11-01, avant le code.* Le §3.7 dit comment un harnais **ne doit plus** ramener une fonction en arrière ;
rien ne mesurait encore s'il le faisait quand même. **La garde.** Tout harnais qui injecte un fichier de migration dans
`psql` pose `scripts/lib/empreinte.sh` : `empreinte_relever` à l'ouverture, avant son premier rejeu ;
`empreinte_garantir` à la sortie, dans son `trap`, après sa propre restauration. L'empreinte est le texte de
`pg_dump --schema-only` des schémas `public` et `app`, **sans les lignes `\restrict` et `\unrestrict`** — mesuré : elles
portent une clé tirée au hasard à chaque appel depuis PostgreSQL 17.6, et deux relevés bruts de la même base diffèrent.
Si l'empreinte de sortie diffère de celle d'ouverture, la garde **le dit** sur la sortie d'erreur, garde les deux relevés
et leur différentiel pour le diagnostic, et **reconstruit** la base (§3.6) ; sinon elle se tait et retire ses relevés.
Une écriture de données ne change pas l'empreinte ; une fonction réappliquée à l'identique non plus.

**Ce que la garde ne remplace pas.** Elle répare après coup ; elle ne rend pas juste un harnais qui dégrade la mauvaise
définition. Un harnais dont l'empreinte diffère à la sortie est **corrigé** selon le §3.7 — dégrader depuis la base, ou
depuis une source composée sur la dernière autorité de la fonction —, la garde restant posée.

**Prouvé par `scripts/verify-empreinte.sh`** : deux `pg_dump` bruts diffèrent et deux relevés filtrés sont égaux ; une
mise à jour de ligne ne fait rien reconstruire ; une fonction redéfinie change l'empreinte, et sa définition d'origine
réappliquée la rétablit ; une table sentinelle posée entre les deux relevés fait reconstruire, la garde le dit et nomme la
sentinelle dans son différentiel, et l'empreinte de sortie redevient celle d'ouverture.

**Connecteur MCP : sans objet** (décision 701) — outillage de développement.

### 3.9 Le verrou de campagne — `test:sql`, `e2e:*`, le seed et le build ne se disputent plus l'état (INC-177, décision 990)

**Mesuré** (INC-177, décision 476) : `npm run test:sql` lancé pendant `npm run e2e:ui` rend cinq fichiers rouges, et un
`npm run build` nu écrase le `webapp/dist` que la campagne sert (« Configuration incomplète »). Aucun de ces verdicts ne
parle du produit, et rien dans le dépôt ne signalait la collision.

**Le verrou.** `scripts/lib/campagne.sh` pose un verrou **hors de l'arbre de travail** :
`${XDG_RUNTIME_DIR:-/tmp}/p2enjoy-crm-campagne/<empreinte du chemin du dépôt>/verrou` — jamais committé, jamais dans
`git clean`. Il porte un PID, l'instant de début, la commande et le nom de la session (`CAMPAGNE_NOM`, sinon l'utilisateur
et le terminal).

**L'ouverture en une fois.** `scripts/lib/campagne.sh ouvrir [--nom <nom>] -- <commande…>` prend le verrou, exporte
`CAMPAGNE_JETON=<identifiant>`, exécute la commande, rend son code de sortie et libère le verrou à la sortie (`trap`, y
compris sur un signal). Tout enfant qui présente le jeton **traverse** le verrou : c'est ainsi qu'une campagne complète
enchaîne `test:sql`, `e2e:api`, `e2e:ui`, `e2e:mail`, le seed et le build sans jamais se refuser à elle-même.

**Les commandes gardées** appellent `campagne_garde <nom>` (fonction du même fichier) en tête : `scripts/run-sql-tests.sh`,
le `globalSetup` de Playwright (`e2e/`), `supabase/seed/apply-seed.sh`, `scripts/lib/reconstruction.sh` et
`npm run build` **quand le port 4173 écoute** (`prebuild`, `campagne.sh garde-build` ; le port se règle par
`CAMPAGNE_PORT_APERCU`). Sans jeton :
- aucun verrou vivant : la commande prend le verrou pour sa propre durée. Un script le rend à sa sortie lorsqu'aucun trap
  ne le supplante ; sinon son processus terminé laisse un verrou **mort**, que la commande suivante reprend en le disant
  (`statut` le dit aussi) ;
- un verrou vivant — le PID répond **et** son instant de début est celui du processus — : elle **refuse d'emblée** (code
  75), en nommant le détenteur, sa commande et son ancienneté ;
- un verrou mort (PID absent ou réutilisé) : il est repris, et le dit.

**Ce qui n'est pas gardé** : les lectures (`psql` en lecture seule, `git`), `npm run test:unit` (Vitest sans base) et
`scripts/verifier.sh`, qui ne touche que la production — la pile de développement n'y est pour rien.

**Sorties de secours.** `CAMPAGNE_ATTENDRE=<secondes>` attend le verrou au lieu de refuser ; `CAMPAGNE_FORCER=1` passe outre
et l'écrit en rouge dans la sortie ; `campagne.sh statut` nomme le détenteur ; `campagne.sh liberer` ne retire qu'un verrou
mort (`--forcer` pour un vivant).

**Playwright.** `e2e/playwright.config.ts` pose la garde au chargement de la configuration (processus principal) : il appelle
`campagne.sh garde playwright --pid <pid>`, exporte le jeton reçu — les workers, qui rechargent le fichier, le présentent et
traversent —, et rend le verrou à sa sortie s'il l'a pris. Une panne d'infrastructure de la garde (script absent) est écrite sur
l'erreur standard et ne bloque pas la preuve.

**Preuve.** `scripts/verify-campagne.sh` (33 contrôles, sans pile ; le verrou du harnais vit dans un répertoire jetable) : deux commandes gardées lancées de front — la seconde est **refusée avec le
détenteur nommé**, puis passe une fois le verrou libéré ; un enfant avec jeton traverse ; un verrou mort est repris ; le
verrou est hors de l'arbre (`git status` propre). Connecteur MCP : sans objet (outillage de développement).

### 3.10 Une migration ne se pousse pas sans ses types — le contrôle du `pre-push` (INC-165, décision 992)

**Mesuré** (INC-165) : la tranche 2 c de `CRM-081` a livré trois objets de base sans régénérer `webapp/src/lib/database.types.ts` ;
`npm run typecheck` rougissait pour tout le monde, et rien ne l'avait signalé : `types:check` n'est joué que par quelques harnais, et la
campagne de fin de session « les exécute lorsqu'elle en a le temps ». **Arbitrage du responsable (2026-11-25)** : un contrôle avant
le push, plutôt que rien.

**La règle.** Pour chaque commit poussé (hors fusions) : si une migration de `supabase/migrations/` est AJOUTÉE ou MODIFIÉE, alors
`webapp/src/lib/database.types.ts` l'est aussi **dans le même commit** — sinon le push est refusé, le message nomme le commit et la
migration. **Le marqueur** : une migration sans effet sur les types (une fonction interne, une donnée, un index) le dit dans un
commentaire : `-- sans effet de types : <motif>`. Un commit qui ne fait que supprimer une migration n'est pas jugé.

**Ce que c'est, et ce que ce n'est pas.** Une heuristique SANS PILE — `.githooks/lib/types-a-jour.sh`, appelée par `.githooks/pre-push`
— : elle n'attrape pas une régénération oubliée dans un commit qui touche les types pour une autre raison. Le contrôle exact reste
`npm run types:check` (il exige la base). **Mesuré sur l'historique** : sur les 40 derniers commits qui touchent une migration, 19
auraient été refusés — des migrations de fonctions sans effet sur les types, qui devront dire leur marqueur.
**Preuve** : `scripts/verify-crochets-git.sh` (section 6 bis), qui joue les crochets réels dans des dépôts jetables : la migration
seule refusée (message nommant la migration, les types et le marqueur) ; les types dans un commit distinct ne suffisent pas ; la
migration et ses types acceptées ; le marqueur accepté ; un commit sans migration et un retrait libres. Connecteur MCP : sans objet.

### 3.11 Les résidus de DONNÉES se mesurent — le relevé avant et après (INC-142, décision 992)

*Écrite le 2026-11-25, avant le code.* La garde d'empreinte (§3.8) mesure la **structure** de la base ; rien ne mesurait ses **données**. Or une preuve qui crée une ligne qu'aucun `DELETE` client ne retire — un track, un channel, une carte,
un contact — la laisse derrière elle, et toute assertion à compteur d'une autre suite devient rouge sans que la preuve fautive soit nommée (INC-142, mesuré le 2026-08-14 : `public.tracks` portait 7 lignes pour 5 attendues).

**L'outil.** `scripts/mesurer-residus.sh` relève, pour chaque table de `public` portant un `id` uuid, les identifiants de ses lignes (`relever <fichier>`), puis compare l'état courant à un relevé (`comparer <fichier>`) : les lignes AJOUTÉES et
RETIRÉES, table par table, avec un aperçu des trois premières lignes ajoutées (la ligne en JSON, tronquée) — de quoi nommer la preuve fautive. `autour -- <commande…>` relève, joue la commande et compare ; il rend 1 si la commande échoue
OU si elle laisse un écart. **Les tables exclues** sont celles que l'application remplit d'elle-même, sans qu'une preuve en soit responsable : `card_events`, `notifications`, `sso_sessions`, `webhook_deliveries`, `profiles`.
**La règle de purge** que la fiche posait reste : une preuve qui crée une ligne inaccessible au `DELETE` client la purge par la clé de service dans son `finally`.

**Mesuré à l'écriture** (2026-11-25) : sur la base de développement, 543 lignes relevées ; `e2e/ui/administration-arborescence.spec.ts`, la preuve même que la fiche citait (10 scénarios), joué sous l'outil **ne laisse aucune ligne** — la purge par la clé de service y est
désormais faite. **Preuve de l'outil** : `scripts/verify-residus.sh` (8 contrôles) — il se tait à vide, nomme la table, le compte et la ligne d'un résidu déposé, se tait de nouveau une fois la ligne retirée, rend 1 pour une commande qui réussit en laissant une ligne,
rend un échec pour une commande qui échoue, et ne relève pas les cinq tables exclues. **Ce que cela ne prouve pas** : que chacune des 322 suites est propre — cela se joue à la campagne complète de la session de livraison, `autour -- <campagne>`, qui nomme alors chaque table et chaque ligne
laissée. Connecteur MCP : sans objet.

### 3.12 Les sources restent du texte — aucun octet NUL (INC-247)

*Écrite le 2026-11-25, avant le code.* Un octet NUL littéral dans un fichier source le rend **binaire** pour l'outillage : `git diff` rend « Binary files differ » et la revue est aveugle ; `grep` et `ripgrep` le sautent, si bien qu'une recherche de symbole à
travers le dépôt ne le trouve jamais. **Mesuré** (2026-11-25) sur les fichiers suivis : trois octets NUL, dans `webapp/src/lib/administration-workflows.ts` (deux : le séparateur d'une clé composite, et le commentaire qui le nomme) et `webapp/src/lib/sommeil-fil.ts` (un : le même séparateur).
**La règle.** Un NUL voulu s'écrit `\0`, l'échappement de U+0000 : la valeur d'exécution est identique, le fichier redevient du texte. **Le contrôle** — `webapp/src/lib/sources-sans-octet-nul.test.ts`, joué par `npm run test:unit` — parcourt les sources suivies
(`webapp`, `e2e`, `scripts`, `supabase`, `docs`, `mcp`, `.githooks`) et refuse tout octet NUL, en nommant le fichier : il ferme la classe, pas les seuls cas connus. Rouge avant la correction (les deux fichiers nommés), vert après. Connecteur MCP : sans objet.

### 3.13 Lire un journal dans une variable avant de le filtrer (INC-306)

*Écrite le 2026-11-25, avant le code.* `docker logs … | grep -q …`, sous `set -o pipefail`, est un faux verdict aléatoire : `grep -q` sort à la première correspondance, `docker logs` reçoit `SIGPIPE` (code 141) et le tube rend un échec alors que la chaîne est présente. **Reproduit**
(2026-11-25) : un producteur de 3 Mo dont la première ligne correspond rend **141 cinq fois sur cinq**. Le défaut avait été corrigé dans `verify-mail-sync.sh` (INC-106) et est revenu dans `verify-mail-infra.sh` — **quatre occurrences**, dont une plus grave que le faux échec : le contrôle « le journal Stalwart reste sans WARN ni ERROR » écrit « ok » quand le tube
échoue, c'est-à-dire qu'un SIGPIPE y **cache** un avertissement. **La règle.** Le journal se lit dans une variable (`JOURNAL=$(docker logs … 2>&1 || true)`), puis `grep -q … <<<"$JOURNAL"` — ou une substitution de processus. **Le contrôle** —
`webapp/src/lib/scripts-sans-sigpipe.test.ts`, joué par `npm run test:unit` — refuse la forme `docker logs … | grep -q` (continuations `\` comprises) dans tout `scripts/*.sh` ; rouge avant (les quatre lignes nommées), vert après. Connecteur MCP : sans objet.

### 3.14 Un harnais énumère le compte qu'il attend — `verify-session-sso.sh` (INC-297)

*Écrite le 2026-11-25, avant le code.* `verify-session-sso.sh` exigeait « Tests 134 passed », puis 141, puis `24 passed` côté API : à chaque test ajouté à `supabase/functions/session`, il rougissait sans défaut du produit (INC-297, famille d'INC-125, INC-141 et INC-191, dont §7.2 pose la règle).
**La règle.** Un compte attendu s'ÉNUME sans rien exécuter, puis se CONFRONTE à ce que l'exécution rapporte : `scripts/lib/decomptes.sh` — `decompte_unites` (la liste de vitest) et `decompte_scenarios` (le `--list` de Playwright) — rend le compte, ou **échoue** si l'énumération ne trouve rien : un compte vide serait le « 0 passed » qu'un `grep` laisse passer.
`verify-session-sso.sh` le lit au début des sections 8 et 9. **Ce que cela change à la garde de campagne (§3.9)** : `--list` n'exécute rien et ne mesure ni la base ni `webapp/dist` ; la configuration Playwright ne pose donc plus le verrou pour lui — sinon une énumération lancée PENDANT une campagne était refusée et rendait un décompte vide.
**Preuve** : `scripts/verify-decomptes.sh` (6 contrôles, sans pile) — le compte énuméré égale celui de l'exécution (141) ; **un test ajouté** (un fichier jetable, retiré dans un `trap`) fait passer 141 à 142 des deux côtés, là où une constante aurait rougi ; un répertoire sans test et un fichier de scénarios inexistant échouent ; l'énumération passe sous un verrou vivant
— **rouge sans la garde du `--list`** (« rend 'rien' au lieu de '24' »), vert avec. Connecteur MCP : sans objet.

### 3.15 Une valeur devenue fausse se refuse — les valeurs exigées de `.env` (INC-274)

*Écrite le 2026-11-25, avant le code.* Un `.env` existant n'est jamais réécrit ; `env_validate` ne contrôle que la **présence** et les marqueurs `CHANGE_ME_*` ; `DEV_VARIABLES_AJOUTEES` ne complète que les variables **absentes**. Une valeur **devenue fausse** passait donc en silence : mesuré le 2026-10-20, un `.env` à
`PGRST_DB_EXTRA_SEARCH_PATH=public,extensions` — valeur d'avant le commit `538525c6` — alors que le contrat exige `public,extensions,app` faisait répondre 400 cinq scénarios de recherche plein texte, sans que rien ne désigne la cause.
**La règle** (issue 1 de la fiche, tranchée par la session de livraison). `scripts/lib/env.sh` porte une liste explicite, `DEV_VALEURS_EXIGEES`, des variables dont le contrat est une valeur EXACTE ; `env_require_dev_valeurs_exigees` compare la valeur du `.env` à celle de **`.env.example`** — jamais recopiée dans la liste, une copie de plus divergerait à son tour — et refuse, en nommant la variable, la valeur trouvée et
la valeur du contrat, avant Docker (`runDev.sh`) et avant toute destruction (`resetMe.sh`). Une variable de la liste que le gabarit ne définit pas est une erreur : la liste a vieilli. **Ce que la liste n'est pas** : exiger toute valeur du gabarit refuserait les ports et les secrets que le développeur règle légitimement ; la liste commence à la seule variable mesurée, et chaque unité qui change une valeur de contrat l'y inscrit.
**Preuve** : `scripts/verify-scripts.sh` (trois contrôles : `runDev.sh` refuse la valeur périmée et nomme celle du contrat ; `resetMe.sh` la refuse avant toute destruction ; une valeur exigée laissée vide est refusée) — **rouge sans la garde** (le même `.env` périmé était accepté, code 0), vert avec ; le harnais entier : 118 vérifications, aucune anomalie. Connecteur MCP : sans objet.

### 3.16 Aucun harnais sans borne de temps — INC-367

*Écrite le 2026-11-25, avant le code.* **Mesuré** : `verify-scripts.sh` est resté 48 245 s dans une construction d'image et a gardé le verrou de campagne : toutes les sessions ont été gelées 13 h 24, sans qu'aucun message ne dise ce qui attendait.
**La règle.** (1) Une commande de harnais qui dépend du réseau ou d'un démon et peut bloquer — `docker build`, `docker compose … build`, `docker pull` — passe par `borner <s> …` (`scripts/lib/borne.sh`) : au-delà de la borne, la commande reçoit `TERM`, puis `KILL` 15 s plus tard ; l'échec est NOMMÉ (« DÉLAI DÉPASSÉ après N s : <commande> ») et rend 124 ; le harnais le rapporte comme un échec, jamais comme un silence. La borne par défaut des constructions est de 1200 s (`VERIFY_BUILD_DELAI`). (2) Le verrou de campagne a une durée maximale : `campagne.sh ouvrir` arrête la commande et ses descendants au bout de `CAMPAGNE_DUREE_MAX` secondes (21 600 par défaut, `--duree-max` à l'ouverture), le dit, libère le verrou et rend 124 ; la borne ne s'ôte pas, elle se relève, et seul un entier positif est accepté (sinon refus, code 64). (3) Le contrôle de sources `webapp/src/lib/scripts-bornes.test.ts` refuse toute construction ou tout `docker pull` d'un script qui ne passe pas par `borner` ou `timeout`.
**Ce que cela ne couvre pas** : les `curl` locaux sans `--max-time`, sous la seule borne du verrou. **Preuve** : `scripts/verify-campagne.sh` (une commande à 30 s, borne à 2 s : arrêtée, nommée, verrou libéré, code 124 ; une commande rapide passe son code ; borne invalide refusée) et le contrôle de sources — rouge avant, vert après. Connecteur MCP : sans objet.

### 3.17 Un harnais d'unité ne rejoue que les specs de son unité — INC-368

*Écrite le 2026-11-25, avant le code.* **Mesuré** : `verify-cards.sh` 63 min, `verify-colonnes-protegees.sh` 27 min, dont l'essentiel à relancer `e2e:api` et `e2e:ui` ENTIERS sur une base déjà accumulée par la campagne ; le verdict d'une suite entière sur base accumulée ne dit rien de l'unité (INC-246).
**La règle.** Un harnais d'unité (`verify-cards.sh`, `verify-colonnes-protegees.sh`, `verify-workflows.sh` depuis INC-373, `verify-tracks.sh` depuis INC-376) prouve l'unité par ses propres sections ; sa section « Suites » rejoue `test:sql`, `test:unit`, `typecheck`, `types:check`, `build`, puis **les seules specs Playwright de l'unité**, nommées en tête de fichier (`SPECS_API_UNITE`, `SPECS_UI_UNITE`, vides pour une unité sans écran). `--suites-completes` rétablit `npm run e2e:api` / `e2e:ui` entiers, pour un jeu isolé sur base fraîche. Le harnais qui a pour objet la suite entière (`verify-harness.sh`) n'est pas concerné : il se joue seul, sur base fraîche, hors de la campagne principale. Connecteur MCP : sans objet.

### 3.18 Un jeton interne gardé ne survit pas à une opération longue — INC-371

*Écrite le 2026-11-26, avant le code.* **Mesuré** (INC-370) : `PGRST303 « JWT expired »` — le jeton interne d'un script vaut 300 s au plus (`scripts/lib/sso.sh`) et un harnais le réemployait après deux reconstructions de la base.
**La règle.** Un harnais qui garde un jeton obtenu par `sso_jeton_interne` ou `jeton_de` dans une variable du niveau haut le **redemande** après toute opération longue (`reconstruire_base_dev`, `rejouer_*`, `npm run build|e2e*|test:sql`, `playwright test`, construction d'image) avant de le réemployer. **Preuve** : `webapp/src/lib/jetons-harnais.test.ts` lit les harnais et refuse un jeton réemployé après une opération longue sans nouvelle affectation entre les deux ; il ne mesure pas les durées. Connecteur MCP : sans objet.

### 3.19 La garde du build ne casse aucun build hors du poste — INC-372

*Écrite le 2026-11-26, avant le code.* **Mesuré** : `npm run build` dans `node:24-alpine` (image de la livraison, `scripts/spark/livrer.sh`) échoue sur la garde `prebuild` d'INC-177 : pas de bash.
**La règle.** La garde de `npm run build` (§3.9, seconde forme) protège le `webapp/dist` servi par une campagne ; elle ne vaut que sur le poste. Le script `prebuild` la lance **seulement si `bash` existe** ; sans bash, le build passe sans garde. **Preuve** : `scripts/verify-campagne.sh` joue `npm run prebuild` dans `node:24-alpine` (code 0, sans bash) et prouve que, sur le poste, la garde refuse toujours un build pendant qu'un aperçu est servi sous campagne. Connecteur MCP : sans objet.

### 3.20 Lot G — des harnais qui disent ce qu'ils comptent — INC-355, INC-339, INC-298, INC-312

*Écrite le 2026-11-26, avant le code.* **Règles** : (a) un contrôle qui borne une **liste** (les politiques de `storage.objects`, les triggers d'un catalogue, les workflows globaux d'un seed) **nomme** les éléments plutôt que de les compter, chacun avec la raison de sa présence ; un compte nu devient faux au premier ajout légitime d'une autre unité. (b) Un contrôle de politique de stockage exige de **chaque** politique qu'elle cite son bucket (§18.5 de `docs/SPEC-mail-subsystem.md` : une politique trop large ouvrirait tout le stockage). (c) Le seed qui attend le worker d'envoi attend **au-delà du premier délai de reprise** (60 s, `mail-sync/src/mail_sync/backoff.py`) et **cite** l'état de l'envoi à son échec. (d) Le contrôle des jetons (`jetons-harnais.test.ts`, §3.18) compte comme opération longue l'**appel** d'une fonction dont le corps reconstruit sans redemander ses jetons ensuite. (e) Une cause intermittente se prouve par le **nombre de passages** consigné (reconstructions enchaînées), non par un passage vert. (f) Un harnais qui **rejoue le seed** garde sa sortie dans un fichier et la **cite** à son échec (les dernières lignes, sans les couleurs) : `… apply-seed.sh >/dev/null 2>&1 || fail "le seed a échoué"` jette la cause d'un échec intermittent — le défaut d'origine d'`INC-298`. Un contrôle de sources refuse cette forme. (g) Un harnais qui **dégrade la base** (reconstruction sur répertoire doublé, migration retirée, privilège révoqué) la **restaure même quand il échoue** : un piège `EXIT` rétablit l'état ordinaire, et les lectures de journal de diagnostic ne portent jamais un statut qui arrête le script (`|| true`) — un harnais arrêté au premier échec laisserait aux suivants une base cassée (`INC-377`). (h) **On n'interrompt jamais de l'extérieur un harnais qui dégrade** : un arrêt à un titre de section tombe dans une dégradation (les sections courtes se franchissent entre deux lectures du journal) et laisse la base dans un état intermédiaire que ni la garde d'empreinte ni le harnais suivant ne distinguent d'un produit cassé ; on demande un créneau, ou on joue le harnais en entier. (i) **Une reconstruction qui n'a pas fini le dit** : un fichier-témoin écrit au début et retiré au constat final ; tant qu'il existe, la garde de campagne refuse toute commande gardée autre qu'une reconstruction, avec la cause (une pile à demi arrêtée ne se distingue pas d'un produit cassé — `INC-379`). Connecteur MCP : sans objet.

### 3.21 En développement, aucun service ne redémarre de lui-même — INC-375, décision 1011

*Écrite le 2026-11-28, avant le code.* **La règle.** La configuration **résolue** de développement (`docker compose --env-file <env> -f docker-compose.yml -f docker-compose.dev.yml config --format json`) donne `restart: "no"` à **chaque** service, y compris un service ajouté plus tard : un service sans politique explicite prendrait celle du fichier de base (`unless-stopped`). La production (`docker-compose.yml` + `docker-compose.prod.yml`) et la cellule Spark (+ `docker-compose.spark.yml`) gardent leur politique, **fixée par une carte de référence** dans le harnais (production : `caddy`, `db`, `functions`, `kong`, `mail-sync`, `realtime`, `rest`, `storage` à `always`, `migrations-runner` à `no` ; cellule Spark : les mêmes plus `clamav` et `minio` à `always`, `minio-createbucket` à `no`) : un changement de politique de production est un geste délibéré qui met la carte à jour, jamais un effet de bord. **Preuve** : `scripts/verify-restart.sh`, **sans pile** (la configuration se résout sans démarrer rien) ; rouge sur la configuration d'avant, vert après, et rouge sur une surcouche de développement mutée (un service sans `restart`). **Doc** : `README.md` et `docs/DAT.md` §13 — après un redémarrage de la machine, relancer `./runDev.sh`. Connecteur MCP : sans objet.

### 3.22 Un `503` de la session dans une campagne est INC-311 : règle de triage — décision 1018

*Écrite le 2026-11-28, avant le code.* **La signature exacte** (décision 1017). Un scénario d'interface rougit sur
`console.error: Failed to load resource: the server responded with a status of 503 (Service Unavailable)`, **et** les
journaux, à la même seconde, portent les deux lignes :
- Kong : `POST /functions/v1/session/<geste> HTTP/1.1" 503 0` (le geste est `prolonger`, plus rarement `ouvrir`) ;
- fonctions : `connection aborted (uri: "/session/<geste>")`, précédée d'un `edge_request_completed` `"status":200` du même geste.

**Le triage.** Relever les deux lignes horodatées (`docker logs <projet>-kong-1`, `docker logs <projet>-functions-1`) ; rejouer le
scénario **seul** ; s'il passe, **noter l'occurrence** (scénario, heure, les deux lignes) dans la décision de la campagne et
la fiche INC-311 — ce n'est ni une régression ni un défaut du scénario. **Aucune assertion n'est assouplie, aucune erreur
n'est filtrée** (`docs/CloudWorker.md` §3.1). **Si la signature manque** — autre URL, autre statut, `connection aborted`
absent ou non précédé d'un `200` —, ce n'est **pas** INC-311 : le rouge est traité comme un échec ordinaire (`CLAUDE.md` §18).

**Le taux attendu** est d'environ **un scénario par campagne complète** (3,3 × 10⁻⁴ par appel, au moins une prolongation par
scénario). **Plus de trois occurrences dans une même campagne** appellent une nouvelle mesure, avec
`scripts/mesurer-perte-session.sh`.

**La boucle de reproduction** `scripts/mesurer-perte-session.sh` se lance **à la main**, **jamais en campagne ni sur la pile** :
elle démarre des conteneurs jetables du runtime des fonctions, sur des ports de l'hôte, hors du réseau de la pile, et les retire
(`docs/INCONSISTENCY_REPORT.md` INC-311, décision 1017). Elle charge la machine : sous le verrou de campagne.

### 3.23 « Aujourd'hui » est toujours aujourd'hui : la campagne rejoue le seed du jour — INC-278, décision 1050

*Écrite le 2026-11-29, avant le code.* **Mesuré** : `e2e/api/ma-journee.spec.ts` et `e2e/ui/ma-journee.spec.ts` rougissent sur une base seedée la veille (la section « Aujourd'hui » est vide : l'échéance « aujourd'hui » est devenue « en retard »), et repassent après `apply-seed.sh`. **La règle.** Une campagne qui mesure des échéances le fait sur un seed **du jour local** (le fuseau du seed, `scripts/lib/fuseau.sh`). `scripts/lib/campagne.sh seed-du-jour` rejoue le seed ENTIER (convergent ; la section d'échéances, translatée depuis une ancre, n'est pas rejouable seule) quand le jour du dernier seed — un fichier-témoin `seed.jour` du répertoire de campagne, écrit par la reconstruction, `./resetMe.sh` et la commande elle-même — n'est pas le jour courant ; `ouvrir --seed-du-jour` l'enchaîne sous le verrou. Sans l'option, rien ne change : un seed du jour n'est pas imposé à qui ne mesure aucune échéance. Connecteur MCP : sans objet.

### 3.23 bis La preuve réelle du seed du jour (INC-278, 2026-11-29)

Jouée sous verrou sur la pile de développement : référence `ma-journee` (API) 11 passed ; base faite « seedée hier » (échéances reculées d'un jour, témoin d'hier) → **1 failed / 10 passed** (`ma-journee.spec.ts:363`) ; `ouvrir --seed-du-jour` rejoue le seed entier (≈ 2 min) → **11 passed**, témoin du jour. `scripts/verify-campagne.sh` section 11 (72 contrôles) garde le contrat sans pile : faux seed, témoin absent / périmé / du jour, échec du seed (code rendu, témoin non posé, verrou libéré), absence d'effet sans l'option. **Constat de l'épreuve** : `--duree-max` s'exprime en **secondes** ; un seed coupé par le veilleur laisse les échéances à leurs littéraux, mais ne pose pas le témoin — le passage suivant de `--seed-du-jour` le rejoue et répare. Ne jamais borner un passage qui contient un seed en dessous de ≈ 10 minutes (le seed dure ≈ 2 à 5 minutes).

### 3.24 Le rejeu doublé des migrations : les copies à transaction propre, et les seize réécritures — INC-374, décisions 1050 (1), 1056 et 1066

*Écrite le 2026-11-29, avant le code.* **Mesuré** (fiche `INC-374`, « MESURE du 2026-11-29 ») : la section 2.1 de `scripts/verify-migrations.sh` — chaque `NNNN_nom.sql` suivi de sa copie `NNNN_nom_rejeu.sql`, jouée par le vrai runner — était rouge pour **deux causes** qui n'ont rien à voir avec la décision 1009 (7) : (1) le runner d'`INC-318` refuse un fichier qui porte sa propre transaction sauf s'il est NOMMÉ dans sa liste fermée de onze ; la copie d'un de ces onze a un autre nom et est refusée avant d'être jouée (`0034_lecture_track_transitive_rejeu.sql`) ; (2) seize migrations ne se rejouent pas sur l'état qu'elles viennent de produire, ou portent la convergence du vocabulaire sans sa seconde garde (section 7).

**Le harnais.** La copie d'un fichier de la liste du runner est l'original **sans** ses instructions `begin;` / `commit;` / `rollback;` : le runner pose lui-même la transaction, ce sont les MÊMES instructions qui sont rejouées. La liste est lue dans `supabase/docker/migrations-runner/apply-migrations.sh`, jamais recopiée ; un contrôle constate que toutes les copies en ont été débarrassées (et que la liste n'est pas vide). **Le runner ne change pas** (c'est une image livrée : aucune livraison supplémentaire). **Aucune exemption** : `verify-migrations.sh` ne nomme aucune migration à ne pas rejouer (décision 1059).

**Les seize** : `0106`, `0125`, `0132`, `0134`, `0148`, `0152`, `0174`, `0176`, `0178`, `0179`, `0180`, `0183`, `0185`, `0197`, `0201`, `0208`. Trois règles, qui ne changent RIEN à ce que le fichier pose au premier passage :
- **R1 — une instruction rejouable** : `create or replace function`, `create table|index … if not exists`, `drop trigger|policy … if exists` avant la création, `add column … if not exists`, une contrainte reposée après `drop constraint … if exists`, `drop function … if exists`.
- **R2 — la seconde garde du vocabulaire** (`0125`, `0132`, `0148`, `0176`, `0180`, `0197` ; `INC-144`, `INC-239`) : la contrainte `card_events_type_check` n'est remplacée que si elle ne porte pas déjà le type que CETTE migration introduit, ET si aucune ligne ne porte un type que sa liste ignorerait — la forme des migrations `0016` à `0070`, que la section 7 exige.
- **R3 — la garde d'ensemble des trois structurelles** (`0134` : retrait de colonnes ; `0152` : une contrainte dont des clés étrangères dépendent ; `0208` : vingt-trois renommages) : en tête du fichier, `select <l'effet n'est pas encore acquis> as a_appliquer \gset`, puis tout le corps entre `\if :a_appliquer` et `\endif`. Le runner joue chaque fichier par `psql --single-transaction --file` : les commandes `\if` y sont de règle. Le fichier ne s'applique qu'une fois, et son rejeu, sur toute base où il est acquis, **ne change rien**. Marqueurs : `0134` — le déclencheur `card_placements_mirror_insert` de `public.cards` existe encore ; `0152` — `public.card_common_fields` n'existe pas ; `0208` — `public.mcp_comptes` existe encore.

**Preuves exigées** (décision 1066). Pour tous : le rejeu doublé, joué par le vrai runner sur une base recréée, **vert** (rouge avant : deux causes ci-dessus) ; la section 7 sans aucun nom ; la sentinelle de 2.2 concluante. Pour les trois structurelles, en plus : (a) **sur la base où elles sont déjà appliquées**, leur rejeu — le fichier réécrit joué par `psql --single-transaction --file`, comme le runner — **ne change rien** : l'empreinte du schéma (`scripts/lib/empreinte.sh`) est identique avant et après, et le rejeu de l'ancien fichier, lui, échoue ; (b) **sur une base vide**, elles produisent **le même schéma qu'avant** : l'empreinte d'une base recréée avec les anciens fichiers est égale à celle d'une base recréée avec les nouveaux. **Production** : les seize empreintes sont réinscrites au registre dans une fenêtre de la session de livraison (contrat `docs/PROD_MIGRATIONS.md` §2.91, joué AVANT tout `--migrate`) ; les seize fichiers ne sont jamais rejoués en production (ils sont inscrits). Connecteur MCP : sans objet.

**Résultats (2026-11-29, décision 1070).** *Jouées sous trois verrous courts, sans la pile des autres sessions.* **Rouge avant** : la section 2.1 rouge pour ses deux causes (mesure de la fiche, 2026-11-29) et la section 7 qui nomme six migrations (campagne de la session de livraison, `INC-239`). **Vert après** : `verify-migrations.sh` entier — **46 contrôles, aucune anomalie** (§2 : onze copies à transaction propre jouées sans leurs instructions de transaction, **414 fichiers** appliqués par le vrai runner sur une base neuve, structure de la base doublée égale à l'ordinaire sur neuf catégories, 207 inscrits ; §7 : aucune migration nommée) ; rejeu doublé vert sur une base recréée ; pour `0134`, `0152` et `0208`, schéma d'une base vide **identique** avec les anciens et les nouveaux fichiers, rejeu du fichier réécrit sans effet (empreinte identique) et rejeu de l'ancien **en échec** ; le geste du contrat §2.91 joué sur le registre de développement (**16 lignes mises à jour**, le runner passe de « REFUS — le fichier inscrit … a été modifié » à vert, l'inverse et le geste rejoués, le geste refusé sur un registre déjà à jour sans rien changer). **Régénération** : les seize fichiers sont régénérés depuis les sources par un script hors dépôt ; leurs seize empreintes, anciennes et nouvelles, se retrouvent à l'identique dans le contrat §2.91 (16 sur 16), et le tableau du contrat, son `UPDATE` et le fichier joué sur le registre de développement portent les mêmes seize triplets. **Le dump brut** : une comparaison « doublé = simple » sur `pg_dump` rend deux paires de `GRANT` permutées (ordre d'octroi d'un tableau d'ACL), identiques après tri ; la comparaison du harnais, par catégories structurelles, est la bonne. **Production** : inchangée ; le geste du contrat §2.91 reste à jouer.

### 3.25 INC-298 — mesurer ce que Kong joint après la recréation d'un amont, et à quel âge de Kong — décision 1062

*Écrite le 2026-11-29, avant tout code ; aucun code, aucun geste de production n'est autorisé avant la mesure (CLAUDE.md §18).* Fiche : `docs/INCONSISTENCY_REPORT.md` `INC-298` (occurrences du 2026-11-28 et du 2026-11-29 16:33).

**Question.** Après qu'une reconstruction (ou une fenêtre de livraison) a recréé `rest` et `studio` — deux services qui écoutent **tous deux sur le port 3000** — derrière un Kong qui n'a pas été recréé, Kong envoie-t-il `/rest/v1/*` à l'adresse de `studio` ? Pendant combien de temps ? Et cela dépend-il de l'**âge** de Kong ?

**Acquis (sources et journaux, non mesurés de nouveau).** `kong.yml` ne contient aucune route vers Studio ni route fourre-tout : la page de Studio ne peut venir que de `http://rest:3000/` joint à l'adresse de `studio`. La reconstruction GARDE Kong (§3.6) et recrée `rest` et `studio` (`RECONSTRUCTION_SERVICES`). Fenêtre en erreur mesurée **> 31 s** pour tous les clients (28/11), simultanément un `GET` en JSON et un `POST` en page de Studio ; **douze** reconstructions enchaînées avec un Kong jeune n'ont **rien** reproduit ; dans les **deux** occurrences Kong était **ancien** (trois heures ; 1 h 40 après 1 h 30 d'E2E). Kong compte 16 workers en développement (`worker_processes auto`), **un seul** dans la cellule (`KONG_NGINX_WORKER_PROCESSES: "1"`, `docker-compose.spark.yml`).

**Cause établie le 2026-11-29 (décision 1067 ; fiche `INC-298`).** La permutation de `rest` avec `studio` a un déclencheur et un mécanisme. **Déclencheur** : `scripts/verify-scripts.sh` §7 reconstruit `p2enjoy-crm-webapp:latest` (« build sans cache ») ; le `up -d --wait` de `reconstruire_base_dev` qui suit trouve le conteneur `webapp` sur un autre identifiant d'image et le **recrée** (journal de remontée : « `Container p2enjoy-crm-webapp-1 Recreate` »), alors que `webapp` n'est pas dans `RECONSTRUCTION_SERVICES`. **Mécanisme** : `webapp` démarre **tôt** (Kong et `functions` sont sains), prend une adresse de la bande basse au lieu de `.17` ; `studio` prend `.16`, l'ancienne adresse de `rest`, qui passe en `.17` ; les workers de Kong qui tiennent `rest` = `.16` servent la page de Studio. **Établi** : le déclencheur (journal, horodatage de l'image : 21:11:59 CET, pendant `verify-scripts.sh`), le mécanisme d'allocation (modèle sur un réseau Docker privé, ordre de démarrage du journal : sans la recréation `studio` `.14` et `rest` `.16`, avec elle `studio` `.16` et `rest` `.17`). **Non établi** : la permutation relevée sur la vraie pile (la veille passive s'est arrêtée avant l'occurrence) et la cause de l'occurrence du 2026-11-28 22:58 CET. **Mesures de l'allocateur sur un projet Compose jetable** : recréer **un** service rend sa propre adresse sans trou plus bas ; un trou plus bas l'attire et libère l'ancienne adresse pour le service recréé ensuite ; recréer **plusieurs** services dans le même `up` **permute** leurs adresses au hasard (trois services, huit remontées : cinq changent) ; `up -d --wait --no-recreate` ne recrée que ce qui manque (Compose v5.8.0, mesuré).

**Hypothèses et ce que chacune prédit** (aucune n'est établie) :

| Hypothèse | Prédiction mesurable |
|---|---|
| **H1 — adresse périmée** : au moins un worker garde l'ancienne adresse de `rest`, reprise par `studio` | des échecs **seulement** quand l'adresse nouvelle de `studio` = l'ancienne adresse de `rest` ; par connexion neuve, une fraction stable des essais ; au-delà de 9 s (TTL DNS 5 s + péremption 4 s) |
| **H2 — âge de Kong** : l'état fautif naît avec l'ancienneté ou le trafic de Kong, indépendamment de la permutation | échecs sur un Kong âgé, **jamais** sur un Kong jeune, à permutation égale |
| **H0 — rien ne reproduit** | aucun échec ni sur Kong âgé ni sur Kong jeune : la cause est ailleurs (charge, concurrence avec un autre client) |

**Protocole** (sous le verrou de campagne, tours de 25 min au plus, **jamais** pendant une livraison ; hors arbre d'abord) :
1. **Permutation forcée.** Lire l'adresse de `rest` (A) ; `rm -sf rest studio` ; démarrer `studio` seul (`up -d --no-deps studio`) et lire son adresse (S) ; la collision S = A est l'état à obtenir (sinon, occuper les adresses libres plus basses par des conteneurs jetables, ou recommencer) ; démarrer `rest` ; **balayer 60 s** — toutes les 200 ms, une connexion **neuve** (`--no-keepalive`), `GET` puis `POST` sur `/rest/v1/workspaces` : statut, taille, `content-type`, instant — et relever `docker logs` de Kong (accès et erreurs) et `docker network inspect`. Sur un Kong **jeune** (recréé juste avant), puis sur un Kong **âgé** (au moins deux heures de trafic : la campagne de la session de livraison en fournit un).
2. **Le même balayage pour `functions` ↔ `minio`** (port 9000, développement et cellule) : ce qu'un client verrait.
3. **L'allocateur de Docker** : recréer `rest` seul (un conteneur, `--no-deps`) et comparer son adresse avant et après — la question est de savoir si la recréation d'un seul amont rend sa propre adresse, comme la production le fait (`up -d --force-recreate --no-deps`).
4. **Veille passive** (déjà posée, hors arbre : `/var/tmp/p2enjoy-crm-dd/inc298/veille.sh`) : démarrages et arrêts de conteneurs, adresses du réseau, journal du Kong courant, pour qu'une occurrence naturelle de la campagne de livraison soit lisible.

**Constat de la veille passive (décision 1063, 2026-11-29 ; fiche `INC-298`).** La veille posée à l'étape 4 a lu **vingt** recréations conjointes de `rest` et de `studio` sous un Kong de 20 minutes à 2 heures : **`rest` a gardé `172.18.0.16` vingt fois sur vingt**, `studio` n'y est jamais venu — **la condition de la page de Studio n'a pas été remplie** et aucune page n'a été servie (98 291 requêtes sur `/rest/v1/`). Elle a lu en revanche **douze épisodes** de refus de connexion vers l'**ancienne** adresse d'un amont recréé (`storage` :5000 ×10, `realtime` :4000 ×2) : **un échec par worker, seize sur seize, à sa première requête après la recréation** (jusqu'à +112 s ; 39 minutes et huit recréations pour `realtime`), **masqué au client** par la reprise de Kong (aucun 502 : décision 1064), dès un Kong de vingt minutes. Conséquences pour les hypothèses : **H1 est corroborée sur d'autres amonts** (état d'adresse périmé par worker, durable) ; **H2 n'est pas nécessaire** ; ce qui manque pour reproduire la page de Studio est une **permutation** de `rest` avec un écouteur du port 3000, que le cycle ordinaire ne fait pas.

5. **A/B naturel sur `storage`** (nouveau, joué avant l'étape 1 : il ne demande aucune permutation forcée, `storage` en fait une presque à chaque cycle). Sous verrou court, trois reconstructions ordinaires par bras, en alternance : **bras A** — aucun geste ; **bras B** — `docker exec <kong> kong reload` aussitôt après le `up --wait` de la reconstruction ; **bras C** — Kong recréé avec les services (`up -d --force-recreate kong`). Mesure : après **200 requêtes à connexion neuve** vers `storage` (assez pour atteindre seize workers : la probabilité d'en manquer un est de l'ordre de 10⁻⁶ ; la clé anonyme de développement, le statut importe peu), le **nombre de workers (`pid`) en échec** et de tentatives refusées dans le journal d'erreurs de Kong — le client ne voit rien, Kong rejoue (décision 1064) — et les adresses avant et après. **Attendu si H1** : bras A, un échec sur chacun des seize workers ; bras B et C, aucun.
6. **Précision de l'étape 1** (obtenir S = A sans dépendre de l'allocateur) : `docker network disconnect` puis `docker network connect --ip <adresse> --alias <service>` pour `rest` et `studio`, ce qui échange leurs adresses **à volonté** ; l'alias de service doit être reposé (à valider par la mesure).
7. **Le décompte qui tranche H1a et H1b** (complète l'étape 1 ; décision 1064). Après la permutation forcée de `rest` et de `studio`, **compter** les réponses en page de Studio sur au moins **200 requêtes à connexion neuve** (assez pour atteindre seize workers) : **H1a** — au plus **seize** (une par worker), puis du JSON ; **H1b** — la page tant que ni un échec ni le temps ne purge l'état, donc bien plus de seize. Le bras B de l'étape 5, rejoué sur cette permutation forcée, dit si le rechargement de Kong guérit la page.

8. **Le déclencheur naturel, rouge d'abord** (décision 1067). Sur la vraie pile, sous verrou court : (i) **échauffer** Kong — 200 requêtes à connexion neuve sur `/rest/v1/workspaces`, pour que chacun des seize workers tienne l'adresse de `rest` ; relever les adresses de la pile ; (ii) **changer l'identifiant de l'image de `webapp` sans la reconstruire** — un `docker build` de deux lignes (`FROM p2enjoy-crm-webapp:latest`, `LABEL inc298=essai`), étiqueté `p2enjoy-crm-webapp:latest`, quelques secondes, le contenu est identique ; l'identifiant d'origine est **réétiqueté** à la fin du tour ; (iii) jouer `reconstruire_base_dev --sans-seed` puis relever **le journal de remontée** (« `webapp … Recreate` »), les adresses, et **le décompte des pages de Studio** sur 200 nouvelles requêtes à connexion neuve (`content-type: text/html` sur `/rest/v1/workspaces`). **Rouge avant la correction** : « `webapp … Recreate` » au journal, `studio` à l'ancienne adresse de `rest`, au moins une page de Studio ; **vert après (a)** : aucune recréation de `webapp`, `rest` garde son adresse, **zéro** page. Cette étape remplace la permutation forcée de l'étape 1 pour le test : c'est le déclencheur réel, et il est rapide.
9. **La garde sur Kong, indépendante de `webapp`** (décision 1067). La classe n'est pas fermée par (a) : la recréation de plusieurs services dans le même `up` permute au hasard (mesure ci-dessus). Test de la garde : permutation **forcée** de `rest` et de `studio` (étape 6), puis rechargement de Kong, puis **200 réponses consécutives en JSON** sur des connexions neuves, `GET` **et** `POST` ; **rouge** sans le rechargement (au moins une page de Studio), **vert** avec.

**Décision selon le résultat** (écrite avant la mesure, pour qu'elle ne la biaise pas) :
- **H1 confirmée** (échecs seulement avec S = A, au-delà de 9 s) : recréer ou recharger Kong avec les amonts que la reconstruction recrée (`kong` dans `RECONSTRUCTION_SERVICES`, ou un rechargement après le `up`) ; **en production**, le même geste dans la fenêtre est un arbitrage du responsable (CLAUDE.md §9), jamais une décision de session.
- **H2 confirmée** : la parade est la même (Kong recréé avec les services), et la sonde de reconstruction exige plusieurs réponses JSON **consécutives sur des connexions neuves** (`GET` et `POST`) avant le seed — la sonde d'`INC-366` ne teste qu'**une** requête, **une** fois.
- **H0** : `INC-298` reste ouverte avec la veille posée ; aucun code.
- **Décompte de l'étape 7** — **H1a** (au plus seize pages) : la parade peut être un **échauffement** de la reconstruction (200 requêtes à connexion neuve vers chaque amont recréé avant le seed, qui consomment l'état périmé des workers) ou le rechargement de Kong, et la sonde d'`INC-366` passe d'« une réponse JSON » à « 200 réponses JSON consécutives sur des connexions neuves, `GET` et `POST` » ; **H1b** (la page persiste) : rechargement ou recréation de Kong, aucune sonde ne suffit.
- **A/B naturel (étape 5)** — **si le bras A montre au moins douze workers en échec et le bras B (ou C) aucun** : le rechargement de Kong rejoint la reconstruction (`scripts/lib/reconstruction.sh`, après le `up --wait` et **avant** la sonde d'`INC-366`), avec un test ROUGE avant et VERT après sur une permutation **forcée** de l'adresse de `storage` (étape 6) ; **si seul le bras C supprime les échecs** : `kong` rejoint `RECONSTRUCTION_SERVICES` (§3.6 est alors amendé) ; **si aucun bras ne les supprime** : H1 est révisée (la cause est ailleurs, par exemple la résolution de Docker) et aucun code n'est écrit. **En production**, recharger ou recréer Kong dans la fenêtre est un arbitrage du responsable (CLAUDE.md §9).
- **Cause établie (décision 1067) — la correction a deux parties, chacune avec son rouge, jouée après la livraison.** **(a) la cause** : `docker compose up -d --wait --no-recreate` dans la remontée de `scripts/lib/reconstruction.sh` — la reconstruction ne recrée que ce qu'elle a retiré (`RECONSTRUCTION_SERVICES`) et ne touche ni `webapp`, ni Kong, ni les services gardés ; **compromis** : un changement de configuration ou d'image d'un service hors de la liste n'est plus appliqué par la reconstruction, il l'est par `./runDev.sh` et `./resetMe.sh` — c'est le métier de la reconstruction de rendre la **base**, non d'actualiser la pile ; rouge/vert : étape 8. **(b) la garde** : le rechargement de Kong après le `up --wait`, **avant** la sonde d'`INC-366`, **si et seulement si** l'A/B de l'étape 5 montre qu'il purge l'état périmé (règles ci-dessous) ; rouge/vert : étape 9. **(a) précède (b)** : (a) est un changement d'une option, (b) dépend d'une mesure. `docs/SPEC-test-harness.md` §3.6 (la reconstruction garde Kong) est amendé dans le même changement que (a). **Le harnais de campagne** : `verify-scripts.sh` §7 reconstruit l'image de `webapp` ; tant que (a) n'est pas livrée, l'ordre d'une campagne est `verify-droits-fins.sh` et `verify-harness.sh` **avant** `verify-scripts.sh`, ou une remontée du seul `webapp` entre les deux.
- **Production** : la production n'a pas le déclencheur (Caddy sert `webapp/dist`) ; un rechargement de Kong après une fenêtre qui recrée plusieurs services reste un arbitrage du responsable (CLAUDE.md §9).
- **Dans tous les cas** : le libellé « catch-all de Kong » d'`INC-298` / `INC-366` est corrigé (fait dans la fiche).

**Résultats de la correction (a) (2026-11-29, décision 1074).** **Rouge, joué sur la vraie pile avant la correction** (`scripts/verify-reconstruction.sh`, section 3 ter, remontée sans l'option) : le journal de la remontée porte « `Container p2enjoy-crm-webapp-1 Recreate` » et la section 3 « `p2enjoy-crm-webapp-1` a été recréé » — **ECHEC** ; `rest` passe de `172.18.0.16` à `172.18.0.17` — **ECHEC** (le glissement des adresses) ; `studio` est à `.14`, et les 200 requêtes à connexion neuve sur `/rest/v1/` ne rendent que du JSON : **la page de Studio n'a pas été servie cette fois-là** — l'ancienne adresse de `rest` est allée à un autre écouteur que `studio` (refus de connexion, Kong rejoue), et la page n'apparaît que si `studio` démarre le dernier de la bande, ce qu'une course de démarrage décide (`studio` varie de `.10` à `.14` dans les relevés de la veille) ; **39 contrôles, 4 en échec**. Le garde de sources `webapp/src/lib/remontee-sans-recreation.test.ts` rougit aussi : « la pile entière est remontée sans --no-recreate », `scripts/lib/reconstruction.sh:143`. **Vert après la correction** : `scripts/verify-reconstruction.sh` entier — **39 contrôles, aucune anomalie** : l'image de `webapp` est reconstruite avant la remontée (identifiant changé, contenu identique), la remontée se termine en 0, son journal ne recrée pas `webapp`, `rest` garde son adresse, 200 requêtes à connexion neuve ne rendent que du JSON, l'étiquette de l'image est rendue à son identifiant d'origine, `verify-seed.sh` 52 contrôles ; le garde de sources vert (4 tests), avec `scripts-bornes.test.ts`, `seed-rejeu.test.ts` et `jetons-harnais.test.ts` (88 tests). **Une leçon de l'essai, consignée** : déplacer l'étiquette d'une image la laisse sans nom, et le magasin d'images **l'a supprimée** (l'identifiant d'origine avait disparu) ; le harnais garde donc l'image d'origine sous un NOM pendant l'essai et la rend à l'étiquette à la sortie, quoi qu'il arrive. Après le rouge, la pile a été rendue par `./resetMe.sh --yes` ; l'image de `webapp` étiquetée porte depuis l'étiquette d'essai `inc298.essai` (contenu identique, aucun effet), jusqu'à la prochaine reconstruction de l'image. **Reste** : (b) la garde sur Kong, selon l'A/B de l'étape 5 ; les étapes 6 et 7 (permutation forcée, décompte des pages de Studio) servent à la tester.

**Résultat de l'A/B de l'étape 5 (2026-11-30, décision 1101).** *Variante jouée : la permutation FORCÉE de l'étape 6* — une reconstruction ordinaire dure plusieurs minutes, neuf bras en auraient demandé une heure ; le mécanisme mesuré est le même (l'adresse de `storage` change, l'ancienne est reprise par un écouteur qui refuse le port 5000, comme `studio` reprend celle de `rest`). *Protocole* : sous verrou court (`dd-inc298b`), Kong de 3 h, trois tours par bras, en alternance A B C A B C A B C ; à chaque tour, d'abord 200 requêtes à connexion neuve vers `/storage/v1/bucket` (départ SAIN : 200 réponses 200, **zéro** refus au journal d'erreurs dans les neuf tours), puis `storage` quitte le réseau et y revient à une adresse libre de la bande haute (`docker network disconnect` / `connect --ip --alias`), l'ancienne adresse étant reprise par un écouteur ; le geste du bras (A : aucun ; B : `kong reload` aussitôt ; C : Kong recréé) ; 12 s d'attente (au-delà de 5 s de TTL DNS et 4 s de péremption) ; puis **200 requêtes à connexion neuve** et le décompte, dans `docker logs` de Kong, des refus `connect() failed (111` et des `pid` distincts qui les ont subis. *Mesuré* : **bras A (aucun geste) — 16 workers sur 16 en échec, 32 refus, aux trois tours (1, 4, 7)** ; **bras B (`kong reload`) — aucun worker en échec, aucun refus, aux trois tours (2, 5, 8)** ; **bras C (Kong recréé) — aucun, aux trois tours (3, 6, 9)**. Le client n'a vu que des `200` (la reprise de Kong, décision 1064) à une exception : un `000` (aucun code HTTP, connexion coupée) sur 200 requêtes dans **quatre** balayages sur neuf — deux bras A, **deux bras B** (dont le journal d'erreurs ne porte aucun refus : ce n'est donc pas l'adresse périmée), aucun bras C ; **non expliqué**, à surveiller. *Écart de l'outil de mesure, dit* : son décompte de workers par `docker top` rendait 0 (le motif ne correspond pas) — les seize sont ceux des journaux, comme les seize de la veille passive. *Défaut de l'outil, réparé à la main* : à la fin, la remise de `storage` à son adresse d'origine a échoué — le Kong recréé du bras C avait pris l'adresse que `storage` avait libérée ; `storage` est resté hors du réseau (503 sur `/storage/v1/`) quelques minutes, jusqu'à ce que je le reconnecte sous ses alias de service à une adresse libre et que je recharge Kong (200 réponses 200). **Leçon pour la garde** : ne jamais remettre un service à son ADRESSE d'origine après un geste qui peut la reprendre ; le reconnecter sous ses alias, sans `--ip`. **Verdict par la règle écrite avant la mesure** : le bras A montre au moins douze workers en échec (**seize**) et les bras B et C aucun → **H1 est confirmée sur `storage`** (un état d'adresse périmée par worker, purgé par le rechargement comme par la recréation) ; **le rechargement de Kong rejoint la reconstruction** — `scripts/lib/reconstruction.sh`, après le `up --wait` et AVANT la sonde d'`INC-366` —, avec un test ROUGE avant et VERT après sur une permutation FORCÉE de l'adresse de `storage` (étape 6) ; le bras C seul ne suffit pas à exiger `kong` dans `RECONSTRUCTION_SERVICES` (§3.6 n'est pas amendé : B suffit et ne recrée rien). **Ce que la mesure ne dit pas** : la page de Studio sur une permutation de `rest` avec `studio` (étapes 7 et 9, H1a ou H1b) n'est pas jouée ; le test de la garde se joue donc sur `storage`, et l'étape 9 reste ouverte. **En production**, recharger ou recréer Kong dans la fenêtre reste un arbitrage du responsable (CLAUDE.md §9) : aucun geste n'a été fait. Journal brut : `/var/tmp/p2enjoy-crm-dd/mesure298b/resultat-175531.txt` (hors dépôt).

**Résultats de la garde (b) (2026-11-30, décision 1102).** `scripts/lib/reconstruction.sh` définit `reconstruction_recharger_kong` (`docker exec <kong> kong reload`) et l'appelle après la remontée (`up -d --wait --no-recreate`) et AVANT la sonde d'`INC-366` (`reconstruction_attendre_api`) et le seed ; un rechargement qui échoue fait échouer la reconstruction, journal cité (une erreur muette laisserait le Kong périmé qui a fait échouer des seeds au hasard). Le rechargement se joue aussi avec `--sans-seed`. **Section 5 de `verify-reconstruction.sh`** (et son option `--kong-seul`, qui ne reconstruit rien) : l'A/B du bras A et du bras B rejouée comme preuve, sur une permutation forcée de `storage` ; `storage` revient sous ses alias de service à une adresse LIBRE, jamais à l'ancienne (leçon de l'A/B : un Kong recréé avait pris l'adresse libérée). **Limites dites** : la preuve joue `storage`, non `rest` ↔ `studio` — la page de Studio (étapes 7 et 9, H1a/H1b) reste non jouée ; en production, recharger Kong dans la fenêtre reste un arbitrage du responsable (rien n'y est fait). **Preuves (rouge avant, vert après).** (1) *Garde de sources* `webapp/src/lib/remontee-recharge-kong.test.ts` : la remontée de la pile entière, le rechargement de Kong et la sonde d'`INC-366` se suivent dans CET ordre ; **rouge** sur la révision d'avant (« remontée, sonde » : le rechargement manque), **vert** après (5 tests ; avec `remontee-sans-recreation.test.ts` et `harnais-base-connue.test.ts`, 13 verts). (2) *Exécution sur la vraie pile* `scripts/verify-reconstruction.sh --kong-seul`, section 5, sous verrou (`dd-inc298b-garde`) : `storage` change d'adresse (l'ancienne est reprise par un écouteur qui refuse le port 5000), 200 requêtes à connexion neuve 12 s plus tard. **Rouge, bibliothèque d'avant** : départ sain, **SANS rechargement 16 workers sur 16 en échec (32 refus)** — le contrôle a des dents —, « `reconstruction_recharger_kong` n'existe pas » — **11 contrôles, 1 en échec** ; **vert, bibliothèque corrigée** : les mêmes, puis **AVEC le rechargement, 0 refus sur 200 requêtes** (200×200), et la pile rendue saine — **11 contrôles, aucune anomalie**. (3) *Rejeu entier* de `scripts/verify-reconstruction.sh` (sous verrou `dd-inc298b-reconstruction2`) : **45 contrôles, aucune anomalie** — la section 5 jouée EN DERNIER, `storage` rendu à son adresse d'origine. **Un premier rejeu entier avait rougi** — la section jouée AVANT les autres (alors « 0 bis ») : 45 contrôles, 1 en échec, « rest a changé d'adresse : .15 puis .16 — studio est à .15 » à la section 3 ter ; la section avait déplacé `storage` à une adresse haute, laissé un trou, et c'est la seule différence connue avec les passages verts. **Mesuré ensuite** : huit reconstructions (`--sans-seed`), quatre sans perturbation et quatre avec `storage` à `.230`, ont toutes rendu `rest` à `.16` (`studio` et `storage` changent d'adresse d'un tour à l'autre, comme le §3.25 le disait) : le glissement n'a pas été reproduit, **sa cause n'est donc pas démontrée** ; par prudence la section est jouée en dernier et rend `storage` à son adresse d'origine (libre : aucun Kong n'est recréé dans la section). 

### 3.26 Les harnais longs ne jouent pas sur une base cassée, la reconstruction dit pourquoi son seed échoue, un test n'est pas aléatoire — `INC-125`, `INC-383`, `INC-384`, décision 1078

*Écrite le 2026-11-30, avant le code.* **Constat** (campagne de livraison du 2026-11-30) : le seed d'une reconstruction est mort à `supabase/seed/apply-seed.sh:3481` (`INC-383`), la base est restée **seedée à moitié** sous le témoin « RECONSTRUCTION INACHEVÉE », et `verify-harness.sh` a joué **8 583 s** sur elle (24 specs `api`, 24 `ui` et `digest` en échec, chacun des `ui` attendant jusqu'à 120 s), puis `verify-board.sh` (B3 : la billetterie, semée l. 6014, manque) ; `chiffrement.test.ts` a rougi une fois par hasard (`INC-384`).

**(a) Un harnais long refuse de démarrer sur une base qu'il sait cassée.** Au prérequis de `scripts/verify-harness.sh`, avant toute suite : si le témoin de reconstruction est posé (`campagne_temoin`, `scripts/lib/campagne.sh`), il s'arrête **en moins d'une seconde**, code non nul, en nommant le témoin, sa date et la réparation (`./resetMe.sh --yes`). Le même contrôle est refait **entre les suites** : un échec qui pose le témoin ne laisse pas les suites suivantes s'exécuter. Un harnais qui constate une base cassée n'est pas un harnais qui la mesure. *Preuve* : rouge — un témoin posé, `verify-harness.sh` rend sa première ligne en moins d'une seconde au lieu de jouer ; vert — sans témoin, comme aujourd'hui.

**(b) La reconstruction dit pourquoi son seed échoue.** Sur l'échec **final** de `reconstruction_seeder`, `scripts/lib/reconstruction.sh` verse dans son journal (`RECONSTRUCTION_JOURNAL`), sous un titre par service, la fin (`--tail 200`) de `docker logs` de `mail-sync`, `clamav`, `storage` et `kong` — le diagnostic que le reset suivant détruit. Il ne verse rien en cas de succès. Aucun secret : les journaux de ces services n'en portent pas (CLAUDE.md §20). *Preuve* : `scripts/verify-reconstruction.sh` section 0 — le seed qui échoue deux fois laisse dans le journal les quatre titres ; le seed qui réussit n'en laisse aucun.

**(c) Un test n'est pas aléatoire.** `chiffrement.test.ts` ne dit plus `not.toContain('eyJ')` mais que l'enveloppe ne contient ni le jeton en clair ni ses parties lisibles. *Preuve* : sur dix mille enveloppes, l'ancienne assertion échoue au moins une fois, la nouvelle jamais.

**Rejeu de clôture d'`INC-125`** : `verify-harness.sh` seul, sur base fraîche, sous un verrou ouvert avec `--seed-du-jour` (`INC-278`) ; ≈ 80 min attendues si tout est vert.

**Résultats de (a), (b) et (c) (2026-11-30, décision 1080).** **(a)** `scripts/verify-harness.sh` interroge le témoin de reconstruction (`base_connue`, qui appelle `scripts/lib/campagne.sh temoin`) avant tout travail et à l'entrée de ses cinq suites et de ses dégradations. *Rouge* : le garde de sources `webapp/src/lib/harnais-base-connue.test.ts`, joué sur l'ancien harnais — « garde avant tout : faux ; suites sans garde : 2, 3, 5, 5 bis, 9 » ; *vert* : 4 tests ; `scripts/verify-campagne.sh` section 10 — sous un témoin posé, `verify-harness.sh` rend le code 76 en 38 à 47 ms, avant le moindre contrôle : **73 contrôles, aucune anomalie** (un contrôle voisin, « aucun descendant ne reste vivant », cherchait `sleep 60` dans toute la machine et rougissait au hasard : sa durée est désormais propre à l'exécution, `INC-385`). **(b)** `reconstruction_seeder` verse, à l'échec FINAL, la fin (200 lignes) de `docker logs` de `mail-sync`, `clamav`, `storage` et `kong` dans le journal de la reconstruction, sous un titre par service, et la citation de l'échec (`citer_journal`) reste la fin de la sortie du seed. *Rouge* : `scripts/verify-reconstruction.sh --seed-seul`, « l'échec final du seed ne verse pas les journaux de : mail-sync clamav storage kong » ; *vert* : 7 contrôles, aucune anomalie (un seed qui réussit, même au second essai, n'en verse aucun). **(c)** `supabase/functions/session/chiffrement.test.ts` assertit que l'enveloppe ne contient ni le jeton, ni `jeton-de-rafraichissement`, ni `signature`. *Mesuré* sur dix mille enveloppes : l'ancienne assertion (`not.toContain('eyJ')`) échoue **6 fois**, la nouvelle **0** ; 11 tests verts. **Gardes de sources rejouées** : `scripts-bornes`, `remontee-sans-recreation`, `seed-rejeu`, `jetons-harnais` : 103 tests verts avec les trois autres. **Reste** : le passage entier de `verify-reconstruction.sh` (le changement de (b) ne touche que le chemin d'échec) et le rejeu de clôture d'`INC-125` ; (d) est traitée à part (`docs/SPEC-mail-subsystem.md` §37).

### 3.27 L'arrêt d'une campagne arrête tout son arbre ; la section « Suites » de `verify-droits-fins.sh` se borne à son unité et garde ses sorties — `INC-386`, `INC-387`, décision 1081

*Écrite et réalisée le 2026-11-30, rouge d'abord ; demandée par la session de livraison.* **(a) `INC-386` — `kill -TERM` sur `campagne.sh ouvrir`.** *Constat* (campagne de livraison, 2026-11-30) : arrêter `ouvrir` par `SIGTERM` n'a **pas** arrêté l'arbre de sa commande — `verify-droits-fins.sh` et son `e2e:ui` ont survécu trois minutes au verrou rendu, jusqu'à un `SIGKILL` de la session de livraison : une commande sans verrou mesure la pile des autres. *Cause* : le `trap` de `campagne_ouvrir` ne transmettait `TERM` qu'au fils DIRECT (`bash -c`), qui mourait sans ses descendants ; `ouvrir` voyait son fils fini et rendait le verrou. Le chemin de la durée maximale (`INC-367`) tuait l'arbre, pas celui du signal. *Correction* : `_campagne_arreter_et_attendre` — `TERM` à tout l'arbre, le plus profond d'abord (`_campagne_tuer_arbre`), puis `ouvrir` ATTEND (15 s au plus) que chaque descendant soit mort, tue d'un `KILL` ce qui résiste, et ne rend le verrou qu'ensuite. *Preuves* (`scripts/verify-campagne.sh`, section 9, répertoire de verrous jetable : aucune pile) : **rouge avant — 76 contrôles, 1 anomalie** (« un SIGTERM envoyé à « ouvrir » laisse un descendant vivant ») ; **vert après — 77 contrôles, aucune anomalie** : le petit-fils (`bash -c` puis `sleep`) est arrêté, le verrou est libre, et un descendant qui IGNORE `TERM` est tué d'un `KILL` en 16 s. "
"**(b) `INC-387` — la section 9 de `verify-droits-fins.sh`.** *Constat* : « Suites, tests unitaires et build » rejouait `npm run e2e:api` et `npm run e2e:ui` ENTIERS (≈ 1 h 30 sous le verrou, la campagne de la session de livraison l'a arrêtée à 2 h 40 de verrou) et **jetait leur sortie** (`>/dev/null 2>&1`) : un « ECHEC npm run e2e:api » sans cause. C'est la classe d'`INC-368`, `INC-373` et `INC-376`. *Correction* : la section ne joue par défaut que les specs de SON unité (`e2e/api/droits-fins.spec.ts`, `droits-interface.spec.ts` ; `e2e/ui/droits-fins.spec.ts`, `droits-fins-croises.spec.ts`, `droits-interface.spec.ts`) ; `--suites-completes` rétablit les suites entières, pour un jeu isolé sur base fraîche ; la sortie de chaque suite est GARDÉE dans un fichier de l'emplacement et sa fin citée sur un échec (comme la section 8), une suite verte ne laisse rien. *Preuves* : garde de sources `webapp/src/lib/droits-fins-suites-bornees.test.ts` — **rouge avant** (deux suites entières sans condition, sept sorties jetées), **vert après** (6 tests) ; `scripts-bornes`, `seed-rejeu` et `jetons-harnais` verts (90 tests). **Limite dite** : `verify-droits-fins.sh` n'a pas été rejoué par cette unité avec la section bornée ; c'est le rejeu de la session de livraison, sur base fraîche, qui le prouve — les sections 1 à 8 sont VERTES sur base fraîche depuis le 2026-11-30 (42 contrôles). **Rejoué le 2026-11-30 (campagne du lot `8f3da063e`, décision 1092) : `verify-droits-fins.sh` entier VERT, section 9 bornée comprise — 44 contrôles, aucune anomalie, 5 449 s.**

### 3.28 Le rejeu de `verify-harness.sh` du 2026-11-30 : ce qu'il prouve, et ce qui reste — `INC-125`, `INC-390`, `INC-391`, `INC-392`, décision 1093

*Écrite le 2026-11-30, documents seuls (gel de livraison), sur le journal de la campagne du lot `8f3da063e`.* **Ce que le rejeu prouve** (`INC-125`, le périmètre de la fiche : les compteurs dérivés) : en **5 983 s (≈ 1 h 40)**, sur un seed complet, le harnais dénombre `api` 1 448, `ui` 1 426 et `mail` 59 scénarios **sans littéral** et l'exécution rend ces comptes ; `test:sql` rend 187 fichiers et 6 118 assertions, `test:unit` 6 874 verts, le typecheck est vert, le rapport est servi, les six dégradations font échouer le harnais, et tout ce qu'elles altèrent est restauré. **Deux anomalies, qui ne sont pas des compteurs** : (1) `e2e:ui` — deux scénarios rouges sur 1 426 (`INC-392`) ; (2) `e2e:api` « reste rouge après restauration » — les deux scénarios de `demarrage.spec.ts` que `e2e:ui` ou `e2e:mail` laissent rougir (`INC-390`), sans que le harnais le dise (`INC-391`). **Décision** : `INC-125` reste `[~]` jusqu'à un rejeu sans anomalie ; **(a)** `INC-391` — le §10 garde la sortie de `e2e:api` et de `test:sql` et cite la fin et les tests en échec, comme la section 8 de `verify-droits-fins.sh` ; **(b)** `INC-390` — mesure sous verrou : un déclencheur jetable consigne chaque changement de `status` de `mail_inbound_accounts`, le rapporteur JSON de Playwright donne l'instant de chaque test, l'intersection nomme la spec fautive, qui remet la boîte dans l'état où elle l'a prise ; **(c)** `INC-392` — chaque scénario rouge est rejoué seul, vingt fois.

**Résultat de (a) — `INC-391` (2026-11-30, décision 1097).** `verify-harness.sh` définit `citer_suite <journal> [lignes]` : sur un échec, elle cite les tests en échec par leur nom (Playwright, vitest, pgTAP), puis la fin du journal ; les cinq suites de la campagne l'emploient, et le §10 garde `sql-restauration.log` et `api-restauration.log` dans l'emplacement du harnais. Garde de sources `webapp/src/lib/harnais-sortie-gardee.test.ts` (rouge sur la révision d'avant : deux verdicts muets, deux échecs sans citation). Exception dite : les contrôles de non-complaisance de la §9 (le rouge y est l'attendu) gardent `/dev/null`.

**Résultat de (b) — `INC-390` (2026-11-30, décision 1099).** La spec fautive n'est ni `ui` ni `mail` : mesure du 2026-11-30 sous verrous courts (`dd-inc390-*`, un déclencheur jetable sur `mail_inbound_accounts` qui consigne l'instant, l'ancien et le nouveau `status` et `last_error`, le rôle ; un rapporteur Playwright qui écrit le début et la fin de chaque test ; l'intersection nomme le test en cours ; tout est retiré à la fin, la boîte système remise dans l'état pris). **Ce que la mesure a écarté** : onze specs `ui` candidates ; le projet `mail` entier (59 scénarios, dont `zz-recompte-memoire`) ; le projet `ui` entier en trois tranches (488 + 467 + 471 = **1 426 scénarios**) — **aucun** changement d'état de LA boîte système (`b725d27f-…`), `demarrage.spec.ts` verte (6 verts) à la fin de chaque fenêtre ; les 23 changements consignés par les deux dernières tranches `ui` sont ceux des comptes que les tests créent ou prennent pour eux. **Ce que la mesure a trouvé** : le projet `api` entier (1 449 tests), jouée APRÈS les suites d'interface, a rougi `demarrage.spec.ts:125` (« l'étape « boite-systeme » est accomplie pour l'administratrice », reçu 0) ; le déclencheur montre la boîte système (`systeme=t`) passer **`ok` → `pending` à 16:40:38,984 UTC, pendant `api/comptes-entrants.spec.ts:257`**, puis **`pending` → `ok` à 16:40:46,576**, écrit par la veille de `mail-sync` ; `demarrage.spec.ts:125` a joué de 16:40:45,755 à 16:40:45,837 — **dans l'intervalle, boîte `pending`**. **Cause** : le scénario « un mot de passe fourni RÉÉCRIT le secret sans changer sa référence » (`e2e/api/comptes-entrants.spec.ts`) remplace le mot de passe de la boîte système par `upsert_mail_inbound_account` ; la base REMET alors l'état à `pending` (« un `ok` obtenu avec l'ancien secret ne dit rien du nouveau », §13, et le scénario l'asserte). Son `finally` rend le MOT DE PASSE du seed par le même appel — qui remet `pending` une seconde fois : **l'état `ok` du seed n'est jamais rendu**. Il revient quand la veille de `mail-sync` reteste la boîte au tick suivant (`MAIL_SYNC_POLL_INTERVAL=60` en développement) ; `demarrage.spec.ts`, douze fichiers plus loin dans l'ordre alphabétique et sept secondes plus tard, compte `boite-systeme` (`status = ok`) : **c'est une course contre la veille**, et non un effet des suites d'interface ou de messagerie. **Fait (décision 1100)** : `e2e/api/comptes-entrants.spec.ts` rend l'état de la boîte système (`status`, `last_error`, `last_checked_at`) et le relit. **Preuve (rouge avant, vert après)** : (1) le scénario relit la boîte système APRÈS son `finally` et exige l'état d'avant — sur la révision d'avant, **rouge** (attendu `ok`, reçu `pending`) ; sur la révision corrigée, vert. (2) Le couple `comptes-entrants.spec.ts` puis `demarrage.spec.ts`, rejoué **six fois**, la boîte remise `ok` avant chaque tour : **révision d'avant — `demarrage.spec.ts:125` ET `:173` rouges 6 fois sur 6** (« 2 failed, 18 passed »), boîte laissée `pending` ; **révision corrigée — 0 rouge sur 6** (« 20 passed »), boîte laissée `ok`. (3) Le projet `api` entier n'a, dans la mesure de la décision 1099, qu'UN scénario qui déplace LA boîte système (celui-ci) : aucun autre à rendre. **Limite dite** : le délai entre le scénario fautif et `demarrage.spec.ts` est d'environ une seconde dans le couple rejoué, de sept dans le projet entier (où le rouge est une course contre le tick de la veille, `MAIL_SYNC_POLL_INTERVAL=60`) : le taux de 6 sur 6 est celui du couple, pas une prévision du projet entier — la correction, elle, supprime la course (l'état est rendu, rien n'attend plus la veille). **La preuve d'exécution entière est le prochain rejeu de `verify-harness.sh`** (celui de la clôture d'`INC-125`). **Conséquence pour le plan** : `INC-125` n'a plus à attendre une « suite qui laisse la boîte non `ok` » — la course est dans le projet `api` seul, et se joue aussi bien au §3 qu'au §10 du harnais. **Correction spécifiée (avant le code)** : le scénario rend ce qu'il a pris — `status`, `last_error` et `last_checked_at` de la boîte système, lus AVANT et rendus par la clé de service dans son `finally`, comme `api/tester-connexion.spec.ts` (leçon d'INC-061, que l'en-tête du fichier annonce déjà : « aucune écriture n'est laissée derrière ») ; **jamais `demarrage.spec.ts` assoupli**. **Preuve** : le scénario relit la boîte APRÈS son `finally` et exige l'état d'avant — rouge avant la correction (la boîte est `pending`), vert après ; puis `comptes-entrants.spec.ts` suivi de `demarrage.spec.ts`, rejoués N fois : le taux de rouge de `demarrage.spec.ts:125` avant et après. 

**Résultat de (c) — `INC-392` (2026-11-30, décision 1103).** **Mesure du 2026-11-30 (sous verrous courts `dd-inc392-*`, un worker, chaque scénario rejoué SEUL en `--repeat-each=20`).** `formulaire-selecteurs.spec.ts:141` — **3 rouges sur 20** ; `mails-prepares.spec.ts:109` — 1 sur 20, puis **5 sur 60** ; `consignes-connecteur.spec.ts:93` — **20 sur 20** ; `etat-messagerie.spec.ts:94` — 0 sur 20 ; `actions-groupees-inbox.spec.ts:218` — 0 sur 20 ; `pieces-non-analysees.spec.ts:222` (quatre paliers) — 0 sur 80. Le projet `ui` entier, joué en trois tranches (1 426 scénarios), n'a rendu qu'UN rouge : `formulaire-selecteurs.spec.ts:141`. **Les causes nommées.** **(1) `formulaire-selecteurs.spec.ts:141` — une course du TEST** : `selecteurPret` attend que le sélecteur ne soit plus `aria-busy`, mais le contrôle chargé reste `disabled` ENCORE ~100 ms, jusqu'à ce que la lecture de `ecriture_permise` (`channels?select=ecriture_permise`) revienne et que React retire l'attribut. Observé par un `MutationObserver` sur vingt chargements : le sélecteur « occupé » est posé à ~350 ms, remplacé à ~440 ms par le sélecteur chargé **désactivé et non occupé**, rendu actif à ~540 ms ; **à l'instant où `selecteurPret` rend la main, le contrôle est encore désactivé 6 fois sur 20**. `membre.focus()` sur un `select` désactivé est sans effet : `toBeFocused` échoue (3 sur 20). **(2) `mails-prepares.spec.ts:109` — un DÉFAUT DU PRODUIT** : `webapp/src/app/FormulaireEnvoi.tsx`, `useEffect(() => { if (ouvert) premierChamp.current?.focus() }, [ouvert, identites])` — le focus est ramené sur le premier champ (« Expédier depuis ») **chaque fois que la liste des identités d'envoi change**, donc aussi quand elle ARRIVE APRÈS que la personne a déplacé le focus ailleurs (ici sur « Écarter »). Observé sur soixante passages instrumentés : dans le seul rouge, `document.activeElement` est un `SELECT` juste après `focus()` sur le bouton — le bouton n'a pas été remplacé, le focus lui a été VOLÉ ; l'Entrée suivante ne confirme rien (l'élément « Confirmer » n'apparaît jamais : les 5 rouges des soixante passages sont tous à `toBeFocused` ; le rouge isolé des vingt premiers était à `toHaveCount(0)`, au :121 — même scénario, autre forme, non instruite). C'est un défaut d'accessibilité réel (le focus ne doit pas être repris par une donnée qui arrive), pas seulement un test fragile. **(3) `consignes-connecteur.spec.ts:93` — l'ÉTAT de la pile, non un hasard** : le scénario attend le texte du « socle » que le service `mcp` publie dans `connector_instructions.base` **à son démarrage** ; une reconstruction de la base (`reconstruire_base_dev`) recrée la ligne VIDE et ne redémarre pas `mcp` (conservé, §3.6). Mesuré : `length(base)` = 0 après les reconstructions de cette session (le conteneur `mcp` datait de 15:28 UTC, la base de 17:28) ; **après `docker restart` de `mcp`, 3 341 caractères, et 10 passages sur 10 verts** (20 sur 20 rouges avant). La même classe que le rouge de `verify-mcp.sh` de la tranche 5b (décision 1098 : « le service publie son socle au démarrage »). **Non reproduits seuls** : `etat-messagerie.spec.ts:94`, `actions-groupees-inbox.spec.ts:218`, `pieces-non-analysees.spec.ts:222` — 0 rouge sur 120 passages seuls, et aucun dans les trois tranches `ui` : leur rouge de la campagne reste **non expliqué** (l'ordre ou la charge, sans preuve). **Corrections spécifiées (avant le code, rouge d'abord).** (1) `selecteurPret` accepte `{ actif: true }` et attend alors `toBeEnabled()` ; le scénario clavier l'emploie ; rouge avant = 3 sur 20, vert après = 0 sur 60. (2) `FormulaireEnvoi` ne ramène le focus sur le premier champ QU'UNE FOIS par ouverture (jamais parce que la liste des identités change) ; preuve déterministe : la lecture des identités est RETARDÉE (`page.route`), le focus est mis sur « Écarter », la liste arrive, le focus y reste — rouge avant (il passe au `select`), vert après ; puis `mails-prepares.spec.ts:109` rejoué soixante fois. (3) `reconstruire_base_dev` redémarre `mcp` après le seed — le service republie son socle par son chemin RÉEL (CLAUDE.md §8 : aucune trace fabriquée) — et le constat final exige un socle non vide ; preuve : `verify-reconstruction.sh` rouge avant (socle vide après la reconstruction), vert après. (4) les trois non reproduits restent ouverts, sans correctif sans cause. 

**Fait (c) (1) — `INC-392` (2026-11-30, décision 1104).** **Correction (1) faite et prouvée (décision 1104)** : `e2e/ui/formulaire-selecteurs.spec.ts` — `selecteurPret(page, cle, { actif: true })` attend `toBeEnabled()` après `aria-busy` ; le scénario clavier l'emploie, les scénarios qui constatent un contrôle désactivé (la lectrice) ne le demandent pas. **Rouge avant, vert après** : le scénario clavier rejoué SEUL soixante fois — **révision d'avant 13 rouges sur 60** (« `toBeFocused` : reçu inactive »), **révision corrigée 60 sur 60 verts** (même verrou, même pile). Aucun changement du produit : le contrôle désactivé ~100 ms le temps de lire l'autorisation d'écrire est un état que le `docs/DESIGN_SYSTEM.md` §5.22 ne décrit pas (il ne désactive que pendant la lecture de la liste et après son échec) — consigné en `INC-395` ; ce que la preuve attendait à tort, c'était un contrôle déjà actif. 

**Fait (c) (2) — `INC-392` (2026-11-30, décision 1105).** **Correction (2) faite et prouvée (décision 1105)** : `webapp/src/app/FormulaireEnvoi.tsx` — le focus d'ouverture n'est posé qu'UNE FOIS par ouverture (`focusDOuverturePose`), et seulement s'il est encore là où l'ouverture l'a laissé (le corps du document ou la commande qui a ouvert : `pointDOuverture`) ; l'arrivée de la liste des identités ne le reprend plus à la personne qui l'a déplacé. Règle ajoutée au `docs/DESIGN_SYSTEM.md` (« ouvrir un formulaire déplace le focus dans son premier champ » : une seule fois, jamais contre la personne). **Rouge avant, vert après** : (i) un test DÉTERMINISTE — `mails-prepares.spec.ts`, « le focus mis sur « Écarter » n'est pas repris quand la liste des identités arrive » : la lecture des identités est retardée de deux secondes (`page.route`), le focus est posé sur « Écarter », la liste arrive, le focus doit y rester puis l'Entrée ouvrir la confirmation — **rouge avant** (reçu `inactive` : le focus est parti sur le `select`), **vert après** ; (ii) l'ancien scénario « Écarter » rejoué seul **60 fois : 5 rouges sur 60 avant, 0 sur 60 après** ; (iii) les specs du formulaire d'envoi — `mails-prepares`, `envoi` (dont `:79`, « Expédier depuis » prend le focus à l'ouverture), `envoi-pieces-jointes`, `domaine-absent-envoi` — **23 verts**. **Capture observée** : `e2e/output/CRM-128/inbox-ecarter-confirmation-xl-1440.jpg` (la confirmation s'ouvre, « Écarter le mail » porte l'anneau de focus) ; aucun changement visuel. 

**Fait (c) (3) — `INC-392` (2026-11-30, décision 1106).** **Correction (3) faite et prouvée (décision 1106)** : `scripts/lib/reconstruction.sh` — `reconstruction_republier_socle` (`docker restart` du conteneur `mcp` — le même conteneur, le même volume d'état —, puis l'attente de `connector_instructions.base` non vide, puis de l'état `healthy`), appelée après le seed et avant le constat final ; un échec fait échouer la reconstruction, journal cité. Le service publie son socle par son chemin RÉEL (CLAUDE.md §8 : aucune trace fabriquée ; `docs/SPEC-seed.md` §56 disait déjà « le socle n'est pas posé ici »). **Rouge avant, vert après** : (i) garde de sources `webapp/src/lib/reconstruction-republie-socle.test.ts` — **rouge** sur la bibliothèque d'avant (« seed, constat » : le redémarrage manque), **vert** après (5 tests) ; (ii) exécution, nouvelle option `scripts/verify-reconstruction.sh --socle-seul` (UNE reconstruction, puis le constat du socle) — **rouge avant : « le socle des consignes est VIDE après la reconstruction (0) »** (9 contrôles, 1 en échec), **vert après : `connector_instructions.base` porte 3 341 caractères** (9 contrôles, aucune anomalie) ; (iii) le script ENTIER — **46 contrôles, aucune anomalie** (la section 2 porte le même constat ; `mcp` reste « conservé : même conteneur », un `docker restart` ne le recrée pas) ; (iv) le symptôme lui-même : `consignes-connecteur.spec.ts` entier, joué APRÈS ces reconstructions et SANS redémarrage manuel de `mcp` — **4 verts** (le scénario :93 était rouge 20 fois sur 20). **Un faux départ, dit** : la première version rendait la main dès le socle publié ; le service n'était alors que « starting », et le constat final de la reconstruction (« services hors d'état healthy : mcp ») la refusait — la fonction attend maintenant aussi `healthy`. Le témoin « RECONSTRUCTION INACHEVÉE » que cet échec a laissé a fait refuser `verify-seed.sh` (code 76) : c'est la garde d'`INC-379` qui fait son métier, rien à corriger. 

### 3.29 Un échec d'intégration du connecteur se cite en entier — `INC-397`, décision 1115

*Écrite le 2026-12-01, avant le code (`CLAUDE.md` §5), sur le journal de la campagne du lot 5b (`/var/tmp/p2enjoy-crm-livraison/camp-mcp.log`).* **Le défaut.** `scripts/verify-mcp.sh` répond à un échec d'intégration par `grep -E 'FAILED|passed|failed' integration.log | tail -n 3` : sur « 15 failed, 109 passed » il ne nomme que les deux derniers tests en échec (les deux de `test_integration_vues.py`, dernier fichier de la liste où un test rougit) et le bilan ; le journal est dans un répertoire temporaire que le harnais supprime, et le passage à travers Caddy réécrit le même fichier que le passage en direct. Les treize autres noms sont perdus : la session de livraison ne peut ni dire si la correction d'`INC-378` tient ni nommer l'état du jeu dont dépend une preuve (la classe d'`INC-391`, §3.28 (a)).

**La règle.** (a) **Tout échec d'un passage d'intégration cite chaque test en échec par son identifiant `pytest` (`fichier::test`)** — pas sa raison, qui allonge la ligne —, **quarante au plus**, « et N autres » au-delà (le nombre exact, jamais une troncature muette), **puis la ligne de bilan**. (b) **Le journal de chaque passage est gardé** : `${P2ENJOY_TMP:-/tmp}/p2enjoy-verify-mcp-integration-direct.log` pour le passage en direct, `…-caddy.log` pour le passage à travers Caddy (deux fichiers : le second ne réécrit plus le premier), copiés avant que le répertoire de travail soit retiré, et **leur chemin est cité** dans le verdict d'échec. Un passage vert garde aussi son journal (une ligne de plus dans le répertoire temporaire du projet, qui est de toute façon nettoyé par `resetMe.sh`). (c) **La citation est une fonction de bibliothèque**, `citer_echecs_pytest <journal> [maximum]` dans `scripts/lib/citer-echecs-pytest.sh` : elle lit le résumé court de `pytest` (`FAILED fichier::test - raison`), retire les couleurs, les doublons et la raison, et rend une ligne ; sur un journal sans échec nommé elle dit « aucun test nommé dans le journal » (et donne la dernière ligne), jamais le silence ; sur un journal absent elle le dit. (d) **Garde de sources** `webapp/src/lib/verify-mcp-citation.test.ts` (`@verifies INC-397`) : `verify-mcp.sh` n'emploie plus `tail -n 3` sur le journal d'intégration, appelle la bibliothèque dans ses deux échecs, garde les deux journaux sous des noms distincts ; la bibliothèque est **éprouvée sur un journal simulé** (quinze échecs : quinze noms ; cinquante : quarante noms et « et 10 autres » ; aucun échec nommé ; journal absent). **Rouge avant** : le script d'avant (deux noms sur quinze, aucun journal gardé) ; **vert après**.

**Fait (décision 1117, 2026-12-01).** La bibliothèque, l'emploi aux trois échecs d'intégration (y compris « reste rouge après restauration », qui ne citait rien non plus, son journal étant gardé sous `…-integration-restauration.log`) et la garde de sources sont posés ; le bilan cité est la DERNIÈRE ligne de `pytest` (« … in 129.11s »), de sorte qu'un journal tout ignoré (« 20 skipped in 1.61s ») rend aussi le sien. **Preuves** : rouge avant 8 sur 8, vert après 10 sur 10 ; un vrai journal de `pytest -q` rouge relu par la bibliothèque ; `scripts/verify-mcp.sh` entier rejoué, 136 contrôles sans anomalie.

**Ce que cette correction ne fait pas.** Elle ne dit pas POURQUOI les quinze rougissent : c'est l'instruction de la cause d'`INC-397` (rejeu sous verrou de campagne : remise à zéro, `e2e:ui` entier, puis l'intégration seule). Hypothèses à départager, non des faits : un résidu d'interface (H1), l'écart de jour entre le seed local et `current_date` de la base (H2, le seed du 2026-12-01 est de 23:29 UTC la veille), un résidu de `api` ou de `mail` (H3). **Connecteur MCP : sans objet.**

**(d) Un spec E2E ne nettoie que par des noms que la base connaît (`INC-397` (b), décisions 1167 et 1172 — prouvé sur la pile le 2026-12-10).** *Cause des quinze échecs nommée* : le nettoyage de `e2e/ui/connecteur-vues.spec.ts` supprimait `mcp_grants?…&famille=eq.affaires&action=eq.consulter` (les anciens noms de la matrice, que la `0208` a convertis sur la table) ; une requête qui nomme une colonne absente est REFUSÉE (400), personne ne lit la réponse d'un `DELETE` de nettoyage, et la case `cards:read` du business developer restait — chaque preuve d'intégration qui la pose rendait alors 409. **Règle** : tout filtre REST écrit dans un spec sur `mcp_grants` nomme une colonne que la table porte (`sub`, `workspace_id`, `family`, `action`, `granted_by`, `granted_at`), et, en littéral, une famille et une action de la liste fermée (`FAMILLES_MCP`, `ACTIONS_MCP`). **Preuve** : `webapp/src/lib/e2e-grants-connecteur.test.ts` lit tous les specs de `e2e/` — non vide (au moins dix requêtes), colonnes, valeurs — ; rouge avant la correction (2 échecs sur 3), vert après. **Limite** : le contrôle juge les chaînes de requête sur `mcp_grants`, non un nettoyage sur une autre table ; la classe plus large (un nettoyage dont la requête échoue sans bruit) relève de `scripts/mesurer-residus.sh` (`INC-392`). **Connecteur MCP : sans objet.**

### 3.30 La scène de la remise des webhooks part d'une file vide — `INC-396`, décision 1144

**Cause nommée de la forme E2E (2026-12-01, décision 1144).** `claim_webhook_deliveries` prend **cinquante remises dues par passage** (`LIMITE_PASSAGE`, `docs/SPEC-webhooks.md` §5.2), triées par échéance, et la tâche `pg_cron` fait **un passage par minute** : un arriéré de plus de cent remises dues vers les webhooks ACTIFS fait attendre celles d'une scène plus de trois minutes — plus que les 150 s de `attendreEssai`. Les deux webhooks actifs du seed (« Tableur commercial », « Automate Refonte ») reçoivent une remise par événement de campagne ; l'arriéré est celui des scénarios précédents. **Expérience contrôlée** (verrou `dd-inc398-396`, un worker, le scénario SEUL) : 160 remises dues insérées vers « Tableur commercial », puis `webhooks-remise.spec.ts` — **il échoue exactement comme en campagne** : `attempts` reste à 0 pendant les 150 s (« reçu 0 », ligne 73) ; l'arriéré échantillonné toutes les dix secondes baisse de cinquante par minute (167, 117, 67…). Les hypothèses H1 (la tâche ne réveille pas la fonction), H3 (la fonction occupée ou redémarrée) et H4 (le récepteur lent) ne sont pas nécessaires : la file explique le symptôme à elle seule. **Ce qui n'est PAS établi** : que l'arriéré dépasse cent remises dans la fenêtre `api` entière des campagnes qui ont rougi — la preuve est de suffisance, non de nécessité ; la scène nomme désormais l'arriéré à son échec (« N remise(s) due(s) en file »), et la prochaine campagne rouge le dira. **Correction, dans la scène et non dans le produit** (50 par passage est le §5.2) : `e2e/api/webhooks-remise.spec.ts` part d'une **file vide** — `attendreLaFileVide` attend que les remises dues des webhooks actifs soient à zéro (jusqu'à dix minutes), mesure l'arriéré de départ et l'écrit —, et un échec d'`attendreEssai` cite l'arriéré. Un état déterministe (`CLAUDE.md` §15), jamais un délai allongé. **Vert** : avec 160 remises dues insérées, la scène mesure l'arriéré au départ (160), attend la file vide, puis passe — **2 verts en 5,2 minutes** (le même scénario, avant : échec à 150 s) ; sans arriéré, **2 verts en 1,8 minute**, le chemin rapide est inchangé. **Reste ouverte : la forme UNITAIRE** — `supabase/functions/webhooks/remise.test.ts:73` à plus de 20 s (`import` : 134 s) quand `test:unit` est rejoué sous charge, `BlocChampsCommunsCard` T8, 16 tests dans 13 fichiers. Le fichier n'importe que des modules locaux et `vitest` : ce n'est pas lui, c'est la charge de la machine (seize cœurs, `test:unit` en monte autant de workers `jsdom`, pendant que d'autres sessions bâtissent des images et jouent des campagnes) ; `webapp/vitest.config.ts` porte déjà `testTimeout: 20_000` pour cette cause (décision 594). **Mesure de la forme unitaire (2026-12-01, décision 1145, verrou `dd-inc396-unitaire`).** `test:unit` (6 929 tests) joué par `vitest --reporter=json` : **A, seul, la machine au repos : 76 s, aucun échec** (la suite charge déjà la machine à 22 sur seize cœurs) ; **B, sous seize brûleurs de CPU (charge 40, 2,5 fois les cœurs) : 163 s, aucun échec** — le fichier le plus lent, `AdministrationWorkflows.test.tsx`, passe de 51 à 104 s, mais aucun TEST ne dépasse les 20 s ; **C, les mêmes brûleurs et huit workers : 246 s, aucun échec** ; `remise.test.ts` : 0,1 s dans les trois. **La saturation du processeur seule NE REPRODUIT PAS** « `import` 134 s » ni le délai dépassé de `remise.test.ts:73`. **Piste relevée au passage** : pendant la mesure, la machine portait **6 091 Mio d'échange utilisés** sur 38 260 Mio de mémoire (11 744 Mio disponibles) — elle est sous PRESSION DE MÉMOIRE ; un `import` de 134 s est la signature d'un échange (une lecture disque par page), non d'un processeur trop sollicité. **Non établi** : la pression de mémoire pendant les campagnes qui ont rougi. **Instrumentation posée (décision 1145)** : (a) le journal d'une exécution unitaire ROUGE (`e2e/output/journaux-unitaires/`) porte la ligne « Machine » — charge sur trois durées, mémoire disponible, échange utilisé, processeurs (`releverLaMachine`, `webapp/vitest.rapporteur-echecs.ts`, test rouge puis vert) ; (b) un scénario `ui` ROUGE joint à son rapport — et écrit dans la sortie — le relevé de l'infrastructure à l'instant de l'échec : charge, mémoire, échange, services ni sains ni simplement démarrés, services redémarrés ou tués par le noyau (`releverLInfrastructure`, `e2e/ui/fixtures.ts`) ; un scénario vert n'en porte pas (éprouvé : un rouge volontaire et un vert côte à côte). **La prochaine campagne rouge nomme donc la machine** — pour `INC-396` (unitaire) comme pour les trois scénarios non expliqués d'`INC-392` : aucun correctif sans cause. 

### 3.31 Un port de prévisualisation occupé par un orphelin se nomme avant le build — `INC-401`, décision 1149

*Écrit le 2026-12-01, avant le code, sur la demande de la session de livraison.* **Le constat** : dans la fenêtre du lot 6 (`06-inc286-l6`), un délai (`timeout`) a tué `verify-harness.sh` en pleine campagne ; son `vite preview` est resté ORPHELIN sur le port 4173 ; les E2E des harnais suivants ont échoué à cause de lui, sans que rien ne nomme le coupable. `INC-386` (§3.27 a) arrête TOUT l'arbre de `campagne.sh ouvrir` sur `TERM` : elle ne couvre pas un harnais tué par un délai (`TERM`, puis `KILL`), dont le serveur de prévisualisation — lancé détaché par Playwright (`webServer`) — n'est ni arrêté ni nommé. **Pourquoi une garde et non un piège `TERM`** : un `KILL` ne se piège pas, et c'est lui qui laisse l'orphelin. **La règle** : avant `npm run build`, `e2e/playwright.config.ts` joue la garde (`scripts/lib/garde-port.mjs`) au chargement de la configuration, dans le processus principal. Un port libre : rien ne change. **Un port occupé : le démarrage est REFUSÉ, et le message NOMME le détenteur** — le processus (pid, ligne de commande bornée), son parent et son âge ; un parent `1` se dit **orphelin** (son lanceur est mort : typiquement une campagne tuée par un délai) ; la commande pour l'arrêter (`kill <pid>`) est écrite, **jamais exécutée** : la garde ne tue rien (un processus d'une autre session n'est pas à elle). **Limites nommées** : la garde lit `ss` ; hors Linux, ou sans `ss`, elle le DIT et ne bloque pas ; elle ne voit que l'écoute locale du port de l'emplacement (`WEBAPP_PREVIEW_PORT`). **Preuves, rouge d'abord** : un test unitaire de la lecture de `ss` et de la phrase (un port libre, un détenteur orphelin, un détenteur vivant, `ss` absent) ; l'exécution réelle — un écouteur sur un port d'essai : la garde refuse et nomme (code 1), l'écouteur arrêté elle laisse passer (code 0) ; puis Playwright lui-même : un scénario `ui` démarré sur un port occupé échoue AVEC la phrase de la garde, et passe sur un port libre. **Connecteur MCP : sans objet** (un harnais). **Rattachée à `INC-386`** (la même famille : ce que la campagne laisse debout), mais NEUVE : le cas d'un délai qui tue le harnais. **Faite le 2026-12-01 (décision 1150).** `scripts/lib/garde-port.mjs` (+ `.d.mts`, 9 tests unitaires, **rouges** avant le module) lit `ss -ltnpH` et `/proc` ; `e2e/playwright.config.ts` la joue au chargement de la configuration. **Précision de l'écriture** : la garde est posée au CHARGEMENT de la configuration par le processus principal (`TEST_WORKER_INDEX` absent, `--list` exclu), non dans la commande du serveur — **mesuré** : Playwright sonde l'adresse AVANT de lancer la commande, et refuse (« `http://127.0.0.1:4988 is already used` ») sans nommer personne ; une garde dans la commande ne tournait donc jamais. **Épreuve réelle par Playwright** (un écouteur sur un port d'essai) : **avant** — « is already used », rien d'autre ; **après** — « Le port 4988 est OCCUPÉ… détenteur : processus 1744426 — « python3 -m http.server 4988 » ; parent 1744422 ; lancé il y a 3 s ; … kill 1744426 — la garde ne tue rien », puis, l'écouteur arrêté, **le même scénario passe**. Exécution directe : code 1 et la phrase sur un port occupé, code 0 sur un port libre. 

### 3.32 Une scène choisit son affaire sans hasard — `INC-394`, décision 1151

**Cause nommée (2026-12-01, décision 1151) — ce n'était PAS l'ordre des scénarios.** Le projet `mail` ENTIER rejoué (63 scénarios, l'ordre alphabétique) : M6 rouge ; puis M6 **SEUL, trois fois : rouge** — la mitigation `zz-` n'était pas le sujet. Le message d'échec : Roundcube ne liste que `Inbox`, `Drafts`, `Sent`, `Junk`, `Trash` — **aucun dossier `CRM`** ; la boîte système n'en a aucun, `mail_folder_map` est vide : rien n'a été rangé. **La cause** : le scénario choisit son affaire par `cards?…&limit=1`, **SANS ORDRE ET SANS ESPACE** ; depuis que le seed pose « Studio Lumen » (`CRM-161`), la première ligne rendue est « Clip — Maison Arlo », une affaire du SECOND espace (relevée : `workspace_id …df7d`) — son adresse `c-rw3192mx@crm.p2enjoy.test` arrive dans la boîte système du PREMIER espace, qui ne la classe pas : aucun rangement, aucun dossier. L'ordre physique des lignes change dès qu'une ligne est réécrite : d'où le rouge « juste après une spec » et le vert « aux passages précédents » de la fiche d'origine. **Correction** : l'affaire est choisie de façon DÉTERMINISTE — l'espace du seed, la plus petite clé (`&workspace_id=eq.<seed>&order=id.asc&limit=1`) — dans les cinq lectures de ce motif qui rangent du courrier (`roundcube-dossiers`, deux dans `dossiers`, deux dans `ingestion`) et dans `e2e/api/inbox.spec.ts` ; `preuves-refus.spec.ts:535` (une affaire quelconque, pour un refus) reste. **Preuve** : M6 **rouge avant** (seul, trois fois, et dans le projet entier) ; **vert après** — M6 seul ×3 : 3 verts ; le projet `mail` ENTIER : **63 verts en 5,1 minutes**, dont M6 après mes deux scénarios de gros messages d'`INC-393` ; l'API inbox : 9 verts. **La règle** : un scénario qui range du courrier dans une affaire la désigne par l'espace du seed ET un ordre — jamais « la première ligne » d'une lecture sans ordre, dont la première ligne dépend de l'ordre physique des données.

### 3.33 La traçabilité d'un fichier se lit sur tout son en-tête, par la fonction PARTAGÉE qui existe — `INC-402`, décisions 1153 et 1154

*Écrit le 2026-12-01, avant le code, sur la demande de la session de livraison (même famille qu'`INC-398` et `INC-400`) ; **corrigé le même jour (décision 1154)**, toujours avant le code : la première rédaction créait une fonction `en_tete`, sans avoir lu `scripts/lib/`, où `entete_fichier` existe depuis la décision 704.* **Le constat** : **vingt harnais `verify-*.sh`, quarante-trois appels**, jugent qu'un fichier cite son unité par `head -N "$fichier" | grep -q '@spec CRM-xxx'` (N de 1 à 20, le plus souvent 3). Chaque unité qui ajoute son `@spec` AU-DESSUS de celui d'une unité plus ancienne le fait sortir de la fenêtre : le contrôle juge la POSITION d'une ligne, non la présence de la traçabilité qu'il nomme. `INC-398` (`verify-mail-ingestion.sh`) et `INC-400` (`verify-objectifs-canevas.sh`) l'ont corrigé fichier par fichier, chacun avec sa copie locale d'une fonction `en_tete`. **La règle** : `scripts/lib/entete.sh` définit `entete_fichier <fichier>` depuis la décision 704 (`INC-296`, `INC-309`, §3.6) — le bloc de lignes de COMMENTAIRE qui ouvre le fichier (`//`, `--`, `#`, `/*`, `*`), jusqu'à la première ligne de code ou vide —, et huit harnais la chargent déjà (`verify-administration-arborescence`, `verify-board`, `verify-card-costs`, `verify-commentaires`, `verify-couloirs`, `verify-liste`, `verify-ma-journee`, `verify-onboarding`). **Aucune seconde fonction n'est créée** (CLAUDE.md §1 : ne pas remplacer une solution existante fonctionnelle) : chaque harnais restant la charge (`source scripts/lib/entete.sh`) et juge `entete_fichier "$fichier" | grep …`. **Plus aucun harnais ne juge la traçabilité par `head -N`** : un garde de sources le refuse. **Les deux copies locales** d'`INC-398` et d'`INC-400` sont REMPLACÉES par la fonction partagée. **Seconde graphie, relevée au code (décision 1155)** : le premier décompte ne cherchait que `head -N` ; la graphie `head -n N` porte **douze harnais et quarante-neuf appels** — `verify-analytique`, `verify-armement-sequences`, `verify-mentions`, `verify-modeles-emails-ecran`, `verify-modeles-emails`, `verify-notifications`, `verify-relances` (déjà dans la première liste), `verify-rendu-modeles-emails`, `verify-sequences-ecran`, `verify-sequences-relance`, `verify-signature-identite`, `verify-types` — avec des fenêtres de 1 à 14 lignes. La mesure ne les trouve rouges nulle part aujourd'hui, mais c'est le MÊME défaut, à la même place : un garde qui ne refuserait que `head -N` laisserait revenir l'idiome sous une autre graphie. Ils sont donc convertis de même, et le garde de sources refuse les DEUX graphies — **trente et un harnais en tout**. **Preuves, rouge d'abord** : (1) un test de `entete_fichier` (`scripts/lib/entete.test.ts`) sur un en-tête RÉEL qui dépasse trois lignes (`mail-sync/src/mail_sync/mime_analyse.py` : `@spec CRM-054` à la sixième ligne) — `head -3` ne le voit pas, la fonction oui ; un fichier à shebang ; un bloc `/* … */` ; une ligne de code qui contient `@spec` plus bas n'est PAS de l'en-tête ; un fichier vide ; (2) le garde de sources : **rouge** tant qu'un `verify-*.sh` garde l'idiome (trente et un aujourd'hui), vert après ; (3) **chaque contrôle de traçabilité de chaque harnais, évalué sur les fichiers réels** — les variables de chemin des harnais résolues statiquement — : combien étaient rouges avec `head -N`, **tous verts** avec `entete_fichier` ; les contrôles dont la variable ne se résout pas statiquement sont NOMMÉS, non tus. **Un défaut de la fonction existante, mesuré (décision 1156)** : `entete_fichier "$f" | grep -q …` sous `set -o pipefail` — le régime de TOUS les harnais — rend FAUX quand `grep -q` trouve son motif et ferme le tube AVANT que `awk` ait fini d'écrire : `awk` meurt de SIGPIPE, le pipeline vaut 141, la traçabilité est déclarée absente alors qu'elle est là. **Mesuré** : `webapp/src/app/RouteCard.tsx` (en-tête de 8 Ko), `entete_fichier | grep -q "@"` sous `pipefail` — **0 échec sur 1 500 exécutions en série**, mais **97 échecs sur 12 000** (0,8 %) quand huit processus tournent en parallèle, comme pendant une campagne ; `head -14` sous la même charge : **0 sur 12 000** (sa sortie tient en une écriture). Reproduction DÉTERMINISTE : un en-tête de 378 Ko, motif à la première ligne — **141 à chaque essai**. Quatre-vingt-dix-sept fichiers du dépôt ont un en-tête de plus de 3,5 Ko ; les huit harnais qui chargent déjà la fonction (décision 704) y étaient exposés. **Correction** : la fonction rend 0 quand `awk` est coupé par la lecture (141) et garde tout autre statut (un fichier absent reste un échec) — dans la fonction partagée, un seul endroit, et non à chaque appel. **Preuves** : un test sur l'en-tête de 378 Ko, rouge d'abord (141), vert après ; un fichier absent reste en échec ; la mesure sous charge rejouée — **0 sur 12 000** attendu. **Fait le 2026-12-01 (décision 1157)** — voir la fiche `INC-402` de `docs/INCONSISTENCY_REPORT.md` pour les mesures. **Limites nommées** : la fonction s'arrête à la PREMIÈRE ligne vide — un en-tête coupé par une ligne vide n'est lu que jusque-là ; la preuve (3) dit si un contrôle réel en souffre, et la fonction n'est pas élargie sans ce besoin mesuré ; un en-tête qui n'est pas un commentaire (un fichier Markdown) n'est pas lu par cette fonction ; la preuve (3) n'exécute pas les harnais — ils exigent la pile et leurs verrous. **Connecteur MCP : sans objet** (un harnais).

### 3.34 Les harnais jugent la propriété, non un état figé du seed ni d'une migration historique — suite d'`INC-400`, décision 1158

*Écrit le 2026-12-01, avant le code, sur la demande de la session de livraison (`c2`) et les relevés de la session `06` (son lot 6 d'`INC-286`) et de mon rejeu d'`INC-402`.* **Le constat** : des `verify-*.sh` rougissent sur un code SAIN, antérieurs au lot 6 — leurs contrôles jugent un état que le seed ou une migration récente a changé (`INC-400`, `docs/INCONSISTENCY_REPORT.md`). **La règle** (celle d'`INC-398`) : un contrôle nomme la PROPRIÉTÉ qu'il garde — jamais un total figé qu'une autre unité modifie légitimement ; quand la propriété est un compte, il compte ce que son unité possède ; quand c'est une forme, il nomme chaque élément (ses colonnes, ses clés) au lieu d'un nombre sans nom.

**Tranche A1 — la famille « notifications »** (mesurée sur la base de développement saine, le 2026-12-01). (1) **Le seed livre QUATRE notifications**, non deux : les deux des mentions d'affaire (`CRM-064`), une mention d'ORGANISATION (`CRM-153`, `subject_organization_id` non nul) et un `mail_transfer` (`CRM-156`). `verify-mentions-composeur.sh` (§9), `verify-notifications.sh` (§5 et la restauration) et `verify-preferences-notifications.sh` (§6) comptaient `read_at is null` sur TOUTE la table : ils comptent désormais **les notifications des mentions d'affaire** (`type = 'mention' and subject_card_id is not null`) — la propriété qu'ils nomment (« provoquées par les deux mentions du seed »). (2) **`notifications` porte NEUF colonnes et QUATRE clés étrangères**, non huit et trois : `CRM-153` a ajouté `subject_organization_id` et sa clé composite vers `organizations`. `verify-notifications.sh` §2 nomme désormais ses colonnes (le jeu exact, triées) et ses clés (le jeu exact des quatre) — un ajout inconnu rougit encore, mais le contrôle dit CE QU'IL ATTEND ; « aucune `updated_at` » reste une mesure à part. (3) **`verify-mentions-composeur.sh` D-E** : le motif de la dégradation « l'émission UNE PAR UNE (§35.2) » est PÉRIMÉ — `poserUneMention` prend un 5e argument, `table`, depuis `CRM-153` (2026-11-18) ; la dégradation lit le module tel qu'il est : la boucle avec `table`, remplacée par un `POST` groupé sur `table`. (4) **`verify-preferences-notifications.sh` §5** : « aucune case « email » dans la surface » est PÉRIMÉ — `CRM-069` T5 ajoute dans `ReglagesNotifications.tsx` un second `fieldset`, « Par email », le récapitulatif quotidien d'espace (`docs/SPEC-notifications.md` §42.1, note d'arrivée de `CRM-069` ; `digest_subscriptions`, non `notification_preferences`). La propriété gardée reste : AUCUNE préférence d'email PAR TYPE — la table n'a ni `channel`, ni `email`, ni `digest` (mesuré en base), et la surface n'envoie aucun argument d'email à `definir_preference_notification` ; le récapitulatif est une case SÉPARÉE d'espace.

**Hors de cette tranche — nommé, à arbitrer par la session de livraison** : les harnais qui REJOUENT une migration historique pour se restaurer — `verify-preferences-notifications` (la `0067` rejouée laisse `definir_preference_notification`, `notification_consentie` et `notifications_lecture` à leur forme historique, que les `0188`, `0190` et `0191` ont redéfinies), `verify-mail-classement` (les `25` et `70`), `verify-recherche` (la `68`, `next_action` déplacée aux rattachements par la `0108`) — partagent une seule cause : **leur dégradation part de la migration d'ORIGINE, non de la définition VIVANTE**. Une correction propre est un mécanisme commun (capturer la définition vivante avant de dégrader, la rendre après) : c'est une unité à part, proposée sous `INC-403`, non glissée dans cette tranche. **Aussi nommés, à traiter dans les tranches suivantes d'`INC-400`** : `verify-recherche` (compteurs figés 41/3/4, « audi », index GIN), `verify-modeles-emails-ecran` et `verify-sequences-ecran` (le chemin de Chromium du CloudWorker, le seed à 3 modèles), `verify-card-costs` (`cards.channel_id`), `verify-mail-inbound` (4 comptes dont 2 système, 4 secrets). **Preuves de la tranche A1** : chaque harnais rejoué sous verrou court (`--rapide` quand il existe), le contrôle rouge avant devenu vert, et la dégradation D-E vue ROUGIR quand la boucle est groupée. **Connecteur MCP : sans objet** (des harnais).

**Tranche A2 — `verify-card-costs` et `verify-mail-inbound`** (relevées par mon rejeu d'`INC-402`, 2026-12-01, sous verrou court ; causes MESURÉES sur la base saine). (1) **`verify-card-costs.sh` §4** : la requête du « cas croisé » joint `public.channels` par `cards.channel_id` — colonne qui n'existe plus : une affaire peut avoir plusieurs rattachements, portés par `public.card_placements` (`card_id`, `channel_id`). Le harnais s'arrêtait (`set -e`) sur « column c.channel_id does not exist », sans bilan. La propriété est inchangée — « une card lisible par la lectrice, rattachée à un budget d'un track qu'elle ne lit PAS » (docs/SPEC-costs.md §3.1) : la jointure passe par un rattachement de la card (`card_placements`), et le cas existe si l'un d'eux est sur un track différent de celui du budget. Mesuré sur la base : **1** ligne, la condition `>= 1` tient. (2) **`verify-mail-inbound.sh` §3, §4** : le seed porte QUATRE comptes entrants, non trois — **une boîte système PAR ESPACE** (« Studio Lumen », `CRM-161` T2.b, a la sienne : `lumen@p2enjoy.test`, `owner_id` nul) ; l'index `mail_inbound_accounts_systeme_unique` est précisément `(workspace_id) where owner_id is null`. Le harnais comptait la TABLE ENTIÈRE : « trois comptes, dont une boîte système », « trois secrets déchiffrables », « après le rejeu du seed : 3 comptes », et prenait « la boîte système » par `limit 1`, sans ordre ni espace. La propriété devient : **l'espace du seed principal porte trois comptes dont une boîte système** (§13.8) ; **chaque espace porte exactement UNE boîte système** ; **tous les secrets seedés se déchiffrent** (autant de secrets déchiffrés que de comptes, quel que soit leur nombre) ; la relève datée se fait sur la boîte système de l'espace principal ; **le rejeu du seed ne perd ni ne duplique aucun compte** (le total avant est le total après), non plus un total figé. **Preuves** : chaque harnais rejoué sous verrou court ; les contrôles rouges sur la base saine (relevés) deviennent verts.

**Tranche A3 — `verify-recherche` (hors rejeu de la `0068`), `verify-modeles-emails-ecran`, `verify-sequences-ecran`** (causes MESURÉES sur la base saine, le 2026-12-01, en lecture seule). (1) **`verify-recherche.sh` — le seed rendu « intact »** : la fin du harnais compare cinq comptes à des TOTAUX figés (41 affaires dont une à la corbeille, 3 contacts, 5 commentaires, 4 messages) ; la base en porte 57 (dont une affaire de « Studio Lumen »), 13, 5, 19 — `CRM-161`, `CRM-130`, `CRM-156` et d'autres unités ont enrichi le seed. La propriété qu'il garde — « la recherche est une lecture, et les dégradations ne touchent que des définitions : ce harnais n'a RIEN écrit » — se constate par un instantané : les cinq comptes sont pris AVANT la première dégradation et comparés APRÈS, jamais à un total figé. (2) **« audi »** : le préfixe « audi » trouve TROIS affaires, non deux — « Audit de performance — portail Meunier », « Audit sécurité applicative » et « Couloirs — Orange Cyberdefense, audit » (seed de `CRM-130`). Le contrôle nomme les deux affaires qu'il garde et exige que tout autre résultat soit une affaire lue par la même personne : les deux titres d'origine sont trouvés, et le compte est au moins deux. (3) **Les index GIN** : `CRM-111` T2.4.5 (`0134`) a RETIRÉ `cards_recherche_idx` avec `cards.next_action` (`docs/SPEC-recherche.md` §5, note de révision ; la recherche des affaires lit `cards.search_tsv`, servi par `cards_search_tsv_idx`). Il reste QUATRE index d'expression de la `0068` (`contacts_`, `organizations_`, `card_comments_`, `mail_messages_recherche_idx`) plus `cards_search_tsv_idx` : les CINQ index GIN de la recherche sont nommés (avant : comptés par un motif de nom qui ne trouve plus que quatre). (4) **`verify-modeles-emails-ecran.sh`** : `MODELES_DU_SEED=2` — le seed porte TROIS modèles (« Relance sans réponse », « Prise de contact », « SIRET pour la facturation »). La propriété est « le seed est rendu intact, COMME À L'ENTRÉE » : le compte est pris à l'entrée du harnais et comparé à la sortie, non à une constante. (5) **`verify-modeles-emails-ecran.sh` et `verify-sequences-ecran.sh`** : `export PLAYWRIGHT_CHROMIUM_PATH=${PLAYWRIGHT_CHROMIUM_PATH:-/opt/pw-browsers/chromium}` impose le chemin du CloudWorker (`docs/CloudWorker.md` §2.1 ter) ; sur un autre hôte, `/opt/pw-browsers` n'existe pas et chaque scénario meurt à `browserType.launch`, AVANT la moindre assertion (leurs specs passent seules). La configuration de Playwright dit pourtant « variable absente : rien ne change » : le harnais n'exporte le chemin du CloudWorker que s'il y est (`-x`) et que la variable n'est pas déjà posée. **Preuves** : `verify-recherche` rejoué sous verrou court (les contrôles de comptes, de « audi » et d'index verts ; la part rejeu de la `0068` relève d'`INC-403`) ; les deux harnais d'écran rejoués, leurs scénarios d'interface LANCÉS ; chaque rouge relevé devient vert.

**Tranche A1 bis — `verify-notifications-surface`** (relevée par le rejeu de la tranche A1 sous verrou court, 2026-12-10 : 45 contrôles, 5 anomalies — toutes des dérives de PROPRIÉTÉ, aucune du produit). (1) **Le manuel** : « le manuel porte son chapitre, le PREMIER de l'unité » cherchait `## 8. Vos notifications` ; le chapitre s'appelle `## 5. Vos notifications : savoir qu'on vous a nommé` — la numérotation du manuel a bougé. La propriété est « le manuel porte le chapitre des notifications » : le motif est le TITRE (`. Vos notifications : savoir qu'on vous a nommé`), non son numéro. (2) **L'embarquement de l'affaire** : `webapp/src/lib/colonnes-notifications.ts` embarque désormais l'affaire par SES RATTACHEMENTS (`card_placements!card_placements_card_fk(… channels!card_placements_channel_fk(slug, name, tracks(slug, name)))`, `CRM-111`), non plus par `channels!cards_channel_id_workspace_id_fkey` — `cards.channel_id` n'existe plus. La propriété (« une affaire est embarquée avec son couloir et son track, par la clé étrangère composite, §24.1, M5 ») reste : le contrôle cherche les deux clés de rattachement. (3) **Le seed** : QUATRE notifications au total (deux mentions d'affaire, une mention d'organisation, un `mail_transfer`) ; les deux sites comptent les notifications des mentions d'AFFAIRE, comme les autres harnais de la famille (tranche A1). (4) **La dégradation « la discrétion sur un propos illisible (§24.3) »** : son motif `extrait: corps.length > 0 ? corps : null,` figure maintenant DEUX fois dans `notifications.ts` (le chemin de l'affaire et celui de l'organisation, `CRM-153`) — la substitution refusait (« motif absent ou ambigu », rendu par le harnais comme « n'a rien changé »). Le motif est rendu unique par la ligne qui suit dans le chemin de l'AFFAIRE (`nomOrganisation: null,`), propre à ce chemin. **Limite nommée** : la discrétion du chemin d'ORGANISATION n'a pas sa propre dégradation (hors de cette unité). **Preuves** : `verify-notifications-surface` rejoué sous verrou court, les cinq contrôles rouges devenus verts, la dégradation vue ROUGIR.

**Tranche A3, sixième point — la contre-épreuve « astreint »** (relevée au rejeu de la tranche A3 sous verrou court, 2026-12-10 : 52 contrôles dont UNE dérive de plus que les cinq spécifiés ; les sept autres échecs sont les dégradations refusées par `psql`, relevant d'`INC-403`). « et la lectrice trouve bien les cinq lignes qu'elle a le droit de lire » comptait `global_search('astreint')` à CINQ ; le seed en porte SIX — cinq affaires et un commentaire (« Astreinte week-end — Transports Béranger » s'y est ajoutée). La propriété de cette contre-épreuve est de n'être PAS muette (« sans elle, les trois refus seraient également verts sur une fonction muette ») : la lectrice trouve AU MOINS cinq lignes, dont un commentaire — non un total que le seed d'une autre unité change. Mesuré en lecture seule sous le jeton de la lectrice : `t`.

**Tranche A4 — `verify-harness` compte les scénarios IGNORÉS ATTENDUS, par leur nom** (relevée par la session de livraison, 2026-12-10). **Le constat** : « `npm run e2e:api` vert mais 1449 scénarios au lieu de 1450 » — le 1450e est ignoré PAR CONSTRUCTION : `e2e/api/pastilles-evaluation.spec.ts`, « P3 — contre le vrai modèle, quand il est joignable », appelle `test.skip(!disponible, …)` quand le serveur Ollama réel n'est pas joignable depuis la pile (`docs/SPEC-ia.md` §3). L'énumération (`--list`) le compte, l'exécution le range en « skipped » : `passés` vaut `énumérés − 1`, et le harnais juge `passés == énumérés`. **La propriété** : `passés + ignorés ATTENDUS = énumérés`, ET tout scénario ignoré HORS de la liste est un échec (« un scénario ignoré n'est pas vert », `docs/SPEC-ia.md` §8) — le harnais ne compte pas un total qui tolérerait n'importe quel ignoré. La liste des ignorés attendus est NOMMÉE (le fichier et le titre), par projet : `api` — le scénario P3 de `pastilles-evaluation.spec.ts` ; `ui` et `mail` — aucun. Elle ne devient un compte qu'au moment du jugement. **La réalisation** : une fonction partagée `scenarios_juger` (`scripts/lib/scenarios.sh`) lit le journal de l'exécution — le résumé « N passed », « K skipped » et les lignes des ignorés — et rend le verdict ; `verify-harness.sh` l'appelle pour les TROIS projets. **Preuves** : un test unitaire de la fonction sur des journaux (1449 passés + P3 ignoré : vert ; 1449 passés + un AUTRE ignoré : rouge ; 1448 passés + P3 ignoré : rouge ; 1450 passés, aucun ignoré : vert — le serveur réel joignable ; un résumé « 2 skipped » avec une seule ligne nommée : rouge), rouge avant la fonction ; la campagne de la session de livraison rejoue `verify-harness`. **Limite nommée** : la forme exacte de la ligne d'un ignoré dans le reporter de Playwright est celle de sa version épinglée — le test en fixe la lecture sur un journal RÉEL, relevé sous verrou court.

**Tranche A5 — les compteurs figés de `verify-mail-classement`** (relevée par la session `06`, confirmée au rejeu sous verrou court, 2026-12-10 : 60 contrôles dont DEUX échecs — « suite pgTAP verte mais 21 assertions au lieu de 20 » et « preuve mail verte mais 5 scénarios au lieu de 3 » ; les cinq dégradations de base, converties par `INC-403`, mordent et se rendent identiques). Le harnais jugeait « la suite est verte ET compte N » avec un N LITTÉRAL — pour s'assurer qu'une suite ne passe pas en silence sans ses assertions. La propriété est juste ; le littéral dérive, et `INC-125` l'a déjà dit (« aucun littéral » : `verify-harness.sh` énumère). **Le compte attendu se LIT là où il est déclaré** : pour une suite pgTAP, **son propre plan** (`select plan(N)` de `supabase/tests/<suite>.test.sql` — 21 pour la `0027`, 21 pour la `0044`, 19 pour la `0066`) ; pour une preuve Playwright, **les scénarios énumérés** par `playwright test --list <spec>` (la preuve mail `ingestion.spec.ts` en porte cinq : elle a grandi avec `CRM-140`, `CRM-069` et `INC-393`). Un résultat vert dont le compte n'est pas celui du plan ou de l'énumération reste un échec — c'est exactement ce que le littéral gardait. Les trois suites pgTAP, la preuve d'API, la preuve mail et la preuve d'interface du harnais sont ainsi jugées. **Preuves** : `verify-mail-classement` rejoué sous verrou court, les deux contrôles rouges devenus verts, les dégradations toujours vues.

### 3.35 Un harnais restaure la définition VIVANTE d'un objet, non le texte de sa migration d'origine — `INC-403`, décision 1161

*Écrit le 2026-12-01, avant le code, pendant le gel de livraison (documents seuls), sur la demande de la session de livraison (`c2`) ; issue d'`INC-400` (rejeux de `06`) et de ma mesure du 2026-12-01.* **Le constat** — MESURÉ. (1) Un rejeu de `verify-preferences-notifications.sh` TUÉ en cours (par un gel) a déclenché sa restauration de secours, qui rejoue la `0067` d'origine : la base est restée à la forme historique de TROIS objets que des migrations ultérieures avaient redéfinis — `set_notification_preference` (ex-`definir_preference_notification`) ne connaît plus `mail_transfer` (`0191` perdue), `app.notification_consentie` non plus (`0190` perdue), la politique `notifications_lecture` n'a plus la clause d'organisation (`0188` perdue) — lu en base, en lecture seule. (2) `06` a relevé le même mécanisme (relevé de la session `06`, à rejouer) : `verify-mail-classement` — le rejeu de la `0025` échoue (« c.channel_id does not exist »), celui de la `0070` aussi (« card_events_type_check violated by some row »), « RESTAURATION IMPOSSIBLE », et la base reste à des définitions historiques de classement (`verify-mail-inbox` rougit ensuite : `classify_message` sans `peut_voir_message`) ; `verify-recherche` — la `0068` rejouée échoue sur `next_action` (déplacée aux rattachements par la `0108`) et `recherche_globale` a été redéfinie par les `0109`, `0150`, `0168`, `0193`. (3) **Inventaire statique** (grossier : un rejeu se reconnaît à `psql`/`rejeu_renomme.py` sur la ligne ; à confirmer harnais par harnais) : **dix-huit harnais** rejouent au moins une migration ; **douze couples (harnais, migration)** portent des objets REDÉFINIS depuis ; parmi ces harnais, six finissent par `reconstruire_base_dev` (la base est rendue entière — `channels`, `droits-fins`, `identites`, `move-card`, `tracks`, `colonnes-protegees` : l'état intermédiaire seul est exposé), **quatre ne reconstruisent pas** et sont donc exposés d'après l'inventaire : `preferences-notifications` et `recherche` (mesurés ou relevés), `mail-classement` (relevé par `06`), `modeles-emails` (`app.mail_template_variables`, redéfinie par la `0057` — à CONFIRMER au rejeu). **La cause** : la dégradation ET la restauration partent du TEXTE d'une migration d'ORIGINE, non de la définition VIVANTE de l'objet — la forme historique remplace la forme courante, ou n'est plus rejouable.

**La règle.** Un harnais qui dégrade un objet de base (fonction, politique, déclencheur, droit) **capture sa définition vivante AVANT**, dégrade CETTE définition (le motif de substitution est cherché dans la définition vivante, et la substitution est vérifiée comme elle l'est déjà pour les fichiers), et **rend la capture** — jamais une migration d'origine. La restauration de secours (`trap … EXIT`) rend la même capture. **Le mécanisme** : `scripts/lib/restauration-vivante.sh` — `capturer_vivant <objet…>` écrit dans le répertoire de travail le SQL qui rend l'objet tel qu'il est (`pg_get_functiondef` pour une fonction, la définition rebâtie de `pg_policies` pour une politique, `pg_get_triggerdef` pour un déclencheur, les droits par `proacl`/`relacl`) ; `rendre_vivant` le rejoue ; `vivant_identique <objet…>` constate, par comparaison avec la capture, que rien n'a changé. **Le principe est celui d'`INC-400` pour les fichiers** : se restaurer contre la copie prise AVANT, jamais contre un état supposé.

**Deux couches, consignées (décision 1162)** : le lot 7 d'`INC-286` (session `3c`, migration `0217`, 55 fonctions dont les codes d'erreur français deviennent anglais) ajoute des harnais exposés à un rejeu du texte d'ORIGINE qui porte un ancien code — **Mesure CORRIGÉE par `3c` (décision 1165, après lecture de chaque harnais ; sa première recherche textuelle, trop large, annonçait onze) : **exposés à un rejeu DIRECT** — seulement `coherence-workflow` (0008, trois rejeux) et `colonnes-protegees` (0104, 0051, 0095, quatre rejeux), que `3c` convertit ; **déjà derrière `rejeu_renomme.py`** (l'étage « codes » les couvre sans autre changement) — `mentions-composeur`, `relances`, `sequences-ecran` ; **non exposés** — `commentaires` (runner complet), `corbeille` et `mail-resilience` (fichiers dégradés et pgTAP, aucun rejeu SQL), `mentions` et `plateforme` (définition VIVANTE lue au catalogue). Deux écarts de nature différente : **MÉCANIQUE** (un nom du lot 6, un code du lot 7) — une table de correspondance rend à la migration d'origine sa forme courante : `scripts/lib/rejeu_renomme.py`, étendu par `3c` d'un étage « codes » ; **SÉMANTIQUE** (la `0191` ajoute `mail_transfer` à la liste d'un refus, la `0190` à `app.notification_consentie`, la `0188` une clause à `notifications_lecture`) — aucune table ne le retrouve : seule la définition VIVANTE le rend. **Partage, une seule main par harnais** : la capture vivante (cette unité) couvre les quatre harnais où le rejeu d'origine rend une forme sémantiquement périmée ET où la base n'est pas reconstruite à la fin — `preferences-notifications`, `recherche`, `mail-classement`, `modeles-emails` ; l'étage « codes » de `3c` couvre les autres harnais de sa liste, dont l'écart est mécanique ou qui finissent par `reconstruire_base_dev`. Un harnais de la liste de `3c` dont l'écart se révèle sémantique passe à la capture vivante. **Piège nommé par `3c` (décision 1165)** : un harnais qui passe par `rejeu_renomme.py` doit garder ses MOTIFS de dégradation en texte HISTORIQUE (le filtre rend la forme courante APRÈS la substitution) ; un harnais converti à la capture vivante, au contraire, cherche ses motifs dans la définition COURANTE — les quatre harnais de cette unité vérifient le leur à la conversion, et le contrôle « motif absent ou ambigu » le refuse sinon. Le garde de sources commun, écrit avec la bibliothèque : tout harnais qui rejoue une migration le fait par `rejeu_renomme.py` OU par capture vivante, jamais en nu. **Corrections de mesure (décision 1171)** — relues au recalcul STRICT de l'inventaire (nom exact `schéma.objet`, au lieu du seul nom court) : (1) **deux objets prouvés, non trois** : `set_notification_preference` (la `0191` le redéfinit pour `mail_transfer`) et la politique `notifications_lecture` (la `0188` y ajoute la clause d'organisation) ont bien perdu leur forme vivante après le rejeu de la `0067` ; pour `app.notification_consentie`, AUCUNE migration ultérieure ne la redéfinit (`create or replace`) — mon relevé « ne connaît plus `mail_transfer` » ne prouve pas un défaut : je ne l'avais pas comparée à son état d'AVANT le rejeu. (2) **L'inventaire strict** : sur **23 rejeux** de migrations par les harnais, **onze couples (harnais, migration)** portent des objets redéfinis depuis — non douze ; `verify-modeles-emails` était un FAUX POSITIF (`0057` redéfinit le guichet `public.mail_template_variables()`, non `app.mail_template_variables()` de la `0055`) : les harnais exposés à une forme SÉMANTIQUEMENT périmée, sans reconstruction finale, sont **trois** — `preferences-notifications`, `recherche`, `mail-classement` (relevé de `06`, à rejouer). (3) La bibliothèque et ses preuves visent les objets PROUVÉS redéfinis (`set_notification_preference`, `notifications_lecture`), non `app.notification_consentie`. **Preuves, rouge d'abord** : (1) un test du mécanisme sur la base réelle : capturer une fonction que DEUX migrations ont définie, la dégrader, la rendre — la définition vivante est identique (comparée avant/après) ; l'ancienne méthode, la migration d'origine, la rend DIFFÉRENTE (rouge) ; (2) les quatre harnais convertis, rejoués sous verrou court : verts, et **la base inchangée après** — constatée par la comparaison des définitions vivantes (`pg_get_functiondef`, `pg_policies`) avant et après le harnais, y compris après un arrêt forcé (le `trap` de secours) ; (3) un garde de sources : aucun harnais ne restaure par `psql < migration d'origine` un objet que `grep` retrouve redéfini plus tard — une liste fermée, vérifiée contre `supabase/migrations/`. **Limites nommées** : l'inventaire est statique et grossier ; les six harnais qui reconstruisent finissent sains, mais leurs restaurations INTERMÉDIAIRES restent à la forme d'origine entre deux dégradations — non traitées ici ; un harnais interrompu avant sa capture ne peut rien rendre. **Rejeté** : rejouer la chaîne des migrations qui redéfinissent l'objet (elles portent bien plus que l'objet, et leur idempotence n'est pas prouvée) ; reconstruire la base après chaque dégradation (des minutes par dégradation) ; ne plus tuer un harnais (le gel de livraison, l'arrêt par le veilleur et la durée maximale le feront toujours). **Connecteur MCP : sans objet** (des harnais).

### 3.36 Une campagne n'est pas interrompue par la veille de la machine, et dit celle qu'elle n'a pas pu empêcher — `INC-404`, décision 1184

*Écrit le 2026-12-11, avant le code, sur la demande de la session de livraison (`c3`, décision 1183).* **Le constat** — MESURÉ par la session de livraison dans le journal du système : la machine de développement s'est mise en VEILLE deux fois (`suspend entry` le 2026-12-10 à 08:27, `suspend exit` à 18:14 ; puis 19:08 → 2026-12-11 00:22). Les fenêtres de la session `30` se sont « figées » (verrou tenu 10 h, puis 5 h 40) ; les bornes de durée — `timeout`, le `sleep` du veilleur de `campagne.sh ouvrir` — NE COMPTENT PAS le temps de veille (elles mesurent une horloge monotone, arrêtée pendant le suspend) ; au réveil, les services relancés font échouer la relève du seed (« Relève impossible ») et laissent la reconstruction inachevée (le témoin `RECONSTRUCTION INACHEVÉE depuis 19:05:34`). **Conséquence vécue** : ma propre file d'`INC-392` a tourné sur une base à moitié reconstruite, et ses verdicts d'interface étaient NULS ; la session `30` a diagnostiqué dix heures de « blocage » qui n'en étaient pas. **Rien dans une campagne ne dit qu'elle a traversé une veille** — et c'est la cause probable de certains rouges intermittents d'`INC-392`.

**La règle (1) — empêcher.** `campagne.sh ouvrir` enveloppe la commande de la campagne dans `systemd-inhibit --what=sleep --mode=block --who='p2enjoy-crm campagne' --why='<nom de la campagne>'` : la machine ne se met pas en veille tant que le verrou est tenu, et l'inhibiteur disparaît avec la commande. `CAMPAGNE_INHIBITION` (défaut `sleep`) nomme les types demandés ; vide, l'inhibition est désactivée, DITE. Sans `systemd-inhibit` (autre système), ou si le gestionnaire le refuse, la campagne court quand même — mais **le dit** : « veille NON empêchée (<raison>) », sur la sortie d'erreur et au `statut`. **La règle (2) — détecter ce qu'on n'a pas pu empêcher** (un suspend forcé, la fermeture du capot, l'arrêt par l'exploitant). Un guetteur de `ouvrir` lit l'horloge MURALE autour d'un `sleep <pas>` (15 s) : le `sleep` ne compte pas la veille, l'horloge murale si ; un écart de plus de 30 s au-delà du pas est une veille de cette durée. Il l'écrit (a) sur la sortie d'erreur de `ouvrir` — donc dans le journal de la campagne —, (b) au fichier `veilles` du dossier du verrou, que lit `statut`, (c) à `veilles.log` du répertoire de campagne, qui reste après la campagne ; et `ouvrir` conclut, à la fin, « la machine a traversé N veille(s), M s au total : le verdict de cette campagne est SUSPECT ». Le code rendu ne change pas (une veille ne rougit pas à elle seule). **`statut`** dit, pour un verrou vivant : `Veille : empêchée (systemd-inhibit, pid …)` ou `Veille : NON empêchée — <raison>`, et `Veilles détectées sous ce verrou : N (M s)` quand il y en a. **La borne `--duree-max`** reste en temps ÉVEILLÉ (le `sleep` du veilleur) : c'est dit ici, non changé — avec l'inhibition, elle redevient fiable ; sans, la veille détectée dit pourquoi elle a tardé.

**Limites nommées** : l'inhibiteur `sleep` ne retient PAS la fermeture du capot d'un portable (`handle-lid-switch`, que logind traite à part) ni l'arrêt forcé ; seules les campagnes ouvertes par `ouvrir` sont protégées (une commande lancée de front, hors verrou, ne l'est pas) ; un `statut` sans verrou vivant ne dit rien de la veille ; l'horloge murale peut sauter pour une autre raison qu'un suspend (une resynchronisation NTP) — le seuil de trente secondes les écarte, et le message dit « écart d'horloge, veille probable ». **Preuves, rouge d'abord** : (1) un test RÉEL — `ouvrir -- sleep` : `systemd-inhibit --list` porte l'inhibiteur `block` de la campagne pendant qu'elle court et ne le porte plus après ; `statut` pendant la campagne dit « empêchée » ; (2) sans `systemd-inhibit` dans le chemin, la campagne court et le dit ; (3) le détecteur, par une horloge murale INJECTABLE (`CAMPAGNE_HORLOGE`, une commande qui rend l'heure — un chemin déterministe de test, jamais utilisé en production) qui saute de 600 s : la veille est écrite aux trois endroits, `statut` la dit, la conclusion nomme le verdict SUSPECT ; pas de saut : rien n'est écrit ; (4) la fonction pure `campagne_ecart_veille`, aux bornes (écart juste sous le seuil, juste au-dessus) ; (5) `scripts/verify-campagne.sh` rejoue les preuves du verrou sans régression. **Connecteur MCP : sans objet** (un outil de développement).

## 4. Projets Playwright

### 4.1 Une seule configuration

`e2e/playwright.config.ts` reste l'unique configuration, et déclare les projets. Motif : les trois
projets partagent le fichier `.env` du dépôt comme source de vérité d'environnement, la même
convention de sortie et le même rapport. Trois configurations distinctes tripleraient cette
amorce sans rien isoler d'utile.

### 4.2 `webServer` : mesure et conséquence

Le projet `ui` a besoin de l'application **construite et servie** ; le projet `api` n'en a aucun
besoin — il parle directement à Kong.

**Mesuré** le 2026-08-04, avec `@playwright/test@1.62.1`, au moyen d'un serveur factice écrivant un
marqueur sur disque à son démarrage :

- `playwright test --project=api` → marqueur **présent** : le `webServer` est démarré ;
- `playwright test --project=ui` → marqueur présent ;
- sans filtre → marqueur présent.

Autrement dit, **Playwright démarre le `webServer` pour toute exécution, quel que soit le filtre de
projet**. Laisser la déclaration en l'état ferait donc reconstruire et servir la webapp à chaque
`npm run e2e:api`, pour rien.

Seconde mesure, qui écarte la solution la plus évidente : la configuration est **réévaluée dans
chaque processus worker**, où `process.argv` vaut exactement
`["…/node", "…/workerProcessEntry.js"]`. Le filtre `--project` n'y est **pas visible**. Une
configuration qui déduirait le besoin en lisant `process.argv` fonctionnerait dans le processus
principal et se tromperait dans les workers.

**Décision.** Le besoin est déclaré explicitement par la variable d'environnement `E2E_PROJETS`,
positionnée par le script npm qui lance l'exécution :

- valeur absente → tous les projets sont supposés demandés, donc `webServer` est déclaré. C'est le
  défaut sûr : une invocation directe de `playwright test` continue de fonctionner.
- valeur présente → liste de noms de projets séparés par des virgules. `webServer` n'est déclaré
  que si cette liste contient au moins un projet ayant besoin de l'application servie, c'est-à-dire
  `ui`.

La variable est un **contrat interne** entre `package.json` et la configuration ; elle n'est pas une
variable d'environnement du produit et n'a donc pas sa place dans `.env.example`.

### 4.3 Projet `api` — contrats d'API et refus d'autorisation

**Objet.** Exercer le backend **hors interface**, avec les jetons réels de chaque profil, comme
`CLAUDE.md` §10 l'exige de toute règle d'accès.

**Base d'URL.** Kong, lue depuis `.env` (`KONG_HTTP_PORT`), surchargeable par
`VITE_SUPABASE_URL`. Aucun navigateur n'est lancé : le projet n'utilise que le contexte de requête
de Playwright.

**Prérequis.** La pile de développement démarrée et le seed appliqué. À défaut, les scénarios
échouent avec un message qui nomme la commande manquante — ils ne sont jamais ignorés en silence.

**Fixtures.** Un module `e2e/api/jetons.ts` expose :

- `cleAnonyme` et `cleService`, lues depuis `.env` ;
- `jetonDe(adresse, motDePasse)`, qui obtient un jeton par la **véritable connexion**, jamais par
  fabrication locale. ~~`POST /auth/v1/token?grant_type=password`~~ : **depuis `CRM-092` T4**, c'est la
  connexion de la webapp — code PKCE sur la page du Keycloak de développement, puis ouverture par
  l'échangeur de session (`e2e/api/sso.ts`) — qui rend le **jeton interne**. La session serveur est
  aussitôt fermée : la preuve n'emploie que le jeton, valable 300 s au plus, gardé en mémoire du
  processus tant qu'il lui reste au moins une minute ;
- les trois comptes du seed (`docs/SPEC-seed.md` §2.3) et leur rôle.

**Comptes jetables — `CRM-092` T4.** Une preuve qui a besoin d'une personne de plus la crée dans le
Keycloak de DÉVELOPPEMENT, par son API d'administration (`e2e/api/keycloak-dev.ts`,
`scripts/lib/sso.sh`), inscrit son attente dans un espace, et laisse la vraie connexion en faire un
membre (`docs/SPEC-session-sso.md` §6). Elle retire ensuite le profil — qu'aucune cascade ne suit plus
— et le compte. Plus aucun compte GoTrue n'est créé par une preuve : `scripts/verify-auth.sh`, qui
éprouvait GoTrue lui-même, est retiré avec lui en T6 (décision 589).

**Les scripts de preuve** obtiennent leur jeton par `sso_jeton_interne` (`scripts/lib/sso.sh`), même
chemin, même fermeture immédiate de la session. Un script qui dure plus de cinq minutes redemande un
jeton ; il ne le prolonge pas.

C'est cette fixture que `CRM-014` reprendra pour ses douze scénarios : elle est le livrable
durable de ce projet.

**Scénarios livrés par `CRM-008`.** Ils décrivent l'état **réellement mesuré** du produit avant
`CRM-012`, où aucune politique RLS n'existe :

| # | Scénario | Attendu mesuré |
|---|---|---|
| A1 | Requête sans clé `apikey` | `401` à la passerelle |
| A2 | Fonction du schéma `app` appelée par l'API | `404`, code `PGRST202` — le schéma n'est pas exposé |
| A3 | Les tables du socle contiennent réellement des lignes, vu par la clé de service | `profiles` 3, `workspaces` 1, `workspace_members` 3 |
| A4 | Appelant **anonyme** sur ces mêmes tables | `200` et `[]` — preuve n° 11 de `docs/SPEC-permissions-rls.md` §7 |
| A5 | Jeton réel de chacun des **trois** profils seedés | `200` et `[]` |
| A6 | Écriture d'un workspace par un jeton réel | `403`, code PostgreSQL `42501` |

**A3 n'est pas décoratif : il est la condition de validité de A4 et A5.** « Zéro ligne » ne prouve
rien sur une table vide. Le scénario constate donc d'abord, avec la clé de service, que les lignes
existent, puis que personne ne les voit. Les tables `track_members` et `channel_members` sont
**exclues** de A4 et A5 pour cette raison exacte : le seed n'y pose aucune ligne, leur vide ne
démontre aucun refus.

**Ce que ces scénarios deviendront.** A5 et A6 décrivent un produit **sans politiques**. Le jour où
`CRM-012` les livrera, un membre du workspace devra voir son workspace, et A5 échouera. C'est
voulu : l'assertion fige la limite au lieu de la commenter, et son échec forcera à la réviser
plutôt qu'à la laisser survivre à sa cause. C'est la convention déjà retenue par `CRM-006` pour les
types (`docs/SPEC-types.md` §9). Le fichier le dit en toutes lettres, à l'endroit de l'assertion.

**Ce que ces scénarios ne couvrent pas.** Sur les douze preuves de refus, seule la n° 11 est
acquise ici. Les onze autres exigent des cards, des channels, des comptes mail, un second workspace
— rien de tout cela n'existe. `CRM-014` reste donc entière, et sa Definition of Done inchangée.

### 4.4 Projet `ui`

**`CRM-092` T5** : chaque spec se connecte par la fixture `connecterAvecLeLabs` (`e2e/ui/fixtures.ts`)
— l'écran `/connexion`, la vraie page du Keycloak de développement, le retour et l'échangeur. Les
cookies du realm sont oubliés avant chaque connexion : une session LeLabs vivante reconnecterait sinon
la personne PRÉCÉDENTE sans formulaire. Le `vite preview` relaie l'échangeur (`API_RELAIS_SESSION`) :
le cookie de session y est de même origine, comme en production.

Inchangé quant au fond : les 13 scénarios de `CRM-007`, contre le build de production servi par
`vite preview`. Deux changements de forme seulement — le projet est désormais nommé explicitement
sur la ligne de commande, et `E2E_PROJETS=ui` maintient la déclaration du `webServer`.

#### 4.4 bis Un navigateur fourni par l'environnement — `PLAYWRIGHT_CHROMIUM_PATH`, `CRM-041`

**Variable d'environnement facultative**, lue par `e2e/playwright.config.ts`. Elle porte le chemin
d'un exécutable Chromium à employer à la place de celui que Playwright résout lui-même.

| | |
|---|---|
| Rôle | chemin d'un Chromium fourni par l'image d'exécution |
| Format | chemin absolu vers un exécutable |
| Obligatoire | **non** |
| Exemple non sensible | `/opt/navigateurs/chromium` |

**Motif, mesuré.** Sur une image qui préinstalle ses navigateurs et interdit `playwright install`,
Playwright 1.62.1 réclame la révision qu'il épingle — « `Executable doesn't exist at
…/chromium_headless_shell-1234/…` » — et **tous** les scénarios `ui` échouent au lancement, y compris
ceux livrés par les unités précédentes. Aucune preuve d'interface n'est alors exécutable, quel que
soit l'état du code, et la Definition of Done de toute unité touchant l'écran devient inatteignable
pour une raison qui ne regarde pas le produit.

**Absente, rien ne change.** Playwright résout le navigateur comme il l'a toujours fait. Ce n'est
donc pas une dérogation permanente inscrite dans le dépôt, mais une porte que l'environnement
d'exécution ouvre lui-même.

**Ce que cette porte ne fait pas.** Elle ne désactive aucun contrôle, ne saute aucun scénario et ne
substitue aucune réponse. Une preuve obtenue par ce chemin exerce le **même** build, la **même** API
et les **mêmes** assertions ; seul le binaire du navigateur diffère.

**Ce qu'elle exige en retour.** La révision employée est **nommée dans le compte rendu de
livraison** et dans la Definition of Done de l'unité concernée. Une preuve qui n'a pas tourné sur le
binaire nominal reste une preuve, mais le lecteur doit pouvoir le savoir sans relire un historique de
terminal (`CLAUDE.md` §25).

### 4.5 Projet `mail`

**Non déclaré.** Voir §2 et §8.

### 4.6 Projet `api` — le fichier consolidé des douze preuves de refus (`CRM-014`)

`CRM-008` livre l'outillage ; `CRM-014` livre **les preuves elles-mêmes**, dans le projet `api` et
sans nouvelle configuration. Un fichier de plus, `e2e/api/preuves-refus.spec.ts`, rejoue les douze
scénarios de `docs/SPEC-permissions-rls.md` §7 dans leur ordre, avec les fixtures de
`e2e/api/jetons.ts` annoncées ici même au §4.3 comme le livrable durable de `CRM-008`.

**Ce que ce fichier ajoute par rapport aux quatorze autres.** Les preuves de refus y sont
aujourd'hui des corollaires dispersés : chaque unité prouve que *sa* table refuse *ce* profil.
Aucune ne dit combien des douze preuves sont exercées, ni lesquelles ne le sont pas. Le fichier
consolidé le dit, et **fige les absences** plutôt que de les taire. Le motif détaillé, le contrat
mesuré de chaque scénario et la convention de figeage sont dans `docs/SPEC-permissions-rls.md`
§7.1 à §7.3 — ils appartiennent à la spécification des autorisations, pas à celle du harnais.

**Aucun changement de configuration.** Ni projet, ni `webServer`, ni variable : `npm run e2e:api`
exécute ce fichier comme les autres. La commande reste celle du §9.

**Ce que `CRM-014` n'ajoutait pas à sa livraison.** Aucun scénario d'interface, aucune capture : la
règle restait prouvée en base et par l'API. Depuis `CRM-009`, des parcours connectés
complètent cette couche sans déplacer les preuves d'autorisation hors interface exigées par
`CLAUDE.md` §10.

## 5. `npm run e2e:report`

**Mesuré** : le rapporteur `html` de Playwright 1.62.1 produit un unique `index.html` autonome dans
le dossier indiqué ; `playwright show-report <dossier>` le sert sur `http://localhost:9323` et
**reste au premier plan** jusqu'à interruption — vérifié par un `curl` rendant `200` pendant qu'il
tourne.

Conséquences retenues :

- le rapporteur `html` est ajouté à côté de `list`, avec `open: 'never'` : une commande de test ne
  doit pas tenter d'ouvrir un navigateur, encore moins sur une machine sans affichage ;
- la sortie va dans `e2e/report/`, ignoré par git au même titre que `e2e/output/` — un rapport est
  une pièce de diagnostic, pas un livrable versionné ;
- `npm run e2e:report` sert le **dernier** rapport produit. Chaque exécution écrase le précédent :
  c'est le comportement de Playwright, il est documenté ici plutôt que contourné.

## 6. Vitest

Aucun changement. `npm run test:unit` est livré et prouvé par `CRM-007`. `CRM-008` se borne à le
faire figurer dans le tableau des commandes et à vérifier, dans son harnais, qu'un test
volontairement faux le fait bien échouer — ce que la Definition of Done exige de **chaque** famille
de tests, pas seulement des nouvelles.

### 6.1 Le journal d'une exécution rouge est conservé — INC-189, décision 594

Trente harnais lancent `npm run test:unit` ; les uns jettent sa sortie, les autres l'écrivent dans un
répertoire temporaire qu'ils effacent en sortant. Un rejeu rouge sous charge perdait donc sa cause.

Le rapporteur `webapp/vitest.rapporteur-echecs.ts`, déclaré à côté du rapporteur de la console dans
`webapp/vitest.config.ts`, écrit pour **toute exécution rouge** — un test en échec, une erreur hors
test — un journal `e2e/output/journaux-unitaires/unitaires-<horodatage>-<pid>.log` : commande,
répertoire, fuseau, puis chaque test en échec avec son fichier et ses erreurs. **Une exécution verte
n'écrit rien.** Les **30** journaux les plus récents sont gardés : les harnais rendent des exécutions
rouges attendues en dégradant le produit, qui ne doivent pas s'accumuler. Le répertoire n'est pas
versionné (`e2e/output/`).

Prouvé par `webapp/vitest.rapporteur-echecs.test.ts` et par le §9.5 de `scripts/verify-harness.sh` :
le test volontairement faux, lancé sortie jetée, doit laisser un journal qui le nomme.

## 7. Preuves attendues

`scripts/verify-harness.sh` rejoue, sur une pile de développement démarrée et seedée :

### 7.1 Précondition commune : une chaîne Node Linux prouvée

Avant toute création de fichier temporaire ou mutation de la base, le script lit `.nvmrc` et
valide le couple `node` / `npm` qui exécutera toutes les familles de tests. Un chemin sous
`/mnt/<lecteur>/` est un outil Windows et doit être refusé sous Linux, même si `command -v npm`
le trouve. La version majeure de Node doit correspondre à `.nvmrc` et npm doit être en version 11
ou ultérieure.

Si le `PATH` courant ne satisfait pas ce contrat, le script cherche une installation compatible
déjà présente dans `NVM_DIR`, puis dans l'emplacement NVM usuel du compte, et préfixe uniquement
son propre environnement. Il ne télécharge rien, ne modifie pas le shell parent et échoue avec
une consigne `nvm use` lorsqu'aucune version compatible n'existe. Le couple retenu et son chemin
sont affichés avant les preuves.

Ce contrôle est une condition de validité des dégradations volontaires : une commande rouge parce
que `npm` lui-même est inexécutable ne prouve pas qu'une assertion fausse, une politique
permissive ou un test Vitest faux ont été détectés. La preuve isolée refuse un chemin Windows
littéral, puis force des couples incompatibles, un arbre NVM jetable et l'absence d'outil. Le
rejeu depuis le shell WSL réel prouve en plus le remplacement effectif de `npm.exe`.

Cette précondition vaut pour **tout** `scripts/verify-*.sh` autonome qui invoque Node ou npm, pas
seulement pour le harnais global. Une preuve statique recense ces invocations hors commentaires et
refuse tout point d'entrée dont le chargement du résolveur et sa préparation n'arrivent pas avant
le premier appel. Le nombre de scripts peut évoluer ; la propriété « aucun contournement », non.

**Mesuré à la fermeture, le 2026-08-07.** Depuis le shell WSL qui ne présentait que le npm
Windows, le harnais sélectionne Node `v24.14.1` et npm `11.11.0` sous NVM avant tout répertoire
temporaire. `scripts/verify-node-toolchain.sh` rend **5 contrôles sans anomalie** : chemin Windows,
couple courant conservé, repli qui écarte Node 23 puis npm 10, absence refusée avec `nvm use`, et
les 22 harnais Node/npm protégés.

**Extension courante par `CRM-016`, le 2026-08-08.** Le nouveau
`scripts/verify-functions.sh` porte ce recensement à **23 harnais** ; le même contrôle statique
rend toujours 5/5 depuis le shell WSL réel.

### 7.2 Parcours du harnais

1. **`npm run test:sql`** est vert et son résumé unique annonce exactement le nombre de **fichiers** de `supabase/tests/` et
   la **somme des `select plan(N)`** que ces fichiers déclarent. **Les deux comptes sont DÉRIVÉS, jamais figés** (INC-125,
   décision 995 ; ils l'ont été à 23 et 1698 par la décision 279, puis révisés plus de cent fois, à la main, jusqu'à ce que
   personne ne les révise plus). Vérifier les seules assertions ne détecte pas nécessairement la disparition d'une suite
   entière : un fichier sauté ou un plan non tenu fait encore différer le compte exécuté du compte déclaré. Chaque suite
   déclare exactement un plan, sinon le harnais s'arrête. De même, les scénarios que `e2e:api`, `e2e:ui` et `e2e:mail` doivent
   rendre sont ceux que `playwright test --list` énumère (section 2 bis du harnais).
2. **`npm run e2e:api`** est vert, et couvre les six scénarios du §4.3.
3. **`npm run e2e:ui`** reste vert : le renommage du projet et la variable `E2E_PROJETS` n'ont rien
   cassé. Une écriture suivie d'une relecture API attend d'abord le signal de réussite que voit
   l'utilisateur — brouillon vidé et région live —, jamais la seule présence ambiguë du texte
   saisi. La sortie du lanceur, du webServer et des workers ne contient aucune ligne `Warning:` :
   lorsque Playwright force la couleur, sa configuration retire le `NO_COLOR` hérité avant tout
   sous-processus.
4. **`npm run test:unit`** reste vert.
5. **`npm run e2e:report`** sert réellement le dernier rapport : le processus est lancé, interrogé
   en HTTP, et le code `200` est constaté avant qu'il soit arrêté.
6. **`npm run e2e:api` ne démarre pas de serveur web**, mesuré et non supposé : aucun processus
   `vite preview` n'apparaît pendant son exécution, et `webapp/dist` n'est pas réécrit.
7. **Compilation** : `npm run typecheck` reste vert, les nouveaux fichiers `e2e/` étant couverts par
   `tsconfig.tools.json`.
8. **Non-complaisance**, éprouvée en dégradant réellement le monde, puis en le restaurant :
   - une **assertion volontairement fausse** insérée dans une suite pgTAP réelle fait échouer
     `npm run test:sql` ;
   - un **plan tronqué** — `finish()` retiré — le fait échouer aussi, ce qui prouve que l'exécuteur
     ne se contente pas du diagnostic de pgTAP ;
   - une **erreur SQL** le fait échouer ;
   - une **politique RLS permissive** réellement posée sur `workspaces` pour `anon` fait échouer
     `npm run e2e:api` : c'est la preuve que le projet `api` détecte une régression d'autorisation,
     et non qu'il constate une base vide ;
   - un **test unitaire volontairement faux** fait échouer `npm run test:unit` ;
   - une suite dont le plan est tenu ligne pour ligne mais dont les dernières assertions sont
     annulées par savepoint fait échouer `npm run test:sql` sur le diagnostic propre de pgTAP.
   Les mutations qui visent le plan pgTAP reconnaissent structurellement `select plan(N)` et ne
   figent jamais la valeur historique de `N` : augmenter une suite ne doit pas rendre la
   contre-épreuve inopérante.
9. **Restauration constatée** : la politique posée est retirée, l'absence de toute politique
   résiduelle est vérifiée en base, et les fichiers altérés sont identiques, octet à octet, à
   l'instantané pris **avant** la dégradation — constaté, pas supposé. La comparaison à `HEAD` est
   interdite : le harnais doit fonctionner dans un arbre portant une évolution légitime non encore
   committée et ne doit ni la déclarer résiduelle, ni la remplacer.

**Verdict de fermeture, base froide du 2026-08-07.** `scripts/verify-harness.sh` rend **28
contrôles sans anomalie** : 19 fichiers / 1405 assertions pgTAP, 410 scénarios API, 144 scénarios
UI Chromium avec console stricte, 16 scénarios mail, 525 tests Vitest, quatre compilations
TypeScript et rapport servi en HTTP 200. Les dégradations échouent pour leur cause propre ; le
dernier rejeu SQL et API confirme leur restauration.

**Rejeu de non-régression après `CRM-016`, base froide du 2026-08-08.** Le même harnais rend
toujours **28/28** avec 19 fichiers / 1405 assertions pgTAP, **416 scénarios API**, 144 scénarios
UI Chromium sans avertissement, 16 scénarios mail, **531 tests Vitest**, quatre compilations et le
rapport HTTP 200. Le scénario de déplacement connecté attend désormais la région live de succès
avant sa relecture API : sa position optimiste dans le board ne peut plus produire un faux rouge.

**Verdict froid après fermeture de `CRM-018`, le 2026-08-09.** Le harnais rend **28/28** avec **21
fichiers / 1553 assertions pgTAP** et **425 scénarios API**. Le delta de `CRM-018` comprend sa
suite dédiée (88 assertions, cinq scénarios), une preuve de suppression source et la fermeture
d'un oubli transverse : la preuve
anonyme exhaustive gagne `card_comments`, `card_events` et
`workflow_transition_required_fields` (six assertions, trois scénarios). Les **144** parcours UI
Chromium restent sans `console.warn`, `console.error` ni `pageerror`; **16** scénarios mail, **531**
tests Vitest, quatre compilations TypeScript et le rapport HTTP 200 complètent le verdict.

**Verdict froid après fermeture de `CRM-019`, le 2026-08-09.** Le harnais rend toujours **28/28**
avec **22 fichiers / 1612 assertions pgTAP**, **439 scénarios API**, **144 parcours UI Chromium**
sans `console.warn`, `console.error` ni `pageerror`, **16 scénarios mail**, **532 tests Vitest**,
quatre compilations et le rapport HTTP 200. La nouvelle unité apporte 59 assertions et 14
scénarios API ; son changement de timeline révise des parcours existants sans augmenter le compte
UI. Le harnais ciblé `verify-change-channel-workflow.sh` ajoute son verdict autonome **23/23**.

### 7.3 Une unité d'infrastructure : son harnais dédié tient lieu de test unitaire — INC-148, décision 992

`CLAUDE.md` §15 exige, pour toute unité du backlog, un test unitaire spécifique et un test E2E spécifique. **Arbitrage du
responsable (2026-11-25, décision 992)** : pour une **unité d'infrastructure** — un script de lancement, une pile Compose, un
gabarit d'e-mail, des types générés, un socle documentaire : une unité dont le contrat est le comportement de scripts ou de
services, non une logique de code testable à l'échelle d'une fonction —, **le harnais dédié qui l'éprouve réellement tient lieu
de test unitaire**. Écarté : rouvrir les quatorze unités pour y ajouter des tests de complaisance (INC-146, INC-147).
La règle est bornée, pour ne pas devenir une échappatoire :
- le harnais est **nommé** ci-dessous et dans la fiche de l'unité, et cite l'unité en `@verifies` ;
- il rend un verdict **chiffré** (« N contrôles, M anomalies ») et ne saute aucun contrôle sans le dire (INC-145) ;
- ses contrôles **mordent** : une dégradation réelle le fait rougir, puis la restauration est constatée ;
- une unité qui porte de la **logique applicative** — fonctions TypeScript, SQL ou Python — garde l'obligation d'un test
  unitaire, sans exception ; le E2E propre à l'unité reste dû comme partout.

Les quatorze unités relevées par INC-148, et le harnais qui tient lieu de test unitaire de chacune :

| Unité | Objet | Harnais dédié |
|---|---|---|
| `CRM-000` | socle documentaire | pas de code : preuve par le démarrage reproductible — `scripts/verify-stack.sh`, `scripts/verify-scripts.sh` |
| `CRM-001` | pile Supabase self-hosted | `scripts/verify-stack.sh` |
| `CRM-002` | scripts de lancement et environnement | `scripts/verify-scripts.sh` |
| `CRM-004` | chiffrement des secrets | `scripts/verify-vault.sh` |
| `CRM-006` | types TypeScript générés | `scripts/verify-types.sh` (plus `webapp/src/lib/database.types.test-d.ts`) |
| `CRM-008` | harnais de tests | `scripts/verify-harness.sh`, `scripts/verify-node-toolchain.sh` |
| `CRM-011` | authentification | `scripts/verify-session-sso.sh` (`CRM-092`) et `scripts/verify-authz.sh` (`CRM-010`) ; l'ancien `verify-auth.sh` n'existe plus |
| `CRM-015` | secret de build du registre npm | `scripts/verify-scripts.sh` |
| `CRM-016` | fonctions edge | `scripts/verify-functions.sh`, `scripts/verify-stack.sh` |
| `CRM-046` | seed de démonstration complet | `scripts/verify-seed-demo.sh` |
| `CRM-047` | manuel utilisateur du chunk 3 | `scripts/verify-manual.sh` |
| `CRM-050` | infrastructure mail de développement | `scripts/verify-mail-infra.sh` |
| `CRM-070` | précision d'arbitrage : l'invitation d'un membre | **plus un écart** : `webapp/src/lib/membres-espace.test.ts` et `webapp/src/app/IndexReglages.test.tsx` la citent désormais |
| `CRM-080` | sauvegardes chiffrées et restauration prouvée | `scripts/verify-sauvegardes.sh`, `scripts/verify-restauration.sh`, `scripts/verify-exploitation.sh` |

## 8. Ce qui est dû, et par qui

| Commande | Bloquée par | Ce qui manque exactement |
|---|---|---|
| `pytest mail-sync/tests` | ~~`CRM-051`~~ | **Livrée par `CRM-051`** : 40 cas verts, sans pile. La décision 277 l'excluait de `CRM-008` faute de sujet ; le sujet existe. |
| `npm run e2e:mail` | ~~`CRM-050`~~, `CRM-054` | **Livrée par `CRM-050`** : Stalwart, trois boîtes et ClamAV existent, et le projet les éprouve par le protocole. L'aller-retour d'email du produit reste dû par `CRM-054` et `CRM-058`. |

Les onze preuves de refus restantes de `docs/SPEC-permissions-rls.md` §7 restaient dues par
`CRM-014`, qui s'appuie sur les fixtures livrées ici. **Elles le sont désormais pour sept d'entre
elles** — n° 1 à 5, n° 10 et n° 11 — le fichier consolidé du §4.6 les rejouant toutes ; les cinq
autres portent sur des tables ou une fonction qui n'existent pas, et leur absence est **figée par
une assertion** au lieu d'être commentée (`docs/SPEC-permissions-rls.md` §7.3).

## 9. Commandes

| Commande | Effet | Prérequis |
|---|---|---|
| `npm run test:sql` | exécute les suites pgTAP de `supabase/tests/` | pile démarrée |
| `npm run test:unit` | Vitest, webapp | aucun |
| `npm run e2e:api` | Playwright, projet `api` — contrats et refus, hors interface | pile démarrée, seed appliqué |
| `npm run e2e:ui` | Playwright, projet `ui` — parcours et captures | pile démarrée |
| `npm run e2e:report` | sert le dernier rapport HTML | une exécution E2E préalable |
| `scripts/verify-node-toolchain.sh` | éprouve la sélection Linux de Node/npm dans quatre environnements isolés | aucun |
| `scripts/verify-harness.sh` | rejoue l'ensemble des preuves de l'unité | pile démarrée, seed appliqué ; Node Linux conforme à `.nvmrc`, résolu automatiquement parmi les installations NVM locales |

## 10. Limites connues

- **`pytest` n'est pas livré, et `e2e:mail` l'a été depuis par `CRM-050`** (§2, §8). Par décision
  277, pytest appartient à `CRM-051` et ne conditionne plus `CRM-008`.
- **Sur les douze preuves de refus, une seule était acquise à l'écriture de ce document** — la
  n° 11. `CRM-014` en acquiert **sept** (§4.6) ; les cinq autres n'ont toujours pas de sujet et
  leur absence est figée par une assertion.
- **La lecture du TAP est dupliquée** : l'exécuteur la porte, et trois `scripts/verify-*.sh`
  gardent la leur (§3.4). Unifier reviendrait à modifier les preuves de trois autres unités dans ce
  commit.
- **`E2E_PROJETS` doit rester cohérente avec `--project`.** Rien ne peut le vérifier depuis la
  configuration, puisque le filtre n'est pas visible des workers (§4.2). Une incohérence ne rend
  aucun résultat faux : elle démarre un serveur inutile, ou en omet un — auquel cas les scénarios
  `ui` échouent bruyamment sur une connexion refusée.
- **Les scripts npm positionnent la variable en syntaxe POSIX.** Le dépôt cible Linux et Docker
  (`README.md` §3) ; aucun support Windows natif n'est prétendu.
- **Un seul navigateur** pour le projet `ui` : Chromium, comme depuis `CRM-007`.
- **Le projet `api` ne couvre pas Realtime ni Storage.** Ce sont des contrats d'API, ils entreront
  dans le harnais avec les unités qui les emploient.
