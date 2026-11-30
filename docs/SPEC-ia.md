# Spécification — l'assistant IA de configuration (`CRM-097`)

*Écrite le 2026-10-02, avant le code, sur la demande et les arbitrages du responsable (`docs/JOURNAL.md`,
décision 617). Chaque tranche précise son contrat d'API et son écran ici, avant son propre code.*

> **Noms en anglais depuis la migration `0213`** (`INC-286` lot 4, §18) : les chapitres 5 à 17 de ce document gardent **l'historique** — les noms **d'avant** (`suggestions_ia`, `portee`, `en_revue`, le format `version: 1`, la route `/ia/etat`…) —, le **§18** dit les correspondances avec les noms d'aujourd'hui. Un nom que le §18 renomme se lit, ailleurs dans ce document, par sa correspondance.

## 1. Intention et arbitrages

La demande du responsable, le 2026-10-02 : « on va ajouter des fonctionnalités IA à cette application : la
première, la création et l'édition de workflows, l'ajout de champs personnalisés et les transitions. **Tout
ce qui est créé par IA est d'abord SUGGÉRÉ**, puis soit on rectifie et on review again, soit on accepte. »

Quatre arbitrages, rendus le même jour :

| Question | Décision |
|---|---|
| Comment l'administrateur rectifie une suggestion | Il **corrige à la main** l'aperçu et/ou écrit une **consigne** ; l'IA revoit la version corrigée avec la consigne et rend une nouvelle suggestion. On boucle jusqu'à « Accepter » ou « Abandonner » |
| Où vit une suggestion avant acceptation | **En base, avec son historique** : chaque tour de revue est conservé, visible des autres administrateurs, et survit au rechargement |
| Jusqu'où va l'édition d'un workflow qui porte des affaires | **Tout, avec remappage** : l'IA peut retirer une étape occupée en proposant où déplacer ses affaires ; le remappage est revu avant acceptation |
| Où l'assistant apparaît | **À côté de chaque geste** : « Créer avec l'IA » près de « Nouveau workflow », « Suggérer » dans les vues étapes, transitions et champs d'un workflow ouvert |

## 2. Le principe : l'IA ne crée rien, elle suggère

1. **Une demande** — un besoin décrit en français — produit une **suggestion**, dont la première **révision**
   vient de l'IA.
2. **Rectifier** : l'administrateur corrige l'aperçu (révision d'origine `correction`) et/ou écrit une
   consigne. « Revoir avec l'IA » envoie la dernière révision et la consigne ; l'IA rend une nouvelle
   révision (origine `ia`).
3. **Accepter** applique la dernière révision **en une transaction**, sous l'autorité de la base, qui
   revalide tout comme pour un geste manuel. **Abandonner** clôt la suggestion sans rien écrire dans la
   configuration.
4. Une suggestion acceptée ou abandonnée est **figée** ; son historique reste lisible.
5. **Rien n'est écrit dans la configuration avant « Accepter »** — ni workflow, ni étape, ni transition,
   ni champ, ni nœud du catalogue, ni déplacement d'affaire.

**La sortie du modèle n'est jamais crue.** Elle est contrôlée deux fois : par la fonction qui l'obtient,
pour présenter une suggestion cohérente et dire ce qu'elle a dû corriger ; puis, **seule autorité**, par
le geste d'acceptation en base, qui applique les règles des gestes manuels.

## 3. Le serveur LLM

| Variable | Rôle |
|---|---|
| `OLLAMA_HOST` | Serveur Ollama de LeLabs, `https://hôte:port` |
| `OLLAMA_API_KEY` | Clé, envoyée en `Authorization: Bearer` ; **secret**, jamais au dépôt. Vide : assistant indisponible |
| `OLLAMA_MODEL` | Modèle de génération ; défaut `gemma4:e2b`, le seul modèle génératif du serveur au 2026-10-02 |
| `OLLAMA_CONTEXT_LENGTH` | `num_ctx` demandé au modèle ; défaut `36864` |

**Mesuré le 2026-10-02** depuis le poste de développement :

- sans clé, `401` « clé API manquante » ; avec une clé hors de son origine autorisée, `403` « origine non
  autorisée pour cette clé » — la clé est liée par le serveur à une plage d'adresses, que le responsable
  règle (il a autorisé `192.168.0.0/24` pour le développement) ;
- `GET /api/tags` : deux modèles, `gemma4:e2b` (5,1 milliards de paramètres, `Q4_K_M`) et `all-minilm`
  (plongements, inutilisé ici) ;
- une demande de workflow à **sortie structurée** (`format` = schéma JSON, température 0,2) : **32,5 s**,
  537 jetons en entrée, 668 en sortie ; JSON conforme au schéma, workflow cohérent — une seule étape
  initiale, « gagné » et « perdu » terminales. Défauts relevés : clés hors de la forme du produit, et
  « perdu » atteignable depuis une seule étape. Ils justifient la double vérification du §2 et la boucle
  de revue.

**Usage.** Sortie structurée par schéma JSON, `stream` désactivé, température basse. Une génération est
bornée à **120 s** ; aucune nouvelle tentative automatique — une génération coûte une demi-minute, c'est
l'administrateur qui relance. Les refus du serveur sont traduits : clé absente ou refusée — « l'assistant
est mal configuré » ; réseau ou délai dépassé — « l'assistant ne répond pas ».

**Ce qui est envoyé au modèle, et rien d'autre** : la demande et la consigne de l'administrateur, la
dernière révision, et la configuration utile **lue sous ses droits** — catalogue de nœuds, workflow ciblé,
types de champs admis, et, pour un remappage, le **nombre** d'affaires par étape. **Jamais** une affaire, un
contact, un message, une valeur de champ ni une donnée personnelle du CRM. *Révisé par `CRM-141` (§15, décision 883) : pour
l'évaluation des pastilles d'un mail reçu — et pour elle seule —, l'objet, l'expéditeur et le début du texte de ce mail
sont envoyés.* Le serveur est opéré par LeLabs ;
l'écran rappelle de ne pas coller de données personnelles dans une demande. Les journaux de la fonction
portent durée, jetons et statut, **jamais** le texte d'une demande ni la clé.

## 4. Architecture

- **Une fonction edge, `ia`**, derrière Kong (`/functions/v1/ia/…`), la seule à connaître la clé. Elle
  authentifie l'appelant par son jeton de session, lit la configuration et écrit les révisions **avec ce
  jeton** : c'est la RLS qui refuse un non-administrateur, pas la fonction (`CLAUDE.md` §10). Routes
  prévues : l'état de l'assistant (disponible ou non, et pourquoi), créer une suggestion depuis une
  demande, revoir une suggestion avec une consigne.
- **Les corrections manuelles** s'écrivent directement, par PostgREST, en révision d'origine `correction`,
  sous la même RLS.
- **L'acceptation** est un geste SQL, `public.accepter_suggestion_ia`, en une transaction. Pour un workflow
  nouveau, elle crée la composition entière, comme `creer_workflow_de_depart` (`CRM-094`). Pour un workflow
  existant, elle reprend **l'algorithme de restauration de `CRM-078`** (`docs/SPEC-workflow-engine.md`
  §7 ter.13) : la composition vivante est publiée en version — le point de retour —, le plan de remappage
  est calculé affaire par affaire, **aucune destination n'est devinée** — une affaire sans destination
  refuse l'acceptation —, les champs surnuméraires sont archivés. Comme la restauration, elle déplace des
  affaires : `security definer`, avec les vérifications d'administration et d'appartenance écrites à la
  main.
- **Concurrence.** Une suggestion sur un workflow existant porte l'empreinte de composition lue à sa
  création ; l'acceptation refuse si le workflow a changé depuis — « le workflow a changé : demandez une
  revue ». Une seule génération est en vol par suggestion ; une seconde demande est refusée.
- **Mode dégradé.** Clé vide ou serveur injoignable : l'assistant se déclare indisponible, ses commandes le
  disent, et **tous les gestes manuels restent entiers**.

## 5. Données — migration `0083` (tranche T1)

Deux tables, décrites dans `docs/SCHEMA.md` §9 ter avant leur migration :

- **`suggestions_ia`** — une suggestion : espace, cible (`workflow` nouveau ou existant, et le workflow
  visé), portée (`workflow`, `etapes`, `transitions`, `champs`), statut (`en_revue`, `acceptee`,
  `abandonnee`), empreinte de composition lue à la création, auteur, dates ; à l'acceptation, ce qui a été
  créé ou modifié, et la version publiée en point de retour.
- **`suggestions_ia_revisions`** — l'historique : numéro, origine (`ia` ou `correction`), consigne, la
  **proposition** (`jsonb`), et pour une révision de l'IA le modèle, les jetons et la durée.

Lecture et écriture **réservées aux administrateurs** de l'espace, par RLS ; aucune suppression exposée —
abandonner est un statut.

## 6. La proposition

Une révision porte une **proposition de composition** : la même structure que le document canonique de
`CRM-078` — workflow, étapes, transitions, champs, règles de visibilité, exigences —, mais désignée par
**clés** et non par identifiants, puisque ses objets n'existent pas encore. Pour un workflow existant, un
objet conservé porte son identifiant, un objet nouveau n'en porte pas, un objet absent est retiré ; un
retrait d'étape occupée porte sa destination de remappage. Les clés sont **normalisées par le produit**
à la forme `^[a-z0-9]+(-[a-z0-9]+)*$`, jamais reprises telles que le modèle les écrit. Le format exact est
fixé par la tranche T1 (§11.5), versionné (`version: 1`).

### 6.1 Le format `version: 1` — un workflow complet (fixé par T1)

```
{
  "version": 1,
  "workflow":    { "nom": texte },
  "noeuds":      [ { "cle", "libelle", "nature": "open" | "won" | "lost", "probabilite": 0–100 } ],
  "etapes":      [ { "noeud": cle, "initiale": booléen } ],
  "transitions": [ { "de": cle, "vers": cle, "libelle": texte, "commentaire_requis": booléen } ],
  "champs":      [ { "cle", "libelle", "type", "choix": [texte] | null, "devise": "EUR" | null, "aide": texte | null } ],
  "regles":      [ { "champ": cle, "etape": cle, "visibilite": "hidden" | "visible" | "required" } ],
  "exigences":   [ { "de": cle, "vers": cle, "champ": cle } ],
  "exigences_communes": [ { "de": cle, "vers": cle, "champ": cle } ]
}
```

> **Ajouté par `CRM-112` T2.d, le 2026-11-03 (décision 825).**
> - `exigences_communes` est **facultative**. Une proposition qui ne la porte pas ne change rien aux exigences de champ
>   commun (voir plus bas), et une révision antérieure reste lisible telle quelle.
> - `champ` y nomme un **champ commun existant** de l'espace, non archivé, par sa clé. L'assistant **n'en crée jamais** :
>   les champs communs se définissent dans Réglages (`docs/SPEC-champs-communs.md` §5, §7).
> - Les consignes du modèle reçoivent la liste des champs communs de l'espace (clé, libellé, type).
> - `public.proposition_du_workflow` rend les exigences vivantes dans cette liste, seulement s'il y en a.
> - **Une proposition qui porte la clé décide**, même avec une liste vide : à l'acceptation, le document cible prend ses
>   exigences, résolues par clé dans l'espace. **Une proposition qui ne la porte pas**, celle d'une révision antérieure,
>   garde les exigences vivantes des transitions qu'elle conserve, comme la `0159`. Précisé à l'écriture de T2.d.2 (`0160`),
>   pour ne rien retirer à l'acceptation d'une révision écrite avant.
> - Les codes `exigence_commune_transition_absente`, `exigence_champ_commun_absent` et `exigence_commune_en_double`
>   s'ajoutent au §12.1. Les codes de `exigences` sont inchangés.

- **Une étape est désignée par la clé de son nœud** : un nœud n'apparaît qu'une fois par workflow
  (`docs/SCHEMA.md`, unicité `(workflow_id, node_id)`). `noeuds` porte les nœuds que la proposition
  **ajouterait au catalogue** ; une étape peut aussi viser un nœud déjà au catalogue, par sa clé.
- `type` est l'un des quinze types de `form_fields` ; `choix` est exigé et non vide pour `select` et
  `multiselect` ; `devise` est exigée pour `money`.
- **La fonction contrôle et dit**, sans corriger en silence : une seule étape initiale ; des transitions
  entre étapes existantes, sans boucle sur soi ; des clés normalisées (`^[a-z0-9]+(-[a-z0-9]+)*$`) et
  uniques ; des règles et des exigences qui visent des champs et des étapes de la proposition. Une
  proposition qui échoue à ces contrôles est conservée **avec la liste de ses défauts**, pour que
  l'administrateur la corrige ou la fasse revoir ; elle ne peut pas être acceptée en l'état.

> **Révisé par T2, le 2026-10-02 (§12.1).** Ce contrôle est passé **en base** : la fonction ne vérifie plus que
> la forme et normalise les clés, et les défauts de toute révision sont écrits par le trigger de création.
> Le paragraphe ci-dessus décrit la règle, plus son lieu.

> **Révisé par `CRM-113`, le 2026-10-23 (§14.3), puis le 2026-10-24 (décision 679).** Une étape porte aussi `label`
> et `probability`, facultatifs : son nom affiché et sa probabilité effective, écrits en surcharge quand ils diffèrent
> de ceux du nœud.

## 7. L'écran

- « **Créer avec l'IA** » à côté de « Nouveau workflow » ; « **Suggérer** » dans les vues étapes,
  transitions et champs d'un workflow ouvert, ciblé sur ce que l'on regarde.
- Le **panneau de suggestion** : l'aperçu de la proposition — pour une modification, ce qui est **ajouté,
  modifié, retiré** —, éditable ; le champ de consigne ; « Revoir avec l'IA », « Accepter », « Abandonner ».
  Pour un retrait d'étape occupée, le nombre d'affaires et leur destination, modifiable avant d'accepter.
- La génération dure une demi-minute : l'écran le dit et montre un état d'attente explicite.
- Les règles visuelles et d'accessibilité sont écrites dans `docs/DESIGN_SYSTEM.md` par la tranche qui
  livre l'écran, avant son code.

## 8. Tests

Les preuves automatisées n'appellent **jamais** le serveur réel : il est distant, lent et non déterministe.
Un **simulateur local** du contrat Ollama (`/api/chat`, `/api/tags`), réponses déterministes par scénario,
remplace le serveur dans les tests ; son contrat est documenté et calqué sur les réponses mesurées au §3.
Un contrôle de contrat **facultatif** contre le serveur réel vérifie que le simulateur ne s'en écarte pas ;
il n'entre dans aucune campagne par défaut.

## 9. Découpage

| Tranche | Contenu |
|---|---|
| **T1** | Le socle : variables, fonction `ia` (état, appel au modèle, mode dégradé, borne, une génération en vol), tables et RLS (migration `0083`), simulateur local ; preuves pgTAP, API, unitaires |
| **T2** | Créer un workflow avec l'IA : demande, suggestion, aperçu éditable, consigne, revue, accepter (création atomique), abandonner ; écran et E2E |
| **T3** | Suggérer dans un workflow ouvert — étapes, transitions, champs — et accepter par l'algorithme de restauration, remappage des affaires revu ; écran et E2E |
| **T4** | Production : variables proposées dans la cellule, clé saisie en console, plage d'origine de la cellule autorisée, migration `0083` en fenêtre, constat |

## 10. Ce que cette unité ne fait pas

Aucune IA sur les affaires, les contacts ou les messages ; aucune écriture autonome du modèle ; aucun
entraînement ni ajustement du modèle ; le modèle de plongements `all-minilm` n'est pas utilisé.

## 11. Tranche T1 — le contrat du socle (écrit le 2026-10-02, avant son code)

### 11.1 Une génération vit dans sa requête, et la tient ouverte — mesuré, et pourquoi

Une génération dure **32,5 s** mesurées, et jusqu'à la borne de 120 s. Trois mesures fixent la forme :

- la route Kong des fonctions (`functions-v1`, `supabase/docker/volumes/api/kong.yml`) ne fixe aucun délai :
  celui de Kong, **60 s entre deux lectures**, s'applique ;
- les workers sont bornés à **10 s** par `main` (`workerTimeoutMs`) ;
- **le runtime tourne en `--policy oneshot`** (`docs/SPEC-edge-functions.md` §2) : le worker est retiré dès
  sa réponse rendue. **Mesuré le 2026-10-02** : une génération confiée à `EdgeRuntime.waitUntil` après une
  réponse `202` n'atteint jamais le serveur — le simulateur n'a reçu aucun `/api/chat`, et le verrou est resté
  posé. La première rédaction de ce paragraphe, qui retenait cette tâche de fond, est donc **retournée par la
  mesure**.

La génération vit donc **dans sa requête**, dont la réponse est un **flux** NDJSON (`application/x-ndjson`,
statut `202`) : la première ligne rend aussitôt `{"suggestion_id": …}`, puis une ligne `{"attente": true}`
toutes les **15 s** tient la connexion au-dessous du délai de lecture de Kong, et la dernière ligne porte
l'issue — `{"issue": "revision", "defauts": n}` ou `{"issue": "echec", "echec": code}`. L'issue s'écrit
**aussi en base** : le flux n'en est que le porteur, et l'écran peut relire la suggestion. Une connexion
coupée en route interrompt la génération : le verrou devient périmé après 180 s (§11.4) et l'administrateur
relance. `main` donne au seul worker `ia` une borne de **150 s** (`DELAI_PROPRE`), comme il ne lui remet
que ses propres variables (`ENVIRONNEMENT_PROPRE` : les quatre `OLLAMA_*` et le simulateur).

### 11.2 Qui écrit quoi

Le jeton interne vit **au plus 300 s** (`DUREE_MAX_JETON_INTERNE`), et peut arriver presque expiré : il ne
suffit pas à écrire le résultat d'une génération de deux minutes. Le contrat est donc :

1. **L'autorisation est décidée à la requête, par la base, avec le jeton de l'appelant** : créer la
   suggestion et sa demande, ou poser le verrou de génération (`generation_depuis`) sur une suggestion
   existante, passe par la RLS des administrateurs. Un refus ici rend `403` et **aucun appel au modèle n'a
   lieu**.
2. **La fin de la génération s'écrit avec la clé de service**, bornée à la suggestion que l'étape 1 a
   autorisée : la révision de l'IA, ou l'échec (`derniere_erreur`), puis la levée du verrou. La clé de
   service ne choisit ni la suggestion ni l'auteur : elle recopie ce que l'étape 1 a établi.

### 11.3 Les routes de la fonction `ia`

