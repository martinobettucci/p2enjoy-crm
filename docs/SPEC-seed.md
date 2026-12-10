# Spécification — Données de développement et de démonstration

Unités de backlog : `CRM-005` (socle), `CRM-046` (démonstration complète) et `CRM-018`
(copie utilisable du formulaire) — voir `docs/BACKLOG.md`.
Documents liés : `docs/DAT.md` §11, `docs/SCHEMA.md` §1, `docs/SPEC-permissions-rls.md` §2,
`docs/SPEC-auth.md` §3 et §4, `README.md` §5 et §8.

Ce document a été écrit **après mesure** du comportement réel de `supabase/gotrue:v2.189.0` et de
`postgrest/postgrest:v14.12`, les versions épinglées par `docker-compose.yml`. Chaque comportement
décrit ici est soit mesuré et consigné dans `docs/JOURNAL.md`, soit explicitement signalé comme non
mesuré. Aucun mécanisme n'est supposé d'après la documentation d'un service tiers.

---

## 1. Principe

Le seed est un **contrat maintenu**, pas un jeu de données de confort. Trois règles le gouvernent :

1. **Les données naissent des vrais mécanismes applicatifs.** Un compte est créé par l'API
   d'administration GoTrue, jamais par un `INSERT` dans `auth.users` ; un workspace est créé par
   l'API REST, jamais par `psql`. Une donnée fabriquée à côté du produit ne prouve rien du produit
   (`CLAUDE.md` §8, `docs/DAT.md` §11).
2. **Le seed converge, il ne duplique pas.** Il est rejouable sur une base déjà seedée sans
   erreur ni ligne en double, pour la même raison que les migrations le sont (`docs/JOURNAL.md`,
   décision 20).
3. **Le seed n'existe qu'en développement.** Il porte des mots de passe faibles et connus,
   publiés dans ce dépôt. Il refuse de s'appliquer à tout environnement dont le profil n'est pas
   `dev`.

Le seed **socle** de `CRM-005` couvre l'identité et le cloisonnement, seules tables livrées à ce
jour. Il grandit avec le produit : toute unité qui introduit une table, un statut, un flux ou une
règle métier étend le seed **dans le même changement** (`CLAUDE.md` §8). `CRM-046` porte le jeu de
démonstration complet, spécifié au **§9** : ce que le socle laisse vide, ce qui le comble, et ce qui
reste hors de portée.

## 2. Ce que le seed socle livre

### 2.1 Espace de travail

| Colonne | Valeur |
|---|---|
| `id` | `5eed0000-0000-4000-8000-000000000001` |
| `name` | `P2Enjoy SAS` |
| `slug` | `p2enjoy` |
| `inbound_domain` | `crm.p2enjoy.test` |
| `card_address_prefix` | `c-` — écrit explicitement depuis `CRM-123` (`docs/SPEC-cards.md` §3.6 point 11) : de nombreuses preuves supposent la forme `c-` ; un préfixe modifié et la régénération se démontrent dans l'E2E de la plateforme, qui rend l'espace tel qu'il l'a trouvé |
| `settings` | `{}` |

Un seul workspace, conformément à `CRM-005`. Le second workspace, nécessaire à la preuve de refus
n° 3 de `docs/SPEC-permissions-rls.md` §7 — « membre du workspace A lit une card du workspace B » —
n'est **pas** livré ici : voir §8.

### 2.2 Comptes et rôles

Les trois rôles de `docs/SPEC-permissions-rls.md` §2.1 sont représentés, un compte chacun :

| `id` | Email | Nom affiché | Rôle de workspace |
|---|---|---|---|
| `5eed0000-0000-4000-8000-000000000011` | `admin@p2enjoy.test` | Camille Aubert | `admin` |
| `5eed0000-0000-4000-8000-000000000012` | `bizdev@p2enjoy.test` | Driss Lemoine | `business_developer` |
| `5eed0000-0000-4000-8000-000000000013` | `viewer@p2enjoy.test` | Farida Nowak | `viewer` |

**Les droits fins sont posés depuis `CRM-012`**, l'unité qui les a rendus opposables. Contrat
détaillé au §2.11.

**Extension décidée par `CRM-022`.** Les trois profils portent un avatar SVG même origine :
`/avatars/camille-aubert.svg`, `/avatars/driss-lemoine.svg` et `/avatars/farida-nowak.svg`. Aucun
réseau tiers n'est nécessaire pour prouver le rendu des avatars.

**RÉVISÉ par `CRM-092` T4 (`docs/SPEC-session-sso.md` §11, décision 588).** Le seed ne crée plus aucun
compte : les trois comptes existent dans le **Keycloak de développement**, préchargé avec leur `sub`
égal à l'identifiant ci-dessus (`keycloak/realm-lelabs.json`). Le seed inscrit leurs **attentes**, puis
ouvre la session de chacun par la **vraie connexion** — page du realm, puis échangeur de session : ce
sont l'échangeur et `open_sso_session` qui créent profils et appartenances. Chaque personne pose
ensuite son nom et son avatar par la mise à jour de **son propre** profil, avec son propre jeton.
S'y ajoute une **attente démontrée** : `attendu@p2enjoy.test`, rôle `viewer`, que LeLabs n'a pas
vérifié — sa connexion est refusée et l'attente demeure. *Depuis `CRM-109` T3*, le seed **tente réellement** cette
connexion, par la page du realm puis l'échangeur : le refus `attente_verification` laisse sa **trace** sur l'attente
(`admission_refusals`, un refus), écrite par l'échangeur comme en production ; le rejeu retire la trace précédente avant
la tentative, si bien que le compte reste à un (`docs/SPEC-refus-admission.md` §6). `inconnu@p2enjoy.test`, attendu par personne,
ne laisse aucune trace. `exploitante@p2enjoy.test` (`5eed…0017`), porteuse du rôle de realm `admin`,
n'est **pas connectée par le seed** : elle démontre la règle du domaine (`docs/SPEC-session-sso.md`
§6.1 bis, décision 597) — admise à sa première connexion sans aucune attente, administratrice de tout
espace sans aucune ligne —, et les preuves qui la connectent retirent le profil que sa connexion crée,
le seed restant à trois profils.

### 2.3 Mot de passe de développement

Les trois comptes partagent le mot de passe **`SeedDev2026Local`** (16 caractères). **Depuis
`CRM-092` T4, c'est celui du Keycloak de DÉVELOPPEMENT** : le CRM ne connaît plus aucun mot de passe,
et le realm réel refuse ces comptes.

Sa **seule source** est `keycloak/realm-lelabs.json`, qui le pose aux comptes du realm :
`./runDev.sh` le lit là pour le rappeler au démarrage, et `scripts/verify-scripts.sh` vérifie qu'aucun
script de lancement ne le recopie et que tous les comptes du realm portent le même. `scripts/lib/sso.sh`
et `e2e/api/sso.ts` le reprennent comme valeur par défaut de la connexion des preuves.

Ce n'est pas un secret : il est publié ici, dans `README.md` et dans le realm lui-même. C'est
précisément ce qui le rend acceptable — il ne prétend pas protéger quoi que ce soit, et le §1
interdit au seed de s'appliquer ailleurs qu'en développement. `CLAUDE.md` §3 interdit de versionner
un secret **réel** ; un identifiant de démonstration destiné à une base jetable n'en est pas un, et
`README.md` §11 l'annonçait déjà.

~~Sa longueur satisfait `PASSWORD_MIN_LENGTH=12` (`docs/SPEC-auth.md` §4).~~ Sans objet depuis
`CRM-092` T4 : cette politique était celle de GoTrue, qui ne porte plus aucun compte du seed.

### 2.4 Domaine des adresses

Toutes les adresses du seed sont sous `p2enjoy.test`. Le TLD `.test` est réservé par la RFC 2606 :
il ne peut **pas** être enregistré ni routé. Un email envoyé par erreur à un compte du seed ne peut
donc atteindre personne de réel.

### 2.20 Un second tableau d'objectifs, ARCHIVÉ — ajouté par `CRM-083` tranche 2 h

**Ce qu'il ferme, et le manque est réel.** Depuis la tranche 2 h, la liste des tableaux porte une
case « Afficher les archivés » et une commande de reprise (`docs/SPEC-goals.md` §5.6). Le seed ne
posant **aucun** tableau archivé, cocher la case ne montrait rien : une fonctionnalité livrée serait
restée indémontrable sur le jeu de démonstration, ce que `CLAUDE.md` §8 refuse. C'est le motif exact
qui a fait poser une card **archivée** et une card **en corbeille** à la section 8 ter — un état du
cycle de vie que le seed ne porte pas est un état que personne ne peut regarder.

| Attribut | Valeur | Pourquoi celle-là |
|---|---|---|
| Nom | « Objectifs 2025 (clos) » | Un exercice précédent, la raison la plus ordinaire d'archiver un tableau |
| `position` | `2` | Il se range **après** le tableau vivant, et la reprise **conserve** cette position — une preuve peut donc le constater |
| `archived_at` | `2026-01-15T09:00:00Z`, **fixe** | Un horodatage tiré à l'exécution rendrait la ligne différente à chaque rejeu ; la colonne sert à masquer, jamais à ordonner |
| Blocs | **un**, « Clôturer l'exercice 2025 » | À zéro bloc, « Aucun objectif » et « 1 objectif » seraient indistinguables, et la ligne ne prouverait pas que le compte de blocs **lisibles** suit (§5.6.2, ligne i) |

**L'état est VÉRIFIÉ après écriture, pas supposé.** Un rejeu qui aurait rendu `archived_at` à nul —
par exemple parce qu'une preuve a désarchivé le tableau sans le remettre — laisserait le seed vert
et la case vide, sans que rien ne le dise. Le contrôle compte les tableaux archivés du workspace et
échoue s'il n'en trouve aucun.

**Les preuves d'interface le remettent archivé après CHAQUE scénario**, et non à la fin de la série :
mesuré, une remise en fin de série laissait le scénario suivant échouer sur un décor qu'il n'avait
pas cassé (`e2e/ui/objectifs.spec.ts`, tranche 2 h).

## 3. Mécanismes employés, et ce qui a été mesuré

### 3.1 Les comptes naissent de l'API d'administration GoTrue — REMPLACÉ par `CRM-092` T4

**Depuis `CRM-092` T4, ce paragraphe décrit un mécanisme retiré.** Les comptes existent dans le Keycloak
de développement ; profils et appartenances naissent de la vraie connexion, qui consomme les attentes
(§2.2, `docs/SPEC-session-sso.md` §6 et §11). Le texte ci-dessous est conservé pour l'histoire des
mesures, jusqu'au retrait de GoTrue (T6).

`POST /auth/v1/admin/users`, avec la clé de service. Trois faits mesurés :

- **L'API accepte un identifiant fourni par l'appelant.** Le champ `id` de la charge utile est
  honoré : le compte créé porte exactement l'UUID demandé. C'est ce qui rend les identifiants du
  §4 tenables sans lecture préalable.
- **Le profil est créé par le trigger de `CRM-003`**, alimenté par `user_metadata` : `full_name` et
  `locale` de la charge utile se retrouvent dans `public.profiles`. Le seed ne crée donc **aucun**
  profil lui-même — il serait faux qu'il le fasse, la table étant sous l'autorité du trigger.
- **`email_confirm: true`** rend le compte immédiatement utilisable : la connexion par mot de passe
  répond `200`. Sans lui, le compte attendrait la confirmation d'une adresse qui n'existe pas.

### 3.2 Le workspace et les appartenances naissent de l'API REST

`POST /rest/v1/workspaces` et `POST /rest/v1/workspace_members`, avec la clé de service.

Mesuré : la clé de service **écrit malgré le refus par défaut** de `CRM-003` — RLS activée, aucune
politique — parce que `service_role` contourne RLS par construction. La même requête avec la clé
anonyme est refusée (`HTTP 401`, `SQLSTATE 42501`), l'`INSERT` n'étant accordé qu'à
`authenticated` par la migration `0001`.

C'est le chemin le plus proche du produit **disponible aujourd'hui** : la véritable API REST, son
cache de schéma, ses contraintes. Il reste un chemin d'exploitation, et non le geste qu'un
administrateur posera depuis l'interface — celui-là exige les politiques de `CRM-012` et l'écran
correspondant, aucun des deux n'étant livré. La limite est nommée au §8 plutôt que masquée.

La contrainte `CHECK` sur `workspace_members.role` a été mesurée active à travers l'API : un rôle
hors des trois valeurs est refusé en `HTTP 400`, `SQLSTATE 23514`.

### 3.3 La convergence passe par l'upsert de PostgREST

Mesuré : l'en-tête `Prefer: resolution=merge-duplicates` produit un véritable upsert. Deux passages
consécutifs sur `workspace_members`, dont la clé primaire est composite, rendent `201` puis `200`,
et laissent **une seule ligne**.

### 3.4 Un compte déjà présent est mis à jour, pas recréé

Mesuré : recréer un compte dont l'adresse existe est refusé — `HTTP 422`, `error_code`
`email_exists`. Le seed teste donc la présence du compte avant de le créer.

**Mesure décisive pour la convergence** : `PUT /auth/v1/admin/users/{id}` met bien à jour le
compte, mais **le profil ne suit pas**. Le trigger de `CRM-003` est `AFTER INSERT` et porte
`on conflict (id) do nothing` : il ne se déclenche pas sur une mise à jour, et ne réécrirait pas un
profil existant même s'il se déclenchait. C'est le comportement voulu par la décision 22 — un profil
édité par son titulaire ne doit pas être écrasé — mais il signifie que le seed ne peut pas compter
sur les métadonnées pour converger un nom affiché.

Le seed converge donc `public.profiles` **explicitement**, par `PATCH /rest/v1/profiles`, mesuré
efficace avec la clé de service. Les deux voies restent des mécanismes réels du produit ; aucune ne
passe par `psql`.

### 3.5 L'API d'administration n'applique pas la politique de mot de passe — SANS OBJET depuis `CRM-092` T4

Mesuré, et contraire à `docs/SPEC-auth.md` §4, qui énonce la politique sans réserve :

