# Spécification — Le connecteur MCP du CRM

Unités de backlog : `CRM-102` (socle : service, mandataire OAuth, connexion longue, registre),
`CRM-103` (administration dans la webapp), `CRM-104` (outils, une tranche par famille), `CRM-149` (les prompts, §17) —
`docs/BACKLOG.md`.
Décision : `docs/JOURNAL.md` 627 (arbitrages A1 à A4 du responsable, décisions techniques D1 à D8,
2026-10-20).
Documents liés : `docs/SPEC-plateforme.md` (superadministrateurs, amorçage, journal),
`docs/SPEC-session-sso.md` (échangeur, jeton interne, admission), `docs/SPEC-permissions-rls.md`,
`docs/SSO.md`, `docs/SPEC-session-sso.md` §12 (le client confidentiel du CRM), `docs/SCHEMA.md` §9 quinquies,
`docs/DAT.md` §3 et §7, `docs/SPEC-deploiement-spark.md`, `docs/DESIGN_SYSTEM.md` (section
« Connecteur MCP », écrite avec `CRM-103`), `docs/manual.md` (chapitre 33 du plan public, écrit avec `CRM-103`).
Modèle éprouvé : le connecteur Evoliz du même responsable (`p2enjoy-evoliz`, en production depuis le
2026-10-06), dont le mandataire OAuth, la garde d'entrée et la connexion longue sont repris.

Écrite le 2026-10-20 **avant la première ligne de code**.

---

## 1. Objet et principe

Un **serveur MCP distant** permet de piloter le CRM depuis un assistant — Claude (web, Desktop, Code)
ou ChatGPT. Il couvre les tracks, les channels, les affaires, les contacts, les budgets et les coûts,
les recettes et la rentabilité (depuis `CRM-108`), les saisies de temps, les objectifs et la messagerie.

**Le principe tient en une phrase (arbitrage A2) :** le connecteur agit **sous l'identité de la
personne connectée**, à travers la même API et les mêmes règles que la webapp. La **matrice** du
connecteur restreint en plus ce que l'assistant peut faire en son nom. Il en découle :

> **droit effectif = matrice du connecteur ∩ droits de la personne dans le CRM.**

- La matrice **ne donne jamais plus** que le CRM. Accorder `cards:create` sur un espace dont la
  personne est lectrice n'ouvre rien : la RLS refuse.
- La RLS et les règles métier — gardes de transition, plafond de temps, corbeille — restent les
  **seuls juges** de la donnée. Le connecteur n'a **aucun chemin parallèle** : il appelle les tables
  et les RPC que la webapp appelle.
- Un **superadministrateur** (`docs/SPEC-plateforme.md` §2) franchit la matrice, comme dans Evoliz.
  Il ne franchit **jamais** la RLS.

## 2. Composant et hébergement — décisions D1 et D4

### 2.1 Le service `mcp`

Le service est écrit en Python 3.13 avec FastMCP (`4.0.11`, SDK MCP `2.3.0`, versions épinglées dans
`mcp/requirements.txt` — `requirements.lock` dans Evoliz et ici jusqu'à `CRM-121`, décision 763), sous Uvicorn, avec `httpx`.

| Module | Rôle | Origine |
|---|---|---|
| `mcp/crm_mcp/reglages.py` | configuration (§10) ; refuse de démarrer en nommant chaque variable manquante | nouveau |
| `mcp/crm_mcp/autorisation.py` | mandataire OAuth adossé au realm `lelabs` (§3), vérificateur du rôle, admission (§4) | repris d'`evoliz_mcp/autorisation.py` |
| `mcp/crm_mcp/garde.py` | garde d'entrée ASGI : corps bornés, débit, purge (§3.5) | repris d'`evoliz_mcp/garde.py` |
| `mcp/crm_mcp/jeton_interne.py` | frappe du jeton interne (§5) | nouveau |
| `mcp/crm_mcp/crm.py` | client de PostgREST et des RPC sous le jeton interne : délais, reprises, traduction des refus | nouveau |
| `mcp/crm_mcp/registre.py` | appels des RPC `mcp_*` sous la clé de service (§7) | nouveau |
| `mcp/crm_mcp/politique.py` | déclaration des outils, résolution de l'espace, contrôle de la matrice (§6) | nouveau, sur le modèle d'`evoliz_mcp/politique.py` |
| `mcp/crm_mcp/outils/<famille>.py` | les outils, une famille par module (§9) | nouveau |
| `mcp/crm_mcp/audit.py`, `journalisation.py` | audit des appels, journaux JSON | repris |
| `mcp/crm_mcp/pages.py` | accueil, « Compte en attente de vérification », « Droits en attente », « La connexion n'a pas abouti » | repris, textes adaptés |

**Pourquoi Python, et pas une fonction edge.**

- C'est la préférence du `CLAUDE.md` §3 pour un service backend.
- Le mandataire d'Evoliz est en production et prouvé.
- Les **10 s de temps mur** d'un worker edge (`docs/SPEC-edge-functions.md` §2) ne conviennent ni
  à un mandataire OAuth, ni à un appel d'outil qui enchaîne plusieurs requêtes.

`mail-sync` établit déjà le précédent d'un service Python dans la pile.

**La reprise de code est une copie tracée.** Chaque fichier repris porte, sous son `@spec`, la
mention de sa source et de la révision d'Evoliz copiée. Il n'y a pas de bibliothèque partagée entre
les deux dépôts : leurs cycles de déploiement sont indépendants. Ce compromis est nommé au §14.

**Durcissement du conteneur**, comme pour `mail-sync` :

- `read_only`, `cap_drop: ALL`, `no-new-privileges`, utilisateur non root ;
- l'état écrit sur le seul volume `mcp-etat` ;
- une sonde de santé par l'interpréteur.

**Un service démarré seulement s'il est configuré** — *précisé le 2026-10-20 en spécifiant la tranche T3, avant son
code*. Le service `mcp` est déclaré dans `docker-compose.yml` sous le **profil Compose `mcp`** :

- **en développement**, l'overlay le rend toujours actif (`profiles: !reset []`) : la pile locale porte le connecteur ;
- **en production**, `compose_prod` (`scripts/lib/env.sh`) n'active le profil que si `CRM_MCP_HOTE` est posée (§10).
  Sans elle, le service n'est ni construit, ni démarré, et **ne reçoit aucun secret** : le moindre privilège se tient
  dans le temps, comme pour `mail-sync` (`CRM-052`). La livraison de la plateforme (`CRM-101` T5) ne dépend donc
  pas de celle du connecteur, dont la route est encore à confirmer (§2.2).

L'image est construite depuis `mcp/Dockerfile`, cible `production`, avec le même secret de construction **facultatif**
`pip_ca` que `mail-sync` (décision 356), pour un poste derrière un proxy TLS. Elle attend `kong` et `rest` sains, et,
en développement, Keycloak sain : le mandataire lit la découverte OIDC au démarrage.

### 2.2 Adresses

| Environnement | Origine publique | Connecteur |
|---|---|---|
| Développement | `http://localhost:${MCP_DEV_PORT}` (défaut `18490`), port publié par l'overlay de développement | `http://localhost:18490/mcp` |
| Production (cellule `crm`) | `https://crm.mcp.lelabs.tech` | `https://crm.mcp.lelabs.tech/mcp` |

**En production, un hôte dédié (D4).** Caddy sert déjà `crm.lelabs.tech`. Les requêtes dont l'en-tête `Host` vaut
`crm.mcp.lelabs.tech` sont relayées **entièrement** vers `mcp:8080`, sans retirer de préfixe.

**Comment, mesuré contre `caddy:2.9-alpine` le 2026-10-20.** L'aiguillage vit dans `caddy/routes.caddy`, partagé par
les deux Caddyfile : un matcher `@connecteur_mcp host {$MCP_HOTE}`, placé **avant** toutes les autres routes. Deux
variables internes à Caddy dérivent de la seule variable d'exploitation `CRM_MCP_HOTE` (§10) :

| Variable de Caddy | Valeur | Pourquoi |
|---|---|---|
| `MCP_HOTE` | `${CRM_MCP_HOTE:-mcp.invalid}` | **jamais vide** : un matcher `host` vide fait refuser à Caddy sa configuration ENTIÈRE — le site tomberait avec le connecteur ; `.invalid` (RFC 6761) ne correspond à aucun hôte |
| `MCP_SITE` | `${CRM_MCP_HOTE:-}` | dans la liste d'adresses du Caddyfile ACME seulement (`{$APP_DOMAIN} {$MCP_SITE}`) : vide, la liste se réduit à l'hôte de l'application, et aucun certificat n'est demandé pour rien |

Dans la cellule Spark, le site `:8080` reçoit tous les hôtes de la Forge, et le matcher seul les sépare ; Caddy y
reçoit donc `MCP_HOTE`, et rien d'autre — **aucun secret**. Un hôte non posé laisse `mcp.invalid` : aucune requête
n'atteint `mcp`, qui n'est d'ailleurs pas démarré.

- Les routes OAuth du connecteur (`/.well-known/oauth-protected-resource/mcp`,
  `/.well-known/oauth-authorization-server`, `/register`, `/authorize`, `/consent`, `/token`,
  `/auth/callback`, `/revoke`) restent **propres à cet hôte**.
- Le `404` explicite de `/.well-known/oauth-authorization-server` sur `crm.lelabs.tech`
  (décision 589) **ne change pas**.
- L'étiquette `com.p2enjoy.caddy-routes-revision` est incrémentée dans le même commit
  (`docs/SPEC-deploiement-spark.md`).

**Les chemins `/plateforme` et `/admin` mènent à l'administration — précision T6, 2026-10-21.** L'administration du
connecteur vit dans la webapp (arbitrage A3), à `${SITE_URL}/plateforme`. Sur l'hôte du connecteur :

- `GET /plateforme` et `GET /admin` — ce dernier étant le chemin de l'administration d'Evoliz — répondent `302` vers
  cette adresse ;
- aucun autre chemin n'est redirigé, et la chaîne de requête n'est pas transmise ;
- la page d'accueil porte le même lien (`docs/DESIGN_SYSTEM.md` §5.57) ;
- la webapp reste seule juge de l'accès : sans le drapeau, elle rend son état de refus (`docs/SPEC-plateforme.md` §6).

`302` et non `301` : la destination changera avec `CRM-103` (onglet « Connecteur MCP »), et un navigateur garde en
mémoire une redirection permanente.

**Pourquoi pas un chemin sous `crm.lelabs.tech`.** Les métadonnées OAuth (RFC 8414, RFC 9728)
s'insèrent au **début** du chemin, et elles entreraient en collision avec le repli de l'application
monopage. Un hôte à part est la forme d'Evoliz (`evoliz.mcp.lelabs.tech`).

**À vérifier avant la livraison de `CRM-102`** : une **seconde route** de la Forge vers la même
cellule (`crm.mcp.lelabs.tech 8080 tls`) est une demande au propriétaire du Spark. Elle se propose
par `scripts/spark/proposer.sh --connecteur-mcp`, avec la variable `CRM_MCP_HOTE` (§10). Si la Forge ne
l'accepte pas, la question revient au responsable avant tout code de production : elle n'est pas
tranchée implicitement.

## 3. Mandataire OAuth

### 3.1 Flux

```
client MCP ──► POST /mcp                               401 + WWW-Authenticate (resource_metadata)
           ──► GET /.well-known/oauth-protected-resource/mcp
           ──► GET /.well-known/oauth-authorization-server
           ──► POST /register  (ou client_id = URL de métadonnées, CIMD)
           ──► GET /authorize?…&code_challenge=…        → page de consentement (§3.3)
navigateur ──► consentement accepté                     → realm lelabs (PKCE S256)
           ──► connexion au SSO                         → GET /auth/callback?code=…
mcp        ──► échange du code au realm (client confidentiel lelabs-crm-serveur, secret)
           ──► vérification du jeton d'accès, admission (§4) : refus → page, aucun code émis
           ──► redirection vers le client MCP avec un code
client MCP ──► POST /token (PKCE)                       → jeton émis par le mandataire
           ──► POST /mcp  Authorization: Bearer …        → outils
```

**Ce que le client MCP détient.** Le jeton qu'il reçoit est une **référence** signée par le
mandataire. Le jeton LeLabs correspondant est conservé **chiffré côté serveur** (§3.4). Aucun jeton
LeLabs ni aucun jeton interne n'atteint le client MCP.

### 3.2 Client LeLabs — décision D3

Le connecteur **réutilise le client confidentiel du CRM**, celui de l'échangeur de session : **`lelabs-crm-serveur`**,
l'identifiant retenu par le service et porté par `SSO_OIDC_CLIENT_ID` (`docs/SPEC-session-sso.md` §12). *Corrigé le
2026-10-20, avec la tranche T4 : la première rédaction nommait `lelabs-crm`, l'ancien client public, supprimé du realm le
2026-09-24 (décision 598).*

Sa déclaration est **renvoyée complète** à un administrateur du realm, avec le même `CLIENTID` — la règle « Changer une
intégration déjà créée » de `docs/SSO.md`, aligné le 2026-10-20 sur la référence du service : la déclaration n'est pas
refusée comme un doublon, le secret n'est ni retouché ni réémis, et l'échangeur n'est pas coupé. **Une URL absente de la
nouvelle déclaration est retirée du client** : elle porte donc les deux retours. La déclaration à remettre :

```
CLIENTID=lelabs-crm-serveur
NOM=P2Enjoy CRM
TYPE=serveur
REDIRECT=https://crm.lelabs.tech/auth/retour
REDIRECT=https://crm.mcp.lelabs.tech/auth/callback
ACCUEIL=https://crm.lelabs.tech
ROLE=verified
HORS_LIGNE=oui
```

- `REDIRECT=https://crm.mcp.lelabs.tech/auth/callback` est **ajouté** : le retour du mandataire (§3.1) ;
- `HORS_LIGNE=oui` est **ajouté** : il autorise `offline_access` (§3.3) — avec `non`, le SSO refuse toute demande ;
- `ACCUEIL` est **désormais obligatoire** pour le service (référence du 2026-10-16) : la webapp, l'entrée que les
  personnes ouvrent depuis leur espace de compte ;
- `ROLE=verified` est gardé tel que déclaré : le service l'ajoute de toute façon. Aucune clé `SECRET_VAR` : le service la
  refuse, et le secret reste lu sous `OIDC_CLIENT_SECRET`.

**Pourquoi le même client.** La cellule ne peut porter qu'un seul `OIDC_CLIENT_SECRET`, nom imposé à
toute intégration du domaine : un second client y créerait une collision de nom. Le `azp` des jetons
est donc le même pour l'échangeur et pour le connecteur, et chacun vérifie celui de son jeton.

**Conséquence assumée.** `HORS_LIGNE=oui` permet à ce client de **demander** `offline_access`.
L'échangeur de session, lui, ne le demande pas et ne change pas : la session de la webapp garde sa
durée.

### 3.3 Connexion longue — « Stay signed in »

La page de consentement porte la case **« Stay signed in »** (textes de FastMCP, en anglais ; écart
documenté au design system, comme dans Evoliz). Elle est **décochée par défaut**.

- **Décochée :** le jeton de rafraîchissement remis au client MCP vit autant que la session du SSO,
  bornée par son inactivité. Après une longue pause, l'assistant repasse par la connexion.
- **Cochée :** le mandataire ajoute `offline_access` aux portées demandées au realm. Le jeton de
  rafraîchissement survit alors aux pauses. Son inactivité et sa révocation sont réglées par le SSO,
  et la personne le révoque depuis son espace de compte LeLabs (section *Applications*).
- **Dans les deux cas,** le jeton d'accès LeLabs vit 300 s, et **chaque renouvellement relit**
  `verified`, `admin` et l'admission (§4). Un rôle retiré ferme l'accès en 300 s au plus.

### 3.3 bis Le renouvellement répété — `CRM-164` (décisions 978 et 979)

*Écrit le 2026-11-24, avant le code.* **Le défaut.** FastMCP fait tourner le jeton de renouvellement à chaque usage et
supprime aussitôt l'ancien. ChatGPT renouvelle à chaque appel, et il lui arrive de présenter deux fois le même jeton : le
second envoi, qu'il soit concurrent ou une reprise après une réponse perdue, reçoit `invalid_grant`. Ce refus force la
reconnexion et arrête le travail : un import le 2026-11-23 à 18:23:24, 5 s après la rotation.

**La règle.**
- **Une fenêtre de 30 s** (`FENETRE_RENOUVELLEMENT_S`) suit chaque renouvellement réussi. Pendant cette fenêtre, le jeton
  tout juste remplacé est encore accepté par `/token`, **pour le même client** (`client_id`). Il rend **la même paire** que
  le premier renouvellement, au caractère près : le même jeton d'accès et le même jeton de renouvellement.
- **Aucun jeton n'est émis**, aucun renouvellement n'est demandé au SSO, et **aucune durée n'est allongée** : les deux jetons
  gardent leur échéance. Le rejeu ne fait que redire une réponse déjà donnée.
- **Hors de la fenêtre, le refus reste**, en `invalid_grant`, comme avant.
- **La fenêtre se ferme plus tôt** dès que le jeton qu'elle rendrait n'est plus vivant : s'il a été révoqué, ou s'il a
  lui-même été renouvelé. La paire rendue n'est jamais une paire morte, et un jeton révoqué ne revient pas par la fenêtre.
- **Deux renouvellements simultanés avec le même jeton sont sérialisés** par un verrou propre à ce jeton. Le premier
  renouvelle, et le second, servi après lui, reçoit la même paire. Sans verrou, les deux renouvelleraient auprès du SSO.
- **La paire vit en mémoire seulement**, dans le processus du service, qui est unique (§2.1). Elle n'est indexée que par
  l'empreinte SHA-256 du jeton remplacé, comme le magasin de FastMCP, et elle est oubliée à l'échéance de la fenêtre. Aucun
  jeton entier n'est écrit sur le disque. Un redémarrage ferme les fenêtres ouvertes : c'est le comportement d'avant.
  La mémoire est bornée à 10 000 fenêtres, les plus anciennes oubliées d'abord.
- **Le journal** porte `renouvellement_rejoue`, avec le délai depuis la rotation en millisecondes, et jamais un jeton ni une
  empreinte. Un rejeu refusé parce que le jeton rendu est mort porte `renouvellement_rejeu_refuse`.

**Pourquoi 30 s.** Le rejeu mesuré est arrivé 5 s après la rotation, et un client qui reprend après une réponse perdue le
fait en quelques secondes. Trente secondes couvrent ces cas sans faire de la fenêtre une seconde vie du jeton : elle ne
rend que ce qui a déjà été rendu.

### 3.4 Clients MCP acceptés et état du mandataire — décision D8

**Clients acceptés.**

- L'enregistrement dynamique (RFC 7591) et les documents de métadonnées (CIMD) sont ouverts.
- Les **adresses de retour sont restreintes** à `CRM_MCP_REDIRECTIONS_CLIENTS` : la boucle locale
  (`http://localhost:*`, `http://127.0.0.1:*`), Claude (`https://claude.ai/api/mcp/auth_callback`)
  et ChatGPT (`https://chatgpt.com/connector_platform_oauth_redirect`).
- Le consentement reste exigé dans le navigateur qui se connecte : un cookie de liaison protège
  contre l'adjoint confus.

**État du mandataire.** Clients enregistrés, transactions, codes et correspondance entre jetons émis
et jetons LeLabs sont conservés dans le volume `mcp-etat`. Ils sont chiffrés (Fernet) par une clé
dérivée d'`OIDC_CLIENT_SECRET` par HKDF-SHA256, et la clé qui signe les jetons émis en dérive de même.

**Perdre le volume** déconnecte les clients MCP, qui se réenregistrent. Aucune donnée métier n'y vit
: le registre est en base (§7), donc couvert par les sauvegardes (`CRM-080`).

### 3.5 Garde d'entrée

Une garde ASGI est placée devant toute l'application, reprise d'Evoliz, valeurs comprises :

- **corps bornés :** 64 Kio, et 1 Mio sur `/mcp` (aucun outil n'accepte de fichier dans cette
  unité) ; au-delà, `413` ;
- **débit par adresse :** `CRM_MCP_DEBIT_OAUTH_MINUTE` requêtes par minute (défaut 60) sur les
  points OAuth ;
- **enregistrements de clients :** `CRM_MCP_ENREGISTREMENTS_HEURE` par adresse et par heure
  (défaut 20 ; 200 au total) ;
- **purge horaire** de l'état expiré.

L'adresse est celle que transmet Caddy (`X-Forwarded-For`).

## 4. Accès — qui entre

Le rôle `verified` est vérifié côté serveur à **trois** endroits, comme dans Evoliz :

| Où | Contrôle | Refus |
|---|---|---|
| Retour du SSO (`/auth/callback`) | jeton d'accès LeLabs vérifié (signature au `jwks_uri`, `iss` exact, `azp` = `SSO_OIDC_CLIENT_ID`, `typ = Bearer`, `exp`, `alg` ∈ {RS256, ES256} avant toute clé) ; `email_verified` ; **`verified`** ; puis **inscription** au registre et **amorçage** (§7.2) ; puis **au moins un droit** ou le drapeau superadministrateur | `403`, aucun code émis : « Compte en attente de vérification » (sans `verified` ou sans adresse vérifiée), « Droits en attente » (vérifié, aucun droit), « La connexion n'a pas abouti » (jeton invérifiable) |
| Échange du code (`/token`) | `verified` sur les jetons attachés au code | `invalid_grant` |
| Chaque requête `/mcp` | jeton LeLabs conservé, contrôles ci-dessus ; renouvelé auprès du realm à l'échéance | `401` |

**Le rôle `admin` LeLabs** n'est pas un écart ici, contrairement à Evoliz (décision 18 de ce
dépôt-là). Il vaut superadministrateur de la plateforme (A1), donc franchit la matrice ; il ne
franchit pas la RLS, qui lui accorde déjà l'administration de tout espace (décision 597).

**L'inscription n'est pas une admission au CRM.** Un compte vérifié qui se connecte au connecteur
est inscrit à `mcp_accounts` (§7.1), pour que le superadministrateur le voie et puisse lui accorder
des droits. Il n'obtient ni profil, ni appartenance (minimisation), sauf l'amorçage du
superadministrateur, qui crée son profil (`docs/SPEC-plateforme.md` §3).

## 5. Le jeton interne du connecteur — décision D2

Pour chaque requête `/mcp`, après la vérification du §4, le service frappe un jeton **HS256** signé
par `JWT_SECRET`, la clé que PostgREST, Realtime et Storage connaissent :

| Revendication | Valeur |
|---|---|
| `iss` | `p2enjoy-crm/mcp` — distinct de `p2enjoy-crm/session` ; jamais confondu avec un jeton LeLabs |
| `sub` | le `sub` LeLabs |
| `role`, `aud` | `authenticated` |
| `iat` | l'instant de la requête |
| `exp` | le plus proche de l'`exp` du jeton LeLabs et de `iat + 300` |
| `lelabs_admin` | `true` **si et seulement si** `admin` est présent dans `realm_access.roles` ; absente sinon — même règle que l'échangeur |
| `canal` | `mcp` |

**Règles du jeton :**

- Il **ne quitte jamais le service**. Il n'est pas journalisé, et il n'est pas mis en cache au-delà
  de la requête qui l'a frappé.
- **Toute la donnée passe sous ce jeton** : PostgREST (`/rest/v1/…`) et les RPC, par Kong sur le
  réseau Compose (`http://kong:8000`), avec l'en-tête `apikey` (clé anonyme) que Kong exige. La RLS
  s'applique donc **exactement** comme pour la webapp.
- **La clé de service** n'est employée que pour les RPC du registre (§7.3), réservées à
  `service_role`, et jamais pour lire ou écrire une donnée métier.

**Compromis nommé (§14).** Une **deuxième** entité détient `JWT_SECRET`, et peut donc frapper un
jeton pour n'importe quel `sub`. `docs/SPEC-session-sso.md` §5.7 réservait jusqu'ici ce pouvoir à
la fonction `session`. Les deux processus vivent dans la même pile et sur le même hôte. La
revendication `canal` permet à la base, si un besoin le justifie un jour, de distinguer un appel du
connecteur.

## 6. La matrice — décisions D5 et D6

### 6.1 Familles et actions

| Famille | Ce qu'elle couvre |
|---|---|
| `structure` | tracks, channels, lecture des workflows et de leurs étapes ; **les couloirs du board d'un channel** — les lire, les créer, les importer, les modifier, les supprimer (`CRM-130` T5, décision 861 ; §9.2 *Les couloirs du board*) |
| `cards` | affaires (cards) : champs, description, probabilité, étape, déplacement, sommeil, commentaires, timeline, contacts liés, **activités réalisées** (appels, réunions, visios — `CRM-067`, décision 647), **checklist** (lire, cocher — `CRM-068`, décision 747), **étiquettes** (lire, filtrer, poser, retirer — `CRM-069`, décision 769) |
| `contacts` | contacts du carnet — les organisations sont à `organizations` depuis `CRM-114` T4 ; le nom de l'organisation d'un contact reste un attribut du contact (décision 666) |
| `organizations` | organisations : les lister, les lire, les créer, les modifier ; elles filtrent aussi les résultats `organization` de `crm_search` (décision 666) — **ajoutée par `CRM-114`** (`docs/SPEC-organisations.md` §5, décisions 660 et 663, migration `0101`) ; nom anglais (décision 658) |
| `budgets` | budgets, occurrences, lignes de coût d'une affaire et leurs réels |
| `revenues` | lignes de recette d'une affaire et leurs réels ; rapport de rentabilité, réservé aux administrateurs par la base — **ajoutée par `CRM-108`** (`docs/SPEC-recettes.md` §7, décision 632, migration `0095`) |
| `time` | saisies de temps ; le coût du personnel en lecture, dans ce que la RLS ouvre |
| `goals` | tableaux d'objectifs, blocs, flèches |
| `mail` | lecture des fils d'une affaire et des messages ; envoi d'un email ; classement d'un message dans une affaire (`CRM-137`, décision 891) |
| `workflows` | workflows, leurs étapes et leurs transitions : les créer, les modifier, les archiver — **décidée le 2026-10-26, à livrer par `CRM-118`** (décision 752) ; migration de la liste fermée au prochain numéro libre ; `crm_workflow_get` reste à `structure` ; périmètre complet : workflow, étapes et transitions, exigences d'une transition, champs de formulaire et règles de visibilité, copie, versions et remappage ; **retirer une étape ou une transition relève de `delete`, exception assumée** à la règle ci-dessous, le CRM ne sachant que les détruire (décision 754) ; liste des outils fixée par la spécification de la tranche ; nom anglais (décision 658) |

| Action | Sens |
|---|---|
| `read` | lire |
| `create` | créer ; **envoyer un email** est un ajout, avec `destructiveHint` |
| `update` | changer un objet existant, déplacer une affaire, la mettre en sommeil |
| `delete` | **mettre à la corbeille ou archiver**, selon ce que le CRM offre pour l'objet — jamais purger (arbitrage A4). Un objet que le CRM ne sait que détruire (une saisie de temps, une ligne de coût, un bloc d'objectif) **n'a pas d'outil de suppression** : on le corrige par `update` |

La liste des espaces accessibles et la recherche globale sont des outils de **référence** : visibles
dès qu'un droit existe dans au moins un espace, avec des résultats filtrés par la matrice (§9.2).

### 6.2 Où la matrice est appliquée

Elle est appliquée **côté serveur**, à deux endroits.

1. **Visibilité.** Chaque outil porte un contrôle FastMCP (`Tool.auth`), évalué à `tools/list` et à
   la résolution d'un appel :
   - un superadministrateur voit tout ;
   - un autre compte voit un outil si **au moins un espace** ouvre sa famille et son action, ainsi
     que les cases `aussi` de l'outil (§9.1) ;
   - un outil caché répond « outil inconnu ».

   Le client MCP garde la liste reçue à la connexion : un changement de droits l'atteint à sa
   prochaine connexion, et un appel devenu fermé est refusé au point 2. L'état du compte lu pour la
   visibilité est gardé **2 secondes** par compte, le temps d'un `tools/list` (un contrôle par
   outil) ; un registre injoignable cache tous les outils, jamais il ne les ouvre.
2. **Chaque appel.** `politique.py`, placé après l'audit et avant toute donnée :
   1. **résout l'espace** de l'appel, selon la déclaration de l'outil (§9.1). C'est soit l'argument
      `workspace` (slug ou identifiant), soit l'espace de l'objet visé, **lu sous le jeton de la
      personne** : un objet qu'elle ne lit pas est « introuvable », quelle qu'en soit la cause ;
   2. appelle `public.mcp_is_allowed(p_ws, p_famille, p_action)` **sous le jeton de la personne**,
      pour l'action de l'outil puis pour chaque case `aussi` ;
   3. en cas de refus, rend le **refus uniforme** et l'inscrit au journal (§7.1) ;
   4. en cas d'accord, exécute l'outil, toujours sous le jeton de la personne. La RLS a le dernier
      mot, et un refus de la base est traduit sans détail technique (§9.3).

