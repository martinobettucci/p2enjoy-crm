# Saisie de temps et coût du personnel — `CRM-098`

*Écrite le 2026-10-11, avant tout code, sur les arbitrages du responsable consignés en décision 621
(`docs/JOURNAL.md`). Unité de backlog : `CRM-098` (`docs/BACKLOG.md`). Règles visuelles :
`docs/DESIGN_SYSTEM.md` §5.54. Schéma : `docs/SCHEMA.md`, « Migration `0087` ».*

*Complétée le 2026-10-23 par le §7.6 — la saisie depuis la fiche d'une affaire, unité `CRM-106`, décision 630 ;
règles visuelles : `docs/DESIGN_SYSTEM.md` §5.54 bis.*

*Noms mis à jour le 2026-11-29 par `INC-286` lot 3 (§12, décision 1073) : les tables sont `time_entries` et `staff_costs`, la colonne du jour `worked_on`, la fonction `public.valued_time` ; les §1 à §11 disent les noms d'aujourd'hui, le §12 dit d'où ils viennent (`saisies_temps`, `couts_personnel`, `temps_valorise`, `jour`, `date_effet`, `cout_quart`, `devise`, `montant`).*

Les choix que la décision 621 ne tranche pas et que cette spécification arrête sont marqués **[choix de
rédaction]** : ils se contestent comme une décision, pas comme un détail.

## 1. Le modèle en une phrase

Chaque **membre** d'un espace saisit, jour par jour, le **temps** qu'il a passé sur un **track**, un **channel** ou une
**affaire** ; chaque membre a un **coût par quart de journée**, **versionné** par date d'effet ; le temps, valorisé par la
version en vigueur le jour travaillé, donne le **coût du personnel** d'un track, d'un channel et d'une affaire.

Exemple : le mardi 13 octobre, Camille passe deux quarts sur l'affaire « Refonte Sogexia » et deux quarts sur le
channel « Prospection » (sans affaire précise). Son coût par quart est de 120 € depuis le 1er octobre : la journée
coûte 480 €, dont 240 € à l'affaire — et donc à son channel et à son track.

## 2. Les unités

| Unité | Valeur | Origine |
|---|---|---|
| journée | **7 heures** = 420 minutes | décision 621, point 10 |
| quart | **1 h 45** = 105 minutes | un quart de journée |
| saisie en heures | au **quart d'heure** (15 minutes) | [choix de rédaction] — le plus fin qui reste lisible |

**Le temps est conservé en minutes**, seule unité commune aux deux modes de saisie (décision 621, point 9). Un quart est
une saisie de 105 minutes ; une heure, de 60. Rien ne distingue en base une saisie faite en quarts d'une saisie faite en
heures : l'écran déduit le mode d'une journée de ses valeurs (§6.3).

**Plafond : 420 minutes par personne et par date**, toutes cibles confondues, quel que soit le mode (décision 621, points
4 et 10). Refusé en base. **Il se compte par espace** [précision de T1] : un refus calculé sur un autre espace
trahirait à un administrateur ce qui s'y trouve, et le produit n'a qu'un espace en pratique.

## 3. Objets

### 3.1 `staff_costs` — le coût par quart d'un membre, versionné

| Attribut | Règle |
|---|---|
| `workspace_id` | non nul, `on delete cascade` |
| `profile_id` | non nul — la personne ; **membre de l'espace, ou y ayant déjà saisi du temps**, à la création (un administrateur du domaine, `docs/SPEC-session-sso.md` §6.1 bis, n'a pas de ligne d'appartenance) ; tenue par `NO ACTION` |
| `effective_on` | `date`, non nulle |
| `day_quarter_cost` | `numeric(10,2)`, non nul, **≥ 0** — le coût d'un quart (105 minutes) |
| `currency` | `text`, défaut `'EUR'`, `^[A-Z]{3}$` — la convention de `budgets.currency` |
| `created_by`, `created_at` | posés par la base |

- **Unique** sur `(workspace_id, profile_id, effective_on)`.
- **Une version ne se modifie jamais** : augmenter quelqu'un, c'est créer une version (décision 621, demande).
- **Aucune rétroactivité** [choix de rédaction, conséquence du point 2] : `effective_on` est **au moins la date du jour**
  à la création — sauf pour la **première** version d'une personne, qui peut porter toute date. Ainsi une valorisation
  passée ne change jamais : « une saisie tardive pour un jour ancien garde l'ancien coût ».
- **Supprimer une version** n'est permis que tant qu'elle n'est **pas en vigueur** (`effective_on` > aujourd'hui) — la
  correction d'une augmentation programmée par erreur. Une version en vigueur reste, à jamais.

### 3.2 `time_entries` — le temps passé

| Attribut | Règle |
|---|---|
| `workspace_id` | non nul, `on delete cascade` |
| `profile_id` | non nul — la personne dont c'est le temps ; **`NO ACTION`** [choix de rédaction] : une personne qui a du temps saisi ne se supprime pas, on retire son appartenance (aucune clé `RESTRICT` depuis INC-268 ; la suppression d'un espace entier emporte ses saisies) |
| `worked_on` | `date`, non nulle — le jour travaillé |
| `minutes` | `integer`, **> 0**, **≤ 420**, **multiple de 15** |
| `track_id`, `channel_id`, `card_id` | **exactement une** des trois est renseignée (décision 621, point 1) ; la cible appartient au même espace ; `on delete cascade` |
| `created_by`, `updated_by` | la personne qui a saisi — elle-même, ou l'administrateur qui saisit pour elle (point 7) |
| `created_at`, `updated_at` | posés par la base |

- **Une seule saisie par personne, jour et cible** (trois index uniques partiels, un par sorte de cible) : la cellule
  de la matrice **est** la ligne. Mettre une cellule à zéro **supprime** la ligne ; aucune ligne à zéro n'existe.
- **Le plafond** (§2) est tenu par un déclencheur qui **sérialise** les écritures d'une même personne sur une même date
  (verrou consultatif de transaction) : deux onglets ne peuvent pas dépasser 420 minutes ensemble.
- **Une mise à jour ne change que `minutes`** : déplacer du temps d'une cible à une autre, c'est retirer et saisir.
- **Les week-ends se saisissent** comme les autres jours ; aucun calendrier de jours ouvrés n'est imposé.

## 4. La valorisation

`amount = minutes × day_quarter_cost ÷ 105`, arrondi au centime, où `day_quarter_cost` est celui de **la version de la personne
dont `effective_on` est la plus récente sans dépasser `worked_on`** (décision 621, point 2).

- La valorisation est **calculée à la lecture**, jamais stockée : l'absence de rétroactivité (§3.1) suffit à ce qu'un
  montant passé ne bouge plus, et une saisie faite d'avance prend la bonne version.
- **Une saisie sans version applicable n'est pas valorisée** — montant `null`, jamais zéro (la doctrine de
  `card_costs.actual_cost`) ; l'écran la dit « non valorisée ».