| Chemin | Mot de passe | Résultat mesuré |
|---|---|---|
| `PUT /auth/v1/user` (chemin utilisateur) | 11 caractères | `422 weak_password`, « Password should be at least 12 characters. » |
| `POST /auth/v1/admin/users` (chemin d'administration) | 8 caractères | `200` — **compte créé**, et il se connecte réellement |

Le réglage est pourtant bien appliqué au conteneur : `GOTRUE_PASSWORD_MIN_LENGTH=12`. La politique
encadre donc ce que l'**utilisateur** choisit, pas ce que l'**opérateur** impose.

Cette contradiction est consignée dans `docs/INCONSISTENCY_REPORT.md`, **INC-018**, et n'est
**pas** résolue ici : la corriger relèverait de `CRM-011`, et le choix entre « documenter la
réserve » et « valider côté seed ou côté produit » appartient au responsable. Le seed s'y conforme
volontairement — ses mots de passe font 16 caractères — et le §7 exige que ce soit **prouvé**,
puisque l'API ne le garantit pas.

## 4. Identifiants stables

Tout identifiant du seed est **fixé dans le script**, jamais tiré au hasard. Les tests, les
captures et les futures spécifications peuvent donc y faire référence sans lecture préalable.

La convention est visible à l'œil nu : tout UUID du seed commence par **`5eed`**, ce qui rend une
ligne seedée reconnaissable immédiatement dans la base, dans un journal ou dans une capture.

```
5eed0000-0000-4000-8000-0000000000NN
└──┬─┘                 ┬          └┬┘
   │                   │           └── rang dans sa famille
   │                   └── variant RFC 4122, et version 4 en amont
   └── marqueur « seed »
```

| Famille | Plage |
|---|---|
| Espaces de travail | `…000000000001` et suivants |
| Comptes | `…000000000011` et suivants |
| Tracks | `…000000000021` et suivants (`CRM-020`) |
| Channels | `…000000000031` et suivants (`CRM-021`) |
| Nœuds du catalogue | `…000000000041` et suivants (`CRM-030`) |
| Workflows, étapes, champs | `…000000000051`, `…000000000061`, `…000000000081` et suivants (`CRM-031`, `CRM-035`) |
| Cards | `…0000000000c1` à `…0000000000ce` (`CRM-040`, étendue par `CRM-046`) |
| Commentaires | `…0000000000d1` et suivants (`CRM-043`) |

**Deux valeurs échappent à cette règle, et c'est le produit qui l'impose** : l'identifiant du
workflow **dérivé** et ceux de ses sept étapes sont tirés par `copy_workflow_to_track`. Le seed les
résout à l'exécution par la clé de nœud, jamais par une constante — voir §9.4.

Les identifiants restent des UUID valides : version `4`, variant `8`. Aucun outil ne les distingue
d'un identifiant produit par `gen_random_uuid()` autrement que par leur préfixe.

## 5. Gardes

| Garde | Motif |
|---|---|
| Profil `dev` exigé (`P2ENJOY_ENV_PROFILE`) | Le seed publie des mots de passe. L'appliquer ailleurs qu'en développement créerait des comptes réellement utilisables par quiconque a lu ce dépôt |
| Fichier d'environnement validé contre `.env.example` | Même contrat que les trois scripts de lancement (`CRM-002`) |
| Pile démarrée exigée | Le seed passe par l'API : sans elle, il ne peut qu'échouer, et doit le dire plutôt que réussir à moitié |

Le seed **ne détruit aucune donnée inconnue ni aucune copie utilisateur**. Il ne supprime aucun
compte, workspace ou membership. Une seule exception bornée existe depuis `CRM-018` : l'ancienne
copie de démonstration, identifiable sans ambiguïté comme l'unique dérivation seedée, peut être
reconstruite par la vraie RPC lorsqu'elle ne possède pas encore de formulaire. Avant ce geste, le
seed exige la composition source exacte, seulement les deux cards aux identifiants seedés et aucun
commentaire utilisateur ; sinon il s'arrête. Toute copie supplémentaire est conservée. Une
ambiguïté demande un reset ou une intervention explicite, jamais une suppression opportuniste.

## 6. Interface d'exécution

```bash
supabase/seed/apply-seed.sh          # applique le seed sur la pile de développement en cours
supabase/seed/apply-seed.sh --help
```

Le script lit `.env` à la racine, ou le fichier désigné par `P2ENJOY_ENV_FILE`, comme tous les
scripts du dépôt. `resetMe.sh` l'appelle après le redémarrage à froid, en lui transmettant le
fichier d'environnement qu'il a lui-même validé.

`npm run db:seed` reste annoncé par `README.md` §5 et `docs/DAT.md` §13 ; il n'aura d'objet qu'avec
le `package.json` de `CRM-007` (INC-008).

## 7. Preuves exigées

Exécutées **hors interface**, contre l'API réelle, par `scripts/verify-seed.sh` :

| # | Scénario | Attendu |
|---|---|---|
| 1 | Le workspace existe, avec l'identifiant, le nom, le slug et le domaine du §2.1 | Conforme |
| 2 | Les trois comptes du Keycloak de développement portent les `sub` **fixes** du §2.2 *(révisée par `CRM-092` T4)* | Conforme |
| 3 | Les trois profils existent, avec nom, langue et avatar attendus ; l'attente d'`attendu@` est en place, `inconnu@` n'a aucun profil *(révisée par `CRM-092` T4)* | Conforme |
| 4 | Les trois appartenances existent, avec les rôles attendus, et **aucune autre** | Conforme |
| 5 | Chacun des trois comptes **se connecte réellement** par LeLabs — page du realm, puis échangeur *(révisée par `CRM-092` T4)* | jeton interne émis |
| 6 | Le jeton obtenu porte le `sub` égal à l'identifiant fixe du compte | Conforme |
| 7 | ~~Le mot de passe du seed satisfait `PASSWORD_MIN_LENGTH`~~ — **retirée avec son objet** par `CRM-092` T4 : le CRM ne connaît plus de mot de passe | — |
| 8 | Le seed est **rejouable** : second passage sans erreur | Aucune ligne dupliquée, identifiants inchangés |
| 9 | Une dérive est **rattrapée** : nom de profil et rôle modifiés à la main, seed rejoué | Valeurs du contrat rétablies |
| 10 | Le refus par défaut tient toujours : anonyme sur les cinq tables du socle | `200` et zéro ligne |
| 11 | L'administratrice seedée lit exactement son équipe | 3 profils, 1 workspace, 3 memberships |
| 12 | Le seed **refuse** un profil d'environnement autre que `dev` | Sortie non nulle, aucune écriture |

Le harnais doit être **non complaisant** : sa sévérité est éprouvée en faussant réellement le seed
— nom et rôle modifiés, puis, depuis `CRM-092` T4, l'**appartenance retirée** : la connexion doit alors
être refusée, et le seed doit la rétablir par une attente que la vraie connexion consomme — et en
exigeant qu'il échoue, puis qu'il rétablisse l'état.

La preuve n° 11 a été retournée par `CRM-022` : le seed ne pose toujours aucune politique, mais la
migration consent désormais les identités d'une même équipe. Le harnais exige les volumes exacts,
pas seulement un statut `200`; le cloisonnement à un second workspace est prouvé séparément par
`e2e/api/identites.spec.ts`.

### 2.5 Tracks — ajoutés par `CRM-020`

Quatre tracks dans l'espace de travail, dont un **archivé**. Contrat détaillé et motifs :
`docs/SPEC-tracks.md` §8.

| id | slug | nom | couleur | icône | position | état |
|---|---|---|---|---|---|---|
| `…021` | `conseil-ia` | Conseil & IA | `brand` | `sparkles` | 1 | actif |
| `…022` | `studio-web` | Studio web | `success` | `layout-dashboard` | 2 | actif |
| `…023` | `formation` | Formation | `accent` | `graduation-cap` | 3 | actif |
| `…024` | `pipeline-2024` | Pipeline 2024 | `neutral` | `archive` | 4 | **archivé** |

Le quatrième existe pour que l'état « archivé » soit **démontrable** et non seulement documenté
(`CLAUDE.md` §8). Comme le workspace et les appartenances, ils sont créés par l'API REST avec la
clé de service, et l'écriture est convergente (`Prefer: resolution=merge-duplicates`).

### 2.6 Channels — ajoutés par `CRM-021`

Six channels répartis sur les trois tracks actifs, dont un **archivé**. Contrat détaillé et
motifs : `docs/SPEC-channels.md` §8.

| id | track | slug | nom | position | état |
|---|---|---|---|---|---|
| `…031` | `conseil-ia` | `prospection` | Prospection | 1 | actif |
| `…032` | `conseil-ia` | `grands-comptes` | Grands comptes | 2 | actif |
| `…033` | `conseil-ia` | `appels-offres` | Appels d'offres | 3 | **archivé** |
| `…034` | `studio-web` | `refonte` | Refonte de site | 1 | actif |
| `…035` | `studio-web` | `maintenance` | Maintenance | 2 | actif |
| `…036` | `formation` | `inter-entreprises` | Inter-entreprises | 1 | actif |

**Couleur — ajoutée par `CRM-116`** (décision 729). Chaque channel porte une couleur, et les cinq jetons sont
démontrés, dont le défaut : `prospection` **brand**, `grands-comptes` **success**, `appels-offres` (archivé)
**danger**, `refonte` **accent**, `maintenance` **neutral** — le défaut, laissé tel quel —, `inter-entreprises`
**success**. Écrite par le même upsert que les autres colonnes du channel.

Trois répartitions sont démontrées, et non une seule : deux channels actifs plus un archivé, deux
channels actifs, et **un seul** channel — une barre à un onglet est un cas d'affichage réel,
distinct de la barre vide. Le track archivé `pipeline-2024` n'en porte aucun : un track masqué n'a
pas à démontrer une barre d'onglets.

`workflow_id` est laissé **nul partout**. C'est l'état réel du produit jusqu'à `CRM-031` (INC-029),
et le seed ne fabrique pas une donnée que le modèle ne sait pas encore produire (`CLAUDE.md` §8).

### 2.7 Catalogue de nœuds — ajouté par `CRM-030`

Les sept nœuds du workflow de référence, plus un **archivé**. Contrat détaillé et motifs :
`docs/SPEC-workflow-engine.md` §2.9.

| id | clé | libellé | type | couleur | probabilité | seuil | position | état |
|---|---|---|---|---|---|---|---|---|
| `…041` | `prospection` | Prospection | `open` | `neutral` | 10 % | 14 j | 1 | actif |
| `…042` | `relance` | Relance | `open` | `accent` | 20 % | 7 j | 2 | actif |
| `…043` | `negociation` | Négociation | `open` | `brand` | 50 % | 10 j | 3 | actif |
| `…044` | `signature` | Signature | `open` | `brand` | 90 % | 7 j | 4 | actif |
| `…045` | `realisation` | Réalisation | `open` | `success` | 100 % | 30 j | 5 | actif |
| `…046` | `livre` | Livré | `won` | `success` | 100 % | — | 6 | actif |
| `…047` | `perdu` | Perdu | `lost` | `danger` | 0 % | — | 7 | actif |
| `…048` | `qualification` | Qualification | `open` | `neutral` | 5 % | 21 j | 8 | **archivé** |

Trois propriétés sont démontrées, et non une seule :

- **les trois types sont représentés**, `won` et `lost` compris — sans eux, l'analytique de
  conversion n'aurait aucune donnée de démonstration ;
- **les cinq jetons du design system sont exercés**, `danger` compris. Un jeton que rien ne porte
  n'est jamais mesuré : c'est la leçon du correctif de contraste de `CRM-020` ;
- **les deux nœuds terminaux n'ont aucun seuil de relance**, la valeur étant `NULL` et non `0` —
  une affaire livrée ou perdue n'est pas en retard, et la contrainte de la migration refuserait un
  zéro.

Le nœud archivé est hors des sept du contrat métier : sans lui, l'état archivé du catalogue serait
documenté sans être démontrable (`CLAUDE.md` §8), comme pour le track archivé de `CRM-020` et le
channel archivé de `CRM-021`.

**Ce que le seed rend désormais visible, et ce qu'il ne rend toujours pas visible.** Le message
affiché en fin d'exécution a été corrigé par `CRM-020`, `CRM-021` puis `CRM-030` : `tracks`,
`channels`, `workflow_nodes_catalog` et, depuis `CRM-031`, `workflows`, `workflow_steps` et
`workflow_transitions` portent des politiques : un membre du workspace y lit ses quatre tracks, ses
six channels, ses huit nœuds et son workflow, tandis que `profiles`, `workspaces` et
`workspace_members` restent en refus par défaut jusqu'à `CRM-012`. Annoncer un refus général serait
devenu faux.

### 2.11 Droits fins — ajoutés par `CRM-012`

Quatre lignes, choisies pour que **chacune des quatre situations** de la matrice du §2.2 de
`docs/SPEC-permissions-rls.md` soit exercée par une donnée réelle, et non seulement décrite.

| Table | Cible | Compte | `access` | Ce que cette ligne démontre |
|---|---|---|---|---|
| `track_members` | `conseil-ia` | `viewer@p2enjoy.test` | `none` | une restriction **ferme** un sous-arbre entier, ses channels compris |
| `channel_members` | `prospection` | `viewer@p2enjoy.test` | `member` | la règle la plus spécifique **rouvre** ce que la moins spécifique ferme, et en écriture |
| `channel_members` | `maintenance` | `bizdev@p2enjoy.test` | `viewer` | une restriction en **lecture seule** d'un compte qui écrit partout ailleurs |
| `track_members` | `conseil-ia` | `admin@p2enjoy.test` | `none` | un administrateur **n'est jamais restreint** : la ligne existe, elle est lisible, elle est sans effet |

La quatrième mérite son motif. Sans elle, « un administrateur n'est jamais restreint » resterait une
règle démontrée par la seule suite pgTAP, sur une ligne créée puis détruite. Avec elle, la
démonstration est **permanente** et opposable : n'importe qui peut se connecter avec le compte
administrateur et constater qu'un droit fin restrictif le laisse voir les quatre tracks.

**Ce que ces lignes changent aux écrans, et qui est voulu.** Le compte `viewer@p2enjoy.test` ne voit
plus que trois tracks sur quatre, et un seul des trois channels de `conseil-ia`. Ce n'est pas un
appauvrissement du seed : c'est la première fois qu'un compte du seed voit **autre chose** qu'un
autre, ce que `CLAUDE.md` §8 demande de couvrir — « les principaux profils », « les branches
alternatives ».

**Aucune ligne n'est posée sur un track ou un channel archivé.** Un droit fin sur un objet déjà
masqué ne démontrerait rien, les deux causes de refus se confondant.

### 2.8 Workflow par défaut — ajouté par `CRM-031`

Un workflow `global`, par défaut du workspace, ses sept étapes et ses dix transitions. Contrat
détaillé et motifs : `docs/SPEC-workflow-engine.md` §3.9.

| id | nom | portée | par défaut | étapes | transitions |
|---|---|---|---|---|---|
| `…051` | Cycle commercial standard | `global` | oui | 7 | 10 |

Les étapes portent les identifiants `…061` à `…067`, dans l'ordre du catalogue actif ; les
transitions, `…071` à `…07a`.

Quatre propriétés sont démontrées, et non une seule :

- **une étape initiale, et une seule** — la base garantit « au plus une » (§3.5), le seed fournit
  l'autre moitié de l'exigence, que la base ne peut pas imposer ;
- **trois surcharges, sur les trois colonnes surchargeables** — `negociation` raccourcit son seuil
  de relance à 5 jours **et relève sa probabilité à 65 %** (`CRM-066` tranche 2 c), `realisation`
  prend le libellé « Réalisation en cours ». Sans elles, la faculté de surcharger serait documentée
  sans être démontrable. La probabilité est déclarée **ici**, dans le contrat des étapes, et non
  posée par un `PATCH` ultérieur : la copie de la §2.9 la recopie et la version publiée la
  photographie, si bien qu'une écriture postérieure ferait diverger un seed appliqué à froid d'un
  seed rejoué (`docs/SPEC-analytique.md` §9) ;
- **cinq transitions exigent un commentaire**, celles qui mènent à « Perdu » — sans quoi
  `require_comment` ne serait jamais exercée. Ce choix est nommé au §3.9 et renversable ;
- **`Réalisation → Perdu` EST déclarée depuis la décision 259** (INC-003, close). Son absence était
  présentée ici comme une règle démontrée ; c'était un **cul-de-sac** recopié d'une énumération
  d'exemples. Le graphe compte donc **onze** transitions, et `scripts/verify-workflows.sh` vérifie
  désormais leur présence au lieu de figer une absence.

Le nœud archivé `qualification` reste **hors** du workflow : un vocabulaire retiré ne s'instancie
pas. À la livraison historique de `CRM-031`, `require_fields` restait vide partout : les champs et
la garde n'existaient pas encore. Depuis `CRM-018`, aucune colonne tableau ne subsiste ; la liaison
effective est posée après la création des champs au §2.13.

**Les six channels reçoivent ce workflow.** Ils étaient sans `workflow_id` depuis `CRM-021`, faute
de table `workflows` (INC-029). Le rattachement se fait en fin de section 6 du script, et non dans
la section des channels : à ce moment-là, le workflow n'existe pas encore, ses étapes instanciant
des nœuds du catalogue créé après eux.

### 2.9 Copie du workflow vers un track — ajoutée par `CRM-032`

Une copie du workflow par défaut, posée sur le track « Conseil & IA », sous le nom
« Cycle commercial — Conseil IA ». Contrat détaillé et motifs :
`docs/SPEC-workflow-engine.md` §4.10.

| source | track | nom | portée | par défaut | étapes | transitions |
|---|---|---|---|---|---|---|
| `…051` | `…021` | Cycle commercial — Conseil IA | `track` | **non** | 7 | 10 |

Deux points distinguent cette section de toutes les précédentes, et ils sont voulus.

**Elle n'écrit aucune ligne : elle appelle `copy_workflow_to_track`**, la véritable fonction du
produit, par le véritable appel RPC de l'API REST. `CLAUDE.md` §8 l'exige — une donnée de
démonstration naît du mécanisme réel. Ce qu'elle démontre d'un seul geste : la portée `track`, la
traçabilité d'origine, le forçage de `is_default` et le remappage des arêtes.

**Le jeton employé est celui de l'administrateur seedé, obtenu par la vraie route de connexion**, et
non la clé de service. La fonction exige `app.is_workspace_admin`, qui lit `auth.uid()` ; la clé de
service n'a pas de `sub`, et l'appel serait refusé par `workflow_not_found`. Ce n'est pas un
obstacle contourné, c'est la garde qui fonctionne : le seed la traverse comme un administrateur le
ferait.

**L'identifiant de la copie n'est PAS stable**, contrairement à toutes les autres lignes du seed
(§4). Il est frappé par la fonction. Le rendre stable supposerait un paramètre de plus sur
`copy_workflow_to_track`, ajouté pour le seul confort du seed — une API façonnée par ses tests. La
copie se retrouve donc par sa **source et son nom déclaré**, avec repli sur une dérivation unique
pour réparer une ancienne fixture renommée ou déplacée. Le track fait partie du contrat à
converger, jamais d'un filtre qui créerait un doublon. C'est le prix assumé de la règle « la donnée
de démonstration naît du mécanisme réel », nommé ici plutôt que découvert par le premier test qui
chercherait un `…052`.

**La convergence est vérifiée avant d'agir**, et non obtenue par un upsert : la fonction crée
toujours une ligne neuve, et rien n'interdit deux copies du même workflow sur le même track. Le
seed regarde si la copie existe et n'appelle la fonction que si elle manque. Un second passage ne
crée rien, ce que `scripts/verify-copie-workflow.sh` mesure.

**Un défaut de convergence, trouvé et corrigé par `CRM-033` — INC-041.** La recherche portait sur la
source **et** le track. Mesuré, reproductible : le `track_id` de la copie déplacé à la main, la
recherche ne la trouvait plus et le seed en créait une **seconde**. Le contrat en déclare une ; le
seed en laissait deux, sans erreur ni avertissement — idempotent sans être convergent, troisième
forme de la décision 57 et la première sur un seed. Trois corrections dans le même changement : la
copie est cherchée par sa **seule** dérivation, son track et son nom sont **ramenés** aux valeurs
déclarées, et aucune seconde copie n'est créée lorsqu'une dérivation unique existe.

**CRM-018 retire la suppression des copies surnuméraires** (décision 300). Une dérivation
supplémentaire peut avoir été créée depuis l'interface et ne porte aucun marqueur qui autoriserait
le seed à se l'approprier. Le seed choisit l'unique copie au nom déclaré ; à défaut, il accepte une
unique dérivation comme ancienne fixture déplacée. Plusieurs candidates exactes, ou plusieurs
dérivations sans candidate exacte, rendent l'état ambigu : le seed échoue en nommant les
identifiants et n'en supprime aucune.

**Une copie moderne ne passe pas sur ses seuls comptes** (décision 303). Une fois la candidate
seedée choisie, sa composition métier est comparée à celle de la source en faisant abstraction des
identifiants que la RPC remappe : étapes par nœud, transitions par couple de nœuds, champs par clé,
règles et exigences par ces mêmes clés durables. Toute différence fonctionnelle — même un simple
libellé modifié avec tous les champs toujours présents — arrête le seed avant qu'il n'écrive la
composition cible. Il ne maquille jamais une personnalisation en copie conforme et ne reconstruit
que l'ancienne fixture sans empreinte sous les cinq gardes de la décision 300.

**Ce que `CRM-033` change à l'ordre du seed.** `channels.workflow_id` devient `NOT NULL` : le
workflow par défaut doit donc naître **avant** les channels. Sa ligne est créée en section 3 bis —
elle ne dépend d'aucun nœud du catalogue, seules ses étapes en dépendent —, et le `PATCH` de
rattachement qui terminait la section 6 depuis `CRM-031` disparaît, les channels naissant rattachés.
`prospection` est ensuite rattaché à la copie de portée `track` en section 7, une fois celle-ci
créée : elle dérive du workflow global et ne peut donc pas le précéder. L'ordre des trois gestes de
cette section n'est pas indifférent — le channel est rendu au workflow global, ce qui **libère** la
copie, puis la copie est ramenée à son track, puis le channel la rejoint. Rattacher d'abord ferait
refuser la convergence par le trigger de `CRM-033` : le seed traverse la garde dans le bon ordre
plutôt que de la contourner.

**Conséquence sur les comptes des unités précédentes :** le workspace porte désormais **deux**
workflows, dont un seul `global` et un seul par défaut. Les contrôles qui comptaient « un workflow,
ni plus ni moins » ont été révisés dans le même changement — mécanisme de la décision 51, cinquième
occurrence.

### 2.10 Champs de formulaire et règles de visibilité — ajoutés par `CRM-035`

Sept champs sur le workflow par défaut, dont **un archivé**, et quinze règles de visibilité.
Contrat détaillé et motifs : `docs/SPEC-form-composer.md` §2.9.

| id | clé | libellé | type | position | état |
|---|---|---|---|---|---|
| `…081` | `budget` | Budget estimé | `money` | 1 | actif |
| `…082` | `source` | Origine du contact | `select` | 2 | actif |
| `…083` | `date-signature-prevue` | Date de signature prévue | `date` | 3 | actif |
| `…084` | `motif-perte` | Motif de la perte | `textarea` | 4 | actif |
| `…085` | `decideur-identifie` | Décideur identifié | `checkbox` | 5 | actif |
| `…086` | `lien-proposition` | Lien vers la proposition | `url` | 6 | actif |
| `…087` | `budget-previsionnel` | Budget prévisionnel | `number` | 7 | **archivé** le 2026-03-15 |
| `…088` | `contact-principal` | Contact principal | `contact` | 8 | actif |
| `…089` | `referent-technique` | Référent technique | `user` | 9 | actif |

**Les deux derniers arrivent avec la sous-tranche 4d de `CRM-060`** (`docs/SPEC-contacts.md` §13.6),
et non avec la tranche 3 qui a livré leur règle en base : le §9.6 avait écrit que « la donnée de
démonstration arrive avec l'écran qui la montre », les sélecteurs étant alors dus. Ils sont livrés,
et ces deux champs avec eux.

NEUF types distincts sont couverts, et ce n'est pas un hasard : `money` et `select` sont les deux
seuls dont la base **exige** des options (`docs/SPEC-form-composer.md` §2.4, décision 94) ;
`contact` et `user` sont les deux seuls que le validateur **résout** vers une autre table depuis la
migration `0047`. Sans eux dans le seed, ces quatre contraintes seraient documentées sans être
démontrables. *(Ce paragraphe annonçait « six types » pour sept champs couvrant sept types : écart
de commentaire, antérieur, corrigé ici — INC-159.)*

Le champ archivé démontre deux choses d'un seul geste : l'état « archivé » côté formulaire, comme un
track, un channel et un nœud archivés avant lui, **et** le fait qu'un champ archivé garde sa clé
réservée (décision 96). Il n'a **aucune règle** — l'archivage ne demande aucun ménage.

Les quinze règles couvrent les **trois** visibilités :

| Visibilité | Nombre | Où |
|---|---|---|
| `hidden` | 7 | `budget`, `date-signature-prevue`, `lien-proposition` et `motif-perte` en prospection ; `motif-perte` aussi en relance, négociation et signature |
| `required` | 6 | `source` en prospection ; `budget` en négociation et en signature ; `date-signature-prevue` et `decideur-identifie` en signature ; `motif-perte` en perdu |
| `visible` | 2 | `source` en relance, `lien-proposition` en négociation |

`visible` est écrit **explicitement** deux fois, bien qu'il soit la valeur par défaut. Sans cela, la
valeur `'visible'` de la colonne ne serait jamais exercée par aucune donnée, et rien ne
distinguerait « déclaré facultatif » de « non déclaré ».

**Et quarante et un couples champ × étape restent sans règle** — sept étapes fois HUIT champs
actifs, moins les quinze règles, qui portent toutes sur un champ actif. Vingt-sept jusqu'à la
sous-tranche 4d : les deux champs ajoutés sont actifs et ne reçoivent aucune règle, précisément pour
que la valeur par défaut les rende `visible` à toutes les étapes. C'est ce qui démontre la valeur par défaut du
§3.1 : une valeur par défaut qu'aucune donnée n'exerce n'est pas démontrée.

**`require_fields` restait vide sur les dix transitions** tant qu'aucune garde ne la lisait. Le
motif est éteint depuis `CRM-036`, qui a livré la sixième vérification de `move_card`. Depuis
`CRM-018`, la transition *signature → réalisation* porte une liaison vers `…086` —
`lien-proposition` — et non un élément de tableau. Voir §2.13.

**La copie de la section 2.9 reçoit le formulaire complet.** Depuis la décision 293,
`copy_workflow_to_track` remappe champs, règles et exigences ; la liaison source
`lien-proposition` possède donc une liaison dérivée vers un **autre** identifiant de champ. Le seed
exige une liaison de chaque côté et zéro référence croisée. Une ancienne copie seedée sans
formulaire est recréée par le vrai geste de copie, jamais maquillée par des insertions manuelles.

### 2.12 Cards — ajoutées par `CRM-040`

Douze cards suivent le workflow global et deux le workflow dérivé, soit **quatorze** cards sur cinq
channels. Les neuf fixtures initiales de `CRM-040` sont étendues par `CRM-046` et `CRM-018` ; le
détail courant vit dans `docs/SPEC-cards.md` §9 et au §9.3 ci-dessous.

- **Douze actives, une archivée, une en corbeille.** Les deux suppressions douces de
  `docs/SPEC-cards.md` §4 sont donc démontrées par des données réelles, non seulement décrites.
- **Une card sans responsable et sans montant**, pour que le caractère nullable d'`owner_id` et
  d'`amount` soit exercé.
- **Deux devises distinctes**, sans quoi le défaut de colonne `EUR` serait la seule valeur jamais
  observée.
- **`email_local_part` n'est jamais envoyé** par le seed : il est généré par le trigger de la
  migration 11. Il est donc **stable d'un rejeu à l'autre**, la branche de mise à jour d'un `upsert`
  ne touchant que les colonnes envoyées. Un contrôle de `scripts/verify-cards.sh` le constate.
- **Deux cards dans `prospection`**, toutes deux sur le workflow dérivé. Le seed ne repointe plus ce
  channel lorsqu'il suit déjà sa copie conforme ; c'est ce qui rend son rejeu compatible avec un
  channel peuplé. Leurs étapes et champs sont résolus à l'exécution, jamais écrits en dur.

Le seed démontre désormais les deux workflows, chaque étape globale, le formulaire dérivé et la
timeline. Les limites restantes sont nommées dans les unités fonctionnelles correspondantes, pas
maintenues ici comme une photographie historique dépassée.

### 2.13 Valeurs de formulaire — ajoutées par `CRM-036`

Vingt et une valeurs sur **onze cards** : quatorze valeurs initiales de `CRM-036`, quatre ajoutées
par `CRM-046` et trois portées par les champs remappés de la copie depuis `CRM-018`. Le tableau
ci-dessous conserve les quatorze valeurs initiales ; les sept extensions sont détaillées au §9.6.

| Card | Champ | Valeur | Ce qu'elle démontre |
|---|---|---|---|
| `…0c1` *Refonte du site vitrine*, relance | `source` | `"recommandation"` | un `select` dont la clé figure dans `options.choices` |
| `…0c1` | `budget` | `null` | **une ligne présente n'est pas une valeur renseignée** (§6.6) : la transition vers *négociation* est refusée |
| `…0c2` *Migration ERP Sogexia*, relance | `source` | `"salon"` | — |
| `…0c2` | `budget` | `45000` | le cas **symétrique** de `…0c1` : même étape, même transition, acceptée |
| `…0c3` *Audit sécurité applicative*, prospection | `source` | `"site"` | l'exigence de son étape courante, satisfaite |
| `…0c3` | `budget` | `90000` | un champ **`hidden` à l'étape courante portant une valeur** (§4, section repliée) |
| `…0c3` | `budget-previsionnel` | `72000` | une valeur portée par un champ **archivé** (§5) : elle survit, et n'exige rien |
| `…0c4` *Refonte intranet Ville de Lyon*, négociation | `budget` | `120000` | — |
| `…0c4` | `lien-proposition` | `"https://…"` | un `url` conforme |
| `…0c6` *Piste entrante à qualifier*, prospection | `source` | `"prospection"` | — |
| `…0c6` | `motif-perte` | `"…"` | le parcours **« Marquer perdu »** reste franchissable : l'étape *perdu* exige ce champ |
| `…0c7` *Formation Data & IA*, signature | `budget` | `78000` | — |
| `…0c7` | `date-signature-prevue` | `"2026-09-30"` | un `date` convertible |
| `…0c7` | `decideur-identifie` | `true` | un `checkbox` — et **`false` serait tout autant renseigné** (§6.6) |

Sept types sur quinze sont donc exercés par des données permanentes : `money`, `select`, `date`,
`textarea`, `checkbox`, `url`, `number`. Ce sont exactement ceux que `CRM-035` a déclarés ; en
ajouter d'autres exigerait de nouveaux champs, donc de rouvrir `CRM-035`. Les huit restants sont
éprouvés par la suite pgTAP sur des champs sondes, créés puis détruits.

**Une transition porte enfin une liaison de champ exigé.** *Signature → réalisation* (`…074`)
exige `lien-proposition`. C'est la seule donnée du seed qui exerce le **second membre** de l'union du
§3.5 de `docs/SPEC-form-composer.md` : la card `…0c7` satisfait les trois exigences de son étape
courante et reste bloquée par cette quatrième, portée par l'arête et non par l'étape.

La copie dérivée porte une liaison remappée vers son propre champ `lien-proposition`. Le seed relit
donc exactement une liaison globale et une dérivée, sans identifiant de champ partagé.

**Aucune valeur n'est posée sur la card archivée ni sur celle en corbeille.** Une card rangée ne se
déplace pas : y poser des valeurs n'exercerait rien que les onze autres n'exercent déjà.

### 2.14 Commentaires — ajoutés par `CRM-043`

Cinq commentaires sur **trois** cards, écrits par les **trois** comptes du seed. Contrat détaillé et
motifs : `docs/SPEC-cards.md` §13.11.

| Card | Auteur | État | Ce qu'il démontre |
|---|---|---|---|
| `…0c1` *Refonte du site vitrine* | Camille Aubert (`admin`) | vivant | le cas nominal |
| `…0c1` | Driss Lemoine (`business_developer`) | vivant | deux auteurs sur une même card, donc un **fil** |
| `…0c1` | Camille Aubert | **modifié** | `edited_at` renseigné : l'état « modifié » est démontré, non seulement décrit |
| `…0c4` *Refonte intranet Ville de Lyon* | Driss Lemoine | **retiré par la modération** | la pierre tombale : `deleted_at` renseigné et **corps vide**, dans un channel d'un autre track — **et l'audit** : `deleted_by` = Camille Aubert, différent d'`author_id` |
| `…0c5` *Support niveau 2* | Farida Nowak (`viewer`) | vivant | le **témoin** de la preuve de lecture : le `viewer` lit ce qu'il ne peut pas écrire |

Les identifiants suivent la convention du §4 : `5eed0000-0000-4000-8000-0000000000d1` à `…d5`.

**Deux écritures du seed ne passent pas par le chemin d'un utilisateur, et c'est dit :**

- la ligne de `…0c5` porte `author_id` = Farida Nowak, un `viewer` — que la politique d'insertion
  refuserait. Elle est posée par la **clé de service**, comme toutes les autres lignes du seed, et
  elle existe pour que la lecture autorisée d'un `viewer` soit distinguable d'une table vide
  (décision 50) ;
- l'état « modifié » et l'état « retiré » sont obtenus par un **second appel** `PATCH`, qui traverse
  les **vrais triggers** : `edited_at` et `deleted_at` sont donc posés par le produit, et le corps
  du commentaire supprimé est vidé par lui. Le seed ne fabrique aucune trace (`CLAUDE.md` §8) — il
  ne pourrait d'ailleurs pas : les deux colonnes sont posées par trigger, et une valeur envoyée y
  est ignorée.

**Le retrait de `…0d4` emploie le JETON RÉEL de l'administratrice, et c'est le seul appel de cette
section qui ne passe pas par la clé de service** (décision 376). Le motif est mesurable : la clé de
service ne porte aucune revendication `sub`, `auth.uid()` y est nul, et `deleted_by` reste donc nul
— la pierre tombale démontre alors la destruction du corps, jamais la **modération**. Le corps de
`…0d4`, « Note interne publiée par erreur sur la mauvaise affaire », écrit par Driss Lemoine, est le
cas de démonstration exact du §13.6 de `docs/SPEC-cards.md`, et le seul geste qui le produise est
celui qu'un modérateur ferait. `api_admin`, déjà employée par le §2.15 pour les déplacements, sert
ici aussi : sa définition remonte au-dessus de cette section plutôt que d'y être dupliquée.

**La convergence de cette section ne s'écrit PAS comme les autres, et le motif est structurel.**
Partout ailleurs le seed emploie `Prefer: resolution=merge-duplicates` : la ligne présente est
réécrite, ce qui **répare** une modification faite à la main. Ici, ce geste échouerait — le trigger
de `card_comments` refuse toute écriture sur une ligne supprimée (`comment_deleted`), et le rejeu du
seed tomberait en erreur sur la quatrième ligne. Il serait de surcroît faux dans son principe : un
commentaire est une **parole**, non un paramètre ; la réécrire à chaque rejeu effacerait ce qu'un
utilisateur aurait ajouté.

La section emploie donc :

- `Prefer: resolution=ignore-duplicates` pour les cinq insertions — la ligne absente est créée, la
  ligne présente est laissée telle quelle ;
- deux mises à jour **conditionnées par une relecture** : l'état « modifié » n'est posé que si
  `edited_at` est nul, l'état « supprimé » que si `deleted_at` l'est. Un second rejeu ne réécrit
  rien et ne déclenche aucun refus.

La convergence est donc celle de la **présence et de l'état**, non celle du contenu. Elle est
vérifiée en rejouant le seed, et `scripts/verify-commentaires.sh` la contrôle.

### 2.15 Événements de timeline — ajoutés par `CRM-044`

**Le seed n'écrit aucun événement, et il ne le peut pas.** `card_events` n'accorde le privilège
`INSERT` à personne — pas même à `service_role`, MESURÉ (`docs/SPEC-cards.md` §14.7). C'est la
première section du seed dont le contenu est **entièrement dérivé** de ses autres actes : chaque
ligne du fil est le produit d'un trigger déclenché par une écriture réelle.

| Origine | Événements produits | Ce que ça démontre |
|---|---|---|
| §2.12, les 9 cards insérées | 9 × `created`, `actor_id` **nul** | la naissance d'une affaire, et l'attribution à un **service** |
| §2.13, les 14 valeurs de formulaire | 14 × `field_changed`, `payload` **sans clé `from`** | la valeur qui naît, distinguée de la valeur qui change |
| Un aller-retour d'étape sur `…0c4` | 2 × `moved` | la transition, dans les deux sens, par la **vraie** RPC `move_card` |
| Un aller-retour de responsable sur `…0c1` | 2 × `assigned` | l'attribution, par un **vrai** `PATCH` |
| Un aller-retour de channel sur `…0c5` — §2.16 | 2 × `channel_changed` | le changement de dossier **et de workflow**, par la vraie RPC `move_card_to_channel` |

**Les deux allers-retours laissent l'état du seed rigoureusement identique.** La card `…0c4`
repart de l'étape de négociation où elle était, la card `…0c1` retrouve Driss Lemoine comme
responsable : aucune assertion des unités précédentes ne bouge, seule l'**histoire** s'allonge.
Deux effets ne sont pas rendus à l'identique, et ils sont nommés : `entered_step_at` et `position`
de `…0c4`, que `move_card` maintient (`docs/SPEC-cards.md` §2.9).

**Convergence : la même écriture que le §2.14, pour une raison voisine.** Un événement ne peut être
ni réécrit ni supprimé ; un rejeu qui referait les allers-retours allongerait le fil de quatre
lignes à chaque exécution. Les deux gestes sont donc **conditionnés par une relecture** : ils ne
sont exécutés que si la card ne porte encore **aucun** événement du type visé — `moved` pour
`…0c4`, `assigned` pour `…0c1`. La lecture passe par la clé de service, qui a le droit de **lire**
la table sans avoir celui d'y écrire.

**Le compte est passé de 27 à 29 avec `CRM-045`**, et il ne vaut qu'au sortir du seed. Une timeline enregistre tout, y compris ce que
les preuves du dépôt font ensuite à la même pile. Seule la naissance d'une card est idempotente :
les suites assèrent neuf `created` exactement, et des bornes inférieures pour le reste
(`docs/JOURNAL.md` décision 210).

**Aucune des cinq autres familles n'est démontrée par le seed** : `archived`, `unarchived`,
`trashed` et `restored` supposeraient d'archiver puis de désarchiver une card du seed, ce qui
toucherait `archived_at` et `deleted_at` — deux colonnes dont l'état est asserté par `CRM-040`. Les
quatre types sont exercés par `e2e/api/timeline.spec.ts` avec les jetons réels, sur une card créée
et détruite par la preuve elle-même.

### 2.16 Aller-retour entre channels — ajouté par `CRM-045`

**Le seed ne peut pas écrire un `channel_changed`**, pour la raison exacte du §2.15 : aucun rôle ne
détient l'`INSERT` sur `card_events`. L'événement ne naît que d'un déplacement réel.

Le seed exécute donc **un aller-retour**, avec le **jeton de l'administratrice** et par la vraie RPC
`public.move_card_to_channel` :

| Geste | Card | De | Vers | Étape fournie |
|---|---|---|---|---|
| aller | `…0c5` « Support niveau 2 — Atelier Meunier » | `maintenance` (workflow global) | `prospection` (**copie de portée track**) | `Prospection` du graphe cible |
| retour | la même | `prospection` | `maintenance` | `Prospection` du graphe d'origine |

**Ce que cet aller-retour démontre, et qu'aucun autre geste du seed ne démontrait :** une card qui
suit réellement un **workflow dérivé**, le temps du transit. La copie de `CRM-032` était jusqu'ici
prouvée par ses étapes et ses transitions, jamais par une card les empruntant — conséquence
d'INC-046, nommée au §9.1 de `docs/SPEC-cards.md`. Elle l'est désormais, sans qu'aucune card ne
demeure dans `prospection` : le channel repointé par les sections 4 et 7 reste vide au repos, et le
rejeu du seed reste possible.

**Pourquoi `…0c5` et pas une autre.** MESURÉ : elle est l'une des trois cards du seed qui ne portent
**aucune** réponse de formulaire. Le changement de workflow n'a donc rien à détruire,
`discard_field_values` reste à `false`, et le seed ne démontre pas la destruction — il ne le peut
pas sans cesser d'être convergent, une réponse détruite ne renaissant pas au retour. La destruction
est prouvée par `e2e/api/move-card-to-channel.spec.ts`, sur une card qu'elle crée et qu'elle détruit.

**Convergence.** Les deux gestes sont **conditionnés par une relecture**, comme ceux du §2.15 : ils
ne sont exécutés que si la card est là où le seed l'attend. Le retour rend la card à son channel, à
son workflow et à son étape de départ ; sa `position` est recalculée deux fois et retombe sur `1`,
`…0c5` étant seule dans sa colonne. Aucune assertion des unités précédentes ne bouge — seule
l'histoire s'allonge, de deux lignes.

### 2.17 Comptes entrants IMAP — ajoutés par `CRM-052`

Trois comptes, un par boîte de développement de `docs/SPEC-mail-subsystem.md` §11.4 :

| `label` | `owner_id` | `imap_username` | Nature |
|---|---|---|---|
| Boîte système du workspace | `NULL` | `systeme@crm.p2enjoy.test` | catch-all du domaine des cards |
| Boîte de Camille Aubert | Camille | `admin@p2enjoy.test` | personnelle |
| Boîte de Driss Lemoine | Driss | `bizdev@p2enjoy.test` | personnelle |

**Farida Nowak n'en a pas**, et c'est délibéré : un `viewer` lit, il ne correspond pas. Son
absence est **utile aux preuves** — elle donne un membre sans boîte, donc une lecture vide qui
n'est pas un refus.

**Posés par le VÉRITABLE chemin d'écriture.** Le seed appelle
`/rest/v1/rpc/upsert_mail_inbound_account` avec le jeton réel de l'administratrice, jamais un
`INSERT` direct : c'est la seule voie qui met le mot de passe dans Vault, et le seed ne doit pas
démontrer un état que le produit ne sait pas atteindre (`CLAUDE.md` §8). L'écriture directe est
d'ailleurs refusée à `authenticated`, ce que la suite pgTAP mesure.

**Convergence par état, comme le §2.14.** La fonction est elle-même un `upsert` : un rejeu met à
jour la ligne existante sans la dupliquer, et **ne réécrit pas le secret** lorsqu'aucun mot de
passe n'est transmis. Le seed transmet le mot de passe commun des boîtes de développement à chaque
exécution — il n'a rien à protéger — mais le contrat « ne pas remplacer » est éprouvé par pgTAP.

Les trois comptes visent `stalwart:143` en `none`. Le motif est mesuré et écrit au §13.6 du
sous-système : le certificat local est auto-signé, et le produit refuse à raison de lui faire
confiance. `starttls` n'est donc prouvable qu'en **refus** sur cette pile.

Leur `status` naît `pending`, et le seed ne le force jamais : un état `ok` sans connexion réelle serait exactement la
trace fabriquée que `CLAUDE.md` §8 proscrit.

**Révisé par INC-360 : la relève réelle rend les boîtes `ok`.** Depuis la migration `0170` (`CRM-135`,
`docs/SPEC-mail-subsystem.md` §24.3 et §24.6), une relève réussie pose `status = 'ok'`. Le seed relève lui-même la boîte
système (§2.19) et celle de Camille (§45), et la veille de `mail-sync` relève les trois boîtes à la minute, celle de
Driss comprise. Sur une base remise à zéro, les trois sont donc « Connectée » au plus tard au premier tour de veille, et
aucune ne reste « Non testée ». Cet `ok` est écrit par la relève, pas par le seed. Une preuve qui doit montrer « Non
testée » pose l'état le temps de sa vérification, puis rend l'état qu'elle a lu
(`e2e/manuel/11-boites-identites.spec.ts`).

### 2.18 Identités sortantes SMTP — ajoutées par `CRM-053`

Trois identités, et la deuxième est **le cas d'usage que le §2.2 du sous-système promettait depuis le
socle documentaire** :

| `label` | `owner_id` | `from_address` | Par défaut |
|---|---|---|---|
| Identité de service | `NULL` | `systeme@crm.p2enjoy.test` | oui |
| Envoi de Driss Lemoine | Driss | `contact@p2enjoy.test` | oui |
| Envoi de Camille Aubert | Camille | `admin@p2enjoy.test` | oui |

**Driss reçoit sur `bizdev@p2enjoy.test` et expédie depuis `contact@p2enjoy.test`.** Entrant et
sortant divergent : le seed le **démontre** au lieu de le décrire, et c'est précisément ce que la
Definition of Done de `CRM-053` réclame.

**Camille a son identité depuis la décision 805** (INC-335). L'identité de service ne s'emprunte plus, même par une
administratrice, et l'envoi de démonstration du compte administrateur part donc de la sienne. Elle expédie depuis sa
boîte entrante, `admin@p2enjoy.test`, seule adresse de son principal. Ses réglages montrent trois identités, trois
propriétaires, trois défauts : le cas même d'INC-335. Le cas de lecture vide qui n'est pas un refus reste celui de
Farida (`docs/SPEC-mail-subsystem.md` §22.11).

Posées par le véritable chemin d'écriture, comme au §2.17, avec la même convergence : un rejeu met
à jour sans dupliquer et ne réécrit pas le secret lorsqu'aucun mot de passe n'est transmis. Leur
`status` reste `pending` : aucune connexion n'est ouverte par le seed.

### 2.19 Quatre messages réellement reçus — ajoutés par `CRM-057`, complétés par `CRM-081` puis par `CRM-060`

L'inbox globale ne se démontre pas sur un écran vide, et CLAUDE.md §8 interdit d'y suppléer par une
trace fabriquée : « un e-mail de démonstration doit être envoyé par le véritable mécanisme d'envoi
local ». Le seed **soumet donc réellement quatre messages** en SMTP authentifié sur le Stalwart de
`CRM-050`, puis **déclenche une relève réelle** du service `mail-sync`.

| Objet | Destinataire | État obtenu | Ce qu'il démontre |
|---|---|---|---|
| Demande de devis — refonte | l'adresse de la card « Refonte du site vitrine » | **classé**, règle 1 | La double visibilité : dans la card **et** dans l'inbox |
| Candidature spontanée | `systeme@crm.p2enjoy.test` seul | **non classé** | Le panneau « Non classés », et le classement à la main |
| Re: Demande de devis — refonte | la même adresse de card, **en réponse au premier** | **classé**, règle 1 | Le GROUPEMENT en fils : deux messages, une seule ligne (`CRM-081` tranche 2 f) |
| Point d'avancement — migration ERP | `systeme@crm.p2enjoy.test` seul, **expédié par Léo Marchand** | **non classé ET suggéré**, règle 3 | La SUGGESTION de classement à l'écran (`CRM-060` sous-tranche 2 bis, `docs/SPEC-contacts.md` §8.8) |

**Les trois premiers partent d'une boîte du PRODUIT, et la mesure l'imposait.** Soumettre depuis un
domaine que le serveur n'héberge pas — `solene.ferrand@client.test` — est refusé net par Stalwart :
`501 5.5.4 You are not allowed to send from this address.` Un principal n'expédie que depuis ses
propres adresses. Le correspondant de ces trois messages est donc **Driss**
(`bizdev@p2enjoy.test`). La même mesure a révélé que l'identité sortante du §2.18, qui expédie
depuis `contact@p2enjoy.test`, est **inapplicable telle quelle** sur ce serveur : INC-087.

**LE QUATRIÈME PART D'UN VRAI CORRESPONDANT, ET C'EST LA RÈGLE 3 QUI L'EXIGE** — `CRM-060`
sous-tranche 2 bis. La règle 3 ne se déclenche que si l'expéditeur est reconnu comme **contact** du
workspace, à son adresse ; celle de Léo Marchand est `leo.marchand@sogexia.example`
(`docs/SPEC-contacts.md` §5), et aucune boîte ne la portait. La conclusion « aucun correspondant
extérieur n'existe sur cette pile » n'était donc pas une fatalité : **il en manquait un**, et
`docs/SPEC-mail-subsystem.md` §11.4 le provisionne désormais — un troisième domaine
`sogexia.example`, sous le TLD `.example` réservé par la RFC 2606, et une boîte pour lui. Le
message reste soumis par le **véritable chemin authentifié** : rien n'est forgé, et le `From` ne
ment pas.

**MESURÉ le 2026-08-20**, après soumission et relève réelles : `classification = unclassified`,
`card_id` nul, `suggested_card_id = 5eed0000-0000-4000-8000-0000000000c2` — l'affaire « Migration
ERP Sogexia », seule affaire active de Léo, exactement ce que la garde du §11 promet. Le seed
**vérifie** cette suggestion plutôt que de la supposer, comme il vérifie déjà le fil : sans elle,
le bloc du §5.4 ter de `docs/DESIGN_SYSTEM.md` n'aurait jamais de quoi se rendre, et aucune capture
ne montrerait la fonctionnalité.

**Leurs `Message-ID` sont fixes** — `<seed-inbox-classe@p2enjoy.test>`,
`<seed-inbox-non-classe@p2enjoy.test>`, `<seed-inbox-reponse@p2enjoy.test>` et
`<seed-inbox-suggere@sogexia.example>`. Le dédoublonnage du §4.2 fait le reste : rejouer le seed
n'ajoute rien, et les captures peuvent dépendre de ces quatre objets.

**LE TROISIÈME PORTE `In-Reply-To` ET `References`, ET LES DEUX SONT NÉCESSAIRES** — `CRM-081`
tranche 2 f, `docs/SPEC-cards.md` §16.16.8. C'est `References` que `app.cle_fil` lit ; un message
qui ne porterait qu'`In-Reply-To` resterait sa propre racine, donc un fil de plus au lieu d'un fil
de deux. Avant cette tranche, les deux messages du seed portaient des clés **distinctes** : l'inbox
groupée aurait été identique à l'inbox d'avant, et aucune capture n'aurait montré la fonctionnalité.

**Le seed VÉRIFIE le fil plutôt que de le supposer.** Il relit `references_ids` du message reçu et
compte, par `app.cle_fil` elle-même, les clés distinctes de la card « Refonte du site vitrine » —
qui doit en porter **une seule**. Les deux contrôles échouent avec leur cause nommée si le service
`mail-sync` n'est pas à jour du correctif d'ingestion du §16.16.2. Un seed qui accepterait un fil
coupé ne serait plus un contrat : il annoncerait une démonstration que l'écran ne pourrait pas
faire.

**Rien n'est forcé en base** : ni le classement, écrit par `classer_message_automatiquement` au
cours de la relève, ni les occurrences, ni le statut des comptes, que la relève
réussie rend elle-même `ok` (§2.17, INC-360). Le
seed n'écrit pas un message : il en **fait arriver** un.

**Cette étape ajoute une dépendance, et elle est assumée** : sans Stalwart ni `mail-sync`, le seed
échoue au lieu de passer en silence. Un seed qui saute discrètement une démonstration ment sur
l'état du produit.

**L'ordre du fil est un contrat — INC-267, corrigée le 2026-10-03 (décision 619).** La réponse « Re: Demande de
devis — refonte » est reçue APRÈS son original : c'est elle qu'ouvre le fil. Envoyés dans une même session SMTP, les
deux messages étaient remis dans un ordre que le serveur ne garantit pas — mesuré le 2026-10-02, la réponse reçue
90 ms avant l'original. Le seed envoie donc **deux lots** : l'original seul, relevé en base, puis le reste. L'ordre est
**vérifié à chaque passage** ; une base en désordre arrête le seed, qui ne la répare pas en place — la boîte garde son
ordre de remise — et désigne `./resetMe.sh`.

### 2.19 bis Le fil lu par le compte administrateur — ajouté par `CRM-057` tranche 2

L'état lu / non lu (`docs/SPEC-mail-subsystem.md` §18 bis) ne se démontre que si l'écran en porte les deux faces. Le
compte administrateur (Camille Aubert) **ouvre** le fil « Demande de devis — refonte » par la vraie fonction,
`mark_messages_read`, avec **son propre jeton** : ses deux messages sont lus pour ce compte. « Candidature spontanée » et
« Point d'avancement — migration ERP » restent **non lus** ; les autres profils voient tous leurs messages non lus.

**L'état est RÉTABLI à chaque passage, pas seulement complété** : ouvrir un fil le marque lu, et les parcours d'interface
qui ouvrent les deux non classés laissent des lectures du compte administrateur. Le seed les remet non lues par
`mark_message_unread`, la vraie fonction, avec le même jeton, puis **vérifie** que deux non classés restent non lus pour ce
compte. Rien n'est écrit en table à la main : `authenticated` n'a aucun privilège d'écriture sur `mail_message_reads`.

### 2.19 ter Un envoi avec copie cachée et pièce jointe — ajouté par `CRM-058` tranche 2

Le formulaire d'envoi ne démontre la copie cachée et les pièces jointes que si une affaire en porte un exemple. Le seed
fait **partir réellement** un message depuis « Refonte du monitoring — Vertuo » (Studio web) : le fichier
`proposition-monitoring.txt` est déposé par l'API de stockage avec le jeton du compte administrateur, le message mis en
file par la vraie garde vers `bizdev@p2enjoy.test` avec la boîte du correspondant en **copie cachée**, puis soumis par le
vrai worker de `mail-sync`. Le seed **vérifie** que le message archivé porte sa copie cachée et sa pièce.

**L'affaire n'est pas celle du courrier reçu** : « Refonte du site vitrine » a ses comptes figés par les preuves de
l'inbox, et une affaire de Studio web ne portait aucun message. **Idempotent** : un envoi déjà archivé sous l'objet
« Proposition de refonte du monitoring (pièce jointe) » n'est pas refait — rejouer le seed n'envoie aucun courrier.

## 8. Ce que ce seed ne livre pas, et pourquoi

- **Aucun second workspace, aucun compte extérieur.** `CRM-005` dit « un workspace ». Les preuves
  n° 3 et n° 7 de `docs/SPEC-permissions-rls.md` §7 en exigeront un, ainsi qu'un compte sans
  appartenance ; `scripts/verify-authz.sh` les crée et les détruit lui-même aujourd'hui. Le point
  est nommé ici pour que `CRM-014` sache qu'il devra soit étendre le seed, soit continuer de
  fabriquer ses propres comptes. Ce n'est pas une contradiction, seulement une frontière d'unité.
- **Aucun droit fin.** Voir §2.2 : les tables cibles n'existent pas.
- **Aucun message.** Les tracks, les channels, le catalogue de nœuds, le workflow par défaut, les
  champs, les cards, leurs valeurs, leurs commentaires et leur timeline sont désormais seedés
  (`CRM-020`, `CRM-021`, `CRM-030`, `CRM-031`, `CRM-035`, `CRM-036`, `CRM-040`, `CRM-043`,
  `CRM-044`, `CRM-045`). Les **messages** relèvent du chunk 4 et d'aucune unité de ce chapitre.
  Ce que le socle laisse vide — trois étapes sans card, un workflow dérivé inexercé, un channel
  actif vide — est comblé par `CRM-046`, spécifié au §9.
- **Aucun écran, aucune vérification visuelle.** Le seed n'atteint pas l'interface, dont le premier
  écran arrive avec `CRM-007`.
- **Le seed ne crée pas ses comptes depuis le produit.** Le parcours d'invitation n'a aucun
  composant pour le porter (INC-015) : la création reste une opération d'exploitation, comme pour
  `CRM-011`.

---

## 9. Le jeu de démonstration complet — `CRM-046`

Le §2 décrit le **socle**, grandi unité par unité jusqu'à `CRM-045`. Ce chapitre décrit ce que
`CRM-046` y ajoute, et il est écrit **après mesure de la pile réelle**, seedée par
`supabase/seed/apply-seed.sh` à la version `0017` des migrations. Chaque nombre cité ci-dessous a
été relu en base ; aucun n'est déduit d'une lecture du script.

L'énoncé de backlog demande : « Trois tracks, plusieurs channels, workflows distincts dont un
dérivé, cards à toutes les étapes, cas d'erreur et branches alternatives, **aucun écran vide** ».
Sa Definition of Done ajoute : « `resetMe.sh` reproduit exactement le même état ; chaque
fonctionnalité livrée est démontrable depuis le seed ».

### 9.1 Ce qui manque, mesuré et non supposé

Trois des quatre exigences de l'énoncé sont **déjà satisfaites** par le socle, et le dire évite de
refaire ce qui existe : trois tracks actifs plus un archivé, six channels sur ces tracks dont un
archivé, et **deux** workflows dont un dérivé — `Cycle commercial — Conseil IA`, copie de portée
`track` produite par `copy_workflow_to_track`.

Ce qui manque tient en trois manques, tous mesurés le 2026-08-06 sur la pile de développement :

| Manque | Mesure |
|---|---|
| **Trois étapes sur sept ne portent aucune card active** | `realisation` : 0 card ; `livre` : 1 card, **archivée** ; `perdu` : 0 card. Sur un board de sept colonnes, trois sont vides quel que soit le profil |
| **Le workflow dérivé ne porte aucune card, à aucune de ses sept étapes** | 0 card sur les sept étapes de la copie. Il est seedé, il est rattaché à `prospection`, et **rien ne l'exerce** |
| **Un channel actif est vide** | `prospection` : 0 card. Sa route `/tracks/conseil-ia/prospection` rend un board sans aucune colonne peuplée — l'écran vide que l'énoncé proscrit |

Les cinq autres channels ne sont pas concernés : `grands-comptes` porte 3 cards actives, `refonte`
1, `maintenance` 1, `inter-entreprises` 2, et `appels-offres` est archivé — un channel masqué n'a
aucun écran à remplir.

### 9.2 L'obstruction, re-mesurée, et comment elle est levée

Le §2.12 et `docs/SPEC-cards.md` §9.1 disent depuis `CRM-040` pourquoi aucune card ne vit dans
`prospection`. L'obstruction a été **re-mesurée** avant d'être levée, et non reprise de confiance :
une card posée dans `prospection` sur le workflow dérivé, puis le seed rejoué, échoue

```
[4. Channels]
ERREUR création du channel prospection : code HTTP 409, attendu 200 201.
        {"code":"23503","details":"Key (id, workflow_id)=(…031, fa9f0f61-…) is still referenced
         from table \"cards\"", "message":"update or delete on table \"channels\" violates foreign
         key constraint \"cards_channel_id_workflow_id_fkey\" on table \"cards\""}
```

code de sortie `1`. La mesure confirme mot pour mot ce que le §9.1 de `docs/SPEC-cards.md`
annonçait.

**La cause n'est pas la clé étrangère : c'est que le seed écrit deux fois de suite le workflow de
ce channel alors que la valeur finale est déjà en place.** Deux écritures sont en cause, et une
seule suffirait à faire échouer le seed :

1. **section 4**, qui recrée les six channels en envoyant `workflow_id = <workflow global>` — donc
   ramène `prospection` en arrière avant que la section 7 ne le renvoie sur la copie ;
2. **section 7**, qui « libère » le channel vers le workflow global pour pouvoir ramener la copie à
   son track déclaré, puis l'y rattache de nouveau.

Aucune des deux n'est nécessaire lorsque la base est **déjà conforme au contrat**. La levée est donc
une **convergence par état**, exactement le mécanisme déjà employé aux §2.14 et §2.15 pour les
commentaires et les événements : le seed relit avant d'écrire, et n'écrit que ce qui diverge.

- **Section 4.** Le `workflow_id` de `prospection` n'est envoyé que si le channel **n'est pas déjà**
  rattaché à la copie déclarée. Sur une base neuve la copie n'existe pas encore, la valeur envoyée
  est le workflow global, et la section 7 fera le rattachement. Sur une base conforme, la colonne
  n'est pas envoyée du tout : la branche de mise à jour de l'`upsert` ne touche que les colonnes
  transmises, et la clé étrangère n'a rien à vérifier.
- **Section 7.** La séquence libérer → converger → rattacher n'est jouée que si la copie **diverge**
  de son contrat — portée, track, nom, défaut, archivage — ou si `prospection` ne la suit pas. Sur
  une base conforme, la section ne fait **aucune écriture** et le dit.

**Ce que cette levée ne faisait pas à `CRM-046`.** Repointé directement, le workflow d'un channel
peuplé reste refusé en `23503`, et c'est la règle voulue. `CRM-019` ferme ensuite INC-046 par une
RPC de remappage explicite ; le seed n'en a pas besoin et cesse simplement de **tenter** le PATCH
quand il n'y a rien à changer. Il subsiste donc un cas où le seed échoue
légitimement : une base dont la copie a été déplacée à la main **et** dont `prospection` porte des
cards. Le seed le détecte et le nomme — message explicite citant INC-046 — plutôt que de laisser
lire un `23503` brut : l'exploitation doit employer `change_channel_workflow` pour réparer ce cas.

### 9.3 Les cards ajoutées

Cinq cards, portant le rang `…0ca` à `…0ce` dans la famille des cards du §4. Aucune n'est
décorative : chacune ferme un des trois manques du §9.1.

| Id | Channel | Workflow | Étape | Titre | Ce qu'elle ferme |
|---|---|---|---|---|---|
| `…0ca` | `prospection` | **dérivé** | `prospection` | Cadrage data — Groupe Vallier | le channel vide **et** le workflow dérivé inexercé |
| `…0cb` | `prospection` | **dérivé** | `negociation` | Assistant IA support — Nordis | deux colonnes peuplées sur le board dérivé, et non une seule |
| `…0cc` | `refonte` | global | `realisation` | Portail adhérents — MGEN Loire | l'étape `realisation`, vide partout |
| `…0cd` | `grands-comptes` | global | `livre` | Socle analytique — Vertuo | l'étape `livre`, dont la seule card est **archivée** |
| `…0ce` | `inter-entreprises` | global | `perdu` | Cursus DevSecOps — Institut Berthier | l'étape `perdu`, vide, et la **branche alternative** du graphe |

Après extension, **les sept étapes du workflow global portent au moins une card active**, et le
workflow dérivé en porte deux. Neuf cards deviennent **quatorze** : neuf actives au socle plus
cinq, soit **douze actives**, une archivée, une en corbeille — les deux suppressions douces restent
démontrées, et leur proportion cesse d'être trompeuse.

**`…0ce` est le seul cas d'affaire perdue du seed.** Son étape exige `motif-perte`
(`form_field_rules`, `required` à l'étape `perdu`), et la card le porte : une affaire perdue sans
motif serait une donnée que le produit refuse de produire lui-même.

**Aucune card n'est ajoutée à `appels-offres`.** Le channel est archivé ; y poser une card
peuplerait un écran que le produit ne montre pas.

### 9.4 Les identifiants du workflow dérivé ne sont pas stables, et le seed les résout

Le §4 pose que tout identifiant du seed est fixé dans le script. **Deux valeurs échappent à cette
règle, et c'est le produit qui l'impose** : `copy_workflow_to_track` crée le workflow copié et ses
sept étapes avec `gen_random_uuid()`. Mesuré : la copie porte `fa9f0f61-9f4a-4a03-b235-90b823cfd236`
sur la base de vérification, et une autre valeur sur toute autre base.

Les cards `…0ca` et `…0cb` ne peuvent donc pas porter un `workflow_id` ni un `current_step_id`
écrits dans le contrat. Le seed les **résout à l'exécution**, par la clé de nœud du catalogue —
`prospection` et `negociation` —, qui est elle stable :

```
GET /rest/v1/workflow_steps?workflow_id=eq.<copie>&select=id,node_id,workflow_nodes_catalog(key)
```

Trois conséquences, écrites ici pour qu'aucune preuve ne les redécouvre :

- **les identifiants des cards restent stables** : seules leurs deux clés étrangères sont résolues ;
- **une preuve ne peut pas figer le `workflow_id` de `…0ca`** ; elle fige la **clé du nœud** de son
  étape, ou l'identifiant du channel ;
- **si la copie manque, le seed échoue** en le disant, au lieu de poser les deux cards sur le
  workflow global — ce qui aurait produit un seed vert et un contrat faux.

### 9.5 Le formulaire du workflow dérivé démontre la vraie copie

La mesure historique d'INC-037 comptait zéro champ dérivé. La décision 293 remplace ce contrat :
le workflow dérivé porte les mêmes sept clés de champ, les mêmes règles et la même exigence métier,
avec des identifiants propres. Les cards `…0ca` et `…0cb` reçoivent des valeurs de formulaire par
les champs dérivés, afin que leur fiche ne soit plus un état vide connu. Les clés composites
continuent de refuser en `23503` toute tentative de réutiliser un identifiant de la source.

### 9.6 Valeurs de formulaire, commentaires et événements

**Sept valeurs ajoutées**, quatorze deviennent **vingt et une** : les quatre valeurs de
`CRM-046` et trois réponses portées par les champs remappés de la copie depuis `CRM-018`.

| Card | Champ | Valeur | Motif |
|---|---|---|---|
| `…0cc` *réalisation* | `lien-proposition` | `"https://p2enjoy.fr/propositions/mgen-loire"` | l'arête *signature → réalisation* l'**exige** par sa liaison : une card à cette étape sans ce champ décrirait un franchissement impossible |
| `…0cc` | `budget` | `64000` | — |
| `…0cd` *livré* | `budget` | `210000` | la seule affaire **gagnée** active ; sans montant, le cumul du board serait muet à cette colonne |
| `…0ce` *perdu* | `motif-perte` | `"…"` | l'étape l'**exige** (§9.3) |
| `…0ca` *prospection dérivée* | `source` | `"recommandation"` | la copie expose un formulaire réellement renseignable, pas seulement ses définitions |
| `…0cb` *négociation dérivée* | `budget` | `87000` | le montant de la card reste cohérent avec sa réponse métier |
| `…0cb` | `lien-proposition` | `"https://p2enjoy.fr/propositions/nordis-assistant-ia"` | la branche de négociation de la copie porte sa proposition |

**Aucun commentaire n'est ajouté, et le motif est écrit.** Les cinq commentaires du §2.14 couvrent
déjà le fil à deux auteurs, la modification, la suppression et l'auteur `viewer`. `card_comments`
ne porte **aucune** référence à un workflow : un commentaire posé sur une card du workflow dérivé
ne démontrerait rien qu'un `card_id` ne démontre déjà. Une ligne de plus serait décorative, ce que
`CLAUDE.md` §8 proscrit.

**Douze événements naissent des triggers**, 29 deviennent **41** : cinq `created` pour les cinq
cards et sept `field_changed` pour les sept valeurs. Le seed n'en forge aucun — il ne le peut pas,
le §2.15 l'établit.

**CE NOMBRE EST UN ÉTAT, PAS UN INVARIANT** (décision 226). Il décrit une base **au sortir d'un
seed sur cluster neuf**, et il croît dès la première écriture de qui que ce soit : un utilisateur
qui archive une card, une preuve d'API qui déplace une affaire, la non-complaisance de
`scripts/verify-seed-demo.sh` qui vide puis remplit une valeur — chacune inscrit des événements que
rien n'efface, et c'est le produit qui fonctionne.

Une seule quantité de la timeline est **invariante**, et c'est la seule que les preuves fixent par
une égalité : **un `created` par card, exactement**, une card ne naissant qu'une fois. Tout le reste
— le total, `field_changed`, `moved`, `assigned`, `channel_changed` — est vérifié **en minorant**.
La même correction a été portée à `supabase/tests/0018_timeline.test.sql`, dont une assertion
comptait un cumul en le croyant stable.

### 9.7 Ce que chaque profil voit, après extension

Le contrat « aucun écran vide » n'a de sens que **par profil** : la RLS et les droits fins du
socle ne rendent pas la même arborescence à trois comptes différents. L'état mesuré **avant**
extension, avec les jetons réels des trois comptes, est le suivant :

| Profil | Tracks lus | Channels lus | Cards actives lues |
|---|---|---|---|
| `admin` Camille Aubert | 4 | 6 | 7 |
| `business_developer` Driss Lemoine | 4 | 6 | 7 |
| `viewer` Farida Nowak | 3 | 4 | 4 |

Après extension, le contrat exigé est : **tout channel actif lisible par un profil lui rend au
moins une card active**, et **toute étape du workflow d'un channel lisible porte au moins une card
active dans au moins un channel lisible**. Les deux formulations sont vérifiables par requête, et
`scripts/verify-seed-demo.sh` les vérifie pour les trois profils.

**Un cas résiste, et il est nommé plutôt que corrigé.** Le `viewer` lit le channel `prospection` —
un `channel_members.access = 'member'` le lui rouvre sous un track fermé, « le plus spécifique
gagne », ligne f du §3 de `docs/SPEC-permissions-rls.md` — mais **il ne lit pas le track
`conseil-ia`**, et la coquille résout le track **avant** ses channels. Le channel lui est donc
consenti par le backend et **inatteignable par la navigation du produit**. Les cards `…0ca` et
`…0cb` y sont bien lues par son jeton, ce qu'une preuve d'API mesure ; aucun écran ne les lui
montre. Consigné en **INC-075**, sans résolution implicite : corriger cela engage soit la politique
des tracks, soit la coquille, et ni l'un ni l'autre n'appartient à `CRM-046`.

> **CE CAS EST CLOS DEPUIS, ET LE PARAGRAPHE CI-DESSUS DÉCRIT L'ÉTAT D'ALORS.** La **décision 333**
> a tranché — « un droit qui n'a pas de chemin n'est pas un droit » —, et la migration
> `0034_lecture_track_transitive.sql` a rendu la lecture d'un track **transitive** : un track est
> lisible dès que l'un au moins de ses channels l'est. Le `viewer` lit donc désormais `conseil-ia`
> **et** `prospection`, et un chemin de navigation mène à son droit fin. INC-075 et son doublon
> INC-085 sont closes. La preuve n° 13 de `scripts/verify-seed-demo.sh` a été **révisée en
> conséquence** le 2026-08-16, avec son motif écrit dans le fichier.

### 9.8 Convergence et reproductibilité

La Definition of Done exige que « `resetMe.sh` reproduise exactement le même état ». Deux
propriétés distinctes, et le seed doit les deux :

1. **Convergence** — le seed rejoué sur une base déjà seedée n'ajoute aucune ligne, n'en modifie
   aucune, et sort en `0`. C'est la propriété que le §9.2 restaure pour `prospection`.
2. **Reproductibilité à froid** — `resetMe.sh` détruit le cluster, rejoue les dix-sept migrations
   puis le seed, et l'état obtenu est **identique** à celui d'avant destruction, aux valeurs que le
   produit tire lui-même près.

Ce qui **ne peut pas** être identique, et qui est donc exclu de la comparaison, est nommé
exhaustivement : l'identifiant et l'horodatage du workflow dérivé et de ses sept étapes (§9.4), les
identifiants des lignes `card_events`, toutes les colonnes `created_at`, `updated_at`,
`derived_at`, `entered_step_at`, et **`email_local_part`**. Tout le reste — identifiants, slugs,
positions, titres, montants, devises, états, rattachements, valeurs, commentaires — est comparé
ligne à ligne.

**`email_local_part` mérite son motif, et il a été trouvé en exécutant.** L'adresse d'une card est
**tirée au hasard** par le trigger de la migration 11 — `gen_random_bytes(5)`, encodés sur
l'alphabet du §3.4 de `docs/SPEC-cards.md`. Elle est stable d'un **rejeu du seed** à l'autre, la
branche de mise à jour d'un `upsert` ne touchant que les colonnes envoyées ; elle ne peut **pas**
l'être d'un cluster à l'autre. La comparer d'un `resetMe.sh` à l'autre rendrait la preuve n° 14
rouge par construction. La valeur est donc remplacée par sa **forme** et par son **unicité**, qui
sont, elles, des propriétés du produit — et deux contrôles dédiés les vérifient.

Il y a donc **deux** empreintes, et elles ne servent pas au même usage : l'une, complète, compare
deux états du **même** cluster et prouve que le rejeu du seed ne change rien, `email_local_part`
comprise ; l'autre, reproductible, compare deux **reconstructions** et est celle que rend
`scripts/verify-seed-demo.sh --empreinte`.

La comparaison est faite par une **empreinte** : la même requête ordonnée, exécutée avant et après,
dont la sortie est hachée. Deux empreintes égales prouvent l'identité ; une empreinte différente
nomme la table qui a bougé.

**Mesure historique de `CRM-046`, le 2026-08-06.** `./resetMe.sh --yes` a réellement détruit le
cluster PostgreSQL et ses volumes, les dix-sept migrations ont été rejouées à froid
(« 17 fichier(s) appliqué(s) avec succès »), puis le seed appliqué. L'empreinte reproductible est
**identique** de part et d'autre :

```
34c409d17775c2ee6d1f68aa5fc73c03b9b49a0573596ffcf07bb2ead27d9d07
```

Et `card_events` portait **exactement 38 lignes** sur cette base neuve. `CRM-018` ajoute trois
valeurs dérivées et porte donc le nouvel état froid attendu à **41** ; sa propre preuve froide est
due avant fermeture de l'unité et remplacera cette empreinte historique.

**Une réserve, nommée** : `resetMe.sh` a détruit le cluster puis **échoué** à la construction de
l'image `webapp` (INC-042, neuvième occurrence sur cet hôte). La pile a été redémarrée à la main,
sans le service `webapp`, qui ne touche à aucune donnée. La destruction et la reconstruction de la
base sont donc réelles et complètes ; seul le conteneur de l'interface manque à l'appel.

### 9.9 Preuves exigées

Exécutées **hors interface**, contre l'API réelle et la base, par
`scripts/verify-seed-demo.sh` :

| # | Scénario | Attendu |
|---|---|---|
| 1 | Les cinq cards du §9.3 existent, avec leurs identifiants fixes, leur channel et leur étape | Conforme |
| 2 | Les sept étapes du workflow **global** portent chacune ≥ 1 card **active** | Conforme |
| 3 | Le workflow **dérivé** porte ≥ 1 card active à ≥ 2 étapes distinctes | Conforme |
| 4 | Tout channel **actif** porte ≥ 1 card active | Conforme — `appels-offres` exclu, archivé |
| 5 | Les deux cards du workflow dérivé désignent bien la **copie**, jamais le workflow global | `workflow_id` = copie, résolu à l'exécution |
| 6 | Le formulaire de la copie est complet et autonome | 9 champs, 15 règles, 1 exigence ; aucun identifiant de champ partagé avec la source |
| 7 | Les sept valeurs du §9.6 existent, dont les trois réponses des cards dérivées | Conforme |
| 8 | 14 cards, dont **12 actives**, une archivée, une en corbeille | Conforme |
| 9 | 23 valeurs sur 11 cards, 5 commentaires ; **14 `created`, un par card** | Égalité stricte |
| 9 bis | Total des événements, `field_changed`, `moved`, `assigned`, `channel_changed` | **Minorants** — 41, 21, 2, 2, 2 : un cumul ne se fige pas (décision 226) |
| 10 | Le seed est **rejouable avec des cards dans `prospection`** : second passage, sortie `0` | Aucune écriture en sections 4 et 7, aucun `23503` |
| 11 | Une dérive **réparable** de la copie — nom, défaut, archivage — est rattrapée | Le seed la ramène à son contrat, même avec des cards dans `prospection` (décision 225) |
| 12 | Pour chacun des **trois** profils, tout channel actif lisible rend ≥ 1 card active | Conforme |
| 13 | Le `viewer` lit les cards de `prospection` par son droit fin, **et** lit son track par transitivité | Décision 333 : révisée le 2026-08-16, INC-075 close |
| 14 | Empreinte reproductible du §9.8 **avant** et **après** une reconstruction à froid | Empreintes égales |
| 14 bis | Les adresses de card ont la **forme** générée et sont **distinctes** | 14 et 14 — ce qui remplace la comparaison de leur valeur |

Le harnais doit être **non complaisant** : sa sévérité est éprouvée en faussant réellement le jeu —
toutes les cards actives d'une étape archivées, une valeur vidée, le rattachement de `prospection` que l'on tente de défaire — et
en exigeant qu'il échoue à chaque fois, puis en constatant la restauration.

**La restauration porte sur l'ÉTAT, jamais sur la mémoire.** Archiver puis désarchiver une card,
vider puis remplir une valeur, sont quatre écritures que les triggers de `CRM-044` inscrivent et
que rien n'efface. L'empreinte comparée après réparation exclut donc `card_events`, et l'écart de
la timeline est mesuré **séparément, à la valeur près** : quatre événements, `archived`,
`unarchived` et deux `field_changed`. Une empreinte qui reviendrait à l'identique, événements
compris, prouverait que la timeline ne voit pas ce qui se passe.

**Une dégradation doit être réparable par le seed lui-même**, et toutes ne le sont pas : supprimer
une card ne l'est pas, son `email_local_part` étant frappé par le trigger de la migration 11 et ne
se retrouvant jamais à l'identique. Le harnais ne dégrade donc que ce qu'il sait rendre.

### 9.10 Ce que ce jeu ne livre toujours pas

- **Aucun message, aucune pièce jointe.** `card_messages` et le sous-système de messagerie relèvent
  du chunk 4 (`CRM-050` à `CRM-059`). L'énoncé de `CRM-046` n'en demande pas.
- **Le formulaire dérivé n'est plus une limite** : `CRM-018` copie ses neuf champs, ses quinze
  règles et son exigence, et le seed renseigne trois valeurs par leurs identifiants remappés.
- **Aucun second workspace, aucun compte extérieur** : inchangé depuis le §8.
- **Le parcours connecté est désormais vérifié par `CRM-011`.** Les trois tracks, une fiche, la
  publication et un déplacement réel sont atteints avec les comptes de ce jeu, sans substitution.
- **~~Un channel consenti par le backend reste inatteignable par la navigation.~~** INC-075 est
  **close** par la décision 333 et la migration `0034` : la lecture d'un track est transitive, le
  droit fin a désormais son chemin (§9.7).
- **~~Ni volume, ni donnée longue.~~** Le manque est réel et il est mesuré au §9.11 ; il est fermé
  par la tranche que ce §9.11 spécifie.
- **~~Aucune card en retard sur son seuil de relance.~~** Le manque est réel, il est mesuré au
  §9.12, et il est fermé par la tranche que ce §9.12 spécifie : une card — et une seule — est
  posée à trente jours d'une étape dont le seuil est de quatorze.

### 9.11 Le volume et les données longues — tranche 2 de `CRM-046`

**Ce qui manque, mesuré le 2026-08-16 sur la pile de développement**, seed appliqué :

| Manque | Mesure |
|---|---|
| **Aucune donnée longue** | Le titre le plus long du seed fait **36** caractères ; la prochaine action la plus longue, **34** |
| **Aucune seconde page** | Le channel le plus chargé, `grands-comptes`, porte **4** cards actives, là où la vue liste pagine à **25** lignes (`LIGNES_PAR_PAGE`) |

Ces deux manques n'appartiennent pas à la vue liste : `CRM-042` les a nommés à sa clôture et les a
renvoyés ici, où ils sont dus. Ils sont aujourd'hui **prouvés contre des réponses substituées**
(`docs/DESIGN_SYSTEM.md` §12.5) et contre une mesure directe de l'`offset`. Une substitution prouve
que l'écran réagit à une réponse **donnée** ; elle ne prouve pas que la base rend celle-là, ni
qu'un utilisateur du jeu de démonstration rencontre jamais le cas.

#### 9.11.1 Le channel porteur, et pourquoi ce n'est pas `grands-comptes`

Le volume est posé dans **`maintenance`** (`5eed0000-0000-4000-8000-000000000035`, track
« Studio web », route `/tracks/studio-web/maintenance/liste`).

Deux motifs, et le second est mesuré :

- **la vraisemblance** : un channel de maintenance porte structurellement beaucoup d'affaires
  simultanées, là où un channel de grands comptes en porte peu et de gros montants ;
- **le coût sur les preuves existantes** : `grands-comptes` est cité par **29** fichiers de preuves,
  de captures et de code ; `maintenance` par **6**. Charger le premier réécrirait les onze captures
  du board de `CRM-041` et les douze de `CRM-042` sans rien démontrer de plus.

#### 9.11.2 Le compte, et pourquoi vingt-sept

**Vingt-six cards sont ajoutées**, portant `maintenance` de **1** à **27** cards actives.

Vingt-sept et non vingt-six : à vingt-six, la seconde page ne porterait qu'**une** ligne, et une
page d'une ligne ne se distingue pas d'une erreur d'un rang au bord de la plage — précisément le
défaut que le §12.6 de `docs/SPEC-cards.md` classe sous le `416`. À vingt-sept, la première page
est **pleine** — vingt-cinq lignes —, la seconde en porte **deux**, et le total affiché est
vérifiable à l'œil.

#### 9.11.3 Les étapes retenues, et les deux qui sont exclues

Les vingt-six cards se répartissent sur **cinq** des sept étapes du workflow global :
`prospection`, `relance`, `negociation`, `signature` et `livre`.

**`realisation` et `perdu` sont exclues, et l'exclusion est une règle, pas un oubli.** Mesuré : la
transition `signature → realisation` **exige** `lien-proposition`
(`workflow_transition_required_fields`), et l'étape `perdu` exige `motif-perte`. Une card posée à
l'une de ces deux étapes sans sa valeur décrirait un franchissement que `move_card` aurait refusé —
la trace fabriquée que `CLAUDE.md` §8 proscrit. Les deux étapes portent déjà leur card de
démonstration, `…0cc` et `…0ce`, avec les valeurs que leur position exige (§9.3) : le volume n'a
rien à y ajouter.

Aucune valeur de formulaire n'est posée sur les vingt-six. Elles démontrent un **volume** et une
**longueur**, pas une règle de formulaire ; les règles sont démontrées par les onze cards qui
portent les vingt et une valeurs du §9.6.

#### 9.11.4 La card de données longues

**Une seule** des vingt-six porte les données longues, et elle est nommée `…d001` :

- **titre de 128 caractères** ;
- **prochaine action de 134 caractères**.

Ces deux longueurs ne sont pas choisies : ce sont **exactement** celles que les réponses substituées
de `CRM-042` servent aujourd'hui (`docs/SPEC-cards.md` §12.11). Les captures `liste-donnees-longues-1440`
et `liste-donnees-longues-390` cessent donc de dépendre d'une substitution sans changer ce qu'elles
montrent.

Son titre commence par **« A »**, ce qui la place en **première page** du tri par défaut — `title`
ascendant, `docs/SPEC-cards.md` §12.4. Une donnée longue reléguée en seconde page ne serait pas
capturable sans un geste de pagination, et la capture ne montrerait pas ce qu'elle prétend.

#### 9.11.5 Identifiants et convergence

Les vingt-six identifiants sont **stables** et déclarés dans le script, comme le §4 l'exige :
`5eed0000-0000-4000-8000-00000000d001` à `…d026`. La famille `d0…` est neuve et ne recouvre aucune
des familles existantes — `…0c1` à `…0cf` pour les cards du §9.3.

Elles naissent par le **vrai chemin** : `POST /rest/v1/cards` avec la clé de service et
`Prefer: resolution=merge-duplicates`, comme les quinze autres. `email_local_part` n'est jamais
envoyé — le trigger de la migration 0011 le frappe, et il reste stable d'un rejeu à l'autre (§9.8).
`position` est écrite explicitement.

Aucun commentaire, aucun événement de timeline n'est ajouté : `card_events` reçoit le `created`
que le trigger écrit, et rien d'autre. Le §9.6 compte les événements **en minorant** depuis la
décision 226, et ce compte reste vrai.

#### 9.11.6 Ce que cette tranche coûte aux preuves existantes, et pourquoi c'est légitime

Trois preuves **doivent** devenir rouges, et elles sont **révisées, jamais retirées** (`CLAUDE.md`
§18, `docs/CloudWorker.md` §3.1) :

- `scripts/verify-liste.sh` figeait « le titre le plus long du seed fait moins de 40 caractères » et
  « aucun channel ne porte plus de 25 cards ». Ces deux contrôles **assèrent l'absence** que cette
  tranche comble : ils sont retournés, et assèrent désormais la **présence**, avec le motif écrit
  dans le fichier ;
- toute assertion figeant un **compte global de cards** est révisée à sa nouvelle valeur mesurée.

Une preuve qui devient rouge parce que la règle a changé par arbitrage est révisée avec son motif ;
elle n'est ni supprimée, ni contournée.

#### 9.11.7 Preuves exigées

1. le seed appliqué deux fois de suite rend le **même** état — convergence, §9.8 ;
2. `maintenance` porte **27** cards actives, mesurées en base ;
3. le titre le plus long du seed fait **128** caractères, la prochaine action la plus longue **134** ;
4. la **seconde page** de `/tracks/studio-web/maintenance/liste` est atteinte contre la pile réelle
   avec le jeton réel de l'administratrice, et porte **deux** lignes ;
5. le rang immédiatement suivant rend le `416` que le §12.6 classe ;
6. les captures de données longues sont produites **et observées** à 1440 et à 390 px, sur la
   donnée **réelle** ;
7. `scripts/verify-liste.sh` rejoué, ses deux contrôles retournés compris.

### 9.12 L'ancienneté dans l'étape — tranche 3 de `CRM-046`

**Ce qui manque, mesuré le 2026-08-21 sur la pile de développement**, seed appliqué :

| Manque | Mesure |
|---|---|
| **Aucune pastille d'ancienneté ne bascule** | Les **40** cards actives du seed ont toutes `now() - entered_step_at` inférieur à **une minute**, contre des seuils de relance de **5 à 30 jours** : aucune n'atteint le sien, et la bascule vers `danger` du §5.1 du design system n'a **aucune donnée permanente** qui la porte |

Ce manque appartient à `CRM-046`, et il y est renvoyé nommément depuis trois endroits : l'énoncé de
`CRM-040` dans `docs/BACKLOG.md`, le §7.4 de `docs/SPEC-workflow-engine.md`, et un contrôle de
`scripts/verify-board.sh` qui **échoue** si le fait venait à changer. La Definition of Done de
`CRM-046` exige que « chaque fonctionnalité livrée soit démontrable depuis le seed » : la pastille
d'ancienneté est livrée par `CRM-041` et ne l'est pas. Cette tranche la rend démontrable.

Aujourd'hui la bascule est prouvée **contre une réponse substituée** (`e2e/ui/board.spec.ts`, carte
`…0c3` vieillie de trente jours dans la seule fixture) et par un test unitaire. Une substitution
prouve que l'écran réagit à une réponse **donnée** ; elle ne prouve pas qu'un utilisateur du jeu de
démonstration rencontre jamais le cas — c'est exactement le raisonnement du §9.11.

#### 9.12.1 La card retenue, et pourquoi celle-là

**`5eed0000-0000-4000-8000-0000000000c3` — « Audit sécurité applicative »**, seule card active du
channel `grands-comptes` à l'étape `Prospection`, dont le seuil de relance est de **14 jours**
(`workflow_nodes_catalog.default_stale_after_days`, l'étape n'en surcharge aucun).

Trois raisons, et aucune n'est esthétique :

1. **C'est la card que la fixture d'interface vieillit déjà.** `e2e/ui/board.spec.ts` la sert à
   trente jours depuis `CRM-041`, en écrivant dans son commentaire que « le seed pose
   `entered_step_at` à `now()` ». La donnée permanente et la réponse substituée racontent
   désormais la **même** histoire, au lieu de se contredire ;
2. **elle est seule dans sa colonne**, si bien que le vieillissement ne déplace aucun cumul, ne
   change aucun ordre — l'ordre d'une colonne est `position` puis `title` (§2.6 de
   `docs/SPEC-cards.md`) et ne lit jamais `entered_step_at` ;
3. **le contraste reste sur le même écran** : la colonne `Relance`, immédiatement à droite, porte
   `…0c1` et `…0c2`, fraîches et de seuil 7 jours. Une capture unique montre donc la **bascule** —
   pastille `danger` sur `Prospection`, pastille neutre sur `Relance`. Le troisième état du §7.4,
   la pastille **absente**, vit à `Livré`, sixième colonne que le board laisse hors champ à
   1440 px : il a sa propre capture (§9.12.7 point 5).

**Trente jours**, et non huit ou quinze : le seuil est de quatorze, et un écart du simple au double
ne dépend d'aucune heure d'application. Une card posée à quinze jours basculerait aussi, mais son
« 15 jours » contre un seuil de 14 se lit comme une limite ; « 30 jours » se lit comme un retard.

#### 9.12.2 Les autres cards ne bougent pas, et c'est le contrat

Les **39** autres cards actives continuent de repartir à zéro à chaque application, comme la
section 8 octies bis du script le pose depuis sa décision d'origine : le jeu de démonstration
montre un pipeline **sain**, avec un unique retard que le CRM est précisément fait pour faire
remonter. Un pipeline entièrement en retard ne démontrerait pas la bascule : il démontrerait un
seuil mal choisi.

L'unique retard est donc **voulu, choisi et écrit**, jamais subi par le temps qui passe — ce que la
section 8 octies bis avait annoncé en toutes lettres : « la démonstration d'une card en retard,
quand elle sera voulue, se posera explicitement, avec une date choisie, non avec le temps qui
passe. »

#### 9.12.3 L'écriture, et pourquoi elle passe par la clé de service

Comme la remise à zéro qui la précède, la date est posée par `psql` avec le rôle `postgres` :
`entered_step_at` ne figure pas parmi les douze colonnes que `CRM-013` ouvre à `authenticated`, et
c'est très bien ainsi — un client n'a pas à vieillir ni à rajeunir une ancienneté.

Elle est écrite **après** la remise à zéro générale, dans la même section, de sorte que l'ordre des
deux instructions porte la règle : tout repart à zéro, **puis** la seule card voulue en retard
recule de trente jours. Aucun rejeu ne cumule le recul, la date étant calculée depuis `now()` et
non depuis la valeur courante.

#### 9.12.4 Convergence et reproductibilité

Le §9.8 exige qu'un rejeu rende le **même** état. Il le rend, au sens qui compte ici : l'ancienneté
du jeu est définie **relativement à l'instant d'application**, non par un horodatage absolu. Deux
applications successives rendent donc deux dates absolues différentes et le **même** état
observable — une card à trente jours de son étape, trente-neuf à zéro, une seule au-delà de son
seuil. C'est déjà la règle que la remise à zéro générale applique depuis son écriture ; cette
tranche ne l'invente pas, elle l'étend d'une ligne.

Un contrôle de non-complaisance est dû : reculer la date d'une **seconde** card doit faire échouer
le harnais, faute de quoi « exactement une » ne serait pas mesuré.

> **RÉVISION DU 2026-08-24 — `CRM-062` tranche 3a.** Avec **quatre** affaires voulues, la garde
> change de forme et gagne un second sens : reculer la date d'une **cinquième** doit faire échouer
> — c'est D9 —, **et rajeunir l'une des quatre** aussi — c'est D9 bis. Sans la seconde, un seed qui
> cesserait de vieillir `…0cf` passerait inaperçu, et l'écran perdrait son classement sans qu'aucun
> contrôle ne bronche. Les deux vivent dans `scripts/verify-board.sh`, avec leur restauration
> **constatée** et non supposée.

#### 9.12.5 Ce que cette tranche coûte aux preuves existantes, et pourquoi c'est légitime

Deux preuves **doivent** devenir rouges, et elles sont **révisées, jamais retirées** (`CLAUDE.md`
§18, `docs/CloudWorker.md` §3.1) :

- `scripts/verify-board.sh` fige « aucune card du seed n'atteint son seuil : l'écart du §7.4 est
  constaté, pas oublié ». Ce contrôle **assère l'absence** que cette tranche comble : il est
  retourné et assère désormais la **présence** — exactement une card au-delà de son seuil, et c'est
  `…0c3` —, plus la présence d'au moins une card en deçà, sans quoi « au-delà » ne serait pas un
  contraste ;
- `e2e/api/board.spec.ts` porte le scénario « aucune card du seed n'atteint son seuil de relance »,
  qui borne l'âge de **toutes** les cards à cinq jours. Il est retourné et mesure le contrat du
  §9.12.6 contre la vraie API, avec le jeton réel de l'administratrice.

Le §7.4 de `docs/SPEC-workflow-engine.md` porte la phrase « AUCUNE CARD DU SEED N'ATTEINT SON
SEUIL, ET C'EST MESURÉ », et il est révisé dans le **même** changement que le code : une
spécification qui survit à sa mesure est un mensonge à retardement.

#### 9.12.6 Contrat, mesurable en base et par l'API

> **RÉVISION DU 2026-08-24 — `CRM-062` tranche 3a**, `docs/SPEC-relances.md` §10.2. Les lignes *a*
> et *b* posaient **une** card au-delà de son seuil ; le jeu en pose désormais **quatre**. Le motif
> est écrit là-bas et se résume ici : l'écran des affaires figées ne démontrerait ni son classement
> par retard, ni son regroupement par dossier, sur une ligne unique — dette que le §5 de
> `docs/SPEC-relances.md` nomme depuis la tranche 1. **`…0c3` ne bouge pas** : elle reste à trente
> jours pour un seuil de quatorze, et tout ce que le §9.12.1 écrit d'elle reste vrai au caractère
> près. La révision **ajoute**, elle ne déplace pas. Les lignes *c* à *g* sont inchangées.
>
> Les trois affaires ajoutées, avec leur retard **mesuré** :
>
> | Affaire | Dossier / Track | Seuil | Âge posé | Retard |
> |---|---|---|---|---|
> | `…0c4` « Refonte intranet Ville de Lyon » | `refonte` / `studio-web` | 5 | 40 j | 35 |
> | `…d007` « Contrat TMA 2026 — Mairie de Vaulx » | `maintenance` / `studio-web` | 7 | 25 j | 18 |
> | `…0cf` « Reprise du dossier Marchand » | `dossiers-2023` / `legacy-2023` | 5 | 12 j | 7 |

| # | Énoncé | Vérifiable par |
|---|---|---|
| a | Exactement **quatre** cards actives du seed ont `now() - entered_step_at` supérieur ou égal à leur seuil | `count(*) = 4` sur la jointure card → étape → nœud |
| b | Ce sont `…0c3`, `…0c4`, `…0cf` et `…d007`, et leurs retards valent **35, 18, 16, 7** — deux à deux distincts, donc l'ordre `retard_jours desc` est **total** sur ce jeu | `string_agg` sur `public.cards_figees()` |
| b bis | Elles vivent dans **quatre** dossiers pour **trois** tracks : un track en porte deux, seul cas qui prouve que le regroupement porte sur le channel | `count(distinct channel_id)`, `count(distinct track_id)` |
| b ter | L'`admin` et le `business_developer` en lisent **quatre**, la lectrice **trois** — `…0c3` vit dans `grands-comptes`, dont le track lui est fermé | `rpc/cards_figees` avec les trois jetons réels |
| c | Son ancienneté est d'au moins **30** jours et de moins de **31** | `now() - entered_step_at` |
| d | Son seuil est de **14** jours, hérité du nœud et non surchargé par l'étape | `stale_after_days is null` et `default_stale_after_days = 14` |
| e | Au moins une card active porte un seuil et reste **en deçà** | `count(*) >= 1` sur le complément de *a* |
| f | Aucune card **archivée** ou **en corbeille** n'est vieillie | `archived_at`, `deleted_at` ; pour la card archivée `…0c8`, `entered_step_at = created_at` — le seed ne la touche jamais, et la mesure ne dépend pas du jour (INC-257) |
| g | Les cards à l'étape `Livré`, sans seuil, n'ont **aucune** pastille — inchangé | seuil `null` |

#### 9.12.7 Preuves exigées

1. le seed appliqué deux fois de suite rend le **même** état observable — convergence, §9.8 ;
2. les sept lignes du contrat du §9.12.6 mesurées en base ;
3. les lignes *a* à *e* mesurées par l'**API**, avec le jeton réel de l'administratrice — scénario
   retourné de `e2e/api/board.spec.ts` ;
4. la bascule constatée **à l'écran, sur la donnée réelle et sans aucune substitution** : session
   ouverte par le formulaire de connexion, board de `grands-comptes`, pastille `data-depassee="oui"`
   sur `…0c3` et `data-depassee="non"` sur `…0c1`, console vierge ;
5. captures produites **et observées**, sous `docs/captures/CRM-046/`. **Trois, et non une** : le
   contraste `danger` / neutre tient sur un seul écran à 1440 px, `Prospection` et `Relance` étant
   voisines, mais `Livré` est la **sixième** colonne et le board la laisse hors champ. La troisième
   capture l'amène à l'écran plutôt que d'annoncer trois états sur une image qui n'en porte que
   deux. La quatrième mesure le repli à 390 px ;
6. `scripts/verify-board.sh` rejoué, son contrôle retourné compris, avec sa **contre-épreuve** :
   une seconde card vieillie fait échouer le contrôle, puis la base est rendue à son état.

---

## 10. Le jeu de démonstration de la corbeille — `CRM-077`

Le §9 comble les écrans vides. Ce chapitre comble un vide d'une autre nature : les migrations
`0037` et `0038` ont livré la corbeille et sa garde de restauration, et **aucune donnée du seed ne
les exerce**. Le §5 de `docs/SPEC-corbeille.md` le nomme dans sa ligne « Seed » : sans un track et
un channel en corbeille, et sans un enfant sous parent en corbeille, le refus du §3.4 « n'a aucun
cas de démonstration ».

Trois sessions ont différé ce chapitre. Il est le **préalable** de l'écran du §4 de
`docs/SPEC-corbeille.md` et de ses preuves E2E : un écran de corbeille n'a rien à afficher tant que
la corbeille est vide de tout sauf d'une card.

### 10.1 Les trois objets ajoutés

| id | type | slug | nom | parent | état |
|---|---|---|---|---|---|
| `…025` | track | `legacy-2023` | Legacy 2023 | workspace | **en corbeille** |
| `…037` | channel | `dossiers-2023` | Dossiers 2023 | track `…025` | **actif** |
| `…038` | channel | `annexes-2023` | Annexes 2023 | track `…025` | **en corbeille** |

Chacun démontre une chose que les autres ne démontrent pas :

- **`…025` est le cas de restauration qui RÉUSSIT.** Son seul ascendant est le workspace, qui n'est
  jamais en corbeille : rien ne s'oppose à son retour. Sans lui, la corbeille ne porterait que des
  objets irrécupérables, et le produit ne démontrerait que son refus.
- **`…037` est l'enfant du §3.3, et il ne porte AUCUN `deleted_at`.** C'est le point le plus facile
  à manquer en relisant la base : ce channel est, en colonne, parfaitement vivant. Il est
  injoignable parce que son track ne se résout plus (troisième tranche, `webapp/src/lib/tracks.ts`).
  C'est précisément ce qui garde la restauration non ambiguë — restaurer `…025` le rend, sans que
  quiconque ait eu à distinguer les enfants emportés de ceux déjà retirés.
- **`…038` est le cas de refus du §3.4.** Il est en corbeille sous un parent en corbeille : sa
  restauration rend `parent_en_corbeille` (`P0001`), et le refus dit quoi restaurer d'abord.

**Une quatrième ligne s'y est ajoutée depuis, et le §10.4 bis la porte.** Ce jeu ne portait
volontairement aucune card : le §3.3 prévoit que l'écran de suppression énumère les affaires rendues
inaccessibles, cette énumération n'existait pas, et une card posée alors n'aurait été comptée par
aucun écran. L'énumération est livrée (`docs/SPEC-corbeille.md` §3.5) ; l'affaire `…0cf` l'est donc
aussi.

### 10.2 La corbeille est un GESTE, jamais une déclaration

C'est la règle de ce chapitre, et elle a une mesure pour origine.

`app.corbeille_avant_ecriture()` (migration `0037`) écrit `deleted_by` à partir de `auth.uid()`.
**La clé de service ne porte aucune revendication `sub`** : un objet créé directement avec
`deleted_at` renseigné par la clé de service naît donc en corbeille avec `deleted_by` **nul**, et
l'audit ne documente rien. Pire, le trigger **fige** ensuite cette valeur tant que la ligne reste en
corbeille : une fois né ainsi, l'objet ne retrouvera jamais son auteur.

Les trois objets sont donc créés **actifs** par les sections ordinaires du seed, puis mis en
corbeille par un `PATCH` portant **le jeton réel de l'administratrice**. C'est exactement le patron
que la décision 376 a posé pour le commentaire retiré par la modération (INC-072) : le seed ne
fabrique pas la trace d'un geste, il **fait** le geste et laisse le produit la produire
(`CLAUDE.md` §8, « ne pas fabriquer artificiellement des traces »).

Le seed VÉRIFIE ensuite que `deleted_by` vaut bien `…011` et échoue en le disant sinon. Sans cette
vérification, une régression du trigger rendrait un seed vert et un audit muet.

### 10.3 Convergence, et le piège qu'elle évite

Les charges de création des tracks et des channels **n'envoient pas `deleted_at`**. Ce n'est pas un
oubli, c'est la condition de la convergence : `Prefer: resolution=merge-duplicates` ne met à jour
que les colonnes présentes dans la charge, si bien qu'un rejeu laisse l'état de corbeille
intact et que le trigger fige l'audit.

**Le piège, s'il fallait faire autrement.** Une charge qui enverrait `deleted_at: null` sur un objet
actuellement en corbeille demanderait sa **restauration** à chaque rejeu. Pour `…038`, dont le
parent est en corbeille, cette restauration serait **refusée** par la garde de la migration `0038`,
et le seed échouerait au second passage. La règle du §10.2 n'est donc pas seulement plus honnête :
c'est la seule qui converge.

La mise en corbeille est elle-même **conditionnée par une relecture** de l'état réel, comme les
deux allers-retours du §9.6 : si l'objet est déjà en corbeille, le seed ne récrit rien.

### 10.4 Ce que ce chapitre coûte aux preuves existantes, et pourquoi c'est légitime

Le contrat du seed change : quatre tracks deviennent **cinq**, six channels deviennent **huit**.
Plusieurs preuves figent ces comptes et deviennent rouges. Elles sont **révisées, aucune n'est
supprimée ni contournée**, et chacune porte son motif dans son propre fichier
(`docs/CloudWorker.md` §3.1) : ce n'est pas une preuve qui se trompe, c'est la règle qu'elle
constate qui a changé.

Les révisions **renforcent** plutôt qu'elles n'assouplissent : là où une preuve affirmait « quatre
tracks, dont un archivé », elle affirme désormais « cinq tracks, dont un archivé **et un en
corbeille** ». Un compte relâché en tolérance — « au moins quatre » — aurait rendu la preuve muette
sur ce que cette tranche ajoute.

### 10.4 bis L'affaire sous l'enfant vivant, et les deux niveaux qu'elle démontre

*Ajoutée par la cinquième tranche de `CRM-077`, celle de l'énumération
(`docs/SPEC-corbeille.md` §3.5).*

Le §10.1 annonçait cette affaire et disait pourquoi elle ne pouvait pas venir plus tôt : « une card
posée ici ne serait comptée par aucun écran ». L'énumération existe maintenant, son compte est donc
visible, et l'affaire est due.

| id | channel | étape | titre | état |
|---|---|---|---|---|
| `…0cf` | `…037` `dossiers-2023` | `negociation` | Reprise du dossier Marchand | **active** |

**Elle est le seul cas de garde à DEUX niveaux du seed, et c'est sa raison d'être.** La deuxième
tranche vérifie le channel **et** le track d'une affaire avant de la restaurer ; jusqu'ici, aucune
donnée ne portait la situation où le premier niveau est vivant et le second en corbeille. `…0cf` la
porte : son channel `…037` n'est pas en corbeille, son track `…025` l'est. Elle n'est pas elle-même en
corbeille — il n'y a donc rien à restaurer —, mais **l'y mettre puis l'en sortir** rend
`parent_en_corbeille` par le second niveau seul, ce qu'aucun autre objet du seed ne démontre.

**Elle donne à l'énumération son compte non nul.** Sans elle, le track `…025` énumérait « 1 channel »
et zéro affaire : la ligne des affaires étant omise quand son compte est nul
(`docs/SPEC-corbeille.md` §3.5), la composition des deux lignes ensemble n'aurait jamais été
démontrée sur la vraie base.

**Son étape est `negociation`, et ce choix est mesuré plutôt qu'esthétique.** `livre` était exclue :
`e2e/api/cards.spec.ts` pose comme préalable qu'après archivage de `…0cd` « plus aucune card ACTIVE »
n'occupe cette étape, et une seconde affaire livrée aurait rendu ce préalable faux. `perdu` était
exclue de son côté parce que son étape **exige** `motif-perte` : une affaire y naîtrait avec une fiche
incomplète, et le seed démontrerait un manque au lieu d'une affaire. `negociation` n'exige rien et ne
porte aucun compte figé hors de son propre channel.

**Ce qu'elle coûte, et les révisions sont des renforcements.** Le contrat passe de **14 à 15
affaires**, de **12 à 13 actives**, et les affaires occupent désormais **six** channels au lieu de
cinq. Les preuves qui figent ces comptes sont **révisées, aucune n'est supprimée ni contournée**, et
chacune porte son motif dans son fichier : `e2e/api/cards.spec.ts`, `e2e/api/timeline.spec.ts`,
`e2e/api/colonnes-protegees.spec.ts`, `scripts/verify-colonnes-protegees.sh`,
`scripts/verify-move-card.sh`, `scripts/verify-seed-demo.sh`, et l'annexe A de `docs/manual.md`, que
`scripts/verify-manual.sh` compare à la base.

**Deux comptes de l'annexe A étaient devenus faux DÈS la quatrième tranche, et cette tranche les
répare.** MESURÉ avant toute modification : le manuel disait « 3 tracks actifs » et « 5 channels
actifs » quand la base en portait **4** et **7**. La cause n'est pas un nombre périmé mais un
**libellé devenu ambigu** : les requêtes de `scripts/verify-manual.sh` ne connaissaient que
l'archivage, si bien qu'un objet en corbeille y était compté comme actif. Les deux requêtes excluent
désormais `deleted_at`, et deux grandeurs nouvelles — « Tracks en corbeille », « Channels en
corbeille » — rendent la corbeille visible dans l'inventaire au lieu de la fondre dans l'actif.

### 10.5 Preuves exigées

| # | Scénario | Attendu |
|---|---|---|
| 1 | Le track `…025` existe, en corbeille, `deleted_by` = `…011` | Conforme |
| 2 | Le channel `…038` existe, en corbeille, `deleted_by` = `…011` | Conforme |
| 3 | Le channel `…037` existe et porte `deleted_at` **nul** — l'enfant du §3.3 n'est pas horodaté | `deleted_at is null` |
| 4 | Restaurer `…038` avec le jeton de l'administratrice | Refus `parent_en_corbeille` (`P0001`) |
| 5 | Le seed est **rejouable** : second passage sans erreur | Cinq tracks, huit channels, `deleted_by` inchangés |
| 6 | Une dérive est rattrapée : `…025` restauré à la main, seed rejoué | `…025` de nouveau en corbeille, `deleted_by` = `…011` |
| 7 | L'affaire `…0cf` existe sous `…037`, active, à l'étape `negociation` | `deleted_at` et `archived_at` nuls |
| 8 | L'énumération du track `…025` avec le jeton de l'administratrice | **1 channel et 1 affaire** — l'enfant en corbeille n'est pas compté |
| 9 | Les objets en corbeille lus avec le jeton réel de l'administratrice, puis de la lectrice | **3** pour Camille, **0** pour Farida (§10.6) |

### 10.6 La rétention et la corbeille personnelle — dixième tranche

*`docs/SPEC-corbeille.md` §8.1, §8.4, §8.6 ; décisions 734 et 735.*

- **La date de corbeille est celle du serveur.** Le seed envoie toujours une valeur non nulle, dont seule la nullité
  compte : les trois objets prennent la date du passage du seed, et la card `Saisie erronée`, née en corbeille, celle
  de sa création. Un rejeu ne la déplace pas, le déclencheur la figeant tant que l'objet reste en corbeille.
- **La purge ne se démontre pas par le seed** : rien n'y a trente jours, et fabriquer une date ancienne serait la trace
  artificielle que `CLAUDE.md` §8 interdit. Sa preuve est pgTAP.
- **La visibilité, elle, est vérifiée** avec les jetons réels : Camille, administratrice, lit les trois objets en
  corbeille ; Farida, lectrice, qui n'en a retiré aucun, n'en lit aucun. Le seed échoue en le disant sinon.

## 11. Contacts et organisations — `CRM-060` tranches 1 et 4b

Le carnet de démonstration livré par la première tranche de `CRM-060`, section 8 novies bis de
`supabase/seed/apply-seed.sh`. Toutes les valeurs ci-dessous sont **le contrat opposable** au
code : `verify-seed.sh` (à venir) les mesure.

### 11.1 Ce que le seed pose

**TROIS organisations** — deux posées par la tranche 1, la troisième par la tranche 4b :

| Identifiant | Nom | Domaine | Site web | Contacts |
|---|---|---|---|---|
| `5eed…0081` | Sogexia | `sogexia.example` | `https://www.sogexia.example` | Léo Marchand |
| `5eed…0082` | Studio Meunier | *(aucun)* | *(aucun)* | Élise Fabre |
| `5eed…0083` | Comptoir Vasseur | `comptoir-vasseur.example` | *(aucun)* | **aucun** |

Une organisation sans domaine est le cas licite du §2.1 de `docs/SPEC-contacts.md` — l'unicité
partielle sur `lower(domain)` autorise plusieurs lignes à `NULL`.

**Les deux ajouts de la tranche 4b sont exigés par la fiche d'organisation**
(`docs/SPEC-contacts.md` §11.7), et chacun exerce un cas que le seed ne couvrait pas :

- **le `website` de Sogexia** est la seule donnée qui rende le **lien externe** du §11.5. Sans lui,
  ce lien n'est jamais rendu, et la capture ne le montre pas ;
- **Comptoir Vasseur, sans aucun contact**, est la seule qui exerce l'**état vide** de la liste de
  contacts de la fiche (§11.9, cas d). Sans elle, cet état n'est démontrable que contre une réponse
  substituée, ce que `CLAUDE.md` §8 proscrit. Depuis `CRM-114`, elle est aussi l'organisation que
  **seul l'onglet « Organisations »** rend atteignable, avec un compte de contacts à 0
  (`docs/SPEC-organisations.md` §6) : la vraie route `/rest/v1/organizations` la crée déjà, et
  `CRM-114` n'ajoute donc **aucune** organisation au seed. Les organisations que créent
  `e2e/ui/organisations.spec.ts` et `e2e/api/organisations.spec.ts` sont effacées par leurs
  scénarios.

**Aucun compteur figé n'est déplacé, et c'est MESURÉ** : le seed compare `organizations_count` à la
taille du tableau `ORGANIZATIONS_SEED` lui-même ; aucun `scripts/verify-*.sh` ne cite
`organizations` ; `e2e/api/contacts.spec.ts` crée ses **propres** organisations sondes et les
supprime. Le carnet, qui liste des **contacts**, garde ses trois lignes.

**Trois contacts** :

| Identifiant | Nom | Organisation | Email | Téléphone | Rôle |
|---|---|---|---|---|---|
| `5eed…0091` | Léo Marchand | Sogexia | `leo.marchand@sogexia.example` | *(aucun)* | Directeur achats |
| `5eed…0092` | Sophie Dupont | *(aucune)* | `sophie@dupont.test` | *(aucun)* | *(aucun)* |
| `5eed…0093` | Élise Fabre | Studio Meunier | *(aucun)* | `+33 6 12 34 56 78` | Cheffe d'atelier |

Trois cas licites, choisis pour éprouver la matrice des colonnes facultatives :
- avec email **et** organisation (Léo) ;
- avec email, **sans** organisation (Sophie) ;
- **sans** email, avec organisation et téléphone (Élise).

**Deux rattachements `card_contacts`** :

| Card | Contact | Rôle |
|---|---|---|
| `5eed…00c2` (Migration ERP Sogexia, `grands-comptes`) | Léo Marchand | `decideur` |
| `5eed…00c4` (Refonte intranet Ville de Lyon, `refonte`) | Sophie Dupont | `prescripteur` |

### 11.2 Un contrat mesurable pour la règle 3 du classement

**Léo Marchand est rattaché à EXACTEMENT UNE card active.** C'est l'état précis que la règle 3
du classement (`CRM-055`, tranche 2 de `CRM-060`, `docs/SPEC-mail-subsystem.md` §16) lira pour
suggérer une card. Le seed **vérifie** ce compte et **échoue** si un rejeu ou une future tranche
ajoute une seconde affaire à Léo : sans cette garde, la donnée exigée par la tranche 2 pourrait
dériver silencieusement.

### 11.3 Convergence

Les insertions passent par un `PUT ... eq.<id>` avec `Prefer: resolution=merge-duplicates`, et
les rattachements par un `POST /rest/v1/card_contacts` avec la même en-tête sur la clé primaire
`(card_id, contact_id)`. Le seed est **rejouable sans dédoublonnage** ; deux passages successifs
laissent `organizations = 2`, `contacts = 3`, `card_contacts = 2`, `leo_cards = 1`, mesuré.
*Révisé par `CRM-146` T3 (décision 51)* : `card_contacts = 2` se compte sur les rattachements des contacts de cette
section ; le §41 en ajoute trois autres, à des contacts importés.

### 11.4 Preuves exigées

| # | Scénario | Attendu |
|---|---|---|
| 1 | `select count(*) from public.organizations` | `2` |
| 2 | `select count(*) from public.contacts` | `3` |
| 3 | `select count(*) from public.card_contacts` | `2` |
| 4 | `select count(*) from public.card_contacts where contact_id = '5eed…0091'` | `1` — Léo sur exactement une card active |
| 5 | Second rejeu du seed | Aucune erreur, mêmes comptes |
| 6 | Un contact sans email et un contact avec email cohabitent dans le même workspace | Conforme, unicité partielle |
| 7 | Une organisation sans domaine et une avec cohabitent dans le même workspace | Conforme, unicité partielle |

## 12. Budgets et occurrences — `CRM-084` tranche 1

Section 8 quaterdecies du script. Les quatre budgets et les deux occurrences sont un **contrat
opposable** : `CRM-086` construira ses histogrammes dessus, et les déplacer déplacerait ses
captures.

### 12.1 Ce que le seed pose

| Identifiant | Track | Nom | Devise | Enveloppe | Récurrent | Clôturé | Seuil d'ancienneté |
|---|---|---|---|---|---|---|---|
| `…0000c1` | Conseil & IA | Prospection sortante | `EUR` | 12 000,00 | non | non | **30** |
| `…0000c2` | Studio web | Publicité 2026 | `EUR` | 24 000,00 | **oui** | non | **90** |
| `…0000c3` | Studio web | Salon du web 2025 | `EUR` | 8 000,00 | non | **oui** | *aucun* |
| `…0000c4` | Formation | Suisse romande | **`CHF`** | 15 000,00 | non | non | *aucun* |

| Identifiant | Budget | Libellé | Période | Enveloppe | Clôturée |
|---|---|---|---|---|---|
| `…0000d1` | Publicité 2026 | Janvier 2026 | 2026-01-01 → 2026-01-31 | 2 000,00 | **oui** |
| `…0000d2` | Publicité 2026 | Février 2026 | 2026-02-01 → 2026-02-28 | 2 500,00 | non |

**Chaque ligne existe pour une raison, et aucune n'est décorative.**

- **`Prospection sortante` vit sur un track fermé à la lectrice.** MESURÉ sur la pile :
  `app.can_read_track` rend faux à Farida pour « Conseil & IA », son droit fin `none` n'étant pas
  rouvert au niveau du TRACK par son `channel_members` sur « Prospection ». Sans ce budget, la
  règle de lecture du §3.1 de `docs/SPEC-costs.md` ne serait démontrable sur aucun écran : les
  trois profils verraient la même liste, et le cumul du §4.5 n'aurait jamais l'occasion de
  différer selon le lecteur.
- **`Publicité 2026` porte DEUX occurrences, dont une close.** C'est le seul jeu qui permette à
  `CRM-086` de rendre ses deux vues sur la MÊME donnée : agrégé dans la vue du track (§4.2),
  détaillé par occurrence dans sa fiche (§4.3). Avec une seule occurrence, les deux vues seraient
  indistinguables.
- **`Salon du web 2025` est clôturé**, donc absent de l'histogramme du track (§4.2) et masqué par
  défaut dans l'administration (§4.1). Sans lui, l'état « clôturé » serait documenté sans être
  démontrable, ce que `CLAUDE.md` §8 refuse.
- **`Suisse romande` est en `CHF`.** Le §4.5 impose un histogramme **par devise présente** ; un
  jeu entièrement en euros rendrait cette règle indémontrable et laisserait la contrainte
  `^[A-Z]{3}$` de la migration purement décorative.
- **LES TROIS ÉTATS DU SEUIL D'ANCIENNETÉ SONT PORTÉS, ET LES TROIS SONT NÉCESSAIRES — ajouté le
  2026-08-29, `docs/SPEC-costs.md` §2.1 bis.** Le seuil décide si la colonne « Ancienneté » de
  l'onglet « À saisir » passe en danger (`docs/DESIGN_SYSTEM.md` §5.31). « Prospection sortante »
  porte **30** et sa ligne sans réel est antidatée de 120 jours : c'est le seul cas où le signal
  s'allume. « Publicité 2026 » porte **90**, jamais franchi. « Salon du web 2025 » n'en porte
  **aucun** : sa ligne ne sera jamais signalée, fût-elle vieille de mille jours. Sans le troisième
  état, « aucun seuil » et « seuil non franchi » rendraient la même chose à l'écran, et une
  régression qui les confondrait passerait inaperçue.

### 12.1 bis L'antidatage d'une ligne de coût, et pourquoi ce n'est pas une trace fabriquée

**MESURÉ le 2026-08-29 : les trois lignes sans réel du seed ont ZÉRO jour d'ancienneté**, puisque
la section 8 *quindecies* les crée à l'exécution. Aucune ne franchirait donc jamais aucun seuil, et
la variante de danger serait livrée **indémontrable** — ce que `CLAUDE.md` §8 refuse.

« Prospection terrain » (`…0000e4`) naît donc à **J-120**, par un `created_at` explicite au `POST`,
accepté et **conservé tel quel** (mesuré le même jour). Le §8 de `CLAUDE.md` interdit de fabriquer
la trace d'un processus au lieu de l'exécuter ; ce n'est pas le cas ici : la ligne est réellement
créée par le vrai mécanisme d'insertion, et seule sa **date de naissance** est choisie — exactement
comme les deux clôtures du §12.2 choisissent la leur.

**La date est calculée à chaque exécution, jamais figée dans une constante.** Une date en dur
vieillirait toute seule et finirait par franchir les seuils que le jeu veut voir NON franchis : le
jeu de démonstration se dégraderait silencieusement avec le temps.

**Depuis la migration `0104` (`CRM-013`, INC-238 close, décision 687), seule la clé de service pose cette date** :
le jeton de l'administratrice reçoit `403` (`docs/SPEC-permissions-rls.md` §4.4.7). Le seed écrit les lignes de coût
sous la clé de service (`api`), et son antidatage est donc inchangé — mesuré le 2026-10-25, « Prospection terrain »
naît à J-120 sur la base migrée.

**Il n'y a PAS de « Mars 2026 », et c'est le contrat.** `docs/SPEC-costs.md` §2.2 interdit toute
génération automatique d'occurrences. Un mois sans occurrence est une information — il ne s'est
rien passé —, et un seed qui poserait douze mois vides la détruirait tout en donnant à croire que
le produit les engendre.

### 12.2 Les deux clôtures sont des GESTES

`Salon du web 2025` et `Janvier 2026` naissent **ouverts**, puis sont clôturés par un vrai `PATCH`,
exactement ce que l'administration des budgets enverra (§4.1). `CLAUDE.md` §8 interdit de fabriquer
la trace d'un processus au lieu de l'exécuter : une clôture posée à l'insertion ne prouverait pas
que la clôture fonctionne.

### 12.3 Convergence

Les insertions passent par un `POST` avec `Prefer: resolution=merge-duplicates` sur la clé
primaire, et les deux clôtures par un `PATCH` idempotent. Le seed est **rejouable sans
dédoublonnage** ; deux passages successifs laissent `budgets = 4` et `budget_occurrences = 2`,
mesuré. Un budget doté à la main pendant une session de développement est **rétabli au contrat**,
pas dupliqué.

### 12.4 Preuves exigées

Les deux premières sont exécutées **par le script lui-même**, avec des jetons obtenus par la vraie
route de connexion : un contrôle qui s'appuierait sur la clé de service ne prouverait rien, celle-ci
traversant la RLS.

| # | Scénario | Attendu |
|---|---|---|
| 1 | `GET /rest/v1/budgets` avec le jeton réel de la lectrice | **3** budgets sur 4 — « Prospection sortante » est absent |
| 2 | `POST /rest/v1/budgets` avec le jeton réel du business developer | **403** — il écrit les affaires du track, pas ses enveloppes |
| 3 | `select count(*) from public.budgets` | `4` |
| 4 | `select count(*) from public.budget_occurrences` | `2` |
| 5 | `select count(*) from public.budgets where closed_at is not null` | `1` |
| 6 | `select count(*) from public.budget_occurrences where closed_at is not null` | `1` |
| 7 | `select count(distinct currency) from public.budgets` | `2` — `EUR` et `CHF` |
| 8 | Second rejeu du seed | Aucune erreur, mêmes comptes, clôtures conservées |
| 9 | `GET /rest/v1/card_costs?actual_cost=is.null` avec le jeton réel du business developer, seuil et `created_at` embarqués | Les **trois** états exactement : `en-retard`, `dans-les-temps`, `sans-seuil` — exécutée **par le script lui-même** |

La preuve 9 est écrite dans le script plutôt que laissée à une preuve d'interface parce que ce
qu'elle garde est le **contrat du jeu de données** : si les trois états cessaient d'être portés,
l'onglet continuerait de s'afficher sans erreur et la variante de danger cesserait simplement d'être
démontrable. **Éprouvée par dégradation le 2026-08-29** : le seuil de « Prospection sortante » remis
à nul, le script s'arrête sur cette preuve (`rc=1`) et nomme les trois états attendus.

---

## 13. Les échéances suivent le calendrier — `CRM-061`

Écrit **avant toute ligne de code** de `CRM-061`, et **après mesure** sur la pile seedée le
2026-08-21. Ce chapitre est au `next_action_at` ce que le §9.12 est à `entered_step_at`, et il
naît du même défaut, constaté une seconde fois.

### 13.1 Le manque, mesuré et non supposé

Le §9 pose les échéances du contrat en **dates littérales** — `2026-08-07T14:00:00Z`,
`2026-08-25T09:00:00Z`, et ainsi de suite. Elles étaient justes le jour où le contrat a été écrit ;
le calendrier les défait ensuite, exactement comme il défaisait l'ancienneté avant le §9.12.

MESURÉ le 2026-08-21, base fraîchement seedée, sur les **26** affaires actives portant une échéance :

| Ce que la vue « Ma journée » aurait montré | Compte |
|---|---|
| **En retard** | 5 — aucune voulue, toutes rattrapées par le calendrier |
| **Aujourd'hui** | **0** |
| **À venir dans sept jours** | 1 |

La section centrale de l'écran — celle qui donne son nom à la vue — n'avait **aucune donnée pour
l'exercer**, et n'en aurait jamais eu : aucune date littérale ne tombe le jour où on la regarde. Le
§9 de `docs/SPEC-cards.md` annonçait pourtant que ces colonnes existent « sans quoi la vue *Ma
journée* et l'index du §2.8 seraient livrés sans aucune donnée pour les exercer ». La donnée était
là ; c'est sa **date** qui ne l'était plus.

### 13.2 Le remède : un DÉCALAGE unique, appliqué après l'écriture du contrat

Le contrat du §9 **n'est pas réécrit**. Ses dates littérales restent la référence lisible, et une
seule instruction les translate toutes du même intervalle :

```
next_action_at ← next_action_at + (date_trunc('day', now()) − date '2026-08-21')
```

`2026-08-21` est l'**ancre** du contrat : la journée pour laquelle ses dates ont été choisies. Le
jour de l'ancre, le décalage vaut zéro et rien ne bouge ; un mois plus tard il vaut trente et un
jours, et **toute la distribution est préservée à la journée près** — les écarts entre affaires,
l'ordre, les regroupements par channel, tout ce que le §9 décrit reste vrai.

**Pourquoi un décalage global et non une date relative par ligne.** Écrire chaque échéance en
« `now()` plus tant de jours » aurait rendu le contrat du §9 illisible — quarante lignes de tableau
dont aucune ne dit plus quand l'affaire est due par rapport aux autres — et aurait dispersé la règle
dans quarante endroits. Une translation unique laisse le contrat lisible et met la règle à un seul
endroit.

### 13.2 bis Le jour est celui du lecteur — INC-248, décision 592

**Mesuré le 2026-09-24 à 00:43 CEST.** La translation du §13.2 partait de `date_trunc('day', now())`,
c'est-à-dire du jour **UTC** de la base (`2026-09-23`), alors que l'écran range « En retard »,
« Aujourd'hui » et « À venir » selon le jour **local** du navigateur (`2026-09-24`,
`docs/SPEC-cards.md` §17.5). Chaque nuit, entre minuit local et minuit UTC — deux heures en heure
d'été française —, la section « Aujourd'hui » du jeu de démonstration était vide, et trois preuves
rougissaient.

