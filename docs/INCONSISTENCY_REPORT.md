# Registre des contradictions et points ouverts

Consigne les contradictions, références manquantes et hypothèses non vérifiées relevées pendant
la conception ou l'implémentation. **Rien n'est résolu implicitement** : tant qu'une entrée est
ouverte, le comportement reste inchangé.

## Doctrine de résolution, posée le 2026-08-15 par le responsable

Avant d'inscrire une entrée, l'agent **tente de résoudre l'incohérence par sa propre décision** :
mesurer, choisir la lecture la plus défendable, l'appliquer, et la consigner comme telle dans
`docs/JOURNAL.md`. C'est déjà la pratique de la grande majorité des entrées de ce registre — un
« comportement retenu » y est mesuré et appliqué sans attendre personne.

Une entrée n'est ouverte ici, et un arbitrage du responsable sollicité, **que lorsqu'il est
strictement nécessaire** : un choix de produit, d'architecture ou de sécurité qu'aucune mesure ne
permet de trancher seul, ou un point que `CLAUDE.md` §26 réserve explicitement au responsable
(sécurité des personnes et des données, écriture en production, exposition d'un secret,
suppression non validée de données, abandon d'un contrôle d'autorisation backend). Ce registre est
le canal par lequel ces choix remontent au concepteur humain ; il n'est pas l'endroit où consigner
une question que l'agent avait les moyens de trancher lui-même.

## État du registre au 2026-11-28 — fiches closes, ouvertes, en attente du responsable

*Établi le 2026-11-28 par la session `p2enjoy-crm-06` (ex-7a), à la demande de la session de livraison, **par lecture des sources** (corps de la fiche, `docs/BACKLOG.md`, `docs/JOURNAL.md`, code et dépôt) ; aucune pile n'a été jouée pour ce relevé, sauf les rejeux nommés dans les fiches.* Le registre compte **241 fiches** : **220 closes**, **21 ouvertes**. Chaque fiche porte, **en tête de son corps**, une ligne `**CLOSE le AAAA-MM-JJ**` (avec sa preuve, ou renvoi à la clôture consignée plus bas pour les fiches closes avant ce relevé), `**OUVERTE (…)**` ou `**EN ATTENTE DU RESPONSABLE (…)**`. Ce relevé est la **seule** liste des fiches vivantes ; les « Retirées » ci-dessous sont l'historique. **Mise à jour du 2026-11-29** : `INC-310` et `INC-311` sont **closes** (livraison d'`INC-311` a, décision 1035) — le décompte ci-dessus devient **222 closes, 19 ouvertes** sur les 241 fiches d'alors ; les fiches nées depuis le relevé (`INC-377`, `INC-378`) n'y sont pas recomptées.

### Produit / interface — 1 fiche
- **INC-288** — performance (RLS) : les politiques de lecture évaluent `app.can_read_channel` à chaque ligne ; arbitrage rendu (décision 667) : appliqué à `cards`, `card_placements`, `card_field_values` seulement ; douze autres tables inchangées, en attente d'une unité. Pas de porteuse ; déclenchée quand le volume réel de production le rend visible.

### Harnais / outillage (session harnais, `p2enjoy-crm-dd`) — 8 fiches
- **INC-125** — harnais : compteurs de `verify-harness.sh` dérivés (INC-125 et INC-141, décision 995, `docs/BACKLOG.md` `[~]`) ; reste le rejeu complet du harnais sur base fraîche, sous verrou. Porteuse : session harnais (dd).
- **INC-141** — harnais : compteurs dérivés posés (INC-125 et INC-141, `docs/BACKLOG.md` `[~]`) ; reste le rejeu complet de `verify-colonnes-protegees.sh` sur base fraîche, sous verrou. Porteuse : session harnais (dd).
- **INC-298** — harnais : le seed jeté par `reconstruire_base_dev` — sortie à garder et à citer ; en partie traitée par INC-366 ; reprise par le lot G (INC-298 dans `docs/SPEC-test-harness.md` §3.20 f). Porteuse : session harnais (dd), Lot G.
- **INC-312** — harnais/seed : le seed meurt sur l'envoi de démonstration juste après une reconstruction (stockage encore injoignable) ; correction écrite (attente du stockage, scénario déterministe rouge avant / vert après) dans le Lot G. Porteuse : session harnais (dd), Lot G (`docs/SPEC-test-harness.md` §3.20).
- **INC-338** — harnais : la cible 3/6 est abandonnée avec les jetons d'API (arbitrage du responsable) ; `0015_colonnes_protegees.test.sql` et `verify-colonnes-protegees.sh` révisés, restent à rejouer sur la pile — pgTAP rejoué vert aux campagnes, reste le rejeu entier du harnais (INC-370, INC-371). Porteuse : session harnais (dd).
- **INC-339** — harnais : sous-harnais de `verify-droits-fins.sh` — Lot G, point (3) fait le 2026-11-28 ; restent (1) et (2), (4) (INC-374, en attente de décision), (5) et INC-376. Porteuse : session harnais (dd), Lot G.
- **INC-376** — harnais : `verify-droits-fins.sh --rapide` ne borne pas ses sous-harnais (`verify-tracks.sh` joue `npm run e2e:ui` en entier sous le verrou, 52 min) ; décision : les borner aux specs de leur unité (`--suites-completes` pour l'entier) ; code à faire avec sa spécification (`docs/SPEC-test-harness.md` §3.17). Porteuse : session harnais (dd).
- **INC-374** — harnais/migrations : voie B arbitrée (décisions 1056 et 1066) — les SEIZE migrations non rejouables (0106, 0125, 0132, 0134, 0148, 0152, 0174, 0176, 0178, 0179, 0180, 0183, 0185, 0197, 0201, 0208) sont réécrites, sans exemption, et leurs seize empreintes réinscrites au registre de production (`docs/PROD_MIGRATIONS.md` §2.91) ; **clos le 2026-11-30 (décisions 1070 et 1079 : prouvé en développement, geste §2.91 joué en production)**. Porteuse : session harnais (dd), `INC-339` (4).

### En attente du responsable (arbitrage ou constat en production) — 8 fiches
- **INC-277** — production : `verifier.sh` rouge sur `realtime` (INC-277, 1 redémarrage consécutif à la recréation) et la mémoire de Kong à constater ; décision 992 exécutée le 2026-11-25, constat à la prochaine fenêtre — en attente du responsable.
- **INC-286** — la langue des noms : lot 1 (connecteur MCP) arbitré le 2026-11-25 (décision 992), spécifié le 2026-11-26 (décision 1004), pris en charge par la session 30 (`docs/BACKLOG.md`, Lot E) ; les lots 2 à 10 sont arbitrés (décisions 1050 et 1056 : maintenant, lot par lot, dans l'ordre du plan) — le lot 2 est livré (migration `0211`, décision 1079), le lot 3 est vérifié en développement par la session 30 (migration `0212`, décision 1084), **le lot 4 — l'assistant IA, de bout en bout — est vérifié en développement par la session 06 (migration `0213`, décision 1091 ; reste la livraison)**.
- **INC-290** — images MinIO : corrigée pour le développement (images de Chainguard) ; pour la cellule Spark, image dérivée livrée (INC-329, décision 794, `[P]`) — en attente du constat du responsable à la prochaine livraison de la cellule.
- **INC-299** — infrastructure : correctif livré (Kong ferme une connexion amont inactive à 3 s, `docs/DAT.md` §3.5 bis, `[P]`) ; l'arbitrage du 2026-10-25 (décision 701, option A) demande de mesurer en isolation sur une pile non partagée pour établir si PostgREST ferme sous charge — en attente du constat du responsable en production.
- **INC-326** — mail : migration `0142` (le classement automatique écrit `mail_attachments.card_id`), pgTAP `0132` rouge puis 7/7, `ingestion.spec.ts` ; tranche `[P]` — en attente du constat du responsable en production.
- **INC-329** — cellule : image MinIO dérivée (décision 794), construite et prouvée en développement, `[P]` — en attente du constat du responsable à la prochaine livraison de la cellule.
- **INC-357** — connecteur : `crm_card_move` journalise `refus_crm` pour une étape inconnue ; corrigée en développement le 2026-11-17 (`CRM-150` T1, rouge avant), livrée ; à fermer au constat du responsable en production (contrat §2.50).
- **INC-361** — résumé quotidien : le résumé cite les mentions non lues du fil d'une organisation (arbitré le 2026-11-25, décision 992) ; Lot F livré, migration `0206` en production le 2026-11-26 — en attente du constat du responsable.

## Retrait dès l'arbitrage rendu

**Règle, posée le 2026-08-15 par le responsable, qui remplace l'ancienne politique du
2026-08-13.** Une entrée est **retirée de ce document dès que son arbitrage est rendu** —
décision consignée dans `docs/JOURNAL.md` —, que sa mise en œuvre soit ou non déjà livrée et
prouvée. L'ancienne règle exigeait les deux à la fois et laissait par conséquent des dizaines
d'entrées déjà tranchées occuper ce document des jours durant en attendant leur preuve ; la mise
en œuvre restant due est désormais suivie ailleurs, pas ici :

- la **décision** vit dans `docs/JOURNAL.md`, numérotée, avec son motif ;
- la **règle** qui en découle vit dans la spécification concernée (`docs/SCHEMA.md`,
  `docs/DESIGN_SYSTEM.md`, `docs/DAT.md`, ou autre) ;
- le **travail d'implémentation restant dû**, s'il y en a, vit dans `docs/ARBITRAGES.md` et dans
  la Definition of Done de l'unité citée dans `docs/BACKLOG.md` ;
- le **texte d'origine** — mesure, options écartées, contre-épreuves — reste intégralement lisible
  dans l'historique Git.

L'index ci-dessous garde une ligne par entrée retirée : de quoi la retrouver, savoir qui en porte
la mise en œuvre, et où lire la décision.

**Application du 2026-08-15, premier temps.** Relecture intégrale des soixante-huit entrées alors
en texte complet. Cinquante-deux avaient reçu un arbitrage — la quasi-totalité par la délégation
exhaustive des décisions 292 à 299 (2026-08-08, `docs/ARBITRAGES.md` §2), le reste par une décision
individuelle citée dans l'index — et ont été retirées. Le compte de l'index est passé de
**quarante-huit à cent**. Seize n'avaient reçu aucun arbitrage, et trois de plus — INC-117 à
INC-119 — ont été consignées par une session concurrente pendant la même fenêtre : dix-neuf entrées
restaient donc ouvertes.

**Application du 2026-08-15, second temps — le registre est vide.** Le responsable a demandé de
**trancher automatiquement tout ce qui restait en suspens**. Les dix-neuf entrées ont été arbitrées
une par une par les décisions **408 à 419** et retirées ici, portant l'index à **cent dix-neuf**.
Douze décisions pour dix-neuf entrées : plusieurs partageaient un mode de défaillance unique — une
dégradation devenue vide, un harnais qui rejoue une migration isolée, une preuve qui juge un
historique, un chiffre que personne ne maintient — et les trancher séparément aurait produit quatre
règles là où une seule était nécessaire. **Aucune entrée n'est ouverte à ce jour** ; toute la dette
restante est une dette de mise en œuvre, suivie dans `docs/ARBITRAGES.md` et dans le backlog.

---

## Retirées — index

**Cent vingt-sept** entrées retirées, texte intégral dans l'historique Git. Colonnes : ce que l'entrée
constatait, la date de l'arbitrage, qui en porte (ou en a porté) la mise en œuvre, et la ou les
décisions de `docs/JOURNAL.md` à lire. Une mention « close » dans la colonne « Porteur » signale
que l'implémentation est en outre livrée et prouvée ; son absence signifie que seul l'arbitrage est
rendu et que la mise en œuvre reste due (`docs/ARBITRAGES.md`, `docs/BACKLOG.md`).

| Entrée | Objet | Arbitrée le | Porteur | Décision |
|---|---|---|---|---|
| INC-001 | Disponibilité de `supabase_vault` et `pg_cron` non vérifiée | 2026-08-03 | `CRM-004` | 23, 24 |
| INC-003 | Transition « Réalisation → Perdu » non déclarée | 2026-08-09 | `CRM-005` | 259 |
| INC-005 | Écart assumé : copie de workflow contre surcharge | 2026-08-07 | confirmation, aucun code | 266 |
| INC-006 | Pile de référence `../starter.2025.12/` introuvable dans l'environnement | 2026-08-13 | confirmation du responsable, aucun code | 367 |
| INC-007 | `supabase/functions/` référencé sans composant correspondant | 2026-08-08 | `CRM-016` | 260 |
| INC-008 | Commandes `npm` annoncées sans `package.json` ; façade `npm` des scripts | 2026-08-13 | `README.md` §5, `docs/DAT.md` §13 | 38, 367 |
| INC-012 | Le motif principal de la décision 8 démenti par la mesure | 2026-08-09 | `CRM-017` | 8, 261 |
| INC-013 | Quatre fonctions d'autorisation dépendent de tables livrées deux chunks plus tard | 2026-08-05 | reprise `CRM-010` | 155, 156, 157 |
| INC-014 | Aucune unité ne nommait l'écriture des politiques RLS des tables d'identité | 2026-08-09 | `CRM-022` | 294 |
| INC-016 | Gabarits d'emails : chargement HTTP obligatoire, repli silencieux vers l'anglais | 2026-08-07 | `CRM-009` | 264 |
| INC-017 | `README.md` §11 annonçait non vérifié ce que `CRM-004` avait mesuré | 2026-08-13 | report constaté effectif | 23, 367 |
| INC-019 | Le bandeau d'état du `README.md` décrivait un dépôt dépassé par trois unités | 2026-08-13 | bandeau réécrit, relu à chaque livraison | 367 |
| INC-020 | La DoD de `CRM-006` exigeait le build d'une webapp livrée par l'unité suivante | 2026-08-04 | `CRM-007` | — |
| INC-021 | Aucune unité ne portait l'écran de connexion, que la DoD de `CRM-011` présuppose | 2026-08-07 | `CRM-009` | 253 |
| INC-022 | `docs/DAT.md` §3.1 se contredisait sur la persistance de session | 2026-08-07 | `CRM-009` | 254 |
| INC-023 | La DoD de `CRM-008` exigeait des commandes dont les sujets arrivent au chunk 4 | 2026-08-08 | `CRM-051`, `CRM-054` | 277 |
| INC-024 | La politique de lecture des tracks ignorait les droits fins | 2026-08-04 | `CRM-012` | — |
| INC-030 | La politique de lecture des channels ignorait les droits fins | 2026-08-04 | `CRM-012` | — |
| INC-032 | `./runDev.sh` ne démarrait pas à froid derrière un proxy TLS interposé | 2026-08-07 | `CRM-015` | 255, 280 |
| INC-042 | L'image de la webapp ne se construisait pas : registre npm derrière un proxy | 2026-08-07 | `CRM-015` | 255 |
| INC-044 | Sans `ss` ni `netstat`, la garde de ports était silencieusement inerte | 2026-08-07 | reprise `CRM-002` | 257 |
| INC-046 | Un channel occupé change de workflow par remappage atomique explicite | 2026-08-09 | `CRM-019` | 263 |
| INC-047 | La sixième vérification de `move_card` lisait une table livrée après elle | 2026-08-05 | `CRM-036`, par exécution | 123, 126 |
| INC-050 | Le §5.5 de `SPEC-workflow-engine` se contredisait sur `email_local_part` | 2026-08-05 | `CRM-013`, par exécution | 142 |
| INC-061 | `verify-cards.sh` mesurait `test:sql` avant de retirer son propre jeu d'essai | 2026-08-09 | `CRM-040` | 296 |
| INC-073 | Les gestes unitaire et pluriel sont deux fonctions distinctes | 2026-08-09 | `CRM-019` | 263, 306 |
| INC-075 | Un channel consenti par le backend inatteignable par la navigation — doublon d'INC-085 | 2026-08-12 | reprise `CRM-012` | 333 |
| INC-076 | Un compte devenait indestructible dès qu'il avait commenté | 2026-08-12 | `CRM-022`, prouvé par `CRM-045` | 336, 355 |
| INC-077 | Les changements de contexte n'étaient pas nommés dans le fil | 2026-08-09 | `CRM-019` | 232, 298, 306 |
| INC-078 | Quatre harnais du chunk 3 n'étaient inventoriés ni au README ni au DAT | 2026-08-09 | `CRM-019` | — |
| INC-079 | La console d'administration de Stalwart non installable dans la routine | 2026-08-07 | `CRM-050` | 245, 257 |
| INC-072 | La modération d'un commentaire : règle ouverte aux `admin` avec audit, puis GESTE livré dans l'écran | 2026-08-14 | `CRM-043` — décisions 374 (serveur) puis 376 (écran) | 194, 367, 374, 376 |
| INC-080 | Garde-fous du chunk 3 périmés ; le rejeu séquentiel n'était pas une mesure | 2026-08-09 | reprise des harnais | 296, 309 |
| INC-081 | Les décisions récupérées d'une branche supprimée, rattachées et livrées | 2026-08-09 | `CRM-016` à `CRM-019` | 243 |
| INC-083 | Vingt et un harnais autonomes contournaient la chaîne Node de `CRM-008` | 2026-08-07 | `CRM-008` | 278 |
| INC-084 | Parcours Chromium instable, et avertissements dans la sortie utilisateur | 2026-08-07 | `CRM-015` | — |
| INC-085 | Un channel rouvert sous un track fermé était lisible par l'API, inatteignable à l'écran | 2026-08-12 | reprise `CRM-012` | 333 |
| INC-086 | Tracks et channels sans aucune surface d'administration, sans porteur | 2026-08-12 | `CRM-075` | 332, 349 |
| INC-087 | L'identité sortante de Driss expédiait depuis une adresse refusée par le serveur | 2026-08-11 | `CRM-058` | — |
| INC-090 | `CRM-075` livrait un cinquième geste que son énoncé ne citait pas : le désarchivage | 2026-08-11 | énoncé corrigé, aucun code | 338, 339 |
| INC-091 | La veille permanente de `CRM-059` transformait tout envoi de preuve vers une boîte seedée en non classé permanent | 2026-08-14 | reprise de `resilience.spec.ts` et `infrastructure.spec.ts`, purge IMAP | 362, 370, 371 |
| INC-093 | Le contournement `pip_ca` de `mail-sync` n'était câblé par aucun fichier Compose | 2026-08-12 | `CRM-051` | 356 |
| INC-096 | Le registre d'images injoignable rendait toute preuve de pile inexécutable | 2026-08-14 | jeton Docker Hub fourni hors dépôt, et tirage séquentialisé | 369, 373 |
| INC-048 | `move_card` exigeait un motif qu'elle ne conservait nulle part | 2026-08-14 | reprise `CRM-034`, migration 35 | 367, 374 |
| INC-052 | « Un commentaire vide n'est pas un commentaire » ne refusait pas une tabulation | 2026-08-14 | reprise `CRM-034` et `CRM-036`, `app.btrim_blancs` | 367, 374 |
| INC-071 | Trois documents se contredisaient sur ce qu'il faut pour commenter une card | 2026-08-14 | énoncé de `CRM-043` aligné, aucun code | 192, 367, 374 |
| INC-099 | Les preuves d'arborescence laissaient quatre lignes derrière elles, et sept assertions d'autres suites en rougissaient | 2026-08-14 | reprise `CRM-075` — le `finally` purge au lieu d'archiver | 362, 377, 380 |
| INC-101 | Les cinq garde-fous globaux de `verify-harness.sh` étaient périmés, et l'un d'eux n'avait jamais été juste | 2026-08-14 | reprise `CRM-008` — compteurs mesurés puis confrontés aux verts | 51, 377, 380 |
| INC-002 | Messages entrants sans `Message-ID` : dédoublonnage par empreinte de repli | 2026-08-08 | `CRM-054` | 292-299 |
| INC-004 | Politique face aux expéditeurs inconnus : tout accepter, ne rien déclencher automatiquement | 2026-08-08 | `CRM-054` | 292-299 |
| INC-009 | La DoD de `CRM-002` dépendait du seed de `CRM-005`, livré plus tard | 2026-08-08 | unités existantes | 292-299 |
| INC-010 | `track_members` et `channel_members` créées avant `tracks`/`channels` | 2026-08-08 | `CRM-020`, `CRM-021` | 292-299 |
| INC-011 | `track_members`/`channel_members` sans `workspace_id`, contre la convention générale | 2026-08-08 | reprise droits fins | 292-299 |
| INC-015 | Le parcours d'invitation n'avait pas de composant pour le porter | 2026-08-09 | `CRM-070` | 256 |
| INC-018 | L'API d'administration de GoTrue n'appliquait pas la politique de mot de passe | 2026-08-09 | chemin d'administration encadré | 265 |
| INC-025 | `docs/SCHEMA.md` §2 omettait `created_at`/`updated_at` sur trois tables | 2026-08-08 | unités existantes | 292-299 |
| INC-026 | Le refus de privilège PostgREST divulguait la commande `GRANT` | 2026-08-08 | erreurs UI sûres | 292-299 |
| INC-027 | Le type généré exigeait `position` à l'insertion, que le trigger rend facultative | 2026-08-08 | reprise migrations/types | 292-299 |
| INC-028 | `docs/DESIGN_SYSTEM.md` §5.6 et §8 incompatibles sur trois jetons de couleur | 2026-08-08 | reprise design transverse | 292-299 |
| INC-029 | `channels.workflow_id` exigée non nulle alors que `workflows` arrive après | 2026-08-08 | unités existantes | 292-299 |
| INC-031 | Le refus d'archivage d'un nœud occupé exigeait des tables livrées après | 2026-08-08 | unités existantes | 292-299 |
| INC-033 | `require_fields` (`uuid[]`) ne pouvait porter aucune intégrité référentielle | 2026-08-09 | `CRM-018`, close — 88 assertions, harnais 24/24 | 262 |
| INC-034 | L'environnement de la routine imposait une branche et une identité Git contraires à `CLAUDE.md` §13 | 2026-08-08 | méthode de travail | 292-299 |
| INC-035 | Clés étrangères des migrations `0003` à `0005` idempotentes sans être convergentes | 2026-08-08 | reprise migrations/seed | 292-299 |
| INC-036 | Navigateurs préinstallés de l'environnement ne correspondaient pas au Playwright épinglé | 2026-08-08 | harnais UI | 292-299 |
| INC-037 | La DoD de `CRM-032` exigeait la copie de champs dont la table arrivait à `CRM-035` | 2026-08-09 | `CRM-018`, close — RPC copiant champs, règles et exigence | 293 |
| INC-038 | Le signalement de divergence ne voyait pas une suppression dans la source | 2026-08-09 | `CRM-018`, close — empreinte SHA-256 canonique | 84 |
| INC-039 | La suppression d'un workspace échouait quand un workflow instanciait ses nœuds | 2026-08-08 | reprise migrations/seed | 292-299 |
| INC-040 | Quatre écritures cassaient la cohérence workflow ↔ channel, la spécification n'en nommait que deux | 2026-08-04 | corrigée par `CRM-033` | 89 |
| INC-041 | Le seed de `CRM-032` était idempotent sans être convergent | 2026-08-09 | reprise migrations/seed | 300, 303 |
| INC-043 | `CRM-034` précédait de trois à dix unités toutes les tables dont sa garde a besoin | 2026-08-08 | unités existantes | 292-299 |
| INC-045 | Aucun chapitre ne nommait les politiques de `track_members`/`channel_members` | 2026-08-08 | reprise droits fins | 292-299 |
| INC-049 | La preuve de refus n° 5 figurait dans deux Definitions of Done à la fois | 2026-08-08 | reprise preuves | 292-299 |
| INC-051 | La ligne i du contrat d'API de `move_card` nommait un profil que le seed ne peut pas mettre en défaut | 2026-08-08 | reprise preuves | 292-299 |
| INC-053 | `SPEC-form-composer` §2.3 ne disait pas laquelle de `CRM-036`/`CRM-060` résout `user`/`contact` | 2026-08-08 | **LIVRÉE le 2026-08-18** — `CRM-060` tranche 3, migration `0047` : les deux types résolvent leur cible dans le workspace de la valeur | 292-299, 295 |
| INC-054 | `SCHEMA` §4 exigeait `value` non nul, rendant inatteignable le « vide explicite » | 2026-08-08 | unités existantes | 292-299 |
| INC-055 | Un harnais qui rejoue sa seule migration laissait la base dans un état que le runner ne produit jamais | 2026-08-08 | reprise harnais | 292-299 |
| INC-056 | Trois garde-fous comptaient une donnée dépendant de l'âge de la base | 2026-08-09 | `CRM-018`, close — compte déterministe | 262, 293 |
| INC-057 | Un commentaire `@verifies` annonçait une preuve de refus absente du fichier | 2026-08-08 | reprise preuves | 292-299 |
| INC-058 | Une assertion pgTAP comptait une donnée globale qu'un autre harnais fait varier | 2026-08-08 | reprise harnais | 292-299 |
| INC-059 | Deux exécutions de la routine ont livré `CRM-014` en parallèle | 2026-08-08 | méthode de travail | 292-299 |
| INC-060 | `verify-migrations.sh` déclarait vert un rejeu qu'il n'avait pas attendu | 2026-08-08 | reprise harnais | 292-299 |
| INC-062 | La DoD de `CRM-037` exigeait un parcours de transition que seule `CRM-041` pouvait livrer | 2026-08-08 | reprise DoD | 292-299 |
| INC-063 | Deux chapitres prescrivaient `role="alert"` pour deux éléments différents du formulaire | 2026-08-08 | reprise formulaire | 292-299 |
| INC-064 | Un contrôle de restitution comparant à `HEAD` pouvait exister dans d'autres harnais | 2026-08-08 | reprise harnais | 292-299 |
| INC-065 | L'adresse d'une card nommait un track et un channel jamais confrontés à la card | 2026-08-08 | parcours card | 292-299 |
| INC-066 | L'éditeur de workflow était spécifié depuis `CRM-000` sans être rattaché à aucune unité | 2026-08-08 | `CRM-076` | 292-299 |
| INC-067 | Trois sources décrivaient `cards.amount` de deux façons | 2026-08-08 | reprise cards, `CRM-066` | 292-299 |
| INC-068 | Les pastilles d'étiquettes étaient prescrites par le design system sans table ni unité | 2026-08-08 | `CRM-069` | 292-299 |
| INC-069 | Deux décisions du journal portaient le même numéro 180 | 2026-08-09 | suffixage `180 a`/`180 b` | 258 |
| INC-070 | Le contrôle de textes en dur lisait la queue d'un ternaire comme un nœud de texte | 2026-08-08 | reprise `CRM-008` | 292-299 |
| INC-074 | La convergence d'INC-035 ne savait pas exprimer une définition qui avance avec les migrations | 2026-08-08 | reprise migrations/seed | 292-299 |
| INC-082 | Trois décisions récupérées décrivaient un assemblage Stalwart que `main` n'a pas adopté | 2026-08-08 | socle, mail — assemblage de `main` conservé | 292-299 |
| INC-088 | La fiche d'une card restait en lecture seule au nom d'une entrée close | 2026-08-11 | `CRM-037` | 334 |
| INC-089 | Une exécution concurrente de la routine a committé le travail d'une autre | 2026-08-13 | `.githooks/pre-commit`, verrou d'exécution | 364 |
| INC-092 | La veille permanente de `CRM-059` faisait rougir `mail-sync.spec.ts` S3 sur un échec attendu | 2026-08-13 | reprise `resilience.spec.ts`/`infrastructure.spec.ts` | 362 |
| INC-094 | Une seconde migration s'exécute sous `supabase_admin`, non tolérée par le harnais | 2026-08-13 | `scripts/verify-scripts.sh`, `docs/SCHEMA.md` | 363 |
| INC-095 | Le contrat de déploiement s'arrêtait à la migration 30, le dépôt en compte 34 | 2026-08-13 | `CRM-053`, `CRM-056`, `CRM-059` | 365 |
| INC-097 | Deux décisions du journal portaient le même numéro 340, troisième collision | 2026-08-13 | `.githooks/pre-commit`, verrou d'exécution | 364 |
| INC-098 | `VAULT_ENC_KEY` documentée comme clé des secrets de messagerie, alors que seul le pooler la lisait | 2026-08-13 | `CRM-001` — retrait de Supavisor | 366 |
| INC-100 | Le chapitre 4.10 du manuel se contredisait lui-même sur deux points déjà livrés | 2026-08-15 | `docs/manual.md` §4.10, liste entière relue | 414 |
| INC-102 | Le seed ne pouvait pas faire converger `…0d4` et annonçait pourtant sa convergence | 2026-08-15 | `supabase/seed/apply-seed.sh`, `CRM-046` | 415 |
| INC-103 | Ce registre portait deux comptes de ses propres entrées closes | 2026-08-15 | `scripts/verify-scripts.sh` — contrôle de recomptage | 413 |
| INC-104 | Le backlog comptait « dix transitions dont quatre à motif », le seed en pose onze dont cinq | 2026-08-15 | `docs/BACKLOG.md` | 413 |
| INC-105 | Une preuve de `CRM-043` rendait deux pierres tombales dans la campagne complète | 2026-08-15 | `CRM-043` | 410 |
| INC-106 | `verify-mail-sync.sh` déclarait absents deux événements présents — `grep -q` et `SIGPIPE` | 2026-08-15 | `CRM-051`, balayage `CRM-008` | 412 |
| INC-107 | Un seul `veille_compte_echoue` rendait `mail-sync.spec.ts:210` rouge pour la vie du conteneur | 2026-08-15 | `CRM-051` | 411 |
| INC-108 | Trois documents comptaient « dix-sept règles » de visibilité, le seed en pose quinze | 2026-08-15 | documentation | 413 |
| INC-109 | La dégradation « le prédicat revient à `trim()` » ne dégradait plus rien | 2026-08-15 | reprise transverse des harnais, `CRM-008` | 408 |
| INC-110 | `mail-sync` avait cessé d'écrire sur une pile dérivée — non reproduit sur pile neuve | 2026-08-15 | `CRM-051` (instrumentation), `docs/DAT.md` | 418 |
| INC-111 | L'exigence « TOUTE PREMIÈRE action » de la tâche planifiée était invérifiable | 2026-08-15 | `docs/CloudWorker.md`, crochet de clôture | 419 |
| INC-112 | `verify-tracks.sh` rejouait `0003` et rouvrait l'audit de la corbeille | 2026-08-15 | reprise transverse des harnais, `CRM-008` | 409 |
| INC-113 | `verify-droits-fins.sh` rejouait `0010` seule et retirait la transitivité | 2026-08-15 | reprise transverse des harnais, `CRM-008` | 409 |
| INC-114 | La barre d'onglets rendait « Aucun channel » sur les quatre écrans de réglages | 2026-08-15 | `CRM-007` | 416 |
| INC-115 | La preuve n° 13 exigeait que la lectrice ne lise PAS `conseil-ia` | 2026-08-15 | reprise `CRM-012` | 417 |
| INC-116 | L'empreinte du §9.8 n'était stable qu'à partir du deuxième rejeu du seed | 2026-08-15 | `CRM-046`, reprise des harnais | 410 |
| INC-117 | `verify-webapp.sh` rendait une anomalie E2E différente à chaque exécution | 2026-08-15 | reprise transverse des harnais, `CRM-008` | 410 |
| INC-118 | Le scénario S3 de `mail-sync` lisait le journal CUMULÉ du conteneur | 2026-08-15 | `CRM-051` | 411 |
| INC-119 | La dégradation « CHECK élargi à `mail_received` » n'en était plus une | 2026-08-15 | reprise transverse des harnais, `CRM-008` | 408 |
| INC-120 | La garde des élévations de privilège n'admettait qu'une migration, le dépôt en compte deux — **INC-094 rouverte** | 2026-08-15 | `CRM-002` — garde par propriété mécanique | 363, 428 |
| INC-121 | Trois compteurs figés de `verify-preuves-refus.sh` périmés de plusieurs unités | 2026-08-15 | `CRM-014` et `CRM-013` (preuves dues), `CRM-008` (calcul des compteurs) | 413, 429 |
| INC-122 | Deux assertions de `CRM-078` s'appuyaient sur un identifiant que le seed n'épingle pas | 2026-08-15 | `CRM-078`, première tranche | 430 |
| INC-130 | `text-text-1` n'existe pas dans le CSS produit : le document de comparaison de l'éditeur de workflows HÉRITE la teinte de la mention qui le porte, et rend donc deux couleurs selon un état qu'il ne décrit pas | 2026-08-25 | **close** — `text-text` retenu par la décision 511 après relevé des deux héritages sur la pile réelle ; règle au §5.15 de `docs/DESIGN_SYSTEM.md`, relevé du CSS produit désormais **vide** | 511 |
| INC-185 | `e2e/ui/inbox.spec.ts` affirme retirer un `card_event` que personne ne peut retirer (403 mesuré) | 2026-08-20 | *ouverte* — arbitrage attendu | 481 |
| INC-189 | « Alt et flèche REDIMENSIONNENT » d'`Objectifs.test.tsx` échoue par INTERMITTENCE en campagne, et passe seul | 2026-08-20 | *ouverte* — relève de `CRM-081` | 485 |
| INC-190 | La série complète des `scripts/verify-*.sh` TIENT dans une session en mode `--rapide` — cinq restes de forme du backlog en sont caducs | 2026-08-20 | **close** — TRANCHÉE par la décision 553 : voie (a) retenue, et la série complète n'est la Definition of Done d'AUCUNE unité | 487, 553 |
| INC-191 | Sept harnais figent des ABSENCES qu'une unité ultérieure a comblées, et sont rouges de leur propre succès | 2026-08-20 | **close** — les dix harnais retournés par la décision 498 | 487, 497, 498 |
| INC-239 | La série des 77 harnais, rejouée d'affilée, laisse la base dans un état que `./runDev.sh` NE RÉPARE PAS : `0054` rétrécit `card_events_type_check` derrière sa propre garde et le `migrations-runner` sort en 3. Les 31 rouges de la série ne sont donc pas des verdicts avant rejeu SEUL sur base réinitialisée. Conséquence sérieuse pour `CRM-087`, dont le rejeu intégral suppose la rejouabilité sur base PEUPLÉE | 2026-08-29 | **close** — MISE EN ŒUVRE par la décision 558 : la seconde garde d'INC-144 posée sur `0054` dans la forme exacte des huit autres, `docs/SPEC-relances.md` §9.8.1 écrit, contrôle de répertoire ajouté à `verify-migrations.sh`. Mesuré : rejeu du répertoire sur base peuplée à contrainte réduite, conteneur sorti en **3** avant correction et en **0** après, vocabulaire rendu entier à dix-neuf valeurs et VALID ; `verify-relances` **93 contrôles aucune anomalie** (5 avant), `verify-move-card-to-channel` **49** (3 en échec avant), `verify-change-channel-workflow` **23** (2 en échec avant), `verify-migrations` **32** (28 avant) | 553, 558 |
| INC-240 | `0021` et `0035` référencent encore `card_comments.mentions`, colonne que `0063` (`CRM-064`) a SUPPRIMÉE ; `0015` a été corrigé, elles non. Le rejeu complet masque le défaut — la dernière écriture gagne —, mais tout rejeu qui s'arrête ou vise entre `0021`/`0035` et `0063` laisse un trigger `before update` en `42703` : commentaires non modifiables, suppression de compte en échec. Trouvée par `verify-identites.sh` rejoué SEUL, 2 assertions rouges sur 84 | 2026-08-29 | **close** — MISE EN ŒUVRE par la décision 556 : les trois comparaisons retirées, `docs/SPEC-notifications.md` §7.4.1 écrit, contrôle de répertoire ajouté à `verify-migrations.sh`. Mesuré : `verify-identites` 23 contrôles aucune anomalie (2 en échec avant), `verify-commentaires` 2 en échec → 1, `verify-migrations` 28 contrôles aucune anomalie | 553, 556 |
| INC-242 | `scripts/verify-commentaires.sh` §4 exige EXACTEMENT 98 assertions de `supabase/tests/0017_commentaires.test.sql`, qui en déclare et en rend **99**, toutes vertes. Compteur figé dépassé par le produit, famille d'INC-191 et d'INC-175. Ligne de base établie : rouge des DEUX côtés du changement de la décision 556, donc préexistant et étranger | 2026-08-29 | *ouverte* — issue retenue et écrite, mise en œuvre due : `CRM-043` | 556 |
| INC-243 | L'empreinte de fonctions de `scripts/verify-authz.sh` §2 concatène `proacl` DANS SON ORDRE DE TABLEAU. Le rejeu du répertoire complet réémet les `GRANT` et permute l'ordre des `aclitem` sans changer un seul droit : le contrôle rougit sur une permutation qui ne signifie rien. C'est la CAUSE de l'intermittence que la décision 554 avait nommée sans l'expliquer — reproductible, et non aléatoire : rouge lancé juste après `./resetMe.sh`, vert sur une base déjà stabilisée | 2026-08-29 | **close** — RÉVISÉE par la décision 557 : les `aclitem` sont triés avant comparaison, l'ensemble des droits restant comparé à l'identique | 556, 557 |
| INC-244 | `docs/captures/CRM-062/relance-dans-le-fil-1440.jpg` est nommée `-1440` mais est prise à la fenêtre PAR DÉFAUT du projet `ui`, soit **1280 × 720** : le nom annonce un palier que l'image ne porte pas. Les autres captures `-1440` du dépôt viennent de scénarios qui posent explicitement la fenêtre. Trouvée en régénérant la capture pour INC-239 | 2026-08-29 | *ouverte* — issue retenue et écrite : poser la fenêtre 1440 × 900 avant cette capture, jamais renommer le fichier, le backlog et le journal de `CRM-062` le citant par son nom actuel. Mise en œuvre due : `CRM-062` | 559 |
| INC-241 | `verify-board.sh` exige que `from('channels')` n'apparaisse que dans UN fichier de `webapp/src` ; il y en a cinq, et `docs/SPEC-channels.md` §5.4 — la règle qu'il cite — ne parle que de la lecture alimentant la barre d'onglets, en prévoyant explicitement des routes transverses. Contrôle plus strict que sa propre règle, rouge depuis que `CRM-075`, `CRM-077`, `CRM-057` et `CRM-083` ont livré | 2026-08-29 | **close** — MISE EN ŒUVRE par la décision 560 : le comptage de fichiers remplacé par un recensement du ROUTEUR, `docs/SPEC-channels.md` §5.4.1 écrit, les quatre lectures transverses tranchées et nommées comme observation et non comme assertion. Mesuré : `verify-board --rapide` **43 contrôles, aucune anomalie** (35 contrôles, 1 en échec avant), dont le retournement du recensement sur un routeur muté dans ses quatre sens | 553, 560 |
| INC-246 | La campagne d'interface INTERNE de `scripts/verify-harness.sh` §5 rend des échecs que la même campagne lancée DIRECTEMENT ne rend pas, et **le scénario qui tombe change d'une exécution à l'autre**. Mesuré le 2026-08-30 sur le MÊME arbre : campagne directe **736 passés / 1 échec** (`coquille.spec.ts`, réel et corrigé) ; campagne interne du harnais **734 passés / 3 échecs**, dans `administration-workflows`, `armement-sequence` et `contacts-affaire` — les trois VERTS rejoués ensemble, où un QUATRIÈME tombe (`administration-workflows` § « le bloc des champs reste lisible », palier `md-900`), lui-même vert au rejeu suivant, et rouge au palier `lg-1152` à l'exécution d'après. Famille d'INC-174, d'INC-235 et d'INC-239, dont c'est la première mesure à montrer que la cible du défaut **se déplace** | 2026-08-30 | *ouverte* — préexistant et étranger à `CRM-066` tranche 3 a, qui ne touche aucun de ces quatre fichiers. Issue retenue et écrite ci-dessous ; mise en œuvre due : `CRM-008` | 565 |
| INC-192 | `scripts/verify-corbeille.sh` cherche `@spec CRM-077` dans les TROIS premières lignes de `webapp/src/app/RouteCard.tsx`, qui en cumule dix | 2026-08-20 | **close** — fenêtre de lecture portée à l'en-tête entier (commit `752d3b4`), verdict vérifié le 2026-08-25 : 38 contrôles, aucune anomalie | 487, 508 |
| INC-193 | Le `details` d'un refus de contrainte rend la ligne entière, `secret_id` compris — la colonne révoquée à `authenticated` ressort par un second chemin | 2026-08-20 | *ouverte* — arbitrage attendu, sécurité des données | 492 |
| INC-195 | `scripts/verify-copie-workflow.sh` rejoue la migration 19 et laissait `move_card` AMPUTÉE du lot G — quatrième occurrence d'INC-154 | 2026-08-21 | **close** — corrigée par la décision 497 | 497 |
| INC-196 | `scripts/verify-move-card.sh` déposait un commentaire à CHAQUE exécution, le lot G conservant désormais le motif | 2026-08-21 | **close** — corrigée par la décision 497 | 497 |
| INC-197 | Deux harnais appelaient `docker compose up` NU et recréaient `storage` et `db` sans les surcharges `dev` — cas exact de la décision 471 | 2026-08-21 | **close** — corrigée par la décision 497 | 497 |
| INC-198 | `verify-change-channel-workflow.sh` laisse `card_events` sans `workflow_changed` : la migration 20 est un NO-OP rejouée seule sur base seedée | 2026-08-21 | **close** — corrigée par la décision 499 | 499 |
| INC-199 | `verify-transition-required-fields.sh` rejoue la migration 19 et ramène `move_card` avant le lot G — cas exact d'INC-195 | 2026-08-21 | **close** — corrigée par la décision 499 | 499 |
| INC-200 | `verify-channels.sh` ET `verify-tracks.sh` rendent à `authenticated` l'`UPDATE` de TABLE, rouvrant `deleted_by` que la corbeille avait fermée | 2026-08-21 | **close** — corrigée par la décision 499 dans les deux fichiers | 499 |
| INC-201 | La preuve n° 14 de `verify-auth.sh` figeait « zéro ligne sur `profiles` », absence que `CRM-022` a comblée | 2026-08-21 | **close** — assertion retournée par la décision 499 | 499 |
| INC-202 | `verify-mail-sync.sh` rouge d'un `pytest` absent de l'hôte, condition du §2.1 ter de `docs/CloudWorker.md` | 2026-08-21 | **close** — condition d'hôte, aucun fichier du dépôt en cause | 499 |
| INC-203 | Quatre tests unitaires de `CRM-081` et `CRM-044` figent une date rendue dans le fuseau de l'HÔTE : ils échouent sous tout fuseau autre qu'UTC | 2026-08-24 | **close** — les quatre attentes construites en heure locale, décision 508 ; suite verte sous quatre fuseaux | 503, 508 |
| INC-204 | `h-10` et `py-0.5` n'existent pas dans le CSS produit — même cause qu'INC-130, sur `EnTeteCard`, `Sommeil` et `BlocCoutsCard` | 2026-08-24 | **close** — réécrites en valeur arbitraire assumée par la décision 509 ; relevé du CSS produit ramené à la seule INC-130 | 503, 509 |
| INC-205 | `e2e/mail/ingestion.spec.ts`, puis `e2e/mail/dossiers.spec.ts`, échouent en CAMPAGNE et passent seuls — même famille qu'INC-128 et INC-172. Quatre campagnes enchaînées le 2026-08-24 : deux échecs sur deux scénarios DIFFÉRENTS, puis deux campagnes vertes, sans qu'une ligne du dépôt ne bouge. **REPRODUITE le 2026-08-27** par la session `CRM-064` §50 : `e2e:mail` rend « 1 failed, 41 passed » sur `dossiers.spec.ts` §276 « renommer un TRACK renomme son dossier et emporte ses enfants », et le **même** scénario rejoué SEUL rend « 1 passed » en 4,9 s. Contre-épreuve interne, sur le même commit ; la session ne touche aucun fichier du sous-système mail | 2026-08-24 | **ouverte** — comportement inchangé, étrangère à `CRM-062` puis à `CRM-064` | 504, 505, 528 |
| INC-206 | `docs/SPEC-relances.md` renvoyait, depuis la tranche 1, à un « chapitre 30 » de `docs/manual.md` qui n'existe pas et ne peut pas exister — le manuel numérote de 1 à 6 avec des suffixes latins | 2026-08-24 | **close** — référence corrigée en `3 quinquies` par la tranche 3, motif au §10.13 | 506 |
| INC-207 | La tranche 2 de `CRM-062` écrit un événement `stalled` que le fil d'une affaire rend **« Événement »** : le type n'est ni nommé, ni rangé, ni traduit | 2026-08-24 | **close par livraison** — la sous-tranche 3b le nomme, §10.3 | 506 |
| INC-209 | **DEUX preuves d'interface ne sont pas rejouables** : `commentaires-gestes.spec.ts` laisse le commentaire qu'il publie, `administration-arborescence.spec.ts` laisse le track `cree-par-admin` qu'il crée. `apply-seed.sh` est convergent sur les seules lignes `5eed…` et ne les retire donc pas — une seconde campagne dans la même session rend un verdict rouge qui ne dit rien du produit | 2026-08-24 | **close** — les DEUX cas corrigés et mesurés rejouables, décision 508 | 506, 508 |
| INC-208 | Les **six** routes transverses — `/ma-journee`, `/contacts`, `/couts`, `/objectifs`, `/affaires-figees`, `/reglages` — écrivent « Aucun channel » là où il n'y a pas de track courant : un manque énoncé pour une absence de contexte | 2026-08-24 | **ouverte** — comportement inchangé, étrangère à `CRM-062` ; arbitrage attendu | 506 |
| INC-210 | La migration 44 n'a pas la SECONDE garde d'INC-144 : depuis que `CRM-062` écrit `stalled`, tout rejeu du répertoire sur une base dont la contrainte a été réduite s'arrête en `23514` sur la 44, et les migrations 45 à 54 ne s'appliquent plus. La pile reste avec un vocabulaire amputé et toute trace serveur est refusée | 2026-08-25 | **close** — seconde garde posée par la décision 507, imputable à `CRM-062` | 507 |
| INC-211 | `scripts/verify-move-card.sh` rend « la restauration n'a pas rétabli l'état initial » EN SÉRIE et **57 contrôles, aucune anomalie** rejoué seul, seed reposé — la dégradation `b`, qui emploie la MÊME restauration, est verte dans le même passage | 2026-08-25 | *ouverte* — cause non établie, comportement inchangé, relève de `CRM-034` | 507 |
| INC-212 | `scripts/verify-mail-infra.sh` laisse en base son message « Preuve journal Stalwart propre », NON classé : l'inbox porte dès lors un troisième fil non classé, et l'état vide de `e2e/ui/sommeil-fil.spec.ts` ne peut plus être atteint. Troisième fichier de la famille d'INC-209 | 2026-08-25 | **close** — le harnais reprend son message des DEUX côtés, décision 508 | 507, 508 |
| INC-220 | `mail_sent` est écrit en base depuis la migration `0030` (`CRM-058`) et n'a JAMAIS figuré dans le vocabulaire de l'écran : neuf lignes du fil se lisent « Événement ». Deux preuves du repli s'en servaient comme témoin de type « inconnu », ce qui a rendu le manque invisible cinq unités durant | 2026-08-25 | **close** — type nommé, rangé en `discussion`, traduit et présenté ; les deux témoins révisés (décision 408) | 518 |
| INC-230 | La recherche LOCALE de la vue liste (`webapp/src/lib/liste-cards.ts`, colonne `cards.search_tsv` de la migration `0011`) employait la configuration `french`, qui n'est PAS insensible aux accents : MESURE, elle trouve Amelie sur `amelie` et societe sur `societe`, mais NE trouve ni creance sur `creance`, ni echeance sur `echeance`, ni proces sur `proces`. `CRM-065` ayant livre `app.francais_sans_accent` pour la recherche transverse, deux recherches du produit avaient deux vocabulaires | 2026-08-27 | `CRM-042` - mise en oeuvre DUE : redefinir `search_tsv` en `app.francais_sans_accent`, et REVISER (jamais retirer) les cinq preuves qui figent `french` explicitement | 532 |
| INC-227 | `e2e/ui/armement-sequence.spec.ts` §224 « UN SECOND ARMEMENT SUR LA MÊME AFFAIRE EST REFUSÉ » dépasse les 30 000 ms du délai de test **dans la série complète**, et passe SEUL en **2,0 s**. MESURÉ le 2026-08-26 par la session `CRM-064` 3b : la **même campagne, sur le même code**, l'a rendu VERT au premier passage et ROUGE au second — le changement de la session ne peut donc pas en être la cause déterministe. Même famille qu'INC-219, INC-224 et INC-225 | 2026-08-26 | *ouverte* — cause NON établie, et « intermittent » n'est pas un diagnostic. Comportement inchangé, aucun test désactivé, aucune temporisation. Relève de `CRM-063` | 526 |
| INC-228 | `e2e/ui/formulaire-selecteurs.spec.ts` §134 « le parcours tient au CLAVIER, sans souris » rend la console porteuse de `console.warning: WebSocket connection … failed: WebSocket is closed before the connection is established` **dans la série complète**, et passe SEUL en **1,9 s**, console vierge. MESURÉ le 2026-08-27 par la session `CRM-064` tranche 4 : la **même campagne, sur le même commit**, a rendu **662 passés / 1 échec** au premier passage et **663 passés, aucun échec** au second — la contre-épreuve est INTERNE, et un changement de code ne rend pas un verdict un coup sur deux. Le symptôme est celui que la sous-tranche 3a a corrigé À LA CAUSE sur `ma-journee.spec.ts` (décision 525, abonnement de niveau module survivant au démontage) : il reste donc une fenêtre où la socket se ferme avant la fin de sa poignée de main, que la correction n'a pas fermée. Cinquième entrée de la famille d'INC-219 | 2026-08-27 | *ouverte* — cause NON établie, et « intermittent » n'est pas un diagnostic. Comportement inchangé, aucun test désactivé, aucune temporisation ajoutée. Étrangère à la tranche 4, dont aucun chemin ne touche cette surface. Relève de `CRM-043` | 527 |
| INC-229 | LA COQUILLE NE DIT PAS DANS QUEL ESPACE DE TRAVAIL ON SE TROUVE dès qu'un compte en a plus d'un. MESURÉ le 2026-08-27 par la session `CRM-064` §50, sur une capture observée (`docs/captures/CRM-064/mentions-liste-vide-1440.jpg`) : Driss, rendu membre d'un SECOND espace le temps d'une preuve, ouvre une affaire de cet espace ; l'en-tête continue d'afficher **« P2Enjoy SAS »**, `workspaces.name` de l'espace **seedé**, et la barre latérale liste « Sonde 3b — track » à côté des trois tracks du seed, dans une **liste plate**, sans jamais nommer l'espace de chacun. L'écran affiche donc une affaire d'un espace sous le nom d'un autre. Aucun sélecteur d'espace n'existe | 2026-08-27 | *ouverte* — **comportement inchangé**, étrangère à `CRM-064`, dont aucune règle ne touche la coquille. Invisible jusqu'ici parce que le seed pose **un seul** espace et une seule appartenance par profil (M12 du §41) : aucune preuve du dépôt n'exerçait le cas multi-espaces. **Arbitrage attendu** : ce que la coquille doit rendre quand un compte appartient à plusieurs espaces — un sélecteur, un groupement des tracks par espace, ou la restriction explicite à un espace courant. Relève de `CRM-007` / `docs/SPEC-webapp.md` | 528 |
| INC-215 | `mail_outbound_identities.signature_html` existe depuis `CRM-053` et n'est lue par PERSONNE — ni `mail-sync` à l'envoi, ni l'écran de `CRM-089`, qui n'envoie délibérément jamais `p_signature_html`. Son nom annonce du **HTML** là où tout le sous-système expédie du **texte** | 2026-08-25 | **CLOSE le 2026-08-25** par `CRM-063` tranche 3, migration 58 : la colonne devient `signature_text`, elle est bornée, elle est LUE par la garde d'envoi et ÉCRITE par l'écran | 512, 516 |
| INC-216 | `public.rendre_modele_email` rend `card.next_action_at` **en UTC** : MESURÉ, aucune colonne de fuseau n'existe dans le schéma — seule `profiles.locale`, qui est une **langue**. Un destinataire français lira 09:00 là où le rendez-vous est à 11:00 en heure d'été | 2026-08-25 | *ouverte* — comportement ASSUMÉ et figé par une assertion, **arbitrage attendu** : à qui appartient le fuseau d'un email sortant | 514 |
| INC-217 | `supabase/tests/0052_relances_automatiques.test.sql` assertion 11 exige un passage `succeeded` de `p2enjoy-relances-cards-figees` dans `cron.job_run_details`, or ce job est planifié `23 3 * * *`. MESURÉ deux fois dans la même session : **rouge** à 12 h 45, **verte** à 13 h 50, le job ayant tourné entre-temps hors horaire — l'amorçage de dix secondes de `docs/SPEC-relances.md` §9.7 est réarmé par tout rejeu de la migration 54, et `verify-relances.sh` promeut le job. La preuve est donc verte **parce qu'un autre harnais a tourné avant elle**, jamais selon l'état du produit | 2026-08-25 | **close** — assertion révisée et preuve du moteur ARMÉE par le harnais, décision 508 | 514 |
| INC-218 | `scripts/verify-modeles-emails.sh` extrayait la liste des variables du §2.4 par un motif appliqué à TOUT le document : le tableau du §8.6 commence deux de ses lignes par `card.amount` et `card.next_action_at`, et le harnais rendait « la base et le §2.4 divergent » — quatorze noms contre douze — alors que la base et le §2.4 étaient d'accord. **Faux verdict rouge**, ligne de base établie | 2026-08-25 | **CLOSE le 2026-08-25** par `CRM-063` tranche 3 : l'extraction est bornée au seul §2.4 par `sed`. Le harnais rend de nouveau **44 contrôles, aucune anomalie** | 515, 516 |
| INC-219 | `e2e/mail/backfill.spec.ts` §« un premier contact ne descend jamais l'historique » échoue dans la SÉRIE complète et passe SEUL. Ouverte par `CRM-063` 4a le 2026-08-25 ; **REPRODUITE À L'IDENTIQUE le même jour par la sous-tranche 4b** — `e2e:mail` rend « 1 failed, 41 passed », le scénario seul rend « 1 passed » en **5,6 s** contre 5,1 s à l'ouverture. Deux sous-tranches sans aucun chemin vers l'ingestion IMAP produisent le même échec : la cause n'est donc imputable ni à l'une ni à l'autre | 2026-08-25 | *ouverte* — cause NON établie, et « intermittent » n'est pas un diagnostic. Comportement inchangé, aucun test désactivé, aucune temporisation. Relève de `CRM-056` | 517, 518 |
| INC-220 | `public.queue_outbound_email` (migration `0030`, `CRM-058`) garde son adresse de réponse par `where c.id = p_card_id and c.email_local_part is not null`. MESURÉ le 2026-08-25 : `cards.email_local_part` porte une contrainte **`not null`**, et une sonde qui tente de l'effacer est refusée par la base avant d'atteindre la fonction — ce prédicat ne peut JAMAIS être faux. Ce qui fait réellement tomber la garde est la concaténation `email_local_part || '@' || inbound_domain`, qui rend `NULL` quand `workspaces.inbound_domain` est nul, cette colonne-là étant nullable. La garde est **atteignable et utile** ; c'est la moitié explicite de sa condition qui est morte, et le code dit donc autre chose que ce qu'il fait | 2026-08-25 | *ouverte* — **comportement inchangé**, étranger à `CRM-063` 4b : `armer_sequence_relance` reprend la forme À L'IDENTIQUE plutôt que de faire diverger deux gardes sur le même fait. Relève de `CRM-058`. Le §12.4 bis de `docs/SPEC-modeles-emails.md` porte la mesure | 518 |
| INC-168 | L'unicité du nom d'un tableau d'objectifs porte AUSSI sur les tableaux archivés — `goal_boards_workspace_name_key` est TOTAL, là où l'index des budgets est partiel (`where closed_at is null`). La spécification ne disait pas si les archivés comptaient, et l'entrée présentait cet écart comme l'oubli probable de l'un des deux | 2026-08-28 | `CRM-082` — issue retenue : **le comportement en place est CONFIRMÉ**, aucune migration ; la règle vit dans `docs/SPEC-goals.md` §2.1 bis et `docs/SCHEMA.md` §9 bis.1 | 542 |
| INC-182 | Le badge de l'onglet « À saisir » ne PEUT PAS porter le même nombre que la mention du §4.4, que `docs/SPEC-costs.md` §4.8 exigeait pourtant égal : l'onglet liste les budgets **clôturés** que l'histogramme exclut, et la mention est rendue **par devise** quand un badge est un nombre unique. MESURÉ le 2026-08-20, et REMESURÉ le 2026-08-28 sur la pile seedée avec le jeton réel du business developer : **2 contre 1** sur le track « Studio web », **3 contre 2** au niveau du workspace | 2026-08-28 | `CRM-086` — issue retenue : la **n° 1**, l'égalité est RETIRÉE du §4.8 ; le badge compte la portée de l'onglet, la mention celle de son histogramme, et l'écran NOMME la portée du badge dès qu'il paraît (`docs/SPEC-costs.md` §4.8.3, `docs/DESIGN_SYSTEM.md` §5.31) | 544 |
| INC-170 | L'état « lecture seule » du canevas d'objectifs contredisait la règle « aucune commande éteinte d'avance » : `docs/SPEC-goals.md` §5.4 demandait une extinction pour le rôle `viewer`, là où `docs/DESIGN_SYSTEM.md` la refuse neuf fois | 2026-08-28 | `CRM-083` tranche 3 — **close** : la contradiction portait sur le DÉCLENCHEUR et non sur l'état. Le §5.4 est révisé sur ce seul point — la capacité consentie par la base (`public.ecriture_permise(goal_boards)`, migration 71) remplace le rôle —, la règle générale du design system n'est PAS amendée (§5.29 ter). `docs/SPEC-goals.md` §5.7, `docs/SCHEMA.md` §9 bis.8 bis | 546 |
| INC-183 | Le SEUIL d'ancienneté d'une ligne de coût n'existe nulle part, et `docs/DESIGN_SYSTEM.md` §5.31 promettait pourtant une variante `--color-danger-on-soft` « au delà d'un seuil ». Celui d'une card est une donnée de son étape de workflow (`workflow_steps.stale_after_days`, repli `workflow_nodes_catalog.default_stale_after_days`) ; une ligne de coût n'a ni étape ni nœud, et la colonne était livrée neutre depuis le 2026-08-20 | 2026-08-29 | `CRM-084` tranche 4 — issue retenue : la **n° 2**, le seuil est une DONNÉE du budget (`budgets.stale_after_days`, nullable, **sans repli**), `docs/SPEC-costs.md` §2.1 bis, `docs/SCHEMA.md` §9 bis.4, `docs/DESIGN_SYSTEM.md` §5.31 | 549 |
| INC-173 | Aucune surface ne gère les occurrences d'un budget récurrent : le §3.2 de `docs/SPEC-costs.md` nomme quatre gestes — ouvrir, libeller, doter, clôturer —, le §4.1 en COMPTE le résultat, et aucun chapitre ne décrivait l'écran qui les porte. Un budget récurrent créé à l'écran ne pouvait donc recevoir AUCUNE ligne de coût, le §4.7 l'écartant du sélecteur faute d'occurrence | 2026-08-28 | `CRM-084` tranche 3 — mise en œuvre DUE : la sous-surface de la table des budgets, `docs/SPEC-costs.md` §4.1 bis et `docs/DESIGN_SYSTEM.md` §5.47 | 539 |

---

## Ouverts

**Énumération PARTIELLE, et elle est signalée comme telle depuis le 2026-08-28 : INC-123, INC-124,
INC-125, INC-126, INC-136, INC-137,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160, INC-174,
INC-185, INC-186, INC-188, INC-189, INC-190, INC-191, INC-192, INC-193, INC-224,
INC-225, INC-226, INC-227, INC-228, INC-229, INC-231, INC-232, INC-233, INC-234, INC-236,
INC-238, INC-241, **INC-242**, **INC-244** et INC-243.**

*Mise à jour du 2026-08-30 : **INC-245** est consignée par la session qui ouvre `CRM-066` — la table
du chunk 5 et les titres de section de `docs/BACKLOG.md` donnent deux états contradictoires pour
`CRM-060`.*

*Mise à jour du 2026-08-29 : **INC-241** et son DOUBLON **INC-138** sont CLOSES — mises en œuvre par
la décision 560, qui remplace un comptage de fichiers par un recensement du routeur et le retourne
sur une arborescence mutée. **INC-139** est remesurée dans le même geste : deux de ses quatre
anomalies sont tombées, deux restent, dues à `CRM-041`.*

*Mise à jour du 2026-08-29 : **INC-239** est CLOSE — mise en œuvre par la décision 558, qui
corrige la garde de `0054` ET fournit à `CRM-087` la preuve mesurée de sa prémisse de
rejouabilité sur base peuplée.*

*Mise à jour du 2026-08-29 : **INC-240** est CLOSE — mise en œuvre par la décision 556 ; **INC-242**
est consignée par la même session.*

*Mise à jour du 2026-08-29 : **INC-183** est tranchée (décision 549) et retirée ; **INC-238** est
consignée par la même session.*

> **CETTE LISTE N'EST PAS LE COMPTE DES ENTRÉES OUVERTES, ET LE CHIFFRE QUI LA PRÉCÉDAIT ÉTAIT
> FAUX.** Mesuré le 2026-08-28 par la session `CRM-082`, en comptant les titres `### INC-…` du
> document : **cent sept** entrées portent encore leur texte complet dans cette section, quand
> l'énumération n'en nomme que **trente-huit**.
>
> *Remesuré le 2026-08-28 par la session `CRM-086`, après le retrait d'INC-182 : le document porte
> **cent huit** titres `### INC-…` pour **cent six** entrées distinctes, et l'énumération en nomme
> **trente-sept**. L'écart entre les deux comptes de titres n'est pas une dérive du document : deux
> entrées, **INC-179 et INC-209**, portent chacune **deux** sections de même titre. Le constat est
> laissé tel quel — le dédoublonner n'appartient pas à une session dont l'unité est ailleurs
> (`docs/CloudWorker.md` §4.2) — mais il explique pourquoi « cent sept » et « cent huit » ne se
> déduisent pas l'un de l'autre par le seul retrait d'une entrée.*
>
> Elle omet notamment INC-127 à INC-135, INC-142 à
> INC-151, INC-161 à INC-172, INC-194 à INC-223 et INC-235 ; elle nomme à l'inverse INC-228 et
> INC-229, qui n'ont plus de section. Elle omettait aussi INC-168, retirée ce jour.
>
> **La phrase est corrigée plutôt que le chiffre**, et c'est délibéré : réécrire l'énumération
> demande de vérifier cent sept entrées une par une, ce qui n'appartient pas à une session dont
> l'unité est ailleurs (`docs/CloudWorker.md` §4.2). Annoncer « trente-sept ouvertes » alors que le
> document en porte cent sept serait en revanche un chiffre complaisant, et le §4.2 bis les
> proscrit. **Les titres `### INC-…` font foi ; cette énumération ne fait pas foi.** —
**INC-168 est RETIRÉE le 2026-08-28** par la session `CRM-082`, qui l'a tranchée elle-même
(`docs/CloudWorker.md` §4.1 bis). Issue retenue : **le comportement en place est confirmé** — un
tableau archivé retient son nom, comme un track et un channel archivés retiennent leur `slug`, ce
que la mesure 2 du §2.1 bis.1 relève sur la vraie route REST. Le budget est l'exception, et son
écart est motivé : clôturer n'est pas archiver. La règle vit dans `docs/SPEC-goals.md` §2.1 bis et
`docs/SCHEMA.md` §9 bis.1 ; la décision est la **542**. *L'énumération ci-dessus ne la comptait
d'ailleurs pas — elle disait « trente-six » et n'en nommait pas INC-168, dont le texte vivait
pourtant dans cette section ; le retrait referme aussi cet écart de comptage.* —
**INC-182 est RETIRÉE le 2026-08-28** par la session `CRM-086`, qui l'a tranchée elle-même
(`docs/CloudWorker.md` §4.1 bis). Issue retenue : la **n° 1** — l'égalité que le §4.8 exigeait entre
le badge et la mention du §4.4 est **retirée**, les deux nombres ne comptant pas la même population,
et l'écart est **nommé à l'écran** plutôt que masqué : le nom accessible du badge dit ce qu'il
compte, et l'onglet « Vue d'ensemble » écrit la portée du badge dès qu'il paraît. Les issues 2 et 3
sont écartées avec leur motif au §4.8.3. La règle vit dans `docs/SPEC-costs.md` §4.8 et §4.8.3 et
dans `docs/DESIGN_SYSTEM.md` §5.31 ; la décision est la **544**. —
**INC-173 est RETIRÉE le 2026-08-28** par la session `CRM-084` tranche 3, qui l'a tranchée
elle-même comme `docs/CloudWorker.md` §4.1 bis l'exige depuis le 2026-08-27 — la règle qui
**remplace** l'interdiction que l'entrée invoquait pour ne rien décider. Issue retenue : la n° 1,
une sous-surface de la table des budgets. La règle vit désormais dans `docs/SPEC-costs.md`
§4.1 bis et `docs/DESIGN_SYSTEM.md` §5.47 ; la décision est la **539**. —
**INC-233** consignée le 2026-08-27 par la session `CRM-065` sous-tranche 2b, établie **par
comparaison à la ligne de base** : à 390 px, le titre de route d'un écran au nom long est réduit à
deux caractères et une ellipse — « Ca… » **avant** cette livraison —, ce que le §12.2 range parmi ce
qui ne se sacrifie pas. La cause probable est une règle du §5.12 **non appliquée** : l'identité de
session devrait passer en `sr-only` sous 768 px, et elle occupe une centaine de pixels. — **INC-232** consignée
le 2026-08-27 par la session `CRM-065` sous-tranche 2b : **sixième entrée de la famille d'INC-219**,
et la troisième dont la contre-épreuve est **interne** — un avertissement de console WebSocket fait
rougir `demarrage.spec.ts` dans la série, et le même fichier rend **11 passés** rejoué seul sur le
même commit. — **INC-231** consignée le
2026-08-27 par la session `CRM-065` sous-tranche 2b, **mesurée par le contrôle de classes avant
commit** : trois classes citées par deux écrans livrés ne sont **pas engendrées** par le CSS produit,
et leur effet visuel est donc silencieusement absent. C'est la faute exacte que le §11 du design
system décrit et qu'INC-158 a déjà consignée pour d'autres classes ; celles-ci sont **étrangères à
l'unité de la session**, et le comportement est laissé inchangé (`CLAUDE.md` §1). — **INC-229** consignée le 2026-08-27 par la
session `CRM-064` §50, **en regardant une capture** (`CLAUDE.md` §16) et non par un test : dès qu'un
compte appartient à plus d'un espace de travail, l'en-tête nomme le mauvais et la barre latérale
mélange les tracks des deux. Le cas était **inatteignable** jusqu'ici, le seed ne posant qu'un seul
espace ; c'est le chemin déterministe du §50 qui l'a rendu observable. Aucune règle n'est touchée,
et l'arbitrage sur ce que la coquille doit rendre appartient au responsable. — **INC-228** consignée le 2026-08-27 par la session
`CRM-064` tranche 4 : cinquième entrée de la famille d'INC-219, et la **seconde** dont la
contre-épreuve est interne — deux campagnes d'interface sur le même commit, un rouge puis un vert.
Son symptôme est celui que la sous-tranche 3a avait corrigé à la cause ailleurs, ce qui dit qu'il
reste une fenêtre non fermée. — **INC-227** consignée le 2026-08-26 par la session `CRM-064`
sous-tranche 3b : quatrième entrée de la famille d'INC-219, et la première dont la contre-épreuve
est INTERNE — deux campagnes sur le même commit, un vert puis un rouge. — **INC-226** consignée le 2026-08-26 par la session `CRM-064` tranche 1 :
trois lieux du dépôt renvoient les notifications à `CRM-063`, unité qui porte désormais tout autre
chose. — **INC-224 et INC-225** consignées le 2026-08-26 par la session `CRM-063`
sous-tranche 4c, toutes deux rencontrées en rejouant la campagne d'interface, toutes deux étrangères
à son unité. **INC-224** est mesurée sur l'**arbre pré-session** — la seule ligne de base valable
pour du travail déjà committé, leçon d'INC-223 — et rend le **même bilan des deux côtés**.
**INC-225** est de la famille d'INC-219 : elle n'échoue que dans la série, jamais isolée.

**INC-223 a été ouverte puis CLOSE le même jour, et à tort dans les deux sens.** La session
`CRM-063` sous-tranche 4c l'a consignée comme préexistante sur une **ligne de base invalide** — le
composant fautif était déjà COMMITTÉ, si bien que `git stash -u` ne retirait rien et que les deux
exécutions comparaient le même code. La vraie mesure a montré une **régression de la session
elle-même**, corrigée à sa cause. L'entrée est conservée pour la leçon de méthode qu'elle porte.

**INC-221 et INC-222 sont CLOSES le 2026-08-26**, par la sous-tranche 4c de l'unité qui les portait
— le journal de la décision 519 avait écrit que 4c en hériterait. Les deux rendaient rouge une
partie de `npm run test:sql` ; après correction, la campagne rend **60 fichiers, 2850 assertions,
aucune anomalie**. La liste passe donc de trente à **vingt-neuf**. —
**INC-193** consignée le 2026-08-20 par la session `CRM-088`, en écrivant la spécification de
l'écran de configuration des comptes entrants : le corps d'un refus de contrainte rendu par
PostgREST divulgue `secret_id`, la seule colonne que `CRM-052` révoque à `authenticated`. La liste
passe de vingt-sept à vingt-huit. Comportement **inchangé**, arbitrage attendu (sécurité des
données, `CLAUDE.md` §26 point 1). **INC-190,
INC-191 et INC-192** consignées le 2026-08-20 par la session qui a rejoué la série entière : la
liste passe de vingt-quatre à vingt-sept. **INC-189** consignée le 2026-08-20 par la
session `CRM-080` tranche 3 : « Alt et flèche REDIMENSIONNENT » d'`Objectifs.test.tsx` échoue par
**intermittence** en campagne — une largeur restée à sa valeur de départ, donc un appui dont l'effet
n'a pas été écrit — et **passe seul, deux fois, comme à la seconde campagne complète**. Étrangère à
la session, dont la ligne de base est établie par mesure : aucun fichier de `webapp/`, `supabase/`
ni `e2e/` n'a été touché. Relève de `CRM-081`. **INC-188** consignée le 2026-08-20 par la session
`CRM-080` tranche 2 : un scénario d'interface de `CRM-076` dépasse le budget de **30 s** du dépôt et
**passe à 90 s**. Ce n'est ni un défaut du produit ni une régression — ligne de base établie par
mesure, `webapp/`, `supabase/` et le fichier de preuve étant **identiques octet pour octet** au
point de départ de la session. Relever le budget verdirait la preuve sans rien corriger, et
l'entrée dit pourquoi c'est interdit.

**INC-187 est RÉSOLUE le 2026-08-20** par la session
`CRM-080` tranche 2, qui l'a traitée en préalable : ses trois attentes périmées ont été révisées
dans les fichiers eux-mêmes, et `e2e/ui/sommeil-fil.spec.ts` avec `e2e/ui/groupement-fils.spec.ts`
rendent **12 passés, aucun échec**. Voir l'entrée pour ce qui a été changé et pourquoi.

Précédemment vingt-trois : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160, INC-173, INC-174,
INC-182, INC-183, INC-185, INC-186 et INC-187** — **INC-187** était la plus urgente : `npm run
e2e:ui` rendait **546 passés, 3 échecs**, et les trois tenaient au **quatrième message du seed**
ajouté le 2026-08-20 par `CRM-060` sous-tranche 2 bis, dont la spécification promettait pourtant de
réviser « tous les contrôles qui comptent trois messages ».

Précédemment vingt-deux : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160, INC-173, INC-174,
INC-182, INC-183, INC-185 et INC-186** — **INC-186** consignée le 2026-08-20 par la session
`CRM-080` tranche 1 : `scripts/verify-scripts.sh` rend « la reconstruction sans CA n'emprunte pas
sa branche inactive », anomalie mesurée **des deux côtés d'un `git stash`** et donc préexistante.
Cause exacte non établie : ce poste est derrière un proxy TLS et renseigne `NPM_CA_FILE`, si bien
que le contrôle peut ne rien dire du produit. Non corrigée au passage — elle relève de `CRM-002`
ou de `CRM-015`.

Précédemment vingt et une : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160, INC-173, INC-174,
INC-182, INC-183 et INC-185** — **INC-185** consignée le 2026-08-20 par la session `CRM-060`
sous-tranche 2 bis : `e2e/ui/inbox.spec.ts` annonce dans son `finally` retirer l'événement de
timeline qu'il a produit, alors qu'aucun appelant ne le peut — un `DELETE` sur `card_events` rend
**403** à la clé de service elle-même, garantie posée par `CRM-044`. Rien ne devient rouge, les
compteurs d'événements étant des minorants ; c'est l'affirmation qui est fausse.

Précédemment vingt : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160, INC-173, INC-174,
INC-182 et INC-183** — **INC-182** et **INC-183** consignées le 2026-08-20 par la session `CRM-086`
tranche 6, en lisant `docs/SPEC-costs.md` §4.8 AVANT de le coder. Ce sont deux manques de
SPÉCIFICATION portant sur l'onglet même que la tranche livre, et non deux constats étrangers :
**INC-182**, le badge de l'onglet « À saisir » ne peut pas porter le même nombre que la mention du
§4.4, la clôture et la devise séparant structurellement les deux populations — mesuré 2 contre 1 sur
le seed ; **INC-183**, le seuil d'ancienneté que `docs/DESIGN_SYSTEM.md` §5.31 suppose n'existe nulle
part pour une ligne de coût, celui d'une card étant une donnée de son étape de workflow. Aucun des
deux n'est tranché sur place ; le comportement livré est nommé aux §4.8.1 et §4.8.2 de la
spécification.

Précédemment dix-huit : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160, INC-173 et
INC-174** — **INC-174** consignée le 2026-08-19 par la même session : le parcours clavier de la
grille champ × étape de `administration-workflows.spec.ts` échoue DANS une campagne complète et
passe SEUL en 29,8 s. Étranger au diff — aucun module de la tranche n'est monté sur
`/reglages/workflows` —, cause exacte NON établie.

Précédemment dix-sept : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159, INC-160 et INC-173** —
**INC-173** consignée le 2026-08-19 par la session `CRM-084` tranche 2 : `docs/SPEC-costs.md` §4.1
décrit une colonne qui COMPTE les occurrences ouvertes, le §3.2 nomme les droits d'écriture d'une
occurrence, et **aucun chapitre ne décrit l'écran qui porterait ces gestes**. Or le §4.6 exigera
d'en CHOISIR une pour rattacher une ligne de coût à un budget récurrent (`CRM-085`). Manque de
SPÉCIFICATION, laissé intact et non tranché sur place.

Précédemment seize : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158, INC-159 et INC-160** — **INC-160**
consignée le 2026-08-18 par la session `CRM-060` sous-tranche 4d : `verify-champs-formulaire.sh`
**dégrade `public.move_card`** en rejouant la migration `0009` pour se restaurer, et laisse en base
une version d'avant les migrations qui lui ont fait ÉCRIRE le commentaire qu'elle exige. Même
mécanisme qu'INC-129. Défaut ANTÉRIEUR et étranger à l'unité, prouvé tel sans `git stash`.

Précédemment quinze : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157, INC-158 et INC-159** — **INC-159** consignée
le 2026-08-18 par la session `CRM-060` sous-tranche 4d : deux commentaires de spécification et de
seed annonçaient « six types distincts » pour sept champs qui en couvraient **sept**. Écart de
COMMENTAIRE seul, qu'aucune assertion ne portait — `verify-champs-formulaire.sh` comptait bien sept.
Corrigé dans le même changement plutôt que reconduit faux, la sous-tranche réécrivant ces deux
paragraphes pour y porter le nouveau compte ; consigné ici pour que la correction ne passe pas pour
une livraison.

Précédemment quatorze : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155, INC-157 et INC-158** — **INC-158** consignée le
2026-08-18 par la session `CRM-060` tranche 4a : trois classes citées par trois composants ne sont
**pas engendrées** dans le CSS produit, donc silencieusement sans effet. Défaut ANTÉRIEUR, prouvé
tel par `git blame`, et laissé inchangé (`CLAUDE.md` §3.1).

Précédemment treize : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152, INC-155 et INC-157** — **INC-157** consignée le 2026-08-18 par
la session `CRM-060` tranche 4a : la barre d'onglets écrit « Aucun channel » sur les routes
transverses, qui n'ont pas de channel à lister. Défaut ANTÉRIEUR, observé sur une capture et
laissé inchangé (`CLAUDE.md` §3.1).

Précédemment douze : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138,
INC-139, INC-140, INC-141, INC-152 et INC-155** — **INC-155** consignée le 2026-08-18 par la session
`CRM-060` tranche 3 : elle n'est pas un défaut neuf mais le SECOND porteur d'INC-141, le compteur
« quinze cards seedées » vivant aussi dans `verify-move-card.sh` ; les deux se ferment ensemble.
Précédemment onze : **INC-123, INC-124, INC-125, INC-126, INC-136, INC-137, INC-138, INC-139,
INC-140, INC-141 et INC-152** — **INC-139** et **INC-141** consignées le 2026-08-17 par la session
`CRM-081` tranche 2 d (`verify-board.sh` complet rend trois échecs de plus que son mode
`--rapide`, tous mesurés identiques sur la ligne de base, donc préexistants ;
`verify-colonnes-protegees.sh` attend quinze cards seedées là où la base en porte quarante et une),
**INC-140** par une session concurrente du même jour, dont le numéro était déjà poussé lorsque la
présente entrée a été rebasée — d'où sa renumérotation en INC-141, résolue sur place et non par une
branche (`docs/CloudWorker.md` §0). **Sept ouvertes auparavant : INC-123, INC-124,
INC-125, INC-126, INC-136, INC-137 et INC-138** — les
deux avant-dernières consignées le 2026-08-17 par la session `CRM-081` tranche 2 b (le §16.12.2 écarte
`now()` en affirmant qu'il n'est pas évalué, alors que Postgres l'évalue ; `verify-board.sh` exige
que les channels ne soient lus qu'à un endroit, alors que le produit en compte quatre). **Cinq ouvertes auparavant :
INC-123, INC-124, INC-125, INC-126 et INC-136** — la dernière
consignée le 2026-08-16 par la session `CRM-081` (le dépôt d'un objet Storage rend
`InvalidAccessKeyId` sur un cluster fraîchement créé). **Quatre ouvertes auparavant : INC-123,
INC-124, INC-125 et INC-126** — la dernière consignée le
2026-08-16 par la session `CRM-030` (la proposition de clé perd la ligature « œ »). Les trois
premières, consignées par les deux sessions `CRM-079` du
2026-08-15 (navigateur absent pour les scénarios Roundcube ; `WARNING` de `mail-sync` interdit par
la preuve S3). Les trois précédentes — **INC-120, INC-121 et INC-122**, consignées le 2026-08-15 (garde des élévations de privilège des
migrations ; compteurs figés de `verify-preuves-refus.sh` ; identifiant non épinglé du workflow
dérivé dans les preuves de `CRM-078`). Les
dix-neuf entrées qui restaient en texte complet ont été **arbitrées le 2026-08-15
par les décisions 408 à 419**, sur instruction du responsable de trancher automatiquement tout ce
qui restait en suspens. Conformément à la règle de retrait de la décision 407, elles rejoignent
l'index ci-dessus dès l'arbitrage rendu ; **la mise en œuvre de chacune reste due** et est suivie
dans `docs/ARBITRAGES.md` et dans la Definition of Done de l'unité porteuse.

**Solde du 2026-08-15, troisième temps.** Trois entrées consignées par les sessions de `CRM-077` et
`CRM-078` — **INC-120**, **INC-121** et **INC-122** — sont arbitrées par les décisions **428 à 430**
et retirées. L'index passe à **cent vingt-deux**. **INC-120 était INC-094 rouverte** : un arbitrage
rendu le 2026-08-13 et non livré a fini par être redemandé sous un numéro neuf, ce qui est la
démonstration que la dette de mise en œuvre du §1 de `docs/ARBITRAGES.md` n'est pas une formalité.

Une nouvelle entrée n'est ouverte ici que dans les conditions de la doctrine ci-dessus : un choix
qu'aucune mesure ne permet de trancher seul, ou un point que `CLAUDE.md` §26 réserve au responsable.

---

---

### INC-226 — Trois lieux renvoient les notifications à `CRM-063`, unité qui porte tout autre chose

**CLOSE le 2026-08-26** — les trois renvois (`docs/SPEC-cards.md` §13.1 et deux lieux de `0015_commentaires.sql`) corrigés vers `CRM-064` et `docs/SPEC-notifications.md` dans le même changement que la spécification ; aucun quatrième porteur trouvé le 2026-11-28 (recherche des renvois « notifications → `CRM-063` »).

*Consignée le 2026-08-26 par la session `CRM-064` tranche 1, en écrivant `docs/SPEC-notifications.md`.*

**Le constat, mesuré par lecture.** Trois lieux du dépôt annoncent que les notifications de mention
appartiennent à `CRM-063` :

- `docs/SPEC-cards.md` §13.1 : « Les notifications appartiennent à `CRM-063`, et la table
  `notifications` n'existe pas » ;
- `supabase/migrations/0015_commentaires.sql`, commentaire de la colonne
  `card_comments.mentions` : « les notifications sont `CRM-063` » ;
- `supabase/migrations/0015_commentaires.sql` §0, même renvoi.

**Or `CRM-063` est « Modèles d'emails, signatures, séquences de relance »**, livrée et close le
2026-08-26, et elle ne porte aucune notification. L'unité qui les porte est **`CRM-064` —
« @mentions, notifications temps réel et préférences »**, `[ ]` à la table du chunk 5.

**La cause probable est une renumérotation.** Le renvoi date de `CRM-043` (2026-08-05), et la table
du chunk 5 a bougé depuis — c'est le mode de défaillance exact d'INC-069 et de la décision 335, qui
avaient déjà imposé qu'un numéro d'unité s'attribue en lisant la table et jamais le corps du
document.

**Ce que la session en fait, et ce qu'elle n'en fait pas.** Les trois renvois désignent l'objet
**de l'unité qui les corrige** : les laisser faux pendant qu'on livre la mention serait laisser le
dépôt se contredire sur le sujet même du changement. Les trois sont donc **corrigés vers `CRM-064`
et vers `docs/SPEC-notifications.md`** dans le même changement que la spécification. Aucune autre
occurrence n'est cherchée ni corrigée au passage : ce serait solder une dette de documentation
générale sous couvert de cette unité (`CLAUDE.md` §13).

**Aucun comportement ne change.** L'entrée est conservée ouverte le temps qu'un relecteur confirme
qu'aucun quatrième porteur ne subsiste.

---

### INC-221 — CLOSE le 2026-08-26 : une preuve d'armement laissait ses inscriptions en base, et le `ON DELETE RESTRICT` de la migration 60 en faisait rougir DEUX suites pgTAP sans rapport

**CLOSE le 2026-08-26** — CLOSE par `CRM-063` sous-tranche 4c : la preuve d'armement retire ses inscriptions.

*Consignée le 2026-08-26 par la session `CRM-060` tranche 6. **CLOSE le même jour par la session
`CRM-063` sous-tranche 4c**, qui est le porteur que cette entrée désignait — le journal de la
décision 519 écrivait que 4c « héritera d'INC-221 ».*

**CE QUI A ÉTÉ FAIT, ET C'EST LA PREMIÈRE DES DEUX VOIES QUE CETTE ENTRÉE PROPOSAIT** — son texte
disait qu'elle suffit. `e2e/api/armement-sequences.spec.ts` **retire** désormais ses inscriptions à
la clé de SERVICE, dans le même `finally` qui les refermait, et son scénario 17 gagne une seconde
assertion : **aucune inscription ne subsiste, FERMÉE COMPRISE**. La première assertion filtrait sur
`status=eq.active`, et elle était verte pendant tout le temps où le défaut existait — une preuve qui
prend un résidu pour un rangement cesse de le dénoncer.

`e2e/ui/armement-sequence.spec.ts`, livrée par 4c, porte la même garde dans son `afterEach`.

**LA CLÉ DE SERVICE EST NÉCESSAIRE, ET C'EST LE SEUL ENDROIT DU DÉPÔT OÙ ELLE L'EST SUR CETTE
TABLE** : le §12.10 n'expose AUCUN `delete` à personne — une inscription est une trace —, donc aucun
jeton de profil ne peut ranger ce résidu. La seconde assertion LIT elle aussi à la clé de service,
et pour une raison mesurée : la politique de lecture est `app.can_read_card`, si bien qu'un jeton de
profil ne verrait pas un résidu posé sur une affaire qu'il ne lit pas, et le contrôle serait vert
pour la mauvaise raison.

**MESURE APRÈS CORRECTION, 2026-08-26** : `npm run test:sql` rend **60 fichiers, 2850 assertions,
aucune anomalie**, et `e2e/api/armement-sequences.spec.ts` ses **17 scénarios**, la table restant
vide après son passage.

**La seconde voie n'est pas prise, et son intérêt demeure** : faire créer aux deux suites pgTAP leur
propre identité plutôt que de supprimer celle du seed les rendrait robustes à tout référencement
futur. Elle appartient à leur unité, non à `CRM-063`.

*Texte d'origine conservé ci-dessous.*

**Le constat.** `npm run test:sql` rend `0025_identites_sortantes_smtp.test.sql` et
`0033_quota_par_defaut.test.sql` en **« psql a échoué (code 3) »**, avec la même erreur pour les
deux :

```
ERROR: update or delete on table "mail_outbound_identities" violates foreign key constraint
       "card_sequence_enrollments_identity_fk" on table "card_sequence_enrollments"
DETAIL: Key (id)=(8abf5abc-…) is still referenced from table "card_sequence_enrollments".
```

**La chaîne, mesurée.** La migration `0060` pose `card_sequence_enrollments_identity_fk` vers
`mail_outbound_identities` en **`ON DELETE RESTRICT`** (`confdeltype = 'r'`, relevé dans
`pg_constraint`). `e2e/api/armement-sequences.spec.ts` arme quatre inscriptions sur une identité du
**seed**, les **ferme** — son propre contrat l'exige, et il le tient : leur `status` vaut `closed` —
mais ne les **supprime pas**. Les deux suites pgTAP ci-dessus suppriment cette identité dans leur
mise en place ; le `RESTRICT` le leur refuse, et leur transaction entière est abandonnée.

**REPRODUITE DANS LES DEUX SENS, le 2026-08-26, ce qui écarte l'hypothèse d'un état accidentel :**

| # | État | Mesure |
|---|---|---|
| 1 | `card_sequence_enrollments` **vidée** | `0025` rend ses **38** assertions, `0033` ses **4** — aucune erreur |
| 2 | `e2e/api/armement-sequences.spec.ts` joué **une fois** (17 scénarios verts) | **4** inscriptions `closed` demeurent, toutes sur l'identité `8abf5abc-…` |
| 3 | les deux mêmes suites rejouées | **la même violation de clé étrangère**, aux mêmes lignes |

**Pourquoi personne ne l'avait vue.** La décision 518, qui a livré la sous-tranche 4b la veille,
rapporte `test:sql` **vert**. Elle l'était : la table venait d'être créée et aucune inscription
n'existait encore. Le défaut n'apparaît qu'**une fois la preuve d'armement exécutée au moins une
fois** sur une base donnée, et il y **reste** — les inscriptions fermées ne sont retirées par
personne. Toute campagne qui joue `e2e:api` avant `test:sql` le rencontre donc, et toute campagne
qui les joue dans l'autre ordre ne le voit pas.

**Ce que cela dit du contrat.** Ce n'est pas la clé étrangère qui est en cause — un `RESTRICT` sur
une identité encore référencée est exactement ce que `CRM-063` voulait. C'est qu'une preuve d'API
laisse derrière elle un état que le dépôt ne considère pas comme du résidu, parce qu'elle a
**fermé** ce qu'elle a armé et croit donc avoir rangé. « Fermée » n'est pas « absente », et la clé
étrangère ne fait pas la différence.

**Arbitrage attendu du responsable, et deux voies existent** — aucune n'est prise ici :

- **la preuve range ce qu'elle crée** : `armement-sequences.spec.ts` supprime ses inscriptions en
  `finally`, à la clé de service, comme `contacts.spec.ts` le fait de ses sondes ;
- **les deux suites pgTAP créent leur propre identité** au lieu de supprimer une identité du seed,
  ce qui est la doctrine que la tranche 5 de `CRM-060` a payée pour apprendre — « sur une donnée
  partagée, une preuve ne mesure pas un absolu ».

La première est plus étroite et suffit ; la seconde est plus robuste et vaut pour tout référencement
futur. Le choix appartient au porteur de `CRM-063`.

---

### INC-222 — CLOSE le 2026-08-26 : une assertion pgTAP figeait une date que le seed TRANSLATE chaque jour

**CLOSE le 2026-08-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Consignée le 2026-08-26 par la session `CRM-060` tranche 6. **CLOSE le même jour par la session
`CRM-063` sous-tranche 4c**, porteur désigné.*

**CE QUI A ÉTÉ FAIT, ET C'EST EXACTEMENT CE QUE CETTE ENTRÉE DEMANDAIT.** L'assertion 13 de
`supabase/tests/0054_rendu_modeles_emails.test.sql` dérive désormais son attendu de la MÊME colonne
que le rendu :

```sql
(select to_char(c.next_action_at, 'DD/MM/YYYY HH24:MI')
   from public.cards c where c.id = '5eed0000-0000-4000-8000-0000000000c2')
```

**ELLE GARDE SON OBJET ENTIER, et c'est le point** : ce qu'elle prouve n'a jamais été la DATE, c'est
le FORMAT et le FUSEAU. `to_char` sans `at time zone` lit la colonne dans le fuseau de la session,
que `run-sql-tests.sh` laisse en UTC ; un rendu qui basculerait en heure locale ferait donc toujours
rougir l'assertion, et une date qui avance d'un jour ne la fera plus.

**MESURE APRÈS CORRECTION, 2026-08-26** : le fichier rend ses **53 assertions**, sans anomalie.

*Texte d'origine conservé ci-dessous.*

**Le constat.** `supabase/tests/0054_rendu_modeles_emails.test.sql`, assertion 13 :

```
not ok 13 - CRM-063 §8.6 — card.next_action_at rend JJ/MM/AAAA HH:MM en UTC, limite nommée
#         have: 25/08/2026 09:00
#         want: 24/08/2026 09:00
```

**La cause, mesurée.** L'assertion compare le rendu à la **chaîne littérale** `'24/08/2026 09:00'`.
Or `supabase/seed/apply-seed.sh`, section « 8 duodecies bis. Échéances », **translate** toutes les
échéances du seed sur le jour courant :

```sql
update public.cards
set next_action_at = next_action_at + (date_trunc('day', now()) - timestamptz '2026-08-21 00:00:00+00')
```

La valeur en base pour `…0c2` vaut donc `2026-08-25 09:00` aujourd'hui, `2026-08-26 09:00` demain,
et ainsi de suite. Elle valait `2026-08-24 09:00` le 2026-08-25 — le jour où l'assertion a été
écrite, et le seul où elle peut être verte.

**CE N'EST PAS CE QUE SON PROPRE COMMENTAIRE ANNONCE**, et c'est le point : le fichier écrit « la
voir rougir un jour signalerait qu'un fuseau a été introduit sans réviser le §8.6 ». Le garde-fou
est donc **déjà déclenché**, mais pour une cause que son auteur n'avait pas prévue — le calendrier,
non un fuseau. Une session pressée y lirait une régression de fuseau et chercherait sa cause là où
elle n'est pas. C'est la famille d'INC-203, sur un autre axe : là une heure locale, ici une date
mobile.

**Ce qu'il faudrait, et qui n'est pas fait ici** : l'assertion doit dériver son attendu de la MÊME
translation que le seed — comparer au rendu de `to_char(c.next_action_at, 'DD/MM/YYYY HH24:MI')` lu
en base, ou figer l'écart au jour courant plutôt que la date absolue. Elle garderait alors son objet
— prouver le FORMAT et le fuseau — sans dépendre du jour où on l'exécute. Le choix appartient au
porteur de `CRM-063`.


## Consignées le 2026-08-16 — trois constats étrangers à `CRM-079`, puis INC-126 et INC-127

Les trois suivent la doctrine du §1 : ils sont **mesurés**, ils sont **étrangers à l'unité de la
session**, et le comportement est laissé **inchangé**. Aucun des trois ne demande d'arbitrage : ce
sont des faits à porter par leur unité, pas des choix à trancher. *La troisième, **INC-125**, a été
consignée le 2026-08-16 par la session qui a clos `CRM-079`.*

### INC-162 — `verify-cards.sh` attend « 14/1/1/14 » là où le seed en produit « 15/1/1/15 » depuis `CRM-060` tranche 4d

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** la section 8 de `scripts/verify-cards.sh` — « le seed est conforme et convergent » —
compare l'état du seed à un compteur figé. Le seed a été enrichi depuis, et le compteur ne l'a pas
été dans le même changement. Le contrôle rougit donc sur une **dérive de compteur**, pas sur un
défaut du produit : les quarante-cinq autres contrôles du harnais sont verts, **y compris ses
suites globales** — `test:sql`, `test:unit`, `typecheck`, `types:check`, `build`, `e2e:api` et
`e2e:ui` — et ses trois dégradations de non-complaisance mordent toutes.

**Mesure, 2026-08-19, sur la pile seedée de cette session, harnais exécuté SEUL :**

```
scripts/verify-cards.sh
  8. Le seed est conforme et convergent — §9
     ECHEC  état du seed : « 15/1/1/15 », attendu « 14/1/1/14 »
  10. Suites, tests unitaires et build : les sept contrôles OK
  46 contrôles, 1 en échec.
```

**Étrangère à l'unité de la session.** `CRM-060` sous-tranche 4f **ne modifie pas le seed**, et
c'est vérifié plutôt que supposé : aucun de ses commits ne touche `supabase/seed/`, et
`git log -- supabase/seed/apply-seed.sh` désigne `7452bc1` — `CRM-060` tranche **4d** — comme
dernier changement, antérieur à cette session. Le comportement est laissé **inchangé**.

**Ce qui reste à trancher, et pourquoi cette session ne le tranche pas :** deux réponses sont
possibles — porter le compteur à « 15/1/1/15 » comme les compteurs de `verify-harness.sh` l'ont été,
ou constater que l'enrichissement de 4d a ajouté une ligne qu'il ne devait pas. Choisir demande de
relire ce que 4d a voulu, ce qui appartient à l'unité qui a enrichi le seed, pas à celle qui passe.

**Une observation d'exploitation, mesurée le même jour, et qui n'est PAS une entrée du registre mais
une précaution de méthode :** deux harnais lancés **en parallèle** se perturbent, l'un dégradant la
base pendant que l'autre mesure. `verify-seed-demo.sh` a rendu « 2 anomalies » pendant que
`verify-harness.sh` tournait, puis **69 contrôles, aucune anomalie** exécuté seul. Un verdict rendu
dans ces conditions ne dit rien du produit.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** `scripts/verify-cards.sh` (lignes 532-537) : voir INC-132 — le contrôle est retourné par la **décision 497** (INC-191), et le seed peut grandir sans le rougir.

### INC-161 — `e2e:mail` rougit sur un `WARNING` que la veille de `mail-sync` émet en fonctionnement NORMAL

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** le scénario `S3` de `e2e/mail/mail-sync.spec.ts` (ligne 231) exige que **chaque** ligne
de la console de `mail-sync` porte un niveau `DEBUG` ou `INFO`. Or la boucle de veille émet
`veille_compte_echoue` en `WARNING` dès qu'un compte n'a pas pu être relevé
(`mail-sync/src/mail_sync/veille.py` ligne 180), et c'est le cas sur une pile de développement
fraîchement seedée — le seed déclare des comptes entrants dont aucun serveur distant ne répond.

**Mesure, 2026-08-19, sur la pile seedée de cette session :**

```
npm run e2e:mail  => 41 passed, 1 failed
  S3 › chaque ligne est un JSON borné, sans secret ni avertissement
  Expected value: "WARNING" — Received array: ["DEBUG", "INFO"]

docker compose logs mail-sync | grep -c WARNING  => 1
{"timestamp":"2026-08-19T00:52:42.244Z","level":"WARNING","service":"mail-sync",
 "event":"veille_compte_echoue"}
```

**Étrangère à l'unité de la session**, qui n'a touché aucune ligne de Python ni de messagerie :
`CRM-060` sous-tranche 4e ne porte que le carnet de contacts et ses preuves. `pytest mail-sync/tests`
est d'ailleurs **vert, 242 tests**, ce qui confirme que le service se comporte comme son code le
dit — c'est l'attente du scénario qui ne prévoit pas ce cas.

**Ce qui est en jeu, et pourquoi ce n'est pas tranché ici.** Deux lectures se défendent, et elles
appartiennent à l'unité qui porte la messagerie, pas à celle-ci :

1. un `WARNING` sur un compte injoignable est le comportement **voulu** d'une veille — le silencier
   serait masquer une erreur (`CLAUDE.md` §18) —, et c'est alors le scénario `S3` qui doit tolérer
   `WARNING` en distinguant « avertissement métier attendu » de « avertissement de panne » ;
2. ou bien la veille ne devrait pas avertir pour un compte de démonstration que le seed sait
   injoignable, et c'est le **seed** ou le niveau de journalisation qui doit changer.

**Comportement laissé inchangé**, conformément à la doctrine du §1 : ni le scénario ni le service
n'ont été modifiés. Le contourner en assouplissant l'assertion serait précisément le « contournement
destiné uniquement à rendre une preuve verte » que `docs/CloudWorker.md` §3.1 interdit.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). Un `WARNING` de veille sur un compte injoignable n'est plus entendu par la preuve. Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.

### INC-160 — `verify-champs-formulaire.sh` laisse en base un `move_card` d'AVANT les migrations qui lui ont fait écrire son commentaire

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** exactement le mécanisme d'INC-129, sur un autre harnais. Pour se restaurer après ses
trois dégradations, `scripts/verify-champs-formulaire.sh` **rejoue**
`supabase/migrations/0009_champs_formulaire.sql` (quatre fois, lignes 169 à 438). Or des migrations
POSTÉRIEURES ont révisé `public.move_card` — la cinquième vérification y **conserve** désormais le
motif dans `card_comments` (INC-048, close) et `app.btrim_blancs` y retire les blancs **Unicode**
(INC-052, close). Le rejeu réinstalle la version d'avant : chaque exécution du harnais laisse en
base un `move_card` amputé de ces deux acquis.

**Mesuré le 2026-08-18**, et la chaîne est directe :

1. `npm run test:sql` **vert** avec la sous-tranche 4d appliquée : « 45 fichiers, 2269 assertions,
   aucune anomalie » ;
2. `scripts/verify-champs-formulaire.sh` exécuté ;
3. `npm run test:sql` rejoué **sans rien changer au dépôt** : **3 fichiers rouges, 10 assertions** —
   `0013_move_card` (8), `0014_valeurs_champs` (1), `0017_commentaires` (1), **toutes** portant sur
   le commentaire écrit par `move_card` et sur les blancs Unicode ;
4. état constaté directement : `pg_get_functiondef(public.move_card)` ne cite **plus**
   `card_comments` ni `btrim_blancs`.

Le harnais s'en aperçoit lui-même : ses deux dernières étapes, `npm run test:sql` et
`npm run e2e:api`, rendent ÉCHEC **alors que les deux passent isolément** — il se condamne avec sa
propre restauration.

**Étranger à l'unité, et prouvé sans `git stash`.** La sous-tranche 4d ne touche aucune migration,
aucune fonction SQL, et rien de `move_card` ; et la preuve n° 1 ci-dessus établit que le dépôt
modifié rendait `test:sql` **vert** avant l'exécution du harnais. La ligne de base du §2.4 de
`docs/CloudWorker.md` aurait dit la même chose au prix d'un `resetMe.sh` de plus.

**Comportement laissé INCHANGÉ.** La correction appartient au harnais — restaurer depuis l'état
courant plutôt qu'en rejouant une migration figée, comme INC-129 le pose déjà —, et elle dépasse
l'unité autorisée. Conséquence d'exploitation à connaître : **toute campagne qui suit une exécution
de ce harnais doit repartir d'une base rafraîchie** (`./resetMe.sh`), sans quoi elle mesure la
dégradation du harnais et non le produit.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Mesuré par INC-304 (close le 2026-11-01, `CRM-111` T1 ter) : `verify-champs-formulaire.sh` « ne laisse **aucun** résidu » à l'empreinte `pg_dump -s`. La migration `0009` ne définit d'ailleurs plus `move_card` (elle ne la cite qu'en commentaire).

### INC-159 — « Six types distincts » annoncé pour sept champs qui en couvraient sept — écart de commentaire, CORRIGÉ

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** `supabase/seed/apply-seed.sh` et `docs/SPEC-seed.md` §2.10 écrivaient tous deux « Six
types distincts sont couverts » à propos des sept champs seedés du workflow global. MESURÉ, ces sept
champs couvrent **sept** types : `money`, `select`, `date`, `textarea`, `checkbox`, `url`, `number`
— aucun n'est répété.

**Portée réelle : le commentaire, et lui seul.** Aucune assertion ne portait le six :
`scripts/verify-champs-formulaire.sh` comparait `types distincts` à **7** et rendait vert. Le défaut
était donc de la documentation vers le lecteur, non du produit vers la base.

**Antériorité.** Les deux phrases précèdent la sous-tranche 4d ; elles ne sont réécrites par elle
que parce qu'elle déplace le nombre lui-même (sept champs → neuf, sept types → neuf).

**Comportement retenu, et non arbitrage demandé** (doctrine du §1) : reconduire un nombre connu faux
dans une phrase qu'on réécrit n'est pas défendable. Les deux paragraphes portent désormais le compte
exact, et cette entrée existe pour que la correction soit **traçable** et ne se confonde pas avec la
livraison de 4d.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée (`7452bc17`) : l'écart de commentaire est réécrit avec le seed.

### INC-158 — Trois classes citées par des composants ne sont PAS engendrées, et n'ont donc aucun effet

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** exactement le défaut que `docs/DESIGN_SYSTEM.md` §11 décrit comme le plus dangereux du
projet — « une classe dont le jeton n'est pas déclaré n'est **pas engendrée du tout**, et en
silence ». Les espaces de noms de Tailwind étant remis à zéro, trois classes citées ne correspondent
à aucun jeton, et la règle CSS n'existe pas : le style annoncé par le composant n'est **jamais
appliqué**, sans qu'aucune erreur ne le signale. C'est le mécanisme par lequel `min-w-0` avait déjà
disparu avec sa garde de débordement, et c'est précisément ce que le contrôle du harnais existe pour
attraper.

**Mesuré le :** 2026-08-18, par `scripts/verify-webapp.sh`, contrôle 4 « Classes utilitaires
engendrées » : **236 classes citées, 3 absentes du CSS produit** — `h-10`, `py-0.5` et `text-text-1`.
Leurs trois porteurs, relevés à la source :

- `webapp/src/components/ui/Sommeil.tsx:99` — `py-0.5` sur la pastille « En sommeil » ;
- `webapp/src/app/EnTeteCard.tsx:936` — `h-10` sur un champ de l'en-tête d'affaire ;
- `webapp/src/app/AdministrationWorkflows.tsx:2298` — `text-text-1` dans l'éditeur de workflows.

Les trois sont plausibles à l'œil sans être appliquées : `h-10` doublait `--size-target`
(40 px = 10 × 4 px) mais l'échelle close ne déclare pas `10` ; `py-0.5` demande un demi-pas, que
l'échelle du §3 — fermée sur 0, 1, 2, 3, 4, 6, 8, 12 — ne connaît pas ; `text-text-1` nomme un jeton
de texte qui n'existe pas, la palette déclarant `--color-ink`, `--color-text-2` et `--color-text-3`.

**Antérieur, et prouvé tel plutôt que supposé.** `git blame` place les trois lignes au commit
`3c58a77`, bien avant cette session ; et `git diff` de la session montre qu'aucun des trois fichiers
n'est touché par `CRM-060` tranche 4a, qui n'ajoute que `Carnet.tsx` et son module de lecture. Le
contrôle était donc **déjà rouge** — la ligne de base n'a pas eu besoin d'être rejouée, la preuve
d'antériorité étant directe.

**Étranger à l'unité, et laissé inchangé** (`CLAUDE.md` §1, §3.1). La correction n'est pas
mécanique et appartient au porteur de chaque composant : elle demande de choisir, pour chacun, entre
la valeur de l'échelle la plus proche et l'ajout d'un jeton au thème — ce dernier étant une décision
de design system, pas une retouche de composant. Trois pistes, dans l'ordre de vraisemblance :
`h-10` → `h-[var(--size-target)]`, la forme déjà employée partout ailleurs ; `py-0.5` → `py-1`, seul
pas existant sous `py-2` ; `text-text-1` → `text-ink`, le jeton d'encre du §1.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Ses trois classes (`h-10`, `py-0.5`, `text-text-1`) sont traitées : `text-text-1` par INC-130 (close), `h-10` et `py-0.5` par INC-204 (close, `dd51551c`, réécrites en valeur arbitraire assumée). La confirmation mécanique est celle de `scripts/lib/classes-css.mjs`, jouée par `verify-webapp.sh`, `verify-board.sh`, `verify-liste.sh` et `verify-formulaire.sh`.

### INC-157 — La barre d'onglets écrit « Aucun channel » sur les routes transverses, qui n'en ont pas

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** un état vide rendu là où il n'y a rien à vider. La barre d'onglets de la coquille
(`docs/DESIGN_SYSTEM.md` §4 : « les channels du track courant ») est rendue sur **toutes** les
routes, y compris celles qui n'appartiennent à aucun track — `/inbox`, `/ma-journee`, `/reglages`
et désormais `/contacts`. Hors d'un track, elle affiche « Aucun channel ». Or ces routes n'ont pas
« aucun channel » : la notion de channel n'y a **aucun objet**. C'est la distinction que le §5.16
et le §5.9 posent ailleurs — un vide qui est un **fait** n'est pas un vide qui est une **absence
de sujet** —, et l'écran écrit ici le premier là où c'est le second.

**Mesuré le :** 2026-08-18, en OBSERVANT les captures (`CLAUDE.md` §16), non en lisant un test.
`docs/captures/CRM-060/carnet-contacts-1440.jpg` porte la mention sous l'en-tête ; la capture
antérieure `docs/captures/CRM-057/inbox-lg-1152.jpg`, produite par la session `CRM-057`, la porte
**déjà**, à l'identique. Le défaut est donc **antérieur** à cette session et étranger à son unité :
`/contacts` en hérite comme les trois autres routes transverses, il ne l'introduit pas.

**CINQUIÈME PORTEUSE, le 2026-08-18** : la fiche d'organisation
(`/contacts/organisations/:idOrganisation`), livrée par la tranche 4b, en hérite exactement comme
les quatre autres — `docs/captures/CRM-060/fiche-organisation-1440.jpg` porte la mention. Le
constat ne change ni la nature du défaut ni son arbitrage ; il élargit son emprise, et confirme
que la correction appartient bien à la coquille et non à chaque écran.

**Étranger à l'unité, et laissé inchangé** (`CLAUDE.md` §1, §3.1). Il ne corrompt rien et
n'empêche aucun geste : il ajoute une ligne sans objet en tête de cinq écrans. La correction
appartient à la coquille (`CRM-007`) et demande une décision qui n'est pas d'écran : la barre
doit-elle être **absente** hors d'un track — ce que le §4 laisse entendre en la disant « du track
courant » —, ou son état vide doit-il être reformulé ? Le premier semble juste, mais toucher la
coquille depuis une unité de carnet ferait exactement le contraire de ce que le §1 demande.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée par `CRM-131` (`fbbb0a6f`) : hors d'un track, `webapp/src/app/TabBar.tsx` (lignes 206-221) ne prétend plus une absence — il écrit « Ouvrez un channel… » (`tabs.pick`) quand des channels sont lisibles, et « Aucun channel » seulement quand il n'y en a aucun (`TabBar.test.tsx:104-114`). Mêmes constats : INC-180, INC-208.

### INC-156 — `verify-harness.sh` appelait une fonction inexistante et mourait au milieu — CORRIGÉ le 2026-08-18

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** un harnais s'interrompait silencieusement au tiers de son parcours en rendant quand
même un verdict. Sa section « 2 bis. Dénombrement des scénarios » s'ouvrait par `titre "…"`. **La
fonction `titre` n'est définie nulle part dans ce fichier** — les autres en-têtes emploient `echo`.
Sous `set -e`, l'appel rendait « titre: command not found » et **tuait le script à cette ligne**.

**Conséquence, et elle est large :** tout ce qui suit cette ligne n'a **jamais** été exécuté depuis
qu'elle existe — le dénombrement `--list` des trois projets, les compteurs `SCENARIOS_UI` et
`SCENARIOS_MAIL`, et toutes les sections suivantes. Le harnais dont le rôle est de dénoncer les
compteurs figés était lui-même arrêté avant de les lire. C'est la leçon d'INC-101 portée à sa
limite : un contrôle qui ne s'exécute pas ne ment pas, il se tait.

**Mesuré le :** 2026-08-18, des deux côtés d'un `git stash -u`. Sur `origin/main` sans aucun de mes
changements, le harnais rend « line 653: titre: command not found » après sa section 2 ; avec mes
changements, la même mort à la ligne 670. Défaut **antérieur**.

**Corrigé, parce que sans lui la révision des compteurs de cette session serait invérifiable.**
L'appel devient `echo`, comme les autres en-têtes du fichier, et le motif est écrit au-dessus de la
ligne. Le fichier était déjà modifié par cette session — `FICHIERS_SQL_ATTENDUS`,
`ASSERTIONS_ATTENDUES` et `SCENARIOS_API` révisés —, et c'est précisément le contrôle mort qui
devait valider cette révision. Même geste que pour INC-154.

**Un fait annexe, révélé par la même mesure et NON corrigé :** les compteurs de ce harnais étaient
restés à ceux de `CRM-060` **tranche 1** (43 fichiers / 2229 assertions / 696 scénarios) alors que
la tranche 2 en avait livré davantage. L'omission est nommée dans le fichier plutôt que lissée dans
un total qui semblerait n'avoir jamais dérivé.

**CE QUE LA CORRECTION A FAIT APPARAÎTRE, et qui reste à traiter par le porteur du harnais.** Le
harnais va désormais jusqu'au bout, et rend **31 contrôles, 3 anomalies** — des sections qui
n'avaient jamais tourné. L'une est explicitée par la sortie : « `npm run e2e:api` reste rouge après
restauration », conséquence mécanique d'**INC-136** (le dépôt Storage rend `InvalidAccessKeyId` sur
ce poste), tout contrôle exigeant une suite d'API **intégralement** verte échouant tant qu'INC-136
est ouverte. Les deux autres appartiennent aux sections de dénombrement et de balayage, et leur
diagnostic dépasse cette session : elles sont **laissées inchangées** et nommées ici. Ce n'est pas
une régression — c'est la mesure d'un harnais qui, jusqu'au 2026-08-18, s'arrêtait avant de les
rendre.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 (`91232661`). Les compteurs de `scripts/verify-harness.sh` (lignes 647, 823, 1264, 1841, 1889) restent des littéraux entretenus à la main : c'est INC-125, hors de cette fiche.

### INC-155 — INC-141 a un SECOND porteur : `verify-move-card.sh` fige lui aussi « quinze cards seedées »

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** compteur périmé dans un harnais — **exactement le défaut d'INC-141**, consignée le
2026-08-17 sur `verify-colonnes-protegees.sh`, mais dans un second fichier que cette entrée nomme
pour qu'une correction d'INC-141 ne laisse pas l'autre derrière elle. La ligne « les quinze cards du
seed sont là, aux étapes déclarées » compare `count(*) from public.cards where id::text like
'5eed%'` à `15`. Or le préfixe `5eed` couvre AUSSI les vingt-six cards de volume `…d001` à `…d026`,
posées par le seed lui-même (`supabase/seed/apply-seed.sh`, tableau `CARDS_VOLUME`,
`docs/SPEC-seed.md`). Le compte réel est donc **41**, et le contrôle est rouge sur une base
correctement seedée.

Cette entrée n'est donc PAS un défaut neuf : c'est l'inventaire complet d'un défaut déjà ouvert.
Elle se ferme avec INC-141, du même geste et par le même porteur.

**Mesuré le :** 2026-08-18, sur la pile seedée par `supabase/seed/apply-seed.sh`. `select count(*)
from public.cards where id::text like '5eed%'` rend `41` ; les vingt-six intruses portent toutes un
identifiant `5eed0000-0000-4000-8000-00000000d0xx` et sont bien du seed, non des résidus. Ligne de
base établie par `git stash -u` : le contrôle est rouge **des deux côtés**, donc antérieur.

**Étranger à l'unité, et laissé inchangé.** Le défaut appartient à l'unité qui a introduit
`CARDS_VOLUME` sans réviser ces compteurs, non à `CRM-060`. À la différence d'INC-154, il ne corrompt
rien : il rend un verdict faux, il ne dégrade pas la base — c'est pourquoi il est consigné et non
corrigé au passage (`CLAUDE.md` §1, §3.1), là où INC-154 l'a été. La correction consiste à comparer
au préfixe des seules cards de parcours ou à porter le compte à 41 en nommant les deux familles —
choix qui appartient au porteur d'INC-141.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** `scripts/verify-move-card.sh` (lignes 678-690) ne fige plus « quinze cards » : l'assertion est RETOURNÉE (INC-191, **décision 497**) — elle compare le compte à l'instantané relevé à l'OUVERTURE du harnais (`$CARDS_A_L_OUVERTURE`) et ne porte aucune valeur littérale.

### INC-154 — Trois harnais restauraient `move_card` depuis la migration 0019, effaçant le lot G — CORRIGÉ le 2026-08-18

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** des harnais laissaient le produit DÉGRADÉ en sortant — **cinquième occurrence** de la
classe des décisions 108, 135, 143, 145 et d'INC-153. `scripts/verify-valeurs-champs.sh`,
`scripts/verify-move-card.sh` et `scripts/verify-colonnes-protegees.sh` rejouent la migration `0013`
pour poser leurs dégradations, puis restaurent en rejouant la chaîne `12 → 13 → 14 → 19`, dont un
commentaire nomme la `0019` « dernière autorité sur `move_card` ». Elle ne l'est plus depuis le
**lot G** (décision 374, migration `0035_commentaires_lot_g.sql`), qui redéfinit `move_card` avec
`app.btrim_blancs` — les blancs Unicode d'INC-052 — et la conservation du commentaire de transition
d'INC-048. Chaque exécution de ces harnais réinstallait donc la version d'AVANT le lot G.

**Mesuré le :** 2026-08-18. Après une exécution de `verify-valeurs-champs.sh`,
`pg_get_functiondef('public.move_card(uuid,uuid,text)')` ne contenait plus `btrim_blancs` ;
`supabase/tests/0014_valeurs_champs.test.sql` rendait alors **`not ok 99`** (INC-048, le commentaire
conservé) et **`not ok 100`** (INC-052, une valeur réduite à une tabulation est vide) à l'exécution
SUIVANTE — un harnais qui s'empoisonne lui-même. Ligne de base établie par `git stash -u` :
`verify-valeurs-champs.sh` rend **34 contrôles, 1 en échec** sur `origin/main` sans aucun de mes
changements, et laisse `move_card` amputée. Le défaut est donc **antérieur**.

**Étranger à l'unité, mais dans les fichiers mêmes de cette session.** Il date des unités qui ont
livré le lot G sans réviser ces trois chaînes de restauration, donc étranger à `CRM-060` tranche 3.
Mais les trois fichiers étaient déjà modifiés par cette session — la migration `0047` redéfinissant
la même fonction que la `0013`, il fallait de toute façon l'ajouter à leurs chaînes —, et c'est
l'exécution de l'un d'eux qui a fait rougir la campagne. Même geste que la décision 447 pour
INC-153. **Corrigé** : `MIGRATION_LOT_G` est ajoutée derrière `MIGRATION_FINALE` dans les trois
chaînes, et `MIGRATION_RESOLUTION` derrière la `0013` partout où elle est rejouée seule. Après
correction, `verify-valeurs-champs.sh` rend **41 contrôles, aucune anomalie**, deux fois de suite,
et laisse en base un `move_card` porteur de `btrim_blancs` comme un validateur porteur de la
résolution.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 (`fa3498d8`) dans les trois chaînes de restauration ; la quatrième occurrence (INC-195) est close.

### INC-153 — `verify-mail-classement.sh` restaurait `classify_message` depuis la migration 0025, effaçant la garde §18.2 — CORRIGÉ le 2026-08-18

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** un harnais laissait le produit DÉGRADÉ en sortant — même classe que la décision 135 et
qu'INC-129. Sa dégradation « l'événement de timeline retiré du classement manuel » remplaçait
`public.classify_message` par un corps de sonde, puis le **restaurait en l'extrayant de
`supabase/migrations/0025_classement_messages.sql`**. Or `CRM-057` (migration `0028`, §18.2) a
**révisé** `classify_message` pour exiger un **second** droit — voir le message
(`app.peut_voir_message`) avant de le classer. La restauration depuis 0025 réinstallait donc la
version d'AVANT cette garde : chaque exécution du harnais laissait en base un `classify_message`
amputé de son contrôle de visibilité.

**Mesuré le :** 2026-08-18. Après une exécution du harnais, `pg_get_functiondef` de
`public.classify_message` ne contenait plus `peut_voir_message` ; `npm run test:sql` rendait alors
`0029_inbox_globale.test.sql` **rouge sur ses assertions 12 à 14** — « classer un message qu'on n'a
pas le droit de VOIR est refusé » recevait « caught: no exception ». Reproduit hors interface : un
`business_developer` qui ne voit pas un message non classé mais peut écrire une card **le classait
chez lui**, puis le lisait — le contrôle d'accès contourné par l'écriture, le défaut exact que
§18.2 fermait.

**Étranger à l'unité, mais dans le fichier même de cette session.** Le défaut est antérieur (il date
de la révision `CRM-057` qui n'a pas mis à jour la restauration du harnais), donc étranger à
`CRM-060` tranche 2. Mais il vit dans `verify-mail-classement.sh`, que cette session modifiait déjà
pour activer la règle 3, et c'est l'exécution de ce harnais qui a dégradé la base et fait rougir la
campagne. Le laisser aurait maintenu une mine qui corrompt la base partagée à chaque passage
(décision 135). **Corrigé** dans le même changement : la restauration extrait désormais
`classify_message` de `supabase/migrations/0028_inbox_visibilite.sql`, source autoritaire courante.
Après correction, le harnais rejoué laisse `classify_message` porteur de sa garde, et
`0029_inbox_globale.test.sql` repasse **22/22**.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 (`b8a320de`) : la restauration extrait `classify_message` de la migration qui la porte, `MIGRATION_LOT_G` derrière `MIGRATION_FINALE`.

### INC-152 — Un scénario au clavier de `commentaires-gestes.spec.ts` rend un verdict intermittent

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** flake préexistant sur une assertion de focus ; le scénario échoue **1 fois sur 3** en
rejeu isolé depuis un seed frais, et il échoue avec la même signature — `expect(locator).toBeFocused() failed` —
que ce soit sur mon changement ou sur la HEAD amont.
**Relevé le :** 2026-08-18, à la fin d'une campagne `npm run e2e:ui` qui a rendu **369 verts, 1
échec** sur ce seul scénario : « les deux actions sont atteignables AU CLAVIER, sans jamais
survoler » (`e2e/ui/commentaires-gestes.spec.ts:224`).

**Ce qui est mesuré, et comment.** Trois rejeus successifs, `--repeat-each=3`, sur la spec entière,
seed **frais** appliqué à chaque cycle :
- sur mon changement (deux corrections de harnais shell qui ne touchent AUCUN code d'interface) :
  **2 verts, 1 échec** ;
- sur `HEAD` amont, obtenu par `git stash -u`, seed réappliqué, dépendances inchangées :
  **2 verts, 1 échec** — même erreur, même position dans l'exécution.

Une anomalie présente des deux côtés de la ligne de base est préexistante (§2.4 de
`docs/CloudWorker.md`). Elle ne vient pas de cette session, et n'y appartient pas.

**Observation ajoutée le 2026-08-18 par la session `CRM-060` tranche 4a — l'intermittence est PLUS
LARGE que ce scénario, et plus large que l'assertion de focus.** Trois campagnes `npm run e2e:ui`
complètes ont été exécutées dans la même session, sur le même code, seed frais à chaque fois. Les
trois rendent **378 verts et 1 échec**, mais **l'échec change de scénario à chaque campagne** :

1. `coquille.spec.ts:177` — **échec RÉEL, imputable au changement** (la liste des entrées de
   navigation était figée à quatre) : révisé, puis vert ;
2. `commentaires-gestes.spec.ts:224` — ce scénario, mais **pas** sur l'assertion de focus décrite
   ci-dessus : sur la relecture en base de la ligne (`:280`), l'écran montrant déjà le texte modifié
   (`:279` verte) alors que la relecture rend l'ancien corps. Rejoué **seul** : **8/8 verts** ;
3. `formulaire.spec.ts:242` — « l'appelant anonyme n'obtient aucune card », pendant l'exécution de
   `scripts/verify-harness.sh`.

Trois scénarios distincts, trois fichiers distincts, un seul échec par campagne, et chacun vert au
rejeu isolé : le motif n'est donc pas propre à `commentaires-gestes.spec.ts`. Il ressemble à une
intermittence de la **suite sous charge** — un seul worker, dix minutes d'exécution, base partagée —
plutôt qu'à trois défauts indépendants. Cette observation est ajoutée ici parce qu'elle **élargit**
l'entrée sans la trancher : la piste de stabilisation reste celle écrite plus bas, mais elle devra
être cherchée au niveau de la suite, pas seulement du scénario.

**Pourquoi cette entrée existe.** Le scénario mesure une propriété d'accessibilité clavier, et il
la mesure correctement quand il aboutit — sa DoD est bien tenue par le produit. Ce n'est ni un
défaut à corriger sur mon périmètre, ni une régression : c'est une preuve **intermittente** à
stabiliser. La consigner ici la rend suivable ; la corriger reste dû à la prochaine session qui
touchera `commentaires-gestes.spec.ts` ou son support, avec pour piste de départ l'attente d'un
état de focus effectif (`toHaveClass` du wrapper, `getByRole().and(locator.locator(':focus'))`,
ou attente d'un événement DOM) plutôt que `toBeFocused()` seul.

**Portée honnête.** L'intermittence n'a jamais été observée sur d'autres scénarios de cette suite ;
les deux autres files du même dossier passent en 24/24 sur ce même rejeu isolé (§ décision 443).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Le scénario nommé (« les deux actions sont atteignables AU CLAVIER, sans jamais survoler », `e2e/ui/commentaires-gestes.spec.ts:280`) est stabilisé par INC-189 b (**décision 594**, `18904605`) : il attend la carte et « Modifier » avant de tabuler (ligne 316), 24/24 en trois répétitions. INC-189 close (`e670a74f`).

### INC-151 — Le projet `mail` était INLISTABLE sans Docker — CORRIGÉ le 2026-08-18

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** effet de bord au chargement du module ; la collecte des tests exige l'infrastructure.
**Relevé le :** 2026-08-18, en cherchant à COMPTER les scénarios sans les exécuter.

**Ce qui est mesuré.** `playwright test --list` énumère les scénarios sans en exécuter un seul. Il
rend **678** pour `api` et **368** pour `ui` — mais **`0 test dans 0 fichier`** pour `mail`, alors
que `e2e/mail/` porte **onze** fichiers et que `scripts/verify-harness.sh` en attend **42**
scénarios. La cause est nommée par Playwright lui-même :

```
Error: Command failed: docker inspect p2enjoy-mail-sync --format {{...}}
   at mail/backfill.spec.ts:42
```

`backfill.spec.ts` calcule `const RESEAU = docker('inspect', …)` **au premier niveau du module**.
Docker absent, l'import lève, et Playwright abandonne **tout le projet**. Le défaut est
**systémique** : **neuf des onze** specs de `mail` portent un appel `docker` ou `execFileSync` au
chargement.

**Ce qui n'est PAS en cause.** Aucune assertion n'est fausse, et la suite `mail` exige de toute
façon l'infrastructure pour s'exécuter — ce n'est pas la famille d'INC-146 et INC-147. Ce qui est
perdu est plus étroit : **on ne peut ni compter ni inventorier ces scénarios sans la pile**, là où
les deux autres projets s'y prêtent. Un compteur de harnais devient invérifiable dès que
l'infrastructure manque, au moment précis où l'on aimerait le vérifier autrement.

**CORRIGÉ, et l'arbitrage a d'abord été l'inverse — il faut le dire.** J'avais renoncé au motif que
refondre neuf suites sans pouvoir les rejouer introduirait plus de risque que de gain. Ce
raisonnement omettait un fait : **la propriété visée est vérifiable immédiatement**. Si le projet se
liste sans Docker, les imports sont propres — c'est la preuve même de la correction, et elle ne
demande aucune infrastructure.

Le remède est mécanique et **préserve le comportement par construction** : la constante devient une
fonction **mémoïsée**, avec la MÊME commande et la MÊME valeur. Seul le moment du calcul change — au
premier usage plutôt qu'à l'import —, ce qui est précisément l'intention.

**Preuve, mesurée après correction, Docker toujours absent :**

| Projet | Avant | Après |
|---|---|---|
| `mail` | `0 test dans 0 fichier` | **42 tests dans 11 fichiers** |
| `api` | 678 | 678 — inchangé |
| `ui` | 368 | 368 — inchangé |
| **tous projets** | `0 test dans 0 fichier` | **1088 tests dans 82 fichiers** |

678 + 368 + 42 = 1088 : le compte est exact, et le listage **global** fonctionne lui aussi, alors
qu'il échouait avant pour la même cause. `npm run typecheck` est vert.

**Ce qui reste non vérifié, et qui est nommé.** L'EXÉCUTION des suites `mail` exige l'infrastructure
et n'a pas eu lieu. La correction ne change ni la commande passée à `docker`, ni sa valeur, ni
l'ordre des gestes d'un test ; le risque résiduel est celui d'un `docker inspect` déplacé de
l'import au premier appel. La première exécution après le retour du poste doit le confirmer.

**Bénéfice immédiat de cette découverte, tout de même.** Le compteur `SCENARIOS_UI`, posé par
déduction le matin faute de pile (décision 435), a pu être **confirmé par mesure directe** :
`--list` rend bien **368**. `SCENARIOS_API` l'est aussi, à **678**. Un compteur dérivé est redevenu
un compteur observé, sans que Docker revienne.

**Et le compteur de `mail` lui-même a pu être corroboré, malgré l'inlistabilité.** Le dénombrement
des déclarations `test(` dans les onze fichiers rend **40**. L'écart avec les **42** attendus
s'explique **exactement** : `infrastructure.spec.ts` déclare un test **dans une boucle** sur trois
boîtes — la boîte système et les deux boîtes personnelles —, si bien qu'une déclaration produit
trois scénarios. **39 + 3 = 42.** Le compteur du harnais est donc juste, et les **trois** projets
sont désormais vérifiés sans Docker.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 (`c6a6f1b0` ; dénombrement des scénarios sans exécution, `6a707d13`).

### INC-150 — Un harnais sur cinquante et un a reçu une façade `npm`, contre la règle du README

**CLOSE le 2026-11-29** — arbitrage du responsable (décision 1050, point 2) : **retirer l'alias `verify:identites`**. Fait : l'alias est retiré de `package.json` ; contrôle de sources `webapp/src/lib/facade-npm.test.ts` (aucun script `npm` ne lance un `scripts/verify-*.sh`), **ROUGE avant** (« expected [ 'verify:identites' ] to deeply equal [] »), **vert après** (3 tests) ; le harnais reste lancé par son script, `./scripts/verify-identites.sh`, que le README §5 liste déjà. Les cinquante et un harnais gardent une façade unique.

**Nature :** doublure d'interface contredisant une règle écrite ; arbitrage dû au responsable.
**Relevé le :** 2026-08-18, par audit statique du `package.json` contre `README.md`.

**La règle, écrite au README §5.** « **Les scripts sont la façade canonique, et `npm` ne les double
jamais** » (INC-008, close le 2026-08-13). Le motif y est donné : « Deux façades pour un même geste
font diverger la documentation de l'une des deux. » Le `package.json` doit donc porter « les
commandes qui appartiennent réellement à la chaîne Node — types, build, tests — **et rien d'autre** ».

**Ce qui est mesuré.** Quatre des treize scripts `npm` appellent un script shell :

- `test:sql`, `types:check` et `types:generate` sont **conformes** : ce sont des commandes de la
  chaîne Node — tests et types — dont l'implémentation se trouve être un shell. La règle vise les
  gestes de cycle de vie de la pile, pas le langage d'implémentation.
- **`verify:identites` → `./scripts/verify-identites.sh` ne l'est pas.** Ce n'est ni un type, ni un
  build, ni un test de la chaîne Node : c'est un **harnais de vérification**, la famille même que le
  README réserve aux scripts. Et c'est **le seul des cinquante et un harnais** à recevoir un alias
  `npm`.

**Deux faits qui aggravent la singularité.** Cet alias n'est **appelé par personne** — ni par un
autre script, ni par la documentation, ni par un harnais : la recherche dans tout le dépôt ne rend
que sa propre définition. Et il n'est **documenté nulle part** — ni au `README.md`, ni dans `docs/`.
C'est exactement la divergence que la règle d'INC-008 voulait prévenir : une seconde façade que
personne n'entretient.

**Ce que je NE fais PAS.** Le retirer. Un script du `package.json` est une **interface publique du
dépôt** : il peut être appelé par une habitude du responsable, un raccourci d'éditeur ou une chaîne
d'intégration hors dépôt, qu'aucune recherche locale ne verrait. Le supprimer sur la foi d'un `grep`
serait une décision d'interface prise sans mandat.

**Arbitrage demandé, deux issues.** Ou bien l'alias est retiré, et les cinquante et un harnais
gardent une façade unique. Ou bien il est **assumé et documenté** au `README.md`, et la règle y est
nuancée pour dire quelles vérifications méritent un raccourci `npm`. La situation actuelle — une
exception non écrite à une règle écrite — est la seule qui ne se défende pas.

### INC-149 — Trente et un tokens existaient sans figurer au design system — CORRIGÉ le 2026-08-18

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** dérive documentaire ; le design system décrivait des valeurs sans jamais les nommer.
**Relevé le :** 2026-08-18, par audit statique — aucune exécution requise, donc valable malgré la
panne du poste (INC-145).

**Ce qui est mesuré.** `webapp/src/styles/tokens.css` définit **60** tokens.
`docs/DESIGN_SYSTEM.md` n'en citait que **29**. Trente et un existaient donc dans le produit sans
figurer au document que `CLAUDE.md` §4 rend obligatoire — lequel exige nommément que « les tokens »
y soient décrits.

**La dérive était subtile, et c'est pour cela qu'elle a duré.** Le document décrivait bien les
*valeurs* — « H1 26 px », « échelle 4, 8, 12, 16, 24, 32, 48 px », « ombre `0 1px 3px` » — mais en
**prose**, sans jamais donner le nom du token. Un développeur cherchant `--text-h2`, `--spacing-3`
ou `--size-sidebar` ne trouvait **rien**, et devait relire le CSS. Le document n'était donc pas faux ;
il était inutilisable pour ce à quoi il sert.

**Corrigé, sans toucher à une seule décision de conception.** Quatre tableaux ajoutés : typographie
(9 tokens), espacement (8), ombre et durée (4), dimension (6), plus les trois seuils responsive et
trois couleurs restées anonymes. **Aucune valeur n'a été changée** : le document a été aligné sur le
CSS, jamais l'inverse.

**Vérification.** Recompté après correction : **58** tokens sur 60 sont désormais nommés
littéralement. Les deux derniers — `--color-brand-on-soft` et `--color-success-on-soft` — sont
couverts par la **règle de famille** `--color-*-on-soft`, écrite explicitement au §1 : c'est la
recherche littérale qui ne la voit pas, non le document qui manque.

**Ce que la dérive apprend.** Une documentation peut être exacte et pourtant manquer à son office.
Le contrôle utile n'est pas « le document dit-il vrai ? » mais « répond-il à la question qu'on lui
pose ? ». Ici la question est « que vaut `--spacing-3` ? », et elle restait sans réponse.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 (`f92df93c`), sans toucher à une décision de conception.

### INC-148 — Quatorze unités n'ont aucun test unitaire dédié, là où `CLAUDE.md` §15 en exige un

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-25 (décision 992)** : pour une unité d'infrastructure, son harnais dédié tient lieu de test unitaire ; la règle est précisée et le harnais de chacune des quatorze unités est nommé ; écarté : rouvrir les quatorze unités.

**Nature :** exigence générale non tenue, arbitrage dû au responsable.
**Relevé le :** 2026-08-18, par audit statique — le poste Docker étant tombé, la mesure ne repose
sur aucune exécution et reste donc valable quel qu'en soit l'état.

**La règle.** `CLAUDE.md` §15 : « Toute unité de backlog doit disposer au minimum d'un test unitaire
spécifique **et** d'un test E2E spécifique. » Le §27 ajoute qu'une règle locale « ne doit jamais
réduire les exigences de vérification » du fichier général. Une Definition of Done d'unité qui
n'exige pas de test unitaire ne peut donc pas, à elle seule, dispenser de cette obligation.

**La mesure.** Les `@verifies` des trois familles de tests unitaires du dépôt — Vitest
(`webapp/src/**/*.test.ts[x]`), pgTAP (`supabase/tests/*.test.sql`) et pytest
(`mail-sync/tests/*.py`) — citent **43** unités. Le backlog en déclare **57**. **Quatorze** ne sont
donc citées par aucun test unitaire :

`CRM-000`, `CRM-001`, `CRM-002`, `CRM-004`, `CRM-006`, `CRM-008`, `CRM-011`, `CRM-015`, `CRM-016`,
`CRM-046`, `CRM-047`, `CRM-050`, `CRM-070`, `CRM-080`.

**Classées par ce qu'elles livrent réellement, mesuré par leurs `@spec` :**

- **Quatre ne livrent AUCUN fichier de code** — `CRM-011`, `CRM-046`, `CRM-047`, et par construction
  `CRM-000`, `CRM-070`, `CRM-080`. Pour celles-là, l'exigence n'a pas d'objet évident : `CRM-011`
  configure GoTrue et l'invitation, `CRM-046` livre un seed, `CRM-047` un manuel. *À noter :
  la logique d'authentification, elle, EST couverte — `webapp/src/lib/auth.test.ts` — mais sous la
  citation `CRM-009`.*
- **Huit livrent du code et n'ont pas de test unitaire propre** : `CRM-001` (6 fichiers),
  `CRM-002` (4), `CRM-006` (3), `CRM-008` (5), `CRM-015` (3), `CRM-016` (5), `CRM-050` (4), et
  `CRM-004`. Leurs preuves existent — harnais `verify-stack.sh`, `verify-scripts.sh`, suites d'API —
  mais ce sont des preuves d'intégration, pas des tests unitaires.

**CORRECTION DU MÊME JOUR — J'AI SURESTIMÉ L'ÉCART, ET IL FAUT LE DIRE AVANT LA SUITE.** La mesure
ci-dessus ne comptait que **trois** familles de tests. Elle ignorait la quatrième, et c'est la
principale du projet : les **51 harnais** `scripts/verify-*.sh`, dont les `@verifies` couvrent
**51 unités** — `scripts/verify-auth.sh` cite nommément `CRM-011` et porte **42** occurrences de
l'invitation, exactement la preuve que sa Definition of Done exige dans Inbucket.

**Mesure refaite, toutes familles confondues** — Vitest, pgTAP, pytest, harnais et suites E2E :
**trois** unités seulement ne sont couvertes par aucune preuve, et les trois ne livrent aucun code —
`CRM-000` (socle documentaire), `CRM-070` (note d'arbitrage), `CRM-080` (non commencée).

**Ce qui subsiste, et qui est plus étroit que ce que j'avais écrit.** Il n'y a **pas** de trou de
couverture. La question qui demeure porte sur la **NATURE** de la preuve, non sur son absence :
`CLAUDE.md` §15 demande un test *unitaire*, et huit unités porteuses de code — `CRM-001`, `CRM-002`,
`CRM-004`, `CRM-006`, `CRM-008`, `CRM-015`, `CRM-016`, `CRM-050` — sont prouvées par des harnais,
c'est-à-dire par de l'**intégration**. Leur contrat est vérifié ; il ne l'est pas à l'échelle
demandée par le §15.

*Le titre de cette entrée est conservé tel qu'il a été écrit, et non réécrit après coup : il dit ce
que j'avais mesuré, et cette correction dit ce que j'avais manqué. C'est la même discipline que
j'applique aux assertions du dépôt — réviser, jamais effacer.*

**Ce que je NE tranche PAS, et pourquoi.** Deux lectures se défendent. Ou bien §15 vaut pour toute
unité sans exception, et les huit unités `[x]` porteuses de code doivent être rouvertes pour
recevoir des tests unitaires en plus de leurs harnais. Ou bien l'exigence vise le code **testable
unitairement**, et une unité d'infrastructure — un script de lancement, une pile Compose, un
gabarit d'email — la satisfait par le harnais qui l'éprouve réellement. **Trancher moi-même reviendrait à réduire ou à durcir une exigence du
responsable**, ce que ni le §26 ni le §27 ne m'autorisent. **Arbitrage demandé.**

**Ce que je me refuse à faire en attendant.** Écrire des tests unitaires de complaisance pour faire
tomber le compteur à zéro. Un test qui affirmerait qu'un script existe, ou qu'un type généré se
compile, serait exactement l'assertion qui ne peut pas échouer décrite en INC-146 et INC-147. Le
défaut est nommé ; il n'est pas maquillé.

**ARBITRÉE par le responsable le 2026-11-25 (décision 992) et MISE EN ŒUVRE : pour une unité d'infrastructure, son harnais dédié tient lieu de test
unitaire ; écarté : rouvrir les quatorze unités. CLOSE.** La règle, ses bornes et le harnais de chacune des quatorze unités sont écrits à
`docs/SPEC-test-harness.md` §7.3. Au passage, `CRM-070` n'est plus un écart (deux tests unitaires la citent), et `CRM-011` pointe désormais
`verify-session-sso.sh` et `verify-authz.sh` — `verify-auth.sh` n'existe plus.

### INC-147 — La preuve de refus n° 9 mesure une absence, pas un refus

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** assertion trop large sur un objet jamais créé ; la preuve ne peut pas échouer.
**Relevé le :** 2026-08-18, par relecture, dans le prolongement d'INC-146 — et **le scénario est
vert**, comme l'était le précédent.

**Ce que le scénario prétend prouver.** `e2e/api/ingestion.spec.ts`, `REFUS N° 9` : « une pièce
`infected` et une pièce `pending` ne se téléchargent pas ». C'est la preuve n° 9 du §7 de
`docs/SPEC-permissions-rls.md`, retournée en refus mesuré quand `CRM-054` a livré
`mail_attachments` et son bucket.

**Ce qu'il fait réellement.** Il insère la LIGNE de métadonnées via PostgREST, puis demande
`GET /storage/v1/object/mail-attachments/<chemin>` avec deux jeux d'en-têtes, et asserte
`expect([400, 401, 403, 404]).toContain(statut)`. **Aucun octet n'est jamais déposé** : les deux
seuls appels à Storage du fichier sont ce `GET` et un `list`. Le commentaire du scénario le dit
lui-même — « le dépôt réel se fait par le service ; ici, seule la LECTURE est éprouvée ».

**Pourquoi il ne peut pas échouer.** Un objet qui n'a jamais été déposé rend **404**, valeur
acceptée par l'assertion. Le scénario serait vert avec ou sans politique de Storage, avec ou sans
`av_status`, et même si la pièce saine était librement téléchargeable — puisqu'il ne teste jamais
une pièce réellement présente. **Il ne distingue pas « refusé » de « inexistant ».**

**Ma part dans ce constat, et elle n'est pas mince.** Le matin du 2026-08-18, en corrigeant
`scripts/verify-preuves-refus.sh`, j'ai câblé ce scénario comme la preuve n° 9 « exercée et verte »,
au motif qu'elle avait migré de fichier. **J'ai vérifié qu'elle TOURNE, pas qu'elle PROUVE.** Le
libellé du contrôle est corrigé le jour même : il annonce désormais que le scénario existe et tourne,
et que sa valeur probante est en défaut.

**LE REFUS EST POURTANT BIEN PROUVÉ — AILLEURS, ET CORRECTEMENT.** La suite de `CRM-057`,
`e2e/api/inbox.spec.ts` §18.5, fait exactement ce qu'il faut : elle **DÉPOSE** les objets avec la
clé de service (`200`/`201` assertés), vérifie que la pièce **`clean` se télécharge en `200` et que
son contenu est le bon** — le témoin positif sans lequel un refus global passerait pour une
politique correcte —, puis mesure le refus des pièces `infected`, `pending` et `skipped`, pour
l'administratrice, pour un `viewer` et pour l'anonyme. Là, un `404` signifie bien « masqué par la
politique », puisque l'objet vient d'être déposé et qu'un autre est lisible au même endroit.

**CORRIGÉ le 2026-08-18, sur les deux points.**

1. **Le contrôle du harnais vise désormais la preuve SAINE**, `e2e/api/inbox.spec.ts`, et exige
   qu'y figure le **témoin positif** — la pièce `clean` servie en `200`. C'est ce témoin qui rend
   les refus concluants : sans lui, un refus global passerait pour une politique correcte.
2. **Le scénario creux cesse de s'annoncer comme le refus n° 9.** Il n'est pas supprimé — ce qu'il
   mesure garde une valeur propre : la ligne de métadonnées est bien créée, et le bucket ne sert pas
   un chemin qu'aucun dépôt n'a rempli. Il s'intitule désormais « un chemin de pièce jamais déposée
   n'est servi à personne », ce qui est exactement ce qu'il fait. Un contrôle d'ingestion, pas une
   preuve d'autorisation.

**UNE CORRECTION DE MA CORRECTION, le même jour.** Le contrôle exécutait d'abord le fichier
**entier** — neuf scénarios — et échouait si l'un d'eux tombait. Un échec sans rapport avec les
pièces jointes aurait donc été rendu « la preuve n° 9 n'est pas exercée » : exactement l'accusation
fausse que ce registre reproche au contrôle des ports en INC-145. La portée est resserrée par un
filtre `-g`, et le verdict ne peut plus parler que du scénario visé.

**CE QUI EST VÉRIFIÉ, ET CE QUI NE L'EST PAS.** `bash -n` et `npm run typecheck` sont **verts**. Le
filtre a été éprouvé sans Docker : `--list` avec `-g 'se télécharge'` sélectionne **exactement un
test**, celui de la preuve — le libellé visé par le harnais est donc bien celui que Playwright
imprime, et cette moitié du doute est levée. **L'EXÉCUTION du scénario, elle, n'a pas eu lieu** : le
poste Docker est tombé, et la première exécution après son retour doit la confirmer.

**Troisième occurrence de la même famille.** INC-146 en décrit deux — une assertion d'absence qui
lit un `PGRST202` de signature non correspondante, et une seconde de même forme. Le motif commun est
constant : **l'assertion réussit pour une raison qui n'est pas celle qu'elle nomme**. Le remède est
constant lui aussi : écrire l'assertion de façon qu'elle ne puisse réussir QUE pour la raison
annoncée, et lui adjoindre un témoin positif quand un refus est en jeu.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 sur les deux points (`7fa90a68`, `b4437abf`) : le refus des pièces jointes est prouvé, mais là où l'entrée ne le cherchait pas ; soldée par la **décision 443** (`2d87b126`).

### INC-146 — Une assertion qui fige une absence est restée VERTE après la naissance de son objet

**CLOSE le 2026-08-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** fausse preuve ; le mécanisme de la décision 51 a échoué sans le dire.
**Relevé le :** 2026-08-18, par relecture — la pile ne tournait pas, et aucune exécution n'aurait
trouvé ce défaut, puisque le scénario est **vert**.

**Le mécanisme, et ce qu'il promet.** `e2e/api/preuves-refus.spec.ts` §7.3 fige les preuves de refus
dont le sujet n'existe pas encore : « chacune deviendra ROUGE le jour où la table ou la fonction
naîtra, et désignera alors la preuve à écrire ». Trois l'ont tenu — n° 6 à la livraison de
`mail_inbound_accounts` par `CRM-052`, n° 7 à celle de `mail_outbound_identities` par `CRM-053`,
n° 9 à celle de `mail_attachments` par `CRM-054`. Toutes trois ont été RETOURNÉES en refus mesurés.

**La douzième ne l'a pas tenu.** Le scénario s'intitule toujours « `queue_outbound_email` n'existe
pas, et c'est asséré ». Or `CRM-058` l'a livrée : `supabase/migrations/0030_envoi_sortant.sql` la
crée avec **sept paramètres**, dont trois sans valeur par défaut. Le scénario, lui, appelle
`POST /rest/v1/rpc/queue_outbound_email` avec `data: {}` et attend `404` / `PGRST202`.

**Pourquoi il reste vert alors que la fonction existe.** `PGRST202` de PostgREST ne signifie pas
« fonction absente » mais « aucune fonction de ce nom ne correspond à CES paramètres ». Un appel
sans argument ne peut correspondre à aucune surcharge d'une fonction qui en exige trois. **Le
scénario mesure une signature qui ne correspond pas, et l'interprète comme une absence.** Il serait
resté vert quoi qu'il arrive — avant comme après la naissance de la fonction.

**Ce que le défaut a produit.** Deux unités affirment encore, sur la foi de cette assertion, que la
preuve n° 12 est « hors d'atteinte » et que son objet « n'existe pas » : `CRM-014` et `CRM-053`.
C'est faux depuis `CRM-058`.

**Ce qui atténue, sans excuser.** Le refus réel EST prouvé ailleurs : `e2e/api/envoi.spec.ts` mesure
`forbidden` et `identity_not_available` avec les jetons réels. La règle est donc tenue par le
produit ; c'est le registre des douze preuves qui ment sur son propre état.

**CORRIGÉ le 2026-08-18, ET L'ARBITRAGE A CHANGÉ EN COURS DE ROUTE — il faut le dire.** J'avais
d'abord décidé de ne PAS réécrire l'assertion, au motif que remplacer une fausse preuve par une
preuve non exécutée ne vaudrait pas mieux. Le responsable a demandé de poursuivre sans la pile ;
l'arbitrage bascule alors, et pour une raison mesurable : **une assertion que l'on SAIT fausse et
que l'on laisse en place ment à chaque exécution**, tandis qu'une assertion correcte non encore
exécutée dit la vérité dès qu'on la lance. Le risque change de nature, il ne s'aggrave pas.

La douzième preuve est donc **retournée** — neuvième occurrence du mécanisme de la décision 51.
Elle mesure ce que le §7 lui demandait depuis le début : un membre qui emprunte l'identité sortante
de **service** du workspace est refusé en `403` / `identity_not_available`. **L'appel emploie la
signature RÉELLE**, ce qui est tout le point : avec les bons paramètres, un `PGRST202` ne pourrait
plus signifier qu'une chose — la fonction a disparu — et l'assertion rougirait.

Le second site est corrigé de même : `refus-par-defaut.spec.ts` appelle désormais `resolve_access`
avec ses trois arguments réels, si bien qu'un `PGRST202` ne peut plus vouloir dire qu'une chose,
PostgREST ne route pas vers `app`.

**UN DÉFAUT DE MA PROPRE CORRECTION, TROUVÉ PAR RELECTURE ET CORRIGÉ le même jour.** La première
version du scénario visait la card `…c4`. Or `queue_outbound_email` éprouve ses refus **dans un
ordre** : `not_authenticated`, puis **`forbidden` si l'appelant ne peut pas ÉCRIRE la card**, et
seulement ensuite `identity_not_available` (`0030_envoi_sortant.sql`, lignes 196 à 221). Rien ne
garantissait que `bizdev` puisse écrire `…c4` : le scénario aurait alors levé `forbidden` et
**prouvé un tout autre refus que celui qu'il annonce** — précisément le défaut que cette entrée
dénonce. La card est désormais `…c1`, celle qu'emploie `e2e/api/envoi.spec.ts` où `bizdev` obtient
bien `identity_not_available` : le chemin est éprouvé.

**CE QUI EST VÉRIFIÉ, ET CE QUI NE L'EST PAS.** `npm run typecheck` est **vert** ; le fichier se
liste et conserve ses **40** scénarios, donc le compteur du harnais reste juste ; et les erreurs
attendues ont été **confrontées à la migration** plutôt que recopiées d'un souvenir — `42501`, que
PostgREST traduit en `403`, et le message `identity_not_available`. **Les scénarios n'ont PAS été
exécutés** — le poste Docker est tombé. `CRM-014` et `CRM-053` restent `[~]`, et la première
exécution après le retour de la pile doit les confirmer ou les corriger.

**SECONDE OCCURRENCE, trouvée par l'audit qu'impose ce constat.** Toutes les assertions d'absence du
dépôt ont été relues. Sur trois qui reposent sur un code PostgREST :

- `e2e/api/preuves-refus.spec.ts:510` est **saine** : elle fait un `GET` sur la table et lit
  `PGRST205`, « table absente du cache de schéma ». Un `GET` de table trouve la table ou ne la
  trouve pas ; rien ne s'interpose.
- `e2e/api/preuves-refus.spec.ts:604` est celle décrite ci-dessus.
- `e2e/api/refus-par-defaut.spec.ts:46` porte **la même faiblesse structurelle**. Elle affirme que
  le schéma `app` n'est pas exposé, en appelant `rpc/resolve_access` avec `data: {}`. Or
  `app.resolve_access(text, text, text)` exige **trois** paramètres : l'appel rendrait `PGRST202`
  même si la fonction était exposée. **Ce qu'elle affirme est vrai** — PostgREST n'expose pas `app`
  — **mais elle ne le mesure pas** : elle ne distingue pas « schéma non exposé » de « signature non
  correspondante ». *Reste dû* : l'appeler avec sa signature réelle, pour qu'une exposition
  accidentelle la fasse rougir.

**QUATRE SITES DE PLUS, DE MÊME FORME, ET LA MESURE DE LEUR GRAVITÉ.** Le motif
« `POST /rpc/<fonction>` avec `data: {}`, puis assertion sur un ensemble contenant `404` » se
retrouve à `e2e/api/envoi.spec.ts:158`, `e2e/api/comptes-entrants.spec.ts:168` et `:193`,
`e2e/api/identites-sortantes.spec.ts:144` et `e2e/api/classement.spec.ts:177`. Toutes ces fonctions
prennent des paramètres : l'appel à vide rend `PGRST202` pour **tout** appelant, autorisé ou non.
Ces assertions ne distinguent donc pas « fermée au client » de « signature non correspondante ».

**Elles ne sont pourtant PAS les preuves porteuses, et c'est vérifié.** La règle réelle est un
privilège, et il est prouvé dans le catalogue : `supabase/tests/` compte **50 assertions
`has_function_privilege`** réparties sur **22 fichiers**, dont
`not has_function_privilege('authenticated', 'public.reserver_envois(integer)', 'execute')` et son
équivalent pour `marquer_envoi_reussi`. `classer_message`, `upsert_mail_inbound_account` et
`upsert_mail_outbound_identity` sont couvertes de même. **Les règles sont donc tenues et prouvées ;
ce sont les doublures d'API qui sont creuses.** La distinction est faite ici pour qu'une lecture
rapide ne conclue pas à un trou d'autorisation là où il n'y en a pas.

*Reste dû, sans urgence de sécurité :* appeler ces RPC avec leur signature réelle, pour que
l'assertion puisse échouer pour la raison qu'elle nomme.

**L'AUDIT A ÉTÉ ÉTENDU AUX ASSERTIONS D'ABSENCE DE L'INTERFACE, ET IL N'Y A RIEN TROUVÉ.** Une
assertion `toHaveCount(0)` sur un `data-testid` qu'aucun composant n'émet serait verte par
construction — même famille. Les **50** assertions d'absence des suites d'interface ont donc été
confrontées aux `testid` réellement rendus par `webapp/src`. Quinze ne s'y retrouvaient pas ; toutes
s'expliquent : la plupart sont construites dynamiquement (`entete-${champ}`, `champ-${cle}`,
`carte-sommeil-${jour}`) ou passées par une prop (`marqueur`, `testId`) que le premier relevé ne
voyait pas.

Un seul cas restait : `formulaire-lecture-seule`, cité **uniquement** par deux assertions d'absence,
une unitaire et une E2E. **Il est légitime, et vérifié par l'historique** : `git log -S` montre que
ce `testid` existait bien dans `FormulaireCard.tsx` et que `CRM-037` l'a retiré en rendant le
formulaire saisissable (décision 334, INC-088). L'assertion est le **retournement** de l'ancien
contrôle, conservé plutôt que supprimé, et le scénario ne s'y limite pas : il compte ensuite les
`input`, `textarea` et `select` réellement rendus et vérifie qu'ils sont saisissables. La substance
est portée par les assertions POSITIVES qui suivent — ce qui est exactement le remède prescrit
ci-dessus.

**Un négatif mesuré au passage.** Les **132** assertions pgTAP `has_*`/`hasnt_*` interrogent le
catalogue directement et ne souffrent pas de ce défaut : leur succès dépend de la présence de
l'objet et de rien d'autre.

**Leçon de méthode.** Une assertion qui fige une absence doit être écrite de façon à ne pouvoir
réussir QUE si l'objet est absent. Ici, le choix d'appeler la fonction sans argument rendait le
succès insensible à ce qu'elle prétendait mesurer. Une preuve qui ne peut pas échouer n'est pas une
preuve.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée le 2026-08-18 (`7fa90a68`, `51dbd01a`) et soldée par la **décision 443** (`2d87b126`). Le reste dû — appeler les RPC avec leur signature réelle — est sans urgence de sécurité, ses refus étant tenus en base.

### INC-145 — Un harnais rendait « aucune anomalie » en sautant quatre contrôles

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** vert obtenu par omission ; la sonde de disponibilité se trompait de sujet.
**Relevé le :** 2026-08-18, en rejouant `scripts/verify-scripts.sh` pour la preuve de démarrage à
froid due par `CRM-001`.

**Ce qui est mesuré.** `scripts/verify-scripts.sh` annonçait « 95 vérifications, aucune anomalie »
et, une ligne plus haut, « 4 vérification(s) non exécutée(s), faute de démon Docker ». Le démon
répondait pourtant : `docker compose` fonctionnait, la pile tournait, les suites pgTAP passaient. La
sonde était `docker info`, qui sortait en **1** parce que les greffons CLI de Docker Desktop
segfaultent sur ce poste — `docker-agent`, `docker-ai`, `docker-buildx`, `docker-debug`. Les points
d'entrée classiques (`info`, `ps`, `version`) rendent en outre un **500** sur la socket, quelle que
soit la version d'API forcée ; mesuré à l'intérieur comme à l'extérieur du bac à sable.

**Pourquoi c'est grave.** Le bilan disait « aucune anomalie » alors que neuf contrôles ne
s'exécutaient pas. Sonde corrigée, ces contrôles remontent à **104 vérifications** et font
apparaître **quatre échecs réels**. Un harnais qui saute ses contrôles les plus coûteux et conclut
au vert est pire qu'un harnais absent : il donne une preuve là où il n'y a qu'un silence.

**Corrigé.** La sonde interroge désormais ce que les contrôles emploient réellement
(`docker compose`) et non le démon en général ; elle affirme moins, et le vérifie. La ligne de
bilan des non-exécutés dit maintenant qu'un contrôle qui ne s'exécute pas ne prouve rien.

**UN DÉFAUT RÉSIDUEL SUBSISTAIT POURTANT, et il a fallu relire pour le voir.** La sonde était
réparée et l'avertissement ajouté, mais la ligne de verdict disait toujours « **aucune anomalie** »
et le script sortait en **0** — alors que quatre contrôles n'avaient pas tourné. Un appelant qui ne
lit que le code de sortie y voyait une réussite pleine. C'est exactement ce que `CLAUDE.md` §25
interdit : « Ne pas annoncer une réussite lorsque certains contrôles n'ont pas pu être exécutés. »

**Trois issues sont désormais distinguées**, et la correction est **VÉRIFIÉE PAR EXÉCUTION** :

| Code | Sens | Mesuré le 2026-08-18 |
|---|---|---|
| `0` | tout a tourné, rien à signaler | — |
| `2` | rien n'a échoué, mais des contrôles **n'ont pas tourné** | **obtenu** : « 95 vérifications, aucune anomalie, mais 4 NON EXÉCUTÉE(S). Ce n'est pas un succès : le résultat est INCOMPLET. » |
| `1` | au moins un contrôle a échoué | — |

Le `2` est **délibérément distinct du `1`** : « incomplet » n'est pas « en échec », et les confondre
rendrait le harnais rouge sur un poste sain qui n'a simplement pas Docker. Mais il n'est pas `0` non
plus, puisqu'un vert obtenu par omission est précisément ce que cette entrée dénonce. Aucun script
du dépôt n'appelle `verify-scripts.sh` : le changement de code de sortie ne casse aucun appelant.

**Un second défaut trouvé au même endroit, et corrigé.** Le contrôle de lecture des ports lit
`docker ps`. Quand celle-ci est muette, `pipefail` propage l'échec et le contrôle sortait en 1,
c'est-à-dire qu'il **accusait la garde des ports d'un défaut qu'elle n'a pas**. Les trois issues
sont désormais distinguées : port absent des écoutes (échec), aucun port publié (non exécuté),
lecture impossible (non exécuté, et nommé pour ce qu'il est).

**Un compteur périmé au même endroit, et révisé.** Le contrôle des marqueurs `@migration-role`
exigeait un fichier unique, `0018_pg_cron.sql`. `CRM-057` a livré
`0029_pieces_jointes_telechargeables.sql`, qui pose la politique de Storage : le schéma `storage`
appartient à `supabase_admin`. La liste reste **close et nommée**, à deux entrées.

**Ce qui reste dû, et qui n'est PAS du produit.** Trois contrôles de reconstruction d'image restent
rouges sur ce poste : `webapp/Dockerfile` emploie `RUN --mount=type=secret`, donc BuildKit, donc le
greffon `docker-buildx` — celui qui segfaute. Aucun repli n'est possible, le constructeur historique
ne connaissant pas les secrets de build. **Ces trois contrôles restent ROUGES et ne sont pas
convertis en non-exécutés** : les convertir reproduirait exactement le défaut décrit ici.

**Le défaut est LOCALISÉ, et c'est mesuré et non supposé.** Les cinquante et un harnais ont été
passés au crible le 2026-08-18 : `verify-scripts.sh` est le **seul** à porter un mécanisme de saut
(`skip`) et la **seule** sonde `docker info` du dépôt. Deux autres occurrences d'un `|| true` suivi
d'un `ok` ont été inspectées une à une et sont légitimes — dans `verify-move-card-to-channel.sh`
il porte sur la RESTAURATION à l'intérieur de la branche d'échec, la condition mesurée étant le
véritable `UPDATE` ; dans `verify-harness.sh` une suite est lancée exprès sans regarder son verdict,
pour mesurer ensuite l'ABSENCE d'un effet de bord. `verify-mail-sync.sh`, seul à ne pas employer la
formule « aucune anomalie », rend bien un verdict chiffré. **Aucun autre harnais ne dissimule de
contrôle.** Un négatif mesuré vaut d'être écrit : il dit jusqu'où porte la correction.

**Aggravation constatée le même jour.** En cours de session, `docker compose` s'est mis à segfauter
à son tour, le montage `/mnt/wsl/docker-desktop/cli-tools/.../cli-plugins` s'est vidé, la socket a
cessé de répondre au `_ping`, et Kong comme la webapp sont devenus injoignables : **Docker Desktop
s'est arrêté côté Windows**.

**CAUSE RACINE ÉTABLIE, et elle n'est pas dans le dépôt.** Le journal du backend
(`com.docker.backend.exe.log`) répète `connect tcp 192.168.65.7:2376: no route to host` : le backend
n'atteint plus la machine virtuelle du moteur. La distro `docker-desktop` est pourtant **RUNNING**
d'après `wsl -l --running`, mais toute exécution dedans échoue en `Wsl/Service/0x8007274c`, c'est-à-dire
un **délai de connexion dépassé** : la distro tourne et ne répond plus. Le montage
`/mnt/wsl/docker-desktop/cli-tools/.../cli-plugins` reste vide, ce qui explique les segfaults des
greffons CLI — ils pointent vers des binaires absents.

**Ce qui a été tenté, et pourquoi cela n'a pas suffi.** Relance de `Docker Desktop.exe` : le journal
répond `backend already running, signaling show-dashboard` — l'application se croit saine et se
contente d'ouvrir son tableau de bord. Terminaison de la distro `docker-desktop` par
`wsl --terminate`, puis arrêt forcé de `Docker Desktop.exe` et relance à froid : la distro redémarre
et retombe dans le même silence.

**DIAGNOSTIC AFFINÉ, une fois l'interop Windows revenue.** Les premiers symptômes — `no route to
host`, `Wsl/Service/0x8007274c`, `accept4 failed 110` — laissaient croire à une rupture de la
communication vsock. Ils n'en étaient qu'un effet. Une fois `wsl.exe` de nouveau utilisable, une
inspection **à l'intérieur** de la distro `docker-desktop` montre la vraie cause :

- elle **démarre**, mais ne porte que `init` et `vpnkit-bridge` — **ni `dockerd`, ni `containerd`**,
  et ces binaires ne sont même pas dans le `PATH` ;
- `/run/guest-services/` est **vide**, `/containers` **n'existe pas**, et
  `/mnt/wsl/docker-desktop/cli-tools/.../cli-plugins` reste **vide** — ce qui explique enfin les
  segfauts des greffons CLI : ils pointent vers des binaires absents ;
- `/var/run/docker.sock` n'existe pas **à l'intérieur** de la distro.

**La distro tourne sans être provisionnée** : son image de service n'est pas attachée. Le backend
Windows, lui, est bien relancé — il interroge le moteur toutes les secondes et reçoit une connexion
fermée, indéfiniment.

**Ce qui reste, et qui demande la main de l'exploitant.** Le remède est `wsl --shutdown`, qui
redémarre **toutes** les distros — y compris celle où l'agent s'exécute — et laisse Docker Desktop
re-provisionner la sienne au démarrage suivant. Il n'a donc **pas** été exécuté : une commande qui
détruit son propre contexte d'exécution n'est pas une réparation autonome. À défaut, un redémarrage
de Windows.

**LES DONNÉES SONT INTACTES, ET C'EST MESURÉ.** Sur le disque Windows, dans le dossier WSL de
Docker Desktop :

- `disk/docker_data.vhdx` pèse **≈ 120 Go** — c'est le disque des **volumes, images et bases**. Il
  est là, entier. La base de développement, son seed et les secrets de Vault n'ont rien perdu.
- `main/ext4.vhdx` ne pèse que **96 Mo** — c'est le système de fichiers de la distro de **service**,
  celle qui doit porter `dockerd`. Sa taille confirme l'observation faite depuis l'intérieur : elle
  est **vide de son moteur**, non corrompue par les données.

La panne est donc **entièrement du côté de la distro de service**, et le disque de données n'y est
pour rien. C'est ce qui rend la réparation à la fois simple et dangereuse à mal choisir.

**AVERTISSEMENT, et il n'est pas théorique.** L'option « Reset to factory defaults » / « Clean /
Purge data » de Docker Desktop **DÉTRUIRAIT LES VOLUMES**, donc la base de développement, son seed
et les secrets chiffrés de Vault. Elle ne doit **pas** être employée pour cette panne : le problème
est le provisionnement de la distro de service, pas les données. `wsl --shutdown` suffit et ne
touche à aucun volume.

**AUCUNE VOIE DE CONTOURNEMENT N'EXISTE SUR CE POSTE, ET C'EST ÉTABLI PLUTÔT QUE SUPPOSÉ.** Avant
de conclure à un blocage, les solutions de repli ont été mesurées une à une :

- **Aucun autre moteur de conteneur** n'est installé dans la distro de travail : ni `podman`, ni
  `nerdctl`, ni `containerd`, ni `dockerd` natif, ni `lima`, ni `colima`.
- **Installer un moteur natif est impossible** : `sudo` exige un mot de passe, que l'agent ne
  sollicite pas.
- **Le mode rootless est impossible aussi** : `newuidmap`, `newgidmap`, `slirp4netns` et
  `fuse-overlayfs` sont **absents**, et les installer demande root. `/etc/subuid` et `/etc/subgid`
  portent pourtant les plages nécessaires — c'est l'outillage qui manque, pas la configuration.
- **Reconstruire la pile ailleurs n'aurait rien prouvé** : les preuves portent sur la pile réelle du
  projet, ses migrations, ses politiques et son seed.

**L'OUTIL OFFICIEL DE DOCKER DESKTOP A ÉTÉ ESSAYÉ AUSSI, ET IL SE BLOQUE.** Une fois l'interop
revenue, `C:\Program Files\Docker\Docker\DockerCli.exe` répond et offre trois gestes utiles :

- `-SwitchLinuxEngine` rend **code 0** — et rien ne se passe : ni greffons remontés, ni socket, ni
  `dockerd` dans la distro.
- `-Shutdown` **ne rend jamais la main** : essayé jusqu'à **280 secondes**, les processus
  `com.docker.backend.exe` restent vivants. Il attend l'arrêt d'un moteur qui n'a jamais démarré.
- Relancer l'application après cela ramène le journal à `backend already running, signaling
  show-dashboard` : elle se croit saine et se contente d'ouvrir son tableau de bord.

Docker Desktop est donc **coincé sur lui-même** : il ne peut ni démarrer son moteur, ni s'arrêter
proprement pour réessayer. Les processus coincés ont été arrêtés pour laisser un démarrage propre
après le redémarrage de WSL.

Le blocage est donc **total et mesuré**, et il ne reste qu'un geste humain.

**Ce qui a été tenté après le retour de l'interop, sans succès.** Arrêt forcé de `Docker
Desktop.exe`, `wsl --terminate docker-desktop`, relance à froid — et cette fois le journal montre un
**vrai** redémarrage du backend (« launching com.docker.backend.exe ») et non plus le
« backend already running » des tentatives précédentes. Le moteur n'est pas revenu pour autant. Tant que le poste n'est pas rétabli,
**aucune vérification de cette session ne peut être rejouée**, et rien ne doit être déclaré vérifié
sur cette base.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La sonde est corrigée (`2b4b40ba`, « un verdict ne peut pas annoncer un succès incomplet ») et le défaut est localisé (un seul harnais, `verify-scripts.sh`). La CAUSE RACINE de la panne d'environnement était le poste Docker Desktop/WSL, hors dépôt ; le poste est aujourd'hui Linux natif, et la pile y tourne.

### INC-144 — Les migrations 17 et 20 ne se rejouent plus sur une base peuplée — CLOSE le 2026-08-17

**CLOSE le 2026-08-17.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** dépendance d'ordre ; le rejeu d'une migration ancienne casse une contrainte élargie depuis.
**Relevé le :** 2026-08-17, en exécutant `scripts/verify-move-card-to-channel.sh`.

**Reproduit à la main, sur une base saine et seedée** :

```
psql -f supabase/migrations/0017_move_card_to_channel.sql
ERROR:  check constraint "card_events_type_check" of relation "card_events"
        is violated by some row
```

Idem pour `0020_change_channel_workflow.sql`. Les deux réinstallent `card_events_type_check` avec le
vocabulaire de leur époque ; or la table contient désormais des événements `mail_received`,
`mail_sent`, `snoozed` et `woken`, livrés par `CRM-055`, `CRM-058` et `CRM-081`. La contrainte
étroite est alors refusée par les lignes existantes.

**Pourquoi le `migrations-runner` ne le voit pas.** Il rejoue le répertoire dans l'ordre : sur une
base **vide** — après `resetMe.sh` — la contrainte étroite passe, puis les migrations suivantes
l'élargissent. Le défaut n'apparaît que sur une base **peuplée**, c'est-à-dire exactement le cas d'un
redémarrage de pile en cours de vie. **C'est la même famille que la décision 325**, qui avait déjà
réparé ce mécanisme pour `mail_received` en conditionnant la convergence — la garde posée alors ne
couvre pas les types arrivés depuis.

**Ce que la remise en état a révélé au passage.** Le vocabulaire compte **quatorze** types, et non
douze : `snoozed` et `woken` s'ajoutent aux douze connus. Plusieurs contrôles et migrations
raisonnent encore sur une liste plus courte.

**CORRIGÉ le 2026-08-17, et le défaut portait plus loin que son titre.** Cinq migrations
réinstallaient la contrainte, et non deux : **16, 17, 20, 25 et 30**. Chacune reçoit une seconde
garde qui interroge les LIGNES et non plus seulement la contrainte — elle ne pose sa liste que si
aucune ligne n'emploie un type qui en est absent. Sur base neuve, rien ne change. Sur base peuplée,
les migrations anciennes s'abstiennent et la dernière qui étend le vocabulaire, aujourd'hui la 44,
en devient seule responsable. Voir `docs/JOURNAL.md` décision 431.

**Preuve.** Contrainte déposée sur une base portant `snoozed` et `mail_received` : les cinq
migrations se rejouent sans erreur, le répertoire entier sort en code 0, la contrainte finale porte
de nouveau les quatorze types. Sur base neuve après `resetMe.sh` : quatorze types, 2191 assertions
pgTAP vertes. `verify-move-card-to-channel.sh` — l'accusateur — passe à **49 contrôles, aucune
anomalie**, avec deux contrôles ajoutés dont un qui exige que le vocabulaire restauré soit COMPLET.

### INC-143 — Quatre unités restent `[~]` au nom d'INC-021, close depuis une semaine

**CLOSE le 2026-08-18** — les quatre unités (`CRM-042`, `CRM-045`, `CRM-046`, `CRM-047`) sont `[x]` et leurs écarts annotés « INC-021 est close depuis le 2026-08-07 » (`docs/BACKLOG.md`).

**Nature :** blocage cité longtemps après la disparition de sa cause ; il fausse le décompte du backlog.
**Relevé le :** 2026-08-14, en passant les unités `[~]` en revue une par une.

**Ce qui est mesuré.** `CRM-042`, `CRM-045`, `CRM-046` et `CRM-047` portent chacune un écart ouvert
rédigé ainsi : « **INC-021 conditionne le passage en `[x]`** ». `CRM-047` précise même
« dix-huitième unité consécutive ». Or INC-021 — « aucune unité ne portait l'écran de connexion » —
figure dans le tableau des entrées **CLOSES** de ce registre, fermée le **2026-08-07** par `CRM-009`,
décision 253. Le motif du blocage a donc disparu il y a une semaine, et quatre unités le citent
encore.

**Ce que cela ne veut PAS dire.** Fermer INC-021 ne livre aucune preuve : ces quatre unités
attendaient un parcours E2E **authentifié**, impossible tant qu'aucun écran de connexion n'existait.
La session existe désormais — `e2e/ui/manuel.spec.ts`, `commentaires-gestes.spec.ts` et les suites du
sommeil s'y connectent réellement —, mais chaque unité doit **écrire et exécuter** son propre
parcours avant de passer `[x]`. Le blocage est levé ; le travail, lui, reste dû.

**C'est le même mode de défaillance qu'INC-088**, relevé le 2026-08-11 : la fiche d'une affaire
restait en lecture seule « au nom d'INC-021 », close depuis `CRM-009`. Deux constats indépendants,
une seule cause : **une entrée close n'a pas été répercutée dans les unités qui la citaient**. Rien
ne relie mécaniquement la fermeture d'une entrée aux écarts qui s'en réclament, et la revue manuelle
ne l'a pas fait pendant sept jours.

**Ce qui reste dû.** Pour chacune des quatre unités : écrire le parcours authentifié que sa
Definition of Done réclame, l'exécuter, produire et observer ses captures, puis clore. Et
plus généralement : à la fermeture d'une entrée du registre, chercher les écarts qui la nomment.

### INC-142 — Les preuves d'interface laissent des résidus, et toute assertion à compteur devient rouge

**CLOSE le 2026-11-28** — l'instrument `scripts/mesurer-residus.sh` est livré (INC-142 b) et l'audit de la campagne est joué (INC-142 c, re-close le 2026-11-28, `move-card.spec.ts` rouge avant, vert après) ; limite conservée : les suites `manuel` et `ui` autres que checklists et board n'ont pas été mesurées, l'instrument se rejoue quand une assertion à compteur redevient rouge sans cause.

**Nature :** défaut de nettoyage des preuves ; il rend rouges des assertions étrangères à l'unité fautive.
**Relevé le :** 2026-08-14, en cherchant la cause des huit échecs de `verify-colonnes-protegees.sh`.

**Ce qui est mesuré, et qui dédouane le seed.** `public.tracks` portait **7** lignes dont **3**
archivées, là où les suites attendent 5 et 1. Réparti par origine :

| Origine | Lignes | Archivées |
|---|---|---|
| Seed (`id like '5eed%'`) | **5** | **1** |
| Résidus | **2** | **2** |

Les deux résidus s'appelaient `E2E Arbo Souris Renommé` et `E2E Arbo Clavier Renommé`, créés le
2026-08-13 par `e2e/ui/administration-arborescence.spec.ts` — la preuve d'écran de `CRM-075`. Le seed
n'a donc jamais dérivé : ce sont les compteurs qui mesuraient « seed + résidus ».

**Pourquoi le scénario ne nettoie pas, et ce n'est pas une négligence.** `tracks` et `channels`
n'exposent **aucun `DELETE`**, par décision de `CRM-020` et `CRM-021` : archiver masque et reste
réversible. Le scénario archive donc — le seul geste que le produit offre — et la ligne archivée
**compte toujours**. Il y a là un conflit structurel entre « aucune suppression » et « le seed est
rendu intact » que ni l'une ni l'autre unité n'avait vu.

**Ce que cela coûte.** Après la suppression manuelle des deux résidus, `0004_tracks.test.sql`
redevient verte. Six autres suites restent rouges pour la même raison — cards, valeurs de champs,
commentaires, copies de workflow —, chacune comptant des lignes qu'une preuve a laissées. **Une
assertion à compteur ne mesure plus l'unité qu'elle nomme dès qu'une autre preuve écrit sans purger.**

**CONFIRMÉ ET PRÉCISÉ LE 2026-08-14, APRÈS REMISE À ZÉRO.** Les résidus retirés — deux tracks, deux
channels, une pierre tombale, un envoi du jour, un commentaire au suppresseur perdu — et
`snoozed_until` refermée, la suite complète est passée au VERT : **42 fichiers, 2191 assertions,
aucune anomalie**. Puis **une seule exécution de `verify-colonnes-protegees.sh` a suffi à rendre
trois suites rouges de nouveau.** Le harnais resalit la base qu'il mesure.

**Ce que la seconde salissure n'est PAS.** Mesuré : les trois cards sondées sont à leur étape
seedée — `c1` Relance, `c4` Négociation, `c5` Prospection. Le défaut ne vient donc pas d'un
déplacement non restauré. Les assertions 47 et 48 de `0013_move_card.test.sql` échouent en recevant
`transition_not_allowed` là où elles attendent le refus d'un motif blanc : ce n'est pas le motif qui
est mal jugé, c'est la **transition elle-même** qui n'est plus autorisée. Piste à suivre : le
workflow du channel a changé — `change_channel_workflow` est exercée par les preuves —, ou une arête
du graphe a été retirée puis non rétablie.

**Ce qui reste dû.** Chaque scénario qui crée une ligne inaccessible au `DELETE` client doit purger
avec la **clé de service** dans son `finally`, comme `commentaires-gestes.spec.ts` le fait déjà pour
les commentaires : c'est le seul chemin qui le peut, et il existe. À défaut, les compteurs devront
tous filtrer sur `id like '5eed%'` — ce qui les rendrait aveugles aux résidus au lieu de les dénoncer.
La première voie est la bonne ; la seconde renoncerait à ce que ces compteurs servent.

**Instrument livré le 2026-11-25 — INC-142 b, session `p2enjoy-crm-dd`.** Ce qui restait dû — « généraliser la purge », sans moyen de dire quelles suites laissent quoi — a maintenant son instrument : `scripts/mesurer-residus.sh` (`relever`, `comparer`,
`autour -- <commande>`), prouvé par `scripts/verify-residus.sh` (8 contrôles) ; `docs/SPEC-test-harness.md` §3.11. **Mesuré** : la preuve d'interface que la fiche citait, `administration-arborescence.spec.ts`, ne laisse plus aucune ligne. **Reste** : jouer l'instrument
autour de la **campagne complète** (`scripts/mesurer-residus.sh autour -- <la campagne>`), qui nomme chaque table et chaque ligne laissée ; chaque suite nommée se corrige alors par la purge de la clé de service. **Statut : instrument livré, audit à jouer à la campagne de la session de livraison.**

**Audit joué le 2026-11-26 — INC-142 c, session `p2enjoy-crm-dd`**, suite par suite, sous verrous séparés (`mesurer-residus.sh autour`), à partir du rapport de la campagne de livraison (une ligne `card_checklist_items`, une `mail_folder_map` ajoutées ; quatre `mail_folder_map` retirées, aucune suite nommée). **Mesuré** : `e2e/api/move-card.spec.ts` AJOUTE une ligne `card_checklist_items` — « Proposition envoyée » sur la card seedée `…0c3` : entrer dans une étape ajoute à l'affaire les points de cette étape, et `remettre` restaure l'étape, la position et `entered_step_at`, pas ces points ; les scénarios qui déplacent `…0c3` la laissent donc porter un point de plus. **Aucun résidu** : `e2e/api/board.spec.ts`, `cards.spec.ts`, `armement-sequences.spec.ts`, `checklists.spec.ts` (API), `e2e/ui/board.spec.ts`, et les trois specs d'interface de checklists. **`e2e/mail/dossiers.spec.ts` et `roundcube-dossiers.spec.ts`** RETIRENT les lignes de `mail_folder_map` (5 mesurées) : elles purgent `actual_path like CRM*` en bloc parce qu'elles suppriment l'arborescence `CRM` de la boîte IMAP — la table est le reflet de cette arborescence, reconstruit au relevé suivant ; ce n'est pas un résidu, et aucun contrat du seed ne porte ces lignes (`docs/SPEC-seed.md` ne cite pas `mail_folder_map`). Consigné, non modifié. **La ligne `mail_folder_map` AJOUTÉE du rapport de livraison** : non attribuée à une suite — le relevé suivant la recrée ; elle n'est ni un résidu mesuré ici ni une dégradation. **Correction** : `remettre` de `move-card.spec.ts` retire, par la clé de service, les points d'étape que les déplacements de la spec ont ajoutés à la card (créés depuis le début de la spec). **Preuve** : rouge avant (la mesure ci-dessus), `autour` sur la spec — « Aucun résidu » — après, base remise d'abord à l'état d'avant. **RÉVISÉ le 2026-11-28 — la preuve du 2026-11-26 était FAUSSE, et l'unité est rouverte.** La correction d'alors retirait les points par `DELETE /rest/v1/card_checklist_items` sous la clé de service ; or le trigger `card_checklist_items_refuse_delete` (`0125`) lève `step_item_locked` pour tout `DELETE` direct d'un point d'étape (`pg_trigger_depth() <= 1`), **la clé de service comprise** — PostgREST rend `400`. **Pourquoi la preuve n'a rien vu** : j'avais « remis la base à l'état d'avant » par un `delete` en `psql` dont la sortie était tronquée (`tail`) ; il était refusé par le même trigger. Le point restait donc en base, le déplacement de la spec n'en créait plus, et le `DELETE` de la remise ne trouvait **aucune ligne** (204) : « aucun résidu » était vrai de la base et faux du correctif. **Constaté par la session de livraison** (`e2e/api/move-card.spec.ts:257` rouge, `400` à la remise, le résidu revenu dans la mesure de la campagne). **Ce qui aurait dû me retenir** : une preuve qui dépend d'un état de départ (« la base est d'abord remise à zéro ») le **constate** avant de conclure — le compte des lignes avant et après la remise — au lieu de le supposer. **Correction** : la remise supprime les points que la spec a fait naître par `psql` sous `session_replication_role = replica` dans une transaction (le trigger d'origine ne se déclenche pas ; précédent : `supabase/tests/0189_*.test.sql`), ciblée sur la card et sur les points créés depuis le chargement du fichier ; elle constate que la ligne a disparu. **Preuve** : sur une base où la card n'a pas le point, l'ancienne spec est rouge (`400`), la nouvelle verte ET `mesurer-residus.sh autour` dit « Aucun résidu » — avec le compte des points de la card avant, pendant et après. **RE-CLOSE le 2026-11-28** : sous verrou `dd-142c-rouverte`, base d'abord ramenée à **2 points** (compte constaté, abandon sinon) — l'**ancienne** spec est ROUGE (`Expected 400, Received [200, 204]`, comme chez la session de livraison) et laisse **3 points** ; la base remise à 2 points (constaté), la **nouvelle** : **26 tests verts, « Aucun résidu »**, **2 points** après ; `tsc` sans erreur.
**Limite** : la suite `manuel` n'a pas été mesurée (elle réécrit `docs/manuel/images`) ; les suites `ui` autres que celles de checklists et du board ne l'ont pas été non plus — l'instrument reste à jouer autour d'elles quand une assertion à compteur redevient rouge sans cause.

### INC-123 — l'hôte de vérification ne porte pas le navigateur qu'exige `@playwright/test` 1.62.1

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Porteur : `CRM-008` (harnais de preuves). Mesuré le 2026-08-16, campagne complète.*

Cinq scénarios de `npm run e2e:mail` — `roundcube.spec.ts` (4) et `roundcube-dossiers.spec.ts` (1) —
échouent **avant d'exécuter la moindre assertion**, en 2 ms :

```
browserType.launch: Executable doesn't exist at
/opt/pw-browsers/chromium_headless_shell-1234/chrome-headless-shell-linux64/chrome-headless-shell
```

L'hôte fournit `/opt/pw-browsers/chromium_headless_shell-1194`, et la version épinglée en attend
`-1234`. Les scénarios d'interface de `npm run e2e:ui` ne sont pas touchés : ils reçoivent
`PLAYWRIGHT_CHROMIUM_PATH=/opt/pw-browsers/chromium`, tandis que ces cinq-là lancent leur propre
navigateur sans ce chemin.

**Antériorité établie.** Le défaut est indépendant de tout code du dépôt : il porte sur un binaire
absent du système de fichiers, et il se manifeste identiquement avant et après le changement de la
session, qui n'a touché que `webapp/src/app/GuideDemarrage.tsx` et deux fichiers de preuve.
`npm run e2e:mail` rend **36 passés, 6 échoués**, dont ces cinq.

**Rien n'est modifié.** Ni la version épinglée, ni le chemin des navigateurs : changer l'un ou
l'autre pour verdir ici toucherait le contrat de preuve de tout le dépôt sur la foi d'un seul hôte.

**PRÉCISION MESURÉE le 2026-08-15 par l'autre session `CRM-079`, et elle réduit l'entrée à un
défaut de commande, non d'hôte.** Ces cinq scénarios passent lorsque `npm run e2e:mail` est lancé
dans un shell portant `PLAYWRIGHT_CHROMIUM_PATH=/opt/pw-browsers/chromium` — la même variable
qu'`e2e:ui` exige déjà : la suite rend alors **41/42**, seul l'`INC-124` restant. Le binaire attendu
est donc bien absent, mais l'hôte porte un navigateur utilisable et la variable suffit à l'y mener.
Ce qui reste dû à `CRM-008` n'est pas un navigateur : c'est que la commande `e2e:mail` porte ce
chemin elle-même, comme `e2e:ui` le fait, plutôt que de dépendre de l'environnement de l'appelant.

**Portée réelle, mesurée le 2026-08-16 en lançant la série des `verify-*.sh` : elle dépasse
largement `e2e:mail`.** Le même échec frappe **tout harnais qui lance un navigateur sans
`PLAYWRIGHT_CHROMIUM_PATH`**. `scripts/verify-administration-arborescence.sh` rend ainsi
`27 contrôles, 3 en échec` — parcours d'interface, coquille, manuel —, et le journal des trois
étapes ne contient **aucune assertion produit** : les treize scénarios meurent tous sur
`browserType.launch`. Les mêmes fichiers passent `72/72` quand ils sont lancés avec
`PLAYWRIGHT_CHROMIUM_PATH=/opt/pw-browsers/chromium`, ce que `npm run e2e:ui` reçoit et que les
harnais ne posent pas eux-mêmes.

**Conséquence à retenir, et c'est la plus importante : un verdict de `verify-*.sh` obtenu sans
cette variable ne dit RIEN du produit.** Il ne doit être lu ni comme une régression, ni comme une
preuve. Toute session qui exécute ces harnais sur cet hôte exporte la variable d'abord.

**CONTRE-ÉPREUVE, ET ELLE FERME LA QUESTION — mesurée le 2026-08-16.** Le même harnais, relancé
avec la variable exportée **et** le port `4173` libre, rend :

```
scripts/verify-administration-arborescence.sh  =>  27 contrôles, aucune anomalie.
```

Les harnais du dépôt sont donc **pleinement exécutables sur cet hôte**, ce qu'aucune session
n'avait encore constaté. Deux conditions, et elles sont toutes les deux extérieures au dépôt :

1. `export PLAYWRIGHT_CHROMIUM_PATH=/opt/pw-browsers/chromium` — sans quoi tout scénario
   d'interface meurt sur `browserType.launch`, avant la moindre assertion ;
2. **aucun `vite preview` résiduel sur le port `4173`** — la configuration pose
   `reuseExistingServer: false`, et un serveur laissé par une exécution précédente fait échouer
   l'étape entière sur `http://127.0.0.1:4173 is already used`, message qui ne dit rien du produit
   non plus. Une série interrompue laisse ce serveur derrière elle : `pkill -f vite` avant de
   relancer.

**Ce qui reste dû à `CRM-008` est donc précisé** : que les harnais posent eux-mêmes le chemin du
navigateur, comme `npm run e2e:ui` le fait, plutôt que de dépendre de l'environnement de
l'appelant.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Le chemin du navigateur fourni est lu par `e2e/playwright.config.ts` (ligne 80, `PLAYWRIGHT_CHROMIUM_PATH`, facultatif) et appliqué aux projets `mail`, `ui` et `manuel` (lignes 136-174) : aucun harnais n'a plus à le poser. L'hôte d'origine (`/opt/pw-browsers`) n'existe plus ; le poste est Linux natif, et `e2e:mail` y tourne (44 scénarios verts à `5bf3ee77`).

### INC-124 — `mail-sync` journalise un `WARNING` légitime que la preuve S3 interdit

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Porteur : `CRM-054` (console opérationnelle de `mail-sync`). Mesuré le 2026-08-16.*

`e2e/mail/mail-sync.spec.ts:210` — « chaque ligne est un JSON borné, sans secret ni avertissement » —
exige que **tout** niveau journalisé soit `DEBUG` ou `INFO`. Le service en produit deux autres :

```
{"level":"WARNING","service":"mail-sync","event":"An error occurred while decoding
 b\"Mailbox 'CRM/Studio web (renomm\\xc3\\xa9 …)' already exists.\" in ASCII 'strict' mode…"}
{"level":"WARNING","service":"mail-sync","event":"folder_rename_refused"}
```

Les deux lignes sont **correctes** : un dossier IMAP déjà présent est refusé, et le service le dit
sans exposer aucun secret — le jeton n'apparaît nulle part, ce que la suite vérifie par ailleurs.
C'est l'assertion qui est trop étroite : elle confond « aucun avertissement » avec « aucun incident
survenu », alors qu'un renommage refusé est un fait d'exploitation que la console DOIT porter.

**Ce qui reste à trancher appartient à `CRM-054`**, et non à cette session : soit la preuve admet
`WARNING` en nommant les événements attendus, soit le service cesse de renommer un dossier déjà
présent. Le comportement est laissé **strictement inchangé** en attendant.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). Les avertissements légitimes d'autres scénarios (renommage de dossier refusé, compte jetable) n'y entrent plus. Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.

### INC-125 — les trois garde-fous globaux de `verify-harness.sh` ont de nouveau dérivé, et INC-101 l'avait déjà dit

**OUVERTE (état établi le 2026-11-28)** — harnais : compteurs de `verify-harness.sh` dérivés (INC-125 et INC-141, décision 995, `docs/BACKLOG.md` `[~]`) ; **reste le rejeu complet de `verify-harness.sh` sur base fraîche, SEUL, sous verrou** (≈ 78 min : la suite entière est son objet, il n'est pas borné — décision d'`INC-368`) ; **demandé à la session de livraison** pour sa campagne, sur une base recréée. Porteuse : session harnais (dd).

**Mesuré le 2026-08-16**, pile debout et seedée, sur un arbre dont le travail de la session est
committé. `scripts/verify-harness.sh` rend **28 contrôles, 3 anomalies**, et les trois sont des
comptes figés que les unités livrées depuis n'ont pas mis à jour :

| Garde-fou | Valeur figée | Valeur réelle mesurée | Écart |
|---|---|---|---|
| `FICHIERS_SQL_ATTENDUS` / `ASSERTIONS_ATTENDUES` | 36 / 2003 | **40 / 2133** | +4 fichiers, +130 assertions |
| `SCENARIOS_API` | 514 | **597** | +83 scénarios |
| `SCENARIOS_UI` | 241 | **286** | +45 scénarios |

**Les trois suites sont VERTES.** Le harnais le dit lui-même — « vert mais N au lieu de M » : il ne
dénonce aucune régression du produit, seulement sa propre péremption.

**Ce n'est PAS imputable à `CRM-079`, et la mesure le montre sans recours au `git stash`.** La
session n'ajoute **aucune** suite pgTAP et **aucun** scénario d'API : les deux premiers écarts lui
sont entièrement étrangers. Elle ajoute **un** scénario d'interface, soit 1 des 45 du troisième :
l'anomalie était déjà là à 285, et le resterait sans ce commit.

**MESURE DE PLUS, LE 2026-08-16, PAR LA SESSION `CRM-037` DU PARCOURS ENCHAÎNÉ.** Campagne complète
sur pile debout et seedée : `test:sql` **41 fichiers, 2161 assertions**, `e2e:api` **652
scénarios**, `e2e:ui` **340 scénarios** — les trois vertes. Les trois garde-fous restent donc figés
à 36 / 2003, 514 et 241, et l'écart s'est **creusé** depuis la mesure ci-dessus, sans qu'aucune
régression soit en cause. Cette session ajoute **2** des 99 scénarios d'interface d'écart :
l'anomalie serait là à 338 sans ce commit. **Rien n'est corrigé** : ces compteurs sont sous
arbitrage ici même, et les relever au passage reviendrait à verdir un garde-fou sans que personne
n'ait décidé qui doit le tenir à jour — ce qui est précisément la question posée.

**INC-101, close le 2026-08-14, portait exactement ce constat** — « les cinq garde-fous globaux de
`verify-harness.sh` étaient périmés ». Le mode de défaillance s'est donc reproduit en deux jours,
ce qui est l'information utile ici : ces compteurs sont révisés par une session qui les remarque,
et non par la Definition of Done des unités qui les font bouger. C'est la même dette de mise en
œuvre que le §1 de `docs/ARBITRAGES.md` décrit, et c'est ce qui distingue cette entrée d'une simple
répétition.

**Comportement laissé inchangé** (`docs/CloudWorker.md` §3.1) : aucun compteur n'est corrigé au
passage. Les remettre à jour sans traiter la cause — la révision qui n'est due à personne —
reviendrait à repousser la même dérive d'une poignée d'unités. Le porteur est `CRM-008`, l'unité du
harnais de tests.

**ARBITRÉE ET MISE EN ŒUVRE le 2026-11-25 (décision 995), session `p2enjoy-crm-dd`.** Les cinq compteurs de `scripts/verify-harness.sh` ne sont plus
des littéraux : les fichiers sont comptés sur le disque, les assertions sont la somme des `select plan(N)` que les suites déclarent
(chaque suite en porte exactement un, sinon le harnais s'arrête), les scénarios sont ce que `playwright test --list` énumère
(section 2 bis). La garde garde son objet — tout ce qui est déclaré s'exécute —, et ne demande plus à personne de réviser un
nombre. **Mesuré** : sur disque 177 fichiers et 5732 assertions déclarées ; `npm run test:sql` rend « 177 fichiers, 5732 assertions,
aucune anomalie » ; les anciens littéraux (123 et 4619) étaient faux de 54 fichiers et 1113 assertions. **Reste** : le rejeu complet du harnais
sur la pile, en fenêtre de la session de livraison.

---

**Complément du 2026-11-30 (décision 1078).** La campagne de livraison a rejoué `verify-harness.sh` en entier : **8 583 s (≈ 2 h 23)**, 32 contrôles, 6 anomalies — sur une base que sa reconstruction précédente avait laissée **seedée à moitié** (`INC-383`) et sous le témoin « RECONSTRUCTION INACHEVÉE » : `npm run test:sql` y est refusé (code 76), les 24 specs `api` et les 24 `ui` qui lisent des données semées après `apply-seed.sh:3481` échouent, et chacune de ces dernières attend jusqu'à 120 s (`e2e/playwright.config.ts`, `retries: 0`) : ≈ 48 min de plus que la passe `ui` d'une base saine (3 815 s) — la durée est une **conséquence**, l'estimation de ≈ 80 min d'un harnais vert tient. **Le défaut propre au harnais** : il continue de jouer ses suites sur une base qu'il constate cassée (« pile démarrée et seed appliqué » ne regarde que les trois profils). Correction (a) **faite et prouvée** le 2026-11-30 (décision 1080) : `docs/SPEC-test-harness.md` §3.26 (a) — `verify-harness.sh` refuse de démarrer, et s'arrête entre deux suites, sous le témoin de reconstruction. Le rejeu de clôture d'`INC-125` : seul, sur base fraîche, sous un verrou ouvert avec `--seed-du-jour` (`INC-278`).

### INC-126 — la proposition de clé est inutilisable pour tout libellé portant « œ »

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Porteur : `CRM-075` (`proposerSlug`). Mesuré le 2026-08-16 par la session `CRM-030`, dans la preuve
d'interface du catalogue de nœuds.*

`proposerSlug` propose un slug depuis un nom : elle décompose en NFD, retire les diacritiques, puis
remplace tout ce qui n'est ni lettre latine ni chiffre par un tiret. **Mesuré** : « Nœud de preuve »
rend `n-ud-de-preuve`.

La cause est écrite au §5.1 de `docs/SPEC-administration-arborescence.md` — « ce qui n'est pas
décomposable n'est pas translittéré » — et la mesure la confirme : `'œ'.normalize('NFD')` rend `'œ'`,
la **ligature** n'étant pas une lettre accentuée. Le comportement est donc conforme à sa
spécification. Ce qui n'y avait pas été vu, c'est sa portée : « œ » n'est pas un caractère exotique
en français — *nœud*, *cœur*, *sœur*, *manœuvre*, *œuvre* —, et le premier objet que l'écran neuf
propose de nommer s'appelle précisément « nœud ».

**La conséquence n'est pas une faute**, et c'est ce qui rend l'entrée utile plutôt qu'urgente : le
champ reste modifiable, la contrainte `key_check` accepte `n-ud-de-preuve`, et la proposition n'a
jamais été qu'une commodité. Ce que le produit livre est une proposition **silencieusement
dégradée** : rien ne signale à l'utilisateur que la clé proposée a perdu une lettre.

**Comportement laissé inchangé** (`docs/CloudWorker.md` §3.1). Le défaut appartient à `CRM-075`, qui
porte `proposerSlug`, et le corriger au passage depuis `CRM-030` toucherait les tracks et les
channels — dont les slugs sont des **adresses partagées** (`/tracks/:slug`), là où la clé d'un nœud
ne l'est pas. La preuve d'interface de `CRM-030` **constate** la valeur mesurée au lieu de choisir
un libellé qui l'éviterait : le jour où la translittération des ligatures sera ajoutée, cette
assertion rougira et désignera l'endroit à mettre à jour.

**Ce que ce n'est pas** : une demande d'arbitrage. Ajouter `œ → oe`, `æ → ae` et `ß → ss` à la
normalisation est un choix que la mesure tranche seule ; il reste à faire, sous son unité porteuse.

**CLOSE le 2026-11-25 — session `p2enjoy-crm-dd`, sur consigne de la session de livraison.** `proposerSlug` translittère désormais `œ`/`Œ` en `oe`, `æ`/`Æ` en `ae` et
`ß` en `ss` AVANT la décomposition NFD (une table `LIGATURES`) ; « Nœud de preuve » propose `noeud-de-preuve`. **Preuve** : le test unitaire `translittère les ligatures œ,
æ et ß` — **rouge avant** (`n-ud-de-preuve`), vert après, 6451 unitaires verts à la racine ; l'assertion de la preuve d'interface de `CRM-030`, qui constatait `n-ud-de-preuve`,
est mise à jour et rougissait comme prévu, 9/9 verts. `docs/SPEC-administration-arborescence.md` §5.1 écrit la table. **Portée** : la même fonction propose les slugs des tracks
et des channels, mais la proposition reste modifiable et le slug d'un objet existant ne change jamais.

### INC-127 — le `README.md` annonce « 40 cas » de `pytest` là où la suite en compte 242

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Porteur : `CRM-008` (documentation des preuves) et `CRM-051` (le sujet de la suite). Mesuré le
2026-08-16 par la session `CRM-030`, en exécutant la campagne de fin de session.*

Le `README.md` écrit deux fois le même compte figé : ligne 399, « pytest, 40 tests du service
mail-sync — aucune pile requise », et dans l'arborescence du dépôt, « tests/ pytest — 40 cas, sans
pile ». **Mesuré** : `.venv/bin/python -m pytest mail-sync/tests` rend **242 passed**, en une
seconde, sans pile — le reste de la phrase est donc exact, seul le nombre a dérivé.

La suite est **verte** : ce n'est pas une régression, c'est un compteur que les unités qui l'ont fait
monter n'ont pas révisé. **C'est exactement le mode de défaillance qu'INC-125 décrit** pour les trois
garde-fous de `scripts/verify-harness.sh`, et qu'INC-101 avait déjà décrit avant elle : un nombre
recopié dans un document est révisé par la session qui le remarque, jamais par la Definition of Done
de l'unité qui le fait bouger. La troisième occurrence en deux jours, sur un troisième support.

**Comportement laissé inchangé, et le chiffre aussi** (`docs/CloudWorker.md` §3.1) : le défaut est
étranger à `CRM-030`, qui n'ajoute ni ne retire aucun cas `pytest`. Le corriger ici réparerait une
mesure sans réparer le mécanisme qui la laisse dériver.

**Ce que ce n'est pas** : une demande d'arbitrage. Le remède est celui qu'INC-125 attend déjà — que
les comptes vivent dans un harnais qui les recalcule, ou qu'une unité les inscrive à sa Definition
of Done. Il se décide une fois, pour les trois supports à la fois.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** `README.md` ne porte plus « 40 » : le compte est DATÉ (ligne 528, « 289 le 2026-11-05 ») et le service `mail-sync` compte 28 fichiers de tests. Le mécanisme de dérive des compteurs de harnais reste suivi avec INC-125.

### INC-128 — `e2e/mail/dossiers.spec.ts` échoue dans sa suite complète et passe seul

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Porteur : `CRM-056` (l'arborescence IMAP). Mesuré le 2026-08-16 par la session `CRM-030`, dans la
campagne de fin de session.*

**Mesuré, deux fois et dans cet ordre** : `npm run e2e:mail` rend **41 passés, 1 en échec** — le
scénario « renommer un TRACK renomme son dossier et emporte ses enfants », ligne 266 ; le **même
scénario relancé seul**, par `-g`, rend **1 passé** en 4 secondes. La différence n'est donc pas dans
le scénario, elle est dans ce que les scénarios qui le précèdent laissent derrière eux.

**Ce n'est pas imputable à cette session, et la ligne de base n'a pas eu à être fabriquée pour
l'établir.** La suite `mail` ne porte **aucune** occurrence de `catalogue`,
`workflow_nodes_catalog` ni `administration-catalogue` — vérifié par recherche —, et les cinq
fichiers de code que la session modifie sont tous ceux de l'écran du catalogue. Aucun chemin ne relie
les deux.

**C'est le mode de défaillance qu'INC-105 et INC-117 décrivent déjà** : une dérive d'ÉTAT laissée par
les scénarios voisins, et non une régression du produit. La session `CRM-030` du même jour l'avait
rencontrée sur `test:sql`, où un rejeu de `supabase/seed/apply-seed.sh` avait rendu les 40 fichiers
verts. Ce qui est nouveau ici est le support : c'est la première fois que le mode est mesuré sur la
suite `mail`, où l'état partagé n'est pas seulement la base mais **l'arborescence IMAP de Stalwart**.

**Comportement laissé inchangé** (`docs/CloudWorker.md` §3.1) : le défaut est étranger à `CRM-030`,
et le traiter demanderait de savoir lequel des scénarios précédents laisse le dossier dans un état
qui empêche le renommage — une investigation qui appartient à `CRM-056`. Le corriger au passage en
ajoutant une purge à ce seul scénario masquerait la cause au lieu de la lever.

**Conséquence à connaître** : `scripts/verify-harness.sh` compte cet échec parmi ses anomalies, en
plus des trois compteurs figés d'INC-125. Un verdict à quatre anomalies sur ce harnais s'explique
donc entièrement par deux entrées ouvertes, et non par l'unité en cours.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). Le scénario « renommer un TRACK renomme son dossier » n'existe plus sous cette forme : `e2e/mail/dossiers.spec.ts` (lignes 286-387) est jugé sur l'état et rend ses boîtes intactes. Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.

### INC-129 — `verify-copie-workflow.sh` REJOUE la migration 19 et RAMÈNE `move_card` à son état d'avant la migration 35

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-08-16 pendant `CRM-032`, unité d'interface. Étranger à cette unité : le changement
de la session ne touche aucun `.sql`, aucun script et aucun seed — vérifié par
`git diff <base>..HEAD --stat -- supabase/ scripts/`, qui rend une sortie vide.*

**Mesure.** `npm run test:sql` rend **40 fichiers, 2133 assertions, aucune anomalie** avant
`scripts/verify-copie-workflow.sh`, et **3 fichiers en échec** après lui :

```
0013_move_card.test.sql        — 8 assertions en échec sur 82
0014_valeurs_champs.test.sql   — 1 assertion en échec sur 103
0017_commentaires.test.sql     — 1 assertion en échec sur 98
```

L'assertion la plus lisible est celle de `0017` :

```
select ok((select prosrc like '%card_comments%' from pg_proc
            where oid = 'public.move_card(uuid, uuid, text)'::regprocedure), …)
```

Elle rend `f` après le harnais, `t` avant.

**Cause, isolée.** Le harnais restaure ses trois dégradations réelles en rejouant **un seul fichier**
— `MIGRATION_FILE=supabase/migrations/0019_transition_required_fields.sql`, aux lignes 184, 201, 481
et 509. Or `public.move_card(uuid, uuid, text)` est redéfinie par **cinq** migrations, dont `0019`
n'est pas la dernière :

```
0012_move_card.sql  0013_valeurs_champs.sql  0017_move_card_to_channel.sql
0019_transition_required_fields.sql  0035_commentaires_lot_g.sql
```

Rejouer `0019` seul réinstalle donc la version de `move_card` **d'avant** `0035`, c'est-à-dire celle
qui n'écrit pas le commentaire qu'elle exige — la régression que `0035` avait précisément fermée
(INC-048). Rien ne le signale : le harnais rend `35 contrôles, 2 en échec` en imputant l'échec aux
suites, non à sa propre restauration.

**Le seed ne répare pas.** `supabase/seed/apply-seed.sh` a été rejoué : il sort en `0`, et les trois
fichiers restent rouges. Le seed pose des données, pas des fonctions.

**Réparation appliquée à la base locale, aucun fichier du dépôt modifié** : rejeu de
`supabase/migrations/0035_commentaires_lot_g.sql`, après quoi `prosrc like '%card_comments%'` rend
de nouveau `t` et `npm run test:sql` rend **40 fichiers, 2133 assertions, aucune anomalie**.

**Portée probable au-delà de ce harnais.** Tout harnais qui rejoue une migration intermédiaire pour
restaurer une dégradation expose le même défaut dès qu'une migration ultérieure redéfinit le même
objet. Le contrôle ne peut pas être « le fichier se rejoue sans erreur » : il doit être « l'objet
restauré est celui de la DERNIÈRE migration qui le définit ».

**Comportement laissé inchangé, et arbitrage demandé.** Deux options s'offrent, et aucune n'est
tranchée ici : rejouer la **chaîne complète** des migrations après une dégradation, ou faire porter à
chaque harnais la liste des fichiers qui redéfinissent les objets qu'il touche. La première est sûre
et lente ; la seconde est rapide et se périme au premier ajout de migration. Le responsable tranche.

**REPRODUITE UNE SECONDE FOIS, LE 2026-08-16, PAR `CRM-032`.** Le harnais a été lancé en `--rapide`
en fin de session, et il a rendu **28 contrôles, aucune anomalie** — ses trois dégradations réelles
comprises, et sa restauration « constatée ». `npm run test:sql`, rejoué immédiatement après, est
alors passé de **41 fichiers, 2161 assertions, aucune anomalie** à **41 fichiers, 3 en échec**.
Base locale réparée par un simple rejeu de `supabase/migrations/0035_commentaires_lot_g.sql`, après
quoi les 2161 assertions sont redevenues vertes.

Cette seconde mesure ajoute un fait au diagnostic : **le harnais se déclare vert en laissant la base
cassée**. Son propre bilan ne peut donc pas servir d'indice, et seule une suite exécutée APRÈS lui
révèle le dégât. Toute session qui lance `verify-copie-workflow.sh` doit rejouer `0035` derrière,
ou rejouer `test:sql` pour constater. L'arbitrage reste demandé, et le comportement inchangé.


**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** `scripts/verify-copie-workflow.sh` (lignes 68-89) rejoue la migration 19 SEULE, privée de son bloc `move_card` (INC-304), puis RESTAURE par la reconstruction de la base et le seed (`scripts/lib/reconstruction.sh`, `docs/SPEC-test-harness.md` §3.6, décision 682, INC-289 et INC-195 closes). Mesure du résidu par empreinte `pg_dump -s` : INC-304, close le 2026-11-01.
---

## Consignée le 2026-08-16 — un constat étranger à `CRM-037`

Elle suit la doctrine du §1 : elle est **mesurée**, elle est **étrangère à l'unité de la session**,
et le comportement est laissé **inchangé**. Elle ne demande aucun arbitrage : c'est un fait à porter
par son unité, pas un choix à trancher.

### INC-130 — une classe citée par l'éditeur de workflows n'existe pas dans le CSS produit

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Porteur : `CRM-076` (éditeur de workflows). Mesuré le 2026-08-16 par la campagne de `CRM-037`.*

`scripts/verify-formulaire.sh` contrôle que chaque classe citée par le rendu existe réellement dans
le CSS produit — une classe dont le jeton n'est pas déclaré n'est **pas engendrée, en silence**
(`docs/DESIGN_SYSTEM.md` §11). Sur 227 classes relevées dans `webapp/src`, **une** manque :

```
classes absentes du CSS produit : text-text-1
webapp/src/app/AdministrationWorkflows.tsx:2298
```

L'échelle des neutres du §1 du design system nomme `--color-text`, `--color-text-2` et
`--color-text-3` ; **`text-text-1` n'existe pas**. Le bloc concerné rend donc son texte dans la
couleur héritée, et non dans celle que le code déclare. Le mot reste lisible — aucune assertion ne
pouvait rougir —, c'est exactement le défaut que le §5.7 bis décrit : un rendu qui perd
**silencieusement** ce qu'il croyait poser.

**Origine datée, et non supposée** : `git log -L 2298,2298` sur ce fichier rend le commit `fe846f5`
du 2026-08-16 07:52 UTC — la tranche d'interface de `CRM-032`, **antérieure** à cette session. La
ligne de base est donc établie sans `git stash` : la classe manquait avant que cette session
n'écrive quoi que ce soit.

**Comportement laissé inchangé.** `AdministrationWorkflows.tsx` est un livrable de `CRM-076`, et le
corriger ici rouvrirait cette unité (`CLAUDE.md` §13). La correction tient en un caractère —
`text-text-1` → `text-text` ou `text-text-2` selon l'intention du bloc —, et c'est précisément
pourquoi elle doit être faite **par l'unité qui sait laquelle des deux était voulue**.

**ARBITRAGE RENDU LE 2026-08-25 — décision 511, et l'intention s'est TRANCHÉE PAR LA MESURE, non par
la lecture.** L'entrée ci-dessus renvoyait le choix à « l'unité qui sait », et neuf sessions l'ont lue
sans pouvoir avancer : `CRM-076` est `[x]`, aucune session ne l'ouvrait, et l'entrée retenait
`CRM-061` — dont `scripts/verify-ma-journee.sh` rendait *79 contrôles, 1 en échec* pour cette seule
classe (décision 509). Elle a donc été traitée comme le **préalable** de `CRM-061`
(`docs/CloudWorker.md` §4.2, premier cas), et non comme une entrée de file de travail.

Ce qui manquait pour trancher n'était pas une intention à deviner, mais une **mesure jamais faite** :
que rend le bloc aujourd'hui ? Relevé sur la pile seedée avec le jeton réel de l'administratrice,
`getComputedStyle` sur `comparaison-source-resultat` :

| Mention qui le porte | Encre rendue | Jeton hérité | Contraste sur `--color-bg` |
|---|---|---|---|
| `data-divergente="oui"` | `#736e2c` | `--color-accent-on-soft` | 4,95:1 |
| `data-divergente="non"` | `#4b5563` | `--color-text-2` | 7,11:1 |

**Le fond, lui, était bien posé** — `rgb(247, 248, 250)`, soit `--color-bg` : le bloc a sa surface
propre et pas son encre, et l'héritage lui donne alors la teinte du cadre. Les deux valeurs tiennent
l'AA du §8 : **ce n'est pas un défaut de contraste**, c'est un défaut de sens — le document rapporte
ce qui diffère, et il se teintait de la couleur que le produit réserve à l'avertissement.

La mesure tranche aussi `text-text` **contre** `text-text-2` : les deux couleurs constatées sont
celles de la mention, si bien que retenir `--color-text-2` figerait l'un des deux héritages et
laisserait le document se confondre avec le cadre qui l'annonce. Le document est le contenu de
l'écran ; il prend l'encre du corps du §2, `--color-text` (`#374151`, 9,70:1). La règle est écrite
au §5.15 de `docs/DESIGN_SYSTEM.md` et vaut au-delà de ce bloc.

**CLOSE PAR LE COMMIT SUIVANT, ET VÉRIFIÉE PAR LE CONTRÔLE QUI L'AVAIT DÉNONCÉE.**
`scripts/lib/classes-css.mjs`, sur le CSS réellement produit par `npm run build`, passe de
« **314** citées, absentes : `text-text-1` » à « **313** citées, **aucune classe manquante** ».
Le total baisse d'une unité parce que `text-text` était déjà cité ailleurs : le dépôt ne perd pas
une classe, il cesse d'en citer une qui n'existait pas. **C'est la première fois depuis le
2026-08-16 que ce relevé est vide.**

**LA PREUVE MESURE UNE COULEUR, ET NON UNE CLASSE**, et c'est la leçon de cette entrée : une
assertion sur le `className` serait restée verte tout du long, puisque le code demandait bien
quelque chose — c'est le navigateur qui ne rendait rien. `e2e/ui/administration-workflows.spec.ts`
ajoute donc un scénario qui relève `getComputedStyle` sur le document, dans l'état DIVERGENT, et
exige à la fois l'encre du corps, la surface propre, et que les deux **diffèrent** de l'encre de la
mention. **Dégradation vue** : la classe fautive remise, le scénario rougit sur
`Expected: "rgb(55, 65, 81)" / Received: "color(srgb 0.45098 0.431373 0.170588)"` — la valeur exacte
du relevé ci-dessus. Le seed est rendu **intact**, `label_override` retrouvé nul après le passage
rouge comme après le vert.

**Deux défauts du même genre ont été trouvés et corrigés dans le même passage**, ceux-là imputables
à cette session : `mt-0.5`, absent de l'échelle fermée du §3, et `enregistre` — une valeur de phase
écrite dans une condition à l'intérieur d'un attribut `className`, que le contrôle relevait comme
une classe. Les deux sont corrigés à la cause, le second en nommant les deux graduations hors du
JSX.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée et close : les jetons sont nommés au lieu de recopier leurs valeurs (`5bee503a`), la teinte du document de comparaison est tranchée par la mesure et la règle posée (`40fe6093`), INC-130 close (`be2b8022`) et levée au harnais de `CRM-061` (`46ab0cc7`, 79 contrôles, aucune anomalie).

### INC-131 — le gabarit du contrôle d'échéance suit la locale du NAVIGATEUR, jamais celle du produit

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-25 (décision 992)** : garder le champ de date natif du navigateur ; écarté : un composant de date maison.

**Constaté le 2026-08-16**, en regardant `docs/captures/CRM-040/entete-card-edition-xl-1440.jpg`
(`CLAUDE.md` §16) — pas en lisant un test : aucune assertion ne pouvait le voir.

Le contrôle d'échéance de l'en-tête (`input type="datetime-local"`, `docs/SPEC-cards.md` §15 bis)
affiche son gabarit vide en **`mm/dd/yyyy, --:-- --`**, c'est-à-dire au format américain, alors que
le produit est français (`docs/DESIGN_SYSTEM.md` §10) et que toutes ses autres dates sont rendues en
`fr-FR` par `Intl.DateTimeFormat`.

**Le motif est mesuré, et il est hors du dépôt.** Le gabarit d'un contrôle de date natif est choisi
par le **navigateur**, d'après la locale de l'utilisateur : aucun attribut HTML ne le force, et
`lang="fr"` sur le document ne l'atteint pas. Ici c'est Chromium lancé par le harnais, dont la
locale par défaut est `en-US` — `e2e/playwright.config.ts` n'en fixe aucune. Dans un navigateur
configuré en français, le même contrôle rend `jj/mm/aaaa`.

**La valeur, elle, n'est pas concernée** : elle est écrite et lue en `AAAA-MM-JJTHH:MM`, format
imposé par la spécification HTML et indépendant de la locale, et `webapp/src/app/EnTeteCard.tsx`
(`pourControleDateHeure`) la compose à partir des composantes **locales** de `Date` — un `slice` de
la chaîne ISO décalerait toute échéance de l'écart de fuseau, et quatre cas unitaires le figent.

**Comportement laissé inchangé, et deux issues sont possibles.** La première est de n'en rien faire :
l'utilisateur réel voit le format de **son** navigateur, ce qui est le comportement attendu d'un
contrôle natif. La seconde est de remplacer le contrôle natif par une saisie composée, ce qui
demanderait un composant de date au design system — que personne n'a spécifié, et dont
`docs/DESIGN_SYSTEM.md` §5.7 ne dit rien. **Arbitrage attendu du responsable** : la seconde issue
dépasse `CRM-040` et vaudrait pour tout contrôle de date du produit.

**Conséquence pour les captures** : celles produites par le harnais montreront ce gabarit américain
tant que la locale de Chromium n'est pas fixée. Ce n'est pas un défaut du produit, et une capture
qui le montre n'est pas fausse — elle montre le harnais.

**L'ÉCART PRÉEXISTE À LA TRANCHE QUI L'A FAIT VOIR, et la ligne de base est établie sans `git
stash`.** En regardant `docs/captures/CRM-040/entete-card-xl-1440.jpg`, le champ « Date de signature
prévue » du **formulaire** — livré par `CRM-037`, `webapp/src/app/FormulaireCard.tsx`, et étranger à
cette tranche — porte exactement le même gabarit `mm/dd/yyyy`. Le contrôle d'échéance de l'en-tête
n'a donc rien introduit : il a rendu visible un comportement que le produit portait déjà partout où
il emploie un contrôle de date natif. L'arbitrage attendu porte en conséquence sur **tous** ces
contrôles, non sur le seul champ de `CRM-040`.

**ARBITRÉE par le responsable le 2026-11-25 (décision 992) : garder le contrôle de date natif ; écarté : un composant de date maison. CLOSE.** La règle est écrite
au `docs/DESIGN_SYSTEM.md` §10 (« Dates et heures ») : le gabarit suit la langue du navigateur de la personne ; les captures du
projet `manuel` sont prises en français (`e2e/playwright.config.ts`, `docs/SPEC-manual.md` §11.4), celles des autres projets montrent le gabarit du
navigateur du harnais.

## Consignés le 2026-08-16 — deux constats du harnais, étrangers à `CRM-040`

Les deux sont rendus par `scripts/verify-cards.sh`, le harnais de l'unité, exécuté en fin de
session. Aucun des deux n'est imputable à la tranche livrée — l'en-tête de la fiche est en
**lecture** et n'écrit rien. Le comportement est laissé inchangé.

### INC-132 — `verify-cards.sh` attend quatorze cards, et le seed en pose quinze

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-16**, sur la base fraîchement seedée par `supabase/seed/apply-seed.sh` :

```
ECHEC état du seed : « 15/1/1/15 », attendu « 14/1/1/14 »
```

Le contrôle du §8 du harnais (`scripts/verify-cards.sh:459`) fige `14/1/1/14`. **Le seed pose
quinze cards** : `…00c1` à `…00cf`, les quinze identifiants étant présents dans
`supabase/seed/apply-seed.sh` et les quinze lignes en base, toutes créées à l'exécution du seed —
aucune n'est le résidu d'une preuve.

**Ce n'est donc pas une pollution de la base, c'est un compteur qui a dérivé.** La quinzième est
`…00cf` « Reprise du dossier Marchand », l'affaire née en corbeille que `docs/SPEC-seed.md` §10.4 bis
décrit et que `CRM-077` a ajoutée : le seed a grandi, le harnais qui le vérifie est resté à son
compte d'avant. C'est la forme d'INC-125 — un garde-fou dont le nombre n'a pas suivi ce qu'il
compte —, appliquée cette fois au seed lui-même.

**Ce que la dérive coûte** : le contrôle échoue à chaque exécution, et un harnais qui rend toujours
un rouge connu cesse d'être lu. Il ne dit d'ailleurs plus rien de ce qu'il prétend vérifier : la
convergence du seed, elle, est bonne — une archivée, une en corbeille, quinze adresses distinctes.

**Non corrigé** : `scripts/verify-cards.sh` est un livrable de `CRM-040`, mais le nombre attendu est
un **contrat de seed** que `docs/SPEC-seed.md` porte, et le relever au passage reviendrait à
ajuster un garde-fou pour le verdir sans que personne n'ait vérifié que quinze est bien le compte
dû. Arbitrage attendu : porter le compteur à quinze, ou nommer la quinzième card comme un écart.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** `scripts/verify-cards.sh` (lignes 532-537) ne fige plus « 14/1/1/14 » : l'assertion est RETOURNÉE (INC-191, **décision 497**, 2026-08-21) et chacun des quatre nombres mesure ce qu'il prétend mesurer ; l'unicité des adresses, seul invariant de produit, s'écrit en comparaison de deux comptes, sans littéral.

### INC-133 — `npm run e2e:api` échoue DANS `verify-cards.sh` et passe seul, deux fois de suite

**CLOSE le 2026-11-28** — sans objet : la condition de la fiche — `npm run e2e:api` ENTIER enchaîné dans `verify-cards.sh` — n'existe plus par défaut ; depuis INC-368 le harnais ne rejoue que les specs de son unité (`--suites-completes` rétablit l'entier). Si l'intermittence reparaît avec `--suites-completes`, la rouvrir avec la trace.

**Mesuré le 2026-08-16**, dans l'ordre :

```
npm run e2e:api  (seul)                → 635 passed
scripts/verify-cards.sh (1re exécution) → 46 contrôles, 1 en échec — e2e:api OK
scripts/verify-cards.sh (2e exécution)  → 46 contrôles, 2 en échec — ECHEC npm run e2e:api
npm run e2e:api  (seul, après)          → 635 passed
```

La suite passe **avant** et **après** le harnais, et échoue **pendant** — et pas à chaque fois.
Le harnais dégrade volontairement la base pour éprouver ses trois refus, puis restaure ; la suite
d'API qu'il enchaîne tombe donc dans une fenêtre où l'état n'est pas celui que ses scénarios
supposent, ou dans une restauration incomplète.

**C'est la forme d'INC-129**, déjà consignée sur un autre harnais : une preuve dont le verdict
dépend de ce qu'un autre contrôle a laissé derrière lui. La différence, et elle aggrave le cas, est
que celui-ci est **intermittent** : un rouge qui ne se reproduit pas à l'identique ne peut pas
servir de mesure.

**Une troisième exécution, le même jour, rend `e2e:api` VERT dans le harnais** — 46 contrôles, 1 en
échec, celui d'INC-132 seul. L'intermittence est donc confirmée dans les deux sens : la suite passe
parfois pendant le harnais, et échoue parfois. Un rouge qui n'est pas reproductible ne peut servir
ni de mesure, ni de garde.

**Ce que ce constat NE dit PAS** : que le produit soit en défaut. Les 635 scénarios passent sur la
base réelle, deux fois, encadrant le harnais. **Non corrigé** : diagnostiquer une intermittence
demande d'instrumenter la séquence de dégradation et de restauration du harnais, ce qui dépasse la
tranche autorisée. Arbitrage attendu.

## Consigné le 2026-08-16 — un constat observé sur une capture de `CRM-037`

### INC-134 — « Requis pour passer à Signature » s'affiche sur une affaire DÉJÀ à l'étape Signature

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Observé le 2026-08-16** sur `docs/captures/CRM-037/parcours-saisie-session-reelle-1440.jpg`,
produite par le parcours enchaîné sur session réelle, avec le jeton de l'administratrice.

La card support est à l'étape **Signature**. Son formulaire rend trois champs `required` par la
règle d'étape — `budget`, `date-signature-prevue`, `decideur-identifie` — et chacun porte la
mention :

```
Requis pour passer à Signature
```

L'affaire **est** à Signature. La mention lui demande donc de « passer à » l'étape où elle se
trouve déjà, ce qui n'est pas faux au sens de la règle — le champ est bien requis à cette étape —
mais dit à l'utilisateur le contraire de sa situation.

**Ce que ce constat ne dit PAS.** Ni la règle, ni la garde, ni la validation ne sont en défaut :
`move_card` n'a jamais exigé ces trois champs pour la transition mesurée, et le parcours enchaîné
le prouve — le seul champ qui bloque est `lien-proposition`, exigé par la **transition**. C'est un
énoncé d'interface, et lui seul.

**Non corrigé.** La mention est engendrée par le §4.5 de `docs/SPEC-form-composer.md`, et son texte
exact est figé par des tests unitaires de composant écrits par la tranche de rendu de `CRM-037`.
La corriger suppose de trancher ce qu'elle doit dire quand l'étape exigeante est l'étape courante —
« Requis à cette étape » ? le silence ? — puis de réviser les preuves qui la figent, ce qui dépasse
la tranche autorisée ici. Le comportement est laissé **inchangé**. Arbitrage attendu.

**TRANCHÉE le 2026-10-25 par la session planifiée — décision 688, mise en œuvre par `CRM-037`.** La
mention devient « Requis à l'étape <étape> », par une clé paramétrée : elle dit ce que la règle pose et
garde le nom de l'étape, donc la raison de l'obligation (§4.4). Écartés : « Requis à cette étape »
(perd la raison), le silence (l'astérisque seul ne dit pas pourquoi), « Requis pour entrer dans »
(décrit un geste déjà accompli). Les preuves qui figeaient l'ancien texte sont révisées dans le
changement qui livre le nouveau, avec leur motif.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** **Décision 688** (2026-10-25), mise en œuvre par `CRM-037` : la mention devient « Requis à l'étape {etape} » (`webapp/src/i18n/fr.ts:1713`, clé `form.required.reason`, `851b6a18`, `5474bb45`) ; captures renouvelées et observées (`d544cb55`).

## Consigné le 2026-08-16 — un constat de preuve, étranger à `CRM-037`

### INC-135 — la preuve S3 de `mail-sync` juge l'HISTORIQUE COMPLET du conteneur, et un seul avertissement transitoire la condamne jusqu'à recréation

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-16**, pile debout et seedée, pendant la campagne de fin de session.
`npm run e2e:mail` rend **41 passés, 1 en échec** :

```
S3 — la console opérationnelle reste silencieuse
  Expected value: "WARNING"   Received array: ["DEBUG", "INFO"]
```

La ligne fautive est unique dans tout le journal du conteneur :

```
{"timestamp":"2026-08-16T12:45:52.445Z","level":"WARNING","service":"mail-sync","event":"veille_compte_echoue"}
```

**Le mécanisme est mesuré dans les deux sens, et c'est lui qui importe.** La preuve lit
`docker logs p2enjoy-mail-sync`, c'est-à-dire **tout** ce que le conteneur a émis depuis sa
création, et non l'état courant du service :

| Geste | Mesuré |
|---|---|
| `npm run e2e:mail` sur un conteneur ayant émis un `WARNING` plus tôt | **1 en échec**, reproduit une seconde fois à l'identique |
| `docker compose up -d --force-recreate mail-sync`, journal vidé (`0` `WARNING`) | S3 seul : **1 passé** |

Un incident **transitoire** — ici une relève d'un compte entrant qui a échoué une fois pendant que
les scénarios voisins manipulaient les mêmes boîtes — condamne donc S3 pour **toute la durée de vie
du conteneur**, y compris pour des exécutions ultérieures qui n'ont plus rien à voir. La preuve ne
mesure plus « la console reste silencieuse », mais « aucun incident n'a eu lieu depuis le dernier
`docker compose up` ».

**Un second fait, trouvé en cherchant la cause.** La ligne d'avertissement ne porte **ni**
`account_id`, **ni** `panne`, alors que `mail-sync/src/mail_sync/veille.py:180` passe les deux au
journal. L'avertissement est donc, en l'état, **indiagnosticable** : il dit qu'une relève a échoué,
jamais laquelle ni pourquoi.

**Étranger à `CRM-037`.** Ligne de base établie sans `git stash`, par inspection du diff : la
session ne touche **aucun** fichier de `mail-sync/` ni de `e2e/mail/` — son diff est fait de
`docs/`, de `CHANGELOG.md`, d'un fichier de `e2e/ui/` et de captures —, et `git log` ne montre
aucun commit sur ces deux répertoires ce jour-là.

**Non corrigé.** `e2e/mail/mail-sync.spec.ts` est un livrable de `CRM-051`, complété par `CRM-059`,
et les deux corrections possibles supposent un arbitrage : borner la lecture du journal à la fenêtre
du scénario — ce qui affaiblit la preuve —, ou tenir l'avertissement pour un défaut réel à
corriger dans la veille — ce qui suppose d'abord de savoir laquelle des relèves échoue, donc de
réparer les champs manquants du journal. Comportement laissé **inchangé**. Arbitrage attendu.

**Complément mesuré le même jour, et il désigne la CAUSE du `WARNING`.** Rejeu complet sur le
conteneur recréé : **40 passés, 2 en échec**, et le second échec est **en amont** de S3 —
`e2e/mail/ingestion.spec.ts:133`, « le message est ingéré, sa pièce infectée détectée » :

```
expect(premiere['messages_new']).toBeGreaterThanOrEqual(1)   Received: undefined
```

La relève n'a rien rapporté, la veille a donc journalisé son `veille_compte_echoue`, et S3 — qui
lit tout l'historique — est tombé **par conséquence**. Les deux échecs n'en font qu'un : une
intermittence de l'ingestion, et une preuve qui la propage à une seconde. Le premier rejeu de la
journée avait vu l'inverse — ingestion **verte** et S3 rouge sur un `WARNING` plus ancien —, ce qui
confirme l'intermittence dans les deux sens. **Cela renforce l'arbitrage demandé** : tant que S3
juge l'historique, elle transforme toute intermittence voisine en second rouge, et masque laquelle
des deux preuves a réellement quelque chose à dire.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). Un avertissement transitoire ne condamne plus la preuve jusqu'à la recréation du conteneur ; le verrou par compte (INC-266) sérialise les relèves. Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.

## Consigné le 2026-08-16 — un constat d'environnement, étranger à `CRM-081`

### INC-136 — le dépôt d'un objet par l'API Storage rend `InvalidAccessKeyId` sur un cluster fraîchement créé

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-16**, pile montée depuis zéro dans un conteneur neuf, seed appliqué.
`npm run e2e:api` rend **666 passés, 1 en échec**, et l'échec est le dépôt de la pièce jointe saine
de `e2e/api/inbox.spec.ts` §18.5 :

```
Error: {"statusCode":"403","error":"The Access Key Id you provided does not exist in our records.",
        "message":"InvalidAccessKeyId"}
expect(received).toContain(expected)
Received array: [200, 201]
```

Le refus vient de **MinIO**, non du produit : le service `storage` présente à MinIO une clé
d'accès que le cluster fraîchement créé ne connaît pas. Reproduit à l'identique en rejouant le seul
scénario.

**Étranger à `CRM-081`** : la tranche livrée ne touche ni `storage`, ni MinIO, ni `mail_attachments`
— elle porte sur `cards.snoozed_until`, ses deux RPC et un trigger de `card_events`. Aucun fichier
de `mail-sync/`, de `e2e/mail/` ni de la chaîne de stockage n'est modifié.

**Comportement laissé inchangé, et arbitrage demandé.** Deux lectures s'offrent, et aucune n'est
tranchée ici : soit les identifiants MinIO du service `storage` ne sont pas convergents à la
création du cluster — auquel cas c'est un défaut d'amorçage que `CRM-001` porterait —, soit la
preuve suppose un état de MinIO que ni `runDev.sh` ni le seed n'établissent, auquel cas c'est la
preuve qui doit poser son préalable. Le responsable tranche.


**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La cause est établie par INC-197 (close, **décision 497**) : un `docker compose up` NU recrée `storage` avec la seule configuration de base, qui perd `AWS_ACCESS_KEY_ID` — MinIO rend alors `InvalidAccessKeyId`. Les deux harnais fautifs portent désormais la commande complète (`scripts/verify-colonnes-protegees.sh` lignes 222-234, `scripts/verify-move-card-to-channel.sh`). Non reproduit sur piles reconstruites ensuite (`docs/JOURNAL.md` lignes 17705, 17793, 20147).
---

## Consigné le 2026-08-17 — un motif de spécification que la mesure contredit, `CRM-081` tranche 2 b

### INC-137 — le §16.12.2 écarte `now()` en affirmant qu'il n'est pas évalué ; Postgres l'évalue pourtant

**CLOSE.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-17**, pile montée et seedée, avec la clé de service.

`docs/SPEC-cards.md` §16.12.2 justifie l'envoi de l'instant du client comme valeur par cette
affirmation :

> PostgREST n'évalue aucune fonction dans un filtre : `snoozed_until=lte.now()` compare à la chaîne
> « now() », pas à l'heure du serveur.

La première moitié est exacte — PostgREST n'évalue rien —, mais la **conséquence est fausse** : la
chaîne est transmise à Postgres, dont l'analyseur de date accepte la valeur spéciale `now` et
tolère les parenthèses. Mesuré :

```
select 'now()'::timestamptz, 'now'::timestamptz, clock_timestamp();
 2026-08-17 15:39:35.138762+00 | 2026-08-17 15:39:35.138762+00 | 2026-08-17 15:39:35.139174+00
```

et par la route réelle, sur `channel_id=eq.…031` (`prospection`) :

| Requête | HTTP | Lignes |
|---|---|---|
| `or=(snoozed_until.is.null,snoozed_until.lte.now())` | `200` | 1 — l'endormie est bien écartée |
| `or=(snoozed_until.is.null,snoozed_until.lte.now)` | `200` | 1 — idem, sans les parenthèses |
| `snoozed_until=gt.now()` | `200` | 1 — la seule endormie, `+10 j` |

Autrement dit, le chemin que le §16.12.2 déclare impraticable **fonctionne**, et il se comporte
comme l'horloge du **serveur**. Le filtre du produit — l'instant du client envoyé comme valeur —
rend le même résultat au même instant, et reste donc correct : ce qui est en cause est son motif
écrit, pas son comportement.

**Ce que l'arbitrage changerait.** Le §16.12.2 assume une conséquence explicite : « une horloge de
poste décalée décale la frontière du sommeil d'autant ». Employer `now` la supprimerait, la
frontière devenant celle du serveur, au prix de faire dépendre le filtre d'une valeur spéciale de
l'analyseur de date de Postgres plutôt que d'un horodatage explicite — une dépendance qu'aucun type
généré ne documente, et qu'un changement de version pourrait retirer sans bruit.

**Comportement laissé inchangé, arbitrage demandé.** Trois lectures s'offrent, et aucune n'est
tranchée ici : corriger le seul motif du §16.12.2 en gardant l'instant du client ; basculer sur
`now` et retirer la conséquence assumée sur les horloges décalées ; ou conserver les deux chemins
en documentant lequel s'applique où. Le responsable tranche. La preuve
`e2e/api/filtre-sommeil.spec.ts` consigne la mesure sans affirmer le motif contesté.

---

**ARBITRÉE ET MISE EN ŒUVRE le 2026-11-25 (décision 991), par la lecture n° 1 : le seul motif est corrigé.** L'instant du client est gardé
comme valeur du filtre ; `docs/SPEC-cards.md` §16.12.2 dit désormais que PostgREST transmet `now()` à Postgres, qui l'évalue, et
fonde le choix sur la valeur spéciale non documentée par les types générés. Aucun code ne change ; `e2e/api/filtre-sommeil.spec.ts`
constate la mesure sans affirmer le motif contesté. **CLOSE.**

## Consigné le 2026-08-17 — un contrôle de harnais dépassé par le produit, étranger à `CRM-081`

### INC-140 — Un changement de clé Vault rend le seed impossible, et fait échouer sept preuves pour un motif trompeur — **CLOSE**

**CLOSE le 2026-08-14.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** défaut d'exploitation du seed ; symptôme observable très loin de sa cause.
**Relevé le :** 2026-08-14, en rejouant les preuves de `CRM-081` après un redémarrage de la pile.

**Ce qui a été observé, dans cet ordre.** Sept scénarios sur vingt-cinq échouaient dans
`e2e/ui/filtre-sommeil.spec.ts`, `sommeil-card.spec.ts` et `menu-sommeil-board.spec.ts` — tous ceux
qui dépendent d'une affaire endormie **du seed**. Le nombre d'échecs et leur dispersion sur trois
fichiers désignaient un état de données, non un défaut de code.

**La cause, deux niveaux plus bas.** `supabase/seed/apply-seed.sh` échouait à la configuration du
compte entrant système : `{"code":"22000","message":"pgsodium_crypto_aead_det_decrypt_by_id:
invalid ciphertext"}`. Six secrets subsistaient dans `vault.secrets`, chiffrés sous une clé racine
que la pile ne possède plus — elle vit hors de `PGDATA` (`CRM-052` §13.3) et a été régénérée au
redémarrage. `upsert_mail_inbound_account` déchiffre pour comparer, échoue, et le seed s'arrête.
**Le seed n'ayant pas abouti, les affaires endormies n'existaient pas**, et sept preuves rouges
accusaient le sommeil pour une faute de Vault.

**Ce qui a été fait, et qui n'est pas la correction.** Les six secrets indéchiffrables ont été
supprimés, le seed rejoué — il passe —, puis les trois suites : **25 scénarios, aucun échec**. C'est
une réparation manuelle de l'environnement, pas un correctif.

**Ce qui reste dû.** Le seed doit reconnaître ce cas et s'en remettre lui-même : un secret
indéchiffrable est un secret perdu, et le recréer est le seul geste utile. Aujourd'hui l'exploitant
lit un message de pgsodium à travers PostgREST, sans lien apparent avec la clé racine — la « valeur
par défaut trompeuse » que `CLAUDE.md` §18 proscrit, transposée à un message d'erreur. La correction
appartient à `CRM-052`, qui porte l'écriture de ces secrets.

**Portée réelle.** Toute recréation de la pile reproduit le défaut, et il faut le savoir avant
d'accuser une unité de messagerie ou de sommeil de ses propres preuves rouges. À rapprocher
d'INC-139, relevée le même jour : deux preuves rouges, deux causes étrangères à l'unité accusée.

**CLOSE LE 2026-08-14 — et la correction a révélé une SECONDE panne, plus traîtresse que la
première.** `upsert_mail_inbound_account` et `upsert_mail_outbound_identity` recréent désormais un
secret devenu illisible. Mais en éprouvant cette reprise, un autre cas est apparu : lorsque le
secret n'existe **plus du tout** alors que la ligne du compte garde son identifiant,
`vault.update_secret` ne lève **rien** — elle met à jour zéro ligne et rend la main. MESURÉ : après
une purge de `vault.secrets`, le seed se déclarait **réussi** tandis que les trois comptes portaient
un `secret_id` pendant ; la relève aurait échoué en `credentials_missing` sans que rien n'explique
pourquoi. **Un succès silencieux est pire qu'une erreur.**

La garde est donc **positive** : on ne se fie pas à l'absence d'exception, on constate que le secret
existe. Vérifié de bout en bout — seed rejoué sur une base sans aucun secret : **3 secrets recréés,
0 identifiant pendant**, et la relève ouvre une **vraie session IMAP** avec le secret recréé
(`folders: 2`, aucune erreur).

### INC-141 — `verify-colonnes-protegees.sh` compte QUINZE cards seedées ; le seed en porte quarante et une

**CLOSE le 2026-11-28** — compteurs dérivés posés (INC-125 et INC-141, décision 995) ; **`verify-colonnes-protegees.sh` rejoué ENTIER sous verrou (`dd-370b`) : 60 contrôles, aucune anomalie** — sections pgTAP, convergence, API et section 6 (les huit échecs d'origine : tous verts). **Base non fraîche** (accumulée par la campagne) : sans conséquence ici, la section 6 compare à l'**instantané d'ouverture** et non à un littéral. Porteuse : session harnais (dd).

**Mesuré le 2026-08-17**, `scripts/verify-colonnes-protegees.sh` : **50 contrôles, 8 en échec**.
Ce harnais n'avait pas été rejoué depuis deux sessions, faute de budget ; il l'est ici, et son
verdict ne dit rien du produit.

```
ECHEC  la suite pgTAP signale au moins une anomalie
ECHEC  le nombre de cards seedées a changé : une sonde n'a pas été nettoyée
ECHEC  des adresses seedées se répètent
ECHEC  au moins une adresse seedée n'a pas la forme générée
ECHEC  mail_inbound_accounts EXISTE désormais : la protection de colonne de CRM-013 doit être écrite
ECHEC  mail_outbound_identities EXISTE désormais : la protection de colonne de CRM-013 doit être écrite
ECHEC  npm run test:sql
ECHEC  npm run e2e:api
```

**TROIS COMPTEURS FIGÉS À QUINZE, LÀ OÙ LE SEED EN PORTE QUARANTE ET UNE.** Le harnais écrit, à sa
section 6 (« Le seed, inchangé ») :

```
select count(*) from public.cards where id::text like '5eed%';   attendu : 15
```

MESURÉ le 2026-08-17 sur la pile réelle :

```
count(*)                        = 41
count(distinct email_local_part) = 41
```

Le commentaire du harnais date sa valeur : « QUINZE DEPUIS `CRM-077`, cinquième tranche ». Le seed a
grandi depuis, et les trois contrôles ne l'ont pas suivi. Ce sont des **compteurs figés** au sens de
la décision 51, de la même famille qu'INC-132 — la suite pgTAP `0015_colonnes_protegees.test.sql`,
elle, dit bien « les quarante et une cards du seed », et elle est verte.

**Les deux lignes `mail_*` nomment leur propre unité** : « la protection de colonne de `CRM-013`
doit être écrite ». Les deux tables ont été livrées depuis par le sous-système de messagerie, et le
contrôle attend une protection qu'aucune unité n'a encore écrite. C'est une tâche due, pas une
régression.

**Les deux dernières lignes ne disent rien non plus**, et c'est mesurable : rejouées **seules**, à
la fin de la même session et sur la même pile,

```
npm run test:sql   42 fichiers, 2191 assertions, aucune anomalie
npm run e2e:api    678 scénarios, tous verts
```

Le harnais les lance après ses propres dégradations et sa sonde `tst-crm013-harnais` ; une sonde
encore présente porte le compte des cards à 42, et `0015_colonnes_protegees.test.sql` — qui, lui,
attend 41 — rougit alors pour la sonde du harnais, non pour le produit.

**Étranger à `CRM-081` tranche 2 d** : la tranche ne touche que `Board.tsx`, `board.ts`,
`components/ui/Sommeil.tsx`, `EnTeteCard.tsx`, l'i18n et leurs preuves. Elle ne modifie aucun
privilège de colonne, aucune table de messagerie et aucune donnée du seed.

**Réserve honnête** : la ligne de base par restauration du code d'avant n'a **pas** été établie sur
ce harnais, faute de temps — elle l'a été sur `verify-board.sh` (INC-139). L'attribution ci-dessus
repose donc sur la mesure directe des compteurs et sur le verdict vert des deux suites rejouées
seules, non sur une comparaison avant/après.

**Arbitrage demandé** : les trois compteurs figés doivent-ils être portés à 41, ou remplacés par
une propriété qui ne dépend pas du volume du seed — la leçon que la tranche 2 a avait déjà tirée
pour ses suites pgTAP ?

**ARBITRÉE ET MISE EN ŒUVRE le 2026-11-25 (décision 995), session `p2enjoy-crm-dd` — la propriété, non le volume.** Les trois assertions de la section 6 de
`scripts/verify-colonnes-protegees.sh` comparent désormais à l'instantané `CARDS_A_L_OUVERTURE`, relevé avant que le harnais ne
touche quoi que ce soit (mécanisme d'INC-155 et de la décision 497) : plus aucun littéral, donc plus de dérive. **Preuve** : la
section 6 rejouée sur un seed simulé à 46 cards — l'ancienne rend 3 ECHEC, la nouvelle 3 OK — et elle ROUGIT encore quand une
card apparaît (47 contre 46). **Reste** : le rejeu complet du harnais sur la pile (il reconstruit la base), en fenêtre de la session de
livraison.

### INC-139 — `verify-board.sh` complet : trois contrôles de plus rendent rouge, tous préexistants

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-17**, `scripts/verify-board.sh` **complet** — et non `--rapide`, seul mode que
INC-138 avait exercé : **56 contrôles, 4 en échec**.

```
ECHEC  les channels sont lus à plusieurs endroits : les lectures divergeront
ECHEC  des classes citées n'existent pas dans le CSS produit
ECHEC  dégradation « un refus inconnu est absorbé (CLAUDE.md §18 nié) » impossible :
       motif introuvable dans webapp/src/lib/board.ts
ECHEC  COMPLAISANT : « le retour arrière disparaît après un refus (§7.9 nié) » et les
       tests unitaires restent verts
```

Le premier est **INC-138**, déjà consignée. Les trois autres n'apparaissent qu'en mode complet, et
sont consignés ici.

**LIGNE DE BASE ÉTABLIE, ET C'EST CE QUI TRANCHE** (`docs/CloudWorker.md` §2.4). Le code de la
session a été temporairement remplacé par celui du commit `f85fc3e` — l'état d'avant la première
ligne de code de la tranche 2 d — et le harnais rejoué sur cette base :

```
56 contrôles, 4 en échec.   (les MÊMES quatre, mot pour mot)
```

Les quatre anomalies sont donc **préexistantes et étrangères** à `CRM-081` tranche 2 d. Le
comportement est laissé inchangé.

**Ce que chacune paraît dire**, sans que cette session ne tranche :

- *les classes citées absentes du CSS produit* : le harnais compare les classes utilitaires écrites
  dans les composants du board à celles que la feuille construite contient. Le mécanisme de
  génération à la demande de Tailwind ne produit que les classes rencontrées ; un écart tient soit à
  une classe réellement morte, soit à un contrôle qui lit la feuille avant sa construction complète.
  Le fichier de détail est écrit dans un répertoire temporaire effacé en fin d'exécution, ce qui
  rend l'anomalie difficile à instruire — c'est en soi un défaut du harnais ;
- *dégradation impossible, motif introuvable* : le harnais cherche dans `webapp/src/lib/board.ts` un
  motif de code qu'il sait dégrader pour éprouver qu'une preuve n'est pas complaisante. Le motif n'y
  est plus sous la forme attendue. La dégradation ne s'exécute donc pas, et le contrôle ne prouve
  rien — ni dans un sens, ni dans l'autre ;
- *contrôle complaisant sur le retour arrière* : la dégradation, elle, s'exécute, et les tests
  unitaires restent **verts** alors qu'ils devraient rougir. C'est la plus sérieuse des trois : elle
  dit qu'aucune preuve unitaire n'éprouve réellement le retour arrière exact du §7.9. La preuve
  existe pourtant (`Board.test.tsx`), ce qui suggère que la dégradation ne frappe plus le code
  qu'elle visait.

**Arbitrage demandé** : ces trois contrôles portent sur des unités antérieures (`CRM-041`) et les
corriger reviendrait à solder une autre unité que celle de la session (`CLAUDE.md` §13). La
troisième mérite d'être instruite en priorité, une preuve complaisante valant moins que pas de
preuve du tout.

**REMESURÉE LE 2026-08-29 — décision 560. DEUX DES QUATRE SONT TOMBÉES, DEUX RESTENT.**
`scripts/verify-board.sh` **complet**, sur la pile seedée : **71 contrôles, 2 en échec**.

```
ECHEC  des classes citées n'existent pas dans le CSS produit
       classes citées : 356 ; absentes : bg-surface-2 leading-relaxed ml-7 mt-0.5 pl-7
ECHEC  dégradation « un refus inconnu est absorbé (CLAUDE.md §18 nié) » impossible :
       motif introuvable dans webapp/src/lib/board.ts
```

Le contrôle des channels est **clos** par la décision 560 (INC-138, INC-241). Le contrôle
« COMPLAISANT : le retour arrière disparaît après un refus » **rougit désormais comme il le doit** :
la dégradation fait bien échouer les tests unitaires. Les deux restants sont inchangés depuis le
2026-08-17, et **étrangers à la décision 560** : `git diff 00d8ede..HEAD -- webapp/` est **vide**,
aucun fichier de la webapp n'ayant été modifié par cette session ; le motif de la dégradation D4 est
absent de `webapp/src/lib/board.ts` **des deux côtés** du changement (mesuré à `00d8ede` comme dans
l'arbre courant). La ligne de base est donc directe, sans `git stash` (`docs/CloudWorker.md` §2.4).

Le premier restant est de la famille signalée ci-dessus : le fichier de détail est écrit dans un
répertoire temporaire effacé en fin d'exécution, ce qui rend l'anomalie difficile à instruire. Le
second reste le plus sérieux des deux : un contrôle qui ne s'exécute pas ne prouve rien. Les deux
appartiennent à `CRM-041` et restent dus.


**INC-139 b — REPRISE LE 2026-11-25 (session `p2enjoy-crm-dd`, à la demande de la session de livraison).** `verify-board.sh` complet, joué en fin de campagne sur une base accumulée, rend six anomalies. **Mesuré** et classé :
1. **« §5.4.1 A — chemin de route non résolu : enEspace(CHEMIN_…) »** — **un défaut du harnais**. Depuis `CRM-161`, les routes d'un espace se déclarent `path={enEspace(CHEMIN_…)}` ; le recensement du routeur ne lisait que les constantes nues. Le préfixe `/:slugEspace` ne change pas ce que la route porte : le recensement lit désormais le chemin SANS son enveloppe (y compris la forme `estPageDEspace(x) ? enEspace(x) : x` de `ROUTES`). Une enveloppe autour d'une constante INCONNUE reste non résolue (mutation M5 du routeur factice). Preuve sans pile : le recensement rend « 6 routes porteuses de :slugTrack, sur 4 composants, toutes résolues » ; les six mutations du routeur factice sont refusées.
2. **« dégradation D4 : motif introuvable dans board.ts » et « COMPLAISANT : le retour arrière disparaît après un refus »** — **un défaut du harnais, plus grave que la mesure du 2026-08-29 ne le disait**. `degradation()` cherchait son motif par `grep -qF`, qui traite chaque LIGNE d'un motif multiligne comme un motif distinct : un motif dont une seule ligne subsistait passait pour présent, le remplacement ne changeait rien, et le harnais criait « COMPLAISANT » sans avoir dégradé le fichier. Le motif est désormais cherché EN ENTIER et UNE fois ; un motif absent ou ambigu est un échec nommé, jamais une dégradation sans effet. Les motifs de D4 (`clesManquantes`, `pointsManquants`), D5 (`setRefus({ idCard, … })`) et D8 (`affaire.deleted_at`) sont remis au code courant. Preuve : les sept dégradations unitaires, jouées sur une COPIE du dépôt (jamais sur l'arbre partagé), font toutes échouer les tests unitaires.
3. **« capture board-anonyme-1440.jpg ABSENTE »** — **une attente périmée** : le scénario de l'anonyme est devenu « un track non consenti » (`CRM-092` T9, `board-track-introuvable-1440`). La liste des captures attendues suit `e2e/ui/board.spec.ts`.
4. **« grands-comptes porte 6 cards actives au lieu de 4 » et « les cards occupent 4 étapes au lieu de 3 »** — **mesuré sur une base remise à zéro** : six actives, quatre étapes, et ce n'est PAS un résidu de campagne. L'import du carnet (`docs/SPEC-seed.md` §58) pose dans `grands-comptes` deux affaires aux identifiants tirés au hasard (« Plateforme de billetterie », « Infogérance applicative »). Ce que le board démontre, ce sont les cards du SEED (`5eed0000-…`) : 4 actives, 3 étapes, 2 rangées — exactement les comptes d'origine. Les trois comptes ne mesurent plus que les identifiants stables, et le disent.
**Rejoué** le 2026-11-25 sous le verrou de campagne, sur base remise à zéro : `verify-board.sh` ENTIER (interface, build, huit dégradations, routeur muté), **73 contrôles, aucune anomalie**. **CLOSE le 2026-11-25.**

### INC-138 — `verify-board.sh` exige que les channels ne soient lus qu'à UN endroit ; ils le sont à quatre

**CLOSE le 2026-08-29.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-17**, `scripts/verify-board.sh --rapide` : **31 contrôles, 1 en échec**.

```
ECHEC  les channels sont lus à plusieurs endroits : les lectures divergeront
```

Le contrôle est écrit ainsi (`scripts/verify-board.sh`, ligne 147) :

```
if [ "$(grep -rl "from('channels')" webapp/src | wc -l)" -eq 1 ]; then
```

Il exige **exactement un** fichier lecteur, au nom du §5.4 de `docs/SPEC-channels.md` et des
décisions 167 et 169 — « deux définitions de « channel non archivé » finiraient par diverger ». Or
le produit en compte quatre :

```
webapp/src/lib/channels.ts                      (le lecteur d'origine)
webapp/src/lib/inbox.ts                         (CRM-060 et suivantes)
webapp/src/lib/corbeille.ts                     (CRM-070)
webapp/src/lib/administration-arborescence.ts   (CRM-080)
```

Les trois autres ont été livrées par des unités postérieures au contrôle, chacune avec ses propres
preuves. Le contrôle n'a pas suivi : il compte des **fichiers**, là où la règle qu'il prétend tenir
porte sur la **définition** de « channel non archivé ».

**Étranger à `CRM-081` tranche 2 b** : aucun des quatre fichiers n'est modifié par cette session —
`git diff 3da6eeb..HEAD` ne les nomme pas. La tranche touche `Board.tsx`, `ListeCards.tsx`,
`RouteTrack.tsx`, `board.ts`, `components/ui/Sommeil.tsx`, l'i18n et leurs preuves, et ne lit aucun
channel. La ligne de base n'a donc pas eu besoin d'être établie par `git stash` : la preuve est
directe.

**Comportement laissé inchangé, arbitrage demandé.** Trois lectures s'offrent, et aucune n'est
tranchée ici : porter le compte attendu à quatre — ce qui reproduit le défaut des compteurs figés
déjà consigné pour `verify-harness.sh` et `verify-preuves-refus.sh` ; remplacer le compte par un
contrôle de la **définition** — que les quatre lecteurs partagent le même prédicat d'archivage, ce
qui est la règle réellement voulue ; ou reconnaître que le §5.4 a été dépassé par
`CRM-060`/`CRM-070`/`CRM-080` et le réviser. Le responsable tranche.

**CLOSE LE 2026-08-29 — décision 560. INC-241 était le DOUBLON de cette entrée**, ouverte douze
jours plus tard par une session qui a remesuré le même contrôle, sur cinq fichiers au lieu de
quatre. Les deux se referment par le même changement, et sur **la deuxième** des trois lectures que
cette entrée-ci proposait : le comptage de fichiers est remplacé par un contrôle de la règle réelle,
qui porte sur les **routes** (`docs/SPEC-channels.md` §5.4.1). La première lecture — porter le compte
à quatre — est écartée pour le motif que cette entrée nommait elle-même : c'est le défaut des
compteurs figés. La troisième — réviser le §5.4 — est écartée parce que la mesure du routeur montre
que **le §5.4 est TENU par le produit** : les quatre composants de route porteuse d'un `slugTrack`
passent tous par `useContenuTrack`. Il n'y avait donc rien à réviser dans la règle, seulement dans
la preuve. Mesuré : `verify-board --rapide` **43 contrôles, aucune anomalie**.

### INC-163 — deux suites pgTAP comptent un seed qui a grandi depuis qu'elles ont été écrites

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** même famille qu'INC-162, sur une autre surface. Deux fichiers de `supabase/tests/`
figent un **compte de lignes du seed** ; le seed a été enrichi après leur écriture, et les compteurs
n'ont pas été révisés dans le même changement. Les suites rougissent donc sur une **dérive de
compteur**, pas sur un défaut du produit — aucune assertion de *comportement* n'échoue.

**Mesure, 2026-08-19, sur la pile seedée de cette session :**

```
npm run test:sql
  ECHEC supabase/tests/0015_colonnes_protegees.test.sql — 3 assertions en échec sur 41
        not ok 33 - les quarante et une cards du seed sont intactes
        not ok 34 - et leurs quarante et une adresses ont toujours la forme générée
        not ok 35 - quarante et une adresses DISTINCTES
  ECHEC supabase/tests/0034_previsualisation_exigence.test.sql — 1 assertion en échec sur 10
        not ok 5 - `date-signature-prevue` × `Prospection` : 11 sur place, 0 à l'entrée
  45 fichiers, 2 en échec.
```

**Le compte réel, relevé sur la pile :** `GET /rest/v1/cards?select=id` rend **42** lignes, et les
quarante-deux portent un identifiant du seed (`5eed…`), toutes créées à la même seconde par
`apply-seed.sh`. Il ne s'agit donc pas d'une sonde oubliée par une suite interrompue : **c'est le
seed lui-même qui produit quarante-deux cards** là où la preuve en attend quarante et une.

**L'ordre des changements est établi, pas supposé.** `git log -S "quarante et une cards"` désigne
`bf61359` (`CRM-060` tranche **4c**) comme l'auteur du compteur, et
`git log -- supabase/seed/apply-seed.sh` désigne `7452bc1` (`CRM-060` tranche **4d**) comme dernier
changement du seed — **postérieur**. La tranche 4d a enrichi le seed sans réviser ces deux suites.

**Étrangère à l'unité de la session.** `CRM-060` sous-tranche **4h** ne modifie **ni le seed, ni
aucune migration, ni aucun fichier de `supabase/`**, et c'est vérifié plutôt que supposé :
`git log --name-only -- supabase/` sur les commits de la session ne rend **rien**. La sous-tranche
n'ajoute aucune card et n'en retire aucune ; ses sondes sont des **contacts** et des
**rattachements**, tous détruits, le seed étant relu intact par un scénario dédié. Le comportement
est laissé **inchangé**.

**Ce qui reste à trancher, et pourquoi cette session ne le tranche pas :** comme pour INC-162, deux
réponses sont défendables — porter les compteurs au nouvel état du seed, ou rendre ces assertions
**relatives** plutôt qu'absolues, afin qu'un seed qui grandit ne les casse plus. La seconde change
ce que la preuve prouve, et ce choix appartient à l'unité qui possède ces suites. Le trancher au
passage serait corriger un défaut étranger à l'unité autorisée (`CLAUDE.md` §5,
`docs/CloudWorker.md` §3.1).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Les deux suites ont été révisées avec chaque enrichissement du seed (mécanisme de la décision 51) : `supabase/tests/0015_colonnes_protegees.test.sql` compte quarante-six cards de l'espace du seed (`CRM-111` T8, `CRM-161` T2.b), `0012_cards.test.sql:608` en compte quarante et une adresses distinctes, et `test:sql` rend vert sur la pile courante. **Le compteur littéral reste le mode de défaillance** ; son remède général (compteur relatif à l'instantané) est le lot « compteurs figés » de la session `dd`, avec INC-141 et INC-125.

### INC-164 — l'annexe A du manuel fige deux comptes d'un seed qui a grandi depuis qu'elle a été écrite

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** troisième porteur de la famille d'INC-162 et d'INC-163, sur une **troisième** surface.
`docs/manual.md` annexe A énumère des comptes du jeu de démonstration ; deux d'entre eux ont été
figés avant l'enrichissement du seed, et n'ont pas été révisés dans le même changement.
`scripts/verify-manual.sh` compare l'annexe à la base et rougit donc sur une **dérive de compteur**,
non sur un défaut du produit — aucun contrôle de *comportement* n'échoue, et les quinze autres
comptes de l'annexe sont **justes**.

**Mesure, 2026-08-19, sur la pile seedée de cette session :**

```
scripts/verify-manual.sh
  ECHEC annexe A : Questions du formulaire actives — le manuel dit « 12 », la base dit « 16 »
  ECHEC annexe A : Réponses de formulaire        — le manuel dit « 21 », la base dit « 23 »
  OK    annexe A : Questions du formulaire retirées = 2
  OK    annexe A : Affaires = 41    Affaires actives = 39    Commentaires = 5
  => 123 contrôles, 2 anomalie(s)
```

**Les deux comptes portent sur `form_fields` et `form_field_values`**, que `CRM-046` puis la
sous-tranche 4d de `CRM-060` ont enrichis — `docs/SPEC-seed.md` §9.11 annonce d'ailleurs
« VINGT-SEPT actives » pour `maintenance`, et `apply-seed.sh` rend « 23 sur 11 cards » pour les
valeurs. L'annexe est restée sur l'état antérieur.

**Étranger à la sous-tranche `CRM-060` 4j, et c'est vérifié plutôt que supposé :** cette
sous-tranche **ne touche ni `form_fields`, ni `form_field_values`, ni le seed, ni aucun fichier de
`supabase/`** — elle exerce `card_contacts_maj`, dont les sondes sont des rattachements détruits
ensuite, le seed étant relu intact par un scénario dédié. Elle modifie `docs/manual.md` aux
chapitres **3 ter** et **4.7 ter**, jamais l'annexe A. Le comportement est laissé **inchangé**.

**Ce qui reste à trancher, et pourquoi cette session ne le tranche pas :** deux réponses sont
défendables, comme pour INC-162 et INC-163 — porter l'annexe au nouvel état du seed, ou faire
dériver ces deux lignes de la base au lieu de les figer, ce qui change ce que le manuel *est*. Ce
choix appartient à l'unité qui possède l'annexe et le seed. Le trancher au passage serait corriger
un défaut étranger à l'unité autorisée (`CLAUDE.md` §5, `docs/CloudWorker.md` §3.1).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** L'annexe A n'existe plus : `CRM-117` T3.0 (`docs/SPEC-manual.md` §10 bis, 2026-10-27) a RETIRÉ les contrôles qui comparaient l'annexe à la base, et `scripts/verify-manual.sh` ne lit plus la base (lignes 43-46).

### INC-165 — la tranche 2 c de `CRM-081` a livré trois objets de base SANS régénérer le contrat de types

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-25 (décision 992)** : oui : un contrôle avant le push refuse une migration modifiée sans database.types.ts modifié dans le même commit, sauf marqueur « sans effet de types » dans la migration ; écarté : rien imposer.

**Nature :** défaut de **procédure**, découvert par la tranche 2 e et corrigé par elle parce qu'il
la **bloquait** (`docs/CloudWorker.md` §4.2, second cas : « elle bloque concrètement l'unité produit
choisie »). Il est consigné ici non pour être retraité, mais parce que la DoD commune du
`docs/MASTER_PLAN.md` §4 exige les types à jour et que la tranche 2 c a pourtant été portée close
sans eux — c'est la règle qui n'a pas été appliquée, pas le produit qui est faux.

**Mesure, 2026-08-19, avant correction :**

```
npm run typecheck
  webapp/src/lib/sommeil-fil.ts: error TS2345:
    Argument of type '"mail_thread_snoozes"' is not assignable to parameter of type '"workflow_derivations"'
  webapp/src/lib/sommeil-fil.ts: error TS2345:
    Argument of type '"snooze_thread"' is not assignable to parameter of type '… | "wake_card"'
  webapp/src/lib/sommeil-fil.ts: error TS2345:
    Argument of type '"wake_thread"' is not assignable to parameter of type '… | "wake_card"'

npm run types:generate  =>  63 lignes ajoutées à webapp/src/lib/database.types.ts
```

**Ce que cela signifie, exactement :** `supabase/migrations/0048_snooze_fils.sql` a livré la table
`public.mail_thread_snoozes` et les deux RPC `snooze_thread` / `wake_thread`, tous trois **absents**
de `database.types.ts`. Aucun écran ne pouvait donc les appeler : la tranche 2 c a livré une règle
que le client ne savait pas nommer. Ce n'est pas un défaut de comportement — la base était juste, et
`e2e/api/snooze-fils.spec.ts` le prouvait en HTTP, hors du typage.

**Corrigé dans la tranche 2 e**, avec les deux témoins figés révisés et leurs motifs écrits dans
`database.types.test-d.ts` : trente-quatre fonctions deviennent **trente-six**, et la liste des
tables accueille `mail_thread_snoozes`.

**Ce qui reste à trancher, et pourquoi cette session ne le tranche pas :** la question n'est pas
celle de ce changement-ci, mais celle du **contrôle** qui aurait dû l'attraper. `npm run types:check`
existe et `scripts/verify-types.sh` rend **30 contrôles sans anomalie** — mais ni l'un ni l'autre
n'est exécuté dans un enchaînement qui **échouerait** au moment où une migration livre un objet non
régénéré : la campagne de fin de session les exécute lorsqu'elle en a le temps, et la tranche 2 c ne
les a pas exécutés. Deux réponses sont défendables — porter `types:check` dans la Definition of Done
mécaniquement vérifiée de toute unité livrant une migration, ou l'ajouter à un contrôle de
pré-commit —, et le choix appartient au responsable.

**ARBITRÉE par le responsable le 2026-11-25 (décision 992) et MISE EN ŒUVRE : un contrôle avant le push refuse une migration modifiée sans `database.types.ts` modifié dans le
même commit, sauf marqueur « sans effet de types » dans la migration ; écarté : ne rien imposer. CLOSE.** `.githooks/lib/types-a-jour.sh`, appelée par
`.githooks/pre-push` ; règle et mesure à `docs/SPEC-test-harness.md` §3.10 ; preuve : `scripts/verify-crochets-git.sh` §6 bis (rouge avant : 7 anomalies sur 27 ;
vert après : 27 vérifications, aucune anomalie). Sur les 40 derniers commits à migration, 19 auraient été refusés : les migrations de fonctions sans effet de types
devront porter le marqueur.

### INC-166 — `administration-workflows.spec.ts` expire dans sa purge de champs, et c'est PRÉEXISTANT

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** anomalie de **harnais**, étrangère à `CRM-081` tranche 2 e, et établie comme telle par
une **ligne de base** au sens du §2.4 de `docs/CloudWorker.md` plutôt que supposée.

**Mesure, 2026-08-19, campagne de fin de session :**

```
npm run e2e:ui  =>  440 passed, 3 failed
  administration-workflows.spec.ts:1116 « les deux gestes se mènent au clavier seul »
    Test timeout of 30000ms exceeded.
    Error: apiRequestContext.get: Target page, context or browser has been closed
      at purgerChamps (e2e/ui/administration-workflows.spec.ts:681)
```

Les deux autres échecs étaient **imputables à la tranche** — le compte de refus `401` de l'inbox,
révisé dans `manuel.spec.ts` et `coquille.spec.ts` avec son motif — et sont corrigés. Celui-ci ne
l'est pas.

**La ligne de base, EXÉCUTÉE et non supposée :**

```
git checkout a6bed51 -- webapp/ e2e/      # le code d'AVANT la session
npx playwright test … -g "les deux gestes se mènent au clavier seul"
  => 1 failed, 1 passed   (le MÊME échec, au MÊME endroit)
git checkout HEAD -- webapp/ e2e/
```

L'anomalie est donc présente **des deux côtés** : elle est préexistante et ne s'explique pas par la
tranche. Le diff de la session ne touche d'ailleurs ni `form_fields`, ni `card_field_values`, ni
aucun écran d'administration — il est confiné à l'inbox, au module de sommeil de fil, au contrat de
types et à la documentation.

**Ce que la mesure dit du défaut :** l'échec tombe dans `purgerChamps`, une fonction de **nettoyage**
qui lit puis supprime les champs de preuve un par un. Le scénario expire à trente secondes pendant
cette purge, et le message `Target page … has been closed` est la **conséquence** de l'expiration,
non sa cause : le contexte est fermé par Playwright quand le test rend la main. Le geste éprouvé,
lui, s'est déroulé — c'est la remise en état qui n'a pas tenu dans le budget.

**Ce qui reste à trancher, et pourquoi cette session ne le tranche pas :** deux réponses sont
défendables — purger en **une** requête `in.(…)` au lieu d'une boucle de suppressions séquentielles,
ou porter le budget de ce scénario au-delà de trente secondes —, et la première change un fichier de
preuve qui n'appartient pas à cette unité (`CLAUDE.md` §13). Le comportement est laissé **inchangé**.

**REMESURÉ le 2026-08-19 par `CRM-083` tranche 2b-1, et la mesure APPREND quelque chose de neuf :
ce scénario est à la LIMITE de son budget, il ne le dépasse pas franchement.** Quatre exécutions,
deux de chaque côté du `git checkout` de la ligne de base :

```
arbre courant   =>  34,6 s  puis  35,2 s   (échec)
ligne de base   =>  29,3 s  puis  34,8 s  puis  36,0 s   (un succès, deux échecs)
```

Le premier passage de la ligne de base, à **29,3 s**, avait laissé croire un instant à une
régression : il est en réalité le seul des cinq à être passé sous les trente secondes. L'anomalie
est donc bien présente des deux côtés, et l'écart entre un verdict vert et un verdict rouge tient
ici à **moins d'une seconde de charge de la machine** — ce qui explique qu'une session le voie et
que la suivante ne le voie pas. C'est un argument de plus en faveur de la première des deux
réponses ci-dessus : porter le budget déplacerait la limite sans supprimer la boucle qui l'atteint.
Le comportement reste **inchangé**, et l'arbitrage reste dû.

**REMESURÉ le 2026-08-25 par la décision 509, et la limite a CESSÉ D'ÊTRE FRANCHISSABLE.** Là où
INC-174 mesurait « rejoué seul : 2 passés, 29,8 s », ce scénario échoue désormais **aussi bien seul
qu'en campagne**, sur une base fraîchement remigrée et reseedée dont le contrat est vérifié —
`form_fields` avec `key like 'e2e-wf-%'` : **zéro** résiduel, neuf champs au workflow par défaut,
aucun track `cree-par-admin` laissé. Trois exécutions : campagne complète `592 passés, 1 échec` ;
la suite entière seule `69 passés, 1 échec` ; le seul scénario, `36,0 s`. La **ligne de base du
§2.4** a été rejouée sur ce seul scénario — les trois fichiers de la décision 509 ramenés à leur
état d'avant, `npm run build` refait —, et l'échec est **présent des deux côtés**. Il n'est donc pas
imputable à cette session, dont le diff ne touche aucun écran d'administration.

Ce que la mesure ajoute : les trente secondes ne sont plus « atteintes de justesse » mais dépassées
de six, ce qui retire à l'option « porter le budget » le peu qu'il lui restait et désigne la boucle
de `purgerChamps` comme la seule réponse tenable. L'arbitrage reste dû, et le comportement
**inchangé** : le fichier appartient à `CRM-076`.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Même scénario qu'INC-174 : **décision 698** (2026-10-25), `test.setTimeout(120_000)` sur les trois scénarios de saisie au clavier de `e2e/ui/administration-workflows.spec.ts` (lignes 305, 550, 886) ; le délai est celui du serveur de la configuration, aucune assertion n'est relâchée.

## Consigné le 2026-08-24 — une intermittence de campagne, étrangère à `CRM-062` tranche 1

### INC-205 — le classement automatique d'`ingestion.spec.ts` rend un verdict intermittent en campagne

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Statut : ouvert.** Constaté pendant la campagne de fin de session de `CRM-062` tranche 1.
**Étranger à l'unité, et le rejeu a été EXÉCUTÉ, non supposé.**

**Ce qui est mesuré.** La campagne de messagerie rend, au premier passage :

```
1 failed
  [mail] › e2e/mail/ingestion.spec.ts:223:2 › un email adressé à l'adresse d'une card
                                              y est classé automatiquement
41 passed (1.4m)
```

Le scénario rejoué **seul** immédiatement après : **3 passés** en 6,3 s. La **campagne de messagerie
entière** rejouée ensuite : **42 passés, aucun échec**. L'intermittence est donc confirmée dans les
deux sens, comme pour INC-128 et INC-172.

**Pourquoi elle n'est pas imputable à cette unité, et ce n'est pas une supposition de portée.**
`CRM-062` tranche 1 ajoute une fonction SQL **en lecture seule** (`public.cards_figees()`), extrait
trois fonctions pures de `board.ts` vers `carte-figee.ts` sans changer un caractère de leur
comportement, et ajoute trois suites de preuves. Aucun de ces fichiers n'est lu par `mail-sync`, par
la relève IMAP, ni par `classer_message_automatiquement` — vérifié fichier par fichier. Une
extraction de module d'interface ne peut pas rendre un classement de messagerie intermittent.

**Ce que l'échec dit, et il est plus précis que « flake ».** L'assertion qui tombe porte sur le
**classement** d'un message qui vient d'être envoyé, exactement comme l'observation ajoutée à
INC-172 le 2026-08-20 : « ce n'est pas l'arborescence renommée qui est fausse, c'est le classement
du message envoyé », donc une relève qui n'a pas encore vu le message au moment de l'assertion.
INC-205 est une **troisième occurrence** du même motif, sur une troisième preuve, et elle renforce
la même mesure manquante : instrumenter le délai réel entre l'envoi et le classement sur une
exécution où l'échec se produit. Tant que cette mesure n'est pas faite, l'attente ne doit pas être
« relevée » au jugé — `CLAUDE.md` §18 proscrit la temporisation arbitraire, et allonger un délai
sans connaître celui qu'on attend en est une.

**Non corrigé par cette session** : le scénario relève de la messagerie, et l'unité de la session
était `CRM-062` tranche 1 (`CLAUDE.md` §13, `docs/CloudWorker.md` §3.1).

**QUATRIÈME ET CINQUIÈME OCCURRENCES, LE 2026-08-24, SUR UNE QUATRIÈME PREUVE** — session
`CRM-062` tranche 2. `e2e/mail/dossiers.spec.ts` rejoint la famille, et la mesure est plus parlante
que les précédentes parce que **quatre campagnes complètes ont été enchaînées** :

| Passage | Verdict |
|---|---|
| 1 | **1 échec** — `dossiers.spec.ts:212` « un message classé crée son arborescence, y est COPIÉ, et reste dans INBOX » |
| 2 | **1 échec** — `dossiers.spec.ts:276` « renommer un TRACK renomme son dossier et emporte ses enfants », soit **un test DIFFÉRENT du même fichier** |
| 3 | **42 passés** |
| 4 | **42 passés** |

Chacun des deux scénarios, rejoué **seul**, passe : `2 passés` en 7,8 s.

**CE QUE CE RELEVÉ ÉTABLIT, ET IL VAUT MIEUX QU'UNE LIGNE DE BASE PAR `git stash`.** Une régression
introduite par un changement est **déterministe** : elle tombe sur le même scénario à chaque
passage. Ici, deux passages consécutifs tombent sur **deux scénarios différents**, puis deux
passages n'en font tomber aucun, sans qu'une seule ligne du dépôt ait bougé entre les quatre. La
cause est donc dans l'**ordonnancement de la campagne**, non dans le diff de la session — dont la
tranche 2 n'ajoute qu'une fonction SQL privée, un job quotidien et une quinzième valeur au
`card_events_type_check`, qu'aucun chemin de `mail-sync` ne lit.

Cette occurrence **renforce la mesure manquante** déjà nommée ci-dessus, et en précise la cible :
elle ne concerne pas un scénario en particulier mais **`e2e/mail/` pris comme campagne**. Tant que
le délai réel entre l'action et son effet observable n'est pas instrumenté sur une exécution où
l'échec se produit, aucune attente ne doit être relevée au jugé.

**Non corrigé par cette session non plus** : l'unité était `CRM-062` tranche 2.

**SEPTIÈME OCCURRENCE, LE 2026-08-29** — session `CRM-084` tranche 4. Le relevé est le même à la
ligne près, et c'est ce qui en fait une occurrence et non un fait neuf :

| Passage | Verdict |
|---|---|
| campagne 1 | **1 échec, 41 passés** — `dossiers.spec.ts:276` « renommer un TRACK renomme son dossier et emporte ses enfants » |
| le scénario SEUL | **1 passé** en 3,7 s (son fichier entier : 3 passés en 10,8 s) |
| campagne 2, même commit | **42 passés** |

**La ligne de base par `git stash` n'a PAS été exécutée, et c'est délibéré** — le §2.4 de
`docs/CloudWorker.md` demande d'établir une ligne de base avant de conclure à une régression, et le
relevé ci-dessus est plus concluant qu'elle : une régression est **déterministe**, et celle-ci
disparaît sur le même commit, sans qu'une ligne du dépôt ne bouge. Le diff de la session n'ajoute
qu'une colonne à `public.budgets`, un champ de formulaire et une teinte de cellule ; **aucun chemin
de `mail-sync`, aucun dossier IMAP, aucun renommage de track** n'y figure.

**Non corrigé par cette session non plus** : l'unité était `CRM-084` tranche 4, et corriger
l'ordonnancement de `e2e/mail/` reviendrait à solder une autre unité (`CLAUDE.md` §13).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). Le scénario nommé (`dossiers.spec.ts` « renommer un TRACK ») n'existe plus ; `ingestion.spec.ts` est jugé sur l'état (ligne 176). Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.


## Consigné le 2026-08-19 — un constat d'environnement, étranger à `CRM-081` tranche 2 f

### INC-167 — le stockage objet refuse la clé d'accès, et trois preuves de pièces jointes en meurent

**CLOSE le 2026-11-25** — même cause qu'INC-136 : INC-197 close (décision 497) ; les trois preuves de pièces jointes vertes aux campagnes suivantes (tri de la session dd).

**Statut : ouvert.** Constaté pendant la campagne de fin de session de `CRM-081` tranche 2 f.
**Préexistant et étranger à l'unité, ligne de base EXÉCUTÉE.**

**Ce qui est mesuré.** Trois preuves rougissent, et toutes trois sur des **pièces jointes** :

```
e2e/api/inbox.spec.ts:159   « clean se télécharge, infected, pending et skipped non »
  => {"statusCode":"403","error":"The Access Key Id you provided does not exist in our
      records.","message":"InvalidAccessKeyId"}
     expect([200, 201]).toContain(400)   — le dépôt de la pièce de preuve REND 400

e2e/mail/ingestion.spec.ts:143  « le message est ingéré, sa pièce infectée détectée »
  => premiere['messages_new'] === undefined ; la relève rend 502
     journal mail-sync : {"event":"inbound_poll_write_failed"}

e2e/mail/mail-sync.spec.ts:220  « chaque ligne est un JSON borné, sans secret ni avertissement »
  => conséquence des lignes ERROR que le précédent vient d'écrire
```

**La cause est UNE, et elle est hors du produit** : le service de stockage refuse la clé d'accès
qu'on lui présente (`InvalidAccessKeyId`). Une preuve qui ne peut pas **déposer** une pièce ne peut
ni la télécharger, ni la faire analyser ; et une relève dont l'écriture de pièce échoue rend `502`
avec sa ligne `ERROR`, que la troisième preuve compte comme un avertissement. Les deux dernières
sont donc des **conséquences** de la première, non trois défauts distincts.

**La ligne de base, EXÉCUTÉE et non supposée** (`docs/CloudWorker.md` §2.4) :

```

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Même cause qu'INC-136 : INC-197 (close, **décision 497**). Les trois preuves de pièces jointes ont rendu vert aux campagnes suivantes (`docs/JOURNAL.md` ligne 20147, « 42 passés, aucun échec »).
# mail-sync reconstruit SANS la ligne du §16.16.2, puis :
npx playwright test --config e2e/playwright.config.ts --project=mail ingestion
  => 1 failed, 2 passed   (le MÊME échec, au MÊME endroit, au MÊME message)
# puis la ligne restaurée, image reconstruite, service sain
```

L'anomalie est donc présente **des deux côtés** : elle est préexistante et ne s'explique pas par la
tranche. Le diff de la session ne touche d'ailleurs ni le stockage, ni les pièces jointes, ni
l'antivirus — il est confiné au groupement de l'inbox, à la charge d'insertion d'un message, au seed
et à la documentation. Les deux scénarios d'ingestion qui ne portent **pas** de pièce jointe
passent, dont celui du classement automatique, qui emprunte pourtant le chemin d'écriture modifié.

**Ce qui reste à trancher, et pourquoi cette session ne le tranche pas :** la clé d'accès du
stockage est une donnée d'**environnement**, posée hors du dépôt. Deux réponses sont défendables —
régénérer les identifiants du service de stockage dans l'environnement de développement, ou faire
que la relève distingue un échec d'écriture de PIÈCE d'un échec d'écriture de MESSAGE, de sorte
qu'un stockage indisponible ne fasse plus perdre le message lui-même. La seconde est un changement
de comportement du sous-système de messagerie, étranger à `CRM-081` (`CLAUDE.md` §13). Le
comportement est laissé **inchangé**, et l'arbitrage revient au responsable.

### INC-169 — un lien d'objectif détruit pour de bon ne se distingue pas d'un bloc jamais lié

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** point de spécification **impossible à tenir tel qu'il est écrit**, relevé en livrant la
tranche 1 de `CRM-083` et laissé **inchangé** conformément au `CLAUDE.md` §5.

**Ce que la spécification demande.** `docs/SPEC-goals.md` §5.4 :

| État | Rendu |
|---|---|
| Bloc lié à un channel **supprimé** (`channel_id` devenu nul) | le bloc est rendu sans pilule, et une mention « lien perdu » invite à en reposer un |

**Ce qui rend cet état indétectable.** Le §2.2 pose `on delete set null` sur `goal_blocks.channel_id`.
Une destruction réelle de la ligne `channels` remet donc la colonne à `null`, et **le bloc devient
alors, octet pour octet, un bloc qui n'a jamais été lié** : aucune colonne, aucun horodatage, aucune
trace ne les sépare. L'écran ne peut pas lever la mention sans la lever aussi pour les trois blocs
libres du seed, ce qui serait un mensonge.

**Ce que la tranche 1 fait à la place, et c'est mesuré.** `app.can_read_channel` (migration `0010`)
**ne regarde pas `deleted_at`** : un channel parti à la corbeille reste lisible, son bloc reste donc
rendu, et sa destination n'est plus atteignable par la navigation. C'est cet état-là — le seul qui
soit **détectable** — que l'écran rend « lien perdu », le §2.2 nommant d'ailleurs exactement ce
scénario (« un channel mis à la corbeille ne fait pas disparaître un objectif »). La destruction
définitive, elle, reste invisible.

**Ce qu'il faudrait pour tenir la lettre du §5.4**, et pourquoi ce n'est pas fait ici : conserver la
trace du lien rompu — une colonne `channel_lost_at`, ou un `channel_id` conservé sans clé étrangère
—, ce qui est un changement de **modèle** et relève de `CRM-082`, close, et non de l'écran.

**Statut :** **fermé le 2026-10-25 par l'arbitrage du responsable** (`docs/JOURNAL.md` décision 709) : le
comportement livré devient la règle — « lien perdu » pour un channel mis à la corbeille ; après une destruction
définitive, le bloc redevient libre, sans mention. `docs/SPEC-goals.md` §5.4 est réécrit en ce sens ; aucun code ni
migration ne change. Le comportement reste écrit dans `webapp/src/lib/objectifs.ts` et éprouvé par `objectifs.test.ts`.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Arbitrée par le responsable : **décision 510** (`docs/ARBITRAGES.md:208`) puis **décision 709** (`8f490322`) — « lien perdu » vaut pour un channel à la corbeille, et l'écran ne prétend plus un lien jamais posé.

## Consigné le 2026-08-19 — une contradiction entre deux documents, relevée par `CRM-083` tranche 2a

### INC-171 — `goals.block.resize` est une clé morte, et `i18n.test.ts` est rouge

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** défaut **préexistant à cette session**, relevé en rejouant les preuves après un rebase
et laissé **inchangé** conformément au `CLAUDE.md` §5 — il appartient à un changement livré par une
autre session, encore possiblement en cours.

**Ce qui est mesuré.** Sur `main`, `npm run test:unit` rend **1 échec sur 1818** :

```
FAIL  src/i18n/i18n.test.ts > dictionnaire > ne contient aucune clé morte
expected [ 'goals.block.resize' ] to deeply equal []
```

`webapp/src/i18n/fr.ts:481` déclare `'goals.block.resize': 'Redimensionner {titre}'`, qu'aucun
composant n'emploie.

**LA LIGNE DE BASE A ÉTÉ EXÉCUTÉE** (`docs/CloudWorker.md` §2.4), sur **cette preuve seule** : le
même échec tombe à l'identique sur `c1cd427` — « Objectifs : poser, déplacer et redimensionner un
bloc au canevas (CRM-083 tranche 2a) » —, commit d'une session **parallèle** livré pendant
celle-ci. Il ne vient donc pas du changement de cette session, qui ne touche pas à cette clé.

**Pourquoi il n'est pas corrigé ici.** La clé décrit un geste — redimensionner un bloc — que la
session voisine est en train de livrer ; la retirer prendrait le risque de défaire un travail encore
en cours. Deux issues sont possibles et l'une ou l'autre suffira : la session voisine emploie la clé
dans son écran, ou elle la retire.

**Statut : FERMÉ le 2026-08-19, par la session qui l'avait laissée.** C'est la deuxième des deux
issues que l'entrée ci-dessus prévoyait : la clé a été **retirée**, et non employée. Le geste de
redimensionnement existe bien, mais sa poignée est une affordance de SOURIS — `aria-hidden`, hors
du parcours de tabulation, le clavier disposant du geste complet par `Alt` + flèches
(`docs/DESIGN_SYSTEM.md` §5.29) —, si bien qu'elle ne porte aucun nom accessible et n'a pas de
libellé à traduire. La clé était donc morte pour de bon. MESURÉ après retrait : `i18n.test.ts` rend
**202 tests verts**, et la campagne complète de la session **1850 tests unitaires** sans échec.

Cette entrée est conservée plutôt qu'effacée : elle documente un croisement réel entre deux sessions
travaillant la même unité, et le fait que la ligne de base a été correctement établie de part et
d'autre.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La clé `goals.block.resize` n'existe plus dans `webapp/src/i18n/fr.ts` : retirée par la tranche 2a (`9192caa4`).

### INC-172 — `dossiers.spec.ts` échoue APRÈS une campagne d'interface complète, et passe seule

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** constat **étranger à l'unité** de la session (`CRM-083` tranche 2b-2c), consigné sans
correction (`CLAUDE.md` §5, `docs/CloudWorker.md` §3.1). Aucune ligne du changement ne touche la
messagerie, les dossiers IMAP ni les tracks.

**Ce qui est mesuré, le 2026-08-19.** Enchaînés dans cet ordre, `npm run e2e:ui` (**476 passés**),
puis `scripts/verify-objectifs.sh` (**46 contrôles, aucune anomalie**), puis `npm run e2e:mail` :

```
1 failed
  [mail] › e2e/mail/dossiers.spec.ts:276:2 › renommer un TRACK renomme son dossier et emporte ses enfants
41 passed (1.4m)
```

**Rejoué SEUL immédiatement après, sur la même pile et sans reseed** : `2 passés` en 8,4 s, dont le
scénario en cause.

**L'hypothèse, et ce qui la soutient.** La campagne d'interface exécute les scénarios
d'administration de l'arborescence, qui **renomment des tracks**. Le renommage d'un track renomme
son dossier IMAP — c'est précisément le contrat que ce scénario de messagerie vérifie —, si bien que
l'état laissé par la campagne d'interface peut ne plus être celui que le scénario attend. Ce n'est
pas établi : ni la cause exacte, ni l'ordre précis des scénarios responsables n'ont été isolés, la
session ayant préféré consigner plutôt que d'ouvrir une investigation qui ne lui appartient pas.

**Ce qu'il faut en retenir pour lire une campagne.** Un échec de `dossiers.spec.ts` **dans une
campagne complète** ne dit rien tant qu'il n'a pas été rejoué **seul**. La suite de messagerie
suppose un état de dossiers que la suite d'interface modifie ; tant que ce couplage n'est pas
tranché, l'ordre des suites fait partie du résultat.

**Arbitrage attendu.** Deux issues, et le responsable tranche : ou bien la suite de messagerie
**reseede** ce qu'elle exige avant de mesurer, ou bien la campagne complète **applique le seed**
entre la suite d'interface et celle de messagerie. La première rend la suite indépendante de son
ordre ; la seconde garde les suites telles quelles et déplace la contrainte dans le protocole de
campagne.

**Observation ajoutée le 2026-08-20 par la session `CRM-080` tranche 3 — LE COUPLAGE N'EST PAS
CELUI QU'ON CROYAIT.** L'entrée attribuait l'échec à l'état laissé par `npm run e2e:ui`. Or la
campagne de cette session a rencontré **le même échec, sur le même scénario, ligne 276**, alors que
`npm run e2e:ui` **n'avait pas encore été exécuté** — l'ordre était `test:sql`, `e2e:api`, puis
`e2e:mail` :

```
1 failed
  [mail] › e2e/mail/dossiers.spec.ts:276:2 › renommer un TRACK renomme son dossier et emporte ses enfants
    expect(relever(compte.id)['filed']).toBeGreaterThanOrEqual(1)
    Expected: >= 1   Received: 0
41 passed (1.4m)
```

Rejoué **seul** immédiatement après : `2 passés` en 9,5 s. Puis la **campagne de messagerie
entière** rejouée : **42 passés, aucun échec**. L'intermittence est donc confirmée dans les deux
sens, et sur une pile où la suite d'interface n'était pas passée.

**Ce que cela change pour l'arbitrage.** L'hypothèse « l'interface renomme des tracks et laisse un
état » ne suffit plus : `e2e:api` seul suffit à produire l'échec, ou bien l'échec ne dépend
d'aucune suite antérieure. L'assertion qui tombe est en outre plus précise que l'entrée ne le
disait : ce n'est pas l'arborescence renommée qui est fausse, c'est le **classement du message
envoyé** qui rend `filed = 0` — donc une relève qui n'a pas encore vu le message au moment de
l'assertion. Cela déplace le soupçon vers une **attente insuffisante entre l'envoi et la relève**,
et non vers un état de dossiers hérité. La mesure qui manque reste la même : instrumenter le délai
réel entre l'envoi et le classement sur une exécution où l'échec se produit.

**Non corrigé par cette session** : le scénario relève de la messagerie, et l'unité de la session
était `CRM-080` tranche 3 (`CLAUDE.md` §13).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). L'hypothèse de l'entrée (l'interface renomme des tracks) n'était pas la cause : l'observation de `CRM-080` la corrigeait déjà, et la cause était une relève qui n'avait pas encore vu le message. Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.

## Consigné le 2026-08-19 — un manque de spécification relevé par `CRM-084` tranche 2

## Consigné le 2026-08-19 — un échec de campagne non reproductible, étranger à `CRM-084` tranche 2

### INC-174 — `administration-workflows.spec.ts` § « les deux gestes se mènent au clavier seul » échoue DANS une campagne complète, et passe seul

**CLOSE le 2026-10-25 — décision 698.** Cause mesurée : le scénario passe en 31,5 s pour une borne de 30 s ; son contrat (atteindre une case par `Tab`, deux fois) est simplement long. Issue retenue : la n° 1 ci-dessous, un `test.slow()` motivé dans le fichier ; la n° 2 est écartée (preuve rendue dépendante du point de départ du focus).

**Ce qui est mesuré.** Campagne complète du 2026-08-19, session `CRM-084` tranche 2 :

```
1 failed
  [ui] › e2e/ui/administration-workflows.spec.ts:1116:2 › la grille champ × étape sur la vraie
        base (§7 bis.11) › les deux gestes se mènent au clavier seul
493 passed (18.1m)
```

**Rejoué SEUL immédiatement après, sur la même pile et sans reseed** : `2 passés` en 50,2 s, dont le
scénario en cause — 29,8 s à lui seul.

**Pourquoi il n'est PAS imputable au changement de la session.** Le diff de cette tranche touche
`webapp/src/lib/budgets.ts`, `webapp/src/app/BlocBudgetsTrack.tsx`, les traductions, et ajoute une
section à `webapp/src/app/AdministrationArborescence.tsx` — l'écran `/reglages/arborescence`. Le
scénario en échec parcourt `/reglages/workflows`, où aucun de ces modules n'est monté. Aucun chemin
de code n'est partagé, et le compte total de la suite d'interface est cohérent : 482 la veille,
plus les 12 scénarios de cette tranche, soit 494 — dont 493 passés et un échec.

**Ce qui n'est PAS établi.** La cause exacte. Le scénario est un parcours clavier long, qui avance
son focus par `Tab` sur une grille champ × étape ; 29,8 s isolé le place près des bornes d'attente
de Playwright, et une campagne de dix-huit minutes n'offre pas la même machine qu'une exécution
seule. C'est une HYPOTHÈSE, pas une mesure : ni le seuil, ni le pas de la boucle en cause n'ont été
isolés, la session ayant préféré consigner plutôt qu'ouvrir une investigation qui ne lui appartient
pas. `docs/CloudWorker.md` §4.3 interdit par ailleurs de rester en boucle sur une anomalie étrangère
à son unité.

**Ce qu'il faut en retenir pour lire une campagne.** C'est le second couplage de ce genre après
INC-172 : un échec isolé d'un parcours clavier long **dans une campagne complète** ne dit rien tant
qu'il n'a pas été rejoué **seul**. Le trancher demande de savoir si le scénario dépend d'un budget
de temps que la campagne lui retire.

**Arbitrage attendu.** Deux issues, et le responsable tranche : ou bien ce scénario reçoit un
`test.slow()` explicite, avec son motif écrit dans le fichier — ce qui NOMME sa durée au lieu de la
subir —, ou bien sa boucle de `Tab` est bornée par un compteur plus serré, ce qui la rendrait
insensible à la charge. Aucune des deux ne doit être prise pour verdir une preuve : le scénario
mesure un contrat réel, et il passe.

**MESURE COMPLÉMENTAIRE, 2026-08-19, décision 474 — l'anomalie NE S'EST PAS REPRODUITE.** La
campagne complète de la session `CRM-085` tranche 2, exécutée sur la même pile, rend
`516 passed (15.7m)` **sans aucun échec** — soit les 494 scénarios de la veille plus les 22 de cette
tranche. Le scénario en cause est donc passé DANS une campagne complète, ce qui **renforce
l'hypothèse du budget de temps** — la campagne a duré 15,7 min contre 18,1 — et **écarte** celle d'un
défaut déterministe du parcours. Cela ne le tranche pas : une anomalie sensible à la charge est par
construction intermittente, et son absence sur une exécution ne prouve rien de plus que sa présence
sur la précédente. L'entrée reste ouverte, et l'arbitrage ci-dessus reste attendu.


## INC-175 — `scripts/verify-preuves-refus.sh` porte deux compteurs PÉRIMÉS, et sa dérive précède `CRM-085`

**Ouvert le 2026-08-19, décision 473. Étranger à l'unité de la session, laissé INCHANGÉ.**

**Ce qui est mesuré.** Le harnais rend `27 contrôles, 3 anomalie(s)`, dont deux sont des compteurs
en dur qui ne suivent plus l'état du dépôt :

```
ECHEC  plan attendu 55, obtenu « 58 »
ECHEC  66 politiques attendues, 103 relevées
```

`ASSERTIONS_ATTENDUES=55` (ligne 73) et le littéral `66` (lignes 244 à 247) sont comparés au plan de
`supabase/tests/0016_preuves_refus.test.sql` et au recensement de `pg_policies`.

**LA DÉRIVE EST ANTÉRIEURE À CETTE SESSION, ET C'EST ÉTABLI PAR LA LIGNE DE BASE, non supposé.** À
`HEAD~8` — l'état laissé par la décision 472, avant tout commit de `CRM-085` — la suite portait déjà
`select plan(57)` et recensait déjà **99** politiques :

```
git show HEAD~8:supabase/tests/0016_preuves_refus.test.sql
  40:  select plan(57);
  156: 99,
```

Le harnais était donc DÉJÀ rouge sur ces deux contrôles avant `CRM-085`, qui n'a fait que porter 57
à 58 et 99 à 103. Les écarts de 55 à 57 et de 66 à 99 appartiennent aux unités qui ont livré des
politiques sans étendre ce harnais — au moins `CRM-054`, `CRM-060`, `CRM-078`, `CRM-081`, `CRM-082`
et `CRM-084`, dont chacune a révisé le recensement pgTAP sans révisier son harnais.

**Ce qui n'est PAS en cause.** La suite pgTAP elle-même est verte et son recensement est à jour :
`CRM-084` l'avait révisé de 91 à 99, `CRM-085` de 99 à 103, chaque fois avec l'inventaire NOMINAL
étendu en même temps que le compte. La règle qu'ils gardent — « une politique ajoutée sans que la
suite soit étendue fait échouer ce compte » — fonctionne. C'est son MIROIR dans le harnais qui a
cessé d'être entretenu.

**Pourquoi le comportement est laissé inchangé.** Porter `55` à `58` et `66` à `103` verdirait le
harnais en un geste, et c'est précisément ce qui rend ce geste suspect : il effacerait la preuve que
ce harnais est resté sans surveillance sur au moins six unités, et il arbitrerait à la place du
responsable que ces deux compteurs doivent SUIVRE le recensement pgTAP plutôt que d'être supprimés
comme redondants avec lui. `docs/CloudWorker.md` §3.1 interdit de corriger au passage un défaut
étranger à son unité.

**Arbitrage attendu.** Trois issues, et le responsable tranche : (1) les deux compteurs sont
RECALÉS et une garde est posée pour qu'une prochaine unité ne puisse plus les oublier — par exemple
en les LISANT dans la suite pgTAP au lieu de les redéclarer ; (2) ils sont SUPPRIMÉS du harnais
comme redondants avec le recensement pgTAP, qui les porte déjà avec son inventaire nominal ; (3) ils
sont conservés en l'état et le harnais est réputé rouge jusqu'à une reprise transverse des harnais
(lot I+J du plan de solde).

## INC-176 — `formaterMontant` est DUPLIQUÉ à l'identique dans `Board.tsx` et `ListeCards.tsx`

**Ouvert le 2026-08-19, décision 475. Étranger à l'unité de la session, laissé INCHANGÉ.**

**Ce qui est mesuré.** La même fonction, avec le même corps et le même commentaire de doctrine, est
déclarée deux fois :

```
webapp/src/app/Board.tsx:114       function formaterMontant(montant: number, devise: string): string
webapp/src/app/ListeCards.tsx:98   function formaterMontant(montant: number, devise: string): string
```

Les deux délèguent à `Intl.NumberFormat('fr-FR', { style: 'currency', … })` et retombent sur le même
repli lorsque la devise est inconnue du navigateur. Aucune n'est exportée, si bien qu'un troisième
appelant n'a d'autre choix que d'en écrire une troisième copie.

**Ce que la session a fait, et ce qu'elle n'a pas fait.** `CRM-086` avait besoin de ce formatage
pour les étiquettes de l'histogramme. Plutôt que de produire une TROISIÈME copie, la fonction est
déclarée une fois dans `webapp/src/app/HistogrammeCouts.tsx` et **exportée**, de sorte que les deux
écrans de coûts qui restent à livrer — le détail d'un budget (§4.3) et le cumul du workspace (§4.5)
— la réemploient au lieu de la recopier. Les copies de `Board.tsx` et de `ListeCards.tsx` sont
laissées **strictement inchangées** : `docs/CloudWorker.md` §3.1 interdit de corriger au passage un
défaut étranger à son unité, et remplacer deux fonctions privées par un import toucherait deux
écrans que `CRM-086` ne concerne pas, en obligeant à rejouer leurs preuves pour un gain purement
structurel.

**Pourquoi ce n'est pas un défaut anodin.** Le repli sur devise inconnue est une règle de
comportement, pas un détail : une devise que le navigateur ne connaît pas ne doit pas faire tomber
l'écran. Trois copies, c'est trois endroits où cette règle peut diverger sans qu'aucune preuve ne
s'en aperçoive, chacune étant testée — quand elle l'est — à travers l'écran qui la porte.

**Arbitrage attendu.** Deux issues, et le responsable tranche : (1) la fonction descend dans un
module partagé — `webapp/src/lib/montants.ts` ou l'équivalent —, les trois appelants l'importent, et
elle reçoit ses propres tests unitaires, y compris celui du repli ; (2) la duplication est assumée
comme un coût acceptable de l'indépendance des écrans, et l'entrée est close sans changement.

## Consigné le 2026-08-19 — un constat de MÉTHODE, relevé pendant `CRM-086` tranche 3

### INC-177 — `npm run test:sql` et `npm run e2e:ui` partagent UNE base, et les lancer ensemble rend un verdict qui ne dit rien

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ce qui est mesuré.** Décision 476. `npm run test:sql` a été lancé **pendant** que
`npm run e2e:ui` tournait, sur la même pile de développement. Verdict rendu :

```
49 fichiers, 5 en échec.
  0013_move_card.test.sql                    — 1 assertion en échec sur 82
  0021_transition_required_fields.test.sql   — 1 assertion en échec sur 88
  0037_versionnement_workflows.test.sql      — 1 assertion en échec sur 31
  0040_restauration_version_workflow.test.sql — 2 assertions en échec sur 30
  0041_comparaison_copie_source.test.sql     — 6 assertions en échec sur 28
```

**Pourquoi ce verdict n'est PAS une mesure du dépôt.** Les cinq fichiers en échec portent tous sur
`move_card`, les exigences de transition, le versionnement, la restauration et la comparaison de
workflows — c'est-à-dire exactement les objets que `e2e/ui/administration-workflows.spec.ts` crée,
modifie, archive et restaure **au même instant**, sur la **même** base. Les deux harnais n'ont
aucun cloisonnement : ni base séparée, ni transaction, ni verrou. Le diff de la session, lui, ne
touche **aucun** `.sql`, aucune migration, aucun script — `git diff <base>..HEAD --stat --
supabase/ scripts/` rend une sortie vide.

**LA CONTRE-ÉPREUVE A ÉTÉ FAITE, ET ELLE TRANCHE.** `npm run test:sql` rejoué **seul**, la
campagne terminée, sur la même pile et sans reseed :

```
49 fichiers, 2464 assertions, aucune anomalie.
```

Les cinq échecs ci-dessus étaient donc **entièrement** provoqués par l'exécution concurrente. Aucun
n'est une régression, aucun n'est une anomalie préexistante : le premier verdict ne mesurait rien
d'autre que la collision.

**Ce qu'il faut en retenir pour lire une campagne.** C'est un piège de méthode, et il est
silencieux : rien dans le dépôt ne signale que ces deux commandes se disputent une ressource, et
`docs/CloudWorker.md` §4.3 les énumère sur la même ligne, ce qui invite à les paralléliser pour
tenir le budget de temps. **Elles doivent être exécutées l'une après l'autre.** Une session qui
les mène de front lira des échecs qu'elle a elle-même provoqués, et pourra les attribuer à son
propre code — exactement le défaut que le §2.4 existe pour prévenir, sous une forme que la ligne
de base par `git stash` ne rattrape pas : le code est identique des deux côtés, c'est l'ÉTAT qui
diverge.

**Arbitrage attendu.** Deux issues, et le responsable tranche : (1) `docs/CloudWorker.md` §4.3 et
le `README.md` nomment explicitement que les preuves de base et les preuves d'interface ne se
lancent jamais en parallèle ; (2) `scripts/run-sql-tests.sh` pose un garde-fou — un verrou
consultatif PostgreSQL, ou le refus de démarrer si un serveur d'aperçu écoute sur 4173 — qui rend
le piège impossible plutôt que documenté.

**SECONDE FORME DU MÊME PIÈGE, MESURÉE DANS LA MÊME SESSION, ET CELLE-CI EST PIRE.**
`npm run build` a été lancé pendant que la campagne d'interface tournait, pour vérifier une classe
CSS. Or `e2e/playwright.config.ts` **reconstruit `webapp/dist` au démarrage, avec les variables
`VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY`**, puis le sert par `vite preview` — son en-tête le
dit : « une preuve obtenue sur un `dist` périmé ne prouverait rien ». Un `npm run build` nu écrase
ce répertoire **sans** ces variables. À partir de cet instant, la campagne a servi une application
qui n'avait plus d'adresse d'API, et tous ses scénarios suivants ont rendu :

```
Configuration incomplète
L'application n'a pas reçu l'adresse de l'API ou sa clé publique.
```

Quatre échecs de `channels.spec.ts` ont été lus ainsi avant que la cause ne soit isolée. La
campagne a été **arrêtée et rejouée depuis le début**, sans rien toucher pendant son exécution.

**La règle est donc plus large que la première formulation.** Pendant qu'une campagne d'interface
tourne, on ne touche ni à la base, ni à `webapp/dist`, ni au port 4173. Une session qui vérifie
quoi que ce soit « pendant que ça tourne » n'accélère rien : elle invalide la campagne entière et
la fait recommencer.

**ARBITRÉE le 2026-11-25 (décision 990) — les deux issues sont retenues, et la seconde s'écrit comme un verrou de campagne.** Proposée par la
session `p2enjoy-crm-dd`, acceptée par la session de livraison avec trois réglages : refus d'emblée ; `scripts/verifier.sh`
n'est pas gardé (il ne touche que la production) ; le verrou vit **hors de l'arbre de travail**. Mécanisme : `docs/SPEC-test-harness.md`
§3.9. **Une campagne l'ouvre en une fois** : `scripts/lib/campagne.sh ouvrir -- <commande>` (jeton `CAMPAGNE_JETON` hérité par tous les
enfants) ; une commande gardée sans jeton refuse (code 75) tant qu'un verrou vivant existe. Mise en œuvre : `docs/BACKLOG.md`
« Correctif arbitré le 2026-11-25 — INC-177 ».
**MISE EN ŒUVRE LE 2026-11-25 : CLOSE.** `scripts/lib/campagne.sh`, gardes aux cinq sites, `scripts/verify-campagne.sh` (rouge avant : mécanisme absent ;
vert après : 33 contrôles, aucune anomalie, dont deux commandes gardées de front).

## Consigné le 2026-08-19 — un constat de rendu, étranger à `CRM-086`

### INC-178 — trois classes citées par des composants n'existent pas dans le CSS produit, et leur effet est perdu en silence

**CLOSE le 2026-11-25** — le contrôle `classes-css.mjs` rejoué sur un build neuf (521 classes) : aucune classe manquante (Lot A, `docs/BACKLOG.md`) ; il s'exécute au `prebuild` (INC-177).

*Relevé pendant `CRM-086` tranche 3, décision 476. Étranger à cette unité : aucun des cinq fichiers
en cause n'est touché par le changement de la session.*

**Ce qui est mesuré.** `node scripts/lib/classes-css.mjs webapp/src webapp/dist`, après
`npm run build` :

```
classes citées : 285
classes absentes du CSS produit : h-10 py-0.5 text-text-1
```

Elles sont citées ici :

| Classe | Fichier | Ce qui est perdu |
|---|---|---|
| `py-0.5` | `webapp/src/components/ui/Sommeil.tsx` (`CRM-081`), `webapp/src/app/BlocCoutsCard.tsx` (`CRM-085`) | le rembourrage vertical de la pastille et de la pilule — **aucun**, au lieu de 2 px |
| `h-10` | `webapp/src/app/EnTeteCard.tsx` (`CRM-040`) | la hauteur du champ de devise — elle retombe sur son contenu, sous la cible de 40 px du §8 |
| `text-text-1` | `webapp/src/app/ChampsContact.tsx` (`CRM-060`), `webapp/src/app/AdministrationWorkflows.tsx` (`CRM-076`) | la couleur du texte — le jeton s'appelle `--color-ink`, et `text-1` n'existe pas |

**Pourquoi c'est un défaut et pas une coquille.** `docs/DESIGN_SYSTEM.md` §11 le nomme exactement :
« une classe dont le jeton n'est pas déclaré n'est **pas engendrée du tout**, et en silence ».
L'échelle d'espacement est **close** — `0, 1, 2, 3, 4, 6, 8, 12` —, donc `0.5` n'existe pas ; la
hauteur `h-10` supposerait un `--spacing-10` que le thème ne déclare pas ; et la palette de texte ne
porte que `--color-text-2` et `--color-text-3`, le texte fort étant `--color-ink`. C'est la faute
qu'INC-158 a déjà consignée pour la jauge du canevas d'objectifs, et le §5.29 y répond : « une
mesure hors de l'échelle s'écrit en valeur arbitraire assumée (`h-[6px]`), jamais en fraction de
l'échelle ».

**Le cas de `h-10` est le plus sérieux.** Un champ de saisie dont la hauteur retombe sur son contenu
descend sous la cible interactive de 40 px que le §8 pose sans exception, et aucune preuve du dépôt
ne mesure la hauteur rendue de ce champ.

**Ce qui n'est PAS établi.** L'effet visible de chacune sur une capture. La session a mesuré
l'absence dans le CSS produit, pas le rendu ; les trois sont donc des défauts **certains dans le
code** et **non observés à l'écran**, faute d'appartenir à son unité (`docs/CloudWorker.md` §3.1 :
laisser le comportement inchangé plutôt que corriger au passage).

**LE HARNAIS LE DIT AUSSI, ET LA LIGNE DE BASE EST ÉTABLIE.** `scripts/verify-webapp.sh` rend
`42 contrôles, 1 anomalie(s)`, et cette anomalie unique est ce contrôle-ci :

```
4. Classes utilitaires engendrées (garde des espaces de noms remis à zéro)
   ECHEC  des classes citées ne sont pas engendrées
          classes citées : 285
          classes absentes du CSS produit : h-10 py-0.5 text-text-1
```

Elle est **préexistante**, et la ligne de base n'a pas demandé de `git stash` : au commit de départ
de la session, `git show <base>:webapp/src/app/HistogrammeCouts.tsx` porte **trois** occurrences de
la quatrième classe morte. Le harnais rendait donc déjà cette anomalie **avec quatre** classes ; il
en rend trois. Le changement de la session l'a réduite, jamais causée.

**Une quatrième était du ressort de la session, et elle est corrigée.** `rounded-xs`, cité trois fois
par la légende de `webapp/src/app/HistogrammeCouts.tsx` (`CRM-086`), rendait les pastilles de légende
**carrées**. Elles sont désormais `rounded-full`, la forme que le §5.6 nomme — « précédés d'un point
ou d'une icône ».

**Arbitrage attendu.** Deux issues, et le responsable tranche : (1) chacune est corrigée dans l'unité
qui la porte, avec la capture qui montre l'avant et l'après ; (2) le contrôle
`scripts/lib/classes-css.mjs` est ajouté à un harnais que **toute** session exécute — il ne vit
aujourd'hui que dans quatre `verify-*.sh` sur cinquante, ce qui explique que ces trois classes aient
survécu à plusieurs livraisons.

## Consigné le 2026-08-20 — une preuve d'interface intermittente, étrangère à `CRM-086`

### INC-179 — `commentaires-gestes.spec.ts` échoue par intermittence sur la relecture d'un commentaire modifié

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé pendant `CRM-086` tranche 4, décision 477. Étranger à cette unité : ce scénario porte sur le
panneau de commentaires (`CRM-043`), qu'aucun fichier de la session ne touche.*

**Ce qui est mesuré, et les trois mesures sont sur le MÊME code.**

| Exécution | Verdict |
|---|---|
| `npm run e2e:ui` complet, 01:05 | **532 passés**, dont ce scénario |
| `scripts/verify-webapp.sh`, 01:30 | **531 passés, 1 échec** — `commentaires-gestes.spec.ts:280` |
| `npm run e2e:ui -- commentaires-gestes`, 01:40 | **8 passés**, dont ce scénario |

L'assertion en cause relit le commentaire par l'API juste après l'avoir modifié au clavier :

```
await expect(page.getByText(`${texte} au clavier`)).toBeVisible()
expect((await relire(request, texte))?.body).toBe(`${texte} au clavier`)
```

**Ce qui n'est PAS établi, et il faut le dire.** La cause. L'écran affiche bien le texte modifié —
la ligne précédente passe —, et c'est la RELECTURE par l'API qui rend l'ancien corps. Deux
hypothèses non départagées : le rendu précède l'acquittement du serveur, ou `relire` retrouve un
autre commentaire quand deux exécutions laissent des corps voisins. La première ferait de
l'assertion une course, la seconde un défaut de sélection dans le harnais. Aucune des deux n'est
mesurée, et rien n'est corrigé : le §3.1 de `docs/CloudWorker.md` interdit de corriger au passage un
défaut étranger à l'unité.

**Ce que ce n'est PAS.** Une régression de la session : le scénario passe avant et après, sur le
même code. Ni une anomalie de `CRM-086` : aucun fichier de cette unité n'entre dans ce parcours.

**Pourquoi c'est un défaut malgré tout.** Une preuve qui rend deux verdicts sur un même code ne
prouve plus rien : la session suivante qui la verra rouge cherchera une cause dans son propre
changement, exactement ce qu'INC-177 décrit pour une autre raison. Une intermittence non consignée
finit par être lue comme du bruit, et c'est ainsi qu'un vrai défaut passe.

**Arbitrage attendu.** Le responsable tranche si ce scénario est repris dans son unité (`CRM-043`)
avec une attente explicite sur l'acquittement du serveur, ou s'il est laissé tel quel jusqu'à ce
qu'il devienne reproductible.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** L'état laissé par une exécution interrompue et les locators sans portée sont corrigés par INC-209 (close le 2026-08-25, **décision 508**, `1fb4ae5c`, `8a25702c`) : `commentaires-gestes.spec.ts` porte ses locators sur leur carte et un `beforeEach` reprend ce qu'une exécution interrompue laisse ; rejoué deux fois de suite, 8 passés puis 8 passés. Le parcours clavier est stabilisé par INC-189 b (`18904605`).

### INC-180 — la barre d'onglets écrit « Aucun channel » sur toutes les routes transverses

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé pendant `CRM-086` tranche 5, décision 478. Étranger à cette unité : le défaut est celui de
la coquille commune (`CRM-007`, `CRM-021`) et existe depuis longtemps sur `/contacts`, `/objectifs`,
`/inbox`, `/ma-journee` et `/reglages`. La livraison de `/couts` l'expose une sixième fois, elle ne
le cause pas.*

**Ce qui est mesuré.** `AppShell` rend `TabBar` inconditionnellement, et `TabBar` rend son état vide
lorsque `slugTrack` est indéfini — c'est-à-dire sur **toute** route de premier niveau. La bande grise
« Aucun channel » occupe donc une ligne entière sous l'en-tête d'écrans qui n'ont aucun rapport avec
les channels. La capture `docs/captures/CRM-060/carnet-contacts-1440.jpg`, produite bien avant cette
session, porte exactement la même bande : le défaut est antérieur.

**Pourquoi c'en est un.** Un état vide dit ce qui **manque** (`docs/DESIGN_SYSTEM.md` §5.8). Ici rien
ne manque : le carnet de contacts et le cumul des coûts du workspace n'ont pas de channel à montrer,
et ne sont pas censés en avoir. La phrase énonce donc une absence qui n'est pas une absence, ce qui
est le symétrique du défaut que le §5.15 nomme pour un bouton grisé — on répond à une question que
personne ne pose. Elle coûte en outre une ligne d'écran sur six routes.

**Ce que ce n'est PAS.** Un défaut d'accessibilité : la bande porte son libellé et sa précision en
`sr-only`, et rien n'est masqué. Ni une régression : le comportement est inchangé depuis `CRM-021`.

**Rien n'est corrigé, et c'est délibéré** : le §3.1 de `docs/CloudWorker.md` interdit de corriger au
passage un défaut étranger à l'unité, et celui-ci touche la coquille de six routes livrées par
quatre unités différentes.

**Arbitrage attendu.** Le responsable tranche si `TabBar` doit ne **rien** rendre hors d'une route de
track — ce qui retirerait la bande des six écrans et ferait remonter leur contenu d'une ligne —, ou
si l'état vide reste rendu partout pour que la coquille garde la même hauteur d'un écran à l'autre.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée par `CRM-131` (`fbbb0a6f`) : voir INC-157.

### INC-181 — `npm run e2e:mail` lancé DERRIÈRE `npm run e2e:ui` rend deux échecs qui disparaissent seuls

**CLOSE le 2026-10-12.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé pendant `CRM-086` tranche 5, décision 478. Étranger à cette unité : les deux scénarios
portent sur l'ingestion et le backfill de la messagerie (`CRM-052`, `CRM-055`), qu'aucun fichier de
la session ne touche — le diff ne sort pas de `webapp/src`, `e2e/ui` et `docs/`.*

**Ce qui est mesuré, et les deux mesures sont sur le MÊME code, à onze minutes d'intervalle.**

| Exécution | Verdict |
|---|---|
| `npm run e2e:mail` **immédiatement après** un `npm run e2e:ui` de 17,3 min, 01:53 | **40 passés, 2 échecs** |
| `npm run e2e:mail` **seul**, 02:05 | **42 passés, aucun échec** |

Les deux échecs :

- `ingestion.spec.ts:159` — `messages_new` vaut **0** là où le scénario en attend au moins 1. La
  relève n'a donc rien trouvé : ni la pièce infectée ni le rejeu ne sont même atteints, l'assertion
  tombe avant ;
- `backfill.spec.ts:268` — « un premier contact ne descend jamais l'historique ».

**Ce qui n'est PAS établi, et il faut le dire.** La cause. Deux hypothèses non départagées : la
remise par Stalwart et le cycle de relève de `mail-sync` n'ont pas eu le temps d'aboutir pendant que
la pile finissait d'encaisser dix-sept minutes de scénarios d'interface, ou l'un des deux services a
été ralenti au point de manquer la fenêtre d'attente du scénario. Aucune n'est mesurée, et **rien
n'est corrigé** : le §3.1 de `docs/CloudWorker.md` interdit de corriger au passage un défaut
étranger à l'unité, et allonger une attente serait de toute façon la temporisation arbitraire que
`CLAUDE.md` §18 proscrit.

**Ce que ce n'est PAS.** Une régression de la session : le code est identique des deux côtés, et
c'est l'ÉTAT de la pile qui diverge — exactement la nature d'INC-177, où `test:sql` et `e2e:ui`
partagent une base, transposée ici à l'enchaînement de deux suites sur la même pile.

**Pourquoi c'est un défaut malgré tout.** Une campagne complète enchaîne ses suites par
construction. Si `e2e:mail` ne peut rendre un verdict juste qu'à froid, alors la campagne complète
ne peut pas le rendre du tout, et la session suivante qui verra ces deux rouges cherchera une cause
dans son propre changement.

**Arbitrage attendu.** Le responsable tranche si les scénarios d'ingestion doivent attendre un
événement observable — un cycle de relève acquitté — plutôt qu'une fenêtre de temps, ou si
`e2e:mail` doit être exécutée avant `e2e:ui` dans la campagne, ou les deux.

**TROISIÈME OCCURRENCE, MESURÉE LE 2026-08-20 par la session `CRM-088`, et elle CONFIRME la
nature du défaut.** Même enchaînement, même signature, un scénario différent :

| Exécution | Verdict |
|---|---|
| `npm run e2e:mail` **immédiatement après** un `npm run e2e:ui` de 13,5 min | **41 passés, 1 échec** |
| Le scénario en échec, **rejoué seul**, quelques minutes plus tard | **passé** |

L'échec porte sur `ingestion.spec.ts:223` — « un email adressé à l'adresse d'une card y est classé
automatiquement » —, et non sur les deux scénarios de la première mesure. Le fait que **le scénario
change d'une occurrence à l'autre** écarte définitivement l'hypothèse d'un défaut propre à un
scénario : c'est l'ÉTAT de la pile après une campagne d'interface qui décide, comme l'entrée le
disait déjà. La session `CRM-088` ne touche ni `mail-sync`, ni les migrations, ni le seed — son
diff ne sort pas de `webapp/src`, `e2e/`, `scripts/` et `docs/` —, et **rien n'est corrigé ici**.

**MESURE COMPLÉMENTAIRE, 2026-08-20, `CRM-086` tranche 6a — un TROISIÈME scénario, et son mécanisme
est ÉTABLI cette fois.** `mail-sync.spec.ts` §S3, « la console opérationnelle reste silencieuse »,
a rendu rouge en campagne complète :

```
Expected value: "WARNING"     Received array: ["DEBUG", "INFO"]
```

La cause a été LUE, et non supposée. `docker logs p2enjoy-mail-sync` portait **une seule** ligne
d'avertissement, horodatée pendant `e2e:ui` :

```
{"timestamp":"2026-08-20T02:42:10.322Z","level":"WARNING","service":"mail-sync","event":"veille_compte_echoue"}
```

Le scénario lit le **tampon cumulatif** de `docker logs`, jamais une fenêtre : il rend donc rouge
pour tout avertissement produit par n'importe quelle suite exécutée avant lui, sur n'importe quel
sujet. Après le remède du §2.2 bis de `docs/CloudWorker.md` — `up -d --force-recreate mail-sync`
avec les DEUX fichiers de composition —, la suite rend **5 passés** sur le **même code**, S3
compris, en 107 ms.

**Ce que cela ajoute à l'entrée.** Les deux échecs de la décision 478 restaient sans cause établie ;
celui-ci en a une, et elle est structurelle : ce n'est pas un état de pile qui diverge, c'est une
preuve qui interroge un **journal cumulatif** dont elle ne borne pas le début. La différence compte
pour l'arbitrage : réordonner les suites ne suffirait pas ici — il faudrait que S3 borne sa lecture,
par un horodatage de départ ou par `--since`, ou que la campagne recrée le conteneur avant elle.

**Ce que ce n'est PAS.** Une régression de la session : le changement de `CRM-086` tranche 6a ne
touche ni `mail-sync`, ni la messagerie, ni aucun de leurs journaux — le diff ne sort pas de
`supabase/migrations`, `supabase/tests`, `supabase/seed`, `webapp/src/lib`, `scripts` et `docs`.
Rien n'a été corrigé (§3.1).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** La preuve S3 de `e2e/mail/mail-sync.spec.ts` juge le passage qu'elle ouvre, avec au moins un tour complet de la veille de fond (ligne 228) ; les scénarios de `e2e/mail/` ne partagent plus d'état avec la veille et prouvent leur contrat sur l'état final (INC-271, **décision 624**, `8d7ee182`, **RÉSOLUE le 2026-10-12**). Les deux scénarios nommés (`ingestion.spec.ts:159`, `backfill.spec.ts:268`) sont dans les neuf fichiers rendus indépendants de la veille ; la preuve du premier contact s'exécute sur un exemplaire jetable du service, veille désactivée. Famille : INC-124, INC-128, INC-135, INC-161, INC-172, INC-181, INC-205.

## Consigné le 2026-08-20 — le mécanisme d'INC-179 est ÉTABLI, et il est AUTO-ENTRETENU

### INC-179 (complément) — un échec de `commentaires-gestes.spec.ts` laisse sa fixture, et se rend alors DÉTERMINISTE

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé pendant `CRM-086` tranche 6a. Étranger à cette unité : ce scénario porte sur le panneau de
commentaires (`CRM-043`), qu'aucun fichier de la session ne touche.*

INC-179 consignait une intermittence sans cause. Cette session en a **établi le mécanisme**, en
mesurant les deux côtés.

**Les mesures, dans l'ordre, sur le MÊME code.**

| Exécution | Verdict |
|---|---|
| Campagne complète n° 1, `e2e:ui` | `commentaires-gestes.spec.ts` **vert**, 533 passés sur l'ensemble |
| Campagne complète n° 2, `e2e:ui` | **3 échecs** — `:106`, `:198`, `:224` |
| Le fichier SEUL, immédiatement après | **3 échecs**, les mêmes |
| Le fichier seul **après réapplication du seed** | **3 échecs**, les mêmes |
| Le fichier seul après **suppression de la fixture résiduelle** | **1 échec** — `:224` seul |
| Le fichier seul, tour suivant | **8 passés, aucun échec** |

**La cause, lue et non supposée.** La base portait un **sixième** commentaire, absent du seed :

```
ceef07a1-…  card …0c2  auteur Camille  « Geste 1787194910853-855189 »  créé à 03:01:51
```

L'horodatage est celui de l'`e2e:ui` de la campagne n° 2. Le scénario `:106` compte les cartes
portant des actions — `expect(getByTestId('actions-commentaire')).toHaveCount(1)` — et en trouvait
**2** : la sienne, et celle qu'un tour précédent avait laissée.

**Ce que cela ajoute, et c'est le point.** L'intermittence de départ n'est pas expliquée ; ce qui
l'est, c'est ce qui la **transforme en échec permanent**. Le nettoyage du scénario ne s'exécute pas
lorsqu'il échoue, si bien qu'un unique échec intermittent **empoisonne la base** et rend les tours
suivants déterministes. Une session qui rejouerait la preuve pour départager un hasard obtiendrait
donc un rouge stable et conclurait à une régression de son propre changement.

Le seed ne rattrape rien : il **converge sans détruire de donnée inconnue**, et c'est sa règle. Seule
une remise à zéro de la base, ou une suppression manuelle, efface le résidu — et une exécution
planifiée part d'une base neuve, ce qui explique que le défaut n'ait jamais été vu deux fois de
suite.

**Ce que ce n'est PAS.** Une régression de la session : le diff ne touche ni le panneau de
commentaires, ni `card_comments`, ni aucune de leurs politiques. **Rien n'a été corrigé** dans le
scénario (§3.1) ; seule la fixture résiduelle a été retirée de la base de développement, pour
mesurer.

**Arbitrage attendu.** Le scénario doit poser son nettoyage dans un `afterEach` inconditionnel — ou
mieux, préfixer sa fixture d'un marqueur et purger tout ce qui le porte **avant** de commencer,
comme `card-costs.spec.ts` le fait déjà avec sa fonction `purger`. La cause de l'intermittence de
départ reste, elle, à établir.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** L'état laissé par une exécution interrompue et les locators sans portée sont corrigés par INC-209 (close le 2026-08-25, **décision 508**, `1fb4ae5c`, `8a25702c`) : `commentaires-gestes.spec.ts` porte ses locators sur leur carte et un `beforeEach` reprend ce qu'une exécution interrompue laisse ; rejoué deux fois de suite, 8 passés puis 8 passés. Le parcours clavier est stabilisé par INC-189 b (`18904605`).

## Consignés le 2026-08-20 — deux manques de SPÉCIFICATION relevés par `CRM-086` tranche 6

**Les deux sont désormais tranchés et retirés** : **INC-182** le 2026-08-28 (décision 544) et
**INC-183** le 2026-08-29 (décision 549). Leurs lignes d'index sont ci-dessus, leur texte d'origine
dans l'historique Git, et les règles qui en découlent aux §4.8.3 et §2.1 bis de `docs/SPEC-costs.md`.
Ce bloc est conservé pour la seule chose qu'il dit encore : les deux avaient été relevés en lisant la
spécification **avant** de la coder, comme le §3.2 point 3 de `docs/CloudWorker.md` le demande, et
c'est ce qui a permis de livrer un comportement nommé plutôt qu'un comportement supposé.

## Consigné le 2026-08-20 — un contrôle du harnais qui prend une COMPARAISON pour une classe

### INC-184 — `scripts/lib/classes-css.mjs` lit toute chaîne littérale d'un `className`, comparaisons comprises

**CLOSE le 2026-11-25** — Lot A (INC-314, INC-334) : `scripts/lib/classes-css.test.ts` 4/8 rouges avant, 8/8 verts après ; gabarits interpolés et comparaisons lus correctement.

**Ce qui est mesuré, et comment.** La table de saisie du §5.31 rend le fond d'une ligne selon son
état. Écrit de la façon la plus directe :

```
className={['border-b border-border', etat.statut === 'enregistre' ? 'bg-success-soft' : 'hover:bg-hover'].join(' ')}
```

le contrôle des classes engendrées rend alors :

```
classes citées : 307
classes absentes du CSS produit : enregistre h-10 invalide py-0.5 text-text-1
```

`enregistre` et `invalide` ne sont pas des classes : ce sont les **valeurs comparées** d'un état.
Le contrôle extrait « toutes les chaînes littérales situées dans une expression `className` », ce
que son propre en-tête annonce, et une comparaison écrite là y entre comme le reste.

**Ce que cela coûte, et ce que cela ne coûte pas.** Le contrôle ne devient pas complaisant : il
ajoute des noms, il n'en retire aucun, et une classe réellement absente resterait signalée. Il
devient en revanche **rouge sur du code correct**, ce qui pousse à la seule issue disponible —
sortir la comparaison du `className` —, et c'est ce que la tranche 6b a fait, en écrivant le motif
dans le composant. Deux constantes calculées avant le JSX, et le contrôle rend de nouveau ses trois
seules anomalies préexistantes (INC-158 : `h-10`, `py-0.5`, `text-text-1`).

**Pourquoi ce n'est pas corrigé au passage.** `CLAUDE.md` §3.1 : le défaut est étranger à l'unité de
la session, et il touche un outil dont dépendent quatre harnais (`verify-webapp.sh`,
`verify-liste.sh`, `verify-board.sh`, `verify-formulaire.sh`). Le corriger demanderait de distinguer
une chaîne **rendue** d'une chaîne **comparée** — c'est-à-dire de lire l'arbre syntaxique plutôt que
le texte, exactement le chemin qu'`i18n.test.ts` a dû prendre pour la même raison (INC-070).

**Arbitrage attendu.** Deux issues :

1. le contrôle lit l'**arbre syntaxique** et ne retient que les chaînes réellement concaténées dans
   la valeur de l'attribut — le chemin d'`i18n.test.ts`, mais un outil de plus à entretenir ;
2. la **convention est écrite** : aucune comparaison de chaîne dans un `className`, l'état étant
   calculé avant le JSX. C'est ce que la tranche 6b a appliqué de fait ; l'écrire au design system
   §11 la rendrait opposable au lieu de la laisser se redécouvrir.

---

## Consigné le 2026-08-20 — une restauration ANNONCÉE mais impossible, étrangère à `CRM-060`

### INC-185 — `e2e/ui/inbox.spec.ts` affirme retirer un `card_event` que personne ne peut retirer

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ce que le fichier écrit**, dans le `finally` de son scénario de classement :

```
// LE SEED EST RENDU INTACT : le message redevient non classé, et l'événement de timeline
// qu'il a produit est retiré. `card_events` n'accorde d'écriture à personne d'autre.
```

**Ce que le code fait** : un seul `PATCH` sur `mail_messages`, qui remet `card_id`,
`classification`, `classified_by` et `classified_at`. **Aucun appel ne touche `card_events`.**

**MESURÉ le 2026-08-20**, avec la clé de service, sur la pile réelle :

```
DELETE /rest/v1/card_events?card_id=eq.5eed…00c2&type=eq.mail_received   → 403
```

`card_events` n'accorde d'écriture à **personne**, pas même à `service_role` : c'est exactement la
garantie que `CRM-044` a posée, et elle est tenue. La phrase du commentaire décrit donc une
opération qui **ne peut pas exister**, et le scénario laisse en réalité un `mail_received` de plus
sur l'affaire `…00c1` à chaque exécution.

**Ce que cela coûte, et ce que cela ne coûte pas.** Rien ne devient rouge : les compteurs
d'événements de `scripts/verify-seed-demo.sh` sont des **minorants**
(`verifier_minorant 'événements seedés, tous types' 41`), et seul le compte des `created` est exact
— une dérive par le haut y est donc invisible par construction. Ce qui est faux, c'est
l'**affirmation** : un lecteur qui cherche pourquoi le seed dérive lit une restauration qui n'a
jamais eu lieu, et cherchera ailleurs.

**Pourquoi ce n'est pas corrigé au passage.** `CLAUDE.md` §3.1 : le défaut est étranger à l'unité de
la session, et il n'a pas de correction locale — retirer l'événement demanderait une porte
d'écriture sur `card_events` que `CRM-044` refuse délibérément à tout le monde.

**Ce que la session a fait de son côté** : le scénario qu'elle livre,
`e2e/ui/suggestion-classement.spec.ts`, **ne reprend pas l'affirmation**. Il écrit la mesure et
nomme la dérive, et `docs/SPEC-contacts.md` §8.8.10 la porte comme une limite.

**Arbitrage attendu.** Deux issues :

1. **corriger le commentaire** des deux scénarios et assumer la dérive comme une propriété des
   preuves d'interface qui écrivent — c'est le moins cher, et c'est ce que la session a fait pour
   son propre fichier ;
2. **donner au seed un moyen de reposer la timeline** — une fonction de service, réservée à
   l'environnement de test, qui remettrait une affaire dans son état d'événements. C'est une porte
   d'écriture sur une table qui n'en a aucune, donc un arbitrage de sécurité et non une commodité.

**CLOSE le 2026-11-25 — INC-185, session `p2enjoy-crm-dd`, issue 1 (arbitrage de la session de livraison).** Le commentaire de `e2e/ui/inbox.spec.ts` dit désormais ce que le code fait : le
message redevient non classé, l'événement de timeline RESTE (`card_events` ne s'écrit pour personne, 403 mesuré). L'autre scénario cité, `e2e/ui/classement-candidats.spec.ts`, le disait déjà
(vérifié) ; `e2e/ui/suggestion-classement.spec.ts` aussi. Aucune porte d'écriture n'est ouverte sur `card_events` (issue 2 écartée). **Preuve** : un commentaire ne rougit pas ; la preuve est la
relecture — `grep` des formulations « événement de timeline » dans `e2e/` : plus aucune n'affirme un retrait.

## Consigné le 2026-08-20 — un constat de harnais, étranger à `CRM-080`

### INC-186 — `scripts/verify-scripts.sh` : « la reconstruction sans CA n'emprunte pas sa branche inactive »

**CLOSE le 2026-11-28** — `scripts/verify-scripts.sh` rejoué entier sous verrou : 124 vérifications, aucune anomalie, dont « build sans cache et sans CA : branche inactive, npm ci réussi ».

**Ce qui est mesuré, et des DEUX côtés d'un `git stash`.** La session de `CRM-080` tranche 1 a
rejoué `scripts/verify-scripts.sh` après avoir ajouté trois variables au gabarit. Le harnais rend
**103 vérifications, 2 anomalies** : la première était la sienne — les trois variables orphelines
n'étaient pas justifiées dans `ALLOWED_ORPHANS` —, et elle a été corrigée à sa cause dans le même
changement. La seconde subsiste :

```
ECHEC  la reconstruction sans CA n'emprunte pas sa branche inactive
```

**Ligne de base établie conformément à `docs/CloudWorker.md` §2.4**, sur cette preuve seule :

```
git stash -u ; scripts/verify-scripts.sh  => 103 vérifications, 1 anomalie(s)
git stash pop ; scripts/verify-scripts.sh => 103 vérifications, 1 anomalie(s)
```

L'anomalie est **présente des deux côtés** : elle est **préexistante et étrangère** au changement
de `CRM-080`. Elle n'a donc pas été corrigée au passage (`CLAUDE.md` §3.1).

**Ce qu'on en sait, et ce qu'on n'en sait pas.** Le contrôle éprouve la branche que `runDev.sh`
emprunte lorsqu'aucun paquet CA n'est configuré — cas nominal d'un poste sans proxy TLS. Le présent
environnement d'exécution **est** derrière un proxy TLS interposé (`docs/CloudWorker.md` §2.1), et
`NPM_CA_FILE` y est renseignée. La cause exacte n'est pas établie : elle peut tenir à
l'environnement, auquel cas le contrôle ne dit rien du produit, ou à la garde elle-même. La
distinguer demande un poste sans proxy, dont cette session ne dispose pas.

**Aucune correction n'est proposée**, et c'est délibéré : corriger une garde de `runDev.sh` sous
l'unité des sauvegardes reviendrait à solder une autre unité (`CLAUDE.md` §13). Le constat est
consigné pour que la session qui touchera `CRM-002` ou `CRM-015` le trouve.

## Consigné le 2026-08-20 — une régression étrangère à `CRM-080`, laissée par la session précédente

### INC-187 — le quatrième message du seed rend TROIS scénarios d'interface rouges, et `CRM-060` §8.8.10 avait promis de les réviser

**CLOSE le 2026-08-20.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ce qui est mesuré, le 2026-08-20, campagne complète de la session `CRM-080` tranche 1.**
`npm run e2e:ui` rend **546 passés, 3 échecs**. Les trois sont dans `CRM-081` :

```
e2e/ui/groupement-fils.spec.ts:132  un fil d'UN SEUL message ne porte NI badge NI sélecteur
e2e/ui/sommeil-fil.spec.ts:114      la bascule ramène le fil endormi, marqué, et l'état vide porte son geste
e2e/ui/sommeil-fil.spec.ts:148      le réveil est vérifié APRÈS RECHARGEMENT, donc contre la base
```

**Ils échouent AUSSI rejoués SEULS** — `9 passés, 3 échecs` en 1,3 minute —, donc ce n'est ni
INC-181 ni une interférence de campagne : la première exécution avait été lancée en parallèle de
`npm run e2e:mail`, et le rejeu isolé écarte cette hypothèse.

**La cause est UNE ligne, et elle est sans ambiguïté :**

```
Locator: getByTestId('inbox-panneau-liste').getByTestId('inbox-message')
Expected: 1
Received: 2
```

Le scénario ouvre le dossier « Non classés » et exige **un** message. Le seed en portait un —
« Candidature spontanée ». Il en porte **deux** depuis le 2026-08-20 :

```
select subject, from_address, classification from public.mail_messages order by received_at;
 Demande de devis — refonte         | bizdev@p2enjoy.test          | auto
 Candidature spontanée              | bizdev@p2enjoy.test          | unclassified
 Re: Demande de devis — refonte     | bizdev@p2enjoy.test          | auto
 Point d'avancement — migration ERP | leo.marchand@sogexia.example | unclassified   <- ajouté par 2 bis
```

**La promesse existait, et elle n'a pas été tenue.** `docs/SPEC-contacts.md` §8.8.10, écrit par la
session qui a ajouté ce message, dit mot pour mot : « **Le quatrième message ajoute une ligne aux
compteurs de courrier**, et tous les contrôles qui comptent trois messages sont **révisés dans le
même changement**, jamais contournés. » Les harnais et les suites pgTAP l'ont bien été ; **ces trois
scénarios d'interface ont été manqués**, la session `CRM-060` sous-tranche 2 bis n'ayant pas rejoué
`npm run e2e:ui` en entier — son compte rendu au backlog ne l'annonce nulle part.

**Ce n'est PAS un défaut du produit.** L'inbox énumère correctement les deux messages non classés
qu'elle a ; ce sont les attentes des scénarios qui sont périmées. Rien n'est cassé pour un
utilisateur.

**Pourquoi cette session ne l'a pas corrigé.** `docs/CloudWorker.md` §3.1 et `CLAUDE.md` §13 :
corriger les preuves de `CRM-081` sous l'unité `CRM-080` reviendrait à solder une autre unité. Le
diff de cette session ne touche que `scripts/`, `docs/`, `.env.example`, `README.md` et
`CHANGELOG.md` — aucun fichier lu par la webapp ni par ces scénarios —, si bien qu'aucune ligne de
base n'a été nécessaire pour établir que la régression lui est étrangère.

**Ce qu'il faut faire, et c'est court.** Réviser les trois attentes en expliquant le motif **dans
les fichiers eux-mêmes** (`docs/CloudWorker.md` §3.1 : une preuve qui rougit parce que la donnée a
changé se RÉVISE, elle ne se contourne pas), puis rejouer les deux fichiers.

**RÉSOLUE le 2026-08-20 par le commit `c72142e`**, « CRM-081 : trois preuves d'inbox révisées, le
dossier « Non classés » porte deux fils ». La session `CRM-080` tranche 2 avait entrepris la même
révision en préalable — le défaut bloquait concrètement sa campagne de fin de session, ce dont le
§4.2 de `docs/CloudWorker.md` fait un préalable traité dans la même session —, et l'a découvert
déjà livré au moment de pousser : son propre correctif a donc été **abandonné au profit de celui
déjà poussé**, et elle n'a gardé que la présente clôture, que `c72142e` n'avait pas écrite. Les
trois attentes sont **révisées, jamais contournées**, chacune portant dans le fichier le motif de sa
révision :

- `groupement-fils.spec.ts` — « un fil d'UN SEUL message ne porte NI badge NI sélecteur » attend
  désormais **deux** lignes dans « Non classés » et exige qu'**aucune** ne porte de badge : les deux
  fils du dossier sont d'un seul message, et c'est exactement la propriété éprouvée. Le fil ouvert
  est désigné **par son objet** et non par son rang, de sorte qu'un cinquième message de seed ne
  fera plus rougir cette ligne pour rien ;
- `sommeil-fil.spec.ts`, « la bascule ramène le fil endormi » — le scénario endort maintenant **les
  deux** fils du dossier par le vrai geste de l'écran, puisque c'est un dossier ENTIÈREMENT en
  sommeil qui rend l'état vide qui ne ment pas (§16.15.5 point 2). La capture
  `docs/captures/CRM-081/sommeil-fil-vide.jpg` le montre. Le compte des pastilles ramenées passe à
  **deux** — `toBeVisible` sur deux éléments échouerait en mode strict et dirait « la pastille
  manque » là où il y en a deux ;
- `sommeil-fil.spec.ts`, « le réveil est vérifié APRÈS RECHARGEMENT » — le helper prend la bascule
  **dans le panneau** au lieu de son état vide. Les deux sont le même composant et s'excluent
  (`videParSommeil`, `RouteInbox.tsx`), si bien que le sélecteur désigne celle des deux qui est
  rendue et que la preuve reste vraie dans les deux situations.

**Mesure après révision, faite sur le code de `c72142e` et non sur le correctif abandonné** :
`npm run e2e:ui -- e2e/ui/sommeil-fil.spec.ts e2e/ui/groupement-fils.spec.ts` rend **12 passés,
aucun échec** en 31,0 s. Les captures des deux suites ont été observées (`CLAUDE.md` §16) : le
dossier « Non classés » y porte bien ses deux messages, et
`docs/captures/CRM-081/sommeil-fil-vide.jpg` montre l'état vide obtenu en endormant les deux fils.
Les fichiers de capture réécrits par ce rejeu ont été **restaurés**, `c72142e` ayant déjà committé
les siens.

**Ce qui reste à observer, et ce n'est pas cette entrée** : la campagne complète de fin de session
dira si `npm run e2e:ui` est désormais entièrement verte. Ces trois lignes-ci le sont.


**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** **RÉSOLUE le 2026-08-20** par le commit `c72142e` (« CRM-081 : trois preuves d'inbox révisées »).
---

## Consigné le 2026-08-20 — un scénario d'interface au bord du budget de 30 s, étranger à `CRM-080`

### INC-188 — « les deux gestes se mènent au clavier seul » dépasse le budget de 30 s, et PASSE à 90 s

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ce qui est mesuré, le 2026-08-20, campagne complète de la session `CRM-080` tranche 2.**
`npm run e2e:ui` rend **548 passés, 1 échec** :

```
e2e/ui/administration-workflows.spec.ts:1116
  la grille champ × étape sur la vraie base (§7 bis.11)
  › les deux gestes se mènent au clavier seul

Test timeout of 30000ms exceeded.
Error: apiRequestContext.get: Target page, context or browser has been closed
  at purgerChamps (e2e/ui/administration-workflows.spec.ts:681:32)
```

L'erreur affichée est une **cascade** : le `finally` du scénario rappelle `purgerChamps` sur un
contexte que le dépassement de délai vient de fermer. La cause réelle est le dépassement lui-même,
et l'instantané de page joint montre l'application **encore sur la mise en page générale**, donc
arrêtée avant d'avoir ouvert la grille.

**IL EST REPRODUCTIBLE, ET CE N'EST PAS UNE INTERFÉRENCE DE CAMPAGNE.** Rejoué avec son seul
fichier : `69 passés, 1 échec`. Rejoué **seul**, par `-g` : `1 passé, 1 échec`. INC-181 est donc
écartée, et la charge de la campagne aussi.

**MAIS IL PASSE AVEC UN BUDGET DE 90 s, ET C'EST LA MESURE QUI TRANCHE :**

```
npm run e2e:ui -- … -g "les deux gestes se mènent au clavier seul" --timeout=90000
  => 2 passés, 57,7 s
```

**Ce n'est donc PAS un défaut du produit, et pas davantage une régression.** Le parcours fonctionne
de bout en bout ; il ne tient simplement plus dans les 30 s que la configuration accorde à un
scénario sur cet hôte. Le geste éprouvé — une case de la grille menée au clavier, la confirmation
qui reçoit le focus, la règle constatée EN BASE par `expect.poll` — s'exécute correctement.

**LA LIGNE DE BASE EST ÉTABLIE PAR MESURE, non par supposition** (`docs/CloudWorker.md` §2.4). Le
`git stash` n'était pas applicable, le travail de la session étant déjà committé ; la comparaison a
donc porté sur les fichiers eux-mêmes :

```
git diff --name-only 5c1b61b..HEAD -- webapp/ supabase/ e2e/api/ e2e/ui/administration-workflows.spec.ts
  => AUCUNE différence
```

`webapp/`, `supabase/` et ce fichier de preuve sont **identiques octet pour octet** au point de
départ de la session. Les seuls fichiers de `e2e/` modifiés depuis sont `sommeil-fil.spec.ts` et
`groupement-fils.spec.ts`, que ce scénario ne lit pas. Aucun changement de cette session — ni le
sien, ni celui de la session concurrente — ne peut avoir modifié son comportement.

**Ce qui reste à comprendre, et qui n'a pas été tranché ici.** La campagne de la décision 482, la
veille, rendait `546 passés, 3 échecs` sans celui-ci : le scénario tenait alors dans son budget.
Ce qui a ralenti depuis n'est pas établi — il peut s'agir de l'hôte, de la taille du jeu de
données, ou d'un chemin de rendu devenu plus coûteux. **La mesure qui manque** est le temps
d'exécution de ce scénario sur plusieurs exécutions, et le point exact où il le dépense :
`ouvrirEditeur` ou `ouvrirGrille`, l'instantané ne permettant pas de les départager.

**CE QU'IL NE FAUT PAS FAIRE, et c'est le point le plus important de cette entrée.** Porter le
budget de ce scénario à 90 s **verdirait la preuve sans rien corriger** : c'est exactement la
temporisation arbitraire que `CLAUDE.md` §18 et `docs/CloudWorker.md` §3.1 interdisent. Si le
parcours est devenu plus lent, c'est le parcours qu'il faut mesurer et corriger ; si la lenteur est
celle de l'hôte, elle doit être nommée comme telle. Le budget ne se relève qu'après cette mesure,
et en le disant.

**Non corrigé par la session `CRM-080` tranche 2** : le scénario relève de `CRM-076` quatrième
tranche, et le corriger sous une autre unité reviendrait à en solder une seconde (`CLAUDE.md` §13).


**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Même scénario qu'INC-174 : **décision 698**, `test.setTimeout(120_000)` (`e2e/ui/administration-workflows.spec.ts:305, 550, 886`). La lenteur du parcours est un contrat long (356 pressions, 27,8 s à vide) mesuré, non une régression ; aucune assertion n'est relâchée.
---

### INC-189 — « Alt et flèche REDIMENSIONNENT » échoue par INTERMITTENCE en campagne, et passe seul

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **L'ENTRÉE S'ÉLARGIT LE 2026-08-25 — CE N'EST PAS UN TEST, C'EST UNE FAMILLE, et la mesure du
> jour le montre** (décision 511). Le titre nomme `Objectifs.test.tsx` parce que c'est le test qui
> a rougi le 2026-08-20. Aujourd'hui, **trois rejeux de `npm run test:unit` DEPUIS UN HARNAIS ont
> rougi**, sur un test **différent** :
>
> ```
> scripts/verify-ma-journee.sh  (1er passage)  => test:unit ROUGE, test non nommé (journal effacé)
> scripts/verify-ma-journee.sh  (2e passage)   => test:unit ROUGE au rejeu final, idem
> scripts/verify-webapp.sh                     => test:unit ROUGE — routes.test.tsx:231
> npm run test:unit  (isolé, SIX exécutions dont la campagne complète) => 2508 passés, VERT
> ```
>
> **Le seul échec dont le journal a survécu nomme sa cause** : `routes.test.tsx:231` attend
> `findByTestId('etat-vide')` sur une route rendue derrière `Suspense` et `React.lazy`. L'échec est
> un **`waitFor` expiré**, jamais une assertion fausse : le module chargé à la demande n'a pas fini
> son import dans le délai par défaut d'une seconde. C'est une sensibilité à la **charge**, et elle
> explique pourquoi ces rouges n'arrivent que sous harnais — un harnais lance `test:unit` pendant
> qu'une pile Docker de dix-huit services tourne, souvent derrière une campagne d'interface.
>
> **Conséquence pratique, et c'est ce qui rend l'entrée coûteuse** : un harnais peut rendre « une
> anomalie » qui ne dit **rien du produit** et dont la cause n'est même pas nommable, les harnais
> effaçant leur répertoire de travail — et son journal — en sortant. Une session pressée y lit une
> régression. **Comportement inchangé** : relever le délai d'un `findBy` verdirait la preuve sans
> rien corriger, et masquerait une lenteur réelle de chargement de route. L'arbitrage reste dû, et
> il porte désormais sur deux points : la robustesse de ces preuves à la charge, et le fait qu'un
> harnais doive **conserver le journal du rejeu qui l'a fait rougir**.

**Consignée le 2026-08-20** par la session `CRM-080` tranche 3 (décision 485). **Étrangère à cette
session, et la ligne de base l'établit par mesure** : `git diff --name-only 96f9e9e..HEAD -- webapp/
supabase/ e2e/` rend **aucune différence** — la session n'a touché que `scripts/`, `docs/`,
`README.md`, `CHANGELOG.md` et `.env.example`. Aucun de ses changements ne peut avoir modifié le
comportement d'un composant d'interface.

**Ce qui est mesuré, et c'est sans ambiguïté :**

```
npm run test:unit  (1re exécution)  => 67 fichiers, 1 en échec, 2271 passés / 2272
    × Alt et flèche REDIMENSIONNENT, et n'envoient aucune position
      expected { width: 260, height: 140 } to deeply equal { width: 268, height: 140 }

npx vitest run src/app/Objectifs.test.tsx -t "Alt et flèche"  => 1 passé
npx vitest run src/app/Objectifs.test.tsx  (fichier entier)   => 73 passés, DEUX FOIS
npm run test:unit  (2e exécution)   => 67 fichiers, 2272 passés, AUCUN échec
```

**Ce que l'écart dit.** La largeur attendue est `BLOC_LIBRE.width + 8`, soit un incrément de 8 px
par appui. Reçue : `260`, c'est-à-dire **la largeur de départ**. Ce n'est donc pas un incrément
faux, c'est un appui dont l'effet n'a **pas été écrit du tout** au moment de l'assertion. La forme
de la défaillance — juste sous charge, jamais isolée — désigne une écriture différée : une
temporisation, une trame d'animation ou un `debounce` que l'assertion n'attend pas, et que la
contention de 67 fichiers en parallèle laisse dépasser.

**Ce qui n'est pas établi.** Le point exact où l'écriture est différée n'a pas été isolé : la
mesure qui manque est l'instrumentation du chemin entre l'appui clavier et l'écriture de la charge,
sur une exécution où l'échec se produit. Le reproduire à volonté demanderait de recréer la
contention, ce que cette session n'a pas fait — son unité est ailleurs.

**CE QU'IL NE FAUT PAS FAIRE.** Rejouer la suite jusqu'à ce qu'elle verdisse, ajouter une
temporisation dans le test, ou l'assouplir pour accepter `260` : les trois masqueraient un défaut
réel du composant sans le corriger (`CLAUDE.md` §18, `docs/CloudWorker.md` §3.1). Un test qui
échoue une fois sur deux dit quelque chose du produit ; ici, il dit qu'un geste de redimensionnement
au clavier peut ne pas être enregistré si la machine est chargée — ce que verrait un utilisateur sur
un poste lent.

**Non corrigé par la session `CRM-080` tranche 3** : le scénario et le composant relèvent de
`CRM-081`, et le corriger sous une autre unité reviendrait à en solder une seconde
(`CLAUDE.md` §13, `docs/CloudWorker.md` §3.1).

**RÉSOLUE le 2026-09-24** (décisions 592 et 594). La famille comptait cinq membres, dont **deux défauts
du produit** : l'image de « Ma journée » qui annonçait une portée avec le total d'une autre, et
l'effet du canevas d'objectifs qui effaçait un geste posé juste après le chargement — c'est lui, le
« reçu 260 » de cette entrée, reproduit de façon déterministe puis corrigé. Trois preuves attendent
désormais un signal observable (mentions, routes chargées à la demande, parcours clavier des gestes
d'auteur), et toute exécution unitaire rouge laisse son journal dans `e2e/output/journaux-unitaires/`.
Mesuré : `e2e:api` 1080/1080, `e2e:ui` 756/756, `verify-harness` 32 contrôles sans anomalie.

**Complément du même jour.** Le rouge de `routes.test.tsx` sous `verify-webapp.sh`, cité en tête de cette
entrée, n'était pas dû à la charge : le harnais exporte `VITE_SUPABASE_*` pour son build, et les tests
lancés ensuite en héritaient. Le journal conservé l'a nommé ; `webapp/vitest.config.ts` vide désormais
ces variables pour les tests (reproduit rouge, puis 15/15 et 3281 variables posées).

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close (`e670a74f`, **décision 594**) : trois corrections (`1def50e3` les tests unitaires n'héritent plus de la configuration du shell ; `18904605`, `58ec3754` deux preuves attendent un signal observable ; `5555dacd` le journal d'une exécution rouge est conservé) ; `e2e:api` 1080/1080 et `e2e:ui` 756/756 rejoués, `verify-harness` 32 contrôles, aucune anomalie.

## Consignées le 2026-08-20 — méthode et harnais, relevées par le rejeu complet de la série

### INC-190 — la série complète des `scripts/verify-*.sh` tient dans UNE session en `--rapide`, et cinq entrées du backlog l'affirmaient impossible

**CLOSE le 2026-08-29** — décision 553 : la série des `verify-*.sh` n'est la Definition of Done d'aucune unité ; la mesure (77 harnais, 48 en `--rapide`) est consignée.

**Ce qui a été mesuré.** Le dépôt porte **soixante** harnais `scripts/verify-*.sh` ; **trente-sept**
d'entre eux acceptent une option `--rapide` qui saute la section « suites, tests unitaires et
build » — c'est-à-dire `npm run test:sql`, `npm run test:unit`, `npm run typecheck`, `npm run
types:check`, `npm run build`, `npm run e2e:api` et `npm run e2e:ui`. Sans elle, chacun rejoue la
**campagne complète** derrière les preuves qui lui sont propres : soixante campagnes pour une
série. Le budget est alors intenable.

**Rejoué séquentiellement, en `--rapide` pour les trente-sept qui le portent et complet pour les
vingt-trois autres, un temps mesuré cette session :** la série entière consomme environ **75 min
CPU**, dont **60 min sont trois harnais qui dépassent le plafond de 20 min** — `verify-droits-fins`,
`verify-tracks`, `verify-webapp` — et que ce plafond a interrompus. Les **cinquante-sept autres**
tiennent en moins d'une heure au total. La campagne complète du §4.3 doit s'exécuter à part.

**Cinq entrées du backlog affirment que la série entière ne tient pas dans une session** —
`CRM-080` tranches 1, 2, 3, `CRM-082` et `CRM-083`, chacune citant `docs/CloudWorker.md` §2.1 ter,
qui écrit littéralement « la série entière ne tient pas dans une session ». La mesure de cette
session **caduque cet énoncé** : le §2.1 ter parlait d'un temps où le mode `--rapide` n'était pas
utilisé, ou pas généralisé. Le corriger réviserait cinq lignes de backlog et une règle du
`docs/CloudWorker.md` : geste de documentation qui appartient à l'unité que ces harnais serviront à
solder, ou à un arbitrage direct du responsable.

**Ce qui suit du constat, et n'est PAS tranché ici** : la campagne complète du §4.3 se mène en
parallèle de la série `--rapide` — leurs sections « suites » se recoupent —, et lancer les deux
naïvement double le coût. Le responsable arbitre entre trois voies : (a) le §4.3 exécute la
campagne, la série n'exécute ensuite que les harnais que le changement touche ; (b) la série
`--rapide` remplace la campagne quand le changement est ciblé ; (c) le §4.3 conserve son énoncé, et
la série `--rapide` s'ajoute comme geste d'ouverture de session tous les *N* rejeus.

**TRANCHÉE LE 2026-08-29 — `docs/JOURNAL.md` décision 553, au titre du §4.1 bis de
`docs/CloudWorker.md`.** L'entrée est **close**.

**Issue retenue : la voie (a)**, complétée sur le point que l'entrée ne posait pas. Le §4.3 conserve
son énoncé : la campagne complète est la preuve que la session apporte de SON changement ; la série
n'exécute ensuite que les harnais que le changement touche.

**Et le point complémentaire, qui est la vraie cause du gel : la série complète n'est la Definition
of Done d'AUCUNE unité, et ne l'a jamais été.** La Definition of Done commune est écrite au §4 de
`docs/MASTER_PLAN.md` — test unitaire dédié, test API dédié, test E2E dédié, build, vérification
visuelle, seed, documentation. Elle ne dit nulle part « les 77 harnais du dépôt ». Huit unités
livrées et prouvées — `CRM-064` tranche 4, `CRM-065`, `CRM-080`, `CRM-081`, `CRM-083`, `CRM-084`,
`CRM-089` — étaient retenues en `[~]` par cette seule phrase recopiée d'unité en unité, depuis neuf
jours. Corollaire strict, et il ne masque rien : un harnais d'une AUTRE unité qui rougit est un
défaut de **cette autre unité** ou une anomalie préexistante (§3.1) ; il se consigne et s'impute à
qui de droit, jamais comme preuve manquante de la mienne.

**Ce que devient la série complète** : l'objet d'une **session dédiée**, choisie quand le §4.2 le
prévoit — « une session qui n'a que ce choix exécute les preuves manquantes ». Elle se lance
**seule**, rien en parallèle, par la leçon mesurée le 2026-08-27 : `verify-recherche.sh` rend 2
anomalies lancé pendant la campagne d'interface, et 56 contrôles sans anomalie rejoué seul.

**Les deux voies écartées, et sur quel motif.** La voie **(c)** contredit frontalement le §2.3 de
`docs/CloudWorker.md`, règle non négociable du 2026-08-15 qui interdit toute campagne avant le choix
de l'unité — une voie qui exige d'enfreindre une règle non négociable n'est pas une voie. La voie
**(b)** est écartée sur mesure : `--rapide` **saute** `test:sql`, `test:unit`, `typecheck`, `build`,
`e2e:api` et `e2e:ui`, c'est-à-dire exactement ce qu'elle prétendrait remplacer ; et elle suspendrait
la règle à un jugement — « quand le changement est ciblé » —, là où la ligne du responsable dit
qu'un comportement juste une fois sur deux est pire qu'un comportement uniformément strict.

**Mesure du 2026-08-29** : le dépôt porte désormais **77** harnais, dont **48** acceptent `--rapide`
et **29** ne le portent pas.

### INC-191 — sept harnais figent une absence qu'une unité ultérieure a comblée, et sont rouges de leur propre succès

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ce qui a été mesuré.** Rejoué en `--rapide` sur le seed complet, sept harnais sont rouges pour un
motif qui n'accuse pas le produit : ils **comptent une absence** — un compteur figé à un état
antérieur du seed, ou une preuve `hasnt_*` — qu'une unité ultérieure a comblée.

- `scripts/verify-cards.sh` : « état du seed : 15/1/1/15, attendu 14/1/1/14 ». Le seed courant
  porte quinze cards depuis `CRM-060` sous-tranche 2 bis (§8.8.8 : le correspondant qui exerce la
  règle 3 du classement) ; le compteur est resté à quatorze. INC-141 nomme cet écart.
- `scripts/verify-move-card.sh` : idem, compteur du seed resté à un état antérieur.
- `scripts/verify-authz.sh` : trois compteurs « 4/6/14 » restés à un état antérieur — la base porte
  désormais 5/8/41. INC-140 nomme la famille.
- `scripts/verify-mail-inbound.sh` : « une synchronisation est affichée alors que rien ne l'écrit,
  CRM-054 n'est pas livrée ». `CRM-054` est **livrée depuis** (backlog, tranche verte) ;
  l'assertion `hasnt_` n'a pas été retournée.
- `scripts/verify-mail-ingestion.sh` : « un message classé existe alors que rien ne sait classer,
  CRM-055 n'est pas livrée ». Même motif — l'assertion attend l'absence d'un classement que
  `CRM-055` a livré.
- `scripts/verify-timeline.sh` : « le CHECK élargi à `mail_received` — une capacité inexistante
  paraîtrait livrée ». `CRM-057` a livré `mail_received` dans le fil ; l'assertion figeait son
  absence.
- `scripts/verify-valeurs-champs.sh` : « valeurs : 23, attendu 21 ». Compteur figé sur un état
  antérieur du seed.

**Ce que ce n'est PAS.** Aucun de ces sept rouges ne dit quoi que ce soit du produit : le seed
courant est **plus** riche qu'à la livraison du harnais, et l'unité qui devait combler l'absence
l'a effectivement comblée. Les traiter comme des régressions serait la lecture inverse. Le
mécanisme de la décision 51 s'applique : chaque assertion **doit être retournée**, motif écrit dans
le fichier, jamais supprimée.

**Ce qui suit.** La correction est ligne par ligne — un compteur à mettre à jour, un `hasnt_*` à
retourner en `has_*` — et **relève de chaque unité que le harnais teste**. Les grouper dans une
session de documentation reviendrait à substituer ce geste au produit (`docs/CloudWorker.md` §4.2 bis).

**SOLDÉE LE 2026-08-21 — décision 498, et la correction n'a été « ligne par ligne » qu'en apparence.**
Les dix harnais ont été repris, chacun sous l'unité qu'il éprouve, et aucun n'a reçu un nouveau
nombre : relever un compteur de 15 à 41 l'aurait refigé au prochain enrichissement du seed, ce qui
est exactement la boucle que cette entrée décrit. Chaque assertion mesure désormais l'**invariant**
que sa section prétend tenir — instantané d'ouverture, égalité copie/source, plancher, forme d'une
donnée — sans aucune valeur littérale. La méthode est arrêtée à la décision 497.

**Et le geste a payé au-delà de son objet : TROIS DÉFAUTS RÉELS** ont été trouvés en rejouant ces
harnais, tous invisibles à la lecture — INC-195, INC-196 et INC-197. Deux d'entre eux faisaient
rendre à d'autres harnais des verdicts qui accusaient le produit à tort.

**Statut : close.**

**PRÉCISION MESURÉE LE 2026-08-20 par la session `CRM-088`, sur le quatrième harnais de la liste,
et elle désigne la MOITIÉ exacte du prédicat à retourner.** `scripts/verify-mail-inbound.sh` §4
teste `last_sync_at is not null OR sync_state <> '{}'::jsonb`, et rend **31 contrôles, 1 en échec**.
Relevé en base juste après :

```
label                      | status  | last_sync_at | last_checked_at
Boîte de Camille Aubert    | pending |              | 2026-08-20 23:10:53+00
Boîte de Driss Lemoine     | pending |              | 2026-08-20 23:10:51+00
Boîte système du workspace | ok      |              | 2026-08-20 23:10:50+00
```

`last_sync_at` est **nulle sur les trois** ; c'est `sync_state` qui porte désormais les bornes d'UID
que la relève de `CRM-054` écrit — `{"INBOX": {"uid_max": 4, "uid_min": 1}}`, relevé sur la boîte
système. Le harnais est donc rouge **de la relève réelle** qu'une campagne `e2e:mail` vient de
provoquer, et non d'une synchronisation « prétendue ». La ligne à retourner est celle de
`sync_state`, pas celle de `last_sync_at`, qu'aucune unité ne remplit encore. Rien n'est corrigé
ici : `CRM-088` ne touche ni `mail-sync`, ni les migrations, ni le seed, et cette colonne est fermée
en écriture à `authenticated`.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close (**décision 498**) : les dix harnais sont retournés, comme l'inscrit l'index « Retirées » du registre (`INC-191`, `bd76299d`, `5b234712`, `e587b09e`).

### INC-192 — `scripts/verify-corbeille.sh` cherche `@spec CRM-077` dans les TROIS premières lignes de `webapp/src/app/RouteCard.tsx`, qui en cumule dix

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré.** Le contrôle `verify-corbeille` §1 emploie `head -3 "$fichier" | grep -q '@spec CRM-077'`.
La fiche `webapp/src/app/RouteCard.tsx` accueille désormais **dix commentaires `@spec`** — les
en-têtes `CRM-037`, `CRM-040`, `CRM-060`, `CRM-085`, `CRM-043`, `CRM-077`, `CRM-041`, `CRM-081`,
`CRM-036` — parce que la route est le point d'ancrage de la fiche d'affaire. `CRM-077` est cité
ligne **11**, comme il doit l'être, mais la fenêtre de trois lignes ne le voit pas.

**Ce que ce n'est PAS.** L'écart n'est pas dans le produit : le commentaire `@spec` est bien là et
il est correct. Il est dans le harnais, qui borne sa lecture à une fenêtre trop étroite pour
plusieurs fichiers pivots. La correction — lire l'en-tête complet du fichier, jusqu'à la première
ligne non-commentaire — appartient à `CRM-077`, unité que le harnais teste.

**SOLDÉE LE 2026-08-25, PAR EXÉCUTION, sous `CRM-077`.** Le rejeu de la série a rendu le même
verdict — `scripts/verify-corbeille.sh --rapide` : **38 contrôles, 1 en échec**, sur ce seul
contrôle. `head -3` est remplacé par une fonction `entete` qui rend les lignes de commentaire et
les lignes vides du fichier **jusqu'à sa première ligne de code**, et rien au-delà. La règle tenue
ne bouge pas : la citation vit dans l'EN-TÊTE. Éprouvé dans les **trois** sens plutôt qu'affirmé :
citation retirée → NON VUE ; citation posée **après** la première ligne de code → NON VUE ;
citation en tête → VUE. La seconde épreuve est celle qui compte : sans elle, élargir la fenêtre
aurait pu se dégrader en « n'importe où dans le fichier », et le contrôle serait devenu
complaisant.

**CE QUI RESTE, ET N'EST PAS CORRIGÉ ICI — VINGT-CINQ AUTRES HARNAIS PORTENT LE MÊME `head -3`.**
Mesuré le même jour : `administration-arborescence`, `board`, `budgets`, `card-costs`,
`change-channel-workflow`, `commentaires`, `couts-ecrans`, `formulaire`, `identites`, `liste`,
`mail-classement`, `mail-dossiers`, `mail-envoi`, `mail-inbound`, `mail-inbox`, `mail-ingestion`,
`mail-outbound`, `mail-resilience`, `move-card-to-channel`, `objectifs-canevas`, `objectifs`,
`onboarding`, `seed-demo`, `snooze`, `timeline`. **Aucun n'est rouge aujourd'hui** : leurs fichiers
citent leur unité dans les trois premières lignes. Le défaut y est donc **latent**, et il se
réveillera exactement comme ici — le jour où un fichier pivot accueillera une unité de plus. Chaque
correction appartient à l'unité que son harnais éprouve (`CLAUDE.md` §13), et les grouper ici
reviendrait à solder vingt-cinq unités sous une seule. L'entrée reste **ouverte pour ce reste**.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close : `scripts/verify-corbeille.sh` lit l'en-tête COMPLET d'un fichier et non ses trois premières lignes (`752d3b48`) ; `verify-formulaire.sh` de même (`fed1de7f`) ; vérifiée (`57826aa6`).

## Consigné le 2026-08-20 — une colonne révoquée qui ressort par le corps d'un refus

### INC-193 — le `details` d'un refus de contrainte rend la ligne ENTIÈRE, `secret_id` compris

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-20**, sur la pile de développement, avec le jeton réel de la lectrice
(`viewer@p2enjoy.test`) obtenu par la véritable route de connexion, en écrivant la spécification de
`CRM-088` (`docs/SPEC-mail-subsystem.md` §21.6).

Un appel légitime à `public.upsert_mail_inbound_account` dont un paramètre viole une contrainte de
table rend `400` et ce corps :

```
{"code":"23514",
 "details":"Failing row contains (a0092531-…, 5eed0000-…-0001, 5eed0000-…-0013,
            Boîte de Farida Nowak, stalwart, 70000, none, viewer@p2enjoy.test,
            540f1223-1111-4f00-9bcc-b277aebc1d35, {INBOX}, folder, {}, 0, pending, …).",
 "message":"new row for relation \"mail_inbound_accounts\" violates check constraint
            \"mail_inbound_accounts_port_borne\""}
```

Le neuvième champ de cette ligne est `secret_id`, et la valeur relevée — `540f1223-…` — est
**exactement** celle que la clé de service lit sur la même ligne, vérifié dans la même mesure.

**Pourquoi c'est un défaut, et non un inconvénient.** `secret_id` est la seule colonne de la table
dont la lecture est **révoquée** à `authenticated` : c'est la preuve de refus n° 6 de
`docs/SPEC-permissions-rls.md` §7, et le §2.3 du sous-système écrit qu'« aucun chemin PostgREST ne
peut l'exposer ». Un `select=secret_id` rend bien `403 / 42501` — mesuré, et le scénario
`e2e/api/comptes-entrants.spec.ts` le tient. Le refus de contrainte est donc un **second chemin**,
que ni la révocation de colonne ni la RLS n'atteignent : le message est produit par PostgreSQL sous
le rôle `security definer` de la fonction, et PostgREST le relaie tel quel.

**Ce que la divulgation vaut, et ce qu'elle ne vaut pas.** Une référence Vault n'est pas un mot de
passe : le schéma `vault` reste entièrement hors de portée d'`anon` et d'`authenticated` (§13.3,
mesuré), et `mail_inbound_account_credentials` n'est accordée qu'à `service_role`. Ce qui fuit est
l'**identifiant** d'un secret, que le §2.3 range pourtant explicitement parmi ce qu'un membre ne
doit pas obtenir — « empêcher un membre du workspace de lire la *référence* du secret d'un
collègue ». La portée exacte est donc : un appelant `authenticated` capable de provoquer un refus de
contrainte sur une ligne obtient la référence du secret de cette ligne.

**Comportement laissé INCHANGÉ** (`CLAUDE.md` §18, `docs/CloudWorker.md` §3.1) : rien n'est corrigé
au passage, et `CRM-088` se borne à ne **jamais** afficher ce corps d'erreur (§21.7, dictionnaire
fermé et repli nommé), ce qui borne la divulgation à qui appelle l'API directement — ce n'est pas
une correction.

**Arbitrage attendu, et il relève de la sécurité des données** (`CLAUDE.md` §26, point 1). Trois
issues, aucune tranchée ici :

1. **la fonction valide avant d'écrire** — elle vérifie les bornes et rend ses propres refus nommés
   (`invalid_port`, `invalid_label`, …) avant que la contrainte de table ne parle. Le message de
   contrainte devient alors inatteignable par le chemin normal, mais la validation est **doublée**
   entre la fonction et la table, ce que le dépôt évite partout ailleurs ;
2. **PostgREST cesse de relayer `details`** pour cette classe d'erreur — réglage global, qui porte
   sur toutes les tables et retire un diagnostic utile aux autres appelants ;
3. **le secret ne vit plus dans une colonne de la ligne** — une table de liaison `(account_id,
   secret_id)` hors du schéma exposé, ce qui est une évolution de schéma qu'aucune unité n'a
   demandée et qui rouvrirait `CRM-052`.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Arbitrée par la **décision 514** (`docs/ARBITRAGES.md:212`) : la divulgation de `secret_id` par le `details` de PostgREST est acceptée en développement et fermée en production par la règle d'écran — aucun corps d'erreur du serveur n'est jamais rendu à l'utilisateur (`CRM-088`, `CRM-089`, dictionnaire fermé).

## Consigné le 2026-08-21 — un focus rendu à un élément détaché, étranger à `CRM-089`

### INC-194 — `ReglagesComptesMail` perd le focus quand son formulaire se referme depuis la commande du bas

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Où.** `webapp/src/app/ReglagesComptesMail.tsx` (`CRM-088`), le retour du focus après
« Annuler » ou après un enregistrement réussi.

**Ce que la règle demande.** `docs/DESIGN_SYSTEM.md` §5.13 : fermer un formulaire rend le focus à
la commande qui l'a ouvert. Le §5.25 précise que ce retour est **différé d'un tour de rendu**,
la commande étant démontée pendant l'ouverture.

**Ce qui se passe, et la cause est structurelle.** Deux commandes peuvent ouvrir ce formulaire, et
elles n'ont pas le même sort :

- celle d'une **ligne** (`configurer-compte`) reste montée — la liste ne disparaît pas —, donc son
  nœud est encore dans le document à la fermeture, et le focus lui revient correctement ;
- celle du **bas** (`ouvrir-configuration`) s'**exclut** du formulaire (§5.23, « la commande et lui
  s'excluent ») : son nœud est **détruit** à l'ouverture. La référence capturée au clic pointe
  alors un élément détaché du document, et `focus()` sur un tel élément **ne fait rien** — le focus
  retombe sur `<body>`.

**Mesuré le 2026-08-21**, en écrivant la preuve de composant de `CRM-089`, dont l'écran est bâti
sur le même patron : l'assertion « le focus revient à `ouvrir-identite` » échoue, `document.activeElement`
valant `<body>`. Le même geste sur la commande d'une **ligne** réussit — c'est d'ailleurs le seul
que la preuve de `CRM-088` exerce (`ReglagesComptesMail.test.tsx`, « entre le focus dans le premier
champ, et le rend à la commande à la fermeture », qui clique `configurer-compte`). L'absence de
preuve sur l'autre chemin est la raison pour laquelle le défaut n'avait pas été vu.

**Portée.** Accessibilité au clavier (`CLAUDE.md` §22). Une personne qui ouvre le formulaire depuis
la commande du bas, puis l'annule, perd sa position dans la page et doit re-tabuler depuis le début
du document. Aucune donnée n'est en jeu, aucune règle d'autorisation.

**Le remède est connu et déjà appliqué ailleurs** : `webapp/src/app/ReglagesIdentitesMail.tsx`
(`CRM-089`) fait porter à la commande du bas sa **propre** référence, que React réassigne au nœud
neuf quand elle remonte, et ne retient dans l'origine que **laquelle** des deux commandes a ouvert.
Aucune temporisation n'est employée. La correction de `CRM-088` consiste à transposer ce patron, et
à ajouter la preuve de composant qui manque sur ce chemin.

**Laissé INCHANGÉ** conformément à `CLAUDE.md` §18 et au §3.1 de `docs/CloudWorker.md` : le défaut
appartient à `CRM-088`, close depuis la décision 495, et le corriger au passage sortirait du
périmètre de la session. Il n'est ni masqué, ni contourné.

**CLOSE le 2026-11-25 — INC-194, session `p2enjoy-crm-dd`.** `ReglagesComptesMail` transpose le patron de `ReglagesIdentitesMail` : la commande du bas (et celle de l'état vide) porte sa propre
référence, l'origine retient laquelle des deux a ouvert, et le nœud est relu après le rendu qui l'a remonté. **Preuves** : deux tests de composant ajoutés — commande du bas, commande de l'état vide —,
**rouges avant** (2 échecs, `document.activeElement` = `<body>`), 36/36 verts après ; deux scénarios E2E au clavier dans le vrai navigateur (`reglages-comptes-mail.spec.ts`, 9/9 verts) ;
`typecheck` sans erreur ; `docs/DESIGN_SYSTEM.md` §5.34 écrit la règle des deux commandes. Aucun changement visuel.

**Statut : clos.**

### INC-195 — `scripts/verify-copie-workflow.sh` laissait `move_card` amputée du lot G

**CLOSE le 2026-08-21.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte ET close le 2026-08-21 (décision 497), parce qu'elle vit dans un fichier de la session
qui l'a trouvée** — même geste que la décision 447 pour INC-153 et que la décision 448 pour
INC-154, dont ceci est la **quatrième occurrence**.

**Ce qui a été mesuré.** `scripts/verify-copie-workflow.sh` rejoue quatre fois
`supabase/migrations/0019_transition_required_fields.sql`, dont le §7 REDÉFINIT `public.move_card`.
La 19 n'en est plus la dernière autorité depuis le lot G (`0035_commentaires_lot_g.sql`), qui y
ajoute `app.btrim_blancs` (INC-052), la borne de longueur du motif (n° 5 bis) et la CONSERVATION du
motif dans `card_comments` (INC-048). Le harnais sortait donc sur une fonction amputée de ces trois
acquis, **en annonçant « 29 contrôles, aucune anomalie »**.

Le défaut a été trouvé par un enchaînement, non par une lecture : `scripts/verify-move-card.sh`,
vert lancé seul, rendait **8 assertions en échec sur 82** lancé derrière celui-ci. Isolé harnais par
harnais, l'état de `move_card` relevé après chacun : `verify-cards`, `verify-valeurs-champs`,
`verify-colonnes-protegees` et `verify-timeline` le laissent intact ; `verify-copie-workflow` non.

**Ce que ce n'est PAS.** Une régression de `move_card` — une session qui aurait rejoué la série dans
cet ordre l'aurait pourtant lue ainsi.

**Corrigé** : chaque rejeu de la 19 est suivi du lot G, exactement comme
`scripts/verify-valeurs-champs.sh` le fait depuis la décision 448. **Constaté** : `move_card` porte
`btrim_blancs` avant comme après, et `verify-move-card.sh` rend **57 contrôles, aucune anomalie**
lancé derrière.

**Statut : close.**

### INC-196 — `scripts/verify-move-card.sh` déposait un commentaire à chaque exécution

**CLOSE le 2026-08-21.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte ET close le 2026-08-21 (décision 497)**, dans le fichier de l'unité de la session.

**Ce qui a été mesuré.** La ligne l du contrat d'API appelle `move_card` avec le motif
« Budget reporté en 2027 » pour éprouver le sens du SUCCÈS. Écrit à une époque où le motif était
**perdu** (INC-048), cet appel ne laissait rien. Depuis le lot G, `move_card` CONSERVE le motif dans
`card_comments` : chaque exécution du harnais ajoutait donc **une ligne** au jeu de démonstration,
sans que rien ne le dise. MESURÉ sur une base fraîchement seedée : deux lignes après deux
exécutions, cinq commentaires seedés devenus sept.

Ce n'est pas le résidu d'une interruption, comme celui de la décision 495 : c'est un résidu du
chemin **nominal**, et il croissait sans borne. Il a été trouvé par `scripts/verify-manual.sh`, deux
unités plus loin, qui annonçait « le manuel dit 5, la base dit 7 » — un harnais doit constater
lui-même qu'il ne laisse rien derrière lui.

**Corrigé** : le motif est retiré par le propriétaire — `card_comments` n'ouvre aucun `DELETE` au
client, et c'est très bien ainsi. **Et l'invariant qui manquait est posé** : la section 7 du harnais
compare désormais la population de `card_comments` à son instantané d'ouverture, de sorte qu'un
résidu de cette famille se dénonce lui-même à l'exécution suivante.

**Statut : close.**

### INC-197 — deux harnais appelaient `docker compose up` nu, et cassaient MinIO pour la suite de la série

**CLOSE le 2026-08-21.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte ET close le 2026-08-21 (décision 497).**

**Ce qui a été mesuré.** `scripts/verify-colonnes-protegees.sh` et
`scripts/verify-move-card-to-channel.sh` rejouent le `migrations-runner` par
`docker compose up --force-recreate migrations-runner`, **sans `--env-file` ni le second fichier de
composition**. C'est le cas exact que la décision 471 a mesuré et que `docs/CloudWorker.md` §2.2 bis
documente comme coûteux : un appel nu ne voit que `docker-compose.yml` et **recrée avec la
configuration de base les conteneurs qu'il touche**.

Constaté ce jour après avoir lancé `verify-colonnes-protegees.sh` : `storage` et `db` ne citaient
plus qu'UN fichier dans `com.docker.compose.project.config_files`, quand les quinze autres en
citaient deux. `storage` avait perdu `AWS_ACCESS_KEY_ID: ${MINIO_ROOT_USER}`, que seul le fichier
`dev` pose, et MinIO refusait ses identifiants — `InvalidAccessKeyId`. Conséquence pour la série :
`scripts/verify-preuves-refus.sh` rendait **« la preuve n° 9 n'est pas exercée »**, un verdict qui
ne parle ni des pièces jointes, ni du produit. La pile réparée par `./runDev.sh` et le seed, le même
harnais rend **22 contrôles, aucune anomalie**.

**Corrigé** dans les deux fichiers : la commande complète, avec `--env-file .env` et les deux
fichiers de composition. La note du §2.2 bis est recopiée à côté de chaque appel, avec la mesure du
jour, pour qu'un futur raccourci se heurte à l'explication plutôt qu'à un silence.

**Statut : close.**

### INC-198 — `verify-change-channel-workflow.sh` laisse `card_events` SANS `workflow_changed`, et la migration 20 ne sait pas se rejouer seule

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-21 (décision 499).**

**Ce qui a été mesuré**, pile fraîche levée par `./runDev.sh` et seed appliqué, ce harnais lancé
**seul** en deuxième position derrière `verify-stack.sh` (lecture seule) : **23 contrôles,
2 en échec** — « pgTAP reste rouge après restauration » et « l'API ciblée reste rouge après
restauration ». Les six dégradations ont bien mordu ; c'est la restauration qui ne restaure pas.

La cause est relevée en base, pas déduite. Après l'exécution :

```
select pg_get_constraintdef(oid) from pg_constraint where conname='card_events_type_check';
CHECK ((type = ANY (ARRAY['created', 'moved', 'assigned', 'channel_changed', 'archived',
                          'unarchived', 'trashed', 'restored', 'field_changed']))) NOT VALID
```

Neuf valeurs, et `workflow_changed` absente — c'est-à-dire **exactement la dégradation** que le
harnais pose à sa quatrième épreuve. Toute écriture serveur de la trace échoue dès lors en `23514` :

```
ERROR: new row for relation "card_events" violates check constraint "card_events_type_check"
CONTEXT: SQL function "card_event_ecrire"
PL/pgSQL function public.change_channel_workflow(uuid,uuid,jsonb,boolean) line 161
```

**Deux défauts distincts se superposent, et le second est le plus coûteux.**

1. `appliquer_migration()` rejoue `supabase/migrations/0020_change_channel_workflow.sql` **seule**.
   C'est la violation du §3.5 de `docs/SPEC-test-harness.md`, cinquième occurrence de la famille
   d'INC-154 après INC-142, INC-153 et INC-195.
2. **Rejouer la 20 ne restaure même pas son propre ajout**, et c'est la mesure qui le dit. Sa
   convergence est gardée par la seconde garde d'INC-144 : elle ne s'applique **que si** aucune
   ligne de `card_events` ne porte un type hors des dix qu'elle connaît. Or le seed en produit —
   `mail_received`, `mail_sent`, `snoozed`, `woken`. Sur une base seedée, le `do $$ … $$` de la 20
   est donc un **NO-OP silencieux** : le harnais croit restaurer, et ne restaure rien. Le rejeu
   complet du répertoire par le `migrations-runner`, lui, rend les **quatorze** valeurs, la
   contrainte redevenant `VALID` par surcroît.

**Conséquence pour la série.** Tout ce qui s'exécute derrière ce harnais mesure un produit dont la
trace de changement de workflow est refusée en base. C'est un des mécanismes que la décision 495
rangeait sous « ordre de série » sans en nommer la cause.

**Statut : ouverte** — correction dans la même session, sous `CRM-019`.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close (`0dd4e5ae`) : voir l'index « Retirées » (ligne `INC-198`, correction par la décision 499).

### INC-199 — `verify-transition-required-fields.sh` rejoue la migration 19 et ramène `move_card` avant le lot G

**CLOSE le 2026-08-21** — décision 499 : `verify-transition-required-fields.sh` restaure par le runner complet (`docs/BACKLOG.md`, « HARNAIS REPRIS LE 2026-08-21 »).

**Ouverte le 2026-08-21 (décision 499).**

**Ce qui a été mesuré**, ce harnais lancé sur une base restaurée par le `migrations-runner` :
**24 vérifications, 1 anomalie** — « l'empreinte change après rejeu ». Son empreinte couvre, entre
autres objets, la définition de `public.move_card` ; `appliquer_migration()` rejoue
`supabase/migrations/0019_transition_required_fields.sql`, qui **définit** `move_card`, alors que
le lot G (`0035_commentaires_lot_g.sql`) en est la dernière autorité depuis l'arbitrage de la
décision 367.

C'est **le cas exact d'INC-195**, corrigée le même jour sur `verify-copie-workflow.sh` : les deux
harnais rejouent la même migration 19, et un seul avait été repris. Le contrôle d'empreinte de ce
harnais **avait donc raison** — il dénonçait le harnais lui-même, non le produit.

**Conséquence pour la série** : `move_card` reste amputée de `app.btrim_blancs`, de la borne de
longueur et de la conservation du motif pour tout ce qui s'exécute ensuite.

**Statut : ouverte** — correction dans la même session, sous `CRM-018`.

### INC-200 — `verify-channels.sh` REND À `authenticated` l'`UPDATE` de table sur `public.channels`, que la corbeille avait révoqué

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-21 (décision 499).** Défaut d'AUTORISATION, et le plus grave des trois.

**Ce qui a été mesuré.** Base restaurée par le `migrations-runner`, empreinte des privilèges de
`public.channels` relevée, puis `rejouer_migrations()` du harnais reproduit à l'identique —
`0004_channels.sql` puis `0010_droits_fins.sql`, la « liste manuelle de migrations suivantes » que
le §3.5 de `docs/SPEC-test-harness.md` interdit précisément. Une seule ligne diffère :

```
> priv:authenticated:UPDATE
```

`0004_channels.sql` accorde l'`UPDATE` au niveau **TABLE**. `0037_corbeille.sql` l'a délibérément
remplacé par une **énumération de colonnes**, en écrivant pourquoi : « un privilège accordé au
niveau TABLE implique toutes les colonnes, y compris futures ». La colonne que l'énumération
exclut est relevée en base, elle n'est pas supposée :

```
select attname from pg_attribute where attrelid='public.channels'::regclass … et hors de la liste
=> deleted_by
```

**Conséquence, et elle n'est pas théorique.** Après une exécution de `verify-channels.sh`, tout
compte `authenticated` peut écrire `channels.deleted_by` par un `PATCH` direct — c'est-à-dire
falsifier l'audit de mise en corbeille que `CRM-077` a livré, et que la révocation de la 37
protégeait. L'état persiste jusqu'au prochain rejeu complet du répertoire. C'est un
**relâchement d'autorisation introduit par un harnais de preuves**, et tout ce qui s'exécute
derrière lui mesure une surface d'écriture plus large que celle que le dépôt décrit.

`scripts/verify-tracks.sh` porte le même motif sur `public.tracks`, que la 37 traite dans le même
geste : **non vérifié dans cette session**, faute de budget — ce harnais est l'un de ceux que la
décision 495 a vus atteindre le plafond de 20 min.

**Statut : ouverte** — correction dans la même session, sous `CRM-021`.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close (`0dd4e5ae`) : voir l'index « Retirées » (ligne `INC-200`) ; `verify-channels.sh` et `verify-tracks.sh` restituent l'état courant.

### INC-201 — la preuve n° 14 de `verify-auth.sh` figeait une absence que `CRM-022` a comblée

**CLOSE le 2026-08-21.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte ET close le 2026-08-21 (décision 499).** Onzième occurrence du mécanisme de la
décision 51, et famille exacte d'INC-191.

**Ce qui a été mesuré.** Ce harnais exigeait, jeton réel en main,
`GET /rest/v1/profiles?select=id` → « 200 et zéro ligne », et son commentaire disait le motif :
« sans politique, la lecture rend zéro ligne ». Il rendait **`200 [{"id":"a90c96fe-…"}]`** — une
ligne, l'identifiant du compte jetable que le harnais venait lui-même de créer.

`public.profiles` porte désormais deux politiques, relevées en base :

```
profiles_lecture_equipe | SELECT | id = auth.uid() OR (le profil est membre d'un de mes workspaces)
profiles_maj_propre     | UPDATE | id = auth.uid()
```

`profiles_lecture_equipe` est livrée par `CRM-022`. Le compte jetable n'appartient à aucun
workspace : il voit donc exactement UNE ligne, la sienne. Le produit n'a rien perdu ; c'est
l'assertion qui mesurait l'âge du modèle d'autorisation.

**Retournée, jamais retirée.** Elle cesse de constater une absence et mesure ce que la politique
GARANTIT, ce qui est strictement plus fort : le jeton est accepté, il positionne la bonne identité,
et il n'ouvre **rien de plus** — une ligne, et c'est `sub`. Une politique relâchée sur `profiles`
la rendrait rouge, là où l'ancienne rédaction ne pouvait plus rien dire du produit. Rejoué :
`scripts/verify-auth.sh` rend **62 contrôles, aucune anomalie**.

**Statut : close.**

### INC-202 — `verify-mail-sync.sh` était rouge d'un `pytest` absent de l'hôte, pas d'un défaut

**CLOSE le 2026-08-21.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte ET close le 2026-08-21 (décision 499).** Consignée pour qu'une session suivante ne relise
pas ce rouge comme une régression.

**Ce qui a été mesuré.** Le harnais rendait **1 contrôle en échec sur 61** — « pytest
`mail-sync/tests` échoue » —, et la ligne suivante du journal donnait la cause en clair :
`/usr/local/bin/python3: No module named pytest`. Le checkout de départ ne porte aucune dépendance
Python, ce que le §2.1 ter de `docs/CloudWorker.md` documente déjà et dont il donne le remède.
Après `python3 -m pip install --cert /root/.ccr/ca-bundle.crt -r mail-sync/requirements-dev.txt`,
le même harnais rend **61 contrôles verts**.

Ce n'est ni un verdict rouge du produit, ni une preuve : c'est une condition d'hôte non remplie.
Aucun fichier du dépôt n'est modifié à ce titre.

**Statut : close.**

### INC-203 — quatre tests unitaires figent une date rendue dans le fuseau de l'HÔTE

**CLOSE le 2026-08-25** — décision 508 : l'échéance des tests est construite en heure locale, `TZ=Pacific/Auckland` vert (4 échecs avant) ; le produit était juste.

**Ouverte le 2026-08-24 (décision 503).** Consignée par la session `CRM-061` tranche 2, en écrivant
`scripts/verify-ma-journee.sh`. **Étrangère à cette unité**, et la ligne de base est établie par
mesure : la session n'a touché aucun fichier de `webapp/`, et les quatre tests échouent sur le
dépôt tel qu'il est à `HEAD`.

**Ce qui a été mesuré.** `npm run test:unit` est **vert** sur cet hôte, qui est réglé en `UTC`.
Rejoué sous `TZ=Pacific/Auckland`, il rend **4 échoués sur 2449**, dans trois fichiers :

| Fichier | Unité | Ce qui échoue |
|---|---|---|
| `webapp/src/lib/sommeil-card.test.ts` | `CRM-081` | `formaterEcheanceSommeil('2026-08-26T12:00:00Z')` rend `27/08/2026`, le test attend `26/08/2026` |
| `webapp/src/app/EnTeteCard.test.tsx` | `CRM-081` | deux scénarios de la pastille de sommeil, sur la même date rendue |
| `webapp/src/lib/timeline.test.ts` | `CRM-044` | l'échéance en date courte pour `snoozed` et `woken` |

**La cause est unique, et ce n'est pas un défaut du produit.** `formaterEcheanceSommeil` rend la
date dans le fuseau du **lecteur**, ce que le produit doit faire — une échéance affichée est celle
de la montre de qui la lit. `2026-08-26T12:00:00Z` est bien le **27** à Auckland. Ce sont les
**tests** qui figent la date d'un hôte en UTC : ils écrivent une échéance en `Z` et attendent le
jour civil UTC, ce qui n'est vrai que sur un hôte dont le fuseau ne décale pas la journée.

**Conséquence.** Le verdict de ces quatre tests dépend du fuseau de la machine qui les exécute, ce
qui est la même famille de défaut que la décision 501 pour l'ancienneté : une preuve dont le
résultat dépend de l'environnement plutôt que du code. Sur cet hôte, aucun rouge n'apparaît, et
c'est pourquoi le défaut a survécu.

**CORRIGÉE LE 2026-08-25, décision 508**, sur demande explicite du responsable, et par la seconde
des deux voies nommées ci-dessous : **l'échéance est construite en heure locale**. `new Date(2026,
7, 26, 12, 0, 0)` est midi LOCAL du 26 août, donc le 26 août sous tout fuseau ; le produit continue
de rendre la date dans le fuseau du lecteur, ce qu'il doit faire, et c'est l'attente qui cesse de
dépendre de la montre de l'hôte. Aucune ligne de `webapp/src/lib/sommeil-card.ts` ni de
`timeline.ts` n'est touchée : le défaut était dans les preuves.

**Le quatrième cas est devenu PLUS STRICT au passage.** « une échéance usuelle envoie une date
FUTURE, et la pastille naît de la ligne rendue » renvoyait, dans sa réponse simulée, la **même**
date que celle envoyée par l'écran : une pastille recomposée depuis la saisie serait passée pour
juste. La ligne rendue porte désormais une date **différente** (15/09 contre 19/08 envoyé), ce qui
fait dire à l'assertion exactement ce que son commentaire annonçait.

**Mesuré après correction** : les trois fichiers rendent `99 passés` sous `UTC`,
`Pacific/Auckland`, `America/Los_Angeles` et `Asia/Kolkata` ; `npm run test:unit` rend
**77 fichiers / 2551 tests** sous `UTC` comme sous `Pacific/Auckland`, là où ce dernier rendait
quatre échecs.

*Formulation d'origine, conservée* : la correction tient dans les tests eux-mêmes, et appartient à
`CRM-081` et à `CRM-044`.

**Ce que la session a fait à la place.** `scripts/verify-ma-journee.sh` rejoue sous fuseau décalé
les **deux seules** suites de `CRM-061`, et son en-tête écrit pourquoi : rejouer la suite entière
rendrait un rouge qui ne dirait rien des bornes de la journée, et pire, ferait passer sa
dégradation D9 pour détectée alors qu'elle ne l'aurait pas été.

**Statut : ouverte.** Relève de `CRM-081` et de `CRM-044`.

### INC-204 — deux classes de plus n'existent pas dans le CSS produit, sur d'autres écrans qu'INC-130

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-24 (décision 503).** Mesurée par `scripts/verify-ma-journee.sh` en campagne
complète, dont le contrôle de classes balaie **tout** `webapp/src`. **Étrangère à `CRM-061`** : le
même contrôle nomme ses trois classes et leurs fichiers, et aucun n'appartient à cette unité —
vérifié fichier par fichier.

**Ce qui a été mesuré.** Sur **316** classes relevées dans `webapp/src`, **trois** manquent au CSS
produit :

```
classes absentes du CSS produit : h-10 py-0.5 text-text-1
```

`text-text-1` est **INC-130**, déjà ouverte et portée par `CRM-076`. Les **deux autres sont
nouvelles**, et elles ne relèvent pas du même écran :

| Classe | Fichier | Unité |
|---|---|---|
| `h-10` | `webapp/src/app/EnTeteCard.tsx:936` | `CRM-081` |
| `py-0.5` | `webapp/src/components/ui/Sommeil.tsx:99` et `webapp/src/app/BlocCoutsCard.tsx:681` | `CRM-081`, `CRM-057` |

**La cause est celle d'INC-130, sur une autre échelle.** Le §11 du design system dit qu'une classe
dont le jeton n'est pas déclaré n'est **pas engendrée, en silence** : la règle ne s'applique pas, et
rien ne le signale. `h-10` demande une hauteur fixe que l'échelle des tailles ne déclare pas —
là où le dépôt écrit `min-h-[var(--size-target)]` —, et `py-0.5` un demi-pas d'espacement que
l'échelle du §3 ne porte pas non plus, ses pas commençant à `1`.

**Conséquence visible** : le champ de l'en-tête de fiche et les deux pilules concernées rendent leur
hauteur et leur rembourrage par défaut, et non ceux que leur code annonce. Aucune capture existante
ne le dénonce, ce qui est précisément le silence que le §11 décrit.

**Comportement INCHANGÉ, et rien n'est corrigé ici** (`docs/CloudWorker.md` §3.1). La correction —
remplacer chaque classe par le jeton déclaré de son échelle, puis reprendre la capture concernée —
appartient à `CRM-081` et à `CRM-057`.

**SOLDÉE LE 2026-08-25 — décision 509.** Les deux classes sont réécrites en **valeur arbitraire
assumée**, forme que le §11 prescrit et que le dépôt emploie déjà ; aucune n'est inventée ici, chacune
reprend celle d'un frère du même dépôt :

| Classe | Fichier | Écrite désormais | Modèle repris |
|---|---|---|---|
| `h-10` | `webapp/src/app/EnTeteCard.tsx` | `min-h-[var(--size-target)]` | `RouteInbox.tsx` — le **même** champ `datetime-local` de mise en sommeil |
| `py-0.5` | `webapp/src/components/ui/Sommeil.tsx` | `py-[2px]` | `BlocContactsCard.tsx`, `AdministrationWorkflows.tsx` (4 occurrences) |
| `py-0.5` | `webapp/src/app/BlocCoutsCard.tsx` | `py-[2px]` | idem |

**MESURÉ par le contrôle qui avait dénoncé le défaut**, `scripts/lib/classes-css.mjs`, sur le CSS
réellement produit par `npm run build` :

```
avant : classes citées : 316 — absentes : h-10 py-0.5 text-text-1
après : classes citées : 314 — absentes : text-text-1
```

Le reliquat `text-text-1` est **INC-130**, portée par `CRM-076`, et il est laissé inchangé.

**UNE ATTRIBUTION DE CETTE ENTRÉE ÉTAIT FAUSSE, et elle est corrigée sur mesure.** Le tableau
ci-dessus rangeait `BlocCoutsCard.tsx` sous `CRM-057` ; l'en-tête `@spec` du fichier cite
`CRM-085` — « lignes de coût d'une affaire, TRANCHE 2 ». `CRM-057` n'y est pour rien. Les trois
fichiers relèvent donc de `CRM-040` (`EnTeteCard.tsx`), `CRM-081` (`Sommeil.tsx`) et `CRM-085`
(`BlocCoutsCard.tsx`).

**Statut : close.** Voisine d'INC-130, qu'elle ne remplace pas et qui reste ouverte.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close (`6227371f`, `dd51551c`) : `h-10` et `py-0.5` sont réécrites en valeur arbitraire assumée ; le relevé des classes absentes tombe de trois à une, puis à zéro avec INC-130.

## Consignées le 2026-08-24 — deux références fausses trouvées en spécifiant la tranche 3 de `CRM-062`

### INC-206 — `docs/SPEC-relances.md` renvoyait à un « chapitre 30 » que le manuel ne peut pas avoir

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Constat.** L'en-tête de `docs/SPEC-relances.md` et son §7.3 écrivaient, depuis la tranche 1 :
« Manuel : `docs/manual.md` chapitre 30 ». La référence est reprise telle quelle par
`docs/BACKLOG.md` (ligne de découpage de `CRM-062`) et par deux entrées de `docs/JOURNAL.md`.

**Mesure.** `docs/manual.md` numérote ses chapitres **de 1 à 6**, avec des suffixes latins pour les
insertions : `1 bis`, `3 ter`, `3 quater`, `4`, `5 bis`, `5 septies`, `6`. Il n'existe aucun
chapitre au-delà de 6, et la convention du document n'en permet aucun : un chapitre 30 supposerait
une renumérotation entière que personne n'a prise.

**Ce que c'était.** Un repère d'intention — « il faudra un chapitre » — écrit sous la forme d'une
adresse. Une spécification qui cite une adresse inexistante fait chercher un document absent, et
c'est exactement ce qu'une session future aurait fait.

**Résolution.** La tranche 3 lui donne son adresse réelle : **`3 quinquies`**, immédiatement après
`3 quater` « Ma journée », pour le motif écrit au §10.13 — les deux écrans répondent à la même
question et s'enseignent l'un après l'autre. Les deux occurrences de `docs/SPEC-relances.md` sont
corrigées dans le même changement que cette entrée.

**Ce qui n'est PAS corrigé, et c'est délibéré** : les deux entrées de `docs/JOURNAL.md` gardent leur
texte. Le journal est une trace chronologique, et réécrire ce qu'une session a réellement écrit
ferait perdre le fait que la référence a vécu fausse pendant deux tranches.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close : voir l'index « Retirées » (ligne `INC-206`) — la référence au « chapitre 30 » est corrigée dans `docs/SPEC-relances.md`.

### INC-207 — la relance de la tranche 2 est écrite en base et se lit « Événement »

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Constat, relevé par lecture du produit le 2026-08-24**, en spécifiant la surface :

- `webapp/src/lib/timeline.ts` déclare `TYPES_EVENEMENT` avec **treize** valeurs ; `stalled`, écrite
  par `app.relancer_cards_figees()` depuis la migration `0054`, n'en fait pas partie ;
- `FAMILLE_PAR_TYPE` ne la range nulle part : `familleDe('stalled')` tombe sur son repli documenté
  et rend `cycle` ;
- `webapp/src/i18n/fr.ts` ne porte aucune clé `timeline.event.stalled` : le fil rend
  `timeline.event.unknown`, dont le texte est le mot **« Événement »**.

**Le repli a fait son travail** — « un événement inconnu doit rester **visible** : c'est une
mémoire » —, et c'est ce qui a évité un `undefined` à l'écran. Le défaut n'est pas là.

**Le défaut est un écart entre la spécification et le produit.** Le §9.1 de `docs/SPEC-relances.md`
écrit qu'une relance « est un fait inscrit dans le produit, que l'utilisateur rencontre **en ouvrant
la timeline de son affaire** ». Une ligne intitulée « Événement », sans détail, ne tient pas cette
promesse : la tranche 2 a livré la moitié de sa propre spécification.

**Pourquoi la tranche 2 ne l'a pas vu.** Son §9.10 énumère ses preuves attendues et écrit, pour
l'interface : « **Aucun** : la tranche 2 ne livre aucun écran. L'absence est nommée, non compensée ».
L'énoncé est vrai — elle n'a livré aucun écran — et il est **insuffisant** : elle a livré une donnée
que des écrans existants rendent déjà. Le manque était donc invisible à sa propre grille de preuves.

**Résolution.** La sous-tranche **3b**, spécifiée au §10.3 avant sa première ligne de code : le type
est **nommé** parmi quatorze, **rangé** explicitement dans `cycle` — la valeur qu'il obtenait par
repli devient une valeur choisie —, **traduit** « Relance automatique », et son détail compose les
deux clés de son `payload` par une clé de traduction, jamais par concaténation.

**Leçon de méthode, et elle vaut au-delà de cette unité** : « cette tranche ne livre aucun écran »
ne dispense pas de demander ce que les écrans **déjà livrés** feront de la donnée qu'elle ajoute.

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close par livraison (`c48b64a7`, `CRM-062` tranche 3b) : la relance n'est plus un « Événement » anonyme dans le fil ; nom, rangement et traduction du type `stalled` posés, départ d'un message nommé (`afe31159`).

### INC-208 — les SIX routes transverses écrivent « Aucun channel » là où aucun track n'est ouvert

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Constat, MESURÉ le 2026-08-24** sur la pile debout et seedée, session de l'administratrice, en
attendant `networkidle` avant chaque comptage :

```
/ma-journee      -> onglets-vides x1
/contacts        -> onglets-vides x1
/couts           -> onglets-vides x1
/objectifs       -> onglets-vides x1
/affaires-figees -> onglets-vides x1
/reglages        -> onglets-vides x1
```

La barre d'onglets du §4 du design system décrit « les channels du **track courant** ». Sur une
route transverse, il n'y a pas de track courant : `slugTrack` vaut `undefined`, et `TabBar` rend
alors son état vide, « Aucun channel ». Le comportement est **écrit** dans le composant — « Hors
d'une route de track, il n'y a ni channel ni coûts à proposer : l'état vide reste seul » — donc il
n'est pas accidentel.

**Pourquoi c'est consigné plutôt que corrigé.** « Aucun channel » énonce un **manque** là où il n'y
a qu'une **absence de contexte** : un lecteur peut comprendre que son espace de travail n'en porte
aucun, alors que la barre latérale en montre trois juste à côté. La distinction entre « il n'y en a
pas » et « il n'y a pas lieu d'en montrer » est celle que le §5.9 tient déjà entre une cellule vide
et un fait à nommer.

**Elle est ÉTRANGÈRE à `CRM-062`**, et la mesure ci-dessus le prouve : les six routes se comportent
à l'identique, dont cinq livrées avant cette unité. Une première mesure prise **sans attendre le
chargement** avait rendu `0` pour deux d'entre elles et donnait à croire que `/affaires-figees` était
un cas particulier — elle est écrite ici parce qu'une mesure trop rapide est exactement la façon dont
on consigne un faux constat.

**Le comportement est laissé INCHANGÉ** (`CLAUDE.md` §18) : la corriger toucherait `AppShell` et
`TabBar`, qui appartiennent à `CRM-007` et `CRM-021`, et dépasserait l'unité autorisée
(`CLAUDE.md` §13). L'arbitrage attendu du responsable : la barre doit-elle être **absente** hors
d'une route de track, ou dire autre chose ?

**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Corrigée par `CRM-131` (`fbbb0a6f`) : voir INC-157.

### INC-209 — deux preuves d'interface accumulent leurs propres écritures et ne sont pas rejouables

**CLOSE le 2026-08-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Constat, MESURÉ le 2026-08-24** en rejouant la campagne d'interface deux fois dans la même
session, sans qu'une ligne du dépôt n'ait bougé entre les deux :

| Passage | Verdict de `e2e/ui/commentaires-gestes.spec.ts` |
|---|---|
| 1 (campagne) | **1 échec** — `:224`, « les deux actions sont atteignables AU CLAVIER » |
| 2 (fichier seul) | **3 échecs** — `:106`, `:198`, `:224` |
| 3 (après `apply-seed.sh`) | **3 échecs**, identiques |
| 4 (après retrait des commentaires **non seedés**) | **8 passés, aucun échec** |

**La cause est nommée, et elle est dans la preuve.** Le message de Playwright la donne mot pour mot :

```
Error: strict mode violation: getByTestId('actions-commentaire') resolved to 2 elements:
  1) … 'Camille Aubert 24/08/2026 23:24 Modifier Supprimer Geste 1787613876264-'
  2) … 'Camille Aubert 24/08/2026 23:38 Modifier Supprimer Geste 1787614732293-'
```

Les **deux** portent le préfixe « Geste » suivi d'un horodatage : ce sont deux commentaires écrits
par **deux exécutions différentes de cette suite**. Le scénario publie un commentaire, puis désigne
ses commandes par un `getByTestId('actions-commentaire')` **non porté sur sa carte** — locator qui
résout donc toutes les cartes dont l'appelant est l'auteur. Il ne tient que tant que Camille n'a
**qu'un** commentaire sur cette affaire.

**`apply-seed.sh` ne le rattrape pas, et c'est cohérent avec ce qu'il promet.** Il est convergent
sur les **cinq** commentaires seedés, dont les identifiants sont stables et commencent par `5eed` ;
un commentaire créé par une preuve porte un identifiant neuf, qu'aucune ligne du seed ne connaît, et
il survit donc à une réapplication. Mesuré : `5|1` — cinq seedés, un ajouté — juste avant le
passage 4.

**Ce n'est PAS une régression de `CRM-062`**, et la mesure le montre de deux façons : le passage 4
est vert sans qu'aucune ligne du dépôt n'ait été touchée entre les passages 3 et 4 — seul l'état de
la base a changé —, et cette unité ne touche aucun module de commentaire.

**Le comportement est laissé INCHANGÉ** (`CLAUDE.md` §18) : la correction appartient à `CRM-043`, qui
porte cette suite, et deux voies existent — porter le locator sur la carte du commentaire que le
scénario vient de publier, ou faire nettoyer ses écritures par la suite elle-même. Choisir entre les
deux dépasse l'unité autorisée (`CLAUDE.md` §13).

**Conséquence pratique pour les sessions suivantes, et elle vaut d'être écrite** : une campagne
d'interface rejouée **deux fois** sans retirer les commentaires non seedés rendra un verdict rouge
qui ne dit rien du produit. Le retrait est une commande, et elle est sans risque sur le profil de
développement :

```
delete from public.card_comments where id::text not like '5eed%';
```

#### Le SECOND cas, trouvé par la campagne suivante : `administration-arborescence.spec.ts`

La campagne rejouée depuis l'état de commentaires rendu au seed a rendu **588 passés, 2 échecs** —
et les deux échecs avaient **changé de fichier** : `authentification.spec.ts`, lignes 85 et 402. Ils
se reproduisent **en isolement**, ce qui écarte d'emblée l'ordonnancement de campagne d'INC-205.

La cause est de la même famille, et la mesure la donne sans ambiguïté :

```
Locator: getByTestId('entree-track')
Expected: 3    Received: 4
```

Relevé en base :

| Track | Seedé ? | Vivant ? |
|---|---|---|
| `conseil-ia`, `formation`, `studio-web` | oui | oui |
| `pipeline-2024` | oui | oui, mais **archivé** |
| `legacy-2023` | oui | non — **en corbeille**, c'est le contrat du §10.4 bis de `CRM-077` |
| **`cree-par-admin`** | **NON** | oui |

`e2e/ui/administration-arborescence.spec.ts` crée un track nommé `cree-par-admin` et ne le retire
pas. Il porte un identifiant neuf, qu'aucune ligne du seed ne connaît : l'administratrice en voit
donc **quatre** au lieu de trois au passage suivant.

**Retiré, la suite rend 8 passés, aucun échec** — sans qu'aucune ligne du dépôt n'ait bougé entre
les deux mesures. C'est la contre-épreuve, et elle établit que ni `CRM-062`, ni son entrée de
navigation ne sont en cause : l'assertion porte sur les **pilules de track**, que cette unité ne
touche pas.

**La règle générale que ces deux cas donnent, et qui vaut au-delà d'eux** : une preuve d'interface
qui ÉCRIT dans la base de développement doit reprendre ses écritures, ou les rendre reconnaissables
au seed. `apply-seed.sh` est **convergent sur les lignes qu'il pose**, et il n'a jamais prétendu
nettoyer ce que d'autres écrivent. La commande de remise à zéro est, pour les deux :

```
delete from public.card_comments where id::text not like '5eed%';
delete from public.tracks         where id::text not like '5eed%';
```


**CLOSE le 2026-11-25 — tri des fiches INC-123 à INC-209 (session `p2enjoy-crm-dd`, par lecture du code, des commits et des décisions ; aucune pile, aucun code touché).** Close le 2026-08-25 (**décision 508**, `8a25702c`) : voir la section « INC-209 — CLOSE » plus bas dans ce registre.
---

### INC-210 — la migration 44 n'a pas la seconde garde d'INC-144, et `stalled` la rend bloquante

**CLOSE le 2026-08-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**MESURÉ le 2026-08-25**, pile debout et seedée, en rejouant la série complète des
`scripts/verify-*.sh`. `scripts/verify-change-channel-workflow.sh` rend
`23 contrôles, 2 en échec` — « pgTAP reste rouge après restauration », « l'API ciblée reste rouge
après restauration » — et laisse derrière lui `card_events_type_check` réduite et `NOT VALID`.
C'est le symptôme d'INC-198, que la décision 499 avait pourtant close : sa correction — restaurer
par le **rejeu du répertoire entier** plutôt que par la migration 20 seule — est bonne, et ce n'est
pas elle qui a cédé.

**LA CAUSE EST DANS LE RÉPERTOIRE, ET ELLE EST NÉE AVEC `CRM-062`.** Le rejeu lancé à la main rend
le fait sans ambiguïté :

```
p2enjoy-migrations | migrations : application de 0044_snooze_cards.sql (rôle postgres)
p2enjoy-migrations | ERROR: check constraint "card_events_type_check" of relation
p2enjoy-migrations |        "card_events" is violated by some row
p2enjoy-migrations exited with code 3
```

Les migrations 20, 25 et 30 portent **deux** gardes de convergence (INC-144) : la première regarde
la contrainte, la seconde regarde les **lignes** et interdit de converger si l'une d'elles porte un
type que cette migration ne connaît pas. La migration 44 n'a que la première. Tant que son
vocabulaire de quatorze valeurs était le plus large du dépôt, l'omission était inerte. La migration
54 de `CRM-062` en a posé une quinzième, `stalled`, et le seed en écrit quatre lignes : la
migration 44 tente désormais de reposer une contrainte que les données violent.

**LA CONSÉQUENCE DÉPASSE LE HARNAIS QUI L'A RÉVÉLÉE.** Le `migrations-runner` s'arrête en code 3 sur
la 44 : les migrations **45 à 54 ne s'appliquent plus du tout**. La base reste avec le vocabulaire
qu'elle avait — ici huit valeurs —, et toute écriture serveur de la trace échoue en `23514`, pour
tout ce qui s'exécute ensuite. Mesuré dans la même série : `scripts/verify-mail-classement.sh`
(« `mail_received` n'est pas dans le vocabulaire ») et `scripts/verify-mail-envoi.sh` rougissent sur
un défaut qui n'est pas le leur.

**Ce que ce n'est PAS.** Ce n'est pas une régression du harnais de `CRM-019`, ni une anomalie de
l'hôte : le harnais dégrade la contrainte **volontairement**, ce qui est son travail, et il demande
au répertoire de la rendre. C'est le répertoire qui ne sait plus la rendre.

**CORRIGÉE À SA CAUSE, décision 507** : la migration 44 reçoit la seconde garde d'INC-144, écrite
comme celle des migrations 20, 25 et 30 — elle ne converge que si aucune ligne ne porte un type hors
de ses quatorze valeurs. La 54 reste alors seule responsable d'installer les quinze, ce qu'elle sait
faire. Aucune donnée n'est touchée, aucune contrainte n'est relâchée.

---

### INC-211 — `verify-move-card.sh` rouge en série, vert seul, sur la restauration de sa première dégradation

**CLOSE le 2026-11-28** — non reproduite : `verify-move-card.sh --rapide` rejoué sous verrou, EN SÉRIE derrière `verify-move-card-to-channel.sh` (le prédécesseur que la fiche désignait) : 58 contrôles, aucune anomalie ; la restauration passe depuis INC-252 par le runner complet.

**MESURÉ le 2026-08-25**, série complète des soixante-quatre harnais, seed reposé avant chacun. En
série, `scripts/verify-move-card.sh` rend `57 contrôles, 1 anomalie(s)` :

```
OK     dégradation a (privilège de colonne rendu) — la suite pgTAP échoue : 9 assertion(s)
ECHEC  dégradation a — la restauration n’a pas rétabli l’état initial
OK     dégradation b (anon retrouve EXECUTE) — la suite pgTAP échoue : 9 assertion(s)
OK     dégradation b — restauration CONSTATÉE
```

**Ce qui rend le constat intéressant** : les dégradations `a` et `b` appellent la **même**
`restaurer_privileges`, dans le même passage, et `b` la voit réussir. Rejoué SEUL derrière un seed
reposé, le harnais rend `57 contrôles, aucune anomalie`. L'état de la base à l'entrée décide donc du
verdict, et le seed n'est pas ce qui manque — il venait d'être reposé.

**Ce que ce n'est PAS.** Ce n'est pas INC-210 : mesuré après sa correction, sur une base dont le
vocabulaire est entier et `VALID`. Ce n'est pas non plus une régression de la session : aucun
fichier de `move_card` n'a été touché.

**Cause non établie**, et elle n'est pas supposée. La piste nommée ici — le harnais qui précède
immédiatement en ordre alphabétique, `verify-move-card-to-channel.sh`, qui dégrade lui aussi des
privilèges — a été MESURÉE le 2026-08-25 et **ne reproduit pas** : seed reposé, les deux harnais
enchaînés dans cet ordre rendent `aucune anomalie` puis `57 contrôles, aucune anomalie`.

**Une seconde piste est écartée par la mesure, et mérite d'être écrite parce qu'elle paraissait
solide.** `restaurer_privileges` rend à `authenticated` la liste `COLONNES_OUVERTES`, qui **cite
`snoozed_until`** — colonne que la migration 44 (`CRM-081`) a précisément révoquée. Une restauration
qui rouvrirait cette colonne laisserait le produit affaibli et ferait rougir la suite. MESURÉ après
exécution complète du harnais : `has_column_privilege('authenticated','public.cards',
'snoozed_until','update')` rend **`f`** — la colonne reste fermée, et l'hypothèse tombe.

Un fait de plus, relevé sans être expliqué : le nombre d'assertions que la dégradation `b` fait
rougir **varie** d'une exécution à l'autre — `9` en série, `1` seule. L'état d'entrée décide donc de
plus d'une chose dans ce fichier. Comportement **laissé inchangé** : la correction relève de `CRM-034`, dont
`verify-move-card.sh` porte les preuves.

---

### INC-212 — `verify-mail-infra.sh` laisse un message non classé, et un scénario d'interface n'a plus d'état vide

**CLOSE le 2026-08-25** — décision 508 : le harnais reprend son message des deux côtés ; `verify-mail-infra.sh` 91 contrôles deux fois de suite, `sommeil-fil.spec.ts` 6 passés.

**MESURÉ le 2026-08-25**, après la campagne complète. `npm run e2e:ui` rend **589 passés, 1 échec** :

```
✘ e2e/ui/sommeil-fil.spec.ts:152 — CRM-081 tranche 2 e
  la bascule ramène le fil endormi, marqué, et l’état vide porte son geste
  Locator: getByTestId('inbox-panneau-liste')
           .getByText('Tous les messages de ce dossier sont dans des fils en sommeil')
```

Le scénario endort les fils du dossier « Non classés » puis exige son **état vide**. Le dossier en
portait un de plus que le seed : `Preuve journal Stalwart propre`,
`rfc822_message_id` en `fallback-sha256:…`, écrit par `scripts/verify-mail-infra.sh` et jamais
repris. Le message retiré, le scénario rend **6 passés**. La cause est donc **établie, non
supposée**.

**C'est la troisième occurrence de la famille d'INC-209** — une preuve qui écrit dans la base de
développement et ne reprend pas ses écritures —, après `commentaires-gestes.spec.ts` et
`administration-arborescence.spec.ts`. `apply-seed.sh` est convergent sur les lignes qu'il pose, et
un message ingéré par un harnais n'en fait pas partie.

**CORRIGÉE À SA CAUSE le 2026-08-25, décision 508**, sur demande explicite du responsable — le
harnais REPREND son message des deux côtés : la boîte système d'abord (`UID SEARCH HEADER
Message-ID`, `UID STORE +Flags \Deleted`, `EXPUNGE`), la base ensuite ; l'ordre compte, une relève
ultérieure réingérerait sinon la ligne qu'on vient d'effacer. Le message porte désormais un
`Message-ID` STABLE : sans en-tête, `mail-sync` lui calculait un `fallback-sha256:…` qui change avec
le contenu, et la reprise n'aurait su quoi reprendre. La reprise est **constatée** par un contrôle
qui relit les deux côtés — éprouvé par dégradation : le `delete` retiré, il rend « 1 en base » et le
harnais rougit. `scripts/verify-mail-infra.sh` passe de 90 à **91 contrôles, aucune anomalie**.

*Formulation d'origine, conservée* : le harnais appartient à `CRM-051` / `CRM-052`, non à l'unité de
la session qui l'a trouvée. La remise à zéro est :

```
delete from public.mail_messages where rfc822_message_id like 'fallback-sha256:%';
```

**UN AVERTISSEMENT POUR LA SESSION SUIVANTE, ET IL EST PAYÉ D'EXPÉRIENCE.** Les quatre messages de
démonstration ne portent PAS d'identifiant `5eed…` : le seed les fait **envoyer puis relever par le
vrai mécanisme** (`CLAUDE.md` §8), et leurs identifiants sont ceux de la messagerie. Les effacer sur
le motif « ils ne sont pas seedés » détruit le jeu de démonstration — fait cette session, et réparé.
La réparation, elle aussi, est écrite plutôt que redécouverte : le curseur IMAP du compte système
doit d'abord être remis à zéro, sans quoi la relève du seed ne réingère rien.

```
update public.mail_inbound_accounts set sync_state = '{}'::jsonb;
supabase/seed/apply-seed.sh
```

Les seuls messages réellement étrangers au seed sont ceux dont le `rfc822_message_id` ne commence
pas par `<seed-inbox-`.

**LA PREMIÈRE CORRECTION REPRODUISAIT LE DÉFAUT QU'ELLE CORRIGE, ET C'EST LA SÉRIE LENTE QUI L'A
MONTRÉ.** Le message est réapparu en base après les méta-harnais, portant pourtant le `Message-ID`
stable que la correction venait de lui donner. Cause MESURÉE, et elle tient à la forme de la
recherche IMAP — trois formes essayées sur la même boîte et le même message :

```
UID SEARCH HEADER Message-ID <id@domaine>    => * SEARCH        (RIEN)
UID SEARCH HEADER Message-ID "id@domaine"    => * SEARCH 37     (trouvé)
UID SEARCH SUBJECT "Preuve journal…"         => * SEARCH 37     (trouvé)
```

La première est celle qu'on écrit spontanément — c'est ainsi que l'en-tête s'écrit —, et elle rend
une recherche **vide** : aucun `UID` marqué, un `EXPUNGE` sans objet, le message qui reste dans la
boîte et qu'une relève ultérieure ingère. La reprise cherche désormais l'identifiant **sans ses
chevrons et entre guillemets**, et elle **attend** que le message soit remis avant de le retirer,
la soumission SMTP étant acceptée puis déposée. Le contrôle refuse en outre d'être vert sur une
absence : si le message n'est jamais arrivé, il le DIT plutôt que de constater une boîte vide.

**Mesuré après cette seconde correction** : `scripts/verify-mail-infra.sh` rend **91 contrôles,
aucune anomalie** deux exécutions de suite, la boîte et la base ne portant plus rien de lui, et
`e2e/ui/sommeil-fil.spec.ts` rend **6 passés**.
## Consignée le 2026-08-25 — une restauration de harnais qui certifiait l'état qu'elle venait de dégrader

### INC-213 — `verify-droits-fins.sh` rejoue la migration 10 seule et ampute la lecture transitive d'un track

**CLOSE le 2026-08-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte et CORRIGÉE le 2026-08-25**, par le rejeu complet de la série des `scripts/verify-*.sh`.
**Sixième occurrence de la famille d'INC-142**, après INC-153, INC-154, INC-195, INC-199 et INC-200 :
un harnais réapplique la migration de son unité **seule**, là où le §3.5 de
`docs/SPEC-test-harness.md` exige le `migrations-runner` sur tout le répertoire.

**Ce qui a été mesuré**, base restaurée par le runner puis seedée :

```
scripts/verify-droits-fins.sh --rapide   =>  35 contrôles, 1 en échec
  ECHEC  le rejeu a modifié quelque chose : l'empreinte diffère
```

L'empreinte du harnais couvre sept fonctions du schéma `app` et les prédicats de quatre politiques.
**Un seul élément dérive**, et le relevé le nomme sans ambiguïté :

```
< pol:tracks_lecture_membre:06fcef031be67b28dab03eaf85540bf8
> pol:tracks_lecture_membre:4f91d913ff6c57420e43d61c9f067ff6
```

`0010_droits_fins.sql` pose `using (app.resolve_track_access(workspace_id, id) <> 'none')`.
`0034_lecture_track_transitive.sql` en est la dernière autorité depuis, et ajoute
`or app.track_has_readable_channel(id)` : sans cette branche, un channel rouvert par un droit fin
serait joignable dans un track invisible. Le rejeu isolé ramène donc réellement le prédicat
d'avant la 34.

**L'EFFET EST USAGER, PAS COSMÉTIQUE**, et il est mesuré avec le rôle réel sur le seed. La lectrice
a `conseil-ia` fermé au niveau du track (`track_members.access = 'none'`) et le channel
`prospection` rouvert (`channel_members.access = 'member'`) :

```
après rejeu isolé de la migration 10   =>  la lectrice lit 4 tracks sur 5
après rejeu complet par le runner      =>  elle en lit 5
```

Le harnais laissait donc derrière lui un produit qui **ferme un track que le produit ouvre**, pour
tout ce qui s'exécutait ensuite — les sections suivantes du harnais comprises, et les harnais
suivants d'une série.

**LE PLUS COÛTEUX N'EST PAS LA DÉGRADATION, C'EST QUE LA SECTION 7 LA CERTIFIAIT.** « Restauration
constatée, et non supposée » réappliquait la migration 10 seule, puis vérifiait deux choses qui ne
pouvaient pas voir l'amputation : son contrôle de prédicat cherche `resolve_track_access`, présent
des **deux** côtés ; et son contrôle de compte attendait « 4 tracks sur 5 » pour la lectrice,
c'est-à-dire **exactement le nombre que seul l'état amputé produit**. Un garde-fou figé avant la
migration 34 s'était mué en certificat de la dégradation.

**CORRIGÉE À SA CAUSE, sous `CRM-012`**, unité que ce harnais éprouve :

- la restauration appelle le `migrations-runner` sur tout le répertoire, avec `--env-file` et les
  DEUX fichiers de composition (`docs/CloudWorker.md` §2.2 bis) ;
- le contrôle de convergence cesse de compter une identité et mesure l'invariant, en deux temps :
  le rejeu **isolé** DOIT faire dériver l'empreinte — et le contrôle **nomme** l'élément dérivé,
  de sorte qu'une dérive inattendue ne se cache pas derrière la dérive attendue —, puis le rejeu
  **complet** DOIT la rendre à l'octet près ;
- le compte de la section 7 est **révisé, jamais relâché** (mécanisme de la décision 51) : cinq
  tracks pour la lectrice, motif écrit dans le fichier. **Le refus n'est pas perdu pour autant, il
  est mesuré là où il tient encore et il y est plus strict** : la lectrice lit six channels sur
  huit, `grands-comptes` et `appels-offres` restant masqués. Sans cette ligne ajoutée, réviser le
  compte aurait retiré une preuve de refus au lieu de la déplacer.

**LA CORRECTION A DÉCOUVERT UNE TROISIÈME OCCURRENCE, ET C'EST LE FAIT LE PLUS UTILE.** Rendue à la
section 2, la restauration correcte a fait rougir la section 4 — « le viewer voit 5 tracks, attendu
4 » —, contrôle qui passait jusque-là **parce que** le harnais avait amputé la base quelques lignes
plus haut. Son propre commentaire l'écrivait déjà, au nom d'INC-113 : « ce harnais mesure un produit
d'une arbitration en arrière ». Un contrôle qui a besoin d'une dégradation du harnais pour passer ne
mesure pas le produit. Le compte devient CINQ, et la **preuve n° 4** est portée là où le refus tient
encore : `grands-comptes` reste à zéro pour la lectrice, et le compte global — six channels sur huit
— dit combien lui restent fermés, ce qu'un « zéro sur ce channel-ci » ne dirait pas. INC-115 avait
déjà tranché le fond en retirant la preuve n° 13, qui exigeait elle aussi que la lectrice ne lise
pas `conseil-ia`.

### INC-214 — `docs/manual.md` ne porte AUCUN chapitre sur les objectifs, alors que l'écran est livré

**CLOSE le 2026-10-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-25 par `CRM-083` tranche 2 g, comportement inchangé** — constat **étranger à
l'unité** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §5, `docs/CloudWorker.md`
§3.1).

**Ce qui a été mesuré**, sur la version courante du manuel :

```
grep -n "objectifs\|Objectifs" docs/manual.md
  84   | 29 | Prévisionnel pondéré et objectifs | `CRM-066` | À livrer |
  2555 **Où.** Barre latérale ▸ « Coûts », entre « Objectifs » et « Ma journée » (chapitre 5 septies)

grep -n "canevas\|CRM-083\|CRM-082" docs/manual.md
  => aucune occurrence
```

**Deux occurrences, et aucune des deux ne décrit l'écran** : la première est une ligne de sommaire,
la seconde situe l'entrée « Coûts » par rapport à celle des objectifs, dans le chapitre d'une autre
unité.

Le sommaire du manuel range en outre « Prévisionnel pondéré et **objectifs** » au chapitre 29, sous
`CRM-066`, avec l'état « À livrer ». Ce chapitre-là parle d'analytique de conversion, pas de la
lavagna : `CRM-082` et `CRM-083` ont livré depuis un écran complet — entrée de navigation, liste
administrable des tableaux, canevas pannable et zoomable, blocs, flèches, jauge, pilule de channel,
suppressions — dont **aucune ligne du manuel ne rend compte**.

**Pourquoi ce n'est pas corrigé ici.** Écrire ce chapitre est le travail d'une unité, pas d'un
paragraphe ajouté au passage : il couvre deux unités (`CRM-082` pour ce que la base consent,
`CRM-083` pour tous les gestes de l'écran), et il demande ses propres captures produites et
observées (`CLAUDE.md` §16). Le combler depuis la tranche 2 g reviendrait à solder une autre unité
sous couvert de celle-ci — ce que `CLAUDE.md` §13 refuse.

**Ce que la tranche 2 g a donc fait à la place** : elle a écrit sa règle là où elle est opposable —
`docs/SPEC-goals.md` §5.5 bis et `docs/DESIGN_SYSTEM.md` §5.29 —, et elle consigne ici l'écart du
manuel plutôt que de le laisser invisible.

**Ce qu'il faut pour la fermer** : un chapitre du manuel décrivant l'écran des objectifs, avec sa
ligne au sommaire et son état réel, et la correction du renvoi du chapitre 29, qui promet
« objectifs » sous une unité qui ne les livre pas.

**Constat complémentaire du 2026-09-30** (INC-262, comportement inchangé) : toujours aucun chapitre, et le
chapitre 5 *decies*.3 renvoie les objectifs au « §3 *ter* », qui est le carnet de contacts. Le renvoi est à
corriger avec le chapitre qui manque.

**Fermée le 2026-10-25 (session `CRM-083`)** : `docs/manual.md` porte le chapitre **3 *sexies*** — la liste des tableaux et
son administration, le canevas, les blocs, les flèches, la suppression, qui peut écrire, les états vides —, écrit à partir
des libellés réels de `fr.ts`, des politiques de la base et des scénarios de `e2e/ui/objectifs.spec.ts` ; le sommaire
gagne sa ligne, et la ligne 29 ne cite plus les objectifs. `scripts/verify-manual.sh` : **254** contrôles sans anomalie.

### INC-215 — `signature_html` est une colonne morte, et son nom annonce un type que le produit n'expédie pas

**CLOSE le 2026-08-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-25 par `CRM-063` tranche 1, comportement inchangé** — constat **étranger à la
tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui a été mesuré**, sur la pile debout et seedée :

```
\d public.mail_outbound_identities
  signature_html | text |  |  |
```

La colonne existe depuis `CRM-053`. Trois constats, et aucun n'est une supposition :

1. **`mail-sync` ne la lit pas à l'envoi.** `CRM-058` le dit dans son propre corps de backlog —
   « aucune pièce jointe à l'envoi, **aucune signature**, aucune copie cachée — absences figées ».
2. **L'écran des identités ne l'écrit pas**, et c'est délibéré : `docs/SPEC-mail-subsystem.md` §22.1
   pose que `p_signature_html` n'est **jamais** envoyé, le `coalesce` de la RPC le rendant
   ineffaçable — « un champ qui ne sait pas revenir en arrière est un piège ».
3. **Son nom annonce du HTML**, alors que `docs/SPEC-mail-subsystem.md` §18 a tranché que le corps
   affiché et expédié est du **texte** : « injecter le HTML d'un expéditeur inconnu lui offrirait
   scripts, images distantes et pistage à l'ouverture ».

La colonne est donc **morte** et **mal nommée**, et les deux défauts se tiennent : la faire vivre
oblige à décider ce qu'elle porte.

**Pourquoi ce n'est PAS corrigé ici.** La tranche 1 de `CRM-063` livre les modèles d'email et ne
touche à aucune table d'une autre unité. Renommer la colonne ou changer son type est une
**migration** sur `mail_outbound_identities`, donc une modification du contrat de `CRM-053` et de
l'écran de `CRM-089` — deux unités que ce commit ne traite pas.

**Ce qu'il faut pour la fermer** : la tranche 3 de `CRM-063`, qui spécifiera la signature avant de
la coder — son type (texte ou HTML), son nom, sa position dans le corps expédié, son effacement, et
si une signature appartient à une **identité** ou à une **personne**. Aucun arbitrage du responsable
n'est requis pour cela : les trois constats ci-dessus se mesurent, et le §18 du sous-système mail a
déjà tranché la question du type pour tout le reste du produit.

> **CLOSE LE 2026-08-25 PAR `CRM-063` TRANCHE 3**, spécification `docs/SPEC-modeles-emails.md` §10,
> migration `0058_signature_identite_sortante.sql`. Les **trois** constats sont levés, et chacun par
> un changement mesuré :
>
> 1. **la colonne est LUE** — `public.queue_outbound_email` l'ajoute au corps mis en file, par
>    `app.mail_corps_signe` ;
> 2. **elle est ÉCRITE** — l'écran des identités porte un champ « Signature », et le `coalesce` qui
>    la rendait ineffaçable est remplacé par trois états : omis conserve, vide EFFACE, rempli écrit ;
> 3. **elle est renommée `signature_text`** et bornée à deux mille caractères. Le nom cesse
>    d'annoncer un type que le produit n'expédie pas, et le §18.4 n'a plus prise : il n'y a plus de
>    HTML à assainir.
>
> **CE QUE LA FERMETURE A COÛTÉ, et qui n'était pas prévu** : le renommage a condamné deux écritures
> antérieures, l'une et l'autre mesurées — le `grant select (…)` de la migration 23 nommait la
> colonne et échouait au premier rejeu, et `create or replace function` refuse de changer le nom
> d'un paramètre d'entrée. Les migrations 23 et 33 sont corrigées à leur source dans le même
> changement. **La leçon vaut au-delà de ce cas** : dans un dépôt dont le `migrations-runner`
> rejoue TOUT le répertoire à chaque démarrage, renommer un objet oblige à relire toutes les
> migrations qui le nomment — et une colonne nommée dans un `grant` de colonne est la plus facile à
> oublier, parce qu'aucune fonction ne la mentionne.

### INC-216 — un horodatage rendu dans un email est en UTC, faute de fuseau dans le schéma

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-25 (décision 992)** : le fuseau d'un e-mail sortant est celui de l'ESPACE (une colonne de fuseau par espace, Europe/Paris par défaut, réglable par l'administrateur) ; écartés : celui de l'expéditeur ; UTC documenté. Connecteur MCP — question 1 : non ; question 2 : sans objet.

**Ouverte le 2026-08-25 par `CRM-063` tranche 2a, comportement ASSUMÉ et figé par une assertion** —
ce n'est pas un défaut trouvé au passage, c'est une **limite de la sous-tranche**, nommée dans sa
spécification (`docs/SPEC-modeles-emails.md` §8.6) plutôt que découverte par un destinataire.

**Ce qui a été mesuré**, sur la pile debout et seedée :

```
select table_name || '.' || column_name from information_schema.columns
 where table_schema = 'public'
   and (column_name ilike '%timezone%' or column_name ilike '%locale%' or column_name ilike '%tz%');
  profiles.locale
```

**Aucune colonne de fuseau n'existe dans le schéma.** La seule préférence portée par un profil est
`locale`, qui est une **langue** et ne dit rien de l'heure. `public.rendre_modele_email` rend donc
`card.next_action_at` par
`to_char(… at time zone 'UTC', 'DD/MM/YYYY HH24:MI')` — mesuré `24/08/2026 09:00` sur l'affaire
`Migration ERP Sogexia` du seed.

**Pourquoi UTC, et pourquoi ce n'est pas neutre.** UTC est le seul choix qui ne soit pas arbitraire
en l'absence de fuseau : `now()` au fuseau du serveur ferait dépendre le contenu d'un email de la
configuration d'un conteneur, et deviner un fuseau depuis la langue serait la valeur par défaut
trompeuse que `CLAUDE.md` §18 interdit. Le prix est réel et il est écrit : **un destinataire français
lira 09:00 là où le rendez-vous est à 11:00 en heure d'été**, et rien dans le texte rendu ne le
signale — la mention « UTC » a été écartée, parce qu'elle serait du bruit dans une phrase française
et ne corrigerait pas l'erreur, elle la déplacerait sur le lecteur.

**Pourquoi ce n'est pas corrigé ici.** Poser un fuseau est une **colonne** sur `workspaces` ou sur
`profiles`, donc une migration sur le contrat d'une autre unité, et une question de produit que
personne n'a tranchée : le fuseau d'un email est-il celui du workspace, celui de l'expéditeur, ou
celui du destinataire — dont le produit ne sait rien ? La sous-tranche 2a livre un rendu ; elle
n'invente pas une règle de produit (`CLAUDE.md` §10, dans les deux sens).

**Ce qu'il faut pour la fermer** : un arbitrage du responsable sur **à qui appartient le fuseau**
d'un email sortant, puis la colonne et la migration correspondantes. L'assertion
`CRM-063 §8.6 — card.next_action_at rend JJ/MM/AAAA HH:MM en UTC, limite nommée` de
`supabase/tests/0054_rendu_modeles_emails.test.sql` **fige** le comportement actuel : la voir rougir
signalera qu'un fuseau a été introduit sans réviser le §8.6.

**CLOSE en développement le 2026-11-25 — INC-216 T1 et T2, session `p2enjoy-crm-dd`.** T1 (migration `0204`, décision 996) : `workspaces.timezone`, `workspace_set_timezone`, le rendu au fuseau de l'espace ; T2 (décision 1000) : l'écran Réglages ▸ Fuseau horaire,
le journal d'audit, **le manuel corrigé** (§14.4 disait « UTC »). Preuves : pgTAP `0190` (31), API `fuseau-espace` (5), 20 tests de la couche, 16 de composant, 4 scénarios d'interface, `verify-manual.sh` 170 contrôles. **Reste, en production** : la livraison de la `0204` et de l'écran avec le lot
(`docs/PROD_MIGRATIONS.md` §2.83) ; changement de comportement voulu à annoncer — les heures des e-mails rendus passent d'UTC à Paris.

### INC-217 — la preuve du job de relance exige un passage que `pg_cron` ne produit qu'à 03 h 23

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-25 par `CRM-063` tranche 2a, comportement inchangé** — constat **étranger à la
sous-tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui a été mesuré**, sur la pile debout et seedée, à 12 h 45 UTC :

```
npm run test:sql
  ECHEC supabase/tests/0052_relances_automatiques.test.sql — 1 assertion(s) en échec sur 25
  not ok 11 - le moteur a RÉELLEMENT lancé la commande : cron.job_run_details porte un
              passage succeeded — preuve indépendante de l'état que la fonction écrit elle-même

select jobid, jobname, schedule from cron.job;
  1 | p2enjoy-scheduler-heartbeat    | 7 * * * *
  2 | p2enjoy-relances-cards-figees  | 23 3 * * *

select jobid, status, start_time from cron.job_run_details order by start_time desc;
  1 | succeeded | 2026-08-25 12:35:02+00

docker inspect p2enjoy-db --format '{{.State.StartedAt}}'
  2026-08-25T12:34:38Z
```

**Le défaut n'est pas dans le produit, il est dans la PREUVE.** Le job `p2enjoy-relances-cards-figees`
est planifié **une fois par jour, à 03 h 23 UTC**. `cron.job_run_details` est vidée avec le volume de
la base, si bien qu'une pile démarrée après 03 h 23 ne portera **jamais** ce passage avant le
lendemain. L'assertion 11 est donc **verte ou rouge selon l'heure à laquelle la pile a été montée**,
et non selon l'état du produit. Le job voisin, `p2enjoy-scheduler-heartbeat`, est planifié à l'heure
(`7 * * * *`) et a bien son passage — c'est la comparaison des deux qui isole la cause.

**Ce n'est PAS une régression de la session.** La migration 56 n'ajoute aucun job, ne touche à
`cron` ni à `card_events`, et ne modifie aucune table existante. Les cinquante-trois autres fichiers
de `npm run test:sql` sont verts, `0051_cards_figees.test.sql` — l'unité voisine — compris.

**Pourquoi ce n'est pas corrigé ici.** La preuve appartient à `CRM-062` tranche 2, et la corriger
demande de trancher **comment** on éprouve qu'un moteur a réellement exécuté une commande sans
attendre son heure : forcer un passage par `cron.schedule` sur un nom jetable, ou lire l'état que la
fonction écrit — ce que l'assertion refuse délibérément, et à juste titre. Le choix appartient à
l'unité qui porte la preuve.

**LA CAUSE A ÉTÉ RESSERRÉE UNE HEURE PLUS TARD, DANS LA MÊME SESSION, ET ELLE EST PLUS PRÉCISE QUE
« L'HEURE DE DÉMARRAGE ».** La campagne complète terminée, `npm run test:sql` rend
**« 54 fichiers, 2640 assertions, aucune anomalie »** — la même suite, verte, sur la même pile.
Mesure de l'écart :

```
select jobid, status, start_time from cron.job_run_details order by start_time desc;
  2 | succeeded | 2026-08-25 13:41:09+00     <- hors de l'horaire 23 3 * * *
  1 | succeeded | 2026-08-25 13:41:07+00
  1 | succeeded | 2026-08-25 13:07:00+00
  2 | succeeded | 2026-08-25 13:01:59+00     <- hors de l'horaire, lui aussi
  1 | succeeded | 2026-08-25 12:35:02+00
```

Le job **2** a tourné deux fois entre les deux mesures, loin de `23 3 * * *`. La cause est écrite
dans le dépôt : `docs/SPEC-relances.md` §9.7 pose que `cron.schedule` réarme le job sur un
**amorçage de dix secondes** à chaque rejeu de la migration 54, et `scripts/verify-relances.sh` le
**promeut** en outre par un appel direct. La précondition de l'assertion 11 n'est donc pas l'heure :
c'est **qu'un autre harnais ait rejoué la migration 54, ou l'ait promue, dans la vie de cette
pile** — un ordre d'exécution entre harnais, que rien dans le fichier de preuve ne dit.

C'est plus grave que la première formulation, et non moins : une preuve **verte parce qu'une autre
preuve a tourné avant elle** ne prouve pas ce qu'elle annonce. Le comportement du produit est
inchangé dans les deux cas.

**FERMÉE LE 2026-08-25 par `CRM-062`, décision 508**, et par les DEUX voies à la fois, car elles ne
règlent pas la même chose.

- **L'assertion pgTAP est RÉVISÉE, jamais retirée ni relâchée** (mécanisme de la décision 51). Elle
  exigeait un passage `succeeded` ; elle exige désormais qu'**aucun passage de ce job n'ait jamais
  échoué**. Sur une pile qui n'en porte aucun, elle est vraie sans rien affirmer de faux ; sur une
  pile qui en porte, elle est **plus stricte que l'ancienne**, qui se contentait d'un `succeeded` et
  fermait les yeux sur un `failed` voisin. Le motif est écrit dans le fichier de preuve lui-même.
- **La preuve que le moteur exécute réellement la commande est ARMÉE par le harnais**, section
  « 7 quater » de `scripts/verify-relances.sh` : un job **jetable**, au nom unique, portant la
  commande du produit — et non un `select 1`, qui prouverait que le moteur tourne sans prouver qu'il
  sait exécuter cette fonction-là —, à la cadence d'amorçage ; le passage est attendu, exigé
  `succeeded`, puis le job est désordonnancé et son absence **constatée**. Un fichier pgTAP ne
  pouvait pas le faire : il s'exécute dans UNE transaction, et `pg_cron` ne voit que le committé.

**Non-complaisance éprouvée** : le jetable pointé sur une fonction inexistante fait rendre « le
moteur a lancé la commande et elle a ÉCHOUÉ : passage failed », verdict distinct de « aucun passage
en 60 s ». Le harnais passe de 89 à **92 contrôles, aucune anomalie** ; `npm run test:sql` rend
**57 fichiers, 2760 assertions, aucune anomalie**.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). La fermeture du 2026-08-25 (CRM-062, décision 508) est en place : la section « 7 quater » de `scripts/verify-relances.sh` arme la preuve du moteur par un job jetable, et l'assertion pgTAP est révisée, non relâchée.


### INC-218 — le harnais de la tranche 1 lit la liste des variables dans TOUS les tableaux de la spécification

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-25 par `CRM-063` sous-tranche 2b, comportement inchangé** — constat **étranger à
la sous-tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui a été mesuré**, sur la pile debout et seedée :

```
scripts/verify-modeles-emails.sh --rapide
  ECHEC la base et le §2.4 divergent :
    base='card.amount,card.channel,…,identity.from_name'                 (12 noms)
    spec='card.amount,card.amount,card.channel,…,identity.from_name'     (14 noms)
  Bilan : 44 contrôles, 1 anomalie(s).
```

**La cause.** Le contrôle extrait la liste de la spécification par

```
grep -oE '^\| `[a-z]+\.[a-z_]+` \|' docs/SPEC-modeles-emails.md
```

c'est-à-dire **toute** ligne de **tout** tableau du document dont la première cellule est un nom de
la forme `objet.colonne`. Le §2.4 n'est pas le seul à en porter : le tableau du **§8.6**, écrit par la
sous-tranche **2a**, décrit le formatage de `card.amount` et de `card.next_action_at` et commence ses
deux lignes par ces mêmes noms. Ils sont donc comptés **deux fois**, et la comparaison échoue sur une
divergence qui n'existe pas dans le produit.

**LA LIGNE DE BASE A ÉTÉ ÉTABLIE, ET L'ANOMALIE EST PRÉEXISTANTE** (`docs/CloudWorker.md` §2.4).
L'extraction rendue par la spécification **au commit `c2dfd7a`**, c'est-à-dire avant la moindre
écriture de cette session, est **identique octet pour octet** à celle de l'arbre courant : quatorze
noms, `card.amount` et `card.next_action_at` en double. Le défaut date du 2026-08-25, sous-tranche
2a, et non de la 2b. Il n'a pas été vu en son temps parce que la campagne de la décision 514 a rejoué
`verify-rendu-modeles-emails.sh` et `verify-harness.sh`, mais **pas** `verify-modeles-emails.sh` —
une campagne partielle annoncée comme telle, et c'est précisément le prix qu'elle a coûté.

**Ce que le produit fait, et qui est JUSTE** : la base rend bien les douze variables du §2.4, et
`scripts/verify-modeles-emails-ecran.sh` le vérifie contre le **catalogue** — « le guichet rend 12
variables », « le guichet rend EXACTEMENT la liste déléguée ». La suite pgTAP `0053` compare la liste
nom à nom, et la `0055` la compare deux fois. Aucune preuve du **produit** n'est en défaut ; c'est le
**harnais** qui lit mal sa source.

**Pourquoi ce n'est pas corrigé ici.** Le harnais appartient à la tranche 1, et la corriger suppose de
choisir comment ancrer l'extraction sur le seul §2.4 — par une borne de section, ou par un marqueur
posé dans le tableau. C'est un geste sur une preuve d'une autre tranche, et le §3.1 de
`docs/CloudWorker.md` demande de laisser le comportement inchangé plutôt que de le corriger au
passage. **La correction appartient à la prochaine session qui touchera `CRM-063`**, et elle est
simple : borner la lecture au chapitre §2.4.

**Ce qu'il ne faut PAS en conclure.** Ce verdict rouge n'est **pas** une régression de la
sous-tranche 2b, et il ne doit pas être lu comme tel : il est reproductible à l'identique sur la
ligne de base.

> **CLOSE LE 2026-08-25 PAR `CRM-063` TRANCHE 3**, qui est la « prochaine session touchant
> `CRM-063` » que le paragraphe ci-dessus désignait. La correction retenue est la **borne de
> section** — `sed -n '/^### 2\.4 …/,/^### [^2]/p'` avant le `grep` —, et non un marqueur posé dans
> le tableau : un marqueur devrait être maintenu par quiconque édite le §2.4, là où la borne suit le
> document sans qu'on ait à y penser. Le harnais rend de nouveau **44 contrôles, aucune anomalie**,
> et l'extraction bornée rend exactement les **douze** noms de la base.
>
> **LA LEÇON EST PLUS LARGE QUE CE HARNAIS, et elle rejoint celles des §2.11, §8.9 bis et §9.10 bis
> de `docs/SPEC-modeles-emails.md`** : un contrôle qui compare une source documentaire à la base
> doit lire la source **exactement** au périmètre qu'il annonce. Trop étroit, il ne voit pas une
> dérive ; trop large, il en invente une. Le quatrième défaut du harnais trouvé par le harnais, et
> le second faux verdict.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). La borne de section est en place (`scripts/verify-modeles-emails.sh:290`, `sed -n '/^### 2\.4 …/,/^### [^2]/p'`), comme la fiche l'a clos le 2026-08-25.

## Consigné le 2026-08-25 — un scénario de `e2e/mail` qui échoue en série et passe seul

### INC-219 — `backfill.spec.ts` §« un premier contact ne descend jamais l'historique » échoue dans la série complète, jamais isolé

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-25 par `CRM-063` sous-tranche 4a, comportement inchangé** — constat **étranger
à la sous-tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui a été mesuré**, sur la pile debout et seedée, dans cet ordre :

```
npm run e2e:mail                      => 1 failed, 41 passed
   [mail] backfill.spec.ts:268 « un premier contact ne descend jamais l'historique,
                                  même déjà présent et autorisé »
npm run e2e:mail -- backfill          => 1 passed  (5,1 s)
npm run e2e:mail                      => 42 passed (1,3 min)
```

**Le scénario passe seul, et la série entière repasse au tour suivant.** Le second passage complet
est le **seul** rejeu dépensé (`docs/CloudWorker.md` §4.3), et il rend le verdict vert que la
campagne de cette session retient.

**RÉCURRENCE MESURÉE LE 2026-08-25 PAR LA SOUS-TRANCHE 4b (décision 518), et c'est le fait le plus
utile de cette entrée.** La campagne de 4b rend EXACTEMENT le même bilan, sur le même scénario :

```
npm run e2e:mail                                   => 1 failed, 41 passed
npx playwright test --project=mail backfill        => 1 passed  (5,6 s)
```

**Deux sous-tranches successives, sans aucun chemin vers l'ingestion IMAP, produisent le même
échec.** 4a ajoutait deux tables, huit politiques et un index ; 4b ajoute une table, trois fonctions
et un job `pg_cron` qui ne s'exécute que sur des inscriptions — et il n'y en a aucune. Que le même
scénario tombe dans les deux campagnes, et se relève seul dans les deux, **écarte définitivement
l'hypothèse d'une régression apportée par l'une ou l'autre** : la cause est dans la série elle-même,
ou dans l'état que la série laisse à ce scénario.

**Ce que la prochaine session devrait mesurer**, plutôt que de re-constater : quel scénario
d'`e2e:mail` s'exécute JUSTE AVANT celui-ci dans la série, et ce qu'il laisse en base ou dans la
boîte IMAP. L'entrée reste ouverte tant que cette cause n'est pas nommée — « intermittent » n'est
pas un diagnostic, et un rejeu vert n'est pas une explication.

**Pourquoi ce n'est PAS la sous-tranche de la session.** La sous-tranche 4a ajoute deux tables
— `mail_sequences`, `mail_sequence_steps` —, huit politiques et un index unique sur
`mail_templates`. Elle ne touche ni `mail-sync`, ni l'ingestion IMAP, ni le backfill, ni aucune des
tables que ce scénario lit ou écrit. Aucun chemin ne relie le changement au scénario.

**Ce qui n'est PAS établi, et qui est dit plutôt que supposé** : la cause de l'échec en série. Le
scénario dépend d'un état que la série construit avant lui — un compte, une boîte, un tour de
backfill — et « intermittent » n'est pas un diagnostic. Ce qui est établi est seulement qu'il
échoue en série et passe isolé, ce qui **oriente vers un couplage d'ordre entre scénarios** plutôt
que vers le backfill lui-même.

**Ce qu'il faut faire, et à qui cela appartient.** La session qui touchera l'ingestion ou le
backfill doit rejouer `npm run e2e:mail` **plusieurs fois de suite** et isoler l'état partagé : soit
le scénario pose lui-même l'état qu'il exige, soit la série le lui garantit, mais pas « parfois ».
Un scénario qui ne rend pas le même verdict selon ce qui l'a précédé finit par être lu comme du
bruit, et c'est ainsi qu'un vrai défaut passe inaperçu.

**Comportement laissé inchangé** : aucun test n'est désactivé, aucune temporisation n'est ajoutée,
aucun `retry` n'est posé — ce sont précisément les contournements que `CLAUDE.md` §18 proscrit.

---

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `e2e/mail/backfill.spec.ts` 1/1 passé. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`backfill.spec.ts` 1/1), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-209 — CLOSE le 2026-08-25 : les deux preuves sont rejouables, et c'est MESURÉ des deux côtés

**CLOSE le 2026-08-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

Sur demande explicite du responsable, les deux cas de cette entrée sont corrigés — décision 508.

**PREMIER CAS, `e2e/ui/commentaires-gestes.spec.ts`.** Les deux voies que l'entrée nommait ne
s'excluaient pas : elles règlent chacune une moitié, et les deux sont posées.

- **Les locators sont PORTÉS SUR LEUR CARTE.** Trois assertions désignaient
  `page.getByTestId('actions-commentaire')` sans portée : la première comptait `1` sur toute la
  page, la deuxième `0`, la troisième exigeait son opacité. Chacune ne tenait que tant que Camille
  n'avait **qu'un** commentaire sur l'affaire. Les trois sont **révisées, jamais relâchées**
  (mécanisme de la décision 51) — et la première dit désormais la règle qu'elle voulait dire, plus
  strictement qu'avant : la carte publiée porte ses actions, et **aucune carte d'un autre auteur**
  n'en porte, ce que le compte absolu ne vérifiait pas.
- **Le fichier reprend ce qu'une exécution INTERROMPUE laisse.** Chaque scénario efface déjà son
  commentaire dans son `finally` ; un `pkill` ou un plafond de temps n'exécute aucun `finally`. Un
  `beforeEach` retire donc les commentaires non seedés des deux affaires du fichier, et **constate**
  le résultat plutôt que de le supposer.

**LE PREMIER FILET ÉCRIT NE NETTOYAIT RIEN, ET UNE SONDE L'A ÉTABLI.** Écrit
`id=not.like.5eed*`, il ne pouvait pas fonctionner : `id` est un `uuid`, et PostgREST n'applique
`like` qu'à du texte. MESURÉ — un commentaire sonde posé en base a **survécu** au `beforeEach`. Le
filtre porte désormais sur ce que le seed pose réellement, relevé en base : **aucun** commentaire
seedé ne vit sur `…0c2`, un seul sur `…0c4` (`…0d4`). Sonde reposée : elle ne survit plus.

**Preuve de rejouabilité** : le fichier lancé **deux fois de suite**, sans rien nettoyer entre les
deux, rend `8 passés` puis `8 passés`. `scripts/verify-commentaires.sh` rend **54 contrôles, aucune
anomalie** derrière.

**SECOND CAS, `e2e/ui/administration-arborescence.spec.ts` : déjà corrigé, et vérifié ici.** Le
fichier purge désormais par slug dans son `finally`, et à l'entrée de chaque scénario contre le
`23505` d'une exécution tuée. MESURÉ le 2026-08-25 : deux passages consécutifs rendent `8 passés`
et `8 passés`, la base ne portant **aucun** track non seedé derrière — le `cree-par-admin` que
l'entrée citait n'existe plus. `e2e/ui/authentification.spec.ts`, dont les deux échecs étaient la
conséquence, rend **8 passés**.

---

### INC-220 — `mail_sent` n'existait que dans la base, et deux preuves s'étaient approprié son absence

**CLOSE le 2026-08-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Trouvée le 2026-08-25 par `CRM-060` tranche 5**, et par un mécanisme qui vaut d'être écrit :
l'assertion de couverture du vocabulaire — celle qu'INC-207 avait fait naître — a exigé de compter
les types un à un. Le compte attendu était dix-huit, la table de l'écran en rendait dix-sept.

**Ce qui a été mesuré.**

```
grep -rn "'mail_sent'" supabase/migrations/*.sql
  0030_envoi_sortant.sql:480 :  perform app.card_event_ecrire(…, 'mail_sent', …)

select count(*) from public.card_events where type = 'mail_sent';
  9
```

Le type est **écrit par le produit** depuis `CRM-058` — `public.marquer_envoi_reussi` inscrit la
trace d'un envoi réussi —, et la base en portait **neuf** au moment de la mesure. Côté écran, il ne
figurait ni dans `TYPES_EVENEMENT`, ni dans `FAMILLE_PAR_TYPE`, ni dans les traductions, ni dans la
table de présentation : le repli documenté le rangeait en `cycle` et le fil le rendait
**« Événement »**. C'est le défaut exact d'INC-207, sur un autre type, et il a vécu **cinq unités**.

**POURQUOI IL A SURVÉCU SI LONGTEMPS, ET C'EST LE FAIT LE PLUS UTILE DE CETTE ENTRÉE.** Deux preuves
du repli employaient `mail_sent` **comme témoin de type inconnu** :

```
timeline.test.ts        expect(familleDe('mail_sent')).toBe('cycle')
PanneauTimeline.test.tsx  monter({ evenements: [evenement({ type: 'mail_sent' })] })
                          → attend le libellé générique « Événement »
```

Les deux étaient VERTES, et elles l'étaient **parce que** le défaut existait. Une preuve qui prend un
manque pour témoin cesse de le dénoncer : elle le protège. Le commentaire de la seconde disait même
« le témoin est un type que le produit n'a pas encore livré », ce qui était faux depuis `CRM-058`.

**CORRIGÉE À SA CAUSE, décision 518.** `mail_sent` est nommé, rangé en **`discussion`** — un courrier
envoyé est une parole autant qu'un courrier reçu, et les séparer ferait disparaître la moitié d'une
conversation quand l'utilisateur filtre —, traduit « Message envoyé », et présenté avec l'icône
`Send`, distincte du `Mail` de la réception (§9 du design system). Son détail suit le même chemin
que `mail_received` : le `payload` porte le même `message_id`, et le message envoyé est archivé sur
l'affaire (`CRM-058` §19.5).

**Les deux témoins sont RÉVISÉS, jamais retirés**, et selon la règle de la décision 408 — un témoin
n'emploie jamais une valeur que le produit peut livrer un jour. Le nouveau,
`sonde_type_jamais_livre`, n'est pas dans `card_events_type_check` : la base **refuse** de l'écrire,
donc il ne cessera jamais d'être inconnu.


### INC-223 — CLOSE le 2026-08-26, ET ELLE N'AURAIT JAMAIS DÛ ÊTRE OUVERTE : les deux `401` étaient une RÉGRESSION de la session qui les a consignés

**CLOSE le 2026-08-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée puis CLOSE le 2026-08-26** par la session `CRM-063` sous-tranche 4c. Elle est conservée
parce que **la faute de méthode qu'elle contient vaut plus que le défaut qu'elle décrivait**.

**CE QUI A ÉTÉ CONSIGNÉ À TORT.** L'entrée affirmait que deux `console.error: … 401 (Unauthorized)`
laissés par `e2e/ui/manuel.spec.ts` étaient **préexistants**, et elle s'appuyait sur une ligne de
base : le fichier rejoué derrière un `git stash -u` échouait de la même façon.

**LA LIGNE DE BASE ÉTAIT INVALIDE, ET LE MOTIF EST SIMPLE : `git stash -u` NE RETIRE QUE CE QUI
N'EST PAS COMMITTÉ.** Le composant fautif — `webapp/src/app/BlocSequenceCard.tsx`, monté dans
`RouteCard` — avait été **committé une heure plus tôt** par la même session. Le `stash` n'a donc
rien retiré du tout, et les deux exécutions comparaient **le même code**. Une ligne de base qui ne
change rien ne mesure rien, et elle rend « préexistant » quel que soit le défaut.

**LA VRAIE MESURE, PRISE ENSUITE, EST SANS AMBIGUÏTÉ** — le bloc retiré à la main de `RouteCard`,
puis restauré octet à octet :

| État | `e2e/ui/commentaires.spec.ts` | `401` dans la console |
|---|---|---|
| avec `BlocSequenceCard` | **13 échecs**, 9 passés | **26** |
| sans `BlocSequenceCard` | **22 passés**, 0 échec | **0** |

**LA CAUSE, ET ELLE EST DU PRODUIT.** Le bloc émettait deux lectures —
`card_sequence_enrollments` et `mail_outbound_identities` — qui n'accordent **rien** à `anon`
(§12.10 de `docs/SPEC-modeles-emails.md`). Quatre fichiers de preuves servent la fiche d'affaire
**par substitution de réponse réseau**, donc **sans session** : les deux lectures y rendaient `401`.
`mail_sequences`, elle, accorde `select` à `anon` et rend `200 []` — c'est pourquoi il y avait DEUX
`401` et non trois. **CINQUANTE scénarios** de `formulaire.spec.ts`, `timeline.spec.ts`,
`commentaires.spec.ts` et `manuel.spec.ts` étaient rouges.

**CORRIGÉE À SA CAUSE** : le bloc n'émet plus aucune lecture sans session, et ne se monte pas. Ce
n'est pas masquer une erreur (`CLAUDE.md` §18) — c'est ne pas émettre une requête dont le produit
sait qu'elle sera refusée par le privilège —, et ce n'est pas un droit calculé (`CLAUDE.md` §10) :
la session n'est pas un rôle, et une lectrice **connectée** voit le bloc entier, comme le §5.42
l'exige. En production, une fiche sans session rend « card introuvable » et le bloc ne se monte
jamais. **Après correction : les quatre fichiers sont verts.**

**CE QUE CETTE ENTRÉE LAISSE AU DÉPÔT, ET C'EST SA SEULE RAISON D'ÊTRE.** Une ligne de base par
`git stash` ne vaut que sur du travail **NON COMMITTÉ**. Le §2.4 de `docs/CloudWorker.md` décrit la
procédure sans nommer cette condition, et une session qui committe au fil de l'eau — ce que le §0 du
même document EXIGE — se retrouve mécaniquement dans le cas où elle ne mesure rien. **Les deux
règles se contredisent sur ce point**, et la seule ligne de base valable pour du travail déjà
committé est de comparer à `origin/main` **avant la session**, ou de retirer le changement suspect à
la main.

**Rien n'est attendu du responsable** : le défaut est corrigé, et la leçon est écrite ici.



### INC-224 — `administration-workflows.spec.ts` §7 bis.11 dépasse les 30 s du délai de test, et la ligne de base est établie SUR L'ARBRE PRÉ-SESSION

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée le 2026-08-26** par la session `CRM-063` sous-tranche 4c, rencontrée en rejouant la
campagne d'interface.

**Ce qui est mesuré.** Le scénario « la grille champ × étape sur la vraie base (§7 bis.11) — les
deux gestes se mènent au clavier seul » dépasse le **délai de test de 30 000 ms**, et son nettoyage
échoue ensuite en cascade :

```
Test timeout of 30000ms exceeded.
Error: apiRequestContext.get: Target page, context or browser has been closed
  at purgerChamps (e2e/ui/administration-workflows.spec.ts:683:32)
```

Les **soixante-dix** autres scénarios du fichier sont verts.

**LA LIGNE DE BASE EST ÉTABLIE, ET ELLE EST VALIDE — CE QUI N'ALLAIT PAS DE SOI.** INC-223, plus
haut, rapporte qu'une ligne de base par `git stash -u` ne vaut RIEN sur du travail déjà committé.
Celle-ci compare donc à l'**arbre pré-session** : `git checkout 79a501d -- webapp/src`, c'est-à-dire
l'état de `origin/main` au démarrage de la session, puis restauration.

| Arbre | Bilan de `administration-workflows.spec.ts` |
|---|---|
| pré-session (`79a501d`) | **1 échec**, 70 passés |
| avec la sous-tranche 4c | **1 échec**, 70 passés |

**Le même échec, le même scénario, le même compte.** L'anomalie est donc **préexistante**, et le
comportement est laissé **inchangé** (`CLAUDE.md` §3.1).

**Ce qui n'était pas su le 2026-08-26 au matin est MESURÉ le même jour au soir**, par la session
`CRM-064` sous-tranche 3a, qui l'a rencontrée à son tour. L'entrée annonçait deux hypothèses — « un
scénario devenu trop lourd pour le délai par défaut, ou une attente qui ne se résout jamais ». **La
première est la bonne, et le fichier lui-même en porte la preuve** :

- ce scénario est passé **VERT en 29,0 s** lors d'une campagne, et **ROUGE au-delà de 30 s** lors de
  la suivante, sur le **même code**. Il court donc à **une seconde** du plafond, et son issue dépend
  de la charge de la machine, jamais du produit ;
- les **trois autres** parcours clavier du même fichier portent `test.setTimeout(120_000)` — lignes
  305, 550 et 886 —, et sont mesurés à 39, 43 et 48 s. **Celui-ci n'en porte aucun**, et il est de
  la même famille : c'est un **oubli**, pas un choix.

**La seconde hypothèse est écartée** : une attente qui ne se résout jamais ne passerait jamais, or
ce scénario passe une fois sur deux.

**LA LIGNE DE BASE A ÉTÉ REFAITE, ET PAR UN AUTRE CHEMIN QUE CELUI D'INC-223.** La session
`CRM-064` ayant déjà committé son travail, `git stash -u` n'aurait rien retiré. Elle a donc
**neutralisé sa propre livraison** — la cloche de notifications, retirée de l'en-tête le temps d'une
exécution — et rejoué **ce seul scénario** :

| Arbre | Verdict du scénario §7 bis.11 |
|---|---|
| avec la cloche de `CRM-064` 3a | **échec**, dépassement de 30 s |
| cloche **neutralisée** | **échec**, dépassement de 30 s |

**Le même échec des deux côtés.** L'anomalie est confirmée **préexistante**, et étrangère à cette
unité comme à la précédente.

*Second constat de la même session, et il tient à l'ENCHAÎNEMENT, non au délai* : le scénario
« la clôture d'un budget portant des réels non saisis les COMPTE » (`budgets.spec.ts:249`) a échoué
**dans la campagne** et **passe isolément**, avec les treize scénarios de son fichier. C'est la
famille d'INC-219 et d'INC-225, et il s'y ajoute sans ouvrir d'entrée propre.

**Ce que la session suivante doit savoir.** Un verdict rouge de `e2e:ui` sur ce SEUL scénario n'est
ni une régression, ni une preuve, tant que cette entrée reste ouverte. Le reste de la campagne, lui,
est probant.

**Arbitrage attendu du responsable** : soit le scénario est allégé — il mène plusieurs gestes de
bout en bout dans un seul test —, soit son délai est relevé NOMMÉMENT par `test.setTimeout`, avec le
motif écrit. Relever le délai global de la configuration serait le contournement que
`docs/SPEC-test-harness.md` proscrit : il masquerait toute lenteur future.

**La mesure du 2026-08-26 au soir RESSERRE cet arbitrage sans le rendre.** Le remède le plus étroit
— poser `test.setTimeout(120_000)` sur ce scénario comme sur ses trois voisins — est désormais
**mesuré** comme le bon, et non plus supposé. Il n'a **pas** été appliqué : ce fichier est étranger
à `CRM-064`, et `CLAUDE.md` §3.1 demande de laisser le comportement inchangé plutôt que de corriger
au passage un défaut qui n'appartient pas à l'unité. Le geste tient en une ligne le jour où le
responsable le demande.

---

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `administration-workflows.spec.ts` 71/71 passés, dont §7 bis.11. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`administration-workflows.spec.ts` 71/71), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-227 — `armement-sequence.spec.ts` §224 dépasse les 30 s dans la série, et passe seul en 2 s

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée le 2026-08-26** par la session `CRM-064` sous-tranche 3b, rencontrée en rejouant la
campagne d'interface après correction. **Même famille qu'INC-219, INC-224 et INC-225.**

**Ce qui est mesuré, et la mesure est décisive.** Le scénario « UN SECOND ARMEMENT SUR LA MÊME
AFFAIRE EST REFUSÉ, et le refus est traduit » a été exécuté **deux fois dans la même session, sur le
même code committé** :

```
campagne 1 (17,0 min) : VERT      — les deux seuls échecs sont ailleurs, et attribués
campagne 2 (16,8 min) : ROUGE     — « Test timeout of 30000ms exceeded », mesuré à 31,3 s
isolé, juste après      : VERT     — 6 passés, ce scénario en 2,0 s
```

**CE QUE CETTE MESURE ÉTABLIT, ET POURQUOI ELLE VAUT MIEUX QU'UNE LIGNE DE BASE PAR `git stash`.**
INC-223 rapporte qu'une ligne de base par `git stash -u` ne vaut RIEN sur du travail déjà committé,
et INC-224 a dû recourir à l'arbre pré-session. Ici, la contre-épreuve est **interne** : le même
arbre, le même commit, la même commande, deux verdicts opposés à quinze minutes d'intervalle. Un
changement de code ne produit pas un verdict un coup sur deux ; l'anomalie n'est donc pas imputable
à la sous-tranche 3b, et aucune ligne de base supplémentaire ne l'établirait mieux.

**Deux mille millisecondes contre trente et un mille.** L'écart n'est pas un dépassement de peu :
isolé, le scénario prend **2,0 s**, soit un quinzième du délai. Ce qui le fait échouer dans la série
n'est donc pas sa propre lenteur, mais quelque chose que la série lui fait subir — la même signature
qu'INC-219 et INC-225, où un scénario ne rougit **jamais** seul.

**Le comportement est laissé inchangé** (`CLAUDE.md` §3.1) : l'anomalie vit dans le fichier d'une
autre unité (`CRM-063`), et la corriger au passage élargirait cette session. Aucun test n'est
désactivé, aucune temporisation n'est ajoutée, et `test.setTimeout` n'est pas relevé — relever un
délai pour faire passer un scénario qui prend 2 s masquerait la cause au lieu de la traiter.

**Arbitrage attendu du responsable** : cette famille compte désormais **quatre** entrées ouvertes
sur quatre fichiers différents. Le point commun est la SÉRIE, jamais le fichier. Tant que la cause
n'est pas cherchée pour elle-même — parallélisme, épuisement d'une ressource de la pile, ou
accumulation d'état entre scénarios —, chaque session continuera d'en consigner une de plus.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `armement-sequence.spec.ts` 9/9 passés. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`armement-sequence.spec.ts` 9/9), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-225 — deux scénarios de `commentaires-gestes.spec.ts` échouent dans la SÉRIE et jamais isolés

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée le 2026-08-26** par la session `CRM-063` sous-tranche 4c. **Même famille qu'INC-219**,
sur un autre fichier.

**Ce qui est mesuré, trois fois.** Le fichier rend **8 passés** lorsqu'il est exécuté SEUL, et un
scénario différent échoue à chaque passage de la campagne complète :

```
campagne 1 : aucun échec dans ce fichier
campagne 2 : §280 « les deux actions sont atteignables AU CLAVIER » — relecture rend l'ancien corps
campagne 3 : §149 « Camille corrige son commentaire »        — même signature
isolé, trois fois : 8 passés
```

La signature est toujours la même : l'écran affiche le corps corrigé, et la **relecture par l'API**
rend le corps d'AVANT.

**Ce que cela dit, et ce que cela ne dit pas.** L'écran écrit bien — sans quoi il n'afficherait pas
le nouveau corps. C'est la **relecture** qui voit un état antérieur, ce qui est le symptôme d'une
course entre l'écriture et la lecture, non d'un défaut de la règle. Le scénario ne l'attend pas :
il relit immédiatement.

**Le comportement est laissé inchangé** : l'anomalie vit dans les fichiers d'une autre unité
(`CRM-043`), et la corriger au passage élargirait cette session.

**Arbitrage attendu du responsable** : la relecture doit **attendre** la valeur attendue plutôt que
de la constater une fois — c'est le patron `expect.poll` que d'autres suites du dépôt emploient
déjà. Ce n'est pas une temporisation arbitraire (`CLAUDE.md` §18) : c'est une attente **sur la
condition mesurée**, qui échoue si elle ne vient jamais.

---

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `commentaires-gestes.spec.ts` 8/8 passés. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`commentaires-gestes.spec.ts` 8/8), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

## Consignée le 2026-08-27 — la recherche de la vue liste ignore la moitié des accents

### INC-233 — à 390 px, le titre de route d'un écran au nom long est illisible, et le §5.12 n'est pas appliqué

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée le 2026-08-27** par la session planifiée `CloudWorker`, unité `CRM-065` sous-tranche 2b,
trouvée **en regardant les captures d'autres unités** réécrites par la campagne d'interface
(`CLAUDE.md` §16). **Étrangère à l'unité de la session**, et laissée inchangée (`CLAUDE.md` §1,
`docs/CloudWorker.md` §3.1).

**LE DÉFAUT EST PRÉEXISTANT, ET LA LIGNE DE BASE L'ÉTABLIT** (`docs/CloudWorker.md` §2.4). La
capture `docs/captures/CRM-030/catalogue-liste-sm-390.jpg` a été relevée **des deux côtés**, sur le
commit d'avant la livraison et sur celui d'après :

| État | Titre de route rendu à 390 px |
|---|---|
| avant `CRM-065` (commit `9b17eee`) | **« Ca… »** |
| avec la commande de recherche | **« ( »** |

L'écran s'appelle « Catalogue de nœuds ». **Aucune des deux valeurs n'est lisible**, et le §12.2
pose que « le titre de la route ne se déduit de rien » — c'est le contenu que l'ordre de sacrifice
de l'en-tête protège en dernier. La sous-tranche 2b **aggrave** le défaut de quarante pixels, la
largeur de sa commande à icône ; elle ne le crée pas.

**LA CAUSE PROBABLE EST UNE RÈGLE DU §5.12 QUI N'EST PAS APPLIQUÉE.** Ce paragraphe écrit, depuis
`CRM-009` : « Sous 768 px, l'adresse passe en `sr-only` avant le titre de route ». Or
`webapp/src/app/Header.tsx` rend le nom du profil à **tous** les paliers —
`max-w-[96px] md:max-w-[var(--size-placeholder)] truncate` — et ne le passe jamais en `sr-only`.
L'identité de session occupe donc à 390 px une centaine de pixels que le §5.12 lui refuse, et ces
pixels sont exactement ceux qui manquent au titre.

**MESURE DE L'EN-TÊTE À 390 px**, avec session : marge `px-4` (32 px), quatre écarts `gap-3`
(48 px), bouton de tiroir (40 px), commande de recherche (40 px), cloche (40 px), et identité de
session — avatar 32 px, nom jusqu'à 96 px, « Se déconnecter » 40 px, plus deux écarts. Il ne reste
au fil d'Ariane qu'une poignée de pixels.

**Le comportement est laissé inchangé.** L'écran fautif est celui de `CRM-009` et `CRM-022` ; le
corriger demanderait de reprendre les captures de **toutes** les unités à 390 px et de les
**observer**, ce qui dépasse largement la sous-tranche. Aucune ligne de `Header.tsx` touchant
l'identité n'est modifiée par cette session.

**Ce que le responsable doit trancher** : rien — c'est un défaut à corriger, non un arbitrage. Deux
remèdes se présentent, et la mesure ci-dessus suffit à les départager : appliquer le §5.12 tel qu'il
est écrit (le nom en `sr-only` sous `md`) rend une centaine de pixels ; le §12.2 en désigne
d'ailleurs le contexte d'espace de travail comme premier sacrifié, ce qui est **déjà** le cas.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Le défaut ne se reproduit plus : le nom de la session passe en `sr-only` sous `md` (`webapp/src/app/Header.tsx`, INC-332) ; la capture `docs/captures/CRM-030/catalogue-liste-sm-390.jpg`, observée ce jour, montre le titre « Catalogue de nœuds » lisible à 390 px.

### INC-232 — un avertissement WebSocket fait rougir `demarrage.spec.ts` dans la série, jamais isolé

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée le 2026-08-27** par la session planifiée `CloudWorker`, unité `CRM-065` sous-tranche 2b,
rencontrée en rejouant la campagne d'interface complète derrière le changement d'en-tête. **Même
famille qu'INC-219, INC-224, INC-225, INC-227 et INC-228 — la sixième.**

**Ce qui est mesuré, et la contre-épreuve est INTERNE.** Le scénario « masquer le guide le retire de
l'accueil, et le laisse à son adresse » a été exécuté **deux fois sur le même commit**, à quelques
minutes d'intervalle :

```
campagne complète (22,6 min) : ROUGE — 685 passés, 1 échec, celui-ci
demarrage.spec.ts isolé       : VERT  — 11 passés, ce scénario en 1,3 s
```

L'anomalie relevée n'est **pas** une assertion du produit : c'est la garde de console de
`e2e/ui/fixtures.ts` §62, « aucun warning, error ou pageerror ne reste dans le navigateur », qui
attrape un avertissement du **transport temps réel** :

```
console.warning: WebSocket connection to 'ws://127.0.0.1:8000/realtime/v1/websocket?apikey=…'
failed: WebSocket is closed before the connection is established.
```

**Ce que la mesure établit.** L'avertissement dit qu'une socket a été fermée **avant** d'être
ouverte, ce qui arrive quand la page est démontée pendant l'établissement de la connexion — une
course entre la navigation et l'abonnement temps réel de `CRM-064`. Elle ne se produit que sous la
charge d'une série de six cent quatre-vingt-six scénarios ; isolée, la connexion a le temps de
s'établir. Un changement de code ne produit pas un verdict un coup sur deux : l'anomalie n'est donc
pas imputable à cette sous-tranche, et **aucune ligne de base par `git stash` ne l'établirait mieux**
(INC-223).

**Elle est étrangère à l'unité de la session** : `CRM-065` ne touche ni au guide de démarrage, ni au
transport temps réel, ni à l'abonnement de `CRM-064`. Le seul lien est que l'en-tête, modifié par
cette sous-tranche, est rendu par tous les écrans — mais l'avertissement porte sur une **socket**,
qu'aucune ligne de l'en-tête n'ouvre ni ne ferme.

**Le comportement est laissé inchangé** (`CLAUDE.md` §3.1, `docs/CloudWorker.md` §3.1). Aucun test
n'est désactivé, aucune temporisation n'est ajoutée, et **la garde de console n'est pas assouplie** :
la relâcher pour laisser passer cet avertissement retirerait au dépôt le seul contrôle qui tient la
console vierge, pour un défaut qui n'est pas le sien.

**Ce que le responsable doit trancher** : rien pour l'instant. Cette famille compte désormais six
entrées, toutes de même signature — un scénario qui ne rougit **jamais** seul —, et c'est ce compte
qui devient l'information : le harnais d'interface porte une instabilité de série que six unités
successives ont rencontrée sans qu'aucune n'en soit la cause. Elle mérite d'être traitée **pour
elle-même**, par une unité qui en ait le mandat.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `demarrage.spec.ts` 11/11 passés. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`demarrage.spec.ts` 11/11), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-231 — trois classes de deux écrans livrés ne sont PAS engendrées par le CSS produit

**CLOSE le 2026-09-24** — cinq classes remplacées (`bg-hover`, `leading-normal`, valeurs arbitraires assumées) ; `classes-css.mjs` rend « aucune classe manquante », captures renouvelées (`docs/BACKLOG.md`, INC-231 `[x]`).

*Consignée le 2026-08-27 par la session planifiée `CloudWorker`, unité `CRM-065` sous-tranche 2b.
**Étrangère à l'unité de la session**, et laissée inchangée (`CLAUDE.md` §1, `docs/CloudWorker.md`
§3.1).*

**Ce qui est mesuré.** `node scripts/lib/classes-css.mjs webapp/src webapp/dist`, après
`npm run build`, sur le commit de la sous-tranche 2b :

```
classes citées : 342
classes absentes du CSS produit : leading-relaxed ml-7 pl-7
```

Les trois sont citées par deux écrans **livrés et prouvés** :

| Classe | Où | Ce que l'effet devait faire |
|---|---|---|
| `leading-relaxed` | `webapp/src/app/ReglagesModelesEmails.tsx` ligne 570 | l'interligne du champ de corps d'un modèle |
| `pl-7` | `webapp/src/app/ReglagesNotifications.tsx` lignes 230 et 237 | l'alignement des trois mentions du §5.7 ter sous leur case |
| `ml-7` | `webapp/src/app/ReglagesNotifications.tsx` ligne 244 | l'alignement de l'alerte de refus sous la même case |

**Pourquoi elles n'existent pas.** Le §11 du design system remet à zéro les espaces de noms de
Tailwind : l'échelle d'espacement est **close** et ne porte que `0, 1, 2, 3, 4, 6, 8, 12`. `7`
n'en fait pas partie, et `--leading-relaxed` n'est pas déclaré — `tokens.css` ne déclare que
`--leading-normal` et `--leading-tight`. **Une classe dont le jeton n'est pas déclaré n'est pas
engendrée du tout, et en silence** : c'est le corollaire mesuré du §11, et la faute exacte qu'INC-158
a déjà consignée pour `h-1.5` et `py-0.5`.

**Ce que cela coûte, et ce que cela ne coûte pas.** Les trois mentions de
`ReglagesNotifications.tsx` se rendent **collées au bord gauche** au lieu d'être alignées sous le
libellé de leur case : le §5.7 ter demande que la mention vive « sous le champ », ce qui reste vrai
— elle y est —, mais son alignement ne l'est pas. Aucun contraste, aucune cible interactive et
aucune règle d'accessibilité n'est en cause. Le corps d'un modèle d'email perd son interligne
détendu et prend celui du corps ordinaire.

**Comment le défaut a survécu.** `scripts/lib/classes-css.mjs` n'est appelé que par trois harnais —
`verify-board.sh`, `verify-formulaire.sh`, `verify-liste.sh` —, dont aucun ne porte sur ces deux
écrans. Le contrôle est **global** par construction : il lit tout `webapp/src`. Ces trois classes
auraient donc été dénoncées par n'importe laquelle de ces trois exécutions, et c'est la **rareté de
leur exécution**, non un trou du contrôle, qui explique la survie. **INC-184** décrit une autre
limite du même outil ; celle-ci n'en est pas une.

**Le remède, non appliqué.** Les trois s'écrivent en valeur arbitraire assumée — `pl-[28px]`,
`ml-[28px]`, `leading-[1.7]` — exactement comme le §5.29 l'exige d'une mesure hors de l'échelle,
et comme la sous-tranche 2b vient de le faire pour ses propres `pl-[36px]` et `pr-[72px]`, que ce
même contrôle a dénoncés **avant commit**. La correction touche deux écrans que la session ne
livre pas, et dont les captures devraient être reprises et **observées** (`CLAUDE.md` §16) : elle
appartient à `CRM-063` et à `CRM-064`, pas à celle-ci.

**Ce que le responsable doit trancher** : rien. C'est un défaut à corriger, non un arbitrage — il
est consigné pour que la session qui reprendra l'un de ces deux écrans le trouve.

**RÉSOLUE le 2026-09-24** (décisions 592 et 594). Le build rendait alors CINQ classes absentes — les
trois d'origine, plus `bg-surface-2` et `mt-0.5` de la mention de lecture seule des objectifs. Les
cinq sont remplacées : `bg-hover` et `leading-normal`, jetons du design system ; 28 px et 2 px en
valeurs arbitraires assumées, faute de palier sur l'échelle. `classes-css.mjs` rend « aucune classe
manquante », les captures des deux écrans changés sont renouvelées et relues. Trois écarts voisins
que le contrôle ne voit pas sont consignés en INC-251.

---

### INC-234 — une réécriture de `cards` remet les statistiques à zéro, et le scénario `count=planned` tombe

**CLOSE le 2026-11-28** — le scénario `count=planned` n'existe plus sous la forme décrite : `e2e/api/liste-cards.spec.ts` mesure que `count=planned` est faux et justifie `count=exact`, sans dépendre des statistiques de `cards`.

**Consignée le 2026-08-27 par la session qui a livré l'arbitrage d'INC-230** (migration 69,
décision 532 §2). Le défaut n'est pas dans le produit : il est dans une **preuve**, et sa cause est
un effet de bord mesuré de toute migration qui réécrit une table.

**Ce qui est mesuré.** `e2e/api/liste-cards.spec.ts` §« `count=planned` est FAUX sur ce channel »
assure que l'estimation du planificateur diffère du compte exact — c'est ce qui justifie que la
pagination emploie `count=exact` (décision 187). Or `alter column … set expression` **réécrit la
table et remet `reltuples` à zéro** : tant qu'`ANALYZE` ou l'autovacuum n'a pas repassé, l'estimation
peut coïncider avec le compte exact, et l'assertion tombe.

```
juste après la migration 69, en série  => le scénario ÉCHOUE
le même scénario rejoué seul            => 1 passé
la série API entière rejouée ensuite    => 1016 passés, aucun échec
pg_class : reltuples=41  relpages=4  last_analyze=jamais
count=planned => 6        count=exact => 4
```

**Ce que cela ne dit pas.** Ce n'est **pas** un flake, et « intermittent » n'est pas le diagnostic :
la cause est nommée et reproductible — réécrire `cards`, puis lancer la série avant qu'`ANALYZE`
n'ait tourné. Ce n'est pas non plus un défaut du produit : `count=exact`, que la pagination emploie
réellement, reste juste dans tous les cas, et c'est la seule propriété dont l'écran dépend.

**Le comportement est laissé inchangé** (`docs/CloudWorker.md` §3.1) : ni le test désactivé, ni une
temporisation, ni une tolérance ajoutée à l'assertion — chacune affaiblirait une preuve qui dit
quelque chose de vrai.

**Ce qui est à faire, et ce n'est PAS un arbitrage** (§4.1 bis) : rendre le scénario déterministe
en lui faisant établir sa propre condition, plutôt qu'en la supposant. La voie la plus simple est
un `ANALYZE public.cards` en fin de `supabase/seed/apply-seed.sh` — le seed est déjà le contrat qui
pose l'état de départ des preuves, et des statistiques à jour y ont leur place au même titre que
les données. **Relève de `CRM-042`**, avec le reste du travail d'INC-230.

## Consigné le 2026-08-28 — un raccourci clavier qui ne prend pas dans la série complète, et prend seul

### INC-235 — `inbox.spec.ts` §« LA PALETTE Y MÈNE RÉELLEMENT » échoue dans la campagne d'interface complète, jamais isolé

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-28 par `CRM-055` tranche 2, comportement inchangé** — constat **étranger à la
tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui est mesuré**, sur la pile debout et seedée, campagne lancée SEULE et sans qu'aucune autre
commande ne touche `webapp/dist` pendant son exécution :

```
npm run e2e:ui                       => 700 passés, 1 ÉCHEC, 23,5 min
npm run e2e:ui -- e2e/ui/inbox.spec.ts => 10 passés, aucun échec, 23,3 s
```

L'assertion qui tombe est `e2e/ui/inbox.spec.ts:372` :

```
await page.keyboard.press('ControlOrMeta+k')
await expect(page.getByTestId('champ-recherche')).toBeFocused()

  Expected: focused
  Received: inactive
  14 × locator resolved to <input value="" type="search" role="combobox" …>
```

**LE CHAMP EXISTE ET N'EST JAMAIS FOCALISÉ.** Playwright le résout quatorze fois en cinq secondes :
ce n'est donc ni un rendu manquant, ni une navigation ratée. Le raccourci `Ctrl+K` n'a pas produit
son effet, sur `/board`, au rang **456** de la série.

**Pourquoi ce constat est ÉTRANGER à la tranche 2 de `CRM-055`**, et c'est mesuré et non supposé :

- l'assertion porte sur `/board` et sur le champ de la palette de recherche (`CRM-065`), deux
  surfaces que le changement ne touche pas ;
- le diff de la tranche porte sur `public.unclassify_message`, le pied du panneau de LECTURE d'un
  message de l'inbox, le registre de types du fil, et des clés de traduction. Aucun gestionnaire de
  touche global, aucun composant de `/board`, aucune route ;
- le même fichier, joué seul, rend ses **dix** scénarios verts, celui-ci compris.

**Ce que la LIGNE DE BASE du `docs/CloudWorker.md` §2.4 n'a PAS été exécutée, et pourquoi c'est dit
plutôt que tu.** Le `git stash -u` qu'elle prescrit ne retirerait rien : le changement est
**committé**, et sa migration `0070` est **appliquée à la base**, qu'un `stash` ne défait pas. Une
ligne de base honnête exigerait de repartir du commit d'avant la session ET de reconstruire la
pile, soit bien plus que le budget d'une session. Le raisonnement ci-dessus le remplace, et il est
donné comme tel : **un raisonnement, pas une mesure de comparaison**.

**Ce qui reste à établir, et ce n'est PAS un arbitrage** (§4.1 bis) : la CAUSE de la non-prise du
raccourci au rang 456. Deux pistes, et aucune n'est tranchée ici faute d'appartenir à cette tranche —
un gestionnaire posé sur un nœud que la navigation précédente n'a pas encore remplacé, ou une page
qui n'a pas rendu le focus au document après un scénario voisin (INC-192 décrit un défaut de cette
famille). C'est le **deuxième** constat du dépôt de la forme « échoue en série, passe seul » après
INC-219, et la répétition dit que le sujet mérite d'être traité pour lui-même : **relève de
`CRM-065`**, qui porte la palette.

**SECONDE MESURE, 2026-08-28, session `CRM-084` tranche 3.** La campagne complète de cette session
rend **715 passés, AUCUN échec**, sur un dépôt qui porte quatorze scénarios d'interface de plus que
celui où l'entrée a été ouverte. Le scénario incriminé — `inbox.spec.ts` § « LA PALETTE Y MÈNE
RÉELLEMENT » — est passé **en série**, au rang où il échouait.

**L'entrée RESTE OUVERTE, et le constat ne la ferme pas.** Une occurrence non reproduite n'établit
aucune cause, et « ça ne s'est pas reproduit » n'est pas un diagnostic — c'est exactement le
raisonnement que la famille d'INC-219 interdit. Ce qui est acquis est que l'échec n'est **pas
déterministe** sur ce code : il l'était déjà dans l'entrée d'origine, qui notait que le fichier joué
seul rend ses dix scénarios verts. Cette seconde mesure ajoute qu'il ne l'est pas non plus **en
série**. Comportement inchangé, aucun test désactivé, aucune temporisation ajoutée.

**TROISIÈME MESURE, 2026-08-30, session `CRM-066` tranche 2 c, et elle apporte un fait NOUVEAU.**
Sur un seul et même arbre de travail, le même scénario a été joué **trois fois** :

```
npm run e2e:ui                        => 729 passés, AUCUN échec, 15,8 min
scripts/verify-harness.sh --rapide    => 728 passés, 1 ÉCHEC — celui-ci, à l'assertion 372
npm run e2e:ui -- inbox.spec.ts       => 10 passés, aucun échec, 16,9 s
```

L'échec est donc survenu **dans la campagne lancée par le harnais**, et non dans la campagne lancée
directement, sur le MÊME code et la MÊME base. Ce que cela retire de la description d'origine : « il
échoue en série, il passe seul » est trop simple — il passe aussi **en série**, une série complète
verte l'ayant précédé de vingt minutes. Ce que cela ajoute : l'occurrence du harnais suit ses
contrôles 1 à 4, qui reconstruisent `webapp/dist` et rejouent `e2e:api`, de sorte que la campagne
d'interface s'y exécute derrière d'autres commandes — une différence d'ENVIRONNEMENT d'exécution,
non de code.

**Ce qui reste vrai, et pourquoi l'entrée reste OUVERTE** : l'échec n'est pas déterministe, sa cause
n'est pas établie, et « ça ne s'est pas reproduit deux fois sur trois » n'est toujours pas un
diagnostic. Le constat est étranger à la tranche 2 c, dont le diff ne touche ni `/board`, ni la
palette, ni aucun gestionnaire de touche : il porte sur des données de démonstration, une suite
pgTAP, un contrat d'API et des harnais. Comportement inchangé.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `inbox.spec.ts` 10/10 passés, puis 10/10 à nouveau. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`inbox.spec.ts` 10/10 deux fois), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-236 — `administration-workflows.spec.ts` § « les deux gestes se mènent au clavier seul » expire, en série COMME isolé

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Consignée le 2026-08-28** par la session `CRM-082` (décision 542), constat **étranger à son
changement** et laissé **inchangé** conformément au `CLAUDE.md` §13.

**Ce qui est mesuré.** La campagne d'interface de fin de session rend **715 passés, 1 échec** :

```
[ui] e2e/ui/administration-workflows.spec.ts:1118
     « la grille champ × étape sur la vraie base (§7 bis.11) »
     › « les deux gestes se mènent au clavier seul »

Test timeout of 30000ms exceeded.
Error: apiRequestContext.get: Target page, context or browser has been closed
   at purgerChamps (e2e/ui/administration-workflows.spec.ts:683:32)
   at e2e/ui/administration-workflows.spec.ts:1139:10
```

La seconde ligne est une **conséquence**, non la cause : le corps du scénario expire d'abord, puis
le `finally` tente sa purge sur un contexte déjà fermé. C'est l'expiration des trente secondes qu'il
faut expliquer, pas la purge.

**CE N'EST PAS UN ALÉA DE SÉRIE, et c'est la différence avec INC-219 et INC-235.** Rejoué **seul**,
le scénario échoue de la même façon, au même endroit :

```
npx playwright test --project=ui administration-workflows -g "les deux gestes se mènent au clavier seul"
  => 1 failed, 1 passed
```

Les deux entrées citées décrivent des scénarios verts isolément et rouges en série ; celui-ci est
rouge des deux façons. Il est donc **déterministe**, et une session qui le traitera n'aura pas à
reproduire une condition de course.

**LA LIGNE DE BASE A ÉTÉ ÉTABLIE** (`docs/CloudWorker.md` §2.4), sur cette preuve seule et non sur la
campagne : les six fichiers modifiés par la session ont été ramenés au commit `426162f`, la webapp
reconstruite, et le scénario rejoué. **Il échoue à l'identique**, `1 failed, 1 passed`. L'anomalie
est présente des deux côtés : elle est **préexistante**. Le diff de la session ne touche d'ailleurs
ni l'éditeur de workflows, ni la grille champ × étape, ni aucun de leurs modules — il est confiné aux
tableaux d'objectifs, à leur suite pgTAP, à leur harnais et à la documentation.

**Ce qui n'est PAS établi, et n'est pas supposé :** la cause. Le scénario a été livré vert par la
sixième tranche de `CRM-076`, et sa révision d'alors — « la confirmation reçoit le focus, donc
*Entrée* suffit » — indique que le parcours dépend d'un placement de focus. Deux pistes non
départagées : la confirmation ne reçoit plus le focus qu'attend
`expect(page.getByRole('button', { name: 'Exiger ce champ' })).toBeFocused()`, ou la cellule n'est
plus atteinte par `tabVers`. Aucune n'est vérifiée ici : établir laquelle demande de rejouer le
parcours à l'écran, ce qui appartient à l'unité qui porte cet éditeur.

**Relève de `CRM-076`** (éditeur administrateur de workflows), qui porte la grille champ × étape.

**Mesure du 2026-10-24 (session de `CRM-113`).** Toujours rouge, en campagne comme seul, à la même ligne (`:1114`,
expiration de 30 s, puis la purge sur un contexte fermé). Ligne de base établie : `webapp/` et `e2e/ui/` ramenés à
`f2a1dd8`, commit antérieur à `CRM-113`, il échoue à l'identique. La suggestion que `CRM-113` ajoute au seed allonge la
liste « Suggestions de l'IA en revue » de l'éditeur, donc le chemin de `tabVers` : elle a été **retirée** de la base de
développement et le scénario rejoué, qui échoue encore. Le seed a ensuite été réappliqué, et il a recréé la suggestion
par la vraie fonction. Le scénario expiré laisse son champ `e2e-wf-grille-clavier` sur le workflow source, et
`apply-seed.sh` refuse alors de reconstruire la copie (« le workflow source porte des champs étrangers au seed ») : il
faut purger ce champ avant de réappliquer le seed.

**Statut :** ouvert. Comportement inchangé, aucun test désactivé, aucune temporisation ajoutée.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `administration-workflows.spec.ts` 71/71 passés, dont le scénario du clavier seul. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`administration-workflows.spec.ts` 71/71), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-237 — les captures du palier `sm-390` sont prises sur une page DÉCALÉE, et aucune assertion ne le voit

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Nature :** défaut de PREUVE — non du produit —, **préexistant** à la tranche 3 de `CRM-083`,
relevé en observant une capture (`CLAUDE.md` §16) et laissé **inchangé**, sa correction touchant le
harnais de captures de tout le dépôt.

**Ce qui est mesuré, le 2026-08-28.** `docs/captures/CRM-083/lecture-seule-sm-390.jpg`, produite par
la tranche 3, montre le titre de l'écran **amputé d'environ huit pixels à gauche** — « bjectifs du
trimestre » —, ainsi que la mention et le sous-titre. Trois pastilles de track de la barre latérale
**dépassent** sur le bord gauche. La même amputation est présente à l'identique sur
`docs/captures/CRM-083/canevas-sm-390.jpg`, produite par la **tranche 1**, semaines avant ce
changement : le défaut lui est donc antérieur et étranger.

**Pourquoi aucune preuve ne rougit, et c'est le point.** Les scénarios de palier mesurent le
**débordement** — `scrollWidth > clientWidth` — et la tranche 3 y a ajouté le **défilement**
résiduel — `documentElement.scrollLeft`. Les deux sont **conformes** : zéro débordement, zéro
défilement. Le décalage ne vient donc ni de l'un ni de l'autre.

**La cause, telle que la mesure la désigne.** Les scénarios de palier naviguent à **1440 px**, où la
barre latérale est déployée, puis appellent `setViewportSize` en boucle jusqu'à 390 px. La barre
passe alors en tiroir, mais l'état ouvert hérité de la largeur précédente reste posé, et la surface
de contenu demeure translatée. Mesuré indirectement : un scénario qui NAVIGUE directement à 390 px
ne trouve pas le lien « Objectifs » cliquable — « element is outside of the viewport » —, ce qui
établit que le tiroir y est bien fermé quand la page est ouverte à cette largeur.

**Ce que cela coûte.** Toutes les captures `sm-390` du dépôt — le document en porte
**soixante-six** — montrent un rendu que le produit ne produit PAS pour un utilisateur arrivant sur
un téléphone. La vérification visuelle du `CLAUDE.md` §16 s'exerce donc, à ce palier, sur une image
qui n'est pas l'écran.

**L'issue retenue, et elle n'est pas un arbitrage** (`docs/CloudWorker.md` §4.1 bis, liste fermée) :
la boucle de paliers doit **recharger la page après le changement de largeur**, ou naviguer à la
largeur cible, de sorte que le tiroir prenne l'état que cette largeur commande. Le contrôle qui la
garde est une mesure de la position gauche du titre, comparée à celle du conteneur — jamais une
inspection visuelle.

**Pourquoi elle n'est pas exécutée ici.** Elle touche `e2e/ui/captures.ts` ou la boucle de chaque
suite, et **réécrit les soixante-six captures** du palier dans une dizaine d'unités, dont aucune
n'est celle de cette session. La corriger au passage serait solder d'autres unités sous couvert de
celle-ci (`CLAUDE.md` §13, `docs/CloudWorker.md` §3.1).

**Statut :** ouvert, issue RETENUE et écrite, mise en œuvre due — elle appartient à la prochaine
session qui touche au harnais de captures.

**Mise à jour du 2026-10-25 (session `CRM-083`) — la cause MESURÉE, et la correction appliquée à `CRM-083`.** Le contenu
n'était **pas décalé** : à 390 px, le titre est à 16 px, `main` à 0, aucun défilement. C'est la **barre latérale**,
passée en tiroir **pendant sa transition** de fermeture, qui recouvrait le bord gauche — son bord droit mesuré à
+7,8 px à 390 px, et à **+240 px à 900 px**, par-dessus le titre. D'où l'échec de la garde que l'issue prévoyait (la
position du titre) : elle passait. La garde retenue mesure le **recouvrement** — bord droit de `barre-laterale` au plus
au bord gauche de `main` — ; elle est **rouge sans le rechargement** (204 px de recouvrement à 900 px), verte avec.
`e2e/ui/objectifs.spec.ts` rejoint désormais chaque palier par `setViewportSize` puis `reload` (`atteindrePalier`) et
garde chaque capture par `attendreContenuEnPlace` ; ses captures `sm-390` et `md-900` sont renouvelées et observées.
**Reste ouvert** pour les autres suites du dépôt, qui gardent la boucle par simple redimensionnement : la même
correction s'y applique, unité par unité, ou dans `e2e/ui/captures.ts`.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — **CORRIGÉE pour toutes les suites.** `capturer()` (`e2e/ui/captures.ts`) attend la fin des transitions de la barre latérale avant la capture, quel que soit leur état final (un tiroir ouvert à dessein reste ouvert) ; aucune durée n'est attendue. Rouge avant : `e2e/ui/captures-palier.spec.ts`, la transition allongée à trois secondes après le passage de 1440 à 390 px, la barre recouvre encore le contenu de **247,85 px** quand la capture rend la main ; vert après, 3/3 en `--repeat-each=3`. `objectifs.spec.ts` rejoué : 57 passés, un échec étranger (503 de transport, voir INC-311). Les captures `sm-390` existantes ne sont pas réécrites ici : elles se renouvellent au prochain passage de chaque unité (docs/SPEC-captures.md §2). **Statut : close.**

## Consigné le 2026-08-29 — l'ancienneté d'une ligne de coût repose sur une colonne que tout écrivain peut poser

### INC-238 — `card_costs.created_at` est acceptée telle quelle par PostgREST, y compris pour un appelant ordinaire

**CLOSE le 2026-10-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**MESURÉ le 2026-08-29, mesure M6 de la session `CRM-084` tranche 4**, avec le **jeton réel** de
`admin@p2enjoy.test` — donc sans la clé de service, qui aurait rendu le constat sans portée :

```
POST /rest/v1/card_costs
{ "card_id": …, "budget_id": …, "label": "Sonde M6", "estimated_cost": 1,
  "created_at": "2026-05-01T09:00:00Z" }

=> 201, et la réponse rend created_at = 2026-05-01T09:00:00+00:00
```

La valeur envoyée est **conservée telle quelle** : aucun trigger ne la réécrit, aucun privilège ne
retire la colonne de l'insertion. La même mesure sur `updated_at` est sans objet — le trigger de
mise à jour la repose.

**Ce que cela coûte, et ce que cela ne coûte pas.** Rien n'est faux dans le produit livré : la
colonne « Ancienneté » du §4.8 et la variante de danger que la tranche 4 lui ajoute
(`docs/SPEC-costs.md` §2.1 bis) lisent fidèlement ce que la base porte. Mais l'ancienneté est
désormais un **signal** et non plus seulement une information, et un signal se falsifie en posant sa
propre date à l'insertion. Ce n'est pas une brèche d'autorisation — il faut déjà le droit d'écrire
la ligne —, c'est une garantie d'intégrité absente : la ligne peut naître avec l'âge qu'on veut.

**Pourquoi ce n'est pas corrigé ici.** La machinerie des colonnes protégées appartient à `CRM-013`,
qui la pose table par table ; `card_costs` n'y a jamais été inscrite. L'y ajouter demande la
migration de `CRM-013`, sa suite pgTAP et son harnais `verify-colonnes-protegees.sh` — c'est solder
une autre unité sous couvert de celle-ci (`CLAUDE.md` §13, `docs/CloudWorker.md` §3.1). Le
comportement reste donc **inchangé**, et le seed s'en sert d'ailleurs délibérément pour antidater sa
ligne en retard (`docs/SPEC-costs.md` §2.1 bis, mesure M5).

**Issue RETENUE, et ce n'est pas un arbitrage** (`docs/CloudWorker.md` §4.1 bis, liste fermée) :
`created_at` de `card_costs` rejoint les colonnes protégées de `CRM-013`, refusée à l'insertion
comme à la mise à jour pour `authenticated`, et laissée à la clé de service — sans quoi le seed
perdrait le seul chemin qui rend la variante démontrable.

**Statut :** ouvert, issue retenue et écrite, mise en œuvre due — elle appartient à `CRM-013`.

**CLOSE le 2026-10-25 — mise en œuvre par `CRM-013` (décision 687, `docs/SPEC-permissions-rls.md` §4.4.7), migration
`0104`.** L'issue retenue est appliquée telle qu'écrite, et étendue à `card_revenues` dont l'onglet « À saisir » lit la même
ancienneté (le même partout) ; `updated_at` suit. Mesuré sur la pile, avec le jeton réel de l'administratrice : avant,
`POST card_costs` avec `created_at` rend `201` et la date est conservée, `PATCH {created_at}` rend `200` ; après, `403` /
`42501` et aucune ligne créée ni modifiée. La clé de service antidate toujours : le seed est inchangé. Écarts nommés et
non fermés : `created_at` des réels et `cards.created_at` à l'insertion, qu'aucun signal ne lit (§4.4.7).

### INC-239 — la série des 77 harnais, rejouée d'affilée, laisse la base dans un état que `./runDev.sh` NE RÉPARE PAS

**CLOSE le 2026-08-29.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-29 par la session qui a rejoué la série entière** — décision 553. Comportement
inchangé : l'entrée mesure, elle ne corrige pas.

**Ce qui a été mesuré, et c'est une mesure, pas une hypothèse.** Les 77 `scripts/verify-*.sh` ont été
rejoués séquentiellement, seuls, sur une pile montée et seedée le matin même — 82 min, 42 verts,
31 rouges, 4 interrompus au plafond de 900 s. La série terminée, `./runDev.sh` **refuse de
redémarrer la pile** :

```
Container p2enjoy-migrations Error service "migrations-runner" didn't complete successfully: exit 3

psql:/migrations/0054_relances_automatiques.sql:77:
  ERROR:  check constraint "card_events_type_check" of relation "card_events"
          is violated by some row
```

**Le mécanisme, et il est exact.** `0054_relances_automatiques.sql` réécrit
`card_events_type_check` sous une garde : elle ne réécrit **que si** la contrainte courante ne cite
pas déjà `stalled`. La garde protège le cas normal — sur une base à jour, `0070` a porté le
vocabulaire à **dix-neuf** valeurs, `stalled` y figure, et `0054` passe son tour. Mais un harnais de
la série dégrade cette contrainte et la restaure en rejouant une migration ANTÉRIEURE : la contrainte
revient alors à un vocabulaire d'où `stalled` est absent, la garde de `0054` devient vraie, `0054`
réécrit les **quinze** valeurs de son époque — et les lignes que le seed et les preuves ont écrites
depuis avec un type postérieur (`mail_unclassified` de `CRM-055` tranche 2, entre autres) violent la
contrainte qu'on vient de rétrécir.

**Ce que cela dit de la série, et c'est le fait le plus important de la journée.** La leçon du
2026-08-27 disait que deux séries de preuves sur une seule base **se mesurent l'une l'autre**. La
mesure d'aujourd'hui est plus forte : la série n'est pas seulement bruyante, elle est **non
idempotente sur la base**, et son état final n'est pas rattrapable par le chemin ordinaire. Seul
`./resetMe.sh` — destruction des volumes et redémarrage à froid — la répare ; il a été exécuté et
rend la pile saine.

**En conséquence, les 31 rouges de la série NE SONT PAS des verdicts** tant que chacun n'a pas été
rejoué SEUL sur une base réinitialisée. La preuve en est faite sur un cas : `verify-snooze` rendait
« 71 contrôles, aucune anomalie » le 2026-08-28, et rend « 70 contrôles, 4 en échec » en série, sur
un dépôt dont aucun fichier n'a bougé entre les deux.

**LA CONSÉQUENCE POUR `CRM-087`, ET ELLE EST SÉRIEUSE.** L'unité fait reposer `./runProd.sh
--migrate` sur une prémisse écrite dans son backlog : « les 52 migrations sont écrites pour être
rejouables, la pile de développement le prouve à chaque démarrage ». Cette preuve-là ne vaut que sur
une base dont les **données** ne contiennent aucun type d'événement postérieur à `0054`. Le rejeu
intégral sur une production **peuplée** rencontre exactement la situation mesurée ici dès que la
garde de `0054` s'évalue à vrai — et il échoue **au milieu du répertoire**, une transaction par
fichier, laissant les migrations suivantes non appliquées.

Ce n'est pas hypothétique : c'est le scénario observé, à ceci près que ce qui a rétréci la contrainte
était un harnais et non un incident. Toute cause qui ramène `card_events_type_check` à un état sans
`stalled` produit le même échec.

**Issue retenue, et elle n'est PAS mise en œuvre ici** (`CLAUDE.md` §18 : la cause se corrige dans
l'unité qui la porte, pas au passage). La garde de `0054` juge sur la présence de `stalled`,
c'est-à-dire sur **le vocabulaire de son époque** ; elle devrait juger sur le fait que la contrainte
courante est **au moins aussi large** que celle qu'elle poserait — ou, plus simplement et dans la
ligne du responsable, ne jamais RÉTRÉCIR un vocabulaire déjà élargi. La mise en œuvre appartient à
`CRM-062`, qui porte `0054`, et la vérification de la prémisse de rejouabilité appartient à
`CRM-087`, dont la preuve sur pile réelle reste due.

**MISE EN ŒUVRE le 2026-08-29 — décision 558, et l'issue retenue n'est NI l'une NI l'autre des deux
formulations ci-dessus.** La lecture du répertoire donne une cause plus simple que l'entrée ne le
supposait : **neuf** migrations réécrivent `card_events_type_check` — `0016`, `0017`, `0020`, `0025`,
`0030`, `0044`, `0054`, `0061`, `0070` —, **huit portent les deux gardes d'INC-144**, et la `0054`
est la **seule** à n'avoir que la première. C'est mot pour mot le défaut d'INC-210, qui avait frappé
la `0044` le 2026-08-25 : les deux fois, la migration fautive était celle qui posait « le vocabulaire
le plus large du dépôt » et s'en croyait dispensée. *Être la plus large* est un état **daté**, que la
migration suivante défait.

La seconde garde est donc posée sur la `0054` **dans la forme exacte des huit autres** — plutôt
qu'une troisième forme de garde inventée pour elle seule, qui recréerait précisément l'exception
ayant coûté deux incidents. Le comportement le plus simple, et le même partout.

**REPRODUIT AVANT D'ÊTRE CORRIGÉ** (`CLAUDE.md` §18), sur la pile réelle et seedée : contrainte
ramenée aux neuf valeurs d'avant la `0020`, répertoire rejoué, **conteneur sorti en `3`** sur
`0054:77` — « check constraint "card_events_type_check" of relation "card_events" is violated by some
row », les lignes du jeu portant `contact_linked`. Après correction, **sur la même base restée
cassée** : sortie **`0`**, vocabulaire rendu **entier à dix-neuf valeurs** et **`VALID`**.

**LA PREUVE DURABLE EST UN CONTRÔLE DE RÉPERTOIRE**, section 7 de `scripts/verify-migrations.sh` —
**32 contrôles, aucune anomalie**, contre 28 avant. Aucune preuve lisant `pg_constraint` ne pouvait
trouver ce défaut : après un rejeu complet, la dernière autorité a gagné et le schéma final est
correct des deux côtés de la correction. Le contrôle lit donc les **fichiers**, recense les
migrations convergentes **sur le répertoire** à chaque exécution — jamais en dur —, et exige de
chacune la garde sur les lignes. Éprouvé dans **trois** sens sur un répertoire minimal muté, et
vérifié sur le **vrai** `0054` d'avant correction, qu'il désigne comme fautif.

**LES TROIS HARNAIS QUE L'ENTRÉE NOMMAIT SONT VERTS**, rejoués seuls : `verify-relances`
**93 contrôles, aucune anomalie** (5 anomalies avant), `verify-move-card-to-channel` **49** (3 en
échec avant), `verify-change-channel-workflow` **23** (2 en échec avant). Ils savent désormais se
restaurer eux-mêmes : leur voie de restauration rejoue une migration antérieure, et c'est
exactement ce que la garde manquante rendait destructeur.

**UNE RÉVISION DE PREUVE, ET ELLE EST NOMMÉE** (`docs/CloudWorker.md` §3.1). Le contrôle §7 ter de
`verify-relances.sh` comparait le vocabulaire restauré à une **constante de quinze valeurs**, celle
de l'époque de la `0054` ; il rougissait donc sur un rejeu parfaitement correct depuis que la `0070`
en a posé dix-neuf — famille d'INC-191, d'INC-175 et d'INC-242. La preuve est **révisée, jamais
retirée**, et elle en ressort plus forte : la référence est le vocabulaire **relevé dans la base
avant la dégradation**, si bien que le contrôle exige que le rejeu restaure exactement ce qu'il a
trouvé — la propriété réellement en cause, et qui ne peut plus se périmer. Un témoin refuse la
référence si elle ne cite pas `stalled`.

**CE QUE CELA DONNE À `CRM-087`.** Sa prémisse écrite — « les migrations sont rejouables, la pile de
développement le prouve à chaque démarrage » — était fausse sur une base **peuplée** dont la
contrainte a régressé, et c'est ce que cette entrée mesurait. Elle a désormais une preuve : le
contrôle §7 ter rejoue le répertoire **entier** sur une base peuplée dont la contrainte est réduite,
et exige la sortie `0` avec restauration intégrale. La prémisse n'est plus supposée, elle est
mesurée à chaque exécution du harnais.

**Statut :** **close** — mise en œuvre par la décision 558, comportement corrigé, preuve durable
posée, les trois harnais nommés verts. L'état final du schéma est **inchangé** : aucune opération
manuelle de déploiement n'est due.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Close le 2026-08-29 (décision 558) comme la fiche le dit : le garde-fou de restauration, le contrôle §7 ter de `scripts/verify-relances.sh` et la reconstruction à neuf de la décision 675 (INC-289) tiennent.

### INC-240 — `0021` et `0035` référencent encore `card_comments.mentions`, colonne que `0063` a SUPPRIMÉE

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-29 par la session qui a rejoué la série entière** — décision 553. Comportement
**inchangé** : le défaut appartient à `CRM-064`, il est consigné et mesuré, pas corrigé au passage
(`docs/CloudWorker.md` §3.1).

**COMMENT IL A ÉTÉ TROUVÉ.** `scripts/verify-identites.sh`, rejoué **SEUL sur une base
réinitialisée** — donc hors de tout collatéral de série (INC-239) —, rend **23 contrôles, 2 en
échec** :

```
ECHEC supabase/tests/0023_identites_et_memberships_surs.test.sql — 2 assertion(s) en échec sur 84
      not ok 82 - 82 — supprimer le compte auteur n'est pas bloqué par sa parole
      #     died: 42703: record "new" has no field "mentions"
```

**LA CAUSE, MESURÉE SUR LES FICHIERS.** `0063_mentions_commentaires.sql` (`CRM-064`) remplace la
colonne `card_comments.mentions` par la table `public.card_comment_mentions`, et la supprime pour de
bon à sa ligne 753 :

```
alter table public.card_comments drop column if exists mentions;
```

Quatre migrations définissent `app.card_comments_avant_maj()`. `0015` **a été corrigé** pour cette
suppression, `0063` est le nouvel état — mais **`0021` et `0035` ne l'ont pas été** et citent
toujours la colonne disparue dans leur porte étroite de détachement référentiel :

```
supabase/migrations/0021_identites_et_memberships_surs.sql:252
supabase/migrations/0035_commentaires_lot_g.sql:236 et :252
        and new.mentions     is not distinct from old.mentions
```

**POURQUOI LA PILE DE DÉVELOPPEMENT NE LE VOIT PAS**, et c'est ce qui rend le défaut durable : le
rejeu du répertoire **complet** applique `0021`, puis `0035`, puis `0063` — la dernière écriture
gagne, l'état final est sain, et rien ne rougit. Le défaut n'apparaît qu'au moment où une exécution
s'arrête, ou vise, **entre `0021`/`0035` et `0063`**. C'est précisément ce que fait
`verify-identites.sh`, qui rejoue `0021` pour éprouver sa convergence — et ce que fait
`verify-commentaires.sh`, qui rejoue le lot G : **sa seconde anomalie, « une suite
commentaires/identités reste rouge après restauration », a la MÊME cause**, et n'est donc pas un
second défaut.

**CE QUE COÛTE LE DÉFAUT QUAND IL SE MANIFESTE.** La fonction est le trigger `before update` de
`public.card_comments`. Tant qu'elle porte le corps de `0021` ou de `0035` sur une base où la colonne
n'existe plus, **toute mise à jour d'un commentaire échoue** en `42703` : modifier un commentaire,
le supprimer en douceur, et le détachement référentiel qui anonymise ses commentaires quand un
compte est supprimé — le geste même que l'assertion 82 éprouve.

**LA CONJONCTION AVEC INC-239, ET C'EST LÀ QUE C'EST SÉRIEUX.** `CRM-087` fait rejouer le répertoire
INTÉGRAL en production, une transaction par fichier. INC-239 mesure que ce rejeu peut **échouer en
cours de répertoire** — sur `0054`, garde de `card_events_type_check`. Si l'échec tombe entre `0021`
et `0063`, la production reste avec un `app.card_comments_avant_maj()` qui référence une colonne
supprimée : les commentaires deviennent **non modifiables** et la suppression d'un compte échoue,
sans qu'aucune migration ultérieure ne vienne réparer puisque le rejeu s'est arrêté.

**Issue retenue, NON mise en œuvre ici.** Les deux fichiers doivent cesser de citer une colonne
disparue — la ligne du responsable dit qu'un écart se nomme plutôt qu'il ne se masque, et une
migration qui décrit un schéma qui n'existe plus est un écart. La correction touche des migrations
déjà appliquées, donc `docs/PROD_MIGRATIONS.md` et les preuves de convergence de `CRM-022` : c'est
une unité de travail, pas un paragraphe ajouté au passage (`CLAUDE.md` §13, §24). Elle appartient à
`CRM-064`, qui a livré `0063` et corrigé `0015` sans corriger ses deux jumelles.

**Statut : CLOSE le 2026-08-29 — mise en œuvre par la décision 556**, dans la session planifiée
ouverte à 12:14:19 UTC.

**CE QUI A ÉTÉ FAIT, ET DANS QUEL ORDRE.** La lacune était d'abord dans la spécification : le §7.4
de `docs/SPEC-notifications.md` ne nommait que « la dernière autorité, `0035` », alors que
`app.card_comments_avant_maj()` est définie quatre fois. Le §7.4.1 ajouté énonce la règle générale —
*une migration ne référence jamais une colonne qu'une migration ultérieure supprime* — et il a été
écrit et committé AVANT la première ligne de code (`CLAUDE.md` §5). Les trois comparaisons ont
ensuite été retirées de `0021` (une porte) et de `0035` (deux portes), motif écrit sur place, le
reste de chaque corps repris mot pour mot.

**LE DÉFAUT A ÉTÉ REPRODUIT AVANT D'ÊTRE CORRIGÉ** (`CLAUDE.md` §18) : `scripts/verify-identites.sh`
rendait **23 contrôles, 2 en échec**, sur `42703: record "new" has no field "mentions"` au rejeu de
`0021` — exactement la mesure de la décision 553. Après correction, il rend **23 contrôles, aucune
anomalie**. `scripts/verify-commentaires.sh` passe de **2 en échec à 1**, la ligne de base ayant été
établie contre le commit d'avant le changement : l'anomalie restante y est présente des deux côtés
et fait l'objet d'INC-242.

**LA PREUVE DURABLE EST UN CONTRÔLE DE RÉPERTOIRE**, section 6 de `scripts/verify-migrations.sh` —
**28 contrôles, aucune anomalie**, contre 25 avant. Il recense les colonnes supprimées **sur le
répertoire** à chaque exécution, jamais en dur, et exige qu'aucune migration ne les référence en
`new.<col>` / `old.<col>` hors commentaire. Il est éprouvé dans les deux sens sur un répertoire
minimal muté : rouge sur la forme exacte du défaut, vert quand le mot n'est qu'en commentaire — sans
quoi le motif du retrait ne pourrait plus être écrit là où il doit l'être.

**CE QUE LA CORRECTION NE CHANGE PAS**, et c'est ce qui la rend sûre sur une base déjà migrée :
l'état final du schéma est identique, `0063` restant la dernière autorité. Aucune opération manuelle
de déploiement n'est due ; `docs/PROD_MIGRATIONS.md` le dit dans ces termes.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Aucune migration ne référence plus `new.mentions` ni `old.mentions` hors commentaire (`0021`, `0035`) ; le contrôle de répertoire de `scripts/verify-migrations.sh` (section 6) est en place.

### INC-243 — l'empreinte de `verify-authz.sh` compare `proacl` DANS SON ORDRE, et rougit sur une permutation

**CLOSE le 2026-08-29.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte ET close le 2026-08-29 par la session de la décision 556** — révisée par la décision 557.
Elle appartient à `CRM-064`, comme le contrôle qu'elle vise : c'est le contrôle ajouté la veille par
la décision 554, et l'intermittence que cette décision avait **nommée plutôt qu'expliquée**, faute
de l'avoir reproduite.

**ELLE EST REPRODUCTIBLE, ET CE N'EST PAS UNE INTERMITTENCE.** Mesuré trois fois de suite, sans
qu'aucun fichier ne bouge :

```
./resetMe.sh --yes  puis  scripts/verify-authz.sh   => 1 anomalie
scripts/verify-authz.sh  rejoué immédiatement       => 37 contrôles, aucune anomalie
scripts/verify-authz.sh  rejoué une fois de plus    => 37 contrôles, aucune anomalie
./resetMe.sh --yes  puis  scripts/verify-authz.sh   => 1 anomalie
```

**LA CAUSE, LUE DANS LE DIFF ET NON SUPPOSÉE.** L'unique ligne qui diverge ne diverge que par
l'ORDRE :

```
< |true|s|search_path=""|postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres
> |true|s|search_path=""|postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres
```

Mêmes droits, mêmes bénéficiaires, même donneur. `proacl` est un `aclitem[]` dont l'ordre est celui
des `GRANT` exécutés, et l'empreinte le concaténait tel quel — `array_to_string(p.proacl, ',')`. Le
premier rejeu du répertoire réémet les `GRANT` et permute l'ordre ; les rejeux suivants partent d'un
état déjà permuté, d'où le vert qui suit un rouge sur une base fraîche.

**LE CONTRÔLE ÉTAIT DONC COMPLAISANT À L'ENVERS** : il rendait un rouge qui ne dit rien du produit,
c'est-à-dire exactement ce que `docs/CloudWorker.md` §2.1 ter interdit de lire comme une preuve. Un
rouge qui ne signifie rien coûte aussi cher qu'un vert qui ne prouve rien : il apprend à ignorer le
harnais.

**LA RÉVISION, ET CE QU'ELLE NE PERD PAS** (mécanisme de la décision 51). Les `aclitem` sont TRIÉS
avant d'être concaténés. L'ensemble des droits reste comparé à l'identique : un droit ajouté, retiré,
ou accordé à un autre rôle fait toujours rougir le contrôle, et l'invariant qu'il porte — le rejeu du
répertoire complet rend l'empreinte initiale — n'est pas affaibli d'un pouce. Seule disparaît une
dépendance à un ordre d'insertion qui n'a aucune signification en SQL.

**Statut :** close, révisée dans la même session, motif écrit dans le fichier.

### INC-242 — `verify-commentaires.sh` exige 98 assertions d'une suite qui en rend 99, toutes vertes

**CLOSE le 2026-08-29** — `verify-commentaires` porté à 99 et sa restauration passée par le runner complet (79 contrôles, aucune anomalie) (`docs/BACKLOG.md`, INC-242 `[x]`).

**Ouverte le 2026-08-29 par la session qui a mis en œuvre INC-240** — décision 556. Comportement
**inchangé** : le contrôle appartient à `CRM-043`, il est consigné et mesuré, pas corrigé au passage
(`docs/CloudWorker.md` §3.1).

**Ce qui a été mesuré.** `scripts/verify-commentaires.sh`, rejoué **SEUL sur une base réinitialisée
par `./resetMe.sh`** — donc hors collatéral de série (INC-239) : **79 contrôles, 1 en échec**.

```
ECHEC suite pgTAP verte mais 99 assertions au lieu de 98
```

**LA SUITE EST VERTE.** `supabase/tests/0017_commentaires.test.sql` déclare `select plan(99);` et
rend 99 assertions, aucune en échec. Le harnais, lui, exige l'égalité stricte à **98**, révisée pour
la dernière fois le 2026-08-14 — son commentaire le dit : *« RÉVISÉ À 98 LE 2026-08-14, EN DEUX
FOIS ET D'UN SEUL GESTE : le lot G a porté la suite de 84 à 96 sans rejouer ce harnais, et INC-072 y
ajoute les deux assertions de l'audit du seed. »* Une unité ultérieure a porté la suite à 99 sans
rejouer le harnais : c'est le **troisième** épisode du même mécanisme sur ce compteur.

**LIGNE DE BASE ÉTABLIE** (`docs/CloudWorker.md` §2.4), et elle est sans ambiguïté : le harnais
rejoué sur le commit `dc09f87` — avant tout changement de la décision 556 — rend **2 en échec**, dont
celui-ci ; rejoué sur le changement, il rend **1 en échec**, celui-ci seul. L'anomalie est donc
**préexistante et étrangère** à la décision 556, qui n'a modifié aucun fichier de test.

**Issue retenue, NON mise en œuvre ici.** C'est la famille exacte d'INC-191 et d'INC-175 : un
garde-fou qui fige un compteur et devient rouge de son propre succès. La ligne du responsable dit
qu'*un compteur vert n'est pas une preuve s'il peut être complaisant* — l'égalité stricte est donc
la bonne forme, et le remède n'est pas de la relâcher en `-ge`, qui laisserait passer une suite
amputée. Le compteur est **révisé à 99**, avec dans le fichier le motif de la révision et l'unité qui
a ajouté l'assertion, comme la décision 51 l'exige. Le travail appartient à `CRM-043`, qui porte ce
harnais.

**Statut :** ouverte, comportement inchangé, issue retenue et écrite, mise en œuvre due — `CRM-043`.

**RÉSOLUE le 2026-09-24** (décisions 592 et 594). Compteur à 99. Et un second défaut du même harnais,
mesuré le même jour : sa restauration rejouait `0015`, `0021`, `0035` puis `0077`, mais pas `0063`,
dernière autorité sur `app.card_comments_avant_maj()` — la base restait avec le corps de `0035`, et la
suite `0061` rougissait ensuite. La restauration passe désormais par le runner complet, suivie de la
suite pgTAP globale : 79 contrôles, aucune anomalie.

### INC-241 — `verify-board.sh` exige UNE seule lecture des channels, là où son propre §5.4 en admet plusieurs

**CLOSE le 2026-08-29.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-29 par la session qui a rejoué la série entière** — décision 553. Comportement
**inchangé** : le contrôle appartient à `CRM-041`, il est consigné et mesuré, pas corrigé au passage.

**Ce qui a été mesuré**, `scripts/verify-board.sh` rejoué **SEUL sur une base réinitialisée** —
donc hors collatéral de série (INC-239) : **35 contrôles, 1 en échec**.

```
ECHEC les channels sont lus à plusieurs endroits : les lectures divergeront
```

Le contrôle, ligne 167, est littéral :

```
[ "$(grep -rl "from('channels')" webapp/src | wc -l)" -eq 1 ]
```

et le dépôt en compte **cinq** : `lib/channels.ts`, `lib/administration-arborescence.ts`
(`CRM-075`), `lib/corbeille.ts` (`CRM-077`), `lib/inbox.ts` (`CRM-057`) et
`lib/objectifs-ecriture.ts` (`CRM-083`).

**LE CONTRÔLE EST PLUS STRICT QUE LA RÈGLE QU'IL CITE, et c'est là le défaut.** Il invoque
`docs/SPEC-channels.md` §5.4, qui ne dit pas « une seule lecture dans toute la webapp ». Il dit :
*« toute route dont l'adresse porte un `slugTrack` alimente la barre d'onglets par le chargeur de ce
chapitre, et aucune ne réécrit sa propre lecture des channels. Les routes transverses — Inbox, Ma
journée, Réglages — n'en portent pas et gardent l'état vide »*. La règle porte donc sur **la lecture
qui alimente la barre d'onglets**, pas sur toute requête `channels` du produit — et elle prévoit
explicitement des routes transverses, dont l'inbox est une.

Quatre des cinq lectures relèvent de surfaces que la règle n'a jamais visées : administration de
l'arborescence, corbeille, inbox, écriture des objectifs. Aucune n'alimente une barre d'onglets.

**Ce n'est donc ni une régression du produit, ni un écart de la spécification : c'est un contrôle
qui a cessé d'exprimer la règle qu'il cite**, et qui rougit depuis que ces unités ont livré. Sa
formulation par comptage de fichiers ne pouvait pas survivre à la croissance du produit.

**Issue retenue, NON mise en œuvre ici.** Le contrôle doit éprouver la règle réelle — qu'aucune
route porteuse d'un `slugTrack` ne réécrive sa propre lecture des channels pour la barre d'onglets —
plutôt que compter les fichiers du dossier. Il en sortira plus fort : le comptage actuel serait
resté vert si `RouteTrack.tsx` avait réécrit sa lecture dans `lib/channels.ts` lui-même. La mise en
œuvre appartient à `CRM-041`, qui porte ce harnais, et suppose de trancher pour chacune des quatre
autres lectures — travail d'unité, pas paragraphe ajouté au passage (`CLAUDE.md` §1).

**MISE EN ŒUVRE ET CLOSE LE 2026-08-29 — décision 560.** Le défaut a été reproduit avant d'être
corrigé (`CLAUDE.md` §18), sur la pile réelle et seedée : `scripts/verify-board.sh --rapide` rendait
**35 contrôles, 1 en échec**, celui-ci seul.

**LE ROUTEUR DONNE LA MESURE QUI MANQUAIT, ET ELLE INNOCENTE LE PRODUIT.** Six routes portent
aujourd'hui le segment `:slugTrack` — `/tracks/:slugTrack`, `/tracks/:slugTrack/:slugChannel`,
`/tracks/:slugTrack/:slugChannel/liste`, `/tracks/:slugTrack/:slugChannel/cards/:idCard`,
`/tracks/:slugTrack/couts` et `/tracks/:slugTrack/couts/:idBudget` —, sur quatre composants.
**Les quatre passent par `useContenuTrack`** : la règle du §5.4 est TENUE, et le contrôle qui la
prétendait violée ne la mesurait pas.

**LES QUATRE AUTRES LECTURES SONT TRANCHÉES, ET NOMMÉES UNE PAR UNE.** Aucune n'entre dans le
périmètre du §5.4 : administration de l'arborescence (`CRM-075`), corbeille (`CRM-077`), inbox
(`CRM-057`) et écriture des objectifs (`CRM-083`) servent des surfaces transverses, sans barre
d'onglets, que le §5.4 prévoit nommément. Elles sont écrites au §5.4.1 de `docs/SPEC-channels.md`
comme **observation datée, jamais comme assertion** : un inventaire figé de cinq modules rougirait à
la sixième surface, ce qui est le mécanisme même d'INC-175, d'INC-191 et d'INC-242.

**LE CONTRÔLE EN SORT PLUS FORT, ET C'EST MESURÉ.** Le §5.4.1 ajoute l'exigence *d* — une seule
occurrence de `from('channels')` dans le chargeur partagé —, que le comptage de fichiers ne pouvait
pas rendre. Le recensement est **retourné sur une arborescence de routeur mutée**, jetable, dans ses
quatre sens : chargeur retiré (*b*), lecture propre ajoutée (*c*), seconde lecture glissée dans le
chargeur partagé (*d*), segment `:slugTrack` disparu (*a*). Chacune rend le recensement fautif, et
l'arborescence rendue intacte le rend conforme. Verdict après correction :
**43 contrôles, aucune anomalie**.

**Statut :** **close** — mise en œuvre par la décision 560 (`CRM-041`).

---

## Consigné le 2026-08-30 — une dérive interne à `docs/BACKLOG.md`, étrangère à `CRM-066`

### INC-245 — la table du chunk 5 donne `CRM-060` pour `[~]`, son propre titre de section la donne `[x]`

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Mesuré le 2026-08-30**, en ouvrant `CRM-066` : `docs/BACKLOG.md` porte deux états contradictoires
pour la **même** unité, dans le **même** fichier.

- la table « Chunk 5 — Extensions » : `| CRM-060 | Contacts et organisations, historique transverse | `[~]` |` ;
- le titre de sa section : `### CRM-060 — Contacts et organisations `[x]``.

**Ce n'est pas un détail de présentation.** Le §4.2 de `docs/CloudWorker.md` fait choisir l'unité
d'une session « dans l'ordre du plan » à partir de ces états. Une session qui lit la table conclut
qu'il reste du travail sur `CRM-060` ; une session qui lit les titres conclut l'inverse. La
divergence a été **traversée** par la présente session, qui a dû ouvrir la section pour trancher.

**C'est le troisième mode de défaillance de cette table**, après la collision de numéros que la
décision 335 a corrigée (`CRM-075` attribué deux fois) et la note qui en découle — « un numéro
d'unité s'attribue désormais en lisant **cette table**, jamais le dernier numéro cité dans le corps
du document ». Cette note fait précisément de la table une **autorité**, ce qui rend sa dérive plus
coûteuse qu'avant elle.

**Comportement laissé inchangé** (`CLAUDE.md` §18, `docs/CloudWorker.md` §3.1) : aucune des deux
valeurs n'est corrigée ici. Corriger une table de suivi au passage, depuis une session qui traite une
autre unité, est exactement ce que `CLAUDE.md` §1 interdit — et il faudrait d'abord établir **laquelle
des deux est vraie**, ce qui suppose de relire la Definition of Done de `CRM-060`, travail de son
unité.

**Issue proposée, non mise en œuvre.** Deux voies, et la seconde est préférable : *(a)* aligner la
table sur les titres, une fois pour toutes ; *(b)* faire de la table une **dérivée** — un contrôle de
`scripts/verify-harness.sh` qui lit les titres `### CRM-…` et échoue si un état de la table en
diffère. La voie *(b)* est celle que ce dépôt applique partout ailleurs : un inventaire recopié à la
main dérive, un inventaire mesuré ne dérive pas. C'est la leçon d'INC-175, d'INC-191 et d'INC-242,
et c'est aussi ce que la décision 560 a fait du recensement des routes.

**Statut :** ouverte — porteur `CRM-060` pour l'état réel, `CRM-008` pour la garde du harnais.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). `docs/BACKLOG.md` donne désormais `CRM-060` à `[x]` dans la table du chunk 5 comme dans le titre de sa section : les deux états ne se contredisent plus.


### INC-247 — `administration-workflows.ts` porte DEUX octets NUL, ce qui en fait un fichier BINAIRE pour git et pour `grep`

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-08-30 par `CRM-066` tranche 3 b, comportement inchangé** — constat **étranger à la
tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui est mesuré**, sur `webapp/src/lib/administration-workflows.ts` :

```
python3 : taille 96166 octets, NUL = 2, utf-8 valide
file    : « data »           (et non « Unicode text »)
grep    : « binary file matches »  — la ligne n'est jamais affichée

ligne 1184  /** La clé d'indexation d'un couple. Les identifiants sont des `uuid` : aucun ne contient `<NUL>`. */
ligne 1185  const cleCouple = (idChamp: string, idEtape: string): string => `${idChamp}<NUL>${idEtape}`
```

**L'INTENTION EST LÉGITIME, ET CE N'EST PAS LE MÊME DÉFAUT QUE CELUI DE LA TRANCHE 2 b.** Le
2026-08-30, deux octets NUL avaient été retirés de `analytique.ts` et de `analytique.spec.ts` où ils
tenaient la place d'une **espace** — une faute de frappe, sans intention. Ici l'octet est **voulu** :
c'est un séparateur de clé composite, choisi précisément parce qu'un `uuid` n'en contient jamais, et
le commentaire de la ligne 1184 l'écrit. La valeur d'exécution est correcte.

**CE QUI EST LE DÉFAUT EST LA FORME SOURCE, ET SON COÛT EST RÉEL.** Écrit comme un octet NUL
littéral plutôt que comme l'échappement `\0`, il rend le FICHIER binaire pour l'outillage :

- `git diff` rend « Binary files a/… and b/… differ » au lieu du diff — une revue de ce fichier est
  aveugle ;
- `grep` et `ripgrep` le SAUTENT : une recherche de symbole à travers le dépôt ne le trouve jamais,
  ce qui est exactement comment ces deux octets ont été rencontrés ici, en cherchant
  `workflow_nodes_catalog` ;
- le second NUL est dans un COMMENTAIRE, où il n'a même pas de rôle d'exécution.

**Le remède, qui n'est pas appliqué ici parce qu'il est étranger à cette tranche** : écrire
`` `${idChamp}\0${idEtape}` `` et `` `\0` `` dans le commentaire. La valeur produite à l'exécution
est **identique** — `\0` est l'échappement de U+0000 —, et le fichier redevient du texte. Un
garde-fou refusant tout octet NUL dans un fichier source suivi relèverait de `verify-scripts.sh` ou
d'un contrôle de traçabilité, et fermerait la classe entière plutôt que ce cas.

**Imputation** : `CRM-031` / `CRM-076`, qui portent ce module. Aucune ligne de `CRM-066` tranche 3 b
ne touche ce fichier.

**CLOSE le 2026-11-25 — INC-247, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`.** Les octets NUL sont écrits `\0` : trois, dans `administration-workflows.ts` (deux) et `sommeil-fil.ts` (un, que la fiche ne
nommait pas), la valeur d'exécution inchangée (les 2 917 tests de `webapp/src/lib` verts). **Le garde-fou demandé par la fiche existe** : `sources-sans-octet-nul.test.ts` refuse tout NUL dans les sources suivies — rouge avant (les deux fichiers nommés), vert après ; `docs/SPEC-test-harness.md` §3.12.

### INC-246 — la campagne d'interface INTERNE du harnais rend des échecs que la campagne directe ne rend pas, et la CIBLE se déplace

**CLOSE le 2026-11-28** — absorbée par INC-310 : même signature (scénarios différents à chaque campagne, aucun changement de code entre les rejeux) ; ses quatre scénarios nommés sont clos (INC-174, INC-227) ou relèvent de la même famille ; la cause de transport est établie par INC-311 (décision 1017), le résidu suit INC-310.

**Ouverte le 2026-08-30 par `CRM-066` tranche 3 a, comportement inchangé** — constat **étranger à la
tranche** de la session, consigné sans être corrigé au passage (`CLAUDE.md` §18,
`docs/CloudWorker.md` §3.1).

**Ce qui est mesuré, sur le MÊME arbre de travail, la pile debout et seedée**, quatre exécutions
successives :

```
npm run e2e:ui                                            => 736 passés, 1 ÉCHEC (coquille), 21,5 min
   → l'échec est RÉEL et imputable à la session : le garde-fou du parcours clavier, révisé.

scripts/verify-harness.sh --rapide, sa campagne §5        => 734 passés, 3 ÉCHECS, 25,6 min
   [ui] administration-workflows.spec.ts:1118 « les deux gestes se mènent au clavier seul »
   [ui] armement-sequence.spec.ts:224        « UN SECOND ARMEMENT … EST REFUSÉ »
   [ui] contacts-affaire.spec.ts:208         « la lectrice qui détache lit “sans effet” »

les trois fichiers rejoués ENSEMBLE, seuls                => 84 passés, 1 ÉCHEC
   → les TROIS scénarios ci-dessus sont VERTS ; un QUATRIÈME tombe, qu'aucune des deux campagnes
     n'avait dénoncé : administration-workflows.spec.ts:958 « le bloc des champs reste lisible »,
     palier md-900.

ce seul scénario rejoué seul (4 paliers)                  => 3 passés, 1 ÉCHEC, palier lg-1152
le même, rejoué immédiatement après                       => 4 passés, aucun échec
```

**Ce que cette mesure ajoute à INC-174, INC-235 et INC-239.** Les trois entrées existantes décrivent
un scénario NOMMÉ qui rougit en campagne et passe seul. Ici, **la cible se déplace** : quatre
scénarios différents dans quatre fichiers différents, et pour le dernier, **un palier différent à
chaque exécution**, sans qu'une seule ligne du dépôt ait changé entre les rejeux. Une intermittence
qui change de cible n'est pas la même chose qu'un scénario fragile : elle exclut l'hypothèse « ce
scénario-là est mal écrit » et désigne l'ÉTAT PARTAGÉ — la base, `webapp/dist`, le serveur de
prévisualisation — comme la cause.

**Ce qui n'est PAS la cause, et qui est écarté par la mesure.** Ce n'est pas la session : les quatre
fichiers concernés ne sont touchés par aucune ligne de `CRM-066` tranche 3 a, qui n'ajoute qu'un
écran, une entrée de navigation et un fichier de preuve neuf. Ce n'est pas non plus la concurrence de
deux séries — aucune autre commande ne tournait pendant ces exécutions, et le §2.1 ter de
`docs/CloudWorker.md` a été respecté à la lettre.

**Pourquoi cela COÛTE, et pourquoi la nommer plutôt que la subir.** Le harnais des harnais est ce qui
dit si les compteurs du dépôt sont justes. Quand son verdict porte « 31 contrôles, 1 anomalie » pour
une campagne dont l'échec n'est ni reproductible ni imputable, **il apprend à ses lecteurs à ignorer
son propre rouge** — exactement ce que le §3.1 de `docs/CloudWorker.md` interdit de faire d'une
preuve. Deux sessions consécutives ont déjà consigné ce même verdict sans pouvoir le trancher
(décisions 564 et 565).

**Issue retenue, non mise en œuvre.** Trois voies, et la troisième est préférable :

- *(a)* déclarer la campagne interne du §5 **non concluante** et retirer son verdict du bilan. Écarté :
  cela retirerait au harnais la seule preuve qu'il a de la non-régression d'interface ;
- *(b)* rejouer une fois le scénario tombé avant de conclure. Écarté : c'est le « re-run jusqu'au
  vert » que le §4.3 de `docs/CloudWorker.md` réserve à un cas précis, et l'appliquer par défaut
  masquerait un jour un défaut réel ;
- *(c)* **isoler l'état partagé entre les suites**, ce qui suppose d'abord de le NOMMER — la base
  seedée à froid entre les projets, ou le `vite preview` réutilisé. C'est le travail d'une session
  dédiée de `CRM-008`, lancée seule, dont le premier geste est de reproduire la mesure ci-dessus en
  faisant varier UNE condition à la fois.

**Mise en œuvre due : `CRM-008`.** Aucune ligne du produit n'est modifiée ici.

### INC-248 — le seed ancre les échéances de « Ma journée » sur le jour UTC, l'écran les range par jour LOCAL : deux preuves rougissent chaque nuit

**CLOSE le 2026-09-24** — décision 595 : le seed translate depuis le début du jour local ; `verify-ma-journee.sh` section 2 bis rouge sur l'ancien seed, vert après.

*Constatée le 2026-09-24 à 00:43 CEST (22:43 UTC le 23), pendant la campagne d'interface de `CRM-092`
T5. Étrangère à `CRM-092` : aucun fichier de « Ma journée », du seed ou de ses preuves n'est touché
par cette tranche.*

**Mesure.** `supabase/seed/apply-seed.sh`, section « 8 duodecies bis. Échéances », translate les
échéances de l'ancre `2026-08-21` vers `date_trunc('day', now())` — le jour **UTC** de la base,
mesuré `2026-09-23 00:00:00+00`. L'écran de `CRM-061` range « En retard », « Aujourd'hui » et « À venir »
selon le jour **local** du navigateur, `2026-09-24`. Seed rejoué, les deux scénarios
`e2e/ui/ma-journee.spec.ts:41` (« les trois sections du seed sont rendues » : **2** sections au lieu de
3) et `:107` (la bascule de portée) restent rouges ; les 745 autres scénarios de la campagne ne sont
pas concernés. Côté API, `e2e/api/ma-journee.spec.ts:345` (« les trois sections de l'administratrice
sont peuplées, quel que soit le jour ») rougit de même, à la même heure. Chaque nuit, entre minuit local et minuit UTC — deux heures en heure d'été française —,
la section « Aujourd'hui » du jeu de démonstration est vide.

**Ce que ce n'est pas.** Ni la session, ni la restauration, ni la connexion : les deux scénarios se
connectent, lisent l'écran et comptent ses sections ; c'est le compte qui diffère.

**Issue à arbitrer, non mise en œuvre** (`CLAUDE.md` §5, « ne pas la résoudre implicitement ») : ancrer
la translation sur le jour du fuseau que l'écran emploie, ou faire rendre à l'écran le jour que la base
emploie. Les deux touchent une règle de `docs/SPEC-cards.md` §17 et du seed, hors de la tâche en cours.
**Unité due : `CRM-061`.**

**ARBITRÉE le 2026-09-24 — décision 592 : le jour local fait foi.** Le seed et les preuves calent
les échéances sur le jour local, comme l'écran. Mise en œuvre : `CRM-061`.

**RÉSOLUE le 2026-09-24** (décision 595). Le seed translate depuis le début du jour local ; les
contrôles du §13.5 et `verify-ma-journee.sh` comptent en jours locaux ; la section 2 bis du harnais
reproduit le défaut sous un fuseau éloigné (ancien seed : 2 sections) et prouve la correction (3).

### INC-249 — l'admission sollicite bien la garde du dernier administrateur : une attente non administratrice dans un espace VIDE rend `service_indisponible`

**CLOSE le 2026-09-24** — décision 593 : migration `0078`, suite pgTAP `0072` (16 assertions), motif `attente_administrateur`, preuves d'API et d'interface.

*Mesurée le 2026-09-24 en portant `scripts/verify-migrations.sh` sur le SSO (`CRM-092` T4).*

**Ce que la spécification affirme.** `docs/SPEC-session-sso.md` §6.2 : « L'invariant du dernier
administrateur (`docs/SPEC-identite.md` §5) n'est jamais sollicité : la fonction n'insère que. »

**Ce qui est mesuré.** Un espace sans aucun membre, une seule attente `viewer`, puis la connexion de la
personne attendue : `public.ouvrir_session_sso` échoue sur `last_workspace_admin` — « La première
appartenance d'un workspace doit être administratrice » — levé par `app.workspace_members_garder_admin`.
L'échangeur, qui voit l'appel de la base échouer, rend `502 service_indisponible`. L'INSERTION suffit à
solliciter la garde, dès qu'elle serait la première de l'espace.

**Portée.** Un espace vide n'existe que par un geste d'exploitation : `amorcer-espace.sh` inscrit une
attente **administratrice**, et le seed une appartenance administratrice avant toute autre. Aucun
parcours du produit n'y mène aujourd'hui. Mais la conséquence est large quand il se produit : l'échec
porte sur TOUTE la connexion, y compris les attentes d'autres espaces de la même personne, et le message
dit « service indisponible » là où la cause est une configuration de l'espace.

**Comportement inchangé** (`CLAUDE.md` §5). Deux voies à arbitrer : refuser l'inscription d'une attente
non administratrice dans un espace sans administrateur (contrainte au moment de l'inscription), ou faire
ignorer par l'admission l'attente qui violerait la garde en la laissant en place. La preuve de
`verify-migrations.sh` inscrit désormais une attente administratrice. **Unités concernées : `CRM-092`
(spécification §6.2 à corriger) et `CRM-070` (l'écran d'inscription).**

**ARBITRÉE le 2026-09-24 — décision 593 : patienter à la connexion.** Les attentes qui feraient d'une
personne le premier membre non administrateur d'un espace sans administrateur restent en suspens, et
un motif `attente_administrateur` le lui dit. Mise en œuvre : migration `0078`, `CRM-092`.

**RÉSOLUE le 2026-09-24.** Migration `0078_admission_patiente.sql`, suite `0072` (16 assertions),
motif `attente_administrateur` dans l'échangeur et la webapp, preuves d'API et d'interface sur un
compte jetable. Mesures au journal, décision 593.

### INC-250 — `verify-droits-fins.sh` attend que le rejeu isolé de `0010` ne fasse dériver QUE `pol:tracks_lecture_membre` ; `0063` a depuis redéfini deux de ses fonctions

**CLOSE le 2026-09-24** — décision 592 : le §2 de `verify-droits-fins.sh` rejoue la chaîne `0010` → `0034` → `0063` ; mesuré vert à l'octet près.

*Mesurée le 2026-09-24 en rejouant `scripts/verify-droits-fins.sh` pour `CRM-092` T4 (1383 s, 38 contrôles,
2 en échec).*

**Ce que le harnais affirme.** Son §2 rejoue `0010_droits_fins.sql` SEULE et exige que l'empreinte ne
dérive que sur `pol:tracks_lecture_membre`, dont `0034_lecture_track_transitive.sql` est devenue la
dernière autorité (INC-213, révision `16e5393a` du 2026-08-25). Toute autre dérive est déclarée « fait
neuf ».

**Ce qui est mesuré.** Le rejeu isolé fait dériver « `fn:can_read_channel,fn:resolve_channel_access,
pol:tracks_lecture_membre` ». `0063_mentions_commentaires.sql` (`CRM-064`, 2026-08-26) redéfinit
`app.resolve_channel_access` et `app.can_read_channel` en les appuyant sur leurs variantes `_pour` : la
`0010` n'est donc plus la dernière autorité sur ces deux fonctions non plus, et les réappliquer seules les
ramène à leur corps d'origine. Le rejeu COMPLET du répertoire rend l'empreinte à l'octet près (contrôle
vert du même §2), et la restauration du §7 est constatée : le produit n'est pas en cause, seul le relevé
attendu est périmé. Aucune migration de `CRM-092` (`0074` à `0076`) ne touche ces fonctions ; la série du
2026-08-29 n'avait pas pu le voir, `verify-droits-fins` y ayant été interrompu au plafond de 900 s.

**Même famille qu'INC-142 et INC-213** — un harnais rejoue une migration que d'autres ont depuis
dépassée. Le second échec du même rapport, `verify-tracks.sh --rapide` en non-régression, était en
revanche imputable à `CRM-092` : `npm run typecheck` rougissait sur le témoin de types, que `0076` avait
laissé périmé ; il est corrigé dans T4.

**Comportement inchangé** (`CLAUDE.md` §5). La révision attendue est d'accepter les trois éléments
nommés — et de le justifier par `0063` dans le harnais —, ou de faire rejouer au §2 la chaîne
`0010` → `0034` → `0063`. Elle relève de la tenue des harnais, hors de la tranche en cours. **Unités
concernées : `CRM-008` (harnais des droits fins) et `CRM-064` (auteur de `0063`).**

**ARBITRÉE le 2026-09-24 — décision 592 : rejouer la chaîne `0010` → `0034` → `0063`.** Mise en
œuvre : `CRM-008`.

**RÉSOLUE le 2026-09-24.** Le §2 rejoue la chaîne et exige aucune dérive : mesuré vert, « à l'octet
près ». Le seul rouge du harnais est étranger et consigné en INC-252.

### INC-251 — trois écarts de jetons que le contrôle des classes ne voit pas : une classe dans une constante, une variable CSS inexistante, une case de 16 px

**CLOSE le 2026-09-24** — `text-text-1` → `text-text`, `accent-brand`, case de 24 px ; `classes-css.mjs` lit les constantes `CLASSES_*` et les variables CSS, deux dégradations de `verify-webapp.sh` le prouvent.

*Constatée le 2026-09-24 en corrigeant INC-231 (décision 594). Comportement **inchangé** : ces écarts
dépassent les cinq classes arbitrées, et deux d'entre eux changent l'apparence d'écrans livrés.*

**Ce qui est mesuré.**

1. **`text-text-1` dans une constante.** `webapp/src/app/ChampsContact.tsx` déclare
   `CLASSES_CHAMP = '… text-text-1'`, employée par les champs des formulaires de création et de
   modification d'un contact. `--color-text-1` n'est pas déclaré (§1 du design system) : la classe
   n'est pas engendrée, et les champs héritent leur encre. `scripts/lib/classes-css.mjs` ne le signale
   pas — il ne lit que les expressions `className`, jamais une constante —, et rend « aucune classe
   manquante » sur le build du 2026-09-24.
2. **`accent-[var(--color-primary)]`** sur la case des préférences de notification
   (`ReglagesNotifications.tsx`). La classe arbitraire est engendrée, mais la variable n'existe pas —
   le jeton est `--color-brand` : la case prend la couleur d'accent par défaut du navigateur. Aucun
   contrôle ne lit les variables citées par une valeur arbitraire.
3. **La même case mesure 16 px** (`size-4`), là où le §5.7 bis du design system fixe une case à
   **24 px** sur une ligne de `--size-target`.

**Issue proposée, non mise en œuvre** : remplacer `text-text-1` par `text-text` (l'encre du corps, §1),
`--color-primary` par `--color-brand`, porter la case à 24 px en réalignant ses mentions ; étendre
`classes-css.mjs` aux constantes de classes et aux variables des valeurs arbitraires. Les deux
premiers changent l'apparence de trois surfaces et demandent leurs captures (`CLAUDE.md` §16).
**Unités concernées : `CRM-060`, `CRM-064` (écrans), `CRM-007` (contrôle des classes).**

**ARBITRÉE le 2026-09-24 — décision 596 : tout corriger**, contrôle des classes compris.

**RÉSOLUE le 2026-09-24.** `text-text-1` → `text-text` ; `accent-[var(--color-primary)]` → `accent-brand`
et case de 24 px, mentions réalignées à 36 px ; `classes-css.mjs` lit les constantes `CLASSES_*` et exige
que toute variable citée par une valeur arbitraire soit déclarée dans le CSS produit — deux dégradations
de `verify-webapp.sh` le prouvent. Captures des deux écrans renouvelées et relues.

### INC-253 — la case « Afficher les affaires en sommeil » mesure 16 px, contre 24 px au §5.7 bis

**CLOSE le 2026-09-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-24 en corrigeant INC-251. Comportement **inchangé** : hors de l'arbitrage de la
décision 596, qui visait la case des préférences.* `webapp/src/components/ui/Sommeil.tsx`, ligne 156 :
`size-4 accent-brand`. Le §5.3 quinquies du design system renvoie au §5.7 bis, qui fixe toute case à
24 px sur une ligne de `--size-target`. La couleur, elle, est juste (`accent-brand`). **Unité concernée :
`CRM-081`.**

**ARBITRÉE le 2026-09-26 — décision 603 : corriger maintenant.** La case est portée à 24 px, comme le
§5.7 bis l'exige, avec sa preuve et sa capture, puis la webapp est redéployée seule.

**CORRIGÉE le 2026-09-26.** `size-6 shrink-0 accent-brand`. Rouge d'abord : le test unitaire
(`Sommeil.test.tsx`, classe `size-4`) et la mesure E2E (`filtre-sommeil.spec.ts` : **16 px** relevés),
verts ensuite (24 × 24, ligne de 40 px) ; capture `docs/captures/CRM-081/filtre-sommeil-case-24-1440.jpg`
relue. **En production le 2026-09-26**, révision `e81d01a4`.

### INC-252 — `verify-copie-workflow.sh` et `verify-move-card.sh` restaurent en rejouant `0035` à la main : la base reste avec l'ancienne `app.card_comments_avant_maj()`

**CLOSE le 2026-09-24** — décision 596 : `verify-move-card` 59 contrôles et `verify-copie-workflow` 30 contrôles, restaurés par le runner complet.

*Mesurée le 2026-09-24 en rejouant `scripts/verify-droits-fins.sh` pour INC-250 (2579 s, 46 contrôles,
1 en échec). Comportement **inchangé** : les deux harnais appartiennent à `CRM-032` et `CRM-041`.*

**Ce qui est mesuré.** Le §8 de `verify-droits-fins.sh` lance onze harnais en `--rapide`, dont
`verify-copie-workflow.sh`, puis `npm run test:sql` rougit : `0061_mentions_commentaires.test.sql`,
assertion 14 — `app.card_comments_avant_maj()` porte encore le texte `new.mentions`. Relu :
`verify-copie-workflow.sh` rejoue `0019` puis `0035` (décision 448, INC-154) à chaque rejeu et à sa
restauration, sans appeler le runner ; or `0063` est la dernière autorité sur cette fonction, et le corps
de `0035` porte le commentaire d'INC-240 qui cite `new.mentions`. `verify-move-card.sh` rejoue `0035` de
la même façon. Base rétablie par `docker compose run --rm migrations-runner` : suite globale **72
fichiers, 3196 assertions, aucune anomalie**.

**Même famille qu'INC-142, INC-213, INC-242 et INC-250**, et le §3.5 de `docs/SPEC-test-harness.md`
tranche déjà : une liste manuelle de « migrations suivantes » est interdite, la restauration appelle le
runner complet et se fait suivre de la suite globale — exactement la correction faite pour INC-242.
**Unités concernées : `CRM-032` (copie de workflow) et `CRM-041` (`move_card`).**

**ARBITRÉE le 2026-09-24 — décision 596 : corriger maintenant**, par le runner complet suivi de la
suite globale.

**Mesuré en corrigeant, et plus large que relevé.** L'ancienne version de `verify-move-card.sh`, lancée
en `--rapide`, se déclare verte (57 contrôles) et laisse **trois** suites rouges : `0061` (le schéma,
cause relevée ci-dessus), mais aussi `0051` — « 3 affaires figées au lieu de 4 » — et `0058`, refus
(g) : ce sont des **données**. `move_card` remet `entered_step_at` à l'instant du geste, et le harnais,
qui remet chaque card à son étape, ne remet pas son ancienneté. Runner rejoué, `0061` redevient vert ;
seed rejoué, les trois le sont (72 fichiers, 3196 assertions). La correction couvre donc les deux
alinéas du §3.5 : runner pour le schéma, seed pour les données, puis suite globale.

**RÉSOLUE le 2026-09-24.** `verify-move-card` : 59 contrôles, aucune anomalie. `verify-copie-workflow` :
la suite globale court après le ménage de ses copies d'essai — placée avant, `0012` choisissait une
copie d'un autre track (mesuré) — ; 30 contrôles, aucune anomalie ; suite globale 72 fichiers, 3196
assertions.

### INC-254 — après la création d'un track, la barre latérale dit encore « Aucun track » tant qu'on reste dans les réglages

**CLOSE le 2026-09-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-28 en regardant les captures de la preuve E2E de `CRM-094` (`CLAUDE.md` §16),
`docs/captures/CRM-094/editeur-vide-panneau-ouvert-1440.jpg` et `editeur-relu-apres-geste-1440.jpg`.
Comportement **inchangé** : étranger à `CRM-094`, qui ne touche ni l'arborescence ni la barre latérale.*

**Ce qui est observé.** Dans un espace neuf, l'administrateur crée son premier track sur
`/reglages/arborescence`, puis passe à l'éditeur de workflows : l'arbre montre le track, la barre
latérale écrit toujours « Aucun track », et la barre d'onglets « Aucun channel ». Un rechargement de la
page, ou l'ouverture d'un écran d'une autre nature (un track, une affaire), les remet à jour.

**Cause, MESURÉE par la même preuve.** Les routes de réglages rendent toutes `<AppShell>` au même
endroit de l'arbre : React **garde** la coquille d'une page à l'autre, et ses lectures — `useWorkspaces`,
`useTracks` — ne sont faites qu'à son montage. Aucune écriture de l'arborescence ne demande à la coquille
de relire ses tracks. C'est la même cause que le défaut de re-mesure du guide flottant, corrigé dans
`CRM-094` (décision 607) pour le seul guide.

**Unités concernées** : `CRM-007` (la coquille) et `CRM-075` (l'arborescence). **Ce que le responsable
doit trancher** : corriger maintenant — la coquille relit ses tracks sur un signal émis par les
écritures de l'arborescence, sur le modèle de `p2enjoy:workflow-de-depart` — ou en faire une unité
propre.

**ARBITRÉE le 2026-09-28 — décision 608 : corriger maintenant**, après la livraison de `CRM-094`, par la
voie proposée. Suivi : `docs/BACKLOG.md`, « Correctif arbitré le 2026-09-28 ».

**CORRIGÉE le 2026-09-28** (`docs/SPEC-webapp.md` §6.3 bis, écrit et committé avant le code). Toute
écriture de track aboutie de l'arborescence, et la restauration d'un track dans la corbeille, émettent
`p2enjoy:tracks-modifies` ; la coquille relit ses tracks **sans squelette** — `useTracks` gagne `relire`,
qui garde la liste affichée, là où `recharger` repasse par le chargement. Rouge d'abord, puis vert : les
preuves unitaires de la relecture, de la coquille, de l'arborescence et de la corbeille, chacune vue
échouer sans son code ; l'E2E `administration-arborescence.spec.ts` échoue sans l'abonnement de la
coquille (« barre latérale : track visible »), et passe avec.

### INC-255 — sur le canevas d'objectifs, ce qu'on écrit sur un bloc posé pendant la visite ne s'affiche pas

**CLOSE le 2026-09-29.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée par le responsable en production le 2026-09-28 (« la sélection ne persiste pas »), reproduite
en développement par `e2e/ui/premier-lancement.spec.ts`. Unité concernée : `CRM-083`.* Le lien EST
écrit — relu en base de production —, mais le sélecteur revient à « Aucun channel ». `CanevasObjectifs`
applique les lignes rendues par le serveur (`ecrits`) aux seuls blocs lus au chargement, jamais à ceux
posés pendant la visite (`ajoutes`) ; même défaut pour les flèches (`flechesEcrites`, `flechesTracees`).
**À corriger sans arbitrage** : c'est le contrat existant — « la fiche prend la ligne rendue »
(`docs/DESIGN_SYSTEM.md` §5.28, §5.29) — qui n'est pas tenu. Suivi : `docs/BACKLOG.md`, « Correctif du
2026-09-28 ».

**CORRIGÉE le 2026-09-29.** Les lignes rendues s'appliquent à tous les blocs et à toutes les flèches rendus,
posés ou tracés pendant la visite compris. Rouge d'abord : deux preuves unitaires (`Objectifs.test.tsx` — le
lien d'un bloc posé, le titre d'un bloc posé) et le parcours `e2e/ui/premier-lancement.spec.ts` ; la
direction corrigée d'une flèche tracée, vue rouge sous mutation de la seule correction des flèches.

### INC-256 — le guide et le board promettent de créer une affaire, et aucun écran ne le permet

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée par le responsable en production le 2026-09-28.* Aucun module de la webapp n'écrit dans `cards`.
Le manuel l'écrivait (« ce qui manque est l'écran de création »), mais le guide propose l'étape « Créer
une première affaire » (`docs/SPEC-onboarding.md` §3, §10.1), le design system promet une action « créez
la première » dans une colonne vide du board (§5.2), et le lien de l'étape mène à l'arborescence, d'où rien
ne mène à un board. **ARBITRÉE le 2026-09-28 — décision 609** : créer depuis le board du channel, le titre
seul, puis ouvrir la fiche. Suivi : unité `CRM-095`.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Livrée par `CRM-095` `[x]` (décision 609) : « Nouvelle affaire » au-dessus des colonnes du board.

### INC-257 — la preuve « aucune card archivée n'est vieillie par le seed » échoue dès que la base de développement a plus de 24 heures

**CLOSE le 2026-10-21** — arbitrage du 2026-09-29 mis en œuvre : B5 exige `entered_step_at = created_at` sur la card archivée ; mutation rouge puis verte.

*Relevée le 2026-09-29 par `scripts/verify-harness.sh`, pendant la vérification de `CRM-095` T1 ; sans
rapport avec cette unité. Unités concernées : `CRM-046` tranche 3 (le contrat), `CRM-041` (la preuve).*
`e2e/api/board.spec.ts`, scénario B5 « aucune card archivée n'est vieillie par le seed », mesure la ligne
*f* du contrat de `docs/SPEC-seed.md` §9.12.6 par `Math.floor((now − entered_step_at) / 1 jour) = 0` sur
la card archivée `…0c8`. Or le seed, **par construction**, ne touche pas l'ancienneté d'une card archivée :
la section 8 octies bis de `supabase/seed/apply-seed.sh` ne ramène à `now()` que les cards vivantes
(`archived_at is null and deleted_at is null`). `…0c8` garde donc l'`entered_step_at` de sa création —
mesuré en base : `2026-09-24 01:52:46`, égal à son `created_at`, soit la reconstruction de la base du
2026-09-24 — et la preuve rend **4** au lieu de 0, sur un seed réappliqué une heure plus tôt.

**Ce que la preuve confond** : « le seed l'a vieillie » — une date **posée dans le passé** par le seed,
ce que la ligne *f* interdit — et « le temps a passé depuis sa création », que le contrat n'interdit pas
et que le seed ne corrige volontairement pas sur une affaire archivée. La preuve n'est donc verte que
dans les 24 heures qui suivent un `./resetMe.sh`. Le comportement du seed n'est pas en cause ; la mesure
l'est.

**ARBITRÉE le 2026-09-29 — décision 610** : réinitialiser la base de développement (`./resetMe.sh`) ; la
mesure n'est pas corrigée à ce stade, et INC-257 **reste ouverte**. Conséquence connue : B5 rougira de
nouveau 24 heures après chaque reconstruction de la base. Suivi : `docs/BACKLOG.md`, « Arbitrage du
2026-09-29 ».

**RÉSOLUE le 2026-10-21** (backlog, « Arbitrage du 2026-09-29 » ; journal, entrée du 2026-10-21) : B5 exige désormais
`entered_step_at = created_at` sur la card archivée — vrai à toute heure, puisque le seed ne la touche jamais ; la
mesure en jours écoulés est retirée. Mutation : la card vieillie de dix jours en base de développement, B5 rougit ;
remise à sa date de création, B5 repasse.

### INC-258 — deux états vides disent encore « par l'API » alors que l'écran qui fait le geste est livré

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-29 en préparant `CRM-095` T2, à la lecture de `webapp/src/i18n/fr.ts`.* Sur le chemin
même du premier lancement, deux textes décrivent un produit disparu :

- `route.track.nochannel.body` — un track sans channel : « Les channels d'un track s'administrent par
  l'API : aucun écran de création n'est encore livré. » Faux depuis `CRM-075` : « Nouveau channel » vit
  dans l'administration de l'arborescence (`/reglages/arborescence`), et c'est précisément l'écran que
  rencontre un administrateur qui vient de créer son premier track ;
- `route.channel.nostep.body` — un workflow sans étape : « Les étapes d'un workflow s'administrent par
  l'API. » Faux depuis `CRM-076` : l'éditeur de workflows (`/reglages/workflows`) ajoute des étapes.

La règle du `docs/DESIGN_SYSTEM.md` §5.29 bis — un texte qui tait un recours présent dans le produit
enseigne un contournement qui n'existe plus — est enfreinte. *Hors du périmètre de `CRM-095`* : les deux
textes de même nature que cette unité rend faux — `route.channel.empty.body` et `liste.empty.body`,
« les affaires s'y créent par l'API » — sont révisés par sa tranche T2.

**ARBITRÉE le 2026-09-29 — décision 611** : corrigée **dans `CRM-095`**, même livraison que la création
d'affaire. Les deux textes nomment le vrai geste et portent un lien vers l'écran qui le fait —
l'arborescence, l'éditeur de workflows — ; le parcours `e2e/ui/premier-lancement.spec.ts` les vérifie à
l'écran. Spécification : `docs/SPEC-cards.md` §18.4 bis, `docs/DESIGN_SYSTEM.md` §5.51. Suivi :
`docs/BACKLOG.md`, `CRM-095` T2 bis.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Livrée par `CRM-095` T2 bis (décision 611) : `route.track.nochannel.body` et `route.channel.nostep.body` nomment « Nouveau channel » et l'éditeur de workflows ; `route.channel.empty.body` et `liste.empty.body` nomment « Nouvelle affaire » (`webapp/src/i18n/fr.ts`).

### INC-259 — deux autres textes décrivent un produit disparu : le carnet « que le produit ne livre pas », le motif « pas encore conservé »

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-29 en regardant les captures du parcours de premier lancement (`CRM-095`).* Même nature
qu'INC-258, sur deux chemins quotidiens :

- `cardContacts.attach.noContact` — la fiche d'une affaire dans un espace sans contact : « Le carnet se
  remplira depuis une surface que le produit ne livre pas encore. » Faux depuis `CRM-060` sous-tranche
  4e : le carnet crée des contacts (`docs/DESIGN_SYSTEM.md` §5.23). C'est l'écran que voit l'administrateur
  qui vient de créer sa première affaire (capture `docs/captures/CRM-095/premier-lancement-fiche-premiere-affaire-xl-1440.jpg`) ;
- `board.comment.notstored` — le motif exigé par un déplacement : « Il n'est pas encore conservé :
  l'historique des affaires arrive avec les commentaires. » Faux depuis la clôture d'INC-048 : **mesuré**
  le 2026-09-29, `move_card` écrit le motif dans `card_comments`.

**ARBITRÉE le 2026-09-29 — décision 612** : corrigée dans `CRM-095`. Spécification :
`docs/SPEC-cards.md` §18.4 bis, `docs/SPEC-workflow-engine.md` §7.8 (révisé), `docs/DESIGN_SYSTEM.md`
§5.21, §5.22, §5.51. Suivi : `docs/BACKLOG.md`, `CRM-095` T2 ter.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Livrée par `CRM-095` T2 ter (décision 612) : `cardContacts.attach.noContact` nomme « Nouveau contact » ; `board.comment.notstored` n'existe plus dans `webapp/src`.

### INC-260 — la palette de recherche de l'en-tête reste ouverte quand le clavier la quitte par `Tab`

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-29 en regardant la capture du parcours au clavier seul (`CRM-095`).* Traverser l'en-tête
au clavier donne le focus au champ de recherche, qui ouvre son panneau ; le `Tab` suivant quitte le champ,
et le panneau **reste ouvert**, par-dessus la barre d'onglets, jusqu'à `Échap` ou un clic hors de lui
(`docs/DESIGN_SYSTEM.md` §5.46 ne règle que ces deux fermetures). Pour qui navigue au clavier seul, chaque
traversée de l'en-tête laisse un panneau ouvert sur l'écran qu'il atteint. Hors du périmètre de `CRM-095`
(`CRM-065`).

**ARBITRÉE le 2026-09-29 — décision 612** : corrigée dans `CRM-095`. Spécification :
`docs/SPEC-recherche.md` §14.3, `docs/DESIGN_SYSTEM.md` §5.46. Suivi : `docs/BACKLOG.md`, `CRM-095` T2 ter.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Livrée par `CRM-095` T2 ter (décision 612) : `PaletteRecherche.tsx` ferme le panneau quand le focus le quitte (`onBlur`, `Tab`).

### INC-261 — « track non consenti » attend un état vide qu'une base neuve ne produit pas

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-29 par la campagne `verify-webapp.sh` de `CRM-095`, sur la base reconstruite par la
décision 610 ; sans rapport avec cette unité — **mesuré** : le scénario échoue aussi sur la révision
`HEAD`, les changements de `CRM-095` mis de côté.* `e2e/ui/formulaire.spec.ts`, « track non consenti : le
track de l'adresse est réellement demandé, et la barre reste vide », ouvre
`/tracks/ce-track-nexiste-pas/inter-entreprises/cards/…0c6` en LECTRICE et attend `etat-vide`. Or la
lectrice LIT `…0c6` — track `formation`, sans droit fin qui le lui ferme —, et la route d'une card ne
confronte pas les slugs de l'adresse à la card (INC-065) : la fiche est rendue, sans aucun état vide. Le
scénario passait sur la base précédente, reconstruite le 2026-09-24 puis modifiée par cinq jours de
campagnes : un état qu'une base neuve ne reproduit pas. Son attente d'`etat-vide` date de la version
anonyme du scénario, révisée par `CRM-092` T9 ; ce que le titre promet — le track demandé par son slug,
aucune lecture de channels, la barre vide — ne dépend pas de la fiche.

**ARBITRÉE le 2026-09-29 — décision 613 : corriger le test.** Le scénario attend la fiche rendue et la barre
d'onglets vide au lieu d'un état vide absent ; ses trois autres vérifications sont inchangées. INC-065 —
la route d'une card ne confronte pas les slugs de l'adresse — reste ouverte, ce correctif n'y touche pas.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Livrée (décision 613) : `e2e/ui/formulaire.spec.ts` attend la fiche rendue et la barre vide (`@verifies INC-261`).

### INC-262 — poser un bloc d'objectif : la fiche reste sur l'ancien bloc, le repère part d'un point fixe, le nouveau bloc peut passer derrière un autre

**CLOSE le 2026-09-30.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée par le responsable le 2026-09-30 (« à la création d'un bloc, le formulaire en bas modifie encore le
dernier bloc sélectionné ; le bloc apparaît vide, il faut le sélectionner pour l'éditer ; il saute à des
coordonnées fixes qui peuvent être derrière un autre bloc »), reproduite en développement le même jour sur
le tableau du seed. Unité concernée : `CRM-083`.* Quatre écarts, mesurés :

1. **la pose ne désigne pas le bloc posé** : `poserA` ajoute le bloc sans ouvrir sa fiche — une fiche ouverte
   reste sur le bloc précédent (mesuré : « Doubler le pipeline commercial » après la pose), et le bloc neuf,
   titré « Nouvel objectif », n'est éditable qu'après l'avoir sélectionné ;
2. **le repère de pose part d'un point FIXE**, `(24, 24)`, et prend le focus : il recouvre le premier bloc du
   seed, et le canevas défile jusqu'à lui ; `Entrée` y pose le bloc ;
3. **l'empilement suit l'ordre de lecture** (`ordreTabulation` : `pos_y`, puis `pos_x`) : un bloc posé en
   `(24, 24)` est peint AVANT le bloc en `(40, 40)`, donc DERRIÈRE lui ;
4. **pendant la pose, un clic sur un bloc existant fait deux choses** : il ouvre la fiche de ce bloc
   (relâchement sans déplacement) ET pose un bloc neuf au point du clic (le `click` remonte à la surface).

Le point 2 touche une règle écrite — `docs/SPEC-goals.md` §3 : « position issue du geste, jamais d'un
placement automatique » ; `docs/DESIGN_SYSTEM.md` §5.29.

**ARBITRÉE le 2026-09-30 — décision 614 : les quatre corrections**, livrées ensemble. Spécification :
`docs/SPEC-goals.md` §3 et §5.5 ter, `docs/DESIGN_SYSTEM.md` §5.29. Suivi : `docs/BACKLOG.md`, « Correctif
arbitré le 2026-09-30 ».

**CORRIGÉE le 2026-09-30.** Les quatre corrections sont livrées ensemble. Chacune a été vue rouge en la
retirant seule : six preuves unitaires (`Objectifs.test.tsx` — fiche non désignée, titre non sélectionné,
aucun premier plan, deux effets par clic, repère au point fixe, repère immobile sous la souris) et les
scénarios `e2e/ui/objectifs.spec.ts` « poser un bloc sans chercher où il est » — sans `z-index`, le
chevauchement ; au point fixe, la souris et le clavier.

### INC-263 — « la card servie » attend un fil vide qu'une base neuve ne produit pas

**CLOSE le 2026-09-30.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-09-30 pendant la campagne d'INC-262, comportement inchangé.* Sur la base reconstruite
(`./resetMe.sh`, décision 610), `e2e/ui/commentaires.spec.ts` « la card servie, la requête du fil part vers la
VRAIE API, filtrée et ordonnée » rougit sur sa dernière attente : `etat-vide` absent du fil. **Mesuré** : il
rougit aussi sur `HEAD`, les fichiers d'INC-262 remis à leur version committée.

**Ce qui est mesuré.** La réponse de `card_comments` est bien `200 []`, et l'ordre et le filtre attendus sont
tenus. Mais la lectrice lit l'affaire `…0c6` (track `formation`, sans droit fin qui la lui ferme — déjà
constaté par INC-261), et le fil rend ses événements, que le scénario ne substitue pas : « Affaire créée »
et deux « Champ renseigné », écrits par le seed ; les événements sont immuables. Le fil n'est donc pas vide,
et l'état vide n'est pas rendu. Le commentaire du scénario prête le `[]` à un refus de la RLS ; sur une base
neuve, c'est seulement l'absence de commentaire.

**Pourquoi il passait.** Il était vert le matin même, sur la base reconstruite le 2026-09-29 puis vieillie
par un jour de campagnes. Les événements ne pouvant être effacés, la lectrice ne lisait sans doute plus
le channel de `…0c6` sur cette base ; ce n'est **pas mesuré**, cette base n'existant plus.

**Même campagne, rouges non reproduits** : `connexion.spec.ts` « l'exploitante du realm… » (l'opacité des
gestes de modération après survol, 5 sur 5 verts ensuite), `commentaires-gestes.spec.ts` « Camille corrige
son commentaire… » et `mentions-composeur.spec.ts` « le sélecteur n'exige rien… » (un `502` de la pile),
tous deux verts rejoués seuls. Les trois rouges d'âge du seed (`affaires-figees`, `anciennete-board`,
`ma-journee`) ont disparu avec la reconstruction, comme la décision 610 le prévoit.

**ARBITRÉE le 2026-09-30 — décision 615 : corriger le test.** Le scénario prouve ce que son commentaire
promet — zéro commentaire est une réponse, jamais une erreur : il garde la requête observée, son filtre, son
ordre, le `200` et le `[]`, et vérifie que le fil est rendu sans état d'erreur, sans exiger un fil vide que
les événements de l'affaire ne permettent pas. Son commentaire cesse d'attribuer le `[]` à un refus de la
RLS. Suivi : `docs/BACKLOG.md`, « Correctif arbitré le 2026-09-30 — INC-263 ».

**CORRIGÉE le 2026-09-30.** Le scénario attend le fil rendu — sa liste, ou son état vide —, puis aucun état
d'erreur et aucun commentaire ; sa requête, son filtre, son ordre, le `200` et le `[]` sont inchangés.
Rouge sur `HEAD` avant correction ; vert après ; rouge de nouveau quand le fil rend son état d'erreur pour
une affaire sans commentaire (mutation de `PanneauTimeline.tsx`, restaurée).

### INC-264 — aucun registre des migrations : la production rejoue les 81 fichiers à chaque fenêtre, contre les prémisses de la décision 20

**CLOSE le 2026-10-01.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée par le responsable le 2026-09-30 (« ne pas tenir de registre des migrations me paraît plutôt
stupide »), comportement inchangé.* Le `migrations-runner` (`supabase/docker/migrations-runner/
apply-migrations.sh`) ne tient aucune table de suivi : il rejoue l'intégralité de
`supabase/migrations/*.sql` à chaque passage. Ce choix est la décision 20 (`docs/JOURNAL.md`), reprise par
`docs/DAT.md` (« Toute migration du dépôt est idempotente »).

**Les deux prémisses de la décision 20 sont tombées** :

1. « la production n'utilise pas ce chemin » — faux depuis `CRM-087` : `./runProd.sh --spark --migrate`
   rejoue **tout** le répertoire sur la base de production peuplée (`docs/PROD_MIGRATIONS.md` §3, « elle
   n'applique donc pas un delta : elle rejoue tout ») ; la fenêtre du 2026-09-29 a rejoué 81 fichiers pour en
   appliquer un ;
2. « la première migration qui devra transformer des lignes existantes remettra ce choix en question » —
   c'est arrivé : des migrations réduisent des contraintes ou suppriment des colonnes (`0054`, `0063`).

**Ce que le rejeu intégral a déjà coûté**, consigné : INC-035, INC-055, INC-195, INC-198, INC-199, INC-210,
INC-239, INC-240 — chacune une migration qui, rejouée hors de son contexte d'origine, laissait une base dans
un état que le dépôt ne décrit pas, ou arrêtait le passage. Le rejeu ne détecte pas non plus une migration
modifiée après son application, ni ne dit quelle migration une base porte : la présence de la 81 en
production a dû être prouvée le 2026-09-30 par la lecture d'un objet qu'elle crée.

**ARBITRÉE le 2026-09-30 — décision 616 : un registre avec empreinte**, unité `CRM-096`. Spécification :
`docs/DAT.md` §3.2 bis, `docs/SCHEMA.md` §8 (`app.migrations_appliquees`). Suivi : `docs/BACKLOG.md`,
`CRM-096`, tranches T1 à T4.

**CORRIGÉE le 2026-10-01** (`CRM-096`, T1 à T4). Le runner tient le registre `app.migrations_appliquees` et
n'applique plus que les fichiers qui n'y sont pas ; il refuse un fichier inscrit modifié ou absent et un
fichier inséré dans le passé. La production a été adoptée par une fenêtre avec instantané : 82 fichiers
inscrits, empreintes conformes au dépôt livré. Conséquence trouvée en chemin et traitée : seize harnais qui
restauraient la base par le runner vident d'abord le registre de développement (`scripts/lib/registre.sh`).

### INC-265 — `verify-scripts.sh` compare le gabarit et Compose par `comm` sur des listes que `comm` dit mal triées

**CLOSE le 2026-10-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **CORRIGÉE le 2026-10-03 (décision 619).** Tri et comparaison sous `LC_ALL=C` ; un avertissement de `comm` est
> désormais une anomalie du harnais. Cause MESURÉE : sous `en_US.UTF-8`, `sort -c` accepte la liste que `comm`
> refuse — les deux outils ne départagent pas pareil `APP_DOMAIN` et `APPLY_MIGRATIONS`.

*Relevée le 2026-10-02 pendant la spécification de `CRM-097`, comportement inchangé.* La section 1 de
`scripts/verify-scripts.sh` trie les variables par `sort -u`, puis les compare par `comm -23` et `comm -13`.
Sous la locale du poste (`en_US.UTF-8`), `comm` écrit « file 1 is not in sorted order », « file 2 is not in
sorted order » et « input is not in sorted order ». **Mesuré** : les mêmes avertissements avec le gabarit de
`HEAD`, avant toute modification de `CRM-097` — le défaut est antérieur. Le harnais rend pourtant ses
verdicts : 114 vérifications, aucune anomalie. Mais `comm` sur une entrée qu'il juge mal triée peut manquer
une différence ; le contrôle « variable orpheline » ou « variable non documentée » pourrait alors se taire à
tort. Correction probable : `LC_ALL=C` sur le tri et la comparaison. **Non corrigé** : étranger à `CRM-097` ;
soumis au responsable.

### INC-266 — le renommage du dossier IMAP d'un track est refusé par intermittence, et S3 en reste rouge jusqu'à la recréation de `mail-sync`

**CLOSE le 2026-10-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **CORRIGÉE le 2026-10-03 (décision 619).** Cause : la veille et la route `/poll` de `mail-sync` relevaient le même
> compte en même temps ; la seconde renommait un dossier déjà renommé. Un verrou par compte les sérialise
> (`docs/SPEC-mail-subsystem.md` §12.4). S3 mesure le silence depuis le début de la campagne, et les secrets sur le
> journal entier.

*Relevée le 2026-10-02 pendant les campagnes de `CRM-097` T1, comportement inchangé.* Deux constats liés :

1. **Le renommage refusé est intermittent.** Pendant une campagne `e2e:mail`, `mail-sync` a écrit une fois
   `folder_rename_refused`, précédé d'un avertissement de décodage de `[NONEXISTENT] Mailbox 'CRM/Conseil & IA
   (renommé …)' not found` : le dossier visé par le renommage n'existait pas, ou plus. **Mesuré** : un
   avertissement au deuxième passage, aucun au troisième ni au quatrième. Le 2026-10-01, la même zone avait déjà
   rougi une fois sous une autre forme — « renommer un TRACK », compteur `renamed` à 0 —, non reproduite.
2. **S3 lit tout le journal du conteneur.** « La console opérationnelle reste silencieuse »
   (`e2e/mail/mail-sync.spec.ts`) lit `docker logs` sans borne : un seul avertissement d'un passage antérieur
   le rend rouge dans tous les passages suivants, même après un `docker restart`, qui garde le journal. Seule
   la recréation du conteneur le rend vert (42 sur 42, aucun avertissement, mesuré).

**Étranger à `CRM-097`** : ni `mail-sync`, ni Stalwart, ni les tracks ne sont touchés par l'unité. **Non
corrigé** ; soumis au responsable. Pistes à arbitrer : borner la lecture de S3 au passage en cours ; trouver la
cause du renommage d'un dossier absent (ordre entre création et renommage).

### INC-267 — le « message le plus récent » d'un fil du seed dépend d'une course de remise

**CLOSE le 2026-10-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **CORRIGÉE le 2026-10-03 (décision 619).** Le seed envoie l'original seul, attend qu'il soit relevé en base, puis
> sa réponse ; l'ordre est vérifié à chaque passage (`docs/SPEC-seed.md` §2.19).

*Relevée le 2026-10-02 pendant les campagnes de `CRM-097` T1, comportement inchangé.* Deux scénarios de
`e2e/ui/groupement-fils.spec.ts` (`CRM-081` tranche 2 f) attendent que le fil « Demande de devis — refonte »
s'ouvre sur sa RÉPONSE, « Re: Demande de devis — refonte ». **Mesuré** sur la base reseedée ce jour : la réponse
porte `received_at = 11:22:20.446`, l'original `11:22:20.535` — la réponse a été reçue **90 ms AVANT**
l'original, et le fil s'ouvre donc sur l'original. Le seed (`supabase/seed/apply-seed.sh`, envoi des messages
de démonstration) envoie bien l'original puis la réponse dans la même session SMTP, mais `received_at` est la
date d'ingestion, et Stalwart ne garantit pas l'ordre de remise de deux messages envoyés à quelques
millisecondes. Les campagnes précédentes passaient par un ordre de remise favorable.

**Étranger à `CRM-097`** : ni le seed du courrier ni l'Inbox ne sont touchés par l'unité. **Non corrigé** ;
soumis au responsable. Le seed doit rendre l'ordre déterministe — par exemple en attendant l'ingestion de
l'original avant d'envoyer sa réponse —, faute de quoi le contrat « des données reproductibles »
(`CLAUDE.md` §8) n'est pas tenu.

### INC-268 — un espace de travail qui porte un workflow ne peut pas être supprimé

**CLOSE le 2026-10-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **CORRIGÉE le 2026-10-03 (décision 619), et c'était INC-039 retrouvée** — constatée en août, contournée (retirer les
> étapes d'abord), jamais corrigée. Migration `0085` : huit clés `NO ACTION DEFERRABLE INITIALLY IMMEDIATE`, et un
> déclencheur `BEFORE DELETE` sur `workspaces` qui ajourne leur contrôle à la validation. `NO ACTION` seul ne suffisait
> pas — mesuré. Une suppression directe reste refusée en `23503`.

*Relevée le 2026-10-02 pendant `CRM-097` T2.a, comportement inchangé.* En écrivant une preuve de suppression en
cascade, la suppression d'un espace qui porte un workflow est refusée : `23503`, « update or delete on table
`workflow_nodes_catalog` violates foreign key constraint `workflow_steps_node_id_workspace_id_fkey` ». La
cascade de `workspaces` atteint le catalogue de nœuds alors que les étapes qui le visent, protégées par
`ON DELETE RESTRICT`, n'ont pas encore été retirées. **Mesuré** sur l'espace du seed, dans une transaction
annulée : même refus, sans aucune suggestion de l'assistant. Le défaut est donc antérieur à `CRM-097`.

**Étranger à `CRM-097`** ; aucun écran ne supprime un espace aujourd'hui, mais une purge d'espace (RGPD,
fermeture d'un client) échouerait. **Non corrigé** ; soumis au responsable. Pistes : `ON DELETE CASCADE` sur la
clé des étapes vers le catalogue quand c'est l'espace qui disparaît (une clé composite qui inclut
`workspace_id` ne le permet pas sans revoir sa forme), ou une purge d'espace explicite qui retire les
workflows avant le catalogue.

### INC-269 — le parcours clavier de « Ma journée » focalise une ligne avant que la nouvelle portée soit lue

> **CLOSE le 2026-10-03.** La condition posée ci-dessous est remplie : la campagne d'interface complète de `CRM-097`
> T3.d est verte, 801 scénarios sur 801, « Ma journée » comprise. La cause d'origine n'a jamais été reproduite ; la
> preuve, rendue indépendante de ses deux appuis fragiles, n'a plus rougi.

> **Arbitrage du responsable, 2026-10-03 (décision 619) : corriger maintenant, dans son propre commit.**
> **2026-10-03 — consolidée, EN OBSERVATION.** L'hypothèse ci-dessous est réfutée par la mesure : la lecture de la
> nouvelle portée retardée de 1,5 s, le processeur ralenti six fois, le fichier rejoué cinq fois — tout vert ; `focus()`
> attend la liste nouvelle, et la session prolongée ne relit pas l'écran (même objet d'état). La cause d'origine n'est
> pas reproduite, et cette entrée ne la prétend pas trouvée. La preuve est rendue indépendante des deux appuis
> fragiles — elle attend l'annonce de la portée nouvelle, puis atteint l'affaire par `Tab` — et l'entrée sera close
> après une campagne d'interface complète verte.

*Relevée le 2026-10-03 pendant la campagne d'interface de `CRM-097` T2, comportement inchangé.* Le scénario « le parcours
CLAVIER atteint l'entrée, l'écran, la bascule et une affaire » (`e2e/ui/ma-journee.spec.ts`) a rougi une fois : le
lien de l'affaire en retard était trouvé, focalisé, puis « inactive ». **Mesuré** : vert trois fois sur trois rejoué
seul. Hypothèse : après « Tout l'espace », le test focalise la ligne de l'ancienne lecture ; la lecture de la nouvelle
portée remplace les lignes (règle d'INC-189 : des données d'une autre portée se rendent comme un chargement), et le
focus part avec l'élément démonté.

**Étranger à `CRM-097`** : « Ma journée » n'est pas touchée par l'unité. **Non corrigé** ; soumis au responsable. Piste :
attendre, avant de focaliser, que la région vivante annonce la portée nouvelle — la donnée qui dit que la lecture est
arrivée.

### INC-270 — restaurer une version refuse de remapper des affaires vers une étape qu'elle rétablit

**CLOSE le 2026-10-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **CORRIGÉE le 2026-10-03, dans `CRM-097` T3 (décision 620), avant la livraison de la migration `0086`.** Le cœur de
> la restauration pose désormais les étapes rétablies AVANT de déplacer les affaires ; l'unicité d'un nœud par
> workflow (`workflow_steps_workflow_id_node_id_key`) devient ajournable, ajournée par le seul cœur et revérifiée
> dès les étapes retirées supprimées. Prouvé par `supabase/tests/0081_restauration_etape_retablie.test.sql`.

*Relevée le 2026-10-03 pendant `CRM-097` T3.b.* La preuve d'API de T3 accepte une suggestion qui retire l'étape
« négociation » — son affaire part vers l'étape ajoutée —, puis restaure le point de retour en renvoyant l'affaire vers
la négociation, que la restauration RÉTABLIT : refus `409`, `23503`, « Key (current_step_id, workflow_id)=(…) is not
present in table "workflow_steps" ». **Mesuré.** Le §7 ter.12.2 du moteur autorise pourtant ce choix (« Elle est
**nommée** dans le plan, pour qu'un humain puisse la choisir »), et l'écran de restauration le propose : l'écriture 2
(déplacer les affaires) précède l'écriture 5 (créer les étapes rétablies), si bien qu'une affaire ne peut viser
qu'une étape déjà vivante. Le défaut est celui de `CRM-078`, en production depuis la migration `0042` ; aucune preuve
ne remappait vers une étape rétablie.

**Dans le périmètre de `CRM-097`** : T3 promet que le point de retour d'une acceptation se restaure en un geste
(`docs/SPEC-ia.md` §13.4, `docs/DESIGN_SYSTEM.md` §5.53) — et son cas premier, une étape retirée qui portait des
affaires, est exactement celui qui échoue. L'ordre de `0042` avait une raison, mesurée : une étape rétablie peut
réclamer le NŒUD d'une étape retirée, et l'unicité `(workflow_id, node_id)` interdisait leur coexistence. Le correctif
garde cette garantie — revérifiée au milieu du cœur, avant toute autre écriture — au lieu de l'abandonner.

### INC-271 — la veille de `mail-sync` court contre le bloc final de « renommer un TRACK », et S3 entend son avertissement

**CLOSE le 2026-10-12** — décision 624 : les scénarios mail ne partagent plus d'état avec la veille de `mail-sync` (`docs/BACKLOG.md`, INC-271 `[x]`).

> **ARBITRÉE le 2026-10-12 par le responsable (décision 624)** : « les tests ne doivent pas entrer en collision mais être
> idempotents tout en vérifiant l'exactitude de la fonctionnalité testée. » Aucune issue rétrogradant un avertissement
> ni suspendant la veille n'est retenue : chaque scénario mail qui partage un état avec la veille est rendu
> indépendant d'elle, et prouve son contrat sur l'état final, quel que soit celui — la veille ou lui — qui a fait le
> travail. Correction en cours, `docs/BACKLOG.md` « Correctif arbitré le 2026-10-12 — INC-271 ».
> **Complément arbitré le même jour (décision 624, suite)** : la preuve du premier contact du backfill (§20.6 bis.4),
> qui observe une transition et non un état final, s'exécute sur un exemplaire jetable du service, veille désactivée,
> le service partagé arrêté puis redémarré dans le `finally`.
>
> **RÉSOLUE le 2026-10-12** (`docs/JOURNAL.md` décision 624, mise en œuvre). Neuf fichiers de `e2e/mail/` rendus
> indépendants de la veille — contrats jugés sur l'état, comptes et boîtes rendus dans l'état trouvé par un ménage
> commun avec barrière (`e2e/mail/menage.ts`), backfill sur un exemplaire jetable, S3 mesurée sur son propre passage.
> Preuve : la collision provoquée par une veille à 5 s rougit les anciennes spécifications (« 1 failed ») ; les
> nouvelles passent toutes les campagnes consécutives (42/42), sous veille à 5 s comme à l'intervalle nominal, et
> chacune rend l'état de référence (aucun dossier né, aucune correspondance, quatre messages, trois comptes). Une série
> a été interrompue par la limite d'envoi de Stalwart — INC-272, sans rapport avec la collision.
>
> *Ouverte le 2026-10-11, relevée pendant la campagne de `CRM-098` T4 ; étrangère à `CRM-098`.*

*Mesuré le 2026-10-11, deux campagnes `e2e:mail` enchaînées* : « 1 failed, 41 passed » toutes deux, sur
`e2e/mail/mail-sync.spec.ts` §224 (S3 — « chaque ligne est un JSON borné, sans secret ni avertissement »), qui lit deux
lignes `WARNING` émises pendant la campagne : `folder_rename_refused`, précédée de « [NONEXISTENT] Mailbox 'CRM/Studio
web (renommé …)' not found ». **Le mécanisme, relu dans le journal** : `e2e/mail/dossiers.spec.ts` §276 renomme un
track, puis, dans son `finally`, le renomme EN RETOUR, supprime l'arborescence IMAP `CRM` et seulement ensuite les
correspondances `mail_folder_map`. La boucle de veille (`mail-sync/src/mail_sync/veille.py`, `MAIL_SYNC_POLL_INTERVAL`,
60 s en développement) qui tombe entre ces gestes voit un track renommé dont la correspondance pointe un dossier déjà
supprimé, tente le `RENAME`, et journalise le refus en `WARNING` (`veille_tour_termine` suit). Deux campagnes de même
durée lancées l'une après l'autre tombent au même instant du cycle — d'où un échec qui paraît reproductible. Même famille
qu'INC-205 : un scénario mail qui partage un état serveur avec la veille de fond.

**Issues possibles, à arbitrer** : (1) le `finally` supprime les correspondances AVANT de renommer le track en retour,
ce qui ôte à la veille toute raison de renommer ; (2) suspendre la veille pendant la campagne (`MAIL_SYNC_POLL_INTERVAL=0`
pour le projet `mail`) — mais `backfill.spec.ts` et `infrastructure.spec.ts` comptent sur elle ; (3) rétrograder
`folder_rename_refused` d'un dossier ABSENT en `INFO` — rejeté d'avance : un refus de renommage en production mérite
d'être vu. L'issue (1) est la plus étroite.

*Troisième campagne, le même jour* : « 1 failed, 41 passed », S3 encore, sur un AUTRE avertissement —
`veille_compte_echoue`, émis par la veille qui relevait le compte système pendant qu'un scénario de
`e2e/mail/comptes-entrants*` le soumettait à son essai de connexion. La famille est donc plus large que le seul
renommage : **tout scénario qui touche un compte ou un dossier pendant un tour de veille** peut faire parler la veille,
et S3, qui exige le silence de toute la campagne, en paie le prix. L'issue (2) — une veille suspendue pour le projet
`mail`, ses deux scénarios qui la requièrent la relançant explicitement — est alors la seule qui ferme la famille entière.

### INC-272 — la limite d'envoi par expéditeur de Stalwart borne le nombre de campagnes `e2e:mail` par heure

**CLOSE le 2026-10-12** — décision 625 : limite d'envoi par expéditeur de Stalwart relevée pour le seul développement (`docs/BACKLOG.md`, INC-272 `[x]`).

> **ARBITRÉE le 2026-10-12 par le responsable (décision 625)** : issue (1), « Relever la limite en dev » — la limite
> d'envoi par expéditeur est relevée dans la configuration de Stalwart du SEUL développement, écart volontaire
> documenté ; staging et production ne sont pas concernés. Correctif séparé, après la clôture d'INC-271,
> `docs/BACKLOG.md` « Correctif arbitré le 2026-10-12 — INC-272 ».
>
> **MISE EN ŒUVRE le 2026-10-12** (`docs/JOURNAL.md` décision 625, mise en œuvre) : `stalwart/provision.sh` écrit et
> relit `queue.limiter.inbound.sender.rate = "1000/1h"` ; M2 bis (`e2e/mail/infrastructure.spec.ts`) prouve que
> l'ancienne limite plus un passe, et rougit quand la limite du serveur est remise à `25/1h`.
> **RÉSOLUE le 2026-10-12**, avec INC-273 : deux campagnes `e2e:mail` consécutives, 44/44, sans aucun
> `smtp.rate-limit-exceeded` dans le journal de Stalwart.
>
> *Ouverte le 2026-10-12, relevée pendant la preuve d'INC-271.*

*Mesuré le 2026-10-12* : après une dizaine de campagnes `e2e:mail` en trois heures, la onzième rend « 3 failed », puis
« 4 », puis « 7 » ; chaque échec est un refus de soumission SMTP — `452 4.4.5 Rate limit exceeded, try again later.` —
que le journal de Stalwart nomme `smtp.rate-limit-exceeded`, `id = "sender"`, `limit = [25, 3600000ms]` : vingt-cinq
envois par expéditeur et par heure, la valeur par défaut du serveur, que `stalwart/config.toml` ne règle pas. Une
campagne soumet environ sept messages au nom d'`admin@p2enjoy.test` (97 en trois heures, relevés dans le même
journal) : au-delà de trois campagnes par heure, les envois sont refusés et les scénarios qui envoient rougissent, sans
défaut du produit ni des preuves. Les campagnes en échec ont toutes rendu les boîtes et la base dans l'état de
référence (aucun dossier né, aucune correspondance, quatre messages, trois comptes).

**Pourquoi ce n'est pas tranché ici** : relever la limite dans la configuration de développement change
l'infrastructure de démonstration — le serveur cesse alors de ressembler à un serveur réel sur ce point —, ce qui
dépasse l'arbitrage d'INC-271. **Issues possibles** : (1) régler la limite d'envoi par expéditeur dans
`stalwart/config.toml` (clé exacte à vérifier dans la documentation de Stalwart) pour le seul développement, à une valeur qui couvre une journée de campagnes, documentée comme
écart ; (2) laisser la limite et documenter qu'on ne rejoue pas plus de trois campagnes `e2e:mail` par heure ;
(3) faire échouer une campagne dès son début, avec un message explicite, quand le quota restant ne la couvre pas.

### INC-273 — Stalwart bannit `mail-sync` et `roundcube` après les échecs d'authentification que les preuves provoquent exprès

**CLOSE le 2026-10-12** — décision 626 : `stalwart/provision.sh` déclare le sous-réseau de la pile `server.allowed-ip`, lu, écrit et relu (`docs/BACKLOG.md`, INC-273 `[x]`).

> **ARBITRÉE le 2026-10-12 par le responsable (décision 626)** : « Exempter le réseau dev » — le provisionnement déclare
> le sous-réseau Docker de la pile de développement comme jamais bannissable (`server.allowed-ip`), lu à l'exécution,
> écrit et relu par l'API ; le bannissement reste actif pour toute autre origine. `docs/BACKLOG.md` « Correctif arbitré
> le 2026-10-12 — INC-273 ».
>
> **RÉSOLUE le 2026-10-12** (`docs/JOURNAL.md` décision 626, mise en œuvre) : exemption écrite et relue par
> `stalwart/provision.sh` ; M1 bis vert, et rouge sans l'exemption ; deux campagnes `e2e:mail` consécutives, 44/44, sans
> aucun `security.authentication-ban` ni `security.ip-blocked`.
>
> *Ouverte le 2026-10-12, relevée pendant la preuve d'INC-272.*

*Mesuré le 2026-10-12* : après une journée de campagnes `e2e:mail` répétées, le harnais rend « 11 failed » sur le projet
`mail`, puis deux campagnes rendent « 16 failed » et « 21 failed ». Le journal de Stalwart porte
`security.authentication-ban` (« Banned due to authentication errors », compte `bizdev@p2enjoy.test`) puis des dizaines de
`security.ip-blocked` ; `server.blocked-ip` contient deux adresses, relues sur le réseau Compose : celles de
**`p2enjoy-mail-sync`** et de **`p2enjoy-roundcube`**. Les preuves « mot de passe faux » (comptes entrants, identités
sortantes, M5 de Roundcube) passent VOLONTAIREMENT par ces services, qui accumulent les échecs ; une fois bannis, ils ne
joignent plus le serveur, et tous les scénarios qui relèvent, envoient ou ouvrent une session tombent en cascade. Lever
les bannissements (`server.blocked-ip`, effacé par l'API) ne remet pas le compteur d'échecs à zéro : les deux services
sont rebannis dans la campagne suivante. Une adresse bannie peut aussi être réattribuée à un autre conteneur — un
conteneur jetable de preuve en portait une —, d'où des échecs qui paraissent aléatoires. Même famille qu'INC-272 : un
garde-fou par défaut du serveur que les preuves rencontrent par construction.


### INC-274 — un `.env` existant garde l'ancienne VALEUR d'une variable dont le contrat a changé, et rien ne le dit

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-10-20 pendant la campagne d'API de `CRM-101` T4 ; ouverte, à arbitrer.*

**Le constat, mesuré.** Cinq scénarios de `e2e/api/liste-cards.spec.ts` (la recherche plein texte de la vue liste)
répondaient `400` : « text search configuration "francais_sans_accent" does not exist ». La cause : le `.env` du poste
portait `PGRST_DB_EXTRA_SEARCH_PATH=public,extensions`, valeur d'avant le 2026-08-27 (commit `538525c6`), alors que
`.env.example` exige `public,extensions,app` depuis — la configuration de recherche vit dans le schéma `app`. Un `.env`
existant n'est jamais réécrit (`scripts/lib/env.sh`), `env_validate` ne contrôle que la PRÉSENCE et le `CHANGE_ME_*`,
et `DEV_VARIABLES_AJOUTEES` ne complète que les variables ABSENTES : une valeur devenue fausse passe en silence.

**Geste fait, et seulement lui.** La valeur locale de ce poste a été alignée sur le contrat (fichier non versionné),
`rest` recréé, et la spec rejouée : 33/33. Rien n'est changé dans les scripts.

**Issues à arbitrer** : (1) une liste de valeurs EXIGÉES en développement, que `env_validate` compare et refuse ;
(2) une migration de valeur dans `env_ensure_dev_completions` (ancienne valeur connue → nouvelle) ; (3) ne rien changer
et documenter la relecture de `.env.example` à chaque mise à jour du dépôt.

**CLOSE le 2026-11-25 — INC-274, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`, issue 1 (arbitrage de la session de livraison).** `scripts/lib/env.sh` porte `DEV_VALEURS_EXIGEES` (la variable de la fiche, `PGRST_DB_EXTRA_SEARCH_PATH`) et `env_require_dev_valeurs_exigees`, qui compare à `.env.example` et refuse en nommant la valeur du contrat ; `runDev.sh` et `resetMe.sh` l'appellent, avant Docker et avant toute
destruction. **Preuve** : trois contrôles ajoutés à `verify-scripts.sh` — rouge sans la garde (le `.env` périmé était accepté, code 0), vert avec ; le harnais entier rejoué : 118 vérifications, aucune anomalie. `docs/SPEC-test-harness.md` §3.15.

### INC-275 — le scénario Temps réel §13.9 de `commentaires.spec.ts` peut conclure sur un canari tardif

**CLOSE le 2026-11-28** — `e2e/api/commentaires.spec.ts` attend l'événement de preuve LUI-MÊME (`expect.poll(… some(id = essai('20')))`), jamais « un événement ». Rouge avant, par injection d'un canari tardif après la remise à zéro : l'ancienne assertion échoue 3 fois sur 3, la nouvelle passe 3 fois sur 3.

*Relevée le 2026-10-20 pendant la campagne d'API de `CRM-102` T1 ; ouverte, à arbitrer. Unité concernée : `CRM-043`
(`e2e/api/commentaires.spec.ts:435`).*

**Le constat, mesuré.** Une fois sur la campagne (1 128/1 129) : `expect(temoin.recues.at(-1)?.new['id'])` attendait
`…0020` (l'événement de preuve) et a reçu `…0021` (le canari). Rejoué ensuite : le scénario isolé **5/5**, le fichier
entier **3 × 51/51**. Rien de la tranche n'y touche : les trois tables `mcp_*` n'appartiennent à aucune publication.

**La cause, lue dans le code (hypothèse, non reproduite).** La boucle d'établissement insère le canari `…0021`, attend
5 s qu'un événement arrive, sinon le supprime et recommence. Si l'événement d'une tentative arrive EN RETARD — après
`temoin.recues.length = 0` —, l'attente `expect.poll(() => temoin.recues.length > 0)` peut se clore sur lui, avant
l'événement de preuve : `at(-1)` vaut alors le canari. La décision 195 avait mesuré la fenêtre d'établissement sans la
caractériser ; ce scénario la rencontre encore quand Realtime est lent.

**Geste fait : aucun.** Le comportement du produit n'est pas en cause, et la correction touche la preuve d'une autre
unité.

**Issue proposée, à arbitrer** : attendre l'événement de preuve LUI-MÊME —
`expect.poll(() => temoin.recues.some((e) => e.new['id'] === essai('20')))` — au lieu du premier événement venu ; le
scénario prouverait la même chose, sans dépendre de l'ordre d'arrivée d'un canari.

### INC-276 — le contrat de déploiement annonce une proposition de `CRM_SUPERADMINS_INITIAUX` que `proposer.sh` ne fait pas

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-10-20 en écrivant `proposer.sh --connecteur-mcp` (`CRM-102` T3) ; ouverte, à trancher avec `CRM-101` T5.*

**Le constat.** `docs/PROD_MIGRATIONS.md` §2.13, geste 1, écrit : « Poser `CRM_SUPERADMINS_INITIAUX` […] à partir de la
proposition — proposition par `scripts/spark/proposer.sh` ». Aucun mode de `proposer.sh` ne propose cette variable : ni la
proposition complète d'une cellule vierge, ni `--demandes-seules`, ni `--assistant-ia`. Le geste resterait à faire à la
main, sur la foi d'un contrat qui le décrit autrement.

**Pourquoi ce n'est pas tranché ici.** La variable relève de `CRM-101`, dont la livraison (T5) attend l'instruction du
responsable ; et sa valeur — l'adresse LeLabs du responsable — ne se devine pas : la proposer demande une option nommée,
comme `--ollama-host` pour l'assistant IA.

**Issues à arbitrer** : (1) une option `--superadmin adresse`, qui propose la variable à une cellule en service sans rien
tirer, sur le modèle de `--connecteur-mcp` ; (2) réécrire le geste 1 du §2.13 pour une saisie directe à la console, sans
proposition.

**État au 2026-10-21.** La livraison de `CRM-101` T5 a eu lieu : la variable a été écrite à la main dans la proposition de
la cellule, importée par le propriétaire du Spark, et le drapeau s'est amorcé à la première connexion du responsable. Le
geste est fait ; reste à choisir la forme du contrat pour une prochaine cellule.

**CLOSE le 2026-11-25 — INC-276, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`, issue 2.** Le geste 1 du §2.13 de `docs/PROD_MIGRATIONS.md` ne renvoie plus à une proposition de `proposer.sh` qui n'existe pas : il dit la **saisie directe** à la console, et pourquoi (une adresse ne se devine pas). La variable est posée en production depuis le
2026-10-21 ; la même forme vaut pour une prochaine cellule. L'issue 1 — une option `--superadmin` — n'est pas retenue : un mode de plus à maintenir pour une saisie unique par cellule. Document seul : aucun script, aucun test.

### INC-277 — en production, `verifier.sh` reste rouge sur un redémarrage de PostgREST antérieur à la livraison, et Kong frôle sa limite de mémoire

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — production : `verifier.sh` rouge sur `realtime` (INC-277, 1 redémarrage consécutif à la recréation) et la mémoire de Kong à constater ; décision 992 exécutée le 2026-11-25, constat à la prochaine fenêtre — en attente du responsable.

**Exécutée le 2026-11-25 (décision 992)** : `rest` recréé dans la fenêtre de la décision 993, compteur de redémarrages à 0, sain. Le contrôle reste rouge sur `realtime` (1 redémarrage, consécutif à la recréation) : à constater à la prochaine fenêtre ; Kong non mesuré ici.

**Arbitrée le 2026-11-25 (décision 992)** : recréer le service rest au prochain créneau de livraison (compteur remis à zéro), puis surveiller ; écartés : relever les limites ; laisser rouge.

*Relevée le 2026-10-21 pendant la livraison de `CRM-101` T5 et `CRM-102` T5 ; ouverte : l'arbitrage touche la
production.*

**Le constat.** `scripts/spark/verifier.sh` compte 27 contrôles et **un échec** : `p2enjoy-rest` porte `RestartCount=1`.
Ce redémarrage n'est pas dû à la livraison : le conteneur date du 2026-09-23 et n'a pas été recréé ; il a redémarré le
**2026-10-15 à 00:11:25 UTC**, et son journal ne porte **aucune ligne avant l'arrêt**. `OOMKilled` est faux au relevé,
mais Docker ne garde que l'état du dernier démarrage : un arrêt par manque de mémoire n'est pas exclu (limite de 128 Mio,
82 Mio occupés au relevé). Le contrôle restera rouge à chaque vérification tant que le conteneur n'est pas recréé :
le compteur ne se remet à zéro qu'à la recréation. Au même relevé, **Kong occupe 237 Mio sur 256** (93 %) ; aucune
mesure antérieure ne dit s'il croît.

**Pourquoi ce n'est pas tranché ici.** Chaque issue est une action en production, que `CLAUDE.md` §9 réserve à une
instruction explicite ; et relever une limite de mémoire revient sur le dimensionnement de la cellule
(`docs/SPEC-deploiement-spark.md`).

**Issues à arbitrer** : (1) recréer `rest` (`compose_prod up -d --no-deps --force-recreate --wait rest`), ce qui remet
le compteur à zéro sans rien perdre, et surveiller ; (2) relever la limite de `rest` ou de Kong dans
`docker-compose.spark.yml`, à mesurer d'abord sur la durée ; (3) laisser en l'état, en sachant `verifier.sh` rouge sur
ce seul contrôle.

**État au 2026-11-03.** Pendant la fenêtre des migrations 150 à 160, `verifier.sh` compte 34 contrôles et le même échec :
`p2enjoy-rest` porte désormais `RestartCount=2` ; son dernier démarrage date de **07:36:08 UTC**, six heures avant la
fenêtre (13:41 UTC), et le conteneur n'a pas été recréé depuis le 2026-09-23. Le journal ne garde rien d'avant ce
démarrage ; `OOMKilled` est faux au relevé. Au même relevé : `rest` 63 Mio sur 128, Kong 153 Mio sur 256 — Kong a baissé
depuis le 2026-10-21. L'arbitrage reste ouvert.

### INC-278 — la preuve « Ma journée » du contrat du seed suppose un seed appliqué le jour même

**ARBITRÉE le 2026-11-29 (décision 1050, point 3) : issue (1) — la campagne rejoue le seed avant de mesurer** (« aujourd'hui » est toujours aujourd'hui). **Mesure à la lecture du seed** : la translation des échéances (§8 *duodecies bis*, `apply-seed.sh`) fait `next_action_at = début du jour local + (valeur − ancre)` ; **rejouée seule sur une base déjà translatée, elle glisserait deux fois** — la section n'est sûre que dans le seed ENTIER, qui réécrit d'abord les valeurs d'origine de ses cards puis les translate ; c'est donc le seed entier (convergent) qui se rejoue. **Réalisation** : `scripts/lib/campagne.sh seed-du-jour` compare le jour local du dernier seed (un fichier-témoin dans le répertoire de campagne, écrit par la reconstruction, `./resetMe.sh` et cette commande) au jour courant, et rejoue `supabase/seed/apply-seed.sh` quand ils diffèrent ; `ouvrir --seed-du-jour -- <commande>` le fait sous le verrou, avant la commande. **Aucun changement d'`apply-seed.sh`** (d'autres unités l'ont en cours d'édition). `docs/SPEC-test-harness.md` §3.23. **Preuve à jouer** : une base seedée « la veille » (échéances décalées d'un jour, jour du témoin d'hier) — `ma-journee.spec.ts` ROUGE ; avec `--seed-du-jour` — VERT. **CLOSE le 2026-11-29.** **Preuve réelle, sur la pile de développement, sous verrou** : (1) référence — base seedée du jour : `e2e/api/ma-journee.spec.ts` **11 passed** ; (2) la base est faite « seedée hier » (les 26 échéances seedées reculées d'un jour, témoin `seed.jour` = 2026-11-28) : **ROUGE**, `ma-journee.spec.ts:363` « les trois sections de l'administratrice sont peuplées, quel que soit le jour » — **1 failed / 10 passed** ; (3) `campagne.sh ouvrir --seed-du-jour -- <ma-journee>` : le seed entier est rejoué sous le verrou, avant la commande (≈ 2 min), puis **11 passed**, témoin = 2026-11-29, 0 échéance seedée à plus de 30 jours, 4 profils. **Garde de sources** : `scripts/verify-campagne.sh` section 11, **72 contrôles, 0 anomalie** (faux seed par `CAMPAGNE_SEED_COMMANDE` : témoin absent ou d'un autre jour → rejoué ; témoin du jour → non rejoué ; seed en échec → son code est rendu, le témoin n'est PAS posé, le verrou est libéré ; sans l'option, `ouvrir` ne rejoue rien). **Incident de la preuve, consigné** : un premier passage a reçu `--duree-max 18` — des **secondes** (le paramètre est en secondes, `campagne.sh` l'écrit) — et le veilleur d'INC-367 a coupé le seed en plein vol : verrou libéré proprement, aucun processus orphelin, mais les 26 échéances étaient revenues à leurs littéraux d'août et le témoin restait à 2026-11-28 — **le seed interrompu ne pose pas le témoin, donc le passage suivant le rejoue** ; c'est ce passage (`--seed-du-jour`) qui a réparé la base, en 2 min, et fourni le vert ci-dessus. **Non rejoué** : `e2e/ui/ma-journee.spec.ts` (le chemin d'interface n'est pas modifié ; la cause est la même base, constatée par l'API). **Limite** : `--seed-du-jour` est un choix de la campagne (ou de la commande qui mesure une échéance) — `ouvrir` sans l'option ne rejoue rien ; la campagne de la session de livraison l'emploie, ou lance `campagne.sh seed-du-jour` avant ses mesures.

> **OUVERTE le 2026-10-21**, à arbitrer par le responsable ; aucun comportement n'est changé.

*Mesuré au harnais du 2026-10-12* : `e2e/api/ma-journee.spec.ts` « les trois sections de l'administratrice sont
peuplées, quel que soit le jour » et son pendant `e2e/ui/ma-journee.spec.ts` rougissent sur une base seedée la veille
(section « Aujourd'hui » vide), et repassent après `supabase/seed/apply-seed.sh`. Le seed cale les échéances sur le jour
local de SON passage (INC-248, décision 592) : le lendemain, l'échéance « aujourd'hui » est devenue « en retard ».
« Quel que soit le jour » vaut donc pour le jour de la semaine, pas pour l'âge du seed. Même famille qu'INC-257, mais ici
le contrat du seed veut, par nature, une échéance du jour.

**Issues possibles** : (1) la campagne (configuration globale de Playwright, ou le harnais) rejoue la section
d'échéances du seed — ou le seed entier, convergent — avant de mesurer ; (2) la preuve accepte une base d'un autre jour
et le dit, en vérifiant alors que la section « Aujourd'hui » se peuple au prochain passage du seed ; (3) documenter
qu'une campagne suppose un seed du jour, et que le harnais le vérifie en prérequis, avec un message explicite.

### INC-282 — une cellule de temps reprise pendant son envoi renvoyait l'ancienne valeur, et retirait la ligne qu'elle venait de créer

**CLOSE le 2026-10-23.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

> **CORRIGÉE le 2026-10-23** (`CRM-098` T2, révélée après la montée npm ; code commun à `CRM-106`).

*Mesuré par la campagne de contrôle du 2026-10-23* : `e2e/ui/saisie-temps.spec.ts:102` (« une journée en heures »)
rouge de façon déterministe, le mardi à « 5 h 30 » puis « 6 h » au lieu de « 7 h ». La trace montre, pour cinq valeurs,
sept `POST` et deux `DELETE` : la cellule « Refonte de site » est retirée 11 ms après sa création, puis recréée.

**Cause, reproduite en test unitaire, et identique avant et après `96336a75`** : deux défauts de la cellule.
(1) Pendant un envoi, la reprise du focus et l'effet « hors du focus, le champ suit la valeur retenue » remettaient le
champ à la valeur des propriétés, qui ne portent pas encore la valeur envoyée — soit vide ; la sortie suivante envoyait
zéro, donc un `DELETE`. (2) `Entrée` déplaçait le focus à la réponse, même s'il était parti ailleurs entre-temps — la
saisie suivante, qui saute une ligne, se le faisait voler, puis le reprenait. La cadence de Playwright réunit les deux.

**Correction** : la cellule ne relit pas les propriétés tant qu'un envoi vole, et `Entrée` n'avance le focus que s'il
est resté sur elle (`webapp/src/app/SaisieTemps.tsx`). **Preuves** : trois tests de `SaisieTemps.test.tsx`, chacun
rouge sous la mutation qui retire son correctif ; `e2e/ui/saisie-temps.spec.ts` **7/7** sur la pile, deux fois.

### INC-284 — sous `lg`, la commande de recherche à icône ouvre la palette sans donner le focus au champ

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Mesuré le 2026-10-23 par `e2e/ui/fil-ariane.spec.ts` (`CRM-110`), à 900 px.* Après un clic sur `ouvrir-recherche`, le
champ `champ-recherche` n'a pas le focus, et `Échap`, que le champ écoute, ne referme pas la palette : le fil d'Ariane
reste masqué. **Cause probable, lue et non corrigée** : `ouvrir()` (`webapp/src/app/PaletteRecherche.tsx`) appelle
`champ.current?.focus()` dans le même tour que `setOuvert(true)`. Sous `lg`, le champ n'est affiché qu'au rendu suivant,
et le focus d'un élément non affiché est sans effet. La commande, elle, est démontée à l'ouverture, et le focus retombe
sur le document.

**Hors du périmètre de `CRM-110`**, le comportement est laissé inchangé : la correction relève de `CRM-065`
(`docs/SPEC-recherche.md` §14.3, `docs/DESIGN_SYSTEM.md` §5.46) et demande sa propre preuve clavier sous `lg`. **Issue
proposée** : poser le focus dans un effet après l'ouverture, comme le fait le panneau de notifications (§5.43). À
arbitrer par le responsable.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — **CORRIGÉE.** Rouge avant : `e2e/ui/fil-ariane.spec.ts`, « la recherche ouverte sous `lg` fait céder le fil, Échap le rend », sans le clic de contournement que le scénario faisait sur le champ — `toBeFocused` reçoit `inactive`. La cause est celle de la fiche, confirmée : `ouvrir()` donnait le focus dans le tour de l'ouverture. `PaletteRecherche.tsx` pose maintenant le focus dans un effet, une fois le champ affiché ; `docs/SPEC-recherche.md` §14.3 dit la ligne de la commande à icône. Vert après : `fil-ariane.spec.ts` 42/42 en `--repeat-each=3`, `recherche`, `recherche-champs-communs`, `pastilles-cachees` et `seed-champs-communs` 42/42, `inbox.spec.ts` 10/10 ; tests unitaires de la palette 6/6. **Statut : close.**

### INC-285 — `verify-armement-sequences.sh` attend encore `ON DELETE RESTRICT` sur deux clés que la migration 85 a rendues ajournables

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-23 par la session `CRM-070`/`CRM-109`, en vérifiant que le job de purge de `CRM-109` ne partage la
minute d'aucun autre.* **Constat.** `scripts/verify-armement-sequences.sh` rend deux anomalies :
« `card_sequence_enrollments_sequence_fk` porte `a` au lieu de `r` — l'asymétrie du §12.3 est perdue », et de même pour
`card_sequence_enrollments_identity_fk`. **Cause, mesurée.** La migration `0085_suppression_espace.sql` (INC-268,
décision 619, `87052311`, 2026-10-03) a remplacé ces deux clés `ON DELETE RESTRICT` par `ON DELETE NO ACTION DEFERRABLE
INITIALLY IMMEDIATE`, pour que la suppression d'un espace puisse les ajourner (`app.workspaces_avant_suppression`). Le
script de preuve de `CRM-063` sous-tranche 4b n'a pas suivi. **Lecture.** Hors de la transaction de suppression d'un
espace, une clé `NO ACTION` immédiate refuse la même suppression d'une identité ou d'une séquence employée :
l'asymétrie du §12.3 de `docs/SPEC-modeles-emails.md` paraît tenue, et c'est le contrôle qui est périmé, non le schéma.
Le reste du script est vert (47 assertions de `0058`, minutes de `pg_cron` distinctes : 7, 23, 41, 53).
**Comportement laissé inchangé** : aucune session ne tient `CRM-063`, et la correction touche un script de preuve hors
de l'unité qui l'a relevé. **Résolution proposée** : que le script accepte `confdeltype = 'a'` avec
`condeferrable` et `not condeferred`, en le disant (INC-268), et qu'il prouve le refus par une suppression réelle plutôt
que par le seul type de la clé.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). `scripts/verify-armement-sequences.sh` (lignes 243 à 255) attend désormais `a` (no action), différable et immédiate pour les deux clés, et `c` pour la clé de l'affaire : le contrôle suit la migration 0085.


### INC-286 — la langue des noms : la règle écrite dit « anglais », les objets récents sont en français

**OUVERTE — lots arbitrés par le responsable (état établi le 2026-11-28 ; arbitrage des lots 2 à 10 du 2026-11-29, décisions 1050 et 1056)** — la langue des noms : lot 1 (connecteur MCP) arbitré le 2026-11-25 (décision 992), spécifié le 2026-11-26 (décision 1004), pris en charge par la session 30 (`docs/BACKLOG.md`, Lot E) ; les lots 2 à 10 sont arbitrés (décisions 1050 et 1056 : maintenant, lot par lot, dans l'ordre du plan) — le lot 2 est mis en œuvre en développement par la session 06 (migration `0211`, décision 1071 ; reste la campagne complète et la livraison), le lot 3 est pris par la session 30.

**Arbitrée le 2026-11-25 (décision 992)** : lancer le lot 1 du plan maintenant (le connecteur MCP : tables mcp_*, familles, colonnes) ; les autres lots plus tard ; écarté : tout différer.

**Lot 1 spécifié le 2026-11-26 (décision 1004)** : `docs/SPEC-mcp.md` §19 fixe les noms, la conversion des valeurs, la migration, les preuves et les tranches. Le relevé a ajouté à la liste du plan l'issue `erreur` (→ `error`), les clés JSON et les paramètres des huit fonctions ; il a retenu hors du lot les codes d'erreur (lot 7) et le geste `mcp_droits_poses` (lot 2).

*Relevé le 2026-10-24 par la session des rattachements multiples, à la demande du responsable (décision 657, arbitrage
4), en inventoriant le catalogue de la base locale.* **Règle écrite.** `docs/SCHEMA.md`, « Conventions générales » :
« Les noms de colonnes sont en anglais, les libellés destinés aux utilisateurs sont des données. » Aucune règle n'est
écrite pour les tables, les fonctions, les codes d'erreur, les valeurs d'énumération, les outils MCP ni le code de la
webapp. **Constat, mesuré.**
- **Colonnes** : les tables créées depuis la migration `0076` les nomment en français — `sessions_sso` (`expire_le`,
  `cree_le`), `suggestions_ia` (`portee`, `statut`, `derniere_erreur`), `couts_personnel` (`date_effet`, `cout_quart`,
  `devise`), `mcp_droits` (`famille`, `accorde_par`, `accorde_le`), `mcp_journal`, `plateforme_journal`,
  `admission_refus`. La même notion porte deux noms : `currency` et `devise`, `created_at` et `cree_le`.
- **Tables** : environ 11 sur 64 sont en français, toutes récentes ; les autres sont en anglais.
- **Fonctions `public`** : environ un quart en anglais, les plus anciennes (`move_card`, `snooze_card`,
  `classify_message`, `publish_workflow_version`) ; le reste en français (`creer_affaire`, `entonnoir_conversion`,
  `rentabilite_affaires`, `inscrire_attente`). Les fonctions `app.*` mêlent les deux dans un même nom
  (`card_costs_reel_derive`, `can_read_card_pour`).
- **Codes d'erreur** : 94 distincts, environ 35 en français, dont des formes mixtes (`comment_moderation_limitee`).
- **Valeurs d'énumération** : en anglais, sauf les tables récentes (`mcp_droits.famille`, `suggestions_ia.statut`).
- **Politiques RLS** : seul ensemble régulier — `<table>_<verbe français>_<qualificatif>`, 151 sur 157.
- **Outils MCP** : tous en anglais (`crm_card_move`), mais les familles et les actions de la matrice qui les gardent sont
  en français (`affaires`, `consulter`).
- **Webapp** : composants surtout en français (`MaJournee`, `BlocCoutsCard`), avec des noms anglais (`Board`, `Header`,
  `Sidebar`) et des mixtes (`RouteCard`) ; modules de `lib/` idem (`card-costs`, `rentabilite-lecture`).
**Lecture.** La règle écrite ne couvre que les colonnes, et elle n'est plus tenue depuis `0076` ; le reste n'a pas de
règle. **Comportement laissé inchangé** : renommer un objet livré touche la base, l'API PostgREST, les types générés, la
webapp et le connecteur. **Arbitrage demandé au responsable** : la langue des identifiants à venir, et le sort des
objets existants. Les noms de `docs/SPEC-rattachements.md` attendent cet arbitrage (§15, point 4).

**Arbitrage rendu le 2026-10-24** (décision 658). Les règles 1 à 9 sont écrites dans `docs/DAT.md` §12 bis, avec un
renvoi dans `docs/SCHEMA.md` (« Conventions générales ») et dans `CLAUDE.md` (« Spécificités du projet ») : **anglais
pour tout ce qui est stocké ou exposé, français pour le code qui l'emploie**. Elles valent pour tout objet nouveau.
**L'existant est migré par lots, directement et sans alias** (règle 10) : base, webapp et connecteur se livrent
ensemble, les assistants redécouvrent les outils MCP à chaque connexion, et aucun client externe n'appelle PostgREST.

#### Plan de migration de l'existant — préparé, **non exécuté**

Chaque lot devient, le moment venu, une unité de backlog avec sa spécification. Un lot = un domaine, une migration
(`alter … rename`, conversion des valeurs stockées), la webapp, le connecteur et les tests dans le **même**
changement, une entrée de `docs/PROD_MIGRATIONS.md`, une sauvegarde avant application et une migration inverse comme
retour arrière. Avant chaque lot, la liste exacte est **relevée de nouveau** dans le catalogue : celle-ci date du
2026-10-24.

| Lot | Domaine | Objets non conformes relevés | Points d'attention |
|---|---|---|---|
| 1 | **Connecteur MCP** | tables `mcp_comptes`, `mcp_droits`, `mcp_journal` et leurs colonnes (`nom`, `premiere_connexion`, `derniere_activite`, `famille`, `accorde_par`, `accorde_le`, `outil`, `issue`, `duree_ms`, `cree_le`) ; familles `structure, affaires, contacts, budgets, recettes, temps, objectifs, messagerie` → `structure, cards, contacts, budgets, revenues, time, goals, mail` ; actions `consulter, ajouter, modifier, supprimer` → `read, create, update, delete` ; issues `refus_matrice`, `refus_crm`, `trop_volumineux` ; fonctions `mcp_autorise`, `mcp_compte`, `mcp_comptes_liste`, `mcp_etat_compte`, `mcp_inscrire_compte`, `mcp_journal_liste`, `mcp_journaliser`, `mcp_poser_droits` | **les droits déjà accordés sont convertis**, jamais révoqués ; le CHECK et la conversion dans la même transaction ; `docs/SPEC-mcp.md` §6.1 et §9.2 et `CLAUDE.md` (« famille et action de la matrice ») réécrits ; la référence `affaires` des spécifications devient `cards` |
| 2 | **Plateforme** | `plateforme_journal` (`acteur`, `geste`, `cible`, `cree_le`) et ses gestes (`espace_cree`, `membre_pose`…) ; `superadmins` (`accorde_par`, `accorde_le`) ; les dix-sept fonctions `plateforme_*` → `platform_*` ; `est_superadmin`, `app.est_superadmin`, `app.exiger_superadmin` → `is_superadmin`, `require_superadmin` | le journal existant est converti, ses lignes restent lisibles |
| 3 | **Temps et coût du personnel** | `saisies_temps` → `time_entries` (`jour` → `worked_on`) ; `couts_personnel` → `staff_costs` (`date_effet` → `effective_on`, `cout_quart` → `quarter_hour_cost`, `devise` → `currency`) ; `temps_valorise` | les rapports du temps et la rentabilité les lisent |
| 4 | **Assistant IA** | `suggestions_ia`, `suggestions_ia_revisions` → `ai_suggestions`, `ai_suggestion_revisions` ; colonnes `portee`, `demande`, `statut`, `empreinte_initiale`, `generation_depuis`, `derniere_erreur`, `version_retour_id`, `workflow_cree_id`, `origine`, `consigne`, `proposition`, `defauts`, `modele`, `jetons_*`, `duree_ms`, `numero` ; valeurs `en_revue`, `acceptee`, `abandonnee`, `etapes`, `champs`, `ia` ; `accepter_suggestion_ia`, `proposition_du_workflow` et les fonctions d'appui ; **relevé à la spécification (2026-11-29, décision 1076), non nommé au plan** : les **codes d'échec** `delai_depasse`… (aussi dans `mail_label_evaluations.last_error`), les **codes de défauts** des révisions (37), le **format JSON `version: 1` de la proposition** (`noeuds`, `etapes`, `champs`, `regles`, `exigences`…), le **contrat HTTP de la fonction `ia`** (routes, clés de corps, codes `erreur`, issues, événements de journal, en-têtes, variable et service du simulateur), le **plan de l'assistant de l'inbox** (actions, durées, genres de cible), la sortie des pastilles, `app.pastilles_reveiller` et sa tâche `pg_cron` | **« tout » : le responsable a arbitré le 2026-11-29 (décision 1076) que le lot couvre le domaine entier, sans demi-mesure** ; `docs/SPEC-ia.md` §18 ; les propositions stockées sont converties (`version: 2`) ; les codes du domaine **quittent le lot 7** ; garde de clôture par balayage (`scripts/verify-ia-anglais.sh`) |
| 5 | **Session et admission** | `sessions_sso` → `sso_sessions` (`poignee_empreinte`, `rafraichissement`, `expire_le`, `cree_le`, `renouvele_le`) ; `admission_refus` → `admission_refusals` (`motif`, `premier_refus`, `dernier_refus`, `refus`) et ses motifs ; `ouvrir_session_sso`, `ouvrir_session_serveur`, `lire_session_serveur`, `renouveler_session_serveur`, `fermer_session_serveur`, `journaliser_refus_admission`, `inscrire_attente` ; `app.migrations_appliquees` → `app.applied_migrations` ; **la variable d'environnement `CRM_SUPERADMINS_INITIAUX` → `CRM_INITIAL_SUPERADMINS`** (décision 1056, point 2 : le responsable veut la renommer ; elle est lue par la fonction edge `session`, par le service `mcp` — `reglages.py` — et citée par les fichiers Compose, `.env.example`, le README, `keycloak/README.md`, le seed et les scripts) ; le paramètre `p_superadmins_initiaux` → `p_initial_superadmins` | une session ouverte doit survivre au lot ; le registre des migrations est lu par le runner (`docs/DAT.md` §3.2 bis) ; **le renommage de la variable est un geste de PRODUCTION** : le propriétaire de la cellule pose `CRM_INITIAL_SUPERADMINS` dans le plan de contrôle de la cellule (même valeur), le code qui la lit est livré, puis l'ancienne variable est retirée **après constat** ; le geste, son ordre et son retour arrière s'écrivent au contrat de déploiement (`docs/PROD_MIGRATIONS.md`) et la variable au README (§ variables d'environnement), dans le même changement que le lot |
| 6 | **Fonctions publiques restantes** | `creer_affaire`, `cards_figees`, `entonnoir_conversion`, `rentabilite_affaires`, `recherche_globale`, `mentionnables`, `occupation_du_workflow`, `previsualiser_exigence`, `creer_workflow_de_depart`, `acces_effectif_membre`, `mon_role_espace`, `definir_preference_notification`, `armer_sequence_relance`, `interrompre_sequence_relance`, `reordonner_paliers_sequence`, `rendre_modele_email`, `chemin_dossier_card`, `chemin_dossier_entite`, `dossiers_a_renommer`, `classer_message_automatiquement`, `marquer_message_range`, `messages_a_ranger`, `etat_messagerie`, `mail_folder_map_reparenter`, `reserver_envois`, `reprendre_envois_orphelins`, `reprogrammer_envoi`, `marquer_envoi_reussi`, `marquer_envoi_echoue` ; **colonnes calculées** `ecriture_permise`, `edition_permise`, `administration_permise`, `reel_saisissable`, `recette_saisissable` (règle 2 : `is_writable`…) | `mail-sync` appelle les fonctions de messagerie : il est livré dans le même lot |
| 7 | **Codes d'erreur** | les ~35 codes français ou mixtes (`espace_introuvable`, `profil_introuvable`, `rentabilite_reservee`, `paliers_requis`, `paliers_dupliques`, `paliers_incomplets`, `workflow_hors_track`, `workflow_portee_occupee`, `comment_moderation_limitee`, `reserve_aux_administrateurs`, `reserve_aux_superadministrateurs`, `mention_destinataire_sans_acces`, `parent_en_corbeille`…) | la table de traduction de la webapp et les réponses du connecteur dans le même lot ; les tests qui attendent un code ; **hors les codes du domaine de l'assistant IA** (échecs, défauts, codes HTTP de la fonction `ia`), convertis au lot 4 (décision 1076) ; **périmètre arrêté le 2026-12-01 (décisions 1118 et 1119, `docs/SPEC-codes-erreur-anglais.md`) : la famille A (34 codes et 2 messages partagés) ET la famille B (38 messages libres que les consommateurs lisent comme des codes) ; migration `0217`** |
| 7 bis | **Colonnes de tables restées françaises** (décision 1107) | les colonnes de tables que ni les lots 1 à 7 ni 8 à 10 ne couvrent, relevées au catalogue par un balayage de `information_schema.columns` — par exemple `mail_sequence_steps.delai_jours` ; **liste complète relevée à la spécification (décisions 1127 et 1128, `docs/SPEC-colonnes-anglais.md`) : UNE colonne (`mail_sequence_steps.delai_jours`), CENT noms de contraintes et d'index, DEUX clés JSON stockées (`seuil_jours`, `retard_jours`) ; règle 11 de `docs/DAT.md` §12 bis ; migration `0218`** | même méthode que les lots 2 à 6 : spécification, répétition sur copie jetable, garde de clôture, migration inverse ; **après le lot 7** ; les consommateurs (webapp, `mail-sync`, `mcp`, seed, tests) dans le même lot |
| 7 ter | **Codes d'erreur : phrases des déclencheurs et hors catalogue** (décisions 1119, 1131 et 1132 ; `docs/SPEC-codes-erreur-anglais-suite.md`, trois parties : **O1** la famille C, migration `0219` ; **O2** la fonction edge `session`, le protocole entier ; **O3** le service `mcp`, motifs et journal) | la famille C du relevé du lot 7 (une douzaine de phrases françaises levées par des déclencheurs : budgets, occurrences, coûts, objectifs — dont la conversion demande de créer des traductions), les quatre codes français des fonctions edge (`adresse_non_verifiee`, `attente_verification`, `jeton_refuse`, `configuration_absente`) et les dix du service `mcp` (`connexion_refusee`, `droits_absents`, `echange_refuse`, `jeton_invalide`, `verification_absente`…) ; **liste à relever à la spécification** | même méthode ; **après le lot 7** ; le protocole du connecteur (ce que l'assistant lit) change : à dire au manuel |
| 7 quater | **Journaux de `mail-sync`** (décision 1132) | les événements de journal français de `mail-sync` (`corbeille_*`, `veille_compte_echoue`, `rangement_repris_echoue`, `reprise_antivirus_infectee`…) et les clés de sa ligne JSON ; **liste complète à relever à la spécification** (`docs/SPEC-journaux-mail-sync-anglais.md`) | même méthode ; **après le lot 7 ter** ; sans migration ; l'image `mail-sync` |
| 8 | **Fonctions internes et déclencheurs** | déclencheurs `*_attribuer_position`, `*_verifier_*`, `*_avant_insertion`, `*_avant_maj`, `*_apres_*`, `*_reel_derive`, `*_refuser_*`, `*_immuable` ; gardes et aides `app.*_pour`, `app.workspace_role_pour`, `app.card_par_adresse`, `app.card_du_commentaire`, `app.saisie_temps_permise`, `app.fil_lisible`, `app.peut_voir_message`, `app.notification_consentie`… | aucun contrat d'API ; les messages d'erreur PostgreSQL et les tests pgTAP qui les nomment |
| 9 | **Politiques RLS** | les 151 politiques `<table>_<lecture\|insertion\|maj\|suppression\|moderation>_<qualificatif>` → `select`, `insert`, `update`, `delete`, `moderate` ; qualificatifs `membre` → `member`, `membre_ecrivant` → `writer`, `card_et_budget` → `card_and_budget` | `alter policy … rename` ; mécanique ; les pgTAP qui nomment une politique |
| 10 | **Code applicatif** | les noms anglais ou mixtes du code français : `RouteCard`, `EnTeteCard`, `FormulaireCard`, `BlocCoutsCard` et les autres `Bloc*Card`, `BandeTempsCard`, `ListeCards`, `Board`, `Header`, `Sidebar`, `TabBar`, `AppShell` ; modules `card-costs`, `card-revenues`, `board`, `auth`, `session`, `entete-card`, `liste-cards`, `sommeil-card` ; les scripts et fichiers de tests correspondants (`verify-cards.sh`, `card-costs.spec.ts`…) | renommage de fichiers : les `@spec` et `@verifies`, les imports, les chemins des captures et du manuel suivent |

**Mise à jour du 2026-11-29 (décisions 1050 et 1056).** Le responsable a arbitré : **lots 2 à 10 maintenant, lot par lot**, dans l'ordre du plan, chacun spécifié d'abord, répété sur copie jetable, livré à part (1050, point 4) ; le lot 2 est spécifié (`docs/SPEC-plateforme.md` §13, décision 1053), pris par la session `p2enjoy-crm-06`. **La variable d'environnement `CRM_SUPERADMINS_INITIAUX` sera renommée** (1056, point 2), **au lot 5** (elle va avec la fonction de session et son paramètre), avec le geste manuel de production décrit à la ligne du lot 5.

**Ordre proposé** : lot 1 d'abord — c'est le plus visible, avant que des clients MCP accumulent des droits — puis les
lots 2 à 5 par domaine, puis 6 et 7, qui touchent le plus de consommateurs, puis 8, 9 et 10, purement internes. **Mise à jour du 2026-11-29 (décisions 1050
et 1056)** : le responsable a arbitré, au paragraphe précédent — lots 2 à 10 maintenant, lot par lot, dans l'ordre du plan ; le lot 1 est livré, le lot 2 est pris (`p2enjoy-crm-06`), le lot 3 est fait et vérifié en développement, à livrer (`[P]`, décision 1084) ; **aucun lot n'attend plus une décision du responsable**, chacun attend sa spécification et son tour.

### INC-287 — la grille de temps perd parfois la navigation par flèches juste après une saisie (`CRM-106`)

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session `CRM-114`, pendant la campagne complète du harnais.* **Constat.**
`e2e/ui/temps-fiche-affaire.spec.ts`, « au clavier seul : Entrée passe au jour suivant… », échoue **une fois sur trois**
(mesuré par `--repeat-each 3`, sur la même pile, sans changement de code) : après deux saisies validées par Entrée, deux
`ArrowLeft` depuis la case du mercredi ne ramènent pas le focus sur le lundi (`toBeFocused` reçoit « inactive »). Les
autres passages sont verts, et les campagnes précédentes l'étaient. **Hypothèse, non prouvée.** `SaisieTemps.tsx`
n'accepte la flèche que si la case est vide ou entièrement sélectionnée (`toutSelectionne`) ; à la prise de focus, la
case remplace sa valeur affichée par le texte saisi (`affiche`), et React réécrit la valeur : la sélection complète peut
être perdue si la touche suivante arrive avant qu'elle ne soit rétablie. Une personne rapide au clavier rencontrerait la
même course. **Comportement laissé inchangé** : la correction touche le code de `CRM-106`, hors de l'unité qui l'a
relevé. **Résolution proposée** : reproduire en unitaire la séquence focus → flèche, rétablir la sélection dans le même
rendu que le changement de valeur (ou accepter la flèche quand le curseur est en bout de texte), et garder le scénario
E2E comme preuve.

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — **CORRIGÉE.** Reproduite : `temps-fiche-affaire.spec.ts`, « au clavier seul », **1 échec sur 6** en `--repeat-each=6`. La cause est celle de l'hypothèse de la fiche, précisée : la sélection complète est posée dans un `requestAnimationFrame` après la prise de focus, et une flèche frappée avant cette image — la cadence de Playwright — trouve une case remplie sans sélection (`toutSelectionne` faux) et reste sans effet. `SaisieTemps.tsx` tient désormais un drapeau `selectionAttendue`, vrai entre la prise de focus et la pose de la sélection, tant que rien n'est saisi. Rouge avant : test unitaire de `SaisieTemps.test.tsx` (la flèche gauche frappée à la prise de focus d'une case remplie ne la quitte pas) ; vert après, 22/22 sur les deux fichiers de `SaisieTemps`. Preuve de bout en bout : `temps-fiche-affaire.spec.ts` « au clavier seul » **12/12** en `--repeat-each=12` (1/6 rouge avant), `saisie-temps.spec.ts` 21/21 en `--repeat-each=3`. **Statut : close.**

### INC-288 — les politiques de lecture des tables filles d'une affaire évaluent les droits à chaque ligne

**OUVERTE (état établi le 2026-11-28)** — performance (RLS) : les politiques de lecture évaluent `app.can_read_channel` à chaque ligne ; arbitrage rendu (décision 667) : appliqué à `cards`, `card_placements`, `card_field_values` seulement ; douze autres tables inchangées, en attente d'une unité. Pas de porteuse ; déclenchée quand le volume réel de production le rend visible.

*Relevé le 2026-10-24 par la session des rattachements multiples, en mesurant `CRM-111` T1 (`docs/SPEC-rattachements.md`
§2 bis.3).* **Constat, mesuré sur une base jetable.** La politique livrée de `cards` appelle `app.can_read_channel` à
chaque ligne : environ 0,25 ms par ligne, soit 542 ms pour un board de 2 027 affaires et 5,1 s pour 20 027. Douze tables
filles jugent de la même façon, par `app.can_read_card` ou `app.can_read_channel` à chaque ligne : `card_events`,
`card_comments`, `card_comment_mentions`, `card_contacts`, `card_costs`, `card_revenues`, `card_activities`,
`card_activity_participants`, `card_sequence_enrollments`, `mail_messages`, `mail_outbox`, `notifications`. La même
lecture appliquée à `goal_blocks` n'est pas mesurée. **Correction connue**, de même sémantique et prouvée : la forme
optimisée et ses trois gardes (`docs/SPEC-rattachements.md` §2 bis.3 et §2 bis.3 bis). **Arbitrage rendu** (décision
667) : `CRM-111` T2 ne l'applique qu'à `cards`, `card_placements` et `card_field_values`. **Comportement laissé
inchangé** pour les douze autres tables, en attente d'une unité. **Hypothèse non vérifiée** : le volume réel de
production, qui décide du moment où le coût deviendra visible.

### INC-289 — le répertoire de migrations ne se rejoue plus en entier sur une base peuplée

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session des rattachements multiples, en mettant au point la migration `0102` de `CRM-111`
T2 sur une base jetable.* **Règle écrite.** `docs/DAT.md` §3.2 et §3.2 bis : « Toute migration du dépôt reste
idempotente : l'adoption et les harnais qui restaurent par le runner rejouent encore le répertoire entier » ;
`scripts/verify-migrations.sh` éprouve « l'adoption du répertoire entier sur une base peuplée ». **Constat, mesuré** sur
une copie de la base de développement, en rejouant les 101 fichiers dans l'ordre, comme le fait l'adoption :
- **Avant toute bascule**, `0089_plateforme.sql` échoue déjà : « cannot change return type of existing function ». La
  migration `0099_attentes_refus.sql` (`CRM-109`) a supprimé puis recréé `public.plateforme_attentes` avec un type de
  retour élargi ; le `create or replace` de `0089`, rejoué après elle, ne peut plus s'appliquer. L'adoption sur base
  peuplée est donc **déjà cassée** dans le dépôt courant (les autres échecs mesurés, `0018`, `0054`, `0060`, `0098`,
  tiennent à `pg_cron`, absent d'une copie, et sont des artefacts).
- **Avec `0102`** (non livrée), dix-neuf fichiers de plus échouent au rejeu, de `0011_cards.sql` à
  `0091_droits_interface.sql` : ils recréent des index, des politiques ou des fonctions sur les colonnes de `cards` que
  `0102` déplace, ou avec des signatures qu'elle remplace (décision 661).
**Lecture.** L'invariant « le répertoire se rejoue en entier sur une base peuplée » est incompatible avec toute
migration qui retire une colonne, ou change la signature ou le type de retour d'une fonction : un fichier déjà
appliqué ne se corrige plus (registre à empreintes, décision 616), et rien ne peut le rendre tolérant après coup. Une
base NEUVE, elle, se construit toujours, le répertoire s'appliquant dans l'ordre. **Seize harnais** restaurent la base
par ce rejeu (`rejeu_complet_au_prochain_passage`, `scripts/lib/registre.sh`) : `verify-authz`, `verify-cards`,
`verify-change-channel-workflow`, `verify-channels`, `verify-colonnes-protegees`, `verify-commentaires`,
`verify-copie-workflow`, `verify-droits-fins`, `verify-identites`, `verify-migrations`, `verify-move-card`,
`verify-move-card-to-channel`, `verify-relances`, `verify-session-sso`, `verify-tracks`,
`verify-transition-required-fields`. **Comportement laissé inchangé** ; `0102` n'est pas livrée. **Arbitrage demandé au
responsable** : la forme que prend désormais la restauration d'une base de développement et la preuve d'adoption.
**Arbitrage rendu le 2026-10-24 (décision 675) : reconstruire à neuf.** Un harnais qui dégrade la structure restaure en
reconstruisant la base de développement (base vidée, répertoire dans l'ordre, seed) ; l'adoption se prouve sur une base
neuve, et chaque fichier se rejoue sur l'état qu'il vient de produire. `docs/DAT.md` §3.2 et
`docs/SPEC-test-harness.md` §3.5 sont révisés ; la mise en œuvre — seize harnais et `verify-migrations.sh` — est
`CRM-111` T1 bis.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Arbitrée (décision 675) et livrée : `CRM-111` T1 bis `[x]` — un harnais qui dégrade la structure restaure par reconstruction à neuf (`reconstruire_base_dev`).

### INC-290 — les images MinIO de la pile ne se tirent plus de `quay.io` : `./runDev.sh` échoue sur un poste neuf

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — images MinIO : corrigée pour le développement (images de Chainguard) ; pour la cellule Spark, image dérivée livrée (INC-329, décision 794, `[P]`) — en attente du constat du responsable à la prochaine livraison de la cellule.

*Relevé le 2026-10-24 par la session planifiée de `CRM-113`, au démarrage de la pile sur un hôte au cache d'images vide.*
**Règle écrite.** `docker-compose.dev.yml` et `docker-compose.spark.yml` tirent `quay.io/minio/minio:RELEASE.2025-04-22T22-12-26Z`
et `quay.io/minio/mc:RELEASE.2025-04-16T18-13-26Z` (décision 569 : Docker Hub n'avait plus ces dépôts, `quay.io` les
portait). `CLAUDE.md` §3 veut un développement autonome. **Constat, mesuré** : `docker pull` des deux étiquettes rend
`401 Unauthorized` ; l'API de `quay.io` rend « Requires authentication » pour le dépôt `minio/minio`, alors qu'un jeton
anonyme s'obtient (`200`) et que `quay.io/keycloak/keycloak:26.7.3` se tire normalement. Les dépôts MinIO de `quay.io`
sont donc devenus privés. `ghcr.io/minio/minio` rend `denied` ; `public.ecr.aws/minio/minio` et
`mirror.gcr.io/minio/minio` n'ont pas l'étiquette. **`docker.io/bitnamilegacy/minio:2025.4.22` se tire**, et son binaire
`minio` est le MÊME : `minio --version` rend `commit-id=0d7408fc9969caf07de6a8c3a84f9fbb10a6739e`, la publication du
2025-04-22 ; il porte aussi `mc`. **Contournement de session, hors dépôt** : deux images locales construites depuis
celle-ci et étiquetées aux noms attendus (`USER root`, liens vers `minio` et `mc`, point d'entrée `minio` ou `mc`), de
sorte que Compose les trouve sans rien tirer. **Comportement du dépôt laissé inchangé.** **Production** : la cellule
garde ses images en cache tant qu'elle n'en purge pas ; un premier déploiement neuf ou une purge échouerait de même.
**Pourquoi un arbitrage** : remplacer la source d'une dépendance qui sert aussi la production (`CLAUDE.md` §19 :
maintenance, licence) — `bitnamilegacy` est un dépôt gelé, sans mises à jour de sécurité ; les autres voies sont
construire MinIO depuis ses sources, ou changer de stockage S3 local. **Recommandation de la session** : à court terme,
pointer les deux fichiers Compose sur une image construite dans le dépôt depuis `bitnamilegacy/minio:2025.4.22`
(même binaire, mesuré), puis décider du stockage durable.

**Arbitrage rendu le 2026-10-24 (décision 679) : corriger dans le dépôt, pour le développement.** `docker-compose.dev.yml`
construit les deux images MinIO depuis un Dockerfile du dépôt fondé sur `bitnamilegacy/minio:2025.4.22`, et
`scripts/verify-stack.sh` suit. `docker-compose.spark.yml`, l'assemblage de production, n'est pas modifié : la question
de son alignement reste posée au responsable. **Vérifié le 2026-10-24** : `./runDev.sh` construit `p2enjoy/minio:2025.4.22` et
`p2enjoy/minio-mc:2025.4.22` sans rien tirer de `quay.io`, la pile monte (`rc=0`), et `scripts/verify-stack.sh` rend
« 52 vérifications, aucune anomalie », dont l'objet relu dans le bucket MinIO. **Statut : corrigée pour le
développement ; ouverte pour la cellule Spark.**


**Sources mesurées le 2026-10-24, en vue de la décision pour la cellule Spark.**
- **Docker Hub** : `minio/minio` et `minio/mc` n'existent plus (« object not found »). `bitnami/minio` ne rend aucune étiquette
  publique. `bitnamilegacy/minio` s'arrête à `2025.7.23`, mise à jour le 2025-08-19, et ne bouge plus.
- **MinIO lui-même** : `dl.min.io` rend `410`, les binaires ne sont plus distribués. Le README du dépôt annonce « THIS
  REPOSITORY IS NO LONGER MAINTAINED » et une distribution « source only ». Dernière étiquette :
  `RELEASE.2025-10-15T17-29-55Z` ; dernier commit sur la branche principale : 2026-02-12. La suite officielle est AIStor,
  édition commerciale (AIStor Free, sous licence gratuite, n'a pas été examinée). Construire depuis les sources est
  possible (AGPLv3), mais c'est construire un code que plus personne ne corrige en amont.
- **Chainguard** : `cgr.dev/chainguard/minio:latest` et `cgr.dev/chainguard/minio-client:latest` se tirent sans
  authentification. L'image serveur date du 2026-10-23 (`RELEASE.2026-10-23T20-06-51Z`, Go 1.27.3) : elle est
  reconstruite en continu. Elle tourne en utilisateur `65532`, sans shell ni `mc` dans l'image serveur. **Essai** : sur
  une COPIE du volume de développement, écrit par la version d'avril 2025 (propriétaire passé à `65532`), le serveur
  démarre, `mc admin info` répond, et les objets du bucket se listent et se relisent à l'identique (taille et ETag). Le
  volume d'origine n'a pas été touché ; la copie a été supprimée. **Non vérifié** : les conditions de gratuité de
  Chainguard dans la durée, pour une étiquette autre que `latest`.
  **CORRIGÉ le 2026-10-24 (décision 681)** : « sans shell ni `mc` dans l'image serveur » est faux. L'image porte
  `/bin/sh`, `bash`, les utilitaires de base **et `mc`** ; le test d'alors réussissait sans rien afficher. Le serveur
  démarre aussi en `root` sur une copie du volume laissé à son propriétaire d'origine (`root`).

**Arbitrage rendu le 2026-10-24 (décision 681) : Chainguard, épinglé par empreinte, en développement ET dans la cellule.**
Une seule image pour `minio` et `minio-createbucket`, en `user: "0:0"`, sans geste sur les données. Le Dockerfile
`bitnamilegacy` de la décision 679 est retiré. La livraison à la cellule attend l'instruction du responsable
(`docs/PROD_MIGRATIONS.md` §2.18).

### INC-291 — `./runDev.sh` s'arrête sous Compose 5 : `bake` exige un droit pour lire le paquet CA monté en secret

**CLOSE le 2026-10-24.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la même session.* **Constat, mesuré** sous Docker Compose `v5.6.1` et buildx `v0.38.1` : la
construction des images `webapp`, `mail-sync` et `mcp` passe désormais par `bake`, qui refuse de lire
`/root/.ccr/ca-bundle.crt` (le secret de construction de la décision 356) : « additional privileges requested: pass
"--allow=fs.read=/root/.ccr/ca-bundle.crt" ». `COMPOSE_BAKE=false` n'y change rien. **Contournement mesuré** :
`BUILDX_BAKE_ENTITLEMENTS_FS=0` exporté avant `./runDev.sh` ; la construction franchit alors ce point. **Second
constat** : les trois constructions résolvent leurs images de base en parallèle et Docker Hub rend `429` pour
`node:24-alpine` ; la tirer seule avant `./runDev.sh` suffit (décision 373, même cause). **Comportement du dépôt laissé
inchangé** ; étranger à `CRM-113`. **Issue retenue par la session** (`docs/CloudWorker.md` §4.1 bis, correction évidente,
hors de son unité) : la consigner dans `docs/CloudWorker.md` pour les sessions planifiées ; la correction de
`runDev.sh` lui-même — passer le droit à `bake` ou exporter la variable — revient à une unité d'outillage.

**Arbitrage rendu le 2026-10-24 (décision 679) : corriger dans le dépôt.** `runDev.sh` exporte
`BUILDX_BAKE_ENTITLEMENTS_FS=0` avant de construire, et `docs/CloudWorker.md` §2.1 *quater* ne le demande plus. **Vérifié le 2026-10-24** : sans la variable, `docker compose … build webapp` rend encore « additional
privileges requested » (`rc=1`) ; avec elle, l'image est construite (`rc=0`) ; `./runDev.sh`, lancé sans la variable dans
l'environnement appelant, monte la pile (`rc=0`). **Statut : close.**

### INC-292 — une réponse `204` de la fonction `session` devient parfois un `503` de Kong : une erreur de console fait rougir un scénario étranger

**CLOSE le 2026-11-28** — la partie `204` est corrigée (décision 686 : aucune fonction ne rend `204`) ; le résidu — une réponse `200` perdue par le runtime — est la cause d'INC-311, dont le diagnostic est rendu (décision 1017) et le filet livré (INC-311 a).

*Relevé le 2026-10-24 par la session planifiée de `CRM-113`, en rejouant `e2e/ui/assistant-ia.spec.ts`.* **Constat,
mesuré dans les journaux** : la fonction `session` journalise `edge_request_completed` avec le statut `204`, puis le
runtime écrit `connection aborted (uri: "/session/prolonger")`, et Kong journalise `POST /functions/v1/session/prolonger
… 503 0`. Deux occurrences en quarante minutes : `/session/fermer` par curl à 09:22:27 UTC, `/session/prolonger` par le
navigateur à 09:29:42 UTC. La seconde a laissé `Failed to load resource: … 503` dans la console, et la garde « aucune
erreur de console » a fait rougir le scénario « à la souris » de `assistant-ia.spec.ts`, qui ne touche pas la session ;
le même scénario rejoué seul passe trois fois sur trois. **Lecture** : le défaut tient aux réponses sans corps de la
fonction `session` sous le runtime des fonctions (politique `oneshot`, `docs/SPEC-edge-functions.md` §2), non à
l'assistant IA ni à `CRM-113`, qui ne touchent pas cette fonction. **Hypothèse non vérifiée** : le worker est retiré avant
que la réponse vide soit entièrement relayée. **Comportement laissé inchangé.** **Issue retenue par la session**
(`docs/CloudWorker.md` §4.1 bis) : à traiter par l'unité des fonctions edge (`CRM-016`) — reproduire en boucle une
réponse `204`, puis, si l'hypothèse tient, rendre un corps (`200` et `{}`) ou attendre la fin de l'envoi ; aucune
temporisation ni filtrage de la console.

**Mesure de la campagne de fin de session, le 2026-10-24.** `npm run e2e:ui` rend **884 passés, 41 échecs** : **34**
portent `503 (Service Unavailable)` dans la console, **4** un `502 (Bad Gateway)` de la même passerelle, sur des écrans
que `CRM-113` ne touche pas (board, budgets, contacts, objectifs, pilotage, saisie du temps…), et aussi sur sa propre
preuve « à la souris » de `ia-generateur.spec.ts`. Les quarante emplacements rejoués **seuls**, ensemble, rendent
**59 passés, 5 échecs** : deux `503` encore (board `lg-1152`, `mentions-composeur.spec.ts` « le sélecteur n'exige
rien »), et les trois échecs constants traités ailleurs (INC-236, INC-293, et le scénario clavier de
`mentions-composeur.spec.ts`, vert 3/3 sur la ligne de base comme sur `CRM-113`). Le défaut grandit avec la
durée de la série : il rend une campagne d'interface complète ininterprétable sans rejeu.

*Mesuré de nouveau le 2026-10-24 par la session planifiée de `CRM-102` T5 (décision 683), qui ne touche ni la webapp
ni Kong* : campagne d'interface **871 passés, 49 échecs, 5 non joués** (55 min) ; les 49 rejoués seuls rendent **47
passés, 2 échecs**, tous deux sur un `503 (Service Unavailable)` laissé dans la console
(`administration-workflows.spec.ts` « une exigence déclarée entre-temps… », `affaires-figees.spec.ts` « le retard porte
la teinte de danger… »). Même signature, même croissance avec la durée de la série. **Ligne de base (§2.4 de
`docs/CloudWorker.md`)** : le code de la session retiré de l'arbre (`git apply -R`, trois fichiers), les deux preuves
rendent 3 passés sur 3 ; le code rétabli, 3 sur 3 aussi. Intermittentes et identiques des deux côtés : non imputables.

**Cause mesurée le 2026-10-25 (décision 686).** L'hypothèse tient, élargie : ce n'est pas propre à `session`. Sans
Kong, sur `functions:9000`, 3000 appels : un worker qui rend `204` échoue 12 fois (`503`, `x-served-by: base/server`,
`connection aborted`) ; `200` sans corps, `200` avec corps, ou un `204` rendu par `main` sans worker : jamais. Le `503`
naît dans le serveur de base du runtime, après que `main` a rendu sa réponse. Transmettre une copie tamponnée de la
requête ne change rien (4 sur 3000). **Issue retenue** : aucune fonction edge ne rend plus `204` — `prolonger` sans
session rend `200` `{ "session": "absente" }`, `fermer` `200` `{ "session": "fermee" }`, `OPTIONS` `200` ; la webapp
accepte encore l'ancien `204` le temps de la livraison.

**Vérifié le 2026-10-25, et RÉDUITE, pas close.** Correctif livré en développement (décision 686) : `session/prolonger`
et `session/fermer` 0 échec sur 6000 appels sans Kong. Campagne d'interface complète : **921 passés, 6 échecs** (contre 49
et 41 aux deux campagnes précédentes). **Résidu mesuré** : la fonction `session` perd encore parfois une réponse `200`
**avec** corps — 1 sur 3000 en direct, cinq fois pendant la campagne de 46 min (`prolonger` quatre fois, `ouvrir` une
fois, chaque fois `edge_request_completed` `200` puis `connection aborted`) ; trois des six échecs en viennent, dont une
connexion refusée dans `objectifs.spec.ts:1181`. Le `204` en était la forme la plus fréquente (environ dix fois plus),
pas la seule. `example` reste à 0 sur 3000. La cause tient au runtime 1.74.2 retirant un worker `oneshot` pendant le
relais de sa réponse, que le code d'une fonction ne gouverne pas. **Issue proposée** (`docs/CloudWorker.md` §4.1 bis) :
une tranche de `CRM-016` éprouve une version plus récente du runtime contre la boucle de mesure de la décision 686
(script `curl` séquentiel, 3000 appels, en direct sur `functions:9000`), sans changer la politique `oneshot` ; aucune
temporisation, relance ni filtrage de console. Les `502` de la même campagne ont une autre cause : INC-299. **Statut :
ouverte (réduite).**

### INC-293 — à 1152 px, le titre long d'une affaire mesure 105 px, sous le seuil de 120 px de sa preuve

**CLOSE le 2026-10-24.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session planifiée de `CRM-113`, dans sa campagne de fin de session.* **Constat** :
`e2e/ui/fil-ariane.spec.ts:242`, palier `lg-1152`, « le titre long tient, la page ne défile pas », échoue sur
`largeur du titre : expected >= 120, received 105.359375`, en campagne comme rejoué seul. Les paliers `xl-1440`,
`md-900` et `sm-390` passent. **Ligne de base établie** (`docs/CloudWorker.md` §2.4) : `webapp/` et `e2e/ui/`
ramenés à `f2a1dd8`, avant `CRM-113`, il échoue à l'identique, à la même valeur. Le diff de `CRM-113` ne touche ni
l'en-tête, ni le fil d'Ariane, ni la fiche d'affaire. **Lecture non vérifiée** : à 1152 px, l'en-tête garde la barre
latérale, le fil, la recherche, la cloche et le nom de la personne connectée, et le titre « Renouvellement TMA —
Clinique Saint-Ambroise » reçoit le reste. Soit le seuil de la preuve est trop strict pour ce palier, soit l'ordre de
sacrifice du `docs/DESIGN_SYSTEM.md` §12.2 n'est plus appliqué à ce palier. **Comportement laissé inchangé**, aucune
preuve assouplie. **Relève de `CRM-110`** (fil d'Ariane), décision du responsable sur le seuil ou l'ordre de sacrifice.

**Arbitrage rendu le 2026-10-24 (décision 679) : option (b).** Entre `lg` et `xl`, le nom de la personne
connectée passe en `sr-only` : l'avatar reste, le nom reste annoncé, et l'adresse reste en infobulle. Le seuil de
120 px de la preuve est gardé. `docs/DESIGN_SYSTEM.md` §12.2 est révisé dans le même changement que le code.
**Vérifié le 2026-10-24** : `fil-ariane.spec.ts` vert aux quatre paliers, dont `lg-1152`. Ce palier était rouge avant la
correction, à 105,36 px. **Statut : close** (`CRM-110` T5).

### INC-294 — deux harnais rendent des anomalies préexistantes, mesurées des deux côtés d'un `git stash`

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session interactive, en prouvant la décision 681 (MinIO depuis Chainguard).* Aucune ne
touche MinIO : chacune est **mesurée à l'identique sans le changement** (`git stash`), donc préexistante.
- **`scripts/verify-spark.sh`, section 5** : « jetons proposés incohérents avec JWT_SECRET », à chacun des passages mesurés ce jour.
  **Observé** : rejoués seuls avec `jwt_hs256` (`scripts/lib/env.sh`) et le même calcul de signature, un jeton `anon`
  et un jeton `service_role` sont signés juste et portent leur rôle. La cause tient donc à la lecture des fichiers
  `.?` proposés par `scripts/spark/proposer.sh`, non à la signature. **Non trouvée.**
- **`scripts/verify-scripts.sh`** : « variables consommées par Compose et absentes du gabarit :
  `CRM_MCP_ORIGINE_PUBLIQUE` » et « variables sans commentaire Format / Requise : `CRM_MCP_DEBIT_OAUTH_MINUTE`,
  `CRM_MCP_ENREGISTREMENTS_HEURE`, `CRM_MCP_JOURNAL_NIVEAU` ». La première contredit la règle du connecteur selon
  laquelle Compose dérive cette variable, jamais posée à la main (`docs/SPEC-mcp.md` §10). Les deux autres anomalies
  de ce harnais sont celles d'INC-186.
**Comportement laissé inchangé.** **Issue proposée** : l'unité du connecteur (`CRM-102`) tranche si le harnais doit
exempter `CRM_MCP_ORIGINE_PUBLIQUE` et documente les trois variables au gabarit ; `CRM-090` reprend la garde JWT de
`verify-spark.sh`. **Statut : ouverte.**

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Les deux anomalies ont disparu. Rejoués le 2026-11-25 : `scripts/verify-spark.sh` 141 vérifications, aucune anomalie ; `scripts/verify-scripts.sh` 115 vérifications, aucune anomalie.

### INC-295 — un test unitaire de focus de l'éditeur de workflows rougit sous la charge d'un harnais, vert seul

**CLOSE le 2026-10-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session planifiée de `CRM-111` T1 bis, étranger à l'unité (aucun fichier de `webapp/` n'est
touché).* **Mesure.** `scripts/verify-tracks.sh --rapide`, étape 5 : `npm run test:unit` rouge sur **un** test,
`webapp/src/app/AdministrationWorkflows.nouveau-channel.test.tsx:214` (« le formulaire ouvert par l'adresse, remonté par
une relecture — ne reprend pas le focus ») : `document.activeElement` vaut `<body>` au lieu du champ `nom`. Journal :
`e2e/output/journaux-unitaires/unitaires-2026-10-24T21-46-00-059Z-24737.log`. Rejoué seul juste après, sur la même pile :
**151 fichiers, 4343 tests verts**. **Lecture** : une attente de focus sensible au temps, sous la charge des suites que
le harnais lance en parallèle (pgTAP, reconstructions). **Issue retenue** (`docs/CloudWorker.md` §4.1 bis) : le défaut
est celui du test, pas du produit ; il relève de l'unité qui l'a écrit (`CRM-100`), qui remplacera l'assertion
immédiate par l'attente du focus (`waitFor`) comme ses voisines. Comportement laissé inchangé ici. **Close le 2026-10-25 (décision 704)** : le test attend le focus par `waitFor` ; cinq passages sur cinq.

### INC-296 — `verify-commentaires.sh` cherche le `@spec CRM-043` de `PanneauTimeline.tsx` dans ses trois premières lignes, qui n'en portent plus

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session planifiée de `CRM-111` T1 bis, étranger à l'unité.* **Mesure.**
`scripts/verify-commentaires.sh --rapide` : 54 contrôles, **1 en échec** — « PanneauTimeline.tsx ne cite pas son unité
de backlog ». Le contrôle lit `head -3` ; l'en-tête de `CRM-093` T4, ajouté en tête du fichier, a fait descendre
`// @spec CRM-043` en **ligne 4**. Le fichier cite toujours l'unité ; c'est le contrôle qui borne trop court. Aucun
fichier de la webapp n'est touché par `CRM-111` T1 bis : l'anomalie est identique des deux côtés. **Issue retenue**
(`docs/CloudWorker.md` §4.1 bis) : le contrôle lira le bloc de commentaires d'en-tête entier, comme les autres harnais
de traçabilité, plutôt qu'un nombre fixe de lignes ; correction imputée à `CRM-043` (le harnais), hors de cette tranche.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). `scripts/verify-commentaires.sh` lit le bloc d'en-tête entier (`entete_fichier`, `scripts/lib/entete.sh`) au lieu de `head -3` : décision 704.

### INC-297 — `verify-session-sso.sh` fige 134 tests unitaires de `supabase/functions/session`, qui en porte 141

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-24 par la session planifiée de `CRM-111` T1 bis, étranger à l'unité.* **Mesure.** Étapes 8 et 10 de
`scripts/verify-session-sso.sh` : « tests unitaires en échec ou compte différent de 134 : Tests 141 passed (141) ». Les
141 sont **verts** ; c'est le compteur `UNITES_SESSION=134` qui date d'avant `9f83599` (`CRM-114` T3), lequel a ajouté
`supabase/functions/session/verification.test.ts`. Famille d'INC-191 : un compteur figé que le produit dépasse.
**Issue retenue** (`docs/CloudWorker.md` §4.1 bis) : comme pour INC-191, l'assertion sera **retournée** — le compte
attendu lu dans le répertoire des tests au lieu d'une constante —, par `CRM-114`, qui a fait bouger le compte.
Comportement laissé inchangé ici.

**CLOSE le 2026-11-25 — INC-297, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`.** L'issue retenue est faite : `UNITES_SESSION` et `SCENARIOS_SESSION` ne sont plus des constantes (141 depuis `CRM-114` T3, déjà remise à jour une fois à la main) ; `verify-session-sso.sh` les ÉNUME (`scripts/lib/decomptes.sh`) au début de ses sections 8 et 9, puis les confronte à l'exécution.
**Preuve** : `scripts/verify-decomptes.sh`, 6 contrôles — un test ajouté fait passer 141 à 142 des deux côtés ; l'énumération qui échoue échoue ; **rouge sans** la garde du `--list` dans la configuration Playwright, vert avec. Le harnais complet n'a pas été rejoué : il reconstruit la base, et la session de livraison le joue à sa campagne. `docs/SPEC-test-harness.md` §3.14.

### INC-298 — `reconstruire_base_dev` : le seed échoue une fois sur douze reconstructions enchaînées, et son message est jeté

**OUVERTE (état établi le 2026-11-29)** — harnais : le seed jeté par `reconstruire_base_dev` — sortie à garder et à citer ; en partie traitée par INC-366 ; reprise par le lot G (INC-298 dans `docs/SPEC-test-harness.md` §3.20 f). Porteuse : session harnais (dd), Lot G.

*Relevé le 2026-10-25 par la session planifiée d'INC-292 (décision 686), en rejouant `scripts/verify-session-sso.sh`.*
**Constat** : la section 4 du harnais restaure chaque dégradation par `reconstruire_base_dev` (`scripts/lib/reconstruction.sh`,
`CRM-111` T1 bis). Onze reconstructions ont réussi, la douzième — après « un tiers jugé par la revendication de
l'appelant » — a rendu « le seed échoue sur la base reconstruite », et le harnais s'est arrêté. Le seed rejoué aussitôt à
la main est vert ; le harnais rejoué en entier ensuite a passé ses douze reconstructions. **Intermittent, et non
diagnosticable** : la bibliothèque envoie la sortie du seed vers `/dev/null` (ligne 86), si bien que l'étape fautive
n'est pas connue. Le changement de la session (fonction `session`) n'y est pour rien : `apply-seed.sh` n'appelle pas
cette fonction. **Comportement laissé inchangé.** **Issue retenue** (`docs/CloudWorker.md` §4.1 bis) : `CRM-111` T1 bis,
qui porte la bibliothèque, garde la sortie du seed dans un fichier et la cite dans son message d'échec — une perte
silencieuse de diagnostic, pas un réglage. **Statut : ouverte.**
**Diagnostic livré le 2026-10-25 (`CRM-111` T1 bis, décision 689)** : la sortie de la remontée et du seed est gardée dans
`/tmp/p2enjoy-crm-reconstruction.log` (`RECONSTRUCTION_JOURNAL`), et ses quinze dernières lignes sont citées dans le
motif d'un échec ; `scripts/verify-reconstruction.sh` le constate (28/28). La même session avait vu l'échec une fois,
dans `verify-authz.sh`, sans pouvoir le reproduire. **Reste ouverte** pour sa cause : la prochaine occurrence la
nommera.
**Occurrence du 2026-10-25, 16:13 UTC, et son motif enfin cité** (session de `CRM-115` T2, `scripts/verify-session-sso.sh`
dans la série) : le seed de la reconstruction échoue sur « lecture de l'appartenance de admin@p2enjoy.test : code HTTP
404, attendu 200 », et la réponse est une **page HTML de Next.js** (`<!DOCTYPE html>… fetchPriority`) — celle de Studio,
non une réponse de Kong ou de PostgREST. **Lecture non vérifiée** : Kong, conservé par la reconstruction
(`docs/SPEC-test-harness.md` §3.6), garde en cache l'adresse de `rest` ; les conteneurs recréés reçoivent de nouvelles
adresses, et celle de l'ancien `rest` a pu échoir à `studio`. Les onze autres reconstructions du même passage ont réussi.
**Issue proposée** : mesurer l'adresse que Kong résout pour `rest` juste après une reconstruction ; si elle est
périmée, recréer Kong avec les services qu'elle recrée, ou réduire le cache DNS de Kong (`KONG_DNS_STALE_TTL`).
**Diagnostic du 2026-11-26 — Lot G, `p2enjoy-crm-dd`.** La page HTML de Next.js est celle de **Studio, servie par le catch-all de Kong** quand `/rest/v1/` n'est pas encore servi : mesuré le 2026-11-25 sur une reconstruction (`INC-366`, le port 8000 est bien le Kong de ce checkout) ; c'est la signature de l'occurrence du 2026-10-25. **Atténuée par `INC-366` a** : la reconstruction attend 90 s qu'une route REST réponde en JSON, rejoue le seed une fois après 20 s, et écrit « BASE NON SEEDÉE » si les deux essais échouent. **Ce qui reste à prouver** : que la fréquence tombe — **une preuve de reconstructions enchaînées sous verrou** (au moins douze, la fréquence de l'occurrence), consignée avec son compte ; non reproduite à ce jour, donc non close.
**Cas voisin, relevé le 2026-11-28 par la session de livraison (`/var/tmp/p2enjoy-crm-livraison/rundev.log`), instruit par `p2enjoy-crm-dd` — NON de la même famille.** `./runDev.sh` lancé sur la pile dégradée par le redémarrage de la machine du 2026-11-26 : `db` (Starting → Started → **Healthy**), puis « `Container p2enjoy-crm-storage-1 Error dependency storage failed to start` », « `migrations-runner-1 not started: condition "service_healthy" of service "storage" not met` » et « `dependency failed to start: container p2enjoy-crm-storage-1 is unhealthy` ». **Mécanisme** : `storage` était déjà « Running » mais restait **`unhealthy`** de la panne de sa base ; `docker compose up --wait` ne recrée pas un service dont la configuration n'a pas changé et **échoue sur-le-champ** devant une dépendance `unhealthy`, au lieu d'attendre son retour à la santé — alors que `db`, elle, était revenue saine. Ce n'est ni le catch-all de Kong (`INC-298`, `INC-366`) ni le délai de reprise du worker (`INC-312`). **Atténué par `INC-375` (décision 1011)** : sans redémarrage automatique, au démarrage de la machine tout est arrêté ; `./runDev.sh` repart d'un état propre, `storage` démarre après `db` (état « starting », pas « unhealthy »). **Non traité, et non reproduit** : une pile *partiellement* levée dont un service est resté `unhealthy` (une base arrêtée à la main, un crash) ferait échouer `./runDev.sh` de la même façon ; la parade serait de relancer d'abord la base, d'attendre sa santé, puis de redémarrer les dépendants malsains. **Pas de code sans mesure** : à reprendre si l'occurrence revient hors du cas du redémarrage de la machine.
**Le défaut d'origine, toujours présent, relevé le 2026-11-28 (Lot G)** : `verify-copie-workflow.sh --rapide` a vu son seed rejoué (section 5) échouer **une fois** — rejoué à la main ensuite, il passe (code 0) — et **sa sortie était jetée** : huit harnais écrivent `supabase/seed/apply-seed.sh >/dev/null 2>&1 || fail "le seed a échoué"` (`verify-catalogue`, `-cards`, `-channels`, `-copie-workflow` ×2, `-droits-fins`, `-coherence-workflow` ×3, `-workflows`). `INC-298` demandait de garder la sortie et de la citer ; seule la reconstruction l'a reçu (`INC-366`). **Correction** : ces sites gardent la sortie du seed dans `$P2ENJOY_TMP/p2enjoy-seed-rejeu.log` et citent ses dernières lignes à l'échec ; un contrôle de sources (`seed-rejeu.test.ts`) refuse la forme `>/dev/null 2>&1 || fail`. `docs/SPEC-test-harness.md` §3.20 (f).
**Occurrence du 2026-11-28 (22:58 CET), la première dont le message se lit — rejeu de `verify-channels.sh --rapide`, sa reconstruction** : le **premier** essai du seed reçoit, à l'étape « 1. Espace de travail », « `code HTTP 404, attendu 200 201` » avec la **page HTML de Studio** ; le **second** (après 20 s) passe l'étape 1 puis reçoit la même page à l'étape 2 (« attente de admin@p2enjoy.test ») ; la reconstruction rend « BASE NON SEEDÉE » — la base reste migrée, **vide** (1 espace, 0 profil), et le harnais suivant (`verify-coherence-workflow.sh`) ne peut plus se connecter. **Mesuré dans le journal d'accès de Kong** (`docker logs`) : des `404` de **6 972 octets** (la page de Studio) sur `/rest/v1/*` pendant **plus de 31 secondes** à partir de 21:58:21 UTC, **y compris pour `mail-sync`** (172.19.0.18) — pas seulement pour le seed ; l'attente d'`INC-366` (route REST en JSON) avait pourtant réussi avant le premier essai : **elle ne suffit pas**. **Ce que la mesure écarte et ce qu'elle laisse** : Kong porte déjà `KONG_DNS_VALID_TTL: 5` et `KONG_DNS_NOT_FOUND_TTL: 1` — l'hypothèse du cache DNS périmé de longue durée ne tient pas ; au reseed qui a suivi (21:59-22:01 UTC), un `GET /rest/v1/workspaces` rendait du JSON **pendant que le `POST` du seed recevait la page de Studio** (dépendance à la requête, au processus de Kong, ou au moment) ; soixante `POST` espacés de 250 ms, trois minutes plus tard, rendent tous du JSON. **Non expliqué** : pourquoi le routeur de Kong renvoie sa route par défaut (Studio) pour `/rest/v1/*`. **Plan (mesure avant correction, §18)** : une sonde jouée **pendant** des reconstructions enchaînées (au moins douze) consigne, toutes les 200 ms, le statut et la taille de `GET` et `POST` sur `/rest/v1/`, l'adresse que Docker donne à `rest`, et le journal d'erreurs de Kong ; la corrélation dira si la fenêtre suit la recréation de `rest`, un rechargement du routeur ou autre chose. **Mesure jouée le 2026-11-29 (Lot G)** : `scripts/sonde-reconstruction.sh` pendant **douze reconstructions enchaînées** sous verrou (deux séries de six). **Résultats** : douze réussites (177 à 235 s) ; **5 958 échantillons, aucune réponse HTML de Studio**, aucun `GET` en JSON pendant qu'un `POST` échoue ; **une seule fenêtre par reconstruction, de 31 s environ** (30,9 à 32,1 s), pendant laquelle `/rest/v1/` ne répond pas (`000` — Kong attend un amont absent — ou `502`) et où `rest`, `storage`, `realtime` et `studio` n'ont pas d'adresse : **c'est la recréation des services, attendue**, que l'attente d'`INC-366` couvre. **Ce que cela établit** : le 404 HTML de Studio de l'occurrence du 2026-11-28 (22:58 CET) **n'est pas reproduit** — douze passages propres ne le prouvent pas absent (si la fréquence est d'une sur douze, la probabilité de douze propres est d'environ un tiers). **Ce qui diffère entre l'occurrence et la mesure** (hypothèses, non vérifiées) : Kong tournait depuis **trois heures** à l'occurrence (la pile a été recréée en entier à la livraison suivante, l'adresse du réseau est passée de `172.19.0.x` à `172.18.0.x`) ; d'autres clients (`mail-sync`, un harnais) frappaient la pile au même moment. **Statut : ouverte (Lot G), cause non établie, non reproduite** ; la sonde est livrée (`docs/SPEC-test-harness.md` §3.20 (e)) : à la prochaine occurrence, la jouer pendant une série, lire `docker logs` de Kong et l'allocation des adresses du réseau ; la lecture des messages du seed est déjà acquise (§3.20 (f). **Aucun correctif sans mesure (§18)** : l'attente sensible à la méthode (`GET` et `POST`) reste une parade possible, non posée. **Fait le 2026-11-28 (§3.20 f)** : sept harnais gardent la sortie du seed rejoué et en citent la fin à l'échec (`verify-catalogue`, `-cards`, `-channels`, `-copie-workflow` ×2, `-droits-fins`, `-coherence-workflow` ×3, `-workflows`) ; contrôle de sources `seed-rejeu.test.ts` — ROUGE avant (sept harnais nommés), vert après (88 tests des gardes) ; fragment réel éprouvé avec un faux seed qui échoue (la citation lit « ERREUR … HTTP 404 », couleurs retirées) ; `verify-catalogue.sh` et `verify-channels.sh` rejoués verts avec ce code.

**Occurrence du 2026-11-29 (16:33 CET), campagne de la session de livraison — `verify-droits-fins.sh`, la reconstruction de sa section 3** (`/var/tmp/p2enjoy-crm-livraison/camp-droitsfins.log`, `/tmp/p2enjoy-crm/0/reconstruction.log`) : **même signature que celle du 28/11**. Le **premier** essai du seed reçoit, à l'étape « 1. Espace de travail », « `code HTTP 404, attendu 200 201` » avec la page HTML de Next.js ; le **second** (20 s plus tard) **réussit l'étape 1** puis reçoit la même page à l'étape 2 (« lecture de l'appartenance de admin@p2enjoy.test : code HTTP 404 ») ; « BASE NON SEEDÉE » ; `verify-harness.sh` s'arrête sur « seed non appliqué ». **L'attente d'`INC-366` avait réussi** (aucun message « ne sert pas encore ») ; Kong avait été **gardé** par la reconstruction (« `kong-1 Running` ») ; il était **âgé de 1 h 40** (recréé par le reset de 14:53) après 1 h 30 d'E2E. **Perdus** : les journaux de Kong et les événements Docker de la fenêtre — le `resetMe` suivant (16:35) a recréé toute la pile, et l'historique d'événements de Docker ne remonte pas si loin ; d'où la **veille passive** posée le 2026-11-29 (`/var/tmp/p2enjoy-crm-dd/inc298/veille.sh`, lecture seule).
**Lecture corrigée — décision 1062, 2026-11-29, par les sources seules, rien de mesuré** :
1. **Le libellé « catch-all de Kong » (diagnostic du 2026-11-26, `INC-366`) est faux.** `supabase/docker/volumes/api/kong.yml` ne déclare que neuf services, tous nommés ; il n'y a **aucune route vers Studio** ni route fourre-tout (« Studio est joint directement sur son propre port », `docker-compose.yml`), et une route non appariée rend du JSON (« no Route matched »), jamais une page Next.js. La page de Studio sur `/rest/v1/*` ne peut venir que d'un endroit : `http://rest:3000/` a été joint à **l'adresse du conteneur `studio`**, qui écoute **sur le même port 3000** que PostgREST — ce qui explique une page 404 plutôt qu'un refus de connexion.
2. **La reconstruction garde Kong et recrée `rest` ET `studio`** (`RECONSTRUCTION_SERVICES`) : Docker leur redonne des adresses dans l'ordre de leur démarrage (`studio` tôt, `rest` après le `migrations-runner`), qui se permutent d'une reconstruction à l'autre — d'où « une fois sur douze ».
3. **Ce que les deux occurrences établissent ensemble** : fenêtre **> 31 s** pour **tous** les clients (`mail-sync` compris) ; un `GET` en JSON **pendant** qu'un `POST` reçoit la page de Studio (la cible dépend de la connexion ou du processus) ; **douze** reconstructions enchaînées avec un Kong jeune : **rien** ; Kong **ancien** dans les deux occurrences. Le TTL DNS de Kong (5 s + 4 s de péremption) n'explique pas > 31 s ; Kong compte 16 workers en développement.
4. **Hypothèses, non mesurées** : H1 — au moins un worker garde l'ancienne adresse de `rest`, reprise par `studio` ; H2 — l'état fautif naît de l'âge ou du trafic de Kong, indépendamment de la permutation ; H0 — rien ne reproduit. **La sonde d'`INC-366` est insuffisante par construction** : un `GET` une fois, sur une connexion qui tombe sur un worker, ne dit rien des `POST` suivants.
**Exposition en production (lecture de sources, 2026-11-29 ; à la demande de la session de livraison)** :
- **(a) Configuration** : `kong` est défini une fois (`docker-compose.yml`), hérité par la production : mêmes `KONG_DNS_ORDER LAST,A,CNAME`, `DNS_VALID_TTL 5`, `DNS_NOT_FOUND_TTL 1`, `ROUTER_FLAVOR expressions`, mêmes amonts **par nom** (`rest:3000` pour trois routes, `functions:9000`, `realtime-dev.realtime:4000`, `storage:5000`). **Une différence** : la cellule pose `KONG_NGINX_WORKER_PROCESSES: "1"` (`docker-compose.spark.yml`) — **un seul worker**, contre seize : le mode « deux requêtes voisines, deux workers, deux cibles » n'y existe pas ; reste « le worker unique garde l'ancienne adresse ».
- **(b) Gestes qui recréent un amont derrière un Kong vivant** (`docs/PROD_MIGRATIONS.md`) : `up -d --force-recreate --no-deps --wait functions` (récurrent), `… rest` (2026-11-25, `INC-277`), `./runProd.sh --spark` (recrée **en vague** ce dont la définition change : `realtime`, `storage`, `minio`…). `mcp` et `mail-sync` **ne sont pas** des amonts de Kong (Caddy aiguille l'hôte du connecteur vers `mcp` ; `functions` joint `mail-sync` par son nom, hors Kong). Kong n'est recréé que quand son label de révision change.
- **(c) Ce qu'un client aurait pu voir** : une réponse **d'un autre service** exige qu'un conteneur écoutant sur le **même port** que l'amont recréé reprenne son adresse ; sinon refus de connexion (`502`/`503`, la famille d'`INC-299`). Ports de la cellule : `rest` 3000 (Studio n'existe pas en production), `realtime` 4000, `storage` 5000, `mail-sync` et `mcp` 8080, `clamav` 3310, **`functions` 9000 = `minio` 9000**. La seule collision réelle est `functions` ↔ `minio` : Kong enverrait `/functions/v1/*` à MinIO, qui répondrait une erreur S3 en XML — aucune politique anonyme n'est posée (pas de `mc anonymous`), donc **aucune donnée servie** ; le jeton de l'appelant (`Authorization`, `apikey`) serait transmis à MinIO, service interne du même réseau. Il faut en outre que `functions` **et** `minio` soient recréés dans la **même vague** ; un `--no-deps` sur un seul conteneur lui rend très probablement sa propre adresse (la seule libre) — **lecture de l'allocateur de Docker, non mesurée** (spécification §3.25, point 3). **Durée** : en théorie ≈ 9 s, **mesurée > 31 s** en développement ; le Kong de la cellule est le plus ancien de tous : **durée inconnue**.
- **Conclusion provisoire** : exposition réelle en nature mais étroite — une erreur transitoire (`502` ou XML S3) sur `/functions/v1/` ou `/rest/v1/` après une recréation d'amont en vague, **aucune fuite de données identifiée**. Une parade peu coûteuse existe (recréer Kong avec les amonts recréés en vague) : c'est **un geste de production, donc l'arbitrage du responsable** (CLAUDE.md §9), non une décision de session. **Vérification en lecture seule proposée à la session de livraison** : le journal d'accès de `p2enjoy-kong` autour des recréations d'amont du 25/11, du 28/11 et du 29/11, à la recherche de réponses de statut ou de taille anormaux sur `/rest/v1/` et `/functions/v1/` — non faite par cette session.
**Mesure en production, lecture seule, relevée par la session de livraison le 2026-11-29 (rapportée par message, NON rejouée par cette session)** : le journal d'accès de `p2enjoy-kong` — **730 451 lignes**, Kong de la cellule en service **depuis le 2026-10-31, sans redémarrage** (quatre semaines, **un seul worker**). **Aucune page de Studio, aucun 404 de 6 972 octets** ; un seul 404 sur `/rest/v1` ou `/functions/v1` (un `rpc` absent le 2026-11-01, sans rapport) ; **aucun 500** sur `/functions/v1` ; 5xx sur `/rest|functions/v1` : 7 × `502` le 2026-11-09 vers 13 h UTC, 1 × `502` le 2026-11-24 vers 09 h, 3 × `503` le 2026-11-25 vers 07 h — **aucun ne coïncide avec une recréation d'amont** (la famille d'`INC-299`, non de celle-ci). **Autour des recréations** : 2026-11-28 19:05-19:09 UTC (`functions`) : 102 × `200` et 1 × `401` ; 2026-11-25 21:20-21:39 (`rest`) : 409 × `200` et 20 × `204` ; 2026-11-29 01:33-01:39 : 141 × `200`. **Ce que cela établit** : aucune trace, en production, d'une réponse d'un autre service après une recréation d'amont, même avec un Kong de quatre semaines à un seul worker. **Ce que cela n'établit pas** : que l'hypothèse H1 est fausse — les recréations de `functions` et de `rest` étaient des recréations d'**un seul** conteneur (`--no-deps`), qui rendent très probablement son adresse à ce conteneur : la **permutation** que l'hypothèse exige n'a probablement jamais eu lieu en production ; la mesure de l'allocateur (§3.25, point 3) tranchera.
**Veille passive du 2026-11-29, 15:38 → 17:37 UTC (lecture seule, hors arbre ; décision 1063)** — pendant le rejeu `tri3` de la session de livraison, sans la moindre requête à Kong de la part de cette session : événements Docker, adresses du réseau aux démarrages de `rest`, `studio` et `kong`, journal du Kong courant (`/var/tmp/p2enjoy-crm-dd/inc298/veille/`, copie hors dépôt, volatile). **Kong** : un seul conteneur (3.9.1), recréé à 15:35:46 UTC par le reset de `tri3`, donc **âgé de 20 minutes à 2 heures** pendant la veille ; **98 291 requêtes sur `/rest/v1/`** depuis son démarrage, **aucune page HTML** (le plus gros `404` pèse 360 octets, du JSON de PostgREST) ; l'alerte posée (un `404` de plus de mille octets sur `/rest/v1/`) n'a jamais sonné. **Vingt recréations conjointes de `rest` et de `studio`** (dix-neuf cycles de la campagne, plus la reconstruction de sortie de 17:35) : **`rest` a reçu `172.18.0.16` vingt fois sur vingt** ; `kong` est resté à `.15` ; `studio` a pris `.10`, `.11`, `.12` ou `.14`, **jamais `.16`**. `studio` démarre avant `rest` dans les vingt cas (`rest` attend la fin de `migrations-runner`), et l'ordre des adresses suit l'ordre des démarrages (lecture des tables d'adresses, non mesurée comme telle) : `rest`, dernier, retrouve la dernière adresse libre. **La condition de la page de Studio — l'ancienne adresse de `rest` tenue par un conteneur qui écoute lui aussi sur 3000 — n'a donc pas été remplie une seule fois en vingt cycles** : il n'a pas manqué à Kong de perdre une adresse, c'est le cycle ordinaire qui ne permute pas `rest`.

**Ce que la même veille établit sur d'autres amonts : le mécanisme de l'adresse périmée existe (lecture rectifiée par la décision 1064, plus bas).** Le journal d'erreurs de Kong porte **douze épisodes** de « `connect() failed (111: Connection refused) while connecting to upstream` » vers l'**ancienne** adresse d'un amont recréé : dix sur `storage` (`:5000`, des `POST /storage/v1/object/mail-outbound-attachments/…`), deux sur `realtime` (`:4000`, le websocket). Pour `storage`, l'adresse refusée est **celle qu'il tenait avant sa recréation** dans les dix cas :

| Recréation de `storage` (UTC) | Ancienne → nouvelle adresse | Première erreur | Dernière erreur | Refus | Workers en erreur |
|---|---|---|---|---|---|
| 15:55:17 | .14 → .11 | +40 s | +112 s | 25 | 16 sur 16 |
| 16:00:19 | .11 → .10 | +40 s | +112 s | 25 | 16 sur 16 |
| 16:07:45 | .10 → .9 | +40 s | +147 s | 27 | 16 sur 16 |
| 16:18:22 | .9 → .10 | +40 s | +108 s | 27 | 16 sur 16 |
| 16:27:18 | .10 → .12 | +40 s | +475 s (chaînée avec la suivante) | 51 | 16 sur 16 |
| 16:30:18 | .12 → .10 | +41 s | +115 s | 28 | 16 sur 16 |
| 16:39:18 | .11 → .10 | +41 s | +114 s | 20 | 16 sur 16 |
| 16:52:26 | .10 → .11 | +39 s | +108 s | 27 | 16 sur 16 |
| 17:02:18 | .11 → .10 | +40 s | +112 s | 27 | 16 sur 16 |
| 17:09:18 | .10 → .11 | +40 s | +112 s | 25 | 16 sur 16 |

Les deux épisodes de `realtime` (16:43:03 → 16:43:30 et 17:22:31 → 17:28:05, 24 refus chacun, **12 workers sur 16**) ne se datent pas par rapport à la recréation : la requête qui les déclenche arrive plus tard. **Lecture** (les bornes sont des **minima** : une erreur n'est journalisée que si une requête arrive) : (1) **chacun de ses seize workers** envoie sa première requête après la recréation à l'**ancienne** adresse — la dernière à +112 s, et **39 minutes** d'attente, huit recréations comprises, sont observées pour `realtime` (lecture rectifiée par la décision 1064 : ce n'est pas une fenêtre continue d'erreurs), bien au-delà de ce que ses réglages autorisent (`KONG_DNS_VALID_TTL` 5 s, plus une péremption par défaut de 4 s) — c'est le mécanisme de l'**H1**, observé pour la première fois ; (2) **l'âge de Kong n'est pas nécessaire** : le premier épisode survient quand Kong a vingt minutes (**H2 n'est pas une condition nécessaire** ; elle pourrait encore aggraver) ; (3) l'erreur est un **refus** (111), non un délai dépassé : l'adresse périmée est tenue par un conteneur vivant qui n'écoute pas sur ce port (déduction : une adresse inoccupée donnerait « pas de route » ou un délai) — si ce conteneur écoutait sur le même port, ce serait une réponse, donc, pour `rest` et `studio` (tous deux sur 3000), la page de Studio ; (4) un état **par worker** explique qu'un `GET` rende du JSON pendant qu'un `POST` reçoit la page (28/11) : deux connexions tombent sur deux workers — **cohérent, non prouvé** ; (5) la sonde d'`INC-366` ne voit rien de cela : une requête, une fois, sur `rest` seul — donc un worker sur seize, qui peut être l'un des déjà rafraîchis, alors que les seize workers portent l'ancienne adresse de `storage` après chaque recréation (dix cycles sur vingt le montrent ; l'état n'est journalisé que lorsqu'une requête y tombe). **Non établi** : pourquoi la fenêtre dure plus que les TTL configurés ; pourquoi `rest` et `studio` ont permuté lors des **deux** occurrences (les événements Docker de ces cycles sont perdus) ; la durée réelle des fenêtres (bornes inférieures seulement).

**Rectification de la lecture de la veille — décision 1064, même jour.** Une seconde lecture du même journal, **par worker**, corrige l'interprétation ci-dessus (les faits des tableaux tiennent) : (a) dans les **douze** épisodes, **chaque worker échoue une seule fois** — une requête, une ou deux tentatives dans la **même seconde** (`storage` : 16 requêtes distinctes sur 16 workers, 20 à 28 tentatives ; `realtime` : 12 sur 12, 24 tentatives ; durée d'erreurs sur un même worker : 0 s, sauf l'épisode chaîné de 16:27, deux recréations successives) ; les « 70 à 110 s » sont l'**étalement des premières requêtes** des workers (le trafic du harnais), non une durée d'erreur continue ; (b) **aucun client n'a rien vu** : le journal d'accès de Kong ne compte **aucun 502** sur `/storage/v1/` (25 035 réponses 200, 213 réponses 400) ni sur `/realtime/v1/` (867 réponses 101) ; le `POST` de 15:55:57 vers `mail-outbound-attachments`, deux refus au journal d'erreurs, rend **200** — Kong rejoue la requête vers la bonne adresse, et l'échec semble purger l'état périmé du worker (lecture, non mesurée) ; (c) l'état périmé **n'expire pas avec le temps** : à 17:22:31, la première requête de `realtime` de ses douze workers depuis 16:43 (aucun accès `realtime` entre 16:44 et 17:22) va à `.11`, **l'adresse que `realtime` tenait à 16:43** et qui est celle de `storage` à 17:22 — **39 minutes** après leur dernière lecture, **huit recréations** de `realtime` plus tard (16:43, 16:48, 16:52, 16:56, 16:59, 17:02, 17:05, 17:09) ; (d) pour `rest` et `studio`, deux écouteurs du port 3000, la connexion à l'ancienne adresse **réussit** sur le mauvais service : pas de refus, donc pas de reprise — c'est la **page de Studio**, rendue au client. **Ce que cela explique** (cohérence, non preuve) : « premier essai en page HTML, second essai qui passe l'étape 1 puis reçoit la page à l'étape 2 » (chaque worker sert une fois l'ancienne adresse puis est à jour ; la requête suivante tombe sur un autre worker, encore périmé) ; l'**insuffisance de la sonde d'`INC-366`** (une requête, sur un worker peut-être déjà rafraîchi) ; un `GET` en JSON pendant qu'un `POST` reçoit la page (deux workers) ; trois minutes plus tard, tout en JSON. **Ce que la mesure doit trancher** (`docs/SPEC-test-harness.md` §3.25, étape 7) : **H1a** — l'ancienne adresse n'est servie **qu'une fois par worker** (au plus seize pages de Studio après une permutation, puis du JSON) ; ou **H1b** — un état périmé que seul un **échec de connexion** purge, et que la page de Studio, réponse valide, **ne purge pas** (la page persiste). La lecture du 28/11 (« plus de 31 secondes », tous clients) ne donne pas le **nombre** de pages : H1a l'explique si le trafic de ce moment était clairsemé. **Exposition en production** : la cellule fait tourner **un seul worker** (`KONG_NGINX_WORKER_PROCESSES: "1"`) ; sous H1a, une recréation qui permute des adresses n'y produirait **qu'une** réponse erronée, et seulement si l'ancienne adresse est tenue par un écouteur du même port (lecture ; la mesure de production de la session de livraison, 730 451 lignes, ne montre aucune réponse étrangère). **Erreur de cette session, rectifiée** : un premier message à la session de livraison laissait croire que des tests de `storage` avaient pu échouer dans ces fenêtres ; le journal d'accès dit que non.

**Cause établie le 2026-11-29 (décision 1067) — troisième occurrence, 21:12 CET, `verify-droits-fins.sh` de la campagne de livraison (lecture seule, aucun geste sur la pile).** *Faits relevés.* (1) Le journal de remontée de la reconstruction (`reconstruction.log`, copie hors dépôt : `/var/tmp/p2enjoy-crm-dd/inc298/repro2/`) montre « `Container p2enjoy-crm-webapp-1 Recreate` / `Recreated` / `Starting` ». `webapp` n'appartient pas à `RECONSTRUCTION_SERVICES` : une remontée ordinaire ne le recrée **jamais** — les vingt-six remontées de la veille n'ont qu'**un** `destroy` de `webapp`, celui d'un reset complet (18:18 UTC). (2) `verify-scripts.sh` §7 (« build sans cache », `docker compose build`) **reconstruit `p2enjoy-crm-webapp:latest`** : l'image est datée **21:11:59 CET**, pendant ce harnais (21:10:43 → 21:12:09) ; le `up -d --wait` suivant — la première remontée de `verify-droits-fins.sh` (son verrou de reconstruction est daté 21:12:30) — trouve un conteneur sur un autre identifiant d'image et le recrée. (3) Dans le journal, `webapp` démarre **avant** `storage`, `realtime`, `meta` et `studio` (Kong et `functions`, dont il dépend, sont déjà sains : il n'attend rien) : il prend une adresse libre de la bande basse au lieu de son ancienne `.17`, et **tout ce qui démarre après glisse d'un cran** — `studio` prend `.16`, l'ancienne adresse de `rest`, et `rest`, qui démarre le dernier, prend `.17`. *Modèle de l'allocateur* (réseau Docker privé du même démon, conteneurs jetables, l'ordre de démarrage du journal ; `/var/tmp/p2enjoy-crm-dd/inc298/alloc/sim.sh`, hors dépôt, résultat dans `sim-resultat.txt`) : **sans** recréation de `webapp`, `studio` `.14` et `rest` `.16` — ce que donnent les vingt-six relevés de la veille — ; **avec**, `studio` `.16` et `rest` `.17`. Les workers de Kong qui tiennent `rest` = `.16` servent alors **la page de Studio** (404 HTML) : la création de l'espace, puis le profil de `admin`, comme au journal du seed, et `verify-harness.sh`, qui suit, trouve une base migrée **vide**. *Ce qui est établi, et ce qui ne l'est pas.* Le déclencheur (journal + horodatage de l'image) et le mécanisme d'allocation (modèle) sont établis ; **la permutation elle-même n'a pas été relevée sur la vraie pile** — ma veille s'est arrêtée à 19:38 UTC (quatre heures depuis 15:38), avant 20:12, et les événements Docker de 20:12 sont perdus depuis le reset du tri suivant. *Les autres occurrences.* Celle du 2026-11-29 16:33 CET suit le même enchaînement (`verify-scripts.sh` vers 16:31 CET, puis la reconstruction de `verify-droits-fins.sh`) : **lecture cohérente, journaux perdus, non prouvée** ; celle du 2026-11-28 22:58 CET (`verify-channels.sh --rapide`) : **déclencheur non retrouvé** — aucune reconstruction d'image n'est consignée —, elle reste **non expliquée**. *Pourquoi vingt cycles ordinaires ne l'ont jamais montré* : aucun ne recréait `webapp`. *Autres façons de permuter, mesurées sur un projet Compose jetable* (`/var/tmp/p2enjoy-crm-dd/inc298/alloc/compose-sim/`, hors dépôt, aucun conteneur du projet) : recréer **un seul** service (`up -d --force-recreate --no-deps`) lui **rend sa propre adresse** quand aucune adresse plus basse n'est libre ; s'il en existe une (un service retiré, arrêté), il y entre et libère la sienne, que le **service recréé ensuite** peut prendre ; recréer **plusieurs** services dans le même `up` **permute** leurs adresses de façon non déterministe (trois services, huit remontées : cinq changent). Conséquence : retirer le déclencheur de `webapp` ne ferme pas la classe, une garde sur Kong reste nécessaire. *Production* (lecture des sources et des mesures ci-dessus ; aucune opération, aucune écriture) : la production n'a **pas** ce déclencheur — la webapp y est servie par Caddy depuis `webapp/dist`, il n'existe pas de conteneur `webapp` — et Kong n'a que `rest:3000`, `functions:9000`, `realtime:4000` et `storage:5000` pour amonts (`supabase/docker/volumes/api/kong.yml`) ; `mcp` (8080) n'y a aucune route. Une recréation d'**un seul** `functions` ou `mcp` rend sa propre adresse en l'absence de trou plus bas (mesuré sur le projet jeté) ; un trou plus bas, ou la recréation de **plusieurs** services dans la même fenêtre, peut déplacer une adresse ; l'effet ne devient une réponse étrangère que si l'ancienne adresse d'un amont de Kong passe à un écouteur du **même port** — `functions` (9000) et `minio` (9000) sont la seule paire que j'aie relevée —, sinon Kong reçoit un refus et rejoue ; avec un seul worker, une réponse au plus, sous H1a (§3.25 étape 7). Un rechargement de Kong après une fenêtre qui recrée plusieurs services est un **arbitrage du responsable** (CLAUDE.md §9), non posé ici. **Correction** : spécifiée avant le code, `docs/SPEC-test-harness.md` §3.25 (étapes 8 et 9, décision 1067), à jouer **après la livraison**, sous verrou court, avec son rouge d'abord.

**Correction (a) faite et prouvée le 2026-11-29 (décision 1074)** : `docker compose up -d --wait --no-recreate` dans la remontée de `scripts/lib/reconstruction.sh` — la reconstruction ne CRÉE que ce qu'elle a retiré (`RECONSTRUCTION_SERVICES`) et ne recrée plus `webapp`, Kong, ni aucun service conservé, ce que sa spécification (§3.6) disait déjà. **Rouge, joué sur la vraie pile avant la correction** (`scripts/verify-reconstruction.sh`, section 3 ter, remontée sans l'option) : le journal de la remontée porte « `Container p2enjoy-crm-webapp-1 Recreate` » et la section 3 « `p2enjoy-crm-webapp-1` a été recréé » — **ECHEC** ; `rest` passe de `172.18.0.16` à `172.18.0.17` — **ECHEC** (le glissement des adresses) ; `studio` est à `.14`, et les 200 requêtes à connexion neuve sur `/rest/v1/` ne rendent que du JSON : **la page de Studio n'a pas été servie cette fois-là** — l'ancienne adresse de `rest` est allée à un autre écouteur que `studio` (refus de connexion, Kong rejoue), et la page n'apparaît que si `studio` démarre le dernier de la bande, ce qu'une course de démarrage décide (`studio` varie de `.10` à `.14` dans les relevés de la veille) ; **39 contrôles, 4 en échec**. Le garde de sources `webapp/src/lib/remontee-sans-recreation.test.ts` rougit aussi : « la pile entière est remontée sans --no-recreate », `scripts/lib/reconstruction.sh:143`. **Vert après la correction** : `scripts/verify-reconstruction.sh` entier — **39 contrôles, aucune anomalie** : l'image de `webapp` est reconstruite avant la remontée (identifiant changé, contenu identique), la remontée se termine en 0, son journal ne recrée pas `webapp`, `rest` garde son adresse, 200 requêtes à connexion neuve ne rendent que du JSON, l'étiquette de l'image est rendue à son identifiant d'origine, `verify-seed.sh` 52 contrôles ; le garde de sources vert (4 tests), avec `scripts-bornes.test.ts`, `seed-rejeu.test.ts` et `jetons-harnais.test.ts` (88 tests). **Une leçon de l'essai, consignée** : déplacer l'étiquette d'une image la laisse sans nom, et le magasin d'images **l'a supprimée** (l'identifiant d'origine avait disparu) ; le harnais garde donc l'image d'origine sous un NOM pendant l'essai et la rend à l'étiquette à la sortie, quoi qu'il arrive. Après le rouge, la pile a été rendue par `./resetMe.sh --yes` ; l'image de `webapp` étiquetée porte depuis l'étiquette d'essai `inc298.essai` (contenu identique, aucun effet), jusqu'à la prochaine reconstruction de l'image. **Reste** : (b) la garde sur Kong (rechargement après le `up --wait`, avant la sonde d'`INC-366`), **si et seulement si** l'A/B de `docs/SPEC-test-harness.md` §3.25 étape 5 montre qu'il purge l'état périmé — la recréation de plusieurs services dans un même `up` permute les adresses au hasard (mesuré), ce que (a) ne ferme pas ; l'occurrence du 2026-11-28 reste non expliquée. **Statut : ouverte (Lot G), (a) faite.**

**A/B de l'étape 5 de `docs/SPEC-test-harness.md` §3.25, jouée le 2026-11-30 (décision 1101)** — permutation forcée de l'adresse de `storage`, Kong de 3 h, neuf tours : **bras A (aucun geste) 16 workers sur 16 en échec (32 refus) aux trois tours ; bras B (`kong reload`) et bras C (Kong recréé) aucun, aux trois tours** ; départ sain à chaque tour (zéro refus). H1 est confirmée sur `storage` ; par la règle écrite avant la mesure, **le rechargement de Kong rejoint la reconstruction** (après `up --wait`, avant la sonde d'`INC-366`), test rouge puis vert sur une permutation forcée de `storage`. Reste : ce code, et la page de Studio sur `rest` ↔ `studio` (étapes 7 et 9). Production : arbitrage du responsable, rien fait. **Correction (b) faite et prouvée le 2026-11-30 (décision 1102)** : la reconstruction recharge Kong (`reconstruction_recharger_kong`) après la remontée et avant la sonde d'`INC-366` ; **Preuves (rouge avant, vert après).** (1) *Garde de sources* `webapp/src/lib/remontee-recharge-kong.test.ts` : la remontée de la pile entière, le rechargement de Kong et la sonde d'`INC-366` se suivent dans CET ordre ; **rouge** sur la révision d'avant (« remontée, sonde » : le rechargement manque), **vert** après (5 tests ; avec `remontee-sans-recreation.test.ts` et `harnais-base-connue.test.ts`, 13 verts). (2) *Exécution sur la vraie pile* `scripts/verify-reconstruction.sh --kong-seul`, section 5, sous verrou (`dd-inc298b-garde`) : `storage` change d'adresse (l'ancienne est reprise par un écouteur qui refuse le port 5000), 200 requêtes à connexion neuve 12 s plus tard. **Rouge, bibliothèque d'avant** : départ sain, **SANS rechargement 16 workers sur 16 en échec (32 refus)** — le contrôle a des dents —, « `reconstruction_recharger_kong` n'existe pas » — **11 contrôles, 1 en échec** ; **vert, bibliothèque corrigée** : les mêmes, puis **AVEC le rechargement, 0 refus sur 200 requêtes** (200×200), et la pile rendue saine — **11 contrôles, aucune anomalie**. (3) *Rejeu entier* de `scripts/verify-reconstruction.sh` (sous verrou `dd-inc298b-reconstruction2`) : **45 contrôles, aucune anomalie** — la section 5 jouée EN DERNIER, `storage` rendu à son adresse d'origine. **Un premier rejeu entier avait rougi** — la section jouée AVANT les autres (alors « 0 bis ») : 45 contrôles, 1 en échec, « rest a changé d'adresse : .15 puis .16 — studio est à .15 » à la section 3 ter ; la section avait déplacé `storage` à une adresse haute, laissé un trou, et c'est la seule différence connue avec les passages verts. **Mesuré ensuite** : huit reconstructions (`--sans-seed`), quatre sans perturbation et quatre avec `storage` à `.230`, ont toutes rendu `rest` à `.16` (`studio` et `storage` changent d'adresse d'un tour à l'autre, comme le §3.25 le disait) : le glissement n'a pas été reproduit, **sa cause n'est donc pas démontrée** ; par prudence la section est jouée en dernier et rend `storage` à son adresse d'origine (libre : aucun Kong n'est recréé dans la section). **Restent** : la page de Studio sur une permutation de `rest` avec `studio` (étapes 7 et 9, H1a/H1b), l'occurrence du 2026-11-28 22:58 toujours inexpliquée, et le rejeu long qui dira si le seed cesse d'échouer — la fiche reste ouverte. **Statut : ouverte (Lot G). Le mécanisme de l'adresse périmée est observé sur `storage` et `realtime` (douze épisodes : un échec par worker à sa première requête, masqué au client par la reprise de Kong ; décisions 1063 et 1064) ; la permutation de `rest` avec `studio` a une **cause établie** (décision 1067 : `webapp` recréé par la remontée après la reconstruction de son image par `verify-scripts.sh`, qui décale les adresses ; mécanisme modélisé, non relevé sur la vraie pile ; vingt cycles ordinaires : jamais, aucune recréation de `webapp`) ; correction (a) `up --no-recreate` **faite et prouvée** (décision 1074) ; la garde (b) sur Kong reste à décider par la mesure A/B spécifiée avant tout code (`docs/SPEC-test-harness.md` §3.25, étape 5), à jouer sous verrou court.**

### INC-299 — PostgREST coupe parfois une connexion que Kong réutilise : `502` dans la console, sur des écrans sans rapport

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — infrastructure : correctif livré (Kong ferme une connexion amont inactive à 3 s, `docs/DAT.md` §3.5 bis, `[P]`) ; l'arbitrage du 2026-10-25 (décision 701, option A) demande de mesurer en isolation sur une pile non partagée pour établir si PostgREST ferme sous charge — en attente du constat du responsable en production.

*Relevé le 2026-10-25 par la session planifiée d'INC-292 (décision 686), dans sa campagne d'interface de fin de session.*
**Constat** : trois des six échecs (`corbeille.spec.ts:564`, `liste-cards.spec.ts:470`, `recherche.spec.ts:195`) portent
`502 (Bad Gateway)` dans la console. Kong journalise alors `recv() failed (104: Connection reset by peer)` ou `upstream
prematurely closed connection while reading response header from upstream` sur des requêtes `/rest/v1/*` (`HEAD
/rest/v1/cards`, `GET /rest/v1/workspaces`, `POST /rest/v1/rpc/est_superadmin`…). Rejoués seuls, les trois passent.
**Lecture non vérifiée** : une connexion maintenue par Kong vers PostgREST est fermée par PostgREST au moment où Kong la
réutilise ; une requête non idempotente n'est pas rejouée par Kong. C'étaient les « 4 `502` de la même passerelle »
qu'INC-292 comptait avec ses `503` : la cause est distincte (aucune fonction edge en jeu). **Comportement laissé
inchangé.** **Issue proposée** (`docs/CloudWorker.md` §4.1 bis) : `CRM-001` mesure le délai de maintien des connexions
de PostgREST et celui de Kong vers cet amont (`upstream_keepalive_idle_timeout`), puis aligne le second sous le premier —
un réglage déclaré et prouvé par une boucle de requêtes, pas une relance. **Issue retenue le 2026-10-25 (décision 696)** : la cause est mesurée et reproduite (`docs/DAT.md` §3.5 bis) — Kong garde 60 s une connexion que PostgREST ferme entre 30 et 60 s ; le délai des relais passe à 3 s, Kong et Caddy. **Seconde cause mesurée le même jour (décision 700)** : PostgREST ferme sans l'annoncer la connexion d'un `HEAD`, que nginx remet au pool — 15 erreurs sous une charge de `HEAD` seuls, 0 sous des `GET` seuls ; la webapp cesse de compter par `HEAD`. **Corrigée et prouvée en développement le 2026-10-25** : aucune erreur amont chez Kong sur une campagne d'interface entière, contre 26 avant (`CRM-001`, tranche INC-299 `[P]`). **Statut : close en développement ; le constat en production reste dû** (`docs/PROD_MIGRATIONS.md` §2.21).
**Mesuré après la correction, le 2026-10-25 (session de `CRM-111` T1 bis, décision 694)** : Kong recréé à 08:10 UTC par la
commande Compose complète, `upstream_keepalive_idle_timeout = 3` relu dans `/usr/local/kong/.kong_env`. La campagne
d'interface de 08:19 à 09:15 UTC rend encore deux échecs sur `502 (Bad Gateway)` en console (`contacts-affaire.spec.ts:215`,
`demarrage.spec.ts:423`, verts rejoués seuls), et Kong journalise encore « upstream prematurely closed connection » et
« recv() failed (104: Connection reset by peer) » vers PostgREST à 09:25, 09:26 et 09:28 (`HEAD /rest/v1/cards`, `GET
/rest/v1/workspaces`, `GET /rest/v1/channels`). Le délai de 3 s **réduit sans éteindre** le défaut ; la pile était partagée
avec une autre session pendant la mesure. **Reste ouverte.**
**Arbitrage du responsable, 2026-10-25 (décision 701, option A)** : mesurer en isolation, sur une pile non partagée
(`CRM-115`), pour établir si PostgREST ferme les connexions sous charge.

### INC-300 — `connexion.spec.ts:345` lit le fondu des gestes de modération à mi-transition sous la charge d'une campagne

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session planifiée de `CRM-013` (décision 687), dans sa campagne d'interface de fin de session.*
**Constat** : « l'exploitante du realm entre sans attente… » attend `opacity: 1` sur `actions-moderation` d'un commentaire
et lit `0.112361` puis `0` pendant 5 s (`toHaveCSS`, `connexion.spec.ts:360`). Rejoué seul : vert, puis **3/3** verts avec
`--repeat-each=3` ; vert aussi sur la ligne de base (privilèges d'avant `0104` rendus à la base). Étranger à `CRM-013`, qui
ne touche ni l'interface ni les commentaires. Même famille que les autres captures prises pendant un fondu (le défaut que
le commentaire de la preuve cite pour `commentaires-gestes.spec.ts`). **Comportement laissé inchangé.** **Issue proposée**
(`docs/CloudWorker.md` §4.1 bis) : la preuve survole la carte et attend la fin de la transition avant d'asserter l'opacité
— ce que fait déjà `commentaires-gestes.spec.ts` —, sans temporisation ajoutée. **Statut : ouverte.**

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `connexion.spec.ts` 17/17 passés, puis 51/51 en `--repeat-each=3`. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`connexion.spec.ts` 17/17 puis 51/51 en ×3), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-301 — le fil d'activité nomme une étape par son nœud, et ignore la surcharge que le board affiche

**CLOSE le 2026-10-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session planifiée de `CRM-037` (décision 690), en corrigeant le même défaut sur la fiche.*
**Constat** : `lireEtapesWorkflow` (`webapp/src/lib/timeline.ts`) lit `workflow_steps` sans `label_override`, si bien qu'un
« Étape franchie » vers l'étape `…065` du seed dirait « Réalisation » là où le board et, depuis la décision 690, la fiche
disent « Réalisation en cours ». Son commentaire motive l'omission par « aucune unité n'en fait usage » : **mesuré faux**,
`resoudreEtape` (`board.ts`) et `libelleEtape` (`affaires-figees.ts`) l'emploient. Étranger à `CRM-037` (le fil est
`CRM-044`). **Comportement laissé inchangé.** **Issue proposée** (`docs/CloudWorker.md` §4.1 bis) : le même nom partout —
lire `label_override` et résoudre par `libelleEtape`, avec un test unitaire rouge d'abord et une preuve du fil sur
l'affaire `…0000cc`. **Statut : ouvert.**
**Close le 2026-10-25** (`CRM-044`, tranche INC-301, décision 693) : issue retenue telle que proposée. Unitaires rouges
puis verts ; la preuve du fil se fait sur une affaire d'essai née puis supprimée, `…0000cc` ne pouvant pas revenir à
*Réalisation* (aucune arête n'y ramène) — `e2e/ui/timeline-etape-surchargee.spec.ts`, rouge sans la correction
(« Signature → Réalisation »). Livraison de la webapp due (`docs/PROD_MIGRATIONS.md` §2.20, geste 5).

### INC-302 — `verify-workflows.sh` restaure en réappliquant sa seule migration et laisse une clé étrangère non différable, qui fait rougir `0008_copie_workflow`

**CLOSE le 2026-10-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session planifiée de `CRM-111` T1 bis, étranger à la tranche (le harnais n'est pas l'un des
seize qu'elle réécrit).* **Mesure.** Suite `supabase/tests/0008_copie_workflow.test.sql` **verte**, puis
`scripts/verify-workflows.sh --rapide` (vert, code 0), puis la même suite : **assertion 68 rouge** — « constraint
"workflow_steps_node_id_workspace_id_fkey" is not deferrable » — et un espace `tst-crm031-ws` laissé en base. Reproduit
deux fois dans `scripts/verify-droits-fins.sh --rapide` (section 8, `verify-copie-workflow.sh` rouge juste après
`verify-workflows.sh`), et une fois à la main. **Cause** : sa section « e. Restauration » réapplique sa propre migration,
seule ; une migration ultérieure a rendu la clé différable, et la réapplication isolée la recrée dans sa forme
d'origine — la « liste manuelle » que `docs/SPEC-test-harness.md` §3.5 interdit. **Issue retenue**
(`docs/CloudWorker.md` §4.1 bis) : le harnais restaure par `reconstruire_base_dev` (§3.6), comme les seize de
`CRM-111` T1 bis, et retire son espace d'essai ; correction imputée à `CRM-031`. Comportement laissé inchangé ici ; une
reconstruction a remis la base de développement d'aplomb. **Close le 2026-10-25** dans `CRM-111` T1 bis (son remède est celui de la
tranche) : `verify-workflows.sh` restaure par reconstruction ; 43/43, puis `0008` 69/69.
**Complété le même jour (décision 694)** : la dégradation naît dès la section 2, dont les deux réapplications de `0006`
ramènent aussi l'unicité de `0086` ; le harnais reconstruit derrière elles, et mesure la réparation par le rejeu de la
section 8 avant de reconstruire — reconstruite d'abord, la mesure passait quel que soit le rejeu. 46/46, schéma identique
à la base reconstruite. Les autres harnais qui rejouent une migration : INC-304.

### INC-303 — `verify-harness.sh` attend 3944 assertions pgTAP, la série en rend 3974 depuis la migration `0104`

**CLOSE le 2026-10-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session planifiée de `CRM-084` (décision 692), en rejouant `scripts/verify-harness.sh
--rapide` après avoir révisé son compteur d'interface.* **Constat** : « npm run test:sql vert mais 94 fichiers / 3974
assertions au lieu de 94 / 3944 ». Les trente assertions de `supabase/tests/0094` (`CRM-013`, décision 687) n'ont pas
révisé `ASSERTIONS_ATTENDUES` (ligne 701). Compteur figé dépassé par le produit, famille d'INC-242 et d'INC-297 ; la série
pgTAP elle-même est verte. Étranger à `CRM-084`, qui ne touche aucune suite SQL. **Comportement laissé inchangé.**
**Issue proposée** (`docs/CloudWorker.md` §4.1 bis) : `CRM-013` porte le compteur à 3974 avec son motif, en place, comme
les révisions précédentes. **Statut : CLOSE le 2026-10-25** (décision 699) : compteur porté à 3974, motif écrit en place.

### INC-304 — Douze harnais rejouent une migration isolée sur une base à jour sans reconstruire, et nul ne mesure ce qu'ils laissent

**CLOSE le 2026-11-01** — `CRM-111` T1 ter : la garde d'empreinte est posée dans les dix harnais et dans `verify-droits-fins.sh`, trois résidus corrigés.

*Relevé le 2026-10-25 par la session planifiée de `CRM-111` T1 bis ouverte à 03:11:42 UTC (décision 694), en rejouant
`verify-droits-fins.sh`.* **Constat** : INC-302 (`verify-workflows.sh`) n'est pas un cas isolé dans sa forme — un
harnais qui rejoue un fichier ancien sur une base à jour réécrit ce qu'une migration postérieure a redéfini. Mesuré par
`pg_dump -s` de `public` et `app` avant et après chaque harnais, sur une base reconstruite : `verify-workflows.sh` laissait
trois contraintes ramenées à leur forme d'avant `0085` et `0086` (corrigé, décisions 691 et 694) ; `verify-catalogue.sh`,
`verify-coherence-workflow.sh` et `verify-champs-formulaire.sh` ne laissent **aucun** résidu. **Non mesurés** : les douze
autres harnais qui rejouent une migration sans reconstruire — `analytique`, `armement-sequences`, `mentions`,
`modeles-emails`, `modeles-emails-ecran`, `notifications`, `rendu-modeles-emails`, `scheduler`, `sequences-ecran`,
`sequences-relance`, `signature-identite`, `valeurs-champs`. **Second constat** : la section 8 de `verify-droits-fins.sh`
jette la sortie de ses onze sous-harnais (`>/dev/null 2>&1`) ; son « ECHEC verify-copie-workflow.sh » ne disait rien de la
cause, qu'il a fallu reproduire. **Comportement laissé inchangé.** **Issue proposée** (`docs/CloudWorker.md` §4.1 bis) :
chaque harnais qui rejoue un fichier de migration compare l'empreinte `pg_dump -s` avant et après lui et reconstruit si
elle diffère (`docs/SPEC-test-harness.md` §3.6) ; `verify-droits-fins.sh` garde la sortie de chaque sous-harnais dans un
fichier et en cite la fin sur un échec, comme `reconstruire_base_dev` depuis INC-298. **Statut : close le 2026-11-01**
(`CRM-111` T1 ter) : la garde d'empreinte (`docs/SPEC-test-harness.md` §3.8) est posée dans les dix harnais et dans
`verify-droits-fins.sh` ; trois résidus mesurés et corrigés (`notifications`, `sequences-relance`, `mentions`) ; les
rejeux de migrations anciennes sont remplacés par des dégradations depuis la base (§3.7). Journal : « `CRM-111` T1 ter
— la mesure et les corrections ».
**Arbitrée le 2026-10-25 (décision 701)** : l'issue proposée est retenue ; portée par `CRM-111` T1 ter.
**Un treizième harnais, mesuré le même jour** (session de `CRM-115` T2) : `scripts/verify-plateforme.sh` §5 rejoue
`0089_plateforme.sql` seule pour la dégrader. Ce rejeu **échoue** sur la base actuelle — « cannot change return type
of existing function … plateforme_attentes(uuid) », une migration postérieure ayant changé ses paramètres —, et
`appliquer` jette la sortie : le harnais meurt en code 3, sans bilan. **Et il dégrade la base** : `0089` ne tourne dans
aucune transaction, si bien que les fonctions définies avant l'erreur sont ramenées à leur version d'origine. Mesuré :
`verify-preferences-notifications.sh`, joué juste après dans la série, rendait 2 anomalies ; rejoué sur une base
reconstruite, **62 contrôles, aucune anomalie**. **Même issue** que les douze autres, à laquelle s'ajoute le cas d'un
fichier qui ne se rejoue plus du tout seul : le harnais dégrade alors une copie qui s'applique, ou reconstruit.
*Corrigé depuis pour `verify-plateforme.sh` par la décision 704 (`25a28a7`) : le harnais dégrade et restaure le seul
bloc de fonction visé.*

### INC-305 — `corbeille.spec.ts:609` (le geste au clavier seul) perd le focus une fois sur trois, en fichier complet seulement

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session planifiée de `CRM-001` tranche INC-299 (décision 700), étranger à elle.*
**Mesuré** : `toBeFocused()` échoue sur le scénario « le geste se fait AU CLAVIER SEUL, de la commande au bloc de
succès ». Fichier complet : rouge 2 fois sur 3 avec le changement de la tranche, **rouge 1 fois sur 3 sur sa ligne de
base** (`417eea1`, avant la décision 700) ; scénario isolé (`--repeat-each=6`) : 6 sur 6 vert des deux côtés. Le défaut
est donc préexistant, et tient à l'état que les scénarios précédents du fichier laissent. **Lecture non vérifiée** : le
retour du focus après la confirmation dépend d'un rendu que la charge retarde, comme INC-300. **Comportement laissé
inchangé**, aucune preuve assouplie. **Issue proposée** (`docs/CloudWorker.md` §4.1 bis) : `CRM-077` mesure l'élément
focalisé au moment de l'échec (trace Playwright) et fait attendre la preuve sur l'état qui précède le focus, jamais sur
une temporisation. **Statut : ouverte.**

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — rejoué sous verrou de campagne, en série, sur la pile courante : `corbeille.spec.ts` 26/27 passés (l'échec, `corbeille.spec.ts:173`, est un 503 de transport — voir INC-311), puis 81/81 en `--repeat-each=3`. **Non reproduit.** La cause décrite à la fiche tient à la charge d'une campagne complète, que ce rejeu fichier par fichier n'exerce pas ; la fiche **reste ouverte** jusqu'à ce que la prochaine campagne complète de la session de livraison la rende verte (alors close sur cette preuve), ou rouge (alors la trace est celle de la fiche mère INC-310).

**Close le 2026-11-28 (décision 1015, session 7a).** Non reproduite au rejeu fichier par fichier du 2026-11-26 (`corbeille.spec.ts` 81/81 en ×3), puis **absente de la campagne complète de la révision `c9f4f073`** (session de livraison, base recréée : ui 1391/1394, dont les trois rouges — `couts-budget`, `couts-track`, `etat-messagerie` — étrangers à cette fiche et verts au rejeu seul ; api 1439/1442 ; mail 57/57). La cause décrite tenait à la charge d'une campagne complète, que cette campagne a exercée sans la revoir. **Si elle reparaît**, la trace rejoint la fiche mère INC-310 sans rouvrir celle-ci. **Statut : close.**

### INC-306 — `verify-mail-infra.sh` §6 : deux contrôles du journal de `stalwart-init` rendent un faux verdict

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session interactive de `CRM-115` T2, en rejouant le harnais après la conversion de ses
appelants.* **Constat 1, déterministe** : « le provisionnement a écrit et relu les réglages… » cherche
`réglages IMAP/SMTP et ressource webadmin — relus`, alors que le journal réel porte « réglages IMAP/SMTP, ressource
webadmin, limite d'envoi et exemption de la pile — relus ». Le contrôle est rouge à chaque passage, ligne de base
comprise (version d'avant le changement, rejouée sur la même pile : 91 contrôles, 1 anomalie). **Constat 2,
aléatoire** : `docker logs … | grep -q 'bundle webadmin local — chargé'` sous `set -o pipefail`. `grep -q` sort à la
première correspondance, `docker logs` reçoit `SIGPIPE`, et le tube rend un échec alors que la chaîne est présente.
Mesuré : 19 passages verts sur 20, **dans la forme d'origine comme dans la forme par service** ; c'est le défaut
qu'INC-106 a corrigé dans `verify-mail-sync.sh`. **Comportement laissé inchangé.** **Issue proposée**
(`docs/CloudWorker.md` §4.1 bis) : le premier contrôle cherche le texte que `stalwart/provision.sh` écrit réellement ; le
second lit le journal dans une variable avant de le filtrer, comme INC-106. **Statut : ouverte.**

**CLOSE le 2026-11-25 — INC-306, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`.** Le constat 1 était déjà résolu (le contrôle accepte le texte réel du journal). Le constat 2 : les **quatre** lectures `docker logs … | grep -q` de `verify-mail-infra.sh` — la fiche n'en nommait que deux — lisent désormais le
journal dans une variable, avant de le filtrer. **Plus grave que le faux échec, mesuré** : le contrôle « sans WARN ni ERROR » du journal Stalwart rendait « ok » quand le tube échouait, un SIGPIPE y cachait donc un avertissement. **Preuves** : le SIGPIPE reproduit (141, cinq fois sur cinq, sur un producteur de 3 Mo) ; `scripts-sans-sigpipe.test.ts` (rouge sur les quatre lignes, vert après) ferme la classe sur tous les scripts ;
les trois contrôles du journal d'initialisation rejoués dix fois de suite sur la pile réelle, dix verts ; le journal Stalwart (767 lignes) sans WARN ni ERROR. Le harnais complet `verify-mail-infra.sh` n'a pas été rejoué : il écrit dans la boîte système, et la session de livraison le joue à sa campagne. `docs/SPEC-test-harness.md` §3.13.

### INC-307 — `verify-mcp.sh` construit l'image `crm-mcp:dev` sans le paquet CA, et échoue derrière le proxy TLS

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le même jour, même session.* **Constat** : la section des unitaires lance
`docker build -q --target dev -t crm-mcp:dev mcp`, sortie jetée. Sans le secret `pip_ca`, que `runDev.sh` fournit à la
construction des images de la pile, `pip install` échoue derrière le proxy interposé ; l'image manque, et les
intégrations du harnais tombent (« Unable to find image 'crm-mcp:dev' locally »). Les sessions précédentes ne l'ont
pas vu : l'image était en cache. Construite une fois avec
`--secret id=pip_ca,src=/root/.ccr/ca-bundle.crt`, la construction du harnais réussit sur le cache et le harnais rend
**87 contrôles, aucune anomalie**. **Comportement laissé inchangé.** **Issue proposée** : le harnais passe le secret
`pip_ca` de `PIP_CA_FILE` lorsqu'il est posé, comme `runDev.sh`, et ne jette plus la sortie d'une construction
manquée. **Statut : ouverte.**

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). `scripts/verify-mcp.sh` (lignes 191 à 195) transmet le secret de construction `pip_ca` (`PIP_CA_FILE`, ou `.env`) quand il est posé : décision 704.

### INC-308 — Après un recyclage de la VM, le premier `./runDev.sh` échoue sur une pile revenue à moitié

**CLOSE le 2026-11-28** — cause supprimée par la décision 1011 (INC-375) : en développement aucun service ne redémarre de lui-même, donc plus de pile « revenue à moitié » après un recyclage de la machine.

*Relevé le même jour, même session, VM recyclée deux fois (09:58 et 10:21 UTC), système de fichiers conservé.*
**Constat** : au redémarrage du démon, les conteneurs à politique de redémarrage repartent seuls, mais pas `db`
(politique `no`, sortie 255). `storage` boucle alors sur `getaddrinfo ENOTFOUND db` ; `./runDev.sh` relance `db`,
mais son attente renonce avant que `storage`, puis `rest`, ne se rétablissent (« dependency failed to start: container
… is unhealthy »). Une seconde exécution, puis le seed, rendent une pile saine. **Comportement laissé inchangé.**
**Issue proposée** : `CRM-115` T5, qui traite le recyclage (`docs/SPEC-pile-par-session.md` §8) — reconnaître la pile
revenue à moitié par l'identifiant de démarrage, et la recomposer avant d'attendre sa santé. **Statut : ouverte.**
**Troisième recyclage du jour, mesuré à 20:24 UTC** (VM démarrée depuis 14 minutes, démon arrêté) : deux `./runDev.sh`
enchaînés échouent (`functions`, puis `storage`, « is unhealthy ») ; le troisième rend `0`, le seed aussi, tous les
services sains.

### INC-309 — série complète des `verify-*.sh` du 2026-10-25 : vingt anomalies étrangères à `CRM-111` T1 bis, classées

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-25 par la session planifiée de `CRM-111` T1 bis, en exécutant la série complète des 84 harnais
(`--rapide` quand ils l'acceptent), seuls sur la pile.* **Bilan** : 62 verts, 22 rouges. Aucun rouge n'est imputable
à la tranche : aucun des harnais concernés n'appelle `reconstruire_base_dev`, sauf `commentaires` et `session-sso`,
dont les anomalies sont INC-296 et INC-297. Classement, mesuré :
- **En-têtes `@spec` lus sur trop peu de lignes** (famille d'INC-296) : `administration-arborescence`,
  `board` (`RouteTrack.tsx`), `card-costs` (`0049`), `liste` (`RouteTrack.tsx`), `ma-journee`, `onboarding`
  (`GuideDemarrage.tsx`).
- **Compteurs ou libellés figés que le produit a dépassés** (famille d'INC-191) : `corbeille` (44 et 8 tests au lieu
  de 39 et 7), `onboarding` (69 au lieu de 62), `harness` (3974 assertions au lieu de 3944, migration `0104`),
  `snooze` (51 captures au lieu de 50), `rendu-modeles-emails` (format d'horodatage), `mail-infra` (« … limite
  d'envoi et exemption de la pile — relus », le harnais cherche l'ancien libellé), `session-sso` (INC-297).
- **Attentes structurelles qu'une migration ultérieure a changées** : `armement-sequences` (`on delete` `r`
  attendu, `0085_suppression_espace.sql` pose `no action deferrable`), `card-costs` (index partiel absent),
  `couts-ecrans` (forme de `enregistrerReel`), `board` et `liste` (routes `CHEMIN_RETOUR_SSO`, `Plateforme`,
  `description`).
- **Restauration par réapplication d'une migration non rejouable** (famille d'INC-289) : `plateforme` (code 3 —
  dégrade et restaure en réappliquant `0089` entière, refusée depuis `0099`), qui laisse une base dans laquelle
  `preferences-notifications` rougit ensuite. **Mesuré** : `preferences-notifications` seul, sur base reconstruite,
  **62/62**. Remède : dégrader la fonction seule, et restaurer par `reconstruire_base_dev` (`CRM-101`). Même famille qu'**INC-304**, qui recense déjà les harnais qui rejouent une migration ; l'issue y est portée.
- **Environnement** : `mcp` (« pull access denied for crm-mcp » — image de développement non construite sous ce nom
  depuis `CRM-115`), `mail-sync` (avertissements pytest), `mail-infra` (Stalwart journalise une ERROR en ne
  joignant pas GitHub pour son filtre anti-spam ; vert au second passage), `scripts` (variables `CRM_MCP_*` du
  gabarit, et la branche « sans CA » de `CRM-001`, déjà connue), `spark` (jetons proposés), `harness` et
  `webapp` (scénarios E2E instables sous charge : les quatre de `verify-harness.sh` sont **verts rejoués seuls**).
**Comportement laissé inchangé** ; chaque famille relève de l'unité nommée par son harnais. **Statut : ouverte.**
**Traitée le 2026-10-25 par la même session (décision 704)**, une famille à la fois, chaque preuve révisée gardant son
motif en place et rejouée :
- **en-têtes** : `scripts/lib/entete.sh`, le bloc d'en-tête entier, sept harnais (`administration-arborescence` 19,
  `ma-journee` 65, `onboarding` 28, `commentaires` 54 — INC-296 close) ;
- **compteurs** constatés et mis à jour avec leur spécification : `corbeille`, `onboarding`, `session-sso` (INC-297
  close), `snooze` ;
- **règles changées** : `armement-sequences` 48 (`0085`), `card-costs` 44 et `couts-ecrans` (`CRM-099`), `liste`
  (`CRM-105`, `CRM-092` T9), `board` (analyseur de routes), `rendu-modeles-emails` (format, non date), `mail-infra`
  (libellé) ;
- **rejeu de migration** : `plateforme` 32, qui dégrade et restaure le seul bloc de fonction ; `preferences-notifications`
  62 juste après ;
- **environnement, corrigé dans le dépôt** : `verify-scripts` exporte `BUILDX_BAKE_ENTITLEMENTS_FS` (branche avec CA
  verte), `verify-mcp` 88 transmet `pip_ca`, `verify-spark` 109 rétablit le remplissage base64url, `mail-sync` 61 épingle
  `anyio` 4.14.2 (contrat §2.23), Stalwart lit un filtre anti-spam local (`mail-infra` 91, `e2e:mail` 44) ;
- **reste, et ne se corrige pas ici** : la branche **sans CA** de `verify-scripts` (`SELF_SIGNED_CERT_IN_CHAIN` : l'hôte
  intercepte TLS, `CRM-001`, autorité externe) ; les scénarios E2E instables sous la charge d'une campagne d'une heure,
  verts rejoués seuls (quatre de `verify-harness`, sept de `verify-webapp`) et sans cause reproductible isolée.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Traitée le 2026-10-25 (décision 704), une famille à la fois, comme la fiche le détaille. Ce qui reste n'est plus une anomalie de cette série : les scénarios instables sous charge sont suivis par INC-310 ; la branche « sans CA » de `verify-scripts.sh` dépend de l'autorité externe de `CRM-001`.

### INC-310 — Seize scénarios d'interface rougissent sous la charge d'une campagne complète, et passent seuls des deux côtés de `CRM-115` T2

**CLOSE le 2026-11-29** (décision 1036) — les treize fiches du lot sont closes ou corrigées ; la cause de transport (INC-311) a son remède livré en production (INC-311 a, `ce1a65d6`) et sa règle de triage (`docs/SPEC-test-harness.md` §3.22). La clôture est consignée plus bas.

*Relevé le 2026-10-25 par la session de `CRM-115` T2, sur les trois campagnes d'interface complètes du jour qui suivent la
tranche (dans `verify-harness.sh`, dans `verify-webapp.sh`, puis la campagne de fin : 918, 926 et 927 passés ; 5, 5 et
6 échecs, **jamais les mêmes**).* Les seize scénarios : `administration-workflows.spec.ts:2199`, `board.spec.ts:549` et
`:633`, `commentaires.spec.ts:300`, `connecteur-affaires.spec.ts:72`, `connexion.spec.ts:165` (INC-292) et `:370`,
`contacts.spec.ts:199`, `corbeille.spec.ts:609` (INC-305), `liste-cards.spec.ts:357`, `mentions-composeur.spec.ts:362`,
`objectifs.spec.ts:170` et `:1780`, `reglages-comptes-mail.spec.ts:163`, `saisie-temps.spec.ts:102`,
`timeline.spec.ts:383`. **Ligne de base, sur ces preuves seules** : rejoués seuls sur la pile de la tranche,
**19 passés** ; rejoués seuls sur une pile recomposée avec les fichiers Compose et `kong.yml` d'**avant** la tranche
(`5072c4a`, noms `p2enjoy-db`…), **19 passés**. Les specs et la webapp sont identiques des deux côtés. La campagne de la
session planifiée du matin, avant la tranche, rendait déjà **9 échecs** d'interface du même ordre (décision 694). **Lecture** : des
instabilités sous la charge d'une campagne de près d'une heure, préexistantes, non des régressions de la tranche.
**Comportement laissé inchangé.** **Issue proposée** (`docs/CloudWorker.md` §4.1 bis) : chaque scénario qui rougit deux
fois sous charge est traité par son unité comme INC-295 et INC-305 l'ont été — attendre l'état que le scénario
asserte (focus, transition, réponse), jamais par une temporisation. **Statut : ouverte.**

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — **Mère du lot, rejouée par ses fiches.** Ce que le rejeu fichier par fichier ferme ou écarte : INC-284, INC-287 et INC-237 corrigées (voir leurs fiches) ; INC-219, INC-224, INC-225, INC-227, INC-232, INC-235, INC-236, INC-300 et INC-305 **non reproduites** (leur cause est la charge de la campagne complète). **Cause nouvelle mesurée** : des 503 de transport sur `session/prolonger` (INC-311), deux en quelques centaines de scénarios, qui font rougir n'importe quel scénario que traverse la prolongation de session. **Mise à jour du 2026-11-28** : neuf des treize fiches sont closes sur la campagne complète de `c9f4f073` (décision 1015) ; INC-284, INC-287 et INC-237 sont corrigées. Reste la cause de transport d'INC-311, en diagnostic. **Statut : ouverte** jusqu'à l'arbitrage d'INC-311.

**Close le 2026-11-29 (décision 1036, session 7a).** L'arbitrage d'INC-311 est rendu (décision 1018) et son remède **livré en production** (INC-311 a : reprise unique et idempotente de `session/prolonger`, `ce1a65d6`, décision 1035) ; les treize fiches du lot sont closes ou corrigées ; la règle de triage de campagne (`docs/SPEC-test-harness.md` §3.22) dit quoi faire d'un rouge de transport. **Ce qui reste, dit sans le taire** : la garde de console rougit encore pour le **premier** essai d'un appel qui perd son transport (par construction, `docs/SPEC-session-sso.md` §8.4 bis), à raison d'environ 3,3 × 10⁻⁴ par appel — un rouge de cette signature se rejoue seul et se rattache à INC-311, **sans rouvrir cette fiche**. **Statut : close.**

### INC-311 — L'ouverture d'une session échoue par intermittence (`service_indisponible`), et la cause n'est pas journalisée

**CLOSE le 2026-11-29** (décision 1036) — transport Kong → fonctions : diagnostic rendu (décision 1017), reprise unique de `session/prolonger` (INC-311 a) **livrée en production le 2026-11-29** (`ce1a65d6`), règle de triage écrite (`docs/SPEC-test-harness.md` §3.22). Le signalement en amont est **écarté par le responsable** (décision 1050, point 6). La clôture est consignée plus bas.

*Relevé le 2026-10-26 par la session de `CRM-072`, sur le signalement de la session de `CRM-111`.* **Constat**, dans les
journaux de Kong et de la fonction `session` :
- de 09:53:06 à 09:54:37, une série de `service_indisponible` juste après l'application de la migration `0115` par le
  runner (la session de `CRM-111` a relevé des `PGRST202` sur `rpc/ouvrir_session_serveur`, et un `notify pgrst` les a
  fait cesser) ;
- à 10:31:54, pendant le seed d'une reconstruction, **trois `503` de PostgREST sur `rpc/ouvrir_session_serveur` en une
  seconde**, alors que les requêtes voisines (`mcp_autorise`, `mcp_journal`, `rentabilite_affaires`) passaient. Le seed
  est mort à « 8 quatervicies » ;
- des `503` de `functions/v1/session` **existaient avant la `0115`** : 08:51:30, 09:06:24, 09:10:19.

**Ce qu'on ne sait pas** : le code exact de PostgREST. La fonction `session` journalise `service_indisponible` sans le
corps de la réponse, et les journaux de PostgREST et de Postgres de ces instants sont perdus (conteneurs recréés par les
reconstructions). La `0115` ne crée ni ne remplace aucune fonction de `public` ; elle ajoute un déclencheur `AFTER INSERT`
sur `sessions_sso`, qui écrit `audit_log`. Ce déclencheur n'est **pas** exclu : une erreur levée par lui ferait échouer
l'ouverture (mais elle rendrait un `500`, pas un `503`, et le seed passe en entier au repos).

**Mesure du 2026-10-26 à 12:13, base au repos (campagne d'API de `CRM-072`)** : deux `503` côté client sur
`functions/v1/session/ouvrir`, à 12:13:17 et 12:13:19. **La fonction avait répondu** — `401 jeton_refuse` puis `200`, et
`rpc/ouvrir_session_serveur` à `200` dans Kong — et l'environnement des fonctions journalise aussitôt
« connection aborted (uri: "/session/ouvrir") ». Ces deux échecs sont donc **un défaut de transport entre Kong et
l'environnement des fonctions, en aval de la base** : ni PostgREST ni la `0115` n'y prennent part. Le cas de 10:31:54
(un `503` de PostgREST lui-même) reste à expliquer, et peut relever d'une autre cause. **Troisième occurrence, 12:33:47**, au rejeu
du seed (§22, connexion de Sabine Plateforme) : `rpc/ouvrir_session_serveur` à `200`, puis `503` côté client et
« connection aborted » côté runtime, exactement comme à 12:13. **Hypothèse, non prouvée** : une connexion de la réserve
de Kong vers l'environnement des fonctions, réutilisée après que celui-ci l'a fermée. Le seed la subit à n'importe
quelle connexion de démonstration.

**Comportement laissé inchangé.** **Issue proposée** : faire journaliser par la fonction `session` le statut et le code
PostgREST (`code`, jamais `message` ni `details`, qui peuvent porter des données) de toute réponse en erreur, puis
reproduire. Sans ce code, toute correction serait une conjecture (`CLAUDE.md` §18). **Statut : ouverte.**

**Mise à jour du 2026-11-26 (tri du lot des intermittents d'interface, session 7a)** — **Deux occurrences de plus, sur `session/prolonger`**, en rejouant le lot des intermittents : `corbeille.spec.ts:173` (06:19 UTC) et `objectifs.spec.ts:154` (07:07 UTC) rougissent sur `console.error: Failed to load resource: 503`. Kong journalise `POST /functions/v1/session/prolonger … 503 0` et l'environnement des fonctions « connection aborted (uri: "/session/prolonger") » : le même défaut de transport que pour `session/ouvrir`, deux fois en un peu plus de 900 scénarios joués. **Lecture** : c'est une cause probable des scénarios « sous charge » d'INC-310, indépendante de tout scénario. **À arbitrer** (infrastructure, spécification d'abord) : la réserve de connexions de Kong vers les fonctions, ou une reprise unique de la requête par la fonction côté appelant.

**Diagnostic du 2026-11-26 (session 7a, banc isolé, aucune modification de la pile ni du produit).** *Taux sur la pile* : le journal de Kong depuis 03:21 UTC compte **10 671** `prolonger` en `200` pour **2** en `503` (**un sur 5 300**), 4 153 `ouvrir` et 1 007 `fermer` en `200` sans un échec, et 11 `499` sur `prolonger` (client parti). *Banc* : des conteneurs jetables de l'image du runtime (`edge-runtime`), les fonctions réelles montées en lecture seule, sur `127.0.0.1`, **sans Kong**, `POST /session/prolonger` sans cookie, une connexion neuve par appel. **Un appel à la fois ou quatre** (6 000 appels) : **0** échec. **Huit en parallèle, quatre conteneurs menés ensemble, 15 000 appels chacun** : v1.74.2 (celle de la pile) **18** `503` (0,12 %) ; v1.74.2 dont `main` **tamponne** la réponse du worker avant de la rendre **31** (0,21 %) ; **v1.79.5** (la plus récente publiée) **24** (0,16 %) ; v1.74.2 bridée à **0,5 processeur** **35** (0,24 %). Chaque `503` s'accompagne d'un `connection aborted` après `edge_request_completed` `200`, comme dans la pile. **Ce que cela établit** : (1) le défaut est **dans le runtime**, Kong n'y prend aucune part ; (2) il **dépend de la concurrence** (0 sur 6 000 à quatre, de 0,1 à 0,2 % à huit) ; (3) **ni une version plus récente du runtime ni le tampon de la réponse dans `main` ne le corrigent** — les écarts entre les quatre bancs sont ceux d'un tirage de Poisson —, et la contrainte de processeur l'aggrave peu. **Ce qui reste à mesurer** (après la campagne de la session de livraison, sans charge pendant elle) : le balayage de la concurrence (1, 2, 4, 8, 16), la connexion persistante contre la connexion neuve, et les options du runtime `--max-parallelism`, `--request-wait-timeout`, `--user-worker-request-idle-timeout` et la politique `per_request`, que la décision 286 avait écartée pour l'isolement des secrets.

**Plan de mesure arrêté le 2026-11-26 (session 7a), à jouer après la livraison, sur conteneurs jetables hors pile.** *Contrainte dure* : la politique `oneshot` et l'isolement des secrets de la décision 286 ne bougent pas. *Hypothèse de cause à éprouver* : sous `oneshot`, le runtime tient **un worker à la fois par répertoire de fonction** (mesuré par la décision du bail de `CRM-163` : un second appel au même répertoire attend 10 s) ; deux requêtes concurrentes sur `session` font créer un worker pendant que le précédent se termine, et la réponse du précédent est avortée — d'où la dépendance à la concurrence. *Variantes, huit appels parallèles, 15 000 appels chacune, quatre conteneurs menés ensemble* : la base ; `per_request` (écartée par la décision 286 pour le bruit qu'elle écrit, mesurée ici pour son taux) ; **une file d'attente par répertoire dans `main`**, qui ne crée le worker suivant qu'une fois le précédent terminé, réservée à `session` (les fonctions longues, `ia` à 150 s, ne doivent jamais y entrer) ; la connexion persistante. *Balayage de la concurrence* : 1, 2, 4 et 16. *Les options `--max-parallelism` et `--request-wait-timeout`* sont écartées sans mesure : la décision de `CRM-163` a mesuré que `--max-parallelism` est ignoré en `oneshot`, et le délai d'attente n'a pas de rapport avec un avortement. **Filet côté webapp (reprise unique de `prolonger`)** : il ne rend pas la preuve d'interface verte. Le navigateur journalise `Failed to load resource: 503` pour la première tentative, quelle que soit la reprise, et la garde « aucune erreur de console » de `e2e/ui/fixtures.ts` rougit encore ; seule la cause supprimée, ou le `503` évité, la rend verte. Il protège en revanche la personne : à la restauration de la session au chargement (`Authentification.tsx`), un `503` rend la nature `reseau` et **met fin à la session** avec le message réseau, sans reprise (la prolongation périodique, elle, réessaie).

**Mesures du 2026-11-28 (session 7a, vagues 1 à 5, conteneurs jetables hors pile, sans Kong, huit fils, une connexion par appel, sous verrou de campagne).** Machine calme, `oneshot` : **25 `503` sur 75 000 appels, soit 3,3 × 10⁻⁴ par appel** (2 sur 15 000, 14 sur 30 000, 9 sur 30 000) ; Kong n'ajoute rien (sur la pile, 2 sur 10 671, soit 1,9 × 10⁻⁴). **Ne le corrigent pas** : un runtime plus récent (v1.77.5 : 14 sur 30 000 ; v1.79.5 : 12 sur 30 000 ; v1.74.2, la pile : 9 sur 30 000) ; le tampon de la réponse dans `main` (3 sur 15 000) ; **une file d'attente par répertoire** (3 sur 15 000 : l'hypothèse « un worker à la fois par répertoire » est **réfutée**) ; la connexion persistante (3 sur 15 000) ; une contrainte de processeur à 1 ou 0,5 (0 sur 9 000 chacune : le processeur seul n'est pas la cause). **`per_request`** supprime la course (0 sur 45 000 à débit modéré, 1 782 requêtes par seconde contre 24) **mais perd des requêtes sous charge soutenue** : 150 000 appels à huit fils, **37 083 connexions coupées (24,7 %)**, 43 « wall clock duraiton reached » — le worker partagé atteint la limite de 10 s de temps mur avec des requêtes en vol ; la décision 286 l'avait écarté, la mesure le confirme et l'aggrave. **Mécanisme établi** : une réponse de worker en vol est avortée quand le runtime supprime ce worker — à chaque requête sous `oneshot` (course rarement perdue), à l'expiration du temps mur sous `per_request` (course perdue en rafale). **Les échecs se groupent dans le temps, d'un conteneur à l'autre** (20:40:02 et 20:40:02 dans deux conteneurs distincts ; 20:46:47,764 et 20:46:48,054) : la course se perd lors d'un à-coup d'ordonnancement de la machine, ce qui explique que le taux monte avec la charge d'une campagne (jusqu'à 1,2 × 10⁻³ mesuré une fois). **Conséquences** : environ 1 scénario d'interface rouge par campagne complète (1 400 scénarios, chacun au moins une prolongation de session, à 3 × 10⁻⁴) — ce que l'on observe ; et, en production, un `503` à la restauration de la session au chargement met fin à la session avec le message réseau (`Authentification.tsx`).

**Issue retenue le 2026-11-28 (décision 1018, acceptée par la session de livraison)** : (a) **reprise unique et idempotente de `session/prolonger`** côté webapp (`docs/SPEC-session-sso.md` §8.4 bis) — elle protège la personne, ne rend pas la garde de console verte ; (b) **règle de triage de campagne** (`docs/SPEC-test-harness.md` §3.22) avec la signature exacte ; (c) la boucle de reproduction versée à `scripts/mesurer-perte-session.sh` ; (d) le **signalement en amont** à `supabase/edge-runtime` est une publication extérieure : **le responsable l'a écarté le 2026-11-29** (décision 1050, point 6 : la reprise côté webapp, en production, suffit) ; rien n'est ouvert en amont. Aucun changement de runtime ni d'infrastructure. **Statut : ouverte** jusqu'à la livraison de (a).

**Close le 2026-11-29 (décision 1036, session 7a), sur la livraison de (a).** `INC-311` a — la reprise unique et idempotente de `session/prolonger` (`webapp/src/lib/session.ts`, `docs/SPEC-session-sso.md` §8.4 bis) — est **en production** depuis la livraison du 2026-11-29 (révision `ce1a65d6`, décision 1035 : webapp servie, `verifier.sh --revision` 35/36 dont le seul écart est `realtime`, INC-277) ; (b) la règle de triage et (c) `scripts/mesurer-perte-session.sh` sont au dépôt. **Reste, hors fiche** : le constat d'usage du responsable en production, suivi au contrat de déploiement (§2.88, geste 7). (d), le signalement en amont à `supabase/edge-runtime`, est **écarté par le responsable** (décision 1050, point 6) : la reprise côté webapp suffit. La course elle-même n'est **pas supprimée** (elle est du runtime) : la personne ne perd plus sa session, la garde de console reste rouge au premier essai. **Statut : close.**


### INC-312 — Juste après une reconstruction, le seed meurt sur l'envoi de démonstration : le worker trouve le stockage injoignable

**OUVERTE (état établi le 2026-11-28)** — harnais/seed : le seed meurt sur l'envoi de démonstration juste après une reconstruction (stockage encore injoignable) ; correction écrite (attente du stockage, scénario déterministe rouge avant / vert après) dans le Lot G. Porteuse : session harnais (dd), Lot G (`docs/SPEC-test-harness.md` §3.20).

*Relevé le 2026-10-26 par la session de `CRM-111` (T2.3.3), en rejouant les harnais qui reconstruisent la base.*
**Constat** : `reconstruire_base_dev` a échoué **trois fois de suite** sur la même ligne de `supabase/seed/apply-seed.sh`
(section de l'envoi de démonstration, `CRM-058`) — « le worker n'a pas soumis l'envoi de démonstration :
`{"reserved":1,"sent":0,"failed":0,"rescheduled":1,"orphans":0}` ». Les journaux de `mail-sync` nomment la cause :
`envoi_stockage_injoignable` à 12:04:15 UTC, quarante et une secondes après le démarrage du service (`service_started`,
12:03:34). Le worker a pris l'erreur PostgREST de la lecture de la pièce jointe pour une panne, et **reprogrammé**
l'envoi (`storage_unavailable`) — c'est le comportement spécifié, et il est correct. Le seed, lui, appelle
`/internal/v1/outbox/flush` **une seule fois** et exige `sent ≥ 1`. **Au repos, le même seed passe** (`rc=0`, envoi
soumis, 12:05:18).

**Conséquence** : tout harnais qui reconstruit la base peut mourir dans le seed, sans rapport avec son sujet —
`verify-transition-required-fields.sh` s'est arrêté ainsi après ses sections 1 à 3, vertes, et
`verify-colonnes-protegees.sh` a rendu sa base sans seed complet (rejoué au repos à la main).

**Ce qu'on ne sait pas** : quelle lecture a échoué exactement — le worker ne journalise que l'événement, sans le code
PostgREST. Le rapprochement avec INC-311 (`PGRST202` puis `503` de PostgREST juste après un démarrage ou une migration)
est une hypothèse, non un fait.

**Comportement laissé inchangé.** **Issues proposées**, à arbitrer par le responsable de `CRM-058` : faire attendre au
seed la disponibilité du stockage avant la mise en file, ou rejouer le `flush` après le délai rendu par la
reprogrammation, borné ; dans les deux cas, journaliser le code PostgREST dans `envoi_stockage_injoignable`.

**Diagnostic du 2026-11-26 — Lot G, `p2enjoy-crm-dd` (lecture des sources, aucune pile).** **Cause établie** : le worker reprogramme un envoi qui trouve le stockage injoignable avec `decider("timeout", tentatives)` — le premier délai vaut **60 s** (`mail-sync/src/mail_sync/backoff.py`, `DELAI_INITIAL_SECONDES`) — alors que le seed, après son unique `flush`, n'attend sa ligne `sent` que **60 s** (`supabase/seed/apply-seed.sh`, boucle de `CRM-158`) : la reprise tombe au plus tôt à la limite de son attente. **Décision** : le seed attend **150 s** (le premier délai, plus une période de la boucle d'envoi), et, si la ligne n'est pas `sent`, son échec **cite** l'état et `last_error` de l'envoi. Aucune relance du seed lui-même, aucun changement du worker (le comportement de reprise est spécifié et juste). Le code PostgREST dans `envoi_stockage_injoignable` reste une amélioration du worker, hors de ce lot. **Preuve** : un scénario déterministe — le seed rejoué avec le stockage arrêté dix secondes après la mise en file — rouge avant, vert après ; une reconstruction réelle. **CLOSE le 2026-11-29** : `supabase/seed/apply-seed.sh` attend sa ligne `sent` **150 s** au lieu de 60 et, à l'échec, **cite l'état de l'envoi** (statut, dernière erreur, essais). **Preuve** : contrôle de sources `seed-attente-worker.test.ts`, qui LIT `DELAI_INITIAL_SECONDES` (60) et `INTERVALLE_SECONDES` (30) dans leurs sources et exige que l'attente du seed les dépasse ensemble — **ROUGE avant** (« le seed attend 60 s ; la reprise du worker vient à 60 s et sa boucle la voit à 90 s au plus »), **vert après** (150) ; **non-régression** sur le vrai chemin : une reconstruction complète sous verrou, **code 0 en 191 s**, 2 espaces, 4 profils, 10 channels, envoi de démonstration `sent`. **Non fait** : le scénario d'une panne du stockage provoquée à la mise en file (course trop étroite entre la mise en file et la passe du seed pour être déterministe) — la preuve est arithmétique et tenue par le test, non par une panne rejouée.


### INC-313 — le disque « Gris » du choix de couleur des objectifs emploie `--color-border`, invisible sur une surface blanche

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-26 par `CRM-116`, à la relecture intégrale de `docs/DESIGN_SYSTEM.md`.* Le choix de couleur de la fiche
d'un bloc d'objectif (§5.29, `webapp/src/app/Objectifs.tsx`, table `LISERES`) dessine le disque de `neutral` en
`bg-border`. Le §5.2 bis a mesuré ce jeton **invisible** sur la surface blanche d'une carte, et a fixé pour un liseré
neutre `--color-text-3`, « un neutre discret, mais lisible ». Le sélecteur de couleur des tracks et des channels
(§5.68), qui réemploie le patron du §5.29, emploie donc `--color-text-3` : la même option « Gris » a désormais deux
disques dans le produit.

**Non corrigé, et le motif est le périmètre** : la table `LISERES` colore aussi le **liseré** du bloc sur le canevas, et
la changer modifierait le rendu des blocs neutres, ce que `CRM-116` n'a pas à décider. **Issue proposée** : séparer le
disque du choix (`--color-text-3`) du liseré du bloc, ou passer les deux à `--color-text-3` comme le liseré d'une carte
de board. À arbitrer par le responsable.


**CLOSE le 2026-11-25 — INC-313, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`, première issue (séparer le disque du liseré).** `Objectifs.tsx` : une table `DISQUES`, dont `neutral` est `bg-text-3`, dessine le disque du choix de couleur ; la table `LISERES` — le liseré du bloc sur le canevas — est inchangée.
**Preuves** : deux tests de composant (le disque « Gris » est `bg-text-3`, rouge avant ; le liseré neutre reste `bg-border`) ; un scénario d'interface qui lit les couleurs calculées (le disque n'est ni la couleur de la bordure ni celle de la surface) ; la capture observée — le disque Gris se lit aussi bien que ses quatre voisins ; 112 tests de `Objectifs.test.tsx` verts. `docs/DESIGN_SYSTEM.md` §5.68 mis à jour.

### INC-314 — le contrôle des classes ignore les gabarits interpolés : une classe absente du CSS y passe inaperçue

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Mesuré le 2026-10-26 par `CRM-116`.* La pastille de l'onglet d'un channel portait `mr-1.5` dans un gabarit interpolé
(`` `mr-1.5 size-2 … ${classesPastille(…)}` ``). L'échelle d'espacement est close (`docs/DESIGN_SYSTEM.md` §3, §5.29,
INC-158) : la classe n'était **pas engendrée**, et la pastille se collait au nom. `node scripts/lib/classes-css.mjs`
rendait pourtant « aucune classe manquante ». **Cause, lue dans le script** : il ne retient que les gabarits sans
interpolation (`` `([^`$]*)` ``, ligne 101) ; toute classe écrite dans un gabarit qui contient `${…}` échappe au
contrôle. Corrigé pour ce cas en `mr-[6px]`, forme que le §5.29 prescrit, et les autres classes des gabarits de
`CRM-116` ont été vérifiées une à une dans le CSS produit.

**Non corrigé dans le script**, hors du périmètre de `CRM-116`. **Issue proposée** : lire les morceaux littéraux d'un
gabarit interpolé — le texte entre deux `${…}` —, ce que les autres formes du script font déjà. À arbitrer par le
responsable.

**Corrigée le 2026-11-25** (lot A du tri, session 30). `scripts/lib/classes-css.mjs` lit l'expression `className` jusqu'à son accolade appariée et chaque morceau littéral d'un gabarit, chaînes des interpolations comprises ; `scripts/lib/classes-css.test.ts`. Il a révélé trois classes jamais engendrées (`pl-5`, `mt-0.5`, `w-32`), remplacées par `pl-6`, `mt-[2px]` et `w-[128px]`. Vitest `scripts/lib/classes-css.test.ts` 4/8 rouges avant (gabarits à interpolation, comparaisons), 8/8 verts après ; le contrôle rejoué sur un build neuf (521 classes) : aucune classe manquante ; E2E `deplacement-track` et `reglages-sequences-relance` 18/18 ; unitaires 6382/6382 ; typecheck propre ; captures observées (`CRM-162/deplacement-refus-1440`, `CRM-063/sequences-fiche-1440`). Contrat §2.82.

### INC-315 — « Le rattachement donne son responsable comme expéditeur par défaut » : aucune forme n'est arrêtée

**CLOSE le 2026-11-02.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-26 par la session de `CRM-111` (T2.3.5), en remplaçant la signature d'`armer_sequence_relance`.*
**Règle écrite** : `docs/SPEC-rattachements.md` §7 et la décision 657 (arbitrage 2) — une cadence s'inscrit à un
rattachement, « qui donne son responsable (expéditeur par défaut) ». **Constat** : le §5 de la même spécification garde
`p_identity_id` **exigé** ; aucun mécanisme d'expéditeur par défaut n'existe aujourd'hui (l'écran propose une liste qui
commence vide) ; et une identité ne s'emprunte que par son propriétaire, ou, pour l'identité de service, par un
administrateur (`docs/SPEC-modeles-emails.md` §12.4 refus e). Le responsable du rattachement n'est pas toujours
l'appelant : « son responsable comme expéditeur » n'est donc pas toujours empruntable. **Lectures possibles** : (1) à
l'écran, présélectionner l'identité du responsable quand l'appelant l'est, sinon rien ; (2) en base, `p_identity_id`
facultatif, l'identité du responsable par défaut, refusée par (e) si l'appelant ne peut pas l'emprunter ; (3) l'identité
du responsable reste celle des envois, l'armement ne choisissant plus d'identité — ce qui contredit le refus (e).
**Comportement laissé inchangé** : T2.3.5 livre la signature par rattachement, l'identité reste exigée. **Arbitrée le
2026-11-01 (décision 803)** : lecture (1) — la fiche présélectionne l'identité du responsable quand c'est lui qui arme,
sinon rien ; la base et le connecteur ne changent pas. Portée par `CRM-111` T2.3.5. **Statut : close** — livrée par
INC-335 T2 (`identiteArmementAPreselectionner`, `webapp/src/lib/envoi.test.ts`, `e2e/ui/armement-sequence.spec.ts`,
verts dans les campagnes de `CRM-111` T7 et T8) ; constatée le 2026-11-03.

### INC-316 — La purge de la corbeille rencontre un budget « indestructible » partagé avec un autre track

**CLOSE le 2026-10-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-26 par la session de `CRM-077` (dixième tranche), en prouvant `app.purge_trash()` sur une base réelle.*
**Règle écrite** : `docs/SPEC-corbeille.md` §8.3 — un track resté plus de 30 jours en corbeille est effacé avec ce qu'il
contient ; `supabase/migrations/0051_card_costs.sql` — « un budget qui PORTE des dépenses devient indestructible par la
base elle-même » (`card_costs_budget_id_fkey` en `restrict`). **Constat, mesuré par pgTAP** : un budget appartient à un
track, mais rien n'oblige une ligne de coût à viser un budget du track de son affaire ; une affaire vivante d'un autre
track peut donc porter sa dépense sur le budget d'un track en corbeille, et la destruction de ce track est refusée
(`23503`). Les affaires du track lui-même ne posent pas ce problème : la purge les détruit avant le track. **Comportement
retenu, le plus prudent** : chaque objet est purgé dans un bloc atomique ; un objet refusé **reste en corbeille**, rien de
lui n'est journalisé ni effacé, un avertissement est écrit au journal de PostgreSQL, et la purge continue avec les
suivants (pgTAP `0114`, assertions 35 à 37). Il sera retenté chaque nuit. **Lectures possibles** : (1) garder ce
comportement, et le dire à l'écran — l'objet resterait au-delà de sa date d'effacement sans explication visible ; (2)
détacher la ligne de coût de l'autre affaire (budget à `null` impossible : colonne obligatoire) ; (3) interdire en base
qu'une ligne de coût vise le budget d'un autre track, ce qui rendrait le cas impossible mais toucherait `CRM-085`. **Arbitrage
demandé au responsable.** **Réponse du 2026-10-26 (décision 739) : lecture (3), « interdire en base ».** **Elle contredit une
règle écrite** : `docs/SPEC-costs.md` §3.1 prévoit qu'une affaire et un budget relèvent de deux tracks, et le seed le
démontre (ligne `…e4`, 1 sur 5 en développement), au service de l'écran « Coûts à saisir ». Les rattachements de
`CRM-111` rendent aussi « le track de l'affaire » ambigu. Comportement laissé inchangé ; **arbitrage redemandé**.
**Tranchée le 2026-10-26 (décision 741)** : le croisement reste permis ; un écran propose de choisir où réaffecter les
dépenses concernées avant l'effacement. **Résolue le 2026-10-26** par la onzième tranche de `CRM-077`
(`docs/SPEC-corbeille.md` §9, décisions 742 et 743, migration `0123`) : la corbeille dit « Bloqué » et propose de
réaffecter chaque dépense à un budget ouvert de la même devise ; le point (d) des coûts reste entier. **Statut : résolue.**

### INC-317 — « Le bucket des pièces jointes n'est pas listable » : une preuve que `CRM-057` a rendue fausse

**CLOSE le 2026-10-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-26 par la session de `CRM-077`, après des campagnes où `e2e/api/ingestion.spec.ts:91` restait rouge et
était chaque fois noté « antérieur ».* **Règle écrite** : `docs/SPEC-mail-subsystem.md` §15.5 (`CRM-054`) — « Le bucket
est PRIVÉ, et aucune politique ne l'ouvre à `authenticated` », et la preuve qui l'affirme : ni l'anonyme ni
l'administratrice ne listent un objet du bucket. **Constat** : `CRM-057` (§18.5, migration `0029`) a ouvert la lecture
d'une pièce `clean` à qui voit son message (`mail_attachments_objets_lecture`) ; depuis que le seed de `CRM-058` tranche 2
archive une pièce saine réelle, l'administratrice, qui peut la télécharger, la voit aussi en listant le bucket. Le
produit est conforme au §18.5 ; c'est la preuve, et la phrase du §15.5, qui n'ont pas suivi. **Comportement inchangé.**
**Correction, dans le cadre de `CRM-058`** : réviser la preuve sans la supprimer (décision 51) — l'anonyme ne liste
rien ; un membre ne liste jamais une pièce `infected` ou `pending`, ni celle d'un message qu'il ne voit pas ; la pièce
`clean` qu'il peut télécharger est le témoin. Le §15.5 porte un renvoi au §18.5. **Résolue le 2026-10-26** :
`e2e/api/ingestion.spec.ts` révisé (deux objets réellement déposés, le témoin sain listé par l'administratrice, la pièce
infectée listée par personne, rien pour l'anonyme ni pour la lectrice), vert ; le §15.5 renvoie au §18.5. **Statut :
résolue.**


### INC-318 — Onze migrations portent leur propre `commit`, qui ferme la transaction du runner avant l'inscription au registre

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-10-26 par `CRM-117` (décision 751), en appliquant une migration en développement.* **Constat** : le
runner applique chaque fichier **et** son inscription au registre dans une seule transaction (`psql
--single-transaction --file <migration> --file <inscription>`, `supabase/docker/migrations-runner/apply-migrations.sh`).
Un fichier qui porte son propre `begin;` … `commit;` **ferme cette transaction** avant que l'inscription ne passe : psql
le signale par « there is already a transaction in progress » puis « there is no transaction in progress ».
L'inscription se fait alors dans une transaction à elle. **Onze fichiers sont concernés** : `0034` à `0043`, et `0116`, écrite par
`CRM-116` le même jour. Les plus récentes (`0119` à `0125`) n'en portent pas.

**Conséquence** : la garantie « une migration appliquée est une migration inscrite » ne tient plus pour ces fichiers.
Si l'inscription échouait après le `commit` du fichier, la migration serait appliquée sans être inscrite, et le
passage suivant la rejouerait. Aucun cas n'est observé : les onze sont inscrites en développement ; la production n'a pas été lue.

**Non corrigé** : un fichier inscrit ne se modifie plus (le runner refuse une empreinte changée), et la correction
serait une migration nouvelle sans objet. **Issue proposée** : que le runner refuse un fichier portant un `begin;` ou
un `commit;` de premier niveau, avec une liste d'exceptions pour les onze déjà inscrits, et que
`docs/DAT.md` §3.2 bis écrive la règle. À arbitrer par le responsable.

**CLOSE le 2026-11-25 — INC-318, session `p2enjoy-crm-dd`, reprise d'un lot de la session `p2enjoy-crm-30`, accord de la session de livraison sur la spécification.** `apply-migrations.sh` refuse, avant toute application, un fichier qui porte `begin;` / `commit;` / `rollback;` / `start transaction;` de premier niveau, sauf la liste fermée des onze fichiers inscrits ; `docs/DAT.md` §3.2 bis écrit la règle (la fiche le demandait).
**Preuves** : `verify-migrations.sh --runner-seul`, 9 contrôles sans base — un nouveau fichier refusé et rien d'appliqué, les cinq formes, un bloc PL/pgSQL qui passe, les fichiers de la liste qui passent, le même contenu sous un autre nom refusé, les 204 migrations qui passent — **rouge sans le garde (6 anomalies)**, vert avec ; rejoué sous `postgres:17-alpine`, l'interpréteur réel. Contrat §2.86 : le garde part avec le script du runner, sans geste du responsable.

### INC-319 — `test_integration_oauth.py` dépend de l'ordre : joué après la messagerie, il voit encore ses outils

**CLOSE le 2026-10-31.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-10-27 par `CRM-119` T3, en jouant l'intégration du connecteur dans l'ordre alphabétique des fichiers.*
`tests/test_integration_messagerie.py` puis `tests/test_integration_oauth.py` : `test_un_droit_suffit_pour_entrer_dans_la_matrice_et_la_rls`
échoue, la liste des outils de Farida portant en trop `crm_card_mail_list`, `crm_mail_get` et `crm_mail_send`. Reproduit
sans `test_integration_droits_fins.py` ; la matrice relue par la clé de service est identique avant et après la
messagerie.

**Cause** : le service garde l'état du compte lu pour la visibilité **2 secondes** (`docs/SPEC-mcp.md` §6.2,
`DUREE_VISIBILITE_S`). Le test exige la liste **exacte** dès sa connexion, sans attendre cette échéance comme le font
les autres fichiers (`_attendre_outils`). Le produit se conduit comme spécifié.

**Sans effet sur le harnais** : `scripts/verify-mcp.sh` joue `oauth` en premier (56/56, deux fois). **Non corrigé** :
le fichier relève de `CRM-102`. **Issue proposée** : attendre la liste exacte par `_attendre_outils`, bornée par
`DUREE_VISIBILITE_S`, au lieu de la lire une fois.

**Corrigée le 2026-10-31** par `CRM-074` T4 (commit `1cf2c197`), sous le numéro en doublon INC-324 : l'égalité stricte relit
la liste jusqu'à trois fois `DUREE_VISIBILITE_S` avant d'être affirmée ; toute l'intégration du connecteur, dans l'ordre
alphabétique, 76/76.

### INC-320 — `plateforme-mcp.spec.ts` lit le refus du seed sur la première page du journal, qu'une campagne d'intégration remplit

**CLOSE le 2026-11-28** — corrigée par INC-342 (la preuve tourne les pages du journal jusqu'au refus du seed, par le bouton de l'écran, sans rien relâcher) ; rejouée le 2026-11-28 après les treize preuves `connecteur-*` : 31/31.

*Constaté le 2026-10-27 par `CRM-118` T2.b, en rejouant `e2e/ui/plateforme-mcp.spec.ts` après plusieurs campagnes
`scripts/verify-mcp.sh` et intégrations du connecteur sur la même pile.* Le scénario « le journal des appels filtré par
issue » attend une ligne `crm_profitability_report` / Driss Lemoine parmi les appels « Refusé par le CRM ». Il échoue :
la base porte **463** appels `refus_crm`, dont 17 `crm_profitability_report`, et l'écran n'en lit qu'une page de
**50** (`PAGE_JOURNAL`), les plus récents d'abord — chaque campagne d'intégration ajoute des refus de Driss d'autres
outils, qui repoussent celui du seed hors de la première page. Vert à 01:26 le même jour, avant deux campagnes.

**Le produit se conduit comme spécifié** (`docs/SPEC-mcp.md` §8.1, pagination « Entrées plus anciennes »). C'est la
preuve qui suppose une base fraîchement seedée. **Non corrigé** : le fichier relève de `CRM-103`. **Issues proposées** :
filtrer aussi par compte (le filtre existe dans la RPC, `p_sub`) ou lire le journal propre de la fiche de Driss ; ou
reseeder avant la preuve.

### INC-321 — Le digest quotidien est ingéré par la synchronisation de la boîte de son destinataire

**CLOSE le 2026-10-31.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-10-31 par la campagne de clôture de `CRM-071`.* Le digest de Driss (`CRM-069` T4, abonné par le seed,
`docs/SPEC-seed.md` §31) est mis en file par la tâche horaire, envoyé par l'identité système (`systeme@crm.p2enjoy.test`)
à `bizdev@p2enjoy.test` — une boîte **synchronisée** par `mail-sync` — et revient dans le CRM comme un message entrant
`unclassified` de l'espace (« Votre journée dans P2Enjoy SAS — … », reçu le 2026-10-30 à 18:01 UTC). Effets mesurés : la
recherche globale de l'administratrice rend un résultat de plus pour « sogexia » (six scénarios de
`e2e/ui/recherche.spec.ts`), et le dossier « Non classés » de l'inbox n'est plus vide (`e2e/ui/sommeil-fil.spec.ts:158`).
En développement, un message de plus chaque jour.

**Le défaut est du produit, pas des preuves** : en production, une personne qui synchronise sa propre boîte recevra son
digest dans le CRM, comme un courriel à classer — le CRM se lirait lui-même. Ni `docs/SPEC-etiquettes-digest.md` ni
`mail-sync` ne prévoient le cas : le digest ne porte pas d'en-tête `Auto-Submitted`, et l'ingestion ne reconnaît pas
l'identité système. **Non corrigé** : la correction touche l'ingestion (`mail-sync`) et sort de la tâche autorisée ;
`CRM-069` revient à `[~]`. **Issue proposée** : le digest porte `Auto-Submitted: auto-generated` (RFC 3834), et
l'ingestion écarte tout message reçu de l'identité système de l'espace. Connecteur MCP : sans objet (rien de visible ne
change, le message n'existe plus).

**Arbitrée le 2026-10-31 (décision 780)** : l'issue proposée est retenue, à spécifier puis livrer sous `CRM-069`.
**Corrigée le 2026-10-31** (`CRM-069` T6, `docs/SPEC-etiquettes-digest.md` §5.3 bis) : en-tête et filtre en conjonction ;
unitaires `mail-sync` 265, E2E `e2e/mail/digest.spec.ts` vert, `recherche.spec.ts` et `sommeil-fil.spec.ts` rejoués verts.

### INC-322 — Deux preuves d'API archivent le workflow par défaut du seed, que la garde de `CRM-118` T1.b refuse d'archiver

**CLOSE le 2026-10-31.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-10-31 par la campagne de clôture de `CRM-071`.* `e2e/api/copie-workflow.spec.ts:416` (ligne h) et
`e2e/api/restauration-version-workflow.spec.ts:765` (ligne q) archivent « Cycle commercial standard »
(`5eed…0051`) par un `PATCH archived_at` du jeton administrateur, et attendent `204`. La base rend `400` : ce workflow est
le **défaut** de l'espace et sert sept channels, et la garde `app.workflows_garder_archivage` (migration `0130`,
`docs/SCHEMA.md` « Migration `0130` ») refuse d'archiver un workflow par défaut ou employé.

**Le produit se conduit comme spécifié** ; ce sont les deux preuves, antérieures à la garde, qui supposent un archivage
libre. **Non corrigé** : les fichiers relèvent de `CRM-032` et `CRM-097`. **Issue proposée** : y archiver un workflow
jetable, non défaut et inemployé, créé par la preuve — comme les trois suites pgTAP l'ont fait (garde suspendue le temps
de leur transaction).

**Précision à la correction** : seule la ligne h archivait le workflow par défaut ; la ligne q archivait déjà un workflow
jetable, mais **employé** par le channel jetable de sa fixture — refusé par la même garde (`workflow_in_use`).
**Corrigée le 2026-10-31**, preuves seules, produit inchangé : la ligne h pose un workflow jetable de l'espace du seed,
l'archive par le jeton de l'administratrice, constate qu'il est introuvable à la copie et le retire ; la ligne q retire
d'abord le channel jetable et son affaire, puis archive. Les deux fichiers 29/29, aucun workflow jetable laissé en base ;
typecheck vert. La suite d'API, à 1280/1282 par ces seules deux lignes, n'a plus de rouge connu. Connecteur MCP : sans
objet.


### INC-323 — Le journal d'audit affiche l'import de contacts sans geste ni détail

**CLOSE le 2026-10-31.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-10-31 par `CRM-117` T4.4, en photographiant le journal sur la base fraîchement reconstruite.* L'import
de contacts que le seed joue (Driss Lemoine, `audit_log` : famille `import`, action `imported`, entité `contact`, détail
`{ created: 8, refused: 1, skipped: 1, organizations_created: 4 }`) paraît dans Réglages ▸ Journal d'audit avec sa date et
son acteur, mais les colonnes « Geste » et « Détail » **vides** : `webapp/src/app/presentation-audit.ts` n'a aucune
entrée pour `contact.imported` (il connaît `contact.exported`), et le catalogue `fr.ts` aucune phrase pour ce geste.
`docs/manual.md` §22 annonce pourtant la famille « exports » et « import » parmi celles du journal.

**Non corrigé** : le fichier relève de `CRM-072` (le journal) et de l'unité de l'import ; `CRM-117` ne change pas le
produit. **Issue proposée** : une phrase « Contacts importés » et un détail qui reprend les quatre nombres, avec son test
unitaire de présentation. L'image `le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/journal.jpg` montre la ligne
vide ; elle sera reprise en `CRM-117` T5 si la correction arrive avant. Connecteur MCP : sans objet.

**Corrigée le 2026-10-31**, à la demande de la file des incohérences. La mesure a trouvé **quatre** gestes muets, et non un :
l'import de contacts et l'import d'affaires (`contact.imported`, `card.imported`, migrations 0137 et 0138), l'export CSV du
carnet et de la vue liste (`contact_list.exported`, `card_list.exported`, migration 0136) ; et la famille `import` manquait
au filtre « Famille ». L'écran dit désormais « Contacts importés », « Affaires importées », « Carnet exporté en CSV »,
« Affaires exportées en CSV », avec en détail les comptes d'un import (« Créées : 8 · ignorées : 1 · refusées : 1 ·
organisations créées : 4 ») ou le nombre de lignes d'un export, accordé par clé ; le filtre gagne « Imports »
(`docs/DESIGN_SYSTEM.md` §5.66). Preuves : unitaires de présentation (la liste des paires de la base, qui ne citait ni ces
quatre-là ni les trois de `webhook`, est complétée), suite i18n verte ; E2E `e2e/ui/journal-audit.spec.ts` 6/6 dont la
preuve neuve sur l'import du seed, capture observée. L'image du chapitre 22 du manuel est reprise avec `CRM-074` T3.


### INC-324 — La preuve OAuth du connecteur dépend de l'ordre des fichiers de la suite d'intégration

**CLOSE le 2026-10-31.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Doublon d'INC-319, reconnu le 2026-10-31 en relisant la file : le défaut y était consigné depuis le 2026-10-27, avec la même
cause et la même issue. Les deux entrées disent la même correction ; INC-319 en est la référence.*

*Constaté le 2026-10-31 par `CRM-074` T4, en rejouant toute l'intégration du connecteur.*
`mcp/tests/test_integration_oauth.py::test_un_droit_suffit_pour_entrer_dans_la_matrice_et_la_rls` affirme l'égalité
stricte des outils visibles de Farida, qui n'a que « Affaires ▸ Consulter ». Joué juste après
`test_integration_messagerie.py` — l'ordre alphabétique de la suite —, il voit en plus toute la famille `messagerie` : la
dernière preuve de messagerie venait d'ouvrir ces cases à Farida, et la visibilité calculée d'un compte sert
`DUREE_VISIBILITE_S` (2 s, `crm_mcp/politique.py`) — comportement voulu du connecteur. Mesuré : seul, le test est vert ;
messagerie puis OAuth, rouge, avec le fichier de messagerie d'avant `CRM-074` comme avec le nouveau.

**Le produit se conduit comme spécifié** ; c'est la preuve qui supposait une visibilité recalculée à chaque liste.
**Corrigée le 2026-10-31**, preuve seule : l'égalité stricte relit la liste jusqu'à trois fois la durée de la visibilité
avant d'être affirmée. Connecteur MCP : la preuve est la sienne ; aucun outil ne change.


### INC-325 — La visionneuse de `CRM-074` : « fenêtre modale » dans la spécification, « aucune modale » au design system

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-10-31 par `CRM-074` T3, à la relecture intégrale de `docs/DESIGN_SYSTEM.md` avant le code.*
`docs/SPEC-pieces-jointes.md` §5.2, validée par la décision 789, décrivait « une fenêtre modale large » ; le design system
refuse toute modale dans le produit (§5.10, §5.13, §5.23, §5.43, §5.46 et suivants). **Arbitré par le responsable** le même
jour (décision 791) : « Panneau dans le flux ». La spécification est révisée, le §5.80 du design system décrit le panneau.
Connecteur MCP : sans objet.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Arbitrée (décision 791) et livrée : `docs/SPEC-pieces-jointes.md` §5.2 est révisée (panneau dans le flux) et `docs/DESIGN_SYSTEM.md` §5.80 le décrit.


### INC-326 — Une pièce reçue garde `mail_attachments.card_id` nul quand son message est classé par la règle 1

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — mail : migration `0142` (le classement automatique écrit `mail_attachments.card_id`), pgTAP `0132` rouge puis 7/7, `ingestion.spec.ts` ; tranche `[P]` — en attente du constat du responsable en production.

*Constaté le 2026-10-31 par `CRM-074` T3, sur le seed.* Le courrier « Dossier de consultation — monitoring Vertuo », classé
dans son affaire par la règle 1 à la relève, porte `mail_messages.card_id` renseigné ; ses cinq pièces gardent
`mail_attachments.card_id` **nul**. Seul le classement manuel et le déclassement réécrivent cette colonne (migration 0109),
et l'archivage d'un envoi la pose (0106). La colonne est donc incomplète sur les pièces reçues classées automatiquement.

**Sans effet sur les droits** : la lecture d'une pièce et la politique de stockage suivent le **message** (0024, 0029).
**Contourné, non corrigé** : le fil de l'affaire lit les pièces par les messages de l'affaire, jamais par cette colonne
(`webapp/src/lib/pieces-jointes.ts`, `lirePiecesDesMessages`). **Issue proposée** : que le classement automatique écrive
aussi la colonne, et qu'une migration rattrape les pièces existantes — ou retirer la colonne, que plus rien ne lit ; à
arbitrer. Connecteur MCP : sans objet (il lit par le message).

**Arbitrée le 2026-11-01, décision 795** : écrire et rattraper — le classement automatique écrit la colonne, une
migration rattrape l'existant (tranche `CRM-055` INC-326).

**Diagnostic corrigé le 2026-11-01**, en préparant la tranche : le classement automatique recopie déjà l'affaire sur les
pièces (0109, `classer_message_automatiquement`). Mais `mail-sync` classe le message (`ingestion.py`) **avant** d'inscrire
ses pièces, si bien qu'il n'y en a encore aucune à recopier. La correction se place donc à l'insertion de la pièce,
qui hérite de l'affaire de son message ; c'est l'intention de la décision 795, la colonne exacte. Spécification :
`docs/SCHEMA.md`, « Migration `0142` ».

**Corrigée en développement le 2026-11-01** : migration `0142`. **Preuves** : pgTAP `0132`, d'abord rouge (4 sur 7),
puis 7/7, rattrapage de 11 pièces de la base de développement compris ; `e2e/mail/ingestion.spec.ts` (une pièce
réellement relevée sur un courrier classé par la règle 1 porte son affaire), rouge sans le déclencheur, vert avec ;
`npm run test:sql` 122 fichiers, 4610 assertions.

### INC-327 — `scripts/manuel/publier.sh --spark` ne s'exécute pas dans la cellule : il exige `jq` et ne fusionne pas les fichiers injectés

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-11-01, à la fenêtre de la décision 792 (`CRM-117` T6).* Joué dans la cellule après la livraison, le
script refuse avant toute écriture : « jq est introuvable ». La cellule n'a ni Node ni `jq`, et ses scripts n'emploient
que `sh`, `python3` et `openssl` (`docs/SPEC-deploiement-spark.md`, contrainte S5). Derrière ce refus, un second défaut :
sous `--spark`, le script lisait le port et la clé de service dans `ENV_FILE`, c'est-à-dire le `.env` du dépôt, absent de
la cellule, au lieu de la fusion des fichiers injectés (§4.1), comme `./runProd.sh --spark` et `amorcer-espace.sh`. Aucune
preuve ne jouait le script dans les conditions de la cellule : la publication n'avait été éprouvée que sur la pile de
développement.

**Corrigé** : les trois lectures et écritures JSON passent par `python3`, et `--spark` fusionne les fichiers injectés
(`P2ENJOY_ENV_FILE` la remplace pour un harnais). **Preuve** : `scripts/verify-spark.sh` §9 rejoue la cellule, avec des
fichiers injectés jetables, un `PATH` sans `jq` ni `node`, et une API de stockage simulée qui n'accepte que la clé de la
fusion. Elle échoue sur le script d'avant (trois anomalies, « jq est introuvable ») et passe sur le script corrigé :
518 fichiers déposés, l'objet obsolète retiré, le miroir exact, puis aucun retrait au second passage. Le mode de
développement est inchangé : 518 fichiers publiés sur la pile, et `e2e/api/manuel.spec.ts` passe à 9/9. **Le compte
attendu passe de 514 à 518** : `CRM-074` T3 a ajouté quatre images au chapitre 12, si bien que le manuel compte
483 images. Connecteur MCP : sans objet.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Corrigé le 2026-11-01, comme la fiche le dit. `scripts/verify-spark.sh` §9 (la cellule sans `jq`) passe : le harnais entier rendu 141 vérifications, aucune anomalie, le 2026-11-25.

### INC-328 — La dégradation « SITE_URL retirée du connecteur » de `verify-spark.sh` ne retirait plus rien au connecteur

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-11-01, en rejouant `scripts/verify-spark.sh` pour INC-327.* Le contrôle retirait la **première**
ligne `SITE_URL: ${SITE_URL}` de `docker-compose.yml`. Depuis `CRM-069` T4 (`ea8872c5`), `mail-sync` reçoit aussi
`SITE_URL`, et son bloc précède celui de `mcp`. La dégradation amputait donc `mail-sync`, laissait le connecteur intact,
et le contrôle rougissait (« dégradation non détectée ») sans qu'aucun défaut ne soit présent. **Corrigé** : la ligne est
cherchée à partir du bloc `mcp` (garde révisée, décision 51). `verify-spark.sh` passe à 112/112. Connecteur MCP : sans
objet.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Corrigé le 2026-11-01, comme la fiche le dit ; `scripts/verify-spark.sh` rendu 141 vérifications, aucune anomalie, le 2026-11-25.

### INC-329 — L'image MinIO de Chainguard ne s'extrait pas dans la cellule : un fichier à l'UID 65532, hors de la plage du démon rootless

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — cellule : image MinIO dérivée (décision 794), construite et prouvée en développement, `[P]` — en attente du constat du responsable à la prochaine livraison de la cellule.

*Constaté le 2026-11-01, en appliquant le §2.18 du contrat de déploiement (décision 793).* `./runProd.sh --spark` échoue au
tirage de `cgr.dev/chainguard/minio@sha256:7329…` : « failed to Lchown …/home/nonroot for UID 65532, GID 65532: invalid
argument (Hint: try increasing the number of subordinate IDs) ». Le démon Docker de la cellule tourne sans privilèges
pour `spark-docker`, avec une plage subordonnée de 64534 identifiants (`/etc/subuid`, `/etc/subgid`) : les UID 0 à 64533
du conteneur. L'image porte `/home/nonroot` à 65532, hors de cette plage. C'est la contrainte de la décision 571, déjà
rencontrée avec Realtime et levée par une image dérivée. INC-290 l'a manquée : sa preuve est faite sur le démon du poste,
qui a les privilèges, et aucune ne tire l'image sous la plage de la cellule.

**Aucun effet en production** : le tirage échoue avant toute recréation, et `minio` reste sain sur l'image de `quay.io`.
La production est relue telle quelle. Les §2.21 et §2.22, indépendants de MinIO, sont appliqués par une recréation
ciblée de `realtime`, `kong` et `caddy`. **Issue proposée**, à arbitrer par le responsable : (a) une image MinIO dérivée,
construite sur le poste et chargée dans la cellule comme celle de Realtime (décision 571), avec ses UID ramenés dans la
plage, et une preuve qui l'inspecte (`verify-spark.sh` §4) ; ou (b) élargir la plage subordonnée de la cellule, un
geste du propriétaire de l'hôte. Connecteur MCP : sans objet.

**Arbitrée le 2026-11-01, décision 794** : (a), l'image dérivée (tranche `CRM-090`, INC-290 / INC-329).

**Corrigée en développement le 2026-11-01** : `supabase/docker/minio-spark/Dockerfile` renumérote `nonroot` en 64532 sur
une copie de la racine (étape Alpine épinglée), puis recopie en une seule couche ; l'overlay emploie
`p2enjoy/minio-spark:RELEASE.2026-10-23T20-06-51Z` en `pull_policy: never` ; `livrer.sh` construit et transfère les deux
images dérivées. **Preuve** : `scripts/verify-spark.sh`, d'abord rouge (4 anomalies), puis 121/121. L'image part de
l'empreinte du développement ; aucune de ses 693 entrées de couche ne dépasse 64534 ; elle tient en une couche, avec la
configuration de la source ; `minio` et `mc` répondent ; le serveur démarre en `0:0` et se dit prêt, et le bucket se crée
deux fois ; la livraison simulée compare aussi cette image à celle de la cellule.

### INC-330 — Le manifeste des images du manuel recopie le secret de signature d'un webhook de développement

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-25 (décision 992)** : faux positif : le responsable ferme lui-même les deux alertes GitHub ; aucune réécriture de l'historique ; le manifeste ne recopie plus le secret ; écarté : réécrire l'historique.

*Constaté le 2026-11-01, sur deux alertes du secret scanning de GitHub (dépôt public), envoyées le 2026-10-31. L'alerte 1
porte sur le commit `ae9d20f6` (`CRM-073` T3), l'alerte 2 sur le commit `f60aaf87` (`CRM-117` T5).* GitHub classe la valeur
comme un secret de signature de webhook Stripe. Ce n'en est pas un. C'est le secret que le **module webhooks du CRM**
génère (`create_webhook_endpoint`, migration `0139` : `whsec_` suivi de 32 octets aléatoires en hexadécimal, la forme
qu'emploie aussi Stripe). La base de développement l'a produit quand le scénario `e2e/manuel/34-webhooks` a créé le
webhook « tst-crm073 Comptabilité », pointé sur `https://compta.example/webhooks/crm`, un domaine réservé.
`e2e/manuel/illustrer.ts` relève le contenu des champs visibles, et le champ du secret en faisait partie : le manifeste
`docs/manuel/images/manifeste.json` l'a retenu parmi les libellés de l'image `secret-de-signature`.

**Mesuré** : les deux commits portent deux valeurs distinctes, une par campagne. Le manifeste courant ne porte que la
seconde, et c'est le seul libellé de forme secrète parmi ses 479 entrées. Aucune des deux n'existe plus dans le Vault de
la base de développement (comparaison par empreinte SHA-256, sans lire la valeur), et le webhook n'y existe plus.
Aucune n'a été produite par la production, où chaque secret est tiré au hasard par la base de production elle-même.
Aucun compte Stripe n'est en jeu : le CRM n'emploie pas Stripe. **Rien n'est donc à révoquer ni à faire tourner.**

**Corrigé dans le dépôt** (choix de l'agent, `docs/SPEC-manual.md` §11.4) : `fusionnerManifeste` n'inscrit aucun libellé
de forme secrète, le manifeste est purgé, et le contrôle 5 de `scripts/verify-manual.sh` relit le manifeste. Prouvé le
2026-11-01. Les unitaires et la preuve du manuel sont rouges avant la correction et verts après. Rejoué dans le
navigateur, le scénario relève le champ du secret, et le manifeste ne le retient pas (tranche close, `docs/BACKLOG.md`).

**Reste à l'arbitrage du responsable** :
1. **Les deux alertes GitHub.** Issue proposée : les fermer avec la raison « faux positif ». Ce n'est pas un secret
   Stripe, et le secret de webhook du CRM qu'elles désignent est détruit. C'est un geste dans l'interface de GitHub, sur le
   compte du responsable.
2. **L'historique public** garde les deux valeurs (`ae9d20f6`, `f60aaf87`). Issue proposée : ne pas le réécrire. Ce sont
   des secrets de développement détruits, et une réécriture de `main` casserait le travail de toutes les sessions qui y
   poussent (`CLAUDE.md` §13 : seulement sur instruction explicite).

Connecteur MCP : sans objet.

**Arbitrée (décision 992), côté dépôt close le 2026-11-25** (tri de la session 30) : le manifeste des images ne porte plus aucune valeur `whsec_…` (`docs/manuel/images/manifeste.json`, 0 occurrence) et le contrôle 5 de `scripts/verify-manual.sh` le garde. **Reste, et c'est un geste du responsable seul** : fermer les deux alertes du secret scanning de GitHub en « faux positif » ; l'historique n'est pas réécrit.

### INC-331 — Trois scénarios d'interface supposent un état de base que le rejeu du seed et les campagnes déplacent

**CLOSE le 2026-11-28** — les trois scénarios (`journal-audit`, `webhooks`, `commentaires-gestes`) ont rendu vert à la campagne complète de `c9f4f073` (décision 1015) ; la correction de preuve de `publierDepuisLEcran` attend l'état par sondage.

*Constaté le 2026-11-01 par la campagne d'interface complète de `CRM-122` T2 (1033/1037), puis en rejouant seuls les
quatre échecs : trois échouent encore, le quatrième (`activites.spec.ts:283`, palier `sm-390`) passe.* La base de
développement venait de recevoir un rejeu du seed, le matin même : sa section « aujourd'hui » de Ma journée était
périmée. Elle avait aussi traversé une campagne API complète.
- `e2e/ui/journal-audit.spec.ts:71` attend **une** entrée « Imports » ; il en lit **4**. L'import du seed est journalisé
  à chaque passage du seed : le seed n'est pas idempotent pour le journal d'audit.
- `e2e/ui/webhooks.spec.ts:24` attend « Aucune remise » sur le second webhook semé ; il lit « Remise réussie ». Des
  gestes du seed rejoué ou des campagnes ont émis des événements que ce webhook écoute.
- `e2e/ui/commentaires-gestes.spec.ts:140` attend un commentaire semé jamais modifié ; il ne l'est plus.

**Aucun lien avec `CRM-122`**, qui ne change que la copie des captures. **Laissé en l'état** (`CLAUDE.md` §18 : ne pas
masquer). **Issue proposée** : que le seed rende ces trois états à chaque passage (une seule entrée d'import au journal,
les remises des webhooks semés, le corps du commentaire), comme il le fait pour l'inbox ; ou que ces scénarios
construisent eux-mêmes l'état qu'ils lisent. Une base reconstruite les fait passer en attendant. Connecteur MCP : sans
objet.

**Diagnostic corrigé le 2026-11-01** : les trois échouent **aussi sur une base reconstruite à neuf**, dans la campagne de
renouvellement de `CRM-122` T3. La cause n'est donc pas le rejeu du seed : ce sont les scénarios **antérieurs de la même
campagne**, qui importent, émettent des événements ou modifient le commentaire avant que ces trois-là ne lisent. Par
exemple, les imports de l'interface passent avant le journal d'audit. L'issue reste la même : que chacun construise ou
rende l'état qu'il lit.

**Deux des trois corrigés le 2026-11-02** (scénarios seuls, produit inchangé). `e2e/ui/journal-audit.spec.ts` cherche
l'import **du seed** par ses comptes exacts au lieu de compter toutes les lignes « Contacts importés ».
`e2e/ui/webhooks.spec.ts` **rend** l'état qu'il lit : les remises d'« Automate Refonte » sont retirées par la clé de
service avant la lecture. Les sept fichiers touchés passent 116/116 sur base reconstruite. **Reste** le troisième
(`commentaires-gestes`), qui demande à être rejoué dans l'ordre d'une campagne complète pour être constaté.

**Le troisième, mesuré le 2026-11-03.** Dans la campagne d'avant livraison, « la suppression exige une confirmation… »
a échoué parce que la relecture qui suit la publication n'a pas trouvé la ligne. L'identifiant valait donc `undefined`,
et la requête faite avec lui était invalide. Seul, le scénario passe. Les causes écartées par mesure : un écran
optimiste (aucun dans le code des commentaires) et une accumulation de commentaires sur l'affaire (zéro ligne : les
scénarios les effacent). La trace de l'échec a été écrasée depuis. **Correction de preuve** :
`publierDepuisLEcran` attend, par sondage, que la base porte le commentaire avant toute relecture, une attente sur un
état et non une temporisation. 8/8 seul. **Reste** : le constater dans l'ordre de la prochaine campagne complète.

### INC-332 — À 390 px, l'icône « Aide » faisait passer la cloche et l'identité sur une deuxième ligne de commandes

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-11-01 en observant la campagne de renouvellement de `CRM-122` T3 (`docs/captures/CRM-100/nouveau-channel-
editeur-bandeau-sm-390.jpg`, et 39 captures à 390 px décalées de 44 px).* Sous 1024 px, la décision 641 pose **une seule
ligne de commandes** (le tiroir, la recherche, la cloche, l'identité), puis le fil en dessous. `CRM-117` a ajouté
l'icône « Aide » à cette ligne. À 390 px, elle demandait alors 416 px pour 358, et l'aide, la cloche et l'identité
passaient sur une deuxième ligne, soit trois lignes d'en-tête. Aucune preuve ne mesurait le nombre de lignes : le
palier 390 de `e2e/ui/fil-ariane.spec.ts` vérifiait le titre et l'absence de défilement, pas la ligne.

**Corrigé** par la règle de la décision 679 (`docs/DESIGN_SYSTEM.md` §12.2) : quand la ligne manque de place, l'occupant
qui cède est un de ceux que l'écran porte ailleurs. Sous `md`, le nom de la session passe en `sr-only` : masqué,
toujours annoncé, l'avatar reste et l'adresse reste en infobulle. **Preuve** : le palier 390 de
`e2e/ui/fil-ariane.spec.ts` exige le nom en `sr-only` et la fin de ligne au niveau du tiroir. Rouge avant la
correction, vert après ; `fil-ariane`, `identites` et `connexion` 32/32 ; capture observée. Connecteur MCP : sans objet.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). En place : `webapp/src/app/Header.tsx` rend le nom de la session en `sr-only` sous `md` ; le palier 390 de `e2e/ui/fil-ariane.spec.ts` l'exige.

### INC-333 — Dans Firefox, le mois du rapport de temps ne se choisit pas

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Signalé par le responsable le 2026-11-01 : « impossible de choisir le mois du rapport de temps du personnel ».*
Le rapport mensuel de l'écran « Temps » (`docs/SPEC-temps.md` §7.3) et le bloc « Coût du personnel » de l'écran de
coûts d'un track (§7.5) choisissent leur mois par un `input type="month"` (`docs/DESIGN_SYSTEM.md` §5.54). **Firefox ne
connaît pas ce type** : il rend un champ texte, sans calendrier ni indication de forme. Mesuré sur le Firefox 157 du
poste : `input.type` vaut `"text"`.
- **Dans le rapport**, le champ est contrôlé par l'adresse. Chaque frappe partielle (« 2 », « 20 », « 202 ») écrit
  `?mois=2`, que `lireMois` rejette ; le champ revient aussitôt au mois du jour. Aucune saisie n'aboutit.
- **Dans le bloc du track**, chaque frappe partielle part en lecture avec un mois mal formé.

Dans Chromium, le contrôle natif fonctionne. Les preuves E2E, qui ne tournent que dans Chromium, le remplissaient par
`fill('2099-03')` : elles ne pouvaient pas voir le défaut.

**Corrigé** (décision 801, choix du responsable) : le patron de la navigation de semaine du même écran, « Mois
précédent », le mois en clair, « Mois suivant », « Ce mois-ci ». Le composant est partagé par les deux écrans. Le
bloc du track porte désormais son mois dans l'adresse (`?mois=AAAA-MM`), comme le rapport : sans cela, aucun mois
lointain ne s'atteindrait, et le rechargement le perdait. Les spécifications sont révisées dans le même changement
(`docs/SPEC-temps.md` §7.3 et §7.5, `docs/DESIGN_SYSTEM.md` §5.54). Connecteur MCP : sans objet, puisque
`crm_time_report` prend déjà sa période en paramètre.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Corrigé (décision 801) : le mois se choisit par « Mois précédent », le mois en clair, « Mois suivant », « Ce mois-ci » (`webapp/src/i18n/fr.ts`, `time.month.previous`). Non rejoué dans Firefox : les preuves E2E tournent dans Chromium.

### INC-334 — Le contrôle des classes prend une chaîne de comparaison pour une classe

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-11-01 pendant INC-333, sans lien avec lui.* `scripts/lib/classes-css.mjs` lit les chaînes d'une
expression `className`. Dans `webapp/src/app/ReglagesWebhooks.tsx`, `className={message.role === 'alert' ? … : …}`
lui fait lire `alert` comme une classe, qu'il déclare « absente du CSS produit ». Rejoué sur l'arbre de `HEAD`
(`6f8e8997`), le contrôle rend la même anomalie : l'étape 4 de `scripts/verify-webapp.sh` échoue depuis `CRM-073` T3.
Aucun rendu n'est faux, et le défaut ne touche que la preuve. **Non corrigé** : il sort de la tâche. Deux remèdes
possibles, à arbitrer : que le contrôle ne retienne que les branches d'un ternaire, ou que la comparaison sorte de
l'attribut.

**Corrigée le 2026-11-25** (lot A du tri, session 30). Une chaîne que `===`, `!==`, `==` ou `!=` touche est un opérande, jamais une classe ; l'opérande de gauche est couvert (`INC-184`). Même lot, mêmes preuves. Contrat §2.82.

### INC-335 — L'identité « par défaut » n'est lue par aucun envoi, et l'identité de service se mêle à celles de la personne

**CLOSE le 2026-11-02** — corrigée en développement (T1 à T3, migration `0149`) et livrée avec le lot de la décision 812 ; close au constat en production (décision 817).

*Signalé par le responsable le 2026-11-01 : il a pu mettre « par défaut » une adresse système et aussi une adresse
personnelle, et « quelque chose ne tourne pas rond ».* Mesuré sur le code et sur la base de développement :
- **La base tient son invariant.** Il y a un défaut par propriétaire et un pour le service (`0023`, index uniques
  partiels et trigger de rabattement) ; aucun doublon en base. Les deux défauts vus appartiennent à deux propriétaires
  différents.
- **Mais le défaut d'une personne n'est lu par aucun envoi.** Le formulaire d'envoi (`FormulaireEnvoi.tsx`) présélectionne
  la première identité triée par libellé (`lireIdentitesDisponibles`, `envoi.ts`), sans lire `is_default`. Le bloc
  d'armement d'une cadence (`BlocSequenceCard.tsx`) fait de même, et `crm_mail_send` refuse sans adresse dès qu'il y en
  a plusieurs. Le choix que les réglages offrent (`docs/SPEC-mail-subsystem.md` §22.1) n'a donc aucun effet.
- **Un administrateur voit l'identité de service parmi les siennes**, à l'envoi comme à l'armement, car la règle
  d'emprunt de `queue_outbound_email` et d'`armer_sequence_relance` la lui ouvre. Selon les libellés, elle peut être
  présélectionnée pour ses propres messages.
- **L'écran des réglages ne nomme pas le propriétaire** d'une identité. Sa case « Identité par défaut pour cet
  expéditeur » dit « expéditeur » là où la règle porte sur le propriétaire.

**Arbitré** (décision 805) : l'identité de service ne sert plus qu'aux envois automatiques, et la base la refuse à
l'envoi comme à l'armement. Les cadences déjà armées avec elle sont fermées par la migration. L'envoi présélectionne le
défaut de la personne, et les réglages nomment le propriétaire. Le correctif est inscrit au backlog. **Corrigée en
développement le 2026-11-02** (T1 à T3, migration `0149`) ; close au constat en production (lot de la décision 812,
décision 817).

### INC-336 — Des captures versionnées ne montrent plus leur sujet, ou saisissent un état transitoire

**CLOSE le 2026-11-02.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-11-01 en observant le premier renouvellement de `CRM-122` T3 (les 202 captures changées à 390 et 900 px,
observées une à une).* Les scénarios capturent la fenêtre sans amener le sujet dans le cadre. Depuis, la fiche d'une
affaire a gagné « Santé de l'affaire », « Étiquettes » et « Enregistrer comme modèle », et la vue liste ses filtres
d'étiquette, l'export et l'import : le sujet est sorti du cadre.
- **Sujet hors du cadre**, à 390 px : `CRM-022/identites-fiche`, `CRM-037/formulaire`, `CRM-042/liste-donnees-longues` et
  `liste`, `CRM-043/commentaire-long` et `panneau`, `CRM-044/fil`, `CRM-071/import-affaires-lectrice`,
  `CRM-081/filtre-sommeil-liste` ; à 900 px : `CRM-043/panneau`, `CRM-044/fil`.
- **État transitoire saisi** : `CRM-077/corbeille-md-900` (« En cours de mesure » au lieu de ce que l'objet retient) ;
  `CRM-081/groupement-fil-md-900` et `CRM-060/carnet-creation-md-900`, le tiroir en cours de fermeture, déjà dans les
  versions committées ; à l'inverse, `CRM-007/etat-chargement-1440` et `CRM-020/tracks-chargement-1440` devaient montrer
  l'état de chargement, et montrent la page déjà chargée.
- **À vérifier** : sur plusieurs fiches d'affaire capturées en défilement profond à 1440 px
  (`CRM-108/fiche-recette-par-le-connecteur`, `CRM-067/activites-lectrice`, `CRM-060/contacts-affaire-vide`), la colonne
  de droite, celle du fil, est vide là où la version committée montrait le fil.

**Aucune régression du produit** : le produit rend ce qu'il doit. Mais ces images ne prouvent plus ce qu'elles
nommaient (`CLAUDE.md` §16). **Issue proposée** : que chaque scénario amène son sujet dans le cadre (`scrollIntoViewIfNeeded`
sur l'élément nommé) et attende la fin de l'état transitoire (le tiroir fermé, la mesure rendue) avant `capturer`, puis
que ces captures soient renouvelées par `CAPTURES_UNITES`. Connecteur MCP : sans objet.

**Corrigé en partie le 2026-11-02.** Le sujet est amené dans le cadre avant `capturer` dans `formulaire`, `commentaires`
(deux scénarios), `timeline`, `liste-cards` et `filtre-sommeil`. Les captures de `CRM-037`, `CRM-042`, `CRM-043`,
`CRM-044` et `CRM-081` sont renouvelées par `CAPTURES_UNITES` : 102/102. Le rapport donne 21 images changées, toutes
observées (le sujet est dans le cadre à 390, 900, 1152 et 1440 px ; les écarts de 1 % sont des horodatages), et
25 images de bruit rendues. **Restent** les images de `CRM-007`, `CRM-020`, `CRM-022`, `CRM-060`, `CRM-067`, `CRM-071`,
`CRM-077` et `CRM-108`, dont les scénarios ne sont pas encore repris.

**Repris le 2026-11-02 (suite).**
- **Sujet dans le cadre** : `identites` amène le commentaire dans le cadre à 390 px.
- **Fin de l'état transitoire attendue** :
  - `corbeille` attend la fin de « En cours de mesure » ;
  - `groupement-fils` et `carnet-creation` attendent, sous 1024 px, que le tiroir de la barre latérale soit refermé ;
  - `coquille` **retient** sa réponse jusqu'après la capture, au lieu d'un retard fixe de 2,5 s.

Mesures : 88/88 et 32 images changées, observées. Pour `CRM-007/etat-chargement`, la capture est égale à sa version
committée : les squelettes sont à l'écran.

**« À vérifier », vérifié** : `CRM-060`, `CRM-067` et `CRM-108` montrent bien leur sujet (contacts, activités, recettes).
La colonne de droite y est vide parce que le fil, plus court que la colonne principale et non collant, s'est arrêté
avant elle. Ce n'est pas un défaut de capture. Rendre le fil collant serait une décision de `docs/DESIGN_SYSTEM.md`,
non tranchée ici.

**Reste** : `CRM-020/tracks-chargement`. Retenue, la réponse fait capturer le squelette du **démarrage** de
l'application, centré, au lieu de celui des tracks dans la barre latérale. Le scénario attend désormais le squelette
*dans* la barre latérale, et sera rejoué au prochain créneau sur la pile.

**Close le 2026-11-02.** La campagne de renouvellement d'avant livraison a capturé `CRM-020/tracks-chargement` avec la
coquille et ses trois squelettes de tracks dans la barre latérale. Les dix-sept images nommées par cette entrée montrent
désormais leur sujet ou l'état qu'elles nomment. La question du fil non collant reste ouverte pour
`docs/DESIGN_SYSTEM.md`.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Close le 2026-11-02, comme la fiche le dit. La question du fil non collant reste au design system, hors de ce registre.

### INC-337 — À 390 et 900 px, plusieurs pages se capturent décalées vers la gauche, leur texte coupé au bord

**CLOSE le 2026-11-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Constaté le 2026-11-01 par la même observation, identique dans les versions committées, donc antérieur.* Sur la fiche
d'un contact (« onction », « irecteur achats »), l'inbox, le catalogue de nœuds, les modèles d'emails, la corbeille et le
tableau des coûts, le contenu commence quelques pixels hors de la fenêtre. La même page n'est pas coupée dans une autre
capture (`CRM-060/fiche-contact-role-390`). Le décalage suit donc un défilement horizontal, sans doute provoqué en
amenant dans la vue l'élément d'un tableau plus large que la fenêtre. Les preuves de palier exigent une page sans
défilement horizontal, mais ne le mesurent pas au moment de ces captures. **À investiguer** : le défilement de la page ou du
`main` au moment de la capture, et le conteneur qui devrait le porter (`docs/DESIGN_SYSTEM.md` §7, §12.6). Connecteur MCP :
sans objet.

**Resserré le 2026-11-03**, sur les captures du renouvellement d'avant livraison (`9e64cb73`), observées par planche
(39 images à 390 et 900 px des écrans cités) :
- **Ne sont plus décalées** : la fiche d'un contact, l'inbox, les modèles d'emails, la corbeille et le tableau des coûts.
- **`CRM-077/corbeille-reaffectation-sm-390` n'est pas un défaut.** Le clic sur « Réaffecter », au bout de la ligne,
  fait défiler le **conteneur du tableau**, comme le veut `docs/DESIGN_SYSTEM.md` §12.6 ; la page, elle, reste en place.
- **Restent décalées, la page entière hors du bord** (titre compris) : `CRM-030/catalogue-liste-sm-390` et
  `CRM-060/fiche-contact-detachement-390`. Le scénario du catalogue capture dans une boucle qui **rétrécit** la fenêtre de
  1440 à 390 px sans recharger la page. Les preuves de palier ne mesurent que `document.documentElement`, jamais `main`.
  `CRM-030/catalogue-liste-md-900` montre en outre le tiroir en transition (le motif d'INC-336).

**Reste** : mesurer le défilement horizontal de `main` au moment de ces deux captures. La sonde est écrite ; elle n'a pu
tourner, le serveur d'interface étant occupé par une autre campagne. Alors seulement décider si `main` déborde (défaut du
produit, `docs/DESIGN_SYSTEM.md` §7) ou si seul le scénario garde un défilement d'une taille précédente.

**Close le 2026-11-03.** La sonde a tourné : `main`, le document et chaque élément sont à `scrollLeft = 0` aux quatre
paliers. **Rien ne défile** ; ce n'est donc pas un défaut du produit. Le décalage apparent du catalogue est le **tiroir
de la barre latérale en cours de fermeture** : il recouvre le bord gauche, c'est le motif d'INC-336. Le scénario attend
désormais le tiroir refermé sous 1024 px, et `CRM-030/catalogue-liste-sm-390` et `md-900` sont renouvelées et
observées : la page commence au bord, le tiroir est fermé.

`CRM-060/fiche-contact-detachement-390` est, comme la corbeille, le **conteneur du tableau** qui défile après le clic
sur « Détacher », au bout de la ligne (`docs/DESIGN_SYSTEM.md` §12.6) : ce n'est pas un défaut.

### INC-338 — La cible 3/6 de `CRM-013` attend `api_tokens.token_hash` de `CRM-073`, qui a livré des webhooks sans jeton d'API

**CLOSE le 2026-11-28** — la cible 3/6 est abandonnée avec les jetons d'API (arbitrage du responsable) ; `0015_colonnes_protegees.test.sql` et `verify-colonnes-protegees.sh` révisés ; **le harnais rejoué ENTIER sous verrou (`dd-370b`) : 60 contrôles, aucune anomalie**, pgTAP compris (41 assertions). Porteuse : session harnais (dd).

*Constaté le 2026-11-01 en relisant les entrées ouvertes de `CRM-013`.* La garde des colonnes protégées compte six cibles.
La cible 3/6 est figée par `supabase/tests/0015_colonnes_protegees.test.sql` (`hasnt_table('public', 'api_tokens', …
attend CRM-073)`) et par `scripts/verify-colonnes-protegees.sh`. Or `CRM-073` est devenue « Webhooks sortants signés »,
et elle est livrée sans aucune table `api_tokens`. Son secret vit dans Vault : `webhook_endpoints.secret_id` n'est qu'une
référence, et le secret n'est lisible par aucun client (migration `0139`, `app.webhook_nouveau_secret`). Aucune unité du
backlog ne prévoit plus de jetons d'API. Par ailleurs, l'entrée de `CRM-013` dit encore `audit_log` « due », alors que la
cible 5/6 est livrée et sa garde retournée (`CRM-072` T1, migration `0115`).

**Laissé en l'état** : changer une cible de la garde est un arbitrage (`CLAUDE.md` §5). **Issues possibles** : (a) clore la
cible 3/6 en la reportant sur le secret des webhooks, en prouvant qu'aucun client ne lit `vault.secrets` et que
`secret_id` ne s'écrit que par la fonction ; l'assertion d'absence d'`api_tokens` serait gardée comme témoin d'une unité
future ; (b) la garder telle quelle, en corrigeant seulement la référence à `CRM-073`. Connecteur MCP : sans objet.

**Résolue le 2026-11-01 par la décision 779**, rappelée par le responsable (« On avait pas dit que l'on supprimait le
API en faveur du MCP ? ») : les jetons d'API sont abandonnés, et la cible 3/6 l'est avec eux. L'assertion de
`0015_colonnes_protegees.test.sql` et le contrôle de `verify-colonnes-protegees.sh` sont **révisés**, pas retirés : l'absence
d'`api_tokens` est le témoin de la décision. Les deux restent à rejouer sur la pile.

### INC-339 — Les sous-harnais de `verify-droits-fins.sh` rendent des rouges antérieurs, que la sortie jetée cachait

**CLOSE le 2026-11-30 (décision 1092) : `verify-droits-fins.sh` ENTIER, rejoué par la session de livraison dans la campagne du lot `8f3da063e` : **44 contrôles, aucune anomalie, 5 449 s** — les sections 1 à 8 (dont les onze sous-harnais, `verify-migrations.sh` et `verify-stack.sh` compris) et la section 9 bornée à l'unité (`test:sql`, `test:unit`, `typecheck`, `types:check`, `build`, et les specs `droits-fins` / `droits-interface` en `api` et en `ui`).** *État du 2026-11-28 :* harnais : sous-harnais de `verify-droits-fins.sh` — Lot G, point (3) fait le 2026-11-28 ; restent (1) et (2), (4) (INC-374, en attente de décision), (5) et INC-376. Porteuse : session harnais (dd), Lot G.

*Relevé le 2026-11-01 par la session de `CRM-111` T1 ter.4, à la première course où `verify-droits-fins.sh` garde la
sortie de ses onze sous-harnais.* **Constats**, tous antérieurs à T1 ter et étrangers à lui :
1. **Comptes d'avant la dixième tranche de `CRM-077`** (`docs/SPEC-corbeille.md` §8.4 : une ligne en corbeille n'est
   lisible que par l'administratrice et l'auteur du retrait). `legacy-2023` est en corbeille dans le seed : la lectrice
   lit 4 tracks, le business developer 4/8/43 au lieu de 5/9/44. Rougissent : `verify-droits-fins.sh` §4 et §7,
   `verify-authz.sh`, `verify-tracks.sh` ligne d.
2. **Comptes figés avant des ajouts du seed** : `verify-channels.sh` (9 channels, 8 attendus), `verify-catalogue.sh` et
   `verify-workflows.sh` (4 déclencheurs du catalogue, 3 attendus ; 2 workflows globaux, 1 attendu — le workflow
   « checklists » de `CRM-068`).
3. **`verify-copie-workflow.sh`** : « après restauration, le business developer obtient encore 401 » — lecture non
   vérifiée : un jeton de 300 s expiré au terme d'une course longue.
4. **`verify-migrations.sh`** : la `0106` ne se rejoue pas sur l'état qu'elle produit (« function queue_outbound_email
   already exists with same argument types ») ; la `0125` et la `0132` convergent un vocabulaire sans la seconde garde
   (INC-239).
5. `verify-stack.sh` rend une anomalie, dont la cause est dans son journal.
**Comportement laissé inchangé**, aucune preuve assouplie. **Issue proposée** : réviser chaque compte sur la règle qui
l'a changé (décision 51), rendre la `0106` rejouable, poser la seconde garde dans la `0125` et la `0132`, et faire
renouveler le jeton de `verify-copie-workflow.sh` avant sa restauration. 
**Point par point, au 2026-11-26 — Lot G, `p2enjoy-crm-dd` (lecture des sources).** **(1) et (2)** : à réviser sur la règle qui a changé chaque compte, **nommés plutôt que comptés** quand le compte est une liste (comme `INC-373` l'a fait pour `verify-workflows.sh` — ses deux comptes sont **déjà corrigés**) ; `verify-catalogue.sh` (4 déclencheurs) et `verify-channels.sh` (9 channels) restent. **(3)** : cause **établie** — `verify-copie-workflow.sh` reconstruit la base dans une fonction définie **avant** ses jetons (l. 88-91) et la rappelle après ; le contrôle de `jetons-harnais.test.ts` (`INC-371`) ne la voyait pas, **limite de l'analyse que cette fiche lève** : le contrôle compte désormais comme opération longue l'appel d'une fonction dont le corps reconstruit sans redemander ses jetons ensuite. **(4)** : **non traité sans décision du responsable** — `0106`, `0125` et `0132` sont appliquées en production et figées par leur empreinte (décision 865) ; les réécrire est exclu ; le harnais peut les exempter de la preuve de rejeu, en le disant, ou une migration nouvelle peut poser ce qui manque : une question à lui poser. **(5)** : `verify-stack.sh` rend une anomalie dont la cause est dans son journal — à lire au premier rejeu. **Avancement du 2026-11-28 — point (3) FAIT.** Le contrôle `webapp/src/lib/jetons-harnais.test.ts` suit désormais les **fonctions qui reconstruisent** : ROUGE sur l'arbre d'avant (`verify-cards.sh`, `verify-channels.sh`, `verify-copie-workflow.sh`, `verify-droits-fins.sh` nommés, avec la ligne d'emploi et l'opération) ; la fonction de restauration de chacun **redemande les jetons déjà obtenus** après la reconstruction (sans masquer son statut) ; le contrôle est vert (4 cas d'analyse en plus, 36 tests des gardes de sources). **Rejeu sous verrous séparés (`--rapide`)** : `verify-copie-workflow.sh` — « et le refus est de nouveau opposé au business developer » **passe** (c'était le 401 « JWT expired » du point 3) ; `verify-cards.sh` — **44 contrôles, aucune anomalie** ; `verify-channels.sh` — ses seuls échecs sont les comptes périmés du point (2) ; **`verify-droits-fins.sh` n'a PAS été rejoué en entier** : `--rapide` n'est pas transmis comme borne à ses sous-harnais (`verify-tracks.sh --rapide` joue `npm run e2e:ui` en entier), l'arrêt a libéré le verrou à une session qui l'attendait depuis 2 h 30 — fiche `INC-376`. Sa correction des jetons est la **même** que celle des trois autres et le contrôle de sources la tient. **Point (2) fait le 2026-11-28** : `verify-catalogue.sh` NOMME les quatre déclencheurs du catalogue (`workflow_nodes_catalog_attribuer_position`, `_audit`, `_refuser_archivage_occupe`, `_set_updated_at`) ; `verify-channels.sh` NOMME les neuf channels du workspace du seed (le neuvième est « Checklists », `CRM-068`) et lit l'administratrice **dans ce workspace** (la lecture REST rend aussi le channel du second espace, « Studio Lumen », qu'elle lit : `10` au lieu de `8` ne disait rien d'une dérive des droits). `verify-workflows.sh` l'avait fait par `INC-373`. **Point (2) REJOUÉ le 2026-11-28** : `verify-catalogue.sh --rapide` — **code 0** (quatre déclencheurs nommés ; l'administratrice lit les huit nœuds de **son workspace** : la lecture REST rendait 15 nœuds, les sept du catalogue de « Studio Lumen » s'y ajoutant) ; `verify-channels.sh --rapide` — **code 0** (neuf channels nommés, lus dans le workspace du seed). **Point (2) CLOS.** **Point (1) — état du 2026-11-29.** *Causes mesurées* : `legacy-2023` est en corbeille et la dixième tranche de `CRM-077` (`docs/SPEC-corbeille.md` §8.4) ne la rend lisible qu'à l'administratrice et à l'auteur du retrait ; le seed complet crée un second workspace (« Studio Lumen », §54-§55) que l'administratrice administre aussi. **Fait et rejoué** : `verify-tracks.sh` (ligne d, tracks nommés) ; `verify-seed.sh` (workspaces NOMMÉS, lectures bornées au workspace du seed, n° 12 par comparaison avant/après) — **52 contrôles, aucune anomalie** (quatre avant) ; `verify-authz.sh` (l'administratrice lit le total, le business developer ses lignes VIVANTES du workspace du seed, calculées par SQL) — **code 0**. **`verify-droits-fins.sh` — corrigé, rejoué en partie seulement** : tracks nommés (4 hors corbeille pour la lectrice et le business developer, 5 pour l'administratrice) ; sections 1 à 5 et la **dégradation 1 verts**, puis **INTERROMPU** par mon veilleur au cours de la section 6 (incident consigné, décision 1040) : les dégradations 2 et 3, la section 7 (restauration) et la section 8 (onze sous-harnais) ne sont **PAS rejouées** ; **la campagne de la session de livraison le jouera en entier**. **Un vrai défaut de preuve, mesuré** (transaction annulée, rôle `authenticated`) : la dégradation 1 DISCRIMINE (la lectrice lit 4 tracks sous la politique réelle, 5 sous `is_workspace_member`) mais ce qu'elle rouvre est `legacy-2023`, en corbeille, et non « le track masqué » — depuis la migration 34 son channel rouvert rend `conseil-ia` visible dans les deux états ; son message et son commentaire le disent désormais. **Point (5) — `verify-stack.sh`, NON REPRODUIT le 2026-11-29** : rejoué sous verrou (`dd-339-5-stack`), **64 vérifications, aucune anomalie, en 21 s** (lecture seule : il n'arrête rien). L'anomalie du 2026-11-01 n'a jamais eu sa cause relevée — son journal était jeté, c'est tout l'objet de cette fiche — ; depuis `INC-304` (décision 701) `verify-droits-fins.sh` **garde** la sortie de chaque sous-harnais et en cite la fin à l'échec, et aucun de ses rejeux récents n'a rendu d'échec pour `verify-stack`. **Je ne le déclare pas corrigé** : intermittent non expliqué, à rouvrir avec son journal à la prochaine occurrence. **Reste** : le rejeu entier de `verify-droits-fins.sh` (campagne de livraison), (4) (`INC-374`, chez le responsable). **Statut : ouverte (Lot G), sauf le point 4 en attente de décision.**

### INC-340 — `last_sync_at` n'est écrite par aucune relève, alors que l'écran d'état de `CRM-059` la donne pour « écrite par la relève elle-même »

> **CLOSE le 2026-11-06** : le correctif est livré avec `CRM-127` T2 (migration `0151`, décision 852, révision `b9fa4d11`) ;
> `CRM-059` passe `[P]`, le constat du responsable en production restant dû.

*Relevé le 2026-11-02, en lisant le code sans l'exécuter, en réponse au responsable : en production, la messagerie
entrante est affichée « En attente » depuis des heures.* **Constats** :
1. **Aucun écrivain.** Dans `mail-sync/src` et `supabase/migrations`, `mail_inbound_accounts.last_sync_at` n'est que
   **lue** : pour trier les comptes de la veille (`postgrest.py`, `lire_comptes_a_veiller`, `order=last_sync_at.asc.nullsfirst`)
   et pour l'écran d'état (`0031`, `mail-etat.ts`). `enregistrer_progression` n'écrit que `sync_state`, délibérément.
   Les seules écritures du dépôt sont des `PATCH` de scénarios E2E (`e2e/ui/etat-messagerie.spec.ts`,
   `e2e/manuel/11-boites-identites.spec.ts`, `e2e/manuel/13-etat-messagerie.spec.ts`), qui posent la valeur à la main.
2. **La spécification promet le contraire.** `docs/SPEC-mail-subsystem.md` §20.7 : « Dernière relève réussie —
   `last_sync_at`, écrit par la relève elle-même ». `CRM-059` est `[x]`. L'écran d'état affichera donc « Jamais relevée »
   pour toute boîte, qu'elle soit relevée ou non. La veille, elle, trie toujours sur une colonne nulle partout.
3. **Déjà vu, jamais porté.** INC-191 (précision `CRM-088`) a mesuré `last_sync_at` nulle sur les trois boîtes après une
   relève réelle, et l'a dite « qu'aucune unité ne remplit encore ». `scripts/verify-mail-inbound.sh` §4 la fige comme
   absence. Aucune unité du backlog ne la prend.
4. **« En attente » n'est pas un état de réception.** Le libellé est `status = 'pending'`, que seule la route interne de
   test de connexion fait évoluer (§13.5, §14.4). L'écran des réglages ne la déclenche pas (§21.1, §22.1). Une boîte créée
   depuis l'écran reste donc « En attente » indéfiniment, que la relève fonctionne ou non, et rien de ce que montre
   l'interface ne permet aujourd'hui de savoir si la production reçoit.

**Comportement laissé inchangé.** **Issue proposée** : que la relève réussie écrive `last_sync_at` (par une fonction
réservée à `service_role`, la colonne restant fermée à `authenticated`) ; que l'absence figée de
`verify-mail-inbound.sh` soit retournée en preuve de cette écriture ; et que `CRM-059` repasse `[~]` jusque-là.
L'arbitrage revient au responsable, avec la question du bouton « Tester la connexion » (entrant et sortant) qu'il a
demandé le même jour et les deux questions du connecteur MCP. **Statut : ouverte.**

**Arbitrée le 2026-11-02 (décision 816)** : le correctif proposé est retenu, et porté par `CRM-127` avec le bouton
« Tester la connexion » (`docs/SPEC-mail-subsystem.md` §23). Connecteur MCP : non. `CRM-059` repasse `[~]`. **Ouverte**
jusqu'à la livraison de `CRM-127` T2.

### INC-341 — les envois du connecteur MCP partent directement, alors que la règle du responsable exige une relecture

> **CLOSE le 2026-11-04** (décision 835) : `CRM-128` livrée et constatée en production par le responsable.

*Relevé le 2026-11-03 par la session de `CRM-111` T6 (décision 821).* **La règle**, énoncée par le responsable : « les
envois par MCP ne partent JAMAIS direct et aucun détournement possible ; ils finissent dans une file de mails préparés
qui nécessitent une interface web pour relecture et envoi. Les relances auto ne passent pas par cette interface. »
**Le code** : `crm_mail_send` (`mcp/crm_mcp/outils/messagerie.py`) appelle `public.queue_outbound_email`, qui inscrit le
mail dans `mail_outbox` par `app.mail_outbox_inserer` ; `mail-sync` l'expédie sans aucune relecture humaine. Aucune
table, aucun état, aucun écran de mails préparés n'existe (recherche dans le schéma, `docs/SPEC-mcp.md`,
`docs/SPEC-mail-subsystem.md`, le backlog). `docs/SPEC-mcp.md` §9.2 *decies* décrit l'envoi direct. **Conséquence** : un
assistant piloté par une personne peut aujourd'hui expédier un courrier au nom de l'espace sans qu'un humain le relise.
**Comportement laissé inchangé** dans `CRM-111` (hors de son périmètre). **Correction proposée** (à arbitrer) : une unité
dédiée — une file de mails préparés (`mail_drafts` ou un état `awaiting_review` de `mail_outbox`, refusé à
l'expédition par la base, jamais par la seule interface), `crm_mail_send` qui y écrit, un écran web de relecture et
d'envoi, l'envoi réservé à l'interface, les relances automatiques inchangées ; les deux questions MCP de `CLAUDE.md`.

**Arbitrée le 2026-11-03** (décisions 827 et 829) : l'unité `CRM-128`, spécifiée par `docs/SPEC-mails-prepares.md`.
L'incohérence reste ouverte jusqu'à la livraison de `CRM-128` T3 (le connecteur cesse d'envoyer) et T2 (la base refuse).
**Livrée le 2026-11-03** (décision 834, révision `52da28ac`) : la migration `0162` et l'image `mcp` sans `crm_mail_send`,
relues en production — deux déclencheurs `%refuser_connecteur`, `crm_mail_prepare` dans l'image. Elle se clôt sur le
constat du responsable : un assistant qui prépare un mail, la relecture dans l'inbox, la mise en file. **Constat
favorable le 2026-11-04** (décision 835) : close.

### INC-342 — cinq preuves dépendent de l'état accumulé de la base de développement partagée

**CLOSE le 2026-11-28** — les cinq preuves de la fiche sont vertes ; `connecteur-organisations.spec.ts:70` ne se reproduit pas (les treize preuves `connecteur-*` et `plateforme-mcp` rejouées dans l'ordre : 31/31) ; « Ma journée » après minuit est la même cause qu'INC-278 (le seed est celui de son jour), en attente du responsable. Si l'effet d'ordre reparaît, il rejoint INC-310.

*Relevé le 2026-11-03 par la session de `CRM-111` T8 (campagnes E2E complètes avant et après le seed du §36).* Ces
preuves comptent ou positionnent des lignes que les campagnes successives accumulent sans les retirer, et ne sont vertes
que sur une base fraîchement reconstruite :
- `e2e/api/inbox-lecture.spec.ts:106` — les lectures de messages laissées par les preuves de l'inbox (Camille a lu des
  messages hors des cibles du test) ;
- `e2e/ui/etat-messagerie.spec.ts:62` — « Jamais relevée » sur la boîte système, qu'une relève a depuis datée ;
- `e2e/ui/plateforme-mcp.spec.ts:195` — la ligne du journal MCP du seed, repoussée par les appels des campagnes ;
- `e2e/ui/webhooks.spec.ts:25` — la remise semée, repoussée par les remises « Affaire créée » des affaires jetables ;
- `e2e/ui/premier-lancement.spec.ts:182` — l'instabilité clavier déjà connue.
**Mesuré** : quatre échouaient déjà dans la campagne de `CRM-111` T7.5, avant le seed du §36 ; aucune ne lit les
affaires du §36. **Comportement laissé inchangé.** **Corrections proposées** (à arbitrer) : rendre ces preuves
indépendantes de l'accumulation — cibler leurs propres lignes plutôt qu'un rang ou un compte global, et retirer ce
qu'elles écrivent — ou reconstruire la base (`./resetMe.sh`, destructeur, à coordonner entre les sessions) avant une
campagne de constat.
**Complété le 2026-11-03 par la campagne de livraison du lot 0162, 0163, mcp et webapp (session 4522fa9c)** :
- la cause de `inbox-lecture.spec.ts:106` est nommée : `e2e/ui/pieces-jointes.spec.ts` ouvre `<seed-pieces-jointes@…>`
  sous Camille, ce qui le marque lu, et ne rend pas la lecture ; toute campagne qui joue `ui` avant `api` la fait rougir ;
- `supabase/tests/0064_preferences_notifications.test.sql` rougit sur une préférence `mention` de Driss laissée par une
  preuve — **cause trouvée et corrigée le même jour** : `e2e/manuel/05-notifications.spec.ts` décoche puis recoche la case,
  ce qui écrit `in_app = true`, une ligne que le seed ne porte pas ; le scénario la retire désormais par la clé de service ;
- `e2e/manuel/13-etat-messagerie.spec.ts:19` (« Jamais relevée ») et `e2e/manuel/34-webhooks.spec.ts:108` (l'historique ne
  tient plus dans la fenêtre) ont la même cause que leurs sœurs de `e2e/ui` ; les images du manuel régénérées sur la base
  accumulée faisaient rougir sa garde (journal d'audit, « Aucune remise ») : elles n'ont pas été reprises.
- *Le 2026-11-04, deux campagnes de suite* : `e2e/ui/connecteur-organisations.spec.ts:70` rougit dans la campagne
  (« Unknown tool: 'crm_organization_create' ») et passe seul — une preuve jouée avant elle laisse la matrice du connecteur
  sans la case de la famille « Organisations » ; effet d'ordre, non une régression ; et « Ma journée » (`e2e/ui/ma-journee.spec.ts:64`,
  `e2e/api/ma-journee.spec.ts:363`) rougit dès que la campagne passe minuit après le seed : la section « Aujourd'hui » du
  seed est celle de son jour.

**Corrigée en partie le 2026-11-25** (session `p2enjoy-crm-7a`, lot D du backlog, à la demande de la session de livraison) : trois des preuves
cessent de dépendre de l'état accumulé, **sans relâcher une assertion** —
- `e2e/ui/webhooks.spec.ts` : l'historique de « Tableur commercial » n'affiche que les 50 remises les plus récentes, et les deux remises
  semées sortaient de la fenêtre (mesuré : 109 remises accumulées, le test rouge sur `nth(48)`) ; la preuve ramène l'historique de ce
  webhook à ses deux remises semées (les plus anciennes, dont la nature est vérifiée) avant de le lire, et ne retire plus que la remise
  qu'elle a renvoyée (par `redelivery_of`), non toute remise renvoyée de la base ;
- `e2e/manuel/34-webhooks.spec.ts` (le même état, helper `ramenerAuxRemisesSemees` de `e2e/manuel/outils.ts`) ;
- `e2e/api/inbox-lecture.spec.ts` : le compte des non lus se mesure sur l'affaire du message classé seule (la somme de toutes les
  affaires comptait des lectures laissées ailleurs : attendu 4, reçu 3), l'état de lecture de **chaque message de l'affaire** étant posé puis rendu.
**Preuves** : rouges avant sur l'état accumulé réel ; vertes après, puis vertes sur 60 remises ajoutées de force avant chaque passage (le
scénario manuel ancien, rejoué dans les mêmes conditions, est rouge), puis `inbox-lecture` verte après `pieces-jointes` (qui lit le message
du seed). `webhooks-remise` (API) est verte, sans changement : ce n'était pas la même cause. **Les deux dernières, le 2026-11-25 (7a)** : `e2e/ui/plateforme-mcp.spec.ts:195` — le journal des appels, paginé par 50 du plus récent au plus ancien, ne montrait
plus le refus du seed (le plus ancien) dès que les campagnes avaient ajouté des refus du CRM (494 mesurés) ; la preuve tourne les pages par le bouton de l'écran
jusqu'à le trouver, sans retirer une ligne du journal ni relâcher une assertion (rouge avant, 6/6 vert après). `etat-messagerie.spec.ts:62` : déjà corrigée par
`CRM-127` T2 / INC-340 (la boîte système est relevée, la preuve n'exige plus « Jamais relevée ») ; `premier-lancement.spec.ts:182` : verte sur quatre passages de suite
(l'instabilité clavier n'est pas reproduite ; aucune dépendance de l'état accumulé). **Les cinq preuves de la fiche sont vertes. Reste ouvert, hors des cinq** : l'ordre des preuves
de connecteur (`connecteur-organisations.spec.ts:70`) et « Ma journée » après minuit, relevés le 2026-11-04.

### INC-343 — la veille de `mail-sync` écrit `panne` et `account_id`, que le formateur du journal écarte

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-03 pendant la livraison des migrations 150 à 160 ; ouverte : comportement inchangé.*

**Le constat.** `mail-sync/src/mail_sync/veille.py` journalise un échec de relève par
`journal("veille_compte_echoue", account_id=…, panne=type(erreur).__name__)` : le compte et le type de la panne,
jamais le message. Mais `JsonFormatter` (`mail-sync/src/mail_sync/structured_logging.py`) n'écrit que les champs de
`SAFE_FIELDS`, où ni `panne` ni `account_id` ne figurent. La ligne publiée ne garde que `event`, `level`, `service` et
`timestamp` : rien ne dit quel compte échoue, ni pourquoi. `veille_source_indisponible` perd sa `panne` de la même façon.
En production, l'unique compte entrant (`pending` depuis le 2026-11-01, `last_error` vide, aucune relève réussie)
produit cette ligne à chaque tour, et le diagnostic n'est possible qu'en lisant la base.

**Pourquoi ce n'est pas tranché ici.** La correction touche la liste des champs admis au journal, un contrat
d'observabilité (`CLAUDE.md` §20), et dépasse la livraison en cours.

**Correction proposée** : admettre `account_id` et `panne` dans `SAFE_FIELDS` — un identifiant et un nom de classe
d'exception, ni secret ni donnée personnelle —, avec un test du formateur qui lise la ligne d'un échec de veille ; puis
reconstruire l'image `mail-sync`.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Corrigée : `account_id` et `panne` figurent dans `SAFE_FIELDS` (`mail-sync/src/mail_sync/structured_logging.py`), avec `mail-sync/tests/test_veille_echecs.py`. L'image `mail-sync` part avec la prochaine livraison qui la reconstruit.

### INC-344 — `compare_workflow_versions` ignore les champs communs exigés : « différentes », et rien de listé

**CLOSE le 2026-11-03.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-03 par la session 3a en préparant `CRM-112` T2.c.2 ; livré en production avec la migration 157 le même
jour (décision 827) ; corrigée par la migration `0161` (pgTAP `0150`), **livrée le 2026-11-03 (décision 828) : close** —
registre de production à 159 lignes, la 161 en dernier, relu en lecture seule.*

**Le constat, mesuré** (transaction annulée sur la pile de développement). Depuis la `0157`, la composition photographiée
d'une version porte `required_common_fields` quand le workflow exige un champ commun, et l'empreinte en dépend. Mais
`compare_workflow_versions` ne compare que six collections, dont celle-ci est absente : deux versions qui ne diffèrent
que par une exigence de champ commun rendent `identical: false` avec un résumé `0 / 0 / 0`. L'invariant que la fonction
écrit elle-même — « deux empreintes égales imposent six collections vides, et deux empreintes différentes imposent au
moins un écart » — est faux. `compare_workflow_with_source` ne voit pas non plus une exigence retirée d'une copie.

**Portée en production.** Le cas ne naît que d'une exigence de champ commun : après la livraison du 2026-11-03, seule
l'acceptation d'une suggestion de l'assistant qui en porte une (`0160`) peut la poser ; l'éditeur ne l'offre qu'avec
`CRM-112` T3.b.

**Correction** : la collection `required_common_fields` dans les deux comparaisons et dans le document naturalisé
(`app.workflow_composition_naturel`), identité `(transition_id, common_field_id)` pour les versions et `(from_node_id,
to_node_id, common_field_key)` pour la copie ; la liste fermée de la webapp et son titre. Migration `0161`, avec T3.b.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Close le 2026-11-03 (décision 828), migration `0161`, livrée en production comme la fiche le dit.


### INC-345 — six harnais de la messagerie et le README supposent un pytest de l'hôte ; une dégradation s'y dit « vue » sans test

**CLOSE le 2026-11-10.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-06 (décision 867)** : une unité dédiée, `CRM-132`, rend les six harnais probants sur tout poste.
**Close le 2026-11-10 avec `CRM-132`** (session 152dd27d, p2enjoy-crm-d9) : les six harnais passent par `scripts/lib/pytest-mail-sync.sh` ;
une dégradation n'est « vue » que sur le code 1 de pytest, et « NON PROUVÉE » sinon. Preuves : les six harnais rejoués verts, et une
mutation qui les fait rougir. Le README documente `pytest_mail_sync`.

*Relevé le 2026-11-05 par la session d5b44a2d (p2enjoy-crm-30) en rejouant `scripts/verify-mail-inbound.sh` pour `CRM-127`
T2 (décision 847). Corrigé pour ce seul harnais ; **ouverte** pour les autres, hors de la tranche autorisée.*

**Le constat, mesuré.** L'hôte de développement n'a ni `.venv` à la racine ni `pytest`, et ne peut pas en créer : Python
3.14 sans `ensurepip`, aucun `pip`. Les harnais jouent `"$PYTHON" -m pytest mail-sync/tests` avec `PYTHON=python3` à
défaut de `.venv` : pytest rend « No module named pytest », code 1. Deux effets :
- la preuve pytest et sa restauration rougissent, sans rien dire du produit ;
- **plus grave, une dégradation Python se déclare « vue »** : le harnais n'exige qu'un code non nul, qu'un pytest absent
  fournit. Le contrôle de non-complaisance devient un faux vert.

**Portée** : `verify-mail-sync.sh`, `verify-mail-outbound.sh`, `verify-mail-envoi.sh`, `verify-mail-dossiers.sh`,
`verify-mail-ingestion.sh`, `verify-mail-resilience.sh` emploient la même forme (`verify-mcp.sh` joue son pytest dans
l'image `--target dev`, et n'est pas touché). Le README §7 (« `pytest mail-sync/tests` … 40 tests ») ne décrit plus ni le
compte (289 le 2026-11-05) ni l'hôte réel.

**Correction proposée** : `scripts/lib/pytest-mail-sync.sh` (`pytest_mail_sync`, écrite pour `CRM-127` T2) joue la suite
dans le `.venv`, sur l'hôte, ou à défaut dans un conteneur jetable de l'image de base de `mail-sync/Dockerfile` ; elle rend
le code de pytest, et 125 pour une installation impossible. Les six harnais l'adoptent, et chaque dégradation Python
exige le **code 1** ; le README §7 nomme la bibliothèque. À arbitrer : par quelle unité, et si le conteneur jetable devient
la voie documentée plutôt que le `.venv`.

### INC-346 — l'accueil d'un espace qui a des channels dit qu'aucun channel n'est disponible

**CLOSE le 2026-11-06.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-05 par la session 152dd27d (p2enjoy-crm-ac) en observant les captures de `CRM-112` T6
(`docs/captures/CRM-112/recherche-par-champ-xl-1440.jpg`) ; cause localisée par la session de livraison (p2enjoy-crm-54).
**Ouverte** : la correction est une décision du responsable, et le comportement reste inchangé.*
**Arbitrée le 2026-11-06 (décision 858)** : deux textes selon le cas — l'état vide pour un espace réellement sans channel,
un texte neutre sinon ; aucun outil MCP. Correction portée par `CRM-129`.
**Close le 2026-11-06 avec `CRM-129`** (session 4891a451, p2enjoy-crm-2f ; décision 859) : l'état vide ne paraît que si
l'étape « channel » du guide compte zéro ; sinon « Choisissez un channel ». Preuves : unitaires, `e2e/ui/accueil-channels.spec.ts`,
`docs/captures/CRM-129/`. La barre d'onglets, qui dit encore « Aucun channel » hors d'un track, est un autre écran : INC-348.

**Le constat.** Connectée sur l'espace du seed, qui porte trois tracks et leurs channels, l'administratrice ouvre `/` et lit
« Aucun board à afficher » puis « Un board affiche les cards d'un channel. Aucun channel n'est disponible dans cet espace
de travail. » La seconde phrase est fausse : les channels existent, et la barre latérale les montre.

**La cause.** `AccueilDemarrage` (`webapp/src/app/GuideDemarrage.tsx`, l. 583 à 595) rend l'état vide `route.board.empty`
dès que le guide de démarrage est fini ou masqué, et aussi sans session. Ce texte vient de `CRM-020`, quand l'accueil ne
rendait un board que si l'espace avait des channels ; il affirme depuis une absence que l'écran ne mesure pas.

**Ce qui contredit quoi.** `docs/DESIGN_SYSTEM.md` §5.8 et §5.51 : un état vide dit ce qui manque, et nomme l'écran qui le
comble ; ici rien ne manque, et le texte ne mène nulle part. `CLAUDE.md` §18 : une valeur par défaut trompeuse.

**Pistes, à arbitrer** : un texte d'accueil qui invite à choisir un track ou un channel dans la barre latérale ; ou un accueil
qui ouvre le premier board lisible ; ou garder l'état vide pour un espace réellement sans channel, et un autre texte sinon.

### INC-347 — `scripts/verify-scripts.sh` rougit de deux dérives depuis le 2026-10-26 : élévations hors liste et port hors gabarit

**CLOSE le 2026-11-10.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-06 (décision 865)** : 0107 et 0127 nommées dans la liste close ; toute nouvelle politique de Storage
s'écrit sous `postgres` ; le motif corrigé au DAT et au harnais.
**Close le 2026-11-10** (session 152dd27d, p2enjoy-crm-d9, suite d'INC-347) : `MARQUEURS_ATTENDUS` nomme 0018, 0029, 0074,
0107 et 0127, avec la mesure et la règle pour la suite ; le DAT corrigé. `scripts/verify-scripts.sh` rejoué en entier : 115
vérifications, aucune anomalie.

*Relevé le 2026-11-06 par la session d5b44a2d (p2enjoy-crm-c2) en rejouant le harnais en entier pour `CRM-001`. **Ouverte** :
rien n'est modifié, la correction touche une liste de sécurité et le contrat du gabarit, hors de la tâche confiée.*

**Le constat, mesuré** (115 vérifications, 2 anomalies) :
1. **« marqueurs de rôle de migration inattendus »** : `0107_envoi_pieces_jointes_stockage.sql` (`CRM-058` T2, 787257b9) et
   `0127_lecture_du_manuel.sql` (`CRM-117` T2, 26e78598) portent `-- @migration-role: supabase_admin`, que la liste close
   `MARQUEURS_ATTENDUS` du harnais ne nomme pas (elle s'arrête à 0018, 0029, 0074). Leurs en-têtes motivent l'élévation —
   une politique sur `storage.objects`, propriété de `supabase_storage_admin`, « le patron exact de la migration 29 » —, mais
   la liste n'a pas été révisée avec elles : le contrôle qui doit refuser toute élévation non nommée rougit depuis.
2. **« variables consommées par Compose et absentes du gabarit : `WEBAPP_PREVIEW_PORT` »** : `docker-compose.dev.yml`
   (`SSO_DEV_PREVIEW_REDIRECT_URI`) la lit depuis `CRM-115` T4 (cb77357e), `scripts/lib/emplacement.sh` l'écrit dans `.env`,
   et `.env.example` ne la déclare pas.

**Correction proposée** : (1) relire les deux migrations, et si leur seule élévation est la politique de Storage annoncée,
les ajouter **nommément** à `MARQUEURS_ATTENDUS`, le libellé du contrôle suivant (« pg_cron, les politiques de Storage et
les fonctions auth.* ») ; (2) déclarer `WEBAPP_PREVIEW_PORT` dans `.env.example` avec rôle, format, caractère facultatif
et valeur d'exemple (4173). À arbitrer : l'unité qui porte ces corrections.

**Point 2 — corrigé le 2026-11-06** (session d5b44a2d, à la demande de la session de livraison) : `WEBAPP_PREVIEW_PORT` est
déclarée dans `.env.example`, **facultative à exemple vide** (« Requise : non — vide ou absente, elle vaut 4173 »). Un exemple
non vide l'aurait rendue obligatoire pour `env_validate`, qui passe AVANT l'écriture des ports d'emplacement dans
`runDev.sh`, et refuserait tout `.env` qui ne la porte pas — celui de production d'abord, où elle est sans objet. Les deux
lecteurs replient déjà le vide sur 4173 (`emplacement_ports_base`, `verify-emplacements.sh` §1, `e2e/env.ts`).
`verify-scripts.sh` : l'anomalie n'est plus relevée (115 vérifications, 1 anomalie, le point 1).

**Point 1 — MESURÉ le 2026-11-06, la liste N'EST PAS ÉLARGIE** (décision du responsable, garde de sécurité). Sur la base de
développement, image épinglée `supabase/postgres:17.6.1.136` :
- `storage.objects` appartient à `supabase_storage_admin`, `postgres` n'est ni superutilisateur ni membre de ce rôle ;
- **et pourtant `postgres` y crée une politique** : `create policy … on storage.objects` réussit sous `postgres`, dans une
  transaction annulée. La cause est `supautils` : `supautils.policy_grants` accorde à `postgres` la création de politiques
  sur `storage.objects` (et sur les autres tables d'`auth`, `realtime` et `storage`). **La phrase « MESURÉ le 2026-08-11 :
  `postgres` ne peut donc pas y créer de politique » de la migration 0029 n'est plus vraie sur cette image** ;
- 0029, 0107 et 0127 ne créent, sous `supabase_admin`, **que** des politiques de `storage.objects` (`drop policy if exists`,
  `create policy`, `comment on policy`), précédées d'une garde qui exige `current_user = supabase_admin` : aucune fonction,
  aucun `SECURITY DEFINER`, aucun `grant` ;
- les trois sont appliquées en production, et le runner fige chaque fichier appliqué par son empreinte SHA-256 : on ne peut
  pas retirer leur marqueur.

**Recommandation, à porter au responsable** : (a) nommer **0107 et 0127** dans `MARQUEURS_ATTENDUS`, puisqu'elles sont
figées, appliquées, et qu'elles ne font sous `supabase_admin` que ce que leur en-tête annonce ; (b) **fermer la porte pour
la suite** : toute nouvelle politique de Storage s'écrit sous `postgres`, sans marqueur — l'élévation n'est plus nécessaire
sur l'image épinglée —, et le commentaire du harnais le dit, avec la mesure ; (c) corriger le motif écrit dans `docs/DAT.md`
et dans le commentaire du harnais, la nouvelle en-tête ne pouvant pas toucher 0029. *Écarté* : réécrire les trois
migrations sous `postgres` (empreintes figées, déjà appliquées en production).

### INC-348 — hors d'un track, la barre d'onglets dit « Aucun channel » à qui en lit

**CLOSE le 2026-11-07.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-06 (décision 866)** : texte neutre quand des channels lisibles existent ; correction portée par `CRM-131`.

*Relevé le 2026-11-06 par la session 4891a451 (p2enjoy-crm-2f) en observant les captures de `CRM-129`
(`docs/captures/CRM-129/accueil-neutre-xl-1440.jpg`). **Ouverte** : hors du périmètre arbitré par la décision 858, le
comportement reste inchangé ; la correction est une décision du responsable.*

**Le constat.** Sur `/`, l'administratrice du seed lit au centre « Choisissez un channel » (`CRM-129`), et juste au-dessus,
dans la barre d'onglets, « Aucun channel ». Elle en lit six. Le même écran dit donc encore une absence que le centre ne
prétend plus.

**La cause.** `webapp/src/app/TabBar.tsx` (`Contenu`) : hors d'une route de track (`slugTrack` absent), la barre rend
toujours `tabs.empty` (« Aucun channel »), avec pour les lecteurs d'écran seulement `tabs.empty.hint` (« Les channels
apparaîtront ici une fois un track ouvert. »). Le texte visible vient de `CRM-007`, d'avant les channels réels.

**Ce qui contredit quoi.** `docs/DESIGN_SYSTEM.md` §5.17 (« l'accueil ne prétend pas une absence qu'il n'a pas mesurée »,
`CRM-129`), §5.8 ; `CLAUDE.md` §18 (valeur par défaut trompeuse).

**Pistes, à arbitrer** : hors d'un track, la barre ne rend rien de visible ; ou elle rend la phrase d'aide, aujourd'hui
réservée aux lecteurs d'écran (« Les channels apparaîtront ici une fois un track ouvert. ») ; ou elle garde « Aucun
channel » seulement quand la personne n'en lit aucun, comme l'accueil.

**Close le 2026-11-07 avec `CRM-131`** (session 4891a451, p2enjoy-crm-2f ; décisions 866 et 868) : hors d'un track, « Aucun
channel » seulement si la mesure de l'accueil compte zéro ; sinon « Ouvrez un track pour voir ses channels ». Preuves :
unitaires, `e2e/ui/accueil-channels.spec.ts` (bloc `CRM-131`), `docs/captures/CRM-131/`, manuel chapitre 3.


### INC-349 — en production, aucun courrier ne peut partir, et « Tester la connexion » répond 502
**Close le 2026-11-10** (voir la fin de l'entrée).

*Relevé le 2026-11-09 par la session 152dd27d (p2enjoy-crm-d9), à la demande du responsable (« les mails compte sortant ne
fonctionnent pas alors que la config est juste »). Mesures **en lecture seule** sur la cellule : journaux des conteneurs,
requêtes en `default_transaction_read_only`, connexions TCP sans authentification. Rien n'a été écrit, recréé ni relancé.*

**Le constat.**
- `mail_outbox` est **vide** en production : aucun courrier n'y est jamais entré. Les trois identités sortantes sont en
  `pending`, `last_checked_at` nul. `mail-sync` n'a reçu **aucune** requête d'envoi ni de test depuis son démarrage du
  2026-11-03.
- « Tester la connexion » a reçu **sept `502 service_unavailable`**, rendus par `mail-connection-test` en 10 à 40 ms.

**Cause 1 — le conteneur `functions` de production n'a ni `MAIL_SYNC_URL` ni `MAIL_SYNC_INTERNAL_TOKEN`.** Sans eux,
`relayer` rend `indisponible` avant tout appel (`supabase/functions/mail-connection-test/dependances.ts`), d'où le 502
immédiat. Le `docker-compose.yml` déployé les pose bien (ligne 280), mais le conteneur a été **créé le 2026-10-20** et
seulement redémarré depuis : l'empreinte de sa configuration (`590018aa…`) n'est plus celle que les fichiers déployés
produisent (`4669ba45…`). Les fenêtres depuis le 2026-11-03 ne l'ont donc pas recréé.

**Cause 2, qui empêcherait l'envoi même après la cause 1 — l'hébergeur ferme la sortie SMTP.** Depuis `mail-sync`, les
ports 25, 465, 587, 2525, 2587, 8025 et 8465 rendent `Network is unreachable` ou un dépassement de délai, vers le serveur
des identités comme vers un serveur public témoin. 443, 993 et 143 passent. La limite est connue
(`docs/spark-notes/CONTRIBUTORS.md`, « Sortie SMTP : 25, 465 et 587 fermés par l'hébergeur » ; `docs/PROD-SERVER.md`
§4), mais l'écran laisse configurer une identité qui ne peut pas partir, et rien ne le dit.

**Observé au passage, côté réception.** La boîte entrante de production a un `imap_port` à **587** (STARTTLS), un port
SMTP fermé en sortie. Les ports IMAP du même serveur (993, 143) répondent. Chaque tour de veille échoue
(`veille_compte_echoue`, 7 676 fois en 7 jours), sans cause dans le journal, et `mail_messages` est vide. C'est une
saisie à corriger dans Réglages ▸ Comptes de messagerie entrante (993 en TLS), pas un défaut de code. En revanche,
l'événement sans cause est un manque d'observabilité (`CLAUDE.md` §20).

**Ce qui contredit quoi.** `docs/PROD_MIGRATIONS.md` §2.30 : « la variable `MAIL_SYNC_URL` du service `functions` [est]
en production depuis la fenêtre du 2026-11-03 », ce qui est faux. `docs/SPEC-mail-subsystem.md` §23.4 (le relais).
`CLAUDE.md` §12 (le contrat ne dérive jamais de l'état réel).

**Pistes, à arbitrer.**
- (a) Cause 1 : recréer `functions` dans une fenêtre (`./runProd.sh --spark`, ou `compose_prod up -d --no-deps
  --force-recreate functions`), par la seule session de livraison, sur instruction du responsable ; corriger le §2.30 ;
  ajouter à `scripts/spark/verifier.sh` la présence des deux variables dans `functions`.
- (b) Cause 2 : demander à l'hébergeur d'ouvrir 465 ou 587 en sortie ; ou passer par un relais d'envoi joignable en 443
  (API HTTP), ce qui serait une unité nouvelle ; ou au minimum le dire dans l'écran et le manuel.
- (c) Réception : corriger la saisie du port ; journaliser la classe d'erreur dans `veille_compte_echoue`.

**Cause 2 levée le 2026-11-09** par un réglage de l'hébergement, que le responsable a activé. Mesuré en lecture seule
depuis `mail-sync` : le serveur des identités répond `220` sur 25, 465 et 587, et un serveur public témoin aussi. **La
cause 1 demeure** : `functions` est toujours le conteneur du 2026-10-20, sans `MAIL_SYNC_URL` ni le jeton. Les trois
identités restent en `pending`. **La réception aussi** : la boîte entrante est toujours réglée sur le port 587.

**La relève après la correction de la boîte, mesurée le 2026-11-09** (session 152dd27d, en lecture seule, à la demande de
be ; décision 872 : `functions` recréé et la boîte passée en 993/`ssl` par be). Les seules étapes de lecture d'une relève
ont été rejouées dans `mail-sync`, sans aucune écriture en base et sans afficher d'identifiant ni de secret :
`lire_comptes_a_veiller` (1 compte), `mail_inbound_account_credentials` (`stable`, port 993, `ssl`, identifiant et secret
posés), les dossiers surveillés, les adresses de service, puis la connexion IMAP.
- **La cause : le serveur IMAP refuse l'authentification**, `[AUTHENTICATIONFAILED] Authentication failed.`, par `LOGIN`
  comme par `AUTHENTICATE PLAIN` (le serveur annonce `AUTH=PLAIN`). L'hôte, le port, le TLS et le réseau sont bons.
- **Les mêmes identifiants passent en SMTP.** Les trois identités sortantes, sur le même hôte, avec le même identifiant
  et le même secret (comparés en mémoire), s'authentifient par `probe_outbound_identity`, dont le verdict n'a pas été
  écrit. Le secret est ASCII, sans espace ni guillemet. **Le refus vient donc du fournisseur, pour l'accès IMAP de cette
  boîte**, et non de la saisie ni du code. Ce que la mesure ne départage pas : un accès IMAP désactivé ou verrouillé pour
  la boîte, ou un mot de passe propre à l'IMAP. Seul le responsable peut le vérifier, depuis l'interface du fournisseur
  ou un client de messagerie.
- **Trois défauts de produit, qui ont rendu cette panne invisible** :
  - (i) `structured_logging.SAFE_FIELDS` ne laisse passer ni `account_id`, ni `panne`, ni `releves`, ni `echecs`, ni
    `ignores`. `veille_compte_echoue` et `veille_tour_termine` sortent donc sans aucun détail, alors que `veille.py` les
    passe.
  - (ii) Un échec de la veille n'écrit ni `status` ni `last_error` : l'écran montre « En attente » indéfiniment.
  - (iii) Aucun espacement après un refus d'authentification : un `LOGIN` refusé à chaque tour, environ toutes les
    70 secondes, ce qui peut amener le fournisseur à bloquer la boîte ou l'adresse de la cellule, l'envoi compris.
  Ils relèvent d'une unité à ouvrir (`CRM-059` en revendique la supervision).
- **Pistes, à arbitrer** :
  - (d) le responsable vérifie l'accès IMAP de la boîte chez le fournisseur et ressaisit le mot de passe ;
  - (e) en attendant, suspendre la relève de cette boîte, une écriture en production réservée à be sur instruction ;
  - (f) une unité pour (i), (ii) et (iii).

**Mesure complémentaire du 2026-11-10** (session 152dd27d, en lecture seule). Les réglages de la boîte sont ceux de la
documentation du fournisseur : serveur `mail.gandi.net`, 993 en SSL, adresse complète comme identifiant, mot de passe de
la boîte, le même qu'en SMTP. Avec ces mêmes identifiants, depuis `mail-sync`, **POP3 sur 995 s'authentifie** (`STAT` :
16 877 messages ; aucun `RETR` ni `DELE`, `QUIT` sans effacement). Au même instant, **IMAP sur 993 refuse**
(`AUTHENTICATIONFAILED`). Le refus porte donc sur le seul accès IMAP de cette boîte, chez le fournisseur. Le mot de
passe, l'identifiant et le réseau de la cellule ne sont pas en cause. Le CRM ne relève qu'en IMAP (§4.5, §17, §20.6 bis :
dossiers, copie dans `CRM/Affaires/…`, plages d'UID) ; aucune décision n'a écarté POP explicitement.

**Défauts de produit (i) à (iii), et la boîte `disabled` relevée quand même (iv) : corrigés en développement par `CRM-135`**
(décisions 873 et 874, `docs/SPEC-mail-subsystem.md` §24, 2026-11-10, session d5b44a2d). Le journal porte le compte, le
motif et les compteurs. Une relève en échec écrit `error` et son code, et l'écran le montre. Un refus d'authentification
espace la boîte de 5 minutes à une heure. Une boîte `disabled` n'est plus relevée. **À constater en production** avec la
migration 170 et l'image `mail-sync` (`docs/PROD_MIGRATIONS.md` §2.33). Le refus IMAP du fournisseur (pistes d et e)
reste ouvert : l'incident ne se ferme pas sur ces seuls points.

**Close le 2026-11-10** (session 152dd27d, p2enjoy-crm-d9, sur le constat de la session de livraison) :
- **cause 1** : `functions` est recréé en production le 2026-11-09, avec `MAIL_SYNC_URL` et `MAIL_SYNC_INTERNAL_TOKEN`
  (décision 872) ;
- **cause 2** : la sortie SMTP est ouverte par l'hébergeur le même jour, et mesurée ;
- **la boîte entrante** : son port est corrigé en 993/`ssl` (décision 872). Le responsable a rétabli chez le fournisseur
  l'accès IMAP de la boîte (pistes d et e). Constat de be, lecture seule, le 2026-11-10 : la boîte de production est
  relevée avec succès, `status = ok`, `last_sync_at` à 11:38 UTC, 15 messages ;
- **défauts (i) à (iv)** : livrés en production par `CRM-135` (livraison consignée `babb2edb`, révision `315adc18`,
  registre à 168).

Rien ne reste ouvert sous cette entrée. La question de POP, posée en chemin, a été répondue au responsable : le CRM relève
en IMAP par construction (dossiers, copie par affaire, plages d'UID), et aucune unité ne la porte.

### INC-350 — hors d'un track, la coquille émet pour une lectrice un comptage du guide que `CRM-094` lui refuse
**Close le 2026-11-10, corrigée par `CRM-131` (décision 876)** : unitaires, `e2e/ui/guide-flottant.spec.ts` (5/5, dont la
lectrice), `accueil-channels`, `demarrage`, `channels`, verts.

*Relevé le 2026-11-10 par la session de livraison 4522fa9c (p2enjoy-crm-be), campagne complète du lot `CRM-129` +
`CRM-131`, rejouée sur un seed frais ; transmis à la session 4891a451 (p2enjoy-crm-2f), qui porte `CRM-131`.*

**Le constat.** `e2e/ui/guide-flottant.spec.ts:381`, « CRM-094 — à qui la pastille ne paraît pas › la lectrice : aucune
pastille, et AUCUNE mesure émise pour elle », rougit seul et sur seed frais : « aucun comptage du guide pour un rôle qui ne
voit pas la pastille », attendu 0, reçu 1. Il passait dans les campagnes d'avant `CRM-129`.

**La cause.** `CRM-131` (décision 868, `docs/SPEC-channels.md` §5.5 première rédaction) faisait émettre par la coquille,
hors d'un track et pour tout rôle, `mesurerEtape(client, 'channel')` : un `GET channels … limit=0` avec
`Prefer: count=exact`, c'est-à-dire un comptage du guide (`estUnCompte`, décision 700). La lectrice sur `/contacts` en
recevait un.

**Ce qui contredit quoi.** `docs/SPEC-onboarding.md` §10.2 (le guide et ses comptages suivent l'administrateur ; la
coquille ne mesure rien qu'elle n'afficherait pas) contre `docs/SPEC-channels.md` §5.5 dans sa première rédaction. Le
contrat de `CRM-094` ne se révise pas (session de livraison) : c'est le code de `CRM-131` qui se corrige.

**La correction** (décision 876) : la barre lit sa présence par `lirePresenceChannels`, au plus une ligne, sans comptage ;
mêmes filtres que l'étape « channel ». L'affichage ne change pour personne.

### INC-351 — `folder_style` est accepté et stocké, mais aucun code ne le lit

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte**, 2026-11-10, session d5b44a2d, en spécifiant `CRM-136`.
**Le constat.** `mail_inbound_accounts.folder_style` (`folder` | `label`, `0022`) est écrit par
`upsert_mail_inbound_account`, recopié au journal d'audit (`0115`), et **lu par aucun code** de `mail-sync` ni de la webapp
(`grep` le 2026-11-10). Le service décide seul si une boîte se prête aux dossiers, par la capacité `X-GM-EXT-1`
(`supporte_les_dossiers`, `docs/SPEC-mail-subsystem.md` §17.2).
**Ce qui contredit quoi.** La décision 875 demande d'exposer « le style de classement » à l'écran. Exposé tel quel, le
réglage serait une commande sans effet (`docs/DESIGN_SYSTEM.md` §5.10).
**Laissé inchangé**, et soumis au responsable avec la spécification (`docs/SPEC-mail-subsystem.md` §25.2, point 2 ; décision
884) : soit `label` interdit au CRM de créer des dossiers et d'y copier, soit le réglage n'est pas exposé.
**Arbitrée le 2026-11-10 (décision 885)** : le réglage **n'est pas exposé**. L'incohérence reste ouverte, sans correction dans
`CRM-136` : la colonne demeure stockée et non lue.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Arbitrée (décision 885) : le réglage n'est pas exposé. La colonne `folder_style` reste stockée et non lue, dette assumée et nommée ici ; aucune correction n'est due.


### INC-352 — en production, le board d'un channel chargé tombe en délai dépassé ; sa vue liste s'ouvre

**CLOSE le 2026-11-10.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-11-10.** Cause mesurée : non, à faire (décision 886 : en développement, puis en production en lecture
seule) ; aucune correction décidée. Le channel compte moins de 100 affaires actives (responsable).
**Mesurée le 2026-11-10 en lecture seule** (session de livraison) : 53 rattachements ; jointure aux affaires 210 ms
(≈ 4 ms par ligne) — hypothèse (2), la réévaluation par ligne, la plus probable. **Arbitrée (décision 887)** : unité `CRM-142`, prioritaire.
**Close le 2026-11-10** : `CRM-142` livrée (révision `e15dd487`, décision 896) ; la requête exacte du board mesurée en production en
lecture seule à **346 ms**, contre 8 586 ms avant.

*Relevé le 2026-11-10 par le responsable (capture HAR de Firefox, channel « Partenariats marques » du track « Gestion
commercial YouTube ») ; analysé par la session 4891a451 (p2enjoy-crm-2f), sans accès à la production.*

**Le constat (HAR).** À l'ouverture du board, toutes les lectures répondent en moins de 30 ms, sauf une : `GET
/rest/v1/card_placements?select=<COLONNES_RATTACHEMENT_BOARD>&channel_id=eq.…&archived_at=is.null&affaire.deleted_at=is.null&order=position.asc,affaire(title).asc`,
qui rend **`500`, code `57014`** (« canceling statement due to statement timeout ») après **8 028 ms** côté amont : le
`statement_timeout` de 8 s du rôle `authenticated`. La vue liste du même channel s'ouvre.

**Ce qui distingue les deux lectures** (`webapp/src/lib/colonnes-board.ts`, `colonnes-liste.ts`, `board.ts` `lireCards`) :
- la liste est **paginée** (`LIGNES_PAR_PAGE` = 25) ; le board lit **tous** les rattachements actifs du channel en une
  requête, sans borne ;
- le board plonge en plus les points de checklist de chaque rattachement (`points:card_checklist_items(…, origine:
  workflow_step_checklist_items(step_id))`, `CRM-068`) ; les deux plongent l'affaire, ses étiquettes et ses
  rattachements avec leur channel et leur track (`CRM-111` T7.5).

**Ce que coûte une ligne, d'après les politiques en base de dev** (non mesuré en production) : chaque table plongée est
lue sous sa politique RLS — `cards_lecture` et `card_placements_select` par `app.readable_channel_ids()` (qui évalue
`app.can_read_channel` sur **tous** les channels de la base) ; `card_labels_lecture` par `app.can_read_card` à chaque
étiquette ; `channels_lecture_membre` par `app.resolve_channel_access` et `tracks_lecture_membre` par
`app.resolve_track_access` ou `app.track_has_readable_channel` à chaque rattachement plongé ; `card_checklist_items_lecture`
par une sous-requête sur `card_placements`, elle-même sous RLS.

**Hypothèses, à mesurer avant toute correction** : (1) le coût vient du nombre de lignes sans borne, que la pagination
de la liste masque ; (2) une fonction de politique est réévaluée par ligne plongée au lieu d'une fois par requête
(`readable_channel_ids` dans un plongement latéral) ; (3) le plongement des points de checklist, propre au board, domine.
Aucune n'est établie : il faut le plan d'exécution (`EXPLAIN (ANALYZE, BUFFERS)`) de cette requête, sous le rôle et le
jeton d'un membre, sur un volume comparable.

**Ce qui contredit quoi.** `CLAUDE.md` §21 (pas de chargement sans pagination quand le volume peut croître) et
`docs/SPEC-cards.md` (le board rend les affaires actives d'un channel) : le board ne rend rien au-delà d'un volume.

**Pistes, à arbitrer après la mesure** : corriger la cause mesurée (politique ou index) ; alléger la lecture du board
(lire à part ce qui n'est pas affiché dans la carte) ; borner le board par colonne. Un changement de ce que le board
montre est une décision du responsable.

**Mesure en développement, 2026-11-10** (session 2f, `CRM-142` ; transaction en lecture seule, rôle `authenticated` sous
l'identité de l'administratrice du seed ; la requête est celle que PostgREST génère pour le board, relevée dans
`pg_stat_statements`, paramètres substitués). Channel du seed le plus chargé : **28** rattachements actifs.
- La requête entière : **1 006 à 1 220 ms**. Le tri des 28 lignes, plongements compris (affaire, étiquettes,
  rattachements, channels, tracks, responsable, points de checklist), est fini à **52 à 62 ms**. Le reste, environ
  **1 s**, est le nœud `Result` du sommet, qui calcule `health_momentum(card_placements.*)` et
  `health_commercial(card_placements.*)` pour chaque ligne (11 984 tampons contre 808 sous le tri).
- Isolées sur les mêmes 28 lignes : lire les rattachements, **3,7 ms** ; `health_momentum`, **468 ms** ; `health_commercial`,
  **449 ms** — environ **33 ms par rattachement** pour les deux.
- Pourquoi : les deux colonnes calculées de santé (`CRM-066`, `0113`) sont `plpgsql`, `security invoker`, et appellent
  chacune `app.health_context`, qui relit `cards` (politique : `app.readable_channel_ids()`, 6,7 ms en dev, **20 ms en
  production**) et `app.health_last_contact`, qui relit `card_activities` et `mail_messages` (politiques :
  `app.can_read_card` **par activité et par message** de l'affaire). Chaque appel est une requête à part : les
  politiques y sont réévaluées, par rattachement et deux fois.
- La vue liste ne lit pas ces deux colonnes : c'est la différence qui la fait passer, plus que sa pagination.
**L'hypothèse (2) est confirmée en développement**, sous une forme précise : ce ne sont pas les plongements, mais les
deux colonnes de santé, réévaluées par ligne sous la RLS. À confirmer en production par le plan de la même requête,
puis par `health_momentum` et `health_commercial` isolées.

**Mesure en production, 2026-11-10** (session de livraison 4522fa9c, à la demande de la session 2f ; `begin read only`
puis `rollback`, rôle `authenticated` sous l'identité d'un administrateur de l'espace, aucune donnée personnelle lue ;
channel « Partenariats marques », **53** rattachements actifs). **Le diagnostic de développement est confirmé.**
- Isolées : lire les rattachements, **17,9 ms** ; `health_momentum(p.*)`, **3 928 ms** ; `health_commercial(p.*)`,
  **4 373 ms** — environ **74 et 83 ms par rattachement**, contre 33 ms à deux en développement.
- La requête exacte du board : **8 586 ms** d'exécution (planification 131 ms), au-delà des 8 s. Le tri et tous les
  plongements sont finis à **134 ms** (2 332 tampons) ; le nœud `Result` du sommet, qui évalue les deux colonnes de santé,
  va de 278 à **8 583 ms** (126 285 tampons). **98 % du temps et des tampons** viennent des colonnes de santé, non des
  plongements.

### INC-353 — l'empreinte du workflow par défaut change à chaque seed : `0037` ne peut pas la figer

**CLOSE le 2026-11-10.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-11-10.** Arbitrée le même jour (décision 895) : un identifiant stable pour `siret`, créé sous la clé de
service ; correction portée par `CRM-112`, tranche INC-353. **Close le 2026-11-10** : le seed crée `siret` sous
`5eed0000-0000-4000-8000-00000000cf01` ; l'empreinte du workflow par défaut, mesurée égale sur deux bases recréées
(`1fae8349…`), révise la preuve 2 de `supabase/tests/0037_versionnement_workflows.test.sql`, verte (`docs/BACKLOG.md`
`CRM-112`, tranche INC-353).

*Relevé par la session de livraison 4522fa9c (p2enjoy-crm-be), campagne du lot `CRM-135` sur un seed frais ; analysé par la
session 4891a451 (p2enjoy-crm-2f).*

**Le constat.** La preuve 2 attend `7831734d…`, la base rend `991cff43…`.

**La cause, mesurée.** Depuis `CRM-112` T8 (`docs/SPEC-seed.md` §38, décision 855), la composition du workflow par défaut
porte `required_common_fields` : `[{transition_id: …0073, common_field_id: <id de « siret »>, key: "siret"}]`, et son
empreinte condense ce document. Le seed crée le champ de l'affaire `siret` par l'API **sans identifiant** : il reçoit un
identifiant aléatoire à chaque base neuve (sur la base de dev du 2026-11-10, `95b0e3b1-…`, créé à 08:25 par le
`./resetMe.sh` de la session de livraison). L'empreinte change donc à chaque reconstruction ; `7831734d…` avait été mesurée
sur la base d'avant. Réviser la constante en `991cff43…` rougirait au reset suivant.

**Ce qui contredit quoi.** `CLAUDE.md` §8 (« utiliser des identifiants stables lorsque les tests et captures en
dépendent ») ; la décision 51 (un garde-fou se révise sur une valeur mesurée, il n'est ni retiré ni contourné).

**Piste, à arbitrer** : donner au champ `siret` un identifiant stable dans le seed (passé au `POST` de
`card_common_fields`), puis mesurer l'empreinte sur une base recréée et réviser la preuve 2 avec ce motif. La preuve demande
un `./resetMe.sh` de la pile partagée, dont la fenêtre appartient à la session de livraison.

### INC-354 — `reserver_envois` échoue en entier dès qu'une identité a dépassé son quota au moment d'envoyer

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-11-10.** *Relevée par la session d5b44a2d (p2enjoy-crm-c2), en écrivant la preuve pgTAP de `CRM-144` T1.*

**Le constat, mesuré en développement.** Un envoi `queued` et échu, dont l'identité a dépassé son `daily_quota`, fait
échouer l'appel entier de `public.reserver_envois` :
`ERROR: column reference "attempts" is ambiguous — It could refer to either a PL/pgSQL variable or a table column`
(`… set status = 'failed', last_error = 'quota_exceeded', attempts = attempts + 1`). La transaction est défaite : aucune
ligne n'est réservée, pas même celles des autres identités.

**La cause.** La migration `0133` (`CRM-069` T4, le récapitulatif quotidien) a ajouté `attempts integer` aux colonnes que
la fonction rend (`returns table (…)`). Dans le corps PL/pgSQL, `attempts` désigne désormais aussi ce paramètre de sortie,
et la branche du quota, inchangée depuis `0030`, devient ambiguë. Aucune preuve n'exerçait cette branche au moment de la
réservation : `0030` éprouve le quota à la mise en file (`queue_outbound_email`).

**La conséquence en production.** La `0133` y est appliquée. Le jour où une identité atteint son quota entre la mise en file
et l'envoi, chaque passe de `mail-sync` échoue, et **plus aucun envoi de l'espace ne part** tant que la ligne fautive reste
`queued`. Le comportement attendu (`docs/SPEC-mail-subsystem.md` §19.4) est que seul cet envoi passe `failed`
(`quota_exceeded`).

**Ce qui contredit quoi.** `docs/SPEC-mail-subsystem.md` §19.4 (« le contrôle a lieu deux fois […] la règle est celle du
worker ») contre le code de `0133`.

**Correction proposée, dans le périmètre de `CRM-144`** : la migration `0176` reprend `reserver_envois` à l'identique, la
seule mise à jour du quota qualifiée (`attempts = o.attempts + 1` sur `public.mail_outbox o`). Une preuve pgTAP exerce la
branche : un envoi échu sur une identité au quota atteint passe `failed` (`quota_exceeded`), et la passe réserve les autres.
**À livrer avec la `0176`**, ou en avance si la session de livraison le juge urgent.

**La mesure en production : jouée le 2026-11-10, en lecture seule, par la session de livraison** (p2enjoy-crm-ee, sur
le poste du responsable ; la session qui l'a relevée n'a pas d'accès à la cellule). Trois requêtes, aucune n'écrit (`app.envois_du_jour` est `stable`, un
simple `count`) :
1. les identités au-delà de leur quota du jour, celles qui déclenchent le défaut —
   `select i.id, i.daily_quota, app.envois_du_jour(i.id) from public.mail_outbound_identities i where i.daily_quota is not null and app.envois_du_jour(i.id) > i.daily_quota;`
2. les envois dus et bloqués, et l'âge du plus ancien —
   `select count(*), min(next_attempt_at) from public.mail_outbox where status = 'queued' and next_attempt_at <= now();`
3. les journaux de `mail-sync` depuis la dernière livraison :
   le nombre de lignes portant `column reference "attempts" is ambiguous`.
**Ce qui dirait le défaut actif** : une ligne en 1, des envois dus en 2 qui vieillissent d'une passe à l'autre, et des
lignes en 3. Aucune ligne en 1 et rien en 3 : le défaut est latent, il frappera au premier quota atteint entre la mise en
file et l'envoi.
**Le résultat, le 2026-11-10** : 1 → **0** identité au-delà de son quota du jour ; 2 → **0** envoi dû en file ; 3 → **0**
ligne dans les journaux de `p2enjoy-mail-sync`. **Le défaut est LATENT, non actif** : aucun envoi n'est bloqué
aujourd'hui, et il frappera au premier quota atteint entre la mise en file et l'envoi. La `0176` part avec le prochain
lot, en avance de `CRM-144` (session de livraison). L'incohérence reste ouverte jusqu'à sa livraison constatée.

**Clôture constatée le 2026-11-25** (tri des fiches 211 à 362 par la session 30, à la demande de la session de livraison). Livrée le 2026-11-11 (`docs/PROD_MIGRATIONS.md` §2.39) : la migration `0176` qualifie la mise à jour du quota (`attempts = o.attempts + 1`).

### INC-355 — `scripts/verify-mail-inbox.sh` attend une seule politique sur `storage.objects`, la base en porte cinq

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-11-11.** *Relevée par la session d5b44a2d (p2enjoy-crm-c2), en rejouant le harnais pour `CRM-140` T3.*

**Le constat, mesuré en développement.** Le contrôle « storage.objects porte EXACTEMENT une politique » échoue : la base
en porte cinq, `mail_attachments_objets_lecture` (`CRM-057`, la seule que le contrôle visait), `mail_outbound_attachments_depot`,
`_lecture` et `_retrait` (`CRM-058` tranche 2, les pièces d'un envoi), et `manual_select` (`CRM-117`, le manuel). Les 47
autres contrôles du harnais sont verts, dont les nouveaux contrôles du cadre de `CRM-140`.

**La cause.** La garde a été écrite pour `CRM-057`, quand le bucket `mail-attachments` était le seul à porter une politique.
Les deux unités suivantes ont ajouté les leurs sans réviser ce compte. Ce qu'elle veut empêcher reste juste : une politique
trop large ouvrirait tout le stockage (§18.5).

**Ce qui n'est pas fait, et pourquoi.** La garde n'est ni relâchée ni réécrite au passage de `CRM-140`, qui ne touche aucune
politique de stockage. La révision naturelle (décision 51) compterait les politiques **par bucket** et fixerait la liste
exacte des cinq, chacune bornée à son bucket. Elle relève d'une tranche de maintenance des harnais, ou d'une décision du
responsable sur l'unité qui la porte.
**Plan du 2026-11-26 — Lot G, `p2enjoy-crm-dd`.** Les cinq politiques et leur bucket, lus dans les migrations : `mail_attachments_objets_lecture` (`mail-attachments`, 0029), `mail_outbound_attachments_depot`, `_lecture`, `_retrait` (`mail-outbound-attachments`, 0107), `manual_select` (`manual`, 0127). Le contrôle **nomme les cinq** et exige de **chacune** qu'elle cite son bucket dans son prédicat (`qual` ou `with_check`) : une sixième politique, ou une politique sans bucket, le fait échouer ; la garde de §18.5 reste entière. **Preuve** : le contrôle rouge sur une politique large ajoutée à la main (dégradation depuis la base, §3.7), vert sur la base. **CLOSE le 2026-11-28** : `scripts/verify-mail-inbox.sh` nomme les cinq politiques et exige de chacune son bucket ; rejoué sous verrou (`dd-355`) — l'**ancien** harnais ROUGE sur ce seul contrôle (48 contrôles, 1 en échec), le **nouveau** **49 contrôles, aucune anomalie**, dont deux dégradations depuis la base (une politique large, une politique sans bucket : toutes deux nommées, transaction annulée) ; la base garde ses cinq politiques.

### INC-356 — en production, `crm_card_list` et `crm_card_mine` tombaient en délai dépassé

**CLOSE le 2026-11-17.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte et close le 2026-11-17, sur la mesure.** *Relevée par la session de livraison (bb) dans le journal MCP de
production, en lecture seule ; consignée par la session 152dd27d (p2enjoy-crm-45), décision 933.*

**Le constat.** Avant la `0171` (`CRM-142`, INC-352, livrée le 2026-11-10 vers 16 h UTC) : `crm_card_list` 54 erreurs sur
375 appels (p50 1,1 s, p95 8,0 s), `crm_card_mine` 5 sur 14 (p95 8,0 s) ; toutes durent environ 8 s, le
`statement_timeout` du rôle `authenticated`. Après : `crm_card_list` 0 erreur sur 31 (p50 248 ms, p95 793 ms),
`crm_card_mine` 0 sur 6 (p95 515 ms).

**La cause** est celle d'INC-352 : la réévaluation par ligne des droits sur `card_placements`, que les deux outils lisent
comme le board. **Close** par la mesure : aucun code.

### INC-357 — `crm_card_move` journalise « erreur » quand l'assistant nomme une étape inconnue

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — connecteur : `crm_card_move` journalise `refus_crm` pour une étape inconnue ; corrigée en développement le 2026-11-17 (`CRM-150` T1, rouge avant), livrée ; à fermer au constat du responsable en production (contrat §2.50).

**Ouverte le 2026-11-17.** *Relevée par la session de livraison (bb) dans le journal MCP de production ; reproduite par la
session 152dd27d (p2enjoy-crm-45), décision 933.*

**Le constat.** 8 issues `erreur` sur 276 appels de `crm_card_move` (7 le 2026-11-07, 1 le 2026-11-10), en 174 à 222 ms ;
les 6 `refus_crm` sont des refus métier. **Reproduit en développement** : seul un nom d'étape absent du workflow de
l'affaire rend `erreur` ; tous les refus de la base rendent `refus_crm`.

**La cause.** `choisir_par_nom` lève une `ToolError` simple ; l'audit (`AuditOutils`) inscrit `erreur` toute exception sans
`issue_audit`. Le même chemin vaut pour les refus d'argument de tous les outils. **Correction décidée** (décision 933) :
`CRM-150`, les refus du connecteur journalisés `refus_crm`.

**Corrigée en développement le 2026-11-17** (`CRM-150` T1, révision `8f5632d9`) : l'étape inconnue est journalisée
`refus_crm`, prouvée contre la vraie base par `test_integration_affaires_deplacement.py`, rouge avant. **À fermer** au
constat en production (contrat §2.50).

### INC-358 — le seed s'arrête au §45 sur une base remise à zéro : il lit une affaire que le §36 ne crée que plus loin

**CLOSE le 2026-11-17** — le bloc §45 du seed est déplacé après le §36 ; `resetMe` échoue avant, réussit après ; rejeu convergent.

**Ouverte le 2026-11-17.** *Relevée par la session d5b44a2d (p2enjoy-crm-f8) au `resetMe` demandé par la session de
livraison (bb) ; correction confiée par elle.*

**Le constat.** `./resetMe.sh --yes` applique les 183 migrations, puis le seed s'arrête : « l'affaire « Plateforme de
billetterie — Musée des Confluences » ou son adresse est absente : le §45 en dépend. » Rien de ce qui suit n'est seedé.

**La cause.** La section §45 (`CRM-138` T5, `eeeabdaa`, 2026-11-11) classe son courrier restauré dans cette affaire, et la
cherchait par son titre en tête de bloc ; or l'affaire naît dans les rattachements multiples (§36, `CRM-111` T8,
`5e69d818`), **2 500 lignes plus loin** dans `supabase/seed/apply-seed.sh`. Sur une base déjà seedée, l'affaire existait
d'un passage antérieur, et le seed passait ; aucun `resetMe` n'avait été joué depuis `eeeabdaa`.

**Corrigée en développement le 2026-11-17** : le bloc §45 est déplacé **sans changer son contenu**, juste après le §36 et
avant le §25 ; il reste avant le §46, qui doit trouver tous les mails (`docs/SPEC-seed.md` §45, §46). Prouvée par un
`resetMe` qui échoue avant et réussit après, puis un rejeu convergent. Seed seul : rien en production. **Close.**

### INC-359 — le rejeu du seed s'arrête : la garde des non-classés non lus compte l'invitation HTML du §44

**CLOSE le 2026-11-17** — la garde compte les deux messages qu'elle remet non lus ; `resetMe` vert puis deux rejeux verts, rouges avant.

**Ouverte le 2026-11-17.** *Relevée par la session d5b44a2d (p2enjoy-crm-f8) en prouvant INC-358 ; correction arbitrée par
la session de livraison (bb).*

**Le constat.** Sur une base remise à zéro, le premier passage du seed est vert ; le second s'arrête : « le compte
administrateur a 3 non classé(s) non lu(s) au lieu de 2. » Le troisième message est « Invitation — journée partenaires
Sogexia », le courrier HTML du §44.

**La cause.** La garde de lecture (`supabase/seed/apply-seed.sh`, lecture du fil, `CRM-057` T2, `docs/SPEC-seed.md` §2.19 bis, révisée par `CRM-138`
T5) comptait **tous** les non-classés non lus du compte administrateur. Le §44 (`CRM-140` T4, `b4bb6af8`) ajoute un
non-classé que le seed n'ouvre pas, **plus loin** dans le script : absent au premier passage, compté au rejeu. Sur une base
vieillie, les E2E de `CRM-140` l'avaient ouvert, donc marqué lu, et le défaut restait masqué.

**Corrigée en développement le 2026-11-17** : la garde compte les **deux** messages qu'elle remet non lus
(`seed-inbox-non-classe`, `seed-inbox-suggere`), et eux seuls. Elle prouve exactement ce qu'elle annonce, sans dépendre de
l'ordre des sections, et ne relâche rien. Prouvée par un `resetMe` vert puis deux rejeux verts (rouges avant). Seed seul :
rien en production. **Close.**

### INC-360 — SPEC-seed dit les boîtes du seed « pending », la relève réelle les rend `ok` depuis la 0170

**CLOSE le 2026-11-18.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-11-17, fermée le 2026-11-18.** *Relevée par la session d5b44a2d (p2enjoy-crm-f8) en rejouant le
chapitre 11 du manuel sur une base remise à zéro (contrôle §11.4 de `scripts/verify-manual.sh` : « Non testée » citée sans
image). Confiée à la même session par la session de livraison (bb).*

**Le constat.** `docs/SPEC-seed.md` §2.17 et §2.19 écrivent que le `status` des trois comptes entrants « reste `pending` »
tant qu'aucun test de connexion n'a été exécuté. Depuis la migration `0170` (`CRM-135`, `b1a77d97`, décisions 873 et 874),
`mail_inbound_account_record_sync` rend la boîte `ok` à chaque relève réussie (`docs/SPEC-mail-subsystem.md` §24.3). Le
seed relève réellement les boîtes de Camille et du système : sur une base fraîche, les trois boîtes sont « Connectée », et
aucune n'est plus « Non testée ». L'image `liste-des-boites` d'avant avait été prise sur une base vieillie, antérieure à
la 0170.

**Ce qui est fait.** Le manuel n'attend pas : `e2e/manuel/11-boites-identites.spec.ts` pose « Non testée » sur la boîte de
Camille le temps de l'image, par la clé de service, et lui rend l'état lu — comme il pose déjà « Connectée » sur celle de
Driss. **Laissé ouvert** : la phrase de `docs/SPEC-seed.md` §2.17 et §2.19 est à réécrire selon le §24.3 (la relève rend
`ok`) ; c'est une correction documentaire du seed (`CRM-052`, `CRM-055`), hors de `CRM-149`, à arbitrer par la session de
livraison.

**La correction (2026-11-18), documents seuls.** Relu en base sur la pile de développement : les trois comptes entrants
du seed sont `ok`, sans `last_error`, avec une relève datée. Les trois identités sortantes restent `pending`, ce qui est
juste, car la `0170` ne touche pas `mail_outbound_identities` : le §2.18 est donc laissé tel quel. Réécrits selon
`docs/SPEC-mail-subsystem.md` §24.3 et §24.6 :
- `docs/SPEC-seed.md` §2.17 : le statut naît `pending` et le seed ne le force jamais, mais la relève réelle le rend
  `ok`. Le seed relève la boîte système et celle de Camille, la veille relève les trois. Une preuve qui doit montrer
  « Non testée » pose cet état puis le rend ;
- `docs/SPEC-seed.md` §2.19 : le statut des comptes est rendu `ok` par la relève, et non plus « reste `pending` » ;
- `docs/SPEC-mail-subsystem.md` §18.7, même phrase périmée (« reste `pending` (§13.8) : la relève n'y touche pas »).

Le comportement est inchangé : ni code, ni seed, ni test. Le passage historique de `docs/BACKLOG.md` (la Definition of
Done de `CRM-052`) n'est pas réécrit, car il date l'état d'alors.

### INC-361 — le résumé quotidien ne compte que les mentions d'une affaire ; celles d'une organisation lui échappent

**EN ATTENTE DU RESPONSABLE (état établi le 2026-11-28)** — résumé quotidien : le résumé cite les mentions non lues du fil d'une organisation (arbitré le 2026-11-25, décision 992) ; Lot F livré, migration `0206` en production le 2026-11-26 — en attente du constat du responsable.

**Arbitrée le 2026-11-25 (décision 992)** : oui : le résumé quotidien cite aussi les mentions non lues du fil d'une organisation, avec un lien vers sa fiche (une tranche de CRM-153) ; écarté : documenter seulement. Connecteur MCP — question 1 : non ; question 2 : sans objet.
**Ouverte le 2026-11-18.** *Relevée par la session 4891a451 (p2enjoy-crm-ed) en écrivant la migration `0188` (`CRM-153`
T1).*

**Le constat.** La fonction du résumé quotidien (`0133_digest_quotidien.sql`) joint `notifications` à `cards` par
`subject_card_id`. Une mention dans le fil d'une organisation (`docs/SPEC-notifications.md` §51) porte
`subject_organization_id` et un `subject_card_id` nul : la jointure l'écarte, et le résumé ne la compte ni ne la cite.
Ni `docs/SPEC-organisations.md` §9 ni `docs/SPEC-notifications.md` §51 ne disent si le résumé doit la reprendre.

**Ce qui est fait.** Rien : le comportement reste celui-là. La mention d'une organisation paraît dans la boîte des
notifications, pas dans le résumé.

**L'arbitrage demandé au responsable.** Le résumé quotidien doit-il citer aussi les mentions non lues du fil d'une
organisation, avec un lien vers sa fiche ? Si oui, une tranche de `CRM-153`, ou une unité à part, révisera la fonction du
résumé et ses preuves.

### INC-362 — la cellule « Nom » de la liste devait porter deux lignes ; à 17 %, trois catégories en font jusqu'à quatre

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Arbitrée le 2026-11-25 (décision 992)** : garder le repli de la colonne « Nom » ; écarté : l'élargir (la décision 940 reste).
**Ouverte le 2026-11-18.** *Relevée par la session 4891a451 (p2enjoy-crm-ed) en regardant les captures de `CRM-153` T4
(`docs/captures/CRM-153/liste-categories-1280.jpg`, `liste-filtre-categories-1440.jpg`).*

**Le constat.** `docs/DESIGN_SYSTEM.md` §5.107 (décision 942) pose les catégories sous le nom, trois au plus puis « +n »,
la cellule « Nom » portant **deux lignes**. Le partage des colonnes de la décision 940 (§5.105) donne à « Nom » 17 % de la
largeur, soit environ 170 px à 1280 px : trois pilules n'y tiennent pas sur une ligne, et la ligne `flex-wrap` les empile
— jusqu'à quatre lignes pour une organisation qui porte trois catégories et un « +n ». Le tableau tient toujours dans son
cadre, de 900 à 1440 px, et rien n'est tronqué ni perdu ; seule la hauteur de la rangée grandit.

**Ce qui est fait.** Rien de plus que la règle écrite : les pilules passent à la ligne, aucune colonne n'est changée.
L'écart est nommé au §5.107.

**L'arbitrage demandé au responsable.** Garder ce repli (la rangée grandit), ou élargir « Nom » au détriment d'une autre
colonne — par exemple « Domaine et site web », dont les valeurs se tronquent avec leur `title` — ce qui révise le partage
de la décision 940 ?

**Clôture constatée le 2026-11-25** (tri de la session 30). Arbitrée (décision 992) : le repli de la colonne « Nom » est gardé, la rangée grandit ; la décision 940 reste. Aucune correction n'est due, l'écart reste nommé au `docs/DESIGN_SYSTEM.md` §5.107.

### INC-363 — `CRM-160` nomme `cards.owner_id`, une colonne retirée par `CRM-111`

**CLOSE le 2026-11-20.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte et close le 2026-11-20.** *Relevée par la session d5b44a2d (p2enjoy-crm-6e) en lisant le schéma avant la
spécification de `CRM-160`.*

**Le constat.** La décision 959 et l'unité `CRM-160` de `docs/BACKLOG.md` font concerner « le responsable de l'affaire
(`cards.owner_id`) ». La migration `0134` (`CRM-111`) a retiré cette colonne : chaque rattachement porte son responsable
(`card_placements.owner_id`), et une affaire placée dans deux channels en a deux.

**L'arbitrage.** Demandé au responsable et rendu le 2026-11-20 (décision 960) : les responsables de **tous les
rattachements non archivés**. `docs/SPEC-mail-subsystem.md` §27.7.2 l'écrit, et l'unité est corrigée.

### INC-364 — le secret du simulateur des pastilles n'est posé qu'au §46 du seed : avant lui, la passe vise le serveur réel

**CLOSE le 2026-11-21.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte et close le 2026-11-21.** *Relevée par la session de livraison (p2enjoy-crm-d5) pendant la campagne du lot `CRM-161` T1 et
T2 et `CRM-162` ; confiée à la session d5b44a2d (p2enjoy-crm-6e).*

**Le constat.** `./resetMe.sh --yes` à `c2670b30` échoue trois fois de suite au §8 *octodecies* : « le simulateur de
l'assistant IA ne répond pas (raison lue : « ») ». `GET /functions/v1/ia/etat`, avec `x-ia-simulateur: cle_refusee`, rend
`502 function_unavailable` en 10,0 s.

**La cause.** Le secret de développement `p2enjoy-pastilles-simulateur` fait porter `x-ia-simulateur` à l'appel de
`pg_cron` (migration `0184`, `app.pastilles_reveiller`). Le seed ne le pose qu'au §46 (`docs/SPEC-seed.md` §46,
« d'abord » : d'abord dans la section, pas dans le seed). Or des mails existent dès le §2.19, et chaque mail reçu entre dans
la file des pastilles. Avant le §46, la tâche `p2enjoy-pastilles-evaluation`, qui tourne chaque minute, appelle donc la
passe **sans** l'en-tête, et la fonction vise le serveur réel de `OLLAMA_HOST` : le journal porte `passe_pastilles`,
`simulee:false`, 119 s. Tant que la clé de développement était refusée, l'appel échouait en 0,1 s. Valide depuis le
2026-11-20, elle occupe le worker `ia` pendant deux minutes, et tout autre appel à `ia` échoue alors à 10 s.

**La correction** (`CRM-141`, correctif ; `docs/SPEC-seed.md` §46 révisé). Le secret est posé **en tête du seed**, juste
après la vérification que l'API répond et avant la première section qui puisse créer un mail. Le §46 ne le crée plus : il
vérifie qu'il est là. Le développement ne vise donc jamais le serveur réel. La clé de `.env` n'est pas touchée.

**La preuve rouge**, gardée par la session de livraison (qui l'a mesurée) : à `c2670b30`, seed d'origine, **trois**
`./resetMe.sh --yes` arrêtés au §8 *octodecies*, « raison lue : « » », `ia/etat` en 502 à 10,0 s. Au moment de l'échec : 8
mails en base, le secret `p2enjoy-pastilles-simulateur` absent ; journal de `functions` : `passe_pastilles`,
`simulee:false`, 119 s.

**Hors de cette correction** : en production, la même passe longue fait échouer à 10 s les autres appels à `ia` (11 échecs
en 20 h). Le responsable fait entrer ce correctif dans le même lot ; la session de livraison l'ouvre en `CRM-163`.

**La preuve verte** (session 6e, avec la pile de dev cédée par la session de livraison) : deux `./resetMe.sh --yes`
**de suite**, avec le correctif, à `8dc60ef1` : code 0 les deux fois, de 17:51 à 17:55 puis de 17:55 à 17:59 UTC. Le §8
*octodecies* passe. Toutes les passes des pastilles du journal de `functions` visent le simulateur : 8, puis 7, toutes
`simulee:true`, en quelques dizaines de millisecondes ; aucune `simulee:false`. La clé de `.env` n'a pas été touchée.

### INC-365 — le bloc « Relance automatique » affirme « aucune relance armée » avant d'avoir lu l'inscription

**CLOSE le 2026-11-24.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

**Ouverte le 2026-11-24.** *Relevée par la session 4891a451 (p2enjoy-crm-7a) en corrigeant la preuve
`e2e/ui/armement-sequence.spec.ts` « un second armement… est refusé », rouge à la campagne du lot `CRM-164` ; consignée
à la demande de la session de livraison (p2enjoy-crm-11), sans être codée dans `CRM-161`.*

**Le constat.** `BlocSequenceCard` (`CRM-063`) range l'inscription lue dans un état asynchrone, mais ne rend que deux
branches : une inscription active (l'état de la cadence) ou **aucune** (le geste d'armer). Tant que la lecture est en
cours, `active` vaut `null` : le bloc affiche donc « Aucune relance n'est armée sur cette affaire » et offre ses
sélecteurs et « Armer la relance » **avant** de savoir. Mesuré sur la trace de la preuve : la lecture part dans la file
d'une trentaine de requêtes de la fiche ; une relance armée entre-temps par un autre onglet apparaît ensuite, après que
l'écran a affirmé le contraire. `docs/DESIGN_SYSTEM.md` §5.42 dit « deux états, et deux seulement, parce que la donnée
n'en porte que deux » — vrai de la donnée, muet sur le chargement ; `CLAUDE.md` §4 demande que l'état de chargement soit
traité explicitement. Antérieur au lot ; aucun refus n'est contourné (une relance déjà armée est refusée par la base,
`enrollment_exists`, et l'écran traduit ce refus).

**Ce qui est fait.** Rien dans le produit. La preuve attend désormais la réponse de la lecture avant d'armer par la route
(`b1946607`).

**L'arbitrage demandé au responsable.** Donner au bloc un état de chargement (un squelette ou « Chargement… », le geste
offert seulement après la lecture), ce qui précise §5.42 — ou garder l'affichage actuel ?

**Arbitré le 2026-11-24 (décision 985)** : un état de chargement ; correctif confié à la session 30.

**Étendu le 2026-11-24 (décision 986)** : les deux sélecteurs du bloc portent le même défaut — « Aucune séquence » et
« Aucune adresse » sont affirmés tant que leurs listes ne sont pas lues ; le squelette attend donc les trois lectures.

**Corrigée le 2026-11-24** (session 30) : `BlocSequenceCard` rend un squelette (`SkeletonListe`, trois lignes) tant que l'une des trois lectures est en cours, et ni l'état ni le geste ; une lecture en échec termine le chargement. Vitest `BlocSequenceCard.test.tsx` 5/6 rouges avant (aucun squelette), 6/6 verts après ; E2E `armement-sequence` rouge avant sur l'ancien composant (le squelette introuvable), 9/9 verts après, dont le squelette (lecture retenue) et le parcours au clavier seul ; manuel 14-16 7/7 ; unitaires 6297/6297 ; typecheck propre ; captures observées. Livrée avec la webapp (`docs/PROD_MIGRATIONS.md` §2.78).

### INC-366 — une reconstruction dont le seed échoue laisse une base migrée mais VIDE, sans le dire ni retenter ; et `verify-rendu-modeles-emails.sh` en déclenche une à chaque passage

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-25 par la session `p2enjoy-crm-dd`, en rejouant la régression de `INC-216` T1 ; suite des mesures de `CRM-111` T1 ter (INC-304).*
**Mesuré** : la base de dev est restée VIDE (0 espace, 0 profil, schéma migré jusqu'à la `0204`) pendant plus de dix minutes, sans reconstruction ni seed en cours
et avec le verrou de campagne libre, pour toutes les sessions. La trace est dans `/tmp/p2enjoy-empreinte.*/difference.diff` et dans `reconstruction.log` :
1. `scripts/verify-rendu-modeles-emails.sh` a **dégradé** la base en rejouant la migration `0056` : elle y a laissé l'**ancienne surcharge**
   `rendre_modele_email(uuid, uuid, uuid, uuid)` à quatre paramètres (la fonction courante en a cinq). C'est l'un des harnais « non mesurés » d'INC-304.
2. La garde d'empreinte (INC-304, décision 701) l'a vu — « la structure de public et app a changé (107 lignes) — reconstruction » — et a appelé
   `reconstruire_base_dev`, qui reconstruit puis seede.
3. **Le seed a échoué dès l'étape 1** : « création de l'espace de travail p2enjoy : code HTTP 404 », avec une **page HTML** Next.js. Le port 8000 est bien le Kong
   de ce checkout (`KONG_HTTP_PORT=8000`, conteneur `p2enjoy-crm-kong-1`) — ce n'est PAS un autre projet qui répond ; la page est le **catch-all de Kong**, qui sert
   Supabase Studio : juste après la remontée, `/rest/v1/` n'était pas encore servi, alors que la pile se disait saine (`docker compose up --wait`). Le seed, rejoué
   quelques minutes plus tard sur la même pile, a réussi.
4. `reconstruire_base_dev` a rendu un échec, que le harnais a rendu à son appelant, qui l'a ignoré : **personne ne l'a lu**, et la base est restée vide.

**Deux défauts, deux corrections, dans cet ordre (décision de la session de livraison, 2026-11-25)** :
- **a — la reconstruction attend l'API, retente, et le dit.** `scripts/lib/reconstruction.sh` attend désormais (90 s au plus) qu'une route REST réponde EN JSON sous un
  statut 2xx — une page HTML 404 n'est pas une API prête —, joue le seed, le rejoue UNE fois après 20 s s'il échoue, et écrit « BASE NON SEEDÉE » en rouge si les deux
  essais échouent. Preuve : `scripts/verify-reconstruction.sh --seed-seul` (5 contrôles, sans rien reconstruire : une fausse API HTML refusée, une fausse API JSON
  acceptée, un seed qui échoue deux fois, un seed qui réussit au second essai, un seed qui réussit d'emblée) — rouge avant (les fonctions n'existaient pas), vert après.
  **CLOSE le 2026-11-25** pour cette part.
- **b — `verify-rendu-modeles-emails.sh` ne laisse plus de résidu.** Il composait sa « source » en rejouant la migration `0056` (corps du rendu repris de la `0109`) :
  la fonction courante a cinq paramètres depuis la `0158`, si bien que ce rejeu déposait une SECONDE surcharge à quatre paramètres. **Mesuré avant** (rejeu de l'ancienne
  source dans une transaction annulée) : 2 surcharges de `rendre_modele_email`. Le harnais dégrade désormais depuis la définition EN BASE (`scripts/lib/degradation.sh`,
  `docs/SPEC-test-harness.md` §3.7) : sept dégradations, dont le privilège rendu à `anon` par l'instruction seule puis retiré ; aucune migration n'est rejouée. La §6
  compare désormais l'état de sortie à celui d'ouverture — les deux définitions (md5), les droits et le NOMBRE de surcharges.
  **Deux défauts latents trouvés au passage** : (1) le contrôle des privilèges de la §2 nommait la signature à QUATRE paramètres — il ne passait que grâce à la surcharge
  résiduelle, et rendait une erreur dès qu'elle disparaissait ; (2) le contrôle final comptait `2` modèles du seed en dur, alors que le seed en porte trois depuis `CRM-112` T8 ;
  il compte maintenant ceux de l'ouverture. **Preuve après** : 32 contrôles, aucune anomalie, la garde d'empreinte muette, une seule surcharge en base.
  **CLOSE le 2026-11-25** pour cette part : INC-366 est close.

### INC-367 — `verify-scripts.sh` est resté bloqué 13 h 24 dans une construction d'image, avec le verrou de campagne : aucun harnais n'a de borne de temps

**CLOSE le 2026-11-25.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-25 par la session de livraison (`p2enjoy-crm-11`) ; lié à INC-186. Repris par la session `p2enjoy-crm-dd` à sa demande.*
**Mesuré** (journal de campagne de la session de livraison) : `scripts/verify-scripts.sh` est resté **48 245 s** dans un `docker compose … build --no-cache webapp` — la construction AVEC CA, qui suit « build sans cache et sans CA : branche inactive, npm ci réussi » —, sans rendre ni échouer. Il tenait le verrou de campagne (INC-177) : **toutes les sessions ont été gelées** pendant ce temps ; la session de livraison l'a tué (code 143). **Cause du blocage : non établie** (un `npm ci` sur le réseau, ou `docker-buildx`, sans délai) ; la correction n'en dépend pas : un harnais qui peut attendre sans fin est le défaut.
**Deux défauts, deux corrections** :
- **a — une commande qui peut bloquer a une borne, et un échec NOMMÉ.** `scripts/lib/borne.sh` fournit `borner <secondes> <commande…>` (`timeout`, puis arrêt forcé 15 s plus tard) : un dépassement écrit « DÉLAI DÉPASSÉ » avec la durée et la commande, et rend 124. Tous les `docker build` et `docker compose … build` des harnais (`verify-scripts.sh` ×2, `verify-mcp.sh`, `verify-spark.sh` ×3) passent par elle ; la borne se règle (`VERIFY_BUILD_DELAI`, 1200 s par défaut). Un contrôle de sources (`webapp/src/lib/scripts-bornes.test.ts`) refuse toute construction ou tout `docker pull` d'un script sans borne.
- **b — le verrou de campagne a une durée maximale.** `scripts/lib/campagne.sh ouvrir` arrête la commande (tout l'arbre de ses processus) au bout de `CAMPAGNE_DUREE_MAX` secondes (21 600 par défaut, six heures ; `--duree-max <s>` à l'ouverture), écrit « CAMPAGNE : durée maximale dépassée » avec le nom et la commande, **libère le verrou** et rend 124. Une campagne légitimement plus longue relève la borne, en le disant ; elle ne l'ôte pas. Cette borne couvre aussi ce que `borner` ne couvre pas : les ~60 `curl` locaux des harnais, qui restent sans `--max-time`.
**Preuve** : `scripts/verify-campagne.sh` (section 9 : durée maximale et `borner`, 11 contrôles), le contrôle de sources `scripts-bornes.test.ts` (rouge sur les six sites sans borne, vert après), et la construction RÉELLE de `webapp` bornée à 4 s (arrêtée à 4,0 s, code 124, « DÉLAI DÉPASSÉ après 4 s » nommé dans le journal, aucun `docker-buildx` resté vivant). **Relevé en chemin** : `verify-campagne.sh` rendait déjà une anomalie — sa preuve « Playwright est gardé » énumérait par `--list`, que `INC-297` a exempté de la garde ; elle charge maintenant la configuration par un `--grep` sans cible. **Rejoué** le 2026-11-25 sous le verrou de campagne (`--duree-max 5400`), à la demande de la session de livraison : `verify-scripts.sh` entier, deux constructions sans cache comprises, **118 vérifications, aucune anomalie**. **CLOSE le 2026-11-25** (le blocage de 13 h ne s'est pas reproduit ; sa cause reste non établie, mais il serait désormais arrêté et nommé).

**Défaut de la première version, relevé par la session de livraison (2026-11-25), corrigé** : une commande qui sortait en échec AVANT la durée maximale était rapportée « durée maximale dépassée » avec le code 124 (3 fois sur 15 mesurées). Cause : à la fin de la commande, le veilleur était arrêté en tuant d'abord son `sleep` ; le sous-shell passait alors à l'étape suivante et déclarait le dépassement. Correction : le veilleur est tué avant son sommeil, et il ne déclare un dépassement que si la commande est encore vivante (`kill -0`). Preuve : `verify-campagne.sh` (40 commandes en échec avant la borne rendent leur code 7 sans message ; une commande réussie rend 0), 46 contrôles, aucune anomalie.

### INC-368 — `verify-cards.sh` et `verify-colonnes-protegees.sh` rejouent à leur fin les suites ENTIÈRES (`e2e:api`, `e2e:ui`) : 63 et 27 minutes pour une unité qui n'en prouve qu'une poignée

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-25 par la session de livraison (`p2enjoy-crm-11`), campagne du lot 411cfe37 ; instruit par `p2enjoy-crm-dd`. Suite d'INC-246.*
**Mesuré** (journaux de campagne) : `verify-cards.sh` 63 min et `verify-colonnes-protegees.sh` 27 min, `verify-harness.sh` 78 min ; les trois relancent EN INTERNE `npm run e2e:api` (et `e2e:ui` pour `verify-cards.sh`) sur une base que la campagne a déjà accumulée — d'où des rouges que la base fraîche ne rend pas (INC-246, la cible qui se déplace). Les sections propres de `verify-cards.sh` et de `verify-colonnes-protegees.sh` prouvent l'unité par leurs propres appels d'API ; la suite entière en fin de course est une preuve de non-régression générale, que la campagne principale rejoue déjà une fois.
**Décision (session de livraison, 2026-11-25).** (a) `verify-harness.sh` n'est PAS borné : il a pour objet la suite entière (ses comptes exacts de scénarios) ; il se joue seul, sur base fraîche, hors de la campagne principale. (b) `verify-cards.sh` et `verify-colonnes-protegees.sh` ne rejouent plus par défaut que les **specs de leur unité**, énumérées en tête de fichier ; les suites entières restent disponibles par `--suites-completes`. La section « Suites » garde `test:sql`, `test:unit`, `typecheck`, `types:check` et `build` (rapides).
**Spécification** : `docs/SPEC-test-harness.md` §3.17. **Preuve** : un contrôle de sources (les specs énumérées existent et appartiennent à un projet Playwright), et le harnais joué sur base fraîche sous verrou : durée et verdict consignés. **Mesuré le 2026-11-26** : sous verrou `dd-368`, base accumulée par la campagne — `verify-cards.sh` : **50 contrôles, aucune anomalie, 21 min 14 s** (63 min avant) ; `verify-colonnes-protegees.sh` : 59 contrôles verts, **1 en échec** — « après restauration, l'écriture rend encore 401 » (section 4, AVANT les suites ; sans rapport avec la correction, fiche INC-370) ; les deux sections « specs de l'unité » (3 et 2 specs) sont vertes. Contrôle de sources `webapp/src/lib/specs-unite.test.ts` : 4 tests verts. **CLOSE le 2026-11-26** : `verify-colonnes-protegees.sh` rejoué entier sous verrou `dd-370b` — 60 contrôles, aucune anomalie, specs de l'unité comprises (le rouge du premier passage était INC-370).

### INC-369 — `verify-board.sh` rend un rouge « le harnais a laissé le produit dégradé » sans rien en montrer : impossible de distinguer une vraie dégradation d'une modification concurrente de l'arbre

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-26 par la session de livraison (`p2enjoy-crm-11`), campagne du lot 411cfe37 ; instruit par `p2enjoy-crm-dd`.*
**Mesuré** : sur 73 contrôles, un seul échoue — le rejeu final de `npm run test:unit` (« rouge APRÈS restauration »). Les quatre contrôles « rendu tel qu'à l'entrée » (`board.ts`, `Board.tsx`, `RouteTrack.tsx`, `channels.ts`) sont verts, et `npm run test:unit` rejoué ensuite dans l'arbre : 280 fichiers, 6467 tests, VERT. **Le défaut** : le journal du rejeu final est écrit dans `$TRAVAIL`, supprimé à la sortie, et le harnais n'en affiche rien — un rouge dû à une autre session qui modifie `webapp/src` pendant la campagne (le rejeu lit tout l'arbre), ou à un test sous délai par charge, ne se distingue pas d'une vraie dégradation. **Cause du rouge : non établie** (hypothèse : modification concurrente ; non reproduite).
**Correction** : sur rouge du rejeu final, le harnais affiche les lignes d'échec, le bilan vitest, la fin du journal et le nombre de fichiers modifiés sous `webapp/src`. **Preuve** : `verify-board.sh` rejoué entier sous verrou (verdict consigné) ; la branche d'échec jouée sur un journal factice. **CLOSE le 2026-11-26** : harnais rejoué entier sous verrou (`dd-board`) — 73 contrôles, aucune anomalie, le rouge n'est PAS reproduit (cause non établie, hypothèse d'une modification concurrente de l'arbre) ; la branche d'échec affiche désormais lignes FAIL, bilan vitest, fin du journal et fichiers modifiés sous `webapp/src`. **Seconde occurrence (2026-11-26, rejeu de `verify-colonnes-protegees.sh`, section Suites)** : `npm run test:unit` rouge pendant le rejeu, vert l'instant d'après à l'arbre courant (281 fichiers, 6472 tests ; 280 avant) — un fichier de test a été ajouté par une autre session en cours de passage ; même mécanisme que la campagne de livraison, cause consignée, non reproduite.

### INC-370 — `verify-colonnes-protegees.sh` : « après restauration, l'écriture rend encore 401 » après la seconde reconstruction de la section 4

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-26 par la session `p2enjoy-crm-dd`, en rejouant INC-368 sous verrou `dd-368`.*
**Mesuré** : section 4, après `rejouer_14` (reconstruction du répertoire) la seconde fois, `patch_adresse "$T_ADMIN"` attend 403 et reçoit **401** ; le contrôle précédent (la même écriture après la première reconstruction) rend bien 200/204, et la section 5 emploie un jeton redemandé (`T_ADMIN_INC238`) — ce qui explique qu'elle, elle passe. **Reproduit le 2026-11-26 (second passage, corps consigné)** : `{"code":"PGRST303","message":"JWT expired"}`. **Cause établie** : le jeton INTERNE d'un script vaut **300 s au plus** (`scripts/lib/sso.sh`, `sso_jeton_interne`, CRM-092 : « un script qui dure plus longtemps redemande un jeton ») ; le harnais l'obtient en section 3 et le réutilise après deux reconstructions de plusieurs minutes. La première réutilisation passait parce qu'elle tombait sous 300 s. Ce n'est ni une course ni un défaut du produit : le produit refuse un jeton expiré, comme il le doit. **Correction** : `rejouer_14` redemande les trois jetons après chaque reconstruction ; l'échec affiche désormais le corps de la réponse. **Risque voisin, non mesuré** : tout harnais qui garde un jeton obtenu au début d'un long parcours (les 19 harnais qui appellent `sso_jeton_interne`). **Preuve** : `verify-colonnes-protegees.sh` rejoué entier sous verrou `dd-370b` : **60 contrôles, aucune anomalie** (le 401 avait été reproduit par `dd-370`). **CLOSE le 2026-11-26.**

### INC-371 — un harnais qui garde un jeton interne (300 s) par-dessus une opération longue s'expose au « JWT expired » : recensement des 19 harnais

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Demandé le 2026-11-26 par la session de livraison (`p2enjoy-crm-11`), suite d'INC-370 ; instruit par `p2enjoy-crm-dd`.*
**Rappel** : le jeton interne d'un script vaut 300 s au plus (`scripts/lib/sso.sh`, CRM-092). **Recensement** (analyse statique : jetons gardés au niveau haut du harnais, opération longue — reconstruction de la base, `e2e`, build, `test:sql` — entre l'obtention et le dernier emploi) sur les **19** harnais qui appellent `sso_jeton_interne` : **`verify-colonnes-protegees.sh`** (corrigé par INC-370), **`verify-workflows.sh`** (jetons ligne 509, reconstruction ligne 684, `T_BIZDEV` réemployé ligne 693 : **exposé, non encore échoué à notre connaissance parce que la mesure n'a pas été faite**) ; les 17 autres n'ont aucune opération longue entre l'obtention et l'emploi. **Limite** : l'analyse ne voit pas une longue suite de petites requêtes ; elle ne mesure pas les durées. **Deuxième limite, relevée le 2026-11-26 (`INC-339` point 3)** : une fonction qui reconstruit, définie avant l'obtention des jetons et appelée après, échappait au contrôle (`verify-copie-workflow.sh`) ; **levée le 2026-11-28 par le Lot G** (le contrôle suit les fonctions qui reconstruisent ; quatre harnais corrigés).
**Correction** : (a) `verify-workflows.sh` redemande ses jetons après sa reconstruction ; (b) un **contrôle de sources** (`webapp/src/lib/jetons-harnais.test.ts`) refuse tout harnais où un jeton gardé est réemployé après une opération longue sans avoir été redemandé — il aurait attrapé INC-370 ; (c) pas de refonte des 17 autres, sans nécessité mesurée. **Spécification** : `docs/SPEC-test-harness.md` §3.18. **Preuve** : le contrôle de sources rouge avant la correction de `verify-workflows.sh` (il le nomme), vert après ; `verify-workflows.sh` rejoué entier sous verrou. Connecteur MCP : sans objet. **CLOSE le 2026-11-26** : `verify-workflows.sh` rejoué sous verrou `dd-371` (62 min) — sections 1 à 8 vertes sauf un comptage périmé étranger (INC-373), dont « restauration constatée » et « et le refus est de nouveau opposé au business developer » : la section où `T_BIZDEV` était réemployé après la reconstruction rend bien 403, jeton redemandé. **Rejeu arrêté pendant la section 9** (`e2e:ui` entier, ~60 min) pour libérer le verrou à 7a et 30 : ses échecs (`test:unit`, `types:check`, `e2e:api`) sont de l'état de l'arbre au moment du passage, pas d'INC-371 — voir INC-373.

### INC-372 — la garde `prebuild` d'INC-177 casse tout build hors du poste : `node:24-alpine` n'a pas bash, la livraison s'interrompt

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-26 par la session de livraison (`p2enjoy-crm-11`) : `scripts/spark/livrer.sh --revision 67eb7d6e` échoue au build de la webapp dans la cellule ; production intacte (e550be2d) ; instruit par `p2enjoy-crm-dd`.*
**Mesuré** (reproduit) : `docker run --rm -v "$PWD":/src:ro -w /src node:24-alpine sh -c 'npm run prebuild'` → « `env: can't execute 'bash': No such file or directory` », code 127. Le script `prebuild` de `package.json` appelle `scripts/lib/campagne.sh garde-build`, dont le shebang est `#!/usr/bin/env bash` ; `livrer.sh` (l.212-213) construit dans `node:24-alpine`, sans bash. **Introduit par** `166c88f5` (INC-177, seconde forme du piège : un build qui écrase le `webapp/dist` servi). **Pourquoi aucun harnais ne l'a vu** : `verify-campagne.sh` prouve la garde sur le poste, avec bash ; aucun ne joue `npm run build` dans l'image de livraison.
**Cause** : la garde est une affaire du POSTE (le verrou et l'aperçu du port 4173 n'existent que là), mais elle s'exécute dans tout environnement qui lance `npm run build`.
**Correction** : le script `prebuild` ne lance la garde que si `bash` existe (`command -v bash >/dev/null 2>&1 || exit 0; scripts/lib/campagne.sh garde-build`) ; la garde elle-même rend déjà 0 quand aucun aperçu n'écoute. **Preuve** : `verify-campagne.sh` joue le script `prebuild` dans `node:24-alpine` (rouge avant : code 127, vert après : code 0) et prouve que la garde SUR LE POSTE refuse toujours un build pendant qu'une campagne sert l'aperçu ; contrôle de sources du script `prebuild`. **CLOSE le 2026-11-26** : rouge avant (code 127 dans `node:24-alpine`), vert après — `verify-campagne.sh` : 48 contrôles, aucune anomalie (la garde refuse toujours un build sur le poste ; l'image de livraison passe). **Régression que j'ai introduite et corrigée le 2026-11-26** : mon message d'échec contenait « docker pull », que le garde d'INC-367 (`scripts-bornes.test.ts`) refuse — `npm run test:unit` rouge après 66a7bb3a ; message reformulé. Je n'avais pas rejoué les unitaires avant de pousser. **La livraison elle-même** : prouvée par la relivraison de la session de livraison (le build est passé dans la cellule) ; avant cela, non prouvée ici (`livrer.sh`, `npm ci` + `npm run build` dans la cellule) — c'est la relivraison de la session de livraison qui le prouve.

### INC-373 — `verify-workflows.sh` : un comptage de triggers périmé, et une section « Suites » qui rejoue les suites entières (62 min sous verrou)

**CLOSE le 2026-11-26.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevé le 2026-11-26 par `p2enjoy-crm-dd`, en rejouant INC-371 ; borner les suites demandé par la session de livraison (`p2enjoy-crm-11`), sur le modèle d'INC-368.*
**Mesuré** : (a) section 6, « triggers du catalogue : 4, attendu 3 » — `workflow_nodes_catalog_audit` existe (journal d'audit) : le comptage ne dit plus rien de la garde d'archivage qu'il cite ; la ligne suivante, qui NOMME la garde, passe. (b) section 9 : `npm run e2e:api` et `npm run e2e:ui` entiers, plus de 60 minutes sous le verrou de campagne, pendant que 7a et 30 attendent ; les trois échecs vus (`test:unit`, `types:check`, `e2e:api`) viennent de l'arbre d'une autre session au moment du passage (un `docker build` sans borne dans MON message d'échec d'INC-372 — corrigé ; la migration `0207` de 30 appliquée avant la régénération des types), non de l'unité.
**Troisième écart, mesuré au rejeu `dd-373`** : section 3, « workflows globaux : 2, attendu 1 » — le seed porte DEUX workflows globaux (« Cycle commercial standard », par défaut, et « Cycle commercial — checklists », `…c6801`, non par défaut : `docs/SPEC-seed.md` §28.1) ; le comptage datait d'avant la seconde. **Décision** : (a) le contrôle nomme les quatre triggers au lieu de les compter, et nomme les deux workflows globaux du seed (identifiants `5eed0000-…`, à l'abri des résidus) ; (b) `verify-workflows.sh` ne rejoue que les specs de son unité — API : `e2e/api/workflows.spec.ts` ; interface : `e2e/ui/administration-workflows.spec.ts` — et `--suites-completes` rétablit les suites entières (`docs/SPEC-test-harness.md` §3.17). `test:unit` et `types:check` restent entiers : rapides, mais ils lisent l'arbre de tout le monde (limite, non traitée ici).
**Preuve** : le contrôle de sources `specs-unite.test.ts` étendu à ce harnais ; `verify-workflows.sh` rejoué entier sous verrou (`dd-373b`) : **53 contrôles, 1 en échec** — `npm run typecheck`, étranger : `webapp/src/lib/database.types.ts` modifié et non committé par la session qui livre la `0207`, contre `database.types.test-d.ts` (ligne 1383) pas encore mis à jour. Tous les contrôles de l'unité sont verts : deux workflows globaux nommés, quatre triggers nommés, restauration et refus après reconstruction, specs de l'unité en API et en interface. **CLOSE le 2026-11-26** pour ce qui relève d'INC-373 ; le rouge `typecheck` est celui de l'arbre d'une autre session.

### INC-374 — la décision 1009 (7) ne peut pas faire converger le rejeu de la `0106`, de la `0125` et de la `0132` par une migration nouvelle

**ARBITRÉE (décisions 1050 (1), 1056, 1066) — voie B, SEIZE migrations réécrites, AUCUNE exemption ; CLOS le 2026-11-30 — fait et prouvé en développement (décision 1070), geste de production du contrat §2.91 joué (décision 1079)** — harnais/migrations : les seize fichiers (0106, 0125, 0132, 0134, 0148, 0152, 0174, 0176, 0178, 0179, 0180, 0183, 0185, 0197, 0201, 0208) sont rendus rejouables, leurs seize empreintes sont réinscrites au registre de production dans une fenêtre de la session de livraison (contrat `docs/PROD_MIGRATIONS.md` §2.91) ; `docs/SPEC-test-harness.md` §3.24. `INC-339` (4) l'attend.

*Relevée le 2026-11-26 par `p2enjoy-crm-dd` (Lot G), en préparant la spécification de la migration nouvelle d'`INC-339` (4) que la décision 1009 demande. **Aucun code, aucune migration écrite** : la contradiction est consignée et l'arbitrage demandé (`CLAUDE.md` §5, « Traçabilité »).*
**Ce que la décision demande** : « une migration nouvelle pose ce qui manque à la `0106`, la `0125` et la `0132`, pour que le rejeu converge de nouveau — non l'exemption nommée ».
**Ce que les sources établissent** (lues le 2026-11-26) :
1. **La `0106`** : `drop function if exists public.queue_outbound_email(<ancienne signature>)` puis `create function public.queue_outbound_email(<nouvelle signature>)` **sans `or replace`** (l. 116-118). Rejouée sur l'état qu'elle vient de produire, la seconde exécution rend « function … already exists with same argument types ». **Le harnais joue chaque fichier suivi de sa copie octet pour octet, JUSTE après lui, avant le fichier suivant** (`scripts/verify-migrations.sh`, §2 : `NNNN_nom.sql` puis `NNNN_nom_rejeu.sql`). **Aucune migration, écrite après la `0106`, ne peut s'intercaler entre l'original et sa copie** ; le texte de la `0106` ne change pas, et c'est ce texte qui échoue.
2. **La `0125` et la `0132`** convergent `card_events_type_check` (`add constraint`) **sans la seconde garde** (la lecture des lignes `type <> all (…)`, INC-144 / INC-239) ; le contrôle de `verify-migrations.sh` (§ « les deux gardes de convergence ») **lit les FICHIERS** du répertoire et nomme toute migration qui l'omet. Une migration nouvelle, même munie des deux gardes, **ne modifie pas ces deux fichiers** : le contrôle les nomme toujours.
3. **Les trois fichiers sont appliqués en production et figés par leur empreinte** (registre à empreintes, `docs/DAT.md` §3.2 ; décision 865) : un fichier inscrit modifié arrête le passage.
**Conclusion** : la migration nouvelle est **sans effet sur ces trois rouges**. Ce qu'elle pourrait faire est autre : donner la seconde garde à **la dernière** migration qui converge le vocabulaire, c'est-à-dire à l'autorité qui gagne sur un rejeu complet — ce qui ne change pas le verdict d'un contrôle qui lit chaque fichier.
**Les voies, pour que le responsable tranche** :
- **A — l'exemption nommée** (la recommandation de la session, qu'elle maintient) : `verify-migrations.sh` ne joue pas la copie de la `0106`, et n'exige pas la seconde garde de la `0125` et de la `0132` ; la liste est **fermée et nommée**, chaque entrée porte son motif, et un contrôle fait échouer toute migration **nouvelle** qui voudrait y entrer. Aucun fichier appliqué n'est touché ; aucune opération de production.
- **B — réécrire les trois fichiers** (`or replace`, seconde garde) **et réinscrire leur empreinte au registre de production** : une écriture dans la base de production, sur instruction humaine explicite (`CLAUDE.md` §9), sans bénéfice produit.
- **C — la migration nouvelle seule** : elle n'efface aucun des trois rouges ; elle n'est pas recommandée comme remède, seulement comme complément de A si le responsable veut que l'autorité finale du vocabulaire porte les deux gardes.
**Statut : ouverte — arbitrage du responsable demandé** ; `INC-339` (4) attend sa réponse, le reste du Lot G avance.

**MESURE du 2026-11-29 (`p2enjoy-crm-dd`, voie B de la décision 1050 (1), étendue aux sept fichiers par la décision 1056).** Lue sur le répertoire PRÉPARÉ hors de l'arbre (les sept réécritures : `0106` en `or replace`, la seconde garde sur `0125`, `0132`, `0148`, `0176`, `0180`, `0197`), joué par le VRAI runner sur la pile de développement, sous verrou, base restaurée ensuite. **(1) La section 2.1 de `verify-migrations.sh` est rouge AVANT d'atteindre la `0106`**, et elle l'est depuis `INC-318` : le runner refuse un fichier qui porte sa propre transaction (`begin;` / `commit;`) sauf s'il est NOMMÉ dans sa liste fermée de onze, et la copie `NNNN_nom_rejeu.sql` d'un de ces onze a un autre nom — `0034_lecture_track_transitive_rejeu.sql` est refusée, la sentinelle de §2.2 est « non concluante ». Défaut du HARNAIS, indépendant des migrations ; correction retenue : la copie est l'original SANS ces instructions (le runner pose la transaction), sans toucher au runner (`docs/SPEC-test-harness.md` §3.24). **(2) La section 7 nomme SIX migrations sans la seconde garde**, et non deux : `0125`, `0132`, `0148`, `0176`, `0180`, `0197`. **(3) Le rejeu doublé, une fois (1) et (2) traités et la `0106` complétée (une SECONDE fonction, `marquer_envoi_reussi`, sans `or replace`), passe `0106` à `0133` — les gardes de `0125` et de `0132` tiennent — puis tombe sur NEUF fichiers de plus, hors des sept** (la liste est complète : le runner s'arrête à la première erreur, la copie fautive est retirée du tour suivant, et le tour 11 est vert) : `0134` (retrait de colonnes — `drop trigger` / `drop function` sans `if exists`, 951 lignes), `0152` (`drop constraint card_common_fields_id_workspace_key` : des clés étrangères en dépendent), `0174` (`add column` sans `if not exists`), `0178` (`drop function` sans `if exists`), `0179` (`add column content_id`), `0180` (déjà dans les sept ; `add column deleted_at`, tables, index, trigger, politique), `0183` (`create table mail_labels`), `0185` (`create table mcp_prompts`), `0201` (`create function organization_list` sans `or replace`), `0208` (vingt-trois `rename`, le lot 1 d'`INC-286`, appliquée en production le 2026-11-29). **Classement** : faciles (une ou quelques instructions) `0174`, `0178`, `0179`, `0183`, `0185`, `0201` et le reste de `0180` ; structurels `0134`, `0152`, `0208`. **L'autorisation de la décision 1056 porte sur sept fichiers : aucun des neuf autres n'est touché ; la décision de la session de livraison est demandée** — (a) réécrire les six faciles (treize lignes au registre de production) et exempter les trois structurels par une liste fermée et nommée du harnais (option A d'`INC-374` limitée à ce qui ne se réécrit pas sans risque) ; (b) tout réécrire (seize lignes) ; (c) s'en tenir aux sept et exempter les neuf autres. **Statut : voie B en cours ; périmètre en attente de décision.**

**FAIT ET PROUVÉ EN DÉVELOPPEMENT le 2026-11-29 (décision 1070 ; `p2enjoy-crm-dd`, sous trois verrous courts).** Les seize fichiers réécrits sont dans l'arbre, `scripts/verify-migrations.sh` corrige ses copies à transaction propre (§3.24), et le registre de la base de développement porte les seize empreintes nouvelles. **Preuves** : `verify-migrations.sh` entier — **46 contrôles, aucune anomalie** (§2 : onze copies à transaction propre jouées sans leurs instructions de transaction, **414 fichiers** appliqués par le vrai runner sur une base neuve, structure de la base doublée égale à l'ordinaire sur neuf catégories, 207 inscrits ; §7 : aucune migration nommée) ; rejeu doublé vert sur une base recréée ; pour `0134`, `0152` et `0208`, schéma d'une base vide **identique** avec les anciens et les nouveaux fichiers, rejeu du fichier réécrit sans effet (empreinte identique) et rejeu de l'ancien **en échec** ; le geste du contrat §2.91 joué sur le registre de développement (**16 lignes mises à jour**, le runner passe de « REFUS — le fichier inscrit … a été modifié » à vert, l'inverse et le geste rejoués, le geste refusé sur un registre déjà à jour sans rien changer). **Une nuance consignée** : la première comparaison « doublé = simple » de ma boucle de preuve, faite sur le **dump brut** de la base, rendait quatre lignes de différence — deux paires de `GRANT` à `authenticated` et `service_role` dans l'autre ordre (`app.can_read_card_pour`, `app.est_superadmin`) : l'ordre d'un tableau d'ACL suit l'ordre des octrois, que le rejeu change ; **identique après tri** (0 ligne) ; le harnais compare neuf catégories structurelles et conclut à l'égalité — la comparaison par dump brut était trop stricte, ce n'est pas un défaut des fichiers. **Le crochet `pre-push` d'`INC-165`** a refusé le premier push (migration modifiée sans le contrat de types) : les seize fichiers portent en dernière ligne le marqueur « sans effet de types », leurs empreintes « nouvelles » ont été recalculées une seconde fois, et toutes les preuves ci-dessus rejouées sur le texte final. **Reste** : (1) **en production**, le geste du contrat `docs/PROD_MIGRATIONS.md` §2.91 — seize empreintes réinscrites, joué par la session de livraison **avant** tout `--migrate` qui suit la livraison des fichiers ; (2) `INC-339` (4) est ainsi traité côté développement ; sa clôture attend le rejeu de `verify-droits-fins.sh` (campagne de livraison). **Clos le 2026-11-30 : le geste §2.91 a été joué en production (décision 1079)** — seize empreintes relues égales aux « anciennes » (16 sur 16), mises à jour en une transaction, relues égales aux « nouvelles » (16 sur 16), registre inchangé à 207, puis la 0211 appliquée par le runner sans refus (registre 208) ; `verify-migrations.sh` entier vert en campagne. **Statut : `[x]`.**

### INC-375 — en développement, la pile se relance d'elle-même au démarrage de la machine, sans sa base, et tourne deux jours dégradée (décision 1011)

**CLOSE le 2026-11-28.** *Marque uniformisée le 2026-11-28 ; la clôture et sa preuve sont consignées plus bas.*

*Relevée le 2026-11-28 par la session de livraison (`p2enjoy-crm-c2`), consigne du responsable ; instruite par `p2enjoy-crm-dd`.*
**Mesuré** (par la session de livraison, et relu le 2026-11-28 sur la configuration résolue) : au démarrage de la machine (2026-11-26 vers 14:25), Docker a relancé les services de développement qui portent `restart: unless-stopped` — **17 des 21 services** de `docker compose -f docker-compose.yml -f docker-compose.dev.yml config` — alors que `db` est à `restart: "no"`. La pile est revenue **sans base** : `realtime` et `storage` en boucle de redémarrage, `rest` malsain, pendant deux jours. Les quatre services à `"no"` sont `db`, `migrations-runner`, `minio-createbucket` et `stalwart-init`.
**Décision du responsable** (décision 1011) : **en développement, aucun service ne redémarre de lui-même** ; la pile ne se lève que par `./runDev.sh`. **La production ne change pas** (`docker-compose.prod.yml`, la cellule Spark `docker-compose.spark.yml`) : une reprise après panne d'hôte y reste voulue.
**Correction** : `docker-compose.dev.yml` pose `restart: "no"` pour **chacun** des 21 services ; `README.md` et `docs/DAT.md` §13 disent qu'**après un redémarrage de la machine, on relance `./runDev.sh`**. **Spécification** : `docs/SPEC-test-harness.md` §3.21. **Preuve** : `scripts/verify-restart.sh`, sans pile — la configuration de développement **résolue** ne porte, pour aucun service, une politique autre que `"no"` ; celles de la production et de la cellule Spark sont **égales à leur carte de référence** ; le contrôle est rouge avant la correction (17 services fautifs) et verte après, et il l'est aussi sur une surcouche mutée (un service oublié). Connecteur MCP : sans objet. **CLOSE le 2026-11-28** : `scripts/verify-restart.sh` — rouge avant (17 services de développement sur 21 à `unless-stopped`, nommés), **7 contrôles, aucune anomalie** après, dans l'arbre ; la production (9 services) et la cellule Spark (12) égales à leur carte ; deux surcouches mutées nommées fautives ; `docker compose config` valide avec le vrai `.env`. **Reste** : la surcouche ne prend effet qu'à la prochaine recréation de la pile (`./runDev.sh`), non rejouée ici (le verrou est celui de la session de livraison).

### INC-376 — `verify-droits-fins.sh --rapide` ne borne pas ses sous-harnais : `verify-tracks.sh` joue `npm run e2e:ui` EN ENTIER sous le verrou (52 min)

**OUVERTE (état établi le 2026-11-28)** — harnais : `verify-droits-fins.sh --rapide` ne borne pas ses sous-harnais (`verify-tracks.sh` joue `npm run e2e:ui` en entier sous le verrou, 52 min) ; décision : les borner aux specs de leur unité (`--suites-completes` pour l'entier) ; code à faire avec sa spécification (`docs/SPEC-test-harness.md` §3.17). Porteuse : session harnais (dd).

*Relevée le 2026-11-28 par la session de livraison (`p2enjoy-crm-c2`) ; instruite par `p2enjoy-crm-dd`. Suite d'`INC-368` / `INC-373`.*
**Mesuré** : le rejeu de `verify-droits-fins.sh --rapide` tenait le verrou depuis 52 minutes, pendant qu'une autre session l'attendait depuis plus de deux heures : `--rapide` n'est pas une borne — `verify-droits-fins.sh` appelle ses onze sous-harnais, dont `verify-tracks.sh --rapide`, qui rejoue `npm run e2e:ui` entier. **Décision** (session de livraison) : borner les sous-harnais de `verify-droits-fins.sh` aux specs de leur unité, sur le modèle d'`INC-368` et `INC-373` (`--suites-completes` pour l'entier). **Instruit le 2026-11-28 (lecture des sources)** : `verify-droits-fins.sh` joue onze sous-harnais en `--rapide` ; **un seul** lance une suite entière — `verify-tracks.sh` : (a) **sa dégradation « contraste du jeton success » (l. 524)** exécute `npm run e2e:ui` EN ENTIER pour constater qu'il échoue, alors que la preuve visée (« chaque pilule tient le contraste AA ») est dans `e2e/ui/tracks.spec.ts` ; (b) hors `--rapide`, sa section 5 rejoue `e2e:api` et `e2e:ui` entiers. Les dix autres sous-harnais n'exécutent aucune suite Playwright entière (`verify-coherence-workflow.sh` nomme déjà sa spec ; `verify-workflows.sh` est borné par `INC-373`). **Décision** : `verify-tracks.sh` suit le modèle d'`INC-368` / `INC-373` — `SPECS_API_UNITE=(e2e/api/tracks.spec.ts)`, `SPECS_UI_UNITE=(e2e/ui/tracks.spec.ts)`, `--suites-completes` pour l'entier — et **sa dégradation du contraste ne joue que `e2e/ui/tracks.spec.ts`** (le build est refait à chaque exécution du projet `ui`, `e2e/playwright.config.ts`). Le contrôle de sources `specs-unite.test.ts` couvre ce harnais. **Preuve** : `verify-tracks.sh --rapide` rejoué sous verrou, durée consignée avec la durée d'avant ; la dégradation reste ROUGE (le harnais n'est pas complaisant) puis la restauration est constatée. **CLOSE le 2026-11-29** : `verify-tracks.sh --rapide` rejoué sous verrou — il va jusqu'à son bilan, **la dégradation du contraste reste ROUGE avec la seule `e2e/ui/tracks.spec.ts`** (« le projet « ui » échoue bien »), toutes les restaurations sont constatées (politiques, privilège, seed, fichier de jetons rendu octet pour octet) ; durée **25 min 42 s** sous le verrou (trois reconstructions et dix dégradations de la suite pgTAP comprises ; je n'ai pas de durée d'avant pour ce harnais seul — celle du rejeu de `verify-droits-fins.sh` qui l'appelait dépassait 52 min). Une anomalie, étrangère à l'unité : le compte du viewer (« ligne d », 5 attendus) — `legacy-2023` est en corbeille et n'est plus lue par lui (`docs/SPEC-corbeille.md` §8.4) : les tracks sont **nommés**, vérifié en isolation (`INC-339` (1) pour ce harnais).

### INC-377 — `verify-migrations.sh` s'arrête au premier échec de sa section 2.1 et laisse la base à demi remontée : les sous-harnais suivants de `verify-droits-fins.sh` mesurent une base cassée

*Relevée le 2026-11-28 par `p2enjoy-crm-dd` (Lot G), en relisant les journaux de sous-harnais d'un rejeu de `verify-droits-fins.sh` arrêté ; liée à `INC-339` (4) et `INC-374`.*
**Mesuré** : le journal de `verify-migrations.sh` s'arrête sur « ECHEC une migration ne se rejoue pas sur l'état qu'elle vient de produire » (la `0106`, `INC-374`) — **sans aucune ligne ensuite**. Cause, à `scripts/verify-migrations.sh` l. 332 : la ligne de diagnostic `grep -E 'application de|ERROR' … | tail -3 | sed …` rend 1 quand le journal ne porte aucune de ces deux marques ; sous `set -euo pipefail`, **le script s'arrête là**. La section 2.1 a pourtant reconstruit la base sur le **répertoire doublé** (`reconstruire_base_dev --migrations`, qui laisse « la pile à demi remontée et le registre sur DIR » : seuls `db` et `storage` remontent) ; **la reconstruction ordinaire de la section 2.3, qui la restaure, n'est jamais jouée**. Les sous-harnais suivants de `verify-droits-fins.sh` — `verify-authz.sh` (« `app.resolve_access` n'existe pas » : 14 assertions sur 15 rouges, l'empreinte des fonctions perdue) et `verify-seed.sh` — mesurent donc une base cassée, et leurs rouges ne disent rien du produit.
**Décision** : (a) un échec n'arrête pas le diagnostic (`|| true` sur les lectures de journal) ; (b) **un piège `EXIT` rétablit la base** (`reconstruire_base_dev` ordinaire) tant que la section 2.3 n'a pas joué sa propre reconstruction : un harnais qui dégrade la base la restaure **même quand il échoue** (`docs/SPEC-test-harness.md` §3.5, §3.6). **Spécification** : §3.20 (g). **Preuve** : rouge avant — le harnais, rejoué sur la `0106` non rejouable (`INC-374`), s'arrête **sans restaurer** (la base n'a plus ses fonctions `app.*`) ; vert après — il va jusqu'au bout, rend son échec nommé, et laisse une base **seedée** (compte des profils). **CLOSE le 2026-11-29** : **rouge avant** — l'ancien harnais s'arrête après l'échec de 2.1 (journal de 18 lignes, sans bilan) et laisse une base **sans `public.profiles`** ; **vert après** — le nouveau (diagnostic non arrêtant, empreinte de la base doublée non arrêtante, piège de restauration) va jusqu'à son bilan (**45 contrôles**, 224 s), la section 2.3 reconstruit, et la base est **intacte** (4 profils, `app.resolve_access` présente, comptes constatés avant et après). Ses 4 anomalies sont des conséquences d'`INC-374` (la `0106` non rejouable ; la sentinelle qui échoue sur la copie de la `0106` ; la structure de la base doublée ; les migrations `0125` et `0132` sans seconde garde).

### INC-378 — `mcp/tests/test_integration_vues.py` : deux preuves lisent des affaires du jeu que les campagnes d'interface déplacent, et rougissent après elles

*Relevée le 2026-11-29 par `p2enjoy-crm-c2` (session de livraison), pendant la campagne du lot `70bf3608` ; ouverte par la session `p2enjoy-crm-30` à sa demande.*
**Constat.** `verify-mcp.sh` (section 5, intégration) : `test_driss_lit_sa_vue_et_celle_de_l_espace_et_liste_les_affaires_de_sa_vue` et `test_une_vue_aux_filtres_de_champ_rend_les_memes_affaires_que_la_base` échouent **après une campagne d'interface** ; sur une base remise à zéro,
le même harnais est vert (133/133). Aucun défaut du connecteur : une dépendance à l'état accumulé.
**Lecture, à confirmer.** Les deux preuves lisent les affaires *éveillées* du channel « Refonte de site » (`5eed…0034`) : la première exige « au moins une affaire en négociation » (`assert liste["cards"]`), la seconde « au moins deux affaires éveillées » (`len(affaires) >= 2`).
Or les scénarios d'interface déplacent, endorment ou archivent des affaires de ce channel : après eux, le jeu n'en porte plus assez. Les deux preuves devraient **poser leurs propres affaires** et ne comparer qu'à elles, comme le font les preuves d'écriture du même répertoire (préfixe, nettoyage par titre).
**Pas de repro à ce stade** : la campagne d'interface complète est la seule à produire l'état ; la preuve de la correction sera donc **rouge avant sur un état fabriqué** (les affaires du channel mises en sommeil dans la transaction de la preuve) et **verte après**.
**Décision** : les deux preuves créent leurs affaires de sonde dans le channel, à l'étape voulue, les retirent à la fin, et n'exigent plus rien du jeu. **Close le 2026-11-29 (décision 1041)** : `creer_affaire` sous le jeton de Driss frappé comme le connecteur le frappe, puis une écriture de service sur le rattachement pour l'étape ; `_retirer_sondes` par titre. **Preuve** (état fabriqué : les trois affaires éveillées de « Refonte de site » mises en sommeil le temps de la preuve, puis rendues) : base normale, ancien et nouveau 4/4 ; état fabriqué, **ancien rouge** (`test_driss_lit_sa_vue_…` et `test_une_vue_aux_filtres_de_champ_…`, 2 échecs sur 4), **nouveau vert** (4/4) ; l'état est rendu, aucune sonde ne reste.

### INC-379 — une reconstruction interrompue laisse la pile à demi arrêtée sans le dire : `rest`, `storage` et `realtime` sont restés « Exited » ≈ 4 minutes

*Relevée le 2026-11-29 par la session `p2enjoy-crm-30`, rapportée par la session de livraison (`p2enjoy-crm-c2`) ; instruite par `p2enjoy-crm-dd`.*
**Mesuré** : `rest`, `storage` et `realtime` ont reçu un SIGTERM à **03:26:40 UTC** (« FinishedAt » relu par `docker inspect`), soit **04:26:40 CET** — l'instant où j'ai arrêté `verify-droits-fins.sh` par un veilleur (§3.20 (h)). **Ce n'était pas la sonde** (finie à 03:57 CET, code 0 à chaque reconstruction), et la première lecture de la session de livraison (« 03:26 ») était en UTC. **Mécanisme** : le `TERM` déclenche le piège de sortie du harnais, dont la garde d'empreinte (`scripts/lib/empreinte.sh`) appelle `reconstruire_base_dev` ; celle-ci commence par `compose rm -sf rest storage realtime …` (le SIGTERM) ; mon `KILL` est tombé 2 s plus tard, **avant** le `compose up`. Les trois services sont restés arrêtés jusqu'à ce que 30 les remonte (`compose up --no-deps --wait`, 04:30:22 CET) ; depuis `INC-375` (décision 1011) rien ne relève un service arrêté. **Mon erreur d'analyse** : j'avais écrit que le `KILL` avait précédé toute action de la reconstruction — fausse ; seule la base (`db`) était encore là.
**Le défaut de harnais, distinct de mon veilleur** : `reconstruire_base_dev` n'a **aucune protection contre l'interruption** : un `TERM`, un `INT` ou un `KILL` après le `rm -sf` laisse une pile sans services et, plus tard dans la fonction, une base sans seed — **sans aucune trace** de ce qui est inachevé. Le suivant ne lit qu'un état étrange.
**Décision (à confirmer par la session de livraison avant le code)** : (a) un **fichier-témoin** `$P2ENJOY_TMP/reconstruction.inachevee`, écrit après la prise du verrou de reconstruction et **retiré seulement au constat final réussi** ; (b) `scripts/lib/campagne.sh statut` et la garde (`campagne_garde`) le **disent** — « RECONSTRUCTION INACHEVÉE depuis <heure>, par <commande> : relancer `reconstruire_base_dev` » — et **refusent** (code 76) toute commande gardée autre qu'une reconstruction tant qu'il existe ; (c) un piège `TERM`/`INT` dans la reconstruction écrit sur la sortie d'erreur qu'elle est inachevée. **Pas de remontée automatique dans le piège** : une reconstruction complète dure trois minutes, et le `KILL` qui suit un `TERM` la couperait de toute façon. **Spécification** : `docs/SPEC-test-harness.md` §3.20 (i). **Preuve** : une reconstruction tuée au milieu (`TERM` puis `KILL`) laisse le témoin et la garde refuse ; la reconstruction suivante le retire et la garde laisse passer ; rouge avant (aucune trace), vert après. **CLOSE le 2026-11-29** : **ROUGE avant** (ancien code, reconstruction tuée par `KILL` après son `rm -sf`) — services restants : aucun ; une commande gardée « sql-tests » **passe** (code 0) ; `statut` n'en dit rien. **VERT après** — même scénario : la garde **refuse (code 76)** et nomme la cause et les deux commandes qui réparent (`./resetMe.sh --yes`, `reconstruire_base_dev` sous verrou) ; `statut` dit « RECONSTRUCTION INACHEVÉE depuis 04:40:47 » ; le détenteur du verrou y est soumis aussi ; `./runDev.sh` le consulte avant de démarrer ; `CAMPAGNE_FORCER=1` le contourne ; puis une reconstruction ordinaire **retire le témoin**, la garde repasse et la base est seedée (2/4/10). `verify-campagne.sh` : **63 contrôles, aucune anomalie** (13 nouveaux plus 2 pour la réparation). **Deux défauts de ma première version, trouvés par la preuve réelle et corrigés** : (1) la reconstruction de réparation appelait `apply-seed.sh`, dont la garde « seed » était refusée par le témoin — elle s'interdisait de réparer ; la réparation (`reconstruire_base_dev`, `./resetMe.sh`) déclare `P2ENJOY_REPARATION_EN_COURS=1` ; (2) `campagne.sh ouvrir`, qui prend le verrou de la commande qui répare, passait lui aussi par la garde — exempté (`CAMPAGNE_SANS_TEMOIN`). **Limite de la preuve** : le vert a été joué en deux temps (le refus, puis la réparation après correction du défaut 1), non en un seul passage ; et un témoin resté après ma preuve a bloqué la session 3c ≈ 4 minutes avant que je répare.

### INC-380 — `CLAUDE.md` §4 exige de lire `docs/DESIGN_SYSTEM.md` « intégralement » avant tout commit d'interface : le document ne tient plus dans une session, la règle est devenue inexécutable

*Relevée le 2026-11-29 par la session `p2enjoy-crm-30` (`CRM-130` T3), sur demande de la session de livraison (`p2enjoy-crm-c2`) ; **documents seuls** — ni `CLAUDE.md` ni la structure du design system ne sont modifiés : c'est un arbitrage du responsable.*
**Constat.** `CLAUDE.md` §4 : « Avant toute modification, revue ou commit qui touche l'UI ou l'UX, lire **intégralement** le fichier local `docs/DESIGN_SYSTEM.md` », et l'en-tête du document le répète. La session de livraison l'a rappelé pour `CRM-130` T3. **Elle n'a pas pu être tenue**, et aucune session ne le peut plus.
**Mesuré** (2026-11-29) : `docs/DESIGN_SYSTEM.md` compte **9 483 lignes, 818 932 octets**, **157 sections** de niveau 3. L'outil de lecture rend au plus 25 000 jetons par appel ; une tentative de 900 lignes en a demandé 28 190, soit **≈ 31 jetons par ligne et ≈ 295 000 jetons pour le document entier** (≥ 12 appels), davantage que le contexte dont une session dispose, lectures de code et de tests comprises. L'outil l'a dit lui-même (« plus que le contexte que vous avez ») ; la session a donc lu **les sections que le diff touche** et non le tout. Les autres documents que `CLAUDE.md` §2 demande de lire « avant toute modification significative » sont dans le même cas : `docs/JOURNAL.md` 3,4 Mo, `docs/BACKLOG.md` 2,0 Mo, `docs/INCONSISTENCY_REPORT.md` 0,9 Mo, `docs/PROD_MIGRATIONS.md` 0,64 Mo, `docs/manual.md` 0,59 Mo.
**Ce que la session a fait à la place** (méthode de repli, `docs/JOURNAL.md` décision 1047, `docs/DESIGN_SYSTEM.md` §5.119) : (1) lu **en entier** les fondations — §1 à §4, §6 à §11 — et les sections dont les composants sont **réemployés** par le diff (§5.5 à §5.9, §5.13, §5.50, §5.51, §5.59, §5.84, §5.92, §5.109, §5.113, §5.118) ; (2) cherché **par mots-clés** dans le reste ce qu'une section oubliée pourrait contredire — l'inventaire des icônes (`Unlink`, `Ellipsis`…), des couches (`z-10` à `z-50`, le guide flottant), des barres fixes ou collantes ; (3) passé le contrôle exécutable `scripts/lib/classes-css.mjs` sur le rendu construit, et les deux gardes de source existants. **Ce que cela a trouvé avant le commit** : `size-5` et `w-40`, hors de l'échelle d'espacement close du §3 ; une ligne éteinte rendue en opacité réduite, que le §5.59 interdit ; une icône déjà prise pour un autre objet (`Unlink` pour deux gestes) ; une barre collante qui n'avait pas la couche du guide flottant. **Ce que cela ne garantit pas** : une règle posée dans une section que le diff ne cite pas et qu'aucun mot-clé n'a fait remonter.
**Proposition** (à l'arbitrage du responsable). (a) **Scinder le design system** en un **index court** — les fondations (§1 à §4, §6 à §12), la table des sections et la règle de lecture — et **un fichier par section** de niveau 3 (`docs/design-system/5.113-menu-des-espaces.md`…), **chacun lisible en entier** : la plus longue section fait 25 Ko (≈ 8 000 jetons), la médiane 4,3 Ko et 90 % des sections moins de 9 Ko (mesuré sur les 158 blocs de niveau 3). Les ~760 fichiers qui citent `docs/DESIGN_SYSTEM.md §5.x` gardent leur référence : l'index la résout vers son fichier. (b) **Réécrire la règle de `CLAUDE.md` §4** en une règle exécutable : « lire en entier l'index et les fondations, **et chaque section citée par les en-têtes `@spec` des fichiers touchés**, plus les sections que la recherche des icônes, des couches et des composants réemployés désigne » ; la traçabilité `@spec` que `CLAUDE.md` §5 impose déjà **fournit** la liste des sections à lire. (c) **Rendre mécaniques les règles qui le peuvent** : le contrôle des classes existe ; y ajouter l'inventaire des icônes (une icône, un objet), des couches (`z-*`) et l'interdiction d'une opacité réduite sur une commande éteinte, pour que l'oubli d'une section ne soit pas un défaut silencieux. (d) Appliquer le même principe aux autres documents longs de `CLAUDE.md` §2 : un **index** par document, lu en entier, et la lecture de ce que la tâche touche.
**Décision** : en attente du responsable. **Conséquence en attendant** : chaque unité d'interface nomme, dans son journal et dans la section du design system qu'elle écrit, **ce qu'elle a lu et ce qu'elle n'a pas lu** (c'est déjà le cas de `CRM-161` T2.b, `CRM-166` et `CRM-130` T2 et T3) ; aucune ne déclare « relu en entier » ce qu'elle n'a pas lu.
**Mise à jour du 2026-11-29 (décision 1048).** Pour **`CRM-130` seule**, le responsable a arbitré (`AskUserQuestion`, session `p2enjoy-crm-06`) : **lecture par sections ciblées**, comme pour `CRM-159`, `CRM-160` et `CRM-161`, la lecture partielle étant dite. **La proposition générale ci-dessus (index court, un fichier par section, réécriture de `CLAUDE.md` §4) reste en attente de l'arbitrage du responsable** ; la fiche reste ouverte.
**CLOSE le 2026-11-29 — arbitrage du responsable, `docs/JOURNAL.md` décision 1050 (point 5), session `p2enjoy-crm-30` sur instruction de la session de livraison.** Le responsable a retenu **la lecture ciblée seulement** : les documents restent tels quels (la scission en index court et un fichier par section est **écartée**) ; la règle de lecture intégrale du design system (`CLAUDE.md` §4) et celle des documents de `docs/` (§2) deviennent « lire les sections pertinentes, trouvées par l'index et la recherche ». `CLAUDE.md` §2 et §4 ont été réécrits en ce sens dans le commit de la décision 1050 (`3ad2a5aa`, par la session de livraison) — vérifié par lecture de `CLAUDE.md` à `HEAD` : §2 cite « pour les documents trop longs pour une lecture intégrale … les sections qui concernent la tâche, trouvées par leur index et par recherche (décision 1050) », §4 demande les fondations et chaque section citée par les `@spec` des fichiers touchés, plus une recherche par mots-clés (icônes, couches, barres fixes, états éteints). **Conséquence pour les unités** : la méthode de repli que chacune nommait (ce qu'elle a lu, ce qu'elle n'a pas lu) devient la règle ; elle reste dite dans le journal et dans la section du design system que l'unité écrit. Aucun code, aucun outil touché.

### INC-381 — `board_lanes` et `board_lane_assignment` coûtent ≈ 20 ms par couple (rattachement, couloir de règle) : un board à couloirs s'ouvre de plusieurs secondes

*Relevée le 2026-11-29 par la session `p2enjoy-crm-30` en rejouant les preuves de `CRM-130` T3 ; **à arbitrer par la session de livraison avant la livraison de T2** (une migration nouvelle, donc un numéro libre après la `0209`).*
**Constat.** Un test d'interface qui relit l'ordre des couloirs après un geste échouait une fois sur deux sur son délai de 5 s. La trace Playwright de l'exécution en échec montre `lane_reorder` en **10 ms** et les deux lectures du board, `board_lanes` et `board_lane_assignment`, en **2 900 à 3 000 ms chacune**, sur « Maintenance » (28 affaires, trois couloirs de la preuve).
**Mesuré à la base** (`psql`, rôle `authenticated`, jeton de Camille, jeu de développement, 2026-11-29) : `board_lanes` et `board_lane_assignment` de « Couloirs » (10 rattachements, 4 couloirs dont 3 de règle) — **880 ms et 890 ms** ; la même lecture sur un channel **sans couloir** — 4 ms et 28 ms. Par prédicat, sur 10 rattachements : `step_id` 68 ms, `label_id` 115 ms, `inactive_for_days` 117 ms, `search` 113 ms, soit **7 à 12 ms par rattachement et par règle**.
**Lecture, à confirmer.** `app.lane_rule_matches(p_placement, p_rule)` est `security invoker` et appelée **une fois par couple (rattachement, couloir de règle)**, par `board_lanes` (le `member_count`) puis par `board_lane_assignment` : chaque appel relit la carte et les droits sous la RLS de l'appelant. Le coût croît en rattachements × couloirs de règle ; un channel de cent affaires et cinq couloirs de règle donnerait ≈ 10 s par lecture, et le board en fait deux.
**Pourquoi cela n'a pas été vu** : en production, **aucun couloir n'existe** (la `0209` est livrée, T2 ne l'est pas) — les deux fonctions rendent zéro ligne en quatre millisecondes ; les preuves de T1 posent peu de rattachements. Le défaut apparaît **à la première règle créée**, c'est-à-dire par le premier usage de T2 à T5.
**Pistes** (à arbitrer) : (1) évaluer chaque règle **une fois, par ensemble** — une requête qui rend les rattachements retenus, avec les mêmes prédicats que `export_cards` — au lieu de la fonction par rattachement ; (2) n'appliquer la RLS qu'une fois, en tête, par le droit de lire le channel, puis évaluer sans elle ; (3) mesurer `board_lanes` sans `member_count` (que l'écran n'emploie que pour le nombre de la bande, qu'il recalcule des cartes visibles). **La mesure est le préalable** : `EXPLAIN (ANALYZE, BUFFERS)` des deux fonctions sur un channel de volume (`CRM-046`, 26 affaires de volume dans « Prospection »).
**Décision** : en attente de la session de livraison. **En attendant** : `e2e/ui/couloirs-gestes.spec.ts` attend ses relectures 30 s (`DELAI_LECTURE`) au lieu de 5 ; aucune autre preuve n'est assouplie.
**CLOSE le 2026-11-29 — migration `0210` (session `p2enjoy-crm-30`, décision 1054, sur l'ordre de la session de livraison : « la 0210 AVANT la livraison »).** **Goulot nommé** (`CLAUDE.md` §21) : la RLS de l'appelant se réinitialise à chaque appel de `app.lane_rule_matches` (5,5 ms l'appel contre 24 ms pour une passe sur les 28 rattachements), et `board_lanes` recalculait l'attribution entière pour chaque couloir. **Changement ciblé** : `app.lane_rule_set` évalue une règle par ensemble, `app.lane_assignment` évalue chaque règle une fois, `board_lanes` calcule l'attribution une fois, `lane_rule_preview` compte par ensemble (`docs/SCHEMA.md` « Migration `0210` »). **Mesuré avant → après, mêmes cas, rôle `authenticated`** : cent affaires et cinq règles — `board_lanes` 31,6 s → 140 à 155 ms, `board_lane_assignment` 31,4 s → 132 ms ; « Couloirs » (10 affaires, quatre couloirs) 880 → 88 ms ; sans couloir 4 → 1 ms (`/var/tmp/p2enjoy-crm-30/m0210/{charge,apres}.out`, rejouables). **Mêmes appartenances avant et après** : pgTAP `0196_couloirs_lecture_par_ensemble` (36 assertions, rouge avant la migration — `app.lane_rule_set` n'existait pas —, vert après) compare l'ancienne attribution de la `0209` à la nouvelle, dans les deux sens, sous Camille, Driss et Farida. La lecture « à confirmer » ci-dessus est **confirmée** ; la piste (1) est celle qui a été retenue, la piste (2) écartée (elle changerait le sens de la RLS). **Compromis** : `app.lane_rule_matches` est conservée telle quelle (référence de la preuve, plus aucun appelant de lecture) ; les prédicats sont donc écrits deux fois — l'assertion 12 et les comparaisons de `0196` empêchent qu'ils divergent sans que la suite rougisse. Le délai de 30 s des relectures de `e2e/ui/couloirs-gestes.spec.ts` (`DELAI_LECTURE`) n'est plus nécessaire ; il est conservé tant que la campagne complète n'a pas rejoué la suite après la `0210`, puis à ramener à 5 s.

### INC-382 — `e2e/ui/pastilles-inbox.spec.ts` « le seed : l'échec d'évaluation… » est intermittent : la console porte « Blocked script execution in 'about:srcdoc' » après que le scénario l'a « consommée »

**CLOSE le 2026-11-29 (décision 1072 : cause établie par une preuve déterministe rouge avant / vert après, corrigée dans les deux scénarios concernés)** — *relevée le 2026-11-29 au soir par la session de livraison (c2) en rejouant le lot de `CRM-130` T2 à T5 : ui 208/210, puis `pastilles-inbox:185` « 1 fois sur 2 seul », hors du lot (décision 1068) ; ouverte par la session `p2enjoy-crm-30` (d5b44a2d).*
**Constat.** Le scénario de la ligne 185 échoue par intermittence avec, dans la console du navigateur, « Blocked script execution in 'about:srcdoc' because the document's frame is sandboxed and the 'allow-scripts' permission is not set » : l'assertion de fin de la fixture (`aucun warning, error ou pageerror ne reste dans le navigateur`, `e2e/ui/fixtures.ts`) voit ce message resté dans les anomalies. C'est la **visionneuse cloisonnée** d'un mail (`inbox-corps-cadre`, `sandbox="allow-popups allow-popups-to-escape-sandbox"`, sans `allow-scripts`).
**Hypothèse de c2 : « un message du seed porte sans doute un script ».** Vraie à moitié, sans être la cause. Le message de démonstration de l'invitation contient bien des pièges — un script, un gestionnaire, un lien `javascript:` (`e2e/ui/corps-html.spec.ts` : « LES PIÈGES DU SEED SONT RETIRÉS ») — mais l'application les **retire avant l'affichage**, et c'est prouvé (le cadre n'a aucun `script` ni `onclick`). Le message de console vient d'ailleurs : `e2e/ui/fixtures.ts` (`ERREUR_TRACE_CADRE_ISOLE`, `CRM-140`, §30.3, mesuré le 2026-11-11) — **c'est la trace de Playwright** (`tracing.start({ snapshots: true })`, gardée `retain-on-failure`) dont le capteur d'instantanés injecte un script dans chaque cadre, que Chromium bloque ; le même cadre ne journalise rien sans trace. Le message n'est donc pas un défaut de l'application, et il est déjà connu, nommé et « consommé » par `consommerTraceCadreIsole(page)`.
**Hypothèse de cette fiche : une course entre le cadre et la consommation.** Le scénario appelle `consommerTraceCadreIsole(page)` **tout de suite après** une assertion sur la pastille du message (`toBeVisible()` du `getByRole('img', …)` dans le DOM de l'écran), qui n'attend **pas** le cadre : le document `about:srcdoc` se charge à part, et son message peut arriver **après** la consommation et avant la fin du test — il reste alors dans les anomalies, et la fixture échoue à son contrôle de fin. L'intermittence suit l'ordre d'arrivée du message et de l'appel. À l'appui : `e2e/ui/corps-html.spec.ts`, qui n'a pas ce défaut, **attend que le cadre ait rendu le courrier** (`attendreLeCourrier`, un titre visible DANS le cadre) et consomme dans un `test.afterEach`.
**À mesurer avant de corriger (sous le verrou, `docs/SPEC-test-harness.md`)** : `--repeat-each=20` du seul scénario, **rouge avant** (au moins un échec dont la console porte ce message exactement) ; l'ordre d'arrivée du message et de l'appel, par un journal d'horodatage dans une copie jetable du scénario. **Les deux autres appelants du même motif** — `e2e/ui/sommeil-fil.spec.ts:188` et `e2e/ui/filtres-rapides-pastilles.spec.ts:206` — sont relus au même titre : le défaut est celui du motif « consommer tout de suite », non d'un scénario.
**Correction spécifiée (si la mesure confirme)** : un helper unique dans `e2e/ui/fixtures.ts`, qui attend que le cadre isolé du message ouvert ait **rendu** (le corps du document du cadre est présent), puis consomme — remplaçant l'appel immédiat dans les trois scénarios, sans élargir ce que la fixture tolère (le seul message nommé, jamais un filtre global) ; `e2e/ui/corps-html.spec.ts` garde son `afterEach`. Aucun assouplissement de la console, aucune temporisation arbitraire.
**MESURÉ le 2026-11-29 au soir, sous le verrou (session 30).** (1) **Pas de rouge en isolé** : le motif « consommer tout de suite » rejoué seul passe 20/20 (`pastilles-inbox`), 15/15 (`filtres-rapides-pastilles`) et 5/5 (`sommeil-fil`) — la course dépend de la latence et ne se voit pas à froid ; l'intermittence de la campagne n'était pas reproductible ainsi. (2) **Le mécanisme, lu dans `webapp/src/app/CorpsMessage.tsx`** : un message dont le HTML porte une image intégrée (`cid:`) ne monte son cadre qu'**après** la lecture de cette image dans le stockage (le gabarit « corps-preparation » tient la place) ; la pastille que le scénario attend s'affiche, elle, dès la ligne du message. Le message de la trace naît avec le document du cadre : il peut donc arriver après la consommation. (3) **Une preuve déterministe** (`e2e/ui/cadre-isole-tardif.spec.ts`) : la lecture du stockage est retardée de 2,5 s par le réseau — la seule substitution —, de sorte que le cadre ne peut pas exister quand l'écran est prêt. **Rouge avant** : avec `consommerTraceCadreIsole(page)` appelé tout de suite, le contrôle de fin de la fixture échoue avec, pour **seule** anomalie, « Blocked script execution in 'about:srcdoc'… ». **Vert après** : avec le helper, 5/5. (4) **`sommeil-fil.spec.ts:188` n'est PAS concerné** : à cet endroit aucun cadre n'est monté (le fil est endormi, le message fermé) et le message est arrivé bien avant ; l'y attendre échoue (5/5 rouges, « élément introuvable »). Il garde son appel immédiat, inchangé. **Les deux autres** (`pastilles-inbox:198`, `filtres-rapides-pastilles:206`), qui ouvrent l'invitation HTML, prennent le helper.
**Correction** : `consommerTraceCadreIsoleApresRendu(page)` (`e2e/ui/fixtures.ts`) attend que le corps du cadre du message ouvert soit rendu, puis consomme le message nommé — jamais un filtre global, aucune temporisation arbitraire ; `pastilles-inbox` et `filtres-rapides-pastilles` l'emploient ; `corps-html.spec.ts` garde son `afterEach`. **Vérifications** : les quatre fichiers (`pastilles-inbox`, `filtres-rapides-pastilles`, `sommeil-fil`, `corps-html`) entiers, 26 scénarios verts, sous le verrou.
**Décision** : appliquée (décision 1072, renumérotée depuis 1071 : collision avec celle d'`INC-286` lot 2, poussée dans le même intervalle).

### INC-383 — le seed d'une reconstruction meurt à « les pièces du courrier … ne sont pas dans l'état attendu » : `mail-sync` ne reprend jamais les pièces d'un message déjà connu

**OUVERTE (2026-11-30, décision 1078)** — défaut du **produit** (`mail-sync`), révélé par la campagne de livraison du 2026-11-30 (`verify-droits-fins.sh`, sa reconstruction de 01:21) ; **correction confiée par la session de livraison, sans arbitrage du responsable** : ne pas perdre une pièce reçue n'est pas un changement de comportement voulu, c'est le comportement attendu (CLAUDE.md §18). Spécification : `docs/SPEC-mail-subsystem.md` §37 ; `docs/SPEC-test-harness.md` §3.26. Porteuse : session harnais (dd).

*Relevée le 2026-11-30 par la session de livraison (`p2enjoy-crm-c2`) ; instruite par `p2enjoy-crm-dd`, en lecture seule, sur ses journaux.*
**Constat** (journal `/tmp/p2enjoy-crm/0/reconstruction.log`, copie hors dépôt dans `/var/tmp/p2enjoy-crm-dd/inc298/droitsfins-0123/`). La remontée de la reconstruction est saine (aucun « Recreate » : `INC-298` (a) a tenu). Le seed échoue à `supabase/seed/apply-seed.sh:3481` : le courrier « Dossier de consultation — monitoring Vertuo » porte **une** pièce enregistrée (`devis-refonte-vertuo.pdf:clean:extracted`) sur **cinq**. **Les deux essais, à vingt secondes d'écart, rendent le même état** : ce n'est pas une lenteur, c'est un état durable. Tout ce que le seed pose après cette ligne n'a jamais été posé (sommeil l. 3875, séquences l. 4957, tracks l. 5804, channels l. 5805, workflow l. 5807, versions l. 5823, billetterie l. 6014, « Studio web » l. 7161…) : c'est la cause commune des échecs de `verify-harness.sh` (24 specs `api`, 24 `ui`, `digest`), de `verify-board.sh` (B3 : la vente de la billetterie manque) et de la durée de 8 583 s (`docs/SPEC-test-harness.md` §3.26).
**Cause probable, non prouvée** (`mail-sync/src/mail_sync/ingestion.py` ≈ l. 410-520 ; `postgrest.py` l. 494-519). Les pièces d'un message NEUF se traitent une à une : déposer l'objet dans Storage, le scanner, l'enregistrer. `deposer_objet` **lève** `PostgrestError` sur toute erreur HTTP ou réseau, sans reprise : la relève s'arrête au milieu du message, **mais le message est déjà enregistré**. À la relève suivante (la progression du dossier n'a pas été étendue, l'UID est relu), `enregistrer_message` rend `cree = False`, et `if not cree: continue` **saute ses pièces** — « déjà déposées et analysées », dit le commentaire, ce qui est faux après une interruption. Les pièces 2 à 5 ne reviendront jamais. Le déclencheur de l'échec de dépôt de cette nuit est inconnu : les journaux de `mail-sync`, de `storage` et de `clamav` de 01:21 ont disparu avec le reset suivant.
**Production** (lecture seule par la session de livraison, 2026-11-30) : (1) journaux de `mail-sync` (conteneur du 2026-11-20, 117 329 lignes) : **une seule** `veille_compte_echoue` de panne `PostgrestError`, `postgrest_status` 502, le 2026-11-24 à 09:19:59 UTC — la fenêtre des 502 de Kong sur `/rest` (`INC-299`) ; avant le 20/11, journaux perdus ; (2) SQL des `cid:` sans pièce : 388 messages entrants, 78 pièces, **trois** messages citent un `cid:` sans pièce du même `content_id`, tous du **2026-11-10**, **antérieurs à la migration `0179`** (`content_id`, créée le 2026-11-11) : leurs pièces n'ont pas de `content_id` par construction — des **faux positifs**. **Aucune preuve de perte en production** ; une relève interrompue (24/11), dont on ne sait pas si elle tenait un message neuf. **Aucune colonne ni aucun en-tête ne porte le nombre de pièces annoncé** (ni `attachment_count`, ni `raw_path` écrit par `mail-sync`) : la seule recompte exhaustive est à la source, dans la boîte IMAP.
**Correction spécifiée** (`docs/SPEC-mail-subsystem.md` §37, décision 1078) : à chaque message traité, neuf ou connu, comparer les pièces de l'analyse à celles de la base **par empreinte, avec multiplicité**, et ne traiter que celles qui manquent ; un verrou par message dans le processus ; l'échec d'une pièce est journalisé (rang, restantes, jamais le nom). **Preuves exigées** : rouge — un dépôt qui échoue une fois sur la pièce 2 de 5, et les pièces 2 à 5 jamais posées ; vert — les cinq pièces, une fois chacune, aucune redéposée ; tests de `mail-sync` ; un E2E `mail` par une route de développement qui fait échouer un dépôt. **Hors dépôt, à la demande** : un script de recompte à la source, `--simulation` sur la boîte de développement, que la session de livraison jouera ou non en production avec le responsable. **(b) fait et prouvé le 2026-11-30 (décision 1080)** : l'échec final du seed verse la fin des journaux de `mail-sync`, `clamav`, `storage` et `kong` dans le journal de la reconstruction (`verify-reconstruction.sh --seed-seul` : rouge, puis vert). **(d) fait et prouvé en développement le 2026-11-30 (décision 1083)** : la relève compare les pièces d'un message, neuf ou connu, par empreinte avec multiplicité et ne pose que les manquantes, sous un verrou par message ; l'échec d'une pièce est journalisé (`piece_en_echec`) sans nom ni contenu ; l'outil `python -m mail_sync.recompte` recompte à la source (lecture seule par défaut, `--reparer`). Rouge avant : 7 échecs sur 11 tests unitaires (pièces 2 à 5 jamais posées) ; vert après : suite de `mail-sync` entière verte, E2E `mail` vert (`docs/SPEC-mail-subsystem.md` §37, résultats). **Reste, en production** : l'image `mail-sync` (contrat §2.93), puis, si la session de livraison et le responsable le décident, le recompte de la boîte de production. **Statut : (b) et (d) faits ; `[P]`.**

### INC-384 — `supabase/functions/session/chiffrement.test.ts` : `not.toContain('eyJ')` est faux une fois sur ≈ 2 500, par hasard

**CLOSE le 2026-11-30 (décision 1080)** — test aléatoire, sans effet sur le produit ; corrigé et mesuré : sur dix mille enveloppes, l'ancienne assertion échoue 6 fois, la nouvelle jamais. Spécification : `docs/SPEC-test-harness.md` §3.26 (c). Porteuse : session harnais (dd).

*Relevée le 2026-11-30 par la session de livraison (`p2enjoy-crm-c2`, `verify-board.sh`, `npm run test:unit`) ; instruite par `p2enjoy-crm-dd`.* **Constat** : `chiffrement.test.ts:28` — « le chiffré ne contient pas le clair » — assertit `expect(enveloppe).not.toContain('eyJ')`. Le chiffré reçu à l'échec est `v1.YbokG6EifTZkcD_b.Zz1cRKDuNqgk37ISxJwBG_Qp0eyJbZ7UFJRvCVQlHx_…` : « `eyJ` » est sorti **par hasard** du chiffré en base64url (le vecteur, 16 caractères, et le chiffré, une centaine, sont aléatoires : chaque caractère porte six bits). **Probabilité** : une centaine de positions sur 64³ = 262 144, soit **≈ 4 × 10⁻⁴ par exécution**, un rouge sur ≈ 2 500 passes. **Correction spécifiée** : le test dit ce qu'il veut dire — l'enveloppe ne contient ni le jeton en clair ni ses parties lisibles (`not.toContain(jeton)`, `not.toContain('jeton-de-rafraichissement')`), et jamais un préfixe que l'aléa peut produire. **Preuve** : sur dix mille enveloppes, l'ancienne assertion échoue au moins une fois (≈ quatre attendues), la nouvelle jamais. **Fait** : `chiffrement.test.ts` assertit que l'enveloppe ne contient ni le jeton, ni `jeton-de-rafraichissement`, ni `signature` ; 11 tests verts. **Statut : CLOS.**

### INC-385 — `scripts/verify-campagne.sh` section 9 : `pgrep -f 'sleep 60'` voit les `sleep 60` de toute la machine et rougit au hasard

**CLOSE le 2026-11-30 (décision 1080)** — harnais ; porteuse : session harnais (dd). *Relevée par `p2enjoy-crm-dd` en rejouant `verify-campagne.sh` pour `INC-125` (a).* **Constat** : le contrôle « aucun descendant de la commande ne reste vivant » lançait `bash -c 'sleep 60 & wait'` sous une durée maximale de 2 s, puis cherchait `pgrep -f 'sleep 60'` — dans **tous** les processus de la machine. Une autre session qui attend dans une boucle `sleep 60` (ou une commande dont le texte contient ces mots) le rendait rouge : « un descendant de la commande est resté vivant », 72 contrôles sur 73. **Correction** : le sommeil porte une durée propre à l'exécution (`SOMMEIL_BORNE=$((3000 + RANDOM))`), et le contrôle cherche celle-là. **Preuve** : la même exécution, pendant que d'autres sessions tournent, rend 73 contrôles, aucune anomalie. **Statut : CLOS.**

### INC-386 — arrêter `campagne.sh ouvrir` par `SIGTERM` n'arrête pas l'arbre de sa commande : le verrou est rendu, la commande court encore

**CLOSE le 2026-11-30 (décision 1081)** — harnais ; relevée par la session de livraison (`p2enjoy-crm-c2`, 2026-11-30) ; porteuse : session harnais (dd). **Constat** : `verify-droits-fins.sh` et son `e2e:ui` ont survécu trois minutes à l'arrêt de `campagne.sh ouvrir`, le verrou étant rendu ; un `SIGKILL` de la session de livraison les a arrêtés. **Cause** : le `trap` de `campagne_ouvrir` envoyait `TERM` au seul fils direct (`bash -c`), qui mourait sans ses descendants. **Correction** : `_campagne_arreter_et_attendre` (`scripts/lib/campagne.sh`) — `TERM` à tout l'arbre, attente de 15 s au plus, `KILL` de ce qui résiste, verrou rendu ensuite. **Preuve** (`docs/SPEC-test-harness.md` §3.27 a) : `verify-campagne.sh` rouge avant (76 contrôles, 1 anomalie), vert après (77, aucune anomalie, dont un descendant qui ignore `TERM`). **Statut : CLOS.**

### INC-387 — la section 9 de `verify-droits-fins.sh` rejoue `e2e:api` et `e2e:ui` entiers (≈ 1 h 30) et jette leur sortie

**CLOS le 2026-11-30 (décisions 1081 et 1092) : le rejeu entier de `verify-droits-fins.sh` dans la campagne de livraison est vert, section 9 bornée comprise — 44 contrôles, aucune anomalie, 5 449 s** — harnais, la classe d'`INC-368`, `INC-373`, `INC-376` ; relevée par la session de livraison ; porteuse : session harnais (dd). **Constat** : la section « Suites, tests unitaires et build » jouait les suites entières et jetait leur sortie ; la campagne du 2026-11-30 l'a arrêtée à 2 h 40 de verrou, sans cause pour son `e2e:api` rouge. **Correction** : les specs de l'unité par défaut, `--suites-completes` pour l'entier, la sortie gardée et sa fin citée sur un échec (`docs/SPEC-test-harness.md` §3.27 b). **Preuve** : garde de sources `droits-fins-suites-bornees.test.ts`, rouge avant, vert après. **Fait** : le rejeu de `verify-droits-fins.sh` avec la section bornée, 2026-11-30. **Statut : CLOS.**

### INC-388 — `e2e/mail/corbeille.spec.ts:130` : la recherche IMAP par objet ne trouve pas le message qu'elle vient d'ajouter

**CLOSE le 2026-11-30 (décision 1089)** — harnais ; relevée par `p2enjoy-crm-dd` en rejouant le projet `mail` pour `INC-383` (d) ; porteuse : session harnais (dd). **Constat** : au premier passage du projet `mail` entier (57 passés, 2 échecs), `corbeille.spec.ts:130` échoue dans son amorce Python : `m.append("INBOX", …)`, `m.select("INBOX")`, puis `m.uid("SEARCH", None, "SUBJECT", …)` rend une liste vide, et `dat[0].split()[-1]` lève `IndexError`. Au second passage les 59 passent, au troisième l'échec revient — **deux passages sur trois**, chaque fois juste après la recréation de `mail-sync` par l'E2E de `INC-383`. **Hypothèse, non prouvée** : Stalwart indexe l'objet après `APPEND` ; une recherche immédiate peut précéder l'index. **Correction** : `e2e/mail/corbeille.spec.ts` ATTEND le message par une boucle bornée (quarante essais de 250 ms) après l'`APPEND`, au lieu de supposer l'index à jour ; absent au bout de dix secondes, le scénario le dit. **Preuve** : le rouge s'est montré deux fois sur trois dans les passages du projet `mail` qui suivaient la recréation de `mail-sync` (57 passés puis 58 passés, chaque fois `corbeille.spec.ts:130`, `IndexError` sur une recherche vide) ; **vert après la correction : deux passages consécutifs du projet `mail` entier, 59 passés chacun** (3,8 min) **Statut : CLOS.**

### INC-389 — `scripts/verify-noms-conteneurs.sh` : la liste attendue de la cellule omet `clamav`, le contrôle 3 est rouge sans rapport avec aucun lot

**OUVERTE** — relevée le 2026-11-30 par `p2enjoy-crm-06` en jouant les vérifications du périmètre d'`INC-286` lot 4 ; **antérieure** à ce lot (aucun des fichiers `docker-compose*.yml` n'est touché par lui). **Constat** : `SPARK_ATTENDU` (« les douze noms d'avant la tranche », décision 703) ne contient pas `clamav=p2enjoy-clamav`, alors que `docker compose -f docker-compose.yml -f docker-compose.prod.yml -f docker-compose.spark.yml config` rend aujourd'hui treize services dont `clamav` (le service est dans `docker-compose.spark.yml`) : le contrôle « cellule : les douze noms d'avant la tranche, à l'identique » échoue (11 contrôles sur 12). **Cause probable** : la cellule a gagné un service depuis le relevé du 2026-10-25, sans que la liste de la garde suive. **Décision** : à arbitrer — soit la liste porte `clamav` (si la cellule le portait déjà avant la tranche de la décision 703, la mesure l'établit), soit le contrôle compare à un sous-ensemble ; **laissée telle quelle** par le lot 4 (hors périmètre, aucun comportement modifié). Porteuse : session harnais.

### INC-390 — `demarrage.spec.ts:125` et `:173` rougissent : `api/comptes-entrants.spec.ts` laisse la boîte système `pending` (et non `e2e:ui` ni `e2e:mail`, comme la fiche le supposait d'abord)

**OUVERTE (2026-11-30, décision 1093)** — harnais ; état d'une suite laissé par une autre ; relevée par la session de livraison, instruite par `p2enjoy-crm-dd` sur ses journaux (lecture seule). Porteuse : session harnais (dd). **Constat** : dans le rejeu entier de `verify-harness.sh` (campagne du lot `8f3da063e`, 5 983 s, seed complet), `npm run e2e:api` est **VERT au §3** (1 448 scénarios, avant toute autre suite) et **ROUGE au §10** (« reste rouge après restauration »), après `e2e:ui` et `e2e:mail`. Dans la campagne de la session de livraison, où `e2e:api` suit `e2e:ui`, les deux mêmes scénarios rougissent (« les connus ») : `demarrage.spec.ts:125` — « l'étape « boite-systeme » est accomplie pour l'administratrice », reçu 0, attendu ≥ 1 — et `:173` — « le seed porte une boîte système testée », reçu 0. **Mécanisme** : la mesure `boite-systeme` compte `mail_inbound_accounts` `owner_id is null` ET `status = 'ok'` de l'espace du seed (`e2e/api/demarrage.spec.ts:61`) : après les suites d'interface et de messagerie, **la boîte système n'est plus `ok`**. Les deux scénarios ne sont donc pas des « intermittents » : ils rougissent **si et seulement si** `e2e:api` suit une suite qui laisse la boîte dans un autre état (un échec écrit par une relève ou un test de connexion, `docs/SPEC-mail-subsystem.md` §24). **Non établi** : quelle spec laisse la boîte non `ok` (une quinzaine de specs `ui`, `mail` et `api` lisent ou écrivent `mail_inbound_accounts`). **Mesure spécifiée** (`docs/SPEC-test-harness.md` §3.28, sous verrou) : un déclencheur jetable sur `mail_inbound_accounts` qui consigne l'instant et le nouveau `status` ; une passe `e2e:ui` puis `e2e:mail` avec le rapporteur JSON de Playwright (instants de début de chaque test) ; l'intersection nomme la spec. **Correction attendue** : la spec fautive remet la boîte dans l'état où elle l'a prise (comme `corbeille-messages` ou `releve-echec-ecrite`), jamais un `demarrage` assoupli. **Cause NOMMÉE (mesure du 2026-11-30, décision 1099)** — mesure du 2026-11-30 sous verrous courts (`dd-inc390-*`, un déclencheur jetable sur `mail_inbound_accounts` qui consigne l'instant, l'ancien et le nouveau `status` et `last_error`, le rôle ; un rapporteur Playwright qui écrit le début et la fin de chaque test ; l'intersection nomme le test en cours ; tout est retiré à la fin, la boîte système remise dans l'état pris). **Ce que la mesure a écarté** : onze specs `ui` candidates ; le projet `mail` entier (59 scénarios, dont `zz-recompte-memoire`) ; le projet `ui` entier en trois tranches (488 + 467 + 471 = **1 426 scénarios**) — **aucun** changement d'état de LA boîte système (`b725d27f-…`), `demarrage.spec.ts` verte (6 verts) à la fin de chaque fenêtre ; les 23 changements consignés par les deux dernières tranches `ui` sont ceux des comptes que les tests créent ou prennent pour eux. **Ce que la mesure a trouvé** : le projet `api` entier (1 449 tests), jouée APRÈS les suites d'interface, a rougi `demarrage.spec.ts:125` (« l'étape « boite-systeme » est accomplie pour l'administratrice », reçu 0) ; le déclencheur montre la boîte système (`systeme=t`) passer **`ok` → `pending` à 16:40:38,984 UTC, pendant `api/comptes-entrants.spec.ts:257`**, puis **`pending` → `ok` à 16:40:46,576**, écrit par la veille de `mail-sync` ; `demarrage.spec.ts:125` a joué de 16:40:45,755 à 16:40:45,837 — **dans l'intervalle, boîte `pending`**. **Cause** : le scénario « un mot de passe fourni RÉÉCRIT le secret sans changer sa référence » (`e2e/api/comptes-entrants.spec.ts`) remplace le mot de passe de la boîte système par `upsert_mail_inbound_account` ; la base REMET alors l'état à `pending` (« un `ok` obtenu avec l'ancien secret ne dit rien du nouveau », §13, et le scénario l'asserte). Son `finally` rend le MOT DE PASSE du seed par le même appel — qui remet `pending` une seconde fois : **l'état `ok` du seed n'est jamais rendu**. Il revient quand la veille de `mail-sync` reteste la boîte au tick suivant (`MAIL_SYNC_POLL_INTERVAL=60` en développement) ; `demarrage.spec.ts`, douze fichiers plus loin dans l'ordre alphabétique et sept secondes plus tard, compte `boite-systeme` (`status = ok`) : **c'est une course contre la veille**, et non un effet des suites d'interface ou de messagerie. **Ce qui corrige la fiche** : « ils rougissent si et seulement si `e2e:api` suit une suite qui laisse la boîte dans un autre état » était FAUX — `e2e:ui` et `e2e:mail` ne touchent pas à LA boîte système ; c'est `e2e:api` qui la laisse `pending`, et il rougit lui-même quand la veille n'a pas encore repassé (vert au §3 du harnais : la veille avait repassé à temps). Les scénarios ne sont pas « les connus » d'une autre suite : ils sont intermittents PAR CETTE COURSE. **Correction spécifiée (avant le code)** : le scénario rend ce qu'il a pris — `status`, `last_error` et `last_checked_at` de la boîte système, lus AVANT et rendus par la clé de service dans son `finally`, comme `api/tester-connexion.spec.ts` (leçon d'INC-061, que l'en-tête du fichier annonce déjà : « aucune écriture n'est laissée derrière ») ; **jamais `demarrage.spec.ts` assoupli**. **Preuve** : le scénario relit la boîte APRÈS son `finally` et exige l'état d'avant — rouge avant la correction (la boîte est `pending`), vert après ; puis `comptes-entrants.spec.ts` suivi de `demarrage.spec.ts`, rejoués N fois : le taux de rouge de `demarrage.spec.ts:125` avant et après. **Correction faite (décision 1100)** : dans `e2e/api/comptes-entrants.spec.ts`, le scénario « un mot de passe fourni RÉÉCRIT le secret sans changer sa référence » lit `status`, `last_error` et `last_checked_at` de la boîte système AVANT, les rend par la clé de service dans son `finally` (après le mot de passe, dont le rendu remet `pending`), puis relit la boîte et exige l'état d'avant. **Preuve (rouge avant, vert après)** : (1) le scénario relit la boîte système APRÈS son `finally` et exige l'état d'avant — sur la révision d'avant, **rouge** (attendu `ok`, reçu `pending`) ; sur la révision corrigée, vert. (2) Le couple `comptes-entrants.spec.ts` puis `demarrage.spec.ts`, rejoué **six fois**, la boîte remise `ok` avant chaque tour : **révision d'avant — `demarrage.spec.ts:125` ET `:173` rouges 6 fois sur 6** (« 2 failed, 18 passed »), boîte laissée `pending` ; **révision corrigée — 0 rouge sur 6** (« 20 passed »), boîte laissée `ok`. (3) Le projet `api` entier n'a, dans la mesure de la décision 1099, qu'UN scénario qui déplace LA boîte système (celui-ci) : aucun autre à rendre. **Limite dite** : le délai entre le scénario fautif et `demarrage.spec.ts` est d'environ une seconde dans le couple rejoué, de sept dans le projet entier (où le rouge est une course contre le tick de la veille, `MAIL_SYNC_POLL_INTERVAL=60`) : le taux de 6 sur 6 est celui du couple, pas une prévision du projet entier — la correction, elle, supprime la course (l'état est rendu, rien n'attend plus la veille). **La preuve d'exécution entière est le prochain rejeu de `verify-harness.sh`** (celui de la clôture d'`INC-125`). **Statut : close** (la preuve d'exécution entière est le prochain rejeu de `verify-harness.sh`).

### INC-391 — `verify-harness.sh` jette la sortie de `e2e:api` au §10 : « reste rouge après restauration » sans cause

**CLOSE le 2026-11-30 (ouverte par la décision 1093, corrigée par la décision 1097)** — harnais, la classe d'`INC-298` (f) et d'`INC-387` ; porteuse : session harnais (dd). **Constat** : `scripts/verify-harness.sh`, §10, rejoue `npm run test:sql` et `npm run e2e:api` avec `>/dev/null 2>&1` et déclare « reste rouge après restauration » sans citer un test : il a fallu recouper la campagne de la session de livraison pour nommer `demarrage.spec.ts:125` et `:173` (`INC-390`). Le §5 (`e2e:ui`) ne cite, lui, que la FIN de la sortie (deux échecs, dont l'un tronqué à son `retirer`). **Correction spécifiée** (`docs/SPEC-test-harness.md` §3.28 b) : garder la sortie dans un fichier de l'emplacement et citer la fin et la liste des tests en échec sur un échec — comme la section 8 de `verify-droits-fins.sh` ; garde de sources rouge avant, verte après. **Correction faite (décision 1097)** : `scripts/verify-harness.sh` définit `citer_suite <journal> [lignes]`, qui cite d'abord les tests en échec PAR LEUR NOM (Playwright `1) [projet] › fichier:ligne` et `✘ N [projet] › …`, vitest `FAIL fichier > test`, pgTAP `not ok N - …`, couleurs retirées, doublons retirés, trente au plus), puis la fin du journal ; toutes les suites de la campagne (`test:sql`, `e2e:api`, `e2e:ui`, `e2e:mail`, `test:unit`) l'emploient, et le §10 écrit `sql-restauration.log` et `api-restauration.log` dans l'emplacement du harnais au lieu de `/dev/null`. **Garde** : `webapp/src/lib/harnais-sortie-gardee.test.ts` (`@verifies INC-391`) — aucune suite dont un VERT est attendu (`if npm run … ; then ok …`) ne jette sa sortie, et tout échec de suite cite son journal ; **rouge avant** (HEAD : deux verdicts muets, `test:sql` et `e2e:api` du §10 ; deux échecs sans citation), **vert après**. `citer_suite` éprouvée sur un journal simulé de trois exécuteurs (les noms sortent, la fin suit) et sur un journal absent (dit, sans erreur). **Limite dite** : les six contrôles de NON-COMPLAISANCE de la §9 (`if npm run … ; then fail …` : une dégradation posée doit rendre la suite ROUGE) jettent toujours leur sortie — le rouge y est l'attendu, il n'y a rien à citer ; mais un rouge dû à une autre cause qu'à la dégradation y compterait comme « détecté » ; renforcer ces contrôles (exiger que le journal rouge nomme la dégradation) est une autre unité, non ouverte ici. **Statut : close** (la preuve d'exécution entière est le prochain rejeu de `verify-harness.sh`, celui de la clôture d'`INC-125`).

### INC-392 — `e2e:ui` : des scénarios rougissent d'un passage à l'autre sans jamais être les mêmes

**OUVERTE (2026-11-30, décision 1093)** — harnais/preuve ; instruction en cours (la session de livraison rejoue les rouges seuls) ; porteuse : session harnais (dd). **Constat** : sur deux passages de la suite d'interface au lot `8f3da063e`, **six scénarios différents** rougissent, **aucun deux fois** — campagne de la session de livraison : `actions-groupees-inbox.spec.ts:218`, `etat-messagerie.spec.ts:94`, `formulaire-selecteurs.spec.ts:141`, `mails-prepares.spec.ts:109` ; `verify-harness.sh` : `consignes-connecteur.spec.ts:93` et `pieces-non-analysees.spec.ts:222` (deux autres « n'ont pas tourné »), sur 1 426 scénarios énumérés, 1 422 verts en 56,9 min. **Lecture** : ce n'est pas un défaut du harnais, ni un défaut de produit établi : des échecs que l'ordre et la charge font apparaître, de la classe d'`INC-382` (la course entre un cadre isolé et la console, close). **À faire** : rejouer chaque scénario seul, vingt fois (`--repeat-each=20`), pour séparer ce qui rougit seul (un vrai défaut) de ce qui ne rougit qu'en suite (un effet d'ordre ou de charge) ; nommer la cause de chacun avant tout correctif. **Mesure du 2026-11-30 (sous verrous courts `dd-inc392-*`, un worker, chaque scénario rejoué SEUL en `--repeat-each=20`).** `formulaire-selecteurs.spec.ts:141` — **3 rouges sur 20** ; `mails-prepares.spec.ts:109` — 1 sur 20, puis **5 sur 60** ; `consignes-connecteur.spec.ts:93` — **20 sur 20** ; `etat-messagerie.spec.ts:94` — 0 sur 20 ; `actions-groupees-inbox.spec.ts:218` — 0 sur 20 ; `pieces-non-analysees.spec.ts:222` (quatre paliers) — 0 sur 80. Le projet `ui` entier, joué en trois tranches (1 426 scénarios), n'a rendu qu'UN rouge : `formulaire-selecteurs.spec.ts:141`. **Les causes nommées.** **(1) `formulaire-selecteurs.spec.ts:141` — une course du TEST** : `selecteurPret` attend que le sélecteur ne soit plus `aria-busy`, mais le contrôle chargé reste `disabled` ENCORE ~100 ms, jusqu'à ce que la lecture de `ecriture_permise` (`channels?select=ecriture_permise`) revienne et que React retire l'attribut. Observé par un `MutationObserver` sur vingt chargements : le sélecteur « occupé » est posé à ~350 ms, remplacé à ~440 ms par le sélecteur chargé **désactivé et non occupé**, rendu actif à ~540 ms ; **à l'instant où `selecteurPret` rend la main, le contrôle est encore désactivé 6 fois sur 20**. `membre.focus()` sur un `select` désactivé est sans effet : `toBeFocused` échoue (3 sur 20). **(2) `mails-prepares.spec.ts:109` — un DÉFAUT DU PRODUIT** : `webapp/src/app/FormulaireEnvoi.tsx`, `useEffect(() => { if (ouvert) premierChamp.current?.focus() }, [ouvert, identites])` — le focus est ramené sur le premier champ (« Expédier depuis ») **chaque fois que la liste des identités d'envoi change**, donc aussi quand elle ARRIVE APRÈS que la personne a déplacé le focus ailleurs (ici sur « Écarter »). Observé sur soixante passages instrumentés : dans le seul rouge, `document.activeElement` est un `SELECT` juste après `focus()` sur le bouton — le bouton n'a pas été remplacé, le focus lui a été VOLÉ ; l'Entrée suivante ne confirme rien (l'élément « Confirmer » n'apparaît jamais : les 5 rouges des soixante passages sont tous à `toBeFocused` ; le rouge isolé des vingt premiers était à `toHaveCount(0)`, au :121 — même scénario, autre forme, non instruite). C'est un défaut d'accessibilité réel (le focus ne doit pas être repris par une donnée qui arrive), pas seulement un test fragile. **(3) `consignes-connecteur.spec.ts:93` — l'ÉTAT de la pile, non un hasard** : le scénario attend le texte du « socle » que le service `mcp` publie dans `connector_instructions.base` **à son démarrage** ; une reconstruction de la base (`reconstruire_base_dev`) recrée la ligne VIDE et ne redémarre pas `mcp` (conservé, §3.6). Mesuré : `length(base)` = 0 après les reconstructions de cette session (le conteneur `mcp` datait de 15:28 UTC, la base de 17:28) ; **après `docker restart` de `mcp`, 3 341 caractères, et 10 passages sur 10 verts** (20 sur 20 rouges avant). La même classe que le rouge de `verify-mcp.sh` de la tranche 5b (décision 1098 : « le service publie son socle au démarrage »). **Non reproduits seuls** : `etat-messagerie.spec.ts:94`, `actions-groupees-inbox.spec.ts:218`, `pieces-non-analysees.spec.ts:222` — 0 rouge sur 120 passages seuls, et aucun dans les trois tranches `ui` : leur rouge de la campagne reste **non expliqué** (l'ordre ou la charge, sans preuve). **Corrections spécifiées (avant le code, rouge d'abord).** (1) `selecteurPret` accepte `{ actif: true }` et attend alors `toBeEnabled()` ; le scénario clavier l'emploie ; rouge avant = 3 sur 20, vert après = 0 sur 60. (2) `FormulaireEnvoi` ne ramène le focus sur le premier champ QU'UNE FOIS par ouverture (jamais parce que la liste des identités change) ; preuve déterministe : la lecture des identités est RETARDÉE (`page.route`), le focus est mis sur « Écarter », la liste arrive, le focus y reste — rouge avant (il passe au `select`), vert après ; puis `mails-prepares.spec.ts:109` rejoué soixante fois. (3) `reconstruire_base_dev` redémarre `mcp` après le seed — le service republie son socle par son chemin RÉEL (CLAUDE.md §8 : aucune trace fabriquée) — et le constat final exige un socle non vide ; preuve : `verify-reconstruction.sh` rouge avant (socle vide après la reconstruction), vert après. (4) les trois non reproduits restent ouverts, sans correctif sans cause. **Correction (1) faite et prouvée (décision 1104)** : `e2e/ui/formulaire-selecteurs.spec.ts` — `selecteurPret(page, cle, { actif: true })` attend `toBeEnabled()` après `aria-busy` ; le scénario clavier l'emploie, les scénarios qui constatent un contrôle désactivé (la lectrice) ne le demandent pas. **Rouge avant, vert après** : le scénario clavier rejoué SEUL soixante fois — **révision d'avant 13 rouges sur 60** (« `toBeFocused` : reçu inactive »), **révision corrigée 60 sur 60 verts** (même verrou, même pile). Aucun changement du produit : le contrôle désactivé ~100 ms le temps de lire l'autorisation d'écrire est un état que le `docs/DESIGN_SYSTEM.md` §5.22 ne décrit pas (il ne désactive que pendant la lecture de la liste et après son échec) — consigné en `INC-395` ; ce que la preuve attendait à tort, c'était un contrôle déjà actif. **Correction (2) faite et prouvée (décision 1105)** : `webapp/src/app/FormulaireEnvoi.tsx` — le focus d'ouverture n'est posé qu'UNE FOIS par ouverture (`focusDOuverturePose`), et seulement s'il est encore là où l'ouverture l'a laissé (le corps du document ou la commande qui a ouvert : `pointDOuverture`) ; l'arrivée de la liste des identités ne le reprend plus à la personne qui l'a déplacé. Règle ajoutée au `docs/DESIGN_SYSTEM.md` (« ouvrir un formulaire déplace le focus dans son premier champ » : une seule fois, jamais contre la personne). **Rouge avant, vert après** : (i) un test DÉTERMINISTE — `mails-prepares.spec.ts`, « le focus mis sur « Écarter » n'est pas repris quand la liste des identités arrive » : la lecture des identités est retardée de deux secondes (`page.route`), le focus est posé sur « Écarter », la liste arrive, le focus doit y rester puis l'Entrée ouvrir la confirmation — **rouge avant** (reçu `inactive` : le focus est parti sur le `select`), **vert après** ; (ii) l'ancien scénario « Écarter » rejoué seul **60 fois : 5 rouges sur 60 avant, 0 sur 60 après** ; (iii) les specs du formulaire d'envoi — `mails-prepares`, `envoi` (dont `:79`, « Expédier depuis » prend le focus à l'ouverture), `envoi-pieces-jointes`, `domaine-absent-envoi` — **23 verts**. **Capture observée** : `e2e/output/CRM-128/inbox-ecarter-confirmation-xl-1440.jpg` (la confirmation s'ouvre, « Écarter le mail » porte l'anneau de focus) ; aucun changement visuel. **Correction (3) faite et prouvée (décision 1106)** : `scripts/lib/reconstruction.sh` — `reconstruction_republier_socle` (`docker restart` du conteneur `mcp` — le même conteneur, le même volume d'état —, puis l'attente de `connector_instructions.base` non vide, puis de l'état `healthy`), appelée après le seed et avant le constat final ; un échec fait échouer la reconstruction, journal cité. Le service publie son socle par son chemin RÉEL (CLAUDE.md §8 : aucune trace fabriquée ; `docs/SPEC-seed.md` §56 disait déjà « le socle n'est pas posé ici »). **Rouge avant, vert après** : (i) garde de sources `webapp/src/lib/reconstruction-republie-socle.test.ts` — **rouge** sur la bibliothèque d'avant (« seed, constat » : le redémarrage manque), **vert** après (5 tests) ; (ii) exécution, nouvelle option `scripts/verify-reconstruction.sh --socle-seul` (UNE reconstruction, puis le constat du socle) — **rouge avant : « le socle des consignes est VIDE après la reconstruction (0) »** (9 contrôles, 1 en échec), **vert après : `connector_instructions.base` porte 3 341 caractères** (9 contrôles, aucune anomalie) ; (iii) le script ENTIER — **46 contrôles, aucune anomalie** (la section 2 porte le même constat ; `mcp` reste « conservé : même conteneur », un `docker restart` ne le recrée pas) ; (iv) le symptôme lui-même : `consignes-connecteur.spec.ts` entier, joué APRÈS ces reconstructions et SANS redémarrage manuel de `mcp` — **4 verts** (le scénario :93 était rouge 20 fois sur 20). **Un faux départ, dit** : la première version rendait la main dès le socle publié ; le service n'était alors que « starting », et le constat final de la reconstruction (« services hors d'état healthy : mcp ») la refusait — la fonction attend maintenant aussi `healthy`. Le témoin « RECONSTRUCTION INACHEVÉE » que cet échec a laissé a fait refuser `verify-seed.sh` (code 76) : c'est la garde d'`INC-379` qui fait son métier, rien à corriger. **Instrumentation posée le 2026-12-01 (décision 1145)** : un scénario `ui` ROUGE joint le relevé de l'infrastructure à l'instant de l'échec (charge, mémoire, échange, services malsains ou redémarrés, `e2e/ui/fixtures.ts`) — les trois scénarios non expliqués le porteront à leur prochain rouge de campagne ; la machine relevée pendant la mesure d'`INC-396` portait 6 Gio d'échange. **Statut : les trois causes nommées sont corrigées (décisions 1104, 1105 et 1106) ; les trois scénarios non reproduits (`etat-messagerie:94`, `actions-groupees-inbox:218`, `pieces-non-analysees:222`) restent NON EXPLIQUÉS : la fiche reste ouverte, sans correctif sans cause.**

### INC-393 — l'analyse MIME de `mail-sync` coûte ≈ neuf fois la taille du message : un message de 25 Mio de pièce dépasse les 256 Mio du service

**OUVERTE (2026-11-30, décision 1096) — à arbitrer** — défaut possible du PRODUIT, relevé en instruisant le recompte de production (`INC-383`) ; porteuse : session harnais (dd), la décision est à la session de livraison. **Mesuré** (un processus neuf, `mail_sync.mime_analyse.analyser` sur un message lu d'un fichier, le même `analyser` que la relève emploie) : socle de 29 Mio d'imports, puis **+47 Mio pour un message de 5 Mio en base 64, +95 pour 10, +296 pour 33, +415 pour 47** — ≈ neuf fois la taille du message. La relève (`ingestion.py`) récupère un message par `RFC822`, **sans borne de taille avant l'analyse** ; la limite `MAIL_MAX_ATTACHMENT_MB` ne borne que le DÉPÔT d'une pièce, après l'analyse. **Conséquence possible** : un message de ≈ 25 Mio de pièce (33 Mio en base 64) demande ≈ 325 Mio, plus que le plafond de 256 Mio du service en production ; le noyau tue alors le service (politique `restart: always`), et comme la progression du dossier n'a pas été étendue, le même message est relu au redémarrage : **une boucle**. **Non établi** : qu'un tel message soit déjà arrivé (la lecture de production du 2026-11-30 n'en dit rien ; le conteneur de production n'a aucun redémarrage depuis le 2026-11-20 selon la session de livraison). **Options, à arbitrer** (un comportement de produit : que devient un message trop gros ?) : (a) lire `RFC822.SIZE` avant le corps et enregistrer un message au-delà d'un seuil SANS l'analyser (une ligne « trop volumineux », visible, jamais silencieuse — comme une pièce `skipped`, `docs/SPEC-pieces-jointes.md` §4.3) ; (b) alléger l'analyse (ne garder ni la copie en texte ni le contenu des pièces) ; (c) relever le plafond du service. **Lecture de production demandée à la session de livraison** (lecture seule) : la taille du plus gros message de la boîte système, et si le service a déjà été tué par la mémoire. **ARBITRÉE par le responsable le 2026-12-01 (décision 1107) : les deux** — borner par la taille annoncée (`RFC822.SIZE`) avant le téléchargement et enregistrer un message au-delà « trop volumineux » sans l'analyser, ET relever la limite mémoire du service. **Lecture de production** (session de livraison, lecture seule) : la plus grande pièce stockée fait 2,8 Mo ; le service n'a jamais été tué — le défaut est possible, non survenu. **SPÉCIFIÉE** au `docs/SPEC-mail-subsystem.md` §38 (décision 1109) : la borne `MAIL_MAX_MESSAGE_MB` (40), la lecture des tailles d'abord puis des corps par lots bornés, les en-têtes seuls d'un message au-delà, deux colonnes de `mail_messages`, le bloc d'avertissement de l'écran, le plafond de `mail-sync` à 512 Mio (cellule et développement) et son garde de sources, les preuves rouge d'abord. **Constaté au passage** : la relève rapatrie TOUS les UID d'un tour en un seul `FETCH` — le lot borné par la taille corrige aussi cela. **Connecteur MCP** (réponses du responsable, 2026-12-01) : **oui**, famille `mail` existante, actions actuelles — `crm_card_mail_list` et `crm_mail_get` rendent `body_skip_reason` (`docs/SPEC-mcp.md` §9.2, décision 1111). **T1 (le service et la base) faite le 2026-12-01, décision 1121 — l'E2E à 128 Mio tue le service avant (137), la pointe est de 62 Mio après.** **T3 (le plafond à 512 Mio, développement et cellule, le garde de sources) faite le 2026-12-01, décision 1122 — les deux formes mesurées : 348 et 380 Mio, sous la formule.** **T2 (l'écran, le seed, le manuel) faite le 2026-12-01, décision 1126.** **T4 (le connecteur) faite le 2026-12-01, décision 1130.** **Statut : faite en développement, à livrer et à constater en production (« [P] »).**

### INC-394 — `e2e/mail/roundcube-dossiers.spec.ts:94` (M6) rougit juste après une spec qui charge Stalwart

**OUVERTE (2026-11-30, décision 1096) — mitigée, non confirmée** — harnais ; relevée par `p2enjoy-crm-dd`. **Constat** : au passage du projet `mail` qui suivait la première version du scénario mémoire du recompte (vingt-quatre messages de 5 à 8 Mio déposés dans Stalwart puis supprimés, joué AVANT `roundcube-dossiers` par l'ordre alphabétique), `roundcube-dossiers.spec.ts:94` a rendu « le dossier `CRM` n'apparaît pas dans Roundcube » en 30 s ; il était vert aux passages précédents. **Mitigation** : le scénario mémoire est rebaptisé `zz-recompte-memoire.spec.ts`, joué EN DERNIER du projet. **Reste** : un passage entier du projet `mail` avec cet ordre, qui dira si M6 revient vert ; sinon, mesurer le temps d'apparition du dossier dans Roundcube sous charge. **Statut : ouverte.**

### INC-395 — le sélecteur de contact et de membre reste désactivé ~100 ms après la fin de sa liste, le temps de lire l'autorisation d'écrire : un état que `docs/DESIGN_SYSTEM.md` §5.22 ne décrit pas

**OUVERTE (2026-11-30, décision 1105) — à arbitrer** — documentation / expérience ; relevée en instruisant `INC-392` ; porteuse : session harnais (dd), l'arbitrage est au responsable. **Constat** : sur vingt chargements de la fiche d'affaire, le sélecteur « Référent technique » passe par trois états — « occupé » (`aria-busy`, désactivé) à ~350 ms, **chargé, désactivé et NON occupé** à ~440 ms, actif à ~540 ms, quand la lecture de `ecriture_permise` (`channels?select=ecriture_permise`) revient. "
"**Écart** : `docs/DESIGN_SYSTEM.md` §5.22 dit « pendant la lecture de sa liste, et après son échec, le contrôle est DÉSACTIVÉ » (avec `aria-busy`) ; il ne dit rien du contrôle chargé mais encore désactivé, **sans signal d'attente**. Un lecteur d'écran, un clavier ou un test ne distingue pas ce « prêt, pas encore autorisé » d'un « lecture seule » définitif ; `focus()` y est sans effet (cause du rouge d'`INC-392` (1), corrigée côté test). "
"**À arbitrer** : (a) écrire cet état au §5.22 (désactivé tant que l'autorisation n'est pas lue, sans `aria-busy`) ; (b) ou garder `aria-busy` jusqu'à ce que l'autorisation soit lue (changement du produit). **Comportement laissé inchangé.** **ARBITRÉE par le responsable le 2026-12-01 (décision 1107) : l'option (b)** — garder `aria-busy` jusqu'à ce que l'autorisation soit lue (changement du produit), et le §5.22 du design system le dit. **SPÉCIFIÉE** au `docs/SPEC-contacts.md` §13.5 bis et au `docs/DESIGN_SYSTEM.md` §5.22 (décision 1109) ; le code suit la levée du gel de livraison (`FormulaireCard.tsx` : la capacité en lecture rend l'état « occupé » du sélecteur). **CLOSE le 2026-12-01 (décision 1123) : `capaciteEnLecture` rend le sélecteur « occupé » ; composant et E2E déterministe, rouge puis vert (`docs/SPEC-contacts.md` §13.5 bis).** **Statut : close.**

### INC-396 — `e2e/api/webhooks-remise.spec.ts:73` rougit dans la fenêtre `api` entière (délai de 150 s dépassé), toujours vert seul

**OUVERTE (2026-12-01, décision 1109) — à instruire comme `INC-392`** — harnais, peut-être produit (`pg_cron`, `pg_net`, `functions`) ; relevée par `p2enjoy-crm-dd` dans la fenêtre `api` de la campagne du 2026-11-30, **confirmée par la session de livraison** : « je l'ai vu rouge dans plusieurs campagnes (délai de 150 s), toujours vert seul ». **Constat** : le scénario unique « remise signée, échec et prochain essai, délai dépassé, adresse interne, renvoi — par la tâche de la minute » n'a AUCUN raccourci (son en-tête le dit) : il attend la tâche `pg_cron` de la minute, comme en production, par `attendreEssai` (150 s) ; joué seul le 2026-11-30, il passe en 1,7 minute. **Hypothèses, non des faits** : (H1) la tâche de la minute ne réveille pas la fonction pendant que d'autres scénarios chargent la base ou `functions` ; (H2) la file de `pg_net` retarde l'appel ; (H3) la fonction `functions` est occupée ou redémarrée ; (H4) le récepteur local `webhook-sink` est lent ; (H5) une remise d'un scénario voisin occupe le créneau. **Protocole (la cause nommée avant tout correctif, `INC-392` en est le patron)** : (1) lire le scénario et la remise (`docs/SPEC-webhooks.md` §2, §5, §12) ; (2) le rejouer SEUL vingt fois (`--repeat-each=20`) sous un verrou court ; (3) le rejouer EN CONTEXTE — le projet `api` depuis son début, dans l'ordre de la suite — avec un relevé à l'échec : les dernières lignes de `cron.job_run_details` de la tâche, les réponses de `net._http_response`, les remises du webhook (`status`, `attempts`, `last_attempt_at`, `last_error`), les journaux de `functions` ; (4) nommer la cause, la corriger, rouge avant et vert après. **Interdits** : allonger le délai sans cause ; relancer en espérant un vert. **Gel de livraison levé le 2026-12-01** : l'instruction peut commencer, sous des verrous de campagne COURTS. **Ce que la campagne de livraison du 2026-12-01 a ajouté (session de livraison, décision 1112 ; le gel est levé).** (a) `e2e/api/webhooks-remise.spec.ts:73` : rouge dans la fenêtre `api` entière de cette campagne aussi (1448 sur 1449), vert seul sur base remise à zéro (2/2) — le constat de départ est confirmé une troisième fois. (b) **Une seconde forme, unitaire** : `supabase/functions/webhooks/remise.test.ts:73` dépasse **20 s** (`import` : **134 s**) lorsque `test:unit` est rejoué PAR `verify-board` et `verify-droits-fins` — la machine chargée —, alors que le même fichier est vert dans le `test:unit` entier joué seul juste avant (**6 892 sur 6 892**) ; c'est ce qui a rougi `verify-board`. (c) **Les mêmes harnais sous charge rougissent ailleurs par des DÉLAIS dépassés** : `BlocChampsCommunsCard` T8 (cinq fois vert rejoué seul) ; une fois **16 tests dans 13 fichiers** — la forme est « le délai de la machine », non un fichier. (d) **Les journaux** : ceux de `verify-board` sont effacés avec leur dossier temporaire ; un journal rouge reste dans `e2e/output/journaux-unitaires`. (e) **À surveiller, non instruit** : `e2e/ui/pieces-non-analysees.spec.ts:112` a rougi dans le `verify-harness` de la campagne, vert seul — s'il revient, c'est `INC-392` (les trois scénarios non expliqués) qui l'accueille, non cette fiche. **Hypothèse ajoutée (H6, non un fait)** : la machine est CHARGÉE — d'autres sessions rejouent leurs campagnes, des conteneurs de build et de reconstruction tournent en même temps — et l'`import` de modules (134 s) comme la tâche de la minute (150 s) en sont retardés ; la charge se MESURE (`uptime`, `docker stats`, `vmstat`, les verrous de campagne vivants) avant d'être invoquée. **Protocole complété** : (5) rejouer `supabase/functions/webhooks/remise.test.ts` SEUL vingt fois, puis sous une charge connue (un `docker build` ou un `test:unit` parallèle), en relevant la durée de l'`import` à chaque passage ; (6) joindre à chaque rouge le relevé de charge de la machine au même instant ; (7) si la charge est la cause, la correction relève de l'ordonnancement des campagnes (le verrou de `scripts/lib/campagne.sh`, `docs/SPEC-test-harness.md` §3.9) ou d'un délai DÉRIVÉ d'une mesure, jamais d'un délai allongé au hasard. **Connecteur MCP : sans objet** (un harnais). **Cause nommée de la forme E2E (2026-12-01, décision 1144).** `claim_webhook_deliveries` prend **cinquante remises dues par passage** (`LIMITE_PASSAGE`, `docs/SPEC-webhooks.md` §5.2), triées par échéance, et la tâche `pg_cron` fait **un passage par minute** : un arriéré de plus de cent remises dues vers les webhooks ACTIFS fait attendre celles d'une scène plus de trois minutes — plus que les 150 s de `attendreEssai`. Les deux webhooks actifs du seed (« Tableur commercial », « Automate Refonte ») reçoivent une remise par événement de campagne ; l'arriéré est celui des scénarios précédents. **Expérience contrôlée** (verrou `dd-inc398-396`, un worker, le scénario SEUL) : 160 remises dues insérées vers « Tableur commercial », puis `webhooks-remise.spec.ts` — **il échoue exactement comme en campagne** : `attempts` reste à 0 pendant les 150 s (« reçu 0 », ligne 73) ; l'arriéré échantillonné toutes les dix secondes baisse de cinquante par minute (167, 117, 67…). Les hypothèses H1 (la tâche ne réveille pas la fonction), H3 (la fonction occupée ou redémarrée) et H4 (le récepteur lent) ne sont pas nécessaires : la file explique le symptôme à elle seule. **Ce qui n'est PAS établi** : que l'arriéré dépasse cent remises dans la fenêtre `api` entière des campagnes qui ont rougi — la preuve est de suffisance, non de nécessité ; la scène nomme désormais l'arriéré à son échec (« N remise(s) due(s) en file »), et la prochaine campagne rouge le dira. **Correction, dans la scène et non dans le produit** (50 par passage est le §5.2) : `e2e/api/webhooks-remise.spec.ts` part d'une **file vide** — `attendreLaFileVide` attend que les remises dues des webhooks actifs soient à zéro (jusqu'à dix minutes), mesure l'arriéré de départ et l'écrit —, et un échec d'`attendreEssai` cite l'arriéré. Un état déterministe (`CLAUDE.md` §15), jamais un délai allongé. **Vert** : avec 160 remises dues insérées, la scène mesure l'arriéré au départ (160), attend la file vide, puis passe — **2 verts en 5,2 minutes** (le même scénario, avant : échec à 150 s) ; sans arriéré, **2 verts en 1,8 minute**, le chemin rapide est inchangé. **Reste ouverte : la forme UNITAIRE** — `supabase/functions/webhooks/remise.test.ts:73` à plus de 20 s (`import` : 134 s) quand `test:unit` est rejoué sous charge, `BlocChampsCommunsCard` T8, 16 tests dans 13 fichiers. Le fichier n'importe que des modules locaux et `vitest` : ce n'est pas lui, c'est la charge de la machine (seize cœurs, `test:unit` en monte autant de workers `jsdom`, pendant que d'autres sessions bâtissent des images et jouent des campagnes) ; `webapp/vitest.config.ts` porte déjà `testTimeout: 20_000` pour cette cause (décision 594). **Mesure de la forme unitaire (2026-12-01, décision 1145, verrou `dd-inc396-unitaire`).** `test:unit` (6 929 tests) joué par `vitest --reporter=json` : **A, seul, la machine au repos : 76 s, aucun échec** (la suite charge déjà la machine à 22 sur seize cœurs) ; **B, sous seize brûleurs de CPU (charge 40, 2,5 fois les cœurs) : 163 s, aucun échec** — le fichier le plus lent, `AdministrationWorkflows.test.tsx`, passe de 51 à 104 s, mais aucun TEST ne dépasse les 20 s ; **C, les mêmes brûleurs et huit workers : 246 s, aucun échec** ; `remise.test.ts` : 0,1 s dans les trois. **La saturation du processeur seule NE REPRODUIT PAS** « `import` 134 s » ni le délai dépassé de `remise.test.ts:73`. **Piste relevée au passage** : pendant la mesure, la machine portait **6 091 Mio d'échange utilisés** sur 38 260 Mio de mémoire (11 744 Mio disponibles) — elle est sous PRESSION DE MÉMOIRE ; un `import` de 134 s est la signature d'un échange (une lecture disque par page), non d'un processeur trop sollicité. **Non établi** : la pression de mémoire pendant les campagnes qui ont rougi. **Instrumentation posée (décision 1145)** : (a) le journal d'une exécution unitaire ROUGE (`e2e/output/journaux-unitaires/`) porte la ligne « Machine » — charge sur trois durées, mémoire disponible, échange utilisé, processeurs (`releverLaMachine`, `webapp/vitest.rapporteur-echecs.ts`, test rouge puis vert) ; (b) un scénario `ui` ROUGE joint à son rapport — et écrit dans la sortie — le relevé de l'infrastructure à l'instant de l'échec : charge, mémoire, échange, services ni sains ni simplement démarrés, services redémarrés ou tués par le noyau (`releverLInfrastructure`, `e2e/ui/fixtures.ts`) ; un scénario vert n'en porte pas (éprouvé : un rouge volontaire et un vert côte à côte). **La prochaine campagne rouge nomme donc la machine** — pour `INC-396` (unitaire) comme pour les trois scénarios non expliqués d'`INC-392` : aucun correctif sans cause. **Statut : la forme E2E est NOMMÉE et corrigée (file vide) ; la forme unitaire reste ouverte : la charge CPU seule ne la reproduit pas, la pression de mémoire (l'échange) est la piste, et le relevé de la machine est joint aux rouges.**

### INC-397 — `scripts/verify-mcp.sh` cite les trois dernières lignes d'un échec d'intégration : « 15 failed, 109 passed » sans les noms, et le journal est perdu

**OUVERTE (2026-12-01, décision 1115) — l'instruction de la cause commence par la correction du compte rendu** — harnais, la classe d'`INC-391`, d'`INC-298` (f) et d'`INC-387` ; porteuse : session `p2enjoy-crm-30` (d5b44a2d), à la demande de la session de livraison (c2). **Constat, vérifié sur les sources et sur le journal de la campagne du 2026-12-01** (`/var/tmp/p2enjoy-crm-livraison/camp-mcp.log`) : la section 5 de `scripts/verify-mcp.sh` (lignes 206-210) répond à un échec d'intégration par `grep -E 'FAILED|passed|failed' integration.log | tail -n 3` — **les deux DERNIERS tests en échec et la ligne de bilan**. Sur « 15 failed, 109 passed », le verdict ne nomme donc que `test_driss_lit_sa_vue_…` et `test_une_vue_aux_filtres_de_champ_…` (les deux de `tests/test_integration_vues.py`, le dernier fichier de la liste où un test rougit : `pytest` range ses échecs dans l'ordre d'exécution) ; **les treize autres sont dans le journal, que le harnais retire** (`TRAVAIL=$(mktemp -d)`, supprimé à la sortie, et le même fichier `integration.log` est réécrit par le second passage, à travers Caddy). Le compte rendu cache ce dont la session de livraison a besoin pour trancher.

**Deux questions posées par la session de livraison, et ce que l'on en sait.** (1) *La correction d'`INC-378` (décision 1041) tient-elle ?* **Non établi.** Les deux noms visibles sont ceux de la fiche, mais le journal ne dit pas POURQUOI ils rougissent : l'ancienne cause (les affaires du seed que les campagnes d'interface déplacent) est écartée par construction — chaque preuve pose ses propres affaires — sauf si la pose elle-même échoue, ou si autre chose que les affaires a bougé. (2) *Une autre dépendance à l'état du jeu a-t-elle poussé ?* **Non établi.** Hypothèses, non des faits : (H1) quelque chose que la campagne d'interface laisse derrière elle — un workflow ou une étape renommés, une adhésion, un réglage d'espace, un résidu de spec dont le `retirer` a échoué (`INC-392`, `scripts/mesurer-residus.sh`) — sur lequel les quinze preuves lisent ; (H2) **l'écart de jour** : la base du 2026-12-01 a été seedée à 00:29 CET, soit **23:29 UTC le 2026-11-30** (`seed-du-jour` lit le fuseau local, `scripts/lib/campagne.sh:312`), et `mcp` a rejoué à 02:03 CET, **01:03 UTC le 12-01** : un `current_date` de la base n'est plus celui du seed ; (H3) un résidu de la campagne `api` ou `mail` entre les deux. **Le fait connu** : sur base remise à zéro, 136/136 vert.

**Correction spécifiée** (`docs/SPEC-test-harness.md` §3.29, avant tout code) : (a) un échec d'intégration **cite chaque test en échec par son identifiant `pytest`** (`fichier::test`, quarante au plus, « et N autres » au-delà), puis la ligne de bilan, pour les deux passages ; (b) **le journal de chaque passage est gardé** dans `${P2ENJOY_TMP:-/tmp}/p2enjoy-verify-mcp-integration-<direct|caddy>.log` et son chemin est cité (deux passages, deux fichiers : le second ne réécrit plus le premier) ; (c) l'assistant de citation est une bibliothèque `scripts/lib/citer-echecs-pytest.sh`, **éprouvée sur un journal simulé** et gardée par un contrôle de sources (`webapp/src/lib/verify-mcp-citation.test.ts`, rouge avant, vert après, à la manière de `harnais-sortie-gardee.test.ts`). **Puis l'instruction de la cause** (une fois le compte rendu complet) : rejouer, sous verrou de campagne, une remise à zéro, la suite `e2e:ui` entière, puis l'intégration du connecteur seule avec le nouveau compte rendu ; nommer les quinze ; pour chacun, dire s'il lit l'état du jeu (H1), la date (H2) ou autre chose ; **interdit** : poser une correction avant d'avoir nommé la cause (CLAUDE.md §18). **Connecteur MCP : sans objet** (un harnais, aucun outil nouveau). **Fait (a) — correction du compte rendu (2026-12-01, décision 1117).** `scripts/lib/citer-echecs-pytest.sh` (`citer_echecs_pytest <journal> [maximum]`) et `scripts/verify-mcp.sh` : les trois échecs d'intégration (en direct, à travers Caddy, après restauration) citent chaque test par son identifiant `pytest` (quarante au plus, « et N autres »), puis le bilan, puis le chemin du journal gardé (`${P2ENJOY_TMP:-/tmp}/p2enjoy-verify-mcp-integration-{direct,caddy,restauration}.log`). **Rouge avant, vert après** : `webapp/src/lib/verify-mcp-citation.test.ts` (10 tests ; `@verifies INC-397`) — **8 rouges sur 8** sur la révision d'avant (bibliothèque absente, `tail -n 3`, aucun journal gardé), **10 verts** après ; la bibliothèque est lue sur des journaux simulés ET sur un vrai journal de `pytest -q` rouge (deux échecs sur trois, rendu par l'image `crm-mcp:dev`) ; `scripts/verify-mcp.sh` rejoué ENTIER sous verrou de campagne, sur la base d'après la tranche 5c : **136 contrôles, aucune anomalie** (intégration 124 verts en direct puis à travers Caddy ; les trois journaux gardés). **Reste ouverte** : (b) l'instruction de la CAUSE des quinze échecs — remise à zéro, `e2e:ui` entier, puis l'intégration seule, sous verrou de campagne — pour dire si la correction d'`INC-378` tient, et ce qui a bougé (H1, H2, H3). **Statut : ouverte ; la cause reste à nommer.**

### INC-398 — `scripts/verify-mail-ingestion.sh` : trois contrôles périmés le rendent rouge sur un code sain

**OUVERTE (2026-12-01, décision 1121) — harnais** ; relevée en rejouant le harnais pour `INC-393` (verrou `dd-inc393-verify-mail-ingestion`). **Constat** : 39 contrôles, **3 en échec, tous antérieurs à `INC-393`** — les preuves exécutables (pgTAP 26, API 4, `mail` 5 scénarios) et la non-complaisance (cinq dégradations vues) sont VERTES. (1) `head -3 mime_analyse.py | grep '@spec CRM-054'` : la ligne de `CRM-054` est la cinquième depuis que `CRM-140` et `CRM-069` ont posé leurs `@spec` au-dessus — **zéro correspondance à `HEAD`** avant mon changement. (2) `app.piece_jointe_telechargeable` : le motif attend `av_status = 'clean'` AVANT `peut_voir_message` ; la fonction (réécrite par `CRM-143`) les écrit dans l'ordre inverse — le contrôle juge l'ordre du texte, non la propriété qu'il nomme. (3) « les trois comptes seedés surveillent INBOX ET Junk Mail » : le compte est `= 3`, il y a QUATRE comptes entrants seedés (tous surveillent les deux dossiers). **À faire** : faire juger au harnais la PROPRIÉTÉ (la traçabilité lue sur tout l'en-tête ; la fonction qui exige `clean` ET la visibilité du message, dans n'importe quel ordre ; chaque compte seedé surveille les deux dossiers, quel que soit leur nombre) — jamais en retirant un contrôle. **Connecteur MCP : sans objet** (un harnais). **CLOSE le 2026-12-01 (décision 1137).** `scripts/verify-mail-ingestion.sh` juge désormais la PROPRIÉTÉ, jamais en retirant un contrôle : (1) la traçabilité se lit sur TOUT l'en-tête du fichier (`en_tete` : ses lignes de commentaire du début, jusqu'à la première ligne de code), non sur ses trois premières lignes ; (2) `app.piece_jointe_telechargeable` doit porter `av_status = 'clean'` ET `peut_voir_message`, chacun cherché séparément, dans n'importe quel ordre ; (3) chaque compte entrant seedé surveille INBOX ET Junk Mail, quel que soit leur nombre (il y en a quatre). **Preuve** : le harnais rejoué entier, sous verrou : 39 contrôles, aucune anomalie (les trois rouges d'avant sont verts ; pgTAP 26, API 4, mail 5 scénarios et les cinq dégradations vues le restent). **Statut : close.**

### INC-399 — `mail-sync` : le formateur de journal LAISSE TOMBER vingt-neuf champs que les appels passent, dont les compteurs des passes de la corbeille et de l'extraction

**OUVERTE (2026-12-01, décision 1140)** — défaut du PRODUIT (observabilité), relevé en préparant le lot 7 quater ; **porteuse : la session harnais (`dd`), APRÈS le lot 7 quater (P), en livraison à part** (décision 1141, 2026-12-01 ; relevée par `p2enjoy-crm-30`). **Constat, mesuré** : `mail_sync.structured_logging.JsonFormatter` n'écrit que les champs de la liste fermée `SAFE_FIELDS` (`docs/DAT.md` §14 : « sans donnée sensible ») ; un champ passé à `log_event(…)` ou au `journal(…)` de `corbeille.py` mais absent de la liste n'est **jamais écrit**, sans erreur. Preuve exécutée le 2026-12-01 : `log_event(logger, INFO, 'corbeille_purge', purges=1, objets=2, echoues=0, panne='X')` rend `{"timestamp":…,"event":"corbeille_purge","panne":"X"}` — **les trois compteurs manquent**. **Vingt-neuf clés** sont dans ce cas (relevé par l'arbre syntaxique le 2026-12-01, lot 7 quater) : les compteurs de la corbeille (`purges`, `objets`, `echoues`, `issue`, `statut`, `etape`, `erreur`, `motif`, `move_id`), de l'extraction (`prises`, `extraites`, `vides`, `non_reconnues`, `echouees`, `reprises`, `storage_status`), de la relève (`messages_new`, `messages_skipped`, `messages_too_large`, `filed`, `filed_retried`, `renamed`, `attachments_infected`, `entity_id`, `entity_type`, `identity_id`, `taille_mio`, `limite_mio`) — dont des clés déjà anglaises : le défaut n'est pas une affaire de langue. **Conséquence** : le journal de production ne dit pas combien de messages une passe a purgés ni combien de pièces une extraction a prises ; les preuves `e2e/mail` ne peuvent donc pas les lire. **Instruction** : (1) décider, champ par champ, de ce qui est « sûr par construction » (un entier, un UUID, un code d'un vocabulaire fermé, un nom de classe d'exception — jamais le texte d'une exception : `docs/DAT.md` §14) et l'ajouter à `SAFE_FIELDS` avec sa raison ; (2) une garde qui fait rougir un champ passé et absent de la liste (le lot 7 quater en pose l'amorce : `scripts/verify-journaux-mail-sync-anglais.sh`, qui nomme comme « non émis » connus les clés qui le restent après le lot) ; (3) rouge avant, vert après sur une ligne réelle. **Ce que le lot 7 quater ne fait PAS** : il renomme, il n'ajoute aucun champ à la liste — **trois fusions de notions identiques (`failed`, `error`, `reason`) font néanmoins commencer l'écriture de cinq champs sûrs par construction : acceptées par le responsable (décision 1141)**. **Ordre arrêté par le responsable (décision 1141) : le lot P d'abord, puis `INC-399` par `dd`, livrée à part.** **Connecteur MCP : sans objet. Statut : ouverte.**

### INC-400 — des harnais `verify-*` rougissent sur un code sain : leurs contrôles jugent un état que le seed et les migrations récentes ont changé

**OUVERTE (2026-12-01, décision 1147) — harnais** ; relevée par `p2enjoy-crm-06` en rejouant les `verify-*` du périmètre d'`INC-286` lot 6 sur une base reconstruite par `./resetMe.sh --yes` (fenêtres `06-inc286-l6-lot1` et `-lot2`) ; **antérieure au lot 6** (aucun des contrôles ci-dessous ne lit un nom de fonction renommé) ; **confiée à `dd` par la session de livraison (`c2`)**. **Constat — cinq rouges établis** : (1) `scripts/verify-armement-sequences.sh` : **a)** `card_sequence_enrollments_card_fk` porte `c:true:false` et le harnais attend `c:false:false` — la clé est différable depuis la **0197** (`deplacement_track` rend différables toutes les clés vers `cards` et les rattachements) ; **b)** la liste `ATTENDUES` des migrations qui écrivent dans `mail_outbox` ne connaît pas la **0133** (le digest écrit par sa fonction propre, `kind = 'digest'`, `card_id` nul : `docs/SPEC-etiquettes-digest.md`) ; **c)** `p2enjoy-webhooks-purge` et `p2enjoy-sequences-relance` partagent la minute `41 3 * * *`. (2) `scripts/verify-analytique.sh` §8 : la sous-requête sur `workflow_nodes_catalog.key = 'negociation'` rend **deux lignes** depuis que le seed pose « Studio Lumen » (`CRM-161`, 2026-11-21) — le catalogue porte une ligne par espace. (3) `scripts/verify-identite-service.sh` §2 : `(select id from public.mail_outbound_identities where owner_id is null)` rend plus d'une ligne (une identité de service par espace) — « more than one row returned by a subquery used as an expression » dans le rejeu. **Candidats relevés dans les mêmes fenêtres, à CONFIRMER au rejeu après le correctif d'`INC-286` lot 6 (la liste est complétée ici)** : `verify-recherche.sh` (compteurs figés : 41 affaires, 3 contacts, 4 messages, « audi » 2, cinq index GIN — la base en porte 57, 13, 19, 3, quatre), `verify-preferences-notifications.sh` (« deux notifications » attendues, quatre mesurées ; la case « email » existe depuis `CRM-069`), `verify-modeles-emails-ecran.sh` (« le seed porte 3 modèles au lieu de 2 »), `verify-objectifs-canevas.sh` (`head -3 … | grep '@spec CRM-083'` : l'en-tête de `Objectifs.tsx` porte quatre `@spec` au-dessus de celui-là). **Traitement** : remettre chaque contrôle d'accord avec **la propriété qu'il nomme, non avec l'état du seed** (modèle : `INC-398`) ; chaque harnais est rejoué sur une base reconstruite, et un contrôle qui compte des lignes de seed compte celles de son espace. **Porteuse : `dd` (harnais).** Statut : ouverte. **Ne bloque pas `INC-286` lot 6.**

**Arbitrage de la session de livraison (2026-12-01, décision suivant 1141) et suite (décision 1148).** Le doublon de cron (1 c) est un défaut MINEUR du produit — la règle documentée des minutes distinctes est violée par `CRM-073`, sans conséquence fonctionnelle : **(i) une migration `0220`** replanifie la purge à `47 3 * * *` (`docs/SPEC-webhooks.md` §14, **spécifiée avant la migration**, qui vient APRÈS la `0219` du lot O). **Corrigés dans le harnais, à prouver sous verrou** : `verify-armement-sequences.sh` — la clé vers `cards` attendue `c:true:false` (cascade, jamais ajournée par défaut : le drapeau « différable » n'est plus l'asymétrie), la `0133` dans `ATTENDUES` avec un contrôle de plus (chaque insertion de la 133 pose `kind = 'digest'`) ; `verify-analytique.sh` §8 — le nœud de l'espace de l'étape seedée ; `verify-identite-service.sh` §2 — l'identité de service et celle de Camille de l'espace de l'affaire ; `verify-objectifs-canevas.sh` — la traçabilité lue sur tout l'en-tête (la leçon d'`INC-398`). **Reste** : confirmer au rejeu `verify-recherche`, `verify-preferences-notifications` et `verify-modeles-emails-ecran` (les compteurs figés du seed) ; le balayage des autres harnais qui jugent la traçabilité par `head -3` (dix-huit `verify-*.sh` en portent l'idiome).

### INC-401 — un `vite preview` laissé ORPHELIN par un harnais tué par un délai occupe le port de prévisualisation : les E2E suivants échouent sans que rien ne nomme le coupable

**OUVERTE (2026-12-01, décision 1149) — harnais** ; relevée par la session de livraison (`p2enjoy-crm-c2`) dans la fenêtre du lot 6 ; confiée à `dd`. **Rattachée à `INC-386`** (§3.27 a : `campagne.sh ouvrir` arrête tout l'arbre sur `TERM`) — mais NEUVE : un harnais tué par un délai (`TERM` puis `KILL`) ne nettoie pas son serveur de prévisualisation, lancé détaché par Playwright, et un `KILL` ne se piège pas. **Correction spécifiée** (`docs/SPEC-test-harness.md` §3.31, avant le code) : une garde au démarrage du `webServer` (`scripts/lib/garde-port.mjs`) REFUSE un port occupé en NOMMANT le détenteur (pid, ligne de commande, parent, âge ; un parent `1` : « orphelin »), sans rien tuer. **Connecteur MCP : sans objet** (un harnais). **CLOSE le 2026-12-01 (décision 1150).** **Faite le 2026-12-01 (décision 1150).** `scripts/lib/garde-port.mjs` (+ `.d.mts`, 9 tests unitaires, **rouges** avant le module) lit `ss -ltnpH` et `/proc` ; `e2e/playwright.config.ts` la joue au chargement de la configuration. **Précision de l'écriture** : la garde est posée au CHARGEMENT de la configuration par le processus principal (`TEST_WORKER_INDEX` absent, `--list` exclu), non dans la commande du serveur — **mesuré** : Playwright sonde l'adresse AVANT de lancer la commande, et refuse (« `http://127.0.0.1:4988 is already used` ») sans nommer personne ; une garde dans la commande ne tournait donc jamais. **Épreuve réelle par Playwright** (un écouteur sur un port d'essai) : **avant** — « is already used », rien d'autre ; **après** — « Le port 4988 est OCCUPÉ… détenteur : processus 1744426 — « python3 -m http.server 4988 » ; parent 1744422 ; lancé il y a 3 s ; … kill 1744426 — la garde ne tue rien », puis, l'écouteur arrêté, **le même scénario passe**. Exécution directe : code 1 et la phrase sur un port occupé, code 0 sur un port libre. **Statut : close.**
