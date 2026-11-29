# SPEC-couloirs — Les couloirs du board d'un channel (`CRM-130`)

*Écrite le 2026-11-26 par la session `p2enjoy-crm-dd`, **avant tout code** (`CLAUDE.md` §5, « Persistance immédiate des décisions »). Substance
validée par le responsable : décisions 860, 862, 863 et 864 (`docs/JOURNAL.md`) ; connecteur MCP : décision 861, point 2. Ce qui n'y est pas
tranché est posé au §13 comme **question au responsable**, avec la recommandation de la session ; aucune n'est résolue en silence.*

## 1. Ce que c'est, et ce que ce n'est pas

Un **couloir** (*swim lane*) regroupe visuellement des affaires **sur le board d'un channel**. Quand le CRM se remplira, un board de channel
deviendra illisible : les couloirs le découpent en bandes horizontales, chacune traversant les colonnes d'étapes.

- Un couloir est **purement visuel** : il ne porte aucune règle métier, aucun budget, aucune revue (hors périmètre explicite, décision 860). Il ne
  change ni l'étape d'une affaire, ni ses droits, ni ce que la RLS laisse lire ; il ne fait que **ranger** ce que le board montre déjà.
- **La vue liste n'a aucun couloir** (décision 860, point 3) : le couloir est une aide du **board du channel**, et de lui seul.
- **Le produit ne crée aucun couloir de lui-même** et ne propose **aucun découpage prédéfini** — ni par trimestre, ni par autre générateur
  (décision 862). Un channel sans couloir se rend exactement comme aujourd'hui.
- Un couloir est de l'une de **deux natures** :
  - **automatique** (`kind = 'rule'`) : une **règle** que la personne définit, dans le **moteur de filtres existant** (§3) ; il ne stocke que cette
    règle, et l'appartenance se **calcule** (décision 864, point 1) ;
  - **manuel** (`kind = 'manual'`) : une **sélection** d'affaires, faite à la main par des cases à cocher sous la vue ; il stocke ses affaires.

## 2. Où naît un couloir, et comment il s'importe

Un couloir a une **portée** (`scope`) :

| Portée | Naît… | Paraît… |
|---|---|---|
| `channel` | dans un channel | dans ce channel seulement |
| `track` | au niveau d'un track | dans les channels **de ce track** qui l'**importent** |
| `workspace` | au niveau de l'espace | dans les channels **de l'espace** qui l'**importent** |

- **Import** (décision 864, points 4 et 5) : dans un channel, on **choisit** un couloir de portée `track` ou `workspace`, et il **s'ajoute sous** les
  couloirs du channel. Un couloir importé est **unique et général** : l'import est un **lien**, jamais une copie ; **modifier le couloir le modifie pour
  tous les channels qui l'utilisent** (nom, règle, affaires d'un couloir manuel).
- **L'ordre des couloirs et leur état replié sont propres au channel**, gardés en base et **partagés** : replié pour quiconque ouvre le channel
  (décision 860). Un même couloir importé dans deux channels a donc deux rangs et deux états repliés indépendants.
- Ce qu'on **retire** d'un channel est le **lien** (le couloir importé disparaît de ce board, il reste défini ailleurs) ; ce qu'on **supprime** est le
  couloir lui-même (§13, question 5).

## 3. La règle d'un couloir automatique : le moteur de filtres existant

**Le moteur est celui des vues enregistrées** (`docs/SPEC-vues-import-export.md` §2.2, `app.saved_view_filters_valid`, `webapp/src/lib/liste-cards.ts`), dont
`public.export_cards` interprète déjà les filtres **en base**. La règle d'un couloir est un `jsonb` aux **clés fermées**, en anglais (`docs/DAT.md` §12 bis) :

| Clé | Valeur | Retient une affaire dont… |
|---|---|---|
| `step_id` | `uuid` d'une étape | le **rattachement** est à cette étape |
| `label_id` | `uuid` d'une étiquette de l'espace | l'affaire porte cette étiquette |
| `search` | texte, 200 caractères au plus | le texte de recherche de l'affaire contient ces termes (`search_tsv`, comme la vue liste) |
| `common_fields` | objet, 50 clés au plus, forme de `docs/SPEC-champs-communs.md` §8 | les champs communs correspondent (`app.card_common_filters_match`) |
| `time_zone` | nom IANA | le fuseau où se lit le jour d'un champ date et heure ; UTC par défaut |
| `inactive_for_days` | entier de 1 à 3650 | l'affaire est **froide** depuis au moins ce nombre de jours (**nouvelle clé**, §13 question 4) |

- **Les clés de tri et de sommeil de la vue liste (`sort`, `direction`, `snoozed`) n'existent pas dans une règle de couloir** : le tri est celui du board,
  et la visibilité des affaires en sommeil, archivées ou en corbeille est celle du board (§5.3) — un couloir ne la change pas. Une règle qui les porte
  est refusée en base.
- Une règle **vide** (`{}`) est refusée : elle retiendrait tout et ferait d'un couloir une copie du board. Au moins une clé est exigée.
- **Toutes les clés présentes s'ajoutent (ET).** Une règle qui veut « l'une ou l'autre » se fait avec deux couloirs et le départage du §5.1.
- **La clé nouvelle `inactive_for_days` répond à la demande du responsable** : « les affaires froides depuis plus de six mois » (décision 860). L'assistant la
  pose en jours (« six mois » ≈ 180 jours). **« Froide » est tranchée** (décision 1009, point 4) : le temps écoulé depuis le **dernier événement de l'affaire** (`card_events`, tout événement), à défaut depuis
  sa **création** ; la règle retient les affaires dont ce temps atteint `inactive_for_days` jours. Le calcul porte sur l'**affaire** : tous ses rattachements le suivent.
- Une règle **ne contourne jamais un droit** (même principe que `docs/SPEC-vues-import-export.md` §2.2) : elle ne fait que ranger des affaires que la personne lit déjà.

## 4. Le modèle de données

*Les noms sont en anglais, les textes et la documentation en français (`docs/DAT.md` §12 bis, décision 658).*

### 4.1 `public.lanes`

| Colonne | Règle |
|---|---|
| `id` | `uuid`, PK |
| `workspace_id` | `uuid`, non nul ; posé par déclencheur depuis le channel ou le track (jamais envoyé par le client) |
| `scope` | `text`, non nul : `channel`, `track` ou `workspace` |
| `channel_id` | `uuid` ; non nul **si et seulement si** `scope = 'channel'` ; FK composite `(channel_id, workspace_id)` → `channels`, `on delete cascade` |
| `track_id` | `uuid` ; non nul **si et seulement si** `scope = 'track'` ; FK composite → `tracks`, `on delete cascade` |
| `kind` | `text`, non nul : `rule` ou `manual` |
| `name` | `text`, non nul, 1 à 60 caractères après `app.btrim_blancs` |
| `rule` | `jsonb` ; non nul **si et seulement si** `kind = 'rule'` ; forme vérifiée par `app.lane_rule_valid(jsonb)` (§3) |
| `created_by` | `uuid`, FK `profiles` ; forcé à l'appelant par déclencheur |
| `created_at`, `updated_at` | `timestamptz` |

- **Unicité du nom**, sans casse ni blancs superflus : par `channel_id` pour la portée `channel`, par `track_id` pour `track`, par `workspace_id` pour
  `workspace`. Le refus est `23505`, rendu « Un couloir porte déjà ce nom ».
- **Aucun archivage** : un couloir se supprime (il ne porte aucune donnée métier ; le recréer est réversible). Un couloir **manuel** supprimé emporte ses
  affectations (`lane_members`), pas les affaires.
- **Ni la portée, ni la nature, ni le rattachement ne changent après la création** (déclencheur) : pour en changer, on crée un autre couloir.

### 4.2 `public.channel_lanes` — le lien, l'ordre et l'état replié, propres au channel

| Colonne | Règle |
|---|---|
| `channel_id`, `lane_id` | PK composite ; FK `on delete cascade` des deux côtés |
| `workspace_id` | `uuid`, non nul, posé par déclencheur |
| `position` | `numeric`, non nul : l'ordre des couloirs **dans ce channel**, de haut en bas |
| `collapsed` | `boolean`, non nul, `false` par défaut : replié **pour tout le monde** |