| Route | Effet | Réponses |
|---|---|---|
| `GET /ia/etat` | Disponibilité de l'assistant : clé présente et serveur joignable (`/api/tags`, borne 5 s), modèle servi | `200` `{disponible, raison?, modele}` — `raison` parmi `cle_absente`, `serveur_injoignable`, `cle_refusee`, `modele_absent` |
| `POST /ia/suggestions` | Crée une suggestion (`portee`, `workflow_id?`, `demande`) et mène sa première génération | `202`, flux NDJSON (§11.1) ; `400` demande vide ou trop longue (4 000 caractères) ; `403` non-administrateur ; `503` assistant indisponible |
| `POST /ia/suggestions/:id/revue` | Mène une nouvelle génération sur la dernière révision, avec une consigne | `202`, flux NDJSON ; `404` suggestion introuvable ou illisible ; `409` génération déjà en vol, ou suggestion figée ; `403` ; `503` |

Toute autre méthode : `405`. Aucune réponse ne reflète la clé, l'adresse du serveur ni un message brut du
modèle.

> **Révisé par T2 (§12.6)** : troisième issue `sans_suite` ; revue sans consigne d'une suggestion sans révision.
> **Révisé par T3.b (§13.5)** : `POST /ia/suggestions` accepte les portées `etapes`, `transitions`, `champs` avec un
> `workflow_id`, et rend `404` `workflow_introuvable` quand la composition de ce workflow est illisible ; toute
> combinaison de portée et de cible non prévue rend `400` `demande_invalide`.

### 11.4 Ce qui change dans les tables (`docs/SCHEMA.md` §9 ter)

- `suggestions_ia.derniere_erreur` (`text`, nullable, `CHECK` : `delai_depasse`, `serveur_injoignable`,
  `cle_refusee`, `reponse_invalide`) : le dernier échec de génération, effacé par la génération suivante.
- **Le verrou** : `generation_depuis` est posé par l'appelant (RLS), levé par la fin de génération. Un verrou
  de plus de **180 s** est périmé — la fonction a disparu — et une nouvelle génération peut le reprendre.

### 11.5 La proposition `version: 1` est fixée dès T1

Une génération a besoin du schéma de sa sortie : le format de la proposition (§6) est donc fixé par T1, et
non par T2. T1 livre la génération d'un **workflow complet** (`portee = workflow`) ; T2 en livre l'écran et
l'acceptation.

### 11.6 Le simulateur — une instrumentation de développement, absente de la production

`ollama-simule` est un service du **seul** `docker-compose.dev.yml` : un serveur Python de la bibliothèque
standard, sur l'image déjà employée par `mail-sync`, qui répond à `/api/tags` et `/api/chat` selon le
contrat mesuré au §3 — sortie structurée, compteurs de jetons, `401` sans clé.

**Comment une preuve l'atteint sans priver le développement du vrai serveur.** La fonction `ia` ne vise le
simulateur que si deux conditions sont réunies : la variable `IA_SIMULATEUR_HOST` lui est remise — **seul
`docker-compose.dev.yml` la pose** — **et** la requête porte l'en-tête `x-ia-simulateur`, dont la valeur
choisit le scénario. En production la variable n'existe pas : l'en-tête est ignoré, ce qu'un test unitaire
prouve. La pile de développement sert donc le vrai serveur à l'usage, et chaque preuve le simulateur, sans
recréer `functions` (`CLAUDE.md` §15 : instrumentation de test non disponible en production).

Scénarios : `valide` (un workflow conforme), `incoherente` (conforme au schéma, mais deux étapes initiales
et une transition vers une étape absente), `invalide` (JSON hors schéma), `cle_refusee` (`403` « origine non
autorisée pour cette clé ») ; `modification` depuis T3.b (§13.5) — une cible dérivée du workflow vivant que la
fonction envoie ; `catalogue` depuis `CRM-113` T2 (§14.6) — une création sur le catalogue du seed qui porte exactement
`noeud_deja_au_catalogue` et `native_field`. Le dépassement de la borne de 120 s est prouvé par les tests unitaires, avec une
borne injectée : aucune preuve n'attend deux minutes.

## 12. Tranche T2 — créer un workflow avec l'IA (écrit le 2026-10-02, avant son code)

T2 livre le premier parcours entier : demander, relire, corriger, faire revoir, accepter ou abandonner, pour un
**workflow nouveau** (`portee = workflow`, sans `workflow_id`). Les règles visuelles sont au
`docs/DESIGN_SYSTEM.md` §5.52 ; la décision est la 618 de `docs/JOURNAL.md`.

### 12.1 La base, seule juge des défauts — révision du §6.1

Le §6.1 confiait le contrôle à la fonction. T2 ajoute deux chemins qui ne passent pas par elle — la correction
manuelle, écrite par PostgREST, et l'acceptation, qui doit revalider —, et trois copies des mêmes règles, en
TypeScript dans la fonction, dans l'écran et en SQL, divergeraient au premier changement. **Le contrôle passe
donc en base, une fois** :

- `app.defauts_proposition_ia(p_workspace uuid, p_proposition jsonb) returns jsonb` rend la liste des défauts
  d'une proposition, lue contre le catalogue de nœuds de l'espace ;
- le trigger de création d'une révision l'appelle pour **toute** révision, d'origine `ia` comme `correction`,
  et écrit son résultat dans `defauts`. Un client ne fournit plus `defauts` : le privilège de colonne lui est
  retiré ;
- l'acceptation l'appelle de nouveau, au moment d'écrire — le catalogue a pu changer depuis la révision.

**La fonction `ia` ne fait plus que deux choses de la sortie du modèle** : rejeter ce qui n'a pas la forme d'une
proposition (`reponse_invalide`), et normaliser les clés (§6). Elle lit en retour les défauts que la base a
écrits, et c'est leur nombre que porte la dernière ligne du flux.

**La forme**, contrôlée par le trigger avant les défauts — une révision mal formée est **refusée** (`22023`,
« proposition mal formée »), jamais conservée : `version` vaut `1` ; `workflow` est un objet dont `nom` est un
texte ; `noeuds`, `etapes`, `transitions`, `champs`, `regles`, `exigences` sont des tableaux d'objets, deux
cents éléments au plus en tout ; les clés, libellés, `nature`, `type` et `visibilite` sont des textes ;
`initiale` et `commentaire_requis` des booléens ; `probabilite` un nombre ou `null` ; `choix` `null` ou un
tableau de textes ; `devise` et `aide` `null` ou un texte.

**Un défaut** est un objet `{code, chemin, valeurs}` : `chemin` désigne l'élément (`etapes[2]`,
`champs[0].choix`) ; `valeurs` porte ce que la phrase nomme — l'écran compose la phrase par une clé de
traduction (`docs/DESIGN_SYSTEM.md` §10), jamais par le texte de la base. Les codes, dans l'ordre où la base
les rend :

| Code | `valeurs` | Ce qui est relevé |
|---|---|---|
| `nom_absent` | — | le nom du workflow est blanc |
| `cle_invalide` | `cle` | une clé de nœud ou de champ hors de la forme `^[a-z0-9]+(-[a-z0-9]+)*$` |
| `noeud_en_double` | `cle` | deux nœuds proposés portent la même clé |
| `noeud_deja_au_catalogue` | `cle` | un nœud proposé porte la clé d'un nœud vivant du catalogue : l'étape doit le viser sans le redéclarer |
| `noeud_archive` | `cle` | une clé, proposée ou visée, est celle d'un nœud **archivé** du catalogue — le réactiver sans le dire changerait l'objet que l'administrateur a retiré (règle de `creer_workflow_de_depart`) |
| `libelle_absent` | `cle` | un nœud ou un champ sans libellé |
| `nature_invalide` | `cle`, `nature` | une nature hors `open`, `won`, `lost` |
| `probabilite_invalide` | `cle` | une probabilité absente ou hors de 0 à 100 |
| `noeud_inutilise` | `cle` | un nœud proposé qu'aucune étape ne vise — l'accepter l'ajouterait au catalogue pour rien |
| `aucune_etape` | — | aucune étape |
| `etape_en_double` | `cle` | deux étapes visent le même nœud |
| `noeud_inconnu` | `cle` | une étape vise un nœud ni proposé ni au catalogue |
| `etape_initiale` | `nombre` | il n'y a pas exactement une étape initiale |
| `transition_etape_absente` | `de`, `vers` | une transition touche une étape absente |
| `transition_boucle` | `cle` | une transition mène d'une étape à elle-même |
| `transition_en_double` | `de`, `vers` | deux transitions relient les mêmes étapes dans le même sens |
| `transition_sans_libelle` | `de`, `vers` | une transition sans libellé |
| `champ_en_double` | `cle` | deux champs portent la même clé |
| `type_inconnu` | `cle`, `type` | un type hors des quinze de `form_fields` |
| `choix_requis` | `cle` | une liste (`select`, `multiselect`) sans choix |
| `choix_invalide` | `cle`, `choix` | un choix dont la clé dérivée (§12.3) est vide ou déjà prise dans le même champ |
| `devise_requise` | `cle` | un champ `money` sans devise de trois lettres capitales |
| `regle_champ_absent` | `cle` | une règle vise un champ absent |
| `regle_etape_absente` | `cle` | une règle vise une étape absente |
| `regle_en_double` | `champ`, `etape` | deux règles pour le même couple champ × étape |
| `visibilite_invalide` | `visibilite` | une visibilité hors `hidden`, `visible`, `required` |
| `exigence_transition_absente` | `de`, `vers` | une exigence vise une transition absente |
| `exigence_champ_absent` | `cle` | une exigence vise un champ absent |
| `exigence_en_double` | `de`, `vers`, `champ` | deux exigences identiques |
| `exigence_commune_transition_absente` | `de`, `vers` | une exigence de champ commun vise une transition absente (`CRM-112` T2.d, décision 825) |
| `exigence_champ_commun_absent` | `cle` | une exigence de champ commun vise une clé qui n'est pas un champ commun **non archivé** de l'espace (décision 825) |
| `exigence_commune_en_double` | `de`, `vers`, `champ` | deux exigences de champ commun identiques (décision 825) |

`choix` et `devise` ne sont lus que pour les types qui les emploient ; les textes sont pris sans leurs espaces
de bord, et une `aide` blanche vaut l'absence d'aide. Ce sont les seules mises en forme, et elles sont écrites
ici pour ne pas être silencieuses.

### 12.2 Corriger — une révision `correction`, par PostgREST

`POST /rest/v1/suggestions_ia_revisions` avec `{suggestion_id, origine: 'correction', proposition}` — la
proposition **entière**, telle que l'administrateur l'a laissée — et `Prefer: return=representation` : la
réponse `201` porte la révision écrite, ses défauts calculés par la base et son numéro. Refus : `42501` pour un
non-administrateur (RLS) ; `P0001` « suggestion figée » ; `P0001` « génération en cours » — **nouveau** : une
correction écrite pendant une génération serait aussitôt recouverte par la révision du modèle, calculée sur la
version précédente, et l'administrateur croirait sa correction prise en compte ; `22023` pour une forme invalide.

### 12.3 Accepter — `public.accepter_suggestion_ia(p_suggestion uuid) returns uuid`

**`SECURITY DEFINER`**, comme la restauration de `CRM-078` (§4) et pour le même motif, ici réduit : l'état
`acceptee` est refusé à `authenticated` par le trigger de T1, si bien qu'un geste `SECURITY INVOKER` ne pourrait
jamais conclure. Les vérifications sont écrites à la main, dans cet ordre, et chacune rend un refus nommé :

| Ordre | Contrôle | Refus |
|---|---|---|
| 1 | appelant authentifié | `42501` « authentification requise » |
| 2 | la suggestion existe **et** l'appelant administre son espace — indiscernables, pour qu'un non-administrateur n'apprenne pas qu'elle existe | `PT404` « suggestion introuvable » — HTTP 404 ; `P0002`, d'abord écrit, est rendu **500** par PostgREST (mesuré le 2026-10-02), convention `PT<statut>` de `0042` |
| 3 | statut `en_revue` (suggestion verrouillée `for update`) | `P0001` « suggestion figée » |
| 4 | portée `workflow` sans cible — T3 livrera les autres | `P0001` « portée non livrée » — **retiré par T3** (migration `0086`, §13.4) |
| 5 | aucune génération en vol (verrou de moins de 180 s, §11.4) | `P0001` « génération en cours » |
| 6 | une révision existe | `P0001` « aucune révision » |
| 7 | la dernière révision, **recontrôlée maintenant**, ne porte aucun défaut | `P0001` « proposition non conforme », `detail` : le nombre de défauts |

**Les effets, en une transaction**, tous dans l'espace de la suggestion :

1. le workflow : `name` = le nom proposé, portée `global`, `is_default` vrai si l'espace n'a encore aucun
   workflow par défaut, archivé compris (règle de `creer_workflow_de_depart`) ;
2. un nœud de catalogue par nœud proposé — clé, libellé, `kind` = la nature, `default_probability` = la
   probabilité, `color` dérivée de la nature : `brand` pour `open`, `success` pour `won`, `danger` pour
   `lost` ;
3. les étapes, dans l'ordre de la proposition (`position` 1, 2, …), l'initiale désignée ;
4. les transitions, leur libellé et leur motif exigé ;
5. les champs, dans l'ordre de la proposition : `options` = `{"choices": [{key, label}, …]}` pour une liste —
   la **clé d'un choix est dérivée de son libellé** par la forme du produit (accents retirés par `unaccent`,
   minuscules, tout autre caractère en tiret), le format `version: 1` ne portant que des libellés —,
   `{"currency": devise}` pour `money`, `{}` sinon ; `help_text` = l'aide ;
6. les règles de visibilité, puis les exigences de transition ;
7. la suggestion passe `acceptee`, `workflow_cree_id` = le workflow créé ; `decided_by` et `decided_at` sont
   posés par le trigger.

Rendu : l'identifiant du workflow créé. Les contraintes des tables restent en vigueur sous `SECURITY DEFINER` :
une violation que le contrôle n'aurait pas prévue annule tout, et rien n'est écrit. Privilège : `authenticated`
seulement.

**Le gel d'une suggestion décidée laisse passer l'effacement d'un lien** — défaut de `0083` trouvé par T2 le
2026-10-02 (décision 618). Les clés `on delete set null` vers le workflow créé, la version de retour, l'auteur et
le décideur mettent à jour une suggestion décidée — et l'auteur d'une révision immuable — quand ce qu'elles
désignent disparaît ; le gel les refusait, si bien qu'un workflow créé par une acceptation ou un profil ne se
supprimaient plus. `0084` révise les deux triggers : seul passe un changement qui ne fait **qu'effacer** un de
ces liens ; poser un lien ou toucher toute autre colonne reste refusé.

### 12.4 Abandonner — par PostgREST

`PATCH /rest/v1/suggestions_ia?id=eq.<id>` `{statut: 'abandonnee'}`, `Prefer: return=representation`. Zéro
ligne rendue est l'issue « sans effet » — suggestion illisible ou non administrée — et l'écran la dit. `P0001`
« suggestion figée » si elle est déjà décidée. Abandonner **pendant** une génération est permis — c'est le
moyen de se défaire d'une génération qu'on ne veut plus — : le trigger lève le verrou, et la génération qui
s'achève ensuite n'écrit rien (§12.6).

### 12.5 L'écran — le parcours (sa forme : `docs/DESIGN_SYSTEM.md` §5.52)

- **Entrées.** « Créer avec l'IA » à côté de « Nouveau workflow », au-dessus de la liste et dans l'état vide ;
  rendue à tous les rôles (§4, décision 509) — la base refuse. **Les suggestions en revue** de l'espace sont
  lues avec la liste des workflows (`suggestions_ia?statut=eq.en_revue&portee=eq.workflow`, plus récentes
  d'abord) et listées sous elle ; la RLS n'en rend aucune à un non-administrateur, et l'écran ne rend alors
  rien — il ne nomme pas ce qu'il ne montre pas.
- **Le panneau** vit dans la colonne de droite, à la place du workflow choisi, ou sous l'état vide.
- **Demander.** Un champ « Décrivez le workflow » (4 000 caractères au plus), le rappel de ne pas y coller de
  donnée personnelle (§3), « Générer la suggestion ». L'état de l'assistant (`GET /ia/etat`) est lu à
  l'ouverture ; indisponible, l'écran le dit avec sa raison, et la commande reste offerte.
- **Générer.** Le flux est lu ligne à ligne (`fetch`, jeton de session et clé anonyme) : la première ligne
  donne la suggestion, que la liste relit aussitôt ; la dernière donne l'issue, après quoi la suggestion et ses
  révisions sont relues. L'attente est dite, avec le temps écoulé.
- **Relire.** La dernière révision est rendue en aperçu : nom, étapes (nœud proposé ou du catalogue), sorties
  de chaque étape, champs, visibilités, exigences ; ses défauts, traduits, au-dessus ; l'historique des
  révisions, replié.
- **Corriger à la main**, dans l'aperçu, ce qui se corrige sans réécrire la structure : le nom ; pour un nœud
  proposé, son libellé, sa nature et sa probabilité ; l'étape initiale ; retirer une étape ; « utiliser le
  nœud du catalogue » quand un nœud proposé y existe déjà ; le libellé et le motif d'une transition, en
  retirer une, en **ajouter** une entre deux étapes ; le libellé, le type, les choix, la devise et l'aide d'un
  champ, en retirer un ; la visibilité d'une règle, en retirer une ; retirer une exigence. **Ajouter une étape,
  un champ, une règle ou une exigence** se demande par une consigne, ou se fait dans l'éditeur une fois le
  workflow créé. **Un retrait emporte ce qui en dépend**, comme la base l'emporterait : une étape, ses
  transitions, leurs exigences, ses règles et son nœud proposé ; un champ, ses règles et ses exigences ; une
  transition, ses exigences. « Enregistrer la correction » écrit la révision (§12.2) ; « Rétablir » revient à
  la dernière révision.
- **Les champs communs exigés** (`CRM-112` T2.d.3, écrit le 2026-11-03 avant le code ; forme :
  `docs/DESIGN_SYSTEM.md` §5.52 ter). L'aperçu lit les champs communs de l'espace (`card_common_fields`, archivés
  compris, sous la RLS : tout membre lit les définitions, `docs/SPEC-champs-communs.md` §4) pour nommer ceux que
  `exigences_communes` vise. Une exigence commune **se retire**, et les retraits en cascade l'emportent comme les
  exigences : une étape, une transition, ce qui les touche. **Elle ne s'ajoute pas** dans l'aperçu (règle ci-dessus).
  **Une correction garde la liste telle qu'elle est** : portée, même vide, elle est renvoyée ; absente d'une révision
  antérieure, elle reste absente — la normalisation du brouillon ne l'ajoute ni ne la retire, faute de quoi
  « Enregistrer la correction » effacerait ce que l'assistant a proposé (défaut trouvé à la lecture du code, journal du
  2026-11-03). Le différentiel d'une modification compare la liste à celle du vivant, seulement quand la cible la
  porte. **Connecteur MCP : non** — les suggestions n'y sont pas (décision 653), et exiger un champ commun est une
  définition (décision 664).
- **Faire revoir.** Une consigne et « Revoir avec l'IA » : une correction non enregistrée est d'abord
  enregistrée — l'IA revoit ce que l'administrateur voit (§2) —, puis la revue part.