- **Les devises ne s'additionnent pas** : les totaux se rendent par devise, comme ceux des coûts.

## 5. Autorisations — toutes appliquées en base (`CLAUDE.md` §10)

### 5.1 Lecture

| Objet | Lisible par |
|---|---|
| `time_entries` | **la personne elle-même**, et les **administrateurs** de l'espace |
| `staff_costs` | **la personne elle-même** (décision 621, point 3 : « chacun voit aussi son propre coût ») et les **administrateurs** |

Un membre ne voit donc ni le temps ni le coût d'un collègue. Les montants d'un rapport découlent de ces deux lectures :
une fonction `security invoker` ne valorise que ce que l'appelant lit.

### 5.2 Écriture

| Geste | Autorisé à |
|---|---|
| Saisir, modifier, retirer **son** temps | tout **membre** de l'espace — lectrice comprise [choix de rédaction : le temps décrit la personne, non un droit d'écrire sur la cible] — sur une cible qu'il **lit** |
| Saisir, modifier, retirer le temps **d'un autre membre** | un **administrateur** (point 7), sur une cible que **ce membre** lit |
| Créer une version de coût, supprimer une version non en vigueur | un **administrateur** |

Chaque refus se prouve par une requête directe avec le jeton réel du profil (`CLAUDE.md` §10).

## 6. Les lectures et les fonctions

### 6.1 La semaine

La matrice lit, sous la RLS : les saisies de la personne sur la semaine (lundi → dimanche) et la précédente ; les tracks
et channels lisibles, non archivés ; les affaires que portent ces saisies. Une **recherche d'affaire** (titre) ajoute
une ligne.

### 6.2 `public.valued_time(p_from date, p_to date, p_profile uuid default null, p_track uuid default null, p_card uuid default null)`

`stable`, `security invoker`. Une ligne par personne × cible sur la période : `profile_id`, `track_id`, `channel_id`,
`card_id` — **chemin complet** : une saisie sur une affaire rend aussi son channel et son track —, `minutes`, `amount`
(`null` si non valorisé **ou** si l'appelant ne lit pas la version), `currency`, `shared`. Filtres facultatifs : une
personne, un track (ses saisies directes, celles de ses channels et de leurs affaires), une affaire. Elle sert le rapport
mensuel et la série « Personnel ».

**Une affaire à plusieurs rattachements** (`CRM-111` T4.1, décision 814, `docs/SPEC-rattachements.md` §6) : une saisie
posée sur l'affaire paraît sous **chaque** channel rattaché que l'appelant lit, avec le même temps et le même montant, et
`shared` vaut `true` quand il y en a plus d'un. Une ligne par cible garde donc son temps entier ; un **total**, lui, ne
compte une saisie partagée qu'**une fois** — le rapport mensuel, la série « Personnel » d'un track et le temps passé
d'une affaire dans la webapp (`uneFoisChacune`), `crm_time_report` dans le connecteur, et `rentabilite_affaires`. Un
rattachement que l'appelant ne lit pas ne paraît pas, et sa saisie n'est alors pas marquée partagée : rien ne le trahit.

### 6.3 Le mode d'une journée

Une journée s'affiche **en quarts** si toutes ses saisies sont des multiples de 105 minutes, **en heures** sinon. La case
« En heures » d'une journée bascule l'affichage ; elle se coche à tout moment, et ne se **décoche** que si les valeurs
du jour sont toutes des multiples d'un quart — sinon l'écran dit pourquoi elle reste cochée. Le mode n'est pas une
donnée : c'est une lecture des valeurs, rien n'est écrit en le changeant.

## 7. Les écrans

### 7.1 « Temps » — une route de premier niveau

Entrée de barre latérale **« Temps »** (`/temps`), deux onglets : **« Saisie »** et **« Rapport mensuel »**
(`?onglet=rapport`) — le patron des écrans de coûts. Un administrateur dispose d'un sélecteur **« Saisir pour »**, sur
lui-même par défaut.

### 7.2 La matrice de la semaine

- **Lignes** : les tracks lisibles, chacun suivi de ses channels, et sous eux les affaires ajoutées ou reprises
  (point 6) ; une ligne qui portait du temps la semaine précédente est reprise d'office.
- **Colonnes** : lundi → dimanche, puis le total de la ligne. L'en-tête d'un jour porte la date et la case « En heures ».
- **Cellule** : en quarts, une valeur de 0 à 4 ; en heures, de 0 à 7 au quart d'heure. Elle **s'enregistre seule** dès
  que la valeur est arrêtée (le mode des champs du §5.7 ter de la charte).
- **Pied** : le total de chaque jour, et ce qu'il reste avant la journée pleine — « 3 quarts sur 4 », « 6 h 30 sur 7 h ».
- **Navigation** : semaine précédente, semaine suivante, « Cette semaine ». La semaine affichée vit dans l'adresse
  (`/temps?semaine=AAAA-MM-JJ`, le lundi) ; son absence vaut la semaine du jour. La personne choisie dans « Saisir
  pour » n'y vit pas : elle revient à soi au rechargement.
- **Ajouter une affaire** : une recherche par titre, qui ajoute sa ligne sous son channel.

### 7.3 Le rapport mensuel

Une navigation de mois (`?mois=AAAA-MM`, le mois du jour par défaut) : « Mois précédent », « Mois suivant », « Ce
mois-ci » — *révisé le 2026-11-01 (INC-333, décision 801)* : le champ `type="month"` ne se saisissait pas dans Firefox.
Pour un membre : **son** mois — une ligne par cible (track › channel › affaire), le temps en jours
et en heures, le montant par devise, et les totaux. Pour un administrateur : en plus, une personne ou **« Toute
l'équipe »**, avec un tableau par personne. Une saisie non valorisée est comptée en temps et dite « non valorisée ».
*Depuis `CRM-111` T4.2 (décision 814)* : une saisie sur une affaire rattachée à plusieurs channels lisibles paraît sous
chacun (§6.2), sa ligne marquée **« partagée »**, et le total ne la compte qu'une fois ; une mention sous le tableau le
dit dès qu'une ligne est partagée (`docs/DESIGN_SYSTEM.md` §5.54, « La saisie partagée »).

### 7.4 Réglages ▸ « Coût du personnel » — administrateurs

Adresse : `/reglages/cout-personnel`, atteinte depuis l'index des réglages. Les personnes listées sont les membres de
l'espace et celles qui y ont déjà saisi du temps (un administrateur du domaine, §3.1).

La liste des membres, avec le coût en vigueur et la prochaine version programmée ; l'ajout d'une version (coût par
quart, devise, date d'effet — aujourd'hui au plus tôt, toute date pour une première version) ; l'historique des versions
de chacun ; la suppression d'une version programmée.

### 7.4 bis Calculer le coût par quart depuis le coût mensuel — `CRM-107` (décision 631)

Le formulaire « Nouvelle version » (§7.4) porte un calculateur, **replié** par défaut [choix de rédaction] : « Calculer
depuis le coût mensuel ». Les points 1 à 3 sont les arbitrages du responsable (2026-10-23).

1. **Les champs** : salaire brut mensuel (montant), charges sociales patronales (**% du brut**), frais de gestion
   (montant par mois), avantages (montant par mois), **jours travaillés par an** (entier, **218** par défaut). Les
   montants sont dans la devise de la version. Un champ vide vaut zéro, sauf le salaire, requis, et les jours, qui
   reprennent 218.
2. **Le calcul** :
   `coût mensuel complet = brut × (1 + charges ÷ 100) + frais + avantages` ;
   `coût par quart = coût mensuel complet × 12 ÷ (jours × 4)`, arrondi au centime le plus proche.
   Exemple : 3 000 de brut, 42 % de charges, 150 de frais, 100 d'avantages, 218 jours → 4 510 par mois, 62,06 par quart.
3. **Calculateur seulement** : rien de ce qu'il reçoit n'est enregistré. Seul le coût par quart l'est, par le geste
   « Enregistrer la version » d'aujourd'hui. Aucune migration.
4. Le résultat — coût mensuel complet et coût par quart — se lit **en direct** ; il ne passe dans « Coût par quart » que
   par le geste **« Utiliser ce coût »**, qui ne crée rien [choix de rédaction].
5. **Bornes** [choix de rédaction] : montants ≥ 0 ; charges de 0 à 100 ; jours entiers de 1 à 366. Hors bornes, le
   résultat ne s'affiche pas et le champ fautif dit pourquoi. La virgule et le point valent séparateur décimal.
6. **Rien ne persiste côté client** (`CLAUDE.md` §11) : refermer le formulaire oublie les valeurs.
7. **Connecteur MCP** (réponse du responsable, 2026-10-23, `CLAUDE.md` « Spécificités du projet ») : **non** — une aide
   de calcul d'interface, qui n'enregistre rien, n'a pas d'outil.

### 7.5 La série « Personnel » — à côté des coûts existants (point 8)

Sur l'**écran de coûts d'un track** : un bloc « Coût du personnel » — temps et montant du track, par channel, sur la
période choisie (mois par défaut). *Depuis le 2026-11-01 (INC-333, décision 801)*, le mois se choisit par la navigation
de mois du rapport (§7.3) et vit dans l'adresse de l'onglet « Vue d'ensemble » (`?mois=AAAA-MM`, le mois du jour jamais
écrit). Dans la **fiche d'une affaire** : un bloc « Temps passé » — temps et montant. Les deux
ne se mêlent ni aux budgets, ni aux lignes de coût, ni à l'histogramme. **Leur portée est écrite** : un membre n'y lit
que **son** temps (§5.1), et le bloc le dit — « votre temps » ; un administrateur lit celui de toute l'équipe.
*Depuis `CRM-111` T4.2* : une saisie partagée entre deux channels du track compte sous chacun, une fois au total, et le
bloc du track le dit par la même mention que le rapport (§7.3) ; le bloc « Temps passé » de la fiche n'a qu'un cumul,
compté une fois.
Depuis `CRM-106`, le bloc « Temps passé » porte aussi la **saisie** de son temps sur l'affaire (§7.6).

