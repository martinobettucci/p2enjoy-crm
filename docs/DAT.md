# Dossier d'architecture technique — P2Enjoy CRM

Document de référence de l'architecture. Toute évolution du schéma, des services déployés, des
fonctions backend ou des variables d'environnement met ce fichier à jour **dans le même
changement** que le code.

- Unité de backlog de référence : `CRM-000` (socle documentaire) — voir `docs/MASTER_PLAN.md`.
- Documents liés : `docs/SCHEMA.md`, `docs/SPEC-permissions-rls.md`,
  `docs/SPEC-workflow-engine.md`, `docs/SPEC-form-composer.md`, `docs/SPEC-mail-subsystem.md`,
  `docs/SPEC-edge-functions.md`, `docs/PROD_MIGRATIONS.md`.

---

## 1. Contexte et objectifs

P2Enjoy CRM est un outil interne de **maîtrise des ressources de l'entreprise** : le sigle se
lit *Company Resource Mastering*, et non *Customer Relationship Management* (`docs/JOURNAL.md`,
décision 637). Il doit permettre à une petite équipe d'organiser librement ses activités en
**Tracks** et **Channels**, de faire avancer des **Cards** — les affaires — dans des workflows
différents selon le canal, et de rattacher à chaque affaire les ressources qu'elle mobilise : la
correspondance email, les contacts, les coûts, le temps passé, les recettes.

**La gestion commerciale n'est qu'un sous-ensemble du périmètre.** Aucune hypothèse
d'architecture ne doit supposer qu'une affaire est une vente : un workflow est une donnée, et un
channel de production ou d'administration a le même statut qu'un channel de prospection. Les
noms hérités du premier périmètre — le rôle `business_developer`, `cards.amount` comme montant
du portefeuille pondéré par l'entonnoir — restent en place ; ils ne définissent pas le produit.

Contraintes structurantes :

- **Auto-hébergement.** Supabase self-hosted, pile entièrement dockerisée, aucun service cloud
  obligatoire en développement.
- **Règles métier côté base.** Les autorisations et les gardes de workflow sont appliquées en
  PostgreSQL, jamais uniquement dans l'interface.
- **Messagerie réelle.** Le développement utilise un vrai serveur IMAP/SMTP, pas une simulation.
- **Flexibilité de l'organisation.** L'arborescence Track/Channel et les workflows sont des
  données, pas du code.

## 2. Vue d'ensemble

```mermaid
flowchart LR
  Nav[Navigateur]

  subgraph Front["webapp — React 19 / Vite / TypeScript"]
    Auth[AuthProvider]
    Router[React Router]
    Views[Vues : Board, Card, Inbox, Réglages]
  end

  subgraph Supa["Supabase self-hosted"]
    Kong[Kong — passerelle]
    PostgREST[PostgREST — API REST]
    RT[Realtime]
    Storage[Storage]
    Edge[edge-runtime — fonctions Deno, dont l'échangeur de session]
    DB[(PostgreSQL 17 — RLS + RPC)]
  end

  subgraph Mail["mail-sync — Python"]
    Imap[imap_worker]
    Smtp[smtp_worker]
    IntApi[API interne]
  end

  Cron[pg_cron — relances, digest, purge RGPD]
  SSO[SSO LeLabs — oauth.lelabs.tech, seule identité]

  Nav -->|HTTPS| Front
  Nav -->|connexion PKCE| SSO
  Front -->|supabase-js| Kong
  Front -->|RPC / REST| Kong
  Front -->|code, poignée httpOnly| Kong
  Kong --> PostgREST
  Kong --> RT
  Kong --> Storage
  Kong --> Edge
  Edge --> DB
  Edge -->|échange du code, secret du client| SSO
  DB --> Cron
  PostgREST --> DB
  RT --> DB
  Storage --> S3[(S3 / MinIO)]

  Imap -->|service_role| DB
  Smtp -->|service_role| DB
  Cron -->|dans la base| DB
  Imap --> S3
  Front -->|test connexion, backfill| IntApi

  Imap <-->|IMAP| MX[Serveurs IMAP externes]
  Smtp -->|SMTP| MTA[Serveurs SMTP externes]
  Imap --> AV[ClamAV]
  Cron -->|SMTP transactionnel via mail_outbox| Smtp
```

## 3. Composants

### 3.1 `webapp` — interface

React 19 + Vite 8 + TypeScript + Tailwind 4. Responsabilités :

- Connexion par le **seul SSO LeLabs** (`CRM-092`, `docs/SPEC-session-sso.md` §4 et §8) : la webapp
  mène l'aller PKCE jusqu'au code, puis le remet à l'échangeur de session par un chemin relatif. Elle
  ne garde qu'un **jeton interne en mémoire**, remis à `supabase-js` par son option `accessToken` et
  poussé au temps réel avant tout abonnement ; le navigateur ne porte que la poignée de session, en
  cookie `httpOnly`. Aucun jeton dans `sessionStorage` ni `localStorage`. Remplace la session d'onglet
  de `CRM-009` et l'échange d'`id_token` de `CRM-091`.
- Lecture des données par PostgREST, **écritures métier par RPC** lorsqu'une règle doit être
  appliquée (transition de card, copie de workflow, envoi d'email).
- Abonnements Realtime pour les commentaires, les déplacements de cards et les notifications.
  **LIVRÉ POUR LES SEULS COMMENTAIRES depuis `CRM-043`**, et par un mécanisme qu'aucun document ne
  nommait : une table n'est diffusée que si elle appartient à la publication `supabase_realtime`.
  MESURÉ le 2026-08-05 avant `CRM-043` : cette publication ne portait **aucune** table, et cette
  ligne annonçait donc depuis le socle documentaire un flux que rien ne branchait.
  `public.card_comments` y est ajoutée par la migration 15, et reste **la seule** : `public.notifications`,
  livrée par `CRM-064` tranche 2, n'y est PAS ajoutée tant qu'aucun écran ne l'écoute — sa
  tranche 3 l'y ajoutera dans le même changement que l'abonnement. Les cards restent dues par leur
  unité. `realtime.apply_rls` évalue la politique `SELECT` de la table
  pour chaque abonné : **le temps réel est une surface d'autorisation**, et se prouve comme telle
  (`docs/SPEC-cards.md` §13.9).
- Aucune règle d'autorisation propre : l'interface masque ce que le backend refuserait, mais le
  refus fait toujours autorité.
- **Le rendu du HTML d'un courrier** (`CRM-140`, `docs/SPEC-mail-subsystem.md` §30, décisions 881 et 918). Le HTML d'un
  expéditeur n'atteint jamais le DOM de l'application. Trois barrières indépendantes le confinent :
  1. **le bac à sable** : un `<iframe srcdoc>` sans `allow-scripts` ni `allow-same-origin`. Aucun script ne s'exécute, et
     l'origine opaque retire au courrier cookies, stockage et jeton de session ; seuls `allow-popups` et
     `allow-popups-to-escape-sandbox` laissent un lien ouvrir un onglet ordinaire ;
  2. **la politique de contenu** posée en tête du document servi : `default-src 'none'`, des images `data:` seules tant
     que « Afficher les images » n'a pas été choisi, puis `https:` et `http:` pour ce seul message. Une image distante
     est donc bloquée avant sa requête, et le pistage à l'ouverture avec elle ;
  3. **le nettoyage** par DOMPurify, dans le navigateur, au moment de l'affichage, sans rien réécrire en base. Il retire
     scripts, formulaires, `meta`, `base`, cadres, SVG et gestionnaires `on*`, réécrit chaque lien en
     `target="_blank" rel="noopener noreferrer"` et déplace les images distantes hors de `src`.
  Les images intégrées (`cid:`) sont lues sous la session par la politique de stockage `0029` (pièce saine, message
  lisible), puis posées en `data:` au type forcé. La colonne `mail_attachments.content_id` (migration `0179`) les
  relie au corps. Le choix « Afficher les images » ne vit que dans l'état de l'écran : rien n'est stocké sur l'appareil
  (`CLAUDE.md` §11).

Découpage prévu : `src/lib` (client Supabase, types générés, helpers), `src/features/<domaine>`
(board, card, inbox, workflow, réglages), `src/components/ui` (composants du design system),
`src/routes`.

**Livré à ce jour** (`CRM-006` puis `CRM-007`, `docs/SPEC-webapp.md`) :

- `src/lib/database.types.ts` — les types dérivés du schéma, **générés et versionnés** ;
  `npm run types:check` prouve qu'ils n'ont pas dérivé du schéma réellement migré ;
- `src/lib/supabase.ts` — le client, typé par ce schéma, qui lit le jeton interne tenu en mémoire
  par `src/lib/session.ts` (`CRM-092`, `docs/SPEC-session-sso.md` §8.2) ; aucun jeton sur
  l'appareil ;
- `src/lib/async.ts`, `src/lib/workspaces.ts`, `src/lib/tracks.ts`, `src/lib/channels.ts` — un type
  somme unique pour tout chargement, et les lectures que l'application effectue : le contexte
  d'espace de travail pour l'en-tête, les tracks pour la barre latérale (`CRM-020`), et — sur la
  route d'un track — sa résolution par slug puis ses channels pour la barre d'onglets (`CRM-021`).
  Ces deux dernières sont **séquentielles**, la seconde ayant besoin de l'identifiant que la
  première rapporte, et la seconde n'est pas émise lorsque le track n'est pas consenti.
  `channels.ts` porte aussi `projeterChannels`, qui transpose un état *de contenu de track* en état
  *de channels* : elle est partagée depuis que **deux** routes portent un track courant — celle
  d'un track et celle d'une card (`CRM-037`, `docs/SPEC-channels.md` §5.4) —, et non recopiée dans
  chacune ;
- `src/app/RouteTrack.tsx` — la route `/tracks/:slugTrack[/:slugChannel]`, hors de la table
  statique de `routes.tsx` : son titre est une **donnée** (le nom du track) et non une clé de
  traduction, et son contenu dépend de paramètres d'URL. Depuis `CRM-041`, elle rend le **board**
  du channel ouvert, et détient l'état de ses cards — le déplacement optimiste et son retour
  arrière remplacent la liste entière, qu'un état interne au board perdrait à chaque rechargement.
  Depuis `CRM-042`, la **même** route porte la seconde lecture d'un channel, la vue liste, montée
  sur `/tracks/:slugTrack/:slugChannel/liste` : même coquille, même résolution de track, seule la
  zone principale change. La bascule entre les deux vues est rendue **au-dessus** des deux, pour
  rester atteignable pendant un chargement, sur un état vide et sur un état d'erreur ;
- `src/lib/valeur-renseignee.ts` — « renseigné » au sens de `docs/SPEC-form-composer.md` §6.6, et
  le **tableau de cas partagé** du §4.3. Seul dans son fichier, sans React ni DOM : la preuve d'API
  appartient à un autre projet TypeScript et doit pouvoir l'importer plutôt que le recopier
  (`CRM-037`) ;
- `src/lib/formulaire.ts` — la composition du formulaire d'une étape : champs du workflow, règles
  de l'étape courante, valeurs de la card, réparties dans les trois destinations du §4.2. Les
  quatre lectures qui suivent la card sont **parallèles**, ne dépendant que d'elle (`CRM-037`) ;
- `src/app/FormulaireCard.tsx` — le rendu de ce modèle, sans aucune règle de visibilité dans le
  JSX, et `src/app/RouteCard.tsx` — la route `/tracks/:slugTrack/:slugChannel/cards/:idCard`, seul
  hôte possible du formulaire. Aucune écriture de réponse n'est livrée dans cette fiche ; les
  contrôles sont donc indisponibles et le disent (`CRM-037`). Cette route porte
  **deux chargements indépendants** : la card et son formulaire d'un côté, le track porteur et ses
  channels de l'autre, pour que la barre d'onglets soit celle du §4 du design system
  (`docs/SPEC-form-composer.md` §4.6 bis) ;
- `src/lib/colonnes-board.ts` — les quatre chaînes `select` du board, **seules dans leur fichier et
  sans aucun import**. Même motif que `valeur-renseignee.ts` : la preuve d'API appartient à un autre
  projet TypeScript, qui n'a ni `vite/client` ni les types du DOM, et doit pouvoir les importer
  plutôt que les recopier — un test qui redéclarerait sa requête prouverait qu'une requête
  quelconque fonctionne, pas que celle du produit fonctionne (`CRM-041`) ;
- `src/lib/board.ts` — la composition du board : colonnes à partir des **étapes** et non des cards,
  ordre, cumuls par devise, ancienneté dans l'étape, index des transitions atteignables,
  classification des sept refus de `move_card`, et l'appel de cette garde — seul chemin d'écriture
  de l'étape d'une affaire. Les **quatre** lectures sont parallèles, ne dépendant que du channel et
  de son workflow (`CRM-041`, `docs/SPEC-workflow-engine.md` §7.2) ;
- `src/app/Board.tsx` — le rendu de ce modèle : colonnes, cartes, glisser-déposer natif HTML5, menu
  des transitions déclarées, saisie du motif exigé, retour arrière après refus. Aucune règle n'y
  vit : le composant décide de l'apparence et du geste, jamais de ce qui est permis (`CRM-041`) ;
- `src/lib/colonnes-liste.ts` — les colonnes de la page de la vue liste, son **pas de pagination**
  et le code du `416`, seuls dans leur fichier et **sans aucun import**, pour le motif de
  `colonnes-board.ts` (`CRM-042`) ;
- `src/lib/liste-cards.ts` — la composition de la vue liste : clôture des quatre clés de tri,
  **ordre total** terminé par la clé primaire, repli des paramètres d'adresse, bornage du rang de
  page, découpage en pages, classification du `416` de PostgREST, et la lecture paginée. Elle
  **importe** la lecture des étapes du board plutôt que de la réécrire. **Deux** requêtes, non
  quatre : la liste n'offre aucun déplacement, donc ni transitions ni champs à lire (`CRM-042`,
  `docs/SPEC-cards.md` §12.3) ;
- `src/app/ListeCards.tsx` — le rendu de ce modèle : tableau sémantique, tri par en-tête avec
  `aria-sort`, filtres par étape et par recherche plein texte, pagination, et la bascule
  board ↔ liste. Aucune règle n'y vit, et **aucun chemin d'écriture** n'y est ouvert : la liste
  lit (`CRM-042`) ;
- `src/lib/creer-affaire.ts` et `src/app/NouvelleAffaire.tsx` (`CRM-095`, `docs/SPEC-cards.md` §18) —
  le **seul chemin de création d'une affaire**. L'écran appelle `public.creer_affaire` (migration 81,
  `SECURITY INVOKER`) avec le channel et le titre, et la base choisit l'étape initiale et applique
  `cards_insertion` ; l'écran ne calcule aucun droit et traduit quatre refus. Le même module sert les
  trois points d'entrée — la barre du board, la barre de filtres de la vue liste, la colonne initiale
  vide — : la vue liste **reçoit** la commande et le formulaire de sa zone (`RouteTrack.tsx`) et reste
  sans chemin d'écriture propre. Le guide lit la destination de son étape « affaire », le premier
  channel vivant (`lireBoardAffaire`, `src/lib/demarrage.ts`) ; **contrainte de PostgREST mesurée** : un
  tri sur une colonne d'une ressource embarquée exige que cette colonne soit sélectionnée, sans quoi
  la requête rend `400` ;
- `src/app/FormulaireChannel.tsx`, `src/app/NouveauChannelTrack.tsx` et `src/lib/nouveau-channel.ts` (`CRM-100`,
  `docs/SPEC-administration-arborescence.md` §13) — « Nouveau channel » dans la barre d'onglets d'un track, et
  l'aller-retour vers l'éditeur de workflows. Le formulaire de channel est **un seul composant**, importé par
  l'arborescence et par la vue du track ; ses éléments (champ, alerte, traduction des refus) vivent dans
  `src/app/ElementsFormulaireAdmin.tsx`. **Le formulaire ouvert et son brouillon sont des paramètres d'adresse**
  (`nouveau-channel`, `nc-*` ; `creer`, `track`, `retour`, `workflow-cree` côté éditeur), composés et lus par le seul
  module `nouveau-channel.ts` : l'aller-retour, un rechargement et le bouton « Précédent » les conservent, et rien
  n'est écrit dans un stockage du navigateur (`CLAUDE.md` §11). L'adresse de retour est **validée par liste
  blanche** — chemin relatif, l'un des deux écrans hôtes, formulaire ouvert — : l'éditeur n'est pas une redirection
  ouverte. Aucune écriture nouvelle : `creerChannel` et `creerWorkflow` sous les politiques existantes.
  **Compromis** : le brouillon (nom, identifiant, description d'un channel) entre dans l'historique du navigateur
  comme toute adresse ;
- `src/app/EnTeteWorkflow.tsx` et `src/lib/entete-workflow.ts`, `src/app/PanneauChangementWorkflow.tsx` et
  `src/lib/changement-workflow-channel.ts` (`CRM-118` T1.b, `docs/SPEC-workflow-engine.md` §7 quinquies) — l'en-tête du
  workflow choisi dans l'éditeur (renommer par `PATCH workflows`, définir par défaut par `public.set_default_workflow`,
  copier par `public.copy_workflow_to_track`, archiver et rétablir par `PATCH archived_at`) et le panneau « Changer de
  workflow » de l'arborescence (`public.change_channel_workflow`, mapping explicite, perte consentie). **Les gardes sont
  en base** (migration `0130`) : un défaut seulement global, posé en une transaction ; l'archivage d'un workflow employé
  ou par défaut refusé par un déclencheur. L'écran ne rend pas une commande vouée au refus d'après la ligne lue, traduit
  chaque refus par un dictionnaire fermé, et ne propose la perte des réponses qu'après le refus
  `field_values_would_be_lost` qui la mesure. Le `23503` du formulaire de channel sur un channel occupé est reconnu au
  nom de sa clé (`reclasserChannelOccupe`) et renvoie à « Changer de workflow ». Aucune dépendance nouvelle.
- `src/app/Temps.tsx`, `src/app/SaisieTemps.tsx`, `src/lib/temps.ts` et `src/lib/saisie-temps.ts` (`CRM-098`,
  `docs/SPEC-temps.md` §7) — l'écran « Temps » et sa matrice de la semaine. `temps.ts` est pur (unités, semaine du
  lundi, mode d'une journée, lignes de la matrice) ; `saisie-temps.ts` lit et écrit `time_entries` sans rejouer
  aucune règle — le plafond, la cible lisible et qui saisit pour qui sont tenus par la migration `0087`. **La semaine
  affichée est un paramètre d'adresse** (`semaine`, le lundi) ; la personne pour qui un administrateur saisit ne l'est
  pas : elle revient à soi au rechargement, pour qu'aucune adresse partagée ne fasse saisir au nom d'un autre ;
- `src/app/RapportTemps.tsx`, `src/app/ReglagesCoutPersonnel.tsx`, `src/app/SeriePersonnel.tsx`,
  `src/lib/rapport-temps.ts` et `src/lib/cout-personnel.ts` (`CRM-098` T3, `docs/SPEC-temps.md` §7.3 à §7.5) — le rapport
  mensuel, les versions de coût et la série « Personnel » (écran de coûts du track, fiche d'une affaire). Tous lisent
  `public.valued_time` : **la valorisation n'a qu'une écriture, en base**, et l'interface ne calcule aucun montant —
  elle regroupe, nomme et additionne par devise ce que la fonction rend, sans jamais changer un `null` en zéro ;
- `src/app/ReelsLigne.tsx` et `src/lib/reels-ligne.ts` (`CRM-099`, `docs/SPEC-costs.md` §2.3 bis) — les réels d'une
  ligne de coût et la case « Soldé », dans la fiche d'une affaire ; l'onglet « À saisir » (`CoutsASaisir.tsx`,
  `couts-a-saisir.ts`) ajoute un réel et solde. **Le réel d'une ligne n'a qu'une écriture, en base** : la somme des
  réels, tenue par déclencheur ; l'interface affiche ce que la base relit, jamais une addition faite de son côté ;
- **L'inbox d'un espace** (`CRM-161` T1, `docs/SPEC-mail-subsystem.md` §35, `docs/SPEC-espace-courant.md` §7) — les lectures
  de l'inbox **prennent l'espace et n'en rendent pas d'autre** : `inbox_messages`, `inbox_hidden_counts` et
  `inbox_arborescence` exigent `p_workspace_id` (`workspace_required`), la portée des actions groupées exige `workspace_id`,
  l'outbox, les mails préparés et l'état de la messagerie portent `workspace_id=eq.` ; `inbox_unread_by_workspace` compte
  les non-lus de chaque espace. La webapp passe `ContexteEspace.idWorkspace` et **attend** tant qu'il n'est pas lu.
  **Compromis** : la RLS reste la règle d'accès, inchangée ; le cloisonnement est une restriction de la lecture, prouvée
  par requête directe (pgTAP `0182`, `e2e/api/inbox-espace.spec.ts`), non une politique nouvelle — une politique par
  espace courant exigerait que la base connaisse l'onglet, ce qu'elle ne peut pas ;
- **L'espace en tête du chemin** (`CRM-161` T2.a, `docs/SPEC-espace-courant.md` §15) — les pages d'un espace sont routées
  sous `/:slugEspace/` ; la coquille tire l'espace courant de l'adresse, ou, sur une page globale, d'une **variable de
  module** (`src/lib/espace-onglet.ts`) propre à l'onglet et perdue au rechargement ; les écrans d'un espace importent
  `LienEspace` et `useNaviguerEspace` (`src/app/LienEspace.tsx`), qui préfixent les seuls chemins d'espace ; les anciennes
  adresses ont leurs routes (`RedirectionAncienneAdresse`), qui lisent l'espace de la ressource sous la RLS puis remplacent
  l'adresse. **Compromis** : une redirection coûte une lecture et un rendu de plus, mais aucun lien déjà envoyé ne casse ; les
  slugs réservés (`0196`) écartent toute ambiguïté entre un espace et une route globale ;
- `src/app/ContexteEspace.tsx`, `src/app/GuideFlottant.tsx`, et le signal `p2enjoy:workflow-de-depart`
  de `src/lib/demarrage.ts` (`CRM-094`, `docs/SPEC-onboarding.md` §10) — la coquille lit **une fois**
  l'espace courant et le rôle que la base y rend (`mon_role_espace`), et les passe par un contexte au
  guide flottant, monté au bas de la zone principale ; ce rôle décide d'un **affichage**, jamais d'un
  droit. Le geste du workflow de départ émet un **événement d'interface nommé**, auquel l'éditeur de
  workflows, le catalogue et le formulaire de channel ouvert s'abonnent pour se relire eux-mêmes.
  **Compromis** : un contrat entre écrans que rien ne vérifie à la compilation — tout écran qui
  viendrait à lire les workflows ou le catalogue doit s'abonner, règle écrite au §10.3 —, préféré au
  remontage de la page, qui perdait une saisie en cours (décision 607). **Constat structurant** : les
  routes de réglages rendent la même coquille au même endroit, et React la **garde** d'une page à
  l'autre ; ce qu'elle lit à son montage ne se relit donc pas en changeant de page — corrigé pour le
  guide, qui relance sa mesure quand l'adresse change, et pour la barre latérale par le même patron :
  les écritures de track émettent `p2enjoy:tracks-modifies`, et la coquille relit ses tracks sans
  squelette (`src/lib/tracks.ts`, INC-254, décision 608, `docs/SPEC-webapp.md` §6.3 bis) ;
- `src/app/presentation-tracks.ts` — la correspondance jeton de couleur → classes et nom d'icône →
  composant Lucide, à un seul endroit, avec ses replis documentés ;
- `src/app/`, `src/components/ui/`, `src/i18n/`, `src/styles/tokens.css` — la coquille, les
  composants du design system, le dictionnaire, et les jetons ;
- `webapp/Dockerfile` et le service `webapp` de l'overlay de développement — Vite sur
  `node:24-alpine`, seul endroit où le prérequis Node du dépôt est réellement exercé.

Le build de production est produit **sur l'hôte** par `npm run build` et servi par Caddy : aucune
image de production n'est fabriquée pour des fichiers statiques.

Reste dû dans l'état documentaire présent : le reste du métier — `CRM-051` et suivantes.

**Conséquence structurante, révisée par `CRM-011` puis `CRM-022`.** La webapp restaure la session
avant toute lecture. Un anonyme garde les vrais états vides ; un membre lit ses données métier,
son workspace, ses memberships et les profils de son équipe. Le contexte et les personnes sont
donc nommés sans qu'aucun droit soit calculé côté navigateur.

**Choix structurant, mesuré :** les espaces de noms de Tailwind sont remis à zéro dans
`tokens.css`, de sorte qu'une couleur ou un espacement hors design system **n'existe pas** comme
classe. Le corollaire est qu'une classe dont le jeton manque n'est pas engendrée, en silence ; un
contrôle du harnais vérifie donc que chaque classe citée existe dans le CSS produit
(`docs/DESIGN_SYSTEM.md` §11).

Ces types décrivent le schéma, **jamais les droits** : une table en refus par défaut se type
exactement comme une table ouverte. L'interface ne peut donc déduire aucune autorisation d'un
type, ce qui est cohérent avec le principe ci-dessus — le refus fait toujours autorité côté
backend.

### 3.2 `db` — PostgreSQL 17

Source de vérité du produit. Contient :

- le schéma applicatif (voir `docs/SCHEMA.md`) ;
- les politiques **RLS** de chaque table ;
- les fonctions `SECURITY DEFINER` d'autorisation (`app.is_workspace_admin`,
  `app.can_read_channel`, `app.can_write_channel`, …) ;
