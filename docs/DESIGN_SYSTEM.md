# Design System — P2Enjoy CRM

Référence maîtresse de l'interface. Dérivée de la **charte P2Enjoy SAS**.

**Ce fichier se lit intégralement avant toute modification, revue ou commit touchant l'UI ou
l'UX**, y compris pour une correction visuelle jugée mineure. Le diff UI est vérifié contre ce
document avant commit ; si une règle, un composant ou un écart est introduit, le document est
mis à jour dans le même changement.

Unité de backlog : `CRM-000`. Documents liés : `docs/SPEC-form-composer.md` (rendu des champs),
`docs/manual.md` (captures).

---

## 1. Palette

| Rôle | Token | Hex | Usage dans le CRM |
|---|---|---|---|
| **Bleu P2Enjoy** (primaire) | `--color-brand` | `#23468C` | Actions primaires, liens, track actif, anneau de focus |
| **Vert** (succès) | `--color-success` | `#238C33` | Étapes `won`, confirmations, compte mail connecté |
| **Jaune** (accent) | `--color-accent` | `#D9CF4A` | Un seul surlignage par vue : la tuile de pipeline pondéré |
| **Rouge** (danger) | `--color-danger` | `#F24141` | Étapes `lost`, erreurs, cards figées, échec d'envoi |
| **Noir** (encre) | `--color-ink` | `#0D0D0D` | Titres et texte fort |

Déclinaisons calculées, jamais d'hexadécimal ad hoc dans un composant :
`--color-brand-soft` (10 %) pour les fonds de pilule et de badge, `--color-brand-hover` `#1B3670`,
et les équivalents pour succès, danger et accent en fonds à 10–22 %.
`--color-brand-soft-strong` est ce même fond doux poussé à **22 %**, pour un badge qui doit se
détacher d'une surface déjà teintée. `--color-white` `#FFFFFF` est le blanc pur, réservé au texte
posé **sur** un aplat de couleur — il n'est jamais un fond, `--color-surface` l'étant.
*Ces trois noms ont été ajoutés au document le 2026-08-18 : ils existaient dans les tokens sans
figurer ici (INC-149).*

`--color-*-on-soft` — le jeton **écrit sur son propre fond doux**, assombri juste assez pour tenir
le contraste AA du §8 tout en conservant sa teinte. Voir l'écart §12.5 : « texte à la couleur
pleine » échoue à 4,5:1 pour `success`, `accent` et `danger`. Valeurs calculées à partir du jeton
plein, au même titre que les fonds doux.

`--color-veil` — l'encre à 40 % — est le voile posé sous toute surface qui recouvre l'écran :
tiroir de navigation, et modales à venir. C'est un **jeton**, et non un modificateur d'opacité
écrit dans le composant : mesuré, un `bg-ink/40` fait recopier la valeur hexadécimale dans le CSS
produit, en repli des navigateurs sans `color-mix` (`CRM-007`).

### Neutres

| Usage | Token | Hex |
|---|---|---|
| Fond de page | `--color-bg` | `#F7F8FA` |
| Surface (cartes, barre latérale, modales) | `--color-surface` | `#FFFFFF` |
| Bordures et séparateurs | `--color-border` | `#E5E7EB` |
| Texte secondaire | `--color-text-2` | `#4B5563` |
| Texte tertiaire, placeholders | `--color-text-3` | `#6B7280` |
| Survol neutre | `--color-hover` | `#F3F4F6` |

**Thème clair uniquement**, aligné sur le site corporate. Pas de thème sombre tant que la charte
n'en définit pas un.

### Couleurs de données

Les tracks et les nœuds de workflow portent une couleur, choisie **parmi les jetons ci-dessus**
et stockée sous forme de nom de jeton (`brand`, `success`, `accent`, `danger`, `neutral`), jamais
d'hexadécimal libre. Une couleur ne porte jamais seule une information : elle accompagne toujours
un libellé ou une icône.
*Les channels aussi, depuis `CRM-116` (décision 729, 2026-10-26) : mêmes jetons, choisis par le sélecteur du §5.68 et
rendus en pastille sur l'onglet et dans l'arborescence.*

## 2. Typographie

- **Police** : pile système `ui-sans-serif, system-ui, sans-serif`.
- **Titres** : 700, encre. H1 26 px, H2 20 px, H3 16 px.
- **Corps** : 15 px, `#374151`, interligne 1,55.
- **Données techniques** (adresse email de card, identifiants, horodatages, montants) :
  `ui-monospace` 13 px, chiffres tabulaires.
- **Jamais de texte sous 12 px.**

**Tokens de typographie** — ajoutés le 2026-08-18 : le document décrivait ces valeurs en prose sans
jamais les nommer, si bien qu'un développeur cherchant `--text-h2` ne trouvait rien
(`docs/INCONSISTENCY_REPORT.md` INC-149).

| Token | Valeur | Emploi |
|---|---|---|
| `--font-sans` | `ui-sans-serif, system-ui, sans-serif` | toute l'interface |
| `--font-mono` | `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` | données techniques |
| `--text-h1` | 26 px | titre d'écran |
| `--text-h2` | 20 px | titre de section |
| `--text-h3` | 16 px | titre de bloc |
| `--text-xs` | 12 px | **plancher absolu**, jamais en dessous |
| `--text-base--line-height` | 1,55 | interligne du corps |
| `--leading-normal` | 1,55 | interligne courant |
| `--leading-tight` | 1,25 | titres et libellés courts |

## 3. Espacements et rayons

- Échelle d'espacement : 4, 8, 12, 16, 24, 32, 48 px. Aucune valeur intermédiaire.
- Rayons : `--radius-sm` 8 px (champs, boutons), `--radius-md` 10 px (pastilles d'icône),
  `--radius-lg` 14 px (cartes, modales), `rounded-full` (badges, pilules, avatars).
- Ombre de carte : `0 1px 3px rgb(0 0 0 / .06)`, légèrement renforcée au survol.

**Tokens d'espacement, d'ombre et de durée** — ajoutés le 2026-08-18 (INC-149). L'échelle est
**close** : le thème réinitialise l'espace de noms (`--spacing-*: initial`), si bien qu'aucune autre
valeur n'existe. Écrire `p-5` ne produit rien.

| Token | Valeur | | Token | Valeur |
|---|---|---|---|---|
| `--spacing-0` | 0 px | | `--spacing-4` | 16 px |
| `--spacing-1` | 4 px | | `--spacing-6` | 24 px |
| `--spacing-2` | 8 px | | `--spacing-8` | 32 px |
| `--spacing-3` | 12 px | | `--spacing-12` | 48 px |

| Token | Valeur | Emploi |
|---|---|---|
| `--shadow-card` | `0 1px 3px rgb(0 0 0 / 0.06)` | carte au repos |
| `--shadow-card-hover` | `0 2px 8px rgb(0 0 0 / 0.1)` | carte au survol |
| `--transition-duration-fast` | 150 ms | survol, focus, bascule |
| `--transition-duration-slow` | 250 ms | ouverture de panneau ou de modale |

**Tokens de dimension** — les largeurs structurantes des écrans :

| Token | Valeur | Emploi |
|---|---|---|
| `--size-target` | 40 px | **cible interactive minimale** (§8) |
| `--size-sidebar` | 248 px | barre latérale déployée |
| `--size-sidebar-icons` | 64 px | barre latérale repliée |
| `--size-inbox-folders` | 264 px | colonne des dossiers de la boîte |
| `--size-inbox-list` | 360 px | colonne de la liste des messages |
| `--size-assistant` | 440 px | largeur du panneau de l'assistant de l'inbox (§5.116, `CRM-166`) |
| `--size-placeholder` | 120 px | réserve d'un contenu absent |

**Tokens de rupture** — les trois seuils responsive (§7) :
`--breakpoint-md` 768 px, `--breakpoint-lg` 1024 px, `--breakpoint-xl` 1280 px.

## 4. Architecture des écrans

```
┌──────────────┬───────────────────────────────────────────────────────┐
│ Barre        │  En-tête : fil d'Ariane · recherche · Cmd+K · profil   │
│ latérale     ├───────────────────────────────────────────────────────┤
│              │  Onglets des channels du track courant                 │
│ Tracks       ├───────────────────────────────────────────────────────┤
│ (pilules)    │                                                       │
│              │  Board kanban (colonnes = étapes du workflow)         │
│ Inbox        │  ou vue liste                                         │
│ Contacts     │                                                       │
│ Ma journée   │                                                       │
│ Réglages     │                                                       │
└──────────────┴───────────────────────────────────────────────────────┘
```

- **Barre latérale** : tracks en pilules, plus les entrées transverses (Inbox, **Contacts**,
  Objectifs, **Coûts**, Pilotage, **Rentabilité**, Temps, Ma journée, Réglages). Repliable ;
  *« Rentabilité » est ajoutée par `CRM-108` (`docs/SPEC-recettes.md` §6.0) — voir §5.60.*
  *« Coûts » a été ajouté le 2026-08-20 par `CRM-086` (`docs/SPEC-costs.md` §4.0 et §4.5) — voir
  §5.33. Une route de PREMIER NIVEAU pour le motif exact du carnet ci-dessous : un histogramme de
  coûts n'administre rien, il porte le travail.*
  *« Contacts » a été ajouté le 2026-08-18 par `CRM-060` (`docs/SPEC-contacts.md` §10.2). Le
  carnet est une route de PREMIER NIVEAU et non une section de `/reglages` : un contact est le
  matériau quotidien d'un commercial, au même titre qu'une affaire — ce que la base a déjà tranché
  en ouvrant son écriture au `business_developer` là où les tracks, les channels et les workflows
  restent à l'`admin`. Les cinq surfaces de `/reglages` administrent la structure du workspace ;
  le carnet n'administre rien, il travaille.* l'état de repli est une préférence de session, pas une donnée
  persistée sans consentement.
- **Onglets** : les channels du track courant, en **liens** de navigation et non en `tablist`
  (§12.1). Débordement horizontal défilable, jamais tronqué sans indication — l'indication est
  portée par `.indique-debordement-x` (§12.6).
  *La barre porte en outre, depuis le 2026-08-19 (`CRM-086`, `docs/SPEC-costs.md` §4.0), les
  **entrées transverses du track** — celles qui portent sur le track entier et non sur l'un de ses
  channels. Une seule aujourd'hui, « Coûts ». Elles vivent après les channels, dans leur propre
  `nav` étiquetée, séparées par un filet `--color-border` : mêlées aux onglets, elles se liraient
  comme un channel de plus sur une barre où tout le reste en est un. Elles sont rendues **même
  lorsque le track n'a aucun channel** — les budgets d'un track existent indépendamment de ses
  channels, et l'état vide de la barre, qui reste vrai, ne dit alors plus tout ce qu'elle propose.*
  *`CRM-131` (2026-11-06, écrit avant le code, décisions 866 et 868 ; `docs/SPEC-channels.md` §5.5) : **hors d'un track,
  « Aucun channel » ne paraît que si la personne n'en lit aucun**, avec la définition des channels vivants de l'accueil
  (§5.17), par une lecture de présence propre à la barre (révisé le 2026-11-10, INC-350). Sinon — et pendant la
  mesure, ou si elle échoue — la barre porte un **texte neutre**, « Ouvrez un track pour voir ses channels », même place,
  même style que « Aucun channel » (13 px, `--color-text-3`, une ligne, `whitespace-nowrap`), `data-testid="onglets-choisir"`,
  sans phrase cachée : le texte visible se suffit. Aucune couleur, aucun jeton, aucune icône nouvelle.*
- **Board** : une colonne par étape, dans l'ordre `workflow_steps.position`. En-tête de colonne
  avec libellé, compteur, et montant cumulé lorsque le montant est utilisé.

## 5. Composants

### 5.1 Carte de card (board)

Carte blanche `--radius-lg`, bordure 1 px, **liseré supérieur de 3 px** à la couleur du nœud.
Contenu : titre (2 lignes maximum, ellipse), pastilles d'étiquettes, avatar du responsable,
montant si renseigné, indicateur de prochaine action, et pastille d'ancienneté dans l'étape
(neutre, puis `--color-danger` au-delà du seuil de relance).

Le glisser-déposer utilise une zone de saisie visible au clavier : chaque card expose aussi un
menu d'actions dont la **section des transitions** liste **uniquement les transitions déclarées**.
C'est la garantie que l'interface ne propose jamais un **déplacement** que le backend refuserait.

*Révisé le 2026-08-17 par `CRM-081` (§5.3 sexies).* Cette phrase écrivait « un menu d'actions
listant uniquement les transitions déclarées », et le menu ne portait effectivement rien d'autre.
Il porte désormais aussi le geste de sommeil, qui n'est la garde de rien : la garantie ci-dessus
vaut pour les déplacements, seul endroit où `move_card` refuserait ce que l'écran aurait proposé.

**Identité — contrat `CRM-022`.** L'avatar du responsable est enfin rendu lorsque `owner_id` est
renseigné. Il mesure 32 px, porte le nom complet comme nom accessible et se replie sur les
initiales ; aucun UUID n'atteint l'écran. La donnée vient de la relation `profiles` embarquée avec
la card, jamais d'une requête par carte.

### 5.2 Colonne de board

En-tête collant, fond `--color-bg`, compteur en badge neutre. Zone de dépôt signalée par un
liseré `--color-brand` en pointillés pendant le glissement. État vide : message et action
(« Aucune card à cette étape — créez la première »).
*Précisé le 2026-09-28 par `CRM-095` (décision 609) : cette action n'était rendue nulle part, faute de
geste de création. Elle est portée par la **seule colonne de l'étape initiale** — une affaire naît là et
nulle part ailleurs (`docs/SPEC-cards.md` §18.2) — et ouvre le formulaire du §5.50 ; les autres colonnes
vides gardent leur message sans action.*

### 5.2 bis Ce que le board a appris en étant rendu — `CRM-041`

Trois règles ajoutées par le premier board réellement exécuté. Les deux premières ont été trouvées
**en regardant une capture**, la troisième **en mesurant** un comportement du navigateur.

- **Le liseré d'une carte dont le nœud est `neutral` emploie `--color-text-3`, non
  `--color-border`.** Écrit d'abord avec la couleur de bordure, il était **invisible** sur la
  surface blanche d'une carte : la colonne `Prospection` paraissait n'avoir aucun liseré à côté de
  `Relance`, qui portait le sien. `--color-text-3` est déjà le jeton du **point neutre** d'un badge
  (§5.6) : un neutre discret, mais lisible. La règle du §1 — « une couleur ne porte jamais seule une
  information » — reste tenue par le libellé de la colonne.

- **Une colonne de board a une largeur fixe de 288 px.** Ce n'est pas une valeur de l'échelle du §3,
  et ce n'en est pas une : c'est la **forme du contenu attendu**, au même titre que
  `--size-placeholder`. Une colonne élastique se réduirait à rien dès que le workflow compte sept
  étapes, et le §7 exige que le board défile **dans son conteneur** plutôt que d'écraser ses
  colonnes.

- **L'indication de zone de dépôt ne s'éteint pas sur `dragleave`.** MESURÉ dans Chromium :
  `dragleave` remonte des enfants et son `relatedTarget` est **nul** pendant un glisser-déposer — il
  n'existe donc aucun moyen de distinguer « le pointeur quitte la colonne » de « le pointeur entre
  dans une carte de la colonne ». Une indication qui s'y fierait clignoterait, contre le §6. L'état
  de survol est **unique pour tout le board** : passer d'une colonne à l'autre l'écrase, et la fin
  du glissement l'éteint.

Le board lui-même — colonnes, ordre, cumuls, transitions atteignables, refus — est spécifié dans
`docs/SPEC-workflow-engine.md` §7, et non ici : ce document donne les règles visuelles, pas
l'algorithme qui décide **ce que** l'écran montre.

### 5.3 Détail de card

Deux colonnes sur grand écran, empilées sous 1024 px :
- à gauche, le **formulaire conditionnel** (voir `docs/SPEC-form-composer.md`) et les champs
  d'entête (titre, responsable, montant, prochaine action) ;
- à droite, la **timeline unifiée** : commentaires, transitions, activités, emails, pièces
  jointes, dans un fil chronologique unique avec filtres par type.

L'adresse email de la card est affichée en monospace, avec une action de copie et une infobulle
expliquant son usage.

**Le geste de mise à la corbeille d'une affaire vit ici — `CRM-077`, `docs/SPEC-corbeille.md`
§4 ter.** C'est la première commande d'écriture que cet écran porte, et les règles ci-dessous sont
celles qu'elle introduit. Tout ce que le §5.13 pose pour l'arborescence vaut sans être répété :
confirmation dans le flux du document, jamais en modale ; focus entrant dans la confirmation ;
alerte de refus dans le bloc concerné.

- **La commande est en bas de la colonne GAUCHE, sous le formulaire**, dans un bloc séparé par une
  bordure haute `--color-border`. La colonne droite porte le fil (§5.10, §5.11) : elle **raconte** ce
  qui est arrivé à l'affaire, et un geste qui agit n'appartient pas au récit. Le bloc est en bas
  parce qu'un retrait n'est pas ce qu'on vient faire sur une fiche.
- **La commande qui OUVRE la confirmation est secondaire, pas destructive**, et porte l'icône
  `Trash2` — la même que la sixième commande du §5.13, et pour la même raison : `Archive` dirait un
  autre état. C'est le **bouton de la confirmation** qui est destructif plein (§5.5), exactement
  comme au §5.13 : la teinte de danger annonce le geste qu'on est sur le point de commettre, pas
  celui qu'on envisage. Le libellé nomme le geste, pas l'objet ; c'est la confirmation qui nomme
  l'affaire (§6).
- **Sa confirmation ne porte AUCUNE énumération**, contrairement à celle du §5.13 : une affaire n'a
  pas d'enfant, et les quatre états du compte n'y ont donc aucun objet. Elle n'écrit pas non plus
  « aucun objet ne devient inaccessible » — cette phrase répond à une mesure, et ici aucune mesure
  n'a lieu.
- **Le succès remplace le contenu de l'écran, il ne le laisse pas mentir.** L'affaire quitte la
  lecture de sa propre route — mesuré : elle est lue `deleted_at=is.null` —, et « Affaire
  introuvable » serait faux pour celui qui vient de la retirer. Le bloc de succès porte
  `role="status"` (§8), nomme l'état, et offre **deux** chemins : le channel, et la corbeille où
  l'affaire se restaure. Aucune annulation sur place : restaurer est le geste du §5.16, avec ses
  refus.
- **La commande n'est jamais éteinte d'avance**, quel que soit le rôle — même règle que « Restaurer »
  au §5.16. Mesuré : un business developer réussit ce geste là où il échoue sur un track, la
  politique portant sur le droit d'écriture du channel et non sur un rôle.

### 5.3 bis En-tête de la fiche d'affaire — `CRM-040`

Le §5.3 nomme depuis `CRM-000` « les champs d'entête (titre, responsable, montant, prochaine
action) » et « l'adresse email de la card […] en monospace, avec une action de copie et une
infobulle expliquant son usage ». Rien ne les rendait : la fiche livrée par `CRM-037` ouvrait
directement sur le formulaire. Ce que l'en-tête **lit** et **compose** est spécifié dans
`docs/SPEC-cards.md` §15 ; les règles ci-dessous ne disent que de quoi il a l'air.

- **Il est EN HAUT de la colonne gauche, au-dessus du formulaire.** L'identité de l'affaire se lit
  avant son dossier, et le bas de cette colonne est déjà pris par le geste de retrait (§5.3). Ordre
  de la colonne : en-tête, formulaire, bloc de corbeille.

- **Une donnée absente n'est PAS une ligne vide, et pas davantage un tiret.** La cellule vide du
  §5.9 vaut pour un tableau, où la colonne dit de quoi il s'agit ; ici la ligne entière disparaît
  pour le montant et la prochaine action. Le responsable fait exception et porte une **phrase** —
  « Aucun responsable » : n'avoir personne à qui s'adresser est un fait de l'affaire, alors qu'une
  affaire sans montant chiffré est le cas ordinaire d'un début de qualification.

- **Les données sont un couple terme / valeur, dans une `dl`.** « Montant » lu seul, puis un nombre
  lu seul, ne dit pas que l'un qualifie l'autre. C'est la même exigence que le libellé résolvant
  vers son contrôle au §5.7, transposée à une lecture.

- **Montant et échéance sont des données techniques** (§2) : monospace, chiffres tabulaires. Le
  code devise occupe **son propre élément** — jamais un nœud de texte accolé au nombre, défaut
  « Discussion1 » mesuré au §5.11.

- **L'avatar du responsable est décoratif ici**, à 32 px comme au §5.1, parce que le nom est écrit
  juste à côté. Un avatar portant son nom accessible en plus du nom visible ferait annoncer deux
  fois la même personne.

- **L'adresse est un `code`, et son explication est un TEXTE.** L'« infobulle » du §5.3 ne peut pas
  être seulement un `title` : une infobulle native n'apparaît ni au clavier, ni au toucher. La
  phrase d'usage est écrite sous l'adresse, en 13 px `--color-text-3`, dans la graduation du texte
  d'aide du §5.7 ; le `title` est conservé **en plus**, pour la souris.

- **La confirmation de copie remplace le libellé de la commande**, deux secondes, dans une région
  `role="status"` — la règle du §5.7 ter, « la confirmation remplace l'envoi, elle ne s'y ajoute
  pas », appliquée à un geste de lecture. Le bouton garde une largeur minimale pour que la ligne ne
  se décale pas, et **son échec est dit** : une copie refusée par le navigateur rend une alerte,
  jamais un silence.

- **Aucune commande de copie lorsqu'il n'y a pas d'adresse à copier**, et l'écran écrit alors
  « Adresse indisponible ». Une commande sans objet est une commande morte (§5.10) ; une adresse
  amputée de son domaine serait pire, elle serait fausse.

- **Une affaire archivée porte la pilule « Archivé »** `--color-accent-soft` /
  `--color-accent-on-soft` avec son icône `Archive`, à côté du titre — la règle du §5.15 pour un
  champ archivé et du §5.18 pour un nœud, reprise sans changement. Sans elle, la fiche d'une affaire
  close serait indistinguable de celle d'une affaire en cours.

### 5.3 ter Édition des champs d'en-tête — `CRM-040`

Le §5.3 bis dit de quoi l'en-tête a l'air en **lecture**. Ce que la tranche d'écriture envoie, refuse
et mesure est spécifié dans `docs/SPEC-cards.md` §15 bis ; les règles ci-dessous ne disent que de
quoi elle a l'air. Tout ce que le §5.7 ter pose pour un champ qui s'enregistre pour lui-même vaut ici
sans être répété : mention d'état sous le champ, trois mentions jamais deux à la fois, confirmation
qui remplace l'envoi, contrôle jamais désactivé, refus qui n'efface pas la saisie.

- **L'en-tête BASCULE entre lecture et édition ; il ne porte pas six contrôles en permanence.**
  L'identité de l'affaire se lit avant son dossier (§5.3 bis), et six contrôles permanents feraient
  ouvrir la fiche sur deux formulaires empilés. La bascule résout en outre ce que l'édition en place
  ne résout pas : une donnée absente n'a **pas de ligne** en lecture, et n'aurait donc aucun endroit
  où être saisie. En édition, les six contrôles sont tous rendus, vides compris.

- **La commande est « Modifier », secondaire compacte, icône `PencilLine`** — celle de la famille
  « Champs » du fil (§5.11), puisque c'est le même genre de fait. Elle porte `aria-expanded`, et son
  nom accessible nomme ce qu'elle modifie : « Modifier les informations de l'affaire ».

- **Aucun bouton d'enregistrement, et une commande « Terminer » qui n'envoie rien.** C'est le §5.7
  ter appliqué à l'en-tête : chaque champ écrit sa propre valeur dès qu'elle est arrêtée. « Terminer »
  revient à la lecture, elle ne valide pas — la nommer « Enregistrer » promettrait une écriture qui a
  déjà eu lieu.

- **Le focus entre dans le premier contrôle à l'ouverture, et revient à la commande à la fermeture**
  (§5.13). Les deux défauts que cette règle évite ont été mesurés au §5.10 par la preuve clavier.

- **La commande n'est jamais éteinte d'avance, quel que soit le rôle** — la règle du §5.3 et du
  §5.16. MESURÉ, un lecteur seul reçoit `200` et **zéro ligne** : ni un succès, ni une erreur. L'écran
  le dit en toutes lettres, exactement comme l'issue « sans effet » du §5.3. Annoncer « Enregistré »
  sur zéro ligne serait la simulation de succès que `CLAUDE.md` §18 interdit.

- **Le montant et la devise sont deux contrôles distincts, côte à côte**, et deux écritures
  distinctes. La devise est un champ de trois caractères, jamais une liste fermée : la base ne
  contraint que la **forme** du code, et en fermer une à l'écran interdirait une devise qu'elle
  accepte — le motif qui interdit déjà `style: 'currency'` au rendu (§5.3 bis).

- **Aucune garde de saisie ne double une contrainte de la base.** Pas de `required` sur le titre, pas
  de `min` sur le montant : un titre vide et un montant négatif sont **envoyés**, et c'est la base qui
  tranche (`CLAUDE.md` §10). Un montant négatif est d'ailleurs mesuré **accepté** — le refuser à
  l'écran poserait une règle de produit que personne n'a prise.

- **Une affaire archivée reste modifiable, et sa pilule ne devient pas un verrou.** MESURÉ, la base
  accepte l'écriture ; éteindre les contrôles ferait passer un état pour un refus qui n'existe pas.

### 5.3 quater Mise en sommeil d'une affaire — `CRM-081`

Ce que le geste envoie, refuse et trace est spécifié dans `docs/SPEC-cards.md` §16 et §16.11 ; les
règles ci-dessous ne disent que de quoi il a l'air.

- **La pastille « En sommeil » vit à côté du titre, avec la pilule « Archivé », et les deux
  coexistent.** Fond `--color-brand-soft`, texte `--color-brand`, icône `Moon`, `rounded-full` —
  la forme du §5.6, avec le jeton de la marque plutôt que celui de l'accent, qui dit déjà
  « archivé ». Une affaire peut être archivée **et** endormie ; masquer l'une derrière l'autre
  perdrait un fait.

- **Elle porte l'échéance, jamais le seul mot « En sommeil ».** « Jusqu'à quand » est la moitié de
  l'information : sans elle, la pastille dit qu'il faut aller chercher la date ailleurs.

- **Une échéance échue n'est pas un sommeil, et l'écran ne montre rien.** La colonne conserve sa
  valeur (`docs/SPEC-cards.md` §16.2), mais une affaire dont l'échéance est passée est une affaire
  ordinaire. Aucun état « sommeil expiré » n'est inventé.

- **Deux visages, un seul rendu à la fois.** « Mettre en sommeil » (icône `Moon`) sur une affaire
  éveillée, « Réveiller » (icône `Sun`) sur une affaire endormie. Secondaire compacte, à côté de
  « Modifier », dans la graduation du §5.5.

- **Le réveil n'ouvre aucun panneau et ne demande aucune confirmation.** Il n'a pas de paramètre, et
  il est réversible d'un geste. Une confirmation pour un geste réversible sans perte est un obstacle,
  non une sécurité.

- **La mise en sommeil ouvre un panneau sous l'en-tête**, jamais une modale : quatre échéances
  usuelles en boutons discrets, puis un champ d'échéance choisie et son bouton. La bascule est celle
  du §5.3 ter — le panneau remplace la commande, il ne s'y ajoute pas —, et `Échap` le referme en
  rendant le focus à la commande.

- **Aucune garde de saisie ne double la base** (§5.3 ter, sans changement) : le champ d'échéance n'a
  ni `min` ni `required`. Une échéance passée est **envoyée**, refusée par `snooze_date_in_past`, et
  le refus est écrit sous le champ en `role="alert"`, comme au §5.7.

- **La commande n'est jamais éteinte d'avance**, quel que soit le rôle. Un lecteur seul l'ouvre,
  appuie, et lit « Vous ne pouvez pas modifier cette affaire. »

- **Les deux événements du fil sont de la famille « Cycle de vie »** (§5.11), et leur détail est
  l'échéance en date courte. Aucune sixième bascule n'est ajoutée pour deux types.

### 5.3 quinquies Le sommeil dans le board et dans la vue liste — `CRM-081`

Ce que le filtre masque, ramène et compte est spécifié dans `docs/SPEC-cards.md` §16.12 ; les règles
ci-dessous ne disent que de quoi il a l'air.

- **La bascule est une case à cocher étiquetée, pas un bouton à deux états.** « Afficher les
  affaires en sommeil » se lit sans avoir à deviner ce que l'état courant signifie, là où un bouton
  unique laisse toujours l'ambiguïté entre « ce que je fais » et « ce qui est ». Elle porte
  l'icône `Moon` du §5.3 quater et respecte la cible de 40 px du §8. **La case mesure 24 px**, comme
  toute case du produit (§5.7 bis) : elle en mesurait 16 jusqu'au 2026-09-26 (INC-253, décision 603),
  mesuré sur le rendu par `e2e/ui/filtre-sommeil.spec.ts`.

- **Elle vit dans la barre de filtres de la vue liste, et dans une barre de même rôle au-dessus des
  colonnes du board.** Le board n'avait aucune barre : celle-ci n'en est pas une de plus, c'est la
  première, et elle ne porte que ce contrôle. Comme la barre de filtres du §5.9, elle reste **rendue
  y compris sur un écran vide** — elle est la cause possible de ce vide, et la masquer priverait
  l'utilisateur du seul geste qui l'en sort.

- **La pastille compacte porte l'icône et la date, jamais le mot seul.** Sur une carte de board et
  dans une ligne de tableau, la place n'admet pas « En sommeil jusqu'au 26/08/2026 » : la pastille
  rend `Moon` suivie de la date courte, et la phrase entière devient son **nom accessible**. Mêmes
  jetons qu'au §5.3 quater — `--color-brand-soft` et `--color-brand`, `rounded-full` —, en taille
  `text-xs` : c'est la même information, elle doit se reconnaître d'une vue à l'autre.

- **La densité du tableau ne bouge pas.** La pastille est `shrink-0` après le lien de la colonne
  « Affaire » ; le titre garde son ellipse et la ligne garde sa hauteur d'une seule ligne de texte
  (§5.9). Une pastille qui ferait passer une ligne sur deux lignes contredirait la densité
  maîtrisée que ce tableau tient depuis `CRM-042`.

- **Un état vide dû au sommeil porte son action.** « Aucune affaire éveillée dans ce channel » et
  « Toutes les affaires de ce channel sont en sommeil » offrent le geste qui les lève, selon le
  patron du §5.8 ; comme lui, l'action n'est alors **pas répétée** dans la barre.

### 5.3 sexies Le menu de la carte du board, et le sommeil qui s'y loge — `CRM-081`

Ce que le geste envoie, refuse et fait disparaître est spécifié dans `docs/SPEC-cards.md` §16.13 ;
les règles ci-dessous ne disent que de quoi il a l'air.

- **Le menu de la carte est le menu de ses ACTIONS, plus celui de ses seuls déplacements.** Son
  déclencheur porte « Actions » et n'est **jamais éteint** : une carte porte toujours au moins le
  geste de sommeil. C'est une mesure qui l'impose — une affaire d'étape terminale ne déclare aucune
  transition, et son menu éteint la privait de tout geste, alors qu'une affaire livrée est
  précisément celle qu'on range.

- **Le menu ouvert porte deux sections nommées**, dans cet ordre : les déplacements, puis le
  sommeil. Un séparateur de 1 px `--color-border` les distingue ; les titres de section sont en
  `text-xs` `--color-text-3`, comme les étiquettes de la barre de filtres du §5.9.

- **Quand aucune transition n'est déclarée, la phrase reste, et elle entre dans le menu.** « Aucun
  déplacement déclaré depuis cette étape » se lit désormais **dans** la section des déplacements,
  au lieu de tenir lieu de libellé à un bouton éteint. L'information est conservée, elle change de
  place — et ce qui l'accompagnait, l'extinction du menu entier, disparaît.

- **Les quatre échéances usuelles sont rendues dès l'ouverture**, en boutons discrets pleine
  largeur, sans second dévoilement. Un panneau ouvert dans un menu ouvert ferait trois niveaux pour
  un choix de quatre boutons. La fiche, elle, garde son panneau (§5.3 quater) : elle a la place, et
  elle porte aussi l'échéance choisie, que 288 px n'admettent pas.

- **« Réveiller » remplace les quatre boutons sur une affaire endormie**, icône `Sun`, sans
  confirmation — même règle qu'au §5.3 quater, pour le même motif.

- **Le refus est écrit dans le menu, et le menu reste ouvert.** Mention `role="alert"` en
  `--color-danger` sous la section, mot pour mot celle de la fiche : un même refus ne se formule pas
  de deux façons selon l'écran d'où il a été demandé. Le succès, lui, referme le menu — la carte
  disparaît ou prend sa pastille, et le menu d'une carte disparue n'a rien à montrer.

- **Pendant le vol, les gestes de la section sont éteints et le bouton appuyé dit
  « Enregistrement… »** : deux appels concurrents sur la même carte feraient gagner le plus lent,
  exactement comme pour un déplacement (§6).

- **La carte ne bouge qu'après la réponse du serveur.** Le déplacement est optimiste (§6) ; le
  sommeil ne l'est pas, parce qu'il fait **disparaître** sa carte — une disparition qu'il faudrait
  annuler serait bien plus déroutante qu'une attente de quelques centaines de millisecondes.

### 5.3 septies Le sommeil d'un FIL dans l'inbox — `CRM-081`

Ce que le geste envoie, refuse et masque est spécifié dans `docs/SPEC-cards.md` §16.15 ; les règles
ci-dessous ne disent que de quoi il a l'air.

- **La pastille est celle du §5.3 quinquies, réemployée sans copie.** Icône `Moon`, date courte à
  l'œil, phrase entière en nom accessible. C'est la même information que sur une carte de board :
  elle doit se reconnaître d'une vue à l'autre, et une pastille propre à l'inbox divergerait au
  premier ajustement. Elle se pose après la date dans la ligne de liste, et dans l'en-tête du
  message ouvert.

- **La bascule est une case à cocher étiquetée**, « Afficher les fils en sommeil », dans l'en-tête
  du panneau de liste. Elle **reste rendue sur une liste vide** — elle est la cause possible de ce
  vide —, porte l'icône `Moon` et respecte la cible de 40 px du §8.

- **SON ÉTAT VIT DANS L'ADRESSE, sous la même clé `sommeil` que le board et la vue liste — ajouté le
  2026-08-29 par la tranche 3** (`docs/SPEC-cards.md` §16.17.1). Les trois écrans du produit qui
  portent cette bascule l'écrivent désormais de la même façon : valeur `visibles`, défaut jamais
  écrit, valeur inconnue repliée. L'inbox était le seul à la tenir dans un état de composant, si
  bien qu'un rechargement y perdait ce qu'on regardait — et deux écrans qui font la même chose ne
  peuvent pas la faire de deux façons. **Le mode vaut pour tous les dossiers de l'écran** : c'est
  une préférence d'affichage, non une désignation de ce qui est montré, et le §12.1 ne s'y applique
  pas (voir le critère écrit au §5.36).

- **Le geste vit dans le message ouvert, jamais dans la ligne de liste.** Une liste dont chaque
  ligne porte un bouton n'est plus une liste, et le §5.4 tient une densité que cette tranche ne
  défait pas. Deux visages, un seul rendu à la fois : « Mettre le fil en sommeil » (`Moon`) et
  « Réveiller le fil » (`Sun`), en secondaire compacte.

- **La mise en sommeil ouvre un panneau sous l'en-tête**, jamais une modale : quatre échéances
  usuelles en boutons discrets, puis un champ d'échéance et son bouton. Le panneau remplace la
  commande (§5.3 ter) et `Échap` le referme en rendant le focus à la commande. Le réveil, lui,
  n'ouvre rien et ne demande aucune confirmation — même règle qu'au §5.3 quater.

- **Le refus est écrit sous le champ en `role="alert"` et n'efface pas la saisie**, et il nomme
  l'objet qu'il vise : « Ce fil n'est plus disponible. » là où l'affaire disait « Cette affaire ».
  Un même refus se formule d'une seule façon, mais il ne se trompe pas de sujet.

- **Le message ouvert n'est jamais masqué par le filtre, sa LIGNE comprise.** Endormir le fil de ce
  qu'on lit ne fait rien disparaître : la ligne reste, marquée de sa pastille, et ne quitte la liste
  qu'au geste suivant. Vider l'écran sous le doigt de celui qui vient d'appuyer serait le punir de
  l'avoir fait, et laisserait la sélection désigner une ligne absente.

- **Un état vide dû au sommeil porte sa bascule**, selon le patron du §5.8 : « Tous les messages de
  ce dossier sont dans des fils en sommeil » offre le geste qui l'en sort, et l'action n'est alors
  pas répétée dans l'en-tête.

### 5.4 Inbox

Trois panneaux : dossiers (arborescence Track → Channel → Card, plus « Non classés »), liste des
messages, message affiché. Sous 1024 px, navigation par pile : dossiers → liste → message.

Un message classé affiche la card à laquelle il appartient sous forme de pilule cliquable. Un
message non classé affiche l'action « Classer dans une card » et, le cas échéant, la suggestion
proposée par le classement assisté, toujours présentée **comme une suggestion à confirmer**.

**Livré par `CRM-057`, et voici les règles que l'écran tient** (le contenu et les droits sont dans
`docs/SPEC-mail-subsystem.md` §18) :

- **La pile sous 1024 px est une pile, pas trois panneaux rétrécis.** Un seul panneau est visible à
  la fois, un bouton « Retour » remonte d'un cran, et le titre de l'écran dit où l'on se trouve.
  Trois colonnes de 120 px ne montreraient ni un objet, ni un expéditeur, ni un corps.
- **Le dossier retenu et le message retenu portent `aria-current`**, non une simple couleur : une
  sélection qui ne s'annonce qu'en teinte n'existe pas pour un lecteur d'écran, et le §10 l'exige.
- **L'arborescence est une liste de boutons, dépliable au clavier**, dans l'ordre du board. Chaque
  nœud porte son nombre de messages **visibles par celui qui regarde** — *et, depuis `CRM-057` tranche 2, la pastille
  de ses messages **non lus** par celui qui regarde (§5.4 quinquies)*.
- **Le corps du message est du texte**, jamais le HTML de l'expéditeur (§18.4). Il conserve ses
  retours à la ligne et se replie sur les mots longs plutôt que de déborder.
  *Révisé par `CRM-140` (§5.100) : un message porteur de HTML le montre dans un cadre isolé ; la règle vaut pour un
  message sans HTML.*
- **Une pièce jointe non saine n'a pas de lien** : elle affiche son statut d'analyse en toutes
  lettres — « en cours d'analyse », « écartée par l'antivirus », « non analysée » — et le bouton de
  téléchargement est **absent**, non désactivé. Un bouton grisé promet ce que le serveur refusera.
- **Les quatre états du §5.8 sont traités** : chargement, erreur avec reprise, absence de message,
  et absence de sélection — ce dernier étant l'état normal à l'arrivée sur l'écran, pas un vide.

**Les affaires hors de l'arborescence — `CRM-111` T6.1** (*écrit le 2026-11-03, avant le code ; décisions 657 et 818,
`docs/SPEC-rattachements.md` §7*). Le dossier IMAP d'une affaire quitte `CRM/<track>/<channel>/` pour
`CRM/Affaires/<titre> (<identifiant court>)`, et l'inbox suit : une affaire rattachée à plusieurs channels n'a qu'un
dossier, qu'aucun channel ne range seul.
- **LE PREMIER PANNEAU PORTE DEUX ENTRÉES DE TÊTE** : « Non classés », inchangé, puis **« Affaires »**, un nœud dépliable
  du patron existant (`BoutonDossier`, `aria-expanded`, déplié par défaut), son compte et sa pastille de non-lus
  cumulant ceux de ses affaires. Les tracks et les channels n'y paraissent plus : ils ne contiennent plus de dossier.
- **SOUS « Affaires », UNE LIGNE PAR AFFAIRE**, au retrait du premier niveau, dans l'ordre du titre puis de
  l'identifiant (l'ordre vient de la base, comme avant) : le titre, le compte, la pastille des non-lus — la ligne
  d'avant, sans changement de forme. L'identifiant court du dossier IMAP **ne paraît pas** : c'est un nom de dossier de
  serveur, pas un nom d'écran ; deux affaires de même titre se distinguent par leur compte et par la fiche que la
  pilule du message ouvert désigne (§5.4).
- **L'état vide** « aucune affaire avec des messages » remplace celui des tracks, au même endroit et sans action.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.4 bis Le FIL dans l'inbox — `CRM-081`

Ce que le groupement énumère, désigne et compte est spécifié dans `docs/SPEC-cards.md` §16.16 ; les
règles ci-dessous ne disent que de quoi il a l'air.

- **La liste énumère des fils, pas des messages.** Une ligne porte le dernier expéditeur, l'objet et
  la date du **dernier** message du fil — jamais une date de fil, qui n'existe pas. Un fil d'un seul
  message rend **exactement** la ligne d'avant : le groupement ne se voit que là où il y a quelque
  chose à grouper.

- **Le compte est un badge neutre, et il n'apparaît qu'au-delà de un.** Il se pose entre l'objet et
  la date, en `--text-sm` `tabular-nums`, et son nom accessible est une phrase entière — « 2 messages
  dans ce fil » — parce qu'un chiffre nu ne dit pas ce qu'il compte. Un badge « 1 » serait du bruit :
  il dirait ce que l'absence de badge dit déjà.

- **La pastille de sommeil se pose une fois par ligne**, après la date, exactement comme au §5.3
  septies. Le fil étant désormais la ligne, la même information cesse d'être répétée sur chacun de
  ses messages.

- **Un fil de plusieurs messages porte un sélecteur dans le panneau de lecture**, sous l'en-tête :
  une liste de boutons, un par message, avec son expéditeur et sa date courte, dans **le même ordre
  que la liste** — le plus récent d'abord. Le message affiché porte `aria-current` ; deux ordres sur
  un même écran rendraient « la première ligne » ambiguë.

- **Le sélecteur est absent sur un fil d'un seul message.** Une liste d'un élément n'est pas un
  choix, et l'afficher quand même donnerait à croire qu'il manque quelque chose.

- **La ligne reste marquée tant que le message ouvert appartient à son fil**, y compris après un
  changement dans le sélecteur : une sélection qui s'efface quand on navigue à l'intérieur de ce
  qu'on a choisi désigne alors une ligne que rien ne montre (§5.4).

- **La ligne du fil ne se déplie pas.** Le sélecteur du panneau de lecture tient ce rôle ; deux
  endroits pour le même choix en feraient diverger un.

### 5.4 ter La SUGGESTION de classement dans l'inbox — `CRM-060`

Le §5.4 pose la règle depuis `CRM-000` : « un message non classé affiche l'action *Classer dans une
card* **et, le cas échéant, la suggestion proposée par le classement assisté, toujours présentée
comme une suggestion à confirmer** ». Elle n'était rendue par rien. Ce que le bloc lit, envoie et
refuse est spécifié par `docs/SPEC-contacts.md` §8.8 ; les règles ci-dessous ne disent que de quoi
il a l'air.

- **Il vit dans le pied du panneau de lecture, AU-DESSUS de la commande manuelle**, dans le visage
  « non classé » de ce pied. L'ordre porte un sens : la suggestion est le chemin court, la commande
  manuelle est celui qui marche toujours. Un indice placé après la commande se lirait une fois la
  liste déroulée, c'est-à-dire trop tard.

- **C'est une carte discrète, pas une alerte.** Surface `--color-surface`, `--radius-sm`, bordure
  `--color-border`, rembourrage 12 px — la carte du §5.10, réemployée. Aucune teinte de danger,
  aucune teinte d'accent : une suggestion n'est ni une erreur, ni un avertissement, et lui donner
  une couleur d'état lui ferait porter une urgence qu'elle n'a pas.

- **L'affaire est NOMMÉE et son titre est un LIEN vers sa fiche** — la pilule
  `--color-brand-soft` / `--color-brand` du message classé (§5.4), réemployée sans copie : c'est la
  même donnée, elle doit se reconnaître d'un visage à l'autre du même pied. Un indice qui ne
  nommerait pas sa cible ne serait pas un indice ; un nom sans lien obligerait à chercher l'affaire
  ailleurs pour la vérifier, or vérifier est ce que « à confirmer » demande.

- **La règle est écrite en toutes lettres, en 13 px `--color-text-2`** — « L'expéditeur est un
  contact rattaché à cette affaire. » Le §1 vaut ici comme partout : ni une icône, ni une teinte ne
  diraient d'où sort ce nom d'affaire, et un indice dont on ignore l'origine ne se confirme pas, il
  se subit. L'icône `Sparkles` — celle de la famille « Cycle de vie » du fil (§5.11) pour un fait
  que le produit a établi lui-même — **accompagne** le titre du bloc et ne le remplace pas (§9).

- **LE GESTE D'ACCEPTATION EST PRIMAIRE, ET LA COMMANDE MANUELLE PASSE ALORS EN SECONDAIRE.** Deux
  boutons primaires dans le même pied ne diraient plus lequel est le chemin principal (§5.5), et
  c'est le chemin court qui l'est quand un indice existe. La commande manuelle **reste rendue,
  reste atteignable, et retrouve sa variante primaire** dès qu'aucune suggestion n'est présentée :
  sa nature ne change pas, seule sa place dans la hiérarchie d'un pied qui porte deux actions.

- **Aucune date, aucun score, aucune confiance.** `suggested_at` daterait l'indice et non l'affaire,
  et ferait chercher un rafraîchissement qui n'existe pas ; la règle 3 ne produit aucune probabilité,
  elle exige « exactement une » affaire active. Afficher une nuance que la donnée ne porte pas est
  la valeur par défaut trompeuse que `CLAUDE.md` §18 interdit.

- **Le refus se lit DANS le bloc, en `role="alert"`, et le bloc reste rendu** (§5.13, §5.16) :
  disparaître sur un refus retirerait le seul endroit où lire la cause. Les quatre refus sont ceux
  du classement manuel, **mot pour mot** — un même refus ne se formule pas de deux façons selon le
  bouton qui l'a demandé (§5.3 sexies).

- **La commande n'est jamais éteinte d'avance, quel que soit le rôle** (§5.3, §5.13, §5.16, §5.21,
  sans exception) : l'écran ne calcule aucun droit, il appuie et traduit le refus. *Depuis `CRM-093`
  (§5.59)* : la capacité d'écrire l'affaire suggérée, rendue par la base sur sa ligne, l'éteint avec
  son motif — une capacité, jamais un rôle ; le refus reste traduit quand elle n'a pas pu être lue.

- **Une suggestion dont l'affaire n'est pas lisible ne rend RIEN** — ni bloc, ni mention, ni
  identifiant. C'est la règle du §5.29 pour un bloc masqué et du §5.33 pour un budget masqué :
  l'écran ne nomme jamais ce qu'il cache. Écrire « une affaire vous est suggérée » divulguerait son
  existence par la bande.

- **Aucune suggestion dans la LISTE ni dans l'arborescence.** Le §5.4 bis tient une densité que ce
  bloc ne défait pas — une ligne porte un expéditeur, un objet et une date —, et le §5.3 septies a
  déjà tranché dans le même sens pour le geste de sommeil : ce qui aide à **décider** vit dans le
  message ouvert.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le bloc emprunte au §5.10 sa carte, au
  §5.4 sa pilule, au §5.11 son icône et au §5.5 ses variantes.

### 5.4 quater RETIRER un message de son affaire — `CRM-055` tranche 2

*`docs/SPEC-mail-subsystem.md` §16.5.5. La commande vit dans le pied du message ouvert, et
uniquement quand ce message est CLASSÉ : un message non classé n'a aucune affaire à quitter.*

- **En bas du pied, dans un bloc séparé par une bordure haute `--color-border`**, sous la pilule de
  l'affaire et sous le formulaire de réponse. Même place et même motif qu'au §5.3 quater : un
  retrait n'est pas ce qu'on vient faire sur un message.

- **La commande qui OUVRE la confirmation est secondaire, pas destructive**, et porte l'icône
  `MailX`. `Mail` dirait l'arrivée, `Trash2` dirait une destruction qui n'a pas lieu : le message
  survit au geste, il change seulement d'appartenance. Le §9 interdit qu'une icône serve deux
  objets, et c'est `MailX` qui distingue ce geste de la ligne « Message reçu » du §5.11.

- **La confirmation vit dans le flux, jamais en modale** — le §5 n'en déclare aucune, et le
  §5.3 quater a déjà tranché ce cas. Le focus y entre, et **revient à la commande** si l'on annule.

- **Elle porte DEUX phrases, et la seconde est le tout de ce chapitre.** La première dit ce qui
  n'arrive pas — rien n'est supprimé, le message repasse en non classé. La seconde nomme une
  CONSÉQUENCE possible : l'appelant qui ne voyait ce message que par son affaire cesse de le voir.
  **Elle énonce la condition, elle ne devine pas un rôle** : l'écran ne sait pas de quelles boîtes
  l'appelant répond, et le déduire ferait passer une décision de la base pour une décision d'écran.

- **Aucune commande n'est éteinte d'avance selon le rôle** — §5.3, §5.13, §5.16, §5.21, §5.23,
  §5.25, §5.27, §5.28, sans exception ici non plus. L'écran offre, envoie, et traduit le refus. *Depuis
  `CRM-093` (§5.59)* : « Retirer de l'affaire » s'éteint avec son motif quand la base rend refusée
  l'écriture de l'affaire quittée.

- **Le refus a son PROPRE dictionnaire**, distinct de celui du classement. Réemployer « Vous ne
  pouvez pas classer ce message dans cette affaire » sur un retrait décrirait le geste inverse de
  celui qui vient d'être tenté — c'est le défaut trouvé sur les objectifs et corrigé par la
  décision 535, et il ne se répète pas ici.

- **Aucune couleur, aucun jeton et aucune règle nouvelle** : le bloc emprunte au §5.3 quater sa
  grammaire de confirmation, au §5.5 ses variantes, et au §5.4 son pied de message.

### 5.4 quinquies L'état LU / NON LU dans l'inbox — `CRM-057` tranche 2

*Proposé le 2026-10-26 avec la spécification et validé le même jour (décision 716, variante : le total reste), `docs/SPEC-mail-subsystem.md` §18 bis, qui dit ce qui est lu, par qui et
quand ; les règles ci-dessous ne disent que de quoi il a l'air. **Aucun jeton n'est ajouté** : tout est emprunté à la
ligne non lue des notifications (§5.43).*

- **UNE LIGNE DE FIL NON LUE PORTE LE LISERÉ GAUCHE DE 3 px `--color-brand`, ET SON OBJET EN GRAISSE FORTE.** C'est la
  ligne non lue du §5.43, réemployée : le même état doit se reconnaître d'une surface à l'autre. La ligne lue garde
  exactement son aspect d'avant la tranche. **Le liseré se cumule avec la sélection** (`--color-brand-soft`, §5.4) : une
  ligne ouverte puis remise non lue garde les deux repères, qui disent deux choses.

- **LE §1 EST TENU PAR UN MOT.** Le nom accessible du bouton de la ligne commence par « Non lu, » ; l'état ne repose
  jamais sur le seul liseré ni sur la seule graisse.

- **L'ARBORESCENCE GARDE SON TOTAL ET Y AJOUTE LA PASTILLE DES NON LUS** (décision 716). Le total reste le nombre
  `--color-text-3` `tabular-nums` du §5.4, à droite ; la pastille se pose **avant** lui — celle de la cloche du §5.43 :
  `--color-brand` à texte `--color-white`, `--text-xs` `tabular-nums`, `rounded-full`, **absente à zéro** et pendant la
  lecture, « 99+ » au-delà de 99, le nom accessible gardant le compte exact (« 3 messages non lus »). Les deux nombres
  se distinguent par la forme — un aplat de marque contre un chiffre gris — et non par la seule couleur. Le nœud qui
  porte un non lu passe en graisse moyenne.

- **LE MARQUAGE MANUEL EST LE BOUTON DES NOTIFICATIONS**, posé dans l'en-tête du message ouvert : icône seule dans une
  cible `--size-target`, `Mail` pour « Marquer comme non lu », `MailOpen` pour « Marquer comme lu », le libellé en
  `aria-label` et en `title`. Mêmes icônes, même sens qu'au §5.43 ; le §9 n'est pas enfreint, c'est le même geste sur le
  même état.

- **« TOUT MARQUER COMME LU » EST UN BOUTON DISCRET ET COMPACT, DANS UNE RANGÉE D'ACTION EN TÊTE DE LA LISTE**, sous
  l'en-tête du panneau, aligné à droite et séparé des fils par une bordure basse `--color-border` ; icône `CheckCheck`
  et libellé visible. *Écart à la proposition, vu en capture le 2026-10-26* : posé dans l'en-tête, à gauche de la
  bascule de sommeil, il ne tenait pas à 360 px — les deux libellés passaient sur deux et trois lignes. Il est **absent** quand la page ne porte aucun non lu — un geste
  sans effet possible ne s'offre pas — et ne demande pas de confirmation : il se défait ligne à ligne.

- **UN MARQUAGE QUI ÉCHOUE NE CHANGE RIEN À L'ÉCRAN** : le message d'erreur s'affiche dans le panneau de lecture en
  `role="alert"`, et la ligne garde son état. Montrer lu ce que la base n'a pas enregistré est la simulation de succès
  que `CLAUDE.md` §18 interdit.

- **LES NON-LUS NE REMONTENT PAS** : l'ordre reste le plus récent en haut (§5.43). Un second critère de tri ferait sauter
  une ligne au moment où on vient de la lire.

### 5.4 sexies Copie cachée et pièces jointes dans le formulaire d'envoi — `CRM-058` tranche 2

*Proposé le 2026-10-26 avec `docs/SPEC-mail-subsystem.md` §19 bis, validé le même jour (décision 720). Aucun jeton
n'est ajouté.*

- **« Ajouter Cci » est un lien discret sous le champ « Destinataires »** — le formulaire n'a pas de champ « Copie » —, qui révèle le champ « Cci » et prend le focus ; le
  champ ne se replie pas une fois rempli. Une copie cachée est un geste rare : l'afficher d'office alourdirait chaque
  envoi.
- **« Joindre des fichiers » est un bouton secondaire compact, icône `Paperclip`** — celle des pièces jointes à la
  réception, même objet —, qui ouvre le sélecteur du système ; la zone du formulaire accepte aussi le glisser-déposer,
  signalée par une bordure `--color-brand` pendant le survol d'un fichier.
- **Chaque fichier est une ligne** : nom tronqué au milieu de la ligne, taille en `--text-sm` `tabular-nums`, un bouton
  icône `X` « Retirer {nom} » en cible `--size-target`. Pendant le dépôt, la ligne dit « Envoi du fichier… » ; un dépôt
  refusé reste dans la liste avec son motif en `--color-danger` et `role="alert"`, jusqu'à son retrait.
- **Le total et le plafond sont écrits sous la liste** — « 2 fichiers, 3,4 Mo sur 10 Mo » — et le bouton d'envoi s'éteint
  avec son motif quand un plafond est dépassé ou qu'un dépôt est en cours ; la base refuse de toute façon.
- **Le message archivé** affiche « Cci : … » sous « Copie », et ses pièces comme celles d'un message reçu (§5.4).
- **Le sélecteur « Expédier depuis » présélectionne l'identité par défaut de la personne** (INC-335, décision 805), à
  défaut son unique identité. Sinon, sa première option est « Choisir une adresse » : un sélecteur sans option vide
  afficherait la première adresse sans l'avoir choisie. L'identité de service n'y figure jamais. Sans identité à soi, le
  formulaire dit où en déclarer une, sans sélecteur.

### 5.5 Boutons

| Variante | Style |
|---|---|
| Primaire | Fond `--color-brand`, texte blanc, `--radius-sm`, survol `--color-brand-hover` |
| Secondaire | Fond blanc, bordure `--color-border`, survol `--color-hover` |
| Destructif | Rouge, plein ou contour, toujours séparé des actions primaires |
| Discret | Texte seul, réservé aux actions tertiaires |

Hauteur minimale 40 px. Anneau de focus 2 px `--color-brand` avec décalage.

**Deux tailles, et une seule cible.** La taille *normale* porte son libellé en `--text-base` avec
un rembourrage horizontal de 16 px ; la taille *compacte* le porte en `--text-sm` (13 px) avec 8 px
de rembourrage. **La hauteur minimale de 40 px ne change pas** : une action tertiaire est un texte
plus discret, jamais une cible plus petite — le §8 ne connaît pas d'exception. La taille compacte
est réservée aux actions tertiaires accompagnant une métadonnée de 13 px, comme les deux gestes de
l'auteur au §5.10 ; l'employer pour une action principale contredirait la hiérarchie du §2.

### 5.5 bis Pilule de track — `CRM-020`

Composant de la barre latérale (§4). `rounded-full`, hauteur minimale `--size-target`, fond de la
couleur douce du track, texte à sa couleur pleine, **précédé de son icône Lucide**.

| Jeton `tracks.color` | Fond | Texte |
|---|---|---|
| `brand` | `--color-brand-soft` | `--color-brand` |
| `success` | `--color-success-soft` | `--color-success` |
| `accent` | `--color-accent-soft` | `--color-ink` |
| `danger` | `--color-danger-soft` | `--color-danger` |
| `neutral` | `--color-hover` | `--color-text-2` |

`accent` porte son texte en **encre** et non en jaune : le jaune sur jaune doux n'atteint pas le
contraste AA du §8. `neutral` emploie les neutres existants plutôt qu'un « neutre doux » que la
palette ne déclare pas.

La correspondance vit à un seul endroit, `webapp/src/app/presentation-tracks.ts`, avec un repli
documenté vers `neutral` : la valeur vient du backend, et un type ne garantit jamais une valeur
(`docs/SPEC-types.md`). Idem pour l'icône, dont le catalogue se replie sur `Folder`.

**Les pilules de track ne sont pas cliquables à ce stade** : un track s'ouvre sur ses channels,
livrés par `CRM-021`. Voir §12.4.

### 5.6 Badges et pilules

`rounded-full`, fond de la couleur à 10–15 %, texte à la **déclinaison lisible** de la couleur
(`--color-*-on-soft`), **précédés d'un point ou d'une icône** afin que l'information ne repose
jamais sur la seule couleur.

**« À la déclinaison lisible » et non « à la couleur pleine » : voir l'écart §12.5.** La
formulation d'origine est incompatible avec le §8 pour trois des cinq jetons de donnée. Savoir si
cette correction vaut pour **tous** les badges du produit reste ouvert
(`docs/INCONSISTENCY_REPORT.md`, INC-028).

### 5.7 Champs de formulaire

Libellé au-dessus, 13 px, `--color-text-2`. Champ 40 px de haut, bordure `--color-border`,
focus `--color-brand`. Texte d'aide sous le champ en 13 px `--color-text-3`. Erreur en
`--color-danger` avec icône, `role="alert"`, associée au champ par `aria-describedby`.

Un champ **obligatoire pour la transition en cours** est signalé par un astérisque et la mention
« requis pour passer à <étape> » — l'utilisateur doit comprendre *pourquoi* il est requis.

*Révisé le 2026-10-25 (INC-134, décision 688).* La mention s'écrit **« Requis à l'étape <étape> »** :
le formulaire ne connaît que l'étape **courante** (`docs/SPEC-form-composer.md` §4.4), et « pour passer
à » demandait à l'utilisateur de rejoindre l'étape où il se trouve déjà. Elle reste un texte de
13 px `--color-text-3` sous le libellé, sans rôle ARIA, l'étape interpolée par une clé (§10). Aucun
jeton, aucune forme nouvelle.

### 5.7 bis Case à cocher et valeurs en lecture seule — `CRM-037`

Deux règles ajoutées par le premier formulaire réellement rendu, l'une et l'autre trouvées **en
regardant une capture** et non en lisant un test :

- **Une case à cocher occupe une ligne de hauteur `--size-target`.** La case elle-même reste à
  **24 px** — l'agrandir jusqu'à 40 px la ferait passer pour un champ de saisie —, et son libellé
  lui sert de **cible étendue** par son `for`. Sans cette ligne, une case de 16 px isolée était la
  seule cible interactive du produit sous les 40 px du §8.
  **24 px et non 20 :** l'échelle du §3 est fermée, et `--spacing-5` n'existe pas. Écrit d'abord
  en `size-5`, le rendu perdait **silencieusement** sa taille — la classe n'était pas engendrée du
  tout, exactement le défaut que le §11 décrit. Trouvé par le contrôle de classes, pas à l'œil.
- **Une valeur affichée en lecture seule dont le type est un montant, une date ou un horodatage se
  rend en donnée technique** au sens du §2 : monospace, chiffres tabulaires. La règle vit déjà dans
  `webapp/src/styles/app.css`, portée par `code` ; le rendu l'emploie plutôt que de la dupliquer
  dans une classe. `url` en est exclue : une adresse se lit, elle ne se compare pas colonne par
  colonne.

Le rendu conditionnel lui-même — composition, section repliée, mention d'exigence, accessibilité
des erreurs — est spécifié dans `docs/SPEC-form-composer.md` §4, et non ici : ce document donne les
règles visuelles, pas l'algorithme qui décide **quels** champs sont rendus.

### 5.7 ter Champ qui s'enregistre pour lui-même — `CRM-037`

Le formulaire d'une card n'a **aucun bouton d'enregistrement** : chaque champ écrit sa propre valeur
dès qu'elle est arrêtée (`docs/SPEC-form-composer.md` §4 bis.2 et §4 bis.3). Six règles visuelles en
découlent, et elles valent pour tout champ du produit adoptant ce mode.

- **La mention d'état vit sous le champ**, à la place et dans la graduation du texte d'aide du §5.7 :
  13 px, sous le contrôle, jamais en tête d'écran. Un état d'enregistrement se lit près de ce qu'il
  concerne (§5.13, §5.16).
- **Trois mentions, jamais deux à la fois** : « Enregistrement… » en `--color-text-3`,
  « Enregistré » en `--color-success`, le refus en `--color-danger-on-soft` sur `--color-danger-soft`
  avec son icône, comme toute erreur de champ du §5.7.
- **La confirmation remplace l'envoi**, elle ne s'y ajoute pas : deux mentions superposées feraient
  croire à deux écritures.
- **Le contrôle n'est jamais désactivé pendant l'envoi.** Un contrôle désactivé perd le focus du
  clavier, ce que le §5.13 interdit ; et l'écriture est trop courte pour qu'une attente soit
  lisible.
- **Un refus n'efface pas la saisie.** Elle reste à l'écran avec son explication : rejeter une saisie
  sans le dire est la « valeur par défaut trompeuse » que `CLAUDE.md` §18 interdit.
- **L'alerte de valeur manquante et l'alerte de refus coexistent.** Elles disent deux choses
  différentes — le champ est exigé, et la dernière écriture a échoué — et `aria-describedby` les
  cite toutes les deux (`docs/SPEC-form-composer.md` §4 bis.9).

Aucune couleur nouvelle : `--color-success` sert déjà aux pilules du §5.6, et le couple
danger/danger-soft aux erreurs du §5.7.

### 5.7 quater Champ exigé par un déplacement refusé — `CRM-037`

Le §5.7 signale un champ « obligatoire pour la transition en cours » par un astérisque et la mention
« requis à l'étape *<étape>* » (« requis pour passer à *<étape>* » jusqu'à la décision 688). Il en manquait un second cas, que `CRM-041` a rendu possible : un
déplacement **refusé** pour champs manquants, dont l'utilisateur reprend la saisie sur la fiche
(`docs/SPEC-form-composer.md` §4 ter). Ce que cet écran **choisit** de mettre en évidence est
spécifié là-bas ; les règles ci-dessous ne disent que de quoi il a l'air.

- **La mise en évidence emploie `--color-brand`, jamais `--color-danger`.** Le champ est *demandé*,
  il n'est pas *fautif* : la teinte de danger est celle de l'erreur de saisie (§5.7) et du refus
  d'écriture (§5.7 ter), et l'employer ici dirait que la valeur est mauvaise là où elle est
  seulement absente. Un liseré **gauche de 3 px** `--color-brand` sur une surface `--color-surface`,
  `--radius-sm`, rembourrage 12 px. C'est le liseré de la carte de board (§5.1) tourné d'un quart de
  tour, et aucun jeton n'est ajouté.

- **Le liseré n'informe pas, il accompagne.** L'information est portée par une **mention en toutes
  lettres**, 13 px `--color-brand`, précédée de l'icône Lucide `ArrowRightLeft` en `aria-hidden` —
  la même que la famille « Étapes » du fil (§5.11), puisque c'est le même geste qui est en cause.
  Le §1 s'applique sans exception : une couleur ne porte jamais seule une information.

- **La mention du §5.7 n'est pas remplacée, elle s'ajoute.** Un champ peut être obligatoire à l'étape
  courante *et* exigé par le déplacement demandé ; les deux phrases sont vraies et disent deux choses
  différentes. C'est la règle du §5.7 ter sur la coexistence de l'alerte de manque et de l'alerte de
  refus, appliquée aux mentions.

- **Le premier champ exigé prend le focus à l'arrivée**, et son bloc est amené au centre. Faire
  défiler sans déplacer le focus laisserait l'utilisateur au clavier en tête de page : le §8 ne
  connaît pas d'exception à la parité souris / clavier. Le geste ne se produit **qu'une fois par
  adresse** — un défilement qui reprendrait la main pendant la saisie serait un vol de focus — et
  respecte `prefers-reduced-motion` (§6).

- **Aucune bannière en tête de formulaire.** Le §5.13 et le §5.16 ont déjà tranché deux fois que le
  message se lit près de ce qu'il concerne ; une liste récapitulative en tête dirait une seconde fois
  ce que chaque champ dit déjà, et éloignerait l'information du contrôle à remplir.

- **La commande qui mène ici est un LIEN, pas un bouton**, et elle vit dans le bandeau de refus du
  board (`docs/SPEC-workflow-engine.md` §7.10). Elle change d'adresse : en faire un bouton lui
  retirerait le clic du milieu, le nouvel onglet et la copie de l'adresse, que le §12.1 a déjà
  retenus comme le motif de préférer un lien à un contrôle.

### 5.7 quinquies Points de checklist exigés par un déplacement refusé — `CRM-068` T2

*Écrit le 2026-10-26 avant le code, `docs/SPEC-checklists.md` §3.4 et §4.* Le refus `checklist_incomplete` vit dans le
**bandeau de refus du board**, exactement comme celui des champs exigés (§5.7 quater) : même alerte `role="alert"`, même
place. Sa phrase dit la règle — « Ces points de la checklist doivent être cochés avant ce déplacement : » —, puis la
liste des points manquants, leurs libellés tels que la base les rend, dans l'ordre de l'étape. **Aucun lien vers la
fiche tant qu'elle ne montre pas la checklist** (T3) : un lien vers un écran où le geste n'existe pas serait la commande
morte du §5.10. Aucune couleur, aucun jeton, aucune icône nouvelle.
*Révisé le 2026-10-27 par T3b (décision 759)* : la fiche montre la checklist depuis T3a. Le bandeau porte donc le lien
**« Cocher ces points »** vers la fiche (`#checklist`), dans la forme du lien « Renseigner » des champs exigés
(§5.7 quater) ; à l'arrivée, le bloc est amené en vue et le premier point **exigé non coché** prend le focus, une seule
fois par adresse.
*Précisé le 2026-10-27 (décision 765)* : l'arrivée **attend la fin de la lecture de la capacité** d'écrire sur l'affaire
— la case, éteinte sans motif pendant cette lecture (§5.59), refusait le focus, et l'arrivée était perdue sous charge.
Refusée, la capacité ne s'attend plus : le bloc est amené en vue, sans focus.

### 5.8 États systématiques

Toute vue traite explicitement : chargement (squelettes, pas de spinner plein écran), vide
(message et action), erreur (message compréhensible et action de reprise), et absence de droit
(explication, pas une page blanche).

*`CRM-161` T2.c, décision 974.* **La coquille fait attendre la page tant qu'elle lit les espaces** : la zone principale rend
alors un squelette de liste (`SkeletonListe`, six lignes, « Chargement en cours »), à côté des squelettes du fil d'Ariane et
des tracks de la barre ; la page se monte ensuite, l'espace connu. Une page montée avant lisait sans espace.

### 5.9 Tableau de données — `CRM-042`

Premier tableau du produit, livré par la vue liste d'un channel. Le §4 l'annonçait — « board kanban
[…] **ou vue liste** » — sans lui donner une seule règle visuelle. Elles sont écrites ici ; ce que
le tableau **montre** — colonnes, tris, filtres, pagination — est spécifié dans
`docs/SPEC-cards.md` §12, et non ici.

- **Sémantique, jamais simulée.** `table`, `thead`, `tbody`, `th scope="col"`. Une grille de `div`
  prive un lecteur d'écran de la navigation par cellule et de l'en-tête rappelé à chaque cellule.
  Un `role="table"` posé sur des `div` reconstitue au mieux ce que l'élément donne gratuitement.
- **Une ligne = `--size-target`** de hauteur — 40 px, la cible minimale du §8 — et **une seule
  ligne de texte par cellule**, en ellipse, la valeur entière portée par l'attribut `title`. C'est
  la « densité maîtrisée » : un tableau se balaye en diagonale, ce qu'un texte replié interdit.
  L'écart avec la carte de board (§5.1), qui accorde deux lignes au titre, est **voulu** : une
  carte se lit, une ligne se balaye.
- **En-tête collant**, fond `--color-bg`, texte `--color-text-2`, 13 px, comme les libellés de
  champ du §5.7. Séparateur bas 1 px `--color-border`.
- **Séparateurs de lignes, pas de zébrures.** Une bordure basse `--color-border` par ligne. Le
  fond alterné ajoute une couleur qui ne porte aucune information, contre le §1.
- **Survol de ligne** : `--color-hover`. C'est le seul retour visuel, la ligne entière n'étant pas
  cliquable — seul le titre est un lien, pour que la cible du clic soit la cible annoncée.
- **Tri** : un `button` occupe l'en-tête de la colonne triable, et le `th` porte
  `aria-sort="ascending" | "descending" | "none"`. L'icône de sens (`ArrowUp`, `ArrowDown`,
  `ArrowUpDown` de Lucide) accompagne le libellé sans le remplacer : la direction ne repose jamais
  sur la seule icône, `aria-sort` la porte aussi.
- **Alignement** : texte à gauche, **données techniques à droite** — montants et dates, en
  monospace à chiffres tabulaires (§2). Un montant aligné à gauche ne se compare pas colonne par
  colonne, ce qui est la seule raison d'avoir des chiffres tabulaires.
- **Cellule sans valeur : vide.** Ni tiret, ni « — », ni « non renseigné ». Un tiret est un
  caractère que rien ne distingue d'une donnée ; le vide est le seul rendu qui ne prétende rien.
- **Débordement horizontal** : conteneur `overflow-x: auto` portant `.indique-debordement-x`
  (§12.6). Aucun `scroll-snap`, contrairement au board : il n'y a pas de colonne sur laquelle
  s'ancrer.
- **Pagination** : deux boutons secondaires encadrant le rang courant écrit en toutes lettres
  (« Page 2 sur 5 »). Ils sont **désactivés** aux extrémités, jamais masqués — un état désactivé
  reste lisible et explique pourquoi l'action est indisponible (§8).

### 5.10 Panneau de commentaires — `CRM-043`

Premier fil de discussion du produit. Il occupe la **colonne de droite** du détail de card (§5.3),
que `CRM-037` avait laissée vide en nommant l'écart. `CRM-044` y fondra les autres flux — le
panneau est donc écrit comme la première voie d'un fil unifié, non comme un composant isolé.

- **Ordre chronologique CROISSANT** : le plus ancien en haut, le composeur en bas. C'est l'inverse
  du board (§5.1) et de toute liste de nouveautés, et c'est délibéré — on lit une conversation dans
  le sens où elle s'est tenue. La règle est écrite ici pour que `CRM-044` ne l'inverse pas par
  habitude.
- **Un commentaire = une carte discrète** : fond `--color-surface`, coins `--radius-sm`, sans
  bordure ni ombre. La carte du §5.1 est cliquable et porte une élévation ; celle-ci ne mène nulle
  part et n'en porte pas. Le corps est rendu en **texte brut**, `white-space: pre-wrap`, jamais
  interprété comme du markdown (`docs/SPEC-cards.md` §13.13).
- **En-tête d'un commentaire** : avatar 24 px, nom de l'auteur puis date absolue en 13 px
  `--color-text-2`. Si le profil a été supprimé, le nom devient « Compte supprimé » et le corps
  reste intact. Cette règle est livrée par `CRM-022`, qui ferme INC-014 sans inventer un UUID.
- **Mention « modifié »** : suffixe 13 px `--color-text-2` après la date, la date de modification
  portée par l'attribut `title`. Jamais une icône seule.
- **Commentaire supprimé** : la place est **tenue**, le corps remplacé par « Commentaire supprimé »
  en italique `--color-text-2`. Il n'y a rien d'autre à afficher — la base ne porte plus de corps
  (`docs/SPEC-cards.md` §13.4). Le masquer ferait disparaître un tour de parole d'une conversation.

  **Retiré par un tiers, la mention le dit** : « Commentaire retiré par la modération », même
  forme, même teinte. La distinction vient de la donnée — `deleted_by` non nul et différent
  d'`author_id` —, jamais d'un calcul d'écran. **Le nom du modérateur n'est pas affiché** : dire
  *qu'un tiers* a retiré un propos et dire *qui* l'a retiré ne sont pas la même divulgation
  (`docs/SPEC-cards.md` §13.13, point 7).
- **Composeur** : `textarea` de trois lignes qui grandit avec le contenu, libellé visuellement
  masqué (§12.3), bouton primaire « Publier » désactivé tant que le champ est vide ou blanc. Il est
  **toujours rendu** : l'interface ne calcule aucun droit d'écriture, elle envoie et traduit le
  refus du backend (§12.5 bis ci-dessous).
- **Le refus est un message, pas une absence.** Un `403` rend une alerte `--color-danger` sous le
  composeur, dont le texte nomme la cause — « vous ne pouvez pas commenter cette affaire » — et le
  contenu saisi est **conservé**. Vider le champ après un refus ferait perdre le texte à
  l'utilisateur pour une erreur qui n'est pas la sienne.
- **Actions de l'auteur** : « Modifier » et « Supprimer », boutons tertiaires 13 px, visibles au
  survol **et au focus clavier** (§8) — jamais au survol seul. La suppression demande une
  confirmation explicite (§6), son caractère irréversible étant nommé dans le libellé.

  **Elles occupent toujours leur propre ligne**, alignées à droite, sous le nom et la date. Trois
  autres dispositions ont été essayées et **écartées sur capture**, non par principe : partageant la
  ligne de la métadonnée, elles la rétrécissaient jusqu'à couper « 10/08/2026 18:14 » en deux, et en
  **permanence**, puisque des actions transparentes occupent quand même leur place ; en flux sans
  repli, la même ligne se brisait sur trois ; en superposition absolue, elles **recouvraient** la
  date et le début du corps. Une ligne réservée ne cache rien et ne décale rien.

  **Ouvrir la correction déplace le focus dans le champ**, curseur en **fin** de texte. Sans cela,
  activer « Modifier » au clavier laisse le focus sur un bouton qui vient de disparaître, et le
  premier caractère saisi s'insère avant le texte existant. Les deux défauts ont été trouvés par la
  preuve clavier, pas à la lecture.

  **La confirmation n'est pas une modale** : le §5 n'en déclare aucune, et en inventer une pour
  l'occasion ferait porter au design system un composant que personne n'a spécifié. Elle prend la
  place du corps du commentaire, dans le flux du document — ce qui la rend atteignable au clavier
  sans piège de focus.

  **Une pierre tombale n'offre aucune action** : le trigger refuse toute écriture ultérieure
  (`docs/SPEC-cards.md` §13.4), et un bouton qui ne peut pas aboutir est une commande morte.

  **Ce que ces actions ne sont pas** : un contrôle d'accès. L'écran compare `author_id` à
  l'identifiant de session pour ne pas proposer un geste voué au refus ; la règle est tenue par la
  politique `UPDATE`, qui exige l'auteur **et** le droit d'écriture courant. Lorsque la comparaison
  se trompe — droit fin retombé depuis le chargement —, le backend rend `200` et **zéro ligne**, et
  l'écran le dit au lieu d'afficher une modification qui n'a pas eu lieu.
- **Action de modération** : sur le commentaire d'**un tiers**, un `admin` du workspace reçoit
  **une seule** action tertiaire — *Supprimer*. Jamais *Modifier*. La forme porte ici la règle du
  backend au lieu de la contredire : le trigger ne laisse au tiers que la pose de la pierre tombale
  (`docs/SPEC-cards.md` §13.6), et un écran qui offrirait les deux enseignerait une règle fausse.

  **Elle n'est offerte qu'à qui peut aboutir.** L'écran lit le rôle courant dans
  `workspace_members` ; ce n'est pas une autorisation — la politique `card_comments_moderation` la
  tient —, c'est le refus d'une **commande morte**. MESURÉ : un non-administrateur qui tente le
  geste reçoit `200` et zéro ligne, soit un bouton qui ne dit rien et ne fait rien, exactement ce
  que la règle de la pierre tombale ci-dessus proscrit.

  **La confirmation est un texte DISTINCT de celui de l'auteur.** Retirer le propos d'un collègue
  et supprimer le sien n'engagent pas la même chose : la confirmation de modération nomme que le
  commentaire appartient à quelqu'un d'autre, et que **le retrait sera enregistré sous votre nom**.
  Un texte unique obligerait à choisir entre taire la trace au modérateur et alourdir le geste
  ordinaire de l'auteur.
- **Quatre états** (§5.8), et le vide dit « aucun commentaire pour le moment » — sans quoi un
  panneau vide serait indistinguable d'un panneau en panne.
- **Sous 1024 px**, le panneau passe **sous** le formulaire, dans l'ordre du document : une
  conversation se lit après le dossier qu'elle commente.

### 5.11 Timeline unifiée — `CRM-044`

Le §5.10 annonçait le panneau de commentaires comme « la première voie d'un fil unifié ».
`CRM-044` fond les deux : la colonne de droite du détail de card (§5.3) porte **un seul fil**,
alimenté par deux sources — les commentaires et les événements de `card_events` — et filtrable par
famille. Les règles du §5.10 restent en vigueur pour les commentaires ; celles ci-dessous
s'ajoutent, elles ne les remplacent pas.

- **L'ordre du §5.10 est reconduit sans exception : chronologique CROISSANT**, le plus ancien en
  haut, le composeur en bas. Un fil d'activité se lit habituellement du plus récent au plus ancien ;
  ce fil-là contient une conversation, et une conversation se lit dans le sens où elle s'est tenue.
  Inverser l'un briserait l'autre.

- **Un événement n'est pas une carte.** Là où un commentaire est une carte discrète
  (`--color-surface`, `--radius-sm`), un événement est une **ligne** : une pastille d'icône de
  28 px à gauche — carré `--radius-md`, fond doux, icône Lucide 16 px à la couleur pleine, comme
  le §9 la définit —, un texte de 14 px, une date de 13 px `--color-text-2`. La différence de forme
  porte la différence de nature — l'un est une parole, l'autre un fait. Sans elle, le fil serait
  une suite de blocs équivalents où l'œil ne distinguerait plus ce qui a été dit de ce qui est
  arrivé.

- **Aucun filet vertical ne relie les événements**, et c'est une décision prise **après avoir
  regardé** (`docs/JOURNAL.md` décision 212). La règle avait d'abord été écrite ici : un filet de
  1 px derrière les pastilles, interrompu derrière les commentaires. La capture
  `docs/captures/CRM-044/fil-unifie-1440.jpg` montre que la distinction carte / ligne porte déjà
  seule la lecture du fil, et qu'un filet s'interrompant à chaque prise de parole produirait une
  ligne pointillée dont les trous ne signifieraient rien de plus que ce que la forme dit déjà.

- **Une couleur par famille**, et **aucune autre** — les jetons du §1, jamais une teinte inventée :

  | Famille | Types | Pastille | Icône Lucide |
  |---|---|---|---|
  | Discussion | commentaires | **aucune pastille** — un commentaire est une carte (§5.10), pas une ligne d'événement | — |
  | Étapes | `moved` | `--color-brand-soft`, icône `--color-brand` | `ArrowRightLeft` |
  | Champs | `field_changed` | `--color-hover`, icône `--color-text-2` | `PencilLine` |
  | Organisation | `channel_changed`, `workflow_changed`, `track_moved` (`CRM-162`, §5.112) | `--color-accent-soft` pour `channel_changed`, `--color-brand-soft` pour `workflow_changed`, `--color-hover` pour `track_moved` | `FolderSync`, `Workflow`, `FolderSymlink` |
  | Cycle de vie | `created`, `assigned`, `archived`, `unarchived`, `trashed`, `restored` | `--color-success-soft` pour `created` et `restored`, `--color-accent-soft` pour `assigned` et `unarchived`, `--color-hover` pour `archived` et `trashed` | `Sparkles`, `UserRoundCog`, `Archive`, `ArchiveRestore`, `Trash2`, `RotateCcw` |

  La famille **Discussion** est la seule à ne porter ni pastille ni icône : ses lignes ne sont pas
  des événements, ce sont les cartes du §5.10, et leur donner en plus une pastille reviendrait à
  décorer deux fois la même distinction.

  La couleur ne porte **aucune information seule** (§8) : le libellé dit toujours ce qui s'est
  passé, et l'icône est redondante avec lui.

- **La barre de filtres n'existe que s'il y a quelque chose à filtrer** — décision prise après
  avoir regardé `docs/captures/CRM-044/fil-vide-1440.jpg`, où cinq bascules affichant « 0 »
  surmontaient « aucun événement pour le moment » : un contrôle sans objet. Le seuil porte sur le
  fil **chargé**, jamais sur le fil filtré — sinon éteindre toutes les familles ferait disparaître
  le moyen de les rallumer.

- **Filtres : une barre de cinq bascules** — *six depuis `CRM-067`, qui ajoute « Activités » (§5.63)* —, en haut du panneau, hauteur `--size-target`,
  `rounded-full`, état actif en `--color-brand-soft` / `--color-brand` **et en graisse moyenne** —
  la couleur douce seule ne distinguait pas assez une bascule éteinte d'une bascule active, vu sur
  `docs/captures/CRM-044/fil-filtre-1440.jpg`. L'état éteint porte une bordure `--color-border` sur
  fond `--color-surface`, et `aria-pressed` le dit toujours (§8). Ce sont des boutons
  `aria-pressed`, non des cases à cocher : ils n'appartiennent à aucun formulaire et ne se
  soumettent pas. Toutes actives à l'ouverture.

- **Le compte est écrit sur chaque bascule** — « Étapes 2 » — dans **son propre élément**, jamais
  comme un nœud de texte accolé au libellé : MESURÉ (décision 212), un nœud de texte nu devient un
  élément flex anonyme que `gap` ne sépare pas, et la capture montrait « Discussion1 ». Il compte
  ce que la source contient, **pas** ce que le filtre laisse voir. Un compte qui suivrait le filtre vaudrait toujours
  zéro sur une famille éteinte, et ne dirait plus rien.

- **Acteur nommé lorsqu'il est connaissable.** `CRM-022` ferme INC-014 : le fil affiche « par
  Untel » lorsque `actor_id` résout un profil partagé. Une valeur nulle reste muette, puisqu'elle
  peut désigner une action de service comme un compte supprimé ; le fil n'invente jamais la cause.

- **Un libellé non résolu n'est pas une phrase tronquée.** Lorsque le nom d'une étape ou d'un champ
  n'est pas disponible, la ligne montre le libellé générique de son type — « Étape franchie », sans
  le détail. Aucune phrase n'est construite par concaténation (§10), et aucun `undefined` n'atteint
  l'écran.

- **États** (§5.8) : chargement, erreur avec reprise, et **deux vides distincts** — « aucun
  événement pour le moment » lorsque les deux sources sont vides, et « aucun élément pour ces
  filtres » lorsqu'elles ne le sont pas. Confondre les deux ferait passer un filtre trop restrictif
  pour une affaire sans histoire.

- **Sous 1024 px**, le fil passe sous le formulaire, comme le panneau du §5.10.

- **La barre de filtres SE REPLIE, elle ne défile pas** — décision prise après avoir regardé
  (`docs/JOURNAL.md` décision 212). Écrite d'abord avec un défilement horizontal dans son
  conteneur, elle laissait « Cycle de vie » **coupé hors du panneau à 1440 px** : la colonne de
  droite est étroite quelle que soit la largeur de l'écran. Un contrôle dont la dernière option
  sort du cadre est un contrôle qui **cache** une option, ce que le §7 admet pour un tableau ou un
  board — dont on sait qu'ils défilent — mais pas pour cinq bascules.

### 5.12 Connexion et identité de session — `CRM-009`, révisé par `CRM-092`

L'écran de connexion est une surface autonome, sans barre latérale ni onglets : tant qu'aucune
session n'existe, ces repères ne contiennent que le refus anonyme et détournent de l'action utile.

**SANS SESSION, AUCUNE COQUILLE — RÉVISÉ le 2026-09-24 par `CRM-092` T9** (`docs/SPEC-session-sso.md`
§8.7, décision 601). Toute adresse de l'application ouverte sans session mène à cet écran, qui ramène
à l'adresse demandée une fois la connexion faite ; seules `/connexion` et l'URL de retour du SSO sont
publiques. La coquille — navigation, titres, états vides — n'est plus jamais rendue à un anonyme, et
ses rendus anonymes (« Se connecter » dans l'en-tête, absence de cloche et de champ de recherche,
§5.43 et recherche globale) sont retirés avec elle.

**RÉVISÉ le 2026-09-24 par `CRM-092` T5** (`docs/SPEC-session-sso.md` §9, décisions 578, 586, 587). Le
SSO de LeLabs est la seule source d'identité : le formulaire par adresse et mot de passe de `CRM-009`
et la seconde voie « ou » de `CRM-091` quittent l'écran, qui ne porte plus qu'**une** action.

- Fond `--color-bg`, carte `--color-surface` de largeur maximale correspondant à un formulaire
  court, `--radius-lg`, bordure `--color-border` et ombre de carte existante. Aucun nouveau jeton.
- Nom du produit, titre H1 « Se connecter », phrase courte disant que l'accès est réservé aux
  personnes inscrites par un administrateur de leur espace, avec un compte LeLabs vérifié.
- **Une seule action, PRIMAIRE, pleine largeur** : « Se connecter avec LeLabs », icône `KeyRound`.
  Plus de champ, plus de séparateur « ou » : il n'y a plus de second chemin dont la distinguer, et
  une action primaire unique dit sans ambiguïté le chemin attendu (§5.5). `KeyRound`, jamais `LogIn`
  : `LogIn` porte déjà le lien « Se connecter » de l'en-tête, et le §9 interdit qu'une icône serve
  deux gestes.
- Aucun lien « créer un compte », aucun « mot de passe oublié » : le CRM ne connaît aucun mot de
  passe. Ces gestes appartiennent à LeLabs.
- **Pendant la redirection, l'action est désactivée** et son libellé devient « Redirection vers
  LeLabs… » ; aucune double demande ne peut partir.
- **Sans configuration** (`VITE_SSO_*` ou `VITE_SUPABASE_*` absentes au build), **aucune action n'est
  rendue**, et l'emplacement d'erreur dit que la connexion n'est pas configurée sur ce déploiement :
  une commande qui mènerait nulle part serait la commande morte du §5.10.
- **Un REFUS et une ATTENTE sont deux surfaces distinctes**, placées au-dessus de l'action, que
  l'action cite par `aria-describedby`. L'action reste disponible dans les deux cas : se reconnecter
  est le seul geste utile, une fois la cause levée. Une seule surface à la fois.
  - **Refus** — une tentative a échoué (annulation, échec, réseau, session terminée, configuration
    absente) : surface `--color-danger-soft`, texte `--color-danger-on-soft`, icône `TriangleAlert`,
    `role="alert"`. Elle ne déplace pas le titre et reste lisible quand le texte gagne 40 %.
  - **Attente** — la personne n'a rien fait de faux, un geste d'autrui manque (adresse à vérifier
    chez LeLabs, compte à vérifier par un administrateur de LeLabs, inscription par un administrateur
    d'espace, et — depuis la décision 593, INC-249 — première connexion de l'administrateur d'un
    espace neuf qui l'attend) : surface `--color-accent-soft`, texte `--color-accent-on-soft` (4,72:1, §12.5), icône
    Lucide **`CircleDashed`**, `role="status"`, titre court « Accès en attente » en graisse moyenne,
    puis la phrase qui **nomme l'adresse** concernée — interpolée par une clé de traduction, jamais
    concaténée (§10), et repliée sur les mots longs plutôt que de déborder. Teinter une attente de
    danger ferait lire une faute là où il n'y en a pas. `CircleDashed` ne sert aucun autre objet :
    `Hourglass`, d'abord retenue, porte déjà l'entrée « Affaires figées » (§5.37), et le §9
    l'interdit. Une attente sans adresse n'est pas rendue : la réponse n'est alors pas conforme, et
    l'écran rend le refus d'échec.
- **Le retour de LeLabs rend la carte squelette de la restauration de session**, avec le libellé
  annoncé « Connexion LeLabs en cours » : même forme, aucun spinner (§5.8), aucun contenu trompeur
  pendant l'échange.
- **Une session qui prend fin sans geste de la personne** — session LeLabs close, droit retiré,
  panne prolongée — ramène à cet écran, qui dit pourquoi dans la surface qui convient, et retient
  l'adresse quittée pour y revenir après reconnexion.
- À partir de 768 px, la carte reste centrée dans les deux axes ; sous ce palier, elle occupe la
  largeur disponible avec 16 px de marge et reste alignée en haut.
- L'en-tête connecté place l'identité de session — nom et avatar du profil, l'adresse en infobulle
  sur l'identité entière et en repli — puis l'action discrète « Se déconnecter ». *Entre `lg` et `xl`, le nom passe en
  `sr-only` pour laisser sa place au titre de route (§12.2, INC-293).* Sous 768 px, l'adresse passe en `sr-only`
  avant le titre de route ; l'action reste une cible d'au moins 40 px avec un libellé accessible
  complet. Se déconnecter ferme la session du CRM, pas celle de LeLabs (`docs/SPEC-session-sso.md`
  §8.5).
- La restauration initiale de session emploie une carte squelette de même forme que l'écran de
  connexion. Aucun spinner plein écran (§5.8).

La couleur n'indique jamais seule un refus ni une attente : un mot, une icône et un rôle ARIA
distincts les portent. **Aucune couleur, aucun jeton nouveau** ; une seule icône Lucide nouvelle,
`CircleDashed`, qui ne sert aucun autre objet.

*Captures de référence : `docs/captures/CRM-092/`, observées le 2026-09-24 — carte aux quatre
paliers, page de connexion de LeLabs, retour, annulation, session terminée, et les quatre attentes,
adresses longues comprises (`connexion-attente-administrateur-*`, décision 593 : même surface, aucun
jeton ni icône nouveaux).*

### 5.13 Administration de l'arborescence — `CRM-075`

Première surface d'administration du produit. Ce que l'écran **fait** — gestes, requêtes, refus — est
spécifié dans `docs/SPEC-administration-arborescence.md` ; les règles ci-dessous ne disent que de
quoi il a l'air.

- **Une arborescence est une liste imbriquée, pas un tableau.** Le §5.9 régit un tableau de données
  — colonnes comparables, tri, balayage en diagonale. Ici les deux niveaux n'ont pas les mêmes
  colonnes (un channel porte un workflow, un track une couleur et une icône), et les aligner
  produirait des cellules vides porteuses d'aucune information. Le patron est donc `ul` / `li`
  imbriqués, avec les hauteurs de ligne et les séparateurs du §5.9 — `--size-target`, bordure basse
  `--color-border`, survol `--color-hover`, aucune zébrure.

- **Le dépliage est un `button` portant `aria-expanded`**, distinct de tout autre élément
  interactif de la ligne. Une ligne entièrement cliquable rendrait ambiguë la cible d'un clic qui
  porte déjà cinq commandes.

- **Le groupe d'actions d'une ligne est une barre de boutons discrets** (§5.5, taille compacte,
  hauteur `--size-target` conservée), **toujours visibles** — jamais au survol seul. Le §5.10
  autorise l'apparition au survol pour deux actions accompagnant une métadonnée ; ici les commandes
  sont l'objet même de l'écran, et les masquer obligerait à survoler chaque ligne pour savoir ce que
  l'on peut faire.

- **Les commandes de réordonnancement sont désactivées aux extrémités, jamais masquées** (§8) : leur
  `title` et leur nom accessible disent pourquoi. Une commande qui disparaît en tête de liste fait
  sauter le groupe d'actions d'une ligne à l'autre, et l'œil perd la colonne.

- **Les formulaires de création et de renommage, et la confirmation d'archivage, vivent dans le flux
  du document** — à la place de la ligne concernée, ou sous l'en-tête pour une création. **Aucune
  modale** : le §5 n'en déclare aucune, et `CRM-043` a déjà tranché ce cas (§5.10, « la confirmation
  n'est pas une modale »). Une surface qui recouvre l'écran demanderait un piège de focus, une
  gestion d'`Échap` et le voile `--color-veil` — trois mécanismes qu'aucune unité n'a spécifiés.

- **Ouvrir un formulaire déplace le focus dans son premier champ**, et le fermer le rend à la
  commande qui l'a ouvert. Sans le retour, activer « Annuler » au clavier laisse le focus sur un
  bouton qui vient de disparaître — le défaut que le §5.10 a déjà trouvé par la preuve clavier.
  **Une seule fois par ouverture, et jamais contre la personne** (`INC-392`) : lorsque le premier
  champ n'existe qu'une fois une liste arrivée (le formulaire d'envoi, §5.4 sexies : « Expédier
  depuis »), le focus n'y entre que s'il est encore là où l'ouverture l'a laissé (le corps du
  document, ou la commande qui a ouvert) ; une donnée qui arrive ne reprend jamais un focus que la
  personne a déjà déplacé — un clavier qui se fait voler le focus perd son geste (mesuré : l'Entrée
  sur « Écarter » ne confirmait rien, 5 passages sur 60).

- **Un objet archivé porte une mention textuelle « Archivé »**, jamais une seule teinte ni une seule
  opacité (§1). Sa ligne conserve la même hauteur : un archivé grisé et rétréci se lirait comme une
  panne d'affichage.

- **Le libellé d'un track conserve sa pilule** (§5.5 bis) — icône, couleur douce, texte à la
  déclinaison lisible (§12.5). L'écran d'administration montre l'objet tel que la barre latérale le
  montrera, sans quoi choisir une couleur reviendrait à choisir à l'aveugle.

- **Les quatre états du §5.8 sont traités, plus le refus en écriture** : une alerte
  `--color-danger-soft` / `--color-danger-on-soft` avec `role="alert"`, placée **dans le formulaire
  concerné** et non en tête d'écran, pour que le refus soit lu près du champ qui l'a causé.

- **La mise à la corbeille est une SIXIÈME commande, distincte de l'archivage** — `CRM-077`,
  `docs/SPEC-corbeille.md` §4 bis. Icône `Trash2`, même bouton discret compact que les cinq autres,
  et surtout **pas la même que `Archive`** : les deux états sont indépendants (§3.1 de la
  spécification), et une icône commune aurait dit le contraire.

  - **Elle reste offerte sur une ligne archivée**, là où renommer et réordonner disparaissent. Le
    motif est le même dans les deux sens : ces deux-là n'ont aucun effet observable sur un objet
    masqué, alors que le retrait en a un — l'objet quitte cet écran pour la corbeille.
  - **Sa confirmation est un bloc distinct de celle de l'archivage**, dans le flux du document comme
    elle, mais avec sa propre question et son propre corps. Les fondre en une confirmation
    paramétrée aurait laissé lire « archivé » et « retiré » comme un seul état.
  - **La confirmation porte l'énumération de ce qui devient inaccessible** — « 3 channels »,
    « 27 affaires » —, dans les quatre états du §5.15 : en cours de mesure, un compte, aucun objet,
    et **n'a pas pu être mesuré**. Un blanc se lirait comme un zéro, et « 0 channel » se lit deux
    fois pour comprendre qu'il n'y a rien.
  - **Aucun de ces quatre états n'éteint la commande de confirmation.** L'énumération informe, elle
    ne garde pas : la refuser sur un compte manquant donnerait à un nombre la valeur d'une
    autorisation, alors que le compte est celui de l'appelant et n'a jamais prétendu à
    l'exhaustivité.

- **La barre latérale suit les gestes de cet écran** — *INC-254, décision 608, écrit le 2026-09-28 avant
  le code*. Un track créé, modifié, réordonné, archivé, désarchivé ou retiré y paraît — ou la quitte —
  **sans rechargement**, et **sans squelette** : l'ancienne liste reste affichée le temps de la
  relecture, la règle du §5.29 tranche 2 c (« un rechargement n'efface pas la liste qu'il relit »). Ce
  que la barre montre vient toujours de la base (`docs/SPEC-webapp.md` §6.3 bis) ; une restauration
  depuis la corbeille (§5.16) la met à jour de la même façon.

### 5.14 État de la messagerie — `CRM-059`

Ce que l'écran **lit** — deux requêtes, sous les RLS déjà posées par `CRM-052` et `CRM-058` — est
spécifié en détail par `docs/SPEC-mail-subsystem.md` §20.11 ; les règles ci-dessous ne disent que
de quoi il a l'air.

- **Le tableau des comptes suit le §5.9**, pas le §5.13 : les colonnes sont les mêmes pour chaque
  ligne (boîte, dernière relève, dernier incident), contrairement à l'arborescence où un track et
  un channel ne portent pas les mêmes attributs.
- **« Jamais relevée » est un texte, pas une cellule vide** : le §5.9 réserve la cellule vide à une
  donnée qui n'existe pas pour cette ligne ; l'absence de relève est un fait à nommer.
- **Les six codes d'incident sont traduits par un dictionnaire fermé**, jamais affichés bruts —
  même principe que le classement des refus de `CRM-075` (§5.13, `docs/SPEC-mail-subsystem.md`
  §20.11.4) : un code d'API n'est pas un texte pour un humain.
- **Les deux compteurs de la file sortante sont un chiffre et un libellé**, sans pilule ni couleur
  d'alerte — même sobriété que les compteurs de colonne du board (§5.2 bis). Aucune règle du
  produit n'associe une urgence à un compte en échec ; l'écran n'en invente pas une.
- **Aucune action, aucune modale** : l'écran lit, il n'agit pas — voir §20.11.7.

### 5.15 Éditeur de workflows — `CRM-076`

Deuxième surface d'administration, et la première à rendre un **graphe**. Ce que l'écran fait —
lectures, gestes, refus — est spécifié par `docs/SPEC-workflow-engine.md` §7 bis ; les règles
ci-dessous ne disent que de quoi il a l'air. Tout ce que le §5.13 pose pour l'arborescence vaut ici
sans être répété : barre de boutons discrets toujours visibles, commandes désactivées jamais
masquées, formulaires et confirmations dans le flux du document, focus entrant dans le premier
champ, alerte de refus dans le bloc concerné.

- **Le graphe se rend en listes groupées, pas en diagramme.** Un canevas de nœuds et d'arêtes
  demanderait une mise en page automatique, un zoom, une navigation clavier à inventer et un
  équivalent textuel pour les lecteurs d'écran — quatre mécanismes qu'aucune unité n'a spécifiés.
  Le patron retenu est une `ol` d'étapes, chacune portant la `ul` de **ses sorties**. Il se lit à
  la voix, se parcourt au clavier sans code supplémentaire, et dit la même chose.

- **Le sens de lecture d'une arête est porté par un mot, pas par la seule flèche.** Chaque sortie
  s'écrit « Vers <étape> » et non « <étape> » précédée d'une icône : l'icône `ArrowRight` est
  décorative (`aria-hidden`), et une ligne dont le sens ne tiendrait qu'à elle serait ambiguë hors
  contexte visuel.

- **Une étape sans sortie porte une phrase, jamais un vide.** Un groupe vide se lirait comme un
  défaut d'affichage ; le cul-de-sac est une information du graphe, et l'écran l'écrit.

- **Le libellé d'une étape apparaît deux fois — dans sa ligne, puis comme titre de son groupe
  d'arêtes — et c'est voulu.** Le bloc des transitions serait illisible s'il désignait ses groupes
  autrement que la liste juste au-dessus. La conséquence pratique est pour les preuves : une
  assertion sur un libellé d'étape se scope au bloc qu'elle vise.

- **Le motif exigé est une mention textuelle** — « Motif exigé », pilule `--color-accent-soft` /
  `--color-accent-on-soft` avec son icône —, jamais une teinte seule (§1). C'est une obligation
  faite à l'utilisateur d'une affaire, pas une nuance décorative.

- **Un libellé de bouton absent est nommé, pas laissé vide** : la ligne écrit « Libellé de l'étape
  d'arrivée » en texte secondaire. Le §2.5 du moteur pose qu'une valeur absente veut dire « prendre
  celle de l'objet parent » ; l'écran le dit au lieu de laisser croire à un oubli.

- **Le bloc des arêtes est SOUS celui des étapes, dans la même colonne**, jamais à côté. Les deux
  décrivent le même workflow et se lisent dans cet ordre : on ne relie pas des étapes qu'on n'a pas
  encore choisies. Aux paliers étroits du §7, les lignes se replient et le groupe d'actions passe à
  la ligne suivante — la hauteur `--size-target` des cibles est conservée.

**Les champs du formulaire — troisième tranche, `docs/SPEC-workflow-engine.md` §7 bis.10.** Un
troisième bloc suit les arêtes dans la même colonne, par la même règle d'ordre : on ne dessine pas
le formulaire d'un workflow avant d'en avoir posé les étapes et les chemins.

- **La clé d'un champ se rend en `code`**, sur `--color-hover`, à côté de son libellé. C'est un
  identifiant technique que les exports citent, et l'écrire dans la même graisse que le libellé
  laisserait croire à un second nom lisible.

- **Un champ archivé est NOMMÉ, jamais seulement grisé.** Il porte la pilule « Archivé »
  `--color-accent-soft` / `--color-accent-on-soft` avec son icône `Archive`, et il **reste dans la
  liste** à sa position. L'archivage est le seul retrait que le produit connaisse — aucune
  suppression n'existe (§2.7 du composeur) —, donc le masquer rendrait la restauration
  introuvable. La règle du §1 s'applique : la couleur seule ne dit rien, le mot le dit.

- **Archiver et restaurer sont deux commandes distinctes, jamais une bascule.** `Archive` et
  `ArchiveRestore` occupent la même place dans la barre d'actions, et une seule des deux est rendue
  selon l'état. Leur `aria-label` nomme le geste ET le champ ; à la vue, c'est la pilule « Archivé »
  de la ligne qui lève l'ambiguïté entre deux icônes proches.

- **Un champ à choix édite ses choix dans un `fieldset`, jamais dans une zone de texte JSON.** Deux
  colonnes — clé, libellé —, une commande de retrait par ligne, une commande d'ajout sous la liste.
  Le motif n'est pas cosmétique : la base n'assure ni la forme `{key, label}` ni l'unicité des
  clés, et une saisie libre rendrait la faute probable là où personne ne la rattrape.

- **Une valeur qui ne se modifie plus se rend en PHRASE, jamais en champ désactivé.** La clé et le
  type d'un champ existant s'écrivent « Clé : … Elle ne se modifie pas : … » en texte secondaire.
  Un champ grisé pose la question « pourquoi ? » sans y répondre et invite à chercher le moyen de
  le réactiver ; la phrase donne le motif et la manœuvre de remplacement.

**La grille champ × étape — quatrième tranche, `docs/SPEC-workflow-engine.md` §7 bis.11.** Un
quatrième bloc suit les champs dans la même colonne, par la même règle d'ordre : on ne règle pas la
visibilité de champs qu'on n'a pas déclarés.

- **C'est le §5.9 qui s'applique, pas le §5.13.** `table`, `thead`, `th scope="col"` pour les
  étapes et `th scope="row"` pour les champs. Le motif du §5.9 vaut ici plus qu'ailleurs : l'état
  d'une case ne se lit qu'en sachant de quel couple on parle, et une grille de `div` priverait un
  lecteur d'écran de l'en-tête rappelé à chaque cellule.

- **Le libellé accessible d'une case nomme le champ ET l'étape**, jamais « visibilité » seul. Sept
  colonnes de listes anonymes seraient indéchiffrables à la voix, et l'en-tête de colonne ne suffit
  pas : il est annoncé à l'entrée dans la cellule, pas au moment où le contrôle prend le focus.

- **Une case porte une largeur minimale, et ce n'est pas cosmétique.** Sans elle, la liste se
  rétrécit à la largeur de l'en-tête de sa colonne et son état devient illisible — « Par dé… »,
  « Aff… » —, c'est-à-dire précisément l'information que la grille existe pour donner. Mesuré à la
  capture du 2026-08-15. Le tableau s'élargit donc, et **défile dans son propre conteneur** (§7) ;
  la première colonne reste collée à gauche pour que la ligne garde son nom.

- **Aucun bouton d'enregistrement, et c'est une conséquence du modèle.** Une case est une ligne
  entière de la base — la clé primaire est le couple —, donc chaque changement est déjà atomique et
  il n'existe aucune saisie partielle à annuler. Un bouton par case ajouterait quarante-deux
  commandes à un tableau qui en compte déjà quarante-deux.

- **Un état par défaut se NOMME « Par défaut », et sa parenté avec « Affiché » s'écrit sous le
  tableau**, pas dans l'option. Le §1 vaut ici : deux états qui produisent le même formulaire ne se
  distinguent pas par une nuance, ils se distinguent par une phrase.

**Les exigences de transition — cinquième tranche, `docs/SPEC-workflow-engine.md` §7 bis.12.** Un
cinquième bloc suit la grille dans la même colonne, par la même règle d'ordre : on n'ajoute pas
d'exigence propre à une arête avant d'avoir vu ce que les règles exigent déjà.

- **Ce bloc revient aux listes du §5.13, pas au `table` du §5.9**, et la différence de patron avec
  la grille juste au-dessus est délibérée. La grille croise deux dimensions et chaque case a la
  même forme ; ici chaque arête porte une liste de longueur libre, souvent vide, dont les entrées
  n'ont pas toutes les mêmes commandes. Un tableau aurait eu autant de colonnes que la plus longue
  liste, et des cellules vides partout ailleurs.

- **Une arête est titrée « départ vers arrivée », jamais par son seul libellé.** Cinq arêtes du
  workflow par défaut s'appellent toutes « Marquer perdu » : un titre qui ne les distinguerait pas
  rendrait le bloc illisible, et le retrait porterait sur une arête que l'administrateur n'aurait
  pas identifiée. La même composition sert dans le libellé accessible des deux commandes.

- **L'origine d'une exigence est écrite sur sa ligne, jamais rendue par une teinte.** « exigé par la
  règle de l'étape d'arrivée », « exigé par cette transition », ou les deux. Le §1 s'applique :
  cette mention n'est pas une nuance, c'est ce qui détermine où l'exigence se modifie.

- **Une exigence héritée d'une règle ne porte AUCUNE commande de retrait**, et le bloc écrit où elle
  se modifie plutôt que d'exposer un bouton désactivé. C'est l'écart assumé à la règle du §5.13 —
  commande désactivée jamais masquée : ici le geste n'existe pas à cet endroit, il existe ailleurs.
  Un bouton grisé aurait suggéré un droit manquant ; la phrase de renvoi nomme le bon écran.

- **Une liaison sans effet est NOMMÉE, comme le champ archivé du §5.15 ci-dessus.** Une exigence qui
  porte sur une question archivée n'est demandée nulle part ; le bloc l'écrit sous l'arête, au
  singulier ou au pluriel avec son compte, et ne la retire pas de la base.

- **Une arête sans exigence porte une phrase, jamais un vide** — même règle que le cul-de-sac du
  graphe plus haut : une liste vide se lirait comme un défaut d'affichage.

**La prévisualisation des effets — sixième tranche, `docs/SPEC-workflow-engine.md` §7 bis.13.** Elle
n'ajoute pas de bloc : elle s'insère dans les deux gestes qui peuvent bloquer une affaire.

- **Seul le geste qui CONTRAINT demande une confirmation.** Régler une case sur « Exigé » ouvre une
  confirmation ; « Par défaut », « Masqué » et « Affiché » restent immédiats. La règle générale est
  celle du §6 — confirmer les gestes aux conséquences —, et son application ici est une mesure de
  praticabilité : imposer une confirmation aux quarante-deux cases aurait rendu la grille
  inutilisable pour des réglages dont aucun ne contraint personne.

- **La confirmation d'une exigence n'est PAS teintée de danger.** Son bouton d'action est
  `primaire`, jamais `danger` : poser une exigence n'efface rien, et la teinte de danger est
  réservée à ce qui détruit (§1, §6). Elle se distingue en cela de `ConfirmationRetrait`, dont elle
  ne réutilise pas le patron.

- **La case en attente montre le choix EN COURS, pas l'état enregistré.** Sans cette surcharge, le
  rendu contrôlé ramènerait la case à son état d'avant et la grille démentirait la confirmation
  affichée juste en dessous.

- **La confirmation se place SOUS le tableau, dans le flux.** Une case fait huit rem de large : y
  loger deux boutons et deux phrases aurait disloqué la grille entière. C'est la même règle
  d'ancrage que les autres confirmations de l'écran — dans le flux du document, jamais en modale.

- **Un compte nul se NOMME.** « Aucune affaire en cours n'est concernée » est une phrase ; un bloc
  muet se lirait comme une mesure qui n'a pas abouti. Et « en cours de mesure » se distingue de
  « n'a pas pu être mesuré » : deux états, deux textes.

- **Une mesure indisponible n'éteint jamais la commande.** Le compte est une aide à la décision, la
  garde est ailleurs (backend). Désactiver le bouton aurait fait passer un défaut de mesure pour un
  refus de droit.

**Les versions du workflow — `CRM-078`, cinquième tranche, `docs/SPEC-workflow-engine.md`
§7 ter.14.** Un sixième bloc suit les exigences dans la même colonne, par la même règle d'ordre : on
ne photographie pas une composition qu'on n'a pas composée. Ce que le bloc lit, envoie et refuse est
spécifié là-bas ; les règles ci-dessous ne disent que de quoi il a l'air.

- **La liste des versions est un tableau du §5.9, pas la liste imbriquée du §5.13.** Les trois
  colonnes — numéro, publication, note — sont les mêmes pour chaque ligne, et il n'y a rien à
  imbriquer : une version n'a pas d'enfant. Le numéro et la date sont des **données techniques**
  (§2), en monospace à chiffres tabulaires, alignées à droite comme au §5.9.

- **Une version ne porte AUCUNE commande de ligne.** C'est l'écart assumé avec les cinq blocs
  précédents de cet écran, et il vient du modèle : une version est immuable, sans mise à jour ni
  suppression (`docs/SPEC-workflow-engine.md` §7 ter.4). Une barre d'actions grisée enseignerait un
  geste qui n'existe pas. Les quatre gestes portent sur le **bloc**, pas sur la ligne.

- **« Auteur inconnu » est un texte, pas une cellule vide** — la règle du §5.16, reprise sans
  changement : un `published_by` détaché par la suppression d'un profil est un fait à nommer.

- **L'empreinte n'est pas affichée en entier.** Soixante-quatre caractères hexadécimaux occuperaient
  une colonne entière pour une donnée que personne ne lit à l'œil. Elle se rend **tronquée à douze
  caractères en `code`**, la valeur entière portée par `title`, exactement comme une cellule en
  ellipse du §5.9.

- **La comparaison rend six collections, chacune titrée, et une collection vide est NOMMÉE.** « Rien
  n'a changé de ce côté » est une phrase ; une liste vide se lirait comme un défaut de chargement —
  même règle que le cul-de-sac du graphe ci-dessus. Lorsque `identical` est vrai, le bloc écrit une
  seule phrase et **ne déroule pas** les six collections vides : il n'y a rien à parcourir.

- **Un ajout, un retrait et une modification se distinguent par un mot, jamais par une seule
  teinte** (§1). Ils portent en plus leur icône Lucide — `Plus`, `Minus`, `Pencil` — et une pilule
  `--color-success-soft`, `--color-danger-soft`, `--color-hover` avec leur déclinaison lisible
  (§12.5). Le mot reste le porteur de l'information.

- **Un attribut modifié s'écrit « avant → après », en deux valeurs distinctes**, jamais en une
  phrase construite par concaténation (§10). Une valeur absente d'un côté se rend « aucune valeur »
  et non un blanc, qui se lirait comme une valeur vide.

- **Le plan de remappage place les blocages EN TÊTE**, et l'ordre vient de la base
  (§7 ter.12.7) : l'écran ne retrie pas. Les compteurs de `summary` sont écrits en toutes lettres
  au-dessus de la liste, et la **troncature est écrite** — « 3 affaires listées sur 13 » —, jamais
  laissée à deviner.

- **Chaque étape retirée porte sa liste déroulante de destination, avec une option vide en tête**
  qui se nomme « Aucune instruction ». Un `select` sans option vide forcerait un choix par défaut, ce
  que le §7 ter.14.5 refuse : aucune destination n'est devinée.

- **La confirmation de restauration est dans le flux du document, jamais en modale** — la règle du
  §5.13 —, et son bouton d'action est **destructif** : le geste réécrit la structure et déplace des
  affaires. Elle se distingue en cela de la confirmation d'exigence ci-dessus, qui n'efface rien.

- **Le résultat d'une restauration reste affiché** : ses compteurs et le nom de son point de retour
  sont la seule trace visible du geste, et les faire disparaître au rechargement du graphe
  effacerait ce qu'on vient de faire.

**La création d'un workflow — `CRM-031`, `docs/SPEC-workflow-engine.md` §3 bis.** Elle n'ajoute pas
de bloc dans la colonne de droite : elle s'ancre **au-dessus de la liste de gauche**, là où se
choisit l'objet qu'elle crée.

- **Le geste est rendu DEUX FOIS, et la seconde est celle qui compte.** Au-dessus de la liste
  peuplée, et dans l'**état vide** de l'écran. Un état vide qui écrit « Aucun workflow dans cet
  espace de travail » sans offrir d'issue est un cul-de-sac, et c'est précisément l'état d'un
  workspace neuf (§3.2 du moteur). La règle générale du §5.8 — un état vide dit ce qui manque — se
  complète ici : sur une surface d'administration, il porte aussi le geste qui le comble.

- **Le sélecteur de track n'est pas grisé sous la portée « Global », il est ABSENT.** La règle du
  §5.15 s'applique — une valeur qui ne se modifie plus se rend en phrase, jamais en champ désactivé
  — et sa forme extrême ici : une valeur qui n'a aucun sens sous la portée choisie ne se rend pas
  du tout. Un `select` grisé poserait la question « pourquoi ? » là où la portée juste au-dessus y
  répond déjà.

- **Aucune case « par défaut ».** Elle échouerait en `23505` sur tout workspace qui a déjà son
  workflow par défaut, c'est-à-dire le cas normal (§3 bis.1). Le §1 vaut : on n'offre pas une
  commande dont on sait qu'elle sera refusée.

- **La liste de gauche est relue après un succès, jamais complétée localement**, et le workflow créé
  devient le workflow **choisi**. L'ordre de la liste — défaut d'abord, puis le nom — vient de la
  base ; une insertion optimiste le contredirait le temps d'un rendu.

**La mention de divergence — `CRM-032`, `docs/SPEC-workflow-engine.md` §4 bis.** Elle n'ajoute pas de
bloc dans la colonne de droite : elle s'écrit **au-dessus du bloc des étapes**, en tête de ce qui
décrit le workflow choisi.

- **C'est une phrase, jamais une pilule.** L'origine d'un workflow et l'état de sa source ne tiennent
  pas dans un mot, et le §1 vaut : une information de cette portée ne se rend pas par une teinte.
  Elle emprunte la forme de l'alerte « aucune étape initiale » du même écran — icône décorative,
  texte, `--color-accent-soft` / `--color-accent-on-soft` — lorsque la source a changé, et les
  jetons neutres `--color-hover` / `--color-text-2` lorsqu'elle n'a pas changé. Deux états, deux
  teintes, et le mot porte l'information dans les deux cas.

- **Un workflow sans origine ne rend RIEN**, pas même un état vide nommé. C'est l'écart assumé au
  §5.8 : n'être la copie de personne est le cas normal — le seed livre deux workflows dont un seul
  est une copie —, et un état vide sur le cas normal serait du bruit à chaque ouverture de l'écran.
  Le §5.8 garde toute sa force là où le vide est un manque ; ici il n'en est pas un.

- **Aucune resynchronisation.** Pas de « remettre à jour depuis la source », pas même grisé : la
  copie est une divergence assumée, et ce geste-là n'existe nulle part dans le produit
  (`docs/SPEC-workflow-engine.md` §4.1, qui l'interdit explicitement). C'est la règle du §5.15 sur
  les exigences héritées, appliquée à un bloc entier — un bouton grisé enseignerait un geste qui
  n'existe pas.

  **RÈGLE RÉVISÉE le 2026-08-16, et le motif est écrit.** Cette puce interdisait aussi « comparer »,
  et elle avait raison de le faire : au moment où elle a été posée, aucune fonction ne savait
  comparer une copie à sa source vivante, exactement comme la mention elle-même était impossible
  tant que la webapp était un appelant anonyme (INC-021). **Le motif a disparu** :
  `compare_workflow_with_source` est livrée et prouvée depuis le §4 ter, et le §4 ter.7 nomme le
  geste d'interface comme le seul reste. L'interdiction portait sur un geste inexistant, pas sur un
  principe ; elle tombe avec l'inexistence. Ce qui demeure est la partie qui n'a jamais dépendu de
  la fonction : **aucune écriture**.

- **La commande « comparer » vit DANS la mention, et n'ouvre pas de bloc à elle**
  (`docs/SPEC-workflow-engine.md` §4 quater.2). La comparaison porte sur le workflow entier, comme
  la mention ; lui donner un bloc propre dans la colonne de droite la ferait concurrencer le bloc
  des versions, qui parle d'autre chose — de versions publiées, que ni la copie ni sa source n'ont
  forcément.

- **Elle est rendue même lorsque la source n'a pas changé**, et ce n'est pas une symétrie gratuite :
  le signal de divergence dit que la **source** a bougé, jamais que la copie s'en écarte. Une copie
  modifiée dont la source est intacte diverge pourtant, et n'offrir la comparaison que sur le signal
  cacherait précisément ce cas.

- **Elle n'est PAS réservée à l'administrateur**, à la différence de tous les autres gestes de cet
  éditeur : comparer est une lecture, et un `viewer` obtient le même document (§4 ter.8, ligne b).
  La masquer poserait dans l'interface une règle que la base ne pose pas — ce que `CLAUDE.md` §10
  refuse dans les deux sens, pas seulement dans celui du laxisme.

- **Le résultat s'efface dès qu'il devient faux** : au changement de workflow, et à tout geste de
  l'éditeur qui réécrit la structure. Un document de comparaison décrit un instant ; le laisser à
  l'écran après une modification en ferait une affirmation périmée que rien ne signale — même règle
  que le plan de remappage du §7 ter.14.5.

- **Le résultat repose sur sa propre surface `--color-bg`, à l'intérieur de la mention**, et cette
  règle vient de l'OBSERVATION des captures (`CLAUDE.md` §16), pas d'une intention. La mention porte
  `--color-hover` lorsque la source n'a pas changé ; or la pilule « Modifié » porte ce **même**
  jeton. Rendue à même la mention, elle perdait sa forme et se confondait avec le fond, là où
  « Ajouté » et « Retiré » gardaient la leur. Le mot restait lisible — le §1 était tenu —, mais les
  trois genres cessaient d'être distingués pareillement. C'est la limite d'une pilule neutre : elle
  n'existe que par contraste avec ce qui la porte.

- **CETTE SURFACE POSE AUSSI SA COULEUR DE TEXTE, ET C'EST `--color-text` — INC-130, MESURÉE ET
  CLOSE le 2026-08-25.** Poser un fond sans poser l'encre qui va dessus laisse le document **hériter
  de la mention**, dont la teinte dit l'état de la SOURCE et non le contenu de la comparaison. Le
  code le savait et l'écrivait `text-text-1` — un niveau que l'échelle des neutres du §1 ne porte
  pas : elle nomme `--color-text`, `--color-text-2` et `--color-text-3`, sans `-1`. La classe
  n'était donc **pas engendrée du tout** (§11), et le document rendait deux couleurs différentes
  selon un état qu'il ne décrit pas. **Les deux sont relevées sur la pile réelle avec le jeton de
  l'administratrice**, `getComputedStyle` sur le document lui-même :

  | Mention qui le porte | Encre réellement rendue | Jeton hérité | Contraste sur `--color-bg` |
  |---|---|---|---|
  | `data-divergente="oui"` | `#736e2c` | `--color-accent-on-soft` | 4,95:1 |
  | `data-divergente="non"` | `#4b5563` | `--color-text-2` | 7,11:1 |

  **Ce n'est PAS un défaut de contraste**, et le dire autrement serait plus grave que le défaut :
  les deux valeurs tiennent l'AA du §8. C'est un défaut de **sens** — le document de comparaison se
  teinte d'accent, c'est-à-dire de la couleur que ce document réserve à l'avertissement, alors qu'il
  ne fait que rapporter ce qui diffère.

  **`--color-text` et non `--color-text-2`**, et le choix se tranche par la mesure plutôt que par le
  goût : les deux valeurs héritées sont celles de la mention, si bien que retenir `--color-text-2`
  reviendrait à figer l'un des deux héritages et à laisser le document se confondre avec le cadre
  qui l'annonce. Ce document est le **contenu** de l'écran, pas une note de son cadre : il prend
  l'encre du corps du §2 (`#374151`, 9,70:1). La règle vaut pour **toute** surface qui pose son
  propre fond à l'intérieur d'un bloc teinté : poser le fond sans l'encre est un demi-geste, et
  l'héritage rend alors la teinte du cadre.

- **L'en-tête non comparé est ÉCRIT, pas tu.** Les cinq collections rendues n'incluent pas le nom,
  la portée ni le track — la copie ne les copie pas (§4 ter.3). Afficher un intitulé « Workflow »
  toujours vide enseignerait qu'on a regardé et que c'est identique ; l'écran écrit donc une ligne
  qui dit ce qui n'a pas été regardé. C'est le §12.5 sous une autre forme : on ne laisse pas croire
  à une mesure qu'on n'a pas faite.

- **La date affichée est celle de la COPIE, pas celle de la modification.** La date de dernière
  modification de la source ne voit pas les suppressions (`docs/SPEC-workflow-engine.md` §4.6) :
  l'afficher à côté de « la source a changé » ferait mentir l'écran. Le §12.5 vaut ici sous une
  autre forme — on n'affiche pas une donnée approchante parce qu'elle est disponible.

- **LA DESCRIPTION D'UNE ÉTAPE, SURCHARGE DE CELLE DU NŒUD** — *`CRM-133`, écrit le 2026-11-07 avant le code
  (décisions 869 et 870), `docs/SPEC-workflow-engine.md` §7 sexies.* Le formulaire de surcharge d'une étape porte, après
  le libellé, la probabilité et le seuil, un champ **« Description de l'étape »** : même `textarea` que le catalogue
  (§5.18). Vide, l'étape reprend la description du nœud, que la phrase d'aide **cite** : « Vide, l'étape reprend celle
  du nœud : « {description} ». », ou « Vide, l'étape n'a pas de description : le nœud n'en porte aucune. ». Comme les
  autres surcharges, le vider la retire.

### 5.16 Corbeille — `CRM-077`

Quatrième surface d'administration, et la première dont l'**état vide est le cas normal**. Ce que
l'écran lit, envoie et refuse est spécifié par `docs/SPEC-corbeille.md` §4 ; les règles ci-dessous ne
disent que de quoi il a l'air.

- **Un tableau du §5.9, et non la liste imbriquée du §5.13.** La distinction est celle que le §5.14 a
  déjà tranchée : ici les trois types d'entrée — track, channel, affaire — portent **exactement les
  mêmes colonnes**, parce qu'on n'y montre pas ce qu'un objet *est* mais ce qui lui *est arrivé* : son
  type, son nom, qui l'a retiré, quand, et ce qu'il retient. Une arborescence n'aurait rien à
  imbriquer — un objet en corbeille n'est plus sous son parent, c'est tout le propos du §3.3.

- **Le type est un mot, jamais une icône seule.** « Track », « Channel », « Affaire » en toutes
  lettres dans sa propre colonne. Une icône seule demanderait une légende, et le §9 réserve les icônes
  à l'accompagnement d'un libellé, jamais à son remplacement.

- **La date de retrait est une donnée technique** : à droite, en chiffres tabulaires (§5.9, §2), au
  même format court que la dernière relève du §5.14. Deux dates du même produit ne se lisent pas dans
  deux formats.

- **« Auteur inconnu » est un texte, pas une cellule vide.** Même règle que « Jamais relevée »
  (§5.14), et elle a ici un cas réel dans le seed : un objet retiré par la clé de service naît sans
  auteur, et un profil supprimé détache le sien. La cellule vide du §5.9 reste réservée à une donnée
  qui n'existe pas pour la ligne ; un auteur non enregistré est un fait à nommer.

- **La colonne d'énumération porte trois états distincts, et aucun ne se confond avec un autre** : un
  compte, « en cours de mesure », et « n'a pas pu être mesuré ». C'est la règle que le §5.15 vient de
  poser pour la prévisualisation d'exigence, et pour le même motif — un blanc se lirait comme un zéro.
  Une affaire, qui n'a pas d'enfant, laisse la cellule **vide** : là, c'est bien une donnée qui
  n'existe pas pour la ligne.

- **La commande « Restaurer » est un bouton secondaire discret, toujours visible** (§5.13), jamais au
  survol seul, et **jamais désactivée d'avance**. Un enfant sous parent en corbeille porte la même
  commande que les autres : la garde est backend, et une commande éteinte par l'interface ferait
  passer une règle de la base pour une décision d'écran (`CLAUDE.md` §10).

- **Aucune confirmation avant de restaurer.** Le §6 exige une confirmation pour les actions
  **destructives** ; restaurer ne l'est pas, et c'est même le geste qui répare. En demander une
  banaliserait celle qui protège vraiment.

- **Le refus s'affiche dans la ligne concernée**, alerte `--color-danger-soft` /
  `--color-danger-on-soft` portant `role="alert"` — jamais en tête d'écran. Même ancrage que le §5.13 :
  un refus se lit près de ce qui l'a causé. Le succès, lui, est un `role="status"` en tête de la
  section, l'entrée ayant disparu du tableau.

- **L'état vide n'offre AUCUNE action.** C'est l'écart avec le §5.8, qui prévoit « message et
  action » : ici il n'y a rien à faire d'une corbeille vide, et un bouton y serait un chemin vers
  nulle part. Le message dit que l'état est sain, pas qu'il manque quelque chose.

**La rétention et la corbeille personnelle — `CRM-077`, dixième tranche, `docs/SPEC-corbeille.md` §8.5** (écrit le
2026-10-26 avant le code, après relecture intégrale de ce document ; décisions 734 et 735).

- **UNE PHRASE EN TÊTE DIT LA RÈGLE**, en 13 px `--color-text-2`, au-dessus du tableau ET de l'état vide : « Un objet
  reste {n} jours dans la corbeille, puis il est effacé définitivement, avec ce qu'il contient. » Le nombre est **lu en
  base** (`trash_retention_days()`), jamais écrit dans l'écran (§10, `CLAUDE.md` §3). Sa lecture en échec retire la
  phrase sans rien inventer.
- **Pour qui n'administre pas l'espace, une seconde phrase** dit ce qu'il voit : « Vous voyez ce que vous avez mis à la
  corbeille. » C'est la capacité d'administrer, rendue par la base, qui la décide (§5.59), jamais un rôle lu.
- **UNE COLONNE « Effacement », APRÈS « Retiré le »** : la date à laquelle l'objet sera effacé, donnée technique alignée
  à droite, en date courte (« 25/11/2026 »). Sans rétention lue, la cellule écrit « Inconnue », jamais une date devinée
  (§5.9 : une donnée qui existe mais n'a pas pu être lue est un fait à nommer, comme « Auteur inconnu »).
- **Toujours aucun effacement manuel, aucun « vider »** (§4.7 de la spécification) : seule la purge nocturne efface.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

**Les dépenses qui bloquent l'effacement d'un track — `CRM-077`, onzième tranche, `docs/SPEC-corbeille.md` §9.3** (écrit
le 2026-10-26 avant le code, après relecture intégrale de ce document ; décisions 741 à 743).

- **LA CELLULE « Effacement » D'UN TRACK BLOQUÉ PORTE, SOUS SA DATE, LA PILULE `accent` « Bloqué »** (`Badge` du §5.6,
  son point de tête) : un travail à faire, pas une panne — la règle du §5.56 pour « Aucun administrateur ». Son nom
  accessible dit pourquoi, par clé : « Effacement bloqué : 2 dépenses d'autres affaires sont imputées à ses budgets ». Le
  compte est lu à part de la liste ; pendant sa lecture et sur son échec, la pilule est absente, jamais devinée.
- **UNE SECONDE COMMANDE SUR LA LIGNE, APRÈS « Restaurer » : « Réaffecter les dépenses »**, bouton secondaire discret,
  icône Lucide **`Wallet`** — qui ne sert aucun autre objet (§9) : elle dit la dépense, et `ArrowRightLeft` porte déjà
  les étapes (§5.11). Le geste qui répare l'objet précède celui qui débloque son effacement. Elle suit la capacité
  d'administrer l'espace (§5.59), comme « Restaurer » sur la structure, et cite le même motif.
- **ELLE OUVRE UN PANNEAU SUR UNE LIGNE À LUI, EN `colSpan`, SOUS LA LIGNE DU TRACK** — la règle du §5.27 pour un bloc
  posé dans une ligne de tableau : dans le flux, adjacent, épinglé au bord visible du conteneur et borné à la fenêtre. La
  commande reste montée et devient désactivée tant qu'il est ouvert ; **un seul panneau à la fois** (§5.28) ; `Échap` le
  referme et rend le focus à la commande.
- **LE PANNEAU DIT POURQUOI, PUIS LISTE LES DÉPENSES** : une phrase en 13 px `--color-text-2`, puis la liste plate du
  §5.18, une ligne par dépense — le titre de l'affaire, le libellé de la ligne, l'estimé en donnée technique avec sa
  devise dans son propre élément (§5.11), le budget actuel. Puis, sur la même ligne qui se replie sous `md` :
  - **« Budget cible »**, un `select` du §5.22 à libellé visible, option vide en tête, options groupées par track en
    `optgroup` (§5.29), chaque option nommant aussi son track (§5.48 bis). Il n'offre que les budgets **ouverts**, de la
    **même devise**, hors du track à effacer et de tout track en corbeille : ce n'est pas un droit calculé, c'est le refus
    d'une cible vouée au refus (§5.21) — la base refuse de toute façon ;
  - **« Occurrence »**, le même `select`, rendu seulement quand le budget choisi est récurrent (§5.15 : une valeur sans
    objet ne se rend pas) ;
  - **« Réaffecter »**, primaire compact, désactivé tant qu'aucun budget n'est choisi, ou qu'une occurrence manque —
    l'état de la saisie, jamais un droit (§5.50) —, « Réaffectation… » pendant l'envoi.
- **UNE DÉPENSE DONT LE BUDGET OU L'OCCURRENCE EST CLÔTURÉ** ne porte pas ce formulaire : la phrase « Ce budget est
  clôturé : rouvrez-le pour réaffecter cette dépense. » et le bouton secondaire compact **« Rouvrir le budget »** (ou
  « Rouvrir l'occurrence »), icône `LockOpen` — celle de la réouverture au §5.47, le même geste. Sans confirmation : il
  se défait d'un clic (§5.47).
- **CHAQUE GESTE EST ANNONCÉ ET RELIT LE PANNEAU** : le succès en `role="status"` dans le panneau — « Dépense
  réaffectée au budget « … ». » —, le refus traduit en `role="alert"` sur la ligne de la dépense, la saisie conservée
  (§5.7 ter). **Quand plus rien ne bloque**, le panneau se referme, la phrase « Plus aucune dépense ne bloque
  l'effacement de « … » : il sera effacé à sa date. » paraît dans la mention de succès de l'écran, et le focus revient à
  « Restaurer » de la ligne, la commande de réaffectation ayant disparu (§5.13).
- **LE TEXTE MASQUÉ DE LA PILULE EST ANCRÉ À SA CELLULE (`relative`) — défaut trouvé par la preuve de palier à 390 px.**
  Un `sr-only` est positionné en absolu : sans ancêtre positionné dans le conteneur qui défile, il s'en échappait et
  faisait défiler la PAGE de 245 px, alors que le tableau, lui, défilait bien dans son conteneur (§7, §12.6). La règle
  vaut pour tout texte masqué posé dans une cellule d'un tableau défilant.
- **« Fermer »**, bouton secondaire compact en pied du panneau, double `Échap` à la souris.
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `Wallet`.**

### 5.17 Guide de démarrage — `CRM-079`

Première surface d'**accueil** du produit, et la seule dont le contenu est une liste de renvois vers
d'autres écrans. Ce que le guide lit, mesure et refuse de deviner est spécifié par
`docs/SPEC-onboarding.md` ; les règles ci-dessous ne disent que de quoi il a l'air.

- **Une `ol`, pas une liste de cartes.** Les étapes sont ordonnées — on ouvre un channel dans un
  track, une affaire dans un channel —, et le patron des listes du §5.13 porte déjà cet ordre avec
  ses hauteurs de ligne et ses séparateurs. Des cartes en grille, elles, ne se lisent dans aucun
  ordre.

- **L'état d'une étape est un MOT, jamais une icône ni une teinte seule** (§1). « Fait » accompagne
  `CircleCheck` en `--color-success` ; une étape à faire porte `Circle` en `--color-text-3` et le
  libellé de son action. Les deux icônes sont `aria-hidden` : elles doublent le texte, elles ne le
  remplacent pas (§9).

- **Une étape accomplie GARDE son lien**, elle ne devient pas une ligne morte. On ajoute un second
  track après le premier, et éteindre le chemin dès la première réussite ferait du guide un écran
  qui se referme derrière soi.

- **La progression s'écrit en toutes lettres** — « 3 étape(s) sur 6 » depuis `CRM-094` —, et la barre qui l'accompagne
  est `aria-hidden`. Une barre seule ne se lit ni à la voix, ni en cas de daltonisme, ni sur une
  capture d'écran étroite. C'est la même règle qu'au §5.15 pour les compteurs de `summary` : le
  chiffre est écrit, jamais laissé à deviner.

- ~~**Aucune surimpression, aucun voile, aucune bulle d'aide flottante.**~~ **RÉVISÉ par `CRM-094`**
  (décision 606, arbitrage du responsable) : le guide dans la page reste dans le flux du document, et
  il gagne pour les administrateurs une **pastille flottante** qui s'ouvre en panneau (§5.49). La
  pastille n'est **toujours pas une modale** : ni voile, ni piège de focus — la raison d'origine de la
  règle, qui visait la visite guidée par surimpression, tient toujours.

- **« Masquer le guide » est un bouton secondaire, jamais une croix seule.** Une croix sans libellé
  n'annonce ni ce qu'elle ferme ni pour combien de temps ; le libellé le dit, et la phrase sous le
  bouton dit où le retrouver.

- **Une étape non mesurable est NOMMÉE**, comme le compte manquant du §5.15 et de §5.16 : « cette
  étape n'a pas pu être vérifiée » est une phrase, un blanc se lirait comme « à faire ». Elle
  conserve son lien : une mesure indisponible n'est pas un refus de droit.

- **Le guide ne s'affiche jamais à la place d'un chargement.** Tant qu'une mesure est en vol,
  l'écran rend un squelette **par étape**, à la forme de la ligne attendue (§5.8) — jamais l'état
  vide du board, qui écrirait « aucun board » à qui en a.

- **L'ACCUEIL NE PRÉTEND PAS UNE ABSENCE QU'IL N'A PAS MESURÉE** — *`CRM-129`, écrit le 2026-11-06 avant le code, après
  relecture intégrale de ce document (INC-346, décisions 858 et 859).* Le guide fini ou masqué, `/` rend l'état vide « Aucun
  board à afficher » **seulement** si la personne ne lit aucun channel vivant. Sinon, et quand la mesure a échoué, un **état
  neutre** : le `BlocEtat` du §5.8, ton neutre, mais l'icône **`LayoutGrid`** — celle de l'entrée « Board » de la barre
  latérale, le même objet (§9) — et non `FolderOpen`, qui dit l'absence ; titre « Choisissez un channel », phrase qui dit où
  le trouver, sans action ajoutée (le chemin est la barre latérale, toujours visible ou à un geste sous `lg`). Il porte
  `data-testid="accueil-choisir"`, distinct de `etat-vide`. Le lien « Rouvrir le guide » l'accompagne comme il accompagne
  l'état vide. **Aucune couleur, aucun jeton nouveau ; aucune icône nouvelle.**

### 5.18 Administration du catalogue de nœuds — `CRM-030`

Cinquième surface d'administration, et la première dont l'objet est une **liste plate**. Ce que
l'écran lit, envoie et refuse est spécifié par `docs/SPEC-workflow-engine.md` §2 bis ; les règles
ci-dessous ne disent que de quoi il a l'air. Tout ce que le §5.13 pose vaut ici sans être répété :
barre de boutons discrets toujours visibles, formulaires et confirmations dans le flux du document
— **aucune modale** —, focus entrant dans le premier champ et rendu à la commande qui l'a ouvert,
alerte de refus dans le bloc concerné.

- **Une `ul` de lignes, ni tableau ni arborescence.** Le §5.9 régit des colonnes comparables et le
  §5.13 une imbrication ; ici il n'y a qu'un niveau, et les attributs d'un nœud — type, couleur,
  probabilité, seuil — ne se comparent pas colonne par colonne, ils **qualifient** le nœud. Les
  hauteurs de ligne et les séparateurs du §5.9 sont conservés : `--size-target`, bordure basse
  `--color-border`, survol `--color-hover`, aucune zébrure.

- **Le libellé d'un nœud porte sa pilule de couleur** (§5.6, §12.5), avec la même correspondance de
  jetons que la pilule de track du §5.5 bis — c'est la même donnée, `brand`, `success`, `accent`,
  `danger`, `neutral`, et une seconde correspondance divergerait au premier changement. L'écran
  montre le nœud tel que le board le montrera : choisir une couleur à l'aveugle n'aurait aucun sens.

- **La clé se rend en `code`** sur `--color-hover`, à côté du libellé — exactement la règle du §5.15
  pour la clé d'un champ de formulaire, et pour le même motif : c'est un identifiant technique que
  l'analytique cite, et l'écrire dans la graisse du libellé laisserait croire à un second nom.

- **Le type est un MOT, jamais une teinte** (§1). « Ouvert », « Gagné », « Perdu » en toutes
  lettres. `won` et `lost` déterminent l'analytique de conversion (§2.9 du moteur) : les laisser
  reposer sur la couleur de la pilule, qu'un administrateur choisit librement, rendrait deux nœuds
  indiscernables dès qu'ils partagent une couleur.

- **Un nœud archivé porte la pilule « Archivé »** `--color-accent-soft` / `--color-accent-on-soft`
  avec son icône `Archive`, et **reste dans la liste à sa position** — la règle du §5.15 pour un
  champ archivé, reprise sans changement : l'archivage est le seul retrait que le produit connaisse,
  et masquer le nœud rendrait sa restauration introuvable.

- **Archiver et désarchiver sont deux commandes distinctes, jamais une bascule** (§5.15) :
  `Archive` et `ArchiveRestore` occupent la même place, une seule des deux est rendue selon l'état,
  et leur `aria-label` nomme le geste ET le nœud.

- **La confirmation d'archivage est dans le flux, et son bouton est destructif** (§5.13). Elle
  nomme le nœud. **Le désarchivage n'en demande aucune** : la règle du §5.16 pour « Restaurer » —
  le §6 réserve la confirmation à ce qui détruit, et en demander une pour le geste qui répare
  banaliserait celle qui protège.

- **Le refus d'un nœud occupé est une alerte, jamais une commande éteinte.** La commande
  « Archiver » n'est **jamais désactivée d'avance** (§5.16) : l'écran ne mesure pas l'occupation, la
  base la mesure, et un bouton grisé ferait passer une règle de la base pour une décision d'écran
  (`CLAUDE.md` §10). L'alerte `--color-danger-soft` / `--color-danger-on-soft` avec `role="alert"`
  s'affiche **dans la ligne concernée**, écrit le nombre d'affaires en toutes lettres et nomme la
  manœuvre — les déplacer d'abord.

- **La clé d'un nœud existant se rend en PHRASE, jamais en champ désactivé** (§5.15) : « Clé : …
  Elle ne se modifie pas : archivez ce nœud et créez-en un autre. » Un champ grisé pose la question
  « pourquoi ? » sans y répondre.

- **Un attribut facultatif non renseigné se rend vide dans la ligne** (§5.9), et son champ de
  formulaire reste vide — jamais `0`. La distinction entre « ne se prononce pas » et « vaut zéro »
  est une règle du produit (§2.5 du moteur), et un zéro affiché la détruirait à l'œil comme en base.

- **Les deux valeurs numériques sont des données techniques** (§2) : monospace, chiffres tabulaires,
  suffixées par leur unité — « 10 % », « 14 j » — dans leur propre élément, jamais accolées au
  nombre par un nœud de texte nu (§5.11, le défaut « Discussion1 »).

- **Monter et descendre sont deux commandes discrètes en tête du groupe d'actions**, `ArrowUp` et
  `ArrowDown` de Lucide, avant « Modifier » — la disposition exacte du §5.13, et l'ordre compte : les
  commandes d'ordre sont les mêmes sur les deux surfaces, et l'œil qui a appris l'une lit l'autre.
  Elles sont **désactivées aux extrémités, jamais masquées**, et leur `title` dit laquelle des deux
  causes s'applique — « déjà en tête de liste » n'est pas « les positions ne se distinguent plus »
  (§8, `docs/SPEC-workflow-engine.md` §2 ter.2).

  - **Elles disparaissent sur une ligne archivée**, comme « Modifier » et pour le même motif : le
    geste n'a aucun effet observable sur un nœud que les sélecteurs d'étape ignorent déjà. La ligne
    archivée reste en revanche **comptée comme voisine** par le calcul, puisqu'elle occupe une place
    à l'œil (`docs/SPEC-workflow-engine.md` §2 ter.3).

- **LA DESCRIPTION D'UN NŒUD** — *`CRM-133`, écrit le 2026-11-07 avant le code (décisions 869 et 870),
  `docs/SPEC-workflow-engine.md` §7 sexies.* Le formulaire de création et celui de modification portent un champ
  **« Description »**, facultatif, en dernier : un `textarea` de trois lignes, redimensionnable verticalement, avec la
  phrase d'aide « Elle s'affiche au survol de l'étape, sur le board et sur la fiche ; une étape peut la remplacer. ».
  Vidé, il retire la description. Sur la ligne du nœud, la description **ne s'affiche pas** : la liste qualifie un nœud
  par ses attributs courts, et une prose y romprait la hauteur des lignes (§5.9). Elle se lit dans le formulaire.

### 5.19 Carnet de contacts — `CRM-060`

Première surface **de travail** transverse du produit — ni un board, ni une administration. Ce que
l'écran lit, et ce qu'il ne fait pas, est spécifié par `docs/SPEC-contacts.md` §10 ; les règles
ci-dessous ne disent que de quoi il a l'air.

- **Un tableau du §5.9, et non la liste imbriquée du §5.13.** Les cinq colonnes — nom,
  organisation, fonction, email, téléphone — sont les **mêmes** pour chaque ligne, et il n'y a rien
  à imbriquer : un contact n'a pas d'enfant. C'est exactement la distinction que le §5.16 a déjà
  tranchée pour la corbeille. Les hauteurs de ligne, les séparateurs, l'ellipse et l'en-tête
  collant du §5.9 sont conservés sans changement.

- **Une donnée absente laisse la cellule VIDE** (§5.9) : ni tiret, ni « — », ni « non renseigné ».
  La règle est ici **visible à la capture** et non seulement écrite, le seed exerçant les trois cas
  — un contact sans organisation ni fonction, un contact sans email, un contact sans téléphone.
  L'écart avec « Jamais relevée » du §5.14 et « Auteur inconnu » du §5.16 tient au même critère que
  ces deux entrées posent : là, l'absence est un **fait** de la ligne ; ici, c'est une donnée qui
  n'existe simplement pas pour ce contact.

- **L'email et le téléphone sont des données techniques** (§2) : monospace, chiffres tabulaires,
  alignés à droite comme au §5.9 — ils se comparent colonne par colonne, ce qui est la seule raison
  d'avoir des chiffres tabulaires.

- **Le nom de l'organisation est un LIEN vers sa fiche** (§5.20), et **aucun autre lien n'existe**.
  Aucun `mailto:` ni `tel:` — écrire à un contact depuis le carnet est un geste que personne n'a
  spécifié, et un lien qui ouvre le client du système sortirait du produit sans le dire. Une
  cellule **sans** organisation reste **vide et sans lien** : un lien n'apparaît que là où il a une
  destination.

  > **RÉVISION DU 2026-08-18** (`docs/SPEC-contacts.md` §11.6). Cette entrée posait auparavant
  > « aucun lien, ni vers une fiche, ni vers un client de messagerie », le nom d'organisation
  > restant un texte parce que sa fiche n'existait pas et qu'un lien sans destination serait mort
  > (§5.10). **La fiche est livrée** par la sous-tranche 4b : la condition est tombée, et la règle
  > change par **livraison**. Le reste de l'entrée est inchangé.

- **L'état vide n'offre AUCUNE action**, et c'est l'écart au §5.8 que le §5.16 a déjà pris pour la
  corbeille : cette surface ne livre aucun geste de création, et un bouton y serait un chemin vers
  nulle part. Les trois autres états du §5.8 sont traités — squelettes à la forme du tableau,
  erreur avec reprise qui relit réellement, et l'absence d'espace de travail.

- **Aucune pagination, aucun tri commandé, aucun filtre**, contrairement au tableau du §5.9. Ce
  n'est pas un oubli : l'ordre vient du serveur, et poser une pagination sur une lecture dont
  personne n'a mesuré le volume serait de l'optimisation sans mesure (`CLAUDE.md` §21). L'écart est
  nommé dans `docs/SPEC-contacts.md` §10.7, avec la condition de sa reprise.

- **Le conteneur du tableau porte `.indique-debordement-x`** (§12.6), comme la vue liste : à
  390 px les cinq colonnes ne tiennent pas, et le tableau défile **dans son conteneur** pendant que
  la page ne défile jamais horizontalement (§7). Aucun `scroll-snap`, faute de colonne sur laquelle
  s'ancrer — la règle du §5.9.

### 5.20 Fiche d'organisation — `CRM-060`

Surface de **détail** atteinte depuis le carnet (§5.19), jamais depuis la barre latérale. *Depuis `CRM-114`
(§5.64), elle s'atteint aussi depuis l'onglet « Organisations » du carnet, et porte « Modifier ».* Ce que l'écran lit est spécifié par `docs/SPEC-contacts.md`
§11 ; les règles ci-dessous ne disent que de quoi il a l'air.

- **Deux zones, et deux structures différentes.** Ce qui caractérise l'organisation — domaine, site
  web — est une **liste de définitions** (`<dl>`), des couples libellé/valeur qui ne se comparent
  pas entre eux. Ses contacts sont des lignes homogènes et reprennent le **tableau du §5.9**, à
  **quatre** colonnes : nom, fonction, email, téléphone. La colonne « organisation » du carnet
  disparaît — elle répéterait le titre de la page à chaque ligne.

  La liste de définitions passe à **deux colonnes à partir de `md`** (768 px), et reste empilée
  en dessous. **`md` et non `sm`, et ce n'est pas un choix esthétique** : le §7 ne définit que
  trois paliers, et `tokens.css` réinitialise explicitement les autres
  (`--breakpoint-*: initial`). Un `sm:` est donc un **variant inconnu**, dont Tailwind supprime
  la classe entière sans rien signaler — le défaut exact que le §11 décrit, et qui a été
  **mesuré** ici : `sm:grid-cols-2` était absente du CSS produit, et la fiche restait empilée à
  1440 px. Toute règle responsive de ce document s'écrit avec `md`, `lg` ou `xl`, jamais `sm`.

- **Le nom de l'organisation est le titre de la route** : une **donnée**, portée par `titreRoute`
  de la coquille et non par une clé de traduction (§10), avec une clé de repli pendant le
  chargement — le patron du détail de card (§5.3).

- **`domain` et `website` sont des données techniques** (§2) : monospace. Une valeur absente laisse
  la valeur **vide** — ni tiret, ni « non renseigné » —, la règle du §5.9 que le §5.19 tient déjà.

- **`website` est un lien, `domain` ne l'est pas.** Un site web a une destination réelle, et la
  contrainte de base garantit sa forme `http`/`https` : il s'ouvre dans un **nouvel onglet**, avec
  `rel="noreferrer noopener"`, et sa sortie du produit est **annoncée** — un lien externe se
  signale (§8). Un domaine n'est pas une URL mais un pivot de rapprochement d'emails : en faire un
  lien inventerait un schéma que la donnée ne porte pas.

- **Cinq états, tous traités** (§5.8). Squelettes pendant la lecture ; erreur avec reprise qui
  relit réellement ; **organisation introuvable**, qui porte un retour vers le carnet et qui est le
  **même** écran pour un identifiant inconnu, pour un appelant sans droit et pour une adresse mal
  formée (`docs/SPEC-permissions-rls.md` §7) ; **zone des contacts vide** — sans action, comme le
  §5.19 et le §5.16, cette surface ne livrant aucun geste de création.

- **Le nom d'un contact EST un lien vers sa fiche** — RÉVISÉ le 2026-08-19 par la livraison de la
  fiche de contact (§5.24). La règle posée ici était : « il n'existe pas de fiche de contact, et un
  lien y serait mort » — la règle exacte que le §5.19 venait d'abandonner pour l'organisation,
  tenue ici pour la raison qui la fondait là. Cette condition tombe par LIVRAISON, jamais par
  contournement.

- **Le conteneur du tableau porte `.indique-debordement-x`** (§12.6), comme le §5.19 : à 390 px les
  quatre colonnes ne tiennent pas, et le tableau défile **dans son conteneur** pendant que la page
  ne défile jamais horizontalement (§7).

### 5.21 Contacts d'une affaire — `CRM-060`

Bloc de la **colonne gauche** du détail de card (§5.3), et **première écriture** que le carnet de
contacts exerce. Ce que le bloc lit, envoie et refuse est spécifié par `docs/SPEC-contacts.md` §12 ;
les règles ci-dessous ne disent que de quoi il a l'air. Tout ce que le §5.13 pose vaut ici sans être
répété : formulaire et confirmation **dans le flux du document — aucune modale**, focus entrant dans
le premier champ et rendu à la commande qui l'a ouvert, alerte de refus **dans le bloc concerné**.

- **Il vit ENTRE le formulaire et le bloc de corbeille**, et l'ordre de la colonne gauche devient :
  en-tête, formulaire, contacts, corbeille. Les deux bornes sont déjà écrites au §5.3 — la colonne
  droite « raconte » et n'accueille aucun geste, et le retrait reste en bas « parce qu'un retrait
  n'est pas ce qu'on vient faire sur une fiche ». Les contacts d'une affaire appartiennent à son
  dossier, donc ils se lisent avec lui.

- **Une `ul` de lignes, ni le tableau du §5.9 ni l'arborescence du §5.13.** C'est le patron de la
  liste plate du §5.18, et pour ses deux motifs exactement : la colonne fait `72ch` au plus, et
  chaque ligne porte **sa propre commande**. Les hauteurs de ligne et les séparateurs du §5.9 sont
  conservés — `--size-target`, bordure basse `--color-border`, survol `--color-hover`, aucune
  zébrure.

- **Le rôle dans l'affaire est un MOT, jamais une teinte** (§1), et il n'est **pas traduit** : c'est
  une valeur métier libre que la base n'énumère pas (`docs/SPEC-contacts.md` §2.3), au même titre
  qu'un libellé de track (§10). Il se rend en pilule neutre `--color-hover` / `--color-text-2`,
  `rounded-full` (§5.6). Un rattachement **sans rôle** ne rend **rien** à cette place : ni tiret, ni
  « non renseigné » — la règle du §5.9 que les §5.19 et §5.20 tiennent déjà.

- **Le nom de l'organisation est un lien vers sa fiche** (§5.20), comme au §5.19 : la destination
  existe. **Le nom du contact n'en est pas un** — il n'existe pas de fiche de contact, et un lien y
  serait mort (§5.10, §5.20).

- **Le sélecteur n'offre que les contacts NON ENCORE rattachés.** Ce n'est pas une garde de droit,
  c'est le refus d'une commande vouée à l'échec : rattacher deux fois le même contact rend `409`
  (mesuré), et c'est la règle que le §5.15 a posée pour la case « par défaut » d'un workflow. Le
  refus reste néanmoins traduit : deux utilisateurs peuvent agir à la même seconde.

- **Trois vides distincts, et aucun ne se confond avec un autre** (§5.8) : « aucun contact rattaché
  à cette affaire », qui **garde son formulaire** — c'est le geste qui le comble, la règle du §5.13
  pour l'état vide d'une surface qui agit ; « tous les contacts sont déjà rattachés », qui n'affiche
  **aucun sélecteur vide** ; et « cet espace de travail n'a aucun contact », qui n'offre **aucune
  action** — aucun écran du produit ne crée de contact, et un bouton y serait un chemin vers nulle
  part (§5.16, §5.19).
  *RÉVISÉ le 2026-09-29 (INC-259, décision 612) : le motif est tombé par livraison — le carnet crée des
  contacts depuis le §5.23. Ce troisième vide nomme donc « Nouveau contact » et porte le lien « Ouvrir
  le carnet », selon le §5.51.*

- **Le détachement demande une confirmation NOMMANT le contact** (§6). C'est un retrait : la ligne
  disparaît et le rôle saisi avec elle, sans reprise possible. Elle se distingue en cela de
  « Restaurer » du §5.16, qui répare, et son bouton d'action est **destructif** (§5.5) comme celui
  du §5.3 — la teinte de danger annonce le geste qu'on est sur le point de commettre. La commande
  qui l'ouvre reste **secondaire discrète**, icône `Unlink`, jamais `Trash2` : un contact détaché
  n'est ni supprimé ni mis à la corbeille, et l'icône de la corbeille dirait le contraire.

- **« Sans effet » est dit en toutes lettres, et n'est ni un succès ni une erreur** — la règle du
  §5.3 et du §5.3 ter, reprise sans changement. MESURÉ : la lectrice qui détache reçoit `200` et
  **zéro ligne**, indistinguable d'une ligne déjà retirée par un tiers. L'écran écrit « aucun
  rattachement n'a été retiré » et **relit** la liste. Annoncer un retrait qui n'a pas eu lieu
  serait la simulation de succès que `CLAUDE.md` §18 interdit.

- **Aucune commande n'est éteinte d'avance, quel que soit le rôle** — §5.3, §5.13, §5.16, sans
  exception. La règle vit dans `card_contacts_insertion` et `card_contacts_suppression` ; une
  commande grisée ferait passer une décision de la base pour une décision d'écran.

- **Un refus n'efface pas la saisie** (§5.7 ter) : le contact choisi et le rôle tapé restent à
  l'écran avec leur explication.

- **La liste est RELUE après chaque écriture, jamais complétée localement** — la règle du §5.15 pour
  la création d'un workflow. Une insertion optimiste contredirait l'ordre du serveur le temps d'un
  rendu, et masquerait un rattachement posé entre-temps par un collègue.

- **Le message d'un geste vit dans le BLOC, sous la liste, et non dans la ligne visée.** C'est un
  défaut trouvé **par la preuve E2E**, qui est devenue intermittente : une relecture repasse le bloc
  par l'état de chargement, ce qui **démonte** la ligne, et un message qu'elle portait disparaissait
  avec elle — alors que « sans effet » exige les deux, dire ET relire. Il reste **près de ce qui l'a
  causé** au sens du §5.13 : la ligne visée peut légitimement avoir disparu, c'est même l'une des
  deux causes du « sans effet ». Le corriger par une temporisation aurait été le contournement que
  `CLAUDE.md` §18 interdit.

- **Sous le palier `md`, la ligne se REPLIE et sa commande passe à la ligne suivante.** Observé sur
  `docs/captures/CRM-060/contacts-affaire-sm-390.jpg` : à 390 px, le nom, l'organisation, le rôle et
  « Détacher » ne tiennent pas sur une seule ligne. La ligne gagne alors de la hauteur plutôt que de
  tronquer une donnée ou de rétrécir une cible sous les 40 px du §8 — c'est l'écart assumé avec la
  hauteur fixe du §5.9, et la contrepartie de n'être pas un tableau. La page ne défile jamais
  horizontalement (§7), et c'est mesuré aux quatre paliers.

### 5.22 Sélecteur de contact et sélecteur de membre — `CRM-060`

Les deux contrôles que les types `contact` et `user` du formulaire d'une affaire (§5.7, §5.7 ter)
rendent depuis la sous-tranche 4d. Ce qu'ils lisent, écrivent et refusent est spécifié par
`docs/SPEC-contacts.md` §13 ; les règles ci-dessous ne disent que de quoi ils ont l'air. Tout ce que
le §5.7 ter pose vaut ici sans être répété : mention d'état sous le champ, trois mentions jamais
deux à la fois, un refus n'efface pas la saisie.

- **C'est un `select` du §5.7, et rien d'autre.** Ni combobox, ni liste avec recherche : le nombre
  de contacts et de membres d'un workspace n'est pas mesuré (§5.19 tient déjà ce raisonnement pour
  la pagination), et un `select` natif porte la recherche au clavier de la plateforme, le rendu du
  système sur mobile et le focus visible du §8 sans une ligne de code.

- **Une option vide en tête, comme tout `select` du formulaire.** Elle est le moyen de **vider** le
  champ, exactement comme pour un `select` à choix (`docs/SPEC-form-composer.md` §4 bis.5) ; sans
  elle, un champ non renseigné afficherait le premier nom de la liste comme s'il avait été choisi.

- **Le libellé d'une option est une DONNÉE, jamais une traduction** (§10) : le nom du contact, suivi
  de son organisation quand il en a une — `« Léo Marchand — Sogexia »`. C'est la composition que le
  §5.21 a déjà retenue pour distinguer deux homonymes, et **c'est la même fonction** qui la produit
  dans les deux surfaces.

- **Une valeur qui ne désigne plus personne garde son option**, retenue, portant l'identifiant brut
  et la mention « référence inconnue ». Elle est la seule option du produit dont le libellé est un
  identifiant, et c'est assumé : la faire disparaître afficherait la **première** option comme si
  elle avait été choisie, remplaçant à l'écran une donnée enregistrée par une autre — la « valeur
  par défaut trompeuse » que `CLAUDE.md` §18 interdit. Le cas existe réellement : supprimer un
  contact ne supprime pas les valeurs qui le désignaient (`docs/SPEC-contacts.md` §9.4, mesuré).

- **Pendant la lecture de sa liste, et après son échec, le contrôle est DÉSACTIVÉ** — unique
  dérogation à la règle du §5.7 ter, et elle est bornée. Cette règle vise l'**envoi**, où les choix
  existent et où désactiver ferait perdre le focus au clavier. Ici il n'y a rien à choisir : la
  liste n'est pas là, personne n'y a encore le focus, et un `select` vide mais actif serait la
  commande morte que le §5.21 refuse. Le chargement porte une unique option « Chargement… » et
  `aria-busy` ; l'erreur porte sa mention et son **action de reprise** (§5.8), qui relit la liste.

- **Le contrôle reste « occupé » tant que l'autorisation d'écrire n'est pas lue** (`INC-395`, décisions 1107 et 1109 ;
  `docs/SPEC-contacts.md` §13.5 bis). Une fois sa liste revenue, le sélecteur n'est pas encore autorisé : la lecture de la
  capacité d'écrire sur la fiche dure ≈ 100 ms de plus. Pendant ce temps il garde l'état du chargement — désactivé,
  `aria-busy="true"`, option « Chargement… » —, et **jamais** un état désactivé sans signal d'attente, que rien ne distingue
  d'une lecture seule définitive (lecteur d'écran, clavier, test). Les deux lectures revenues, il est actif, ou désactivé
  AVEC son motif (§5.59). *Écrit avant le code ; le code suit la levée du gel de livraison.*

- **Une liste vide le dit en toutes lettres, sans action** : « cet espace de travail n'a aucun
  contact ». C'est le troisième vide du §5.21, repris sans changement — aucun écran du produit ne
  crée de contact, et un bouton y serait un chemin vers nulle part (§5.16, §5.19).
  *Précisé le 2026-09-29 (INC-259) : ce motif est tombé — le carnet crée des contacts (§5.23) — et le
  bloc du §5.21 y renvoie désormais. Le sélecteur, lui, reste sans action : c'est un contrôle de
  formulaire, et un lien dans un `select` n'existe pas.*

- **En lecture seule, dans la section repliée du formulaire, la valeur se rend en NOM.** Si elle ne
  se résout pas, ou si la liste n'a pas pu être lue, c'est l'**identifiant brut** qui s'affiche, en
  **donnée technique** au sens du §2 — monospace, chiffres tabulaires, comme les montants et les
  dates du §5.7 bis. Un identifiant est une donnée technique ; le rendre en texte ordinaire le
  ferait passer pour un nom.

- **Aucune couleur, aucun jeton, aucune icône nouvelle.** Ces deux contrôles empruntent entièrement
  au §5.7 et au §5.7 ter.
### 5.29 Canevas d'objectifs — `CRM-083`

Spécifié avant code, `docs/SPEC-goals.md` §5.

**Bloc.** Carte `--color-surface`, rayon standard, ombre légère, **liseré gauche de 4 px** portant
la couleur de jeton du bloc. Titre en 15 px `--color-ink`, extrait du corps en 13 px
`--color-text-2` sur deux lignes maximum. En pied, la jauge de remplissage et, si le bloc est lié,
la **pilule de channel** au format « Track › Channel », qui réemploie la pilule de track du §5.5 bis.

**Jauge de remplissage.** Barre de 6 px, fond `--color-brand-soft`, remplissage `--color-brand`, la
valeur en clair à droite. **Elle ne change jamais de couleur avec la valeur** : un remplissage saisi
à la main n'est ni bon ni mauvais, et le vert ou le rouge y introduiraient un jugement que le
produit n'a pas à porter. C'est l'écart le plus tentant de ce composant, et il est interdit.

**Flèche.** Trait de 2 px `--color-text-3`, pointe pleine à chaque extrémité concernée par la
direction. Libellé centré en 12 px sur un fond `--color-surface` qui interrompt le trait. Une flèche
dont la cible n'est pas rendue — bloc masqué par la RLS — est **pointillée et sans libellé** ;
l'écran ne nomme jamais ce qu'il cache.

**Focus et clavier.** L'anneau de focus `--color-brand` porte sur le bloc entier. Le canevas est
entièrement pilotable au clavier (§8 et `docs/SPEC-goals.md` §5.5), et une **liste textuelle
équivalente** du diagramme — « A → B », « B ↔ C » — accompagne le canevas pour les lecteurs
d'écran. Un diagramme qui n'existe que visuellement n'est pas accessible.

**Commandes de zoom.** Deux boutons à la taille de cible, encadrant la valeur en clair
(`100 %`). Au dernier palier, le bouton est **indisponible et lisible** (§8) plutôt qu'inopérant :
un bouton qui ne fait rien sans le dire est un défaut, pas une borne.

**LES ESPACES DE NOMS DE TAILWIND SONT REMIS À ZÉRO (§11), ET CE COMPOSANT L'A APPRIS EN
S'AFFICHANT.** La jauge de 6 px avait d'abord été écrite `h-1.5`, la pilule `py-0.5` : **ni l'une
ni l'autre de ces classes n'existe** — l'échelle ne porte que `0, 1, 2, 3, 4, 6, 8, 12` —, si bien
que la barre était **invisible** sur la capture alors que la valeur en clair s'affichait
correctement. C'est la faute exacte que consigne INC-158. Une mesure hors de l'échelle s'écrit en
valeur arbitraire assumée (`h-[6px]`), jamais en fraction de l'échelle.

**Les gestes de géométrie — tranche 2a, `docs/SPEC-goals.md` §3 et §5.5.** Ils n'ajoutent aucun bloc
à l'écran : ils s'insèrent dans le canevas déjà décrit ci-dessus. Ce qu'ils envoient et refusent est
spécifié là-bas ; les règles ci-dessous ne disent que de quoi ils ont l'air.

- **La commande de pose a DEUX VISAGES, un seul rendu à la fois** — « Poser un bloc » en primaire
  compacte, « Annuler la pose » en secondaire compacte, avec `aria-pressed` —, patron du §5.3
  quater. Elle vit dans l'en-tête du canevas, à côté des commandes de zoom, parce qu'elle porte sur
  le canevas entier et non sur un bloc.

- **Le repère de pose est un rectangle à la taille d'un bloc neuf**, liseré 2 px `--color-brand` sur
  `--color-brand-soft`, et **son nom accessible écrit sa position**. Sans ce nom, un utilisateur au
  lecteur d'écran déplacerait un repère sans savoir où il est ; la position n'est portée par rien
  d'autre, le repère n'ayant aucun contenu. Le focus **entre** dans le repère dès qu'il paraît
  (§5.13) : un repère que les flèches ne pilotent qu'après un `Tab` supplémentaire n'est pas le
  geste clavier que le §5.5 de la spécification demande.

- **L'état vide du tableau porte la commande de pose**, et le canevas est rendu dès qu'une pose est
  armée — la règle du §5.13 pour l'état vide d'une surface qui agit.

- **POSER SANS CHERCHER — INC-262, décision 614, écrit le 2026-09-30 avant le code** (`docs/SPEC-goals.md`
  §5.5 ter). Le repère part de la première **place libre visible** — jamais d'un point fixe qui recouvrait
  un bloc et faisait défiler le canevas — et suit la souris ; toute la partie visible du canevas reçoit le
  clic. Le repère est peint **au-dessus** des blocs. Le bloc posé est aussitôt **désigné** : sa fiche
  s'ouvre, le focus entre dans son titre, sélectionné. Le bloc dont la fiche est ouverte, et celui qu'on
  déplace, passent **au premier plan** (`z-index`, l'ordre du document — donc de tabulation — restant
  celui de la lecture). Les trois plans — `z-10` pour le bloc dont la fiche est ouverte, `z-20` pour
  celui qu'on déplace, `z-30` pour le repère — restent **enfermés dans la surface** : sa `transform`
  (le zoom) ouvre un contexte d'empilement, et ils ne passent jamais devant le guide flottant (`z-20`) ni
  le voile de la navigation mobile (`z-30`). Pendant la pose, un clic sur un bloc n'a qu'un effet : poser. Un état vide qui remplacerait
  la surface n'aurait aucun endroit où recevoir le clic.

- **La consigne clavier est visuellement masquée, jamais retirée** (§12.3), et **citée par chaque
  bloc** en `aria-describedby`. Un geste qui n'existe qu'au clavier doit être annoncé au clavier,
  sans quoi il n'existe pour personne.

- **La poignée de redimensionnement est une affordance de SOURIS**, `aria-hidden` et hors du
  parcours de tabulation : le clavier dispose du geste complet (`Alt` + flèches), et un bouton qui
  ne ferait rien sur `Entrée` serait la commande morte que le §5.10 proscrit.

  **ÉCART ASSUMÉ AU §8, ET IL EST BORNÉ.** Sa zone sensible mesure **24 px** et non les 40 px de la
  cible minimale. Le motif est la géométrie du composant : un bloc peut descendre à 120 × 72 px, et
  une poignée de 40 px y couvrirait son pied — donc sa jauge et sa pilule de channel. L'écart ne
  prive d'aucun geste, puisque le chemin clavier est **complet et équivalent** ; c'est la condition
  à laquelle il est pris, et il tombe si ce chemin disparaît.

  **Sa MARQUE est plus petite que sa zone sensible — 12 px pour 24 —, et c'est un défaut trouvé en
  regardant une capture** (`CLAUDE.md` §16). Dessinée d'abord à même les 24 px et suivant le rayon
  de la carte, l'équerre se lisait comme une **languette accrochée au coin** de chaque bloc. La
  règle vaut au-delà de ce composant : une affordance d'angle se dessine à l'intérieur de sa zone
  sensible, elle n'en épouse pas le contour.

- **Un déplacement refusé replace le bloc à sa position d'origine** — la règle du §6 pour le
  glisser-déposer d'une card, tenue sans changement. Le geste est **optimiste** à l'écran ; la
  réponse du serveur, succès, refus ou silence, l'efface toujours.

- **UN GESTE POSÉ JUSTE APRÈS LE CHARGEMENT EST TENU, et c'est le défaut consigné en INC-189**
  (`docs/JOURNAL.md` décision 594, 2026-09-24). La relecture vide l'état local du canevas ; faite
  dans un effet, elle s'exécutait APRÈS l'image du contenu, si bien qu'une flèche pressée dans
  l'intervalle — un poste chargé suffit — voyait son geste effacé et son relâchement envoyer la
  géométrie d'origine. Elle se fait désormais pendant le rendu : **l'image qui montre un contenu
  porte déjà l'état local qui lui correspond**, et aucun geste ne peut précéder sa réinitialisation.

- **Les trois mentions du §5.7 ter vivent SOUS le canevas**, jamais en tête d'écran, et la région
  est **toujours rendue** — un refus porte `role="alert"`, une attente et une confirmation
  `role="status"`. Un geste de géométrie porte sur le canevas entier, et non sur une ligne : c'est
  là qu'il se lit.

**La fiche d'édition d'un bloc — tranche 2b-1, `docs/SPEC-goals.md` §3 et §5.5.** Elle non plus
n'ajoute aucun bloc à l'écran : elle s'ouvre SOUS le canevas, dans le flux, et le canevas reste
entier au-dessus d'elle.

- **Elle n'est PAS une fenêtre en surimpression, et ce n'est pas un choix d'implémentation.** Le
  bloc qu'elle édite doit rester visible pendant la saisie : c'est lui qui montre l'effet de la
  couleur et du remplissage qu'on est en train de régler. Une fenêtre posée par-dessus le canevas
  le cacherait une fois sur deux, selon l'endroit où le bloc se trouve — et l'utilisateur réglerait
  une valeur sans voir ce qu'elle fait.

- **Elle n'a AUCUN bouton d'enregistrement** : chaque champ écrit sa propre valeur dès qu'elle est
  arrêtée, et les six règles du §5.7 ter s'appliquent sans exception — mention sous le champ, trois
  mentions jamais deux à la fois, contrôle jamais désactivé pendant l'envoi, refus qui n'efface pas
  la saisie. Un bouton unique renverrait les quatre colonnes à chaque fois et écraserait ce qu'un
  collègue vient d'écrire dans un autre champ du même bloc : c'est exactement le défaut que la
  tranche 2a a corrigé sur la géométrie, et il se reposerait ici sous une autre forme.

- **Quand la valeur est « arrêtée », selon le contrôle.** Un champ de texte : à la sortie du champ,
  ou sur `Entrée`. Le curseur : au **relâchement**, jamais à chaque pas — un glissement émettrait
  une requête par pour cent parcouru, comme une touche maintenue en émettrait une par pixel (§5.29,
  gestes de géométrie). Un groupe de boutons radio : au choix, qui est déjà un geste arrêté.

- **Le curseur et le champ numérique du remplissage sont UN SEUL contrôle à deux entrées.** Ils
  partagent un état et une fonction d'écriture ; deux chemins distincts divergeraient au premier
  ajustement, et l'un des deux finirait par écrire autre chose que ce qu'il montre. Le curseur porte
  `--color-brand` en `accent-color`, le champ numérique la largeur `10ch` et les chiffres tabulaires
  du §5.9.

- **La couleur est un groupe de boutons radio, jamais une liste déroulante**, et **chaque option
  porte son nom en clair** à côté de sa pastille. Cinq choix visuels se comparent en un regard, là
  où un `select` en cacherait quatre ; et le §1 vaut ici comme partout — une pastille seule ferait
  porter l'information par la couleur.

- **Le bloc dont la fiche est ouverte est désigné** par un liseré `--color-brand` et un anneau
  `--color-brand-soft`, qui **s'ajoutent** à l'anneau de focus sans le remplacer : ce sont deux
  informations différentes — « ce bloc a le focus » et « ce bloc est celui que la fiche édite ».
  Sans cette marque, une fiche posée sous un canevas de douze blocs n'aurait aucun lien lisible avec
  le sien.

- **Le focus entre dans la fiche à l'ouverture et revient au bloc à la fermeture** (§5.13). Une
  fiche ouverte par `Entrée` qu'il faudrait ensuite atteindre en traversant tout le canevas ne
  serait pas le geste clavier que `docs/SPEC-goals.md` §5.5 demande ; et une fermeture qui renverrait
  le focus au début du document ferait perdre sa place au clavier. `Échap` ferme depuis n'importe
  lequel des champs.

- **Le clic sur un bloc ouvre sa fiche ; le glissement le déplace.** C'est le binôme souris de la
  touche `Entrée`, et la distinction se fait sur le **déplacement réel**, sans tolérance en pixels :
  les deux géométries comparées sont déjà des entiers. Une tolérance rendrait un petit glissement
  volontaire indistinguable d'un clic et ouvrirait une fiche à la place d'un déplacement.

**Le champ « Channel visé » de la fiche**, livré par la tranche 2b-2a. C'est un `select` alimenté
par une liste distante : **le §5.22 s'applique intégralement**, et n'est pas répété ici. Ce qui lui
est propre :

- **Les options sont groupées par track dans des `optgroup`**, comme `docs/SPEC-goals.md` §3 le
  demande. C'est le seul moyen natif de grouper des options sans réécrire un sélecteur au clavier,
  et l'intitulé du groupe est une **donnée** — le nom du track —, jamais une traduction (§10).

- **L'ordre est celui que le serveur rend**, jamais retrié à l'écran. La requête ordonne déjà par
  `position` puis par nom ; rejouer ce tri ici le ferait diverger le jour où la requête changera.

- **Un channel dont le track n'est pas rendu est listé hors de tout groupe, en dernier.** Il n'est
  pas écarté : l'appelant le lit, il a donc le droit de le viser, et le faire disparaître parce que
  son parent n'est pas lisible lui retirerait une destination légitime sans jamais le dire. Aucun
  intitulé de groupe n'est inventé pour lui.

- **La destination actuelle reste une option même absente de la liste** — même raison qu'au §5.22 :
  un channel archivé, ou dont la lecture vient de se fermer, n'est pas liable ; sans son option, le
  sélecteur retomberait sur « Aucun channel » et afficherait un **retrait de lien qui n'a pas eu
  lieu**, que le premier geste sur un autre champ rendrait vrai.

- **Le retrait a deux entrées, et le bouton n'existe que s'il y a un lien.** L'option vide retire au
  clavier ; un bouton « Retirer le lien » double le geste à la souris. Rendu en permanence, il
  n'aurait rien à défaire la moitié du temps — la commande morte que le §5.21 refuse. Il reste
  offert quand la LISTE est en erreur : retirer ne demande aucune liste.

- **Le refus de la destination porte son propre texte.** « Vous ne pouvez pas modifier ce tableau »
  serait faux lorsque c'est le droit d'écrire dans le channel visé qui manque
  (`docs/SPEC-goals.md` §4.2), et ferait chercher le problème du mauvais côté. Le **retrait**, lui,
  garde le texte commun : il n'engage aucune destination.

**Les suppressions — tranche 2b-2c, `docs/SPEC-goals.md` §3.** Elles n'ajoutent aucun bloc à
l'écran non plus : la commande d'un bloc s'ajoute au pied de sa fiche, celle d'une flèche à sa ligne
de la liste des liens. Ce que les gestes envoient et refusent est spécifié là-bas ; les règles
ci-dessous ne disent que de quoi ils ont l'air. Tout ce que le §5.27 pose vaut ici sans être
répété : une seule confirmation à tout instant, la commande qui reste montée et désactivée, la
confirmation dans le flux du document — **aucune modale**.

- **La commande de suppression d'un bloc est EN BAS de sa fiche, dans un bloc séparé par une
  bordure haute `--color-border`** — la place exacte que le §5.3 donne au retrait d'une affaire, et
  pour son motif : un retrait n'est pas ce qu'on vient faire sur une fiche d'édition. Elle est
  **secondaire compacte** avec l'icône `Trash2` ; c'est le **bouton de la confirmation** qui est
  destructif plein (§5.5), la teinte de danger annonçant le geste qu'on commet et non celui qu'on
  envisage.

- **La commande d'une flèche vit dans la LISTE DES LIENS, jamais sur le dessin**, à côté du
  sélecteur de direction et pour son motif exact (tranche 2b-2b) : le trait est un `<path>` dans un
  SVG `aria-hidden` sans événements de pointeur, que ni le clavier ni un lecteur d'écran
  n'atteindraient. Son **nom accessible nomme la flèche** — « Supprimer » seul, répété sur chaque
  ligne, ne dirait pas laquelle.

- **LA CONFIRMATION DU BLOC ANNONCE CE QUE LA CASCADE EMPORTE**, et c'est la règle propre à cette
  surface. Supprimer un bloc supprime ses flèches (`docs/SPEC-goals.md` §2.3) : une confirmation qui
  le tairait ferait découvrir après coup la disparition de liens que personne n'a demandé de
  retirer. **L'accord se fait par CLÉ** — aucune flèche, une flèche, plusieurs avec leur compte —,
  jamais par un gabarit paramétré : « les 1 flèches » est faux (§10). Le compte est celui des
  flèches **rendues**, jamais un total de la base : une flèche dont l'autre extrémité est masquée
  pend déjà dans le vide (§5.29, flèche), et la confirmation ne peut annoncer que ce que celui qui
  la lit verra disparaître.

- **La confirmation d'une flèche ne parle d'AUCUNE cascade** — une flèche n'emporte rien —, et elle
  nomme ses deux extrémités avec son symbole. Deux textes distincts pour deux pertes distinctes,
  comme le §5.27 l'exige d'une confirmation qui nomme son objet.

- **LE RETOUR DU FOCUS EST DIFFÉRÉ D'UN TOUR DE RENDU, ET LE MOTIF DIFFÈRE DE CELUI DU §5.25.**
  La commande reste **montée** pendant sa confirmation — le §5.27 — mais elle est **désactivée**,
  et un bouton désactivé **refuse le focus** : appelé depuis le gestionnaire d'annulation,
  `focus()` laissait le focus sur le document. Le remède est celui du §5.25 — un drapeau, puis un
  effet —, pour une cause voisine mais distincte : là-bas la commande est démontée, ici seulement
  éteinte. **Aucune temporisation** (`CLAUDE.md` §18). Défaut trouvé **par la preuve**, jamais à la
  lecture.

- **LA FLÈCHE D'UN BLOC SUPPRIMÉ DISPARAÎT, elle ne devient pas le moignon pointillé du §5.4.** Les
  deux causes n'ont rien de commun : le moignon rend une extrémité que la RLS **masque** — la ligne
  existe en base —, tandis que la cascade l'a **détruite**. La laisser pendre dessinerait un lien
  que plus rien ne porte.

- **Aucune commande n'est éteinte d'avance selon le rôle** (§5.3, §5.13, §5.16, §5.21, §5.27, sans
  exception), et **le silence de la clause `using` est dit en toutes lettres** : MESURÉ, la lectrice
  qui confirme reçoit `200` et zéro ligne. L'écran écrit « aucun bloc n'a été supprimé », **garde le
  bloc à l'écran** et invite à recharger. Le faire disparaître annoncerait une suppression qui n'a
  pas eu lieu, et il reparaîtrait au rechargement.

- **Aucune couleur, aucun jeton nouveau** : le geste emprunte au §5.5 ses variantes et au §5.3 son
  icône `Trash2`.

**L'administration des tableaux — tranche 2c, `docs/SPEC-goals.md` §2.1, §3 et §5.1.** La LISTE du
§5.1 devient administrable : créer, renommer, réordonner, archiver. Elle n'invente aucun patron,
elle applique celui du **§5.13** — la première surface d'administration du produit — et les règles
ci-dessous ne disent que ce qui lui est propre.

- **La liste est celle du §5.13, sans exception** : lignes `ul` / `li` à la hauteur de cible,
  séparateur `--color-border`, barre de boutons discrets compacts **toujours visibles**, commandes
  d'ordre **désactivées aux extrémités et jamais masquées**, formulaires et confirmation **dans le
  flux du document** — aucune modale —, focus entrant dans le premier champ et rendu à la commande
  qui a ouvert. Icônes `ArrowUp`, `ArrowDown`, `Pencil`, `Archive` (§9), et `SquarePlus` pour la
  création, déjà employée par la pose d'un bloc.

- **LE NOM ACCESSIBLE DE CHAQUE COMMANDE NOMME SON TABLEAU** — « Monter le tableau X » —, là où le
  `title` visuel reste court. Quatre commandes répétées sur chaque ligne rendraient, sous « Monter »
  seul, une liste de commandes indiscernables à un lecteur d'écran. Même règle qu'au §5.29 pour la
  suppression d'une flèche.

- **LE LIEN VERS LE TABLEAU ET SES COMMANDES SONT DISTINCTS.** La ligne n'est pas entièrement
  cliquable (§5.13) : elle porte déjà quatre commandes, et un clic ambigu ouvrirait un tableau
  quand on voulait l'archiver.

- **L'ÉTAT VIDE PORTE LA COMMANDE DE CRÉATION**, comme l'état vide d'un tableau porte la commande de
  pose (§5.29 ci-dessus). Sans elle, « Aucun tableau d'objectifs » serait un cul-de-sac dont rien
  dans le produit ne ferait sortir.

- **LA CONFIRMATION D'ARCHIVAGE DIT CE QUE LE GESTE COÛTE, ET C'EST LA RÈGLE PROPRE À CETTE
  SURFACE.** Deux conséquences ne se devinent pas et sont donc écrites : le tableau **quitte la
  liste** et aucun écran ne le rend plus — le §5.1 ne décrit qu'une liste des tableaux non archivés,
  et **le désarchivage n'est pas livré** ; et **son nom reste pris**, l'index unique de
  `goal_boards` ne l'excluant pas. Un « Archiver » nu se lirait comme un rangement réversible d'un
  clic. Le refus de doublon porte la même précision, faute de quoi on chercherait, dans une liste où
  il ne paraît plus, le tableau qui bloque.

- **LE REFUS EST LU DANS LE FORMULAIRE QUI L'A CAUSÉ** (§5.13), et **la mention d'écriture du
  formulaire porte une identité DISTINCTE de celle de la section**. Défaut trouvé **par la preuve** :
  les deux partageaient un identifiant, si bien qu'aucune preuve ne pouvait désigner l'une des deux
  et qu'un lecteur d'écran rencontrait deux régions `status` indiscernables. La mention de section
  est en outre **tue pendant qu'un formulaire est ouvert** : la même phrase lue à deux endroits
  ferait chercher deux causes.

- **UN RECHARGEMENT N'EFFACE PAS LA LISTE QU'IL RELIT.** Défaut trouvé par la preuve, corrigé à sa
  cause : chaque écriture relit la liste, et en repassant par l'état de chargement l'écran
  remplaçait celle-ci par son squelette — **démontant la commande** à laquelle le §5.13 exige de
  rendre le focus, qui retombait alors sur le document, et faisant clignoter la liste à chaque
  geste. Le squelette du §5.8 reste réservé au **premier** chargement, seul moment où il n'y a
  effectivement rien à montrer ; une **erreur**, elle, remplace bien la liste.

- **Le réordonnancement écrit UNE position, jamais une permutation** — le milieu de deux voisines,
  arithmétique du §5.13 réemployée telle quelle. Quand ce milieu n'existe pas, l'écran le **nomme**
  au lieu d'écrire une valeur qui ne changerait rien.

**Le clavier de cette liste — tranche 2 g, `docs/SPEC-goals.md` §5.5 bis.** Elle n'ajoute aucun
bloc et aucun jeton : elle complète deux règles de ce document sur la surface qui les a mises en
défaut. Les deux compléments viennent d'une **mesure** (§5.5 bis.1), pas d'une relecture.

- **LE RETOUR DU FOCUS VISE UNE ANCRE QUI SURVIT AU GESTE, et c'est un COMPLÉMENT au §5.13, jamais
  son remplacement.** Le §5.13 pose que fermer une surface rend le focus « à la commande qui l'a
  ouverte » ; il suppose que cette commande existe encore, ce qui est vrai partout ailleurs.
  **L'archivage confirmé est le seul geste du produit qui détruise la ligne portant sa propre
  commande** : MESURÉ, le focus y était rendu à un bouton que la relecture démontait aussitôt,
  `document.activeElement` retombait sur `body`, et le `Tab` suivant repartait du lien d'évitement,
  en tête de document. Le focus revient donc à la **commande de création de l'en-tête**, rendue en
  toute circonstance — y compris sur une liste devenue vide, où elle est le seul geste restant. Les
  trois autres issues sont inchangées, la ligne leur survivant. **Aucune temporisation**
  (`CLAUDE.md` §18) : le mécanisme du §5.25 — un drapeau, puis un effet — est celui de la tranche
  2 c, et seule l'ancre visée change.

- **`ÉCHAP` REFERME LES TROIS SURFACES DE LA LISTE**, depuis n'importe lequel de leurs contrôles, et
  rend le focus selon la règle ci-dessus. Le §5.13 ne l'écrivait pas parce qu'il écartait la
  **modale**, dont `Échap` est l'un des trois mécanismes ; mais une surface dans le flux **qui
  remplace sa commande** se referme par `Échap` partout ailleurs dans ce document — §5.3 quater,
  §5.3 septies —, et la fiche d'un bloc du même écran (§5.29 ci-dessus) le fait depuis la tranche
  2 b-1. MESURÉ avant correction : la touche était **sans effet** sur les trois surfaces de la
  liste, si bien que le même écran opposait deux conventions contraires à la même touche selon
  qu'on administrait la liste ou qu'on éditait un bloc.

- **Une écriture en vol n'est pas annulée par `Échap`**, et l'écran ne le prétend pas : la surface
  se ferme, l'écriture aboutit, et son issue est lue dans la mention de **section** — celle que la
  règle ci-dessus tait tant qu'une surface est ouverte. C'est la même discipline que « sans effet »
  au §5.3 ter : on ne montre jamais une issue que le serveur n'a pas rendue.

- **OUVRIR UNE SURFACE EFFACE LA MENTION DE LA PRÉCÉDENTE, ET C'EST UN DÉFAUT TROUVÉ EN REGARDANT
  UNE CAPTURE** (`CLAUDE.md` §16, 2026-08-25). La confirmation d'archivage ouverte juste après une
  création réussie affichait « Tableau créé », en vert, **sous son bouton destructif** : l'issue
  d'un geste qu'elle n'a pas causé, lue à l'endroit exact où l'on s'apprête à en commettre un
  autre. La cause n'est pas cosmétique — la mention est portée par un **état unique** de la liste,
  là où les trois surfaces la rendent chacune près de son propre champ —, et elle contredit la
  règle que le §5.13 pose depuis la première surface d'administration : le message se lit près de
  ce qui l'a **causé**. Ouvrir remet donc la mention à vide ; **fermer ne l'efface pas**, la
  fermeture étant précisément ce qui la fait paraître dans la mention de section. La règle vaut
  pour **toute** surface partageant un état de mention avec ses voisines.

### 5.29 bis Les tableaux d'objectifs ARCHIVÉS dans la liste — `CRM-083` tranche 2 h

`docs/SPEC-goals.md` §5.6 dit ce que la liste montre et ce que la reprise fait ; ce paragraphe ne
dit que de quoi cela a l'air. **Il n'introduit aucune forme nouvelle** : tout ce qui suit est repris
sans écart du §5.13 et de l'administration de l'arborescence, où l'archivage pose le même problème.
C'est le point : deux écrans qui traitent le même état le traitent de la même façon, faute de quoi
l'utilisateur apprend deux grammaires pour une notion.

- **La bascule est une case à cocher étiquetée**, « Afficher les archivés », dans l'en-tête de la
  liste — même règle et même motif qu'au §5.3 quinquies : un bouton unique laisse toujours
  l'ambiguïté entre « ce que je fais » et « ce qui est ». Elle occupe une ligne de hauteur
  `--size-target`, sa case reste à **24 px** et son libellé lui sert de cible étendue (§5.7 bis).

- **Elle est rendue en toute circonstance, liste vide comprise.** Elle est la cause possible de ce
  vide — quelqu'un qui cherche un tableau archivé tombe précisément sur un écran vide —, et la
  masquer priverait l'utilisateur du seul geste qui l'en sort.

- **La mention « Archivé » est TEXTUELLE, jamais une teinte seule** (§5.13). Une ligne grisée ne dit
  pas pourquoi elle l'est, et un lecteur d'écran n'en lit rien. Elle se pose sous le compte de blocs,
  en `text-sm text-text-2`, comme la mention d'un track archivé.

- **Une ligne archivée n'est pas un lien.** Le canevas d'un tableau archivé n'est pas atteignable
  (`docs/SPEC-goals.md` §5.6.2, ligne e) : le rendre cliquable enverrait l'utilisateur sur un
  « tableau introuvable » que rien n'expliquerait. Le bloc de nom garde la même géométrie qu'un lien
  — `min-h-[var(--size-target)]`, même pile de lignes — pour que la colonne ne saute pas d'une ligne
  à l'autre.

- **Elle ne garde qu'une commande, « Désarchiver »**, icône `ArchiveRestore`. Les quatre autres sont
  **retirées**, et c'est le seul endroit du produit où une commande disparaît d'une ligne : ce n'est
  **pas** une extinction par rôle — le §5.26 l'interdit neuf fois, et la lectrice voit bien la
  commande, l'exerce et lit le refus — mais le retrait de gestes que l'**état de l'objet** rend sans
  effet observable. Renommer ou réordonner un tableau que la liste ne montre pas par défaut ne se
  verrait nulle part.

- **La reprise n'ouvre aucune confirmation.** La confirmation est réservée à ce qui coûte (§5.13) ;
  ce geste défait au lieu de détruire, et la demander apprendrait que les deux pèsent pareil.

- **Le refus d'écriture a son propre texte**, et ce n'est pas un doublon : celui de l'écriture
  ordinaire invoque « le tableau a peut-être été archivé entre-temps », ce qui est absurde sur une
  reprise — il l'est, et c'est ce qu'on défait. **Défaut trouvé en regardant une capture**
  (`CLAUDE.md` §16) : aucune assertion ne l'attrapait, le scénario ne vérifiant que l'absence du
  texte de succès.

- **La confirmation d'ARCHIVAGE est révisée dans le même geste.** Elle disait « aucun écran ne le
  rend plus », devenu faux : elle nomme désormais la case et la reprise. Une confirmation qui décrit
  un produit disparu dissuade d'un geste réversible.

- **LE REFUS DE DOUBLON NOMME LA CASE, ajouté le 2026-08-28 avec la décision 542.** Un tableau
  archivé retient son nom (`docs/SPEC-goals.md` §2.1 bis) : créer ou renommer sous ce nom est
  refusé, et le refus disait « choisissez-en un autre » — la seule issue qui restait tant que
  l'objet bloquant n'était rendu par aucun écran. Cette case l'a rendu atteignable, et le refus
  nomme donc la voie de recours avant le contournement.

  **La règle générale, applicable partout ailleurs :** quand un refus est causé par un objet que
  l'écran courant sait montrer, le texte du refus nomme le geste qui le montre. Il ne le décrit pas,
  il le NOMME par son étiquette exacte — ici « Afficher les archivés » —, pour que la phrase soit
  suivable sans traduction. Un refus qui tait un recours présent à l'écran enseigne le contournement
  d'un défaut qui n'existe plus, et c'est une forme discrète de l'écart que le `CLAUDE.md` §18
  proscrit : le produit se décrit alors moins capable qu'il n'est.

### 5.29 ter Le canevas d'objectifs en LECTURE SEULE — `CRM-083` tranche 3

`docs/SPEC-goals.md` §5.7 porte le contrat et ses quatre mesures ; ce paragraphe ne dit que de quoi
cela a l'air, et **surtout ce que cela ne relâche pas**.

**LA RÈGLE « AUCUNE COMMANDE N'EST ÉTEINTE D'AVANCE » N'EST PAS AMENDÉE.** Elle vise, aux §5.3,
§5.13, §5.16, §5.21, §5.23, §5.25, §5.26, §5.27 et §5.28, une extinction **selon le RÔLE** — une
déduction que l'écran fait à partir du jeton. Une **capacité que la base consent**, rendue comme une
colonne calculée, n'est pas un rôle : c'est une donnée de la ligne, au même titre que son nom. Le
§5.31 le fait déjà pour la table de saisie des coûts réels, avec `reel_saisissable` ; ce paragraphe
transpose la même forme au canevas, il n'en invente aucune.

**La frontière, en une phrase, et elle est la seule à retenir :** si l'écran doit LIRE UN RÔLE pour
éteindre, c'est interdit ; si la BASE lui dit sur la ligne qu'il ne peut pas écrire, l'éteindre est
la forme juste, et la taire serait une perte silencieuse.

**Mention de lecture seule.** En tête du canevas, sous la barre de titre, dans un bandeau
d'information neutre — fond `--color-hover`, bordure `--color-border`, texte `--color-ink`, icône
`Eye` de Lucide, jamais `--color-danger` : ne pas pouvoir écrire n'est pas une erreur. Elle porte
`role="status"`.

*Corrigé le 2026-09-24 (INC-231, décision 592).* Ce paragraphe citait `--color-surface-2` et
`--color-text-1`, deux jetons que le §1 ne déclare pas : la classe du fond n'était pas engendrée
(§11), et la mention rendait sans fond. Le fond est le neutre du §1, `--color-hover` ; le texte
restait celui que le code employait, `--color-ink`. L'icône s'abaisse de 2 px pour s'aligner sur la
première ligne — valeur arbitraire assumée, `mt-0.5` n'existant pas sur l'échelle close.
Elle dit ce que le tableau permet — le consulter — avant de dire ce qu'il refuse ; l'ordre inverse
se lit comme un reproche.

**Commandes désactivées et LISIBLES.** `disabled`, contraste conservé — jamais `opacity-50`, qui
ferait tomber le texte sous le seuil du §2 —, et chacune conserve son étiquette : une commande
éteinte qu'on ne peut plus lire n'apprend rien de ce qu'on pourrait faire ailleurs. Le motif n'est
**pas** répété sur chaque commande : il est dans la mention, une fois, et le `aria-describedby` de
chaque commande y renvoie.

**La fiche d'édition d'un bloc S'OUVRE quand même**, et ses champs sont désactivés. La refuser
retirerait la seule surface où le corps complet d'un bloc se lit — le canevas n'en montre qu'un
extrait (§5.29). Un écran qui rend la lecture plus pauvre pour empêcher une écriture punit le
lecteur d'un droit qu'il n'a pas demandé.

**Aucune ligne, aucun bloc, aucune flèche n'est masqué.** Comme au §5.31 : une surface qui cache ce
qu'elle ne peut pas écrire se lit comme complète alors qu'elle ne l'est pas.

**MAIS LA POIGNÉE DE REDIMENSIONNEMENT, ELLE, N'EST PLUS DESSINÉE — et la frontière est nette.**
Défaut trouvé en REGARDANT la première capture de la tranche 3 (`CLAUDE.md` §16) : le geste était
déjà inopérant, et la poignée restait visible avec son curseur `se-resize`, promettant un
redimensionnement que rien n'exécute — la commande morte du §5.21.

*Ce qui reste rendu, et ce qui part, en une règle réemployable :* **ce qui ENSEIGNE un geste reste
rendu et éteint ; ce qui ne fait que l'OFFRIR à la souris disparaît.** Une commande étiquetée
apprend au lecteur ce qu'il pourrait faire ailleurs, et l'éteindre suffit. Une poignée n'a ni
étiquette, ni nom accessible — elle est `aria-hidden` et hors tabulation —, elle n'apprend donc
rien : la garder ne fait que mentir au curseur. Le « rien n'est masqué » ci-dessus porte sur ce qui
se LIT — blocs, flèches, valeurs, libellés —, jamais sur une affordance muette.

### 5.30 Histogramme prévisionnel / réel — `CRM-086`

Spécifié avant code, `docs/SPEC-costs.md` §4.2.

**Deux barres adjacentes par budget**, séparées de 4 px, groupes séparés de 24 px.

| Série | Jeton |
|---|---|
| Prévisionnel | `--color-brand` |
| Réel | `--color-success` |
| Réel **dépassant** le prévisionnel | `--color-danger`, sur la seule barre concernée |

**La couleur ne porte jamais seule l'information** (§1) : chaque barre affiche sa valeur en clair
au-dessus, la légende nomme les deux séries, et un **tableau équivalent** est rendu sous le
graphique — c'est lui que lira un lecteur d'écran, et lui qui reste juste si la couleur ne passe pas.

**Axe et échelle.** L'axe des valeurs part de zéro, toujours ; une échelle tronquée exagère
visuellement un écart et ferait mentir la comparaison qui est l'objet même de cet écran.

**Mention des réels manquants.** Sous le graphique, en 13 px `--color-text-2` : « n lignes sans coût
réel saisi, pour m € de prévisionnel ». Elle est **obligatoire** dès qu'une ligne n'a pas de réel.
Sans elle, un réel bas se lit comme une économie alors qu'il n'est qu'une saisie en retard.

**État vide.** Un budget sans ligne rend deux barres nulles **et** la phrase « aucune dépense
rattachée » : deux barres à zéro sans texte se lisent comme un défaut d'affichage.

**L'état vide se lit sur le COMPTE DE LIGNES, jamais sur les montants — ajouté le 2026-08-19,
décision 476.** Un agrégat qui ne porterait que des montants ne distingue pas « aucune dépense » de
« des dépenses qui s'annulent » : le §2.1 de `docs/SPEC-costs.md` admet l'avoir, donc le coût
négatif, et une ligne de 0 saisie exprès est légitime (§4.8). Écrire « aucune dépense rattachée »
sur un budget qui en porte deux serait la valeur par défaut trompeuse que `CLAUDE.md` §18 interdit.
*Défaut mesuré : la condition portait d'abord sur l'absence de tout budget, et un budget réellement
vide gardait ses deux barres nulles en se taisant.*

**L'ÉTIQUETTE D'UNE BARRE PORTE SON PROPRE REMBOURRAGE HORIZONTAL — 4 px —, ET C'EST UN DÉFAUT
TROUVÉ EN REGARDANT UNE CAPTURE** (`CLAUDE.md` §16, 2026-08-19). Les deux barres d'un groupe sont
séparées de 4 px, mais leurs étiquettes sont plus larges qu'elles — « 1 000 € » pour 32 px de barre
— et se rejoignaient donc à l'œil : « 1 000 €880 € » se lisait comme un seul nombre. C'est le défaut
« Discussion1 » du §5.11 sous une autre forme, et le remède est le même — l'espace vit dans
l'élément, il ne se devine pas. Le rembourrage porte sur l'**étiquette**, jamais sur le groupe : les
barres gardent les 4 px que ce paragraphe leur donne. La règle vaut pour **toute** valeur en clair
posée au-dessus d'une forme plus étroite qu'elle.
**L'EN-TÊTE DE LIGNE DU TABLEAU ÉQUIVALENT EST ALIGNÉ À GAUCHE, ET C'EST UN DÉFAUT TROUVÉ EN
REGARDANT UNE CAPTURE** (`CLAUDE.md` §16, 2026-08-20). Un `th` est **centré par défaut**, et la
classe d'alignement posée sur la ligne d'en-tête ne porte que sur les cellules de celle-ci : les
libellés du corps se rendaient donc centrés, entre un en-tête aligné à gauche et un pied « Total »
qui, lui, posait son alignement explicitement. Le §5.9 pose « texte à gauche » sans exception pour
un en-tête de ligne. Le défaut datait de la première livraison du composant et ne s'est vu qu'avec
la **précision** rendue sous le libellé — deux lignes centrées se remarquent là où un mot seul
passait. La règle vaut pour **tout** `th scope="row"` du produit : l'alignement s'écrit sur la
cellule, il ne s'hérite pas de l'en-tête.

**LE LIBELLÉ D'UN GROUPE PEUT ÊTRE UN LIEN, ET CE LIEN VIT DANS LE TABLEAU — jamais sur la barre**
(ajouté le 2026-08-20 par la tranche 4). Le graphique est `aria-hidden` : une cible interactive
posée dessus serait perdue au clavier comme au lecteur d'écran, ce que le §8 interdit sans
exception. Le tableau étant la version accessible du graphique, c'est lui qui porte le geste. Le
**nom accessible du lien est distinct du libellé visible** — « Voir le détail du budget X » et non
« X » : cinq liens ne portant que leur libellé ne diraient pas ce que chacun ouvre, la règle du
§5.29 pour les commandes répétées d'une liste.

### 5.31 Table de saisie en série des coûts réels — `CRM-086`

Spécifiée avant code, `docs/SPEC-costs.md` §4.8.

**Onglets.** Les écrans de coûts portent deux onglets — « Vue d'ensemble » et « À saisir » —, dans
le style d'onglets déjà employé par la fiche d'affaire. L'onglet « À saisir » porte un **badge**
neutre avec le nombre de lignes en attente ; le badge disparaît à zéro plutôt que d'afficher `0`.

**Table.** Réemploie le tableau de données du §5.9 — en-tête collant, lignes de 44 px, alignement à
droite des montants. La colonne « Réel » porte un **champ de saisie** aligné à droite, largeur fixe,
qui s'enregistre pour lui-même selon le §5.7 ter : les trois mentions — « Enregistrement… »,
« Enregistré », le refus — vivent **sous le champ, dans la ligne**, jamais en tête d'écran.

**Clavier, et c'est la raison d'être de cet écran.** `Entrée` valide et porte le focus sur le champ
« Réel » de la **ligne suivante**. `Échap` annule la saisie en cours et laisse la ligne intacte. La
tabulation ne quitte pas la colonne de saisie tant qu'il reste des lignes : un écran de saisie en
série qui oblige à traverser six colonnes par ligne n'est pas un écran de saisie en série.

**Une ligne enregistrée reste en place**, sur un fond `--color-success-soft` qui s'estompe, jusqu'au
prochain chargement de l'onglet. **Elle ne quitte jamais la table à chaud** : les lignes suivantes
remonteraient sous le curseur et la valeur suivante serait écrite au mauvais endroit.

**Ancienneté.** Première colonne, en 13 px `--color-text-2`, formulée en durée — « 12 jours ». Au
delà d'un seuil, elle passe en `--color-danger-on-soft` sur `--color-danger-soft`, comme la pastille
d'ancienneté d'une card (§5.1) : c'est le même signal, il doit avoir la même forme.

**LE SEUIL EXISTE DEPUIS LE 2026-08-29, ET C'EST UNE DONNÉE — arbitrage d'INC-183,
`docs/SPEC-costs.md` §2.1 bis.** Ce paragraphe a vécu neuf jours en promettant une variante que rien
ne pouvait déclencher : `docs/SPEC-costs.md` §4.8.1 point 2 nommait l'écart et livrait la colonne
neutre. Le seuil est désormais `budgets.stale_after_days`, réglé au formulaire d'administration du
budget (§5.9, `docs/SPEC-costs.md` §4.1), et la variante obéit à **trois** états et non à deux :

- **le budget déclare un seuil et l'ancienneté le dépasse STRICTEMENT** → `--color-danger-on-soft`
  sur `--color-danger-soft`, la forme exacte de la pastille du §5.1 ;
- **le budget déclare un seuil non franchi** → rendu neutre ;
- **le budget ne déclare AUCUN seuil** → rendu neutre, et il le reste à mille jours. *Un seuil
  absent ne devient jamais un seuil par défaut* (`docs/SPEC-relances.md` §2.2) : c'est déjà la règle
  de la pastille d'une card sur une étape sans seuil, et deux signaux de même forme ne peuvent pas
  suivre deux doctrines contraires.

**LA TEINTE EST PORTÉE PAR LA VALEUR, JAMAIS PAR LA CELLULE — défaut TROUVÉ EN REGARDANT LA CAPTURE
le 2026-08-29** (`CLAUDE.md` §16, `docs/captures/CRM-084/anciennete-seuil-1440.jpg`), et la règle
générale qui en sort vaut pour tout signal chromatique posé dans un tableau du §5.9. Posée sur la
cellule, la teinte peignait **toute la largeur de la colonne** — cent quinze pixels de fond rouge
derrière quatre caractères —, et la ligne entière se lisait comme une ligne en erreur, ce qu'elle
n'est pas : c'est une valeur qui est signalée, pas un enregistrement qui est fautif. Une pastille se
moule sur sa valeur. La forme retenue est donc celle de la pilule « clôturé » de la colonne d'à côté
— `inline-flex`, `rounded-full`, `px-2` —, qui vit déjà dans cette table : **deux pastilles d'un même
tableau qui ne se ressembleraient pas se liraient comme deux natures de chose.** Une assertion mesure
que la pastille est plus étroite que sa cellule, faute de quoi le défaut reviendrait sans bruit.

Les deux derniers états sont **visuellement identiques et sémantiquement distincts** ; c'est assumé,
et c'est pourquoi la teinte n'est pas la seule chose qui parle. Le **nom accessible** de la cellule
porte la distinction — « 120 jours, au delà du seuil de 30 jours fixé pour ce budget » contre
« 12 jours » —, faute de quoi le signal ne serait lisible qu'à l'œil, ce que le §8 interdit : une
information portée par la seule couleur n'existe pas pour qui ne la distingue pas.

**Pilule « clôturé »** sur les lignes dont le budget ou l'occurrence est clos — badge neutre du
§5.6, jamais `--color-danger` : un budget clos n'est pas une erreur, et sa ligne reste saisissable.

**Lecture seule.** Une ligne que l'appelant ne peut pas écrire rend son champ **désactivé et
lisible**, avec le motif sous le champ — §8. Elle n'est jamais masquée : une table qui cache des
lignes se lit comme complète alors qu'elle ne l'est pas.

**Ce que la LIVRAISON de la tranche 6b a ajouté à ce paragraphe, le 2026-08-20.** Cinq règles, dont
quatre corrigent ce que la rédaction d'avant-code supposait.

- **La barre d'onglets est rendue QUEL QUE SOIT l'état de la vue d'ensemble.** Les deux lectures
  sont indépendantes : un histogramme en erreur, ou un track sans aucun budget ouvert, retirerait
  sinon l'accès à un onglet dont les lignes existent — et l'onglet « À saisir » liste précisément
  les budgets **clôturés** que l'histogramme exclut. C'est la règle du §5.3 quinquies pour la barre
  de filtres, transposée à une navigation : un contrôle qui est la cause possible d'un vide reste
  rendu.

- **`aria-current` est posé À LA MAIN, et non par `NavLink`.** Les deux entrées partagent le même
  chemin et ne diffèrent que par leur chaîne de requête (`?onglet=saisir`, `docs/SPEC-costs.md`
  §4.0), que `NavLink` ne compare pas : il poserait l'attribut sur les **deux** entrées. C'est le
  seul endroit du produit où deux liens de navigation ne se distinguent pas par leur chemin, et
  c'est la conséquence directe du §4.0. Tout le reste du patron du §12.1 est tenu sans écart.

- **Le badge est ABSENT tant que le compte n'est pas connu**, et pas seulement à zéro. Le §5.31
  écrivait « le badge disparaît à zéro plutôt que d'afficher `0` » ; il manquait l'état
  intermédiaire — pendant la lecture, un badge « 0 » affirmerait que tout est saisi alors que rien
  n'a été lu, ce qui est la valeur par défaut trompeuse que `CLAUDE.md` §18 interdit.

- **LE FOND DE SUCCÈS NE S'ÉTEINT PAS SUR UN MINUTEUR.** Ce paragraphe écrivait « un fond
  `--color-success-soft` qui s'estompe » ; le §4.8 de la spécification, lui, écrit que la ligne
  « reste affichée, marquée *enregistré*, **jusqu'au prochain chargement de l'onglet** ». Les deux
  ne peuvent pas être vrais ensemble : une marque qui s'efface d'elle-même rend la table
  indistinguable de son état d'avant, et le minuteur qui l'effacerait serait la temporisation
  arbitraire que `CLAUDE.md` §18 proscrit. Le fond **s'installe** avec la transition de couleur du
  §3 et **demeure**, comme la mention « Enregistré » qui l'accompagne.

- **UNE LIGNE GAGNE DE LA HAUTEUR QUAND SA MENTION PARAÎT, et c'est l'écart assumé avec le §5.9.**
  Ce paragraphe pose des lignes de 44 px ; il pose aussi que les trois mentions du §5.7 ter vivent
  « sous le champ, **dans la ligne** ». Les deux ne tiennent pas ensemble dès que la mention est
  longue — « Vous ne pouvez pas modifier cette affaire. » se rend sur deux lignes, observé à la
  capture `docs/captures/CRM-086/couts-a-saisir-lecture-seule-1440.jpg`. C'est le même écart que le
  §5.21 assume pour sa liste plate, et il est pris ici pour la même raison : la mention se lit près
  du champ qu'elle concerne, et la rejeter hors de la ligne ferait chercher à quelle ligne elle
  appartient. Les 44 px restent la hauteur d'une ligne **au repos**, cellules alignées en haut.

- **LE BADGE DIT CE QU'IL COMPTE, ET L'ONGLET « Vue d'ensemble » ÉCRIT SA PORTÉE — ajouté le
  2026-08-28 par l'arbitrage d'INC-182** (`docs/SPEC-costs.md` §4.8.3). Le badge et la mention
  « n lignes sans coût réel saisi » du §4.4 comptent deux populations différentes — la première
  inclut les budgets clôturés et confond les devises, la seconde est rendue sous un histogramme qui
  exclut les uns et sépare les autres. Deux nombres différents sur un même écran se lisent comme une
  erreur de calcul tant que rien ne dit ce que chacun compte. Donc : le **nom accessible** du badge
  nomme sa population entière — « n ligne(s) en attente de leur coût réel, budgets clôturés compris,
  toutes devises confondues » —, et une phrase de portée en 13 px `--color-text-2` est rendue **sous
  la barre d'onglets**, sur le seul onglet « Vue d'ensemble », **dès que le badge paraît**. C'est la
  règle du §5.33 pour le cumul du workspace — *la portée d'un nombre est écrite à l'écran* —,
  appliquée à un compte plutôt qu'à un total. Elle n'est **pas** conditionnée à une divergence
  observée : la mesurer demanderait à l'onglet de recompter la population de l'histogramme, donc de
  tenir une seconde source pour un même nombre.

- **La tabulation traverse UNE cible par ligne, et non aucune.** Ce paragraphe écrivait que « la
  tabulation ne quitte pas la colonne de saisie tant qu'il reste des lignes » ; la colonne
  « Affaire » porte un **lien**, seule autre cible de la ligne, et l'ôter du parcours de tabulation
  le rendrait inatteignable au clavier — ce que le §8 interdit sans exception. Ce que la règle
  visait est tenu : on ne traverse pas six colonnes par ligne, et c'est `Entrée` qui porte la
  série, en menant d'un champ « Réel » au suivant sans passer par rien d'autre.

### 5.31 bis Plusieurs réels par ligne, et la case « Soldé » — `CRM-099`

Spécifiée avant code, `docs/SPEC-costs.md` §2.3 bis (décision 622). Elle complète le §5.31 sans en retirer de règle.

**Dans la table « À saisir ».** La colonne « Réel » devient trois colonnes : **« Déjà saisi »** — la somme, alignée à
droite, `--color-text-2`, au format des montants de la table (à l'euro), vide si aucun réel —, **« Un réel de plus »**
— le champ —, et **« Soldé »**. Le champ qui garde toutes les règles du
§5.31 : il s'enregistre seul, `Entrée` ajoute le réel daté du jour et mène au champ de la ligne suivante, `Échap` annule.
La **date** et le **libellé** se règlent à la demande, par un bouton icône `Pencil` (« Détails du réel ») qui ouvre deux
champs sous la ligne ; sans eux, la saisie en série reste un seul champ par ligne. Une dernière colonne porte la case
**« Soldé »** — une `checkbox` native, cible de 44 px, nom accessible « Soldé : {nature} de {affaire} ». La cocher ne
retire pas la ligne à chaud (§5.31) : elle passe sur le fond `--color-success-soft` qui s'estompe et porte « Soldé ».

**Dans la fiche d'une affaire.** Chaque ligne de coût porte, en tête de ses actions, un bouton de dépli
(`ChevronRight` / `ChevronDown`, `aria-expanded`) qui montre ses réels **SOUS la table**, comme les formulaires de la
section — un `td` étendu sur six colonnes casserait l'alignement que le §5.9 tient (règle déjà écrite dans
`BlocCoutsCard`). Le panneau montre une liste — date, libellé ou « Sans libellé » en `--color-text-2`, montant
aligné à droite —, chacun modifiable (`Pencil`) et retirable (`Trash2`, confirmation du §5.13), puis la saisie d'un réel
et la case « Soldé ». Le total de la ligne reste celui du §4.6.

**Une ligne soldée** porte la pilule neutre **« Soldé »** (§5.6) — jamais `--color-success` plein : soldée n'est pas une
réussite, c'est un état. Ses gestes d'ajout, de modification et de retrait sont **désactivés et lisibles**, avec le
motif « Ligne soldée — décochez « Soldé » pour la modifier » (§8) ; la case reste active pour qui peut écrire.

**La case « Soldé » bascule au clic**, sans attendre la réponse, et revient en arrière si la base refuse : une case
qui ne change pas sous le doigt se lit comme cassée (constaté par l'E2E : la case contrôlée par l'état serveur ne
bougeait qu'au retour de la requête). Le formulaire d'une ligne ne porte plus de champ « réel » : le réel est la
somme de ses réels.

### 5.32 Écran de détail d'un budget — `CRM-086`

Spécifié avant code, `docs/SPEC-costs.md` §4.3. Livré le 2026-08-20. L'écran réemploie
l'histogramme du §5.30 et le tableau de données du §5.9 ; les règles ci-dessous ne disent que ce
qui lui est propre.

- **Trois blocs dans cet ordre : l'identité du budget, l'histogramme, la liste de ses lignes.** On
  lit ce qu'est l'enveloppe avant de lire comment elle se dépense, et le détail ligne à ligne après
  la vue d'ensemble — le même ordre que la fiche d'affaire, dont l'en-tête précède le dossier
  (§5.3 bis).

- **L'identité est une liste de définitions (`dl`), pas un tableau** (§5.20) : devise et enveloppe
  sont des couples terme / valeur qui ne se comparent pas entre eux. Elles sont des **données
  techniques** (§2), en monospace à chiffres tabulaires. Deux colonnes à partir de `md`, empilées
  en dessous — `md` et jamais `sm`, qui est un variant inconnu que Tailwind supprime en silence
  (§11, §5.20).

- **UNE ENVELOPPE NON RENSEIGNÉE NE REND AUCUNE LIGNE**, elle ne rend pas une ligne vide. Le §2.1
  la déclare facultative, et un blanc se lirait comme une enveloppe nulle : c'est la distinction
  entre « ne se prononce pas » et « vaut zéro » que le §5.18 tient déjà pour un attribut de nœud.

- **La pilule « clôturé » emploie les jetons NEUTRES**, `--color-hover` / `--color-text-2`, jamais
  `--color-danger` — la règle du §5.31 : un budget clos n'est pas une erreur, et ses lignes restent
  lisibles et leur coût réel saisissable. Elle **nomme la conséquence** plutôt que l'état seul, sans
  quoi « clôturé » se lirait comme une fermeture de la lecture.

- **UNE PAIRE DE BARRES PAR OCCURRENCE, ET UNE OCCURRENCE MUETTE GARDE LA SIENNE, À ZÉRO.** Le §4.3
  demande « une paire par occurrence », pas « par occurrence dépensée » : qu'il ne se soit rien
  passé sur une période est une information, et la faire disparaître ferait lire le budget comme
  s'il n'avait jamais porté ce mois-là. Un budget non récurrent rend une paire unique, nommée
  « Sans occurrence ».

- **La période se rend en PRÉCISION sous le libellé de l'occurrence**, dans le champ que le §5.30
  déclare, et **composée par une clé de traduction** : les deux bornes sont facultatives et
  indépendantes (§2.2), donc trois formes existent, et « du … au … » ne se construit pas en collant
  deux dates (§10). Elle dit ce que le libellé ne garantit pas — rien n'oblige « Janvier 2026 » à
  couvrir janvier.

- **Le filtre par occurrence est un `select` du §5.7, avec une option vide en tête** qui est le
  moyen de le LEVER (§5.22). Il **n'existe que s'il y a quelque chose à filtrer** — la règle du
  §5.11 pour la barre de filtres du fil : un budget non récurrent, ou un budget récurrent sans
  occurrence, n'en rend aucun.

- **LE FILTRE RETIENT LA LISTE, JAMAIS LE GRAPHIQUE.** Masquer une paire de barres ferait perdre la
  comparaison entre occurrences, qui est l'objet même de cet écran ; la liste, elle, est ce que le
  §4.3 déclare filtrable.

- **Deux vides distincts, et aucun ne se confond avec l'autre** (§5.11) : « aucune dépense
  rattachée à ce budget » et « aucune dépense sur cette occurrence ». Les fondre ferait passer un
  filtre trop restrictif pour un budget sans histoire.

- **La liste porte CINQ colonnes, celles que la spécification énumère** — affaire, nature,
  prévisionnel, réel, auteur. Aucune colonne « occurrence » : c'est le filtre qui porte cette
  dimension, et l'histogramme juste au-dessus la donne déjà.

- **UN COÛT RÉEL NON SAISI LAISSE SA CELLULE VIDE** (§5.9) : ni tiret, ni « non renseigné », ni
  zéro. Le §2.3 pose que « nul n'est pas zéro », et un `0 €` transformerait un retard de saisie en
  dépense nulle — la principale façon dont cet écran mentirait. Le compte de ces lignes est porté
  par la mention du §4.4 sous l'histogramme, jamais par la cellule.

- **« Auteur inconnu » est un TEXTE, pas une cellule vide** — la règle du §5.16 : `created_by` est
  `on delete set null`, et un profil supprimé laisse un fait à nommer.

- **Le titre de l'affaire est un lien quand elle est adressable, et un texte sinon.** Une affaire
  dont les slugs manquent reste **listée** — la masquer retrancherait un montant du tableau —, mais
  sans lien : un lien vers une adresse incomplète mènerait à un écran que l'utilisateur croirait
  cassé (§5.10). Une **affaire archivée garde son lien** et porte sa pilule (§5.24).

- **Les cinq états du §5.8 sont traités**, et le troisième est le plus important : **budget
  introuvable** est le **même** écran pour un identifiant inconnu, pour un appelant sans droit et
  pour une adresse mal formée (`docs/SPEC-permissions-rls.md` §7). Son action de retour mène aux
  **coûts du track**, jamais à la racine : c'est de là qu'on vient, et c'est là que les autres
  budgets se trouvent.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.30 son
  histogramme, au §5.9 son tableau, au §5.6 sa pilule et au §5.5 son lien de retour.

### 5.33 Cumul des coûts du workspace — `CRM-086`

Spécifié avant code, `docs/SPEC-costs.md` §4.5. Livré le 2026-08-20. L'écran réemploie
l'histogramme du §5.30 ; les règles ci-dessous ne disent que ce qui lui est propre.

- **Une entrée transverse de la barre latérale (§4), et non une section de `/reglages`.** C'est le
  raisonnement qui a déjà placé le carnet (§5.19) et les objectifs hors des réglages : un
  histogramme de coûts n'administre rien, il porte le travail. Son icône est **`ChartColumn`, la
  même que l'entrée « Coûts » de la barre d'onglets d'un track** (§12.1) : le §9 interdit que deux
  objets **distincts** partagent une icône, et ces deux entrées désignent le **même** objet à deux
  portées différentes. Leur en donner deux ferait chercher deux choses là où il n'y en a qu'une.

- **Il ne porte pas de coquille propre**, à la différence des deux autres écrans de coûts (§5.32) :
  son titre est une clé de traduction et son contenu ne dépend d'aucun paramètre d'adresse. C'est
  exactement le critère qui range son adresse dans `ROUTES` là où les deux autres suivent le patron
  de `CHEMIN_CARD`.

- **UN GROUPE DE BARRES PAR TRACK, cumulant ses budgets ouverts** — jamais par budget, qui est la
  lecture du §5.30 à l'échelle d'un track. Un track dont deux budgets vivent dans la même devise
  rend **une** paire de barres, et la comparaison porte alors sur les tracks entre eux.

- **UN TRACK SANS BUDGET OUVERT NE REND AUCUNE BARRE, et ce n'est pas un état vide.** Une paire de
  barres vit dans l'histogramme d'une devise ; un track sans budget n'en porte aucune, et l'y placer
  demanderait d'inventer sa monnaie. L'état vide du §5.8 est réservé au cas où **aucun** track n'en
  porte.

- **CHAQUE HISTOGRAMME PORTE SON TITRE DE DEVISE — `h2` — DÈS QU'IL Y EN A PLUSIEURS, ET C'EST UN
  DÉFAUT TROUVÉ EN REGARDANT UNE CAPTURE** (`CLAUDE.md` §16, 2026-08-20). Cet écran est la
  **première** surface du produit où deux histogrammes s'empilent réellement : un track n'a en
  pratique qu'une devise, si bien que le §5.30 n'avait jamais rendu le cas. Les deux blocs se
  suivaient avec la **même** légende et les **mêmes** en-têtes de colonne, et rien à l'œil ne disait
  que le second comptait des francs — la devise ne se lisait que dans les montants, c'est-à-dire là
  où on ne la cherche pas. Le nom accessible de la région le disait déjà (§5.30), mais **un nom de
  région n'est pas rendu à l'écran**. Le titre est en revanche **absent** quand une seule devise est
  présente : le §4.5 pose que « s'il n'y en a qu'une — le cas attendu —, l'utilisateur ne voit rien
  de cette mécanique », et un titre permanent serait du bruit à chaque ouverture.

- **LA PORTÉE DU CUMUL EST ÉCRITE SOUS LES HISTOGRAMMES**, en 13 px `--color-text-2`, à la place et
  dans la graduation de la mention du §4.4, qui est de la même nature. Elle n'est **pas** un
  avertissement à franchir avant de lire : c'est une note de lecture des nombres qu'on vient de
  lire. Sa nécessité vient du §4.5 — le total est calculé **après** la RLS, donc deux profils lisent
  deux nombres différents sur les mêmes données —, et sans elle l'écart se lirait comme une erreur
  de calcul. Elle n'est **pas rendue sur l'état vide**, où il n'y a aucun nombre à qualifier.

- **L'écran ne nomme JAMAIS ce qu'il ne montre pas.** Aucune phrase ne dit « un budget vous est
  masqué », et l'état vide ne distingue pas « aucun track lisible » de « aucun budget ouvert » : les
  deux divulgueraient par la bande ce que la RLS ferme (`docs/SPEC-permissions-rls.md` §7). C'est la
  règle que le canevas d'objectifs tient déjà pour un bloc masqué (§5.29).

- **Le libellé d'un track est un LIEN vers ses coûts** (§4.0), posé dans le tableau équivalent et
  jamais sur la barre `aria-hidden` — la règle du §5.30, tenue à l'identique. Sans lui, cet écran
  serait une impasse : on y lirait qu'un track dépense sans aucun moyen d'aller voir quels budgets.
  Le nom accessible est distinct du libellé visible — « Voir les coûts du track X ».

- **L'état vide n'offre AUCUNE action**, comme celui de l'écran du track : la création d'un budget
  vit dans l'administration de l'arborescence (`docs/SPEC-costs.md` §4.1), et y renvoyer
  conditionnellement au rôle ferait calculer un droit à l'interface (`CLAUDE.md` §10).

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.30 son
  histogramme, au §12.1 son icône et au §5.8 ses états.

## 6. Interactions

- Retour visuel en moins de 100 ms sur tout clic ; transitions 150–250 ms `ease-out` ;
  `prefers-reduced-motion` respecté.
- Les actions destructives demandent une confirmation explicite nommant l'objet concerné.
- Les opérations longues (envoi d'email, import CSV, backfill) affichent une progression et
  restent interruptibles ou, à défaut, indiquent leur état réel.
- Le glisser-déposer d'une card est **optimiste**, mais un refus du backend replace la card à sa
  position d'origine et affiche la raison du refus.

## 7. Responsive

| Palier | Comportement |
|---|---|
| ≥ 1280 px | Barre latérale déployée, board multi-colonnes, détail de card en deux colonnes |
| 1024–1279 px | Barre latérale réduite aux icônes, détail de card en deux colonnes resserrées |
| 768–1023 px | Barre latérale en tiroir, détail de card empilé, inbox en pile |
| < 768 px | Navigation par tiroir, board défilable colonne par colonne avec ancrage |

Aucun contenu n'est masqué sans point d'accès. Les tableaux et les boards défilent dans leur
propre conteneur : la page ne défile jamais horizontalement.

## 8. Accessibilité

- Navigation clavier complète : la barre latérale, les onglets, les colonnes et les cards sont
  atteignables et actionnables sans souris. Le déplacement d'une card est possible au clavier
  via le menu de transitions.
- Points de repère sémantiques (`nav`, `main`, `aside`), titres hiérarchisés sans saut de niveau.
- Contrastes AA (4,5:1) vérifiés, y compris pour les badges colorés.
- Focus visible partout via `:focus-visible`.
- Cibles interactives ≥ 40 px.
- Les changements importants (card déplacée, email envoyé, erreur) sont annoncés par une région
  `aria-live` polie.
- Les états désactivés restent lisibles et expliquent pourquoi l'action est indisponible.

## 9. Icônes

- **Lucide** exclusivement, trait 2 px, 14–28 px, `aria-hidden` lorsqu'un libellé accompagne
  l'icône.
- **Aucun emoji** comme substitut d'icône dans l'application.
- Pastille d'icône : carré `--radius-md`, fond doux de la couleur de catégorie, icône à la
  couleur pleine.
- **Favicon du produit** : monogramme géométrique `P2`, carré arrondi `--color-brand`, lettre
  blanche et chiffre `--color-accent`. Sa forme tient à 16 px, sans détail décoratif ni police
  distante. Le SVG porte un titre accessible et le document HTML le référence explicitement : le
  navigateur ne doit jamais tenter un `/favicon.ico` absent ni polluer la console d'un `404`.

## 10. Internationalisation

Aucun texte visible n'est écrit en dur dans un composant : tout passe par des clés de traduction
stables. Langue par défaut : français. Les libellés métier (tracks, channels, nœuds, champs) sont
des **données**, pas des traductions. Les mises en page tolèrent des textes 40 % plus longs que
le français.

Cette règle est **exécutable** : `webapp/src/i18n/i18n.test.ts` la fait échouer. Le contrôle lit
l'**arbre syntaxique TypeScript** du composant, jamais son texte : un texte visible est un nœud
`JsxText`, une chaîne littérale rendue comme enfant de JSX, ou la valeur littérale d'un attribut
visible (`title`, `aria-label`, `placeholder`, `alt`). Une expression régulière ne sait pas faire
cette distinction, et celle qui tenait ce rôle comptait la queue d'un ternaire — `? undefined : (`
— pour un texte (INC-070, `docs/JOURNAL.md` décisions 296 et 381). **Aucune forme d'écriture n'est
donc proscrite pour accommoder le contrôle**, ce qui était la contrepartie de l'ancienne version.

**Dates et heures : le contrôle natif du navigateur, et c'est voulu (INC-131, décision 992).** Un champ de date ou de date-heure
(`input type="date"`, `input type="datetime-local"`) est le contrôle NATIF : son gabarit (« jj/mm/aaaa » ou « mm/dd/yyyy »), son
sélecteur et ses champs suivent la langue du navigateur de la personne, non celle du produit — c'est le comportement attendu
d'un contrôle natif, accessible au clavier et au lecteur d'écran sans une ligne de code. Le produit ne le remplace par aucun
composant de date maison. Les valeurs, elles, se composent et se relisent en `fr-FR` par `Intl.DateTimeFormat`, et la valeur
d'un `datetime-local` se compose des composantes LOCALES de `Date`, jamais d'un `slice` de la chaîne ISO (le fuseau). **Les
captures** du projet `manuel` sont prises avec le Chromium complet en français (`e2e/playwright.config.ts`, projet `manuel`,
`docs/SPEC-manual.md` §11.4) pour montrer « jj/mm/aaaa » ; celles des autres projets montrent le gabarit du navigateur du
harnais, et une capture qui le montre n'est pas fausse.

## 11. Implémentation

- Les jetons sont déclarés une seule fois, en variables CSS sur `:root`, et exposés à Tailwind
  par la configuration du thème. Aucun hexadécimal dans un composant.
- **Les espaces de noms de Tailwind sont remis à zéro** (`--color-*: initial`, `--spacing`,
  `--text-*`, `--radius-*`, `--shadow-*`, `--breakpoint-*`) avant d'être redéfinis dans
  `webapp/src/styles/tokens.css`. Ce n'est pas une précaution de style : sans cela, la palette et
  l'échelle par défaut restent disponibles, et rien n'empêche d'écrire `bg-red-500` ou `p-7`.
  Remises à zéro, **ces classes n'existent pas**.
- Corollaire mesuré : une classe dont le jeton n'est pas déclaré n'est **pas engendrée du tout**,
  et en silence. C'est ainsi que `min-w-0` a disparu, avec la garde qui empêche une colonne de
  flex de déborder. Un contrôle du harnais (`scripts/lib/classes-css.mjs`) vérifie donc que
  **chaque classe citée par un composant existe dans le CSS produit**.
  Il lit aussi les gabarits à interpolation (`` `mr-1.5 ${x}` ``, chaînes des interpolations comprises) et ignore les chaînes de
  comparaison (`role === 'alert'`) : INC-314 et INC-334, qui ont révélé `pl-5`, `mt-0.5` et `w-32`, absentes depuis leur écriture.
- L'échelle d'espacement comprend le **zéro** (`--spacing-0`), qui n'est pas une valeur
  d'espacement mais son absence, et sans lequel `min-w-0`, `min-h-0` et `gap-0` n'existent pas.
- Les composants du design system vivent dans `webapp/src/components/ui` et sont les seuls à
  définir des styles de base ; les composants métier les composent.
- Chaque composant partagé porte un commentaire `@spec` citant ce document et son unité de
  backlog.
- **Captures de référence** : `e2e/output/<unité>/*.jpg` et vidéos `.webm`, produites depuis
  l'application réellement exécutée et observées à chaque livraison touchant l'interface.
- **Captures versionnées** (`docs/captures/<unité>/`, `CRM-122`, `docs/SPEC-captures.md`) : elles ne
  sont recopiées que sur demande. `CAPTURES_UNITES=<unité>` pour l'unité qui livre, et qui committe
  ses captures avec son code ; `CAPTURES_RENOUVELLEMENT=1` pour la campagne de renouvellement, triée
  par `npm run captures:rapport` (une image est *changée* à partir de 0,2 % de pixels différents, le
  bruit est rendu à sa version committée), observée image par image, et committée en un seul commit
  avant chaque livraison en production. Une campagne ordinaire ne touche aucune capture versionnée.

## 12. Écarts propres au projet

### 12.1 Barre d'onglets : navigation par liens, non `tablist` — position motivée, `CRM-021`

`CRM-007` avait laissé cette barre en état vide faute de channels, en annonçant que « le patron
ARIA complet — `role="tab"`, `tabindex` glissant, flèches, `Home`, `Fin` — arrive avec les onglets
réels ». Les onglets réels sont arrivés avec `CRM-021`, et ce patron est **écarté**. L'écart cesse
donc d'être temporaire pour devenir une position motivée, ce qui n'est pas la même chose qu'un
écart refermé.

Motifs (`docs/JOURNAL.md`, décision 62) :

- un `tablist` décrit des panneaux qui s'échangent **dans la même page**, sans changer d'adresse.
  Nos onglets changent l'URL et le contenu principal ;
- les annoncer comme des onglets décrirait aux technologies d'assistance un comportement qui n'est
  pas celui du produit ;
- le `tabindex` glissant du patron `tablist` retirerait à l'utilisateur la navigation par `Tab`
  qu'un ensemble de liens lui donne naturellement.

Patron retenu : `nav` étiqueté + liste de liens, avec `aria-current="page"` sur l'onglet courant,
posé par `NavLink`. L'état actif se signale **en plus** par une bordure basse, faute de quoi
l'information reposerait sur la seule couleur (§1). Les deux états portent une bordure de même
épaisseur, pour que le texte ne se décale pas au changement d'onglet.

Lorsqu'un track n'a aucun channel, la barre affiche son état vide, comme avant.

**RÉVISION DU 2026-08-19 — `CRM-086`.** La barre ne porte plus que des channels. L'entrée « Coûts »
du §4.0 de `docs/SPEC-costs.md` désigne un écran du **track entier** ; elle emprunte le même patron
— lien, `aria-current="page"`, bordure basse de même épaisseur dans les deux états — parce que c'est
le même geste de navigation, et elle est **séparée** par un filet et par une seconde `nav` étiquetée
parce que ce n'est pas le même objet. Deux conséquences que la révision assume :

- **l'état vide de la barre ne suffit plus à décrire un track sans channel.** Il reste rendu, il
  reste vrai, et l'entrée transverse est rendue à côté de lui ;
- **la barre porte désormais deux points de repère de navigation**, chacun avec son propre nom
  accessible — « Onglets » et « Vues du track ». Un `nav` sans nom, ou deux `nav` de même nom,
  seraient indiscernables au lecteur d'écran (§8).

L'icône `ChartColumn` **accompagne** le libellé et ne le remplace pas (§9).

### 12.2 Ordre de sacrifice dans l'en-tête sous 768 px — `CRM-007`, révisé par `CRM-065`

Sous le palier `md`, l'en-tête abandonne d'abord le **nom du produit** et le **contexte
d'espace de travail**, jamais le **titre de la route**. Motif : les deux premiers sont portés
ailleurs — barre latérale, onglet du navigateur —, le titre de la route ne se déduit de rien.
Défaut réellement observé sur une capture avant correction : à 390 px, le titre disparaissait au
profit du contexte, contre le §7 (« aucun contenu n'est masqué sans point d'accès »).

**RÉVISION DU 2026-08-27 — `CRM-065`. LE NOM DU PRODUIT CÈDE DÉSORMAIS SOUS `lg`, ET NON SOUS
`md`.** L'ordre de sacrifice est **inchangé** ; seul son **seuil** descend d'un palier, et c'est une
mesure qui l'impose — établie par **comparaison à la ligne de base** (`docs/CloudWorker.md` §2.4),
la capture `docs/captures/CRM-076/workflows-md-900.jpg` du commit d'avant la livraison :

| État | Ce que l'en-tête rend à 900 px |
|---|---|
| avant `CRM-065` | `P2Enjoy CRM / ` **Éditeur de workflows** |
| avec la commande de recherche, seuil `md` | `P2Enjoy CRM / ` **Éditeur de wor…** |
| avec la commande de recherche, seuil `lg` | **Éditeur de workflows** |

**La cause n'est pas le CHAMP — il n'apparaît qu'à partir de `lg` (§5.46) — c'est la COMMANDE À
ICÔNE**, quarante pixels de plus sur une ligne qui n'en avait plus. Le nom du produit est `shrink-0`
et ne cède pas : c'est donc le titre qui paie. C'est exactement le défaut que ce paragraphe avait
déjà mesuré à 390 px avant `CRM-007`, reparu un palier plus haut par l'arrivée d'un nouvel occupant
de la ligne.

La règle générale qui en sort, et qui vaut au-delà de cet en-tête : **un élément `shrink-0` posé
dans une ligne partagée déplace le manque de place sur ses voisins élastiques**, et le seuil auquel
il doit céder se recalcule à chaque nouvel occupant de la ligne.

**RÉVISION DU 2026-10-23 — `CRM-110` (décision 636). LE NOM DU PRODUIT QUITTE L'EN-TÊTE, LE WORKSPACE OUVRE LE
FIL.** Le fil d'Ariane porte désormais le workspace et les ancêtres de l'objet ouvert (§5.62), et le contexte d'espace
isolé en fin de ligne est retiré : il ne reste plus ni nom de produit ni contexte à sacrifier. **Sous `lg`, le fil
prend sa propre ligne**, sous les commandes de l'en-tête (décision 641) ; **sous `md`**, tous les ancêtres sauf le
parent immédiat passent dans le repli « … ». **Le titre de la route ne cède toujours jamais**, et chaque niveau masqué
garde un point d'accès, le repli (§7).

**RÉVISION DU 2026-10-24 — INC-293, option (b) du responsable (décision 679). ENTRE `lg` ET `xl`, LE NOM DE LA SESSION
CÈDE.** À 1152 px, la ligne unique porte le fil, le champ de recherche, la cloche, l'avatar, le nom et « Se déconnecter » :
le titre long d'une affaire n'y recevait plus que 105 px, sous le seuil de lisibilité de 120 px que la preuve mesure.
Le nom de la personne connectée passe donc en `sr-only` de `lg` à `xl` (§12.3 : masqué, jamais retiré). L'avatar reste,
et l'adresse reste en infobulle, posée désormais sur l'identité entière. À partir de `xl`, le nom est rendu ; sous `lg`,
le fil a sa propre ligne et le nom reste. **Écarté** : abaisser le seuil de la preuve, qui aurait accepté un titre
illisible. C'est la règle de ce paragraphe, appliquée à un nouvel occupant : quand la ligne manque de place, l'occupant
qui cède est un de ceux que l'écran porte ailleurs — ici l'avatar, et l'adresse en infobulle.

**RÉVISION DU 2026-11-01 — INC-332. SOUS `md` AUSSI, LE NOM DE LA SESSION CÈDE.** L'icône « Aide » (`CRM-117`, §5.69)
a rejoint la ligne de commandes. À 390 px, celle-ci demandait alors 416 px pour 358, et l'aide, la cloche et l'identité
passaient sur une deuxième ligne, contre la décision 641 (une seule ligne de commandes, le fil dessous). Même règle,
même occupant : le nom passe en `sr-only` sous `md` (§12.3), l'avatar reste et l'adresse reste en infobulle. Le nom
n'est donc rendu que de `md` à `lg`, puis à partir de `xl`. La preuve du palier 390 mesure désormais la ligne, et plus
seulement le titre.

### 12.3 Libellés masqués visuellement, jamais retirés — `CRM-007`

Au palier « colonne d'icônes » (1024–1279 px) et lorsque la barre est repliée, les libellés de
navigation passent en `sr-only` au lieu d'être supprimés : réduire l'affichage ne doit pas réduire
l'information annoncée aux technologies d'assistance.

### 12.4 Pilules de track non cliquables — écart **refermé** par `CRM-021`

La barre latérale listait les tracks (§4) en éléments de liste, non en liens : « un track s'ouvre
sur ses channels, livrés par `CRM-021` : une pilule menant à une route vide serait une commande
morte […] Le lien arrivera avec la destination. »

La destination est arrivée. Chaque pilule est désormais un `NavLink` vers `/tracks/:slug`, qui
conserve son icône, sa couleur douce et son libellé (§5.5 bis). L'état actif **s'ajoute** à la
couleur du track — un anneau `--color-brand` — et ne la remplace pas : la couleur est une donnée,
et l'écraser ferait perdre au track actif ce qui l'identifie. `aria-current="page"` porte
l'information indépendamment du visuel.

### 12.5 Données réelles et réponses substituées — `CRM-020`, révisé par `CRM-009`

Sans session, les politiques RLS ne consentent aucune ligne et les captures anonymes montrent
l'état vide réel du backend. Depuis la livraison du parcours `CRM-009`, un membre peut se
connecter et les preuves de jonction exercent les données et écritures réelles sans substitution.

Une réponse réseau substituée reste admise pour isoler un état rare, une donnée longue ou un refus
précis. Elle doit être nommée et ne remplace jamais le parcours connecté correspondant. Injecter
directement un état interne reste interdit.

### 12.5 Texte des pilules de donnée : déclinaison assombrie, non couleur pleine — `CRM-020`, 2026-08-04

Le §5.6 demandait « texte à la couleur pleine » sur un fond de la même couleur à 10–22 %. Le §8
exige un contraste AA de 4,5:1 « y compris pour les badges colorés ». **Mesuré**, les deux règles
sont incompatibles pour trois jetons sur cinq :

| Jeton | Texte plein sur son fond doux | Contraste | §8 |
|---|---|---|---|
| `brand` | `#23468C` sur `#E9ECF4` | 7,64:1 | conforme |
| `success` | `#238C33` sur `#E9F4EB` | 3,82:1 | **échec** |
| `accent` | `#D9CF4A` sur `#F7F4D7` | 1,45:1 | **échec** |
| `danger` | `#F24141` sur `#FEECEC` | 3,29:1 | **échec** |
| `neutral` | `#4B5563` sur `#F3F4F6` | 6,87:1 | conforme |

**Comment les trois ont été trouvés, et pourquoi pas en même temps.** `accent`, à 1,45:1, est
illisible : il a sauté aux yeux sur une capture et a d'abord été corrigé seul, par un repli sur
l'encre. `success` et `danger` sont **lisibles sans être conformes** — ils ne se voient pas, ils se
mesurent. Ils ont survécu parce que la conformité AA était *déclarée* et non *mesurée* : aucune
preuve du dépôt ne calculait un contraste.

**Écart retenu :** le texte d'une pilule de donnée emploie `--color-*-on-soft`, le jeton conservant
sa teinte mais assombri jusqu'à tenir les 4,5:1 — 7,64 / 4,85 / 4,72 / 4,67. Une seule règle pour
les quatre jetons chromatiques, plutôt qu'un repli sur l'encre pour l'un et la couleur pleine pour
les autres : le tableau devra s'étendre aux badges, et une exception s'y propagerait mal.
`neutral` est inchangé — il emploie les neutres existants et tient déjà 6,87:1.

**La conformité est désormais mesurée, pas déclarée.** `e2e/ui/tracks.spec.ts` calcule le contraste
à partir des couleurs **réellement rendues**, en les peignant sur un canevas d'un pixel : lire
`getComputedStyle` serait faux, Chromium rendant les `color-mix` avec des canaux de 0 à 1 et les
couleurs littérales en octets. Les cinq jetons y sont exercés, y compris `danger` et `neutral` que
le seed n'emploie pas — un jeton que rien ne rend n'est jamais mesuré.

**Portée :** limitée aux pilules de track tant qu'INC-028 n'est pas tranchée. Les badges, liserés
de card et compteurs de colonne rencontreront la même contradiction et ne sont **pas** modifiés ici.

### 12.6 Le débordement horizontal doit être **signalé**, pas seulement possible — `CRM-021`, 2026-08-04

Le §4 demande que les onglets débordent « défilable, jamais tronqué **sans indication** ». Le §7
demande que « la page ne défile jamais horizontalement ». Les deux étaient satisfaites, et l'écran
était pourtant fautif : à 390 px, la barre d'onglets défilait bien dans son conteneur, mais le
dernier libellé était **coupé net au bord**, sans que rien ne signale qu'il y avait plus à voir.

Défaut trouvé **en regardant une capture**, pas en lisant un test : les deux règles étant vérifiées
séparément, aucune assertion ne pouvait l'attraper.

**Règle ajoutée :** tout conteneur en `overflow-x: auto` porte la classe `.indique-debordement-x`,
définie une seule fois dans `webapp/src/styles/app.css`. Elle emploie la technique des « ombres de
défilement » en CSS pur : deux dégradés attachés au **contenu** (`background-attachment: local`)
recouvrent deux dégradés attachés au **conteneur** (`scroll`). L'indication n'apparaît donc que
lorsqu'il y a réellement quelque chose de plus à voir, de ce côté-là — ce qu'un dégradé permanent
ne saurait pas faire, et sans écouter aucun événement `scroll` ou `resize`.

Les quatre dégradés partent des jetons `--color-bg` et `--color-border` : aucune valeur
hexadécimale n'entre dans un composant (§11).

**Portée :** la barre d'onglets, le board depuis `CRM-041`, **et la vue liste depuis `CRM-042`** —
les trois portent la même classe, comme cette entrée l'annonçait les deux fois. Le board y ajoute
`scroll-snap`, l'ancrage colonne par colonne que le §7 demande sous 768 px ; le tableau de la vue
liste ne l'ajoute pas, faute de colonne sur laquelle s'ancrer (§5.9).

### 12.7 Les valeurs des jetons LUES dans `tokens.css` pour le cadre d'un courrier — `CRM-140`, 2026-11-11

Le document du cadre du §5.100 a une **origine opaque**, voulue par la décision 918 : il ne lit ni le CSS ni les variables
de l'application, et sa feuille de base doit donc porter des **valeurs**. Les recopier dans le module ferait entrer de
l'hexadécimal hors du fichier des jetons, ce que le §11 interdit et que `i18n.test.ts` refuse. Le module **lit donc les
six jetons** (`--color-surface`, `--color-text`, `--color-text-2`, `--color-border`, `--font-sans`, `--radius-sm`) **dans
la source de `webapp/src/styles/tokens.css`**, embarquée au build par l'import `?raw` de Vite (`lireJetons`,
`webapp/src/lib/corps-html.ts`).
- Aucun jeton n'est dupliqué, et rien ne peut dériver.
- Un jeton absent est une faute dite, jamais un cadre sans couleur.
- Vitest traite cette seule feuille (`vitest.config.ts`, `css.include`), pour que la preuve lise ce que le build embarque.

Tout écart futur est consigné ici avec sa justification et sa date.

### 5.23 Formulaire de création d'un contact — `CRM-060`

Le geste de création du carnet (`docs/SPEC-contacts.md` §14). Il **hérite du §5.21** — le bloc des
contacts d'une affaire — plutôt que d'inventer une forme : mêmes règles, même motif.

- **Dans le FLUX du document, jamais une modale**, entre le titre et le tableau. Une modale
  recouvrirait la liste que l'on vient de lire, or **cette liste est précisément ce qui dit si le
  contact existe déjà**.
- **Replié par défaut.** Le carnet est d'abord une surface de lecture ; un formulaire toujours
  déplié pousserait le tableau sous la ligne de flottaison à chaque visite.
- **Le focus entre** sur le premier champ à l'ouverture, et **revient** à la commande d'ouverture à
  la fermeture (§8).
- **Aucune commande éteinte d'avance selon le rôle** : la lectrice voit le geste, envoie, et reçoit
  le refus **traduit**. Une commande grisée ferait passer une décision de la base pour une décision
  d'écran.
- **Un refus n'efface jamais la saisie**, et son message vit **sous** le formulaire, près de ce qui
  l'a causé (§5.13).
- **Le sélecteur d'organisation suit les états du §13.5** — cas h et i : liste illisible → contrôle
  désactivé avec action de reprise ; liste vide → option vide seule, mention **sans** action, aucune
  surface ne créant d'organisation.
- **L'état vide du carnet offre désormais ce geste**, et c'est une **révision par livraison** de la
  règle du §5.19 : « l'état vide n'offre aucune action » tenait tant qu'aucun geste de création
  n'existait. Un carnet vide est précisément celui où l'on veut ajouter un contact.

### 5.24 Fiche de contact — `CRM-060`

Surface de **détail** atteinte depuis le carnet (§5.19) et depuis la fiche d'organisation (§5.20),
jamais depuis la barre latérale : le carnet est la liste qui la peuple. Ce que l'écran lit est
spécifié par `docs/SPEC-contacts.md` §15 ; les règles ci-dessous ne disent que de quoi il a l'air.

- **Deux zones, et le patron du §5.20 tenu à l'identique.** Ce qui caractérise le contact —
  fonction, organisation, email, téléphone — est une **liste de définitions** (`<dl>`) à deux
  colonnes à partir de `md`, empilée en dessous. Ses affaires sont des lignes homogènes et
  reprennent le **tableau du §5.9**, à **trois** colonnes : affaire, rôle dans l'affaire, état.

  **Trois colonnes et non cinq** : le track et le channel d'une affaire sont dans son **adresse**,
  et les poser en colonnes remplirait la ligne d'une information que le clic donne déjà.

  Le palier est `md`, jamais `sm` — même motif qu'au §5.20 : `sm` est un variant inconnu que
  Tailwind supprime sans rien signaler (§11, §12.5).

- **Le nom du contact est le titre de la route** : une **donnée**, portée par `titreRoute` de la
  coquille et non par une clé de traduction (§10), avec une clé de repli pendant le chargement.

- **`email` et `phone` sont des données techniques** (§2) : monospace. **`role_title` n'en est
  pas une** — c'est un intitulé de fonction, du texte ordinaire, et le rendre en monospace lui
  donnerait l'apparence d'un identifiant. Une valeur absente laisse la valeur **vide** — ni tiret,
  ni « non renseigné » —, la règle du §5.9.

- **Deux liens, et leurs deux règles.** L'**organisation** mène à sa fiche (§5.20), et reste
  **vide et sans lien** quand le contact n'en a aucune. Le **titre d'une affaire** mène à cette
  affaire ; il est toujours un lien, l'adresse étant construite dans la même lecture.

- **Une affaire archivée porte une pilule « Archivée »** (§5.6), précédée d'une icône afin que
  l'information ne repose jamais sur la seule couleur, et **reste atteignable** : une affaire
  archivée est une affaire réelle, et l'historique d'un contact est ce que cette page sert. Une
  affaire **à la corbeille** n'est pas listée du tout — la corbeille (§5.16) est la surface qui en
  répond.

- **Cinq états, tous traités** (§5.8). Squelettes pendant la lecture ; erreur avec reprise qui
  relit réellement ; **contact introuvable**, qui porte un retour vers le carnet et qui est le
  **même** écran pour un identifiant inconnu, pour un appelant sans droit et pour une adresse mal
  formée (`docs/SPEC-permissions-rls.md` §7) ; **zone des affaires vide** — sans action, cette
  surface ne livrant aucun geste.

  **La zone vide est AUSSI l'écran d'un lecteur restreint**, et c'est délibéré : les droits fins de
  `cards` retirent les affaires que l'appelant ne peut pas lire, et l'écran n'a donc aucun refus à
  mettre en scène (§5.8, `docs/SPEC-contacts.md` §15.4).

- **Le conteneur du tableau porte `.indique-debordement-x`** (§12.6), comme le §5.19 et le §5.20.

- **RÈGLE RÉVISÉE PAR LIVRAISON, 2026-08-19.** Cette surface ne livrait « aucun geste », et son
  état vide n'offrait donc aucune action. La sous-tranche 4g livre le geste de **modification**
  (§5.25) : la fiche porte désormais une commande, posée avant les deux zones. Ce qui reste vrai,
  et qui est ce que la règle visait, est plus étroit : **l'état vide de la zone des affaires
  n'offre toujours aucune action**, aucun rattachement n'étant livré depuis cette page.

  > **RÉVISION SUIVANTE, 2026-08-19** (`docs/SPEC-contacts.md` §17.6). La condition que la phrase
  > ci-dessus avait resserrée **tombe à son tour, par livraison** : la sous-tranche 4h pose le geste
  > de **rattachement** dans la zone des affaires (§5.26), et **son état vide garde donc ce geste**
  > — c'est lui qui le comble, la règle du §5.13 pour l'état vide d'une surface qui agit, déjà tenue
  > par le §5.21 et par le §5.23. Ce qui reste vrai est plus étroit encore, et c'est le seul énoncé
  > que 4h ne révise pas : **aucun détachement n'est livré depuis cette page** (§17.8), et une
  > ligne du tableau ne porte donc toujours aucune commande.
  >
  > > **RÉVISION FINALE, 2026-08-19** (`docs/SPEC-contacts.md` §18.4). Le dernier énoncé **tombe à
  > > son tour, par livraison** : la sous-tranche 4i pose une **quatrième colonne** au tableau, et
  > > **chaque ligne porte désormais sa commande de détachement** (§5.27). Le tableau du §5.24 se
  > > lit donc à **quatre** colonnes — affaire, rôle, état, commandes —, et le motif des « trois
  > > colonnes et non cinq » est **inchangé** : il visait les colonnes de **donnée**, le track et le
  > > channel restant dans l'adresse. Ce qui reste vrai, et que 4i ne révise pas : **l'état vide de
  > > la zone des affaires ne gagne aucune commande de détachement** — un tableau sans ligne n'en a
  > > aucune à porter —, et il garde le seul geste de rattachement du §5.26.
  > >
  > > > **RÉVISION DU 2026-08-19 — sous-tranche 4j** (`docs/SPEC-contacts.md` §19.4). La quatrième
  > > > colonne porte désormais **DEUX** commandes par ligne — « Modifier le rôle », puis
  > > > « Détacher » (§5.28) —, et son en-tête, déjà au pluriel, ne change pas. Le **nombre de
  > > > colonnes ne bouge pas** : le tableau se lit toujours à quatre, et le motif des « trois
  > > > colonnes et non cinq » reste inchangé, puisqu'il visait les colonnes de **donnée**. La
  > > > **cellule du rôle devient modifiable en place**, ce qu'elle n'était pas. Ce qui reste vrai,
  > > > et que 4j ne révise pas : **l'état vide de la zone des affaires ne gagne aucune commande** —
  > > > un tableau sans ligne n'a aucun rôle à modifier —, et il garde le seul geste de rattachement
  > > > du §5.26.

### 5.25 Formulaire de modification d'un contact — `CRM-060`

Le geste d'édition de la fiche de contact (`docs/SPEC-contacts.md` §16). Il **hérite du §5.23** —
le formulaire de création — plutôt que d'inventer une forme : mêmes champs, mêmes règles, même
motif. Ce qui suit ne dit que ce qui lui est propre.

- **Dans le FLUX du document, jamais une modale**, entre le titre de la route et la zone des
  caractéristiques. Le motif est celui du §5.23, transposé : **ce que la fiche affiche est
  précisément ce que l'on vient corriger**, et une modale le recouvrirait. Les deux zones de
  lecture restent rendues **sous** le formulaire.
- **Replié par défaut**, et **la commande et le formulaire s'excluent** : ouvrir remplace le
  bouton, refermer le remonte.
- **Les champs sont PRÉREMPLIS** des valeurs courantes. Une colonne nulle donne un champ **vide**,
  jamais le texte « null » : c'est la règle du §5.9 appliquée à la saisie.
- **Le focus entre** sur le champ du nom, et **revient** à la commande d'ouverture à la fermeture
  (§8). Ce retour est **différé d'un tour de rendu** : la commande étant démontée pendant que le
  formulaire est ouvert, l'appeler depuis le gestionnaire de fermeture viserait une référence nulle
  et laisserait le focus sur le document. C'est le défaut trouvé au carnet le 2026-08-19, et le
  remède que `BlocContactsCard` porte déjà — un drapeau, puis un effet. **Aucune temporisation.**
- **Aucune commande éteinte d'avance selon le rôle**, comme au §5.23.
- **UN REFUS SILENCIEUX DOIT ÊTRE DIT, et c'est la règle propre à cette surface.** À la création,
  un refus d'autorisation est un `403` explicite. À la modification, la clause `USING` de la
  politique rend la ligne invisible à l'écriture : le serveur rend « aucune ligne modifiée », sans
  erreur. Le formulaire **reste ouvert**, la saisie est **conservée**, et un message le dit — il
  n'affirme ni le refus ni la disparition, les deux étant indistinguables, et il invite à recharger
  la fiche. **Refermer le formulaire sur un tel silence ferait croire à une modification qui n'a
  pas eu lieu**, et c'est précisément ce que cette règle interdit.
- **La fiche s'actualise sans relire**, et le **titre de la route suit le nouveau nom** — il est une
  donnée (§5.24). La **zone des affaires n'est pas touchée** : aucun champ de ce formulaire n'entre
  dans un rattachement.
- **Aucune commande de suppression**, et l'absence est **assumée** : le cycle de vie d'un contact
  dépend d'un arbitrage ouvert (`docs/SPEC-contacts.md` §6, point 4). Une commande morte serait
  pire que l'absence.

### 5.26 Rattachement d'une affaire depuis la fiche d'un contact — `CRM-060`

Le geste de rattachement de la fiche de contact (`docs/SPEC-contacts.md` §17). Il **hérite du
§5.21** — le bloc des contacts d'une affaire, qui livre le même geste dans l'autre sens — plutôt que
d'inventer une forme : mêmes règles, mêmes vides, même motif. Ce qui suit ne dit que ce qui lui est
propre.

- **Il vit DANS la zone des affaires, sous son titre et au-dessus du tableau**, et non en tête de
  fiche à côté de la commande de modification (§5.25). Un geste se pose près de ce qu'il change :
  « Modifier » touche les caractéristiques et le titre de la route, celui-ci ne touche que la zone
  des affaires. Deux commandes voisines agissant sur des objets différents ne diraient pas laquelle
  fait quoi.

- **Dans le FLUX du document, jamais une modale** (§5.13, §5.21, §5.23, §5.25). Le motif propre à
  cette surface : **le tableau des affaires est ce qui dit à quelles affaires le contact est déjà
  rattaché**, et une modale recouvrirait la réponse à la question que l'on se pose en ouvrant le
  geste.

- **Replié par défaut**, la commande et le formulaire s'**excluent**, et le **retour du focus est
  différé d'un tour de rendu** — les trois règles du §5.25, tenues sans changement et pour le motif
  exact qu'il écrit : la commande est démontée pendant que le formulaire est ouvert. **Aucune
  temporisation.**

- **Le sélecteur n'offre que les affaires non encore rattachées à ce contact** — refus d'une
  commande vouée au `409`, la règle du §5.21 et non une garde de droit. Le refus reste **traduit** :
  deux utilisateurs peuvent agir à la même seconde.

- **UNE AFFAIRE ARCHIVÉE EST OFFERTE, ET SON OPTION LE DIT EN TOUTES LETTRES.** MESURÉ : la base
  **accepte** ce rattachement (§17.3). Le §5.24 a déjà tranché dans le même sens pour la lecture —
  « une affaire archivée est une affaire réelle, et l'historique d'un contact est ce que cette page
  sert ». La mention est un **texte dans le libellé de l'option**, jamais une teinte ni une icône :
  une `option` native n'en porte pas, et le §1 interdit qu'une couleur porte seule une information.
  C'est le seul endroit du produit où l'état d'archivage se dit par un mot au lieu de la pilule du
  §5.6, et l'écart tient à l'élément, pas au style.

- **UNE AFFAIRE À LA CORBEILLE N'EST PAS OFFERTE, ET LA BASE N'Y EST POUR RIEN.** MESURÉ : elle
  **accepte** ce rattachement aussi. Mais la fiche ne liste jamais une affaire à la corbeille
  (§5.24) : le rattachement serait **invisible immédiatement après sa création**, l'utilisateur
  agirait et la liste ne bougerait pas. Une commande dont le résultat est indiscernable d'une panne
  est une commande morte (§5.10).

- **Aucune commande n'est éteinte d'avance selon le rôle** (§5.21, §5.23, §5.25) : la lectrice voit
  le geste, envoie, et reçoit un refus **explicite** — ici un vrai `403`, et non le silence de la
  modification (§5.25). **Aucune mention « sans effet » n'a donc d'objet sur cette surface**, et en
  écrire une décrirait une issue que la base ne produit pas.

- **Un refus n'efface pas la saisie** et le formulaire **reste ouvert** (§5.7 ter).

- **La zone des affaires est relue après un succès, jamais complétée localement** (§5.21) : la
  relecture rapporte l'état d'archivage et l'adresse de l'affaire ajoutée, que le sélecteur ne
  connaissait pas. **La zone des caractéristiques et le titre de la route ne bougent pas** — c'est
  la règle du §5.25 retournée, aucun champ de ce formulaire n'entrant dans les caractéristiques.

- **Les trois vides du §5.21, transposés** : « aucune affaire rattachée » **garde son geste**,
  « toutes les affaires lisibles sont déjà rattachées » n'affiche **aucun sélecteur vide**, et
  « aucune affaire lisible » n'offre **aucune action**.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le geste emprunte au §5.21 son icône
  `Link2` et au §5.7 ses contrôles.

### 5.27 Détachement d'une affaire depuis la fiche d'un contact — `CRM-060`

Le geste de détachement de la fiche de contact (`docs/SPEC-contacts.md` §18). Il **hérite du
§5.21** — le même geste dans l'autre sens, sur la fiche de l'affaire — plutôt que d'inventer une
forme. Ce qui suit ne dit que ce qui lui est propre, et l'essentiel de ce qui lui est propre tient
à **l'élément qui le porte** : là-bas une liste plate, ici un **tableau** (§5.9).

- **UNE COMMANDE PAR LIGNE, DANS UNE QUATRIÈME COLONNE.** Le tableau du §5.24 en portait trois —
  affaire, rôle, état ; il en porte quatre. L'en-tête de la colonne des commandes est un
  **libellé lisible**, jamais une cellule vide : un en-tête vide laisse la colonne sans nom pour
  qui navigue au lecteur d'écran (§8).

- **LA CONFIRMATION OCCUPE UNE LIGNE À ELLE, SUR TOUTE LA LARGEUR**, immédiatement sous la ligne
  qu'elle concerne. C'est la règle propre à cette surface, et les deux autres emplacements sont
  écartés pour une raison mesurable :

  - **dans la cellule de la commande** : les cellules du §5.24 sont bornées (`max-w-[32ch]`,
    `truncate`), et une confirmation qui **nomme l'affaire** y serait **tronquée**. La règle du §6
    serait tenue dans le balisage et perdue à l'écran ;
  - **sous le tableau** : rien ne relierait la confirmation à **sa** ligne, sur un tableau qui en
    porte plusieurs. Le §5.21 n'a pas ce problème, sa liste plate imbriquant la confirmation dans
    l'élément de liste.

  La ligne en `colSpan` est le seul emplacement à la fois **dans le flux** (§5.13), **adjacent** à
  la ligne concernée, et **assez large** pour nommer l'objet.

- **LA COMMANDE NE SE CACHE PAS PENDANT SA CONFIRMATION**, à la différence du §5.21 où les deux
  s'excluent dans le même élément. Ici elles vivent sur **deux lignes distinctes** : retirer la
  commande ferait sauter la hauteur de la ligne du dessus au moment précis où l'on demande de lire.
  Elle est **désactivée** tant que sa confirmation est ouverte — il n'y a rien à rouvrir. Ce n'est
  pas une garde de droit, c'est une commande sans objet, au même titre que la commande d'envoi du
  §5.26 sans affaire choisie.

- **UNE SEULE CONFIRMATION À TOUT INSTANT.** Ouvrir celle d'une autre ligne ferme la précédente :
  deux questions destructrices simultanées ne diraient pas à laquelle on répond.

- **LE FOCUS REVIENT À LA COMMANDE DE SA LIGNE, ET CE RETOUR N'EST PAS DIFFÉRÉ.** C'est l'écart
  avec le §5.25 et le §5.26, et il est écrit pour qu'on ne recopie pas un remède sans son motif :
  là-bas la commande est **démontée** pendant que le formulaire est ouvert, et sa référence vaut
  `null` ; ici elle reste montée, seulement désactivée. **Aucune temporisation** (`CLAUDE.md` §18).

- **LA CONFIRMATION NOMME L'AFFAIRE, ET NON LE CONTACT** (§6). C'est le §5.21 **retourné** : là-bas
  le contact variait et l'affaire était le décor ; ici le contact est le décor — on lit sa fiche —
  et l'affaire varie. Elle dit aussi que **le rôle part avec le rattachement** : c'est la seule
  donnée que le geste détruit sans reprise. Bouton d'action **destructif** (§5.3), « Annuler »
  secondaire.

- **TOUTES LES LIGNES PORTENT LA MÊME COMMANDE, Y COMPRIS CELLE D'UNE AFFAIRE ARCHIVÉE.** MESURÉ :
  la base **accepte** ce détachement — `app.can_write_card` dérive du channel et ne lit ni
  `archived_at` ni `deleted_at`. Rien à l'écran ne distingue ces lignes, hors la pilule que le §5.24
  y pose déjà.

- **AUCUNE COMMANDE N'EST ÉTEINTE D'AVANCE SELON LE RÔLE** (§5.21, §5.23, §5.25, §5.26, sans
  exception). MESURÉ, et c'est le pendant de la mesure qui a décidé le §5.26 : **la lectrice
  RÉUSSIT** ce détachement sur une affaire et reçoit le silence sur une autre, toutes deux
  lisibles par elle. L'écran qui grisrait « parce que l'utilisateur est lecteur » se **tromperait**.

- **TROIS ISSUES, ET LA TROISIÈME DOIT ÊTRE DITE** — c'est la règle du §5.25, retrouvée ici pour la
  même cause structurelle. Une **suppression** est filtrée par la clause `USING`, qui rend la ligne
  invisible à l'écriture : le serveur rend « aucune ligne retirée », **sans erreur**. L'écran le dit
  — « aucun rattachement n'a été retiré » —, n'affirme **ni** le refus **ni** la disparition, les
  deux étant indistinguables, et **relit**. Faire disparaître la ligne sur ce silence annoncerait un
  détachement qui n'a pas eu lieu.

- **LE MESSAGE DU GESTE SE LIT SOUS LE TABLEAU**, `role="alert"`, jamais en tête d'écran (§5.13,
  §5.16) — la place que le §5.21 lui donne déjà. Il **survit à la relecture**.

- **LA ZONE DES AFFAIRES EST RELUE DANS LES TROIS ISSUES**, jamais amputée localement (§5.21) : un
  retrait optimiste contredirait l'ordre du serveur le temps d'un rendu, et sur l'issue « sans
  effet » il **effacerait une ligne que la base a gardée**. La zone des caractéristiques et le titre
  de la route ne bougent pas (§5.26, règle tenue à l'identique).

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le geste emprunte au §5.21 son icône
  `Unlink` et sa teinte de danger.

- **LA CONFIRMATION RESTE LISIBLE QUAND LE TABLEAU DÉFILE, ET C'EST UN DÉFAUT TROUVÉ PAR LA
  VÉRIFICATION VISUELLE** (`CLAUDE.md` §16), à 390 px, le 2026-08-19. Le tableau du §5.24 vit dans
  un conteneur `.indique-debordement-x` (§12.6) ; à quatre colonnes, il défile sous 390 px, et
  activer la commande y pousse le défilement vers la droite pour amener le bouton dans le champ. La
  ligne de confirmation, qui appartient au même conteneur, se retrouvait **amputée sur sa gauche** :
  la question nommant l'affaire — précisément ce que le §6 exige de lire **avant** un geste
  destructeur — sortait de l'écran.

  Le bloc de confirmation est donc **épinglé au bord visible du conteneur** (`sticky` à gauche) et
  **borné à la largeur de la fenêtre**. Sur un écran large, la largeur de la cellule est inférieure
  à cette borne, qui ne s'applique pas : le rendu ci-dessus est **inchangé** là où il était déjà
  correct. Ce n'est pas un contournement du débordement — le tableau défile toujours, et c'est son
  contrat —, c'est la reconnaissance que ce bloc porte de la **prose** et non une donnée tabulaire.
  La règle vaut pour **toute** confirmation posée dans une ligne de tableau défilant.

### 5.28 Modification du rôle d'un rattachement, depuis la fiche d'un contact — `CRM-060`

Le geste de correction du rôle sur la fiche de contact (`docs/SPEC-contacts.md` §19). Il **hérite du
§5.27** — le geste voisin, dans la même colonne et sur la même forme de ligne — et du **§5.25**, dont
il reprend le traitement du refus silencieux. Ce qui suit ne dit que ce qui lui est propre.

- **UNE SECONDE COMMANDE DANS LA QUATRIÈME COLONNE, ET L'ORDRE COMPTE : « Modifier le rôle », puis
  « Détacher ».** Le geste qui **corrige** précède le geste qui **retire**, comme la colonne gauche
  de la fiche d'affaire place « Modifier » avant le bloc de corbeille (§5.3, §5.3 ter). Un geste
  destructeur ne se pose jamais en premier sous le pointeur. Icône `PencilLine` — celle de la famille
  « Champs » du fil (§5.11) et de la commande « Modifier » de l'en-tête d'affaire —, taille compacte
  comme sa voisine.

- **LA COLONNE DES COMMANDES NE SE REPLIE PAS, ET C'EST UN DÉFAUT TROUVÉ PAR LA VÉRIFICATION
  VISUELLE** (`CLAUDE.md` §16), à 390 px, le 2026-08-19. Écrites d'abord en `flex-wrap`, les deux
  commandes passaient l'une sous l'autre et la **ligne gagnait de la hauteur** — l'écart que le §5.21
  assume pour sa **liste plate**, et qui ne se transporte pas ici : le §5.9 pose qu'une ligne de
  tableau vaut `--size-target`, et la réponse d'un tableau au manque de place est de **défiler dans
  son conteneur** (§7, §12.6), ce que celui-ci fait déjà. `white-space: nowrap` est posé sur la
  **cellule** et non sur chaque bouton, la propriété étant héritée : sans lui, « Modifier le rôle »
  se coupait en deux lignes **à l'intérieur de son propre bouton**, et la ligne grandissait quand
  même. La règle vaut pour **toute** colonne de commandes d'un tableau.

- **LE FORMULAIRE OCCUPE UNE LIGNE À LUI, comme la confirmation du §5.27**, et pour ses motifs
  exacts — la cellule bornée à `32ch` et tronquée ne peut pas le porter, et sous le tableau rien ne
  le relierait à **sa** ligne. Il est **épinglé au bord visible du conteneur** et borné à la largeur
  de la fenêtre, la règle que le §5.27 a posée pour tout bloc placé dans une ligne de tableau
  défilant.

- **UN SEUL BLOC OUVERT À TOUT INSTANT DANS LE TABLEAU, TOUTES LIGNES ET TOUS GESTES CONFONDUS.** Le
  §5.27 posait « une seule confirmation à la fois » ; la règle s'étend aux **deux** gestes, qui
  vivent désormais sur la même ligne. Ouvrir le formulaire de rôle d'une ligne ferme la confirmation
  de détachement d'une autre, et réciproquement : deux blocs ouverts feraient deux questions dans le
  flux dont rien ne dirait laquelle on répond, et sur un tableau étroit ils se pousseraient l'un
  l'autre hors de vue.

  **Les DEUX commandes d'une ligne sont désactivées tant qu'un bloc de CETTE ligne est ouvert** —
  celles des autres lignes restent actives. Ce n'est pas une garde de droit, c'est une commande sans
  objet, au même titre qu'au §5.27. **Conséquence pratique pour les preuves** : l'exclusivité entre
  les deux gestes ne s'observe **qu'entre deux lignes**, jamais sur une seule — c'est un défaut de
  preuve trouvé en l'exécutant, et non un défaut du produit.

- **LE CHAMP EST PRÉREMPLI du rôle courant** (§5.25) : c'est précisément ce que l'on vient corriger.
  Un rattachement **sans** rôle donne un champ **vide**, jamais le texte « null » — la règle du §5.9
  appliquée à la saisie.

- **LE FORMULAIRE NOMME L'AFFAIRE**, comme la confirmation du §5.27 (§6) : sur cette page le contact
  est le décor et l'affaire varie. Sans ce nom, un formulaire ouvert sous une ligne d'un tableau qui
  défile ne dirait plus quel rattachement il modifie.

- **VIDER LE CHAMP EFFACE LE RÔLE, ET LE TEXTE D'AIDE LE DIT.** MESURÉ : la base accepte `null`. Le
  §6 exige qu'un geste dise ce qu'il fait, et celui-ci retire la seule donnée du rattachement.
  Ce n'est pas une confirmation : la ligne reste, le rattachement reste, et le rôle se réécrit d'un
  second geste identique.

- **LE BOUTON D'ENVOI EST PRIMAIRE, JAMAIS DESTRUCTIF**, et c'est l'écart avec la confirmation
  voisine du §5.27 — écrit pour qu'on ne recopie pas une teinte sans son motif. Corriger un rôle
  n'efface rien qui ne se refasse par le même formulaire, et la teinte de danger est réservée à ce
  qui détruit (§1, §6). **Aucune confirmation** non plus, pour la même raison, et en demander une
  banaliserait celle qui protège le détachement sur la même ligne.

- **Il n'est JAMAIS désactivé par l'état du champ** : un champ vide est un envoi **légitime** — c'est
  l'effacement ci-dessus —, à la différence de la commande d'envoi du §5.26, qui n'a rien à envoyer
  sans affaire choisie. Il l'est pendant le vol, et porte alors son libellé d'attente.

- **Aucune garde de LONGUEUR** — ni `maxLength`, ni compteur de caractères. MESURÉ : la base accepte
  cinq cents caractères et les rend entiers ; en poser une serait une règle de produit que personne
  n'a prise (`CLAUDE.md` §10). La cellule du tableau borne déjà l'**affichage** à `32ch` avec son
  `title` (§5.9), ce qui est une règle de rendu et non de donnée.

- **AUCUNE COMMANDE N'EST ÉTEINTE D'AVANCE SELON LE RÔLE** (§5.21, §5.23, §5.25, §5.26, §5.27, sans
  exception). MESURÉ : **la lectrice RÉUSSIT** cette modification sur une affaire et reçoit le
  silence sur une autre, toutes deux lisibles par elle. Une affaire **archivée** porte la commande
  comme les autres, la base l'acceptant.

- **TROIS ISSUES, ET LA TROISIÈME DOIT ÊTRE DITE** — la règle du §5.25 et du §5.27, retrouvée pour la
  même cause structurelle : une **mise à jour** est filtrée par la clause `USING`, qui rend la ligne
  invisible à l'écriture, et le serveur rend « aucun rôle modifié », **sans erreur**.

- **UN REFUS ET UN « SANS EFFET » LAISSENT LE FORMULAIRE OUVERT, ET LA SAISIE EST CONSERVÉE**
  (§5.7 ter, §5.25). **C'est l'écart avec le §5.27**, où la confirmation se ferme dans les trois
  issues : là-bas il n'y a **rien à conserver**, une confirmation ne portant aucune saisie. Le
  message se lit **dans** le formulaire, `role="alert"`, près du champ qui l'a causé (§5.13) — et
  non sous le tableau, où vit celui du détachement, qui doit survivre à une relecture.

- **LA FICHE PREND LA LIGNE RENDUE ET NE RELIT RIEN** (§5.25, règle du §16.7). **Second écart avec le
  §5.27**, et il est mesuré : la relecture de 4h et de 4i existait parce qu'un rattachement **ajouté**
  apporte un archivage et une adresse que le formulaire ignore, et parce qu'une ligne **retirée**
  change l'ensemble. Ici seule une valeur scalaire d'une ligne déjà affichée est réécrite, et le
  serveur la rend : relire serait une seconde requête pour une donnée en main. **Sur un succès, aucun
  message n'est écrit** — la cellule du rôle porte la nouvelle valeur, et elle **est** la
  confirmation (§5.7 ter).

- **Le focus entre dans le champ à l'ouverture, et revient à la commande de RÔLE de sa ligne à la
  fermeture**, sans être différé — la commande n'est jamais démontée, seulement désactivée (§5.27).
  **À celle du rôle, jamais à celle du détachement** : deux gestes vivent sur cette ligne, et rendre
  le focus à l'autre déplacerait l'utilisateur d'un geste à l'autre sans qu'il l'ait demandé.

- **Aucune couleur, aucun jeton nouveau** : le geste emprunte au §5.7 ses contrôles, au §5.5 ses
  variantes, et au §5.11 son icône.

### 5.34 Configuration des comptes entrants — `CRM-088`

Sixième surface de réglages, et la **première de la famille « messagerie » qui écrive** : le §5.14
lit et n'agit pas, celle-ci configure. Ce que l'écran lit, envoie et refuse est spécifié par
`docs/SPEC-mail-subsystem.md` §21 ; les règles ci-dessous ne disent que de quoi il a l'air. Tout ce
que le §5.13 pose vaut ici sans être répété : formulaire **dans le flux du document — aucune
modale**, focus entrant dans le premier champ et rendu à la commande qui l'a ouvert, alerte de refus
**dans le bloc concerné**.

- **UNE `ul` DE LIGNES, ET NON LE TABLEAU DU §5.14, alors que les deux écrans lisent la MÊME
  table.** L'écart est délibéré et il tient à ce que chaque écran montre : le §5.14 compare trois
  colonnes homogènes — boîte, dernière relève, dernier incident — et se balaye en diagonale ; ici
  les valeurs — serveur, port, sécurité, identifiant — **qualifient** la boîte au lieu de se
  comparer d'une ligne à l'autre, et chaque ligne porte **sa propre commande**. C'est exactement la
  distinction que le §5.18 a posée pour le catalogue de nœuds, reprise sans changement, avec les
  hauteurs de ligne et les séparateurs du §5.9.

- **LA CONNEXION SE REND EN DONNÉE TECHNIQUE** (§2) : `serveur:port` et l'identifiant en monospace,
  chiffres tabulaires. Ce sont des identifiants de machine, et les rendre en texte ordinaire les
  ferait lire comme de la prose.

- **LE MODE DE SÉCURITÉ EST UN MOT, jamais une teinte ni une icône seule** (§1) : « SSL »,
  « STARTTLS », « Aucun ». Une pastille verte pour `ssl` et rouge pour `none` porterait un jugement
  que le produit n'a pas à porter — le §13.6 de la spécification établit que `none` est le seul mode
  que la pile locale sait prouver, et qu'il n'est pas une faute en soi.

- **L'ÉTAT DE LA BOÎTE EST UNE PILULE À QUATRE VALEURS, chacune avec son mot** : « En attente »
  (ton neutre), « Connectée » (ton `success`), « En erreur » (ton `danger`), « Désactivée » (ton
  neutre). C'est le composant `Badge` du §5.6, employé tel quel — **avec son point de tête, et non
  une icône propre** : ce point est structurel dans ce composant, qui ne permet pas de le retirer,
  et lui adjoindre une icône ferait porter deux marques à une même information. Un composant métier
  compose les composants du design system, il ne les redéfinit pas (§11). Une cinquième valeur que
  la base rendrait serait un défaut de la contrainte `mail_inbound_accounts_statut`, pas un texte à
  deviner : la pilule est alors **absente**, jamais remplie du code brut — la règle du §5.14 pour un
  code d'incident inconnu.

- **LE MOT DE PASSE N'A NI VALEUR AFFICHÉE, NI POINT DE SUBSTITUTION.** Aucune ligne « ●●●●●● », qui
  affirmerait connaître une longueur que l'écran n'a pas : le champ est **vide**, et son texte d'aide
  du §5.7 dit ce qu'un champ vide fait — il conserve le mot de passe enregistré. C'est la règle du
  §5.9 sur la cellule vide, appliquée à une saisie : on ne rend jamais une donnée qu'on n'a pas.

- **LE SÉLECTEUR DE BOÎTE VISÉE ÉNUMÈRE CE QUE L'APPELANT VOIT, plus ce qu'il peut créer**, et
  l'écran ne calcule aucun droit (§5.3, §5.13, §5.16, §5.21, §5.27, sans exception). Une boîte
  existante y porte son `label`, qui est une **donnée** (§10) ; une boîte à créer porte une clé,
  faute de donnée à afficher. MESURÉ : une lectrice configure **sa** boîte et se voit refuser la
  boîte système ; masquer l'option poserait à l'écran une règle que la base pose déjà, et la masquer
  pour tout le monde priverait l'administratrice du seul chemin vers cette boîte.

- **AUCUNE OPTION VIDE EN TÊTE DE CE SÉLECTEUR**, et c'est l'écart assumé avec le §5.22. Là-bas
  l'option vide est le moyen de **vider** un champ ; ici il n'existe aucune boîte « aucune » — le
  couple `(workspace, owner)` est la clé de l'objet, et n'en choisir aucun n'a pas de sens.

- **LE FORMULAIRE EST REPLIÉ PAR DÉFAUT, et la commande et lui s'EXCLUENT** (§5.23, §5.25) : cette
  surface est d'abord une lecture, et un formulaire toujours déployé pousserait la liste sous la
  ligne de flottaison à chaque visite. Le retour du focus est **différé d'un tour de rendu** — la
  commande est démontée pendant l'ouverture, le remède du §5.25, **aucune temporisation**.
  **Deux commandes ouvrent ce formulaire, et une seule survit à l'ouverture** (INC-194) : celle d'une ligne reste montée, celle du bas
  — ou celle de l'état vide, qui occupe la même place — est détruite. Garder la référence capturée au clic rendrait le focus à un nœud détaché,
  donc au document. La commande du bas porte sa **propre** référence, que React réassigne au nœud neuf quand elle remonte, et l'origine retient
  **laquelle** des deux a ouvert ; même patron que `ReglagesIdentitesMail` (§5.35).

- **UNE SEULE COMMANDE D'ENREGISTREMENT, contrairement au §5.7 ter.** L'écart est écrit pour qu'on
  ne recopie pas un patron sans son motif : la fonction d'écriture prend **six paramètres à la
  fois** et réécrit la ligne entière, si bien qu'un champ qui s'enregistrerait seul renverrait
  quand même les cinq autres — et écraserait ce qu'un collègue vient d'écrire. Le §5.29 a déjà
  tranché dans ce sens pour la fiche d'un bloc d'objectif, en sens inverse et pour la même raison :
  la forme suit ce que la base accepte d'écrire, jamais l'habitude.

- **LE BOUTON D'ENVOI EST PRIMAIRE, JAMAIS DESTRUCTIF** — l'enregistrement n'efface rien qui ne se
  refasse par le même formulaire (§5.28) —, et il n'est **jamais désactivé par l'état des champs** :
  aucune garde de saisie ne double une contrainte de la base (§5.3 ter). Il l'est **pendant le vol**,
  et porte alors son libellé d'attente.

- **LE REFUS SE LIT DANS LE FORMULAIRE, `role="alert"`, sous les champs** (§5.13), et **n'efface pas
  la saisie** (§5.7 ter, §5.25). Il porte une **phrase du produit**, jamais le corps d'erreur du
  serveur : `docs/SPEC-mail-subsystem.md` §21.6 mesure que ce corps contient la référence Vault du
  secret (INC-193), et le §1 du présent document n'a jamais autorisé un écran à recopier une entrée
  qu'il ne maîtrise pas.

- **L'ÉTAT VIDE PORTE LE GESTE** — « Aucune boîte configurée » suivi de la commande —, la règle du
  §5.13 pour l'état vide d'une surface qui agit, déjà tenue par le §5.21, le §5.23 et le §5.29
  tranche 2c. C'est l'écart assumé avec le §5.14, qui n'offre rien parce qu'il n'agit pas.

- **LA LISTE EST BORNÉE À `104ch`, ET C'EST UN DÉFAUT TROUVÉ EN REGARDANT UNE CAPTURE**
  (`CLAUDE.md` §16, 2026-08-20). Écrite d'abord à `72ch` — la largeur d'une colonne de prose, celle
  que cette surface aurait eue si elle portait du texte —, la ligne d'une boîte **personnelle** se
  repliait dès 1440 px et sa commande passait seule à la ligne suivante, tandis que celle de la
  boîte système tenait : deux lignes voisines n'avaient plus la même hauteur sans qu'aucune donnée
  ne le justifie. Une ligne porte ici **six** éléments, dont trois données techniques ; sa borne est
  celle de son contenu, pas celle d'un paragraphe. Sous le palier `md`, la ligne se replie et gagne
  de la hauteur — l'écart que le §5.21 assume déjà pour sa liste plate, et pour la même raison.

- **LE TEXTE D'AIDE DU MOT DE PASSE A DEUX VISAGES, et c'est un second défaut trouvé sur la même
  capture.** « Laissé vide, le mot de passe enregistré est conservé » est **faux** sur une boîte qui
  n'existe pas encore : il n'y a rien d'enregistré, et la base refuse par `password_required`. Une
  phrase qui promet une conservation inexistante est la valeur par défaut trompeuse que
  `CLAUDE.md` §18 interdit. La création écrit donc « Obligatoire pour une boîte qui n'existe pas
  encore ». Ce **n'est pas** une garde de saisie : le champ reste envoyable vide, et c'est toujours
  la base qui tranche (§5.3 ter).

- **LA PILULE NEUTRE DISPARAÎT SUR LA LIGNE SURVOLÉE, et c'est une limite OBSERVÉE et acceptée**
  (`CLAUDE.md` §16, capture `docs/captures/CRM-088/comptes-mail-xl-1440.jpg`). Le survol d'une ligne
  emploie `--color-hover`, qui est aussi le fond de la pilule neutre : « En attente » y perd sa
  forme, tout en gardant son point et son mot. C'est exactement ce que le §5.15 a déjà constaté pour
  la pilule « Modifié » — « une pilule neutre n'existe que par contraste avec ce qui la porte ». Le
  §1 reste tenu : l'information est portée par le **mot**, jamais par la forme ni par la teinte, et
  aucun autre état n'est concerné, les trois autres portant une couleur.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.18 sa liste plate,
  au §5.6 ses pilules, au §5.7 ses champs, au §5.5 ses variantes et au §5.14 son vocabulaire d'état.

### 5.35 Configuration des identités sortantes — `CRM-089`

Septième surface de réglages, et la **jumelle** du §5.34 : celle-là configure ce qu'on reçoit,
celle-ci ce qu'on expédie. `docs/SPEC-mail-subsystem.md` §22 dit ce que l'écran lit, envoie et
refuse ; les règles ci-dessous ne disent que de quoi il a l'air. **Tout ce que le §5.34 pose vaut
ici sans être répété** — `ul` de lignes et non tableau, connexion en donnée technique, mode de
sécurité en toutes lettres, pilule d'état à quatre valeurs, mot de passe sans point de substitution,
sélecteur jamais restreint selon le rôle, formulaire replié dans le flux, commande d'enregistrement
unique et jamais désactivée par l'état des champs, refus `role="alert"` sous les champs, état vide
porteur du geste. Seuls les **écarts** sont écrits ci-dessous, et chacun a sa cause.

- **LA LIGNE PORTE L'ADRESSE D'EXPÉDITION EN TÊTE, avant le libellé.** C'est la seule donnée de
  cette table qu'un destinataire verra (`docs/SPEC-mail-subsystem.md` §14.2), et c'est elle qui
  distingue deux identités d'une même personne — le libellé, lui, peut être identique. Le §5.34
  plaçait le libellé en tête parce qu'une personne n'a qu'**une** boîte entrante ; ici la clé est un
  triplet, et la tête de ligne suit la clé.

- **LE NOM D'EXPÉDITEUR SE REND AVEC L'ADRESSE, dans la forme `Nom <adresse>`**, et jamais sur deux
  colonnes séparées : c'est ainsi qu'un destinataire le lira. Absent, seule l'adresse est rendue —
  la règle de la cellule vide du §5.9, jamais un tiret ni une valeur inventée.

- **L'IDENTITÉ PAR DÉFAUT PORTE UNE PILULE `success` « Par défaut »**, et les autres n'en portent
  aucune. Une pilule neutre « Secondaire » sur chaque autre ligne remplirait la liste d'une
  information que son absence dit déjà, et le §1 réserve la couleur à ce qui la mérite : ici, une
  seule ligne par personne la porte, et c'est exactement ce que l'index unique partiel garantit.

- **DEUX PILULES PEUVENT COHABITER SUR UNE LIGNE** — « Par défaut » et l'état de la connexion —, et
  c'est le seul écran de réglages où cela arrive. Elles ne disent pas la même chose : l'une est un
  **choix** de l'utilisateur, l'autre un **constat** du service. L'ordre les sépare — le choix suit
  l'identité, le constat ferme la ligne, juste avant la commande —, et aucune ne change de forme
  selon l'autre.

- **LA CASE « IDENTITÉ PAR DÉFAUT » EST UNE CASE À COCHER, ET ELLE EST COCHÉE SUR UNE
  DÉCLARATION.** C'est le défaut de la fonction d'écriture, pas une préférence d'écran
  (`coalesce(p_is_default, true)`), et montrer autre chose ferait mentir le formulaire sur ce que
  l'enregistrement va faire. **Aucune confirmation ne précède le déplacement du défaut** : la base
  rabat l'ancienne identité sans état intermédiaire (§14.2), le geste est réversible par le même
  formulaire, et le §5.28 réserve la confirmation à ce qui ne se refait pas.

- **LE CHAMP « ADRESSE D'EXPÉDITION » PORTE UN TEXTE D'AIDE SUR UNE IDENTITÉ EXISTANTE, ET LUI
  SEUL.** Il dit que changer l'adresse **déclare une seconde identité** au lieu de renommer celle-ci
  — comportement mesuré de la base (`docs/SPEC-mail-subsystem.md` §22.4). Ce n'est **pas** une garde
  de saisie : le champ reste modifiable, rien n'est désactivé, et la liste relue montre les deux
  lignes. C'est la même discipline que les deux textes d'aide du mot de passe au §5.34 — l'écran
  explique ce que la base fera, il ne l'empêche pas.

- **LE CHAMP « SIGNATURE » EST UNE ZONE DE TEXTE MULTILIGNE, ET IL SUIT LE NOM D'EXPÉDITEUR**
  — l'ordre du message : d'abord qui écrit, ensuite ce qui ferme (`CRM-063`,
  `docs/SPEC-modeles-emails.md` §10.6). Quatre lignes visibles, jamais une seule ligne : une
  signature EST une mise en forme, et un champ d'une ligne ferait croire le contraire. **Ni
  `required`, ni `maxLength`** — la borne de deux mille caractères vit en base et c'est elle qui
  refuse, comme pour tous les champs de cet écran (§5.3 ter). Il porte **un texte d'aide**, sur le
  patron de ceux du mot de passe au §5.34 : il dit ce que la base FERA — la signature est ajoutée à
  la fin de chaque message expédié depuis cette identité, et vider le champ la supprime —, il
  n'empêche rien.

- **LA LISTE NE REND PAS LA SIGNATURE, SEULEMENT SA PRÉSENCE**, par une pilule **neutre**
  « Signature ». Deux mille caractères dans une `ul` de lignes détruiraient la densité que cette
  surface tient ; sa présence, elle, est une information de liste. La pilule est **neutre** et non
  colorée parce qu'elle n'est ni un choix comme « Par défaut », ni un constat du service comme
  l'état de connexion : c'est un fait de configuration, et le §1 réserve la couleur à ce qui la
  mérite. **Une TROISIÈME pilule peut donc cohabiter sur une ligne**, et l'ordre reste celui du
  sens : le choix, puis la configuration, puis le constat qui ferme la ligne. La pilule ne s'allume
  que sur une signature **réelle** — une signature entièrement blanche n'en allume aucune, la garde
  rendant alors le corps inchangé : l'écran dit exactement ce que la base fera.

- **LA LIGNE NOMME SON PROPRIÉTAIRE, JUSTE APRÈS L'EXPÉDITEUR ET AVANT LA PILULE « PAR DÉFAUT »** (INC-335, décision
  805). Une administratrice lit l'identité du service et celles de chaque personne, et chacune peut porter son défaut :
  sans le propriétaire, la liste montrait plusieurs « Par défaut » qui semblaient se contredire. Le propriétaire est
  du **texte secondaire** (`text-sm`, `--color-text-2`), jamais une pilule : c'est une donnée, ni un choix ni un
  constat. Il vaut « Service » pour l'identité sans propriétaire, le nom de la personne sinon, et « Propriétaire non
  lisible » si le profil ne se lit pas, jamais un identifiant. Sa largeur est bornée (`24ch`, troncature avec `title`),
  et son `aria-label` dit « Propriétaire : … ».

- **LA CASE « PAR DÉFAUT » DIT CE QU'ELLE RÈGLE, SELON L'IDENTITÉ VISÉE** (INC-335, décision 805) : « Identité par
  défaut de cette personne », ou « Identité par défaut des envois automatiques » pour l'identité de service. L'ancien
  « pour cet expéditeur » désignait l'adresse là où la règle porte sur le propriétaire.

- **LE SÉLECTEUR NOMME UNE IDENTITÉ PAR SON LIBELLÉ SUIVI DE SON ADRESSE**, et non par son seul
  libellé comme au §5.34. Deux identités d'une même personne peuvent porter le même libellé ; les
  distinguer par la donnée qui est leur clé vaut mieux que d'ajouter un rang ou un identifiant, que
  personne ne lit.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.34 sa forme
  entière, au §5.18 sa liste plate, au §5.6 ses pilules et au §5.7 ses champs.

### 5.36 Ma journée — `CRM-061`

Deuxième surface **de travail** transverse du produit, après le carnet (§5.19), et la première dont
le rangement est le **temps**. Ce que l'écran lit, découpe et refuse de deviner est spécifié par
`docs/SPEC-cards.md` §17 ; les règles ci-dessous ne disent que de quoi il a l'air.

- **TROIS SECTIONS, ET NON UN TABLEAU DE PLUS.** Le §5.9 régit des colonnes comparables que l'œil
  balaye en diagonale ; ici la question n'est pas « laquelle est la plus grosse » mais « qu'est-ce
  qui est en retard ». Le patron est donc une `section` par groupe, chacune portant son `h2` et sa
  `ul` de lignes — la liste plate du §5.18, avec les hauteurs de ligne et les séparateurs du §5.9 :
  `--size-target`, bordure basse `--color-border`, survol `--color-hover`, aucune zébrure.

- **LE COMPTE VIT DANS LE TITRE DE SA SECTION, EN TOUTES LETTRES** — « En retard (3) » —, dans son
  **propre élément** et jamais comme un nœud de texte accolé au libellé : c'est le défaut
  « Discussion1 » du §5.11, dont le remède est écrit une fois pour tout le produit. Un badge nu
  serait pire encore : un chiffre ne dit pas ce qu'il compte.

- **UNE SECTION VIDE N'EST PAS RENDUE.** C'est l'écart assumé avec le §5.8, et son motif est celui
  du §5.11 pour la barre de filtres du fil : trois titres surmontant trois vides diraient trois fois
  « rien » là où leur absence le dit une fois. Le cas où **tout** est vide est traité par les deux
  états vides ci-dessous, qui, eux, sont explicites et nommés.

- **« EN RETARD » PORTE LA TEINTE DE DANGER, ET ELLE PORTE SUR L'ÉCHÉANCE, PAS SUR LA LIGNE.**
  `--color-danger-on-soft` sur `--color-danger-soft`, sur la seule donnée qui est en cause — c'est
  la pastille d'ancienneté d'une card (§5.1) et l'ancienneté de la table de saisie (§5.31), même
  signal, même forme. Teinter la ligne entière ferait d'une affaire en retard une **erreur**, ce
  qu'elle n'est pas : c'est un travail à faire. Le §1 est tenu par le titre de la section, qui écrit
  « En retard » en toutes lettres.

- **L'ÉCHÉANCE EST EN TÊTE DE LIGNE, ET C'EST UNE DONNÉE TECHNIQUE** (§2) : monospace, chiffres
  tabulaires. Elle vient **avant** le titre de l'affaire, contrairement à toutes les autres listes
  du produit — parce que c'est elle qui range cet écran, et qu'une colonne de dates alignées se lit
  d'un regard là où des dates en fin de ligne se cherchent. **L'heure est rendue avec la date** :
  une échéance du jour sans heure ne dirait pas si la matinée est déjà passée.

- **LA PILULE « Track › Channel » EST CELLE DU §5.29**, réemployée sans copie — c'est la même
  donnée, elle doit se reconnaître d'un écran à l'autre. Elle ferme la ligne, après la prochaine
  action : elle situe l'affaire, elle ne la nomme pas.

- **LA PORTÉE EST UNE PAIRE DE LIENS, PAS UNE CASE À COCHER.** « Mes affaires » et « Tout l'espace
  de travail » changent d'**adresse** (`docs/SPEC-cards.md` §17.2), et le §12.1 a déjà tranché que
  ce qui change d'adresse est un lien : en faire un contrôle de formulaire retirerait le clic du
  milieu, le nouvel onglet et la copie de l'adresse. `aria-current="page"` porte l'état, et une
  bordure basse de même épaisseur dans les deux états empêche le texte de se décaler — le patron
  exact de la barre d'onglets.

  *C'est l'écart avec la bascule de sommeil du §5.3 quinquies, qui est une case à cocher.*

  > **CORRIGÉ LE 2026-08-29 — `CRM-081` tranche 3, et le motif écrit ici était FAUX.** Cette phrase
  > disait « celle-là ne change pas d'adresse dans le board, celle-ci en change ». La bascule de
  > sommeil **change l'adresse** dans le board et dans la vue liste depuis la tranche 2 b du
  > 2026-08-17 (`docs/SPEC-cards.md` §16.12.4), et dans l'inbox depuis la tranche 3 (§16.17.1) : les
  > trois écrans écrivent `?sommeil=visibles`. Un motif faux est plus coûteux qu'un motif absent —
  > il enseigne une distinction qui n'existe pas, et la prochaine surface qui devra choisir entre
  > une case et deux liens s'y fiera.
  >
  > **LE VRAI CRITÈRE, ET IL DÉCIDE LES DEUX CAS SANS EXCEPTION : est-ce un CHOIX ENTRE DEUX VUES,
  > ou un RAFFINEMENT BINAIRE de la vue courante ?** « Mes affaires » et « Tout l'espace de
  > travail » sont deux vues nommées, également légitimes, dont chacune est une destination : deux
  > liens, et le §12.1 s'applique. « Afficher les affaires en sommeil » n'est pas une seconde vue,
  > c'est une option de celle qu'on regarde — une case la rend, et son état « coché / décoché »
  > s'annonce nativement là où deux liens obligeraient à nommer deux vues que le produit n'a pas.
  > **Que l'adresse porte l'un et l'autre ne les distingue pas** : elle porte le tri et la
  > pagination de la vue liste sans en faire des liens non plus (§12.2 de `docs/SPEC-cards.md`).

- **ELLE RESTE RENDUE SUR UN ÉCRAN VIDE**, comme la barre de filtres du §5.3 quinquies et les
  onglets du §5.31 : elle est la cause possible de ce vide, et la masquer priverait l'utilisateur du
  seul geste qui l'en sort.

- **AUCUNE IMAGE NE REND LA PORTÉE NOUVELLE AVEC LES DONNÉES DE L'ANCIENNE, ET C'EST UN DÉFAUT TROUVÉ
  PAR LA TRACE D'UNE CAMPAGNE** (INC-189, `docs/JOURNAL.md` décision 594, 2026-09-24). Au clic sur une
  portée, l'écran rendait une image où la région live annonçait « Tout l'espace de travail » avec le
  total de « Mes affaires » — le lien actif et l'annonce disaient une portée, la liste en montrait une
  autre. Les données portent désormais leur portée, et des données d'une autre portée se rendent
  comme le chargement du §5.8. **La règle vaut pour tout écran dont la vue vient de l'adresse et le
  contenu d'une lecture** : ce qui décrit la vue et ce qu'elle montre viennent de la même lecture, ou
  l'écran rend un chargement.

- **DEUX VIDES DISTINCTS, ET AUCUN NE SE CONFOND AVEC L'AUTRE** (§5.11, §5.32). « Aucune échéance
  dans votre journée » **porte l'action** qui élargit la portée — le patron du §5.8 ; « aucune
  échéance dans les sept prochains jours » n'en porte **aucune**, il n'y a rien à élargir et un
  bouton y serait un chemin vers nulle part (§5.16, §5.19).

- **AUCUNE COMMANDE D'ÉCRITURE, ET L'ABSENCE EST ASSUMÉE.** Ni report, ni « fait », ni saisie : le
  seul chemin d'écriture de ces deux colonnes est l'en-tête de la fiche (§5.3 ter). Une commande
  morte serait pire que l'absence (§5.25).

- **SOUS LE PALIER `md`, LA LIGNE SE REPLIE ET GAGNE DE LA HAUTEUR** — l'écart que le §5.21 assume
  déjà pour sa liste plate, et pris ici pour la même raison : quatre éléments ne tiennent pas sur
  390 px, et la réponse d'une liste plate au manque de place est de se replier, non de tronquer une
  donnée. `md` et jamais `sm`, qui est un variant inconnu que Tailwind supprime en silence (§11,
  §5.20). La page ne défile jamais horizontalement (§7).

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.18 sa liste plate,
  au §5.29 sa pilule de channel, au §12.1 son patron de liens, au §5.1 sa teinte de retard et au
  §5.8 ses états. Son entrée de barre latérale porte `CalendarCheck`, déjà déclarée par `CRM-007`.

### 5.37 Affaires figées — `CRM-062`

Troisième surface **de travail** transverse du produit, après le carnet (§5.19) et « Ma journée »
(§5.36), et la première dont le rangement est le **retard**. Ce que l'écran lit, groupe et refuse
de deviner est spécifié par `docs/SPEC-relances.md` §10 ; les règles ci-dessous ne disent que de
quoi il a l'air. Tout ce que le §5.36 pose vaut ici sans être répété : liste plate du §5.18 avec les
hauteurs de ligne et les séparateurs du §5.9, compte dans son propre élément, pilule de channel du
§5.29 réemployée entière.

- **UN GROUPE PAR DOSSIER, ET NON PAR TRACK.** Le dossier est là où l'affaire vit, c'est lui que la
  pilule « Track › Channel » nomme, et c'est le grain auquel on va agir. Un regroupement par track
  fondrait deux dossiers distincts d'un même track — cas que le jeu de démonstration exerce
  réellement, `studio-web` portant `refonte` **et** `maintenance`. C'est l'écart avec les trois
  sections FIXES du §5.36 : là-bas les groupes sont connus d'avance et se nomment « En retard »,
  « Aujourd'hui », « À venir » ; ici ils sont une **donnée**, et leur nombre varie.

- **L'ORDRE DES GROUPES EST CELUI DE LEUR PREMIÈRE LIGNE**, donc du plus gros retard. Un ordre
  alphabétique de dossier ferait descendre en bas d'écran celui qui est le plus en retard, ce qui
  est exactement l'information que l'écran existe pour donner. L'ordre **à l'intérieur** d'un groupe
  est celui du serveur, conservé tel quel.

- **UN GROUPE VIDE N'EXISTE PAS**, contrairement au §5.36 qui doit dire pourquoi il ne rend pas une
  section vide : un groupe naît d'au moins une ligne, et il n'y a donc rien à écrire sur l'absence.

- **LE RETARD EST EN TÊTE DE LIGNE, ET C'EST UNE DONNÉE TECHNIQUE** (§2) : monospace, chiffres
  tabulaires. Il vient **avant** le titre, pour la raison exacte qui met l'échéance en tête au
  §5.36 — c'est lui qui range cet écran, et une colonne de nombres alignés se lit d'un regard.
  **L'unité « j » occupe son propre élément**, jamais un nœud de texte accolé au nombre : c'est le
  défaut « Discussion1 » du §5.11, dont le remède est écrit une fois pour tout le produit.

- **LA TEINTE DE DANGER PORTE SUR LE RETARD, PAS SUR LA LIGNE.** `--color-danger-on-soft` sur
  `--color-danger-soft`, sur la seule donnée qui est en cause — c'est la pastille d'ancienneté d'une
  card (§5.1), l'ancienneté de la table de saisie (§5.31) et le retard de « Ma journée » (§5.36) :
  même signal, même forme. Teinter la ligne entière ferait d'une affaire figée une **erreur**, ce
  qu'elle n'est pas : c'est un travail à faire. Le §1 est tenu par le titre de l'écran et par
  l'unité, écrits en toutes lettres.

- **UN RETARD DE ZÉRO SE REND « 0 j », ET CE N'EST PAS UNE CELLULE VIDE.** La borne de la règle est
  LARGE (`docs/SPEC-relances.md` §2.5) : une affaire atteinte exactement sur son seuil est figée.
  C'est une donnée, pas une absence, et la règle du §5.9 ne s'applique donc pas.

- **LE SEUIL ACCOMPAGNE LE RETARD**, en 13 px `--color-text-2` — « seuil 14 j ». Il n'est pas
  décoratif : un retard sans son seuil n'a pas d'échelle, exactement la raison pour laquelle le
  `payload` d'une relance porte les deux nombres et non un seul (§9.6 de la spécification).

- **L'ÉTAPE EST UNE PILULE NEUTRE** `--color-hover` / `--color-text-2`, `rounded-full` (§5.6) : c'est
  le dossier interne de l'affaire, pas son identité, et une teinte de donnée lui ferait porter une
  urgence qu'elle n'a pas. Une étape que la seconde lecture n'a pas rapportée ne rend **rien** — ni
  tiret, ni « non renseigné » (§5.9).

- **UNE AFFAIRE QUE LA SECONDE LECTURE N'A PAS RAPPORTÉE RESTE LISTÉE**, sans lien, sans étape et
  sans pilule. Elle garde son titre, son retard et son seuil, que la règle rend déjà. La masquer
  retrancherait une affaire en retard de la liste qui existe pour les montrer ; lui donner un lien
  vers une adresse incomplète mènerait à un écran que l'utilisateur croirait cassé (§5.32). Le cas
  n'est pas théorique — les deux lectures de l'écran ne sont pas atomiques.

- **AUCUNE BASCULE DE PORTÉE**, contrairement au §5.36. Ce n'est pas un oubli : `cards_figees()` ne
  prend **aucun argument** et rend « ce que l'appelant peut lire », sans autre dimension. Poser un
  filtre « mes affaires » à l'écran ferait de l'interface le juge d'un rangement que la base ne
  connaît pas (`CLAUDE.md` §10), et l'écart est **nommé** au §10.6 de la spécification plutôt que
  comblé au passage.

- **UN SEUL ÉTAT VIDE, ET IL N'OFFRE AUCUNE ACTION.** C'est l'écart au §5.8 que la corbeille (§5.16)
  et le carnet (§5.19) prennent déjà : il n'y a rien à faire d'une liste d'affaires en retard qui
  est vide, et un bouton y serait un chemin vers nulle part. **Le message dit que l'état est SAIN**,
  pas qu'il manque quelque chose — « aucune affaire ne dort dans son étape » est une bonne nouvelle.
  Un seul et non deux comme au §5.36 : il n'y a aucune portée à élargir, donc rien ne distingue
  « rien pour moi » de « rien pour personne ».

- **L'ÉCHEC DE LA RÈGLE EST UNE ERREUR AVEC REPRISE, JAMAIS L'ÉTAT VIDE.** Rendre « aucune affaire
  ne dort » sur une panne ferait passer un défaut pour une bonne nouvelle — la simulation de succès
  que `CLAUDE.md` §18 interdit. L'échec de la **seconde** lecture, lui, ne remplace rien : la liste
  reste, dégradée, comme une affaire absente de cette lecture.

- **L'ÉCRAN NE NOMME JAMAIS CE QU'IL NE MONTRE PAS.** Aucune phrase ne dit « une affaire vous est
  masquée » : c'est la règle que le cumul des coûts (§5.33) et le canevas d'objectifs (§5.29)
  tiennent déjà, et elle est ici **mesurée** — la lectrice du jeu de démonstration lit trois des
  quatre affaires figées, et rien à l'écran ne trahit la quatrième.

- **AUCUNE COMMANDE D'ÉCRITURE, ET L'ABSENCE EST ASSUMÉE.** Ni report, ni « traité », ni mise en
  sommeil : le seul chemin d'écriture est la fiche de l'affaire (§5.3 ter, §5.3 quater), et un
  second geste ici en ferait une seconde définition du même geste. C'est la règle du §5.36, tenue
  sans changement.

- **SOUS LE PALIER `md`, LA LIGNE SE REPLIE ET GAGNE DE LA HAUTEUR** — l'écart que le §5.21 assume
  pour sa liste plate et que le §5.36 reprend : cinq éléments ne tiennent pas sur 390 px, et la
  réponse d'une liste plate au manque de place est de se replier, non de tronquer une donnée. Le
  **titre prend sa propre ligne** (`basis-full`), ce qui rend le repli régulier là où `grow` seul le
  faisait varier d'une ligne à l'autre — défaut déjà mesuré au §5.36. `md` et jamais `sm`, qui est
  un variant inconnu que Tailwind supprime en silence (§11, §5.20). **Mesuré aux quatre paliers : la
  page ne défile jamais horizontalement** (§7).

- **L'ENTRÉE DE BARRE LATÉRALE PORTE `Hourglass`, ET ELLE SUIT IMMÉDIATEMENT « Ma journée ».** Les
  deux écrans répondent à la même question — « qu'est-ce qui me réclame ? » — et se lisent dans cet
  ordre : ce qui est **dû** aujourd'hui, puis ce qui **dort** depuis trop longtemps. Ce n'est pas
  une commodité de rangement : une échéance dépassée et une affaire figée sont deux notions
  différentes qui se recoupent souvent, et la navigation est le seul endroit où cette différence
  s'enseigne. L'icône dit le temps qui s'écoule sans que rien n'avance ; aucune autre entrée ne la
  porte (§9).

- **Aucune couleur, aucun jeton nouveau** : l'écran emprunte au §5.18 sa liste plate, au §5.29 sa
  pilule de channel, au §5.6 sa pilule neutre, au §5.1 sa teinte de retard et au §5.8 ses états.

### 5.38 La relance automatique dans le fil — `CRM-062`

Quatorzième type d'événement de la timeline unifiée (§5.11), et **le seul que la teinte de danger
qualifie**. Ce qu'il est et ce qu'il porte est spécifié par `docs/SPEC-relances.md` §10.3.1.

- **Pastille `--color-danger-soft`, icône `--color-danger`, icône Lucide `AlarmClock`.** C'est le
  même signal que l'ancienneté dépassée du §5.1 et que le retard du §5.37 : il doit avoir la même
  forme d'un écran à l'autre. Aucun autre type du fil ne porte `AlarmClock`, et le §9 interdit
  qu'une icône serve deux objets distincts. Elle est **distincte de l'`Hourglass`** de l'entrée de
  navigation du §5.37 : l'écran montre un **état**, cette ligne date un **geste**.

- **Famille « Cycle de vie »**, avec les six autres : « qu'est devenue cette affaire ? » — elle a
  stagné. **Aucune sixième bascule de filtre** n'est ajoutée pour un type, arbitrage que `CRM-081` a
  déjà rendu pour les deux gestes du sommeil (§5.11).

- **Le libellé nomme le FAIT, pas la mécanique** : « Relance automatique », jamais « Affaire figée »
  — le second décrirait un état, or la ligne du fil date un geste. Le mot `stalled` est le
  vocabulaire de la base, et il n'atteint jamais l'écran (§10).

- **Le détail dit le retard AVEC son seuil**, et il est **composé par une clé de traduction, jamais
  par concaténation** (§10). L'accord est posé — « 1 jour » n'est pas « 1 jours » —, et un retard de
  **zéro** se dit autrement : « atteint son seuil de 14 jours », parce que « 0 jours de retard » se
  lirait comme une erreur de calcul.

- **Un `payload` amputé ne rend AUCUN détail**, et surtout pas un `undefined` : la ligne retombe sur
  son seul libellé, exactement comme un libellé d'étape non résolu (§5.11).

- **L'acteur reste muet.** Une relance n'a pas d'auteur humain, et le fil ne nomme jamais un acteur
  nul (§5.11) : lui en inventer un serait la valeur par défaut trompeuse que `CLAUDE.md` §18
  proscrit.

- **Aucune couleur, aucun jeton nouveau** : la ligne emprunte au §5.11 sa forme et au §1 sa teinte.

### 5.39 Modèles d'emails — `CRM-063`

**Huitième surface de réglages**, et la troisième de la famille « messagerie » qui écrive, après le
§5.34 — ce qu'on reçoit — et le §5.35 — ce qu'on expédie. Celle-ci porte le **texte** qui sera
expédié. `docs/SPEC-modeles-emails.md` §9 dit ce que l'écran lit, envoie et refuse ; les règles
ci-dessous ne disent que de quoi il a l'air.

**Tout ce que le §5.34 pose vaut ici sans être répété** : `ul` de lignes plates et non tableau,
formulaire replié **dans le flux du document — aucune modale**, focus entrant dans le premier champ
et rendu à la commande qui l'a ouvert, commande d'enregistrement unique et **jamais désactivée par
l'état des champs**, refus `role="alert"` sous les champs qui **n'efface pas la saisie**, état vide
porteur du geste, sélecteur jamais restreint selon le rôle, borne de liste à `104ch`. Seuls les
**écarts** sont écrits ci-dessous, et chacun a sa cause.

- **LE NOM EST EN TÊTE DE LIGNE, ET C'EST LA CLÉ.** `mail_templates_workspace_name_key` rend le nom
  unique par workspace sur sa forme normalisée : la tête de ligne suit la clé, comme au §5.35, à
  ceci près que la clé n'a ici qu'un seul champ.

- **L'OBJET SUIT, EN SECOND TON, ET SES VARIABLES SE RENDENT TELLES QUELLES.** Un objet portant
  `{{card.title}}` s'affiche avec ses accolades : **la liste n'est pas une prévisualisation**, et
  substituer y supposerait une affaire que la liste n'a pas. C'est la même discipline qu'au §5.9 —
  on ne rend jamais une donnée qu'on n'a pas.

- **AUCUNE PILULE, AUCUNE COULEUR, AUCUN COMPTE.** Un modèle n'a pas d'état : la table ne porte ni
  statut ni `archived_at`, et c'est le seul écran de réglages dont les lignes n'en portent aucune.
  Un compte de variables serait un chiffre qui ne dit pas ce qu'il compte — le défaut que le §5.36
  a déjà refusé pour ses sections.

- **LA SUPPRESSION N'EST PAS SUR LA LIGNE, elle vit dans la fiche** — patron du §5.29. Un geste
  destructeur ne se déclenche pas depuis une liste qu'on balaye, et la fiche est le seul endroit où
  le rédacteur a sous les yeux le texte qu'il va perdre.

- **LA CONFIRMATION NOMME LE MODÈLE ET N'ANNONCE AUCUNE CASCADE**, et c'est une **mesure** : rien,
  dans la base au 2026-08-25, ne référence un modèle. Annoncer une rupture de séquence décrirait un
  objet que la tranche 4 n'a pas posé, et promettre le refus de son futur `on delete restrict`
  mentirait dans l'autre sens. La confirmation dit ce qui est vrai : le nom, et que le texte est
  définitivement perdu.

- **LA PALETTE DES VARIABLES EST UNE LISTE DE BOUTONS, chacun portant un nom en DONNÉE TECHNIQUE**
  (§2), sous le champ du corps. Le bouton **insère** `{{nom}}` à la position du curseur du dernier
  champ visité — l'objet ou le corps —, **et le corps à défaut**. Ce n'est **pas** une garde de
  saisie (§5.3 ter) : les deux champs restent librement saisissables, et c'est la contrainte de la
  base qui refuse une variable inconnue, refus **traduit**. La liste vient de la base et n'est
  **jamais recopiée dans l'écran** : une treizième variable y paraîtrait sans qu'on touche à
  l'interface.
  *`CRM-112` T5, écrit le 2026-11-04 avant le code* : **les champs de l'affaire forment un second groupe**, titré
  « Champs de l'affaire » (13 px `--color-text-2`), après les variables natives ; chaque bouton porte le **libellé** du
  champ, et le nom technique `card.field.<clé>` en donnée technique après lui. Aucun champ actif : le groupe n'est pas
  rendu. Le refus d'archivage d'un champ employé (§5.86) nomme aussi les modèles : « Ce champ est employé — {emplois}. »

- **LA PRÉVISUALISATION NE PRÉSÉLECTIONNE RIEN.** Ses trois sélecteurs — affaire, contact, identité
  — ouvrent tous sur une **option vide**, y compris celui de l'affaire, qui est pourtant
  obligatoire. C'est l'écart assumé avec le §5.34, dont le sélecteur n'a aucune option vide : là-bas
  la cible est la clé de l'objet configuré, ici c'est un **choix de simulation** que personne n'a
  encore fait, et présélectionner la première affaire du tri ferait rendre un texte au sujet d'une
  affaire que le rédacteur n'a pas désignée.
  **Révisé par `CRM-124` (décision 806)** : une fois l'affaire choisie, le contact se présélectionne
  quand elle n'a **qu'un** contact rattaché ; aucun ou plusieurs, il reste vide. La présélection ne
  remplace jamais un choix manuel (`docs/SPEC-modeles-emails.md` §9.5). Elle n'a pas de marque
  visuelle propre : le sélecteur montre une valeur, que la personne change comme toute autre.
  **Révisé par `CRM-111` T6.2 (décision 821)** : une affaire rattachée à **plusieurs** channels fait
  paraître, après le sélecteur de l'affaire, un sélecteur « Rattachement » — le même `select` que les
  trois autres (§5.7), dans la même rangée qui passe à la ligne. Chaque option nomme son chemin
  « Track › Channel », forme du §5.54. **Il n'a pas d'option vide et ouvre sur le plus ancien
  rattachement** : c'est ce que la base rend sans rattachement désigné, si bien que la valeur montrée
  dit toujours vrai, et une option « aucun » annoncerait un rendu qui n'existe pas. Un seul
  rattachement, ou une lecture en échec : le sélecteur n'existe pas — il n'y aurait rien à choisir. Il
  n'a ni couleur, ni pilule, ni icône (`docs/SPEC-modeles-emails.md` §15.4).

- **LE RENDU EST UN GESTE EXPLICITE, jamais un effet de frappe** : la fonction lit six tables sous
  RLS, et rendre à chaque changement de sélecteur ferait trois appels pour un seul choix. Le bouton
  porte son libellé d'attente pendant le vol.

- **LE CORPS PRÉVISUALISÉ PRÉSERVE SES RETOURS À LA LIGNE** (`white-space: pre-wrap`) : le
  sous-système expédie du **texte**, et un corps reflué mentirait sur ce qui partira.

- **LE BLOC DES VARIABLES SANS VALEUR EST UN `role="status"`, JAMAIS UN `role="alert"`.** La
  prévisualisation a **réussi** ; employer le rôle du refus ferait lire une panne là où il y a une
  information. Son compte est **en toutes lettres et dans son propre élément** — « 3 variables sans
  valeur » —, jamais un badge nu ni un nœud de texte accolé, qui est le défaut « Discussion1 » du
  §5.11, et **l'accord se fait par clé** (§10). Chaque nom y est rendu en **donnée technique**, dans
  la graphie exacte que le rédacteur a tapée : c'est la chaîne qu'il ira chercher dans son texte.

- **UNE LISTE DE VARIABLES VIDE NE REND RIEN.** Aucun « aucune variable manquante », aucune pilule
  verte : l'absence dit déjà ce qu'un message répéterait (§5.9), et le §1 réserve la couleur à ce
  qui la mérite.

- **UN RENDU À ZÉRO LIGNE N'EST PAS UNE ERREUR, ET SE DIT EN UNE SEULE PHRASE** — « choisissez une
  affaire, ou l'affaire choisie n'est plus lisible ». Les deux causes sont **volontairement
  confondues**, parce que la fonction les confond elle-même : une phrase qui les distinguerait
  divulguerait ce que le zéro-ligne cache.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.34 sa forme
  entière, au §5.18 sa liste plate, au §5.7 ses champs, au §5.5 ses variantes et au §5.29 son patron
  de suppression confirmée.

### 5.40 Suppression d'un contact, depuis sa fiche — `CRM-060`

Le dernier geste du cycle de vie d'un contact (`docs/SPEC-contacts.md` §20). Il **hérite du §5.25** —
la commande posée dans la zone de commandes de la fiche, avant les deux zones — et du **§5.27** pour
tout ce qui touche à une confirmation destructive. Ce qui suit ne dit que ce qui lui est propre.

- **DEUX COMMANDES DANS LA ZONE DE COMMANDES, ET ELLES NE S'EXCLUENT PAS.** Le §5.24 posait qu'une
  commande — « Modifier » — vivait avant les deux zones ; il y en a désormais **deux**, « Modifier »
  puis « Supprimer ». Ce sont deux gestes sur le **même objet**, non deux états d'un même geste :
  masquer l'une pendant l'autre ferait sauter la hauteur de la zone à chaque ouverture.

- **LA COMMANDE DESTRUCTIVE VIENT EN SECOND**, jamais en premier : l'ordre de lecture met le geste
  réparable avant le geste irréversible, comme le §5.16 place « Restaurer » avant « Supprimer
  définitivement ». Icône `Trash2`, teinte de danger (§5.3).

- **LA CONFIRMATION VIT DANS LE FLUX, SOUS LES DEUX COMMANDES** (§5.13) — jamais en modale, et
  **jamais dans une ligne de tableau** : la règle du `colSpan` posée au §5.27 vaut pour une
  confirmation qui porte sur **une ligne**, et ce geste n'en vise aucune. Recopier ce remède sans son
  motif poserait une confirmation dans un tableau qui n'est pas son sujet.

- **UNE SEULE QUESTION OUVERTE À TOUT INSTANT SUR CETTE FICHE.** Ouvrir la confirmation **referme**
  le formulaire de modification, et réciproquement. C'est la règle du §5.28 — « un seul bloc ouvert »
  — étendue à deux gestes qui ne partagent pas leur forme : deux questions simultanées sur le même
  objet ne diraient pas à laquelle on répond.

- **LA COMMANDE RESTE MONTÉE ET DEVIENT DÉSACTIVÉE** pendant que sa confirmation est ouverte, comme
  au §5.27 et pour la même cause : sa référence reste valide, **le retour du focus n'a donc pas à
  être différé**, et aucune temporisation n'est écrite (`CLAUDE.md` §18). C'est l'écart avec le
  §5.25, où la commande est démontée.

- **LA CONFIRMATION NOMME LE CONTACT ET ÉNONCE SES DEUX CONSÉQUENCES**, et c'est la règle propre à
  cette surface :

  1. **ce que le geste emporte** — le nombre d'affaires auxquelles le contact est rattaché, et le
     fait que **chacune gardera dans son historique la trace de son détachement**. MESURÉ : la
     suppression cascade sur `card_contacts` et le trigger de la migration `0061` écrit
     `contact_unlinked` dans chaque fil. C'est la seule conséquence que l'utilisateur ne peut **pas**
     lire sur l'écran qu'il regarde ;
  2. **ce que le geste NE détruit PAS** — les valeurs de formulaire qui désignent ce contact
     **demeurent** (décision 516). Propriété rassurante et contre-intuitive : la taire laisserait
     croire à une purge.

  Le nombre d'affaires vient de la **donnée déjà lue** (§5.24, zone 2), jamais d'une requête de plus.
  **À zéro, la phrase des rattachements n'est pas rendue** — annoncer « 0 affaire » ferait lire une
  conséquence inexistante.

- **TROIS ISSUES, ET DEUX SEULEMENT RESTENT SUR L'ÉCRAN.** Le succès **quitte la fiche pour le
  carnet** (§5.19) : la fiche d'un contact supprimé n'a plus de sujet, et la relire rendrait l'écran
  « contact introuvable » du §5.24 — un geste réussi se solderait par un écran d'échec. Les deux
  autres issues **restent**, relisent la fiche, et affichent leur message à la place de la
  confirmation, `role="alert"`, jamais en tête d'écran (§5.13, §5.16).

- **L'ISSUE « SANS EFFET » DOIT ÊTRE DITE**, comme au §5.25 et au §5.27, et pour la même cause
  structurelle : une suppression est filtrée par la clause `USING`, et le serveur rend « aucune ligne
  retirée » **sans erreur**. MESURÉ sur la lectrice. Quitter l'écran sur ce silence annoncerait une
  suppression qui n'a pas eu lieu.

- **AUCUNE COMMANDE N'EST ÉTEINTE D'AVANCE SELON LE RÔLE** (§5.21, §5.23, §5.25, §5.26, §5.27, sans
  exception, et décision 509).

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le geste emprunte au §5.3 sa teinte de
  danger, au §5.16 son icône, au §5.25 sa place et au §5.27 sa mécanique de confirmation.

> **RÉVISION DU §5.24 PAR LIVRAISON, 2026-08-26.** La phrase « la fiche porte désormais une
> commande, posée avant les deux zones » devient : **la fiche porte deux commandes**, « Modifier »
> puis « Supprimer ». Le reste du §5.24 est inchangé — le tableau des affaires se lit toujours à
> quatre colonnes, et son état vide ne gagne aucune commande.

### 5.41 Séquences de relance — `CRM-063`

**Neuvième surface de réglages**, et la quatrième de la famille « messagerie » qui écrive, après le
§5.34 — ce qu'on reçoit —, le §5.35 — ce qu'on expédie — et le §5.39 — le texte expédié. Celle-ci
porte la **cadence** qui enchaîne les textes. `docs/SPEC-modeles-emails.md` §13 dit ce que l'écran
lit, envoie et refuse ; les règles ci-dessous ne disent que de quoi il a l'air.

**Tout ce que le §5.39 pose vaut ici sans être répété** : `ul` de lignes plates et non tableau,
fiche repliée **dans le flux du document — aucune modale**, focus entrant dans le premier champ et
rendu à la commande qui l'a ouvert, commande d'enregistrement unique et **jamais désactivée par
l'état des champs**, refus `role="alert"` sous les champs sans effacer la saisie, état vide porteur
du geste, sélecteur jamais restreint selon le rôle, borne de liste à `104ch`. Seuls les **écarts**
sont écrits ci-dessous, et chacun a sa cause.

- **LE NOM EST EN TÊTE DE LIGNE, ET C'EST LA CLÉ** — `mail_sequences_workspace_name_key`. Même
  raisonnement qu'au §5.39.

- **LE NOMBRE DE PALIERS SUIT, EN SECOND TON, EN TOUTES LETTRES, DANS SON PROPRE ÉLÉMENT.** C'est
  l'écart le plus visible avec le §5.39, qui refuse tout compte sur une ligne de modèle, et il a une
  cause **mesurée** : une séquence sans palier n'arme rien — la base rend `sequence_empty` —, si
  bien que ce nombre est la seule donnée qui dise si la cadence est utilisable. Ce n'est donc pas
  « un chiffre qui ne dit pas ce qu'il compte » (§5.36). **L'accord se fait par clé** (§10), et le
  compte n'est jamais un nœud de texte accolé — défaut « Discussion1 » du §5.11.

- **AUCUNE PILULE, AUCUNE COULEUR.** Une séquence n'a pas d'état. Une cadence vide est un
  **brouillon**, pas une erreur : la teindre en danger ferait lire une panne là où il y a un travail
  en cours, et le §1 réserve la couleur à ce qui la mérite.

- **UNE SEULE COMMANDE PAR LIGNE, « Modifier ».** Rien à prévisualiser : une séquence n'a pas de
  texte propre, et le §5.39 prévisualise déjà les modèles vers lesquels ses paliers renvoient.

- **LES PALIERS SONT UNE LISTE ORDONNÉE, ET L'ORDRE EST LA DONNÉE.** La position **n'est jamais un
  champ saisissable** : c'est le rang dans la liste, déplacé par deux flèches. Deux chemins vers le
  même fait — un champ et des flèches — divergeraient au premier geste. Le rang se rend en
  `tabular-nums`, comme le retard du §5.37.

- **« Monter » SUR LE PREMIER ET « Descendre » SUR LE DERNIER SONT MONTÉS ET DÉSACTIVÉS**, et c'est
  le seul endroit de cette surface où une commande l'est. **Ce n'est pas un droit calculé** : c'est
  un geste sans objet sur cet élément-là, exactement comme le §5.31 désactive le report d'une
  occurrence sans suivante. Leur `aria-label` **nomme le palier** — deux flèches identiques répétées
  sur trois lignes ne diraient pas ce que chacune déplace.

- **UN DÉPLACEMENT RELIT LA LISTE, il ne la réordonne jamais localement.** L'écriture peut être
  refusée en silence par la politique — le serveur rend alors « zéro palier réordonné » —, et une
  liste réordonnée d'avance montrerait un ordre que la base n'a pas.

- **L'AJOUT D'UN PALIER NE DEMANDE PAS SA POSITION.** Le palier ajouté prend le rang suivant,
  calculé depuis la donnée **déjà lue**. Un champ de position ferait saisir deux fois la même
  intention.

- **« Retirer » N'A PAS DE CONFIRMATION, ET C'EST UN ÉCART MOTIVÉ AU §6.** Le geste ne détruit aucun
  texte : le modèle reste, la séquence reste, seule la ligne qui les relie disparaît, et la reposer
  est un formulaire de deux champs. La confirmation est réservée à l'**irréversible** ; l'étendre à
  ce qui ne l'est pas la ferait lire comme une formalité partout ailleurs.

- **LA CONFIRMATION DE SUPPRESSION D'UNE SÉQUENCE ANNONCE LA CASCADE ET LA RÈGLE.** La cascade est
  **comptée depuis la donnée déjà lue** — « ses 3 paliers seront supprimés avec elle » —, ce que la
  base applique vraiment (`on delete cascade`, mesuré). La règle qu'elle ne peut pas promettre est
  dite sans chiffre : une séquence **armée** ne se supprime pas, et l'écran ne lit pas les
  inscriptions pour en donner le nombre — ce nombre changerait entre la lecture et le geste.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'écran emprunte au §5.39 sa forme
  entière, au §5.18 sa liste plate, au §5.5 ses variantes, au §5.29 son patron de suppression
  confirmée et au §9 ses flèches Lucide.

- **Révisé par `CRM-125` (décision 809) — l'aperçu des paliers, sur un jeu d'exemple**
  (`docs/SPEC-modeles-emails.md` §14.5). La ligne d'une **séquence** garde sa seule commande « Modifier » ; l'aperçu vit
  dans la **fiche**, là où sont les paliers.
  - **Un bouton « Aperçu » par ligne de palier**, icône `Eye` et libellé, avant les flèches, `aria-label` « Aperçu du
    palier N », `aria-expanded` et `aria-controls`. Il déplie le rendu **dans le même `li`**, sous la ligne : le bloc
    appartient au palier, et l'ordre du focus le rencontre juste après le bouton. **Un seul palier déplié à la fois** ;
    un second clic replie.
  - **« Prévisualiser la séquence »**, bouton secondaire à droite du titre « Paliers », absent quand la séquence n'a
    aucun palier. Il ouvre, sous la liste et dans le flux — aucune modale —, un panneau fond `--color-bg` qui reprend
    chaque palier dans l'ordre, titré « Palier N · J+délai — J+cumul depuis l'armement » en `tabular-nums`. « Fermer
    l'aperçu » rend le focus au bouton qui l'a ouvert.
  - **Le rendu est le bloc du §5.39** — objet, corps en `pre-wrap` —, suivi de la signature après `-- ` : l'aperçu montre
    le message tel qu'il partira. **Une mention permanente en second ton**, `role="note"`, le précède : « Aperçu avec
    des données d'exemple : … ». Un aperçu ne doit pas pouvoir se lire comme un vrai message. Une seconde phrase dit
    l'expéditeur fictif quand la personne n'a pas d'identité d'envoi par défaut.
  - **États** (§5.8) : squelette pendant le rendu ; erreur `role="alert"` avec « Réessayer » ; un modèle devenu illisible
    rend une phrase, jamais un bloc vide.
  - **Aucune couleur ni aucun jeton nouveau.** `Eye` est déjà l'icône de « Prévisualiser » au §5.39.

### 5.42 Armer une relance depuis l'affaire — `CRM-063`

Le geste qui applique une cadence à une affaire. Il vit dans la **colonne gauche de la fiche
d'affaire**, sous le bloc des contacts (§5.21) et **au-dessus** du geste de corbeille (§5.3) : c'est
un geste **sur l'affaire**, non un réglage, et le §5.21 a déjà posé ce raisonnement pour les
contacts.

- **LE BLOC EST TOUJOURS RENDU, ET SA COMMANDE N'EST JAMAIS ÉTEINTE — ni selon le rôle, ni selon
  l'état de l'affaire** (§5.3, §5.13, §5.21, §5.27, sans exception). En particulier, **l'écran ne
  calcule pas si l'affaire est figée** : cette définition vit dans la base, une seule fois, et la
  recopier ici en créerait une seconde. Le refus est **traduit**, en disant ce qu'il faudrait pour
  que le geste devienne possible.

- **DEUX ÉTATS, ET DEUX SEULEMENT**, parce que la donnée n'en porte que deux : aucune inscription
  active — le bloc porte le **geste** — ou une inscription active — le bloc porte l'**état** et
  « Interrompre ».
  **Avant eux, le chargement** (INC-365, décisions 985 et 986) : tant que le bloc n'a pas lu l'inscription active, les
  séquences et les adresses expéditrices proposées, il rend sous son titre un **squelette** (`SkeletonListe`, trois lignes,
  « Chargement en cours », §5.8), et **ni l'état, ni le geste** : il n'affirme pas « aucune relance armée », « aucune
  séquence » ni « aucune adresse » avant de le savoir, et n'offre pas d'armer une affaire qui en porte peut-être déjà une.
  Le squelette revient le temps de la relecture qui suit un armement. Une lecture en échec ne le prolonge pas : le bloc
  rend alors ce que le §5.8 prévoit pour l'erreur.

- **LES DEUX SÉLECTEURS OUVRENT SUR UNE OPTION VIDE**, séquence et adresse expéditrice, et aucun ne
  présélectionne : c'est la règle du §5.39, et le motif y est le même — le workspace porte deux
  identités également légitimes. **Une exception, pour l'adresse** (décision 803, précisée par la décision 805) : quand
  la personne qui arme est le **responsable du rattachement**, l'adresse s'ouvre sur son identité par défaut, à défaut
  sur son unique identité. L'option vide reste en tête, et le choix se défait. Le sélecteur ne propose que les
  identités de la personne : celle du service ne signe pas de relance.

- **L'IDENTITÉ EST NOMMÉE `libellé — adresse`**, forme du §5.35, et la liste proposée est celle que
  l'envoi propose déjà : une seule règle d'emprunt, écrite une seule fois.

- **L'ÉTAT DIT OÙ EN EST LA CADENCE, ET RIEN DE PLUS** : le nom de la séquence, l'adresse
  expéditrice, et « aucun palier envoyé » ou « palier N envoyé le … ». **AUCUNE DATE DE PROCHAIN
  ENVOI** : la cadence glisse sur l'envoi réel, et une échéance affichée serait fausse dès qu'un
  passage manquerait — c'est la donnée qu'on n'a pas, du §5.9.

- **LES INSCRIPTIONS FERMÉES NE SONT PAS LISTÉES.** Le bloc porte un geste, pas une histoire ;
  l'histoire de l'affaire est le fil du §5.11.

- **L'INTERRUPTION RELIT L'INSCRIPTION.** Le serveur rend `204` même quand rien n'a été fermé —
  l'appel est idempotent —, et annoncer une interruption sur ce silence serait annoncer un succès
  qui n'a pas eu lieu (§5.29, §5.40).

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le bloc emprunte au §5.21 sa place et sa
  forme, au §5.5 ses variantes, au §5.8 ses états et au §5.35 le libellé de ses identités.

### 5.43 Cloche et panneau de notifications — `CRM-064`

**Première surface de l'en-tête depuis `CRM-009`**, et la première du produit dont l'objet est un
**état de l'utilisateur courant** plutôt qu'un objet métier. Spécifiée avant code,
`docs/SPEC-notifications.md` §22 à §31 ; les règles ci-dessous ne disent que de quoi elle a l'air.

**Elle vit dans l'EN-TÊTE, entre le contexte d'espace de travail et l'identité de session**, et
l'ordre porte un sens (§23.1 de la spécification) : ce que le produit a à me dire précède qui je
suis, et le geste qui **sort** du produit ferme la ligne. Ce n'est pas une entrée de barre latérale
— le §4 y range les **destinations**, et une boîte de notifications n'en est pas une : on y jette
un œil, on suit un lien, on revient à ce qu'on faisait.

- **LA CLOCHE EST UN BOUTON, ICÔNE `Bell`, ET SON NOM ACCESSIBLE PORTE LE COMPTE EXACT.** « 3
  notifications non lues » et non « Notifications » : un chiffre dessiné sur une icône n'existe pas
  pour un lecteur d'écran, et le §1 vaut ici comme partout. Elle porte `aria-expanded` et
  `aria-controls` vers le panneau, comme la commande « Modifier » du §5.3 ter. Cible
  `--size-target`, sans exception (§8).

- **LE COMPTEUR EST UNE PASTILLE `--color-brand` À TEXTE `--color-white`, POSÉE SUR LA CLOCHE**, en
  `--text-xs` `tabular-nums`, `rounded-full`. **Pas `--color-danger`** : une mention n'est pas une
  erreur, et la teinte de danger est réservée à ce qui échoue ou détruit (§1, §5.31 pour la pilule
  « clôturé », §5.41 pour la séquence vide). C'est le seul endroit du produit où `--color-white` se
  pose sur un aplat de marque hors d'un bouton primaire, et c'est exactement l'emploi que le §1 lui
  réserve.

- **IL EST ABSENT TANT QUE LE COMPTE N'EST PAS CONNU, et absent à zéro** — la règle du §5.31 pour
  le badge de l'onglet « À saisir », reprise sans changement et pour ses deux motifs : un « 0 »
  pendant la lecture affirmerait que tout est lu alors que rien n'a été lu, et à zéro l'absence dit
  déjà ce que le chiffre répéterait.

- **AU-DELÀ DE 99, LA PASTILLE ÉCRIT « 99+ », ET LE NOM ACCESSIBLE GARDE LE COMPTE EXACT.** Un
  badge à quatre chiffres déformerait la cloche ; une troncature qui ne serait nulle part rattrapée
  serait une donnée perdue. C'est la règle du §5.15 pour l'empreinte tronquée à douze caractères —
  l'œil reçoit la forme, la technologie d'assistance reçoit la valeur.

- **SANS SESSION, LA CLOCHE N'EST PAS RENDUE** — **sans objet depuis `CRM-092` T9** : sans session,
  aucune coquille n'est rendue (§5.12). La règle d'origine disait : l'en-tête rend « Se connecter » à
  sa place ; une cloche offerte à un anonyme annoncerait une boîte qu'aucune session ne peut remplir.

- **LE PANNEAU EST ANCRÉ À LA CLOCHE, DANS LE FLUX DU DOCUMENT — AUCUNE MODALE.** Le §5 n'en
  déclare aucune, et `CRM-043` puis `CRM-075` l'ont tranché deux fois. Surface `--color-surface`,
  `--radius-lg`, bordure `--color-border`, `--shadow-card-hover`, largeur bornée à `40ch` — celle
  d'une colonne de prose courte, une ligne portant un extrait de phrase. Il se ferme par `Échap`,
  par un clic hors de lui, et par la cloche.

- **LA CLOCHE RESTE RENDUE PENDANT QUE LE PANNEAU EST OUVERT**, et c'est l'écart avec le §5.3
  quater — « le panneau remplace la commande, il ne s'y ajoute pas ». Le motif : elle est l'**ancre
  visuelle** du panneau et porte son `aria-expanded` ; la démonter ferait sauter la largeur de
  l'en-tête et laisserait le focus sur un bouton disparu. C'est la situation du §5.27, où la
  commande reste montée : **le retour du focus n'a donc pas à être différé**, et aucune
  temporisation n'est écrite (`CLAUDE.md` §18).

- **UNE NOTIFICATION EST UNE LIGNE, PAS UNE CARTE.** C'est la distinction que le §5.11 a posée pour
  le fil — « l'un est une parole, l'autre un fait » — et elle vaut ici : une notification **date un
  fait**. Hauteur libre, bordure basse `--color-border`, survol `--color-hover`, aucune zébrure : la
  liste plate du §5.18, dont les lignes gagnent de la hauteur pour porter leur extrait, comme celles
  du §5.21.

- **L'ÉTAT DE LECTURE SE REND PAR LA FORME, JAMAIS PAR LA PLACE.** Une ligne non lue porte un
  **liseré gauche de 3 px `--color-brand`** et son libellé en graisse moyenne ; une ligne lue n'en
  porte pas. C'est le liseré de la carte de board (§5.1) tourné d'un quart de tour, celui-là même
  que le §5.7 quater emploie déjà — aucun jeton n'est ajouté. **Le §1 est tenu par un MOT** : le nom
  accessible du bouton de marquage dit « Marquer comme lue » ou « Marquer comme non lue », et
  l'information ne repose donc jamais sur le seul liseré.

- **L'ORDRE EST LE PLUS RÉCENT EN HAUT, ET C'EST L'INVERSE DU §5.10.** L'écart est **voulu** et
  écrit ici pour qu'on ne l'aligne pas par habitude : une conversation se lit dans le sens où elle
  s'est tenue, une boîte de réception se lit en commençant par ce qui vient d'arriver. **Les non-lues
  ne remontent pas** : un second critère de tri ferait sauter une ligne d'un endroit à l'autre au
  moment précis où on vient de la marquer.

- **LA LIGNE PORTE TROIS CHOSES ET UN LIEN** : l'auteur avec son avatar 24 px — celui du §5.10 —,
  l'extrait du propos borné à l'affichage, et l'affaire en **pilule « Track › Channel »** du §5.29,
  réemployée sans copie. La date est **absolue et en donnée technique** (§2), comme celle d'un
  commentaire (§5.10). **Le titre de l'affaire est le lien**, jamais la ligne entière : la cible du
  clic doit être la cible annoncée (§5.9, §5.13).

- **UNE LIGNE DONT LE COMMENTAIRE N'EST PLUS LISIBLE GARDE SA PLACE, SANS AUTEUR NI EXTRAIT.** Elle
  conserve l'affaire, la date et le lien. Elle **ne dit ni** que le propos a été supprimé **ni**
  qu'il est devenu illisible : les deux causes sont indistinguables, et les nommer divulguerait ce
  que la seconde cache — la règle du §5.39 pour un rendu à zéro ligne, et du §5.33 pour ce que
  l'écran ne montre pas. C'est le cas normal d'un propos retiré, pas une panne.

- **LE MARQUAGE EST SON PROPRE BOUTON, DISCRET COMPACT, SUR LA LIGNE**, avec les icônes `MailOpen`
  et `Mail` — deux visages, un seul rendu à la fois, le patron du §5.15 pour `Archive` /
  `ArchiveRestore`. **Le clic sur le lien ne marque rien** : suivre un lien et marquer lu sont deux
  gestes, et les fondre ferait disparaître du compteur une notification qu'on a effleurée en visant
  autre chose. Aucune de ces deux icônes ne sert ailleurs dans le produit (§9).

- **LA LIGNE NE CHANGE QU'APRÈS LA RÉPONSE DU SERVEUR** — le marquage n'est **pas** optimiste,
  contrairement au déplacement d'une card (§6). C'est la règle du §5.3 sexies pour la mise en
  sommeil, et pour son motif exact : le geste change aussi le **compteur**, visible ailleurs sur
  l'écran, et une annulation ferait clignoter deux endroits à la fois.

- **L'ISSUE « SANS EFFET » EST DITE**, comme aux §5.25, §5.27, §5.28 et §5.40, et pour la même cause
  structurelle : la clause `USING` filtre en silence et le serveur rend `204` sans erreur. Le
  message vit **sous la liste**, `role="alert"`, jamais en tête du panneau, et il **survit à la
  relecture** — la place que le §5.21 lui donne déjà.

- **AUCUN FILTRE, AUCUNE PAGINATION, AUCUN « TOUT MARQUER COMME LU ».** Les trois absences sont
  motivées au §23.3 de la spécification. **La troncature est ÉCRITE** quand la liste est pleine —
  « les 20 plus récentes » —, jamais laissée à deviner : c'est la règle du §5.15 pour le plan de
  remappage, où « 3 affaires listées sur 13 » s'écrit en toutes lettres.

- **L'ÉTAT VIDE N'OFFRE AUCUNE ACTION, ET SON MESSAGE DIT QUE L'ÉTAT EST SAIN** — l'écart au §5.8
  que la corbeille (§5.16), le carnet (§5.19) et les affaires figées (§5.37) prennent déjà. « Aucune
  notification » est une bonne nouvelle, pas un manque.

- **LE PANNEAU EST UNE RÉGION NOMMÉE, ET SON OUVERTURE DÉPLACE LE FOCUS DANS LUI** (§5.13). `Échap`
  le referme depuis n'importe lequel de ses contrôles et rend le focus à la cloche — la règle du
  §5.29 tranche 2 g pour les trois surfaces de la liste des tableaux, reprise sans changement.

- **SOUS LE PALIER `md`, LE PANNEAU OCCUPE LA LARGEUR DISPONIBLE MOINS 16 px DE MARGE.** `md` et
  jamais `sm`, qui est un variant inconnu que Tailwind supprime en silence (§11, §5.20). **La page
  ne défile jamais horizontalement** (§7).

- **IL EST ANCRÉ À L'EN-TÊTE, ET NON À LA CLOCHE, ET C'EST UN DÉFAUT TROUVÉ EN REGARDANT UNE
  CAPTURE** (`CLAUDE.md` §16, `docs/captures/CRM-064/notifications-panneau-sm-390.jpg`, 2026-08-26).
  Cette entrée écrivait « aligné sous la cloche et jamais débordant à droite » : elle ne parlait que
  d'un bord. Ancré sur la cloche, le panneau alignait son bord **droit** sous elle, si bien qu'à
  390 px sa largeur le faisait sortir de l'écran **par la gauche** — la moitié de la ligne était
  hors cadre. L'en-tête occupant toute la largeur, l'y ancrer borne le panneau des **deux** côtés.
  La règle vaut pour **toute** surface flottante ancrée à un contrôle proche d'un bord : le repère
  de positionnement est le conteneur pleine largeur, jamais le contrôle.

  **La preuve de débordement ne le voyait pas non plus**, et c'est la seconde moitié de la leçon :
  `scrollWidth > clientWidth` ne mesure qu'un débordement à **droite**, une coordonnée négative
  n'engendrant aucun défilement. Toute preuve de palier portant sur une surface flottante mesure
  désormais son **cadre** — bord gauche ≥ 0, bord droit ≤ largeur de la fenêtre.

- **LA LIGNE SE REPLIE, ELLE NE TRONQUE NI LE NOM NI LE TITRE, ET C'EST UN SECOND DÉFAUT TROUVÉ SUR
  LA MÊME CAPTURE.** Écrite d'abord avec le titre de l'affaire, sa pilule et le bouton de marquage
  sur une seule ligne, elle rendait « Refonte d… » dans une colonne de `40ch` où la pilule,
  `shrink-0`, prenait toute la place : le lien ne nommait plus l'affaire qu'il ouvre. La phrase de
  mention, elle, rendait « Camille Aubert vous a ment… », coupant le nom de la personne qui écrit —
  c'est-à-dire l'information même de la ligne. **Le titre occupe donc sa propre ligne**, et la
  phrase **se replie**. C'est le repli d'une liste plate (§5.21, §5.37) : la réponse au manque de
  place est de gagner de la hauteur, jamais de tronquer une donnée. L'ellipse du §5.9 est la règle
  d'un **tableau**, qui se balaye en diagonale ; un panneau de `40ch` n'en est pas un.

- **Aucune couleur, aucun jeton nouveau** : la surface emprunte au §5.18 sa liste plate, au §5.29 sa
  pilule de channel, au §5.10 son avatar et sa date, au §5.1 son liseré, au §5.5 ses variantes et au
  §5.8 ses états. **Trois icônes Lucide nouvelles** — `Bell`, `Mail`, `MailOpen` —, aucune ne
  servant déjà un autre objet (§9).

### 5.44 Sélecteur de mentions du composeur — `CRM-064`

Le contrôle par lequel un auteur choisit qui son commentaire mentionne. Spécifié avant code,
`docs/SPEC-notifications.md` §33 à §36 ; les règles ci-dessous ne disent que de quoi il a l'air.

**Il vit DANS le composeur du fil (§5.10, §5.11), sous la zone de saisie et au-dessus du bouton de
publication.** Ce qu'il choisit part avec le commentaire et disparaît avec lui ; le poser dans
l'en-tête du panneau le ferait passer pour un filtre du fil (§5.11).

- **CE N'EST PAS UN `select`, ET L'ÉCART AVEC LE §5.22 EST MOTIVÉ.** Là-bas le choix est unique, et
  un `select` natif porte la recherche au clavier, le rendu du système et le focus visible sans une
  ligne de code. Ici le choix est **multiple** : un commentaire peut mentionner plusieurs personnes.
  `<select multiple>` est le contrôle que les plateformes rendent le plus mal — sélection à la
  souris destructrice, hauteur illisible sous le palier `md` —, et le §8 exige mieux. Le sélecteur
  est un **`fieldset` de cases à cocher**, une par personne, avec sa `legend`.

- **IL EST REPLIÉ PAR DÉFAUT, ET SA COMMANDE PORTE LE COMPTE.** Bouton discret compact, icône
  `AtSign`, `aria-expanded` et `aria-controls` — le patron du §5.13. Le libellé porte le nombre de
  personnes cochées, parce qu'un auteur qui replie le sélecteur ne saurait plus, sinon, qui son
  commentaire mentionne. `AtSign` ne sert nulle part ailleurs dans le produit (§9), et c'est la
  seule apparition de la syntaxe `@` : elle est un **signe**, jamais une saisie (§4.4 de la
  spécification).

- **LA LISTE N'EST LUE QU'À LA PREMIÈRE OUVERTURE**, jamais au chargement de la fiche — la règle du
  §5.7 ter pour la liste des responsables, et pour le même motif mesuré : la plupart des visites
  d'une affaire ne mentionnent personne.

- **LES QUATRE ÉTATS SONT TRAITÉS (§5.8), ET LE VIDE N'EST PAS UNE PANNE.** Chargement : `aria-busy`
  et aucune case. Erreur : la mention et son **action de reprise**, qui relit la liste. Vide :
  « personne d'autre ne peut lire cette affaire », **sans action** — l'écart au §5.8 que prennent
  déjà la corbeille (§5.16) et le carnet (§5.19). Peuplé : les cases, dans l'ordre du serveur.

- **UNE CASE PORTE UN NOM ET UN AVATAR**, réemployant `Avatar` (§5.4) et la présentation d'identité
  du §5.10. Le nom est une **donnée**, jamais une traduction (§10). Aucune case ne porte de niveau
  d'accès ni de rôle : la liste dit qui peut être mentionné, jamais pourquoi — nommer la cause
  ferait du sélecteur un moyen de sonder les droits d'autrui (§6 de la spécification).

- **L'APPELANT N'EST JAMAIS DANS SA PROPRE LISTE**, et c'est la base qui l'en retire (§34.3 de la
  spécification). L'écran ne prévoit **aucun** rendu pour ce cas : écrire un repli pour un état que
  la base interdit enseignerait qu'il peut arriver — la règle du §5.43 pour la ligne dont l'affaire
  est illisible.

- **LE REFUS PARTIEL EST NOMMÉ, ET IL NOMME LES PERSONNES.** Quand le commentaire est publié mais
  qu'une mention est refusée, l'alerte vit **sous le composeur**, `role="alert"`, et écrit qui n'a
  pas été mentionné et pourquoi. C'est la place et la forme que le §5.10 donne au refus de
  publication, et la règle des trois issues du §5.43 : un succès partiel n'est ni un succès, ni un
  échec, et le confondre avec l'un ou l'autre ferait croire à un effet qui n'a pas eu lieu.

- **APRÈS UN REFUS PARTIEL, LE BROUILLON EST VIDÉ ET LE SÉLECTEUR NE GARDE QUE LES REFUSÉS.** C'est
  l'écart assumé avec le §5.10, qui conserve le texte après un refus : ici le commentaire **existe**,
  et le reproposer ferait publier deux fois le même propos. Ce qui reste coché est exactement ce
  qu'il reste à faire.

- **LE SÉLECTEUR NE DÉSACTIVE RIEN ET N'EXIGE RIEN.** Le bouton de publication reste gouverné par le
  seul corps du commentaire (§5.10). Mentionner est facultatif ; un composeur qui exigerait un choix
  changerait le geste que `CRM-043` a livré.

- **Aucune couleur, aucun jeton nouveau.** Le contrôle emprunte entièrement au §5.7, au §5.10 et au
  §5.13.

### 5.45 Écran des préférences de notification — `CRM-064`

L'écran par lequel une personne décide de ce qu'elle reçoit. Spécifié avant code,
`docs/SPEC-notifications.md` §41 à §49 ; les règles ci-dessous ne disent que de quoi il a l'air.

**Il vit sous `/reglages/notifications`, et c'est la PREMIÈRE section PERSONNELLE de `/reglages`.**
Les sections existantes administrent l'instance — arborescence, workflows, catalogue, comptes et
identités de messagerie, modèles, séquences, corbeille, état de la messagerie. Celle-ci n'administre
rien : elle règle **le compte de qui la regarde**. L'index de `/reglages` la place donc **en
dernier**, et son texte secondaire dit ce qu'elle règle — « ce que vous recevez » — là où les autres
disent ce qu'elles configurent. Elle n'est **pas** réservée à l'administratrice : les trois profils
l'ouvrent, et c'est la première entrée de `/reglages` dont ce soit le cas.

- **UNE LIGNE PAR TYPE DE NOTIFICATION, ET IL N'Y EN A QU'UN.** Une case à cocher par type, son
  libellé, et une phrase secondaire disant ce que le type recouvre. Le patron est celui du §5.13
  pour l'étiquette et le focus, et la case emprunte au `fieldset` du §5.44 sans en reprendre le
  repli : il n'y a rien à replier.

- **LA CASE DIT CE QU'ON REÇOIT, JAMAIS CE QU'ON COUPE.** « Recevoir les mentions », cochée par
  défaut. Une case « Couper les mentions » demanderait de cocher pour obtenir moins, et une case
  cochée voudrait dire une notification en moins : la double négation est une faute de lisibilité
  que le §10 interdit. L'état par défaut du produit — recevoir — est donc l'état **coché**, ce que
  le §43.4 de la spécification pose en base par l'absence de ligne.

- **AUCUNE CASE POUR UN CANAL QUI N'EXISTE PAS.** Ni « par email », ni « résumé quotidien » : le
  §42.1 de la spécification le mesure, aucun canal sortant n'existe. Une case qui ne commande rien
  est la **commande morte** du §5.10, et ici elle serait pire qu'inerte — elle promettrait un email.
  *Depuis `CRM-069` T5, le récapitulatif quotidien existe et a sa case, sous « Par email » (§5.74) ; la règle reste
  vraie pour tout autre canal.*

- **LA CASE MESURE 24 px, COMME TOUTE CASE DU PRODUIT (§5.7 bis), ET PORTE L'ACCENT `--color-brand`.**
  Elle mesurait 16 px et citait `--color-primary`, jeton déclaré nulle part : la case prenait la
  couleur par défaut du navigateur (INC-251, corrigé le 2026-09-24). Sa ligne garde la hauteur
  `--size-target`, et son libellé reste sa cible étendue.

- **LA MENTION D'ÉTAT S'ALIGNE SUR LE LIBELLÉ DE LA CASE, À 36 px** — la case (24 px) plus son écart
  (12 px). Valeur arbitraire assumée (§5.29) : écrite d'abord `pl-7` / `ml-7`, hors de l'échelle
  close, la classe n'était pas engendrée et les trois mentions se collaient au bord gauche (INC-231) ;
  28 px ensuite, le temps que la case mesure encore 16 px.

- **L'ÉCRAN ÉCRIT IMMÉDIATEMENT, SANS BOUTON « ENREGISTRER », ET C'EST LE MODE DU §5.7 ter.** Un
  réglage à une seule valeur n'a rien à valider, et un bouton d'enregistrement y ajouterait un état
  intermédiaire — « modifié, non enregistré » — que rien ne justifie. Les six règles du §5.7 ter
  s'appliquent **telles quelles**, et deux méritent d'être redites ici parce qu'on les enfreint par
  réflexe : la mention d'état vit **sous la case**, jamais en tête d'écran ; et **la case n'est
  jamais désactivée pendant l'envoi** — un contrôle désactivé perd le focus du clavier, ce que le
  §5.13 interdit.

- **LA CASE NE SE COCHE QU'APRÈS LA RÉPONSE, jamais par anticipation optimiste.** Le §46.3 de la
  spécification rend cela possible en faisant rendre la **ligne retenue** par la RPC : l'écran
  affiche ce que la base porte, jamais ce qu'il croyait envoyer. Une case cochée par anticipation
  puis décochée par un refus serait un état que l'utilisateur a vu et qui n'a jamais existé.

- **LES QUATRE ÉTATS SONT TRAITÉS (§5.8), ET IL N'Y A PAS D'ÉTAT VIDE.** Chargement : `aria-busy`
  et **aucune case rendue** — l'état d'une case n'est pas connu avant la lecture, et en rendre une
  cochée « en attendant » afficherait un état que la base n'a pas confirmé. Désactiver une case déjà
  rendue serait pire encore : le §5.7 ter l'interdit. Erreur de lecture : la mention et son
  **action de reprise**. Erreur
  d'écriture : la mention de refus du §5.7 ter, sous la case, qui **ne l'efface pas** et laisse la
  case à l'état que la base porte. Peuplé : les cases. L'état vide n'existe pas : la liste des types
  est **fixe**, elle ne vient pas du serveur.

- **AUCUNE COULEUR, AUCUN JETON NOUVEAU.** L'écran emprunte au §5.7 ter, au §5.8 et au §5.13.

- **CLAVIER DE BOUT EN BOUT (§8).** La navigation atteint chaque case par tabulation, l'espace la
  bascule, et le focus **reste sur elle** pendant et après l'écriture. C'est la conséquence directe
  de la règle du §5.7 ter qui refuse de désactiver le contrôle : une case qui perdrait le focus en
  se réactivant obligerait à retabuler pour se corriger.

### 5.46 Palette de recherche de l'en-tête — `CRM-065`

**La surface que le §4 annonce depuis `CRM-000`** — « En-tête : fil d'Ariane · **recherche · Cmd+K** ·
profil » — et que rien ne rendait, faute de moteur. Le moteur est livré par la tranche 1 de
`CRM-065` ; cette entrée dit de quoi sa surface a l'air. Spécifiée avant code,
`docs/SPEC-recherche.md` §12 à §14.

**Elle vit dans l'en-tête, entre le fil d'Ariane et le contexte d'espace de travail**, à la place
exacte que le §4 lui donne. L'ordre de la ligne devient : fil d'Ariane, **recherche**, contexte,
cloche, identité. Le §5.43 a posé le sens de la fin de cette ligne ; la recherche vient **avant**
parce qu'elle porte sur le produit entier, et non sur l'utilisateur.

- **AUCUNE MODALE, ET C'EST LE CAS OÙ L'ON EST LE PLUS TENTÉ D'Y DÉROGER.** Le §5 n'en déclare
  aucune, et `CRM-043`, `CRM-075`, `CRM-079`, `CRM-060` puis `CRM-064` l'ont tranché **cinq** fois.
  L'usage du marché veut une fenêtre centrée sur un voile ; la palette n'en est pas une, et le motif
  n'est pas la conformité : **le voile cacherait l'écran d'où l'on cherche**. C'est le raisonnement
  du §5.23 — « une modale recouvrirait la liste que l'on vient de lire, or cette liste est
  précisément ce qui dit si le contact existe déjà » — dans son cas le plus général : on cherche
  **depuis** quelque part, et ce quelque part est le contexte de ce qu'on cherche. Le panneau est
  donc ancré, dans le flux, sur le patron entier du §5.43 — surface `--color-surface`,
  `--radius-lg`, bordure `--color-border`, `--shadow-card-hover`.

- **ANCRÉ À L'EN-TÊTE, JAMAIS AU CHAMP**, et la règle est déjà payée : le §5.43 l'a apprise en
  regardant une capture — « le repère de positionnement est le conteneur pleine largeur, jamais le
  contrôle ». Sous `md` le panneau s'étend d'un bord à l'autre moins 16 px de marge ; à partir de
  `md` il retrouve une colonne bornée. `md` et jamais `sm`, qui est un variant inconnu que Tailwind
  supprime en silence (§11, §5.20).

- **LE CHAMP EST UN `input type="search"` AVEC SON LIBELLÉ, jamais un bouton qui ouvre un champ.** Un
  champ visible dit ce qu'on peut faire ; un bouton demanderait d'apprendre qu'il en cache un. Il
  suit le §5.7 — 40 px de haut, bordure `--color-border`, focus `--color-brand` — et porte l'icône
  `Search` en `aria-hidden`, la seule icône nouvelle de cette surface (§9), qui ne sert nulle part
  ailleurs. **Son libellé est visuellement masqué, jamais retiré** (§12.3) : l'icône et la place
  disent déjà ce qu'il est, et un libellé visible dans une ligne d'en-tête déjà dense pousserait le
  titre de route hors du cadre (§12.2).

- **LE RACCOURCI EST ÉCRIT DANS LE CHAMP, EN PASTILLE `kbd`**, à droite, `--color-hover` /
  `--color-text-3`, `--text-xs`, `--radius-sm`. Un raccourci qu'aucun écran n'enseigne n'existe que
  pour qui le connaît déjà. Elle est `aria-hidden` — le nom accessible du champ le dit en toutes
  lettres —, et **elle disparaît dès que le champ porte du texte** : elle occuperait la place de ce
  qu'on écrit. Sous `md` elle n'est **pas rendue** : il n'y a pas de clavier à qui l'enseigner, et
  la place manque.

- **SOUS `lg`, LA COMMANDE À ICÔNE DONNE LE FOCUS AU CHAMP, sans autre geste** (INC-284) : le champ n'est affiché qu'au rendu qui suit l'ouverture, et le focus est posé à ce rendu — `Échap`, que le champ écoute, referme alors la palette. Un focus demandé dans le tour de l'ouverture tomberait sur un élément masqué.

- **LE FOCUS NE QUITTE JAMAIS LE CHAMP, ET C'EST CETTE RÈGLE QUI DÉCIDE LA FORME.** Les flèches
  déplacent un **résultat actif**, pas le focus : l'utilisateur corrige son terme en permanence,
  c'est le geste même d'une palette, et un focus descendu dans la liste ferait perdre la frappe
  suivante. Le champ est donc une `combobox` — `role="combobox"`, `aria-expanded`, `aria-controls`,
  et `aria-activedescendant` désignant la ligne active —, la liste une `listbox`, et chaque ligne
  une `option` portant son `id`. **C'est le premier `aria-activedescendant` du produit**, et il est
  employé parce qu'aucun autre patron ne tient les deux exigences à la fois.

  *Écart assumé avec le §5.44*, qui refuse un patron ARIA composite pour un `fieldset` de cases : là
  le choix est **multiple** et sans urgence de frappe ; ici il est **unique** et se fait en tapant.

- **LE RÉSULTAT ACTIF SE MARQUE PAR UN FOND `--color-brand-soft` ET UN LISERÉ GAUCHE DE 3 px
  `--color-brand`** — le liseré de la carte de board (§5.1) tourné d'un quart de tour, celui du
  §5.7 quater et de la ligne non lue du §5.43. **Aucun jeton n'est ajouté.** Le §1 est tenu par
  `aria-activedescendant`, qui porte l'information indépendamment du visuel, et par le survol, qui
  emploie `--color-hover` et ne se confond donc pas avec l'état actif.

- **UNE LIGNE EST UNE LIGNE, PAS UNE CARTE** — la distinction du §5.11 et du §5.43. Elle porte,
  dans cet ordre : la **pilule de famille**, le **titre**, le **sous-titre**, puis l'**extrait**
  quand il existe. Hauteur libre, bordure basse `--color-border`, survol `--color-hover`, aucune
  zébrure : la liste plate du §5.18.

- **LA FAMILLE EST UNE PILULE NEUTRE PORTANT UN MOT, jamais une icône seule ni une teinte** (§1,
  §9). « Affaire », « Contact », « Organisation », « Commentaire », « Message » —
  `--color-hover` / `--color-text-2`, `rounded-full`, `--text-xs` (§5.6). Cinq icônes muettes
  demanderaient une légende ; cinq couleurs feraient porter par la teinte une information que le mot
  donne. **Elle est en TÊTE de ligne** et non en fin, contrairement à la pilule de channel du
  §5.36 : elle dit **de quoi il s'agit** avant de dire lequel, et une liste qui mélange cinq natures
  se lit dans cet ordre-là.

- **L'EXTRAIT EST DU TEXTE PUR, ET IL TIENT SUR UNE LIGNE.** Le §6.5 de la spécification le rend
  déjà replié et sans balise, mesuré ; l'écran l'affiche en `--text-sm` `--color-text-2` avec une
  ellipse. C'est le seul endroit de cette surface où l'ellipse du §5.9 s'applique plutôt que le
  repli du §5.21 : l'extrait est un **échantillon**, pas une donnée dont la troncature perdrait
  quelque chose. **Le titre et le sous-titre, eux, se replient** — ils nomment l'objet, et le §5.43
  a déjà payé ce défaut en regardant une capture : « le lien ne nommait plus l'affaire qu'il ouvre ».
  *`CRM-112` T6, écrit le 2026-11-05 avec le code, après relecture intégrale de ce document le même jour* : une affaire
  trouvée par un champ de l'affaire porte l'extrait « libellé : texte » — « SIRET : 552 100 554 » —, composé par la base
  (`docs/SPEC-recherche.md` §6.5). Il se rend comme tout extrait, sur une ligne, en ellipse : aucune forme nouvelle.

- **UNE LIGNE SANS DESTINATION RESTE RENDUE, SANS LIEN.** Elle garde son titre, son sous-titre et
  son extrait ; elle n'est ni cliquable, ni atteignable par `Entrée`, et une mention en `--text-xs`
  `--color-text-3` dit que l'objet n'est pas atteignable. C'est la règle du §5.37 pour une affaire
  figée que la seconde lecture n'a pas rapportée, et du §5.32 pour une affaire sans slug : la
  masquer retrancherait un résultat de la liste qui existe pour les montrer ; lui donner un lien
  vers une adresse incomplète mènerait à un écran que l'utilisateur croirait cassé.

- **LES QUATRE ÉTATS DU §5.8 SONT TRAITÉS, PLUS L'ÉTAT D'ARRIVÉE, QUI N'EST PAS UN VIDE.** Terme
  vide : **aucune liste**, et une phrase qui dit ce que la recherche cherche — cinq familles nommées.
  Erreur : la mention et son **action de reprise**, qui rejoue la même recherche. Vide :
  « aucun résultat pour ce terme », **sans action** — l'écart au §5.8 que le §5.16, le §5.19, le
  §5.37 et le §5.43 prennent déjà, et le message dit que la recherche a **abouti**, pas qu'elle a
  échoué.

- **LA LISTE PRÉCÉDENTE RESTE AFFICHÉE PENDANT LA RECHERCHE SUIVANTE**, sous `aria-busy`, et c'est
  un second écart au §5.8 **motivé**. Le squelette reste réservé au **premier** chargement — la
  règle exacte du §5.29 tranche 2 c —, seul moment où il n'y a rien à montrer. Une frappe arrivant
  200 ms après la précédente (`docs/SPEC-recherche.md` §13.3), remplacer la liste par un squelette à
  chaque lettre la ferait **clignoter**, ce que le §6 interdit.

- **LA TRONCATURE EST ÉCRITE, jamais laissée à deviner** : « 20 résultats affichés » sous la liste
  quand elle est pleine, en `--text-xs` `--color-text-3`. C'est la règle du §5.43 pour « les 20 plus
  récentes » et du §5.15 pour « 3 affaires listées sur 13 ».

- **SANS SESSION, LE CHAMP N'EST PAS RENDU** — **sans objet depuis `CRM-092` T9** : sans session,
  aucune coquille n'est rendue (§5.12). La RPC refuse toujours l'anonyme par le **privilège**.

- **`ÉCHAP` REFERME ET REND LE FOCUS**, un clic hors du panneau le referme sans rendre le focus — la
  distinction que le §5.43 fait entre fermer et annuler, reprise sans changement.
- **LE FOCUS QUI QUITTE LA PALETTE LA REFERME, sans être rendu** — *ajouté le 2026-09-29, INC-260,
  décision 612*. Traverser l'en-tête au clavier ouvrait le panneau, qui restait par-dessus la barre
  d'onglets jusqu'à `Échap` : trouvé en regardant la capture d'un parcours au clavier seul
  (`CLAUDE.md` §16). Le focus peut circuler DANS la palette — du champ à l'action de reprise — sans la
  refermer ; et le panneau ne prend pas le focus à la souris, pour que la sortie de focus ne le ferme
  pas avant qu'un clic sur un résultat n'arrive (`docs/SPEC-recherche.md` §14.3).
  *Précisé le 2026-11-29 (`CRM-130` T4, décision 1059) : **le panneau n'est pas un arrêt de tabulation**
  (`tabIndex={-1}`).* Un conteneur qui défile (`overflow-y-auto`) et ne porte aucun élément focalisable
  devient, dans Chromium, un arrêt de tabulation à lui seul : dès que les résultats dépassent `70vh` (six
  lignes au palier 1440 × 900, constaté quand le jeu de démonstration a gagné une affaire « Sogexia »),
  `Tab` depuis le champ le prenait pour cible, le focus restait dans le panneau et la sortie de focus ne
  le refermait plus. Tout conteneur défilant sans enfant focalisable porte la même règle.

- **LE PANNEAU N'A NI BARRE DE TITRE, NI COMMANDE DE FERMETURE, et c'est l'écart au §5.43 qu'il faut
  écrire pour qu'on ne le recopie pas sans son motif.** Le panneau de notifications en porte une
  parce que sa cloche est une icône : sans elle, rien à l'écran ne dirait comment refermer ce qui
  vient de s'ouvrir. Ici **le champ reste rendu au-dessus du panneau**, il porte son
  `aria-expanded`, et il est le geste même qui l'a ouvert : une commande « Fermer » dupliquerait
  `Échap` et le clic hors du panneau à l'endroit exact où l'on veut continuer à taper. Un titre
  serait pire encore — il répéterait le libellé du champ, à trois lignes de lui.

- **SOUS `lg`, LE CHAMP CÈDE LA PLACE AU TITRE DE ROUTE ET DEVIENT UNE COMMANDE À ICÔNE**, cible
  `--size-target`, nom accessible complet (§12.3). C'est le §12.2 appliqué : l'ordre de sacrifice
  de l'en-tête ne touche jamais le titre de la route, et un champ de saisie à 390 px le pousserait
  hors du cadre. La commande ouvre le **même** panneau, qui occupe alors la largeur disponible moins
  la marge. **La page ne défile jamais horizontalement** (§7).

  **`lg` ET NON `md`, ET C'EST UN DÉFAUT TROUVÉ EN REGARDANT LA CAPTURE D'UNE AUTRE UNITÉ**
  (`CLAUDE.md` §16, `docs/captures/CRM-076/workflows-md-900.jpg`) : à 900 px, un champ de `28ch`
  laissait au titre « Éditeur de workflows » de quoi rendre **« Édit… »**. Un titre présent et
  illisible ne vaut pas mieux qu'un titre absent, et le §12.2 le range parmi ce qui ne se sacrifie
  pas. **La règle vaut au-delà de ce champ** : le seuil auquel un occupant de l'en-tête doit céder
  se mesure sur le **titre de route le plus long du produit**, jamais sur celui de l'écran qu'on a
  sous les yeux.

- **LA COMMANDE DISPARAÎT PENDANT QUE LE CHAMP EST OUVERT, ET CE PARAGRAPHE ÉTAIT INCOMPLET.** Il
  écrivait « la commande ouvre le **même** panneau » sans dire d'où le champ viendrait : rendu
  `hidden` sous `md` sans condition, il ouvrait **un panneau où l'on ne peut pas taper** — la
  commande morte du §5.10, dans sa forme la plus complète. Défaut trouvé **en exécutant la preuve
  de palier**, jamais à la lecture. La commande et le champ **s'excluent**, patron du §5.3 quater.

- **OUVERT SOUS `lg`, LE CHAMP PREND LA LIGNE, ET LA FIN DE L'EN-TÊTE CÈDE — contexte, cloche et
  identité comprises.** Défaut trouvé **en regardant une capture** (`CLAUDE.md` §16,
  `docs/captures/CRM-065/recherche-palette-sm-390.jpg`) : à 390 px, ces trois-là laissaient au champ
  **soixante pixels**, où l'on ne lisait plus ce que l'on venait de taper. Un champ de recherche
  dont la saisie est invisible n'est pas un champ de recherche. C'est encore le §5.3 quater — le
  panneau remplace la commande, il ne s'y ajoute pas — appliqué à une **ligne entière**, et `Échap`
  la restaure. **Le §12.2 n'est pas contredit** : il régit l'en-tête **au repos**, et la fermeture
  est le point d'accès que le §7 exige.

- **À PARTIR DE `lg`, LE PANNEAU S'ALIGNE SUR LE BORD GAUCHE DU CHAMP ; en dessous, il garde
  l'ancrage à l'en-tête.** Troisième défaut trouvé **en regardant une capture** : ancré à l'en-tête
  à 1440 px, le panneau se collait au bord **droit** alors que le champ vit au milieu-gauche, et le
  lien visuel entre la saisie et ses résultats était rompu. **Ce n'est pas une entorse à la leçon du
  §5.43** — « le repère de positionnement est le conteneur pleine largeur, jamais le contrôle » : ce
  qu'elle protège est le **bornage des deux côtés** d'une surface ancrée à un contrôle **proche d'un
  bord**, ce qu'est la cloche et ce que le champ n'est pas. Sous `md`, là où la place manque
  réellement, l'ancrage à l'en-tête est conservé. Le cadre est **mesuré aux quatre paliers**, bord
  gauche ≥ 0 et bord droit ≤ largeur de la fenêtre.

- **LE CONTENEUR DU CHAMP EST L'ÉLÉMENT FLEX DE L'EN-TÊTE, ET C'EST LUI QUI DOIT CÉDER.** Écrit
  `shrink-0`, il empêchait le champ de se comprimer **quelle que soit la classe de son enfant**, et
  l'identité de session sortait du cadre de trente-six pixels à 390 px. La règle vaut pour **toute**
  surface élastique posée dans une ligne flex : la classe qui décide est celle de l'élément flex,
  jamais celle de son contenu. **Une preuve de palier nomme le coupable** — l'élément et sa
  coordonnée droite — plutôt que de dire « ça déborde » : sans cela, elle fait chercher au mauvais
  endroit.

- **Aucune couleur, aucun jeton nouveau** : la surface emprunte au §5.43 son panneau ancré et sa
  mécanique de fermeture, au §5.18 sa liste plate, au §5.6 sa pilule neutre, au §5.1 son liseré, au
  §5.7 son champ et au §5.8 ses états. **Une seule icône Lucide nouvelle — `Search` —**, qui ne sert
  aucun autre objet (§9).

### 5.47 Occurrences d'un budget récurrent — `CRM-084` tranche 3

La sous-surface arbitrée par `docs/SPEC-costs.md` §4.1 bis (INC-173, tranchée le 2026-08-28). Ce
qu'elle **fait** est spécifié là-bas ; les règles ci-dessous ne disent que de quoi elle a l'air.
Elle vit **dans** le bloc des budgets d'un track (§5.13), et n'invente rien.

- **Le dépliage est porté par la CELLULE qui compte les occurrences**, devenue un `button` avec
  `aria-expanded` — patron du §5.13, où le dépliage est « un `button` portant `aria-expanded`,
  distinct de tout autre élément interactif de la ligne ». La cellule reste alignée à droite et garde
  la hauteur `--size-target` : le nombre ne bouge pas en devenant cliquable. Sur un budget **non
  récurrent** elle reste un texte inerte, aucune occurrence n'y étant possible.

- **Le contenu déplié vit SOUS la table, jamais dans une ligne de celle-ci.** ~~Le contenu déplié est
  une ligne de table à part entière, `<tr>` portant une `<td colSpan>` sous la ligne du budget.~~
  **RÉVISÉ le 2026-08-28, dans le même changement que le code, et le motif est écrit ici plutôt que
  tu :** la première rédaction de ce point a été faite avant relecture de `BlocBudgetsTrack.tsx`, qui
  porte depuis `CRM-084` tranche 2 une décision contraire et motivée — « un `form` inséré dans un
  `tr` casserait le modèle de tableau, et un `td` qui s'étend sur sept colonnes ferait sauter
  l'alignement que le §5.9 existe pour tenir ». Les trois surfaces déjà rendues par ce bloc — création,
  édition, confirmation de clôture — vivent donc sous la table, et faire autrement pour la quatrième
  aurait donné **deux placements** pour un même type de surface dans un même bloc. La sous-surface
  suit la règle du bloc qui l'accueille. Reste inchangé ce que cette règle protégeait : elle vit
  **dans le flux du document**, jamais en surface flottante (§5.13, « aucune modale »), une liste
  ancrée demandant un piège de focus et une gestion d'`Échap` qu'aucune unité n'a spécifiés.

- **Le budget concerné est NOMMÉ en tête de la sous-surface**, conséquence directe du point
  ci-dessus : détachée de la ligne qui l'a ouverte, elle doit dire de quel budget elle parle. Un
  panneau anonyme sous une table de dix budgets ferait remonter l'œil chercher lequel est déplié.

- **La liste des occurrences est une `ul` / `li`, pas un second tableau.** Le §5.9 régit un tableau de
  données comparables ; imbriquer une table dans une cellule de table donnerait deux grilles de
  colonnes désalignées, que l'œil lit comme un défaut de rendu. Hauteurs de ligne, séparateurs et
  survol du §5.9 — `--size-target`, bordure basse `--color-border`, `--color-hover`, aucune zébrure.

- **L'état d'une occurrence est un MOT** — « Ouverte », « Clôturée » —, jamais une teinte ni une
  opacité seules (§1, et §5.13 pour « Archivé »). La ligne close garde la même hauteur et le même
  contraste : une ligne grisée se lirait comme une panne d'affichage.

- **Le groupe d'actions est la barre de boutons discrets compacts du §5.13**, toujours visible, avec
  trois commandes et **trois icônes Lucide distinctes** : `Pencil` (renommer et doter), `Lock` /
  `LockOpen` (clôturer, rouvrir) et `Trash2` (retirer). Clôturer et rouvrir sont **deux icônes**,
  jamais la même retournée — le §5.13 a déjà tranché ce cas pour l'archivage. **Aucune icône
  nouvelle** : les quatre servent déjà ailleurs (§9).

- **Un seul élément ouvert à la fois dans le bloc**, occurrences comprises : déplier une ligne ferme
  le formulaire de budget en cours, et ouvrir un formulaire d'occurrence ferme le précédent. C'est
  l'union `Ouverture` du §5.13, étendue et non doublée — deux états concurrents laisseraient deux
  formulaires ouverts sur une même ligne.

- **Ouvrir un formulaire déplace le focus dans son premier champ ; le fermer le rend à la commande
  qui l'a ouvert** (§5.13). Le retour de focus passe par un effet, jamais par le gestionnaire
  d'annulation : au moment où celui-ci s'exécute, la commande qui a ouvert le formulaire n'existe pas
  encore dans le document et la référence vaut `null` — défaut mesuré et corrigé à `CRM-055`
  tranche 2 (décision 537, point 2).

- **Le retrait porte une confirmation dans le flux, distincte du formulaire** (§5.13) : sa propre
  question, son propre corps, et le nom de l'occurrence visé. La clôture et la réouverture n'en ont
  **pas** — elles se défont d'un clic, et le §5.13 réserve la confirmation à ce qui ne se défait pas
  ainsi.

- **Le refus est une alerte `--color-danger-soft` / `--color-danger-on-soft` avec `role="alert"`,
  placée DANS le formulaire concerné**, jamais en tête de bloc : le refus se lit près du champ qui
  l'a causé (§5.13). Le dictionnaire est fermé, `docs/SPEC-costs.md` §4.1 bis.4.

- **Les quatre états du §5.8 sont traités pour la liste elle-même** : en chargement, en erreur, la
  liste, et **« aucune occurrence » — qui n'est pas un état vide en défaut** mais l'invitation au
  seul geste qui vaille, la commande « Ouvrir une occurrence » restant offerte dans les quatre.

- **DEUX DÉFAUTS TROUVÉS PAR L'ŒIL À 390 px, ET AUCUNE ASSERTION NE LES ATTRAPAIT** (`CLAUDE.md`
  §16). Ils sont consignés ici parce qu'ils tiennent à la FORME, et que la règle qui en sort vaut
  au-delà de cette sous-surface.

  - **Le libellé — la donnée qui NOMME la ligne — sortait du cadre par la GAUCHE.** La commande de
    dépliage vit dans la cellule des occurrences, tout à droite d'une table plus large que la
    fenêtre ; la cliquer fait défiler horizontalement le conteneur de l'arborescence, et la
    sous-surface, rendue sous la table dans ce même conteneur, naissait décalée de **266 px**. La
    capture montrait « du 2026-02-01 au 2026-02-28 2500 Ouverte » **sans** « Février 2026 ». La
    ligne de base du §2.4 l'établit comme nôtre : la capture des budgets au même palier, prise avant
    cette tranche, ne défile pas. **Deux corrections, pas une** : le libellé occupe sa propre ligne
    sous `md`, et la sous-surface se ramène dans le cadre à son ouverture. **`scrollIntoView` doit
    employer `inline: 'start'` et non `'nearest'`** — mesuré : la boîte de contenu du conteneur vaut
    846 px là où la fenêtre en montre 358, la surface est donc plus large que la zone visible, et
    `'nearest'` juge qu'elle est déjà en vue puisqu'elle couvre tout le cadre.
  - **Un montant nu dans une `ul` ne dit pas de quoi il est le nombre.** La table des budgets a une
    colonne « Enveloppe » pour le dire ; une liste sans en-têtes n'a rien. Le montant porte donc un
    libellé `sr-only`, et reste visuellement le seul texte.

  **La règle qui en sort, et qui vaut pour toute surface rendue sous une table plus large que la
  fenêtre** : l'assertion de palier qui porte sur la PAGE ne voit pas un conteneur INTERNE qui
  défile. Une preuve de palier doit mesurer le cadre de la surface elle-même et **nommer le
  coupable par sa coordonnée**, faute de quoi elle est verte sur un écran illisible.

- **Aucune couleur et aucun jeton nouveaux** : la sous-surface emprunte au §5.13 sa barre d'actions,
  ses formulaires dans le flux et sa confirmation, au §5.9 ses hauteurs et ses séparateurs, au §5.7
  ses champs et au §5.8 ses états.

### 5.48 Tableau de pilotage — `CRM-066` tranche 3

`docs/SPEC-analytique.md` §7 et §8 disent ce que l'écran **lit** et ce qu'il **calcule** ; les règles
ci-dessous ne disent que de quoi il a l'air. Le §8 laissait **délibérément** la forme de l'entonnoir,
ses composants, ses paliers, son parcours clavier et ses états à cette tranche, « écrits dans
`docs/DESIGN_SYSTEM.md` **avant** sa première ligne de code ». Les voici.

**TROIS BLOCS, DANS CET ORDRE : les deux grandeurs, l'entonnoir, les mentions.** On lit ce qu'on
**espère** avant de lire **d'où** cela vient — le même ordre que la fiche de budget (§5.32), dont
l'identité précède l'histogramme et le détail ligne à ligne.

- **LES DEUX GRANDEURS SONT UNE LISTE DE DÉFINITIONS (`dl`), PAS UN TABLEAU** (§5.20, §5.32). Le
  prévisionnel pondéré et le taux de conversion sont deux couples terme / valeur qui **ne se
  comparent pas entre eux** : l'un est de l'argent, l'autre une proportion. Deux colonnes à partir
  de `md`, empilées en dessous — `md` et **jamais `sm`**, qui est un variant inconnu que Tailwind
  supprime en silence (§11, §5.20).

- **LE PRÉVISIONNEL REND UNE VALEUR PAR DEVISE, ET AUCUN TOTAL** (`docs/SPEC-analytique.md` §11.2).
  Chaque montant est une **donnée technique** (§2) — monospace, chiffres tabulaires — et son code
  devise occupe **son propre élément**, jamais un nœud de texte accolé au nombre : c'est le défaut
  « Discussion1 » du §5.11, dont le remède est écrit une fois pour tout le produit. **Une devise dont
  toutes les affaires sont closes n'apparaît pas** : « CHF : 0,00 » se lirait comme une prévision
  nulle au lieu d'une absence de prévision, et le module le garantit déjà.

- **LE TAUX PORTE SON NOM ENTIER — « Taux de conversion des affaires décidées » —, jamais « taux de
  conversion » tout court.** Le nom est la moitié de la règle : ce nombre mesure la part gagnée parmi
  les affaires **actuellement** à un nœud terminal, et non parmi les affaires entrées dans une
  période (`docs/SPEC-analytique.md` §7.1, §11.1). L'abréger à l'écran ferait dire au produit ce
  qu'il ne mesure pas.

- **ZÉRO AFFAIRE DÉCIDÉE REND UNE PHRASE, JAMAIS « 0 % ».** Un taux de 0 % dit « tout a été perdu » ;
  l'absence de toute décision ne dit rien. C'est la distinction « ne se prononce pas » / « vaut
  zéro » que le §5.18 tient pour un attribut de nœud et le §5.32 pour une enveloppe non renseignée.

- **LE TAUX EST ACCOMPAGNÉ DE SON NUMÉRATEUR ET DE SON DÉNOMINATEUR, EN TOUTES LETTRES** — « 7
  gagnées sur 8 décidées », en 13 px `--color-text-2` sous la valeur. Un pourcentage nu ne dit pas
  sur combien il porte : c'est le « chiffre qui ne dit pas ce qu'il compte » que le §5.36 refuse
  pour un badge, et **l'accord se fait par clé** (§10).

- **L'ENTONNOIR EST UN TABLEAU DU §5.9, ET NON LA LISTE PLATE DU §5.18.** Le critère est celui que le
  §5.19 applique déjà au carnet : les colonnes — nœud, genre, affaires, montant, pondéré — sont les
  **mêmes** pour chaque ligne et **se comparent** d'un nœud à l'autre, ce qui est exactement la
  lecture qu'on vient faire ici. En-tête collant, séparateurs de lignes, aucune zébrure, survol
  `--color-hover` : le §5.9 sans écart.

- **UN TABLEAU PAR DEVISE, ET SON TITRE `h2` N'EST RENDU QUE S'IL Y EN A PLUSIEURS** — la règle du
  §5.33, reprise sans changement et pour son motif exact. Deux tableaux empilés avec les mêmes
  en-têtes de colonne ne diraient pas à l'œil que le second compte des francs : la devise ne se
  lirait que dans les montants, c'est-à-dire là où on ne la cherche pas. Sur une seule devise — le
  cas attendu — le titre serait du bruit à chaque ouverture.

- **L'ORDRE DES LIGNES EST CELUI DU CATALOGUE, ET AUCUNE COLONNE N'EST TRIABLE.** C'est l'écart
  assumé avec le §5.9, qui déclare le tri d'une colonne triable : **un entonnoir est un chemin**, et
  le reclasser par montant en ferait un palmarès, où « Perdu » remonterait au-dessus de
  « Prospection ». L'ordre vient de `workflow_nodes_catalog.position`, donc de la même autorité que
  l'ordre du board (§5.2).

- **LE GENRE DU NŒUD EST UN MOT, JAMAIS UNE TEINTE** (§1) — « Ouvert », « Gagné », « Perdu » —, et ce
  sont **les mots exacts du §5.18** : c'est la même donnée, `workflow_nodes_catalog.kind`, et deux
  écrans qui la rendent ne peuvent pas la nommer de deux façons. Il n'est pas décoratif : c'est lui,
  et lui seul, qui dit pourquoi la ligne « Livré » ne figure **pas** dans le prévisionnel de la tête
  d'écran.

- **LE LIBELLÉ DU NŒUD EST UN `th scope="row"` ALIGNÉ À GAUCHE EXPLICITEMENT.** C'est la règle
  générale que le §5.30 a payée en regardant une capture : un `th` est **centré par défaut**, et
  l'alignement s'écrit sur la cellule, il ne s'hérite pas de la ligne d'en-tête.

- **LES TROIS NOMBRES SONT DES DONNÉES TECHNIQUES ALIGNÉES À DROITE** (§2, §5.9) : monospace,
  chiffres tabulaires. C'est la seule raison d'avoir des chiffres tabulaires — se comparer colonne
  par colonne.

- **LES DEUX EN-TÊTES DE MONTANT NOMMENT LA DEVISE — « Montant (EUR) » —, ET C'EST UN DÉFAUT TROUVÉ
  EN REGARDANT UNE CAPTURE** (`CLAUDE.md` §16, 2026-08-30). Le titre `h2` ci-dessus n'est rendu que
  s'il y a **plusieurs** devises ; sur une devise unique — le cas attendu, celui que l'utilisateur
  voit tous les jours — plus rien à l'œil ne disait de quelle monnaie ces nombres sont, hors le
  prévisionnel d'un bloc plus haut. C'est exactement le « montant nu dans une liste sans en-têtes »
  que `docs/SPEC-analytique.md` §7.3 refuse, transposé au tableau. **La règle générale, réemployable :
  quand un titre de regroupement est conditionnel, ce qu'il qualifie doit être nommé ailleurs de
  façon INCONDITIONNELLE** — sans quoi le cas majoritaire est précisément celui qui perd
  l'information.

- **AUCUN LIEN, ET L'ABSENCE EST ASSUMÉE.** C'est l'écart avec le §5.33, dont chaque libellé de
  track mène à ses coûts : un **nœud** n'est pas adressable — aucun écran du produit ne liste « les
  affaires de ce nœud », toutes portées confondues —, et un lien vers une adresse qui n'existe pas
  serait la commande morte du §5.10. Le §5.33 posait ce lien parce que sans lui son écran était une
  impasse ; ici il n'y a pas d'issue à offrir, et en inventer une serait pire.

- **LES DEUX MENTIONS OBLIGATOIRES VIVENT SOUS LES TABLEAUX**, en 13 px `--color-text-2`, à la place
  et dans la graduation de la mention du §5.30 — « *n* lignes sans coût réel saisi » —, qui est de la
  même nature. `docs/SPEC-analytique.md` §7.3 les impose : « *n* affaires sans montant » et « *n*
  affaires sans probabilité ». Sans elles, un prévisionnel bas se lit comme un portefeuille **pauvre**
  au lieu d'un portefeuille **mal renseigné**.

  - **Chacune n'est rendue que si son compte est non nul.** « 0 affaire sans montant » est une
    phrase qui ne dit rien, et le §5.31 a déjà tranché ce cas pour son badge.
  - **Elles TRAVERSENT LES DEVISES, et c'est licite** : ce sont des **affaires**, pas de l'argent.
    C'est exactement le motif pour lequel le module fait traverser les devises au seul compte des
    affaires décidées — il n'additionne aucune monnaie.
  - **L'accord se fait par clé** (§10), jamais par un gabarit paramétré : « les 1 affaires » est
    faux.

- **LA PORTÉE DU CALCUL EST ÉCRITE SOUS LES MENTIONS**, même place, même graduation et même motif
  qu'au §5.33 : l'entonnoir est calculé **après** la RLS (`docs/SPEC-analytique.md` §5.3), et deux
  profils lisent donc deux nombres différents sur les mêmes données — mesuré, 381 042,50 EUR contre
  344 892,50. Sans cette phrase, l'écart se lirait comme une erreur de calcul, et quelqu'un finirait
  par « corriger » la lecture. **Elle n'est pas rendue sur l'état vide**, où il n'y a aucun nombre à
  qualifier.

- **L'ÉCRAN NE NOMME JAMAIS CE QU'IL NE MONTRE PAS.** Aucune phrase ne dit « une affaire vous est
  masquée », et l'état vide ne distingue pas « aucune affaire lisible » de « aucune affaire active » :
  les deux divulgueraient par la bande ce que la RLS ferme (`docs/SPEC-permissions-rls.md` §7). C'est
  la règle que le cumul des coûts (§5.33), le canevas d'objectifs (§5.29) et les affaires figées
  (§5.37) tiennent déjà.

- **LES ÉTATS DU §5.8, ET LE REFUS N'EST PAS DÉGUISÉ EN VIDE.** Chargement : squelette à la forme du
  tableau attendu, jamais un spinner. Erreur : la mention et son **action de reprise**, qui relit
  réellement. **Refus** : la fonction est refusée à l'anonyme **par le privilège**
  (`docs/SPEC-analytique.md` §5.4), donc `401` et non zéro ligne ; l'écran l'écrit, et masquer un
  `401` en « aucune affaire » ferait lire une absence de **droit** comme un portefeuille vide.
  **Vide** : « aucune affaire active », **sans action** — l'écart au §5.8 que la corbeille (§5.16),
  le carnet (§5.19), les affaires figées (§5.37) et le panneau de notifications (§5.43) prennent
  déjà : une affaire se crée depuis un board, que cet écran ne connaît pas, et y renvoyer
  conditionnellement au rôle ferait calculer un droit à l'interface (`CLAUDE.md` §10). **Aucun espace
  de travail** : l'état que le §5.33 nomme déjà, et pour son motif — laisser le squelette serait la
  page blanche déguisée que le §5.8 refuse.

- **AUCUNE COMMANDE D'ÉCRITURE, ET L'ABSENCE EST ASSUMÉE** — la règle du §5.36 et du §5.37, tenue
  sans changement. Cet écran **mesure**, il n'agit pas (§5.14). Les trois colonnes de probabilité se
  saisissent au catalogue (§5.18), dans l'éditeur de workflows (§5.15) et dans la fiche d'affaire
  (§5.3 ter) ; un second chemin d'écriture ici en ferait une seconde définition du même geste.

- **LE PARCOURS CLAVIER EST CELUI D'UNE LECTURE, ET C'EST UNE PROPRIÉTÉ, PAS UN MANQUE.** La seule
  cible interactive de l'écran est l'**action de reprise** de l'état d'erreur, qui suit le §5.5 —
  40 px, anneau de focus `--color-brand`. Un tableau sans tri, sans lien et sans commande n'a aucun
  autre point d'entrée à offrir, et lui en inventer un violerait la règle ci-dessus. Les deux
  tableaux restent atteignables par les points de repère sémantiques du §8.

- **SOUS LES PALIERS ÉTROITS, LES TABLEAUX DÉFILENT DANS LEUR CONTENEUR**, qui porte
  `.indique-debordement-x` (§12.6) — la règle du §5.19, du §5.20 et du §5.24. Aucun `scroll-snap`,
  faute de colonne sur laquelle s'ancrer (§5.9). **La page ne défile jamais horizontalement** (§7),
  et c'est mesuré aux quatre paliers.

- **L'ENTRÉE DE BARRE LATÉRALE PORTE `Gauge`, ET ELLE SUIT IMMÉDIATEMENT « Coûts ».** Les deux
  écrans sont les deux lectures **agrégées** du portefeuille — ce qu'il a coûté, ce qu'il peut
  rapporter — et se lisent dans cet ordre ; « Ma journée » et « Affaires figées », qui les suivent,
  répondent à une autre question, « qu'est-ce qui me réclame ? ». Ce n'est pas une commodité de
  rangement, c'est le même raisonnement que le §5.37 a écrit pour sa propre place. `Gauge` ne sert
  nulle part ailleurs (§9) : elle dit l'**instrument qui mesure**, là où `ChartColumn` dit la
  comparaison de deux séries et `Goal` le but atteint. Comme le carnet, les objectifs, les coûts,
  « Ma journée » et les affaires figées, c'est une route de **premier niveau** et non une section de
  `/reglages` : un tableau de pilotage n'administre rien, il porte le travail.

- **AUCUNE COULEUR, AUCUN JETON NOUVEAU** : l'écran emprunte au §5.9 son tableau, au §5.20 sa liste
  de définitions, au §5.33 son titre de devise et sa phrase de portée, au §5.30 la graduation de ses
  mentions, au §5.5 son bouton de reprise et au §5.8 ses états. **Une seule icône Lucide nouvelle —
  `Gauge`.**

**CE QUE LA TRANCHE 3 a NE LIVRE PAS, ET QUI EST NOMMÉ PLUTÔT QUE TU** (`docs/SPEC-analytique.md`
§10) :

- **le sélecteur de portée** — track, channel — que le §8 annonce dans la chaîne de requête. Le
  module le porte déjà (`restreindre`, éprouvé), mais l'offrir demande de **nommer** les tracks et
  les channels, donc une seconde lecture que cette tranche ne fait pas. L'écran rend donc la portée
  **workspace**, et sa phrase de portée le dit en toutes lettres ;
- **la complétion par le catalogue** — le §5.1 de la spécification écrit que l'écran « compose la
  liste complète des nœuds depuis `workflow_nodes_catalog` […] et affiche zéro là où la fonction se
  tait ». Elle demande la même seconde lecture, et elle pose en outre une question que le §5.1 ne
  tranche pas : compléter **dans le tableau d'une devise** inventerait une devise à un nœud
  qu'aucune affaire n'y porte, ce que ce même §5.1 interdit à la fonction. La tranche 3 b tranchera
  la forme avant de l'écrire. Un nœud sans aucune affaire active est donc, aujourd'hui, **absent**
  des tableaux — jamais rendu à zéro, ce qui serait pire : le zéro affirmerait une mesure que
  l'écran n'a pas faite.

### 5.48 bis Tableau de pilotage — la portée et les nœuds vides, `CRM-066` tranche 3 b

Les deux manques que le §5.48 nomme ci-dessus. `docs/SPEC-analytique.md` §8 bis dit **ce que** la
tranche livre et **pourquoi** cette forme ; les règles ci-dessous ne disent que de quoi elle a l'air.
Écrites **avant** la première ligne de code de la tranche.

**LE SÉLECTEUR EST UN `select` NATIF, EN TÊTE D'ÉCRAN, AU-DESSUS DES DEUX GRANDEURS.** Il qualifie
**tout** ce qui suit — les grandeurs, les tableaux et les mentions —, et ce qui qualifie se lit avant
ce qu'il qualifie : c'est l'ordre que le §5.32 tient déjà pour l'identité d'un budget devant son
histogramme. Un `select` et non un groupe d'onglets : le nombre de portées croît avec le nombre de
channels — **six** dans le jeu de démonstration, des dizaines dans un espace réel —, et une barre
d'onglets déborderait dès le troisième track. C'est le critère déjà écrit au §5.22 pour le champ
« Channel visé ».

- **LES OPTIONS SONT GROUPÉES PAR TRACK DANS DES `optgroup`**, comme au §5.22 et pour son motif
  exact : c'est le seul moyen natif de grouper des options sans réécrire un sélecteur au clavier.
  **L'intitulé du groupe est une donnée** — le nom du track —, jamais une traduction (§10).

- **TROIS RANGS, ET UN SEUL ORDRE.** « Tout l'espace de travail » d'abord, hors de tout groupe ;
  puis, par track dans l'ordre du serveur, une option « Tout le track » **en tête de son propre
  groupe**, suivie de ses channels. L'option de track porte un libellé traduit — le nom du track est
  déjà l'intitulé du groupe.

- **CHAQUE OPTION NOMME SON TRACK, ET C'EST UN DÉFAUT TROUVÉ EN REGARDANT UNE CAPTURE**
  (`CLAUDE.md` §16, 2026-08-30). Un `select` **fermé** ne rend que le texte de l'option retenue :
  l'intitulé de son `optgroup` est **invisible** dans cet état, qui est celui que l'utilisateur voit
  en permanence. MESURÉ sur `pilotage-portee-xl-1440.jpg` : le champ affichait « Tout le track »
  sans dire **lequel**, et un nom de channel s'y lirait sans son track alors qu'il n'est unique que
  dans son track (M8). Les options portent donc « *Track* — tout le track » et « *Track* — *Channel*
  ». **C'est la règle générale du §5.48 appliquée à un second cas : quand un titre de regroupement
  est conditionnel — ici invisible dès que la liste se referme —, ce qu'il qualifie doit être nommé
  ailleurs de façon INCONDITIONNELLE.** La redondance dans la liste ouverte est le prix de la
  justesse dans la liste fermée, qui est le cas majoritaire.

- **L'ORDRE DES CHANNELS DANS UN GROUPE EST CELUI DU SERVEUR ; L'ORDRE DES TRACKS EST
  `tracks.position`.** La distinction n'est pas un détail, et elle a été **payée en exécutant la
  preuve `S9`** (`CLAUDE.md` §18) : `channels.position` est numérotée **par track** — quatre
  channels du jeu de démonstration portent `position = 1` —, si bien que le tri du serveur est
  exactement le bon **à l'intérieur** d'un groupe et **faux entre les groupes**, où il entrelace les
  tracks. MESURÉ : grouper des channels triés globalement faisait apparaître chaque track à la place
  de son premier channel, et rendait « Legacy 2023, Formation, Conseil & IA, Studio web » là où le
  produit range partout ailleurs « Conseil & IA, Studio web, Formation, Legacy 2023 ». **Deux écrans
  qui rangent la même chose la rangent de la même façon.** Le nom départage deux tracks de même
  position, sans quoi ils s'échangeraient d'un chargement à l'autre.

- **UN TRACK SANS AUCUN CHANNEL LISIBLE N'EST PAS OFFERT** — conséquence de la même lecture, et
  MESURÉE : `pipeline-2024` n'a aucun channel, et le sélecteur en rend donc **quatre** groupes pour
  **cinq** tracks. Il n'y a rien à mesurer dans un track sans channel : l'offrir rendrait une portée
  vide par construction.

- **LE SÉLECTEUR MONTRE TOUJOURS LA PORTÉE RÉELLEMENT APPLIQUÉE**, jamais celle que l'adresse
  demande. Une adresse qui nomme un track inconnu ou fermé replie sur l'espace de travail
  (`docs/SPEC-analytique.md` §8 bis.2) et le sélecteur affiche « Tout l'espace de travail ». Le repli
  n'est donc **pas silencieux à l'œil**, et l'écran n'écrit pour autant aucune erreur : « ce track
  n'existe pas » renseignerait par la bande sur ce que la RLS ferme, ce que le §5.48 interdit déjà.

- **IL PORTE UN `label` VISIBLE**, jamais un `aria-label` seul (§8) : c'est un champ de formulaire, et
  la règle du §5.22 ne souffre pas d'exception ici. Hauteur de cible, anneau de focus
  `--color-brand` (§5.5).

- **PENDANT LA LECTURE DE SA LISTE ET APRÈS SON ÉCHEC, LE CONTRÔLE EST DÉSACTIVÉ** — la dérogation
  bornée du §5.22, tenue sans changement. Ce n'est **pas** une extinction selon le rôle (§5.26) : il
  n'y a alors rien à choisir, et un `select` vide mais actif serait la commande morte du §5.21.
  L'entonnoir, lui, est rendu : la liste des portées n'est pas la condition de la lecture.

- **CHANGER DE PORTÉE N'ÉMET AUCUNE REQUÊTE ET NE RECHARGE RIEN** (`docs/SPEC-analytique.md`
  §8 bis.3). Ni squelette, ni clignotement : les lignes sont déjà là et l'écran les replie. C'est
  une propriété visible, et une preuve la fige.

- **LE CHOIX REMPLACE L'ENTRÉE D'HISTORIQUE, il n'en empile pas.** Douze essais de portée ne doivent
  pas coûter douze retours arrière pour quitter l'écran. L'adresse reste partageable : elle porte la
  portée choisie.

- **LE SÉLECTEUR SURVIT À L'ÉTAT VIDE, ET C'EST UN ÉCART DÉLIBÉRÉ AU §5.8.** Une portée sans aucune
  affaire active rend l'état vide **sous** le sélecteur, jamais à sa place : le remplacer
  enfermerait le lecteur dans une portée qu'il ne pourrait plus quitter qu'en éditant l'adresse —
  l'impasse que le §5.33 refuse. Le refus et l'erreur, eux, remplacent tout : ils ne disent rien
  d'une portée.

- **LA PHRASE DE PORTÉE NOMME LA PORTÉE COURANTE**, et remplace celle de la tranche 3 a qui
  déclarait l'espace de travail en dur. Trois phrases, une par rang, et **le nom du track ou du
  channel y est une donnée** (§10). Elle garde sa place, sa graduation et son motif : l'entonnoir
  est calculé **après** la RLS, et deux profils lisent deux nombres différents.

**LES NŒUDS VIDES SONT NOMMÉS SOUS LES TABLEAUX, SANS DEVISE ET SANS MONTANT**
(`docs/SPEC-analytique.md` §8 bis.5).

- **UNE PHRASE, PAS UN TABLEAU NI UNE COLONNE DE ZÉROS.** Ce que l'écran sait de ces nœuds est
  qu'**aucune affaire ne s'y trouve** — un compte d'affaires, qui traverse licitement les devises
  parce qu'il n'additionne aucun argent. Un « 0,00 » dans le tableau d'une devise aurait affirmé une
  mesure que l'écran n'a pas faite.

- **ELLE PREND LA PLACE ET LA GRADUATION DES DEUX MENTIONS DU §5.48** — 13 px, `--color-text-2`,
  sous les tableaux — et les suit : elle est de la même nature, une réserve sur ce que les nombres
  au-dessus ne disent pas. **Les nœuds y sont nommés dans l'ordre du catalogue**, séparés par des
  virgules, jamais triés autrement : l'entonnoir est un chemin, et l'ordre dit *où* est le trou.

- **ELLE N'EST RENDUE QUE S'IL Y EN A**, comme les deux mentions : « 0 nœud sans affaire » ne dit
  rien (§5.31). **Et jamais sur l'état vide** : quand la portée entière est vide, dire que les huit
  nœuds le sont répéterait l'état vide en le chiffrant.

- **L'ACCORD SE FAIT PAR CLÉ** (§10), jamais par un gabarit paramétré — « 1 nœuds » est faux.

- **AUCUNE COULEUR, AUCUN JETON, AUCUNE ICÔNE NOUVELLE.** La tranche emprunte au §5.22 son `select`
  et sa dérogation, au §5.30 la graduation de sa mention, au §5.8 ses états. Le §5.48 tient sans
  changement pour tout le reste.

### 5.49 Guide flottant — `CRM-094`

La seule surface du produit **positionnée hors du flux** du document. Ce qu'elle mesure et quand elle
paraît est spécifié par `docs/SPEC-onboarding.md` §10 ; ces règles ne disent que de quoi elle a l'air.
Elle reprend la liste du §5.17 telle quelle — mêmes lignes, mêmes mots d'état, même progression écrite
— : c'est le même guide, dans un autre contenant.

- **Une pastille, puis un panneau.** Réduite, c'est un `button` en bas à droite de la fenêtre : icône
  Lucide **`ListChecks`** — employée nulle part ailleurs (§9) —, et « Démarrage · 2 sur 6 ». Sous `md`,
  le libellé visible se réduit à « 2/6 », le libellé complet restant le nom accessible (§12.3). Ouverte,
  elle porte au-dessus d'elle un panneau à la largeur d'un formulaire court, `min(380px, 100vw − 32px)`,
  d'une hauteur plafonnée à `min(70vh, 560px)` et qui défile en lui-même, jamais la page.

- **Surface et relief.** `--color-surface`, bordure `--color-border`, `--radius-lg` pour le panneau et
  rayon plein pour la pastille, ombre **`--shadow-card-hover`** — le relief existant le plus marqué, parce
  que c'est la seule surface qui flotte au-dessus du contenu. Aucun jeton nouveau.

- **Position.** `fixed`, à `16 px` des bords (`12 px` sous `md`). Empilement **`z-20`** : sous le voile
  (`z-30`) et le tiroir (`z-40`) de la navigation mobile, sous les panneaux de l'en-tête (`z-40`) — un
  menu qu'on ouvre passe devant le guide, jamais derrière. Pastille visible, la zone principale reçoit
  en bas une marge égale à la hauteur de la pastille plus son écart : le dernier élément d'une liste
  n'est jamais caché dessous. **Cette réserve s'écrit `calc(--size-target + --spacing-4)`** : écrite
  d'abord `h-16`, hors de l'échelle close du §3, la classe n'était pas engendrée (§11) et la réserve
  n'existait pas — trouvé par le contrôle des classes, le 2026-09-28.

- **Non modale.** Aucun voile, aucun piège de focus, page utilisable panneau ouvert. Ouvrir place le
  focus sur le titre du panneau ; `Échap` referme et rend le focus à la pastille ; « Réduire » aussi.
  « Masquer pour la session » est un bouton secondaire à libellé, jamais une croix seule (§5.17), et
  rend le focus au contenu principal.

- **Ce qui ne bouge pas.** L'état d'une étape est un mot (§5.17) ; la progression est écrite, la barre
  `aria-hidden` ; toute cible fait au moins `--size-target`. **La pastille n'est pas une région
  vivante** : re-mesurée à chaque page, elle ferait annoncer la progression à chaque navigation. L'issue
  aboutie du geste est annoncée par la région polie (`role="status"`) que porte la liste des étapes,
  dans la page comme dans le panneau. *Corrigé le 2026-09-28 (décision 607) : ce point écrivait « la
  région polie de la coquille » ; la région est celle de la liste, qui vit dans les deux contenants.*

- **Le geste « Créer le workflow de départ »** est un bouton **primaire** sur la ligne de l'étape — le
  seul primaire du panneau, puisque c'est la seule action qui s'y accomplit plutôt que d'y mener. En
  cours, il est désactivé et dit « Création… » ; son refus s'écrit sur la ligne, en
  `--color-danger-on-soft` sur `--color-danger-soft` (§5.7).
  - **Une issue aboutie le laisse désactivé jusqu'à la re-mesure**, qui fait passer l'étape à « Fait »
    et le retire. Réactivé à la réponse, il redevenait cliquable le temps de la re-mesure — le panneau
    garde la dernière progression mesurée — et un second clic valait un refus sous une étape réussie.
  - **Le focus passe alors au lien de la même ligne**, « Ouvrir l'éditeur de workflows » : le bouton
    qui a agi disparaît, et le focus ne reste jamais sur un élément qui disparaît (§5.13, §5.29).
  - **« Déjà présent » n'est pas un refus.** Un workflow posé entre-temps — second onglet, collègue —
    accomplit l'étape : l'issue s'annonce dans la région polie, avec son propre texte, et n'écrit
    aucune alerte sous une étape qui passe à « Fait ».
  - **L'écran sous le panneau se relit** — éditeur de workflows, catalogue, formulaire de channel
    ouvert de l'arborescence —, sans être remonté : une saisie en cours survit
    (`docs/SPEC-onboarding.md` §10.3).

- **Mouvement.** Ouverture en 150 ms de fondu et de translation verticale ; rien sous
  `prefers-reduced-motion` (§6). **La fermeture est immédiate** — *précisé le 2026-09-28, décision 607 :
  ce point annonçait aussi un fondu de fermeture*. Le panneau est démonté à la fermeture, le focus
  revenant à la pastille (§5.43) : une sortie animée garderait dans le document, le temps du fondu, des
  liens déjà hors d'atteinte.

- **Le panneau ouvert recouvre la droite de la zone principale, et c'est une limite ASSUMÉE**, observée
  sur les captures du 2026-09-28 (`docs/captures/CRM-094/editeur-relu-apres-geste-1440.jpg`) : les
  commandes de ligne de l'éditeur, la fin d'une phrase centrée. C'est le prix d'une surface flottante
  non modale, et « Réduire » le rend en un geste. La pastille réduite, elle, ne cache rien que la
  réserve ne libère.

### 5.50 Nouvelle affaire — `CRM-095`

*Écrit le 2026-09-28, avant le code (décision 609).* Le premier geste de création d'une affaire. Ce qu'il
envoie et refuse est spécifié par `docs/SPEC-cards.md` §18 ; ces règles ne disent que de quoi il a l'air.
Tout ce que le §5.13 pose vaut ici sans être répété : formulaire **dans le flux** — aucune modale —, focus
entrant dans le premier champ et rendu à la commande qui l'a ouvert, alerte de refus dans le formulaire.

- **Le bouton est primaire**, icône Lucide `Plus`, libellé « Nouvelle affaire ». Il vit dans la barre
  au-dessus des colonnes du board — celle du filtre de sommeil (§5.3 quinquies), qui cesse d'être une
  barre à un seul contrôle — et dans la barre de filtres de la vue liste (§5.9). Le filtre reste à sa
  place ; le bouton vient **en tête** de la barre : créer précède filtrer.
- **Le formulaire s'ouvre sous la barre**, sur toute la largeur utile, `--color-surface`, `--radius-lg`,
  bordure `--color-border` : un champ « Titre », puis « Créer » (primaire) et « Annuler » (secondaire).
  La commande et le formulaire **s'excluent** (§5.23) : le bouton cède la place pendant la saisie.
- **« Créer » est désactivé tant que le titre est blanc**, et le dit par sa forme désactivée lisible
  (§8) : c'est un champ requis, comme le nom d'un channel (§5.13), non un droit calculé.
- **Pendant l'envoi**, « Créer » est désactivé et dit « Création… » ; un **succès** ouvre la fiche de
  l'affaire, qui porte la suite (§5.3 bis) ; un **refus** s'écrit sous le champ, `role="alert"`,
  `--color-danger-on-soft` sur `--color-danger-soft`, la saisie conservée (§5.7 ter). Le refus « aucune
  étape initiale » porte le lien vers l'éditeur de workflows : le §5.29 bis veut qu'un refus nomme le
  geste qui le lève.
- **`Échap` referme** depuis le champ, comme « Annuler », et rend le focus au bouton — différé d'un tour
  de rendu, la commande étant démontée pendant la saisie (§5.25). Aucune temporisation.
- **Rendu à tous les rôles** (§5.13, §5.16) : la base refuse, l'écran traduit.
- **Aucune couleur, aucun jeton nouveau** ; une icône déjà employée, `Plus` (§5.13).

### 5.51 Un état vide nomme l'écran qui le comble — INC-258

*Écrit le 2026-09-29, avant le code (décision 611).* Le §5.8 veut qu'un état vide porte « message et
action ». Quatre états vides renvoyaient à « l'API » là où le produit porte l'écran qui fait le geste
(`docs/SPEC-cards.md` §18.4 bis). La règle, applicable à tout état vide :

- **Le texte nomme le geste par son étiquette exacte** — « Nouvelle affaire », « Nouveau channel » —, la
  règle générale du §5.29 bis étendue d'un refus à un vide.
- **Quand le geste vit sur l'écran même, aucun lien n'est ajouté** : le board et la vue liste portent
  « Nouvelle affaire » au-dessus des colonnes ou du tableau (§5.50) ; le répéter dans le vide ferait deux
  commandes pour un geste.
- **Quand il vit ailleurs, l'état vide porte un LIEN** vers l'écran qui le fait — « Ouvrir
  l'arborescence », « Ouvrir l'éditeur de workflows » —, dans la forme du lien de retour de l'état
  « introuvable » (§5.5, primaire). Un lien et non un bouton : il change d'adresse (§12.1).
- **Le lien est rendu à tous les rôles.** C'est l'écart assumé avec le §5.33, qui n'offre aucune action
  parce qu'y renvoyer **conditionnellement au rôle** ferait calculer un droit à l'écran : ici rien n'est
  conditionnel, le lien mène à un écran, et la base refuse les gestes que l'appelant ne peut pas faire.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**
- **Les guillemets français d'un texte nouveau encadrent l'étiquette d'espaces INSÉCABLES** — `« Nouvelle
  affaire »` s'écrit avec U+00A0 après « et avant ». Défaut trouvé EN REGARDANT UNE CAPTURE à 390 px
  (`CLAUDE.md` §16, 2026-09-29) : écrit avec des espaces ordinaires, le texte revenait à la ligne entre
  l'étiquette et son « » », qui ouvrait seul la ligne suivante. Les 156 guillemets des textes antérieurs
  portent des espaces ordinaires ; ils ne sont pas repris ici.

### 5.52 Assistant IA — créer un workflow par suggestion, `CRM-097` T2

*Écrit le 2026-10-02, avant le code (décision 618).* Ce que le panneau lit, envoie et refuse est spécifié par
`docs/SPEC-ia.md` §12 ; ces règles ne disent que de quoi il a l'air. Tout ce que le §5.15 pose pour l'éditeur de
workflows vaut ici sans être répété — listes et non diagramme, « Vers <étape> » écrit en toutes lettres, clés en
`code` sur `--color-hover`, choix édités dans un `fieldset`, formulaires et confirmations **dans le flux, aucune
modale**, alerte de refus dans le bloc concerné.

- **« Créer avec l'IA » est un bouton SECONDAIRE, icône `Sparkles`, posé juste après « Nouveau workflow ».**
  Au-dessus de la liste, les deux gestes sont secondaires et se suivent ; dans l'état vide, « Nouveau
  workflow » reste le primaire et « Créer avec l'IA » le suit en secondaire — le geste manuel est celui qui
  marche toujours, y compris sans assistant (§5.4 ter, même raisonnement inversé : ici l'IA n'a encore rien
  proposé). `Sparkles` est l'icône de **ce que le produit propose ou établit lui-même** (§5.4 ter, §5.11) : la
  suggestion de l'IA en est un cas, aucune icône nouvelle n'est déclarée (§9).

- **Le mot « suggestion » est écrit partout où l'IA a produit quelque chose, et le panneau dit que rien n'est
  encore créé.** Une pilule neutre `--color-hover` / `--color-text-2` sous le titre : « Suggestion — rien n'est
  créé avant « Accepter » ». C'est le principe du §2 de la spécification rendu visible : un aperçu de workflow
  ressemble à un workflow, et sans ce mot on croirait la configuration déjà changée.

- **Les suggestions en revue sont listées SOUS la liste des workflows**, dans la même colonne de navigation,
  sous un titre `h3` « Suggestions de l'IA en revue » ; elles ne sont **pas mêlées** aux workflows — elles n'en
  sont pas encore. Chaque ligne est un bouton de la forme de celles des workflows (§5.15) : icône `Sparkles`,
  l'**extrait de la demande** sur deux lignes au plus — c'est un échantillon, l'ellipse du §5.46 s'y applique —,
  et la date de création en **donnée technique** (§2). `aria-current` porte la suggestion ouverte. **Aucune
  suggestion : aucun titre** — la section n'est pas rendue (§5.36) ; et un non-administrateur, à qui la base
  n'en rend aucune, ne voit donc rien qui trahisse leur existence (§5.37).

- **LE PANNEAU OCCUPE LA COLONNE DE DROITE, à la place du workflow choisi** — ou se rend sous l'état vide quand
  l'espace n'a aucun workflow, comme le formulaire de création. Surface `--color-surface`, `--radius-lg`,
  bordure `--color-border`, rembourrage 16 px. Titre `h2` « Suggestion de l'IA », `Sparkles` l'accompagnant
  sans le remplacer. Ce n'est pas la carte discrète du §5.4 ter : celle-ci porte un indice d'une ligne, le
  panneau porte un workflow entier à relire.

- **La demande est citée telle quelle, retours à la ligne préservés** (`white-space: pre-wrap`), en
  `--color-text-2` : c'est la donnée d'où tout part, et la relire explique la proposition (§5.39 pour un texte
  rendu sans reflux).

- **DEMANDER : un `textarea` libellé, son aide, et le rappel des données personnelles.** Le rappel est une phrase
  d'aide permanente, `--text-sm` `--color-text-3`, reliée au champ par `aria-describedby` — jamais une alerte :
  ce n'est pas une erreur, c'est une règle d'usage (`docs/SPEC-ia.md` §3). « Générer la suggestion » est
  primaire et **désactivé tant que la demande est blanche** — un champ requis, non un droit (§5.50).

- **L'ÉTAT DE L'ASSISTANT SE DIT, IL N'ÉTEINT RIEN.** Indisponible, une mention `role="status"` en
  `--color-accent-soft` / `--color-accent-on-soft`, icône `TriangleAlert`, dit pourquoi — clé absente, serveur
  injoignable, clé refusée, modèle absent — et que les gestes manuels restent entiers. La commande de génération
  reste active : la base et la fonction refusent, l'écran traduit (§5.42, même règle).

- **GÉNÉRER EST UNE OPÉRATION LONGUE, ET ELLE S'AFFICHE COMME TELLE** (§6). Une région `role="status"` dit
  « L'assistant prépare une proposition — environ une demi-minute » ; le **temps écoulé** est écrit à côté, en
  donnée technique, et **hors de la région vivante** — annoncé chaque seconde, il couvrirait tout le reste. Une
  barre indéterminée `aria-hidden`, hauteur 4 px, `--color-brand` sur `--color-hover`, glisse en 1,5 s ; sous
  `prefers-reduced-motion` elle est fixe, et le temps écoulé porte seul la progression. Aucune commande de la
  suggestion n'est offerte pendant ce temps : il n'y a rien à relire.

- **LES DÉFAUTS VIENNENT EN TÊTE DE L'APERÇU, en accent et non en danger.** Un bloc `--color-accent-soft` /
  `--color-accent-on-soft`, icône `TriangleAlert` — la forme de l'alerte « aucune étape initiale » de l'éditeur
  (§5.15) —, titré par leur **compte en toutes lettres et par clé** (« 2 défauts empêchent l'acceptation »,
  §10), puis leur liste, une phrase par défaut. Un défaut n'est pas une panne : c'est un travail de relecture,
  et la teinte de danger est réservée à ce qui échoue ou détruit (§1). **Aucun défaut : aucun bloc** (§5.39).

- **L'APERÇU SUIT L'ORDRE DE L'ÉDITEUR** — nom, étapes, transitions, champs, visibilités, exigences —, chaque
  section titrée `h3`, une liste par section. Une étape dit d'où vient son nœud par un **mot**, pilule neutre
  « Nouveau nœud » ou « Du catalogue » (§1). **L'étape initiale se lit et se choisit dans le groupe de radios
  « Initiale »** ; quand la proposition en porte plusieurs — un défaut —, **aucun radio n'est coché** : le
  navigateur ne cocherait que le dernier rendu, et l'aperçu affirmerait un choix unique que la donnée n'a pas. Le
  bloc des défauts dit ce qui manque. *Révisé le 2026-10-03 avant livraison* : ce point annonçait une pilule
  « Initiale » en plus du radio, qui aurait dit deux fois la même chose. Une section vide porte une phrase —
  « Aucune exigence proposée » —, jamais un vide (§5.15).

- **CE QUI SE CORRIGE EST UN CHAMP ; ce qui ne se corrige pas est un TEXTE**, jamais un champ désactivé (§5.15) :
  la clé d'un nœud ou d'un champ, le libellé d'un nœud du catalogue. Les champs suivent le §5.7 — 40 px,
  libellé visible ou `sr-only` quand la ligne le nomme déjà, focus `--color-brand`. L'étape initiale se choisit
  par un groupe de **boutons radio** — un seul choix possible, et le contrôle natif le dit.

- **CHAQUE RETRAIT EST UN BOUTON DISCRET COMPACT `Trash2` DONT LE NOM ACCESSIBLE NOMME L'OBJET**, sans
  confirmation : rien n'est encore créé, et « Rétablir » ramène la révision entière — c'est l'écart motivé du
  §5.41 pour un geste qui ne détruit rien. **Ce qu'un retrait emporte est annoncé** dans la région vivante de
  l'écran — « Étape retirée, avec 2 transitions et 1 règle » —, parce que la cascade fait disparaître des
  lignes ailleurs que là où l'on regarde.

- **« Ajouter une transition » est un formulaire replié sous les transitions** : deux `select` — départ,
  arrivée —, un libellé, la case du motif ; le patron du §5.15 pour la déclaration d'une transition. Les
  `select` ouvrent sur une option vide (§5.41).

- **LA BARRE DE GESTES FERME LE PANNEAU, ET L'ORDRE EST CELUI DE L'ENGAGEMENT.** « Accepter et créer le
  workflow » (primaire), « Enregistrer la correction » (secondaire), « Rétablir » (discret), puis
  « Abandonner la suggestion » (discret, en dernier — §5.40, le geste qui clôt vient après ceux qui
  réparent). Au-dessus de la barre, le bloc de **consigne** : un `textarea` « Consigne pour l'IA » et « Revoir
  avec l'IA » (secondaire, désactivé tant que la consigne est blanche).
  - « Enregistrer la correction » et « Rétablir » sont **désactivés tant que rien n'est modifié** — un état de
    la saisie, jamais un droit (§5.50). Une mention `--text-sm` `--color-text-3` dit « Modifications non
    enregistrées » dès qu'il y en a : l'aperçu ne ressemble plus à la révision, et l'écran le dit.
  - « Accepter » est désactivé **seulement** quand la révision porte des défauts **et** que rien n'est modifié ;
    sa raison est écrite dessous et reliée par `aria-describedby` — « Corrigez les défauts, à la main ou par une
    revue, avant d'accepter ». Modifiée, la proposition n'a pas encore de défauts connus : la commande reste
    offerte, et l'enregistrement qu'elle déclenche les rend.
  - Pendant un geste, sa commande dit son attente (« Acceptation… », « Enregistrement… ») et toutes les
    commandes du panneau sont désactivées : deux gestes simultanés sur une même suggestion ne diraient pas
    lequel l'a emporté.

- **« Abandonner » ouvre une confirmation dans le flux**, sous la barre, qui nomme la demande et dit la
  conséquence — la suggestion reste dans l'historique et ne pourra plus être revue ni acceptée ; son bouton est
  `danger` (§5.13, §6). La commande reste montée et désactivée pendant la question ; **le focus lui est rendu au
  rendu suivant, une fois réactivée** — un élément désactivé ne prend pas le focus. *Corrigé le 2026-10-03 avant
  livraison* : ce point écrivait « sans attente (§5.27) », et la preuve unitaire a montré le focus perdu sur
  `body`.

- **LES REFUS SE LISENT DANS LE PANNEAU, PRÈS DE LA CAUSE** : sous la barre de gestes pour accepter, corriger et
  abandonner ; sous la consigne pour une revue ; sous le champ de demande pour une génération. `role="alert"`,
  `--color-danger-soft` / `--color-danger-on-soft`. Un échec de génération porte « Réessayer », qui relance la
  même génération (§5.8, action de reprise).

- **L'HISTORIQUE EST UN `details` REPLIÉ**, « Historique — 3 révisions », sous la barre. Une ligne par révision,
  la plus récente en haut (§5.43, une boîte qu'on relit en commençant par ce qui vient d'arriver) : numéro et
  date en donnée technique, origine en **mot** — « Proposée par l'IA », « Corrigée à la main » —, la consigne
  citée, le nombre de défauts par clé. Lecture seule : relire une ancienne révision n'est pas un geste de T2.

- **LE FOCUS.** Ouvrir la demande le place dans son champ ; ouvrir une suggestion existante le place sur le titre
  du panneau (`tabIndex=-1`). Annuler une demande le rend à « Créer avec l'IA », différé d'un tour de rendu si la
  commande a été démontée (§5.25). Après une génération, le focus va au titre de l'aperçu ; après
  l'acceptation, au workflow créé dans la liste ; après l'abandon, à « Créer avec l'IA ». Le focus ne reste
  jamais sur un élément qui disparaît (§5.13, §5.29).

- **LES ISSUES S'ANNONCENT DANS LA RÉGION VIVANTE DE L'ÉCRAN** : suggestion prête et son nombre de défauts,
  correction enregistrée, révision de l'IA reçue, workflow créé — nommé —, suggestion abandonnée.

- **SOUS LE PALIER `lg`, la navigation passe au-dessus du panneau** (règle de l'éditeur, §5.15) ; sous `md`, les
  lignes d'édition se replient et les commandes de ligne passent à la ligne suivante, cibles conservées à
  `--size-target`. `md` et jamais `sm` (§11, §5.20). **La page ne défile jamais horizontalement** (§7), mesuré
  aux quatre paliers.

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le panneau emprunte au §5.15 ses listes et ses
  formulaires, au §5.4 ter son icône, au §5.43 l'ordre de son historique, au §5.6 ses pilules, au §5.7 ses
  champs, au §5.5 ses variantes, au §5.27 sa confirmation et au §6 l'affichage d'une opération longue. **Seule
  forme nouvelle : la barre indéterminée**, faite des jetons existants.

### 5.53 Assistant IA — faire évoluer un workflow existant, `CRM-097` T3

*Écrit le 2026-10-03, avant le code (décision 620).* `docs/SPEC-ia.md` §13 dit ce que le panneau lit, envoie et
refuse. **Tout ce que le §5.52 pose vaut ici sans être répété** — panneau, attente, défauts, aperçu modifiable, barre
de gestes, confirmation d'abandon, historique, focus et annonces. Seuls les écarts sont écrits.

- **« Suggérer » vit EN TÊTE de chacun des trois blocs** — étapes, transitions, champs —, bouton discret compact,
  icône `Sparkles`, nom accessible complet : « Suggérer des étapes pour « Cycle… » ». C'est l'arbitrage « à côté de
  chaque geste » (décision 617) : la commande est là où l'on regarde ce qu'elle ferait évoluer. Rendue à tous les
  rôles (§5.13) ; la base refuse.
- **Le panneau s'ouvre DANS la colonne du workflow, au-dessus du bloc des étapes**, et non à la place du workflow :
  l'administrateur doit voir ce qu'il fait évoluer pendant qu'il le décrit. Le titre nomme la portée et le workflow
  — « Faire évoluer les étapes de « Cycle… » » —, données en clair (§10).
- **Les suggestions en revue d'un workflow sont listées au même endroit**, au-dessus des étapes, sous un `h3`
  « Suggestions de l'IA pour ce workflow » — la forme de la liste du §5.52. Aucune : aucun titre.
- **LE DIFFÉRENTIEL VIENT EN TÊTE DE L'APERÇU, après les défauts.** Une section par collection — étapes,
  transitions, champs, visibilités, exigences —, chaque ligne marquée d'un **mot** et d'une pilule : « Ajouté »
  `--color-success-soft`, « Retiré » `--color-danger-soft`, « Modifié » `--color-hover`, avec leurs icônes `Plus`,
  `Minus`, `Pencil` — la comparaison de versions du §5.15, réemployée sans copie. Une collection sans changement
  se tait ; **aucun changement du tout** se dit en une phrase. Le champ retiré est dit « Retiré — archivé » : rien ne
  s'efface (§5.15, champ archivé).
- **LES AFFAIRES DES ÉTAPES RETIRÉES ONT LEUR PROPRE BLOC, juste après le différentiel**, titré « Où vont les
  affaires des étapes retirées ». Une ligne par étape retirée qui en porte : son nom, le **nombre d'affaires en toutes
  lettres et par clé** — « 3 affaires » —, et un `select` « Destination » ouvert sur l'option vide « Aucune
  destination » (§5.15 : « aucune destination n'est devinée »). Une étape retirée vide ne paraît pas. Tant qu'une
  ligne est sans destination, le défaut `remapping_required` le dit en tête et « Accepter » reste retenu.
- **La confirmation d'acceptation n'existe pas, et c'est un écart motivé au §6** : le geste publie d'abord un point
  de retour, qu'une restauration rend en un geste (§5.15, versions). L'annonce de succès **nomme** ce point de retour
  — « Point de retour : version 4 » —, pour qu'on sache où revenir.
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : `Minus` sert déjà la comparaison de versions (§5.15).
- **Précisions écrites le 2026-10-03, avant le code de T3.c :**
  - **Le nom du workflow** paraît dans le différentiel, en tête, quand la cible le change — « Modifié », « avant →
    après » : l'acceptation renomme (`docs/SPEC-ia.md` §13.1), et un renommage tu serait un effet caché.
  - **Un attribut modifié se nomme par un MOT traduit** — « Libellé », « Étape initiale », « Motif exigé »,
    « Visibilité », « Rang », « Choix », « Devise », « Aide » —, avec ses deux valeurs, la forme « avant → après »
    du §5.15 ; un booléen s'écrit « oui » / « non ». Une étape n'est « Modifiée » de rang que si son rang PARMI LES
    ÉTAPES CONSERVÉES change : une étape insérée ne fait pas paraître déplacées toutes celles qui la suivent.
  - **« Accepter et faire évoluer le workflow »** remplace « Accepter et créer le workflow » pour une modification :
    le libellé nomme ce que le geste fait (§5.52, l'ordre de la barre est inchangé).
  - **Le type d'un champ CONSERVÉ se rend en texte** — « Type : Montant » — tant qu'il est celui du champ vivant : il
    ne se modifie pas (`type_not_editable`), et ce qui ne se corrige pas est un texte (§5.15, §5.52). *Précisé à
    l'écriture du code* : si la proposition l'a changé, la liste revient, seul moyen de le rétablir — le défaut le dit
    en tête. Un champ ajouté garde sa liste.
  - **Un libellé de transition vide porte l'indication « Libellé de l'étape d'arrivée »** en texte d'exemple : pour
    une modification, c'est ce que le vide veut dire (`docs/SPEC-ia.md` §13.1), comme l'écrit déjà l'éditeur (§5.15).
  - **Après l'acceptation**, le panneau se ferme, le graphe et le bloc des versions sont relus, et le focus revient
    à la commande « Suggérer » qui a ouvert le panneau ; l'annonce nomme le point de retour.
  - **Le bloc des étapes gagne son titre `h3` « Étapes »** (*écrit à l'écriture du code*) : les blocs transitions et
    champs en portaient un, celui des étapes non, et « Suggérer » n'avait pas de tête où se poser. Le titre et la
    commande partagent une ligne qui se replie ; la commande garde sa cible `--size-target`.
  - **La ligne d'un champ retiré porte « Retiré — archivé »** dans la pilule de retrait : la ligne de comparaison du
    §5.15 accepte un mot de genre fourni par l'appelant, sans autre changement de forme.
  - **Le refus « workflow modifié » dit qu'il n'y a qu'un recours** : la suggestion ne s'accepte plus — une revue ne
    rafraîchit pas l'empreinte relevée à sa création (`docs/SPEC-ia.md` §13.4) —, on l'abandonne et on en demande une
    nouvelle sur le workflow tel qu'il est.

### 5.52 bis Le nom et la probabilité d'une étape, les champs natifs — `CRM-113` T3

*Écrit le 2026-10-24, avant le code de la tranche T3, après relecture intégrale de ce document.* `docs/SPEC-ia.md` §14.3,
§14.4 et §14.7 disent ce que l'aperçu lit et envoie ; ces règles ne disent que de quoi il a l'air. **Tout ce que les §5.52
et §5.53 posent vaut sans être répété** ; seuls les ajouts sont écrits.

- **CHAQUE ÉTAPE PORTE DEUX CHAMPS DE PLUS, « Nom de l'étape » ET « Probabilité de l'étape »**, quelle que soit l'origine de
  son nœud. Le nom prend la **première ligne** de l'étape, à la place du texte ou du champ qui la nommait, avec le retrait
  à sa droite ; la probabilité rejoint les réglages de la seconde ligne, avant le radio « Initiale ». Leur **texte
  d'exemple** est la valeur du nœud — son libellé, sa probabilité par défaut —, en `--color-text-3` : un champ vide dit
  qu'aucune surcharge n'est posée, et l'exemple dit ce que l'étape affichera alors. Leur nom accessible nomme l'étape par
  sa clé (« Nom de l'étape prospection »), jamais par le nom qu'on est en train d'écrire.
  - **Vider un champ revient à la valeur du nœud** : c'est l'absence de surcharge, et la règle de la base (§14.3) rend
    `null` pour une valeur égale à celle du nœud. Aucune garde de saisie ne double la base (§5.3 ter) : une probabilité
    hors de 0 à 100 est envoyée, et le défaut `step_probability_invalid` la dit en tête.
  - **Une étape d'un nœud NOUVEAU garde aussi les champs de son nœud** — « Libellé du nœud », nature, probabilité du
    nœud — sur la seconde ligne, à leur place d'avant : le nœud entre au catalogue avec eux, et l'étape peut s'en écarter
    comme de n'importe quel nœud. Les deux noms accessibles disent lequel est lequel.
  - **CHAQUE PROBABILITÉ PORTE UNE ÉTIQUETTE VISIBLE ET SON UNITÉ** — « Probabilité du nœud … % », « Probabilité de
    l'étape … % », 13 px `--color-text-2`, le champ dans son `label`. *Défaut trouvé en regardant la capture*
    (`CLAUDE.md` §16) : deux champs « 50 » se suivaient sur l'étape d'un nœud nouveau, sans rien qui dise lequel était
    celui du nœud ; un nom accessible n'est pas rendu à l'écran. L'étiquette visible est contenue dans le nom accessible
    (WCAG 2.5.3). Le libellé du nœud prend la largeur de son contenu (`basis-[16rem]`, extensible) : à `12rem`, il était
    coupé sur la même capture.
- **LE NOM AFFICHÉ D'UNE ÉTAPE EST SON NOM EFFECTIF PARTOUT** — « Vers <étape> », « Depuis <étape> », les règles, les
  exigences, le différentiel, le bloc des affaires retirées : le nom de l'étape s'il est posé, sinon celui de son nœud.
  Deux noms pour la même étape dans un même panneau en feraient deux étapes.
- **« Utiliser le nœud du catalogue » GARDE LE NOM ET LA PROBABILITÉ** que le nœud proposé portait, quand ils diffèrent
  de ceux du catalogue : ils passent dans les deux champs de l'étape, qui restent visibles et modifiables. **Un nom qui
  ne diffère du catalogue que par la casse n'est pas gardé** (décision 679) : une différence de casse seule n'est jamais
  un nouveau nom. L'annonce de la
  région vivante le dit — « L'étape vise le nœud « negociation » du catalogue et garde son nom « Discussion
  commerciale ». » — ; quand rien n'est gardé, elle garde sa phrase d'avant. **Le focus passe au champ « Nom de
  l'étape »** : la commande disparaît sous le doigt — le nœud n'est plus proposé —, et le focus ne reste jamais sur un
  élément qui disparaît (§5.13) ; le champ, lui, reste monté et porte le nom gardé. *Écrit à l'écriture du code.*
- **LES DEUX DÉFAUTS NOUVEAUX S'ÉCRIVENT DANS LE BLOC DES DÉFAUTS** (§5.52), une phrase chacun, par clé :
  `native_field` — « Le champ « montant » reprend le montant, déjà porté par l'affaire : retirez-le ou renommez-le. » —,
  l'information native nommée par un **mot traduit** (« le titre », « le responsable », « l'organisation »…), jamais par
  le code de la base ; `step_probability_invalid` — « La probabilité de l'étape « prospection » doit être comprise entre
  0 et 100. ».
- **LE DIFFÉRENTIEL COMPTE COMME MODIFIÉE UNE ÉTAPE CONSERVÉE DONT LE NOM OU LA PROBABILITÉ EFFECTIFS CHANGENT**, avec deux
  attributs nommés par un mot — « Nom de l'étape », « Probabilité » — et la forme « avant → après » (§5.53). Une étape
  dont la cible ne dit rien (champ vide) n'est **pas** modifiée : la surcharge vivante est gardée (§14.3). Une étape dont
  le nom ne change que par la casse ne l'est pas non plus (décision 679).
- **SOUS `md`, la seconde ligne se replie entière** (§5.52), les deux champs nouveaux compris ; cibles à `--size-target`.
  La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.52 ter Les champs communs exigés dans l'aperçu d'une suggestion — `CRM-112` T2.d.3

*Écrit le 2026-11-03, avant le code, après relecture intégrale de ce document le même jour (décision 825).*
`docs/SPEC-ia.md` §6.1 et §12.5 disent ce que l'aperçu lit et envoie ; ces règles ne disent que de quoi il a l'air. **Tout
ce que les §5.52, §5.52 bis et §5.53 posent vaut sans être répété** ; seuls les ajouts sont écrits.

- **UNE SECTION « Champs communs exigés », TITRÉE `h3`, JUSTE APRÈS « Exigences »** — l'ordre de l'éditeur (§5.15). Elle
  n'est pas mêlée aux exigences : un champ commun n'appartient pas à la proposition, et le ranger parmi les champs
  qu'elle exige ferait croire qu'elle le crée. Une phrase en 13 px `--color-text-2` sous le titre le dit : « Ces champs
  sont définis pour tout l'espace, dans Réglages : l'assistant les exige sans les créer. »
- **ELLE N'EST RENDUE QUE SI LA PROPOSITION PORTE LA LISTE** (§5.36). Une révision antérieure, qui ne la porte pas, ne
  change rien aux exigences vivantes (`docs/SPEC-ia.md` §6.1) : il n'y a rien à relire, et une section vide affirmerait
  qu'il n'y en a aucune. **Une liste portée mais vide rend « Aucun champ commun exigé. »** (§5.15 : jamais un vide) : elle
  décide, et pour une modification le différentiel dit ce qu'elle retire.
- **UNE LIGNE PAR EXIGENCE**, dans la forme exacte de la ligne d'une exigence (§5.52) : « Prospection vers
  Qualification exige le champ commun SIRET », le champ nommé par son **libellé**, lu dans les champs communs de
  l'espace, les étapes par leur nom effectif (§5.52 bis) ; puis la clé du champ en `code` sur `--color-hover` (§5.15) —
  la clé est ce que la proposition porte, et ce que la base résout. *Précisé à l'écriture du code* : la première
  rédaction proposait une autre tournure ; deux lignes voisines qui disent la même chose se disent de la même façon.
  - **Les libellés en panne de lecture** : une phrase en 13 px `--color-text-2` sous l'aide — « Les libellés des champs
    communs n'ont pas pu être lus : leurs clés sont affichées. » —, et chaque ligne garde sa clé. Ce n'est pas une alerte :
    la suggestion reste relisible, corrigeable et acceptable, et la base juge sur les clés.
  - **Une clé qu'aucun champ commun lisible de l'espace ne porte se rend telle quelle**, en `code`, sans libellé inventé
    (§5.62 : on ne fait jamais un nom d'un identifiant) ; le défaut `required_common_field_missing` le dit en tête.
  - **Un champ commun archivé porte la pilule « Archivé »** du §5.15 après son libellé : la base refuse de l'exiger, et
    le défaut le dit ; la pilule dit pourquoi sans attendre de lire le bloc des défauts.
- **RETIRER : un bouton discret compact `Trash2`**, nom accessible qui nomme le champ et la transition, **sans
  confirmation** (§5.52 : rien n'est encore créé, « Rétablir » ramène la révision) ; l'issue s'annonce dans la région
  vivante : « Exigence retirée ».
- **AUCUN AJOUT DANS L'APERÇU, ET L'ABSENCE EST ASSUMÉE.** Exiger un champ commun se fait dans l'éditeur de workflows
  (`CRM-112` T3), ou se demande par une consigne : l'aperçu n'est pas un second éditeur (décision 618, point 7), il retire
  ce que l'assistant a proposé — la règle du §12.5 de la spécification pour les exigences.
- **LES RETRAITS EN CASCADE L'EMPORTENT AUSSI.** Retirer une étape ou une transition retire les exigences communes qui la
  touchaient, comme la base les emporterait, et l'annonce les compte **avec** les exigences — « Étape retirée, avec
  2 transitions, 1 règle et 3 exigences » : pour la personne qui retire, ce sont des exigences de la transition, et une
  quatrième grandeur allongerait la phrase sans rien lui apprendre.
- **LE DIFFÉRENTIEL D'UNE MODIFICATION GAGNE UNE SECTION « Champs communs exigés »**, après « Exigences », une ligne
  « Ajouté » ou « Retiré » par exigence, nommée comme dans l'aperçu (§5.53). Elle n'est calculée que si la cible porte la
  liste : une cible qui ne la porte pas garde les exigences vivantes, et ne change donc rien à dire.
- **LES TROIS DÉFAUTS NOUVEAUX** s'écrivent dans le bloc des défauts (§5.52), une phrase chacun, par clé :
  `required_common_field_missing` — « Une exigence vise « {cle} », qui n'est pas un champ commun actif de l'espace. » ;
  `required_common_field_transition_missing` — « Une exigence de champ commun vise la transition absente « {de} » vers
  « {vers} ». » ; `required_common_field_duplicate` — « L'exigence du champ commun « {champ} » sur « {de} » vers « {vers} »
  est déclarée deux fois. »
- **LE DÉFAUT `common_field`** (`CRM-112` T7, *écrit le 2026-11-05 avant le code, après relecture intégrale de ce document le
  même jour* ; `docs/SPEC-ia.md` §14.11, décision 851) s'écrit dans le même bloc, une phrase par clé, sur le patron exact de
  `native_field` (§5.52 bis) : « Le champ « {key} » reprend le champ de l'affaire « {libellé} », déjà porté par toute affaire
  de l'espace : retirez-le ou renommez-le. » Le champ de l'affaire est nommé par son **libellé**, que la base écrit
  (`common_label`), jamais par sa clé seule ni par le code du défaut. Il ne gagne aucune forme : le bloc, sa teinte d'accent
  et « Accepter » retenu tant qu'il demeure sont ceux du §5.52.
- **SOUS `md`**, la ligne se replie — le texte, puis la clé et la commande —, cible conservée ; `md` et jamais `sm` (§11).
  La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : la section emprunte au §5.52 sa ligne et son retrait, au §5.15
  sa clé en `code` et sa pilule « Archivé », au §5.53 ses lignes de différentiel.

### 5.54 Saisie de temps et coût du personnel — `CRM-098`

Spécifiée avant code, `docs/SPEC-temps.md` §7 (décision 621).

**Entrée de navigation.** « Temps », icône Lucide `Timer` — aucune autre surface ne l'emploie —, placée après « Pilotage »
dans la barre latérale (et non entre « Coûts » et « Pilotage », que le §5.48 veut voisins ; corrigé à la livraison de T2). Deux onglets du style de la fiche d'affaire : « Saisie » et « Rapport mensuel ».

**La matrice de la semaine** réemploie le tableau de données du §5.9 : en-tête collant, lignes de 44 px, première colonne
collante à gauche (la cible), montants et durées alignés à droite, chiffres tabulaires (`tabular-nums`).

- **Lignes.** Un track en 15 px `font-medium`, à 12 px du bord ; ses channels à 24 px (`pl-6`), 14 px ; une affaire à
  36 px (`pl-[36px]`, valeur arbitraire assumée : l'échelle close n'a pas de 36 px, leçon d'INC-231), 14 px. La
  première colonne mesure 28 caractères à partir du palier `md`, 16 sous lui, où les libellés passent à la ligne. Une ligne d'affaire reprise de la semaine
  précédente ne se distingue pas d'une autre : c'est une commodité, pas un état.
- **En-tête d'un jour.** Le jour abrégé et la date (« lun. 12 »), le jour courant souligné de `--color-brand` (2 px sous
  le libellé, jamais un fond) ; dessous, la case **« En heures »** — `checkbox` native, cible de 44 px, nom accessible
  « Saisir le {jour long} en heures », 24 px et l'accent `--color-brand` comme toute case (§5.7 bis), libellé sans
  retour à la ligne. Une case qui ne peut pas se décocher (`docs/SPEC-temps.md` §6.3) reste cochée et, au geste, dit
  pourquoi **au-dessus de la matrice** (`role="status"`, `--color-danger`) : « Le {jour} reste en heures : des saisies de
  ce jour ne tombent pas sur un quart. » Posé d'abord sous l'en-tête, le motif élargissait la colonne de son jour et
  déformait la grille (constaté sur la capture le 2026-10-11).
- **Cellule.** Un champ de 4 rem (`w-[4rem]`), centré, `inputmode="decimal"`, de la hauteur d'une cible. **En quarts** : entier de 0 à 4 ; **en
  heures** : de 0 à 7 au pas de 0,25, affiché « 1 h 30 » hors du focus. Vide vaut zéro et s'affiche vide, jamais `0`
  — une matrice pleine de zéros se lit comme une matrice remplie. La cellule s'enregistre seule (§5.7 ter) : les
  mentions vivent dans une info-bulle d'état attachée à la cellule et dans une région `aria-live="polite"` unique de la
  matrice, jamais en tête d'écran. Un refus de plafond rend la cellule en `--color-danger` (bordure 2 px) avec le motif
  sous elle, relié par `aria-describedby`. **Une valeur qui dépasserait la journée est annoncée avant tout envoi** — la
  base reste seule juge et refuse de toute façon. Une cellule enregistrée garde une bordure `--color-success` jusqu'au
  prochain geste. **Une seule écriture par cellule vole à la fois**, et la cellule sait dès la réponse ce que la base a
  retenu : `Entrée` enregistre puis déplace le focus, et la sortie du champ qui s'ensuit ne doit pas réécrire (défaut
  trouvé par l'E2E le 2026-10-11 : seconde insertion refusée en `409` ou `400`).
- **Clavier.** Flèches haut/bas/gauche/droite déplacent le focus de cellule en cellule quand le champ est vide ou sa
  valeur entièrement sélectionnée ; `Entrée` enregistre et descend d'une ligne ; `Échap` rétablit la valeur enregistrée.
- **Pied.** Une ligne de total par jour : « 3 / 4 quarts » ou « 6 h 30 / 7 h », en `--color-text-2` ; une journée pleine
  passe en `--color-success-on-soft` sur `--color-success-soft` (pastille moulée sur la valeur, règle du §5.31). La
  colonne de droite totalise chaque ligne, en jours et heures (« 1 j 3 h 30 ») ; un total nul reste vide, comme une
  cellule vide. Aucun total ne passe à la ligne (`whitespace-nowrap`).
- **Navigation.** Au-dessus de la matrice : « Semaine précédente » (`ChevronLeft`), le libellé de la semaine
  (« Semaine du 12 au 18 octobre 2026 »), « Semaine suivante » (`ChevronRight`), « Cette semaine ». « Ajouter une
  affaire » (`Plus`) ouvre une combobox de recherche (motif ARIA combobox du §5.21).
- **« Saisir pour ».** Pour un administrateur seulement, un `select` en tête, sur lui-même par défaut ; quand une autre
  personne est choisie, un bandeau neutre `--color-brand-soft` le rappelle au-dessus de la matrice : « Vous saisissez le
  temps de {nom} ».

**Le rapport mensuel** réemploie le tableau du §5.9 : une ligne par cible en arborescence (mêmes retraits), colonnes
« Temps » (« 2 j 3 h 30 ») et « Coût » par devise, une ligne de total en `font-medium` séparée d'un filet `--color-border`.
**Les colonnes sont fixes** (`table-fixed`, « Temps » 14 caractères, « Coût » 28) : les sections de « Toute l'équipe »
s'alignent d'un tableau à l'autre — chaque tableau calculait ses largeurs, et les colonnes dansaient (capture du
2026-10-11). Une part non valorisée à côté d'un montant se dit « dont 1 h non valorisé ».
Une saisie non valorisée porte la pilule neutre « non valorisé » (§5.6) à la place du montant — jamais « 0 € ». ~~Le
sélecteur de mois est un `input type="month"`.~~ Pour un administrateur, un `select` « Personne » propose chacun et
« Toute l'équipe » ; « Toute l'équipe » rend une section par personne, titre `h3`.

**La navigation de mois** — *révisé le 2026-11-01 (INC-333, décision 801)*. Firefox ne connaît pas `input type="month"` :
il en fait un champ texte, sans calendrier ni forme indiquée, que l'adresse écrasait à chaque frappe. Le mois se choisit
désormais comme la semaine de la matrice : « Mois précédent » (`ChevronLeft`), le mois en clair avec sa majuscule
(« Mars 2027 »), « Mois suivant » (`ChevronRight`), puis « Ce mois-ci », en lien d'action `--color-brand`, rendu hors du
mois du jour. Les deux boutons ont la forme de ceux de la semaine : secondaire bordé, `--size-target`, icône 16 px
`aria-hidden`. Le composant est unique, `NavigationMois`, et sert le rapport comme la série « Personnel » du track.
- **Dans le rapport, le mois est le titre `h2`** de ce qui suit, et les sections de « Toute l'équipe » restent en `h3`
  sous lui. Dans le bloc du track, qui a déjà son titre « Coût du personnel », le mois est un texte de même graisse.
- **Le libellé a la largeur du mois le plus long**, `min-w-[15ch]`, et il est centré. *Vu sur la capture* : sans cela,
  « Mois suivant » se déplaçait sous le pointeur de « Mai » à « Septembre », pendant des clics répétés.
- **« Ce mois-ci » disparaît sous le doigt**, et le focus passe au libellé du mois (`tabIndex=-1`), qui nomme le mois
  retrouvé (§5.13).
- **Le mois vit dans l'adresse sur les deux écrans** (`?mois=AAAA-MM`), et le mois du jour n'y est jamais écrit.
- La navigation et le `select` « Personne » partagent une ligne qui se replie ; aucune ligne ne déborde la page (§7).

**Réglages ▸ « Coût du personnel »** (`/reglages/cout-personnel`, entrée de l'index des réglages avant la corbeille ;
un membre y lit « Réservé aux administrateurs »). Une carte par personne — membre de l'espace, ou personne y ayant déjà
saisi du temps : nom, coût en vigueur (« 120,00 € par quart »), la prochaine
version programmée en `--color-text-2` (« 135,00 € à partir du 1er janvier 2027 »), le bouton « Nouvelle version »
(`Plus`), l'historique dépliable (`History`). Une version programmée porte un bouton icône `Trash2`, confirmation du
§5.13, en encart sous la carte, focus sur l'action destructive ; une version en vigueur n'en porte aucun et se dit « En
vigueur » ou « Remplacée ». Le formulaire, en ligne dans la carte : coût par quart, devise, date d'effet (`min` =
aujourd'hui, sauf pour une première version), et une phrase sous les champs qui dit la règle de la date.

**Série « Personnel ».** Sur l'écran de coûts du track, un bloc titré « Coût du personnel », sous l'histogramme, jamais
dedans : un tableau par channel, temps et montant. Dans la fiche d'une affaire, un bloc « Temps passé » après « Coûts », en carte bordée comme la relance qui le suit :
le temps depuis le premier jour et son coût.
**La portée est écrite** au-dessus du chiffre, en 13 px `--color-text-2` : « Votre temps » pour un membre, « Le temps de
toute l'équipe » pour un administrateur (`docs/SPEC-temps.md` §7.5) — un total qui ne dit pas ce qu'il compte se lit
comme celui de l'équipe.

**États.** Chargement : squelette du tableau (§5.9). Aucune cible lisible : « Aucun track à afficher » et le lien vers
l'arborescence pour un administrateur (§5.51). Mois sans saisie : « Aucun temps saisi en {mois} ». Personne sans version
de coût : « Aucun coût défini » dans Réglages, « non valorisé » dans le rapport. Lecture seule n'existe pas pour soi —
chacun saisit son temps (`docs/SPEC-temps.md` §5.2).

**Paliers.** Sous 768 px, la matrice garde sa première colonne collante et défile horizontalement dans son conteneur
(`overflow-x-auto`, jamais la page) ; les onglets et la navigation de semaine passent sur deux lignes.

**La saisie partagée** — *écrit le 2026-11-02, avant le code de `CRM-111` T4.2, après relecture intégrale de ce document
(décision 814, `docs/SPEC-rattachements.md` §6, `docs/SPEC-temps.md` §6.2).* Une affaire rattachée à plusieurs channels
que la personne lit paraît sous **chacun** dans le rapport, avec le même temps et le même coût ; le total ne compte la
saisie qu'une fois. Sans marque, deux lignes identiques se liraient comme un doublon, et un total plus petit que la somme
de ses lignes comme une erreur de calcul.
- **LA LIGNE D'UNE AFFAIRE PARTAGÉE PORTE LA PILULE NEUTRE « partagée »**, après le nom de l'affaire dans son `th` : la
  forme exacte de « partielle » (§5.60) — `--color-hover` / `--color-text-2`, `rounded-full`, `--text-xs`, le **point**
  neutre du §5.6 et **aucune icône** —, `whitespace-nowrap`, le nom gardant sa place à gauche (`inline-flex`, `gap-2`).
  Une ligne non partagée n'en porte aucune (§5.35). **Son nom accessible dit pourquoi**, par clé — « Saisie partagée :
  cette affaire est rattachée à plusieurs channels ; son temps paraît sous chacun et ne compte qu'une fois dans le
  total » —, porté par `role="img"`, `aria-label` et `title`, le mot visible `aria-hidden` (§5.60). Elle ne nomme **ni
  le nombre ni les autres channels** : un rattachement que la personne ne lit pas n'est jamais rendu partagé par la base,
  et l'écran ne nomme jamais ce qu'il ne montre pas (§5.33).
- **LA LIGNE PARTAGÉE NOMME SON CHEMIN, « Track › Channel », en `--text-sm` `--color-text-2`, entre le nom de l'affaire
  et la pilule.** *Défaut trouvé en regardant la capture de T4.2* (`CLAUDE.md` §16,
  `docs/captures/CRM-111/temps-rapport-partage-xl-1440.jpg`) : le rapport ne rend la ligne d'un track ou d'un channel que
  s'il porte du temps direct, si bien que les deux lignes de l'affaire se suivaient, identiques, sans rien qui dise de
  quel channel chacune relève. Le chemin est une **donnée** (§10), composé par une clé, jamais une pilule de couleur :
  il qualifie la ligne, il ne la classe pas. Une ligne non partagée ne le porte pas — son nom suffit.
- **LE TABLEAU DU RAPPORT ET CELUI DE LA SÉRIE GARDENT UNE LARGEUR MINIMALE DE 40 rem ET DÉFILENT DANS LEUR CONTENEUR**
  sous ce seuil (`.indique-debordement-x`, §12.6), comme la matrice (§5.54, Paliers). *Défaut trouvé en regardant la
  capture à 390 px de T4.2* : en `table-fixed` pleine largeur, les colonnes « Temps » (14 caractères) et « Coût » (28)
  laissaient à la première quelques dizaines de pixels, et le chemin d'une ligne partagée débordait sur le temps. Le
  défaut existait sans elle — l'en-tête « Track, channel ou affaire » s'y lisait sur quatre lignes —, la marque l'a rendu
  illisible. La page ne défile jamais horizontalement (§7).
- **SOUS LE TABLEAU D'UNE SECTION QUI EN PORTE UNE, UNE MENTION** en 13 px `--color-text-2`, la graduation des mentions
  du §5.30 et du §5.48 : « Une saisie sur une affaire rattachée à plusieurs channels paraît sous chacun ; le total ne la
  compte qu'une fois. » Elle n'est rendue que si la section porte au moins une ligne partagée (§5.48) — sur « Toute
  l'équipe », section par section.
- **LA SÉRIE « Personnel » DU TRACK PORTE LA MÊME MENTION** sous ses tableaux quand une saisie du mois y est partagée entre
  deux de ses channels : elle ne liste pas les affaires, et c'est son total qui diverge de la somme de ses channels. **Le
  bloc « Temps passé » de la fiche n'en porte aucune** : il ne rend qu'un cumul, déjà compté une fois.
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : la pilule emprunte au §5.60 sa forme et sa mécanique, la
  mention au §5.30 sa graduation.

### 5.54 bis La bande de la semaine dans la fiche d'une affaire — `CRM-106`

Spécifiée avant code, `docs/SPEC-temps.md` §7.6 (décision 630).

**Place.** Dans la carte « Temps passé » de la fiche (§5.54, série « Personnel »), sous le résumé, séparée de lui par
un filet `--color-border` et 16 px. Un sous-titre `h3` en 15 px `font-medium` : « Votre semaine » — la portée est
écrite, comme au-dessus.

**Navigation.** Sur une ligne au-dessus de la bande : deux boutons icônes de 44 px (`ChevronLeft`, `ChevronRight`), nom
accessible « Semaine précédente » / « Semaine suivante », le libellé de la semaine entre eux (« Semaine du 19 au 25
octobre 2026 », 14 px), puis « Cette semaine » en lien d'action `--color-brand` hors de la semaine du jour. Les boutons
icônes, et non les libellés de la matrice : la colonne de la fiche mesure 72 caractères au plus. À droite, le lien
**« Ouvrir dans Temps »** (icône `Timer` de l'entrée de navigation, 16 px), en `--color-brand`.

**La bande** réemploie le tableau, l'en-tête d'un jour, la cellule et le pied de la matrice (§5.54) : jour abrégé et
date, jour courant souligné, case « En heures » ; cellule de 4 rem ; pied « 3 / 4 quarts », pastille de succès pour une
journée pleine. **Deux écarts à la matrice, tirés des captures du 2026-10-23** — sept libellés « En heures » et une
colonne de total débordaient la colonne de la fiche dès 1440 px, samedi, dimanche et le total hors de vue : la case
d'un jour n'a **pas de libellé visible** (elle garde son nom accessible « Saisir le {jour} en heures »), et une phrase
en 13 px `--color-text-2` au-dessus de la bande la nomme : « Cochez la case sous un jour pour le saisir en heures. » ;
le **total de la semaine** de l'affaire passe **sous la bande**, en 14 px — « Total de la semaine sur cette affaire :
**3 h 30** » —, et ne s'écrit pas quand il est nul. **Aucune première colonne visible** : la fiche nomme déjà l'affaire. La ligne garde un en-tête de ligne `sr-only` (le titre de l'affaire), et
chaque cellule son nom accessible « {affaire}, {jour long} ». Le pied compte **toutes** les cibles du jour, et son
en-tête `sr-only` le dit : « Total de la journée, toutes cibles ».

**Clavier.** Les flèches gauche et droite vont d'un jour à l'autre (champ vide ou valeur entièrement sélectionnée) ;
`Entrée` enregistre et passe au jour suivant ; `Échap` rétablit la valeur. Une seule écriture par cellule à la fois
(§5.54).

**États.** Chargement : squelette d'une ligne. Erreur de lecture : le message du bloc et « Réessayer » (§5.9). Refus
d'une cellule : le motif sous elle, comme dans la matrice. Aucune lecture seule : la bande n'est jamais éteinte par le
motif de la fiche (§5.59) — chacun saisit son temps.

**Paliers.** La bande tient dans la colonne de la fiche dès `lg` ; en dessous, elle défile horizontalement dans son
conteneur (`overflow-x-auto`, `indique-debordement-x`), jamais la page. La navigation passe sur deux lignes sous `md`.

### 5.54 ter Le calculateur du coût par quart — `CRM-107`

Spécifié avant code, `docs/SPEC-temps.md` §7.4 bis (décision 631).

**Place.** Dans le formulaire « Nouvelle version » d'une carte de Réglages ▸ « Coût du personnel » (§5.54), sous la
rangée des champs et avant la phrase de la règle de date. Un bouton de dépli **« Calculer depuis le coût mensuel »**
(icône Lucide `Calculator`, 16 px, variante `discret` du §5.5, taille compacte, `aria-expanded`) ; replié par défaut.

**Déplié** : un `fieldset` en carte `--color-surface`, bordure `--color-border`, `rounded-md`, 12 px de marge
intérieure, `legend` « Calcul du coût par quart » en 14 px `font-medium`. Cinq champs en rangée qui passe à la ligne
(`flex-wrap`, 12 px d'écart), du gabarit des champs du formulaire : salaire brut mensuel, charges sociales (suffixe
« % » dans le libellé), frais de gestion par mois, avantages par mois, jours travaillés par an. Montants alignés à
droite, `tabular-nums`, `inputmode="decimal"` ; les jours en `inputmode="numeric"`.

**Résultat.** Sous les champs, une ligne `<output>` en `aria-live="polite"` : « Coût mensuel complet : 4 510,00 EUR ·
Coût par quart : 62,06 EUR », le coût par quart en `font-medium`. Dessous, en 13 px `--color-text-2`, la formule :
« Coût mensuel × 12 ÷ (218 jours × 4 quarts) », avec le nombre de jours saisi. Puis le bouton secondaire compact
**« Utiliser ce coût »**, qui remplit « Coût par quart », y place le focus et annonce « Coût par quart rempli ».
Sans salaire, le résultat dit « Saisissez le salaire brut pour calculer » et le bouton est désactivé.

**Erreurs.** Un champ hors bornes passe en bordure `--color-danger` de 2 px, `aria-invalid`, avec son motif en 13 px
`--color-danger` sous lui, relié par `aria-describedby` ; le résultat ne s'affiche pas.

**Paliers.** Les champs passent à la ligne d'eux-mêmes ; sous `md`, chacun prend toute la largeur. Jamais de
défilement horizontal de la page.

### 5.55 « Nouveau channel » dans la barre d'onglets, et l'aller-retour vers l'éditeur de workflows — `CRM-100`

*Écrit le 2026-10-11, avant le code (décision 623).* Ce que les gestes envoient, l'adresse qui les porte et sa validation
sont spécifiés par `docs/SPEC-administration-arborescence.md` §13 ; ces règles ne disent que de quoi ils ont l'air. Tout ce
que le §5.13 et le §5.50 posent vaut ici sans être répété : formulaire **dans le flux** — aucune modale —, focus entrant
dans le premier champ et rendu à la commande qui l'a ouvert, alerte de refus dans le formulaire, rendu à tous les rôles.

- **La commande de la barre d'onglets est un LIEN** (elle change l'adresse, §12.1), icône Lucide `Plus` à 16 px
  `aria-hidden` suivie du libellé « Nouveau channel » — jamais l'icône seule (§9). Elle vit **après les onglets des
  channels, avant le filet des entrées transverses** (§4) : elle agit sur la liste des channels, dont elle est la fin, et
  non sur le track entier. Elle n'est pas un onglet : **aucune bordure basse, jamais `aria-current`**, texte
  `--color-text-2`, survol `--color-hover`, `--radius-sm`, hauteur `--size-target`. Rendue aussi quand le track n'a aucun
  channel, à côté de « Aucun channel ».
- **La commande et le formulaire s'excluent** (§5.50) : pendant la saisie, la commande quitte la barre ; le focus lui
  revient à la fermeture, différé d'un rendu.
- **Le formulaire s'ouvre en tête de la zone principale**, sous la barre, `--color-surface`, `--radius-lg`, bordure
  `--color-border` : c'est le formulaire de channel du §5.13, le même composant. Le board ou la vue liste restent rendus
  dessous ; l'état vide « aucun channel » est remplacé par lui.
- **Après la création**, la vue s'ouvre sur le board du nouveau channel, son onglet actif et focalisé ; l'annonce est faite
  dans la région vivante.
- **L'état vide « aucun channel »** n'a plus de lien : son texte nomme « Nouveau channel » et la barre d'onglets, où vit le
  geste (§5.51, deuxième règle).
- **« Nouveau workflow » dans le formulaire de création d'un channel** est un **lien discret** placé sous le sélecteur de
  workflow : icône `Plus` 16 px `aria-hidden`, libellé « Nouveau workflow », `--color-brand`, `font-medium`, souligné — la
  forme du lien de l'état vide « aucun workflow » qu'il rejoint. Il est rendu dans les quatre états de la liste. Le
  formulaire de **modification** ne le porte pas.
- **Un workflow revenu de l'éditeur mais non affectable** se dit sous le sélecteur, `--text-sm`, `--color-text-2` : une
  information, pas une erreur — rien n'a été refusé.
- **Le bandeau de retour de l'éditeur** est une carte pleine largeur en tête de l'écran, au-dessus des colonnes :
  `--color-surface`, bordure `--color-border`, `--radius-lg`, rembourrage `--space-3`. À gauche, une phrase — « Vous créez
  un channel » puis, après une création, « Le workflow « … » sera présélectionné au retour » ; à droite, le lien
  **« Revenir au nouveau channel »**, forme primaire du lien de l'état « introuvable » (§5.5), icône `ArrowLeft` 16 px
  `aria-hidden` avant le libellé. Sous 768 px, le lien passe sous la phrase, pleine largeur. Le bandeau n'est pas une
  alerte : aucun `role="alert"`, aucune couleur d'état.
- **Une erreur de lecture de la liste des workflows est écrite** sous le libellé « Workflow », `role="alert"`,
  `--text-sm`, `--color-danger-on-soft` — *ajouté à la mise en œuvre* : le formulaire de l'arborescence ne rendait
  alors rien, un blanc que le §5.8 proscrit, et le lien « Nouveau workflow » rendu dans cet état devait être lisible
  comme une issue.
- **Un formulaire prend le focus à son OUVERTURE, jamais à un remontage** — *précision du §5.13, ajoutée à la mise en
  œuvre, défaut trouvé par l'E2E du guide flottant* : un formulaire déplacé d'une zone à l'autre par une relecture
  (l'état vide de l'éditeur, puis sa colonne de gauche) ne doit ni reprendre le focus à l'élément qui l'a, ni perdre
  sa saisie.
- **Aucune couleur, aucun jeton nouveau** ; une seule icône nouvelle dans ces écrans, `ArrowLeft`, déjà employée par le
  canevas d'objectifs (§5.29).

### 5.56 La plateforme — espaces, appartenances, attentes, superadministrateurs — `CRM-101`

*Écrit le 2026-10-20, avant le code (décision 627), après relecture intégrale de ce document.* Ce que l'écran lit,
envoie et refuse est spécifié par `docs/SPEC-plateforme.md` §6 et §7 ; ces règles ne disent que de quoi il a l'air.
Tout ce que le §5.13 pose vaut ici sans être répété : formulaires et confirmations **dans le flux — aucune modale**,
focus entrant dans le premier champ et rendu à la commande qui l'a ouvert (différé d'un rendu si elle a été démontée,
§5.25), alerte de refus `role="alert"` dans le bloc concerné, un seul bloc ouvert à la fois (§5.28).

- **L'ENTRÉE DE BARRE LATÉRALE « Plateforme », icône `ShieldCheck`, vient APRÈS « Réglages », en dernier.**
  La plateforme est au-dessus des espaces, qu'elle crée. Les autres entrées portent le travail ou la structure d'un
  espace. `ShieldCheck` ne sert aucun autre objet (§9).
  - **Elle n'est rendue que si la base dit `public.is_superadmin() = true`.** C'est la frontière du §5.29 ter, et
    non une extinction selon le rôle : l'écran ne lit aucun rôle dans le jeton, il rend une capacité que la base
    lui consent. Pendant la lecture, et en cas d'échec, l'entrée est absente : rendue « en attendant », elle
    proposerait une destination refusée.
  - **L'adresse ouverte sans le drapeau rend l'état de refus du §5.8**, `EtatRefus`, avec sa phrase. Aucune
    requête métier ne part, et la base refuserait de toute façon (`CLAUDE.md` §10).

- **LA SECTION EST UN ÉCRAN À ONGLETS-LIENS** — « Espaces », « Superadministrateurs », « Journal » —, sur le patron
  du §12.1 : `nav` étiquetée « Sections de la plateforme », liens, `aria-current="page"`, bordure basse de même
  épaisseur dans les deux états. Chaque onglet change l'adresse. `CRM-103` y ajoutera « Connecteur MCP ».

- **LES ESPACES SONT UN TABLEAU DU §5.9**, avec ses six colonnes : nom, identifiant court, domaine entrant,
  membres, administrateurs, attentes.
  - **Le nom est le lien vers la fiche**, jamais la ligne entière (§5.9).
  - **L'identifiant court et le domaine sont des données techniques** (`code`, §2). Un domaine absent laisse la
    cellule **vide** (§5.9).
  - **Les trois compteurs** sont alignés à droite, en chiffres tabulaires.
  - **Un espace sans administrateur porte la pilule `accent` « Aucun administrateur »** dans sa cellule, à côté du
    `0`. C'est un mot et non une teinte (§1), et une pilule de l'accent, pas du danger : c'est un travail à faire,
    pas une panne.

- **« NOUVEL ESPACE » EST PRIMAIRE, icône `Plus`, au-dessus du tableau ; l'état vide le porte aussi** (§5.13,
  surface qui agit).
  - **Le formulaire s'ouvre sous l'en-tête, dans le flux**, et la commande et lui s'excluent (§5.23). Il porte
    trois champs : « Nom », « Identifiant court », et « Domaine entrant », facultatif.
  - **Le texte d'aide de l'identifiant court dit ce que la base fera** : minuscules, chiffres et tirets, et il ne
    se modifie plus ensuite. Ce n'est **pas** une garde de saisie : aucune expression n'est vérifiée à l'écran,
    la base tranche et l'écran traduit (§5.3 ter).
  - **« Créer » est désactivé tant que le nom ou l'identifiant est blanc** : deux champs requis, non un droit
    (§5.50).
  - **Un succès ouvre la fiche du nouvel espace**, qui porte la suite : son premier administrateur (§5.50).

- **LA FICHE D'UN ESPACE** se compose de trois blocs, dans cet ordre : l'identité, les membres, les attentes. Une
  zone de danger les suit, séparée par une bordure haute `--color-border`, en bas de page (§5.3 : un retrait n'est
  pas ce qu'on vient faire sur une fiche).
  - **L'identité est une `dl`** (§5.20) : identifiant court et domaine entrant, en données techniques.
  - **« Modifier », secondaire compacte (`PencilLine`)**, ouvre un formulaire de deux champs, « Nom » et « Domaine
    entrant », avec **une seule commande d'enregistrement** : la fonction réécrit les deux à la fois (§5.34).
    L'identifiant court s'y lit **en phrase** et jamais en champ désactivé (§5.15) : « Identifiant court : … Il ne
    se modifie pas. »
  - **Un espace sans administrateur porte un bandeau `role="status"`** en `--color-accent-soft` /
    `--color-accent-on-soft`, icône `TriangleAlert`, sous l'identité : « Aucun administrateur : inscrivez une
    attente administratrice ou ajoutez un administrateur. » Il n'est pas une alerte : rien n'a échoué.

- **LES MEMBRES SONT UN TABLEAU DU §5.9** : nom, rôle, superadministrateur, depuis, commandes.
  - **Le rôle est un `select` dans sa cellule, qui écrit au choix** (§5.7 ter). Pendant le vol, la ligne garde sa
    valeur choisie. Sur un refus, la cellule revient à la valeur relue, et le message vit **sous le tableau**,
    `role="alert"` (§5.27). Le refus du dernier administrateur nomme le recours : « Un espace garde au moins un
    administrateur : nommez-en un autre avant de changer ce rôle. »
  - **« Superadministrateur » est une pilule `brand`, et seulement là où c'est vrai** : une pilule « non » sur
    chaque autre ligne dirait ce que son absence dit déjà (§5.35).
  - **« Retirer » est discret compact, icône `UserMinus`.** Il ouvre une **confirmation sur une ligne à elle**, en
    `colSpan`, sous la ligne concernée (§5.27). Elle nomme la personne et dit ce qui part avec l'appartenance : ses
    droits fins dans cet espace. Son bouton est destructif.
  - **« Ajouter un membre », secondaire, icône `UserPlus`**, ouvre sous le tableau un formulaire dans le flux. Il
    porte un champ de recherche « Personne » (nom, au moins deux caractères), la liste des résultats en `select`,
    le rôle, puis « Ajouter » (primaire).
    - **Une personne jamais venue n'est pas trouvable** : elle n'a pas de profil. Le texte d'aide le dit, et
      renvoie à l'inscription d'une attente.
    - **La liste n'offre que les personnes NON ENCORE membres** : c'est le refus d'une commande vouée à l'échec,
      non une garde de droit (§5.21).

- **LES ATTENTES SONT UN TABLEAU DU §5.9** : adresse, rôle, invitée par, depuis, commandes.
  - **L'adresse est une donnée technique** (`code`).
  - **« Invitée par » absent s'écrit « Auteur inconnu »** (§5.16).
  - **Une attente en suspens porte la pilule `accent` « En suspens »** à côté de son rôle, avec un nom accessible
    qui dit pourquoi : « En suspens : l'espace n'a pas encore d'administrateur ». Le calcul vient des données déjà
    lues — l'espace n'a aucun administrateur et l'attente n'est pas administratrice —, la même règle que la base
    (décision 593), jamais un droit.
  - **« Retirer » est discret compact, icône `MailMinus`, et n'a pas de confirmation.** Le geste ne détruit rien
    qu'un formulaire de deux champs ne repose : c'est l'écart motivé du §5.41.
  - **« Inscrire une attente », secondaire, icône `MailPlus`**, ouvre un formulaire : « Adresse » et « Rôle », puis
    « Inscrire » (primaire). Réinscrire une adresse remplace son rôle, et le texte d'aide le dit.

- **SUPPRIMER UN ESPACE.** « Supprimer l'espace », secondaire compacte avec `Trash2`, ouvre une confirmation dans le
  flux, sous la commande. La commande reste montée et devient désactivée (§5.40).
  - **La confirmation nomme l'espace, dit que la suppression est DÉFINITIVE**, qu'elle emporte tout ce qu'il
    contient, et que seule la restauration d'une sauvegarde la défait. Ce qu'elle emporte s'énumère depuis les
    données déjà lues : membres, attentes, puis une phrase pour le reste.
  - **Elle exige de SAISIR l'identifiant court.** Le bouton destructif reste désactivé tant que la saisie diffère :
    c'est l'état de la confirmation, pas un droit (§5.50). Le texte d'aide cite l'identifiant à saisir, entouré
    d'espaces insécables (§5.51).
  - **Le succès quitte la fiche pour la liste**, où un `role="status"` dit « Espace « … » supprimé ». La fiche d'un
    espace supprimé n'a plus de sujet (§5.40).

- **LES SUPERADMINISTRATEURS SONT UN TABLEAU DU §5.9** : nom, accordé par, depuis, commandes.
  - **Un drapeau amorcé s'écrit « Amorçage »** dans « accordé par » : c'est un fait à nommer, pas une cellule vide
    (§5.16).
  - **Une phrase sous le titre dit que les porteurs du rôle `admin` LeLabs le sont aussi**, sans figurer dans la
    liste : le CRM ne les connaît que par leur jeton (`docs/SPEC-plateforme.md` §10).
  - **« Retirer », discret compact `ShieldMinus`, ouvre une confirmation sur une ligne à elle** (§5.27). Le refus
    du dernier superadministrateur se lit sous le tableau et nomme le recours : « en accorder un autre d'abord ».
  - **« Accorder le drapeau », secondaire `ShieldPlus`**, ouvre le formulaire de recherche des membres, sans champ
    de rôle.

- **LE JOURNAL EST UN TABLEAU DU §5.9** : date, acteur, geste, détail.
  - **Le geste est un MOT, traduit par un dictionnaire fermé.** Un geste inconnu laisse la cellule **vide** et
    n'affiche jamais le code brut (§5.14).
  - **Le détail se compose par une clé par geste**, jamais par concaténation (§10) : « Rôle de {nom} : {avant} →
    {après} ».
  - **L'acteur absent s'écrit « Amorçage »** pour l'amorçage, et « Compte supprimé » sinon (§5.10).
  - **La pagination est une commande « Entrées plus anciennes »**, secondaire, sous le tableau, rendue tant que la
    page lue est pleine. Le tableau relu garde les lignes déjà lues, comme le §5.29 tranche 2 c.

- **L'ONGLET « Utilisateurs » — `CRM-101` T6, arbitrage A6, écrit le 2026-10-21 avant le code, après relecture
  intégrale de ce document.** Il vient entre « Espaces » et « Superadministrateurs ».
  - **Un champ de recherche au-dessus du tableau** : `input type="search"` du §5.7, libellé **visible** « Rechercher un
    utilisateur », icône `Search` en `aria-hidden` — celle de la palette (§5.46) : c'est le même geste. Il filtre par
    nom pendant la frappe, après 200 ms de repos. La liste précédente reste affichée sous `aria-busy` pendant la
    lecture suivante (§5.46) ; le squelette est réservé au premier chargement.
  - **Une phrase sous le titre** dit que les porteurs du rôle `admin` LeLabs y figurent sans que leur rôle de domaine
    soit affiché : le CRM ne le connaît que par leur jeton.
  - **UN TABLEAU DU §5.9** : nom, espaces, superadministrateur, connecteur, depuis.
    - **La cellule « Espaces » est une liste** (`ul`) : chaque appartenance est un **lien vers la fiche de l'espace**,
      suivi du rôle en pilule neutre (§5.6). La cellule se replie, et la ligne gagne de la hauteur pour une personne de
      plusieurs espaces. C'est l'écart que le §5.31 assume pour sa mention, et il est pris pour la même raison : en
      ellipse, des liens disparaîtraient. Aucun espace s'écrit « Aucun espace » (§5.16), jamais une cellule vide : ne
      plus appartenir à rien est un fait à nommer.
    - **« Superadministrateur » est une pilule `brand`, seulement là où c'est vrai** (§5.56, membres).
    - **« Connecteur »** porte la date de dernière activité, en donnée technique alignée à droite, ou le texte
      « Jamais connecté » (§5.14).
    - **« Depuis »** est la date du profil, en donnée technique alignée à droite (§5.16).
  - **La troncature est écrite** : à 200 lignes, « Les 200 premiers utilisateurs : affinez la recherche » sous le
    tableau (§5.43).
  - **États** (§5.8) : squelette au premier chargement, erreur avec reprise. Une recherche sans résultat s'écrit
    « Aucun utilisateur ne correspond à « … » », sans action. La liste n'est jamais vide sans recherche : le
    superadministrateur qui la lit en fait partie.
  - **Lecture seule, et l'absence est assumée** : poser une appartenance ou le drapeau reste dans la fiche d'un espace
    et dans l'onglet des superadministrateurs. Un second chemin d'écriture ferait une seconde définition du même geste
    (§5.48). `CRM-103` ajoutera à chaque ligne le lien vers les droits du connecteur.
- **L'ONGLET « Connecteur MCP » — `CRM-103` T2, écrit le 2026-10-21 avant le code, après relecture intégrale de ce
  document et de ses §5.58 et §5.59 ajoutés depuis.** Il vient en dernier, après « Journal ». Ce qu'il lit, envoie et
  refuse est au §8 de `docs/SPEC-mcp.md`.
  - **La page de l'onglet porte trois blocs, dans cet ordre :** les comptes venus au connecteur ; « Accorder des droits à
    un utilisateur » ; le journal des appels. On lit d'abord qui se sert du connecteur, puis comment en ouvrir l'accès
    à quelqu'un, puis ce qui s'y est passé.
  - **Les comptes sont un tableau du §5.9** : nom, adresse, dernière activité, espaces ouverts, drapeau.
    - **Le nom est le lien vers la fiche**, jamais la ligne entière.
    - **L'adresse est une donnée technique** ; la dernière activité et le nombre d'espaces ouverts sont alignés à droite,
      en chiffres tabulaires.
    - **« Superadministrateur » est une pilule `brand`**, seulement là où c'est vrai (§5.56, membres).
    - **Un compte sans profil porte la pilule `accent` « Sans profil dans le CRM »** à côté de son nom : c'est un mot,
      et un travail à faire (inscrire une attente), pas une panne.
    - **Vide** : « Personne n'est encore venu au connecteur. », sans action ; le bloc suivant porte le geste.
  - **« Accorder des droits à un utilisateur »** est le champ de recherche de l'onglet « Utilisateurs » (même libellé,
    même icône `Search`, même délai de repos), suivi d'une **liste de liens** vers la fiche de chaque utilisateur trouvé :
    le nom, puis « Jamais connecté » en `--color-text-2` s'il n'est jamais venu. Rien n'est listé tant que le champ est
    vide : la liste complète vit dans l'onglet « Utilisateurs », qui porte aussi, par ligne, un lien « Droits du
    connecteur » vers la même fiche. *Précisé à l'écriture du code* : ce lien vit dans une colonne « Commandes » à part,
    comme dans les autres tableaux de la plateforme, à la cible de 40 px (§8). Glissé sous la date du connecteur, il
    aurait été une cible de vingt pixels. Son nom accessible nomme la personne.
  - **UNE LIGNE PAR CELLULE, ET LES TABLEAUX DÉFILENT — deux défauts trouvés en regardant les captures de T3** (`CLAUDE.md`
    §16, 2026-10-23). À 900 px puis à 390 px, la cellule du nom des comptes se repliait : le nom sur deux lignes, et la
    pilule « Sans profil dans le CRM » cassée mot à mot en une bulle de cinq lignes. C'est la règle du §5.9 — une seule
    ligne par cellule — que le tableau doit tenir en défilant dans son conteneur (§12.6). La cellule est donc
    `whitespace-nowrap`. Dans la matrice, la colonne des familles, écrasée à 390 px, cassait « Toute la famille » dans son
    propre bouton : c'est le §5.28 pour une colonne de commandes. Elle garde `28ch` au moins, sa ligne de commande est
    `whitespace-nowrap`, et la matrice défile dans son conteneur. La preuve de palier mesure les deux hauteurs.
  - **Le nom accessible d'une case écrit l'action en minuscules**, « Affaires : modifier », comme une phrase ; l'en-tête
    de colonne garde sa majuscule. *Écrit à l'écriture du code.*
  - **Le journal des appels est un tableau du §5.9** : date, compte, outil, espace, issue, durée.
    - **L'issue est un MOT**, traduit par un dictionnaire fermé : « Réussi », « Refusé par la matrice », « Refusé par le
      CRM », « Erreur », « Réponse trop volumineuse ». Une issue autre que « Réussi » porte la pilule `accent` ; aucune
      ne porte la teinte de danger : un refus est le contrôle qui joue, pas une panne.
    - **L'outil est une donnée technique** (`code`) ; la durée est alignée à droite, suffixée « ms » dans son propre
      élément (§5.11).
    - **Un filtre par issue**, `select` du §5.7 avec une option vide en tête qui le lève (§5.22), au-dessus du tableau.
    - **« Entrées plus anciennes »** pagine, comme le journal de la plateforme.
  - **LA FICHE D'UN UTILISATEUR, `/plateforme/mcp/:sub`**, porte dans cet ordre : son identité, l'espace choisi, la
    matrice, puis son propre journal des appels.
    - **L'identité** : le nom en titre ; l'adresse en donnée technique quand le connecteur la connaît ; la dernière
      activité, ou la phrase « Jamais connecté au connecteur : ces droits vaudront dès sa première connexion. » ; la
      pilule « Superadministrateur » le cas échéant.
    - **Un compte sans profil n'a pas de matrice.** Un bandeau `role="status"` `--color-accent-soft` /
      `--color-accent-on-soft`, icône `TriangleAlert`, le dit : ses droits seraient sans effet ; inscrivez une attente
      à son adresse dans un espace (§5.56). C'est une information, pas une alerte : rien n'a échoué.
    - **Le sélecteur d'espace est un `select` natif** à libellé visible, sans option vide : on choisit toujours un
      espace. Chaque option porte le nom de l'espace, puis le rôle de la personne ou « pas membre ». L'espace choisi vit
      dans l'adresse (`?espace=<slug>`), le premier par défaut.
    - **Le rôle dans l'espace choisi s'écrit sous le sélecteur.** Hors de l'espace, un bandeau `role="status"`
      `--color-accent-soft` / `--color-accent-on-soft`, icône `TriangleAlert`, dit : « Ces droits resteront sans effet
      tant que cette personne n'est pas membre de l'espace : le connecteur agit en son nom. » L'écran n'interdit pas
      d'accorder : l'appartenance peut venir ensuite.
    - **LA MATRICE EST UN TABLEAU DU §5.9** : les familles en lignes — sept, **huit depuis `CRM-108`**, qui ajoute
      « Recettes » après « Budgets » (§5.60), **neuf depuis `CRM-114`**, qui ajoute « Organisations » après
      « Contacts » (§5.64), **dix depuis `CRM-118`**, qui ajoute « Workflows » après « Structure », avec sa phrase de
      portée « Créer, modifier et archiver les workflows, leurs étapes, transitions et formulaire, le catalogue de nœuds ; versions, copie, workflow d'un channel. La lecture d'un workflow reste à Structure. »
      (`docs/SPEC-mcp.md` §9.2 *undecies* ; aucune autre forme ne change) — (`th scope="row"`, leur libellé et, dessous en
      13 px `--color-text-2`, ce qu'elles couvrent), les quatre actions en colonnes (`th scope="col"`). Chaque cellule
      porte une case native de 24 px (§5.7 bis), sa ligne à la hauteur de cible, et un **nom accessible qui nomme la
      famille ET l'action** — « Affaires : modifier » (§5.15, grille champ × étape). Une case n'écrit rien seule.
    - **« Toute la famille » et « Toute l'action »** sont deux boutons discrets compacts, dans l'en-tête de leur ligne et
      de leur colonne : ils cochent tout, ou décochent tout quand tout est déjà coché. Leur nom accessible nomme la
      famille ou l'action.
    - **UNE SEULE COMMANDE D'ENREGISTREMENT**, « Enregistrer les droits » (primaire), et « Annuler les modifications »
      (secondaire) : la fonction remplace la matrice entière d'un espace, et une case qui écrirait seule renverrait les
      vingt-sept autres (§5.34). Toutes deux sont désactivées tant que rien n'est modifié — un état de la saisie, jamais
      un droit (§5.50) ; une mention « Modifications non enregistrées » en 13 px `--color-text-3` le dit dès qu'il y en a.
    - **Tant que des modifications ne sont pas enregistrées, le sélecteur d'espace est désactivé**, et son texte d'aide
      dit pourquoi : « Enregistrez ou annulez les modifications avant de changer d'espace. » Changer d'espace les
      perdrait sans le dire.
    - **Un superadministrateur franchit la matrice** : un bandeau neutre `role="status"` (`--color-hover`, icône `Eye`,
      la forme du §5.29 ter) le dit en tête de la matrice, et les cases restent rendues et **désactivées lisibles**,
      avec leur valeur — la frontière du §5.29 ter : c'est la base qui rend le drapeau sur la fiche, jamais un rôle lu.
    - **L'issue d'un enregistrement** se lit sous la commande : « Droits enregistrés. » en `role="status"`, ou le refus
      traduit en `role="alert"`, la saisie conservée (§5.7 ter). La matrice est relue après un succès.
  - **Le journal de la plateforme détaille `mcp_grants_set`** : « Droits de {nom} dans {espace} : {avant} → {après} »,
    les deux comptes de cases accordés par clé (« aucune case », « 1 case », « n cases », §10).
  - **Aucune couleur, aucun jeton nouveau ; aucune icône nouvelle** : `Search`, `TriangleAlert` et `Eye` sont reprises
    pour les mêmes objets.
- **LES REFUS SONT TRADUITS PAR UN DICTIONNAIRE FERMÉ** — un texte par code du §6.1 de la spécification —, et un
  code inconnu rend le texte générique, jamais le message brut de la base (§5.34).

- **SOUS LE PALIER `md`, LES TABLEAUX DÉFILENT DANS LEUR CONTENEUR** `.indique-debordement-x` (§12.6), les blocs dans
  une ligne de tableau sont épinglés au bord visible (§5.27), et les formulaires passent en une colonne. La page ne
  défile jamais horizontalement (§7).

- **Aucune couleur, aucun jeton nouveau.** Sept icônes Lucide nouvelles, aucune ne servant déjà un autre objet (§9) :
  `ShieldCheck`, `ShieldPlus`, `ShieldMinus`, `UserPlus`, `UserMinus`, `MailPlus`, `MailMinus`. L'onglet
  « Utilisateurs » (T6) n'en ajoute aucune : `Search` est reprise de la palette (§5.46), pour le même geste.

- **LES ADRESSES DES AFFAIRES — `CRM-123`, écrit le 2026-11-01 avec le code, après relecture intégrale de ce document**
  (décision 804, `docs/SPEC-cards.md` §3.6 points 5, 7, 8 et 9).
  - **« Modifier » porte un troisième champ, « Préfixe des adresses d'affaire »**, en donnée technique (`font-mono`),
    après le domaine entrant, sous la même commande d'enregistrement unique (§5.34). Son texte d'aide dit ce que la base
    fera : le préfixe suit le motif d'alias du serveur et ne vaut que pour les affaires créées ensuite. **Une ligne
    d'exemple suit le champ**, en 13 px `--color-text-2` — « Exemple : app-xxxxxxxx@p2enjoy.fr » — et se recompose à
    chaque frappe, en minuscules comme la base rangera la saisie. Le champ la cite par `aria-describedby`, avec son
    aide. **Aucune garde de saisie** (§5.3 ter) : un préfixe hors forme est envoyé, et son refus traduit sous les champs
    dit la forme attendue.
  - **UNE SECTION « Adresses des affaires » SUIT L'IDENTITÉ**, avant les membres : `h2` en `--text-h3`, puis une `dl`
    (§5.20) — « Préfixe des adresses d'affaire » et « Forme d'une adresse », toutes deux en `code`. C'est une section et
    non une ligne de l'identité, parce qu'elle porte un geste qui n'est pas « Modifier ».
  - **Le décompte des affaires hors préfixe est une phrase, jamais un chiffre nu** (§5.36). À zéro, une phrase en 13 px
    `--color-text-2` dit que toutes les affaires suivent le préfixe, **sans commande** : un geste sans objet ne se rend
    pas (§5.21). Non nul, c'est le bandeau `role="status"` `--color-accent-soft` / `--color-accent-on-soft`, icône
    `TriangleAlert`, de « Aucun administrateur » : un travail à faire, pas une panne. Le compte s'accorde par clé (§10).
  - **« Régénérer les adresses »**, secondaire compacte, icône Lucide **`RefreshCw`**, sous le bandeau. Elle reste
    montée et devient désactivée pendant sa confirmation (§5.40). **`RefreshCw` et non `RotateCw`** : celle-ci porte
    « Régénérer le secret » d'un webhook (§5.79), un autre objet, et le §9 interdit qu'une icône serve deux objets.
  - **LA CONFIRMATION VIT DANS LE FLUX, SOUS LA COMMANDE** (§5.13), et dit ce que le geste coûte, en trois phrases : la
    question avec le nombre d'affaires ; l'effet — une nouvelle adresse au préfixe, corbeille comprise, aucun message
    déplacé ; la conséquence — un message écrit à une ancienne adresse ne sera plus classé, et l'ancien alias est à
    garder le temps que les échanges se terminent. **Son bouton est destructif** : comme « Régénérer le secret »
    (§5.79), le geste rompt ce que des tiers connaissent. `Échap` et « Annuler » la referment et rendent le focus à la
    commande. Le refus se lit dans la confirmation, `role="alert"`, qui reste ouverte.
  - **LE SUCCÈS** relit la fiche, s'annonce sous la section en `role="status"` — « Adresses régénérées : 12
    affaires. » — et porte le focus au **titre de la section** (`tabIndex=-1`) : la commande disparaît avec le
    décompte, et le focus ne reste jamais sur un élément qui disparaît (§5.13).
  - **Un seul bloc ouvert sur la fiche** (§5.28) : la confirmation compte parmi eux.
  - **LE JOURNAL APPREND UN GESTE**, `card_addresses_regenerated` : « Adresses d'affaire régénérées », détail par clé
    « 12 adresses au préfixe « app- » ».
  - **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `RefreshCw`.**

### 5.57 Les pages du connecteur MCP — `CRM-102`

*Écrit le 2026-10-20, avec la tranche T3, après relecture intégrale de ce document.* Le connecteur (`mcp/`) est un service
Python qui rend lui-même quatre pages publiques — accueil, « Droits en attente », « Compte en attente de vérification »,
« La connexion n'a pas abouti » — et sert la page de **consentement** de FastMCP. Ce qu'elles disent et quand elles
paraissent est spécifié par `docs/SPEC-mcp.md` §3 et §4 ; ces règles ne disent que de quoi elles ont l'air.

- **CE SONT DES SURFACES AUTONOMES DU §5.12** : fond `--color-bg`, une carte `--color-surface`, `--radius-lg`, bordure
  `--color-border`, ombre de carte, à la largeur d'un formulaire court ; centrée à partir de 768 px, alignée en haut avec
  16 px de marge en dessous. Aucune coquille : ni barre latérale, ni onglets — elles vivent hors de la webapp.
- **LES JETONS SONT CEUX DE `webapp/src/styles/tokens.css`, mêmes valeurs ET mêmes mélanges `color-mix`**, déclarés une
  fois sur `:root` dans `mcp/crm_mcp/pages.py` et consommés par les règles. Deux déclarations du même jeton qui
  divergeraient feraient deux chartes : la première écriture, reprise d'Evoliz, portait trois valeurs de la charte
  d'Evoliz — trouvées à la relecture de ce document, corrigées avant toute livraison. Le corps du texte est en
  `--color-text` (§2).
- **UNE LIGNE DE MARQUE OUVRE LA CARTE** : l'icône Lucide `Plug` en `--color-brand`, puis « P2Enjoy CRM — connecteur
  MCP » en 13 px `--color-text-2`. `Plug` ne sert aucun autre objet (§9) : il dit ce qu'est le service — une prise entre
  l'assistant et le CRM.
- **UNE ATTENTE ET UN REFUS SONT LES DEUX SURFACES DU §5.12, et rien d'autre.** Attente — « Droits en attente », « Compte
  en attente de vérification » : `--color-accent-soft` / `--color-accent-on-soft`, icône `CircleDashed`, `role="status"`,
  l'adresse concernée en donnée technique. Refus — « La connexion n'a pas abouti » : `--color-danger-soft` /
  `--color-danger-on-soft`, icône `TriangleAlert`, `role="alert"`. **Jamais le sablier** que la page d'Evoliz employait :
  dans le CRM, `Hourglass` porte « Affaires figées » (§5.37), et le §9 interdit qu'une icône serve deux objets.
- **L'ACCUEIL DONNE L'ADRESSE DU CONNECTEUR** dans un champ en lecture seule, en donnée technique, avec « Copier
  l'adresse du connecteur » — secondaire, icône `Copy`, celle de la copie d'adresse de la fiche d'affaire (§5.3 bis), le
  même geste. La confirmation remplace l'état dans une région `role="status"`, et **son échec est dit** : le champ est
  alors sélectionné pour une copie au clavier (§5.3 bis).
- **L'ACCUEIL MÈNE À L'ADMINISTRATION — précision T6, écrite le 2026-10-21 avant le code, après relecture intégrale de
  ce document.** Sous le titre « Administrer », la phrase dit qui accorde les droits et où ; un **lien en forme de bouton
  secondaire** la suit : « Ouvrir la plateforme du CRM », icône `ShieldCheck` en `aria-hidden`.
  - **`ShieldCheck` est celle de l'entrée « Plateforme » de la webapp** (§5.56). C'est le même objet, et le §9
    n'interdit une icône partagée qu'entre deux objets distincts (§5.33).
  - **Un lien, parce qu'il change d'adresse** (§12.1) ; **en forme de bouton**, parce qu'un lien pris dans une phrase
    n'atteint pas la cible de 40 px du §8. Il garde la hauteur `--size-target` et le focus visible.
  - **Secondaire et non primaire** : l'objet de la page reste l'adresse du connecteur, et l'administration ne concerne
    que les superadministrateurs.
  - **Rendu à tous** (§5.51) : la webapp refuse elle-même à qui n'a pas le drapeau (§5.56).
  - **Il s'ouvre dans le même onglet.** La webapp est le même produit : ce n'est pas la sortie annoncée d'un lien
    externe (§5.20).
- **LA PAGE DE CONSENTEMENT EST CELLE DE FASTMCP, ET C'EST UN ÉCART NOMMÉ.** Sa mise en page, ses textes en anglais et son
  lien d'aide « Why am I seeing this? » appartiennent à la bibliothèque, dont la version est épinglée
  (`docs/SPEC-mcp.md` §14). Le connecteur y insère trois choses, et seulement trois :
  - **la case « Stay signed in »**, décochée, 24 px à l'accent `--color-brand`, sur une ligne de `--size-target` dont le
    libellé est la cible étendue (§5.7 bis), avec son texte d'aide ;
  - **la charte** : l'accord « Allow Access » en **primaire** `--color-brand`, le refus « Deny » en **secondaire** —
    l'accord vert et le refus gris de la bibliothèque dérogeaient au §5.5 —, le focus visible 2 px `--color-brand`, les
    noms de l'application et du serveur en `--color-brand` ;
  - **le monogramme « P2 » à la place du logo de FastMCP**, comme icône du serveur MCP. Le logo de la bibliothèque était
    chargé depuis un **domaine tiers** à chaque affichage, ce qui transmettait l'adresse de la personne à ce tiers sans
    rien lui demander (`CLAUDE.md` §11) : la page ne charge plus aucune ressource hors du connecteur, et la preuve
    `e2e/ui/connecteur-mcp.spec.ts` le mesure. Le lien d'aide vers la documentation de FastMCP reste : c'est un lien que
    l'on suit ou non, pas une ressource chargée.
- **LES TEXTES DES PAGES SONT ÉCRITS DANS LE SERVICE**, en français, sans le système de traduction de la webapp (§10) :
  c'est un autre processus, sans bundle ni clé partagée. L'écart est borné à ces quatre pages. Les guillemets français et
  les deux-points y portent leurs espaces insécables (§5.51).
- **QUATRE PALIERS, AUCUN DÉFILEMENT HORIZONTAL** (§7), mesuré par `e2e/ui/connecteur-mcp.spec.ts` sur les cinq pages ;
  cibles d'au moins `--size-target` (§8), focus visible partout.
- **Aucune couleur, aucun jeton nouveau.** Une icône Lucide nouvelle, `Plug`, qui ne sert aucun autre objet (§9) ;
  `ShieldCheck` est reprise du §5.56 depuis T6, pour le même objet.

### 5.58 L'infobulle de description — `CRM-105`

*Écrit le 2026-10-21, avant le code (décision 629), après relecture intégrale de ce document.* Ce que les écrans lisent
est spécifié par `docs/SPEC-tracks.md` §7, `docs/SPEC-channels.md` §5, `docs/SPEC-workflow-engine.md` §7.2 et
`docs/SPEC-cards.md` §12.3 ; ces règles ne disent que de quoi l'infobulle a l'air et comment elle se comporte. Le
composant est unique, `webapp/src/components/ui/Infobulle.tsx` : quatre écrans qui montrent la même sorte de donnée la
montrent de la même façon.

- **ELLE VIT SUR QUATRE ÉLÉMENTS, ET SUR EUX SEULS** : la pilule d'un track dans la barre latérale (§5.5 bis), l'onglet
  d'un channel (§12.1), le titre d'une affaire sur sa carte de board (§5.1) et dans sa ligne de vue liste (§5.9).
  L'élément ne change ni de forme, ni de cible, ni de rôle : c'est toujours le même lien.
  **RÉVISÉ PAR `CRM-133` (2026-11-07, décisions 869 et 870) : DEUX ÉLÉMENTS DE PLUS, l'étape.** L'en-tête d'une
  colonne du board (§5.1) et le nom de l'étape de chaque rattachement, sur la fiche d'une affaire, montrent la
  description **effective** de l'étape — sa surcharge, sinon celle de son nœud (`docs/SPEC-workflow-engine.md`
  §7 sexies). Ni l'un ni l'autre n'est un lien : la bulle s'accroche donc à un **bouton d'information** posé juste après
  le nom, icône Lucide **`Info`** à 16 px dans une cible de `--size-target` (§8), bouton discret, nom accessible
  « Description de l'étape {étape} », `aria-describedby` vers la bulle ouverte. Il s'ouvre au survol, au focus et à la
  touche Entrée, se ferme à Échap. **Sans description effective, aucun bouton** : la règle suivante vaut pour lui. La
  bulle se pose **sous** le bouton, comme pour un onglet. Aucune couleur ni aucun jeton nouveau ; une icône Lucide
  nouvelle, `Info`, qui ne sert aucun autre objet (§9).
  *Écrit à la mise en œuvre (2026-11-10), d'après les captures (`CLAUDE.md` §16)* : **la cible garde ses 40 px sans
  pousser la ligne** — une marge verticale négative de 8 px (`-my-2`) ; sans elle, l'en-tête d'une colonne qui porte le
  bouton était 12 px plus haut que ses voisines, et les montants cumulés ne s'alignaient plus d'une colonne à l'autre.
  **Sur la fiche, la ligne d'un rattachement reste du TEXTE**, le bouton y est un bloc en ligne (`align-middle`) : mise
  en `flex`, elle perdait les espaces de bord de ses séparateurs (« ·36 000,00EUR »). Le composant est
  `webapp/src/app/BoutonDescriptionEtape.tsx`, commun aux deux emplacements ; `Infobulle` reçoit `ouvrirAEntree`, réservé
  à ce bouton : sur un lien, Entrée navigue, et la bulle resterait sur l'écran d'arrivée.

- **ELLE N'EXISTE QUE S'IL Y A UNE DESCRIPTION.** Une description absente, vide ou faite de blancs ne rend **rien** —
  ni bulle, ni texte masqué, ni changement de l'élément, dont le `title` reste celui d'avant. Une bulle qui ne dirait
  que le nom déjà écrit serait du bruit (§5.36).

- **ELLE REMPLACE LE `title` NATIF, ET C'EST POURQUOI ELLE NOMME L'OBJET EN TÊTE.** Deux infobulles superposées — celle
  du système, puis la nôtre — se liraient comme un défaut. Le `title` portait le nom complet : d'un libellé ellipsé
  (§5.9), et de la pilule réduite à son icône au palier 1024–1279 px (§7, §12.3). La bulle le porte donc à son tour,
  en graisse moyenne `--color-ink`, puis la description en 13 px `--color-text-2`. Rien de ce que le `title` donnait
  n'est perdu.

- **LA DESCRIPTION EST UNE DONNÉE, JAMAIS UNE TRADUCTION** (§10), rendue en texte pur, **retours à la ligne préservés**
  (`white-space: pre-line`, §5.39) et repliée sur les mots longs. Aucun markdown n'est interprété (§5.10).

- **SURFACE.** `--color-surface`, bordure `--color-border`, `--radius-sm`, ombre `--shadow-card-hover` — le relief de la
  seule autre surface flottante, le guide (§5.49) —, rembourrage 8 px / 12 px. Largeur au plus `40ch`, la colonne de
  prose courte du §5.43, et au plus la fenêtre moins 32 px. **Hauteur au plus `min(50vh, 320px)`, et au-delà la bulle
  défile en elle-même** : une description d'affaire n'a pas de longueur bornée en base, et la tronquer en perdrait la
  fin — elle n'est lue nulle part ailleurs dans l'interface.

- **ELLE EST RENDUE À LA RACINE DU DOCUMENT, PAS DANS SON ÉLÉMENT.** La barre latérale, la barre d'onglets, le board et
  le tableau défilent dans leur propre conteneur (§7, §12.6) ; une bulle posée dedans y serait rognée. Elle est donc
  positionnée sur l'élément (`position: fixed`) : **sous** lui, à 8 px, pour un onglet, une carte et une ligne ; **à
  sa droite** pour une pilule de la barre latérale, qui occupe le bord gauche de l'écran. Faute de place, elle passe
  de l'autre côté. **Son cadre est borné à la fenêtre, 16 px de marge** : bord gauche ≥ 16, bord droit ≤ largeur − 16 —
  la règle de mesure du §5.43, que la preuve de palier vérifie sur la bulle elle-même.

- **EMPILEMENT `z-50`**, au-dessus de tout : du tiroir et des panneaux de l'en-tête (`z-40`), du voile (`z-30`) et du
  guide flottant (`z-20`, §5.49). Elle n'est ouverte que sur l'élément sous le pointeur ou sous le focus : rien de ce
  qu'elle couvre n'est alors ce qu'on vise.

- **QUAND ELLE S'OUVRE.** Au **survol**, après **400 ms** (`DELAI_OUVERTURE_INFOBULLE`) : traverser la barre latérale
  ou une colonne du board ne fait pas clignoter une bulle par élément. Au **focus clavier** (`:focus-visible`), **sans
  délai** — la parité du §8. **Jamais au clic** : un focus posé par la souris n'ouvre rien, et appuyer referme une
  bulle ouverte, sans quoi elle resterait sur l'écran d'arrivée après la navigation.

- **QUAND ELLE SE FERME — les trois critères du WCAG 1.4.13.** *Masquable* : `Échap` la referme sans déplacer ni le
  pointeur ni le focus. *Survolable* : le pointeur peut passer de l'élément à la bulle, qui reste ouverte tant qu'il
  est sur l'un ou l'autre ; elle se ferme **150 ms** après qu'il les a quittés (`DELAI_FERMETURE_INFOBULLE`), le temps
  de franchir l'écart de 8 px. *Persistante* : aucune minuterie ne la ferme d'elle-même. Elle se ferme aussi à la perte
  du focus, au début d'un glisser-déposer, au défilement et au redimensionnement — sa position deviendrait fausse.

- **LE LECTEUR D'ÉCRAN N'ATTEND PAS LA BULLE.** La description est aussi un texte `sr-only`, toujours présent à côté du
  lien et cité par son `aria-describedby` ; la bulle visuelle est `aria-hidden`. Un lecteur d'écran l'entend au focus,
  ouverte ou non — y compris sur mobile, où il n'y a pas de survol. Le nom de l'objet n'est pas répété dans ce texte :
  c'est déjà le nom accessible du lien.

- **AUCUN MOUVEMENT.** Ni fondu, ni translation : une bulle qui paraît sous le pointeur n'a rien à raconter de son
  arrivée, et `prefers-reduced-motion` n'a donc rien à retirer (§6).

- **LIMITE ASSUMÉE : AU TOUCHER, LA BULLE NE PARAÎT PAS.** Toucher l'un de ces quatre éléments navigue ; aucun appui
  long n'est inventé. La description reste annoncée aux lecteurs d'écran par `aria-describedby`.

- **LIMITE ASSUMÉE : AU CLAVIER, UNE BULLE QUI DÉFILE NE SE FAIT PAS DÉFILER** — *écrit à la mise en œuvre*. La bulle est
  `aria-hidden` et ne prend pas le focus ; au-delà de `min(50vh, 320px)`, sa fin ne se lit qu'à la souris, ou entière par
  le lecteur d'écran. Mesuré sur la plus longue description du seed (549 caractères) : elle tient sans défiler aux quatre
  paliers (`docs/captures/CRM-105/`).

- **Aucune couleur, aucun jeton de couleur, aucune icône nouvelle.** Deux durées nouvelles, déclarées une fois dans le
  composant et nommées ici ; la surface emprunte au §5.49 son relief et au §5.43 sa largeur et sa règle de cadre.

**ÉPINGLÉE — `CRM-148`** (*écrit le 2026-11-17, avant le code ; décision 929 ; lecture ciblée de ce document : §1 à §4,
§6 à §12, §5.58, §5.43, §5.49, §5.5, §5.13*). Une description longue ne se lisait pas : la bulle écoutait le défilement de
toute la page pour se fermer, et le défilement de son propre texte la fermait. Ces règles **révisent** « quand elle se
ferme », « le lecteur d'écran n'attend pas la bulle » et la limite clavier ci-dessus, pour **toutes** les bulles du
composant — track, channel, affaire, étape (§5.58 révisé par `CRM-133`) et pastille « aussi rattachée ».
- **SON PROPRE TEXTE DÉFILE SANS LA FERMER**, épinglée ou non : un défilement dont la cible est dans la bulle ne la ferme ni
  ne la déplace. Les autres défilements la ferment toujours quand elle n'est pas épinglée.
- **UN CLIC DANS LA BULLE OUVERTE L'ÉPINGLE**, n'importe où dans elle. Épinglée, elle ne se ferme plus quand le pointeur
  la quitte, ni à la perte du focus, ni à un clic hors d'elle : **seulement à sa croix et à `Échap`** (décision 929). Un
  appui sur l'élément lui-même la ferme toujours, épinglée ou non — il navigue ou commence un glisser-déposer.
- **LA CROIX** paraît **seulement** sur une bulle épinglée, en haut à droite, sur la ligne du nom : bouton discret (§5.5),
  icône Lucide **`X`** 16 px dans une cible `--size-target` (§8), nom accessible « Fermer la description de {nom} ». Le nom
  se replie à sa gauche ; la croix ne le recouvre jamais. Elle est la seule différence visible d'une bulle épinglée : même
  surface, même relief, même largeur.
- **ÉPINGLÉE, SEUL LE TEXTE DÉFILE** : le nom et la croix restent en tête, et le texte défile sous eux, dans la même hauteur
  maximale de bulle. Le texte devient une région atteignable au clavier (`tabindex="0"`, nommée « Description de {nom} »),
  que les flèches font défiler.
- **ÉPINGLÉE, ELLE SUIT SON ÉLÉMENT** : au défilement de la page ou d'un conteneur, et au redimensionnement, elle se recale
  sur lui par la même règle de position, toujours bornée à la fenêtre (16 px). Un élément sorti de la fenêtre laisse la
  bulle à son bord.
- **AU CLAVIER, `Flèche bas` L'ÉPINGLE** quand elle est ouverte sur l'élément qui a le focus, et place le focus dans son
  texte. `Tab` va du texte à la croix et revient au texte — deux arrêts, sans en sortir ; `Échap` ou la croix la ferment
  et **rendent le focus à l'élément**, sans la rouvrir. La touche ne fait rien d'autre sur ces éléments : aucun ne
  l'emploie déjà.
- **LE LECTEUR D'ÉCRAN** : épinglée, la bulle n'est plus `aria-hidden` ; c'est une boîte de dialogue **non modale**
  (`role="dialog"`, nommée par le nom de l'objet), sans voile ni piège de focus au-delà de ses deux arrêts. Le focus qui y
  entre l'annonce ; le texte `sr-only` de l'élément reste en place, ouverte ou non.
- **UNE SEULE BULLE ÉPINGLÉE À LA FOIS** : en épingler une autre ferme la première. Survoler un autre élément y ouvre sa
  bulle ordinaire, par-dessus.
- **AU CLIC DE SOURIS, LE FOCUS NE BOUGE PAS** : épingler à la souris n'affiche aucun anneau ; la croix rend le focus à
  l'élément sans le rouvrir.
- **Limites révisées** : la limite clavier ci-dessus est levée (`Flèche bas`). Au toucher, rien ne change : la bulle ne
  paraît pas.
- **LE TEXTE MASQUÉ EST FIXE, NON ABSOLU** — *défaut trouvé par la preuve de palier de `CRM-148` (2026-11-17), présent
  depuis `CRM-105`*. Le texte `sr-only` de la description, rendu à côté de l'élément, est positionné en absolu par
  `sr-only` ; dans une carte du board, sans ancêtre positionné, il s'échappait du conteneur défilant et faisait défiler la
  **page** (1565 px de large pour une fenêtre de 900, à chaque palier). Il porte donc `position: fixed`, qui ne compte pas
  dans le défilement du document et reste lu par les lecteurs d'écran. *Écarté* : l'enveloppe `relative` du §5.16, qui
  ajouterait un élément — donc un écart de `gap` — dans les mises en page `flex` des appelants. La preuve de palier mesure
  désormais la largeur de défilement de la page, bulle épinglée ouverte.
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide, `X`**, déjà employée pour retirer une pièce jointe (§5.4 sexies) :
  le même signe de fermeture d'une petite surface, que la demande nomme.

### 5.59 La commande refusée par une capacité de la base — `CRM-093`

*Écrit le 2026-10-21, avant le code des écrans (décision 628 et sa précision), après relecture intégrale de ce document.*
Ce que l'interface lit et ce qu'elle fait d'une commande est spécifié par `docs/SPEC-droits-interface.md` §2 à §4 ; ces
règles ne disent que de quoi cela a l'air.

**LA FRONTIÈRE DU §5.29 TER VAUT DÉSORMAIS POUR TOUT LE PRODUIT.** Le canevas d'objectifs (§5.29 ter) et la plateforme
(§5.56) l'appliquaient seuls : si l'écran doit **lire un rôle** pour éteindre, c'est interdit ; si **la base lui dit sur
la ligne** qu'il ne peut pas écrire, l'éteindre est la forme juste. Trois capacités sont rendues ainsi, par les fonctions
mêmes de la RLS : **administrer l'espace** et **éditer l'espace** (colonnes calculées de `workspaces`), **écrire sur un
channel** (colonnes calculées de `channels` et `cards`). **Les mentions « aucune commande n'est éteinte d'avance selon le
rôle »** des §5.3, §5.3 ter, §5.3 quater, §5.4 ter, §5.4 quater, §5.13, §5.16, §5.18, §5.21, §5.23, §5.25 à §5.28, §5.40,
§5.42 et §5.50 restent vraies au mot près — aucun rôle n'est lu — ; elles se lisent désormais avec celle-ci : une
commande dont la capacité est **refusée par la base** est rendue désactivée avec son motif, et c'est l'arbitrage du
responsable (décision 628 : « désactivé avec motif », et non masqué).

- **La commande reste MONTÉE, `disabled`, LISIBLE** — contraste conservé, jamais `opacity-50`, son étiquette intacte : une
  commande éteinte apprend ce qu'on pourrait faire ailleurs (§5.29 ter). Elle n'est **jamais masquée**.
- **UN MOTIF PAR BLOC, PAS PAR COMMANDE.** Le motif est le composant partagé `MotifLectureSeule`
  (`webapp/src/components/ui/MotifLectureSeule.tsx`), la forme exacte du bandeau du §5.29 ter : fond `--color-hover`,
  bordure `--color-border`, texte `--color-ink`, icône `Eye` décorative, `role="status"`, `max-w-[70ch]`. Il est posé en
  tête du bloc dont les commandes sont refusées, et chacune le cite par `aria-describedby`. Il dit d'abord ce que l'écran
  permet — consulter —, puis ce qu'il refuse et à qui le geste revient ; il ne promet aucune démarche.
- **Quatre motifs génériques** : l'écran réservé aux administrateurs, l'écran réservé aux administrateurs et aux
  business developers, le channel dont on ne peut pas modifier les affaires, l'affaire qu'on ne peut pas modifier
  (`rights.readonly.*`). *Corrigé à l'écriture de `CRM-070` T2* : la première rédaction disait « pas un de plus », mais
  l'écriture des écrans de `CRM-093` en a ajouté sept, chacun parce qu'un bloc mêlait des lignes permises et refusées
  et que le motif générique y aurait menti — la corbeille (structure, affaire), l'inbox (retrait, suggestion), les
  boîtes et les identités de messagerie, l'index des réglages. **La règle est désormais celle-ci** : un écran entier
  refusé emprunte un motif générique ; un motif propre n'est écrit que pour un bloc dont il faut dire **quelles
  lignes** sont éteintes. Réglages ▸ Membres (§5.61) emprunte le motif générique de l'administration.
- **PENDANT LA LECTURE de la capacité, la commande est désactivée SANS motif** : aucun texte de refus ne s'affiche avant
  d'être su — l'écart inverse ferait clignoter un reproche à chaque chargement.
- **SUR UN DÉFAUT DE LECTURE, la commande reste OFFERTE** : l'aide d'interface s'efface, la base refusera si besoin, et
  l'écran traduira son refus comme aujourd'hui. Un défaut de lecture ne prive jamais un administrateur de ses gestes.
- **UN LIEN QUI MÈNE À UN GESTE REFUSÉ** — « Nouveau channel » de la barre d'onglets (§5.55), les liens d'administration
  du guide (§5.17, §5.49) — **ne se désactive pas** : il est rendu comme **texte** à la même place, avec la même icône et
  le même libellé, en `--color-text-2`, et cite le même motif. Un `a` désactivé n'existe pas ; un lien qui mène à un écran
  refusé est la commande morte du §5.10.
  *Écart borné, la barre d'onglets* : « Nouveau channel » vit sur chaque page de track, et un bandeau de motif sur
  chacune serait du bruit. Son texte porte donc lui-même le motif — description accessible (`aria-describedby` vers un
  `sr-only` adjacent) et infobulle native (`title`). Le board, la liste et la fiche, eux, posent leur bandeau.
  *Un tableau qui mêle deux familles*, la corbeille : la structure se restaure sous l'administration, une affaire sous
  l'écriture de son channel. Un bandeau par famille refusée, deux au plus, en tête du tableau ; chaque « Restaurer »
  éteinte cite celui de sa ligne. Aucun bandeau quand aucune ligne de sa famille n'est refusée.
- **UN CHAMP qu'on ne peut pas enregistrer est rendu INACTIF, sa valeur restant lisible**, et il cite le motif à côté de
  ce qu'il citait déjà. *Révisé à l'écriture de la fiche d'affaire* : la première rédaction voulait `readOnly`, mais une
  liste et une case à cocher n'en admettent pas, et le formulaire d'une affaire désactive déjà ses contrôles par un
  seul interrupteur (`ecrituresPossibles`) ; le motif y est désormais branché. *Écart borné avec le §5.15* (« une valeur
  qui ne se modifie plus se rend en phrase ») : là, la valeur ne se modifie **jamais** ; ici, elle se modifie, mais pas
  par cette personne.
- **LES GESTES PERSONNELS NE S'ÉTEIGNENT JAMAIS** : son temps, ses préférences de notification, son profil. Ils ne
  dépendent d'aucune des trois capacités. *Corrigé à l'écriture de la fiche* : la correction ou le retrait de ses propres
  commentaires n'en est pas — la politique `card_comments` exige l'auteur **et** le droit d'écrire sur l'affaire —, ils
  suivent donc la capacité de l'affaire.
- **UN ÉCRAN D'ADMINISTRATION atteint par son adresse** garde son état « réservé aux administrateurs » (§5.8, absence de
  droit) ; le motif de bloc vaut pour les écrans qui se **consultent** sans s'administrer.
- **UN REFUS SERVEUR MALGRÉ UNE COMMANDE OFFERTE** — droit retiré entre l'affichage et le geste — reste traduit dans son
  bloc, comme partout (§5.13), et la capacité est relue.
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le motif emprunte au §5.29 ter sa forme entière et son icône
  `Eye`, les commandes au §5.5 leurs variantes, l'état désactivé au §8.

### 5.60 Recettes d'une affaire et rapport de rentabilité — `CRM-108`

*Écrit le 2026-10-23, avant le code (décision 632), après relecture intégrale de ce document.* Ce que les écrans lisent,
envoient et refusent est spécifié par `docs/SPEC-recettes.md` §4 à §6 ; ces règles ne disent que de quoi ils ont l'air.
**Tout ce que les §5.31 et §5.31 bis posent pour les coûts vaut pour les recettes sans être répété** : réels dépliés
sous la table, case « Soldé » qui bascule au clic, ligne soldée en pilule neutre avec gestes désactivés lisibles, saisie
en série où `Entrée` mène à la ligne suivante, ligne enregistrée qui reste en place, badge absent tant que le compte
n'est pas connu. Seuls les écarts et ce qui est propre au rapport sont écrits.

- **LE BLOC « Recettes » DE LA FICHE VIENT AVANT « Coûts »**, dans la colonne gauche (§5.3, §5.21) : on lit ce que
  l'affaire rapporte avant ce qu'elle coûte. Il est la table de `BlocCoutsCard` **moins deux colonnes** — budget et
  occurrence — : nature (`th scope="row"`), prévu, déjà saisi, état, actions. Les montants sont des données techniques
  alignées à droite (§2, §5.9) ; **la devise est nommée dans l'en-tête des colonnes de montant** — « Prévu (EUR) » —,
  la règle générale du §5.48 : aucun titre de devise n'existe dans la fiche, la devise doit donc être dite ailleurs, et
  sans condition.
- **LE BLOC « Rentabilité » DE LA FICHE VIENT APRÈS « Temps passé »**, en carte bordée comme lui (§5.54). Un petit
  tableau du §5.9 : quatre lignes — Recettes, Coûts, Personnel, Marge, en `th scope="row"` — et deux colonnes de valeurs,
  « Prévu » et « Réel », **chaque valeur suivie de son code devise** (*révisé par `CRM-126`* : la devise était dans
  l'en-tête, « Prévu (EUR) », et une affaire à plusieurs devises rendait un tableau par devise ; voir « UNE VALEUR PAR
  DEVISE » plus bas) ; le taux de marge réelle dessous, en 13 px
  `--color-text-2`, puis la phrase de la marge prévue. *Révisé à l'écriture du code (T3)* : la première rédaction
  voulait une `dl` ; mais prévu et réel se COMPARENT ligne à ligne, ce qui est le critère du tableau (§5.19), et une
  `dl` à deux valeurs par terme n'a pas de forme native. Les valeurs sont des données
  techniques. **Le bloc n'est pas rendu quand la base refuse la capacité d'administrer l'espace, ou en `42501`** — la capacité est lue AVANT l'appel, pour qu'aucune 403 n'atteigne la console (précision de T3) : c'est une capacité refusée par la base,
  jamais un rôle lu (§5.29 ter, §5.59), et un bandeau « réservé » posé sur chaque fiche de chaque membre serait du
  bruit sur un écran qui se consulte. Son lien « Ouvrir dans Rentabilité » suit la forme du lien « Ouvrir dans Temps »
  (§5.54 bis), icône `Scale` 16 px.
- **UNE MARGE NÉGATIVE PORTE SON SIGNE, ET LA TEINTE DE DANGER SUR LA VALEUR SEULE** — `--color-danger-on-soft` sur
  `--color-danger-soft`, en pastille moulée sur le nombre (`inline-flex`, `rounded-full`, `px-2`), jamais sur la cellule
  ni la ligne : la règle du §5.31, « la teinte est portée par la valeur, jamais par la cellule ». Le signe moins et le
  mot « Marge » de l'en-tête portent l'information (§1) ; la teinte l'accompagne. **Une marge positive ne porte aucune
  teinte** : `--color-success` y introduirait un jugement que la jauge d'un objectif s'interdit déjà (§5.29) — une marge
  est un fait, et la teinte de danger signale seulement qu'elle est négative.
- **« PARTIELLE » EST UNE PILULE NEUTRE APRÈS LA MARGE**, `--color-hover` / `--color-text-2`, `rounded-full`, `--text-xs`
  (§5.6), précédée du **point** neutre du §5.6 et d'aucune icône : `CircleDashed`, l'icône de l'attente, est réservée
  par le §5.12 à un seul objet (§9). Ce qui manque est une saisie à venir, pas une faute. Son **nom accessible dit pourquoi**, par clé et avec ses comptes : « Marge partielle :
  1 ligne de coût sans réel, 2 h non valorisées ». Elle n'est jamais une teinte seule.
- **UNE VALEUR PAR DEVISE, EMPILÉES DANS LA CELLULE** — *révisé par `CRM-126`* (décision 810,
  `docs/SPEC-recettes.md` §4.4) : « Non calculable — plusieurs devises », un texte qui remplaçait la marge, et le
  tableau par devise disparaissent. Le rapport et le bloc de la fiche sont **un seul tableau**. Chaque cellule de
  montant — montant de l'affaire, recettes, coûts, personnel, marge, et le taux — rend **une ligne par devise** où la
  grandeur est connue, dans l'ordre alphabétique des codes, alignées à droite (`flex flex-col items-end`) ; une cellule
  sans aucune valeur reste vide, comme avant. **Chaque valeur porte son code devise dans son propre élément** — la règle
  du §5.48, remède du défaut « Discussion1 » du §5.11 —, en 13 px `--color-text-2` après le nombre, la forme que
  l'onglet « À saisir » du même écran donne déjà au prévu, pour que l'œil lise d'abord le chiffre ; la cellule reste en `tabular-nums` et les codes, de trois lettres, alignent les
  nombres entre eux. Les **en-têtes de colonne ne nomment plus de devise** : la règle générale du §5.48 (« ce qu'un
  titre conditionnel qualifie doit être nommé ailleurs ») est tenue au plus près, à côté de chaque montant, sans
  condition. **Une marge négative porte sa pastille de danger valeur par valeur** — une balance CHF positive et une
  balance EUR négative se lisent l'une sans teinte, l'autre teintée. **La pilule « partielle » reste une par ligne**,
  après la dernière balance. **Le taux d'une ligne qui mêle plusieurs devises est une cellule vide**, sans mot : le
  tableau ne dit pas « non calculable », il dit des balances, et un taux n'en est pas une.
  **C'EST UN ÉCART AU §5.9** (« une seule ligne de texte par cellule »), voulu par le responsable sur maquette contre
  la forme « sur une ligne, séparées par · » : une affaire ou un regroupement à plusieurs devises occupe autant de
  lignes de texte que de devises, et la ligne du tableau grandit d'autant — une cellule de tableau prend la hauteur de
  son contenu, `--size-target` restant son minimum, avec 4 px de marge verticale pour que deux valeurs ne se touchent
  pas. Sur une seule devise, le cas attendu, la ligne garde sa hauteur de 40 px. Le taux ne porte son code que si la
  ligne a plusieurs devises : « 100,0 % EUR » seul dirait une précision qui n'en est pas une. Les
  balances juxtaposées élargiraient chaque colonne de montant et briseraient l'alignement des nombres, qui est la raison
  même de la colonne (§5.9).
- **L'ÉCRAN « Rentabilité » EST UNE ENTRÉE DE BARRE LATÉRALE, ICÔNE `Scale`, APRÈS « Pilotage » ET AVANT « Temps »**
  (`docs/SPEC-recettes.md` §6.0). `Scale` ne sert aucun autre objet (§9) : une balance dit ce qu'on met en regard —
  ce qui rentre et ce qui sort —, là où `ChartColumn` dit deux séries comparées (§5.33) et `Gauge` l'instrument qui mesure
  (§5.48). Route de premier niveau : un rapport n'administre rien, il porte le travail. Deux onglets-liens « Vue
  d'ensemble » et « À saisir », le patron des écrans de coûts (§5.31), `aria-current` posé à la main (même chemin, chaîne
  de requête différente).
- **LES FILTRES VIVENT EN TÊTE, SUR UNE LIGNE QUI SE REPLIE**, au-dessus des tableaux qu'ils qualifient (§5.48 bis) :
  deux champs `date` libellés « Du » et « Au » (§5.7, libellé visible), un `select` « État » sans option vide — « Toutes »
  en est la valeur par défaut —, et la paire de liens **« Réel » / « Prévu »**, deux vues nommées et non une option : le
  patron de la portée de « Ma journée » (§5.36), `aria-current="page"`, bordure basse de même épaisseur dans les deux
  états. Les filtres **restent rendus sur l'état vide** (§5.48 bis) ; chacun remplace l'entrée d'historique au lieu d'en
  empiler (§5.48 bis). Un changement de filtre relit — la période et l'état sont des paramètres de la fonction, pas un
  repli local — ; la liste précédente reste affichée sous `aria-busy` pendant la relecture, le squelette étant réservé au
  premier chargement (§5.29 tranche 2 c, §5.46).
- **LE TABLEAU EST CELUI DU §5.9, EN ARBORESCENCE COMME LE RAPPORT MENSUEL** (§5.54) : un track en 15 px `font-medium`, ses
  channels à 24 px, leurs affaires à 36 px (`pl-[36px]`, valeur arbitraire assumée). **Les lignes de track et de channel
  sont des sous-totaux** : leurs montants sont en `font-medium`, et leur en-tête de ligne le dit par un `sr-only`
  « Sous-total ». Le total du tableau ferme le `tfoot`, séparé d'un filet `--color-border`. Colonnes fixes
- **LES TABLEAUX DU RAPPORT ET DE « À saisir » REPOSENT SUR UNE SURFACE BORDÉE** — `--color-surface`, bordure
  `--color-border`, `--radius-lg`, comme les tableaux du pilotage (§5.48). *Ajouté en regardant la capture (T5)* : posés
  à même le fond, la première colonne collante portait seule le fond blanc, et chaque ligne se lisait en deux teintes.
  (`table-fixed`), qui alignaient les tableaux de plusieurs devises (§5.54) et tiennent depuis `CRM-126` les colonnes
  d'un tableau unique dont les cellules s'empilent. Aucune colonne n'est triable : l'ordre
  est celui de l'arborescence, track puis channel, comme partout ailleurs (§5.48 bis).
- **L'ÉTAT D'UNE AFFAIRE EST UN MOT** — « Gagnée », « En cours », « Perdue » — accordé à « affaire », et non les mots
  « Gagné » / « Ouvert » / « Perdu » des nœuds (§5.18, §5.48) : là le mot qualifie un **nœud**, ici une **affaire**. Une
  affaire archivée porte en plus la pilule « Archivée » du §5.24.
- **UN TITRE D'AFFAIRE EST UN LIEN VERS SA FICHE** quand elle est adressable, un texte sinon (§5.32).
- **LES MENTIONS SOUS LES TABLEAUX** suivent la graduation du §5.30 — 13 px `--color-text-2` — et ne sont rendues que pour un
  compte non nul (§5.48), accord par clé (§10). La phrase de la marge prévue est toujours rendue avec la vue « Prévu » ;
  « Les prévus portent sur toute l'affaire » l'est dès qu'une période est choisie ; la phrase de portée ferme le bloc
  (§5.33), jamais sur l'état vide.
- **POUR UN NON-ADMINISTRATEUR, L'ONGLET « Vue d'ensemble » REND L'ÉTAT « Réservé aux administrateurs » DU §5.8** —
  `EtatRefus`, avec sa phrase qui dit pourquoi — et un lien vers l'onglet « À saisir » (§5.51 : un état nomme l'écran
  qui le comble). Les filtres ne sont pas rendus : ils ne qualifient rien.
- **L'ONGLET « À saisir » EST LA TABLE DU §5.31 bis SANS COLONNE DE BUDGET NI D'OCCURRENCE**, avec une colonne « Affaire »
  — lien — après l'ancienneté. **L'ancienneté reste neutre, toujours** : aucun seuil n'existe pour une recette, et le
  §5.31 refuse d'en inventer un.
- **SOUS LES PALIERS ÉTROITS, LES TABLEAUX DÉFILENT DANS LEUR CONTENEUR** `.indique-debordement-x` (§12.6), première colonne
  collante (§5.54) ; la ligne des filtres se replie, chaque champ prenant la largeur sous `md`. `md` et jamais `sm`
  (§11). La page ne défile jamais horizontalement (§7).
- **LA MATRICE DU CONNECTEUR GAGNE UNE LIGNE, « Recettes », APRÈS « Budgets »** (§5.56), avec sa phrase de portée :
  « Lignes de recette d'une affaire et leurs réels ; rapport de rentabilité, réservé aux administrateurs ». Aucune autre
  forme ne change.
- **Aucune couleur, aucun jeton nouveau.** Une icône Lucide nouvelle, `Scale`, qui ne sert aucun autre objet (§9).
- **UNE AFFAIRE PARTAGÉE ENTRE PLUSIEURS CHANNELS** — *écrit le 2026-11-03, avant le code de `CRM-111` T5.2, sur la forme
  du §5.54 (« La saisie partagée »)*. Elle paraît sous chacun de ses channels, avec l'état et le montant de ce
  rattachement, ses recettes, coûts et personnel rappelés ; le sous-total d'un track qui la porte deux fois et le total
  ne la comptent qu'une fois (`docs/SPEC-recettes.md` §6.3).
  - **Sa ligne porte la pilule neutre « partagée » dans la cellule « État »**, après l'état et « Archivée » — la pilule du
    §5.54, réemployée sans copie (`PilulePartagee`). *Écrit d'abord « après le titre » ; défaut trouvé en regardant la
    capture de T5.2* (`docs/captures/CRM-111/rentabilite-partage-xl-1440.jpg`) : la première colonne, collante et
    étroite, tronquait le titre jusqu'à « Port… », et le lien ne nommait plus l'affaire (§5.46). La cellule « État »
    porte déjà la pilule « Archivée » : c'est la place d'un état de la ligne. Même forme : même point, aucune icône, nom accessible qui dit pourquoi, par clé : « Affaire partagée :
    elle est rattachée à plusieurs channels ; ses recettes, coûts et personnel paraissent sous chacun et ne comptent
    qu'une fois dans le total ». **Aucun chemin n'est ajouté** : ici la ligne d'affaire est toujours rendue sous la ligne
    de son channel, qui la situe — l'écart avec le §5.54, où le rapport n'a pas de ligne de channel sans temps direct.
  - **Une mention suit les autres sous le tableau**, dans leur graduation (13 px `--color-text-2`, §5.30), rendue
    seulement quand une ligne est partagée : « Une affaire rattachée à plusieurs channels paraît sous chacun ; le
    sous-total d'un track et le total ne comptent ses montants qu'une fois. »
  - **Le bloc « Rentabilité » de la fiche n'en porte aucune** : il rend une affaire, ses montants une fois.

### 5.61 Réglages ▸ Membres, et le tableau des membres partagé avec la plateforme — `CRM-070`

*Écrit le 2026-10-23 à l'écriture de la tranche T2, après relecture intégrale de ce document.* Ce que l'écran lit,
envoie et refuse est spécifié par `docs/SPEC-membres.md` §3 et §4 ; ces règles ne disent que de quoi il a l'air.

- **LE TABLEAU DES MEMBRES EST UN COMPOSANT PARTAGÉ**, `TableauMembres` (`webapp/src/app/TableauMembres.tsx`), extrait
  de la fiche d'un espace de la plateforme (§5.56) **sans changer son rendu** : tableau du §5.9, rôle écrit au choix
  (§5.7 ter), « Retirer » `UserMinus` montée et désactivée pendant sa confirmation (§5.40), confirmation sur une ligne
  à elle, collante à gauche (§5.27), message de bloc sous le tableau, `status` ou `alert` (§5.27). Le composant ne
  connaît aucune couche d'accès : l'écran lui passe ses deux gestes. **Ses libellés restent sous `platform.membres.*`**
  et sont réemployés tels quels hors de la plateforme — « Rôle de {nom} », « Retirer {nom} de l'espace » — plutôt que
  dupliqués ; seuls les textes propres à l'écran d'un administrateur d'espace sont sous `members.*`.
- **DEUX ÉCARTS PARAMÉTRÉS, ET DEUX SEULEMENT.** La colonne « Superadministrateur » n'est rendue que par la plateforme :
  l'administrateur d'un espace n'a pas à lire le drapeau. La phrase de conséquence de la confirmation est fournie par
  l'écran : sur sa propre ligne, elle dit en clair « C'est votre propre compte : vous ne serez plus membre de cet
  espace… » (`docs/SPEC-membres.md` §3.1).
- **L'ENTRÉE « Membres : personnes et rôles » VIENT APRÈS L'ARBORESCENCE** dans l'index des réglages : on organise
  l'espace, puis on y place les personnes. Elle reste un **lien pour tous** — l'écran se consulte (§5.59).
- **L'ÉCRAN SE CONSULTE, SES COMMANDES S'ÉTEIGNENT** : quand la base refuse l'administration de l'espace, le motif
  générique `rights.readonly.administration` est posé en tête (§5.59), et chaque sélecteur de rôle et chaque « Retirer »
  est rendu désactivé, **lisible** — valeur et libellé intacts, aucune opacité réduite —, citant le motif. Pendant la
  lecture de la capacité, désactivés sans motif ; sur un défaut de lecture, offerts.
- **Titre de page « Membres »** (`h2`, `--text-h3`), une phrase d'introduction en 13 px `--color-text-2`, `max-w-[72ch]`,
  puis le tableau. Largeur de l'écran `max-w-[960px]`, celle de « Coût du personnel ». Un nom de profil
  absent s'écrit **« Compte sans nom »** — un fait de la ligne, comme « Auteur inconnu » (§5.16), jamais une cellule
  vide.
- **États** (§5.8) : squelette au premier chargement seulement — la relecture après une écriture garde la liste à
  l'écran (§5.29 tranche 2 c) ; erreur avec « Réessayer » ; « Cet espace n'a encore aucun membre. » si la liste est vide.
- **Refus traduits par un dictionnaire fermé** (`docs/SPEC-membres.md` §3.4) : dernier administrateur, « rien n'a
  changé » (zéro ligne rendue), réservé aux administrateurs, réseau, inconnu. Le détail du serveur n'atteint jamais
  l'écran.
- **LE BLOC DES ATTENTES EST PARTAGÉ DE MÊME** (`CRM-070` T3), `BlocAttentes` (`webapp/src/app/BlocAttentes.tsx`), extrait
  de la fiche d'un espace (§5.56) sans changer son rendu : tableau du §5.9 — adresse en `code`, rôle et pastille « En
  suspens » (`Badge` accent), « Inscrite par », « Depuis », « Retirer » `MailMinus` **sans confirmation** (§5.41) —,
  message sous le tableau, commande « Inscrire une attente » `MailPlus` qui s'exclut du formulaire qu'elle ouvre
  (§5.23), formulaire dans le flux à deux champs, refus dit dans le formulaire (§5.13), Échap et « Annuler » rendant le
  focus à la commande (§5.25). Trois paramètres seulement : le niveau du titre — `h2` sur la fiche, `h3` sous le titre
  « Membres » des réglages —, le rôle proposé — administrateur pour un espace qui n'en a pas, lecteur sinon —, et les
  deux gestes. Libellés sous `platform.attentes.*` ; seul le message de remplacement est propre aux réglages
  (`members.attentes.remplacee`, « … remplacée : Lecteur devient Administrateur. »).
- **LA SECTION « Attentes » N'EST RENDUE QU'À QUI ADMINISTRE L'ESPACE**, selon la capacité que la base rend (§5.59) :
  pour un autre membre — et pendant la lecture de la capacité, ou sur son défaut —, elle est **absente**, sans titre ni
  phrase qui dirait qu'elle existe (`docs/SPEC-membres.md` §3.2). C'est l'exception à « commandes éteintes, jamais
  masquées » : ce n'est pas une commande qu'on masque, c'est une donnée que la base ne lui rend pas, et une liste vide
  y mentirait (« aucune attente »).
- **LA COLONNE « Dernière tentative »** (`CRM-109` T3, `docs/SPEC-refus-admission.md` §5) vient dans le bloc des
  attentes après « Inscrite par », sur les deux écrans. Le dernier refus d'admission s'y dit **en mots**, jamais par un
  code : « Refusée le 21/10 : compte LeLabs pas encore vérifié », suivi de « (3 fois depuis le 18/10) » au-delà d'un
  refus — la date en jour et mois, le motif en minuscules après les deux-points. Sans trace : « Aucune tentative
  refusée », en `--color-text-2` : une absence se dit, elle ne s'efface pas (§5.9). La cellule passe à la ligne
  (`whitespace-normal`, `max-w-[40ch]`) : un motif tronqué perdrait ce qu'il faut faire. **Aucune teinte** : un refus
  d'admission n'est pas une erreur de l'écran, c'est un fait de la personne attendue.
- **UN SEUL BLOC OUVERT SUR L'ÉCRAN** (§5.28) : ouvrir le formulaire d'une attente referme la confirmation de retrait
  d'un membre, et inversement ; ouvrir un bloc efface les messages des deux sections.
- **LA MATRICE DES DROITS FINS** (`CRM-070` T4, `webapp/src/app/DroitsFins.tsx`) vient en dernière section, **rendue au
  seul administrateur** pour la même raison que les attentes : la lecture de l'accès effectif lui est réservée par la
  base. Titre `h3` « Droits fins », phrase d'introduction qui dit la règle (« le droit le plus précis l'emporte »), puis
  un sélecteur **« Membre »** à libellé visible (§5.7), `max-w-[40ch]`, qui choisit d'abord le premier membre **qui
  n'administre pas** — le seul dont la matrice restreint quelque chose.
- **UN TABLEAU DU §5.9 À TROIS COLONNES** : « Track ou channel » en `th scope="row"` — un track en `font-medium`, ses
  channels à 32 px (`pl-8`), la mention « archivé » en 14 px `--color-text-3` après le nom —, « Droit posé » — un
  sélecteur écrit au choix (§5.7 ter), « Hérité », « Membre », « Lecture », « Aucun accès », nommé « Droit posé sur
  {objet} » —, « Accès effectif » — un **mot**, « Écriture », « Lecture » ou « Aucun accès », jamais une couleur seule.
  Un track fermé qu'un de ses channels rend lisible porte dessous, en 14 px `--color-text-2`, « Lisible par l'un de ses
  channels ». **L'ordre est alphabétique** — chaque track par nom, suivi de ses channels par nom — : la fonction de
  lecture ne rend pas la position de l'arborescence, et un ordre stable qui se dit vaut mieux qu'un ordre deviné.
- **L'ACCÈS EFFECTIF N'EST JAMAIS RECALCULÉ À L'ÉCRAN** : chaque écriture est suivie d'une relecture de la matrice, qui
  reste affichée sous `aria-busy` pendant ce temps (§5.29 tranche 2 c) ; tous les sélecteurs sont désactivés tant
  qu'une écriture est en vol. Le message sous le tableau dit « Droit de {nom} sur « {objet} » : {droit}. » (§5.27).
- **UN ADMINISTRATEUR N'EST JAMAIS RESTREINT** : sa matrice s'affiche, une phrase en 14 px `--color-text-2` le dit au-dessus
  du tableau, et chaque sélecteur est désactivé, sa valeur lisible.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.62 Fil d'Ariane de l'en-tête : du workspace à l'objet ouvert — `CRM-110`

*Écrit le 2026-10-23, avant le code, sur les arbitrages du responsable (`docs/JOURNAL.md` décision 636), après
relecture des §4, §5.43, §5.46, §7, §8 et §12.2.* Ce que chaque route place dans le fil est spécifié par
`docs/SPEC-webapp.md` §5.1 bis ; ces règles disent de quoi il a l'air.

- **LE FIL NOMME OÙ L'ON EST, DU WORKSPACE À L'OBJET OUVERT** : `Workspace / Track / Channel / Affaire` sur une affaire.
  Le **workspace est le premier niveau sur toutes les routes** ; il remplace « P2Enjoy CRM », que la barre latérale et
  l'onglet du navigateur portent déjà. Défaut d'origine, relevé par le responsable sur une affaire en production :
  l'en-tête disait « P2Enjoy CRM / VideoCoding », sans le track ni le channel.
- **LE CONTEXTE D'ESPACE ISOLÉ EN FIN DE LIGNE EST RETIRÉ** : le fil l'absorbe, et le même nom deux fois sur une ligne
  qui manque de place serait payé par le titre (§12.2). L'ordre de la ligne devient : fil, recherche, cloche, identité
  (§5.43, §5.46).
- **LES ANCÊTRES SONT DES LIENS, LE DERNIER NIVEAU EST LE TITRE.** Workspace → `/` ; track → `/tracks/:slugTrack`, la
  cible de sa pilule ; channel → son board ; « Coûts » → les coûts du track. Ancêtres en 13 px `--color-text-2`,
  soulignés au survol, focus visible, cible ≥ 40 px de haut (§8) ; séparateur `/` en `--color-text-3`, `aria-hidden`.
  Le dernier niveau reste le `h1` en `--text-h2`, seul titre de la page, et porte `aria-current="page"`. Le `nav`
  « Fil d'Ariane » contient une `ol` : la structure est annoncée comme une liste ordonnée de niveaux.
- **UN NOM EST UNE DONNÉE : TRONQUÉ, JAMAIS PERDU.** Chaque ancêtre est borné à `24ch` et tronqué par `…`, son nom
  complet en `title` ; le titre prend le reste de la ligne et se tronque en dernier. **Un ancêtre ne descend jamais sous
  `10ch`** : il cède avant le titre, mais à 1152 px, sur le titre le plus long du seed, « P2E… / Stu… / Mai… » ne
  nommait plus rien (capture de la tranche T2). **Un nom plus court que ce plancher garde sa largeur propre et ne cède
  pas** (`CRM-117`, 2026-10-27) : le plancher appliqué à « Aide » l'écartait du titre de 50 px, mesurés sur capture.
- **SOUS 1024 px, LE FIL A SA PROPRE LIGNE** (décision 641) : l'en-tête passe sur deux lignes — le tiroir, la
  recherche, la cloche et l'identité en haut, le fil sur toute la largeur en dessous. ≥ 1024 px, une seule ligne.
  Mesuré avant cette règle : à 390 px, la ligne unique ne laissait au titre qu'une vingtaine de pixels — « B. » pour
  « Board » sur la capture `docs/captures/CRM-007/palier-sm-390.jpg`, antérieure au fil — et le fil l'effaçait tout à
  fait ; à 900 px, les ancêtres tombaient à « Con… / Grands… ».
- **ORDRE DE SACRIFICE** (révise §12.2) : ≥ 768 px, tout le fil ; < 768 px, seuls le **parent immédiat** et le titre
  restent visibles, les autres niveaux passent dans le repli. **Le titre ne cède jamais.**
- **LE REPLI « … »** n'est rendu que s'il cache au moins un niveau. `button` de 40 px, icône Lucide `Ellipsis`, nom
  accessible « Afficher le chemin complet », `aria-expanded`, `aria-controls`. Il ouvre sous lui un panneau — surface
  `--color-surface`, bordure `--color-border`, `--radius-lg`, `--shadow-card-hover` — qui liste les niveaux masqués
  comme liens, dans l'ordre du chemin. Échap le referme et rend le focus au bouton ; un clic extérieur le referme
  sans déplacer le focus, que le pointeur a déjà porté ailleurs ; suivre un lien le referme. Le panneau s'ancre à l'en-tête et non au bouton, patron du panneau de notifications
  (§5.43) : ancré au bouton, il sortirait de l'écran à 390 px.
- **ÉTATS** (§5.8) : pendant la lecture du workspace, un squelette d'une ligne à sa place ; sur un échec ou sans
  workspace, « Aucun workspace accessible » en texte, sans lien — le message que portait le contexte d'espace. Un
  ancêtre dont la donnée n'est pas lue **n'est pas rendu** : ni libellé inventé, ni slug à la place d'un nom.
- **PENDANT LA RECHERCHE OUVERTE SOUS `lg`, LE FIL ENTIER CÈDE**, comme avant (§5.46) : inchangé.
- **Aucune couleur ni aucun jeton nouveaux** ; une icône Lucide de plus, `Ellipsis`.

### 5.63 Les activités d'une affaire : appels, réunions, visios — `CRM-067`

*Écrit le 2026-10-23, avant le code de la tranche T2, après relecture intégrale de ce document.* Ce que le bloc lit,
envoie et refuse est spécifié par `docs/SPEC-activites.md` §2 à §5. Ces règles ne disent que de quoi il a l'air. Tout
ce que les §5.13 et §5.21 posent vaut ici sans être répété :
- formulaire et confirmation **dans le flux**, aucune modale ;
- focus entrant dans le premier champ, puis rendu à la commande qui a ouvert (différé d'un rendu, §5.25) ;
- refus dit dans le formulaire, la saisie conservée (§5.7 ter) ;
- liste relue après chaque écriture, jamais complétée localement.

- **LE BLOC « Activités » VIENT JUSTE APRÈS « Contacts de l'affaire »**, dans la colonne gauche (§5.3, §5.21), et
  avant « Recettes ». Les contacts disent avec qui l'affaire se traite, les activités ce qu'on a fait avec eux, et
  l'argent vient ensuite. Le bloc a la forme des blocs voisins : `section`, filet haut `--color-border`, titre `h2`.

- **« Consigner une activité » EST EN TÊTE DU BLOC, sous le titre** : bouton secondaire, icône `Plus`. C'est l'écart
  assumé avec les contacts, dont la commande suit la liste. Ici la liste croît sans borne, la plus récente en tête, et
  une commande placée sous trente activités serait hors de vue à chaque visite (§5.50 : créer précède ce qu'on lit). La
  commande et le formulaire **s'excluent** (§5.23).

- **LA LISTE EST LA LISTE PLATE DU §5.18, LA PLUS RÉCENTE EN TÊTE.** C'est l'inverse du fil (§5.10), et c'est
  délibéré : le bloc répond à « qu'a-t-on fait dernièrement ? », alors que le fil raconte une histoire dans l'ordre où
  elle s'est tenue. Une ligne porte, dans cet ordre :
  - **la pastille du type** — 28 px, `--radius-md`, `--color-brand-soft` et icône `--color-brand` 16 px, la forme
    d'une ligne d'événement du §5.11 —, puis **le sujet**, en `font-medium`, qui se replie et n'est jamais en ellipse
    (§5.46 : il nomme l'objet) ;
  - **une ligne de métadonnées** en 13 px `--color-text-2` : le **type en mot** — « Appel », « Réunion », « Visio » —,
    la date et l'heure de l'activité, la durée — « 45 min », dans son propre élément (§5.11) — et « par {auteur} ». La
    mention « modifiée » suit si l'activité a été corrigée (§5.10). L'icône ne porte jamais seule le type (§1, §9) ;
  - **les participants**, en 13 px : « Avec Léo Marchand, Camille Aubert ». Une activité sans participant ne rend
    **rien** à cette place, ni tiret ni « personne » (§5.9). Un participant dont le nom n'est plus lisible n'est pas
    nommé : on ne fait jamais un nom avec un identifiant (§5.11) ;
  - **le compte rendu replié**, dans un `details` dont le `summary` « Compte rendu » a la hauteur de cible (§8). Le
    texte se lit déplié en texte brut, `white-space: pre-wrap`, jamais en markdown (§5.10). Sans compte rendu, il n'y
    a pas de `details` ;
  - **les commandes**, sur leur propre ligne et alignées à droite. C'est la leçon du §5.10 : partager la ligne des
    métadonnées les coupait. Ce sont des boutons discrets compacts **toujours visibles**, et non au survol comme ceux
    d'un commentaire : une liste de colonne gauche porte ses gestes à découvert, comme « Détacher » (§5.21).

- **« Corriger » N'EST OFFERT QU'À L'AUTEUR, « Retirer » À L'AUTEUR ET, SUR L'ACTIVITÉ D'UN TIERS, À L'ADMINISTRATEUR.**
  La forme porte la règle de la base (`docs/SPEC-activites.md` §3), exactement comme pour un commentaire (§5.10) :
  - comparer l'auteur à la session et lire le rôle ne sert qu'à **ne pas offrir une commande morte** ;
  - un refus qui arrive malgré tout — droit retombé entre-temps, `200` et zéro ligne — se dit sous la liste, dans le
    bloc, avec le texte « sans effet », et la liste est relue ;
  - quand la base refuse l'écriture sur l'affaire, les deux commandes et « Consigner une activité » sont **montées,
    désactivées, lisibles**, et citent le motif de la fiche (§5.59).

- **LE FORMULAIRE EST LE MÊME POUR CONSIGNER ET POUR CORRIGER.** Pour consigner, il s'ouvre sous la commande d'en-tête.
  Pour corriger, il remplace la ligne, prérempli, comme la correction d'un commentaire remplace son corps (§5.10). Une
  carte `--color-surface`, bordure `--color-border`, `--radius-lg`, 16 px de marge intérieure, et ces champs, dans cet
  ordre :
  - **le type est un groupe de trois boutons radio** dans un `fieldset` à `legend` visible, chacun portant son icône et
    son mot. Il y a un seul choix possible, et le contrôle natif le dit (§5.52). « Appel » est coché par défaut, et
    l'œil le voit ;
  - **« Date et heure »** est un `input type="datetime-local"`, maintenant par défaut, avec `max` à maintenant. Le
    `max` n'est qu'une aide : la base reste seule juge, avec sa tolérance de cinq minutes ;
  - **« Durée (minutes) »** est un `input type="number"`, facultatif, de 1 à 1440. Dessous, en 13 px `--color-text-2`
    et relié par `aria-describedby`, la phrase que la spécification impose : « Facultative. Elle ne compte pas dans le
    temps passé : votre temps se saisit dans « Temps ». » ;
  - **« Sujet »** est requis, 200 caractères au plus ;
  - **« Compte rendu »** est un `textarea` de quatre lignes, facultatif ;
  - **« Participants »** est un `fieldset` à `legend` visible, fait de deux groupes de cases à cocher natives de 24 px
    (§5.7 bis) : « Contacts de l'affaire » et « Membres de l'espace ». Les cases passent sur deux colonnes à partir de
    `md`. Un groupe vide le dit en une phrase — « Aucun contact lié à cette affaire. » —, jamais un groupe sans case.
    Un groupe dont la lecture a échoué le dit aussi, et le reste du formulaire reste utilisable : un participant est
    facultatif.

- **« Consigner » OU « Enregistrer » (primaire), PUIS « Annuler » (secondaire).** Le bouton primaire est désactivé tant
  que le sujet est blanc. C'est un champ requis, et non un droit (§5.50). Pendant l'envoi, il dit « Enregistrement… ».
  `Échap` referme depuis n'importe quel champ, comme « Annuler ».

- **LE FORMULAIRE PORTE `noValidate`** — *écrit à l'écriture du code*. Un refus se dit dans le formulaire, par le
  dictionnaire (§5.7 ter), et jamais par la bulle du navigateur, qui parle une autre langue que l'écran et disparaît
  d'elle-même. La preuve unitaire l'a montré : sans `noValidate`, une durée « 1.5 » bloquait l'envoi en silence, sans
  aucun motif à l'écran. `required`, `min` et `max` restent sur les champs. Ils disent au lecteur d'écran ce qui est
  attendu, et la base reste seule juge.
- **APRÈS UN REFUS, LE FOCUS REVIENT AU BOUTON D'ENVOI**, une fois réactivé — *trouvé par la preuve de bout en bout de
  T3*. Désactivé pendant l'envoi, le bouton perdait le focus au profit du `body`. `Échap` ne refermait alors plus rien,
  et le clavier repartait du haut de la page. jsdom ne retire pas le focus d'un bouton désactivé : seule la preuve dans
  un navigateur voit ce défaut.
- **UNE CORRECTION QUI NE TOUCHE PAS LA DATE RENVOIE L'INSTANT EXACT QUE LA BASE PORTE** — *écrit à l'écriture du
  code*. Le champ arrondit à la minute. Réécrire l'instant arrondi ferait marquer « modifiée » une activité dont on
  n'a corrigé que les participants.

- **LES PARTICIPANTS S'ÉCRIVENT APRÈS L'ACTIVITÉ, ET UN ÉCHEC PARTIEL EST UNE TROISIÈME ISSUE** : le patron des
  mentions (§5.44).
  - **L'activité est consignée et n'est jamais retirée par l'écran.** Le formulaire se referme, la liste est relue
    et montre les participants réellement posés.
  - **Une alerte sous la liste dit combien n'ont pas pu être ajoutés et pourquoi**, par clé (§10).

- **RETIRER DEMANDE UNE CONFIRMATION SUR LA LIGNE**, qui remplace les commandes : sa question, sa conséquence, un bouton
  destructif « Retirer l'activité » et « Annuler ».
  - **La conséquence dit ce qui part** — sujet, compte rendu, participants — **et ce qui reste** : la ligne, marquée
    « Activité retirée ».
  - **Sur l'activité d'un tiers, le texte est distinct** (§5.10). Il dit que l'activité appartient à quelqu'un
    d'autre et que le retrait sera enregistré sous votre nom.
  - **Le focus entre sur le bouton destructif** et revient à la commande à l'annulation.

- **UNE ACTIVITÉ RETIRÉE TIENT SA PLACE** (§5.10) : pastille `--color-hover` / `--color-text-3`, « Activité retirée » en
  italique `--color-text-2`, la date de l'activité conservée, et aucune commande. Retirée par un tiers, elle se lit
  « Activité retirée par la modération ». Le nom du modérateur n'est pas affiché.

- **LES QUATRE ÉTATS DU §5.8** :
  - **chargement** : le squelette de deux lignes ;
  - **erreur** : la mention `role="alert"` et « Réessayer », dans le bloc ;
  - **vide** : « Aucune activité consignée sur cette affaire. », la commande restant offerte en tête ;
  - **succès** : annoncé dans une région vivante polie — « Activité consignée », « Activité corrigée », « Activité
    retirée ».

- **LE FIL UNIFIÉ GAGNE UNE TROISIÈME SOURCE ET UNE SIXIÈME FAMILLE, « Activités »** (`docs/SPEC-activites.md` §4).
  Elle vient après « Discussion » : une activité est un échange.
  - **C'est un écart au §5.11, qui a refusé une sixième bascule pour le sommeil, puis pour la relance.** Ces deux-là
    répondaient à une question déjà posée, « qu'est devenue cette affaire ? ». Une activité répond à une autre : que
    s'est-il passé avec le client hors du CRM ? Le responsable l'a arbitré (décision 648). La barre se replie toujours
    (§5.11) : six bascules tiennent dans la colonne de droite sans rien cacher.
  - **Une activité est une LIGNE du fil, pas une carte** : c'est un fait consigné, pas un tour de parole (§5.11). Sa
    pastille et son icône sont celles du bloc, puis viennent le type en mot et le sujet après le séparateur `·`. La
    seconde ligne porte la date de l'activité, la durée et « par {auteur} ».
  - **Elle se range à la date où elle A EU LIEU, `occurred_at`, et non à celle de sa saisie.** Un appel consigné le
    lendemain s'insère à sa place dans l'histoire, ce qui est la raison d'être d'une date propre (§2 de la
    spécification).
  - **Le compte rendu et les participants ne sont pas repris dans le fil**, qui reste une suite de lignes courtes ; le
    bloc les porte.
  - **Une activité retirée s'y lit « Activité retirée »**, pastille neutre, sans sujet.
  - **Le fil relit sa troisième source après chaque geste du bloc**, sans être remonté.

- **SOUS `md`, LES CHAMPS DU FORMULAIRE PRENNENT TOUTE LA LARGEUR**, les cases des participants passent sur une colonne
  et les commandes d'une ligne se replient, cibles conservées. `md` et jamais `sm` (§11). La page ne défile jamais
  horizontalement (§7).

- **Aucune couleur, aucun jeton nouveau.** Trois icônes Lucide nouvelles, une par type, et aucune ne sert déjà un autre
  objet (§9) : `Phone` (appel), `Users` (réunion), `Video` (visio). `Plus` est reprise, pour le même geste d'ajout.

### 5.64 Les organisations : l'onglet du carnet, la création, la modification — `CRM-114`

*Écrit le 2026-10-24, avant le code de la tranche T2.* Ce que les écrans lisent, envoient et refusent est spécifié par
`docs/SPEC-organisations.md` §2 à §4. Ces règles ne disent que de quoi ils ont l'air. Ce que les §5.19, §5.20 et §5.23
posent vaut ici sans être répété :
- formulaires **dans le flux**, aucune modale ;
- la commande et le formulaire qu'elle ouvre **s'excluent** ;
- le focus entre dans le premier champ, puis revient à la commande (différé d'un rendu, §5.25) ;
- un refus s'écrit dans le formulaire, la saisie conservée.

- **LE CARNET PASSE À DEUX ONGLETS-LIENS, « Contacts » et « Organisations »**, sur le patron du §12.1 et de la
  plateforme (§5.56) : une `nav` étiquetée « Sections du carnet », des liens, `aria-current="page"` sur l'onglet
  courant, une bordure basse de même épaisseur dans les deux états. Ils viennent sous le titre de la route, au-dessus de
  la commande et du tableau. **Chaque onglet change l'adresse** — `/contacts` et `/contacts/organisations` —, et le
  titre de la route suit l'onglet. *Révise le §5.20* : la fiche d'organisation se disait atteinte « jamais depuis la
  barre latérale, il n'existe aucune liste d'organisations ». La liste existe désormais, et la fiche s'atteint aussi
  depuis elle. Elle reste hors de la barre latérale.

- **LA LISTE EST UN TABLEAU DU §5.9, À QUATRE COLONNES** : nom, domaine, site web, contacts.
  - **Le nom est le lien vers la fiche**, et le seul lien de la ligne — le §5.19 l'a posé pour le carnet.
  - **Le domaine et le site web sont des données techniques** (`code`, §2), alignés à droite. Une valeur absente laisse
    la cellule **vide** (§5.9). Le site web n'est **pas** un lien ici : la fiche le porte, avec l'annonce de sa sortie
    du produit (§5.20). Deux liens par ligne obligeraient à dire lequel ouvre quoi.
  - **Le nombre de contacts** est aligné à droite, en chiffres tabulaires. Zéro s'écrit « 0 » : une organisation sans
    contact est précisément celle que seul cet onglet rend atteignable.
  - Le conteneur porte `.indique-debordement-x` (§12.6) ; la page ne défile jamais horizontalement (§7).

- **« NOUVELLE ORGANISATION » EST LA COMMANDE PRIMAIRE DE L'ONGLET**, à la place exacte et dans la forme de « Nouveau
  contact » (§5.23) : rendue aussi sur l'état vide, qu'elle comble. Le formulaire porte trois champs à libellé visible :
  - **« Nom »**, requis ;
  - **« Domaine »**, facultatif, avec son aide : « Minuscules, chiffres, tirets et points, par exemple sogexia.fr ».
    **L'écran le met en minuscules avant l'envoi** : la base refuse une majuscule par la forme, et la casse d'un
    domaine ne porte aucune information ;
  - **« Site web »**, facultatif, avec son aide : « Une adresse commençant par http:// ou https:// ».

  « Créer » est désactivé tant que le nom est blanc (§5.50) et dit « Création… » pendant l'envoi. **Après la
  création, la fiche de l'organisation s'ouvre** : elle porte la suite, ses contacts à rattacher.

- **« MODIFIER » SUR LA FICHE EST UN BOUTON SECONDAIRE COMPACT, ICÔNE `PencilLine`**, à droite de la liste de
  définitions, comme sur la fiche d'un espace (§5.56). Le formulaire **remplace la liste de définitions**, prérempli,
  avec les mêmes trois champs que la création, puis « Enregistrer » et « Annuler ». Un champ facultatif vidé est effacé.
  Après l'enregistrement, la fiche est relue et l'issue s'annonce dans une région vivante polie : « Organisation
  enregistrée ». Le nom, titre de la route, suit la relecture.

- **LES COMMANDES SUIVENT LA CAPACITÉ D'ÉDITER L'ESPACE** (§5.59). Refusée par la base, « Nouvelle organisation » et
  « Modifier » sont montées, désactivées, lisibles, et citent le motif générique `rights.readonly.edition`, posé en tête
  de l'onglet et de la fiche. Pendant la lecture de la capacité, elles sont désactivées sans motif ; sur un défaut de
  lecture, offertes.

- **LES REFUS SONT TRADUITS PAR UN DICTIONNAIRE FERMÉ** (`docs/SPEC-organisations.md` §3) : nom vide, domaine de forme
  invalide, site web invalide, domaine déjà pris dans l'espace, droit refusé, réseau, inconnu. Le message du serveur
  n'atteint jamais l'écran.

- **LES ÉTATS DU §5.8** : squelette au premier chargement seulement ; erreur avec « Réessayer » ; vide — « Aucune
  organisation dans cet espace. » —, la commande restant offerte.

- **SOUS `md`**, les champs du formulaire prennent toute la largeur, et les onglets restent sur une ligne. `md` et
  jamais `sm` (§11).

- **Aucune couleur, aucun jeton, aucune icône nouvelle** : `PencilLine` sert déjà la modification d'un espace (§5.56),
  pour le même geste.

- **LA MATRICE DU CONNECTEUR GAGNE UNE LIGNE, « Organisations », APRÈS « Contacts »** (§5.56, tranche T4), avec sa phrase
  de portée : « Organisations du carnet, et leurs contacts en lecture ». Celle de « Contacts » devient « Contacts du
  carnet ». Aucune autre forme ne change (`docs/SPEC-mcp.md` §9.2 *sexies*).

### 5.65 Les deux scores de santé d'une affaire — `CRM-066` tranche 4

*Proposé le 2026-10-26 avec `docs/SPEC-analytique.md` §13, validé le même jour (décision 724). Aucun jeton n'est ajouté :
les trois teintes de signification de la charte (§1) et leurs versions douces existent.*

- **UNE PASTILLE PAR SCORE, COMPACTE** : `rounded-full`, `--text-xs` `tabular-nums`, le libellé court suivi du nombre —
  « Dynamique 55 », « Santé 62 ». Fond doux et texte sombre de la teinte du palier : sain `--color-success-soft` /
  `--color-success-on-soft`, à surveiller `--color-accent-soft` / `--color-accent-on-soft`, en danger
  `--color-danger-soft` / `--color-danger-on-soft` — le couple « doux / sur-doux » déjà employé, dont le contraste est
  tenu.
- **LE PALIER EST UN MOT, PAS SEULEMENT UNE COULEUR** (§1, `CLAUDE.md` §22) : il est dans le nom accessible et
  l'infobulle de la pastille — « Dynamique 55 sur 100, à surveiller » — et écrit en toutes lettres sur la fiche.
- **SUR LA CARTE DU BOARD**, les deux pastilles se posent sur une ligne sous le montant, avant les échéances ; elles se
  replient sous 1024 px sans déborder de la carte. Une affaire décidée n'en porte aucune — l'absence n'est pas « 0 ».
- **SUR LA FICHE**, un bloc « Santé de l'affaire » sous l'en-tête : chaque score avec son palier écrit, puis son détail en
  liste — pour la dynamique, chaque pénalité avec ses points (« Aucune prochaine action — −15 ») ; pour la santé, chaque
  signal avec sa note et son poids (« Fraîcheur du dernier contact — 40/100, poids 25 % »), « inconnu » écrit pour un
  signal manquant. Aucune pénalité : la phrase « Aucune pénalité » plutôt qu'une liste vide. **La note et les points ne se coupent
  pas** (`whitespace-nowrap`) : à 390 px, « poids 20 % » laissait le « % » seul à la ligne — défaut vu en capture ; le
  libellé du signal, lui, se replie.
- **Aucune icône d'alerte** : une pastille rouge n'est pas une erreur du produit, c'est un état de l'affaire.

### 5.66 Le journal d'audit de l'espace — `CRM-072` T2

*Écrit le 2026-10-26, avant le code de la tranche T2, après relecture intégrale de ce document.* Ce que l'écran lit est
spécifié par `docs/SPEC-audit.md` §3, §4 et §8. Ces règles ne disent que de quoi il a l'air. **Il reprend la forme du
journal de la plateforme (§5.56)** : deux journaux du même produit se lisent de la même façon.

- **UNE SECTION DE RÉGLAGES, `/reglages/journal`, « Journal d'audit »**, dont l'entrée vient **après « Membres »** dans
  l'index : on place les personnes, puis on lit ce qui s'est fait. L'écran est réservé aux administrateurs. Son entrée
  suit donc la règle du §5.59 pour « Coût du personnel » : c'est un lien quand la base consent l'administration, et
  sinon un texte au même endroit, qui cite le motif de l'index. Elle n'est jamais masquée. *Précision de la
  spécification* : le §8 de `docs/SPEC-audit.md` écrivait « affichée aux seuls administrateurs ». La règle du produit,
  plus récente que cette phrase, ne masque jamais une entrée.
  - **L'adresse ouverte sans la capacité** rend l'état « Réservé aux administrateurs » du §5.8 (`EtatRefus`). Aucune
    lecture du journal ne part. La base ne rendrait de toute façon aucune ligne.

- **LES FILTRES VIVENT EN TÊTE, SUR UNE LIGNE QUI SE REPLIE**, au-dessus du tableau qu'ils qualifient (§5.48 bis, §5.60).
  - **« Famille »** est un `select` du §5.7, avec une option vide en tête qui le lève (§5.22). Ses six options
    s'écrivent en toutes lettres : « Droits et appartenances », « Configuration », « Connexions », « Exports »,
    « Effacements et corbeille », « Rétention ». *Une septième, « Imports », après « Exports », depuis INC-323 (2026-10-31) :
    la base écrit la famille `import` depuis `CRM-071` T5, et le filtre l'ignorait.*
  - **« Acteur »** est un `select` des membres de l'espace, avec une option vide en tête, puis « Système ou compte
    supprimé » (les entrées sans acteur, voir la colonne « Acteur »).
  - **« Du » et « Au »** sont deux champs `date` libellés (§5.60). « Au » inclut le jour qu'il nomme.
  - Les filtres sont **dans l'adresse** (`famille`, `acteur`, `du`, `au`), et chacun **remplace l'entrée d'historique**
    au lieu d'en empiler (§5.48 bis). Ils **restent rendus sur l'état vide**, dont ils sont la cause possible
    (§5.3 quinquies).
  - Un changement de filtre relit la première page. La liste précédente reste affichée sous `aria-busy` pendant la
    relecture : le squelette est réservé au premier chargement (§5.29 tranche 2 c, §5.46).

- **LE JOURNAL EST UN TABLEAU DU §5.9 À QUATRE COLONNES** : date, acteur, geste, détail. Une ligne par entrée, la plus
  récente en haut (§5.43).
  - **La date** est une donnée technique alignée à droite, à la minute (§2).
  - **L'acteur** est le nom de la personne. Un acteur nul vient soit d'un geste du système (seed, tâche planifiée, clé
    de service), soit d'un profil supprimé depuis (`ON DELETE SET NULL`). La donnée ne distingue pas ces deux cas.
    L'écran écrit donc **une seule mention, « Système ou compte supprimé »**, plutôt qu'une affirmation fausse sur
    l'un des deux (§5.10, « le fil n'invente jamais la cause »).
  - **Le geste est une phrase traduite par une clé par paire objet / action** — « Membre ajouté : Jeanne Martin »,
    « Workflow publié : Cycle commercial » —, l'objet nommé par une interpolation, jamais par concaténation (§10). Une
    paire inconnue laisse la cellule **vide** et n'affiche jamais le code brut (§5.56).
  - **Un contact est nommé à l'affichage**, lu dans le carnet sur la page en cours. Il devient « Contact anonymisé »
    une fois anonymisé, et « contact supprimé » s'il n'existe plus. Le journal ne garde jamais ce nom
    (`docs/SPEC-audit.md` §7.3).
  - **Le détail se compose par clé** : « Rôle : Lecteur → Business developer », « Accès : Membre → Lecture »,
    « Modifié : nom, identifiant court », « Réglages modifiés : … », « Version 4 », « 12 entrées de plus d'un an
    effacées ». Les noms de colonne passent par un dictionnaire fermé ; une colonne inconnue y paraît sous sa clé,
    en `code`. La cellule tient **une ligne**, en ellipse, sa valeur entière dans `title` (§5.9). *Précision de la
    spécification* : le §8 promettait « un détail repliable ». Un `details` dans une cellule casserait la ligne unique
    du §5.9. Le journal de la plateforme a déjà tranché pour une cellule en ellipse.

- **LA PAGINATION EST LA COMMANDE « Entrées plus anciennes »**, secondaire, sous le tableau, rendue tant que la page lue
  est pleine (50 entrées). Le tableau relu **garde les lignes déjà lues** (§5.56). Son échec se dit sous elle, en
  `role="alert"`.

- **LES ÉTATS DU §5.8** : un squelette au premier chargement ; une erreur avec « Réessayer » ; un vide, « Aucun geste
  sur cette période. », **sans action**. C'est l'écart que prennent déjà la corbeille (§5.16) et le panneau de
  notifications (§5.43) : il n'y a rien à faire d'un journal vide. Les filtres restent au-dessus.

- **AUCUNE COMMANDE D'ÉCRITURE, ET L'ABSENCE EST ASSUMÉE** : le journal ne se modifie pas, ne se supprime pas et ne
  s'exporte pas (`docs/SPEC-audit.md` §13). Une commande grisée enseignerait un geste qui n'existe pas (§5.15,
  versions).

- **LE JOURNAL DE LA PLATEFORME (§5.56) APPREND UN GESTE**, `logs_purged` : « Journaux purgés », et son détail par clé,
  « 3 entrées de la plateforme et 12 du connecteur, de plus d'un an ».

- **SOUS LES PALIERS ÉTROITS, LE TABLEAU DÉFILE DANS SON CONTENEUR** `.indique-debordement-x` (§12.6), et les filtres
  passent à la ligne, chaque champ prenant toute la largeur sous `md`. `md` et jamais `sm` (§11). La page ne défile
  jamais horizontalement (§7).

- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.67 Les données personnelles d'un contact : exporter, anonymiser — `CRM-072` T3

*Écrit le 2026-10-26, avant le code de la tranche T3, après relecture intégrale de ce document.* Ce que les deux gestes
envoient et refusent est spécifié par `docs/SPEC-audit.md` §7 et §9. Ces règles ne disent que de quoi ils ont l'air. Tout
ce que les §5.13 et §5.40 posent vaut ici sans être répété : confirmation **dans le flux, jamais en modale**, commande
qui reste montée et devient désactivée pendant sa confirmation, refus dit dans le bloc, focus rendu à la commande.

- **UNE ZONE « Données personnelles (RGPD) » EN BAS DE LA FICHE DU CONTACT**, après la zone des affaires, séparée par une
  bordure haute `--color-border` : c'est la place que le §5.3 donne à un retrait et le §5.56 à la zone de danger d'un
  espace. On ne vient pas sur une fiche pour exporter ou effacer une personne. Titre `h2`, puis une phrase en 13 px
  `--color-text-2` qui dit les deux gestes et qu'ils sont journalisés.

- **« Exporter les données » EST UN BOUTON SECONDAIRE, ICÔNE `FileDown`.** Il télécharge un fichier JSON nommé
  `contact-<8 premiers caractères de l'identifiant>-<AAAA-MM-JJ>.json`, construit dans le navigateur à partir de la réponse :
  rien n'est stocké. Pendant la lecture, il dit « Préparation… » et il est désactivé. L'issue s'annonce dans la zone :
  « Fichier téléchargé : … » en `role="status"`, ou le refus traduit en `role="alert"`. `FileDown` ne sert aucun autre
  objet (§9) : `Download`, dans l'inbox, télécharge une pièce jointe, un autre objet.

- **« Anonymiser ce contact » EST UN BOUTON SECONDAIRE, ICÔNE `UserRoundX`**, qui ouvre une confirmation sous la zone.
  C'est le **bouton de la confirmation** qui est destructif (§5.3, §5.40). *Précision de la spécification* : le §9 de
  `docs/SPEC-audit.md` écrivait « une modale de confirmation ». Le produit n'en déclare aucune (§5.13), et la confirmation
  la plus proche, la suppression d'un espace (§5.56), vit dans le flux.
  - **La confirmation nomme le contact et dit l'effet** : le nom, l'email, le téléphone et la fonction sont effacés ;
    les affaires gardent ce contact, anonyme ; les messages ne sont pas modifiés ; le geste est définitif.
  - **Elle exige de RETAPER le nom du contact**, comme la suppression d'un espace exige son identifiant (§5.56). Le
    bouton destructif reste désactivé tant que la saisie diffère : c'est l'état de la confirmation, pas un droit (§5.50).
    Le texte d'aide cite le nom à saisir, entouré d'espaces insécables (§5.51).
  - **Le succès relit la fiche**, et la zone dit « Contact anonymisé » en `role="status"`.

- **UN CONTACT ANONYMISÉ PORTE LA PILULE NEUTRE « Anonymisé le {date} »** (`Badge` du §5.6, son point neutre) : c'est un
  état, pas une faute. *Précisé à l'écriture du code* : elle ouvre la fiche, en tête de la zone de commandes, et non à
  côté du titre de la route — le titre est porté par la coquille, qui ne connaît pas l'état du contact, et l'y loger
  aurait fait de l'en-tête un lecteur de données. Sur sa fiche :
  - **« Modifier » est désactivé, lisible**, et cite une phrase propre posée en tête de la zone de commandes : « Un contact
    anonymisé ne se modifie plus. » Ce n'est pas un droit, c'est une règle de la base (`contact_anonymized`), rendue avec
    la forme du §5.59 ;
  - **« Supprimer » reste offert** : la base l'accepte ;
  - **dans la zone RGPD, « Anonymiser ce contact » est absent**, remplacé par la phrase « Ce contact a été anonymisé le
    {date}. » Un geste qui ne peut plus avoir d'objet ne se rend pas grisé (§5.15). « Exporter les données » reste.

- **LES COMMANDES SUIVENT LA CAPACITÉ D'ADMINISTRER L'ESPACE** (§5.59). Refusée par la base, les deux sont montées,
  désactivées, lisibles, et citent le motif générique `rights.readonly.administration`, posé en tête de la zone. Pendant la
  lecture de la capacité, elles sont désactivées sans motif ; sur un défaut de lecture, offertes. *Précision de la
  spécification* : le §9 écrivait « visibles aux seuls administrateurs ». La règle du produit ne masque jamais une
  commande refusée.

- **LES REFUS SONT TRADUITS PAR UN DICTIONNAIRE FERMÉ** : réservé aux administrateurs, contact introuvable, nom retapé
  différent, déjà anonymisé, réseau, inconnu. Le message du serveur n'atteint jamais l'écran.

- **SOUS `md`**, les deux commandes passent l'une sous l'autre, cibles conservées, et le champ de confirmation prend toute
  la largeur. `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).

- **Aucune couleur, aucun jeton nouveau.** Deux icônes Lucide nouvelles, `FileDown` et `UserRoundX`, qui ne servent aucun
  autre objet (§9).

### 5.68 Sélecteur de couleur, et pastille de channel — `CRM-116`

*Écrit le 2026-10-26, avant le code, sur les arbitrages du responsable (`docs/JOURNAL.md` décision 729).* Ce que la
base porte et ce que chaque formulaire envoie : `docs/SPEC-administration-arborescence.md` §14 ; ces règles disent de
quoi ils ont l'air.

- **LE SÉLECTEUR DE COULEUR REMPLACE LA LISTE DE NOMS TECHNIQUES.** Le formulaire de track proposait `brand`, `success`,
  `accent`, `danger`, `neutral` dans une liste déroulante : des noms de jetons, sans couleur ni traduction. Un même
  composant, `SelecteurCouleur`, sert désormais le formulaire de track et celui de channel.
- **LE PATRON EST CELUI DU CHOIX DE COULEUR DU CANEVAS D'OBJECTIFS (§5.29), RÉEMPLOYÉ.** *Révisé le 2026-10-26 à
  l'écriture du code, après relecture intégrale de ce document* : la première rédaction de ce paragraphe dessinait des
  étiquettes `rounded-full` à radio masqué et coche, sans savoir que le §5.29 choisit déjà une couleur ainsi — « un
  groupe de boutons radio, jamais une liste déroulante, et chaque option porte son nom en clair à côté de sa
  pastille ». Deux écrans qui choisissent la même chose le font de la même façon (§5.29 bis).
- **CINQ OPTIONS NOMMÉES, DANS L'ORDRE DE LA PALETTE** (§1) : **Bleu** (`brand`), **Vert** (`success`), **Jaune**
  (`accent`), **Rouge** (`danger`), **Gris** (`neutral`). Chacune est une étiquette `--radius-sm` bordée, de 40 px de
  haut (§8), qui porte le **bouton radio natif visible** (16 px, accent `--color-brand`), un disque de 12 px à la couleur
  **pleine** du jeton, puis le nom en 13 px. Les noms sont les clés du §5.29, `goals.edit.color.*`, **réemployées et non
  dupliquées** (§5.61) : la même couleur porte le même nom partout où on la choisit.
- **LE DISQUE « Gris » EST `--color-text-3`**, le neutre discret mais lisible que le §5.2 bis a mesuré : `--color-border`
  y est invisible sur une surface blanche. Le canevas d'objectifs employait `--color-border` pour ce même
  disque (INC-313) ; **corrigé le 2026-11-25** : le disque du choix de couleur d'un bloc d'objectif est `--color-text-3` comme ici, et seul le **liseré** du bloc neutre
  garde `--color-border` — le modifier changerait le rendu des blocs neutres du canevas, que la correction du disque ne tranche pas.
- **LE CHOIX NE REPOSE PAS SUR LA COULEUR SEULE** (§1) : le radio coché le dit, et l'option choisie porte en plus la
  bordure `--color-brand` sur fond `--color-brand-soft` du §5.29 ; les autres, la bordure `--color-border`, au survol
  `--color-hover`.
- **UN GROUPE DE BOUTONS RADIO, SÉMANTIQUE NATIVE** : un `fieldset` dont la `legend` est le libellé du champ
  (« Couleur », 13 px `--color-text-2`, §5.7). `Tab` entre dans le groupe sur l'option choisie et en sort ; les flèches
  changent l'option — le comportement du navigateur, sans code clavier propre. Le focus visible (§8) est celui du radio
  lui-même, par la règle `:focus-visible` du produit.
- **VALEUR INITIALE** : `neutral` — Gris — à la création, la valeur lue en modification. Une valeur venue du réseau
  hors des cinq jetons s'affiche comme Gris, par le repli déjà employé pour les pilules de track.
- **RESPONSIVE** : les cinq étiquettes passent à la ligne (`flex-wrap`, écart 8 px) ; aucune ne se réduit sous sa cible
  de 40 px, et le groupe ne fait jamais défiler la page (§7). **La rangée est bornée à la fenêtre**,
  `max-w-[calc(100vw-6rem)]` — *précisé à l'observation de la capture à 390 px* : dans l'arborescence, le formulaire
  vit dans une liste `min-w-max` qui défile (§12.6) et prend la largeur du contenu ; « Rouge » et « Gris » sortaient du
  champ sans passer à la ligne, alors que la page, elle, ne défilait pas. La borne est celle du §5.27 pour un bloc posé
  dans un conteneur qui défile ; là où le formulaire est plus étroit, elle ne joue pas. La preuve E2E mesure le bord droit
  de **chaque option**, pas seulement le défilement de la page.
- **LA PASTILLE DE CHANNEL.** Sur l'onglet du channel (§4), un disque de 8 px à la couleur pleine du jeton précède le
  nom, à 6 px de lui ; l'état actif de l'onglet (bordure basse, texte `--color-brand`) est inchangé, et la pastille
  garde sa couleur dans les deux états. Elle est `aria-hidden` : le nom porte l'information, la couleur l'accompagne
  (§1). C'est pourquoi le jaune, à 1,6:1 sur la surface, n'enfreint pas le contraste des objets graphiques : il ne porte
  aucune information que le nom ne porte pas.
- **DANS L'ARBORESCENCE**, le nom d'un channel est rendu en pilule de donnée (§5.6, §12.5) — fond doux, texte
  `*-on-soft` — précédée de la même pastille, comme le track l'est avec son icône. Un channel `neutral` est rendu en
  pilule neutre (`--color-hover`, `--color-text-2`), comme un track neutre.
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : le sélecteur emprunte au §5.29 sa forme et ses noms, la
  pastille au §1 ses couleurs pleines, la pilule au §5.6 et au §12.5.

### 5.69 L'aide : l'icône de l'en-tête, son panneau, et les pages du manuel — `CRM-117`

*Écrit le 2026-10-26, avant le code, sur les arbitrages du responsable (`docs/JOURNAL.md` décisions 736 et 740), après
relecture intégrale de ce document.* Ce que le manuel contient, d'où il vient et qui le lit : `docs/SPEC-manual.md`
partie II ; ces règles disent de quoi l'aide a l'air.

**L'icône et son panneau.**

- **UNE COMMANDE À ICÔNE DANS LA FIN DE L'EN-TÊTE, AVANT LA CLOCHE** : l'ordre de la ligne devient fil, recherche,
  **aide**, cloche, identité. L'aide porte sur le produit, comme la recherche, et non sur l'utilisateur ; elle vient donc
  avant ce que le produit a à me dire (§5.43). Icône Lucide **`BookOpen`**, qui ne sert aucun autre objet (§9) —
  `CircleHelp` désigne déjà une étape non vérifiable du guide (§5.17). Cible `--size-target`, nom accessible « Aide »,
  `aria-expanded`, `aria-controls` vers le panneau.
- **LE PANNEAU EST CELUI DES NOTIFICATIONS (§5.43), RÉEMPLOYÉ** : ancré à l'en-tête et non à l'icône, dans le flux —
  aucune modale —, `--color-surface`, bordure `--color-border`, `--radius-lg`, `--shadow-card-hover`, colonne de `40ch`
  alignée à droite à partir de `md`, la largeur de la fenêtre moins 16 px de chaque côté en dessous. Une barre de titre
  « Aide » (`h2`) avec la commande textuelle « Fermer », pour la raison que le §5.46 écrit : une commande à icône ne dit
  pas comment refermer ce qu'elle ouvre.
- **DEUX LIENS, DANS CET ORDRE.** D'abord, sous un intitulé « Aide sur cet écran » en 13 px `--color-text-2`, le lien
  vers le chapitre de l'écran courant, **nommé par le titre du chapitre** (ou de sa section) — jamais « cliquez ici ».
  Puis, sous un filet `--color-border`, « Sommaire du manuel ». Chaque lien a la hauteur `--size-target`, le texte
  `--color-brand`, le survol `--color-hover`. **Un écran sans chapitre ne rend pas la première ligne** : le panneau
  n'offre que le sommaire, sans phrase pour dire qu'il manque quelque chose.
- **COMPORTEMENT DU §5.43** : l'ouverture place le focus sur le premier lien ; `Échap` referme et rend le focus à
  l'icône ; un clic hors du panneau le referme sans déplacer le focus ; suivre un lien le referme. Ouvrir l'aide referme
  le panneau des notifications, et inversement : un seul panneau de l'en-tête ouvert à la fois.
- **LE TITRE DE ROUTE NE CÈDE TOUJOURS PAS** (§12.2). L'icône ajoute 40 px à la ligne : entre `lg` et `xl`, la preuve
  du §12.2 — le titre le plus long garde au moins 120 px — est rejouée avec elle. Si elle échoue, l'écart est consigné
  et soumis au responsable avant toute autre correction ; aucun occupant n'est retiré de la ligne en silence.

**Les pages du manuel.**

- **LE SOMMAIRE, `/aide`** : la liste ordonnée des chapitres (`ol`), chaque titre en lien `font-medium`, et dessous la
  liste de ses sections en liens 13 px `--color-text-2`. Deux colonnes à partir de `xl`, une en dessous. *Choix de
  l'agent* : les sections sont visibles d'emblée, sans dépli, parce que c'est par elles qu'on cherche un geste.
- **UN CHAPITRE, `/aide/:chapitre`** : le titre du chapitre est le `h1` du fil d'Ariane (§5.62) — jamais « Aide », qui
  est déjà l'ancêtre : « Chapitre » pendant la lecture ou après un échec, « Chapitre introuvable » pour un chapitre que
  le manuel ne porte pas ; le contenu, une colonne de prose bornée à `72ch`. En tête, une `nav` « Dans ce chapitre »
  liste ses sections en liens. **Un lien de section, ici comme au sommaire, garde la cible de 40 px et un rembourrage
  vertical de 8 px** : un titre qui passe sur deux lignes, à 390 px, reste séparé de son voisin comme un titre d'une
  ligne (constaté sur capture, 2026-10-27). En pied, deux liens « Chapitre précédent » et « Chapitre suivant », chacun
  suivi du titre visé, absents aux extrémités.
- **LES BLOCS SUIVENT LE DESIGN SYSTEM, PAS LE NAVIGATEUR** : sections en `h2` (`--text-h2`), sous-sections en `h3` ;
  corps en 15 px à l'interligne de 1,55 (§2) ; listes à puces et numérotées avec leur retrait natif ; code en ligne en
  `code` sur `--color-hover` (§5.15) ; un tableau du manuel est un tableau du §5.9, dans un conteneur
  `.indique-debordement-x` (§12.6) ; une citation est une **note** — fond `--color-hover`, `--radius-sm`, rembourrage
  12 px, liseré gauche de 3 px `--color-border`, sans icône ; un lien est souligné en `--color-brand`, un lien externe
  annonce sa sortie du produit (§5.20).
- **LES CELLULES D'UN TABLEAU DU MANUEL SE REPLIENT** — *précisé à l'écriture du code, écart borné au §5.9* : un tableau
  du manuel porte de la prose, qu'une ligne unique en ellipse amputerait ; le reste du §5.9 vaut (en-têtes `th scope="col"`,
  séparateurs, conteneur qui défile).
- **UNE IMAGE** est un bloc pleine largeur de la colonne, au plus sa taille naturelle, bordure `--color-border`,
  `--radius-sm`, sur `--color-surface`, son texte alternatif obligatoire. Pendant son chargement, un squelette à sa
  taille (le manifeste la connaît) ; indisponible, son texte alternatif dans le même cadre — jamais l'icône d'image
  cassée du navigateur. Une image de page entière se réduit à la colonne ; un lien « Voir en taille réelle », annoncé
  comme ouvrant un nouvel onglet, l'y ouvre depuis l'adresse locale déjà chargée — jamais par une seconde lecture.
- **ÉTATS (§5.8)** : squelette du chapitre au premier chargement ; erreur avec « Réessayer » ; chapitre inconnu, l'état
  « introuvable » avec le lien « Sommaire du manuel ».
- **SOUS `md`**, la colonne prend toute la largeur moins la marge, les tableaux défilent dans leur conteneur, les liens
  de pied passent l'un sous l'autre ; `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7), et la
  preuve mesure le cadre du panneau et des images, pas seulement la page (§5.43, §5.47).
- **Aucune couleur, aucun jeton nouveau.** Une icône Lucide nouvelle, `BookOpen`, qui ne sert aucun autre objet (§9).

### 5.70 La checklist d'une affaire, et son compte sur le board — `CRM-068` T3a

*Écrit le 2026-10-26, avant le code, après relecture intégrale de ce document.* Ce que le bloc lit, écrit et refuse est
spécifié par `docs/SPEC-checklists.md` §2 à §4 ; ces règles ne disent que de quoi il a l'air.

- **LE BLOC « Checklist » VIENT JUSTE APRÈS LE FORMULAIRE**, dans la colonne gauche (§5.3) : les points disent ce qu'il
  reste à faire dans l'étape, à côté des questions qui disent ce qu'on en sait. Forme des blocs voisins : `section`, filet
  haut `--color-border`, titre `h2`. Le titre porte le compte « 3 sur 5 » **dans son propre élément** (§5.11), en 13 px
  `--color-text-2`, et n'est pas rendu quand l'affaire n'a aucun point.
- **DEUX GROUPES, TITRÉS `h3`** : « Étape {étape} » pour les points du rattachement — ceux de l'étape courante d'abord,
  puis, sous leur propre titre, ceux des étapes déjà traversées —, puis « Points libres ». Un groupe vide n'est pas rendu
  (§5.36), sauf « Points libres », qui porte le geste d'ajout.
- **UN POINT EST UNE LIGNE DE `--size-target`** avec sa case native de 24 px, accent `--color-brand` (§5.7 bis), son
  libellé en cible étendue. Coché, une ligne de 13 px `--color-text-2` dit « Coché par {nom}, le {date} » ; l'auteur
  inconnu s'écrit « Coché le {date} ». **Un point exigé** par une transition sortante de l'étape porte « Exigé pour passer
  à {étape} » en 13 px `--color-text-3`, la forme de la mention d'un champ exigé (§5.7).
- **LA CASE BASCULE AU CLIC ET REVIENT SI LA BASE REFUSE** — la règle de la case « Soldé » (§5.31 bis) : une case qui ne
  bouge pas sous le doigt se lit comme cassée. Le refus s'écrit sous la ligne, `role="alert"`, et la ligne relue montre ce
  que la base porte.
- **UN POINT LIBRE PORTE « Retirer »**, bouton discret compact, icône `X`, nom accessible « Retirer le point {libellé} »,
  **sans confirmation** : il se repose en un champ (§5.41). Un point d'étape n'en porte aucun — sa forme appartient à
  l'étape, et une commande grisée enseignerait un geste qui n'existe pas (§5.15).
- **« Ajouter un point » est un champ et son bouton**, sous les points libres, dans le flux : libellé visible « Nouveau
  point », bouton secondaire « Ajouter », désactivé tant que le champ est blanc (§5.50). `Entrée` ajoute ; le champ se
  vide et garde le focus.
- **LES COMMANDES SUIVENT LA CAPACITÉ D'ÉCRIRE L'AFFAIRE** (§5.59) : refusée par la base, les cases, « Retirer » et
  « Ajouter » sont désactivés, lisibles, et citent le motif de la fiche.
- **SUR LA CARTE DU BOARD**, l'affaire dont l'étape porte des points montre « 3/5 », précédé de l'icône Lucide
  **`SquareCheck`** — qui ne sert aucun autre objet (§9) — en 13 px `--color-text-2`, à côté de la pastille d'ancienneté ;
  son nom accessible est la phrase « 3 points cochés sur 5 dans cette étape ». Tous cochés, le texte passe en
  `--color-success-on-soft` sur `--color-success-soft`, pastille moulée sur la valeur (§5.31). Aucun point : rien.
- **ÉTATS** (§5.8) : squelette de deux lignes, erreur avec « Réessayer », et le vide — « Aucun point pour cette affaire. »
  —, le champ d'ajout restant offert.
- **DANS LE FIL**, famille « Champs » : « Point de checklist coché » porte `SquareCheck` sur `--color-success-soft` — le
  même objet que le compte de la carte —, « Point de checklist décoché » porte `SquareDashed` en teinte neutre, rien n'étant
  perdu ; le détail est le libellé du point. *Précisé à l'écriture du code, le 2026-10-26.*
- **Aucune couleur, aucun jeton nouveau ; deux icônes Lucide nouvelles, `SquareCheck` et `SquareDashed`.**

### 5.70 bis Les checklists dans l'éditeur de workflows — `CRM-068` T3b

*Écrit le 2026-10-27, avant le code, après relecture intégrale de ce document (décision 759).* Ce que l'éditeur lit,
écrit et refuse est spécifié par `docs/SPEC-checklists.md` §3.1, §3.4 et §4 ; ces règles ne disent que de quoi il a
l'air. Tout ce que le §5.15 pose pour l'éditeur vaut sans être répété : listes et non diagramme, barre de boutons discrets
compacts toujours visibles, commandes d'ordre désactivées aux extrémités et jamais masquées, formulaires dans le flux —
aucune modale —, focus entrant dans le premier champ et rendu à la commande, alerte de refus dans le bloc concerné, un
seul élément ouvert à la fois (§5.28).

- **UN BLOC « Checklists des étapes », JUSTE AVANT LE BLOC DES EXIGENCES**, dans la même colonne et par la même règle
  d'ordre (§5.15) : on n'exige pas un point qu'on n'a pas posé. Titre `h3` et une phrase en 13 px `--color-text-2` qui
  dit la règle — les points d'une étape sont ajoutés aux affaires qui y entrent.
- **UNE SECTION PAR ÉTAPE, DANS L'ORDRE DU GRAPHE**, titrée par le nom de l'étape en `font-medium` (§5.15 : le libellé
  d'une étape se répète d'un bloc à l'autre, et c'est voulu). Ses points sont la liste plate du §5.18 — `--size-target`,
  bordure basse `--color-border` —, chacun portant son libellé puis la barre « Monter » (`ArrowUp`), « Descendre »
  (`ArrowDown`), « Renommer » (`Pencil`), « Archiver » (`Archive`) ou « Désarchiver » (`ArchiveRestore`), noms accessibles
  nommant le point (§5.29). Une étape sans point écrit « Aucun point pour cette étape. » (§5.15 : jamais un vide).
- **UN POINT ARCHIVÉ PORTE LA PILULE « Archivé »** et reste à sa place (§5.15, §5.18) ; « Monter », « Descendre » et
  « Renommer » disparaissent de sa ligne (§5.18).
- **« Ajouter un point » SOUS CHAQUE ÉTAPE**, bouton discret compact `Plus`, qui ouvre à sa place un champ « Libellé du
  point » et « Ajouter » (primaire, désactivé tant que le champ est blanc, §5.50) / « Annuler ». Le renommage s'ouvre à la
  place de la ligne, prérempli. Ni l'un ni l'autre ne demande confirmation ; l'archivage non plus : il se défait d'un
  geste (§5.41).
- **DANS LE BLOC DES EXIGENCES, SOUS CHAQUE TRANSITION, APRÈS LES CHAMPS EXIGÉS** : un sous-titre en 13 px
  `--color-text-2`, « Points de checklist exigés », puis la liste des points exigés, chacun avec « Ne plus exiger »
  (discret compact, `X`, nom accessible nommant le point et la transition). **Un point archivé encore exigé porte la
  pilule « Archivé » et la phrase « Toujours exigé : retirez l'exigence pour ne plus bloquer cette transition. »** (§5.15,
  liaison sans effet nommée). Aucun point exigé : « Aucun point exigé. »
- **« Exiger un point »**, discret compact `Plus`, ouvre un `select` « Point » (option vide en tête, §5.22) qui ne propose
  que les points **non archivés de l'étape de départ** pas encore exigés — le refus d'une commande vouée au refus, non un
  droit (§5.21) ; sans point disponible, la phrase « Tous les points de l'étape de départ sont déjà exigés. » ou « L'étape
  de départ n'a aucun point. » remplace la commande. « Exiger » (primaire) / « Annuler ».
- **LES COMMANDES SUIVENT LA CAPACITÉ D'ADMINISTRER L'ESPACE** (§5.59), comme le reste de l'éditeur.
- **ÉTATS** (§5.8) : squelette au premier chargement, erreur avec « Réessayer » ; après une écriture, les listes sont
  relues sans squelette (§5.29 tranche 2 c) ; l'issue s'annonce dans la région vivante de l'éditeur.
- **SOUS `md`**, le libellé d'un point prend sa propre ligne et sa barre passe dessous, cibles conservées — *précisé en
  regardant la capture à 390 px* : resserré à côté des commandes, le libellé se coupait lettre à lettre ; `md` et jamais
  `sm` (§11).
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : `ArrowUp`, `ArrowDown`, `Pencil`, `Archive`, `ArchiveRestore`,
  `Plus` et `X` servent déjà ces gestes.

### 5.71 Les modèles d'affaires — `CRM-068` T4b1

*Écrit le 2026-10-27, avant le code, après relecture intégrale de ce document le même jour.* Ce que les écrans lisent,
écrivent et refusent est spécifié par `docs/SPEC-checklists.md` §3.5, §3.6 et §4 ; ces règles ne disent que de quoi ils
ont l'air. Tout ce que le §5.39 pose pour les modèles d'emails vaut pour l'écran des réglages sans être répété : liste
plate et non tableau, fiche repliée **dans le flux — aucune modale** —, focus entrant dans le premier champ et rendu à la
commande, commande d'enregistrement unique, refus `role="alert"` sous les champs qui n'efface pas la saisie, état vide
porteur du geste, borne de liste à `104ch`.

- **RÉGLAGES ▸ « Modèles d'affaires », APRÈS « Workflows » DANS L'INDEX** : un modèle sert les affaires d'un workflow, et
  se lit après lui. L'entrée suit la capacité d'administrer l'espace (§5.59) : un lien pour qui administre, un texte au
  même endroit sinon, jamais masquée.
- **UNE SECTION PAR WORKFLOW**, titrée par son nom (`h2`), dans l'ordre de la liste des workflows ; chaque modèle est une
  ligne : son **nom** en tête (c'est la clé, §5.39), puis en second ton le titre proposé et, s'il y en a, le montant en
  donnée technique avec sa devise dans son propre élément (§5.11) et le nombre de points « 3 points » (accord par clé,
  §10). Un modèle archivé porte la pilule « Archivé » et ne s'affiche que sous la case « Afficher les archivés »
  (§5.29 bis).
- **« Nouveau modèle »**, primaire, ouvre la fiche : « Workflow » (`select`, sans option vide — un modèle sert toujours un
  workflow), « Nom », « Titre proposé », « Description », « Montant » et « Devise » (§5.3 ter : deux contrôles), puis
  « Points de checklist » — une liste de lignes, chacune un champ et « Retirer » (`X`), « Ajouter un point » dessous (§5.15,
  choix d'un champ à choix). « Enregistrer » (primaire), « Annuler » (secondaire). **« Modifier » et « Archiver » /
  « Désarchiver »** sur chaque ligne, discrets compacts ; l'archivage sans confirmation — il se défait d'un clic (§5.41).
  Le workflow d'un modèle existant se lit en **phrase**, jamais en champ désactivé (§5.15) : ses réponses répondent aux
  questions de ce workflow.
- **LES RÉPONSES AUX QUESTIONS DU WORKFLOW NE SE SAISISSENT PAS ENCORE ICI** (T4b2) : la fiche le dit en une phrase en 13 px
  `--color-text-2` — « Les réponses aux questions de ce workflow se reprennent d'une affaire, par « Enregistrer comme
  modèle ». » — et, quand le modèle en porte, leur nombre : « 2 réponses reprises ».
- **« NOUVELLE AFFAIRE » GAGNE UN `select` « Modèle »**, sous le titre, option vide en tête « Aucun modèle » (§5.22) ; il
  n'est **rendu que si le workflow du channel a au moins un modèle** (§5.36 : un contrôle sans objet ne se rend pas).
  Choisir un modèle remplit le titre **s'il est encore blanc**, jamais par-dessus une saisie. Le refus « modèle d'un autre
  workflow » ou « modèle introuvable » s'écrit sous le formulaire, comme les autres (§5.50).
- **« ENREGISTRER COMME MODÈLE » SUR LA FICHE**, dans la rangée de commandes de l'en-tête, après « Mettre en sommeil »,
  secondaire compacte, icône Lucide **`CopyPlus`** — qui ne sert aucun autre objet (§9). Elle suit la capacité
  d'administrer l'espace (§5.59). Elle ouvre sous l'en-tête un panneau dans le flux (§5.3 quater) : « Nom du modèle »,
  prérempli du titre de l'affaire, une phrase qui dit ce qui est repris — titre, description, montant, réponses,
  libellés des points, sans les cochages —, « Enregistrer » (primaire) et « Annuler ». Le succès s'annonce en
  `role="status"` et nomme le modèle ; `Échap` referme.
- **ÉTATS** (§5.8) : squelette au premier chargement, erreur avec « Réessayer », vide « Aucun modèle d'affaire. » avec
  « Nouveau modèle ».
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `CopyPlus`.**

*Précisé à l'écriture du code, le 2026-10-27 (décision 765), après observation des captures :*

- **Seuls les workflows qui ont un modèle visible ont leur section** : une section sans ligne serait un titre vide. L'ordre
  est celui de la liste de l'éditeur (le défaut en tête, puis par nom).
- **« Enregistrer comme modèle » refusée porte elle-même son motif** — écart borné de « Nouveau channel » (§5.59) : un
  bandeau en tête de chaque fiche, pour une seule commande d'administration, serait du bruit ; la commande éteinte cite
  un `sr-only` adjacent par `aria-describedby` et l'infobulle native `title`. Elle suit la capacité d'**administrer
  l'espace**, non celle d'écrire sur l'affaire : le bandeau de la fiche ne l'éteint pas.
- **Le motif de l'index des réglages nomme les trois entrées réservées** — « Journal d'audit », « Modèles d'affaires »,
  « Coût du personnel » — au lieu de la seule dernière.
- **Un refus rend le focus au champ à corriger** : le nom pour un nom pris, le montant pour un montant illisible — refusé
  avant envoi, la base ne jugeant que le nombre. « Enregistrer », éteint pendant l'envoi, avait perdu le focus, et
  `Échap` tombé sur le document ne refermait plus la fiche (trouvé par la preuve E2E).
- **La légende « Points de checklist » prend `mb-1`** : sans elle, l'anneau de focus du premier point la touchait.
- **Le panneau de la fiche reste ouvert après le succès**, pour l'annonce ; « Annuler » y devient « Fermer ».

### 5.71 bis Les réponses d'un modèle d'affaire — `CRM-068` T4b2

*Écrit le 2026-10-27, avant le code (décision 766).* `docs/SPEC-checklists.md` §4 : « le formulaire montre les questions
du workflow choisi ». Ces règles disent de quoi la fiche d'un modèle a l'air quand elle les montre.

- **UN `fieldset` « Réponses aux questions », après « Points de checklist »**, légende comme celle des points — toutes deux
  en `font-medium` et `--color-ink` (*précisé sur capture* : en 13 px `--color-text-2`, comme un libellé, la légende se
  confondait avec celui de la première question ; la graisse seule ne suffisait pas). Les
  questions **non archivées** du workflow, dans l'ordre du formulaire (`position`), chacune avec le **contrôle de son
  type** (§5.7 : libellé au-dessus, texte d'aide dessous, mêmes formes que la fiche d'affaire), **sans astérisque ni
  mention d'étape** : aucune réponse n'est exigée d'un modèle.
- **LES CONTRÔLES S'ÉCRIVENT AVEC LE MODÈLE, À « ENREGISTRER »** — et non champ par champ comme sur la fiche d'affaire
  (§5.7 ter) : un modèle est un document qu'on prépare, dont aucune affaire ne dépend avant son enregistrement. Un champ
  vide est **sans réponse** : sa clé est retirée du modèle. Une **case à cocher** cochée répond « oui » ; décochée, elle
  est sans réponse — un modèle qui imposerait « non » à chaque affaire ne servirait personne.
- **LES QUESTIONS QUI DÉSIGNENT UNE PERSONNE OU UN FICHIER** (`contact`, `user`, `file`) ne se répondent pas dans un
  modèle : elles nomment ce qui appartient à **une** affaire. Elles sont rendues en **phrase**, 13 px `--color-text-2`
  (§5.15) — « Se renseigne sur l'affaire. » — ou, quand le modèle en porte une réponse reprise d'une affaire,
  « Réponse reprise d'une affaire, conservée. ». Une réponse à une **question archivée** est conservée de même, et une
  phrase en dit le nombre sous la liste.
- **À LA CRÉATION, changer de workflow vide les réponses** : les questions sont celles d'un autre workflow. Une phrase
  sous le `select` le dit tant qu'une réponse est saisie : « Changer de workflow efface les réponses saisies. »
- **ÉTATS** (§5.8) : pendant la lecture des questions, « Chargement des questions… » en 13 px `--color-text-3` ; en
  échec, la phrase d'erreur et « Réessayer » (discret compact) — le modèle reste enregistrable, ses réponses
  **inchangées** : aucune n'est envoyée tant que les questions ne sont pas lues ; sans question, « Ce workflow ne pose
  aucune question. ».
- **LE REFUS D'UNE RÉPONSE** (`invalid_field_value`, `template_field_unknown`) s'écrit sous les champs comme les autres
  (§5.71) ; la phrase de T4b1 sur les réponses reprises disparaît.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**


### 5.72 L'en-tête du workflow choisi, et le changement de workflow d'un channel — `CRM-118` T1.b

*Écrit le 2026-10-27, avant le code, après relecture intégrale de ce document le même jour et de ses §5.70 bis et §5.71
ajoutés depuis (décisions 758 et 760).* Ce que les gestes envoient et refusent est spécifié par
`docs/SPEC-workflow-engine.md` §7 quinquies ; ces règles ne disent que de quoi ils ont l'air. Tout ce que les §5.13 et
§5.15 posent vaut sans être répété : barre de boutons discrets compacts toujours visibles, formulaires et confirmations
**dans le flux — aucune modale** —, focus entrant dans le premier champ et rendu à la commande qui a ouvert (différé d'un
rendu si elle a été démontée, §5.25), alerte de refus dans le bloc concerné, un seul élément ouvert à la fois (§5.28).

**L'en-tête du workflow choisi.**

- **IL OUVRE LA COLONNE DE DROITE**, au-dessus de la mention de divergence (§5.15) : on lit ce qu'est le workflow avant
  d'où il vient. Le nom en `h2` (`--text-h2`), puis ses pilules neutres du §5.6 — la portée, « Global » ou le nom du
  track, « Par défaut », « Archivé » (`--color-accent-soft` / `--color-accent-on-soft` et l'icône `Archive`, §5.15).
- **CINQ COMMANDES, DANS CET ORDRE** — le geste qui corrige avant celui qui retire (§5.28) : « Renommer » (`PencilLine`),
  « Définir par défaut » (`Star`), « Copier vers un track » (`GitBranchPlus`), puis « Archiver » (`Archive`) ou
  « Rétablir » (`ArchiveRestore`) — deux visages, un seul rendu à la fois (§5.15). Leur nom accessible nomme le workflow.
  **`Star` et `GitBranchPlus` sont nouvelles** et ne servent aucun autre objet (§9) ; `CopyPlus` sert déjà « Enregistrer
  comme modèle » (§5.71).
- **UNE COMMANDE VOUÉE AU REFUS N'EST PAS RENDUE** (§5.21) : « Définir par défaut » sur le défaut, sur un archivé ou sur un
  workflow propre à un track ; « Copier vers un track » sur un archivé ou un workflow propre à un track.
- **« Renommer » remplace le nom par un champ « Nom du workflow »** prérempli, « Enregistrer » (primaire, désactivé tant
  que le champ est blanc, §5.50) / « Annuler ». **« Copier vers un track »** ouvre sous l'en-tête un formulaire : « Track »
  (`select`, option vide en tête, §5.22), « Nom de la copie » prérempli du nom, « Copier » / « Annuler » ; la copie devient
  le workflow choisi, et la liste est relue (§5.15, création).
- **« Archiver » ouvre une confirmation dans le flux**, qui nomme le workflow et dit qu'aucun channel ne pourra plus le
  choisir ; son bouton est destructif (§5.13). **« Définir par défaut » et « Rétablir » n'en demandent aucune** : ils se
  défont d'un geste (§5.16).
- **LES REFUS SE LISENT SOUS L'EN-TÊTE**, `role="alert"`, `--color-danger-soft` / `--color-danger-on-soft`. Celui d'un
  workflow employé nomme le nombre de channels et le recours, l'arborescence — la règle du §5.29 bis : un refus nomme
  le geste qui le lève. Celui du défaut nomme le sien : « désignez un autre workflow par défaut d'abord ».
- **LA LISTE GAGNE LA CASE « Afficher les archivés »** au-dessus des workflows, la forme exacte du §5.29 bis : case de
  24 px sur une ligne de `--size-target`, rendue même quand aucun workflow n'est archivé. Un workflow archivé y porte la
  mention « Archivé » en 13 px `--color-text-2`.

**Le changement de workflow d'un channel, dans l'arborescence.**

- **UNE COMMANDE DE PLUS SUR LA LIGNE D'UN CHANNEL NON ARCHIVÉ**, après « Renommer » et avant « Archiver » : « Changer de
  workflow », bouton discret compact, icône `Workflow` — celle de l'événement `workflow_changed` du fil (§5.11), le même
  objet. Nom accessible nommant le channel.
- **ELLE OUVRE UN PANNEAU SOUS LA LIGNE**, dans le flux, `--color-surface`, bordure `--color-border`, `--radius-lg`,
  rembourrage 16 px, dont le titre nomme le channel et son workflow courant. Dans l'ordre : « Nouveau workflow »
  (`select`, option vide en tête) ; puis, sous le titre « Où vont les affaires », **une ligne par étape occupée** — son nom,
  son nombre d'affaires en toutes lettres et par clé (« 3 affaires », §10), et un `select` « Destination » des étapes du
  nouveau workflow, option vide en tête : aucune destination n'est devinée (§5.15, remappage). Un channel sans affaire
  écrit « Aucune affaire dans ce channel : rien à déplacer. »
- **« Changer de workflow » (primaire) est désactivé tant qu'un choix manque** — l'état de la saisie, jamais un droit
  (§5.50) ; « Annuler » (secondaire), et `Échap`.
- **LA PERTE DES RÉPONSES EST UN CONSENTEMENT EXPLICITE** : au refus `field_values_would_be_lost`, une alerte
  `--color-accent-soft` / `--color-accent-on-soft` (ce n'est pas une panne) dit combien de réponses de formulaire
  seraient perdues, suivie d'une case de 24 px, décochée, « J'accepte de perdre ces réponses » ; le bouton reste
  désactivé tant qu'elle n'est pas cochée. Jamais de perte implicite.
- **LE SUCCÈS** referme le panneau, s'annonce dans la région vivante (« Le channel « … » suit désormais « … » ») — c'est
  elle qui nomme le nouveau workflow : la ligne d'un channel ne montre pas son workflow, elle est relue et le panneau
  rouvert le nomme dans son titre ; le focus revient à la commande.
- **SOUS `md`**, les lignes du panneau se replient — le nom de l'étape sur sa ligne, le `select` dessous —, cibles
  conservées ; `md` et jamais `sm` (§11). Le panneau est borné à la fenêtre dans l'arborescence qui défile (§5.27).
- **Les commandes suivent la capacité d'administrer l'espace** (§5.59) dans l'éditeur comme dans l'arborescence.
- **Aucune couleur, aucun jeton nouveau ; deux icônes Lucide nouvelles, `Star` et `GitBranchPlus`.**


### 5.73 Les étiquettes d'une affaire — `CRM-069` T2

*Écrit le 2026-10-28, avant le code, après relecture des §1, §5.1, §5.3 bis à quater, §5.6, §5.9, §5.39, §5.59 et §5.71.*
Ce que les écrans lisent, écrivent et refusent est spécifié par `docs/SPEC-etiquettes-digest.md` §2 et §3 ; ces règles ne
disent que de quoi ils ont l'air. **Aucune couleur, aucun jeton nouveau** : la palette d'une étiquette est celle des
tracks et des channels, rendue par les jetons doux du §12.5.

- **LA PASTILLE D'ÉTIQUETTE** (composant `PastilleEtiquette`) est la pilule compacte du §5.6 : `rounded-full`, `text-xs`,
  `font-medium`, `px-2 py-[2px]`. Elle porte **le point de tête** et le nom : la couleur ne porte jamais seule
  l'information (§1). Teintes : `brand` sur `--color-brand-soft` et `--color-brand-on-soft` ; `success`, `accent` et
  `danger` sur leurs `-soft` et `-on-soft` ; `neutral` sur `--color-hover` en `--color-text-2`, point `--color-text-3`.
  Une étiquette **archivée** garde sa pastille. Son nom accessible et son infobulle disent « {nom}, étiquette archivée ».
- **LA CARTE DU BOARD** (§5.1, la promesse d'INC-068 tenue) : les pastilles viennent **sous le titre**, sur une ligne qui
  passe à la ligne au besoin (`flex-wrap gap-1`). **Trois au plus**, dans l'ordre du nom, puis une pastille neutre
  « +{n} », dont le nom accessible et l'infobulle énumèrent les étiquettes masquées. Une carte sans étiquette n'a pas
  de ligne vide (§5.3 bis).
- **LA FICHE** (§5.3 bis) : les pastilles **sous la ligne du titre**, avant le responsable ; aucune ligne si l'affaire n'en
  porte pas. La commande **« Étiquettes »**, secondaire compacte, icône Lucide **`Tags`**, prend place dans la rangée de
  « Mettre en sommeil », après « Enregistrer comme modèle ». Elle suit la capacité d'**écrire l'affaire** (§5.59), pas
  celle d'administrer. Elle ouvre sous l'en-tête un panneau dans le flux (§5.3 quater) : un `fieldset` « Étiquettes de
  l'affaire », une case par étiquette du catalogue non archivée (case native de 24 px, §5.7 bis, la pastille pour
  libellé), puis les archivées encore posées, qui se décochent seulement. **Chaque case écrit au clic** et revient si la
  base refuse, son refus écrit dessous (§5.31 bis). « Fermer » referme, et `Échap` aussi ; le focus revient à la
  commande. Catalogue vide : « Aucune étiquette dans cet espace. », avec le lien « Préparer les étiquettes » vers
  Réglages ▸ Étiquettes pour qui administre, et le même texte sans lien pour les autres (§5.59).
- **LA VUE LISTE** (§5.9) : une colonne « Étiquettes » après le titre, qui porte les mêmes pastilles sans plafond et
  passe à la ligne. Le filtre **« Étiquette »** (`select`, option vide « Toutes les étiquettes ») rejoint la barre de
  filtres. Il est porté par l'adresse comme les autres, et ne propose que les étiquettes non archivées.
- **RÉGLAGES ▸ ÉTIQUETTES**, après « Modèles d'affaires » dans l'index : la forme de l'écran des modèles (§5.71, §5.39).
  Une liste plate, chaque ligne avec sa pastille pour aperçu, et « Modifier » et « Archiver » ou « Désarchiver », discrets
  compacts. « Nouvelle étiquette », primaire, ouvre la fiche dans le flux : « Nom » et « Couleur ». La couleur est un
  groupe de cinq boutons radio natifs, chacun avec sa pastille d'aperçu et son nom : « Bleu », « Vert », « Jaune »,
  « Rouge », « Gris ». « Enregistrer » et « Annuler ». Un nom pris est refusé sous les champs, la saisie gardée, le
  focus sur le nom. « Afficher les archivées ». L'entrée de l'index et l'écran suivent la capacité d'administrer
  l'espace, comme « Modèles d'affaires ». États (§5.8) : squelette, erreur avec « Réessayer », et l'état vide « Aucune
  étiquette. » avec « Nouvelle étiquette ».
- **LE FIL** : « Étiquette posée » et « Étiquette retirée », suivis du nom de l'étiquette, dans la famille « Champs »,
  icône Lucide `Tag` pour les deux. L'icône n'informe pas : la phrase dit le geste.
- **Icônes Lucide nouvelles : `Tags` (la commande), `Tag` (le fil).**


### 5.74 Le récapitulatif quotidien par email — `CRM-069` T5

*Écrit le 2026-10-28, avant le code, après relecture des §5.45, §5.7 bis, §5.7 ter et §5.13.* Ce que la case écrit et ce
que le digest contient est spécifié par `docs/SPEC-etiquettes-digest.md` §5 ; ces règles ne disent que de quoi elle a
l'air.

- **LE CANAL EXISTE DÉSORMAIS, ET LA RÈGLE DU §5.45 « AUCUNE CASE POUR UN CANAL QUI N'EXISTE PAS » N'EST PAS LEVÉE, ELLE EST
  TENUE.** Le digest part réellement, par la vraie file d'envoi (`CRM-069` T4) : sa case commande quelque chose. La règle
  reste vraie pour tout autre canal.
- **UN SECOND `fieldset`, « Par email »**, sous celui des mentions, sa légende visible (`text-sm font-medium text-ink`) :
  le premier dit ce qui arrive dans l'application, le second ce qui arrive dans la boîte de la personne. **Une case** :
  « Recevoir chaque matin le récapitulatif de {espace} ». Dessous, une phrase en `--color-text-2` dit ce qu'il contient
  et quand : « Vers 7 h : vos actions en retard ou dues aujourd'hui, vos mentions non lues, vos affaires figées. Rien
  n'est envoyé les jours où il n'y a rien. ».
- **LA CASE DIT CE QU'ON REÇOIT, ET ELLE EST DÉCOCHÉE PAR DÉFAUT** — l'inverse des mentions, et c'est la règle du
  consentement (`CLAUDE.md` §11) : un email ne part que sur une action explicite. Elle porte le nom de l'**espace
  courant** : le consentement vaut pour un espace.
- **LES SIX RÈGLES DU §5.7 TER S'APPLIQUENT SANS ÉCART**, comme à la case des mentions : elle ne se coche qu'après la
  réponse, n'est jamais désactivée pendant l'envoi, et sa mention d'état vit dessous, alignée à 36 px.
- **ÉTATS** (§5.8) : la lecture du consentement en panne laisse le premier `fieldset` intact et dit, à la place de la
  case, « Le récapitulatif n'a pas pu être lu. », avec « Réessayer ». Sans espace courant, le `fieldset` n'est pas rendu.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**


### 5.75 Les vues sauvegardées de la vue liste — `CRM-071` T2

*Écrit le 2026-10-30, avant le code, après relecture intégrale de ce document le même jour (décisions 774 à 777).* Ce que
l'écran lit, écrit et refuse est spécifié par `docs/SPEC-vues-import-export.md` §2 et §3 ; ces règles ne disent que de
quoi il a l'air. Tout ce que les §5.13 et §5.50 posent vaut sans être répété : panneau **dans le flux — aucune modale** —,
focus entrant dans le premier champ et rendu à la commande qui a ouvert (différé d'un rendu si elle a été démontée,
§5.25), refus dit dans le panneau, la saisie conservée (§5.7 ter), `Échap` qui referme.

- **LE SÉLECTEUR « Vue » OUVRE LA BARRE DE FILTRES**, juste après « Nouvelle affaire » (§5.50) et avant les filtres : une
  vue qualifie tous les filtres qui suivent, et ce qui qualifie se lit avant (§5.48 bis). C'est un `select` natif à
  libellé visible (§5.22, §5.48 bis), option vide en tête « Aucune vue », puis deux `optgroup` traduits, « Mes vues » et
  « Vues de l'espace », chacun dans l'ordre du nom ; un groupe vide n'est pas rendu. Les noms sont des données (§10).
- **CHOISIR UNE VUE NAVIGUE** vers l'adresse qu'elle compose — ses filtres, et `vue=<id>` —, comme le fait chaque filtre de
  la barre. Choisir « Aucune vue » retire seulement `vue` : les filtres courants restent.
- **DES FILTRES QUI S'ÉCARTENT DE LA VUE CHOISIE SONT DITS**, sous le sélecteur, en 13 px `--color-text-2` : « Filtres
  modifiés depuis la vue ». Ce n'est pas une alerte : rien n'a échoué. La vue reste nommée dans le sélecteur.
- **LES COMMANDES SUIVENT LE SÉLECTEUR**, boutons discrets compacts, sur la ligne de la barre qui se replie :
  - **« Enregistrer la vue »**, icône Lucide **`BookmarkPlus`**, toujours rendue ;
  - quand une vue est choisie : **« Mettre à jour la vue »**, icône **`BookmarkCheck`**, rendue seulement quand les filtres
    s'en écartent (§5.36 : un geste sans objet ne se rend pas) ; **« Modifier »** (`PencilLine`) ; **« Supprimer la
    vue »** (`Trash2`), sans confirmation — elle se réenregistre (§5.41). Leurs noms accessibles nomment la vue.
  - Sur une **vue de l'espace**, ces trois commandes suivent la capacité d'**administrer l'espace** (§5.59) : refusée,
    elles sont montées, désactivées, lisibles, et portent elles-mêmes leur motif — `sr-only` adjacent et `title` —, l'écart
    borné de « Nouveau channel » (§5.59) : un bandeau au-dessus de la liste pour trois commandes serait du bruit.
- **« Enregistrer la vue » OUVRE UN PANNEAU SOUS LA BARRE**, `--color-surface`, bordure `--color-border`, `--radius-lg`, la
  forme du formulaire de « Nouvelle affaire » (§5.50) ; la commande et le panneau s'excluent. Il porte « Nom de la vue »,
  puis la case de 24 px (§5.7 bis) **« Publier pour tout l'espace »**, avec dessous, en 13 px `--color-text-2`, « Tous les
  membres qui lisent ce channel la verront. » ; refusée par la capacité d'administrer, la case est désactivée, lisible,
  et sa phrase devient le motif (§5.59). « Enregistrer » (primaire, désactivé tant que le nom est blanc, §5.50) et
  « Annuler ». Le succès choisit la vue enregistrée (l'adresse prend son `vue`) et s'annonce dans une région vivante
  polie : « Vue « … » enregistrée ». Un nom pris est refusé sous le champ, et **le focus revient au champ** (§5.71).
- **« Modifier » OUVRE LE MÊME PANNEAU**, prérempli : le nom, et la case de publication pour une vue **privée** seulement —
  une vue publiée ne redevient pas privée, on la supprime (§2.3 de la spécification) ; sa case ne se rend donc pas
  (§5.15 : une valeur qui ne se modifie plus ne se rend pas en champ désactivé).
- **APRÈS « Supprimer la vue »**, l'adresse perd son `vue`, les filtres restent, l'issue s'annonce — « Vue « … »
  supprimée » —, et le focus va au sélecteur : la commande a disparu avec sa vue (§5.13).
- **ÉTATS** (§5.8) : pendant la lecture des vues, le sélecteur est désactivé avec l'option « Chargement… » (la dérogation
  bornée du §5.22) ; en échec, la phrase « Les vues n'ont pas pu être lues. » et « Réessayer » ; **sans aucune vue, le
  sélecteur n'est pas rendu** (§5.36), « Enregistrer la vue » reste. Un `vue` de l'adresse que la liste ne contient pas
  est ignoré, sans message : l'écran ne nomme jamais ce qu'il ne montre pas (§5.33).
- **SOUS `md`**, le sélecteur prend toute la largeur et les commandes passent dessous, cibles conservées ; `md` et jamais
  `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; deux icônes Lucide nouvelles, `BookmarkPlus` et `BookmarkCheck`**, qui ne
  servent aucun autre objet (§9).


### 5.76 L'export CSV de la vue liste et du carnet — `CRM-071` T4

*Écrit le 2026-10-30, avant le code, après la relecture intégrale de ce document le même jour.* Ce que l'export lit et
journalise est spécifié par `docs/SPEC-vues-import-export.md` §5 ; ces règles ne disent que de quoi il a l'air.

- **UNE COMMANDE « Exporter en CSV »**, bouton discret compact, icône Lucide **`FileSpreadsheet`** — qui ne sert aucun autre
  objet (§9) : `FileDown` porte l'export des données d'une personne (§5.67), un autre objet, et `Download` une pièce
  jointe. Son nom accessible nomme ce qu'elle exporte et **commence par le libellé visible** (WCAG 2.5.3) : « Exporter en CSV
  les affaires de « … » », « Exporter en CSV le carnet de contacts ».
- **DANS LA VUE LISTE, ELLE FERME LA BARRE DE FILTRES**, après eux : elle exporte ce qu'ils retiennent — toutes les pages,
  jamais la seule page affichée. **DANS LE CARNET**, sur l'onglet « Contacts », elle suit « Nouveau contact ».
- **ELLE EST RENDUE À TOUS ET N'EST JAMAIS ÉTEINTE PAR UN DROIT** : exporter est une lecture, et la base ne rend que ce que
  la personne lit (§5.59 ne s'applique pas : aucune capacité n'est en cause). Une liste vide s'exporte en un fichier qui
  ne porte que ses en-têtes : c'est un fichier vrai.
- **PENDANT LA PRÉPARATION**, elle dit « Préparation… » et elle est désactivée — la forme de « Exporter les données » du
  §5.67 ; le fichier se télécharge sous son nom (`affaires-<channel>-<AAAA-MM-JJ>.csv`, `contacts-<AAAA-MM-JJ>.csv`).
- **L'ISSUE S'ANNONCE PRÈS DE LA COMMANDE** : « Fichier téléchargé : … » dans une région `role="status"` ; un refus en
  `role="alert"`, `--color-danger-soft` / `--color-danger-on-soft`, sous la barre — « Plus de 5 000 affaires : filtrez la
  liste avant d'exporter. », « Plus de 5 000 contacts : l'export du carnet n'est pas possible d'un seul tenant. », ou la
  panne générique. Le message du serveur n'atteint jamais l'écran.
- **SOUS `md`**, la commande passe à la ligne avec la barre, cible conservée. `md` et jamais `sm` (§11).
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `FileSpreadsheet`.**


### 5.77 L'import CSV du carnet — `CRM-071` T5

*Écrit le 2026-10-30, avant le code, après la relecture intégrale de ce document le même jour.* Ce que l'import lit, juge
et écrit est spécifié par `docs/SPEC-vues-import-export.md` §6 ; ces règles ne disent que de quoi il a l'air. Tout ce que
les §5.13 et §5.50 posent vaut sans être répété : panneau **dans le flux — aucune modale** —, focus entrant dans le premier
contrôle et rendu à la commande, `Échap` qui referme, refus dit dans le panneau.

- **LA COMMANDE « Importer un fichier »**, bouton discret compact, icône Lucide **`FileUp`** — qui ne sert aucun autre objet
  (§9) —, suit « Exporter en CSV » sur l'onglet « Contacts ». Elle suit la **capacité d'éditer l'espace** (§5.59), comme
  « Nouveau contact », et cite le même motif. Le panneau et elle s'excluent (§5.23).
- **TROIS ÉTAPES DANS UN SEUL PANNEAU**, chacune titrée `h3`, dans l'ordre du geste — on ne mélange pas les étapes, on les
  enchaîne, et chaque étape franchie reste lisible au-dessus de la suivante :
  1. **« Fichier »** : un `input type="file"` libellé « Fichier CSV », qui accepte `.csv` ; dessous, en 13 px
     `--color-text-2`, « 1 000 lignes et 2 Mo au plus ; séparateur point-virgule ou virgule. » Le fichier est lu dans le
     navigateur ; un fichier vide, trop lourd, trop long ou illisible est refusé sous le champ, `role="alert"`.
  2. **« Colonnes »** : un tableau du §5.9, une ligne par colonne du fichier — son en-tête, un exemple de valeur en
     13 px `--color-text-2`, et un `select` « Champ » (« Ignorer », « Nom », « Email », « Téléphone », « Fonction »,
     « Organisation », « Domaine de l'organisation », « Site de l'organisation »), prérempli d'après l'en-tête. Puis
     **« Vérifier »** (primaire), désactivé tant qu'aucune colonne n'est associée au nom ni à l'organisation (§5.50).
  3. **« Vérification »** : les comptes en toutes lettres, par clé (§10) — « 8 lignes seront créées, 1 doublon ignoré, 1 ligne refusée. » —,
     puis le tableau des lignes **ignorées ou refusées** (rang, nom, motif traduit) ; les lignes à créer ne sont pas
     énumérées, leur compte suffit. **« Importer {n} lignes »** (primaire), « Rien à importer » et désactivé à zéro ;
     « Annuler ». Le compte se dit en **lignes**, non en contacts : une ligne qui ne nomme qu'une organisation ne crée pas de
     contact *(précision du 2026-10-30, à l'écriture du code)*.
- **APRÈS L'IMPORT**, le panneau devient le **rapport** : les comptes réels, en `role="status"` — « 8 lignes créées,
  dont 2 organisations ; 1 doublon ignoré ; 1 ligne refusée. » —, **« Télécharger le rapport »** (secondaire, `FileSpreadsheet`, un
  CSV des lignes ignorées et refusées avec leur motif, à corriger et réimporter), et **« Terminer »**, qui referme le panneau
  et relit le carnet **sans repasser par l'état de chargement** : la liste reste à l'écran jusqu'aux lignes fraîches, pour que
  la commande « Importer un fichier », qui reprend le focus, ne soit pas démontée entre-temps.
- **PENDANT UNE VÉRIFICATION OU UN IMPORT**, le bouton dit « Vérification… » ou « Import… » et toutes les commandes du panneau
  sont désactivées (§5.52) : deux gestes simultanés ne diraient pas lequel a abouti.
- **UN REFUS DE L'APPEL ENTIER** (droit, plafond, panne) s'écrit dans le panneau, `role="alert"`, la saisie conservée.
- **SOUS `md`**, le tableau des colonnes défile dans son conteneur `.indique-debordement-x` (§12.6), les commandes passent à
  la ligne ; `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `FileUp`.**

### 5.78 L'import CSV de la vue liste — `CRM-071` T6

*Écrit le 2026-10-30, avant le code, après la relecture intégrale de ce document le même jour.* Ce que l'import des
affaires lit et juge est spécifié par `docs/SPEC-vues-import-export.md` §6.3 et §6.3 bis. **Tout ce que le §5.77 pose vaut,
à l'identique** — trois étapes dans un seul panneau, dans le flux, le focus, `Échap`, les comptes en lignes, le rapport,
les états d'attente et de refus, le palier `md` — ; ces règles ne disent que ce qui diffère.

- **LA COMMANDE « Importer un fichier »**, bouton discret compact, **`FileUp`** — le même geste que dans le carnet, donc la
  même icône (§9) —, suit « Exporter en CSV » au bout de la barre de la vue liste. Elle suit la **capacité d'écrire le
  channel** (§5.59), comme « Nouvelle affaire », et cite le motif de la vue. Le panneau d'import et le formulaire
  « Nouvelle affaire » s'excluent (§5.23) : chacun retire la commande de l'autre tant qu'il est ouvert.
- **LE PANNEAU** s'ouvre sous la barre, à la place du formulaire de création. Les choix du `select` « Champ » : « Ignorer »,
  « Titre », « Étape », « Responsable », « Montant », « Devise », « Probabilité », « Prochaine action », « Échéance »,
  « Contact (email) ». « Vérifier » est désactivé tant qu'aucune colonne n'est associée au titre.
- **« Terminer »** relit la liste **sans repasser par l'état de chargement** et rend le focus à la commande.
- **AU FIL D'UNE AFFAIRE IMPORTÉE**, la ligne de création dit « Affaire créée par import » : même icône `Sparkles`, même
  pastille que « Affaire créée » — c'est le même événement, son origine en plus.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**


### 5.79 Réglages ▸ Webhooks — `CRM-073` T3

*Écrit le 2026-10-31, avant le code, après la relecture intégrale de ce document le même jour (décisions 784 et 785).* Ce
que l'écran lit, écrit et refuse est spécifié par `docs/SPEC-webhooks.md` §4, §5.3, §7 et §12 ; ces règles ne disent que
de quoi il a l'air. **Il reprend la forme de Réglages ▸ Étiquettes (§5.73) et des modèles (§5.71, §5.39)** : liste plate et
non tableau, fiche **dans le flux — aucune modale** —, focus entrant dans le premier champ et rendu à la commande qui a
ouvert, commande d'enregistrement unique, refus `role="alert"` sous les champs qui n'efface pas la saisie, état vide porteur
du geste, borne de liste à `104ch`. Seuls les écarts sont écrits.

- **L'ENTRÉE « Webhooks », APRÈS « Étiquettes » DANS L'INDEX**, suit la capacité d'**administrer l'espace** (§5.59) : un lien
  pour qui administre, un texte au même endroit sinon, qui cite le motif de l'index — jamais masquée. L'adresse ouverte sans
  la capacité rend l'état « Réservé aux administrateurs » (§5.8, `EtatRefus`) ; aucune lecture ne part.
- **UNE LIGNE PAR WEBHOOK** : son **nom** en tête, puis en second ton l'**hôte** de son adresse en donnée technique (`code`,
  §2) — jamais l'adresse entière, qui peut porter un jeton (`docs/SPEC-webhooks.md` §6) —, le nombre d'événements par clé
  (« 6 événements », §10) dont la liste entière est le nom accessible et l'infobulle, puis le channel en pilule neutre
  « Track › Channel » (§5.29) quand il en a un. Ferment la ligne : la pilule d'état — `success` « Actif », neutre
  « Désactivé » (`Badge` du §5.6, son point de tête) — puis la **dernière remise**, pilule `success` « Remise réussie »,
  `danger` « Remise en échec » ou neutre « En attente », sa date dans le nom accessible ; « Aucune remise » en 13 px
  `--color-text-2` sinon (§5.14 : une absence se nomme).
- **QUATRE COMMANDES PAR LIGNE, DANS CET ORDRE** — boutons discrets compacts, noms accessibles nommant le webhook (§5.29) :
  « Historique » (icône Lucide **`ScrollText`**, `aria-expanded`), « Modifier » (`PencilLine`), « Régénérer le secret »
  (**`RotateCw`**), « Supprimer » (`Trash2`). Le geste qui lit avant ceux qui corrigent, et celui qui retire en dernier
  (§5.28, §5.40). **Un seul bloc ouvert à la fois** sur l'écran (§5.28) : historique, fiche, confirmation ou secret.
- **« Nouveau webhook »**, primaire, `Plus`, ouvre la fiche sous l'en-tête ; la commande et la fiche s'excluent (§5.23). La
  fiche porte, dans cet ordre :
  - « Nom », puis « Adresse » — `input type="url"`, avec son aide : « Une adresse https:// de l'outil qui reçoit. » ;
  - « Channel », un `select` à libellé visible, option vide en tête « Tout l'espace », options groupées par track en
    `optgroup` et nommant chacune leur track (§5.22, §5.48 bis) ;
  - un `fieldset` « Événements » à `legend` visible, fait de deux groupes de cases natives de 24 px (§5.7 bis) : « Affaires »
    (six cases) et « Contacts » (trois). **Quand un channel est choisi, les cases des contacts sont désactivées, lisibles,
    décochées**, et une phrase en 13 px `--color-text-2` dit pourquoi : « Un webhook limité à un channel ne reçoit pas les
    événements de contact : les contacts n'appartiennent à aucun channel. » C'est une règle de la base, rendue avec la forme
    du §5.59 ; la base la refuse de toute façon ;
  - la case « Actif », cochée à la création ;
  - **une phrase permanente sur les données personnelles**, en 13 px `--color-text-3`, reliée au fieldset par
    `aria-describedby` : « Le nom et l'email des contacts sont envoyés à l'outil que vous désignez. » Ce n'est pas une
    alerte, c'est une règle d'usage (§5.52).
  « Enregistrer » est désactivé tant que le nom, l'adresse ou les événements manquent — l'état de la saisie, jamais un droit
  (§5.50). Aucune garde ne double la base sur la forme de l'adresse (§5.3 ter) : une adresse en `http://` est envoyée, et son
  refus traduit sous les champs, le focus rendu au champ à corriger (§5.71).
- **LE SECRET S'AFFICHE UNE FOIS, DANS UN BLOC QUI REMPLACE LA FICHE** après une création, ou la confirmation après une
  régénération. Bandeau `role="status"` en `--color-accent-soft` / `--color-accent-on-soft`, icône `TriangleAlert` — une
  consigne, pas une erreur —, titré « Copiez ce secret maintenant », puis le secret en donnée technique dans un champ en
  lecture seule, « Copier le secret » (secondaire, icône `Copy`, celle de la copie d'adresse, §5.3 bis, le même geste), la
  phrase « Il ne sera plus affiché : l'outil qui reçoit s'en sert pour vérifier la signature. », et « J'ai copié le secret »
  (primaire), qui referme le bloc. La confirmation de copie remplace l'état dans une région `role="status"`, et son échec est
  dit (§5.3 bis) : le champ est alors sélectionné.
- **« Régénérer le secret » ouvre une confirmation dans le flux**, sous la ligne, qui nomme le webhook et dit la conséquence :
  l'ancien secret cesse aussitôt de signer, et l'outil qui reçoit doit prendre le nouveau. Son bouton est **destructif**
  (§5.13) : il rompt la vérification chez le tiers jusqu'à la mise à jour.
- **« Supprimer » ouvre une confirmation dans le flux**, qui nomme le webhook et dit que son historique part avec lui ; bouton
  destructif. La commande reste montée et désactivée pendant la question (§5.40).
- **L'HISTORIQUE S'OUVRE SOUS LA LIGNE**, dans le flux : un tableau du §5.9 des **50 remises les plus récentes**, la plus récente
  en haut (§5.43), cinq colonnes — « Date » (donnée technique alignée à droite, §2), « Événement » (un **mot** traduit par un
  dictionnaire fermé — « Affaire créée », « Étape changée »… —, jamais le code), « État » (pilule : `success` « Remise »,
  neutre « En attente », `danger` « Échouée »), « Essais » (« 2 sur 5 », par clé), « Dernier résultat » (le code HTTP en
  `code`, ou le motif traduit — « Délai dépassé », « Connexion refusée », « Adresse interne refusée », « Certificat refusé »,
  « Nom introuvable », « Erreur réseau » —, vide avant le premier essai, §5.9) — puis une colonne « Commandes » : « Voir le
  corps » (discret compact, `aria-expanded`), qui ouvre sous la ligne, en `colSpan` épinglé au bord visible (§5.27), le corps
  envoyé en `pre` sur `--color-hover`, et **« Renvoyer »** (icône **`Redo2`**), absente d'une remise en attente (§5.21 : une
  commande vouée au refus ne se rend pas). Un renvoi relit l'historique et s'annonce : « Remise renvoyée ». La troncature est
  écrite sous le tableau — « Les 50 remises les plus récentes » — quand il est plein (§5.43). Aucune remise : « Aucune remise
  pour ce webhook. » Le conteneur porte `.indique-debordement-x` (§12.6). « Fermer l'historique », secondaire compact, et
  `Échap`.
- **ÉTATS** (§5.8) : squelette au premier chargement seulement — la relecture après un geste garde la liste (§5.29 tranche
  2 c) ; erreur avec « Réessayer » ; vide « Aucun webhook dans cet espace. » avec « Nouveau webhook ». L'historique a les
  siens, dans son bloc.
- **LE JOURNAL D'AUDIT APPREND LE TYPE `webhook`** (§5.66) : « Webhook ajouté : {nom} », « Webhook modifié : {nom} »,
  « Webhook supprimé : {nom} » ; une régénération se lit « Modifié : secret ».
- **SOUS `md`**, la ligne se replie et ses commandes passent dessous, cibles conservées ; les champs de la fiche prennent
  toute la largeur et les cases passent sur une colonne ; l'historique défile dans son conteneur. `md` et jamais `sm` (§11).
  La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; trois icônes Lucide nouvelles, `ScrollText`, `RotateCw` et `Redo2`**, qui ne
  servent aucun autre objet (§9).

### 5.80 L'aperçu d'une pièce jointe et son texte extrait — `CRM-074` T3

*Écrit le 2026-10-31, avant le code, après la relecture intégrale de ce document le même jour (décisions 788, 789 et 791).*
Ce que l'écran lit est spécifié par `docs/SPEC-pieces-jointes.md` §5 ; ces règles ne disent que de quoi il a l'air.
**L'aperçu est un PANNEAU DANS LE FLUX, jamais une modale** (décision 791, INC-325) : la règle du produit tient, et la
spécification, qui écrivait « fenêtre modale large », est révisée.

- **LA LIGNE D'UNE PIÈCE**, dans l'inbox (§5.4) comme dans le fil de l'affaire, porte dans cet ordre : l'icône `Paperclip`
  décorative, le **nom** (ellipse, nom entier en `title`), la **taille** en 13 px `--color-text-2` `tabular-nums` dans son
  propre élément (« 1,4 Ko », §5.11), puis ses commandes, boutons discrets compacts : **« Aperçu »** (icône Lucide
  **`ScanEye`**, `aria-expanded`, `aria-controls`) puis **« Télécharger »** (`Download`). Une pièce non saine garde son
  statut en toutes lettres et aucune commande (§5.4, inchangé).
- **« Aperçu » N'EST RENDU QUE LÀ OÙ IL A UN OBJET** (§5.21) : une pièce saine, de 25 Mo au plus, qui est une image (PNG,
  JPEG, GIF, WebP), un PDF, ou un fichier dont le texte est à extraire (Word, Excel, OpenDocument). Ailleurs, seul
  « Télécharger ». Leurs noms accessibles nomment la pièce : « Aperçu de devis.pdf ».
- **LE PANNEAU S'OUVRE SOUS LA LIGNE DE LA PIÈCE**, dans le flux — la forme de « Voir le corps » des webhooks (§5.79) et du
  panneau de l'arborescence (§5.72) : `--color-surface`, bordure `--color-border`, `--radius-lg`, rembourrage 12 px, largeur
  de la colonne. **Un seul panneau ouvert à la fois** dans un message ou dans un fil (§5.28) ; la commande reste montée et
  porte `aria-expanded` (§5.43), si bien que le focus lui revient sans différé. En tête : le nom de la pièce en
  `font-medium`, puis « Télécharger » et « Fermer l'aperçu » (secondaires compacts) ; `Échap` referme depuis le panneau et
  rend le focus à « Aperçu ».
- **UNE IMAGE** se rend centrée sur `--color-hover`, à sa taille naturelle au plus, bornée à la largeur du panneau et à
  `min(70vh, 720px)` de haut (`object-contain`), son texte alternatif « Aperçu de {nom} ».
- **UN PDF** se rend dans un cadre de toute la largeur du panneau, `min(70vh, 720px)` de haut (`60vh` sous `md`), titré
  « Aperçu de {nom} », bordure `--color-border`, `--radius-sm` — le lecteur du navigateur, qui porte ses propres commandes.
  Le fichier est lu par le client de stockage et montré depuis une adresse locale ; aucune ressource extérieure n'est
  chargée.
- **LE TEXTE EXTRAIT** suit le visuel, pour un PDF, et le remplace, pour un fichier Office : un sous-titre « Texte extrait »
  en 13 px `font-medium` `--color-text-2`, puis le texte en `whitespace-pre-wrap`, 14 px `--color-text`, sur `--color-hover`,
  `--radius-sm`, rembourrage 12 px, borné à `40vh` et défilant en lui-même, dans une région `tabIndex=0` nommée « Texte
  extrait de {nom} » pour qu'elle défile au clavier (§8). Dessous, **« Copier le texte »** (secondaire compact, `Copy` — le
  geste de copie du §5.3 bis), dont la confirmation remplace l'état dans une région `role="status"` et dont l'échec est dit.
  Un texte coupé porte dessous, en 13 px `--color-text-2` : « Texte tronqué aux 200 000 premiers caractères. »
- **QUATRE ÉTATS DU TEXTE, CHACUN UNE PHRASE** en 13 px `--color-text-2` à la place du texte, jamais une teinte de danger —
  rien n'a échoué chez la personne qui regarde : « Extraction en cours : le texte paraîtra dans quelques instants. » ;
  « Aucun texte lisible : le document est sans doute numérisé. » ; « Le contenu de ce fichier n'a pas pu être lu. » ; « Le
  texte de ce fichier n'a pas pu être extrait. »
- **ÉTATS DU PANNEAU** (§5.8) : pendant la lecture du fichier, un squelette à la hauteur du visuel attendu ; en échec, « La
  pièce n'a pas pu être chargée. » en `role="alert"`, `--color-danger-soft` / `--color-danger-on-soft`, avec « Réessayer ».
  L'adresse locale est libérée à la fermeture.
- **DANS LE FIL DE L'AFFAIRE**, la ligne d'un courrier reçu ou envoyé (§5.11, §18.6) porte sous son objet la liste de ses
  pièces, `ul` sans puces, une ligne par pièce dans la forme ci-dessus en 13 px ; le panneau s'ouvre sous la pièce, dans la
  colonne du fil. Un courrier sans pièce ne rend aucune liste. La liste n'est lue que si le fil porte un courrier (§5.11).
- **SOUS `md`**, les commandes d'une pièce passent sous son nom, cibles conservées ; le panneau prend la largeur de sa colonne,
  et **le nom en tête du panneau prend sa propre ligne**, « Télécharger » et « Fermer l'aperçu » dessous — *vu sur la capture
  à 390 px* : serré à côté des deux commandes, le nom se coupait lettre à lettre.
  `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `ScanEye`**, qui ne sert aucun autre objet (§9).


### 5.81 La fiche d'une affaire au rattachement de l'adresse — `CRM-111` T7.1

*Écrit le 2026-11-03, avant le code (décision 823 ; `docs/SPEC-rattachements.md` §8.1).* Une affaire peut être
rattachée à plusieurs channels. Sa fiche s'ouvre sur le rattachement du channel **de l'adresse** : l'en-tête
(responsable, montant, prochaine action, sommeil, pilule « Archivé »), le formulaire et son étape, la checklist et la
relance sont ceux de **ce** rattachement. Rien ne change dans leur forme : §5.3 à §5.3 sexies, §5.42 et §5.70 valent
tels quels.

- **Une adresse d'un channel auquel l'affaire n'est pas rattachée — ou d'un rattachement que l'appelant ne lit pas —
  rend un état vide dédié**, dans la forme du §5.8 et du §5.51 : titre « Cette affaire n'est pas rattachée à ce
  channel », une phrase qui dit qu'elle l'est ailleurs, puis **un lien par rattachement lisible**, libellé
  « Track › Channel » (la forme du §5.54), vers la fiche à son adresse. Des liens et non des boutons : ils changent
  d'adresse (§12.1). Le premier est primaire (le lien de retour du §5.5), les suivants secondaires ; ils passent à la
  ligne sous 390 px sans défilement horizontal.
- **Aucune redirection automatique** : choisir un rattachement à la place de la personne serait deviner lequel elle
  visait, et l'adresse qu'elle a tapée ou suivie resterait sans explication.
- **Une affaire illisible garde l'écran « introuvable »** (§5.3, `docs/SPEC-permissions-rls.md` §7). L'état dédié ne
  paraît que pour une affaire que l'appelant lit par au moins un rattachement : il ne révèle rien qu'il ne lise déjà.
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : l'icône et le ton de l'état vide (§5.8).

### 5.82 Le bloc « Rattachements » de la fiche — `CRM-111` T7.2

*Écrit le 2026-11-03, avant le code (décision 823 ; `docs/SPEC-rattachements.md` §8.1).* Il nomme les channels auxquels
l'affaire est rattachée et porte les gestes sur ses rattachements ; il les **replie** : un autre rattachement s'ouvre à
son adresse (§5.81), jamais en second jeu de blocs dans la page.

- **Il vit sous l'en-tête, avant le bloc de santé** (§5.3 bis, §5.65) : il dit **où** l'affaire se trouve, juste après ce
  qu'elle **est**. La forme des autres blocs de la fiche (§5.21 pour les contacts) : `section` séparée par une bordure
  haute `--color-border`, nommée par son titre « Rattachements » en `text-h3`. *Corrigé à l'écriture du code : la
  première rédaction disait « carte », forme qu'aucun bloc de la colonne n'emploie.*
- **Une `ul` de lignes plates** (§5.18), une ligne par rattachement lisible, dans l'ordre des tracks puis des channels
  (décision 814). Rien ne dit qu'un rattachement masqué existe (§4 de la spécification).
- **Chaque ligne porte, dans cet ordre** : le chemin « Track › Channel » (forme du §5.54) ; l'étape ; le responsable — ou
  « Aucun responsable », la phrase du §5.3 bis — ; le montant en donnée technique, sa devise dans son propre élément, la
  ligne omise sans montant (§5.3 bis) ; les pilules « Archivé » et « En sommeil » de l'en-tête, telles quelles (§5.3 bis,
  §5.3 quater). Termes et valeurs en `dl` n'ajouteraient que du bruit à une ligne : l'étape, le responsable et le montant
  sont des segments séparés par des points médians, en 13 px `--color-text-2`, le chemin en `--color-ink` 14 px.
- **Le rattachement de la fiche n'est pas un lien** : son chemin est du texte, suivi de la mention « fiche ouverte » en
  13 px `--color-text-2`, et la ligne porte `aria-current="page"`. **Elle ne répète ni l'étape, ni le responsable, ni le
  montant, ni les pilules** : l'en-tête et le formulaire les portent juste au-dessus et au-dessous, et les y modifier
  laisserait une copie périmée dans le bloc. **Les autres chemins sont des liens** vers la fiche à leur adresse — l'action
  « déplier » du repli.
- **« Archiver » et « Désarchiver »**, sur chaque ligne : secondaire compacte (§5.5), icônes `Archive` et
  `ArchiveRestore` de Lucide, une seule des deux selon l'état. Aucune confirmation : le geste est réversible d'un geste,
  sans perte (la règle du réveil, §5.3 quater). **Le droit est celui d'écrire le channel du rattachement, et la base le
  dit sur la ligne** (`channels.ecriture_permise`, lue en une requête pour toutes les lignes) : la commande d'un channel
  refusé est rendue **désactivée avec son motif** (§5.59), et le bloc porte en tête **un** `MotifLectureSeule` qui dit
  quelles lignes sont éteintes — le patron de la corbeille, dont le bloc mêle aussi des lignes permises et refusées.
  *Corrigé à l'écriture du code : la première rédaction disait la commande « jamais éteinte d'avance », règle d'avant
  `CRM-093` que le §5.59 a complétée.* Un refus qui survient malgré tout se dit en `role="alert"` **dans la ligne**, aux
  jetons `--color-danger-soft` / `--color-danger-on-soft`. Pendant le vol, la commande n'est **pas** désactivée (elle
  perdrait le focus) : elle porte `aria-busy`, et un second clic est ignoré. Un succès relit la fiche en place : la
  pilule de l'en-tête et le bloc disent le même état, et le focus reste sur la commande.
- **Responsive** : la ligne passe à la ligne entre le chemin, les segments et la commande (`flex-wrap`) ; aucune largeur
  fixe, aucun défilement horizontal à 390 px.
- **Aucune couleur, aucun jeton nouveau** ; deux icônes Lucide nouvelles dans la fiche, `Archive` étant déjà celle de la
  pilule.

### 5.83 « Rattacher à un channel », dans le bloc « Rattachements » — `CRM-111` T7.3

*Écrit le 2026-11-03, avant le code (décision 823 ; `docs/SPEC-rattachements.md` §5, §8.1).*

- **La commande vit sous la liste du bloc** (§5.82) : secondaire compacte, icône `Plus` (la commande de création du
  §5.50), libellé « Rattacher à un channel ». Elle est éteinte avec le motif de la fiche quand la base refuse d'écrire
  l'affaire (`cards.ecriture_permise`, §5.59) — le premier droit du geste.
- **Elle se replie en un formulaire dans le flux**, jamais en modale (§5.23) : le formulaire remplace la commande, le
  focus entre dans son champ, `Échap` et « Annuler » le referment en rendant le focus à la commande (§5.25).
- **Un `select` « Channel »**, dont chaque option se lit « Track › Channel » (§5.54), dans l'ordre des tracks puis des
  channels : les channels **non archivés que l'appelant peut modifier** (la base le dit par `channels.ecriture_permise`)
  et auxquels l'affaire **n'est pas déjà rattachée** — un rattachement archivé se rouvre par « Désarchiver », sur sa
  ligne. Il ouvre sur une **option vide**, « Choisissez un channel » : la cible est un choix que personne n'a encore fait
  (l'écart du §5.39 avec le §5.34, pour le même motif), et un rattachement posé par défaut sur le premier channel du tri
  serait une écriture que personne n'a voulue.
- **Aucun channel à offrir** : le formulaire le dit en une phrase — « Aucun autre channel que vous pouvez modifier » — et
  ne porte que « Annuler ».
- **« Rattacher » est primaire et n'est jamais désactivé par l'état du champ** (§5.3 ter) : sans choix, la base refuse
  (`channel_not_found`), et le refus est traduit sous le champ, `role="alert"`, la saisie conservée (§5.7 ter). Les refus
  de `attach_card` ont chacun leur phrase (dictionnaire fermé) : channel absent ou illisible, channel archivé, droits,
  déjà rattachée, workflow sans étape initiale (avec le lien vers l'éditeur de workflows, §5.29 bis), réseau.
- **Le succès ouvre la fiche à l'adresse du nouveau rattachement** (§5.81) : c'est là qu'on le règle — étape,
  responsable, montant. Le fil y porte l'événement « rattachée ».
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.84 « Retirer » un rattachement, et sa confirmation — `CRM-111` T7.4

*Écrit le 2026-11-03, avant le code (décision 823 ; `docs/SPEC-rattachements.md` §4, §5 « Retirer », décision 643).*
Retirer n'est pas archiver : le rattachement **disparaît**, avec son étape, son responsable, son montant, sa prochaine
action et les réponses de son formulaire. Le geste est réservé aux administrateurs de l'espace et refusé sur le dernier
rattachement d'une affaire.

- **« Retirer » vit sur chaque ligne du bloc** (§5.82), après « Archiver » : secondaire compacte, icône `Unlink` de
  Lucide. Comme au §5.3, c'est la commande **qui ouvre la confirmation** : elle n'est pas destructive ; le bouton de la
  confirmation l'est.
- **Éteinte avec un motif** (§5.59), dans deux cas que la base dit ou que la liste établit : l'appelant n'administre pas
  l'espace (la capacité `administration` de l'espace, motif `rights.readonly.administration` du §5.59, rendu une fois en
  tête du bloc) ; l'affaire n'a plus qu'un rattachement (motif propre, « Une affaire garde au moins un rattachement :
  le dernier ne se retire pas. »). Les deux motifs peuvent coexister : chacun dit une cause différente.
- **La confirmation vit dans la ligne, dans le flux**, jamais en modale (§5.13) : le focus y entre, `Échap` et
  « Annuler » la referment en rendant le focus à « Retirer ». Elle **nomme** le rattachement (« Track › Channel ») et la
  **perte** : « Son étape, son responsable, son montant, sa prochaine action et les réponses de son formulaire sont
  perdus. L'affaire reste dans ses autres channels. » Bouton destructif plein « Retirer le rattachement », secondaire
  « Annuler ». Aucune case « je comprends » : la phrase dit la perte, le geste explicite la consent.
- **Le refus se dit dans la confirmation**, `role="alert"`, aux jetons de danger : droits, dernier rattachement, affaire
  illisible, réseau — chacun sa phrase.
- **Le succès** : retirer **un autre** rattachement relit la fiche en place ; retirer **celui de la fiche** ouvre la
  fiche au premier rattachement restant (ordre des tracks puis des channels), puisque l'adresse ne désigne plus rien.
- **Le fil nomme les deux gestes** (§5.11) : `attached` « Rattachée à un channel », icône `FolderInput`, pastille
  `--color-accent-soft` ; `detached` « Rattachement retiré », icône `FolderOutput`, pastille neutre — famille
  « Organisation », qui porte déjà « Dossier changé » (`FolderSync`). *Ajouté à l'écriture du code : la capture a montré
  deux lignes « Événement », le défaut d'INC-207.*
- **Aucune couleur, aucun jeton nouveau** ; trois icônes nouvelles, `Unlink`, `FolderInput`, `FolderOutput`.

### 5.85 La pastille « aussi rattachée à N », sur le board et dans la vue liste — `CRM-111` T7.5

*Écrit le 2026-11-03, avant le code (`docs/SPEC-rattachements.md` §8, décision 823).* Une affaire rattachée à plusieurs
channels paraît dans le board et la liste de chacun ; la pastille dit qu'elle est **aussi ailleurs**, et où.

- **Elle ne compte que les AUTRES rattachements LISIBLES** : ceux d'un channel que l'appelant ne lit pas sont masqués
  par la base, existence comprise (§4 de la spécification), et la pastille n'existe pas quand il n'en reste aucun.
- **Forme : la pastille compacte du sommeil** (§5.3 quinquies) — `rounded-full`, `text-xs`, icône puis texte — aux jetons
  **neutres** de la pilule « partagée » (§5.54, §5.60), `--color-hover` / `--color-text-2` : c'est une information,
  jamais un état ni une alerte. Icône `FolderInput` (l'entrée d'une affaire dans un channel, §5.84 — le même objet),
  texte « +N » ; le nom accessible est la phrase entière, accordée par clé (§10) : « Aussi rattachée à 1 autre channel »,
  « Aussi rattachée à N autres channels ».
- **Son survol, ou son focus clavier, nomme les channels** : la pastille est un `span` focalisable porteur de
  l'**infobulle du §5.58**, titre « Aussi rattachée à », puis une ligne par rattachement « Track › Channel », dans l'ordre
  des tracks puis des channels. *Le §5.58 s'étend d'autant : cinquième élément porteur, la seule pastille qui en porte
  une.* Elle n'est pas un lien : la carte et la ligne mènent déjà à la fiche, dont le bloc « Rattachements » (§5.82) porte
  les liens.
- **Place** : sur la carte du board, avec les pastilles d'étiquettes et de sommeil, après elles ; dans la vue liste, dans
  la cellule « Affaire », `shrink-0` après le titre — la densité d'une ligne ne bouge pas (§5.3 quinquies).
- **Aucune couleur, aucun jeton nouveau** ; `FolderInput` déjà nommée au §5.84.

### 5.86 Réglages ▸ « Champs de l'affaire » — `CRM-112` T3.a

*Écrit le 2026-11-03, avant le code, après relecture intégrale de ce document le même jour.* Ce que l'écran lit, écrit et
refuse est spécifié par `docs/SPEC-champs-communs.md` §3.2, §4, §6 et §7 ; ces règles ne disent que de quoi il a l'air.
**L'écran réemploie les éléments de l'éditeur de formulaire des workflows (§5.15), extraits sans changer leur rendu** : la
ligne d'un champ, son formulaire de déclaration et d'édition, l'éditeur de choix, la confirmation d'archivage. Deux
écrans qui déclarent la même chose — un champ — la déclarent de la même façon (§5.29 bis).

- **L'ENTRÉE « Champs de l'affaire » VIENT APRÈS « Workflows » DANS L'INDEX**, avant « Modèles d'affaires » : un workflow
  porte ses propres champs, l'espace porte ceux de toute affaire, et un modèle remplit les uns et les autres. Elle reste un
  **lien pour tous** : l'écran se consulte (§5.59, §5.61).
- **TITRE `h2` « Champs de l'affaire »**, puis une phrase en 13 px `--color-text-2`, `max-w-[72ch]` : « Ces champs
  paraissent sur toute affaire de l'espace, quel que soit son channel. Une transition peut les exiger. » Largeur de
  l'écran `max-w-[104ch]`, celle des modèles et des étiquettes (§5.71, §5.73).
- **UNE LISTE PLATE, UNE LIGNE PAR CHAMP**, dans l'ordre de `position` : la ligne de champ de l'éditeur (§5.15), telle
  quelle — libellé en `font-medium`, clé en `code`, type en mot, mention « Archivé » (`Archive`) pour un archivé, aide en
  `--color-text-3`, puis « Monter » (`ArrowUp`), « Descendre » (`ArrowDown`), « Modifier » (`Pencil`), « Archiver »
  (`Archive`) ou « Restaurer » (`ArchiveRestore`), noms accessibles nommant le champ. Les commandes d'ordre sont
  désactivées aux extrémités, jamais masquées (§5.15).
- **« Afficher les archivés »**, la case du §5.29 bis, au-dessus de la liste ; rendue même quand aucun champ n'est archivé.
- **« Nouveau champ », primaire, `Plus`**, au-dessus de la liste, et dans l'état vide (§5.51). Il ouvre le formulaire de
  champ de l'éditeur **dans le flux, en tête de la liste**, et la commande et le formulaire s'excluent (§5.23) : clé,
  libellé, type, choix pour une liste, devise pour un montant, aide. **À l'édition, la clé et le type se lisent en phrase**,
  jamais en champ désactivé (§5.15) : la base ne les laisse pas modifier, et le formulaire de l'éditeur le dit déjà ainsi.
  Le formulaire d'édition s'ouvre **sous la ligne** qu'il modifie.
- **ARCHIVER OUVRE LA CONFIRMATION DE L'ÉDITEUR**, sous la ligne, qui nomme le champ et dit l'effet : le champ quitte la
  partie commune de chaque affaire, ses valeurs sont gardées, et « Restaurer » les rend. Son bouton est destructif, comme
  dans l'éditeur. **« Restaurer » n'en demande aucune** : il se défait d'un geste (§5.16).
- **LE REFUS `common_field_in_use` NOMME LES TRANSITIONS ET LE GESTE QUI LE LÈVE** (§5.29 bis), dans la confirmation,
  `role="alert"` : « Ce champ est exigé par des transitions : Cycle commercial standard : Négociation → Signature. Retirez
  ces exigences dans l'éditeur de workflows avant de l'archiver. », suivi du lien **« Ouvrir l'éditeur de workflows »**
  (forme du lien de l'état vide, §5.51). La liste des transitions est une **donnée** — la base l'écrit —, jamais traduite.
  Les modèles d'email s'y ajouteront avec `CRM-112` T5.
- **LES COMMANDES SUIVENT LA CAPACITÉ D'ADMINISTRER L'ESPACE** (§5.59) : refusée par la base, le motif générique
  `rights.readonly.administration` est posé en tête de l'écran, et « Nouveau champ » et chaque commande de ligne sont
  montés, désactivés, lisibles. Pendant la lecture de la capacité, désactivés sans motif ; sur un défaut, offerts.
- **LA CASE « Afficher dans la liste » N'EST PAS RENDUE ICI AVANT `CRM-112` T4** — *écart borné au §7 de la
  spécification* : elle commande une colonne de la vue liste que T4 seul pose, et une case qui ne commande encore rien
  serait la commande morte du §5.10 — la règle que le §5.74 tient pour un canal absent. Elle viendra avec sa colonne.
- **ÉTATS** (§5.8) : squelette au premier chargement seulement, la relecture après une écriture gardant la liste
  (§5.29 tranche 2 c) ; erreur avec « Réessayer » ; vide « Aucun champ de l'affaire dans cet espace. », avec « Nouveau
  champ ». Les issues s'annoncent dans une région vivante polie : « Champ « … » enregistré », « archivé », « restauré ».
- **SOUS `md`**, la ligne se replie — libellé et pilules, puis les commandes —, cibles conservées ; les champs du
  formulaire prennent toute la largeur. `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : tout vient de l'éditeur de workflows (§5.15).

### 5.87 Exiger un champ commun dans l'éditeur de workflows — `CRM-112` T3.b

*Écrit le 2026-11-03, avant le code, après relecture intégrale de ce document le même jour.* Ce que l'éditeur lit, écrit et
refuse est spécifié par `docs/SPEC-champs-communs.md` §5 et §7 ; ces règles ne disent que de quoi il a l'air. **Tout ce que
le §5.15 pose pour le bloc des exigences vaut sans être répété** : une liste par transition, une seule liste de choix,
« Ne plus exiger » et sa confirmation dans le flux, la phrase qui renvoie à la grille, l'aperçu des effets sous le choix.

- **LE CHOIX « Champ » OFFRE LES DEUX SORTES DE CHAMPS, EN DEUX `optgroup` TRADUITS** — « Champs du workflow », puis
  « Champs de l'affaire », le nom de l'écran du §5.86. C'est le « marqués comme tels » de la spécification : le groupe dit
  d'où vient le champ, sans pilule ni couleur dans une liste native (§5.22). Un groupe vide n'est pas rendu. N'y sont
  offerts que les champs **non archivés** et **pas encore exigés** par la transition (§5.21).
- **UNE EXIGENCE COMMUNE EST UNE LIGNE D'EXIGENCE**, dans la forme exacte de celles du workflow — libellé, clé en `code`,
  mot d'origine, « Ne plus exiger » —, **la pilule neutre « Champ de l'affaire » suivant la clé** (§5.6) : la même
  transition peut exiger les deux sortes, et la ligne doit dire laquelle sans attendre qu'on ouvre le choix. *Précisé à
  l'écriture du code* : la pilule qualifie le champ, elle se place donc contre lui, avant le mot d'origine. Les lignes communes
  viennent après celles du workflow, dans l'ordre de la partie commune (`position`).
- **« Ne plus exiger » ouvre la même confirmation** que pour un champ du workflow ; son texte nomme le champ et la
  transition.
- **L'APERÇU DES EFFETS SUIT LE CHAMP CHOISI, COMMUN COMPRIS** (§7 bis.13.4) : « à l'entrée », le nombre d'affaires dont
  un rattachement non archivé est à l'étape de départ et dont la valeur commune est vide — mesuré par la base. Rien n'est
  compté « sur place » : une exigence de transition ne porte sur aucune étape.
- **LE BLOC NE SE TAIT PLUS QUAND LE WORKFLOW N'A AUCUN CHAMP ACTIF** : la phrase qui le disait n'est rendue que si
  l'espace n'a, en plus, aucun champ commun actif. Un workflow sans formulaire peut exiger un champ de l'affaire.
- **Un champ commun archivé n'apparaît jamais comme exigé** : la base refuse d'archiver un champ exigé (§5.86), le cas ne
  peut donc pas naître, et l'écran ne le prévoit pas.
- **LA COMPARAISON DE VERSIONS ET CELLE D'UNE COPIE AVEC SA SOURCE** (§5.15, `CollectionsComparees`) gagnent la collection
  « Champs de l'affaire exigés par une transition », après « Champs exigés par une transition », dans la même forme ; un
  élément se nomme par la clé du champ quand le document la porte, par ses identifiants sinon (§7 ter.14.6).
- **Les commandes suivent la capacité d'administrer l'espace** (§5.59). **Aucune couleur, aucun jeton, aucune icône
  nouvelle.**

### 5.88 La partie commune de la fiche : les champs de l'affaire — `CRM-112` T3.c

*Écrit le 2026-11-03, avant le code, après relecture intégrale de ce document le même jour.* Ce que le bloc lit, écrit et
refuse est spécifié par `docs/SPEC-champs-communs.md` §3.3, §4, §5 et §7 ; ces règles ne disent que de quoi il a l'air.
**Chaque champ est le champ du formulaire d'étape (§5.7, §5.7 bis, §5.7 ter, §5.7 quater), réemployé tel quel** : libellé,
aide, contrôle du type, enregistrement champ par champ et ses quatre états, refus traduit sous le champ.

- **UN BLOC « Champs de l'affaire », JUSTE APRÈS « Rattachements »**, avant la santé de l'affaire (§5.65) : l'en-tête dit ce
  qu'est l'affaire dans ce channel, les rattachements où elle se trouve, et les champs de l'affaire ce qu'on en sait
  **quel que soit le channel** — la même valeur dans tous ses rattachements. Forme des blocs voisins (§5.82) : `section`
  séparée par une bordure haute `--color-border`, titre `h2` en `--text-h3` — le nom de l'écran du §5.86 —, puis une phrase
  en 13 px `--color-text-2` : « Ces informations valent pour l'affaire dans tous ses channels. »
- **LES CHAMPS ACTIFS, DANS L'ORDRE DE LA PARTIE COMMUNE** (`position`). **Aucune mention « Requis à l'étape »** : un champ
  commun n'a pas d'étape (`docs/SPEC-champs-communs.md` §5) ; il n'est exigé que par une transition.
- **UN CHAMP ARCHIVÉ QUI PORTE UNE VALEUR RESTE LISIBLE** sous les champs actifs : sa valeur en lecture seule (§5.7 bis), son
  libellé suivi de la pilule « Archivé » (§5.15). **Un champ archivé vide disparaît** : il n'a rien à dire.
- **LE BLOC N'EST PAS RENDU QUAND IL N'A RIEN À MONTRER** (§5.36) — aucun champ actif, aucun archivé porteur d'une valeur :
  un espace sans champ commun garde la fiche d'avant.
- **UN DÉPLACEMENT REFUSÉ QUI NOMME UN CHAMP COMMUN LE DEMANDE ICI** (§5.7 quater, `docs/SPEC-form-composer.md` §4 ter) :
  liseré `--color-brand`, et la mention du champ de formulaire, « Exigé par le déplacement que vous avez demandé » (*précisé à
  l'écriture du code : le champ est réemployé, sa mention avec lui*). **Le focus va au premier champ nommé du formulaire
  d'étape, et à celui de ce bloc seulement si le formulaire n'en nomme aucun** : un seul focus par demande.
- **LE BLOC SE MET EN PAGE AVANT QU'UNE ARRIVÉE NE SE POSE** — *ajouté le 2026-11-06 par `CRM-112` T8 (décision 856), défaut
  trouvé par la campagne complète, sur le seed qui porte des champs de l'affaire.* Le bloc lit ses champs à part et grandit
  en paraissant : le focus et le défilement du formulaire (§5.7 quater) et de la checklist (§5.7 quinquies), posés avant,
  laissaient le champ demandé hors de la fenêtre. Ils attendent la fin de la lecture du bloc — rendu, vide ou en erreur —,
  comme ils attendent celle de la capacité (§5.59). Aucune forme ne change.
- **LE BANDEAU DE REFUS DU BOARD NOMME LE CHAMP COMMUN PAR SON LIBELLÉ**, comme un champ du workflow ; une clé que rien ne
  nomme s'écrit telle quelle (§5.62). Le lien « Compléter la fiche » emporte les deux sortes de clés.
- **LES ÉCRITURES SUIVENT LA CAPACITÉ D'ÉCRIRE L'AFFAIRE** (§5.59) : refusée par la base, chaque contrôle est inactif, sa
  valeur lisible, et cite le motif de la fiche.
- **ÉTATS** (§5.8) : squelette de deux lignes pendant la lecture ; erreur avec « Réessayer », dans le bloc — la fiche reste
  utilisable sans lui.
- **SOUS `md`**, les champs prennent toute la largeur, comme ceux du formulaire. **Aucune couleur, aucun jeton, aucune
  icône nouvelle.**

### 5.89 Une valeur commune dans le fil — `CRM-112` T3.d

*Écrit le 2026-11-03, avant le code.* `docs/SPEC-champs-communs.md` §7 dit ce que la base écrit ; ces règles ne disent que
de quoi la ligne a l'air. **C'est la ligne « Champ renseigné » du §5.11**, même icône (`PencilLine`), même pastille, même
famille « Champs » : une valeur commune changée est un champ renseigné.
- **Le détail nomme le champ par son libellé, suivi de « — champ de l'affaire »** (une clé, jamais une concaténation, §10) :
  la même ligne paraît sur la fiche de chaque rattachement, et sans cette mention on chercherait la question dans le
  formulaire de l'étape. Un champ que la fiche ne sait plus nommer laisse la ligne sans détail, comme pour un champ du
  workflow (§5.11 : le fil n'invente jamais un nom).
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.90 Les mails préparés : l'entrée de l'inbox, la relecture, l'encadré de la fiche — `CRM-128` T4

*Écrit le 2026-11-03, avant le code, après relecture intégrale de ce document le même jour (décision 829).* Ce que les
écrans lisent, envoient et refusent est spécifié par `docs/SPEC-mails-prepares.md` §3 et §6 ; ces règles ne disent que de
quoi ils ont l'air. Un mail préparé est un email que l'assistant a rédigé et qui **n'est pas parti** : tout l'écran sert à
ce qu'on ne le croie jamais envoyé.

- **UNE ENTRÉE DE TÊTE « Mails préparés », AVANT « Non classés »**, dans le premier panneau de l'inbox (§5.4) : le patron
  `BoutonDossier`, son compte en `--color-text-3` et la pastille du §5.43 — `--color-brand` à texte `--color-white` — qui
  porte le même nombre, puisque tout mail préparé attend un geste. Icône Lucide **`MailCheck`**, qui ne sert aucun autre
  objet (§9) : elle dit un email qui attend une validation. **L'entrée n'est rendue que si la personne a au moins un mail
  préparé en attente** (§5.36) ; pendant la lecture et sur son échec, elle est absente, jamais devinée (§5.31). Le nom
  accessible dit le compte entier : « Mails préparés : 2 en attente de relecture ».
- **LA LISTE** (deuxième panneau) : la liste plate du §5.18, une ligne par mail préparé, **du plus ancien au plus
  récent** — c'est une file de travail, et le premier arrivé attend depuis le plus longtemps (l'écart assumé avec le
  §5.43). Une ligne porte, dans cet ordre : les destinataires, l'objet en `font-medium` (qui se replie, §5.46), le titre de
  l'affaire en 13 px `--color-text-2`, puis la **pilule neutre « Préparé par l'assistant »**, icône `Sparkles` — ce que le
  produit propose de lui-même (§5.4 ter, §5.52) — ou « Préparé dans le CRM » pour l'autre origine, et la date en donnée
  technique (§2). La ligne retenue porte `aria-current` (§5.4). Liste vide après un geste : « Aucun mail préparé en
  attente. », sans action (§5.16).
- **LA RELECTURE** (troisième panneau) : en tête, un bandeau `role="note"` en `--color-accent-soft` /
  `--color-accent-on-soft`, icône `TriangleAlert` — une consigne, pas une erreur (§5.79) — : « Ce mail n'est pas envoyé.
  Relisez-le, modifiez-le si besoin, puis envoyez-le. » ; puis le titre de l'affaire en lien vers sa fiche (§5.4) ; puis
  **le formulaire d'envoi habituel** (§5.4 sexies, `FormulaireEnvoi`), **ouvert d'emblée et prérempli** — identité,
  destinataires, objet, corps, réponse — : c'est le même formulaire, pas un second (§19.6 de `docs/SPEC-mail-subsystem.md`).
  - **Il gagne un champ « Copie » quand le mail préparé en porte une**, sous « Destinataires », du gabarit du §5.7 : le
    formulaire n'en a pas d'ordinaire (§5.4 sexies), mais taire une copie que l'assistant a prévue enverrait autre chose que
    ce qui a été préparé. Une copie cachée prévue ouvre d'emblée le champ « Cci ».
  - **L'identité est celle que le mail préparé propose** si elle est encore parmi les siennes ; sinon la présélection du
    §5.4 sexies, et le sélecteur le montre.
  - **« Mettre en file » reste le bouton primaire** et passe par la même mise en file ; **« Écarter » est un bouton
    secondaire**, icône `Trash2`, posé après lui — le geste qui retire vient après celui qui engage (§5.52). *Précisé à
    l'écriture du code : « Annuler » n'est pas rendu, la relecture se quitte par la liste ; sous `lg`, le retour dit
    « Retour aux mails préparés ».* Il ouvre une
    confirmation dans le flux, sous les boutons (§5.13) : « Écarter ce mail préparé ? Il ne sera jamais envoyé. », bouton
    destructif « Écarter le mail », « Annuler » ; le focus y entre et revient à « Écarter » à l'annulation.
  - **Pendant un geste, toutes les commandes du formulaire sont inactives** (§5.52) ; le bouton appuyé porte `aria-busy` et
    dit « Mise en file… » ou « Écart… ».
  - **Les issues** : envoyé, la ligne quitte la liste, la relecture se referme sur l'état « absence de sélection » (§5.4), et
    la région vivante dit « Message mis en file d'envoi » — jamais « envoyé » : le worker n'a pas encore parlé (§5.4
    sexies) ; écarté, de même, « Mail préparé écarté ». Le focus va à l'entrée « Mails préparés » si elle reste, sinon au
    titre du panneau de la liste (§5.13 : jamais sur un élément qui disparaît).
  - **Un refus** se dit sous les boutons, `role="alert"`, la saisie conservée (§5.7 ter), par le dictionnaire de l'envoi,
    plus deux phrases : « Ce mail préparé n'est plus en attente : il a été envoyé ou écarté. » (`draft_not_pending`, et
    `draft_not_found`, que l'écran ne distingue pas) ; la liste est relue.
  - **Les commandes suivent la capacité d'écrire l'affaire** (§5.59) : refusée, le formulaire est rendu inactif avec le
    motif de la fiche, et « Écarter » reste offert — écarter son propre brouillon n'écrit rien sur l'affaire.
- **L'ADRESSE `/<slug-de-l'espace>/inbox?brouillon=<id>`** (`CRM-161` ; l'ancienne `/inbox?brouillon=<id>` est redirigée vers l'espace du mail) ouvre directement la relecture — c'est le lien que l'assistant donne (`CRM-161` T4 : le connecteur le rend préfixé du slug). Le paramètre
  se lit au montage et se retire aussitôt, comme `message` (§15 de `docs/SPEC-recherche.md`) ; sous 1024 px, on arrive sur
  la relecture, pas sur les dossiers. Un mail introuvable, écarté, envoyé ou à autrui rend, dans le troisième panneau,
  l'état vide « Ce mail préparé n'est plus en attente. » avec, s'il en reste, l'entrée qui mène aux autres : rien ne
  distingue l'absent de l'interdit (§5.33).
- **SUR LA FICHE DE L'AFFAIRE, UN ENCADRÉ PAR MAIL PRÉPARÉ EN ATTENTE DE LA PERSONNE**, juste au-dessus du formulaire
  d'envoi de la fiche : la carte discrète du §5.4 ter — `--color-surface`, `--radius-sm`, bordure `--color-border`, 12 px —,
  l'icône `MailCheck` puis « Mail préparé, à relire » en `font-medium`, les destinataires et l'objet en 13 px
  `--color-text-2`, et le **lien « Relire et envoyer »** vers `/inbox?brouillon=<id>` — un lien, il change d'adresse
  (§12.1), en forme de bouton secondaire compact pour tenir la cible (§5.57). Aucun mail préparé : rien n'est rendu
  (§5.36). La lecture en échec ne rend rien non plus : la fiche reste entière, et l'inbox porte l'entrée.
- **L'ONGLET « Connecteur MCP »** (§5.56) : la phrase de portée de « Messagerie » devient « Lecture des fils ; préparer un
  email compte comme « ajouter », l'envoi se fait toujours dans le CRM ». Aucune autre forme ne change.
- **SOUS `lg`**, la pile du §5.4 : entrée → liste → relecture, « Retour » à chaque étage ; sous `md`, les boutons du
  formulaire passent à la ligne, cibles conservées. `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `MailCheck`**, qui ne sert aucun autre objet (§9).

### 5.91 Les champs de l'affaire en colonnes de la vue liste — `CRM-112` T4.a

*Écrit le 2026-11-03, avant le code, après relecture intégrale de ce document le même jour.* Ce que l'écran lit est
spécifié par `docs/SPEC-champs-communs.md` §8 ; ces règles ne disent que de quoi il a l'air.

**Dans Réglages ▸ « Champs de l'affaire » (§5.86).**
- **LE FORMULAIRE D'UN CHAMP GAGNE LA CASE « Afficher dans la liste des affaires »**, après l'aide : case native de 24 px
  sur une ligne de `--size-target` (§5.7 bis), et dessous, en 13 px `--color-text-2`, « Le champ devient une colonne de la
  vue liste de chaque channel. » Elle s'écrit avec le champ, à « Enregistrer » (§5.34 : une seule commande).
- **Les types personne, contact et fichier ne s'affichent pas en colonne** : leur valeur est un identifiant que la liste ne
  sait pas nommer sans une lecture par ligne. La case est alors rendue désactivée, lisible, et sa phrase dit pourquoi :
  « Ce type de champ ne s'affiche pas en colonne. » — un état de la saisie, jamais un droit (§5.50).
- **La ligne d'un champ listé porte la pilule neutre « Dans la liste »** (§5.6) après son type : on lit sans ouvrir le
  formulaire quels champs la liste montre.

**Dans la vue liste (§5.9).**
- **UNE COLONNE PAR CHAMP LISTÉ ET ACTIF, APRÈS LES COLONNES NATIVES**, dans l'ordre de la partie commune (`position`). Son
  en-tête est le libellé du champ (une donnée, §10), non triable : le tri reste la liste close du §5.9.
- **LA CELLULE TIENT UNE LIGNE** (§5.9), en ellipse, la valeur entière dans `title`. La valeur se lit comme dans la fiche
  (§5.7 bis) : un texte tel quel ; un choix par son libellé ; plusieurs choix séparés par une virgule ; une case par
  « Oui » ou « Non » ; un nombre, un montant, une date en donnée technique alignée à droite — **un montant dans le format
  de la colonne « Montant » de la même liste** (*précisé en regardant la capture* : écrit d'abord « 1 500,00 EUR », il se
  lisait autrement que « 15 500 € » deux colonnes plus loin). **Une valeur absente laisse la cellule vide** (§5.9).
- **Aucun champ listé : aucune colonne**, et le tableau est celui d'avant. Les colonnes ne s'enregistrent sur aucun
  appareil : c'est une donnée de l'espace, posée par l'administrateur (`CLAUDE.md` §11).
- **Le tableau défile dans son conteneur** (§12.6) ; la page ne défile jamais de côté (§7).
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.92 Filtrer la vue liste sur les champs de l'affaire — `CRM-112` T4.b

*Écrit le 2026-11-03, avant le code (`docs/JOURNAL.md` décision 831), après relecture intégrale de ce document le même
jour.* Ce que le filtre envoie et compte est spécifié par `docs/SPEC-champs-communs.md` §8 (précision T4.b) ; ces règles
ne disent que de quoi il a l'air.

- **UN BOUTON « Champs de l'affaire » REJOINT LA BARRE DE FILTRES** (§5.9), après « Étiquette » : secondaire, icône
  `SlidersHorizontal` de Lucide avant le libellé, `aria-expanded` et `aria-controls`. Quand des filtres de champ sont
  actifs, leur nombre suit le libellé — « Champs de l'affaire (2) » — : on sait sans ouvrir qu'un filtre restreint la
  liste. Il n'est rendu que si l'espace a un champ filtrable, ou qu'un filtre posé par l'adresse doit pouvoir se retirer
  (la règle du filtre « Étiquette », §5.73).
- **IL DÉPLIE UN PANNEAU DANS LE FLUX, SOUS LA BARRE**, jamais une modale ni un menu flottant : la liste reste visible
  sous lui, et le panneau tient autant de champs qu'il le faut. Carte `--color-surface`, bordure `--color-border`,
  `rounded-md`, marge interne `--space-4`. Une grille `repeat(auto-fill, minmax(16rem, 1fr))`, une colonne à 390 px.
  « Échap » le replie et rend le focus au bouton.
- **UN `fieldset` PAR CHAMP**, dans l'ordre de la partie commune, sa `legend` le libellé du champ (13 px
  `--color-text-2`, comme un libellé du §5.7) ; le contrôle selon le type :
  - texte, texte long, email, téléphone, adresse web : un champ « contient » ;
  - choix et choix multiple : les choix en cases de 24 px (§5.7 bis), un par ligne — « est l'un des choix cochés » ou
    « contient l'un des choix cochés » en aide 13 px `--color-text-2` sous la légende ;
  - nombre et montant : deux champs côte à côte, « De » et « À », chacun facultatif ;
  - date, date et heure : deux champs date, « Du » et « Au », chacun facultatif ;
  - case : un `select` « Indifférent », « Oui », « Non », « Vide ».
- **UNE PHRASE AVANT LES COMMANDES DIT CE QUE CES FILTRES NE TOUCHENT PAS** — « L'export CSV et les vues sauvegardées ne
  retiennent pas encore ces filtres. » —, 13 px `--color-text-2`. *Précisé au code* : « Exporter en CSV » passe par les
  clés fermées d'une vue (`export_cards`), comme les vues elles-mêmes ; exporter moins de filtres que l'écran n'en montre
  sans le dire tromperait. Tranche T4.d, à arbitrer. *Arbitrée le 2026-11-04 (décision 837)* : les vues et l'export
  retiennent ces filtres ; **la phrase est retirée avec T4.d.2**, et rien ne la remplace — le panneau n'a plus de limite à
  dire. Une vue choisie qui porte des filtres de champ les applique ; « Filtres modifiés depuis la vue » paraît dès qu'ils
  s'en écartent, comme pour les autres filtres (§5.75).
- *`CRM-112` T4.c, écrit le 2026-11-04 avant le code* : **une personne, un contact, un fichier** rejoignent le panneau.
  Personne : un `select` « Toutes les personnes », puis les membres de l'espace par nom ; contact : un `select` « Tous les
  contacts », puis les contacts du carnet, chacun avec son organisation — les listes et libellés du formulaire de la fiche
  (§5.7) ; fichier : un `select` « Indifférent », « Renseigné », « Vide ». La phrase « Les types personne, contact et
  fichier n'y paraissent pas encore » cesse d'être vraie : tous les types se filtrent.
- **« Appliquer » (primaire) et « Fermer » (discret) terminent le panneau** : rien ne filtre avant « Appliquer », comme
  la recherche attend sa validation. « Appliquer » ramène à la page 1 ; le panneau reste
  ouvert, pour corriger. Une borne illisible ne part pas : le champ dit « Saisissez un nombre. » sous lui, en `--color-danger`
  avec `aria-invalid` (§5.7), et rien n'est appliqué. *Précisé au code* : une date se saisit par un champ date natif, qui
  ne rend jamais une valeur illisible — la phrase « Saisissez une date. » n'a pas lieu d'être.
- **« Effacer les filtres » les retire avec les autres** (`docs/SPEC-cards.md` §16.12.5) ; il paraît dès qu'un filtre de champ est actif.
  L'état vide « Aucune affaire ne correspond à ce filtre » porte le même geste (§5.8).
- **Les types personne, contact et fichier n'y paraissent pas encore** (tranche T4.c), et aucune phrase ne l'annonce :
  un contrôle absent ne promet rien.
- **Aucune couleur, aucun jeton nouveau** ; une icône nouvelle, `SlidersHorizontal`, réservée à ce bouton.

### 5.93 « Tester la connexion » sur les comptes entrants et les identités sortantes — `CRM-127` T4

*Écrit le 2026-11-05, avant le code, après relecture intégrale de ce document le même jour.* Ce que la commande envoie, ce
que la fonction edge rend et ce que l'écran en dit est spécifié par `docs/SPEC-mail-subsystem.md` §23.4 et §23.5 ; ces
règles ne disent que de quoi elle a l'air. *La spécification réservait le §5.81 à cette tranche ; `CRM-111` T7.1 l'a pris
depuis.* **Tout ce que les §5.34 et §5.35 posent vaut sans être répété** — liste plate, pilule d'état, commandes de ligne qui
suivent la capacité d'écrire la boîte ou l'identité (§5.59).

- **UNE COMMANDE PAR LIGNE, « Tester la connexion », AVANT « Configurer »** : bouton discret compact (§5.5), icône Lucide
  **`PlugZap`**, qui ne sert aucun autre objet (§9) — `Plug` dit le connecteur MCP (§5.57), un autre objet. Son nom accessible
  nomme la ligne : « Tester la connexion de {boîte} », « Tester la connexion de {adresse} ». Le geste qui vérifie vient
  avant celui qui modifie (§5.28). Elle reprend les propriétés de « Configurer » sur la même ligne : désactivée avec le même
  motif quand la base refuse d'écrire la ligne (§5.59), puisque le droit de tester est celui d'écrire.
- **PENDANT LE VOL, LA COMMANDE EST DÉSACTIVÉE ET DIT « Test en cours… »**, `aria-busy` ; les autres lignes restent
  utilisables, et chacune peut avoir son test en vol. **Le focus revient à la commande quand elle se réactive**, au rendu
  suivant (§5.52 : un élément désactivé ne garde pas le focus) ; aucune temporisation (`CLAUDE.md` §18).
- **AU RETOUR, LA LISTE EST RELUE SANS SQUELETTE** (§5.29 tranche 2 c) : la pilule montre ce que le service a écrit en base,
  jamais une valeur déduite de la réponse (§23.5). La ligne ne se démonte pas, si bien que son verdict et sa commande
  survivent à la relecture.
- **LE VERDICT S'ÉCRIT SOUS LA LIGNE**, dans l'élément de liste, une région `role="status"` en 13 px, et il y reste jusqu'au
  test suivant de cette ligne :
  - « Connexion réussie. » en `--color-success-on-soft` ;
  - « Échec : {incident} », l'incident tiré du dictionnaire fermé des six codes (§5.14, `admin.mail.incident.*`), « Échec :
    cause non reconnue » pour un code inconnu — jamais le code brut —, et **chaque refus** (`429`, `404`, `409`, `401`, `502`
    ou réseau) avec sa phrase du §23.5 : tous en `--color-danger-on-soft` sur `--color-danger-soft`, `--radius-sm`,
    rembourrage 8 px / 12 px, la forme du refus d'un formulaire (§5.34). Un refus est dit au même endroit qu'un verdict :
    c'est la réponse au même geste.
- **UNE LIGNE EN ERREUR NOMME SON INCIDENT À CÔTÉ DE LA PILULE « En erreur »**, en 13 px `--color-text-2`, par le même
  dictionnaire ; un code inconnu donne « cause non reconnue ». C'est la donnée de la ligne (`last_error`), présente au
  chargement comme après un test : sans elle, l'écran disait qu'une boîte échoue sans dire pourquoi. Une ligne qui n'est pas
  en erreur ne porte aucun incident.
- **`pending` SE LIT « Non testée »** sur les deux écrans, pilule neutre inchangée (§5.34). « En attente » se lisait comme une
  relève en suspens. L'écran d'état (§5.14) n'affiche pas `status` et n'est pas touché ; sa « Dernière relève réussie »
  montre désormais une date, que la relève écrit (§23.2).
- **SOUS `md`**, la ligne se replie (§5.34) et ses deux commandes passent ensemble à la ligne suivante, cibles conservées ;
  le verdict prend toute la largeur de la ligne. `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **LES DEUX COMMANDES FORMENT UN GROUPE, ET LA LISTE PASSE À `120ch`** — *défaut trouvé en regardant la capture à 1440 px*
  (`CLAUDE.md` §16, 2026-11-05). Posées côte à côte sans groupe, « Tester la connexion » restait sur la ligne et
  « Configurer » passait seule à la suivante : deux lignes voisines n'avaient plus la même hauteur, le défaut que le
  §5.34 avait déjà payé. Le groupe se replie d'un seul tenant ; la borne des deux écrans passe de `104ch` à `120ch`, pour
  que la ligne d'une boîte tienne à 1440 px avec ses deux commandes. *Révise la borne du §5.34 et du §5.35.*
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `PlugZap`.**

### 5.94 Classer un mail : le sélecteur d'affaire cherchable et « Expéditeur connu » — `CRM-137`

*Écrit le 2026-11-10, avant le code, après relecture intégrale de ce document le même jour (décisions 877, 891 et 893).* Ce
que la liste lit et ce que le geste envoie est spécifié par `docs/SPEC-mail-subsystem.md` §26 ; ces règles ne disent que de
quoi il a l'air. **Il remplace le `<select>` du formulaire de classement** (§5.4) : tout le reste du pied du message — la
suggestion au-dessus (§5.4 ter), « Classer » et « Annuler », les refus — est inchangé.

- **L'ÉCART AU §5.22 EST MOTIVÉ, ET IL EST MESURÉ.** Le §5.22 garde le `select` natif tant que le nombre d'options n'est pas
  mesuré. Ici il l'est : des centaines d'affaires sur un espace réel, et le responsable les fait défiler à chaque mail
  (décision 877). Le patron est donc **la `combobox` de la palette** (§5.46), déjà employée par « Ajouter une affaire » de la
  matrice des temps (§5.54) : deux sélecteurs qui cherchent une affaire la cherchent de la même façon.
- **DANS L'ORDRE DU FORMULAIRE** : la case « Expéditeur connu », puis le champ, puis la liste, puis le choix retenu, puis les
  boutons. La case qualifie la liste, et ce qui qualifie se lit avant (§5.48 bis).
- **LA CASE « Expéditeur connu »** est la case native de 24 px sur une ligne de `--size-target`, son libellé pour cible
  étendue (§5.7 bis), accent `--color-brand`. Elle est **cochée à chaque ouverture** du formulaire ; son état n'est gardé
  nulle part (`CLAUDE.md` §11). Dessous, en 13 px `--color-text-2`, reliée par `aria-describedby` : « Seulement les affaires
  dont un contact porte l'adresse {adresse} ». L'adresse est une donnée technique, en `code` (§2). Une case et non deux
  liens : c'est un raffinement binaire de la liste, pas une seconde vue (§5.36).
- **LE CHAMP** est un `input type="search"` du §5.7, avec un **libellé visible**, « Rechercher une affaire ». C'est l'écart
  avec la palette, dont le libellé est masqué : ici le champ vit dans un formulaire, et le §5.22 veut un libellé visible. Il
  porte l'icône `Search` en `aria-hidden`, celle de la palette, pour le même geste (§9). Il prend le focus à l'ouverture
  du formulaire, à la place du `select` (§5.13).
- **LE FOCUS NE QUITTE PAS LE CHAMP** (§5.46) : `role="combobox"`, `aria-expanded`, `aria-controls` vers la liste, et
  `aria-activedescendant` sur l'option active. Les flèches déplacent l'option active, et `Entrée` **choisit** l'option active
  sans envoyer : envoyer reste le geste de « Classer », que `Entrée` ne déclenche pas tant qu'une option est active.
  `Échap`, depuis le champ, referme le formulaire comme « Annuler » et rend le focus à « Classer dans une affaire ».
- **LA LISTE** est une `listbox` toujours dépliée sous le champ, et non un menu flottant : c'est le contenu du formulaire, et
  rien ne doit la recouvrir. Elle est bornée à `20rem` de haut et défile en elle-même ; la page ne défile pas.
  - **Une option** est une ligne de la liste plate du §5.18, de hauteur au moins `--size-target`. Elle porte le titre de
    l'affaire en `font-medium`, qui se replie et n'est jamais en ellipse (§5.46 : il nomme l'objet), puis le chemin « Track ›
    Channel » en 13 px `--color-text-2`.
  - **Case décochée**, une affaire dont l'expéditeur est un contact porte la pilule neutre « Expéditeur connu » (§5.6, point
    de tête), dont le nom accessible est « L'expéditeur est un contact de cette affaire ». Case cochée, toutes le sont, et la
    pilule serait du bruit (§5.35).
  - **L'option active** a le fond `--color-brand-soft` et le liseré gauche de 3 px `--color-brand` de la palette (§5.46). Le
    survol est en `--color-hover`. **L'option choisie** porte `aria-selected="true"` et l'icône `Check` (16 px,
    `--color-brand`) en fin de ligne, en plus de sa teinte : le choix ne repose pas sur la couleur (§1).
  - **Un clic choisit**, et le focus reste dans le champ.
- **LE CHOIX RETENU SE LIT SOUS LA LISTE**, en 13 px : « Affaire choisie : {titre} — {chemin} », dans une région
  `role="status"`. Il reste écrit si une frappe fait sortir l'affaire de la liste : c'est elle que « Classer » enverra, et
  l'écran le dit. Sans choix, la ligne n'est pas rendue.
- **« Classer » est désactivé tant qu'aucune affaire n'est choisie** : un état de la saisie, jamais un droit (§5.50).
- **LES ÉTATS** (§5.8) :
  - au premier chargement, un squelette de trois lignes ;
  - pendant une relecture, la liste précédente reste rendue sous `aria-busy`, sans clignoter (§5.46) ;
  - une erreur dit « La liste des affaires n'a pas pu être lue. », en `role="alert"`, avec « Réessayer » ;
  - la troncature est écrite sous la liste, en 13 px `--color-text-3`, quand la base rend une affaire de plus que celles
    montrées : « Les 50 premières affaires : affinez la recherche. » (§5.43).
- **LES VIDES SONT DEUX, ET LE PREMIER PORTE SON ACTION** (§5.3 quinquies : un vide dû à un filtre offre le geste qui le
  lève) :
  - case cochée, aucun terme : « {adresse} n'est le contact d'aucune affaire. », suivi du bouton secondaire compact « Voir
    toutes les affaires », qui décoche la case et rend le focus au champ ;
  - avec un terme : « Aucune affaire ne correspond à « {terme} » », et, case cochée, le même bouton, libellé « Chercher dans
    toutes les affaires ».
  - Case décochée, sans terme ni affaire : « Aucune affaire ne peut recevoir ce message. », sans action. Il n'y a rien à
    élargir (§5.16).
- **LES ANNONCES** : le compte de la liste est annoncé dans une région polie après chaque relecture, par clé (« 3
  affaires », §10), mais pas à chaque frappe intermédiaire : seulement quand la lecture répond.
- **SOUS `md`**, le formulaire prend toute la largeur du panneau de lecture, et les boutons passent à la ligne, cibles
  conservées. `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `Check`**, qui ne sert aucun autre objet (§9) : elle
  marque l'option choisie. `Search` vient de la palette (§5.46), pour le même geste.

### 5.95 La pièce non analysée : sa raison, « Télécharger quand même » et son avertissement — `CRM-143` T4

*Écrit le 2026-11-10 avec le code, après relecture intégrale de ce document le même jour (décisions 889 et 892).* Ce que la
base lit, enregistre et refuse est spécifié par `docs/SPEC-pieces-jointes.md` §17.3 et §17.4 ; ces règles ne disent que
de quoi l'écran a l'air. **Elles révisent le §5.4 pour la seule pièce NON ANALYSÉE** — `skipped` faute d'antivirus, ou
`pending` depuis plus de quinze minutes : « une pièce non saine n'a pas de lien » reste vrai pour une pièce infectée, en
cours d'analyse ou trop volumineuse. La ligne d'une pièce est celle du §5.80, partagée par l'inbox et le fil de l'affaire.

- **SA RAISON EN TOUTES LETTRES**, à la place du statut, en 13 px `--color-text-3` : « non analysée : antivirus
  indisponible », « non analysée : analyse en attente », ou « non analysée : trop volumineuse, non conservée ». Cette
  dernière **n'a aucune commande** : elle n'a jamais été conservée, il n'y a rien à télécharger (§5.21). Un statut inconnu,
  ou un `skipped` sans raison, garde « statut d'analyse inconnu », sans commande : le repli ne glisse jamais du côté
  permissif.
- **« Télécharger quand même »**, bouton discret compact, icône Lucide **`ShieldQuestion`** — une sûreté inconnue —, qui ne
  sert aucun autre objet (§9). *Précision de la spécification* : le §17.4 nommait `ShieldAlert`, que l'état de refus du
  §5.8 emploie déjà (`EtatRefus`) ; le §9 interdit qu'une icône serve deux objets. Nom accessible « Télécharger quand même
  {nom} », `aria-expanded`, `aria-controls`. **Aucun « Aperçu »** : l'aperçu reste réservé aux pièces saines (§17.1).
- **L'AVERTISSEMENT S'OUVRE SOUS LA LIGNE, DANS LE FLUX**, jamais en modale (§5.13) — la place du panneau d'aperçu du §5.80.
  `role="group"` nommé « Avertissement : {nom} n'a pas été analysé », `--color-accent-soft` / `--color-accent-on-soft`,
  `--radius-lg`, rembourrage 12 px, icône `TriangleAlert` décorative : une consigne, pas une erreur (§5.79, §5.90). La
  phrase : « Ce fichier n'a pas été analysé par l'antivirus : il peut contenir un logiciel malveillant. Ne l'ouvrez que si
  vous connaissez l'expéditeur et attendiez ce fichier. » Puis « Je comprends le risque, télécharger » (primaire compact) et
  « Annuler » (secondaire compact).
  - **La commande reste montée et porte `aria-expanded`** (§5.43, §5.80) : le focus lui revient sans différé. **Le focus
    entre sur « Je comprends le risque, télécharger »**, qui cite la phrase du risque par `aria-describedby` : le lecteur
    d'écran l'entend avant d'accepter. `Échap` et « Annuler » referment et rendent le focus à la commande.
  - **« Je comprends le risque, télécharger » n'est pas destructif** : accepter un risque n'efface rien (§1, §6). Pendant
    l'envoi, les deux boutons sont désactivés et le bouton appuyé dit « Téléchargement… », `aria-busy`.
  - **La confirmation est écrite par la base AVANT le téléchargement** (`acknowledge_unscanned_attachment`), puis le
    fichier se télécharge par l'adresse signée, sous la session : la règle du stockage lit la confirmation (`CLAUDE.md`
    §10). Une pièce devenue saine entre-temps se télécharge, sans refus.
  - **Un refus se dit dans l'avertissement**, `role="alert"`, `--color-danger-soft` / `--color-danger-on-soft`, par un
    dictionnaire fermé — pièce introuvable, infectée, en cours d'analyse, non conservée, réseau, inconnu —, l'avertissement
    restant ouvert ; le focus revient au bouton une fois réactivé (§5.63).
- **UNE PIÈCE DÉJÀ CONFIRMÉE PAR LA PERSONNE** n'en demande plus : sa ligne porte « Télécharger » (`Download`), et la mention
  « non analysée : … » **reste** — confirmer n'analyse rien. La confirmation est celle d'**une** personne : une collègue voit
  toujours « Télécharger quand même ».
- **Une pièce infectée garde sa forme** (§5.4) : son statut en toutes lettres, aucune commande.
- **SOUS `md`**, les commandes passent sous le nom, cibles conservées, et l'avertissement prend la largeur de sa colonne ;
  `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `ShieldQuestion`.**

### 5.96 « Seulement moi » dans l'inbox — `CRM-139`

*Écrit le 2026-11-10, avant le code. Lecture ciblée du document, décidée par le responsable (décision 901) : §1 à §4, §6 à
§12, §5.3 quinquies et septies, §5.4 à §5.4 quinquies, §5.7 bis, §5.8 et §5.36. Ce que la case filtre et compte est
spécifié par `docs/SPEC-mail-subsystem.md` §27 ; ces règles ne disent que de quoi elle a l'air.*

- **UNE CASE À COCHER, PAS DEUX LIENS.** C'est le critère du §5.36. « Seulement moi » est un raffinement binaire de la
  vue courante, pas une seconde vue nommée. C'est le patron de la bascule de sommeil (§5.3 septies) : la case native de
  24 px, sur une ligne de `--size-target`, son libellé pour cible étendue (§5.7 bis), accent `--color-brand`.
- **ELLE VIT DANS L'EN-TÊTE DU PANNEAU DES DOSSIERS**, à droite du titre « Dossiers ». Elle qualifie l'arborescence et
  la liste à la fois, et ce qui qualifie se lit avant. Elle **reste rendue** sur une arborescence ou une liste vide, car
  elle est la cause possible du vide (§5.3 quinquies). Sous 1024 px, l'inbox est une pile (§5.4) : la case vit dans le
  panneau des dossiers, et la liste vide sous le filtre porte sa propre action (ci-dessous).
- **SON ÉTAT VIT DANS L'ADRESSE**, sous la clé `courrier` (valeur `tous`, le défaut jamais écrit), comme la clé
  `sommeil` (§5.3 septies). Le mode vaut pour tous les dossiers de l'écran.
- **SANS IDENTITÉ PERSONNELLE, LA CASE EST DÉCOCHÉE ET DÉSACTIVÉE, ET ELLE DIT POURQUOI** (§8 : un état désactivé
  explique pourquoi l'action est indisponible). Sous l'en-tête, en 13 px `--color-text-2`, reliée par
  `aria-describedby` : « Aucune adresse d'expédition personnelle : tous les mails sont affichés. », puis le lien
  « Ajouter une adresse d'expédition », vers Réglages ▸ Identités sortantes. Un lien, parce qu'il change d'adresse
  (§12.1). La case désactivée garde son libellé lisible, au contraste du §8 : c'est l'état qui informe.
- **SI LA LECTURE DES IDENTITÉS ÉCHOUE**, même place et même forme : « Vos adresses d'expédition n'ont pas pu être lues :
  tous les mails sont affichés. », suivi d'un bouton discret compact « Réessayer » (§5.8). Ce n'est pas une alerte : le
  produit reste utilisable, il montre tout.
- **PENDANT CETTE LECTURE**, la case est rendue désactivée et cochée, sans texte, et l'arborescence et la liste montrent
  leurs squelettes (§5.8). Rien ne clignote d'un état à l'autre.
- **UNE LISTE VIDE SOUS LE FILTRE PORTE SON ACTION** (§5.3 quinquies, §5.8) : l'état vide du §5.4 avec le titre « Aucun
  message de ce dossier ne vous concerne » et l'action secondaire compacte « Afficher tout le courrier », qui décoche la
  case. L'action n'est pas répétée ailleurs dans la liste. Quand le vide vient du sommeil, c'est l'état vide du sommeil
  qui s'affiche, comme avant : le sommeil juge les fils que le filtre a laissés.
- **L'ARBORESCENCE NE CHANGE PAS DE FORME** : ses nombres et ses pastilles de non-lus comptent ce que la case laisse
  (§5.4 quinquies), et elle ne porte aucune mention de plus. La case est à côté, et elle dit déjà ce qui est compté.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.** La case n'a pas d'icône : `User` désignerait le profil, et une
  icône qui sert deux objets contredit le §9.
- *Révisé le 2026-11-21 par `CRM-160` (`docs/SPEC-mail-subsystem.md` §27.7 ; lecture ciblée décidée par le responsable,
  décision 961 : §1 à §4, §5.4, §5.8, §5.96, §6 à §11).* **Le corps de l'état vide** dit aussi la règle des réponses reçues
  dans une affaire : « Seuls sont affichés les messages adressés à vos adresses d'expédition ou envoyés par elles, et les
  réponses reçues dans une affaire dont vous êtes responsable ou où vous avez écrit. » Il ne change que de texte : même
  place, même forme, et aucune couleur, aucun jeton ni aucune icône nouvelle.

### 5.97 Le prévisionnel et le réel d'une organisation : la barre de la liste, le bloc de la fiche — `CRM-146`

*Écrit le 2026-11-10, avant le code, après lecture des sections ciblées par la décision 907 — non intégrale : §1 à §4,
§6 à §12, §5.6, §5.8, §5.9, §5.19, §5.20, §5.29, §5.30, §5.48, §5.60, §5.64.* Ce que les écrans lisent est spécifié par
`docs/SPEC-recettes.md` §12. Ces règles ne disent que de quoi ils ont l'air.

- **LA BARRE EST LA JAUGE DU §5.29, RÉEMPLOYÉE** : 6 px de haut (`h-[6px]`, valeur arbitraire assumée, §5.29), fond
  `--color-brand-soft`, remplissage `--color-brand`, `rounded-full`, largeur fixe de 96 px (`w-[96px]`) pour que les barres
  d'une colonne se comparent. **Elle ne change jamais de couleur** : ni vert quand le réel atteint le prévu, ni rouge
  quand il le dépasse ou reste bas. Une recette encaissée au-delà du prévu n'est pas une faute, et une recette en retard
  de saisie n'est pas un échec ; la teinte y porterait un jugement que le §5.29 interdit. Un dépassement remplit la barre,
  et le texte dit le reste.
- **LA BARRE EST `aria-hidden`, ET LE TEXTE PORTE TOUT** — la décision du §5.29 pour sa jauge, et pour son motif : une
  barre annoncée en `progressbar` à côté de son texte ferait entendre la valeur deux fois. *Révise la formule du backlog*
  (« accessible : texte et `progressbar` », écrite avant cette lecture) : l'accessibilité est tenue par le texte, que la
  barre double à l'œil seulement (§1 : une couleur ne porte jamais seule une information).
- **LA COLONNE « Réel sur prévu » DE LA LISTE** (§5.64, cinquième colonne, après « Contacts ») : une ligne par devise,
  empilées comme au §5.60 (ordre alphabétique des codes, 4 px entre deux lignes) — **l'écart au §5.9 que le §5.60 a
  déjà pris**, voulu pour la même raison. **Chaque ligne est une grille `96px 1fr auto` qui occupe la largeur de la
  cellule** : la barre au bord gauche, pour que toutes les barres de la colonne partent du même bord et se comparent d'une
  organisation à l'autre ; puis le texte « 163 000,00 sur 210 000,00 », aligné à droite, en donnée technique (§2,
  chiffres tabulaires) ; puis le code devise **dans son propre élément**, 13 px `--color-text-2` (§5.48, §5.60). *Révisé
  le 2026-11-10 à la capture de T2* : empilées en `flex items-end`, les barres suivaient la longueur de leur texte et ne
  se comparaient plus. Un réel inconnu : « Rien de saisi sur 72 000,00 », barre vide. Une part sans objet
  (prévu nul ou négatif) : le texte seul, et la place de la barre gardée vide pour que les textes restent alignés.
  **Une organisation sans recette laisse la cellule vide** (§5.9) : ni barre à zéro, ni « 0 sur 0 ».
  *Révisé par `CRM-152` (décision 940, 2026-11-18)* : **dans la liste, chaque ligne s'empile** — le texte et son code
  devise au-dessus, alignés à droite en 13 px, puis la barre **sur toute la largeur de la cellule** (`w-full`). Les barres
  partent toujours du même bord et ont toutes la même longueur : elles se comparent comme avant. La grille côte à côte
  demandait 340 px, et le tableau débordait de son cadre dès 1280 px. La fiche (le bloc des recettes) garde sa barre de
  96 px, en ligne.
- **LE BLOC « Recettes avec cette organisation » DE LA FICHE** (§5.20) vient entre la liste de définitions et les contacts,
  titré comme eux (`h2` au style `text-h3`). C'est un **tableau du §5.9** — prévu et réel se comparent, le critère du
  §5.60 — : l'en-tête de ligne est le code devise (`th scope="row"`, aligné à gauche explicitement, §5.30), puis « Prévu »,
  « Réel » et « Réel sur prévu », données techniques alignées à droite. La dernière colonne porte la barre et la part en
  pourcentage entier (« 78 % »). Une cellule sans valeur reste vide (§5.9). Le tableau repose sur une surface bordée
  (§5.60) et son conteneur porte `.indique-debordement-x` (§12.6).
- **LES MENTIONS SOUS LE TABLEAU** suivent la graduation du §5.30 (13 px `--color-text-2`), accord par clé (§10) : le
  nombre d'affaires qui comptent et ce qui les fait compter ; celles qui comptent aussi pour une autre organisation, si
  le compte n'est pas nul ; les lignes sans réel, si le compte n'est pas nul ; la phrase de portée, qui ferme le bloc et
  n'est jamais rendue sur le vide (§5.48).
- **LES ÉTATS DU §5.8, DANS LE BLOC SEUL** : squelette à la forme du tableau ; erreur avec « Réessayer » (§5.5), le reste
  de la fiche restant rendu ; vide, « Aucune recette prévue avec cette organisation. », **sans action**, l'écart du
  §5.19 et du §5.48 : la fiche ne crée pas de recette. **La liste attend ses deux lectures ensemble** : son squelette et
  son erreur sont ceux du §5.64.
- **AUCUN LIEN, ET L'ABSENCE EST ASSUMÉE** (§5.48) : la fiche ne liste pas les affaires, et « Rentabilité » est réservée aux
  administrateurs (§5.60).
- **SOUS `md`**, le tableau de la fiche et celui de la liste défilent dans leur conteneur ; la page ne défile jamais
  horizontalement (§7). `md` et jamais `sm` (§11).
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.98 L'outbox dans l'inbox : « En file », « Envoyés », « Échecs », et l'envoi annulé dans le fil — `CRM-144` T3

*Écrit le 2026-11-10, avant le code. Lecture ciblée du document, décidée par le responsable (décision 910) : §1 à §4, §6 à
§12, §5.4 à §5.4 sexies, §5.5, §5.8, §5.11, §5.13, §5.59, §5.90, §5.94 à §5.96, et ce qu'elles citent (§5.18, §5.36).* Ce
que l'écran lit, envoie et refuse est spécifié par `docs/SPEC-mail-subsystem.md` §28.3 à §28.7 ; ces règles ne disent que
de quoi il a l'air. **Le patron est celui des mails préparés** (§5.90) : des entrées de tête dans le premier panneau, une
liste plate dans le deuxième, le détail dans le troisième.

- **TROIS ENTRÉES DE TÊTE, APRÈS « Mails préparés » ET AVANT « Non classés »**, dans un groupe nommé « Envois » : le patron
  `BoutonDossier`, chacune avec son compte en `--color-text-3` (§5.4). **Elles sont toujours rendues**, à zéro compris :
  l'outbox est un endroit où l'on vient vérifier, et une entrée absente ne dirait pas si rien n'attend ou si rien n'a été
  lu (§5.31). Pendant la lecture, le compte n'est pas rendu ; sur son échec, non plus, et la liste dira l'erreur. **Seule
  « Échecs » porte la pastille du §5.43** — `--color-danger` à texte `--color-white` —, parce qu'un échec attend un geste ;
  absente à zéro. Le nom accessible dit le compte entier : « Échecs : 2 envois ». Icônes Lucide : **`Mails`** pour
  « En file » (des courriels qui attendent leur départ), **`Send`** pour « Envoyés » (celle de « Message envoyé » au fil,
  §5.11 : le même objet), **`MailWarning`** pour « Échecs ». `Mails` et `MailWarning` ne servent aucun autre objet (§9).
- **LA LISTE** (deuxième panneau), la liste plate du §5.18. Une ligne porte, dans cet ordre : les destinataires, l'objet en
  `font-medium` (qui se replie), le titre de l'affaire en 13 px `--color-text-2`, puis une ligne de métadonnées en 13 px
  `--color-text-2` — l'adresse d'expédition en `code` (§2) et l'auteur —, et la date en donnée technique (§2). La ligne
  retenue porte `aria-current` (§5.4).
  - **« En file »**, du plus proche départ au plus lointain : la date est **l'heure prévue**, ou « au prochain passage »
    quand elle est échue. Un envoi `sending` porte la pilule neutre « En cours d'envoi » (§5.6, point de tête). Un envoi
    reprogrammé après une panne porte, en 13 px `--color-text-2`, « {n} essais — {motif} » par le dictionnaire du §28.7.
  - **« Envoyés »**, du plus récent au plus ancien : la date d'envoi. **Paginée** par « Afficher plus », bouton secondaire
    compact sous la liste, absent quand tout est rendu (§5.43).
  - **« Échecs »**, du plus récent au plus ancien : la date de l'échec, et **le motif en toutes lettres** sous l'objet, en
    13 px `--color-danger-on-soft` précédé de l'icône `MailWarning` en `aria-hidden` : la couleur ne porte rien seule (§1).
  - **Les vides**, un par dossier, sans action (§5.16) : « Aucun envoi en file. », « Aucun envoi pour le moment. »,
    « Aucun échec d'envoi. ». Le chargement est un squelette de trois lignes ; l'erreur, « Les envois n'ont pas pu être
    lus. » en `role="alert"` avec « Réessayer » (§5.8).
- **LE DÉTAIL** (troisième panneau) : l'objet en titre, puis une `dl` (§5.3 bis) — « Destinataires », « Copie », « Copie
  cachée » (rendus seulement s'ils portent une adresse), « Expédié depuis » (`code`), « Auteur », « Affaire » (le titre en
  lien vers sa fiche, la pilule du §5.4), et selon l'état « Départ prévu », « Envoyé le » ou « Échec le » —, puis le corps
  en texte (§5.4), puis le bloc des commandes.
  - **« Annuler l'envoi »** (en file) : bouton secondaire, icône **`Ban`**, qui ne sert aucun autre objet (§9). Il ouvre une
    confirmation **dans le flux**, sous lui (§5.13) : « Annuler l'envoi de « {objet} » ? Le message ne partira pas. », bouton
    **destructif** « Annuler l'envoi » et « Garder en file » (secondaire). Le focus entre sur le bouton destructif et
    revient à la commande à l'abandon ; `Échap` abandonne. Pendant l'appel, les deux boutons sont inactifs et le bouton
    appuyé dit « Annulation… », `aria-busy`.
  - **« Réessayer »** (échec) : bouton primaire, icône **`Redo2`** — celle de « Renvoyer » une remise de webhook : le même
    geste, relancer une remise échouée (§9). **Sans confirmation** : il ne détruit rien (§6). Pendant l'appel, il dit
    « Remise en file… », `aria-busy`.
  - **Un envoi en cours d'envoi n'a aucune commande** : à la place, en 13 px `--color-text-2`, « Ce message est en cours
    d'envoi : il ne peut plus être annulé. ».
  - **Un envoi à l'issue incertaine** (`worker_interrompu`, décision 906 Q3) n'a pas de commande non plus : à sa place, le
    bandeau `role="note"` en `--color-accent-soft` / `--color-accent-on-soft`, icône `TriangleAlert` — une consigne, pas une
    erreur (§5.90) —, « Un premier essai a été interrompu : le message a pu partir. Il ne peut pas être annulé. ».
  - **LES COMMANDES SUIVENT LA CAPACITÉ QUE LA BASE REND SUR LA LIGNE** (`outbox_gestes_permis`, §5.59) : refusée, elles
    restent montées, `disabled`, lisibles, et citent un **motif propre** posé en tête du bloc (`MotifLectureSeule`) :
    « Vous pouvez consulter cet envoi. Seuls son auteur et les administrateurs de l'espace qui modifient l'affaire peuvent
    l'annuler ou le réessayer. ». Pendant la lecture, désactivées sans motif ; sur un défaut de lecture, offertes (§5.59).
  - **Les issues** : annulé, la ligne quitte « En file », le détail se referme sur l'état « absence de sélection » (§5.4),
    et la région vivante dit « Envoi annulé » ; remis en file, la ligne quitte « Échecs » et la région dit « Envoi remis
    en file ». Le focus va à l'entrée du dossier quitté (§5.13 : jamais sur un élément qui disparaît). Les comptes sont
    relus.
  - **Un refus** se dit dans le bloc des commandes, `role="alert"`, `--color-danger-soft` / `--color-danger-on-soft`, par un
    dictionnaire fermé (§28.3, §28.4) — parti, en cours d'envoi, déjà annulé, issue incertaine, introuvable, refusé,
    affaire indisponible, quota atteint, réseau, inconnu —, et la liste est relue : l'état a changé sous les yeux.
- **L'ADRESSE** : le dossier ouvert vit dans l'adresse, sous la clé `envois` (`file`, `envoyes`, `echecs`) — une
  désignation de ce qui est montré, comme un dossier (§5.36), et un rechargement le garde. « Seulement moi » (§5.96) ne
  s'applique pas aux envois : il qualifie le courrier reçu et classé, pas l'outbox, qui montre tous les envois que la
  personne peut lire ; la case reste rendue et inchangée.
- **DANS LE FIL DE L'AFFAIRE** (§5.11), le type **`mail_cancelled`** rejoint la famille **Discussion**, comme
  `mail_sent` : une ligne d'événement, pastille `--color-hover` et icône `Ban` en `--color-text-2` — un fait neutre —, le
  libellé « Envoi annulé » et, en détail, l'objet de l'envoi lu dans l'événement (le patron de `mail_unclassified`),
  l'acteur nommé par la règle du §5.11. Aucune bascule nouvelle.
- **SOUS `lg`**, la pile du §5.4 : entrée → liste → détail, « Retour » à chaque étage ; sous `md`, les boutons passent à la
  ligne, cibles conservées. `md` et jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau ; trois icônes Lucide nouvelles, `Mails`, `MailWarning` et `Ban`**, chacune pour un
  seul objet (§9) ; `Send` et `Redo2` sont réemployées pour le même objet et le même geste.

### 5.99 L'historique et les dossiers relevés d'une boîte, le quota d'une identité — `CRM-136` T3

*Écrit le 2026-11-11, avant le code. Lecture ciblée du document, décidée par le responsable (décision 914) : §1 à §4, §6 à
§12, §5.14, §5.34, §5.35, §5.93, §5.5, §5.7 à §5.7 ter, §5.8, §5.13, §5.59, et ce qu'elles citent.* Ce que les écrans lisent,
envoient et refusent est spécifié par `docs/SPEC-mail-subsystem.md` §25.3 à §25.6 ; ces règles ne disent que de quoi ils ont
l'air. **Tout ce que les §5.34, §5.35 et §5.93 posent vaut sans être répété** — liste plate, formulaire dans le flux, une
seule commande d'enregistrement, refus `role="alert"` sous les champs, commandes de ligne qui suivent la capacité d'écrire
la ligne (§5.59).

- **LE FORMULAIRE DE LA BOÎTE GAGNE UN CHAMP, « Historique relevé, en mois »**, après les champs de connexion et avant le
  mot de passe : le gabarit du §5.7, un `input` numérique, **ni `min` ni `max`** — la borne de 0 à 120 vit en base, et c'est
  elle qui refuse (§5.3 ter). Son texte d'aide dit ce que fait le nombre : « 0 relève le courrier reçu depuis le
  branchement de la boîte, et rien d'avant. Un nombre de mois fait descendre l'historique par lots, du plus récent au plus
  ancien, au fil des relèves. » Le refus de la borne est une phrase du dictionnaire : « L'historique doit être un nombre
  entier de mois, de 0 à 120. »
- **« Dossiers relevés » EST UNE COMMANDE DE LIGNE, AVANT « Tester la connexion »** : bouton discret compact (§5.5), icône
  Lucide **`FolderTree`**, qui ne sert aucun autre objet (§9), nom accessible « Dossiers relevés de {boîte} ». Elle rejoint le
  groupe des commandes de la ligne (§5.93), qui se replie d'un seul tenant, et reprend les propriétés de « Configurer » : le
  droit est celui d'écrire la ligne (§5.59).
- **LE PANNEAU S'OUVRE DANS LE FLUX, SOUS LA LIGNE** — la place du formulaire, jamais une modale (§5.13, §25.2 point 1). La
  commande porte `aria-expanded` et reste montée. Un `fieldset` dont la légende est « Dossiers relevés de {boîte} ».
  - **Pendant la lecture**, une région `role="status"` dit « Lecture des dossiers… » ; aucune case n'est rendue, et
    « Enregistrer » est désactivé (un état de la saisie, jamais un droit, §5.50).
  - **Au retour, une case par dossier**, la case native de 24 px sur une ligne de `--size-target`, son libellé pour cible
    étendue (§5.7 bis), accent `--color-brand`. Le nom du dossier est une **donnée** (§10), rendu tel que le serveur le donne,
    et la hiérarchie se lit par le **retrait** : un niveau par séparateur, 24 puis 48 px (§3), le dernier segment seul
    écrit, le chemin entier dans le nom accessible. Une case est cochée si le dossier est déjà relevé.
  - **Un dossier relevé que la boîte n'a plus** paraît en fin de liste, coché, suivi de la mention « absent de la boîte » en
    13 px `--color-text-3` : on peut le décocher, rien ne le retire en silence.
  - **Le test échoue ou est refusé** : aucune case ; la phrase du verdict ou du refus du §5.93 (même dictionnaire, même forme
    `--color-danger-soft` / `--color-danger-on-soft`), puis « Réessayer », bouton secondaire compact. Les dossiers relevés
    restent tels quels.
  - **« Enregistrer »** (primaire) et **« Annuler »** (secondaire), sous les cases. Pendant l'envoi, « Enregistrement… »,
    `aria-busy`. Aucune case cochée part telle quelle, et le refus de la base se lit sous les cases, `role="alert"` :
    « Choisissez au moins un dossier. » Le succès referme le panneau, relit la liste sans squelette (§5.93) et l'annonce
    dans la région vivante : « Dossiers relevés enregistrés ».
  - **Le focus** entre sur la première case au retour de la lecture, et revient à la commande à la fermeture ; `Échap`
    vaut « Annuler » (§5.13).
  - **Après la création d'une boîte par le formulaire**, le panneau s'ouvre de lui-même sur la nouvelle ligne (§25.5) :
    c'est la seule ouverture automatique, et elle est annoncée.
- **LE FORMULAIRE DE L'IDENTITÉ GAGNE « Envois par jour, au plus »**, après la signature : un `input` numérique, ni `min`
  ni `max`. **Vide veut dire « aucun plafond »**, et son texte d'aide dit les trois sens : « Vide : aucun plafond. 0 :
  aucun envoi depuis cette adresse. Un nombre : le plafond d'envois par jour. » Le refus de la borne : « Le plafond doit
  être un nombre entier, de 0 à 100 000. »
- **SOUS `md`**, le panneau prend la largeur de la ligne et ses boutons passent à la ligne, cibles conservées ; `md` et
  jamais `sm` (§11). La page ne défile jamais horizontalement (§7).
- **LE GROUPE DE COMMANDES D'UNE LIGNE PREND TOUJOURS SA PROPRE RANGÉE, et s'y replie** (comptes et identités) — *défaut
  trouvé en regardant les captures* (`CLAUDE.md` §16, 2026-11-11). À trois commandes, le groupe insécable du §5.93 coupait
  « Configurer » à 390 px, et la liste des identités, où deux lignes portent un libellé plus court, retrouvait des lignes de
  hauteurs différentes — le défaut que le §5.93 avait payé. Sous la ligne, toujours, le groupe donne à toutes les lignes la
  même forme. *Révise la rangée du §5.93.*
- **Aucune couleur, aucun jeton nouveau ; une icône Lucide nouvelle, `FolderTree`.**

### 5.100 Le corps HTML d'un mail dans son cadre, et le bandeau « Afficher les images » — `CRM-140`

*Écrit le 2026-11-11, avant le code de l'écran, après la lecture des sections ciblées que la décision 918 a retenues
(§1 à §4, §6 à §12, §5.4 à §5.4 sexies, §5.5, §5.8, §5.13, et §5.80 qu'elles citent).* Ce que le cadre sert, nettoie et
bloque est spécifié par `docs/SPEC-mail-subsystem.md` §30 ; ces règles ne disent que de quoi il a l'air. **Révise la règle
du §5.4** : « le corps du message est du texte » vaut désormais pour un message sans HTML.

- **LE CADRE prend la place du corps** dans le panneau de lecture, sous le sélecteur de fil (§5.4 bis) et au-dessus des
  pièces jointes. Il a la forme du cadre du PDF (§5.80) :
  - toute la largeur de la colonne ;
  - `min(70vh, 720px)` de haut, `60vh` sous `md` ;
  - bordure `--color-border`, `--radius-sm`, fond `--color-surface`.
  Il **défile en lui-même**, à la verticale comme à l'horizontale lorsqu'un tableau du courrier dépasse ; la page ne défile
  jamais à l'horizontale (§7). Son `title` est « Contenu du message » (§8). Le §5.80 ne lui ajoute ni commande ni en-tête :
  le courrier est l'objet, non une pièce.
- **DANS LE CADRE, la feuille de base du CRM** : fond `--color-surface`, texte `--color-text` en 15 px et interligne 1,55,
  la pile `--font-sans` (§2), marge 12 px, images bornées à la largeur. Le HTML de l'expéditeur garde la main sur sa mise
  en page, ses couleurs et ses polices locales. Les valeurs sont lues dans `tokens.css` (écart §12.7).
- **UNE IMAGE INTÉGRÉE INDISPONIBLE** devient, à sa place dans le courrier, une mention en 13 px `--color-text-2`, dans un
  cadre pointillé `--color-border`, `--radius-sm`, rembourrage 4 × 8 px : « image intégrée indisponible », suivie de son
  texte alternatif quand il existe. Ce n'est pas une erreur : aucune teinte de danger.
- **LE BANDEAU DES IMAGES DISTANTES** se pose **au-dessus du cadre**, et seulement si le courrier en a. Il prend la carte
  discrète du §5.4 ter, et non une alerte : bloquer n'est pas une panne. Il porte, dans cet ordre :
  - l'icône Lucide `ImageOff`, décorative (§9) ;
  - la phrase, en 13 px `--color-text-2` : « Les images distantes de ce message sont bloquées : les afficher préviendrait
    l'expéditeur que vous l'avez ouvert. » ;
  - le bouton **« Afficher les images »**, secondaire compact (§5.5), cible de 40 px conservée.
  Sous `md`, le bouton passe sous la phrase.
- **APRÈS LE CLIC**, la même carte porte la seule phrase « Images affichées pour ce message. », en `role="status"` et en
  `tabIndex=-1`. **Le focus s'y pose**, puisque le bouton qui l'avait disparaît (§5.13). Ouvrir un autre message rend le
  bandeau à son premier état.
- **PENDANT LA LECTURE DES IMAGES INTÉGRÉES**, un squelette à la hauteur du cadre (§5.8 : squelettes, jamais de spinner),
  accompagné de la phrase masquée « Préparation du message… » en `role="status"`.
- **UN MESSAGE SANS HTML** garde son corps en texte (§5.4) : ses adresses `http(s)://` sont des liens `--color-brand`
  soulignés, `rel="noopener noreferrer"`, ouverts dans un nouvel onglet, qui se replient comme le texte qu'ils coupent. La
  phrase « corps réduit depuis le HTML » disparaît.
- **Aucune couleur, aucun jeton nouveau. Une icône Lucide nouvelle, `ImageOff`**, qui ne sert aucun autre objet (§9).

### 5.101 Archiver un channel depuis sa vue, et le groupe « Archivés » de la barre d'onglets — `CRM-134`

*Écrit le 2026-11-11, avant le code, après lecture des sections ciblées par la décision 916, non intégrale : §1 à §4, §6 à
§12, §5.5, §5.5 bis, §5.8, §5.13, §5.29 bis, §5.55, §5.59, §5.68, §5.84.* Ce que les gestes écrivent et lisent est spécifié
par `docs/SPEC-channels.md` §11. Les formes sont celles de la décision 919 ; ces règles ne disent que de quoi elles ont
l'air.

- **« ARCHIVER LE CHANNEL » SUR LA BARRE D'OUTILS DU CHANNEL.**
  - La rangée de la bascule « Tableau / Liste » devient `flex flex-wrap items-center justify-between gap-2`, et la commande
    y est **alignée à droite**.
  - C'est un bouton secondaire compact (§5.5 : `--text-sm`, 8 px de rembourrage, hauteur `--size-target` conservée),
    précédé de l'icône Lucide `Archive` 16 px `aria-hidden` ; jamais l'icône seule (§9).
  - Elle n'est pas destructive : c'est elle **qui ouvre la confirmation** (§5.84).
  - Sous 768 px, `flex-wrap` la fait passer sous la bascule, alignée à gauche. La page ne défile jamais (§7).
- **LA CONFIRMATION EST CELLE DE RÉGLAGES, RÉEMPLOYÉE** (§5.13 ; décision 919).
  - Le composant `ConfirmationArchivage` quitte `AdministrationArborescence.tsx` pour être partagé, avec le corps en
    paramètre. *Précisé à l'écriture du code (T1)* : la fermeture par `Échap` est une option que la vue du channel
    demande ; Réglages ne la demande pas, et son comportement ne change pas.
  - Sa forme ne change pas : surface `--color-surface`, `--radius-lg`, bordure `--color-border`, rembourrage 16 px ; la
    question en `font-medium` ; le corps en `--text-sm` `--color-text-2` ; « Archiver », plein, aux jetons de danger, puis
    « Annuler », secondaire.
  - Elle vit **dans le flux**, sous la barre d'outils et au-dessus du board ou de la liste ; jamais en modale.
  - Le focus entre sur « Archiver ». `Échap` et « Annuler » la referment et rendent le focus à « Archiver le channel ».
  - Le refus s'y écrit, avec `role="alert"` (`AlerteRefus`).
  - Le corps est propre à ce geste, sous une clé nouvelle : il dit « pour tout l'espace », que les affaires restent
    intactes, et nomme « Archivés », où retrouver le channel. Un texte nomme le geste qui montre l'objet (§5.29 bis).
- **LE GROUPE « ARCHIVÉS » DE LA BARRE D'ONGLETS.**
  - Il vit **après les onglets des channels, avant « Nouveau channel »** : il porte sur la liste des channels, dont il est
    la fin, comme la commande du §5.55.
  - Ce n'est **pas un onglet** : aucune bordure basse, jamais `aria-current`. Texte `--color-text-2`, survol
    `--color-hover`, `--radius-sm`, hauteur `--size-target`, `whitespace-nowrap`.
  - Son libellé est « Archivés (n) » : le compte dit ce que le dépliage montrera. Il est précédé de l'icône `Archive`
    16 px `aria-hidden` et suivi d'un chevron 16 px `aria-hidden` : `ChevronRight` replié, `ChevronDown` déplié, sans
    rotation. *Précisé à l'écriture du code (T1)* : c'est la convention des dossiers de l'inbox ; la rotation d'abord
    écrite aurait introduit une seconde grammaire du dépliage.
  - Sur la vue d'un track, c'est un `button` qui porte `aria-expanded`, et `aria-controls` une fois déplié — le panneau
    n'existe qu'alors, et la référence ne désigne jamais un élément absent. Ailleurs, c'est un lien, sans chevron ni
    `aria-expanded`.
  - Il est absent quand le track n'a aucun archivé (`docs/SPEC-channels.md` §11.3).
- **LE PANNEAU DES ARCHIVÉS.**
  - Il s'ouvre **en tête de la zone principale**, sous la barre, au-dessus du formulaire du §5.55 quand celui-ci est
    ouvert.
  - Surface `--color-surface`, `--radius-lg`, bordure `--color-border`, rembourrage 16 px.
  - Un titre `h2` au style `text-h3`, « Channels archivés de ce track », puis une liste `ul` / `li` aux lignes du §5.13 :
    hauteur `--size-target`, bordure basse `--color-border`, aucune zébrure.
  - Chaque ligne porte, dans l'ordre :
    - la **pastille** du channel (§5.68, 8 px, `aria-hidden`) ;
    - son **nom** en texte, **pas un lien** (§5.29 bis) ;
    - la **mention textuelle « Archivé »**, en `--text-sm` `--color-text-2` (§5.13 : jamais une teinte seule) ;
    - à droite, « Désarchiver » : secondaire compact, icône `ArchiveRestore` 16 px `aria-hidden`, nom accessible
      « Désarchiver le channel {nom} ».
  - Aucune confirmation (§5.29 bis). Un refus s'écrit dans la ligne, avec `role="alert"`.
  - Sous 768 px, le nom passe à la ligne (`min-w-0`, `break-words`), et le bouton reste `shrink-0`.
- **LES COMMANDES REFUSÉES** (capacité `administration` refusée, §5.59).
  - « Archiver le channel » et chaque « Désarchiver » sont `disabled`, lisibles, jamais masquées.
  - Dans le panneau, un motif `MotifLectureSeule` (`rights.readonly.administration`) se pose en tête, et chaque
    « Désarchiver » le cite.
  - Sur la barre d'outils, le motif est porté comme celui de « Nouveau channel » (§5.59 : description accessible et
    infobulle du libellé), pour ne pas poser un bandeau sur chaque vue de channel.
- **LES ANNONCES** passent par la région vivante de la route (§8) : « archivé » et « désarchivé », chacune nommant le
  channel.
- **LES ÉTATS.**
  - Le groupe ne paraît qu'une fois la lecture de la barre prête. Pendant le chargement, la barre a son squelette ; en
    erreur, la zone principale porte l'erreur commune (§5.8).
  - La confirmation et chaque ligne du panneau ont leur état en cours : la commande est `disabled` pendant l'écriture.
- **Aucune couleur, aucun jeton nouveau.** Les icônes `Archive`, `ArchiveRestore` et `ChevronDown` sont déjà employées par
  le produit.

### 5.102 Le message ouvert : « Marquer comme non lu » libellé, le sommeil en mots, « Effacer » et le dossier « Corbeille » — `CRM-138`

*Écrit le 2026-11-11, avant le code. Lecture ciblée du document, décidée par le responsable (décision 920) : §1 à §4, §6 à
§12, §5.3 septies, §5.4 à §5.4 quinquies, §5.16, §5.96 et §5.98.* Ce que l'écran lit, envoie et refuse est spécifié par
`docs/SPEC-mail-subsystem.md` §29 ; ces règles ne disent que de quoi il a l'air.

- **UNE RANGÉE DE COMMANDES DANS L'EN-TÊTE DU MESSAGE OUVERT**, dans cet ordre : le sommeil (§5.3 septies, inchangé dans sa
  forme), puis **« Marquer comme non lu »** ou **« Marquer comme lu »**, puis **« Effacer »**. *Révise le §5.4 quinquies*
  (décision 878) : l'icône seule `Mail` / `MailOpen` devient un **bouton libellé** secondaire compact, qui garde son icône
  (§9 : elle accompagne, elle ne remplace plus). Sous `md`, la rangée passe à la ligne, cibles de 40 px conservées (§8).
- **LE SOMMEIL DIT « message »** (`docs/SPEC-cards.md` §16.14.11) : « Mettre le message en sommeil », « Réveiller le
  message », et l'annonce « Message mis en sommeil, avec ses réponses. » — le fil entier dort, et la phrase le dit sans
  employer le mot. La bascule devient « Afficher les messages en sommeil ».
- **« Effacer » EST UN BOUTON SECONDAIRE COMPACT, icône `Trash2`** — celle de la mise à la corbeille partout dans le produit,
  le même geste (§9). Il n'est pas destructif d'aspect : il **ouvre** la confirmation, il ne détruit rien.
- **LA CONFIRMATION VIT DANS LE FLUX, SOUS LA RANGÉE DE COMMANDES, JAMAIS EN MODALE** — la règle du §5.13, du §5.4 quater et
  de « Annuler l'envoi » (§5.98), confirmée par le responsable (décision 921) alors que la décision 878 disait « une
  fenêtre ». Un bloc bordé `--color-border`, `--radius-sm`, rembourrage 12 px, `role="group"` nommé « Effacer ce message ».
  Il **nomme le message** — « Effacer « {objet} » ? » —, puis dit en une phrase : « Il ira dans la corbeille de l'inbox,
  d'où vous pourrez le restaurer pendant {n} jours. » — {n} **lu en base** (`trash_retention_days()`, comme au §5.16). Le
  focus entre sur « Annuler » et revient à « Effacer » à l'abandon ; `Échap` abandonne.
- **LA CASE « L'effacer aussi dans la boîte mail »**, native, 24 px, libellé pour cible étendue (§5.96), suivie de l'aide en
  13 px `--color-text-2` reliée par `aria-describedby` : « Le message sera déplacé dans la corbeille de la boîte qui l'a
  reçu. Restaurer ne l'en ressortira pas. » **Décochée à chaque ouverture.** **Elle n'est rendue que si la base dit que la
  personne peut écrire au moins une boîte où le message figure** — une capacité rendue sur le message, jamais un rôle lu
  (§5.59) ; sinon, elle est **absente**, et non désactivée : il n'y a pas de boîte à nommer, et la base refuse de toute
  façon (`no_writable_mailbox`).
- **LES DEUX BOUTONS DE LA CONFIRMATION** : « Annuler » (secondaire) et **« Effacer »** (**destructif**, `Trash2`) — la mise à la
  corbeille est le geste destructif de ce panneau (§6). Pendant l'appel, ils sont inactifs, et le bouton appuyé dit
  « Effacement… », `aria-busy`. Un refus se dit **dans le bloc**, `role="alert"`, `--color-danger-soft` /
  `--color-danger-on-soft`, par un dictionnaire fermé — introuvable, refusé, aucune boîte inscriptible, réseau, inconnu —,
  et le bloc reste ouvert.
- **L'ISSUE** : le bloc se referme, le message quitte la liste (le message ouvert se referme sur l'état « absence de
  sélection », §5.4), la région vivante dit « Message mis à la corbeille. », et le focus va à la ligne suivante de la
  liste, ou à l'entrée du dossier si la liste est vide (§5.13 : jamais sur un élément qui disparaît). Les comptes sont
  relus.
- **LE DOSSIER « Corbeille »**, entrée de tête du premier panneau, **la dernière**, après « Non classés » et l'arborescence,
  séparée par une bordure haute `--color-border` : le patron `BoutonDossier`, icône `Trash2`, son compte en
  `--color-text-3` (§5.4), sans pastille de non-lus — une corbeille n'attend aucun geste. Toujours rendue, à zéro compris.
  Son état vit dans l'adresse sous la clé `corbeille` (valeur `oui`), une désignation de ce qui est montré (§5.36).
- **LA LISTE DE LA CORBEILLE**, la liste plate du §5.18 et non le tableau du §5.16 — elle vit dans le deuxième panneau de
  l'inbox, et une ligne s'y lit comme une ligne de message. Une ligne porte l'objet (`font-medium`), l'expéditeur, puis en
  13 px `--color-text-2` « Effacé le {date} par {auteur} » (« Auteur inconnu » si détaché, §5.16) et « Effacement
  définitif le {date} » (« Inconnue » sans rétention lue, §5.16), puis, s'il y a un déplacement IMAP, son état en toutes
  lettres : « Déplacé dans la corbeille de la boîte », « Déplacement en attente », « Déplacement impossible : {motif} » —
  ce dernier en `--color-danger-on-soft` précédé de `TriangleAlert` en `aria-hidden` (§1 : le mot porte l'état).
  **« Restaurer »**, secondaire compact, icône `ArchiveRestore` — celle de la restauration au §5.16, le même geste —,
  **sans confirmation** (§5.16 : le geste qui répare), sur chaque ligne. Un refus se dit dans la ligne, `role="alert"` ;
  le succès quitte la ligne et dit « Message restauré. » en `role="status"`.
- **UNE PHRASE EN TÊTE DE LA LISTE**, en 13 px `--color-text-2`, au-dessus des lignes et de l'état vide (§5.16) : « Un
  message reste {n} jours dans la corbeille, puis il est effacé définitivement. », et pour qui n'administre pas l'espace,
  « Vous voyez les messages que vous avez effacés. » — la capacité d'administrer rendue par la base (§5.59). **L'état vide**
  « La corbeille est vide. » n'offre aucune action (§5.16).
- **DANS LE FIL DE L'AFFAIRE** (§5.11), les types **`mail_deleted`** et **`mail_restored`** rejoignent la famille
  **Discussion**, comme `mail_cancelled` (§5.98) : une ligne d'événement, pastille `--color-hover`, icône `Trash2` ou
  `ArchiveRestore` en `--color-text-2` — des faits neutres —, les libellés **« Message effacé »** et **« Message
  restauré »**, en détail l'objet lu dans l'événement, et l'acteur par la règle du §5.11 (« … par X »).
- **LA CORBEILLE N'A PAS DE TROISIÈME PANNEAU** (*précisé avant le code de T3, 2026-11-11*) : un message effacé ne s'ouvre
  pas, il se restaure. Quand l'entrée est choisie, la liste prend la place des deuxième et troisième panneaux
  (`flex-1`), plutôt que de laisser à côté d'elle un panneau « Aucun message ouvert » qui inviterait à un geste impossible.
  Son en-tête porte « Retour aux dossiers » sous `lg`, comme toute liste.
- **SOUS `lg`**, la pile du §5.4 vaut pour la corbeille comme pour tout dossier ; sous `md`, les boutons de la confirmation
  passent l'un sous l'autre, le destructif en dernier. La page ne défile jamais horizontalement
  (§7).
- **Aucune couleur, aucun jeton nouveau ; aucune icône nouvelle** : `Trash2`, `ArchiveRestore` et `TriangleAlert` sont
  réemployées pour le même objet et le même geste.
- **RÉVISÉ PAR `CRM-151`** (*2026-11-17, avant le code ; décisions 928 et 934 ; lecture ciblée : §1 à §4, §6 à §12, §5.13,
  §5.16, §5.4 à §5.4 quinquies, §5.96, §5.102, §5.103*). **« Effacer », sa confirmation et sa case sont remplacés** :
  - **deux commandes**, secondaires compactes, icône `Trash2` toutes deux — le même geste, l'étendue dite par le libellé
    (§9) : **« Supprimer ici »**, puis **« Supprimer partout »**, en fin de rangée, après « Pastilles » (§5.103). « Supprimer
    partout » n'est **rendue que sur la capacité** rendue par la base (§5.59, la règle de la case d'avant) ;
  - **la confirmation garde la forme de ce paragraphe** — dans le flux, sous la rangée, bloc bordé, `role="group"` nommé
    « Supprimer ce message », focus sur « Annuler », `Échap` qui abandonne, refus dans le bloc —, et **rappelle l'effet** :
    « Supprimer « {objet} » ici ? » puis « Il ira dans la corbeille de l'inbox, d'où vous pourrez le restaurer pendant {n}
    jours. Votre boîte mail le garde. » ; « Supprimer « {objet} » partout ? » puis « Il ira dans la corbeille de l'inbox,
    d'où vous pourrez le restaurer pendant {n} jours, et dans la corbeille de la boîte mail qui l'a reçu, d'où restaurer
    ne le ressortira pas. » ;
  - **la case « Ne plus demander pendant 1 heure »** prend la place de l'ancienne case, même forme (native, 24 px, libellé
    pour cible étendue, §5.96), **sans aide** : son libellé dit tout ; décochée à chaque ouverture ;
  - **les boutons du bloc** : « Annuler » et le destructif nommé comme la commande (« Supprimer ici », « Supprimer
    partout »), `Trash2` ; pendant l'appel, « Suppression… », `aria-busy` ;
  - **la suspension se dit** (décision 934) : sous la rangée, en 13 px `--color-text-2`, « Sans confirmation jusqu'à
    {HH:MM} », suivie de **« Redemander »**, bouton discret compact ; la mention disparaît à l'échéance. Suspendues, les
    deux commandes suppriment au clic ; un refus se dit alors sous la rangée, même forme que dans le bloc ;
  - **l'annonce** : « Message supprimé ici. » ou « Message supprimé partout. » ; la corbeille et le fil gardent « effacé »
    (décision 934 : le même geste, le manuel le dit) ;
  - la rangée passe à la ligne dès que sa colonne manque de place — à 1440 px déjà, où le message n'a que la sienne —, et
    **les deux commandes restent voisines** : elles forment un groupe qui passe à la ligne d'un bloc
    (`inbox-commandes-suppression`), et ne se sépare que si une ligne entière ne le contient pas (vu en capture à
    1440 px : « Supprimer partout » partait seule sur sa ligne ; l'E2E des quatre paliers le vérifie) ; aucune icône, aucun
    jeton nouveau.

### 5.103 Les pastilles d'un mail : dans la liste, le message ouvert, le filtre, et Réglages ▸ Pastilles des mails — `CRM-141`

*Écrit le 2026-11-11, avant le code, après lecture des sections ciblées par la décision 926, non intégrale : §1 à §4, §6 à
§12, §5.4 à §5.4 quinquies, §5.5 à §5.8, §5.13, §5.29 bis, §5.34, §5.59, §5.68, §5.73, §5.100, §5.102.* Ce que les écrans
lisent, écrivent et refusent est spécifié par `docs/SPEC-mail-subsystem.md` §31 ; ces règles ne disent que de quoi ils ont
l'air. **La grammaire est celle des étiquettes d'une affaire (§5.73), reprise sans écart** : deux données colorées tirées
d'une liste de l'espace se lisent de la même façon d'un écran à l'autre (§5.29 bis).

- **LA PASTILLE** est la pilule compacte des étiquettes (§5.73), le même composant : `rounded-full`, `text-xs`,
  `font-medium`, le **point de tête** puis le nom, aux jetons doux de la couleur de la pastille (§12.5). Une pastille
  **archivée** garde sa pilule ; son nom accessible et son infobulle disent « {nom}, pastille archivée ». **L'origine**
  — posée par l'IA, posée à la main — n'est pas une teinte : elle se dit en mots dans le panneau (plus bas), et dans le
  nom accessible et l'infobulle de la pilule du message ouvert (« {nom}, posée par l'IA »).
- **DANS LA LISTE DES MAILS** — *écart assumé au §5.4 ter, « aucune suggestion dans la liste »* : le responsable veut les
  pastilles visibles dans la liste (décision 883), c'est leur raison d'être — trier d'un regard. Elles viennent **sous
  l'objet** de la ligne du fil, sur une ligne `flex-wrap gap-1`, **trois au plus** dans l'ordre du nom, puis une pilule
  neutre « +{n} » dont le nom accessible et l'infobulle énumèrent les autres (§5.73). Une ligne sans pastille n'a pas de
  ligne vide. Le nom accessible du bouton de la ligne énumère les pastilles après l'objet.
- **LE FILTRE « Pastille »** : un `select` natif libellé (§5.7), option vide « Toutes les pastilles », puis les pastilles
  actives dans l'ordre du nom, puis les archivées, suffixées « (archivée) » — on retrouve ainsi les mails d'une pastille
  qu'on vient de retirer. Il vit dans la **rangée d'action en tête de la liste** (§5.4 quinquies), à gauche, « Tout
  marquer comme lu » restant à droite ; sous `md`, la rangée passe à la ligne. Il n'est rendu que si l'espace a au moins
  une pastille lisible. Il est porté par l'adresse (`pastille`). Un
  filtre qui ne trouve rien rend l'état vide de la liste, qui nomme la pastille filtrée et le geste qui l'efface :
  « Aucun message ne porte la pastille « {nom} » dans ce dossier. », avec « Toutes les pastilles » (§5.51).
  *Remplacé par `CRM-155` (§5.108)* : la liste déroulante cède la place aux filtres rapides en bascule.
- **DANS LE MESSAGE OUVERT** : les pastilles posées viennent **sous l'en-tête**, avant la rangée de commandes, sur une
  ligne `flex-wrap gap-1` ; aucune ligne s'il n'y en a pas. **L'état d'évaluation**, quand il n'est pas « faite », se dit
  sur cette même ligne, en 13 px : « Pastilles en attente d'évaluation » en `--color-text-2` ; « Les pastilles n'ont pas
  pu être évaluées » en `--color-danger-on-soft`, précédé de `TriangleAlert` `aria-hidden` (§1 : le mot porte l'état).
- **DEUX COMMANDES DANS LA RANGÉE DU MESSAGE OUVERT** (§5.102), **après « Marquer comme non lu », avant « Effacer »** —
  la décision 883 les veut à côté de « non lu » et du sommeil :
  - **« Réévaluer les pastilles »**, secondaire compacte, icône `Sparkles` — celle d'un fait que le produit établit
    lui-même (§5.4 ter). **Aucune confirmation** : elle ne retire aucun choix manuel. Pendant l'appel, inactive et
    `aria-busy` ; l'issue est annoncée dans la région vivante, « Réévaluation demandée. », et la ligne d'état passe à
    « en attente ». **Absente sur un mail envoyé**, qui n'est pas évalué : un geste sans objet ne s'offre pas.
  - **« Pastilles »**, secondaire compacte, icône `Tags` — celle de la commande « Étiquettes » (§5.73), le même geste sur
    un objet voisin —, avec `aria-expanded`. Elle ouvre **dans le flux**, sous la rangée, le panneau du §5.73 : un
    `fieldset` « Pastilles de ce message », une case native de 24 px par pastille active, la pilule pour libellé, suivie
    en 13 px `--color-text-2` de son origine quand elle est posée ou retirée (« posée par l'IA », « posée à la main »,
    « retirée à la main ») ; puis les archivées encore posées, qui se décochent seulement. **Chaque case écrit au clic**
    et revient si la base refuse, son refus écrit dessous, `role="alert"`. **Pendant l'appel, la case reste active**,
    `aria-busy`, un second clic ignoré : la désactiver lui ferait perdre le focus, et `Échap` n'atteindrait plus le
    panneau (constaté par la preuve au clavier de T4). « Fermer » et `Échap` referment, le focus revient à « Pastilles ».
    Ce panneau et la confirmation d'« Effacer » s'excluent : en ouvrir un referme l'autre — **sauf un effacement en vol**,
    dont la confirmation reste ouverte pour dire un refus éventuel (relevé par la session ea, 2026-11-11).
- **LES COMMANDES REFUSÉES** (§5.59) : « Réévaluer les pastilles » et les cases suivent la capacité d'**éditer l'espace**
  (`edition`), pas celle d'écrire une affaire — la règle de la décision 926. Refusée, elles sont `disabled`, lisibles,
  jamais masquées ; le motif générique de l'édition, posé une fois en tête du panneau, et porté par la description
  accessible de « Réévaluer les pastilles ». Le panneau s'ouvre quand même, pour lire l'origine des pastilles.
- **RÉGLAGES ▸ PASTILLES DES MAILS**, dans l'index des réglages de la messagerie : la forme de Réglages ▸ Étiquettes
  (§5.73), reprise. Une liste plate ; chaque ligne porte la pilule pour aperçu, puis le **descriptif** en 13 px
  `--color-text-2`, sur toute la largeur, à la ligne si besoin ; une ligne archivée porte la mention textuelle
  « Archivée » (§5.13) et ne garde que « Désarchiver » (§5.29 bis). « Modifier » et « Archiver », discrets compacts.
  « Nouvelle pastille », primaire, ouvre la fiche **dans le flux** : « Nom », « Couleur » — le sélecteur du §5.68 —, et
  **« Descriptif pour l'IA »**, une zone de texte de 4 lignes, avec son aide en 13 px `--color-text-3` : « Le modèle lit ce
  texte pour décider si un mail porte cette pastille. Décrivez les mails concernés. » « Enregistrer » et « Annuler ».
  **« Archiver » ouvre une confirmation dans le flux** (§5.13), qui nomme la pastille et dit : « Elle ne sera plus posée,
  ni par l'IA ni à la main. Les mails qui la portent la garderont, marquée archivée. » « Afficher les archivées » (§5.29
  bis). Un nom pris est refusé sous les champs, et nomme « Afficher les archivées » quand il est pris par une archivée
  (§5.29 bis). **L'écran se lit par tout membre** (`docs/SPEC-mail-subsystem.md` §31.3) : l'entrée de l'index est un
  lien pour chacun, car le descriptif dit ce que l'IA lit, et qui trie l'inbox doit pouvoir le consulter. **Ses commandes
  suivent la capacité d'administrer l'espace** (§5.59) : refusée, « Nouvelle pastille », « Modifier » et « Archiver »
  restent rendues, `disabled`, et le motif de lecture seule, posé en tête, est leur description accessible. États
  (§5.8) : squelette, erreur avec « Réessayer », et l'état vide « Aucune pastille. » avec « Nouvelle pastille ».
  *Deux écarts avec Réglages ▸ Étiquettes, assumés* (constatés à l'écriture de la tranche T3, 2026-11-11) : son entrée
  est un texte pour qui n'administre pas, celle-ci un lien ; et une étiquette s'archive sans confirmation, une pastille
  avec, parce que son archivage a un effet différé que la liste ne montre pas — l'IA cesse de la poser.
  *Complété par `CRM-159` (§5.111)* : la fiche porte la case « Cacher ses mails dans l'inbox », et la ligne d'une
  pastille cachée la mention « Cachée ».
- **RESPONSIVE** (§7) : les pilules passent à la ligne, jamais tronquées ; le panneau et la fiche prennent la largeur ;
  la page ne défile jamais horizontalement.
- **Aucune couleur, aucun jeton nouveau ; aucune icône nouvelle** : `Tags`, `Sparkles` et `TriangleAlert` sont réemployées
  pour le même sens.

### 5.104 Réglages ▸ Prompts du connecteur — `CRM-149`

*Écrit le 2026-11-17, avant le code, après lecture des sections ciblées par la décision 930, non intégrale : §1 à §4, §6 à
§12, §5.5, §5.8, §5.13, §5.29 bis, §5.34, §5.59, §5.73, §5.103.* Ce que l'écran lit, écrit et refuse est spécifié par
`docs/SPEC-mcp.md` §17 ; ces règles ne disent que de quoi il a l'air. **La forme est celle de Réglages ▸ Pastilles des mails
(§5.103), reprise** : un catalogue de l'espace, lisible par tout membre, administré par l'administrateur.

- **L'ENTRÉE DE L'INDEX** vient **après « Webhooks »** : les deux parlent aux outils qui agissent hors de l'écran. Un **lien
  pour tout membre** — l'écran se lit : on y voit ce que l'assistant lit —, titre « Prompts du connecteur », corps
  « Les parcours guidés que votre assistant propose : créer une affaire, faire le point, faire avancer… ».
- **L'EN-TÊTE** : le titre `text-h3`, puis une phrase en 13 px `--color-text-2`, `max-w-[72ch]`, qui dit ce qu'est un
  prompt et où il paraît : « Votre assistant (Claude, ChatGPT) propose ces textes depuis le connecteur MCP du CRM. Choisi,
  un prompt est inséré dans la conversation comme votre message. »
- **UNE LISTE PLATE** (`ul`, §5.13), dans l'ordre du titre. Chaque ligne porte le **titre** en `font-medium`, puis
  l'**identifiant** en monospace 13 px `--color-text-2` — c'est le nom que l'assistant montre, une donnée technique (§2) —,
  puis la **description** en 13 px `--color-text-2`, sur toute la largeur, à la ligne si besoin. Le texte n'est pas montré
  dans la liste : il est long, et il s'ouvre avec « Modifier ». **« Modifier » et « Supprimer »**, discrets compacts,
  toujours visibles (§5.13).
- **« NOUVEAU PROMPT »**, primaire avec `Plus`, ouvre la fiche **dans le flux**, en tête de liste ; « Modifier » l'ouvre à la
  place de la ligne. Quatre champs, chacun avec son libellé :
  - **« Titre »**, une ligne, `max-w-[48ch]` ;
  - **« Identifiant »**, une ligne en monospace, `max-w-[48ch]`, avec son aide en 13 px `--color-text-3` : « Lettres
    minuscules, chiffres et tirets. C'est le nom que l'assistant affiche, par exemple creer-une-affaire. » ;
  - **« Description »**, une zone de 2 lignes, `max-w-[72ch]`, aide : « Une phrase qui dit à quoi sert le prompt.
    L'assistant et la personne la lisent dans la liste. » ;
  - **« Texte du prompt »**, une zone de 12 lignes, `max-w-[72ch]`, aide : « Inséré dans la conversation comme le message de
    la personne. Décrivez les étapes et nommez les outils du connecteur (crm_search, crm_card_get…). »
  « Enregistrer » et « Annuler » ; `Échap` referme ; le focus entre dans « Titre » et revient à la commande qui a ouvert la
  fiche (§5.13). Aucune garde de saisie ne double une contrainte de la base (§5.34) : les bornes sont des `maxLength`.
- **« SUPPRIMER » OUVRE UNE CONFIRMATION DANS LE FLUX** (§5.13), sous la ligne : « Supprimer le prompt « {titre} » ? », et
  « Il disparaît du connecteur pour tout l'espace. Il ne se restaure pas. » La confirmation est le composant partagé
  `ConfirmationArchivage`, dont le bouton reçoit ici le libellé **« Supprimer »** (une propriété facultative, le libellé
  d'archivage restant le défaut) : même surface, même bouton aux jetons de danger, même focus. `Échap` referme.
  *Précisé au code de T3 (2026-11-17)* : **après une suppression, le focus va à « Nouveau prompt »** — la ligne disparaît
  avec sa commande. Défaut trouvé par la preuve au clavier : le focus partait au bouton de la ligne, puis au document.
- **LES REFUS** sont dits **sous les champs** de la fiche, ou dans la confirmation, `role="alert"`, aux jetons de danger
  doux (§5.13) : « Un prompt de cet espace porte déjà cet identifiant. », « Vérifiez la forme : identifiant en lettres
  minuscules, chiffres et tirets, de 2 à 40 caractères ; titre, description et texte non vides. », « Réservé aux
  administrateurs de l'espace. ». La saisie est gardée, le focus revient au premier champ.
- **LES COMMANDES REFUSÉES** (§5.59) : qui n'administre pas l'espace voit « Nouveau prompt », « Modifier » et « Supprimer »
  rendues, `disabled`, et le motif générique de l'administration posé en tête, leur description accessible. Pendant la
  lecture de la capacité, éteintes sans motif.
- **ÉTATS** (§5.8) : squelette ; erreur avec « Réessayer » ; l'état vide « Aucun prompt. », « Ajoutez un parcours guidé
  pour votre assistant. » ; l'enregistrement et la suppression annoncés dans une région vivante (« Prompt « {titre} »
  enregistré. », « Prompt « {titre} » supprimé. »).
- **RESPONSIVE** (§7) : les commandes passent sous le titre sous `md` ; la fiche prend la largeur ; l'identifiant passe à
  la ligne sans être tronqué ; la page ne défile jamais horizontalement.
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : `Plus` et `TriangleAlert` sont réemployées.

### 5.105 Les organisations : rechercher, filtrer, trier, « Afficher plus », et leurs tracks — `CRM-152`

*Écrit le 2026-11-18, avant le code (décisions 931 et 936) ; lecture ciblée : §1 à §4, §6 à §12, §5.9, §5.5 bis, §5.64,
§5.92, §5.97, §5.98.* Ce que la liste lit, filtre et trie est spécifié par `docs/SPEC-organisations.md` §8 ; ces règles ne
disent que de quoi elle a l'air.

- **UNE BARRE DE FILTRES AU-DESSUS DU TABLEAU** (§5.64), sous « Nouvelle organisation » : la forme de celle de la vue liste
  (§5.9, §5.92) — des contrôles à **libellé visible** en 13 px `--color-text-2`, cibles de 40 px, `flex-wrap`, un sous
  l'autre sous `md`.
  - **« Rechercher »**, un champ `type="search"`, **sans bouton** : la liste suit la frappe après 300 ms. Une aide `sr-only`
    dit « Nom, domaine ou site web ». C'est l'écart à la vue liste, dont la recherche attend sa validation : ici, chaque
    requête est légère et paginée (décision 936).
  - **« Tracks »**, un bouton secondaire qui déplie, **dans le flux, sous la barre**, un panneau de cases (le patron du
    §5.92) : une case de 24 px par track de l'espace, son nom et sa pastille de couleur (§5.5 bis), dans l'ordre de la
    barre latérale ; cocher filtre aussitôt — aucun « Appliquer ». Le bouton dit le nombre coché, « Tracks (2) », porte
    `aria-expanded` et `aria-controls` ; `Échap` replie et rend le focus au bouton.
  - **« Recettes »**, un `select` : « Toutes les organisations », « Avec recettes », « Sans recettes ».
  - **« Effacer les filtres »**, bouton discret, paraît dès qu'un filtre est posé ; jamais en double avec l'état vide.
- **LE TRI SUIT LE §5.9** : un `button` dans les en-têtes « Nom » et « Contacts », `aria-sort` sur le `th`, l'icône
  `ArrowUp`, `ArrowDown` ou `ArrowUpDown` avec le libellé. « Réel sur prévu », « Tracks », « Domaine » et « Site web » ne se
  trient pas (décision 936) : leur en-tête reste un texte.
- **LA COLONNE « Tracks », APRÈS « Nom »** : les noms des tracks séparés par « · », une ligne en ellipse, la liste entière
  en `title` (§5.9). Pas de pilules : une ligne de tableau se balaye, et des pilules en rangée tiendraient mal sur une ligne.
  Sans track, la cellule est vide (§5.9).
- **« AFFICHER PLUS » REMPLACE LA PAGINATION DU §5.9** (décision 936) — l'écart est voulu, le patron des envois (§5.98) :
  sous le tableau, « 50 sur 132 » en 13 px `--color-text-2`, `tabular-nums`, puis le bouton secondaire compact « Afficher
  plus », absent quand tout est rendu. Pendant la lecture, il dit « Chargement… », `aria-busy` ; les lignes s'ajoutent, le
  focus reste sur lui, et la région vivante dit « 50 organisations de plus ». Une erreur s'écrit sous lui, `role="alert"`,
  avec « Réessayer ». *Précisé au code (T2)* : quand la dernière page le fait disparaître, le focus passe au lien de la
  première organisation ajoutée, jamais au corps du document.
- **LE TABLEAU TIENT DANS SON CADRE** (décision 940, 2026-11-18 ; *révise la limite constatée en capture à T2 et T4*, où il
  débordait dès 1440 px sur la liste entière) :
  - **des colonnes de largeur fixe** — `table-fixed` et un `colgroup` : Nom 17 %, Tracks 17 %, Domaine et site web 25 %,
    Contacts 12 %, Réel sur prévu 29 % ; une cellule trop longue se tronque en ellipse, son texte entier en `title` (§5.9) ;
  - **« Domaine » et « Site web » partagent une colonne**, « Domaine et site web » : le domaine puis le site, chacun sur sa
    ligne, en `code` 13 px `--color-text-2`, alignés à droite (§2) ; une valeur absente n'a pas de ligne. Deux colonnes
    techniques côte à côte prenaient 450 px. **Révise le §5.64** (« Domaine » et « Site web » en deux colonnes) ;
  - **« Réel sur prévu » empile** ses montants au-dessus de sa barre (§5.97, révisé) ;
  - **une largeur minimale de 864 px** (`min-w-[54rem]`) : de 900 à 1440 px, le tableau tient sans défiler ; à 390 px, il
    défile dans son cadre, avec son indice (§7, §12.6) — la page, jamais. La preuve E2E le mesure à chaque palier et à
    1280 px, sur la liste entière.
- **L'ÉTAT VIDE SOUS LES FILTRES** : « Aucune organisation ne correspond à ces filtres », avec « Effacer les filtres »
  (§5.8) ; le vide de l'espace reste celui du §5.64.
- **UNE RELECTURE NE VIDE PAS LE TABLEAU** : changer un filtre garde les lignes affichées, atténuées par `aria-busy` sur le
  tableau, jusqu'à la réponse — aucun squelette au-delà du premier chargement (§5.64).
- **LA FICHE PORTE UNE LIGNE « Tracks »** dans sa liste de définitions, après « Site web » : chaque track en **pilule** du
  §5.5 bis, lien vers sa vue, `flex-wrap` ; aucun, « Aucun track » en 13 px `--color-text-2`.
- **Aucune couleur, aucun jeton nouveau ; aucune icône nouvelle** : `ArrowUp`, `ArrowDown`, `ArrowUpDown` du §5.9.

### 5.106 Réorganiser les channels depuis la barre d'onglets — `CRM-154`

*Écrit le 2026-11-18, avant le code (décisions 935 et 938 ; lecture ciblée : §1 à §4, §5.1 à §5.2 bis, §5.8,
§5.13, §5.55, §5.59, §6 à §12).* Ce que les gestes envoient est spécifié par `docs/SPEC-administration-arborescence.md`
§15 ; ces règles ne disent que de quoi ils ont l'air.

- **« Réorganiser »** a la forme de « Nouveau channel » (§5.55) : un **lien**, pas un onglet — aucune bordure basse,
  jamais `aria-current` —, icône Lucide `ArrowLeftRight` 16 px `aria-hidden` suivie du libellé, texte `--color-text-2`,
  survol `--color-hover`, `--radius-sm`, hauteur `--size-target`. Il suit « Nouveau channel », avant le filet des entrées
  transverses (§4). Rendu à tous (décision 938) ; absent quand le track a moins de deux channels.
- **La poignée** est un `button` discret dans l'élément de liste de l'onglet, **avant** le lien — jamais dedans (un
  élément interactif ne s'imbrique pas dans un autre) : icône `GripVertical` 16 px `aria-hidden`, `--color-text-3`, cible
  **40 × 40 px** (§8), survol `--color-hover`, curseur `grab` (`grabbing` pendant le glisser), focus visible (§8). Son nom
  accessible dit le geste et l'objet : « Déplacer « {channel} » ». **Toujours visible** quand elle est rendue, jamais au
  survol seul (§5.13). La bordure basse de l'onglet actif reste sous le **lien**, la poignée n'en porte pas (§12.1).
- **Saisie au clavier** : la poignée saisie porte `aria-pressed="true"` et un fond `--color-brand-soft-strong`, l'icône
  `--color-brand` — *révisé au code (T4), vu en capture* : le fond à 10 % (`--color-brand-soft`) ne se détachait pas du
  fond teinté de la barre (`--color-bg`), et l'état se confondait avec le seul focus ; le 22 % est le jeton du §1 pour
  un fond doux posé sur une surface déjà teintée. L'onglet saisi garde son libellé et sa bordure — l'état ne repose pas
  sur la seule couleur, l'annonce et `aria-pressed` le portent aussi (§1, §8). Les consignes sont une description
  `sr-only` liée par `aria-describedby`.
- **Pendant un glisser à la souris**, l'onglet tiré garde sa place, atténué par un fond `--color-hover` (jamais une
  opacité qui rendrait son texte illisible) ; **le repère d'insertion** est un trait vertical de 2 px `--color-brand`,
  pleine hauteur de la barre, entre deux onglets. L'état de survol est **unique pour la barre** et la fin du glisser
  l'éteint — la règle mesurée du §5.2 bis, tenue ici pour la même raison.
- **Pendant l'appel**, les poignées sont désactivées (lisibles, §8) et la barre porte `aria-busy` ; aucune animation de
  chargement.
- **Le refus** s'écrit **sous la barre**, sur une ligne : alerte `--color-danger-soft` / `--color-danger-on-soft`,
  `--radius-sm`, rembourrage `--spacing-2` `--spacing-3`, `role="alert"`, icône `TriangleAlert` 16 px `aria-hidden` ; il
  s'efface au geste suivant ou en quittant le track.
- **Les annonces** passent par la région vivante de la barre (§8) : saisi, chaque rang, posé, annulé, enregistré.
- **Responsive** : la barre défile déjà dans son conteneur (§12.6) ; la poignée ajoute 40 px par onglet, et la barre
  porte toujours `.indique-debordement-x`. **Sur un écran tactile** (`(hover: hover) and (pointer: fine)` faux), la
  poignée n'est pas rendue ; « Réorganiser » l'est.
- **Écart borné au §5.59** (décision 938) : pour qui n'administre pas, la poignée **n'est pas rendue**, au lieu d'être
  désactivée — un glisser n'a pas de forme désactivée — ; le lien « Réorganiser », rendu à tous, garde le geste visible,
  et l'arborescence dit le motif.
- **Dans l'arborescence**, `?track=` déplie le track demandé et pose le focus sur son bouton de dépliage (§5.13) ; aucune
  règle visuelle nouvelle.
- **Aucune couleur, aucun jeton nouveau** ; deux icônes nouvelles dans ces écrans, `ArrowLeftRight` et `GripVertical`.

### 5.107 Les catégories et le fil de commentaires d'une organisation — `CRM-153`

*Écrit le 2026-11-18, avant le code ; lecture ciblée (décision 939) : §1 à §4, §6 à §12, §5.10, §5.44, §5.64, §5.73, §5.97,
§5.103, §5.105.* Ce que les écrans lisent et écrivent est spécifié par `docs/SPEC-organisations.md` §9 ; ces règles ne
disent que de quoi ils ont l'air. **La grammaire est celle des étiquettes d'une affaire (§5.73) et du fil d'une affaire
(§5.10), reprise sans écart** (§5.29 bis).

- **LA PILULE DE CATÉGORIE** est la pilule compacte des étiquettes (§5.73) : `rounded-full`, `text-xs`, `font-medium`, le
  point de tête puis le nom, aux jetons doux de sa couleur. Archivée, elle garde sa pilule ; son nom accessible et son
  infobulle disent « {nom}, catégorie archivée ».
- **DANS LA LISTE** (décision 942) : **sous le nom**, dans la cellule « Nom », une ligne `flex-wrap gap-1` de **trois
  pilules au plus**, dans l'ordre du nom, puis une pilule neutre « +{n} » dont le nom accessible et l'infobulle énumèrent
  les autres (§5.73). Une organisation sans catégorie n'a pas de ligne vide. **Aucune colonne de plus** : le tableau tient
  toujours de 900 à 1440 px (§5.105, décision 940) ; la cellule « Nom » perd sa troncature d'une ligne pour porter deux
  lignes, le nom restant tronqué en ellipse.
- **LE FILTRE « Catégories »** : le bouton et le panneau de cases du filtre « Tracks » (§5.105), après lui ; « Catégories
  ({n}) » quand des cases sont cochées ; les archivées suivent les actives, suffixées « (archivée) ». Il n'est rendu que si
  l'espace a au moins une catégorie, ou qu'un filtre posé par l'adresse doit pouvoir se retirer.
  *Précisé à l'écriture du code (T4, 2026-11-18, captures `docs/captures/CRM-153/liste-*`)* :
  - **un seul panneau ouvert à la fois** (§5.28) : ouvrir « Catégories » replie « Tracks », et inversement ; `Échap` rend
    le focus au bouton du panneau replié ;
  - **une catégorie inconnue de l'adresse en est retirée**, comme un track inconnu ; une archivée reste et filtre ;
  - **le nom accessible de « +n » s'accorde par clé** (§10) : « Une autre catégorie : … », « 2 autres catégories : … » ;
  - **constaté, soumis au responsable (INC-362)** : à 17 % de la largeur (décision 940), trois pilules ne tiennent pas sur
    une ligne et passent à la ligne — la rangée grandit jusqu'à quatre lignes au lieu de deux. Le tableau tient dans son
    cadre de 900 à 1440 px, 1280 compris, et rien n'est tronqué.
- **SUR LA FICHE** : une ligne « Catégories » dans la liste de définitions, après « Tracks », les pilules en `flex-wrap` ;
  aucune, « Aucune catégorie » en 13 px `--color-text-2`. Sous elle, la commande **« Catégories »**, secondaire compacte,
  icône `Tags`, `aria-expanded`, qui ouvre **dans le flux** le panneau du §5.73 : un `fieldset` « Catégories de cette
  organisation », une case native de 24 px par catégorie active, la pilule pour libellé, puis les archivées encore posées,
  qui se décochent seulement. Chaque case écrit au clic, reste active et `aria-busy` pendant l'appel, revient si la base
  refuse, son refus écrit dessous `role="alert"`. « Fermer » et `Échap` referment, le focus revient à la commande.
  Refusée (§5.59), les cases sont `disabled`, le motif de l'édition en tête du panneau.
- **LE FIL** : un bloc « Commentaires » après « Contacts », titre `h2` comme ses voisins. **Le panneau du §5.10 tel
  quel** — ordre croissant, carte discrète, en-tête avatar, nom et date, « modifié », pierres tombales, actions de l'auteur
  sur leur ligne, modération distincte, composeur en bas — et **le sélecteur de mentions du §5.44**. Un commentaire porte
  l'ancre `commentaire-{id}` : la notification y mène, et le commentaire visé reçoit le focus. **Écart au §5.10** : le
  composeur suit la capacité d'éditer l'espace (§5.59, plus récent que le §5.10) — refusé, il est rendu `disabled` avec le
  motif, au lieu d'être offert puis refusé. États (§5.8) : squelette, erreur avec « Réessayer » dans le bloc seul, vide
  « Aucun commentaire pour le moment. ».
- **RÉGLAGES ▸ CATÉGORIES D'ORGANISATIONS** : la forme de Réglages ▸ Étiquettes (§5.73) et ▸ Pastilles des mails (§5.103),
  **sans descriptif** ; « Nouvelle catégorie », primaire ; « Modifier », « Archiver », discrets compacts ; une archivée
  porte « Archivée » et ne garde que « Désarchiver » ; « Afficher les archivées ». **Archiver sans confirmation**, comme
  une étiquette : rien de différé. Un nom pris est refusé sous le champ, et nomme « Afficher les archivées » quand une
  archivée le porte. L'écran se lit par tout membre ; ses commandes suivent la capacité d'administrer (§5.59). Vide :
  « Aucune catégorie. », avec « Nouvelle catégorie ».
  *Précisé à l'écriture du code (T2, 2026-11-18, captures `docs/captures/CRM-153/categories-reglages-*`)* :
  - **l'entrée de l'index vient juste après « Étiquettes »**, un lien pour tout membre ;
  - **le focus après un archivage** va à « Nouvelle catégorie », l'ancre qui survit (§5.29), quand la ligne quitte la
    liste ; il reste sur la commande de la ligne quand celle-ci demeure (archivées affichées, ou désarchivage) ;
  - **un refus d'archivage ou de désarchivage** se lit dans la ligne, `role="alert"` (§5.13) ;
  - **sous `md`, les commandes d'une ligne prennent toujours leur propre rangée** : repliées au gré de la longueur du nom,
    deux lignes voisines n'avaient plus la même hauteur (vu en capture à 390 px, la règle du §5.99) ; la preuve des
    paliers mesure la hauteur des lignes.
- **LA NOTIFICATION** : la ligne de la boîte (§5.45) reprend celle d'une mention d'affaire, le sujet étant l'organisation :
  « {auteur} vous a mentionné à propos de {organisation} ».
  *Précisé à l'écriture du code (T3, 2026-11-18, captures `docs/captures/CRM-153/fiche-*`, `notification-organisation-1440`)* :
  - **la ligne de la notification** porte, sous l'extrait, le nom de l'organisation en lien vers sa fiche — à la place du
    titre de l'affaire —, et aucune pilule « Track › Channel » : une organisation n'en a pas ;
  - **décocher une catégorie archivée la retire du panneau**, et le focus revient à la première case, à défaut à
    « Fermer » — laissé sur le document, `Échap` ne refermait plus le panneau (trouvé par la preuve E2E au clavier) ;
  - **la commande « Catégories » étant éteinte quand la base refuse l'édition**, le panneau ne s'ouvre pas : la ligne
    garde ses pilules, et la commande cite le motif de la fiche ;
  - **le sélecteur de mentions dit, vide, « Personne d'autre n'est membre de cet espace. »** : son texte nomme l'objet
    commenté (propriété `cleVide`, l'affaire gardant le sien).
- **Aucune couleur, aucun jeton, aucune icône nouveaux** : `Tags` est réemployée pour le même geste.

### 5.108 Les pastilles en filtres rapides dans l'inbox — `CRM-155`

*Écrit le 2026-11-18, avant le code, après lecture des sections ciblées par la décision 948, non intégrale : §1 à §4, §6 à
§12, §5.3 quinquies, §5.4 à §5.4 quinquies, §5.5 à §5.8, §5.11, §5.29 bis, §5.51, §5.73, §5.103.* Ce que le filtre retient
et ce que l'adresse porte est spécifié par `docs/SPEC-mail-subsystem.md` §31.12 ; ces règles ne disent que de quoi il a
l'air. **Remplace le filtre « Pastille » du §5.103** (sa liste déroulante est retirée) ; le reste du §5.103 est inchangé.

- **UN BLOC À PART, EN TÊTE DE LA LISTE**, au-dessus de la rangée d'action (§5.4 quinquies), séparé des fils par une
  bordure basse `--color-border`, rembourrage 8 px vertical et 12 px horizontal, comme la rangée. Il ouvre sur son
  libellé visible, « Filtrer par pastille », en 13 px `--color-text-2`, qui nomme le groupe (`role="group"`,
  `aria-labelledby`). La rangée d'action ne garde que des commandes ; elle reste celle de « Tout marquer comme lu », et
  de la sélection de `CRM-156` (§5.109).
- **LA BASCULE DE PASTILLE est la bascule de la barre de filtres du fil (§5.11)**, reprise sans écart : un bouton
  `aria-pressed`, jamais une case — il n'appartient à aucun formulaire et ne se soumet pas —, `rounded-full`, hauteur
  `--size-target`, `text-sm`, rembourrage 12 px ; éteinte, bordure `--color-border` sur `--color-surface`, texte
  `--color-text-2` ; active, `--color-brand-soft`, bordure et texte `--color-brand`, **graisse moyenne** — la teinte seule
  ne distinguait pas assez les deux états (§5.11). Elle porte **le point de tête** de la pastille (§5.73, à la couleur
  de la pastille) puis son nom : la couleur de la pastille la fait reconnaître, l'état se lit à la forme. **Toutes
  éteintes à l'arrivée**, sauf celles que l'adresse active.
- **À LA LIGNE, JAMAIS TRONQUÉES** (décision 948) : `flex-wrap gap-2`, toutes visibles ; neuf pastilles prennent trois
  lignes dans la colonne de 360 px, et c'est assumé — un défilement horizontal cacherait des filtres, un « +n » en
  ferait chercher.
- **LE VOLET « PASTILLES ARCHIVÉES »**, sous les bascules : une commande discrète compacte, icône `ChevronRight`
  repliée et `ChevronDown` dépliée (`aria-hidden`), libellé « Pastilles archivées ({n}) », `aria-expanded` et
  `aria-controls`. **Replié par défaut** ; déplié, il porte un second groupe de bascules, de même forme, nommé
  « Pastilles archivées », chaque nom accessible et infobulle disant « {nom}, pastille archivée » (§5.103). Absent si
  l'espace n'a aucune archivée. Ouvert d'office à l'arrivée sur une adresse qui active une archivée.
- **« TOUTES LES PASTILLES »**, discrète compacte, sur la ligne du volet, à droite ; rendue quand au moins une bascule est
  active, absente sinon — un geste sans effet ne s'offre pas (§5.4 quinquies). Le focus passe alors à la première
  bascule, pour ne pas se perdre avec la commande qui disparaît.
- **LE VIDE** (§5.8, §5.51) : à une pastille, le texte du §5.103 ; à plusieurs, « Aucun message ne porte l'une des
  pastilles « A » ou « B » dans ce dossier. », avec « Toutes les pastilles ». Les noms sont entre guillemets à espaces
  insécables (§5.51).
- **AU CLAVIER** : chaque bascule est un arrêt de `Tab` ; `Espace` et `Entrée` la basculent ; le focus reste dessus après
  le geste, la liste se relit derrière. Aucune annonce de plus : `aria-pressed` dit l'état, et le compte de fils ne
  change pas de nature.
- **RESPONSIVE** (§7) : le bloc prend la largeur de la colonne, ou de l'écran dans la pile sous 1024 px ; la page ne
  défile jamais horizontalement.
- **Aucune couleur, aucun jeton, aucune icône nouveaux** : `ChevronRight` et `ChevronDown` portent déjà le dépliage
  (§5.31 bis, §5.101) ; elles le portent ici aussi.
- *Complété par `CRM-159` (§5.111)* : la bascule d'une pastille **cachée** porte `EyeOff` et le dit dans son nom
  accessible ; une mention sous la liste compte les fils masqués.


### 5.109 La sélection et les actions groupées de l'inbox — `CRM-156` T3

*Écrit le 2026-11-18, avant le code, après relecture intégrale de ce document le même jour (décisions 944, 946 et 949).* Ce
que la sélection désigne, ce que la base compte et fait est spécifié par `docs/SPEC-mail-subsystem.md` §32.2 à §32.6 ; ces
règles ne disent que de quoi l'écran a l'air. Les ajouts de la décision 945 — filtre par expéditeur, transfert, blocage,
contacts — sont écrits avec T4, dans ce paragraphe.

- **UNE CASE PAR FIL, À GAUCHE DE SA LIGNE** : la case native de 24 px, accent `--color-brand` (§5.7 bis), dans la ligne du
  fil mais **hors de son bouton** — un contrôle ne s'imbrique pas dans un autre (§5.106) ; la ligne devient une rangée
  `flex`, la case centrée verticalement dans une cible de `--size-target` de large, le bouton du fil prenant le reste. Nom
  accessible « Sélectionner le fil {objet} ». Cocher n'ouvre pas le fil ; ouvrir ne le coche pas. La ligne cochée garde son
  aspect : la case dit l'état (§1), et le fond `--color-brand-soft` reste celui du fil **ouvert** (§5.4) — deux repères
  pour deux choses.
- **LA RANGÉE D'ACTION** (`inbox-rangee-action`, sous le bloc des filtres de `CRM-155`, §5.108) est rendue dès qu'elle porte
  quelque chose : un fil non lu affiché (« Tout marquer comme lu », §5.4 quinquies), un filtre explicite (« Tout
  sélectionner »), ou une sélection. **« Tout sélectionner »**, discret compact, à gauche, n'est rendu que sous un filtre
  explicite — une pastille au moins, « Seulement moi » appliqué, plus tard l'expéditeur (§32.3) ; cocher un fil reste
  toujours possible.
- **AVEC UNE SÉLECTION, LA RANGÉE DEVIENT LA BARRE D'ACTIONS GROUPÉES**, à la même place, sur une ligne qui se replie :
  - **le compte**, en 14 px `font-medium` `--color-ink`, dans une région `role="status"` : « 3 fils sélectionnés » (accord
    par clé, §10) ; sous « Tout sélectionner », « Tout le filtre : 128 fils (412 messages) », lu en base
    (`inbox_bulk_count`), « Comptage… » pendant la lecture ;
  - **« Désélectionner »**, discret compact ;
  - **un `select` « Action »** à libellé visible (§5.7), option vide en tête « Choisir une action », puis les actions en
    `optgroup` traduits — « Lecture » (Marquer comme lu, Marquer comme non lu), « Classement » (Classer dans une affaire,
    et dans le dossier d'une affaire, Retirer de l'affaire), « Pastilles » (Poser une pastille, Retirer une pastille,
    Réévaluer les pastilles), « Sommeil » (Mettre en sommeil, Réveiller), « Suppression » (Supprimer ici, Supprimer
    partout) — ; un `select` et non une rangée de boutons : onze commandes dans la colonne de 360 px prendraient cinq
    lignes, et la liste se lirait sous elles ;
  - **« Continuer »**, secondaire compact, désactivé tant qu'aucune action n'est choisie (un état de la saisie, §5.50). Le
    choix seul n'ouvre rien : au clavier, les flèches parcourent un `select` fermé, et chaque pas ouvrirait un panneau.
  - **Une action qu'une capacité refuse** (§5.59 ; les pastilles, la réévaluation suivent la capacité d'**éditer
    l'espace**, §5.103) reste une option, **désactivée**, son libellé suivi de « — non permis » : une `option` native ne
    porte ni teinte ni description, et le mot dit l'état (§5.26). Les refus que l'écran ne peut pas prévoir — une affaire
    qu'on n'écrit pas, une boîte d'autrui — sont dits par le compte rendu.
- **LA CONFIRMATION**, une pour chaque action (décision 946), **dans le flux, sous la barre**, au-dessus des fils — jamais en
  modale (§5.13). Bloc bordé `--color-border`, `--radius-sm`, rembourrage 12 px, `role="group"` nommé par l'action. Il dit
  la question avec les nombres lus en base — « Marquer comme lus 3 fils (7 messages) ? » —, porte l'argument quand l'action
  en a un, puis « Annuler » (secondaire) et le bouton d'action (primaire ; **destructif** pour les deux suppressions, icône
  `Trash2`, §5.102). La phrase de conséquence des suppressions reprend celles de `CRM-151` (§5.102) ; **la case « Ne plus
  demander pendant 1 heure » n'y figure pas** (décision 946). Le focus entre sur le premier contrôle de l'argument, à
  défaut sur « Annuler » ; `Échap` et « Annuler » referment et rendent le focus au `select`. Le comptage en échec se dit
  dans le bloc, `role="alert"`, avec « Réessayer », et le bouton d'action reste désactivé : on ne confirme pas un nombre
  qu'on n'a pas lu.
  - **L'argument** : l'affaire, par le sélecteur cherchable de `CRM-137` (§5.94), sa case « Expéditeur connu » décochée à
    l'ouverture — une sélection mêle des expéditeurs ; la pastille, un `select` des pastilles actives, option vide en tête
    (§5.22) — pour « Retirer une pastille », les archivées aussi, suffixées « (archivée) » ; l'échéance du sommeil, les
    quatre échéances usuelles en boutons discrets puis le champ d'échéance et son bouton — le panneau du sommeil d'un fil
    (§5.3 septies), réemployé : choisir une échéance usuelle **la choisit** et ne confirme pas, le bouton d'action le
    fait.
- **PENDANT L'ACTION**, par paquets (décision 949) : les commandes du bloc sont inactives, le bouton d'action dit
  « Traitement… », `aria-busy` ; sous lui, la **jauge** du §5.29 — 6 px, fond `--color-brand-soft`, remplissage
  `--color-brand`, `aria-hidden`, largeur pleine —, et le texte qui porte tout (§5.97), « 2 000 messages traités sur
  5 000 », en 13 px `--color-text-2`, `tabular-nums`, dans une région `role="status"`. Aucune annulation : une action
  groupée ne s'annule pas (décision 945).
- **LE COMPTE RENDU** remplace la confirmation, à la même place, et reste jusqu'au geste suivant ou à « Fermer » (discret
  compact) : en `role="status"`, un titre `h3` qui nomme l'action — « Marquer comme lu » —, puis l'issue, « Fait : 7
  messages. » ou « Fait : 2 fils. » pour le sommeil — *précisé au code* : une phrase par action, « 7 messages marqués comme
  lus. », demandait d'accorder le participe au nombre, ce que le §10 ne construit pas ; le titre et « Fait : » le portent —,
  puis, s'il y a des refus, « {k} refusés : » suivi d'une liste, une ligne par motif, son nombre et sa phrase traduite par
  le dictionnaire de l'action unitaire, en 13 px `--color-text-2` : un refus d'un message n'est pas une panne de l'écran.
  **Un paquet en échec** (une panne) passe le bloc en alerte, `role="alert"`, `--color-danger-soft` /
  `--color-danger-on-soft` : « Action interrompue : {d} messages traités avant l'arrêt ; le reste n'a pas changé. ». Après
  l'issue, la sélection est vidée, la liste et l'arborescence sont relues sans squelette (§5.29 tranche 2 c), et le focus
  va au titre du compte rendu (`tabIndex=-1`) : la barre qui le portait a disparu (§5.13).
- **LE RETOUR DU FOCUS APRÈS « Annuler » EST DIFFÉRÉ D'UN TOUR DE RENDU** (§5.25) — *trouvé par la preuve unitaire* : pendant
  la confirmation, le `select` est désactivé et refusait le focus, qui retombait sur le document.
- **LE LISERÉ « non lu » ET LE FOND DU FIL OUVERT PORTENT SUR LA LIGNE ENTIÈRE**, case comprise (§5.4 quinquies) : posés sur
  le seul bouton, le liseré serait tombé entre la case et le texte.
- **DANS LA CORBEILLE** (§5.102), une case par **message**, de même forme, dans la ligne, avant l'objet ; « Tout
  sélectionner » n'y existe pas (aucun filtre) ; la barre porte le compte, « Désélectionner » et **« Restaurer »**
  (secondaire compact, `ArchiveRestore`), qui ouvre la même confirmation, non destructive (§5.16 : le geste qui répare).
- **SOUS `lg`**, la pile du §5.4 garde la barre en tête de la liste ; sous `md`, la barre se replie, le `select` prend la
  largeur, et les boutons de la confirmation passent l'un sous l'autre, le destructif en dernier (§5.102). La page ne
  défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton, aucune icône nouvelle** : `Trash2` et `ArchiveRestore` gardent leur geste (§5.102).

### 5.109 bis Le filtre par expéditeur, le transfert, le blocage et les contacts depuis l'inbox — `CRM-156` T4

*Écrit le 2026-11-18, avant le code, sur la relecture intégrale de ce document faite le même jour pour le §5.109 (décisions
945 et 947).* Ce que les gestes envoient et refusent est spécifié par `docs/SPEC-mail-subsystem.md` §32.7 à §32.10 ; ces
règles ne disent que de quoi ils ont l'air. Tout ce que le §5.109 pose vaut sans être répété.

- **LE FILTRE PAR EXPÉDITEUR.**
  - **Le poser** : dans l'en-tête du message ouvert, après la ligne « De : {adresse} », la commande **« Filtrer sur cet
    expéditeur »**, discrète compacte, icône Lucide **`ListFilter`** — qui ne sert aucun autre objet (§9). Elle porte la clé
    `expediteur` dans l'adresse et garde le dossier.
  - **Le montrer et le retirer** : sous le bloc des filtres de `CRM-155` (§5.108), une ligne à part, rembourrage 8 × 12 px,
    bordure basse `--color-border` : « Expéditeur : » en 13 px `--color-text-2`, puis l'adresse en `code` (§2), puis le
    bouton discret compact **« Retirer le filtre »**, icône `X` (§5.58 : le signe de fermeture d'une petite surface). Le focus
    passe ensuite à la commande « Tout sélectionner » si elle reste, sinon au titre de la liste.
  - **Le vide sous ce filtre** : « Aucun message de « {adresse} » dans ce dossier. », avec « Retirer le filtre » (§5.51).
- **LE TRANSFERT** (§32.7).
  - **Dans le message ouvert** : **« Transférer »**, secondaire compacte, icône Lucide **`Forward`** — qui ne sert aucun autre
    objet —, dans la rangée de commandes (§5.102), **après « Pastilles », avant les suppressions** : le geste qui partage
    précède ceux qui retirent. Elle suit la capacité d'**éditer l'espace** (§5.59) et ouvre **dans le flux**, sous la rangée,
    un bloc bordé, `role="group"` nommé « Transférer ce message » : un `select` « Membre » à libellé visible, option vide en
    tête « Choisir un membre » (§5.22), les membres de l'espace du message par nom, la personne exceptée ; puis « Annuler »
    et **« Transférer »** (primaire, désactivé tant qu'aucun membre n'est choisi, §5.50). `Échap` referme ; le focus entre
    sur le `select` et revient à la commande. Il s'exclut avec le panneau « Pastilles » et les confirmations de suppression
    (§5.103).
  - **Les transferts du message** se lisent sous la ligne des pastilles, une ligne chacun en 13 px `--color-text-2` :
    « Transféré à {membre} par {auteur}, le {date} », la date en donnée technique (§2) ; « Compte supprimé » pour un profil
    détaché (§5.10). **« Retirer »**, discret compact, icône `X`, nom accessible « Retirer le transfert à {membre} », n'est
    rendu que pour l'auteur et le destinataire — la règle de la base, rendue par la donnée lue, pas par un rôle (§5.10). Un
    refus se dit sous la ligne, `role="alert"` ; le succès relit les transferts et s'annonce : « Transfert retiré. ».
  - **Dans la barre groupée** : l'option « Transférer à un membre » dans un groupe « Partage », et le même `select` dans la
    confirmation. Refusée par la capacité d'éditer, elle porte « — non permis » (§5.109).
- **LA NOTIFICATION `mail_transfer`** (§5.43) : la ligne de la boîte porte l'avatar et le nom de l'auteur, puis « vous a
  transféré 1 mail » ou « vous a transféré {n} mails » (accord par clé, §10), puis l'objet du premier mail en lien vers
  `/inbox?message=` — le lien est le titre, jamais la ligne entière (§5.43). Ni pilule d'affaire, ni d'organisation : un
  transfert n'en a pas. **Les préférences** (§5.45) gagnent la case « Recevoir les transferts de mails », sous celle des
  mentions, cochée par défaut, la phrase « Quand un membre vous transfère des mails de l'inbox. ».
- **BLOQUER L'EXPÉDITEUR** (§32.8).
  - **La commande** vit dans la rangée d'action (§5.109), à droite, **seulement quand le seul filtre actif est un
    expéditeur** et que la base consent l'administration de l'espace (§5.59) ; sinon elle n'est pas rendue — un geste qui
    vise l'expéditeur du filtre n'a pas d'objet sans lui. Discrète compacte, icône Lucide **`ShieldBan`**, qui ne sert aucun
    autre objet. Elle ne dépend pas d'une sélection : elle vise l'expéditeur, pas les fils cochés.
  - **La double confirmation**, dans le flux, sous la rangée (§5.13). Premier bloc : « Bloquer {adresse} ? », puis « {n} mails
    reçus de cette adresse iront à la corbeille de l'inbox, et ses prochains mails y arriveront directement. On le débloque
    dans Réglages ▸ Expéditeurs bloqués. » — {n} lu en base (`blocked_sender_impact`), accordé par clé —, « Annuler » et
    « Continuer » (secondaire). Second bloc, à la même place : « Confirmez le blocage de {adresse}. », « Annuler » et
    **« Bloquer {adresse} »** (**destructif**, `ShieldBan`). Le focus entre sur « Annuler » à chaque étape.
  - **L'issue** : le compte rendu du §5.109, titré « Bloquer l'expéditeur », « Fait : {n} mails mis à la corbeille. » ; le
    filtre est retiré, la liste relue.
- **RÉGLAGES ▸ EXPÉDITEURS BLOQUÉS**, après « Pastilles des mails » dans l'index : un lien pour tout membre — la liste se lit.
  La forme de Réglages ▸ Prompts du connecteur (§5.104) : titre, phrase « Les mails de ces adresses vont directement à la
  corbeille de l'inbox. », puis une liste plate — l'adresse en `code`, « Bloqué par {nom} le {date} » en 13 px
  `--color-text-2`, et **« Débloquer »**, discret compact, **sans icône** — `ShieldCheck` porte « Plateforme » (§5.56), et
  le §9 interdit qu'une icône serve deux objets. Il ouvre une confirmation courte dans le flux, sous la ligne : « Débloquer
  {adresse} ? Ses prochains mails arriveront de nouveau dans l'inbox. Ceux qui sont déjà dans la corbeille y restent. »,
  « Annuler » et « Débloquer » (primaire : le geste ne détruit rien, §5.16). Les commandes suivent la capacité
  d'administrer (§5.59). Vide : « Aucun expéditeur bloqué. », sans action — on bloque depuis l'inbox (§5.51).
- **CRÉER DES CONTACTS** (§32.10).
  - **Dans la barre groupée** : l'option « Créer des contacts » dans un groupe « Contacts ». Refusée par la capacité d'éditer,
    elle porte « — non permis ».
  - **La liste à vérifier** remplace la confirmation, dans le flux : un `fieldset` « Expéditeurs inconnus de la sélection »,
    une ligne par adresse — la case de 24 px **cochée** (§5.7 bis), l'adresse en `code`, le nombre de mails en 13 px
    `--color-text-2`, puis deux champs à libellé visible sur la même ligne qui se replie sous `md` : **« Nom »**, prérempli, et
    **« Organisation »**, prérempli du nom de l'organisation du domaine s'il y en a une, vide sinon, avec l'aide « Une
    organisation de ce nom est reprise, sinon créée. ». « Annuler » et **« Créer {n} contacts »** (primaire, désactivé à zéro
    case cochée). Aucun inconnu : « Tous les expéditeurs de la sélection sont déjà des contacts. », sans action.
  - **Le compte rendu** reprend les mots de l'import (§5.77) : « {n} contacts créés ; {k} ignorés ; {r} refusés. », puis une
    ligne par refus, l'adresse et son motif traduit.
- **SOUS `md`**, toutes ces lignes se replient, cibles conservées ; la page ne défile jamais horizontalement (§7).
- **Aucune couleur, aucun jeton nouveau. Trois icônes Lucide nouvelles — `ListFilter`, `Forward`, `ShieldBan`** —, chacune pour
  un seul objet (§9) ; `X` est reprise pour retirer.
- *Précisé le 2026-11-18 avec le code de T4, sur les captures observées.*
  - **Le bilan du blocage se rend au-dessus de la liste**, sous la rangée, et non dans la rangée : le filtre retiré relit
    la liste, et la rangée qui portait la commande disparaît avec lui. Son titre prend le focus (§5.13).
  - **Une date dans une phrase reste une donnée technique** (§2) : « Transféré à … le {date} » et « Bloqué par … le
    {date} » rendent la date dans un `<time>` monospace à chiffres tabulaires, la phrase restant une seule clé de
    traduction — jamais deux morceaux concaténés (§10).
  - **La ligne d'un expéditeur inconnu** garde sa case à côté de l'adresse : l'adresse et son nombre de mails se replient
    dans leur propre colonne. Défaut vu en capture : dans la colonne de liste, la case tombait seule sur sa ligne.

### 5.110 L'envoi impossible sans domaine, et la messagerie dans le guide — `CRM-157`

*Écrit le 2026-11-19, avant le code, après lecture des sections ciblées par la décision 953, non intégrale : §1 à §4, §6
à §12 ; §5.4, §5.4 sexies, §5.5, §5.7, §5.8, §5.13, §5.14, §5.17, §5.49, §5.51, §5.56, §5.59, §5.90.* Ce que les écrans
lisent et refusent est spécifié par `docs/SPEC-mail-subsystem.md` §33 et `docs/SPEC-onboarding.md` §11 ; ces règles ne
disent que de quoi ils ont l'air.

- **L'AVERTISSEMENT DU FORMULAIRE D'ENVOI** est le bandeau de consigne de la relecture d'un mail préparé (§5.90),
  repris : `role="note"`, `--color-accent-soft` et `--color-accent-on-soft`, icône `TriangleAlert` `aria-hidden` — une
  consigne, pas une erreur : la personne n'a rien fait de faux. Il vient **en tête du formulaire**, avant « Expédier
  depuis », et ne se ferme pas : il dit un état de l'espace, qui demeure tant que le domaine manque. Pour un
  super-administrateur, il porte le lien « Régler le domaine de l'espace » (§5.5, lien) ; pour les autres, la même phrase
  sans lien (§5.59).
- **« METTRE EN FILE » ÉTEINT** — *précisé au code : c'est le libellé de la commande dans les deux formes du formulaire* —
  suit la commande refusée du §5.59 : montée, `disabled`, lisible, jamais masquée ; sa description accessible
  (`aria-describedby`) est l'avertissement. Les champs restent actifs : on peut rédiger. **La phrase qui promet le retour
  des réponses, sous le formulaire, se tait** sans domaine : elle contredisait l'avertissement, vu en capture.
- **LES REFUS D'ENVOI** se disent sous les boutons, `role="alert"`, la saisie conservée (§5.4 sexies, §5.90), avec leurs
  textes propres (`docs/SPEC-mail-subsystem.md` §33.3). Aucun texte ne regroupe deux causes.
- **LE GUIDE** (§5.17, §5.49) gagne trois lignes de la même forme, et perd « Raccorder une boîte de réception ». L'étape
  du domaine porte son explication de l'alias dans son corps, en `--text-sm` comme les autres corps ; son action, pour
  qui n'est pas super-administrateur, est rendue **en texte** à la place du lien (§5.59), sans icône de lien. L'adresse
  d'exemple s'écrit en donnée technique (§2), monospace. *Précisé au code* : le texte « Un super-administrateur le règle
  dans Plateforme ▸ Espaces. » prend la place du lien, en `--text-sm` `--color-text-2`, au rang des liens des autres
  étapes ; la boîte système suit la capacité d'administrer (son lien devient le texte du §5.59 pour qui ne l'a pas),
  l'adresse d'expédition reste un lien pour tous.
- **Aucune couleur, aucun jeton, aucune icône nouveaux.**

### 5.111 Les pastilles cachées : la case des réglages, la bascule, la mention sous la liste et dans la palette — `CRM-159`

*Écrit le 2026-11-20, avant le code, après lecture des sections ciblées par la décision 958, non intégrale : §1 à §4, §6 à
§12, §5.4 quinquies, §5.7, §5.7 bis, §5.8, §5.11, §5.13, §5.29 bis, §5.51, §5.59, §5.73, §5.103, §5.108.* Ce qui est
masqué, compté et lu est spécifié par `docs/SPEC-mail-subsystem.md` §31.13 ; ces règles ne disent que de quoi il a l'air.
Complète le §5.103 (les réglages) et le §5.108 (les filtres rapides), sans rien en retirer.

- **UNE ICÔNE NOUVELLE, `EyeOff`** (Lucide, §9), pour un seul sens : **« ses mails sont masqués par défaut »**. Toujours
  `aria-hidden`, toujours accompagnée d'un mot : l'icône ne porte jamais l'état seule (§1). Elle n'existait pas : aucune
  icône du produit ne disait « caché ».
- **LA CASE « CACHÉE », DANS LA FICHE D'UNE PASTILLE** (§5.103, création et modification), après « Descriptif pour
  l'IA », avant « Enregistrer » : une case native de 24 px sur une ligne de `--size-target` (§5.7 bis), libellée
  **« Cacher ses mails dans l'inbox »**, avec son aide en `text-sm` `--color-text-3` — *précisé au code* : la taille de
  l'aide du descriptif, juste au-dessus —, reliée par `aria-describedby` :
  « Les fils qui portent cette pastille ne paraissent que si on l'active dans les filtres. Spam est cachée d'office. »
  **Décochée** dans une fiche neuve. Elle suit la capacité d'administrer l'espace, comme le reste de la fiche (§5.59).
- **LA LIGNE D'UNE PASTILLE CACHÉE**, dans la liste des réglages : après la pilule, la mention textuelle **« Cachée »**
  en 13 px `--color-text-2`, précédée d'`EyeOff` 14 px. *Précisé au code* : c'est un texte, et non le badge de
  « Archivée » (§5.13) — « cachée » est un réglage en vigueur, pas un état d'usure ; une pastille à la fois cachée et
  archivée porte les deux, la mention puis le badge.
- **LA BASCULE D'UNE PASTILLE CACHÉE**, dans les filtres rapides (§5.108) : la même bascule, sans autre teinte ; `EyeOff`
  12 px **après** le nom, et le nom accessible et l'infobulle disent « {nom}, pastille cachée » (« {nom}, pastille cachée
  et archivée » dans le volet). Activée, elle a l'état actif du §5.108 : c'est la seule chose qui montre ses fils.
  *Précisé au code* : une archivée qui **devient** active — par la mention — ouvre le volet « Pastilles archivées », pour
  qu'un filtre en vigueur ne soit jamais caché (§5.108) ; refermer le volet reste le choix de la personne.
- **LA MENTION SOUS LA LISTE** : après le dernier fil — ou sous l'état vide, qui garde son texte (§5.51) —, un bloc
  séparé des fils par une bordure haute `--color-border`, rembourrage 8 px vertical et 12 px horizontal. Une ligne par
  pastille, chacune **une commande discrète compacte** (§5.4 quinquies) : `EyeOff` 14 px puis « {n} fils masqués
  ({nom}) » (« 1 fil masqué ({nom}) » au singulier), en 13 px `--color-text-2`, le nom de la pastille entre parenthèses.
  Le clic, `Entrée` ou `Espace` active la pastille ; **le focus passe à sa bascule**, désormais active, dans les filtres
  rapides : la commande qui disparaît ne perd pas le focus. Le bloc n'est pas une région vivante : son compte se relit
  avec la liste et ne s'annonce pas. Absent quand aucun fil n'est masqué. Discret parce que c'est la règle qui fonctionne,
  pas une alerte : aucune couleur d'état.
- **DANS LA PALETTE DE RECHERCHE** : sous les résultats, la même ligne au compte de mails — « {n} mails masqués ({nom}) »
  —, `EyeOff` 14 px en tête. Pour une pastille de l'espace courant, c'est un lien vers l'inbox, la pastille activée, qui
  ferme la palette ; pour une pastille d'un autre espace, un texte qui nomme l'espace, « {n} mails masqués ({nom}, espace
  {espace}) », sans lien. Ces lignes ne sont pas des résultats : elles ne prennent pas part à la navigation par les
  flèches de la liste des résultats, et se joignent par `Tab`.
- **RESPONSIVE** (§7) : les lignes passent à la ligne, jamais tronquées ; la page ne défile jamais horizontalement.
- **Aucune couleur, aucun jeton nouveaux ; une icône nouvelle**, `EyeOff`, pour le seul sens dit plus haut.

### 5.112 Déplacer un track vers un autre espace : le bloc « Tracks » de la fiche d'un espace, l'aperçu, la saisie — `CRM-162`

*Écrit le 2026-11-21, avant le code, après lecture des sections ciblées par la décision 968, non intégrale : §1 à §4, §6 à
§12, §5.7, §5.8, §5.9, §5.13, §5.20, §5.27, §5.40, §5.50, §5.51, §5.56.* Ce que l'aperçu rend et ce que la base refuse est
spécifié par `docs/SPEC-deplacement-track.md` ; ces règles ne disent que de quoi il a l'air. Tout ce que le §5.56 pose pour la
plateforme vaut ici — dans le flux, aucune modale, un seul bloc ouvert à la fois, le focus rendu à la commande.

- **LE BLOC « TRACKS »**, dans la fiche d'un espace, **après les attentes et avant la zone de danger** : un tableau du §5.9 —
  nom, channels, affaires (comptes alignés à droite, chiffres tabulaires), commandes. Absent si l'espace n'a aucun track :
  l'état vide dit « Aucun track dans cet espace. » sans commande (rien à déplacer).
- **« Déplacer vers un autre espace »**, discret compact, icône `FolderSymlink` — *icône nouvelle* (§9), pour ce seul
  sens. *Précisé au code* : `ArrowRightLeft`, d'abord écrite ici, porte déjà le changement d'étape d'une affaire (son
  historique, le formulaire), et `MoveRight` un geste des objectifs ; `FolderSymlink`, qui ne sert aucun autre objet, les
  remplace.
  Elle ouvre **sur une ligne à elle**, en `colSpan`, sous la ligne du track (§5.27), le bloc du déplacement ; la commande reste
  montée et devient désactivée tant qu'il est ouvert (§5.40).
- **LE BLOC DU DÉPLACEMENT**, dans cet ordre :
  1. **« Espace d'arrivée »**, un `select` natif libellé (§5.7) : les autres espaces, par nom ; aucun choisi à l'ouverture ;
  2. **l'aperçu**, lu dès qu'un espace est choisi — un squelette pendant la lecture (§5.8), une erreur avec « Réessayer » —
     en **`dl`** (§5.20) puis en listes :
     - **« Ce qui part »** : les comptes (channels, affaires, mails, pièces, commentaires, temps et leur durée, budgets,
       coûts, recettes, webhooks), en chiffres tabulaires ;
     - **« Référentiels »** : par famille, deux listes — « Réutilisés à l'arrivée » (le nom, et le nom d'arrivée s'il
       diffère par la casse) et « Créés à l'arrivée » ; une famille vide ne s'affiche pas ;
     - **« Temps et coûts »** : la valeur au départ, à l'arrivée, l'écart signé ; « Sans coût à l'arrivée : » suivie des
       personnes, s'il y en a ;
     - *précisé au code* : **« Mails déjà présents à l'arrivée »**, s'il y en a (décision 972) — leur objet, et la règle en
       une phrase : l'exemplaire d'arrivée est gardé ;
     - **« Adresses des affaires »** : « Elles passeront au domaine {domaine} ; l'ancienne adresse continue d'aboutir. »,
       ou, sans domaine à l'arrivée, une phrase propre en `role="note"` (*précisé au code* : elle dit que l'ancienne adresse
       continue d'aboutir, ce que le bandeau du §5.110 ne dit pas) ;
  3. **les refus**, s'il y en a : un bandeau `role="alert"` en `--color-danger-soft` / `--color-danger-on-soft`, icône
     `TriangleAlert`, « Le track ne peut pas être déplacé : » puis **une liste par refus**, chacune titrée d'une phrase
     (« Affaires rattachées aussi à un autre track », « Personnes qui ne sont pas membres de {espace} », « Relances
     armées », « Envois en file », « Mails préparés en attente », « Champ commun d'un autre type à l'arrivée », « Un track
     du même nom existe à l'arrivée »), ses éléments nommés ; **aucune commande de déplacement n'est rendue** : rien ne
     s'arrange ici, chaque refus se règle à son écran ;
  4. **sans refus**, **la saisie du nom du track** — le patron de « Supprimer l'espace » (§5.56) : un champ libellé
     « Saisissez le nom du track pour confirmer », son aide qui cite le nom entre guillemets à espaces insécables (§5.51) ;
     **« Déplacer le track »**, primaire — le geste se défait par un déplacement inverse, il n'est pas destructif —,
     désactivé tant que la saisie diffère du nom (§5.50) ; « Annuler », secondaire.
- **PENDANT L'ÉCRITURE**, « Déplacer le track » est `aria-busy` et désactivé ; **le succès** referme le bloc, un `role="status"`
  dit « Track « {nom} » déplacé vers {espace}. » avec le lien vers la fiche de l'espace d'arrivée ; le tableau est relu. **Un
  refus de la base** — un geste concurrent entre l'aperçu et l'écriture — remplace l'aperçu par ses listes, au même endroit.
- **LE JOURNAL** (§5.56) traduit `track_moved` : « Track « {nom} » déplacé de {espace} vers {espace} ».
- **LES OBJECTIFS** : un bloc qui cite un channel d'un autre espace que celui du tableau porte, après le nom du channel, le
  nom de cet espace en 13 px `--color-text-2` (« Grands comptes · Studio Lumen ») — un mot, pas une teinte (§1).
  *Précisé au code* : la pilule du bloc lit l'espace du channel par l'imbrication (`workspaces`), et le compare à l'espace
  courant, celui dont le tableau est lu.
- **RESPONSIVE** (§7) : sous `md`, le tableau des tracks passe en liste empilée (§5.9) ; le bloc du déplacement prend la
  largeur ; les listes passent à la ligne, jamais tronquées.
- **AU CLAVIER** : toutes les commandes sont des boutons et des champs natifs ; `Échap` referme le bloc et rend le focus à
  « Déplacer vers un autre espace » ; un refus ou un succès est annoncé par sa région.
- **Aucune couleur, aucun jeton nouveaux ; une icône nouvelle**, `FolderSymlink`, pour le seul déplacement d'un track — dans la
  fiche d'un espace et dans l'historique d'une affaire (« Déplacée avec son track »).

### 5.113 Le menu des espaces : le premier niveau du fil d'Ariane, ses non-lus, la bascule annoncée — `CRM-161` T2.b

*Écrit le 2026-11-21, avant le code, après la lecture ciblée du présent document (décision 970 : §1 à §4, §5.43, §5.62, §6
à §12) ; ce que le menu lit et où il mène est spécifié par `docs/SPEC-espace-courant.md` §9 et §15.6.*

- **UN MENU, ET NON UN `select`** : le premier niveau du fil (§5.62) devient un **bouton** quand la personne lit **au moins
  deux espaces** ; avec un seul, il reste le lien d'aujourd'hui, inchangé. Le bouton garde la classe de l'ancêtre (13 px
  `--color-text-2`, cible de 40 px, nom borné à `24ch` et tronqué par `…`, nom complet en `title`), suivi de l'icône Lucide
  **`ChevronsUpDown`** 14 px `aria-hidden` ; `aria-haspopup="menu"`, `aria-expanded`, `aria-controls`. Son nom accessible est
  « Changer d'espace — {espace} ». Le lien vers l'accueil, que l'ancêtre portait, passe dans le menu (« Accueil de {espace} »
  n'existe pas : l'accueil reste l'entrée « Board » de la barre latérale, §4).
- **LA PASTILLE DU BOUTON** : quand un **autre** espace que le courant a des non-lus dans son inbox, un point de 8 px
  `--color-brand`, `rounded-full`, posé en haut à droite de l'icône — le patron du compteur de la cloche (§5.43), **sans
  chiffre** : le bouton ne dit pas combien, il dit « ailleurs, il y a du courrier » ; le nom accessible le dit en mots
  (« Changer d'espace — {espace} — des messages non lus dans un autre espace »). Les non-lus de l'espace courant ne
  l'allument pas : l'inbox les montre déjà.
- **LE PANNEAU** : le patron du repli « … » du fil (§5.62) — ancré à l'en-tête, surface `--color-surface`, bordure
  `--color-border`, `--radius-lg`, `--shadow-card-hover`, largeur bornée à `40ch` ; `role="menu"`, chaque espace un
  `role="menuitemradio"` à `aria-checked`, l'espace courant coché (icône **`Check`** 16 px `--color-brand` en tête de ligne,
  une réserve de même largeur sur les autres, pour que les noms s'alignent). Une ligne : le nom (`font-medium` pour le
  courant), qui se replie et n'est jamais tronqué (§5.46 : il nomme l'objet), puis, à droite, **le compte de non-lus de son
  inbox** dans une pastille `--color-brand-soft` / `--color-brand` en `--text-xs` `tabular-nums` — absente à zéro et pendant
  la lecture (§5.43) ; « 99+ » au-delà, le compte exact dans le nom accessible de la ligne (« Studio Lumen — 3 messages non
  lus »). Survol `--color-hover`, focus visible (§8), hauteur de ligne ≥ 40 px.
- **CE QUE LE CHOIX FAIT** (`docs/SPEC-espace-courant.md` §9) : la même page dans l'espace choisi quand elle existe
  (l'inbox, un réglage) ; l'inbox de cet espace depuis une page d'un objet (un track, une affaire) ; sur une page globale,
  l'onglet change d'espace courant sans changer de page. Le panneau se referme et le focus va au titre de la page.
- **LA BASCULE ANNONCÉE** : chaque changement d'espace de l'onglet — par le menu, ou par un lien d'un autre espace (§8.4 de la
  spécification) — est dit dans la région `aria-live` polie de la coquille : « Vous êtes passé dans l'espace {espace}. » ;
  **aucun bandeau visuel** : le fil nomme déjà l'espace, et un bandeau répéterait l'en-tête.
- **AU CLAVIER** : `Entrée`, `Espace` ou `↓` ouvre et porte le focus sur l'espace courant ; `↑` et `↓` parcourent, `Début` et
  `Fin` vont aux extrêmes ; `Entrée` ou `Espace` choisit ; `Échap` referme et rend le focus au bouton ; `Tab` referme et
  laisse le focus suivre. Un clic hors du panneau le referme sans déplacer le focus (§5.62).
- **RESPONSIVE** (§7, §12.2) : le bouton suit l'ordre de sacrifice du fil — sous `md`, s'il passe dans le repli « … », le menu
  y devient une section « Espaces » avec les mêmes lignes ; le panneau ne dépasse jamais l'écran à 390 px (ancré à
  l'en-tête, pleine largeur moins 16 px de chaque côté).
- **ÉTATS** (§5.8) : pendant la lecture des non-lus, les lignes sont rendues sans pastille ; un échec de cette lecture ne rend
  aucune pastille et n'empêche pas de changer d'espace — c'est une aide, non une condition.
- **Aucune couleur, aucun jeton nouveaux** ; deux icônes Lucide de plus, `ChevronsUpDown` et `Check`.

*`CRM-161` T3.a (docs/SPEC-espace-courant.md §16.4).* **Les non-lus par espace sont lus par la coquille**, une fois par adresse,
et partagés : le menu en ligne et la section « Espaces » du repli les montrent sans lecture propre — ouvert sous `md`, le repli
porte déjà ses pastilles. Hors coquille seulement (un écran monté seul), chacun les lit lui-même.

### 5.114 Les consignes aux assistants : un bloc de l'onglet « Connecteur MCP » de la plateforme — `CRM-165`

*Écrit le 2026-11-24, avant le code, après lecture des sections ciblées par la décision 983 : §5.56 (la plateforme, l'onglet
« Connecteur MCP »), §5.104 (l'éditeur des prompts, le patron le plus proche).* Ce que le bloc lit, écrit et refuse est au
§18 de `docs/SPEC-mcp.md` ; ces règles ne disent que de quoi il a l'air.

- **LA PLACE** : un quatrième bloc de l'onglet, **avant le journal des appels**. L'ordre devient : qui se sert du connecteur,
  comment lui ouvrir l'accès, **ce que les assistants s'entendent dire**, ce qui s'est passé. Le bloc a son titre `h2`
  `text-h2`, comme ses trois voisins, « Consignes aux assistants ». *Corrigé à l'écriture du code (T3) : le premier jet disait
  `text-h3`, d'un niveau sous les autres blocs de l'onglet.*
- **LA PHRASE D'EN-TÊTE**, 13 px `--color-text-2`, `max-w-[72ch]` : « Ce texte s'ajoute aux consignes fixes du connecteur,
  que chaque assistant reçoit à sa connexion. Il vaut à la prochaine connexion d'un assistant. »
- **LA ZONE DE TEXTE** « Consignes de la plateforme », libellé visible, 12 lignes, `max-w-[72ch]`, `maxLength` de 4 000 (la
  borne de la base, §5.34 : aucune garde de plus). Dessous, en 13 px `--color-text-3` :
  - l'aide, liée par `aria-describedby` : « N'y écrivez ni donnée personnelle ni secret : tout assistant connecté le lit. » ;
  - le **compteur**, « {n} / 4 000 caractères », chiffres tabulaires ; il n'est pas une région vivante (il parlerait à chaque
    frappe) : sa valeur est dans la description du champ.
- **« ENREGISTRER »**, primaire, sous le champ ; pendant l'écriture `aria-busy` et désactivé. Le succès est annoncé dans la
  région vivante du bloc : « Consignes enregistrées. Elles valent à la prochaine connexion d'un assistant. »
- **L'AUTEUR ET LA DATE**, sous la commande, 13 px `--color-text-2` : « Modifiées par {nom} le {date} », ou « Jamais
  modifiées. » ; un auteur parti : « Modifiées le {date} ».
- **LE SOCLE, REPLIÉ** (décision 983) : un `details` / `summary` « Consignes fixes du connecteur », fermé par défaut, précédé
  d'un chevron 16 px `aria-hidden` — `ChevronRight` replié, `ChevronDown` déplié —, qui remplace le marqueur natif que la mise
  en `flex` du résumé ôte (*ajouté à T3, défaut vu sur la capture : rien ne disait que le résumé se dépliait*) ; ouvert,
  le texte exact en `pre` monospace 13 px, `whitespace-pre-wrap`, sur `--color-hover` aux coins arrondis, bordure `--color-border`, puis
  « Publiées par le connecteur le {date}. » Jamais publiées : « Le connecteur ne les a pas encore publiées : il le fait à son
  démarrage. »
- **LES REFUS**, sous le champ, `role="alert"`, aux jetons de danger doux, par un dictionnaire fermé : « Le texte dépasse
  4 000 caractères. », « Réservé aux superadministrateurs. », « Le texte n'a pas pu être enregistré. Réessayez. ». La
  saisie est gardée, le focus revient au champ.
- **ÉTATS** (§5.8) : squelette ; erreur de lecture avec « Réessayer ».
- **RESPONSIVE** : le champ prend la largeur sous `md` ; le `pre` du socle passe à la ligne ; la page ne défile jamais de
  côté.
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.115 Le filtre « Espace » et la provenance des pages globales — `CRM-161` T3

*Écrit le 2026-11-24, avant le code, après lecture des sections ciblées (décision 983) : §1 (jetons), §5.8 (états), §5.9 et
§5.92 (barre de filtres, panneau de cases), §5.28 (un seul panneau), §5.37 (« Affaires figées »), §5.105 (le filtre
« Tracks » des organisations, patron le plus proche), §5.113 (le menu des espaces).* Ce que les pages lisent et filtrent est au
§16 de `docs/SPEC-espace-courant.md` ; ces règles ne disent que de quoi elles ont l'air. *Numéroté §5.115 : la §5.114, que
la spécification réservait, a été prise par `CRM-165` avant l'écriture de celle-ci.*

- **RIEN POUR UNE PERSONNE D'UN SEUL ESPACE.** Le filtre et la provenance n'existent qu'à partir de **deux** espaces lus
  (`ContexteEspace.espaces`) ; en deçà, la page est celle d'avant `CRM-161` T3, au pixel près.
- **LE FILTRE « Espace » EST LE PATRON DU §5.105** (« Tracks »), sans écart :
  - un **bouton secondaire** « Espace » dans la barre de filtres de la page (« Rentabilité » : après « Réel » et « Prévu »,
    son panneau sous la barre) ; une page qui n'a pas de barre en reçoit une (« Coûts » : au-dessus des histogrammes ; « Ma journée » : sous ses onglets
    de portée ; le carnet : entre la rangée de ses commandes et le tableau ; les objectifs : sous « Afficher les
    archivés »),
    `role="group"` nommée « Filtres », au-dessus de sa liste (§5.9 : `flex-wrap`, cibles de 40 px). Le bouton dit le nombre
    coché, « Espace (1) », porte `aria-expanded` et `aria-controls` ;
  - il déplie, **dans le flux, sous la barre**, un panneau de cases (§5.92) : une `fieldset` de légende « Espaces
    affichés », une case de 24 px par espace lu, son nom pour libellé, dans l'ordre du menu des espaces (par nom, §5.113) ;
  - cocher filtre **aussitôt**, sans « Appliquer » ; aucune case cochée vaut **tous les espaces** — l'état de départ ;
  - `Échap` replie et rend le focus au bouton ; **un seul panneau ouvert à la fois** sur la page (§5.28) ;
  - le choix vit dans l'adresse, `?espaces=<slug>,<slug>`, écrit **sans entrée d'historique** (`replace`, comme les filtres
    des organisations) ; un slug inconnu de l'adresse est ignoré, et la case correspondante n'existe pas ;
  - un lien de la même page qui change **une autre dimension** (la portée de « Ma journée ») **garde** le filtre
    (`avecEspaces`) : changer de portée ne défait pas le choix des espaces. *Précisé le 2026-11-24 au code de T3.b.2.*
- **LA PROVENANCE NOMME L'ESPACE, ET RIEN D'AUTRE** : son nom, jamais son slug ni une pastille de couleur (un espace n'a pas
  de couleur, §1).
  - **dans un tableau**, une colonne « Espace », la dernière avant les actions, texte `--color-text-2` en ellipse, le nom
    entier en `title` (§5.9) ;
  - **sous le titre d'une ligne de liste ou d'une carte**, une mention en `text-xs` `--color-text-3` (le texte tertiaire du
    §1, déjà employé ainsi par la barre de filtres du §5.9) ;
  - **dans l'en-tête d'un groupe** (une liste groupée, comme « Affaires figées », §5.37), la mention suit le titre et son
    compte, dans le même `h2`, en `text-sm` `--color-text-2`, séparée par « · » dans son propre élément (§5.36 : un nœud de
    texte accolé ne se sépare pas). Un groupe appartient à un seul espace : la mention n'est jamais répétée sur ses lignes.
  - **par section** (la liste des objectifs, dont l'ordre n'a de sens que dans un espace) : une section par espace qui a des
    lignes, dans l'ordre du menu, titrée de son nom en `h3` `text-sm` `font-medium` `--color-text-2`. *Précisé le
    2026-11-24 au code de T3.b.2.*
  - **sur la ligne de groupe d'un tableau arborescent** (« Rentabilité », §5.60 : track, channels, affaires), la même mention
    que dans un en-tête de groupe, dans le `th` de la ligne du track, après son nom, en `text-sm` `--color-text-2`
    `font-normal`, « · » dans son propre élément. Pas de colonne : un track n'a qu'un espace, et une colonne répéterait son
    nom sur chaque channel et chaque affaire. *Précisé le 2026-11-24 au code de `CRM-161` T3.b.*
  - **dans un tableau de saisie déjà dense** (les onglets « À saisir » des coûts et de la rentabilité, neuf et sept
    colonnes), la mention sous le titre de l'affaire, dans sa cellule, en `text-xs` `--color-text-3` ; pas de colonne, et
    pas de filtre sur ces onglets, qui listent ce qui reste à faire. Rien sur l'écran de coûts d'un track, dont toutes les
    lignes sont d'un espace. *Précisé le 2026-11-24 au code de T3.b.2.*
  - **dans le tableau équivalent d'un graphique** (« Coûts », §5.30, §5.33), la **précision** existante du §5.30, sous le
    libellé de chaque ligne : le graphique, `aria-hidden`, ne la montre pas. Pas de colonne nouvelle. *Précisé le 2026-11-24
    au code de `CRM-161` T3.b.*
  - **dans le rapport de temps** (Temps ▸ Rapport, §5.54) : la colonne « Espace » par défaut, la dernière, sur chaque ligne
    de chaque section. Le rapport n'est pas un tableau arborescent — une ligne y est une cible qui porte du temps direct, et
    une affaire paraît sans la ligne de son track —, la règle de « Rentabilité » n'y a donc pas de ligne où se poser. Son
    bouton « Espace » suit la navigation de mois et le choix de la personne, dans la même rangée ; son panneau sous elle.
    *Précisé le 2026-11-24 au code de `CRM-161` T3.c.*
- **UNE PAGE GLOBALE QUI CRÉE DIT OÙ** (§16.2 de la spécification) : à partir de deux espaces lus, la rangée de ses
  commandes de création, d'export et d'import se termine par « Dans l'espace X » (`text-sm` `--color-text-2`, centré sur la
  rangée), et le formulaire de création commence par la même phrase. Ces commandes agissent dans l'espace de l'onglet,
  quel que soit le filtre. *Précisé le 2026-11-24 au code de T3.b.2 (le carnet).*
- **UN FILTRE DONT LES CASES SONT PROPRES À UN ESPACE** (« Tracks » et « Catégories » des organisations, `CRM-161` T3.c) :
  ses cases sont celles des espaces de la portée — ceux du filtre « Espace », sinon tous —, **groupées sous une
  sous-légende par espace** (`text-sm` `--color-text-2`, le nom de l'espace) dès que la portée en couvre deux ; deux
  homonymes de deux espaces restent deux cases distinctes. *Spécifié le 2026-11-24, avant le code de T3.c.*
- **LE VIDE SOUS LE FILTRE** n'est pas le vide de la page (§5.8, même règle qu'au §5.105) : « Rien dans les espaces choisis »,
  avec le bouton secondaire « Afficher tous les espaces », qui vide le filtre et rend le focus au bouton « Espace ». Le vide
  sain d'une page (« Affaires figées », §5.37) reste le sien quand aucun filtre n'est posé.
- **LA RÉGION VIVANTE DE LA PAGE** annonce le compte après un changement de filtre, comme après une lecture : aucune région
  nouvelle.
- **LE PILOTAGE À PLUSIEURS ESPACES** (§5.48, `CRM-161` T3.d) : le bouton « Espace » en tête, avant le sélecteur de
  portée ; la tête (prévisionnel, taux, mentions des affaires sans montant ou sans probabilité) sur tous les espaces
  affichés ; puis **une section par espace**, titrée de son nom en `h2`, qui porte ses entonnoirs par devise et la mention de
  ses étapes sans affaire. Le sélecteur de portée ne paraît que lorsque le filtre isole un espace. *Spécifié le 2026-11-25,
  avant le code.*
- **LA GRILLE DE SAISIE À PLUSIEURS ESPACES** (§5.54, `CRM-161` T3.d) : une **ligne de groupe** par espace, `th
  scope="rowgroup"` sur toute la largeur, son nom en `text-sm` `font-medium` `--color-text-2`, avant les lignes de cet
  espace ; les totaux par jour restent ceux de la personne, tous espaces confondus ; **pas de bouton « Espace »** (un écran
  de saisie, comme les onglets « À saisir »). « Saisir pour » groupe les membres par espace administré (`optgroup` au nom
  de l'espace), « Moi-même » en tête. *Spécifié le 2026-11-25, avant le code.*
- **Aucune couleur, aucun jeton, aucune icône nouvelle.**

### 5.116 La bulle de l'assistant de l'inbox : le plan que l'on accepte ou refuse — `CRM-166`

*Écrit le 2026-11-25, avant le code (décisions 994 et 997), après lecture des sections ciblées — §1 à §3, §5.8, §5.42, §5.43, §5.109 et la tête du §5.110 —, non intégrale : à confirmer par le responsable avant le code de l'écran. Le comportement : `docs/SPEC-mail-subsystem.md` §36 ; ce que la fonction lit et rend :
`docs/SPEC-ia.md` §17. Le patron est celui du panneau de notifications (§5.43), du panneau dans le flux (§5.80) et des actions groupées (§5.109).*

- **La bulle est un bouton, en bas à droite de l'inbox seulement.** Icône Lucide `Sparkles` sur un disque `--color-brand`, `--color-white` sur
  l'aplat (l'emploi que le §1 réserve au blanc sur la marque, comme la pastille de la cloche, §5.43), **48 px** (`size-12`), `--shadow-card-hover`,
  à 16 px du bord (`bottom-4 right-4`). Elle porte `aria-expanded`, `aria-controls` vers le panneau, et un nom accessible **« Assistant IA »** ;
  quand une demande est en cours, il devient « Assistant IA, demande en cours ». **Aucun compteur** sur la bulle, aucune animation en boucle.
  Elle n'est rendue sur **aucune autre page** (§5.12 : la coquille n'en porte pas) et ne couvre ni la barre des actions groupées (§5.109) ni les
  lignes de la liste : le bas de la liste réserve la hauteur de la bulle.
- **Le panneau n'est pas une modale, et ne bloque rien** (§5.43, décisions de `CRM-043` et `CRM-075`) : ni voile, ni piège à focus, ni
  défilement figé — la liste reste utilisable derrière, la sélection aussi. Surface `--color-surface`, `--radius-lg`, bordure `--color-border`,
  `--shadow-card-hover`, **largeur `--size-assistant` (440 px)**, bornée à la fenêtre moins 32 px ; sous `md`, il prend cette largeur et
  **au plus 80 % de la hauteur**, défilant à l'intérieur. Il s'ancre au-dessus de la bulle et **la bulle ne bouge pas** à son ouverture.
  `role="region"` et un nom, `Échap` le ferme et **rend le focus à la bulle** ; un clic hors du panneau ne le ferme pas (on y revient en
  cochant des mails).
- **Quatre états, tous dits** (§5.8) : **sans IA** — la raison, avec les mots du §3 de `docs/SPEC-ia.md`, rien d'autre, ni champ ni bouton ;
  **sans sélection** — « Cochez des mails dans la liste », le champ éteint **avec son motif**, jamais masqué ; **prêt** — le compte des fils, la
  demande, « Proposer un plan » ; **en cours** — « lot 2 sur 10 », des lignes-squelettes (`SkeletonListe`) pour ce qui n'est pas arrivé, **Annuler**.
  Le plan vide se dit : « L'assistant ne propose rien pour ces mails. »
- **Le champ de demande** : `<textarea>` étiqueté, compteur `n / 1000` en `--text-xs` `--color-text-2` (rouge `--color-danger` au-delà), la règle
  des champs du §5.7 ; **Entrée** y va à la ligne, **Ctrl/⌘+Entrée** envoie. Un rappel `--color-text-2` dit ce qui part au modèle.
- **Une ligne de plan par fil**, dans une liste (`ul`) : l'objet (une ligne, `truncate`, la valeur entière en `title`), l'expéditeur en
  `--color-text-2`, puis ses **actions** — une pilule par action, au patron des pastilles de mail (§5.103), icône Lucide de son geste + libellé —, et sous chacune son **motif** en
  `--text-sm` `--color-text-2`. Une action **à confirmation** (supprimer partout, bloquer) porte `TriangleAlert` et le mot « irréversible » : la
  teinte de l'avertissement du §5.110 — `--color-accent-soft` en fond, `--color-accent-on-soft` en texte, deux jetons du §1 —, **pas** le danger, réservé à ce qui échoue.
- **Les deux gestes d'un fil** : « Accepter » (bouton primaire §5.5, **cible 40 px**) et « Refuser » (secondaire), l'un et l'autre **annonçant leur
  fil** par leur nom accessible (« Accepter le plan pour Facture mars »). **« Tout accepter »** est un bouton secondaire, en pied, avec la confirmation
  qui dit le nombre d'actions et de mails (§36.4) — la confirmation est **dans le panneau**, non une fenêtre.
- **Les états d'un fil se lisent par l'icône ET le texte** (§8, jamais la couleur seule) : *proposé* — rien ; *appliqué* — `Check`,
  `--color-success`, « Appliqué (3 actions) » ; *refusé* — `X`, `--color-text-2`, « Refusé » ; *partiel* — `TriangleAlert`, « 2 sur 3 faites » ;
  *en échec* — `TriangleAlert`, `--color-danger`, le refus de la base **traduit** et « Réessayer ». Les lignes appliquées et refusées se
  grisent sans disparaître, et **gardent leur place** : le plan ne se réordonne jamais sous la main.
- **Les confirmations des gestes irréversibles** sont celles de la page (§5.109, `CRM-151`) et **s'ouvrent dans le panneau**, sous la ligne.
- **Annonces** : un `LiveRegion` poli dit chaque lot arrivé, chaque fil appliqué ou refusé, et la fin (« Plan prêt : 14 actions sur 9 mails »).
- **Aucune couleur, aucune icône hors Lucide, aucun emoji.** Un seul jeton nouveau : `--size-assistant` (440 px), déclaré avec les tokens de
  dimension du §3.

*Révisé à l'écriture du code (T2, 2026-11-26), après observation des captures aux quatre paliers :*
- **Le focus n'est jamais perdu.** La demande finie, le bouton « Annuler la demande » qui le portait disparaît : le focus va à **la première ligne du plan** (`li` focalisable,
  d'où `Tab` atteint « Accepter »), à défaut au champ. Après « Accepter » ou « Refuser », le focus revient à la ligne si le bouton qui le portait a quitté la page. La
  confirmation de « Tout accepter » reçoit le focus sur « Annuler » (§5.13), ce qui la rend visible quand le panneau défile.
- **Les libellés visibles des deux gestes sont « Accepter le plan » et « Refuser le plan »** (et non « Accepter » seul : ce mot, cité par le manuel du workflow pour un autre bouton, ferait citer deux fois un élément que le manuel ne montre pas) ; leur nom accessible garde le fil (« Accepter le plan pour Facture mars »).
- **Une action faite, refusée ou déclinée se lit sur sa pilule** (« · faite », « · refusée », « · déclinée »), en plus de l'état du fil.
- **Le panneau défile à l'intérieur** (`max-h-[80vh]`) ; les lignes ne sont jamais coupées par la page. Il tient dans la fenêtre aux quatre paliers (mesuré : bords droit,
  gauche et haut dans la fenêtre, aucun défilement horizontal de la page) ; sous `lg`, la bulle reste à 16 px du bord et le panneau couvre la liste, qu'on retrouve en le fermant.
- **« Application en cours… »** remplace « Accepter » et « Refuser » le temps qu'un fil s'applique ou que sa confirmation attend ; les autres fils sont bloqués pendant ce temps.
- **Les annonces passent par la région vivante de la page** (une seule par application, §8) : le lot reçu, le plan prêt, le fil appliqué, refusé ou en échec.

### 5.117 Réglages ▸ Fuseau horaire de l'espace — `INC-216` T2

*Écrit le 2026-11-25, avant le code (décision 1000), après lecture intégrale de ce document le même jour.* Ce que l'écran lit, écrit et refuse est spécifié par `docs/SPEC-modeles-emails.md` §8.6 ter ; ces règles ne disent que de quoi il a l'air. **Il reprend la forme de Réglages ▸ Prompts du connecteur
(§5.104)** — un écran lisible par tout membre, administré par l'administrateur —, réduite à **un seul réglage**.

- **L'ENTRÉE DE L'INDEX** vient **après « Prompts du connecteur »** : un **lien pour tout membre**, titre « Fuseau horaire », corps « L'heure écrite dans les e-mails de cet espace. ».
- **L'EN-TÊTE** : le titre `h2` au style `text-h3`, « Fuseau horaire de l'espace », puis une phrase en 13 px `--color-text-2`, `max-w-[72ch]` : « Les dates et heures écrites dans les e-mails de cet espace — la prochaine action, les champs « date et heure » — suivent ce fuseau.
  Les dates affichées à l'écran restent celles de votre navigateur. » Largeur de l'écran `max-w-[104ch]`, celle des autres réglages.
- **UN SEUL CHAMP, UN `select` NATIF** à libellé visible « Fuseau horaire » (§5.7, §5.22), 40 px de haut, `max-w-[48ch]`. **Groupé par région dans des `optgroup`** (§5.22, §5.48 bis) : le nom de la région est un **mot traduit**, les options sont des **données** — le nom IANA tel que le navigateur le donne, jamais traduit (§10) —,
  « UTC » en dernier, hors de tout groupe. Le fuseau actuel est **toujours** une option, même absent de la liste du navigateur. **Aucune option vide** : l'espace a toujours un fuseau, et il n'existe aucun « aucun » à choisir (l'écart du §5.34 avec le §5.22).
  Pendant la lecture et après son échec, le champ est désactivé et l'état le dit (la dérogation bornée du §5.22) ; hors de ces deux cas, **il n'est jamais désactivé par la capacité sans son motif** (§5.59).
- **L'HEURE DU FUSEAU RETENU** sous le champ, en 13 px `--color-text-2`, **donnée technique** (§2, monospace, chiffres tabulaires) dans son propre élément : « Il est 14:32 dans ce fuseau », puis, si le navigateur est ailleurs, « (votre navigateur : 13:32, une heure de moins) ». Elle suit le choix **avant l'enregistrement**, de quoi vérifier ;
  elle n'est **pas une région vivante** (§5.7 ter : elle parlerait à chaque changement) — sa valeur est dans la description du champ. Calculée par `Intl.DateTimeFormat` ; une valeur que le navigateur ne sait pas formater ne rend rien, jamais une heure inventée.
- **« ENREGISTRER »**, primaire, sous le champ — **la seule commande** : une fonction d'écriture, deux paramètres (§5.34). Jamais désactivée par l'état du champ (§5.3 ter) ; pendant l'écriture, `aria-busy` et désactivée, son libellé dit « Enregistrement… ». Le succès s'annonce dans la région vivante de l'écran : « Fuseau enregistré : {fuseau}. » ;
  **le focus reste sur la commande** : elle n'est jamais démontée.
- **LES REFUS** sous le champ, `role="alert"`, `--color-danger-soft` / `--color-danger-on-soft` (§5.13), par un dictionnaire fermé : « Seul un administrateur de cet espace règle le fuseau. », « Ce fuseau n'est pas reconnu. Choisissez-en un autre dans la liste. », et la panne générique « Le fuseau n'a pas pu être enregistré. Réessayez. ».
  La saisie est conservée et le focus revient au champ (§5.71).
- **QUI N'ADMINISTRE PAS** voit l'écran, le champ **désactivé et lisible**, la commande montée et désactivée, et le motif générique de l'administration, `rights.readonly.administration`, posé en tête (§5.59) et cité par les deux. Pendant la lecture de la capacité, ils sont désactivés sans motif ; sur un défaut de lecture, offerts.
- **ÉTATS** (§5.8) : squelette de deux lignes au premier chargement ; erreur de lecture avec « Réessayer » ; aucun espace ouvert, l'état commun du §5.104. Pas d'état vide.
- **LE JOURNAL D'AUDIT** (§5.66) : le changement se lit « Espace modifié : … », détail « Modifié : fuseau horaire ».
- **AU CLAVIER** : le champ et la commande sont des contrôles natifs, atteints par `Tab` ; la saisie au clavier d'un `select` natif choisit par préfixe, ce que la liste groupée permet ; `Entrée` sur le champ n'envoie rien (un `select` n'a pas de soumission implicite). *Révisé à l'écriture du code (T2.b) : la première rédaction faisait entrer le focus sur le champ à l'arrivée sur la page ; aucun autre écran ne prend le focus à l'arrivée, la coquille le pose sur le titre de la route, et un focus volé au chargement ferait lire le champ avant la page.*
- **RESPONSIVE** (§7) : le champ prend toute la largeur sous `md`, la commande passe dessous, cibles conservées ; `md` et jamais `sm` (§11). La page ne défile jamais horizontalement.
- **Aucune couleur, aucun jeton, aucune icône nouveaux.**

### 5.118 Les couloirs du board d'un channel : la bande, « Hors couloir », le repli — `CRM-130` T2

*Écrit le 2026-11-29, avec le code de la tranche T2 (`docs/SPEC-couloirs.md` §6 et §6.4, spécifiés avant le code), après lecture des sections du board — §1, §3, §5.1, §5.2, §5.2 bis, §6, §7, §8, §9, §10, §11 — et des écarts §12.1 à §12.6 ; le document n'a pas été relu en entier, et le diff UI n'introduit ni règle ni jeton qui contredise les sections non relues.* Ce que la base calcule, refuse et écrit est
spécifié par `docs/SPEC-couloirs.md` ; ceci dit à quoi l'écran ressemble.

- **UN COULOIR EST UNE BANDE HORIZONTALE QUI TRAVERSE LES COLONNES** (`<section>` étiquetée « Couloir X », `data-testid="bande"`). Le board **garde une seule rangée d'en-têtes de colonnes**, collante (`sticky top-0`), qui porte le libellé,
  la description, le **compteur et le cumul de TOUTE la colonne** ; chaque bande ne répète pas les en-têtes, elle porte une cellule par étape (`data-testid="colonne"`, `data-bande`), de la **même largeur de 288 px** que la colonne d'un board sans couloir,
  si bien que les cartes restent alignées sous leur en-tête. **Un channel sans couloir se rend exactement comme avant** : même DOM, mêmes colonnes, aucune rangée de plus.
- **L'EN-TÊTE D'UNE BANDE** (`data-testid="entete-bande"`) est une pilule `--color-surface`, bordure `--color-border`, `--radius-lg`, hauteur minimale `--size-target` (§8), collante **à gauche** (`sticky left-0`) : sous le palier large, le board défile dans son conteneur
  (§7) et l'en-tête reste visible — aucun couloir n'est jamais « perdu » à droite. **Sa largeur est bornée par celle du conteneur de défilement**, non par celle des colonnes : le conteneur du board est un conteneur de requêtes (`container-type: inline-size`) et l'en-tête porte `max-w-[100cqw]`, si bien que sous 768 px un nom long se tronque et laisse voir le nombre d'affaires et la nature du couloir. Le nombre d'affaires ne se coupe jamais sur deux lignes (`whitespace-nowrap`, `shrink-0`) : c'est le nom qui cède la place. Elle porte, dans cet ordre : le **bouton replier / déplier** (40 × 40 px, chevron Lucide `ChevronDown` déplié, `ChevronRight` replié ; `aria-expanded`, `aria-controls` désignant la zone
  des cellules ; nom accessible « Replier le couloir X » / « Déplier le couloir X ») ; le **nom** (`h3`, tronqué par `truncate` avec `title` — un nom de 60 caractères tient sans casser la ligne) ; le **nombre d'affaires visibles** de la bande, en `Badge` neutre
  (« 1 affaire », « N affaires », jamais « 1 affaires ») ; l'icône de **nature** (`Filter` pour une règle, `ListChecks` pour une sélection) ; et `Link2` quand le couloir est **général et importé** (le modifier le modifie pour tous les channels qui l'utilisent).
  Les deux icônes sont des `role="img"` au nom accessible et à l'infobulle `title` : une icône ne porte jamais seule l'information (§9).
- **« HORS COULOIR » EST LA PREMIÈRE BANDE, ET N'EST PAS UN COULOIR** : même pilule, **sans bouton, sans nature, sans menu** ; elle n'existe que si le channel porte au moins un couloir **et** qu'au moins une affaire visible n'est dans aucun (`docs/SPEC-couloirs.md` §6.2).
- **UNE BANDE REPLIÉE NE MONTRE QUE SON EN-TÊTE** (la zone est `hidden`, non démontée : l'état des cartes ne se perd pas). Une bande **vide** dit « Aucune affaire dans ce couloir » **une fois**, à la place de ses cellules ; une cellule vide d'une bande n'écrit pas « Aucune affaire à cette étape » dans chaque couloir, elle garde sa
  hauteur de dépôt (`--size-target`) et le contour pointillé `--color-brand` de la cible de dépôt quand on y glisse une carte.
- **LE DÉPÔT NE CHANGE JAMAIS DE COULOIR** : une cellule est une cible de dépôt **de son étape**, comme la colonne d'avant ; glisser une carte dans une autre cellule est un déplacement d'étape (§6, §7.6 du moteur), et la carte paraît ensuite dans le couloir que la base lui donne à la relecture, qui suit chaque déplacement réussi.
- **REPLIER** : qui écrit les affaires du channel replie **pour tout le monde** (annonce « Couloir replié » / « Couloir déplié ») ; qui ne le peut pas **inverse l'état pour sa seule session** (annonce « … pour vous seul »), sans que l'état partagé bouge — `sessionStorage`, clé `p2enjoy-crm.couloirs.<channel>`
  (catégorie 2 de `CLAUDE.md` §11). Un refus de la base est annoncé (« Le repli n'a pas pu être enregistré pour tout le monde ») et l'état revient.
- **ÉTATS** (§5.8) : les couloirs se lisent **avec** le board, qui attend les six lectures pour se rendre — aucun saut à leur arrivée. **Une lecture des couloirs en échec ne met pas le board en erreur** : il se rend sans couloir, sous un bandeau `role="status"` (`TriangleAlert` `--color-danger`, « Les couloirs n'ont pas pu être lus. » et un bouton discret « Réessayer » qui ne relit que les couloirs).
- **AU CLAVIER** (§8) : le bouton est atteignable par `Tab` ; `Entrée` et `Espace` replient et déplient ; le focus **reste sur le bouton** ; le focus visible est celui de l'application (`:focus-visible`). **Annonces** par la région vivante du board.
- **RESPONSIVE** (§7) : aux quatre paliers la page ne défile jamais horizontalement ; sous `lg` le board défile dans son conteneur, l'en-tête de chaque bande restant visible à gauche ; aucune cible sous 40 px.
- **TEXTES** : clés `lanes.*` et `live.lanes.*` de `webapp/src/i18n/fr.ts`, jamais en dur ; les pluriels sont deux clés (`lanes.count.one`, `lanes.count.other`), jamais une concaténation (`CLAUDE.md` §23). Un texte 40 % plus long que le français tient (`truncate`).
- **Aucune couleur, aucun jeton, aucune icône nouveaux hors Lucide** : `Filter`, `ListChecks`, `Link2`, `ChevronDown`, `ChevronRight` rejoignent les icônes du board. Les couleurs de la charte ne portent jamais seules l'information.
- **Preuves** : unitaires (`Board.test.tsx`, `couloirs.test.ts`), E2E souris, clavier, lectrice, échec de lecture et quatre paliers (`e2e/ui/couloirs-board.spec.ts`), captures `docs/captures/CRM-130/couloirs-board-*.jpg`.

### 5.119 Les gestes de l'écran sur les couloirs : le menu, le formulaire, le mode sélection, l'import, la confirmation — `CRM-130` T3

*Écrit le 2026-11-29, avec le code de la tranche T3 (`docs/SPEC-couloirs.md` §7 et §7.6, spécifiés avant le code, décision 1031), après lecture ciblée de ce
document — lus : §1 à §4, §5.1 à §5.8, la tête du §5.9, §5.13, §5.50, §5.51, §5.59, §5.84, §5.92, §5.109, §5.113, la tête du §5.116, §5.118, §6 à §11, la tête du §12 et la position du guide flottant (§5.49) ; cherchés par mots-clés dans le reste : icônes, couches, barres fixes et collantes — **et non intégrale** :
neuf mille lignes ne tiennent pas dans le contexte d'une session, et le contrôle des classes du §11 (`scripts/lib/classes-css.mjs`) a été joué sur le rendu
construit. Le diff UI a été confronté à ces sections ; il a trouvé trois défauts avant le commit — `size-5` et `w-40`, hors de l'échelle close du §3, que le contrôle
des classes aurait relevés, et une ligne éteinte rendue en opacité réduite, que le §5.59 interdit.* Ce que chaque geste envoie et refuse est spécifié par
`docs/SPEC-couloirs.md` §5.4 et §7.6 ; ces règles ne disent que de quoi l'écran a l'air. Tout ce que les §5.13, §5.50 et §5.59 posent vaut sans être répété :
surfaces dans le flux, aucune modale, focus entrant et rendu à la commande, refus lu dans la surface concernée.

- **« COULOIRS » EST UN BOUTON SECONDAIRE** (§5.5), 40 px, icône Lucide **`Rows3`** avant le libellé, dans la barre du board, **après** « Nouvelle affaire » et la bascule
  du sommeil (§5.50 : créer précède filtrer ; ce bouton ouvre des gestes sur la structure, il vient en dernier). Il est **rendu à tous les rôles** : la base refuse (§5.59,
  `docs/SPEC-couloirs.md` §8). Il porte `aria-haspopup="menu"`, `aria-expanded`, `aria-controls`.
- **LE MENU EST LE PATRON DU §5.113**, partagé entre ce bouton et celui d'une bande : panneau `role="menu"` aux lignes `role="menuitem"`, `--color-surface`, bordure
  `--color-border`, `--radius-lg`, `--shadow-card-hover`, largeur de 288 px bornée à la fenêtre moins 16 px, lignes de 40 px. `Entrée`, `Espace` ou `↓` ouvre et porte le
  focus sur la première ligne **active** ; `↑` `↓` `Début` `Fin` parcourent et bouclent ; `Échap` referme et rend le focus au bouton ; `Tab` referme et laisse le focus
  suivre ; un clic hors du panneau le referme sans déplacer le focus. **Le panneau est posé en `fixed`** à la position de sa commande : l'en-tête d'une bande vit dans le
  conteneur de défilement du board, qui rognerait un panneau absolu. Il **tient toujours dans la fenêtre** — sous sa commande, au-dessus si la place manque, borné et
  défilant à l'intérieur si la fenêtre est plus basse que lui —, et **se replace** quand la page défile ou se redimensionne ; il ne se referme que si la commande sort de
  la fenêtre. *Trouvé en exécutant l'E2E : un menu qui se refermait sur « tout défilement » se refermait aussi sur celui que le navigateur fait pour amener la commande sous
  le pointeur, et une ligne hors de la fenêtre était inatteignable.*
- **UNE LIGNE ÉTEINTE RESTE DANS LE MENU** (§5.13 : jamais masquée ; §5.59), `aria-disabled="true"`, **lisible** : texte `--color-text-3` (4,8:1 sur la surface), jamais une
  opacité réduite. Le menu ne change pas de forme selon le rôle. **Le motif est en tête du panneau** — « Vous consultez ce channel… » (`rights.readonly.channel`, celui de
  la page) pour la lecture seule, « Un couloir du track ou de l'espace ne se modifie que par les administrateurs de l'espace… » pour les lignes réservées —, et chaque ligne
  éteinte le cite par `aria-describedby`. Activer une ligne éteinte ne fait rien.
- **LE MENU D'UNE BANDE** : un bouton « Actions du couloir {nom} », 40 × 40, `shrink-0` (sous 768 px le nom cède la place avant lui), icône **`Ellipsis`** — celle du repli
  « … » du fil (§5.62), pour le même sens : « d'autres commandes » —, **après** les icônes de nature et d'import. Lignes dans l'ordre : « Modifier… » (`Pencil`, §5.13),
  « Monter » (`ArrowUp`) et « Descendre » (`ArrowDown`) — **éteints aux extrémités, jamais masqués** (§5.13) —, pour un couloir manuel « Ajouter des affaires… » (`Plus`) et
  « Sortir des affaires… » (`Minus`), pour un couloir importé « Retirer de ce channel » (`Unlink`, comme « Retirer » d'un rattachement, §5.84) et « Supprimer pour tous les
  channels… » (`Trash2`), sinon « Supprimer… » (`Trash2`, en `--color-danger`). **« Retirer de ce channel » n'a aucune confirmation** : le couloir reste défini ailleurs.
- **LE FORMULAIRE « PAR RÈGLE » VIT DANS LE FLUX, SOUS LA BARRE** (§5.50) : carte `--color-surface`, `--radius-lg`, bordure `--color-border`, 16 px de marge. Le focus entre
  dans « Nom » (60 caractères au plus : c'est le champ qui est borné). **Les contrôles sont ceux de la barre de filtres de la vue liste** (§5.9, §5.92) — « Étape »,
  « Étiquette » (rendue si l'espace en a), « Rechercher une affaire », mêmes libellés, mêmes `label`, mêmes 40 px — et le panneau « Champs de l'affaire » du §5.92 y est
  **réemployé tel quel** (bouton secondaire, icône `SlidersHorizontal`) ; « Sans activité depuis… jours » est un champ de 16 caractères, aide sous lui, refus « Indiquez un
  nombre entier de 1 à 3 650. » en `--color-danger` avec `aria-invalid`. La portée (« Ce channel », « Tout le track », « Tout l'espace ») est un `fieldset` de trois boutons
  radio ; les deux dernières sont éteintes aux non-administrateurs, avec leur motif sous le groupe ; en modification, **elle est dite, non éditable**.
- **MODIFIER NE RÉÉCRIT QUE CE QUI A CHANGÉ** (revue de `p2enjoy-crm-06`, F2) : le formulaire part de la règle enregistrée, jamais d'une recomposition complète — le fuseau stocké, les filtres de champ non proposés restent —, et « Enregistrer » reste éteint tant que rien n'a changé. **Une lecture qui garnit le formulaire** (étiquettes, champs de l'affaire, règle enregistrée) **qui échoue le dit**, dans un bloc `role="alert"` aux jetons de danger avec « Réessayer » : un critère ne disparaît jamais sans un mot (§5.8).
- **LA RÈGLE VIDE EST REFUSÉE DÈS L'ÉCRAN**, motif visible sous le formulaire, « Créer le couloir » éteint — **un champ requis, non un droit calculé** (§5.50), comme le titre
  d'une affaire. **L'aperçu** est une région `role="status"` en 13 px `--color-text-2` : « Cette règle retient N affaires de ce channel. », relu à chaque changement d'un
  critère, mais **à `Entrée` ou en quittant le champ** pour la recherche et « sans activité » (aucune temporisation) ; une réponse périmée est ignorée ; un échec le dit sans
  empêcher d'enregistrer. Pendant l'envoi le bouton dit « Création… » ou « Enregistrement… » et est éteint ; **un refus** s'écrit sous le formulaire, `role="alert"`, aux
  jetons de danger, la saisie conservée (§5.7 ter) ; **un succès** referme, relit, annonce et rend le focus à la commande ouvrante.
- **LE MODE SÉLECTION** (« par sélection », « ajouter », « sortir ») **SUSPEND le glisser-déposer d'étape** — poignées masquées, `draggable="false"` — et pose **une case sous
  chaque carte visible** : la case native de **24 px** (`size-6`, §5.7 bis — `size-5` n'est pas engendré, §11), dans une ligne de `--size-target` dont le libellé
  « Sélectionner » sert de cible étendue ; son nom accessible est « Sélectionner « {titre} » ». En mode « ajouter », une carte déjà dans le couloir est **cochée et éteinte**,
  « Déjà dans ce couloir » ; en mode « sortir », seules les cartes du couloir portent une case. **L'exclusivité est dite avant le geste** : « 2 de ces affaires quitteront leur
  couloir actuel. ».
- **LA BARRE DU MODE EST COLLÉE AU BAS DE LA FENÊTRE, EN `fixed`, ET NON EN `sticky`.** *Trouvé en regardant une capture (`CLAUDE.md` §16) :* écrite d'abord en `sticky bottom-0`
  comme le §7.6 le disait, elle restait au bas du CONTENU, sous trente cartes, hors de vue — le `<main>` de la coquille est un conteneur de défilement (`overflow-x-auto`) qui ne
  défile pas verticalement, la fenêtre seule le fait, et un `sticky` s'y colle à son bord à lui. La barre est donc `fixed`, à 8 px du bas, **alignée sur la colonne de contenu**
  par un **emplacement dans le flux** — même largeur, même hauteur, mesurés —, qui lui réserve sa place : elle ne recouvre jamais la dernière carte. Elle est `role="region"`
  nommée « Sélection d'affaires », `--color-surface`, bordure `--color-border`, `--radius-lg`, `--shadow-card-hover`, en `z-10` — **sous le guide flottant (`z-20`, §5.49)**, dont
  la pastille passe devant son extrémité droite, qui ne porte aucune commande. Elle porte : le compte (`role="status"`, 14 px `font-medium`), le champ « Nom » et « Créer le couloir »
  (« par sélection »), « Ajouter N affaires au couloir X » ou « Sortir N affaires du couloir X », « Annuler », l'exclusivité, « Le couloir sera créé vide. » et la phrase qui dit le
  glisser suspendu. **Sous 768 px elle se replie en colonne**, sans défilement horizontal. Un refus s'écrit dans la barre, `role="alert"`, **la sélection est conservée**.
  `Échap`, de n'importe où dans la page, quitte le mode et rend le focus à la commande ouvrante ; « par sélection » met le focus dans « Nom », les deux autres sur la première case.
- **L'IMPORT** est une liste dans le flux : une ligne par couloir — le nom, l'icône et le texte de **nature** (« Par règle », « Par sélection »), la **portée** (« Du track »,
  « De l'espace », icône `Link2`, § 5.118), « Utilisé dans N channels » (« aucun channel » à zéro : un couloir qu'aucun channel n'emploie encore —, **jamais un nom de channel**)
  et un bouton « Importer », **un geste par ligne**, sans case ni validation d'ensemble. Un conflit laisse le panneau ouvert et s'écrit sous la ligne, `role="alert"`, avec le nombre
  d'affaires. États : squelette de trois lignes, vide qui dit pourquoi, échec avec « Réessayer ». Le focus entre sur la première ligne, `Échap` referme.
- **LA CONFIRMATION DE SUPPRESSION** est celle du §5.13 (`ConfirmationArchivage`), dans le flux, jamais en modale : le focus entre sur le bouton destructif « Supprimer », `Échap` et
  « Annuler » referment et rendent le focus. Elle **nomme le couloir** et ce que le geste fait — « Les affaires ne sont pas touchées : elles reviennent hors couloir ou dans un
  autre couloir. Une sélection manuelle est perdue. » —, et pour un couloir importé supprimé pour tous, **le nombre de channels** qui l'emploient. Le refus s'y écrit.
- **ANNONCES ET TEXTES** : chaque geste, et chaque refus, est dit dans la région vivante du board (`live.lanes.*`) ; les textes sont les clés `lanes.menu.*`, `lanes.action.*`,
  `lanes.form.*`, `lanes.select.*`, `lanes.import.*`, `lanes.delete.*`, `lanes.error.*` de `webapp/src/i18n/fr.ts` (§10), les pluriels et le zéro sont des clés, **les guillemets
  français encadrent leur contenu d'espaces insécables** (§5.51). Un refus de la base est traduit en une phrase ; jamais son code ni son message.
- **Aucune couleur, aucun jeton nouveaux.** Une icône Lucide nouvelle, **`Rows3`**, réservée au bouton « Couloirs » ; `Ellipsis`, `Pencil`, `ArrowUp`, `ArrowDown`, `Plus`, `Minus`,
  `Unlink`, `Trash2`, `SlidersHorizontal` sont réemployées pour leur sens existant.
- **Preuves** : unitaires (`couloirs-ecriture.test.ts`, `MenuCouloirs.test.tsx`, `FormulaireCouloir.test.tsx`, `ImportCouloir.test.tsx`, `BarreSelection.test.tsx`,
  `BoardCouloirsGestes.test.tsx`), E2E souris, clavier, refus par requête directe et quatre paliers (`e2e/ui/couloirs-gestes.spec.ts`), captures
  `docs/captures/CRM-130/couloirs-{menu,formulaire,selection,menu-bande,confirmation}-*.jpg`.

### 5.120 Un message trop volumineux : un bloc d'avertissement à la place du corps — `INC-393` T2

*Écrit le 2026-12-01 avec le code (décisions 1107 et 1126), après lecture des fondations de ce document (palette, jetons, états, accessibilité §8, icônes §9, textes §10) et du §5.95, dont il reprend la forme.* Ce que la base garde et ce que le service fait sont spécifiés par `docs/SPEC-mail-subsystem.md` §38 ; ces règles ne disent que de quoi l'écran a l'air.

- **Le bloc REMPLACE le corps, il ne s'y ajoute pas.** Pour un message dont `body_skip_reason` vaut `too_large` (annoncé au-dessus de la borne d'import ; seuls ses en-têtes sont gardés), `CorpsMessage` n'est pas monté : ni cadre isolé (§5.100), ni « Afficher les images », ni texte ; la liste des pièces n'est pas rendue — il n'y en a aucune. **Les en-têtes sont ceux de l'en-tête ordinaire du panneau** (objet, expéditeur, destinataires, date) : rien de nouveau n'y est montré.
- **Un groupe nommé, jamais une alerte** : `role="group"` nommé « Message trop volumineux », `--color-accent-soft` / `--color-accent-on-soft` (4,72:1, §12.5), `--radius-lg`, rembourrage 12 px, icône Lucide `TriangleAlert` de 16 px, décorative (`aria-hidden`) — la forme de l'avertissement de la pièce non analysée (§5.95) : une consigne, pas une erreur (§5.79, §5.90). Aucun jeton, aucune couleur, aucune icône nouvelle.
- **La phrase** : « Ce message pèse {taille} : il dépasse la taille que le CRM importe. Son contenu et ses pièces jointes n'ont pas été conservés ; seuls ses en-têtes le sont. Ouvrez-le dans la boîte d'où il vient. » La taille est celle ANNONCÉE par le serveur, formatée comme celle d'une pièce (`tailleLisible`, §5.80 : « 41,5 Mo »). La phrase est dans le dictionnaire (`inbox.message.tooLarge.*`, §10).
- **Aucune commande dans le bloc** : une consigne, pas un geste ; la tabulation le traverse sans s'y arrêter. Le groupe nommé est lu par le lecteur d'écran à sa place dans l'ordre du panneau. **On peut répondre au message, le classer, le mettre en sommeil, le supprimer** : la réponse ne cite rien de son corps.
- **Responsive** : le bloc prend toute la largeur du panneau et son texte passe à la ligne (observé à 390 px, sans défilement horizontal) ; il tolère un texte 40 % plus long (§10).
- **Limite nommée** : la ligne de la liste ne porte pas de marque propre — le message y paraît sans extrait (`docs/SPEC-mail-subsystem.md` §38.12).

### 5.121 Le bandeau d'une boîte mail en erreur — `CRM-167`

*Écrit le 2026-12-10, avant le code.* Dans l'inbox, SOUS la barre de titre et AU-DESSUS des trois panneaux, une carte pleine largeur, `--radius-card`, fond `--color-danger-soft`, bordure `--color-danger`, icône Lucide `MailWarning` (`aria-hidden`) avant la phrase. **Une ligne par boîte**, trois au plus, puis « et N autre(s) boîte(s) en erreur » ; chaque ligne : « La boîte « X » ne relève plus depuis N h (ou N j) — <motif>. Les nouveaux mails n'arrivent pas. » et **un lien** « Voir l'état de la boîte » (jamais un bouton : il mène ailleurs). **Il ne se ferme pas** — pas de croix : le fermer cacherait la panne ; il disparaît quand la boîte revient. `role="alert"` à l'apparition, puis `role="status"` ; le contraste du texte sur `--color-danger-soft` est mesuré ≥ 4,5:1 ; le lien porte un focus visible. Sous 768 px, le lien passe sous la phrase, pleine largeur ; sous 390 px, la phrase se replie sur trois lignes au plus sans débordement. **États** : chargement — rien (un bandeau absent n'est pas une panne) ; erreur de lecture du bandeau — une ligne neutre « L'état des boîtes n'a pas pu être lu » avec « Réessayer » ; aucune boîte en erreur — aucun bandeau. **La cloche** porte la ligne du type `mail_account_error` avec la même icône ; levée, l'icône passe en `--color-success` et la ligne dit « rétablie ». Le bandeau est un composant de l'inbox, pas du `Shell` : aucune autre page ne le porte.