**Le refus uniforme :** « Introuvable ou hors de votre périmètre : <objet> <identifiant> ». C'est le
même texte pour un objet inexistant, un objet d'un espace que la matrice ferme et un objet que la RLS
cache. Un refus de la matrice sur un espace **nommé** par la personne dit à la place : « Le connecteur
n'a pas le droit <action> sur <famille> dans l'espace <slug> ». Elle a donné cet espace, et elle
apprend seulement ce que sa matrice lui accorde.

### 6.3 `public.mcp_is_allowed(p_ws uuid, p_family text, p_action text) returns boolean`

- **Forme :** `SECURITY DEFINER` (elle lit `mcp_grants`, fermée), `STABLE`, `search_path` vide.
  `EXECUTE` est accordé à `authenticated` seul, et révoqué nommément à `anon`.
- **Ce qu'elle rend :** `app.is_superadmin() or exists(select 1 from public.mcp_grants where sub =
  auth.uid() and workspace_id = p_ws and family = p_family and action = p_action)`.
- **Validation :** une famille ou une action hors liste rend `22023`, jamais `false` ; une erreur de
  déclaration se voit ainsi au lieu de se confondre avec un refus.
- **Ce qu'elle ne fait pas :** elle ne lit pas l'appartenance au CRM. L'intersection est faite par la
  RLS au moment de l'accès, et non recopiée ici.

## 7. Le registre — migration `0090_connecteur_mcp.sql`

Migration ordinaire et idempotente, qui ne modifie aucune donnée existante.

### 7.1 Tables

**`public.mcp_accounts`** — les comptes vérifiés qui se sont connectés au connecteur.

| Colonne | Type | Règle |
|---|---|---|
| `sub` | `uuid` | PK ; **aucune** clé vers `profiles` : un compte connecté n'a pas forcément de profil (§4) |
| `email` | `text` | non nul, normalisé ; **mis à jour** à chaque connexion, l'adresse pouvant changer chez LeLabs |
| `name` | `text` | non nul, borné à 120 caractères, même chaîne de repli que le profil |
| `first_connected_at`, `last_active_at` | `timestamptz` | non nuls |

**`public.mcp_grants`** — la matrice.

| Colonne | Type | Règle |
|---|---|---|
| `sub` | `uuid` | FK `mcp_accounts` `ON DELETE CASCADE` |
| `workspace_id` | `uuid` | FK `workspaces` `ON DELETE CASCADE` — supprimer un espace retire ses droits |
| `family` | `text` | `check` fermé (§6.1) |
| `action` | `text` | `check` : `read`, `create`, `update`, `delete` |
| `granted_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` |
| `granted_at` | `timestamptz` | non nul, `now()` |

Clé primaire `(sub, workspace_id, family, action)`.

**`public.mcp_calls`** — un appel d'outil par ligne.

| Colonne | Type | Règle |
|---|---|---|
| `id` | `bigint` | PK, identité |
| `sub` | `uuid` | non nul ; sans clé étrangère, pour survivre à un compte retiré |
| `tool` | `text` | non nul |
| `workspace_id` | `uuid` | nullable, sans clé |
| `outcome` | `text` | `check` : `ok`, `matrix_denied`, `crm_denied`, `error`, `too_large` |
| `duration_ms` | `integer` | non nul, ≥ 0 |
| `created_at` | `timestamptz` | non nul, `now()` ; indexée |

**`mcp_calls` ne porte jamais d'arguments**, de contenu ni de jeton. L'objet créé est retrouvé par
la timeline du CRM, qui nomme son auteur.

**Fermeture des trois tables :** RLS activée sans politique, privilèges retirés nommément à `anon` et
`authenticated`.

### 7.2 Inscription et amorçage

**`public.mcp_register_account(p_sub uuid, p_email text, p_name text, p_initial_superadmins text[]
default '{}', p_admin_lelabs boolean default false) returns jsonb`.** Elle est réservée à
`service_role`, et le service ne l'appelle qu'après la vérification du §4. Elle :

1. insère le compte ou met à jour son adresse (normalisée), son nom (resserré, borné à 120 caractères,
   avec la chaîne de repli du profil) et sa `last_active_at`. Une adresse mal formée ou un `sub`
   absent lèvent `22023`. L'inscription seule **ne crée pas de profil** ;
2. appelle `app.bootstrap_superadmin(p_sub, p_email, p_name, p_initial_superadmins)`
   (`docs/SPEC-plateforme.md` §3) ;
3. rend `{"superadmin": <app.is_superadmin pour ce sub>, "grants": <nombre de lignes>}`.

La vérification ne passe pas par `auth.uid()` : l'appel est fait sous la clé de service. Elle est
faite par une variante interne, `app.is_superadmin_for(p_sub, p_admin_lelabs boolean)`, qui
reçoit le drapeau LeLabs du jeton vérifié par le service.

### 7.3 RPC réservées au service

| Fonction | Rôle |
|---|---|
| `mcp_register_account(…)` | §7.2 ; appelée au retour du SSO et à chaque renouvellement du jeton LeLabs, ce qui met `last_active_at` à jour au plus toutes les 300 s |
| `mcp_account_state(p_sub uuid, p_admin_lelabs boolean default false) returns jsonb` | le drapeau et la matrice d'un compte en un appel — `{"superadmin": bool, "grants": [{"workspace_id", "family", "action"}]}` —, pour la **visibilité** des outils (§6.2, point 1), relue à chaque `tools/list` et à chaque appel |
| `mcp_log_call(p_sub, p_tool, p_ws, p_outcome, p_duration_ms) returns void` | une ligne du journal |

Toutes sont `SECURITY DEFINER`, avec `search_path` vide. `EXECUTE` est accordé à `service_role`
seul, et révoqué nommément à `public`, `anon` et `authenticated`.

## 8. L'administration du connecteur — `CRM-103`

Arbitrage A3 : l'administration du connecteur est un **quatrième onglet de `/plateforme`**,
« Connecteur MCP » (`/plateforme/mcp`), réservé aux superadministrateurs.

**Arbitrage A5 (2026-10-21) : on accorde des droits à tout utilisateur du CRM, pas seulement aux comptes déjà venus au
connecteur.** Le responsable : « on doit pouvoir chercher parmi les utilisateurs déjà enregistrés en base ». Les droits
se posent donc à l'avance, et valent dès la première connexion.

- **Le droit vise le profil (décision D9).** `CRM-103` T1 fait pointer la clé étrangère de `mcp_grants.sub` vers
  `public.profiles (id)`, en cascade, au lieu de `mcp_accounts`. Le `sub` LeLabs est l'identifiant du profil depuis
  `CRM-092`.
- **Un compte venu au connecteur sans profil ne reçoit pas de matrice.** Un droit serait sans effet, puisque le
  connecteur agit sous la RLS (A2). La fiche le dit et renvoie à l'inscription d'une attente dans un espace.
- **Avant la bascule de la clé**, la migration retire les droits d'un compte sans profil, et en écrit le nombre. Il n'y
  en a aucun en production au 2026-10-21, où le registre est vide.

### 8.1 Écrans

- **Comptes** : les comptes venus au connecteur — nom, adresse, première connexion, dernière activité, nombre d'espaces
  ouverts, drapeau superadministrateur —, plus **« Accorder des droits à un utilisateur »**, qui cherche par nom parmi
  **tous** les utilisateurs du CRM (`platform_list_users`, `docs/SPEC-plateforme.md` §6.5) et ouvre sa fiche.
  Un compte sans profil y porte la mention « Sans profil dans le CRM ». L'onglet « Utilisateurs » de la plateforme mène
  aussi à la fiche d'un utilisateur.
- **Fiche d'un compte**, `/plateforme/mcp/:sub`, pour un utilisateur venu ou non au connecteur ; jamais venu, elle dit
  « Jamais connecté au connecteur : ces droits vaudront dès sa première connexion » :
  - un **sélecteur d'espace**, qui liste tous les espaces ;
  - pour l'espace choisi, la **matrice** : familles en lignes, actions en colonnes, une case à
    cocher par cellule ;
  - un en-tête de ligne qui coche toute la famille, et un en-tête de colonne qui coche toute
    l'action ;
  - « Enregistrer » remplace la matrice de cet espace, puis relit l'état.
- **Le rôle de la personne dans le CRM** est affiché pour l'espace choisi : « administratrice »,
  « business developer », « lectrice », ou « **pas membre de cet espace** ». Dans ce dernier cas, un
  avertissement dit : « Ces droits resteront sans effet tant que cette personne n'est pas membre de
  l'espace : le connecteur agit en son nom » (conséquence d'A2). L'écran n'interdit pas d'accorder,
  car le superadministrateur peut ajouter l'appartenance ensuite.
- **Un compte superadministrateur** affiche « Franchit la matrice » à la place des cases, qui sont
  désactivées.
- **Journal des appels** : date, compte, outil, espace, issue, durée, paginé, avec des filtres par
  compte et par issue.

**Précisé le 2026-10-21, avant le code de T2** (forme : `docs/DESIGN_SYSTEM.md` §5.56, onglet « Connecteur MCP ») :

- **Adresses.** `/plateforme/mcp` porte les comptes, « Accorder des droits à un utilisateur » et le journal des appels,
  filtré par issue. `/plateforme/mcp/:sub` porte la fiche, avec son propre journal (filtre par compte) ; l'espace choisi
  vit dans `?espace=<slug>`, le premier par défaut.
- **La recherche d'un utilisateur** emploie `platform_list_users` (`docs/SPEC-plateforme.md` §6.5). L'onglet
  « Utilisateurs » de la plateforme porte, par ligne, un lien « Droits du connecteur » vers la fiche.
- **L'enregistrement** envoie la matrice entière de l'espace choisi à `mcp_set_grants`, puis relit la fiche.
- **Les refus** `droit_invalide` et `issue_invalide` rejoignent le dictionnaire fermé de la webapp, avec un texte chacun.
- **Le détail du journal de la plateforme** pour `mcp_grants_set` nomme la personne, l'espace, et le nombre de cases
  avant et après.

### 8.2 RPC

Toutes sont gardées par `app.require_superadmin()`, mêmes formes que `docs/SPEC-plateforme.md` §6.

| Fonction | Rôle |
|---|---|
| `mcp_list_accounts(p_limit integer default 200) returns table(sub, name, email, first_connected_at, last_active_at, open_workspaces, superadmin, has_profile)` | la liste des comptes |
| `mcp_account(p_sub uuid) returns jsonb` | le compte, sa matrice par espace, son rôle dans chaque espace (`app.workspace_role_pour`, appartenances enregistrées seulement), son drapeau |
| `mcp_set_grants(p_sub uuid, p_ws uuid, p_grants jsonb) returns void` | **remplace** la matrice d'un espace par `[["cards","read"], …]` ; valide chaque couple ; journalise `mcp_grants_set` à `platform_events`, avec l'avant et l'après |
| `mcp_list_calls(p_sub uuid default null, p_outcome text default null, p_before bigint default null, p_limit int default 50)` | le journal des appels, paginé, borné à 200 |

**Précisé le 2026-10-21, avant le code de T1, après les arbitrages A5 et D9.** Le tableau ci-dessus fixe les noms ; voici
le contrat exact. Chaque fonction est `SECURITY DEFINER`, à `search_path` vide, gardée **en premier** par
`app.require_superadmin()`, exécutable par `authenticated` seul et révoquée nommément à `public` et `anon`, comme les
fonctions de la plateforme.

- **`mcp_list_accounts(p_limit integer default 200)`** rend `table(sub, name, email, first_connected_at,
  last_active_at, open_workspaces, superadmin, has_profile)` : les comptes **venus au connecteur** (`mcp_accounts`),
  la dernière activité d'abord, bornés à 200.
  - `espaces_ouverts` compte les espaces où la matrice porte au moins une case.
  - `superadmin` est le drapeau **en base** : le rôle `admin` LeLabs ne se lit que dans un jeton.
  - `avec_profil` dit si la personne a un profil dans le CRM.
- **`mcp_account(p_sub uuid) returns jsonb`** rend la fiche d'un utilisateur, **venu ou non au connecteur** (A5) :
  `{sub, name, email, has_profile, is_connected, first_connected_at, last_active_at, superadmin, workspaces}`.
  - **Valeurs absentes.** Le nom est celui du profil, ou à défaut celui du compte du connecteur. L'adresse est connue par
    le connecteur seulement, sinon `null`. Les dates sont `null` pour qui n'est jamais venu.
  - **`workspaces`** porte **tous** les espaces, dans l'ordre des noms : `{workspace_id, slug, name, role, grants}`. `role`
    vaut le rôle d'appartenance, ou `null` hors de l'espace. `grants` liste les couples `[family, action]`, dans
    l'ordre des familles puis des actions du §6.1.
  - **Ni profil ni compte du connecteur** : `P0002` `profil_introuvable`.
- **`mcp_set_grants(p_sub uuid, p_ws uuid, p_grants jsonb) returns void`** **remplace** la matrice d'un espace.
  - **Validation**, dans cet ordre : profil exigé (`P0002` `profil_introuvable` — D9, un droit sans profil serait sans
    effet) ; espace exigé (`P0002` `espace_introuvable`) ; `p_grants` doit être un tableau de couples de deux chaînes,
    famille et action du §6.1 (`22023` `droit_invalide`). Les doublons se confondent.
  - **Écriture.** `granted_by` reçoit `auth.uid()`.
  - **Journal.** Un remplacement qui change l'ensemble inscrit `mcp_grants_set` à `platform_events`, avec l'espace
    et `cible = {nom, espace, avant, apres}`, deux listes triées. Un remplacement à l'identique n'écrit et ne journalise
    rien.
- **`mcp_list_calls(…)`** rend `table(id, sub, name, tool, workspace_id, workspace_name, outcome, duration_ms, created_at)`, le
  plus récent d'abord, curseur `p_before` exclusif, borné à 200. Une issue hors des cinq du §7.1 est refusée en `22023`
  `issue_invalide`.
- **Deux codes de refus nouveaux**, `droit_invalide` et `issue_invalide`, rejoignent le dictionnaire fermé de la webapp
  (`docs/SPEC-plateforme.md` §6.1).

**La bascule de la clé (D9), dans la même migration et avant les fonctions** :

1. les droits d'un `sub` sans profil sont retirés, et leur nombre est écrit par `raise notice` ; la production n'en a
   aucun ;
2. la contrainte `mcp_grants_sub_fkey` est remplacée par une clé vers `public.profiles (id)`, en cascade.

`mcp_account_state` et `mcp_is_allowed` ne changent pas : elles lisent `mcp_grants` par `sub`. Le numéro de la migration est
pris au moment de l'écrire, et sa suite pgTAP prouve la garde, chaque refus, la bascule, le remplacement, le journal et
au moins deux mutations.

## 9. Les outils — `CRM-104`

### 9.1 Conventions

- **Langue.** Les noms et les descriptions destinées au modèle sont en anglais, avec le terme métier
  français entre parenthèses (« affaire », « channel »), comme dans Evoliz. Les noms suivent la forme
  `crm_<objet>_<verbe>`.
- **Déclaration.** Chaque outil déclare sa `famille`, son `action`, ses cases `aussi` et la façon de
  résoudre son espace :
  - `workspace:<argument>` : l'espace est donné par l'argument ;
  - `track:<arg>`, `channel:<arg>`, `card:<arg>`, `contact:<arg>`, `organisation:<arg>`,
    `budget:<arg>`, `board:<arg>` : l'espace de l'objet, lu sous le jeton ; **depuis `CRM-108`**, `revenue:<arg>`
    (une ligne de recette, par `card_revenues → cards`) et `revenue_actual:<arg>` (un réel de recette, par
    `card_revenue_actuals → card_revenues → cards`) ;
  - `reference` : pas d'espace unique, résultats filtrés.

  Un outil qui reçoit **plusieurs** identifiants nomme les autres dans `autres` (même forme
  `<genre>:<argument>`) : chacun est résolu sous le jeton et soumis à la **même** matrice (action et
  cases `aussi`), de sorte qu'un identifiant d'un autre espace ne passe jamais sans être lu.

  La déclaration est **vérifiée au démarrage**, à l'enregistrement de chaque outil
  (`MoteurPolitique.enregistrer`) : une déclaration absente ou invalide arrête le service. Elle est
  invalide si sa famille, son action, une case `aussi` ou un genre d'ancre sort de la liste fermée,
  si une ancre nomme un argument absent de la signature, ou si **un argument d'identifiant** (nommé
  `workspace` ou terminé par `_id`) n'est ni l'ancre ni dans `autres` — sur le modèle d'`evoliz_mcp`
  (`tests/test_politique.py`).
- **Annotations.** `readOnlyHint` sur toute consultation : il découle de l'action. `destructiveHint`
  sur toute mise à la corbeille, tout archivage, tout déplacement d'étape et tout envoi d'email, avec
  une description qui nomme l'effet. La vérification de démarrage l'exige d'une suppression et le
  refuse à une consultation. `openWorldHint` vaut faux : le connecteur n'agit que dans le CRM.
- **Pas de chemin parallèle.** Un outil appelle **uniquement** les tables, vues et RPC que la webapp
  appelle pour le même geste (`move_card`, `create_card`, `move_card_to_channel`, `snooze_card`,
  `queue_outbound_email`, `global_search`…). Les règles métier restent en base.

### 9.2 Catalogue initial

Chaque tranche **fixe** la liste exacte de ses outils dans ce paragraphe, par un commit de
documentation, **avant** son code. Le catalogue ci-dessous est la cible.

| Famille | Consulter | Ajouter | Modifier | Supprimer (corbeille ou archive) |
|---|---|---|---|---|
| référence | `crm_workspace_list`, `crm_search` (recherche globale ; chaque ligne est filtrée par la matrice de sa famille) | — | — | — |
| `structure` | `crm_track_list`, `crm_track_get`, `crm_channel_list`, `crm_channel_get`, `crm_workflow_get` (étapes, transitions, champs exigés), `crm_lane_list`, `crm_lane_rule_preview` (couloirs, `CRM-130` T5) | `crm_track_create`, `crm_channel_create`, `crm_lane_create`, `crm_lane_import` | `crm_track_update`, `crm_channel_update`, `crm_lane_update` | `crm_track_trash`, `crm_channel_trash`, `crm_channel_archive` (archiver ou désarchiver, `CRM-134`, §9.2 *unvicies*), `crm_lane_delete` (supprimer ou retirer d'un channel ; exception assumée à A4, §9.2 *Les couloirs du board*) |
| `cards` | `crm_card_list` (par channel, étape, échéance), `crm_card_get` (champs, étape, contacts, prochaine action), `crm_card_timeline`, `crm_card_comment_list`, `crm_stale_card_list` (affaires figées), `crm_card_checklist_list` (§9.2 *duodecies*) | `crm_card_create`, `crm_card_comment_add` | `crm_card_update` (titre, champs, prochaine action, échéance), `crm_card_move` (étape, par `move_card`), `crm_card_move_to_channel`, `crm_card_snooze`, `crm_card_wake`, `crm_card_contact_link` (`aussi` : `contacts:consulter`), `crm_card_checklist_set` (§9.2 *duodecies*), `crm_card_label_set` (§9.2 *tredecies*) | `crm_card_trash` |
| `contacts` — **livrée par `CRM-104` T3** (§9.2 *quinquies*) | `crm_contact_list`, `crm_contact_get` | `crm_contact_create` | `crm_contact_update` | — (le CRM ne sait que détruire, A4) |
| `organizations` — **`CRM-114` T4** (§9.2 *sexies*) | `crm_organization_list`, `crm_organization_get` | `crm_organization_create` | `crm_organization_update` | — (décision 660) |
| `budgets` — **`CRM-104` T4** (§9.2 *septies*) | `crm_budget_list`, `crm_budget_get` (occurrences), `crm_card_cost_list`, `crm_costs_to_enter` (« à saisir ») | `crm_card_cost_add`, `crm_card_cost_actual_add` | `crm_card_cost_update`, `crm_card_cost_actual_update`, `crm_card_cost_settle` (soldé) | — (le CRM ne sait que détruire, A4 ; l'administration des budgets reste à l'écran, décision 668) |
| `revenues` — **livrée par `CRM-108` T4, liste fixée le 2026-10-23** (`docs/SPEC-recettes.md` §7) | `crm_card_revenue_list` (ancre `card:card_id`), `crm_revenues_to_enter` (`workspace:workspace`, paginé), `crm_profitability_report` (`workspace:workspace`, période et état facultatifs ; `aussi` : `budgets:consulter`, `time:read`) | `crm_card_revenue_add` (`card:card_id`), `crm_card_revenue_actual_add` (`revenue:revenue_id`) | `crm_card_revenue_update` (`revenue:revenue_id`), `crm_card_revenue_actual_update` (`revenue_actual:revenue_actual_id`), `crm_card_revenue_settle` (`revenue:revenue_id`, soldé ou rouvert) | — (une ligne et un réel se corrigent) |
| `time` — **`CRM-104` T5** (§9.2 *octies*) | `crm_time_entry_list` (période, personne nommée, cible), `crm_time_report` (`valued_time`, dans ce que la RLS ouvre) | — | `crm_time_entry_set` (une case de la grille ; 0 la vide, décision 671) | — |
| `goals` — **`CRM-104` T6** (§9.2 *nonies*) | `crm_goal_board_list`, `crm_goal_board_get` | `crm_goal_block_add`, `crm_goal_link_add` | `crm_goal_block_update` | `crm_goal_board_archive` (archiver ou désarchiver) |
| `mail` — **`CRM-104` T7** (§9.2 *decies*) | `crm_card_mail_list` (fils et messages d'une affaire, sans pièce jointe), `crm_mail_get` | `crm_mail_send` (`queue_outbound_email`, `destructiveHint`, `aussi` : `cards:read`) | — | — |

### 9.2 bis Tranche `cards`, lecture — `CRM-104` T2.a (liste fixée, **validée le 2026-10-23**, décision 654)

**Révisé par `CRM-111` T2.4.2** (docs/SPEC-rattachements.md §5, §11) : `crm_card_list` et `crm_card_mine` lisent les
**rattachements** (`card_placements`, l'affaire plongée, la corbeille filtrée sur elle, le tri par son titre) ;
`crm_card_get`, `crm_card_timeline` et les outils d'écriture lisent l'affaire et les colonnes de son **plus ancien**
rattachement. `crm_channel_get` compte les rattachements actifs du channel ; `crm_contact_get` dit une affaire archivée
quand tous ses rattachements le sont. Contrats, arguments et réponses inchangés ; la forme à plusieurs rattachements vient
avec les outils du §11 de cette spécification-là.

*Ajout de `CRM-066` tranche 4 (décision 708, M4 B ; `docs/SPEC-analytique.md` §13.7) : `crm_card_get` et `crm_card_list`
rendent `health_momentum` et `health_commercial`, l'objet des colonnes calculées tel quel — score, palier, composantes ;
`null` pour une affaire décidée, archivée ou à la corbeille. Même action `read`, aucune case nouvelle.*

Décisions 652 et 653. Sept outils, tous `cards:read`, `readOnlyHint`, sans case `aussi`. Ils lisent **les mêmes
tables et fonctions que la webapp**, sous le jeton de la personne. La RLS décide de ce qui est rendu.

| Outil | Ancre | Ce qu'il lit | Ce qu'il rend |
|---|---|---|---|
| `crm_card_list` | `workspace:workspace` ; `autres` : `channel:channel_id`, **facultative** | `cards` (colonnes de la vue liste, `COLONNES_CARD_LISTE`), avec le channel, le track et l'étape nommés | les affaires actives (ni archivées, ni à la corbeille), filtrables par channel, par **texte** du titre (`query`), par **étape** (libellé exact) et par **échéance** de la prochaine action (`due` : `overdue`, `today`, `week`) ; `include_snoozed` faux par défaut ; paginé |
| `crm_card_get` | `card:card_id` | `cards`, `is_writable` (`CRM-093`), le responsable, `card_contacts` (contact, organisation, rôle), `card_field_values` avec leurs `form_fields` | l'en-tête — titre, **description** (`CRM-105`), montant et devise, **probabilité** (surcharge, ou celle de l'étape), prochaine action et échéance, sommeil, responsable —, track, channel, workflow et étape **nommés**, adresse email de l'affaire, `can_write`, contacts liés, réponses au formulaire **par libellé** |
| `crm_card_timeline` | `card:card_id` | `card_events`, `card_comments`, `card_activities` — trois requêtes, fusionnées comme la webapp (décision 209, `docs/SPEC-activites.md` §4) | le fil du plus ancien au plus récent : chaque ligne avec son genre (`event`, `comment`, `activity`), sa date, son auteur ou acteur nommé, et son libellé résolu (étapes, champs, contacts), jamais un identifiant à la place d'un nom ; paginé |
| `crm_card_comment_list` | `card:card_id` | `card_comments` | les commentaires, du plus ancien au plus récent ; une pierre tombale reste à sa place, sans corps, avec « retiré par la modération » si c'est le cas |
| `crm_card_activity_list` | `card:card_id` | `card_activities` et leurs participants (`CRM-067` T4) | les activités, la plus récente en tête : type, date, durée, sujet, compte rendu, auteur, participants nommés ; une activité retirée en pierre tombale |
| `crm_stale_card_list` | `workspace:workspace` | `stale_cards()` | les affaires figées de l'espace, du plus gros retard au plus petit, avec l'étape, le seuil et le retard |
| `crm_card_mine` | `workspace:workspace` | la lecture de « Ma journée » (`CRM-061`) | les affaires à échéance en trois groupes — en retard, aujourd'hui, à venir sur sept jours — pour **la personne**, ou pour tout ce qu'elle lit (`scope` : `mine`, `all`) |

**L'ancre facultative.** `crm_card_list` accepte un `channel_id` facultatif. Absent, aucune ancre n'est résolue pour
lui. Présent, il est lu sous le jeton et soumis à la même matrice que l'espace. La vérification de démarrage le permet
pour une ancre `autres` dont l'argument a une valeur par défaut `None`, et pour elle seule.

**Ce que la tranche ne fait pas.** Aucune écriture : c'est T2.b. Aucune pièce jointe, aucun message : c'est la famille
`mail`. Aucune lecture des recettes ni des coûts d'une affaire : ce sont les familles `revenues` et `budgets`.

### 9.2 ter Tranche `cards`, écriture — `CRM-104` T2.b (liste fixée, **validée le 2026-10-23**, décision 655)

Décision 652. **Douze** outils — le texte proposé disait « treize », une erreur de compte ; la liste est celle du
tableau. Chacun appelle **la table ou la fonction que la webapp appelle pour le même geste**, sous le
jeton de la personne : la base garde ses règles, et l'outil traduit ses refus (§9.3).

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_card_create` | `create` | `channel:channel_id` | `create_card(p_channel, p_titre)` | l'affaire naît à l'étape initiale ; rend son identifiant et sa fiche résumée |
| `crm_card_comment_add` | `create` | `card:card_id` | `POST card_comments` | texte brut, 10 000 caractères au plus ; aucune mention |
| `crm_card_activity_add` | `create` | `card:card_id` | `POST card_activities`, puis un `POST card_activity_participants` par participant | `CRM-067` T4 ; mêmes règles qu'à l'écran — date jamais future, durée 1 à 1440 ; un participant refusé n'annule pas l'activité, l'issue le compte |
| `crm_card_update` | `update` | `card:card_id` | `PATCH cards` (titre, description) puis, depuis `CRM-111` T2.3.2, `PATCH card_placements` sur le rattachement de l'affaire (montant, probabilité, prochaine action et échéance, responsable) — deux écritures, chacune jugée par sa règle ; `card_field_values` en `upsert` sur `(card_id, field_id)` pour les réponses au formulaire | seuls les champs donnés sont écrits ; le responsable est **nommé** parmi les membres de l'espace, une réponse est désignée par la **clé** de son champ dans le workflow de l'affaire |
| `crm_card_move` | `update`, `destructiveHint` | `card:card_id` | `move_card(card_id, to_step_id, comment)` | l'étape d'arrivée est **nommée**, résolue dans le workflow de l'affaire ; refus traduits : transition non déclarée, motif exigé, champs exigés manquants (nommés par leur libellé) |
| `crm_card_move_to_channel` | `update`, `destructiveHint` | `card:card_id` ; `autres` : `channel:to_channel_id` | `move_card_to_channel(card_id, to_channel_id, to_step_id, discard_field_values)` | sur un changement de workflow, l'étape d'arrivée doit être nommée et la perte des réponses **acceptée** (`discard_field_values`), sinon le refus dit combien seraient perdues |
| `crm_card_snooze` | `update` | `card:card_id` | `snooze_card(card_id, until)` | — |
| `crm_card_wake` | `update` | `card:card_id` | `wake_card(card_id)` | — |
| `crm_card_contact_link` | `update` ; `aussi` : `contacts:consulter` | `card:card_id` ; `autres` : `contact:contact_id` | `POST card_contacts` | rôle libre, facultatif |
| `crm_card_contact_unlink` | `update` ; `aussi` : `contacts:consulter` | `card:card_id` ; `autres` : `contact:contact_id` | `DELETE card_contacts` | zéro ligne rendue est un refus, jamais un succès |
| `crm_card_activity_update` | `update` | `activity:activity_id` (genre nouveau : `card_activities.workspace_id`) | `PATCH card_activities`, puis les participants par différence | l'auteur seul, comme à l'écran ; aucun outil de retrait (décision 648) |
| `crm_card_trash` | `delete`, `destructiveHint` | `card:card_id` | `PATCH cards set deleted_at` — le geste de la fiche (`CRM-077`) | l'affaire part à la corbeille, d'où un administrateur la restaure ; rien n'est purgé |