**Arbitré par le responsable : le jour local fait foi.** La translation part du **début du jour
local** dans le fuseau du seed, et rejoue à partir de lui l'écart de chaque littéral au minuit UTC de
l'ancre :

```
début_du_jour_local ← date_trunc('day', now() at time zone F) at time zone F
next_action_at      ← début_du_jour_local + (next_action_at − timestamptz '2026-08-21 00:00:00+00')
```

- **`F` est le fuseau du seed** : la variable `TZ` si elle est posée, sinon le fuseau de l'hôte
  (`/etc/localtime`), sinon `UTC`. Le seed s'exécute sur l'hôte, là où tourne le navigateur des
  preuves et du développeur ; un fuseau que PostgreSQL ne reconnaît pas fait échouer le seed.
- **L'écart est mesuré depuis le minuit UTC de l'ancre, et rejoué depuis le minuit LOCAL du jour** :
  les littéraux du §9 sont écrits en UTC, et une simple translation d'un nombre entier de jours
  laisserait « aujourd'hui 09:00 UTC » tomber la veille dans un fuseau à onze heures de retard. Ainsi
  la distribution du contrat se retrouve **telle quelle au regard des jours locaux**, dans n'importe
  quel fuseau. Contrepartie assumée : en heure française, les heures affichées glissent du décalage
  horaire — `09:00 UTC` devient `09:00` locale.
