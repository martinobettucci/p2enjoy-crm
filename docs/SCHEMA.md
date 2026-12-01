# Modèle de données — P2Enjoy CRM

Référence du schéma PostgreSQL. Toute migration cite ce document et l'unité de backlog
correspondante dans son commentaire `@spec`. Toute évolution du modèle met ce fichier à jour
**dans le même changement** que la migration.

Documents liés : `docs/DAT.md`, `docs/SPEC-permissions-rls.md`, `docs/SPEC-workflow-engine.md`,
`docs/SPEC-form-composer.md`, `docs/SPEC-mail-subsystem.md`.

## Conventions générales

- Clés primaires `uuid` avec `gen_random_uuid()` (extension `pgcrypto`).
- Horodatages `timestamptz`, toujours en UTC. `created_at` par défaut `now()`.
- Suppression douce par `archived_at` (masqué, réversible) ou `deleted_at` (corbeille).
  La suppression physique est réservée aux purges RGPD.
- Toute table métier porte `workspace_id`, y compris lorsqu'il serait déductible par jointure :
  les politiques RLS restent ainsi simples et indexables.
- Les énumérations sont des types PostgreSQL lorsqu'elles sont stables, des colonnes `text` avec
  contrainte `CHECK` lorsqu'elles sont susceptibles d'évoluer par migration.
- Les noms de colonnes sont en anglais, les libellés destinés aux utilisateurs sont des données.
  **Complété le 2026-10-24** (décision 658) : tables, colonnes et leurs suffixes, fonctions, codes d'erreur, valeurs
  d'énumération et politiques suivent les règles de `docs/DAT.md` §12 bis. Les objets récents qui y dérogent sont
  recensés par INC-286, avec leur plan de migration.
- **Les migrations sont idempotentes.** Le conteneur `migrations-runner` rejoue tout le répertoire
  à chaque démarrage de la pile et ne tient aucun registre : une migration doit pouvoir être
  appliquée plusieurs fois sans erreur ni effet de bord (`docs/DAT.md` §3.2, `docs/JOURNAL.md`
  décision 20). **Révisé par `CRM-096`** (décision 616, `docs/DAT.md` §3.2 bis) : le runner tient le
  registre `app.migrations_appliquees` et n'applique plus que les fichiers qui n'y sont pas ; une
  migration appliquée n'est plus jamais modifiée — sa correction est une migration nouvelle.
  L'idempotence reste exigée : l'adoption et les restaurations des harnais rejouent tout.
- **RLS est activée dans la migration qui crée la table**, sans attendre ses politiques. Une table
  livrée avant ses politiques ne retourne donc aucune ligne et refuse toute écriture, plutôt que
  d'être ouverte à quiconque détient la clé anonyme, qui est publique par construction.

---

## 1. Identité et cloisonnement

### `profiles`
La personne du CRM. **Son identifiant est le `sub` du SSO LeLabs** (`CRM-092`,
`docs/SPEC-session-sso.md` §1) : le profil naît à la première connexion admise, par
`public.open_sso_session` (§6.2 de cette spécification). Il ne prolonge plus `auth.users` : la clé
étrangère est retirée par la migration 75. Le trigger historique `on_auth_user_created`, qui créait un
profil pour chaque compte GoTrue, et sa fonction `app.handle_new_user()` sont retirés par la migration
77 avec GoTrue (`CRM-092` T6, `docs/SPEC-session-sso.md` §7.5) : plus rien n'écrit dans `auth.users`,
dont les tables restent, inertes.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK — `sub` du SSO ; aucune clé étrangère |
| `full_name` | `text` | non nul |
| `avatar_url` | `text` | |
| `locale` | `text` | défaut `'fr'` |
| `created_at`, `updated_at` | `timestamptz` | |
| `email` | `text` | nul tant que la personne ne s'est pas connectée ; l'adresse vérifiée du SSO, en minuscules, posée par `open_server_session` et `renew_server_session` ; aucun privilège client d'écriture ; lisible des membres de l'espace (migration `0133`, `CRM-069` T4, décision 773) |

**Contrat `CRM-022` :** `full_name` est normalisé, non blanc et borné à 120 caractères ;
`avatar_url` est nul, un chemin même origine ou une URL HTTPS, bornée à 2048 caractères. Un profil
lit le sien et ceux des personnes avec lesquelles il partage un workspace ; il ne modifie que son
nom et son avatar. Spécification complète : `docs/SPEC-identite.md`.

### `workspaces`
Cloisonnement de premier niveau.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `name` | `text` | non nul |
| `slug` | `text` | unique, non nul |
| `inbound_domain` | `text` | domaine des adresses de card, ex. `crm.p2enjoy.studio` |
| `card_address_prefix` | `text` | non nul, défaut `'c-'` ; `check` : 1 à 24 caractères parmi `a-z 0-9 . _ + -`, commence par une lettre ou un chiffre, sans `..` — préfixe des adresses d'affaire, `CRM-123` (`docs/SPEC-cards.md` §3.6), migration `0144` |
| `timezone` | `text` | non nul, défaut `'Europe/Paris'` ; `check` : un nom de fuseau IANA connu de `pg_timezone_names` (`app.is_valid_timezone`) — le fuseau des horodatages rendus dans les e-mails (`INC-216`, `docs/SPEC-modeles-emails.md` §8.6 bis) |
| `settings` | `jsonb` | défaut `'{}'` |
| `created_at`, `updated_at` | `timestamptz` | |

### `workspace_members`

| Colonne | Type | Contraintes |
|---|---|---|
| `workspace_id` | `uuid` | PK composite, FK `workspaces` |
| `user_id` | `uuid` | PK composite, FK `profiles` |
| `role` | `text` | `CHECK (role IN ('admin','business_developer','viewer'))` |
| `created_at` | `timestamptz` | |

**Contrat `CRM-022` :** tous les membres du workspace lisent ses appartenances ; seul un admin les
modifie. La mise à jour cliente ne porte que sur `role`. Après chaque mutation de membership, un
constraint trigger différable exige un admin dans chaque workspace affecté qui existe encore,
même si l'admin retiré était l'unique membre ; la cascade du workspace lui-même reste possible.

### `workspace_invitations` — `CRM-092`
Les **attentes** d'un espace : une adresse et un rôle, inscrits par un administrateur, qu'une
connexion LeLabs **vérifiée** consomme et change en appartenance (`docs/SPEC-session-sso.md` §6).
Une attente n'est pas un compte : aucune identité ne naît dans le CRM.

| Colonne | Type | Contraintes |
|---|---|---|
| `workspace_id` | `uuid` | PK composite, FK `workspaces` `ON DELETE CASCADE` |
| `email` | `text` | PK composite ; en minuscules, sans espace de bord, 3 à 320 caractères, un `@` entouré de caractères non blancs ; indexée |
| `role` | `text` | `CHECK (role IN ('admin','business_developer','viewer'))` |
| `invited_by` | `uuid` | FK `profiles` `ON DELETE SET NULL`, défaut `auth.uid()` |
| `created_at` | `timestamptz` | défaut `now()` |

**Contrat :** un administrateur de l'espace lit, inscrit — en son propre nom — et retire les
attentes de son espace ; **aucune mise à jour** n'est ouverte, ni par politique ni par privilège.
L'anonyme et les autres membres lisent zéro ligne. La consommation n'est faite que par
`public.open_sso_session(p_sub, p_email, p_name, p_admin_lelabs)`, `SECURITY DEFINER`, exécutable par
la seule clé de service, qu'appelle l'échangeur de session après avoir vérifié le jeton LeLabs. Le
drapeau `p_admin_lelabs` — rôle de realm `admin` présent — admet la personne sans attente et crée son
profil ; ses droits d'administration ne s'écrivent nulle part : ils viennent de la revendication
`lelabs_admin` du jeton, lue par `app.est_admin_lelabs()` (migration `0079`, décision 597).

### `sso_sessions` — `CRM-092`, migration `0076`
Les **sessions serveur** du client confidentiel (`docs/SPEC-session-sso.md` §5.6, §7.4 ; décision
586). Une ligne par navigateur connecté : la poignée qu'il porte en cookie `httpOnly` la désigne, et
elle garde le jeton de rafraîchissement LeLabs que le navigateur ne voit jamais.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK, défaut `gen_random_uuid()` |
| `sub` | `uuid` | FK `profiles` `ON DELETE CASCADE` — retirer une personne ferme ses sessions ; indexée |
| `handle_fingerprint` | `bytea` | **SHA-256** de la poignée, 32 octets, **unique** — jamais la poignée elle-même |
| `refresh_token` | `text` | jeton de rafraîchissement **chiffré** AES-GCM, forme `v1.<vecteur>.<chiffré>` ; clé dérivée de `JWT_SECRET` par HKDF |
| `expires_at` | `timestamptz` | échéance d'inactivité que LeLabs rend avec le jeton |
| `created_at`, `renewed_at` | `timestamptz` | défaut `now()` |

**Contrat :** **personne ne la lit par l'API.** RLS activée **sans aucune politique**, tous privilèges
retirés à `anon` et `authenticated`. Seules quatre fonctions `SECURITY DEFINER`, `search_path` vide,
propriétaire `postgres`, exécutables par **`service_role` seul**, y touchent :
`open_server_session` (applique `open_sso_session`, puis enregistre la session si la personne
est admise), `read_server_session` (rend le `sub` et le jeton chiffré d'une session non échue, et
purge au passage celles échues depuis plus d'un jour), `renew_server_session` (rejoue
l'admission ; admise, remplace jeton et échéance ; sinon supprime la session) et
`close_server_session`. Une fuite de la table ne livre ni poignée utilisable, ni jeton en clair.

### `track_members`, `channel_members`
Droits fins facultatifs. **Absence de ligne = accès hérité du rôle de workspace.** Une ligne
restreint ou étend explicitement l'accès à un sous-arbre (voir `docs/SPEC-permissions-rls.md`).

| Colonne | Type | Contraintes |
|---|---|---|
| `track_id` / `channel_id` | `uuid` | PK composite |
| `user_id` | `uuid` | PK composite, FK `profiles` `ON DELETE CASCADE` |
| `access` | `text` | `CHECK (access IN ('member','viewer','none'))` |
| `created_at` | `timestamptz` | date d'octroi du droit fin |

**Deux écarts assumés, consignés et non résolus implicitement :**

- `track_id` et `channel_id` ne portent **aucune clé étrangère** dans la migration d'amorçage
  `CRM-003` : les tables `tracks` et `channels` sont livrées par `CRM-020` et `CRM-021`, après
  elle. Voir `docs/INCONSISTENCY_REPORT.md`, INC-010. **Clés rétablies** par ces deux unités.
- Ces deux tables ne portent **pas** `workspace_id`, alors que les conventions générales de ce
  document l'exigent de toute table métier. Voir `docs/INCONSISTENCY_REPORT.md`, INC-011.
  **Conséquence mesurée à `CRM-012`** : leurs politiques ne peuvent pas filtrer par workspace
  directement et doivent remonter par `tracks` ou `channels`, d'où les deux fonctions d'appui
  `app.track_workspace` et `app.channel_workspace` du §9. L'écart n'est pas résolu, il est payé.

**Politiques — livrées par `CRM-012`** (`docs/SPEC-permissions-rls.md` §4.1) : lecture par
l'administrateur du workspace propriétaire et par l'utilisateur concerné pour sa propre ligne ;
insertion, mise à jour **et suppression** réservées à l'administrateur. La suppression est exposée
ici, contrairement aux tracks et aux channels : retirer un droit fin est le retour à l'accès
hérité, non la suppression d'une donnée métier.

---

## 1 bis. Plateforme — `CRM-101`, migration `0089` (écrite le 2026-10-20, avant le code)

Spécification complète : `docs/SPEC-plateforme.md` ; décision 627.

### `superadmins`
Le **drapeau superadministrateur en base** (`docs/SPEC-plateforme.md` §2). Le porteur du rôle `admin` LeLabs est
aussi superadministrateur, mais par son jeton (`lelabs_admin`) : il n'a pas de ligne ici.

| Colonne | Type | Contraintes |
|---|---|---|
| `sub` | `uuid` | PK, FK `profiles` `ON DELETE CASCADE` |
| `granted_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` ; `null` pour l'amorçage *(ex-`accorde_par`, migration `0211`)* |
| `granted_at` | `timestamptz` | non nul, `now()` *(ex-`accorde_le`)* |

**Contrat :**

- **Personne ne la lit par l'API** : RLS activée sans politique, privilèges retirés nommément à `anon` et
  `authenticated`.
- **Une seule écriture hors produit** : `app.bootstrap_superadmin`, sous verrou consultatif, quand la table est vide et
  que l'adresse vérifiée figure dans `CRM_INITIAL_SUPERADMINS`.
- **Le reste passe par les fonctions gardées** du §6 de la spécification. La dernière ligne ne se retire pas.

### `platform_events` *(ex-`plateforme_journal`, migration `0211`)*
Le journal des gestes de la plateforme et du connecteur, en ajout seul.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `bigint` | PK, identité |
| `actor_id` | `uuid` | FK `profiles` `ON DELETE SET NULL` ; `null` pour l'amorçage *(ex-`acteur`)* |
| `action` | `text` | non nul, `check` fermé (`docs/SPEC-plateforme.md` §5.2, §13.2) *(ex-`geste`)* |
| `workspace_id` | `uuid` | sans clé étrangère : l'entrée survit à l'espace supprimé |
| `details` | `jsonb` | non nul, `'{}'` *(ex-`cible`)* |
| `created_at` | `timestamptz` | non nul, `now()` ; indexée *(ex-`cree_le`)* |

**Contrat :** même fermeture que `superadmins`, lecture par `platform_list_events()` seulement. **Ajout seul par déclencheur** (`platform_events_refuse_change`, `platform_events_refuse_truncate`,
`app.journal_refuse_change('created_at', 'actor_id')` : le déclencheur lit les colonnes **par leur nom**).

### Fonctions

**Fonctions d'appui** (schéma `app`) :

- `app.is_superadmin()` ;
- `app.require_superadmin()` ;
- `app.bootstrap_superadmin(p_sub, p_email, p_name, p_list)` ;
- `app.is_superadmin_for(p_sub, p_admin_lelabs)`, pour le registre du connecteur ;
- `app.log_platform_event(p_action, p_ws, p_details)`, `app.platform_domain`, `app.platform_workspace_exists`, `app.platform_name`, `app.platform_workspace_name`, `app.platform_profile_name`, `app.platform_role`.

**Fonctions exposées :**

- `public.is_superadmin()`, une aide d'interface ;
- les fonctions `public.platform_*` (`docs/SPEC-plateforme.md` §6, §13.2) : `platform_list_workspaces`, `platform_create_workspace`, `platform_update_workspace`, `platform_delete_workspace`, `platform_list_members`,
  `platform_set_member`, `platform_remove_member`, `platform_list_invitations`, `platform_create_invitation`, `platform_remove_invitation`, `platform_list_profiles`, `platform_list_superadmins`,
  `platform_set_superadmin`, `platform_list_events`, `platform_list_users`, `platform_list_tracks`. Elles sont `SECURITY DEFINER`, gardées,
  `EXECUTE` à `authenticated` seul. **Depuis `CRM-101` T6, migration `0093`** : `public.platform_list_users(p_search,
  p_limit)`, une lecture de même forme, qui rend les profils avec leurs appartenances (`jsonb`), le drapeau et la
  dernière activité au connecteur lue dans `mcp_accounts` (arbitrage A6).

**Admission révisée.** `public.open_sso_session` admet un superadministrateur en base sans appartenance.
`public.open_server_session` et `public.renew_server_session` reçoivent
`p_initial_superadmins text[] default '{}'`, et appellent l'amorçage avant l'admission.

---

## 2. Organisation

### `tracks`

Livrée par `CRM-020`. Spécification complète : `docs/SPEC-tracks.md`.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK, défaut `gen_random_uuid()` |
| `workspace_id` | `uuid` | FK `workspaces`, non nul, `ON DELETE CASCADE` |
| `name` | `text` | non nul, `CHECK (btrim(name) <> '')` |
| `slug` | `text` | non nul, `CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$')`, unique par workspace |
| `description` | `text` | |
| `color` | `text` | non nul, défaut `'neutral'`, `CHECK (color IN ('brand','success','accent','danger','neutral'))` — jeton du design system, pas un hexadécimal libre |
| `icon` | `text` | non nul, défaut `'folder'`, `CHECK (icon ~ '^[a-z][a-z0-9-]*$')` — nom d'icône lucide ; la **forme** est contrainte, l'existence est traitée par l'interface |
| `position` | `numeric` | non nul, ordre dans la barre latérale ; attribuée par trigger si omise |
| `archived_at` | `timestamptz` | non nul = archivé : masqué, réversible |
| `created_at`, `updated_at` | `timestamptz` | non nuls, défaut `now()` ; `updated_at` maintenue par `app.set_updated_at()` |

`created_at` et `updated_at` étaient absentes de ce tableau alors que les « Conventions
générales » les exigent de toute table : lacune consignée en `docs/INCONSISTENCY_REPORT.md`,
INC-025, et corrigée ici. Le tableau de `channels` ci-dessous n'est **pas** corrigé — il relève de
`CRM-021`, qui livrera la table.

**La clé étrangère `track_members.track_id → tracks.id` est posée par cette migration** : c'est la
moitié d'INC-010 que `CRM-020` referme. `channel_members.channel_id` attend `CRM-021`.

**Politiques RLS** (`docs/SPEC-permissions-rls.md` §4) : lecture par `app.is_workspace_member`,
insertion et mise à jour par `app.is_workspace_admin`, **aucune suppression** — ni politique, ni
privilège. `app.can_read_track` reste différée (INC-013), la lecture n'applique donc **aucun droit
fin** : INC-024.

### `channels`

Livrée par `CRM-021`. Spécification complète : `docs/SPEC-channels.md`.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK, défaut `gen_random_uuid()` |
| `workspace_id` | `uuid` | FK `workspaces`, non nul (dénormalisé), `ON DELETE CASCADE` |
| `track_id` | `uuid` | non nul ; la clé étrangère est **composite**, voir ci-dessous |
| `name` | `text` | non nul, `CHECK (btrim(name) <> '')` |
| `slug` | `text` | non nul, `CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$')`, unique **par track** |
| `description` | `text` | |
| `color` | `text` | non nul, défaut `'neutral'`, `CHECK (color IN ('brand','success','accent','danger','neutral'))` — jeton du design system, comme `tracks.color` ; **ajoutée par `CRM-116`** (décision 729), migration `0116` |
| `workflow_id` | `uuid` | **non nul depuis `CRM-033`** ; FK **composite** `(workflow_id, workspace_id) → workflows (id, workspace_id)` depuis `CRM-031` ; portée vérifiée par trigger, voir ci-dessous |
| `position` | `numeric` | non nul, ordre des onglets **dans son track** ; attribuée par trigger si omise |
| `archived_at` | `timestamptz` | non nul = archivé : masqué, réversible |
| `created_at`, `updated_at` | `timestamptz` | non nuls, défaut `now()` ; `updated_at` maintenue par `app.set_updated_at()` |

`created_at` et `updated_at` étaient absentes de ce tableau alors que les « Conventions
générales » les exigent de toute table : c'est la **seconde moitié** d'INC-025, que `CRM-020` avait
explicitement laissée à `CRM-021`. Les deux tables du §2 suivent désormais les conventions.

**Le cloisonnement est garanti par une clé étrangère composite**, et non par la bonne foi :

```sql
alter table public.tracks   add constraint tracks_id_workspace_id_key unique (id, workspace_id);
alter table public.channels add constraint channels_track_id_workspace_id_fkey
	foreign key (track_id, workspace_id) references public.tracks (id, workspace_id) on delete cascade;
```

`channels.workspace_id` est dénormalisé, et c'est lui que la politique RLS interroge. S'il pouvait
différer du workspace de son track, la politique cloisonnerait sur une valeur fausse — le channel
d'un track de A serait lisible par les membres de B, avec des politiques pourtant correctes. La
clé composite rend cet état impossible. Elle **remplace** la clé simple `track_id → tracks(id)`,
qu'elle contient (`docs/SPEC-channels.md` §2.4, `docs/JOURNAL.md` décision 60).

**La clé étrangère `channel_members.channel_id → channels.id` est posée par cette migration** :
c'est la seconde moitié d'INC-010, que `CRM-021` referme.

**`workflow_id` : écart réduit de moitié par `CRM-031`, et non clos.** Ce tableau l'exige non nulle
et référencée. `CRM-021` avait dû livrer la colonne nue, `workflows` n'existant pas, et trois
assertions figeaient cet état ; elles sont **devenues rouges à `CRM-031`**, comme prévu, et ont été
révisées avec le code.

Ce qui est acquis : la clé étrangère existe, et elle est **composite** —
`(workflow_id, workspace_id) → workflows (id, workspace_id)` —, de sorte que le workflow d'un
channel appartienne au même workspace, garanti par la base. Le seed rattache les six channels au
workflow par défaut.

**INC-029 EST SOLDÉE PAR `CRM-033`.** La contrainte `NOT NULL` est posée : créer un channel exige
désormais de désigner un workflow, et **aucun défaut de colonne** ne l'adoucit — un workspace peut
n'avoir aucun workflow par défaut, et un défaut silencieux transformerait une omission du client en
un choix qu'il n'a pas fait (`docs/JOURNAL.md`, décision 91). Mesuré avant de la poser : aucune ligne
n'y faisait obstacle.

**Contrainte non exprimable en clé étrangère, livrée par `CRM-033`** — `workflow_id` désigne soit un
workflow de portée `global` du même workspace, soit un workflow de portée `track` rattaché à
`track_id`. C'est la traduction de « les channels choisissent parmi les workflows disponibles dans
leur track ». Elle est portée par **deux** triggers et non un seul : la mesure a établi que deux des
quatre écritures capables de la casser passent par `workflows` — déplacer un workflow `track` sous
ses channels, faire basculer un workflow `global` occupé vers `track` — et qu'aucun trigger sur
`channels` ne pouvait les voir (INC-040, décision 89).

| Trigger | Table | Colonnes surveillées | Refus |
|---|---|---|---|
| `channels_verifier_workflow` | `public.channels` | `workflow_id`, `track_id`, `workspace_id` | `23514`, `workflow_hors_track` |
| `workflows_verifier_portee_occupee` | `public.workflows` | `scope`, `track_id` | `23514`, `workflow_portee_occupee` |

Le premier **se tait** lorsque le workflow désigné est introuvable : la clé étrangère composite rend
alors `23503` en nommant la contrainte, et un refus inventé serait moins précis (décision 90). Le
second ne refuse que ce qui **casse un rattachement existant** : un workflow `track` sans channel
change de track librement.

**Politiques RLS** (`docs/SPEC-permissions-rls.md` §4) : lecture par `app.is_workspace_member`,
insertion et mise à jour par `app.is_workspace_admin`, **aucune suppression** — ni politique, ni
privilège. `app.can_read_channel` et `app.can_write_channel` restent différées (INC-013), la
lecture n'applique donc **aucun droit fin** : INC-030.

---

## 3. Workflows

Spécification complète : `docs/SPEC-workflow-engine.md`.

### `workflow_nodes_catalog`
Catalogue partagé des étapes. C'est lui qui rend l'analytique comparable d'un channel à l'autre.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `workspace_id` | `uuid` | FK, non nul |
| `key` | `text` | unique par workspace, ex. `prospection` |
| `label` | `text` | non nul |
| `kind` | `text` | `CHECK (kind IN ('open','won','lost'))` |
| `color` | `text` | jeton du design system |
| `default_probability` | `numeric(5,2)` | `CHECK (0 <= x <= 100)` |
| `default_stale_after_days` | `integer` | seuil de relance par défaut |
| `description` | `text` | facultative, non vide après `btrim` si posée, sans borne — **`CRM-133`, migration au numéro pris au push** |
| `position` | `numeric` | ordre d'affichage du catalogue, attribuée par trigger si omise |
| `archived_at` | `timestamptz` | un nœud utilisé n'est jamais supprimé, seulement archivé |
| `created_at`, `updated_at` | `timestamptz` | conventions générales ; `updated_at` maintenue par trigger |

Précisions apportées par `CRM-030`, après mesure (`docs/SPEC-workflow-engine.md` §2.2 à §2.6) :

- `key` suit la même forme que les slugs de `tracks` et de `channels` :
  `^[a-z0-9]+(-[a-z0-9]+)*$` ;
- `color` vaut l'un des cinq jetons du design system, défaut `neutral` ;
- `default_probability` et `default_stale_after_days` sont **nullables**, `0` n'étant pas `NULL` ;
  le seuil est contraint à `> 0` et vaut `NULL` pour un nœud terminal ;
- `numeric(5,2)` **arrondit avant** que la contrainte de valeur ne soit évaluée : `99.999` est
  accepté et stocké `100.00` ;
- **aucune suppression n'est exposée** : ni politique `for delete`, ni privilège `DELETE` ;
- le **refus d'archiver un nœud occupé** n'est pas livré — sa cible traverse `workflow_steps` et
  `cards`, qui n'existent pas encore. `docs/INCONSISTENCY_REPORT.md`, INC-031.

Catalogue initial livré par le seed : `prospection`, `relance`, `negociation`, `signature`,
`realisation`, `livre` (`kind = 'won'`), `perdu` (`kind = 'lost'`), plus un nœud **archivé** —
`qualification` — pour que l'état archivé soit démontrable et non seulement documenté.

### `workflows`

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `workspace_id` | `uuid` | FK, non nul |
| `name` | `text` | non nul |
| `scope` | `text` | `CHECK (scope IN ('global','track'))` |
| `track_id` | `uuid` | FK, nul si `scope='global'`, non nul si `scope='track'` |
| `derived_from_workflow_id` | `uuid` | FK `workflows`, origine de la copie |
| `derived_at` | `timestamptz` | date de la copie, permet de signaler une divergence |
| `source_composition_fingerprint` | `text` | SHA-256 canonique de la source au moment de la copie ; nul hors dérivation et sur une copie historique dont l'état d'origine est inconnaissable |
| `is_default` | `boolean` | un seul défaut par workspace |
| `archived_at` | `timestamptz` | |

Contrainte : `CHECK ((scope='global' AND track_id IS NULL) OR (scope='track' AND track_id IS NOT NULL))`.

Précisions apportées par `CRM-031`, après mesure (`docs/SPEC-workflow-engine.md` §3.2 à §3.7) :

- `created_at` / `updated_at` sont livrées, comme les conventions générales l'exigent et comme le
  tableau ci-dessus les omet — quatrième occurrence d'INC-025 ;
- `track_id` porte une clé étrangère **composite** `(track_id, workspace_id) → tracks (id,
  workspace_id)` : le track d'un workflow appartient au même workspace, garanti par la base ;
- `is_default` : **au plus un** vrai par workspace, par index unique partiel. « Au plus » et non
  « exactement » — un workspace neuf n'a aucun workflow ;
- `derived_from_workflow_id` est `on delete set null` : la copie est une divergence assumée, et
  supprimer l'original ne doit pas emporter ses copies. `derived_at` l'accompagne obligatoirement ;
- `source_composition_fingerprint` accompagne tout lignage et permet à `workflow_derivations` de
  comparer la composition complète, y compris une suppression dans la source. La date ne sert
  plus de substitut à cette comparaison. Une copie antérieure à la migration 19 garde `NULL` et
  est signalée divergente/à vérifier plutôt que déclarée faussement identique (`CRM-018`, décision
  293) ;
- **aucune suppression n'est exposée** sur `workflows` : ni politique `for delete`, ni privilège.
  L'archivage tient lieu de suppression, comme pour les tracks, les channels et le catalogue.

### `workflow_steps`
Instanciation d'un nœud du catalogue dans un workflow.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `workflow_id` | `uuid` | FK, non nul |
| `node_id` | `uuid` | FK `workflow_nodes_catalog`, non nul |
| `position` | `numeric` | ordre des colonnes du board |
| `label_override` | `text` | surcharge locale facultative |
| `probability_override` | `numeric(5,2)` | |
| `stale_after_days` | `integer` | surcharge du seuil de relance |
| `description_override` | `text` | surcharge de la description du nœud ; facultative, non vide après `btrim` si posée — **`CRM-133`, migration au numéro pris au push** |
| `is_initial` | `boolean` | exactement une étape initiale par workflow |

Unique : `(workflow_id, node_id)` — un nœud n'apparaît qu'une fois par workflow. Contrainte `DEFERRABLE INITIALLY
IMMEDIATE` depuis la migration `0086` (INC-270) : contrôlée immédiatement, sauf pendant le cœur de la restauration,
qui l'ajourne le temps de poser une étape rétablie à côté de l'étape retirée qui lui cède son nœud.

Précisions apportées par `CRM-031`, après mesure :

- la table porte `workspace_id`, comme les conventions générales l'exigent de toute table métier ;
  sa **véracité** est garantie par la clé composite `(workflow_id, workspace_id) → workflows (id,
  workspace_id)`, non supposée ;
- `node_id` porte une clé composite `(node_id, workspace_id)` vers le catalogue, en `on delete
  restrict` : un nœud instancié ne se supprime pas sous ses étapes ;
- unique également : `(id, workflow_id)`, **condition** des clés composites des transitions ;
- `is_initial` : **au plus une** vraie par workflow, par index unique partiel. « Au moins une » n'est
  pas imposable à l'écriture — mesuré : un `constraint trigger` différé rendrait la création d'un
  workflow impossible par l'API (`docs/SPEC-workflow-engine.md` §3.5, `docs/JOURNAL.md`
  décision 72). Un workflow sans étape initiale est un **brouillon**, valide et inutilisable ;
- `position` est attribuée par trigger dans la portée du **workflow** lorsqu'elle est omise ;
- les surcharges sont nullables, et `NULL` signifie « prendre la valeur du catalogue », jamais zéro ;
- la **suppression physique est exposée** aux administrateurs, ici et sur les transitions
  seulement : une étape est la composition d'un workflow, pas un objet à durée de vie propre, et
  aucun `archived_at` ne lui est donné (décision 74).

### `workflow_transitions`
Arêtes autorisées. **Une transition non déclarée est refusée.** Les cycles sont permis
(négociation → relance), ainsi que les branches vers un nœud terminal.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `workflow_id` | `uuid` | FK, non nul |
| `from_step_id` | `uuid` | FK `workflow_steps` |
| `to_step_id` | `uuid` | FK `workflow_steps`, différent de `from_step_id` |
| `label` | `text` | libellé du bouton d'action |
| `require_comment` | `boolean` | défaut faux |

Unique : `(workflow_id, from_step_id, to_step_id)`.

Précisions apportées par `CRM-031`, après mesure :

- les deux extrémités portent une clé étrangère **composite** `(step_id, workflow_id)` : une
  transition ne peut pas sortir de son workflow, refus mesuré en `23503`. Supprimer une étape
  emporte ses arêtes (`on delete cascade`) ;
- `workspace_id` est porté et garanti comme pour les étapes ;
- l'ancien `require_fields uuid[]` ne pouvait porter **aucune** intégrité référentielle : propriété
  du type mesurée et corrigée par la table ci-dessous — INC-033, décision 262, `CRM-018`.

### `workflow_transition_required_fields`

| Colonne | Type | Contraintes |
|---|---|---|
| `transition_id` | `uuid` | PK avec `field_id`, FK vers `workflow_transitions`, `ON DELETE CASCADE` |
| `field_id` | `uuid` | PK avec `transition_id`, FK vers `form_fields`, `ON DELETE CASCADE` |

La table n'a ni identité, ni horodatage, ni `workspace_id`. Son trigger verrouille les deux parents
et refuse tout couple dont ils appartiennent à des workflows différents ; deux triggers
symétriques empêchent aussi de rendre une liaison existante incohérente en déplaçant ensuite la
transition ou le champ (`CRM-018`, décision 301). `copy_workflow_to_track` copie désormais le
formulaire complet et remappe chaque liaison vers le champ dérivé correspondant : aucune exigence
inerte ni aucun identifiant partagé (`CRM-018`, décision 293).
Contrat complet : `docs/SPEC-transition-required-fields.md`.

**État : livré et vérifié par `CRM-018`.** L'option d'un nettoyage applicatif est écartée : les
deux cascades font de l'absence d'identifiant mort une propriété de la base.

### `workflow_versions`

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK, `gen_random_uuid()` |
| `workspace_id` | `uuid` | `NOT NULL`, FK vers `workspaces`, `ON DELETE CASCADE` |
| `workflow_id` | `uuid` | `NOT NULL`, FK de couple `(workflow_id, workspace_id)` vers `workflows (id, workspace_id)`, `ON DELETE CASCADE` |
| `version_number` | `integer` | `NOT NULL`, `> 0`, **unique par `workflow_id`** |
| `composition` | `jsonb` | `NOT NULL`, objet — photographie canonique de la composition |
| `composition_fingerprint` | `text` | `NOT NULL`, `^[0-9a-f]{64}$` |
| `note` | `text` | facultatif, non vide après `btrim` |
| `published_by` | `uuid` | FK vers `profiles`, `ON DELETE SET NULL` |
| `published_at` | `timestamptz` | `NOT NULL`, `now()` |

**Table immuable, et l'immuabilité est tenue à trois niveaux** : aucune politique RLS de mise à jour
ni de suppression, aucun privilège d'écriture pour `anon` ni `authenticated`, et un trigger
`before update` qui refuse en `42501` **y compris sous `service_role`**. Le trigger ne porte
délibérément **pas** sur `delete` : il s'exécuterait lors des suppressions en cascade et rendrait la
suppression d'un workspace impossible (mode de défaillance d'INC-039).

Aucune colonne `updated_at` : une ligne immuable n'a pas de date de modification.

Le contenu conservé est une photographie de **structure** — étapes, arêtes, champs, règles,
exigences. Il ne contient **aucune card, aucune valeur de champ, aucune donnée personnelle**.

Écriture par la seule RPC `public.publish_workflow_version` (§9). Contrat complet :
`docs/SPEC-workflow-engine.md` §7 ter.

**État : première tranche de `CRM-078`.** La comparaison de deux versions, le plan de remappage des
cards et son application transactionnelle restent dus (`docs/SPEC-workflow-engine.md` §7 ter.9).

---

## 4. Formulaires conditionnels

Spécification complète : `docs/SPEC-form-composer.md`.

### `form_fields`

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK ; **`UNIQUE (id, workflow_id)`** en plus, condition de la clé composite de `form_field_rules` |
| `workflow_id` | `uuid` | non nul ; FK **composite** `(workflow_id, workspace_id) → workflows (id, workspace_id)`, `ON DELETE CASCADE` |
| `workspace_id` | `uuid` | non nul, dénormalisé pour la RLS ; sa véracité est garantie par la clé composite ci-dessus |
| `key` | `text` | non nul, unique par workflow — **totale**, un champ archivé garde sa clé ; `^[a-z0-9]+(-[a-z0-9]+)*$` |
| `label` | `text` | non nul, non vide |
| `type` | `text` | non nul, `CHECK` : `text`, `textarea`, `number`, `money`, `date`, `datetime`, `select`, `multiselect`, `checkbox`, `url`, `email`, `phone`, `user`, `contact`, `file` |
| `options` | `jsonb` | non nul, défaut `{}`, **objet** JSON ; `select`/`multiselect` exigent `choices` non vide, `money` exige `currency` (`^[A-Z]{3}$`) |
| `help_text` | `text` | nullable, non vide si fourni |
| `position` | `numeric` | non nul **sans défaut de colonne** ; attribuée par trigger dans la portée du workflow si omise |
| `archived_at` | `timestamptz` | nullable ; non nul = archivé. **Aucune suppression n'est exposée** |
| `created_at`, `updated_at` | `timestamptz` | non nuls, `now()` ; `updated_at` par trigger |

### `form_field_rules`
Conditionnalité par étape : c'est la table qui rend un champ visible ou obligatoire selon le
statut courant de la card.

| Colonne | Type | Contraintes |
|---|---|---|
| `field_id` | `uuid` | PK composite ; FK **composite** `(field_id, workflow_id) → form_fields (id, workflow_id)`, `ON DELETE CASCADE` |
| `step_id` | `uuid` | PK composite ; FK **composite** `(step_id, workflow_id) → workflow_steps (id, workflow_id)`, `ON DELETE CASCADE` |
| `workflow_id` | `uuid` | non nul ; **charnière** des deux clés composites — c'est lui qui rend impossible une règle croisant deux workflows |
| `workspace_id` | `uuid` | non nul ; FK composite `(workflow_id, workspace_id) → workflows (id, workspace_id)` |
| `visibility` | `text` | non nul, `CHECK (visibility IN ('hidden','visible','required'))` |
| `created_at`, `updated_at` | `timestamptz` | non nuls, `now()` |

Absence de ligne pour un couple : le champ suit sa valeur par défaut, `visible`. Le formulaire
d'une étape se lit donc en listant les **champs du workflow** puis en appliquant les règles
trouvées, jamais en listant les règles de l'étape.

Détail des contraintes, de leurs mesures et de leurs motifs : `docs/SPEC-form-composer.md` §2 et §3.

### `card_field_values`

| Colonne | Type | Contraintes |
|---|---|---|
| `card_id` | `uuid` | non nul, **dénormalisé** depuis `CRM-111` T2.3.6 (migration `0121`) : hors de la clé primaire, sa vérité tenue par `(placement_id, card_id) → card_placements` ; index `card_field_values_card_idx` pour les lectures par affaire |
| `field_id` | `uuid` | PK composite `(placement_id, field_id)` ; FK **composite** `(field_id, workflow_id) → form_fields (id, workflow_id)`, `ON DELETE CASCADE` |
| `workflow_id` | `uuid` | non nul ; **charnière** des deux clés composites — c'est lui qui rend impossible une valeur répondant à la question d'un autre workflow |
| `workspace_id` | `uuid` | non nul ; FK composite `(workflow_id, workspace_id) → workflows (id, workspace_id)` |
| `value` | `jsonb` | **nullable** ; SQL `NULL` **et** `'null'::jsonb` signifient explicitement vide. La **forme** est validée par trigger selon `form_fields.type` — un `CHECK` ne peut pas porter de sous-requête, mesuré. **Depuis la migration 47** (`CRM-060` tranche 3), les types `contact` et `user` sont en outre **résolus** : leur cible doit exister dans le **workspace de la valeur** — `public.contacts` pour l'un, `public.workspace_members` pour l'autre. La vérification a lieu **à l'écriture** ; un `jsonb` ne portant pas de clé étrangère, une valeur survit à la suppression de sa cible (`docs/SPEC-contacts.md` §9.4) |
| `updated_by` | `uuid` | nullable, FK `profiles`, `ON DELETE SET NULL` |
| `placement_id` | `uuid` | **le rattachement de la valeur** (`CRM-111` T2.2, migration `0109`, `docs/SPEC-rattachements.md` §3.3) ; **non nul et dans la clé primaire `(placement_id, field_id)`** depuis T2.3.6 (migration `0121`) ; FK composites `(placement_id, card_id) → card_placements (id, card_id)` et `(placement_id, workflow_id) → card_placements (id, workflow_id)` — la **charnière** du workflow —, toutes deux `ON DELETE CASCADE` ; posé par le déclencheur `card_field_values_fill_placement` quand l'écriture l'omet |
| `created_at`, `updated_at` | `timestamptz` | non nuls, `now()` ; `updated_at` par trigger |

Index GIN sur `value` pour les filtres des vues sauvegardées.

**Livrée par `CRM-036`** — voir `docs/SPEC-form-composer.md` §6. Deux précisions opposables que le
tableau d'origine ne portait pas :

- `created_at` s'ajoute, comme pour toute table métier (« Conventions générales » ; **quatrième
  occurrence d'INC-025**) ;
- `value` est **nullable**, contre ce que ce tableau annonçait. MESURÉ : PostgREST convertit un
  `null` JSON en SQL `NULL` et ne sait produire `'null'::jsonb` par aucune écriture — la contrainte
  `NOT NULL` rendait donc inatteignable le « vide explicite » que la même ligne spécifiait, et un
  champ `money` renseigné par erreur n'avait aucune écriture licite qui le remette à vide. INC-054,
  décision 133 ;
- `cards` reçoit `UNIQUE (id, workflow_id)` dans la même migration, **condition** de la première clé
  composite ci-dessus. MESURÉ : sans elle, « there is no unique constraint matching given keys for
  referenced table "cards" ». L'ajout ne change aucun comportement, `id` étant déjà clé primaire.

---

## 5. Cards

### `cards`

**Depuis la migration `0134` (`CRM-111` T2.4.5), l'affaire ne porte plus que ce qui lui appartient en propre** : son
channel, son workflow, son étape, son rang, son responsable, son montant, sa probabilité, sa prochaine action, son
ancienneté, son sommeil et son archivage sont ceux de ses **rattachements** (`card_placements`, ci-dessous ;
`docs/SPEC-rattachements.md` §3.2). Une affaire a toujours au moins un rattachement : l'invariant est tenu en base (§3.1,
décision 770).

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `workspace_id` | `uuid` | FK, non nul (dénormalisé pour les politiques RLS) |
| `title` | `text` | non nul |
| `description` | `text` | |
| `currency` | `text` | défaut `'EUR'` |
| `email_local_part` | `text` | unique global, partie locale de l'adresse de la card |
| `deleted_at` | `timestamptz` | corbeille de l'AFFAIRE (`CRM-077`) |
| `deleted_by` | `uuid` | FK `profiles`, auteur du retrait |
| `created_by` | `uuid` | FK `profiles` |
| `created_at`, `updated_at` | `timestamptz` | |
| `search_tsv` | `tsvector` | colonne générée, index GIN |

**Création** : un utilisateur crée par `creer_affaire` (`SECURITY INVOKER`), qui insère l'affaire puis appelle
`app.poser_premier_rattachement` (`SECURITY DEFINER`, refus `42501` sans le droit d'écrire le channel) ; une insertion
directe sans rattachement est refusée à la validation, `23514 card_without_placement` (décision 768). **Politiques** :
lecture si l'un de ses rattachements se lit (forme optimisée de la décision 667), et la corbeille selon `CRM-077` ; mise à
jour par `app.can_write_card` ; insertion par un membre de l'espace, sous l'invariant.

`email_local_part` est généré par trigger sous la forme `c-<8 caractères base32>`, non devinable
afin qu'une adresse divulguée ne permette pas d'énumérer les autres cards. L'adresse complète
est `email_local_part || '@' || workspaces.inbound_domain`. **Révisé par `CRM-123`, migration `0144`**
(décision 804, `docs/SPEC-cards.md` §3.6) : le préfixe `c-` devient `workspaces.card_address_prefix`, `'c-'` par défaut,
et `platform_regenerate_card_addresses` réécrit les adresses hors du préfixe courant.

**La colonne n'est pas modifiable par un client depuis `CRM-013`** : `authenticated` n'a plus le
privilège `UPDATE` dessus (`docs/SPEC-permissions-rls.md` §4.4). Sans ce retrait, la
non-devinabilité ci-dessus était rendue au client par une simple mise à jour — MESURÉ. La
**lecture** reste ouverte : une adresse de card est une identité, non un secret. `service_role`
conserve l'écriture, dont le seed dépend.

**Livrée par `CRM-040`** — voir `docs/SPEC-cards.md`. Trois précisions que le tableau ci-dessus ne
porte pas, et qui sont opposables :

- `created_at` et `updated_at` s'ajoutent, comme pour toute table métier (« Conventions
  générales » ; troisième occurrence d'INC-025) ;
- la cohérence workspace / workflow / étape est tenue par **trois clés étrangères composites** et
  non par des triggers (décision 109). L'une d'elles a une conséquence non spécifiée : le workflow
  d'un channel **occupé** ne peut plus changer — INC-046, arbitrage attendu ;
- l'alphabet base32 retenu est celui de **Crockford en minuscules**, `0123456789abcdefghjkmnpqrstvwxyz`,
  et la forme est tenue par un `CHECK`, non seulement par le trigger qui la produit.

### `card_placements` — le rattachement d'une affaire à un channel (`CRM-111`, migrations `0108` à `0110`, `0134`)

`docs/SPEC-rattachements.md` §3.1. Les treize colonnes qui étaient celles de `cards` jusqu'à la migration `0134`, aux mêmes
types, plus `id`, `workspace_id`, `card_id`, `created_by`, `created_at`, `updated_at` :

| Colonne | Type | Contraintes |
|---|---|---|
| `channel_id` | `uuid` | non nul |
| `workflow_id` | `uuid` | non nul — suit le channel |
| `current_step_id` | `uuid` | non nul ; écrite par `move_card`, `move_card_to_channel` et `change_channel_workflow` seulement |
| `position` | `numeric` | rang dans la colonne du board ; **attribué par `card_placements_attribuer_position`** quand il manque (migration `0134`) |
| `owner_id` | `uuid` | FK `profiles` |
| `amount` | `numeric(14,2)` | montant |
| `probability_override` | `numeric(5,2)` | sinon celle de l'étape ; `CHECK` 0 à 100 |
| `next_action`, `next_action_at` | `text`, `timestamptz` | prochaine action, alimente « Ma journée » |
| `entered_step_at` | `timestamptz` | entrée dans l'étape courante, base des relances ; écrite par les fonctions seulement |
| `health_score` | `integer` | **inemployée** : les scores se calculent à la lecture, `health_momentum(card_placements)` et `health_commercial(card_placements)` (migration `0134`, décision 768) |
| `snoozed_until` | `timestamptz` | sommeil ; écrite par `snooze_card` et `wake_card` seulement |
| `archived_at` | `timestamptz` | archivage du rattachement |

**Le premier rattachement d'une affaire écrit son événement `created`** (`card_placements_evenement_creation`, migration
`0134`, décision 770) ; l'invariant « au moins un rattachement » est tenu par deux déclencheurs de contrainte **différés**,
`cards_au_moins_un_rattachement` et `card_placements_au_moins_un_rattachement`, dont la clé de service et les sessions
d'administration sont exemptées (décision 770).

| Contrainte | Règle |
|---|---|
| `card_placements_card_fk` | `(card_id, workspace_id) → cards (id, workspace_id)`, `on delete cascade` |
| `card_placements_channel_fk` | `(channel_id, workspace_id) → channels (id, workspace_id)`, `on delete cascade` |
| `card_placements_channel_workflow_fk` | `(channel_id, workflow_id) → channels (id, workflow_id)`, **`deferrable initially immediate`** : `change_channel_workflow` change le workflow du channel avant celui des rattachements, et la diffère en la nommant (depuis la migration `0134`, elle seule : la clé de `cards` a disparu avec ses colonnes) |
| `card_placements_step_fk` | `(current_step_id, workflow_id) → workflow_steps (id, workflow_id)` |
| uniques | `(card_id, channel_id)`, `(id, workflow_id)`, `(id, card_id)` ; `card_placements_one_per_card_idx`, qui tenait un rattachement par affaire pendant la transition, est **retiré par la migration `0148`** (`CRM-111` T3) : une affaire peut être rattachée à plusieurs channels, un par channel |
| index | `(channel_id, current_step_id, position)`, `(workspace_id, next_action_at)`, `(owner_id)` |

**Lecture** (T2.1, migration `0108`) : `card_placements_select`, sous la forme optimisée de la décision 667 —
`channel_id in (select unnest(app.readable_channel_ids()))`, la fonction étant `STABLE`, `SECURITY DEFINER`, sans cache, et
sa fraîcheur prouvée en requête préparée (`supabase/tests/0097`).

**Deux miroirs pendant la transition (décision 705) — retirés par la migration `0134`.** `card_placements_mirror_insert` et
`card_placements_mirror_update`, sur `cards` (T2.1), reportaient dans le rattachement toute écriture de l'affaire ;
`card_placements_mirror_to_card`, sur `card_placements` (T2.3.0, migration `0110`), reportait sur `cards` toute écriture du
rattachement. Ils sont tombés avec les colonnes de `cards`.

**Écriture** (T2.3.0) : `authenticated` écrit les sept colonnes ouvertes — `position`, `owner_id`, `amount`,
`probability_override`, `next_action`, `next_action_at`, `archived_at` — sous `card_placements_update`, qui exige d'écrire
le channel du rattachement ; `public.ecriture_permise(card_placements)` le dit à l'interface. L'étape, le channel, le
workflow et le sommeil restent aux fonctions ; ni insertion ni suppression. `service_role` insère et met à jour pour le
seed depuis la migration `0124` (décision 746), et ne retire rien.

**Timeline** (T2.3.0) : `channel_changed`, `workflow_changed`, `moved`, `assigned`, `archived`, `unarchived`, `snoozed`
et `woken` sont écrits par le déclencheur `card_placements_write_events`, avec le vocabulaire et les charges utiles d'avant
et le rattachement dans `card_events.placement_id` ; `cards` ne garde que la corbeille, la création étant écrite par le
premier rattachement depuis la migration `0134`.

### `card_comments`

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | clé primaire, `gen_random_uuid()` |
| `card_id` | `uuid` | non nul, FK `cards (id)` `on delete cascade` |
| `workspace_id` | `uuid` | non nul, **dérivé de la card par trigger** ; clé composite `(card_id, workspace_id) → cards (id, workspace_id)` |
| `author_id` | `uuid` | nullable, FK `profiles` `ON DELETE SET NULL`, défaut `auth.uid()` |
| `body` | `text` | non nul, markdown ; `CHECK` **conditionnel** : 1 à 10 000 caractères tant que le commentaire vit, **chaîne vide** dès qu'il est supprimé |
| `created_at` | `timestamptz` | non nul, défaut `now()` |
| `edited_at` | `timestamptz` | posé par trigger quand le corps change, jamais par le client |
| `deleted_at` | `timestamptz` | posé par trigger ; **irréversible**, et le corps est alors vidé |
| `deleted_by` | `uuid` | nullable, FK `profiles` `ON DELETE SET NULL` ; posé par trigger avec `deleted_at` — **audit de la modération** (migration 35, décision 374) |

**`mentions uuid[]` A ÉTÉ RETIRÉE par la migration 63** (`CRM-064`, `docs/SPEC-notifications.md`
§7.4). Elle était décrite ici comme « destinataires de notification, jamais alimentée » ; la mesure
M8 du §2 de cette spécification a établi qu'elle n'était pas inerte mais **ouverte à l'insertion** —
le privilège `INSERT` de la table étant de table —, sans intégrité référentielle (INC-033) ni règle
d'éligibilité. Elle est remplacée par la relation ci-dessous.

### `public.card_comment_mentions` — `CRM-064`

Une personne nommément désignée dans un commentaire. **Poser une mention ne prévient personne** :
c'est un fait, pas encore un message — la table `notifications` est la tranche 2 de `CRM-064`.

| Colonne | Type | Contraintes |
|---|---|---|
| `comment_id` | `uuid` | non nul, partie de la clé primaire ; clé composite `(comment_id, workspace_id) → card_comments (id, workspace_id)` `on delete cascade` |
| `profile_id` | `uuid` | non nul, partie de la clé primaire, FK `profiles (id)` `on delete cascade` |
| `workspace_id` | `uuid` | non nul, **dérivé du commentaire par trigger**, jamais décidé par le client |
| `created_at` | `timestamptz` | non nul, posé par le trigger |

**Clé primaire `(comment_id, profile_id)`** : on ne mentionne pas deux fois la même personne dans le
même commentaire, et aucun code n'a à le vérifier. **Index** `(profile_id, created_at desc)` pour la
lecture inverse — « qu'est-ce qui me mentionne ».

**La règle d'éligibilité est appliquée par un trigger** : un profil ne peut être mentionné que s'il
a un accès effectif différent de `none` sur le channel de la card. Elle s'appuie sur
`app.can_read_card_pour(card, profil)`, **généralisation** de `app.can_read_card` par un paramètre —
les quatre fonctions historiques de la chaîne d'accès sont devenues des délégations d'une ligne, de
sorte que la règle n'a toujours **qu'une seule écriture** (`docs/SPEC-notifications.md` §5.3).

**Trois politiques et trois seulement** : lecture pour qui lit l'affaire, insertion et suppression
pour l'**auteur** du commentaire tant qu'il conserve le droit d'écriture. **Aucune politique
`UPDATE` et aucun privilège `UPDATE`** — une mention se retire, elle ne se modifie pas. **La table
n'est pas publiée au temps réel** : rien ne s'y abonne — c'est `notifications` que la sous-tranche
3a a publiée, jamais la mention, dont l'écran ne lit que la conséquence.

**Commenter exige le droit d'ÉCRITURE sur le channel de la card, non le droit de lecture.** Cette
ligne corrige une phrase de ce chapitre — « tout membre pouvant lire la card peut commenter » — que
le §4 de `docs/SPEC-permissions-rls.md` et la Definition of Done de `CRM-043` contredisaient tous
deux, la seconde exigeant nommément la preuve du refus opposé à un `viewer`. La contradiction est
consignée en **INC-071** ; le comportement retenu est celui des deux sources concordantes, et le
motif complet vit dans `docs/SPEC-cards.md` §13.6.

**La modification est réservée à l'auteur ; la suppression lui est ouverte, ainsi qu'aux `admin` du
workspace.** `CRM-043` avait livré l'intersection des deux énoncés — l'auteur seul pour les deux
gestes — faute d'arbitrage, en nommant sa conséquence : aucun modérateur ne pouvait retirer un
propos déplacé. L'arbitrage est rendu (décision 367, lot G) et mis en œuvre par la décision 374 :
**INC-072 est close**. Modifier le propos d'autrui reste impossible à tous — c'est une falsification,
non une modération —, la borne étant tenue par le **trigger**, qu'aucune politique RLS ne peut
remplacer faute d'`OLD`. La suppression par un tiers est **auditée** par `deleted_by`.

`updated_at` **n'est pas ajoutée**, seul écart assumé à la convention générale ci-dessous :
`edited_at` et `deleted_at` nomment les deux seules évolutions possibles d'un commentaire, et les
confondre serait perdre de l'information (`docs/SPEC-cards.md` §13.2).

**Première table du produit publiée au temps réel.** `alter publication supabase_realtime add table
public.card_comments` : `realtime.apply_rls` évalue alors la politique `SELECT` pour chaque abonné,
de sorte qu'un membre sans accès à la card ne reçoit **rien** (`docs/SPEC-cards.md` §13.9).

### `card_activities`
Activités typées **réalisées**, distinctes des commentaires libres — `CRM-067` (`docs/SPEC-activites.md` §3, décisions
647 à 650). *Révisé par la décision 650* : le type `note` est retiré — un commentaire en est déjà une — ; `subject`, la
pierre tombale et les participants sont ajoutés, comme la spécification validée le prévoit.

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `card_id`, `workspace_id` | `uuid` | `workspace_id` dérivé de l'affaire par trigger |
| `type` | `text` | `CHECK (type IN ('call','meeting','visio'))` |
| `occurred_at` | `timestamptz` | non nul ; jamais futur à plus de 5 minutes (trigger, `23514` `activity_in_future`) |
| `duration_minutes` | `integer` | de 1 à 1440, ou nul |
| `subject` | `text` | 1 à 200 caractères, vide seulement en pierre tombale |
| `body` | `text` | compte rendu, 20 000 caractères au plus |
| `author_id` | `uuid` | défaut `auth.uid()`, FK `profiles` `ON DELETE SET NULL` |
| `created_at`, `edited_at`, `deleted_at` | `timestamptz` | posés par les triggers, jamais par le client |
| `deleted_by` | `uuid` | qui a retiré, FK `profiles` `ON DELETE SET NULL` |

### `card_activity_participants`
Les participants d'une activité : `activity_id` (cascade), et **exactement un** de `contact_id` — un contact **lié à
l'affaire** — ou `profile_id` — un **membre de l'espace** (trigger, `23514` `participant_outside_card`). Un retrait de
l'activité retire ses participants.

### `card_events`
Timeline **append-only**, alimentée par triggers. Aucune écriture directe par un client.

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `card_id`, `workspace_id` | `uuid` | |
| `type` | `text` | `CHECK` sur les **dix** valeurs livrées : `created`, `moved`, `assigned`, `channel_changed`, `workflow_changed`, `archived`, `unarchived`, `trashed`, `restored`, `field_changed` |
| `actor_id` | `uuid` | nul si l'auteur est un service — FK `profiles(id)` `ON DELETE SET NULL` |
| `payload` | `jsonb` | non nul, défaut `'{}'` ; avant/après, **sans aucun libellé** (`docs/SPEC-cards.md` §14.6) |
| `created_at` | `timestamptz` | non nul, défaut **`clock_timestamp()`** et non `now()` |
| `placement_id` | `uuid` | **le rattachement d'un événement de rattachement** (`CRM-111` T2.2, migration `0109`, décision 670) : renseigné pour `moved`, `assigned`, `channel_changed`, `workflow_changed`, `archived`, `unarchived`, `snoozed`, `woken`, `stalled` et `field_changed`, nul pour les événements de l'affaire — contrainte `card_events_placement_by_type` ; posé par le déclencheur `card_events_fill_placement`. **Aucune clé étrangère** : un événement survit à son rattachement |

**`clock_timestamp()` et non `now()`, et c'est mesuré.** `now()` rend l'heure de début de
transaction : trois événements écrits par un même `UPDATE` porteraient le même horodatage, et
l'ordre du fil deviendrait celui, arbitraire, de leurs `uuid`. MESURÉ le 2026-08-05 :
`clock_timestamp()` rend trois valeurs distinctes, dans l'ordre réel des écritures
(`docs/SPEC-cards.md` §14.3).

**`mail_received` et `mail_sent` sont REFUSÉS par le `CHECK`** tant que `CRM-054` et `CRM-058`
n'écrivent pas ces événements : une valeur autorisée que rien ne produit laisse croire à une
capacité inexistante. `unarchived` et `restored` s'y ajoutent en revanche, le §4 de
`docs/SPEC-cards.md` posant que l'archivage et la corbeille sont **réversibles**.

**`channel_changed` est la neuvième, ajoutée par `CRM-045`**, et son arrivée a éprouvé le mécanisme
que `CRM-044` avait posé : le `CHECK` a refusé la valeur en `23514` tant que la migration ne l'avait
pas étendue, dans le **même** changement que le trigger qui l'écrit. **`workflow_changed` est la
dixième, portée par `CRM-019`.** Les trois gestes s'excluent : un changement de channel prévaut,
sinon un changement de workflow prévaut, sinon seulement un changement d'étape écrit `moved`
(`docs/SPEC-change-channel-workflow.md` §6).

**Une seule exception, écrite et bornée** (décision 670) : la migration de bascule de `CRM-111` (numérotée `0102` par la décision 670, renumérotée à son écriture : `0102` est pris par `CRM-113` T1, décision 677) suspend
`card_events_refuser_maj` le temps d'une instruction, pour renseigner la colonne nouvelle `placement_id` des événements
existants, puis le réactive ; aucune autre colonne n'est écrite (`docs/SPEC-rattachements.md` §5).

**Aucune colonne `updated_at`**, et ce n'est pas un écart aux conventions générales mais leur
conséquence : une ligne qu'aucun rôle ne peut modifier — pas même `service_role`, pas même le
propriétaire, un trigger `BEFORE UPDATE` levant `card_event_immutable` — n'a pas de date de
dernière modification.

### Tables satellites

| Table | Contenu |
|---|---|
| `tags`, `card_tags` | Étiquettes transverses, filtrables |
| `card_watchers` | Abonnements aux notifications d'une card |
| `card_checklists`, `card_checklist_items` | Sous-tâches |
| `card_templates` | Modèles par channel : champs pré-remplis et checklist type |

---

## 6. Relations

### `organizations`

**Livré par `CRM-060` tranche 1** (migration `0045`, `docs/SPEC-contacts.md` §2.1).

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `name` | `text` | non nul, `btrim(name) <> ''` |
| `domain` | `text` | unique **partielle** par workspace sur `lower(domain)` — forme canonique en minuscules (RFC 1035) —, pivot du rapprochement des emails |
| `website` | `text` | forme `http(s)://…` lorsqu'il est présent |
| `created_at`, `updated_at` | `timestamptz` | conventions générales |

Contrainte composite ajoutée : `UNIQUE (id, workspace_id)` — rend exprimable la FK composite
depuis `contacts`, sans changer aucun comportement.

### `contacts`

**Livré par `CRM-060` tranche 1** (migration `0045`, `docs/SPEC-contacts.md` §2.2).

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `organization_id` | `uuid` | FK **composite** `(organization_id, workspace_id)` → `organizations`, `on delete set null (organization_id)` — cloisonnement structurel, la liste de colonnes évite d'annuler `workspace_id` non nul |
| `full_name` | `text` | non nul, `btrim(full_name) <> ''` |
| `email` | `text` | unique **partielle** par workspace sur `lower(email)` |
| `phone`, `role_title` | `text` | |
| `source` | `text` | `manual`, `email`, `import` — défaut `manual` |
| `anonymized_at` | `timestamptz` | **`CRM-072` T3** (migration `0118`) : posée par `anonymize_contact` ; non nulle, le contact ne se modifie plus (déclencheur `contacts_refuse_after_anonymization`, sauf `organization_id` mis à `null` par sa clé) |
| `created_at`, `updated_at` | `timestamptz` | conventions générales |

Contrainte composite ajoutée : `UNIQUE (id, workspace_id)` — rend exprimable la FK composite
depuis `card_contacts`.

### `card_contacts`

**Livré par `CRM-060` tranche 1** (migration `0045`, `docs/SPEC-contacts.md` §2.3). Association
n-n, avec un rôle **libre** (`decideur`, `prescripteur`, `technique`, …).

| Colonne | Type | Contraintes |
|---|---|---|
| `workspace_id`, `card_id`, `contact_id` | `uuid` | non nuls |
| `role` | `text` | facultatif, non vide lorsqu'il est présent |
| `created_at` | `timestamptz` | conventions générales |

Clé primaire `(card_id, contact_id)`. FK **composites** vers `cards (id, workspace_id)` et
`contacts (id, workspace_id)`, toutes deux `on delete cascade` : le cloisonnement `workspace_id`
est garanti structurellement, aucun trigger requis.

---

## 7. Messagerie

Spécification complète : `docs/SPEC-mail-subsystem.md`. La séparation entre compte entrant et
identité sortante traduit une contrainte réelle : un utilisateur peut recevoir sur une boîte et
répondre depuis une adresse hébergée ailleurs.

### `mail_inbound_accounts` (IMAP)

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `owner_id` | `uuid` | FK `profiles`, **nul = boîte système du workspace** |
| `label` | `text` | non nul |
| `imap_host` | `text` | non nul |
| `imap_port` | `integer` | non nul |
| `imap_security` | `text` | `CHECK (imap_security IN ('ssl','starttls','none'))` |
| `imap_username` | `text` | non nul |
| `secret_id` | `uuid` | référence Vault — **révoquée en lecture pour `authenticated`** |
| `watch_folders` | `text[]` | défaut `{INBOX}` |
| `folder_style` | `text` | `CHECK (folder_style IN ('folder','label'))` |
| `sync_state` | `jsonb` | dernier `UIDVALIDITY` et dernier UID vu par dossier |
| `backfill_months` | `integer` | profondeur d'import initial |
| `status` | `text` | `pending`, `ok`, `error`, `disabled` — **écrit par le serveur seul** |
| `last_sync_at` | `timestamptz` | dernière lecture de messages — dû par `CRM-054` |
| `last_checked_at` | `timestamptz` | dernier **test de connexion**, ajouté par `CRM-052` |
| `last_error` | `text` | **code stable** du §13.7, jamais le texte du serveur distant |

Deux index uniques **partiels** (`CRM-052`, `docs/SPEC-mail-subsystem.md` §13.2) : une boîte
système par workspace — `UNIQUE (workspace_id) WHERE owner_id IS NULL` — et une boîte personnelle
par utilisateur — `UNIQUE (workspace_id, owner_id) WHERE owner_id IS NOT NULL`. Sans le premier,
deux catch-all liraient le même domaine et dédoubleraient chaque message.

`last_checked_at` n'était pas déclarée ici avant `CRM-052`, et son absence confondait deux
questions : « quand ai-je lu des messages » et « quand la connexion a-t-elle été éprouvée ». Seule
la seconde a une réponse tant que `CRM-054` n'est pas livrée.

`status`, `last_error`, `last_checked_at`, `last_sync_at`, `sync_state` et `secret_id` sont
**fermées en écriture** à `authenticated` : leur valeur est un constat du serveur. L'écriture d'un
compte passe par `app.upsert_mail_inbound_account`, seul chemin ouvert au client, et le mot de
passe n'atteint jamais la table — il va dans Vault.

### `mail_outbound_identities` (SMTP)

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `owner_id` | `uuid` | FK `profiles`, nul = identité de service |
| `label` | `text` | non nul |
| `smtp_host`, `smtp_port`, `smtp_security`, `smtp_username` | | comme ci-dessus |
| `secret_id` | `uuid` | référence Vault, mêmes restrictions |
| `from_address` | `text` | non nul — l'adresse réellement affichée |
| `from_name` | `text` | |
| `signature_text` | `text` | signature en **texte brut**, bornée à 2000 caractères (`mail_outbound_identities_signature_borne`). **Renommée depuis `signature_html` par `CRM-063` tranche 3** — le sous-système expédie du `text/plain`, et INC-215 dénonçait une colonne morte au nom faux. `public.queue_outbound_email` l'ajoute à la fin de chaque corps mis en file, précédée d'une ligne vide et du séparateur `-- ` de la RFC 3676 §4.3 (`docs/SPEC-modeles-emails.md` §10.3). `NULL` = aucune signature ; une chaîne vide est ramenée à `NULL` à l'écriture |
| `is_default` | `boolean` | une seule par utilisateur — index unique **partiel**, et un trigger **rabat** les autres au lieu de refuser (`CRM-053`, `docs/SPEC-mail-subsystem.md` §14.2) |
| `daily_quota` | `integer` | garde-fou anti-abus. **Révisée par `CRM-058`** : `NULL` = aucun plafond, un entier = le plafond du jour **UTC**, `0` = cette identité n'envoie pas. Le `not null default 0` d'origine interdisait tout envoi dès qu'un consommateur existait — mesuré |
| `status`, `last_error` | | mêmes règles qu'au §12 des comptes entrants : écrites par le serveur seul, `last_error` portant l'un des six codes du §13.7 |
| `last_checked_at` | `timestamptz` | dernier test de connexion, ajouté par `CRM-053` |

### `mail_messages`
Message canonique, dédoublonné.

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `rfc822_message_id` | `text` | unique avec `workspace_id` |
| `in_reply_to` | `text` | |
| `references` | `text[]` | |
| `subject` | `text` | |
| `from_addr`, `from_name` | `text` | |
| `to_addrs`, `cc_addrs` | `text[]` | |
| `sent_at` | `timestamptz` | date du message |
| `body_text`, `body_html` | `text` | |
| `raw_path` | `text` | message brut dans Storage |
| `direction` | `text` | `CHECK (direction IN ('inbound','outbound'))` |
| `card_id` | `uuid` | FK `cards`, nul tant que non classé |
| `classification` | `text` | `CHECK (classification IN ('auto','manual','unclassified'))` |
| `classified_by` | `uuid` | FK `profiles`, nul si automatique |
| `suggested_card_id` | `uuid` | FK `cards` `on delete set null`, nul par défaut — **suggestion** de la règle 3 du classement (`CRM-060` tranche 2) : card d'un contact expéditeur rattaché à **exactement une** card active. INDICE de tri, jamais un rattachement ; le message reste non classé |
| `suggested_at` | `timestamptz` | horodate le calcul de la suggestion, nul si aucune |
| `filed_at` | `timestamptz` | quand le message a été COPIÉ dans le dossier de sa card — `CRM-059` §20.5, nul si non rangé ou rangement manqué |
| `snoozed_until` | `timestamptz` | mise en sommeil : non nulle ET future ⇒ la card dort. **Fermée en écriture à `authenticated` depuis `CRM-081`** — elle s'écrit par `snooze_card` et `wake_card` |
| `search_tsv` | `tsvector` | index GIN |
| `body_skip_reason` | `text` | **`INC-393`, migration `0215`** : nulle, ou `too_large` (liste fermée) — le message a été annoncé au-dessus de `MAIL_MAX_MESSAGE_MB`, seuls ses en-têtes sont gardés (ni corps ni pièce). Écrite par le service seul |
| `raw_size_bytes` | `bigint` | **`INC-393`, migration `0215`** : la taille ANNONCÉE (`RFC822.SIZE`) du message non lu ; nulle si `body_skip_reason` l'est, strictement positive sinon — jamais l'une sans l'autre |

**Livré par `CRM-059`** : `messages_a_ranger(account_id)` rend les messages classés dont aucune
occurrence n'a jamais été rangée, pour ce compte — une seule ligne par message, sa plus ancienne
occurrence. `marquer_message_range(message_id)` ferme le fait après une copie IMAP réussie, jamais
à la classification. Réservées à `service_role` — migration 32.

Un message classé dans une card **reste** dans l'inbox globale : le classement renseigne
`card_id`, il ne retire rien.

### `mail_message_occurrences`
Un même message peut exister dans plusieurs boîtes (boîte système et boîte mirroir).

| Colonne | Type | Contraintes |
|---|---|---|
| `message_id` | `uuid` | PK composite |
| `account_id` | `uuid` | PK composite, FK `mail_inbound_accounts` |
| `folder` | `text` | PK composite |
| `uid` | `bigint` | UID IMAP dans ce dossier |
| `flags` | `text[]` | |

### `mail_message_reads` — livrée par `CRM-057` tranche 2 (migration `0105`)
Les messages REÇUS qu'une personne a lus dans l'inbox (`docs/SPEC-mail-subsystem.md` §18 bis.3). L'état est
**personnel** : une ligne par message et par personne. Un message envoyé est toujours lu, sans ligne.

| Colonne | Type | Contraintes |
|---|---|---|
| `message_id` | `uuid` | PK composite, FK `mail_messages` `on delete cascade` |
| `user_id` | `uuid` | PK composite, FK `profiles` `on delete cascade` |
| `read_at` | `timestamptz` | non nul, `now()` |

Index `(user_id, message_id)`. RLS : **lecture de ses lignes seules** (`mail_message_reads_lecture`) ; **aucune écriture
directe** — ni politique ni privilège pour `authenticated`. Les seules portes :

- **`public.mark_messages_read(p_message_ids uuid[]) returns integer`** — `SECURITY DEFINER` : marque lus, pour
  l'appelant, les messages **reçus** qu'il voit (`app.peut_voir_message`) ; un message invisible, inconnu ou envoyé est
  ignoré sans erreur ; idempotente. Refus : `42501 not_authenticated`, `22023 too_many_messages` (plus de 200).
- **`public.mark_message_unread(p_message_id uuid) returns boolean`** — `SECURITY DEFINER` : retire la lecture de
  l'appelant ; faux pour un message invisible ou déjà non lu.
- **`public.is_read(public.mail_messages) returns boolean`** — colonne calculée, `SECURITY INVOKER` : vrai pour un
  message `outbound` ou lu par l'appelant.
- **`public.inbox_arborescence()`** gagne **`unread_count`**, à côté de `nombre` qui reste (décision 716).

### `mail_attachments`

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `message_id`, `card_id` | `uuid` | `card_id` recopié pour un accès direct depuis la card |
| `filename` | `text` | non nul, assaini |
| `mime_type` | `text` | déterminé par inspection, pas seulement par l'extension |
| `size_bytes` | `bigint` | |
| `storage_path` | `text` | |
| `sha256` | `text` | déduplication du contenu |
| `av_status` | `text` | `CHECK (av_status IN ('pending','clean','infected','skipped'))` |
| `extracted_text` | `text` | pour la recherche dans le contenu |

Une pièce jointe n'est téléchargeable qu'en statut `clean`.

**Livré par `CRM-057`** : jusque-là, le bucket `mail-attachments` ne portait **aucune** politique et
refusait donc tout le monde. La politique de lecture de `storage.objects` n'ouvre que
l'intersection « bucket `mail-attachments` » ∩ « pièce `clean` » ∩ « message visible »
(`app.peut_voir_message`). Aucune écriture n'est ouverte : le dépôt reste le fait de `service_role`.

### `mail_outbox`
File d'envoi persistante. **Livrée par `CRM-058`** (migration 30). Aucune écriture par un client :
`queue_outbound_email` est la seule porte, et elle oppose six refus (`docs/SPEC-mail-subsystem.md`
§19.4). La lecture suit la card : un envoi appartient à l'affaire au nom de laquelle il part.

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `identity_id` | `uuid` | FK `mail_outbound_identities` |
| `card_id` | `uuid` | détermine le `Reply-To` |
| `in_reply_to_message_id` | `uuid` | FK `mail_messages`, pour le fil |
| `to_addrs`, `cc_addrs`, `bcc_addrs` | `text[]` | |
| `subject`, `body_html`, `body_text` | `text` | |
| `attachments` | `jsonb` | chemins Storage |
| `status` | `text` | `queued`, `sending`, `sent`, `failed`, `cancelled` |
| `attempts` | `integer` | défaut 0 |
| `next_attempt_at` | `timestamptz` | backoff exponentiel |
| `last_error` | `text` | assaini |
| `sent_message_id` | `uuid` | FK `mail_messages` une fois envoyé |

### Autres tables de messagerie

| Table | Contenu |
|---|---|
| `mail_folder_map` | Correspondance entre une card/channel/track et le chemin IMAP réellement créé, par compte |
| `card_sequence_enrollments` | Inscription d'une card à une cadence, arrêtée dès qu'une réponse arrive — **LIVRÉE le 2026-08-25** par `CRM-063` sous-tranche 4b, migration 60. Voir le détail ci-dessous |

### `card_sequence_enrollments` — l'inscription d'une affaire à une cadence (`CRM-063` sous-tranche 4b, migration 60)

Spécification : `docs/SPEC-modeles-emails.md` §12. **Livrée le 2026-08-25** ; cette table était
annoncée par le présent chapitre depuis `CRM-000`, avec sa définition en une ligne — « arrêtée dès
qu'une réponse arrive » —, et la mesure du §12.1 n'a fait que confirmer ce que cette ligne disait.

| Colonne | Type | Contraintes |
|---|---|---|
| `id`, `workspace_id` | `uuid` | |
| `card_id` | `uuid` | FK composite `(card_id, workspace_id)` → `cards` **`on delete cascade`** |
| `sequence_id` | `uuid` | FK composite → `mail_sequences` **`on delete no action`**, ajournable — `restrict` jusqu'à la migration 85 (INC-268) |
| `identity_id` | `uuid` | FK → `mail_outbound_identities` **`on delete no action`**, ajournable (INC-268) — la séquence n'en porte aucune (§11.2), l'armement la choisit |
| `armed_by` | `uuid` | FK `profiles` `on delete set null`. **Trace, jamais un droit** |
| `armed_at` | `timestamptz` | ancre du **premier palier** ET borne de la détection de réponse |
| `last_position`, `last_sent_at` | `integer`, `timestamptz` | dernier palier expédié et son instant. **Nuls ensemble ou renseignés ensemble** (`card_sequence_enrollments_progression_coherente`) : une position sans son instant ne saurait pas quand le palier suivant est dû |
| `status` | `text` | `active` ou `closed`, et **il n'y a pas de troisième valeur** — `closed_reason` dit pourquoi |
| `closed_reason` | `text` | `reply`, `card_ineligible`, `manual`, `exhausted`, `identity_withdrawn` — les cinq fins du §12.7 ; la cinquième n'est écrite que par la migration de la décision 805 (INC-335) |
| `closed_at` | `timestamptz` | non nul **si et seulement si** `status = 'closed'` (`card_sequence_enrollments_fermeture_coherente`) |

**Aucune colonne `next_due_at`** : l'échéance se **dérive** de `last_sent_at` (ou d'`armed_at`) et du
`delai_jours` du palier suivant. Une colonne recopiée serait la seconde source de vérité que le §9.4
de `docs/SPEC-relances.md` a déjà refusée.

**Index unique PARTIEL** `card_sequence_enrollments_active_unique` sur `(card_id) where status =
'active'` : **une seule inscription active par affaire**, et autant de fermées que son histoire en
compte. Deux cadences armées enverraient deux messages le même jour sans qu'aucune contrainte ne le
voie.

**Écriture fermée à TOUT LE MONDE**, comme `mail_outbox` et pour la même raison. Une seule politique,
de **lecture** — `app.can_read_card(card_id)`. Les trois portes sont
`public.armer_sequence_relance(uuid, uuid, uuid)` (huit refus ; par rattachement — `p_placement` — depuis `CRM-111` T2.3.5, migration `0119`), `public.interrompre_sequence_relance(uuid)`
(idempotente) et `app.executer_sequences_relance()`, le job quotidien `p2enjoy-sequences-relance`.

**`app.mail_outbox_inserer`** est, depuis cette migration, la **seule ligne d'insertion** dans
`mail_outbox` : `queue_outbound_email` la délègue, et le job l'emprunte. La règle « ce qui est stocké
est ce qui part » (§10.3) garde ainsi une définition unique.

### `mail_templates` — modèle d'email (`CRM-063` tranche 1, migration 55)

Spécification : `docs/SPEC-modeles-emails.md` §2. **Livrée le 2026-08-25** ; cette table était
annoncée par le présent chapitre depuis `CRM-000`, avec la forme de variable qu'elle emploie.

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | clé primaire, `gen_random_uuid()` |
| `workspace_id` | `uuid` | FK `workspaces` `ON DELETE CASCADE` — le modèle appartient au **workspace**, jamais à un track, à un channel ou à une identité (§2.1) |
| `name` | `text` | non nul, 1 à 120 caractères après `app.btrim_blancs` ; **unique par workspace** sur la forme normalisée (`mail_templates_workspace_name_key`) |
| `subject` | `text` | non nul, 1 à 300 caractères normalisés ; **aucune variable inconnue** |
| `body_text` | `text` | non nul, 1 à 20 000 caractères normalisés ; **aucune variable inconnue**. Texte, jamais HTML — `docs/SPEC-mail-subsystem.md` §18 |
| `created_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` — **trace, jamais un droit** : aucune politique ne la lit |
| `created_at`, `updated_at` | `timestamptz` | `updated_at` par `app.set_updated_at()` |

**Aucune colonne `archived_at`** : un modèle se **supprime** réellement, comme un bloc d'objectif.
La tranche 4 posera la clé étrangère du palier de séquence en `on delete restrict`.

**Les variables sont une liste FERMÉE, et le refus vit en base.** `app.mail_template_variables()`
— `immutable` — rend les **douze** noms, chacun désignant une colonne réelle ; la migration écrit sa
source en regard de chacun. `app.mail_template_variables_inconnues(text)` — `immutable` — rend les
trous du texte absents de cette liste, triés et dédoublonnés, et les deux contraintes
`mail_templates_subject_variables` et `mail_templates_body_variables` exigent qu'elle rende un
tableau vide. Le refus est nommé **par colonne**, pour que l'écran sache où placer son message.

**Autorisations, patron de `goal_boards`** : lecture par tout membre (`app.is_workspace_member`),
insertion, mise à jour et suppression réservées à `admin` et `business_developer`
(`app.workspace_role`). Privilèges refermés nommément — `revoke all … from anon, authenticated`
puis `grant` par action —, la distribution accordant `all privileges` par défaut.

#### `public.rendre_modele_email` — le rendu (`CRM-063` tranche 2a, migration 56)

Spécification : `docs/SPEC-modeles-emails.md` §8. **Livrée le 2026-08-25.**

```
public.rendre_modele_email(p_template_id uuid, p_card_id uuid,
                           p_contact_id uuid default null, p_identity_id uuid default null)
  returns table (subject text, body_text text, variables_nulles text[])
```

`stable`, **`security invoker`** — la RLS de `mail_templates`, `cards`, `channels`, `contacts`,
`organizations` et `mail_outbound_identities` s'applique telle quelle, et **aucun prédicat n'est
recopié**. Un modèle ou une affaire non lisible rend **zéro ligne**, jamais une erreur, et
**indiscernable** d'un identifiant inconnu. `grant execute` à `authenticated` et `service_role`,
**jamais à `anon`**.

**UN TROU DONT LA SOURCE EST NULLE REND LA CHAÎNE VIDE, ET LE RENDU LE NOMME** dans
`variables_nulles` — trié, dédoublonné, et **borné aux variables que le modèle emploie réellement**.
Le tiret est écarté : il inventerait une valeur. Le refus d'envoyer est écarté **à cet endroit** : il
appartient à l'expéditeur, et une fonction qui refuse ne rend rien à prévisualiser. C'est ce
troisième retour qui rend la chaîne vide acceptable — sans lui, le défaut n'apparaîtrait qu'à
l'envoi, c'est-à-dire chez le destinataire.

**LES SOURCES NE SE DEVINENT PAS** (§8.5) : `p_contact_id` nul fait trois trous nommés — `card_contacts`
admet plusieurs contacts par affaire —, et `p_identity_id` nul en fait deux — **deux** identités du
seed portent `is_default`, les index uniques partiels étant par personne et pour le service.

**Deux valeurs non textuelles sont formatées** : `card.amount` par `to_char(…, 'FM999999999990.00')`,
et `card.next_action_at` par `to_char(… at time zone 'UTC', 'DD/MM/YYYY HH24:MI')` — **en UTC**,
aucune colonne de fuseau n'existant dans le schéma. C'est une limite nommée, consignée à INC-216 et
figée par une assertion.

La substitution vit dans `app.mail_template_substituer(text, jsonb)` — `immutable` —, qui découpe le
texte sur le **même motif** que `app.mail_template_variables_inconnues` : la fonction qui refuse à
l'écriture et celle qui substitue à la lecture doivent découper de la même façon, sans quoi un texte
accepté porterait un trou que le rendu ne verrait pas.

#### `public.mail_template_variables` — le guichet de la liste (`CRM-063` tranche 2b, migration 57)

Spécification : `docs/SPEC-modeles-emails.md` §9.3. **Livrée le 2026-08-25.**

```
public.mail_template_variables() returns text[]
```

`immutable`, `security invoker`. Elle **DÉLÈGUE** à `app.mail_template_variables()` et ne redéclare
rien : la liste reste écrite **une seule fois** (§3). `grant execute` à `authenticated` et
`service_role`, **jamais à `anon`** — les privilèges de `public.rendre_modele_email`, repris sans
changement.

**POURQUOI CE GUICHET EXISTE, ET CE N'EST PAS UNE COMMODITÉ.** MESURÉ le 2026-08-25 :
`PGRST_DB_SCHEMAS` vaut `public,storage,graphql_public`, si bien que le schéma `app` n'est **pas
exposé** et que la source unique est hors de portée de l'écran. L'autre issue — recopier les douze
noms en TypeScript — est écartée : une treizième variable ajoutée au §2.4 laisserait la palette de
l'écran muette sur elle, sans qu'aucune preuve ne le voie. Une assertion pgTAP compare les **deux**
fonctions et exige leur **égalité dans les deux sens**, jamais leurs seuls cardinaux.

### `mail_sequences` et `mail_sequence_steps` — la séquence de relance (`CRM-063` sous-tranche 4a, migration 59)

Spécification : `docs/SPEC-modeles-emails.md` §11. **Livrées le 2026-08-25.** Une séquence est une
**cadence éditoriale nommée** : une suite ordonnée de paliers, chacun portant un modèle et un délai.

#### `mail_sequences`

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | clé primaire, `gen_random_uuid()` |
| `workspace_id` | `uuid` | FK `workspaces` `ON DELETE CASCADE` — la séquence appartient au **workspace**, comme le modèle (§11.2) |
| `name` | `text` | non nul, 1 à 120 caractères après `app.btrim_blancs` ; **unique par workspace** sur la forme normalisée (`mail_sequences_workspace_name_key`) |
| `created_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` — **trace, jamais un droit** : aucune politique ne la lit |
| `created_at`, `updated_at` | `timestamptz` | `updated_at` par `app.set_updated_at()` |

**Ce que la table NE porte PAS, et c'est décidé** (§11.2, §11.3) : aucune `description`, aucun
`is_active`, aucun `archived_at`, **aucune identité sortante** — quelle identité expédie est une
question d'armement, donc de 4b — et **aucun seuil de déclenchement**, « figée » ayant une seule
définition en base depuis `public.cards_figees()` (`CRM-062`). Cinq assertions `hasnt_column` de
`supabase/tests/0057_sequences_relance.test.sql` figent ces décisions.

Elle porte en outre `mail_sequences_id_workspace_key`, unique sur `(id, workspace_id)` : il rend le
couple **référençable** par la clé composite du palier et n'ajoute aucune règle, `id` étant déjà
unique seul. `mail_templates` a reçu le même index par la migration 59, pour la même raison.

#### `mail_sequence_steps`

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | clé primaire, `gen_random_uuid()` |
| `workspace_id` | `uuid` | FK `workspaces` `ON DELETE CASCADE`, **dénormalisée** pour que les politiques la lisent sans jointure |
| `sequence_id` | `uuid` | FK `mail_sequences` `ON DELETE CASCADE` — un palier n'a aucune existence hors de sa séquence |
| `position` | `integer` | non nulle, 1 à 50 ; **unique par séquence**, contrainte `DEFERRABLE INITIALLY IMMEDIATE` |
| `delai_jours` | `integer` | non nul, 1 à 365 — **jours depuis le palier PRÉCÉDENT**, le premier depuis l'armement (§11.4) |
| `template_id` | `uuid` | FK `mail_templates` **`ON DELETE NO ACTION`**, ajournable depuis la migration 85 (INC-268) — `RESTRICT` auparavant —, annoncée par le §2.2 quatre tranches avant d'être posée. **Non unique** : un même modèle sert plusieurs paliers |
| `created_at`, `updated_at` | `timestamptz` | `updated_at` par `app.set_updated_at()` |

**Deux clés étrangères COMPOSITES** interdisent en base la divergence de workspace — vers la
séquence et vers le modèle. Le refus est un `23503`, donc une clé étrangère, jamais une politique :
une colonne dénormalisée qui pourrait diverger silencieusement rendrait le cloisonnement faux là où
il compte.

**LA POSITION EST `DEFERRABLE`, ET UNE MESURE L'IMPOSE** (§11.6). Avec une contrainte unique simple,
**même l'échange atomique** `update … set position = 3 - position` rend `23505`, PostgreSQL
vérifiant l'index ligne à ligne. Différée à la fin de l'**instruction**, la vérification le laisse
passer. Elle reste `initially immediate` : hors réordonnancement, un doublon est refusé par
l'instruction qui le crée.

**Ce que la route ne sait pas faire** (§11.6 bis) : PostgREST ne pose que des valeurs
**littérales**, si bien qu'aucun `PATCH` n'exprime cet échange. Les deux détours qu'un client
tenterait sont fermés — position tampon hors bornes `23514`, doublon direct `23505`.

**`public.reordonner_paliers_sequence(uuid, uuid[])` — la RPC de 4c, migration 62.** Elle prend un
**ordre** — le tableau des identifiants de paliers — et repose les positions `1..n` **en une seule
instruction**. Elle est `security invoker` : la RLS de la migration 59 fait tout le tri, et un
appelant que la politique d'écriture ne consent pas obtient **`0`**, jamais une erreur (§7 de
`docs/SPEC-permissions-rls.md`). Trois refus, tous en `23514` : `paliers_requis` (tableau vide),
`paliers_dupliques`, `paliers_incomplets` — ce dernier couvrant aussi bien un ordre partiel qu'une
séquence que l'appelant ne lit pas, **délibérément**, pour ne pas révéler qu'une séquence existe.

**ELLE N'ÉMET AUCUN `set constraints`, et le §11.6 bis annonçait le contraire.** MESURÉ le
2026-08-26 : la contrainte étant `deferrable initially immediate`, une permutation **complète**
écrite en une instruction n'a jamais deux lignes en collision en fin d'instruction. Le §11.6 bis
raisonnait sur le cas d'un réordonnancement **partiel** et généralisait à tort ; le §13.2 dit ce que
la mesure a trouvé.

**RLS et privilèges** : le patron de `mail_templates` (§2.6), quatre politiques par table. Lecture
par tout membre du workspace ; insertion, modification et suppression par `admin` et
`business_developer`. `anon` conserve `select` et n'obtient rien, la RLS le filtrant.

### `mail_thread_snoozes` — le sommeil d'un FIL (`CRM-081`, migration 48)

Spécification : `docs/SPEC-cards.md` §16.14.

| Colonne | Type | Contraintes |
|---|---|---|
| `workspace_id` | `uuid` | FK `workspaces` `ON DELETE CASCADE` — avec `thread_key`, la **clé primaire** |
| `thread_key` | `text` | non nul, `CHECK (btrim(thread_key) <> '')` — la racine RFC 5322 du fil |
| `snoozed_until` | `timestamptz` | **non nulle** : une ligne sans échéance n'a pas de sens que son absence ne dise mieux |
| `snoozed_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` — écrit par la fonction, jamais offert au client |
| `created_at`, `updated_at` | `timestamptz` | `updated_at` par `app.set_updated_at()` |

**Un fil est en sommeil si sa ligne existe ET que `snoozed_until` est strictement postérieure à
`now()`** — le prédicat de `cards.snoozed_until`, transposé sans changement, et la sortie reste
**implicite** : aucun réveil n'est planifié. **Le réveil SUPPRIME la ligne** ; l'absence est la
représentation de « éveillé ».

**Il n'y a AUCUNE colonne de fil sur `mail_messages`**, et c'est un choix motivé (§16.14.2) : la
clé est rendue par `app.cle_fil(references_ids, rfc822_message_id)` — `immutable` —, et un index
d'expression `mail_messages_cle_fil_idx` sur `(workspace_id, app.cle_fil(…))` sert la garde. Une
colonne générée déplacerait la liste des colonnes de la table, que plusieurs preuves figent, sans
servir aucune règle de la tranche.

**Fermée en écriture PAR LE PRIVILÈGE** : `revoke all … from anon, authenticated`, puis `select`
seul à `authenticated`. Les deux RPC `security definer` `public.snooze_thread(uuid, text,
timestamptz)` et `public.wake_thread(uuid, text)` sont le seul chemin. L'unique politique,
`mail_thread_snoozes_lecture`, porte `app.fil_lisible(workspace_id, thread_key)` — **le même
prédicat que les deux gardes**, pour que la ligne visible et le fil visible ne divergent jamais.

---

## 8. Transverse

| Table | Contenu |
|---|---|
| `notifications` | **Livrée** par `CRM-064` tranche 2 (migration `0064`, `docs/SPEC-notifications.md` §13) — voir ci-dessous |
| `notification_preferences` | **Livrée** par `CRM-064` tranche 4 (migration `0067`, `docs/SPEC-notifications.md` §43 à §46) — voir ci-dessous. **Il n'y a qu'un canal**, et le §42.1 le mesure : ni email, ni digest n'existent (§13.1, « aucun canal sortant »). La ligne précédente en promettait trois ; elle est révisée plutôt que laissée à dériver |
| `audit_log` | **Livrée** par `CRM-072` T1 (migration `0115`, `docs/SPEC-audit.md` §3) — voir « Migration `0115` » |
| ~~`api_tokens`~~ | **Abandonnée** (décision 779, `CRM-073`) : le connecteur MCP est l'accès programmatique au CRM ; aucune table de jetons |
| `webhook_endpoints`, `webhook_deliveries` | Points de sortie signés et historique des remises — modèle spécifié par `docs/SPEC-webhooks.md` §4 (`CRM-073`, décision 784), migration à venir (T1) |
| `saved_views` | Filtres nommés, personnels ou partagés |

### `notifications`

**Livrée par `CRM-064` tranche 2** (migration `0064`, `docs/SPEC-notifications.md` §13 à §16).

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | clé primaire **technique** — une notification est un **message**, non un lien : c'est l'inverse de `card_comment_mentions` (§13.2) |
| `workspace_id` | `uuid` | non nul, **dérivé** de la mention par le trigger |
| `recipient_id` | `uuid` | non nul, `profiles (id)` en `CASCADE` |
| `type` | `text` | non nul, `check` **fermé** sur `'mention'` — la garde qui empêche d'écrire un type inventé (§13.3) |
| `subject_card_id` | `uuid` | **nullable**, clé composite `(subject_card_id, workspace_id)` vers `cards (id, workspace_id)`. Elle porte la politique de lecture (§13.5) |
| `payload` | `jsonb` | non nul. **De quoi désigner, jamais de quoi lire** : ni corps, ni titre, ni nom |
| `read_at` | `timestamptz` | nullable, **la seule colonne modifiable**, et sa date est posée par la base |
| `created_at` | `timestamptz` | non nul |

**Aucune colonne `updated_at`** : `read_at` est la seule mutation ouverte et porte sa propre date
(même écart assumé que `card_comments`, INC-025).

**Elle est PRODUITE, jamais écrite par un client.** Un trigger `AFTER INSERT` sur
`card_comment_mentions`, **`SECURITY DEFINER`** — et c'est mesuré, non choisi : en `SECURITY
INVOKER`, l'insertion est refusée par `42501` sous `authenticated`, et **la pose de la mention
échouerait avec elle**. Une **auto-mention ne produit rien**, la comparaison portant sur
`author_id` et jamais sur `auth.uid()`, nul sous la clé de service.

**Deux refus doubles** : ni privilège ni politique pour l'insertion, ni pour la suppression. La
mise à jour est bornée à `read_at` par un **privilège de colonne**.

**Aucune clé étrangère vers `card_comment_mentions`** : retirer une mention **n'efface pas** un
message déjà délivré (§14.4). La règle d'accès le rattrape autrement — la politique de lecture
**délègue** à `app.can_read_card(subject_card_id)`, si bien qu'une perte d'accès masque la
notification sans détruire aucune ligne, et que la règle d'accès n'a **toujours qu'une seule
écriture**.

**LA POLITIQUE DE LECTURE PORTE UNE TROISIÈME CONDITION DEPUIS LA MIGRATION `0067`** (tranche 4,
§45.2) : elle délègue aussi à `app.notification_consentie(recipient_id, type)`. C'est là que la
préférence agit, et nulle part ailleurs — liste, compteur et temps réel la subissent tous les trois
d'un coup, puisque tous les trois lisent cette table sous cette politique.

**PUBLIÉE AU TEMPS RÉEL depuis la migration `0065`** (`CRM-064` sous-tranche 3a,
`docs/SPEC-notifications.md` §25.1). Cette ligne écrivait « pas publiée : la tranche 3 la publiera
dans le même changement que l'écran qui l'écoute » ; la condition est remplie, et elle est
**révisée par livraison**. `realtime.apply_rls` évalue `notifications_lecture` pour chaque abonné :
un membre qui n'est pas le destinataire ne reçoit **rien**, et un destinataire dont le droit sur
l'affaire retombe cesse de recevoir. La table est donc, au flux comme à la lecture, une **surface
d'autorisation** — deuxième du produit après `card_comments`.

### `notification_preferences`

**Livrée par `CRM-064` tranche 4** (migration `0067`, `docs/SPEC-notifications.md` §43 à §46).

| Colonne | Type | Contraintes |
|---|---|---|
| `profile_id` | `uuid` | non nul, `profiles (id)` en `CASCADE` |
| `type` | `text` | non nul, `check` **fermé** sur `'mention'` — la même garde qu'au §13.3 |
| `in_app` | `boolean` | non nul, `default true` |
| `updated_at` | `timestamptz` | non nul, **posé par la base** (trigger `BEFORE`, décision 95) |

**Clé primaire `(profile_id, type)`, NATURELLE**, et c'est l'inverse de `notifications` : une
préférence n'a pas d'existence propre, elle **est** le fait qu'une personne a décidé quelque chose
au sujet d'un type (§43.2).

**UNE TABLE, ET NON UNE COLONNE DE `profiles`**, parce que `profiles_lecture_equipe` ouvre la ligne
entière à toute l'équipe — mesuré par la vraie route (§43.1). Une décision personnelle ne se publie
pas.

**L'ABSENCE DE LIGNE VAUT CONSENTEMENT** : le défaut est « je reçois », posé par le `coalesce`
explicite de `app.notification_consentie` et non par une ligne fabriquée (§43.4). Le seed n'en pose
donc aucune.

**FERMÉE EN ÉCRITURE PAR LE PRIVILÈGE ET PAR L'ABSENCE DE POLITIQUE** — le refus double du §15.3.
La RPC `public.definir_preference_notification(text, boolean)`, `security definer`, est le **seul**
chemin ; le destinataire n'y est pas un paramètre, si bien qu'écrire pour autrui est *impossible*
plutôt que refusé (§46.3). Même forme que `snooze_thread` / `wake_thread` au §7.

**LE FILTRAGE EST À LA LECTURE, jamais à la production** (§44) : la troisième condition de
`notifications_lecture` délègue à `app.notification_consentie`. Couper **masque** — liste, compteur
et temps réel d'un coup — sans détruire, et rétablir rend l'état d'avant. Conséquence mesurée et
figée : une notification masquée ne peut plus être marquée lue (§44.1).


### Objets privés d'ordonnancement

`CRM-017` ajoute `app.scheduler_heartbeat`, table `UNLOGGED` non exposée à l'API : une ligne
`scheduler`, un compteur d'exécutions et la date du dernier passage. La fonction privée
`app.scheduler_heartbeat_tick()` l'alimente et ramène le job nommé
`p2enjoy-scheduler-heartbeat` de sa cadence d'amorçage à sa cadence horaire. Le catalogue et
l'historique natifs restent dans le schéma `cron`. Aucun des rôles `anon`, `authenticated` ou
`service_role` n'a de privilège sur ces objets (`docs/SPEC-scheduler.md`).

### `app.applied_migrations` (ex-`app.migrations_appliquees`) — `CRM-096`, migration `0082` ; renommée par la `0214`

Le registre des migrations du `migrations-runner` (`docs/DAT.md` §3.2 bis, décision 616). Une ligne par
fichier de `supabase/migrations/` appliqué à la base.

| Colonne | Type | Contrainte |
|---|---|---|
| `file` (ex-`fichier`) | `text` | clé primaire ; `CHECK` sur la forme `^[0-9]{4}_[a-z0-9_]+\.sql$` — le nom seul, sans chemin |
| `fingerprint` (ex-`empreinte`) | `text` | `NOT NULL` ; `CHECK` sur `^[0-9a-f]{64}$` — SHA-256 du contenu du fichier, en hexadécimal |
| `mode` | `text` | `NOT NULL` ; `CHECK` sur `('application', 'adoption')` — appliqué sous le registre, ou rejoué avant qu'il existe puis inscrit |
| `registered_at` (ex-`inscrite_le`) | `timestamptz` | `NOT NULL`, défaut `now()` |

**Aucun rôle de l'API n'y accède** : RLS activée sans politique, et aucun privilège pour `anon`,
`authenticated` ni `service_role` ; le schéma `app` n'est pas exposé par PostgREST. Seul le rôle du
runner y écrit. Pas de `workspace_id` : la table décrit la base, pas un espace de travail. La migration
est idempotente (`create table if not exists`), comme toutes celles du dépôt.

**Renommée (`INC-286` lot 5, décisions 1087 et 1088).** La table est devenue `app.applied_migrations` — colonnes `file`, `fingerprint`, `mode` (inchangée : `application` ou `adoption`) et `registered_at`, contraintes `applied_migrations_{pkey,file_check,fingerprint_check,mode_check}` — par la migration `0214` (tranche 5b, `docs/SPEC-session-sso.md` §17.4), **dans la même transaction que les tables de session et d'admission** ; le runner de la tranche 5a l'a inscrite sous le nom nouveau. **Le runner ne connaît plus que ce nom** (tranche 5c, décision 1108) : une base qui porte encore l'ancien, seul, est **refusée** avant tout, jamais adoptée ; les deux noms ensemble laissent gouverner le nouveau (`docs/DAT.md` §3.2 bis).

---

## 9. Fonctions et RPC

| Fonction | Rôle | État |
|---|---|---|
| `app.workspace_role(ws)` | Rôle de l'appelant dans le workspace, `NULL` s'il n'en est pas membre. `SECURITY DEFINER`, `STABLE` | livrée (`CRM-010`) |
| `app.is_workspace_member(ws)` / `app.is_workspace_admin(ws)` | Résolution du rôle, `SECURITY DEFINER` pour éviter la récursion RLS | livrées (`CRM-010`) |
| `app.resolve_access(ws_role, track_access, channel_access)` | Algorithme « le plus spécifique gagne » de `docs/SPEC-permissions-rls.md` §2.2, appliqué à trois valeurs déjà lues. Rend `none`, `read` ou `write`. Fonction pure : `IMMUTABLE`, `SECURITY INVOKER` | livrée (`CRM-010`) |
| `app.can_read_track(track)` / `app.can_read_channel(ch)` / `app.can_write_channel(ch)` | Droit effectif après application des droits fins : lecture de la ligne par jointures **externes**, puis `app.resolve_access`, enveloppé dans `coalesce(…, false)`. `SECURITY DEFINER`, `search_path` vide — sans quoi la politique de `tracks` s'interrogerait elle-même et épuiserait la pile (`54001`, mesuré) | livrées (`CRM-012`) |
| `app.track_workspace(track)` / `app.channel_workspace(ch)` | Workspace propriétaire, `NULL` si l'objet n'existe pas. Support des politiques de `track_members` et `channel_members`, qui ne portent pas `workspace_id` (INC-011) | livrées (`CRM-012`) |
| `app.can_read_card(card)` | Droit effectif sur une card, dérivé de son channel | **livrée** par `CRM-040` — INC-013 close. Destinée aux tables **filles** : les politiques de `cards` jugent sur `channel_id` (décision 110) |
| `move_card(p_placement, to_step_id, comment)` — par rattachement depuis `CRM-111` T2.3.4 (migration `0114`, rend `public.card_placements` ; ligne corrigée par T2.3.4, T2.3.3 l'avait laissée) | **Garde centrale**, et **seul chemin** par lequel une card change d'étape : c'est la seule place du produit où le graphe du workflow est opposable. Rend `public.cards` — donc un **objet** JSON pour PostgREST, non un tableau —, remet `entered_step_at` à `now()` et recalcule `position` en fin de colonne d'arrivée. `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué nommément à `anon`**. Cinq refus : `card_not_found`, `forbidden`, `step_not_in_workflow`, `transition_not_allowed`, `comment_required` (docs/SPEC-workflow-engine.md §5.3) | **livrée** par `CRM-034` — **cinq vérifications sur six** : la n° 6, « champs requis renseignés », lit `card_field_values`, due par `CRM-036` (INC-047) |
| `copy_workflow_to_track(workflow_id, track_id, new_name)` | Copie tracée d'un workflow global vers un track : étapes, arêtes remappées par le nœud, lignage renseigné. `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué nommément à `anon`**. Quatre refus : `workflow_not_found`, `forbidden`, `workflow_not_global`, `track_not_found` (docs/SPEC-workflow-engine.md §4.3) | livrée (`CRM-032`) |
| `move_card_to_channel(p_placement, to_channel_id, to_step_id, discard_field_values)` — par rattachement depuis `CRM-111` T2.3.4 (migration `0117`, rend `public.card_placements`, neuvième refus `already_attached`) | Changement de channel — donc potentiellement de **workflow** — avec remappage **explicite** de l'étape : aucun remappage automatique par clé de nœud. Rend `public.cards`. `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué nommément à `anon`**. Le droit d'écriture est exigé sur les **deux** channels. Huit refus : `card_not_found`, `forbidden`, `channel_not_found`, `same_channel`, `step_mapping_required`, `step_not_in_workflow`, `field_values_would_be_lost` (`docs/SPEC-workflow-engine.md` §6.4). Le paramètre `step_mapping` annoncé à l'origine par ce §9 désignait une **fonction différente**, désormais nommée `change_channel_workflow` — décision 263, INC-046 et INC-073 | **livrée** par `CRM-045`, **inchangée** |
| `change_channel_workflow(channel_id, workflow_id, step_mapping, discard_field_values)` — remappe et rend les RATTACHEMENTS depuis `CRM-111` T2.3.7 (migration `0122`, `SETOF public.card_placements`, décision 738) | Un **channel entier** change de workflow, et l'étape de **toutes** ses cards est remappée en un appel. `step_mapping` est un tableau JSON exact `{from_step_id,to_step_id}` couvrant chaque étape occupée une fois ; plusieurs sources peuvent converger. Les réponses sont refusées par défaut et détruites seulement sur opt-in. Rend `SETOF public.cards` (`docs/SPEC-change-channel-workflow.md`) | **livrée** — `CRM-019`, migration 20, décisions 263, 295 et 306 |
| `app.scheduler_heartbeat_tick()` | Incrémente le heartbeat opérationnel puis ramène le job `pg_cron` à sa cadence nominale ; privée, sans argument, `search_path` vide, exécutable uniquement par le propriétaire PostgreSQL | **livrée** — `CRM-017`, `docs/SPEC-scheduler.md` |
| `queue_outbound_email(card_id, identity_id, to, subject, body_text, cc, in_reply_to_message_id)` | Seule porte de la file d'envoi. Six refus : `not_authenticated`, `forbidden` (droit d'**écriture** sur la card), `identity_not_available`, `card_not_available` (fermée **ou sans adresse**), `recipient_required`, `quota_exceeded`. `SECURITY DEFINER`, `search_path` vide | **livrée** — `CRM-058`, migration 30 |
| `reserver_envois(limite)` / `marquer_envoi_reussi(...)` / `marquer_envoi_echoue(...)` | Ce que le worker appelle. La réservation est faite par la BASE dans la même instruction que la lecture (`skip locked`) : deux workers n'enverraient pas deux fois le même message. Le succès produit **trois effets solidaires** — file marquée, message archivé en `outbound`, timeline écrite. Réservées à `service_role` | **livrées** — `CRM-058`, migration 30 |
| `app.envois_du_jour(identity_id)` | Envois de la journée UTC, **en vol compris** : compter les seuls `sent` laisserait mettre mille messages en file | **livrée** — `CRM-058`, migration 30 |
| `classify_message(message_id, card_id)` | Classement manuel d'un message, journalisé. **Révisée par `CRM-057`** : elle exige désormais **les deux** droits — voir le message **et** écrire dans la card. Le seul droit d'écriture aurait permis de classer chez soi un message qu'on n'a pas le droit de lire, puis de le lire (`docs/SPEC-mail-subsystem.md` §18.2) | **livrée** — `CRM-055`, migration 25 ; garde ajoutée par `CRM-057`, migration 28 |
| `app.peut_voir_message(message_id)` | Visibilité d'un message : sa card s'il est classé, sa **boîte** s'il ne l'est pas — propriétaire du compte ou administrateur du workspace. Support des politiques de `mail_messages`, `mail_attachments` et du bucket `mail-attachments`. `SECURITY DEFINER`, `search_path` vide | **livrée** — `CRM-057`, migration 28 |
| `app.workflow_composition_document(workflow_id)` | Document `jsonb` **canonique** de la composition d'un workflow — six clés, chaque collection triée par identifiant. Extrait de `app.workflow_composition_fingerprint`, qui devient son appelant : la forme canonique n'a désormais qu'une seule définition. `STABLE`, `search_path` vide | **livrée** — `CRM-078`, migration 39 |
| `publish_workflow_version(workflow_id, note)` | Fige une **photographie immuable** de la composition d'un workflow : numéro suivant dans la portée du workflow, document, empreinte, auteur. Sérialise sur la ligne du workflow (`for update`) avant de lire le numéro. Cinq refus : appelant non authentifié (`42501`), `workflow introuvable`, `publication reservee aux administrateurs` (`42501`), `workflow archive`, `composition inchangee`. `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué nommément à `anon`** (`docs/SPEC-workflow-engine.md` §7 ter.5) | **livrée** — `CRM-078`, migration 39 |
| `app.composition_collection_diff(base, target, identity_keys)` | Différence entre deux tableaux d'objets `jsonb` appariés par une identité donnée : `added`, `removed`, `modified` avec le détail attribut par attribut. Ne connaît rien aux workflows — un seul algorithme, appelé six fois. `IMMUTABLE`, `search_path` vide | **livrée** — `CRM-078`, migration 40 |
| `compare_workflow_versions(base_version_id, target_version_id)` | Compare deux versions d'un **même** workflow et rend `base`, `target`, `identical`, `summary` et `changes` sur les six collections. **Aucune correspondance n'est devinée** : l'identité est faite d'identifiants réels et d'eux seuls. `STABLE`, **`SECURITY INVOKER`** — la politique de lecture de `workflow_versions` est déjà la règle d'autorisation exacte. Quatre refus : appelant non authentifié (`42501`), `version introuvable` pour la base comme pour la cible, `versions de workflows differents`. `EXECUTE` **révoqué nommément à `anon`** (`docs/SPEC-workflow-engine.md` §7 ter.11) | **livrée** — `CRM-078`, migration 40 |
| `compare_workflow_with_source(workflow_id)` | Dit en quoi une **copie** s'écarte de sa source vivante, et rend `workflow`, `source`, `identical`, `summary` et `changes` sur cinq collections. L'appariement se fait sur les **clés naturelles du remappage** (`node_id`, le couple de nœuds, `key`) : la copie ne partage aucun identifiant de composition avec sa source, mesuré. `STABLE`, **`SECURITY INVOKER`** — la politique de lecture de `workflows` est déjà la règle d'autorisation exacte. Quatre refus : appelant non authentifié (`42501`), `workflow introuvable`, `workflow non derive`, `source introuvable`. `EXECUTE` **révoqué nommément à `anon`** (`docs/SPEC-workflow-engine.md` §4 ter) | **livrée** — `CRM-032`, migration 43 |
| `snooze_card(card_id, until)` / `wake_card(card_id)` | Seuls chemins par lesquels `cards.snoozed_until` prend et perd sa valeur. Rendent `public.cards`. `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué nommément à `anon`**. Refus de `snooze_card`, dans l'ordre : `card_not_found` (inexistante, archivée, en corbeille ou channel illisible), `forbidden` (`42501`), `snooze_date_required`, `snooze_date_in_past`. `wake_card` n'a aucun refus propre et est **idempotente** (`docs/SPEC-cards.md` §16) | **livrées** — `CRM-081`, migration 44 |
| `plan_card_remapping(target_version_id, step_overrides, card_limit)` | Avant de restaurer une version, dit **card par card où elle atterrit** : `unchanged` quand l'étape existe des deux côtés, `remapped` quand l'appelant a donné une instruction, `unresolved` sinon — **aucune destination n'est devinée**. Rend `version`, `ready`, `summary`, `steps.removed`/`restored` et une liste d'affaires **bornée dont la troncature est annoncée**. Couvre les cards archivées et en corbeille, qui portent une clé étrangère opposable. Huit refus : appelant non authentifié (`42501`), `version introuvable`, `plan reserve aux administrateurs` (`42501`), `limite invalide`, `remappage invalide`, `remappage ambigu`, `origine de remappage inconnue`, `cible de remappage absente de la version`. `STABLE`, **`SECURITY INVOKER`** — exhaustif parce que réservé aux administrateurs, qu'un droit fin ne restreint jamais (règle 2 de `app.resolve_access`). `EXECUTE` **révoqué nommément à `anon`** (`docs/SPEC-workflow-engine.md` §7 ter.12) | **livrée** — `CRM-078`, migration 41 |
| `restore_workflow_version(target_version_id, step_overrides, expected_live_fingerprint)` | Rend la composition vivante d'un workflow égale à celle qu'une version a photographiée, **en une transaction ou pas du tout**. Rejoue `plan_card_remapping` dans sa propre transaction — un plan pré-calculé n'est jamais accepté — et exige `ready`. Publie d'abord la composition vivante comme **point de retour** par la vraie RPC `publish_workflow_version`, sauf lorsque la dernière version joue déjà ce rôle : le **retour arrière** est alors la restauration de ce point, donc le même code. Restaure `steps`, `transitions`, `fields`, `rules` et `required_fields` ; **jamais la clé `workflow`** — nom, portée, track, défaut et archivage sont l'identité et le placement, non la composition. **Un champ surnuméraire est ARCHIVÉ, jamais supprimé** : `form_fields` ne porte aucune politique `delete` et `card_field_values` porte les saisies. Rend les compteurs par collection, `rollback_version`, `fingerprint_after` et `matches_version`. Huit refus : appelant non authentifié (`42501`), `version introuvable`, `restauration reservee aux administrateurs` (`42501`), `workflow archive`, `structure modifiee depuis le plan` (`409`), les refus du plan **remontés tels quels**, `plan non applicable`, `noeud de catalogue introuvable`. `VOLATILE`, **`SECURITY DEFINER`** — MESURÉ : `authenticated` ne détient l'`UPDATE` sur `cards` que sur douze colonnes, dont `current_step_id` ne fait pas partie, comme pour `move_card` et `change_channel_workflow` ; la vérification d'appartenance au workspace est donc écrite à la main. `EXECUTE` **révoqué nommément à `anon`** (`docs/SPEC-workflow-engine.md` §7 ter.13) | **livrée** — `CRM-078`, migration 42 |
| `creer_workflow_de_depart(p_workspace)` | Pose, en une transaction, le **workflow de départ** d'un espace sans workflow : le cycle commercial du seed — sept nœuds **réutilisés** quand leur clé vit déjà, **créés** sinon, un workflow `global` « Cycle commercial » (défaut de l'espace s'il n'en porte aucun, fût-il archivé), sept étapes dont Prospection initiale, onze transitions dont « Marquer perdu » à commentaire exigé. Rend l'identifiant du workflow. **`SECURITY INVOKER`**, `search_path` vide : la RLS des tables écrites, réservée aux administrateurs, fait foi. Quatre refus : non authentifié (`42501`), `reserve aux administrateurs` (`42501`), `workflow existant`, `noeud archive : <clé>`. `EXECUTE` à `authenticated`, **révoqué nommément à `anon`** (`docs/SPEC-workflow-engine.md` §7 quater) | **livrée** — `CRM-094`, migration 80 |
| `creer_affaire(p_channel, p_titre)` | Crée une **affaire** dans un channel vivant, avec le **titre seul**, à l'**étape initiale** du workflow de son channel — la règle d'entrée du manuel (§5 bis.2), que rien ne tenait côté base. Lit le channel **sous la RLS** de l'appelant, puis insère une seule ligne dans `cards` : espace, channel, workflow du channel, étape initiale, titre ramené par `btrim`, `created_by` = l'appelant ; position, adresse et événement « créée » viennent des triggers existants. Rend l'identifiant de l'affaire. **`SECURITY INVOKER`**, `search_path` vide : `cards_insertion` (`app.can_write_channel`) fait foi — une lectrice est refusée en `42501`. Refus nommés : non authentifié (`42501`), `channel introuvable` (`P0002` — illisible et inexistant se confondent), `channel ferme` (`P0001`, archivé ou en corbeille), `aucune etape initiale` (`P0001`), titre blanc (`23514`, contrainte existante). `EXECUTE` à `authenticated`, **révoqué nommément à `public` et `anon`** (`docs/SPEC-cards.md` §18.2) | **livrée** — `CRM-095`, migration 81 ; en attente de production (`docs/PROD_MIGRATIONS.md` §2.8, §3) |

Toutes les fonctions `SECURITY DEFINER` fixent `search_path` explicitement et sont accordées au
seul rôle qui doit les appeler.

**Un `revoke … from public` ne suffit pas dans le schéma `public`.** MESURÉ pendant `CRM-032`
(docs/JOURNAL.md, décision 80) : l'image livre des `ALTER DEFAULT PRIVILEGES` qui accordent
**nommément** à `anon`, `authenticated` et `service_role` l'exécution de toute fonction nouvelle du
schéma `public`, et **tous** les droits de toute table ou vue nouvelle. Tout objet créé dans
`public` doit donc être fermé en nommant les rôles, avant d'être rouvert au strict nécessaire. Les
fonctions du schéma `app` ne sont pas concernées : ce schéma n'a aucun privilège par défaut, et
l'API ne l'expose pas.

### 9.1 Vues exposées

| Vue | Rôle | État |
|---|---|---|
| `public.workflow_derivations` | Une ligne par workflow dérivé : son origine, la date de la copie, le dernier `updated_at` disponible de la source et de sa composition horodatée — catalogue de nœuds utilisé compris —, et le booléen exact de divergence par empreinte. `security_invoker = true`, lecture seule (docs/SPEC-workflow-engine.md §4.6) | livrée (`CRM-032`), révisée par `CRM-018` |

Une vue exposée à l'API est toujours `security_invoker = true` : sans ce réglage, elle lirait ses
tables avec les droits de son propriétaire et deviendrait une porte dérobée sur des tables
protégées par RLS.

---

## 9 bis. Objectifs et coûts

Écrit avant tout code, 2026-08-19 — `docs/SPEC-goals.md` et `docs/SPEC-costs.md`, décisions 431 et
432. Toutes ces tables portent `id uuid`, `created_at` et `updated_at`, conformément aux conventions
du §2, et sont en refus par défaut (`enable row level security`, aucune politique implicite).

### 9 bis.1 `goal_boards` — tableau d'objectifs

| Colonne | Type | Règle |
|---|---|---|
| `workspace_id` | `uuid` | non nul, `on delete cascade` |
| `name` | `text` | non vide ; unique par workspace sur la forme normalisée, **archivés compris** — index TOTAL, sans clause `where` (décision 542, `docs/SPEC-goals.md` §2.1 bis) |
| `description` | `text` | |
| `position` | `numeric` | non nul, attribuée par trigger si omise — convention `tracks` |
| `archived_at` | `timestamptz` | l'archivage tient lieu de suppression |
| `created_by` | `uuid` | `profiles`, `on delete set null` |

### 9 bis.2 `goal_blocks` — bloc

| Colonne | Type | Règle |
|---|---|---|
| `board_id` | `uuid` | non nul, `on delete cascade` |
| `title` | `text` | non vide |
| `body` | `text` | |
| `fill_percent` | `smallint` | non nul, défaut `0`, `CHECK (0 <= x <= 100)` — **saisi, jamais calculé** |
| `channel_id` | `uuid` | **nullable**, `on delete set null` — le lien survit à la destination |
| `pos_x`, `pos_y` | `numeric` | non nuls |
| `width`, `height` | `numeric` | non nuls, `CHECK (> 0)` |
| `color` | `text` | `CHECK (in ('brand','success','accent','danger','neutral'))` — nom de jeton, jamais un hexadécimal |
| `created_by` | `uuid` | `profiles`, `on delete set null` — **trace, jamais un droit** |

### 9 bis.3 `goal_links` — flèche

| Colonne | Type | Règle |
|---|---|---|
| `board_id` | `uuid` | non nul, `on delete cascade` — **redondance délibérée**, `SPEC-goals` §2.4 |
| `source_block_id`, `target_block_id` | `uuid` | non nuls, `on delete cascade` |
| `direction` | `text` | `CHECK (in ('forward','backward','both'))` — `->`, `<-`, `<->` |
| `label` | `text` | |

`CHECK (source_block_id <> target_block_id)`. Unique sur `(source_block_id, target_block_id)`.
Trigger : les deux blocs appartiennent à `board_id`. **Aucun refus de cycle** — un objectif qui en
nourrit un autre en retour est une intention légitime.

### 9 bis.4 `budgets`

| Colonne | Type | Règle |
|---|---|---|
| `track_id` | `uuid` | non nul, `on delete cascade` |
| `name` | `text` | non vide ; unique par track **parmi les budgets non clôturés** (index partiel `where closed_at is null`) — l'écart avec §9 bis.1 est VOULU et motivé par la décision 542 |
| `currency` | `text` | non nul, défaut `'EUR'`, `CHECK (~ '^[A-Z]{3}$')` — convention `cards.currency` |
| `planned_amount` | `numeric(14,2)` | facultatif ; **aucune contrainte de signe**, comme `cards.amount` |
| `is_recurrent` | `boolean` | non nul, défaut faux |
| `closed_at` | `timestamptz` | nul tant que le budget est ouvert |
| `position` | `numeric` | non nul, attribuée par trigger si omise |
| `stale_after_days` | `integer` | facultatif, sans défaut ; `CHECK (is null or > 0)` — contrainte `budgets_stale_check`, même forme que `workflow_steps_stale_check` (migration 72) |

**`stale_after_days` est le seuil d'ancienneté des LIGNES DE COÛT du budget** (`SPEC-costs`
§2.1 bis, arbitrage d'INC-183). Il se résout **en un seul temps** : le sien, ou rien. Aucun repli
sur l'occurrence, le track ou le workspace — contrairement au seuil d'une card, qui replie sur
`workflow_nodes_catalog.default_stale_after_days` (§7) parce qu'une étape est la copie d'un nœud du
catalogue. Un budget n'est la copie de rien, et *un seuil absent ne devient jamais un seuil par
défaut* (`SPEC-relances` §2.2).

### 9 bis.5 `budget_occurrences`

| Colonne | Type | Règle |
|---|---|---|
| `budget_id` | `uuid` | non nul, `on delete cascade` |
| `label` | `text` | non vide, unique par budget |
| `period_start`, `period_end` | `date` | facultatives, **purement descriptives** — elles ne contraignent aucune ligne |
| `planned_amount` | `numeric(14,2)` | facultatif |
| `closed_at` | `timestamptz` | se clôture indépendamment de son budget |

Trigger : une occurrence n'existe que sur un budget `is_recurrent`. **Aucune génération
automatique**, jamais — `SPEC-costs` §2.2.

### 9 bis.6 `card_costs` — lignes de coût d'une affaire

| Colonne | Type | Règle |
|---|---|---|
| `card_id` | `uuid` | non nul, `on delete cascade` |
| `budget_id` | `uuid` | non nul, `on delete no action`, ajournable (INC-268 ; `restrict` auparavant) — un budget ne se supprime pas, il se clôture |
| `occurrence_id` | `uuid` | **nul si le budget n'est pas récurrent, non nul s'il l'est** — trigger ; `on delete no action`, ajournable (INC-268) |
| `label` | `text` | non vide |
| `estimated_cost` | `numeric(14,2)` | **non nul** |
| `actual_cost` | `numeric(14,2)` | **nullable — nul n'est pas zéro** |
| `created_by` | `uuid` | `profiles`, `on delete set null` |

**Aucune colonne `currency`** : la devise est celle du budget. La porter ici permettrait
d'additionner deux devises dans un même total. **Aucune unicité** sur `(card_id, budget_id)` ni sur
`(card_id, label)` : une affaire porte autant de lignes qu'elle a de natures de dépense — publicité,
production —, et deux achats de même nature restent deux lignes.

Triggers : refus d'insertion sur un budget ou une occurrence **clôturés** ; l'occurrence appartient
au budget cité.

**`occurrence_id` est `on delete restrict`, et c'est le seul choix cohérent avec le trigger**
(`CRM-085`, migration 51). Une occurrence détruite sous ses lignes laisserait `occurrence_id` nul
sur un budget récurrent, c'est-à-dire l'invariant ci-dessus **faux sans qu'aucune ligne interdite
n'ait jamais été écrite** — la même brèche que la décision 471 a fermée entre `budgets` et
`budget_occurrences`.

**Et l'invariant se tient aussi depuis `budgets`.** Rendre récurrent un budget simple qui porte
déjà des lignes les laisserait sans occurrence sur un budget désormais récurrent : un second
trigger sur `budgets` le refuse tant que des lignes y sont rattachées (`app.budgets_verifier_
recurrence_lignes`), pendant exact de `app.budgets_verifier_recurrence` (`CRM-084`), qui garde le
sens inverse.

**La clôture n'interdit que le RATTACHEMENT, jamais la saisie du réel** (`SPEC-costs` §2.3) : le
trigger refuse l'insertion et le changement de `budget_id` ou d'`occurrence_id` — des deux côtés,
celui qu'on quitte comme celui qu'on rejoint —, et ne s'oppose ni à `actual_cost` ni au `label`.

### 9 bis.7 Politiques

| Table | Lecture | Écriture |
|---|---|---|
| `goal_boards` | membre du workspace | **membre du workspace** — `SPEC-goals` §4.2 |
| `goal_blocks` | lecture du tableau **et**, si `channel_id` non nul, `app.can_read_channel` | membre ; `app.can_write_channel` **exigé pour poser un lien** |
| `goal_links` | lecture du tableau | écriture sur les deux blocs reliés |
| `budgets` | `app.can_read_track(track_id)` | `admin` du workspace |
| `budget_occurrences` | lecture du budget | `admin` du workspace |
| `card_costs` | `app.can_read_card(card_id)` **et** lecture du budget | `app.can_write_card(card_id)`, budget lisible et **ouvert** — **sauf la mise à jour**, qui n'exige pas le budget ouvert (§2.3 : le réel se saisit après la clôture) |

**La double condition de lecture de `card_costs` n'est pas redondante** : card et budget peuvent
relever de deux tracks dont l'appelant ne lit que l'un.

### 9 bis.8 `public.reel_saisissable(card_costs)` — colonne calculée, migration 52

Ajoutée le 2026-08-20 par `CRM-086` tranche 6 (`docs/SPEC-costs.md` §4.8.1).

| | |
|---|---|
| Signature | `public.reel_saisissable(ligne public.card_costs) returns boolean` |
| Corps | `select app.can_write_card(ligne.card_id)` |
| Volatilité | `stable`, **`security invoker`** — jamais `definer` |
| Privilèges | `execute` à `anon`, `authenticated`, `service_role` |

**Ce n'est pas une table, c'est une colonne CALCULÉE au sens de PostgREST** : une fonction dont
l'unique argument est le type composite de la table est exposée comme une colonne de plus, et se
demande dans le même `select` — donc **sans aucun aller-retour supplémentaire**.

**Elle existe pour que l'INTERFACE n'ait pas à rejouer une règle d'autorisation.** L'onglet
« À saisir » du §4.8 doit rendre une ligne lisible mais non écrivable **en lecture seule avec son
motif**, ce qui exige de connaître le droit **avant** de rendre le champ — le seul endroit du produit
où c'est le cas, tous les autres écrans envoyant et traduisant le refus. Déduire ce droit d'un rôle
de workspace serait faux, les droits fins de `docs/SPEC-permissions-rls.md` §3.7 ouvrant l'écriture
par channel, et le calculer dans l'écran serait la règle d'autorisation d'interface que
`CLAUDE.md` §10 interdit.

**Elle n'ouvre rien.** `app.can_write_card` est déjà exécutable par `anon` et `authenticated`
(migration 13), et elle ne rend qu'un booléen sur une ligne que la RLS a **déjà** consentie : une
ligne que l'appelant ne lit pas n'est pas rendue, et sa colonne calculée ne l'est donc pas non plus.
`security invoker` est **obligatoire** — en `definer`, elle répondrait pour le propriétaire de la
fonction et rendrait `true` à tout le monde.

### 9 bis.8 bis `public.ecriture_permise(goal_boards)` — colonne calculée, migration 71

Ajoutée le 2026-08-28 par `CRM-083` tranche 3 (`docs/SPEC-goals.md` §5.7).

| | |
|---|---|
| Signature | `public.ecriture_permise(tableau public.goal_boards) returns boolean` |
| Corps | `select app.can_write_goal_board(tableau.id)` |
| Volatilité | `stable`, **`security invoker`** — jamais `definer` |
| Privilèges | `execute` à `anon`, `authenticated`, `service_role` |

**Même mécanisme que le §9 bis.8, et pour la même raison**, transposé au canevas d'objectifs : le
§5.4 de `docs/SPEC-goals.md` demande un état de lecture seule, donc de connaître la capacité
**avant** de rendre les commandes. Le déclencheur de cet état était rédigé comme un RÔLE — ce que
`docs/DESIGN_SYSTEM.md` interdit neuf fois —, et c'est la contradiction qu'INC-170 portait depuis le
2026-08-19 ; la colonne la ferme en faisant dire à la base ce que l'écran déduisait.

**Elle n'ouvre rien, et elle ne referme rien.** `app.can_write_goal_board` est exécutable par `anon`
et `authenticated` depuis la migration 49, et la colonne n'est rendue que sur un tableau que la RLS
a **déjà** consenti. `security invoker` est **obligatoire** : en `definer`, elle rendrait `true` à
tout appelant, lectrice comprise, et l'état de lecture seule ne paraîtrait jamais.

**Sa vérité n'est pas la vérité de tous les gestes**, et c'est mesuré (`docs/SPEC-goals.md` §5.7.2,
mesure D) : poser un lien exige en outre `app.can_write_channel` sur la destination. La colonne est
donc une condition **suffisante** de refus, jamais **nécessaire** — l'écran continue d'envoyer et de
traduire quand elle vaut `true`.

### 9 bis.8 ter `public.ecriture_permise(channels)` et `public.ecriture_permise(cards)` — colonnes calculées, migration 91

Ajoutées le 2026-10-21 par `CRM-093` tranche T1 (`docs/SPEC-droits-interface.md` §2.1, décision 628).

| | `channels` | `cards` |
|---|---|---|
| Signature | `public.ecriture_permise(ch public.channels) returns boolean` | `public.ecriture_permise(c public.cards) returns boolean` |
| Corps | `select app.can_write_channel(ch.id)` | `select app.can_write_channel(c.channel_id)` |
| Volatilité | `stable`, **`security invoker`** | idem |
| Privilèges | `execute` à `anon`, `authenticated`, `service_role` | idem |

**Le même mécanisme que le §9 bis.8 bis, étendu aux affaires** : l'interface doit savoir, avant de rendre ses commandes,
si l'appelant peut écrire sur un channel — rôle ET droits fins, « le plus spécifique gagne » (`docs/SPEC-permissions-rls.md`
§3.3 bis). Toutes les politiques d'écriture de la famille « affaire » s'y ramènent (`app.can_write_card` est défini par
le channel de la card). Les colonnes **n'ouvrent ni ne referment rien** : elles ne sont rendues que sur des lignes que la
RLS a déjà consenties, et sont une condition **suffisante** de refus, jamais nécessaire — une ligne de coût exige en
outre un budget lisible et ouvert. En SQL brut, la colonne se lit en notation qualifiée (`c.ecriture_permise`) ;
PostgREST la résout dans `select=`. Preuves : `supabase/tests/0086_droits_interface.test.sql` (matrice des trois
profils du seed et de leurs droits fins), `e2e/api/droits-interface.spec.ts`.

**Les deux capacités de l'espace — migration 92**, au même patron : `public.administration_permise(w public.workspaces)`
rend `app.is_workspace_admin(w.id)` — la règle des politiques d'écriture de la structure — et
`public.edition_permise(w public.workspaces)` rend `coalesce(app.workspace_role(w.id) in ('admin', 'business_developer'),
false)` — le prédicat, recopié à l'identique, des politiques des contacts, organisations, objectifs, modèles et
séquences. `stable`, `security invoker`, `execute` à `anon`, `authenticated`, `service_role`. Elles existent pour que
l'interface éteigne une commande sur une capacité que la BASE rend, jamais sur un rôle qu'elle lirait
(`docs/DESIGN_SYSTEM.md` §5.29 ter, décision 628 et sa précision).

### 9 bis.8 quater `public.acces_effectif_membre(p_ws, p_user)` — l'accès d'un membre, lu par l'administrateur, migration 96

`CRM-070` T1 (`docs/SPEC-membres.md` §3.3, §5 point 1 ; décision 635). Une fonction de **lecture**, aucune table ni
politique touchée. Pour chaque track et chaque channel **vivants** (hors corbeille) de l'espace `p_ws`, elle rend :
`objet` (`track` ou `channel`), `id`, `track_id`, `nom`, `archive`, `acces_pose` (la ligne de `track_members` ou de
`channel_members` de `p_user`, NULL si rien n'est posé : hérité), `acces_effectif` (`none`, `read` ou `write`) et, pour
un track, `lisible_par_un_channel`. L'accès effectif vient des fonctions mêmes de la RLS — `app.resolve_access` sur
`app.workspace_role_pour` pour un track, `app.resolve_channel_access_pour` pour un channel — et la lisibilité d'un track
reprend l'élargissement de la migration 34. **Réservée à l'administrateur de l'espace** : `SECURITY DEFINER` (elle lit
pour une autre personne), `search_path` vide, garde `app.is_workspace_admin(p_ws)` en premier, refus `42501`
`reserve_aux_administrateurs` ; `execute` révoqué à `public` et à `anon`, accordé à `authenticated`. Prouvée par
`supabase/tests/0088_acces_effectif_membre.test.sql` (22) et `e2e/api/membres.spec.ts` (4, jetons réels).

### 9 bis.8 quinquies `public.create_invitation(p_ws, p_email, p_role)` — inscrire ou remplacer une attente, migration 97

`CRM-070` T3 (`docs/SPEC-membres.md` §3.2, §5 point 3). `workspace_invitations` n'a pas de politique UPDATE et sa clé est
`(workspace_id, email)` : changer le rôle d'une attente, c'est la retirer puis la réinscrire. La fonction tient les deux
écritures dans **une transaction**, pour qu'un échec entre les deux ne perde jamais l'attente. **`SECURITY INVOKER`** :
elle n'élève aucun droit, la suppression et l'insertion passent par les politiques `workspace_invitations_*_admin`, et
`invited_by` reste posé par sa valeur par défaut, `auth.uid()`, que la politique d'insertion exige. La garde
`app.is_workspace_admin(p_ws)` en tête rend un refus **nommé** — `42501` `reserve_aux_administrateurs` — au lieu de
l'erreur d'une politique. L'adresse est normalisée (minuscules, sans espaces autour) ; un rôle hors des trois rend
`22023` `role_invalide`, une adresse que la contrainte refuse `22023` `adresse_invalide`. Elle **rend le rôle
remplacé**, `NULL` pour une inscription neuve. `search_path` vide ; `execute` à `authenticated` seul. Retirer une attente
reste une suppression directe sous la politique. Prouvée par `supabase/tests/0089_inscrire_attente.test.sql` (18, trois
mutations tuées) et `e2e/api/membres.spec.ts` (3 scénarios, jetons réels).

### 9 bis.8 sexies `public.admission_refusals` et `public.log_admission_refusal(p_email, p_reason)` — les refus d'admission d'une adresse attendue, migration 98

`CRM-109` T1 (`docs/SPEC-refus-admission.md` §2, §3 ; décisions 640 et 644). **Une trace par attente** : clé
`(workspace_id, email)`, **clé étrangère vers `workspace_invitations (workspace_id, email)`, `on delete cascade`** — la
trace part avec l'attente, consommée à l'admission, retirée, ou remplacée par `create_invitation`. Colonnes : `refusal_reason`
(`address_unverified`, `awaiting_verification`, `awaiting_administrator`, contrainte fermée), `first_refused_at`,
`last_refused_at` (`≥ first_refused_at`), `refusal_count` (`≥ 1`). **Aucun `sub`, nom, adresse IP ni agent utilisateur.** RLS : une
seule politique, `SELECT` à `app.is_workspace_admin(workspace_id)` et `last_refused_at` dans les 90 derniers jours ; aucune
écriture cliente (`insert`, `update`, `delete` révoqués à `anon` et `authenticated`). **Écriture** :
`log_admission_refusal`, `SECURITY DEFINER`, `search_path` vide, exécutable par **`service_role` seul** ; elle
normalise l'adresse, refuse un autre motif (`22023` `motif_invalide`), et pose ou met à jour la trace de chaque attente
de l'adresse — **sans attente, elle n'écrit rien** (minimisation, `docs/SPEC-session-sso.md` §6.1). **Purge** :
`app.purge_admission_refusals()` supprime les traces de plus de 90 jours, chaque jour à 3 h 53 (`pg_cron`,
`p2enjoy-purge-refus-admission`). **Lecture par la plateforme** (migration 99, `CRM-109` T3) : `plateforme_attentes`
rend avec chaque attente `refus_motif`, `refus_premier`, `refus_dernier` et `refus_nombre`, `NULL` sans trace ou
au-delà de 90 jours ; l'écran d'un administrateur d'espace lit la même trace par l'embarquement
`admission_refusals(…)` de `workspace_invitations`, sous la politique de la table. Prouvée par
`supabase/tests/0090_refus_admission.test.sql` (29).

### 9 bis.9 `public.cards_figees()` — les affaires figées de l'appelant, migration 53

Ajoutée le 2026-08-24 par `CRM-062` tranche 1 (`docs/SPEC-relances.md` §2 et §3).

| | |
|---|---|
| Signature | `public.cards_figees() returns table (card_id, workspace_id, channel_id, title, owner_id, step_id, entered_step_at, seuil_jours, jours_dans_etape, retard_jours)` |
| Volatilité | `stable`, `set search_path to ''`, **`security invoker`** — jamais `definer` |
| Privilèges | `execute` à `authenticated` et `service_role` ; **`anon` révoqué nommément** |
| Ordre | `retard_jours desc, title asc` |

**Une card figée** est une affaire restée dans son étape au-delà du seuil de relance de cette étape :

```
seuil_effectif   = coalesce(workflow_steps.stale_after_days,
                            workflow_nodes_catalog.default_stale_after_days)
jours_dans_etape = floor((now() - cards.entered_step_at) en jours)
figee            = seuil_effectif is not null and jours_dans_etape >= seuil_effectif
```

C'est, au caractère près, la règle que `webapp/src/lib/board.ts` applique depuis `CRM-041` pour la
pastille d'ancienneté du §7.4 de `docs/SPEC-workflow-engine.md`. La fonction ne la **duplique** pas :
elle la **descend** là où l'ordonnanceur et l'API peuvent la lire, l'écran du board restant seul à
la calculer sur une carte déjà téléchargée.

**Trois exclusions, et aucune quatrième** : archivée, en corbeille, en sommeil — cette dernière au
prédicat exact d'`estEnSommeil` (`snoozed_until` non nul **et strictement** postérieur à `now()`).
Les nœuds terminaux ne sont **pas** nommés par la règle : ils ne portent aucun seuil, et une seconde
définition de « terminal » serait une définition de trop (`docs/SPEC-relances.md` §2.3).

**`security invoker` est obligatoire** : en `definer`, la fonction rendrait à chacun les affaires
figées de tout le monde, droits fins de `CRM-012` compris. Elle n'ajoute aucune règle d'accès et
hérite d'`app.can_read_card` ; le refus est **zéro ligne**, jamais une erreur.

**`anon` doit être révoqué NOMMÉMENT**, et c'est mesuré : `pg_default_acl` porte
`alter default privileges … on functions to anon`, si bien qu'une fonction neuve de `public` naît
avec `anon=X` et qu'un `revoke … from public` seul ne lui retire rien.

### 9 bis.9 bis `public.mentionnables(card_id)` — qui un commentaire peut mentionner, migration 66

Ajoutée le 2026-08-26 par `CRM-064` sous-tranche 3b (`docs/SPEC-notifications.md` §34).

| | |
|---|---|
| Signature | `public.mentionnables(card_id uuid) returns table (profile_id, full_name, avatar_url)` |
| Volatilité | `stable`, `set search_path to ''`, **`security invoker`** — jamais `definer` |
| Privilèges | `execute` à `authenticated` et `service_role` ; **`anon` révoqué nommément** |
| Ordre | `full_name collate "fr-FR-x-icu"` |

Elle rend les membres du workspace de l'affaire pour lesquels `app.can_read_card_pour(card, profil)`
est vrai — c'est-à-dire la règle d'éligibilité du §5.1 de `docs/SPEC-notifications.md` —, **l'appelant
excepté**.

**Elle ne duplique aucune règle** : elle appelle la chaîne qu'a généralisée la migration `0063`, et
c'est sa raison d'être. Le sélecteur du composeur avait besoin de la liste des personnes éligibles ;
la calculer dans l'écran aurait été une **seconde écriture de la règle d'accès**, en TypeScript cette
fois (`docs/SPEC-notifications.md` §34.1).

**`security invoker` est obligatoire** : en `definer`, elle rendrait les membres d'un workspace que
l'appelant n'atteint pas, sur une affaire qui ne lui est pas ouverte. La lecture de `public.cards`
applique la RLS de l'appelant, si bien qu'une affaire fermée — ou inexistante — rend **zéro ligne**,
jamais une erreur.

**L'appelant est retiré de sa propre liste** parce qu'une auto-mention est acceptée par le trigger de
la migration `0063` mais **ne produit aucune notification** (§14.3) : l'offrir serait offrir un geste
sans effet. **Sous la clé de service, `auth.uid()` est nul et personne n'est retiré** — limite nommée
plutôt que masquée, et rendue explicite par le `coalesce` sur l'UUID nul, sans lequel la comparaison
vaudrait `NULL` et la fonction rendrait zéro ligne au service.

### 9 bis.9 ter `public.recherche_globale(p_terme, p_limite)` — la recherche transverse, migration 68

Ajoutée le 2026-08-27 par `CRM-065` tranche 1 (`docs/SPEC-recherche.md` §6).

| | |
|---|---|
| Signature | `public.recherche_globale(p_terme text, p_limite integer default 20) returns table (objet, id, workspace_id, titre, sous_titre, extrait, rang)` |
| Volatilité | `stable`, `set search_path to ''`, **`security invoker`** — jamais `definer` |
| Privilèges | `execute` à `authenticated` et `service_role` ; **`anon` révoqué nommément** |
| Ordre | `rang desc`, `titre collate "fr-FR-x-icu"`, `id` |
| Borne | `p_limite` plafonnée à **50** côté serveur |

Elle cherche dans **cinq familles** d'objets métier, chacune désignée par une valeur stable de la
colonne `objet` : `affaire` (`cards`), `contact` (`contacts`), `organisation` (`organizations`),
`commentaire` (`card_comments`), `message` (`mail_messages`).

**Elle n'ouvre rien** : aucune politique n'est créée ni modifiée, aucun privilège de table n'est
accordé. `security invoker` fait que chacune des cinq tables applique **sa propre** politique de
lecture, et le refus est **zéro ligne**, jamais une erreur. En `definer`, elle rendrait à chaque
appelant les affaires, les contacts et les messages de tous.

**Objets d'appui créés par la même migration**, tous **hors de l'API** :

- l'extension `unaccent`, dans le schéma `extensions` ;
- la configuration de recherche **`app.francais_sans_accent`** — `french` avec `unaccent` placé
  **devant** le radicaliseur. La configuration `french` seule n'est pas insensible aux accents :
  elle trouve « Amélie » sur « amelie » mais **pas** « créance » sur « creance »
  (`docs/SPEC-recherche.md` §2 M2). Elle n'est jamais substituée à `default_text_search_config`,
  et elle est nommée explicitement partout ;
- **cinq index GIN d'expression** — `cards_recherche_idx`, `contacts_recherche_idx`,
  `organizations_recherche_idx`, `card_comments_recherche_idx`, `mail_messages_recherche_idx` —
  pondérés `A`/`B`/`C`. **Aucune colonne n'est ajoutée** : une colonne générée serait exposée par
  PostgREST et changerait la forme publique de cinq tables.

**`public.cards` porte donc deux index GIN**, et c'est voulu : `cards_search_tsv_idx` de `CRM-040`
sert la recherche **locale** de la vue liste, sur la colonne générée `search_tsv`
(§4 ci-dessus) ; `cards_recherche_idx` sert la recherche **transverse**. *Révisé par `CRM-111` T2.4.5 : `cards_recherche_idx` est
retiré par la migration `0134` avec `cards.next_action` ; il ne servait plus depuis la `0109`, où la recherche lit la
prochaine action du rattachement (`docs/SPEC-recherche.md` §5.4).*

**LES DEUX EMPLOIENT LE MÊME VOCABULAIRE DEPUIS LA MIGRATION 69** (`CRM-042`, décision 532 §2,
arbitrage du responsable fermant INC-230). La colonne `search_tsv` était générée en `french` par la
migration 11, et `french` n'est PAS insensible aux accents : mesuré sur ce seed, `securite` ne
rendait **aucune** ligne là où `sécurité` en rendait deux, alors que `amelie` trouvait bien
« Amélie ». Le produit avait donc deux façons de comprendre un accent, et un comportement juste une
fois sur deux apprend à l'utilisateur une règle fausse. La colonne est désormais générée en
`app.francais_sans_accent`, comme la fonction transverse.

**Deux index restent nécessaires, et le motif n'a pas changé** : ils portent sur des expressions
différentes — l'une est une colonne stockée sur `title` et `description`, l'autre une expression
pondérée — et non sur des vocabulaires différents.

**Point d'appel, mesuré et à connaître** : PostgREST **refuse un nom de configuration qualifié par
un schéma** dans son filtre `plfts` — `plfts(app.francais_sans_accent)` rend `PGRST100`, le point
étant son séparateur d'opérateur. La vue liste emploie donc le nom **non qualifié**, résolu par
`PGRST_DB_EXTRA_SEARCH_PATH`, auquel `app` est ajouté **en queue** : `public` doit continuer de
l'emporter sur l'homonyme `app.mail_template_variables`.

**Le terme n'est jamais interpolé** : il est découpé sur toute suite de caractères non
alphanumériques, chaque fragment reçoit `:*` — recherche par **préfixe** — et les fragments sont
joints par `&` — **conjonction**. Aucun métacaractère de `tsquery` ne peut donc atteindre
`to_tsquery`, qui lève sur une syntaxe invalide.

### 9 bis.10 `app.relancer_cards_figees()` et le job quotidien — migration 54

Ajoutée le 2026-08-24 par `CRM-062` tranche 2 (`docs/SPEC-relances.md` §9). **Aucune table, aucune
colonne** : une fonction privée, un job, et la quinzième valeur du vocabulaire du fil.

**RÉVISION du 2026-08-29 — INC-239, décision 558, `docs/SPEC-relances.md` §9.8.1.** La convergence
du `card_events_type_check` que porte cette migration reçoit la **seconde garde d'INC-144** : elle ne
repose son vocabulaire que si les événements déjà écrits en sont tous membres. Sans elle, sur une
base peuplée dont la contrainte a régressé sous `stalled`, la migration **rétrécissait** aux quinze
valeurs de son époque — la `0070` en porte dix-neuf depuis `CRM-085` —, et le rejeu du répertoire
s'arrêtait ici. Les **neuf** migrations qui réécrivent cette contrainte portent désormais les deux
gardes, sans exception ; *être la plus large du dépôt* est un état daté. **L'état final du schéma est
inchangé** : la `0070` reste la dernière autorité.

| | |
|---|---|
| Signature | `app.relancer_cards_figees() returns integer` — le nombre d'événements réellement inscrits |
| Volatilité | `volatile`, `set search_path to ''`, **`security definer`**, propriétaire `postgres` |
| Privilèges | **aucun** : `execute` révoqué de `public`, `anon`, `authenticated` et `service_role` |
| Exposition | **aucune** — le schéma `app` n'est pas exposé par PostgREST |
| Job | `p2enjoy-relances-cards-figees`, `23 3 * * *`, base et rôle `postgres`, actif ; amorçage transitoire à `10 seconds` promu par le premier passage |

Elle **appelle** `public.cards_figees()` et n'en recopie pas le prédicat : « figée » garde une seule
définition en base. C'est possible parce que `postgres` porte `BYPASSRLS` — mesuré — et que la
fonction `security invoker` lui rend donc l'ensemble global.

Pour chaque affaire figée, elle inscrit un `card_events` de type **`stalled`** par le seul chemin
d'écriture de la table, `app.card_event_ecrire()` :

```
inscrire  <=>  not exists (stalled sur cette card avec created_at >= cards.entered_step_at)
payload    =   { "seuil_jours": …, "retard_jours": … }        -- deux nombres, aucun libellé
actor_id   =   NULL                                            -- auth.uid() rend NULL hors PostgREST
```

L'ancre est **l'entrée dans l'étape** : au plus un `stalled` par entrée. Le rejeu du même jour
n'écrit rien, et tout `move_card` réarme la relance sans qu'aucune ligne ne le prévoie, puisqu'il
repose `entered_step_at`. Aucune colonne d'état n'est ajoutée à `cards` : la timeline, déjà
immuable, tient l'ancre.

**`card_events.type` porte désormais DIX-NEUF valeurs** — les quatorze de la migration 44, plus
`stalled` (migration 54), plus les trois gestes de rattachement d'un contact posés par la
migration 61 : `contact_linked`, `contact_unlinked` et `contact_role_changed`
(`docs/SPEC-contacts.md` §19.3), plus `mail_unclassified` posée par la migration 70
(`docs/SPEC-mail-subsystem.md` §16.5.3). `stalled` reste la seule que nul geste humain ne produit.

**`mail_unclassified` EST LE PENDANT DE `mail_received`, ET IL EXISTE POUR LA MÊME RAISON QUE
`contact_unlinked`.** Retirer un message de son affaire ne réécrit pas l'arrivée — le courrier EST
arrivé, et `card_events` n'accorde aucune écriture de correction, `service_role` compris. Sans
trace du départ, la timeline dirait « courrier reçu » en désignant un message qui n'y est plus.
Son `payload` porte `message_id` ET `subject` : c'est le seul événement dont le libellé ne peut pas
être résolu à la lecture, le geste ayant justement détaché le message de la card.

**LES TROIS DERNIÈRES SONT ÉCRITES PAR UN TRIGGER DE TABLE**, `app.card_events_apres_maj_contacts()`
sur `card_contacts`, et non par les écrans : trois surfaces écrivent déjà dans cette table, et une
trace posée par chacune serait trois fois la même règle. La trace suit donc la DONNÉE, ce qui la
rend inoubliable par une quatrième surface — et un rattachement posé par la clé de service en laisse
une, lui aussi.

**Le trigger de suppression ne écrit RIEN quand l'affaire elle-même disparaît.** `card_contacts`
référence `cards` en `on delete cascade` : sans cette garde, supprimer une affaire tentait d'écrire
dans le fil d'une affaire qui n'existe plus, la clé étrangère refusait, et **la suppression échouait
entièrement**. Mesuré et corrigé le 2026-08-25.

### 9 bis.11 `public.entonnoir_conversion()` — le portefeuille de l'appelant, migration 73

Ajoutée le 2026-08-30 par `CRM-066` tranche 2 a (`docs/SPEC-analytique.md` §3 à §6).

| | |
|---|---|
| Signature | `public.entonnoir_conversion() returns table (workspace_id, track_id, channel_id, node_id, node_key, node_label, node_kind, node_position, currency, affaires, affaires_sans_montant, affaires_sans_probabilite, montant, montant_pondere)` |
| Volatilité | `stable`, `set search_path to ''`, **`security invoker`** — jamais `definer` |
| Privilèges | `execute` à `authenticated` et `service_role` ; **`anon` révoqué nommément** |
| Grain | une ligne par `(channel_id, node_id, currency)` **réellement peuplé** — 16 lignes sur le seed |
| Ordre | `node_position`, puis `currency`, puis `channel_id` |

**Ce qu'une ligne agrège** : les affaires **actives** du channel qui se tiennent au nœud, dans cette
devise. La probabilité effective se résout à trois niveaux, le plus spécifique gagnant :

```
probabilite_effective = coalesce(cards.probability_override,
                                 workflow_steps.probability_override,
                                 workflow_nodes_catalog.default_probability)
montant               = round(somme des amount connus, 2)
montant_pondere       = round(somme de amount × probabilite_effective / 100
                              sur les affaires portant LES DEUX, 2)
```

C'est, de forme, la résolution du seuil d'ancienneté que `public.cards_figees()` applique depuis
`CRM-062`, appliquée à une seconde colonne. **Une absence n'est jamais remplacée par un défaut** :
une affaire sans montant ou sans probabilité est comptée dans `affaires`, comptée à part dans
`affaires_sans_montant` ou `affaires_sans_probabilite`, et ne contribue à aucun total.

**Deux exclusions, et aucune troisième** : archivée, en corbeille. **Une affaire EN SOMMEIL compte**,
à la différence de `public.cards_figees()` qui l'exclut — le sommeil dit « ne me réveille pas »,
jamais « cette affaire n'est plus au portefeuille », et l'écarter ferait disparaître un montant d'un
total du seul fait qu'on a demandé le silence. Les nœuds **archivés** du catalogue ne sont pas
nommés : `workflow_steps` les référence en `ON DELETE RESTRICT` et un trigger refuse d'archiver un
nœud occupé, si bien qu'un nœud archivé ne peut porter aucune affaire.

**`node_label` est celui du CATALOGUE**, jamais le `label_override` de l'étape : l'entonnoir compare
des affaires à travers les workflows, et rendre le libellé de l'étape ferait porter deux noms à une
même ligne dès que deux workflows renomment le même nœud.

**`security invoker` est obligatoire** : en `definer`, la fonction rendrait à chacun le portefeuille
de tout le monde. Un total est une divulgation — un prévisionnel qui inclut une affaire interdite la
divulgue par soustraction (`docs/SPEC-costs.md` §4.5). MESURÉ le 2026-08-30 sur le seed : 39 affaires
sur 16 lignes pour l'administratrice et le business developer, **35 sur 13** pour la lectrice, dont
le prévisionnel vaut 297 565,00 EUR contre 333 715,00.

**`anon` doit être révoqué NOMMÉMENT**, même point de sûreté qu'au §9 bis.9 : `pg_default_acl` fait
naître toute fonction neuve de `public` avec `anon=X`, et `revoke … from public` ne lui retire rien.
Mesuré : `401` et `42501`, « permission denied for function entonnoir_conversion ».

## 9 ter. Assistant IA — `CRM-097`, migration `0083` (livrée en développement par T1, 2026-10-02)

`docs/SPEC-ia.md` §5, décision 617. Rien de ce que propose l'IA n'entre dans la configuration avant
l'acceptation ; ces deux tables portent la suggestion et son historique de revue.

### `ai_suggestions` *(ex-`suggestions_ia`, migration `0213`)*

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK, `gen_random_uuid()` |
| `workspace_id` | `uuid` | non nul, FK `workspaces` |
| `workflow_id` | `uuid` | nullable : nul pour un workflow à créer ; sinon FK composite `(workflow_id, workspace_id) → workflows` |
| `scope` | `text` | non nul, `CHECK` : `workflow`, `steps`, `transitions`, `fields` *(ex-`portee`, valeurs `etapes` et `champs`)* |
| `request` | `text` | non nul, non blanc, 4 000 caractères au plus : le besoin décrit par l'administrateur, conservé dès la requête (la génération est asynchrone) *(ex-`demande`)* |
| `status` | `text` | non nul, défaut `in_review`, `CHECK` : `in_review`, `accepted`, `abandoned` *(ex-`statut`, valeurs `en_revue`, `acceptee`, `abandonnee`)* |
| `initial_fingerprint` | `text` | nullable ; pour un workflow existant, l'empreinte de composition lue à la création (refus d'acceptation si elle a changé) *(ex-`empreinte_initiale`)* |
| `generating_since` | `timestamptz` | nullable ; non nul pendant une génération — une seule en vol par suggestion *(ex-`generation_depuis`)* |
| `last_error` | `text` | nullable, `CHECK` : `timeout`, `server_unreachable`, `key_rejected`, `invalid_response` ; le dernier échec de génération (`docs/SPEC-ia.md` §11.4) *(ex-`derniere_erreur`, codes `delai_depasse`, `serveur_injoignable`, `cle_refusee`, `reponse_invalide`)* |
| `rollback_version_id` | `uuid` | nullable ; la version publiée en point de retour à l'acceptation d'une modification *(ex-`version_retour_id`)* |
| `created_workflow_id` | `uuid` | nullable ; le workflow créé à l'acceptation d'une création *(ex-`workflow_cree_id`)* |
| `created_by`, `decided_by` | `uuid` | `created_by` non nul ; `decided_by` à la décision ; FK `profiles` |
| `created_at`, `decided_at` | `timestamptz` | `created_at` `now()` ; `decided_at` à la décision |

### `ai_suggestion_revisions` *(ex-`suggestions_ia_revisions`, migration `0213`)*

| Colonne | Type | Contraintes |
|---|---|---|
| `id` | `uuid` | PK |
| `suggestion_id` | `uuid` | non nul, FK `ai_suggestions`, `ON DELETE CASCADE` |
| `workspace_id` | `uuid` | non nul, dénormalisé pour la RLS |
| `number` | `integer` | non nul, unique par suggestion, croissant *(ex-`numero`)* |
| `origin` | `text` | non nul, `CHECK` : `ai`, `correction` *(ex-`origine`, valeur `ia`)* |
| `instruction` | `text` | nullable ; la demande initiale ou la consigne de revue *(ex-`consigne`)* |
| `proposal` | `jsonb` | non nul ; la proposition de composition, **`version: 2`** (`docs/SPEC-ia.md` §6 pour le principe, §18.2 E pour les clés) *(ex-`proposition`, `version: 1` et clés françaises)* |
| `defects` | `jsonb` | non nul, défaut `[]`, **tableau** de `{code, path, values}` : les défauts de la proposition, **écrits par la base** à la création de toute révision *(ex-`defauts`, `{code, chemin, valeurs}` ; codes et clés de `values` en anglais, `docs/SPEC-ia.md` §18.2 D)* |
| `model`, `input_tokens`, `output_tokens`, `duration_ms` | `text`, `integer` | nuls pour une correction ; renseignés pour une révision de l'IA *(ex-`modele`, `jetons_entree`, `jetons_sortie`, `duree_ms`)* |
| `created_by` | `uuid` | non nul, FK `profiles` |
| `created_at` | `timestamptz` | `now()` |

**RLS** : lecture et écriture par les **administrateurs** de l'espace ; aucune politique de suppression ; les cinq politiques sont `ai_suggestions_{select,insert,update}_admin` et `ai_suggestion_revisions_{select,insert}_admin`.
Une suggestion acceptée ou abandonnée est figée et n'accepte plus de révision (gardes par déclencheur : `ai_suggestions_before_insert`, `ai_suggestions_before_update`, `ai_suggestion_revisions_before_insert`, `ai_suggestion_revisions_refuse_update`).
**Ce qu'un client peut écrire, et rien de plus** : créer une suggestion (son empreinte initiale est calculée
par la base, jamais reçue) ; poser le verrou de génération et abandonner — l'acceptation est réservée au
geste d'acceptation (`public.accept_ai_suggestion`) ; ajouter une révision d'origine `correction` — une révision d'origine `ai`
n'est écrite que par la fonction, avec la clé de service. Les révisions sont **immuables en modification** ;
aucun client ne les supprime, mais la cascade d'une suggestion ou d'un espace les emporte. Aucune donnée
personnelle par conception : une proposition est une structure de configuration.

*Les paragraphes de cette section qui suivent la migration `0083` (migrations `0084` à `0163`) décrivent les objets **tels qu'ils s'appelaient alors** : un nom d'avant `0213` s'y lit par sa correspondance (`docs/SPEC-ia.md` §18.2).*

### Migration `0210` — `CRM-130` T4 / `INC-381` : la lecture des couloirs par ensemble (`0210_couloirs_lecture_par_ensemble.sql` ; mesurée et prouvée le 2026-11-29)

`docs/SPEC-couloirs.md` §5.1 à §5.3 ; décision 1054 ; `docs/INCONSISTENCY_REPORT.md` INC-381. **Aucune table, aucune colonne, aucun droit, aucune signature publique ne change** (les types générés restent ceux d'avant) : une fonction de plus, trois réécrites.

- **Le défaut** : `app.lane_assignment` appelait `app.lane_rule_matches` **une fois par couple** (rattachement, couloir de règle), chaque appel relisant la carte sous la RLS de l'appelant — **mesuré** : 5,5 ms l'appel (le sous-plan haché de la RLS se réinitialise à chaque appel), contre 24 ms pour UNE passe sur les 28 rattachements ; et `board_lanes` recalculait l'attribution entière pour **chaque** couloir. Un channel de cent affaires et cinq règles : `board_lanes` **31,6 s**, `board_lane_assignment` **31,4 s**.
- **`app.lane_rule_set(p_channel, p_rule)`** (`security invoker`, `stable`) : les rattachements actifs du channel qu'une règle retient, **par une requête** — les mêmes prédicats que `app.lane_rule_matches` (étape, étiquette, recherche `app.francais_sans_accent`, champs communs, `inactive_for_days`). **`app.lane_rule_matches` reste, inchangée, comme référence par rattachement** de la preuve.
- **`app.lane_assignment(p_channel)`** : chaque couloir de règle est évalué **une fois** (`app.lane_rule_set`), puis le départage — le couloir manuel prime, puis l'ordre du channel (`channel_lanes.position`), puis **l'identifiant du couloir** (un ordre total, là où l'ancien ne départageait pas deux rangs égaux).
- **`public.board_lanes(p_channel)`** : l'attribution est calculée **une fois** et l'effectif (`member_count`) de chaque couloir en est tiré ; **`public.lane_rule_preview`** compte la règle par ensemble. Mêmes colonnes, mêmes refus (`channel_not_found`, `invalid_rule`).
- **Mesuré après** (base de développement, mêmes cas, rôle `authenticated`) : cent affaires et cinq règles — `board_lanes` **140 à 155 ms**, `board_lane_assignment` **132 ms**, aperçu 61 ms ; « Couloirs » (10 affaires, quatre couloirs) **88 ms** (avant : 880) ; sans couloir **1 ms**. Les appartenances et les effectifs sont **identiques** (écart nul dans les deux sens).
- **Preuve** : pgTAP `0196_couloirs_lecture_par_ensemble` (36 assertions) — la référence est l'ancienne attribution de la `0209`, recopiée à la lettre, comparée à la nouvelle sous Camille, Driss et Farida sur tous les channels lus, avec cinq couloirs de règle synthétiques (une règle par clé), un couloir manuel, le départage et un changement d'ordre ; plus une garde structurelle (la lecture n'appelle plus la fonction par rattachement). `0194` et `0195` rejouées inchangées.
- **Retour arrière** : `supabase/rollback/0210_couloirs_lecture_par_ensemble.inverse.sql` — hors du runner ; rend aux trois fonctions leur définition de la `0209` et retire `app.lane_rule_set` ; aucune donnée touchée.

### Migration `0209` — `CRM-130` T1 : les couloirs du board d'un channel (`0209_couloirs.sql` ; spécifiée le 2026-11-26, signatures et déplacement du track le 2026-11-28, avant le code)

`docs/SPEC-couloirs.md` §3 à §5 et §8 ; décisions 860 à 864, 1007, 1009 et 1028. **Trois tables, treize fonctions publiques, cinq déclencheurs** — un couloir est **purement visuel** : il ne change ni l'étape d'une affaire, ni ses droits.

- **`public.lanes`** : `scope` (`channel`, `track`, `workspace`), `channel_id` / `track_id` selon la portée, `kind` (`rule` ou `manual`), `name` (1 à 60 caractères, unique par cible sans casse ni blancs superflus), `rule` jsonb — présent **si et seulement si** `kind = 'rule'`, forme vérifiée par `app.lane_rule_valid` (clés `step_id`, `label_id`, `search`, `common_fields`, `time_zone`, `inactive_for_days` ; au moins un critère ; ni tri ni sommeil). Les clés composites `(channel_id, workspace_id)` et `(track_id, workspace_id)` sont différables.
- **`public.channel_lanes`** `(channel_id, lane_id)` : le lien d'un couloir à un channel, son rang (`position`, `numeric`) et son état replié `collapsed`, propres au channel ; un couloir de portée `channel` reçoit son lien à sa création.
- **`public.lane_members`** `(lane_id, placement_id)` : les rattachements rangés à la main dans un couloir **manuel**. Le déclencheur `lane_members_avant` tient l'**exclusivité** : insérer un membre le retire de tout autre couloir manuel lié au channel du rattachement ; il refuse un couloir par règle (`not_manual`) et un rattachement d'un channel que le couloir n'a pas lié (`placement_not_linked`).
- **Lecture** : trois politiques `SELECT` (`lanes_lecture`, `channel_lanes_lecture`, `lane_members_lecture`) ; **aucun privilège d'écriture** pour `authenticated`, **aucun privilège** pour `anon`. Les écritures passent par les fonctions.
- **Fonctions de lecture** (`security invoker`) : `board_lanes(p_channel)`, `board_lane_assignment(p_channel)` — l'appartenance **calculée en base** : le couloir manuel prime, sinon le premier couloir automatique dans l'ordre du channel dont la règle retient l'affaire, sinon hors couloir —, `lane_rule_preview(p_channel, p_rule)`, `lane_import_candidates(p_channel)`. `app.lane_rule_matches(p_placement, p_rule)` reprend les prédicats d'`export_cards` et ajoute `inactive_for_days` (sans événement `card_events` depuis ce nombre de jours, à défaut depuis la création).
- **Fonctions d'écriture** (`security definer`, `search_path` vide ; le droit de l'appelant se vérifie en tête) : `lane_create`, `lane_update`, `lane_delete`, `lane_import`, `lane_unlink`, `lane_reorder`, `lane_set_collapsed`, `lane_place`, `lane_unplace`. Droits : portée `channel` — administrateur de l'espace ou qui écrit les affaires du channel ; portées `track` et `workspace` — l'administrateur de l'espace ; replier — qui écrit les affaires du channel. Refus nommés : `invalid_rule`, `invalid_name`, `lane_name_taken` (`23505`), `lane_scope_mismatch`, `lane_already_linked`, `lane_import_conflict` (le `detail` porte le nombre d'affaires), `not_manual`, `placement_not_linked`, `lane_not_linked`, `lane_is_channel_scoped` ; un channel ou un couloir illisible : `404`.
- **`card_placements`** gagne `card_placements_lane_members_channel` : un rattachement qui change de channel perd ses affectations. **`public.move_track`** est redéfinie à l'identique, plus les couloirs : ceux de portée `channel` et `track` suivent le track ; ceux de portée `workspace` restent et leurs liens vers les channels déplacés sont retirés (`docs/SPEC-couloirs.md` §5.5).
- **Preuves** : pgTAP `0194_couloirs` (96 assertions) et `0195_couloirs_deplacement_track` (14) ; API `e2e/api/couloirs.spec.ts` ; les guards de comptes de `0016`, `0099` et `0133` révisés (225 politiques, sept déclencheurs, 55 levées « introuvable »).
- **Retour arrière** : `supabase/rollback/0209_couloirs.inverse.sql` — hors du runner ; ce qui a été rangé dans des couloirs est perdu, aucune affaire.

### Migration `0216` — `INC-286` lot 6 : les fonctions publiques restantes en anglais, de bout en bout (`0216_fonctions_publiques_anglais.sql` ; spécifiée le 2026-11-30, avant le code ; complétée par le relevé complet du T1, le 2026-12-01)

`docs/SPEC-fonctions-publiques-anglais.md` (§3 les correspondances, §10 le relevé complet) ; décisions 1050, 1056, 1076, 1107 et 1125. **Rejouable** (la garde d'ensemble R3 de `docs/SPEC-test-harness.md` §3.24 : `public.creer_affaire(uuid, text, uuid)` existe encore) ; **une transaction, aucune ligne touchée** : un **renommage de contrat**, comme le lot 3. PostgreSQL refuse `create or replace` qui change un nom de paramètre ou de colonne rendue : les **quarante-deux signatures** sont donc **créées sous leur nom nouveau** (l'appelé d'abord), leurs **droits relevés au catalogue reposés un par un** (`revoke … from public, anon, authenticated, service_role`, puis les `grant` d'avant), leur **commentaire** reposé, puis les anciennes **supprimées** ; **huit** fonctions qui les appellent sont **reprises au corps** (`create or replace` : nom, droits et commentaire inchangés) ; une garde finale (`inc286_ancien_nom`) **fait échouer** la migration si un nom ancien subsiste dans un nom de fonction, un corps ou un commentaire. **Les codes d'erreur levés ne changent pas** (lot 7, migration `0217`).

| Avant | Après |
|---|---|
| `creer_affaire(p_channel, p_titre, p_template)` | `create_card(p_channel, p_title, p_template)` |
| `cards_figees()` (`seuil_jours`, `jours_dans_etape`, `retard_jours`) | `stale_cards()` (`threshold_days`, `days_in_step`, `days_overdue`) |
| `entonnoir_conversion()` (`affaires`, `affaires_sans_montant`, `affaires_sans_probabilite`, `montant`, `montant_pondere`) | `conversion_funnel()` (`cards_count`, `cards_without_amount`, `cards_without_probability`, `amount`, `weighted_amount`) |
| `rentabilite_affaires(p_debut, p_fin, p_card)` (`archivee`, `recettes_*`, `lignes_*`, `couts_*`, `personnel`, `minutes_non_valorisees`) | `card_profitability(p_from, p_to, p_card)` (`is_archived`, `planned_revenues`, `actual_revenues`, `revenue_lines`, `revenue_lines_without_actual`, `planned_costs`, `actual_costs`, `cost_lines`, `cost_lines_without_actual`, `staff_cost`, `unvalued_minutes`) |
| `recherche_globale(p_terme, p_limite)` (`objet`, `titre`, `sous_titre`, `extrait`, `rang`) ; `kind` : `affaire`, `organisation`, `commentaire` | `global_search(p_term, p_limit)` (`kind`, `title`, `subtitle`, `excerpt`, `rank`) ; `kind` : `card`, `organization`, `comment` (`contact` et `message` inchangés) |
| `mentionnables` · `occupation_du_workflow` · `previsualiser_exigence` (`sur_place`, `a_l_entree`) · `creer_workflow_de_depart` | `mentionable_people` · `workflow_occupancy` · `preview_requirement` (`in_step`, `entering`) · `create_starter_workflow` |
| `acces_effectif_membre` (`objet`, `nom`, `archive`, `acces_pose`, `acces_effectif`, `lisible_par_un_channel`) · `mon_role_espace` · `definir_preference_notification` | `effective_member_access` (`kind`, `name`, `is_archived`, `granted_access`, `effective_access`, `is_readable_by_a_channel`) · `my_workspace_role` · `set_notification_preference` |
| `armer_sequence_relance` · `interrompre_sequence_relance` · `reordonner_paliers_sequence(p_paliers)` | `arm_follow_up_sequence` · `stop_follow_up_sequence` · `reorder_sequence_steps(p_steps)` |
| `rendre_modele_email` (`variables_nulles`) · `mail_template_variables_espace` | `render_email_template` (`null_variables`) · `mail_template_workspace_variables` |
| `chemin_dossier_card` · `chemin_dossier_entite` · `dossiers_a_renommer` (`profondeur`, `nouveau_chemin`) · `mail_folder_map_reparenter(p_ancien_prefixe, p_nouveau_prefixe)` | `card_folder_path` · `entity_folder_path` · `folders_to_rename` (`depth`, `new_path`) · `mail_folder_map_reparent(p_old_prefix, p_new_prefix)` |
| `classer_message_automatiquement` · `marquer_message_range` · `messages_a_ranger` · `etat_messagerie` (`en_attente`, `en_echec`) | `auto_classify_message` · `mark_message_filed` · `messages_to_file` · `mailbox_status` (`pending_count`, `failed_count`) |
| `reserver_envois(p_limite)` · `marquer_envoi_reussi(…, p_pieces)` · `marquer_envoi_echoue` · `reprogrammer_envoi(…, p_delai_secondes)` · `reprendre_envois_orphelins(p_seuil_minutes)` · `depots_envoi_abandonnes` | `claim_outbound_emails(p_limit)` · `mark_outbound_email_sent(…, p_parts)` · `mark_outbound_email_failed` · `reschedule_outbound_email(…, p_delay_seconds)` · `resume_orphaned_outbound_emails(p_threshold_minutes)` · `abandoned_outbound_uploads` |
| colonnes calculées `ecriture_permise` (×4 : `cards`, `channels`, `card_placements`, `goal_boards`) · `recette_saisissable` · `edition_permise` · `administration_permise` · `reel_saisissable` · `outbox_gestes_permis` | `is_writable` (×5 : les quatre précédentes et `card_revenues`) · `is_editable` · `is_administrable` · `is_actual_writable` · `is_manageable` (le paramètre `tableau` devient `board`, `ligne` devient `line`, `p_envoi` devient `p_outbox_row`) |
| *relevé complet du T1 :* `inbox_arborescence` (`nombre`) · `search_hidden_mail_counts(p_terme)` | `inbox_tree` (`message_count`) · `search_hidden_mail_counts(p_term)` (même nom, paramètre converti) |

**Les huit fonctions reprises** : `app.digest_corps`, `app.executer_sequences_relance`, `app.mail_template_substituer`, `app.relancer_cards_figees`, `cancel_outbound_email`, `retry_outbound_email`, `import_cards`, `inbox_unread_by_workspace`. **Trois commentaires** de fonctions hors lot qui citaient un ancien nom sont reposés. **`app.outbox_gestes_permis`**, la fonction interne qu'appelle `is_manageable`, **n'est pas du lot** (lot 8). **Ce qui ne change pas** : les clés `seuil_jours` et `retard_jours` de la **charge** des événements `stalled` (une donnée stockée), les codes d'erreur (lot 7), les fonctions `app.*` (lot 8). **Retour arrière** : `supabase/rollback/0216_fonctions_publiques_anglais.inverse.sql` (hors du runner ; les anciennes fonctions, droits et commentaires relevés, les huit reprises remises), avec les images `mail-sync` et `mcp`, la webapp et la fonction `ai` de la révision d'avant. **Preuve** : `supabase/tests/0200_fonctions_publiques_anglais.test.sql` (93 assertions, contre une référence indépendante) et `scripts/verify-fonctions-anglais.sh` (catalogue ET fichiers) ; répétition sur copie jetable : droits, propriétaire, `security definer`, volatilité et commentaires identiques un par un, empreinte des données égale, rejeu sans effet, inverse identique à l'octet.

### Migration `0215` — `INC-393` : un message trop volumineux se garde sans corps (`0215_messages_trop_volumineux.sql` ; 2026-12-01)

`docs/SPEC-mail-subsystem.md` §38.5 et §38.6 ; décision 1107. **Deux colonnes** de `mail_messages`, nulles par défaut — l'image `mail-sync` d'avant les ignore et continue d'écrire des messages ordinaires, ce qui rend la migration compatible avec la livraison dans l'ordre du contrat (migration, puis image) : `body_skip_reason text` (liste fermée `mail_messages_body_skip_reason_valid` : `too_large`) et `raw_size_bytes bigint` (`mail_messages_raw_size_positive` : strictement positive ; la taille ANNONCÉE, `RFC822.SIZE`). **`mail_messages_body_skip_coherent`** : `(body_skip_reason is null) = (raw_size_bytes is null)` — l'une ne va pas sans l'autre. **Aucune reprise de l'existant** : aucun message n'est `too_large` avant la migration. **Droits** : aucun ajout — `authenticated` n'a que `select` sur la table (`0024`), `anon` rien, `service_role` tout : l'état s'écrit par le service seul ; la lecture suit les politiques de la table (`app.peut_voir_message`). **Preuves** : pgTAP `supabase/tests/0215_messages_trop_volumineux.test.sql` (16 assertions : les contraintes, le refus d'écriture à `authenticated` et à `anon`) ; API `e2e/api/messages-trop-volumineux.spec.ts` (la requête directe qui contourne l'interface) ; E2E `mail` `e2e/mail/message-trop-volumineux.spec.ts` (le service réel). **Retour arrière** : `supabase/rollback/0215_messages_trop_volumineux.inverse.sql` (les deux colonnes se suppriment, les contraintes avec elles) — hors du runner ; ce que le service a enregistré « trop volumineux » perd sa raison et sa taille, jamais le message.

### Migration `0214` — `INC-286` lot 5 : la session et l'admission en anglais, et le registre du runner (`0214_session_admission_anglais.sql` ; spécifiée le 2026-11-30, avant le code)

`docs/SPEC-session-sso.md` §17 ; décisions 1050, 1056, 1057, 1086, 1087 et 1088. **Une transaction, aucune session perdue, aucun refus perdu** : des renommages, **une seule conversion de valeurs** (les trois motifs de refus stockés, une bijection) et le renommage du registre du runner ; avec une garde d'ensemble R3 (rejouable, `docs/SPEC-test-harness.md` §3.24) et une **empreinte des lignes** (sessions, refus) comparée avant et après. **Le runner qui l'applique est celui de la tranche 5a** (§8) : il l'inscrit sous le nom nouveau, dans la même transaction.

| Avant | Après |
|---|---|
| `sessions_sso` (`poignee_empreinte`, `rafraichissement`, `expire_le`, `cree_le`, `renouvele_le`) | `sso_sessions` (`handle_fingerprint`, `refresh_token`, `expires_at`, `created_at`, `renewed_at`) |
| `admission_refus` (`motif`, `premier_refus`, `dernier_refus`, `refus`) | `admission_refusals` (`refusal_reason`, `first_refused_at`, `last_refused_at`, `refusal_count`) |
| motifs stockés `adresse_non_verifiee`, `attente_verification`, `attente_administrateur` | `address_unverified`, `awaiting_verification`, `awaiting_administrator` (bijection ; contrainte `admission_refusals_reason_check`) |
| `ouvrir_session_sso`, `ouvrir_session_serveur`, `lire_session_serveur`, `renouveler_session_serveur`, `fermer_session_serveur` | `open_sso_session`, `open_server_session`, `read_server_session`, `renew_server_session`, `close_server_session` — paramètres `p_name`, `p_fingerprint`, `p_refresh_token`, `p_expires_at`, `p_initial_superadmins` ; la réponse d'admission rend `admitted`, `workspaces`, `joined`, `pending`, `name` |
| `journaliser_refus_admission(p_email, p_motif)` ; `inscrire_attente(p_ws, p_email, p_role)` | `log_admission_refusal(p_email, p_reason)` ; `create_invitation(p_ws, p_email, p_role)` |
| `app.purger_refus_admission`, `app.audit_sessions_sso` | `app.purge_admission_refusals`, `app.sso_sessions_audit` |
| politique `admission_refus_lecture_admin` ; déclencheur `sessions_sso_audit` | `admission_refusals_select_admin` ; `sso_sessions_audit` (recréé avec sa fonction) |
| tâche `pg_cron` `p2enjoy-purge-refus-admission`, commande `select app.purger_refus_admission();` | **même nom, même horaire**, commande `select app.purge_admission_refusals();` |
| registre `app.migrations_appliquees` (`fichier`, `empreinte`, `inscrite_le`) | `app.applied_migrations` (`file`, `fingerprint`, `registered_at`) ; `mode` inchangée |

- **Index, contraintes** : tous renommés (`sessions_sso_*` → `sso_sessions_*`, `admission_refus_*` → `admission_refusals_*`, `migrations_appliquees_*` → `applied_migrations_*`) ; `admission_refus_attente_fkey` devient `admission_refusals_invitation_fkey`.
- **Fonctions** : remplacées par `drop` puis `create` (un nom de paramètre ne se renomme pas par `create or replace`), mêmes propriétaire, `SECURITY DEFINER`, `search_path` vide et **privilèges** (`service_role` seul pour les six de session et de journal ; `authenticated` et `service_role` pour `create_invitation` ; aucun rôle client pour les deux fonctions d'appui). **Reprises** (la référence seule change) : `public.platform_list_invitations`, `app.bootstrap_superadmin`.
- **Inchangés** : les codes d'erreur (`motif_invalide`, `sub_requis`… : lot 7), **les codes de refus rendus à la webapp** (`adresse_non_verifiee`, `attente_verification`, `attente_administrateur` : traduits à la frontière par l'échangeur, une correspondance retirée au lot 7), le nom et l'horaire de la tâche `pg_cron`.
- **Une session ouverte survit** : `sso_sessions` n'est que renommée — même empreinte de poignée, même jeton chiffré, mêmes échéances.
- **Preuves** : pgTAP `0199_session_admission_anglais` (48 assertions) et les treize suites voisines mises à jour (`0003`, `0016`, `0023`, `0069`, `0070`, `0072`, `0073`, `0076`, `0084`, `0089`, `0090`, `0111`, `0124`) ; le renommage, sur une copie jetable de la base de développement (comptes, empreinte des lignes, motifs un à un, **la même poignée relue et renouvelée après**, privilèges, politique, rejeu, migration inverse) ; le runner de la tranche 5a sur le vrai répertoire (`scripts/verify-registre-migrations.sh`).
- **Retour arrière** : `supabase/rollback/0214_session_admission_anglais.inverse.sql` (hors du runner), avec la fonction `session`, la webapp, le service `mcp` et le seed précédents ; les trois motifs reviennent à leurs valeurs d'avant (bijection).

### Migration `0213` — `INC-286` lot 4 : l'assistant IA en anglais, de bout en bout (`0213_assistant_ia_anglais.sql` ; spécifiée le 2026-11-29, avant le code)

`docs/SPEC-ia.md` §18 ; décisions 1050, 1076 et 1077. **Rejouable** (la garde d'ensemble R3 de `docs/SPEC-test-harness.md` §3.24, `public.suggestions_ia` existe encore) ; **une transaction, aucune donnée perdue** :
les deux tables, leurs colonnes, contraintes, index et déclencheurs sont renommés ; les **valeurs** (portée, statut, origine, derniers échecs des **deux** tables), les **propositions** stockées (`version: 1` → `2`, récursif, exact) et les **défauts** de chaque révision sont **convertis** ;
onze fonctions sont **remplacées** (aucun alias) avec leurs privilèges, un par un, cinq sont reprises (`record_label_evaluation`, `verify_label_dispatch`, `move_track`, `track_move_preview`, `app.track_move_people`), cinq politiques, la tâche `pg_cron` de la passe des pastilles et deux secrets du coffre (valeur conservée) sont renommés.

| Avant | Après |
|---|---|
| `suggestions_ia`, `suggestions_ia_revisions` | `ai_suggestions`, `ai_suggestion_revisions` (colonnes : voir leurs sections) |
| `public.accepter_suggestion_ia`, `public.proposition_du_workflow` | `public.accept_ai_suggestion`, `public.workflow_proposal` |
| `app.defauts_proposition_ia`, `app.proposition_ia_bien_formee`, `app.document_cible_ia`, `app.cle_de_libelle_ia` | `app.ai_proposal_defects`, `app.ai_proposal_is_well_formed`, `app.ai_target_document`, `app.ai_key_from_label` |
| quatre fonctions de déclencheur `app.suggestions_ia_*` (avant création, avant mise à jour, révisions : avant création, refus de mutation) | `app.ai_suggestions_before_insert`, `…_before_update`, `app.ai_suggestion_revisions_before_insert`, `…_refuse_update` (le déclencheur porte le même nom) |
| `app.pastilles_reveiller` ; tâche `p2enjoy-pastilles-evaluation` ; secrets `p2enjoy-pastilles-dispatch`, `p2enjoy-pastilles-simulateur` | `app.labels_wake` ; `p2enjoy-label-evaluation` ; `p2enjoy-labels-dispatch`, `p2enjoy-labels-simulator` |

- **Valeurs** : `scope` `etapes`/`champs` → `steps`/`fields` ; `status` `en_revue`/`acceptee`/`abandonnee` → `in_review`/`accepted`/`abandoned` ; `origin` `ia` → `ai` ; `last_error` (**et** `mail_label_evaluations.last_error`) `delai_depasse`/`serveur_injoignable`/`cle_refusee`/`reponse_invalide` → `timeout`/`server_unreachable`/`key_rejected`/`invalid_response`.
- **Propositions** : `version: 2`, clés `workflow.name`, `nodes`, `steps` (`node`, `is_initial`), `transitions` (`from`, `to`, `label`, `require_comment`), `fields` (`options`, `currency`, `help_text`), `rules`, `required_fields`, `required_common_fields`, `remappings` (`docs/SPEC-ia.md` §18.2 E). **Une clé ou une version inconnue fait lever la migration** (`inc286_valeur_inconnue`) ; la conversion de chaque proposition est vérifiée par sa conversion inverse.
- **Défauts** : `{code, path, values}` ; trente-sept codes et neuf clés de valeurs convertis (`docs/SPEC-ia.md` §18.2 D).
- **Le coffre et l'URL** (précisés à l'exécution, décision 1091) : le secret `p2enjoy-labels-simulator` (développement seulement) change de **valeur** — un nom de scénario du simulateur : `pastilles` → `labels` — et `app.labels_wake` appelle **`http://functions:9000/ai/labels/evaluate`** (l'URL d'un corps de fonction est un contrat, comme un nom). Les trois codes `step_probability_invalid`, `native_field` et `common_field` étaient **déjà** anglais, avec la clé de valeur `key` : ils la gardent, à l'aller comme au retour.
- **Les révisions sont immuables** : la conversion est la seule écriture permise (les déclencheurs sont absents le temps de la transaction).
- **Inchangés** (lot 7) : les messages d'exception **partagés** avec le domaine des workflows (`authentification requise`, `workflow archive`).
- **Garde finale** : la migration lève (`inc286_ancien_nom`) si un corps de fonction, une valeur stockée, une clé de proposition, un code de défaut, un secret ou une tâche porte encore un ancien nom.
- **Preuves** : pgTAP `0198_assistant_ia_anglais` et les suites du domaine mises à jour ; conversion sur copie jetable avec l'attendu calculé par une référence indépendante ; rejeu sans effet ; inverse (`supabase/rollback/0213_assistant_ia_anglais.inverse.sql`, hors du runner, qui ramène aussi les propositions en `version: 1`) ; garde de clôture `scripts/verify-ia-anglais.sh`.

### Migration `0212` — `INC-286` lot 3 : le temps et le coût du personnel en anglais (`0212_temps_cout_anglais.sql` ; spécifiée le 2026-11-29, avant le code)

`docs/SPEC-temps.md` §12 ; décisions 1050, 1056 et 1073. **Une transaction, aucune ligne touchée** : un **renommage pur** — le domaine ne stocke ni énumération française ni détail JSON — avec une garde d'ensemble R3 (rejouable, `docs/SPEC-test-harness.md` §3.24) et une **empreinte des lignes** comparée avant et après.

| Avant | Après |
|---|---|
| `saisies_temps` (`jour`) | `time_entries` (`worked_on`) |
| `couts_personnel` (`date_effet`, `cout_quart`, `devise`) | `staff_costs` (`effective_on`, `day_quarter_cost`, `currency`) |
| `public.temps_valorise(p_debut, p_fin, …)` → `montant`, `devise` | `public.valued_time(p_from, p_to, …)` → `amount`, `currency` |
| `app.saisie_temps_permise(…)` (**renommée**, non recréée : les deux politiques qui l'appellent la suivent) | `app.can_write_time_entry(…)` |
| `app.saisies_temps_auteur`, `app.saisies_temps_plafond` ; `app.couts_personnel_avant_insertion`, `_avant_suppression`, `_immuable` | `app.time_entries_set_author`, `app.time_entries_enforce_cap` ; `app.staff_costs_before_insert`, `_before_delete`, `_refuse_update` (les déclencheurs portent le même nom) |
| sept politiques `saisies_temps_{lecture,insertion,maj,suppression}`, `couts_personnel_{lecture,insertion_admin,suppression_admin}` | `time_entries_{select,insert,update,delete}`, `staff_costs_{select,insert_admin,delete_admin}` |

- **Index, contraintes** : tous renommés (`saisies_temps_*` → `time_entries_*`, `couts_personnel_*` → `staff_costs_*`) ; `saisies_temps_cible_check` devient `time_entries_target_check`, `couts_personnel_cout_quart_check` `staff_costs_day_quarter_cost_check`, `couts_personnel_devise_check` `staff_costs_currency_check`, `saisies_temps_espace_jour_idx` `time_entries_workspace_worked_on_idx`. Les clés étrangères `time_entries_{card,channel,track}_fkey` sont **nommées** par la webapp et le connecteur (lectures plongées) : leur nom est un contrat.
- **Reprises** (la référence seule change ; noms et privilèges conservés) : `app.purge_trash`, `app.track_move_people` (le libellé de source `'saisies_temps'` devient `'time_entries'`), `app.track_move_refusals`, `app.trash_move_time_entries`, `public.move_track`, `public.track_move_preview`, `public.rentabilite_affaires` (ses colonnes de réponse gardent leurs noms : lot 6).
- **`day_quarter_cost`, non `quarter_hour_cost`** (le plan d'`INC-286`) : un « quart » est un quart de **journée**, 105 minutes (`docs/SPEC-temps.md` §2). **Inchangés** : les codes d'erreur (lot 7) et la chaîne `'saisies_temps:'` que hache le verrou consultatif du plafond (une valeur, non un identifiant).
- **Preuves** : pgTAP `0198_temps_cout_anglais` (43 assertions) et les huit suites du domaine mises à jour (`0016`, `0082`, `0087`, `0114`, `0140`, `0184`, `0188`, `0189`) ; le renommage, sur une copie jetable (comptes, empreintes, `valued_time` et `rentabilite_affaires` ligne à ligne, privilèges, politiques, rejeu, migration inverse à l'identique).
- **Retour arrière** : `supabase/rollback/0212_temps_cout_anglais.inverse.sql` (hors du runner), avec la webapp, le service `mcp` et le seed précédents.

### Migration `0211` — `INC-286` lot 2 : la plateforme en anglais (`0211_plateforme_anglais.sql` ; spécifiée le 2026-11-29, avant le code)

`docs/SPEC-plateforme.md` §13 ; décisions 1050, 1053 et 1071. **Rejouable** : la garde d'ensemble R3 de `docs/SPEC-test-harness.md` §3.24 (`select to_regclass('public.plateforme_journal') is not null as a_appliquer \gset`, puis le corps entre `\if :a_appliquer` et `\endif`) la rend sans effet sur une base où elle est acquise, comme la `0208`. **Une transaction, aucune donnée perdue** : la table du journal, ses colonnes, index, contraintes, séquence et déclencheurs sont renommés ; les **actions** et les **clés du détail**
déjà écrites sont **converties** (bijection, comptes et empreinte des colonnes intactes vérifiés avant et après) ; les deux colonnes de `superadmins` sont renommées ; les vingt-huit fonctions sont **remplacées** (aucun alias), leurs privilèges repris un par un ;
seize fonctions qui gardent leur nom sont reprises (la référence seule change).

| Avant | Après |
|---|---|
| `plateforme_journal` (`acteur`, `geste`, `cible`, `cree_le`) | `platform_events` (`actor_id`, `action`, `details`, `created_at`) |
| `superadmins` (`accorde_par`, `accorde_le`) | `superadmins` (`granted_by`, `granted_at`) |
| seize `plateforme_*` + `est_superadmin` | `platform_list_*`, `platform_create_*`, `platform_update_workspace`, `platform_delete_workspace`, `platform_set_*`, `platform_remove_*`, `is_superadmin` |
| onze fonctions d'appui `app.*` (`exiger_superadmin`, `est_superadmin`, `est_superadmin_pour`, `amorcer_superadmin`, `journaliser_plateforme`, `plateforme_*`) | `require_superadmin`, `is_superadmin`, `is_superadmin_for`, `bootstrap_superadmin`, `log_platform_event`, `platform_*` |

- **Actions** : `superadmin_amorce`→`superadmin_bootstrapped`, `superadmin_accorde`→`superadmin_granted`, `superadmin_retire`→`superadmin_revoked`, `espace_cree`→`workspace_created`, `espace_modifie`→`workspace_updated`, `espace_supprime`→`workspace_deleted`,
  `membre_pose`→`member_set`, `membre_retire`→`member_removed`, `attente_inscrite`→`invitation_created`, `attente_retiree`→`invitation_removed`, `mcp_droits_poses`→`mcp_grants_set` ; les quatre déjà anglaises restent.
- **Clés du détail** : `nom`→`name` (ou `user_name` pour une personne), `espace`→`workspace_name`, `avant`/`apres`→`before`/`after`, `domaine_entrant`→`inbound_domain`, `membres`→`members`, `affaires`→`cards` ; les paires `[famille, action]` du connecteur écrites avant le lot 1 passent aux valeurs de `docs/SPEC-mcp.md` §19.2.
- **Le journal est en ajout seul** : la conversion retire ses deux déclencheurs le temps de la transaction (la seule écriture permise), puis **les repose avec les colonnes nouvelles en arguments** — sans quoi la purge d'un an et l'effacement d'un profil (`ON DELETE SET NULL`) casseraient.
- **Reprises** (`create or replace`, la référence seule changeant) : `app.purge_audit_logs`, `public.move_track`, `public.track_move_preview`, `public.workspace_set_timezone`, `public.platform_connector_instructions`, `public.platform_set_connector_instructions`, `public.platform_regenerate_card_addresses`,
  les sept `mcp_*` du lot 1 (`mcp_account`, `mcp_account_state`, `mcp_is_allowed`, `mcp_list_accounts`, `mcp_list_calls`, `mcp_register_account`, `mcp_set_grants`), `public.ouvrir_session_serveur`, `public.renouveler_session_serveur`. **Une dernière vérification de la migration lève** si un corps cite encore un ancien nom.
- **Inchangés** (lots suivants) : les codes d'erreur (lot 7), les noms et paramètres des fonctions de session (lot 5), le booléen `superadmin` des réponses (comme dans le lot 1), le verrou consultatif `p2enjoy-crm/superadmins`.
- **Preuves** : pgTAP `0197_plateforme_anglais` (51 assertions) et `0084`, `0085`, `0090`, `0111`, `0134`, `0183`, `0184`, `0186` mis à jour ; la conversion, sur une copie jetable posée dans l'ancien état avec une ligne de chacune des onze actions anciennes ; **le rejeu** (empreinte du schéma et des données identiques avant et après, sur la copie puis sur la base partagée) ; la migration inverse rend l'état d'avant.
- **Retour arrière** : `supabase/rollback/0211_plateforme_anglais.inverse.sql` (hors du runner), avec la webapp et le seed précédents.

### Migration `0208` — `INC-286` lot 1 : le connecteur MCP en anglais (`0208_connecteur_mcp_anglais.sql` ; spécifiée le 2026-11-26, avant le code)

`docs/SPEC-mcp.md` §19 ; décisions 992 et 1004. **Une transaction, aucune donnée perdue** : les trois tables du registre et leurs colonnes, index, contraintes, séquence et déclencheurs sont renommés ;
les valeurs de `mcp_grants.family`, `mcp_grants.action` et `mcp_calls.outcome` sont **converties** (bijection, comptes vérifiés avant et après) ; les huit fonctions sont **remplacées** (aucun alias).

| Avant | Après |
|---|---|
| `mcp_comptes` (`nom`, `premiere_connexion`, `derniere_activite`) | `mcp_accounts` (`name`, `first_connected_at`, `last_active_at`) |
| `mcp_droits` (`famille`, `accorde_par`, `accorde_le`) | `mcp_grants` (`family`, `granted_by`, `granted_at`) |
| `mcp_journal` (`outil`, `issue`, `duree_ms`, `cree_le`) | `mcp_calls` (`tool`, `outcome`, `duration_ms`, `created_at`) |
| `mcp_autorise`, `mcp_inscrire_compte`, `mcp_etat_compte`, `mcp_journaliser` | `mcp_is_allowed`, `mcp_register_account`, `mcp_account_state`, `mcp_log_call` |
| `mcp_comptes_liste`, `mcp_compte`, `mcp_poser_droits`, `mcp_journal_liste` | `mcp_list_accounts`, `mcp_account`, `mcp_set_grants`, `mcp_list_calls` |

- **Valeurs** : familles `affaires`→`cards`, `recettes`→`revenues`, `temps`→`time`, `objectifs`→`goals`, `messagerie`→`mail` (les autres inchangées) ; actions `consulter`→`read`, `ajouter`→`create`, `modifier`→`update`,
  `supprimer`→`delete` ; issues `refus_matrice`→`matrix_denied`, `refus_crm`→`crm_denied`, `erreur`→`error`, `trop_volumineux`→`too_large`.
- **Le journal des appels est en ajout seul** : la conversion de `outcome` suspend ses déclencheurs le temps de la transaction (la seule écriture permise), puis **les repose** — leur argument est le nom de la colonne de date, `created_at` désormais.
- **Reprises** : `public.plateforme_utilisateurs` (la dernière activité au connecteur) et `app.purge_audit_logs` (la purge du journal des appels), la référence au registre seule changeant.
- **Inchangés** (lots suivants) : les codes d'erreur, le geste `mcp_droits_poses` de `plateforme_journal` et son détail, la clé de réponse `connecteur_derniere_activite`.
- **Preuves** : pgTAP `0193_connecteur_mcp_anglais` (41 assertions) et `0085` ; la conversion, sur une copie jetable posée dans l'ancien état.
- **Retour arrière** : `supabase/rollback/0208_connecteur_mcp_anglais.inverse.sql` (hors du runner), avec le service `mcp` et la webapp précédents.

### Migration `0207` — `CRM-166` T1 : l'assistant de l'inbox, trois fonctions de lecture (`0207_assistant_inbox.sql` ; spécifiée le 2026-11-25, avant le code)

`docs/SPEC-ia.md` §17.3, §17.6 ; décisions 994 et 997. **Aucune table, aucune colonne, aucune écriture** : le plan n'est conservé nulle part.

- **`public.inbox_assistant_threads(p_scope jsonb)`** `returns table (workspace_id, thread_key)`, `SECURITY DEFINER`, `search_path` vide, `stable` : les clés des fils
  d'une portée, du plus récent au plus ancien, **51 au plus** ; passe par `app.inbox_scope_messages` (§32.2), donc ne rend que ce que l'appelant voit.
- **`public.inbox_assistant_messages(p_scope jsonb)`** `returns table (workspace_id, thread_key, message_id, subject, from_name, from_address, received_at, body_text,
  body_html)`, mêmes réglages : par fil, le message **reçu** le plus récent (à défaut le plus récent), **50 fils au plus** (`too_many_threads`, 22023). Aucune pièce jointe, aucun destinataire.
- **`public.inbox_assistant_context(p_workspace_id uuid)`** `returns jsonb`, **`SECURITY INVOKER`**, `stable` : `labels` (les pastilles non archivées de l'espace), `cards` (100 au plus, les plus
  récemment modifiées, hors corbeille, lues sous la RLS), `members` (hors l'appelant). `workspace_not_member` (42501) si l'espace n'est pas le sien.
- Les trois : `execute` à `authenticated`, rien à `anon`.
- **Preuves** : pgTAP `0192_assistant_inbox` (16 assertions) ; API `e2e/api/ia-inbox.spec.ts`.
- **Retour arrière** : `drop function` des trois fonctions.

### Migration `0149` — l'identité de service ne s'emprunte plus (INC-335, décision 805 ; livrée en développement le 2026-11-02)

`docs/SPEC-mail-subsystem.md` §14.2 et §19.4 ; `docs/SPEC-modeles-emails.md` §12.4 et §12.7. **`queue_outbound_email`**
(définition de `0109`) et **`armer_sequence_relance`** (définition de `0119`) sont redéfinies à l'identique, hormis leur
règle d'emprunt : « la sienne, et elle seule ». L'identité de service y rend `identity_not_available` (`42501`),
administrateur compris ; elle ne sert plus qu'aux envois automatiques (`app.envoyer_digests`, inchangée).
**`card_sequence_enrollments_motif_borne`** admet une cinquième fin, `identity_withdrawn`. **Données** : les inscriptions
actives armées avec une identité de service sont fermées sous ce motif, `closed_at = now()` ; aucune autre ligne ne
change. Idempotente. **Retrait** : rejouer les deux fonctions de `0109` et de `0119`. Les inscriptions fermées ne se
rouvrent pas (§12.7 de `docs/SPEC-modeles-emails.md`) : on les réarme. La contrainte élargie peut rester ; la resserrer
exige qu'aucune ligne ne porte `identity_withdrawn`.

### Migration `0084` — l'acceptation et le contrôle en base (`CRM-097` T2, écrite le 2026-10-02 avant le code)

`docs/SPEC-ia.md` §12, décision 618. Aucune table ne naît ; trois objets changent ou s'ajoutent :

- **`app.defauts_proposition_ia(p_workspace uuid, p_proposition jsonb) returns jsonb`** — `stable`,
  `security invoker` : les défauts d'une proposition `version: 1`, lus contre le catalogue de nœuds de
  l'espace ; lève `22023` « proposition mal formée » sur une forme invalide (§12.1 de la spécification).
- **`app.suggestions_ia_revisions_avant_creation`** révisé : il écrit `defauts` par la fonction ci-dessus pour
  toute révision, et refuse une `correction` pendant une génération en vol (`P0001`). Le privilège `insert`
  de la colonne `defauts` est **retiré** à `authenticated`.
- **`public.accepter_suggestion_ia(p_suggestion uuid) returns uuid`** — `security definer`, `search_path`
  vide, vérifications écrites à la main (§12.3 de la spécification) ; crée le workflow, ses nœuds de
  catalogue, étapes, transitions, champs, règles et exigences, puis passe la suggestion `acceptee` avec
  `workflow_cree_id`. Exécutable par `authenticated` seulement. « Introuvable » se lève en `PT404` — PostgREST
  rend HTTP 500 pour `P0002`.
- **Les deux triggers de gel** (`app.suggestions_ia_avant_maj`, `app.suggestions_ia_revisions_refuser_mutation`)
  laissent passer l'**effacement** des liens `on delete set null` — workflow créé, version de retour, auteur,
  décideur — et rien d'autre : sans cela, un workflow créé par une acceptation ou un profil ne se supprimaient
  plus (défaut de `0083`, décision 618).

### Migration `0085` — supprimer un espace entier (INC-268, décision 619, écrite le 2026-10-03)

Huit clés étrangères étaient `ON DELETE RESTRICT` : `workflow_steps → workflow_nodes_catalog`, `channels → workflows`,
`card_costs → budgets` et `→ budget_occurrences`, `mail_sequence_steps → mail_templates` (deux clés),
`card_sequence_enrollments → mail_sequences` et `→ mail_outbound_identities`. Contrôlé au fil de la cascade, `RESTRICT`
bloquait la suppression d'un espace qui porte un workflow. Elles sont désormais **`ON DELETE NO ACTION DEFERRABLE
INITIALLY IMMEDIATE`** : une suppression **directe** de l'objet visé reste refusée en `23503`, à la fin de l'ordre ; un
déclencheur `BEFORE DELETE` sur `workspaces` (`app.workspaces_avant_suppression`) ajourne leur contrôle à la validation
de la seule transaction qui supprime un espace, quand la cascade a tout emporté. Les mentions « `on delete restrict` »
des spécifications antérieures gardent leur sens — le refus d'une suppression directe — et s'entendent ainsi.

### Migration `0086` — suggérer dans un workflow existant (`CRM-097` T3, décision 620, écrite le 2026-10-03)

`docs/SPEC-ia.md` §13. Aucune table, aucune colonne, aucune donnée ne change ; des fonctions s'ajoutent ou changent :

- **`app.proposition_ia_bien_formee`** admet la clé facultative `remappages`, tableau de `{de, vers}`.
- **`app.defauts_proposition_ia(p_workspace uuid, p_proposition jsonb, p_workflow uuid default null)`** remplace la
  version à deux arguments de `0084` (retirée) : le workflow ciblé, `null` pour une création, ajoute les cinq codes
  d'une modification (`type_non_modifiable`, `remappage_requis`, `remappage_origine_inconnue`,
  `remappage_cible_absente`, `remappage_en_double`) ; pour une modification, un libellé de transition vide n'est
  plus un défaut (`transition_sans_libelle`) mais l'absence de libellé propre. Le trigger des révisions lui passe le
  `workflow_id` de la suggestion.
- **`app.appliquer_composition(p_workflow_id, p_workspace_id, p_doc, p_overrides) returns jsonb`** — le cœur de la
  restauration (`0042`, écritures 2 à 10 du §7 ter.13.7 du moteur) ; il rend les compteurs.
  **`public.restore_workflow_version`** est redéfinie pour l'appeler, sans autre changement. **Un seul changement
  au cœur, INC-270** : les étapes rétablies sont posées AVANT le déplacement des affaires, qui peuvent donc les
  viser ; `workflow_steps_workflow_id_node_id_key` devient ajournable pour cela, et le cœur la revérifie dès les
  étapes retirées supprimées.
- **`public.proposition_du_workflow(uuid)`** et **`public.occupation_du_workflow(uuid)`** — `stable`, `security
  invoker`, exécutables par `authenticated` et `service_role` : la composition vivante au format d'une proposition
  (`null` si le workflow n'est pas lisible) et `{clé d'étape : nombre d'affaires}`, archivées et en corbeille
  comprises.
- **`app.document_cible_ia(p_workflow uuid, p_proposition jsonb)`** — la cible traduite en document de composition :
  un objet conservé garde son identifiant, un objet nouveau en reçoit un.
- **`public.accepter_suggestion_ia`** accepte une modification : refus « workflow archive » (`P0001`) et « workflow
  modifie » (`PT409`) ; point de retour publié sauf si la dernière version photographie déjà la composition
  vivante ; nœuds proposés au catalogue ; étapes nouvelles posées ; cœur appliqué ; renommage ;
  `version_retour_id` renseigné.

### Migration `0102` — le générateur connaît l'affaire et le catalogue (`CRM-113` T1, décisions 646 et 677 ; livrée en développement le 2026-10-24)

`docs/SPEC-ia.md` §14. Aucune table, aucune colonne, aucune donnée ne change ; deux fonctions s'ajoutent, cinq changent :

- **`app.reserved_native_fields() returns table (key text, native_field text)`** — `immutable`, exécutable par
  `authenticated` et `service_role` : les trente-cinq clés de champ réservées aux dix informations natives de l'affaire
  (`title`, `description`, `owner`, `amount`, `currency`, `probability`, `next_action`, `next_action_at`, `contacts`,
  `organization`). Une donnée statique du produit, révisée par migration.
- **`app.ai_step_overrides(p_node uuid, p_step jsonb, p_label text, p_probability numeric, p_conserved boolean) returns
  jsonb`** — la règle d'écriture du §14.3 : rend `{label_override, probability_override}` d'une étape contre son nœud ;
  une valeur différente surcharge, une valeur égale (texte sans espaces de bord, casse comprise ; nombre en valeur) rend
  `null`, une clé absente garde la surcharge vivante d'une étape conservée. Fermée à `anon` et `authenticated`.
- **`app.proposition_ia_bien_formee`** admet `libelle` (texte ou `null`) et `probabilite` (nombre ou `null`) sur une
  étape ; une révision antérieure reste bien formée.
- **`app.defauts_proposition_ia`** relève `step_probability_invalid` (`cle`, après `etape_initiale`) et `native_field`
  (`cle`, `native`, après `champ_en_double`) — ce dernier pour un champ nouveau seulement : un champ vivant du workflow
  ciblé n'est jamais relevé.
- **`public.proposition_du_workflow`** rend, pour chaque étape, `libelle` et `probabilite` effectifs (surcharge, sinon
  nœud).
- **`app.document_cible_ia`** (modification) et **`public.accepter_suggestion_ia`** (création) écrivent
  `workflow_steps.label_override` et `probability_override` par `app.ai_step_overrides`.

### Migration `0103` — tout en anglais, la casse ignorée (`CRM-113` T5, décision 679 ; livrée en développement le 2026-10-24)

`docs/SPEC-ia.md` §14.3 à §14.5, révisés par les arbitrages du responsable. **`0102` n'est pas modifiée** : appliquée
aux bases de développement, le registre la refuserait (`docs/DAT.md` §3.2 bis). Aucune table, aucune donnée ne change ;
quatre fonctions de `0102` sont reprises à l'identique, aux seuls changements suivants près :

- **`app.ai_step_overrides`** lit `label` et `probability` sur l'étape. Les libellés se comparent **sans la casse** :
  égal au nœud à la casse près, rien ne surcharge ; une étape conservée dont la surcharge vivante ne diffère du libellé
  proposé que par la casse garde sa surcharge telle quelle.
- **`app.proposition_ia_bien_formee`** admet `label` (texte ou `null`) et `probability` (nombre ou `null`) sur une
  étape, au lieu de `libelle` et `probabilite`.
- **`app.defauts_proposition_ia`** : `step_probability_invalid` lit `probability` (chemin `etapes[i].probability`) et
  rend `{key}` ; `native_field` rend `{key, native}`. Les trente-quatre codes existants gardent `cle` (INC-286).
- **`public.proposition_du_workflow`** rend `label` et `probability` pour chaque étape.

### Migration `0104` — la date de naissance d'une ligne de coût et de recette (`CRM-013`, INC-238, décision 687 ; livrée en développement le 2026-10-25)

`docs/SPEC-permissions-rls.md` §4.4.7. Aucune table, aucune donnée ne change : seuls des **privilèges**.
`authenticated` perd `INSERT` et `UPDATE` sur `created_at` et `updated_at` de **`card_costs`** et de **`card_revenues`** —
privilège de table retiré, colonnes ouvertes énumérées (forme du §4.3 de la même spécification) :

- `card_costs` : `id`, `card_id`, `budget_id`, `occurrence_id`, `label`, `estimated_cost`, `actual_cost`, `created_by`,
  `settled_at`, `settled_by` ;
- `card_revenues` : `id`, `card_id`, `label`, `estimated_amount`, `actual_amount`, `settled_at`, `settled_by`,
  `position`, `created_by`.

Une écriture qui nomme l'une des deux dates est refusée en bloc (`403`, `42501`). `SELECT` et `DELETE` restent de table ;
`service_role` garde tout (le seed antidate par lui). **Une colonne ajoutée plus tard à l'une de ces tables naît fermée
à l'écriture** : la migration qui l'ajoute doit l'ouvrir nommément. **Dépendance d'ordre** : `0051` et `0095` posent le
privilège de table ; rejouées seules, elles rouvrent les deux dates, et la `0104` doit les suivre.

### Migration `0105` — lu / non lu dans l'inbox (`CRM-057` tranche 2, décisions 715 et 716 ; livrée en développement le 2026-10-26)

`docs/SPEC-mail-subsystem.md` §18 bis.3. La table **`mail_message_reads`**, sa politique de lecture, les deux fonctions
de marquage, la colonne calculée `is_read`, et `inbox_arborescence()` **retirée puis recréée** avec `unread_count`
(son type rendu change ; ses privilèges sont reposés). Aucune donnée existante ne change, et **aucune lecture n'est
fabriquée** : les messages déjà reçus naissent non lus pour tous. **Retrait** : `drop function public.is_read(public.mail_messages),
public.mark_message_unread(uuid), public.mark_messages_read(uuid[])`, `drop table public.mail_message_reads`, puis
`drop function public.inbox_arborescence()` et sa définition de la migration `0028` réappliquée.

### Migrations `0106` et `0107` — copie cachée et pièces jointes à l'envoi (`CRM-058` tranche 2, décisions 719 et 720 ; livrées en développement le 2026-10-26)

`docs/SPEC-mail-subsystem.md` §19 bis.3. **`0106`, sous `postgres`** :
- `mail_outbox.bcc_addrs text[] not null default '{}'` — la copie cachée, écrite dans l'enveloppe SMTP seulement ;
  `mail_messages.bcc_addresses text[] not null default '{}'` — celle d'un message **envoyé**, lisible dans l'affaire ;
- le bucket privé **`mail-outbound-attachments`**, plafonné à 10 Mo par objet ; chemins `<espace>/<personne>/<uuid>/<nom>` ;
- `app.piece_envoi_deposable(text)` et `app.piece_envoi_retirable(text)` — `SECURITY DEFINER`, appelés par les politiques ;
- `public.queue_outbound_email(… , p_bcc text[], p_attachments jsonb)` **retirée puis recréée** : dix refus, dont
  `attachment_not_available`, `too_many_attachments` et `attachments_too_large` (`23514`) ; `mail_outbox.attachments`
  reçoit `[{path, filename, mime_type, size_bytes}]`, relus dans `storage.objects` ;
- `public.reserver_envois` rend `bcc_addrs` et `attachments` ; `public.marquer_envoi_reussi(… , p_pieces jsonb)` archive
  `bcc_addresses` et écrit les lignes de `mail_attachments` (chemin `<affaire>/<envoi>/<empreinte>` dans
  `mail-attachments`, statut de l'analyse) ;
- `public.depots_envoi_abandonnes(interval)` — réservée à `service_role`, la liste des dépôts à effacer par l'API de stockage.

**`0107`, sous `supabase_admin`** (patron de la migration 29) : trois politiques sur `storage.objects`, toutes bornées au
bucket `mail-outbound-attachments` — dépôt dans son dossier, lecture et retrait de ses propres dépôts (le retrait refusé
une fois l'objet cité par la file). **Retrait** : supprimer les trois politiques ; puis `drop function
public.depots_envoi_abandonnes(interval), app.piece_envoi_retirable(text), app.piece_envoi_deposable(text)`, recréer
`queue_outbound_email`, `reserver_envois` et `marquer_envoi_reussi` sous leur définition des migrations 60 et 30, retirer
les deux colonnes, puis vider et supprimer le bucket par l'API de stockage.

### Migration `0108` — la table des rattachements et la reprise (`CRM-111` T2.1, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §3.1, §10, §14. Crée **`card_placements`** (§5 ci-dessus), y reprend **un rattachement par
affaire**, corbeille comprise, aux valeurs exactes de ses treize colonnes de rattachement, pose le miroir
`card_placements_mirror_insert` / `card_placements_mirror_update` sur `cards`, la fonction `app.readable_channel_ids()` et
la politique de lecture. **Aucune colonne ne quitte `cards`, aucune politique de `cards` ne change, aucun appelant ne
change.** Idempotente : la reprise n'insère que les affaires sans rattachement. **Retrait, sans perte** (`cards` porte
toujours tout) : `drop trigger card_placements_mirror_insert on public.cards; drop trigger card_placements_mirror_update
on public.cards; drop function app.card_placements_mirror_insert(), app.card_placements_mirror_update(); drop table
public.card_placements;` — `app.readable_channel_ids()` peut rester.

### Migration `0109` — les lectures passent aux rattachements (`CRM-111` T2.2, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §2 bis.1, §3.3, §5, §14. `placement_id` dans **`card_field_values`** (présence par contrainte,
§4 ci-dessus), **`card_sequence_enrollments`** (`NOT NULL`, FK `(placement_id, card_id)`) et **`card_events`** (événements
de rattachement seuls, sans clé), repris pour l'existant et posé par déclencheur (`app.fill_placement_from_card`,
`app.card_events_fill_placement`) ; la reprise de `card_events` est l'exception unique de la décision 670, gardée par
une empreinte. Deux auxiliaires, `app.card_first_placement(card)` et `app.card_has_active_placement(card)`, `STABLE`,
`SECURITY DEFINER`. **Vingt fonctions de lecture** lisent `card_placements`, signatures inchangées : les droits
(`app.can_read_card_pour`, `app.can_write_card`, `public.ecriture_permise`), les lectures métier (`cards_figees`,
`entonnoir_conversion`, `recherche_globale`, `rentabilite_affaires`, `temps_valorise`, `occupation_du_workflow`,
`previsualiser_exigence`, `plan_card_remapping`, `app.defauts_proposition_ia`, le déclencheur
`app.catalogue_refuser_archivage_noeud_occupe`) et la messagerie (`classify_message`, `classer_message_automatiquement`,
`app.card_par_adresse`, `chemin_dossier_card`, `inbox_arborescence`, `rendre_modele_email`, `queue_outbound_email`).
Mesuré avant et après sur copie jetable (`docs/mesures/CRM-111/06-lectures-equivalentes.sql`) : 45 empreintes, sous les
trois rôles du seed, identiques. **Retrait, sans perte** : réappliquer les définitions des vingt fonctions depuis leurs
migrations d'origine, retirer les trois déclencheurs et leurs fonctions, puis les colonnes `placement_id`.

### Migration `0110` — la fondation des écritures par rattachement (`CRM-111` T2.3.0, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §4, §5, §14. La timeline d'un rattachement passe à `card_placements`
(`app.card_placements_write_events`) ; `app.card_events_apres_maj_card` ne garde que la corbeille, et
`card_events_apres_maj_sommeil` est retiré avec sa fonction. Le miroir inverse `app.card_placements_mirror_to_card`.
Le privilège de mise à jour des sept colonnes ouvertes et la politique `card_placements_update` ; la colonne calculée
`ecriture_permise(card_placements)`. **Aucun appelant ne change.** **Retrait** : réappliquer
`app.card_events_apres_maj_card` et `app.card_events_apres_maj_sommeil` de la migration 0042 avec leurs déclencheurs,
retirer les deux déclencheurs et fonctions de cette migration, la politique, le privilège et la colonne calculée. Aucune
donnée n'est touchée.

### Migration `0111` — le sommeil d'un rattachement (`CRM-111` T2.3.1, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §5 ; `docs/SPEC-cards.md` §16.3, §16.4, §16.8. `snooze_card(p_placement uuid, until
timestamptz)` et `wake_card(p_placement uuid)` remplacent les formes par affaire, **supprimées** (décision 661), et
rendent `public.card_placements` ; mêmes gardes, même ordre, mêmes messages, `SECURITY DEFINER`, `search_path` vide,
exécutables par `authenticated` et `service_role`. **Retrait** : supprimer les deux fonctions et réappliquer celles de la
migration `0044`, avec les appelants d'avant.

### Migration `0112` — les colonnes ouvertes s'écrivent sur le rattachement (`CRM-111` T2.3.2, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §3.2, §4, §5. `revoke update (owner_id, amount, probability_override, next_action,
next_action_at, position, archived_at) on public.cards from authenticated` : ces sept colonnes s'écrivent sur
`card_placements` (T2.3.0) et plus sur l'affaire, qui garde `title`, `description`, `currency` et `deleted_at`.
`service_role` et le propriétaire gardent l'écriture de `cards` ; le miroir la reporte. **Retrait** : `grant update
(owner_id, amount, probability_override, next_action, next_action_at, position, archived_at) on public.cards to
authenticated;`, avec la webapp et l'image `mcp` d'avant.

### Migration `0171` — la santé d'un rattachement sous un seul contrôle de droits (`CRM-142` ; spécifiée et livrée en développement le 2026-11-10)

`docs/SPEC-analytique.md` §13.10, INC-352, décisions 887 et 888. **Aucune table, aucune colonne, aucune politique.**
- **`app.health_context(public.card_placements)`** reprise, même signature et même résultat, **`SECURITY DEFINER`**,
  `search_path` vide : elle relit le rattachement par son identifiant, rend vide s'il est inconnu ou si
  `app.can_read_channel(channel_id)` est faux, puis lit l'étape, le nœud, l'affaire et `app.health_last_contact` sans RLS.
  Le contrôle est sauté pour un appelant qui contourne la RLS (rôle `current_setting('role')`, ou `session_user` hors
  `SET ROLE`, portant `rolbypassrls` ou `rolsuper`), qui lisait déjà tout (décision 890).
- `revoke execute … from public, anon` ; `grant execute … to authenticated, service_role` (inchangé).
- `public.health_momentum`, `public.health_commercial`, `app.health_last_contact` : inchangées, `SECURITY INVOKER`.

**Retrait** : reposer `app.health_context` de la `0134` (`SECURITY INVOKER`). Aucune donnée n'est touchée.

### Migration `0113` — les deux scores de santé d'une affaire (`CRM-066` tranche 4, décisions 723 et 724 ; livrée en développement le 2026-10-26)

`docs/SPEC-analytique.md` §13. **Aucune table, aucune colonne écrite** : deux colonnes calculées de `cards`, à paramètre
anonyme (le patron de `is_read`), `STABLE`, `SECURITY INVOKER` :

- **`public.health_momentum(public.cards) returns jsonb`** — `{score, tier, penalties: [{code, points, days?,
  threshold?}]}` : 100 moins `stale_step` (−30), `next_action_overdue` (−25) ou `next_action_missing` (−15),
  `no_contact_30` (−30) ou `no_contact_14` (−20) ;
- **`public.health_commercial(public.cards) returns jsonb`** — `{score, tier, signals: [{code, weight, value, status?}]}` :
  `probability` 40, `contact_freshness` 25, `next_action_timeliness` 20, `step_age` 15 ; un signal inconnu porte
  `value: null`, `status: "unknown"`, et son poids est réparti ;
- appuis `app.health_tier(integer)` (`healthy` ≥ 70, `watch` 40 à 69, `danger` < 40), `app.health_last_contact(uuid)`
  (activité non retirée ou courrier classé, sous la RLS de l'appelant) et `app.health_context(cards)` (vide pour une affaire
  décidée, archivée ou à la corbeille : les deux scores rendent alors `null`).

**`CRM-111` T2.4** les transporte vers `card_placements` en retirant les colonnes de rattachement de `cards`.
**Retrait** : `drop function public.health_momentum(public.cards), public.health_commercial(public.cards),
app.health_context(public.cards), app.health_last_contact(uuid), app.health_tier(integer)`.

### Migration `0114` — faire avancer un rattachement (`CRM-111` T2.3.3, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §5 ; `docs/SPEC-workflow-engine.md` §5.2, §5.3. `move_card(p_placement uuid, to_step_id
uuid, comment text)` remplace la forme par affaire, **supprimée** (décision 661), et rend `public.card_placements`. Mêmes
six vérifications, même ordre, mêmes messages, portées par le rattachement ; les champs exigés se lisent sur
`card_field_values.placement_id` ; le motif reste un commentaire de l'affaire. **Retrait** : supprimer la fonction et
réappliquer celle de la migration `0035`, avec les appelants d'avant.

### Migration `0118` — le volet RGPD d'un contact (`CRM-072` T3, décisions 725, 726 et 732 ; livrée en développement le 2026-10-26)

`docs/SPEC-audit.md` §7.

- **`contacts.anonymized_at timestamptz`**, et le déclencheur `BEFORE UPDATE` `contacts_refuse_after_anonymization` :
  `P0001 contact_anonymized` sur toute modification d'un contact anonymisé, propriétaire compris, sauf la seule mise à
  `null` d'`organization_id` par l'action de sa clé étrangère.
- **`public.export_contact(p_contact uuid) returns jsonb`** et **`public.anonymize_contact(p_contact uuid, p_confirmation
  text) returns void`** : `SECURITY DEFINER`, garde `app.contact_rgpd_guard` (`P0002 contact_not_found` hors de l'espace
  de l'appelant, `42501 reserved_to_admins` pour qui ne l'administre pas), `EXECUTE` à `authenticated` seul. L'export
  rend l'objet `p2enjoy-crm/contact-export/1` ; l'anonymisation exige le nom exact (`22023 confirmation_mismatch`) et
  laisse les messages intacts (R1, option A). Les deux s'inscrivent au journal d'audit, sans nom (`entity_label` nul).
- Appuis : `app.contact_rgpd_guard(uuid)`, `app.address_matches(text, text)`.

**Retrait** : `drop function public.export_contact(uuid), public.anonymize_contact(uuid, text),
app.contact_rgpd_guard(uuid), app.address_matches(text, text)` ; supprimer le déclencheur et
`app.contacts_refuse_after_anonymization()`. La colonne `anonymized_at` reste : une anonymisation ne se défait pas.

### Migration `0115` — le journal d'audit en base (`CRM-072` T1, décisions 725 à 727 ; livrée en développement le 2026-10-26)

`docs/SPEC-audit.md` §3 à §6.

- **`public.audit_log`** : `id bigint` identité, `workspace_id uuid` non nul **sans clé étrangère** (l'entrée survit à
  l'espace et la purge l'efface), `actor_id uuid` FK `profiles` `on delete set null`, `family`, `action`, `entity_type`
  (trois listes fermées), `entity_id uuid`, `entity_label text` (toujours nul pour un contact, contrainte
  `audit_log_contact_sans_libelle`), `details jsonb`, `occurred_at timestamptz`. Index `(workspace_id, id desc)` et
  `(occurred_at)`.
- **Droits** : RLS, politique unique `audit_log_select_admin` (`app.is_workspace_admin`) ; `SELECT` à `authenticated`
  et `service_role`, aucune écriture pour aucun rôle applicatif.
- **Ajout seul** : `app.journal_refuse_change(date, acteur)`, déclencheurs `BEFORE UPDATE OR DELETE` et `BEFORE
  TRUNCATE` sur `audit_log`, `plateforme_journal` et `mcp_journal` — `P0001 audit_log_immutable`, propriétaire compris,
  sauf l'acteur seul passé à `null` et la suppression d'une entrée de plus d'un an sous `app.audit_purge = on`.
- **Écrivain** : `app.audit_record(...)`, `SECURITY DEFINER`, fermé à tous ; la famille est déduite par
  `app.audit_family`. Déclencheurs `AFTER` : `workspace_members`, `workspace_invitations`, `track_members`,
  `channel_members` (droits) ; `workspaces`, `tracks`, `channels`, `workflows`, `workflow_versions`, `workflow_steps`,
  `workflow_transitions`, `workflow_transition_required_fields`, `workflow_nodes_catalog`, `form_fields`,
  `form_field_rules`, `mail_inbound_accounts`, `mail_outbound_identities` (configuration) ; `cards`, `tracks`,
  `channels`, `card_comments`, `card_activities`, `contacts`, `organizations` (effacements) ; `sso_sessions`
  (connexions).
- **Rétention** : `app.purge_audit_logs()`, tâche `p2enjoy-purge-journaux` (`17 3 * * *`) ; geste `logs_purged` ajouté à
  `plateforme_journal_geste_check`.

**Retrait** : `select cron.unschedule('p2enjoy-purge-journaux')` ; supprimer les déclencheurs `*_audit*` et
`*_refuse_change` / `*_refuse_truncate`, puis `drop table public.audit_log` et les fonctions `app.audit_*`,
`app.journal_refuse_change`, `app.purge_audit_logs` ; remettre la liste fermée de `plateforme_journal` sans
`logs_purged`.

### Migration `0116` — la couleur d'un channel (`CRM-116` T2, décision 729 ; livrée en développement le 2026-10-26)

`docs/SPEC-administration-arborescence.md` §14 ; `docs/SPEC-channels.md` §2.1. `channels.color`, `text` non nul, défaut
`'neutral'`, contrainte `channels_color_check` aux cinq jetons de `tracks.color`. Les lignes existantes prennent le défaut :
aucune donnée n'est réécrite. **Le privilège de mise à jour est accordé colonne par colonne** depuis la migration `0037` :
la migration ajoute donc `grant update (color) on public.channels to authenticated`, sans quoi même l'administrateur
serait refusé (`42501`). Aucune politique n'est touchée : l'écriture reste réservée à l'administrateur de l'espace par les
politiques existantes de `channels` (pgTAP `0112`, preuve d'API C1 à C5). **Retrait** :
`revoke update (color) on public.channels from authenticated;` puis `alter table public.channels drop column color;` (la
contrainte part avec la colonne), avec la webapp d'avant — une webapp postérieure lit `color` et verrait sa lecture des
channels refusée (`42703`).

### Migration `0117` — changer de channel un rattachement (`CRM-111` T2.3.4, décisions 705 et 731 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §5 ; `docs/SPEC-workflow-engine.md` §6.2, §6.4. `move_card_to_channel(p_placement uuid,
to_channel_id uuid, to_step_id uuid, discard_field_values boolean)` remplace la forme par affaire, **supprimée** (décision
661), et rend `public.card_placements`. Mêmes huit vérifications, même ordre, mêmes messages, portées par le
rattachement, plus `already_attached` après `same_channel` ; les réponses supprimées sont celles du rattachement
(`card_field_values.placement_id`), avant l'écriture ; channel, workflow, étape et position s'écrivent sur
`card_placements` en une instruction, et le miroir les reporte sur `cards`. **Retrait** : supprimer la fonction et
réappliquer celle de la migration `0017`, avec les appelants d'avant.

### Migration `0119` — armer une cadence sur un rattachement (`CRM-111` T2.3.5, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §5, §7 ; `docs/SPEC-modeles-emails.md` §12.4, §12.9. `armer_sequence_relance(p_placement
uuid, p_sequence_id uuid, p_identity_id uuid)` remplace la forme par affaire, **supprimée** (décision 661) ; mêmes huit
refus, l'écriture, le figement et l'unicité jugés sur le rattachement ; l'inscription porte `placement_id`. L'index
`card_sequence_enrollments_active_unique` passe de `card_id` à `placement_id` (une cadence active par rattachement).
`app.executer_sequences_relance` juge l'inéligibilité par le rattachement inscrit. **Retrait** : supprimer la fonction,
réappliquer celle de la migration `0060`, l'index sur `card_id` et l'exécuteur de la `0060`, avec la webapp d'avant.

### Migration `0120` — la rétention et la corbeille personnelle (`CRM-077` dixième tranche, décisions 707, 734 et 735 ; livrée en développement le 2026-10-26)

`docs/SPEC-corbeille.md` §8 ; `docs/SPEC-audit.md` §4.6.

- **La date de corbeille est posée par le serveur** : `app.corbeille_avant_ecriture()` (déclencheurs `tracks_corbeille`,
  `channels_corbeille`, `cards_corbeille`) pose `deleted_at := now()` quand la ligne entre en corbeille, à l'insertion
  comme à la mise à jour, et fige la date avec l'auteur tant qu'elle y reste. La porte étroite d'INC-076 est inchangée.
- **`app.trash_retention() returns interval`** (`30 days`, l'unique endroit où la durée est écrite) et
  **`public.trash_retention_days() returns integer`**, `SECURITY INVOKER`, `EXECUTE` à `authenticated` et `service_role`.
- **`app.purge_trash() returns integer`**, `SECURITY DEFINER`, fermée à tous, tâche pg_cron **`p2enjoy-purge-corbeille`**
  (`29 3 * * *`). Tracks, puis channels, puis affaires dont `deleted_at < now() - app.trash_retention()` : énumération,
  entrée `audit_log` `purged` (famille `retention`), destruction ; les déclencheurs de la `0115` écrivent ensuite les
  `destroyed`. Chaque objet est atomique : les affaires d'un track partent avant lui, et un objet refusé
  (`foreign_key_violation`, INC-316) reste en corbeille sans rien journaliser. Appuis fermés : `app.trash_enumerate_cards(uuid[])`, `app.trash_move_time_entries(uuid[], uuid[], uuid,
  uuid)`.
- **Les saisies de temps sont reportées** (Q1, option B) : avant la destruction d'une affaire, sur son channel ; d'un
  channel, sur son track ; fusionnées avec une saisie existante de la même personne le même jour sur la cible parente.
  `app.saisies_temps_auteur()` admet ce changement de cible sous `app.trash_purge = on` seulement, les autres colonnes
  inchangées.
- **Les politiques de lecture** `cards_lecture`, `channels_lecture_membre`, `tracks_lecture_membre` gagnent la condition
  `deleted_at is null or app.is_workspace_admin(workspace_id) or deleted_by = auth.uid()` ; une ligne vivante garde sa
  règle.

**Retrait** : `select cron.unschedule('p2enjoy-purge-corbeille')` ; `drop function app.purge_trash(),
app.trash_enumerate_cards(uuid[]), app.trash_move_time_entries(uuid[], uuid[], uuid, uuid),
public.trash_retention_days(), app.trash_retention()` ; réappliquer `app.corbeille_avant_ecriture()` de la `0037`,
`app.saisies_temps_auteur()` de la `0087` et les trois politiques de lecture d'avant (`cards_lecture` de la `0011`,
`channels_lecture_membre` de la `0010`, `tracks_lecture_membre` de la `0034`), avec la webapp d'avant. **Ce qui a été purgé ne se
restaure pas.**

### Migration `0123` — réaffecter les dépenses qui bloquent l'effacement d'un track (`CRM-077` onzième tranche, INC-316, décisions 741 à 743 ; livrée en développement le 2026-10-26)

`docs/SPEC-corbeille.md` §9.

- **`public.trash_blocking_costs(p_track uuid)`** rend les lignes de `card_costs` dont le budget appartient au track en
  corbeille et dont l'affaire n'est pas détruite avec lui (`cards.channel_id` hors des channels du track) : ligne,
  affaire, budget et occurrence avec leur état de clôture, devise. Zéro ligne pour un track vivant.
- **`public.reassign_trashed_track_cost(p_cost uuid, p_budget uuid, p_occurrence uuid default null)`** : refus dans
  l'ordre `P0002 cost_not_found`, `42501 reserved_to_admins`, `P0001 cost_not_blocking`, `P0002 budget_not_found`,
  `22023 same_track`, `22023 target_in_trash`, `22023 currency_mismatch`, puis les règles des coûts inchangées (`23514`,
  point (d) intact, décision 743).
- Les deux `SECURITY DEFINER`, `EXECUTE` à `authenticated` seul ; appui fermé `app.trash_track_guard(uuid)`. **Aucune
  table, aucun déclencheur, aucune politique touchés.**

**Retrait** : `drop function public.reassign_trashed_track_cost(uuid, uuid, uuid), public.trash_blocking_costs(uuid),
app.trash_track_guard(uuid)`, avec la webapp d'avant. Aucune donnée n'est à reprendre : une ligne réaffectée garde son
nouveau budget.

### Migration `0121` — les valeurs de bloc appartiennent au rattachement (`CRM-111` T2.3.6, décision 705 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §3.3, §4. `card_field_values.placement_id` `NOT NULL` (la contrainte d'attente
`card_field_values_placement_present` est retirée) ; clé primaire `(placement_id, field_id)` ; la charnière
`(card_id, workflow_id) → cards` remplacée par `card_field_values_placement_workflow_fk` `(placement_id, workflow_id) →
card_placements (id, workflow_id)` ; index `card_field_values_card_idx` ; les trois politiques jugent le rattachement
(lecture par `app.readable_channel_ids()`, écriture par `app.can_write_channel` de son channel) ;
`previsualiser_exigence` lit les valeurs du rattachement. **Retrait** : rendre la clé et la charnière par affaire, les
politiques par `app.can_read_card` / `app.can_write_card`, la contrainte d'attente et la prévisualisation de la `0109`,
avec la webapp et l'image `mcp` d'avant.

### Migration `0122` — les remappages portent sur les rattachements (`CRM-111` T2.3.7, décisions 705 et 738 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §5 ; `docs/SPEC-change-channel-workflow.md` §1. `change_channel_workflow` verrouille, compte,
efface et remappe les rattachements du channel, et rend `SETOF public.card_placements` (au lieu de `SETOF public.cards`) ;
`app.appliquer_composition` remappe les rattachements ; `card_placements_channel_workflow_fk` passe `DEFERRABLE
INITIALLY IMMEDIATE`. **Retrait** : réappliquer `change_channel_workflow` de la `0020`, `app.appliquer_composition` de la
`0086`, et rendre la clé `INITIALLY DEFERRED`.

### Migration `0124` — le seed écrit les rattachements par la clé de service (`CRM-111` T2.4.3, décision 746 ; livrée en développement le 2026-10-26)

`docs/SPEC-rattachements.md` §12. `service_role` reçoit `INSERT` sur `card_placements` et `UPDATE` sur les colonnes que le
seed pose par upsert (`id`, `workspace_id`, `card_id`, `channel_id`, `workflow_id`, `current_step_id`, `position`,
`owner_id`, `amount`, `probability_override`, `next_action`, `next_action_at`, `entered_step_at`, `snoozed_until`,
`archived_at`, `created_by`) — ni `DELETE`, ni `health_score`, `created_at`, `updated_at`. Les privilèges d'`anon` et
d'`authenticated` ne changent pas. **Retrait** : `revoke insert, update on public.card_placements from service_role`.


### Migration `0125` — les checklists (`CRM-068` T1, décisions 747 à 749 ; livrée en développement le 2026-10-26)

`docs/SPEC-checklists.md` §3.

- **`public.workflow_step_checklist_items`** (`id`, `workspace_id`, `workflow_id`, `step_id`, `label`, `position`,
  `archived_at`, auteur et dates) : les points d'une étape, `(step_id, workflow_id) → workflow_steps` en cascade ; lus par
  les membres, écrits par l'administrateur.
- **`public.card_checklist_items`** (`id`, `workspace_id`, `card_id`, `placement_id`, `step_item_id`, `label`, `position`,
  `checked`, `checked_at`, `checked_by`, auteur et dates) : un point **libre** (`placement_id` nul, suit l'affaire) ou
  **d'étape** (suit son rattachement, comme une valeur de champ) ; `UNIQUE (placement_id, step_item_id)`. Le client
  n'écrit que `label`, `position` et `checked` (privilèges de colonne) ; `checked_at` et `checked_by` sont posés par
  `app.card_checklist_items_before` ; un point d'étape ne se renomme ni ne se retire (`P0001 step_item_locked`, et la
  politique de suppression ne voit que les points libres).
- **`public.workflow_transition_required_checklist_items`** (`transition_id`, `step_item_id`) : les points exigés par une
  transition, de son étape de départ seulement (`22023 checklist_item_not_from_source_step`) ; lus par les membres, écrits
  par l'administrateur.
- **Déclencheurs** : `card_placements_add_step_items` (après insertion ou changement d'étape d'un rattachement, ajoute les
  points actifs de l'étape, sans doublon) ; `card_checklist_items_event` (un cochage écrit `checklist_checked` ou
  `checklist_unchecked` dans `card_events`, au niveau de l'affaire) ; `card_events_type_check` gagne ces deux types.

**Retrait** : `drop table public.workflow_transition_required_checklist_items, public.card_checklist_items,
public.workflow_step_checklist_items` ; `drop trigger card_placements_add_step_items on public.card_placements` ; les
fonctions `app.checklist_requirement_guard`, `app.card_checklist_items_before`, `app.card_checklist_items_refuse_delete`,
`app.card_checklist_items_event`, `app.card_placements_add_step_items` ; `card_events_type_check` sans les deux types,
après avoir supprimé leurs événements (`delete from public.card_events where type like 'checklist%'` sous suspension de
`card_events_refuser_maj`, qui ne refuse que la modification). Les points cochés sont perdus.
## 9 quater. Temps et coût du personnel — `CRM-098`, et réels multiples — `CRM-099` (écrits le 2026-10-11, avant le code)


### Migration `0128` — une transition exige des points de checklist cochés (`CRM-068` T2, décisions 747 à 749 ; livrée en développement le 2026-10-26)

`docs/SPEC-checklists.md` §3.4 ; `docs/SPEC-workflow-engine.md` §5.3. `public.move_card(p_placement, to_step_id, comment)`
reprise **à l'identique** de sa définition en base, plus l'étape 6 bis : après les champs exigés, les points que
`workflow_transition_required_checklist_items` attache à la transition doivent être cochés sur le rattachement, sinon
`P0001 checklist_incomplete`, `DETAIL` = tableau JSON des libellés manquants. Droits inchangés. *Numérotée 0128 et non 0126 :
la 0126 et la 0127 avaient été prises entre-temps par `CRM-117`.* **Retrait** : réappliquer `move_card` de la migration
`0114`, avec la webapp d'avant (qui ignore ce refus et le rendrait « refus inconnu »).

### Migration `0130` — le workflow par défaut en une transaction, et la garde d'archivage (`CRM-118` T1.b, décisions 758 et 760 ; livrée en développement le 2026-10-27)

`docs/SPEC-workflow-engine.md` §7 quinquies.1. **`public.set_default_workflow(p_workflow uuid) returns public.workflows`**,
`security invoker`, `search_path` vide, `EXECUTE` à `authenticated` seul : refus nommés `authentification requise`
(`42501`), `workflow introuvable` (`P0002`), `reserve aux administrateurs` (`42501`), `workflow archive` et `workflow non
global` (`P0001`) ; éteint l'ancien défaut puis allume le nouveau, dans la même transaction ; le défaut déjà en place
rend sa ligne sans écrire. **`app.workflows_garder_archivage()`**, déclencheur `BEFORE UPDATE OF archived_at` sur
`workflows`, au seul passage de `NULL` à une date : `workflow_in_use : <n> channel(s)` si un channel hors corbeille
(archivé compris) l'emploie, `workflow_is_default` s'il est le défaut (`P0001`) ; `SECURITY DEFINER` pour compter les
channels que les droits fins cachent. Rétablir n'est jamais refusé. Trois suites pgTAP antérieures (`0022`, `0037`,
`0111`) posent l'état « workflow archivé employé » garde suspendue, le temps de leur transaction. **Retrait** : supprimer le
déclencheur, sa fonction et `set_default_workflow`.
### Migration `0152` — les champs communs de portée espace, en base (`CRM-112` T1 ; décisions 642, 658, 664 et 665 ; livrée en développement le 2026-11-02)

`docs/SPEC-champs-communs.md` §3, §4. **`public.card_common_fields`** (`id`, `workspace_id`, `key` — forme
`^[a-z0-9]+(-[a-z0-9]+)*$`, unique par espace, archivés compris, **non modifiable** —, `label`, `type` — les quinze types de
`form_fields` —, `options` — mêmes contraintes —, `help_text`, `is_listed`, `position` attribuée en fin de liste,
`archived_at`, dates) ; `UNIQUE (id, workspace_id)`. **`public.card_common_field_values`** (`card_id`, `field_id`,
`workspace_id`, `value`, `updated_by` posé par la base, dates) ; clé primaire `(card_id, field_id)` ; **deux clés
composites par `workspace_id`**, vers `cards` et vers `card_common_fields` : une valeur ne répond qu'à un champ de l'espace de
son affaire. **`app.validate_field_value(type, options, clé, valeur, espace)`** : la validation par type, extraite
d'`app.valider_valeur_champ`, qui garde sa signature et délègue ; la clé est un paramètre de plus que la proposition du
§3.3, car chaque refus la nomme. **Politiques** : `card_common_fields_select_member`, `card_common_fields_insert_admin`,
`card_common_fields_update_admin`, `card_common_field_values_select` (`app.can_read_card`), `card_common_field_values_insert`
et `card_common_field_values_update` (`app.can_write_card`). **Privilèges** : aucune suppression ; ni la clé ni le type ne se
modifient. **Retrait** : retirer les deux tables et `app.validate_field_value`, en reposant le corps
d'`app.valider_valeur_champ` de la migration `0131`.

### Migration `0151` — la relève date `last_sync_at`, et le droit de tester une connexion (`CRM-127` T2, décision 816 ; livrée en développement le 2026-11-02)

`docs/SPEC-mail-subsystem.md` §23.2, §23.3 ; INC-340. Deux fonctions ; **aucune table, aucune colonne, aucune donnée.**
**`public.mail_inbound_account_record_sync(uuid) returns timestamptz`**, `security definer`, exécutable par le seul
`service_role` : pose `last_sync_at = now()` sur le compte relevé et rend la valeur ; un compte inconnu est refusé par
`app.raise_http_error(404, 'account_not_found')` (`CRM-120`). `mail-sync` l'appelle à la fin de chaque relève allée au bout.
**`public.authorize_mail_connection_test(text, uuid) returns void`**, `security definer`, exécutable par `authenticated`
et `service_role`, jamais `anon` : décide si l'appelant peut tester la connexion d'un compte entrant (`inbound`) ou d'une
identité sortante (`outbound`). Le droit est celui d'écrire la ligne (administrateur de son espace, ou son propriétaire) ;
une ligne absente ou interdite rend le même `404 not_found` ; `invalid_target` (`22023`), `disabled` (`55000`) et
`too_soon` sous 30 s (`P0001`). Elle n'écrit rien. **Retrait** : `drop function public.authorize_mail_connection_test(text,
uuid)` et `drop function public.mail_inbound_account_record_sync(uuid)`, **avec l'image `mail-sync` et la fonction edge
d'avant** : l'image de `main` appelle `mail_inbound_account_record_sync` à chaque relève, et chaque relève échouerait sans
elle.

### Migration `0162` — les mails préparés, et aucun envoi direct sous le jeton du connecteur (`CRM-128` T2, décision 829, INC-341 ; livrée en développement le 2026-11-03)

`docs/SPEC-mails-prepares.md` §3 et §4. **Une table neuve, aucune donnée existante changée.**
- **`public.mail_drafts`** : `id`, `workspace_id` et `card_id` (`on delete cascade`), `identity_id`,
  `in_reply_to_message_id` et `outbox_id` (`on delete set null`), `to_addrs` (1 à 50), `cc_addrs` et `bcc_addrs` (0 à 50),
  `subject` (≤ 998), `body_text` (1 à 100 000), `origin` (`mcp` | `web`), `status` (`pending` | `sent` | `discarded`),
  `created_by` (`profiles`, `on delete cascade`), `created_at`, `updated_at` (`app.set_updated_at`), `sent_at` et
  `discarded_at`, cohérentes avec l'état. Index `(created_by, workspace_id, status, created_at)` et `(card_id, status)`.
  **RLS** : une politique, `mail_drafts_lecture_personne` — `created_by = auth.uid()` et `app.can_read_card(card_id)` ;
  `authenticated` n'a que `SELECT`, `anon` rien, `service_role` tout.
- **`app.via_connector() returns boolean`** : vrai si `auth.jwt()` porte `canal = mcp` ou `iss = p2enjoy-crm/mcp`.
- **`app.refuser_envoi_connecteur()`**, déclencheur `BEFORE INSERT` de `mail_outbox` (`mail_outbox_refuser_connecteur`) et
  de `card_sequence_enrollments` (`card_sequence_enrollments_refuser_connecteur`) : `review_required` (`42501`) sous le
  jeton du connecteur.
- **`public.prepare_email(p_card_id, p_to, p_body_text, p_subject, p_identity_id, p_cc, p_bcc, p_in_reply_to_message_id)
  returns uuid`** — `security definer` ; refus `not_authenticated`, `forbidden`, `card_not_available`,
  `identity_not_available`, `reply_outside_card`, `recipient_required`, `body_required`, `draft_limit_reached` (200 en
  attente par personne et par espace).
- **`public.send_email_draft(p_draft_id, p_identity_id, p_to, p_body_text, p_subject, p_cc, p_bcc, p_attachments) returns
  uuid`** — `security definer`, `execute` à `authenticated` seul ; `review_required` sous le jeton du connecteur, avant
  toute lecture ; `draft_not_found` en 404 (`app.raise_http_error`), `draft_not_pending` ; puis
  `queue_outbound_email` avec le contenu relu, et le mail préparé passe à `sent`.
- **`public.discard_email_draft(p_draft_id) returns void`** — `security definer` ; `draft_not_found` en 404,
  `draft_not_pending`.

**Retrait** : retirer les deux déclencheurs de garde, `public.send_email_draft`, `public.discard_email_draft`,
`public.prepare_email`, `app.refuser_envoi_connecteur`, `app.via_connector`, puis la table — les mails préparés en
attente sont perdus : les lister avant. **Avec l'image `mcp` d'avant `CRM-128` T3** : sans la garde, son `crm_mail_send`
enverrait de nouveau directement.

### Migration `0178` — le quota d'une identité effaçable (`CRM-136` T1, décisions 875, 884 et 885 ; livrée en développement le 2026-11-10)

*Numérotée `0178` au push, premier numéro libre après la `0177` de `CRM-146`. Son test pgTAP prend le `0167`.*

`docs/SPEC-mail-subsystem.md` §25.6. **Une fonction recréée, aucune table, aucune donnée.**
- **`public.upsert_mail_outbound_identity`** gagne un quatorzième paramètre, **`p_daily_quota_set boolean default false`**.
  À faux, rien ne change : `coalesce(p_daily_quota, daily_quota)` conserve le quota, et les appelants existants (seed,
  harnais) ne sont pas touchés. À vrai, `daily_quota = p_daily_quota` tel quel, `NULL` compris — le retour à « aucun
  plafond ». Le corps est celui de la `0058`, la ligne du quota exceptée.
- **Recréée, pas remplacée** : l'ancienne signature à treize paramètres est retirée, pour que PostgREST n'ait pas deux
  surcharges à départager. `execute` à `authenticated` et `service_role`, révoqué à `public` et `anon` ; le commentaire est
  reposé.

**Retour arrière** : retirer la fonction à quatorze paramètres et reposer celle de la `0058`. Aucune donnée n'en dépend ; un
quota déjà remis à `NULL` le reste, ce qui était déjà permis à la création.

### Migration `0177` — le prévisionnel et le réel d'une organisation (`CRM-146` T1, décisions 900, 903 et 908 ; livrée en développement le 2026-11-10)

*Numérotée `0177` au push, premier numéro libre sur `main` ; son pgTAP prend le `0166`.*

`docs/SPEC-recettes.md` §12.3, décisions 900, 903 et 908. **Une fonction, aucune table, aucune colonne, aucune donnée,
aucune politique.** Ré-exécutable : la fonction est retirée avant d'être posée. `public.organization_revenue_totals(p_organization_id uuid default null) returns table
(organization_id uuid, currency text, estimated_total numeric, actual_total numeric, cards integer, shared_cards integer,
revenue_lines integer, lines_without_actual integer)`, `sql`, `stable`, `security invoker`, `search_path` vidé ; `execute`
à `authenticated` et `service_role`, révoqué à `public` et `anon`.
- **Le lien** : `organizations` → `contacts.organization_id` → `card_contacts` → `cards`, affaire **hors corbeille**
  (`deleted_at is null`, la RLS la laissant lire à l'administrateur et à son auteur) ; une affaire une fois par
  organisation.
- **Les sommes** : `card_revenues` de ces affaires, par `cards.currency` ; `actual_total` est la somme des
  `actual_amount` non nuls, nulle s'il n'y en a aucun ; `lines_without_actual` compte les lignes `settled_at is null`
  et `actual_amount is null`.
- **`shared_cards`** : les affaires dont un autre rattachement lisible mène à un contact d'une **autre** organisation.
- **Les droits** sont ceux de la RLS de l'appelant (`security invoker`) : rien d'illisible ne compte.
- Seules les organisations × devises qui portent au moins une ligne de recette ont une ligne.
**Retour arrière** : `drop function public.organization_revenue_totals(uuid);`. Aucune donnée n'en dépend ; la webapp et
l'image `mcp` qui l'appellent se livrent avec elle.

### Migration `0176` — l'outbox : annuler, réessayer, l'adresse d'expédition gardée (`CRM-144`, décisions 898 et 906 ; livrée en développement le 2026-11-10)

*Numérotée `0176` au push, premier numéro libre sur `main` après la `0175` de `CRM-139`. Son test pgTAP prend le `0165`.*

`docs/SPEC-mail-subsystem.md` §28.
- **`mail_outbox.from_address`**, `text` : l'adresse d'expédition au moment de la mise en file, posée par un déclencheur
  `BEFORE INSERT` depuis `mail_outbound_identities`, reprise pour les lignes existantes. La RLS des identités ne rend une
  identité qu'à son propriétaire et aux administrateurs (§28.2).
- **`mail_outbox.cancelled_at`** (`timestamptz`) et **`mail_outbox.cancelled_by`** (`profiles`, `on delete set null`).
- **`card_events`** : le type **`mail_cancelled`** dans la contrainte des types, hors rattachement comme `mail_sent`.
- **`public.cancel_outbound_email(uuid) returns timestamptz`** et **`public.retry_outbound_email(uuid) returns uuid`**,
  `security definer`, `authenticated` seul ; leurs refus nommés (§28.3, §28.4).
- **`app.outbox_gestes_permis(public.mail_outbox) returns boolean`**, colonne calculée : l'auteur ou un administrateur de
  l'espace, qui écrit l'affaire.
  `public.outbox_gestes_permis(public.mail_outbox)` l'expose à PostgREST (`authenticated` seul).
- **`app.outbox_refuser_etat(text, text)`** : le refus d'état en 409 — `outbox_uncertain` pour une ligne `queued` à
  `worker_interrompu`, `outbox_<statut>` sinon.
- **`public.depots_envoi_abandonnes`**, reprise : elle épargne les objets cités par un envoi `queued`, `sending` ou
  `failed`, et ceux d'un mail préparé en attente.
- **`public.reserver_envois`**, reprise pour INC-354 : identique, sauf la branche du quota dépassé, qui qualifie
  `attempts` par sa table (`o.attempts + 1`) ; sans quoi la référence est ambiguë avec la colonne rendue depuis la `0133`,
  et la passe échoue en entier.

**Retrait** : reposer `depots_envoi_abandonnes` et `reserver_envois` de leur définition précédente (cette dernière
rétablit le défaut d'INC-354), retirer les fonctions nouvelles, rétablir la contrainte des types (un
événement `mail_cancelled` existant l'empêcherait : le retirer d'abord), puis les trois colonnes. Aucun envoi n'est perdu.

### Migration `0173` — le repli confirmé des pièces non analysées, leur reprise, les pièces d'un mail préparé (`CRM-143`, décisions 889 et 892 ; livrée en développement le 2026-11-10)

*Numérotée `0173` au push, premier numéro libre sur `main` après la `0172` de `CRM-137`. Son test pgTAP prend le `0162`.*

`docs/SPEC-pieces-jointes.md` §17.3, §17.5, §17.6 et §17.7.
- **Le déclencheur `mail_attachments_av_skip_reason`** (`BEFORE INSERT OR UPDATE OF av_status, av_skip_reason`) pose la raison qui manque à une pièce `skipped` : `scanner_unavailable` si son objet est stocké, `too_large` sinon. Il l'efface hors de `skipped`. La contrainte est donc stricte (non nulle sous `skipped`, nulle ailleurs) sans casser l'image `mail-sync` d'avant, qui ne la pose pas.
- **`app.piece_non_analysee(text, text, timestamptz)`**, `stable` : `skipped` et `scanner_unavailable`, ou `pending` depuis plus de 15 minutes.
- **`mail_attachments.av_skip_reason`**, `text`, `scanner_unavailable` | `too_large`, nulle hors de `skipped`
  (contrainte) ; reprise des lignes existantes selon la présence de l'objet dans `storage.objects`.
- **`public.mail_attachment_risk_acknowledgments`** : `attachment_id` (`on delete cascade`), `user_id` (`profiles`,
  `on delete cascade`), `acknowledged_at` ; clé `(attachment_id, user_id)` ; RLS de lecture des siennes, aucune écriture
  directe, `anon` rien.
- **`public.acknowledge_unscanned_attachment(uuid) returns timestamptz`**, `security definer`, `authenticated` seul ; refus
  `not_authenticated`, `attachment_not_found` (404), `attachment_infected`, `attachment_clean`, `attachment_scanning`,
  `attachment_not_stored`.
- **`app.piece_jointe_telechargeable(text)`**, reprise : `clean`, ou non analysée **et** confirmée par `auth.uid()` ;
  `infected` jamais.
- **`public.mail_attachments_to_rescan(int)`** et **`public.mail_attachment_record_scan(uuid, text)`**, `service_role`
  seul.
- **`mail_drafts.attachments`**, `jsonb`, la forme de `mail_outbox.attachments` ; **`prepare_email`** reprise avec
  `p_attachments` (l'ancienne signature retirée) ; **`depots_envoi_abandonnes`** reprise, qui épargne les objets cités
  par un mail préparé en attente.

**Retrait** : reposer `prepare_email`, `app.piece_jointe_telechargeable` et `depots_envoi_abandonnes` de leur définition
précédente, retirer les trois fonctions nouvelles, la table, puis les deux colonnes. Les confirmations et les pièces des
mails préparés sont perdues. **Avec les images `mail-sync`, `mcp` et la webapp d'avant `CRM-143`.**

### Migration `0175` — « Seulement moi » : le courrier qui concerne l'appelant (`CRM-139`, décisions 879 et 902 ; livrée en développement le 2026-11-10)

*Numérotée `0175` au push, premier numéro libre sur `main`.*

`docs/SPEC-mail-subsystem.md` §27.2 et §27.3, décisions 879 et 902. **Deux fonctions, aucune table, aucune colonne,
aucune donnée, aucune politique.** Ré-exécutable : chaque fonction est retirée avant d'être posée.
- **`public.concerns_me(public.mail_messages) returns boolean`**, nouvelle, au **paramètre sans nom** : une colonne
  calculée de `mail_messages`, comme `is_read`. `sql`, `stable`, `security invoker`,
  `search_path` vidé ; `execute` à `authenticated` seul. Vraie quand une adresse de `to_addresses`, `cc_addresses`,
  `bcc_addresses` ou `from_address` est égale, par `lower(btrim(…))`, à l'adresse d'une identité de
  `mail_outbound_identities` où `owner_id = auth.uid()`. L'identité de service, à `owner_id` nul, n'en est jamais.
- **`public.inbox_arborescence(p_only_me boolean default false)`** remplace `inbox_arborescence()`, par un `drop` puis un
  `create` : une surcharge laisserait deux fonctions de même nom, et un appel sans argument serait ambigu. Le corps
  reste celui de la `0154`, avec un `and (not p_only_me or public.concerns_me(m))` dans les deux branches. Les droits
  d'`execute` sont reposés à l'identique.
**Retour arrière** : `drop function public.concerns_me(public.mail_messages)`, puis reposer `inbox_arborescence()` de
la `0154`. Aucune donnée n'en dépend ; la webapp et l'image `mcp` qui les appellent se livrent avec la migration.

### Migration `0172` — les affaires candidates au classement d'un message (`CRM-137`, décisions 877, 891 et 893 ; livrée en développement le 2026-11-10)

*Numérotée `0172` au push, premier numéro libre sur `main` après la `0171` de `CRM-142`. Son test pgTAP prend le `0161`, le `0160` étant celui de la `0171`.*

`docs/SPEC-mail-subsystem.md` §26.2, décisions 877, 891 et 893. **Une fonction, aucune table, aucune colonne, aucune
donnée.** `public.classification_candidates(p_message_id uuid, p_known_sender boolean default true, p_search text
default null, p_limit integer default 50) returns table (card_id uuid, title text, path text, known_sender boolean)`,
`security invoker`, `stable`, `search_path` vidé ; `execute` à `authenticated` seul.
- Message illisible : `app.raise_http_error(404, 'message_not_found')`.
- Candidate : affaire hors corbeille, avec au moins un rattachement non archivé lisible.
- `known_sender` : un contact lisible rattaché porte `lower(btrim(from_address))`.
- Recherche : sous-chaîne sans casse ni accents (`extensions.unaccent`) sur le titre et sur le chemin.
- Ordre : les connues d'abord, puis le titre, puis l'identifiant.
- `p_limit` est ramené entre 1 et 100.
**Retour arrière** : `drop function public.classification_candidates(uuid, boolean, text, integer);`. Aucune donnée n'en
dépend ; la webapp et l'image `mcp` qui l'appellent se livrent avec elle.

### Migration `0170` — la relève écrit son échec et son succès (`CRM-135`, décisions 873 et 874 ; livrée en développement le 2026-11-10)

*Numérotée `0170` au push, premier numéro libre sur `main` (arbitrage de la session de livraison du 2026-11-10 : une
migration prend son numéro à son entrée sur `main`). Spécifiée d'abord sous `0171`, la `0170` étant alors réservée par
`CRM-133`, qui reprendra le numéro libre à son push.*

`docs/SPEC-mail-subsystem.md` §24.3 ; INC-349. Deux fonctions ; **aucune table, aucune colonne, aucune donnée.**
**`public.mail_inbound_account_record_poll_failure(uuid, text) returns void`**, nouvelle, `security definer`,
`search_path = ''`, exécutable par le seul `service_role` (révoquée à `public`, `anon` et `authenticated`). Elle pose
`status = 'error'` et `last_error = p_error` sur le compte dont la relève a échoué, et ne touche ni `last_checked_at` ni
`last_sync_at`. Un code hors des six est refusé par la contrainte `mail_inbound_accounts_erreur_code` (`0022`), un compte
inconnu par `app.raise_http_error(404, 'account_not_found')`, et une ligne `disabled` est laissée intacte.
**`public.mail_inbound_account_record_sync(uuid) returns timestamptz`**, reprise de la `0151` avec un ajout : elle pose
aussi `status = 'ok'` et `last_error = null`, sauf sur une ligne `disabled`, qu'elle date sans en changer l'état.
**Retrait** : `drop function public.mail_inbound_account_record_poll_failure(uuid, text)` et reposer
`mail_inbound_account_record_sync` telle qu'en `0151`, **avec l'image `mail-sync` d'avant `CRM-135`** : l'image qui suit
appelle la nouvelle fonction à chaque relève en échec.

### Migration `0174` — la description d'un nœud, et sa surcharge par l'étape (`CRM-133` T1 ; spécifiée le 2026-11-07, écrite et appliquée en développement le 2026-11-10)

*Spécifiée sous `0170`, puis `0171` : `CRM-135` et `CRM-142` sont entrées les premières sur `main` (arbitrage de la session
de livraison du 2026-11-10 : une migration prend son numéro à son entrée sur `main`).*

`docs/SPEC-workflow-engine.md` §7 sexies, décisions 869 et 870.
- **`workflow_nodes_catalog.description`** et **`workflow_steps.description_override`**, `text`, nulles, chacune avec un
  `CHECK (x is null or btrim(x) <> '')`. Aucune donnée existante n'est touchée : les deux colonnes naissent nulles.
- **Les `grant update` par colonne** de ces tables, s'il en existe, sont étendus aux deux colonnes ; aucune politique RLS
  nouvelle.
- **`app.workflow_composition_document`**, reprise à l'identique de sa définition en base, avec un ajout : la clé
  `description_override` dans l'objet d'une étape, **seulement si elle est posée** (le patron de la `0157`) ; les
  empreintes existantes ne changent pas.
- **La restauration** (`app.appliquer_composition`), **la copie** (`copy_workflow_to_track`) et **la comparaison à la
  source** (`app.workflow_composition_naturel`) reprises de même, chacune avec la seule colonne ajoutée, à côté de
  `label_override` ; dans le document naturalisé aussi, la clé n'est posée que si elle porte une valeur.
  *Précision du 2026-11-10, mesurée en écrivant la migration (décision 882)* : **`compare_workflow_versions` et
  `compare_workflow_with_source` ne sont pas reprises** — elles comparent chaque attribut présent dans l'un ou l'autre
  document (`app.composition_collection_diff`), si bien que `description_override` y entre sans rien changer.
- **`app.document_cible_ia`** (le document qu'une suggestion de modification de l'assistant applique, `CRM-113`) reprise
  avec un ajout (décision 882) : une étape **existante** y garde sa `description_override` vivante. Sans cet ajout,
  `app.appliquer_composition` la remettrait à `NULL` à l'acceptation d'une suggestion, alors que l'assistant ne propose
  aucune description (`docs/SPEC-workflow-engine.md` §7 sexies.5). Une étape nouvelle naît sans surcharge.
- **Les déclencheurs d'audit** de `workflow_nodes_catalog` et de `workflow_steps` (`0115`) nomment les deux colonnes ;
  elles n'entrent pas dans les valeurs courtes recopiées.

**Retrait** : reposer les fonctions et les déclencheurs de leur définition précédente, puis retirer les deux colonnes ; les
descriptions écrites sont perdues, et le contrat de déploiement le dit.

### Migration `0169` — le générateur ne doublonne pas un champ de l'affaire (`CRM-112` T7 ; livrée en développement le 2026-11-05)

`docs/SPEC-ia.md` §14.11, décision 851. **Aucune table, aucune donnée.**
- **`app.defauts_proposition_ia`** reprise à l'identique de la `0160`, avec un ajout. Le défaut **`common_field`**
  (`key`, `common_key`, `common_label`) est rendu juste après `native_field`, au chemin `champs[i]`, sur un champ
  **nouveau** de la proposition (non vivant dans le workflow ciblé). Il est relevé quand un champ de l'affaire **non
  archivé** de l'espace répond à l'une de trois égalités exactes : les deux clés ; le libellé proposé mis à la forme des
  clés (`app.cle_de_libelle_ia`) et la clé commune ; la clé ou le libellé proposé et le libellé commun mis à la forme des
  clés. Le premier champ commun par `position`, puis `key`, est nommé. Comme tout défaut, il bloque
  `accepter_suggestion_ia`, qui recalcule les défauts (« proposition non conforme »).

**Retrait** : reposer `app.defauts_proposition_ia` de la `0160`. Aucune donnée n'est perdue ; les révisions déjà écrites
gardent leurs défauts.

### Migration `0168` — la recherche globale par les champs de l'affaire (`CRM-112` T6 ; livrée en développement le 2026-11-05)

`docs/SPEC-champs-communs.md` §10 (précision T6 et mesure du 2026-11-05), décisions 844 et 848. **Aucune table.**
- **`card_common_field_values.value_tsv tsvector`**, posée par la base : le texte des types `text`, `textarea`, `email`,
  `phone`, `url`, et le **libellé** des choix de `select` et `multiselect`, sous `app.francais_sans_accent` ; nulle pour
  les autres types et pour une valeur vide. Index GIN **`card_common_field_values_value_tsv_idx`**.
- **`app.card_common_value_tsv(type, options, valeur) returns tsvector`** : son calcul, fermé aux clients.
- **`app.card_common_field_values_validate`** reprise avec un ajout : elle pose `value_tsv` à chaque écriture ; sous le
  drapeau de transaction `app.common_value_tsv_recompute`, elle ne fait que ce calcul, sans revalider ni redater.
- **`app.card_common_fields_recompute_tsv`** et son déclencheur `after update of options` sur `card_common_fields` :
  quand les choix d'un champ changent, les valeurs de ce champ sont recalculées sous le drapeau — retirer un choix
  encore employé reste permis, et aucune valeur n'est redatée.
- **`public.recherche_globale`** reprise avec un ajout, toujours `security invoker` : une expression de table lit d'abord
  les valeurs qui répondent, la première par affaire dans l'ordre de la partie commune (champ actif) ; la famille
  `affaire` trouve aussi par elle, son rang compte le champ au poids `B`, et son `extrait` vaut alors « libellé : texte »
  (`app.card_common_field_texte`). Une affaire trouvée par son seul titre garde un extrait nul.
- Les valeurs existantes reçoivent leur `value_tsv`, déclencheur de validation suspendu le temps de la reprise.

**Retrait** : reposer `recherche_globale` et `app.card_common_field_values_validate` de la `0150` et de la `0164`,
supprimer le déclencheur et les deux fonctions neuves, puis l'index et la colonne. Aucune donnée n'est perdue.

### Migration `0167` — les champs de l'affaire dans les modèles d'email (`CRM-112` T5 ; livrée en développement le 2026-11-04)

`docs/SPEC-champs-communs.md` §9 (précision T5), décision 842. **Aucune table, aucune donnée.**
- Les contraintes **`mail_templates_subject_variables`** et **`mail_templates_body_variables`** sont retirées ; le
  déclencheur **`mail_templates_valider_variables`** (`before insert or update of subject, body_text`) les remplace et
  refuse sous le même code et le même nom (`23514`, `raise … using constraint`) ; il accepte les variables natives et les
  `card.field.<clé>` des champs actifs de l'espace du modèle (`app.mail_template_variables_inconnues_espace`).
- **`app.card_common_field_texte(type, options, valeur)`** : la valeur d'un champ dans un texte, selon le type.
- **`public.rendre_modele_email`** et **`public.render_mail_template_sample`** reprises avec un ajout chacune : la carte
  reçoit une entrée par champ actif ; l'aperçu rend un champ par `[libellé]`.
- **`public.mail_template_variables_espace(p_workspace uuid) returns table (name, label)`**, `security invoker` : le
  guichet de la palette.
- **`app.card_common_fields_refuser_archivage_employe`** reprise : `detail` nomme aussi les modèles (« Modèle : <nom> »).

**Retrait** : reposer les deux contraintes (après avoir retiré les `card.field.*` des modèles), les trois fonctions d'avant
la `0167`, supprimer le déclencheur et les trois fonctions neuves.

### Migration `0166` — les filtres de champ personne, contact et fichier (`CRM-112` T4.c ; livrée en développement le 2026-11-04)

`docs/SPEC-champs-communs.md` §8 (précision T4.c), décision 839. **Aucune table, aucune donnée.** Deux fonctions reprises
de la `0165`, chacune avec un ajout : **`app.common_field_filter_shape_valid`** accepte `{"is": "filled"}` ;
**`app.card_common_filters_match`** interprète `user` et `contact` comme un choix (`any_of`), et `file` par `is` — renseigné :
ni nul, ni `null` JSON, ni chaîne vide ; vide : le contraire.

**Retrait** : reposer les deux fonctions de la `0165`, après avoir retiré `{"is": "filled"}` des vues qui en portent.

### Migration `0165` — les filtres de champ d'une vue sauvegardée et de l'export (`CRM-112` T4.d.1 ; livrée en développement le 2026-11-04)

`docs/SPEC-champs-communs.md` §8 (précision T4.d), `docs/SPEC-vues-import-export.md` §2.2, décision 838. **Aucune table,
aucune donnée.**
- **`app.common_field_filter_shape_valid(jsonb)`**, neuve, `immutable` : l'une des cinq formes d'un filtre de champ
  (`contains`, `any_of`, `min`/`max`, `from`/`to`, `is`).
- **`app.saved_view_filters_valid`** est reprise de sa définition en base, avec deux clés de plus : `common_fields` (50
  champs au plus, chacun par une clé de la forme d'une clé de champ et dans l'une des cinq formes) et `time_zone` (la
  forme d'un nom IANA, 64 caractères au plus) ; la contrainte `saved_views_filters_check` les accepte donc.
- **`app.card_common_filters_match(p_card uuid, p_filters jsonb, p_time_zone text default 'UTC')`**, neuve, `stable`,
  `security invoker` : l'affaire passe-t-elle les filtres de champ ; une affaire illisible ne passe pas ; une clé inconnue,
  archivée, ou une forme hors type est ignorée. `execute` à `authenticated` et `service_role`.
- **`public.export_cards`** est reprise de sa définition en base, avec deux ajouts : le fuseau (`time_zone`) refusé
  (`invalid_filters`) s'il n'est pas dans `pg_timezone_names`, et la condition des filtres de champ.

**Retrait** : reposer `app.saved_view_filters_valid` et `public.export_cards` d'avant la `0165`, puis supprimer les deux
fonctions neuves — après avoir retiré `common_fields` et `time_zone` des vues qui en portent.

### Migration `0164` — les colonnes de recherche des valeurs communes, et leur lecture en semi-jointure (`CRM-112` T4.b ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §8 (précision T4.b), décision 831. **Aucune table ; les valeurs existantes sont reprises.**
- **`card_common_field_values`** gagne trois colonnes que la base pose et que l'appelant n'écrit jamais (aucun
  privilège) : **`value_search text`** — le texte des types `text`, `textarea`, `email`, `phone`, `url`, en minuscules et
  sans accents (`extensions.unaccent`) — ; **`value_date date`** (type `date`) ; **`value_timestamp timestamptz`** (type
  `datetime`). Les autres types les laissent nulles ; une valeur vide aussi.
- **`app.card_common_value_columns(p_type text, p_value jsonb)`**, neuve, `stable` : le calcul des trois colonnes.
- **`app.card_common_field_values_validate`** est reprise de sa définition en base, avec un seul ajout : elle recalcule
  les trois colonnes à chaque écriture.
- **La politique `card_common_field_values_select`** devient une semi-jointure — `card_id in (select p.card_id from
  card_placements p where p.channel_id in (select unnest(app.readable_channel_ids())))` —, le même droit que
  `app.can_read_card` (prouvé profil par profil par `supabase/tests/0153`), évalué une fois par requête et non par valeur.
- **La reprise** des valeurs existantes passe par un `update` des trois colonnes seules, le déclencheur de validation
  suspendu le temps de la reprise (il toucherait `updated_at`) ; le déclencheur du fil ne réagit qu'à `value`.

**Retrait** : reposer la politique `using (app.can_read_card(card_id))`, la fonction de validation d'avant la `0164`,
`drop function app.card_common_value_columns(text, jsonb)` et les trois colonnes.

### Migration `0163` — une valeur commune écrit `field_changed` au fil, sans rattachement (`CRM-112` T3.d ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §7 (précision T3.d). **Aucune table, aucune donnée.**
- **`card_events_placement_by_type`** est redéfinie : un `field_changed` dont `payload.scope` vaut `common` n'a pas de
  rattachement, tout autre `field_changed` en garde un ; la comparaison passe par `is not distinct from`, pour qu'un
  `scope` absent ne rende jamais la contrainte nulle.
- **`app.card_events_fill_placement`** est reprise de sa définition en base, avec la même exception.
- **`app.card_events_apres_ecriture_valeur_commune()`**, neuve, `security definer`, déclencheur
  `card_events_apres_ecriture_valeur_commune` après insertion et mise à jour de `value` sur `card_common_field_values` :
  `field_changed` avec `{field_id, scope: "common", from?, to}`, rien quand la valeur ne change pas.

**Retrait** : supprimer le déclencheur et sa fonction, reposer `app.card_events_fill_placement` et la contrainte de la
`0148`.

### Migration `0161` — les champs communs exigés dans les comparaisons, et l'aperçu de leurs effets (`CRM-112` T2.c.2 et T3.b, INC-344 ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §5 et §7 (précisions T2.c.2 et T3.b). **Aucune table, aucune donnée.** Trois fonctions sont
reprises de leur définition en base, chacune avec un ajout :
- **`app.workflow_composition_naturel`** : la collection `required_common_fields` — `{from_node_id, to_node_id,
  common_field_key}` —, toujours présente, vide quand rien n'est exigé ;
- **`public.compare_workflow_versions`** : la collection `required_common_fields`, identité `(transition_id,
  common_field_id)`, comptée dans `summary` ; l'invariant « empreintes égales ⇔ collections vides » redevient vrai
  (INC-344) ;
- **`public.compare_workflow_with_source`** : la même collection, identité `(from_node_id, to_node_id, common_field_key)`.

Une fonction neuve : **`public.preview_common_field_requirement(p_common_field_id uuid, p_transition_id uuid) returns
table (at_entry bigint)`** — `security invoker`, `stable` ; le nombre d'affaires distinctes dont un rattachement non
archivé est à l'étape de départ de la transition et dont la valeur commune est vide ; `0` pour un champ archivé ou
inconnu. `execute` à `authenticated` et `service_role`.

**Retrait** : reposer les trois fonctions telles qu'en base avant la `0161`, et `drop function
public.preview_common_field_requirement(uuid, uuid)`.

### Migration `0160` — l'assistant exige des champs communs (`CRM-112` T2.d.2, décision 825 ; livrée en développement le 2026-11-03)

`docs/SPEC-ia.md` §6.1 et §12.1. Cinq fonctions sont reprises de leur définition en base, chacune avec un ajout :
- **`app.proposition_ia_bien_formee`** : `exigences_communes` est facultative ; si elle est présente, c'est un tableau de
  `{de, vers, champ}` en textes, compté dans le plafond de 200.
- **`app.defauts_proposition_ia`** : `exigence_commune_transition_absente`, `exigence_champ_commun_absent` (un champ
  commun non archivé de l'espace) et `exigence_commune_en_double`.
- **`public.proposition_du_workflow`** : les exigences vivantes, par clés, seulement s'il y en a.
- **`app.document_cible_ia`** : une proposition qui porte la clé décide, même vide ; sans la clé, les exigences vivantes
  sont reprises (`0159`).
- **`public.accepter_suggestion_ia`** : une création pose les exigences résolues par clé dans l'espace.

**Retrait** : reposer les cinq fonctions telles qu'en base avant la `0160`.

### Migration `0159` — accepter une suggestion de l'assistant garde les champs communs exigés (`CRM-112` T2.d.0 ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §5. **`app.document_cible_ia`** est reprise de sa définition en base, avec un seul ajout : le
document cible reprend `required_common_fields` du workflow vivant, pour les transitions que la proposition garde, et
seulement quand il y en a. **Corrige un défaut de la `0157`, jamais livré** : `app.appliquer_composition` lit une clé
absente comme « aucune exigence », si bien qu'une suggestion acceptée retirait les champs communs exigés. **Retrait** :
reposer la fonction telle qu'en base avant la `0159`.

### Migration `0158` — le rendu d'un modèle par rattachement (`CRM-111` T6.2, décisions 657 et 821 ; livrée en développement le 2026-11-03)

`docs/SPEC-modeles-emails.md` §15 ; `docs/SPEC-rattachements.md` §7. **Aucune table, aucune donnée.**
**`public.rendre_modele_email`** reçoit un cinquième paramètre, `p_placement_id uuid default null` : nul, le plus ancien
rattachement lisible de l'affaire (comportement de la `0109`) ; renseigné, ce rattachement-là s'il appartient à
l'affaire et que l'appelant le lit, sinon **zéro ligne**. La forme à quatre paramètres est **supprimée**, non surchargée ;
les privilèges de la `0056` sont reposés (`authenticated`, `service_role`, jamais `anon`).
**`app.executer_sequences_relance`**, reprise de la base (identique à la `0119`), passe le rattachement de l'inscription
(`card_sequence_enrollments.placement_id`). **Retrait** : supprimer la forme à cinq paramètres, reposer
`rendre_modele_email` de la `0109` avec les privilèges de la `0056`, et l'exécuteur de la `0119` ; la webapp d'avant.

### Migration `0157` — les champs communs exigés dans les versions et les copies (`CRM-112` T2.c.1, décision 819 ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §5. Trois fonctions sont reprises de leur définition en base, chacune avec un seul ajout :
- **`app.workflow_composition_document`** ajoute `required_common_fields` (`transition_id`, `common_field_id`, `key`),
  seulement quand le workflow en exige. L'empreinte d'une composition sans exigence est inchangée.
- **`app.appliquer_composition`** (la restauration) retire les exigences absentes du document et pose les autres. Un champ
  archivé est refusé (`common_field_archived`). Le compte rendu ne change pas de forme.
- **`public.copy_workflow_to_track`** copie les exigences sur les transitions de la copie, avec le même champ commun, et
  contrôle leur nombre.

Elle ajoute aussi **`app.audit_transition_required_common_fields`** et son déclencheur : `required_common_field_added` et
`required_common_field_removed`, avec la clé du champ, au journal d'audit.

**Retrait** : reposer les trois fonctions de leurs migrations précédentes (`0039`, `0122`, `0019` et suivantes, telles
qu'en base avant la `0157`), puis retirer le déclencheur et la fonction d'audit.

### Migration `0156` — `move_card` lit les champs communs exigés (`CRM-112` T2.b, décisions 664 et 819 ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §5 ; `docs/SPEC-workflow-engine.md` §5.3. **`public.move_card`** est reprise à l'identique
de sa définition en base (migration `0128`), avec un seul ajout, à la fin de la vérification 6 : les champs communs que
la transition exige (`workflow_transition_required_common_fields`), non archivés, sans valeur non vide **sur l'affaire**
(`card_common_field_values`). Leurs clés suivent celles des champs de workflow dans le `DETAIL` de
`missing_required_fields`. Signature, privilèges et autres vérifications inchangés. **Retrait** : reposer la définition de
la migration `0128`.

### Migration `0155` — une transition exige un champ commun (`CRM-112` T2.a, décisions 664 et 819 ; livrée en développement le 2026-11-03)

`docs/SPEC-champs-communs.md` §5 et §6.
- **`public.workflow_transition_required_common_fields`** (`transition_id`, `common_field_id`, `workspace_id`,
  `created_at`) ; clé primaire `(transition_id, common_field_id)`. C'est une table distincte de
  `workflow_transition_required_fields`, dont elle laisse la clé primaire intacte (décision 819).
- **Deux clés composites par `workspace_id`**, vers `workflow_transitions` et vers `card_common_fields`. La première
  exige l'unicité `workflow_transitions_id_workspace_key (id, workspace_id)`, posée par la migration seulement si elle
  manque.
- **`app.workflow_transition_required_common_fields_avant`** pose l'espace depuis la transition. Une transition inconnue
  rend un 404 par `app.raise_http_error`, et un champ archivé est refusé par `common_field_archived`.
- **Politiques** : lecture par les membres de l'espace ; pose et retrait par l'administrateur. **Privilèges** : insertion
  des seules colonnes `transition_id` et `common_field_id`, aucune mise à jour.
- **`app.card_common_fields_refuser_archivage_employe`** refuse l'archivage d'un champ exigé : `common_field_in_use`, avec
  les transitions nommées dans le détail (« workflow : étape → étape »).
- **Retrait** : supprimer le déclencheur d'archivage, la table, sa fonction d'avant-insertion et l'unicité
  `workflow_transitions_id_workspace_key`.

### Migration `0154` — le dossier d'une affaire hors de l'arborescence (`CRM-111` T6.1, décisions 657, 818 et 820 ; livrée en développement le 2026-11-03)

`docs/SPEC-rattachements.md` §7 ; `docs/SPEC-mail-subsystem.md` §4.5. Deux fonctions réécrites depuis la `0109`, leur
signature inchangée ; **aucune table, aucune donnée.** **`public.chemin_dossier_card`** rend `CRM/Affaires/<titre
assaini> (<8 derniers caractères de l'identifiant>)` pour toutes les affaires, quel que soit leur nombre de
rattachements. **`public.inbox_arborescence`** rend les affaires sans track ni channel (colonnes nulles), par titre puis
identifiant, la ligne des non classés en tête. **Effet sur les boîtes** : le registre (`mail_folder_map`) voit chaque
dossier d'affaire diverger, et `mail-sync` le renomme à sa relève suivante (`dossiers_a_renommer`, `0027`). **Retrait** :
les définitions de la `0109` ; les dossiers déjà déplacés le seraient en retour par la même mécanique, avec l'image
`mail-sync` d'avant.

### Migration `0153` — la rentabilité par rattachement (`CRM-111` T5.1, décision 643 ; livrée en développement le 2026-11-03)

`docs/SPEC-rattachements.md` §6 ; `docs/SPEC-recettes.md` §5. **`public.rentabilite_affaires` supprimée puis recréée**
depuis sa définition de la `0150`, avec une colonne de plus, `shared boolean` : une ligne par **rattachement lisible ×
devise** — le chemin, l'état (`node_kind`) et l'archivage du rattachement —, les recettes, coûts, personnel et temps de
l'affaire calculés une fois (`cartes`) et rappelés sur chaque ligne ; `shared` vrai quand l'affaire a plusieurs
rattachements lisibles. `security invoker`, la garde `42501 rentabilite_reservee` inchangée ; droits reposés
(`authenticated`, `service_role`, jamais `anon`). **Aucune table, aucune donnée.** **Retrait** : `drop function
public.rentabilite_affaires(date, date, uuid)`, puis sa définition de la `0150` et ses droits, **avec la webapp et l'image
`mcp` d'avant**.

### Migration `0150` — les lectures à plusieurs rattachements (`CRM-111` T4.1, décision 814 ; livrée en développement le 2026-11-02)

`docs/SPEC-rattachements.md` §5, §6, §9 ; `docs/SPEC-recherche.md` §6.4 ; `docs/SPEC-temps.md` §6.2 ;
`docs/SPEC-relances.md` §9.4. Quatre fonctions réécrites depuis leur dernière autorité, seules les lignes de rattachement
changeant ; **aucune table, aucune donnée.** **`public.recherche_globale`** (type de retour inchangé) : le `sous_titre`
d'une affaire nomme les channels rattachés lisibles, dans l'ordre des tracks puis des channels (positions, puis noms en
`fr-FR-x-icu`, puis l'identifiant du rattachement), et la recherche porte sur toutes leurs prochaines actions.
**`public.temps_valorise`** **supprimée puis recréée** : elle gagne `shared boolean` ; une saisie posée sur une affaire
paraît sous chaque channel rattaché lisible, `shared` vrai s'il y en a plusieurs ; `security invoker`, ses droits
reposés (`authenticated`, `service_role`, jamais `anon`). **`public.rentabilite_affaires`** : son temps ne compte qu'une
ligne par personne, affaire et devise. **`app.relancer_cards_figees`** : le `stalled` désigne le rattachement figé, et
l'idempotence s'ancre sur lui. **Retrait** : les définitions de la `0109` pour les trois lectures (`drop function
public.temps_valorise(date, date, uuid, uuid, uuid)` d'abord, puis sa définition à sept colonnes et ses droits) et de la
`0054` pour la relance, **avec la webapp et l'image `mcp` d'avant**, qui ne lisent pas `shared`.

### Migration `0148` — rattacher et retirer (`CRM-111` T3, décisions 643, 658, 661 et 802 ; livrée en développement le 2026-11-01)

`docs/SPEC-rattachements.md` §3.1, §4, §5. **Retiré** : `card_placements_one_per_card_idx`, qui tenait un rattachement
par affaire pendant la transition ; une affaire peut désormais être rattachée à plusieurs channels, **un par channel**
(`card_placements_card_channel_key`, inchangée). **Vocabulaire du fil** : `attached` et `detached` s'ajoutent à
`card_events_type_check`, les valeurs de `CRM-068` et `CRM-069` conservées, et à `card_events_placement_by_type`, qui exige
le rattachement des événements de rattachement. **Réécrit** :
`app.card_placements_evenement_creation`, depuis sa définition de la `0138` — le premier rattachement écrit `created`
(marqué `source: import` par l'import, `CRM-071` T6), un suivant écrit `attached`, désigné par `placement_id`. **Nouveaux** : `public.attach_card(p_card, p_channel)` — `security definer`, rend le rattachement ;
étape initiale, bloc vide ; un rattachement archivé au même channel est désarchivé tel quel ; refus `card_not_found`,
`forbidden` (42501, l'affaire non écrite), `channel_not_found`, `channel_closed`, `forbidden` (le channel non écrit),
`already_attached`. `public.detach_card(p_placement, discard_field_values)` — `security definer` ; administrateur de
l'espace ; écrit `detached` puis retire le rattachement, ses valeurs de bloc, ses points de checklist et son inscription
de cadence (`on delete cascade`) ; refus `card_not_found`, `forbidden`, `last_placement`, `field_values_would_be_lost`.
Exécutables par `authenticated` et `service_role`, pas par `anon`. **La purge** reste celle de la `0134` : une affaire
rattachée hors des channels purgés survit, réduite (décision 802). **Retrait** : `drop function public.detach_card(uuid,
boolean); drop function public.attach_card(uuid, uuid);`, la définition d'`app.card_placements_evenement_creation` de la
`0134`, le vocabulaire sans les deux valeurs (après avoir vérifié qu'aucun événement ne les porte), et l'index, **qui ne se
repose que si aucune affaire n'a plus d'un rattachement**.

### Migration `0145` — l'aperçu d'un modèle sur un jeu d'exemple (`CRM-125` T2, décision 809 ; livrée en développement le 2026-11-01)

`docs/SPEC-modeles-emails.md` §14.2 à §14.4. **`public.render_mail_template_sample(p_template_id uuid)`** — `stable`,
`security invoker`, `search_path` vide ; exécutable par `authenticated` et `service_role`, jamais par `anon`. Elle rend
`subject`, `body_text`, `signature_text` et `identity_is_sample`, substitués par `app.mail_template_substituer` (`0056`) :
les variables `card.*` et `contact.*` prennent le jeu d'exemple fixe du §14.3, les variables `identity.*` l'identité de
l'appelant — son défaut, à défaut son unique identité, jamais l'identité de service —, sinon des valeurs d'exemple
(`identity_is_sample` vrai). La signature est rendue telle quelle. Un modèle illisible rend zéro ligne. **Aucune table,
aucune donnée.** **Retrait** : `drop function public.render_mail_template_sample(uuid)`.

### Migration `0144` — le préfixe des adresses d'affaire, réglé par espace (`CRM-123` T2, décision 804 ; livrée en développement le 2026-11-01)

`docs/SPEC-cards.md` §3.6. **`public.workspaces.card_address_prefix`** (`text`, non nul, `'c-'` par défaut ; `check`
`workspaces_card_address_prefix_check` : 1 à 24 caractères parmi `a-z 0-9 . _ + -`, commençant par une lettre ou un
chiffre, sans `..`). Les espaces existants reçoivent `c-` : **aucune adresse ne change à la migration**.
**`app.card_address_prefix_normalize(text)`** (immuable) réduit en minuscules, retire les blancs et lève `22023`
`invalid_card_address_prefix` ; **`app.card_address_has_prefix(text, text)`** (immuable) reconnaît une partie locale faite
EXACTEMENT du préfixe et des huit caractères du jeton ; **`app.card_address_draw(text)`** (`SECURITY DEFINER`) est le tirage
de `0011`, au préfixe donné. Le trigger `cards_generer_email_local_part` lit le préfixe de l'espace de la nouvelle affaire.
**`cards_email_local_part_check`** devient `^[a-z0-9][a-z0-9._+-]{0,23}[0-9abcdefghjkmnpqrstvwxyz]{8}$`. Le `check` de
`plateforme_journal.geste` admet `card_addresses_regenerated`. **`plateforme_modifier_espace`** passe à quatre arguments
(`p_card_address_prefix text default null`, l'ancienne signature retirée) ; **`plateforme_espaces`** est recréée avec
`card_address_prefix` et `card_addresses_to_regenerate` ; **`public.platform_regenerate_card_addresses(uuid)`**
(`SECURITY DEFINER`, superadministrateur seul, exécutable par `authenticated` et `service_role`) réécrit les affaires hors
du préfixe courant et rend leur nombre. Le déclencheur `workspaces_audit` suit la nouvelle colonne. Le classement et le
`Reply-To` ne changent pas : ils composent l'adresse stockée. **Retrait** : rejouer les définitions de `0089`
(`plateforme_espaces`, `plateforme_modifier_espace` à trois arguments) et de `0011` (trigger, contrainte de la card), le
`check` du journal de `0115`, puis retirer les trois fonctions d'appui, la fonction de régénération et la colonne —
**après** avoir ramené au préfixe `c-` toute adresse régénérée, faute de quoi la contrainte de `0011` refuse sa
réapplication.

### Migration `0143` — les refus « introuvable » rendent HTTP 404 (`CRM-120` T2, décisions 762 et 797 ; livrée en développement le 2026-11-01)

`docs/SPEC-refus-404.md`. **`app.raise_http_error(p_status integer, p_message text)`** (`search_path` vide ; exécutable
par `authenticated` et `service_role` seuls) lève `sqlstate 'PGRST'` : message `{"code": "P0002", "message": …}`, détail
`{"status": …, "headers": {}}`. PostgREST rend ce statut avec le corps d'avant (code `P0002`, message). **Vingt-huit
fonctions** de `public` et d'`app` sont redéfinies à l'identique, hormis leurs trente levées de `P0002`, qui passent par
elle : 404 partout, 409 pour `outbox_not_reschedulable` (`reprogrammer_envoi`). Propriétaires et privilèges inchangés
(`create or replace`). **Aucune donnée.** **Retrait** : rejouer les définitions précédentes des vingt-huit fonctions
(leurs dernières migrations), puis retirer la fonction.

### Migration `0142` — une pièce jointe hérite de l'affaire de son message (INC-326, décision 795)

**Spécifiée et livrée en développement le 2026-11-01.** `public.mail_attachments.card_id` recopie, pour un accès direct, l'affaire du message
(`mail_messages.card_id`). Le classement manuel, le déclassement et le classement automatique réécrivent les pièces
présentes au moment du geste (0070, 0109). Or la relève de `mail-sync` classe le message **avant** d'en inscrire les
pièces : une pièce reçue naissait donc sans affaire (mesuré sur le seed : cinq pièces d'un courrier classé par la règle 1).
**Déclencheur** `mail_attachments_card_from_message` (avant insertion, fonction `app.mail_attachments_card_from_message()`,
`search_path` vide) : une pièce insérée **sans** `card_id` prend celui de son message ; une pièce insérée avec un `card_id`
(l'archive d'un envoi, 0106) le garde. **Rattrapage** : toute pièce dont `card_id` est nul et dont le message est classé
prend l'affaire du message, et rien d'autre ne change. **Invariant prouvé** : après la migration, aucune pièce ne diffère
de son message sur `card_id`. **Aucune politique, aucun privilège** : la lecture d'une pièce suit toujours son message (0024,
0029). Connecteur MCP : sans objet. **Retrait** : retirer le déclencheur et sa fonction ; les valeurs rattrapées sont
exactes et restent.

### Migration `0141` — le texte extrait des pièces jointes (`CRM-074` T1, décisions 788 et 789 ; livrée en développement le 2026-10-31)

`docs/SPEC-pieces-jointes.md` §3, §7. Cinq colonnes sur **`public.mail_attachments`** : `text_status` (`null`, `pending`,
`extracted`, `empty`, `unsupported`, `failed` ; jamais posé sur une pièce non saine), `extracted_text` (présent si et
seulement si `extracted`, 200 000 caractères au plus), `text_truncated` (seulement en `extracted`), `text_attempts`
(`smallint`, 0) et `text_claimed_at` (bail). Index partiel des pièces à extraire. **`app.attachment_text_eligible(mime_type,
filename)`** (immuable) : PDF, Word et Excel Office Open XML, OpenDocument texte et classeur ; pour un type générique, l'extension.
**Déclencheur** `mail_attachments_text_pending` (avant insertion et avant mise à jour de `av_status`) : une pièce saine et
éligible passe `pending` ; une pièce qui cesse d'être saine perd tout texte. **Reprise** : les pièces déjà saines et éligibles
passent `pending`. **Fonctions** (définisseurs, `service_role` seul) : `claim_attachment_texts(integer)` — au plus 50, essai
compté, bail de 15 minutes, un troisième essai abandonné clos en `failed` — et `record_attachment_text(uuid, text, text,
boolean)` — statuts `extracted`, `empty`, `unsupported`, `failed`, `retry` (une erreur passagère rend `pending` sous bail,
le troisième essai clôt) ; un texte vide vaut `empty`, un texte trop long est coupé et marqué. **Aucune politique nouvelle** :
le texte se lit sous `mail_attachments_lecture` ; `authenticated` garde le seul `select`. **Retrait** : retirer le
déclencheur, les trois fonctions, l'index et les cinq colonnes ; aucune autre donnée n'est touchée.

### Migration `0140` — la cadence de la remise des webhooks (`CRM-073` T2 ; livrée en développement le 2026-10-31)

`docs/SPEC-webhooks.md` §2, §13. Un secret d'appel tiré au hasard dans Vault (`p2enjoy-webhooks-dispatch`, créé s'il
manque) ; **`public.verify_webhook_dispatch(p_secret text) returns boolean`** (définisseur, `service_role` seul), que la
fonction edge `webhooks` appelle avant toute lecture ; **`app.webhooks_reveiller()`** (définisseur, aucun client) qui, si
une remise d'un webhook actif est due, appelle la fonction par `net.http_post` sur `http://functions:9000/webhooks/remettre`
avec le secret ; la tâche `pg_cron` **`p2enjoy-webhooks-remise`** (`* * * * *`). **Retrait** : désactiver la tâche, retirer
les deux fonctions et le secret ; aucune donnée existante n'est touchée.

### Migration `0139` — les webhooks sortants en base (`CRM-073` T1, décision 784 ; livrée en développement le 2026-10-31)

`docs/SPEC-webhooks.md` §3, §4, §5.2, §5.3. **`public.webhook_endpoints`** (`id`, `workspace_id`, `name` ≤ 80, `url`
`https://` ≤ 2 048, `events text[]` — liste fermée des neuf événements, sans doublon, jamais vide, sans événement de contact
quand `channel_id` est posé —, `channel_id` facultatif (clé composite vers `channels`, cascade), `secret_id` vers
`vault.secrets`, `enabled`, `created_by`, `created_at`, `updated_at`). **`public.webhook_deliveries`** (`event`,
`event_id`, `payload` figé, `status` `pending`/`delivered`/`failed`, `attempts` 0 à 5, `next_attempt_at` non nul si et
seulement si `pending`, `last_status_code`, `last_error` parmi `timeout`, `connection_refused`, `address_forbidden`,
`tls_error`, `dns_error`, `network_error`, `last_attempt_at`, `redelivery_of`). RLS : l'administrateur de l'espace lit et
écrit les webhooks — sans privilège `INSERT`, la création passant par la fonction — et lit les remises ; aucune écriture de
remise ouverte au client. **Déclencheurs** (définisseurs) : `card_events_webhooks` (après insertion dans `card_events`,
six types retenus) et `contacts_webhooks` (création, changement de nom, email, téléphone, fonction ou organisation,
anonymisation, suppression d'un contact non anonymisé) inscrivent une remise par webhook actif concerné, filtre de channel
compris ; le contenu suit le §5.1 (`app.webhook_card_data`, `app.webhook_step_ref`, `app.webhook_person_ref`).
**Fonctions** : `create_webhook_endpoint(…)` (administrateur, rend `id` et le secret `whsec_…` une seule fois),
`rotate_webhook_secret(uuid)`, `redeliver_webhook(uuid)` — exécutables par `authenticated` —, `claim_webhook_deliveries(
integer)` et `record_webhook_attempt(uuid, integer, text)` — par `service_role` seul ; la prise compte l'essai et réserve la
remise quinze minutes, le résultat suit les délais 1 min, 5 min, 30 min, 2 h et clôt au cinquième échec. **Purge** :
`app.purge_webhook_deliveries()`, tâche `pg_cron` `p2enjoy-webhooks-purge` (`41 3 * * *`), remises closes de plus de
30 jours. Le journal gagne le type d'entité `webhook` (déclencheur `app.audit_configuration`, l'adresse et le secret
seulement nommés). **Retrait** : désactiver la tâche, retirer les deux déclencheurs, les fonctions et les deux tables (leurs
secrets retirés de Vault), rendre au type d'entité du journal sa liste de la `0136` ; aucune donnée existante n'est
modifiée.

### Migration `0138` — l'import des affaires (`CRM-071` T6, décision 778 ; livrée en développement le 2026-10-30)

`docs/SPEC-vues-import-export.md` §6.3, §6.3 bis. **`public.import_cards(p_channel uuid, p_rows jsonb, p_dry_run boolean
default true)`**, `SECURITY INVOKER`, exécutable par `authenticated` : au plus 1 000 lignes jugées une à une sous la RLS
de la personne, chacune dans sa sous-transaction ; rend `table(line, outcome, code, card_id)`, `code` parmi
`duplicate_title`, `title_required`, `unknown_step`, `not_a_member`, `unknown_contact`, `invalid_amount`,
`invalid_currency`, `invalid_probability`, `invalid_date`, `forbidden`, `unknown`. Même simulation que la `0137` (erreur
interne `ZZ071` rattrapée, sans journal). Quatre fonctions du schéma `app`, hors du schéma exposé :
**`app.place_imported_card(…)`** (définisseur) pose le rattachement à l'étape nommée avec son responsable, son montant, sa
probabilité et sa prochaine action, sans transition ni événement `moved` ; **`app.workspace_member_by_contact(p_workspace,
p_value)`** (définisseur) rend le membre d'un email ou d'un nom complet unique, pour un espace dont l'appelant est membre ;
**`app.import_numeric`** et **`app.import_timestamp`** lisent un montant ou une échéance écrits à la française.
**`app.card_placements_evenement_creation`** est redéfinie : l'événement `created` porte `"source": "import"` quand le
réglage local `app.card_creation_source` vaut `import` — une création ordinaire garde son `payload` d'avant. Le journal
passe par `app.audit_import(espace, 'card', {created, skipped, refused, channel_id})`. Refus de l'appel entier :
`22023 invalid_rows`, `22023 import_too_large`, `P0002 channel_not_found`, `P0001 channel_closed`. **Retrait** : retirer
les cinq fonctions et rendre au déclencheur de création sa définition de la `0134` ; les affaires importées restent des
affaires ordinaires.

### Migration `0137` — l'import du carnet (`CRM-071` T5, décisions 774 à 777 ; livrée en développement le 2026-10-30)

`docs/SPEC-vues-import-export.md` §6, §6.2 bis. **`public.import_contacts(p_workspace uuid, p_rows jsonb, p_dry_run
boolean default true)`**, `SECURITY INVOKER`, exécutable par `authenticated` : au plus 1 000 lignes, jugées et écrites une
à une sous la RLS de la personne, chacune dans sa sous-transaction ; rend `table(line, outcome, code, contact_id,
organization_id, organization_created)`, `outcome` parmi `created`, `skipped`, `refused`, `code` parmi
`duplicate_email`, `duplicate_organization`, `name_required`, `invalid_email`, `invalid_domain`, `invalid_website`,
`forbidden`, `unknown`. L'organisation est retrouvée par son domaine, puis par son nom, sans casse, ou créée. La **simulation** (`p_dry_run`,
par défaut) rend le même jugement puis annule tout par une erreur interne `ZZ071` rattrapée, sans journal. Un import
confirmé écrit `contacts.source = 'import'` et se journalise par **`app.audit_import(p_workspace, p_entity_type,
p_details)`** (`SECURITY DEFINER`, exécutable par `authenticated`, hors du schéma exposé) : `audit_log.family` gagne
`import`, `action` gagne `imported`, `app.audit_family` les associe ; `details` : `{created, skipped, refused,
organizations_created}`, jamais une ligne. Refus de l'appel entier : `22023 invalid_rows`, `22023 import_too_large`,
`P0002 workspace_not_found`. **Retrait** : retirer les deux fonctions ; supprimer les entrées `import` du journal, puis
rendre aux deux contraintes et à `app.audit_family` leur définition de la `0136`.

### Migration `0136` — l'export CSV (`CRM-071` T4, décisions 774 à 776 ; livrée en développement le 2026-10-30)

`docs/SPEC-vues-import-export.md` §5. **`public.export_cards(p_channel uuid, p_filters jsonb)`** et
**`public.export_contacts(p_workspace uuid)`**, `SECURITY INVOKER` : les lignes que la RLS de la personne rend — les
affaires du channel retenues par les filtres d'une vue (§2.2), dans l'ordre de la vue liste ; le carnet entier — et
chaque export journalisé par **`app.audit_export`** (`SECURITY DEFINER`, exécutable par `authenticated`, hors du schéma
exposé). `audit_log.entity_type` gagne `card_list` et `contact_list` (famille `export`, action `exported`, `details` :
`{count, filters, channel_id}`). Refus : `22023 invalid_filters`, `P0002 channel_not_found`, `P0002 workspace_not_found`,
`22023 export_too_large` (plus de 5 000 lignes), avant tout journal. **Retrait** : retirer les trois fonctions ;
supprimer les entrées `card_list` et `contact_list` du journal, puis rendre à la contrainte sa liste d'avant.

### Migration `0135` — les vues sauvegardées (`CRM-071` T1, décisions 774 à 776 ; livrée en développement le 2026-10-30)

`docs/SPEC-vues-import-export.md` §2. **`public.saved_views`** : `id`, `workspace_id` (posé depuis le channel), `channel_id`
(FK composite vers `channels`, `on delete cascade`), `visibility` (`private` ou `workspace`), `owner_id` (l'appelant, posé
par `app.saved_views_avant`, `on delete cascade`), `name` (1 à 60 caractères), `filters` (`jsonb` aux six clés fermées,
vérifiées par **`app.saved_view_filters_valid`** : `sort`, `direction`, `step_id`, `label_id`, `search`, `snoozed`),
`created_at`, `updated_at`. Nom unique sans casse par `(channel, propriétaire)` parmi les vues privées, par channel parmi
celles de l'espace. RLS : lecture de sa vue privée et des vues de l'espace sur un channel qu'on lit ; écriture de sa vue
privée ; publication, modification et suppression d'une vue de l'espace par un administrateur ; une vue publiée ne
redevient pas privée (`22023 saved_view_cannot_be_unpublished`). Privilèges : `select`, `delete`, `insert (channel_id,
visibility, name, filters)`, `update (name, filters, visibility)`. **Retrait** : `drop table public.saved_views` ; retirer
`app.saved_views_avant` et `app.saved_view_filters_valid`.

### Migration `0134` — le retrait : les colonnes de rattachement quittent `cards` (`CRM-111` T2.4.5, décisions 705, 738, 746, 768, 770 ; livrée en développement le 2026-10-28)

`docs/SPEC-rattachements.md` §3.1, §3.2, §4, §5, §10. **Retirés de `cards`** : `channel_id`, `workflow_id`,
`current_step_id`, `position`, `owner_id`, `amount`, `probability_override`, `next_action`, `next_action_at`,
`entered_step_at`, `health_score`, `snoozed_until`, `archived_at`, avec leurs index (`cards_channel_step_position_idx`,
`cards_workspace_next_action_idx`, `cards_owner_idx`, `cards_recherche_idx`), leurs clés (`cards_channel_id_*`,
`cards_current_step_id_workflow_id_fkey`, `cards_owner_id_fkey`, `cards_id_workflow_id_key`) et leur contrainte
(`cards_probability_override_check`). **Retirés** : les deux miroirs et le miroir inverse, `app.cards_attribuer_position`,
`app.card_events_apres_insertion_card`, les scores de santé de l'affaire. **Nouveaux** : `app.poser_premier_rattachement`
(création, décision 768), l'invariant différé « au moins un rattachement » (`cards_au_moins_un_rattachement`,
`card_placements_au_moins_un_rattachement`, la clé de service et les sessions d'administration exemptées, décision 770),
le rang et l'événement `created` sur `card_placements`, `app.cartes_detruites_avec_channels` et
`app.affaire_detruite_avec_track` (purge et dépense bloquante, `CRM-077`), `health_momentum(card_placements)`,
`health_commercial(card_placements)`, `app.health_context(card_placements)`. **Réécrits** : `creer_affaire`,
`app.purge_trash`, `trash_blocking_costs`, `reassign_trashed_track_cost`, `app.cards_restauration_verifier_parent`,
`change_channel_workflow` (`set constraints` ne nomme plus la clé de `cards`). **Politiques de `cards`** : lecture sous la
forme optimisée du §4, mise à jour par `app.can_write_card`, insertion par un membre de l'espace. **Retour arrière** :
possible tant que chaque affaire n'a qu'un rattachement — rajouter les colonnes, les recopier depuis le rattachement,
rejouer les définitions d'avant ; sauvegarde exigée.

### Migration `0133` — le récapitulatif quotidien (`CRM-069` T4, décisions 769, 771 à 773 ; livrée en développement le 2026-10-28)

`docs/SPEC-etiquettes-digest.md` §5. **`profiles.email`** (texte, nul pour qui ne s'est jamais connecté) : l'adresse vérifiée
du SSO, posée par **`open_server_session`** et **`renew_server_session`** (redéfinies à l'identique, plus cette
écriture) ; aucun privilège client. **`public.digest_subscriptions`** : `(profile_id, workspace_id)` clé primaire,
`subscribed_at` ; la personne est l'appelant (`app.digest_subscriptions_avant`) ; RLS : lecture, insertion et suppression
de SA ligne, l'insertion bornée à un espace dont elle est membre ; privilèges : `select`, `delete`, `insert
(workspace_id)`. **`public.digest_runs`** : `(profile_id, workspace_id, day)` clé primaire, `status` (`queued`, `empty`,
`no_service_identity`, `no_address`), `outbox_id` ; fermée aux clients. **`mail_outbox.kind`** (`card` par défaut,
`digest`) ; `card_id` devient nullable, et `card_id is not null` si et seulement si `kind = 'card'`.
**`reserver_envois`** rend un `Reply-To` nul pour un digest ; **`marquer_envoi_reussi`** clôt un digest sans
`mail_messages` ni événement. **`app.digest_corps(profile, workspace, instant)`** et **`app.envoyer_digests(instant)`**
(n'agit qu'à 7 h de Paris, idempotent par `digest_runs`) ; job `pg_cron` **`p2enjoy-digest-quotidien`**, `2 * * * *`.
**Retrait** : `cron.unschedule('p2enjoy-digest-quotidien')` ; retirer les deux fonctions `app.`, les deux tables ;
réappliquer `reserver_envois`, `marquer_envoi_reussi` et les deux fonctions de session de leur dernière définition ;
supprimer les lignes `kind = 'digest'` de `mail_outbox`, puis la contrainte, la colonne `kind`, remettre `card_id not
null` ; retirer `profiles.email`.

### Migration `0132` — les étiquettes (`CRM-069` T1, décisions 769 et 771 ; livrée en développement le 2026-10-28)

`docs/SPEC-etiquettes-digest.md` §2. **`public.labels`** : `id`, `workspace_id` (cascade), `name` (non blanc, 40 au plus,
unique par espace parmi les non archivées, à la casse près), `color` (`brand`, `success`, `accent`, `danger`, `neutral` ;
`neutral` par défaut), `archived_at`, `created_by` (posé par la base), `created_at`, `updated_at` ; unique `(id,
workspace_id)`. RLS : lecture par tout membre, écriture par l'administrateur ; privilèges : `select`, `insert (workspace_id,
name, color)`, `update (name, color, archived_at)`, **aucun `delete`**. **`public.card_labels`** : `(card_id, label_id)` clé
primaire, `workspace_id` posé par la base depuis l'affaire, clés composites vers `cards` et `labels` (cascade ; une
étiquette d'un autre espace rend `23503`), `created_by`, `created_at`. RLS : lecture `app.can_read_card`, pose et retrait
`app.can_write_card` ; privilèges : `select`, `delete`, `insert (card_id, label_id)`. Déclencheurs :
`app.card_labels_avant` (espace, auteur ; `22023 label_archived`) ; `app.card_labels_evenement` écrit `label_added` et
`label_removed` dans `card_events` (événements de l'affaire), sauf pour un retrait en cascade. `card_events_type_check`
gagne les deux types. **Retrait** : retirer les deux tables et les trois fonctions, puis reposer `card_events_type_check`
sans les deux types, une fois retirés les événements qui les portent.

### Migration `0131` — les modèles d'affaires (`CRM-068` T4a, décisions 747 à 749 ; livrée en développement le 2026-10-27)

`docs/SPEC-checklists.md` §3.5, §3.6. **`public.card_templates`** : `id`, `workspace_id`, `workflow_id` (clé composite vers
`workflows`, cascade), `name` (non blanc, 120 au plus, unique par espace parmi les non archivés, à la casse près), `title`,
`description`, `amount numeric(14,2)`, `currency` (`^[A-Z]{3}$`, `EUR` par défaut), `field_values jsonb` (objet, chaque clé
une question NON archivée du workflow — `22023 template_field_unknown` —, chaque valeur passant la règle d'une valeur
d'affaire), `checklist jsonb` (tableau de libellés de 1 à 200 caractères — `22023 template_checklist_invalid`),
`archived_at`, `created_by` (posé par la base), `created_at`, `updated_at`. RLS : lecture par tout membre, écriture par
l'administrateur ; privilèges : `select`, `insert` et `update` de colonnes, **aucun `delete`**. **`app.valider_valeur_champ
(form_fields, jsonb, uuid)`** : la règle d'une valeur, extraite de `app.card_field_values_valider`, qui l'appelle désormais —
messages inchangés (pgTAP `0014`). **`public.creer_affaire(p_channel, p_titre, p_template uuid default null)`** remplace la
version à deux arguments (retirée : l'appel à deux arguments garde sa forme) ; un modèle illisible ou archivé rend `P0002
template_not_found`, d'un autre workflow `22023 template_workflow_mismatch` ; appliqué dans la même transaction, sous la RLS
de l'appelant (description, devise, montant du rattachement, valeurs de champ, points libres). **`public.save_card_as_template
(p_placement, p_name) returns uuid`** : réservée à l'administrateur (`42501 reserved_to_admins`), `P0002 placement_not_found`.
**Retrait** : réappliquer `creer_affaire` et `app.card_field_values_valider` de leur dernière définition, retirer
`save_card_as_template`, `app.valider_valeur_champ`, `app.card_templates_valider` et la table.

### Migration `0087` — la saisie de temps (`CRM-098` T1, décision 621 ; livrée en développement le 2026-10-11)

`docs/SPEC-temps.md` §3 à §6.

- **`public.couts_personnel`** — `id uuid` ; `workspace_id` (cascade) ; `profile_id` → `profiles` (no action) ; `date_effet date` ;
  `cout_quart numeric(10,2) >= 0` ; `devise text default 'EUR'` `^[A-Z]{3}$` ; `created_by`, `created_at`. Unique
  `(workspace_id, profile_id, date_effet)`. Déclencheurs : aucune mise à jour (immuable) ; à l'insertion, la personne
  est membre de l'espace **ou y a déjà du temps saisi**, et `date_effet >= current_date` sauf pour la première version de
  la personne dans l'espace ; suppression permise seulement si `date_effet > current_date`, ou par la cascade d'un espace
  supprimé. Privilèges : `select`, `insert`, `delete` à `authenticated`, rien à `anon`. RLS : lecture `profile_id = auth.uid()` ou
  `app.is_workspace_admin(workspace_id)` ; insertion et suppression `app.is_workspace_admin(workspace_id)`.
- **`public.saisies_temps`** — `id uuid` ; `workspace_id` (cascade) ; `profile_id` → `profiles` (**no action**, aucune clé `RESTRICT` depuis INC-268) ; `jour
  date` ; `minutes integer`, `> 0`, `<= 420`, `% 15 = 0` ; `track_id`, `channel_id`, `card_id` (cascade, clés composées
  avec `workspace_id` comme les autres objets de l'espace), `num_nonnulls(track_id, channel_id, card_id) = 1` ;
  `created_by`, `updated_by`, `created_at`, `updated_at`. Trois index uniques partiels `(profile_id, jour, <cible>)`.
  Déclencheurs : seule `minutes` se met à jour ; `updated_by` posé ; **plafond** — verrou consultatif de transaction
  sur `(workspace_id, profile_id, jour)` puis somme `<= 420` **dans l'espace**, refus `P0001` « plafond journalier » (une
  valeur hors forme est laissée à la contrainte de `minutes`). Privilèges : `select`, `insert`, `delete` et `update
  (minutes)` à `authenticated`, rien à `anon`. La règle d'écriture est `app.saisie_temps_permise(...)`. RLS : lecture `profile_id =
  auth.uid()` ou administrateur ; écriture si (`profile_id = auth.uid()` et membre de l'espace) ou administrateur,
  **et** la cible lisible par `profile_id` (`app.can_read_track`/`channel`/`card` et leurs variantes `_pour`).
- **`public.temps_valorise(p_debut date, p_fin date, p_profile uuid default null, p_track uuid default null,
  p_card uuid default null)`** — `stable`, `security invoker` : une ligne par personne × cible, chemin complet
  (track, channel, affaire), `minutes`, `montant` (`round(minutes * cout_quart / 105, 2)`, version de `date_effet` la
  plus récente `<= jour`, `null` sans version lisible), `devise`.

### Migration `0088` — plusieurs réels par ligne de coût (`CRM-099`, décision 622 ; livrée en développement le 2026-10-11)

`docs/SPEC-costs.md` §2.3 bis.

- **`public.card_cost_actuals`** — `id uuid` ; `card_cost_id` → `card_costs` (cascade) ; `amount numeric(14,2)` non nul ;
  `spent_on date default current_date` ; `label text` nul ou non vide ; `created_by` (set null), `created_at`,
  `updated_at`. RLS : lecture par la ligne parente ; écriture `app.can_write_card` de l'affaire de la ligne. Refus en
  base sur une ligne soldée ; `card_cost_id` immuable.
- **`card_costs.settled_at timestamptz`, `settled_by uuid`** (set null).
- **`card_costs.actual_cost` dérivé** : recalculé par déclencheur (somme des réels ; `0` si soldée sans réel ; nul
  sinon) ; un `PATCH` qui le change, ou une insertion qui en fournit un, est refusé (`23514` « reel derive ») — un
  upsert, dont la ligne proposée a un réel nul, passe. `settled_at` est posé par la base à l'instant du geste,
  `settled_by` à l'auteur du jeton.
- **Reprise** : un réel par ligne dont `actual_cost` est renseigné (`spent_on = updated_at::date`, sans libellé,
  `created_by` de la ligne) ; aucune ligne soldée.
- **L'onglet « À saisir »** filtre `settled_at is null` au lieu de `actual_cost is null` ; l'index partiel de `0051`
  (`where actual_cost is null`) est remplacé par son équivalent sur `settled_at is null`. `public.reel_saisissable`
  (migration 52), qui ne rend qu'un droit d'écriture, ne change pas.

## 9 quinquies. Connecteur MCP — `CRM-102` et `CRM-103`, migration `0090` (écrite le 2026-10-20, avant le code) ; **en anglais depuis la migration `0208`** (`INC-286` lot 1, décision 1004)

Spécification complète : `docs/SPEC-mcp.md` §6 à §8 ; décision 627.

| Table | Rôle | Clé |
|---|---|---|
| `mcp_accounts` | comptes vérifiés qui se sont connectés au connecteur : `sub`, `email` (mis à jour à chaque connexion), `name`, `first_connected_at`, `last_active_at` | PK `sub`, **sans** clé vers `profiles` : un compte connecté n'a pas forcément de profil |
| `mcp_grants` | la matrice : `sub`, `workspace_id`, `family`, `action`, `granted_by`, `granted_at` | PK `(sub, workspace_id, family, action)` ; FK `mcp_accounts` et `workspaces` en cascade ; `check` fermés sur les sept familles — **huit depuis la migration `0095`** (`recettes`, `CRM-108`, §9 sexies) — et les quatre actions. **Depuis `CRM-103` T1 (migration `0094`), `sub` vise `profiles (id)`, en cascade** (décision 627, A5 et D9 : les droits se posent avant la première connexion ; ceux d'un compte sans profil sont retirés avant la bascule). Les quatre fonctions d'administration du §8.2 de `docs/SPEC-mcp.md` — `mcp_comptes_liste`, `mcp_compte`, `mcp_poser_droits`, `mcp_journal_liste` — sont de la forme des `plateforme_*` |
| `mcp_calls` | un appel d'outil par ligne : `sub`, `tool`, `workspace_id`, `outcome`, `duration_ms`, `created_at` — **jamais d'argument** | PK `id` ; sans clé étrangère |

**Contrat :**

- **Les trois tables sont fermées** comme `superadmins` (RLS sans politique, privilèges retirés nommément).
- **`public.mcp_is_allowed(p_ws, p_family, p_action)`** est appelée **sous le jeton de la personne**, avec `EXECUTE` à
  `authenticated`. Elle rend `app.est_superadmin()` ou la présence de la case. Elle ne lit pas l'appartenance au
  CRM : la RLS fait l'intersection.
- **Fonctions du service** (`service_role` seul) : `mcp_register_account` (avec l'amorçage de la plateforme),
  `mcp_account_state` (drapeau et matrice d'un compte, en `jsonb`) et `mcp_log_call`.
- **Fonctions de l'administration** (gardées par `app.exiger_superadmin()`) : `mcp_list_accounts`, `mcp_account`,
  `mcp_set_grants` et `mcp_list_calls`.

**Valeurs** (depuis `0208`) : `mcp_grants.family` ∈ `structure`, `workflows`, `cards`, `contacts`, `organizations`, `budgets`, `revenues`, `time`, `goals`, `mail` ; `mcp_grants.action` ∈ `read`, `create`, `update`,
`delete` ; `mcp_calls.outcome` ∈ `ok`, `matrix_denied`, `crm_denied`, `error`, `too_large`. Les notes de migration ci-dessus et plus bas **gardent les noms de leur époque**.

## 9 sexies. Recettes d'une affaire et rentabilité — `CRM-108`, migration `0095` (spécifiée le 2026-10-23 avant le code ; écrite et appliquée en développement le même jour)

Spécification complète : `docs/SPEC-recettes.md` §2 à §5 et §7 ; décision 632. La migration reprend à l'identique les
formes de `0088` (réel dérivé, ligne soldée figée, lecture et écriture par la ligne).

- **`public.card_revenues`** — `id uuid` ; `card_id` → `cards` (cascade) ; `label text` non vide après `btrim` ;
  `estimated_amount numeric(14,2)` non nul, sans contrainte de signe ; `actual_amount numeric(14,2)` **dérivé** ;
  `settled_at timestamptz`, `settled_by` → `profiles` (set null) ; `position numeric`, attribuée par déclencheur si
  omise ; `created_by` (set null), `created_at`, `updated_at`. Aucune colonne de devise : c'est `cards.currency`.
  Index `(card_id, position)` et index partiel `(created_at, id) where settled_at is null` (onglet « À saisir »).
- **`public.card_revenue_actuals`** — `id uuid` ; `card_revenue_id` → `card_revenues` (cascade) ; `amount numeric(14,2)`
  non nul ; `received_on date default current_date` ; `label text` nul ou non vide ; `created_by` (set null),
  `created_at`, `updated_at`. `card_revenue_id` immuable ; refus en base sur une ligne soldée.
- **`actual_amount` dérivé** par déclencheurs (somme des réels ; `0` si soldée sans réel ; nul sinon) ; écriture directe
  refusée en `23514` « reel derive » ; `settled_at` et `settled_by` posés par la base — la règle exacte de
  `card_costs.actual_cost` (migration `0088`).
- **Devise verrouillée** : un déclencheur sur `cards` refuse en `23514` de changer `currency` tant que l'affaire porte une
  ligne de recette.
- **RLS** : lecture `app.can_read_card` ; écriture `app.can_write_card` ; réels par `app.card_revenue_lisible` et
  `app.card_revenue_ecrivable` (`security definer`, lecture de la ligne hors RLS). Privilèges : `select` à `anon` et
  `authenticated` (la RLS ferme l'anonyme), `insert`, `update`, `delete` à `authenticated`.
- **`public.recette_saisissable(card_revenues) returns boolean`** — colonne calculée, `stable`, **jamais `security
  definer`** : `app.can_write_card(card_id)`, la forme de `public.reel_saisissable` (§9 bis.8).
- **`public.rentabilite_affaires(p_debut date default null, p_fin date default null, p_card uuid default null)`** —
  `stable`, `security invoker`, `search_path` vide, `EXECUTE` à `authenticated` et `service_role`, révoqué nommément à
  `public` et `anon`. Une ligne par affaire × devise : chemin, `node_kind`, `archivee`, `currency`, recettes et coûts
  prévus et réels, comptes de lignes et de lignes sans réel, `personnel`, `minutes`, `minutes_non_valorisees`. Garde :
  seules les affaires d'un espace administré par l'appelant ; `42501` `rentabilite_reservee` s'il n'en administre aucun,
  ou si `p_card` désigne une affaire lue mais non administrée.
- **Famille `recettes` du connecteur** : le `check` `mcp_droits_famille`, la liste de `public.mcp_autorise` (`0090`) et
  les tableaux `familles` de `public.mcp_compte` et `public.mcp_poser_droits` (`0094`) reçoivent `recettes`, placée après
  `budgets`. Retour arrière : refusé tant qu'un droit `recettes` existe.

---

## 9 septies. Le manuel — `CRM-117` (spécifié le 2026-10-26, avant le code ; révisé à l'écriture du code, décision 751)

`docs/SPEC-manual.md` §14 ; décisions 736, 740, 750 et 751. **Aucune table, aucune fonction.** Deux migrations, **`0126`** et
**`0127`**, au patron exact des pièces à envoyer (`0106` et `0107`) — appliquées en développement le 2026-10-26 et
prouvées par la suite pgTAP `0119` :

- **sous `postgres`** — le bucket **`manual`**, privé : `insert into storage.buckets (id, name, public) values
  ('manual', 'manual', false) on conflict (id) do update set public = false` ;
- **sous `supabase_admin`** (`storage.objects` appartient à `supabase_storage_admin`, patron de la migration 29) — une
  seule politique, **`manual_select`**, `for select to authenticated using (bucket_id = 'manual')`. Aucune politique
  d'insertion, de mise à jour ni de suppression : seule la clé de service écrit, par la publication
  (`docs/SPEC-manual.md` §15).
- **Pourquoi pas une fonction edge** : un worker des fonctions edge ne lit aucun fichier du disque (mesuré, décision
  751) ; et parmi elles, seule `session` reçoit `JWT_SECRET` (`docs/SPEC-edge-functions.md` §2).
- **Retrait** : `drop policy manual_select on storage.objects;` (sous `supabase_admin`), puis vider le bucket par
  l'API de stockage et `delete from storage.buckets where id = 'manual';`, avec la webapp d'avant.

## 10. Index principaux

| Table | Index |
|---|---|
| `cards` | `(channel_id, current_step_id, position)`, `(workspace_id, next_action_at)`, `(email_local_part)` unique, GIN sur `search_tsv` |
| `card_field_values` | GIN sur `value` |
| `mail_messages` | `(workspace_id, rfc822_message_id)` unique, `(card_id, sent_at DESC)`, GIN sur `search_tsv` |
| `mail_outbox` | partiel sur `status IN ('queued','sending')` trié par `next_attempt_at` |
| `contacts` | unique sur `(workspace_id, lower(email))` |
| `card_events` | `(card_id, created_at DESC)` |
| `card_revenues` | `(card_id, position)` ; partiel `(created_at, id)` sur `settled_at IS NULL` — l'onglet « À saisir » (migration `0095`, §9 sexies) |
| `card_revenue_actuals` | `(card_revenue_id, received_on, created_at)` |

---

## 11. Points à trancher avant implémentation

Consignés également dans `docs/INCONSISTENCY_REPORT.md` :

1. ~~**Disponibilité de `supabase_vault`** dans l'image PostgreSQL retenue. Repli : `pgcrypto`
   avec clé d'environnement dédiée.~~ **Tranché par `CRM-004`** : `supabase_vault` 0.3.1 est
   présente, installée et préchargée dans `supabase/postgres:17.6.1.136`. Vault est retenu, le
   repli `pgcrypto` est abandonné (`docs/JOURNAL.md`, décision 23 ; `docs/DAT.md` §8). Les
   colonnes `secret_id` ci-dessous portent donc bien une référence Vault. Contrainte
   d'exploitation associée : la clé racine vit hors de `PGDATA` et doit être sauvegardée à part
   (décision 24, `docs/DAT.md` §10).
2. **Messages sans `Message-ID`.** Certains expéditeurs non conformes n'en fournissent pas. Une
   empreinte de repli (expéditeur, date, sujet, taille) devra être définie dans la spécification
   du sous-système mail avant implémentation.
3. **Archivage d'un nœud utilisé.** L'archivage d'un nœud du catalogue encore référencé par des
   cards actives exige un plan de remappage. Comportement par défaut retenu : archivage refusé
   tant que des cards s'y trouvent.

### Migration `0189` — les actions groupées de l'inbox — `CRM-156` T1 (`0189_actions_groupees_inbox.sql` ; spécifiée le 2026-11-18, avant le code ; écrite le 2026-11-18)

*Écrit le 2026-11-18, avant le code (décisions 944 et 946) ; révisé avec le code pour les paquets (décision 949).*
Spécification : `docs/SPEC-mail-subsystem.md` §32.2 à §32.5 bis. **Aucune table, aucune colonne.** Quatre fonctions :

- **`app.inbox_scope_messages(p_scope jsonb)`** — `SECURITY DEFINER`, `search_path` vide, non exposée : valide la
  description (§32.2 ; `22023 invalid_scope`, `22023 filter_required`) et rend les messages de la portée que l'appelant
  voit — `id`, `workspace_id`, la clé de fil `app.cle_fil(references_ids, rfc822_message_id)`, `direction`.
- **`public.inbox_bulk_count(p_scope jsonb) returns table(thread_count integer, message_count integer)`** —
  `SECURITY DEFINER`, `STABLE`, `search_path` vide ; `EXECUTE` à `authenticated` seul.
- **`public.inbox_bulk_apply(p_scope jsonb, p_action text, p_argument jsonb default '{}') returns jsonb`** —
  `SECURITY DEFINER`, `search_path` vide ; `EXECUTE` à `authenticated` seul. Appelle les fonctions unitaires
  (`classify_message`, `unclassify_message`, `delete_message`, `restore_message`, `mark_messages_read`,
  `mark_message_unread`, `snooze_thread`, `wake_thread`, `set_message_label`, `request_label_evaluation`), chacune dans un
  bloc qui capte ses refus nommés (§32.5). **Un appel traite un paquet** de 2 000 messages au plus — 2 000 fils pour le
  sommeil —, après le curseur `after` de la description, et rend `next` (§32.5 bis). Ses tables de travail sont
  temporaires, détruites à la fin de la transaction.
- **`app.code_refus_unitaire(text, text)`** — `IMMUTABLE`, non exposée : le code d'un refus nommé (la liste fermée du
  §32.5, lue dans le message, ou dans le JSON de `app.raise_http_error`), `null` pour toute autre erreur — que l'action
  relève alors, faisant échouer le paquet.

*Mesuré à l'écriture* : un appel unique sur 5 000 messages prenait jusqu'à 8,2 s (supprimer), au-delà du délai de 8 s
du rôle `authenticated` ; un paquet de 2 000 prend 3,7 s pour classer et 3,2 s pour supprimer.

**Retour arrière** : supprimer les quatre fonctions ; aucune donnée n'est perdue.

### Migration `0190` — transfert, blocage d'un expéditeur, contacts depuis les expéditeurs — `CRM-156` T2 (`0190_transfert_blocage_contacts_inbox.sql` ; spécifiée le 2026-11-18, avant le code ; écrite le 2026-11-18)

*Écrit le 2026-11-18, avant le code (décisions 945 et 947) ; précisé avec le code.* Fonctions internes ajoutées à l'écriture :
`app.notifier_transfert` (la notification, une par appel), `app.adresse_bloquable` (la forme stockée, ou `invalid_address`),
`app.garde_blocage` (connecté, administrateur) ; `app.code_refus_unitaire` et `inbox_bulk_apply` repris de la `0189` avec
`recipient_not_member`, `self_transfer` et l'action `transfer`. Deux politiques nouvelles (`mail_message_transfers_lecture`,
`mail_blocked_senders_lecture`) : le compte de `public` passe à 221. Spécification : `docs/SPEC-mail-subsystem.md` §32.7, §32.8,
§32.10.

- **`public.mail_message_transfers`** : `message_id` (FK `mail_messages` `ON DELETE CASCADE`), `recipient_id` (FK
  `profiles` `ON DELETE CASCADE`), `workspace_id` (FK `workspaces` `ON DELETE CASCADE` ; celui du message, posé par la
  fonction), `transferred_by` (FK `profiles` `ON DELETE SET NULL`), `created_at`. PK `(message_id, recipient_id)`. RLS :
  lecture par qui voit le message (`app.peut_voir_message`) ; **aucun privilège d'écriture** à `authenticated`.
- **`app.message_transfere_a_moi(uuid)`** ; **la politique `mail_messages_lecture`**, **`app.peut_voir_message`** et
  **`public.concerns_me`** gagnent la voie du transfert (§32.7).
- **`public.transfer_message(uuid, uuid) returns boolean`**, **`app.transferer_message(uuid, uuid, boolean)`**,
  **`public.remove_message_transfer(uuid, uuid) returns boolean`** ; l'action `transfer` de `inbox_bulk_apply`.
- **`notifications.type`** et **`notification_preferences.type`** : la liste fermée gagne **`mail_transfer`**
  (`docs/SPEC-notifications.md` §52). Ni colonne ni sujet nouveau : `notifications_single_subject_check` et les politiques
  des notifications sont inchangées.
- **`public.mail_blocked_senders`** : `workspace_id` (FK `workspaces` `ON DELETE CASCADE`), `address`
  (`CHECK (address = lower(btrim(address)))` et la forme d'adresse de `contacts_email_check`), `blocked_by` (FK
  `profiles` `ON DELETE SET NULL`), `created_at`. PK `(workspace_id, address)`. RLS : lecture par tout membre de l'espace ;
  aucun privilège d'écriture à `authenticated`.
- **`public.blocked_sender_impact(uuid, text) returns integer`**, **`public.block_sender(uuid, text) returns jsonb`**,
  **`public.unblock_sender(uuid, text) returns boolean`** ; le déclencheur **`mail_messages_expediteur_bloque`**
  (`BEFORE INSERT` sur `mail_messages`) ; le classement automatique et la file des pastilles écartent un message reçu en
  corbeille.
- **`public.inbox_bulk_unknown_senders(p_scope jsonb)`** ; **`public.import_contacts`** gagne `p_source text default
  'import'` (`import` ou `email`), l'ancienne signature remplacée, ses droits rendus.

**Retour arrière** : supprimer le déclencheur et les fonctions nouvelles ; rendre aux politiques et aux fonctions
modifiées leur définition de la migration précédente ; rendre à `import_contacts` sa signature ; retirer `mail_transfer`
des deux listes fermées après avoir supprimé ses notifications et préférences ; supprimer les deux tables. Les transferts
et les blocages sont perdus — les mails mis à la corbeille par un blocage y restent, restaurables.

### Migration `0194` — « Seulement moi » retient les réponses reçues dans une affaire — `CRM-160` (`0194_concerne_reponses_affaire.sql` ; spécifiée le 2026-11-20, avant le code)

`docs/SPEC-mail-subsystem.md` §27.7 ; décisions 959 et 960 ; INC-363.

- **`public.concerns_me(public.mail_messages)`** est redéfinie par `create or replace`, sous la même signature : paramètre
  anonyme, `sql`, `stable`, `security invoker`, `search_path` vidé. Le corps de `0190` (les adresses personnelles, le
  transfert) gagne une disjonction, pour un message **reçu** (`direction = 'inbound'`) et **rattaché** (`card_id` non nul) :
  - (i) un message lisible du même espace et de la même clé de fil (`app.cle_fil`) a pour expéditeur une identité
    personnelle de l'appelant ;
  - (ii) l'appelant est le responsable d'un rattachement non archivé (`card_placements.owner_id`,
    `archived_at is null`) de l'affaire.
- **Aucune table, aucune colonne, aucune politique.** Aucune autre fonction n'est redéfinie : `inbox_arborescence`,
  `app.inbox_scope_messages`, `inbox_messages` et `inbox_hidden_counts` (`0193`) appellent `concerns_me(m)`.
- **Index** : `mail_messages_cle_fil_idx` (`0048`) sert le fil, `card_placements_card_channel_key` les rattachements ;
  aucun index nouveau.
- **Retour arrière** : rejouer la définition de `concerns_me` de `0190`.
- **Preuves** : pgTAP `0181`, rouge avant la migration ; `0164` révisée (n° 15).

### Migration `0195` — l'inbox d'un espace — `CRM-161` T1 (`0195_inbox_espace.sql` ; spécifiée le 2026-11-21, avant le code)

`docs/SPEC-mail-subsystem.md` §35 ; `docs/SPEC-espace-courant.md` §5, §7 ; décisions 965 et 967.

- **`public.inbox_messages`**, **`public.inbox_hidden_counts`** et **`public.inbox_arborescence`** sont **remplacées** :
  l'ancienne signature est supprimée (`drop function`), la nouvelle prend **`p_workspace_id uuid` en tête, sans défaut**. Nul,
  elles lèvent `workspace_required` (`22023`). Chaque message rendu ou compté vérifie `m.workspace_id = p_workspace_id` ; le
  reste du corps est celui de `0193`, à l'identique. Elles passent de `sql` à `plpgsql` pour le seul refus ; `stable`,
  `security invoker`, `search_path` vidé ; `authenticated` (et `service_role` pour l'arborescence, comme avant).
- **`app.inbox_scope_messages(jsonb)`** est redéfinie : la portée exige `workspace_id` (`invalid_scope` sinon), les trois
  dossiers ne retiennent que cet espace, un fil nommé d'un autre espace lève `thread_other_workspace` (`22023`).
  `inbox_bulk_count`, `inbox_bulk_apply`, `inbox_bulk_unknown_senders` ne changent pas.
- **`public.inbox_unread_by_workspace(p_only_me boolean default false)`**, nouvelle : `(workspace_id, unread_count)` pour
  chaque espace dont l'appelant est membre, `0` compris — la somme des non-lus de `inbox_arborescence`, appelée et non
  recopiée ; `sql`, `stable`, `security invoker` ; `authenticated` seul.
- **Aucune table, aucune colonne, aucune politique, aucun index.**
- **Retour arrière** : supprimer les quatre fonctions publiques, puis rejouer les sections 3 à 6 de `0193`, avec la webapp
  précédente.
- **Preuves** : pgTAP `0182`, rouge avant la migration ; `0029`, `0095`, `0143`, `0164`, `0177`, `0178`, `0180`, `0181`
  révisées (l'espace passé) ; API `e2e/api/inbox-espace.spec.ts`.

### Migration `0196` — les slugs d'espace réservés — `CRM-161` T2.a (`0196_slugs_espace_reserves.sql` ; spécifiée le 2026-11-21, avant le code)

`docs/SPEC-espace-courant.md` §15.1 ; décision 967.

- **`workspaces_slug_not_reserved`** : `check (slug <> all (array['aide', 'plateforme', 'contacts', 'objectifs', 'couts',
  'pilotage', 'temps', 'rentabilite', 'ma-journee', 'affaires-figees', 'demarrage', 'connexion', 'auth', 'inbox', 'tracks',
  'reglages']))` — l'espace est en tête du chemin des pages d'un espace ; un slug égal à un premier segment d'une route globale
  rendrait une adresse ambiguë. Refus en `23514`.
- **`public.plateforme_creer_espace`** (`0089`) est redéfinie, même signature : la violation de cette contrainte devient le
  refus nommé **`identifiant_reserve`** (`23514`), que Plateforme ▸ Espaces dit en clair ; toute autre violation garde son
  refus d'origine.
- **Constaté avant** : développement, un espace (`p2enjoy`) ; production, un espace (`crm`, lu par la session de livraison le
  2026-11-21, en lecture seule) ; aucun n'est réservé.
- **Retour arrière** : `alter table public.workspaces drop constraint workspaces_slug_not_reserved;`, puis rejouer
  `plateforme_creer_espace` de `0089`.
- **Preuve** : pgTAP `0183`, rouge avant la migration ; `0084` inchangée et verte.

### Migration `0206` — `INC-361` : le digest quotidien cite les mentions du fil d'une organisation (`0206_digest_mentions_organisation.sql` ; spécifiée le 2026-11-25, avant le code, décisions 992 et 1000)

`docs/SPEC-etiquettes-digest.md` §5.2 bis. **Une fonction redéfinie, aucune table, aucune colonne** : `app.digest_corps(uuid, uuid, timestamptz)` — son bloc des mentions
est une union des mentions d'affaires (`subject_card_id`, l'existant) et de celles du fil d'une organisation (`subject_organization_id`), par ordre de création, filtrées
par `app.can_read_card_pour` et `app.can_read_organization_for` ; le compteur de l'objet et la règle « rien à dire » les comptent. La ligne d'une organisation :
`- {nom} (organisation)`, puis `{site}/contacts/organisations/{id}#commentaire-{commentaire}`. Signature et droits inchangés. **Retour arrière** : rejouer la définition de la `0133`.
**Preuve** : pgTAP `0191`, rouge avant la migration (7 assertions en échec) ; E2E `e2e/mail/digest.spec.ts`.

### Migration `0204` — `INC-216` T1 : le fuseau de l'espace (`0204_fuseau_espace.sql` ; spécifiée le 2026-11-25, décisions 992 et 996)

`docs/SPEC-modeles-emails.md` §8.6 bis. `workspaces.timezone text not null default 'Europe/Paris'`, contrainte `workspaces_timezone_valide` (`app.is_valid_timezone`,
qui interroge `pg_timezone_names`). `public.workspace_set_timezone(p_workspace_id, p_timezone)` : l'administrateur de l'espace (`app.is_workspace_admin`) ou un
superadministrateur ; `forbidden` (42501) pour tout autre appelant **et** pour un espace inexistant (le même refus), `invalid_timezone` (22023) pour un nom
inconnu. Le déclencheur `workspaces_audit` nomme la colonne `timezone`. `public.rendre_modele_email` rend `card.next_action_at` et les champs communs
`datetime` à ce fuseau (`app.card_common_field_texte` à quatre paramètres) ; la version à trois paramètres reste en UTC, pour l'index de recherche.

### Migration `0203` — `CRM-161` T3.d : le plafond journalier compte tous les espaces de la personne (`0203_plafond_journalier_tous_espaces.sql` ; spécifiée le 2026-11-25, avant le code)

`docs/SPEC-espace-courant.md` §16.9.3 ; décision 981. *Écrite et appliquée en développement le 2026-11-25 ; Q3 tranchée par la décision 989 (le refus sans minutes, accepté).*

- **`app.saisies_temps_plafond()`** remplacée (`create or replace`, même déclencheur) : le verrou consultatif sur
  `profile_id` et `jour`, sans l'espace ; la somme des saisies de la personne ce jour-là dans **tous** les espaces
  (`SECURITY DEFINER`) ; le refus `P0001` garde son message `plafond journalier`, son détail ne dit plus de minutes ; le
  drapeau `app.track_move` respecté.
- Aucune table, colonne, politique ni fonction publique nouvelle ; les types générés ne changent pas. **Retour arrière** : la
  définition de la `0197`.
- *Précisé au code* : le déclencheur garde son entrée du drapeau `app.track_move`. **Les preuves révisées** : la `0082`
  (l'assertion 16, qui prouvait le plafond par espace, prouve le contraire ; le temps du second espace dont la suite se sert plus
  bas est posé la veille) et la `0184` (la garde du déplacement défend l'état des données d'avant — 300 + 300 minutes le même
  jour dans deux espaces —, posé déclencheurs suspendus). Preuves : pgTAP `0189` (17 assertions) ; API
  `e2e/api/plafond-tous-espaces.spec.ts` (le refus avec le jeton réel de Camille, deux écritures concurrentes une par espace).
- *Conséquence nommée* : un refus du plafond ne dit ni les minutes ni l'espace (décision 989) ; un administrateur qui saisit pour
  un collègue apprend seulement que sa journée est pleine.

### Migrations `0201` et `0202` — `CRM-161` T3.c : `organization_list` et `temps_valorise` lisent et rendent l'espace (`0201_organisations_plusieurs_espaces.sql`, `0202_temps_valorise_espace.sql` ; spécifiées le 2026-11-24, avant le code)

`docs/SPEC-espace-courant.md` §16.8. *Écrites et appliquées en développement le 2026-11-24 ; numéros pris après la
livraison de T3.b et une synchronisation.* A est la `0201`, B la `0202`.

- **A — `public.organization_list`** supprimée puis recréée : `p_workspace_id uuid default null` (gardé pour la
  compatibilité), **`p_workspace_ids uuid[] default null`** ; portée : `p_workspace_ids` non vide, sinon
  `array[p_workspace_id]`, sinon tous les espaces que la RLS laisse lire. Retour : (`id`, `name`, `domain`, `website`,
  `contacts`, `has_revenues`, **`workspace_id`**, `total_count`). `SECURITY INVOKER`, `stable` ; refus `22023`
  inchangés ; un espace non lu ne rend aucune ligne. `execute` à `authenticated` seulement.
  **Retour arrière** : la définition de la `0188`.
- **B — `public.temps_valorise`** supprimée puis recréée : retour (`profile_id`, `track_id`, `channel_id`, `card_id`,
  `minutes`, `montant`, `devise`, `shared`, **`workspace_id`**) ; le reste inchangé ; `rentabilite_affaires` non réécrite
  (corps `plpgsql`, colonnes lues par leur nom). **Retour arrière** : la définition de la `0150`.
- Aucune table, colonne ni politique nouvelle. *Corrigé avant le code* : le connecteur appelle les deux fonctions
  (`crm_organization_list`, `crm_time_report`), par le nom de leurs paramètres, et ne recopie que les colonnes qu'il
  nomme ; il n'en est pas changé.
- *Précisé au code* : `p_workspace_ids` vient **en dernier**, après `p_category_ids`, si bien que l'appel positionnel à huit
  arguments d'avant garde son sens ; le regroupement de `temps_valorise` gagne `workspace_id` sans rien scinder (une saisie
  porte l'espace de sa cible, et un déplacement de track réécrit celui de ses saisies). Preuves : pgTAP `0187` (20
  assertions) et `0188` (10) ; `0140`, `0174` et `0176` révisées (la signature, la fin du retour) ; `0082`, `0087`, `0142`
  rejouées ; empreintes de `rentabilite_affaires`, `temps_valorise` (huit premières colonnes) et `organization_list` sur un
  espace, identiques avant et après, pour l'administratrice et la lectrice.

### Migration `0200` — `CRM-165` : les consignes de la plateforme (`0200_consignes_connecteur.sql` ; spécifiée le 2026-11-24, avant le code)

`docs/SPEC-mcp.md` §18 ; décisions 980 et 983.

- **`public.connector_instructions`** `(id boolean primary key default true check (id), body text not null default '' check
  (char_length(body) <= 4000), updated_at timestamptz, updated_by uuid references profiles on delete set null, base text,
  base_published_at timestamptz)` — une ligne, posée par la migration ; RLS activée sans politique ; aucun privilège client.
- **Fonctions**, `SECURITY DEFINER`, `search_path` vide : `public.platform_connector_instructions()` et
  `public.platform_set_connector_instructions(text)`, super-administrateur seul (`app.exiger_superadmin`), accordées à
  `authenticated` ; `public.connector_instructions_text()` et `public.connector_instructions_publish_base(text)`,
  `service_role` seul.
- **`plateforme_journal_geste_check`** admet `connector_instructions_set`.
- **Preuves** : pgTAP (la forme, la garde, la normalisation, la borne, l'écriture identique sans journal, le geste sans le
  texte) ; API par requête directe.
- *Précisé au code* : le refus de la garde est `42501 reserve_aux_superadministrateurs` ; la normalisation retire les blancs
  et fins de ligne des bords par `regexp_replace(…, '^\s+|\s+$', '')` après `CRLF` → `LF` ; la ligne est verrouillée
  (`for update`) le temps d'une écriture. Preuves : pgTAP `0186` (22 assertions) ; API `e2e/api/consignes-connecteur.spec.ts`
  (6 cas).
- **Retour arrière** : supprimer les quatre fonctions et la table ; reposer la contrainte sans le geste. Le service `mcp`
  sans la table rend le socle seul (son mode dégradé).

### Migration `0199` — `CRM-163` : le bail de la passe des pastilles (`0199_bail_passe_pastilles.sql` ; spécifiée le 2026-11-21, avant le code)

`docs/SPEC-ia.md` §16.3 ; `docs/SPEC-mail-subsystem.md` §31.5 ; décision 973.

- **`app.label_pass_lease`** `(id boolean primary key default true check (id), leased_until timestamptz)` — une ligne,
  posée par la migration, libre ; aucun privilège client.
- **`app.pastilles_reveiller()`** redéfinie, reprise de `0184` : prend le bail (`leased_until = now() + 160 s`) s'il est libre
  ou échu, sinon rend nul sans appeler.
- **`public.release_label_pass()`** `returns void`, `SECURITY DEFINER`, `search_path` vide, `service_role` seul : libère le
  bail.
- **Preuves** : pgTAP (le bail pris, refusé, libéré, échu ; le refus à `authenticated`).
- **Retour arrière** : redéfinir `app.pastilles_reveiller` depuis `0184`, supprimer la fonction et la table.

### Migration `0198` — `CRM-162` T2 : ce que l'écran du déplacement lit et ce que le journal nomme (`0198_deplacement_track_ecran.sql` ; écrite le 2026-11-21, avec le code de l'écran)

`docs/SPEC-deplacement-track.md` §10, §13 ; `docs/DESIGN_SYSTEM.md` §5.112.

- **`public.plateforme_tracks(p_ws uuid) returns table (id uuid, name text, slug text, channels integer, cards integer,
  trashed boolean)`**, `STABLE`, `SECURITY DEFINER`, `search_path` vide, `authenticated` seulement — les tracks d'un espace, le
  nombre de leurs channels vivants et de leurs affaires distinctes, la corbeille en dernier. Super-administrateur seul
  (`app.exiger_superadmin`) : il n'est pas membre de tous les espaces, et la RLS de `tracks` ne lui montrerait rien. Le patron
  de `plateforme_membres`.
- **`public.move_track`** redéfinie, reprise de `0197` : seule change l'écriture des **noms des deux espaces**
  (`from_name`, `to_name`), ajoutés à la cible de la ligne `track_moved` de `plateforme_journal` et à la charge de
  l'événement `track_moved` de chaque affaire — le journal et l'historique les affichent sans lire un espace que leur
  lecteur ne voit peut-être pas.
- **Preuves** : pgTAP `0184` (40 assertions, dont quatre nouvelles : la liste et son refus à qui n'est pas
  super-administrateur, les noms dans le journal et dans l'événement) ; E2E `e2e/ui/deplacement-track.spec.ts`.
- **Retour arrière** : supprimer `plateforme_tracks` ; redéfinir `move_track` depuis `0197` (les noms déjà écrits restent,
  sans effet : l'écran lit un champ absent comme vide).

### Migration `0197` — `CRM-162` T1 : déplacer un track entier d'un espace à un autre (`0197_deplacement_track.sql` ; spécifiée le 2026-11-21, avant le code ; écrite le 2026-11-21)

`docs/SPEC-deplacement-track.md` ; décisions 964, 966 et 968.

- **`public.card_address_aliases`** `(workspace_id uuid, email_local_part text, card_id uuid, created_at timestamptz)` — PK
  `(workspace_id, email_local_part)` ; l'ancienne adresse d'une affaire déplacée, qui continue d'aboutir (§8) ; écrite par la
  seule fonction de déplacement ; aucune écriture accordée à l'API.
- **`public.track_moves`** `(id, track_id, track_slug, from_workspace_id, to_workspace_id, moved_by, moved_at)` — la trace de
  chaque déplacement, lue par la redirection des adresses (§12) ; lecture sous la RLS du track.
- **Fonctions** : `public.track_move_preview(uuid, uuid) returns jsonb` (rien n'est écrit) ; `public.move_track(uuid, uuid,
  text) returns jsonb` (une transaction) ; `public.track_current_address(text, text)` ; `app.move_message_to_workspace(uuid,
  uuid)` ; `public.classer_message_automatiquement` redéfinie (règle 1 bis, filiation par alias). Super-administrateur seul
  (`app.exiger_superadmin`) pour l'aperçu et le déplacement.
- *Précisé au code* :
  - **toutes les clés étrangères composites** deviennent `DEFERRABLE INITIALLY IMMEDIATE`, et non les seules qui portent
    `workspace_id` : l'appariement d'un workflow réécrit aussi des couples (rattachement, workflow) et (workflow, étape) ;
    rien ne change hors du déplacement, qui seul les diffère ;
  - **dix-huit fonctions de déclencheurs** reprises de leur définition vivante, avec une garde en tête : sous le drapeau
    `app.track_move = 'on'`, que seule la fonction de déplacement pose pour sa transaction, elles laissent passer ;
  - `card_events_type_check` et `plateforme_journal_geste_check` admettent `track_moved` ;
  - **les fonctions internes** : `app.track_move_scope`, `app.track_move_shared_workflows`, `app.workflow_signature`,
    `app.track_move_matches`, `app.track_move_people`, `app.track_move_refusals`, `app.track_move_copy_workflow`,
    `app.track_move_map_workflow` ; aucune n'est accordée à l'API ;
  - **les lignes déplacées s'écrivent sans identité de requête** : un déclencheur qui pose son auteur les attribuerait sinon
    au super-administrateur — relevé au premier essai, qui bloquait le retour ; le journal nomme l'acteur ;
  - la clé d'un champ commun créé, si elle est prise à l'arrivée, est suffixée de quatre caractères (`-xxxx`, le motif de
    `card_common_fields_key_check`).
- **Preuves** : pgTAP `0184` (36 assertions) ; `0016`, `0019`, `0061`, `0062`, `0098` et `0133` révisées (une politique, un
  type d'événement, des clés différables, deux fonctions « introuvable ») ; API `e2e/api/deplacement-track.spec.ts`.
- **Retour arrière** : supprimer les fonctions nouvelles et les deux tables, redéfinir `classer_message_automatiquement` depuis
  `0190` et les dix-huit gardes depuis leurs migrations d'origine, reposer les deux contraintes ; les clés différables
  peuvent le rester (sans effet hors d'un `set constraints`) ; un track déjà déplacé reste où il est (le déplacement inverse
  le ramène).

### Migration `0193` — les pastilles cachées : le drapeau, Spam cochée, la liste de l'inbox et la recherche masquées — `CRM-159` T1 (`0193_pastilles_cachees.sql` ; spécifiée le 2026-11-20, avant le code)

`docs/SPEC-mail-subsystem.md` §31.13 ; décisions 957 et 958. *Renumérotée de `0194` en `0193` le 2026-11-20* : `CRM-160` (`concerns_me`) devait migrer en premier et prend `0194` ;
cette migration ne redéfinit pas `public.concerns_me`, elle l'appelle — l'ordre des deux est indifférent.

- **`public.mail_labels.hidden`** `boolean not null default false` ; aucune politique nouvelle : la politique `UPDATE`
  des administrateurs le couvre (§31.3). *Précisé au code* : les privilèges de `mail_labels` sont posés colonne par
  colonne (`0183`) ; la colonne reçoit `insert (hidden)` et `update (hidden)` pour `authenticated` — la politique juge la
  ligne, et une lectrice qui écrit le drapeau ne touche rien (pgTAP `0180` n° 5).
- **Spam cochée** : `update … set hidden = true where lower(btrim(name)) = 'spam'`, dans chaque espace ; le déclencheur
  des défauts (`0183`) est redéfini pour poser « Spam » cachée dans un espace créé.
- **Le masquage** : *précisé au code*, une seule fonction ensembliste, `app.mail_hidden_threads() returns table
  (workspace_id uuid, thread_key text, hidden_label_ids uuid[])`, `SECURITY DEFINER`, chaque message passé par
  `app.peut_voir_message` — les fils qui portent une pastille cachée, avec ces pastilles. Chaque lecture la matérialise
  une fois puis l'anti-joint, au lieu d'un appel par message : le nombre de fils de spam est petit devant l'inbox. Servie
  par `mail_message_labels_filtre_idx` (`0183`). Les deux fonctions par fil d'abord prévues ne sont pas créées.
- **Les lectures** : `public.inbox_messages(uuid, boolean, uuid[], text, integer) returns setof public.mail_messages` et
  `public.inbox_hidden_counts(uuid, boolean, uuid[], text, boolean)`, `SECURITY INVOKER` ; `public.inbox_arborescence`
  et `app.inbox_scope_messages` redéfinies, reprises de leur définition vivante (`0175`, `0189`) ;
  `app.search_query(text) returns tsquery`, extraite de `public.recherche_globale` (reprise de `0168`), qui écarte les
  messages des fils masqués ; `public.search_hidden_mail_counts(text)`, qui rend aussi le nom de l'espace de chaque
  pastille (la palette nomme celui d'une pastille étrangère à l'espace courant). `authenticated` seulement sur les
  fonctions publiques nouvelles.
- **Preuves** : pgTAP `0180` (34 assertions) ; `0177` révisée (« Lead » au lieu de « Spam », devenue cachée) ; les pgTAP
  de la recherche, de l'arborescence, des pastilles et des actions groupées restent vertes ; API
  `e2e/api/pastilles-cachees.spec.ts`.
- **Retour arrière** : redéfinir les quatre fonctions reprises depuis leurs migrations d'origine, supprimer les fonctions
  nouvelles, puis la colonne ; aucune donnée n'est perdue hors le drapeau lui-même.

### Migration `0192` — l'espace sans domaine a son refus nommé, et une relance due s'arrête — `CRM-157` T1 (`0192_domaine_absent_envoi.sql` ; spécifiée le 2026-11-19, avant le code ; écrite le 2026-11-19)

`docs/SPEC-mail-subsystem.md` §33.2, §33.2 bis ; décisions 951, 953 et 955.

**Le défaut.** Sans `workspaces.inbound_domain`, l'adresse de réponse d'une affaire ne se compose pas.
`queue_outbound_email` le refusait par `card_not_available` — l'écran disait « affaire indisponible » ; et
`app.executer_sequences_relance` ne contrôlait rien : `array[null]` a une longueur de 1, `mail_outbox_destinataire`
passait, et une relance partait en file avec un destinataire nul. Prouvé par la pgTAP `0179`, huit assertions rouges avant
la migration.

**Ce qui change.**
- `card_sequence_enrollments_motif_borne` admet une sixième fin, **`workspace_reply_domain_missing`** (élargie seulement
  si elle ne l'est pas) ;
- `public.queue_outbound_email` — donc `public.send_email_draft`, qui l'appelle — et `public.armer_sequence_relance`
  refusent un espace sans domaine par **`workspace_reply_domain_missing`** (`23514`), au rang où tombait le
  `card_not_available` du domaine : une affaire indisponible reste dite d'abord ;
- `app.executer_sequences_relance` ferme l'inscription due d'un espace sans domaine par ce motif, sans rien mettre en file.

Les trois corps sont repris de leur définition en vigueur (`0106`, `0149`, `0158`) hors ces lignes ; l'ACL est redite. Ni
table, ni colonne, ni politique, ni donnée.

**Retour arrière** : rejouer les trois définitions d'avant ; resserrer la contrainte exige qu'aucune inscription ne porte
`workspace_reply_domain_missing`.

### Migration `0191` — la préférence des transferts de mails s'écrit — `CRM-156` T4 (`0191_preference_transfert_mails.sql` ; écrite le 2026-11-18)

**Le défaut.** La `0190` a ouvert `mail_transfer` dans les deux listes fermées (`notifications_type_check`,
`notification_preferences_type_check`), mais `public.definir_preference_notification` (`0067`), l'unique chemin d'écriture
d'une préférence (`docs/SPEC-notifications.md` §46.3), tient sa propre liste écrite en dur — `p_type not in ('mention')`.
La case « Recevoir les transferts de mails » (`docs/DESIGN_SYSTEM.md` §5.109 bis) aurait reçu `preference_type_inconnu`.
Trouvé en branchant cette case ; prouvé par la pgTAP `0178`, assertions 39 et 40, rouges avant la migration.

**Ce qui change.** `definir_preference_notification` est redéfinie (`create or replace`), le refus nommé portant sur la
liste ('mention', 'mail_transfer') — le miroir des deux `check`. Le reste du corps est celui de la `0067`. Ni table, ni
colonne, ni politique, ni donnée. L'ACL est redite (`revoke` de `public` et `anon`, `execute` à `authenticated` et
`service_role`).

**Exige** la `0190`. **Retour arrière** : rejouer le corps de la `0067` ; les lignes `mail_transfer` déjà écrites restent
valides au regard du `check`, et la lecture (`app.notification_consentie`) les applique toujours.

### Migration `0188` — les commentaires et les catégories d'une organisation — `CRM-153` T1 (`0188_commentaires_categories_organisations.sql` ; spécifiée le 2026-11-18, avant le code ; écrite le 2026-11-18)

`docs/SPEC-organisations.md` §9.1, §9.2 ; décisions 932, 939 et 942.
- **`organization_categories`** : `id`, `workspace_id` (clé, `ON DELETE CASCADE`), `name` (rogné, 1 à 40), `color` (liste
  fermée des étiquettes), `archived_at`, `created_by` (`ON DELETE SET NULL`), `created_at`, `updated_at` ; unique
  `(workspace_id, lower(name))` ; `unique (id, workspace_id)` pour la clé composée des poses. RLS : lecture membre ;
  `INSERT` et `UPDATE` administrateur ; aucun `DELETE`.
- **`organization_category_links`** : `organization_id`, `category_id`, `workspace_id`, `created_by`, `created_at` ; clé
  `(organization_id, category_id)` ; `(category_id, workspace_id)` vers le catalogue ; déclencheur `BEFORE INSERT`
  (`category_archived`, `category_other_workspace`, 22023). RLS : lecture membre ; `INSERT` et `DELETE` business
  developer et administrateur.
- **`organization_comments`** : la forme de `card_comments` (`organization_id` au lieu de `card_id`), `body` de 1 à
  10 000 ; déclencheurs `before_insert` et `before_update` (pierre tombale, colonnes figées, modération limitée). RLS :
  lecture membre ; `INSERT` auteur et business developer ou administrateur ; `UPDATE` auteur qui le reste ; modération
  administrateur.
- **`organization_comment_mentions`** : la forme de `card_comment_mentions` ; déclencheur `BEFORE INSERT`
  (`comment_not_found`, `comment_deleted`, `mention_destinataire_sans_acces`) ; `AFTER INSERT` qui notifie.
- **`notifications.subject_organization_id`** (`uuid null`, `ON DELETE CASCADE`) ; `check` : au plus un sujet ; les
  politiques de lecture et de marquage gagnent la clause du sujet organisation.
- **Fonctions** : `app.can_read_organization(uuid)`, `app.can_write_organization(uuid)`,
  `app.can_read_organization_for(uuid, uuid)` ; `organization_list` remplacée, avec `p_category_ids uuid[] default null`.
- **Aucune donnée** : aucune catégorie par défaut (décision 939).
- **Retour arrière** : retirer les quatre tables, la colonne et les fonctions, et rétablir `organization_list` de la `0186` ;
  les commentaires et catégories saisis entre-temps sont perdus — à dire avant.
- *Précisé au code (2026-11-18)* :
  - le nom d'une catégorie est rogné par le déclencheur `app.organization_categories_before_write` avant que l'index
    unique `(workspace_id, lower(name))` ne le compare ; ce déclencheur pose aussi l'auteur et les horodatages, fige
    l'espace, l'auteur et la création, et prend l'heure d'archivage de la base (une date envoyée est ignorée) ;
  - une pose ou un commentaire sur une organisation que l'appelant ne lit pas est refusé `P0001 organization_not_found` ;
    une catégorie que l'appelant ne lit pas reçoit le même refus qu'une catégorie d'un autre espace,
    `category_other_workspace`, et rien ne trahit son existence ;
  - `app.organization_of_comment(uuid)`, `SECURITY DEFINER`, sert aux politiques des mentions (la forme de
    `app.card_du_commentaire`) ; la notification est écrite par `app.notifications_after_organization_mention` ;
  - `subject_organization_id` est tenue par une clé composée `(subject_organization_id, workspace_id)` vers
    `organizations (id, workspace_id)`, comme `subject_card_id` ; le `check` s'appelle `notifications_single_subject_check` ;
  - privilèges de colonne : `INSERT (workspace_id, name, color)` et `UPDATE (name, color, archived_at)` sur le catalogue ;
    `INSERT (organization_id, category_id)` et `DELETE` sur les poses ; `INSERT (organization_id, author_id, body)` et
    `UPDATE (body, deleted_at)` sur le fil ; `INSERT (comment_id, profile_id)` et `DELETE` sur les mentions ;
  - **ni journal d'audit ni recherche globale** pour le fil d'une organisation, que la spécification ne demande pas — à la
    différence de `card_comments` ; **le résumé quotidien ne compte pas** les mentions d'une organisation (INC-361).

### Migration `0186` — les tracks d'une organisation et la liste paginée — `CRM-152` T1 (`0186_liste_organisations.sql` ; spécifiée le 2026-11-18, avant le code ; écrite le 2026-11-18)

`docs/SPEC-organisations.md` §8.1, §8.2 ; décisions 931 et 936.
- `public.organization_tracks(p_organization_ids uuid[])`, `SECURITY INVOKER`, `stable` : (`organization_id`, `track_id`,
  `name`, `slug`, `color`, `icon`) — contact lié par `card_contacts` à une affaire hors corbeille, placée par un rattachement
  ni archivé ni à la corbeille dans un channel puis un track ni archivés ni à la corbeille ; sous la RLS de chaque table.
- `public.organization_list(p_workspace_id uuid, p_search text, p_track_ids uuid[], p_revenues text, p_sort text,
  p_descending boolean, p_limit integer, p_offset integer)`, `SECURITY INVOKER`, `stable` : (`id`, `name`, `domain`,
  `website`, `contacts`, `has_revenues`, `total_count`) ; refus `22023 invalid_revenues_filter`, `22023 invalid_sort`.
- `contacts` compte les contacts que l'appelant lit ; `has_revenues` ignore une affaire à la corbeille.
- `execute` à `authenticated` seulement ; aucune table ni politique nouvelle.
- **Retour arrière** : retirer les deux fonctions ; une webapp et un connecteur antérieurs ne les appellent pas.

### Migration `0187` — réorganiser les channels d'un track — `CRM-154` T2 (`0187_reorganiser_channels.sql` ; spécifiée le 2026-11-18, avant le code)

*Écrit le 2026-11-18, avant le code (décisions 935 et 938).* Spécification : `docs/SPEC-administration-arborescence.md`
§15.2.

- **`public.reorder_channels(p_track_id uuid, p_channel_ids uuid[]) returns integer`**, `plpgsql`, `volatile`,
  `security invoker`, `set search_path = ''` : les channels actifs du track (`archived_at` et `deleted_at` nuls) reçoivent
  les positions 1 à n dans l'ordre du tableau, en une instruction ; elle rend n.
- **Refus** : `channel_order_required`, `channel_order_duplicated`, `channel_order_incomplete` (`23514`) ;
  `channel_reorder_forbidden` (`42501`) quand la politique `channels_maj_admin` a écarté une ligne — l'appel est annulé
  en entier.
- **Aucune table, colonne, contrainte, politique ni déclencheur** n'est modifié. **Privilèges** : `execute` retiré à
  `public` et `anon`, accordé à `authenticated` et `service_role`.

**Retour arrière** : `drop function public.reorder_channels(uuid, uuid[])`. Les positions déjà écrites restent valides
(des entiers dans une colonne `numeric`) ; l'arborescence d'avant les relit sans conversion.

### Migration `0185` — les prompts du connecteur MCP — `CRM-149` T1 (`0185_prompts_connecteur.sql` ; écrite le 2026-11-17)

*Écrit le 2026-11-17, avant le code (décision 930).* Spécification : `docs/SPEC-mcp.md` §17.2 à §17.4.

- **`public.mcp_prompts`** : `id`, `workspace_id` (FK `workspaces` `ON DELETE CASCADE`), `key` (`^[a-z0-9]+(-[a-z0-9]+)*$`,
  2 à 40 caractères, unique par espace), `title` (1 à 80, resserré), `description` (1 à 300, resserré), `body` (1 à 8 000
  une fois resserré), `created_at`, `updated_at` (`app.set_updated_at`), `created_by`, `updated_by` (FK `profiles`
  `ON DELETE SET NULL`, posés par un déclencheur depuis `auth.uid()`). *Précisé au code* : `body` est resserré des
  blancs **et des fins de ligne** (`btrim(body, E' \t\r\n')`) — un texte fait de lignes vides est vide, ce que la
  preuve pgTAP a trouvé ; `created_by` ne change jamais après l'insertion.
- **RLS** : lecture par tout membre (`app.is_workspace_member`) ; insertion, modification et suppression par
  l'administrateur de l'espace (`app.is_workspace_admin`). **Privilèges** : `SELECT` à `anon` et `authenticated` ;
  `INSERT (workspace_id, key, title, description, body)`, `UPDATE (key, title, description, body)` et `DELETE` à
  `authenticated`.
- **Les défauts** : `app.seed_default_mcp_prompts(uuid)`, `SECURITY DEFINER`, cinq lignes, `on conflict do nothing` ;
  le déclencheur `workspaces_default_mcp_prompts` (`after insert on workspaces`) ; la migration l'appelle pour chaque
  espace existant.
- **Aucune ligne au journal d'audit** (décision 930), comme `mail_labels` et `card_labels`.

**Retour arrière** : supprimer le déclencheur `workspaces_default_mcp_prompts`, les fonctions
`app.seed_default_mcp_prompts`, `app.mcp_prompts_auteurs`, puis la table. Les prompts ajoutés ou modifiés par les
administrateurs sont perdus : un `pg_dump` de la table d'abord, si on veut les garder.

### Migration `0184` — la cadence de l'évaluation des pastilles — `CRM-141` T2 (`0184_cadence_pastilles.sql` ; `docs/SPEC-mail-subsystem.md` §31.5)

*Écrit le 2026-11-11 avec le code (décisions 883 et 923).* Le patron de la migration `0140` (les webhooks), repris.

- **Le secret d'appel** `p2enjoy-pastilles-dispatch`, tiré au hasard dans Vault à la première application ;
  `public.verify_label_dispatch(text) returns boolean`, `SECURITY DEFINER`, exécutable par `service_role` seul.
- **Le réveil** `app.pastilles_reveiller()` : si une évaluation est due (en attente, échéance passée, sans réservation
  vivante, message hors corbeille), un `net.http_post` vers `http://functions:9000/ia/pastilles/evaluer` avec le secret,
  borné à 150 s ; sinon rien. **En développement seulement**, si le secret `p2enjoy-pastilles-simulateur` existe — le seed
  le pose —, l'appel porte aussi `x-ia-simulateur` avec sa valeur.
- **La tâche** `pg_cron` `p2enjoy-pastilles-evaluation`, chaque minute.

**Retour arrière** : `select cron.unschedule('p2enjoy-pastilles-evaluation')`, puis supprimer les deux fonctions ; le
secret peut rester dans Vault. Aucune donnée n'est touchée.

### Migration `0183` — les pastilles d'un mail — `CRM-141` T1 (`0183_pastilles_mail.sql` ; `docs/SPEC-mail-subsystem.md` §31)

*Écrit le 2026-11-11, avant le code (décisions 883, 923, 924 et 926).* Les colonnes et les contraintes des trois tables
sont celles du §31.2 de `docs/SPEC-mail-subsystem.md` ; leurs règles d'accès, celles du §31.3.

- **`public.mail_labels`**, **`public.mail_message_labels`**, **`public.mail_label_evaluations`** : RLS activée sur les
  trois ; `SELECT` à `authenticated` (et `anon`, pour zéro ligne plutôt qu'une erreur de privilège) ; `INSERT` et
  `UPDATE` de `mail_labels` aux administrateurs de l'espace ; **aucun** privilège d'écriture d'`authenticated` sur les
  deux autres ; `DELETE` à personne par l'API.
- **Fonctions** : `public.set_message_label(uuid, uuid, boolean)` et `public.request_label_evaluation(uuid)`, `SECURITY
  DEFINER`, gardées par `app.peut_voir_message` et le rôle de l'espace du message (`admin`, `business_developer`) ;
  `public.claim_label_evaluations(int)` et `public.record_label_evaluation(uuid, uuid[], text)`, `SECURITY DEFINER`,
  exécutables par `service_role` seul.
- **Déclencheurs** : l'entrée de chaque message `inbound` dans la file (`AFTER INSERT` sur `mail_messages`) ; les neuf
  pastilles par défaut de chaque espace créé (`AFTER INSERT` sur `workspaces`) ; `updated_at` de `mail_labels`.
- **Données** : les neuf pastilles par défaut dans chaque espace existant ; tous les messages `inbound` existants, hors
  corbeille, inscrits en `pending`, `priority = 1` (décision 923).
- **Index** : la file due — `(priority, requested_at)` sur `mail_label_evaluations` où `state = 'pending'` ; le filtre de
  la liste — `(label_id, message_id)` sur `mail_message_labels` où `applied`.

**Les pastilles par défaut** (décision 883), modifiables :

| Nom | Couleur | Descriptif pour le modèle |
|---|---|---|
| Spam | `danger` | Courrier indésirable : publicité non sollicitée, arnaque, hameçonnage, message sans rapport avec l'activité. |
| Lead | `success` | Un prospect qui s'intéresse à nos services : demande d'information, de rendez-vous ou de premier échange. |
| Devis / commande | `brand` | Une demande de devis, l'acceptation d'un devis, un bon de commande ou la confirmation d'une commande. |
| Facture / paiement | `accent` | Une facture reçue ou à émettre, une relance de paiement, un avis de virement ou une question de règlement. |
| Support client | `brand` | Un client existant qui signale un problème, pose une question d'usage ou demande une assistance. |
| Partenariat | `success` | Une proposition de partenariat, de collaboration, de sponsoring ou de co-production. |
| Recrutement | `neutral` | Une candidature, une offre d'emploi, une demande de stage ou un échange avec un cabinet de recrutement. |
| Newsletter | `neutral` | Une lettre d'information, une publication périodique ou un envoi groupé auquel on est abonné. |
| Administratif | `neutral` | Une démarche administrative, juridique, fiscale ou sociale : impôts, banque, assurance, organismes publics. |

*Précisé à l'écriture du code* : une colonne `claimed_at` s'ajoute à `mail_label_evaluations` — l'heure de la prise —,
pour qu'une demande reçue pendant une passe ne se perde pas à sa clôture ; la garde commune des deux gestes est
`app.label_gesture_guard`. Les gardes de catalogue sont révisées, non relâchées : 202 politiques (`pgTAP 0016`) et 42
fonctions « introuvable » (`pgTAP 0133`).

**Retour arrière** : supprimer les déclencheurs, les quatre fonctions et les trois tables ; aucune table existante n'est
modifiée. La seconde migration (`CRM-141` T2 : `verify_label_dispatch`, le secret dans Vault et la cadence `pg_cron`) est
décrite avec sa tranche.

### Migration `0182` — l'espace d'un message de la corbeille, pour l'ancre du connecteur (`CRM-138` T4 ; spécifiée le 2026-11-11, avant le code)

`docs/SPEC-mail-subsystem.md` §29.8 (précisé) ; `docs/SPEC-mcp.md` §9.2 (CRM-138).
- `public.trashed_message_workspace(p_message_id uuid) returns uuid`, `SECURITY DEFINER`, `stable`, `search_path` vide,
  `authenticated` seulement : l'espace du message s'il est en corbeille ET visible de l'appelant
  (`app.message_en_corbeille_visible`, la règle de `trashed_messages`) ; `NULL` sinon — inconnu, non effacé, ou effacé par un
  autre sans administrer l'espace, indiscernables.
- Aucune donnée ; ne révèle rien que `trashed_messages` ne rende déjà.
- **Retour arrière** : retirer la fonction ; un connecteur antérieur ne l'appelle pas.

### Migration `0181` — la capacité « effacer aussi dans la boîte mail », rendue sur le message (`CRM-138` T3 ; spécifiée le 2026-11-11, avant le code)

`docs/SPEC-mail-subsystem.md` §29.1 (précisé), §29.3 point 4 ; `docs/SPEC-droits-interface.md` §2.1 (le patron).
- `public.mailbox_trash_permitted(m public.mail_messages) returns boolean`, colonne calculée `SECURITY INVOKER`, `stable` :
  `app.peut_ecrire_boite_du_message(m.id)`. `execute` à `anon`, `authenticated`, `service_role`, pour le motif de la `0091`
  (zéro ligne plutôt qu'une erreur de privilège).
- Condition suffisante de refus, jamais nécessaire : `delete_message` refuse de toute façon (`no_writable_mailbox`).
- **Retour arrière** : retirer la fonction ; une webapp antérieure ne la demande pas.

### Migration `0180` — effacer un message : la corbeille de l'inbox, le déplacement IMAP (`CRM-138` T1 ; spécifiée et écrite le 2026-11-11)

`docs/SPEC-mail-subsystem.md` §29 ; décisions 878 et 917.
- `mail_messages` : `deleted_at timestamptz`, `deleted_by uuid` (`profiles`, `on delete set null`) ; déclencheur qui pose
  `now()` et `auth.uid()` au passage en corbeille et les fige ; index partiel sur `deleted_at` non nul.
- Table `mail_trash_moves` (§29.2) : `state` fermé (`pending`, `done`, `failed`, `cancelled`), `attempts >= 0`, clés
  étrangères en cascade vers le message et la boîte ; RLS en lecture seule, aucune écriture pour `authenticated`.
- `app.peut_ecrire_boite_du_message(uuid)` ; `public.delete_message(uuid, boolean)`, `public.restore_message(uuid)`,
  `public.trashed_messages(uuid)` (`SECURITY DEFINER`, `authenticated`) ; `public.trash_moves_to_process(int)`,
  `public.trash_move_record(...)`, `public.mail_messages_to_purge(int)`, `public.purge_mail_message(uuid)` (`service_role`).
- La politique `mail_messages_lecture` exclut `deleted_at is not null` ; quatre fonctions `SECURITY DEFINER` reçoivent le
  filtre (§29.4) — `app.peut_voir_message`, `app.health_last_contact`, `public.messages_a_ranger`, `public.prepare_email`.
- `app.peut_ecrire_boite_du_message`, `app.peut_ecrire_message`, `app.message_en_corbeille_visible` (et `…_par_id`, pour la
  politique de `mail_trash_moves`) ; le journal d'audit admet `mail_message` (purge, famille `retention`).
- Types d'événement `mail_deleted` et `mail_restored` admis au fil de l'affaire.
- **Retour arrière** : retirer les fonctions nouvelles, reposer les quatre fonctions et la politique de leur migration
  d'origine, la contrainte de `card_events` et celle du journal d'audit de la `0176`, puis `mail_trash_moves` et les deux colonnes — un message en corbeille redevient visible.

### Migration `0179` — le `Content-ID` d'une pièce jointe — `CRM-140` T1 (`0179_mail_attachments_content_id.sql`, écrite le 2026-11-11)

`docs/SPEC-mail-subsystem.md` §30.6 ; décisions 881 et 918.
- `mail_attachments.content_id text null`, le `Content-ID` de la partie sans ses chevrons ; contrainte nommée
  `mail_attachments_content_id_borne` (1 à 255 caractères lorsqu'il est présent).
- Aucune politique nouvelle : la colonne se lit sous la RLS de la pièce, son fichier sous la politique de stockage `0029`.
- **Retour arrière** : retirer la colonne. Une webapp et un `mail-sync` antérieurs l'ignorent.