**Les identifiants qui ne sont pas des ancres.** Trois arguments désignent un objet sans être résolus par la politique,
parce que l'objet est **jugé dans l'affaire** par la base ou par l'outil :
- l'étape d'arrivée, **par son nom**, cherchée parmi les étapes du workflow de l'affaire lue sous le jeton ;
- le responsable, **par son nom**, cherché parmi les membres de l'espace de l'affaire ;
- les participants d'une activité (`participant_contact_ids`, `participant_member_ids`), que le trigger de la base
  refuse hors de l'affaire (`participant_outside_card`, `docs/SPEC-activites.md` §3).

Aucun ne peut donc désigner un objet d'un autre espace. La vérification de démarrage (§9.1) ne vise que les arguments
terminés par `_id` : ces listes finissent par `_ids`, et la raison est écrite ici.

**Ce que la tranche ne fait pas.** Ni corriger ni retirer un commentaire ; ni retirer une activité (décision 648) ; ni
restaurer une affaire de la corbeille ; ni archiver une affaire ; ni poser une mention. Ce sont des gestes d'écran.

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte, journal écrit ; et **E2E** : une affaire créée par le connecteur paraît au board,
et sa timeline nomme la personne.

### 9.2 quater Tranche `structure` et recherche — `CRM-104` T1 (liste fixée, **validée le 2026-10-24**, décision 656)

Décision 652 : elle suit la tranche `cards`. **Douze outils**, qui lisent et écrivent ce que l'arborescence et la
palette de recherche de la webapp lisent et écrivent (`administration-arborescence.ts`, `recherche.ts`). Les écritures
sont réservées par la base à qui administre l'espace ; l'outil traduit son refus.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_search` | référence | — | `global_search(p_terme, p_limite)` | chaque ligne n'est rendue que si la matrice ouvre `read` sur la famille de son objet **dans son espace** : `card` et `comment` → `cards`, `contact` et `organization` → `contacts`, `message` → `mail` (les valeurs de `kind` sont celles de la base, anglaises depuis la `0216`, `INC-286` lot 6) |
| `crm_track_list` | `read` | `workspace:workspace` | `tracks` | nom, slug, description, couleur, icône, rang, archivé ; les tracks à la corbeille n'y sont pas |
| `crm_track_get` | `read` | `track:track_id` | `tracks`, `channels` | le track et ses channels, avec leur workflow nommé et `can_write` (`is_writable`, `CRM-093`) |
| `crm_channel_list` | `read` | `workspace:workspace` ; `autres` : `track:track_id`, **facultative** | `channels` | par track au besoin |
| `crm_channel_get` | `read` | `channel:channel_id` | `channels`, `workflows` | description, workflow nommé, `can_write`, nombre d'affaires actives |
| `crm_workflow_get` | `read` | `workflow:workflow_id` (genre nouveau : `workflows.workspace_id`) | `workflows`, `workflow_steps`, `workflow_transitions`, `form_fields`, `workflow_transition_required_fields` | les étapes dans l'ordre (initiale, probabilité, seuil de relance), les transitions déclarées (motif exigé, champs exigés **par libellé**), les champs du formulaire |
| `crm_track_create` | `create` | `workspace:workspace` | `POST tracks` | nom, slug, couleur, icône, description |
| `crm_channel_create` | `create` | `track:track_id` ; `autres` : `workflow:workflow_id` | `POST channels` | le workflow est obligatoire (`CRM-033`) |
| `crm_track_update` | `update` | `track:track_id` | `PATCH tracks` | nom, couleur, icône, description — **jamais le slug**, l'adresse du track (`administration-arborescence.ts`) |
| `crm_channel_update` | `update` | `channel:channel_id` | `PATCH channels` | nom, description — **jamais le workflow** : le changer passe par `change_channel_workflow` et le remappage des affaires (`CRM-019`), un geste d'écran |
| `crm_track_trash` | `delete`, `destructiveHint` | `track:track_id` | `PATCH tracks set deleted_at` | le geste de l'arborescence (`CRM-077`) ; restaurable par un administrateur |
| `crm_channel_trash` | `delete`, `destructiveHint` | `channel:channel_id` | `PATCH channels set deleted_at` | idem |

**Ce que la tranche ne fait pas.** Ni archiver ni réordonner un track ou un channel ; ni éditer un workflow, ni le
publier, ni le restaurer ; ni le catalogue des nœuds. *Révisé par `CRM-134` (décision 871) : archiver et désarchiver un
channel entrent dans la famille, par `crm_channel_archive` (§9.2 *unvicies*).* Ce sont des gestes d'écran d'administration. `crm_workflow_get`
dit ce qu'il faut savoir pour déplacer une affaire (`crm_card_move`).

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (un business developer qui crée un track : la base le réserve à l'administrateur),
journal écrit ; la recherche **filtrée par la matrice**, une famille fermée retirant ses lignes ; et **E2E** : un channel
créé par le connecteur paraît dans la barre d'onglets du track.

### 9.2 quinquies Tranche `contacts` — `CRM-104` T3 (liste fixée, **validée le 2026-10-24**, décision 660)

**Quatre outils**, ceux que le carnet de la webapp offre pour un contact (`contacts.ts`), sous le jeton de la personne.
*Révisée par la décision 660* : la proposition en comptait six. Les deux lectures d'organisation partent dans la famille
nouvelle `organizations` de `CRM-114`, avec leur création et leur modification (décision 659 : une permission distincte).

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_contact_list` | `read` | `workspace:workspace` ; `autres` : `organisation:organization_id`, **facultative** | `contacts` | par nom, adresse ou fonction (`query`), par organisation ; paginé ; l'organisation de chaque contact nommée |
| `crm_contact_get` | `read` | `contact:contact_id` | `contacts`, `card_contacts` | la fiche, son organisation nommée, et les affaires auxquelles il est lié, avec son rôle dans chacune |
| `crm_contact_create` | `create` | `workspace:workspace` ; `autres` : `organisation:organization_id`, **facultative** | `POST contacts` | nom obligatoire ; fonction, adresse, téléphone, organisation existante facultatifs |
| `crm_contact_update` | `update` | `contact:contact_id` ; `autres` : `organisation:organization_id`, **facultative** | `PATCH contacts` | seuls les champs donnés ; une chaîne vide efface un champ facultatif ; `detach_organization` retire l'organisation |

**Ce que la tranche ne fait pas, et pourquoi.**
- **Aucun outil de suppression d'un contact.** Le CRM ne sait que le **détruire**, ses rattachements avec lui, et
  « supprimer » ne veut jamais dire purger (§6.1, arbitrage A4). Le geste reste celui de la fiche du contact.
- **Les organisations** — les lire, les créer, les modifier — sont la famille `organizations` de `CRM-114`.
- **Le rôle d'un contact dans une affaire** se pose avec `crm_card_contact_link` (`cards`).

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (la lectrice qui crée un contact), journal écrit ; et **E2E** : un contact créé par
le connecteur paraît dans le carnet.

### 9.2 sexies Famille `organizations` — `CRM-114` T4 (liste fixée par `docs/SPEC-organisations.md` §5, **validée le 2026-10-24**, décision 663)

**Quatre outils**, ceux de l'onglet « Organisations » et de la fiche d'organisation de la webapp (`organisations.ts`),
sous le jeton de la personne. **Aucun outil de suppression** (décision 660).

| Outil | Action | Ancre | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_organization_list` | `read` | `workspace:workspace` | `organizations`, compte embarqué `contacts(count)` | par nom ou domaine (`query`) ; par nom ; paginé ; le nombre de contacts de chacune |
| `crm_organization_get` | `read` | `organisation:organization_id` | `organizations`, `contacts` | la fiche, et ses contacts (nom, fonction, adresse, téléphone) |
| `crm_organization_create` | `create` | `workspace:workspace` | `POST organizations` | nom obligatoire ; domaine (mis en minuscules, comme l'écran) et site web facultatifs |
| `crm_organization_update` | `update` | `organisation:organization_id` | `PATCH organizations` | seuls les champs donnés ; une chaîne vide efface le domaine ou le site web |

**Refus nommés** : `domain_taken` (`23505`, le domaine est unique dans l'espace) ; la contrainte de forme nommée
(`organizations_name_check`, `organizations_domain_check`, `organizations_website_check`) ; le reste comme partout.

**`crm_search` suit la famille** (décision 666) : un résultat `organization` est filtré par `organizations:consulter`,
et non plus par `contacts:consulter`. Une permission distincte (décision 659) qui laisserait la recherche montrer les
organisations à qui ne la tient pas ne serait pas distincte. Le nom de l'organisation d'un **contact**, lui, reste dans
les lectures de contact : c'est un attribut du contact, comme l'écran du carnet le montre à tout lecteur du carnet.

**La matrice de l'onglet « Connecteur MCP »** gagne la ligne « Organisations » (phrase de portée : « Organisations du
carnet, et leurs contacts en lecture ») ; celle de « Contacts » devient « Contacts du carnet ».

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (la lectrice qui crée une organisation), journal écrit ; `crm_search` sans
`organizations:consulter` ne rend aucune organisation ; et **E2E** : une organisation créée par le connecteur paraît dans
l'onglet « Organisations ».

### 9.2 septies Famille `budgets` — `CRM-104` T4 (liste fixée, **validée le 2026-10-24**, décisions 668 et 669)

**Neuf outils** : les lectures des budgets et des coûts, et les **lignes de coût d'une affaire**, en miroir de la famille
`revenues` (§9.2 et `docs/SPEC-recettes.md` §7). Les mêmes tables que la webapp (`budgets.ts`, `couts-ecrans.ts`,
`card-costs.ts`, `reels-ligne.ts`, `couts-a-saisir.ts`), sous le jeton de la personne ; la base tient le réel dérivé, la
ligne soldée figée, le rattachement à un budget ou une occurrence clôturés, et la garde d'écriture de l'affaire.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_budget_list` | `read` | `workspace:workspace` ; `autres` : `track:track_id`, **facultative** | `budgets`, `card_costs` | les budgets des tracks lisibles : nom, devise, récurrent, enveloppe, clôturé, seuil d'ancienneté ; prévu et réel cumulés des lignes lisibles, par budget ; `include_closed` |
| `crm_budget_get` | `read` | `budget:budget_id` | `budgets`, `budget_occurrences`, `card_costs` | le budget, ses occurrences (période, enveloppe, clôturée) et ses lignes, chacune avec son affaire ; prévu, réel et lignes sans réel par occurrence |
| `crm_card_cost_list` | `read` | `card:card_id` | `card_costs`, `card_cost_actuals` | les lignes de coût d'une affaire : libellé, prévu, réel (somme des réels), soldée, budget et occurrence nommés, et chaque réel |
| `crm_costs_to_enter` | `read` | `workspace:workspace` ; `autres` : `track:track_id`, **facultative** | `card_costs` (`is_actual_writable`) | l'onglet « À saisir » : lignes non soldées, plus anciennes d'abord ; `you_can_enter` ; paginé |
| `crm_card_cost_add` | `create` | `card:card_id` ; `autres` : `budget:budget_id` | `POST card_costs` | libellé, prévu, budget ; occurrence exigée si le budget est récurrent, refusée sinon (la base le dit) |
| `crm_card_cost_actual_add` | `create` | `cost:cost_id` | `POST card_cost_actuals` | montant, date (aujourd'hui par défaut), libellé ; refusé sur une ligne soldée |
| `crm_card_cost_update` | `update` | `cost:cost_id` ; `autres` : `budget:budget_id`, **facultative** | `PATCH card_costs` | libellé, prévu, budget et occurrence ; seuls les champs donnés ; le réel n'est pas écrivable |
| `crm_card_cost_actual_update` | `update` | `cost_actual:cost_actual_id` | `PATCH card_cost_actuals` | montant, date, libellé ; refusé sur une ligne soldée |
| `crm_card_cost_settle` | `update` | `cost:cost_id` | `PATCH card_costs` (`settled_at`) | solder (sans réel, la ligne vaut 0) ou rouvrir |

**Trois genres d'ancre nouveaux** : `cost` (`card_costs`, résolu jusqu'à l'espace par son affaire) et `cost_actual`
(`card_cost_actuals`, par sa ligne puis son affaire), comme `revenue` et `revenue_actual` ; et `occurrence`
(`budget_occurrences`, par son budget puis son track), parce que le moteur exige que **tout identifiant** passé à un
outil soit une ancre déclarée (§6.2) : l'`occurrence_id` de `crm_card_cost_add` et de `crm_card_cost_update` est une
ancre `autres` facultative. *Précision apportée en écrivant le code, sans changer la liste validée.*

**Refus nommés** : `ligne soldee` et `reel derive` (les messages de la base, comme pour les recettes) ; l'occurrence
exigée, interdite ou d'un autre budget, et le rattachement à un budget ou une occurrence clôturés (les fragments de
`FRAGMENTS_REFUS_COUT`) ; une référence absente (`23503`) ; le reste comme partout.

**Ce que la tranche ne fait pas, et pourquoi.**
- **Aucune suppression** d'une ligne de coût ni d'un réel : le CRM ne sait que les **détruire** (§6.1, arbitrage A4).
- **L'administration des budgets** — créer, modifier, clôturer un budget, ses occurrences — reste un geste de l'écran,
  réservé par la base aux administrateurs (décision 668).
- **Les histogrammes et cumuls des écrans « Coûts »** ne sont pas des outils : `crm_budget_list` et `crm_budget_get`
  rendent les sommes, sans additionner deux devises.

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (la lectrice qui ajoute une ligne), journal écrit ; et **E2E** : une ligne de coût
ajoutée par le connecteur paraît dans la section « Coûts » de la fiche de l'affaire.

### 9.2 octies Famille `time` — `CRM-104` T5 (liste fixée, **validée le 2026-10-24**, décisions 671 et 672)

**Trois outils** : lire ses saisies de temps et le rapport valorisé, et **poser une case de la grille** — les mêmes tables et
la même fonction que la webapp (`saisie-temps.ts`, `rapport-temps.ts`), sous le jeton de la personne. La base tient le
reste : une saisie par personne, jour et cible (index uniques), des minutes par quarts d'heure jusqu'à 7 h
(`time_entries_minutes_check`), le plafond journalier, et `app.can_write_time_entry` — soi-même, ou l'administrateur de
l'espace pour un autre, sur une cible que cette personne peut lire.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_time_entry_list` | `read` | `workspace:workspace` ; `autres` : `track:track_id`, `channel:channel_id`, `card:card_id`, **facultatives** | `time_entries` | une période (`date_from`, `date_to`, 93 jours au plus) ; vos saisies par défaut, celles d'une personne **nommée**, ou de tout l'espace (`everyone`) — la RLS ne rend que les siennes à qui n'administre pas ; chaque saisie avec sa cible nommée ; total en minutes |
| `crm_time_report` | `read` | `workspace:workspace` ; `autres` : `track:track_id`, `card:card_id`, **facultatives** | `public.valued_time` | minutes et coût valorisé par personne et cible sur la période, ramenés aux tracks de l'espace ; montants par devise, jamais additionnés entre devises ; les minutes sans taux comptées à part ; chaque ligne porte `shared` — une saisie sur une affaire à plusieurs rattachements lisibles paraît sous chacun, et les totaux ne la comptent qu'une fois (`CRM-111` T4.1, décision 814) |
| `crm_time_entry_set` | `update` | `workspace:workspace` ; `autres` : `track:track_id`, `channel:channel_id`, `card:card_id`, **facultatives** (exactement une) | `time_entries` (`POST`, `PATCH` ou `DELETE` de la case) | les minutes d'une personne (vous par défaut, ou nommée), un jour, sur une cible ; la case existante est remplacée ; **0 vide la case**, comme l'écran (décision 671) |

**La personne est nommée, jamais désignée par un identifiant** : le moteur exige que tout identifiant passé à un outil
soit une ancre (§6.2), et il n'existe pas d'ancre « profil ». Le nom est résolu parmi les membres de l'espace, comme le
responsable de `crm_card_update` ; un nom ambigu ou inconnu est refusé.

**Refus nommés** : `plafond journalier` (le total du jour dépasserait la limite) ; les minutes hors forme
(`time_entries_minutes_check`) ; une saisie qui n'est pas permise (`42501`) ; le reste comme partout.

**Ce que la tranche ne fait pas, et pourquoi.**
- **Le coût du personnel** — les versions de taux — reste un geste de l'écran, réservé aux administrateurs.
- **Aucun outil de suppression** distinct : vider une case est le geste de la grille, rangé sous `update` (décision 671).

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (la saisie d'une personne qu'on n'administre pas, le plafond), journal écrit ; et
**E2E** : du temps posé par le connecteur paraît dans la bande « Votre semaine » de la fiche de l'affaire.

### 9.2 nonies Famille `goals` — `CRM-104` T6 (liste fixée, **validée le 2026-10-24**, décisions 673 et 674)

**Six outils**, ceux du catalogue (§9.2) : lire les canevas d'objectifs, et les composer sans jamais rien détruire. Les
mêmes tables que la webapp (`objectifs.ts`, `objectifs-ecriture.ts`) : `goal_boards`, `goal_blocks`, `goal_links`, sous
le jeton de la personne ; la base décide qui écrit un tableau (`is_writable`). **L'avancement d'un bloc est
manuel** (`fill_percent`, `docs/SPEC-goals.md` §1) : le connecteur l'écrit, il ne le calcule jamais.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_goal_board_list` | `read` | `workspace:workspace` | `goal_boards` | les tableaux de l'espace, par position ; les archivés avec `include_archived` |
| `crm_goal_board_get` | `read` | `board:board_id` | `goal_boards`, `goal_blocks`, `goal_links` | le tableau, `can_write` ; ses blocs **en texte** — titre, texte, avancement, channel lié nommé — dans l'ordre de lecture du canevas (haut en bas, gauche à droite) ; ses flèches entre blocs, avec leur sens |
| `crm_goal_block_add` | `create` | `board:board_id` ; `autres` : `channel:channel_id`, **facultative** | `POST goal_blocks` | titre, texte, avancement (0 à 100), channel lié ; **placé automatiquement** à droite du bloc le plus à droite, à la taille d'un bloc neuf de l'écran |
| `crm_goal_link_add` | `create` | `board:board_id` ; `autres` : `block:source_block_id`, `block:target_block_id` | `POST goal_links` | une flèche entre deux blocs du tableau ; sens `forward`, `backward` ou `both` ; libellé facultatif ; un doublon est refusé (`23505`) |
| `crm_goal_block_update` | `update` | `block:block_id` ; `autres` : `channel:channel_id`, **facultative** | `PATCH goal_blocks` | titre, texte (chaîne vide qui efface), avancement, channel lié ou détaché ; **jamais la géométrie** — déplacer ou redimensionner reste un geste de l'écran |
| `crm_goal_board_archive` | `delete` | `board:board_id` | `PATCH goal_boards` (`archived_at`) | archive le tableau, ou le désarchive (`archived=false`) ; c'est le « supprimer » du §6.1, jamais une purge |

**Un genre d'ancre nouveau** : `block` (`goal_blocks`, résolu jusqu'à l'espace par son tableau). `board` existe déjà.

**Ce que la tranche ne fait pas, et pourquoi.**
- **Aucune suppression d'un bloc ni d'une flèche** : le CRM ne sait que les détruire (A4).
- **Ni créer, ni renommer, ni réordonner un tableau** : ces gestes restent ceux de l'écran (décision 673).
- **Ni la géométrie, ni la couleur** d'un bloc : la composition visuelle du canevas reste à l'écran.

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (la lectrice qui ajoute un bloc), journal écrit ; et **E2E** : un bloc ajouté par le
connecteur paraît sur le canevas, avec son avancement.

### 9.2 decies Famille `mail` — `CRM-104` T7 (liste fixée, **validée par la session le 2026-10-24**, décision 684, **confirmée par le responsable**, décision 706 ; périmètre arbitré par la décision 676)

> **Révisée par `CRM-128`** (décision 829, `docs/SPEC-mails-prepares.md` §5 ; *écrit le 2026-11-03, avant le code*) :
> **le connecteur n'envoie plus**. `crm_mail_send` est retiré du catalogue, sans alias ; `crm_mail_prepare` écrit un
> mail préparé que seule la personne relit et envoie depuis l'interface web, `crm_mail_draft_list` liste ses mails
> préparés en attente, `crm_mail_draft_discard` en écarte un (genre d'ancre `draft`). Même famille, actions `create`,
> `read` et `delete`, aucune case nouvelle. La base refuse tout envoi direct sous le jeton du connecteur
> (`review_required`). **Écrit en développement par `CRM-128` T3 le 2026-11-03** : ce qui suit décrit l'état livré par
> `CRM-104` T7, en vigueur en production jusqu'à la livraison de `CRM-128` ; partout où il dit « envoyer », lire
> « préparer » (`prepare_email` au lieu de `queue_outbound_email`, sans `destructiveHint`).

**Trois outils** : lire les messages d'une affaire, en lire un, et **envoyer un email depuis une affaire** par la même
file que l'écran (`envoi.ts`, `inbox.ts`) — `public.queue_outbound_email`, qui garde le droit d'écrire sur l'affaire,
le droit d'emprunter l'identité d'expédition, la signature, le quota et le journal de l'affaire.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_card_mail_list` | `read` | `card:card_id` | `mail_messages` | les messages classés dans l'affaire, du plus ancien au plus récent : sens, date, expéditeur, destinataires, objet, un extrait du texte ; paginé ; **jamais les pièces jointes** |
| `crm_mail_get` | `read` | `message:message_id` | `mail_messages` | un message : en-têtes et **texte** (`body_text`) ; ni le HTML ni les pièces jointes |
| `crm_mail_send` | `create` (`destructiveHint` ; `aussi` : `cards:read`) | `card:card_id` ; `autres` : `message:in_reply_to_message_id`, **facultative** | `public.queue_outbound_email` | destinataires, copie, objet, texte ; l'identité d'expédition **désignée par son adresse** parmi celles que la personne peut emprunter (la sienne, ou celle du service pour un administrateur) ; en réponse éventuelle à un message de l'affaire |

**Un genre d'ancre nouveau** : `message` (`mail_messages`, qui porte son espace). L'identité d'expédition est désignée
par son adresse et non par un identifiant : le moteur exige que tout identifiant soit une ancre (§6.2), et l'adresse est
ce que la personne connaît.

**L'envoi est irréversible et sort du CRM** : `destructiveHint` l'annonce, pour que l'assistant demande confirmation
avant d'appeler l'outil. Le message part par la file de l'écran, avec la signature de l'identité, et paraît dans le fil
de l'affaire comme un envoi depuis l'écran.

**Refus nommés** : le quota de l'identité atteint (`23505`), une adresse ou une saisie invalide (`23514`), une écriture
ou une identité non permises (`42501`) ; une adresse d'expédition inconnue est refusée avant l'appel, en nommant les
adresses possibles.

**L'état lu, ajouté par `CRM-057` tranche 2** (décision 708, M1 B ; `docs/SPEC-mail-subsystem.md` §18 bis.5) :
`crm_card_mail_list` et `crm_mail_get` rendent `read`, l'état de la personne que le connecteur représente. Aucun outil ne
marque, et lire par le connecteur ne marque pas. Même action `read`, aucune case nouvelle.

**La copie cachée, ajoutée par `CRM-058` tranche 2** (décision 708, M2 B ; `docs/SPEC-mail-subsystem.md` §19 bis.2
point 9) : `crm_mail_send` prend `bcc` (cinquante adresses au plus), transmis en `p_bcc` ; remise par l'enveloppe, jamais
montrée aux destinataires. Même action `create`, aucune case nouvelle.

**Les pièces jointes lues, ajoutées par `CRM-074` T4** (décisions 788 et 789 ; `docs/SPEC-pieces-jointes.md` §6) — elles
**révisent** la ligne « ni lues ni envoyées » ci-dessous, pour la lecture seulement. Même famille, même action
`read`, **aucune case nouvelle** :
- `crm_card_mail_list` et `crm_mail_get` remplacent `attachment_count` par **`attachments`** : pour chaque pièce, par nom,
  `id`, `filename`, `mime_type`, `size_bytes` et `status` (`available` pour une pièce saine, `scanning`, `infected`,
  `not_scanned`) ; jamais le contenu ni le chemin de stockage ;
- **`crm_mail_attachment_get`**, ancre **`attachment:attachment_id`** (genre d'ancre nouveau : `mail_attachments`, résolue
  jusqu'à l'espace par son message), rend **la pièce elle-même** : une image (PNG, JPEG, GIF, WebP) en contenu image, tout
  autre fichier en **ressource embarquée binaire** (`crm://attachments/<id>/<nom>`, avec son type), les métadonnées en
  contenu structuré. Seule une pièce `available` se rend (`attachment_not_available` sinon), **jusqu'à 25 Mo**
  (`attachment_too_large`, vérifié sur la ligne puis pendant la lecture). La lecture passe **sous le jeton interne de la
  personne** par l'API de stockage : la politique de la migration `0029` (pièce saine, message lisible) s'applique telle
  quelle ; un objet illisible rend le refus uniforme. La garde de taille de l'audit (§9.1) ne mesure que le texte et le
  contenu structuré : le contenu binaire est borné par les 25 Mo.

**Les pièces non analysées, et les pièces d'un mail préparé — révisé par `CRM-143` T5** (décisions 889 et 892 ;
`docs/SPEC-pieces-jointes.md` §17.6 ; *écrit avec le code le 2026-11-10*). Même famille, mêmes actions, **aucune case
nouvelle** :
- **les statuts** rendus par `crm_card_mail_list` et `crm_mail_get` se précisent : `available`, `infected`, `scanning`
  (`pending` depuis quinze minutes au plus), **`not_scanned_unavailable`** (`skipped` faute d'antivirus, ou `pending` depuis
  plus de quinze minutes), **`not_scanned_too_large`** (jamais conservée) ; `not_scanned` ne reste que pour un état que la
  base ne devrait pas rendre, et ne se lit jamais ;
- **`crm_mail_attachment_get`** gagne **`acknowledge_unscanned`** (booléen, faux par défaut). Sur une pièce
  `not_scanned_unavailable`, sans lui, l'outil refuse en le disant — `attachment_not_scanned`, la raison et le moyen, le
  paramètre ; avec lui, il appelle `acknowledge_unscanned_attachment` **sous le jeton de la personne**, puis lit la pièce :
  la règle du stockage lit cette confirmation. Une pièce devenue saine entre-temps se lit. `infected`, `scanning` et
  `not_scanned_too_large` sont refusées dans tous les cas (`attachment_not_available`) ;
- **`crm_mail_prepare`** gagne **`attachments`** : au plus 10 objets `{filename, content_base64, mime_type?}`, 10 Mo décodés
  en tout, décodés et bornés **avant tout dépôt**. Chaque fichier est déposé **sous le jeton de la personne** dans
  `mail-outbound-attachments`, au chemin `<espace>/<personne>/<aléa>/<nom>` — le nom nettoyé comme par l'écran
  (`nomDeDepot`) —, puis ses chemins passent à `prepare_email` en `p_attachments`. Un dépôt refusé, ou un mail que la base
  refuse de préparer, fait retirer les dépôts déjà faits. Le résultat nomme les pièces jointes, nom et taille.

**Ce que la tranche ne fait pas, et pourquoi.**
- **Les pièces jointes** : ni lues ni envoyées — y compris depuis `CRM-058` tranche 2 (décision 708). *Révisé par
  `CRM-074` T4 : elles se lisent (ci-dessus) ; l'envoi reste exclu.* *Révisé par `CRM-143` T5 : un mail préparé porte des
  pièces, que la personne relit et envoie ; le connecteur n'envoie toujours rien.*
- **Classer, déclasser ou mettre en sommeil un fil** de la boîte de réception : gestes de l'écran.
- **Les modèles et les séquences** : gestes de l'écran.

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice, refus
par le CRM malgré la matrice ouverte (la lectrice qui envoie), journal écrit ; l'envoi est constaté dans `mail_outbox`,
sans relève réelle ; et **E2E** : un email envoyé par le connecteur paraît dans le fil de l'affaire.

**Précisions du contrat, mesurées sur la pile de développement le 2026-10-24 avant le code (décision 684)** — la liste
ci-dessus est inchangée :

- **`crm_card_mail_list`** lit `mail_messages` où `card_id` est l'affaire, du plus ancien au plus récent (`received_at`,
  puis `id`, ordre total), `limit` 25 par défaut, borné à 100, `offset`. Chaque ligne : `id`, `direction` (`inbound`,
  `outbound`), `sent_at`, `received_at`, `from` (`address`, `name`), `to`, `cc`, `subject`, `excerpt` — les 280 premiers
  caractères du corps affichable, espaces resserrés — et `attachment_count`, le **nombre** de pièces jointes (compte
  embarqué `mail_attachments(count)`). Le nombre est donné pour que leur absence du connecteur ne soit pas une perte
  silencieuse ; leur contenu ni leur nom ne le sont jamais.