- Un couloir de portée `channel` reçoit sa ligne **à sa création** (déclencheur), en dernière position ; elle ne se retire qu'avec le couloir.
- Un couloir de portée `track` ne s'importe que dans un channel **de ce track** ; un couloir de portée `workspace`, dans un channel **de l'espace** ; le refus est
  en base (déclencheur), pas à l'écran.
- La position suit la règle du reste de l'application (`numeric`, insertion entre deux voisins sans renuméroter).

### 4.3 `public.lane_members` — les affaires d'un couloir manuel

| Colonne | Règle |
|---|---|
| `lane_id`, `placement_id` | PK composite ; FK → `lanes` (`on delete cascade`), `card_placements` (`on delete cascade`) |
| `workspace_id` | `uuid`, non nul, posé par déclencheur |
| `created_by`, `created_at` | qui a placé l'affaire, quand |

- **Le membre est le rattachement** (`card_placements`, une affaire dans un channel, `docs/SPEC-rattachements.md`), non l'affaire : une affaire rattachée à
  plusieurs channels est rangée **séparément** dans chacun (décision 860, point 2). Un couloir manuel **général** (portée `track` ou `workspace`) porte donc
  des rattachements de plusieurs channels, et chaque channel n'y voit que les siens.
- **Seul un couloir `manual` a des membres** (déclencheur).
- **Exclusivité dans un channel** (décision 864, point 2) : un rattachement est dans **un seul couloir manuel** parmi ceux que son channel porte. Insérer
  un membre dans un couloir **le retire**, dans la même instruction, de tout autre couloir manuel lié au channel du rattachement : « il quitte le premier et
  arrive dans le second ». Être dans deux couloirs manuels du même channel est **impossible** — l'invariant est tenu par la base, non par l'écran.
- **Un rattachement qui change de channel** (`move_card_to_channel`) perd tous ses membres : il repart sans couloir manuel dans son nouveau channel.
- Un rattachement archivé ou en corbeille **garde** ses membres : restauré, il retrouve son couloir.

## 5. Calcul de l'appartenance : en base, une seule réponse pour l'écran et le connecteur

**Décision 864, point 1 : « l'appartenance se calcule à l'affichage, en base ».** La session en tire la forme suivante, qui rend à l'écran et au connecteur
MCP **la même réponse** (`docs/JOURNAL.md` décision 863).

### 5.1 La règle de départage (décision 863)

Pour un rattachement `P` du channel `C`, parmi les couloirs liés à `C` :

1. si `P` est membre d'un couloir **manuel** de `C`, c'est **ce couloir** (il est unique, §4.3) — **le manuel prime** ;
2. sinon, c'est le **premier couloir automatique**, dans l'ordre de `channel_lanes.position`, dont la règle retient `P` ;
3. sinon, `P` est **hors couloir** : il reste **tout en haut** du board, avant le premier couloir (§6.2).

Un couloir **manuel** retenant `P` prime donc sur un automatique qui le retiendrait aussi, et **l'ordre** départage deux automatiques. Aucune
indication « aussi retenue par » n'existe (décision 864, point 3).

### 5.2 Les fonctions

*Noms en anglais ; `security invoker` : la RLS de la personne décide de ce qu'elle lit.*

- **`app.lane_rule_matches(p_placement uuid, p_rule jsonb) returns boolean`** — l'interprétation d'une règle pour un rattachement, avec **les mêmes prédicats**
  que `public.export_cards` (étape, étiquette, recherche, `app.card_common_filters_match`) et la clé `inactive_for_days`. Source **unique** : `export_cards` et
  les couloirs ne dupliquent pas la logique des filtres (T1 en reprend les prédicats sans changer leur sens). **Depuis la `0210` (INC-381, décision 1054), elle n'est plus
  appelée par les lectures** : elle reste la **référence par rattachement** que la preuve pgTAP `0196` compare à l'évaluation par ensemble.