### 7.6 Saisir son temps depuis la fiche d'une affaire — `CRM-106` (décision 630)

Le bloc « Temps passé » de la fiche (§7.5) porte, sous son résumé, la **bande de la semaine** : la ligne de l'affaire
extraite de la matrice (§7.2). Les points 1 à 3 sont les arbitrages du responsable (2026-10-23) ; les autres sont des
**[choix de rédaction]**.

1. **Forme.** Sept cellules, du lundi au dimanche, puis le total de la semaine de l'affaire. Chaque cellule est **celle
   de la matrice** : en quarts de 0 à 4, en heures de 0 à 7 au quart d'heure, vide vaut zéro, elle s'enregistre seule,
   `Entrée` l'enregistre, `Échap` rétablit la valeur, les flèches gauche et droite vont d'un jour à l'autre.
2. **Une valeur remplace** celle que la personne a déjà saisie ce jour-là sur l'affaire ; zéro retire la ligne (§3.2).
   Rien ne s'additionne.
3. **Son temps seulement.** La bande saisit le temps de la personne connectée, quel que soit son rôle — lectrice
   comprise (§5.2), administrateur compris. Aucun « Saisir pour » : il reste sur l'écran « Temps » (§7.1).
4. **Le jour se lit sur toutes ses saisies.** L'en-tête d'un jour porte la case « En heures » du §6.3, et le mode du jour
   se déduit de **toutes** les saisies de la personne ce jour-là, toutes cibles confondues — le même jour se lit de la
   même façon dans la fiche et dans la matrice. Le pied de chaque jour dit le total de la journée **toutes cibles
   confondues** (« 3 quarts sur 4 ») : c'est ce que compte le plafond (§2). Une valeur qui dépasserait la journée est
   annoncée avant l'envoi ; la base reste seule juge.