- les RPC métier (`move_card`, `move_card_to_channel`, `copy_workflow_to_track`, `queue_outbound_email`, …) ;
- les triggers d'audit et de timeline (`card_events`).

Les migrations sont appliquées au démarrage par le conteneur `migrations-runner`, qui rejoue en
ordre lexicographique les fichiers de `supabase/migrations/`, une transaction par fichier, en
s'arrêtant à la première erreur. Il démarre après `storage`, dont le schéma (`storage.buckets`,
référencé par `CRM-054` depuis la migration 24) n'existe qu'une fois la migration interne du service
jouée ; il n'attend plus GoTrue, retiré par `CRM-092` T6 — les tables du schéma `auth` que référencent
les migrations d'amorçage viennent de l'image de la base, et la migration 74 y pose les fonctions de
lecture du jeton ;
`rest` attend à son tour que `migrations-runner` se soit terminé avec succès. **Cet ordre casse un
cycle mesuré** (`docs/JOURNAL.md` décision 342) : `storage` ne dépend plus de `rest` au démarrage —
sa propre migration ne parle qu'à `db`, et `POSTGREST_URL` ne sert qu'aux requêtes proxy, bien après
le démarrage —, faute de quoi `migrations-runner` → `storage` → `rest` → `migrations-runner`
formait un verrou que Compose refuse même de tenter sur un volume neuf.

Le rôle par défaut reste `postgres`. Une migration qui doit administrer un objet détenu par
Supabase peut porter `-- @migration-role: supabase_admin` ; le runner n'autorise **que** ce rôle
explicite et refuse tout autre marqueur. **Cinq fichiers le portent, nommés par une liste close** que
`scripts/verify-scripts.sh` éprouve avec le choix et son refus : `0018_pg_cron.sql`, qui ferme les ACL de
l'extension sous leur propriétaire puis exécute `SET ROLE postgres` avant de créer les objets applicatifs et le job ;
`0074_revendications_du_jeton.sql`, qui redéfinit `auth.uid()` et ses sœurs ; et `0029`, `0107` et `0127`, qui ne
posent que des politiques de `storage.objects`, derrière une garde `current_user`.
*Révisé le 2026-11-06 (INC-347, décision 865).* Le motif de ces trois dernières — « `postgres` ne peut pas créer de
politique sur `storage.objects` », mesuré le 2026-08-11 — **n'est plus vrai** : sur l'image épinglée
`supabase/postgres:17.6.1.136`, `supautils.policy_grants` l'accorde à `postgres`, mesuré en transaction annulée. Elles
restent marquées, appliquées en production et figées par leur empreinte ; **toute nouvelle politique de Storage s'écrit
sous `postgres`, sans marqueur**, et la liste close ne s'allonge plus pour elle.

En production, ce chemin est **désactivé par défaut** par `APPLY_MIGRATIONS=false` : le conteneur se
contente de renvoyer vers `docs/PROD_MIGRATIONS.md` et se termine avec le code `0`. **Décision 489,
2026-08-20** : il devient activable pour la durée d'une **fenêtre de maintenance**, par le geste
explicite `./runProd.sh --migrate`, qui surcharge la variable pour cette seule invocation et ne
réécrit jamais le fichier d'environnement. L'invariant reste donc qu'un lancement ordinaire, un
redémarrage d'hôte ou le redéploiement d'un service **ne migrent rien**. Le geste est porté par
l'unité `CRM-087`, désormais **livrée** : le script exige la confirmation que l'instantané de VM
est pris (« oui » demandé au terminal, `--instantane-verifie` hors terminal) et force la
recréation du `migrations-runner` — conteneur à usage unique, `restart: "no"`, que Compose ne
relancerait pas autrement. La voie manuelle du §3.3 du contrat de déploiement reste disponible
pour appliquer une migration isolée hors fenêtre.

**Le rechargement du cache de schéma de PostgREST appartient au runner, et non aux migrations.**
MESURÉ le 2026-08-20 : 18 des 52 migrations se terminent par `notify pgrst, 'reload schema'`, les 34
autres non. L'écart est invisible en développement — `rest` attend la fin du runner — et visible en
production dès qu'on applique sur une pile en marche, une table neuve répondant `404` jusqu'au
redémarrage suivant. `apply-migrations.sh` émet la notification **une fois, par le runner, après un
passage réussi** — la propriété cesse alors de dépendre de ce que chaque migration a pensé à écrire.
`scripts/verify-scripts.sh` éprouve ce comportement, et prouve qu'un échec en cours de répertoire
n'émet aucune notification et n'annonce aucun succès.

**Le runner tient un registre des migrations appliquées** depuis `CRM-096` (§3.2 bis, décision 616,
qui remplace la décision 20) : il n'applique que les fichiers absents du registre, et adopte une base
qui n'en a pas en rejouant tout le répertoire. **Toute migration du dépôt reste idempotente** : l'adoption
et les harnais qui restaurent par le runner (`docs/SPEC-test-harness.md` §3.5) rejouent encore le
répertoire entier. Une migration qui échouerait au rejeu bloquerait l'adoption, et `rest` avec elle ;
`scripts/verify-migrations.sh` le vérifie.

**Révisé le 2026-10-24 (décision 675, INC-289).** Le répertoire ne se rejoue plus en entier sur une base **déjà
peuplée** : un retrait de colonne ou un changement de signature rend les fichiers antérieurs non rejouables, et un
fichier appliqué ne se corrige jamais. L'invariant devient : **une base NEUVE se construit en appliquant le répertoire
dans l'ordre**, et **chaque fichier se rejoue sans erreur sur l'état qu'il vient de produire** (idempotence locale).
Un harnais qui dégrade la structure restaure la base de développement en la **reconstruisant**, non en rejouant le
répertoire sur elle (`docs/SPEC-test-harness.md` §3.5). L'adoption sur base peuplée, qui ne concerne que des bases
antérieures à `CRM-096`, n'est plus éprouvée.

**Une table naît en refus.** Toute table métier créée par une migration active RLS dans la même
migration. Tant que ses politiques ne sont pas livrées, elle ne retourne aucune ligne et refuse
toute écriture. Les privilèges de table sont posés explicitement, sans s'en remettre aux
privilèges par défaut de l'image : `SELECT` est accordé à `anon` et `authenticated` afin qu'un
refus de lecture se manifeste par zéro ligne et non par une erreur de privilège
(`docs/SPEC-permissions-rls.md` §7).

#### 3.2 bis Le registre des migrations — `CRM-096`, décision 616

*Spécifié le 2026-09-30, livré le même jour en développement (T1 à T3) ; en production à la fenêtre de la
tranche T4 — une livraison sans `--migrate` dépose le runner dans la cellule sans l'exécuter.* Motif : INC-264 — la production rejoue les 81
fichiers à chaque fenêtre, et huit incidents consignés viennent de ce rejeu.

**La table.** `app.applied_migrations` (`docs/SCHEMA.md` §8) — née `app.migrations_appliquees` de la migration `0082`, renommée par la `0214` (`INC-286` lot 5) :
une ligne par fichier appliqué — son nom, l'**empreinte SHA-256** de son contenu, la date, et le mode
d'inscription (`application` ou `adoption`). Aucun rôle de l'API n'y accède ; le schéma `app` n'est pas
exposé par PostgREST.

**Le passage du runner**, dans cet ordre, avant d'appliquer quoi que ce soit :

1. **Contrôle des fichiers inscrits.** Chaque ligne du registre doit désigner un fichier présent, de
   même empreinte. Un fichier inscrit **modifié** ou **absent** arrête le passage : code non nul, le
   fichier et le motif nommés, rien d'appliqué, aucun `notify`. Une base porte ce que ses fichiers
   disaient au moment de leur application ; les réécrire après coup la ferait diverger du dépôt
   sans que rien ne le dise.
2. **Contrôle de l'ordre.** Un fichier non inscrit dont le nom précède celui du dernier fichier inscrit
   arrête le passage de la même façon : une migration insérée dans le passé s'appliquerait après
   celles qu'elle devait précéder.
3. **Application du delta.** Chaque fichier non inscrit est appliqué, en ordre lexicographique, dans
   **une seule transaction avec son inscription** (mode `application`) : il est appliqué et inscrit,
   ou ni l'un ni l'autre. Le premier échec arrête le passage.
4. **Rechargement du cache** de PostgREST, une fois, après un passage réussi — inchangé (`CRM-087`).

**L'adoption.** Tant que la table n'existe pas, ou qu'elle est **vide** — une base antérieure à
`CRM-096`, une base neuve, ou une base qui a reçu la `0082` avant le runner qui la lit —, le passage est
une adoption : le runner rejoue **tout** le répertoire comme avant `CRM-096`, ce que l'idempotence de chaque
fichier rend sûr, puis, le rejeu réussi, inscrit **d'un seul geste**, en mode `adoption`, tous les fichiers
rejoués. Un échec pendant le rejeu n'inscrit rien : le passage suivant recommence l'adoption. Le passage
d'après n'applique plus que les fichiers absents du registre.