- **`app.lane_rule_set(p_channel uuid, p_rule jsonb) returns setof uuid`** — **ajoutée par la `0210`** : les rattachements actifs du channel qu'une règle retient, **par une requête**,
  avec les prédicats de `app.lane_rule_matches` à la lettre. Pourquoi : appelée par couple (rattachement, couloir de règle), `app.lane_rule_matches` payait la
  réinitialisation du sous-plan de la RLS à chaque appel (5,5 ms l'appel, 31 s sur cent affaires et cinq règles) ; par ensemble, la RLS est évaluée une fois par règle (152 ms). Le départage
  du §5.1 gagne un **troisième critère, l'identifiant du couloir**, pour que deux couloirs de même rang aient un ordre total ; `board_lanes` tire l'effectif de chaque couloir d'**une seule**
  attribution, jamais d'une par couloir.
- **`public.board_lanes(p_channel uuid)`** — rend les couloirs du channel, dans l'ordre : `lane_id`, `name`, `kind`, `scope`, `position`, `collapsed`,
  `is_imported`, `channel_count` (les channels qui l'utilisent), `member_count` (les rattachements du channel qu'il retient). Un channel illisible et un channel
  inexistant se confondent (`404 channel_not_found`, comme `export_cards`).
- **`public.board_lane_assignment(p_channel uuid)`** — rend `(placement_id, lane_id)` pour **chaque rattachement actif du channel** (`lane_id` nul = hors couloir),
  par la règle du §5.1.
- **`public.lane_rule_preview(p_channel uuid, p_rule jsonb)`** — le nombre de rattachements du channel qu'une règle retiendrait, pour l'aperçu du formulaire
  (§7.3) ; refuse une règle invalide (`22023 invalid_rule`).
- **Écritures** (fonctions, pas `PATCH` direct, parce qu'elles tiennent des invariants que plusieurs lignes portent) :
  `public.lane_create(...)`, `public.lane_update(p_lane, ...)`, `public.lane_delete(p_lane)`, `public.lane_import(p_channel, p_lane)`,
  `public.lane_unlink(p_channel, p_lane)`, `public.lane_reorder(p_channel, p_lane, p_after)`, `public.lane_set_collapsed(p_channel, p_lane, p_collapsed)`,
  `public.lane_place(p_lane, p_placements uuid[])` (l'exclusivité du §4.3), `public.lane_unplace(p_placements uuid[])`.

### 5.3 Ce que le board lit, et ce qu'il ne change pas

**Révise `docs/SPEC-workflow-engine.md` §7.2** : le board lit **deux requêtes de plus**, émises **en parallèle** des quatre existantes (n° 5 et 6) — `board_lanes(channel)`
et `board_lane_assignment(channel)` — ; un channel sans couloir les rend vides et le board **se rend exactement comme avant**. Le contenu de chaque carte, les
colonnes, le glisser-déposer d'étape, les transitions atteignables et les refus (`docs/SPEC-workflow-engine.md` §7.4 à §7.10) sont **inchangés** : un couloir ne
décide ni de ce qu'une carte montre, ni de ce qu'elle peut faire. **Les affaires archivées, en corbeille ou en sommeil gardent la visibilité qu'elles ont sur
le board aujourd'hui**, couloir ou pas.

### 5.4 Les signatures et les refus — précisés avant le code de T1 (2026-11-28, session `p2enjoy-crm-06`)

*Le §5.2 nommait les fonctions ; ceci fixe leurs signatures et leurs refus. Toutes sont `security definer`, `search_path` vidé, propriétaire `postgres`, `execute` pour `authenticated` et `service_role` seuls ; chacune vérifie le droit de l'appelant **en tête** (§8) et ne travaille que pour `auth.uid()`.*

| Fonction | Rend | Droit exigé | Refus nommés |
|---|---|---|---|
| `lane_create(p_scope text, p_target uuid, p_kind text, p_name text, p_rule jsonb default null, p_placements uuid[] default '{}')` | l'`uuid` du couloir | portée `channel` : administrateur de l'espace **ou** `can_write_channel` ; `track` et `workspace` : administrateur de l'espace. `p_target` est le channel, le track ou l'espace selon la portée | `invalid_scope`, `invalid_kind`, `invalid_rule` (`22023`), `lane_name_taken` (`23505`), `42501` ; des `p_placements` ne s'acceptent que pour un couloir **manuel de portée `channel`**, tous du channel (`placement_not_in_channel`) |
| `lane_update(p_lane uuid, p_name text default null, p_rule jsonb default null)` | rien | comme `lane_create`, selon la portée du couloir | `lane_not_found` (`404`), `invalid_rule`, `lane_name_taken`, `rule_on_manual_lane` |
| `lane_delete(p_lane uuid)` | rien | comme `lane_create` ; un couloir général reste réservé à l'administrateur | `lane_not_found` |
| `lane_import(p_channel uuid, p_lane uuid)` | rien | administrateur de l'espace **ou** `can_write_channel` du channel | `lane_not_found`, `channel_not_found`, `lane_scope_mismatch` (un couloir de track dans un channel d'un autre track, un couloir d'un autre espace, un couloir de portée `channel`), `lane_already_linked`, `lane_import_conflict` (`22023`, le `detail` porte le nombre d'affaires en conflit, décision 1009 point 1) |
| `lane_unlink(p_channel uuid, p_lane uuid)` | rien | comme `lane_import` | `lane_not_found`, `lane_not_linked`, `lane_is_channel_scoped` (un couloir de portée `channel` se supprime) |
| `lane_reorder(p_channel uuid, p_lane uuid, p_after uuid default null)` | rien | comme `lane_import` | `lane_not_linked` ; `p_after` nul place le couloir **en tête** ; sinon juste après `p_after` (même channel), la position étant le milieu des voisins |
| `lane_set_collapsed(p_channel uuid, p_lane uuid, p_collapsed boolean)` | rien | `can_write_channel` du channel (décision 1009 point 2) | `lane_not_linked`, `42501` |
| `lane_place(p_lane uuid, p_placements uuid[])` | le nombre de rattachements posés | `can_write_card` de **chaque** affaire ; le couloir est manuel et lié au channel de chaque rattachement | `lane_not_found`, `not_manual`, `placement_not_linked`, `42501` ; **tout ou rien** |
| `lane_unplace(p_placements uuid[])` | le nombre de rattachements sortis | `can_write_card` de chaque affaire | `42501` |
| `lane_import_candidates(p_channel uuid)` | `(lane_id, name, kind, scope, channel_count)` des couloirs **pas encore liés** que ce channel peut importer | qui lit le channel | `channel_not_found` ; `channel_count` est le nombre **total** de channels qui utilisent le couloir, comptés sans filtre de lecture (un nombre, jamais un nom) |

- **`lane_rule_matches`** est `security invoker` et `stable` ; une règle qui cite un fuseau inconnu est refusée à l'écriture (`invalid_rule`), comme `export_cards` le refuse à la lecture.
- **Position** : à la création, un couloir de portée `channel` reçoit `max(position) + 1` du channel ; un import, de même.
- **Un lecteur** ne peut aucune de ces écritures : le refus est `42501`, jamais une réponse vide.

### 5.5 Le déplacement d'un track (`CRM-162`, `docs/SPEC-deplacement-track.md`) — ce que les couloirs y deviennent

*Constaté en lisant `public.move_track` avant d'écrire T1 : la fonction met à jour **chaque table qui porte `workspace_id`**, et les clés composites `(channel_id, workspace_id)` se contrôlent à la fin de sa transaction. Trois tables nouvelles qui portent `workspace_id` doivent donc y entrer, sans quoi un track qui porte un couloir ne se déplacerait plus.*

- Un couloir de portée **`channel`** (ses channels sont déplacés) et un couloir de portée **`track`** (le track est déplacé) **suivent** : leur `workspace_id`, celui de leurs liens `channel_lanes` et de leurs `lane_members` passent à l'espace d'arrivée.
- Un couloir de portée **`workspace`** **reste** dans l'espace de départ, où ses autres channels le gardent. **Ses liens vers les channels déplacés sont retirés**, et avec eux les affectations des rattachements déplacés (un couloir général ne traverse pas deux espaces). Les affaires déplacées arrivent **hors couloir** de ce couloir-là ; aucune donnée métier n'est perdue.
- Un couloir de portée `track` de l'espace de départ, lié à un channel **d'un autre track**, n'existe pas (§4.2 : il ne s'importe que dans un channel de son track).
- La preuve (`supabase/tests/`) déplace un track qui porte un couloir de chaque portée et un couloir manuel garni.

## 6. Le board avec des couloirs

*Les règles visuelles s'inscrivent dans `docs/DESIGN_SYSTEM.md` (nouvelle section, écrite avec le code de la tranche T2) ; ce qui suit dit **ce que l'écran fait**.*

### 6.1 Composition

- Les **colonnes** restent celles des étapes du workflow du channel (§7.3 du moteur), leur **en-tête collant** reste **unique** en haut du board. Chaque couloir est une
  **bande horizontale** qui **traverse les colonnes** : dans la bande, chaque colonne n'affiche que les cartes de ce couloir **à cette étape**.
- L'**en-tête d'une bande** porte : un bouton **replier / déplier** (`aria-expanded`, `aria-controls`), le **nom** du couloir, le **nombre d'affaires** qu'il retient,
  l'indication de sa **nature** (icône Lucide : `Filter` pour une règle, `ListChecks` pour une sélection) et celle de son **import** (`Link2`) lorsqu'il est général,
  et un **menu d'actions** (§7). Une bande **repliée** ne montre que son en-tête.
- Le **compteur** et le **montant cumulé** d'une colonne, dans l'en-tête collant, restent ceux de **toute la colonne** (toutes bandes confondues) ; chaque bande
  affiche son propre nombre d'affaires.

### 6.2 Hors couloir, tout en haut

Les affaires qu'aucun couloir ne retient forment la **première bande**, intitulée « Hors couloir », **au-dessus** du premier couloir (décision 863, point 2). Elle
**n'existe que si** le channel porte au moins un couloir **et** qu'au moins une affaire est hors couloir ; elle **ne se replie pas** et n'est pas un couloir (aucune
action ne la touche).

### 6.3 États, responsive, accessibilité

- **États** : chargement des couloirs (la bande se réserve sa place, aucun saut), **erreur** de lecture des couloirs (le board **reste utilisable sans couloirs**, avec un
  bandeau « Les couloirs n'ont pas pu être lus » et un bouton « Réessayer » — un défaut de couloirs ne prive jamais du board), couloir **vide** (« Aucune affaire
  dans ce couloir » ; pour un couloir manuel, l'action « Ajouter des affaires »), absence de couloir (le board d'avant).
- **Quatre paliers** (`docs/DESIGN_SYSTEM.md` §7) : sous le palier large, le board défile **dans son conteneur** (comme aujourd'hui) et l'en-tête d'une bande **reste visible à
  gauche** (collant horizontalement) ; aucun contenu n'est tronqué sans signe.
- **Clavier** : l'en-tête de bande est un bouton atteignable à la tabulation ; Entrée et Espace replient ; les actions de menu (§7) sont atteignables au clavier ; **réordonner**
  se fait par « Monter » et « Descendre » dans le menu (jamais par le seul glisser-déposer). Le **focus** est visible ; un changement d'état annonce (`role="status"`) « Couloir
  replié » / « Couloir déplié ».
- **Replier est un geste partagé** (§13, question 2) : il s'écrit en base (`lane_set_collapsed`) ; une personne qui ne peut pas l'écrire peut déplier **pour sa session**
  (`sessionStorage`, `CLAUDE.md` §11, catégorie 2), sans toucher à l'état partagé.
- **Aucun couloir n'est une cible de dépôt** : on ne glisse pas une carte « dans » un couloir (le rangement d'une affaire à la main passe par la sélection, §7.4). Glisser une carte
  vers une autre colonne reste un déplacement d'étape ; la carte paraît ensuite dans le couloir que ses nouveaux attributs lui donnent.

### 6.4 La tranche T2 en détail — précisions posées avant le code (2026-11-29, session `p2enjoy-crm-06`)

*Ce qui suit ne révise rien du §6 : il fixe les choix que le §6 laissait à l'implémentation de T2.*

- **Où se lisent les couloirs.** `useContenuBoard` émet `board_lanes` et `board_lane_assignment` **en même temps** que les quatre lectures du §7.2 du moteur (§5.3) ;
  le board **attend** les six avant de se rendre (aucun saut). Une lecture de couloirs **en échec ne rend pas le board en erreur** : le board se rend **sans couloir**,
  avec un bandeau (`role="status"`) « Les couloirs n'ont pas pu être lus » et un bouton « Réessayer » qui ne relit **que** les couloirs (§6.3).