- **Les contrôles du §13.5 emploient les mêmes bornes locales**, comme l'écran ; le seed et
  `scripts/verify-ma-journee.sh` cessent de compter en jour UTC.
- **Preuve, sans attendre la nuit** : le seed appliqué sous un fuseau dont le jour local ne contient
  pas l'échéance « aujourd'hui » de l'ancien seed — 09:00 UTC —, et les preuves de « Ma journée »
  rejouées sous ce même fuseau, doivent rendre les trois sections. `Pacific/Kiritimati` (UTC+14) à
  partir de 10 h UTC, `Pacific/Gambier` (UTC−9) avant 9 h UTC ; entre les deux, aucun fuseau ne
  discrimine et la preuve est déclarée ignorée. MESURÉ le 2026-09-24 à 08:25 UTC : ancien seed sous
  `Pacific/Gambier`, l'écran rend **2** sections ; nouveau seed, **3**, et la route aussi.
  `Pacific/Pago_Pago`, d'abord retenu, ne distingue rien : 09:00 UTC y tombe la veille à 22:00, dans
  le jour local.

### 13.3 Convergence, et l'ordre qui la porte

L'instruction est **convergente**, et c'est l'ordre des sections qui le garantit : la section 8 ter
et ses suivantes réécrivent `next_action_at` depuis les **littéraux** du contrat à chaque passage
(`Prefer: resolution=merge-duplicates`, colonne envoyée y compris nulle, §9.2). La translation part
donc toujours de la valeur littérale, jamais de la valeur déjà translatée : **deux rejeux successifs
laissent la même base**, et non une base décalée deux fois.