- **`crm_mail_get`** lit un message que la RLS rend — classé ou non, comme ceux que rend `crm_search` — : en-têtes,
  `card_id`, `classification`, `attachment_count`, et `body`. **Le corps affichable est celui de l'écran**
  (`corpsAffichable` d'`inbox.ts`) : `body_text` s'il n'est pas vide, sinon le HTML réduit en texte par la même règle que
  `reduireHtmlEnTexte`, et `body_from_html` le dit. Le HTML lui-même n'est jamais rendu.
- **`crm_mail_send`** prend `card_id`, `to` (une à cinquante adresses), `cc` (facultatif, même borne), `subject`, `body`,
  `from_address` et `in_reply_to_message_id`, ces deux derniers facultatifs. Il appelle `queue_outbound_email` avec
  `p_cc`, que la fonction accepte déjà — le même appel que l'écran, un paramètre de plus que son formulaire.
  - **L'identité d'expédition** est cherchée dans `mail_outbound_identities` de l'espace de l'affaire, parmi celles que
    la personne peut emprunter — **les siennes, et elles seules** : l'identité de service ne s'emprunte plus, même par
    un administrateur (décision 805, INC-335) ; c'est le filtre de `lireIdentitesDisponibles`. L'adresse se compare
    sans la casse. **Absente**, elle vaut l'identité **par défaut** de la personne, à défaut l'unique identité possible ;
    s'il y en a plusieurs sans défaut, l'appel est refusé en nommant les adresses possibles, et s'il n'y en a aucune, en
    le disant. *Révision de la décision 684 par la décision 805* : le défaut n'est pas un choix implicite, c'est le
    choix explicite de la personne, fait dans les réglages. Famille `mail`, action `create` : aucune famille ni
    case nouvelle.
  - **Une réponse** désigne un message **classé dans cette affaire** : un message lisible d'une autre affaire, ou non
    classé, est refusé (`reply_outside_card`) avant l'appel — la fonction ne le vérifie pas, l'écran ne le propose pas.
    En réponse, `subject` est facultatif et vaut l'objet du message préfixé une seule fois (`objetDeReponse`).
  - **Refus nommés**, et non le refus uniforme : l'affaire est lisible, la personne doit savoir pourquoi l'envoi
    échoue — `forbidden` (pas le droit d'écrire sur l'affaire), `identity_not_available`, `card_not_available`
    (affaire archivée, à la corbeille ou sans adresse), `recipient_required`, `body_required`, `quota_exceeded`.
  - **Rend** l'identifiant de l'envoi en file, l'adresse d'expédition employée et l'état `queued` : le message part
    par le worker de `mail-sync`, puis paraît dans le fil de l'affaire (`direction = outbound`).
- **Le genre d'ancre `message`** : `mail_messages`, qui porte son `workspace_id`.
- **Les consignes au modèle** (`INSTRUCTIONS`) gagnent une ligne : lire le fil avant de répondre, et confirmer avec la
  personne avant tout envoi.
- **L'onglet « Connecteur MCP »** garde sa phrase de portée (« Lecture des fils ; l'envoi compte comme « ajouter » ») :
  elle décrit déjà la famille.
- **Aucune migration** : la famille est dans la liste fermée depuis `0090`.

### 9.2 undecies Famille `workflows` — `CRM-118` T1 (liste fixée, **validée le 2026-10-26**, décision 756 ; décisions 752 et 754)

**La famille.** Dixième famille, rangée **après `structure`** dans les listes fermées et dans la matrice de l'onglet
« Connecteur MCP ». Elle gouverne **ce qui écrit** un workflow, ainsi que les lectures propres à la gestion (liste,
formulaire complet, versions, comparaisons, plans). **La lecture de la composition reste à `structure`**
(`crm_workflow_get`, décision 754). Les écritures sont réservées par la base aux administrateurs d'espace
(`docs/SPEC-workflow-engine.md` §3.7) ; le connecteur n'ouvre rien de plus.

**Sous-tranches livrées séparément**, sur le modèle de `CRM-104` T2.a et T2.b. La migration et les genres d'ancre
viennent avec la première. **Le connecteur suit strictement l'écran** (décision 756) : un outil dont le geste n'a pas
encore d'écran attend la tranche d'écran de `CRM-118` (T1.b, `docs/SPEC-workflow-engine.md`) ou l'éditeur de checklists
de `CRM-068` T3b ; il est marqué *après T1.b* ou *après `CRM-068` T3b* ci-dessous.

**Genres d'ancre nouveaux** (§9.1), chacun lu sous le jeton jusqu'à son `workspace_id` :

| Genre | Table |
|---|---|
| `step` | `workflow_steps` |
| `transition` | `workflow_transitions` |
| `field` | `form_fields` |
| `checklist_item` | `workflow_step_checklist_items` |
| `version` | `workflow_versions` |
| `node` | `workflow_nodes_catalog` |

#### T2.a — le workflow, ses étapes, ses transitions (douze outils, dont deux après T1.b, et la migration)

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_workflow_list` | `read` | `workspace:workspace` | `workflows` | nom, portée, track, défaut, archivé, workflow d'origine d'une copie ; les archivés sur demande |
| `crm_workflow_create` | `create` | `workspace:workspace` ; `autres` : `track:track_id`, facultative | `POST workflows` | `creerWorkflow` : nom (`trim`), portée `global` ou `track`, `track_id` forcé à nul sous `global` ; `is_default` jamais envoyé. Un workflow naît **sans étape** : c'est un brouillon (§3.5) |
| `crm_workflow_starter_create` | `create` | `workspace:workspace` | `create_starter_workflow(p_workspace)` | le geste « workflow de départ » (`CRM-094`) |
| `crm_workflow_step_add` | `create` | `workflow:workflow_id` ; `autres` : `node:node_id` | `POST workflow_steps` | `ajouterEtape` : position en fin (trigger) ; surcharges facultatives (libellé, probabilité, seuil de relance) |
| `crm_workflow_transition_add` | `create` | `workflow:workflow_id` ; `autres` : `step:from_step_id`, `step:to_step_id` | `POST workflow_transitions` | `declarerTransition` : libellé, motif exigé |
| `crm_workflow_update` | `update` | `workflow:workflow_id` | `PATCH workflows` | **après T1.b** : le nom (`PATCH workflows`), et la désignation par défaut par la fonction atomique `set_default_workflow` (décision 758) |
| `crm_workflow_step_update` | `update` | `step:step_id` | `PATCH workflow_steps` | `surchargerEtape` : libellé, probabilité, seuil ; `null` rend la valeur du catalogue (§2.5 : `0` n'est pas `null`). `is_initial: true` suit `designerEtapeInitiale` : l'ancienne initiale retirée, puis la nouvelle posée |
| `crm_workflow_step_move` | `update` | `step:step_id` ; `autres` : `step:after_step_id`, facultative | `PATCH workflow_steps set position` | une écriture, la position entre les deux voisines (`calculerDeplacement`) ; sans `after_step_id`, en tête |
| `crm_workflow_transition_update` | `update` | `transition:transition_id` | `PATCH workflow_transitions` | `modifierTransition` : libellé, motif exigé ; ni le départ ni l'arrivée |
| `crm_workflow_step_remove` | `delete`, `destructiveHint` | `step:step_id` | `DELETE workflow_steps` | `retirerEtape` ; emporte ses arêtes (§3.4) ; **une étape occupée par une affaire est refusée par la base** ; exception assumée à « `delete` = corbeille ou archive » (décision 754) |
| `crm_workflow_transition_remove` | `delete`, `destructiveHint` | `transition:transition_id` | `DELETE workflow_transitions` | `retirerTransition` ; même exception |
| `crm_workflow_archive` | `delete`, `destructiveHint` | `workflow:workflow_id` | `PATCH workflows set archived_at` | **après T1.b**, avec la garde côté serveur qu'elle pose : refusé pour un workflow qu'emploie un channel hors corbeille (`workflow_in_use`) ou pour le workflow par défaut (`workflow_is_default`) ; archive seulement, rétablir reste un geste d'écran (décision 758) |

#### T2.b — le formulaire, la visibilité, les exigences (douze outils)

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_workflow_form_get` | `read` | `workflow:workflow_id` | `form_fields`, `form_field_rules`, `workflow_transition_required_fields`, `workflow_step_checklist_items`, `workflow_transition_required_checklist_items` | les champs, archivés compris ; la grille champ × étape (`hidden`, `visible`, `required`, ou le défaut) ; les exigences de chaque transition (champs et points de checklist) ; les points de checklist de chaque étape |
| `crm_transition_requirement_preview` | `read` | `field:field_id` ; `autres` : `step:step_id`, `transition:transition_id`, facultatives | `preview_requirement` | le nombre d'affaires touchées, sur place et à l'entrée (§7 bis.13) — à appeler avant d'exiger un champ |
| `crm_form_field_add` | `create` | `workflow:workflow_id` | `POST form_fields` | `declarerChamp` : clé, libellé, type (les quinze), options, aide |
| `crm_form_field_update` | `update` | `field:field_id` | `PATCH form_fields` | `modifierChamp` : libellé, aide, options ; **jamais la clé ni le type** |
| `crm_form_field_move` | `update` | `field:field_id` ; `autres` : `field:after_field_id`, facultative | `PATCH form_fields set position` | comme `crm_workflow_step_move` |
| `crm_form_field_visibility_set` | `update` | `field:field_id` ; `autres` : `step:step_id` | `upsert form_field_rules`, ou `DELETE` pour `default` | `reglerVisibilite`, `rendreAuDefaut` : rendre une case au défaut est un réglage |
| `crm_transition_required_field_set` | `update` | `transition:transition_id` ; `autres` : `field:field_id` | `POST` ou `DELETE workflow_transition_required_fields` | `exigerChamp`, `retirerExigence` ; `required` vrai ou faux ; `update`, un réglage de la transition (décision 756) |
| `crm_step_checklist_item_add` | `create` | `step:step_id` | `POST workflow_step_checklist_items` | **après `CRM-068` T3b** |
| `crm_step_checklist_item_update` | `update` | `checklist_item:item_id` | `PATCH workflow_step_checklist_items` | libellé, position ; **après `CRM-068` T3b** |
| `crm_transition_required_checklist_item_set` | `update` | `transition:transition_id` ; `autres` : `checklist_item:item_id` | `POST` ou `DELETE workflow_transition_required_checklist_items` | **après `CRM-068` T3b** |
| `crm_form_field_archive` | `delete`, `destructiveHint` | `field:field_id` | `PATCH form_fields set archived_at` | `archiverChamp` : un champ ne se supprime pas |
| `crm_step_checklist_item_archive` | `delete`, `destructiveHint` | `checklist_item:item_id` | `PATCH workflow_step_checklist_items set archived_at` | **après `CRM-068` T3b** ; le geste exact (archive ou retrait) suit l'éditeur |

**Les quatre outils de checklist, livrés en développement le 2026-10-27** (`CRM-068` T3b livré), dans
`mcp/crm_mcp/outils/workflows_checklists.py`, les écritures de `administration-checklists.ts`. Précisions du code :
le genre d'ancre `checklist_item` (`workflow_step_checklist_items`, qui porte son espace) ; l'ajout se place après le
dernier point de l'étape, archivés compris ; `crm_step_checklist_item_update` prend `label`, et `after_item_id` ou
`move_to_top` pour l'ordre, compté parmi les points **non archivés** de l'étape — un point archivé ne se déplace pas,
comme à l'écran (`docs/DESIGN_SYSTEM.md` §5.18) ; le geste de l'éditeur est l'**archive**, et désarchiver reste un
geste d'écran, comme restaurer un champ. Les refus nommés : `label`, `checklist_item_not_from_source_step`,
`checklist_item_already_required`, `not_required`.

#### T2.c — la copie, les versions, le remappage (sept outils)

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_workflow_version_list` | `read` | `workflow:workflow_id` | `workflow_versions` | numéro, note, auteur, date ; sans la composition |
| `crm_workflow_version_compare` | `read` | `version:base_version_id` ; `autres` : `version:target_version_id` | `compare_workflow_versions` | ajouts, retraits, modifications, par libellé |
| `crm_workflow_source_compare` | `read` | `workflow:workflow_id` | `workflow_derivations`, `compare_workflow_with_source` | la divergence d'une copie avec sa source (§4 ter) |
| `crm_workflow_remap_plan` | `read` | `version:version_id` | `plan_card_remapping(target_version_id, step_overrides)` | où chaque affaire atterrirait ; n'écrit rien ; `card_limit` n'est pas offert, l'écran ne l'envoie pas |
| `crm_workflow_copy_to_track` | `create` | `workflow:workflow_id` ; `autres` : `track:track_id` | `copy_workflow_to_track(workflow_id, track_id, new_name)` | **après T1.b** : aucun écran n'appelle la fonction aujourd'hui |
| `crm_workflow_version_publish` | `create` | `workflow:workflow_id` | `publish_workflow_version(target_workflow_id, note)` | une photographie immuable (§7 ter.5) |
| `crm_workflow_version_restore` | `update`, `destructiveHint` | `version:version_id` | `restore_workflow_version(target_version_id, step_overrides)` | réécrit la composition vivante **et remappe les affaires**, en une transaction ; le plan est rejoué dans la transaction (§7 ter.13). **Aucune empreinte vivante n'est transmise** : aucune fonction publique ne la rend, et l'écran ne l'envoie pas (`docs/SPEC-workflow-engine.md` §7 ter.14.8) — *corrigé à l'écriture du code, le 2026-10-27 ; la première rédaction le supposait possible*. La description demande de montrer le plan à la personne avant |

**Refus nommés**, et non le refus uniforme : la personne qui administre doit savoir pourquoi. Les contraintes nommées
(`23514`) et les unicités (`23505` : un nœud déjà présent, une seconde étape initiale, une arête déjà déclarée, une clé
de champ prise) ; une étape occupée (`23503`) ; une arête hors de son workflow (`23503`) ; les huit refus du plan
(`remappage invalide`, `remappage ambigu`…, §7 ter.12.4), rendus tels quels ; une empreinte périmée. Le reste comme
partout (§9.3).

**Le reste de la famille.** Les consignes au modèle (`INSTRUCTIONS`) gagnent une ligne : lire le workflow
(`crm_workflow_get`) avant de le modifier, dire à la personne ce qui va changer, montrer le plan avant une
restauration. **L'onglet « Connecteur MCP »** gagne la ligne `workflows` et sa phrase de portée, **qui grandit avec les
sous-tranches** pour ne jamais promettre un outil absent. Avec T2.a : « Créer et modifier les workflows, leurs étapes et
transitions ; la lecture reste à Structure » ; avec T2.b : « Créer et modifier les workflows, leurs étapes, transitions et
formulaire ; la lecture reste à Structure » ; avec T2.c : « … et formulaire, publier et restaurer leurs versions ; la lecture
reste à Structure » ; avec T2.d : « … et formulaire, le catalogue de nœuds, publier et restaurer leurs versions ; la
lecture reste à Structure ». Cible, toutes sous-tranches livrées : « Créer, modifier et archiver les
workflows, leurs étapes, transitions et formulaire, le catalogue de nœuds ; versions, copie, workflow d'un channel. La
lecture d'un workflow reste à Structure. »

**La migration** (T2.a, au prochain numéro libre) : `workflows` après `structure` dans les quatre listes fermées
(`mcp_droits_famille`, `mcp_is_allowed`, `mcp_account`, `mcp_set_grants`), sur le modèle de `0101` ; retour arrière :
retirer les droits de la famille, puis réappliquer `0101`.

#### T2.d — le catalogue de nœuds, le workflow d'un channel (six outils)

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_workflow_node_list` | `read` | `workspace:workspace` | `workflow_nodes_catalog` | clé, libellé, type, couleur, probabilité et seuil par défaut, rang ; les archivés sur demande |
| `crm_workflow_node_create` | `create` | `workspace:workspace` | `POST workflow_nodes_catalog` | `creerNoeud` |
| `crm_workflow_node_update` | `update` | `node:node_id` | `PATCH workflow_nodes_catalog` | `modifierNoeud` : libellé, **type**, couleur, probabilité et seuil — *le type ajouté à l'écriture du code, le 2026-10-27 : l'écran le modifie* ; **jamais la clé** (§2.3) |
| `crm_workflow_node_move` | `update` | `node:node_id` ; `autres` : `node:after_node_id`, facultative | `PATCH workflow_nodes_catalog set position` | `deplacerNoeud`, comme `crm_workflow_step_move` |
| `crm_workflow_node_archive` | `delete`, `destructiveHint` | `node:node_id` | `PATCH workflow_nodes_catalog set archived_at` | `archiverNoeud` ; la garde d'un nœud occupé (`docs/SPEC-workflow-engine.md` §2.6) est rendue nommée |
| `crm_channel_workflow_change` | `update`, `destructiveHint` | `channel:channel_id` ; `autres` : `workflow:workflow_id` | `change_channel_workflow(channel_id, workflow_id, step_mapping, discard_field_values)` | **après T1.b** ; remappe toutes les affaires du channel, la correspondance des étapes explicite et exhaustive (`docs/SPEC-change-channel-workflow.md`) ; la perte des réponses de formulaire exigée explicitement, comme `crm_card_move_to_channel`. `crm_channel_update` (`structure`) ne change toujours pas le workflow |

#### T2.e — les quatre outils qui suivent leur écran (après T1.b)

`crm_workflow_update` (le nom ; le défaut par `set_default_workflow`), `crm_workflow_archive` (refusé `workflow_in_use`
ou `workflow_is_default`, nommés ; archive seulement), `crm_workflow_copy_to_track`, `crm_channel_workflow_change` :
leurs lignes sont dans les tableaux T2.a, T2.c et T2.d ci-dessus. Ils se livrent ensemble, une fois les écrans de
`docs/SPEC-workflow-engine.md` §7 quinquies livrés, avec les mêmes preuves.

**Livrés en développement le 2026-10-27**, après T1.b, dans `mcp/crm_mcp/outils/workflows_entete.py`. Précisions du
code : `crm_workflow_update` prend `name` et/ou `make_default` (vrai seulement : on ne retire pas le défaut, on en
désigne un autre) ; `crm_workflow_archive` sur un workflow déjà archivé ne réécrit rien ; `crm_channel_workflow_change`
reçoit `step_mapping` (une instruction par étape occupée, ordonnée comme `composerMapping`) et, sur
`step_mapping_incomplete` — que la fonction ne détaille pas —, relit les étapes occupées du channel comme le panneau pour
nommer celles qui manquent. Les consignes au modèle gagnent une ligne : demander à la personne avant
`discard_field_values`. La phrase de l'onglet atteint sa cible.

**Les points ouverts du 2026-10-26 sont tranchés** (décision 756) : les gestes sans écran reçoivent d'abord leur écran
(T1.b) ; le catalogue et le workflow d'un channel entrent dans la famille (T2.d) ; exiger ou ne plus exiger relève de
`update`.