- **Accepter.** « Accepter et créer le workflow » : une correction non enregistrée est d'abord enregistrée ;
  si elle porte des défauts, l'acceptation n'est pas demandée et les défauts sont rendus. Au succès, la liste
  des workflows est relue, le workflow créé devient le workflow choisi, et la suggestion quitte la liste.
- **Abandonner**, après une confirmation dans le flux. Au succès, le panneau se ferme et la liste est relue.
- **Une suggestion ouverte pendant une génération** — par un autre administrateur, ou après un rechargement —
  dit qu'une génération est en cours et offre « Relire » ; aucune scrutation automatique.

### 12.6 Ce que T2 change à la fonction `ia` (révision du §11.3)

- La dernière ligne du flux porte le nombre de défauts **écrits par la base** ; une révision que la base n'a
  pas écrite — suggestion abandonnée pendant la génération — rend `{"issue": "sans_suite"}`, troisième issue.
- `POST /ia/suggestions/:id/revue` accepte un corps **sans consigne** quand la suggestion n'a encore aucune
  révision : c'est la reprise d'une première génération échouée, qui rejoue la demande. Avec une révision, la
  consigne reste exigée (`400`).
- Une revue transmet au modèle, avec la dernière révision, **les défauts que la base y a relevés**.

### 12.7 Les refus traduits par l'écran

| Geste | Issue | Ce que l'écran dit |
|---|---|---|
| générer, revoir | `400` | la demande ou la consigne est vide ou trop longue |
| générer, revoir | `403` | réservé aux administrateurs de l'espace |
| générer, revoir | `503` | l'assistant est indisponible, avec sa raison |
| revoir | `404` / `409` | suggestion introuvable / figée / génération en cours |
| issue `echec` | `delai_depasse`, `serveur_injoignable`, `cle_refusee`, `reponse_invalide` | quatre phrases ; « Réessayer » relance la même génération |
| issue `sans_suite` | — | la suggestion a été décidée entre-temps ; l'écran la relit |
| corriger | `42501`, `P0001`, `22023` | réservé ; figée ou génération en cours ; correction mal formée |
| accepter | `PT404`, `P0001` (×5), `42501` | les refus du §12.3, un par un |
| abandonner | zéro ligne, `P0001` | sans effet ; figée |
| réseau | — | l'assistant ne répond pas |

### 12.8 Preuves et données de démonstration

- **pgTAP** : chaque code de défaut ; le trigger qui écrit les défauts quel que soit ce que le client envoie, et
  refuse une forme invalide ; la correction refusée pendant une génération ; l'acceptation — chaque objet créé
  avec ses attributs, le défaut posé ou non, les clés de choix dérivées — ; ses sept refus, dont le commercial
  et la lectrice (`PT404`) ; l'atomicité.
- **API** aux jetons réels : correction et défauts calculés par la base ; acceptation par la RPC, workflow
  relu ; refus du commercial et de la lectrice ; proposition incohérente refusée ; abandon, puis acceptation
  refusée ; revue sans consigne d'une suggestion sans révision.
- **Unitaires** : la lecture du flux, la traduction des défauts et des refus, les corrections et leurs retraits
  en cascade, le panneau.
- **E2E** à la souris et au clavier, contre le simulateur (l'en-tête est ajouté aux requêtes de la fonction par
  la preuve) : demander, relire, corriger, enregistrer, revoir, accepter — le workflow choisi dans la liste — ;
  abandonner ; le refus du commercial ; captures observées aux quatre paliers.
- **Seed** : une suggestion **en revue**, créée par l'administratrice au travers de la vraie fonction et du
  simulateur — le seul chemin réel en développement (`CLAUDE.md` §8) —, pour que l'écran ne s'ouvre pas vide.

## 13. Tranche T3 — suggérer dans un workflow ouvert (écrit le 2026-10-03, avant son code)

T3 livre le second parcours : un administrateur, depuis un workflow **existant** — qui porte peut-être des affaires
—, demande à l'IA de faire évoluer ses **étapes**, ses **transitions** ou ses **champs** ; il relit ce qui serait
**ajouté, modifié, retiré**, décide où vont les affaires d'une étape retirée, puis accepte ou abandonne. Arbitrage
du responsable (décision 617) : « Tout, avec remappage ». Les règles visuelles sont au `docs/DESIGN_SYSTEM.md` §5.53 ;
la décision est la 620 de `docs/JOURNAL.md`.

### 13.1 La proposition d'une modification : le format `version: 1`, la composition CIBLE entière

Une suggestion sur un workflow existant porte, comme une création, la **composition cible entière** au format du
§6.1 — et non une liste de différences : l'IA reçoit la composition vivante et rend celle qu'elle propose, que
l'administrateur relit et corrige avec l'aperçu de T2. **L'identité d'un objet est sa clé**, et aucun identifiant
n'atteint le modèle :

| Objet | Clé d'identité dans le workflow | Conservé | Nouveau | Retiré |
|---|---|---|---|---|
| étape | la clé de son nœud (unique par workflow) | la clé est une étape vivante | sinon | étape vivante absente |
| transition | le couple `de` → `vers` | le couple existe | sinon | couple vivant absent |
| champ | sa clé (unique par workflow) | la clé est un champ vivant **non archivé** | sinon | champ actif absent → **archivé**, jamais supprimé (§7 ter.13.4 du moteur) |
| règle | le couple champ × étape | le couple existe | sinon | couple vivant absent |
| exigence | transition × champ | existe | sinon | absente |

**Une seule clé s'ajoute au format, facultative** : `remappages`, tableau de `{ "de": clé d'étape retirée,
"vers": clé d'étape de la cible }` — où vont les affaires d'une étape retirée qui en porte. C'est la forme de
`step_overrides` (`CRM-078`, §7 ter.12.3), dite en clés. Une création n'en porte pas ; la forme l'admet vide.

**Ce que la cible ne change pas d'un objet conservé, elle le garde** : la surcharge de libellé, de probabilité et le
seuil d'ancienneté d'une étape, le libellé d'un nœud du catalogue, les champs déjà archivés. La position d'une étape
et d'un champ suit l'ordre de la proposition.

> **Révisé par `CRM-113`, le 2026-10-23 (§14.3).** La surcharge de libellé et de probabilité d'une étape conservée
> n'est plus gardée sans condition : la cible peut la poser ou la retirer, et ne la garde que si elle n'en dit rien.

**Le libellé d'une transition, dans une modification** (précisé le 2026-10-03, à l'écriture de T3.a). Une transition
vivante peut n'avoir aucun libellé propre — l'éditeur affiche alors celui de son étape d'arrivée. La composition
vivante la rend avec `"libelle": ""`, et, pour une modification, **un libellé vide vaut l'absence de libellé propre** :
il n'est pas un défaut, et l'acceptation pose un libellé `null`. Pour une création, `transition_sans_libelle` reste
un défaut (§12.1) : un workflow neuf n'a pas d'éditeur pour le compléter.

**Le nom du workflow** suit la cible : s'il diffère du nom vivant, l'acceptation renomme le workflow.

### 13.2 La composition vivante, rendue au format de la proposition

`public.proposition_du_workflow(p_workflow uuid) returns jsonb` — `stable`, `security invoker` : la composition
vivante au format du §6.1 — nom, étapes (par clé de nœud) dans l'ordre, transitions, champs actifs, règles,
exigences ; `noeuds` vide, puisque tout nœud d'une étape vivante est au catalogue. Elle sert trois fois : la fonction
`ia` l'envoie au modèle, l'écran en tire le différentiel, et l'acceptation compare la cible à elle.

`public.occupation_du_workflow(p_workflow uuid) returns jsonb` — `stable`, `security invoker` : `{clé d'étape :
nombre d'affaires}`, archivées et en corbeille comprises (règle du §7 ter.12.5 du moteur). Exhaustive pour un
administrateur (règle 2 de `app.resolve_access`) ; partielle pour un autre membre, qui ne peut de toute façon pas
accepter. **Le modèle reçoit ces nombres — et seulement eux** (§3) : il peut ainsi proposer les remappages.

### 13.3 Les défauts d'une modification (révision du §12.1)

`app.defauts_proposition_ia` reçoit le workflow ciblé (`null` pour une création). Les vingt-neuf codes du §12.1
valent tels quels, et cinq s'ajoutent, dans cet ordre, après les exigences :

| Code | `valeurs` | Ce qui est relevé |
|---|---|---|
| `type_non_modifiable` | `cle`, `type` | un champ conservé change de type — le type d'un champ existant ne se modifie pas (§5.15 de la charte) |
| `remappage_requis` | `cle`, `affaires` | une étape retirée porte des affaires et aucun remappage ne la couvre — **aucune destination n'est devinée** |
| `remappage_origine_inconnue` | `cle` | un remappage part d'une étape qui n'est pas retirée |
| `remappage_cible_absente` | `de`, `vers` | un remappage vise une étape absente de la cible |
| `remappage_en_double` | `cle` | deux remappages partent de la même étape |

Pour une modification, les étapes, champs et nœuds **vivants** sont connus de la base : `noeud_inconnu` et
`noeud_deja_au_catalogue` se jugent contre le catalogue comme pour une création.

### 13.4 Accepter une modification — l'algorithme de restauration de `CRM-078`

`public.accepter_suggestion_ia` accepte désormais les quatre portées. Pour une suggestion sur un workflow existant,
après les vérifications 1 à 3 et 5 à 7 du §12.3 (la 4 tombe), trois refus s'ajoutent, dans cet ordre :

| Ordre | Contrôle | Refus |
|---|---|---|
| 4 bis | le workflow ciblé est vivant (non archivé) | `P0001` « workflow archive » |
| 4 ter | son empreinte de composition est celle relevée à la création de la suggestion (`empreinte_initiale`) | `PT409` « workflow modifie » — la base a bougé depuis : la suggestion ne s'accepte plus |

Les effets, en une transaction :

1. **le point de retour** : la composition vivante est publiée en version (`publish_workflow_version`), sauf si la
   dernière version la photographie déjà — son empreinte est l'`empreinte_initiale` — : cette version **est** alors
   le point de retour, rien n'est republié. C'est la règle exacte de la restauration (§7 ter.13.5 du moteur) ;
2. les nœuds proposés entrent au catalogue (comme une création) ;
3. **la cible est traduite en document de composition** (§7 ter.2 du moteur) par `app.document_cible_ia` — un objet
   conservé garde son identifiant, un objet nouveau en reçoit un ; une étape nouvelle lit son nœud au catalogue par
   sa clé, unique dans l'espace —, et les remappages en `step_overrides`. Une affaire peut être remappée vers une
   étape nouvelle : le cœur pose les étapes qu'il crée avant de déplacer les affaires (INC-270, §7 ter.13.7 du
   moteur) ;
4. **ce document est appliqué par le cœur de la restauration** : affaires déplacées, étapes, transitions, champs
   (archivés et non supprimés), règles, exigences — `app.appliquer_composition`, extrait de
   `restore_workflow_version`, qui l'appelle désormais lui aussi ; **un seul algorithme pour les deux gestes** ;
4 bis. le workflow est renommé si la cible porte un autre nom ;
5. la suggestion passe `acceptee`, avec `version_retour_id` — le point de retour, qu'une restauration rend ensuite
   comme toute version.

Rendu : l'identifiant du workflow. Une violation que le contrôle n'aurait pas prévue annule tout.

**Après un `PT409`, la suggestion ne s'accepte plus** (précisé le 2026-10-03, à l'écriture de T3.c) : l'empreinte est
relevée à la CRÉATION, et ni une revue ni une correction ne la rafraîchissent — la version d'avant de ce tableau disait
« une revue est nécessaire », ce que la base n'a jamais fait. C'est le « refus si le workflow a changé » du découpage
(`docs/BACKLOG.md`, T3) : l'administrateur abandonne la suggestion et en demande une nouvelle, qui partira du workflow
tel qu'il est. L'écran le dit en toutes lettres (`docs/DESIGN_SYSTEM.md` §5.53).

### 13.5 La fonction `ia` (révision du §11.3)

`POST /ia/suggestions` accepte `portee` ∈ `etapes`, `transitions`, `champs` avec un `workflow_id` ; la portée sans
cible reste `400`. La génération envoie au modèle, en plus des règles : la composition vivante (§13.2), l'occupation
par étape, et la portée — « ne fais évoluer que les étapes », etc. — ; le modèle rend la cible entière. La portée
**oriente** le modèle ; elle ne restreint pas ce que l'administrateur peut corriger, et le différentiel montre tout
ce qui change.

**Le contrat précis de T3.b** (écrit le 2026-10-03, avant son code) :

- **Portée et cible** : `portee: "workflow"` sans `workflow_id` crée ; `etapes`, `transitions` ou `champs` avec un
  `workflow_id` (UUID) modifient. Toute autre combinaison — portée inconnue, portée ciblée sans cible, `workflow`
  avec une cible — rend `400` `demande_invalide` ; le code `portee_non_livree` de T1 disparaît.
- **Ordre des lectures, toutes avec le jeton de l'appelant** : la composition vivante
  (`rpc/proposition_du_workflow`) est lue AVANT la création ; `null` — workflow inexistant ou illisible — rend `404`
  `workflow_introuvable`, sans suggestion créée. Puis la création, que la base refuse à un non-administrateur
  (`403`). Puis l'occupation (`rpc/occupation_du_workflow`) et le catalogue.
- **Ce que le modèle reçoit pour une modification** : les règles de T1, des règles de modification — rendre la
  cible ENTIÈRE, garder la clé de ce qui est conservé, ne jamais changer le type d'un champ conservé, remapper
  chaque étape retirée qui porte des affaires ou laisser `remappages` vide —, le catalogue, la composition vivante
  et l'occupation en JSON, une phrase de portée, puis la demande. **Une revue d'une modification** reçoit le même
  contexte, relu au moment de la revue, avant la dernière révision, ses défauts et la consigne.
- **Le schéma d'une modification** est celui de T1 augmenté de `remappages`, **exigé** (un tableau, vide au
  besoin) : un petit modèle omet plus volontiers une clé facultative.
- **Mise en forme** : `remappages`, s'il est un tableau, est gardé, ses clés normalisées comme toutes les autres ;
  absent, il reste absent ; d'une autre forme, la sortie est une `reponse_invalide`.
- **Le simulateur** gagne le scénario `modification` (développement seul) : il relit la composition vivante dans
  les messages, retire la DEUXIÈME étape et tout ce qui la vise, ajoute l'étape « qualification-ia » (nouveau nœud
  « Qualification », ouverte, 30 %) après l'étape initiale, reliée à l'initiale et à l'étape qui suivait la
  retirée, et rend `remappages` vide : sur le seed, la relance porte des affaires, et `remappage_requis` attend le
  choix de l'administrateur.
- **Journal** : `generation_lancee` porte aussi la `portee` — jamais la demande ni la composition.

### 13.6 L'écran — le parcours

- **Entrée** : « Suggérer » (`Sparkles`), en tête des blocs étapes, transitions et champs du workflow ouvert ; elle
  ouvre le panneau de T2 en mode demande, la portée nommée — « Faire évoluer les étapes de « Cycle… » ».
- **Les suggestions en revue d'un workflow** sont listées dans sa colonne, au-dessus des étapes ; celles de création
  restent sous la liste des workflows.
- **Relire** : en tête, le **différentiel** — ajouté, modifié, retiré, par collection, en mots (§5.15 de la charte,
  comparaison de versions) ; puis l'aperçu modifiable de T2, sur la cible.
- **Les affaires des étapes retirées** : pour chaque étape retirée qui en porte, leur nombre et un `select` de
  destination parmi les étapes de la cible, ouvert sur « Aucune destination » — jamais présélectionné. Choisir
  écrit le remappage dans le brouillon ; « Enregistrer la correction » le persiste.
- **Accepter** : comme T2 — une correction non enregistrée l'est d'abord. Au succès, l'éditeur relit le workflow, le
  panneau se ferme, et l'annonce nomme le point de retour.

### 13.7 Preuves

- **pgTAP** : la proposition vivante ; l'occupation ; les cinq codes ; l'acceptation — chaque collection ajoutée,
  modifiée, retirée ; un champ archivé et non supprimé ; les affaires déplacées ; le point de retour publié une fois ;
  `PT409` si le workflow a bougé ; `restore_workflow_version` **inchangée** — ses suites existantes restent vertes.
- **API** : une modification du workflow du seed acceptée par la RPC, relue, puis **annulée par la restauration du
  point de retour** ; le refus du commercial ; le `PT409`.
- **Unitaires** : le différentiel, le remappage dans le brouillon, le panneau en mode modification.
- **E2E** : « Suggérer » depuis les étapes, le différentiel, une étape occupée retirée et remappée, acceptée, le
  graphe relu ; au clavier ; les quatre paliers ; captures observées.

## 14. `CRM-113` — le générateur connaît l'affaire et le catalogue (écrit le 2026-10-23, avant son code)

*Constat et arbitrages du responsable le 2026-10-23 (`docs/JOURNAL.md`, décision 646). Cette section révise les §6.1,
§12.1, §12.3, §12.5, §13.1 et §13.2 ; chaque révision y est signalée.*

### 14.1 Le constat

Le responsable a relevé deux défauts sur des suggestions réelles :

1. **Le générateur propose des champs que l'affaire porte déjà**, comme « montant ».
2. **Il déclare des nœuds nouveaux au lieu de réutiliser le nœud du catalogue** sous un libellé surchargé. Et le
   bouton « Utiliser le nœud du catalogue » perd le nom que la suggestion donnait à l'étape.

Les causes, relues dans le code le même jour :

- **Les règles envoyées au modèle ne nomment aucun champ natif** (`supabase/functions/ia/consignes.ts`, `REGLES`).
  La seule phrase sur les champs (« les informations à saisir sur une affaire ; […] un champ « money » a une
  « devise » ») conduit le modèle à déclarer un montant.
- **Aucun défaut ne relève un champ qui doublonne une colonne native** (§12.1). Un champ `montant` passe donc, et
  l'affaire porte deux montants.
- **Une étape du format `version: 1` ne porte que `noeud` et `initiale`** (§6.1). La base sait pourtant surcharger
  le libellé et la probabilité d'une étape (`workflow_steps.label_override`, `probability_override`), et
  l'éditeur manuel l'expose. Le seul moyen qu'a le modèle de nommer une étape est donc de déclarer un nœud.
- **`utiliserNoeudDuCatalogue`** (`webapp/src/lib/brouillon-ia.ts`) retire le nœud proposé. Son libellé et sa
  probabilité partent avec lui : l'étape n'a nulle part où les garder.

Le catalogue, lui, atteint bien le modèle : la fonction lit les nœuds non archivés de l'espace sous le jeton de
l'appelant.

### 14.2 Les arbitrages (décision 646)