Le décalage est appliqué **après** toutes les sections qui écrivent des cards, et **après** le
sommeil de démonstration de la section 8 duodecies : le contrôle de la ligne *e* du §13.5 lit
`snoozed_until`, qui n'est posée que là. Les deux sections sont par ailleurs indépendantes — le
sommeil ne lit aucune échéance, et la translation n'écrit aucun sommeil.

L'écriture passe par la **clé de service**, comme au §9.12.3 : `next_action_at` est ouverte à
`authenticated` (`CRM-013`), mais le seed n'a pas à se connecter pour poser un état de
démonstration.

### 13.4 Trois échéances du contrat sont RÉVISÉES, et chacune a son motif

Le décalage préserve la distribution ; il ne crée pas ce qu'elle ne contient pas. Le contrat du §9
ne portait **aucune** échéance le jour de l'ancre, et aucune échéance proche appartenant à
l'administratrice — les deux manques du §13.1. Trois lignes sont donc révisées, et **seulement**
trois :

| Affaire | Avant | Après | Ce qu'elle démontre |
|---|---|---|---|
| `…0c7` « Formation Data & IA — promo 2026 » | `2026-08-10T08:00:00Z` | `2026-08-21T09:00:00Z` | la section **Aujourd'hui**, qui n'avait aucune donnée. Responsable : Camille Aubert |
| `…d008` « Hébergement infogéré — Éditions Bertrand » | `2026-09-15T11:00:00Z` | `2026-08-24T11:00:00Z` | la section **À venir** pour Camille Aubert, dont aucune affaire ne tombait dans l'horizon de sept jours |
| *(inchangée)* `…0c3` « Audit sécurité applicative » | `2026-08-07T14:00:00Z` | — | la section **En retard**, quatorze jours avant l'ancre. C'est déjà la card que le §9.12 vieillit dans son étape : une seule affaire porte les deux retards, et ce n'est pas une coïncidence — c'est la même affaire négligée |

**Ce que ces trois révisions ne changent pas** : ni le channel, ni l'étape, ni le responsable, ni le
montant, ni la position d'aucune affaire. Aucune preuve du dépôt n'assortit d'assertion à ces deux
échéances — vérifié fichier par fichier avant la révision.

### 13.5 Contrat, mesurable en base

Quel que soit le jour où le seed s'applique, et pour l'administratrice `…011` :

| # | Ce qui doit être vrai | Vérifié par |
|---|---|---|
| a | **Au moins une** affaire active, non endormie, dont elle est responsable, a une échéance **strictement antérieure** au début du jour courant — **local**, §13.2 bis | le seed lui-même |
| b | **Au moins une**, dans le **jour courant** local | le seed lui-même |
| c | **Au moins une**, entre demain et l'horizon de sept jours | le seed lui-même |
| d | La portée « tout l'espace de travail » rend **strictement plus** de lignes que « mes affaires » | le seed lui-même |
| e | **Exactement une** affaire endormie porte une échéance dans l'horizon — `…0ca` « Cadrage data — Groupe Vallier » | le seed lui-même |
| f | Un second rejeu laisse les mêmes échéances, à la seconde près | rejeu |

Le seed **échoue** si l'un de ces contrôles n'est pas tenu : un jeu de démonstration qui ne
démontre plus est un contrat rompu, pas un détail cosmétique (`CLAUDE.md` §8).

### 13.6 Ce que ce chapitre ne fait pas

- Il **ne touche à aucune autre colonne de date** : `created_at`, `entered_step_at`, `archived_at`,
  `deleted_at` et `snoozed_until` gardent leurs règles, écrites ailleurs.
- Il **n'invente aucune affaire**. Les quarante et une cards du seed restent les mêmes, aux trois
  échéances révisées près.
- Il **ne rend pas les dates du §9 fausses**. Elles restent le contrat lisible ; le décalage est
  une translation, pas une réécriture.

## 14. Modèles d'email — `CRM-063` tranche 1

Unité : `CRM-063`. Spécification de l'objet : `docs/SPEC-modeles-emails.md` §2.8.
Section du script : `supabase/seed/apply-seed.sh`, « 8 sexdecies ».

### 14.1 Ce que le seed pose

**Deux modèles**, et deux suffisent parce qu'ils sont **différents par construction** — le compte
n'est pas le contrat, la différence l'est.

| Identifiant | Nom | Objet | Ce que ce modèle démontre, et lui seul |
|---|---|---|---|
| `7e11a7e0-…001` | Relance sans réponse | `Où en est {{card.title}} ?` | des variables dans l'**objet** ET dans le corps, dont une **pouvant être nulle** (`{{card.amount}}`) : le cas que le rendu de la tranche 2 devra trancher |
| `7e11a7e0-…002` | Prise de contact | texte fixe | des variables dans le **corps seul** : sans lui, une contrainte posée sur le seul `subject` passerait tous les contrôles |

Les deux portent `created_by` = Camille Aubert, **explicitement**. La colonne est une trace
qu'aucune politique ne lit (`docs/SPEC-modeles-emails.md` §2.7 point 14) ; la laisser nulle rendrait
indémontrable l'écran de la tranche 2, qui affichera l'auteur.

### 14.2 Les deux modèles sont créés PAR LE PRODUIT

`api_admin`, c'est-à-dire la route REST avec le **jeton réel de l'administratrice** — jamais un
`INSERT` direct, jamais la clé de service. `CLAUDE.md` §8 l'exige, et ce chemin a ici une vertu de
plus : il **exerce** la politique d'insertion du §2.6. Un seed qui passerait par `service_role`
resterait vert même si cette politique était cassée.

### 14.3 Convergence

`resolution=merge-duplicates` sur des identifiants **stables** : un rejeu ne duplique rien. Le
script relit ensuite le compte et **échoue** s'il diffère de deux — la garde des identités
sortantes, transposée.

Deux gardes supplémentaires portent sur ce que le jeu doit **démontrer**, et non sur son compte :
l'objet du premier modèle doit porter une variable, celui du second ne doit pas en porter. Un jeu
qui perdrait cette différence laisserait passer une validation posée sur une seule colonne.

### 14.4 Preuves exigées

- `supabase/tests/0053_modeles_emails.test.sql` : la suite pose ses propres fixtures et rend le
  seed **intact** par son `rollback` ;
- `e2e/api/modeles-emails.spec.ts` : les quatorze lignes du contrat d'API, et le seed constaté
  **intact** en fin de suite ;
- `scripts/verify-modeles-emails.sh` : le verdict unique de la tranche.

## 15. Les surcharges de probabilité — `CRM-066` tranche 2 c

Le seed pose les **deux** surcharges sans lesquelles la résolution de la probabilité effective
(`docs/SPEC-analytique.md` §3) n'est exercée qu'à son niveau le moins spécifique.

### 15.1 Ce que le jeu porte

| Niveau | Objet | Valeur | Section du script |
|---|---|---|---|
| 3 — le catalogue | nœud `negociation` | 50 % | 5, tableau `NOEUDS` |
| 2 — l'étape | étape 3 du workflow par défaut, `…063` | **65 %** | 6, tableau `ETAPES` |
| 1 — l'affaire | `…0cf` « Reprise du dossier Marchand » | **30 %** | 8 duodecies ter, tableau `SURCHARGES_PROBABILITE` |

**Les trois valeurs s'encadrent — 30 < 50 < 65 —, et c'est une contrainte, pas un goût.** Trois
nombres distincts ne suffisent pas : s'ils croissaient du moins spécifique au plus spécifique, un
`greatest` rendrait exactement le même résultat que « le plus spécifique gagne ». Avec cet
encadrement, chaque résolution fausse rend un nombre différent — 50 pour un `coalesce` écrit à
l'envers, 65 pour un `greatest`, et 50 sur les huit autres affaires du nœud pour un `least`.

**L'affaire est SEULE de son channel à ce nœud.** `dossiers-2023` ne porte qu'elle en négociation,
si bien que la ligne de l'entonnoir qui la porte est exactement 22 000,00 × 30 % = 6 600,00. Le
même isolement sert « Cadrage data » aux lignes *k*, *m* et *n* du contrat d'API.

### 15.2 Deux chemins d'écriture, et le motif de chacun

La surcharge d'étape est déclarée **dans le contrat des étapes** (§2.8), et non posée par un
`PATCH` ultérieur : la copie du workflow (§2.9) recopie `probability_override` et la version publiée
photographie la composition. Une écriture postérieure ferait diverger un seed appliqué à froid d'un
seed rejoué — la copie et la version porteraient l'ancienne valeur. MESURÉ à froid : la copie de
`conseil-ia` porte bien 65 %, et `workflow_derivations.source_modified_since_copy` reste **faux**.

La surcharge d'affaire, elle, a sa propre section : la porter dans le contrat des cards obligerait à
ajouter une treizième colonne aux **quarante et une** lignes des trois tableaux de cards pour une
valeur qu'une seule d'entre elles porte, et à toucher deux chemins d'écriture étrangers à la tranche
(`CLAUDE.md` §1). La section suit l'idiome du sommeil (§9.12 et suivantes) : un petit contrat, une
écriture par le **jeton réel de l'administratrice** — la migration 14 accorde
`update (probability_override)` à `authenticated`, et le seed exerce donc le privilège tel qu'un
membre l'a.

### 15.3 Convergence

La valeur déclarée est fixe : la réécrire à chaque passage est idempotent, et `probability_override`
n'est **pas** une colonne surveillée par le trigger de la migration 16 — aucun événement de fil
n'est produit. Une seconde écriture ramène en outre la colonne à `null` sur toute affaire qui la
porterait **sans être déclarée** : le seed est un contrat opposable, et il doit ramener la ligne à
son état déclaré y compris pour effacer. Le compte de ce qu'elle efface est **dit**, jamais supposé.

### 15.4 Preuves exigées

- `supabase/tests/0068_entonnoir_conversion.test.sql`, groupe **6 bis** : les trois niveaux lus
  **sans écriture**, l'affaire qui l'emporte, une autre affaire de la même étape qui prend celle de
  l'étape, et le total du nœud ;
- `e2e/api/analytique.spec.ts`, ligne ***q*** du contrat : les mêmes trois nombres par la vraie
  route, en lecture seule ;
- `scripts/verify-analytique.sh`, contrôle **8** : les valeurs lues **en base** et non dans le seed,
  leur encadrement, la dégradation de la **donnée** — la surcharge retirée, la suite pgTAP doit
  rougir —, la restauration constatée, et la déclaration des deux surcharges dans le script.

## 16. Une suggestion de l'assistant IA, en revue — `CRM-097` tranche T2

*Écrit le 2026-10-03 avec la section qui la pose (décision 618, `docs/SPEC-ia.md` §12.8).* Sans elle, l'éditeur de
workflows s'ouvrirait sans suggestion à relire, et la liste « Suggestions de l'IA en revue » (`docs/DESIGN_SYSTEM.md`
§5.52) ne serait jamais montrée par le jeu de démonstration.

### 16.1 Ce que le jeu porte

Une suggestion de **création de workflow**, statut `in_review`, demandée par l'administratrice : « Un cycle pour une
agence web : prise de contact, maquette et devis, puis gagné ou perdu. Un budget en euros, exigé pour signer, et le
type de site. » Sa révision 1, d'origine `ai`, est la proposition `valid` du simulateur — quatre nœuds proposés,
quatre étapes, quatre transitions, deux champs, une règle, une exigence —, **sans défaut**. Section du script :
**8 octodecies**.

### 16.2 Le vrai chemin, et pourquoi le simulateur

La suggestion n'est **jamais** écrite en SQL : une révision « du modèle » insérée à la main serait une trace fabriquée
d'un processus réel (`CLAUDE.md` §8). L'administratrice appelle la fonction `ai` avec son **jeton réel** ; la fonction
écrit la suggestion sous la RLS, la révision avec la clé de service, et la base en calcule les défauts. Le modèle est
le simulateur (`docs/SPEC-ia.md` §11.6) : le seul déterministe, et le seul qu'un seed puisse appeler. **Le seed le
vérifie avant d'écrire** — le scénario `key_rejected` ne se lit que par le simulateur ; hors développement, l'en-tête
serait ignoré et le vrai serveur appelé, et le seed s'arrête plutôt.

### 16.3 Convergence

Une suggestion **en revue** portant cette demande existe déjà : rien n'est écrit (mesuré au second passage, « déjà
présente »). Une suggestion acceptée ou abandonnée à la main ne compte pas : le passage suivant en recrée une en revue.
Les preuves de l'API et de l'interface créent leurs **propres** suggestions, préfixées, et ne décident jamais celle du
seed.

### 16 bis. Une suggestion qui fait évoluer le workflow par défaut, en revue — `CRM-097` tranche T3

*Écrit le 2026-10-03, avant la section qui la pose (décision 620, `docs/SPEC-ia.md` §13).* Sans elle, la liste
« Suggestions de l'IA pour ce workflow », le différentiel et le bloc « Où vont les affaires des étapes retirées »
(`docs/DESIGN_SYSTEM.md` §5.53) ne seraient jamais montrés par le jeu de démonstration.

- **Ce que le jeu porte** : une suggestion de portée `etapes` sur le workflow par défaut, statut `in_review`, demandée
  par l'administratrice : « Remplacer la relance par une qualification des besoins, sans perdre les affaires en
  cours. » Sa révision 1, d'origine `ai`, est la cible du scénario `modification` du simulateur : la deuxième étape —
  la relance — retirée avec ce qui la vise, l'étape « qualification-ia » ajoutée, `remappages` vide. La relance
  portant des affaires, la base relève **un** défaut, `remapping_required` : c'est ce qui rend le bloc des affaires visible.
  Section du script : **8 novodecies**.
- **Le vrai chemin** : celui du §16.2, la portée et le workflow en plus, avec la même vérification du simulateur.
- **Convergence** : celle du §16.3, sur la demande et le workflow. **Elle n'est jamais acceptée par une preuve** : une
  acceptation retirerait la relance du workflow par défaut et déplacerait ses affaires, que toutes les autres preuves
  lisent. Les preuves de T3 travaillent sur des workflows jetables.

### 16 ter. Une suggestion sur le catalogue du seed, en revue — `CRM-113` tranche T3

*Écrit le 2026-10-24, avant la section qui la pose (`docs/SPEC-ia.md` §14.8, décision 677).* Sans elle, ni le nom d'une
étape visant un nœud du catalogue, ni « Utiliser le nœud du catalogue » qui garde le nom, ni le défaut `native_field`
(`docs/DESIGN_SYSTEM.md` §5.52 bis) ne seraient montrés par le jeu de démonstration.

- **Ce que le jeu porte** : une suggestion de création (`workflow`), statut `in_review`, demandée par l'administratrice :
  « Un cycle de vente accompagné : premier contact, discussion commerciale, puis livré ou perdu. Le montant et la
  source du contact. » Sa révision 1, d'origine `ai`, est la proposition du scénario `catalog` du simulateur :
  l'étape « prospection » du catalogue sous le nom « Premier contact » à 15 %, le nœud « negociation » redéclaré sous le
  libellé « Discussion commerciale », un champ `montant`. La base relève **deux** défauts, `node_already_in_catalog` et
  `native_field`. Section du script : **8 novodecies bis**.
- **Le vrai chemin** : celui du §16.2, avec la même vérification du simulateur et la relecture des deux défauts.
- **Convergence** : celle du §16.3, sur la demande. Une preuve qui l'accepte la travaille sur une copie : elle crée sa
  propre suggestion du même scénario (`e2e/ui/ia-generateur.spec.ts`).

## 17. Le temps et le coût du personnel — `CRM-098` tranche T4

*Écrit le 2026-10-11 avec la section `8 vicies` de `supabase/seed/apply-seed.sh` ; contrat : `docs/SPEC-temps.md` §8.*

### 17.1 Ce que le jeu porte

| Personne | Coût par quart | Temps |
|---|---|---|
| Camille (administratrice) | 140,00 EUR depuis J−120 | les lundis et jeudis des quatre dernières semaines, une journée pleine sur le track « Studio web » |
| Driss (business developer) | 120,00 EUR depuis J−120 ; **135,00 EUR programmée à J+30** | chaque jour ouvré des quatre dernières semaines : 2 quarts sur l'affaire « Refonte intranet Ville de Lyon », 1 sur le channel « Maintenance », 1 sur le track « Conseil & IA » ; **le mercredi d'il y a deux semaines en heures**, sur cinq cibles (4 × 1 h 30 et 1 h) |
| Farida (lectrice) | **aucun** — son temps est « non valorisé » | chaque jour ouvré des deux dernières semaines : 2 quarts sur le channel « Prospection » (rouvert à elle), 1 sur l'affaire « Assistant IA support — Nordis » |

Seuls les jours **antérieurs** au jour d'exécution reçoivent du temps : la semaine en cours reste saisissable à la
démonstration. Chaque journée fait exactement 7 heures.

### 17.2 Le vrai chemin

Les versions sont créées par la route REST **avec le jeton réel de l'administratrice** ; le temps de chacun **avec son
propre jeton** — la RLS, le plafond, la cible lisible et l'auteur retenu sont ceux de l'application. Des jetons frais
sont obtenus pour la section : le jeton interne vit 300 s.

### 17.3 Convergence

Une version n'est créée que pour qui n'a pas déjà la sienne (en vigueur, ou programmée). Le temps n'est saisi que si
l'espace n'en porte aucun : un rejeu un autre jour ne double rien et ne déplace rien.

### 17.4 Ce que les preuves en attendent

Les preuves de `CRM-098` travaillent **hors de toute fenêtre du seed** — semaines de juin et juillet 2025, versions et
temps en 2099 — : une version en vigueur ne se retire jamais, et le jeu ne doit pas croiser leurs données. La suite
pgTAP `0082` retire le temps et les versions du seed au début de sa transaction, déclencheurs suspendus, et les rend au
`rollback`.

### 17.5 La bande de la fiche — `CRM-106` (décision 630)

Rien n'est ajouté au jeu : la semaine en cours reste saisissable (§17.1), et l'affaire « Refonte intranet Ville de
Lyon » porte les quarts de Driss sur les jours ouvrés déjà passés de la semaine — sa fiche montre une bande en partie
remplie, un pied qui compte les autres cibles du jour et une journée pleine. L'affaire « Assistant IA support —
Nordis » démontre la bande de la lectrice. Les preuves de `CRM-106` travaillent hors de toute fenêtre du seed, comme
celles de `CRM-098` (§17.4).

## 18. Plusieurs réels par ligne de coût — `CRM-099` tranche T2

*Écrit le 2026-10-11 avec la révision de la section `8 quindecies` de `supabase/seed/apply-seed.sh` ; contrat :
`docs/SPEC-costs.md` §2.3 bis.*

Les lignes de coût du jeu sont créées sans réel ; leurs réels passent par `card_cost_actuals`. Trois états sont portés :

| Ligne | Réels | État |
|---|---|---|
| « Achat d'espace » | 500,00 puis 380,00 | **soldée** — elle quitte l'onglet « À saisir » ; son réel, 880,00, garde l'histogramme de « Publicité 2026 » inchangé |
| « Production » | 375,00, saisi par le **commercial**, avec son jeton, **après** la clôture de « Salon du web 2025 » | **ouverte** — elle reste dans l'onglet, « Déjà saisi » 375 |
| « Publicité », « Prospection terrain », « Impression plaquettes » | aucun | ouvertes, réel inconnu |

L'onglet « À saisir » rend donc quatre lignes au commercial, dont deux sur le budget clôturé ; le seed le vérifie avec
les jetons réels. **Convergence** : une ligne qui porte déjà des réels n'en reçoit pas d'autres, et le soldé n'est posé
que sur une ligne ouverte. Une base antérieure à `0088` garde le réel repris par la migration — un seul réel de 880
pour « Achat d'espace » — : seule une base recréée porte les deux réels.

## 19. Le superadministrateur de la plateforme — `CRM-101` tranche T4

*Écrit le 2026-10-20 avec la section `8 unvicies` de `supabase/seed/apply-seed.sh` ; contrat :
`docs/SPEC-plateforme.md` §3 et §8.*

### 19.1 Ce que le jeu porte

Une quatrième personne, **Sabine Plateforme** (`plateforme@p2enjoy.test`, `5eed0000-0000-4000-8000-000000000018`),
**superadministratrice** de la plateforme et **membre d'aucun espace**. Son profil est né de son amorçage, et le
journal de la plateforme porte l'entrée « Superadministrateur amorcé ».

**Aucun espace de plus.** Le jeu garde son unique espace « P2Enjoy SAS », sur lequel reposent de nombreuses preuves
(`docs/SPEC-plateforme.md` §8, pour la liste mesurée).

### 19.2 Le vrai chemin

Le seed **se connecte** comme Sabine par la vraie page du SSO de développement (`sso_jeton_interne`). La fonction
`session`, qui reçoit `CRM_INITIAL_SUPERADMINS` de l'overlay de développement, amorce le drapeau avant l'admission.
Le seed ne pose aucune ligne lui-même : il **constate** par `public.is_superadmin()`, sous le jeton de Sabine, que le
drapeau est posé, et s'arrête en nommant la cause sinon.

### 19.3 Convergence

Une seconde connexion n'amorce plus rien : la table n'est plus vide.

### 19.4 Ce que les preuves en attendent

- **`0003_seed_socle`** compte **quatre** profils `5eed…`, dont **trois** membres, et vérifie que Sabine est la seule
  superadministratrice.
- **`0084_plateforme`** vide `superadmins` dans sa transaction, l'annule à la fin, et ne lit que les entrées du
  journal nées dans cette transaction.
- **`e2e/api/plateforme.spec.ts`** relève les drapeaux qu'il trouve et les rend tels quels.


## 20. Les descriptions des tracks, des channels et des affaires — `CRM-105` (décision 629)

*Écrit le 2026-10-21, avant le code.* L'infobulle de description (`docs/DESIGN_SYSTEM.md` §5.58) n'est démontrable que
si des objets en portent une, et sa branche contraire — aucune infobulle, l'élément rendu comme avant — que si d'autres
n'en portent pas. Jusqu'ici aucun track, aucun channel, aucune affaire du seed ne portait de description.

### 20.1 Ce que le jeu porte

| Objet | Identifiant | Description |
|---|---|---|
| track `conseil-ia` | `…021` | « Missions de conseil et de mise en œuvre de l'intelligence artificielle : diagnostic, prototype, déploiement. » |
| track `studio-web` | `…022` | « Conception, développement et maintenance de sites et d'applications web. » |
| channel `prospection` | `…031` | « Premiers contacts et pistes à qualifier avant toute proposition chiffrée. » |
| channel `grands-comptes` | `…032` | « Clients stratégiques suivis par un interlocuteur dédié, sur des cycles de décision longs. » |
| channel `maintenance` | `…035` | « Contrats récurrents de support et d'évolution des applications livrées. » |
| affaire « Migration ERP Sogexia » | `…0c2` | deux lignes : la bascule de progiciel, puis la décision attendue — un **retour à la ligne** démontré |
| affaire « Socle analytique — Vertuo » | `…0cd` | une phrase |
| affaire « Renouvellement TMA — Clinique Saint-Ambroise » | `…d002` | trois paragraphes, 549 caractères — la **donnée longue** de l'infobulle |

Sans description, et c'est voulu : le track `formation`, les channels `refonte`, `inter-entreprises`, et toutes les
autres affaires — dont `…0c1` et `…0c3`, que les preuves d'API supposent nulles (`e2e/api/colonnes-protegees.spec.ts`,
`e2e/api/move-card.spec.ts`), et `…d001`, dont la preuve du titre long lit le `title` du lien
(`e2e/ui/liste-cards.spec.ts`).

**Les descriptions tiennent hors des termes des preuves de recherche.** `cards.search_tsv` indexe la description
(`docs/SPEC-cards.md` §2.7) : aucune des trois descriptions d'affaire ne contient « audit », « astreinte », « refonte »,
« vitrine », « gabarit », « candidature », « sécurité », « histor », « Sogexia », « Élise », « plafondier », ni un mot
qu'un de ces termes préfixe. Les descriptions de track et de channel ne sont indexées par aucune recherche.

### 20.2 Le vrai chemin

Les descriptions entrent par les écritures déjà émises par le seed — l'`upsert` REST des sections 3, 4, 8 ter et 8 ter bis
—, comme toute autre colonne de ces lignes. Aucune écriture de plus.

### 20.3 Convergence

**Chaque** track, channel et affaire posé par le seed envoie sa colonne `description` : la valeur déclarée, ou `null`.
Une description saisie à la main pendant une session de développement est donc ramenée au contrat au rejeu suivant —
la règle déjà tenue par `owner_id`, `amount` et `next_action` (section 8 ter).

### 20.4 Ce que les preuves en attendent

- **`e2e/ui/infobulle-description.spec.ts`** survole et atteint au clavier la pilule `conseil-ia`, l'onglet
  `grands-comptes`, la carte et la ligne de `…0c2`, et la ligne de `…d002` ; il constate l'absence d'infobulle sur
  `formation` et sur `…0c1`.
- **`e2e/api/board.spec.ts`** et **`e2e/api/liste-cards.spec.ts`** lisent la description de `…0c2` par les colonnes du
  produit, et `null` pour `…0c1`.

## 21. Les recettes et la rentabilité — `CRM-108` (décision 632)

*Écrit le 2026-10-23, avant le code ; contrat : `docs/SPEC-recettes.md` §8. La section du script s'écrit avec la tranche
T5.*

### 21.1 Ce que le jeu porte

| Affaire | État | Lignes de recette (prévu → réels) | Ce que la rentabilité montre |
|---|---|---|---|
| `…0cd` « Socle analytique — Vertuo » | gagnée (`livre`), active — la seule affaire gagnée active du jeu | « Acompte 30 % » 63 000 → 63 000, **soldée** ; « Solde » 147 000 → 100 000, ouverte | **rentable** : aucune ligne de coût, aucun temps ; marge réelle 163 000, taux 100,0 % |
| `…0c4` « Refonte intranet Ville de Lyon » | en cours | « Lot 1 — conception » 20 000 → 4 000 ; « Lot 2 — réalisation » 52 000, **aucun réel** | **déficitaire et partielle** : ses coûts « Publicité » (sans réel) et « Production » (375), et les 2 quarts par jour de Driss |
| `…0cc` « Portail adhérents — MGEN Loire » | en cours | « Frais de mise en service » 1 500, **soldée sans réel** | une recette réelle à **0** — « finalement rien encaissé » — à côté de « Achat d'espace » (880) |
| `…0c7` « Formation Data & IA — promo 2026 » | en cours | « Convention » 28 000 CHF → 14 000 CHF | des montants en **CHF** sur l'écran « Rentabilité » ; avec sa ligne de coût « Prospection terrain » sur le budget EUR « Prospection sortante » (§18), c'est **l'affaire à plusieurs devises** du jeu : une balance CHF et une balance EUR sur une seule ligne, taux vide (`CRM-126`, décision 810) |
| `…0cb` « Assistant IA support — Nordis » | en cours | **aucune** | paraît par le seul temps de Farida, **non valorisé** : marge partielle, mention « temps non valorisé » |

Les réels portent des dates **antérieures** au jour d'exécution, réparties sur les deux derniers mois, pour qu'une
période choisie sur l'écran en retienne une partie et pas l'autre. Les lignes non soldées — « Solde », « Lot 1 »,
« Lot 2 », « Convention » — peuplent l'onglet « À saisir ».

### 21.2 Le vrai chemin

Les lignes et les réels sont créés par `POST /rest/v1/card_revenues` et `POST /rest/v1/card_revenue_actuals`, le soldé
par `PATCH … settled_at`, **sous le jeton du business developer** pour les affaires qu'il écrit et de
**l'administratrice** pour les autres — jamais par la clé de service. Le seed **constate** ensuite, sous le jeton de
l'administratrice, que `rentabilite_affaires()` rend les cinq affaires, et sous celui du business developer qu'elle
refuse en `42501` ; il s'arrête en nommant la cause sinon.

### 21.3 Convergence

Une ligne se reconnaît à son affaire et à sa nature : une ligne déjà présente n'est pas recréée, une ligne qui porte
déjà des réels n'en reçoit pas d'autres, et le soldé n'est posé que sur une ligne ouverte — la règle du §18.

### 21.4 Ce que les preuves en attendent

- **`0087_recettes`** (pgTAP) pose ses propres données dans sa transaction et ne dépend pas de ces lignes.
- **`e2e/api/recettes.spec.ts`** et **`e2e/ui/rentabilite.spec.ts`** lisent les cinq affaires ci-dessus par leurs
  identifiants stables.