**Le registre à un seul nom — `INC-286` lot 5, tranche 5c (décisions 1087, 1088 et 1108).** `app.migrations_appliquees` (colonnes `fichier`, `empreinte`, `inscrite_le`) est devenu `app.applied_migrations` (`file`, `fingerprint`, `registered_at`) par la migration `0214` (`docs/SPEC-session-sso.md` §17.4), livrée en trois temps : un runner qui servait les **deux** noms (tranche 5a), la `0214` (tranche 5b), puis le retrait du repli (tranche 5c). **Depuis la tranche 5c, le runner ne connaît que `app.applied_migrations`** : il y lit les fichiers inscrits et y inscrit, dans la même transaction que la migration (`psql --single-transaction`). **Un seul cas nomme encore l'ancien nom : un refus.** Une base où `app.migrations_appliquees` existe **sans** `app.applied_migrations` n'a pas reçu la `0214` ; le runner la **refuse avant tout**, sans rien appliquer, plutôt que de la prendre pour un registre « absent » et de l'**adopter** — un rejeu complet des fichiers sur une base peuplée (le message dit d'appliquer d'abord la `0214` avec le runner de la tranche 5b, ou de reconstruire une base de développement). **Les deux noms ensemble ne sont pas un refus** : le registre est le nouveau ; l'autre table est un reste vide — le rejeu de la `0082` par une adoption la recrée — qui ne gouverne rien. « Registre absent ou vide » ne porte que sur `app.applied_migrations`. Aucun alias durable (§12 bis règle 10). Preuve : `scripts/verify-registre-migrations.sh` (22 contrôles, dont le refus de l'ancien nom seul, sa dégradation, et le « rouge avant » : avec le runner de la tranche 5a le harnais rend 5 anomalies) ; le vrai répertoire (211 fichiers) rejoué contre un registre aux empreintes réelles : « 0 à appliquer » après la `0214`, refus avant elle.

**Une migration n'ouvre ni ne ferme de transaction — INC-318, spécifié le 2026-11-25 avant le code.** Le runner applique un fichier **et** son inscription dans UNE transaction (`psql --single-transaction`). Un fichier qui porte son propre `begin;` … `commit;` de premier niveau ferme cette
transaction avant l'inscription : psql dit « there is already a transaction in progress » puis « there is no transaction in progress », et l'inscription se fait dans une transaction à elle — la garantie « appliquée, donc inscrite » ne tient plus, et un échec de l'inscription laisserait une migration appliquée que le passage suivant rejouerait.
**Onze fichiers** sont dans ce cas, tous inscrits : `0034` à `0043` et `0116`. **La règle.** Le runner **refuse** (code non nul, le fichier et le motif nommés, rien d'appliqué) tout fichier dont une ligne est, à elle seule, un `begin;`, un `begin transaction;`, un `start transaction;`, un `commit;` ou un `rollback;`, **sauf** les onze de la liste fermée `MIGRATIONS_AVEC_TRANSACTION_PROPRE` ;
aucun nouveau fichier n'y entre. La liste porte des NOMS : les onze fichiers sont inscrits en production et ne se rejouent que dans une adoption, où ils passent comme avant. Le motif ne cherche que la ligne qui est, à elle seule, l'instruction (`^\s*(begin(\s+transaction)?|commit|start\s+transaction|rollback)\s*;`) : un `begin` de bloc PL/pgSQL n'a pas de point-virgule, et le `end;` qui le ferme n'est pas dans la liste — la première version du motif, qui l'incluait, nommait 170 fichiers.
**Mesuré** : sur les 204 fichiers du dépôt, ce motif nomme exactement les onze. **Effet sur la production** : aucun tant qu'aucun fichier nouveau ne porte de transaction ; le garde est dans l'image du runner, livrée avec le lot, et ne s'exerce que sur un fichier à appliquer. Preuve : `scripts/verify-migrations.sh --runner-seul` (9 contrôles, sans base) ; livré le 2026-11-25 dans `apply-migrations.sh` (contrat §2.86).

**Ce qui change pour qui écrit une migration.** Une migration appliquée n'est plus jamais modifiée : sa
correction est une migration nouvelle. En développement, modifier un fichier déjà appliqué à la base
locale — pendant la mise au point d'une migration, par exemple — est refusé comme en production ; le
refus nomme `./resetMe.sh`, qui reconstruit la base. **L'idempotence reste exigée** et vérifiée par
`scripts/verify-migrations.sh` : l'adoption rejoue tout, et les harnais rejouent des migrations isolées
hors du runner. **Les harnais qui restaurent la base par le runner** vident d'abord le registre de la base
de développement (`rejeu_complet_au_prochain_passage`, `scripts/lib/registre.sh`, gardé par le profil
`dev`) : sans cela, le runner n'appliquerait rien et la base resterait dégradée (`docs/SPEC-test-harness.md`
§3.5). **Révisé par `CRM-111` T1 bis (décision 682)** : un harnais qui dégrade
la structure restaure en **reconstruisant** la base de développement et ses seuls dérivés (courrier de Stalwart, état de
`mail-sync`), par `reconstruire_base_dev` (`scripts/lib/reconstruction.sh`) : le runner y trouve une base sans registre
et la construit dans l'ordre. Mode opératoire, coût mesuré et preuves : `docs/SPEC-test-harness.md` §3.6. `rejeu_complet_au_prochain_passage` et
`scripts/lib/registre.sh` sont retirés avec leur dernier appelant. La remontée n'y **crée** que ce que la reconstruction a retiré (`up --wait --no-recreate`, `INC-298`, décision 1074) : un service conservé dont l'image a été reconstruite n'est pas recréé, il décalerait les adresses du réseau derrière les workers de Kong. Puis Kong est **rechargé** (`reconstruction_recharger_kong`, `kong reload`, `INC-298` (b), décision 1102) : sur une adresse d'amont changée, chacun de ses seize workers garde l'ancienne (A/B du 2026-11-30 : seize sur seize sans geste, aucun après le rechargement). Enfin `mcp` est **redémarré** (`reconstruction_republier_socle`, `INC-392`, décision 1106) : il publie son socle d'instructions (`connector_instructions.base`) à son démarrage, et la base neuve le porte vide.

**Seize fichiers réécrits — `INC-374`, décisions 1056, 1066 et 1070.** Le harnais rejoue chaque fichier sur l'état qu'il produit ; seize migrations n'y survivaient pas (instructions non rejouables, seconde garde du vocabulaire absente). Elles sont réécrites sans rien changer à ce qu'elles posent au premier passage : instructions rejouables, seconde garde de `card_events_type_check`, et, pour les trois qui changent la structure (`0134`, `0152`, `0208`), une garde d'ensemble en tête (`\gset` puis `\if`). **Leur empreinte change, donc le registre qui les a inscrites** : la règle ci-dessus (« un fichier inscrit modifié arrête le passage ») reste entière, et la réinscription des seize empreintes est un **geste explicite**, une fois, au contrat `docs/PROD_MIGRATIONS.md` §2.91 — jamais un contournement du runner. Une base de développement construite avec les anciens fichiers reçoit le même geste, ou se reconstruit (`./resetMe.sh`). `docs/SPEC-test-harness.md` §3.24.

### 3.3 `mail-sync` — service Python

Seul composant autorisé à parler IMAP et SMTP. Quatre responsabilités, et l'extraction du texte des pièces jointes depuis
`CRM-074` :

| Sous-composant | Rôle |
|---|---|
| `imap_worker` | Une connexion IDLE par compte entrant ; récupération, analyse, dédoublonnage, dépôt des pièces jointes, classement, création des dossiers imbriqués |
| `smtp_worker` | Consommation de la file `mail_outbox` : envoi via l'identité SMTP de l'utilisateur, retry avec backoff, respect des quotas, archivage du message envoyé. **Cadencé par `PiloteEnvoi`** (`CRM-158`, décision 954) : une passe toutes les trente secondes, comptées depuis la fin de la précédente, une passe pleine (dix envois) enchaînant aussitôt ; la route `POST /internal/v1/outbox/flush` partage la même fonction (`envoi.executer_passe`) et reste pour les preuves. `outbox_stale` en `WARNING` quand un envoi dû attend depuis plus de cinq minutes ; le contrôle 10 du vérificateur de production lit la même chose dans la base (`docs/SPEC-mail-subsystem.md` §34) |
| ~~`scheduler`~~ | **Retiré du périmètre** par la décision 261. Relances, séquences, digest, purge RGPD et recalcul du score de santé passent à `pg_cron` — `CRM-017` |
| API interne | Test de connexion IMAP/SMTP, déclenchement d'un backfill, exposition de l'état de synchronisation, et endpoints réservés aux tests en environnement de développement |
| `extraction` (`CRM-074` T2) | Texte des pièces jointes saines (PDF, Word, Excel, OpenDocument) : une boucle de trente secondes prend dix pièces par `claim_attachment_texts`, lit chacune au stockage sous la clé de service, extrait dans un **processus enfant** (`spawn`, 20 s de calcul, 512 Mo, 30 s de durée ; archive Office ≤ 1 000 entrées et 50 Mo décompressés) et rend le résultat par `record_attachment_text` ; route interne `POST /internal/v1/attachments/extract` pour le déclencher. Le journal nomme la pièce par son identifiant et son statut, jamais par son nom ni son texte (`docs/SPEC-pieces-jointes.md` §4) |
| `corbeille` (`CRM-138` T2) | Deux passes en fil d'exécution : chaque minute, les déplacements IMAP échus d'un message effacé (`trash_moves_to_process`) — le dossier `\Trash` trouvé par le `LIST` étendu de la RFC 6154, `MOVE`, sinon `COPY` puis `\Deleted` et `UID EXPUNGE` ; l'issue réelle rendue par `trash_move_record`, la base comptant et espaçant les essais (1, 5, 15, 60 puis 240 minutes, dix au plus) ; chaque heure, la purge des messages effacés depuis 30 jours — les objets de leurs pièces effacés par l'API du stockage, puis `purge_mail_message`. Route interne `POST /internal/v1/trash-moves/flush`. Le journal nomme le déplacement et son motif, jamais un identifiant de connexion (`docs/SPEC-mail-subsystem.md` §29.5, §29.6) |

Il se connecte à PostgreSQL avec le rôle `service_role`. C'est **le seul** consommateur des
secrets de messagerie déchiffrés. Cette capacité était future : le socle `CRM-051` ne recevait pas
la clé de service tant qu'il ne consommait aucune table, et **`CRM-052` est l'unité qui la lui
donne**, avec son contrat d'accès exact.

**Le chemin d'accès aux secrets, en toutes lettres.** `mail-sync` parle à PostgREST, jamais
directement à PostgreSQL, et PostgREST **n'expose pas le schéma `vault`**. Le déchiffrement passe
donc par `app.mail_inbound_account_credentials`, fonction `SECURITY DEFINER` dont l'exécution est
révoquée à `public`, `anon` et `authenticated`, et accordée au seul `service_role`. C'est l'unique
voie par laquelle un mot de passe de messagerie sort de la base, et elle est éprouvée dans les deux
sens : elle rend le secret au service, elle est refusée à tout le reste
(`docs/SPEC-mail-subsystem.md` §13.5).

**Socle livré par `CRM-051`.** Le service commun dev/prod emploie Python 3.13.13,
FastAPI 0.139.2, Starlette 1.3.1, Uvicorn 0.51.0 et Pydantic Settings 2.14.2. Aucun port n'est publié sur l'hôte :
deux sondes minimales et le statut authentifié ne sont joignables que sur le réseau Compose.
L'API de preuve `dev/checkpoint`, également authentifiée, est absente en production. De même `POST` et `DELETE /internal/v1/dev/deposit-failure` (`INC-383`, `docs/SPEC-mail-subsystem.md` §37) arment et désarment UN échec de dépôt d'objet pour l'E2E de la reprise des pièces : `404` hors du profil `dev`. La relève reprend les pièces manquantes d'un message déjà connu (par empreinte, avec multiplicité, sous un verrou par message — une seule instance de `mail-sync` par déploiement), et `python -m mail_sync.recompte` recompte les pièces d'une boîte à la source. **La relève lit les tailles d'abord** (`INC-393`, `docs/SPEC-mail-subsystem.md` §38) : `RFC822.SIZE` par groupes de deux cents, puis les corps par `BODY.PEEK[]` en lots dont la somme annoncée ne dépasse pas 8 Mio (un message de taille inconnue seul) — jamais un seul `FETCH RFC822` sur tout le tour ; un message annoncé au-dessus de `MAIL_MAX_MESSAGE_MB` (40 Mio par défaut) n'est JAMAIS téléchargé : ses seuls en-têtes (`BODY.PEEK[HEADER]<0.262144>`) sont lus, il s'enregistre avec `body_skip_reason = 'too_large'` et sa taille annoncée (`mail_messages`, migration `0215`), son UID est tenu pour relevé (la boucle de mémoire est rompue) et le journal dit `message_too_large` (message, tailles, rien de sensible). **L'écran** (`INC-393` T2) : le message ouvert d'un tel message montre un bloc d'avertissement à la place du corps (`docs/DESIGN_SYSTEM.md` §5.120) ; la webapp lit `body_skip_reason` et `raw_size_bytes` sous les politiques de `mail_messages`.

Un volume nommé conserve un état **strictement opérationnel** écrit atomiquement : version de
schéma, compteur/identifiant de démarrage et checkpoint de développement. Il ne porte jamais de
message, secret, UID ou donnée utilisateur ; ces états métier restent en PostgreSQL et Storage.
Un fichier corrompu bloque le démarrage plutôt que d'être réinitialisé. Le conteneur tourne sans
privilège, en racine lecture seule, capacités retirées, et ses journaux sont des objets JSONL UTC
sans en-têtes, jetons ni corps. Une configuration refusée nomme la variable et la règle, jamais la
valeur, et termine le processus avec le code `78` avant toute écoute (décision 313). Contrat
exhaustif : `docs/SPEC-mail-subsystem.md` §12 ; preuves : `scripts/verify-mail-sync.sh` et
`e2e/mail/mail-sync.spec.ts`.

**Ordre de démarrage** (`docs/JOURNAL.md` décision 351) : `mail-sync` déclare `depends_on: kong`
et `rest`, tous deux `condition: service_healthy`. Sa boucle de veille (§20.10) s'amorce avec le
conteneur ; sans cette garde, son premier tour pouvait s'exécuter avant que l'API ne réponde et
journalisait `veille_source_indisponible` en `WARNING` — une console censée rester silencieuse à
l'amorçage (`e2e/mail/mail-sync.spec.ts` S3) pour une pile simplement pas encore prête, non pour
un compte réellement en panne.

**Choix : `pg_cron`, et non un ordonnanceur applicatif.** Arbitrage du responsable —
`docs/JOURNAL.md`, décision 261, INC-012. **La décision 8 est renversée**, pas seulement corrigée
dans son énoncé.

Elle reposait sur deux motifs. `CRM-004` a **démenti le premier** par la mesure : `pg_cron`
**1.6.4 est présent, préchargé et fonctionnel** dans l'image épinglée. Seul le motif de testabilité
subsistait — et il ne pèse pas contre le compromis qui était écrit noir sur blanc au §12 : « les
tâches planifiées s'arrêtent si le service s'arrête ». Pour des relances commerciales, un digest
quotidien et une purge RGPD, c'est coûteux : **une purge RGPD qui ne s'exécute pas est un
manquement, pas un retard.**

`pg_cron` s'exécute là où vivent les données et là où vivent déjà les règles métier — une seule
source de vérité, comme pour le reste du produit. Compromis assumé : les tâches planifiées
deviennent testables par **pgTAP** plutôt que par pytest.

**Mise en œuvre : `CRM-017`.** Le contrat d'exécution est fixé dans
`docs/SPEC-scheduler.md` : les jobs sont des configurations de base versionnées, privées et
nommées. Un heartbeat opérationnel rend l'exécution observable immédiatement après une migration,
puis revient à une cadence horaire ; les relances, digests et purges métier ne sont enregistrés
que par les unités qui livrent leurs tables et leurs règles. `mail-sync` conserve ses trois autres
sous-composants : IMAP et SMTP demandent des connexions longues, et seul l'ordonnancement sort de
son périmètre.

### 3.4 `clamav`

Analyse chaque pièce jointe entrante avant sa mise à disposition. Une pièce jointe reste en
statut `pending` tant qu'elle n'est pas analysée et n'est jamais téléchargeable en statut
`infected`.

**Livré par `CRM-050`, mais dans l'overlay de développement seulement.** Son unique consommateur
est l'ingestion, livrée par `CRM-054` : déclarer aujourd'hui le service dans l'assemblage commun
imposerait à la production de tenir `healthy` un composant qu'aucun autre n'appelle. Le passage
dans `docker-compose.yml` est une **opération due**, inscrite dans `docs/PROD_MIGRATIONS.md` §4
sous l'unité qui l'appellera (`docs/JOURNAL.md`, décision 236). Ce n'est donc pas un composant de
développement : c'est un composant de production **pas encore déployé**, et c'est pourquoi il ne
figure pas au tableau du §3.6.

*Mesuré (`docs/SPEC-mail-subsystem.md` §11.6)* : les signatures sont embarquées dans l'image
épinglée. `clamd` détecte la chaîne de test EICAR sans qu'aucun téléchargement n'ait eu lieu, ce
qu'un simple `PING` ne prouverait pas. Sur un réseau fermé, `freshclam` échoue sans conséquence et
la base vieillit avec l'image : la production devra prévoir son rafraîchissement (§14).

### 3.5 Passerelle et périphérie

- **Kong** expose l'API Supabase (REST, Auth, Storage, Realtime et fonctions edge) sur un port
  unique. `/functions/v1/` exige une clé d'API valide puis route vers `functions` ; toute future
  autorisation métier reste appliquée par la fonction, jamais déduite de cette seule clé.
- **`functions`** exécute les fonctions Deno courtes et de confiance dans Supabase Edge Runtime.
  Le contrat de `CRM-016`, spécifié avant code dans `docs/SPEC-edge-functions.md`, borne chaque
  worker à 128 Mio / 10 s, emploie la politique silencieuse `oneshot`, ne publie aucun port
  hôte et réserve les connexions longues à `mail-sync`.
- **Caddy** (production uniquement) termine TLS et sert la webapp buildée. Ses routes vivent dans
  **`caddy/routes.caddy`**, fragment importé par les deux Caddyfile : `caddy/Caddyfile` sur un hôte
  qui dispose de `80` et `443` (certificat par ACME), `caddy/Caddyfile.spark` dans la cellule Spark,
  où la Forge termine TLS et où Caddy sert **en clair** sur `SPARK_HTTP_PORT` (`CRM-090`,
  `docs/SPEC-deploiement-spark.md` §3.2). `/functions/v1/*` fait partie des préfixes relayés vers
  Kong depuis `CRM-090` : la vérification §5.10 du contrat de déploiement l'exigeait.
- Caddy porte le label `com.p2enjoy.caddy-routes-revision` (**`crm-145`** depuis le `Cache-Control` de la webapp —
  `/assets/` immuable, le reste revalidé, `docs/SPEC-deploiement-spark.md` §3.2 bis, décision 899 ; `crm-001` pour le délai de
  maintien de ses connexions amont, §3.5 bis ; `crm-102` pour l'aiguillage du connecteur MCP, `crm-092` avant), incrémenté avec toute
  modification de `caddy/routes.caddy` : Caddy ne relit pas ce fichier monté, et le label le fait
  recréer au `up` ordinaire, comme celui de Kong (`docs/SPEC-deploiement-spark.md` §5.1).
- Depuis `CRM-092` T6, Caddy **répond lui-même `404`** sur `/auth/v1/*` et
  `/.well-known/oauth-authorization-server` : GoTrue et son serveur de gabarits `auth-templates` ont
  quitté la pile, et sans cette règle le repli de l'application monopage rendrait `index.html` en
  `200`.

#### 3.5 bis Connexions maintenues entre un relais et son amont (`CRM-001`, INC-299, décision 696)

**La règle.** À chaque saut où un relais garde des connexions ouvertes vers un amont pour les réutiliser, **le relais
ferme une connexion inactive avant que l'amont ne la ferme**. Sinon, le relais peut écrire une requête sur une
connexion que l'amont ferme au même instant : il lit `upstream prematurely closed connection` ou `Connection reset by
peer`, et rend `502` au client sans rejouer une requête non idempotente.

**Mesuré le 2026-10-25** sur la pile de développement, par une connexion directe laissée inactive après une première
réponse :

| Amont | Ferme une connexion inactive après | Relais qui la réutilise | Délai du relais avant correction |
|---|---|---|---|
| `rest` (PostgREST 14, serveur Warp) | entre 30 et 60 s (un tick global toutes les 30 s ; mesuré 34,6 et 59,9 s) | Kong | 60 s (`upstream_keepalive_idle_timeout`, défaut de Kong 3.9) |
| `realtime` (`/api`) | 5,0 s | Kong | 60 s |
| `storage` | 62 s | Kong | 60 s |
| `functions` | ne ferme pas en 130 s | Kong | 60 s |
| `kong` (côté client) | 75 s | Caddy (production) | 2 min (défaut du transport `http` de Caddy 2.9) |
| `mcp` (uvicorn) | 5,0 s | Caddy (production) | 2 min |

PostgREST n'offre aucun réglage de ce délai (`postgrest --example` n'en porte aucun). **Reproduit** : des requêtes
`POST /rest/v1/rpc/is_superadmin` envoyées à travers Kong à l'instant du tick de Warp, sur des connexions que Kong
garde depuis 60 s, rendent **11 `502` sur 96**, avec la ligne de journal relevée en campagne par INC-299.

**Le réglage : 3 secondes, partout.** Un seul délai, inférieur au plus court mesuré (5 s) :
- Kong : `KONG_UPSTREAM_KEEPALIVE_IDLE_TIMEOUT: 3` dans `docker-compose.yml`, donc dans les deux assemblages ;
- Caddy : `transport http { keepalive 3s }` dans les deux `reverse_proxy` de `caddy/routes.caddy`, et le label
  `com.p2enjoy.caddy-routes-revision` passe à `crm-001`.

Le pool reste utile : une connexion sert tant qu'il passe une requête toutes les trois secondes, ce qui est le cas d'un
écran qui charge. Le coût d'une reconnexion sur le réseau interne est de l'ordre de la milliseconde. **Écarté** :
relancer la requête sur `502` (Kong ne rejoue pas un `POST`, et le faire rejouerait une écriture) ; régler l'amont
(PostgREST ne l'expose pas) ; un délai par amont (Kong n'en a qu'un, global, et le même délai partout est la règle la
plus simple).

**Preuves** (`scripts/verify-stack.sh`, section 6) :
1. le délai effectif de Kong, lu dans sa configuration rendue (`/usr/local/kong/.kong_env`), est celui que déclare
   `docker-compose.yml`, et il est **strictement inférieur** au plus court délai d'amont mesuré par le harnais ;
2. chaque amont de Kong garde une connexion inactive **plus longtemps** que ce délai augmenté d'une seconde (mesure
   directe, sonde jetable sur le réseau de la pile) ;
3. des requêtes passées par Kong laissent des connexions vers `rest` ; **délai de Kong plus une seconde** plus tard,
   aucune d'elles n'existe encore — avec le défaut de 60 s, les six de la mesure du 2026-10-25 étaient toutes là ;
4. Caddy : `caddy validate` accepte les deux Caddyfile ; un Caddy jetable monté sur `caddy/routes.caddy`, sur le
   réseau de la pile, relaie une requête vers Kong et a fermé sa connexion vers Kong délai plus une seconde plus tard.

**Seconde cause, mesurée le 2026-10-25 après la correction ci-dessus (décision 700) : le `HEAD`.** La campagne
d'interface suivante portait encore 26 erreurs amont et un `502` (`POST /rest/v1/rpc/temps_valorise`). **Mesuré** :
PostgREST répond à un `HEAD` **sans `Content-Length` ni `Transfer-Encoding`, puis ferme la connexion sans l'annoncer**
(aucun `Connection: close`, même quand la requête le demande) ; un `GET` sur la même connexion est servi deux fois. nginx,
sous Kong, tient la réponse d'un `HEAD` pour complète et remet la connexion au pool : la requête suivante qui la reprend
tombe sur la fermeture. Sous la même charge par Kong (30 clients, une minute) : **`HEAD` seuls, 15 erreurs ; `GET`
seuls, 0, deux fois.** Kong active le maintien pour chaque requête sans point d'accroche par requête, et changer la
méthode en `GET` vers l'amont renverrait un corps au client d'un `HEAD` : la passerelle ne peut pas le corriger.

**La règle : la webapp ne compte jamais par `HEAD`.** Un compte s'écrit `select(colonne, OPTIONS_COMPTE)` puis
`.limit(0)` : `GET`, `Prefer: count=exact`, réponse `206` au corps `[]` (2 octets, `Content-Length` présent) et compte
dans `Content-Range` (`*/N`), mesuré sur la vraie route. Aucune ligne ne transite, comme avec `head: true`.
`OPTIONS_COMPTE` vit dans `webapp/src/lib/compter.ts`, seul endroit où la forme se décide. **Preuves** : unitaires de
chaque appelant (`.limit(0)`, options sans `head`) ; un test unitaire qui refuse toute occurrence de `head: true` dans
`webapp/src` ; un E2E qui parcourt les écrans qui comptent (cloche, guide de démarrage, corbeille, état de la
messagerie, budget d'une affaire) et n'observe **aucune** requête `HEAD` vers `/rest/v1/`. Le connecteur MCP n'émet
aucun `HEAD` (mesuré par recherche dans `mcp/`).

### 3.6 Composants de développement uniquement

| Composant | Rôle | Pourquoi il n'est pas en production |
|---|---|---|
| Supabase Studio | Inspection de la base | Outil d'administration, non exposé publiquement |
| `postgres-meta` | Introspection du schéma, consommée **uniquement** par Studio | Sans Studio, il n'a aucun consommateur |
| Stalwart | Vrai serveur IMAP/SMTP local | La production utilise les serveurs des utilisateurs |
| `stalwart-init` | Provisionne les domaines et les boîtes de développement par la vraie API de gestion, puis s'arrête | Il ne provisionne que des boîtes de démonstration |
| Roundcube | Webmail de vérification visuelle | Outil de contrôle du développement |
| MinIO | S3 local | La production générique utilise son propre stockage objet ; la cellule Spark en déclare un, interne (`CRM-090`) |
| Keycloak (`keycloak`) | SSO de développement : realm `lelabs` importé depuis `keycloak/realm-lelabs.json`, émetteur `http://sso.localhost:<SSO_DEV_PORT>` identique pour le navigateur et pour l'échangeur de session (`CRM-091`, `CRM-092`) ; client **confidentiel** `lelabs-crm-serveur`, comptes préchargés alignés sur le seed | La production vise le SSO réel, `oauth.lelabs.tech`, qu'elle n'héberge pas |

Ces composants vivent exclusivement dans `docker-compose.dev.yml`. La passerelle **ne connaît
aucun d'entre eux** : Studio est joint directement sur son port, et il joint `postgres-meta` par
le réseau interne. La configuration de Kong est donc rigoureusement identique dans les deux
environnements, ce qui supprime toute divergence possible entre eux
(`docs/JOURNAL.md`, décision 11).

Le port HTTP de Stalwart reste nécessaire à son API de gestion. Sa racine ne télécharge toutefois
aucune console : elle sert un bundle statique local et versionné qui explique que l'administration
se fait par `/api/*`. Les réglages IMAP/SMTP modifiables sont écrits dans le magasin de
configuration par `stalwart-init`, puis rechargés par l'API ; le fichier local ne porte que les
clés d'infrastructure. Parmi eux, un écart volontaire propre au développement : la limite d'envoi par expéditeur
(`queue.limiter.inbound.sender.rate`) est portée de `25/1h` à `1000/1h`, pour que plusieurs campagnes `e2e:mail` par
heure ne soient pas refusées en `452` (INC-272, décision 625 ; `docs/SPEC-mail-subsystem.md` §11.3). Second écart, même
mécanisme : le sous-réseau Docker de la pile, lu à l'exécution, est déclaré `server.allowed-ip` — `mail-sync` et
`roundcube`, par qui passent les preuves « mot de passe faux », ne sont jamais bannis (INC-273, décision 626). `postgres-meta` conserve son healthcheck d'image, complété dans l'overlay
par une période de démarrage : `docker compose up --wait` ne doit pas confondre initialisation et
indisponibilité.

### 3.7 Versions épinglées

Aucune image n'est suivie par un tag mouvant. Toute évolution est un changement explicite qui
impose de rejouer `scripts/verify-stack.sh` et de mettre à jour `docs/PROD_MIGRATIONS.md` §4.

| Service | Image | Environnements |
|---|---|---|
| `db` | `supabase/postgres:17.6.1.136` | dev, prod |
| `migrations-runner` | `postgres:17-alpine` | dev, prod |
| `functions` | `public.ecr.aws/supabase/edge-runtime:v1.74.2` | dev, prod |
| `rest` | `postgrest/postgrest:v14.12` | dev, prod |
| `realtime` | `supabase/realtime:v2.102.3` | dev, prod — dans la cellule Spark, image **dérivée** `p2enjoy/realtime-spark:v2.102.3`, construite sur le poste (décisions 571 et 575) |
| `storage` | `supabase/storage-api:v1.60.4` | dev, prod |
| `kong` | `kong/kong:3.9.1` | dev, prod |
| `studio` | `supabase/studio:2026.07.07-sha-a6a04f2` | dev |
| `meta` | `supabase/postgres-meta:v0.96.6` | dev |
| `minio` | **`cgr.dev/chainguard/minio@sha256:73297936408b731668ca0e835ac9add1a35cb6026a125c2f0cd476d9ef48222c`** (relevée le 2026-10-24, `RELEASE.2026-10-23T20-06-51Z`), en `user: "0:0"` (INC-290, décision 681) | dev ; dans la cellule Spark, image **dérivée** `p2enjoy/minio-spark:RELEASE.2026-10-23T20-06-51Z`, construite sur le poste (INC-329, décision 794) |
| `minio-createbucket` | **la même image** que `minio` : elle porte `mc` et `/bin/sh` (décision 681) | dev ; cellule Spark |
| `keycloak` | `quay.io/keycloak/keycloak:26.7.3` | dev — la version du SSO réel (`CRM-091`) |
| `stalwart` | `stalwartlabs/stalwart:v0.13.4` | dev |
| `stalwart-init` | `curlimages/curl:8.16.0` | dev |
| `roundcube` | `roundcube/roundcubemail:1.6.11-apache` | dev |
| `clamav` | `clamav/clamav:1.4.3` | dev — **prod due avec `CRM-054`**, voir §3.4 |
| `mail-sync` | build local `python:3.13.13-slim-bookworm` | dev, prod |
| `caddy` | `caddy:2.9-alpine` | prod |

**L'image MinIO : Chainguard, épinglée par empreinte (INC-290, décision 681).** Depuis le 2026-10-24, `quay.io` refuse
le tirage anonyme des dépôts MinIO (`401`), et MinIO n'est plus maintenu ni distribué en binaires par son éditeur.
`cgr.dev/chainguard/minio` est reconstruit en continu depuis les sources et se tire sans authentification. Le
développement tire cette empreinte ; la cellule emploie une image **dérivée** de la même empreinte, `nonroot` y étant
renuméroté de 65532 en 64532, car la cellule ne représente aucun UID supérieur à 64534 (INC-329, décision 794 ;
`docs/SPEC-deploiement-spark.md` §3.5). Une montée de version est un commit qui change l'empreinte dans
`docker-compose.dev.yml` et dans `supabase/docker/minio-spark/Dockerfile`, puis rejoue les preuves du stockage et
`scripts/verify-spark.sh` ; on ne suit jamais `latest`. Les deux services
tournent en `root` (`user: "0:0"`) : l'image tourne par défaut en `65532`, mais le volume existant appartient à `root`.
Garder `root` évite tout geste sur les données de production. Dans la cellule rootless, ce `root` n'a aucun privilège
sur l'hôte. **Compromis connu** : l'amont MinIO est abandonné, et Chainguard reconstruit un code que plus personne ne
corrige à la source. Remplacer MinIO par un autre serveur S3, local ou fourni, reste à étudier ; le code parle S3 et ne
changerait pas. Le Dockerfile `bitnamilegacy` de la décision 679 est retiré.

Deux familles de la distribution officielle restent **écartées** : `analytics` et `vector`
(journalisation Logflare), puis `imgproxy` (transformation d'images,
`ENABLE_IMAGE_TRANSFORMATION` à `false`). La décision 12 est renversée pour `functions` par la
décision 260 ; son contrat d'activation appartient à `CRM-016` et à la décision 283.

**`supavisor` a été retiré** par la décision 366, après avoir été livré avec `CRM-001`. Le pooler
n'avait aucun consommateur : les quatre services qui parlent SQL ouvrent leur propre pool vers `db`
en direct, `mail-sync` passe par PostgREST, et l'outillage SQL de l'hôte passe par
`POSTGRES_DIRECT_PORT`. Partent avec lui la base interne `_supabase`, le schéma `_supavisor`, le
mot de passe du rôle `pgbouncer` et les variables `POOLER_*` et `VAULT_ENC_KEY`. Le jour où un
client SQL éphémère apparaîtrait — runtime edge attaquant la base directement, accès SQL externe
en production — le pooler revient avec l'unité qui le réclame.

### 3.7 bis Assistant IA — fonction `ai` et serveur LLM (`CRM-097` ; socle livré en développement par T1)

`docs/SPEC-ia.md`, décision 617. Une fonction edge `ai`, la seule à connaître `OLLAMA_API_KEY`, appelle le
serveur Ollama de LeLabs (`OLLAMA_HOST`, modèle `OLLAMA_MODEL`) côté serveur — jamais depuis le navigateur.
Elle authentifie l'appelant par son jeton de session et écrit les suggestions **avec ce jeton** : la RLS des
tables `ai_suggestions` et `ai_suggestion_revisions` réserve l'assistant aux administrateurs. **Rien n'est
écrit dans la configuration avant l'acceptation**, geste SQL qui revalide la proposition comme un geste
manuel et, pour un workflow existant, reprend l'algorithme de restauration de `CRM-078` (point de retour,
remappage des affaires sans destination devinée). Sans clé ou sans serveur, l'assistant se déclare
indisponible et tous les gestes manuels restent entiers. Les tests remplacent le serveur par un simulateur
local du contrat Ollama ; le serveur réel n'est appelé qu'en développement et en production.

**Une génération vit dans sa requête** (T1, `docs/SPEC-ia.md` §11.1) : le runtime en `--policy oneshot` retire
le worker dès sa réponse, ce qui interdit une tâche de fond (mesuré). La réponse est donc un flux NDJSON —
l'identifiant de la suggestion aussitôt, un battement toutes les 15 s sous le délai de lecture de Kong,
l'issue en dernier — et l'issue s'écrit aussi en base. **La base décide avant le modèle** : la suggestion, ou
le verrou d'une revue, est écrite avec le jeton de l'appelant ; seule la fin de la génération s'écrit avec la
clé de service, le jeton interne (300 s au plus) pouvant expirer en route. **Le simulateur** (`ollama-simulator`,
`docker-compose.dev.yml` seul) n'est visé que si `AI_SIMULATOR_HOST` est posée — en développement — et que la
requête porte l'en-tête `x-ai-simulator`.

**La passe des pastilles a sa propre voie** (`CRM-163`, `docs/SPEC-ia.md` §16) : en `oneshot`, le runtime ne sert qu'un
worker à la fois par répertoire de fonction — un second appel attend 10 s, puis échoue. `main` sert donc la route
`ai/pastilles/…` depuis `supabase/functions/_ai-labels` (le même code, l'environnement et la borne de `ai`), et
l'assistant n'attend plus jamais une passe. `pg_cron` ne réveille une passe que s'il prend le **bail de la passe**
(`app.label_pass_lease`, 160 s), que la passe rend en finissant. **Compromis connu** : deux générations de l'assistant lancées
en même temps restent sur le répertoire `ai`, et la seconde échoue à 10 s (§16.5).

**T2 — l'acceptation et le juge unique** (`docs/SPEC-ia.md` §12, décision 618). Les défauts d'une proposition
sont calculés **par la base**, une seule fois, pour toute révision — du modèle comme de l'administrateur — et
de nouveau à l'acceptation : trois copies des mêmes règles, dans la fonction, l'écran et la base, auraient
divergé. La fonction `ai` ne fait plus que vérifier la forme de la sortie du modèle et normaliser ses clés.
L'acceptation est un geste SQL `security definer`, `public.accept_ai_suggestion`, qui crée tout le workflow
en une transaction. L'écran lit le flux de génération par `fetch` avec le jeton de session ; corrections et
abandon passent par PostgREST, sous la RLS.

**T3 — faire évoluer un workflow existant** (`docs/SPEC-ia.md` §13, décision 620). Une suggestion sur un workflow
ouvert porte la composition **cible entière**, ses objets identifiés par leurs clés, et des remappages facultatifs.
`public.workflow_proposal` et `public.occupation_du_workflow` (`security invoker`) rendent la composition
vivante et le nombre d'affaires par étape. L'acceptation n'a pas d'algorithme propre : elle publie le point de
retour, traduit la cible en document de composition (`app.ai_target_document`) et l'applique par
**`app.appliquer_composition`, le cœur extrait de `restore_workflow_version`** (migration `0086`) — restaurer et
accepter une modification sont un seul code. Le cœur pose les étapes qu'il crée AVANT de déplacer les affaires, qui
peuvent donc les viser — y compris l'étape qu'une restauration rétablit (INC-270) ; compromis : l'unicité d'un nœud
par workflow est ajournable, et le cœur seul l'ajourne, le temps qu'une étape rétablie côtoie l'étape retirée qui lui
cède son nœud. Un workflow modifié
depuis la création de la suggestion est refusé en `PT409` : l'administrateur relit avant d'accepter. La fonction `ai`
lit la composition vivante et l'occupation **avec le jeton de l'appelant**, avant de créer la suggestion : un workflow
illisible n'en ouvre aucune, et le modèle ne reçoit que la configuration et des nombres d'affaires (`docs/SPEC-ia.md`
§13.5).

### 3.7 ter Connecteur MCP — service `mcp` (`CRM-102` à `CRM-104` ; `CRM-102` T1 à T4 livrées en production le 2026-10-21, T6 en cours)

Spécification : `docs/SPEC-mcp.md` ; décision 627.

**Ce que c'est.** Un **serveur MCP distant**, en Python 3.13 et FastMCP épinglé, qui permet à Claude ou à ChatGPT de
piloter le CRM au nom d'une personne connectée par le SSO LeLabs. Il porte :

- **un mandataire OAuth**, repris par copie tracée du connecteur Evoliz du même responsable, avec la case « Stay
  signed in » qui demande `offline_access` ;
- **une garde d'entrée** ;
- **un état chiffré** sur le volume `mcp-etat` ;
- *depuis `CRM-164`* : **une fenêtre de renouvellement** de 30 s, en mémoire, où un jeton tout juste remplacé rend la
  même paire (`docs/SPEC-mcp.md` §3.3 bis). Elle suppose le processus unique du service. S'y ajoute **un journal des
  erreurs de protocole**, une enveloppe ASGI autour de toute l'application (§11), qui n'écrit jamais un message, un
  argument ni un jeton.

**Il agit sous l'identité de la personne.** Pour chaque requête, il frappe un **jeton interne**
(`iss = p2enjoy-crm/mcp`, 300 s au plus) et passe par Kong vers PostgREST et les RPC existantes : la RLS reste juge.
Une **matrice** par compte, espace, famille et action (`mcp_grants`) restreint en plus ce que l'assistant peut faire.
Le droit effectif est l'intersection des deux.

**Ses deux clés :**

- **`JWT_SECRET`**, pour frapper le jeton interne. C'est un compromis nommé : jusqu'ici, seule la fonction `session`
  frappait des jetons ;
- **`SERVICE_ROLE_KEY`**, pour les seules RPC de son registre.

**Hôte dédié en production.** `crm.mcp.lelabs.tech`, aiguillé par Caddy selon l'hôte (un matcher dans
`caddy/routes.caddy`, jamais vide : `mcp.invalid` à défaut). En développement, il est publié sur `MCP_DEV_PORT`
(défaut `18490`).

**Un service qui n'existe que configuré.** Profil Compose `mcp` : toujours actif en développement, activé en
production par la seule variable d'exploitation `CRM_MCP_HOTE`, dont Compose dérive l'origine publique. Éteint, il
n'est ni construit ni démarré, et ne reçoit aucun secret ; la plateforme se livre sans lui (`docs/SPEC-mcp.md` §2.1).

**Son administration vit dans la webapp** (arbitrage A3), à `${SITE_URL}/plateforme`. Le service reçoit `SITE_URL`,
déjà obligatoire, pour y mener : un lien sur son accueil, et une redirection `302` de ses chemins `/plateforme` et
`/admin` (`CRM-102` T6, `docs/SPEC-mcp.md` §2.2). Sans `SITE_URL`, il refuse de démarrer en la nommant.

**Il n'envoie aucun email : il en prépare, que la personne relit et envoie dans la webapp** (`CRM-128`, décision 829,
`docs/SPEC-mails-prepares.md` ; révise `CRM-104` T7). `crm_mail_prepare` appelle `prepare_email` sous le jeton de la
personne et écrit dans `mail_drafts` ; seule la webapp appelle `send_email_draft`, qui passe par `queue_outbound_email`,
puis le worker de `mail-sync` soumet le message comme tout envoi depuis la fiche. **La base tient la règle** : un
déclencheur refuse toute insertion dans `mail_outbox` et `card_sequence_enrollments` sous un jeton qui porte
`canal = mcp` ou `iss = p2enjoy-crm/mcp` (`app.via_connector`). Le connecteur ne détient aucun secret SMTP. **Compromis**
: la garde reconnaît le connecteur par les revendications que ses deux émetteurs de jetons, la fonction `session` et le
connecteur, écrivent ; un troisième émetteur devrait être rangé par `app.via_connector`.