**Preuves** (§13), par sous-tranche et par outil : succès ; refus par la matrice (case décochée) ; **refus par le CRM
malgré la matrice ouverte** (un business developer qui ajoute une étape : la base le réserve à l'administrateur) ;
journal écrit ; et **E2E** : une étape ajoutée par un vrai client MCP paraît dans l'éditeur de workflows (T2.a), un
champ exigé par le connecteur bloque un déplacement au board (T2.b), une restauration par le connecteur remappe une
affaire visible au board (T2.c).


**Révisé par `CRM-133` (2026-11-07, décisions 869 et 870 ; `docs/SPEC-workflow-engine.md` §7 sexies), dans la famille
`workflows`, sans outil, famille, case ni migration de la matrice nouvelle** :
- `crm_workflow_node_list` rend la `description` du nœud ;
- `crm_workflow_node_create` et `crm_workflow_node_update` acceptent `description` ; une chaîne vide ou blanche est
  envoyée `null` (« retirer ») ;
- `crm_workflow_step_add` et `crm_workflow_step_update` acceptent `description_override`, même règle ; `null` rend la
  description du nœud ;
- `crm_workflow_get` (famille `structure`) rend pour chaque étape sa `description_override` et sa description
  **effective**.
Le test unitaire de chaque outil et `verify-mcp.sh --rapide` le prouvent ; l'intégration écrit puis relit une description
sous un compte administrateur, et constate le refus pour un compte qui n'administre pas.

### 9.2 duodecies La checklist d'une affaire — `CRM-068` T5 (liste fixée par `docs/SPEC-checklists.md` §5, validée le 2026-10-26, décisions 747 et 748 ; précisée le 2026-10-27, décision 767)

**Famille `cards`, existante** : aucune migration, aucune ligne nouvelle dans la matrice. Lire la checklist relève de
`read`, cocher ou décocher un point de `update`. Les deux outils lisent et écrivent **la table que la fiche lit et
écrit** (`card_checklist_items`), sous le jeton de la personne : la RLS décide de ce qui est rendu et de qui coche
(`docs/SPEC-checklists.md` §3.2), et le déclencheur de la base pose l'heure, l'auteur et la ligne du fil.

**Genre d'ancre nouveau** (§9.1) : `card_checklist_item`, table `card_checklist_items`, qui porte son `workspace_id`.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Ce qu'il rend |
|---|---|---|---|---|
| `crm_card_checklist_list` | `read` | `card:card_id` | `card_checklist_items` de l'affaire, avec l'étape d'origine d'un point d'étape et les transitions qui l'exigent (`COLONNES_POINT_CHECKLIST` de la webapp) | les points **libres**, puis les points **de l'étape courante**, puis ceux des étapes traversées ; pour chacun : identifiant, libellé, coché, par qui et quand, et « exigé pour passer à *étape* » ; le compte « n sur m » de l'étape courante |
| `crm_card_checklist_set` | `update` | `card:card_id` ; `autres` : `card_checklist_item:item_id` | `PATCH card_checklist_items set checked` filtré sur l'affaire | le point relu ; zéro ligne rendue est un refus, jamais un succès |

**Ce que la tranche ne fait pas** (décision 747) : ni ajouter, ni renommer, ni retirer un point ; aucun outil pour les
modèles d'affaires. Ce sont des gestes d'écran.

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès ; refus par la matrice (case
décochée) ; refus par le CRM malgré la matrice ouverte (la lectrice qui coche : la RLS ne lui ouvre pas l'affaire en
écriture) ; un point d'une **autre** affaire refusé ; journal écrit ; et **E2E** : un point coché par le connecteur
paraît coché sur la fiche, avec le nom de la personne, et la ligne du fil.

### 9.2 tredecies Les étiquettes d'une affaire — `CRM-069` T3 (liste fixée par `docs/SPEC-etiquettes-digest.md` §4, validée le 2026-10-28, décisions 769 et 771)

**Famille `cards`, existante** : aucune migration, aucune ligne nouvelle. Les outils lisent et écrivent les tables que
la fiche et la vue liste lisent et écrivent (`labels`, `card_labels`), sous le jeton de la personne : la RLS décide, et le
déclencheur de la base pose l'espace, l'auteur et la ligne du fil.

| Outil | Action | Ancre | Ce qui change |
|---|---|---|---|
| `crm_card_get` | `read` | `card:card_id` | rend `labels` : nom, couleur et archivage de chaque étiquette de l'affaire, triées par nom |
| `crm_card_list` | `read` | inchangée | rend `labels` sur chaque ligne ; un argument facultatif `label` (un **nom**, sans tenir compte de la casse) borne la liste aux affaires qui portent cette étiquette, au serveur, avant la pagination |
| `crm_card_label_set` (nouveau) | `update` | `card:card_id` | `add` et `remove` : deux listes de **noms**, résolus dans le catalogue de l'espace de l'affaire (sans tenir compte de la casse). Un nom inconnu, ou archivé dans `add`, est refusé avant toute écriture, et le refus nomme les étiquettes possibles. Chaque nom devient un `POST` ou un `DELETE card_labels` ; poser une étiquette déjà posée, ou retirer une absente, ne change rien et le dit. Rend les étiquettes de l'affaire après le geste |

Les noms ne finissent pas par `_id` : ils sont jugés dans l'espace de l'affaire, comme l'étape d'arrivée de
`crm_card_move` (§9.2 ter). **Le catalogue n'a pas d'outil** (décision 769) : il reste un geste des Réglages.

**Preuves** (§13) : succès ; refus par la matrice (case décochée) ; refus par le CRM malgré la matrice ouverte (la
lectrice qui pose) ; un nom inconnu refusé sans écriture ; journal écrit ; et **E2E** : une étiquette posée par le
connecteur paraît sur la fiche, et le fil la nomme.

### 9.2 quattuordecies Les vues sauvegardées — `CRM-071` T3 (décision 775 ; `docs/SPEC-vues-import-export.md` §4)

*Écrit le 2026-10-30, avant le code.* **Famille `cards`, existante, action `read`** : aucune migration, aucune
ligne nouvelle. Les vues sont lues dans `saved_views`, sous le jeton de la personne : la RLS ne rend que ses vues
privées et les vues de l'espace sur les channels qu'elle lit. **Aucune écriture de vue** : enregistrer, modifier,
publier ou supprimer restent des gestes de l'écran.

| Outil | Action | Ancre | Ce qui change |
|---|---|---|---|
| `crm_view_list` (nouveau) | `read` | `channel:channel_id` | les vues du channel lisibles par la personne, par nom : `id`, `name`, `visibility` (`private` ou `workspace`), et leurs filtres **traduits en clair** — `sort`, `direction`, `step` (le nom de l'étape), `label` (le nom de l'étiquette), `search`, `include_snoozed` |
| `crm_card_list` | `read` | inchangée | un argument facultatif `view` (le **nom** de la vue, sans tenir compte de la casse, ou son identifiant) : ses filtres et son tri s'appliquent, son channel devient celui de la liste ; un argument de l'appel sur la même dimension l'emporte sur la vue. Une vue inconnue est refusée **avant toute lecture des affaires**, et le refus nomme les vues possibles |

Les filtres d'une vue s'appliquent **comme la vue liste les applique** : l'étape par son identifiant sur le rattachement,
l'étiquette par un plongement `!inner`, la recherche en plein texte sur `search_tsv` avec la configuration
`francais_sans_accent` (la même requête que l'écran), le tri sur la même colonne — titre et date de création de
l'affaire, montant et échéance du rattachement —, puis l'identifiant de l'affaire pour un ordre total. Une étape ou une
étiquette d'une vue qui n'existe plus est **ignorée**, comme l'écran l'ignore (lecture tolérante). Un `channel_id` passé
avec une vue d'un autre channel est refusé.

**Preuves** (§13) : `crm_view_list` rend la vue privée de la personne et celle de l'espace, jamais la vue privée d'un
autre ; `crm_card_list` avec `view` rend les affaires de la vue ; une vue inconnue est refusée sans lecture ; refus par la
matrice (case « Affaires ▸ Consulter » décochée : les outils ne sont pas visibles) ; journal écrit ; et **E2E** : la vue
choisie à l'écran et la même vue demandée au connecteur rendent les mêmes affaires.

*Précisé le 2026-11-04 (`CRM-112` T4.d.3, décisions 837 et 838)* : **une vue peut porter des filtres de champ**
(`common_fields`, `docs/SPEC-champs-communs.md` §8, précision T4.d). `crm_view_list` les rend sous `filters.fields` —
une entrée par champ actif, `{field, key, …condition}` dans la forme de la base ; un champ archivé ou inconnu est omis.
`crm_card_list(view=…)` les applique **comme la vue liste** : un plongement de `card_common_field_values` par filtre sous
l'affaire, borné à son champ et à sa condition (`!inner`, sauf une case « vide ») ; une forme qui ne convient pas au type
est ignorée. **Le jour d'une date et heure s'y lit en UTC** : le connecteur n'a pas de fuseau d'appareil. Même famille,
même action, aucune case nouvelle. **Preuves** : `mcp/tests/test_vues.py` (la traduction, type par type) ;
`mcp/tests/test_integration_vues.py` (une vue aux filtres de champ rend, par le connecteur, l'affaire que la base retient).
*`CRM-112` T4.c (décision 839)* : une personne et un contact s'appliquent comme un choix (`any_of`), un fichier par
`{"is": "filled" | "empty"}` ; `mcp/tests/test_vues.py` le prouve.

### 9.2 quindecies Les rattachements d'une affaire — `CRM-111` T9 (`docs/SPEC-rattachements.md` §11 ; décision 826)

*Écrit le 2026-11-03, avant le code.* Les deux questions de `CLAUDE.md` sont tranchées au §11 de la spécification : la
famille `cards`, ses quatre actions, **aucune famille ni case nouvelle**, **aucun outil de retrait** (geste
d'administrateur dans la webapp, décision 643). Un genre d'ancre s'ajoute : **`placement`**, résolu par
`card_placements.workspace_id`, libellé « rattachement ».

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_card_attach` | `create` | `card:card_id` ; `autres` : `channel:channel_id` | `attach_card(p_card, p_channel)` | le rattachement naît à l'étape initiale du workflow du channel ; un rattachement archivé au même channel est désarchivé tel quel ; refus traduits : `already_attached`, `channel_closed`, `step_not_initial` |
| `crm_card_placement_update` | `update` | `placement:placement_id` | `PATCH card_placements` (montant, probabilité, prochaine action et échéance, responsable) ; `card_field_values` en `upsert` sur `(placement_id, field_id)` pour les réponses du bloc | les mêmes champs, désignations et refus que la partie « rattachement » de `crm_card_update` ; seuls les champs donnés sont écrits |
| `crm_card_placement_archive` | `delete` | `placement:placement_id` | `PATCH card_placements set archived_at` — le geste du bloc « Rattachements » | `archived` vaut `true` par défaut ; `false` désarchive ; zéro ligne rendue est un refus |

**Les outils existants désignent un rattachement.**
- `crm_card_get` rend, en plus de la partie commune, la liste **`placements`** des rattachements que la personne lit —
  identifiant, track, channel, étape, responsable, montant, prochaine action, archivé, en sommeil —, dans l'ordre des
  tracks puis des channels. Ceux d'un channel qu'elle ne lit pas n'y sont pas, existence comprise (§4 de la
  spécification).
- `crm_card_list` (un channel) rend, pour chaque ligne, son **`placement_id`** : c'est le rattachement de l'affaire à ce
  channel.
- `crm_card_move`, `crm_card_move_to_channel`, `crm_card_snooze`, `crm_card_wake` reçoivent un argument facultatif
  **`placement_id`** (`autres` : `placement:placement_id`) ; absent, le plus ancien rattachement que la personne lit,
  comme aujourd'hui. Un rattachement d'une autre affaire est refusé comme introuvable.
- `crm_card_update` garde son contrat : le titre et la description, et les champs du **plus ancien** rattachement lisible ;
  pour un autre rattachement, `crm_card_placement_update`.

**Preuves** (§13) : pour chaque outil nouveau ou révisé, contre la vraie base et un vrai client MCP — succès, refus par la
matrice, refus par le CRM malgré la matrice ouverte (une lectrice qui rattache ; un rattachement d'une autre affaire),
journal écrit ; unitaires des traductions ; `scripts/verify-mcp.sh --rapide`.

### 9.2 sexdecies Les champs de l'affaire — `CRM-112` T9 (`docs/SPEC-champs-communs.md` §11 ; décisions 664, 837 et 846)

*Écrit le 2026-11-05, avant le code.* **Famille `cards`, aucune case nouvelle** (décisions 664 et 837) : lister, lire et
filtrer sont `read`, écrire une valeur est `update`. Le connecteur **ne définit pas** les champs : créer, modifier,
archiver ou exiger un champ reste un geste d'administrateur dans la webapp.

| Outil | Action | Ancre | Ce qu'il fait |
|---|---|---|---|
| `crm_common_field_list` | `read` | `workspace:workspace` | les champs de l'affaire de l'espace, dans l'ordre de `position` : `key`, `label`, `type`, `help`, `choices` (`key`, `label`) pour un choix, `currency` pour un montant, `listed`, `archived` ; les archivés seulement si `include_archived` |
| `crm_card_get` | `read` (inchangé) | `card:card_id` | gagne `common_fields` : chaque champ actif, valeur comprise ou `null`, puis les archivés qui portent une valeur — `field`, `key`, `type`, `value`, `value_label` pour un choix, `archived` ; la forme de la partie commune de la fiche (`docs/DESIGN_SYSTEM.md` §5.88) |
| `crm_card_update` | `update` (inchangé) | `card:card_id` | gagne `common_fields`, un objet `{<clé>: <valeur>}` ; `null` vide la valeur ; une mise à jour de la ligne, une insertion sinon, comme l'écran (`ecrireValeurCommune`) |
| `crm_card_list` | `read` (inchangé) | inchangée | gagne `common_fields`, un objet `{<clé>: <condition>}` dans la forme des vues (`docs/SPEC-champs-communs.md` §8, précision T4.d), combiné aux filtres de la vue `view` : pour une même clé, la condition donnée l'emporte |

**Refus et contrôles du connecteur**, nommés plutôt que fondus dans le refus uniforme :
- **une clé inconnue de l'espace** est refusée avant tout appel, en nommant les clés possibles ; pour le filtre, une clé
  archivée l'est aussi, et une condition dont la forme ne convient pas au type du champ est refusée en disant la forme
  attendue — là où une vue sauvegardée les ignore en silence, un appel du modèle doit apprendre son erreur ;
- **une valeur d'un champ archivé ne s'écrit pas** (`common_field_archived`) : la fiche la rend en lecture seule. C'est une
  aide du connecteur et non une règle de la base, qui l'accepterait ; elle tient la même promesse que l'écran ;
- **une valeur refusée par la base** (`invalid_field_value`, `app.validate_field_value`) remonte nommée, avec la clé ;
- **le droit d'écrire** est celui de l'affaire, tenu par les politiques de `card_common_field_values` : la lectrice est
  refusée par le CRM, rien n'est écrit.

**Les consignes au modèle** gagnent une ligne : les champs de l'affaire se lisent par `crm_common_field_list` et
`crm_card_get`, s'écrivent par `crm_card_update` (`common_fields`), et filtrent `crm_card_list`.

**Preuves** : pytest (déclarations, refus, la forme des filtres, l'écriture en mise à jour puis insertion) ; intégration
contre le vrai Keycloak et la vraie base, sur des champs posés par la clé de service et retirés à la fin : lister, lire,
écrire puis vider une valeur, filtrer, la lectrice refusée par le CRM. Manuel §33.5.

### 9.2 septendecies Classer un message — `CRM-137` (`docs/SPEC-mail-subsystem.md` §26 ; décisions 877, 891 et 893)

*Écrit le 2026-11-10, avant le code.* **Famille `mail`, aucune case nouvelle** (décision 877) : lister les affaires
candidates est `read`, classer est `update` — un message existant change d'appartenance. Aucun outil de
classement n'existait (décision 891).

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_mail_classification_candidates` | `read` | `message:message_id` | `classification_candidates` | Arguments : `message_id`, `known_sender` (booléen, **vrai par défaut**, comme la case de l'écran), `search` (facultatif), `limit` (1 à 100, défaut 50). Rend les affaires dans l'ordre de la base : `card_id`, `title`, `path`, `known_sender`. Quand `known_sender` est vrai et que rien ne revient, la réponse le dit en une phrase pour l'assistant — « l'expéditeur n'est le contact d'aucune affaire ; relancer avec `known_sender: false` » —, qui est l'action de l'état vide de l'écran. |
| `crm_mail_classify` | `update` | `message:message_id` (`autres` : `card:card_id`) | `classify_message` | Arguments : `message_id`, `card_id`. La base garde tout (droit d'écrire l'affaire, affaire rangée refusée, message illisible) ; ses refus sont rendus traduits, jamais le message brut. Pas d'`destructiveHint` : le geste se défait dans l'interface (« Retirer de l'affaire », §16.5.5). |

**Pas d'outil pour retirer un message de son affaire** : la décision 891 ne l'a pas demandé, et le geste reste dans
l'interface. **Les deux outils s'inscrivent au catalogue** de la famille, et la ligne « Messagerie » de l'onglet
« Connecteur MCP » garde sa phrase de portée, complétée : « … ; classer un message dans une affaire ».

### 9.2 duodevicies « Seulement moi » sur le fil d'une affaire — `CRM-139` (`docs/SPEC-mail-subsystem.md` §27 ; décisions 879 et 902)

*Écrit le 2026-11-10, avant le code.* **Famille `mail`, aucune case nouvelle** (décision 879). Aucun outil ne liste
l'inbox : celui qui liste des messages est `crm_card_mail_list` (§9.2 *decies*). Il reçoit l'argument.

| Outil | Changement | Remarques |
|---|---|---|
| `crm_card_mail_list` | Argument `only_me`, booléen, **faux par défaut** | Vrai, il ne rend que les messages qui concernent la personne représentée, par la colonne calculée `concerns_me` (§27.2). Le défaut est faux, contrairement à l'inbox : l'outil rend le fil d'une **affaire**, et la fiche d'une affaire montre son fil entier (§27.1). Un appel existant garde donc sa réponse. Quand `only_me` est vrai et que la personne n'a aucune identité personnelle, la réponse est vide et le dit en une phrase pour l'assistant : « aucune adresse d'expédition personnelle ; relancer sans `only_me` ». |

**La ligne « Messagerie » de l'onglet « Connecteur MCP » ne change pas** : aucun outil n'est ajouté.

*Révisé le 2026-11-20 par `CRM-160` (décisions 959 et 960).* `only_me` suit la règle élargie de `concerns_me` sans
changement de code (`docs/SPEC-mail-subsystem.md` §27.7). Une réponse reçue dans un fil où la personne a écrit, ou dans
une affaire dont elle est responsable d'un rattachement actif, est rendue. La **description** de l'outil le dit. La famille
reste `mail`, l'action `read`, et aucune case n'est ajoutée.

### 9.2 undevicies L'outbox — `CRM-144` (`docs/SPEC-mail-subsystem.md` §28 ; décisions 898 et 906)

*Écrit le 2026-11-10, avant le code.* **Famille `mail`, cases existantes** (décision 898) : lire en `read`,
annuler et réessayer en `update`. **Un genre d'ancre nouveau, `outbox`** : `mail_outbox`, qui porte son `workspace_id`.

| Outil | Action | Ancre | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_mail_outbox_list` | `read` | `workspace` ; `autres` : `card:card_id`, facultative | `mail_outbox` sous la RLS | `box` : `queued` (avec `sending`), `sent` ou `failed` ; `card_id` facultatif ; paginé (`limit` 25, borné à 100, `offset`). Par envoi : `id`, `status`, `card_id`, `card_title`, `to`, `cc`, `subject`, `from_address`, `created_by` (nom), `next_attempt_at`, `sent_at`, `attempts`, `error` (le code et sa phrase), `cancellable`, `retryable` (les colonnes calculées de §28.6). Jamais le corps, jamais les pièces. Le récapitulatif quotidien n'y est pas (§28.1) |
| `crm_mail_outbox_cancel` | `update` (`destructiveHint`) | `outbox:outbox_id` | `public.cancel_outbound_email` | refus nommés de §28.3 : l'assistant dit à la personne pourquoi, `outbox_uncertain` avec la phrase de la décision 906 |
| `crm_mail_outbox_retry` | `update` | `outbox:outbox_id` | `public.retry_outbound_email` | refus nommés de §28.4 ; rend l'état `queued` et l'heure prévue |

**Annuler est irréversible** : `destructiveHint` l'annonce, pour que l'assistant demande confirmation avant l'appel.
**Réessayer envoie un message** : l'assistant le dit avant d'appeler l'outil, comme il le dit avant de préparer un email ;
il n'envoie pas un mail nouveau, il remet en file un échec existant, sous les gardes de la base.

**La ligne « Messagerie » de l'onglet « Connecteur MCP »** gagne la mention de l'outbox : « Lecture des fils et de l'outbox ;
préparer un email compte comme « ajouter », annuler et réessayer un envoi comme « modifier », l'envoi se fait toujours dans
le CRM ».

### 9.2 vicies Le prévisionnel et le réel d'une organisation — `CRM-146` (`docs/SPEC-recettes.md` §12 ; décisions 900, 903 et 908)

*Écrit le 2026-11-10, avant le code.* **Famille `revenues`, action `read`, aucune case nouvelle** (décision 900).
L'ancre `organisation`, qui existe (§9.2 *sexies*), situe l'espace.

| Outil | Action | Ancre | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_organization_revenues` | `read` | `organisation:organization_id` | `public.organization_revenue_totals(p_organization_id)` | Rend `organization_id` et `by_currency` : par devise, `currency`, `estimated_total`, `actual_total` (nul si aucun réel n'est connu), `progress` (le réel sur le prévu, nul quand le prévu est nul ou négatif ; peut dépasser 1), `cards`, `shared_cards`, `revenue_lines`, `lines_without_actual`. Une organisation sans recette rend `by_currency` vide. Une note le dit au modèle : une affaire compte pour chaque organisation dont un contact y est rattaché, et les devises ne s'additionnent pas. Une organisation illisible reçoit le refus uniforme (§6.2) |

**Aucune case `aussi`** [choix de rédaction, décision 908] : l'outil ne rend aucune donnée de l'organisation, son nom
compris — seulement des sommes de recettes, que la famille `revenues` garde. **La ligne « Recettes » de l'onglet
« Connecteur MCP »** voit sa phrase de portée complétée : « … ; prévisionnel et réel d'une organisation ».

### 9.2 unvicies Archiver ou désarchiver un channel — `CRM-134` (`docs/SPEC-channels.md` §11 ; décisions 871 et 919)

*Écrit le 2026-11-11, avant le code.* **Famille `structure`, aucune case nouvelle** (décision 871). L'action est
`delete`, comme pour `crm_goal_board_archive` et `crm_card_placement_archive` : c'est le « supprimer (corbeille ou
archive) » du §6.1, jamais une purge, et le même outil défait le geste. **Avec `destructiveHint`**, comme ses deux
précédents. *Révisé à l'écriture du code (T2)* : la première rédaction disait « sans », ce que le §9.1 et le moteur
de politique refusent (« une suppression porte `destructiveHint` ») ; l'assistant demande donc confirmation avant de
retirer un channel des onglets, et c'est le comportement voulu pour un geste qui touche tout l'espace.

| Outil | Action | Ancre | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_channel_archive` | `delete` | `channel:channel_id` | `PATCH channels set archived_at`, l'écriture de Réglages et de la vue (`archiverChannel`) | `archived` vaut `true` par défaut ; `false` désarchive. Rend `channel_id`, `name` et `archived`. Un channel déjà dans l'état demandé n'est pas réécrit, et l'outil le dit. Zéro ligne rendue est un refus du CRM : archiver un channel est réservé aux administrateurs de l'espace (`docs/SPEC-channels.md` §6.1), et l'outil le dit en ces termes. Un channel illisible reçoit le refus uniforme (§6.2) |

**`crm_channel_list` et `crm_channel_get`** rendent déjà `archived` : rien ne change pour eux.

**Preuves** (§13) : la déclaration (famille, action, ancre, `destructiveHint`) ; contre la vraie base et un vrai
client MCP, l'administratrice archive puis désarchive un channel, et la base le constate ; le refus par la matrice ; le
refus du CRM pour un business developer dont la matrice est ouverte, la ligne relue inchangée ; le journal écrit.

### 9.2 duovicies Les pastilles d'un mail — `CRM-141` (`docs/SPEC-mail-subsystem.md` §31 ; décisions 883, 923, 924 et 926)

*Écrit le 2026-11-11, avant le code.* **Famille `mail`, aucune case nouvelle** (décisions 923 et 924). **L'assistant
connecté juge lui-même** : il lit le mail et les pastilles de l'espace, puis pose ou retire ; **aucun outil ne transmet
une demande au LLM du CRM**, ni ne demande une réévaluation.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_mail_label_list` | `read` | `workspace:workspace` | `mail_labels` | les pastilles de l'espace : identifiant, nom, couleur, **descriptif** — ce que le LLM du CRM lit pour décider, et que l'assistant lit pour la même raison —, `archived` ; les archivées en dernier |
| `crm_mail_get` *(révisé)* | `read` | `message:message_id` | `mail_messages`, `mail_message_labels`, `mail_label_evaluations` | rend en plus `labels` — les pastilles **posées**, chacune avec `label_id`, `name`, `source` (`llm` ou `manual`) et `archived` — et `labels_state` (`pending`, `done`, `failed`, ou nul pour un mail envoyé) |
| `crm_mail_label_set` | `update` | `message:message_id` ; `autres` : `mail_label:label_id` | `public.set_message_label` | `applied` vaut `true` par défaut ; `false` retire. **Un choix manuel** (décision 924) : la réévaluation par le LLM du CRM ne le défait jamais. Refus traduits : `forbidden` (« réservé à qui édite l'espace : administrateurs et business developers »), `label_archived`, `label_not_found`, `message_not_found` (le refus uniforme) |

**Un genre d'ancre nouveau** : `mail_label` (`mail_labels`, qui porte son espace) ; le moteur exige que tout identifiant
soit une ancre (§6.2).

**La ligne « Messagerie » de l'onglet « Connecteur MCP » garde sa phrase de portée** : la grille n'a plus que 7 px de
marge dans la fenêtre du manuel (`CRM-146`, révision `8ada0ab9`), et une ligne de plus la ferait déborder. Le manuel §33
dit ce que la famille couvre.

**Preuves** (§13) : la déclaration de chaque outil ; contre la vraie base et un vrai client MCP, lire les pastilles,
poser et retirer (la base constate la ligne `manual`), une réévaluation qui ne défait pas la pose de l'assistant, le
refus par la matrice, le refus du CRM pour la lectrice malgré la case ouverte, le journal écrit.

*Révisé par `CRM-155` (2026-11-18, avant le code ; décisions 943 et 948 ; `docs/SPEC-mail-subsystem.md` §31.12)* —
**famille `mail`, action `read`, aucune case nouvelle** :
- `crm_card_mail_list` gagne l'argument facultatif **`labels`**, une liste d'identifiants de pastille : il ne rend que
  les messages qui portent **au moins une** de ces pastilles, **posée** (OU, la règle de l'inbox). Ce n'est pas une
  ancre — le précédent de `tracks` au §9.2 *tervicies* : un identifiant d'un autre espace ou illisible ne retient rien,
  et rien n'est divulgué. Un identifiant mal formé est un refus d'argument (`RefusArgument`, §9.3), sans appel ; les
  identifiants sont dédoublonnés, cinquante au plus. Une liste vide vaut l'absence de filtre ;
- **chaque message rendu porte `labels`**, ses pastilles posées, sous la forme de `crm_mail_get` (`label_id`, `name`,
  `source`, `archived`) — l'assistant voit pourquoi un message est retenu sans relire chaque mail (décision 948).

*Précisé au code (T2, 2026-11-18)* : l'embarquement qui filtre porte l'alias `filtre_pastille` (`!inner`, `label_id in`,
`applied is true`), celui des pastilles rendues l'alias `pastilles` — la même séparation que l'inbox, pour ne pas amputer
les pastilles rendues. Les fonctions vivent dans `mcp/crm_mcp/outils/messagerie_pastilles.py` (`pastilles_du_filtre`,
`EMBARQUEMENT_PASTILLES`, `EMBARQUEMENT_FILTRE`). Un refus d'argument est journalisé `crm_denied`.

*Écrit au code de T5 (2026-11-11)* : le module `mcp/crm_mcp/outils/messagerie_pastilles.py`. `crm_mail_label_set` rend,
après la pose ou le retrait, les pastilles que le message porte alors (la forme de `labels` de `crm_mail_get`). `labels`
ne nomme que les pastilles **posées** : une ligne retirée à la main n'y figure pas. Un refus `message_not_found` est le
refus uniforme (« Introuvable ou hors de votre périmètre »). La preuve d'intégration joue la réévaluation comme la passe :
la prise (`claimed_at`), puis `record_label_evaluation` sous la clé de service.

### 9.3 Réponses

- **Forme.** Un JSON structuré, avec les identifiants **et** les libellés utiles : nom du track,
  étape, slug de l'espace. Les listes sont paginées (`limit` borné à 100, `offset`).
- **Garde de taille.** Une réponse de plus de `CRM_MCP_TAILLE_MAX_REPONSE` caractères (défaut
  `200000`) est remplacée par une erreur qui donne sa taille et propose de paginer ou de filtrer.
- **Traduction des refus du CRM.** Les refus nommés de la base (`transition_not_allowed`,
  `comment_required`, `channel ferme`, plafond de temps…) sont traduits en un message pour le modèle
  : le code et une phrase, jamais une pile ni un détail d'infrastructure. Un refus RLS (`42501`, ou
  une ligne absente) devient le refus uniforme (§6.2).
- **Un refus fait par le connecteur** (`CRM-150`, décision 933). Quand un outil refuse lui-même une demande qu'il ne peut
  pas résoudre — un nom inconnu ou ambigu (étape, membre, étiquette, pastille…), une clé de champ inconnue, une date ou une
  valeur mal formée, un argument manquant que l'outil exige —, il lève un **refus d'argument**, qui dit ce qui manque et,
  quand il le peut, les valeurs possibles. **Il est journalisé `crm_denied`** (« Refusé par le CRM »), comme un refus de la
  base. **`erreur` ne garde que les pannes** : le CRM qui répond `5xx` ou ne répond pas, une exception de l'outil. Une
  seule classe dans le code (`RefusArgument`, `crm_mcp/politique.py`), employée par tous les outils ; la contrainte de
  `mcp_calls.issue` (§7.1) est inchangée.

## 10. Configuration

| Variable | Rôle | Format | Obligatoire | Exemple non sensible |
|---|---|---|---|---|
| `CRM_MCP_HOTE` | **variable d'exploitation** : l'hôte public du connecteur. Posée, elle active le profil `mcp` en production et l'aiguillage de Caddy ; vide, le connecteur est éteint (§2.1, §2.2) | nom d'hôte, sans schéma ni port | non, défaut : vide (connecteur éteint) ; sans objet en développement | `crm.mcp.lelabs.tech` |
| `CRM_MCP_ORIGINE_PUBLIQUE` | origine publique, lue par le **service** ; **jamais posée à la main** : Compose la dérive — `https://${CRM_MCP_HOTE}` en production, `http://localhost:${MCP_DEV_PORT}` en développement | URL sans barre finale | oui, pour le service | `https://crm.mcp.lelabs.tech` |
| `CRM_INITIAL_SUPERADMINS` | adresses amorcées superadministratrices tant qu'aucune n'existe (`docs/SPEC-plateforme.md` §3) ; lue aussi par l'échangeur | adresses séparées par des virgules | non, défaut : aucune | `responsable@exemple.test` |
| `CRM_MCP_REDIRECTIONS_CLIENTS` | adresses de retour acceptées des clients MCP (`*` : port ou segment quelconque) | liste | non, défaut : boucle locale, Claude, ChatGPT | `http://localhost:*,https://claude.ai/api/mcp/auth_callback` |
| `CRM_MCP_TAILLE_MAX_REPONSE` | taille maximale d'une réponse d'outil, en caractères | entier | non, défaut `200000` | `200000` |
| `CRM_MCP_DEBIT_OAUTH_MINUTE` | requêtes par minute et par adresse sur les points OAuth | entier | non, défaut `60` ; relevée seulement en développement | `60` |
| `CRM_MCP_ENREGISTREMENTS_HEURE` | enregistrements de clients par adresse et par heure | entier | non, défaut `20` | `20` |
| `CRM_MCP_JOURNAL_NIVEAU` | niveau des journaux | `debug`, `info`, `warning` | non, défaut `info` | `info` |
| `SITE_URL` | **réutilisée** : l'origine de la webapp, vers laquelle mènent le lien de l'accueil et les redirections `/plateforme` et `/admin` (§2.2, T6) ; le service refuse de démarrer sans elle, en la nommant | URL sans barre finale | oui, comme pour la webapp | `https://crm.lelabs.tech` |
| `MCP_DEV_PORT` | port publié du connecteur en développement | entier | développement seulement, défaut `18490` | `18490` |

**En développement**, l'overlay relève `CRM_MCP_DEBIT_OAUTH_MINUTE` et `CRM_MCP_ENREGISTREMENTS_HEURE` à `1000` : toute
une campagne de preuves vient d'une seule adresse (même choix qu'Evoliz). L'état du mandataire vit dans le volume
`mcp-etat` monté sur `/var/lib/crm-mcp`.

**Ce que le service reçoit de Compose** : `SUPABASE_URL=http://kong:8000`, `SUPABASE_ANON_KEY=${ANON_KEY}`,
`SUPABASE_SERVICE_ROLE_KEY=${SERVICE_ROLE_KEY}`, `JWT_SECRET`, `SSO_OIDC_ISSUER`, `SSO_OIDC_CLIENT_ID`,
`OIDC_CLIENT_SECRET`, `CRM_INITIAL_SUPERADMINS`, `SITE_URL` (depuis T6) et les variables `CRM_MCP_*`. `scripts/verify-spark.sh` mesure que
`JWT_SECRET` et `SERVICE_ROLE_KEY` n'atteignent `mcp` que lorsque son profil est actif.

**Variables réutilisées, sans changement de nom :** `JWT_SECRET`, `ANON_KEY`, `SERVICE_ROLE_KEY`,
`OIDC_CLIENT_SECRET`, `SSO_OIDC_ISSUER`, `SSO_OIDC_CLIENT_ID` et, depuis T6, `SITE_URL`.

**Documentation de chaque variable :** `.env.example`, `docs/DAT.md`, `scripts/lib/env.sh` (contrat
du profil), `scripts/spark/proposer.sh`, `docs/PROD_MIGRATIONS.md` et le README, dans le même
commit que le code qui la lit.

## 11. Observabilité

- **Journaux.** Des journaux JSON sur la sortie standard, une ligne par événement, jamais à `debug`
  pour FastMCP, qui y écrirait les arguments. On n'y trouve jamais de jeton, de code, d'adresse ni
  d'argument d'outil.
- **Audit.** Une ligne par appel, à la sortie standard **et** à `mcp_calls` (§7.1).
- **Les erreurs de protocole** — `CRM-164`, *écrit le 2026-11-24, avant le code*. Une enveloppe ASGI
  (`crm_mcp/journal_protocole.py`) entoure **toute** l'application, garde d'entrée comprise. Elle écrit une ligne pour chaque
  réponse en erreur sur `/mcp` et sur les points OAuth (§3.5) :
  - **`protocole_erreur`**, au niveau `warning` : un statut HTTP de 400 ou plus, ou une réponse JSON-RPC qui porte une
    `error`, dans un corps JSON ou dans un événement SSE. C'est le cas d'un `-32603` rendu à un client, d'une session
    inconnue ou d'un corps refusé. Un `401` sans jeton, la première étape normale d'une connexion (§3.1), est écrit au
    niveau `info` ;
  - **`protocole_exception`**, au niveau `error` : une exception qui remonte jusqu'à l'enveloppe, puis relevée à
    l'identique.
  - **Les champs** de ces lignes : `chemin` (`/mcp` ou le point OAuth), `methode_http`, `statut`, `methode` (la méthode
    JSON-RPC demandée), `outil` (le nom de l'outil d'un `tools/call`), `code` (le code JSON-RPC), `erreur_oauth` (le
    champ `error` d'une réponse OAuth, par exemple `invalid_grant`), `duree_ms`, `octets` (la taille du corps rendu) et,
    pour une exception, `type` (le nom de sa classe).
  - **Jamais** le message d'erreur, un argument, un résultat, un jeton, un code, une adresse ni un en-tête : un message peut
    citer une valeur saisie. Le corps n'est lu que pour en tirer ces champs, jusqu'à 1 Mio. Au-delà, il n'est que compté.
- **`GET /sante`** rend `200` tant que le processus répond.
- **`GET /pret`** rend `200` si la découverte OIDC répond et si `rest` répond à travers Kong ; sinon
  `503`, avec le contrôle en défaut nommé.

## 12. Données de développement

- **Keycloak.** Le realm de développement (`keycloak/realm-lelabs.json`) reçoit, pour le client
  `${SSO_OIDC_CLIENT_ID}` :
  - le `redirectUri` `${SSO_DEV_MCP_REDIRECT_URI}`, que l'overlay pose à
    `http://localhost:${MCP_DEV_PORT}/auth/callback` (substitué à l'import, comme celui de la webapp) ;
  - ses portées **déclarées** au lieu d'être héritées : les six portées par défaut que le realm lui attribuait déjà
    (`web-origins`, `acr`, `roles`, `profile`, `basic`, `email` — relevées par l'API d'administration le 2026-10-20) et
    `offline_access` **seule** en portée facultative. Le client l'avait déjà par défaut du realm, avec quatre autres
    sans usage (`address`, `phone`, `organization`, `microprofile-jwt`) : la déclarer rend la connexion longue
    indépendante d'un défaut implicite.
  - Le hors-ligne n'exige rien de plus en développement : le rôle `offline_access` vient de `default-roles-lelabs`.
    En production, c'est `HORS_LIGNE=oui` de la déclaration du client (§3.2).
- **Ce que le seed démontre** (`docs/SPEC-seed.md`, paragraphe écrit avec `CRM-103`), par les vrais
  chemins :
  - les comptes sont inscrits par une **vraie connexion OAuth** d'un client MCP de test
    (`e2e/mcp/client.ts`, repris d'`e2e/mcp.ts` d'Evoliz) ;
  - la matrice est posée par l'écran d'administration (ou par `mcp_set_grants` sous le jeton de
    Sabine), et des créations sont faites par le connecteur ;
  - cela couvre un compte en attente, un compte avec droits de lecture sur un espace, un compte avec
    écriture sur `cards`, un refus de la matrice et un refus du CRM au journal.
  - **Précisé le 2026-10-23, avec `CRM-103` T3** (`docs/SPEC-seed.md` §22). Le seed couvre le compte en attente
    (Farida), la lecture (Camille, `revenues:read`, à qui le rapport de rentabilité reste invisible) et le refus du
    CRM (le rapport, pour Driss). **Pas de refus de la matrice** : avec un seul espace, un outil fermé est invisible et
    ne s'appelle pas ; ce refus est prouvé par `mcp/tests/test_politique.py`, à deux espaces simulés. L'écriture sur `cards` et
    les créations par le connecteur attendent les outils `cards` de `CRM-104` T2. Le parcours OAuth du seed est celui
    des preuves d'intégration, `mcp/tests/parcours_oauth.py`.

## 13. Preuves

| Unité | Preuves |
|---|---|
| `CRM-102` T3 | **Intégration** (`mcp/tests/test_integration_oauth.py`, marque `integration`), jouée par `scripts/verify-mcp.sh` dans l'image `dev` **sur le réseau Compose**, contre le vrai Keycloak, la vraie base et le vrai service `mcp` ; seule l'origine publique `localhost:${MCP_DEV_PORT}` est réécrite vers `mcp:8080`, `sso.localhost` étant le même dedans et dehors : `401` et métadonnées (`resource`, `issuer` = l'origine) ; parcours complet de `plateforme@` (superadministratrice en base) et d'`exploitante@` (`admin` LeLabs), jusqu'à `crm_workspace_list` — vide pour la première (RLS, D7), l'espace seedé pour la seconde — et la ligne au `mcp_calls` ; « Droits en attente » pour `admin@` (vérifié, sans droit) ; « Compte en attente de vérification » pour `attendu@` (sans `verified`) et `adresse-non-verifiee@` ; aucun code émis sur un refus ; `offline_access` demandé **si et seulement si** la case est cochée, et le renouvellement qui survit à la fin de la session du SSO **seulement** dans ce cas ; jeton forgé, et vrai jeton du realm émis pour un autre client (`crm-audience-etrangere`), refusés ; adresse de retour hors liste refusée ; `/pret` à `200`. **E2E** : un vrai client MCP, connecté **dans le navigateur**, case cochée. **Assemblage** : `scripts/verify-spark.sh` résout la cellule profil éteint et allumé — limites mémoire, secrets de `mcp` présents seulement allumé, Caddy sans secret, révision des routes. `scripts/verify-mcp.sh` rejoue le tout, avec des dégradations réelles |
| `CRM-102` | **pytest unitaires** : jeton interne (revendications, échéance bornée, `lelabs_admin`), garde, réglages, déclaration des outils. **Intégration** contre le vrai Keycloak et la vraie base : parcours OAuth complet en requêtes directes ; refus sans `verified` et sans adresse vérifiée ; « Droits en attente » ; `offline_access` demandé **seulement** case cochée ; jeton forgé, d'un autre client ou HS256 refusé ; amorçage par la première connexion ; `crm_workspace_list` sous la RLS. **pgTAP** `0085_connecteur_mcp.test.sql` : fermeture, privilèges, `mcp_is_allowed` (superadministrateur, porteur de `lelabs_admin`, matrice, famille invalide en `22023`), cascade d'un espace supprimé, mutations. **E2E** : un vrai client MCP connecté dans le navigateur, case cochée. `scripts/verify-mcp.sh` |
| `CRM-102` T6 | **pytest unitaires** : `SITE_URL` obligatoire et nommée quand elle manque ; l'accueil porte le lien vers `${SITE_URL}/plateforme`, échappé ; `/plateforme` et `/admin` en `302` vers cette adresse, sans chaîne de requête, et `/plateforme/autre` non redirigé. **Intégration** contre la vraie pile : le service en route rend ce `302`. **E2E** : depuis l'accueil, le lien mène à l'écran Plateforme de la webapp, à la souris et au clavier ; captures de l'accueil renouvelées aux quatre paliers, observées. **Assemblage** : `scripts/verify-spark.sh` mesure que `SITE_URL` atteint `mcp` allumé |
| `CRM-102` T5 | **Contrôles de production** portés dans `scripts/spark/verifier.sh` par `scripts/lib/connecteur-mcp.sh` (`docs/SPEC-deploiement-spark.md` §7, point 7 ; décision 683). **Harnais** `scripts/verify-controles-connecteur.sh` : les quatre contrôles publics contre le vrai service de développement ; contre-épreuves — origine et `SITE_URL` fausses, serveur qui rend `200` à tout, port fermé ; cellule simulée devant un vrai Caddy de la cellule, webapp montée pour que l'hôte non aiguillé reçoive `200` comme en production |
| `CRM-164` | **pytest unitaires** : un second renouvellement avec le même jeton, dans la fenêtre, rend la même paire, sans appel au SSO ; deux renouvellements simultanés n'en font qu'un ; hors de la fenêtre, un autre client, un jeton rendu révoqué ou renouvelé : `invalid_grant` ; la mémoire bornée. Pour l'enveloppe : un `-32603` dans un corps JSON et dans un événement SSE, un `404` de session inconnue, un `invalid_grant` de `/token`, une exception non rattrapée — chacun journalisé avec ses champs et sans le message ; une réponse sans erreur n'écrit rien. **Intégration** contre le vrai Keycloak (`test_integration_oauth.py`) : deux renouvellements rapprochés avec le même jeton — **rouge avant** (le second rend `invalid_grant`), même paire après ; la fenêtre dépassée refuse encore, et la session continue par la paire rendue. *Précisé au code* : la preuve tourne dans un conteneur jetable, qui ne lit pas le journal du service. Les lignes `renouvellement_rejoue` et `protocole_erreur` (`/token`, `invalid_grant`) sont donc constatées par `docker logs` à chaque passage, et le rejeu accepté n'y laisse plus le faux « Rejecting with invalid_grant » de FastMCP : la fenêtre est consultée avant lui |
| `CRM-103` | **pgTAP** et **API** : chaque RPC refusée à l'anonyme, à la lectrice et à l'administrateur d'espace. **E2E UI** : matrice posée à la souris et au clavier, avertissement « pas membre », effet constaté par un appel MCP réel ; captures aux quatre paliers, observées ; manuel (chapitre 11) |
| `CRM-108` T4 | Pour **chaque** outil de la famille `revenues`, contre la vraie base : succès ; **refus par la matrice** (case `revenues` décochée ; pour le rapport, case `budgets:consulter` ou `time:read` décochée) ; **refus par le CRM** malgré la matrice ouverte (la lectrice qui ajoute une ligne, le business developer qui demande le rapport en `42501`) ; journal écrit. Déclarations des genres `revenue` et `revenue_actual` vérifiées au démarrage. La marge Python prouvée sur les mêmes cas que `webapp/src/lib/rentabilite.ts`. **E2E** : une ligne ajoutée par le connecteur paraît dans le bloc « Recettes » de la fiche |
| `CRM-104` | Par tranche et pour **chaque** outil, contre la vraie base et un vrai client MCP : succès ; **refus par la matrice** (case décochée) ; **refus par le CRM** malgré la matrice ouverte (lectrice, objet d'un autre espace) ; journal écrit. **E2E** : l'effet est constaté dans la webapp (une affaire créée par le connecteur apparaît au board, et sa timeline nomme la personne) |

## 14. Compromis connus

- **`JWT_SECRET` partagé avec un second processus** (§5).
- **La fenêtre de renouvellement** (§3.3 bis) accepte pendant 30 s un jeton remplacé. Un jeton de renouvellement volé et
  rejoué dans ces 30 s rendrait la paire du titulaire, au lieu d'être refusé. Le risque est borné : la fenêtre ne
  sert que le même client, elle n'émet rien, et elle se ferme dès que la paire rendue n'est plus vivante. L'arbitrage du
  responsable (décision 978) le préfère aux sessions coupées.
- **La fenêtre vit en mémoire** : elle suppose le processus unique du §2.1. Un service mis à l'échelle sur plusieurs
  processus la perdrait d'un processus à l'autre.
- **La matrice est appliquée par le service**, non par la RLS. Un défaut de déclaration d'un outil
  ouvrirait l'outil sans la matrice, **jamais** sans la RLS. La vérification de démarrage et le
  test de complétude le bornent.
- **Un changement de droits atteint le modèle à sa prochaine connexion** pour la liste des outils.
  L'appel, lui, est revérifié tout de suite.
- **Le code repris d'Evoliz est une copie** : un correctif de sécurité du mandataire se reporte à la
  main dans les deux dépôts. La provenance tracée en tête de chaque fichier le rend repérable.
- **Le mandataire s'appuie sur des points internes de FastMCP** (contrôle du rôle au retour et à
  l'échange). La version est épinglée, et les tests sont rejoués à chaque montée.
- **Les définitions d'outils ont un coût.** Le catalogue complet pèse sur le contexte des clients qui
  chargent toutes les définitions ; la visibilité par matrice le réduit pour un compte restreint.
- **Le connecteur n'a pas d'environnement de staging** : la Forge ne fournit qu'une cellule.

## 15. Production — actions humaines

Elles sont tenues dans `docs/PROD_MIGRATIONS.md` §3, et aucune n'est exécutée sans instruction.

1. **Un administrateur du realm LeLabs** renvoie la déclaration complète de `lelabs-crm-serveur` (§3.2), avec le
   `REDIRECT` du connecteur et `HORS_LIGNE=oui` (§3.2).
2. **Le propriétaire du Spark :**
   - pose le DNS et la route `crm.mcp.lelabs.tech 8080 tls` (§2.2) ;
   - pose les variables `CRM_MCP_HOTE` (qui allume le connecteur) et `CRM_INITIAL_SUPERADMINS` ;
   - applique la migration `0090`, instantané d'abord.
3. **Le responsable fait le constat** : il ajoute le connecteur dans Claude ou ChatGPT, se connecte
   avec « Stay signed in », pose une matrice et voit un appel au journal.

## 16. Actualisation — à reprendre quand la boucle du backlog atteint `CRM-104`

*Consigne du responsable, 2026-10-23.* Cette spécification décrit le CRM tel qu'il était le 2026-10-20. Le produit
continue d'évoluer pendant que le connecteur se construit. Quand la boucle de développement du backlog arrive à
`CRM-104`, **avant d'écrire le catalogue d'une tranche** :

1. **Faire l'inventaire des fonctionnalités livrées depuis le 2026-10-20**, d'après `CHANGELOG.md` et `docs/BACKLOG.md`.
   Exemples connus à cette date : les capacités lues par l'interface (`CRM-093`), la description des tracks, des channels
   et des affaires (`CRM-105`), les réels multiples d'une ligne de coût (`CRM-099`), la saisie de temps (`CRM-098`).
2. **Actualiser cette spécification en conséquence** :
   - le catalogue des outils (§9.2), pour que le connecteur couvre toutes ces fonctionnalités ;
   - la portée de chaque famille (§6.1, et sa phrase dans l'onglet « Connecteur MCP ») ;
   - les consignes données au modèle (§2, `INSTRUCTIONS`).
3. **Une fonctionnalité qui n'entre dans aucune famille** se consigne comme une décision du responsable, et n'est pas
   rangée implicitement. Une famille nouvelle demande une migration, puisque la liste est fermée en base (§6.1, §7.1).

Cette actualisation est committée comme documentation avant le code de la tranche, comme toute spécification (`CLAUDE.md`
§5).

**Première application, `CRM-108` (2026-10-23).** La question a été posée pour les recettes et la rentabilité : oui,
dans une **famille nouvelle**, `revenues`, sur décision du responsable (décision 632, arbitrages 5 et 6) — la migration
`0095` l'ajoute à la liste fermée, et les outils sont livrés par `CRM-108` T4.

**Inventaire du 2026-10-23, pour `CRM-104`** (décisions 652 et 653). Les fonctionnalités livrées depuis le 2026-10-20,
d'après `CHANGELOG.md` et `docs/BACKLOG.md` :

| Unité | Fonctionnalité | Dans le connecteur |
|---|---|---|
| `CRM-067` | activités réalisées d'une affaire | **oui**, `cards` — `crm_card_activity_list` (T2.a), `crm_card_activity_add`, `crm_card_activity_update` (T2.b) ; aucun retrait (décisions 648, 653) |
| `CRM-093` | capacités lues par l'interface | **oui**, en lecture : `crm_card_get` rend `can_write` ; `structure` rendra celles des channels (T1) |
| `CRM-105` | description d'un track, d'un channel, d'une affaire | **oui** : lue par `crm_card_get` (T2.a), écrite par `crm_card_update` (T2.b) ; tracks et channels avec `structure` (T1) |
| `CRM-066` | surcharge de probabilité d'une affaire | **oui** : lue par `crm_card_get`, écrite par `crm_card_update` (T2.b) |
| `CRM-061` | « Ma journée » | **oui** : `crm_card_mine` (T2.a) |
| `CRM-095` | créer une affaire depuis le board | **oui** : `crm_card_create` (T2.b), par `create_card` |
| `CRM-099` | plusieurs réels par ligne de coût | **oui**, `budgets` (T4) |
| `CRM-098`, `CRM-106` | saisie de temps, bande de la semaine | **oui**, `time` (T5) ; la bande est une forme d'écran |
| `CRM-107` | calculateur du coût par quart | **non** : une aide de saisie d'écran, sans donnée |
| `CRM-108` | recettes et rentabilité | **oui**, `revenues` — livrée (`CRM-108` T4) |
| `CRM-070` | membres et droits fins | **non** (décision 653) |
| `CRM-097` | suggestions de l'assistant IA | **non** (décision 653) |
| `CRM-109` | refus d'admission | **non** (décision 640) |
| `CRM-101`, `CRM-103` | plateforme, administration du connecteur | **non** : écrans du superadministrateur |
| `CRM-110` | fil d'Ariane | **non** : une forme d'écran |

Les consignes au modèle (`INSTRUCTIONS`, §2) gagnent une ligne avec T2.a : « Affaires (cards) : start with
crm_card_list or crm_card_mine; crm_card_get gives the header, contacts and form answers; crm_card_timeline the history. »

**Règle permanente, 2026-10-23.** Pour ne plus rattraper l'écart après coup, `CLAUDE.md` (« Spécificités du projet »)
impose désormais de demander au responsable, **avant de spécifier toute fonctionnalité**, si elle doit aussi exister dans
le connecteur. La réponse est écrite dans la spécification de l'unité.

**Complément, 2026-10-24 (décision 659).** Une deuxième question accompagne toujours la première : **si oui, la
fonctionnalité relève-t-elle d'une permission distincte**, c'est-à-dire d'une **famille nouvelle** de la matrice (§6.1),
avec sa propre ligne de cases, ou d'une famille existante dont elle partage les cases ? La réponse est écrite à côté de
la première. Une famille nouvelle entraîne la migration de la liste fermée (§6.1, §7.1) et sa phrase dans l'onglet
« Connecteur MCP » (§8.1), comme pour `revenues`. L'inventaire du point 1 ne couvre donc que les
fonctionnalités antérieures à cette règle, ou celles pour lesquelles la question n'a pas été posée.

*Révisé par `CRM-159` (2026-11-20, avant le code ; décisions 957 et 958 ; `docs/SPEC-mail-subsystem.md` §31.13)* —
**oui, en lecture, famille `mail`, action `read`, aucune case nouvelle** :
- `crm_mail_label_list` rend **`hidden`** (booléen) pour chaque pastille : vrai quand ses mails sont masqués dans l'inbox
  par défaut ;
- `crm_search` : ses lignes `message` suivent `global_search`, qui écarte les mails des fils masqués ; la réponse gagne
  **`hidden_mails`**, une ligne par pastille cachée qui a écarté des mails répondant au terme (`label_id`, `label_name`,
  `count`), **restreinte aux espaces où la matrice ouvre `read` sur `mail`** — la règle qui filtre déjà ses
  lignes `message` ; la clé est absente quand il n'y a rien à dire ;
- `crm_card_mail_list` **ne change pas** : la liste d'une affaire ne masque rien, comme l'onglet Mails de la fiche
  (décision 958) ;
- **aucun outil n'écrit le drapeau** : il se règle dans Réglages ▸ Pastilles des mails.

### 9.2 tervicies Lister les organisations : la recherche, le filtre par track, leurs tracks — `CRM-152` (`docs/SPEC-organisations.md` §8 ; décisions 931 et 936)

**Famille `organizations`, existante, action `read`** ; aucune case nouvelle, aucune migration de la matrice.
`crm_organization_list(workspace, query, tracks, limit, offset)` appelle `organization_list` sous le jeton de la personne :
- `query` cherche dans le nom, le domaine **et le site web** ;
- **`tracks`**, nouveau, facultatif : une liste d'identifiants de track ; l'organisation est rattachée à l'un d'eux. Un
  identifiant d'un autre espace ou illisible ne rend rien de plus ; ce n'est pas une ancre, la fonction filtre dans l'espace
  de l'appel ;
- chaque organisation rend ses **`tracks`** (`id`, `name`, `slug`), lus par `organization_tracks` ; la réponse rend
  **`total`** à côté de `has_more` ;
- ni filtre de recettes ni tri : la décision 931 n'en retient pas pour le connecteur.

*Précisé au code (T3, 2026-11-18)* : un identifiant de `tracks` mal formé est refusé par l'outil (`RefusArgument`, journalisé
`crm_denied`, §9.3), sans appel ; les identifiants sont dédoublonnés, cinquante au plus. `query` n'est plus nettoyée de ses
caractères spéciaux : la fonction l'échappe, « 100% » cherche « 100% ». `has_more` se déduit de `total`. `contacts` reste le
nombre de contacts lus ; `has_revenues` n'est pas rendu.

### 9.2 quatervicies Les catégories et les commentaires d'une organisation — `CRM-153` (`docs/SPEC-organisations.md` §9 ; décisions 932, 939 et 942)

**Famille `organizations`, existante** ; aucune case nouvelle, aucune migration de la matrice.
- `crm_organization_list` gagne **`categories`** (identifiants, l'une d'elles ; un mal formé refusé par l'outil, comme
  `tracks`) ; chaque organisation rend `categories` (`id`, `name`, `archived`) ; `crm_organization_get` aussi.
- `crm_organization_category_list(workspace)` — `read`, ancre `workspace:workspace` : le catalogue, par nom,
  archivées comprises et marquées.
- `crm_organization_comment_list(organization_id, limit, offset)` — `read`, ancre `organisation:organization_id` : le
  fil dans l'ordre ; un commentaire supprimé rend `deleted: true` et aucun corps ; l'auteur par `id` et nom.
- `crm_organization_comment_add(organization_id, body, mentions)` — `create`, ancre `organisation:organization_id` :
  publie sous le jeton de la personne (la lectrice est refusée par la base, `RefusCrm`), puis pose chaque mention ; la
  réponse rend le commentaire et, par mention, `ok` ou le refus nommé (`mention_destinataire_sans_acces`).
- `crm_organization_categories_set(organization_id, add, remove)` — `update`, ancre `organisation:organization_id` :
  retire puis pose ; une catégorie archivée à poser est nommée (`category_archived`) ; rend les catégories obtenues.
- **Ni modification ni suppression d'un commentaire, ni administration du catalogue** par le connecteur.
- *Précisé à l'écriture du code (T5, 2026-11-18)* :
  - **les formes rendues** : une catégorie `{id, name, archived}`, actives par nom puis archivées ; un commentaire
    `{id, author: {id, name}, body, created_at, edited_at, deleted, moderated}` — `body` nul et `moderated` vrai quand un
    tiers a posé la pierre tombale ; le fil, `{offset, has_more, comments}` ;
  - **`mentions`** : des identifiants de profil de membres de l'espace — aucun outil ne liste les membres ; les auteurs
    que rend `crm_organization_comment_list` en sont. Chaque mention rend `{profile_id, ok}`, et `refused` sur un refus ;
  - **`crm_organization_categories_set`** rend `{categories, refused}` : les catégories que l'organisation porte après
    l'appel, et chaque refus `{id, action, refused}` — `category_archived`, `already_set`, `forbidden`, ou
    `not_set_or_forbidden` pour un retrait sans effet (zéro ligne) ;
  - **l'organisation est lue d'abord** par `crm_organization_comment_list` et `crm_organization_categories_set` : inconnue
    ou illisible, le refus uniforme, jamais un fil vide ;
  - **ni l'espace ni l'auteur ne sont envoyés** à l'insertion d'un commentaire, d'une mention ou d'une pose : la 0188 ne les
    accorde pas, le déclencheur pose l'espace et la base l'auteur ;
  - **un identifiant mal formé** (`categories`, `add`, `remove`, `mentions`) est refusé par l'outil, nommé, comme `tracks`.

### 9.2 Effacer, restaurer, lire et endormir un message — `CRM-138` (décisions 878 et 917)

**Famille `mail`, existante** ; aucune case ni famille nouvelle, aucune migration de la matrice. Cinq outils,
`crm_mail_set_read`, `crm_mail_snooze` (`update`), `crm_mail_delete` (`delete`, destructif), `crm_mail_restore`
(`update`) et `crm_mail_trash_list` (`read`), tels que `docs/SPEC-mail-subsystem.md` §29.8 les décrit, sous le jeton de
la personne.

*Précisé avant le code de T4 (2026-11-11)* — les contrats :
- `crm_mail_set_read(message_id, read)`, ancre `message:message_id` : `read` vrai appelle `mark_messages_read([id])`, faux
  `mark_message_unread(id)` ; rend `{message_id, read}`. L'état est personnel.
- `crm_mail_snooze(message_id, until)`, ancre `message:message_id` : lit le message (son espace et sa clé de fil), puis
  `snooze_thread(workspace, thread_key, until)` ; `until` absent réveille (`wake_thread`). Rend `{message_id, snoozed_until}`
  (nul au réveil) et `thread` : tout le fil dort, avec ses réponses. Refus nommés : `snooze_date_in_past`,
  `snooze_date_required`, `thread_not_found` (introuvable).
- `crm_mail_delete(message_id, also_mailbox=false)`, ancre `message:message_id`, action `delete`, `destructiveHint` :
  `delete_message` ; rend `{message_id, deleted_at, mailbox_moves}` et la durée de restauration. Refus nommés : `forbidden`,
  `no_writable_mailbox`, `message_not_found` (introuvable).
- `crm_mail_restore(message_id)`, **ancre `trashed_message:message_id`** (un message effacé n'est plus lisible, §29.8
  précisé) : le genre d'ancre `trashed_message` se résout par une FONCTION de la base, `trashed_message_workspace`
  (migration `0182`), sous le jeton de la personne — l'espace du message s'il est dans sa corbeille visible, rien sinon
  (le refus uniforme). Le résolveur, qui ne lisait que des tables, apprend ce second mode (`RESOLUTIONS_RPC`). Puis
  `restore_message` ; rend `{message_id, cancelled_moves}`.
- `crm_mail_trash_list(workspace)`, ancre `workspace:workspace` : `trashed_messages` ; une ligne par message — objet,
  expéditeur, affaire, date et auteur de l'effacement, date d'effacement définitif, `can_restore`, l'état du déplacement
  IMAP (`none`, `pending`, `done`, `failed`, avec le motif en code et en phrase). Jamais le corps.

### 9.2 L'espace courant — `CRM-161` T4 (`docs/SPEC-espace-courant.md` §17 ; décision 998)

*Écrit le 2026-11-25, avant le code.* **Aucune famille, aucune case, aucun outil nouveau** (décision 965) ; **famille
`mail` inchangée** pour le seul rendu qui change : le lien de relecture de `crm_mail_prepare` et de
`crm_mail_draft_list` devient **`{SITE_URL}/<slug-de-l'espace>/inbox?brouillon=<id>`**, le slug de l'espace de l'ancre lu
sous le jeton de la personne, **avant** `prepare_email` ; une lecture du slug qui échoue est un refus, jamais un retour à
l'ancienne adresse. L'audit outil par outil (29 outils ancrés sur un espace nommé, 104 sur un objet, 2 multi-espaces) est
consigné au §17.2 de la spécification de l'espace courant et rendu **automatique** par `mcp/tests/test_espace_courant.py`.

### 9.2 Les couloirs du board — `CRM-130` T5 (`docs/SPEC-couloirs.md` §9 ; décisions 861, 1009 et 1032 ; liste fixée le 2026-11-29)

*Écrit avant le code, après la livraison de `INC-286` lot 1 (`db0862f0`) : le vocabulaire est **celui du connecteur en anglais** (§19) — actions `read`, `create`, `update`, `delete` ; clés JSON en anglais, textes en français.* **Famille existante `structure`** (décision 861, point 2) : **aucune migration de la liste fermée**, aucune ligne de plus dans l'onglet « Connecteur MCP ». **Six outils**, qui lisent et écrivent ce que le board et ses gestes (`docs/SPEC-couloirs.md` §7) lisent et écrivent, **par les fonctions du §5.2 de cette spécification** — jamais par un chemin parallèle : l'appartenance à un couloir est calculée **en base** et le connecteur rend **la même réponse** que l'écran.

| Outil | Action | Ancre (et `autres`) | Ce qu'il appelle | Remarques |
|---|---|---|---|---|
| `crm_lane_list` | `read` | `channel:channel_id` | `board_lanes`, `board_lane_assignment` | les couloirs du channel **dans l'ordre du board** : `lane_id`, `name`, `kind` (`rule` / `manual`), `scope`, `position`, `collapsed`, `is_imported`, `channel_count`, `member_count`, la **règle** (`rule`, l'objet) et sa **traduction en clair** (`rule_text`, en français : « étape « Négociation », sans activité depuis 180 jours »), plus `unassigned_count` — les affaires **hors couloir** du channel. Les étapes et étiquettes citées par une règle sont **nommées** (lues sous le jeton) ; une étape ou une étiquette qu'on ne lit plus est écrite « (introuvable) » |
| `crm_lane_rule_preview` | `read` | `channel:channel_id` | `lane_rule_preview` | `rule` (les clés fermées du §3 de `docs/SPEC-couloirs.md`) ; rend `{ "count": N }` — les affaires **de ce channel** qu'elle retiendrait. **À appeler avant `crm_lane_create`** : l'exemple du responsable (« les affaires froides depuis plus de six mois ») s'écrit `{ "inactive_for_days": 180 }` ; une règle invalide est un refus `invalid_rule`, rendu en clair |
| `crm_lane_create` | `create` | `workspace:workspace` ; `autres` : `channel:channel_id`, `track:track_id`, **facultatives** (au plus une) | `lane_create` | `kind` (`rule` ou `manual`), `name` (1 à 60 caractères), `rule` (obligatoire pour `rule`, refusée pour `manual`) ; **la portée se déduit** : `channel_id` donné → portée `channel` ; `track_id` → `track` ; ni l'un ni l'autre → `workspace` ; **les deux** est un refus `ambiguous_scope` (rendu en clair, aucun appel). Pour un couloir `manual` de portée `channel`, `card_ids` (facultatif) pose ses premières affaires : l'outil les résout en **rattachements de ce channel** (`card_placements` sous le jeton) ; une affaire **non rattachée** au channel est un refus `card_not_in_channel` qui les nomme, **tout ou rien**. Rend `lane_id` et le couloir tel que `crm_lane_list` le montrerait |
| `crm_lane_import` | `create` | `channel:channel_id` ; `autres` : `lane:lane_id` | `lane_import` | lie un couloir de portée `track` ou `workspace` à un channel, **sous** les couloirs qu'il porte ; rend le couloir lié. Le refus `lane_import_conflict` rend **le nombre d'affaires en conflit** (décision 1009, point 1) ; `lane_already_linked`, `lane_scope_mismatch` sont rendus en clair |
| `crm_lane_update` | `update` | `lane:lane_id` ; `autres` : `channel:channel_id`, **facultative** | `lane_update`, `lane_place`, `lane_unplace`, `lane_reorder` | quatre gestes, **combinables** dans un appel : `name` ; `rule` (couloir `rule` seulement ; refus `rule_on_manual_lane`) ; **`add_card_ids`** / **`remove_card_ids`** (couloir `manual` ; **exigent `channel_id`**, résolus en rattachements de ce channel comme pour `crm_lane_create` ; l'exclusivité du §4.3 s'applique, et l'outil rend **le nombre d'affaires qui ont quitté un autre couloir manuel**) ; **`after_lane_id`** ou **`to_top`** (réordonner **dans ce channel** ; exigent `channel_id`). **Modifier un couloir importé le modifie pour tous les channels** : l'outil rend `channel_count` pour que l'assistant le dise. Les appels s'enchaînent dans l'ordre nom, règle, ajouts, retraits, rang ; **le premier refus arrête l'appel** et l'outil dit ce qui a déjà été fait |
| `crm_lane_delete` | `delete`, `destructiveHint` | `lane:lane_id` ; `autres` : `channel:channel_id`, **facultative** | `lane_delete`, `lane_unlink` | **un couloir de portée `channel`** se supprime (`lane_delete`). **Un couloir importé** : `channel_id` donné → il est **retiré de ce channel** (`lane_unlink`, le couloir reste défini ailleurs) ; **`for_all_channels=true`** → il est **supprimé pour tous** (`lane_delete`, administrateur de l'espace seulement — la base refuse l'autre) et l'outil rend le nombre de channels qui l'employaient ; **sans `channel_id` ni `for_all_channels`**, c'est un refus `channel_or_scope_required`, jamais une suppression par défaut |

**Un genre d'ancre nouveau** : `lane` (`lanes`, qui porte `workspace_id` ; lu sous le jeton de la personne, comme `workflow`). `channel`, `track` et `workspace` existent déjà.

**Une exception assumée à l'arbitrage A4** (§6.1, « jamais purger ») : `crm_lane_delete` **détruit** un couloir, que le CRM ne sait pas mettre à la corbeille. **Il existe malgré cela, par décision du responsable** (décision 861, point 2 : actions `read`, `create`, `update`, `delete`) ; la raison en est qu'un couloir **ne porte aucune donnée métier** (`docs/SPEC-couloirs.md` §4.1) : un couloir de règle se recrée à l'identique, et la suppression d'un couloir manuel ne touche aucune affaire — elle perd sa **sélection**, ce que la description de l'outil dit en toutes lettres, avec `destructiveHint`. La règle de priorité de `CLAUDE.md` §26 (instruction explicite du responsable avant convention générale) tranche.

**Ce que la tranche ne fait pas, et pourquoi.**
- **Le connecteur ne replie ni ne déplie un couloir** : c'est un état d'écran partagé, qui ne regarde pas l'assistant (`docs/SPEC-couloirs.md` §9).
- **Il ne crée pas de couloir « par trimestre »** ni aucun couloir de lui-même (décision 862) : il crée ce que la personne demande, par ses outils, sous sa matrice.
- **Il ne déplace pas une affaire d'étape en la rangeant** : un couloir ne décide ni de ce qu'une carte montre ni de ce qu'elle peut faire (`docs/SPEC-couloirs.md` §5.3) ; l'étape reste à `crm_card_move`.
- **Il ne contourne jamais un droit** : la matrice ouvre ou ferme l'outil, **la base décide** (§8 de `docs/SPEC-couloirs.md` : un couloir de portée `track` ou `workspace` est réservé à l'administrateur ; un couloir de portée `channel` à l'administrateur ou à qui écrit les affaires du channel) ; l'outil traduit le refus en clair.

**Décision 1032 (2026-11-29).** Le nom `crm_lane_*`, l'ancre `lane`, la portée déduite des identifiants (et non un argument `scope` + `target_id`, dont l'ancre ne se déclarerait pas : le genre de l'identifiant dépendrait de la valeur) et l'outil `crm_lane_delete` à trois branches explicites ont été posés par la session `p2enjoy-crm-06` à la lecture du §3 de cette spécification et de la liste du §9 de `docs/SPEC-couloirs.md`, qu'ils précisent sans la réviser ; le nom de l'outil de retrait d'un channel **reste `crm_lane_delete`** (le §9 de `docs/SPEC-couloirs.md` y rangeait déjà `lane_unlink`).

**Réalisation de T5 (2026-11-29, `mcp/crm_mcp/outils/couloirs.py`, décision 1045).** Les six outils sont livrés tels que la liste ci-dessus les fixe, avec trois précisions que l'écriture a imposées :
- **`after_lane_id` est une ancre facultative** de `crm_lane_update` (`autres` : `channel:channel_id`, `lane:after_lane_id`) : la règle du moteur de politique veut que tout argument en `*_id` soit une ancre résolue, donc rattachée à l'espace du couloir ; une valeur absente (`None`) est sautée, comme pour les autres ancres facultatives.
- **L'avertissement d'un couloir importé** se lit dans `shared_by_channels` (le nombre de channels qui l'emploient, rendu seulement quand le couloir n'est pas de portée `channel`) ; `crm_lane_delete` rend `channel_count` quand il supprime pour tous.
- **`rule_text`** est composé de la règle par les mêmes noms que les vues (`crm_view_*`, §9.1) : l'étape est nommée, l'étiquette nommée, les champs communs et la recherche dits en clair, puis « sans activité depuis N jours » ; un nom qu'on ne lit plus s'écrit « (introuvable) ».
- **Les refus de couloir** (`lane_name_taken`, `invalid_rule`, `lane_import_conflict` et son nombre, …) sont rendus en une phrase pour le modèle (`PHRASES`) ; un refus de droit (42501) reste le refus uniforme « Introuvable ou hors de votre périmètre : couloir … ».

**Revue de `p2enjoy-crm-06` (2026-11-29, décision 1049).** **F1 — `remove_card_ids` ne retire que d'un couloir DONT l'affaire est membre** : `lane_unplace` n'a aucun argument de couloir (il sort l'affaire de celui où elle est). **Le contrôle est au connecteur, sans migration** : l'exclusivité
(`docs/SPEC-couloirs.md` §4.3) garantit qu'une affaire n'est que dans UN couloir manuel par channel, donc `lane_unplace` n'a pas besoin du couloir — mais l'OUTIL en nomme un, et il vérifie, avant toute écriture, que chaque affaire est dans celui-ci (lecture de `lane_members`) ; sinon il refuse, tout ou rien, par `card_not_in_lane` qui nomme les affaires : il ne vide jamais un autre couloir en disant avoir touché celui-ci.
**F7** : le nombre de channels d'un retrait est celui de `board_lanes` (le total, comme l'écran) ; un aperçu dont le nombre est illisible est une panne, jamais « 0 » ; un identifiant d'affaire mal formé est refusé en nommant l'argument, avant tout appel.

**Preuves** (§13) : pour chaque outil, contre la vraie base et un vrai client MCP — succès, refus par la matrice (la case `structure` fermée), **refus par le CRM malgré la matrice ouverte** (un business developer qui crée un couloir de portée `workspace` ; une lectrice qui crée un couloir de channel ; un business developer qui supprime un couloir général pour tous), journal écrit sans argument ; la **même réponse que l'écran** (l'effectif de `crm_lane_list` égale celui que le board montre, sur le même channel) ; l'**exclusivité** (`crm_lane_update` ajoute une affaire d'un manuel à un autre : elle quitte le premier et l'outil le dit) ; et **E2E** : un couloir créé par le connecteur paraît comme **bande** sur le board du channel, et un couloir supprimé par lui disparaît à la relecture (`e2e/ui/connecteur-couloirs.spec.ts`, d'après `connecteur-structure.spec.ts`).

### 9.2 Un message trop volumineux se lit sans corps — `INC-393` (`docs/SPEC-mail-subsystem.md` §38.9 ; décisions 1107 et 1111)

*Écrit le 2026-12-01, avant le code, sur les réponses du responsable aux deux questions du connecteur : le connecteur montre un message « trop volumineux », dans la **famille existante `mail`**, par ses **actions actuelles**.* **Famille `mail`, action `read` ; aucune case, aucune famille, aucune migration de la matrice.**

- **`crm_card_mail_list` et `crm_mail_get`** rendent, pour chaque message, **`body_skip_reason`** (`null`, ou `"too_large"`) et **`raw_size_bytes`** (la taille ANNONCÉE du message non lu, `null` sinon) — les deux colonnes de `mail_messages` (§38.6), lues sous le jeton de la personne comme le reste de la ligne.
- **Un message `too_large`** : ses en-têtes (expéditeur, destinataires, objet, dates) se rendent comme ceux de tout message ; **`excerpt` (la liste) et `body` (`crm_mail_get`) sont vides**, `body_from_html` est faux ; `attachment_count` vaut 0 et `attachments` est vide — **ce zéro ne dit pas « aucune pièce »** : c'est `body_skip_reason` qui dit pourquoi il n'y a rien.
- **Les consignes au modèle** (`INSTRUCTIONS`, et le socle que le service publie dans `connector_instructions.base` à son démarrage) gagnent une ligne : *un message dont `body_skip_reason` n'est pas nul n'a PAS été importé par le CRM — son corps et ses pièces manquent, ce n'est pas un message vide ; le dire à la personne et lui conseiller de l'ouvrir dans la boîte d'où il vient.*
- **Les autres outils ne changent pas** : on peut préparer une réponse à un tel message (`crm_mail_prepare`, `in_reply_to_message_id`) ; le corps n'étant pas gardé, l'assistant n'a rien à citer.
- **Preuves** (rouge d'abord, `mcp/tests`, un vrai client MCP contre la vraie base) : le message `too_large` du seed se liste et se lit avec `body_skip_reason = "too_large"`, `raw_size_bytes` égal à sa taille annoncée, extrait et corps vides ; un message ordinaire rend `null` pour les deux ; sans la case `read` de la famille `mail`, le refus est celui d'avant ; la ligne des consignes est dans le socle publié (`test_integration_consignes`). **Tranche T4 d'`INC-393`**, après l'écran et le seed (T2), qui fournit le message.

**T4 faite le 2026-12-01 (décision 1130).** `mcp/crm_mcp/outils/messagerie.py` : `COLONNES_FIL` demande `body_skip_reason,raw_size_bytes` à la base, `message_lu` les rend (`crm_card_mail_list` et `crm_mail_get`, chacun avec la valeur de la base : `null` ou `"too_large"`, et la taille annoncée), les descriptions des deux outils disent qu'un tel message n'est pas un message vide ; `mcp/crm_mcp/application.py` : une ligne des consignes au modèle (« An email whose body_skip_reason is not null (too_large) was NOT imported… ») — le socle que le service publie à son démarrage. **Précision de la mise en œuvre** : le texte ci-dessus parlait de `attachment_count` ; les outils ne rendent pas ce champ — ils rendent la liste `attachments`, vide pour un message trop volumineux, et c'est ce vide que `body_skip_reason` explique. **Preuves, rouge d'abord** : pytest (`test_messagerie.py` : le message trop volumineux se lit sans corps et la raison le dit, le fil rend la raison et `null` pour les autres, les deux colonnes demandées à la base, les descriptions ; `test_application.py` : la ligne des consignes — **5 rouges avant, 520 verts après**, le dossier entier) ; intégration `test_integration_messagerie_trop_volumineux.py` (le vrai Keycloak, la vraie base, le vrai service `mcp`) : Driss lit un message trop volumineux posé dans `c1` (liste et détail) et l'ordinaire rend `null` ; Camille lit le message trop volumineux DU SEED (déposé par SMTP, relevé par le vrai service) ; `test_integration_consignes` voit le socle publié. Famille `mail`, action `read` : aucune case, aucune migration de la matrice.

## 17. Les prompts du connecteur — `CRM-149` (décision 930)

*Écrit le 2026-11-17, avant le code.* Un **prompt** MCP est un texte que l'assistant propose à la personne — dans Claude,
par le menu du connecteur ou une commande `/` — et qu'il insère dans la conversation comme son message. Il ne fait rien
par lui-même : il **guide** l'assistant vers les bons outils, dans le bon ordre.

### 17.1 Ce que l'unité fait, et ce qu'elle ne fait pas

- **Le serveur sert la capacité `prompts`** du protocole : `prompts/list` et `prompts/get`.
- **Les prompts vivent par espace**, en base, et les **administrateurs de l'espace** les ajoutent, les modifient et les
  suppriment dans **Réglages ▸ Prompts du connecteur** (`docs/DESIGN_SYSTEM.md` §5.104). Tout membre les lit.
- **Cinq prompts par défaut** sont posés à la création d'un espace, et repris pour les espaces existants par la migration
  (§17.4).
- **Aucune case de la matrice** (§6.1), aucune famille nouvelle, aucune ligne dans l'onglet « Connecteur MCP » : un
  prompt n'ouvre rien. Chaque outil qu'il fait appeler reste soumis aux droits de sa famille et à la RLS (décision 930).
- **Texte seul** : un prompt ne déclare **aucun argument** (décision 930, Q2). L'assistant demande à la personne ce qui
  manque (l'affaire, le montant…).
- **Ce que l'unité ne fait pas** : aucun outil du connecteur ne lit ni n'écrit les prompts ; ils s'éditent à l'écran.

### 17.2 Le modèle — `public.mcp_prompts` (migration `0185` ; `docs/SCHEMA.md`)

| Colonne | Type | Règle |
|---|---|---|
| `id` | `uuid` | PK, `gen_random_uuid()` |
| `workspace_id` | `uuid` | non nul, FK `workspaces` `ON DELETE CASCADE` ; absent des colonnes modifiables |
| `key` | `text` | non nul ; `^[a-z0-9]+(-[a-z0-9]+)*$`, de 2 à 40 caractères ; **unique dans l'espace** — c'est le nom que l'assistant montre |
| `title` | `text` | non nul, resserré, de 1 à 80 caractères |
| `description` | `text` | non nul, resserré, de 1 à 300 caractères — ce que la liste des prompts montre, à la personne comme à l'assistant |
| `body` | `text` | non nul, de 1 à 8 000 caractères une fois resserré des blancs et des fins de ligne — le texte inséré |
| `created_at`, `updated_at` | `timestamptz` | non nuls ; `updated_at` par `app.set_updated_at()` |
| `created_by`, `updated_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` ; **posés par la base** (`auth.uid()`), jamais lus de la requête |

Noms anglais (`docs/DAT.md` §12 bis, décision 658).

### 17.3 Qui lit, qui écrit — en base (`CLAUDE.md` §10)

| Geste | Qui | Où c'est tenu |
|---|---|---|
| Lire | **tout membre** de l'espace (`app.is_workspace_member`) ; `anon` lit zéro ligne | politique `mcp_prompts_lecture` |
| Ajouter | administrateur de l'espace (`app.is_workspace_admin`) | politique `mcp_prompts_insertion`, privilège d'`INSERT` sur `workspace_id, key, title, description, body` |
| Modifier | administrateur de l'espace | politique `mcp_prompts_maj`, privilège d'`UPDATE` sur `key, title, description, body` |
| Supprimer | administrateur de l'espace | politique `mcp_prompts_suppression`, privilège `DELETE` |

Un business developer ou une lectrice qui écrit **par une requête directe** est refusé : `42501` à l'insertion, zéro ligne
à la modification et à la suppression. Le superadministrateur de la plateforme n'est administrateur d'un espace que s'il
l'est déjà par la RLS (décision 597).

**Supprimer détruit** (décision 930) : aucun objet ne référence un prompt. Un défaut supprimé ne revient pas.

### 17.4 Les cinq défauts

`app.seed_default_mcp_prompts(p_workspace_id uuid)`, `SECURITY DEFINER`, `search_path` vide, `EXECUTE` révoqué à `public` :
insère les cinq lignes ci-dessous, `on conflict (workspace_id, key) do nothing`. Un déclencheur `after insert on workspaces`
l'appelle pour chaque espace créé ; la migration l'appelle pour chaque espace existant. **Sources** : le relevé du §17.6, le
§9.2 et le manuel §33.5. **En français** (décision 930, Q3). Le texte est le **contrat** : la migration le porte au mot près.

**`creer-une-affaire`** — « Créer une affaire complète ». *Description* : « Crée une affaire avec son organisation, son
contact, ses recettes et un commentaire de synthèse, sans doublon. » *Texte* :

> Je veux créer une affaire complète dans le CRM.
> 1. Demande-moi ce qui manque : le nom de l'affaire, le channel où la ranger, le client (organisation et contact) et les montants prévus.
> 2. Avant toute création, cherche l'existant avec crm_search : l'organisation et le contact existent souvent déjà. Ne crée jamais de doublon.
> 3. Trouve le channel avec crm_channel_list, puis crée l'affaire avec crm_card_create. Complète-la avec crm_card_update : champs, prochaine action, échéance. crm_common_field_list donne les champs de l'espace.
> 4. S'ils manquent, crée l'organisation (crm_organization_create) et le contact (crm_contact_create), puis lie le contact à l'affaire avec crm_card_contact_link.
> 5. Ajoute les recettes prévues avec crm_card_revenue_add. Un montant déjà encaissé s'enregistre avec crm_card_revenue_actual_add.
> 6. Termine par un commentaire de synthèse (crm_card_comment_add), puis récapitule-moi ce que tu as créé.

**`faire-le-point`** — « Faire le point sur une affaire ». *Description* : « Résume une affaire : étape, prochaine action,
recettes prévues et réelles, derniers échanges, points d'attention. » *Texte* :

> Fais le point sur une affaire.
> 1. Si je ne t'ai pas dit laquelle, demande-le-moi, puis retrouve-la avec crm_search.
> 2. Lis la fiche avec crm_card_get, les recettes avec crm_card_revenue_list, les commentaires avec crm_card_comment_list et l'historique avec crm_card_timeline. Les mails de l'affaire sont dans crm_card_mail_list.
> 3. Rends-moi un résumé court : où en est l'affaire, ce qui est prévu et ce qui est réel pour les recettes, les derniers échanges, la prochaine action et son échéance, et ce qui te paraît à risque.
> Ne modifie rien : c'est une lecture.

**`faire-avancer`** — « Faire avancer une affaire ». *Description* : « Met l'affaire à jour, vérifie ce que l'étape suivante
exige, la déplace avec votre accord et laisse un commentaire. » *Texte* :

> Je veux faire avancer une affaire.
> 1. Retrouve-la avec crm_search si besoin, puis lis-la avec crm_card_get.
> 2. Lis son workflow avec crm_workflow_get : les transitions permises depuis l'étape actuelle, et les champs qu'elles exigent.
> 3. Mets d'abord l'affaire à jour avec crm_card_update : les champs exigés, la prochaine action, l'échéance.
> 4. Dis-moi vers quelle étape tu vas la déplacer et attends mon accord, puis déplace-la avec crm_card_move. Si le CRM refuse, explique-moi ce qui manque.
> 5. Laisse un commentaire qui dit pourquoi l'affaire avance (crm_card_comment_add).

**`retrouver-une-affaire`** — « Retrouver une affaire ». *Description* : « Retrouve une affaire par quelques mots, plutôt
qu'en parcourant les listes. » *Texte* :

> Retrouve une affaire.
> 1. Commence par crm_search avec les mots que je te donne : le client, l'affaire, un contact. C'est le moyen le plus direct.
> 2. Si plusieurs affaires correspondent, montre-les-moi avec leur channel et leur étape, et demande-moi laquelle.
> 3. Si la recherche ne trouve rien, liste les channels avec crm_channel_list, puis les affaires d'un channel avec crm_card_list. crm_card_mine donne les affaires qui me sont confiées.
> 4. Une fois l'affaire trouvée, lis-la avec crm_card_get.

**`enregistrer-une-recette-reelle`** — « Enregistrer une recette réelle ». *Description* : « Enregistre un montant encaissé
ou facturé sur la bonne ligne de recette d'une affaire. » *Texte* :

> Je veux enregistrer une recette réelle : un montant encaissé ou facturé.
> 1. Retrouve l'affaire avec crm_search, puis lis ses recettes avec crm_card_revenue_list.
> 2. Choisis avec moi la ligne de recette concernée. Si aucune ne convient, propose d'en créer une avec crm_card_revenue_add.
> 3. Enregistre le montant avec crm_card_revenue_actual_add : le montant, la date d'encaissement et, si besoin, un libellé comme un numéro de facture. La devise est celle de la ligne.
> 4. Si la ligne est entièrement encaissée, propose de la marquer soldée avec crm_card_revenue_settle.
> 5. Récapitule-moi ce qui a été enregistré, et ce qui reste attendu sur l'affaire.

### 17.5 Le serveur — `mcp/crm_mcp/prompts.py`

**Un fournisseur FastMCP** (`fastmcp.server.providers.Provider`, le mécanisme documenté de FastMCP 4 pour des composants
lus à l'exécution), ajouté par `serveur.add_provider`. Il surcharge `_list_prompts` ; `_get_prompt` est celui de la classe,
qui cherche dans la liste — le nom d'un prompt est donc calculé d'une seule façon.

- **Qui** : l'identité du jeton LeLabs vérifié (`identite_de(get_access_token())`). Sans identité — un appel hors requête,
  au démarrage —, la liste est vide. Le compte doit **pouvoir entrer** (`EtatCompte.peut_entrer` : un droit ou le
  drapeau), comme pour un outil de référence (§6.1) ; sinon, la liste est vide.
- **Quoi** : `mcp_prompts`, lus **sous le jeton interne** frappé pour cette requête (§5) — la RLS ne rend que les espaces
  dont la personne est membre —, avec l'espace (`workspace:workspaces(slug,name)`), dans l'ordre du titre puis de
  l'identifiant. Le jeton ne survit pas à la lecture. Une base injoignable rend une liste vide et une ligne de journal
  `prompts_indisponibles` : l'assistant garde ses outils.
- **Le nom MCP** : `key` quand cet identifiant n'existe que dans un seul des espaces lus ; sinon `key__slug` pour chacun,
  et le titre reçoit « — {nom de l'espace} ». Le double soulignement ne peut pas apparaître dans un `key` : le nom reste
  sans ambiguïté.
- **`prompts/list`** rend, par prompt : `name`, `title`, `description`, aucun argument.
- **`prompts/get`** rend **un message `user`** : une ligne d'en-tête, « Espace : {nom} (workspace : {slug}) », une ligne
  vide, puis `body`. L'en-tête dit à l'assistant quel `workspace` passer aux outils, sans que l'administrateur l'écrive.
  Un nom inconnu, ou devenu invisible, rend l'erreur de FastMCP pour un prompt inconnu.
- **Le journal** : chaque `prompts/get` inscrit une ligne à `mcp_calls` — outil `prompt:<key>`, l'espace du prompt,
  issue `ok` — et à la sortie standard, comme un appel d'outil (§7.1, §11). Jamais le texte.
- **Les consignes au modèle** (`INSTRUCTIONS`) gagnent une ligne : le connecteur propose des prompts par espace, des
  parcours guidés qu'un administrateur édite dans le CRM.
- *Précisé au code de T2 (2026-11-17)* : le module cite aussi `CRM-102` en tête, la traçabilité de `scripts/verify-mcp.sh`
  n'acceptant dans `mcp/` que les unités du connecteur ; le contrôle « registre fermé » de ce script nomme désormais ses
  trois tables (`mcp_accounts`, `mcp_grants`, `mcp_calls`) au lieu de `mcp_%`, puisque `mcp_prompts` porte ses
  politiques. Une table illisible rend une liste vide, sans erreur ; le client la reprend une fois, une lecture étant
  idempotente.

### 17.6 Le relevé d'usage — source des défauts

Relevé en lecture seule de `mcp_calls` en production par la session de livraison, le 2026-11-17 : **4 038 appels,
2 comptes, du 2026-10-26 au 2026-11-17** ; aucun contenu ni identifiant.

- **Les plus appelés** : `card_update` 682, `card_get` 599, `card_list` 406, `card_move` 276, `search` 215,
  `card_contact_link` 210, `card_comment_add` 203, `card_revenue_list` 175, `card_create` 154, `card_comment_list` 145,
  `organization_create` 107, `card_revenue_add` 100, `contact_create` 95, `contact_update` 86, `contact_list` 80.
- **Les enchaînements** (moins de 10 min d'écart) : `card_get→card_update` 122, `card_create→card_update` 113,
  `card_get↔card_revenue_list` 79 et 75, `card_update→comment_add` 71, `revenue_add↔contact_link` 50 et 48,
  `card_list→card_get` 42, `card_update→card_move` 33, `search→card_get` 22, `channel_list→card_list` 20,
  `revenue_add→revenue_actual_add` 19, `contact_list→organization_list` 17, `card_create→contact_create` 14,
  `contact_create→contact_link` 14.
- **Les parcours qui s'en déduisent** : créer une affaire complète ; faire le point ; faire avancer ; retrouver une affaire.
  Le cinquième défaut, « enregistrer une recette réelle », vient de `card_revenue_actual_add` (43) et de
  `revenue_add→revenue_actual_add`.
- Les erreurs de `card_list` et `card_mine` du relevé étaient des délais, corrigés par la `0171` (2026-11-10) : les
  prompts ne les contournent pas ; ils mènent à `crm_search` pour retrouver une affaire, parce que c'est l'usage.

### 17.7 L'écran — Réglages ▸ Prompts du connecteur

`/reglages/prompts-connecteur`, après « Webhooks » dans l'index des réglages. Un lien pour tout membre : on y lit ce que
l'assistant lit. Les commandes suivent la capacité d'**administrer** l'espace, rendue par la base (§5.59). La forme est
dans `docs/DESIGN_SYSTEM.md` §5.104 ; les refus de la base sont traduits sous les champs : identifiant déjà pris (`23505`),
forme (`23514`), réservé aux administrateurs (`42501`, ou zéro ligne).

### 17.8 Le seed

Les cinq défauts de l'espace seedé viennent de la migration — le vrai chemin. Le seed (`docs/SPEC-seed.md` §47) **ajoute**
un prompt propre à l'espace par PostgREST, sous le jeton de l'administratrice : « Préparer le comité du lundi »
(`preparer-le-comite`), qui démontre un prompt ajouté.

### 17.9 Preuves

| Niveau | Ce qui est prouvé |
|---|---|
| **pgTAP** | la table, ses contraintes (forme de l'identifiant, bornes, unicité dans l'espace) ; les cinq défauts à la création d'un espace, et pour l'espace seedé ; la lecture par un membre, zéro ligne pour un non-membre et pour `anon` ; l'écriture par l'administrateur ; le refus en `42501` de l'insertion, et zéro ligne pour la modification et la suppression, par un business developer et une lectrice ; `workspace_id` non modifiable ; l'auteur posé par la base |
| **API** (`e2e/api/prompts-connecteur.spec.ts`) | les mêmes refus par des **requêtes directes** à PostgREST, avec les vrais jetons de l'administratrice, du business developer et de la lectrice ; un non-membre ne lit rien |
| **Vitest** | le module de lecture et d'écriture (requêtes émises, classement des refus) ; l'écran : liste, création, modification, suppression confirmée, refus traduits, commandes éteintes avec leur motif, états |
| **pytest** (unitaires) | le fournisseur : liste vide sans identité ou sans droit ; nom nu ou suffixé du slug ; titre complété ; message rendu avec son en-tête ; ligne de journal à `prompts/get` ; base injoignable |
| **Intégration MCP** (`mcp/tests/test_integration_prompts.py`, par `scripts/verify-mcp.sh`) | un vrai client MCP connecté par OAuth : `prompts/list` rend les défauts et le prompt du seed, `prompts/get` rend le texte et son en-tête ; un prompt modifié en base est relu au `prompts/get` suivant ; la ligne `prompt:<key>` au journal ; un compte non membre de l'espace ne le voit pas |
| **E2E UI** (`e2e/ui/prompts-connecteur.spec.ts`) | ajouter, modifier, supprimer à la souris et au clavier ; le refus d'un identifiant pris ; la lectrice voit la liste et les commandes éteintes avec leur motif ; quatre paliers ; captures `docs/captures/CRM-149` observées |

### 17.10 Limites connues

- **Un prompt ne déclare pas d'arguments** (décision 930) : l'assistant demande ce qui manque.
- **La liste des prompts est lue à chaque `prompts/list`** : le client MCP la garde jusqu'à sa prochaine connexion, comme
  la liste des outils (§14).
- **Aucune ligne au journal d'audit** pour un prompt modifié : l'auteur et la date de la dernière modification restent sur
  la ligne (décision 930).
- **Le texte n'est pas vérifié** : un prompt qui nomme un outil inexistant ou fermé à la personne guide mal, sans rien
  ouvrir. L'aide de l'écran rappelle de nommer les outils `crm_…`.

### 17.11 Découpage — tranches

| Tranche | Contenu |
|---|---|
| **T1** | la migration (§17.2 à §17.4), les types de la webapp, pgTAP, l'API ; `docs/SCHEMA.md`, le contrat de déploiement |
| **T2** | le fournisseur de prompts du serveur (§17.5), les consignes au modèle ; pytest et intégration MCP ; l'image `mcp` au contrat |
| **T3** | l'écran (§17.7, `docs/DESIGN_SYSTEM.md` §5.104), son entrée dans l'index, les textes ; Vitest, E2E UI à la souris et au clavier, captures |
| **T4** | le seed (§17.8), le manuel (§33.7 et l'index des réglages), ses images ; la clôture en `[P]` |

## 18. Les consignes de la plateforme — `CRM-165` (décisions 980 et 983)

*Écrit le 2026-11-24, avant le code.* Le connecteur envoie à l'assistant, à chaque connexion, des **consignes** — le champ
`instructions` de la réponse à `initialize` (§2). Elles étaient figées dans le code (`INSTRUCTIONS`). Le responsable veut y
« injecter les bons usages du MCP » : un **texte de plateforme**, réglé par le super-administrateur, s'y ajoute.

### 18.1 Ce que l'unité fait, et ce qu'elle ne fait pas

- **Un texte unique pour tout le connecteur**, réglé par le **super-administrateur**, dans l'onglet « Connecteur MCP » de la
  plateforme (décision 980). Aucun texte par espace.
- **Le socle, puis l'ajout** : les consignes du code (`INSTRUCTIONS`) partent **toujours, en tête** ; le texte s'ajoute
  **après**, sous un intitulé qui le distingue (§18.4). **Vide, rien ne s'ajoute** : l'assistant reçoit le socle seul, octet
  pour octet.
- **Il vaut à la prochaine connexion** d'un assistant : les consignes partent à l'initialisation de la session, une
  conversation déjà ouverte garde les siennes. L'écran le dit.
- **Le socle est visible, replié** (décision 983) : le service `mcp` le publie en base ; l'écran le montre en lecture seule.
- **Connecteur MCP : non** (décision 980) — aucun outil ne lit ni n'écrit ces consignes ; le connecteur les envoie.

### 18.2 Le modèle — `public.connector_instructions` (migration `0200` ; `docs/SCHEMA.md`)

Une **ligne unique**, posée par la migration.

| Colonne | Type | Règle |
|---|---|---|
| `id` | `boolean` | PK, `default true`, `check (id)` : une seule ligne |
| `body` | `text` | non nul, `default ''` ; **4 000 caractères au plus** (`char_length`) — le texte de plateforme |
| `updated_at` | `timestamptz` | la dernière modification du texte ; nul tant qu'il n'a jamais été écrit |
| `updated_by` | `uuid` | FK `profiles` `ON DELETE SET NULL` ; posé par la base (`auth.uid()`) |
| `base` | `text` | le socle, **publié par le service `mcp`** ; nul tant qu'il ne l'a pas publié |
| `base_published_at` | `timestamptz` | la dernière publication du socle |

**La borne de 4 000 caractères** : le texte part à chaque connexion et occupe le contexte de l'assistant ; le socle en fait
environ 4 000. RLS activée, **aucune politique, aucun privilège client** : tout passe par les fonctions du §18.3.

### 18.3 Qui lit, qui écrit — en base (`CLAUDE.md` §10)

| Fonction | Qui | Effet |
|---|---|---|
| `public.platform_connector_instructions()` → `table (body text, updated_at timestamptz, updated_by_name text, base text, base_published_at timestamptz)` | super-administrateur (`app.require_superadmin`) | lit la ligne ; le nom de l'auteur vient de `profiles` |
| `public.platform_set_connector_instructions(p_body text)` → `void` | super-administrateur | écrit le texte (ci-dessous) |
| `public.connector_instructions_text()` → `text` | `service_role` seul | le texte, lu par le service `mcp` à chaque initialisation |
| `public.connector_instructions_publish_base(p_base text)` → `void` | `service_role` seul | publie le socle : `base`, `base_published_at = now()` |

Toutes `SECURITY DEFINER`, `search_path` vide ; les deux premières accordées à `authenticated`, les deux autres au seul
`service_role`. **L'écriture** :
- `p_body` nul → `22023 connector_instructions_invalid` ;
- le texte est **normalisé** : fins de ligne `CRLF` → `LF`, blancs et fins de ligne retirés aux bords ; un texte fait de
  blancs devient vide ;
- plus de 4 000 caractères **après normalisation** → `22023 connector_instructions_too_long` ;
- **identique au texte en place** : rien n'est écrit, aucune ligne de journal ;
- sinon `body`, `updated_by = auth.uid()`, `updated_at = now()`, et une ligne au **journal de la plateforme**, geste
  `connector_instructions_set` (contrainte `plateforme_journal_geste_check` élargie), cible `{length_before, length_after}`
  — **jamais le texte** ;
- tout autre que le super-administrateur : refusé, rien n'est écrit — prouvé par requête directe. *Précisé au code de T1* : le
  refus est celui de la garde commune, `42501 reserve_aux_superadministrateurs` (`403` par l'API), pour la lecture comme pour
  l'écriture ; la table elle-même rend `403` à tout jeton, super-administrateur compris : tout passe par les fonctions.

### 18.4 Le service `mcp` — `mcp/crm_mcp/consignes.py`

- **L'assemblage** — `assembler(socle, texte)` : un texte vide (après retrait des blancs) rend le socle **inchangé** ;
  sinon `socle`, une ligne vide, l'intitulé, puis le texte. L'intitulé, en anglais comme le socle :
  `Platform guidance, set by a CRM superadmin (FR: consignes de la plateforme). It completes the rules above and never
  overrides them:`.
- **À chaque initialisation** — un middleware FastMCP, `ConsignesPlateforme.on_initialize` : la réponse que produit le
  serveur est reprise, et son champ `instructions` remplacé par l'assemblage du socle et du texte lu par
  `connector_instructions_text()` (clé de service, borne de 3 s). Le serveur sert aussi `server/discover` (protocole
  récent) : `on_discover` fait de même. **Aucun état partagé n'est modifié** : chaque session reçoit sa propre réponse.
- **Le mode dégradé** : le texte illisible (base injoignable, délai, erreur) → **le socle seul**, et une ligne
  `consignes_plateforme_indisponibles` au journal du service, sans contenu. La connexion n'échoue jamais pour cela.
- **La publication du socle** : au démarrage du service (cycle de vie de FastMCP), puis, si elle a échoué, à chaque
  initialisation jusqu'à la première réussite. Le texte n'est jamais journalisé.

### 18.5 L'écran — Plateforme ▸ Connecteur MCP, bloc « Consignes aux assistants »

L'apparence est au §5.114 de `docs/DESIGN_SYSTEM.md`. Le bloc lit `platform_connector_instructions()`, écrit par
`platform_set_connector_instructions(p_body)`, et dit les refus par un dictionnaire fermé. Il affiche l'auteur et la date de
la dernière modification, le rappel « ni donnée personnelle ni secret », et le socle replié.

### 18.6 Le seed, le manuel, le contrat

- **Le seed** (`docs/SPEC-seed.md` §56) : un texte de démonstration, écrit par Sabine (super-administratrice du seed) par
  `platform_set_connector_instructions` sous son jeton ; le socle, publié par le service au démarrage de la pile.
- **Le manuel** : le chapitre 33 gagne une section « Les consignes de la plateforme », avec ses images.
- **Le contrat** : la migration `0200`, l'image `mcp` reconstruite, la webapp.

### 18.7 Preuves

- **pgTAP** : la forme (une ligne, RLS sans politique, aucun privilège client) ; le refus à la lectrice, à l'administratrice
  d'espace et à l'anonyme ; la normalisation ; la borne ; l'écriture identique sans ligne de journal ; le geste au journal
  sans le texte ; `connector_instructions_text` et `connector_instructions_publish_base` refusées à `authenticated`.
- **API** (jetons réels) : la lecture et l'écriture par le super-administrateur ; le refus des autres profils par requête
  directe ; la table non lisible par REST.
- **pytest unitaires** : l'assemblage (vide, blancs, texte) ; le middleware (texte ajouté ; lecture en panne → socle seul et
  ligne au journal) ; la publication du socle et sa reprise.
- **Intégration** : un vrai client MCP reçoit à l'initialisation les consignes complétées ; après un changement du texte,
  une nouvelle connexion reçoit le nouveau ; un texte vide rend le socle seul.
- **E2E** souris et clavier : lire, écrire, le compteur, enregistrer, l'annonce, l'auteur et la date, le socle déplié ;
  quatre paliers ; captures observées.

### 18.8 Tranches

| Tranche | Contenu |
|---|---|
| **T1** | La migration `0200` : la table, les quatre fonctions, le geste du journal ; pgTAP ; API ; `docs/SCHEMA.md` ; contrat |
| **T2** | Le service `mcp` : l'assemblage, le middleware, la publication du socle ; pytest ; intégration ; l'image `mcp` au contrat |
| **T3** | L'écran (§5.114), le journal de la plateforme traduit, le seed §56, le manuel, le contrat ; l'unité passe `[P]` |

---

## 19. Le connecteur en anglais — `INC-286` lot 1 (décisions 658, 992 et 1004)

*Écrite le 2026-11-26 **avant la première ligne de code** (`CLAUDE.md` §5 ; décision 1004). Unité de backlog : `docs/BACKLOG.md`
« Lot E — `INC-286` lot 1 ». Plan d'origine : `docs/INCONSISTENCY_REPORT.md` `INC-286`, lot 1. Règles de nommage :
`docs/DAT.md` §12 bis, règles 1 à 6 et 8. Schéma : `docs/SCHEMA.md` §9 quinquies.*

### 19.1 Ce que l'unité fait, et ce qu'elle ne fait pas

**Elle fait.** Elle renomme **tout ce que le connecteur stocke ou expose en français** : les trois tables du registre, leurs
colonnes, leurs index, contraintes et déclencheurs ; les huit fonctions `mcp_*` en français, leurs paramètres et les clés
JSON de leurs réponses ; les valeurs de la liste fermée des familles, des actions et des issues. Les droits déjà accordés
et les lignes déjà journalisées sont **convertis**, jamais révoqués ni perdus. La webapp, le service `mcp`, le seed, les
tests, le manuel et les documents suivent **dans le même changement** (décision 658, règle 10 : directement, sans alias).

**Elle ne fait pas.**
- Aucune fonctionnalité nouvelle, aucun outil ajouté ni retiré, aucune famille ajoutée : **les dix familles restent
  dix** ; les noms des outils (`crm_card_move`…) ne changent pas, ils sont déjà en anglais.
- **Les codes d'erreur** (`famille_inconnue`, `action_inconnue`, `droit_invalide`, `issue_invalide`, `profil_introuvable`,
  `sub_requis`, `adresse_invalide`) restent : ils sont le lot 7 du plan, avec la table de traduction de la webapp.
- **Le geste `mcp_droits_poses` de `plateforme_journal` et les clés de son détail** (`nom`, `espace`, `avant`, `apres`)
  restent : ils sont le lot 2 (« Plateforme »). La valeur est une donnée stockée de `plateforme_journal`, pas du registre.
- **La table `mcp_prompts`, et `connector_instructions`** sont déjà conformes (migrations `0185` et `0200`).
- **Le code français** qui emploie ces contrats : identifiants du service Python, de la webapp, des scripts et des tests
  (`FAMILLES`, `EtatCompte.droits`, `FAMILLES_MCP`, `lireComptesMcp`…) **gardent leur nom français** (règle 9) ; seules
  changent les **valeurs** et les **chaînes de contrat** qu'ils portent.

**Connecteur MCP** (`CLAUDE.md`, « Toute fonctionnalité pose la question du connecteur MCP ») : c'est le connecteur lui-même
qu'on renomme. Les deux questions ne se posent pas : aucune fonctionnalité nouvelle, aucune famille nouvelle.

### 19.2 Les correspondances

**Tables** (règle 1 : pluriel, préfixées par l'objet parent) :

| Avant | Après | Contenu |
|---|---|---|
| `mcp_comptes` | `mcp_accounts` | les comptes vérifiés qui se sont connectés |
| `mcp_droits` | `mcp_grants` | la matrice : une ligne par case accordée |
| `mcp_journal` | `mcp_calls` | un appel d'outil par ligne, sans argument |

**Colonnes** (règle 2 ; une notion garde un seul nom) :

| Table | Avant | Après |
|---|---|---|
| `mcp_accounts` | `nom` | `name` |
| | `premiere_connexion` | `first_connected_at` |
| | `derniere_activite` | `last_active_at` |
| `mcp_grants` | `famille` | `family` |
| | `accorde_par` | `granted_by` |
| | `accorde_le` | `granted_at` |
| `mcp_calls` | `outil` | `tool` |
| | `issue` | `outcome` |
| | `duree_ms` | `duration_ms` |
| | `cree_le` | `created_at` |

`sub`, `email`, `workspace_id`, `action`, `id` sont déjà conformes. Les index, contraintes, clés étrangères et
déclencheurs prennent le nom de leur table : `mcp_grants_by_workspace`, `mcp_grants_family_check`,
`mcp_grants_action_check`, `mcp_calls_recent`, `mcp_calls_by_account`, `mcp_calls_outcome_check`,
`mcp_calls_duration_check`, `mcp_calls_tool_check`, `mcp_accounts_email_form`, `mcp_accounts_name_bounded`,
`mcp_calls_refuse_change`, `mcp_calls_refuse_truncate`.

**Valeurs** (règle 6) :

| Colonne | Avant → Après |
|---|---|
| `mcp_grants.family` | `structure` → `structure` ; `workflows` → `workflows` ; `affaires` → `cards` ; `contacts` → `contacts` ; `organizations` → `organizations` ; `budgets` → `budgets` ; `recettes` → `revenues` ; `temps` → `time` ; `objectifs` → `goals` ; `messagerie` → `mail` |
| `mcp_grants.action` | `consulter` → `read` ; `ajouter` → `create` ; `modifier` → `update` ; `supprimer` → `delete` |
| `mcp_calls.outcome` | `ok` → `ok` ; `refus_matrice` → `matrix_denied` ; `refus_crm` → `crm_denied` ; `erreur` → `error` ; `trop_volumineux` → `too_large` |

L'ordre des familles de la matrice (§6.1) et celui des actions ne changent pas : l'ordre des tableaux de `mcp_account` et
`mcp_set_grants` reste celui de la liste.

**Fonctions publiques** (règle 3 : un geste `<verbe>_<objet>`, une lecture par ce qu'elle rend) — paramètres et clés de la
réponse comprises :

| Avant | Après | Paramètres | Clés de la réponse |
|---|---|---|---|
| `mcp_autorise(p_ws, p_famille, p_action)` | `mcp_is_allowed(p_ws, p_family, p_action)` | `p_famille` → `p_family` | booléen |
| `mcp_inscrire_compte(p_sub, p_email, p_nom, p_superadmins_initiaux, p_admin_lelabs)` | `mcp_register_account(p_sub, p_email, p_name, p_initial_superadmins, p_admin_lelabs)` | `p_nom` → `p_name` ; `p_superadmins_initiaux` → `p_initial_superadmins` | `droits` → `grants` (nombre) ; `superadmin` inchangée |
| `mcp_etat_compte(p_sub, p_admin_lelabs)` | `mcp_account_state(p_sub, p_admin_lelabs)` | — | `droits` → `grants` ; chaque case : `workspace_id`, `family`, `action` ; `superadmin` |
| `mcp_journaliser(p_sub, p_outil, p_ws, p_issue, p_duree_ms)` | `mcp_log_call(p_sub, p_tool, p_ws, p_outcome, p_duration_ms)` | `p_outil` → `p_tool` ; `p_issue` → `p_outcome` ; `p_duree_ms` → `p_duration_ms` | — |
| `mcp_comptes_liste(p_limite)` | `mcp_list_accounts(p_limit)` | `p_limite` → `p_limit` | `nom` → `name` ; `premiere_connexion` → `first_connected_at` ; `derniere_activite` → `last_active_at` ; `espaces_ouverts` → `open_workspaces` ; `avec_profil` → `has_profile` |
| `mcp_compte(p_sub)` | `mcp_account(p_sub)` | — | `nom` → `name` ; `avec_profil` → `has_profile` ; `connecte` → `is_connected` ; `premiere_connexion` → `first_connected_at` ; `derniere_activite` → `last_active_at` ; `espaces` → `workspaces` (`slug`, `nom` → `name`, `role`, `droits` → `grants`) |
| `mcp_poser_droits(p_sub, p_ws, p_droits)` | `mcp_set_grants(p_sub, p_ws, p_grants)` | `p_droits` → `p_grants` | — |
| `mcp_journal_liste(p_sub, p_issue, p_avant, p_limite)` | `mcp_list_calls(p_sub, p_outcome, p_before, p_limit)` | `p_issue` → `p_outcome` ; `p_avant` → `p_before` ; `p_limite` → `p_limit` | `nom` → `name` ; `outil` → `tool` ; `espace_nom` → `workspace_name` ; `issue` → `outcome` ; `duree_ms` → `duration_ms` ; `cree_le` → `created_at` |

Les fonctions **ne gardent pas leur ancien nom** : aucun alias (décision 658, règle 10 ; aucun client externe n'appelle
PostgREST). Leurs privilèges sont repris à l'identique : `mcp_is_allowed` et les quatre fonctions d'administration à
`authenticated`, `mcp_register_account`, `mcp_account_state` et `mcp_log_call` à la seule clé de service.

**Autres objets qui lisent le registre**, repris par `create or replace` à l'identique, la référence seule changeant : la
fonction qui rend le dernier appel d'un utilisateur de la plateforme (`0093`, colonne `derniere_activite` de
`mcp_comptes`) et la purge des journaux (`0115`, `mcp_journal.cree_le`). Leur liste **exacte** se relève dans le
catalogue avant d'écrire la migration (§19.3, point 6) ; la clé de réponse `connecteur_derniere_activite` de la première
est celle d'une fonction `plateforme_*` : elle reste (lot 2).

### 19.3 La migration

Une migration ordinaire, **un seul fichier, une seule transaction**, au prochain numéro libre **après synchronisation**
(`docs/DAT.md` §3.2 bis). Ordre :

1. **Relevé et garde** : compter les lignes de `mcp_accounts`, de `mcp_grants` par (famille, action) et de `mcp_calls` par
   issue ; lever si une valeur sort des listes fermées actuelles (une case d'un état que la contrainte aurait dû refuser
   ne peut pas être convertie en silence).
2. **Retirer les trois contraintes `check` de valeurs** (famille, action, issue), puis `alter table … rename` pour les tables, les
   colonnes, les index, les contraintes restantes et les déclencheurs.
3. **Convertir les valeurs** de `mcp_grants` (`update`, cases confondues, sans collision possible : le renommage est une
   bijection) et de `mcp_calls`. **`mcp_calls` est tenue en ajout seul par déclencheur** (`0115`) : la conversion
   désactive ses deux déclencheurs (`alter table … disable trigger`), met à jour **uniquement** `outcome`, et les rétablit
   dans la même transaction ; la migration compare ensuite le nombre de lignes avant et après (égal) et ne laisse
   passer aucun ancien code. C'est la **seule** écriture permise sur le journal, un renommage de libellé sans changement
   de ligne ; elle est consignée au journal de la décision et au contrat de déploiement.
   **Les déclencheurs d'ajout seul portent le NOM de la colonne de date en argument** (`app.journal_refuse_change('cree_le', '')`, `0115`) : ils sont **reposés** avec leurs
   noms nouveaux (`mcp_calls_refuse_change`, `mcp_calls_refuse_truncate`) et l'argument `created_at` ; sans cela, l'exception de la purge d'un an lirait une colonne
   qui n'existe plus et le journal ne s'effacerait plus. **Le journal de la plateforme n'est pas touché** : le geste `mcp_droits_poses` et le détail des gestes déjà écrits
   (les paires famille/action d'avant et d'après, que l'écran ne fait que compter) gardent leurs mots anciens — lot 2.
4. **Reposer les trois contraintes** `check` avec les valeurs nouvelles (liste fermée, §6.1), dans la même transaction que la
   conversion : aucun instant où une valeur ancienne ou nouvelle manque de contrainte.
5. **Remplacer les huit fonctions** : `drop function` de l'ancien nom puis `create function` du nouveau (un paramètre ou une
   colonne de retour ne se renomme pas par `create or replace`), mêmes propriétaire (`postgres`), `security definer`,
   `search_path` vide, privilèges (`revoke … from public, anon, authenticated` puis `grant` au rôle voulu).
6. **Reprendre toute fonction ou vue dont le corps cite un ancien nom** (relevé au catalogue de la base de développement le 2026-11-26 : `public.plateforme_utilisateurs`,
   `app.purge_audit_logs`, et les huit fonctions du registre ; aucune vue) : le relevé se fait au catalogue,
   `pg_proc.prosrc ~ '\m(mcp_comptes|mcp_droits|mcp_journal|mcp_autorise|mcp_compte|…)\M'`, avant d'écrire la
   migration ; une référence par nom n'est pas suivie par `alter … rename`, elle casserait à l'exécution.
7. **Commentaires** (`comment on`) des tables, citant `INC-286` et cette section.
8. **`-- sans effet de types`** n'est pas permis : la migration porte les types, `webapp/src/lib/database.types.ts` est régénéré
   et son test de types (`database.types.test-d.ts`) suit (garde INC-165).

**Retour arrière** : une migration inverse, écrite **avec** la migration, **non appliquée**, hors du runner (`supabase/rollback/<numéro>_connecteur_mcp_anglais.inverse.sql`, même ordre, correspondances renversées, anciennes définitions des fonctions) et décrite dans
`docs/PROD_MIGRATIONS.md` ; la conversion des valeurs est une bijection, rien
n'est perdu. Elle suppose que le service `mcp` et la webapp précédents sont redéployés avec elle. **Sauvegarde** de la base
avant l'application en production (`CLAUDE.md` §9, §12).

### 19.4 Le service `mcp`, la webapp, le seed

- **`mcp/crm_mcp/politique.py`** : `FAMILLES` et `ACTIONS` portent les valeurs nouvelles ; les ~140 déclarations d'outils
  (`famille="affaires"` → `famille="cards"`, `action="consulter"` → `action="read"`…) suivent. Le journal d'appel
  (`audit.py`) écrit les issues nouvelles ; `registre.py` appelle les fonctions nouvelles avec les paramètres et lit les clés
  nouvelles. Le texte d'instructions donné aux assistants (`application.py`) cite les familles et actions **nouvelles**.
- **Webapp** : `plateforme.ts` (listes `FAMILLES_MCP`, `ACTIONS_MCP`, `ISSUES_MCP`, lecteurs des RPC, clés lues),
  `presentation-plateforme.ts` et `fr.ts` (les clés i18n suivent la valeur : `platform.mcp.family.cards`,
  `platform.mcp.action.read`, `platform.mcp.outcome.matrix_denied`) ; **les libellés affichés ne changent pas** : l'écran
  « Connecteur MCP » est identique à l'œil.
- **Seed** : `supabase/seed/apply-seed.sh` appelle `mcp_set_grants` avec les valeurs nouvelles ; le jeu de `docs/SPEC-seed.md`
  §21.4 et ses états (Camille `revenues:read` seule, etc.) sont inchangés en substance.
- **Tests, scripts, documents** : pgTAP `0085`, `0084`, `0087`, `0092`, `0111`, `0120` ; `scripts/verify-mcp.sh` ; E2E
  `connecteur-*.spec.ts`, `plateforme-mcp.spec.ts`, `connecteur-administration.spec.ts` ; pytest `mcp/tests` ; types générés ;
  `docs/SPEC-mcp.md` §6.1, §6.3, §7, §8.2, §9.2 et §11, `docs/SCHEMA.md` §9 quinquies, `docs/DAT.md`, `docs/SPEC-seed.md`,
  `docs/SPEC-plateforme.md`, `docs/SPEC-permissions-rls.md`, `CHANGELOG.md`. **Ne sont pas réécrits** : l'historique (`JOURNAL.md`, entrées de `BACKLOG.md` et de `INCONSISTENCY_REPORT.md`), les notes des migrations antérieures de `SCHEMA.md` et les
  spécifications d'unité écrites avant le lot (`SPEC-recettes`, `SPEC-organisations`, `SPEC-refus-404`, `SPEC-deplacement-track`…), qui racontent une migration datée : ils gardent la langue de leur époque ; les noms actuels sont ceux du §19.2.
- **`CLAUDE.md`** (« Spécificités du projet », la consigne du connecteur) cite « `recettes` », « `budgets` », `docs/SPEC-mcp.md`
  §6.1 : sa réécriture en anglais est **soumise au responsable** avec le lot ; **le fichier n'est pas modifié par la session
  qui porte l'unité sans son accord**.

### 19.5 Mise en œuvre sans casser la pile partagée

Base, `mcp`, webapp et seed se livrent **ensemble** (règle 10). Conséquence pour le travail en commun : une migration
appliquée à la base de développement partagée casse, pour toutes les sessions, tout ce qui n'a pas encore le code nouveau.
Donc :
- **la répétition se fait sur une copie jetable** de la base (`scripts/restore-drill.sh`, une base restaurée d'une
  sauvegarde du développement), jamais sur la base partagée : migration, conversion, pgTAP, types, API du registre ;
- **une seule poussée** pour la migration, le service, la webapp, le seed, les tests et les documents, après toutes les preuves
  de la copie ; aucune tranche poussée seule ;
- **l'application à la base partagée et la reconstruction de l'image `mcp`** se font dans une fenêtre annoncée aux sessions et
  sous le verrou de campagne, par la session qui porte l'unité, et **après** que la session de livraison l'a permis ;
- la livraison en production est un geste de la session de livraison : migration, image `mcp`, webapp, dans la même
  fenêtre, sur instruction du responsable (`docs/PROD_MIGRATIONS.md`).

### 19.6 Preuves

- **pgTAP** (nouveau fichier, `@verifies` `INC-286` lot 1) : les trois tables et leurs colonnes nouvelles ; **aucun ancien nom**
  (`to_regclass`, `pg_proc`, `information_schema.columns`, et le corps d'aucune fonction ne cite un ancien nom) ; les contraintes
  de famille, d'action et d'issue **refusent** une valeur ancienne et acceptent la nouvelle ; la matrice se lit à travers
  `mcp_is_allowed` avec les valeurs nouvelles, le refus d'une ancienne valeur levant `22023` ; les privilèges des huit
  fonctions (aucun accès pour `anon`, `authenticated` seulement où l'ancienne le permettait) ; le journal reste en ajout seul
  (`update` et `delete` refusés) et accepte `mcp_log_call` avec les issues nouvelles ; les fichiers pgTAP existants du
  connecteur, mis à jour, restent verts.
- **Preuve de la conversion**, sur la **copie jetable** où l'on a posé avant la migration des droits et des lignes de journal
  de **toutes** les valeurs anciennes : les comptes par valeur après la migration égalent ceux d'avant, via la table de
  correspondance ; aucun droit révoqué ; aucune ligne de journal perdue ; le relevé avant/après est consigné à
  `docs/JOURNAL.md`.
- **API** (`e2e/api`) : l'administration du connecteur par requête directe, avec les noms nouveaux ; **les anciens noms de
  fonction répondent 404**, et un compte non superadministrateur est refusé comme avant (`CLAUDE.md` §10).
- **pytest** unitaires et d'intégration du service (`mcp/tests`), avec un vrai client MCP contre la base : la matrice appliquée à la
  visibilité et à chaque appel avec les valeurs nouvelles, une issue de chaque sorte écrite au journal.
- **Vitest** de `plateforme.ts` et de la présentation ; types générés propres.
- **E2E** souris et clavier : l'onglet « Connecteur MCP » (matrice, comptes, journal et son filtre par issue), le parcours d'un
  compte superadministrateur, un compte « droits en attente » ; quatre paliers ; captures **observées** (l'apparence est
  inchangée : elles le montrent) ; `verify-mcp.sh`.
- **Rouge avant** : chaque test de nom ou de valeur nouveaux est écrit **avant** la migration et rouge contre l'ancien état.

### 19.7 Tranches

| Tranche | Contenu |
|---|---|
| **T1** | La migration (§19.3) et son inverse ; pgTAP ; la preuve de conversion sur la copie jetable ; types générés ; `docs/SCHEMA.md` |
| **T2** | Le service `mcp` : politique, registre, audit, instructions ; les tests pytest et d'intégration |
| **T3** | La webapp, le seed, les E2E et captures, `verify-mcp.sh`, les documents (§19.4), le contrat `docs/PROD_MIGRATIONS.md` ; l'unité passe `[P]` |

**Une seule poussée** pour T1 à T3 (§19.5) ; le découpage ordonne le travail, pas les commits poussés.