- **Le connecteur** : la matrice de démonstration (`docs/SPEC-mcp.md` §12) ouvre `recettes:consulter`,
  `recettes:ajouter`, `budgets:consulter` et `temps:consulter` au business developer sur l'espace du jeu, pour que ses
  outils soient visibles et que le refus du rapport par le CRM (`42501`, matrice ouverte) soit démontrable.

## 22. Le connecteur MCP : comptes, matrice et journal — `CRM-103` tranche T3

*Écrit le 2026-10-23, avant le code de la section du script ; contrat : `docs/SPEC-mcp.md` §8 et §12. Il complète la
matrice du business developer posée par `CRM-108` (§21.4), sans la toucher.*

### 22.1 Ce que le jeu porte

| Personne | Matrice sur « P2Enjoy SAS » | Venue au connecteur | Ce que l'administration du connecteur montre |
|---|---|---|---|
| **Farida Nowak** (lectrice) | **aucune** | une connexion refusée | le compte **en attente** : la page « Droits en attente », un compte au registre, « 0 » espace ouvert |
| **Camille Aubert** (administratrice) | `recettes:consulter` **seule** | connectée, deux appels | la **lecture** : la liste des espaces et les lignes de recette d'une affaire (`ok`) ; le rapport de rentabilité est **absent de ses outils**, car il exige aussi `budgets` et `temps` — l'administratrice le lirait pourtant dans le CRM |
| **Driss Lemoine** (business developer) | celle du §21.4, inchangée (`recettes` consulter et ajouter, `budgets` et `temps` consulter) | connecté, deux appels | les lignes de recette d'une affaire (`ok`) ; le rapport **refusé par le CRM** (`crm_denied`, `42501` `rentabilite_reservee`), matrice ouverte |
| **Sabine Plateforme** (superadministratrice) | — | **jamais** | sa fiche dit « Jamais connecté au connecteur » et « Franchit la matrice » |

**Aucun `matrix_denied` au seed** (constaté le 2026-10-23 sur la pile). Un outil que la matrice ferme est
**invisible**, cases `aussi` comprises : l'appeler rend « outil inconnu », sans ligne au journal. Un refus de la matrice
exige un outil ouvert dans un espace et appelé sur un autre, et le jeu n'a qu'un espace (§19.1). Ce refus est prouvé par
`mcp/tests/test_politique.py`, avec deux espaces simulés. Le filtre « Refus de la matrice » du journal montre donc
l'état vide de son filtre.

L'exploitante (`admin` LeLabs, sans profil) n'est pas connectée par le seed. Les preuves qui la connectent l'inscrivent au
registre, et la liste la montre alors avec la mention « Sans profil dans le CRM ».

### 22.2 Le vrai chemin

- **La matrice de Camille** est posée par `mcp_set_grants`, **sous le jeton de la superadministratrice**, comme celle
  du §21.4.
- **Les comptes et le journal** naissent de **vraies connexions OAuth** au connecteur : enregistrement dynamique,
  consentement, connexion au Keycloak de développement, échange du code. Puis viennent de vrais appels MCP. Le
  parcours est celui des preuves d'intégration, `mcp/tests/parcours_oauth.py`, joué par
  `mcp/tests/seed_connecteur.py`. Il est exécuté dans l'image du service `mcp` de la pile, sur le réseau Compose, le
  dossier `mcp/tests` monté en lecture seule. Rien n'est écrit au registre par la clé de service.
- **Constat.** Le script relit le registre par la clé de service et s'arrête en nommant la cause si un compte ou une
  issue attendue manque.

### 22.3 Convergence

`mcp_set_grants` à l'identique n'écrit rien. Un appel n'est rejoué que si le journal ne porte pas encore la ligne
`(compte, outil, issue)` qu'il produit, et la connexion refusée de Farida seulement si elle n'a pas de compte au
registre. Deux exécutions laissent donc le même registre. Camille est reconnectée à chaque exécution pour constater que le rapport
reste absent de ses outils, sans appel, donc sans ligne de plus.

### 22.4 Ce qui attend `CRM-104`

`docs/SPEC-mcp.md` §12 demande aussi « un compte avec écriture sur `affaires` » et « des créations faites par le
connecteur ». Les outils `affaires` naissent avec `CRM-104` T2. Une création de recette par le connecteur changerait
les six lignes du §21.1, sur lesquelles reposent les preuves de `CRM-108`. Ces deux points viennent donc avec la tranche
`affaires` de `CRM-104`, qui étend ce paragraphe.

### 22.5 Ce que les preuves en attendent

- **Farida reste sans matrice** et **Camille ne porte que `recettes:consulter`**. Les preuves d'intégration qui
  posent un droit à Farida le retirent ensuite (`mcp/tests/test_integration_oauth.py`,
  `mcp/tests/test_integration_recettes.py`). « Droits en attente » se prouve sur Farida, dans
  `mcp/tests/test_integration_oauth.py` comme dans `e2e/ui/connecteur-mcp.spec.ts`.
- `e2e/api/connecteur-administration.spec.ts` relève la matrice de Farida et la rend à l'identique.

## 23. Les activités d'une affaire — `CRM-067` tranche T3 (décisions 647 à 651)

*Écrit le 2026-10-23 avec la section du script. Contrat : `docs/SPEC-activites.md` §7 (« une activité de chaque type
sur les affaires de démonstration, créées par l'API comme à l'écran, dont une retirée »).*

### 23.1 Ce que le jeu porte

| Activité | Affaire | Consignée par | Ce qu'elle démontre |
|---|---|---|---|
| `…a0c01` appel « Appel de qualification », 30 min, le 14/10 | `…0c2` « Migration ERP Sogexia » | Driss | des participants des deux sortes (Léo Marchand, contact lié ; Camille, membre), un compte rendu **corrigé par son auteur** : « modifiée » |
| `…a0c02` réunion « Atelier de cadrage du lot 1 », 90 min, le 16/10 | `…0c2` | Camille | un compte rendu sur trois lignes, Léo et Driss participants |
| `…a0c03` appel « Relance tarifaire », le 17/10 | `…0c2` | Driss | la **pierre tombale posée par la modération** : Camille la retire, `deleted_by` la nomme, le sujet est vidé |
| `…a0c04` visio « Démonstration de l'assistant », 45 min, le 20/10 | `…0cb` « Assistant IA support — Nordis » | Farida | la lectrice consigne là où son channel lui est rouvert, sans participant ni compte rendu |

Les dates sont fixes et passées : les captures et les preuves les lisent telles quelles.

### 23.2 Le vrai chemin

Chaque activité est créée par `POST /rest/v1/card_activities`, ses participants un par un par
`POST /rest/v1/card_activity_participants`, **sous le jeton de qui l'a menée** et jamais par la clé de service : la
politique, le trigger de la date et celui des participants jugent comme à l'écran. La correction passe par le `PATCH`
de l'auteur, et `edited_at` est posée par la base. Le retrait passe par le `PATCH` de l'administratrice : un retrait par
la clé de service écrirait `deleted_by = NULL` et ne démontrerait aucune modération (le motif du §2.14 pour `…d4`). Le
script s'arrête en nommant la cause si la correction ne pose pas `edited_at`, ou si le retrait ne vide pas le sujet ou
ne nomme pas l'administratrice.

### 23.3 Convergence

**Par présence et par état**, comme les commentaires (§2.14) : une activité présente n'est ni réécrite ni recomplétée.
La réécrire effacerait une correction ou buterait sur une pierre tombale (`activity_deleted`). La correction n'est faite
que si `edited_at` est nulle, et le retrait que si `deleted_at` l'est.

### 23.4 Ce que les preuves en attendent

- **Aucune activité du jeu sur `…0ca`, `…0c4` ni `…d005`.** La suite pgTAP `0091` et `e2e/api/activites.spec.ts` y
  posent et y retirent leurs propres activités, et les comptent : `0091` relit « la » pierre tombale de `…0c4`.
- **`e2e/ui/activites.spec.ts`** lit les quatre activités par leurs identifiants stables. La lectrice y constate
  `…0c4` vide, où ses commandes sont éteintes avec le motif de la fiche.

## 24. Les deux scores de santé couvrent leurs trois paliers — `CRM-066` tranche 4 (décisions 723 et 724)

Les deux scores se calculent à la lecture (`docs/SPEC-analytique.md` §13) : le seed ne peut rien y écrire. Il les **lit**,
sous la clé de service, et **exige** qu'au moins une affaire ouverte se trouve dans chacun des trois paliers — sain, à
surveiller, en danger — pour la dynamique comme pour la santé commerciale ; sinon il s'arrête en nommant le palier
manquant.

**Toutes les affaires du seed naissent le jour du seed** : aucune n'est donc « sans contact depuis 30 jours », et le
palier « en danger » de la dynamique n'aurait aucun exemple. Le seed consigne, par la vraie écriture de l'écran et sous le
jeton du compte administrateur, une activité **ancienne de 40 jours au moment de sa création** sur « Audit sécurité
applicative » (`…a0c05`, §23) : avec son étape figée et son action en retard, l'affaire tombe à 15, en danger. Comme les
autres activités, elle n'est jamais réécrite (convergence par présence) ; elle ne fait que vieillir.

## 25. Le journal d'audit couvre ses familles — `CRM-072` T1 (décisions 725 à 727)

`audit_log` n'a aucun chemin d'écriture cliente (`docs/SPEC-audit.md` §3.3) : le seed **n'y écrit rien et n'y fabrique
rien**. Le journal se remplit **parce que** le seed joue ses vrais gestes après la migration `0115` : les connexions
LeLabs des comptes de démonstration (`sign_in`), les appartenances que l'admission crée (`access`), les tracks, channels et
workflows (`configuration`), l'activité retirée par la modération (`deletion`, §23).

À la fin, le seed **lit** le journal de l'espace sous la clé de service et **exige** au moins une entrée de chacune de ces
quatre familles ; sinon il s'arrête en nommant la famille manquante. Une base seedée **avant** la migration `0115` n'a pas
ces entrées : elle doit être reconstruite, et le message le dit.

- La famille `export` viendra avec la tranche T3 (l'export d'un contact dédié, « Régis Anonyme »).
- La famille `retention` ne se démontre pas par le seed : elle exige des entrées d'un an, que rien ne doit fabriquer. Sa
  preuve est la suite pgTAP `0111_journal_audit`.
- Une affaire semée **directement en corbeille** n'écrit pas `trashed` : elle naît ainsi, aucun changement n'a lieu
  (`docs/SPEC-audit.md` §4.3).

## 26. Le volet RGPD d'un contact — `CRM-072` T3 (décisions 725, 726 et 732)

Le seed crée **« Régis Anonyme »** (`5eed0000-0000-4000-8000-0000000000a9`, sans organisation), puis l'**exporte** et
l'**anonymise** par les vraies fonctions, `export_contact` et `anonymize_contact`, sous le **jeton de Camille**,
administratrice. C'est ce qui inscrit au journal un export (famille `export`, exigée désormais par la vérification du
§25) et une anonymisation, et ce qui donne à la fiche un contact anonymisé à montrer.

- **Convergence par présence** : un contact déjà anonymisé n'est ni recréé ni réexporté — l'anonymisation est
  définitive. Le rejeu n'écrit rien.
- **Le compte des contacts du carnet** (§5) **exclut `…a9`** : semé plus loin dans le script, il n'appartient pas au
  carnet que ce compte vérifie, et le rejeu le trouverait déjà là.
- **La vérification du §25 lit une famille à la fois** (`limit=1`) : le journal d'un espace dépasse vite mille entrées,
  et une lecture unique en rendait mille et manquait l'unique export (mesuré).

## 27. Le manuel publié — `CRM-117` T2 (décision 751)

*Écrit le 2026-10-26.* Le manuel n'est lu que par une session, dans le bucket privé `manual` (`docs/SPEC-manual.md`
§14). Le seed le **publie** par le script même d'une livraison, `scripts/manuel/publier.sh` — jamais par un dépôt
fabriqué ici : le manuel construit (`docs/manuel/construit/`) et ses images, en miroir. Un bucket à jour reçoit les
mêmes octets ; un objet que la source ne porte plus en est retiré. Un manuel construit qui ne correspond plus à
`docs/manual.md` est publié tel quel, avec un avertissement, pour que le seed ne dépende pas de chaque réécriture du
manuel ; la preuve du manuel tient la règle. La preuve d'API `e2e/api/manuel.spec.ts` (M1) lit chaque fichier publié et
le compare, octet par octet, à sa source.

## 28. Les checklists d'une affaire — `CRM-068` T3a (décisions 747 à 749, 755)

*Écrit le 2026-10-26, avant la section du script. Contrat : `docs/SPEC-checklists.md` §6, précisé par la décision 755.*

### 28.1 Ce que le jeu porte

**Le workflow par défaut** (`…051`) reçoit trois points d'étape, **sans exigence** : Prospection — « Besoin confirmé »
(`…c6861`), « Décideur identifié » (`…c6862`) ; Relance — « Proposition envoyée » (`…c6863`). Aucune affaire du jeu n'y
entre dans une étape après leur pose : ils se lisent sur les affaires que l'on crée ensuite, et dans l'éditeur (T3b).

**Le workflow de démonstration** « Cycle commercial — checklists » (`…c6801`, portée globale, non par défaut) : trois
étapes — Prospection (`…c6811`, initiale), Relance (`…c6812`), Négociation (`…c6813`) —, deux transitions — Prospection →
Relance (`…c6821`), Relance → Négociation (`…c6822`) —, les mêmes trois points (`…c6831`, `…c6832` sur Prospection,
`…c6833` sur Relance), et **une exigence** : Relance → Négociation exige « Proposition envoyée ». Il sert le channel
« Checklists » (`…c6841`, slug `checklists`) du track `studio-web` — et non `formation`, qui doit rester le seul track
à un seul channel : `e2e/api/channels.spec.ts` y prouve la barre à un seul onglet (mesuré le 2026-10-27).

| Affaire (titre stable) | Étape | Ce qu'elle démontre |
|---|---|---|
| « Formation IA — Cerfrance » | Prospection | un point coché par Driss, un non coché, un point libre « Envoyer le programme détaillé » non coché |
| « Atelier prompt — Lycée Vauban » | Relance | les deux points de Prospection cochés, sous leur étape quittée ; « Proposition envoyée » non coché : **bloquée**, le passage en Négociation est refusé `checklist_incomplete` |
| « Parcours data — Mairie de Rennes » | Négociation | tout coché, l'exigence franchie ; un point libre « Relancer la DAF » coché |

### 28.2 Le vrai chemin

Le workflow, ses étapes, ses transitions, ses points et l'exigence sont écrits par l'API **sous le jeton de
l'administratrice**, comme l'éditeur de workflows les écrit ; le channel aussi. Les affaires naissent par
`public.creer_affaire` et avancent par `public.move_card` **sous le jeton de Driss** : les points d'étape sont ajoutés par
le déclencheur de la base à l'entrée dans l'étape, jamais insérés par le seed. Les cochages sont des `PATCH` de Driss,
qui posent l'heure, l'auteur et la ligne du fil ; les points libres, des `POST` de Driss. Le script **constate le refus**
de « Atelier prompt — Lycée Vauban » (`move_card` vers Négociation rend `checklist_incomplete`) et s'arrête s'il passe.

### 28.3 Convergence

**Par présence.** Une affaire est retrouvée par son titre dans le channel ; présente, elle n'est ni recréée ni
redéplacée. Un point se coche s'il ne l'est pas ; un point libre s'ajoute s'il n'existe pas sous ce libellé. Le
workflow, ses étapes, ses transitions et ses points sont posés par identifiant stable, avec `on_conflict` (fusion).

### 28.4 Ce que les preuves en attendent

- **Rien sur les transitions du workflow par défaut** : la pgTAP `0118` vérifie que Relance → Négociation n'y exige rien.
- `e2e/ui/checklists.spec.ts` lit les trois affaires par leur titre dans le channel `checklists` : le bloc de la fiche,
  le compte « n/m » des cartes, le refus au board.
- Le channel « Checklists » et son workflow comptent parmi les channels et les workflows du jeu : les preuves qui les
  dénombrent sont révisées dans le même changement (décision 51).


## 29. Les modèles d'affaires — `CRM-068` T4b1 (décisions 747, 749, 765)

*Écrit le 2026-10-27, avec la section du script. Contrat : `docs/SPEC-checklists.md` §6.*

### 29.1 Ce que le jeu porte

| Modèle (nom stable) | Workflow | Ce qu'il démontre |
|---|---|---|
| « Audit flash » | par défaut (`…051`) | posé comme par Réglages ▸ Modèles d'affaires : titre proposé « Audit flash — », description, 4 800 EUR, deux réponses (`budget`, `source`), deux points ; proposé par « Nouvelle affaire » dans les channels du workflow par défaut |
| « Parcours data » | « Cycle commercial — checklists » (`…c6801`) | **enregistré depuis l'affaire « Parcours data — Mairie de Rennes »** (§28) : titre de l'affaire, libellés de ses quatre points, sans les cochages |
| « Atelier découverte (2025) » | par défaut | **archivé** : absent de « Nouvelle affaire », visible sous « Afficher les archivés » |

Aucun modèle sur le workflow dérivé « Cycle commercial — Conseil IA » : le channel `conseil-ia/prospection` montre
« Nouvelle affaire » **sans** le `select` « Modèle » (`docs/DESIGN_SYSTEM.md` §5.71).

### 29.2 Le vrai chemin

Tout est écrit **sous le jeton de l'administratrice** : les deux modèles posés, par `POST /card_templates` comme l'écran ;
l'archivage, par le `PATCH` de « Archiver » ; le modèle repris, par `public.save_card_as_template` sur le rattachement de
l'affaire de Rennes, comme « Enregistrer comme modèle ». L'identifiant d'un modèle n'est pas ouvert au client (privilège
de colonne, migration `0131`) : il est donc posé par la base, et **non stable**.

### 29.3 Convergence

**Par présence, au nom.** Un modèle est cherché par son nom, archivé ou non ; présent, il n'est ni recréé ni modifié. La
date d'archivage est fixe (2026-01-15), pour qu'un rejeu à vide rende le même état.

### 29.4 Ce que les preuves en attendent

- `e2e/ui/modeles-affaires.spec.ts` lit les deux sections « Cycle commercial standard » et « Cycle commercial —
  checklists », « Audit flash » et ses deux points, l'archivé sous sa case ; crée une affaire depuis « Audit flash » dans
  `studio-web/refonte` ; retrouve le nom « Parcours data » pour prouver le refus d'un nom pris. Ses propres modèles et
  affaires portent le préfixe `ZZ 068`, retirés à la fin.
- Les pgTAP `0122` et l'API `modeles-affaires.spec.ts` posent des noms `ZZ …` distincts des noms du jeu.

## 30. Les étiquettes — `CRM-069` T2 (décisions 769 et 771)

*Écrit le 2026-10-28, avec la section du script. Contrat : `docs/SPEC-etiquettes-digest.md` §6.*

### 30.1 Ce que le jeu porte

| Étiquette (nom stable) | Couleur | Posée sur |
|---|---|---|
| « Prioritaire » | `danger` | « Refonte intranet Ville de Lyon » (`…0c4`, `studio-web/refonte`), « Assistant IA support — Nordis » (`…0cb`) |
| « Secteur public » | `brand` | la Ville de Lyon, « Portail adhérents — MGEN Loire » (`…0cc`, `refonte`) |
| « Partenaire » | `success` | la Ville de Lyon, « Audit sécurité applicative » (`…0c3`) |
| « Salon 2025 » | `neutral`, **archivée** | la Ville de Lyon, « Reprise du dossier Marchand » (`…0cf`) |

*Révisé le 2026-10-28* : les affaires de `studio-web/maintenance`, d'abord retenues, sont fermées en écriture à Driss, et la
base refusait la pose (`42501`, mesuré lors d'une reconstruction). Les poses vont à des affaires qu'il écrit.

La Ville de Lyon porte **quatre** étiquettes : sa carte du board montre trois pastilles et « +1 » (`docs/DESIGN_SYSTEM.md`
§5.73). « Salon 2025 », archivée **après** avoir été posée, montre la pastille d'une étiquette archivée et la case qui se
décoche seulement.

### 30.2 Le vrai chemin

Le catalogue est écrit sous le jeton de l'administratrice (`POST /labels`), comme Réglages ▸ Étiquettes ; les poses sous
celui de Driss (`POST /card_labels`), comme le panneau de la fiche : la base pose l'espace, l'auteur et la ligne du fil.
L'archivage vient en dernier, par le `PATCH` d'« Archiver ».

### 30.3 Convergence

**Par présence.** Une étiquette est cherchée par son nom dans l'espace (son identifiant n'est pas ouvert au client) ; une
pose, par le couple affaire-étiquette. Les poses de « Salon 2025 » ne se rejouent que tant qu'elle n'est pas archivée,
puisqu'une étiquette archivée ne se pose plus (`22023 label_archived`). La date d'archivage est fixe (2026-01-15).

### 30.4 Ce que les preuves en attendent

`e2e/ui/etiquettes.spec.ts` lit le catalogue dans les Réglages, la carte de la Ville de Lyon au board de
`studio-web/refonte` (trois pastilles et « +1 »), et filtre la vue liste de `refonte` par « Secteur public ». Ses propres étiquettes
portent le préfixe `ZZ 069`, retirées à la fin.

## 31. Le récapitulatif quotidien — `CRM-069` T5 (décisions 769, 771 et 772)

*Écrit le 2026-10-28, avec la section du script. Contrat : `docs/SPEC-etiquettes-digest.md` §6.*

### 31.1 Ce que le jeu porte

Driss consent au récapitulatif de l'espace ; Camille et Farida n'y consentent pas. Le jour du seed, le vrai job produit
**le digest de Driss**, mis en file (`queued`) quand il a de quoi le remplir (ses actions en retard ou dues, ses mentions
non lues, ses affaires figées), ou inscrit `empty` sinon. `mail-sync` l'expédie à la boîte de développement de Driss par
l'identité de service, comme tout envoi.

### 31.2 Le vrai chemin

Le consentement est écrit sous le jeton de Driss (`POST /digest_subscriptions`), comme la case de Réglages ▸ Notifications.
Le digest est produit par `app.envoyer_digests`, la fonction que le job `p2enjoy-digest-quotidien` appelle, pour l'instant
de 7 h 15 à Paris le jour du seed. Aucune ligne de `mail_outbox` ni de `digest_runs` n'est écrite à la main.

### 31.3 Convergence

Le consentement est posé s'il est absent. Le digest est idempotent par `digest_runs` : un rejeu le même jour n'envoie rien
de plus, et un rejeu un autre jour produit le digest de ce jour-là, comme le job.

## 32. Les vues sauvegardées — `CRM-071` T2 (décisions 774 à 777)

*Écrit le 2026-10-30, avec la section du script. Contrat : `docs/SPEC-vues-import-export.md` §7.*

### 32.1 Ce que le jeu porte

Deux vues sur la vue liste de « Refonte de site » (`studio-web/refonte`) :

| Vue | Visibilité | Propriétaire | Filtres |
|---|---|---|---|
| « Mes négociations » | privée | Driss | l'étape « Négociation », par échéance |
| « Secteur public, par échéance » | l'espace | Camille (administratrice) | l'étiquette « Secteur public », par échéance |

Driss voit les deux ; Camille ne voit que la sienne et celle de l'espace, jamais celle de Driss ; Farida, qui lit
« Studio web », voit celle de l'espace. La seconde porte le préréglage de revue `CRM-P08`.

### 32.2 Le vrai chemin

Chaque vue est écrite sous le jeton de qui l'enregistre (`POST /saved_views`), comme le panneau « Enregistrer la vue » ; la
base pose la propriétaire et l'espace. L'étiquette « Secteur public » est lue par son nom, posée par la section 8 septvicies
(§30) : son identifiant n'est pas stable d'une reconstruction à l'autre.

### 32.3 Convergence

Une vue déjà présente sous son nom, sur ce channel et pour ce compte, n'est pas refaite : deux passages laissent deux vues.

## 33. L'import du carnet — `CRM-071` T5 (décisions 774 à 777)

*Écrit le 2026-10-30, avec la section 8 tricies du script. Contrat : `docs/SPEC-vues-import-export.md` §6, §7.*

### 33.1 Ce que le jeu porte

Un fichier de salon, `supabase/seed/fichiers/contacts-salon.csv` (point-virgule, en-têtes français, dix lignes), importé
par Driss dans l'espace P2Enjoy. Ses dix lignes couvrent chaque issue de l'import :

| Issue | Lignes | Ce qu'elles démontrent |
|---|---|---|
| créée | Inès Morel, Thomas Garnier, Nadia Benali, Lucas Fontaine, Camille Roy, Paul Ménard, Marc Lefort | sept contacts de source `import` ; « Atelier Lumen », « Vertigo Conseil » et « Ville d'Annecy » créées avec leur domaine, retrouvées sans casse par les lignes suivantes (« vertigo conseil ») ; Lucas Fontaine rattaché à Sogexia, qui existait ; Paul Ménard sans organisation |
| créée, organisation seule | « Imprimerie Duval » | une ligne sans nom crée l'organisation seule |
| ignorée | Léo Marchand (`Leo.Marchand@…`) | le doublon d'email, casse ignorée : la fiche semée n'est pas touchée |
| refusée | Julie Caron (`julie.caron(at)exemple`) | l'email invalide ; son organisation, déjà là, n'est pas modifiée |

Le carnet porte donc onze contacts et sept organisations, et le journal d'audit une entrée de la famille `import` au nom de
Driss.

### 33.2 Le vrai chemin

Le fichier est lu par le module `csv` de Python, en-têtes associés comme le préremplissage de l'écran, puis envoyé à
`public.import_contacts(…, p_dry_run => false)` **sous le jeton de Driss** : la RLS, les doublons, le journal et la source
sont ceux du panneau « Importer un fichier ».

### 33.3 Convergence

L'import n'est rejoué que si `ines.morel@atelier-lumen.example` est absent du carnet ; sinon la section dit « Import du
carnet déjà importé ». Un second passage ne crée rien de plus — rejoué malgré tout, il ne rendrait que des doublons. La
garde du carnet semé (section 8) compte ses organisations par leurs identifiants et ses contacts hors de la source
`import` (décision 51).

## 34. Les webhooks sortants — `CRM-073` T3 (décisions 784 et 785)

### 34.1 Ce que le seed pose

Trois webhooks de l'espace P2Enjoy, aux **noms fixes**, tous vers le récepteur local `webhook-sink`
(`docker-compose.dev.yml`, `docs/SPEC-webhooks.md` §8) :

| Webhook | Adresse | Channel | Événements | État final |
|---|---|---|---|---|
| Tableur commercial | `https://webhook-sink:8443/crm/tableur` | tout l'espace | les neuf | actif ; deux remises réussies |
| Automate Refonte | `https://webhook-sink:8443/crm/refonte` | Refonte de site | affaire créée, étape changée | actif ; aucune remise (l'état « Aucune remise ») |
| Ancienne intégration | `https://webhook-sink:8443/statut/500/ancienne` | tout l'espace | contact créé | **désactivé** ; une remise en attente après un échec 500 |

Le journal d'audit porte trois « Webhook ajouté » et un « Webhook modifié » (la désactivation), au nom de Camille.

### 34.2 Le vrai chemin

Les trois webhooks sont créés par `create_webhook_endpoint` **sous le jeton de Camille**, administratrice, juste **avant** le
volet RGPD (§26). La création et l'anonymisation de « Régis Anonyme », gestes que le seed fait déjà, émettent
`contact.created` et `contact.deleted` : les déclencheurs inscrivent les remises, la tâche `pg_cron` de la minute réveille la
fonction edge `webhooks`, qui signe et remet au récepteur. Aucun geste de plus sur les données de démonstration, aucune
remise fabriquée. Le seed attend, au plus trois minutes, les deux remises réussies de « Tableur commercial » et le premier
essai (500) d'« Ancienne intégration », puis désactive celle-ci sous le même jeton : sa remise reste en attente, et l'état
final ne dépend pas du moment où la tâche a tiré.

### 34.3 Convergence

Un webhook dont le nom est déjà là n'est pas recréé, et son secret n'est jamais relu. Sur un rejeu, le volet RGPD ne crée
plus rien, donc aucune remise nouvelle ne naît, et l'attente est immédiate.

## 35. Un courrier reçu avec cinq pièces jointes — `CRM-074` T3 (décisions 788, 789 et 791)

### 35.1 Ce que le seed pose

Un courrier **réellement reçu**, « Dossier de consultation — monitoring Vertuo », `Message-ID`
`<seed-pieces-jointes@p2enjoy.test>`, adressé par Driss (`bizdev@p2enjoy.test`) à l'affaire « Refonte du monitoring —
Vertuo » (`…d012`) et classé par la règle 1. Il porte les cinq fichiers de `supabase/seed/pieces-jointes/`, produits par
`generer.py` (bibliothèque standard, sortie reproductible) :

| Pièce | Type | Ce qu'elle démontre |
|---|---|---|
| `devis-refonte-vertuo.pdf` | PDF avec texte | l'aperçu dans le cadre et le texte extrait |
| `plan-signe-scanne.pdf` | PDF sans calque de texte | « Aucun texte lisible : le document est sans doute numérisé. » |
| `maquette-accueil.png` | image PNG | l'aperçu d'une image, sans texte |
| `cahier-des-charges.docx` | Word | le texte seul d'un fichier Office |
| `budget-previsionnel.xlsx` | Excel | le texte d'un classeur |

### 35.2 Le vrai chemin

Soumission SMTP authentifiée sur Stalwart, relève par `mail-sync` (la même fonction que le §2.19), antivirus local, classement
par la règle 1, puis extraction par la route interne de `mail-sync` — la boucle de trente secondes ferait la même chose, plus
tard ; la route rend l'état final avant la fin du seed. Rien n'est écrit en table à la main (CLAUDE.md §8).

### 35.3 Convergence

Le seed **vérifie** l'état final, et s'arrête avec sa cause sinon : les cinq pièces `clean`, le texte `extracted` pour le
PDF avec texte, le Word et l'Excel, `empty` pour le scan, aucun statut pour l'image. `Message-ID` fixe : rejouer le seed
n'envoie rien de plus.


## 36. Les rattachements multiples — `CRM-111` T8 (`docs/SPEC-rattachements.md` §12)

*Écrit le 2026-11-03, avant le code.* Le §12 de la spécification exige cinq situations, posées **par les vraies
fonctions**. Deux affaires les portent toutes ; elles ajoutent **une** carte visible au board de « Grands comptes », de
« Refonte de site » et de « Maintenance », et rien d'autre : un rattachement archivé ou en sommeil n'y paraît pas.

### 36.1 Les deux affaires

| Affaire | Rattachement | Étape | Responsable | Montant | État |
|---|---|---|---|---|---|
| « Plateforme de billetterie — Musée des Confluences » | Conseil & IA › Grands comptes (la vente) | Négociation | Camille Aubert | 48 000 EUR | actif |
| | Studio web › Refonte de site (la production) | Relance | Driss Lemoine | 36 000 EUR | actif |
| « Infogérance applicative — Groupe Ardent » | Studio web › Maintenance | Relance | Driss Lemoine | 9 600 EUR | actif |
| | Studio web › Refonte de site | Prospection | — | — | **archivé** |
| | Conseil & IA › Grands comptes | Prospection | — | — | **en sommeil** jusqu'à J+30 |

Les cinq situations du §12 : (1) la billetterie, deux channels de deux tracks, deux responsables, deux montants, deux
étapes ; (2) l'infogérance, un rattachement archivé et un actif ; (3) l'infogérance, un rattachement en sommeil et un
actif ; (4) la billetterie, deux rattachements du **même** workflow global, avec des valeurs de bloc différentes —
`source` vaut « Salon » sur la vente et « Recommandation » sur la production, et la vente porte son budget, 48 000, que
la transition Relance → Négociation exige ; (5) la lectrice, fermée à « Grands
comptes », lit la billetterie par « Refonte de site » seulement : une partie commune, un bloc, et rien qui révèle l'autre.

### 36.2 Le vrai chemin

- **Création** : `creer_affaire(p_channel, p_titre)`, sous le jeton de Camille, l'administratrice — Driss ne fait que
  **lire** « Maintenance » (droit fin du §2.11) ; il est responsable, non auteur — : l'étape initiale, le rattachement et
  l'événement `created`.
- **Rattacher** : `attach_card(p_card, p_channel)`, sous le jeton de Camille — l'événement `attached`.
- **Faire avancer** : `move_card(p_placement, to_step_id)`, transition déclarée par transition déclarée, sous le jeton de
  Camille.
- **Responsable, montant, prochaine action** : la mise à jour du rattachement par l'API REST, sous le jeton de Camille —
  le chemin de l'en-tête de la fiche.
- **Valeurs de bloc** : l'écriture de `card_field_values` sur le rattachement (`on_conflict=placement_id,field_id`) — le
  chemin du formulaire de la fiche.
- **Archiver** : la mise à jour de `archived_at` du rattachement, sous le jeton de Camille — le geste du bloc
  « Rattachements ». **Endormir** : `snooze_card(p_placement, until)`.

### 36.3 Convergence

Rejouer le seed ne crée rien de plus : chaque affaire est retrouvée par son titre dans son channel de naissance, chaque
rattachement par son channel ; un geste n'est rejoué que si l'état n'est pas encore celui du tableau. L'échéance du sommeil
est recalculée à J+30 à chaque passage, pour rester dans le futur. Le seed **vérifie** l'état final et s'arrête avec sa
cause sinon : les cinq rattachements, leurs étapes, responsables, montants et états, les deux valeurs de `source`, et la
lectrice qui lit un seul rattachement de la billetterie.

### 36.4 Ce que les preuves en attendent

`scripts/verify-seed-rattachements.sh` relit les cinq situations **hors interface**, sous les vrais jetons de Camille, de
Driss et de Farida, sans rien réécrire : onze contrôles, dont le masquage du rattachement de « Grands comptes » pour la
lectrice et le board de « Grands comptes », qui rend la billetterie et non l'infogérance endormie.

Les preuves qui comptent les affaires d'un channel du seed sont révisées dans le même changement (§12 de la
spécification, campagne E2E de T8) : une carte de plus dans « Grands comptes », « Refonte de site » et « Maintenance ».

## 37. Les mails préparés — `CRM-128` T5 (`docs/SPEC-mails-prepares.md` §7, décision 829)