- **Un channel sans couloir se rend exactement comme avant** : la structure du DOM, les colonnes (`data-testid="colonne"`) et leurs en-têtes ne changent pas.
- **Avec au moins un couloir**, le board se compose ainsi : **une rangée d'en-têtes de colonnes**, unique, collante (`data-testid="entete-colonnes"`, un `li` par étape : libellé, description, compteur et cumul de **toute la colonne**) ;
  puis **une bande par couloir** (`data-testid="bande"`, `data-couloir=<id>`), précédée de « Hors couloir » (`data-testid="bande-hors-couloir"`) lorsqu'elle existe (§6.2). Dans une bande **dépliée**, une cellule par étape
  (`data-testid="colonne"`, `data-etape`, `data-bande`) ne porte que les cartes **du couloir** à cette étape, et reste une **cible de dépôt** de cette étape (la bande ne décide pas de l'étape : §6.3, dernier point).
- **L'en-tête d'une bande** : le bouton replier / déplier (`aria-expanded`, `aria-controls` désignant la zone des cellules, nom accessible « Replier le couloir X » / « Déplier le couloir X »), le nom, le nombre d'affaires
  **visibles** de la bande (sommeil compris, comme le board), l'icône de nature (`Filter` règle, `ListChecks` sélection) et `Link2` si le couloir est importé. Un couloir **vide** dit « Aucune affaire dans ce couloir » dans sa zone.
  L'en-tête est **collant horizontalement** (`sticky left-0`) : sous le palier large, il reste visible quand le board défile.
- **Replier.** Qui peut écrire les affaires du channel (la capacité du bloc, `useRefus`) **replie pour tout le monde** par `lane_set_collapsed` — optimiste, retour arrière si la base refuse. Qui ne le peut pas **déplie pour sa session
  seule** : `sessionStorage`, clé `p2enjoy-crm.couloirs.<channel>`, la liste des couloirs dépliés à la main (catégorie 2 de `CLAUDE.md` §11, rien de persistant) ; l'état partagé n'est pas touché. Le focus reste sur le bouton ;
  l'annonce `role="status"` dit « Couloir replié » ou « Couloir déplié ».
- **Les affaires d'un couloir** viennent de `board_lane_assignment` (une réponse, celle de la base) : la carte ne **calcule** jamais son couloir. Une carte absente de la réponse (créée depuis la lecture) est **hors couloir** jusqu'à la relecture ; le
  déplacement d'étape optimiste **garde** la carte dans son couloir (l'appartenance ne change que par la relecture), et la relecture suit chaque geste qui peut la changer (déplacement d'étape, création, sommeil).
- **Textes** : clés `lanes.*` de `webapp/src/i18n/fr.ts`, jamais en dur. **Design system** : section nouvelle `docs/DESIGN_SYSTEM.md` §5.118.
- **Preuves de T2** : unitaires (`couloirs.test.ts`, `Board.test.tsx` étendu), E2E souris et clavier sur un channel qui porte des couloirs (`e2e/ui/couloirs-board.spec.ts`), captures aux quatre paliers observées. **Le jeu de démonstration** (§10, `docs/SPEC-seed.md` §59) est la tranche T4, livrée : **ce qui se LIT** (les bandes et leur ordre, « Hors couloir », la rangée d'en-têtes unique, le repli que la lectrice déplie pour sa session, l'échec de la lecture, les quatre paliers) se prouve sur le **channel « Couloirs » du jeu** (dix affaires, quatre couloirs, quatre hors couloir), **sans y écrire** ; **ce qui ÉCRIT** (replier et déplier, partagé) et le nom de 60 caractères se prouvent sur un **channel jetable** de `studio-web` (`e2e/ui/couloirs-jetable.ts`), créé pour le test et retiré avec ses affaires et ses couloirs préfixés « ZZ 130 », conformément à `docs/SPEC-seed.md` §59.4. *Avant T4, ces preuves créaient leurs couloirs sur `maintenance`, sous le verrou de campagne : choix assumé le 2026-11-29 (décision 1033), le channel du jeu n'existant pas encore. Révisé par `CRM-130` T4, décision 1069 : `maintenance` n'est plus employé, et le channel jetable que la décision 1033 avait écarté (« il changerait, le temps du test, les comptes des harnais ») est adopté pour ce qui écrit — le §59.4, plus précis, le prescrit, Playwright joue un seul worker, un fichier après l'autre, et aucun harnais qui compte les channels ne s'exécute pendant ce temps.*

## 7. Créer, modifier, ranger : les gestes de l'écran

### 7.1 Le menu du board

Dans la barre du board : **« Couloirs »** ▸ « Nouveau couloir… » · « Importer un couloir… ». Sur l'en-tête d'une bande : **menu** ▸ « Modifier », « Monter »,
« Descendre », « Retirer de ce channel » (couloir importé) ou « Supprimer » (couloir de ce channel), « Ajouter des affaires » (couloir manuel).

### 7.2 Un couloir automatique

« Nouveau couloir » ▸ « Par règle » : un **nom** et le **formulaire de la règle**, qui **réemploie les contrôles de filtres de la vue liste** (étape, étiquette, recherche, champs
communs) et ajoute « Sans activité depuis … jours ». Un **aperçu** dit combien d'affaires **de ce channel** la règle retient (`lane_rule_preview`) avant d'enregistrer ; le formulaire
refuse une règle vide avec son motif. Créer sur le **track** ou l'**espace** (portée générale) est un choix du même formulaire.

### 7.3 Un couloir manuel

« Nouveau couloir » ▸ « Par sélection » ouvre le **mode sélection** : une **case à cocher** apparaît **sous la carte** de chaque affaire du board (« cases à cocher sous la vue »,
décision 860), une barre fixe dit « N affaires sélectionnées », porte le champ **nom** et **« Créer le couloir »**. Le même mode sert « Ajouter des affaires » à un couloir existant
et « Sortir du couloir » (`lane_unplace`). L'exclusivité est dite avant le geste lorsqu'elle s'applique : « 2 de ces affaires quitteront leur couloir actuel ».

### 7.4 L'import

« Importer un couloir… » liste les couloirs de portée `track` (de ce track) et `workspace` **pas encore liés** à ce channel, avec leur nature et le nombre de channels qui les
utilisent. L'import s'ajoute **sous** les couloirs du channel. Si le couloir est manuel et que certains de ses membres sont déjà dans un autre couloir manuel de ce channel, le geste
est **refusé** (décision 1009, point 1), avec le nombre d'affaires en conflit.

### 7.5 Droits

La règle est **en base** (`CLAUDE.md` §10) ; l'écran n'en est que le miroir (commandes éteintes avec leur motif, jamais le seul garde). Voir le §8 et les questions 2 et 3 du §13.

### 7.6 La tranche T3 en détail — précisions posées avant le code (2026-11-29, session `p2enjoy-crm-06`)

*Ce qui suit ne révise ni le §5 ni le §7.1 à §7.5 : il fixe ce que ceux-ci laissaient à l'implémentation de T3, après lecture des briques existantes (`docs/DESIGN_SYSTEM.md` §5.13, §5.50, §5.62, §5.84, §5.113 ; `ListeCards.tsx`, `PanneauFiltresCommuns.tsx`, `ConfirmationArchivage.tsx`, `lib/roles.ts`). **Connecteur MCP : sans objet nouveau** — chaque geste ci-dessous est celui d'un outil du §9, dont T5 reprend les noms ; ni famille nouvelle, ni migration.*

**Formes de surface** (le design system n'a aucune modale ; `CLAUDE.md` §4 et §22) :
- **Un menu est un panneau flottant ancré à sa commande**, le patron du menu des espaces (`docs/DESIGN_SYSTEM.md` §5.113) : `role="menu"`, lignes `role="menuitem"`, `aria-haspopup="menu"`, `aria-expanded`, `aria-controls` ; `Entrée`, `Espace` ou `↓` ouvre et porte le focus sur la première ligne active ; `↑` `↓` `Début` `Fin` parcourent ; `Échap` referme et rend le focus au bouton ; `Tab` referme et laisse le focus suivre ; un clic hors du panneau le referme. **Une ligne éteinte reste dans le menu**, en `aria-disabled="true"` (jamais retirée : le menu ne change pas de forme selon le rôle), et le motif est en tête du panneau.
- **Un formulaire et une confirmation vivent dans le flux du document**, sous la barre du board (le patron de « Nouvelle affaire », §5.50) : focus entrant dans le premier champ (la confirmation : sur son bouton, comme `ConfirmationArchivage`), rendu **à la commande qui les a ouverts**, `Échap` referme comme « Annuler ». **Une seule surface est ouverte à la fois** (formulaire, import, confirmation ou mode sélection) : en ouvrir une referme l'autre, sans rien perdre qui n'ait été validé.

**La barre du board.** Un bouton **« Couloirs »** (icône Lucide `Rows3`, secondaire, 40 px) rejoint la barre de « Nouvelle affaire » et du filtre de sommeil, **après** eux ; il ouvre le menu **« Nouveau couloir par règle… » · « Nouveau couloir par sélection… » · « Importer un couloir… »** (§7.1 : le sous-menu « Nouveau couloir » du §7.1 se rend à plat, deux lignes, parce qu'un menu à deux niveaux demande un parcours clavier que le design system n'a pas décrit). **Il est rendu à tous les rôles** : un lecteur l'ouvre et lit les trois lignes éteintes avec le motif de lecture seule de la page (`MotifLectureSeule`) ; la base refuse (§8).

**Le menu d'une bande.** L'en-tête d'une bande reçoit, **après** ses icônes, un bouton **« Actions du couloir X »** (`MoreHorizontal`, 40 × 40, `shrink-0` : sous 768 px le nom cède la place avant lui). Les lignes, dans cet ordre, selon le couloir :

| Ligne | Pour | Geste | Éteinte quand |
|---|---|---|---|
| « Modifier… » | tout couloir | ouvre le formulaire pré-rempli | couloir de portée `track` ou `workspace` et la personne n'est pas administratrice de l'espace ; ou pas de droit d'écriture sur le channel |
| « Monter » / « Descendre » | tout couloir | `lane_reorder` | le couloir est le premier / le dernier ; ou pas de droit d'écriture sur le channel |
| « Ajouter des affaires… » | couloir **manuel** | ouvre le mode sélection « ajouter » | pas de droit d'écriture sur le channel |
| « Sortir des affaires… » | couloir **manuel** | ouvre le mode sélection « sortir » | le couloir est vide ; ou pas de droit d'écriture |
| « Retirer de ce channel » | couloir **importé** (`track`, `workspace`) | `lane_unlink`, **sans confirmation** (le couloir reste défini ailleurs, §13 question 5) | pas de droit d'écriture sur le channel |
| « Supprimer… » | couloir de portée `channel` | ouvre la confirmation | pas de droit d'écriture sur le channel |
| « Supprimer pour tous les channels… » | couloir **importé** | ouvre la confirmation qui **nomme le nombre de channels** (§13 question 5) | la personne n'est pas administratrice de l'espace |

*Le §7.1 ne nommait pas « Sortir des affaires » (il n'y est que dans le §7.3) ni « Supprimer pour tous les channels » (il n'est que dans le §13, question 5) : ce sont les deux entrées que ces phrases appelaient, posées ici une fois.* Le droit « d'écriture sur le channel » que l'écran lit est celui que la page porte déjà (`useRefus`) ; **« administratrice de l'espace »** est `estAdministrateur(useRoleWorkspace)` (`lib/roles.ts`). **Ces deux lectures sont une aide d'interface, jamais le garde** (`CLAUDE.md` §10) : la base applique le §8 et le §5.4, et la preuve le montre par requête directe.

**Le formulaire « par règle »** (créer ou modifier) :
- **Champs** : « Nom » (obligatoire, 60 caractères au plus, le compteur d'un nom long ne bloque pas la saisie : c'est le champ qui est borné) ; « Portée » — trois choix, **« Ce channel »** (par défaut), **« Tout le track »**, **« Tout l'espace »** — ; « Étape » (la liste des étapes du workflow du channel, plus « Toutes ») ; « Étiquette » (le catalogue de l'espace, rendu dès qu'il n'est pas vide, plus « Toutes ») ; « Recherche » (200 caractères au plus) ; les **champs communs** (le panneau `PanneauFiltresCommuns` **tel quel**, avec ses champs et son format de filtre) ; « Sans activité depuis… jours » (entier de 1 à 3650, vide = sans critère). Les contrôles sont **ceux de la barre de filtres de la vue liste**, mêmes libellés, mêmes `label` et mêmes tailles ; aucune seconde implémentation des filtres.
- **La règle envoyée** n'a que les clés posées (`step_id`, `label_id`, `search`, `common_fields`, `inactive_for_days`, `time_zone`) ; `time_zone` est celui de l'espace et n'est envoyé **que si** `common_fields` est non vide. Une portée **`track` ou `workspace`** n'est offerte qu'aux administrateurs (les deux choix sont éteints pour les autres, avec leur motif) ; **elle ne se modifie pas** après la création (§4.1) : en modification, la portée est **dite**, non éditable.
- **La règle vide est refusée dès l'écran**, avec son motif visible sous le formulaire (« Choisissez au moins un critère : une règle vide retiendrait toutes les affaires du channel »), « Enregistrer » restant éteint — comme le titre blanc de « Nouvelle affaire » (§5.50), un champ requis, non un droit calculé. La base reste le garde (`invalid_rule`).
- **L'aperçu** (`lane_rule_preview`) dit, en région `role="status"`, « Cette règle retient N affaires de ce channel » (« 1 affaire ») ; il est **relu à chaque changement d'un critère**, **sauf** « Recherche » et « Sans activité » qui se valident par `Entrée` ou en **quittant le champ** (comme la recherche de la vue liste : aucune temporisation à régler) ; une réponse **périmée est ignorée** (seule la dernière demande s'affiche) ; un échec dit « L'aperçu n'a pas pu être calculé » sans empêcher d'enregistrer. Il ne compte que les rattachements **de ce channel** ; en portée générale, le formulaire ajoute que « les autres channels qui l'importent auront leur propre effectif ».
- **Une règle d'étape propre à un workflow** : en portée `track` ou `workspace`, le formulaire écrit sous « Étape » que *l'étape est celle du workflow de ce channel ; dans un channel d'un autre workflow, cette règle ne retiendra rien*.
- **Modifier un couloir importé** : le formulaire écrit en tête « Ce couloir est utilisé par N channels : le modifier le modifie pour tous » (`channel_count` de `board_lanes`) ; un seul channel (« N = 1 ») ne l'écrit pas. **Modifier un couloir manuel** n'édite que son nom (`rule_on_manual_lane` n'est jamais atteint par l'écran). L'envoi ne porte que ce qui a changé ; **aucun changement : « Enregistrer » éteint**.
- **Pendant l'envoi**, le bouton dit « Création… » / « Enregistrement… » et est éteint ; **un refus** s'écrit sous le formulaire, `role="alert"`, la saisie conservée (§5.50) ; **un succès** referme le formulaire, **relit les couloirs** (`relire`, T2), annonce « Couloir « X » créé » / « enregistré » et rend le focus au bouton qui a ouvert le formulaire.

**Le mode sélection** (« par sélection », « ajouter », « sortir ») :
- **Une case à cocher apparaît sous chaque carte visible du board** (toutes bandes, « Hors couloir » comprise ; une bande repliée n'en montre pas, ses cartes n'étant pas atteignables) ; son nom accessible est « Sélectionner « {titre} » ». **Le glisser-déposer d'étape est suspendu** tant que le mode est ouvert (les poignées sont masquées, pour qu'un clic sur une case ne parte jamais en glissement) ; le mode le dit dans sa barre.
- **La barre du mode est dans le flux, collante en bas de la fenêtre** (`sticky bottom-0`, après le board : elle ne recouvre jamais la dernière carte) : `role="region"` nommée « Sélection d'affaires », `--color-surface`, bordure `--color-border`, `--radius-lg`. Elle porte : le **compte** « N affaires sélectionnées » (`role="status"`, « Aucune affaire sélectionnée », « 1 affaire sélectionnée »), puis selon le mode — **« par sélection »** : le champ « Nom », « Créer le couloir », « Annuler » ; **« ajouter »** : « Ajouter N affaires au couloir X » (« Ajouter 1 affaire »), « Annuler » ; **« sortir »** : « Sortir N affaires du couloir X », « Annuler ». Sous 768 px la barre **se replie en colonne** (compte, champ, boutons), sans défilement horizontal.
- **« Par sélection » crée toujours un couloir de portée `channel`** (`lane_create` avec `p_placements`, §5.4) ; un couloir manuel **général** n'est pas créé par l'écran : il l'est par le connecteur ou l'API, puis s'importe et se garnit par « Ajouter des affaires ». **Zéro affaire sélectionnée est permis** (un couloir manuel vide, qu'on remplira ensuite) et la barre le dit : « Le couloir sera créé vide ».
- **En mode « ajouter »**, une carte **déjà dans ce couloir** est cochée et éteinte, nommée « Déjà dans ce couloir » ; **l'exclusivité est dite avant le geste** (§7.3) : « 2 de ces affaires quitteront leur couloir actuel » compte les cartes sélectionnées dont le couloir courant (celui de `board_lane_assignment`) est **un autre couloir manuel**. Les cartes d'un couloir **automatique** ou hors couloir ne sont pas comptées (elles ne quittent aucun couloir manuel : le manuel prime, §5.1). En mode **« sortir »**, seules les cartes **de ce couloir** portent une case.
- **Au clavier** : les cases sont des `input type="checkbox"` natifs (`Tab`, `Espace`) ; **`Échap` quitte le mode** et rend le focus à la commande qui l'a ouvert ; le focus entre dans le champ « Nom » (« par sélection ») ou sur la première case (« ajouter », « sortir »). Le geste enregistré est **tout ou rien** (`lane_place` / `lane_unplace`, §5.4) ; un refus se dit dans la barre (`role="alert"`) et **la sélection est conservée**.
- **Un succès** quitte le mode, relit les couloirs, annonce « 3 affaires ajoutées au couloir « X » » / « sorties du couloir « X » » / « Couloir « X » créé avec 3 affaires ».