**Il propose des prompts, par espace** (`CRM-149`, décision 930, `docs/SPEC-mcp.md` §17). Le serveur sert la capacité
`prompts` du protocole par un **fournisseur FastMCP** (`mcp/crm_mcp/prompts.py`), qui lit `mcp_prompts` à chaque
`prompts/list`, sous le jeton interne de la personne : la RLS ne rend que les espaces dont elle est membre. Les
administrateurs de l'espace éditent ces textes dans Réglages ▸ Prompts du connecteur ; cinq défauts sont posés à la
création d'un espace. Un prompt n'ouvre rien : il n'a aucune case dans la matrice, et chaque outil qu'il fait appeler
reste soumis à la sienne. Chaque `prompts/get` est inscrit au journal du connecteur (`prompt:<identifiant>`).

**Ses consignes se complètent par un texte de la plateforme** (`CRM-165`, décisions 980 et 983, `docs/SPEC-mcp.md` §18).
Le socle, `INSTRUCTIONS` dans `mcp/crm_mcp/application.py`, part toujours en premier. Un middleware FastMCP
(`mcp/crm_mcp/consignes.py`, `ConsignesPlateforme`) reprend chaque réponse à `initialize` et à `server/discover`, et
en remplace le champ `instructions` par le socle suivi, sous un intitulé, du texte que le super-administrateur règle dans
Plateforme ▸ Connecteur MCP. Ce texte est lu par `connector_instructions_text()` à la clé de service, borné à 3 s. Aucun état
partagé n'est modifié : chaque session reçoit sa propre réponse, et un texte changé vaut à la connexion suivante. **Mode
dégradé** : un texte illisible laisse partir le socle seul, avec une ligne `consignes_plateforme_indisponibles` au
journal, sans contenu ; la connexion n'échoue jamais pour cela. **Le socle est publié en base** par le service, au
démarrage (cycle de vie de FastMCP), puis à chaque initialisation tant que la publication n'a pas réussi
(`connector_instructions_publish_base`) : l'écran l'affiche sans en garder de copie. **Compromis** : une initialisation
attend la lecture du texte, jusqu'à 3 s quand la base ne répond pas, et 3 s de plus tant que le socle n'est pas publié.

### 3.7 quater Le manuel — bucket `manual` (`CRM-117` ; spécifié le 2026-10-26 avant le code, révisé à l'écriture, décision 751)

*Décisions 736, 740, 750 et 751 ; `docs/SPEC-manual.md` partie II.* Le manuel utilisateur est lu dans la webapp, et
**seul un membre connecté** le lit. Il n'est donc ni dans le paquet de la webapp, ni servi en fichier statique par
Caddy.

- **Source** : `docs/manual.md` et ses images, `docs/manuel/images/`, produites par les scénarios `e2e/manuel/` et
  inventoriées dans `docs/manuel/images/manifeste.json`.
- **Construction** : `scripts/manuel/construire.mjs` écrit le manuel construit, versionné, dans `docs/manuel/construit/`
  (un sommaire et un fichier par chapitre, en blocs structurés). `npm run manuel:verifier` échoue s'il ne correspond
  plus à sa source.
- **Service** : le **stockage**, bucket privé `manual`. `scripts/manuel/publier.sh` y recopie le manuel construit et
  les images avec la clé de service ; le bucket est un miroir de la source. En développement, la publication suit le
  seed ; en production, elle est une opération de livraison.
- **Autorisation** : une seule politique sur le bucket `manual`, `manual_select`, en lecture pour `authenticated`,
  restreinte au bucket. Sans session, rien ne se lit ; aucune session n'écrit. Ni l'espace ni le rôle n'interviennent.
- **Flux** : la webapp lit le sommaire, un chapitre, puis ses images, par le client de stockage et avec le jeton de
  session ; chaque image est lue en `Blob` et rendue depuis une adresse locale au navigateur, un `<img>` ne pouvant pas
  porter d'en-tête.
- **Écarté, sur une mesure** : une fonction edge qui lirait un répertoire monté. Un worker du runtime ne lit aucun
  fichier du disque, ni dans son répertoire, ni ailleurs (décision 751).
- **Dépendance** : l'analyse du Markdown, à la construction seulement, est inscrite au §15 quand elle est ajoutée, après
  la mesure du `CLAUDE.md` §19.

### 3.7 quater bis Test de connexion d'un compte de messagerie — fonction `mail-connection-test` (`CRM-127` ; T2 et T3 livrées en développement le 2026-11-02)

Le navigateur ne joint jamais `mail-sync`, dont l'API interne exige un jeton qui ne doit pas être publié. La fonction edge
`mail-connection-test` fait décider le droit par la base **avec le jeton de l'appelant** (`authorize_mail_connection_test` :
droit d'écrire la ligne, `404` sans divulgation, `disabled`, 30 s entre deux tests), puis relaie vers
`POST /internal/v1/{inbound-accounts|outbound-identities}/{id}/test` avec `MAIL_SYNC_INTERNAL_TOKEN`, remis à ce seul
worker. `mail-sync` ouvre la vraie session IMAP ou SMTP et écrit lui-même le verdict en base. Compromis : un saut réseau
de plus, contre aucun secret dans le navigateur et une règle d'accès tenue en base (`CLAUDE.md` §10). Spécification :
`docs/SPEC-mail-subsystem.md` §23.

### 3.7 quinquies Webhooks sortants — fonction `webhooks` (`CRM-073` ; T1 et T2 livrées en développement le 2026-10-31)

`docs/SPEC-webhooks.md`. **La base décide, la fonction remet, `pg_cron` cadence** :
- **la base** (migration `0139`) inscrit, par deux déclencheurs (`card_events`, `contacts`), une remise par webhook actif
  concerné, dans la transaction du changement ; elle garde le secret de signature de chaque webhook dans Vault, décide de
  l'état et du prochain essai (`record_webhook_attempt`, délais 1 min, 5 min, 30 min, 2 h, cinq essais), et purge chaque
  nuit les remises closes de plus de 30 jours ;
- **la fonction edge `webhooks`** (`supabase/functions/webhooks/`) prend jusqu'à 50 remises dues
  (`claim_webhook_deliveries`, verrou `skip locked`, essai compté et réservé quinze minutes), refuse un hôte interne après
  résolution du nom, signe en HMAC-SHA256 horodaté et remet en parallèle, chaque essai borné à 10 s, redirections non
  suivies ; elle ne lit la base que par PostgREST sous la clé de service, et son journal ne porte que des comptes ;
- **`pg_cron`** (migration `0140`) réveille la fonction chaque minute par `pg_net`, sur le réseau interne
  (`http://functions:9000/webhooks/remettre`), seulement si une remise est due ; l'appel porte un secret tiré au hasard
  dans Vault, que la fonction fait vérifier par `verify_webhook_dispatch` — sans lui, `401`, y compris derrière Kong.

**Développement** : le récepteur local `webhook-sink` (`docker-compose.dev.yml` seul, aucun port publié) produit son
autorité à chaque démarrage, reçoit en HTTPS, répond un code choisi par le chemin et rend les requêtes gardées ; la
fonction lit son autorité à `WEBHOOKS_DEV_CA_URL` (un worker ne lit aucun fichier) et ne joint cet hôte privé que parce que
`WEBHOOKS_ALLOWED_HOSTS` le nomme. **Compromis connus** : aucun ordre garanti entre deux remises ; une latence d'une minute
au plus ; la résolution vérifiée puis refaite par `fetch` laisse une fenêtre de « DNS rebinding » (`docs/SPEC-webhooks.md`
§13).

### 3.8 Contraintes d'exécution de l'hôte

Realtime élève son nombre de descripteurs de fichiers au démarrage. Le besoin est
exprimé par `STACK_RLIMIT_NOFILE` (défaut `10000`, ramené de `100000` par la décision 366 : la
valeur haute était celle de Supavisor) plutôt que laissé à un défaut de démon : un
hôte dont la limite dure est inférieure doit l'abaisser, faute de quoi ces deux services
redémarrent en boucle (`docs/JOURNAL.md`, décision 14).

Six autres suppositions sur l'hôte ont été mesurées fausses sur un poste WSL. Les six sont
désormais **gardées par les scripts** plutôt que subies (`docs/JOURNAL.md`, décisions 98 à 101,
255, 257 et 280). Chacune reste inerte là où elle ne s'applique pas, en particulier dans le
conteneur d'intégration.

| Supposition | Ce que fait le dépôt |
|---|---|
| Le magasin d'identifiants Docker répond | `require_docker` dérive une configuration Docker privée de tout assistant `.exe`, contexte et greffons conservés. Un assistant Windows joint par l'interopérabilité WSL rend une sortie vide sous les tirages parallèles de Compose |
| Les ports de l'assemblage sont libres | `require_free_ports` refuse avant tout démarrage, en nommant le port, son détenteur et la variable du fichier d'environnement. Aucun port n'est choisi à la place de l'opérateur. Sur un Linux minimal sans `ss` ni `netstat`, la garde lit `/proc/net/tcp` et `/proc/net/tcp6`, sans confondre un port fermé avec un listener |
| `localhost` désigne IPv4 dans un conteneur | Le contrôle de santé de `storage` vise `127.0.0.1` : le service n'écoute qu'en IPv4, et `/etc/hosts` résout aussi `localhost` en `::1` |
| L'hôte peut effacer ce que la pile a écrit | `resetMe.sh` détruit le cluster PostgreSQL par un conteneur jetable ; `ensure_host_mountpoints` crée `node_modules` avant Compose, faute de quoi le démon le crée en `root` dans le dépôt de l'utilisateur |
| Le contexte de build peut lire tout le dépôt sans fuite | Le `.dockerignore` racine exclut `.env`, `.git`, les dépendances et sorties générées, ainsi que `supabase/docker/volumes/` ; le `COPY . .` de l'image de développement ne reçoit donc ni secret local ni données PostgreSQL fermées en `0750` |
| Le registre npm présente une chaîne TLS publique | `CRM-015` transporte comme secret BuildKit le fichier PEM externe désigné par `NPM_CA_FILE`, après validation avant Docker. Absent ou vide, `/dev/null` garde le build strictement inerte ; le secret ne persiste jamais dans l'image |
| PyPI présente une chaîne TLS publique | Même dispositif pour l'image `mail-sync`, par le secret `pip_ca` et la variable `PIP_CA_FILE` (décision 356, INC-093). Le secret est déclaré dans `docker-compose.yml`, avec le service, et non dans l'overlay de développement : la production construit la même image. `${PIP_CA_FILE:-/dev/null}` garde la branche inerte par défaut |

## 4. Flux principaux

### 4.1 Authentification et session

**RÉÉCRIT par `CRM-092`** (`docs/SPEC-session-sso.md`, décisions 578, 579, 586 et 587). Le SSO LeLabs
(`oauth.lelabs.tech`, Keycloak, realm `lelabs`) est la **seule** source d'identité, en développement
comme en production. Le CRM en est un client **confidentiel**, `lelabs-crm-serveur`.

1. La webapp lit la découverte OIDC, tire vérificateur et `state`, et navigue vers LeLabs avec PKCE
   `S256`. LeLabs authentifie la personne et revient sur `/auth/retour` avec un code.
2. La webapp remet le code, son vérificateur et l'URL de retour à l'**échangeur de session** — la
   fonction edge `session`, geste `ouvrir` —, par un chemin relatif que Caddy (ou le relais de Vite en
   développement) fait suivre à Kong.
3. L'échangeur échange le code **avec le secret du client**, vérifie le jeton LeLabs (signature,
   émetteur, `azp`, échéance), puis applique l'**admission** : adresse vérifiée, rôle de realm
   `verified`, et personne **attendue** par un espace (`workspace_invitations`), déjà membre, **ou
   porteuse du rôle de realm `admin`** — règle du domaine `lelabs.tech` (décision 597).
   `public.open_server_session` consomme les attentes, crée le profil au `sub` LeLabs s'il manque
   et enregistre la session — jeton de rafraîchissement **chiffré** (AES-GCM), poignée désignée par
   son empreinte.
4. Il rend un **jeton interne** HS256 signé par `JWT_SECRET` — 300 s au plus, jamais au-delà du
   jeton LeLabs — et pose la poignée en cookie `httpOnly`, `SameSite=Strict`, limité à
   `/functions/v1/session`. La webapp garde le jeton en mémoire ; `supabase-js` le joint à chaque
   requête, PostgREST le transmet à PostgreSQL, qui positionne `auth.uid()` (migration 74).
5. Avant l'échéance, la webapp **prolonge** par la seule poignée : l'échangeur rafraîchit chez
   LeLabs et **rejoue l'admission** — un rôle `verified` ou `admin` retiré, ou une appartenance
   supprimée, ferment l'accès au plus tard à la prolongation suivante. Sans session, prolonger rend `204` (décision 587).
   Un refus d'une adresse **attendue** — non vérifiée, sans `verified`, ou espace sans administrateur — est d'abord
   journalisé par `public.log_admission_refusal` dans `admission_refusals`, une trace par attente, 90 jours au plus
   (`CRM-109`, `docs/SPEC-refus-admission.md`) ; une adresse que personne n'attend ne laisse rien.
   **Fermer** supprime la session serveur et efface le cookie.
6. Les politiques RLS résolvent les droits **à partir des tables d'appartenance** : un droit
   d'espace révoqué prend effet immédiatement. **Une seule exception, imposée par le domaine** : le
   jeton interne porte `lelabs_admin: true` pour qui détient le rôle de realm `admin`, et les
   fonctions d'appartenance (`app.est_admin_lelabs()`, migration 79) en font un administrateur de
   **tout** espace, sans aucune ligne ; ce droit vit ce que vit le jeton, 300 s au plus
   (`docs/SPEC-session-sso.md` §6.1 bis).

Il n'existe ni inscription, ni mot de passe, ni courriel d'identité dans le CRM : ils appartiennent à
LeLabs. Une personne n'entre que si un administrateur de l'espace l'**attend** — l'écran qui inscrit
une attente est porté par `CRM-070` ; le premier administrateur d'un espace de production est attendu
par `scripts/spark/amorcer-espace.sh`. GoTrue, qui portait jusqu'ici les comptes, a quitté la pile
(T6, migration 77) ; les tables du schéma `auth` restent, inertes.

### 4.2 Déplacement d'une card dans son workflow

```mermaid
sequenceDiagram
  participant UI as webapp
  participant PG as PostgreSQL
  UI->>PG: rpc move_card(card, étape cible, commentaire)
  PG->>PG: droit d'écriture sur le channel ?
  PG->>PG: transition déclarée entre les deux étapes ?
  PG->>PG: champs requis de l'étape cible renseignés ?
  alt une vérification échoue
    PG-->>UI: exception (le refus fait autorité)
  else tout est satisfait
    PG->>PG: mise à jour de la card + entered_step_at
    PG->>PG: le trigger de card_events écrit l'événement moved
    PG-->>UI: card mise à jour
  end
```

Le glisser-déposer du board appelle exactement la même RPC : aucun chemin d'écriture ne
contourne les gardes.

**L'événement n'est pas écrit PAR `move_card`, mais par un trigger de `cards`** (`CRM-044`,
`docs/JOURNAL.md` décision 203). La différence compte : `owner_id`, `archived_at` et `deleted_at`
s'écrivent par un `PATCH` direct qu'aucune RPC ne médie, et une trace placée dans les fonctions
laisserait sans mémoire l'archivage, la corbeille et le changement de responsable. Le §3.2 de ce
document — « les triggers d'audit et de timeline » — est celui des deux formulations que
l'implémentation suit à la lettre.

### 4.3 Réception d'un email

```mermaid
sequenceDiagram
  participant MX as Serveur IMAP
  participant W as imap_worker
  participant AV as ClamAV
  participant S3 as Storage
  participant PG as PostgreSQL
  MX-->>W: nouveau message (IDLE)
  W->>W: analyse MIME, extraction du Message-ID
  W->>PG: déjà connu ? (workspace, message_id)
  alt déjà connu
    W->>PG: ajout d'une occurrence (compte, dossier, uid)
  else nouveau
    W->>AV: analyse des pièces jointes
    W->>S3: dépôt des pièces jointes saines
    W->>PG: insertion du message, des pièces jointes, de l'occurrence
    W->>PG: classement (adresse de card, fil, contact connu, sinon non classé)
    W->>MX: création du dossier CRM/Track/Channel/Card et dépôt du message
  end
```

Le dédoublonnage par `Message-ID` est indispensable : un même message peut arriver à la fois
dans la boîte système et dans la boîte personnelle mirroir d'un utilisateur.