5. **La lecture.** Les saisies de la personne sur la semaine affichée, toutes cibles (`time_entries`, filtrées sur
   l'espace et la personne) — aucune lecture de l'arborescence. Pour un administrateur, la RLS rendrait le temps de
   chacun : le filtre sur la personne est donc écrit dans la requête.
6. **La navigation.** « Semaine précédente », « Semaine suivante », « Cette semaine ». La semaine **ne vit pas dans
   l'adresse** : l'adresse d'une fiche désigne l'affaire, et un lien partagé n'emporte pas de semaine. Un lien **« Ouvrir
   dans Temps »** mène à la matrice de la même semaine (`/temps?semaine=AAAA-MM-JJ`).
7. **La portée est écrite.** La bande dit « Votre semaine » : pour un administrateur, le résumé au-dessus compte toute
   l'équipe, la bande son seul temps.
8. **Le résumé se relit** après chaque enregistrement accepté — le temps depuis le premier jour et son coût.
9. **Aucun motif de lecture seule** : le motif de la fiche (`CRM-093`) dit le droit d'écrire l'affaire ; le temps décrit
   la personne. Un refus de la base (la personne ne lit plus l'affaire, plafond, conflit) se dit sur la cellule, avec
   les messages de la matrice.
10. **Aucune règle nouvelle en base** : `app.can_write_time_entry` exige déjà que la personne lise l'affaire, le plafond
    compte toutes les cibles, l'unicité tient une ligne par personne, jour et affaire (migration `0087`).
11. **Connecteur MCP** (réponse du responsable, 2026-10-23, `CLAUDE.md` « Spécificités du projet ») : **déjà couvert**
    par `CRM-104` — famille `temps`, actions `ajouter` et `modifier` (`docs/SPEC-mcp.md` §6.1) ; `crm_time_entry_add` et
    `crm_time_entry_update` figurent à son catalogue cible (§9.2), **pas encore codé** : la tranche `temps` de `CRM-104`
    devra accepter une affaire pour cible, comme la base le permet déjà. Aucun outil de plus au catalogue.

## 8. Jeu de démonstration

Des versions de coût pour les trois comptes du seed — dont une augmentation programmée dans le futur et une personne
sans version (saisies « non valorisées ») —, et des saisies sur les quatre dernières semaines, en quarts et une journée
en heures (cinq cibles dans la journée), créées par la vraie API sous le jeton de chaque profil. Section du seed et
contrat : `docs/SPEC-seed.md` (à écrire avec la tranche qui les pose).

## 9. Ce qui n'est pas au périmètre

- aucune validation ni verrouillage de mois, aucun circuit d'approbation ;
- aucun calendrier de jours fériés, de congés ou d'absences ;
- aucune facturation au temps passé, aucun taux de vente ;
- aucune conversion de devise ;
- aucun export — `CRM-071` porte l'import/export ;
- aucun chronomètre ni saisie automatique.

## 10. Découpage

| Tranche | Contenu |
|---|---|
| **T1** | Migration `0087` : les deux tables, la RLS, le plafond, la non-rétroactivité, `valued_time` ; pgTAP |
| **T2** | Écran « Temps », onglet « Saisie » : matrice, case « En heures », navigation, ajout d'une affaire, « Saisir pour » ; unitaires |
| **T3** | Réglages « Coût du personnel », rapport mensuel, série « Personnel » des coûts du track et de la fiche ; unitaires |
| **T4** | API (refus avec jetons réels), E2E souris et clavier, captures aux quatre paliers, seed, manuel, campagnes |
| **T5** | Production : migration en fenêtre avec instantané, constat |

`CRM-106` (§7.6) se découpe à part : T1 la spécification ; T2 la bande et ses unitaires ; T3 l'API, l'E2E, les captures,
le manuel, les campagnes ; T4 la livraison de la webapp.

## 11. Preuves

- **pgTAP** : unités et plafond (420, multiple de 15, cible unique, sérialisation) ; versions immuables, non
  rétroactives sauf la première, supprimables seulement avant leur effet ; valorisation par date d'effet, `null` sans
  version, devises séparées ; RLS — la personne, l'administrateur, le collègue refusé, la lectrice qui saisit le sien ;
  l'administrateur qui saisit pour autrui sur une cible que l'autre lit, et non sur une autre.
- **API** : chaque refus avec le jeton réel ; le plafond par deux écritures concurrentes.
- **Unitaires** : le mode d'une journée, les conversions minutes ↔ quarts ↔ heures, la matrice, le rapport.
- **E2E** : une semaine saisie à la souris et au clavier, une journée en heures, le rapport mensuel, une version de coût
  programmée, la série « Personnel » ; refus d'un collègue ; quatre paliers ; captures observées.

### 11 bis. Preuves de `CRM-106` (§7.6)

- **Unitaires** : la bande lit la semaine de la seule personne connectée ; le mode d'un jour et le total du pied
  comptent les saisies des autres cibles ; une valeur remplace, zéro retire ; le plafond annoncé sans envoi ; une seule
  écriture à la fois (`Entrée` puis sortie du champ) ; le résumé relu après un enregistrement ; la navigation et le lien
  « Ouvrir dans Temps » ; aucun motif de lecture seule n'éteint la bande.
- **API** : la saisie sur une affaire avec le jeton réel d'un membre qui la lit ; le refus pour une affaire qu'il ne lit
  pas.
- **E2E** : une semaine saisie à la souris et au clavier depuis la fiche, relue dans l'écran « Temps » et en base ; une
  journée en heures ; un remplacement et un retrait ; le plafond atteint par une autre cible ; la lectrice qui saisit
  le sien ; l'administrateur dont la bande ne saisit que son temps ; quatre paliers sans défilement de page ; captures
  observées.

## 12. Le temps et le coût du personnel en anglais — `INC-286` lot 3 (décisions 658, 1004, 1030, 1050 et 1056)

*Écrite le 2026-11-29 **avant la première ligne de code** (`CLAUDE.md` §5), par la session `p2enjoy-crm-30`, sur le modèle exact du lot 1 (`docs/SPEC-mcp.md` §19) et du lot 2 (`docs/SPEC-plateforme.md` §13). Unité de backlog : `docs/BACKLOG.md`, « Lot I — `INC-286` lot 3 ». Plan d'origine : `docs/INCONSISTENCY_REPORT.md` `INC-286`, lot 3. Règles de nommage : `docs/DAT.md` §12 bis. **Arbitré par le responsable le 2026-11-29** (décisions 1050 et 1056 : lots 2 à 10 maintenant, lot par lot, dans l'ordre du plan). La liste ci-dessous est **relevée de nouveau au catalogue** de la base de développement (migrations jusqu'à `0210`, la `0211` du lot 2 n'étant pas encore poussée) le 2026-11-29, comme le plan l'exige : elle ajoute au plan les six fonctions d'appui du domaine dans `app`, les sept politiques RLS des deux tables, les clés étrangères que la webapp et le connecteur **nomment** dans leurs lectures, et corrige une unité du plan (§12.8, point 2).*

### 12.1 Ce que l'unité fait, et ce qu'elle ne fait pas

**Elle fait.** Elle renomme **tout ce que le temps et le coût du personnel stockent ou exposent en français** : les deux tables (`saisies_temps`, `couts_personnel`), leurs quatre colonnes françaises (`jour`, `date_effet`, `cout_quart`, `devise`), leurs index, contraintes et déclencheurs ; les **six fonctions d'appui** du domaine dans `app` (le plan n'en nommait aucune : elles portent les noms des tables, et les laisser au lot 8 les ferait renommer deux fois, le domaine à demi — le raisonnement du lot 2) ; les **sept politiques RLS** des deux tables (leur nom est celui de la table : les laisser au lot 9 les ferait renommer deux fois) ; la fonction publique `temps_valorise`, ses deux paramètres de période et ses deux colonnes françaises de réponse (`montant`, `devise`). Il n'y a **aucune valeur d'énumération à convertir** et **aucune clé JSON stockée** : le domaine ne stocke ni liste fermée française ni détail (relevé : aucune colonne `text` à contrainte de valeurs, hors `devise` qui porte un code ISO) — la migration est un **renommage pur**, sans conversion de lignes. La webapp, le service `mcp`, le seed, les tests, les scripts et les documents suivent **dans le même changement** (décision 658, règle 10 : directement, sans alias).