*Écrit le 2026-11-03 avec la section du seed.* Section « 8 duotricies. Mails préparés » de `supabase/seed/apply-seed.sh`.

**Ce qui est posé.** Pour Camille (administratrice), par la vraie fonction `prepare_email`, sous un jeton aux
revendications du connecteur — `iss = p2enjoy-crm/mcp`, `canal = mcp`, signé par `JWT_SECRET` comme
`mcp/crm_mcp/jeton_interne.py` le frappe — : la base inscrit donc l'origine `mcp`, comme pour un mail préparé par un
assistant.

| Objet | Affaire | Particularité | État |
|---|---|---|---|
| « Billetterie : proposition de calendrier » | « Plateforme de billetterie — Musée des Confluences » | une copie | en attente |
| « Re: Demande de devis — refonte » | « Refonte du site vitrine » | réponse au message « Demande de devis — refonte » | en attente |
| « Relance trop tôt » | « Refonte du site vitrine » | écarté par `discard_email_draft` | écarté |

**Rien n'est mis en file** : aucun de ces mails n'atteint `mail_outbox`. Driss et Farida n'en ont aucun.

**Idempotence.** Un mail de même objet sur la même affaire n'est pas repréparé ; l'écart n'est rejoué que sur un mail
encore en attente.

**Vérification, dans la section même.** Sous la clé de service : exactement deux mails en attente d'origine `mcp` et un
écarté pour Camille ; sous le jeton de Farida : aucun mail préparé lisible.

**Ce que le jeu démontre** : l'entrée « Mails préparés » de l'inbox de Camille avec son compte, la mention « Préparé par
l'assistant », la relecture avec une copie, une réponse, et l'encadré de la fiche de « Refonte du site vitrine »
(`docs/DESIGN_SYSTEM.md` §5.90, manuel §12.4).

## 38. Les champs de l'affaire — `CRM-112` T8 (`docs/SPEC-champs-communs.md` §13 ; `docs/SPEC-ia.md` §14.11)

*Écrit le 2026-11-05, avant la section du seed.* Section « 8 tertricies. Champs de l'affaire » de
`supabase/seed/apply-seed.sh`. Elle vient après les rattachements multiples (§36), dont elle reprend la billetterie.

### 38.1 Ce que le seed pose

**Cinq champs de l'affaire**, déclarés par Camille (administratrice) par l'écriture de Réglages ▸ « Champs de
l'affaire » :

| Clé | Libellé | Type | Listé | État |
|---|---|---|---|---|
| `siret` | SIRET | texte, aide « Quatorze chiffres, sans espace » | oui | actif |
| `secteur` | Secteur | choix : `industrie` Industrie, `sante` Santé, `public` Secteur public, `services` Services | oui | actif |
| `date-signature` | Date de signature | date | non | actif |
| `budget-client` | Budget du client | montant, `EUR` | non | actif |
| `code-client-historique` | Ancien code client | texte | non | **archivé**, après avoir reçu une valeur |

**Des valeurs**, écrites par Camille comme la fiche les écrit (mise à jour, sinon insertion) :

| Affaire | Valeurs |
|---|---|
| « Plateforme de billetterie — Musée des Confluences » (deux rattachements, §36) | SIRET `81234567800012`, Secteur public, budget 48 000 EUR, ancien code `CLI-0042` (archivé ensuite) |
| « Refonte du site vitrine » | SIRET `79012345600021`, Services |
| « Formation Data & IA — promo 2026 » (étape Signature) | SIRET `41234567800035`, Secteur public, signée le 2026-10-20, budget 18 000 EUR |
| « Refonte intranet Ville de Lyon » (étape Négociation) | SIRET `21690123400019`, Secteur public |
| « Refonte du monitoring — Vertuo » (étape Négociation, channel « Maintenance ») | Services — **sans SIRET** |

**Une exigence** : la transition « Négociation → Signature » du workflow « Cycle commercial standard » exige `siret`.
*Révisé le même jour (décision 855)* : le champ `siret` et cette exigence sont posés dans la section « 6 bis » du seed,
**avant la copie** du workflow par défaut (section 7) — la composition compte les exigences communes depuis la migration
0157, et une exigence ajoutée après la copie ferait diverger la source au rejeu. La copie « Cycle commercial — Conseil
IA » porte donc la même exigence. Une base de dev seedée avant cette révision se recrée une fois (`./resetMe.sh`).
« Refonte du monitoring — Vertuo » en est **bloquée** : son déplacement vers Signature est refusé tant que le SIRET manque.
*Constaté à l'écran le 2026-11-06* : le refus nomme aussi trois questions du formulaire que l'étape Signature exige
(budget estimé, date de signature prévue, décideur identifié) — le SIRET y figure à côté d'elles.
*Révisé le même jour, avant d'appliquer le seed (décision 853)* : la première rédaction bloquait « Refonte intranet Ville
de Lyon », mais `e2e/api/valeurs-champs.spec.ts` (q bis) déplace cette affaire vers Signature et attend la liste exacte de
ses champs de formulaire manquants. Elle reçoit donc un SIRET ; l'affaire bloquée est une affaire de « Maintenance » qu'aucune
preuve ne déplace.

**Un modèle d'email**, « SIRET pour la facturation » : objet « Facturation — {{card.title}} », corps qui cite
`{{card.field.siret}}`.

**Une suggestion de l'assistant**, en revue, par la vraie fonction `ai` et le scénario `common_field` du simulateur : son
champ `siret` porte le défaut `common_field` (`docs/SPEC-ia.md` §14.11).

### 38.2 Le vrai chemin

Les champs, les valeurs, l'exigence et le modèle passent par PostgREST sous le jeton de Camille, comme l'écran les écrit
(`webapp/src/lib/champs-communs.ts`, l'éditeur de workflows, `webapp/src/lib/modeles-emails.ts`) ; l'archivage par la
mise à jour de `archived_at`. La suggestion naît par `functions/v1/ai/suggestions` avec l'en-tête `x-ai-simulator`.
Aucune écriture n'est faite sous la clé de service, **sauf une** : *révisé le 2026-11-10 (INC-353, décision 895, arbitrage du
responsable)*, le champ `siret` est créé **sous la clé de service, avec l'identifiant stable
`5eed0000-0000-4000-8000-00000000cf01`**. Il est exigé par le workflow par défaut, donc photographié dans sa composition :
avec un identifiant aléatoire, l'empreinte de ce workflow changeait à chaque base neuve, et
`supabase/tests/0037_versionnement_workflows.test.sql` ne pouvait pas la figer (`CLAUDE.md` §8 : des identifiants stables
lorsque les tests en dépendent). Le jeton de Camille ne peut pas choisir un identifiant (`grant insert` par colonne, sans
`id`, migration `0152`) ; aucun droit n'est changé pour cela. Les quatre autres champs restent créés sous son jeton.

### 38.3 Convergence et vérification

Un champ est retrouvé par sa clé, une valeur par son couple (affaire, champ), l'exigence par son couple (transition,
champ), le modèle par son identifiant stable, la suggestion par sa demande : rien n'est réécrit qui soit déjà là. Le
champ archivé n'est archivé qu'une fois, après sa valeur. La section vérifie, sous la clé de service : cinq champs dont un
archivé, les treize valeurs du tableau, l'exigence du workflow par défaut et celle de sa copie ; puis, sous le jeton de Camille, que `move_card` de « Refonte du monitoring —
Vertuo » vers Signature est refusé et que l'affaire reste en Négociation ; sous celui de Farida (lectrice), qu'elle lit les
valeurs de la billetterie et que sa mise à jour d'une valeur ne touche aucune ligne.

### 38.4 Ce que le jeu démontre

Réglages ▸ « Champs de l'affaire » avec un champ archivé ; la partie commune de la fiche, dont la valeur gardée d'un champ
archivé ; les colonnes SIRET et Secteur de la vue liste et leurs filtres ; le refus de transition et sa reprise ; le modèle
et sa prévisualisation ; la recherche par SIRET ; le défaut `common_field` de l'assistant ; la lectrice qui lit sans
écrire.

## 39. La description d'un nœud, et sa surcharge par l'étape — `CRM-133` T4 (`docs/SPEC-workflow-engine.md` §7 sexies.6)

*Écrit le 2026-11-10, avant la section du seed.* Dans la section « 6 bis » de `supabase/seed/apply-seed.sh`, **avant la
copie** du workflow par défaut (section 7), comme l'exigence du SIRET (décision 855) : la composition photographie la
surcharge (`docs/SCHEMA.md` « Migration `0174` »), et une surcharge posée après la copie ferait diverger la source au rejeu.

### 39.1 Ce que le seed pose

| Objet | Colonne | Texte |
|---|---|---|
| nœud « Prospection » du catalogue (`…0041`) | `description` | « Premier contact établi : le besoin du client reste à qualifier. » |
| étape « Négociation » du workflow « Cycle commercial standard » (`…0063`, nœud `…0043`, déjà surchargée en probabilité à 65 %) | `description_override` | « Proposition chiffrée envoyée : le client en discute les termes et le budget. » |

Le nœud « Négociation » ne porte **aucune** description : l'étape démontre une surcharge sans description de nœud, et
« Prospection » une description de nœud sans surcharge. Les autres nœuds et étapes restent sans description : le board
montre un bouton d'information sur deux colonnes seulement (`docs/DESIGN_SYSTEM.md` §5.58).

La copie « Cycle commercial — Conseil IA » (section 7) porte la même surcharge, et reste identique à sa source.

### 39.2 Comment

Sous la clé de service, par l'API (PostgREST, `PATCH` filtré par identifiant) : le catalogue et l'étape n'ont pas
d'écriture d'écran propre à un geste du seed, et la description du nœud comme la surcharge s'écrivent par la même mise à
jour que les écrans de Réglages. Une base de dev seedée avant `CRM-133` se recrée une fois (`./resetMe.sh`) : sa copie,
faite sans la surcharge, divergerait sinon de sa source.

### 39.3 Convergence et vérification

Chaque écriture n'a lieu que si la colonne diffère du texte attendu : rien n'est réécrit qui soit déjà là, et le seed
converge en deux passages. La section relit les deux colonnes, et la surcharge de l'étape « Négociation » de la copie.

### 39.4 Ce que le jeu démontre

Le formulaire du catalogue avec une description ; l'éditeur de workflows avec une surcharge, la description du nœud citée
en aide ; le bouton d'information et son infobulle sur les colonnes « Prospection » et « Négociation » du board ; la
description effective de l'étape d'un rattachement sur la fiche ; la lecture et l'écriture par le connecteur.

## 40. Une pièce par statut : l'infectée et la trop volumineuse — `CRM-143` T6 (`docs/SPEC-pieces-jointes.md` §17.8)

*Écrit le 2026-11-10 avec la section du seed.* Le seed démontre déjà une pièce **saine** par statut d'aperçu (§35). Il lui
manquait les deux statuts qui ne se téléchargent jamais, et que l'écran nomme en toutes lettres (`docs/DESIGN_SYSTEM.md`
§5.4, §5.95).

### 40.1 Ce que le seed pose

Un courrier **réellement reçu**, « Pièces à vérifier — monitoring Vertuo », `Message-ID`
`<seed-pieces-statuts@p2enjoy.test>`, adressé par Driss (`bizdev@p2enjoy.test`) à l'affaire « Refonte du monitoring —
Vertuo » (`…d012`), classé par la règle 1. Il porte deux pièces :

| Pièce | Ce qu'elle démontre | État attendu |
|---|---|---|
| `eicar-test.txt` | l'échantillon EICAR, le fichier de test standard reconnu par tout antivirus et inoffensif | `infected`, son objet conservé, jamais téléchargeable |
| `enregistrement-reunion.mov` | une pièce plus lourde que `MAIL_MAX_ATTACHMENT_MB` (25 Mo en développement) d'un kilo-octet | `skipped`, raison `too_large`, aucun objet |

### 40.2 Le vrai chemin

Le chemin du §35 : soumission SMTP authentifiée sur Stalwart, relève par `mail-sync`, antivirus local, classement par la
règle 1. **Rien n'est écrit en table à la main** (`CLAUDE.md` §8) : l'infectée l'est par ClamAV, la trop volumineuse par
la borne d'ingestion. La pièce lourde est faite d'octets nuls, engendrés dans le conteneur à la taille de la borne lue
dans son environnement, plus un kilo-octet : aucun fichier n'est versionné.

**Aucune pièce `skipped` (`scanner_unavailable`) n'est seedée** (§17.8) : elle naît quand l'antivirus est absent, et la
reprise la rendrait saine dans le quart d'heure. Elle naît dans les preuves, par le patron de l'exemplaire jetable
(`e2e/mail/pieces-non-analysees.spec.ts`), ou pour une image du manuel, posée puis retirée.

### 40.3 Convergence et vérification

`Message-ID` fixe : rejouer le seed n'envoie rien de plus. Le seed **vérifie** l'état final et s'arrête avec sa cause
sinon : `eicar-test.txt` `infected`, `enregistrement-reunion.mov` `skipped` et `too_large`.

### 40.4 Ce que le jeu démontre

Dans l'inbox et dans le fil de l'affaire, une pièce « écartée par l'antivirus » et une pièce « non analysée : trop
volumineuse, non conservée », ni l'une ni l'autre avec une commande ; par le connecteur, les statuts `infected` et
`not_scanned_too_large`. L'affaire porte un courrier de plus, dans l'inbox comme dans son fil.

## 41. Le prévisionnel et le réel d'une organisation — `CRM-146` (`docs/SPEC-recettes.md` §12.7)

*Écrit le 2026-11-10, avant le code ; révisable à l'écriture du code si une preuve existante compte ces rattachements,
comme le §27.5 de `docs/SPEC-mail-subsystem.md` l'a été.* Le jeu porte des recettes (§21) et des organisations, mais une
seule affaire est rattachée au contact d'une organisation — « Migration ERP Sogexia », sans recette. Il gagne trois
rattachements, créés par la vraie route (`POST /rest/v1/card_contacts`) sous le jeton d'un profil qui écrit l'affaire,
jamais par la clé de service :

| Contact (organisation) | Affaire | Ce que l'écran montre |
|---|---|---|
| Marc Lefort (Vertigo Conseil) | `…0cd` « Socle analytique — Vertuo » (EUR) | Vertigo Conseil : 163 000,00 sur 210 000,00 EUR |
| Nadia Benali (Vertigo Conseil) | `…0c7` « Formation Data & IA — promo 2026 » (CHF) | Vertigo Conseil : 14 000,00 sur 28 000,00 CHF — **deux devises**, deux barres |
| Thomas Garnier (Atelier Lumen) | `…0cd` « Socle analytique — Vertuo » | l'affaire compte pour **deux organisations** : la fiche de chacune le dit |

- **Sogexia** garde « Migration ERP Sogexia », sans recette : sa fiche montre le vide, sa cellule reste vide.
- **Comptoir Vasseur**, sans contact : aucune affaire, cellule vide.
- **Convergence** : un rattachement existant n'est pas recréé (la clé `(card_id, contact_id)`).
- **Le seed constate** ensuite, sous le jeton de l'administratrice, que `organization_revenue_totals()` rend deux devises
  pour Vertigo Conseil et rien pour Sogexia ; il s'arrête en nommant la cause sinon.

*Précisé à l'écriture du code (`CRM-146` T3, 2026-11-11).*
- **Section `8 tricies bis`, juste après l'import du carnet** (`8 tricies`, §33) : les trois contacts viennent du fichier
  de salon, avec des identifiants tirés par l'import ; ils sont **lus par leur adresse**. Les rattachements s'écrivent sous
  le jeton de l'administratrice, qui écrit les deux affaires, avec `Prefer: resolution=ignore-duplicates` ; aucun rôle.
  Le constat vérifie aussi que l'affaire en euros de Vertigo Conseil compte pour une autre organisation (`shared_cards`
  = 1).
- **Le compte du §11.3 est révisé, non relâché** (décision 51) : il porte sur les rattachements **des contacts du §11**,
  toujours deux ; ceux du §41 arrivent plus loin et seraient déjà là au rejeu.
- **Les preuves qui figeaient « deux rattachements » sont révisées de même** : les cinq cas « le seed est rendu INTACT » de
  `e2e/api/contacts.spec.ts` comparent les deux d'origine à l'identifiant près et les trois du §41 par le nom du contact ;
  l'assertion 13 de `supabase/tests/0166_recettes_organisation.test.sql`, qui supposait qu'aucune organisation du seed
  n'avait de recette, porte sur les quatre organisations de sa sonde.

## 42. L'outbox : un envoi en file après une panne, un échec, un annulé — `CRM-144` T5 (`docs/SPEC-mail-subsystem.md` §28.10)

*Écrit le 2026-11-10, avant le code (décision 913).* Les trois dossiers de l'outbox doivent montrer chacun un envoi né
par les vrais chemins : rien n'est écrit dans `mail_outbox` à la main.

- **Deux identités de démonstration, à Camille, non par défaut**, posées par `upsert_mail_outbound_identity` comme les
  trois du §22 (clé : l'adresse d'expédition) :

  | Identité | Serveur | Ce qui arrive à l'envoi |
  |---|---|---|
  | « Relances — serveur injoignable », `relances@<domaine personnel>` | `stalwart`, port **1**, où rien n'écoute | la connexion est refusée : `connection_refused`, une panne que le worker **rejoue** (après 1, 4, 16 puis 64 minutes, cinq essais au plus) |
  | « Factures — mot de passe refusé », `factures@<domaine personnel>` | `stalwart:587`, l'identifiant de Camille avec un mot de passe faux | le serveur refuse : `auth_failed`, un refus que le worker ne rejoue **jamais** |