| Question | Décision |
|---|---|
| Périmètre | **Les nœuds et les champs natifs, dans une seule unité** : surcharges d'étape dans le format, bouton qui les garde, règles qui font réutiliser le catalogue ; champs natifs nommés au modèle, avec un défaut en base pour un champ qui en doublonne un |
| Format | **Extension compatible de `version: 1`** : deux clés facultatives sur l'étape. Une révision déjà enregistrée reste valide |
| Connecteur MCP | **Non.** La génération par IA n'est pas exposée au connecteur (`docs/SPEC-mcp.md` §6.1) |
| Exiger un champ natif à une transition ou le rendre requis sur une étape | **Hors de cette unité** (§14.9) |

### 14.3 Le format : l'étape porte son libellé et sa probabilité (révision du §6.1)

```
"etapes": [ { "noeud": cle, "initiale": booléen, "label": texte | null, "probability": 0–100 | null } ]
```

`label` est le **nom affiché** de l'étape ; `probability`, sa **probabilité effective**. Les deux clés sont
facultatives dans la forme. Le « nœud de l'étape » désigne le nœud proposé de même clé s'il existe, sinon le nœud
du catalogue.

**Règle d'écriture**, la même à la création et à la modification :

| Valeur proposée | Effet sur `label_override` (resp. `probability_override`) |
|---|---|
| un texte (resp. un nombre) **différent** du libellé (resp. de la probabilité par défaut) du nœud de l'étape | la surcharge vaut cette valeur — sauf pour une **étape conservée** dont la surcharge vivante n'en diffère que par la casse : elle est gardée telle quelle |
| un texte (resp. un nombre) **égal** à celui du nœud | aucune surcharge : `null` |
| clé absente, `null` ou texte blanc — **étape nouvelle** | aucune surcharge : `null` |
| clé absente, `null` ou texte blanc — **étape conservée** (§13.1) | la surcharge vivante est **gardée** |

Les textes sont comparés sans leurs espaces de bord et **sans tenir compte de la casse** ; les nombres, en valeur.
Une différence de casse seule n'est jamais un changement (décision 679).

> **Révisé le 2026-10-24 par le responsable (décision 679), qui renverse la lecture de la décision 677.** La décision
> 677 comparait les libellés casse comprise : un libellé qui ne différait que par la casse surchargeait. Le responsable
> l'a refusé : « juste changer la casse ne peut pas suffire à faire une nouvelle entrée ». La comparaison ignore donc
> la casse, ici comme dans le différentiel de l'écran et dans « Utiliser le nœud du catalogue » (§14.7). La règle vit
> en un seul endroit, `app.ai_step_overrides`, appelée par les deux acceptations. Le seul moyen de
retirer une surcharge est donc de proposer le libellé ou la probabilité du nœud. Un modèle qui omet ou annule la
clé ne retire rien. C'est voulu : un petit modèle omet ou annule plus volontiers qu'il ne recopie.

**Ce que la base vérifie** :

- **La forme** (trigger de révision, §12.1) : `label` est `null` ou un texte, et `probability` est `null` ou un
  nombre. Sinon, `22023` « proposition mal formée ».
- **Un défaut s'ajoute**, `step_probability_invalid` (`key`) : une probabilité d'étape non nulle hors de 0 à 100.
  Il est rendu après `etape_initiale`.

> **Révisé par `CRM-113` T1, le 2026-10-24 (décision 677).** Cette section nommait en français les trois objets
> nouveaux de l'unité : `probabilite_etape_invalide`, `champ_natif` (valeur `natif`) et `app.champs_natifs_reserves()`
> rendant `(cle, natif)`. Elle a été écrite la veille de la règle des noms (`docs/DAT.md` §12 bis, décision 658), qui
> veut en anglais tout objet **nouveau** stocké ou exposé. Ils deviennent `step_probability_invalid`, `native_field`
> (valeur `native`) et `app.reserved_native_fields()` rendant `(key, native_field)`. Restent en français, parce qu'ils
> appartiennent à un contrat existant que le lot 4 d'INC-286 migrera d'un bloc : les clés `libelle` et `probabilite` du
> format `version: 1`, qui nomment la même notion que sur un nœud, et la clé `cle` de l'enveloppe `valeurs`, commune
> aux trente-quatre codes existants.
>
> **Révisé le 2026-10-24 par le responsable (décision 679) : « tout anglais comme la consigne, et l'application
> traduit à l'affichage ».** Tout ce que `CRM-113` introduit est en anglais, y compris ce qui étend un contrat
> existant : les clés de l'étape deviennent `label` et `probability`, et l'enveloppe des deux codes nouveaux devient
> `{key}` et `{key, native}`. Restent inchangées les clés qui existaient avant l'unité : `noeud`, `initiale`, le
> `libelle` et la `probabilite` d'un nœud, et la clé `cle` des trente-quatre codes existants. Le lot d'INC-286 les
> migrera.

### 14.4 La composition vivante rend les noms effectifs (révision du §13.2)

`public.proposition_du_workflow` rend, pour chaque étape, `label` (la surcharge, sinon le libellé du nœud) et
`probability` (la surcharge, sinon la probabilité par défaut du nœud). Le modèle voit donc l'étape telle que
l'écran la montre. Il garde un nom surchargé en le recopiant, et la règle du §14.3 ne réécrit rien.

**Le différentiel de l'écran** (§13.6) compte comme **modifiée** une étape conservée dont le libellé (casse ignorée)
ou la probabilité effective change.

**L'acceptation** applique la règle du §14.3 :

- pour une création : étape 3 du §12.3 ;
- pour une modification : dans `app.document_cible_ia` (§13.4), à la place de la conservation inconditionnelle du
  §13.1.

Le seuil d'ancienneté (`stale_after_days`) reste hors du format et suit le §13.1.

### 14.5 Les champs natifs de l'affaire

**Ce que le modèle apprend** (une règle ajoutée à `REGLES`) : toute affaire porte déjà, sans champ à déclarer :

- son titre et sa description ;
- son responsable ;
- son montant et sa devise ;
- sa probabilité ;
- sa prochaine action et son échéance ;
- ses contacts et son organisation ;
- ses coûts, ses recettes et son temps ;
- ses commentaires et ses e-mails.

**Il ne déclare jamais de champ pour ces informations.** Une règle ou une exigence ne vise qu'un champ déclaré : un
champ natif ne s'exige pas ici, et il ne crée pas de champ pour le contourner. Cette liste est une donnée statique
du produit, et non une donnée du CRM : le §3 reste tenu.

**Le défaut `native_field`** (`key`, `native`) est rendu après `champ_en_double`. Il relève un champ **nouveau** dans
l'un de ces deux cas :

- sa clé appartient à la liste réservée ;
- son libellé appartient à la liste réservée, une fois mis à la forme des clés (dérivation des choix, §12.3).

Pour une modification, un champ vivant conservé n'est **jamais** relevé : un workflow existant peut déjà en porter un,
et cette unité n'y touche pas.

La liste réservée vit **en un seul endroit**, `app.reserved_native_fields()`. Elle rend `(key, native_field)` et se révise
par migration. Sa première version :

| `native_field` | Clés réservées (`key`) |
|---|---|
| `title` | `titre`, `title`, `nom`, `nom-affaire`, `intitule` |
| `description` | `description` |
| `owner` | `responsable`, `owner`, `proprietaire` |
| `amount` | `montant`, `amount`, `montant-affaire`, `valeur`, `valeur-affaire`, `montant-estime` |
| `currency` | `devise`, `currency`, `monnaie` |
| `probability` | `probabilite`, `probability`, `probabilite-de-gain` |
| `next_action` | `prochaine-action`, `next-action` |
| `next_action_at` | `echeance`, `date-prochaine-action`, `next-action-at` |
| `contacts` | `contact`, `contacts`, `contact-principal`, `interlocuteur` |
| `organization` | `organisation`, `organization`, `societe`, `entreprise`, `client` |

La comparaison est **exacte** : `montant-ht` ou `valeur-a-vie` passent. Un défaut bloque l'acceptation comme les
autres (§12.3, contrôle 7). L'administrateur retire ou renomme le champ, ou le fait revoir : les défauts sont
transmis au modèle (§12.6). L'écran traduit `native` par une clé de traduction : « le montant », « le responsable »…

### 14.6 La fonction `ia`

- **Règles** (`REGLES`), deux ajouts :
  - pour une étape dont le **rôle** existe au catalogue, viser ce nœud et mettre le nom voulu dans le `label` de
    l'étape ; ne déclarer un nœud que si aucun nœud du catalogue ne joue ce rôle ;
  - les champs natifs du §14.5.
- **Le catalogue envoyé** porte aussi la probabilité par défaut de chaque nœud : `- cle — libelle (nature, 30 %)`.
  Le modèle peut ainsi ne surcharger que ce qui diffère.
- **Le schéma de sortie structurée** exige `label` et `probability` sur chaque étape, `null` permis, pour la
  raison écrite au §13.5 à propos de `remappages`.
- **La mise en forme** (`proposition.ts`) garde `label` (texte sans ses espaces de bord, ou `null`) et `probability`
  (nombre ou `null`). Toute autre forme est une `reponse_invalide`, comme pour `remappages`.
- **Le simulateur** gagne le scénario `catalogue` (développement seul). Il rend une création qui :
  - vise un nœud du catalogue du seed sous un libellé surchargé ;
  - redéclare un nœud du catalogue sous sa propre clé avec un autre libellé, ce qui provoque
    `noeud_deja_au_catalogue` ;
  - déclare un champ `montant` de type `money`, ce qui provoque `native_field`.

### 14.7 L'écran (révision du §12.5 ; règles visuelles : `docs/DESIGN_SYSTEM.md` §5.52, révisé avant le code)

- **Le nom d'une étape** dans l'aperçu est son `label` s'il est renseigné, sinon celui de son nœud.
- **Corriger à la main** gagne, pour **toute** étape, son libellé et sa probabilité. Un libellé vidé revient à celui
  du nœud.
- **« Utiliser le nœud du catalogue »** retire le nœud proposé, comme avant, mais reporte sur l'étape :
  - son libellé, s'il diffère de celui du nœud du catalogue autrement que par la casse ;
  - sa probabilité, si elle diffère de la probabilité par défaut du catalogue.

  L'annonce dit que le nom est gardé. L'écran lit à cette fin la probabilité par défaut du catalogue
  (`lireCatalogueActif`).
- **Le défaut `native_field`** est rendu en tête de l'aperçu, traduit (« Le champ « montant » reprend le montant,
  déjà porté par l'affaire : retirez-le ou renommez-le. »).

### 14.8 Preuves

- **pgTAP** :
  - la forme : `label` et `probability` mal typés refusés ;
  - les défauts `step_probability_invalid` et `native_field` : par la clé, par le libellé normalisé, une clé voisine
    qui passe, un champ vivant conservé non relevé ;
  - `app.reserved_native_fields()` ;
  - l'acceptation d'une création : surcharge posée, égalité qui rend `null` ;
  - l'acceptation d'une modification : clé absente qui garde, valeur différente qui pose, égalité qui retire ;
  - la casse (décision 679) : un libellé égal au nœud à la casse près ne surcharge pas, et une surcharge vivante qui
    n'en diffère que par la casse est gardée ;
  - `proposition_du_workflow` qui rend les noms effectifs.
- **API, aux jetons réels** :
  - une correction portant un libellé d'étape, acceptée, puis `workflow_steps.label_override` relu ;
  - une suggestion du scénario `catalogue` : ses deux défauts écrits par la base.
- **Unitaires** :
  - les règles : liste native présente, consigne de réutilisation, probabilité au catalogue ;
  - le schéma et la mise en forme ;
  - `utiliserNoeudDuCatalogue`, qui reporte le libellé et la probabilité, ou rien quand ils sont égaux ;
  - le différentiel ;
  - le panneau.
- **E2E, à la souris et au clavier**, contre le simulateur. Le parcours : générer avec le scénario `catalogue`, voir
  les deux défauts, utiliser le nœud du catalogue en gardant le nom, retirer `montant`, accepter. L'éditeur montre
  ensuite l'étape sous son nom surchargé. Captures observées aux quatre paliers.
- **Contrôle facultatif contre le modèle réel** (§8) : sur le catalogue du seed, mesurer si `gemma4:e2b` vise les
  nœuds existants et cesse de déclarer un montant. C'est une mesure consignée au journal, jamais une campagne.
- **Seed** : une suggestion en revue créée par le scénario `catalogue`, au travers de la vraie fonction (§12.8).

### 14.9 Ce que cette unité ne fait pas

- **Exiger un champ natif** à une transition, ou le rendre requis sur une étape. `workflow_transition_required_fields`
  et les règles ne visent que `form_fields`. Le rendre possible toucherait le modèle de données, `move_card` et
  l'éditeur ; c'est écarté par la décision 646 et reste une unité possible.
- **Toucher les champs qui doublonnent déjà une colonne native** dans des workflows existants.
- **Le seuil d'ancienneté** d'une étape dans le format.
- **Le connecteur MCP** (§14.2).
- **Les champs communs d'espace** et le passage de colonnes natives au rattachement, qu'étudient `CRM-111` et
  `CRM-112` (`docs/SPEC-rattachements.md`). La liste du §14.5 décrit ce que porte **l'affaire**, à quelque niveau que
  la base le range ; ces unités la réviseront si elles changent ce que l'affaire porte.

### 14.10 Découpage

| Tranche | Contenu |
|---|---|
| **T1** | Base : une migration (`0102`) — forme, `step_probability_invalid`, `native_field` et `app.reserved_native_fields()`, acceptation (création et `app.document_cible_ia`), `proposition_du_workflow` ; pgTAP ; `docs/SCHEMA.md` ; contrat de déploiement |
| **T2** | Fonction `ia` : règles, catalogue avec probabilité, schéma, mise en forme, scénario `catalogue` du simulateur ; unitaires, API |
| **T3** | Écran : `docs/DESIGN_SYSTEM.md` §5.52 révisé avant le code ; nom et probabilité d'étape éditables, bouton qui garde le nom, différentiel, traductions ; unitaires, E2E, captures, manuel, seed |
| **T4** | Livraison, sur instruction du responsable : migration en fenêtre, fonction `ia` redéployée, webapp reconstruite ; constat. Le responsable s'en charge (décision 679) |
| **T5** | Révision de la décision 679, avant toute livraison : clés `label` et `probability`, enveloppe `{key}` des codes nouveaux, comparaison des libellés sans la casse — migration `0103` (`0102` appliquée en développement n'est pas modifiée, `docs/DAT.md` §3.2 bis), fonction `ia`, simulateur, écran, seed, preuves de T1 à T3 |

### 14.11 Les champs de l'affaire de l'espace — `CRM-112` T7 (écrit le 2026-11-05, avant son code ; décision 851)

*Révision du §14.5 et du §14.6 pour `CRM-112` T7 (`docs/SPEC-champs-communs.md` §12).* Un workspace peut déclarer des
**champs de l'affaire** (`card_common_fields`), portés par toute affaire de l'espace quel que soit son channel. Le
générateur ne doit pas en proposer de doublon dans le formulaire d'un workflow, exactement comme pour les informations
natives du §14.5.

**Arbitrages du responsable (décision 851)** :
- **Connecteur MCP : non.** La génération par IA n'est pas exposée dans le connecteur (`CRM-113`) ; aucune famille n'est
  concernée.
- **Un défaut bloquant dédié**, `common_field`, plutôt que `native_field` réemployé ou une consigne seule.
- **Seuls les champs actifs comptent** : un champ de l'affaire archivé ne relève rien, ni dans la consigne ni dans le
  défaut — comme la liste déjà envoyée au modèle pour `exigences_communes` (`CRM-112` T2.d.1).

**Ce que le modèle apprend.** La liste des champs communs de l'espace lui est déjà envoyée (`CRM-112` T2.d.1 : clé,
libellé, type ; non archivés ; lus sous les droits de l'appelant ; une configuration, jamais une valeur, §3). Le bloc
gagne une consigne : *toute affaire de l'espace porte déjà ces champs ; ne déclare jamais dans « champs » un champ pour
l'une de ces informations ; pour en exiger un à une transition, utilise « exigences_communes »*. Sans champ commun, ni la
liste ni la consigne ne sont envoyées, comme aujourd'hui.

**Le défaut `common_field`** (`key`, `common_key`, `common_label`), rendu par `app.defauts_proposition_ia` juste après
`native_field`, au chemin `champs[i]`. Il relève un champ **nouveau** de la proposition — c'est-à-dire non vivant dans le
workflow ciblé, comme pour `native_field` — lorsqu'un champ de l'affaire **non archivé de l'espace de la suggestion**
vérifie l'une de ces égalités, toutes **exactes** :
- la clé du champ proposé est la clé du champ commun ;
- le libellé du champ proposé, mis à la forme des clés (`app.cle_de_libelle_ia`), est la clé du champ commun ;
- la clé ou le libellé mis à la forme des clés du champ proposé est le libellé du champ commun mis à la forme des clés.

Si plusieurs champs communs répondent, le premier dans l'ordre `position`, puis `key`, est nommé. `common_label` est le
libellé du champ commun : l'écran en a besoin pour le nommer, et c'est une configuration, pas une valeur. Un champ
déclenche `native_field` et `common_field` à la fois s'il répond aux deux règles. Le défaut **bloque l'acceptation**
comme les autres (§12.3, contrôle 7), sur le même chemin que `native_field` : l'administrateur retire ou renomme le
champ, ou le fait revoir, et les défauts sont transmis au modèle (§12.6). Un champ vivant conservé d'un workflow existant
n'est **jamais** relevé, même si un champ commun de même clé est né après lui.

**La base.** Une migration reprend `app.defauts_proposition_ia` à l'identique de sa définition en base
(`pg_get_functiondef`), avec ce seul ajout. Son numéro est pris à l'écriture, après synchronisation. Rien d'autre ne
change, et les révisions déjà enregistrées gardent leurs défauts écrits. Il y a un retour arrière : reprendre la
définition précédente.

**L'écran** (`docs/DESIGN_SYSTEM.md` §5.52 bis, relu en entier avant le code). Une traduction s'ajoute :
`ia.defaut.common_field` — « Le champ « {key} » reprend le champ de l'affaire « {common_label} », déjà porté par toute
affaire de l'espace : retirez-le ou renommez-le. » Elle est rendue comme celle de `native_field`, dans la liste des
défauts, et l'acceptation reste fermée.

**Le simulateur** gagne le scénario `champ_commun` (développement seul). Il rend une création valide à un champ près :
`siret`, de type `text`, au libellé « SIRET ». Cela provoque `common_field` dans un espace qui déclare le champ de
l'affaire `siret` : le seed le fait (`CRM-112` T8, `docs/SPEC-champs-communs.md` §13), et les preuves posent le leur.

**Preuves** :
- pgTAP : clé égale, libellé égal à la clé, clé égale au libellé du champ commun ; un champ archivé ou d'un autre espace
  ne relève rien ; un champ vivant conservé n'est pas relevé ; l'acceptation est refusée tant que le défaut demeure ;
- unitaires : la consigne de la fonction `ia` (présente avec la liste, absente sans elle), la traduction de l'écran ;
- API, aux jetons réels contre le simulateur : le scénario `champ_commun` rend `common_field`, écrit par la base ;
- E2E à la souris et au clavier : le défaut nommé et l'acceptation fermée, avec des captures aux quatre paliers ;
- le manuel, au chapitre du générateur ;
- le seed : une suggestion du scénario `champ_commun` en revue, passée par la vraie fonction. Elle entre avec le champ
  `siret` du seed, en T8.

## 15. `CRM-141` — les pastilles d'un mail : ce que le modèle reçoit, ce qu'on croit de sa réponse (écrit le 2026-11-11, avant son code)

*Décisions 883, 923, 924 et 926.* La file, les droits et l'écran : `docs/SPEC-mail-subsystem.md` §31. Ce paragraphe dit
ce que la fonction `ia` envoie au modèle pour un mail, et ce qu'elle accepte en retour.

### 15.1 Un changement de ce qui sort vers le modèle — voulu, et borné

Le §3 disait : « **jamais** une affaire, un contact, un message ». **`CRM-141` l'ouvre, sur la demande du responsable**
(décision 883) : le contenu d'un mail **reçu** est désormais envoyé au serveur Ollama de LeLabs, pour cette seule
évaluation. Le reste du §3 vaut toujours pour l'assistant de conception.

**Ce qui est envoyé pour un mail, et rien d'autre** (décision 923) :
- l'**objet** ;
- l'**adresse et le nom de l'expéditeur** ;
- le **début du texte** du mail, **tronqué à 2 000 caractères** : `body_text` ; à défaut, le texte tiré de `body_html`
  (balises retirées, entités décodées, blancs resserrés) ;
- la **liste des pastilles actives** de l'espace — pour chacune, une clé courte de la demande (`p1`, `p2`…), son nom et
  son descriptif.

**Jamais** : une pièce jointe, ni son nom ; les destinataires ; l'affaire où le mail est classé ; un autre message du fil ;
un identifiant de la base. Les journaux de la fonction portent la durée, les jetons, le nombre de pastilles rendues et de
clés rejetées — **jamais** un objet, une adresse, un texte ni une pastille (`CLAUDE.md` §20).

### 15.2 La demande

`POST /api/chat`, `stream` désactivé, **température 0**, sortie structurée par schéma JSON :
`{ "pastilles": [ clé, … ] }`, où chaque clé est une **énumération** des clés de la demande, sans doublon, et le tableau
peut être vide. La consigne dit au modèle de n'attribuer une pastille que si son descriptif correspond au mail, d'en
attribuer plusieurs si plusieurs correspondent, et aucune sinon. **Une évaluation est bornée à 30 s.**

### 15.3 La sortie n'est jamais crue

Comme au §2 : la forme est vérifiée avant tout usage.
- Un JSON hors schéma, ou illisible : échec `reponse_invalide`.
- **Une clé inconnue est rejetée** — elle n'est pas devinée ni rapprochée d'une autre — et comptée dans le journal ; les
  clés connues de la même réponse sont gardées.
- Les doublons tombent.
- Les clés gardées sont traduites en identifiants de pastilles **par la fonction**, puis la base les **restreint encore**
  aux pastilles actives de l'espace du message (`docs/SPEC-mail-subsystem.md` §31.5) : deux contrôles, comme pour
  l'assistant de conception.

### 15.4 La route, et le mode dégradé

`POST /ia/pastilles/evaluer` — appelée par `pg_cron` sur le réseau interne, avec le secret que
`public.verify_label_dispatch` fait vérifier ; sans lui, `401`. Elle ne sert **aucun** navigateur : l'écran demande une
réévaluation par `public.request_label_evaluation`, et la passe suivante s'en charge.

| Situation | Ce que fait la passe |
|---|---|
| Clé absente (`cle_absente`) | rien n'est pris ; `200` `{evalues: 0, raison: "cle_absente"}` ; les messages restent `pending` |
| Serveur injoignable ou clé refusée, avant la première évaluation | idem, `raison` `serveur_injoignable` ou `cle_refusee` |
| Délai dépassé, réponse invalide, panne en cours de passe | l'échec est écrit sur le message (`last_error`), l'espacement s'applique, la passe s'arrête là |
| Réussite | la passe continue tant que son budget de 100 s n'est pas épuisé |

La réponse de la route ne porte que des comptes. Aucune nouvelle tentative dans la passe : l'espacement de la base s'en
charge.

*Précisé à l'écriture du code (T2)* : la route est aussi atteignable derrière Kong (`/functions/v1/ia/pastilles/evaluer`),
comme toute fonction ; le secret y est exigé de même, et une preuve le mesure. La température devient un paramètre du
client Ollama — 0 ici, 0,2 inchangé pour l'assistant de conception.

### 15.5 Le simulateur

Deux scénarios s'ajoutent au §11.6, atteints comme les autres par `x-ia-simulateur` et `IA_SIMULATEUR_HOST` (le
développement seul) :
- **`pastilles`** — déterministe : le simulateur lit dans la demande la liste des pastilles et le texte du mail, et rend
  la clé de chaque pastille dont le **nom** apparaît dans l'objet ou le texte (sans accents ni casse), plus une clé
  **inconnue** (`p99`) que la fonction doit rejeter ;