**L'adresse d'une card et le serveur de messagerie — `CRM-123`** (`docs/SPEC-cards.md` §3.6, décision 804). Une adresse
est `<préfixe><jeton>@<inbound_domain>` : le préfixe est `workspaces.card_address_prefix` (`c-` par défaut), le jeton
huit caractères base32 tirés au hasard. Le CRM n'expose aucun serveur SMTP entrant : c'est le serveur de messagerie qui
remet ces adresses à la boîte système, soit par un **catch-all** sur un domaine réservé, soit par un **alias** `<préfixe>*`
sur un domaine existant. Le préfixe se règle donc sur ce que le serveur remet, et une régénération réécrit les adresses
déjà tirées. Le classement et le `Reply-To` composent l'adresse **stockée** : ils ne reconnaissent aucun motif, et le
préfixe ne les touche pas.

**Un expéditeur bloqué — `CRM-156`** (`docs/SPEC-mail-subsystem.md` §32.8, décisions 945 et 947). Un administrateur bloque
une adresse pour tout l'espace (`mail_blocked_senders`). Un déclencheur `BEFORE INSERT` sur `mail_messages` fait naître en
corbeille un mail reçu de cette adresse, au nom de qui a bloqué : la relève reste idempotente, `mail-sync` n'en sait rien,
et le message n'est ni classé (`classer_message_automatiquement` écarte un message en corbeille), ni évalué (la file des
pastilles ne prend pas un message en corbeille). Il se restaure comme tout message de la corbeille.