**Elle ne fait pas.**
- **Aucune fonctionnalité nouvelle**, aucun écran changé, aucune règle d'accès modifiée : chaque fonction garde sa garde, son `security definer` ou `invoker`, son `search_path` vide, sa volatilité et ses privilèges, un par un ; chaque politique garde son expression, **au nom de la table près**.
- **Les codes d'erreur** que lèvent les déclencheurs du domaine (relevés à la rédaction du code, §12.3 point 8) **restent** : ils sont le lot 7, avec la table de traduction de la webapp.
- **Le verrou consultatif du plafond** : `app.time_entries_enforce_cap` hache la chaîne `'saisies_temps:' || profile || ':' || jour` (`pg_advisory_xact_lock`, §3.2) ; **cette chaîne ne change pas** — c'est une valeur, pas un identifiant stocké, et la changer ferait cohabiter deux verrous pendant un déploiement (le raisonnement du verrou `p2enjoy-crm/superadmins` au lot 2) ; seuls les noms de colonne qui l'alimentent suivent. Les **messages** des `raise exception` du domaine (`'plafond journalier'`, `'version retroactive'`…) sont des codes d'erreur : lot 7.
- **`rentabilite_affaires`** (la lecture de rentabilité), **`entonnoir_conversion`**, **`move_track`**, **`track_move_preview`**, **`app.track_move_people`**, **`app.track_move_refusals`**, **`app.purge_trash`** et **`app.trash_move_time_entries`** : leurs **noms** et ceux de leurs paramètres et colonnes de réponse **ne changent pas** dans ce lot (lots 6 et 8) ; seuls leurs **corps** sont **repris** (§12.3 point 6), parce qu'ils citent les tables et colonnes renommées. **`app.trash_move_time_entries`** est déjà conforme.
- **Le code français** qui emploie ces contrats (`ReglagesCoutPersonnel`, `CalculateurCoutQuart`, `lireCoutsPersonnel`, `SaisieTemps`, `RapportTemps`…) **garde son nom** (règle 9) ; seules changent les **chaînes de contrat** qu'il porte (noms de tables, de colonnes, de clés étrangères nommées, de fonction et de paramètres).
- **Les textes de l'interface** (« Coût du personnel », « Temps ») : inchangés ; le manuel (chapitres 27 à 29) ne cite aucun nom de table ni de colonne : il est **vérifié, non réécrit**.

**Connecteur MCP** (`CLAUDE.md`, « Toute fonctionnalité pose la question du connecteur MCP ») : **les deux questions ne se posent pas** — aucune fonctionnalité nouvelle ni modifiée, aucune famille nouvelle (`time` existe, lot 1). **Le service `mcp` est impacté** : `mcp/crm_mcp/outils/temps.py` lit `saisies_temps` et `temps_valorise`, **nomme les clés étrangères** `saisies_temps_track_fkey`, `saisies_temps_channel_fkey`, `saisies_temps_card_fkey` dans ses lectures plongées, et **reconnaît le refus de `saisies_temps_minutes_check`** par le nom de la contrainte (`mcp/tests/test_temps.py`, `test_integration_temps.py`). Ces chaînes suivent le renommage (§12.4). Les noms d'outils (`crm_time_report`, `crm_time_set`…) **ne changent pas** : ils sont déjà en anglais.

### 12.2 Les correspondances