- **`panne`** — `500` à chaque appel, pour l'espacement des échecs et l'état `failed`.

### 15.6 Preuves

Unitaires de la fonction : la demande construite (troncature, texte tiré du HTML, aucune pièce jointe, aucun
destinataire), le contrôle de la sortie (clé inconnue rejetée et comptée, doublons, JSON hors schéma), la borne de 30 s
et le budget de 100 s par bornes injectées, le secret exigé, le journal sans contenu, l'en-tête du simulateur ignoré sans
`IA_SIMULATEUR_HOST`. Intégration : la passe entière contre le simulateur sur la vraie base ; puis contre le vrai serveur
quand il est joignable, sur un message de démonstration (`CLAUDE.md` §15).

## 16. `CRM-163` — la passe des pastilles ne bloque plus l'assistant (écrit le 2026-11-21, avant son code)

`docs/BACKLOG.md` « CRM-163 » ; décision 973. **Connecteur MCP : non** (décision 973) — correctif interne de la fonction `ia`.

### 16.1 Mesuré d'abord : le runtime ne sert qu'un worker à la fois PAR RÉPERTOIRE de fonction

Un banc jetable — la même image `edge-runtime:v1.74.2`, un service principal qui crée ses workers comme `main`, une
fonction qui dort 15 s — mesure, le 2026-11-21 :

| Politique | Un 2ᵉ appel à la MÊME fonction pendant le 1ᵉʳ | Un appel à une AUTRE fonction |
|---|---|---|
| `oneshot` (la nôtre) | **502 à 10,0 s** : « InvalidWorkerCreation: worker did not respond in time » | 200 aussitôt |
| `oneshot --max-parallelism 4` | 502 à 10,0 s — le réglage est sans effet en `oneshot` | 200 aussitôt |
| `per_request` | 200 aussitôt | 200 aussitôt |

Les 10 s sont le `--request-wait-timeout` par défaut du runtime : un appel attend un worker libre de SON répertoire, puis
échoue. **Un répertoire distinct qui importe le même code** (`_voie/index.ts` → `../lent/index.ts`) tourne à côté, sans
une ligne de journal. `per_request` est écarté : la décision 286 l'a rejeté pour le bruit qu'il écrit sous concurrence.

### 16.2 La passe a sa propre voie

- **Un répertoire `supabase/functions/_ia-pastilles/`**, dont l'`index.ts` sert la même fonction que `ia/index.ts`, en
  important ses modules (`../ia/dependances.ts`, `../ia/handler.ts`). Le runtime le compte à part : la passe n'occupe plus
  le worker de l'assistant.
- **`main` y envoie la seule route de la passe** : une requête dont le nom de fonction est `ia` et le deuxième segment
  `pastilles` est servie depuis `_ia-pastilles`, avec **l'environnement et la borne de `ia`** (les `OLLAMA_*`, le
  simulateur, 150 s). L'adresse ne change pas : `pg_cron` appelle toujours `http://functions:9000/ia/pastilles/evaluer`,
  et Kong `/functions/v1/ia/pastilles/evaluer`. Le journal de `main` dit `function: "ia"`, et `voie: "_ia-pastilles"`
  (*précisé au code*, le nom du répertoire).
- **Le répertoire n'est pas une fonction publique** : son nom commence par `_`, que le routeur refuse (`404`) ; seul le
  routage interne de `main` y mène.

### 16.3 Une passe à la fois : le bail de la passe

Deux passes ne se chevauchent plus. Elles ne le pouvaient pas sur un même répertoire, mais la seconde attendait 10 s puis
échouait (`edge_request_failed`) : c'est ce que le rattrapage de production produisait à chaque minute.

- **`app.label_pass_lease`** — une ligne unique (`id boolean primary key default true check (id)`, `leased_until
  timestamptz`), aucun privilège client.
- **`app.pastilles_reveiller()`** prend le bail avant d'appeler : `leased_until = now() + 160 s` si le bail est libre ou
  échu ; **sinon il rend nul sans appeler** — une passe est en cours. 160 s couvrent la borne de 150 s du worker et ses
  10 s d'attente.
- **`public.release_label_pass()`** — clé de service seule ; la route de la passe l'appelle **à la fin de chaque passe**,
  quelle qu'en soit l'issue (`finally`), y compris quand rien n'est pris (clé absente, serveur injoignable). Une passe
  interrompue laisse le bail échoir.
- Une passe appelée directement — une preuve, sans le bail — reste possible ; le bail ne garde que la cadence.

### 16.4 Ce qui ne change pas

Le budget de 100 s d'une passe, la borne de 30 s d'une évaluation, la cadence d'une minute, la file, les écrans. **Rien de
ce que voit l'utilisateur ne change**, sinon que l'assistant répond pendant une passe, et que la passe suivante part dès la
fin de la précédente au lieu d'échouer.

### 16.5 Hors du périmètre, constaté

Deux générations de l'assistant lancées en même temps — deux administrateurs, chacun jusqu'à 120 s — restent sur le même
répertoire `ia` : la seconde attend 10 s puis échoue. Une génération ne bloque pas la passe, qui a sa voie. Ce cas
n'appartient pas à `CRM-163`, qui le dit au responsable.

### 16.6 Preuves

- **Rouge avant, vert après** — API, `e2e/api/ia-pastilles-concurrence.spec.ts` : une passe longue (scénario
  `pastilles_lentes` du simulateur, quelques secondes par évaluation, sur des mails posés par la preuve), puis, pendant
  elle, `GET /functions/v1/ia/etat` rend `200` en moins de 5 s. Avant le correctif : `502` à 10 s.
- **Le bail** — pgTAP : `pastilles_reveiller` prend le bail et appelle ; un second réveil rend nul et n'appelle pas ;
  libéré, il appelle de nouveau ; échu, de même ; `release_label_pass` refusé à `authenticated`.
- **La voie** — unitaires de `main` : la route de la passe est servie depuis `_ia-pastilles` avec l'environnement et la
  borne de `ia` ; toute autre route de `ia` depuis `ia` ; `_ia-pastilles` refusé comme nom de fonction.
- **La libération** — unitaires de la fonction : `release_label_pass` est appelée après une passe réussie, en échec, et
  sans clé.
- **Le simulateur** : `pastilles_lentes` — la réponse du scénario `pastilles`, après une attente ; le développement seul.

*Précisé au code* (2026-11-21) :
- **la preuve rouge, puis verte** : la passe est rendue longue par le vrai chemin — le scénario que lit le réveil passe, le
  temps de la preuve, à `pastilles_lentes` (4 s par évaluation, cinq mails), et `app.pastilles_reveiller` est appelée comme
  `pg_cron` l'appelle, après que le bail est libre. Avant le correctif : `GET /ia/etat` rend `502` en 10 009 ms ; après :
  `200` aussitôt, pendant une passe de 20,1 s, et le réveil suivant rend nul. Le scénario doit aussi figurer dans la liste
  que la fonction admet (`SCENARIOS_SIMULATEUR`) : sans lui, l'en-tête est ignoré et la passe vise le serveur réel ;
- **un réveil manqué garde le bail** : si `functions` ne répond pas (un redémarrage), `pg_net` échoue, et le bail échoit
  après 160 s, comme pour une passe interrompue — mesuré en développement ;
- `scripts/verify-functions.sh` compte 24 tests unitaires du service principal, et les journaux du runtime restent sans
  avertissement avec la voie séparée.

## 17. `CRM-166` — l'assistant de l'inbox : un plan d'actions que l'on accepte ou refuse (écrit le 2026-11-25, avant son code)

*Décisions 994 et 997.* L'écran et l'application des actions : `docs/SPEC-mail-subsystem.md` §36 ; la bulle : `docs/DESIGN_SYSTEM.md`
§5.116. Ce chapitre dit ce que la fonction `ia` lit, envoie au modèle, accepte en retour et rend à l'écran. **Connecteur MCP : non**
(décision 994 : un assistant branché par le connecteur a déjà les outils de la messagerie et juge lui-même) ; question 2 : sans objet.

### 17.1 Le principe

L'assistant de l'inbox **ne fait rien**. Il lit les fils que la personne a sélectionnés et une demande écrite, et rend un **plan** — par
fil, des actions proposées, chacune avec son motif — que l'écran fait accepter ou refuser. Le §2 vaut sans changement : l'IA suggère,
la base décide. Chaque action acceptée passe par le geste de la page, sous le jeton de la personne (`docs/SPEC-mail-subsystem.md`
§36.3) ; **la fonction `ia` n'écrit rien dans la messagerie**.

### 17.2 L'unité est le fil, et la demande se fait par lots

- Une ligne de la liste de l'inbox est un **fil** (`docs/SPEC-mail-subsystem.md` §32.2) ; la sélection de `CRM-156` désigne des fils, et le
  plan porte sur des fils. **Au plus 50 fils** par demande (décision 994) : au-delà, l'écran ne part pas et dit le nombre.
- La fonction ne reçoit que **5 fils à la fois** (`LOT_FILS`) : l'écran enchaîne les lots dans l'ordre de la liste. **Mesuré** (§3) : le modèle
  produit une vingtaine de jetons par seconde (668 jetons en 32,5 s) ; un lot de 5 fils rend 400 à 800 jetons, soit 20 à 40 s — sous les
  60 s de Kong entre deux lectures et sous la borne de 150 s du worker (§11.1) ; 50 fils d'un seul tenant ne tiendraient ni l'une ni
  l'autre, ni les 36 864 jetons de contexte avec 2 000 caractères par mail. Le plan se construit donc **au fil de l'eau**, et la personne
  peut agir sur les premiers lots pendant que les suivants se génèrent.
- Chaque lot est **indépendant** : un lot en échec n'invalide pas les autres, et l'écran propose de le relancer seul.

### 17.3 Ce qui part au modèle (révision du §3 et du §15.1)

*Le §15.1 ouvre le contenu d'un mail reçu à la seule évaluation des pastilles ; ce paragraphe l'ouvre aussi à ce plan, et à lui seul.*

Pour **chaque fil du lot** : le **message reçu le plus récent** du fil (à défaut, le plus récent) — son **objet**, l'**adresse et le nom de
l'expéditeur**, sa **date de réception** et les **2 000 premiers caractères de son texte** (`texteDuMail`, §15.1). Pour **la demande** :
- la **demande écrite** de la personne (1 000 caractères au plus) ;
- les **pastilles actives** de l'espace : clé courte `p1`…, nom, descriptif (§15.1) ;
- les **affaires où l'on peut classer** : clé `a1`…, titre — les **100 affaires les plus récemment modifiées** de l'espace que la personne
  lit, hors corbeille ;
- les **membres à qui l'on peut transférer** : clé `u1`…, nom complet — l'espace entier hors la personne elle-même ;
- les **durées de sommeil** : l'énumération fixe `demain`, `semaine_prochaine`, `mois_prochain`.

**Jamais** : une pièce jointe ni son nom, les destinataires, un autre message du fil, un contact, une valeur de champ, un identifiant de
la base. Les journaux portent la durée, les jetons, le nombre de fils, d'actions rendues et d'actions rejetées — **jamais** une demande, un
objet, une adresse, un texte, un titre d'affaire ni un nom de membre (`CLAUDE.md` §20).

**Le contenu est lu par la fonction, avec le jeton de la personne, jamais reçu de l'écran** : l'écran envoie des clés de fil ; la base ne
rend que ce que la personne voit (`public.inbox_assistant_messages`, §17.6) ; un fil qu'elle ne voit pas est écarté, compté, et dit.

### 17.4 La demande et la sortie structurée

`POST /api/chat`, `stream` désactivé, **température 0**, sortie par schéma JSON :

```
{ "plans": [ { "fil": <f1…f5>, "actions": [ { "action": <énumération>, "cible": <clé ou "">, "motif": <texte, 200 car. au plus> } ] } ] }
```

`actions` porte **4 éléments au plus** ; un fil sans action n'y figure pas. `fil` et `cible` sont des **énumérations** des clés de la
demande. Les actions possibles, **toutes celles de la page** (décision 994), et le geste que l'écran emploie pour chacune :