**Qui lit un message — la troisième voie, `CRM-156`** (§32.7, décision 947). Un message se lit par qui lit son affaire, par
qui lit une boîte où il figure (son titulaire, ou un administrateur de l'espace), et désormais par **le membre à qui il a
été transféré** (`mail_message_transfers`, `app.message_transfere_a_moi`). La règle est écrite une fois, dans
`app.peut_voir_message` et la politique `mail_messages_lecture`, et toutes les lectures dérivées la suivent : pièces
jointes, pastilles, sommeil, `concerns_me`. Le transfert n'ouvre aucune écriture de la boîte.

### 4.4 Envoi d'un email

L'interface n'envoie jamais directement. Elle appelle `queue_outbound_email(...)`, qui insère
une ligne dans `mail_outbox`. `smtp_worker` la consomme, envoie via l'identité SMTP choisie
(`From` = adresse interne de l'utilisateur, `Reply-To` = adresse de la card), puis archive le
message envoyé. Une panne SMTP ne perd donc aucun message : elle repousse la tentative.

**Le fuseau des heures rendues (`INC-216`, décisions 992 et 996).** `public.rendre_modele_email` rend `card.next_action_at` et les champs communs `datetime` d'un
modèle au fuseau de l'ESPACE de l'affaire (`workspaces.timezone`, `Europe/Paris` par défaut, réglé par `public.workspace_set_timezone`), jamais en UTC ; l'index de
recherche des champs reste en UTC (`docs/SPEC-modeles-emails.md` §8.6 bis).

## 5. Modèle de données

Le modèle complet, colonne par colonne, est décrit dans **`docs/SCHEMA.md`**. Familles :

| Famille | Contenu |
|---|---|
| Identité et tenancy | `profiles`, `workspaces`, `workspace_members`, `track_members`, `channel_members` |
| Organisation | `tracks`, `channels` |
| Workflows | `workflow_nodes_catalog` (livrée, `CRM-030`), `workflows`, `workflow_steps`, `workflow_transitions` (livrées, `CRM-031`) ; `workflow_transition_required_fields`, liaison normalisée et intègre vers le formulaire (livrée, `CRM-018`) ; vue `workflow_derivations` et fonction `copy_workflow_to_track` (`CRM-032`, redéfinies par `CRM-018` pour copier champs, règles et exigences et comparer une empreinte de composition) ; fonction `move_card`, **garde centrale de transition** (livrée, `CRM-034`, **six vérifications sur six** depuis `CRM-036` qui a refermé INC-047) ; fonction `move_card_to_channel`, **déplacement d'une card d'un graphe à un autre** (livrée, `CRM-045`) ; fonction `change_channel_workflow`, **remappage atomique et exhaustif de toutes les cards d'un channel** (livrée, `CRM-019`) — aucune étape n'est devinée et toute perte de réponse exige `discard_field_values` ; table `workflow_versions`, **photographies immuables** de la composition d'un workflow, et fonctions `app.workflow_composition_document` et `publish_workflow_version` (première tranche de `CRM-078`) — l'immuabilité est opposable jusqu'à la clé de service, et publier ne change rien au comportement du produit ; fonctions `app.composition_collection_diff` et `compare_workflow_versions`, **comparaison de deux versions** (deuxième tranche de `CRM-078`) — `STABLE` et `SECURITY INVOKER`, aucune correspondance n'est devinée, l'identité est faite d'identifiants réels et d'eux seuls ; fonctions `app.workflow_composition_naturel` et `compare_workflow_with_source`, **comparaison d'une copie avec sa source vivante** (dernière tranche de `CRM-032`) — `STABLE` et `SECURITY INVOKER`, elles n'écrivent rien, le §4.1 interdisant toute réapplication automatique ; l'appariement se fait sur les CLÉS NATURELLES du remappage — `node_id`, le couple de nœuds, `key` — et non sur des identifiants, une copie n'en partageant aucun avec sa source ; l'algorithme de différence de `CRM-078` est réutilisé et non réécrit ; fonction `plan_card_remapping`, **plan de remappage des cards avant restauration d'une version** (troisième tranche de `CRM-078`) — `STABLE` et `SECURITY INVOKER`, card par card, aucune destination n'est devinée, les archivées et celles en corbeille comprises, liste bornée dont la troncature est annoncée, et exhaustivité garantie par la réservation aux administrateurs ; fonction `restore_workflow_version`, **application transactionnelle du plan et retour arrière** (quatrième tranche de `CRM-078`) — `VOLATILE` et `SECURITY DEFINER`, seule de l'unité à écrire : elle rejoue le plan dans sa propre transaction plutôt que d'en accepter un pré-calculé, publie la composition vivante comme **point de retour** avant d'écrire — le retour arrière est alors la restauration elle-même appliquée à ce point, donc le même code —, restaure les cinq collections de composition mais **jamais l'identité du workflow**, et **archive** les champs surnuméraires au lieu de les supprimer, `form_fields` ne portant aucune politique `delete` |
| Formulaires | `form_fields`, `form_field_rules` (livrées, `CRM-035`) ; `card_field_values` (livrée, `CRM-036`), sa validation par type par trigger, et les fonctions `app.valeur_de_champ_est_vide` et `app.can_write_card` |
| Cards | `cards` (livrée, `CRM-040`) ; `card_placements` (`CRM-111` T2.1, migration `0108` — le rattachement d'une affaire à un channel ; pendant la transition, un par affaire, **miroir à sens unique** de `cards` écrit par déclencheur, lu sous la forme optimisée `app.readable_channel_ids()`, décision 667 ; depuis T2.2, migration `0109`, les valeurs de bloc, les inscriptions aux cadences et les événements de rattachement désignent leur rattachement, et les droits et lectures d'une affaire se jugent par ses rattachements ; depuis T2.3.0, migration `0110`, la timeline d'un rattachement est écrite par sa table, un miroir inverse tient `cards` égale, et un client écrit les sept colonnes ouvertes du rattachement s'il écrit son channel ; **depuis T2.4.5, migration `0134`, les treize colonnes ont quitté `cards`, les miroirs sont retirés, une affaire naît par `creer_affaire` avec son premier rattachement sous un invariant différé « au moins un rattachement », et ses scores de santé se calculent sur le rattachement**, décisions 768 et 770) ; `card_comments` (livrée, `CRM-043`) ; `card_comment_mentions` (livrée, `CRM-064` tranche 1 — **relation** remplaçant un `uuid[]` sans intégrité ni règle, et le seul endroit du produit où une règle d'accès juge un **tiers** : la chaîne `app.*_pour` généralise les quatre fonctions historiques, qui deviennent des délégations d'une ligne) ; `card_events` (livrée, `CRM-044` — **append-only**, alimentée par cinq triggers, aucune écriture cliente) ; `card_activities` et `card_activity_participants` (`CRM-067`, migration `0100` — activités réalisées d'une affaire, politiques d'un commentaire, pierre tombale au retrait, participants jugés par trigger ; **troisième source du fil**, lue par sa propre requête et rangée à `occurred_at`, `docs/SPEC-activites.md`) ; `card_tags`, `card_watchers`, `card_checklists`, `card_templates` — ces quatre dernières ne sont rattachées à aucune unité |
| Relations | `organizations`, `contacts`, `card_contacts` (livrées, `CRM-060` tranche 1 — modèle et RLS ; cloisonnement `workspace_id` **structurel** par FK composites, aucun trigger de cohérence ; écriture ouverte au `business_developer` **et** à l'`admin` ; `card_contacts` compose `app.can_read_card` / `app.can_write_card`) |
| Messagerie | `mail_inbound_accounts`, `mail_outbound_identities`, `mail_messages`, `mail_message_occurrences`, `mail_message_reads` (lectures personnelles, `CRM-057` tranche 2), `mail_attachments`, `mail_outbox` (copie cachée et pièces citées par chemin, `CRM-058` tranche 2 ; bucket privé `mail-outbound-attachments`), `mail_folder_map`, `mail_templates`, `mail_sequences`, `card_sequence_enrollments` |
| Transverse | `notifications` (**livrée**, `CRM-064` tranche 2 — **produite** par un trigger `AFTER INSERT` sur la mention, `SECURITY DEFINER` par nécessité mesurée ; aucun rôle applicatif n'a de privilège `INSERT` ni `DELETE`, et la mise à jour est bornée à `read_at` par un privilège de **colonne** ; sa lecture **délègue** à `app.can_read_card`, si bien qu'une perte d'accès la masque sans détruire aucune ligne) ; `notification_preferences` (`CRM-064` tranche 4), `audit_log` (**livrée**, `CRM-072` T1, migration `0115` — **écrite par la base seule**, par des déclencheurs `SECURITY DEFINER` sur les tables de droits, de configuration, de corbeille et sur `sso_sessions` ; lue par les administrateurs de l'espace ; **ajout seul** tenu par déclencheur, propriétaire compris, sur elle, `platform_events` et `mcp_calls` ; purge d'un an par pg_cron, journalisée — `docs/SPEC-audit.md` ; le volet RGPD d'un contact, `export_contact` et `anonymize_contact` (`CRM-072` T3, migration `0118`), `SECURITY DEFINER` gardées pour les administrateurs de l'espace), `api_tokens` (**abandonnée**, décision 779 : le connecteur MCP suffit), `webhook_endpoints`, `webhook_deliveries`, `saved_views` |

Les preuves rejouables des quatre surfaces du chunk 3 sont nommées avec leur architecture :
`scripts/verify-formulaire.sh`, `scripts/verify-commentaires.sh`, `scripts/verify-timeline.sh` et
`scripts/verify-move-card-to-channel.sh`. Le remappage global qui complète cette dernière capacité
est éprouvé par `scripts/verify-change-channel-workflow.sh` (legacy, OID, JWT, concurrence et
restauration).

## 6. Interfaces

| Interface | Consommateur | Nature |
|---|---|---|
| PostgREST | webapp | REST généré depuis le schéma, filtré par RLS |
| RPC PostgreSQL | webapp | Écritures métier soumises à garde |
| Realtime | webapp | Abonnements aux commentaires — **livré `CRM-043`**, `public.card_comments` publiée sur `supabase_realtime`, **seule table publiée à ce jour**. `public.notifications` existe depuis `CRM-064` tranche 2 mais **n'est PAS publiée**, et c'est délibéré : rien ne s'y abonne encore. Elle le sera par la **tranche 3**, dans le même changement que l'écran qui l'écoute — le temps réel évalue la politique `SELECT` de chaque abonné, donc c'est une propriété qui se prouve et non qui s'ajoute par précaution. L'absence est figée par deux assertions. Cards : dues par leur unité |
| Storage | webapp, mail-sync | Pièces jointes et documents |
| Fonctions edge | webapp, futurs appels serveur | `POST /functions/v1/<fonction>` par Kong ; clé d'API obligatoire, autorisation métier dans chaque fonction privilégiée |
| API interne mail-sync | sondes d'infrastructure dans `CRM-051`; façade serveur future pour la webapp | Santé et statut interne authentifié ; test de connexion, backfill et synchronisation arrivent avec leurs unités, sans exposition directe au navigateur |
| Webhooks sortants | Systèmes tiers | Événements signés (unité de backlog dédiée) |
| API publique par jeton | Systèmes tiers | Lecture/écriture à portée limitée (unité de backlog dédiée) |

## 7. Authentification et autorisation

- **Authentification** — `CRM-092` : le SSO LeLabs (`oauth.lelabs.tech`) est la **seule** source
  d'identité, en développement (Keycloak préchargé) comme en production. Le CRM est un client
  **confidentiel** : la fonction edge `session` échange le code avec le secret du client, garde le
  jeton de rafraîchissement chiffré (`public.sso_sessions`) et ne rend qu'un jeton interne de 300 s
  au plus et une poignée `httpOnly`. Admission : personne attendue **et** rôle `verified`. Spécifiée
  par `docs/SPEC-session-sso.md`, prouvée par `scripts/verify-session-sso.sh` et
  `e2e/api/session.spec.ts`. GoTrue, ses gabarits et Inbucket ont quitté la pile (T6, décision 589) ;
  `docs/SPEC-auth.md` n'est plus qu'un renvoi.
- **Superadministrateur de la plateforme** — `CRM-101`, décision 627 : `app.is_superadmin()`, vraie pour un porteur
  de `lelabs_admin` **ou** une ligne de `public.superadmins`.
  - **Amorçage :** une seule fois, par `CRM_INITIAL_SUPERADMINS`, à la première connexion admise d'une adresse
    vérifiée listée, tant qu'aucune ligne n'existe.
  - **Ce qu'il ouvre :** les fonctions `public.platform_*` (espaces, appartenances, attentes, superadministrateurs,
    journal) et l'administration du connecteur. Aucune politique RLS des données métier n'est élargie : un
    superadministrateur en base sans appartenance ne lit aucune donnée commerciale — *une exception, par des fonctions
    `SECURITY DEFINER` gardées par le drapeau* (`CRM-162`, décision 964) : `platform_list_tracks` nomme les tracks d'un espace et
    compte leurs channels et leurs affaires, et `track_move_preview` nomme ce qu'un track emploie et ce qui l'empêche de
    partir (affaires, personnes, objets de mail), avec la valeur des temps saisis (§7 quinquies).
  - **Admission :** il est admis à une session sans appartenance (`docs/SPEC-session-sso.md` §6.1, révisé).
  - Spécifié par `docs/SPEC-plateforme.md`.
- **Connecteur MCP** — `CRM-102` à `CRM-104` : le rôle `verified` est contrôlé au retour du SSO, à l'échange et à
  chaque requête. Le jeton interne du connecteur porte le `sub` de la personne, la RLS s'applique, et la matrice
  `public.mcp_is_allowed` est contrôlée par le service avant chaque appel (`docs/SPEC-mcp.md` §4 à §6).
- **Mot de passe** : le CRM n'en connaît aucun. La politique de mot de passe est celle de LeLabs.
- **Rôles de workspace** : `admin`, `business_developer`, `viewer`.
- **Droits fins** : `track_members` et `channel_members` accordent l'accès à un sous-arbre.
- **Application** : politiques RLS sur toutes les tables, appuyées sur des fonctions
  `SECURITY DEFINER` afin d'éviter la récursion des politiques. Que ces fonctions évitent
  réellement la récursion est **mesuré**, non supposé : la suite pgTAP de `CRM-010` la provoque
  d'abord de deux façons — `42P17` par une politique auto-référente, `54001` par une jumelle
  `SECURITY INVOKER` — puis exécute la même politique adossée à la fonction livrée, qui répond
  sans erreur (`docs/JOURNAL.md`, décision 27).
- **Les droits ne sont pas portés par le jeton** : les fonctions relisent `workspace_members` à
  chaque appel, donc une révocation prend effet immédiatement. Mesuré sous PostgREST avec un jeton
  toujours valide par `scripts/verify-authz.sh`.
- **État de livraison** : `app.workspace_role`, `app.is_workspace_member`,
  `app.is_workspace_admin` et `app.resolve_access` sont livrées par `CRM-010`. Les quatre
  fonctions `can_*` restent différées — `docs/INCONSISTENCY_REPORT.md`, INC-013.
- **Premières politiques RLS du produit** : `CRM-020` en pose trois sur `public.tracks`,
  `CRM-021` trois sur `public.channels`, `CRM-030` trois sur `public.workflow_nodes_catalog`,
  `CRM-031` **neuf** sur les trois tables de workflow et `CRM-035` **sept** sur les deux tables de
  formulaire —
  lecture par `app.is_workspace_member`, insertion et mise à jour par `app.is_workspace_admin`,
  **aucune suppression**. Prouvées hors interface avec les jetons réels des trois profils seedés
  par `scripts/verify-tracks.sh` (**43 contrôles**), `scripts/verify-channels.sh`
  (**30 contrôles**), `scripts/verify-catalogue.sh` (**36 contrôles**),
  `scripts/verify-workflows.sh` (**47 contrôles**, 40 hors suites),
  `scripts/verify-copie-workflow.sh` (**33 contrôles**, 26 hors suites),
  `scripts/verify-coherence-workflow.sh` (**33 contrôles**, 26 hors suites),
  `scripts/verify-champs-formulaire.sh` (**37 contrôles**, 30 hors suites),
  `e2e/api/tracks.spec.ts`, `e2e/api/channels.spec.ts`, `e2e/api/catalogue-noeuds.spec.ts`,
  `e2e/api/workflows.spec.ts`, `e2e/api/copie-workflow.spec.ts`,
  `e2e/api/coherence-workflow.spec.ts` et `e2e/api/champs-formulaire.spec.ts`.

  **Depuis `CRM-035`, un formulaire appartient à un workflow.** Les champs et leurs règles de
  visibilité suivent la même règle d'accès que les workflows — lecture par les membres, écriture par
  les administrateurs —, avec une asymétrie de suppression : une **règle** se supprime, un **champ**
  s'archive, et aucun privilège `DELETE` ne lui est accordé (décision 96). Une règle ne peut pas
  croiser deux workflows : trois clés étrangères composites l'en empêchent structurellement, et non
  un trigger (décision 95). `visibility = 'required'` reste cependant une **déclaration sans
  garde** : ce qui l'applique est `move_card`, non commencée faute de cible (INC-043).
  **RÉSOLU PAR `CRM-036`** : `move_card` est livrée et porte sa sixième vérification ; un champ
  déclaré `required` est désormais réellement exigé à l'entrée dans son étape, et le refus nomme les
  clés manquantes dans le `DETAIL` de l'erreur (`docs/SPEC-form-composer.md` §6.7).

  **Depuis `CRM-033`, un channel ne peut plus naître sans workflow**, et le workflow qu'il désigne
  doit être `global` ou rattaché à **son** track. La règle est portée par deux triggers — un sur
  `public.channels`, un sur `public.workflows` — parce que la mesure a établi que deux des quatre
  écritures capables de la casser ne passent pas par `channels` (INC-040, décision 89). Elle
  s'**ajoute** aux autorisations et ne les remplace pas : un `business_developer` est refusé par la
  politique RLS avant même que la règle ne soit évaluée, faute de quoi un refus de rôle deviendrait
  un refus d'intégrité qui apprendrait au demandeur ce que contient la base.
  Sur les workflows, la suppression physique est **exposée aux étapes et aux transitions**, et à
  elles seules : elles sont la composition d'un workflow et n'ont aucun `archived_at`
  (`docs/JOURNAL.md`, décision 74). C'est le seul endroit du produit livré où un client peut
  supprimer une ligne.
  **`CRM-032` n'ajoute aucune politique** : elle livre une fonction `SECURITY DEFINER`, qui
  contourne la RLS par construction, et porte donc sa règle d'accès dans un **contrôle explicite**
  — administrateur du workspace, vérifié après la visibilité de la ligne, pour qu'un workflow d'un
  autre workspace rende « introuvable » et non « interdit » (`docs/JOURNAL.md`, décision 82). Sa
  vue `workflow_derivations` est `security_invoker = true` : elle n'ajoute aucun droit, elle relit
  les tables avec ceux de l'appelant.
  Sur `tracks` et `channels`, ces politiques appliquent les **droits fins** depuis `CRM-012` :
  `app.can_read_track`, `app.can_read_channel` et `app.can_write_channel` sont livrées, INC-024 et
  INC-030 sont closes. Les politiques n'appellent pas ces fonctions directement mais
  `app.resolve_track_access(workspace_id, id)` et `app.resolve_channel_access(...)`, qui prennent
  les colonnes de la ligne évaluée : **une politique qui relit sa propre table casse
  `insert … returning`**, donc toute écriture demandant `Prefer: return=representation`
  (`docs/SPEC-permissions-rls.md` §3.5, `docs/JOURNAL.md` décision 107). Les deux tables de droits
  fins portent elles-mêmes quatre politiques chacune — lecture par l'administration et par
  l'intéressé, écriture et suppression par l'administration (§4.1). Reste due
  `app.can_read_card`, jusqu'à `CRM-040`. Sur le **catalogue de nœuds**, l'absence de droit fin n'est pas un
  écart : `track_members` et `channel_members` portent sur un sous-arbre d'organisation, et le
  catalogue n'appartient ni à un track ni à un channel — sa politique s'arrête au rôle de
  workspace **par conception** (`docs/SPEC-workflow-engine.md` §2.7). Les tables d'identité, elles,
  restent en refus par défaut.
- **Le cloisonnement ne repose pas seulement sur les politiques.** `channels.workspace_id` est
  dénormalisé, et c'est lui que la politique interroge. `CRM-021` pose une clé étrangère
  **composite** `(track_id, workspace_id) → tracks (id, workspace_id)` qui rend impossible qu'un
  channel déclare un workspace différent de celui de son track. Sans elle, une donnée fausse ferait
  cloisonner la RLS sur une valeur fausse, et aucune politique ne le rattraperait
  (`docs/JOURNAL.md`, décision 60).
- **Secrets de messagerie** : la colonne portant la référence du secret est révoquée pour le
  rôle `authenticated`. Aucun chemin de lecture ne l'expose à un client.

Le détail, y compris la matrice des droits et les preuves de refus exigées, est dans
`docs/SPEC-permissions-rls.md`.

**Les douze preuves de refus sont inventoriées en un seul lieu depuis `CRM-014`.** Le fichier
`e2e/api/preuves-refus.spec.ts` (**40 scénarios**) les rejoue dans l'ordre du §7, avec les jetons
réels des trois profils, et `supabase/tests/0016_preuves_refus.test.sql` (**52 assertions**) tient
l'inventaire des **48 politiques** de `public` — nom par nom et par un compte. `CRM-018` a fermé
l'oubli des trois tables métier peuplées arrivées après l'inventaire initial : `card_comments`,
`card_events` et `workflow_transition_required_fields`. Le harnais
`scripts/verify-preuves-refus.sh` (**26 contrôles**, 21 hors suites) éprouve les deux dans les deux
sens : une politique **retirée** fait échouer l'inventaire pgTAP, une politique **permissive** fait
échouer les scénarios, et la restauration est comparée à l'inventaire relevé avant dégradation.

Sur les douze preuves, **sept sont acquises** — n° 1 à 5, n° 10 et n° 11 — et **cinq ne sont pas
encore entièrement satisfaisables** : la n° 8 refuse déjà l'écriture directe dans `card_events`,
mais attend toujours `audit_log`; restent aussi les deux tables de messagerie, les pièces jointes
et `queue_outbound_email`. Les absences restantes sont **figées par des assertions** qui
deviendront rouges à la naissance de leur objet. Depuis `CRM-022`, la n° 10 est acquise dans sa
règle : seuls les administrateurs gèrent les memberships et une contrainte différable refuse toute
suppression ou rétrogradation qui laisserait un workspace existant sans administrateur.

## 7 bis. Objectifs et coûts — composants et flux

Ajouté le 2026-08-19, avant tout code (`docs/SPEC-goals.md`, `docs/SPEC-costs.md`, décisions 431 et
432).

**Aucun service, aucun conteneur, aucune dépendance nouvelle.** Les deux fonctionnalités sont des
tables, des politiques et des écrans de la webapp existante. C'est un choix : un canevas et un
histogramme se rendent sans bibliothèque de diagramme ni de graphique, et en introduire une pour
cela ferait entrer une dépendance structurante dans le bundle pour deux écrans.

| Composant | Rôle | Dépendances |
|---|---|---|
| `goal_boards`, `goal_blocks`, `goal_links` | modèle du tableau d'objectifs | `channels` (lien facultatif), `app.can_read_channel`, `app.can_write_channel` |
| Canevas d'objectifs (webapp) | pan, zoom, glisser-déposer, tracé des flèches, **clavier complet** | PostgREST, aucune bibliothèque tierce |
| `budgets`, `budget_occurrences` | enveloppes d'un track et leurs instances manuelles | `tracks`, `app.can_read_track` |
| `card_costs` | lignes de coût d'une affaire | `cards`, `budgets`, `app.can_read_card`, `app.can_write_card` |
| `mail_templates` | modèles d'email d'un workspace, à trous (`CRM-063` tranche 1, migration 55) | `workspaces`, `app.is_workspace_member`, `app.workspace_role` ; **aucune dépendance de service** — la validation des trous est une CONTRAINTE, `app.mail_template_variables_inconnues`, et non un contrôle d'écran |
| `public.render_mail_template_sample` | aperçu d'un modèle sur le jeu d'exemple, pour le composer des séquences (`CRM-125` T2, migration 145) | `mail_templates`, `mail_outbound_identities` — lues **sous la RLS de l'appelant**, `security invoker` ; aucune affaire ni aucun contact lus ; **aucune dépendance de service** |
| `public.rendre_modele_email` | rendu d'un modèle sur une affaire, avec l'inventaire des trous nuls (`CRM-063` tranche 2a, migration 56) | `mail_templates`, `cards`, `channels`, `workflow_steps`, `workflow_nodes_catalog`, `contacts`, `organizations`, `mail_outbound_identities` — toutes lues **sous la RLS de l'appelant**, la fonction étant `security invoker` ; **aucune dépendance de service**, et aucun prédicat d'autorisation recopié |
| Écrans de coûts (webapp) | histogramme du track, détail par occurrence, cumul du workspace | PostgREST ; **agrégation calculée après RLS**, jamais par la clé de service |
| Onglet « À saisir » (webapp) | saisie en série des coûts réels, sur les deux écrans à onglets (`docs/SPEC-costs.md` §4.8) | PostgREST ; **une seule lecture**, dont le droit d'écriture de chaque ligne est une COLONNE CALCULÉE de la base (`public.reel_saisissable`, migration 52), jamais un rôle relu par l'écran |
| `card_revenues`, `card_revenue_actuals` | lignes de recette d'une affaire et leurs réels (`CRM-108`, migration `0095`, `docs/SPEC-recettes.md` §2) | `cards`, `app.can_read_card`, `app.can_write_card` ; devise de l'affaire, verrouillée tant qu'une ligne existe |
| `public.rentabilite_affaires` | recettes, coûts et personnel d'une affaire par devise, sur une période (`docs/SPEC-recettes.md` §5) | `card_revenues`, `card_costs`, `public.valued_time`, toutes lues **sous la RLS de l'appelant** (`security invoker`) ; **réservée aux administrateurs de l'espace** (`42501` sinon), parce que la marge soustrait le coût de toute l'équipe |
| Écran « Rentabilité » et blocs « Recettes » / « Rentabilité » de la fiche (webapp) | rapport track › channel › affaire, onglet « À saisir » des recettes (`docs/SPEC-recettes.md` §6) | PostgREST ; la marge, le taux et le caractère partiel sont appliqués par une fonction pure de la webapp — la base ne rend que des sommes ; droit d'écriture par la colonne calculée `public.recette_saisissable` |
| Outils `recettes` du connecteur (`mcp`) | huit outils de la famille `recettes` (`docs/SPEC-mcp.md` §9.2) | les mêmes tables et la même fonction, sous le jeton interne de la personne ; aucune dépendance nouvelle |
| Outils `affaires` du connecteur, en lecture (`mcp`, `CRM-104` T2.a) | sept consultations : liste, fiche, fil unifié, commentaires, activités, affaires figées, « Ma journée » (`docs/SPEC-mcp.md` §9.2 bis) | `cards`, `card_events`, `card_comments`, `card_activities`, `card_contacts`, `card_field_values`, `form_fields`, `workflow_steps`, `public.cards_figees` — les lectures de la webapp, sous le jeton interne ; le fil est fusionné à la lecture comme dans la webapp (décision 209) ; une ancre `autres` facultative (`channel`) n'est résolue que si elle est donnée ; aucune dépendance nouvelle |
| Outils `affaires` du connecteur, en écriture (`mcp`, `CRM-104` T2.b) | douze gestes : créer, commenter, consigner et corriger une activité, modifier l'en-tête et les réponses, déplacer, changer de channel, sommeil, réveil, lier et délier un contact, corbeille (`docs/SPEC-mcp.md` §9.2 ter) | `creer_affaire`, `move_card`, `move_card_to_channel`, `snooze_card`, `wake_card` ; `cards`, `card_comments`, `card_activities`, `card_activity_participants`, `card_contacts`, `card_field_values` (`upsert` sur `(card_id, field_id)`) — les gestes de la webapp, sous le jeton interne ; genre d'ancre `activity` ; étape et responsable désignés par leur nom, résolus dans l'affaire ; aucune dépendance nouvelle |
| Outils `structure` et recherche du connecteur (`mcp`, `CRM-104` T1) | douze outils : `crm_search`, lecture des tracks, channels et workflows, création, modification, corbeille (`docs/SPEC-mcp.md` §9.2 quater) | `public.recherche_globale` filtrée ligne à ligne par `public.mcp_is_allowed` sur la famille de l'objet ; `tracks`, `channels`, `workflows`, `workflow_steps`, `workflow_transitions`, `form_fields`, `workflow_transition_required_fields` ; genre d'ancre `workflow` ; écritures réservées par la RLS aux administrateurs ; aucune dépendance nouvelle |
| Outils `contacts` du connecteur (`mcp`, `CRM-104` T3) | quatre outils : lister, lire, créer, modifier un contact (`docs/SPEC-mcp.md` §9.2 quinquies) | `contacts`, `card_contacts` — les lectures et écritures du carnet, sous le jeton interne ; ancre `organisation` facultative ; aucune suppression (le CRM ne sait que détruire) ; aucune dépendance nouvelle |
| Outils `objectifs` du connecteur (`mcp`, `CRM-104` T6) | six outils : tableaux et canevas en texte, ajout d'un bloc et d'une flèche, modification d'un bloc, archive d'un tableau (`docs/SPEC-mcp.md` §9.2 nonies) | `goal_boards`, `goal_blocks`, `goal_links` — les gestes du canevas, sous le jeton interne ; bloc neuf placé à droite des blocs existants ; jamais la géométrie ni la couleur ; genre d'ancre `block` ; aucune suppression d'un bloc ni d'une flèche ; aucune dépendance nouvelle |
| Outils `temps` du connecteur (`mcp`, `CRM-104` T5) | trois outils : saisies d'une période, rapport valorisé, une case de la grille (`docs/SPEC-mcp.md` §9.2 octies) | `time_entries` (lecture, `POST`, `PATCH`, `DELETE` de la case), `public.valued_time` ramené aux tracks de l'espace — les gestes de la grille, sous le jeton interne ; la personne désignée par son nom ; période bornée à 93 jours ; plafond journalier et `app.can_write_time_entry` tenus par la base ; aucune dépendance nouvelle |
| Outils `budgets` du connecteur (`mcp`, `CRM-104` T4) | neuf outils : budgets et leur détail, lignes de coût d'une affaire, « à saisir », ajout et correction d'une ligne et d'une dépense réelle, solde (`docs/SPEC-mcp.md` §9.2 septies) | `budgets`, `budget_occurrences`, `card_costs`, `card_cost_actuals` — les lectures et écritures des écrans « Coûts », sous le jeton interne ; genres d'ancre `cost`, `cost_actual` et `occurrence` ; cumuls par budget, jamais entre devises ; refus de rattachement nommés ; aucune suppression ; aucune dépendance nouvelle |
| Outils `organizations` du connecteur (`mcp`, `CRM-114` T4) | quatre outils : lister (avec le nombre de contacts), lire (avec les contacts), créer, modifier une organisation (`docs/SPEC-mcp.md` §9.2 sexies) | `organizations`, compte embarqué `contacts(count)`, `contacts` — les lectures et écritures de l'onglet « Organisations », sous le jeton interne ; domaine mis en minuscules comme l'écran ; écritures réservées par la RLS au business developer et à l'administrateur ; `crm_search` filtre désormais un résultat `organisation` par `organizations` (décision 666) ; aucune suppression ; aucune dépendance nouvelle |
| Outils `workflows` du connecteur (`mcp`, `CRM-118` T2.a) | dix outils : lister les workflows, créer un workflow ou le workflow de départ, ajouter, régler, réordonner et retirer une étape, déclarer, régler et retirer une transition (`docs/SPEC-mcp.md` §9.2 undecies) | `workflows`, `workflow_steps`, `workflow_transitions`, `public.creer_workflow_de_depart` — les écritures de l'éditeur de workflows, sous le jeton interne ; famille `workflows` (migration `0129`), distincte de `structure`, qui garde la lecture d'un workflow ; genres d'ancre `step`, `transition`, `node` ; l'étape initiale éteinte puis allumée ; un déplacement en une écriture, le milieu de deux voisines ; retraits définitifs (exception assumée, décision 754) ; renommer, archiver, copier et changer le workflow d'un channel attendent leur écran (décision 756) ; aucune dépendance nouvelle |
| Outils `workflows` du connecteur, le formulaire (`mcp`, `CRM-118` T2.b) | huit outils : lire le formulaire et sa grille, prévisualiser une exigence, déclarer, modifier, déplacer et archiver un champ, régler sa visibilité à une étape, exiger un champ pour une transition (`docs/SPEC-mcp.md` §9.2 undecies) | `form_fields`, `form_field_rules` (`upsert` sur la clé champ × étape, retrait pour le défaut), `workflow_transition_required_fields` (`POST` simple, retrait), `public.previsualiser_exigence` — les écritures de l'éditeur, sous le jeton interne ; genre d'ancre `field` ; ni la clé ni le type d'un champ ne changent ; les choix vérifiés comme l'éditeur ; les outils de checklist attendent `CRM-068` T3b ; aucune dépendance nouvelle |
| Outils `workflows` du connecteur, les checklists d'étape (`mcp`, `CRM-118` T2.b, après `CRM-068` T3b) | quatre outils : ajouter un point à une étape, le renommer ou le réordonner, l'exiger pour une transition ou ne plus l'exiger, l'archiver (`docs/SPEC-mcp.md` §9.2 undecies) | `workflow_step_checklist_items`, `workflow_transition_required_checklist_items` — les écritures de `administration-checklists.ts`, sous le jeton interne ; genre d'ancre `checklist_item` ; l'ajout après le dernier point, archivés compris ; l'ordre parmi les points non archivés ; désarchiver reste un geste d'écran ; aucune dépendance nouvelle |
| Outils `workflows` du connecteur, les versions (`mcp`, `CRM-118` T2.c) | six outils : lister les versions, comparer deux versions, comparer une copie à sa source, planifier le remappage des affaires, publier une version, restaurer une version (`docs/SPEC-mcp.md` §9.2 undecies) | `workflow_versions`, `workflow_derivations`, `public.compare_workflow_versions`, `public.compare_workflow_with_source`, `public.plan_card_remapping`, `public.publish_workflow_version`, `public.restore_workflow_version` — les fonctions du bloc « Versions » de l'éditeur, sous le jeton interne ; genre d'ancre `version` ; instructions de remappage ordonnées comme l'écran, aucune inventée ; aucune empreinte vivante transmise ; la copie vers un track attend son écran ; aucune dépendance nouvelle |
| Outils `workflows` du connecteur, le catalogue (`mcp`, `CRM-118` T2.d) | cinq outils : lister, créer, modifier, réordonner et archiver un nœud du catalogue (`docs/SPEC-mcp.md` §9.2 undecies) | `workflow_nodes_catalog` — les écritures de l'écran « Catalogue de nœuds », sous le jeton interne ; la garde d'un nœud occupé (`node_occupied`) reconnue à son message, son code étant celui d'un refus d'accès ; jamais la clé ; le changement de workflow d'un channel attend son écran ; aucune dépendance nouvelle |
| Outils `workflows` du connecteur, l'en-tête et le channel (`mcp`, `CRM-118` T2.e) | quatre outils, après leur écran (T1.b) : renommer un workflow et le désigner par défaut, l'archiver, le copier vers un track, changer le workflow d'un channel (`docs/SPEC-mcp.md` §9.2 undecies) | `PATCH workflows` (nom, `archived_at`), `public.set_default_workflow`, `public.copy_workflow_to_track`, `public.change_channel_workflow` — les écritures de l'en-tête de l'éditeur et du panneau de l'arborescence, sous le jeton interne ; la garde d'archivage de la migration `0130` traduite (`workflow_in_use`, `workflow_is_default`) ; le mapping ordonné comme l'écran, rien de deviné, et un mapping incomplet relu pour nommer les étapes occupées oubliées ; la perte des réponses seulement sur `discard_field_values` explicite ; rétablir reste un geste d'écran ; aucune dépendance nouvelle |

**Flux, et le seul point délicat.** L'écran de cumul du workspace lit `card_costs` avec le **jeton
de l'appelant** et agrège côté client, ou par une vue soumise à la RLS. Il n'existe aucun chemin où
un total serait calculé avec un privilège supérieur à celui du lecteur : un total exact qui
divulguerait par soustraction un budget fermé est un défaut d'autorisation.

**Compromis assumé :** agréger côté client suppose de descendre les lignes lisibles. Le volume est
borné par le nombre d'affaires du workspace, et la pagination reste due le jour où il croîtra —
consigné ici plutôt que découvert en production.

## 7 ter. Analytique de conversion — composants et flux

Ajouté le 2026-08-30 par `CRM-066` (`docs/SPEC-analytique.md`, décisions 562, 565 et 566). **Lacune
comblée par la tranche 3 b : les tranches 2 a à 3 a avaient livré la fonction, le module et l'écran
sans les inscrire ici.**

**Aucun service, aucun conteneur, aucune dépendance nouvelle**, et aucune table non plus : l'unité
n'ajoute qu'une **fonction** et des lectures. Le choix de ne pas introduire de bibliothèque de
graphique est celui déjà écrit au §7 bis, et il vaut ici aussi — l'entonnoir se rend en tableaux.

| Composant | Rôle | Dépendances |
|---|---|---|
| `public.entonnoir_conversion()` (migration 73) | agrégat de l'entonnoir au grain `(channel, nœud, devise)`, avec la probabilité effective résolue à trois niveaux | `cards`, `workflow_steps`, `workflow_nodes_catalog`, `channels`, `tracks` — toutes lues **sous la RLS de l'appelant**, la fonction étant `security invoker`, `stable`, `search_path` vide, `anon` révoqué **nommément** |
| `webapp/src/lib/analytique.ts` | replie l'agrégat par nœud et par devise, dérive le prévisionnel pondéré et le taux de conversion des affaires décidées, lit le catalogue pour **nommer** les nœuds vides | PostgREST ; **aucune règle recopiée** — un contrôle statique de `scripts/verify-analytique.sh` le refuse colonne par colonne |
| `webapp/src/lib/pilotage-portee.ts` | lit les channels lisibles avec leur track, et traduit entre l'adresse, le sélecteur et la restriction | PostgREST ; **aucun droit filtré** — la liste est celle que la RLS de `channels` consent |
| Écran `/pilotage` (webapp) | sélecteur de portée, deux grandeurs dérivées, un tableau par devise, les mentions | les deux modules ci-dessus ; **aucune commande d'écriture** |

**Flux, et les deux points qui comptent.**

1. **Le total est calculé APRÈS la RLS, jamais par la clé de service.** C'est le point même de
   `security invoker` : deux appelants aux droits différents obtiennent deux totaux différents —
   mesuré, 381 042,50 EUR contre 344 892,50. Un total « complet » divulguerait par soustraction
   l'existence et le montant d'une affaire fermée. La règle est la même qu'au §7 bis pour les coûts.

2. **La portée est repliée par le client, jamais demandée au serveur.** La fonction n'a **aucun
   paramètre** : elle rend le grain le plus fin, et le track comme le channel s'en déduisent par
   sommation (`docs/SPEC-analytique.md` §5.2, §8 bis.3). Changer de portée n'émet donc aucune
   requête. Un paramètre `p_track_id` aurait posé une **seconde définition** de la restriction, à
   côté de celle du module — le mode de défaillance qu'INC-138, INC-241 et la décision 560 ont déjà
   coûté au dépôt.

**Compromis assumé, et sa borne est différente de celle du §7 bis.** L'écran descend l'agrégat, non
le portefeuille : le volume est borné par `channels × nœuds × devises présentes` — **seize** lignes
mesurées sur le seed pour 39 affaires —, et non par le nombre d'affaires. C'est ce qui distingue
cette lecture d'un téléchargement du portefeuille, que `CLAUDE.md` §21 interdit dès que le volume
croît. La pagination n'est donc pas due ici ; elle le deviendrait si un espace de travail portait
des centaines de channels.

## 7 quater. Les capacités lues par l'interface — composants et flux (`CRM-093`)

*Décision 628 ; `docs/SPEC-droits-interface.md` ; migrations 91 et 92 ; `docs/DESIGN_SYSTEM.md` §5.59.*

**Le principe.** L'interface ne déduit jamais un droit d'un rôle. Elle lit des **capacités** que la base calcule avec
les fonctions mêmes de la RLS, sur la ligne qu'elle rend : `ecriture_permise` de `channels` et de `cards`
(`app.can_write_channel`, droits fins compris), `administration_permise` et `edition_permise` de `workspaces`. Les
quatre sont des colonnes calculées `stable` et **`security invoker`** : une ligne que la RLS ne rend pas n'apprend
rien de plus. La règle reste la politique ; la colonne n'est qu'une aide d'affichage.

**Les composants.** `webapp/src/lib/capacites.ts` porte les quatre états (`permise`, `refusee`, `en-lecture`,
`inconnue`), les lectures (l'espace par la coquille, une ligne, une lecture groupée pour la corbeille) et
`proprietesCommande`. La coquille fournit les capacités de l'espace par `ContexteEspace` ; un écran de channel ou
d'affaire lit la sienne et la fournit à ses blocs par `FournisseurRefus` / `useRefus`. `MotifLectureSeule` rend le
motif une fois par bloc.

**Les flux.** Chaque capacité est une requête **à part** de la lecture de l'écran : une colonne absente — un cache de
schéma périmé après une livraison partielle — ne fait tomber que l'aide, jamais l'écran. Une capacité illisible est
`inconnue` et laisse la commande offerte : le serveur répond.

**Compromis connus.** Une requête de plus par écran de channel ou d'affaire, et une par corbeille. Le refus serveur
reste la seule garantie (`CLAUDE.md` §10) : une capacité lue au chargement peut avoir changé au moment du clic, et
l'écran traduit alors le refus comme avant. Garde de source : `commandes-refusees.test.ts` (INC-279) interdit qu'un
`disabled` posé après la capacité ne la rallume.

## 7 quinquies. Déplacer un track d'un espace à un autre — composants et flux (`CRM-162`)

*Écrit le 2026-11-21 avec le code de T1.* `docs/SPEC-deplacement-track.md` ; `docs/SCHEMA.md` « Migration `0197` ».

- **Le geste est en base, en une transaction** : `public.move_track`, `SECURITY DEFINER`, au super-administrateur seul. Il
  recalcule les refus de l'aperçu (`public.track_move_preview`), apparie ou crée les référentiels à l'arrivée, puis réécrit
  l'espace de chaque ligne du périmètre, des parents aux enfants. Les clés composites sont **différées** pour la seule
  transaction, puis contrôlées avant la fin (`set constraints all immediate`) : une violation est un refus lisible, pas un
  échec au commit.
- **Les gardes des déclencheurs** — l'immuabilité de l'historique, l'identité d'un commentaire ou d'une saisie — lisent le
  drapeau de transaction `app.track_move` et laissent passer le seul déplacement. Le patron est celui des drapeaux
  `app.trash_purge` et `app.common_value_tsv_recompute`. Le drapeau n'est posé que par des fonctions `SECURITY DEFINER`, pour
  leur transaction.
- **L'ancienne adresse d'une affaire** reste servie : le serveur de messagerie remet toujours ses mails à la boîte de l'espace
  quitté ; le classement (`classer_message_automatiquement`, règle 1 bis) y lit l'alias (`card_address_aliases`) et fait
  passer le mail dans l'espace de l'affaire (`app.move_message_to_workspace`).
- **La redirection d'une adresse de l'application** (décision 967, `CRM-161`) lit `track_moves` par
  `public.track_current_address`, sous la RLS du track. *Écrit avec T3* : la route d'un track (`RouteTrack`), quand le track
  est introuvable dans l'espace de l'adresse (le filtre de `CRM-161`), lit cette adresse (`useResolutionTrack`,
  `webapp/src/lib/deplacement-track.ts`) et remplace la sienne — le channel, la vue, les paramètres et l'ancre gardés ;
  l'écran reste en chargement le temps de la lecture. Qui ne lit pas le track à l'arrivée n'obtient aucune ligne, et reste
  sur « introuvable ».
- **L'écran** (T2, *écrit le 2026-11-21*) : le bloc « Tracks » de la fiche d'un espace (`webapp/src/app/PlateformeTracks.tsx`)
  lit `public.platform_list_tracks` (migration `0198`), puis l'aperçu, puis envoie `move_track` ; il ne calcule aucun droit
  (`webapp/src/lib/deplacement-track.ts`) — la base tranche, et ses refus sont classés par un dictionnaire fermé. Le journal
  de la plateforme et l'historique d'une affaire lisent les noms des deux espaces dans la ligne écrite, sans relire les
  espaces.
- **Compromis connus** : les référentiels créés à l'arrivée y restent après un retour ; un workflow commun non identique est
  copié sans ses versions publiées, ses modèles ni ses suggestions ; le geste verrouille le track, ses channels et ses
  affaires le temps de la transaction.

## 8. Chiffrement des secrets

Les mots de passe IMAP/SMTP sont chiffrés via **Supabase Vault** : l'application ne stocke
qu'un identifiant de secret, et seul `mail-sync` (rôle `service_role`) peut le déchiffrer.

**Point tranché par `CRM-004`** (`docs/JOURNAL.md`, décision 23). L'extension `supabase_vault`
**0.3.1 est présente dans l'image épinglée** `supabase/postgres:17.6.1.136` : déjà installée,
préchargée par le serveur, et fonctionnelle de bout en bout. Le repli `pgcrypto` envisagé est
**abandonné** : entretenir un second chemin de chiffrement que rien n'obligerait à exercer
reviendrait à ne jamais l'éprouver avant le jour où il servirait. `pgcrypto` reste installé pour
`gen_random_uuid()`.

Deux protections se cumulent, et ne se remplacent pas :

1. **Le schéma `vault` est hors de portée d'`anon` et d'`authenticated`**, refusés dès l'accès au
   schéma — donc aucun chemin PostgREST n'atteint le chiffré ni le déchiffré. Seul `service_role`
   lit `vault.decrypted_secrets` et appelle `vault.create_secret`.
2. **La colonne `secret_id` de `mail_accounts` et `mail_outbound_identities` reste révoquée en
   lecture pour `authenticated`.** Ces tables vivent dans `public`, que PostgREST expose : sans ce
   `REVOKE`, un membre légitime du workspace lirait la *référence* du secret d'un collègue.

**Clé racine — contrainte d'exploitation.** La clé est engendrée au premier démarrage par
`/usr/lib/postgresql/bin/pgsodium_getkey.sh` et déposée dans
`/etc/postgresql-custom/pgsodium_root.key`, c'est-à-dire dans le volume `db-config` — **hors de
`PGDATA`**. Une sauvegarde de la seule base ne restitue donc aucun secret : le chiffré subsiste,
le déchiffrement échoue. Voir §10 et `docs/PROD_MIGRATIONS.md`.

Les preuves sont rejouables : `scripts/verify-vault.sh`.

## 9. Déploiement

| Environnement | Assemblage | Particularités |
|---|---|---|
| Développement | `docker-compose.yml` + `docker-compose.dev.yml` | Studio, Keycloak préchargé, Stalwart, Roundcube, MinIO, Vite en HMR, seed complet |
| Production | `docker-compose.yml` + `docker-compose.prod.yml` | Caddy et TLS, images buildées, aucun outillage de développement, aucun seed |
| Production — cellule Spark `crm` | les deux précédents + `docker-compose.spark.yml` | Caddy en clair sur `SPARK_HTTP_PORT`, TLS porté par la Forge ; MinIO **interne** sans port publié ; Kong à un processus ; une limite mémoire par service ; environnement fusionné depuis `/etc/spark/env` et `/run/spark/secrets` (`CRM-090`) |

En production, **seul Caddy publie des ports** (`80` et `443`) : Kong n'est atteint que par le
réseau interne de la pile, et aucun accès PostgreSQL n'est publié. En développement, tous les ports sont publiés
sur `DEV_BIND_ADDRESS` (`127.0.0.1` par défaut).

Le stockage vise **S3 dans les deux environnements** — MinIO en développement, fournisseur réel en
production. Le repli sur système de fichiers n'est pas utilisé, afin que les deux environnements
empruntent le même chemin de code (`docs/JOURNAL.md`, décision 13).

**La cellule Spark `crm` est la production réelle** (`docs/SPEC-deploiement-spark.md`, décision
567). Elle impose ce qu'un hôte générique n'impose pas : Docker rootless, aucun port sous 1024, TLS
terminé par la Forge, 2 Gio de mémoire et 10 Gio de disque, variables et secrets posés par la seule
console du plan de contrôle. Le troisième fichier Compose n'en porte que les différences. Faute de
S3 fourni, le stockage y vise un **MinIO interne** : c'est le seul mode où `scripts/backup.sh`
emporte les objets. Faute de mémoire, **ClamAV n'y est pas déclaré** — une pièce jointe reçue y
reste `pending`, donc non téléchargeable : le produit échoue fermé. Les chiffres de capacité
mesurés sont au §8 de la spécification.

Dans la cellule, **aucun `.env` n'est écrit** : `./runProd.sh --spark` fusionne le gabarit,
`/etc/spark/env` puis `/run/spark/secrets` dans un `tmpfs` du compte, en `600`, et soumet le
résultat aux mêmes gardes. `env_file` n'est **pas** posé sur chaque service, contrairement au
gabarit du dossier de cellule : il remettrait tous les secrets à tous les conteneurs, quand
l'interpolation remet à chacun ce qu'il consomme — répartition figée par `scripts/verify-spark.sh`.
La webapp est construite **dans la cellule** depuis `CRM-147` (décision 909 ; `docs/SPEC-deploiement-spark.md` §5.1 bis) :
la livraison prend un **condensé choisi** (`livrer.sh --revision`, obligatoire), `/srv/crm` est le clone git de la
cellule, que `spark-docker` met à jour avec sa propre clé et place sur le condensé (`checkout --detach`, jamais
`git clean` ni `reset --hard`), et la webapp se bâtit dans un conteneur jetable `node:24-alpine` borné à 2 Go et 2
cœurs. *Avant `CRM-147`, elle l'était sur le poste, la cellule n'ayant pas Node.* **Realtime y tourne sur une image dérivée** : la cellule ne dispose que de 65 536 UID, et
ni les fichiers que l'image d'origine attribue à `nobody` (65534), ni le `sudo -u nobody` de ses
migrations n'y fonctionnent. L'image dérivée renumérote `nobody` en 64000, en une seule couche ;
elle est construite sur le poste et chargée dans la cellule (décisions 571 et 575).

Les migrations de production ne s'appliquent **jamais** d'elles-mêmes : `APPLY_MIGRATIONS=false` est
l'invariant du fichier d'environnement de production, et `runProd.sh` refuse de démarrer sans lui.
Elles s'appliquent dans une **fenêtre de maintenance** ouverte par un geste explicite — accès fermé,
contrôles de données préalables, **instantané de la machine virtuelle**, `./runProd.sh --migrate`,
vérifications du §5, réouverture. Le retour arrière de la fenêtre est la restauration de cet
instantané, avec la perte assumée de ce qui a été écrit pendant (`docs/JOURNAL.md`, décision 489 ;
`docs/PROD_MIGRATIONS.md` §3.1 et §6). `--migrate` est livré par `CRM-087` : le script surcharge
`APPLY_MIGRATIONS` pour la seule invocation, force la recréation du `migrations-runner` et exige la
confirmation d'instantané (« oui » demandé au terminal, `--instantane-verifie` hors terminal). La
voie manuelle fichier par fichier reste décrite au §3.3 du contrat, pour appliquer une migration
isolée hors fenêtre.

**Le premier déploiement est un cas à part, et il est mesuré** (décision 570). Sur une base vierge,
la pile entière ne démarre pas : PostgREST ne charge pas son cache de schéma tant que le schéma
`app` de la migration 1 n'existe pas, et `mail-sync` dépend de lui. `--migrate --premier-deploiement`
ne démarre donc que les services dont le runner dépend, **mesure** que le schéma `public` ne porte
aucune table — ce qui remplace la confirmation d'instantané, sans objet sur une base vide —, migre,
recrée PostgREST sur le schéma migré, puis démarre la pile entière. Sur une base peuplée, il refuse.

## 10. Reprise et continuité

- **Base** : sauvegarde `pg_dump` chiffrée, **livrée depuis `CRM-080` tranche 1** —
  `scripts/backup.sh`, spécifié par `docs/SPEC-backups.md`. Une exécution dépose exactement une
  archive `p2enjoy-sauvegarde-<horodatage UTC>.tar.age`, chiffrée par `age` avec des clés
  **publiques** seulement : l'hôte qui sauvegarde ne peut relire aucune de ses propres archives, et
  sa compromission ne livre pas l'historique. L'archive porte un manifeste texte donnant le SHA-256
  de chaque membre, et elle n'est renommée qu'une fois entièrement écrite — un lecteur du répertoire
  de sortie ne peut jamais prendre une écriture en cours pour une sauvegarde valide.
  **La restauration est ÉPROUVÉE depuis `CRM-080` tranche 2** — `scripts/restore-drill.sh`,
  spécifié par `docs/SPEC-backups.md` §11. L'exercice refuse un format de manifeste inconnu,
  vérifie **toutes** les empreintes **avant** de restaurer quoi que ce soit, monte un environnement
  **jetable** — sans aucun port publié, sur aucun réseau de la pile —, y restaure la base et la clé
  racine, compare sept invariants avec la pile de référence, puis détruit son environnement et lui
  seul. Sa garde de destruction est **structurelle** : le `trap` ne connaît que les deux noms que
  l'exercice a lui-même retenus, et un nom déjà pris fait refuser l'exercice avant toute création.
  **Aucune restauration à un instant quelconque (PITR)** : `wal-g` est configuré dans l'image mais
  activé par aucun service de la pile ; l'activer serait une décision d'architecture.
  **Les rôles ne sont pas dans l'archive** : `pg_dump` ne porte aucun objet global. Une restauration
  recrée donc les rôles par le chemin d'amorçage de la pile — les scripts de
  `supabase/docker/volumes/db/` —, ce que l'exercice reproduit ; leurs mots de passe viennent de
  `POSTGRES_PASSWORD`, c'est-à-dire de la configuration.
- **Clé racine de Vault — obligatoire, et distincte de la base.** Le fichier
  `/etc/postgresql-custom/pgsodium_root.key`, porté par le volume `db-config`, ne se trouve
  **pas** dans `PGDATA` : il doit être sauvegardé séparément, et avec les mêmes précautions qu'un
  secret. Mesuré par `scripts/verify-vault.sh` : PGDATA restauré sans cette clé, le chiffré est
  toujours en base et le déchiffrement échoue (`invalid ciphertext`). Une restauration qui
  l'omettrait rendrait **tous** les comptes de messagerie irrécupérables — il faudrait ressaisir
  chaque mot de passe. **`scripts/backup.sh` ne se contente plus de le recommander : il REFUSE de
  produire une archive dont cette clé serait absente** (`docs/SPEC-backups.md` §3.2, refus R11), un
  avertissement n'ayant jamais empêché personne de sauvegarder la seule base.
  **ET LA RESTAURATION LE PROUVE DÉSORMAIS PLUTÔT QUE DE L'AFFIRMER.** Le déchiffrement effectif
  d'un secret de Vault est l'invariant central de `scripts/restore-drill.sh`, parce qu'il est le
  **seul** qui voie une clé racine perdue : mesuré le 2026-08-20, une base restaurée avec une clé
  tirée au hasard rend `pg_restore` sans aucune erreur, et **tous** les autres invariants
  identiques — 36 tables, 103 politiques RLS, 3 utilisateurs, 41 cards, 4 messages, 5 secrets. Un
  exercice qui compterait des lignes rendrait donc vert sur une archive irrécupérable
  (`docs/SPEC-backups.md` §10, mesure M12). La clé racine doit en outre être en place **avant le
  premier démarrage** du cluster restauré : `pgsodium_getkey.sh` en fabrique une au hasard si le
  fichier manque, et la déposer ensuite ne répare rien.
- **Exploitation — supervision, runbook et rotation, livrées depuis `CRM-080` tranche 3.**
  `scripts/backup-supervision.sh` observe le répertoire de sortie et rend un verdict : présence,
  fraîcheur, forme, nombre de destinataires, effondrement de taille, résidu d'écriture, dérive de
  rétention, copie hors site, et âge du dernier exercice de restauration réussi. **Il ne lit aucune
  clé privée** : l'en-tête `age` est en clair, si bien qu'il peut tourner sur l'hôte de sauvegarde
  lui-même sans annuler la propriété qui veut que cet hôte ne puisse relire aucune de ses archives.
  **La fraîcheur se calcule sur l'horodatage porté par le NOM, jamais sur la date de modification** :
  mesuré le 2026-08-20, une copie hors site faite par `cp` reçoit un `mtime` frais, et une
  supervision qui jugerait sur lui déclarerait « à jour » une copie vieille d'un mois qu'on vient de
  recopier — c'est-à-dire manquerait exactement le sinistre qu'elle existe pour détecter.
  Ses **trois codes de retour sont distincts** — `0` vert, `1` alerte, `2` configuration
  inutilisable — parce que les confondre ferait chercher un incident de sauvegarde là où il y a une
  faute de frappe.
  **Ce que la supervision ne prouve JAMAIS, c'est la restaurabilité** : le manifeste et ses
  empreintes sont à l'intérieur du chiffré, et les observer exigerait la clé privée. C'est
  `scripts/restore-drill.sh`, sur le poste distinct qui la détient, qui la prouve — et le contrôle
  S9 surveille qu'il tourne, sur une empreinte de succès écrite par le déclencheur.
  Les opérations manuelles vivent dans `docs/RUNBOOK-sauvegardes.md` (`CLAUDE.md` §12) :
  planification quotidienne et supervision horaire sous `systemd` ou `cron`, copie hors site,
  rotation des destinataires `age` — qui **ajoute avant de retirer** et **conserve les clés privées
  anciennes**, une archive ancienne ne s'ouvrant pas avec une nouvelle clé —, rythme mensuel des
  exercices, conduite à tenir pour chacune des neuf alertes, et restauration d'une production en dix
  étapes humaines. **Aucune de ces opérations n'est automatisée** : `CLAUDE.md` §9 interdit toute
  écriture de production non demandée, et un script capable d'écraser une production est un script
  qui peut l'écraser par erreur.
- **Ce qui n'est PAS dans l'archive, et doit être sauvegardé ailleurs — décision du 2026-08-20.**
  Les objets globaux de PostgreSQL — les rôles et leurs mots de passe — **n'entrent pas** dans
  l'archive, et la question est désormais tranchée plutôt que laissée ouverte : ce qu'ils portent est
  une **configuration**, non une donnée ; les emporter changerait le format d'archive, donc le
  dictionnaire de refus de la restauration et les deux harnais livrés ; et la restauration reproduit
  déjà le chemin d'amorçage de la pile, ce que la tranche 2 prouve. **La conséquence est une
  obligation d'exploitation à part entière** : le `.env` de production, le fichier de destinataires
  et les clés privées `age` — anciennes comprises — se sauvegardent dans le coffre de secrets de
  l'exploitant. Une archive parfaite et un `.env` perdu ne restaurent rien
  (`docs/RUNBOOK-sauvegardes.md` §7).
- **Stockage objet** : quand il est **local** — MinIO —, son bucket entre dans l'archive de
  `scripts/backup.sh`, exporté par `docker cp`, l'image MinIO ne portant ni `tar` ni `find`. Quand
  il est **externe** — fournisseur S3, cas de production —, ses objets relèvent du fournisseur : le
  manifeste l'écrit (`depot_objet=externe`) pour qu'aucune restauration ne croie disposer de ce
  qu'elle n'a pas.
- **Messagerie** : la file `mail_outbox` est persistante ; un redémarrage reprend les envois en
  attente. L'état de synchronisation IMAP (dernier UID vu par dossier) est persisté, ce qui
  évite de retraiter l'historique après un incident.
- **Dégradation** : si `mail-sync` est indisponible, le CRM reste pleinement utilisable ;
  seules la réception et l'expédition sont suspendues, et l'état est affiché à l'utilisateur.

## 11. Données de développement

Le seed est un contrat maintenu, spécifié par `docs/SPEC-seed.md`. Il doit démontrer chaque
fonctionnalité livrée, et il est produit **par les vrais mécanismes applicatifs** :

- les personnes sont celles du LeLabs de développement, **connectées par la vraie connexion** :
  le seed n'inscrit que leurs attentes, et l'échangeur de session crée profils et appartenances
  (`CRM-092` T4) ;
- les boîtes mail de démonstration sont connectées par le même chemin que dans l'application,
  de sorte que les secrets sont chiffrés par le mécanisme réel ;
- les emails de démonstration sont **réellement envoyés** vers le serveur local, puis ingérés
  par `mail-sync` : les pièces jointes présentes dans les cards proviennent donc d'un véritable
  cycle de réception.

Aucune trace n'est fabriquée artificiellement pour simuler l'exécution d'un processus.

**Livré à ce jour (`CRM-005`, seed socle).** `supabase/seed/apply-seed.sh` pose un espace de
travail et trois personnes couvrant les trois rôles de workspace. **Révisé par `CRM-092` T4** : les
comptes vivent dans le LeLabs de développement ; le seed inscrit leurs attentes par l'API REST, puis
ouvre la session de chacune par la vraie connexion, et ce sont l'échangeur et
`public.open_sso_session` qui créent profils et appartenances : **aucun `INSERT` direct, aucun
`psql`** (`docs/JOURNAL.md`, décisions 32 et 588). Le script est **convergent** — rejoué sans doublon, il rattrape une dérive — et
refuse tout profil d'environnement autre que `dev`. Ses identifiants sont fixes et préfixés
`5eed` (décision 33). Preuves : `scripts/verify-seed.sh` (49 contrôles) et
`supabase/tests/0003_seed_socle.test.sql` (30 assertions).

La production **n'applique jamais de seed** : `docker-compose.prod.yml` ne le monte pas, et le
script refuserait de s'exécuter. Le jeu de démonstration complet est l'objet de `CRM-046`.

**Le jour du seed est le jour local** (INC-248, décisions 592 et 595). Les échéances de démonstration
sont translatées depuis le début du jour dans le fuseau de l'hôte — ou celui de `TZ` —, parce que
l'écran range « Ma journée » selon le jour du navigateur ; le jour UTC de la base laissait la
section « Aujourd'hui » vide deux heures par nuit. `scripts/lib/fuseau.sh` porte la détection du
fuseau, partagée par le seed et `scripts/verify-ma-journee.sh`.

**La suggestion de l'assistant IA** (`CRM-097` T2, `docs/SPEC-seed.md` §16) suit la même règle : elle est demandée
par l'administratrice à la vraie fonction `ai`, et le modèle est le simulateur — le seed vérifie qu'il répond avant
d'écrire, faute de quoi il appellerait le vrai serveur. **Depuis T3** (`docs/SPEC-seed.md` §16 bis), une seconde
suggestion, de portée « étapes », fait évoluer le workflow par défaut par le scénario `modification` du simulateur ;
elle porte le défaut `remapping_required` qui rend visible le choix de destination des affaires, et aucune preuve ne
l'accepte.

## 12. Choix techniques et compromis

| Choix | Motif | Compromis assumé |
|---|---|---|
| Règles métier en PostgreSQL | Une seule source de vérité, contournement impossible depuis un client | Logique en SQL, moins familière et outillage de test spécifique (pgTAP) |
| Catalogue de nœuds partagé | Rend l'analytique comparable entre channels | Un nœud partagé renommé se répercute partout : les surcharges sont explicites |
| Copie tracée des workflows vers un track | Correspond au geste demandé, et l'origine reste connue | Les copies divergent ; une évolution du workflow global ne se propage pas |
| Service mail en Python séparé | IMAP/SMTP demandent des connexions longues, incompatibles avec des fonctions courtes | Un service de plus à superviser |
| Ordonnancement par `pg_cron` | S'exécute là où vivent les données et les règles métier, et ne s'arrête pas avec un service applicatif — une purge RGPD qui ne part pas est un manquement (décision 261, INC-012, `CRM-017`) | Les tâches planifiées se testent par pgTAP et non par pytest ; le heartbeat s'amorce en quelques secondes puis passe à une cadence horaire pour ne pas créer de bruit durable (`docs/SPEC-scheduler.md`) |
| Fonctions edge au périmètre | Le socle documentaire les annonce ; elles portent l'échangeur de session du SSO (`CRM-092`) et porteront les webhooks sortants signés (décision 260, INC-007, `CRM-016` ; `CRM-073` : la base inscrit les remises — migration `0139`, `docs/SPEC-webhooks.md` §2, §4 — et la fonction `webhooks` les remettra, T2) | Un service de plus dans la pile ; la logique métier reste en PostgreSQL, `mail-sync` reste en Python |
| Secrets de messagerie en Supabase Vault | Extension présente et fonctionnelle dans l'image épinglée ; schéma `vault` hors de portée d'`anon` et d'`authenticated` (`CRM-004`) | La clé racine vit hors de `PGDATA` : elle devient une donnée de sauvegarde à part entière (§10) |
| Le SSO LeLabs seule identité, CRM client confidentiel | Une seule identité pour tous les produits de LeLabs, et aucun jeton du fournisseur sur l'appareil (décisions 578 et 586) | Le CRM dépend de la disponibilité de LeLabs pour toute nouvelle connexion ; les sessions ouvertes survivent jusqu'à leur prolongation |
| Bascule des rattachements par miroir à sens unique (`CRM-111` T2, décision 705) | Chaque étape poussée laisse `main` vert : `card_placements` est remplie et tenue par déclencheur depuis `cards` (T2.1) avant que les lectures (T2.2) puis les signatures (T2.3) n'y passent, et que les colonnes de `cards` partent (T2.4) | Pendant la transition, l'état d'une affaire existait en deux exemplaires, le second écrit par le seul déclencheur ; une écriture de plus par geste. **Close par T2.4.5 (migration `0134`)** : un seul exemplaire, le rattachement ; l'invariant « au moins un rattachement » est vérifié en fin de transaction, la clé de service et les sessions d'administration exemptées (décision 770) — le seed et les preuves posent l'affaire puis son rattachement dans deux requêtes |
| Index fractionnaire pour l'ordre des cards | Réordonnancement en une écriture | Nécessite une renumérotation lorsque les écarts deviennent trop petits |
| Dédoublonnage par `Message-ID` | Un message arrive souvent par deux boîtes | Les expéditeurs non conformes sans `Message-ID` exigent une empreinte de repli |

## 12 bis. Conventions de nommage — la langue des identifiants

Arbitrées par le responsable le 2026-10-24 (`docs/JOURNAL.md`, décision 658 ; écart constaté : INC-286). **La frontière
est le contrat** : tout ce qui est stocké ou exposé hors du code qui l'écrit est nommé **en anglais** ; le code qui
l'emploie est écrit **en français**. Ces règles valent pour tout objet **nouveau**. L'existant non conforme est un écart
recensé, migré par lots selon le plan d'INC-286, jamais renommé au passage d'une unité qui ne le prévoit pas.

| N° | Objet | Règle | Exemples conformes |
|---|---|---|---|
| 1 | **Tables** | anglais, `snake_case`, au pluriel, préfixées par l'objet parent | `cards`, `card_costs`, `mail_messages`, `workflow_steps` |
| 2 | **Colonnes** | anglais, `snake_case` ; suffixes : `*_at` horodatage, `*_on` date, `*_by` profil, `*_id` clé étrangère, `is_*` booléen ; **une notion garde un seul nom** partout | `created_at`, `received_on`, `settled_by`, `is_recurrent`, `currency` (jamais `devise`) |
| 3 | **Fonctions publiques** (`/rpc`) | anglais ; un geste `<verbe>_<objet>`, une lecture par ce qu'elle rend, une famille par son préfixe | `move_card`, `snooze_card`, `stale_cards`, `platform_*`, `mcp_*` |
| 4 | **Fonctions internes** (`app`) | anglais ; droits `can_<verbe>_<objet>` et `is_*` ; déclencheurs `<table>_<before\|after>_<opération>` ou `<table>_<verbe>` ; gardes `require_*` ; variante pour un tiers `*_for` | `can_read_card`, `is_workspace_admin`, `cards_assign_position`, `card_comments_before_insert`, `require_superadmin` |
| 5 | **Codes d'erreur** | anglais, `<objet>_<état>` ; le code est un contrat, le message lu par l'utilisateur est une traduction de la webapp | `card_not_found`, `same_workflow`, `transition_not_allowed` |
| 6 | **Valeurs d'énumération** | anglais, `snake_case` ; un événement au participe passé ; le libellé affiché est toujours traduit | `open`, `won`, `lost`, `queued`, `created`, `moved` |
| 7 | **Politiques RLS** | `<table>_<select\|insert\|update\|delete>_<qualificatif anglais>` | `cards_select`, `budgets_update_admin`, `mail_templates_insert_writer` |
| 8 | **Connecteur MCP** | outils `crm_<objet>_<verbe>` ; familles et actions de la matrice en anglais (règle 6), traduites à l'écran | `crm_card_move`, `crm_card_revenue_add` |
| 9 | **Code applicatif** — webapp (composants, modules, fonctions, variables), code Python, scripts, fichiers de tests | **français**, avec le vocabulaire de l'interface : « affaire » et non `card`, « rattachement » ; `Track` et `Channel` restent, ce sont des noms du produit | `MaJournee`, `lireEntonnoir`, `creerBudget`, `autorisation.py`, `affaires-figees.spec.ts` |
| 10 | **Un lot de conversion** | couvre **le domaine entier** : tout ce que le domaine stocke ou expose — tables, colonnes, valeurs, codes, **formats de documents** (JSON), **protocole** (routes, clés de corps, en-têtes), journaux, variables d'environnement, simulateurs — **et** le code qui les écrit ou les lit ; **jamais un domaine à demi converti**, ni deux vocabulaires pour un même mot (décision 1076). Le relevé est **exhaustif**, au catalogue **et** au code, se **rejoue**, et la clôture est **prouvée par un balayage** qui ne trouve plus aucun ancien nom | `INC-286` lot 4 (`docs/SPEC-ia.md` §18) |
| 11 | **Contraintes et index** | anglais, `<table>_<colonne(s)>_<nature>` ; natures `pkey`, `fkey`, `key` (unicité), `check`, `idx` ; un suffixe qui dit la règle (`_bounds`, `_consistent`, `_not_empty`) remplace la nature quand il l'éclaire ; **le nom d'une contrainte est un contrat** (il sort dans le message d'une violation et dans les tests) ; arbitrée le 2026-12-01 (`docs/JOURNAL.md`, décision 1128 ; `docs/SPEC-colonnes-anglais.md` §4) | `cards_workspace_id_fkey`, `mail_templates_name_bounds`, `mail_sequence_steps_delay_bounds`, `card_costs_unsettled_idx` |

**Ce que la frontière laisse en français** : les textes de l'interface, la documentation, le journal, les messages de
commit, les commentaires de code. **Ce qu'elle laisse en anglais par nature** : les noms imposés par un outil
(`created_at` de Supabase, les crochets d'un framework, les clés d'un format standard).

**Un code français qui emploie un contrat anglais ne le traduit pas** : `supabase.from('cards')` reste tel quel, et la
fonction qui l'appelle s'appelle `lireAffaires`. Le passage d'une langue à l'autre se fait à la frontière, une fois.

**Les fonctions publiques en anglais — `INC-286` lot 6 (migration `0216`, décisions 1107 et 1125).** Toutes les fonctions `/rpc` portent un nom anglais (règle 3), leurs **paramètres** `p_*` et les **colonnes qu'elles rendent** (règle 2) aussi, et les colonnes calculées exposées par PostgREST suivent `is_*` (`is_writable`, `is_editable`, `is_administrable`, `is_actual_writable`, `is_manageable`). La table de correspondances est `docs/SPEC-fonctions-publiques-anglais.md` §3 et §10 (source unique : `scripts/lib/fonctions-anglais-noms.txt`) ; la garde de clôture est `scripts/verify-fonctions-anglais.sh` (catalogue ET fichiers). **Restent français, par décision** : les clés `seuil_jours` et `retard_jours` de la charge des événements `stalled` (une donnée stockée : lot de données), les codes d'erreur (lot 7, migration `0217`) et les fonctions internes `app.*` (lot 8).

## 13. Commandes de lancement

Voir `README.md` §5. Résumé : `./runDev.sh`, `./runProd.sh`, `./resetMe.sh`,
`npm run types:generate`, `npm run types:check`, `npm run typecheck`, `npm run build`, et les
commandes de test livrées par `CRM-008` — `npm run test:sql`, `test:unit`, `e2e:api`, `e2e:ui`,
`e2e:report` (`README.md` §7, `docs/SPEC-test-harness.md` §9) — auxquelles `CRM-050` ajoute
`npm run e2e:mail`, projet Playwright qui ne parle qu'aux serveurs de messagerie.
**Captures (`CRM-122`, `docs/SPEC-captures.md`)** : `e2e:ui` écrit ses captures dans `e2e/output/<unité>/` et ne les
recopie dans `docs/captures/` que sur demande — `CAPTURES_UNITES=<unité>[,<unité>…]` pour l'unité qui livre,
`CAPTURES_RENOUVELLEMENT=1` pour un renouvellement, que trie `npm run captures:rapport` (rapport dans
`e2e/output/captures-rapport.md`, le bruit rendu à sa version committée).
**Verrou de campagne (INC-177, `docs/SPEC-test-harness.md` §3.9)** : `scripts/lib/campagne.sh` sépare, par un verrou hors de l'arbre
de travail et un jeton hérité, les commandes qui partagent la pile (`test:sql`, `e2e:*`, le seed, la reconstruction, le build servi) ;
`scripts/lib/campagne.sh ouvrir -- <commande>` ouvre une campagne en une fois. **Elle a une durée maximale** (INC-367, `docs/SPEC-test-harness.md` §3.16) :
`CAMPAGNE_DUREE_MAX` (21 600 s par défaut, `--duree-max`), au-delà de laquelle l'arbre de la commande est arrêté, le verrou libéré, le code 124 rendu ; les
constructions d'image des harnais passent par `borner` (`scripts/lib/borne.sh`, `VERIFY_BUILD_DELAI`). Les harnais d'unité `verify-cards.sh` et `verify-colonnes-protegees.sh` ne rejouent que les specs de leur unité (INC-368, §3.17) ; `--suites-completes` rétablit les suites entières.
Le harnais consolidé valide avant toute mutation un couple Node Linux conforme à `.nvmrc` ; si le
`PATH` hérité de WSL ne présente que `npm.exe`, il sélectionne une installation NVM locale sans
modifier le shell parent, ou refuse l'exécution avec une consigne explicite (décision 278).
`pytest mail-sync/tests` naît avec le service Python en `CRM-051` et ne fait pas partie de la DoD
de `CRM-008` (décision 277, INC-023) : un exécuteur vide ne constitue pas un harnais.
**Aucune façade `npm` ne double un script de lancement, et c'est définitif** (INC-008, close le
2026-08-13 ; `docs/JOURNAL.md`, décision 38). `npm run db:migrate`, `npm run db:seed` et
`npm run stop` avaient été annoncés : ils n'existent pas et ne seront pas ajoutés. Les migrations
sont appliquées par le `migrations-runner` au démarrage, le seed par `supabase/seed/apply-seed.sh`,
et l'arrêt par `./runDev.sh --stop`. Deux façades pour un même geste font diverger la documentation
de l'une des deux ; le `package.json` reste borné à la chaîne Node — types, build, tests.

**Une pile de développement par emplacement** (`CRM-115`, `docs/SPEC-pile-par-session.md`) : `./runDev.sh` prend au
registre des sessions (`/var/tmp/p2enjoy-crm/sessions`, sous `flock`) l'emplacement de son checkout et écrit dans
`.env` son nom de projet Compose et ses quinze ports — la base est le `.env` du poste, + 100 × N. Une pile de ce
checkout déjà en marche est adoptée, jamais doublée : la base vit dans le dépôt (décision 713). La reconstruction de la
base vérifie l'emplacement avant de rien arrêter ; les harnais dérivent réseau, volumes et sondes du projet
(`projet_pile`) et écrivent sous `P2ENJOY_TMP`. Deux checkouts du même poste tiennent deux piles indépendantes
(prouvé par T5). **Compromis** : un emplacement par checkout — deux sessions dans un même checkout sont refusées, non
isolées ; la production et la cellule Spark gardent leurs noms et ne connaissent pas le registre.

Les trois scripts partagent `scripts/lib/env.sh`, qui porte la lecture du fichier
d'environnement, son amorçage et ses gardes. Le fichier visé est `.env` à la racine, ou celui que
désigne `P2ENJOY_ENV_FILE`.

| Script | Rôle | Gardes appliquées |
|---|---|---|
| `runDev.sh` | Amorce `.env` au premier lancement — chaque secret tiré au hasard, `ANON_KEY` et `SERVICE_ROLE_KEY` dérivées du `JWT_SECRET` produit — puis démarre l'assemblage de développement | Environnement complet ; profil `dev` ; `CRM_INBOUND_DOMAIN=crm.p2enjoy.test`, comme le seed |
| `runProd.sh` | Démarre l'assemblage de production | Environnement complet ; profil `prod` ; `APPLY_MIGRATIONS=false` ; **aucun amorçage**, aucun secret inventé |
| `runProd.sh --spark` | Démarre l'assemblage de la **cellule Spark** ; se combine avec chacune des options de ce tableau. **Livré — `CRM-090`** | Fichiers injectés présents et lisibles ; fusion sans ligne hors grammaire ni apostrophe ; puis les gardes de `runProd.sh` sur le résultat fusionné |
| `runProd.sh [--spark] --migrate --premier-deploiement` | Premier déploiement : services du runner seuls, mesure, migration, PostgREST recréé, pile entière. **Livré — `CRM-090`** | Refusé sans `--migrate` ; refusé si le schéma `public` porte une seule table |
| `scripts/spark/proposer.sh` | Dans la cellule : dépose sous le bloc du plan de contrôle les propositions de variables, de secrets — tirés sur place, jamais affichés — et de route | Refus si `JWT_SECRET` est déjà en service, si une proposition attend encore une décision, ou si le port est inférieur à 1024 |
| `scripts/spark/amorcer-espace.sh` | Dans la cellule : premier espace de travail et l'**attente** de son administrateur, par la clé de service ; aucun compte n'est créé — la personne devient administratrice à sa première connexion LeLabs (`CRM-092` T4, `docs/SPEC-session-sso.md` §12) ; un espace qui a déjà un administrateur n'est pas touché ; idempotent | Profil `prod` exigé ; opération d'exploitation, sur instruction explicite |
| `scripts/spark/livrer.sh` | Depuis le poste, `--revision <condensé>` obligatoire (`CRM-147`) : la cellule récupère le condensé par git dans son clone `/srv/crm`, bâtit la webapp dans un conteneur borné avec les variables publiques relues dans la cellule, remplace le contenu de `webapp/dist`, écrit `REVISION`, puis `./runProd.sh --spark` ; images dérivées bâties depuis le condensé | Condensé dans `origin/main` ; clé d'hôte de GitHub épinglée pour `spark-docker` ; répertoire de l'application préparé par `root` ; variables publiques importées ; aucun fichier suivi modifié dans la cellule ; le condensé ne suit aucun chemin de données |
| `runProd.sh --migrate` | Ouvre la fenêtre de migration : force la recréation du `migrations-runner` qui applique le répertoire et émet `notify pgrst, 'reload schema'` une seule fois en fin de passage réussi. **Livré — `CRM-087`** | Les gardes de `runProd.sh`, plus la **confirmation que l'instantané de VM est pris** (« oui » demandé au terminal, `--instantane-verifie` hors terminal) ; la surcharge de `APPLY_MIGRATIONS` vaut pour la seule invocation et n'écrit jamais dans `.env` |
| `resetMe.sh` | Détruit la base et les volumes locaux, redémarre à froid, rejoue migrations et seed | Environnement complet ; profil `dev` ; confirmation explicite (`--yes` hors terminal interactif) |
| `supabase/seed/apply-seed.sh` | Applique le seed socle par les API réelles ; convergent, ne détruit rien | Environnement complet ; profil `dev` ; pile démarrée |
| `scripts/generate-types.sh` | Régénère `webapp/src/lib/database.types.ts` depuis la base migrée, ou le compare sans écrire (`--check`) | Environnement complet ; profil `dev` ; conteneur `meta` en marche |
| `scripts/run-sql-tests.sh` | Exécute les suites pgTAP de `supabase/tests/` et **calcule** le verdict TAP, que `psql` ne rend pas | Conteneur `db` en marche ; n'écrit rien en base |
| `stalwart/provision.sh` | Pose les réglages IMAP/SMTP modifiables la limite d'envoi de développement (INC-272) et l'exemption de bannissement du réseau de la pile (INC-273), recharge Stalwart, puis crée les domaines et les trois boîtes par l'API de gestion ; convergent, ne détruit aucun message | Exécuté par le service jetable `stalwart-init` ; API de gestion joignable |

L'arrêt propre passe par `./runDev.sh --stop` et `./runProd.sh --stop`, qui conservent les
volumes. Seul `resetMe.sh` détruit des données, et uniquement en profil `dev`.

**Politique de redémarrage (`INC-375`, décision 1011).** En développement, **aucun service ne redémarre de lui-même** : `docker-compose.dev.yml` pose `restart: "no"` pour **chacun** des services (un service sans politique prendrait `unless-stopped` du fichier de base). La pile ne se lève que par `./runDev.sh` : **après un redémarrage de la machine, relancer `./runDev.sh`**. Constat d'origine : au redémarrage du 2026-11-26, Docker a relancé 17 services sur 21, mais pas `db` (`restart: "no"`) — la pile a tourné deux jours sans base. La production (`docker-compose.prod.yml`) et la cellule Spark (`docker-compose.spark.yml`) **gardent** leur politique `always` : une reprise après panne d'hôte y est voulue. `scripts/verify-restart.sh` prouve les trois sur `docker compose … config` (sans pile), cartes de référence de la production et de Spark comprises.

**Seed du jour (`INC-278`, décision 1052).** La translation des échéances du seed (§8 *duodecies bis*) n'est sûre que dans le seed ENTIER (elle part des littéraux réécrits d'abord ; rejouée seule elle glisserait deux fois). `scripts/lib/campagne.sh` consigne le jour local du dernier seed réussi (`seed.jour`, répertoire de campagne, hors de l'arbre — écrit par `reconstruire_base_dev`, `./resetMe.sh` et `seed-du-jour`) ; `seed-du-jour` rejoue `supabase/seed/apply-seed.sh` (ou `CAMPAGNE_SEED_COMMANDE`, pour les tests) si ce jour n'est pas le jour courant, `ouvrir --seed-du-jour` le fait sous le verrou, avant la commande, et libère le verrou en rendant le code si le seed échoue. Un seed interrompu ne pose pas le témoin : le passage suivant le rejoue. `apply-seed.sh` n'est pas modifié. Preuve : `docs/SPEC-test-harness.md` §3.23 bis.

**Reconstruction inachevée (`INC-379`).** `reconstruire_base_dev` pose, en prenant son verrou, un témoin `reconstruction.inachevee` dans le répertoire de campagne (hors de l'arbre) et ne le retire qu'à son constat final réussi ; `./resetMe.sh` le retire à la fin. Tant qu'il existe : la garde de campagne refuse toute commande gardée autre qu'une reconstruction (code 76, message qui nomme les commandes qui réparent), `./runDev.sh` refuse de démarrer, `statut` le dit ; la réparation se déclare par `P2ENJOY_REPARATION_EN_COURS=1` ; `CAMPAGNE_FORCER=1` le contourne. Aucune remontée automatique dans un piège (`TERM` puis `KILL` la couperait).

**Désigner un conteneur — par son service, jamais par un nom** (`CRM-115` T2, décisions 702 et 703,
`docs/SPEC-pile-par-session.md` §6). En développement, aucun conteneur n'est nommé à la main : Compose les dérive du
projet (`p2enjoy-crm-db-1`…), ce qui permettra à plusieurs piles de coexister sur un démon. Un script le désigne par
`conteneur <service>` (`scripts/lib/conteneur.sh`, chargée par `scripts/lib/env.sh`), une preuve Playwright par
`conteneur()` (`e2e/conteneur.ts`), un service par son nom sur le réseau de la pile (`http://mcp:8080`) ; Kong joint
Realtime par l'alias réseau `realtime-dev.realtime`, qui porte son tenant. **La production et la cellule gardent leurs
noms** (`p2enjoy-db`…, posés dans `docker-compose.prod.yml`) : une production n'a qu'une pile, et ses scripts comme ses
gestes les emploient. `scripts/backup.sh` et `scripts/restore-drill.sh`, qui servent aux deux, passent par
`conteneur_en_marche`. La garde `scripts/verify-noms-conteneurs.sh` rougit dès qu'un nom littéral revient.

Les preuves de ce dispositif sont rejouables : `scripts/verify-scripts.sh`, et pour la cellule
Spark `scripts/verify-spark.sh` — fusion, gardes, assemblage résolu, Caddyfile, propositions et
livraison contre une cellule simulée, avec leurs dégradations.

## 14. Observabilité

- Journaux structurés en JSONL UTC pour `mail-sync`, avec niveau, événement et identifiant de
  corrélation ; aucun en-tête, jeton, secret, corps ou paramètre de configuration n'y entre.
- **Les champs d'une ligne de `mail-sync` sont une liste fermée** (`structured_logging.SAFE_FIELDS`) : tout champ
  absent de la liste est jeté par le formateur. La liste n'admet que des valeurs sûres par construction : identifiants
  internes, codes d'un vocabulaire fermé, noms de classe d'exception, entiers. Jamais le texte d'une exception, qui peut
  recopier un identifiant de connexion. *`CRM-135`, `docs/SPEC-mail-subsystem.md` §24.2* : la veille y gagne le compte
  (`account_id`), le motif (`panne`, `error`, `postgrest_status`) et ses compteurs. Sans eux, INC-349 sortait
  « veille_compte_echoue » sans aucun détail.
  *`CRM-158`, §34.5* : les compteurs de l'envoi (`reserved`, `sent`, `failed`, `rescheduled`, `orphans`, `count`),
  `overdue_seconds`, `outbox_id` et `code` y entrent ; `outbox_flushed` sortait sans eux.
- **Une relève en échec s'écrit sur la boîte** (`status = 'error'`, `last_error`, `CRM-135`, §24.3), et une relève
  allée au bout la rend `ok`. L'écran d'état et les réglages la montrent sans lire le journal.
- État de synchronisation par compte mail exposé dans l'interface : dernière synchronisation,
  dernier incident, nombre de messages en attente d'envoi.
- Points de contrôle de santé sur chaque service pour l'orchestrateur.
- **Jamais journalisés** : mots de passe, secrets, jetons complets, en-têtes d'authentification,
  corps de messages. Un message est identifié par son `Message-ID` et son identifiant interne.

## 15. Dépendances structurantes

| Dépendance | Rôle | Remarque |
|---|---|---|
| Supabase self-hosted | Base, authentification, API, stockage, temps réel | Versions épinglées, alignées sur la pile validée en interne |
| Supabase Edge Runtime | Fonctions Deno courtes (`CRM-016`) | Image et politique d'isolation épinglées ; aucun import distant ni port hôte (`docs/SPEC-edge-functions.md`) |
| PostgreSQL 17 | Données et règles métier | Extensions **constatées** dans `supabase/postgres:17.6.1.136` (`CRM-004`) : `pgcrypto` 1.3 et `supabase_vault` 0.3.1 installées ; `pg_net` 0.20.3, `pgtap` 1.3.3 et `pg_cron` 1.6.4 disponibles. `supabase_vault` et `pg_cron` sont préchargés par le serveur |
| React 19 / Vite 8 | Interface | Aligné sur les conventions maison ; version courante mesurée à `CRM-007` |
| Tailwind 4 | Jetons et utilitaires | Un seul bloc `@theme` satisfait `docs/DESIGN_SYSTEM.md` §11, sans fichier de configuration JavaScript |
| `marked` 18.1.1 | Analyse du Markdown du manuel, **à la construction seulement** (`scripts/manuel/construire.mjs`, `CRM-117`) | Mesuré le 2026-10-26 (`CLAUDE.md` §19) : licence MIT, aucune dépendance, aucune vulnérabilité connue (`npm audit`), maintenu (versions mensuelles), version publiée depuis deux semaines et épinglée exactement ; dépendance de développement, absente du paquet de la webapp ; seul son analyseur lexical est employé, jamais sa sortie HTML (décision 750) |
| React Router 8 | Routage | Nommé par ce document dès l'origine |
| `dompurify` 3.4.17 | Nettoyage du HTML d'un courrier avant son cadre (`CRM-140`, décision 918) | Mesuré le 2026-11-11 (`CLAUDE.md` §19) : double licence MPL-2.0 ou Apache-2.0, maintenu (versions mensuelles), version publiée le 2026-10-12 et épinglée exactement, une seule dépendance (`@types/trusted-types`), aucune vulnérabilité connue (`npm audit`). Défense en profondeur : le bac à sable et la politique de contenu restent la barrière (§3.1) |
| `@supabase/supabase-js` | Accès aux données | Typé par le schéma généré ; réessaie **trois fois** une lecture en échec (1 s, 2 s, 4 s) — mesuré |
| IMAPClient 3.1.0 | Connexions UID/IDLE et manipulation future des dossiers (`CRM-052`/`CRM-054`) | BSD-3-Clause, maintenu, Python 3.13 ; choisi par `CRM-051` mais installé seulement avec son premier consommateur ; contexte TLS vérificateur explicite |
| FastMCP 4.0.11 (SDK MCP 2.3.0) | Serveur MCP distant et mandataire OAuth du connecteur (`CRM-102`) | Apache-2.0, maintenu ; déjà en production dans le connecteur Evoliz du même responsable ; le mandataire s'appuie sur des points internes, d'où la version épinglée et les tests rejoués à chaque montée (`docs/SPEC-mcp.md` §14) |
| `pypdf` 6.21.4 | Texte des PDF reçus en pièce jointe (`CRM-074` T2), dans `mail-sync` | Mesuré le 2026-10-31 (`CLAUDE.md` §19) : licence BSD-3-Clause, pur Python, aucune dépendance sous Python 3.13, roue de 410 Ko, aucune vulnérabilité connue pour cette version (OSV) ; ses avis anciens de temps et de mémoire sur PDF malformé justifient le processus enfant borné. Word, Excel et OpenDocument se lisent par la bibliothèque standard (`zipfile`, `xml.etree`) |
| ClamAV | Analyse antivirale | Base de signatures à rafraîchir |
| Serveur Ollama de LeLabs (`gemma4:e2b`) | Génération des suggestions de l'assistant IA (`CRM-097`) | Service externe opéré par LeLabs ; clé liée à une plage d'adresses ; borne de 120 s, aucune nouvelle tentative automatique, mode dégradé ; simulateur local pour les tests (`docs/SPEC-ia.md`) |
| Caddy | TLS et service des fichiers statiques | Production uniquement |

**Surveillance des dépendances (`CRM-121`, décision 763).** `.github/dependabot.yml` déclare trois manifestes à GitHub,
chacun relu chaque semaine : npm à la racine (`package.json`, `package-lock.json`), et pip pour `mcp/` et `mail-sync/`
(`requirements.txt`, `requirements-dev.txt`, toutes les lignes épinglées). Les verrous de `mcp/` s'appelaient
`requirements*.lock`, un nom que Dependabot ne lit pas : seul npm était surveillé, et les CVE Python n'étaient vues que
par un `pip-audit` lancé à la main. `scripts/verify-dependabot.sh` garde la configuration et les noms.