**Tables** (règle 1 : au pluriel, préfixées par l'objet parent) :

| Avant | Après | Contenu |
|---|---|---|
| `saisies_temps` | `time_entries` | le temps passé par une personne un jour sur une cible (§3.2) |
| `couts_personnel` | `staff_costs` | le coût par quart de journée d'une personne, versionné par date d'effet (§3.1) |

**Colonnes** (règle 2 : `*_on` pour une date ; **une notion garde un seul nom**, celui de `budgets.currency` pour la devise) :

| Table | Avant | Après |
|---|---|---|
| `time_entries` | `jour` | `worked_on` |
| | `id`, `workspace_id`, `profile_id`, `minutes`, `track_id`, `channel_id`, `card_id`, `created_by`, `updated_by`, `created_at`, `updated_at` | inchangées |
| `staff_costs` | `date_effet` | `effective_on` |
| | `cout_quart` | `day_quarter_cost` (**et non `quarter_hour_cost`** du plan : un « quart » est un quart de **journée**, 105 minutes — §2 ; un quart d'heure en ferait 15 minutes ; §12.8, point 2) |
| | `devise` | `currency` (comme `budgets.currency`, `card_costs.currency`) |
| | `id`, `workspace_id`, `profile_id`, `created_by`, `created_at` | inchangées |

**Index, contraintes** (renommés par `alter … rename`, **relevés au catalogue** — un nom oublié casserait un `alter` plus tard) :
`saisies_temps_pkey` → `time_entries_pkey` ; `saisies_temps_card_key`, `saisies_temps_channel_key`, `saisies_temps_track_key` → `time_entries_card_key`, `time_entries_channel_key`, `time_entries_track_key` ; `saisies_temps_espace_jour_idx` → `time_entries_workspace_worked_on_idx` ; les clés étrangères `saisies_temps_{card,channel,track}_fkey`, `saisies_temps_{created_by,updated_by,profile_id,workspace_id}_fkey` → `time_entries_*_fkey` (**les trois premières sont nommées par PostgREST** dans les lectures plongées de la webapp et du connecteur : leur nom est un contrat) ; `saisies_temps_cible_check` → `time_entries_target_check` ; `saisies_temps_minutes_check` → `time_entries_minutes_check` (**reconnue par son nom** dans `mcp/crm_mcp/outils/temps.py`) ; `couts_personnel_pkey` → `staff_costs_pkey` ; `couts_personnel_version_key` → `staff_costs_version_key` (« version » est déjà anglais) ; `couts_personnel_cout_quart_check` → `staff_costs_day_quarter_cost_check` ; `couts_personnel_devise_check` → `staff_costs_currency_check` ; `couts_personnel_{created_by,profile_id,workspace_id}_fkey` → `staff_costs_*_fkey`. Les **privilèges** (dont `UPDATE (minutes)` de `authenticated` sur `time_entries`, colonne inchangée), la **RLS activée** et les **commentaires de table** (réécrits, §12.3 point 7) suivent le renommage.

**Politiques RLS** (règle 7 : `<table>_<select|insert|update|delete>_<qualificatif anglais>` ; **sept**, renommées par `alter policy … rename`, expressions inchangées sauf le nom de la fonction d'appui et des colonnes qu'elles citent) :

| Avant | Après |
|---|---|
| `saisies_temps_lecture` | `time_entries_select` |
| `saisies_temps_insertion` | `time_entries_insert` |
| `saisies_temps_maj` | `time_entries_update` |
| `saisies_temps_suppression` | `time_entries_delete` |
| `couts_personnel_lecture` | `staff_costs_select` |
| `couts_personnel_insertion_admin` | `staff_costs_insert_admin` |
| `couts_personnel_suppression_admin` | `staff_costs_delete_admin` |

**Fonctions d'appui `app`** (règle 4 : droits `can_<verbe>_<objet>` ; déclencheurs `<table>_<verbe>` ou `<table>_<before|after>_<opération>` — **la fonction et son déclencheur portent le même nom**, comme au lot 2) :

| Avant | Après |
|---|---|
| `app.saisie_temps_permise(p_workspace, p_profile, p_track, p_channel, p_card)` | `app.can_write_time_entry(p_workspace, p_profile, p_track, p_channel, p_card)` — **renommée** (`alter function … rename`), ses paramètres étant déjà anglais : les deux politiques qui l'appellent (insertion et mise à jour) la suivent sans être recréées |
| `app.saisies_temps_auteur()` (déclencheur `saisies_temps_auteur`) | `app.time_entries_set_author()` (`time_entries_set_author`) |
| `app.saisies_temps_plafond()` (déclencheur `saisies_temps_plafond`) | `app.time_entries_enforce_cap()` (`time_entries_enforce_cap`) — le plafond de 420 minutes (§2) |
| déclencheur `saisies_temps_set_updated_at` | `time_entries_set_updated_at` (la fonction `app.set_updated_at` ne change pas) |
| `app.couts_personnel_avant_insertion()` | `app.staff_costs_before_insert()` |
| `app.couts_personnel_avant_suppression()` | `app.staff_costs_before_delete()` |
| `app.couts_personnel_immuable()` (déclencheur `couts_personnel_immuable`) | `app.staff_costs_refuse_update()` (`staff_costs_refuse_update`) — une version ne se modifie jamais (§3.1) |

**Fonction publique** (règle 3 : une lecture se nomme par ce qu'elle rend) :

| Avant | Après |
|---|---|
| `public.temps_valorise(p_debut, p_fin, p_profile, p_track, p_card)` | `public.valued_time(p_from, p_to, p_profile, p_track, p_card)` |
| colonnes de réponse `montant`, `devise` | `amount`, `currency` (`profile_id`, `track_id`, `channel_id`, `card_id`, `minutes`, `shared`, `workspace_id` : inchangées) |

La fonction change de **type de retour** (deux colonnes renommées) : elle est **recréée** (`drop function` puis `create function`), mêmes propriétaire, `security invoker`, `search_path` vide, `stable`, et **privilèges explicites** (`revoke … from public, anon, authenticated`, puis `grant execute` à `authenticated` et `service_role` — la liste relevée avant). **Ses appelants** (`public.rentabilite_affaires`, la webapp, le connecteur) sont repris au §12.3 point 6 et au §12.4.

**La valeur de source `'saisies_temps'`** que `app.track_move_people` pose dans une `UNION` interne (trois occurrences, `0197`) devient `'time_entries'`. **Relevé** : ces libellés sont des **noms de table** (la liste des tables où une personne est citée), et ils **sortent** dans le détail d'un refus de déplacement, clé `sources`, par `app.track_move_refusals` — jamais stockés ; **aucun consommateur** dans la webapp ni dans les tests (relevé). Elle suit donc le renommage de la table, **par la convention du libellé** (le nom de la table) ; les libellés des tables d'autres lots (`'suggestions_ia'`…) suivent **leur** lot.

### 12.3 La migration

Une migration ordinaire, **un seul fichier, une seule transaction, rejouable** — la **garde d'ensemble R3** de `docs/SPEC-test-harness.md` §3.24 (décisions 1056 et 1066), comme les `0208` et `0211` : en tête, `select to_regclass('public.saisies_temps') is not null as a_appliquer \gset`, puis tout le corps entre `\if :a_appliquer` et `\endif` ; sur une base où son effet est acquis, **son rejeu ne change rien** (`verify-migrations.sh` rejoue chaque fichier, sans exemption nommée) —, au numéro **`0212`**, **posé seulement après le push de la `0211`** (lot 2, `p2enjoy-crm-06`) **et après synchronisation** (le runner refuse une migration plus basse que le registre, décision 1035, `docs/DAT.md` §3.2 bis). Ordre, celui des lots 1 et 2 :

1. **Relevé et garde** : compter les lignes de `time_entries` et de `staff_costs` (avant : `saisies_temps`, `couts_personnel`), et en garder l'**empreinte** (somme de hachages de ligne, colonnes renommées lues sous leurs anciens noms) pour la comparaison finale (`set_config` local). **Lever** (`inc286_etat_inattendu`, `22023`) si l'un des anciens objets manque **sans** que son nouveau existe (une base à demi migrée ne se termine pas en silence).
2. **`alter table … rename`** : les deux tables, les quatre colonnes, les index, contraintes, déclencheurs (§12.2). Les contraintes `check` dont le **texte** cite une colonne renommée (`staff_costs_day_quarter_cost_check`, `staff_costs_currency_check`) se **renomment** (leur expression suit la colonne d'elle-même : PostgreSQL la réécrit au renommage de la colonne).
3. **Politiques** : `alter policy … rename to …` (sept) ; **la fonction d'appui est renommée avant** (`alter function app.saisie_temps_permise rename to can_write_time_entry`) : les deux politiques qui l'appellent (insertion et mise à jour) la suivent par identifiant, **aucune n'est supprimée ni recréée**, aucun instant sans règle.
4. **Déclencheurs et leurs fonctions** : `alter function … rename to …` pour les cinq fonctions de déclencheur et `alter trigger … rename to …` ; **leurs corps** sont repris (`create or replace`) pour porter les tables et colonnes nouvelles (`new.jour` → `new.worked_on`, etc.), logique inchangée, `security definer` ou `invoker` et `search_path` vides **comme avant**.
5. **`public.valued_time`** : `drop function public.temps_valorise(date, date, uuid, uuid, uuid)` puis `create function public.valued_time(...)`, corps repris (tables et colonnes nouvelles, colonnes de réponse renommées), privilèges explicites (§12.2).
6. **Reprendre toute fonction dont le corps cite un ancien nom** : relevé au catalogue de la base de développement, 2026-11-29 (`pg_proc.prosrc ~ '\m(saisies_temps|couts_personnel|temps_valorise|saisie_temps_permise|cout_quart|date_effet)\M'`, **et rejoué après la `0211` et à chaque rebasage** : la `0211` reprend `move_track` et `track_move_preview`, qui citent ces noms ; un corps ajouté entre-temps y entrerait) — le relevé nomme **sept fonctions au-delà de celles des points 4 et 5** : `app.purge_trash`, `app.track_move_people`, `app.track_move_refusals`, `app.trash_move_time_entries`, `public.move_track`, `public.track_move_preview`, `public.rentabilite_affaires` (qui appelle `temps_valorise` et lit `couts_personnel`) — par `create or replace`, **la référence seule changeant** (tables, colonnes `worked_on`/`effective_on`/`day_quarter_cost`/`currency`, appel de `valued_time` et colonnes `amount`/`currency` de sa réponse ; privilèges conservés par `create or replace`, vérifiés). **Les noms de colonnes de réponse de `rentabilite_affaires` ne changent pas** (lot 6). Les corps qui citent `jour` ou `devise` **comme colonne d'une autre table** (l'échéance `jour`, `cards.devise`…) ne sont **pas** touchés : le relevé se fait **par la table**, non par le mot.
7. **Commentaires** (`comment on`) des deux tables et des fonctions qui en portent, citant `INC-286` et cette section.
8. **Codes d'erreur** : le relevé des `raise exception` des cinq fonctions de déclencheur et de `app.can_write_time_entry` est consigné au journal de la décision ; **aucun n'est modifié** (lot 7).
9. **Types** : la migration porte les types, `webapp/src/lib/database.types.ts` est régénéré et son test (`database.types.test-d.ts`) suit (garde `INC-165`). Le **cache de schéma de PostgREST** est rechargé (`notify pgrst, 'reload schema'`), comme aux lots 1 et 2.
10. **Garde finale** : même nombre de lignes, **même empreinte** de chaque table, **aucun ancien nom** dans `pg_class`, `pg_proc.proname`, `pg_attribute`, `pg_constraint`, `pg_trigger`, `pg_policy`, ni dans un corps de fonction (§12.6) ; sinon la migration lève.

**Retour arrière** : une migration inverse, écrite **avec** la migration, **non appliquée**, hors du runner (`supabase/rollback/0212_temps_cout_anglais.inverse.sql`, même ordre, correspondances renversées, **anciennes définitions des fonctions relevées avant la migration**) et décrite dans `docs/PROD_MIGRATIONS.md` ; le renommage est une bijection, rien n'est perdu. Elle suppose que la webapp, le service `mcp` et le seed précédents sont redéployés avec elle. **Sauvegarde** de la base avant l'application en production (`CLAUDE.md` §9, §12).

### 12.4 La webapp, le service `mcp`, le seed, les tests, les scripts

*Relevé du 2026-11-29 (`grep` des noms du §12.2 dans l'arbre, hors historique) — à rejouer avant le code.*

- **Webapp** : `lib/cout-personnel.ts`, `lib/saisie-temps.ts` (lectures et écritures de `time_entries`, la liste de colonnes `COLONNES_SAISIE`, les **clés étrangères nommées**), `lib/rapport-temps.ts` (l'appel de `valued_time` et ses colonnes `amount`/`currency`), `lib/temps-espaces.ts`, `lib/database.types.ts` (régénéré), `lib/database.types.test-d.ts` ; `app/ReglagesCoutPersonnel.tsx`, `app/SeriePersonnel.tsx` et leurs tests (`BandeTempsCard`, `CalculateurCoutQuart`, `RapportTemps`, `SaisieTemps`, `SaisieTempsEspaces`, `cout-personnel`). **Les composants et fonctions du code français ne changent pas de nom** (règle 9) ; les **types** qu'ils portent changent de champs (`jour` → `worked_on`…) : **un renommage de champ par le compilateur**, le typecheck est la liste exacte.
- **Service `mcp`** : `mcp/crm_mcp/outils/temps.py` (lecture et écriture de `time_entries`, appel de `valued_time`, clés étrangères nommées, détection de `time_entries_minutes_check`, colonnes `worked_on`/`amount`/`currency` des réponses) ; `mcp/tests/test_temps.py`, `test_integration_temps.py`. **La réponse d'un outil change de clés** si elle les recopie des colonnes (relevé du code : `jour` → `worked_on` dans `crm_time_report` / `crm_time_set` si ces clés sont émises) : le contrat **d'outil** (`docs/SPEC-mcp.md` §9) est **mis à jour dans le même changement**, sans alias (règle 10) — un assistant redécouvre l'outil à chaque connexion.
- **Seed** : `supabase/seed/apply-seed.sh` (insertions dans `couts_personnel` et `saisies_temps` : tables et colonnes) ; le jeu de `docs/SPEC-seed.md` est **inchangé en substance**.
- **pgTAP** : `0016_preuves_refus`, `0082_saisie_temps`, `0087_recettes`, `0114_corbeille_retention`, `0140_lectures_plusieurs_rattachements`, `0184_deplacement_track`, `0188_temps_valorise_espace`, `0189_plafond_journalier_tous_espaces` mis à jour, **plus** un fichier nouveau pour le lot (§12.6).
- **E2E et scripts** : `e2e/api/saisie-temps.spec.ts`, `saisie-temps-affaire.spec.ts`, `plafond-tous-espaces.spec.ts`, `lectures-plusieurs-rattachements.spec.ts`, `organisations-espaces.spec.ts` ; `e2e/ui/cout-personnel.spec.ts`, `cout-personnel-calcul.spec.ts`, `saisie-temps.spec.ts`, `temps-fiche-affaire.spec.ts`, `temps-partage.spec.ts`, `pilotage-saisie-espaces.spec.ts`, `organisations-espaces.spec.ts`, `connecteur-temps.spec.ts` ; `e2e/manuel/27-29-saisie-temps-recettes.spec.ts` ; les scripts `verify-*.sh` qui citent ces noms (relevé à rejouer).
- **Documents vivants** réécrits : `docs/SPEC-temps.md` §1 à §11 (les noms), `docs/SCHEMA.md` (la section du temps et une section « Migration `0212` »), `docs/DAT.md`, `docs/SPEC-recettes.md`, `docs/SPEC-rattachements.md`, `docs/SPEC-deplacement-track.md`, `docs/SPEC-espace-courant.md`, `docs/SPEC-corbeille.md`, `docs/SPEC-droits-interface.md`, `docs/SPEC-mcp.md`, `docs/PROD_MIGRATIONS.md`, `CHANGELOG.md`. **Ne sont pas réécrits** : l'historique (`JOURNAL.md`, entrées de `BACKLOG.md` et de `INCONSISTENCY_REPORT.md`), les notes des migrations antérieures de `SCHEMA.md`, et les spécifications d'unité écrites avant le lot qui racontent une migration datée (même règle que les lots 1 et 2).
- **`CLAUDE.md`** n'est pas modifié par cette unité.

### 12.5 Mise en œuvre sans casser la pile partagée

Mêmes règles que les lots 1 et 2 (`docs/SPEC-mcp.md` §19.5, `docs/SPEC-plateforme.md` §13.5) : **la répétition se fait sur une copie jetable** de la base du développement (`scripts/restore-drill.sh`), jamais sur la base partagée ; **une seule poussée** pour la migration, la webapp, le service `mcp`, le seed, les tests et les documents, après toutes les preuves de la copie ; **l'application à la base partagée** dans une fenêtre annoncée, sous le verrou de campagne, **après** l'application de la `0211` et **après** que la session de livraison l'a permise ; la livraison en production est un geste de la session de livraison, sur instruction du responsable, **un lot à la fois** (décision 1050). **Les outils de répétition** (`/var/tmp/p2enjoy-crm-30/inc286/` : `rehearsal.sh`, `gen_inverse.py`, `rename286.py`) sont **repris comme modèle**, le jeu de noms étant autre. **Le renommage de la webapp et du service `mcp` se fait sur l'arbre de travail pendant que la base partagée garde les anciens noms** : les tests unitaires (qui ne touchent pas la base) tournent ; **aucun test d'interface ni d'API ne se joue avant l'application** à une base qui porte les nouveaux noms.

### 12.6 Preuves

- **pgTAP** (fichier nouveau, `@verifies` `INC-286` lot 3) : les tables `time_entries` et `staff_costs` et leurs colonnes ; **aucun ancien nom** (`to_regclass`, `pg_proc`, `information_schema.columns`, `pg_constraint`, `pg_trigger`, `pg_policy` ; le corps d'aucune fonction ne cite un ancien nom de **ces** tables) ; les contraintes **tiennent** (minutes ≤ 420, multiple de 15, cible unique, coût ≥ 0, devise `^[A-Z]{3}$`, version unique par personne et date) ; **les anciens noms de table, de fonction et de colonne répondent en erreur** (`42P01`, `42883`, `42703`, et 404 en API) ; les privilèges de chaque fonction **égalent la liste relevée avant** (`valued_time` à `authenticated` et `service_role`, aucun à `anon`) ; **les sept politiques existent** sous leurs noms nouveaux et refusent comme avant (le collègue ne lit ni le temps ni le coût, la lectrice saisit le sien, l'administrateur saisit pour autrui sur une cible que l'autre lit, et non sur une autre) ; le plafond de 420 minutes **tient** (le déclencheur renommé, la sérialisation) ; une version de coût est **immuable**, **non rétroactive** sauf la première, **supprimable** avant son effet (les trois déclencheurs renommés) ; `valued_time` **valorise** à la version en vigueur le jour travaillé, `null` sans version, devises séparées ; les fichiers pgTAP existants, mis à jour, restent verts.
- **Preuve du renommage**, sur la **copie jetable** où l'on a posé **avant** la migration du temps et des versions de coût sur **chacune des trois sortes de cible**, plusieurs personnes, deux devises : les comptes et **l'empreinte de chaque table** égalent ceux d'avant ; `valued_time` rend, **ligne à ligne**, les mêmes montants que `temps_valorise` avant ; `rentabilite_affaires` rend les mêmes lignes ; la **migration inverse** rend l'état d'avant **à l'identique** (empreinte du schéma et des données) ; le relevé avant/après est consigné à `docs/JOURNAL.md`.
- **Rejeu** (`INC-374`, `docs/SPEC-test-harness.md` §3.24) : sur la copie jetable, puis sur la base partagée après application, le fichier **rejoué** par `psql --single-transaction --file`, comme le runner, rend 0 et **ne change rien** — l'empreinte du schéma et celle des données des deux tables sont **identiques** avant et après. Le rejeu doublé par le **vrai runner sur une base recréée** (`verify-migrations.sh`) est joué par la **session de livraison**, dans sa campagne complète (décision 830).
- **API** (`e2e/api`) : saisir, modifier, retirer le temps, créer et supprimer une version de coût, lire `valued_time`, par **requête directe**, jetons réels, **noms nouveaux** ; chaque refus **comme avant** (`CLAUDE.md` §10) ; **les anciens noms → 404**.
- **Unitaires** (Vitest, pytest) : les lecteurs et écrivains de `saisie-temps.ts`, `cout-personnel.ts`, `rapport-temps.ts` et du service `mcp` sous leurs noms nouveaux ; **aucune chaîne ancienne** ne reste dans un jeu de test ; types générés propres.
- **E2E** souris et clavier : les écrans « Temps » (la matrice, le rapport mensuel), « Réglages ▸ Coût du personnel » (une version programmée, le calculateur), la bande « Temps » d'une affaire, la série « Personnel » ; le connecteur (`connecteur-temps`) ; quatre paliers ; captures **observées**, **identiques** (l'apparence ne bouge pas).
- **Rouge avant** : chaque test de nom, de colonne ou de fonction nouveau est écrit **avant** la migration et rouge contre l'ancien état.

### 12.7 Tranches

| Tranche | Contenu |
|---|---|
| **T1** | La migration (§12.3) et son inverse ; pgTAP ; la preuve du renommage sur la copie jetable ; types générés ; `docs/SCHEMA.md` |
| **T2** | La webapp, le service `mcp`, le seed, les E2E et captures, les scripts |
| **T3** | Les documents (§12.4), le contrat `docs/PROD_MIGRATIONS.md` ; l'unité passe `[P]` |

**Une seule poussée** pour T1 à T3 (§12.5) ; le découpage ordonne le travail, pas les commits poussés. **La migration ne part qu'après la `0211`.**

### 12.8 Décisions de cette spécification, à relire

Posées par la session qui l'écrit, dans le périmètre que la décision 1050 lui donne ; chacune est réversible tant que le code n'est pas écrit.

1. **`time_entries` et `staff_costs`** pour les tables (le plan, §12.2) ; **`worked_on`** et **`effective_on`** pour les dates (règle 2 : `*_on`).
2. **`day_quarter_cost`, non `quarter_hour_cost`.** Le plan d'`INC-286` (2026-10-24) écrivait `quarter_hour_cost` ; or le **quart** de `docs/SPEC-temps.md` §2 est **un quart de journée** (105 minutes), non un quart d'heure (15 minutes, la granularité de saisie). Le nom du plan ferait mentir la colonne ; **écart assumé au plan, signalé ici**.
3. **`valued_time`** pour `temps_valorise` (règle 3 : une lecture se nomme par ce qu'elle rend ; « le temps valorisé ») ; **`p_from` / `p_to`** pour `p_debut` / `p_fin` ; **`amount`** pour `montant`.
4. **Les six fonctions d'appui `app` et les sept politiques RLS dans le lot**, non aux lots 8 et 9 (§12.1) : le raisonnement du lot 2 (les fonctions d'appui) étendu aux politiques, dont le nom est celui de la table ; les laisser ferait renommer le domaine deux fois et le laisserait à demi. Le lot 9 compte sept politiques de moins.
5. **`app.saisie_temps_permise` est renommée, non recréée** (`alter function … rename`) : ses paramètres sont déjà anglais ; les deux politiques qui l'appellent (insertion et mise à jour) la suivent sans être supprimées (aucun instant sans règle, §12.3 point 3).
6. **Les clés étrangères nommées par PostgREST** (`…_track_fkey`, `…_channel_fkey`, `…_card_fkey`, `…_profile_id_fkey`) **sont renommées avec leur table** : elles sont un contrat de lecture de la webapp et du connecteur, suivies au §12.4.
7. **`rentabilite_affaires` garde ses colonnes de réponse françaises** (`recettes_prevues`, `couts_reels`, `personnel`…) : lot 6 ; **seul son corps est repris** (§12.3 point 6).
8. **Aucune valeur à convertir** : le domaine ne stocke ni énumération française ni détail JSON ; la migration est un renommage pur, d'où une preuve par **empreinte de lignes** et non par conversion.