| `action` | `cible` | Geste de la page (`inbox_bulk_apply`, `p_action`) | À confirmation |
|---|---|---|---|
| `pose_pastille` / `retire_pastille` | une pastille `pN` | `set_label` (posée / retirée) | non |
| `classe` | une affaire `aN` | `classify` | non |
| `declasse` | — | `unclassify` | non |
| `sommeil` | une durée | `snooze` (la date est calculée **par l'écran**, comme le choix de la page) | non |
| `lu` / `non_lu` | — | `mark_read` / `mark_unread` | non |
| `supprime_ici` | — | `delete` (`also_mailbox` faux) — la corbeille, restaurable | non |
| `supprime_partout` | — | `delete` (`also_mailbox` vrai) | **oui** |
| `transfere` | un membre `uN` | `transfer` | non |
| `bloque_expediteur` | — | `blocked_sender_impact` puis `block_sender` | **oui**, double |

*La date d'un sommeil n'est pas demandée au modèle* : un modèle de cette taille calcule mal les dates, et le fuseau d'un espace
(décision 992, INC-216) n'est pas le sien. Le modèle choisit une durée ; l'écran la convertit comme il le fait pour la page.

### 17.5 La sortie n'est jamais crue

Comme au §15.3 : la forme est vérifiée avant tout usage. **Rejetés et comptés**, jamais devinés ni rapprochés :
- un JSON hors schéma, ou illisible : échec `reponse_invalide` (le lot est en échec) ;
- un **fil** qui n'est pas du lot, une **action** hors énumération, une **cible** inconnue ou **incompatible** avec l'action (une pastille pour
  `classe`, une cible pour `lu`…) ;
- une action en **doublon** (elle tombe), ou **contradictoire** avec une action déjà gardée du même fil : `pose_pastille` et `retire_pastille`
  de la même pastille, `lu` et `non_lu`, deux `classe` ou `classe` et `declasse`, `supprime_ici` et `supprime_partout` — **la première est
  gardée**, la suivante rejetée ;
- toute action **après une suppression** : une suppression ferme le fil du plan ;
- les motifs sont **rognés** à 200 caractères et rendus en **texte**, jamais en balisage.

Les actions gardées sont **ordonnées par la fonction** : pastilles, `lu`/`non_lu`, `sommeil`, `transfere`, puis celles qui **sortent le fil de
son dossier** — `classe`, `declasse` —, `bloque_expediteur`, et enfin la suppression. Un geste qui déplace le fil ne précède jamais un geste
qui le vise dans son dossier d'origine. Les clés sont traduites en identifiants et en libellés **par la fonction** ; la base **restreint
encore** à l'application (§36.3) : deux contrôles, comme aux §2 et §15.3.

**Ce que la route rend**, par fil du lot : sa clé, son **objet** et l'**adresse de l'expéditeur** (de quoi afficher la ligne et bloquer),
et la liste des actions `{action, cible: {id, libelle} | null, motif, confirmation}` ; puis `rejetees` et `ecartes` (fils non vus).

### 17.6 La route, la voie et la concurrence

- **`POST /ia/inbox/plan`**, corps `{scope, demande}` : `scope` est la **description de portée de `CRM-156`** (`docs/SPEC-mail-subsystem.md` §32.2) qui
  désigne **1 à 5 fils explicites** (`threads`) d'un seul espace ; « tout le filtre » ne se confond jamais avec un lot. Elle authentifie la personne par
  son jeton ; `401` sans jeton, `400` demande vide ou trop longue, portée sans fil, plus de 5 fils ou fils d'un autre espace, `403` si l'espace n'est pas le
  sien — **avant tout appel au modèle**, `503` sans clé ou si la lecture échoue. Réponse **`202`, flux NDJSON** comme le
  §11.1 : `{"attente": true}` toutes les 15 s, puis `{"issue": "plan", …}` ou `{"issue": "echec", "echec": code}`.
- **Trois fonctions de lecture, sous la RLS** (une migration, dont le numéro est pris après synchronisation ; `docs/SCHEMA.md`) — elles passent par `app.inbox_scope_messages` (§32.2), la
  portée des actions groupées : **`public.inbox_assistant_threads(p_scope jsonb)`** rend les clés des fils d'une portée, **51 au plus** — l'écran
  s'en sert pour « tout sélectionner » sous un filtre et refuse si la 51ᵉ existe ; **`public.inbox_assistant_messages(p_scope jsonb)`** rend, par fil de
  la portée, le message reçu le plus récent (objet, expéditeur, date, `body_text`, `body_html`), **50 fils au plus** (`too_many_threads`) ; **`public.inbox_assistant_context(p_workspace_id
  uuid)`**, `SECURITY INVOKER`, rend les pastilles actives, les 100 affaires les plus récentes que la RLS laisse lire et les membres hors l'appelant (`workspace_not_member` si
  l'espace n'est pas le sien).
- **Sa propre voie.** `CRM-163` a mesuré (§16.1) que le runtime ne sert qu'un worker à la fois **par répertoire**, et constaté (§16.5) que deux
  générations de l'assistant se bloquent. Une génération de 40 s sur `ia` ferait échouer l'assistant de conception et `GET /ia/etat` pendant
  tout ce temps : la route a donc **son répertoire, `supabase/functions/_ia-inbox/`**, servi par `main` pour `ia/inbox/…` avec l'environnement
  et la borne de `ia`, comme `_ia-pastilles` (§16.2). **Ni l'assistant de conception ni la passe des pastilles ne sont gênés.**
- **Deux plans à la fois** — deux personnes dans deux inbox — se bloquent encore **entre eux**, sur la même voie : le second appel attend
  10 s puis rend `502`. **L'écran le sait** : un `502`, `503` ou `504` rendu **avant la première ligne du flux** est un « assistant occupé »,
  relancé **6 fois au plus, de 5 s en 5 s**, avec la mention à l'écran ; au-delà, le lot est en échec et se relance à la main. Relever le
  `--request-wait-timeout` du runtime supprimerait l'attente, mais c'est un réglage global de toutes les fonctions : **hors de cette unité**,
  nommé ici plutôt que fait.

### 17.7 Les bornes

| Borne | Valeur |
|---|---|
| Fils par demande | 50 (`FILS_MAX`) |
| Fils par lot | 5 (`LOT_FILS`) |
| Demande écrite | 1 000 caractères |
| Texte d'un mail | 2 000 caractères (§15.1) |
| Affaires proposées | 100 |
| Actions par fil | 4 |
| Un lot | 90 s (`BORNE_PLAN_MS`), puis `delai_depasse` ; aucune nouvelle tentative dans la fonction |

### 17.8 Le mode dégradé, et l'annulation

`GET /ia/etat` (§11.3) dit si l'assistant est disponible ; la bulle le lit à son ouverture. **Sans IA** (clé absente ou refusée, serveur
injoignable, modèle absent), elle le dit — avec les mots du §3 : « l'assistant est mal configuré », « l'assistant ne répond pas » — et **n'offre
rien** : ni champ, ni bouton. Les échecs d'un lot sont ceux du §3 plus `reponse_invalide`. **Annuler** une demande en cours **coupe la requête du
lot courant** (le flux se ferme, la fonction arrête sa génération) et n'envoie pas les suivants ; **les lots déjà rendus restent proposés**.
Le plan n'est **conservé nulle part** : c'est un état d'écran, comme une sélection ; fermer la bulle ou changer de dossier l'abandonne.

### 17.9 Le simulateur

Quatre scénarios s'ajoutent au §11.6, atteints comme les autres par `x-ia-simulateur` et `IA_SIMULATEUR_HOST` (le développement seul) :
- **`inbox`** — déterministe : le simulateur lit la demande et les clés de la requête, et rend **une action par verbe reconnu** dans la demande
  (« lu », « non lu », « sommeil », « supprime ici », « supprime partout », « bloque », « transfère », « pastille <nom> », « classe dans <titre> »)
  pour **chaque fil du lot**, plus **deux entrées que la fonction doit rejeter** : un fil `f99` et, sur le premier fil, une cible `p99` ;
- **`inbox_lent`** — la réponse de `inbox`, après 4 s : la progression, l'annulation et l'assistant de conception qui répond pendant ce temps ;
- **`inbox_invalide`** — un JSON hors schéma ; **`panne`** (§15.5) — `500`.

### 17.10 Preuves