- **Trois envois, mis en file par `queue_outbound_email` sous le jeton de Camille**, sur « Refonte du monitoring — Vertuo »
  (`…d012`, l'affaire de l'envoi de démonstration du §35, et non `c1`, dont les preuves de l'inbox figent les comptes) :
  1. « Relance du devis de monitoring » par l'identité injoignable ;
  2. « Facture d'acompte — monitoring » par l'identité au mot de passe refusé ;
  3. « Proposition à retirer » par l'identité injoignable, **annulée aussitôt** par `cancel_outbound_email` sous le jeton de
     Camille — le fil de l'affaire porte « Envoi annulé ». Si la passe du worker l'a prise entre-temps (`outbox_sending`),
     l'annulation est retentée : la panne la rend aussitôt à la file.
- **Une passe du worker**, déclenchée par `POST /internal/v1/outbox/flush` comme au §35, traite les deux premiers : le
  premier reste **en file**, `connection_refused`, un essai ; le second passe **en échec**, `auth_failed`.
- **Les envoyés** sont ceux du seed existant (§35 et les réponses de l'inbox).
- **Ce que les passes font au jeu, et qui est dit plutôt que caché** : le worker d'envoi est déclenché par sa route
  interne (`docs/SPEC-mail-subsystem.md` §19.2) ; chaque passe qui le trouve dû le rejoue, et au cinquième essai il passe
  en échec. Le seed est la photographie de l'instant du seed, comme la santé d'une affaire ; une preuve qui a besoin d'un
  envoi en file le pose elle-même par la même voie (l'image du manuel §12.5 le fait). *Précisé à l'écriture du code* : une
  preuve qui compte les envois d'une passe le fait « au moins », et lit le sort du sien sur sa ligne
  (`e2e/mail/resilience.spec.ts`, révisée).
  *Révisé par `CRM-158` (`docs/SPEC-mail-subsystem.md` §34.7, décision 954)* : la file se vide désormais **seule**, toutes
  les trente secondes. L'envoi « en file » du seed est rejoué par la boucle dès son échéance, et passe en échec au cinquième
  essai, en une heure et demie environ ; le seed le constate à l'instant du seed. Les passes du §35 et du §42 restent, comme
  accélérateurs, mais le seed constate **la ligne** de chaque envoi (et l'archive au §35), jamais les compteurs de sa
  propre passe : la boucle a pu le prendre avant elle.
- **Rejouable** : un envoi déjà présent sous son objet n'est pas refait. **Le seed constate** les trois états et la ligne
  `mail_cancelled`, et s'arrête en nommant la cause sinon.
- **Les preuves qui comptent les identités du seed** passent de trois à cinq, révisées, non relâchées (décision 51).

## 43. L'historique d'une boîte et le plafond d'une identité — `CRM-136` T4 (`docs/SPEC-mail-subsystem.md` §25.8)

*Écrit le 2026-11-11, à la tranche du seed.* Les deux états de chaque réglage se voient à l'écran.
- **La boîte de Camille porte trois mois d'historique** (`backfill_months = 3`) ; la boîte système et celle de Driss gardent
  `0`, le défaut de la table. Le reset détruit aussi le volume de Stalwart (`down -v`) : la boîte ne contient aucun
  courrier d'avant le seed, et l'historique n'en relève donc aucun de plus.
- **L'identité de Driss porte un plafond de 200 envois par jour** ; celle de Camille et celle du service n'en ont aucun.
- **Par les fonctions d'écriture** : la valeur part dans le même appel que le reste de la boîte (`p_backfill_months`) ou de
  l'identité (`p_daily_quota` avec `p_daily_quota_set`, migration `0178`), comme le reste du §22.
- **Le seed constate** les plafonds `[null, 200, null]` (admin@, contact@, systeme@) et l'historique `3`, et s'arrête en
  nommant la cause sinon.
- **Les preuves qui supposaient aucun plafond nulle part** sont révisées, non relâchées (décision 51) : le crochet de
  `e2e/manuel/11-boites-identites.spec.ts` rend désormais les deux états.

## 44. Un courrier HTML : un lien, une image distante, une image intégrée, trois pièges — `CRM-140` T4 (`docs/SPEC-mail-subsystem.md` §30.9)

Un courrier **réellement soumis** en SMTP par Léo Marchand, le correspondant local du §2.19, puis **réellement relevé**
dans la boîte système (`CLAUDE.md` §8). Il reste **non classé** et ne touche le fil d'aucune affaire.

| Élément | Valeur |
|---|---|
| Objet | « Invitation — journée partenaires Sogexia » |
| `Message-ID` | `<seed-corps-html@p2enjoy.test>`, fixe : rejouer le seed n'envoie rien de plus |
| Forme | `multipart/alternative` : un texte, et un HTML en `multipart/related` avec son image |
| Lien | `https://sogexia.example/journee-partenaires`, dans le HTML et dans le texte |
| Image distante | `https://images.partenaire-demo.test/journee-partenaires.png` : hôte réservé aux tests (RFC 2606), qui ne se résout pas |
| Image intégrée | `logo-sogexia.png` (96 × 32, engendrée par `supabase/seed/pieces-jointes/generer.py`), `Content-ID` `logo-sogexia@sogexia.example`, analysée saine |
| Pièges | un lien `javascript:`, un `onclick`, un `<script>` : la base les garde tels quels, l'écran les retire (§30.4) |

**Les gardes du seed** : le courrier est en base et non classé ; son HTML porte le lien, l'image distante, la référence
`cid:` et les deux pièges ; sa seule pièce est `logo-sogexia.png`, avec son `Content-ID` sans chevrons, en statut
`clean`. Une garde qui échoue arrête le seed et nomme la migration, `mail-sync` et l'antivirus.

**Ce que le jeu démontre** : le cadre, le bandeau « Afficher les images », l'image intégrée affichée sans clic, le
nettoyage sur un vrai courrier. L'image distante reste absente sur la pile de développement même après le clic. L'E2E
remplace ce serveur par l'interception réseau (`e2e/ui/corps-html.spec.ts`).

## 45. La corbeille de l'inbox : un message effacé avec sa boîte, un message effacé puis restauré — `CRM-138` T5 (`docs/SPEC-mail-subsystem.md` §29.9)

*Écrit le 2026-11-11, avant le code ; précisé à son écriture.* Deux courriers **réellement soumis** en SMTP — le premier
par Léo Marchand, le correspondant local du §2.19, le second par Driss depuis `bizdev@`, comme les autres courriers classés
du seed (le second reste visible, et un expéditeur de `sogexia.example` aurait fait grandir la recherche « sogexia », le
défaut du §44) —, **réellement relevés** par `mail-sync`, puis effacés et restaurés par `delete_message` et `restore_message` **sous
le jeton de Camille**, comme l'écran (`CLAUDE.md` §8). Le déplacement IMAP est **fait par le vrai `mail-sync`** contre le
Stalwart de développement, par sa route interne `trash-moves/flush`.

| Élément | Le message effacé avec la case | Le message effacé puis restauré |
|---|---|---|
| Objet | « Offre de partenariat — salon Numérique Lyon » | « Billetterie — calendrier des expositions 2027 » |
| `Message-ID` | `<seed-corbeille-boite@sogexia.example>` | `<seed-corbeille-restaure@p2enjoy.test>` |
| Destinataire | `admin@`, la boîte de Camille : il reste **non classé** | l'adresse de l'affaire « Plateforme de billetterie — Musée des Confluences » : il y est **classé** |
| Geste | effacé **avec** « L'effacer aussi dans la boîte mail » | ouvert (donc lu par Camille), effacé **sans** la case, puis restauré |
| État final | dans la corbeille de l'inbox de Camille, effacement définitif à 30 jours ; déplacé dans « Deleted Items » de sa boîte (`mail_trash_moves` `done`) | dans l'affaire ; son fil porte « Message effacé » puis « Message restauré », par Camille |

**Rejouable** : un `Message-ID` fixe — le seed n'envoie rien qu'il ne trouve déjà ; un message déjà effacé n'est pas
effacé deux fois, et la restauration ne se rejoue pas si le fil porte déjà « Message restauré ».

**Sa place dans le script** : juste après les rattachements multiples (§36), qui créent l'affaire « Plateforme de
billetterie — Musée des Confluences », et avant les pastilles (§46). Placée plus tôt, elle ne passait que sur une base déjà
seedée (INC-358).

**Les gardes du seed** : le premier message est effacé (`deleted_by` Camille) et son déplacement est `done` ; le second
n'est pas effacé, et le fil de l'affaire porte un `mail_deleted` et un `mail_restored` pour lui. Une garde qui échoue arrête
le seed et nomme les migrations 180 et 181, `mail-sync` et Stalwart.

**Ce que le jeu démontre** : le dossier « Corbeille » non vide pour Camille, avec « Déplacé dans la corbeille de la
boîte » ; une affaire dont le fil raconte un effacement et une restauration. Driss et Farida ont une corbeille vide : ils
n'ont rien effacé et n'administrent pas l'espace (décision 707).

## 46. Les pastilles des mails : évaluées par la vraie passe, corrigées à la main, une archivée, une en échec — `CRM-141` T2 (`docs/SPEC-mail-subsystem.md` §31.9)

*Écrit le 2026-11-11 avec le code de T2 (décisions 883, 923 et 926).* Section `8 quatertricies`, la dernière du script : tous
les mails du seed existent alors.

- **Le simulateur, et jamais le serveur réel** : le seed pose d'abord, dans Vault, le secret de développement
  `p2enjoy-labels-simulator` (valeur `pastilles`), qui fait porter à l'appel de `pg_cron` l'en-tête `x-ai-simulator`
  (migration `0184`). Sans lui, la cadence viserait le serveur de LeLabs que `OLLAMA_HOST` désigne en développement.
  *Révisé le 2026-11-21 (INC-364)* : le secret est posé **en tête du seed**, avant toute section qui puisse créer un mail,
  et non plus au début de cette section. Les mails du §2.19 entrent dans la file dès leur relève, et la tâche `pg_cron`
  tourne chaque minute : posé ici, le secret laissait les premières passes viser le serveur réel. Le §46 vérifie seulement
  qu'il est là.
- **La file, évaluée par la vraie passe** : la base a inscrit chaque mail reçu ; le seed appelle la route `POST
  /ai/labels/evaluate` avec le secret d'appel et le scénario `labels`, jusqu'à ce que la file soit vide. **Aucune ligne
  `llm` n'est écrite à la main.** Mesuré : « Devis / commande » posée par l'IA sur trois mails.
- **Une correction à la main**, par `set_message_label` sous le jeton de Camille : « Demande de devis — refonte » perd
  « Devis / commande » (retrait manuel) et gagne « Lead ».
- **Une pastille archivée encore portée** : « Newsletter », posée à la main sur « Invitation — journée partenaires
  Sogexia » (le §44), puis archivée par Camille.
- **Un message en échec** : « Candidature spontanée », remis en tête par `request_label_evaluation`, puis évalué cinq fois
  contre le scénario `panne` ; l'échec vient des vraies passes, seule l'attente de l'espacement est abrégée
  (`next_attempt_at` ramené à maintenant), faute de quoi le seed attendrait plus de deux heures. Le geste est joué hors de
  la fin de minute, où `pg_cron` passerait avec le scénario `labels`.
- **Rejouable** : les choix manuels sont idempotents ; l'archivage n'est posé qu'une fois ; un message déjà en échec n'est
  pas rejoué. **Mesuré** : deux passages successifs rendent le même état.
- **Le seed constate** l'échec, les deux choix manuels, la pastille archivée portée et au moins une pastille de l'IA, et
  s'arrête en nommant la cause sinon. Un mail mis à la corbeille (le §45) n'est ni évalué ni compté.

**Ce que le jeu démontre** : des mails pastillés par l'IA dans la liste ; un mail corrigé à la main, dont la réévaluation
ne défait rien ; une pastille archivée affichée comme telle ; un mail dont l'évaluation a échoué, et le bouton qui la
relance.


## 47. Les prompts du connecteur : les cinq défauts, et un prompt ajouté par l'administratrice — `CRM-149` T4 (`docs/SPEC-mcp.md` §17.8)

**Les cinq défauts** de l'espace seedé viennent de la migration `0185`, qui les pose pour chaque espace existant : le vrai
chemin, sans rien d'écrit par le seed (`CLAUDE.md` §8). Ce sont ceux du `docs/SPEC-mcp.md` §17.4.

**Un prompt ajouté**, par PostgREST, **sous le jeton de l'administratrice** (Camille), comme l'écran l'ajoute :

| Champ | Valeur |
|---|---|
| Identifiant | `preparer-le-comite` |
| Titre | « Préparer le comité du lundi » |
| Description | « Fait le tour des affaires à discuter au comité commercial du lundi, sans rien modifier. » |
| Texte | quatre lignes : `crm_card_mine` et `crm_stale_card_list`, puis `crm_card_get` pour chacune, puis un tableau, et « Ne modifie rien » |

**Rejouable** : le prompt n'est ajouté que s'il manque ; un rejeu n'écrit rien.

**Les gardes du seed** : les cinq défauts sont présents ; le prompt ajouté l'est, et son auteur est l'administratrice. Une
garde qui échoue arrête le seed et nomme la migration `0185`.

**Ce que le jeu démontre** : Réglages ▸ Prompts du connecteur avec six prompts, dont un propre à l'espace ; dans un client
MCP connecté, les mêmes six, et le prompt ajouté rendu avec son en-tête d'espace.

## 48. Les tracks d'une organisation — `CRM-152` T4 (`docs/SPEC-organisations.md` §8.5)

*Vérifié le 2026-11-18 ; aucune donnée ajoutée.* Le jeu démontre déjà ce que `CRM-152` montre, par les rattachements du
§11 et du §41 :

| Organisation | Tracks (administratrice) | Ce que l'écran montre |
|---|---|---|
| Vertigo Conseil | Conseil & IA, Formation | **deux tracks** ; avec recettes ; la lectrice n'y voit que « Formation » |
| Atelier Lumen | Conseil & IA | un track, par l'affaire partagée du §41 ; avec recettes |
| Sogexia | Conseil & IA | un track, par « Migration ERP Sogexia » ; sans recette |
| Comptoir Vasseur, Imprimerie Duval | aucun | **aucun contact** ; « Aucun track » sur la fiche |
| Studio Meunier, Ville d'Annecy | aucun | un contact, lié à aucune affaire |

- **Le tri par contacts** a ses égalités (trois organisations à deux contacts) : le nom départage, comme le §8.2 le veut.
- **« Afficher plus » n'est pas démontré par le seed** : il faudrait plus de cinquante organisations, qui encombreraient le
  carnet de démonstration et défigureraient les preuves qui comptent ses sept organisations. La preuve E2E
  (`e2e/ui/organisations-recherche.spec.ts`) pose cinquante-cinq organisations préfixées par la clé de service et les
  retire après chaque test. *Limite nommée.*
- Les preuves qui s'appuient sur ce tableau : pgTAP `0174`, `e2e/api/liste-organisations.spec.ts`,
  `e2e/ui/organisations-recherche.spec.ts`, `mcp/tests/test_integration_organisations.py`.

## 49. L'inbox : un mail transféré, un expéditeur bloqué, un expéditeur inconnu — `CRM-156` T5 (`docs/SPEC-mail-subsystem.md` §32.12)

*Écrit le 2026-11-18, avant le code de T5 (décisions 945 et 947).* La section est placée **avant le §46**, comme le §45 :
la passe des pastilles doit trouver le mail qu'elle dépose. Tout passe par les vrais chemins : les mails sont **déposés
dans la boîte système** (`systeme@`) par IMAP, sur le serveur de développement, et **relevés par la vraie relève** de
`mail-sync` ; les gestes sont les RPC de l'écran, **sous le jeton de Camille**. *Précisé le 2026-11-19 avec le code* : la
boîte système, comme le §44, et non celle de Camille — un mail adressé à `admin@` « concerne » Camille, et son « Seulement
moi » cesserait de montrer le vide de « Non classés » que `CRM-139` démontre (mesuré : `e2e/ui/seulement-moi.spec.ts`).

| Message-ID | De | Objet | Ce qu'il démontre |
|---|---|---|---|
| `seed-inbox-inconnu@atelier-lumen.example` | Nora Nouveau `<nora.nouveau@atelier-lumen.example>` | Demande d'information — formation IA | **un expéditeur inconnu** : aucun contact de cette adresse ; « Créer des contacts » propose « Nora Nouveau » et l'organisation **Atelier Lumen**, tirée du domaine. **Transféré par Camille à Driss** (`transfer_message`) : Driss le lit dans son « Seulement moi », et sa cloche porte « Camille Aubert vous a transféré 1 mail » |
| `seed-bloque-avant@promo-flash.example` | Promo Flash `<offres@promo-flash.example>` | Promo flash : -50 % sur vos licences | **reçu avant le blocage**, puis mis à la corbeille par `block_sender` |
| `seed-bloque-apres@promo-flash.example` | Promo Flash `<offres@promo-flash.example>` | Dernière chance : -60 % sur vos licences | **déposé et relevé après le blocage** : il naît en corbeille, au nom de Camille, ni classé ni lu |

- **Le blocage** : `offres@promo-flash.example`, bloqué par Camille (`block_sender`) ; Réglages ▸ Expéditeurs bloqués en
  porte une ligne. Il n'est **jamais** levé par le seed.
- **Rejouable** : des `Message-ID` fixes ; un mail déjà en base n'est pas redéposé ; le transfert et le blocage ne sont
  écrits que s'ils manquent. Un rejeu après un déblocage à l'écran rebloque l'adresse : le seed rend son état.
- **Le constat**, sous la clé de propriétaire : le transfert à Driss existe, avec **une** notification `mail_transfer` ;
  l'adresse est bloquée ; les deux mails de « Promo Flash » sont en corbeille, effacés par Camille ; aucun contact ne
  porte l'adresse de Nora.
- **Ce que le seed ne fait pas** : il ne crée pas le contact de Nora (la liste à vérifier doit rester à démontrer), et les
  actions groupées ne laissent pas de trace propre — leurs effets sont ceux des gestes unitaires (§32.12).
- **Ce que cela change ailleurs** : « Non classés » compte un fil de plus pour l'administratrice (hors « Seulement moi »),
  la corbeille de l'inbox deux mails de plus ; Driss voit un mail de plus sous « Seulement moi », et sa cloche une
  notification non lue de plus. Les preuves qui comptent ces dossiers ou cette cloche sont révisées avec le seed
  (décision 51) : pgTAP `0029` (n° 9) et `0095` (n° 11 à 13), la garde « 8 quinquies ter » du seed, et les E2E de la
  cloche, des préférences et du sommeil d'un fil.


## 50. Les catégories et le fil d'une organisation — `CRM-153` T6 (`docs/SPEC-organisations.md` §9.5)

*Écrit le 2026-11-18, avant le code de T6.* Tout passe par les vrais chemins (`CLAUDE.md` §8) : le catalogue est créé par
**l'administratrice** (`admin@`) sous son jeton, par PostgREST ; les poses par **le business developer** (`bizdev@`) ; le fil
par les deux, sous leurs jetons. La mention notifie par le vrai déclencheur de la 0188 ; la modération est le vrai geste de
l'écran (la pierre tombale posée par un tiers).

| Catégorie | Couleur | État | Posée sur |
|---|---|---|---|
| Client | Bleu | active | Vertigo Conseil, Atelier Lumen |
| Partenaire | Vert | active | Vertigo Conseil |
| Fournisseur | Jaune | active | Imprimerie Duval |
| Ancien client | Gris | **archivée après sa pose** | Atelier Lumen — l'archivée encore portée, qui filtre et se retire |

**Le fil de Vertigo Conseil**, dans cet ordre :
1. **Driss** : « Leur DSI veut une démonstration avant la fin du mois. » — **mentionne Camille** : sa cloche porte « Driss
   Lemoine vous a mentionné à propos de Vertigo Conseil » ;
2. **Camille** : « Je la cale avec eux la semaine prochaine. », puis **corrigé** en « Je la cale avec eux mardi. » — la
   mention « modifié » ;
3. **Driss** : « Doublon, à ignorer. » — **retiré par Camille** : « Commentaire retiré par la modération ».

- **Les organisations visées évitent celles des preuves** : Sogexia et Studio Meunier (`e2e/ui/organisations-categories-
  liste.spec.ts`, `e2e/ui/organisation-fiche-commentaires.spec.ts`) et Comptoir Vasseur
  (`mcp/tests/test_integration_organisations.py`) ne portent aucune catégorie ni aucun commentaire du seed : ces preuves
  figent leurs catégories et leur fil.
- **Ce que cela change ailleurs** : la cloche de Camille compte une notification de plus ; la liste des organisations montre
  des pilules sous trois noms, et le filtre « Catégories » paraît.
- La section est **idempotente** : elle ne crée rien si le catalogue porte déjà « Client », et constate l'état attendu.

## 51. L'adresse d'expédition de Camille, testée — `CRM-157` T3 (`docs/SPEC-onboarding.md` §11.1)

*Écrit le 2026-11-19, avec le code.* L'étape « Déclarer votre adresse d'expédition » du guide se dit faite quand la
personne a une identité d'envoi **testée avec succès** (`status = 'ok'`). Les identités du seed naissent `pending` et le
seed ne force jamais cet état (§2.17) : sans ce paragraphe, l'étape resterait à faire pour tous.

- Le seed **teste l'identité par défaut de Camille** par la fonction `mail-connection-test`, sous son jeton — le geste
  « Tester la connexion » de Réglages ▸ Identités d'envoi (`docs/SPEC-mail-subsystem.md` §23.4). L'identité vise le
  Stalwart de développement, où le test réussit (§23.6). C'est la fonction qui écrit `ok`.
- **Celle de Driss reste `pending`** : l'étape est à faire pour lui, faite pour Camille — les deux états du guide.
- **Rejoué**, le test n'est relancé que si l'identité n'est pas déjà `ok` : la garde de trente secondes (`too_soon`) ne
  fait jamais échouer un second passage.
- **La boîte système et le domaine** de l'espace sont déjà démontrés : la boîte système est relevée par le seed et rendue
  `ok` par la relève (§2.17, INC-360), et l'espace porte `crm.p2enjoy.test`. **L'espace sans domaine** n'est pas seedé :
  le seed garde son espace unique (`CRM-005`) ; les preuves montent un espace jetable (`docs/SPEC-mail-subsystem.md`
  §33.6).

## 52. Deux mails Spam : l'un seul, l'autre aussi Lead — `CRM-159` T4 (`docs/SPEC-mail-subsystem.md` §31.13.8)

*Écrit le 2026-11-20, avant le code (décisions 957 et 958).* La section est placée **avant le §46**, comme les §45 et §49 :
la passe des pastilles doit trouver les mails qu'elle dépose. Tout passe par les vrais chemins : les mails sont **déposés
dans la boîte système** par IMAP et **relevés par la vraie relève** de `mail-sync` (le patron du §49 : la boîte système,
pour ne pas toucher au « Seulement moi » de Camille) ; leurs pastilles sont **posées par la vraie passe** contre le
scénario `labels` du simulateur, qui pose une pastille dont un mot du nom paraît dans l'objet ou le texte. Aucune ligne
`llm` n'est écrite à la main ; aucun drapeau n'est posé par le seed : la « Spam » de l'espace est cochée par la migration
`0193`.

| Message-ID | De | Objet | Pastilles attendues | Ce qu'il démontre |
|---|---|---|---|---|
| `seed-spam-seul@gains-express.example` | Gains Express `<promo@gains-express.example>` | Vous avez gagné un séjour de rêve | Spam | **masqué par défaut** : absent de « Non classés » et de ses compteurs ; « 1 fil masqué (Spam) » sous la liste, puis montré par « Spam » |
| `seed-spam-lead@leadboost.example` | LeadBoost `<contact@leadboost.example>` | 10 000 leads qualifiés pour votre équipe | Spam, Lead | **le caché l'emporte** : absent sous « Lead », montré sous « Spam » |

- Le texte du premier dit « spam » (« Ce message n'est pas un spam : vous avez été tiré au sort. Réclamez votre séjour
  avant ce soir. »), celui du second « spam » et « leads » (« Ce n'est pas du spam : nous vendons des fichiers de leads
  prêts à l'emploi, livrés sous 24 heures. ») — *précisé au code* ; aucun autre mot d'un nom de pastille : la règle du
  simulateur est lue telle qu'elle est (`supabase/docker/ollama-simulator/serveur.py`). Mesuré : Spam pour le premier, Lead et
  Spam pour le second.
- **Révisé avec lui** (décision 51) : la pgTAP `0180` mesure les fils Spam du seed avant son montage (n° 22, 23 et 30) ; la
  palette du manuel cherche « séjour rêve » (image `mails-masques`, §4.6), et l'inbox montre « 2 fils masqués (Spam) » sous
  les non classés (image `fils-masques`, §12.2).
- **Rejouable** : des `Message-ID` fixes ; un mail déjà en base n'est pas redéposé.
- **Le constat**, sous la clé de propriétaire : les deux mails existent hors corbeille, le premier porte Spam seule, le
  second Spam et Lead, posées par l'IA ; sinon le seed s'arrête en nommant la cause.
- **Ce que cela change ailleurs** : « Non classés » garde ses compteurs (les deux fils sont masqués) ; la table
  `mail_messages` compte deux messages de plus, et la pastille Lead un mail de plus. Les preuves qui comptent les messages
  de la table, ou les mails d'une pastille, sont révisées avec le seed (décision 51).

## 53. Une réponse reçue à la seule adresse d'une affaire — `CRM-160` (`docs/SPEC-mail-subsystem.md` §27.7)

*Écrit le 2026-11-20, avant le code (décisions 959 et 960).* Le défaut de `CRM-160` ne se démontre qu'avec une réponse qui
n'est adressée **qu'à** l'adresse `c-*` d'une affaire. Les mails reçus du §2.19 et du §35 le sont aussi, mais aucun ne
répond à un envoi d'une personne : ils ne montrent que la règle (ii).

- **Le message** : « Re: Proposition de refonte du monitoring (pièce jointe) », `Message-ID`
  `<seed-reponse-affaire@p2enjoy.test>`. Il est expédié par Driss (`bizdev@p2enjoy.test`, le correspondant de
  démonstration, INC-087) **à la seule adresse `c-*`** de « Refonte du monitoring — Vertuo » (`…d012`). Ses en-têtes
  `In-Reply-To` et `References` portent le `Message-ID` **réel** de l'envoi du §2.19 *ter*, lu en base : ce message est donc
  dans le fil de la proposition de Camille.
- **Le vrai chemin** : le message est **déposé par IMAP dans la boîte système**, comme au §49, puis **relevé** par la vraie
  relève de `mail-sync`, la même fonction que le §2.19. La relève le classe par la règle 1, l'adresse de l'affaire. Rien
  n'est écrit en table à la main (`CLAUDE.md` §8). *Précisé au code* : la soumission SMTP d'abord écrite n'apportait rien
  de plus qu'un dépôt, et le §2.19 a mesuré que l'ordre de remise par SMTP n'est pas garanti (INC-267).
- **La place** : avant le §46, comme le §49, pour que la passe des pastilles trouve ce mail.
- **Ce qu'il démontre** :
  - **Camille** n'est ni destinataire ni responsable de Vertuo, mais **la réponse la concerne** : elle a écrit dans le fil,
    règle (i). Sous « Seulement moi », le dossier de Vertuo lui montre sa proposition et cette réponse ;
  - **Driss** est concerné comme seul responsable de l'affaire, règle (ii) ;
  - **la lectrice** n'est pas concernée.
- **Rejouable** : le `Message-ID` est fixe, et un message déjà en base n'est pas redéposé. *Précisé au code* : l'état non
  lu de la réponse pour Camille est **rétabli** à chaque passage par `mark_message_unread`, sous son jeton, comme au §2.19
  *bis*. Ouvrir le fil de la proposition le marque lu tout entier, et le manuel l'ouvre pour montrer la pièce de l'envoi.
- **Le constat**, sous les jetons des trois personnes, par la colonne calculée `concerns_me` : vraie pour Camille et
  pour Driss, et aucune ligne pour la lectrice.
- **Ce que cela change ailleurs** : le dossier de Vertuo compte un message reçu de plus, pour tous. Les preuves qui comptent
  ses messages sont révisées avec le seed (décision 51) et nommées dans `docs/BACKLOG.md`. La règle (ii) change aussi
  « Seulement moi » pour les mails reçus déjà seedés dans des affaires : Driss les voit, et Camille celui de « Plateforme
  de billetterie », dont elle est coresponsable (`docs/SPEC-mail-subsystem.md` §27.7.5).

## 54. Un second espace, « Studio Lumen », et ses homonymes — `CRM-162` T3 (`docs/SPEC-deplacement-track.md` §14)

*Écrit le 2026-11-21, avant le code (décisions 964 et 968), accordé avec la session qui porte `CRM-161`, qui l'enrichit dans son
§55.* Le seed n'a eu qu'un espace jusque-là (`CRM-005`) ; le déplacement d'un track et le cloisonnement (`CRM-161`) en exigent
un second.

- **L'espace** : « Studio Lumen », adresse `studio-lumen` — il trie après « P2Enjoy SAS », l'espace par défaut ne change pas ;
  **créé par la fonction de la plateforme** (`platform_create_workspace`, qui tire son identifiant), sous le jeton du
  super-administrateur du seed, comme l'écran Plateforme ▸ Espaces, puis **retrouvé par son adresse** — aucun identifiant figé
  (décision 972) ; `admin@p2enjoy.test` en est l'administratrice ; la première section poussée (§54 ou §55) le crée, de
  façon idempotente, l'autre l'enrichit.
- **Ses homonymes**, posés sous le jeton de l'administratrice par les vrais chemins : l'étiquette « Secteur public » ; le champ
  commun du même nom et du même type qu'un champ du premier espace, et un autre du même nom et d'un type différent ; un contact
  de même e-mail qu'un contact du premier espace ; une organisation de même domaine. Le reste n'a **pas** d'homonyme.
- **Ce qu'il démontre** : l'aperçu du déplacement d'un track du premier espace vers « Studio Lumen » liste des référentiels
  réutilisés et créés, et un refus (le champ d'un autre type) ; le seed ne déplace rien.
- *Précisé au code* (2026-11-21) :
  - **l'ordre** : la section est jouée **après le §55**, qui crée l'espace ; elle meurt si l'espace manque ;
  - **les homonymes**, sous le jeton de Camille, par l'API de l'écran, chacun retrouvé avant d'être posé :
    - l'étiquette « Secteur public » ;
    - le champ « Secteur » (`secteur`, une liste : « Culture », « Secteur public ») — même nom, même type ;
    - le champ « Budget du client » (`budget-client`, un **texte** ; un montant au départ) ;
    - le contact « Nadia Benali » (`nadia.benali@vertigo-conseil.example`) ;
    - l'organisation « Vertigo Conseil » (`vertigo-conseil.example`) ;
  - **le constat**, par l'aperçu réel du super-administrateur (`track_move_preview`), rien n'étant écrit :
    - « Formation » réutilise « Secteur » et Nadia Benali, crée des champs, et refuse — « Budget du client » d'un autre type, et
      Driss, qui n'est pas membre de « Studio Lumen » ;
    - « Conseil & IA » réutilise Vertigo Conseil : une organisation n'est appariée que pour un contact **créé**
      (`docs/SPEC-deplacement-track.md` §7.4), et Nadia Benali, réutilisée, n'en cite aucune dans « Formation » ;
    - « Studio web » réutilise « Secteur public », que portent ses affaires ;
  - **les preuves révisées** (décision 51) : `0174` et `0176` retrouvaient « Vertigo Conseil » par son seul nom ; elles la
    cherchent dans l'espace du seed.

## 55. « Studio Lumen » habité : de quoi montrer le cloisonnement — `CRM-161` T2.b (`docs/SPEC-espace-courant.md` §12)

*Écrit le 2026-11-21, avant le code (décisions 965, 967 et 972), accordé avec la session qui porte `CRM-162` (§54).* Un membre de
deux espaces, Camille (`admin@p2enjoy.test`), doit voir dans chacun SES tracks, SES mails, ses non-lus dans le menu des espaces,
et sur les pages globales deux espaces de provenance.

- **L'espace**, s'il manque — par son slug `studio-lumen` : **créé par `platform_create_workspace`** sous le jeton du
  super-administrateur du seed (`plateforme@p2enjoy.test`), comme Plateforme ▸ Espaces, puis **Camille administratrice** par
  `platform_set_member`. Le §54 l'enrichit sans le recréer (décision 972 : l'identifiant figé est abandonné ; l'espace se
  retrouve par son slug).
- **Sa boîte système** : une boîte Stalwart propre, `lumen@<domaine personnel>`, ajoutée à `stalwart/provision.sh` (le vrai
  provisionnement, §11.4 de `docs/SPEC-mail-subsystem.md`), déclarée par `upsert_mail_inbound_account` sous le jeton de Camille,
  propriétaire nul — la boîte système de l'espace.
- **Sa structure**, sous le jeton de Camille, par les gestes de l'écran : le workflow de départ (`creer_workflow_de_depart`) ;
  le track « Productions » (`productions`) ; le channel « Tournages » (`tournages`) ; l'affaire « Clip — Maison Arlo »
  (`creer_affaire`).
- **Ses mails**, déposés par IMAP dans `lumen@` puis relevés par la vraie relève de `mail-sync` (patron du §49) :
  « Demande de devis — tournage d'un clip » (`<seed-lumen-devis@maison-arlo.example>`), **non classé et non lu** ; et
  « Repérages : les lieux retenus » (`<seed-lumen-reperages@maison-arlo.example>`), **classé dans l'affaire** par
  `classify_message` sous le jeton de Camille. Le menu des espaces montre donc « Studio Lumen » avec ses non-lus.
- **Ce qui sert les pages globales** (T3) : le contact « Inès Arlo » (`ines@maison-arlo.example`), l'organisation « Maison
  Arlo » (`maison-arlo.example`), le tableau d'objectifs « Saison 2027 », et une saisie de temps de Camille de 90 minutes sur le
  track « Productions », à la date du jour du seed.
- **Rejouable** : chaque objet est retrouvé par son nom ou son `Message-ID` avant d'être posé ; rien n'est dupliqué.
- **Les contrôles du seed qui comptaient sur toute la base** (les comptes entrants, les tracks, …) sont **restreints à l'espace
  du seed** dans le même changement : un second espace les ferait échouer au rejeu (décision 51).
- **Les preuves révisées** : `e2e/ui/accueil-channels.spec.ts` exigeait une base à un seul espace ; elle cible désormais son
  espace (demande de la session de livraison).

## 56. Les consignes de la plateforme — `CRM-165` (`docs/SPEC-mcp.md` §18.6)

*Écrit le 2026-11-24, avant le code.* Pour que l'onglet « Connecteur MCP » montre un texte, son auteur et sa date, et qu'un
assistant de démonstration le reçoive :
- **le texte**, écrit par **Sabine** (`plateforme@p2enjoy.test`, super-administratrice du seed) par
  `platform_set_connector_instructions`, sous son jeton : trois consignes d'usage, en français — « Avant de créer une affaire,
  cherchez-la avec crm_search pour éviter un doublon. », « Donnez toujours les montants avec leur devise. », « Pour tout
  envoi de mail, préparez-le avec crm_mail_prepare et laissez la personne le relire. » ;
- **rejouable** : le même texte réécrit n'écrit rien, et ne laisse aucune ligne de journal (§18.3) ;
- **le socle** n'est pas posé par le seed : le service `mcp` le publie à son démarrage ; le contrôle du seed constate le texte,
  pas le socle.

## 57. Le fuseau de « Studio Lumen » — `INC-216` (`docs/SPEC-modeles-emails.md` §8.6 bis)

*Écrit le 2026-11-25, avant le code.* Pour que le fuseau de l'espace se démontre, et qu'un même modèle rende deux heures différentes dans deux espaces :
- **« Studio Lumen »** reçoit `America/Montreal` par `workspace_set_timezone`, sous le jeton de **Camille** (`admin@p2enjoy.test`, son
  administratrice, §54) — la vraie fonction, jamais un `update` ;
- **l'espace principal** garde le défaut, `Europe/Paris` : il n'est ni réglé ni compté parmi les écarts ;
- **rejouable** : le même fuseau réécrit ne change aucune colonne, donc le déclencheur d'audit n'écrit aucune ligne ;
- **ordre** : la section est jouée après le §56, donc après la création de l'espace par le §54/§55.

## 58. Une mention d'organisation que le digest cite — `INC-361` : **retirée du jeu** (`docs/SPEC-etiquettes-digest.md` §5.2 bis)

*Écrit le 2026-11-25 (décision 1000) ; **revu le même jour, décision 1001** : le jeu ne porte pas cette mention.* La première version
faisait mentionner Driss par Camille dans le fil d'**Imprimerie Duval**, pour que le digest du jeu montre sa ligne d'organisation.
La campagne de la session de livraison l'a mise en défaut : une mention doit être **non lue** pour entrer dans le digest, et elle
ajoute donc une notification non lue à Driss — alors que plusieurs preuves comptent ses notifications (`notifications.spec.ts`,
`preferences-notifications.spec.ts`, `mentions-composeur.spec.ts`, le manuel `05-notifications`), « 2 non lues » devenant « 3 ».
Aucune autre personne du jeu n'y échappe : **Farida n'a aucune notification, par contrat** (`notifications-surface.spec.ts`,
`droits-interface.spec.ts`), et les boîtes de Camille sont comptées de même ; les autres comptes du realm n'ont pas de profil dans
l'espace. Une persona de plus ajouterait un membre à toutes les listes que le jeu fige, pour une ligne de digest.
- **Décision** : le jeu **ne pose aucune mention d'organisation**. Aucune assertion existante n'est relâchée.
- **La démonstration** de la ligne est reproductible sans le jeu : l'E2E `e2e/mail/digest.spec.ts` écrit, par les vrais gestes
  de l'écran sous le jeton de Camille, un commentaire sur « Imprimerie Duval » (créée par l'import du carnet, §8 tricies) qui
  mentionne Driss, lit le mail reçu dans la boîte de développement, puis **retire** le commentaire et la notification ; le pgTAP
  `0191` fait de même dans une transaction annulée. Le digest du jeu (§31) reste celui des mentions d'affaire.
- **Ce que cela change ailleurs** : rien — ni la cloche de Driss, ni le fil d'Imprimerie Duval.

## 59. Les couloirs du board — `CRM-130` T4 (`docs/SPEC-couloirs.md` §10 ; décisions 1007 et 1009)

*Écrit le 2026-11-28, avant le code de T4 (la migration T1 d'abord, le seed ensuite).*

### 59.1 Ce que le jeu porte

**Un channel de démonstration à soi**, comme « Checklists » (§28.1) : « Couloirs » (`…0c7041`, slug `couloirs`), dans le track `studio-web`, sur le workflow par défaut (`…051`, sept étapes). Les channels
existants servent des preuves de board — comptages, captures, fenêtre « fermée en écriture à Driss » de `maintenance` — que des couloirs déplaceraient ; **aucun couloir n'est posé ailleurs**.
Il porte **dix affaires**, nées par `public.creer_affaire` et avancées par `public.move_card` **sous le jeton de Driss** (jamais écrites à la main), aux titres stables :

| Affaire | Étape | Étiquette | Couloir qui la retient |
|---|---|---|---|
| « Couloirs — Cerfrance, cadrage » | Prospection | — | **hors couloir** |
| « Couloirs — Lycée Vauban, atelier » | Prospection | Prioritaire | « Prioritaires » (règle) |
| « Couloirs — Atelier jeunesse » | Prospection | — | « À traiter cette semaine » (manuel) |
| « Couloirs — Mairie de Rennes, données » | Relance | — | **hors couloir** |
| « Couloirs — Nordis, assistant » | Relance | Prioritaire | « À traiter cette semaine » (manuel) — **le manuel prime** sur « Prioritaires », qui la retiendrait aussi |
| « Couloirs — Dossier sans couloir » | Relance | — | **hors couloir** |
| « Couloirs — MGEN Loire, portail » | Négociation | Partenaire | « Négociations » (règle) |
| « Couloirs — Ville de Lyon, intranet » | Négociation | — | « Négociations » (règle) |
| « Couloirs — Sogexia, partenariat » | Négociation | Partenaire | « Négociations » (règle) |
| « Couloirs — Orange Cyberdefense, audit » | Réalisation en cours | — | **hors couloir** |

**Quatre couloirs**, dans cet ordre, chacun démontrant une chose : (1) « À traiter cette semaine » — **manuel**, portée channel, deux affaires (Atelier jeunesse, Nordis) ; (2) « Négociations » — **règle**
`{"step_id": <Négociation>}`, portée channel, trois affaires ; (3) « Prioritaires » — **règle** `{"label_id": <Prioritaire>}`, **portée track** (`studio-web`), **importé** dans « Couloirs », une affaire (Nordis est
retenue par le manuel, qui prime) ; (4) « Silencieuses depuis 30 jours » — **règle** `{"inactive_for_days": 30}`, portée channel, **replié** (état partagé), **vide** : le jeu ne peut pas forger
un événement d'affaire (les événements sont écrits par les déclencheurs : le script du seed le constate, « tous écrits par les triggers — le seed ne peut PAS en forger un »), et ses affaires sont neuves — c'est l'**état vide** du couloir. **Hors couloir : quatre affaires**, en haut du board. Total : 2 + 3 + 1 + 0 + 4 = 10.

### 59.2 Le vrai chemin

Les couloirs de portée channel et de portée track, leur règle et l'import s'écrivent par les **fonctions de `docs/SPEC-couloirs.md` §5.2 sous le jeton de l'administratrice** ; les affectations du couloir manuel (`lane_place`)
et l'état replié (`lane_set_collapsed`) **sous celui de Driss**, qui écrit les affaires du channel (§8). Les étiquettes sont celles du §30 (« Prioritaire », « Partenaire »), posées par `POST /card_labels` de Driss.
Rien n'est inséré dans `lanes`, `channel_lanes` ni `lane_members` à la main.

### 59.3 Convergence

**Par présence.** Un couloir est retrouvé par son nom dans sa portée ; un lien d'import, par le couple channel-couloir ; une affectation, par le couple couloir-rattachement ; l'état replié se pose s'il diffère. Une affaire est
retrouvée par son titre dans le channel (§28.3) et n'est ni recréée ni redéplacée.

### 59.4 Ce que les preuves en attendent

- Le jeu se **constate** : dix affaires actives, quatre couloirs liés au channel dans cet ordre, la répartition 2 / 3 / 1 / 0 / 4 rendue par `board_lane_assignment`, le quatrième couloir replié.
- **À partir de T4**, les E2E du board à couloirs **n'emploient que ce channel** (ceux de T2 et T3, écrits avant lui, travaillent sur `maintenance` sous des noms préfixés retirés après chaque test et sous le verrou de campagne : `docs/SPEC-couloirs.md` §6.4 et §7.6 ; T4 les y reporte) ; les gestes qui écrivent (créer, importer, refuser un conflit d'import, replier) travaillent sur un channel **jetable**, retiré à la fin.
- La règle d'inactivité se prouve sur une affaire jetable dont l'ancienneté est vieillie par `psql` (rôle de réplication, comme `docs/SPEC-test-harness.md` §3.20), puis retirée.
- **Ce que le jeu ajoute aux comptes figés** : un channel de plus (le dixième) et dix affaires de plus dans `studio-web` ; les harnais qui **comptent** les channels sont révisés dans la même tranche (ils **nomment** leurs listes, `docs/SPEC-test-harness.md` §3.20).

### 59.5 Ce que l'écriture du code a précisé (2026-11-29, `CRM-130` T4, décision 1059)

*Rien de ce qui précède n'est révisé : ce sont les points que le §59.1 laissait au code, relevés en l'écrivant.*

- **Entrer en « Négociation » exige un budget, et démarrer la « Réalisation » exige un lien, une date et un décideur** (les transitions exigeantes du workflow par défaut, `docs/SPEC-workflow-engine.md` §1.4) : le jeu **renseigne** ces valeurs, par `POST card_field_values` **sous le jeton de Driss**, au lieu de contourner la règle. Les trois affaires de « Négociation » portent un `budget` (64 000, 120 000, 95 000) ; « Orange Cyberdefense, audit » porte `budget` (54 000), `lien-proposition`, `date-signature-prevue` (2026-12-15) et `decideur-identifie` (oui), **et** le champ commun `siret` (`55210055400013`, par `card_common_field_values`), que la transition vers la réalisation exige aussi. **Sept valeurs de formulaire** s'ajoutent donc aux vingt-six du §36 (trente-trois), et une valeur de champ commun.
- **L'affaire avance étape par étape** (`move_card` rang par rang, jamais d'un saut) : la convergence se lit à l'**étape courante** — une affaire déjà plus loin n'est jamais ramenée, une affaire restée en route (un jeu interrompu) est reprise là où elle est. C'est le défaut que la première version du jeu avait (« à la création seulement »), constaté par la répartition des étapes.
- **Les affaires sont sans montant** (`creer_affaire` ne pose pas de montant) : l'entonnoir les compte **sans montant** (`affaires_sans_montant`) — dix rattachements de plus, aucun euro de plus, le prévisionnel intact.
- **Ce que le jeu ajoute aux comptes** (harnais révisés dans la même tranche, chacun avec son mot de révision) : un channel de plus (dix dans l'espace du seed), dix affaires (cinquante-six), sept valeurs de formulaire, quatre lignes d'entonnoir, un quatrième channel dans « Studio web » (l'ordre des onglets, les poignées de réorganisation), « Couloirs » lisible par la lectrice (aucun droit fin ne vise `studio-web`), et le titre « Couloirs — Orange Cyberdefense, audit » trouvé par la recherche « audi », « Couloirs — Sogexia, partenariat » par « Sogexia ».
- **Le report des E2E de T2 et de T3 (2026-11-29, décision 1069)** : le §59.4 est tenu. `e2e/ui/couloirs-board.spec.ts` **lit** le channel du jeu — quatre bandes dans leur ordre (2 / 3 / 1 / 0 affaires), « Hors couloir » (quatre affaires, en haut), dix cartes rendues une fois, « Silencieuses depuis 30 jours » replié pour tous que la lectrice déplie pour sa session seule — sans y écrire ; ce qui **écrit** (replier, déplier, créer, importer, placer des affaires dans un couloir manuel) travaille sur un **channel jetable** de `studio-web` (`e2e/ui/couloirs-jetable.ts` : `…0c7f01`, slug `essai-couloirs`, six affaires sur les trois premières étapes du workflow par défaut ; un second channel vide `…0c7f02` pour le seul scénario « deux channels »), retiré à la fin de chaque test avec ses affaires et ses couloirs préfixés « ZZ 130 ». Ces channels **ne sont jamais semés** : ils n'existent que le temps d'un test (un seul worker Playwright), et `scripts/verify-couloirs.sh` constate qu'aucun n'a laissé de reste. `maintenance` n'est plus employé par ces preuves.
- **Les comptes que la campagne de livraison a relevés ensuite** (2026-11-29, décision 1065 ; chacun révisé avec son mot « RÉVISÉ PAR `CRM-130` T4 », sans assouplir) : le refus d'archiver `prospection` annonce **seize** affaires (trois de plus, celles du channel à `Prospection`) ; l'effet d'une case « Exigé » sur `Perdu` annonce **quarante-quatre** entrées bloquées (dix de plus, aucune n'y étant déjà), celui de l'arête `Prospection → Relance` et l'étape initiale **quinze** ; le plan de restauration d'une version du workflow par défaut compte **cinquante-quatre** affaires ; la lectrice lit **sept** channels ; **huit** channels suivent le workflow par défaut ; la barre d'onglets du track « Studio web » compte deux arrêts de tabulation de plus avant « Coûts » (la poignée de déplacement et l'onglet de « Couloirs ») ; la matrice du temps porte une ligne de channel de plus (49 px), qui fait toucher le bord d'une fenêtre de 900 px à l'image du manuel « journée trop longue ».

## 60. Un message trop volumineux — `INC-393` T2 (`docs/SPEC-mail-subsystem.md` §38.7 et §38.10 ; décisions 1107 et 1126)

*Écrit le 2026-12-01 avec le code.* **Ce que le jeu porte.** Un courrier « **Export complet de la boîte — archive trop volumineuse** » (Message-ID `<seed-message-trop-volumineux@p2enjoy.test>`), de Léo Marchand à la boîte système, **non classé** : un corps de texte de la borne `MAIL_MAX_MESSAGE_MB` (40 Mio par défaut) plus un mébioctet — ≈ 41,5 Mo annoncés. Il est enregistré `body_skip_reason = 'too_large'`, `raw_size_bytes` la taille annoncée, **sans corps ni pièce** : l'écran de l'inbox montre son bloc d'avertissement (`docs/DESIGN_SYSTEM.md` §5.120), l'E2E `e2e/ui/message-trop-volumineux.spec.ts` le lit, le manuel l'illustre.

**Le vrai chemin (`CLAUDE.md` §8).** Le courrier est RÉELLEMENT soumis par SMTP authentifié (Stalwart), puis relevé par le vrai service `mail-sync`, qui lit sa taille annoncée avant tout corps et n'en garde que les en-têtes — aucune ligne n'est fabriquée en base. Le corps est fabriqué à l'exécution dans un conteneur à usage unique (`docker compose run`, son propre plafond de mémoire : le fabriquer dans le service même lui disputerait ses 512 Mio) ; aucun fichier n'est versionné.

**Convergence.** Rejouer le seed ne le renvoie pas (le message est reconnu par son `Message-ID`) ; les gardes du seed refusent un message mal enregistré : classé, sans la raison, sous la borne, avec un corps ou une pièce. **Ce que les preuves en attendent** : `e2e/ui/message-trop-volumineux.spec.ts` (le bloc, aucun corps, un message ordinaire sans bloc, le clavier, les quatre paliers), `mcp/tests` (tranche T4 : les deux outils de lecture rendent `body_skip_reason`), le chapitre 12 du manuel. **Précision de l'écriture** : le serveur de développement accepte un message de cette taille (mesuré : le courrier est livré et relevé en moins d'une minute).

## 61. Une boîte en erreur : de quoi montrer l'alerte — `CRM-167`

*Écrit le 2026-12-10, avant le code (`docs/SPEC-mail-subsystem.md` §39.7).* Un compte entrant de l'espace « Studio Lumen », propriétaire un membre de Lumen, dont le port est FERMÉ : la relève de `mail-sync` échoue pour de bon (`connection_refused`), la boîte passe en `error`, `error_since` est posée par le déclencheur — aucune ligne n'est fabriquée. L'alerte et le bandeau se démontrent en appelant la VRAIE fonction d'alerte avec l'horloge avancée de la marge. **Inchangé** : les trois comptes de l'espace principal dont une boîte système ; chaque espace garde exactement UNE boîte système. Le secret du compte est créé par le mécanisme d'exécution normal (Vault). Les harnais qui comptent les comptes (`verify-mail-inbound`) lisent la propriété (tous les secrets se déchiffrent, une boîte système par espace), non un total.
