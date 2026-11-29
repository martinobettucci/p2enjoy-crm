# Spécification — La plateforme : superadministrateurs, espaces, appartenances et attentes

Unité de backlog : `CRM-101` (`docs/BACKLOG.md`).
Décision : `docs/JOURNAL.md` 627 (arbitrages A1 à A4 du responsable, décisions techniques D1 à D8,
2026-10-20).
Documents liés : `docs/SPEC-session-sso.md` §6 (admission, révisée par le §4 ci-dessous),
`docs/SPEC-permissions-rls.md` §2 et §3, `docs/SPEC-identite.md` §5 (invariant du dernier
administrateur), `docs/SPEC-mcp.md` (le connecteur, qui s'appuie sur ce document), `docs/SCHEMA.md`
§1 bis, `docs/DAT.md` §7, `docs/DESIGN_SYSTEM.md` (section de l'écran, écrite avec la tranche T3),
`docs/manual.md` (chapitre 32 du plan public, écrit avec la tranche T4).

Écrite le 2026-10-20 **avant la première ligne de code**.

**Noms en anglais depuis la migration `0211`** (`INC-286` lot 2, §13) : les §5 à §10 de ce document emploient les noms **d'aujourd'hui** ; le §13 dit les correspondances avec les noms d'avant.

---

## 1. Objet, et ce que cette unité ne livre pas

**Le manque constaté.** Le CRM n'offre aucun écran pour créer un espace de travail, ni pour gérer
ses appartenances et ses attentes. `public.workspaces` n'est même pas inscriptible par un client :
`0021` n'accorde que `select` à `authenticated`. Un espace naît aujourd'hui par
`scripts/spark/amorcer-espace.sh`, sous la clé de service, sur instruction d'exploitation.
L'invitation d'un membre appartient à `CRM-070`, qui n'est pas commencée.

**Ce que livre `CRM-101` :**

- le **superadministrateur de la plateforme**, avec son amorçage unique (§2, §3) ;
- l'admission d'un superadministrateur sans appartenance (§4) ;
- les fonctions de la plateforme (§6) : créer, renommer et supprimer un espace, poser, changer et
  retirer une appartenance, inscrire et retirer une attente, accorder et retirer le drapeau ;
- l'écran `/plateforme` (§7), réservé aux superadministrateurs.

**Hors périmètre, et nommé comme tel :**

- l'écran d'un **administrateur d'espace** qui gère ses propres membres, et les **droits fins** par
  track et channel. Ils restent à `CRM-070`, qui pourra réutiliser l'écran du §7 limité à un espace ;
- le connecteur MCP et sa matrice : `docs/SPEC-mcp.md`, unités `CRM-102` à `CRM-104`. Le connecteur
  réutilise ici le drapeau, l'amorçage et le journal de la plateforme ;
- toute écriture chez LeLabs : le CRM ne crée, ne vérifie et ne retire aucun compte du SSO.

## 2. Qui est superadministrateur — arbitrage A1

**Est superadministrateur** la personne dont l'appel satisfait `app.is_superadmin()`, c'est-à-dire :

1. **ou bien** le jeton interne porte `lelabs_admin: true`, c'est-à-dire le rôle de realm `admin`
   de LeLabs (règle 2 du domaine, `docs/SSO.md` ; décision 597) ;
2. **ou bien** `public.superadmins` contient une ligne pour `auth.uid()`. C'est le **drapeau en
   base**, amorcé une seule fois (§3), puis accordé et retiré par un superadministrateur (§6.5).

**Ce que chacun des deux reçoit (décision 627, D7) :**

| | Porteur d'`admin` LeLabs | Superadministrateur en base |
|---|---|---|
| Gérer la plateforme (§6) et le connecteur MCP | oui | oui |
| Administrateur de **tout** espace, sans appartenance (décision 597) | **oui, inchangé** | **non** : il s'ajoute lui-même à un espace s'il veut y travailler (§6.3) |
| Admis à une session sans appartenance ni attente | oui (§6.1 bis de `SPEC-session-sso`) | **oui**, depuis cette unité (§4) |
| Durée de vie du pouvoir | celle du jeton, relu toutes les 300 s au plus | celle de la ligne ; un retrait agit à la requête suivante, la base étant relue à chaque appel |

Le drapeau en base **n'élargit aucune politique RLS des données métier**. Il n'ouvre que les
fonctions de la plateforme et du connecteur, qui le testent elles-mêmes. Un superadministrateur en
base sans appartenance ne lit donc ni track, ni affaire, ni coût. Ce choix est délibéré : un pouvoir
d'exploitation n'est pas un accès aux données commerciales. S'il en a besoin, il se donne une
appartenance, et ce geste est journalisé (§5.2).

## 3. L'amorçage unique — `CRM_SUPERADMINS_INITIAUX`

**Règle.** Tant que `public.superadmins` est **vide**, une personne dont l'adresse **vérifiée**
figure dans `CRM_SUPERADMINS_INITIAUX` devient superadministratrice à sa connexion admise. Dès qu'une
ligne existe, la variable **n'a plus aucun effet**. Le produit ne vide jamais la table : le dernier
superadministrateur ne se retire pas (§6.5). Seule une opération hors produit pourrait la vider, et
l'amorçage redeviendrait alors possible ; `platform_events` garde la trace de chaque amorçage
(§5.2).

- **Format de la variable :** des adresses séparées par des virgules ; les espaces de bord sont
  ignorés ; la comparaison se fait en minuscules. Une liste vide, l'absence de variable ou une
  adresse mal formée n'amorcent rien, sans erreur de démarrage : l'amorçage est facultatif, un
  porteur d'`admin` LeLabs gérant déjà la plateforme.
- **L'unique point d'écriture :** `app.bootstrap_superadmin(p_sub uuid, p_email text, p_name text,
  p_liste text[]) returns boolean`.
  - **Forme :** `SECURITY DEFINER`, `search_path` vide, propriétaire `postgres`, aucun privilège
    public (le schéma `app` n'est pas exposé).
  - **Ce qu'elle fait :** elle prend `pg_advisory_xact_lock(hashtext('p2enjoy-crm/superadmins'))`,
    puis vérifie que la table est vide et que l'adresse normalisée figure dans la liste normalisée.
    Si c'est le cas, elle crée le profil s'il manque (même chaîne de repli du nom que
    `ouvrir_session_sso`, `docs/SPEC-session-sso.md` §6.2, point 3), insère la ligne
    (`granted_by = null`), journalise `superadmin_bootstrapped` et rend `true`. Sinon, elle rend `false`
    sans rien écrire.
  - **Concurrence :** deux premières connexions simultanées de deux adresses listées n'amorcent
    qu'**une** personne. Le verrou sérialise, et la seconde trouve la table non vide.
- **Qui l'appelle**, et seulement après avoir vérifié le jeton LeLabs, l'adresse vérifiée
  (`email_verified = true`) et le rôle `verified` :
  - `public.ouvrir_session_serveur` et `public.renouveler_session_serveur`, qui reçoivent un
    paramètre de plus, `p_superadmins_initiaux text[] default '{}'`, et l'appellent **avant**
    l'admission ;
  - `public.mcp_register_account` (`docs/SPEC-mcp.md` §7), au retour du SSO du mandataire.
- **D'où vient la liste.** Le worker `session` la reçoit de `main/environnement.ts`, qui la remet à
  ce seul worker, et la passe à l'appel. Le service `mcp` la lit dans son propre environnement. La
  base ne lit aucune variable d'environnement.

**Pourquoi l'amorçage n'est pas fait par le script d'exploitation.** Cela aurait rouvert la clé de
service à la main pour un geste que la première connexion fait déjà, et l'amorçage d'Evoliz
(décision 27 de ce dépôt-là) a prouvé la forme retenue.

## 4. Admission révisée — un superadministrateur entre sans appartenance

`docs/SPEC-session-sso.md` §6.1, condition 3, devient :

> 3. la personne est **membre** d'au moins un espace, ou **attendue** à cette adresse par au moins
>    un, ou porte le rôle de realm **`admin`** (§6.1 bis), **ou est superadministratrice en base**
>    (`docs/SPEC-plateforme.md` §4).

Sans cette révision, le superadministrateur amorcé sur une base sans espace serait refusé
(`attente_espace`) et ne pourrait jamais créer le premier espace.

Mise en œuvre dans la migration `0089` :

- `public.ouvrir_session_sso(p_sub, p_email, p_nom, p_admin_lelabs boolean default false)` garde sa
  signature. Elle admet la personne et crée son profil quand une ligne `superadmins` existe pour
  `p_sub`, comme pour le porteur d'`admin`.
- `public.ouvrir_session_serveur` et `public.renouveler_session_serveur` reçoivent
  `p_superadmins_initiaux text[] default '{}'` et appellent `app.bootstrap_superadmin` avant
  `ouvrir_session_sso`. Les anciennes signatures sont retirées dans la même migration, comme l'a fait
  `0079`.
- **Le retrait** du drapeau agit à la prolongation suivante, donc au plus tard 300 s après. Sans
  autre motif d'admission, la session est supprimée (`attente_espace`).

La réponse de l'échangeur ne change pas (§5.4 de `SPEC-session-sso`). Le jeton interne **ne porte
pas** le drapeau en base : il est relu en base à chaque appel d'une fonction de la plateforme.

## 5. Modèle de données — migration `0089_plateforme.sql`

Ordinaire, non élevée, idempotente. Aucune donnée existante n'est modifiée.

### 5.1 `public.superadmins`

| Colonne | Type | Règle |
|---|---|---|
| `sub` | `uuid` | PK, FK `profiles` `ON DELETE CASCADE` |
| `granted_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` ; `null` pour l'amorçage |
| `granted_at` | `timestamptz` | non nul, `now()` |

**Personne ne la lit par l'API.** La RLS est activée **sans politique**, et tous les privilèges sont
retirés **nommément** à `anon` et `authenticated` (`docs/SCHEMA.md` §9, « un `revoke … from public` ne
suffit pas »). La lecture passe par `platform_list_superadmins()` et l'écriture par
`platform_set_superadmin()`, toutes deux gardées.

### 5.2 `public.platform_events`

| Colonne | Type | Règle |
|---|---|---|
| `id` | `bigint` | PK, identité |
| `actor_id` | `uuid` | FK `profiles` `ON DELETE SET NULL` ; `null` pour l'amorçage |
| `action` | `text` | non nul, `check` fermé (liste ci-dessous) |
| `workspace_id` | `uuid` | sans clé étrangère : l'entrée survit à la suppression de l'espace |
| `details` | `jsonb` | non nul, `'{}'` par défaut : identifiants et libellés **nécessaires**, jamais de jeton |
| `created_at` | `timestamptz` | non nul, `now()` ; indexée en ordre décroissant |

**Les gestes :**

- superadministrateurs : `superadmin_bootstrapped`, `superadmin_granted`, `superadmin_revoked` ;
- espaces : `workspace_created`, `workspace_updated`, `workspace_deleted` ;
- appartenances : `member_set`, `member_removed` ;
- attentes : `invitation_created`, `invitation_removed` ;
- connecteur : `mcp_grants_set` (`docs/SPEC-mcp.md` §8).
- adresses d'affaire : `card_addresses_regenerated`, détail `{card_address_prefix, count}` — `CRM-123`, migration `0144`
  (`docs/SPEC-cards.md` §3.6 point 7). *La purge `logs_purged` de `CRM-072` figure aussi dans le `check`.*

**Règles de la table :** ajout seul. Même fermeture que `superadmins` ; la lecture passe par
`platform_list_events()`. Rien ne la purge dans cette unité. La rétention fait partie de
`CRM-072`, journal d'audit et RGPD.

### 5.3 Fonctions d'appui

- **`app.is_superadmin() returns boolean`** : `STABLE`, `SECURITY DEFINER` (il lit `superadmins`,
  fermée à l'appelant), `search_path` vide. Elle rend `app.est_admin_lelabs() or exists(select 1 from
  public.superadmins where sub = auth.uid())`. Elle est exécutable par `authenticated` et
  `service_role`, et révoquée à `anon`.
- **`public.is_superadmin() returns boolean`** : `SECURITY INVOKER`, `EXECUTE` à `authenticated`
  seul. Elle rend `app.is_superadmin()`, et l'interface s'en sert pour afficher l'entrée de
  navigation (§7). C'est une aide d'interface, jamais une protection.
- **`app.require_superadmin()`** : elle lève `42501 reserve_aux_superadministrateurs` si
  `app.is_superadmin()` est faux. Chaque fonction du §6 l'appelle **en premier**, avant toute
  lecture.

## 6. Les fonctions de la plateforme

**Communes à toutes :**

- `SECURITY DEFINER`, `search_path` vide, propriétaire `postgres` ;
- `EXECUTE` révoqué à `public` et **nommément** à `anon`, accordé à `authenticated` seul ;
- garde `app.require_superadmin()` en premier ;
- chaque écriture journalise son geste dans la même transaction.

`SECURITY DEFINER` est nécessaire : un superadministrateur en base n'est membre d'aucun espace, et la
RLS de `workspace_members` et de `workspace_invitations` le refuserait. La garde écrite à la main est
la règle d'accès, et la suite pgTAP la prouve fonction par fonction.

### 6.1 Dictionnaire des refus

*Révisé par `CRM-120` (décision 762, `docs/SPEC-refus-404.md`) : un refus « introuvable » rend **HTTP 404**. Le corps garde le
code `P0002` et le message ; en base, le refus se lit `SQLSTATE = 'PGRST'`. Avant, PostgREST rendait 500.*

| SQLSTATE | Message | Cause |
|---|---|---|
| `42501` | `reserve_aux_superadministrateurs` | l'appelant n'est pas superadministrateur, anonyme compris |
| `P0002` (HTTP 404) | `espace_introuvable` | l'espace n'existe pas |
| `P0002` (HTTP 404) | `profil_introuvable` | la personne visée n'a pas de profil |
| `22023` | `nom_invalide` | nom vide après `btrim`, ou plus de 120 caractères |
| `22023` | `identifiant_invalide` | slug hors de `^[a-z0-9]+(-[a-z0-9]+)*$`, ou hors de 2 à 63 caractères (la règle de `amorcer-espace.sh`, rendue exacte) |
| `22023` | `domaine_invalide` | domaine entrant non vide qui n'est pas un nom de domaine en minuscules |
| `22023` | `role_invalide` | rôle hors de `admin`, `business_developer` et `viewer` |
| `22023` | `adresse_invalide` | adresse d'attente qui ne respecte pas la règle de `workspace_invitations` |
| `22023` | `confirmation_incorrecte` | l'identifiant saisi pour supprimer ne correspond pas |
| `23505` | `identifiant_pris` | slug déjà employé |
| `23514` | `last_workspace_admin` | l'invariant existant (`0021`), **remonté tel quel** |
| `P0001` | `dernier_superadministrateur` | retrait de la dernière ligne de `superadmins` |
| `22023` | `invalid_card_address_prefix` | préfixe d'adresse d'affaire hors forme — `CRM-123`, `docs/SPEC-cards.md` §3.6 point 2 |

### 6.2 Espaces

| Fonction | Effet |
|---|---|
| `platform_list_workspaces() returns table(id, name, slug, inbound_domain, members, administrators, invitations, created_at, card_address_prefix, card_addresses_to_regenerate)` | **Tous** les espaces, triés par nom puis par slug, avec leurs compteurs. *Depuis `CRM-123`* : le préfixe des adresses d'affaire et le nombre d'affaires hors de ce préfixe |
| `platform_regenerate_card_addresses(p_workspace_id uuid) returns integer` | `CRM-123`, migration `0144` : tire une nouvelle adresse au préfixe courant pour chaque affaire de l'espace qui ne le porte pas, corbeille comprise ; rend leur nombre. Journal : `card_addresses_regenerated`, seulement si une adresse a changé (`docs/SPEC-cards.md` §3.6 point 7) |
| `platform_create_workspace(p_name text, p_slug text, p_inbound_domain text default null) returns uuid` | Crée l'espace, `settings = '{}'`. **Aucun membre ni workflow** : le premier administrateur, inscrit ensuite (§6.3, §6.4), est accueilli par le guide de démarrage (`CRM-094`), qui pose le workflow de départ. Journal : `workspace_created` |
| `platform_update_workspace(p_id uuid, p_name text, p_inbound_domain text, p_card_address_prefix text default null) returns void` | Renomme l'espace, ou change ou retire son domaine entrant. **Le slug ne se modifie pas** : il nomme les dossiers IMAP et les adresses d'amorçage. C'est le même motif que `docs/SPEC-administration-arborescence.md` §5.3. Journal : `workspace_updated`, avant et après. *Depuis `CRM-123` (migration `0144`)* : règle aussi le préfixe des adresses d'affaire — `null` le laisse tel quel —, et le journal porte le préfixe avant et après |
| `platform_delete_workspace(p_id uuid, p_confirm_slug text) returns void` | Exige `p_confirm_slug = slug`, puis supprime l'espace. La cascade et l'ajournement des contraintes viennent de `0085` (décision 619). Journal : `workspace_deleted` avec nom, slug et compteurs. **Irréversible** : seule la restauration d'une sauvegarde le défait (`CRM-080`), et l'écran le dit (§7.4) |

### 6.3 Appartenances

| Fonction | Effet |
|---|---|
| `platform_list_members(p_ws uuid) returns table(user_id, name, role, superadmin, created_at)` | Les membres, administrateurs d'abord puis par nom |
| `platform_set_member(p_ws uuid, p_user uuid, p_role text) returns void` | Insère l'appartenance ou change son rôle. Le profil doit exister. Le premier membre d'un espace doit être `admin` : l'invariant de `0021` le refuse sinon, et le refus remonte. Journal : `member_set`, ancien et nouveau rôle |
| `platform_remove_member(p_ws uuid, p_user uuid) returns void` | Retire l'appartenance, sans effet si elle n'existe pas. Le dernier administrateur est refusé par l'invariant (`last_workspace_admin`). Les droits fins de la personne dans l'espace sont retirés par les cascades existantes, ou à défaut retirés explicitement dans la même transaction ; la règle est mesurée en T1 avant d'être écrite. Journal : `member_removed` |

**Qui peut être posé comme membre ?** Une personne qui a déjà un **profil** : elle s'est connectée
au moins une fois et a été admise. Une personne jamais venue s'inscrit comme **attente** à son
adresse (§6.4). Le CRM ne conserve pas d'adresse dans `profiles` (`docs/SCHEMA.md` §1). La recherche
de personnes porte donc sur les noms.

### 6.4 Attentes

| Fonction | Effet |
|---|---|
| `platform_list_invitations(p_ws uuid) returns table(email, role, invited_by_name, created_at, refusal_reason, first_refused_at, last_refused_at, refusal_count)` | Les attentes de l'espace |
| `platform_create_invitation(p_ws uuid, p_email text, p_role text) returns void` | Inscrit l'attente, adresse normalisée, `invited_by = auth.uid()`. Une attente existante pour la même adresse est **remplacée** : changer le rôle d'une attente, c'est la retirer puis la réinscrire (`docs/SPEC-session-sso.md` §7.2), et la fonction le fait en une transaction. Journal : `invitation_created` |
| `platform_remove_invitation(p_ws uuid, p_email text) returns void` | Retire l'attente, sans effet si elle n'existe pas. Journal : `invitation_removed` |

Une attente `admin` dans un espace sans administrateur se consomme à la première connexion. Une
attente non administratrice dans un tel espace **reste en suspens** jusqu'à l'arrivée d'un
administrateur (décision 593) : l'écran l'affiche comme telle (§7.3).

### 6.5 Personnes et superadministrateurs

| Fonction | Effet |
|---|---|
| `platform_list_profiles(p_search text default null, p_limit int default 50) returns table(id, name, workspaces, superadmin, created_at)` | Les profils, filtrés par nom (`ilike`, sans accent comme la recherche globale), bornés à 200 |
| `platform_list_superadmins() returns table(sub, name, granted_by_name, granted_at)` | Les superadministrateurs **en base**. Les porteurs d'`admin` LeLabs n'y figurent pas : le CRM ne les connaît que par leur jeton (§10) |
| `platform_set_superadmin(p_user uuid, p_active boolean) returns void` | Accorde le drapeau (profil exigé) ou le retire. La **dernière** ligne ne se retire pas (`dernier_superadministrateur`), même par un porteur d'`admin` LeLabs : la plateforme garde toujours un superadministrateur en base, indépendant du SSO. Journal : `superadmin_granted` ou `superadmin_revoked` |
| `platform_list_events(p_before bigint default null, p_limit int default 50) returns table(id, actor_name, action, workspace_id, details, created_at)` | Le journal, pagination par curseur, le plus récent d'abord, borné à 200 |
| `platform_list_users(p_search text default null, p_limit int default 200) returns table(id, name, created_at, superadmin, workspaces, mcp_last_active_at)` | **T6, arbitrage A6 (2026-10-21).** Les utilisateurs du CRM, c'est-à-dire les profils, filtrés par nom comme `platform_list_profiles` (sans accent, métacaractères échappés), dans l'ordre des noms, bornés à 200. `workspaces` est un tableau JSON `[{"slug", "name", "role"}]` des appartenances, dans l'ordre des noms d'espace ; `mcp_last_active_at` vient de `mcp_accounts`, nulle pour qui n'est jamais venu au connecteur. Lecture seule, rien n'est journalisé. Migration propre à T6, prochain numéro libre au moment de l'écrire |

## 7. L'écran `/plateforme`

Section de la webapp **réservée aux superadministrateurs**. Composition détaillée, tokens et états :
`docs/DESIGN_SYSTEM.md` §5.56, écrite avec la tranche T3 **après lecture intégrale** du design system.
Ce qui suit fixe le contrat.

### 7.1 Accès

- **L'entrée de navigation** « Plateforme » (icône `ShieldCheck`) apparaît dans la barre latérale,
  après « Réglages », si et seulement si `public.is_superadmin()` rend vrai. La coquille fait
  l'appel à son montage ; un retrait du drapeau la fait disparaître au rechargement suivant, et la
  base refuse dès l'appel suivant.
- **Une adresse ouverte sans le drapeau** (`/plateforme` et ses sous-adresses) rend l'état de
  refus : « Cette section est réservée aux superadministrateurs de la plateforme. » Aucune requête
  métier ne part. La base refuserait de toute façon, et c'est elle qui fait foi (`CLAUDE.md` §10).

### 7.2 Composition

L'écran porte trois onglets, sous forme de liens dans l'adresse :

| Onglet | Adresse | Ce qu'il porte |
|---|---|---|
| **Espaces** | `/plateforme/espaces` | Le tableau des espaces (nom, slug, membres, administrateurs, attentes) et l'action « Nouvel espace ». Une ligne ouvre la fiche de l'espace (§7.3) |
| **Superadministrateurs** | `/plateforme/superadmins` | La liste des superadministrateurs en base, « Ajouter » (recherche dans `platform_list_profiles`) et « Retirer ». Une note rappelle que les porteurs d'`admin` LeLabs le sont aussi |
| **Utilisateurs** | `/plateforme/utilisateurs` | **T6, arbitrage A6.** Tous les utilisateurs du CRM, avec une recherche par nom : leurs espaces et leurs rôles (chaque espace mène à sa fiche), le drapeau, leur dernière activité au connecteur ou « Jamais connecté », la date de leur profil. Lecture seule : les gestes restent dans la fiche d'un espace et dans l'onglet des superadministrateurs. Placé entre « Espaces » et « Superadministrateurs » |
| **Journal** | `/plateforme/journal` | Le journal paginé, en lecture seule |

`CRM-103` ajoute un dernier onglet, **Connecteur MCP** (`docs/SPEC-mcp.md` §8).

**Qui est un utilisateur (A6).** Une personne qui a un **profil** : elle a été admise au moins une fois. Un compte
venu seulement au connecteur, sans profil, n'en est pas un : il paraît dans l'onglet « Connecteur MCP » (`CRM-103`).
Les porteurs d'`admin` LeLabs figurent dans la liste s'ils ont un profil ; leur rôle de domaine n'est pas affiché, le
CRM ne le connaissant que par leur jeton (§10). Une phrase sous le titre le dit.

### 7.3 Fiche d'un espace — `/plateforme/espaces/:slug`

- **En-tête :** le nom et le slug, puis « Modifier » (nom et domaine entrant, formulaire **dans le
  flux** — le design system n'admet aucune modale, §5.13) et « Supprimer l'espace » (zone de danger,
  en bas de fiche).
- **`CRM-123`** (décision 804, `docs/SPEC-cards.md` §3.6 points 5, 7 et 9 ; forme au `docs/DESIGN_SYSTEM.md` §5.56) :
  - « Modifier » reçoit le préfixe des adresses d'affaire, passé par `platform_update_workspace(…,
    p_card_address_prefix)` ;
  - une section « Adresses des affaires » donne le décompte des affaires hors du préfixe courant ;
  - lorsque ce décompte est non nul, elle offre « Régénérer les adresses »
    (`platform_regenerate_card_addresses`), avec confirmation dans le flux.
- **Section Membres :**
  - un tableau (nom, rôle, superadministrateur, depuis) ;
  - un sélecteur de rôle par ligne, qui écrit à la sélection puis relit l'état ;
  - « Retirer » avec confirmation ;
  - « Ajouter un membre », qui recherche une personne connue et choisit son rôle.
- **Section Attentes :**
  - un tableau (adresse, rôle, invitée par, depuis), avec l'étiquette « En suspens » quand l'espace
    n'a aucun administrateur et que l'attente n'est pas `admin` ;
  - « Inscrire une attente » (adresse et rôle) et « Retirer ».
- **Un espace sans administrateur** affiche un bandeau d'avertissement : « Aucun administrateur :
  inscrivez une attente administratrice ou ajoutez un administrateur. »

### 7.4 Supprimer un espace

Une confirmation **dans le flux**, sous sa commande — jamais une modale (`docs/DESIGN_SYSTEM.md`
§5.13, §5.56) :

- elle nomme ce qui disparaît, à partir des données déjà lues — membres et attentes —, puis dit en
  une phrase que tout ce que l'espace contient part avec lui (tracks, affaires, workflows,
  messagerie) ;
- elle dit que la suppression est **définitive**, et que seule la restauration d'une sauvegarde la
  défait ;
- elle exige de **saisir le slug** ; le bouton reste inactif tant que la saisie diffère.

La base revérifie la saisie (`confirmation_incorrecte`).

### 7.5 États et refus

- Chaque vue traite les états de chargement, de liste vide, d'erreur et de refus.
- **Traduction des refus :** chaque code du §6.1 reçoit un message dans `webapp/src/i18n` ; un code
  inconnu reçoit le message générique, **jamais** le texte brut de la base.
- **Après chaque écriture, l'état est relu** auprès du serveur, jamais déduit localement : c'est la
  convention de `CRM-075`.

### 7.6 Code

Les motifs sont repris de `CRM-075` (`webapp/src/lib/administration-arborescence.ts`,
`webapp/src/app/AdministrationArborescence.tsx`) :

- **logique pure et appels :** `webapp/src/lib/plateforme.ts`, avec son test ;
- **composants :** `webapp/src/app/Plateforme*.tsx` ;
- **textes :** `webapp/src/i18n`.

Aucune règle de droit n'est calculée dans le navigateur.

## 8. Seed

`docs/SPEC-seed.md` §19 ; section `8 unvicies` de `supabase/seed/apply-seed.sh`.

- **Comptes Keycloak.** `keycloak/realm-lelabs.json` reçoit un compte **« Sabine Plateforme »**
  (`plateforme@p2enjoy.test`, rôle `verified` seul, identifiant stable `5eed…0018`), membre d'**aucun** espace.
- **Variable de développement.** L'overlay `docker-compose.dev.yml` donne à `CRM_SUPERADMINS_INITIAUX` cette adresse
  pour défaut ; `.env.example` la laisse vide, comme en production.
- **L'amorçage passe par une vraie connexion** (`sso_jeton_interne`), jamais par une insertion directe
  (`CLAUDE.md` §8). Le seed constate ensuite, par `public.is_superadmin()` sous le jeton de Sabine, que le drapeau
  est posé, et s'arrête sinon.
- **Aucun espace de démonstration n'est créé** — *révisé le 2026-10-20 en écrivant la tranche T4, avant le code du
  seed*. La première rédaction prévoyait un espace « Atelier ». Mesuré : de nombreuses preuves tiennent pour acquis
  que le seed porte un **unique** espace (`CRM-005`). C'est le cas de la suite `0003`, des démontages de
  `e2e/ui/premier-lancement.spec.ts` et `e2e/ui/guide-flottant.spec.ts`, et de l'espace « premier par ordre de nom »
  qu'emploie `e2e/ui/objectifs.spec.ts` (« Atelier » précéderait « P2Enjoy SAS »). La création, les appartenances,
  les attentes et la suppression se démontrent donc dans l'E2E de la plateforme, qui rend la base telle qu'il l'a
  trouvée. La fiche de l'espace seedé, avec ses trois membres et l'attente d'`attendu@`, sert de démonstration en
  lecture.
- **Convergence :** la seconde connexion ne fait rien de plus, la table n'étant plus vide.

## 9. Preuves

| Niveau | Preuve |
|---|---|
| pgTAP | `supabase/tests/0084_plateforme.test.sql` : forme et fermeture des tables, privilèges mesurés dans le catalogue, refus `42501` de **chaque** fonction pour l'anonyme, la lectrice et un administrateur d'espace non superadministrateur ; succès pour un superadministrateur en base et pour un porteur de `lelabs_admin` ; amorçage unique (seconde adresse listée sans effet, adresse non listée sans effet, liste vide sans effet) ; dernier superadministrateur ; invariant du dernier administrateur remonté ; suppression d'un espace peuplé ; journal écrit par chaque geste ; admission révisée (§4) ; **mutations** de la migration, chacune rouge |
| Unitaires | `webapp/src/lib/plateforme.test.ts` (traduction des refus, validation de forme du slug, confirmation) ; tests des composants ; `supabase/functions/session` (liste remise au seul worker `session`, transmise à l'appel) |
| API | `e2e/api/plateforme.spec.ts`, aux **jetons réels** du seed : chaque fonction refusée en requête directe à l'anonyme, à la lectrice et à l'administrateur d'espace ; succès de Sabine ; amorçage unique constaté après une vraie connexion |
| E2E | `e2e/ui/plateforme.spec.ts` : souris et clavier seul. Création d'un espace, membre posé, rôle changé, attente inscrite, suppression confirmée par saisie ; effets relus en base ; refus d'interface pour un non-superadministrateur ; captures aux quatre paliers, observées |
| Harnais | `scripts/verify-plateforme.sh` : traçabilité, catalogue, suites, dégradations réelles et restauration constatée |

## 10. Limites connues

- **Les porteurs d'`admin` LeLabs ne sont pas listés** : le CRM ne les connaît que par leur jeton.
  L'onglet le dit.
- **Une attente ne peut pas être refusée pour l'adresse d'un membre existant** : l'adresse des
  membres n'est pas conservée (minimisation). L'attente se consomme sans effet, `on conflict do
  nothing`.
- **La suppression d'un espace est irréversible** hors restauration d'une sauvegarde.
- **Un superadministrateur en base peut se donner une appartenance** dans tout espace. Le geste est
  journalisé, et c'est voulu : il administre la plateforme.

## 11. Production

Les opérations sont détaillées dans `docs/PROD_MIGRATIONS.md` §3, « en attente ».

1. Appliquer la migration `0089`, instantané d'abord.
2. Le propriétaire du Spark pose `CRM_SUPERADMINS_INITIAUX` (facultative) : l'adresse LeLabs du
   responsable.
3. Redéployer les fonctions edge (`session`) et la webapp.
4. **Constat :** la première connexion du responsable amorce le drapeau, et `/plateforme` liste les
   espaces de production.

## 12. Découpage en tranches

| Tranche | Contenu |
|---|---|
| T1 | Migration `0089`, sa suite pgTAP, les types régénérés, `docs/SCHEMA.md` |
| T2 | La fonction `session` : la liste remise et transmise, l'amorçage et l'admission exercés par une vraie connexion ; preuves unitaires et d'API |
| T3 | L'écran `/plateforme` (Espaces, Superadministrateurs, Journal) ; `docs/DESIGN_SYSTEM.md` après lecture intégrale ; preuves unitaires |
| T4 | Seed, E2E, captures observées, manuel (chapitre 10 du corps et ligne 17 *bis* du sommaire ; la ligne 17 est révisée, l'invitation n'étant plus une opération d'exploitation), `verify-plateforme.sh`, campagnes |
| T5 | Livraison en production et constat |
| T6 | **L'onglet « Utilisateurs »** (arbitrage A6, 2026-10-21) : `platform_list_users` et sa migration, pgTAP (refus sans le drapeau, recherche, bornes, espaces et connecteur), types ; l'onglet, `docs/DESIGN_SYSTEM.md` §5.56 ; API aux jetons réels, E2E à la souris et au clavier, captures, manuel (chapitre 10), campagnes |

---

## 13. La plateforme en anglais — `INC-286` lot 2 (décisions 658, 1004, 1030 et 1050)

*Écrite le 2026-11-29 **avant la première ligne de code** (`CLAUDE.md` §5), par la session `p2enjoy-crm-06`, sur le modèle exact du lot 1 (`docs/SPEC-mcp.md` §19). Unité de backlog : `docs/BACKLOG.md`, « Lot H — `INC-286` lot 2 ». Plan d'origine : `docs/INCONSISTENCY_REPORT.md` `INC-286`, lot 2. Règles de nommage : `docs/DAT.md` §12 bis. **Arbitré par le responsable le 2026-11-29** (décision 1050, point 4 : lots 2 à 10 maintenant, lot par lot). La liste ci-dessous est **relevée de nouveau au catalogue** de la base de développement (migrations jusqu'à `0209`) le 2026-11-29, comme le plan l'exige : elle ajoute au plan les onze fonctions d'appui `app.*` du domaine et les clés du détail du journal (§13.1).*

### 13.1 Ce que l'unité fait, et ce qu'elle ne fait pas

**Elle fait.** Elle renomme **tout ce que la plateforme stocke ou expose en français** : le journal (`plateforme_journal`), ses colonnes, ses index, contraintes, séquence et déclencheurs, les **valeurs** de son geste et les **clés** de son détail ; les deux colonnes du drapeau (`superadmins`) ; les seize fonctions `plateforme_*` et `est_superadmin` de `public`, leurs paramètres et les clés de leurs réponses ; les onze fonctions d'appui du domaine dans `app` (le plan n'en nommait que trois : les huit autres portent le même vocabulaire et sont appelées par les premières — les laisser au lot 8 les ferait renommer deux fois, et le domaine à demi). Le journal déjà écrit est **converti, ses lignes restent lisibles** ; le drapeau déjà accordé est conservé tel quel. La webapp, le seed, les tests, les scripts et les documents suivent **dans le même changement** (décision 658, règle 10 : directement, sans alias).

**Elle ne fait pas.**
- **Aucune fonctionnalité nouvelle**, aucun écran changé (« l'écran `/plateforme` est identique à l'œil », ses captures le montrent), aucune règle d'accès modifiée : chaque fonction garde sa garde (`exiger_superadmin` → `require_superadmin`, appelée **en premier**, §6) et ses privilèges, un par un.
- **Les codes d'erreur** (`reserve_aux_superadministrateurs`, `dernier_superadministrateur`, `espace_introuvable`, `profil_introuvable`, `nom_invalide`, `identifiant_invalide`, `identifiant_pris`, `domaine_invalide`, `role_invalide`, `adresse_invalide`, `confirmation_incorrecte` — §6.1) **restent** : ils sont le lot 7, avec la table de traduction de la webapp.
- **Les fonctions de session** (`ouvrir_session_sso`, `ouvrir_session_serveur`, `renouveler_session_serveur`) : les **corps** de `ouvrir_session_serveur` et `renouveler_session_serveur` sont repris (ils appellent `app.amorcer_superadmin` et `app.est_superadmin_pour`) ; celui d'`ouvrir_session_sso` ne l'est pas (il ne cite que `public.superadmins` et sa colonne `sub`, inchangées, §13.3 point 6) ; leurs **noms et paramètres** restent (`p_superadmins_initiaux`, `p_nom`, `p_expire_le`…) : lot 5. La fonction edge `session` n'appelle aucune fonction renommée ici : elle n'est pas touchée.
- **La variable d'environnement `CRM_SUPERADMINS_INITIAUX`** (§3, §11) **reste dans ce lot** : c'est un contrat d'exploitation, et la renommer demande une opération manuelle du propriétaire du Spark en production. **Le responsable a décidé de la renommer** (`docs/JOURNAL.md` décision 1056, point 2) : le renommage (`CRM_INITIAL_SUPERADMINS`) est inscrit au **lot 5** du plan d'`INC-286` (la fonction de session et son paramètre `p_superadmins_initiaux`), avec son geste de production et le README ; il ne dépend pas de ce lot.
- **`app.est_admin_lelabs`** (le drapeau du domaine `lelabs.tech`), les **politiques RLS** (lot 9), les noms de **déclencheurs** des autres tables (lot 8), le **code applicatif français** (règle 9 ; lot 10) : inchangés. **Le verrou consultatif `p2enjoy-crm/superadmins`** (la chaîne que hache `pg_advisory_xact_lock`, §3 et §6.5) **ne change pas** : c'est une valeur, pas un identifiant stocké, et la changer ferait cohabiter deux verrous pendant un déploiement.

**Connecteur MCP** (`CLAUDE.md`, « Toute fonctionnalité pose la question du connecteur MCP ») : **les deux questions ne se posent pas** — aucune fonctionnalité nouvelle ni modifiée, aucune famille nouvelle. Le service `mcp` n'appelle aucune fonction renommée (relevé : seuls deux fichiers de test le citent, `mcp/tests/test_integration_oauth.py` et `mcp/tests/test_politique.py`). Les corps des fonctions `mcp_*` du lot 1 qui lisent `superadmins`, `est_superadmin` ou le journal sont **repris** (§13.3, point 6), leurs noms inchangés.

### 13.2 Les correspondances

**Tables** (règle 1 : au pluriel, préfixées par l'objet parent) :

| Avant | Après | Contenu |
|---|---|---|
| `plateforme_journal` | `platform_events` | un geste de la plateforme par ligne, en ajout seul (§5.2) |
| `superadmins` | `superadmins` | **inchangée** (déjà conforme) ; seules ses deux colonnes changent |

*Pourquoi `platform_events`* : une ligne est un événement (comme `mcp_calls` : une ligne est un appel) ; `platform_journal` n'est ni au pluriel ni un nom de ligne ; `platform_audit_logs` prêterait à confusion avec `audit_log` (le journal d'audit de l'espace, `docs/SPEC-audit.md`). *Choix de l'agent, à relire.*

**Colonnes** (règle 2 ; une notion garde un seul nom — celui de `audit_log` pour ce que les deux journaux ont en commun, celui de `mcp_grants` pour le drapeau) :

| Table | Avant | Après |
|---|---|---|
| `platform_events` | `acteur` | `actor_id` (comme `audit_log.actor_id`) |
| | `geste` | `action` (comme `audit_log.action`) |
| | `cible` | `details` (comme `audit_log.details`) |
| | `cree_le` | `created_at` |
| | `id`, `workspace_id` | inchangées |
| `superadmins` | `accorde_par` | `granted_by` (comme `mcp_grants.granted_by`) |
| | `accorde_le` | `granted_at` |
| | `sub` | inchangée |

**Index, contraintes, séquence, déclencheurs** (renommés par `alter … rename`, **relevés au catalogue** — un nom oublié casserait un `alter` plus tard) :
`plateforme_journal_pkey` → `platform_events_pkey` ; `plateforme_journal_recents` → `platform_events_recent` ; `plateforme_journal_acteur_fkey` → `platform_events_actor_id_fkey` ; `plateforme_journal_geste_check` → `platform_events_action_check` (**reposée** avec les valeurs nouvelles, §13.3) ; la séquence d'identité `plateforme_journal_id_seq` → `platform_events_id_seq` ; `superadmins_accorde_par_fkey` → `superadmins_granted_by_fkey` ; déclencheurs `plateforme_journal_refuse_change` et `plateforme_journal_refuse_truncate` → `platform_events_refuse_change` et `platform_events_refuse_truncate`, **reposés avec leurs arguments nouveaux** : `app.journal_refuse_change('cree_le', 'acteur')` lit les colonnes **par leur nom** (la date de la purge d'un an, l'acteur de l'`ON DELETE SET NULL`) ; il devient `('created_at', 'actor_id')`, sans quoi la purge ne verrait plus la date et l'effacement d'un profil échouerait. `superadmins_pkey` et `superadmins_sub_fkey` ne changent pas. Les privilèges (`postgres` et `service_role` seuls), la RLS activée **sans politique** et les commentaires de table (mis à jour, §13.3 point 7) suivent le renommage.

**Valeurs du geste** (règle 6 : un événement au participe passé ; les quatre valeurs déjà anglaises, `card_addresses_regenerated`, `logs_purged`, `track_moved`, `connector_instructions_set`, **ne changent pas** ; les onze autres) :

| Avant | Après |
|---|---|
| `superadmin_amorce` | `superadmin_bootstrapped` |
| `superadmin_accorde` | `superadmin_granted` |
| `superadmin_retire` | `superadmin_revoked` |
| `espace_cree` | `workspace_created` |
| `espace_modifie` | `workspace_updated` |
| `espace_supprime` | `workspace_deleted` |
| `membre_pose` | `member_set` |
| `membre_retire` | `member_removed` |
| `attente_inscrite` | `invitation_created` |
| `attente_retiree` | `invitation_removed` |
| `mcp_droits_poses` | `mcp_grants_set` |

*« Attente »* est une invitation en attente de première connexion : la table qui la porte s'appelle déjà `workspace_invitations` (`invited_by`), le mot anglais est `invitation`.

**Clés du détail** (`details`, ex-`cible`). Le détail déjà écrit est **converti** par le même changement : une ligne dont le détail garderait ses clés françaises ne s'afficherait plus sous la webapp nouvelle, qui lit les clés nouvelles. **Une personne nommée est `user_name`, un espace nommé `workspace_name`, l'objet lui-même `name`** (le patron des clés déjà anglaises `track_name`, `from_name`, `to_name` de `track_moved`) :

| Action (nouvelle) | Clés avant → après |
|---|---|
| `superadmin_bootstrapped`, `superadmin_granted`, `superadmin_revoked` | `sub` ; `nom` → `user_name` |
| `workspace_created` | `nom` → `name` ; `slug` ; `domaine_entrant` → `inbound_domain` |
| `workspace_updated` | `avant` → `before`, `apres` → `after`, **chacun** `{nom → name, domaine_entrant → inbound_domain, card_address_prefix}` |
| `workspace_deleted` | `nom` → `name` ; `slug` ; `tracks` ; `membres` → `members` ; `affaires` → `cards` |
| `member_set` | `user_id` ; `nom` → `user_name` ; `espace` → `workspace_name` ; `avant` → `before` ; `apres` → `after` |
| `member_removed` | `user_id` ; `nom` → `user_name` ; `espace` → `workspace_name` ; `role` |
| `invitation_created` | `email` ; `espace` → `workspace_name` ; `avant` → `before` ; `apres` → `after` |
| `invitation_removed` | `email` ; `espace` → `workspace_name` ; `role` |
| `mcp_grants_set` | `nom` → `user_name` ; `espace` → `workspace_name` ; `avant` → `before` ; `apres` → `after` — **et** chaque paire `[famille, action]` des deux tableaux, écrite avant le lot 1 avec les mots d'alors (`["affaires","consulter"]`), passe aux valeurs de `docs/SPEC-mcp.md` §19.2 (`["cards","read"]`) : le lot 1 les avait laissées à ce lot (§19.1, §19.3 point 3) ; une paire déjà en anglais est reprise telle quelle |
| les quatre actions déjà anglaises | inchangées |

L'ordre des clés d'un objet JSON n'a pas de sens ; le contenu du détail est **identique**, aux mots près.

**Fonctions publiques** (règle 3 ; le préfixe `platform_` des trois fonctions déjà anglaises — `platform_connector_instructions`, `platform_set_connector_instructions`, `platform_regenerate_card_addresses` — est celui de la famille ; les lectures de listes suivent le patron `<préfixe>_list_<objets>` du lot 1, `mcp_list_accounts`) — paramètres et clés de la réponse comprises :

| Avant | Après | Paramètres | Clés de la réponse |
|---|---|---|---|
| `est_superadmin()` | `is_superadmin()` | — | booléen |
| `plateforme_espaces()` | `platform_list_workspaces()` | — | `nom` → `name` ; `domaine_entrant` → `inbound_domain` ; `membres` → `members` ; `administrateurs` → `administrators` ; `attentes` → `invitations` ; `cree_le` → `created_at` ; `id`, `slug`, `card_address_prefix`, `card_addresses_to_regenerate` inchangées |
| `plateforme_creer_espace(p_nom, p_slug, p_domaine_entrant)` | `platform_create_workspace(p_name, p_slug, p_inbound_domain)` | `p_nom` → `p_name` ; `p_domaine_entrant` → `p_inbound_domain` | `uuid` |
| `plateforme_modifier_espace(p_id, p_nom, p_domaine_entrant, p_card_address_prefix)` | `platform_update_workspace(p_id, p_name, p_inbound_domain, p_card_address_prefix)` | idem | — |
| `plateforme_supprimer_espace(p_id, p_slug_confirme)` | `platform_delete_workspace(p_id, p_confirm_slug)` | `p_slug_confirme` → `p_confirm_slug` | — |
| `plateforme_membres(p_ws)` | `platform_list_members(p_ws)` | — | `nom` → `name` ; `superadmin` **inchangée** (voir ci-dessous) ; `depuis` → `created_at` (comme `workspace_members.created_at`) ; `user_id`, `role` inchangées |
| `plateforme_poser_membre(p_ws, p_user, p_role)` | `platform_set_member(p_ws, p_user, p_role)` | — | — |
| `plateforme_retirer_membre(p_ws, p_user)` | `platform_remove_member(p_ws, p_user)` | — | — |
| `plateforme_attentes(p_ws)` | `platform_list_invitations(p_ws)` | — | `invite_par` → `invited_by_name` ; `depuis` → `created_at` ; `refus_motif` → `refusal_reason` ; `refus_premier` → `first_refused_at` ; `refus_dernier` → `last_refused_at` ; `refus_nombre` → `refusal_count` ; `email`, `role` inchangées |
| `plateforme_inviter(p_ws, p_email, p_role)` | `platform_create_invitation(p_ws, p_email, p_role)` | — | — |
| `plateforme_retirer_attente(p_ws, p_email)` | `platform_remove_invitation(p_ws, p_email)` | — | — |
| `plateforme_profils(p_recherche, p_limite)` | `platform_list_profiles(p_search, p_limit)` | `p_recherche` → `p_search` ; `p_limite` → `p_limit` | `nom` → `name` ; `espaces` → `workspaces` ; `superadmin` **inchangée** (voir ci-dessous) ; `cree_le` → `created_at` ; `id` inchangée |
| `plateforme_superadmins()` | `platform_list_superadmins()` | — | `nom` → `name` ; `accorde_par_nom` → `granted_by_name` ; `accorde_le` → `granted_at` ; `sub` inchangée |
| `plateforme_poser_superadmin(p_user, p_actif)` | `platform_set_superadmin(p_user, p_active)` | `p_actif` → `p_active` | — |
| `plateforme_journal_liste(p_avant, p_limite)` | `platform_list_events(p_before, p_limit)` | `p_avant` → `p_before` ; `p_limite` → `p_limit` | `acteur_nom` → `actor_name` ; `geste` → `action` ; `cible` → `details` ; `cree_le` → `created_at` ; `id`, `workspace_id` inchangées |
| `plateforme_utilisateurs(p_recherche, p_limite)` | `platform_list_users(p_search, p_limit)` | idem | `nom` → `name` ; `cree_le` → `created_at` ; `superadmin` **inchangée** (voir ci-dessous) ; `espaces` → `workspaces` (un tableau JSON dont chaque élément porte `slug`, `nom` → `name`, `role`) ; `connecteur_derniere_activite` → `mcp_last_active_at` (**la clé que le lot 1 avait laissée** à ce lot, `docs/SPEC-mcp.md` §19.2) ; `id` inchangée |
| `plateforme_tracks(p_ws)` | `platform_list_tracks(p_ws)` | — | **déjà anglaises** (`id`, `name`, `slug`, `channels`, `cards`, `trashed`) |

**Le booléen `superadmin` garde son nom** dans les réponses de `platform_list_members`, `platform_list_profiles` et `platform_list_users` — alors que la règle 2 veut `is_*` pour une colonne booléenne : le lot 1 l'a laissé tel quel dans `mcp_account`, `mcp_account_state`, `mcp_register_account` et `mcp_list_accounts` (`docs/SPEC-mcp.md` §19.2, « `superadmin` inchangée »), et le service `mcp` le lit sous ce nom. **Une notion garde un seul nom partout** (règle 2) : le renommer ici seulement ferait deux noms pour une notion, et le renommer partout demanderait de rouvrir le contrat du lot 1 et de reconstruire l'image `mcp`. **Écart assumé**, consigné ; un lot ultérieur peut le résorber d'un seul geste, sur tous les lecteurs à la fois.

Les fonctions **ne gardent pas leur ancien nom** : aucun alias (décision 658, règle 10 ; aucun client externe n'appelle PostgREST). **Leurs privilèges sont repris à l'identique, un par un**, tels que relevés au catalogue (le piège du lot 1, décision 1030) : `authenticated` et `service_role` pour les gestes et lectures de l'écran ; `est_superadmin` public (`security invoker`) à `authenticated` et `service_role` ; **jamais `anon`**. `drop function` retire les privilèges avec la fonction : la migration les rétablit **explicitement**, et la preuve les compare à la liste relevée avant.

**Fonctions internes `app.*`** (règle 4 : droits `is_*`, gardes `require_*`, variante pour un tiers `*_for`) — leurs droits d'exécution (`postgres` seul, sauf `est_superadmin`/`est_superadmin_pour`) sont repris à l'identique :

| Avant | Après |
|---|---|
| `app.est_superadmin()` | `app.is_superadmin()` |
| `app.est_superadmin_pour(p_sub, p_admin_lelabs)` | `app.is_superadmin_for(p_sub, p_admin_lelabs)` |
| `app.exiger_superadmin()` | `app.require_superadmin()` |
| `app.amorcer_superadmin(p_sub, p_email, p_nom, p_liste)` | `app.bootstrap_superadmin(p_sub, p_email, p_name, p_list)` |
| `app.journaliser_plateforme(p_geste, p_ws, p_cible)` | `app.log_platform_event(p_action, p_ws, p_details)` |
| `app.plateforme_domaine(p_domaine)` | `app.platform_domain(p_domain)` |
| `app.plateforme_espace_existe(p_ws)` | `app.platform_workspace_exists(p_ws)` |
| `app.plateforme_nom(p_nom)` | `app.platform_name(p_name)` |
| `app.plateforme_nom_espace(p_ws)` | `app.platform_workspace_name(p_ws)` |
| `app.plateforme_nom_profil(p_user)` | `app.platform_profile_name(p_user)` |
| `app.plateforme_role(p_role)` | `app.platform_role(p_role)` |

### 13.3 La migration

Une migration ordinaire, **un seul fichier, une seule transaction, rejouable** — la **garde d'ensemble R3** de `docs/SPEC-test-harness.md` §3.24 (décisions 1056 et 1066), comme la `0208` réécrite : en tête, `select to_regclass('public.plateforme_journal') is not null as a_appliquer \gset`, puis tout le corps entre `\if :a_appliquer` et `\endif` ; sur une base où son effet est acquis, **son rejeu ne change rien** (`verify-migrations.sh` rejoue chaque fichier, sans exemption nommée) —, au numéro libre **après synchronisation** — **`0211`** : la `0210` est réservée à `CRM-130` (lecture des couloirs par ensemble, session 30) et **la `0211` ne se pousse qu'après le push de la `0210`** (le runner refuse une migration plus basse que le registre, décision 1035, `docs/DAT.md` §3.2 bis). Ordre, celui du lot 1 :

1. **Relevé et garde** : compter les lignes de `platform_events` par action et de `superadmins` ; **lever** (`inc286_valeur_inconnue`, `22023`) si une action sort de la liste fermée actuelle (les quinze valeurs du `check`) ou si un détail porte une clé que la table du §13.2 ne connaît pas pour son action : une ligne d'un état que la contrainte aurait dû refuser ne se convertit pas en silence. Les comptes sont gardés (`set_config` local) pour la comparaison finale.
2. **Retirer le `check` de l'action**, puis `alter table … rename` pour la table, les colonnes, les index, les contraintes, la séquence et les déclencheurs (§13.2).
3. **Convertir le journal** : `platform_events` est tenue **en ajout seul par déclencheur** (`0115`, `app.journal_refuse_change`) ; la conversion **désactive ses deux déclencheurs** (`alter table … disable trigger`), ne met à jour **que** `action` et `details`, puis les rétablit **dans la même transaction** — la **seule** écriture permise sur ce journal, un renommage de libellés sans changement de ligne, consignée au journal de la décision et au contrat de déploiement. Les clés du détail se renomment par une **fonction temporaire**, créée et supprimée par la migration (`jsonb` récursif : les objets `avant`/`apres` de `workspace_updated`, les paires de `mcp_grants_set`). Elle compare ensuite : **même nombre de lignes, aucune ligne dont l'identifiant, l'espace ou la date ait changé, aucune ancienne action, aucune ancienne clé** (`details ?| array[…]` faux partout) ; sinon elle lève. **Les déclencheurs sont reposés** avec les arguments nouveaux `('created_at', 'actor_id')` (§13.2).
4. **Reposer le `check`** de l'action, avec les quinze valeurs nouvelles (dans la même transaction : aucun instant sans contrainte).
5. **Remplacer les vingt-huit fonctions renommées** : `drop function` de l'ancien nom puis `create function` du nouveau (un paramètre ou une colonne de retour ne se renomme pas par `create or replace`), mêmes propriétaire (`postgres`), `security definer` ou `invoker` **comme avant**, `search_path` vide, volatilité, et **privilèges explicites** : `revoke … from public, anon, authenticated` puis `grant` aux rôles de la liste relevée. Les corps portent les noms nouveaux (tables, colonnes, fonctions d'appui) et **les clés nouvelles du détail** ; leur logique **ne change pas**.
6. **Reprendre toute fonction dont le corps cite un ancien nom** : relevé au catalogue de la base de développement, 2026-11-29 (`pg_proc.prosrc ~ '\m(plateforme_journal|superadmins|est_superadmin(_pour)?|exiger_superadmin|amorcer_superadmin|journaliser_plateforme|plateforme_[a-z_]+)\M'`, avant d'écrire la migration, **et rejoué à chaque rebasage** : un corps ajouté entre-temps y entrerait) — le relevé nomme **dix-sept fonctions**, dont **seize sont reprises** et gardent leur nom : `app.purge_audit_logs` (la purge du journal), `public.move_track` et `public.track_move_preview` (le geste `track_moved`), `public.workspace_set_timezone`, `public.platform_connector_instructions`, `public.platform_set_connector_instructions`, `public.platform_regenerate_card_addresses`, les sept `mcp_*` du lot 1 (`mcp_account`, `mcp_account_state`, `mcp_is_allowed`, `mcp_list_accounts`, `mcp_list_calls`, `mcp_register_account`, `mcp_set_grants`) et deux des trois fonctions de session (`ouvrir_session_serveur`, `renouveler_session_serveur`) — par `create or replace`, **la référence seule changeant** (privilèges conservés par `create or replace`, vérifiés). **La dix-septième, `ouvrir_session_sso`, n'est pas reprise** : son corps ne cite que la table `public.superadmins` et sa colonne `sub`, que ce lot ne renomme pas (seules `granted_by` et `granted_at` changent) ; la répétition l'a confirmé (la fonction est relevée, mais rien n'y est à changer) et le garde final de la migration le reverrait si un ancien nom y entrait. Aucune vue, aucune politique RLS ne cite un nom ancien (relevé : `pg_policies` à zéro pour `est_superadmin`).
7. **Commentaires** (`comment on`) de `platform_events`, de `superadmins` et des fonctions qui en portent, citant `INC-286` et cette section.
8. **Pas de « sans effet de types »** : la migration porte les types, `webapp/src/lib/database.types.ts` est régénéré et son test (`database.types.test-d.ts`) suit (garde `INC-165`).

**Retour arrière** : une migration inverse, écrite **avec** la migration, **non appliquée**, hors du runner (`supabase/rollback/0211_plateforme_anglais.inverse.sql`, même ordre, correspondances renversées, anciennes définitions des fonctions relevées **avant** la migration) et décrite dans `docs/PROD_MIGRATIONS.md` ; la conversion est une bijection (les clés et les actions se renversent un à un, les paires du connecteur aussi), rien n'est perdu. Elle suppose que la webapp et le seed précédents sont redéployés avec elle. **Sauvegarde** de la base avant l'application en production (`CLAUDE.md` §9, §12).

### 13.4 La webapp, le seed, les tests, les scripts

*Relevé du 2026-11-29 (`grep` des noms du §13.2 dans l'arbre) — à rejouer avant le code.*

- **Webapp** (21 fichiers) : `lib/plateforme.ts` (les lecteurs et écrivains des RPC, les clés lues, la liste `GESTES_PLATEFORME` et ses valeurs), `lib/deplacement-track.ts`, `lib/refus-admission.ts`, `lib/database.types.ts` (régénéré) ; `app/PlateformeJournal.tsx` (le **détail** se lit aux clés nouvelles), `PlateformeSuperadmins.tsx`, `PlateformeUtilisateurs.tsx`, `PlateformeMcp.tsx`, `BlocAttentes.tsx`, `RecherchePersonne.tsx`, `GuideDemarrage.tsx`, `FormulaireEnvoi.tsx` et leurs tests ; `i18n/fr.ts` (**les clés suivent la valeur** : `platform.journal.geste.workspace_created`… ; **les libellés affichés ne changent pas**). Les noms de composants et de fonctions du code français **ne changent pas** (règle 9).
- **Seed** : `supabase/seed/apply-seed.sh` (appels `plateforme_*`, insertions dans `superadmins` avec `accorde_par`) ; le jeu de `docs/SPEC-seed.md` est inchangé en substance.
- **pgTAP** : `0084_plateforme`, `0085_connecteur_mcp`, `0090_refus_admission`, `0111_journal_audit`, `0134_prefixe_adresses_affaires`, `0183_slugs_reserves`, `0184_deplacement_track`, `0186_consignes_connecteur` mis à jour, **plus** un fichier nouveau pour le lot (§13.6).
- **E2E et scripts** : `e2e/api/plateforme.spec.ts`, `connecteur-administration.spec.ts`, `deplacement-track.spec.ts`, `prefixe-adresses.spec.ts` ; `e2e/ui/consignes-connecteur.spec.ts`, `deplacement-track.spec.ts` ; `e2e/mail/ingestion.spec.ts` ; `e2e/manuel/32b-deplacement-track.spec.ts` ; `scripts/verify-plateforme.sh`, `verify-harness.sh`, `verify-prefixe-adresses.sh`, `verify-session-sso.sh` ; `mcp/tests/test_integration_oauth.py`, `test_politique.py`.
- **Documents vivants** réécrits : `docs/SPEC-plateforme.md` §5, §6, §7 (les noms), `docs/SCHEMA.md` (la section de la plateforme et une section « Migration `0211` »), `docs/DAT.md` (§7, §12 bis), `docs/SPEC-session-sso.md`, `docs/SPEC-seed.md`, `docs/SPEC-permissions-rls.md`, `docs/SPEC-audit.md`, `docs/SPEC-deplacement-track.md`, `docs/PROD_MIGRATIONS.md`, `CHANGELOG.md`, `README.md` (la mention du drapeau). **Ne sont pas réécrits** : l'historique (`JOURNAL.md`, entrées de `BACKLOG.md` et de `INCONSISTENCY_REPORT.md`), les notes des migrations antérieures de `SCHEMA.md`, et les spécifications d'unité écrites avant le lot, qui racontent une migration datée (même règle que le lot 1, `docs/SPEC-mcp.md` §19.4).
- **Le manuel** (chapitre 32, « La plateforme ») ne cite aucun nom de fonction ni de colonne : il est **vérifié, non réécrit** ; ses captures, si l'apparence ne bouge pas, sont rejouées et **observées** identiques.
- **`CLAUDE.md`** n'est pas modifié par cette unité.

### 13.5 Mise en œuvre sans casser la pile partagée

Mêmes règles que le lot 1 (`docs/SPEC-mcp.md` §19.5) : **la répétition se fait sur une copie jetable** de la base du développement (`scripts/restore-drill.sh`), jamais sur la base partagée ; **une seule poussée** pour la migration, la webapp, le seed, les tests et les documents, après toutes les preuves de la copie ; **l'application à la base partagée** dans une fenêtre annoncée, sous le verrou de campagne, **après** que la session de livraison l'a permis et **après** l'application de la `0210` ; la livraison en production est un geste de la session de livraison, sur instruction du responsable, **un lot à la fois** (décision 1050). Les outils de répétition et de génération du lot 1 (`/var/tmp/p2enjoy-crm-30/inc286/` : `rehearsal.sh`, `gen_inverse.py`, `rename286.py`) sont **reprises comme modèle**, non copiées telles quelles : le jeu de noms est autre.

### 13.6 Preuves

- **pgTAP** (fichier nouveau, `@verifies` `INC-286` lot 2) : la table `platform_events` et ses colonnes ; **aucun ancien nom** (`to_regclass`, `pg_proc`, `information_schema.columns` ; le corps d'aucune fonction ne cite un ancien nom) ; la contrainte d'action **refuse** une valeur ancienne et accepte la nouvelle ; chaque fonction renommée **répond** (garde `require_superadmin` : `42501 reserve_aux_superadministrateurs` pour un appelant sans le drapeau, anonyme compris — la garde est **en premier**) ; **les anciens noms de fonction répondent 404** ; les privilèges de chaque fonction **égalent la liste relevée avant** (aucun accès pour `anon`) ; le journal reste en ajout seul (`update` et `delete` refusés ; l'`ON DELETE SET NULL` d'un profil **passe** : le déclencheur lit `actor_id`) ; la purge d'un an **voit** `created_at` ; chaque geste de l'écran écrit **l'action nouvelle avec le détail aux clés nouvelles** ; les fichiers pgTAP existants, mis à jour, restent verts.
- **Preuve de la conversion**, sur la **copie jetable** où l'on a posé **avant** la migration des lignes de journal de **chacune des onze actions anciennes**, avec leur détail réel (dont un `workspace_updated` aux objets imbriqués et un `mcp_droits_poses` aux paires françaises, plus une paire déjà anglaise), et un drapeau accordé : les comptes par action après la migration égalent ceux d'avant, via la table de correspondance ; les détails égalent, aux mots près (comparaison **clé à clé**, pas par texte) ; aucune ligne perdue ni modifiée hors `action` et `details` ; le drapeau intact ; la **migration inverse** rend l'état d'avant **à l'identique** ; le relevé avant/après est consigné à `docs/JOURNAL.md`.
- **Rejeu** (`INC-374`, `docs/SPEC-test-harness.md` §3.24) : sur la copie jetable, puis sur la base partagée après application, le fichier **rejoué** par `psql --single-transaction --file`, comme le runner, rend 0 et **ne change rien** — l'empreinte du schéma (`pg_dump --schema-only` de `public` et `app`, sans les lignes `\restrict`) et celle des données du journal et du drapeau sont **identiques** avant et après. Le rejeu doublé par le **vrai runner sur une base recréée** (`verify-migrations.sh`, section 2.1, 415 fichiers avec la `0211`) est joué par la **session de livraison**, dans sa campagne complète (décision 830).
- **API** (`e2e/api`) : chaque fonction de la plateforme par **requête directe**, jetons réels, noms nouveaux ; un compte qui n'est pas superadministrateur est refusé **comme avant** (`CLAUDE.md` §10) ; les anciens noms → 404.
- **Vitest** de `plateforme.ts` et des composants (le **détail** du journal lu aux clés nouvelles, **et** une ligne du journal portant une clé ancienne n'existe plus dans aucun jeu de test) ; types générés propres.
- **E2E** souris et clavier : l'écran `/plateforme` (espaces, superadministrateurs, utilisateurs, journal, fiche d'un espace, suppression confirmée) ; le journal **montre une ligne convertie** (un geste écrit avant le lot, lu après) ; quatre paliers ; captures **observées**, identiques ; `verify-plateforme.sh`.
- **Rouge avant** : chaque test de nom, de valeur ou de clé nouveau est écrit **avant** la migration et rouge contre l'ancien état.

### 13.7 Tranches

| Tranche | Contenu |
|---|---|
| **T1** | La migration (§13.3) et son inverse ; pgTAP ; la preuve de conversion sur la copie jetable ; types générés ; `docs/SCHEMA.md` |
| **T2** | La webapp, le seed, les E2E et captures, les scripts, `verify-plateforme.sh` |
| **T3** | Les documents (§13.4), le contrat `docs/PROD_MIGRATIONS.md` ; l'unité passe `[P]` |

**Une seule poussée** pour T1 à T3 (§13.5) ; le découpage ordonne le travail, pas les commits poussés. **La migration ne part qu'après la `0210`.**

### 13.8 Décisions de cette spécification, à relire

Posées par la session qui l'écrit, dans le périmètre que la décision 1050 lui donne ; chacune est réversible tant que le code n'est pas écrit.

1. **`platform_events`** pour la table du journal (§13.2), et `action`/`details`/`actor_id` pour ses colonnes, pour parler comme `audit_log`.
2. **`invitation`** pour « attente » (§13.2).
3. **Onze fonctions `app.*` dans le lot**, non trois (§13.1).
4. **Le détail déjà écrit est converti**, y compris les paires du connecteur écrites avant le lot 1 (§13.2).
5. **Le booléen `superadmin` garde son nom** dans les réponses (écart assumé à la règle 2, pour parler comme le lot 1).
6. **La variable `CRM_SUPERADMINS_INITIAUX` reste dans ce lot** (§13.1) : le responsable veut la renommer (décision 1056), ce qui demande **une opération manuelle de production** ; elle est inscrite au lot 5 du plan d'`INC-286`.