- **Unitaires de la fonction** : la demande construite (troncature, texte tiré du HTML, aucune pièce jointe, aucun destinataire, les listes bornées),
  le contrôle de la sortie (chaque rejet du §17.5, l'ordre, les contradictions, la suppression qui ferme le fil), la borne de 90 s par borne injectée,
  le journal **sans contenu**, l'en-tête du simulateur ignoré sans `IA_SIMULATEUR_HOST`, le `403` d'un espace étranger sans aucun appel au modèle.
- **API, par requête directe** (`e2e/api/ia-inbox.spec.ts`) : le plan rendu sur des fils du seed contre le simulateur ; un fil qu'une autre
  personne seule voit est **écarté** ; la lectrice d'un autre espace est refusée ; sans jeton, `401` ; les deux fonctions de lecture sous la RLS
  (pgTAP) ; **la concurrence** — `GET /functions/v1/ia/etat` rend `200` en moins de 5 s pendant un plan `inbox_lent`
  (**rouge avant** la voie : `502` à 10 s ; verte après).
- **E2E d'interface** : `docs/SPEC-mail-subsystem.md` §36.8.

### 17.11 Ce que cette unité ne fait pas

Aucune pièce jointe envoyée ; aucune réponse rédigée ni aucun envoi ; aucune affaire ni aucun contact créés ; aucune écriture de la fonction
dans la messagerie ; aucune conservation du plan, ni historique de demandes ; aucun fil d'un autre espace ; aucun outil du connecteur MCP.


## 18. L'assistant IA en anglais, de bout en bout — `INC-286` lot 4 (décisions 658, 1004, 1050, 1056 et 1076)

*Écrite le 2026-11-29 au soir, **avant la première ligne de code** (`CLAUDE.md` §5), par la session `p2enjoy-crm-06`, sur le modèle des lots 1 à 3 (`docs/SPEC-mcp.md` §19, `docs/SPEC-plateforme.md` §13, `docs/SPEC-temps.md` §12). Unité de backlog : `docs/BACKLOG.md`, « Lot J — `INC-286` lot 4 ». Plan d'origine : `docs/INCONSISTENCY_REPORT.md` `INC-286`, lot 4. Règles de nommage : `docs/DAT.md` §12 bis. **Arbitré par le responsable : « tout »** (décision 1076, après la décision 1050) : l'assistant IA est converti **de bout en bout, sans demi-mesure**, et le français et l'anglais ne coexistent plus dans le domaine à l'issue du lot. Le relevé ci-dessous a été fait au **catalogue** de la base de développement (migrations jusqu'à `0210` ; les `0211` et `0212` des lots 2 et 3 ne touchent aucun objet du domaine, sauf `move_track`, `track_move_preview` et `app.track_move_people`, qu'elles reprennent aussi) **et dans le code** (la fonction `ia`, ses deux voies, la webapp, le simulateur, le seed, les tests, les scripts) ; il **se rejoue** avant la migration et à chaque rebasage (§18.6, la garde de clôture).*

**Pourquoi ce lot est plus large que sa ligne du plan.** Le plan ne nommait que deux tables, neuf colonnes, quelques valeurs et deux fonctions. Le relevé a trouvé **trois contrats français de plus** que le domaine partage avec ses clients et qu'aucune ligne du plan ne portait : le **contrat HTTP de la fonction `ia`**, les **codes d'échec** stockés dans deux tables et renvoyés au navigateur, et le **format JSON de la proposition**. Les laisser, c'était livrer un domaine mélangé ; le responsable l'a refusé. **Ce qui est du domaine** se définit par fermeture : tout objet que le code de l'assistant écrit, lit ou expose, jusqu'à la frontière du domaine voisin (le document canonique de composition d'un workflow, `app.workflow_composition_document`, est **déjà** en anglais et n'est pas touché).

### 18.1 Ce que l'unité fait, et ce qu'elle ne fait pas

**Elle fait.** Elle renomme **tout ce que l'assistant IA stocke ou expose en français** :
1. **La base** : les deux tables (`suggestions_ia`, `suggestions_ia_revisions`) et leurs dix-sept colonnes françaises, leurs contraintes, index et déclencheurs ; les **quatre fonctions de déclencheur** et les **quatre fonctions d'appui** du domaine (`app.*`, qui portent le nom du domaine : les laisser au lot 8 les ferait renommer deux fois) ; les **cinq politiques RLS** (même raison, lot 9) ; les **deux fonctions publiques** (`accepter_suggestion_ia`, `proposition_du_workflow`) ; `app.pastilles_reveiller` et sa tâche `pg_cron` ; **les valeurs stockées** (portée, statut, origine) ; **les codes stockés** — `derniere_erreur` de la suggestion **et** `last_error` de l'évaluation des pastilles (le même vocabulaire de quatre codes), et les **codes des défauts** de chaque révision ; **les messages d'exception** que lèvent ces fonctions (des codes : règle 5).
2. **Le format de la proposition, `version: 2`** (§18.2 E) : les clés françaises (`noeuds`, `etapes`, `champs`, `regles`, `exigences`…) passent à l'anglais **en reprenant le vocabulaire du document canonique de composition** quand la notion y existe. Les propositions **déjà stockées sont converties** (clés, `version`, et les chemins et valeurs des défauts), la base valide et accepte `version: 2` seulement, le modèle de langage est sommé de produire `version: 2`.
3. **La fonction edge `ia`, entière** : son nom et ses deux voies (`_ia-pastilles`, `_ia-inbox`), ses **routes**, les **clés de ses corps de requête et de réponse**, les **événements du flux**, **tous ses codes** (`erreur`, `raison`, `echec`, `issue`), les **noms d'événements de son journal**, le bilan de la passe des pastilles, le **plan de l'assistant de l'inbox** (ses actions, ses durées, ses genres de cible, les clés de sa sortie), la **sortie des pastilles**, l'en-tête de **dispatch**, le **simulateur** du modèle (variable d'environnement, en-tête, service Compose, fixtures).
4. **La webapp, le seed, les tests, les scripts, les documents**, qui suivent **dans le même changement** (décision 658, règle 10 : directement, sans alias).

**Elle ne fait pas.**
- **Aucune fonctionnalité nouvelle**, aucun écran changé, aucune règle d'accès modifiée : chaque fonction garde sa garde, son `security definer` ou `invoker`, son `search_path` vide, sa volatilité et ses privilèges, un par un ; chaque politique garde son expression, au nom de la table et des colonnes près.
- **Les textes que lit l'utilisateur** (l'interface, les messages) et **les consignes en langage naturel adressées au modèle** (`consignes.ts`, `inbox.ts`, `pastilles.ts`) **restent en français** : ce sont du contenu, non des identifiants (`docs/DAT.md` §12 bis, règle 9). **Un nom de clé ou de code cité dans une consigne suit le renommage** : c'est lui qui décrit le format au modèle.
- **Le code français** (`PanneauSuggestionIa`, `lireSuggestion`, `creerDependances`, les types `EchecGeneration`…) **garde son nom** (règle 9) ; seules changent les **chaînes de contrat** qu'il porte. Les **clés i18n** (`ia.historique.origine.ia`) sont du code : elles ne changent pas, et la table de traduction suit les nouveaux codes.
- **Les variables `OLLAMA_*`** et `mail_message_labels.source = 'llm'` sont **déjà** en anglais. Le **document canonique** de composition d'un workflow l'est aussi.
- **Les fonctions d'autres domaines que ce lot reprend** (`move_track`, `app.track_move_people`, `app.appliquer_composition`, `public.publish_workflow_version`) : leurs **noms** ne changent pas (lots 6 et 8) ; seuls leurs **corps** sont **repris** quand ils citent un nom renommé ici (§18.3 point 8). `app.appliquer_composition` consomme le document **canonique**, déjà anglais : elle n'est **pas** reprise.

**Connecteur MCP** (`CLAUDE.md`, « Toute fonctionnalité pose la question du connecteur MCP ») : **les deux questions ne se posent pas** — aucune fonctionnalité nouvelle ni modifiée, aucune famille nouvelle. **Le service `mcp` n'est pas impacté** : relevé, aucun de ses fichiers ne cite un nom du domaine. Les noms d'outils et la matrice sont inchangés.

### 18.2 Les correspondances

**A. Tables et colonnes** (règle 1 : au pluriel, préfixées par l'objet parent ; règle 2 : une notion garde un seul nom — `last_error` est déjà celui de `mail_label_evaluations`) :

| Table | Avant | Après |
|---|---|---|
| | `suggestions_ia` | `ai_suggestions` |
| | `suggestions_ia_revisions` | `ai_suggestion_revisions` |
| `ai_suggestions` | `portee` | `scope` |
| | `demande` | `request` |
| | `statut` | `status` |
| | `empreinte_initiale` | `initial_fingerprint` (l'empreinte de la composition au départ, §13.4) |
| | `generation_depuis` | `generating_since` (le verrou de génération, §11.4) |
| | `derniere_erreur` | `last_error` |
| | `version_retour_id` | `rollback_version_id` (la version de retour de l'acceptation d'une modification, §13.4) |
| | `workflow_cree_id` | `created_workflow_id` |
| | `id`, `workspace_id`, `workflow_id`, `created_by`, `decided_by`, `created_at`, `decided_at` | inchangées |
| `ai_suggestion_revisions` | `numero` | `number` |
| | `origine` | `origin` |
| | `consigne` | `instruction` |
| | `proposition` | `proposal` |
| | `defauts` | `defects` |
| | `modele` | `model` |
| | `jetons_entree`, `jetons_sortie` | `input_tokens`, `output_tokens` |
| | `duree_ms` | `duration_ms` |
| | `id`, `suggestion_id`, `workspace_id`, `created_by`, `created_at` | inchangées |

**Contraintes et index** (renommés par `alter … rename`, **relevés au catalogue** — un nom oublié casserait un `alter` plus tard) : le préfixe `suggestions_ia` → `ai_suggestions` et `suggestions_ia_revisions` → `ai_suggestion_revisions` partout, et la colonne dans le nom suit : `…_portee_check` → `ai_suggestions_scope_check`, `…_statut_check` → `…_status_check`, `…_demande_check` → `…_request_check`, `…_empreinte_check` → `…_initial_fingerprint_check`, `…_erreur_check` → `…_last_error_check`, `…_cible_check` → `…_target_check`, `…_decision_check` inchangé de suffixe, `…_version_retour_id_fkey` → `…_rollback_version_id_fkey`, `…_workflow_cree_id_fkey` → `…_created_workflow_id_fkey` ; `…_revisions_consigne_check` → `…_instruction_check`, `…_defauts_check` → `…_defects_check`, `…_mesures_check` → `…_measures_check`, `…_numero_check` → `…_number_check`, `…_origine_check` → `…_origin_check`, `…_proposition_check` → `…_proposal_check`, `…_suggestion_id_numero_key` → `…_suggestion_id_number_key`. **Les clés étrangères nommées par PostgREST** dans des lectures plongées de la webapp suivent dans le même changement (relevé : §18.4).

**Déclencheurs, fonctions de déclencheur, politiques** (règles 4 et 7 ; **la fonction et son déclencheur portent le même nom**, comme au lot 2) :

| Avant | Après |
|---|---|
| `app.suggestions_ia_avant_creation()` (déclencheur du même nom) | `app.ai_suggestions_before_insert()` |
| `app.suggestions_ia_avant_maj()` (déclencheur du même nom) | `app.ai_suggestions_before_update()` |
| `app.suggestions_ia_revisions_avant_creation()` (déclencheur du même nom) | `app.ai_suggestion_revisions_before_insert()` |
| `app.suggestions_ia_revisions_refuser_mutation()` (déclencheur `suggestions_ia_revisions_immuables`) | `app.ai_suggestion_revisions_refuse_update()` (déclencheur du même nom) |
| `suggestions_ia_creation_admin`, `suggestions_ia_lecture_admin`, `suggestions_ia_maj_admin` | `ai_suggestions_insert_admin`, `ai_suggestions_select_admin`, `ai_suggestions_update_admin` |
| `suggestions_ia_revisions_creation_admin`, `suggestions_ia_revisions_lecture_admin` | `ai_suggestion_revisions_insert_admin`, `ai_suggestion_revisions_select_admin` |

**Fonctions publiques et d'appui** (règle 3 : un geste `<verbe>_<objet>`, une lecture par ce qu'elle rend) :

| Avant | Après |
|---|---|
| `public.accepter_suggestion_ia(p_suggestion)` | `public.accept_ai_suggestion(p_suggestion)` |
| `public.proposition_du_workflow(p_workflow)` | `public.workflow_proposal(p_workflow)` (la composition vivante, au format d'une proposition, §13.2) |
| `app.defauts_proposition_ia(…)` | `app.ai_proposal_defects(…)` |
| `app.proposition_ia_bien_formee(p)` | `app.ai_proposal_is_well_formed(p)` |
| `app.document_cible_ia(…)` | `app.ai_target_document(…)` |
| `app.cle_de_libelle_ia(…)` | `app.ai_key_from_label(…)` |
| `app.pastilles_reveiller()` ; tâche `p2enjoy-pastilles-evaluation` | `app.labels_wake()` ; `p2enjoy-label-evaluation` |
| **secrets du coffre** (`vault.secrets`, lus par `app.labels_wake` et `public.verify_label_dispatch`) `p2enjoy-pastilles-dispatch`, `p2enjoy-pastilles-simulateur` | `p2enjoy-labels-dispatch`, `p2enjoy-labels-simulator` — **renommés, la valeur conservée** (`vault.update_secret`) |
| **URL et en-têtes** que `app.labels_wake` pose : `http://functions:9000/ia/pastilles/evaluer`, `x-pastilles-dispatch`, `x-ia-simulateur` | `http://functions:9000/ai/labels/evaluate`, `x-labels-dispatch`, `x-ai-simulator` |

Les paramètres et colonnes de réponse **déjà anglais** (`p_suggestion`, `p_workflow`) sont inchangés ; **ceux qui sont français sont relevés au catalogue à l'écriture de la migration** (point 6 du §18.3) et renommés. Les fonctions **changent de nom** : elles sont **recréées** (`drop function` puis `create function`), mêmes propriétaire, `security definer` ou `invoker`, `search_path` vide, volatilité et **privilèges explicites** (`revoke … from public, anon, authenticated`, puis `grant` à la liste **relevée avant**). La tâche `pg_cron` se renomme par `cron.alter_job` (même planification, même commande, au nom de la fonction près).

**B. Valeurs stockées** (règle 6 : anglais, `snake_case`, un événement au participe passé) :

| Colonne | Avant | Après |
|---|---|---|
| `ai_suggestions.scope` | `workflow`, `transitions` | inchangées |
| | `etapes`, `champs` | `steps`, `fields` |
| `ai_suggestions.status` | `en_revue`, `acceptee`, `abandonnee` | `in_review`, `accepted`, `abandoned` |
| `ai_suggestion_revisions.origin` | `ia`, `correction` | `ai`, `correction` |
| `ai_suggestions.last_error` **et** `mail_label_evaluations.last_error` | `delai_depasse`, `serveur_injoignable`, `cle_refusee`, `reponse_invalide` | `timeout`, `server_unreachable`, `key_rejected`, `invalid_response` |

Les `CHECK` correspondants sont **retirés avant** la conversion et **reposés après**, dans la même transaction (aucun instant sans contrainte). `mail_label_evaluations.last_error_check` est reposée avec les nouveaux codes et `public.record_label_evaluation` est reprise (elle cite les codes).

**C. Les codes** (règle 5 : `<objet>_<état>` ; **un code est un contrat**, le message lu est une traduction de la webapp). *Une même notion garde un seul nom dans toute la pile : la fonction `ia`, la webapp, la base.*

| Famille | Avant | Après |
|---|---|---|
| **Raison d'indisponibilité** (`/ia/status`, `reason`) | `cle_absente`, `serveur_injoignable`, `cle_refusee`, `modele_absent` | `key_missing`, `server_unreachable`, `key_rejected`, `model_missing` |
| **Échec de génération** (`failure`, journal, base) | `delai_depasse`, `serveur_injoignable`, `cle_refusee`, `reponse_invalide` | `timeout`, `server_unreachable`, `key_rejected`, `invalid_response` |
| **Erreurs HTTP** (`error`) | `methode_refusee`, `dispatch_refuse`, `session_requise`, `demande_invalide`, `assistant_indisponible`, `refuse`, `lecture_impossible`, `workflow_introuvable`, `suggestion_introuvable`, `consigne_invalide`, `suggestion_figee`, `generation_en_cours`, `route_inconnue` | `method_not_allowed`, `dispatch_refused`, `session_required`, `invalid_request`, `assistant_unavailable`, `forbidden`, `read_failed`, `workflow_not_found`, `suggestion_not_found`, `invalid_instruction`, `suggestion_frozen`, `generation_in_progress`, `unknown_route` |
| **Codes du journal** | `erreur_interne`, `portee_invalide`, `bail_passe_non_rendu` | `internal_error`, `invalid_scope`, `pass_lease_not_returned` |
| **Messages d'exception** **propres** aux fonctions du domaine (§12.3, §13.4) | `acceptation reservee au geste d'acceptation`, `seule une correction s'ecrit par le client`, `aucune revision`, `generation en cours`, `proposition mal formee`, `proposition non conforme`, `revision immuable`, `suggestion figee`, `suggestion introuvable`, `workflow modifie` | `acceptance_reserved`, `correction_only`, `no_revision`, `generation_in_progress`, `proposal_malformed`, `proposal_not_conforming`, `revision_immutable`, `suggestion_frozen`, `suggestion_not_found`, `workflow_modified` (les `errcode` sont inchangés) |
| **Messages d'exception PARTAGÉS** avec le domaine des workflows (relevé : `authentification requise` est levé par neuf fonctions, `workflow archive` par `publish_workflow_version`, `restore_workflow_version`, `set_default_workflow`…) | `authentification requise`, `workflow archive` | **inchangés ici** : un même code ne s'écrit pas de deux façons ; ils sont convertis **ensemble, partout**, au **lot 7**, avec la table de traduction de la webapp qui les porte déjà |

**D. Les défauts d'une révision** (`ai_suggestion_revisions.defects`, un tableau d'objets `{code, path, values}` — `chemin` → `path`, `valeurs` → `values`). **Les clés de `values`** (relevées dans le corps de `app.defauts_proposition_ia` **et** dans les défauts stockés) : `cle` → `key`, `de` → `from`, `vers` → `to`, `champ` → `field`, `etape` → `step`, `choix` → `options`, `visibilite` → `visibility`, `nombre` → `count`, `affaires` → `cards` (`nature`, `type`, `key`, `native`, `common_key`, `common_label` sont déjà anglaises). **Les `path`** citent des chemins dans la proposition (`etapes[0].noeud`) : ils suivent le format `version: 2` (`steps[0].node`). **Les codes** :

| Avant | Après | | Avant | Après |
|---|---|---|---|---|
| `nom_absent` | `name_missing` | | `exigence_champ_absent` | `required_field_missing` |
| `noeud_en_double` | `node_duplicate` | | `exigence_transition_absente` | `required_field_transition_missing` |
| `noeud_inconnu` | `node_unknown` | | `exigence_en_double` | `required_field_duplicate` |
| `noeud_inutilise` | `node_unused` | | `exigence_commune_transition_absente` | `required_common_field_transition_missing` |
| `noeud_archive` | `node_archived` | | `exigence_champ_commun_absent` | `required_common_field_missing` |
| `noeud_deja_au_catalogue` | `node_already_in_catalog` | | `exigence_commune_en_double` | `required_common_field_duplicate` |
| `nature_invalide` | `nature_invalid` | | `remappage_requis` | `remapping_required` |
| `aucune_etape` | `no_step` | | `remappage_origine_inconnue` | `remapping_source_unknown` |
| `etape_initiale` | `initial_step_count` | | `remappage_cible_absente` | `remapping_target_missing` |
| `etape_en_double` | `step_duplicate` | | `remappage_en_double` | `remapping_duplicate` |
| `probabilite_invalide` | `probability_invalid` | | `libelle_absent` | `label_missing` |
| `step_probability_invalid`, `native_field`, `common_field` | **inchangés** (déjà anglais) | | `cle_invalide` | `key_invalid` |
| `transition_sans_libelle` | `transition_label_missing` | | `type_inconnu` | `type_unknown` |
| `transition_etape_absente` | `transition_step_missing` | | `type_non_modifiable` | `type_not_editable` |
| `transition_en_double` | `transition_duplicate` | | `choix_requis` | `options_required` |
| `transition_boucle` | `transition_loop` | | `choix_invalide` | `options_invalid` |
| `regle_champ_absent` | `rule_field_missing` | | `devise_requise` | `currency_required` |
| `regle_etape_absente` | `rule_step_missing` | | `champ_en_double` | `field_duplicate` |
| `regle_en_double` | `rule_duplicate` | | `visibilite_invalide` | `visibility_invalid` |

**E. Le format `version: 2` de la proposition.** *Même structure que `version: 1` (§6.1) ; seules les clés françaises changent, et elles **reprennent le vocabulaire du document canonique** quand la notion y existe (`is_initial`, `require_comment`, `options`, `help_text`, `required_fields`, `required_common_fields`, `visibility`, `from`/`to` pour les extrémités d'une transition).*

```
{
  "version": 2,
  "workflow":     { "name": texte },
  "nodes":        [ { "key", "label", "nature": "open" | "won" | "lost", "probability": 0–100 } ],
  "steps":        [ { "node": key, "is_initial": booléen, "label"?, "probability"? } ],
  "transitions":  [ { "from": key, "to": key, "label": texte, "require_comment": booléen } ],
  "fields":       [ { "key", "label", "type", "options": [texte] | null, "currency": "EUR" | null, "help_text": texte | null } ],
  "rules":        [ { "field": key, "step": key, "visibility": "hidden" | "visible" | "required" } ],
  "required_fields":        [ { "from": key, "to": key, "field": key } ],
  "required_common_fields": [ { "from": key, "to": key, "field": key } ],   // facultative (§6.1, CRM-112 T2.d)
  "remappings":   [ { "from": key, "to": key } ]                             // facultative (§13.1)
}
```

| Avant (`version: 1`) | Après (`version: 2`) |
|---|---|
| `workflow.nom` | `workflow.name` |
| `noeuds` ; `cle`, `libelle`, `probabilite` | `nodes` ; `key`, `label`, `probability` (`nature` : inchangée, déjà anglaise) |
| `etapes` ; `noeud`, `initiale` | `steps` ; `node`, `is_initial` (`label`, `probability` : inchangées) |
| `transitions` ; `de`, `vers`, `libelle`, `commentaire_requis` | `transitions` ; `from`, `to`, `label`, `require_comment` |
| `champs` ; `cle`, `libelle`, `choix`, `devise`, `aide` | `fields` ; `key`, `label`, `options`, `currency`, `help_text` (`type` : inchangée) |
| `regles` ; `champ`, `etape`, `visibilite` | `rules` ; `field`, `step`, `visibility` |
| `exigences` | `required_fields` |
| `exigences_communes` | `required_common_fields` |
| `remappages` | `remappings` |

**La conversion d'une proposition stockée** est **récursive et exacte** : un objet de `version: 1` devient un objet de `version: 2` **sans perdre une clé ni une valeur** ; une clé **inconnue** d'une proposition ancienne fait **lever** la migration (`inc286_valeur_inconnue`) plutôt que d'être perdue ou laissée. Les `defects` de chaque révision sont convertis **avec elles** (codes, `path`, clés de `values`). **La base valide et accepte `version: 2` seulement** : `app.ai_proposal_is_well_formed` exige `version = 2`, `app.ai_target_document` lit les clés nouvelles, `public.workflow_proposal` écrit `version: 2`. Il n'existe **aucun alias** : une proposition de `version: 1` n'existe plus en base après la migration.

**F. La fonction edge `ia`.** Le **nom de la fonction** (`ia` → `ai`) est celui du préfixe des routes (`/functions/v1/ai/…`), de son répertoire (`supabase/functions/ia` → `supabase/functions/ai`), du routeur principal (`supabase/functions/main/router.ts`), et de ses deux voies (`_ia-pastilles` → `_ai-labels`, `_ia-inbox` → `_ai-inbox`).

| Objet | Avant | Après |
|---|---|---|
| **Routes** | `GET /ia/etat` | `GET /ai/status` |
| | `POST /ia/suggestions`, `POST /ia/suggestions/:id/revue` | `POST /ai/suggestions`, `POST /ai/suggestions/:id/review` |
| | `POST /ia/pastilles/evaluer` | `POST /ai/labels/evaluate` |
| | `POST /ia/inbox/plan` | `POST /ai/inbox/plan` |
| **En-têtes** | `x-pastilles-dispatch` ; `x-ia-simulateur` | `x-labels-dispatch` ; `x-ai-simulator` |
| **Corps de requête** | `{ workspace_id, portee, workflow_id?, demande }` | `{ workspace_id, scope, workflow_id?, request }` |
| | `{ consigne }` (revue) | `{ instruction }` |
| | `{ demande, scope }` (plan de l'inbox) | `{ request, scope }` (`scope` : inchangée) |
| **Réponse d'état** | `{ disponible, raison?, modele }` | `{ available, reason?, model }` |
| **Réponse d'erreur** | `{ erreur, raison? }` | `{ error, reason? }` |
| **Issue d'une génération** | `issue` : `revision`, `echec`, `sans_suite`, `plan` ; `defauts`, `echec`, `plans`, `rejetees`, `ecartes` | `outcome` : `revision`, `failure`, `superseded`, `plan` ; `defects`, `failure`, `plans`, `rejected`, `skipped` |
| **Bilan de la passe des pastilles** | `{ evalues, echecs, rejetees, raison? }` | `{ evaluated, failures, rejected, reason? }` |
| **Journal de la fonction** | `fonction`, `evenement`, `raison`, `code`, `simulee`, `route`, `portee`, `fils` | `function`, `event`, `reason`, `code`, `simulated`, `route`, `scope`, `threads` |
| | événements `generation_lancee`, `generation_echouee`, `generation_ecrite`, `generation_sans_suite`, `passe_pastilles`, `plan_inbox_lance`, `plan_inbox_echoue`, `plan_inbox_ecrit` | `generation_started`, `generation_failed`, `generation_written`, `generation_superseded`, `label_pass`, `inbox_plan_started`, `inbox_plan_failed`, `inbox_plan_written` |
| **Simulateur** | variable `IA_SIMULATEUR_HOST` ; service Compose `ollama-simule` ; répertoire `supabase/docker/ollama-simule` | `AI_SIMULATOR_HOST` ; `ollama-simulator` ; `supabase/docker/ollama-simulator` |

Le **simulateur** (`serveur.py`) répond au schéma du format `version: 2`, et ses **modes** (la valeur de `x-ai-simulator` : `cle_refusee`, `delai_depasse`, `reponse_invalide`…) prennent les **codes** du tableau C.

**G. Le plan de l'assistant de l'inbox** (sa sortie est du JSON que le modèle produit et que la fonction contrôle, `docs/SPEC-ia.md` §17.4 ; **rien n'en est stocké**, la webapp l'applique) :

| Objet | Avant | Après |
|---|---|---|
| **Actions** | `pose_pastille`, `retire_pastille`, `classe`, `declasse`, `sommeil`, `lu`, `non_lu`, `supprime_ici`, `supprime_partout`, `transfere`, `bloque_expediteur` | `set_label`, `remove_label`, `file_to_card`, `unfile_from_card`, `snooze`, `mark_read`, `mark_unread`, `delete_here`, `delete_everywhere`, `forward_to_member`, `block_sender` |
| **Durées** | `demain`, `semaine_prochaine`, `mois_prochain` | `tomorrow`, `next_week`, `next_month` |
| **Genres de cible** | `pastille`, `affaire`, `membre`, `duree` | `label`, `card`, `member`, `duration` |
| **Clés de la sortie du modèle** | `plans[].fil`, `plans[].actions[].action`, `.cible`, `.motif` | `plans[].thread`, `plans[].actions[].action`, `.target`, `.reason` |
| **Clés du plan rendu à l'écran** | `fil`, `actions[]` : `action`, `cible` (`genre`, `id`, `libelle`), `motif` | `thread`, `actions[]` : `action`, `target` (`kind`, `id`, `label`), `reason` |

*Les noms d'actions sont choisis pour dire le geste de la messagerie qu'ils déclenchent (`docs/SPEC-mail-subsystem.md` §36) ; ils sont lus **au code** à l'écriture, et tout nom que le relevé trouve en français et que cette liste n'a pas est **ajouté à la table avant** d'être renommé, jamais laissé.*

**H. La sortie de l'évaluation des pastilles** : `{ pastilles: [clé] }` → `{ labels: [clé] }` ; le mot « pastille » reste celui de l'interface, `labels` est celui de la base (`mail_labels`).

### 18.3 La migration

Une migration ordinaire, **un seul fichier, une seule transaction, rejouable** — la garde d'ensemble R3 de `docs/SPEC-test-harness.md` §3.24 (décisions 1056 et 1066), comme les `0208` et `0211` : en tête, `select to_regclass('public.suggestions_ia') is not null as a_appliquer \gset`, puis tout le corps entre `\if :a_appliquer` et `\endif` —, au numéro libre **après synchronisation** : **`0213`**, après la `0212` du lot 3 (session 30), **posée dans l'arbre seulement après le push de la `0212`** et **à la fenêtre** (§18.5). Ordre :

1. **Relevé et garde** : compter les lignes des deux tables et de `mail_label_evaluations` ; **lever** (`inc286_valeur_inconnue`, `22023`) si une valeur sort de la liste fermée actuelle (portée, statut, origine, `last_error`), si un code de défaut n'est pas dans le tableau D, si une proposition porte une clé que le tableau E ne connaît pas, ou si `version` n'est pas `1` : une ligne d'un état que la contrainte aurait dû refuser ne se convertit pas en silence.
2. **Retirer** les `CHECK` de valeurs (portée, statut, origine, `last_error` des **deux** tables, mesures, proposition, défauts) et le déclencheur d'immuabilité des révisions (`alter table … disable trigger` serait insuffisant : le déclencheur est **supprimé**, puis recréé sous son nom nouveau) ; **renommer** les deux tables, les colonnes, les index, les contraintes, les clés étrangères et la séquence éventuelle.
3. **Convertir** : les valeurs stockées (tableau B), les propositions (`version: 1` → `2`, récursif, tableau E), les `defects` (codes, `path`, clés de `values`, tableaux C et D). **Les révisions sont immuables** (déclencheur `app.suggestions_ia_revisions_refuser_mutation`) : la conversion est la **seule** écriture permise, un renommage de clés **sans changement de sens**, dans la même transaction, déclencheurs absents. **Vérifier** : comptes par statut, par portée et par origine **égaux** à ceux d'avant par la table de correspondance ; **empreinte** des colonnes qui ne changent pas (`id`, `suggestion_id`, `created_at`, mesures) **égale** ; nombre de défauts par révision **égal**.
4. **Reposer** les `CHECK` avec les valeurs nouvelles et le format `version: 2` (`proposal ? 'version'`, `defects` tableau), puis **recréer** le déclencheur d'immuabilité.
5. **Remplacer** les fonctions renommées (tableau A : quatre fonctions de déclencheur, quatre fonctions d'appui, deux fonctions publiques, `app.labels_wake`) par `drop function` puis `create function`, mêmes propriétaire, `security`, `search_path`, volatilité et **privilèges un par un**, tels que relevés au catalogue ; **reposer** les déclencheurs sous leurs noms nouveaux ; **renommer** les cinq politiques (`alter policy … rename`) ; **renommer** la tâche `pg_cron` (`cron.alter_job`) et **les deux secrets du coffre** (`vault.update_secret(id, null, <nom nouveau>)` : **la valeur ne change pas**, donc aucun geste de secret en production ; relevés au catalogue du coffre, **le secret d'appel de la passe est lu par `public.verify_label_dispatch`, qui est reprise avec le nouveau nom**).
6. **Relever** au catalogue, à l'écriture, les **paramètres et colonnes de réponse français** de ces fonctions et les renommer avec elles ; **reprendre**, par `create or replace`, `public.record_label_evaluation` (les codes), `public.verify_label_dispatch` (le nom du secret du coffre) et, **au corps seul**, `public.move_track`, `public.track_move_preview` et `app.track_move_people` (ils citent les deux tables, et le libellé de source `'suggestions_ia'` d'un refus de déplacement devient `'ai_suggestions'`, la convention du libellé du lot 3) ; la `0211` et la `0212` ayant repris les mêmes fonctions, **la `0213` part de leurs définitions post-`0212`**, relevées au catalogue **au moment de l'écriture**.
7. **Commentaires** (`comment on`) de tables et de fonctions mis à jour.
8. **Garde finale — la preuve de clôture, côté base** : la migration **lève** (`inc286_ancien_nom`) si un corps de fonction de `public` ou `app`, une contrainte, une politique, un déclencheur, une colonne ou une **valeur stockée** (`select distinct` des quatre colonnes de valeurs, des `last_error`, des codes de `defects`, des clés de `proposal`) porte encore un ancien nom du domaine. Un corps ajouté entre le relevé et l'application **fait échouer** la migration au lieu de laisser une fonction cassée.

**Retour arrière** : l'inverse, **hors du runner** (`supabase/rollback/0213_assistant_ia_anglais.inverse.sql`), mêmes gestes renversés — tables, colonnes, valeurs, **propositions (`version: 2` → `1`)**, défauts, fonctions, privilèges, tâche — **avec** la fonction `ia`, la webapp et le simulateur de la révision d'avant redéployés.

### 18.4 La fonction `ia`, la webapp, le seed, les tests, les scripts

*Relevé du 2026-11-29 (balayage des noms du §18.2 dans l'arbre) — **à rejouer avant le code**, par le script de garde du §18.6.*

- **Fonction `ia`** (`supabase/functions/ia/`, renommée `ai/` avec ses deux voies et `main/router.ts`) : `handler.ts`, `dependances.ts`, `configuration.ts`, `consignes.ts`, `proposition.ts` (le schéma de sortie du modèle, `version: 2`), `ollama.ts`, `inbox.ts`, `pastilles.ts`, `index.ts` et **leurs tests** (`handler.test.ts`, `proposition.test.ts`, `consignes.test.ts`, `configuration.test.ts`, `inbox.test.ts`, `pastilles.test.ts`, `ollama.test.ts`) ; `supabase/functions/main/router.ts` et son test ; `_ia-inbox`, `_ia-pastilles`.
- **Simulateur** : `supabase/docker/ollama-simule/serveur.py` (répertoire renommé), `docker-compose.dev.yml` (service, variable, montage), `.env.example` si la variable y figure.
- **Webapp** : `lib/assistant-ia.ts` (les appels HTTP, le flux, les types des lignes lues, les codes), `lib/differentiel-ia.ts`, `lib/assistant-inbox.ts` et leurs tests ; `app/PanneauSuggestionIa.tsx`, `ApercuPropositionIa.tsx`, `ModificationIa.tsx`, `AssistantInbox.tsx`, `useAssistantInbox.ts`, `RouteInbox.tsx`, `AdministrationWorkflows.tsx` et leurs tests ; la **table de traduction** (`i18n/fr.ts`) pour les codes nouveaux ; `lib/database.types.ts` (régénéré) et `database.types.test-d.ts`.
- **Seed** : `supabase/seed/apply-seed.sh` (les appels `…/functions/v1/ia/…`, l'en-tête du simulateur, les champs `jq` lus) ; le jeu de `docs/SPEC-seed.md` est inchangé en substance.
- **pgTAP** : `0016_preuves_refus`, `0077_suggestions_ia`, `0078_accepter_suggestion_ia`, `0080_suggestions_ia_modification`, `0093_generateur_ia_affaire`, `0148_suggestion_ia_garde_champs_communs`, `0149_suggestion_ia_exigences_communes`, `0158_suggestion_ia_champs_communs`, `0163_description_noeuds_etapes` et les suites des pastilles (`record_label_evaluation`) mises à jour ; **un fichier nouveau** pour le lot (§18.6). **Les fichiers gardent leurs noms** (ils sont des tests).
- **E2E et scripts** : `e2e/api/ia.spec.ts`, `ia-acceptation.spec.ts`, `ia-generateur-affaire.spec.ts`, `ia-modification.spec.ts`, `ia-reel.spec.ts`, `e2e/ui/assistant-ia*.spec.ts`, `ia-generateur*.spec.ts`, `reglages-espace.spec.ts`, `e2e/manuel/18-workflows.spec.ts`, les specs de l'inbox et des pastilles qui appellent la fonction ; `scripts/verify-workflows.sh`, `verify-harness.sh` et les `verify-*.sh` du domaine (assistant, pastilles, inbox).
- **Documents vivants** réécrits : `docs/SPEC-ia.md` (**les chapitres 5 à 17 gardent l'historique** : une note de tête les renvoie aux noms d'aujourd'hui, §18 ; comme `docs/SPEC-plateforme.md` après le lot 2), `docs/SCHEMA.md` (§9 ter et une section « Migration `0213` »), `docs/DAT.md` (§12 bis, l'assistant), `docs/SPEC-champs-communs.md` et `docs/SPEC-mail-subsystem.md` §36 pour les noms qu'ils citent, `docs/SPEC-seed.md`, `docs/PROD_MIGRATIONS.md`, `CHANGELOG.md`, `README.md` (les variables). **Ne sont pas réécrits** : l'historique (`JOURNAL.md`, entrées de `BACKLOG.md` et de `CHANGELOG.md` déjà publiées).
- **Le manuel** (chapitre sur l'assistant) ne cite aucun nom de table, de code ni de clé : il est **vérifié, non réécrit** ; ses captures, si l'apparence ne bouge pas, sont rejouées et **observées** identiques.
- **`CLAUDE.md`** n'est pas modifié par cette unité.

### 18.5 Mise en œuvre sans casser la pile partagée

Mêmes règles que les lots 1 à 3 : **la répétition se fait sur une copie jetable** de la base du développement, jamais sur la base partagée ; **une seule poussée** pour la migration, la fonction `ia`, la webapp, le simulateur, le seed, les tests et les documents, après toutes les preuves de la copie ; **l'application à la base partagée** dans une fenêtre annoncée, sous le verrou de campagne, **après** la livraison de la `0212` et l'accord de la session de livraison. **Ce lot a une particularité** : **la fonction `ia` est lue dans l'arbre par la pile partagée** — renommer son répertoire, ou changer sa sortie, **change tout de suite** ce que répondent les routes. Le travail se fait donc dans une **copie de travail hors de l'arbre** (`/var/tmp`), et le **placement** (répertoire renommé, simulateur, fonction, webapp) se fait **dans la fenêtre**, **juste avant** l'application de la migration, par une fusion à trois voies par fichier, comme au lot 2. **La fonction `ai` (ex-`ia`), la webapp, le simulateur, le seed et la migration se livrent ensemble**, dans une même fenêtre, **dans cet ordre exact** (développement comme production ; la webapp appelle `/functions/v1/ai/…` dès qu'elle est livrée, la fonction renommée et la webapp partent donc ensemble) :
1. **Sauvegarde**, puis **lecture de la production avant** (lecture seule : les valeurs, les codes et les clés de propositions réels, pour que la migration ne lève pas sur une valeur inconnue).
2. **La migration `0213`** par le runner. **À partir d'ici** `suggestions_ia` n'existe plus : l'ancienne fonction `ia` et l'ancienne webapp ne lisent ni n'écrivent plus rien du domaine.
3. **La fonction `ai`** : le service `functions` recréé avec le répertoire renommé et le routeur (`supabase/functions/main/router.ts`). **Entre 2 et 3**, la passe des pastilles (`pg_cron`, chaque minute) appelle déjà `/ai/labels/evaluate`, qui n'existe pas encore : l'appel échoue (le réveil a pris le bail de 160 s avant d'appeler), **les évaluations restent en attente** (`state = 'pending'`, rien n'est compté en échec) et reprennent **au plus 160 s après le 3**, quand le bail échoit ; rien n'est perdu.
4. **La webapp** (le `dist` de la révision).
5. **Constat technique** (les comptes, la garde de clôture côté base, une génération simulée de chaque portée) puis **constat d'usage** du responsable.

**Ce que voit la personne pendant les quelques minutes entre 2 et 4** : seul **le domaine de l'assistant** est touché — le board, les fiches, la messagerie et les réglages n'appellent aucune fonction renommée. **Un onglet resté ouvert sur l'ancienne webapp** appelle `/functions/v1/ia/…` (la fonction n'existe plus : la requête est refusée, par le statut que le runtime donne à une fonction absente — **observé en fenêtre**, non supposé) et lit `suggestions_ia` par PostgREST (la table n'existe plus : `404`) : le panneau de l'assistant **affiche l'état « indisponible »** que la webapp ancienne montre déjà quand la fonction ne répond pas (`lireEtatAssistant` rend `null`), les lectures de suggestions échouent avec leur message d'erreur habituel, l'assistant de l'inbox affiche son erreur de réseau ; **aucune écriture n'aboutit, rien n'est perdu ni faussé** ; **recharger la page** charge la nouvelle webapp et tout reprend. **Ce comportement est observé, non supposé** : voir la preuve « onglet ancien » du §18.6.

### 18.6 Preuves — et la garde de clôture

- **La garde de clôture** (la leçon de la décision 1076) : un **script de garde** (`scripts/verify-ia-anglais.sh`, **nouveau**) **balaye** le catalogue **et** les fichiers du domaine et **échoue** à la **moindre occurrence d'un ancien nom** : tables, colonnes, contraintes, index, déclencheurs, politiques, fonctions, **corps** de fonction, **valeurs stockées**, clés de propositions, codes ; dans le code, les routes, les clés de corps, les codes, les événements, les actions, les en-têtes, les variables, les chemins. **La liste des noms anciens est celle des tableaux du §18.2, et le script la complète** : un identifiant en `snake_case` **de contrat** qui n'est ni dans une liste blanche **documentée** d'anglais, de mots techniques et de textes, ni dans la table des correspondances, est **signalé**. **Rouge avant** (la garde lit l'ancien état et le dit), **vert après**. Aucune liste écrite à la main ne remplace le balayage.
- **pgTAP** (fichier nouveau, `@verifies` `INC-286` lot 4) : les tables et colonnes nouvelles ; **aucun ancien nom** (`to_regclass`, `pg_proc`, `information_schema.columns`, corps) ; **chaque `CHECK` refuse une valeur ancienne et accepte la nouvelle** ; la proposition **`version: 1` est refusée** et `version: 2` acceptée ; chaque fonction renommée **répond** (acceptation d'une création, d'une modification, refus), **les privilèges un par un**, les politiques refusent à un non-administrateur **comme avant** (`CLAUDE.md` §10) ; la **tâche `pg_cron`** porte le nom nouveau.
- **Preuve de la conversion**, sur la **copie jetable** où l'on a posé **avant** la migration des suggestions **de chaque portée, de chaque statut et de chaque origine**, des révisions de `version: 1` portant **chaque clé du format** (dont `exigences_communes` et `remappages`) et **un défaut de chaque code** (tableau D), des `last_error` de **chacun des quatre codes dans les deux tables**, et un `ai_suggestions` figé : les comptes par statut, portée et origine **égalent** ceux d'avant ; **chaque proposition convertie égale, clé à clé, la proposition attendue** ; l'empreinte des colonnes intactes est **égale** ; **la proposition convertie est acceptée** par `accept_ai_suggestion` (le document canonique obtenu **égale** celui que l'ancienne fonction aurait produit de la proposition d'origine, mesuré **avant** la migration) ; l'inverse rend l'état d'avant, **propositions comprises**.
- **Rejeu** (`INC-374`) : sur la copie jetable, puis sur la base partagée, le fichier **rejoué** ne change rien ; le rejeu doublé par le vrai runner est joué par la **session de livraison**, dans sa campagne complète (décision 830).
- **Tests de la fonction `ia`** (Deno) : chaque route, chaque code, chaque clé, **aux noms nouveaux** ; **les anciennes routes rendent `unknown_route`/`404`** ; la sortie du modèle de `version: 1` est **rejetée** (`invalid_response`) ; le plan de l'inbox aux **actions nouvelles**, une action ancienne est **rejetée et comptée** ; la sortie des pastilles `{ labels }`.
- **API** (`e2e/api`) : chaque route par **requête directe**, jetons réels, noms nouveaux ; un non-administrateur est refusé **comme avant** ; les routes et corps anciens → refus.
- **Vitest** (`assistant-ia.ts`, `assistant-inbox.ts`, les composants) : les lignes lues et le flux aux clés nouvelles ; **aucune clé ancienne dans aucun jeu de test** ; types générés propres.
- **E2E** souris et clavier : la création d'un workflow par l'assistant, la modification d'un workflow ouvert, la correction, l'acceptation, l'abandon, le plan de l'inbox et l'évaluation des pastilles ; quatre paliers ; captures **observées**, identiques ; les harnais du domaine.
- **Onglet ancien** (observé en fenêtre, **avant** de remplacer la webapp) : la base migrée et la fonction `ai` en place, **l'ancien `dist`** de la webapp est servi et une personne administratrice ouvre le panneau de l'assistant d'un workflow et l'assistant de l'inbox : **capture observée** de ce qu'elle voit (état « indisponible », erreurs de lecture), **aucune page blanche, aucun plantage, aucune écriture qui aboutit** ; un défaut serait une fiche `INC` et une correction **avant** la livraison.
- **Rouge avant** : chaque test de nom, de valeur, de clé ou de code nouveau est écrit **avant** la migration et rouge contre l'ancien état.
- **Ce que la fenêtre a révélé, et ce que la garde sait maintenant** (décision 1091) : quatre oublis de la conversion, trouvés **par la pile réelle et non par la garde** — (1) la **valeur** du secret du simulateur, un nom de scénario (`pastilles` → `labels`), que le renommage du secret conservait ; (2) **l'URL du corps** de `app.labels_wake` (`http://functions:9000/ia/pastilles/evaluer`) : la passe des pastilles ne s'évaluait plus ; (3) des **specs à demi converties** — la route `/functions/v1/ia` sans barre finale, le filtre PostgREST qui ouvre une chaîne (`demande=like.…`), les chemins de défauts (`champs[2]`, gabarits compris), les noms de scénario du simulateur (`valide`, `catalogue`, `invalide`) et **les mots que le simulateur lit dans la demande** (« sommeil », « transfere », qui ne sont **pas** des contrats) ; (4) la **version** `1` restée dans la fonction de forme et dans l'export de la proposition, rattrapée avant la fenêtre. **La garde balaie désormais** : les URL de route dans les corps de fonctions (`corps (route)`) et dans les chaînes, les filtres en tête de chaîne, les chemins en gabarit, la valeur des secrets du coffre ; les docstrings sont de la prose. Son périmètre « fichiers du domaine » reste **nominatif** (fonctions, simulateur, pgTAP du domaine, specs d'API) : les specs d'interface et de manuel portent des propriétés qui sont celles de leurs propres aides (`palier.nom`, `illustrer({ nom })`) ; leur conversion est prouvée par la pile réelle. **Leçon pour les lots 5 à 10** : la preuve d'un lot est la pile réelle, fenêtre comprise ; la garde ne se substitue pas à elle.

### 18.7 Tranches

| Tranche | Contenu |
|---|---|
| **T1** | Le script de garde (`scripts/verify-ia-anglais.sh`) **rouge** sur l'ancien état ; la migration `0213` et son inverse, répétées sur copie jetable (conversion de **chaque portée, statut, origine, clé et code**, rejeu, inverse) ; le pgTAP du lot ; le catalogue relevé et rejoué. |
| **T2** | La fonction `ia` (renommée, `version: 2`, ses codes, ses voies), le simulateur, la webapp, le seed, les tests unitaires, API et E2E ; les types régénérés ; la **fenêtre** : placement, application, preuves du périmètre ; la garde de clôture **verte**. |
| **T3** | Les documents vivants, le contrat de déploiement (**un geste de production** : sauvegarde, lecture de la production avant — les valeurs, les codes et les clés réelles des propositions —, application de la migration, **redéploiement de la fonction `ia` et du routeur**, webapp, constat), le changelog, le backlog. |

### 18.8 Décisions de cette spécification, à relire

1. **Le périmètre est « tout »** (décision 1076) : la base, la fonction `ia` entière, les codes, le format `version: 2`. **Rejeté** : la base seule, avec une correspondance transitoire dans le corps HTTP (deux vocabulaires pour un même mot) ; reporter le format à un « lot 4 bis ».
2. **Le format `version: 2` reprend le vocabulaire du document canonique** (`is_initial`, `require_comment`, `options`, `help_text`, `required_fields`, `required_common_fields`) plutôt que de calquer les mots français un à un : la conversion de la proposition en document canonique (`app.ai_target_document`) devient une transposition, non une traduction.
3. **Le nom de la fonction passe de `ia` à `ai`** : c'est le préfixe de toutes les routes, et la base dit `ai_suggestions` (le plan d'origine l'écrivait ainsi). **Coût** : un répertoire de fonction renommé et le routeur principal — la fonction est **recréée** à la livraison (`functions`), un geste de production nommé au contrat.
4. **Les noms d'actions de l'inbox** (§18.2 G) sont des **choix de la spécification**, à relire : ils disent le geste de la messagerie, non une traduction mot à mot (`classe` n'est pas « classify » mais « ranger dans une affaire »).
5. **Les codes stockés** (`last_error`, `defects`) **quittent le lot 7** pour ce domaine : la table de traduction de la webapp les suit ici ; le lot 7 ne les reprendra pas.
6. **Un lot de conversion couvre le domaine entier** : stocké, exposé, protocole, codes, formats de documents, journaux, variables, simulateurs. **Règle ajoutée à `docs/DAT.md` §12 bis** (règle 10), pour que les lots suivants (5 à 10) **ne livrent pas un domaine à demi converti**.