**L'import.** « Importer un couloir… » ouvre, dans le flux, **la liste** de `lane_import_candidates` : par ligne, le **nom**, l'icône et le texte de **nature** (« Par règle », « Par sélection »), la **portée** (« Du track », « De l'espace »), « Utilisé dans N channels » (le nombre **total**, jamais un nom, §5.4) et un bouton **« Importer »** qui exécute `lane_import` — **un geste par ligne**, sans case ni validation d'ensemble. Le couloir s'ajoute **sous** les autres (§7.4) ; un succès referme le panneau, relit, annonce « Couloir « X » importé ». Un **conflit** (`lane_import_conflict`) laisse le panneau ouvert et écrit sous la ligne « N de ses affaires sont déjà dans un autre couloir manuel de ce channel : l'import est refusé » (`N` est le `detail` de l'erreur, §5.4). **État vide** : « Aucun couloir à importer : ceux du track et de l'espace sont déjà dans ce channel, ou n'existent pas encore. » **État de chargement** : `Skeleton` de trois lignes ; **échec de lecture** : message et « Réessayer ».

**La confirmation de suppression.** Dans le flux, par `ConfirmationArchivage` (focus sur le bouton de danger, `Échap` referme, « Annuler »). **Couloir de portée `channel`** : « Supprimer le couloir « X » ? » — « Les affaires ne sont pas touchées : elles reviennent hors couloir ou dans un autre couloir. Une sélection manuelle est perdue. » **Couloir importé, pour tous** : « Supprimer le couloir « X » pour tous les channels ? » — « Ce couloir est utilisé par **N channels**. Le supprimer le retire de tous. Les affaires ne sont pas touchées. » (N est `channel_count`, §13 question 5 ; le pluriel est une clé, `CLAUDE.md` §23). Le bouton dit « Supprimer ».

**Réordonner.** « Monter » place le couloir **juste avant son voisin du dessus** : `p_after` est le couloir **deux rangs plus haut**, ou nul (en tête) si le couloir est le deuxième ; « Descendre » le place **juste après son voisin du dessous** (`p_after` est ce voisin). L'ordre est celui de `board_lanes` **tel qu'affiché** ; si `p_after` n'est plus lié au channel (un autre écran l'a retiré entre-temps), la base répond `lane_not_linked` et l'écran le dit ; **dans tous les cas il relit** les couloirs, et annonce « Couloir « X » monté, position N sur M ». Aucun glisser-déposer des couloirs (§12).

**Les refus, traduits** (`role="alert"`, jamais le code brut) :

| Refus de la base | Texte |
|---|---|
| `lane_name_taken` | « Un couloir porte déjà ce nom. » |
| `invalid_rule` | « Cette règle n'est pas valide. » (le formulaire a déjà écarté la règle vide) |
| `42501` | « Vous n'avez pas le droit de faire ce geste. » |
| `lane_not_found` | « Ce couloir n'existe plus. » (puis relecture : la bande disparaît) |
| `lane_already_linked` | « Ce couloir est déjà dans ce channel. » (puis relecture) |
| `lane_import_conflict` | le texte de l'import ci-dessus, avec `N` |
| `placement_not_linked`, `placement_not_in_channel`, `not_manual` | « La sélection ne peut pas être enregistrée : le board a changé. Relisez-le. » (puis relecture, **sélection conservée si elle est toujours valable**) |
| tout autre | « Le geste n'a pas pu être enregistré. Réessayez. » — jamais le message de la base |

**Annonces** : la région vivante du board (T2) porte `live.lanes.*` : créé, enregistré, supprimé, retiré, importé, monté, descendu, ajouté, sorti — et **chaque refus**. **Textes** : `lanes.menu.*`, `lanes.form.*`, `lanes.select.*`, `lanes.import.*`, `lanes.delete.*`, `lanes.error.*` de `webapp/src/i18n/fr.ts`, jamais en dur ; les guillemets français d'un texte nouveau sont encadrés d'espaces **insécables** (`docs/DESIGN_SYSTEM.md` §5.51).

**Découpage du code** (une responsabilité par fichier) : `webapp/src/lib/couloirs-ecriture.ts` (la logique pure : règle depuis le formulaire, `p_after` d'un déplacement, effectif d'exclusivité, traduction des refus) ; `MenuCouloirs.tsx` (le panneau de menu, partagé entre le bouton « Couloirs » et celui d'une bande) ; `FormulaireCouloir.tsx` ; `ImportCouloir.tsx` ; `BarreSelection.tsx` ; `Board.tsx` ne porte que le **mode** (un état : fermé, formulaire, import, confirmation, sélection) et la case sous la carte.

**Design system** : section nouvelle `docs/DESIGN_SYSTEM.md` §5.119, écrite avec la tranche (le menu, la barre du mode, la ligne d'import, la case sous la carte, les icônes `Rows3` et `MoreHorizontal` ; **aucune couleur, aucun jeton nouveaux**).

**Preuves de T3** : unitaires — `couloirs-ecriture.test.ts` (règle depuis le formulaire, bornes de `inactive_for_days` 0 / 1 / 3650 / 3651, règle vide, `p_after` aux extrémités, effectif d'exclusivité, chaque refus traduit), `FormulaireCouloir.test.tsx`, `MenuCouloirs.test.tsx` (clavier complet, lignes éteintes), `BarreSelection.test.tsx`, `Board.test.tsx` étendu — ; **E2E** `e2e/ui/couloirs-gestes.spec.ts` — **souris** : créer par règle avec son aperçu, créer par sélection, ajouter, sortir, importer (et le conflit), modifier, monter, descendre, retirer, supprimer un couloir de channel, supprimer un couloir général après sa confirmation nommant les channels ; **clavier** : le menu entier, le formulaire, le mode sélection par `Espace`, `Échap` à chaque niveau ; **refus d'autorisation directs, jetons réels** — une lectrice qui crée, un business developer qui crée un couloir de portée `workspace`, ce même business developer qui supprime un couloir général, une personne d'un autre espace qui importe — **et la même chose à l'écran** (lignes éteintes avec leur motif) ; captures aux quatre paliers du formulaire, de la barre de sélection, du menu ouvert et de la confirmation, **observées** (`CLAUDE.md` §16). **Les couloirs de ces preuves** sont créés et retirés par les fonctions du §5.2, **sur un channel jetable de `studio-web`** (six affaires sur trois étapes, `e2e/ui/couloirs-jetable.ts`), sous des noms préfixés « ZZ 130 » ; le channel, ses affaires et ses couloirs sont retirés après chaque test. Les gestes écrivent (l'exclusivité d'un couloir manuel retire une affaire d'un autre) : ils ne touchent **jamais** le channel « Couloirs » du jeu (`docs/SPEC-seed.md` §59.4). Un couloir **général** créé par une preuve est retiré avec ses liens (`lane_delete`), et le second channel d'un import (le scénario « supprimer pour tous les channels nomme deux channels ») est un **second channel jetable** du même track, retiré avec le premier. *Révisé par `CRM-130` T4, décision 1069 : les preuves travaillaient sur `maintenance` (sous le verrou de campagne) et leur second channel était un channel existant de `studio-web`, « jamais un channel créé pour l'essai » ; le jeu existe, et son §59.4 prescrit le channel jetable pour ce qui écrit.*

### 7.7 La tranche T3 telle que livrée — ce que l'écriture a changé (2026-11-29, décision 1047)

*Ce qui suit ne révise ni le §5 ni le §7.1 à §7.6 : il dit ce que le code a dû trancher en les lisant, et pourquoi.*
- **La barre du mode sélection est `fixed`, non `sticky`** (§7.6 disait « collante, `sticky bottom-0` »). Constaté sur la capture : le `<main>` de la coquille est un conteneur de
  défilement (`overflow-x-auto`) qui ne défile pas verticalement, et un `sticky` s'y colle au bas du contenu, hors de vue sous trente cartes. La barre est `fixed` au bas de la
  fenêtre, alignée sur la colonne de contenu par un **emplacement dans le flux** qui lui réserve sa place ; elle ne recouvre jamais la dernière carte. En `z-10`, sous le guide
  flottant (`docs/DESIGN_SYSTEM.md` §5.49).
- **Icônes** : le menu d'une bande porte `Ellipsis` (le « … » du fil, §5.62 du design system — `MoreHorizontal` en est l'ancien nom), « Sortir des affaires » `Minus` (paire de `Plus`),
  « Retirer de ce channel » `Unlink` (comme le retrait d'un rattachement). `Rows3` est la seule icône nouvelle.
- **Le nom accessible du bouton d'une bande est « Actions du couloir {nom} »**, sans guillemets (le nom d'un couloir peut en porter).
- **« Utilisé dans aucun channel »** à zéro : un couloir de track ou d'espace qu'aucun channel n'emploie encore (`channel_count` vaut le nombre **total**, §5.4) ; jamais « 0 channels ».
- **La règle enregistrée se lit sous la RLS de la personne** (`lanes.rule`), pour pré-remplir la modification d'un couloir de règle ; un couloir qu'on ne lit plus rend `lane_not_found`.
- **Le fuseau de l'espace** (`workspaces.timezone`) est lu avec le formulaire. S'il ne peut pas l'être, un critère « champs de l'affaire » ne peut pas s'envoyer — le formulaire le dit
  (« Le fuseau de l'espace n'a pas pu être lu… ») au lieu de deviner « Europe/Paris ».
- **Un geste sans surface** (monter, descendre, retirer) écrit son refus dans un bandeau `role="alert"` sous la barre, et relit les couloirs dans tous les cas ; **supprimer et retirer**
  rendent le focus au bouton « Couloirs » (la bande qui portait la commande disparaît à la relecture).
- **Découpage** : `lib/couloirs-ecriture.ts`, `MenuCouloirs.tsx`, `FormulaireCouloir.tsx`, `ImportCouloir.tsx`, `BarreSelection.tsx` ; `Board.tsx` ne porte que le mode et la case sous la carte, et
  reçoit de la route (`ProprietesGestesCouloirs`) le track, l'espace et si la personne administre — **une aide d'interface** : la base décide (§8). Sans ces propriétés, le board d'avant T3
  est inchangé.
- **Revue de `p2enjoy-crm-06` (2026-11-29, décision 1049).** **F2 — « Modifier » part de la règle ENREGISTRÉE** et ne réécrit que les clés que la personne a changées (`regleModifiee`) : le `time_zone` stocké est
  gardé (le jour d'un champ date et heure ne change pas en silence), une règle sans fuseau n'en reçoit pas, le filtre d'un champ archivé — que le formulaire ne propose plus — n'est pas supprimé, et « Enregistrer »
  reste éteint sans changement. Le fuseau de l'espace n'est posé que s'il manquait à des filtres de champ que la personne vient d'écrire. **F3** : une lecture qui garnit le formulaire (étiquettes, champs de l'affaire,
  règle enregistrée) qui échoue le dit, avec « Réessayer ». **F4** : la confirmation « pour tous » relit les couloirs à son ouverture et dit le nombre de channels lu. **F5** : l'E2E prouve « 2 channels » et la
  disparition des deux bandes. Les lectures `board_lanes` et `board_lane_assignment` étaient lentes sur un channel à règles (INC-381, close par la migration `0210`, décision 1054) : les relectures de preuve attendent 30 s, délai à ramener à 5 s après une campagne complète rejouée avec la `0210`.
- **Preuves** : 161 tests unitaires propres à T3 (49 + 34 + 10 + 36 + 32), `e2e/ui/couloirs-gestes.spec.ts` (14 : souris, clavier, refus par requête directe avec les jetons de la lectrice et du
  business developer, quatre paliers), captures `docs/captures/CRM-130/couloirs-{menu,formulaire,selection,menu-bande,confirmation}-*.jpg` observées. **Non prouvé par l'E2E** : « une personne
  d'un autre espace qui importe » — la preuve d'API de T1 (`e2e/api/couloirs.spec.ts`) et pgTAP `0194` le prouvent, hors interface, là où le refus est appliqué.

## 8. Qui lit, qui écrit — en base

*Réponses du responsable du 2026-11-26 (décision 1009, points 2, 3 et 5) : toutes les recommandations sont retenues ; la dernière colonne dit ce que la base applique.*

| Geste | Règle (RLS et fonctions) | Réponse du responsable |
|---|---|---|
| lire les couloirs d'un channel | tout membre qui lit le channel (`app.can_read_channel`) | — (ferme) |
| lire le catalogue d'import d'un track / de l'espace | qui lit le track (`app.can_read_track`) / tout membre de l'espace | — (ferme) |
| créer, modifier, supprimer un couloir de portée `track` ou `workspace` | **administrateur de l'espace** (`app.is_workspace_admin`) | ferme : un couloir général touche plusieurs channels |
| créer, modifier, supprimer, importer, réordonner un couloir de portée `channel` | **l'administrateur de l'espace** (`app.is_workspace_admin`) **ou** qui écrit les affaires du channel (`app.can_write_channel`) | retenu (point 3) |
| placer / sortir une affaire d'un couloir manuel | qui **écrit l'affaire** (`app.can_write_card`) ; le geste ne touche que le rattachement de cette affaire | — |
| replier / déplier (état partagé) | qui écrit les affaires du channel (`app.can_write_channel`) ; un lecteur déplie pour sa seule session | retenu (point 2) |

Privilèges explicites (`revoke all` puis `grant`), **aucun pour `anon`**. Les écritures passent par les fonctions du §5.2 ; `select` seul est ouvert en lecture directe. **Preuves de refus** par
requête directe, jetons réels : un lecteur qui crée, un business developer qui crée un couloir de portée `workspace`, une personne d'un autre espace qui lit ou importe, un import dans un
channel d'un autre track.

## 9. Le connecteur MCP — famille existante `structure` (décision 861, point 2)

**Question 1 du `CLAUDE.md` : oui** — le connecteur **voit** les couloirs existants et **aide à les créer** (exemple du responsable : « fais-moi, dans tel track, tel channel, un couloir de toutes
les affaires froides depuis plus de six mois »). **Question 2 : famille existante `structure`**, actions `read`, `create`, `update`, `delete` (le vocabulaire anglais de `INC-286` lot 1, livré par `db0862f0` ; la décision 861 les nommait en français) ; **aucune migration de la liste fermée**
(`docs/SPEC-mcp.md` §6.1, §7.1). Les outils s'inscrivent à `docs/SPEC-mcp.md` §9.2 (tranche dédiée, `CRM-104` étant livrée) ; **la liste définitive — ancres, arguments, refus, preuves — est fixée par `docs/SPEC-mcp.md` §9.2 « Les couloirs du board » (2026-11-29, décision 1032)**, dont le tableau ci-dessous est le résumé :

| Outil | Action | Ce qu'il appelle |
|---|---|---|
| `crm_lane_list` | `read` | `board_lanes`, `board_lane_assignment` — les couloirs d'un channel, leur règle traduite en clair, leurs effectifs |
| `crm_lane_rule_preview` | `read` | `lane_rule_preview` — combien d'affaires une règle retiendrait, avant de créer |
| `crm_lane_create` | `create` | `lane_create` (règle, ou liste d'affaires pour un manuel) |
| `crm_lane_import` | `create` | `lane_import` |
| `crm_lane_update` | `update` | `lane_update`, `lane_place`, `lane_unplace`, `lane_reorder` |
| `crm_lane_delete` | `delete`, `destructiveHint` | `lane_delete`, `lane_unlink` |

La **base refuse** ce que la matrice ouvrirait à tort (§8) ; l'outil traduit le refus. Le connecteur **ne replie pas** un couloir (un état d'écran partagé). **Dépendance levée** : l'unité `INC-286`
lot 1 (le connecteur en anglais) est livrée au dépôt (`db0862f0`) ; la tranche T5 s'écrit **sur** son vocabulaire (`docs/SPEC-mcp.md` §19), les noms définitifs étant posés une seule fois.

## 10. Le seed, le manuel et le design system

- **Seed** (`CLAUDE.md` §8 ; **écrit : `docs/SPEC-seed.md` §59**, 2026-11-28) : le jeu démontre chaque nature et chaque geste **dans un channel que les preuves existantes du board n'emploient pas**
  (le board de `grands-comptes` sert `scripts/verify-board.sh` et plusieurs E2E : des couloirs y changeraient leurs captures et leurs comptages) — un couloir par règle (étape), un manuel (deux
  affaires), un couloir de track importé dans un second channel du même track, un couloir replié, et au moins une affaire hors couloir. Créés **par les fonctions du §5.2**, comme l'application les emploie.
- **Manuel** (`docs/manual.md`, `docs/SPEC-manual.md`) : une section du chapitre du board — qu'est un couloir, par règle ou par sélection, importer, replier, l'exclusivité, ce qu'un couloir ne fait pas ;
  captures renouvelées aux quatre paliers. **Précisé le 2026-11-29 (décision 1034), pour T4.** Le chapitre est le **9, « L'affaire… »**, qui porte déjà « Le tableau kanban d'un channel » (§9.10) : une **section nouvelle
  immédiatement après**, « Les couloirs d'un tableau » (identifiant `les-couloirs-d-un-tableau`) ; les sections suivantes du chapitre (« La vue liste d'un channel »…) se renumèrent, et `npm run manuel:liens` recalcule les renvois
  (`docs/SPEC-manual.md` §10 bis). Elle écrit, **à partir du comportement réel** et des captures de `docs/captures/CRM-130/` : (1) *ce qu'est un couloir* et **ce qu'il ne change pas** (la carte, ses droits, la vue liste) ;
  (2) *lire un tableau à couloirs* — la bande « Hors couloir », la rangée d'en-têtes unique, le nombre d'affaires, l'icône de nature, le lien d'un couloir importé ; (3) *plier et déplier* — pour tout le monde si vous écrivez les
  affaires du channel, pour vous seul sinon ; (4) *créer un couloir par règle*, avec l'aperçu, les critères, la règle vide refusée, « Sans activité depuis… jours » ; (5) *créer un couloir par sélection*, les cases sous les cartes, la barre,
  l'**exclusivité** dite avant le geste ; (6) *importer un couloir* du track ou de l'espace, le conflit et son motif ; (7) *ordonner, modifier, retirer, supprimer* — et la confirmation qui nomme le nombre de channels ;
  (8) *qui peut quoi* (§8, en une table lisible, sans nom de fonction) ; (9) **la règle de départage** en trois phrases (le manuel prime, puis l'ordre, sinon hors couloir). **Une ligne de plus dans la table du §12 de `docs/SPEC-manual.md`**
  (`CRM-130` → chapitre 9, section `les-couloirs-d-un-tableau`), **dans le même changement que la section** — jamais avant, la preuve du §16 exigeant que l'identifiant existe. **Le chapitre 33** (« Ce que l'assistant sait
  faire ») reçoit, avec la tranche T5, une puce « Couloirs » : *consulter* les couloirs d'un channel et prévisualiser une règle ; *ajouter* un couloir ou en importer un ; *modifier* ; *supprimer* ou retirer d'un channel
  — sans repli (§9), et sans valeur de fonction ni de colonne. Aucune adresse interne, aucune clé, aucune valeur réelle (`CLAUDE.md` §7).
- **Design system** (`docs/DESIGN_SYSTEM.md`, section nouvelle, écrite avec la tranche T2) : la bande, son en-tête, l'état replié, « Hors couloir », la barre du mode sélection, les icônes, les jetons
  (aucune couleur nouvelle : couleurs de la charte, jamais seules à porter l'information), les textes `lanes.*` centralisés (`docs/DAT.md` §23), un texte long pour l'essai de débordement.

## 11. Tranches, et ce que chacune livre

| Tranche | Contenu | Preuves |
|---|---|---|
| **T1** | Migration (tables, contraintes, déclencheurs, RLS, fonctions du §5.2), types régénérés | pgTAP (invariants, exclusivité, portées, refus par requête directe), API |
| **T2** | Le board lit et rend les couloirs ; repli partagé ; « Hors couloir » ; états | unitaires, E2E souris et clavier, captures aux quatre paliers, DS |
| **T3** | Créer, modifier, supprimer, importer, réordonner ; mode sélection ; aperçu de règle (détail : §7.6) | unitaires, E2E souris et clavier, refus d'autorisation directs |
| **T4** | Seed, manuel, DS, textes ; harnais (`verify-couloirs.sh`) | seed démontre chaque geste ; `verify-manual` |
| **T5** | Outils MCP (après `INC-286` lot 1) | tests MCP contre un vrai client ; matrice ; refus par la base |

**Definition of Done de l'unité** : toutes les tranches ; unitaires, pgTAP, API et E2E propres à chaque tranche ; refus d'autorisation par requête directe ; captures aux quatre paliers observées ;
seed ; manuel ; DS ; changelog `[Non publié]` ; contrat de déploiement (migration à appliquer) ; backlog à l'état réel.

## 12. Ce que `CRM-130` ne fait pas

La **vue liste** n'a aucun couloir. Aucune **revue**, aucun **sous-budget**, aucune règle métier par couloir. Aucun couloir **créé par le produit** (trimestre ou autre générateur). Aucune indication
« **aussi retenue par** » sur la carte. Aucun **glisser-déposer vers un couloir**. Aucune **règle « l'un ou l'autre »** dans un seul couloir. Aucun couloir sur l'écran « Ma journée » ou le carnet.

## 13. Réponses du responsable — décision 1009 (2026-11-26) : toutes les recommandations de la session sont retenues

*Les six questions posées par la session le 2026-11-26 (décision 1007) sont répondues ; **le code est débloqué**. Les réponses sont reprises dans le corps de la spécification (§3, §4.3, §5.3, §7.4, §8).*

1. **Import d'un couloir manuel dont des membres sont déjà dans un autre couloir manuel du channel** : l'import est **refusé**, et le message nomme le nombre d'affaires en conflit (l'exclusivité du §4.3 interdit de les mettre dans deux couloirs).
2. **Qui replie ou déplie pour tout le monde** : qui écrit les affaires du channel ; un lecteur déplie pour sa seule session (`sessionStorage`).
3. **Qui crée, modifie, supprime un couloir de portée `channel`** : l'administrateur de l'espace **ou** qui écrit les affaires du channel ; les portées `track` et `workspace` restent réservées à l'administrateur.
4. **Une affaire « froide »** : le temps depuis son **dernier événement** (`card_events`), à défaut depuis sa **création** (§3).
5. **Supprimer un couloir général encore utilisé ailleurs** : l'administrateur seul, **après une confirmation qui nomme le nombre de channels** qui l'emploient ; le simple retrait d'un channel reste un geste à part.
6. **Visibilité** : un couloir **ne change rien** à ce que le board montre (sommeil, archive, corbeille inchangés ; §5.3).

**Connecteur MCP** (`CLAUDE.md`, « Toute fonctionnalité pose la question du connecteur MCP ») : **les deux questions sont répondues** (décision 861, point 2) — oui, famille existante `structure` (§9).
