# Manuel utilisateur — P2Enjoy CRM

Ce manuel décrit le CRM tel que vous l'utilisez : chaque écran, chaque geste, et ce que le produit refuse et pourquoi.
Il suit l'ordre dans lequel on découvre le produit — se connecter, se repérer, suivre ses affaires, échanger avec ses
contacts, administrer son espace, piloter son activité. Depuis n'importe quel écran, l'icône « Aide » de l'en-tête
mène à la section qui le décrit.

## 1. Se connecter et se déconnecter

Le CRM n'a **pas de mot de passe à lui** : vous vous connectez avec votre compte LeLabs. L'écran de connexion n'offre
qu'une action, **Se connecter avec LeLabs**. Le produit vous envoie sur la page de connexion de LeLabs ; une fois
connecté là-bas, vous revenez au CRM, à la page d'où vous étiez parti si vous aviez commencé depuis une fiche ou un
board. Pendant l'aller, le bouton affiche « Redirection vers LeLabs… » ; au retour, une carte grisée annonce « Connexion
LeLabs en cours » le temps que le CRM vérifie votre connexion.

![L'écran de connexion du CRM, avec son unique bouton « Se connecter avec LeLabs »](manuel/images/se-connecter-et-se-deconnecter/ecran-de-connexion.jpg)

![Le bouton pendant l'aller vers LeLabs, qui affiche « Redirection vers LeLabs… »](manuel/images/se-connecter-et-se-deconnecter/redirection-vers-lelabs.jpg)

![La carte grisée « Connexion LeLabs en cours », au retour de LeLabs](manuel/images/se-connecter-et-se-deconnecter/connexion-en-cours.jpg)

**Ouvrir une adresse du CRM sans être connecté** — un lien reçu, un favori — affiche l'écran de
connexion, et rien d'autre : ni menu, ni page vide. Une fois connecté avec LeLabs, vous arrivez sur
la page demandée.

### 1.1 Qui peut entrer

Un compte LeLabs n'ouvre le CRM que si **trois** conditions sont réunies :

- votre adresse est **vérifiée** auprès de LeLabs ;
- votre compte LeLabs est **vérifié** par un administrateur de LeLabs — un geste humain, qui peut
  prendre du temps ;
- un administrateur d'un espace du CRM vous a **inscrit à cette adresse**, ou vous en êtes déjà
  membre — **ou vous êtes administrateur de LeLabs**.

À votre première connexion, votre inscription devient votre place dans l'espace, avec le rôle que
l'administrateur a choisi pour vous.

**Les administrateurs de LeLabs administrent le CRM.** C'est une règle commune aux produits LeLabs :
qui porte le rôle d'administration de LeLabs est administrateur de **chaque** espace
du CRM, sans avoir à y être inscrit, et cesse de l'être dans les cinq minutes qui suivent le retrait
de ce rôle chez LeLabs. Tout autre rôle LeLabs ne change rien à vos droits dans le CRM : ils restent
ceux de votre espace.

### 1.2 Les messages de l'écran de connexion

Deux sortes de messages existent, et ils ne se ressemblent pas.

**« Accès en attente »** — sur fond jaune pâle, avec une icône de cercle en pointillés. Vous n'avez
rien fait de faux : un geste manque, qui n'est pas le vôtre ou que vous faites ailleurs. Le message
nomme votre adresse.

![Le message « Accès en attente » sur fond jaune pâle, qui nomme l'adresse, au-dessus du bouton « Se connecter avec LeLabs »](manuel/images/se-connecter-et-se-deconnecter/acces-en-attente.jpg)

| Message | Ce qu'il faut faire |
|---|---|
| Votre adresse … n'est pas encore vérifiée auprès de LeLabs. | Vérifiez votre adresse depuis votre compte LeLabs, puis reconnectez-vous. |
| Votre compte LeLabs … n'est pas encore vérifié. | Un administrateur de LeLabs doit confirmer votre identité. Rien à faire de votre côté, sinon patienter et vous reconnecter plus tard. |
| Aucun espace du CRM ne vous attend à l'adresse … | Demandez à un administrateur de votre espace de vous inscrire **avec cette adresse exacte**, puis reconnectez-vous. |
| Un espace du CRM vous attend à l'adresse …, mais son administrateur ne s'y est pas encore connecté. | L'espace est tout neuf : son administrateur doit s'y connecter une première fois avant que d'autres puissent entrer. Rien à faire de votre côté ; reconnectez-vous une fois qu'il l'aura fait. Si vous êtes aussi attendu dans un autre espace, vous y entrez déjà. |

**Un refus** — sur fond rouge pâle, avec un triangle d'alerte. Une tentative a échoué ; il suffit en
général de recommencer.

| Message | Ce qu'il veut dire |
|---|---|
| La connexion LeLabs a été annulée. | Vous avez refusé ou interrompu la connexion chez LeLabs. Rien n'a changé. |
| La connexion LeLabs n'a pas abouti. Recommencez depuis cet écran. | Le retour de LeLabs n'a pas pu être vérifié — par exemple si vous avez mis plus de dix minutes, ou ouvert le retour dans un autre onglet. |
| Le serveur n'a pas répondu… | LeLabs ou le CRM est momentanément injoignable. Réessayez. |
| Votre session a pris fin. Reconnectez-vous avec LeLabs. | Votre session LeLabs a été fermée, ou un droit vous a été retiré. |
| La connexion n'est pas configurée sur ce déploiement. | Cette installation du CRM ne connaît pas LeLabs : prévenez la personne qui l'a installée. Aucun bouton n'est alors proposé. |

Dans les deux cas, le bouton **Se connecter avec LeLabs** reste disponible.

### 1.3 La session

**Votre session vit dans ce navigateur**, pas seulement dans l'onglet : recharger la page ou ouvrir
un nouvel onglet vous retrouve connecté. Elle se prolonge d'elle-même tant que votre session LeLabs
vit. Elle prend fin quand vous fermez le navigateur, quand vous vous déconnectez, ou quand LeLabs ou
votre espace vous retire l'accès — au plus tard cinq minutes après ce retrait : l'écran de connexion
vous dit alors pourquoi, et vous ramène à l'adresse que vous quittiez une fois reconnecté.

**Rien d'identifiant n'est écrit sur votre appareil.** Aucun jeton LeLabs n'y est jamais conservé ;
le CRM garde votre session de son côté et ne laisse au navigateur qu'un cookie technique, illisible
par les pages, strictement nécessaire à la session et effacé à la fermeture du navigateur.

### 1.4 Se déconnecter

L'en-tête affiche votre nom et votre avatar — votre adresse en infobulle — et l'action **Se
déconnecter**, qui ferme votre session du CRM et revient à l'écran de connexion. Elle **ne ferme
pas votre session LeLabs** : c'est le principe même d'une connexion unique. Tant que celle-ci reste
ouverte dans ce navigateur, **Se connecter avec LeLabs** vous reconnecte sans vous redemander votre
mot de passe. Sur un ordinateur partagé, fermez aussi votre session LeLabs, depuis votre espace de
compte LeLabs.

![L'en-tête : le nom de la personne connectée et l'action « Se déconnecter »](manuel/images/se-connecter-et-se-deconnecter/se-deconnecter.jpg)

## 2. Le guide de démarrage : par où commencer

À la première connexion, l'accueil ne montre aucun board — il n'y en a pas encore. Il montre à la
place le **Guide de démarrage**, une liste de **huit étapes** qui mènent chacune vers l'écran qui
la réalise.

![L'accueil d'un espace neuf : le guide de démarrage et ses huit étapes, une seule accomplie](manuel/images/le-guide-de-demarrage-par-ou-commencer/accueil-espace-neuf.jpg)

Les huit étapes, dans l'ordre :

| Étape | Ce qu'elle établit | Où elle se fait |
|---|---|---|
| Rejoindre un espace de travail | Votre compte appartient à un espace | Aucun écran : elle est accomplie par votre connexion |
| Créer un premier track | Un dossier de premier niveau existe | Réglages ▸ Arborescence |
| Préparer un premier workflow | Les affaires ont des étapes à suivre | Réglages ▸ Workflows — ou, pour un administrateur, le bouton **Créer le workflow de départ** du guide ([§2.4](#le-workflow-de-depart-en-un-geste)) |
| Ouvrir un channel dans ce track | Un onglet de travail existe sous ce track | **Nouveau channel**, dans la barre d'onglets du track ([chapitre 3.4](#les-onglets-d-un-track)), ou Réglages ▸ Arborescence |
| Créer une première affaire | Un board a quelque chose à montrer | Le board du premier channel : dès qu'un channel existe, le lien **Ouvrir le board et créer l'affaire** y mène, et le bouton **Nouvelle affaire** crée l'affaire ([chapitre 9.10](#le-tableau-kanban-d-un-channel)). Sans channel, le lien mène à l'arborescence |
| Raccorder la boîte de réception de l'espace | La boîte système reçoit les réponses à vos affaires, testée avec succès | Réglages ▸ Comptes entrants ([§2.6](#la-messagerie-en-trois-etapes)) |
| Régler le domaine des adresses d'affaire | Les adresses des affaires se forment, les mails peuvent partir | Plateforme ▸ Espaces, par un super-administrateur ([§2.6](#la-messagerie-en-trois-etapes)) |
| Déclarer votre adresse d'expédition | Vos mails partent de votre adresse, testée avec succès | Réglages ▸ Identités d'envoi ([§2.6](#la-messagerie-en-trois-etapes)) |

**Le workflow vient avant le channel, et ce n'est pas un détail d'ordre** : un channel suit
toujours un workflow, et un espace neuf n'en a **aucun**. Tant qu'il n'y en a pas, le formulaire
« Nouveau channel » le dit — « Aucun workflow n'est affectable à ce track » — et propose le lien
**Nouveau workflow**, qui ouvre l'éditeur et vous ramène ensuite au channel en cours ([chapitre 17.2](#un-channel)).

![Le formulaire « Nouveau channel » d'un espace sans workflow : le message « Aucun workflow n'est affectable à ce track » et le lien « Nouveau workflow »](manuel/images/le-guide-de-demarrage-par-ou-commencer/channel-sans-workflow.jpg)

### 2.1 L'état d'une étape est mesuré, jamais mémorisé

Une étape n'est pas « cochée » : à **chaque affichage**, le produit compte ce que votre compte voit
réellement, et en déduit l'état. Trois conséquences directes, et elles sont voulues :

- supprimer votre dernier track **décoche** l'étape correspondante ; rien ne prétend qu'elle est
  faite parce qu'elle l'a été un jour ; un workflow **archivé** ne compte pas non plus ;
- une étape marquée **Fait** garde son lien : accompli ne veut pas dire terminé, et rien n'empêche
  d'ajouter un second track ;
- rien n'est enregistré sur votre appareil, et aucune progression n'est stockée sur le serveur.

Chaque état est écrit **en toutes lettres** — *Fait*, *À faire* — à côté de son icône, et la
progression est une phrase, « 3 étape(s) sur 8 », jamais une barre seule.

![La progression « 3 étape(s) sur 8 » et deux étapes marquées « Fait », chacune avec son lien](manuel/images/le-guide-de-demarrage-par-ou-commencer/progression.jpg)

### 2.2 Ce que le guide dit exactement, et ce qu'il ne dit pas

Une étape non accomplie écrit « **Vous n'en voyez aucun pour le moment** », et le mot est choisi :
le guide rapporte ce que **votre compte** voit, jamais ce qui existe dans l'espace. Deux personnes
n'ont donc pas nécessairement le même guide — un compte en lecture seule ne voit pas la boîte système
de l'espace, et l'étape de la boîte restera « à faire » pour lui. Ce n'est pas
un défaut d'affichage : ce sont ses droits, et le guide ne prétend jamais les contourner.

Si vous n'administrez pas l'espace, les liens du guide vers un geste d'administration deviennent un texte
grisé, et un bandeau en tête de la liste dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Les écrans vers lesquels le guide renvoie
portent eux-mêmes leurs refus, et c'est là que vous les rencontrerez, expliqués.

Lorsqu'une étape **n'a pas pu être mesurée** — une coupure réseau, une session expirée —, sa ligne
le dit (« Cette étape n'a pas pu être vérifiée ») et propose de **réessayer**, ce qui relance
réellement les huit mesures. Les sept autres étapes restent lisibles : une mesure manquante n'en
efface aucune.

![Une étape dont la mesure a échoué : « Cette étape n'a pas pu être vérifiée », avec le bouton « Réessayer »](manuel/images/le-guide-de-demarrage-par-ou-commencer/etape-non-verifiee.jpg)

### 2.3 Le masquer, et le retrouver

Le bouton **Masquer le guide** le retire de l'accueil **pour cette session** et rend la place au
board. Un lien discret, *Rouvrir le guide de démarrage*, reste sur l'accueil. Pour un
administrateur, il masque aussi la pastille du guide flottant ([§2.5](#le-guide-flottant-des-administrateurs)).

![Le bouton « Masquer le guide », en tête du guide](manuel/images/le-guide-de-demarrage-par-ou-commencer/masquer-le-guide.jpg)

Le guide vit aussi dans **Réglages ▸ Guide de démarrage**, en tête de l'index. Là, il est toujours rendu : même
masqué, même intégralement accompli. C'est ce qui le rend relançable.

Le masquage survit au **rechargement** de l'onglet, et disparaît quand l'onglet se ferme. C'est
délibéré : cette préférence d'affichage ne justifie aucun stockage durable sur votre appareil, et
le produit n'en écrit aucun.

### 2.4 Le workflow de départ, en un geste

Dans un espace neuf, l'étape **Préparer un premier workflow** porte, pour un **administrateur** de
l'espace, un bouton **Créer le workflow de départ**. Il pose en une fois le cycle commercial type :

![L'étape « Préparer un premier workflow » avec le bouton « Créer le workflow de départ »](manuel/images/le-guide-de-demarrage-par-ou-commencer/bouton-workflow-de-depart.jpg)

- un workflow **Cycle commercial**, le workflow **par défaut** de l'espace ;
- sept étapes — Prospection (l'étape initiale), Relance, Négociation, Signature, Réalisation,
  Livré, Perdu — et les nœuds correspondants dans le catalogue ;
- onze transitions, dont « Marquer perdu » depuis chaque étape ouverte, qui **exige un motif**.

Tout se modifie ensuite dans **Réglages ▸ Workflows**, comme n'importe quel workflow :
le renommer, retirer ou ajouter des étapes, changer ses transitions.

Ce que l'écran montre pendant et après :

- pendant la création, le bouton est désactivé et dit « Création… » ;
- une fois le workflow posé, l'étape passe à **Fait**, le bouton disparaît, et le curseur du
  clavier se place sur le lien **Ouvrir l'éditeur de workflows** de la même ligne ; un lecteur
  d'écran annonce « Workflow de départ créé » ;
- si un workflow existe déjà — créé entre-temps dans un autre onglet, ou par un collègue —, l'étape
  passe aussi à **Fait**, et l'annonce dit « Cet espace a déjà un workflow : ouvrez l'éditeur pour
  le composer. » Ce n'est pas une erreur ;
- si un nœud du cycle type a été **archivé** dans le catalogue, la création est refusée et le
  message nomme ce nœud : restaurez-le depuis **Réglages ▸ Catalogue de nœuds**, ou composez votre
  workflow à la main ;
- sur une coupure réseau, le message invite à réessayer, et le bouton reste disponible.

![Le même bouton pendant la création, désactivé, qui dit « Création… »](manuel/images/le-guide-de-demarrage-par-ou-commencer/creation-en-cours.jpg)

Le bouton n'est montré qu'aux administrateurs, et le serveur refuse ce geste à tout autre rôle.
Un compte qui n'est pas administrateur voit l'étape et son lien, pas le bouton.

**L'écran ouvert se met à jour.** Si vous créez le workflow depuis le guide flottant alors que
l'éditeur de workflows, le catalogue de nœuds ou un formulaire « Nouveau channel » est ouvert, cet
écran se relit aussitôt : le formulaire de channel propose alors le nouveau workflow, sans perdre
le nom déjà saisi.

![Le formulaire « Nouveau channel » qui propose désormais le workflow posé](manuel/images/le-guide-de-demarrage-par-ou-commencer/channel-avec-workflow.jpg)

### 2.5 Le guide flottant des administrateurs

Pour un **administrateur**, le guide ne reste pas sur l'accueil : il le suit sur toutes les pages,
sous la forme d'une **pastille** en bas à droite de l'écran — « Démarrage · 2 sur 8 », ou « 2/8 »
sur un téléphone. Les autres rôles gardent le guide sur l'accueil et dans les réglages.

![La pastille du guide flottant, en bas à droite : « Démarrage · 2 sur 8 »](manuel/images/le-guide-de-demarrage-par-ou-commencer/pastille.jpg)

- **L'ouvrir** : un clic sur la pastille (ou `Entrée` quand elle a le focus) déploie au-dessus
  d'elle un panneau avec les huit étapes, leurs liens et le bouton du workflow de départ.
- **Suivre un lien ne le referme pas.** Vous pouvez aller créer votre track, revenir, ouvrir
  l'éditeur : le panneau reste ouvert, et la progression est **re-mesurée à chaque changement de
  page**, sans recharger.
- **Le refermer** : le bouton **Réduire**, la touche `Échap`, ou un nouveau clic sur la pastille.
  Le focus revient sur la pastille. **Masquer pour la session** la retire jusqu'à la fermeture de
  l'onglet — c'est la même préférence que *Masquer le guide*.
- **Ce qu'il retient** : ouvert ou réduit, pour la durée de l'onglet seulement ; rien d'autre, et
  rien de durable sur votre appareil.
- **Quand il disparaît** : une fois les huit étapes accomplies. Il n'apparaît pas non plus sur
  l'accueil ni dans **Réglages ▸ Guide de démarrage**, qui montrent déjà le guide dans la page.

![Le panneau du guide flottant ouvert au-dessus de sa pastille, avec les huit étapes et le bouton qui le réduit](manuel/images/le-guide-de-demarrage-par-ou-commencer/panneau-ouvert.jpg)

Le panneau n'est pas une fenêtre modale : le reste de la page reste utilisable, panneau ouvert. Il
couvre en revanche la partie droite de l'écran ; **Réduire** la libère d'un geste.

### 2.6 La messagerie en trois étapes

Pour qu'un mail parte d'une affaire et que la réponse y revienne, trois réglages sont nécessaires. Le guide les mesure
**dans l'espace ouvert** — celui du sélecteur d'espace —, et chacune n'est faite que lorsque le réglage a été **testé
avec succès**.

- **La boîte de réception de l'espace.** La boîte système reçoit les réponses à toutes les affaires. Saisissez-la dans
  Réglages ▸ Comptes entrants, puis testez la connexion ([chapitre 11](#les-boites-de-reception-et-les-adresses-d-expedition)).
  C'est un geste d'administrateur.
- **Le domaine des adresses d'affaire.** Chaque affaire reçoit une adresse faite du préfixe de l'espace, de huit
  caractères et du domaine. Chez l'hébergeur du domaine, il faut créer l'alias qui remet ces adresses à la boîte système ;
  puis un **super-administrateur** règle le domaine et le préfixe dans Plateforme ▸ Espaces
  ([chapitre 32](#la-plateforme-espaces-membres-et-superadministrateurs)). Sans domaine, **aucun mail ne part** : le
  formulaire d'envoi le dit ([chapitre 12.3](#ecrire-et-repondre)). Un super-administrateur trouve dans le guide le lien
  vers la fiche de l'espace ; les autres y lisent qui le règle.
- **Votre adresse d'expédition.** Elle envoie **vos** mails : déclarez son serveur d'envoi dans Réglages ▸ Identités
  d'envoi, puis testez la connexion. Cette étape est **la vôtre** : un collègue qui a la sienne ne la fait pas pour vous.

![Les trois étapes de la messagerie dans un espace neuf : la boîte système, le domaine et l'adresse d'expédition, à faire](manuel/images/le-guide-de-demarrage-par-ou-commencer/etapes-messagerie.jpg)

**Ce qui reste hors du guide.** Il **lit et renvoie**, à une exception près : le workflow de départ, qu'il pose en un
geste. Il ne crée ni track, ni channel, ni affaire : ces écrans existent, et le guide y mène.

## 3. Naviguer : barre latérale, onglets, états

Ce chapitre décrit ce qui entoure chaque page du CRM : la barre latérale à gauche, l'en-tête en haut, la barre
d'onglets d'un track, et la façon dont l'application vous dit qu'elle charge, qu'elle n'a rien à montrer ou qu'elle
n'a pas pu lire.

![Un écran du CRM : la barre latérale à gauche, l'en-tête, la barre d'onglets du track et le tableau d'un channel](manuel/images/naviguer-barre-laterale-onglets-etats/un-board.jpg)

### 3.1 La disposition de l'écran

L'écran se lit en quatre zones :

- à gauche, la **barre latérale** : les entrées de navigation, puis la section **Tracks**
  ([section 3.3](#la-barre-laterale-et-la-section-tracks)) ;
- en haut, l'**en-tête** : le **fil d'Ariane**, qui dit où vous êtes ([section 3.2](#le-fil-d-ariane-savoir-ou-vous-etes)),
  puis la recherche, l'icône **« Aide »**, la cloche des notifications, votre nom et **Se déconnecter** ;
- sous l'en-tête, la **barre d'onglets** : les channels du track ouvert ([section 3.4](#les-onglets-d-un-track)). Hors
  d'un track, elle écrit « Ouvrez un track pour voir ses channels » ; si vous ne voyez encore aucun channel, elle le
  dit ;
- au centre, le **contenu** de la page.

![L'en-tête : la recherche, l'icône « Aide », la cloche des notifications, le nom et « Se déconnecter »](manuel/images/naviguer-barre-laterale-onglets-etats/en-tete.jpg)

![La barre d'onglets hors d'un track, qui écrit « Ouvrez un track pour voir ses channels »](manuel/images/naviguer-barre-laterale-onglets-etats/hors-d-un-track.jpg)

### 3.2 Le fil d'Ariane : savoir où vous êtes

En haut de l'écran, le **fil d'Ariane** nomme le chemin qui mène à la page ouverte, du plus général au plus précis.
Sur une affaire, il se lit par exemple :

> P2Enjoy SAS / Conseil & IA / Grands comptes / **Migration ERP Sogexia**

![Le fil d'Ariane d'une affaire : l'espace, le track, le channel, puis le titre de l'affaire en gras](manuel/images/naviguer-barre-laterale-onglets-etats/fil-d-ariane.jpg)

- Le **premier niveau** est votre **espace de travail**. Si vous n'en avez qu'un, il mène au Board ; si vous en avez
  plusieurs, il ouvre le menu des espaces ([section 3.2 bis](#changer-d-espace)).
- Viennent ensuite le **track**, puis le **channel**. Chacun est un lien : cliquez le channel pour revenir à son
  tableau, ou le track pour revenir à ses onglets.
- Le **dernier niveau**, en gras, est le titre de la page : l'affaire, le channel, ou l'écran ouvert. Ce n'est pas un
  lien, puisque vous y êtes.

Le fil suit la page :

| Page ouverte | Ce que dit le fil |
|---|---|
| une affaire | espace / track / channel / **affaire** |
| le tableau ou la liste d'un channel | espace / track / **channel** |
| un track, sans channel ouvert | espace / **track** |
| les coûts d'un track | espace / track / **Coûts** |
| le détail d'un budget | espace / track / Coûts / **budget** |
| un chapitre du manuel | espace / Aide / **chapitre** |
| toute autre page (Inbox, Contacts, Réglages…) | espace / **nom de la page** |

**Un nom trop long** est raccourci par des points de suspension ; survolez-le pour lire le nom complet.

**Sur un écran plus étroit qu'un ordinateur portable**, le fil passe sur sa propre ligne, sous la recherche, l'aide,
les notifications et votre profil. **Sur un téléphone**, il ne montre que le niveau précédent et le titre : « … /
Grands comptes / **Migration ERP Sogexia** ». Le bouton **…**, « Afficher le chemin complet », ouvre la liste des niveaux masqués — votre espace et
le track —, chacun cliquable. Au clavier, atteignez-le avec `Tab`, ouvrez-le avec `Entrée`, refermez-le avec `Échap`.

![Le fil d'Ariane sur un téléphone : le bouton aux points de suspension, le channel, puis le titre de l'affaire](manuel/images/naviguer-barre-laterale-onglets-etats/fil-d-ariane-telephone.jpg)

**Le fil ne nomme que ce que vous pouvez lire.** Un channel auquel vous n'avez pas accès n'y apparaît jamais, pas plus
qu'un nom tapé dans l'adresse qui ne correspond à rien.

### 3.2 bis Changer d'espace

Si vous êtes membre de **plusieurs espaces de travail**, le premier niveau du fil d'Ariane devient un **menu** : le nom
de l'espace ouvert, suivi d'une petite double flèche. Cliquez-le pour voir vos espaces.

![Le menu des espaces ouvert : l'espace courant coché, et le nombre de messages non lus de chaque espace](manuel/images/naviguer-barre-laterale-onglets-etats/menu-des-espaces.jpg)

- L'espace ouvert est **coché**.
- À droite de chaque espace, un nombre dit combien de messages **non lus** attendent dans son inbox. Un espace sans
  message non lu n'a pas de nombre.
- Quand un **autre** espace que le vôtre a des messages non lus, un **point bleu** s'allume sur le bouton du menu, pour
  que rien ne vous échappe ailleurs. Les non-lus de l'espace ouvert ne l'allument pas : l'inbox les montre déjà.

**Choisir un espace** vous y emmène :

- depuis l'**inbox** ou une page de **réglages**, vous arrivez sur la même page dans l'autre espace ;
- depuis un **track**, un **channel** ou une **affaire**, qui n'existent que dans leur espace, vous arrivez sur l'inbox de
  l'autre espace ;
- depuis une page commune à vos espaces (Contacts, Objectifs, Ma journée…), la page reste ouverte, et c'est l'espace de
  l'onglet qui change : la barre latérale montre alors les tracks de l'espace choisi.

**Ce qui appartient à un espace**, et ne se voit que dans lui : ses tracks et ses channels, son inbox (ses mails, ses
dossiers, ses non-lus, sa corbeille) et ses réglages. Les autres pages rassemblent vos espaces.

**Sur une page qui rassemble vos espaces**, chaque élément dit de quel espace il vient, et un bouton **Espace**, au-dessus
de la liste, permet de n'en garder que certains : cliquez-le, cochez les espaces à afficher ; la liste suit aussitôt, et le
bouton dit combien d'espaces sont cochés, par exemple **Espace (1)**. Rien de coché : tous vos espaces. Le choix reste dans
l'adresse de la page, et survit donc à un rechargement ou à un lien copié. Si les espaces cochés n'ont rien à montrer, la
page le dit et propose **Afficher tous les espaces**. Au clavier, ouvrez le bouton avec `Entrée`, passez d'une case à
l'autre avec `Tab`, cochez avec `Espace`, refermez avec `Échap`. Si vous n'êtes membre que d'un espace, ni le bouton ni la
mention de l'espace n'apparaissent. La recherche ([§4.6](#ce-que-la-recherche-affiche-et-ce-qu-elle-ne-fait-pas)) et la cloche
([§5.2](#ce-que-le-panneau-montre)) nomment aussi l'espace de chaque élément, sans bouton **Espace**. Les pages qui ont ce
bouton : **Ma journée** ([§6.2](#ce-qu-une-ligne-montre)), les **Objectifs** ([§8.1](#la-liste-des-tableaux)), le **carnet de contacts** et ses **organisations** ([chapitre 10](#le-carnet-de-contacts), [§10.9](#l-onglet-organisations)), **Affaires figées** ([chapitre 7](#les-affaires-figees-ce-qui-dort-depuis-trop-longtemps)), **Coûts**
([chapitre 26](#les-couts-de-tout-l-espace-de-travail-un-cumul-par-track)), **Rentabilité** ([§29.3](#l-ecran-rentabilite)), le **Pilotage** ([chapitre 30](#l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires)) et le **rapport mensuel** de **Temps** ([§28.4](#le-rapport-mensuel)).

![Le bouton Espace ouvert sur le carnet d'organisations : une case par espace, l'un des deux coché](manuel/images/naviguer-barre-laterale-onglets-etats/filtre-des-espaces.jpg)

**Créer depuis une de ces pages.** Quand vous êtes membre de plusieurs espaces et que vous créez un élément — une organisation, par
exemple —, le formulaire dit **dans quel espace** il sera créé, sous la forme **Dans l'espace** suivi du nom. Si le bouton **Espace**
n'en garde qu'un, c'est celui-là ; sinon, c'est l'espace de l'onglet, celui que le fil d'Ariane nomme.

**La journée de travail compte tous vos espaces.** Dans **Temps**, la grille de saisie réunit les lignes de tous vos espaces,
groupées par espace, et le total de chaque jour les additionne : une journée ne dépasse pas **7 heures**, tous espaces confondus.
Cet écran de saisie n'a pas de bouton **Espace**, pour que le total du jour ne cache aucune heure ([§28.1](#saisir-sa-semaine)).

**L'espace est dans l'adresse.** L'adresse de l'inbox, d'un track ou d'une page de réglages commence par le nom court de
l'espace : vous pouvez donc garder **deux onglets ouverts sur deux espaces**, chacun le sien, et un lien copié emmène
toujours dans le bon espace. Un ancien lien, sans le nom de l'espace, mène encore à la bonne page : l'application retrouve
l'espace de l'affaire ou du message qu'il désigne. Une adresse qui nomme un espace que vous ne pouvez pas ouvrir le dit,
et propose d'ouvrir votre premier espace.

**Au clavier**, atteignez le menu avec `Tab`, ouvrez-le avec `Entrée` ou `↓`, parcourez les espaces avec `↑` et `↓`,
choisissez avec `Entrée`, refermez avec `Échap`. **Sur un téléphone**, vos espaces sont dans le bouton **…** du fil
d'Ariane, sous l'intitulé Espaces.

### 3.3 La barre latérale et la section Tracks

La barre latérale porte, dans cet ordre : **Board**, **Inbox**, **Contacts**, **Objectifs**, **Coûts**, **Pilotage**,
**Rentabilité**, **Temps**, **Ma journée**, **Affaires figées** et **Réglages**. Une personne superadministratrice y
trouve en plus, en dernier, l'entrée **Plateforme** ([chapitre 32](#la-plateforme-espaces-membres-et-superadministrateurs)).

![La barre latérale : les entrées de navigation, puis la section Tracks et ses pilules colorées](manuel/images/naviguer-barre-laterale-onglets-etats/barre-laterale.jpg)

Dessous, la section **Tracks** liste les activités de votre espace de travail — par exemple « Conseil & IA », « Studio
web », « Formation ». Chaque track s'affiche en pilule colorée, précédée de son icône.

- L'**ordre** est celui que l'administration de l'espace a choisi, pas l'ordre de création.
- Un track **archivé** n'apparaît pas. L'archivage masque sans détruire : une personne administratrice peut le rendre
  à tout moment.
- La **couleur** et l'**icône** aident à repérer un track d'un coup d'œil ; elles ne portent jamais seules une
  information, le nom les accompagne toujours.
- Un clic sur la pilule ouvre le track sur ses channels. Le track ouvert se signale par un anneau bleu, qui s'ajoute à
  sa couleur sans la remplacer.

Créer, renommer, réordonner ou archiver un track est réservé aux administrateurs de l'espace, depuis **Réglages ▸
Arborescence** ([chapitre 17](#administrer-l-arborescence-tracks-et-channels)). Le serveur applique cette règle, quel que
soit le chemin emprunté pour la contourner.

### 3.4 Les onglets d'un track

Ouvrir un track affiche ses **channels** en onglets, juste sous l'en-tête. Le nom du track devient le titre de la page
; ouvrir un channel en fait le titre à son tour, et le fil d'Ariane nomme alors le track avant lui.

- L'**ordre** des onglets est celui que l'administration a choisi. Un channel **archivé** n'apparaît pas.
- L'onglet **ouvert** se signale par un libellé bleu et un soulignement, jamais par la couleur seule.
- Chaque onglet porte, devant son nom, une **pastille de la couleur de son channel**. Elle se choisit dans le
  formulaire du channel ([section 17.2](#un-channel)) et ne change pas quand l'onglet est ouvert.
- Sur un écran étroit, la barre **défile horizontalement** plutôt que de tronquer les noms. Une ombre au bord indique
  qu'il reste des onglets à voir de ce côté.
- **« Nouveau channel »**, après les onglets, crée un channel **sans quitter le track**. Le formulaire s'ouvre en haut de
  la page — nom, identifiant d'adresse proposé depuis le nom, workflow, description —, le tableau restant visible
  dessous. **Créer** ouvre aussitôt le tableau du nouveau channel ; **Annuler** ou la touche `Échap` referment le
  formulaire sans rien créer. Un rechargement de la page garde le formulaire ouvert. Seul un administrateur de l'espace
  peut créer un channel : pour un autre compte, le refus s'écrit dans le formulaire, sa saisie conservée.
- **Changer l'ordre des onglets** est réservé aux **administrateurs** de l'espace. Pour eux, chaque onglet porte à sa
  gauche une **poignée** (six points). Tirez-la à la souris et posez l'onglet ailleurs : le nouvel ordre est enregistré
  aussitôt, pour tout l'espace de travail. Au clavier, atteignez la poignée avec `Tab`, appuyez sur `Espace` ou `Entrée`
  pour **saisir** l'onglet, déplacez-le avec les flèches gauche et droite (`Début` et `Fin` pour les extrémités), puis
  `Entrée` pour le **poser** ou `Échap` pour **annuler** ; chaque étape est annoncée. Si l'enregistrement est refusé,
  l'ordre d'avant revient et la raison s'écrit sous la barre. Sur un écran tactile, la poignée n'est pas proposée.
- **« Réorganiser »**, après « Nouveau channel », ouvre l'administration de l'arborescence **sur ce track**, déplié
  ([section 17.2](#un-channel)), dont les flèches changent aussi l'ordre. Il est proposé à **tous** : un membre qui
  n'administre pas l'espace y lit l'ordre sans pouvoir le changer, et n'a pas de poignée dans la barre.
- **« Coûts »**, en dernier, ouvre les coûts du track
  ([chapitre 24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)).

![La barre d'onglets d'un track : les channels et leurs poignées, puis « Nouveau channel », « Réorganiser » et « Coûts »](manuel/images/naviguer-barre-laterale-onglets-etats/barre-d-onglets.jpg)

![Un onglet saisi au clavier : sa poignée surlignée, l'onglet déplacé d'un rang avant d'être posé](manuel/images/naviguer-barre-laterale-onglets-etats/deplacer-un-onglet.jpg)

Le contenu d'un channel se lit de **deux façons**, et une bascule en haut de la page passe de l'une à l'autre : le
**tableau kanban** ([section 9.10](#le-tableau-kanban-d-un-channel)), vue par défaut, et la **vue liste**
([section 9.11](#la-vue-liste-d-un-channel)). Chacune a sa propre adresse, qui se partage et se met en favori.

Trois écrans particuliers :

- un track **sans channel** affiche « Aucun channel dans ce track » : « Un channel se crée avec « Nouveau channel »,
  dans la barre d'onglets ci-dessus. » ;
- un channel dont le workflow **n'a aucune étape** n'a pas de tableau : « Ce workflow ne déclare aucune étape », avec le
  lien **« Ouvrir l'éditeur de workflows »** ([chapitre 18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire)) ;
- une adresse qui ne correspond à **aucun track**, ou à un track auquel vous n'avez pas accès, affiche « Track
  introuvable ». Les deux cas produisent le **même** message : il ne renseigne personne sur l'existence d'un track
  qu'il n'a pas le droit de voir.

![Un track sans channel : « Aucun channel dans ce track »](manuel/images/naviguer-barre-laterale-onglets-etats/track-sans-channel.jpg)

![Un channel dont le workflow n'a aucune étape : « Ce workflow ne déclare aucune étape » et le lien « Ouvrir l'éditeur de workflows »](manuel/images/naviguer-barre-laterale-onglets-etats/workflow-sans-etape.jpg)

![Une adresse qui ne mène à aucun track : « Track introuvable »](manuel/images/naviguer-barre-laterale-onglets-etats/track-introuvable.jpg)

### 3.5 Les accès par track et par channel

Votre accès à un track ou à un channel découle d'abord de votre **rôle dans l'espace** : une administratrice
administre, un business developer travaille, une lectrice consulte. Un administrateur peut ensuite poser, pour une
personne et sur un track ou un channel précis, un **droit fin** qui le restreint ou le rouvre — **Membre** (lecture et
écriture), **Lecture**, ou **Aucun accès** ([section 21.6](#les-droits-fins-restreindre-ou-rouvrir-un-track-ou-un-channel)).

Ce que vous en voyez :

- **Le droit le plus précis l'emporte** : celui d'un channel sur celui de son track, celui d'un track sur votre rôle.
  On peut vous fermer un track et vous en rouvrir un seul channel : vous voyez alors le nom du track, pour atteindre ce
  channel, et rien d'autre de ce track.
- **Ce qui vous est fermé n'apparaît pas comme « interdit » : il n'apparaît pas.** Un libellé « accès refusé »
  révélerait l'existence d'une activité que vous n'avez pas à connaître.
- **Sur un onglet en lecture**, les commandes qui modifieraient les affaires restent visibles, grisées, et un bandeau
  dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).
- **Un administrateur n'est jamais restreint**, même si un droit fin a été posé sur son compte.

### 3.6 La description d'un track, d'un channel ou d'une affaire, au survol

Un track, un channel et une affaire peuvent porter une **description** : un texte libre qui dit à quoi sert l'activité,
ce que regroupe le channel, ou ce que recouvre l'affaire. Celle d'un track et d'un channel se saisit dans **Réglages ▸
Arborescence**, champ « Description » du formulaire.

![Le champ « Description » du formulaire d'un track, dans Réglages ▸ Arborescence](manuel/images/naviguer-barre-laterale-onglets-etats/champ-description.jpg)

Quand une description existe, elle paraît dans une **infobulle** :

- **au survol de la souris**, après un court instant, sur la pilule du track dans la barre latérale, sur l'onglet du
  channel, et sur le titre de l'affaire — dans sa carte du tableau comme dans sa ligne de la vue liste ;
- **au clavier**, dès que l'élément reçoit le focus par la touche `Tab`.

![L'infobulle d'un track survolé : son nom, puis sa description](manuel/images/naviguer-barre-laterale-onglets-etats/infobulle.jpg)

La bulle écrit d'abord le **nom**, puis la description, avec ses retours à la ligne ; une description très longue
défile à l'intérieur, sous le nom. Vous pouvez y amener la souris pour la lire : elle reste ouverte tant que le pointeur
est sur l'élément ou sur elle. `Échap` la ferme ; un clic sur l'élément l'ouvre, sans laisser de bulle.

**Épingler la bulle pour lire une longue description.** Un **clic dans la bulle** l'épingle : une **croix** paraît en haut
à droite, et la bulle reste ouverte même quand la souris s'en va, que vous cliquez ailleurs ou que la page défile — elle
suit alors son élément. Faites défiler son texte à la molette, puis fermez-la par la **croix** ou par `Échap`. Au
clavier, quand la bulle est ouverte sur l'élément atteint par `Tab`, la touche **`Flèche bas`** l'épingle et y place le
curseur : les flèches font défiler le texte, `Tab` passe à la croix puis revient au texte, et `Échap` ferme la bulle en
vous rendant à l'élément. Une seule bulle reste épinglée à la fois. Cela vaut pour toutes ces bulles : track, channel,
affaire et étape.

![Une infobulle épinglée : le nom, la croix en haut à droite, et une description longue qui défile](manuel/images/naviguer-barre-laterale-onglets-etats/infobulle-epinglee.jpg)

**Sans description, rien ne change** : aucune bulle, et le nom complet reste lisible au survol. Un lecteur d'écran
annonce la description avec le nom de l'élément.

**Ce qui n'est pas proposé** : sur un écran tactile, il n'y a pas de survol, et toucher l'élément l'ouvre ; la
description n'y paraît pas en bulle. La description d'une affaire ne se saisit pas encore depuis l'écran.

**La description d'une étape.** Une étape peut aussi porter une description : celle de son nœud, saisie dans le
[catalogue de nœuds](#modifier-un-noeud), ou la sienne propre, qui la remplace pour ce workflow
([§18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire), « Surcharger »). Quand elle existe, un
petit bouton **ⓘ** suit le nom de l'étape — dans l'en-tête de sa colonne du tableau, et sur la fiche d'une affaire, à
côté de l'étape de chacun de ses **autres** rattachements. Survolez-le, ou atteignez-le par `Tab` : la bulle écrit le
nom de l'étape, puis sa description. `Entrée` la rouvre après `Échap`. Sans description, il n'y a pas de bouton.

![Le bouton d'information de l'étape « Négociation » survolé, et sa description](manuel/images/naviguer-barre-laterale-onglets-etats/description-etape.jpg)

### 3.7 Replier la barre latérale

Le bouton en haut de la barre latérale la replie en colonne d'icônes, et la déplie à nouveau. Ce choix vaut **pour la
session en cours** : il est oublié à la fermeture de l'onglet, et rien n'est conservé sur votre appareil.

Sur un écran étroit, la barre latérale devient un **tiroir** : le bouton en haut à gauche de l'en-tête l'ouvre, la
croix ou la touche `Échap` la referme.

### 3.8 Naviguer au clavier

L'application s'utilise entièrement au clavier :

- la première tabulation fait apparaître le lien **« Aller au contenu »**, qui saute la navigation ;
- les tabulations suivantes parcourent le bouton de repli, puis les entrées de la barre latérale ;
- `Entrée` active l'élément qui a le focus ;
- l'élément qui a le focus est toujours entouré d'un liseré bleu visible.

![Le lien « Aller au contenu », apparu à la première tabulation](manuel/images/naviguer-barre-laterale-onglets-etats/aller-au-contenu.jpg)

### 3.9 L'aide : le manuel, depuis n'importe quel écran

L'icône **« Aide »** de l'en-tête — un livre ouvert, à gauche de la cloche — ouvre un petit panneau :

- **« Aide sur cet écran »** mène à la section du manuel qui décrit la page où vous êtes ; le lien porte le titre de
  cette section ;
- **« Sommaire du manuel »** mène à la liste de tous les chapitres.

![Le panneau de l'aide ouvert sous son icône : « Aide sur cet écran », le titre de la section, et « Sommaire du manuel »](manuel/images/naviguer-barre-laterale-onglets-etats/panneau-aide.jpg)

Un écran que le manuel ne décrit pas en propre — l'index des réglages, par exemple — n'offre que le sommaire.

Le panneau se referme par **« Fermer l’aide »**, par la touche `Échap` — le focus revient alors sur l'icône —, par un
clic ailleurs, ou en suivant l'un de ses liens. Au clavier, ouvrir le panneau place le focus sur son premier lien.
Ouvrir l'aide referme les notifications, et inversement : un seul panneau de l'en-tête est ouvert à la fois.

**Le sommaire** liste chaque chapitre et ses sections, chacun cliquable. **Un chapitre** s'ouvre sur « Dans ce
chapitre », la liste de ses sections, et se termine par deux liens, **« Chapitre précédent »** et **« Chapitre
suivant »**. Les renvois d'un chapitre à l'autre sont des liens. Une illustration large propose **« Voir en taille
réelle »**, qui l'ouvre dans un nouvel onglet.

![Un chapitre du manuel : son titre, puis « Dans ce chapitre » et la liste de ses sections](manuel/images/naviguer-barre-laterale-onglets-etats/un-chapitre.jpg)

![Sous une illustration large du manuel, le lien qui l'ouvre en taille réelle dans un nouvel onglet](manuel/images/naviguer-barre-laterale-onglets-etats/voir-en-taille-reelle.jpg)

Le manuel n'est lisible qu'avec une session : sans session, ses adresses mènent à l'écran de connexion. Si le manuel ne
peut pas être lu, la page le dit — « Le manuel n’a pas pu être chargé » — et propose **« Réessayer »** ; un chapitre qui
n'existe pas affiche « Chapitre introuvable » et un lien vers le sommaire.

![L'adresse d'un chapitre qui n'existe pas : « Chapitre introuvable »](manuel/images/naviguer-barre-laterale-onglets-etats/chapitre-introuvable.jpg)

![Le manuel qui n'a pas pu être lu : « Le manuel n'a pas pu être chargé » et le bouton « Réessayer »](manuel/images/naviguer-barre-laterale-onglets-etats/manuel-indisponible.jpg)

### 3.10 Quand quelque chose ne va pas

| Ce qui s'affiche | Ce que cela signifie | Ce que vous pouvez faire |
|---|---|---|
| Barres grises animées | Les données sont en cours de chargement | Patienter |
| « Aucun … » | Il n'y a rien à afficher pour vous | Rien : ce n'est pas une erreur |
| « Chargement impossible » | Le serveur n'a pas répondu | **Réessayer** : le bouton relance la lecture sans recharger la page |
| « Accès refusé » | Votre compte n'a pas les droits nécessaires | Demander l'accès à un administrateur de l'espace |
| « Configuration incomplète » | L'application a été installée sans l'adresse de son serveur | Prévenir la personne qui l'a installée |

En cas de panne du serveur, l'application **réessaie trois fois** avant d'afficher l'erreur : le message peut donc
mettre quelques secondes à apparaître.

![L'état « Chargement impossible », avec le bouton « Réessayer »](manuel/images/naviguer-barre-laterale-onglets-etats/chargement-impossible.jpg)

### 3.11 Les commandes grisées : ce que votre rôle vous laisse faire

Le produit ne vous propose pas un geste que le serveur vous refuserait. Une commande que vous ne pouvez pas utiliser
**reste à sa place, grisée**, et un **bandeau** — une icône en forme d'œil sur fond gris clair — dit en tête du bloc
pourquoi : « Vous consultez … : les commandes restent visibles mais sont inactives. » Un seul bandeau par bloc ;
chaque commande grisée y renvoie, et un lecteur d'écran le lit quand elle a le focus.

![Le bandeau d'une lectrice, une icône en forme d'œil sur fond gris, et le bouton « Nouvelle affaire » grisé](manuel/images/naviguer-barre-laterale-onglets-etats/bandeau-lecture.jpg)

Trois choses décident de ce que vous pouvez faire :

| Ce que vous voulez faire | Il faut | Exemples |
|---|---|---|
| Administrer l'espace | être **administrateur** de l'espace | l'arborescence, les workflows, le catalogue, les budgets, le coût du personnel, la boîte système |
| Éditer le carnet et les modèles | être administrateur ou **business developer** | créer ou modifier un contact, un modèle d'email, une séquence de relance |
| Travailler une affaire | pouvoir **écrire sur son onglet** | créer, modifier, déplacer, endormir une affaire ; ses contacts, ses coûts, ses commentaires, ses envois |

Le troisième suit les **accès par track et par channel** ([section 3.5](#les-acces-par-track-et-par-channel)) : un
business developer peut être limité à la lecture sur un onglet, et une lectrice rouverte en écriture sur un autre.

**Ce qui n'est jamais grisé** : ce qui ne regarde que vous — vos préférences de notifications, votre propre boîte de
réception et vos propres identités d'expédition, la saisie de votre temps.

**Juste après l'ouverture d'un écran**, le temps que vos droits soient lus, les commandes peuvent être grisées un
instant **sans bandeau** : rien n'est encore refusé. Si vos droits ne peuvent pas être lus — une coupure réseau —, les
commandes restent offertes, et c'est la réponse du serveur qui s'affiche si vous tentez un geste.

**Le serveur reste la seule règle.** Griser une commande vous évite un geste voué au refus ; cela ne protège rien à soi
seul. Si vos droits changent pendant que vous travaillez, le serveur refuse, et l'écran affiche son refus.

Dans **Réglages**, l'entrée « Coût du personnel » devient un texte grisé si vous n'administrez pas l'espace : son écran
vous serait refusé. Les autres écrans d'administration restent ouverts **en lecture** : vous y voyez la configuration,
commandes grisées.

![L'index des réglages vu par une lectrice : l'entrée « Coût du personnel » en texte grisé](manuel/images/naviguer-barre-laterale-onglets-etats/reglages-lectrice.jpg)

## 4. Retrouver n'importe quoi : la recherche

**La recherche cherche partout à la fois**, depuis n'importe quel écran, sans le quitter : une affaire, un contact,
une organisation, un commentaire ou un message dont vous ne savez plus où il se trouve.

### 4.1 L'ouvrir

![Le champ « Rechercher… » de l'en-tête](manuel/images/retrouver-n-importe-quoi-la-recherche/champ.jpg)

Trois chemins, et ils mènent au même endroit :

- le raccourci **`Cmd + K`** sur Mac, **`Ctrl + K`** ailleurs. Il fonctionne **partout**, y compris
  pendant que vous écrivez un commentaire ;
- un clic dans le champ **« Rechercher… »**, en haut de l'écran ;
- sur un écran étroit, le bouton en forme de loupe, à la même place.

Le raccourci est rappelé **dans le champ lui-même** : il n'y a rien à apprendre par cœur.

**Appuyer une seconde fois ne referme pas la recherche** : le texte déjà tapé est simplement
sélectionné, prêt à être remplacé. Pour refermer, appuyez sur **`Échap`**, ou cliquez ailleurs.

### 4.2 Ce qu'elle cherche

![La palette de recherche ouverte sur « sogexia » : un message, une organisation et trois affaires, chacun avec sa famille écrite](manuel/images/retrouver-n-importe-quoi-la-recherche/resultats.jpg)

Cinq familles d'objets, dans la même frappe :

| Famille | Ce qui est cherché |
|---|---|
| **Affaire** | son titre, sa description, ses prochaines actions, et ses **champs de l'affaire** : un texte, une adresse email, un téléphone, une adresse web, ou le libellé d'un choix |
| **Contact** | son nom, sa fonction, son adresse email |
| **Organisation** | son nom, son domaine |
| **Commentaire** | le texte du propos |
| **Message** | l'objet, le corps, l'expéditeur |

Chaque résultat porte **le nom de sa famille en toutes lettres**, puis ce qui l'identifie et le
contexte où il vit — le channel d'une affaire, l'organisation d'un contact, l'auteur d'un
commentaire. Pour un commentaire et un message, un **extrait du passage trouvé** est affiché.
Une affaire trouvée par l'un de ses champs de l'affaire dit lequel : « SIRET : 552 100 554 ». Les nombres, montants,
dates et cases à cocher ne se cherchent pas, ni les champs archivés ; et vous ne trouvez une affaire que si vous pouvez
la lire.

### 4.3 Ce qu'elle comprend, et ce qu'elle ne comprend pas

- **Il suffit de commencer un mot** : « audi » trouve déjà « Audit sécurité applicative ».
- **Les accents ne comptent pas, dans les deux sens** : « creance » trouve « créance », et
  « créance » trouve « creance ».
- **Deux mots saisis doivent être présents tous les deux.** « audit sécurité » ne rend pas tout ce
  qui contient « audit ».
- **Aucune tolérance à la faute de frappe.** « audti » ne trouve rien. La recherche cherche des
  mots, elle ne les devine pas.
- **Ce qui est à la corbeille ne se cherche pas**, y compris les commentaires d'une affaire mise à
  la corbeille.

### 4.4 La parcourir au clavier, et y aller

La main ne quitte pas le clavier :

| Touche | Effet |
|---|---|
| **`↓`** | descend d'un résultat ; du dernier, revient au premier |
| **`↑`** | monte d'un résultat ; du premier, va au dernier |
| **`Entrée`** | ouvre le résultat en surbrillance |
| **`Échap`** | referme la recherche |
| **`Tab`**, **`Maj+Tab`** | quittent la recherche, qui se referme ; le curseur va où la touche l'envoie |

Un clic sur une ligne fait la même chose que `Entrée`.

**Où chaque famille vous mène** :

| Famille | Destination |
|---|---|
| Affaire | sa fiche |
| Commentaire | **la fiche de l'affaire commentée**, où le propos se lit dans le fil |
| Contact | sa fiche |
| Organisation | sa fiche |
| Message | **votre boîte, le message ouvert**, dans le dossier où il est classé |

**Un message vous mène au message, pas seulement à votre boîte.** Le dossier est celui de son
affaire quand il est classé, et **« Non classés »** quand il ne l'est pas — vous arrivez donc là où
le message se trouve réellement, sans avoir à le retrouver dans la liste.

![L'inbox ouverte sur le dossier « Non classés », où mène un message trouvé par la recherche](manuel/images/retrouver-n-importe-quoi-la-recherche/message-non-classe.jpg)

L'adresse qui vous y a mené **ne reste pas dans la barre du navigateur** : recharger la page vous
laisse dans votre boîte, sans rouvrir un message que vous aviez peut-être quitté depuis longtemps.
Et si le message n'existe plus, ou s'il ne vous est pas lisible, **votre boîte s'ouvre simplement
sans sélection** — aucune erreur ne s'affiche.

### 4.5 Vous ne trouvez que ce que vous avez le droit de lire

**La recherche n'ouvre rien.** Une affaire d'un track qui ne vous est pas ouvert, son commentaire,
un message que vous ne pouvez pas lire : rien de tout cela n'apparaît, et **rien ne signale que
quelque chose vous est caché**. Deux personnes cherchant le même mot ne voient donc pas
nécessairement la même liste, et c'est voulu.

### 4.6 Ce que la recherche affiche, et ce qu'elle ne fait pas

- **Au plus vingt résultats**, et quand la liste est pleine elle l'écrit : « 20 résultats
  affichés ». Précisez votre terme pour en voir d'autres.
- **L'ordre est celui de la pertinence**, familles mêlées : un message peut passer devant une
  affaire s'il correspond mieux.
- **Rien n'est enregistré** : ni ce que vous cherchez, ni quand, ni combien de résultats. Il n'y a
  pas d'historique de recherche.
- **Aucun filtre par famille**, aucune suggestion, aucune correction de frappe.
- **Si vous êtes membre de plusieurs espaces**, la recherche les parcourt tous, et chaque résultat nomme son espace sous
  son titre : deux homonymes de deux espaces s'y distinguent. Elle n'a pas de bouton **Espace**.
- **Aucune action sur un résultat** : la recherche mène, elle n'agit pas.
- **Les mails d'une pastille cachée** — « Spam » par défaut ([section 12.6](#definir-les-pastilles-des-mails)) — ne
  sortent pas parmi les résultats. Une ligne sous la liste les compte, par exemple « 1 mail masqué (Spam) », et mène
  à l'inbox, la pastille activée. Pour une pastille d'un autre espace de travail, la ligne nomme l'espace et ne mène
  nulle part : changez d'espace pour la retrouver.

![La palette : « séjour rêve » ne trouve aucun résultat visible, et la ligne « 1 mail masqué (Spam) » le dit](manuel/images/retrouver-n-importe-quoi-la-recherche/mails-masques.jpg)
- **Les tracks et les channels ne sont pas cherchés.** On les trouve par la navigation, qui les
  liste tous à l'écran.
- **Un résultat dont l'écran n'est pas atteignable reste affiché**, marqué « Objet non
  atteignable » et non cliquable — plutôt que de disparaître ou de mener à un écran cassé.
- **Sans être connecté, la recherche n'existe pas** : aucune page ne s'affiche sans session
  ([chapitre 1](#se-connecter-et-se-deconnecter)).

## 5. Vos notifications : savoir qu'on vous a nommé

**Où.** En haut à droite de chaque écran, la **cloche**, entre l'icône « Aide » et votre nom. Elle est visible partout,
parce qu'une notification n'est pas une destination : on y jette un œil et l'on retourne à ce qu'on faisait.

![L'en-tête : l'icône « Aide », la cloche des notifications avec son compteur, puis le nom](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/cloche.jpg)

**Qui.** Chacun voit **ses** notifications, et elles seules. Personne d'autre — ni un collègue, ni
un administrateur de l'espace de travail. La boîte de quelqu'un n'est pas une donnée
d'exploitation. Sans session ouverte, aucune page ne s'affiche, cloche comprise.

### 5.1 Ce que la cloche annonce

Le chiffre posé sur la cloche compte vos notifications **non lues**, jamais le total : une cloche
qui afficherait « 12 » sur douze messages tous lus ne dirait rien d'utile.

- **Aucun chiffre** signifie l'une de deux choses, et jamais « zéro par défaut » : soit vous n'avez
  rien de non lu, soit le compte n'a pas encore été mesuré. Dans le second cas, la cloche
  s'annonce simplement « Notifications », sans prétendre que tout est lu.
- **Au-delà de quatre-vingt-dix-neuf**, la cloche écrit « 99+ » — un badge à quatre chiffres la
  déformerait. Le compte **exact** reste annoncé aux lecteurs d'écran.

![La cloche sans chiffre, quand le compte n'a pas pu être lu](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/cloche-sans-compte.jpg)

### 5.2 Ce que le panneau montre

![Le panneau des notifications : un transfert de mail en tête, puis « Camille Aubert vous a mentionné », l'extrait, l'affaire et sa pastille de dossier](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/panneau.jpg)

Un clic — ou `Entrée` au clavier — ouvre le panneau **sous la cloche**, sans quitter l'écran où
vous êtes. `Échap`, un clic à l'extérieur, ou « Fermer les notifications » le referment ; le focus
revient alors à la cloche. Ouvrir les notifications referme le panneau d'aide, et inversement.

Chaque ligne porte :

- **qui vous a nommé**, avec son avatar — « Camille Aubert vous a mentionné » ;
- **ce qui a été écrit**, en extrait ;
- **l'affaire concernée**, dont le titre est un lien vers sa fiche ;
- **le dossier**, en pastille « Track › Channel », qui mène au channel ;
- **la date et l'heure**, absolues ;
- **l'espace** dont elle vient, sous l'objet, si vous êtes membre de plusieurs espaces. La cloche rassemble les
  notifications de tous vos espaces, et n'a pas de bouton **Espace**.

**Une mention sur une organisation** se lit autrement : « Driss Lemoine vous a mentionné à propos de Vertigo Conseil ».
La ligne porte le nom de l'organisation, en lien vers sa fiche, qui s'ouvre **sur le commentaire** ; elle n'a pas de
pastille de dossier.

![Une mention dans le fil d'une organisation : la ligne nomme l'organisation, dont le nom mène à sa fiche](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/mention-organisation.jpg)

Une **ligne non lue** porte un liseré bleu à gauche et son libellé en gras. L'ordre est celui de
l'arrivée : **le plus récent en haut**. C'est l'inverse du fil de discussion d'une affaire, où la
conversation se lit dans le sens où elle s'est tenue ; une boîte de réception, elle, se lit en
commençant par ce qui vient d'arriver. **Les non-lues ne remontent pas en tête** : une ligne qui
sauterait au moment où vous la marquez vous la ferait perdre de vue.

**Une ligne dont le propos n'est plus lisible garde sa place**, avec son affaire, sa date et son
lien, mais sans auteur ni extrait. Le produit ne dit alors ni que le message a été supprimé, ni que
vous n'y avez plus accès : les deux causes sont indistinguables, et les nommer divulguerait la
seconde.

**Un mail qu'on vous transfère** se lit ainsi : « Camille Aubert vous a transféré 1 mail » — la ligne dit le nombre de
mails quand plusieurs vous sont transférés d'un coup —, puis l'**objet** du premier, en lien : il ouvre l'inbox sur ce mail
([section 12.2](#l-inbox-lire-et-trier-le-courrier-recu)). La ligne n'a ni affaire ni pastille de dossier.

![Un transfert de mail dans le panneau : « … vous a transféré 1 mail », et l'objet du mail en lien](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/transfert-de-mail.jpg)

### 5.3 Marquer lu, et marquer non lu

Le bouton en bout de ligne bascule l'état, **dans les deux sens** : on ouvre une notification par
mégarde, et une boîte dont on ne peut pas remettre un message de côté n'est pas une boîte.

**Suivre le lien d'une affaire ne marque rien.** Ce sont deux gestes distincts : fondre les deux
ferait disparaître du compteur une notification que vous avez seulement effleurée en visant autre
chose.

La ligne ne change qu'**après** la réponse du serveur. Si vos droits ont changé depuis l'ouverture
du panneau, le produit écrit « Aucune notification n'a été modifiée » et invite à recharger la
page — il n'annonce jamais une modification qui n'a pas eu lieu.

![Un marquage resté sans effet : « Aucune notification n'a été modifiée » sous la ligne](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/marquage-sans-effet.jpg)

### 5.4 La mise à jour est immédiate

Le panneau et le compteur s'actualisent **sans rechargement** dès qu'une notification vous est
adressée. Une notification n'envoie **aucun email**, ne fait sonner **aucun son** et ne modifie **pas** le titre de
l'onglet. Seul le récapitulatif du matin, si vous le demandez, passe par email ([§5.6](#choisir-ce-que-vous-recevez)).

### 5.5 Mentionner quelqu’un dans un commentaire

![La commande « Mentionner » sous le fil d'une affaire, et la liste des personnes qu'elle ouvre](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/mentionner.jpg)

Sous la zone de saisie du fil d'une affaire, la commande **« Mentionner »** ouvre la liste des
personnes que ce commentaire peut prévenir. Cochez-en une ou plusieurs, écrivez votre message, et
publiez : chacune reçoit sa notification.

**Il n'y a pas de syntaxe à connaître.** Taper « @ » dans le texte ne fait rien : le produit ne lit
pas votre commentaire pour y deviner des noms. Vous choisissez explicitement qui vous prévenez, et
vous le voyez avant d'envoyer — la commande porte le nombre de personnes cochées, même repliée.

**La liste ne contient que les personnes qui peuvent lire cette affaire**, et elle **change d'une
affaire à l'autre** : un collègue proposé sur un dossier peut être absent d'un autre, parce que ses
droits ne sont pas les mêmes partout. Ce n'est pas l'écran qui décide — c'est la même règle
d'autorisation que partout ailleurs dans le produit.

**Vous n'y figurez jamais vous-même.** Se mentionner n'enverrait rien : vous savez déjà ce que vous
venez d'écrire.

**Si personne d'autre ne peut lire l'affaire**, la liste le dit en toutes lettres. Ce n'est pas une
panne : c'est un dossier dont vous êtes le seul lecteur.

**Quand une mention échoue, votre commentaire reste publié.** Le cas est rare — il faut qu'un droit
change entre le moment où vous ouvrez la liste et celui où vous publiez —, et le produit ne le
cache pas : un message sous le composeur **nomme la personne** qui n'a pas été prévenue et dit
pourquoi. Votre texte, lui, est bien en ligne : le retirer effacerait un propos que vous avez
réellement tenu. Les personnes qui n'ont pas pu être prévenues restent cochées, pour que vous
sachiez ce qu'il reste à faire.

**Mentionner est facultatif.** Un commentaire sans mention se publie exactement comme avant.

### 5.6 Choisir ce que vous recevez

*Réglages ▸ Notifications.*

C'est **votre** réglage : personne d'autre ne le voit, pas même l'administratrice de l'espace de
travail. C'est aussi la seule section des réglages qui règle votre compte plutôt que l'espace, et
c'est pourquoi elle vient en dernier dans la liste.

**Une case par type de notification**, cochée par défaut. Il y en a deux : « Recevoir les mentions » et, dessous,
« **Recevoir les transferts de mails** », quand un membre vous transfère des mails de l'inbox. Décochez-en une, et ce
type cesse d'arriver dans votre cloche — le compteur tombe, le panneau le masque, et rien ne s'affiche plus en direct.

**Rien n'est supprimé.** Les notifications continuent d'être produites et conservées : elles sont
simplement **masquées** tant que la case est décochée. Recochez-la, et tout revient — non lu, dans
l'ordre, exactement comme avant. C'est la différence entre couper le son et jeter le courrier.

**Il n'y a pas de bouton « Enregistrer ».** La case écrit dès que vous la basculez, et affiche
« Enregistré » sous elle. Elle ne se coche qu'**après** la confirmation du serveur : ce que vous
voyez est ce que le produit a réellement retenu, jamais ce qu'il a cru envoyer.

![Réglages ▸ Notifications : la case « Recevoir les mentions » décochée et la confirmation « Enregistré », puis la case « Recevoir les transferts de mails »](manuel/images/vos-notifications-savoir-qu-on-vous-a-nomme/recevoir-les-mentions.jpg)

**Une chose à savoir**, parce qu'elle surprend : tant qu'un type est décoché, vous ne pouvez pas
marquer lues les notifications de ce type. Vous ne les voyez pas, donc vous ne les marquez pas ;
elles vous attendront, non lues, si vous recochez.

**Le récapitulatif du matin, par email.** Sous les notifications, la partie **« Par email »** porte la case **« Recevoir
chaque matin le récapitulatif de… »**, suivie du nom de l'espace de travail ouvert. Elle est **décochée** tant que vous
ne l'avez pas cochée vous-même : aucun email ne vous est envoyé sans votre accord. Comme les autres cases, elle
s'enregistre dès que vous la basculez, et une phrase sous elle confirme votre choix.

- **Ce qu'il contient.** Vers **7 h**, heure de Paris, un email intitulé « Votre journée dans… » réunit, pour cet
  espace : vos actions **en retard** et celles **dues aujourd'hui**, les commentaires où **l'on vous a mentionné** et
  que vous n'avez pas encore lus — sur une affaire, ou dans le fil d'une organisation, que le récapitulatif désigne alors
  par son nom suivi de « (organisation) » —, et les **affaires figées** dont vous êtes responsable. Chaque ligne porte le
  lien de sa fiche ; pour une mention dans le fil d'une organisation, c'est la fiche de l'organisation, au commentaire. Une
  affaire ou une organisation que vous ne pouvez pas lire n'y figure jamais.
- **Les jours où il n'y a rien**, aucun email ne part.
- **Qui l'envoie.** L'adresse d'envoi commune de l'espace, celle que l'administrateur a désignée pour les envois
  automatiques. Si l'espace n'en a pas, aucun récapitulatif ne part.
- **À quelle adresse.** Celle de votre compte, telle que la page de connexion l'a vérifiée lors de votre dernière
  connexion. Cette adresse est visible des autres membres de l'espace de travail.
- **Un espace à la fois.** Le récapitulatif se demande espace par espace : changez d'espace de travail pour le régler
  dans un autre. Décocher la case l'arrête dès le lendemain.
- **Il ne revient pas dans le CRM.** Si votre boîte est reliée au CRM, le récapitulatif y arrive comme tout email, mais
  le CRM le reconnaît comme l'un des siens : il n'apparaît ni dans l'Inbox, ni dans la recherche, ni dans le fil d'une
  affaire.

### 5.7 Ce qui n'est pas encore là

- **Les mentions d'un commentaire déjà publié ne se corrigent pas.** On choisit avant de publier,
  pas après ; ni la liste des personnes nommées, ni leur retrait ne sont offerts par l'écran.
- **Le fil ne montre pas qui un commentaire mentionne.** La personne prévenue le voit dans sa
  cloche ; le commentaire, lui, ne l'affiche pas.
- **La liste des personnes n'a ni recherche ni pagination.**
- **Aucune notification par email, une par une** : seul le récapitulatif du matin part par email, et seulement si vous
  l'avez demandé ([§5.6](#choisir-ce-que-vous-recevez)). Son heure ne se règle pas.
- **La préférence vaut pour tous vos espaces de travail** : elle porte sur vous, pas sur un
  contexte. Vous ne pouvez pas couper les mentions d'un espace en les gardant dans un autre.
- **Aucune suppression, et aucune expiration.** Une notification ne s'efface pas. Le panneau montre
  les **vingt plus récentes**, et le dit en toutes lettres quand il en manque ; le compteur, lui,
  les compte toutes.
- **Aucun regroupement** : dix mentions sur la même affaire font dix lignes.
- **Aucun « tout marquer comme lu »** : un geste de masse ne saurait pas dire *lesquelles* n'ont pas
  bougé si vos droits ont changé, et le produit ne montre jamais une issue qu'il n'a pas mesurée.

## 6. Ma journée : ce qui est en retard, ce qui est dû aujourd'hui

L'entrée **Ma journée** de la barre latérale répond à une seule question : **que dois-je faire
aujourd'hui ?** Elle rassemble les affaires qui portent une **échéance** — la date de leur prochaine
action —, à travers tout votre espace de travail, sans avoir à ouvrir un dossier après l'autre.

![L'écran Ma journée : les affaires classées en retard, aujourd'hui et à venir, avec la barre latérale](manuel/images/ma-journee-ce-qui-est-en-retard-ce-qui-est-du-aujourd-hui/ma-journee.jpg)

C'est la troisième façon de lire vos affaires, et elle range par le **temps** :

- le **tableau** d'un channel les range par étape du processus — « où en est chaque affaire ? » ;
- la **vue liste** les range par leurs colonnes, dans un channel — « laquelle dois-je ouvrir ? » ;
- **Ma journée** les range par échéance, partout — « qu'est-ce qui est en retard ? ».

### 6.1 Les trois sections

L'écran se lit de haut en bas, en trois sections, et chacune écrit **combien** d'affaires elle
porte :

| Section | Ce qu'elle contient |
|---|---|
| **En retard** | Les échéances passées, **sans aucune limite d'ancienneté** — une échéance oubliée depuis trois mois est précisément celle qu'il faut voir |
| **Aujourd'hui** | Les échéances du jour, de minuit à minuit, dans le fuseau horaire de **votre** appareil |
| **À venir** | Les échéances des **sept prochains jours**, pas au-delà |

**Une section sans affaire n'est pas affichée.** Trois titres surmontant trois vides diraient trois
fois « rien » ; leur absence le dit une fois.

**L'horizon est de sept jours, et il n'est pas réglable.** Au-delà, ce ne serait plus une journée :
c'est la vue liste d'un channel, triée par échéance, qui répond à cette question-là.

### 6.2 Ce qu'une ligne montre

![Une ligne de la journée : l'échéance en rouge, l'affaire, sa prochaine action et son channel](manuel/images/ma-journee-ce-qui-est-en-retard-ce-qui-est-du-aujourd-hui/une-ligne.jpg)

Chaque ligne porte, dans cet ordre : l'**échéance** avec son heure, le **titre** de l'affaire — qui
est un lien vers sa fiche —, la **prochaine action** à mener, et la **situation** de l'affaire sous
la forme « Track › Channel », elle-même un lien qui ouvre le dossier.

L'échéance vient en tête parce que c'est elle qui range l'écran : une colonne de dates alignées se
lit d'un seul regard. **L'heure est toujours affichée** — une échéance du jour sans heure ne dirait
pas si la matinée est déjà passée.

Dans la section **En retard**, et là seulement, l'échéance est teintée de rouge. La teinte porte sur
la **date**, jamais sur la ligne entière : une affaire en retard est un travail à faire, pas une
erreur.

**Une affaire peut porter une échéance sans prochaine action écrite.** La colonne reste alors vide —
ni tiret, ni « non renseigné ». L'échéance seule est déjà une information.

**Si vous êtes membre de plusieurs espaces**, la journée rassemble les affaires de tous, et le nom de l'espace de chacune
s'écrit sous son titre. Le bouton **Espace**, sous les onglets de portée, n'en garde que certains ; changer de portée
garde ce choix (« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)).

### 6.3 « Mes affaires » ou tout l'espace de travail

![Les deux onglets de portée de la journée : vos affaires, ou tout l'espace de travail](manuel/images/ma-journee-ce-qui-est-en-retard-ce-qui-est-du-aujourd-hui/portee.jpg)

Deux onglets en haut de l'écran choisissent la **portée** :

- **Mes affaires**, la vue par défaut : les affaires dont **vous** êtes responsable ;
- **Tout l'espace de travail** : toutes celles que vos droits vous laissent lire.

Le choix vit dans l'**adresse** de la page : une adresse copiée à un collègue lui montre donc ce que vous voyez — sous
réserve de ses propres droits, qui restent seuls juges de ce qu'il peut lire.

**Élargir la portée n'ouvre rien.** Ce que vous voyez reste ce que le serveur vous consent : une
affaire d'un track qui vous est fermé n'apparaît dans aucune des deux portées, et l'écran ne la
nomme jamais.

### 6.4 Ce qui n'apparaît pas, et pourquoi

| Absent de l'écran | Motif |
|---|---|
| Les affaires **archivées** et celles **à la corbeille** | Elles ne sont plus en cours ([section 9.4](#archiver-n-est-pas-supprimer)) |
| Les affaires **en sommeil** | Les endormir est précisément le geste qui dit « pas aujourd'hui » ([section 9.13](#mettre-une-affaire-en-sommeil-et-la-retrouver)). Elles restent visibles dans leur tableau et leur vue liste, où une case à cocher les ramène |
| Les affaires **sans échéance** | Il n'y a rien à ranger dans une journée |
| Les échéances au-delà de **sept jours** | Voir l'horizon ci-dessus |

### 6.5 Ce que l'écran ne fait pas

**Il lit, il n'écrit pas.** Aucun bouton n'y reporte une échéance, ne coche « fait » ni ne saisit une
prochaine action. Ces deux valeurs se modifient à un seul endroit — l'**en-tête de la fiche** de
l'affaire ([section 9.6](#la-fiche-d-une-affaire-son-en-tete-son-formulaire-et-ce-qu-ils-montrent)) —, et le rester est ce qui évite deux façons de faire la même chose.

**Ce n'est pas un agenda** : ni créneau, ni durée, ni rendez-vous, ni récurrence. Une affaire porte
un instant, pas une plage.

**Ce n'est pas la liste des relances.** Une affaire peut stagner dans son étape au-delà de son seuil
de relance sans porter aucune échéance, et l'inverse. La **pastille d'ancienneté** du tableau
([chapitre 9.10](#le-tableau-kanban-d-un-channel)) répond à cette autre question.

### 6.6 Quand il n'y a rien

![La journée vide pour vos affaires, avec le bouton qui ouvre tout l'espace de travail](manuel/images/ma-journee-ce-qui-est-en-retard-ce-qui-est-du-aujourd-hui/vide-mes-affaires.jpg)

![La journée vide pour tout l'espace de travail : aucune échéance dans les sept prochains jours](manuel/images/ma-journee-ce-qui-est-en-retard-ce-qui-est-du-aujourd-hui/vide-tout-l-espace.jpg)

Deux messages, et ils ne disent pas la même chose :

- **« Aucune échéance dans votre journée »** — vous n'êtes responsable d'aucune affaire à échéance.
  L'écran offre alors le geste qui élargit la portée : *Voir tout l'espace de travail* ;
- **« Aucune échéance dans les 7 prochains jours »** — personne n'en a, parmi ce que vous pouvez
  lire. Il n'y a rien à élargir, et l'écran n'offre donc aucun bouton.

Sans session, la page ne s'affiche pas : son adresse mène à l'écran de connexion ([chapitre 1](#se-connecter-et-se-deconnecter)).

## 7. Les affaires figées : ce qui dort depuis trop longtemps

« Ma journée » vous dit ce qui est **dû**. Cet écran-ci vous dit ce qui **dort**. Les deux
questions se ressemblent et ne sont pas la même : une affaire peut porter une prochaine action à
demain et n'avoir pas bougé d'étape depuis six semaines. C'est pourquoi les deux entrées sont
voisines dans la barre latérale, dans cet ordre.

![L'écran des affaires figées, groupées par channel, chacune avec ses jours de retard](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/affaires-figees.jpg)

![L'entrée Affaires figées de la barre latérale, sous Ma journée](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/barre-laterale.jpg)

Vous y arrivez par **Affaires figées**, immédiatement sous *Ma journée*.

### 7.1 Ce qu'être « figée » veut dire

![Le nom d'étape Perdu, l'une des étapes de fin qu'une affaire figée ne peut pas occuper](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/etape-perdu.jpg)

Une affaire est **figée** lorsqu'elle est restée dans son étape **au-delà du seuil de relance de
cette étape**. Ce n'est ni un jugement ni un score : c'est une durée comparée à un seuil.

Le seuil vient du **processus**, et il se lit en deux temps :

1. l'étape elle-même peut porter un seuil, réglé dans l'éditeur de workflows ([chapitre 18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire)) ;
2. sinon, c'est celui du **nœud** du catalogue dont l'étape est une occurrence
   ([chapitre 19](#le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows)).

**Une étape sans seuil ne fige jamais ses affaires.** Personne n'a dit au bout de combien de temps
elle est en retard, et le produit n'invente pas ce chiffre. C'est souvent le cas des étapes terminales, comme
« Livré » ou « Perdu » : leurs affaires n'apparaissent alors jamais ici.

Le compte se fait en **jours révolus**, et la borne est **large** : une affaire qui atteint
exactement son seuil est figée, et son retard vaut alors zéro.

**Trois affaires ne sont jamais figées, quel que soit leur âge** :

- une affaire **archivée** — elle n'est pas en retard, elle est rangée ;
- une affaire **à la corbeille** — elle est sortie du produit ([chapitre 20](#la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre)) ;
- une affaire **en sommeil** — mettre en sommeil est précisément le geste qui dit « pas
  maintenant » ([chapitre 9.13](#mettre-une-affaire-en-sommeil-et-la-retrouver)), et la relancer annulerait le seul geste posé contre les
  relances. Une échéance de sommeil **échue** ne protège plus : l'affaire est réveillée de fait.

### 7.2 Ce que l'écran montre

![Une ligne d'affaire figée : jours de retard, titre, étape, seuil de relance et channel](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/une-ligne.jpg)

Les affaires sont **groupées par dossier**, et les groupes sont rangés du **plus gros retard au
plus petit**. Chaque titre de groupe porte son compte entre parenthèses.

Une ligne se lit de gauche à droite :

| Élément | Ce qu'il dit |
|---|---|
| **35 j** | le retard, en jours, sur fond rouge pâle |
| **le titre** | un lien vers la fiche de l'affaire |
| **Négociation** | l'étape où l'affaire est restée |
| **seuil 5 j** | le seuil de cette étape, sans lequel le retard n'a pas d'échelle |
| **Studio web › Refonte** | le dossier où elle vit ; un clic l'ouvre |

Le rouge porte sur le **retard seul**, jamais sur la ligne entière : une affaire figée est un
travail à faire, pas une erreur.

**Si vous êtes membre de plusieurs espaces**, l'écran montre les affaires figées de tous, et chaque titre de groupe nomme
son espace après le compte, par exemple « Refonte de site (1) · P2Enjoy SAS ». Le bouton **Espace**, au-dessus de la liste,
n'en garde que certains (« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)).

### 7.3 Deux personnes n'y lisent pas la même chose

L'écran ne montre que les affaires que **vos droits vous laissent lire**. Deux collègues ouvrant la
même page au même instant peuvent donc y voir des listes différentes, et c'est voulu : les droits
par track et par onglet ([chapitre 3.5](#les-acces-par-track-et-par-channel)) s'appliquent ici comme partout.

**L'écran ne dit jamais qu'il vous cache quelque chose.** Aucune mention « une affaire vous est
masquée » n'apparaît : ce serait divulguer par la bande l'existence de ce que vos droits ferment.

### 7.4 La relance inscrite dans l'affaire

![La relance automatique inscrite dans le fil de l'affaire, avec son retard et son seuil](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/relance-dans-le-fil.jpg)

Chaque nuit, le produit parcourt les affaires figées et inscrit dans l'historique de chacune une
ligne **« Relance automatique »**, avec son retard et son seuil au moment du passage. Vous la
trouvez dans le fil de la fiche ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)), dans la famille *Cycle de vie*.

**Au plus une par séjour dans une étape** : une affaire figée depuis six semaines ne reçoit pas
quarante-deux lignes. Si vous la déplacez puis qu'elle s'y rendort, une nouvelle relance est écrite
— elle y dort une seconde fois.

Cette ligne **n'a pas d'auteur** : personne ne l'a écrite, c'est l'horloge.

### 7.5 Ce que le produit ne fait PAS

- **Aucun email n'est envoyé par cette relance.** C'est un fait inscrit dans le produit, que vous rencontrez en
  l'ouvrant. Relancer par email est le rôle des **séquences**, qu'on arme sur la fiche d'une affaire figée
  ([chapitre 16](#enchainer-des-relances-les-sequences)) ;
- **aucune notification** ne vous prévient ;
- **aucune cadence n'est réglable** : le passage a lieu une fois par jour, et l'heure n'est pas un
  réglage du produit ;
- **l'écran n'écrit rien.** Ni « traité », ni report, ni mise en sommeil depuis cette liste : ces
  gestes vivent sur la fiche de l'affaire, et les dédoubler ici en ferait deux définitions du même
  geste.

### 7.6 Quand il n'y a rien

![L'état vide : aucune affaire ne dort au-delà de son seuil de relance](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/aucune-affaire-figee.jpg)

![Les affaires figées qui n'ont pas pu être lues, avec le bouton Réessayer](manuel/images/les-affaires-figees-ce-qui-dort-depuis-trop-longtemps/chargement-impossible.jpg)

**« Aucune affaire figée »** — aucune affaire, parmi celles que vous pouvez lire, ne dort dans son
étape au-delà de son seuil. Le message ne propose aucun bouton, et ce n'est pas un oubli : il n'y a
rien à faire d'une liste vide, et c'est une bonne nouvelle.

Si la liste **n'a pas pu être lue**, l'écran le dit — « Les affaires figées n’ont pas pu être chargées » — et propose
**Réessayer**. Un écran vide et une panne ne se confondent jamais.

## 8. Les objectifs : le tableau blanc de l'équipe

L'entrée **Objectifs** de la barre latérale ouvre les **tableaux d'objectifs** de votre espace de travail. Un tableau est
un **tableau blanc** : vous y posez des **blocs** — un objectif chacun —, vous les reliez par des **flèches** pour dire ce
qui nourrit quoi, et vous indiquez sur chaque bloc où vous en êtes.

![Le tableau d'objectifs : ses blocs reliés par des flèches, et la liste des liens du diagramme en dessous](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/canevas.jpg)

**Le remplissage d'un bloc est saisi à la main, jamais calculé.** Un bloc peut viser un channel, mais le produit ne
déduit rien des affaires de ce channel : c'est vous qui décidez de ce que le pourcentage signifie, et vous qui le
tenez à jour. La fiche du bloc le rappelle sous son remplissage.

### 8.1 La liste des tableaux

![La liste des tableaux d'objectifs, avec la case des archivés et les commandes de chaque tableau](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/liste.jpg)

![Un tableau archivé dans la liste, avec sa pilule Archivé et la commande qui le désarchive](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/tableau-archive.jpg)

![Le formulaire de création d'un tableau, refusé à un membre qui n'administre pas l'espace](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/refus-de-creation.jpg)

L'écran **« Tableaux d'objectifs »** liste les tableaux de l'espace dans leur ordre, chacun avec sa description et son
nombre de blocs. Cliquer sur le nom d'un tableau ouvre son canevas.

**Si vous êtes membre de plusieurs espaces**, la liste rassemble les tableaux de tous, en une section par espace, titrée
de son nom ; chaque section garde son propre ordre, et monter ou descendre un tableau le déplace dans sa section. Le
bouton **Espace** n'en garde que certains (« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)). Un
tableau se crée dans l'espace où vous vous trouvez, que le formulaire nomme.

Un **administrateur** ou un **business developer** de l'espace administre les tableaux depuis cette liste :

- **« Créer un tableau »** ouvre un formulaire dans la page — un **Nom**, obligatoire et unique dans l'espace, et une
  **Description** facultative ;
- **« Renommer »** change le nom et la description d'un tableau ;
- **« Monter »** et **« Descendre »** changent son rang, d'un cran à la fois ;
- **« Archiver »** retire un tableau de la liste, après une confirmation qui le nomme. Rien n'est perdu : la case
  **« Afficher les archivés »** le fait reparaître avec la mention **« Archivé »** et la seule commande
  **« Désarchiver »**. Un tableau archivé garde son nom : un autre tableau ne peut pas le prendre tant qu'il existe.

Pour un autre compte, le serveur refuse ces gestes, et l'écran le dit sous la commande : *« Vous ne pouvez pas
administrer les tableaux de cet espace de travail. »*

### 8.2 Le canevas

![Les commandes du canevas : retour aux tableaux, poser un bloc, tracer une flèche et le zoom](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/commandes-du-canevas.jpg)

![Un bloc : son titre, sa barre de remplissage et le channel qu'il vise](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/un-bloc.jpg)

![Un bloc dont le channel visé n'existe plus, marqué Lien perdu](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/lien-perdu.jpg)

![La liste des liens du diagramme, chacun avec son sens et sa commande de suppression](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/liens-du-diagramme.jpg)

![Un lien dont une extrémité est un bloc que la lectrice ne lit pas](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/extremite-hors-de-portee.jpg)

Le canevas d'un tableau se **déplace** — faites-le glisser — et se **zoome** avec les boutons **« Réduire le canevas »**
et **« Agrandir le canevas »**, la valeur courante affichée entre les deux. **« Retour aux tableaux »** ramène à la
liste.

Chaque **bloc** porte son **titre**, deux lignes de son **corps** s'il en a un, sa **jauge** — « Remplissage 40 % », par
exemple — et, s'il vise un channel, une **pilule « Track › Channel »** : cliquer dessus **ouvre le channel**. Une
**flèche** relie deux blocs ; elle a un sens — du départ vers l'arrivée, de l'arrivée vers le départ, ou dans les deux
sens — et parfois un libellé, posé en son milieu.

Sous le canevas, **« Liens du diagramme »** donne l'équivalent textuel de toutes les flèches, une par ligne — c'est ce
que lit un lecteur d'écran, et c'est la façon la plus sûre de vérifier ce qui relie quoi.

**Ce que vous ne voyez pas, et pourquoi.** Un bloc qui vise un channel que vous n'avez pas le droit de lire **n'est pas
affiché du tout** ; ses flèches sont dessinées en pointillés vers le vide, et la liste textuelle les écrit vers une
**« extrémité hors de portée »**. L'écran ne nomme jamais ce qu'il vous cache. Un bloc dont le channel a été **mis à la
corbeille** reste affiché, sans pilule, avec la mention **« Lien perdu »** : reposez-lui un lien. Si le channel a été
**détruit** définitivement, le bloc redevient un bloc libre, sans mention — rien ne permet plus de savoir qu'il visait
un channel.

### 8.3 Poser, déplacer et modifier un bloc

![La pose d'un bloc en cours : la consigne au-dessus du canevas et la commande pour annuler la pose](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/poser-un-bloc.jpg)

![La fiche d'un bloc nouvellement posé : son titre, l'état Enregistré et la commande qui ferme la fiche](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/fiche-du-bloc.jpg)

![Dans la fiche d'un bloc, le channel visé et la commande qui retire le lien](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/channel-vise.jpg)

**« Poser un bloc »** fait apparaître un repère : cliquez sur le canevas à l'endroit voulu, ou, au clavier, déplacez le
repère avec les flèches, validez par Entrée et annulez par Échap. Le bloc naît avec un titre provisoire, et sa fiche
s'ouvre pour que vous le nommiez.

Un bloc se **déplace** et se **redimensionne** à la souris — en le faisant glisser, ou par sa poignée d'angle — ou au
clavier, le bloc ayant le focus : les flèches le déplacent, **Maj** et les flèches l'ajustent au pixel, **Alt** et les
flèches le redimensionnent. **Entrée** ouvre sa **fiche** :

- **Titre** — obligatoire : un bloc sans titre ne se lit pas ;
- **Corps** — facultatif ; deux lignes en sont rendues sur le bloc ;
- **Couleur** — Bleu, Vert, Jaune, Rouge ou Gris ;
- **Remplissage** — au curseur, ou en pourcentage, de 0 à 100 ;
- **Channel visé** — facultatif. **« Retirer le lien »** l'enlève. Viser un channel demande le droit d'**écrire** sur
  ce channel : le produit refuse un lien vers un channel où vous ne faites que lire.

Chaque champ s'enregistre de lui-même et dit **« Enregistré »** ; **« Fermer la fiche »** ou Échap la referment.

### 8.4 Tracer et supprimer une flèche

![La commande Tracer une flèche, au-dessus du canevas, et le lien tracé dans la liste des liens](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/tracer-une-fleche.jpg)

**« Tracer une flèche »**, puis cliquez sur le bloc de départ et sur celui d'arrivée — ou, au clavier, **Espace** sur le
bloc de départ, puis Entrée ou Espace sur le second. Le bloc de départ, Échap ou le bouton annulent le tracé. Une
flèche relie deux blocs **du même tableau**, jamais un bloc à lui-même, et **une seule** flèche joint deux blocs donnés.
Dans « Liens du diagramme », chaque flèche porte un sélecteur de **direction** et la commande **« Supprimer la
flèche »**.

### 8.5 Supprimer un bloc

![La confirmation de suppression d'un bloc, avec Supprimer définitivement et Annuler la suppression](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/supprimer-le-bloc.jpg)

![La commande Supprimer le bloc, dans la fiche d'un bloc](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/commande-supprimer.jpg)

**« Supprimer le bloc »**, au bas de sa fiche, demande une confirmation qui nomme le bloc et compte les flèches qui
partiront avec lui ; **« Supprimer définitivement »** l'efface. **Un bloc supprimé ne se restaure pas**, une flèche non
plus — contrairement à un tableau, qui s'archive.

### 8.6 Qui peut écrire

![Le bandeau de lecture seule d'un tableau, pour un membre qui n'a pas le droit d'y écrire](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/lecture-seule.jpg)

**Tout membre de l'espace lit les tableaux.** Les **administrateurs** et les **business developers** de l'espace les
administrent et les composent ; pour un autre compte, le canevas affiche : *« Vous consultez ce tableau. Vous n'avez
pas le droit d'y écrire : les commandes de modification restent visibles mais sont inactives. »* — et la fiche d'un
bloc s'ouvre en lecture. C'est le serveur qui décide : un refus de dernière minute est dit sous la commande, sans que
rien ne soit écrit.

### 8.7 Quand il n'y a rien

![L'état vide : aucun tableau d'objectifs, avec le bouton qui en crée un](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/aucun-tableau.jpg)

![Un tableau sans aucun bloc](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/aucun-objectif.jpg)

![L'adresse d'un tableau qui n'existe pas](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/tableau-introuvable.jpg)

![Les objectifs qui n'ont pas pu être lus, avec le bouton Réessayer](manuel/images/les-objectifs-le-tableau-blanc-de-l-equipe/chargement-impossible.jpg)

**« Aucun tableau d'objectifs »** — l'espace n'en a pas encore ; « Créer un tableau » reste offert à qui peut écrire.
**« Aucun objectif sur ce tableau »** — posez un premier bloc. **« Tableau introuvable »** — l'adresse ne mène à aucun
tableau que vous puissiez lire, ou il est archivé. Si les tableaux **n'ont pas pu être chargés**, l'écran le dit et
propose « Réessayer ».

L'assistant connecté par le **connecteur MCP** lit et compose aussi les canevas, dans vos droits ([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant)).

## 9. L'affaire : ce qu'elle porte, son adresse, ses deux façons de disparaître

L'**affaire** — appelée *card* dans le produit — est l'objet autour duquel tout le CRM s'organise :
une opportunité, un dossier, un projet. Elle vit dans un onglet (channel), à une étape du workflow
que cet onglet suit, et c'est à elle que se rattacheront les commentaires, les documents et les
échanges de messagerie.

![La fiche d'une affaire : son en-tête, sa santé, son formulaire et, à droite, son historique](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/fiche.jpg)

### 9.1 Ce qu'une affaire porte

![Le bloc Santé de l'affaire : la dynamique et la santé, avec le détail de chaque critère et son poids](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/sante.jpg)

![L'entrée Ma journée de la barre latérale](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/ma-journee.jpg)

| Ce que vous renseignez | Ce que cela sert |
|---|---|
| Un **titre** | Il ne peut pas être vide ni composé d'espaces |
| Une **description** | Texte libre |
| Un **responsable** | Une personne de l'espace de travail. Facultatif : une affaire peut attendre d'être attribuée |
| Un **montant** et une **devise** | La devise s'écrit en trois lettres majuscules — `EUR`, `CHF`. La valeur par défaut est `EUR` |
| Une **probabilité** | Facultative, entre 0 et 100. Sans elle, celle de l'étape s'applique |
| Une **prochaine action** et son **échéance** | Ce qui alimentera la vue « Ma journée » |

Deux valeurs sont posées pour vous et ne se saisissent pas : l'**étape courante**, qui vient de
l'onglet où l'affaire naît, et l'**adresse email** ci-dessous.

**Les deux scores de santé.** Une affaire ouverte porte deux notes sur 100, calculées par le produit à chaque lecture —
vous n'avez rien à saisir, et elles sont toujours à jour. Elles s'affichent en pastilles sur la carte du board, et en
détail sur la fiche, dans le bloc « Santé de l'affaire ». Chacune est **saine** à partir de 70 (vert), **à surveiller**
de 40 à 69 (jaune) et **en danger** sous 40 (rouge) ; le palier est toujours écrit en toutes lettres, pas seulement
colorié.

- **La dynamique dit quoi faire.** Elle part de 100 et retire des points, chacun affiché avec sa raison : étape figée au
  delà de son seuil de relance (−30), prochaine action en retard (−25) ou absente (−15), aucun contact depuis plus de 14
  jours (−20) ou plus de 30 jours (−30). Un contact, c'est une activité consignée ou un email classé dans l'affaire ; une
  affaire jamais contactée compte depuis sa création.
- **La santé commerciale dit les chances de gagner.** C'est une moyenne de quatre signaux, chacun noté sur 100 et
  affiché avec son poids : la probabilité de l'étape (40 %), la fraîcheur du dernier contact (25 % — pleine jusqu'à 7
  jours, nulle à 30), la ponctualité de la prochaine action (20 % — datée dans le futur 100, sans date 60, absente 30, en
  retard 0) et l'ancienneté dans l'étape rapportée à son seuil (15 %). Un signal qu'on ne peut pas mesurer — aucune
  probabilité, aucun seuil — est écrit « inconnu », et son poids se répartit sur les autres au lieu de compter pour zéro.
- **Une affaire gagnée, perdue, archivée ou à la corbeille n'a pas de score.** Une affaire en sommeil garde les siens.
- Un assistant connecté par le connecteur lit les mêmes scores ([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant)).

### 9.2 L'adresse email de l'affaire

Chaque affaire reçoit à sa création une **adresse email qui lui est propre**, de la forme
`c-3p55qdgw@…`. Elle est tirée au hasard sur un espace d'environ mille milliards de possibilités :
une adresse divulguée ne permet donc pas de deviner celles des autres affaires. Le début de l'adresse, `c-`, est le
**préfixe** de votre espace : un superadministrateur peut le régler pour suivre votre serveur de messagerie — `app-`
par exemple ([§32.6](#modifier-ou-supprimer-un-espace)).

Vous ne la choisissez pas, et une valeur que vous fourniriez serait ignorée — c'est ce qui garantit
qu'aucune adresse ne soit devinable. Elle servira, à partir du chapitre sur la messagerie, à
rattacher automatiquement à l'affaire tout message qui lui est envoyé.

**Elle ne se modifie pas non plus après coup.** Le produit refuse toute tentative de réécrire
l'adresse d'une affaire, y compris à un administrateur, et y compris si l'on s'adresse directement
à l'API sans passer par l'écran. Sans ce refus, il suffirait de remplacer une adresse tirée au
hasard par une adresse triviale pour que n'importe qui puisse écrire à l'affaire. Seule la
**régénération des adresses** d'un espace, par un superadministrateur, en tire de nouvelles, au hasard elles aussi. L'adresse se
**lit**, en revanche, par toute personne qui peut consulter l'affaire : c'est une identité, pas un
mot de passe.

### 9.3 Faire avancer une affaire : ce que le produit autorise, et ce qu'il refuse

![Le menu d'une carte : les étapes vers lesquelles la déplacer, puis les durées de sommeil](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/menu-actions.jpg)

![Le déplacement refusé : le bandeau nomme le champ à renseigner et propose de le faire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/refus-champs-manquants.jpg)

Une affaire change d'étape par **un seul chemin**, et c'est délibéré : le produit refuse désormais
qu'on écrive directement l'étape d'une affaire, même à une administratrice. Tout déplacement passe
par la commande de déplacement, qui vérifie **six** choses avant d'accepter.

| Ce qui est vérifié | Ce que vous voyez si cela bloque |
|---|---|
| L'affaire existe, vous y avez accès, et elle n'est **ni archivée ni en corbeille** | « affaire introuvable » |
| Vous avez le droit d'**écrire** dans son onglet | « accès refusé » |
| L'étape visée appartient bien au workflow de l'affaire | « cette étape n'est pas dans ce workflow » |
| Le workflow **déclare** un déplacement de l'étape actuelle vers celle-là | « ce déplacement n'est pas autorisé » |
| Vous avez donné un **motif**, si ce déplacement l'exige | « un commentaire est requis » |
| Les **questions obligatoires** de l'étape d'arrivée ont une réponse | « questions sans réponse », suivi de la liste des questions manquantes |

**Le quatrième point est le cœur de la chose.** Le workflow que vous avez dessiné n'est pas une
suggestion : une affaire ne peut emprunter qu'un déplacement que vous avez déclaré. Dans l'espace de
travail livré, une affaire en « Prospect » peut passer en « Relance » ou être marquée perdue, mais
pas sauter directement en « Négociation ». Le produit vous le dit, et il refuse.

**Le cinquième explique une exigence que vous rencontrerez tôt.** Les quatre déplacements « Marquer
perdu » du workflow livré exigent un motif. Un motif fait uniquement de **blancs** — espaces,
tabulations, sauts de ligne, espaces insécables — est refusé comme l'absence de motif, et un motif
de plus de 10 000 caractères l'est aussi : le motif est conservé comme un commentaire, et il en a
les limites.

**Le sixième est celui que vous rencontrerez le plus souvent.** Une affaire ne peut pas entrer dans
une étape qui pose des questions obligatoires tant que ces questions n'ont pas de réponse. Le refus
**nomme les questions manquantes**, une par une, pour que vous sachiez lesquelles remplir sans avoir
à deviner. Deux précisions comptent :

- une question **cachée** à l'étape d'arrivée n'est jamais exigée, même sans réponse ;
- une question posée **par le déplacement lui-même**, et non par l'étape d'arrivée, est exigée tout
  autant : c'est le cas de « Lien vers la proposition » avant de démarrer la réalisation.

Deux effets accompagnent chaque déplacement accepté : la date d'**entrée dans l'étape** est remise
à l'instant présent — c'est elle qui mesurera l'ancienneté d'une affaire à son étape —, et l'affaire
est placée **en fin** de la colonne d'arrivée, sans bousculer l'ordre que vous y aviez mis.

**Ce qui reste de l'affaire après un déplacement, et ce qui n'en reste pas.**

1. **Le déplacement laisse une trace**, écrite par le serveur au moment où il a lieu : le fil de
   l'affaire affiche *Étape franchie*, avec les deux étapes ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)). Cette trace ne peut
   être ni fabriquée, ni corrigée, ni effacée.
2. **Le motif que vous donnez est conservé, et il l'est comme un commentaire.** Depuis le
   2026-08-14, la raison que vous écrivez au moment du déplacement apparaît dans le fil de
   l'affaire, signée de votre nom et datée, exactement comme si vous l'aviez publiée vous-même
   ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)). Vous pouvez donc la corriger ou la retirer ensuite, comme n'importe lequel de
   vos commentaires.

   Trois précisions utiles. Le motif est enregistré **en même temps** que le déplacement : si l'un
   échoue, l'autre n'a pas lieu, et vous ne verrez jamais une affaire déplacée sans sa raison. Un
   motif est conservé **même lorsque le déplacement ne l'exigeait pas** — commenter un passage
   d'étape volontairement est donc utile. Enfin, un motif est un commentaire : il fait au plus
   **10 000 caractères**, et un motif fait uniquement d'espaces, de tabulations ou de tout autre
   blanc est refusé comme s'il était absent.

   Le motif n'apparaît pas dans la ligne d'historique *Étape franchie* : il vit **une seule fois**,
   dans la discussion, et non recopié dans la trace.

**Ce geste a désormais son écran** : le tableau kanban du [chapitre 9.10](#le-tableau-kanban-d-un-channel), à la souris comme au
clavier. La règle décrite ici lui préexiste et ne dépend pas de lui — c'est volontaire, l'interface
ne fait qu'exercer une garde qui tient de toute façon si l'on s'adresse directement à l'API.

### 9.4 Archiver n'est pas supprimer

Une affaire a **deux** façons de quitter votre vue, et elles ne veulent pas dire la même chose.

| Geste | Ce que cela signifie | Réversible |
|---|---|---|
| **Archiver** | Le dossier est clos, et vous le conservez | Oui |
| **Mettre à la corbeille** | C'était une erreur de saisie, vous l'effacez | Oui |

Aucune suppression définitive n'existe : le produit n'en expose aucune, à personne, pas même à une
administratrice. Ce qu'il appelle « supprimer » est toujours une date posée sur la ligne, que l'on
peut retirer.

**Une affaire archivée ou en corbeille n'occupe plus son étape.** C'est ce qui permet d'archiver un
état du catalogue ([chapitre 19](#le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows)) une fois que toutes les affaires qui s'y trouvaient ont été closes.
À l'inverse, un état qu'une affaire **active** occupe encore ne peut pas être archivé : le produit
refuse, plutôt que de faire disparaître une colonne du tableau sous les affaires qu'elle contient.

### 9.5 Qui peut faire quoi

- **Voir** les affaires d'un onglet suppose le droit de lire cet onglet. Les accès par track et par
  channel du [§3.5](#les-acces-par-track-et-par-channel) s'appliquent **dès la première affaire** : une restriction `Aucun accès`
  masque les affaires comme elle masque l'onglet, et un accès `Membre` posé sur un onglet les rouvre
  même si le track est fermé.
- **Créer et modifier** une affaire suppose le droit d'**écriture** sur l'onglet. Une personne en
  lecture seule voit les affaires et ne peut pas les toucher : les commandes sont grisées, et un
  bandeau en tête de l'onglet et de la fiche dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).
- **Déplacer** une affaire vers un onglet où vous n'avez pas le droit d'écrire est refusé, même si
  vous aviez le droit d'écrire là où elle se trouvait.

### 9.6 La fiche d'une affaire : son en-tête, son formulaire, et ce qu'ils montrent

![L'en-tête d'une affaire sans responsable : ses commandes, et l'adresse email de l'affaire à copier](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/entete.jpg)

![L'adresse email de l'affaire, et le bouton qui la copie, passé à Copié](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/copier-l-adresse.jpg)

![Le titre d'une affaire archivée, avec sa pilule Archivé](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/archivee.jpg)

![L'adresse d'une affaire qui n'existe pas](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/card-introuvable.jpg)

![Le bandeau du déplacement refusé, avec le bouton qui mène au champ à renseigner](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/renseigner-ces-champs.jpg)

![Le champ exigé par le déplacement demandé, signalé sous son libellé](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/exige-par-le-deplacement.jpg)

![Le formulaire de l'étape : les champs requis signalés, et le champ renseigné marqué Enregistré](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/formulaire-de-l-etape.jpg)

![La section dépliée des informations d'autres étapes, avec la réponse donnée à une autre étape](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/informations-d-autres-etapes.jpg)

![Un champ dont la liste n'a pas pu être lue, avec le bouton Réessayer](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/liste-illisible.jpg)

![L'en-tête en saisie pendant l'envoi d'un montant](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/enregistrement.jpg)

![L'en-tête en saisie : le responsable choisi et le montant enregistrés, avec le bouton Terminer](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/en-saisie.jpg)

![La ligne Responsable modifié dans l'historique de l'affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/responsable-modifie.jpg)

![L'en-tête en saisie quand le compte ne peut plus modifier l'affaire : rien n'a été enregistré](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/rien-n-a-ete-enregistre.jpg)

Une affaire s'ouvre depuis sa carte du tableau, sa ligne de la vue liste, ou tout lien qui la nomme ; son adresse se
partage. Cet écran affiche à gauche **l'en-tête de l'affaire** puis le **formulaire de l'étape où elle se
trouve**, et à droite son **historique et sa discussion** ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)).

**L'en-tête, en haut de la colonne de gauche**, dit ce que l'affaire *est* :

- son **titre** ;
- son **responsable**, avec son avatar. Lorsqu'aucune personne n'en est responsable, l'écran l'écrit
  — « Aucun responsable » — plutôt que de laisser un blanc ;
- son **montant** et sa devise, lorsqu'un montant est renseigné. Sinon la ligne n'apparaît pas : une
  affaire qui débute n'est pas encore chiffrée, et un tiret se lirait comme une valeur ;
- sa **prochaine action** et son échéance, aux mêmes conditions ;
- son **adresse email** ([chapitre 9.2](#l-adresse-email-de-l-affaire)), avec le bouton **« Copier l'adresse »** et la phrase qui en
  dit l'usage. Le bouton confirme la copie par « Copié » pendant deux secondes ; si votre navigateur
  la refuse — cela arrive hors connexion sécurisée —, l'écran vous dit de sélectionner l'adresse à
  la main plutôt que de faire comme si la copie avait eu lieu ;
- la mention **« Archivé »** lorsque l'affaire est archivée ([chapitre 9.4](#archiver-n-est-pas-supprimer)). Sa fiche reste
  consultable, et cette mention est ce qui la distingue d'une affaire en cours.

**Ces six champs se modifient depuis la fiche.** Le bouton **« Modifier »**, à droite du titre,
bascule l'en-tête en saisie : les six champs y apparaissent **tous**, y compris ceux qui n'étaient
pas affichés faute de valeur — c'est ainsi que l'on renseigne le montant d'une affaire qui n'en
avait pas.

Quelques points à connaître :

- **il n'y a aucun bouton d'enregistrement.** Chaque champ enregistre sa propre valeur dès que vous
  le quittez ; le responsable, lui, s'enregistre dès que vous le choisissez dans la liste. Une
  mention sous le champ vous dit « Enregistrement… » puis « Enregistré » ;
- **« Terminer » referme la saisie et n'envoie rien** — tout a déjà été enregistré ;
- **le titre ne peut pas être vide**, et la devise doit s'écrire en trois lettres (« EUR », « CHF »).
  Si vous saisissez autre chose, l'écran vous dit que la valeur ne convient pas et **conserve votre
  saisie** : rien n'est effacé à votre place ;
- **si votre compte n'a pas le droit de modifier cette affaire**, le bouton reste proposé — c'est
  volontaire —, mais l'écran vous répond « Rien n'a été enregistré : votre compte ne peut pas
  modifier cette affaire. » Vous savez ainsi que la tentative a bien eu lieu, et qu'elle a été
  refusée ;
- **changer le responsable apparaît dans l'historique** de l'affaire ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)), sous la forme
  « Responsable modifié ». Les autres champs ne laissent pas de trace dans ce fil.

Le formulaire de l'étape, lui, s'enregistre de la même façon, question par question.

Ce que vous y voyez :

- **les questions de l'étape courante**, dans l'ordre que l'administration leur a donné. Une
  question sans réglage particulier est **affichée** : c'est la valeur par défaut, et elle évite de
  devoir déclarer une règle par étape pour les questions courantes ;
- **une étoile et la mention « Requis à l'étape <étape> »** sur les questions obligatoires : l'étape
  nommée est celle où se trouve l'affaire, dont la règle exige la question. Elle porte le même nom
  que sur le board : celui que l'administration a donné à l'étape dans ce workflow, s'il en a un.
  L'étoile ne porte jamais l'information seule : la mention l'écrit en toutes lettres, et les
  lecteurs d'écran l'annoncent ;
- **un message d'alerte** sous chaque question obligatoire restée sans réponse. Il ne bloque pas la
  lecture : il signale ce qui manquera au moment de faire avancer l'affaire ;
- **une section repliée « Informations d'autres étapes »**, qui rassemble les réponses données à des
  questions que l'étape courante n'affiche pas — et celles données à une question **archivée**
  depuis. Rien de ce qui a été saisi ne disparaît de la vue sans y être rangé.

**La barre d'onglets reste celle du track de l'adresse.** Ouvrir une affaire ne vous fait pas
perdre votre contexte : les onglets du track continuent d'être affichés au-dessus de la fiche, et
celui de l'affaire ouverte est **souligné**, comme lorsque vous le parcourez. Un clic sur un autre
onglet vous y ramène.

*Ce que le produit ne vérifie pas, et que vous pouvez constater :* l'adresse d'une affaire nomme un
track et un onglet, mais **rien ne les confronte à l'affaire elle-même**. Une adresse dont le track
serait faux afficherait la bonne affaire sous les mauvais onglets. Aucun droit n'est contourné pour
autant : chaque partie de l'écran reste soumise à ce que le serveur vous consent.

**Vous pouvez répondre aux questions depuis cette fiche.** Chaque question s'enregistre **pour
elle-même**, et il n'y a aucun bouton « Enregistrer » : votre réponse part dès qu'elle est arrêtée —
quand vous quittez un champ de saisie, ou dès que vous cochez une case ou choisissez dans une liste.

- **Ce que l'écran vous dit.** « Enregistrement… » pendant l'envoi, puis **« Enregistré »** sous la
  question concernée. Si la réponse est refusée, un message rouge apparaît **sous cette question**,
  et il explique le refus : soit la valeur ne convient pas au type de la question, soit vous n'avez
  pas le droit d'écrire sur cet onglet.
- **Un refus n'efface jamais ce que vous avez saisi.** Votre texte reste à l'écran avec son
  explication ; c'est la réponse **enregistrée** qui n'a pas changé.
- **Répondre à une question obligatoire fait disparaître son alerte** immédiatement, sans recharger
  la page. La vider la fait réapparaître : une réponse effacée redevient une réponse manquante.
- **Effacer une réponse est une modification, pas une suppression.** Videz le champ, ou choisissez
  « — Aucun choix — » dans une liste : la question redevient sans réponse.
- **La section repliée reste en lecture seule.** Elle rassemble des réponses que l'étape courante ne
  demande pas ; les modifier depuis là n'aurait pas de sens.
- **Rien n'est enregistré tant que le serveur ne l'a pas accepté**, et le droit d'écrire est vérifié
  par le serveur, jamais seulement par l'écran. Une personne en lecture seule voit les questions et
  reçoit un refus explicite si elle tente d'y répondre.

**Deux questions se répondent dans une LISTE DE NOMS, et non en tapant un identifiant.**

Une question dont le type est « contact » ou « membre de l'espace » n'est plus un champ où l'on
saisit un texte : elle offre la **liste** des personnes concernées, et vous y choisissez un nom.

- **La liste des contacts** est celle du carnet ([chapitre 10](#le-carnet-de-contacts)), avec l'organisation à côté du
  nom lorsqu'elle est connue — « Léo Marchand — Sogexia ». C'est ce qui distingue deux homonymes.
- **La liste des membres** est celle de l'espace de travail : les personnes qui y ont un accès.
- **« — Aucun choix — » efface la réponse**, comme pour toute autre liste.
- **Si la personne choisie a été supprimée depuis**, la question garde ce qui a été enregistré et
  l'affiche comme **« Référence inconnue »**, suivie de l'identifiant. Le produit ne remplace jamais
  en silence une réponse enregistrée par une autre : à vous de choisir un nom valide si vous le
  souhaitez.
- **Si la liste ne peut pas être lue**, la question le dit et offre **« Réessayer »**. Tant qu'elle
  n'est pas lue, il n'y a rien à choisir, et la liste reste inactive.
- **Si l'espace n'a aucun contact**, la question le dit en toutes lettres. Aucun écran ne crée de
  contact aujourd'hui.
- **Dans la section repliée**, ces réponses se lisent aussi en toutes lettres. Lorsque le nom ne
  peut pas être retrouvé, c'est l'identifiant brut qui s'affiche, dans la police des données
  techniques — jamais un nom inventé.

Le refus, lui, ne change pas : une personne en lecture seule voit les deux listes, peut y choisir,
et reçoit le même message rouge que pour toute autre question.

**Quand un déplacement vous a été refusé, la fiche vous emmène aux questions qui manquent.**

Sur le board, déplacer une affaire peut être refusé parce que des réponses obligatoires manquent
([chapitre 9.10](#le-tableau-kanban-d-un-channel)). Le message de refus les nomme, et il porte désormais un lien **« Renseigner ces
champs »**. Il ouvre la fiche de l'affaire, et cette fiche :

- **affiche les questions concernées, même celles que l'étape courante ne montre pas d'habitude.**
  C'est le point important : une question comme « Motif de la perte » est normalement masquée tant
  que l'affaire n'est pas perdue, et elle n'apparaissait donc nulle part au moment où on vous la
  demandait. Elle est maintenant affichée et **saisissable**, parce que le déplacement l'exige ;
- **les met en évidence** par un liseré bleu et la mention **« Exigé par le déplacement que vous
  avez demandé »**, écrite en toutes lettres à côté de la question ;
- **vous amène directement à la première**, qui reçoit le curseur : vous pouvez saisir sans chercher
  ni faire défiler, y compris au clavier.

Une question déjà obligatoire à l'étape courante garde sa mention « Requis à l'étape … » **en
plus** : les deux phrases disent des choses différentes, et les deux sont vraies.

*Ce que ce lien ne fait pas :* il **ne rejoue pas** le déplacement. Une fois les réponses saisies,
revenez au board et refaites votre geste. Et la mention ne nomme pas l'étape vers laquelle vous
vouliez aller : la fiche ne la connaît pas, et le produit préfère ne rien dire plutôt que de
deviner.

**Les champs de l'affaire.** Si votre espace déclare des champs communs à toute affaire
([section 18.16](#les-champs-communs-a-toute-affaire)), la fiche les montre dans un bloc **« Champs de l'affaire »**, juste
après les rattachements. Ils se remplissent comme les questions du formulaire, chacun s'enregistrant à la sortie du champ,
mais leur valeur appartient à l'affaire : elle est la même dans tous les channels où l'affaire est rattachée. Un champ
archivé qui porte encore une valeur reste lisible, marqué « Archivé ». Si un déplacement est refusé parce qu'un de ces
champs est vide, le bandeau du board le nomme, et « Renseigner ces champs » vous mène à lui, mis en évidence.

![Le bloc « Champs de l'affaire » d'une fiche : le SIRET, le secteur, la date de signature et le budget du client, puis un ancien code client archivé qui garde sa valeur](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/champs-de-l-affaire.jpg)

**Un second geste y est offert : mettre l'affaire à la corbeille** ([chapitre 9.15](#mettre-une-affaire-a-la-corbeille)).

Une card que votre compte ne peut pas lire — ou qui n'existe pas — affiche « Card introuvable » :
c'est le refus réel du serveur. Une card consentie ouvre sa fiche et son fil. Sans connexion,
l'adresse mène à l'écran de connexion, qui y ramène une fois connecté.

**Une affaire rattachée à plusieurs channels a une fiche dans chacun** : l'adresse choisit le rattachement que la fiche
montre ([section 9.17](#rattacher-une-affaire-a-plusieurs-channels)).

### 9.7 Les contacts d'une affaire : les rattacher, les détacher

![Le bloc des contacts d'une affaire, avec le rôle de chacun et la commande pour détacher](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/contacts-de-l-affaire.jpg)

![La commande Modifier le rôle, sur la fiche d'un contact](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/modifier-le-role.jpg)

![Le formulaire de rattachement d'un contact à l'affaire, avec son rôle](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/rattacher-un-contact.jpg)

![La confirmation qui détache un contact de l'affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/detacher.jpg)

![Le détachement resté sans effet, signalé sous la ligne du contact](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/detachement-sans-effet.jpg)

![Le rattachement refusé faute de droit de modifier l'affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/rattachement-refuse.jpg)

**Où.** Dans la colonne de gauche de la fiche, **entre le formulaire et le bouton de mise à la
corbeille** : le bloc **« Contacts de l'affaire »**. Il dit qui, dans le carnet de l'espace
([chapitre 10](#le-carnet-de-contacts)), est associé à cette affaire.

**Ce que chaque ligne montre.** Le **nom** de la personne, le nom de son **organisation** — qui est
un lien vers sa fiche — et son **rôle dans cette affaire** : « décideur », « prescripteur »,
« technique », ou tout autre mot que vous avez saisi. Le rôle est **libre** : le produit n'en impose
aucune liste. Lorsqu'aucun rôle n'a été saisi, la place reste vide plutôt que de porter un tiret.
Une personne sans organisation n'affiche aucun lien.

**Rattacher.** Le bouton **« Rattacher un contact »** ouvre, sous la liste, un formulaire à deux
champs : la personne à rattacher, choisie dans une liste, et le rôle, **facultatif**. La liste
n'offre que les personnes **pas encore rattachées** à cette affaire — proposer les autres reviendrait
à proposer un geste que le produit refuserait. Une fois validé, le rattachement apparaît dans la
liste, qui est relue depuis le serveur.

Deux cas sont dits en toutes lettres plutôt que laissés à deviner :

- **toutes les personnes du carnet sont déjà rattachées** : le bloc l'écrit, et n'ouvre pas une
  liste vide ;
- **le carnet de l'espace est vide** : le bloc l'écrit, dit que le contact se crée dans le carnet avec
  « Nouveau contact » ([section 10](#le-carnet-de-contacts)), et propose le lien **Ouvrir le carnet**.

**Détacher.** Chaque ligne porte un bouton **« Détacher »**. Il demande une **confirmation qui nomme
la personne** : le rattachement et le rôle saisi sont perdus, la personne restant au carnet et
pouvant être rattachée de nouveau. Tant que vous n'avez pas confirmé, **rien n'est écrit**.

**Si vous n'avez pas le droit d'écrire sur cette affaire.** Les deux boutons restent visibles et
actifs : le produit ne devine pas vos droits, il vous répond. Un rattachement refusé affiche
**« Vous ne pouvez pas modifier cette affaire. »** sous le formulaire, **sans effacer votre saisie**.
Un détachement refusé, lui, affiche **« Aucun rattachement n'a été retiré. »** : c'est la réponse
exacte du serveur, qui ne distingue pas un refus d'une ligne déjà retirée par quelqu'un d'autre — et
le produit préfère le dire ainsi plutôt qu'annoncer un retrait qui n'a pas eu lieu.

**Corriger un rôle ne se fait pas depuis cette page**, mais depuis la **fiche du contact** : le bouton « Modifier le
rôle » de chaque ligne le corrige d'un seul geste ([section 10.8](#corriger-le-role-d-une-personne-dans-une-affaire)).
Ici, il faudrait détacher puis rattacher.

**Ce que cette page ne fait pas.** Une affaire ne se rattache pas depuis le carnet ni depuis la
fiche d'organisation — le geste part toujours de l'affaire ou de la fiche du contact. Et un
rattachement n'apparaît **pas** dans l'historique de l'affaire ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)).

### 9.8 Les activités d'une affaire : appels, réunions, visios

![Le bloc des activités : un compte rendu déplié, ses participants, et la commande pour consigner](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/activites.jpg)

![L'entrée Temps de la barre latérale](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/temps.jpg)

![Le formulaire d'une activité : son type, sa date, sa durée, son sujet, son compte rendu et ses participants](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/consigner-une-activite.jpg)

![Une activité retirée, qui reste dans la liste à sa date](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/activite-retiree.jpg)

**À quoi cela sert.** Garder la trace de ce qui **a eu lieu** avec le client hors du CRM : un appel, une réunion, une
visio. La « prochaine action » de l'en-tête dit ce qui **vient** ; les activités disent ce qui **s'est passé**.

**Où.** Dans la colonne de gauche de la fiche, **juste après « Contacts de l'affaire »** : le bloc **« Activités »**.
Les activités sont listées de la plus récente à la plus ancienne.

**Ce que chaque ligne montre.**
- Une icône, puis le **sujet**.
- Dessous, le **type en toutes lettres** (Appel, Réunion, Visio), la **date et l'heure** de l'activité, sa **durée**
  si elle a été saisie, et **qui l'a consignée**. La mention « modifiée » paraît si son auteur l'a corrigée depuis.
- Les **participants** : « Avec Léo Marchand, Camille Aubert ». Une activité sans participant n'affiche rien à cette
  place.
- Le **compte rendu**, replié sous « Compte rendu » : cliquez, ou appuyez sur Entrée, pour le lire.

**Consigner une activité.** Le bouton **« Consigner une activité »**, en tête du bloc, ouvre un formulaire dans la
page, sans fenêtre par-dessus :
- **Type** : Appel, Réunion ou Visio. Appel est choisi d'avance.
- **Date et heure** : maintenant, par défaut. Vous pouvez la reculer pour un appel d'hier, mais **pas l'avancer** : une
  activité consignée est une activité qui a déjà eu lieu. Le produit tolère cinq minutes d'avance pour l'horloge de
  votre poste.
- **Durée (minutes)** : facultative, de 1 à 1440. **Elle ne compte pas dans votre temps passé** : votre temps se
  saisit dans « Temps » ([chapitre 28](#le-temps-passe-et-le-cout-du-personnel)), et le formulaire le rappelle.
- **Sujet** : obligatoire, 200 caractères au plus. Tant qu'il est vide, « Consigner » reste grisé.
- **Compte rendu** : facultatif.
- **Participants** : les **contacts liés à cette affaire** et les **membres de l'espace**, à cocher. Un contact qui
  n'est pas lié à l'affaire ne peut pas être choisi : rattachez-le d'abord ([chapitre 9.7](#les-contacts-d-une-affaire-les-rattacher-les-detacher)).

« Annuler », ou la touche Échap, referme le formulaire sans rien écrire.

**Corriger, retirer.**
- **Seul l'auteur corrige** son activité, avec le même formulaire, prérempli. Si vous ne touchez pas à la date, elle
  reste exactement celle d'origine.
- **L'auteur la retire**, et **un administrateur de l'espace** peut retirer l'activité d'une autre personne, sans
  pouvoir la corriger.
- Retirer demande une **confirmation sur la ligne**. Le sujet, le compte rendu et les participants sont effacés, mais
  la ligne reste à sa place : « Activité retirée », ou « Activité retirée par la modération » quand ce n'est pas
  l'auteur qui l'a retirée. Le nom de la personne qui a retiré n'est pas affiché.
- **Une activité retirée ne se rétablit pas.**

**Si vous ne pouvez pas écrire sur cette affaire.** Les boutons restent visibles mais grisés, et le bandeau en tête de
la fiche dit pourquoi ([chapitre 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Vous lisez les activités comme les autres.

**Ce que le produit refuse, et comment il le dit.** Chaque refus s'écrit **dans le formulaire**, en français, et votre
saisie est conservée :
- une date dans le futur ;
- un sujet vide ou trop long ;
- une durée qui n'est pas un nombre entier de minutes entre 1 et 1440 ;
- un participant qui n'est plus lié à l'affaire ;
- une affaire qui ne vous est pas ouverte en écriture.

Si un participant est refusé alors que l'activité, elle, est enregistrée, le bloc le dit sous la liste : l'activité
n'est pas annulée pour autant.

**Dans l'historique de l'affaire.** Chaque activité paraît aussi dans le fil ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)), **à la date où elle a eu
lieu** et non à celle où elle a été saisie : un appel consigné le lendemain s'insère à sa place dans l'histoire. Le fil
montre le type, le sujet, la durée et l'auteur. Le compte rendu et les participants restent dans le bloc.

**Ce qui n'est pas offert.** Aucune planification, aucun rappel, aucune liste de toutes les activités de l'espace.
Le connecteur MCP liste, consigne et corrige les activités d'une affaire
([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant)) ; il ne les retire pas : le retrait reste un
geste de l'écran.

### 9.9 La checklist d'une affaire : les points à cocher

![La checklist d'une affaire : ses points par étape, cochés avec leur auteur, et un point libre en cours de saisie](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/checklist.jpg)

![La checklist d'une affaire dont l'étape ne porte aucun point](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/aucun-point.jpg)

![Les filtres de l'historique, et la ligne Point de checklist coché](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/fil-point-coche.jpg)

![Le déplacement refusé faute de points cochés, avec le lien qui y mène](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/cocher-ces-points.jpg)

**À quoi cela sert.** Dire ce qu'il reste à faire sur une affaire, point par point, et savoir qui l'a fait. Certains
points viennent de l'**étape** où se trouve l'affaire ; d'autres sont **libres**, ajoutés à la main sur une affaire.

**Où.** Dans la colonne de gauche de la fiche, **juste après le formulaire** : le bloc **« Checklist »**. Son titre
porte le compte des points cochés : « 2 sur 3 ». Une affaire sans aucun point affiche « Aucun point pour cette
affaire. », et le champ d'ajout reste offert.

**Ce que le bloc montre.**
- **« Étape Relance »** — les points de l'étape où se trouve l'affaire, en premier. Ils sont ajoutés **automatiquement**
  quand l'affaire entre dans l'étape ; un administrateur les définit pour chaque étape du processus.
- Sous leur propre titre, les points des **étapes déjà traversées** : ils restent, cochés ou non, pour mémoire. Si une
  étape a été supprimée depuis, ses points restent sous « Étape supprimée ».
- **« Points libres »** — ceux que l'on a ajoutés sur cette affaire.
- Un point coché dit **qui l'a coché, et quand** : « Coché par Driss Lemoine, le 26/10/2026 14:05 ».
- Un point **exigé** pour quitter l'étape porte la mention **« Exigé pour passer à Négociation »** : tant qu'il n'est pas
  coché, ce déplacement est refusé.

**Cocher, décocher.** Cliquez sur la case, ou appuyez sur Espace quand elle a le focus. La case bascule tout de suite ;
si le serveur refuse, elle revient à son état et le motif s'écrit sous le point. Tout point se coche et se décoche, qu'il
vienne de l'étape ou qu'il soit libre.

**Ajouter un point libre.** Saisissez son libellé dans **« Nouveau point »**, sous les points libres, puis **« Ajouter »**
ou Entrée. Le champ se vide et garde le focus, pour en ajouter un autre. « Ajouter » reste grisé tant que le champ est
vide. Un libellé fait 200 caractères au plus.

**Retirer un point libre.** Le bouton **« Retirer »** de la ligne le retire aussitôt, sans confirmation : il se
réécrit en un instant. **Un point d'étape ne se retire pas** et n'a pas de bouton : il appartient à l'étape.

**Sur le tableau kanban.** Une carte dont l'étape porte des points montre leur compte, **« 1/2 »**, à côté de son
ancienneté ; tous cochés, la pastille passe au vert. Une carte dont l'étape n'a aucun point ne montre rien. Si vous
glissez une affaire vers une étape alors qu'un point exigé n'est pas coché, le déplacement est refusé et le bandeau
**nomme les points à cocher** : « Ces points de la checklist doivent être cochés avant ce déplacement : Proposition
envoyée ». La carte revient à sa place.

**Dans l'historique de l'affaire.** Chaque cochage et chaque décochage paraît dans le fil ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)), sous le
filtre « Champs » : « Point de checklist coché », avec le libellé du point et son auteur.

**Si vous ne pouvez pas écrire sur cette affaire.** Les cases, « Retirer » et le champ d'ajout restent visibles mais
grisés, et le bandeau en tête de la fiche dit pourquoi ([chapitre 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Vous lisez la checklist comme les autres.

**Définir les points d'une étape** et les points exigés par un déplacement se fait dans l'éditeur de workflows
([section 18.10](#les-checklists-des-etapes-et-les-points-qu-un-chemin-exige)). Le bandeau de refus du tableau porte le lien **« Cocher ces points »**, qui ouvre la fiche sur ce
bloc, le premier point exigé non coché prêt à être coché.

### 9.10 Le tableau kanban d'un channel

![La barre du tableau : Nouvelle affaire et la case qui affiche les affaires en sommeil](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/barre-du-tableau.jpg)

![Le bouton Actions d'une carte du tableau et son menu : les étapes où la déplacer, puis les durées de sommeil](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/actions-de-la-carte.jpg)

![Le bouton Nouvelle affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/nouvelle-affaire.jpg)

![Le formulaire de création d'une affaire : son titre et son modèle](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/formulaire-nouvelle-affaire.jpg)

![La création en cours : le bouton affiche Création…](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/creation-en-cours.jpg)

![Le tableau d'un channel dont toutes les affaires sont en sommeil, avec le geste qui les révèle](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/toutes-en-sommeil.jpg)

![La case Afficher les affaires en sommeil, cochée, au-dessus des colonnes](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/barre-sommeil-board.jpg)

![L'adresse d'un track qui n'existe pas](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/track-introuvable.jpg)

Ouvrir un onglet de channel affiche son **tableau** : une colonne par étape de son workflow, dans
l'ordre de ces étapes.

**Ce que montre une colonne.** Son libellé, le nombre d'affaires qu'elle contient, et le **montant
cumulé** de celles qui en portent un. Une colonne mêlant deux devises n'affiche aucun cumul plutôt
qu'une addition qui n'aurait pas de sens. Une colonne sans affaire le dit — c'est la situation
normale : un workflow de sept étapes est rarement occupé partout.

**Ce que montre une affaire.** Un liseré à la couleur de son étape, son titre — cliquable, il ouvre
sa fiche —, son montant, sa prochaine action, et depuis combien de jours elle est dans cette étape.
Ce dernier repère passe au **rouge** quand le seuil de relance de l'étape est dépassé ; il
n'apparaît pas lorsque l'étape n'en définit aucun. Sous le titre, ses **étiquettes** : trois au plus, puis « +1 »,
« +2 »… qui nomme les autres ([section 9.16](#les-etiquettes-d-une-affaire)).

Une affaire **rattachée aussi à d'autres channels** porte une petite pastille grise, une icône de dossier suivie du
nombre de ces autres channels. Survolée, ou atteinte au clavier, elle les nomme ; elle ne compte que ceux que vous
pouvez lire. La même pastille paraît dans la vue liste, à côté du titre. Pour passer d'un channel à l'autre, ouvrez la
fiche : son bloc des rattachements mène à chacun ([section 9.6](#la-fiche-d-une-affaire-son-en-tete-son-formulaire-et-ce-qu-ils-montrent)).

![Une carte du tableau aussi rattachée à un autre channel, et l'infobulle qui le nomme](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/aussi-rattachee.jpg)

Les affaires **archivées** et celles en **corbeille** n'y figurent pas : le tableau montre l'activité
en cours ([chapitre 9.4](#archiver-n-est-pas-supprimer)). Les affaires **en sommeil** n'y figurent pas non plus, jusqu'à leur
échéance : une case à cocher **« Afficher les affaires en sommeil »**, au-dessus des colonnes, les
ramène — marquées de leur date de réveil ([chapitre 9.13](#mettre-une-affaire-en-sommeil-et-la-retrouver)). Le nombre d'affaires d'une colonne et
son cumul de montants portent sur les cartes **affichées** : ils changent donc avec cette case.

Si toutes les affaires d'un channel dorment, le tableau ne prétend pas qu'il est vide : il annonce
« Toutes les affaires de ce channel sont en sommeil » et propose le geste qui les révèle.

**Créer une affaire.** Le bouton **Nouvelle affaire**, en tête de la barre
au-dessus des colonnes, ouvre un formulaire **dans la page**, sous la barre — pas une fenêtre
par-dessus : le tableau reste visible. Un seul champ, le **titre** ; tout le reste — montant,
responsable, échéance, contacts — se complète ensuite sur la fiche.

- **« Créer » reste grisé tant que le titre est vide** — des espaces seuls ne comptent pas.
- **Partir d'un modèle.** Quand le workflow du channel a au moins un modèle d'affaire, une liste
  **« Modèle »** paraît sous le titre, « Aucun modèle » en tête. Choisir un modèle **remplit le titre s'il est encore
  vide** — jamais par-dessus ce que vous avez tapé —, et l'affaire naît avec la description, le montant, les réponses
  aux questions et les points de checklist du modèle ; les points de l'étape initiale s'y ajoutent comme à toute
  création. Un channel dont le workflow n'a aucun modèle ne montre pas la liste. Les modèles se préparent dans
  **Réglages ▸ Modèles d'affaires** ([section 18.15](#preparer-des-modeles-d-affaires)).
- **L'affaire entre toujours par l'étape initiale** du workflow du channel, quelle que soit la façon
  dont vous avez ouvert le formulaire. C'est le serveur qui la choisit, pas l'écran.
- **Une fois créée, sa fiche s'ouvre** : c'est là que l'affaire se complète.
- **La colonne de l'étape initiale**, quand elle est vide, porte le même geste : **Créer une affaire**.
  Les autres colonnes vides n'en portent pas — une affaire n'y naît pas.
- **Au clavier** : le bouton se rejoint par `Tab`, `Entrée` ouvre le formulaire et y place le
  curseur, `Entrée` crée ; **`Échap`** — ou **Annuler** — referme sans rien créer, et le curseur
  revient au bouton. Pendant l'envoi, le bouton dit « Création… », et ni `Échap` ni Annuler
  n'interrompent l'envoi.
- **Quand le serveur refuse**, la raison s'écrit sous le champ, et ce que vous avez tapé reste en
  place : channel archivé ou mis à la corbeille ; workflow sans étape initiale — avec le lien **Ouvrir
  l'éditeur de workflows**, où l'étape initiale se désigne ; droit d'écriture insuffisant sur ce
  channel ; modèle qui n'est plus proposé — archivé entre-temps. Le bouton est montré à tous les profils : un compte en lecture seule le voit, et le refus
  le lui dit.
- **Un channel sans aucune affaire** l'annonce au-dessus du tableau, avec le geste à faire :
  « Créez la première avec « Nouvelle affaire », au-dessus des colonnes ».

**Faire avancer une affaire : deux gestes, une seule règle.**

- **À la souris**, en faisant glisser la carte vers une colonne. Seules les colonnes vers lesquelles
  un déplacement est **déclaré** dans le workflow acceptent le dépôt ; les autres le refusent
  visuellement, et aucune demande n'est envoyée au serveur.
- **Au clavier**, par le bouton « Actions » de la carte, qui ouvre son menu. La partie
  **Déplacer vers** y liste les déplacements déclarés depuis l'étape courante — et **eux seuls**.
  Lorsqu'une étape n'en propose aucun, le menu s'ouvre quand même et le dit en toutes lettres : il
  porte aussi le geste de sommeil ([chapitre 9.13](#mettre-une-affaire-en-sommeil-et-la-retrouver)), qui, lui, reste disponible.

Les deux gestes passent par le même contrôle du serveur, celui du [chapitre 9.3](#faire-avancer-une-affaire-ce-que-le-produit-autorise-et-ce-qu-il-refuse) : l'écran ne propose
jamais une action que le serveur refuserait, et il ne se substitue jamais à lui.

**Quand un motif est exigé.** Certains déplacements — « Marquer perdu », par exemple — exigent une
raison. L'écran la demande **avant** d'envoyer quoi que ce soit, et l'affaire ne bouge pas tant que
vous ne l'avez pas donnée. **Ce motif est conservé** : il rejoint l'historique de l'affaire, comme un
commentaire à votre nom ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)), et l'écran de saisie le dit. *Cette phrase disait qu'il était
perdu ; il est enregistré depuis que l'historique des affaires existe.*

**Quand le serveur refuse.** L'affaire **retourne exactement à sa place**, et la raison s'affiche :
déplacement non déclaré, droit d'écriture insuffisant, affaire devenue inaccessible, ou **liste des
questions restées sans réponse**, nommées par leur libellé. Un refus que l'écran ne connaîtrait pas
est affiché tel quel, plutôt que traduit à tort.

Pour un track que votre compte ne peut pas lire, cette adresse affiche « Track introuvable ». Sinon,
le tableau réel est atteint et les déplacements consentis sont exécutables depuis le menu ou par
glisser-déposer. Sans connexion, l'adresse mène à l'écran de connexion.

**Archiver le channel, et le retrouver.** Sur la rangée « Tableau » / « Liste » d'un channel, le bouton
« Archiver le channel » le retire des onglets de son track, pour tout l'espace de travail. Rien n'est supprimé : ses
affaires restent intactes, et c'est le même archivage que dans l'arborescence ([section 17.2](#un-channel)). Une
confirmation, sous la rangée, nomme le channel : « Archiver » le fait, « Annuler » ou la touche Échap y renonce. La vue
passe ensuite au channel suivant.

![Le bouton « Archiver le channel », à droite de la bascule « Tableau » / « Liste »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/archiver-le-channel.jpg)

![La confirmation : la question qui nomme le channel, ce que l'archivage fait, « Archiver » et « Annuler »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/confirmer-l-archivage.jpg)

Un track qui a des channels archivés porte, au bout de ses onglets, le groupe « Archivés (1) » : le nombre suit les
channels archivés. Un clic le déplie sur le panneau « Channels archivés de ce track ». Chaque channel y est nommé, avec
la mention « Archivé », et « Désarchiver » le rend aussitôt à sa place dans les onglets, sans confirmation. Un channel
archivé ne s'ouvre pas : pour revoir ses affaires, désarchivez-le. Seuls les administrateurs de l'espace archivent et
désarchivent ; pour les autres membres, les deux commandes restent visibles mais grisées, et l'écran dit pourquoi.

![Le groupe « Archivés (1) » déplié : le panneau des channels archivés et « Désarchiver »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/channels-archives.jpg)

### 9.10 bis Les couloirs d'un tableau

Un **couloir** est une bande horizontale qui traverse les colonnes d'un tableau et y regroupe des affaires : les négociations en cours, celles que vous traitez cette semaine, celles restées sans nouvelle depuis un mois. **Un couloir est purement visuel** : il ne change ni l'étape d'une affaire, ni ses droits, ni ce que sa carte montre. Un channel qui ne porte aucun couloir se rend exactement comme dans la [section 9.10](#le-tableau-kanban-d-un-channel).

**Lire un tableau à couloirs.** Les colonnes restent celles du workflow, avec leur nombre d'affaires et leur montant cumulé, sur **une seule rangée d'en-têtes**. Dessous, chaque couloir est une **bande** : dans chaque colonne, elle ne montre que les affaires du couloir qui sont à cette étape. L'en-tête d'une bande porte son nom, le nombre d'affaires qu'elle retient, l'icône de sa nature — un entonnoir pour un couloir **par règle**, une liste à cocher pour un couloir **par sélection** — et son bouton de menu. Tout en haut, la bande « Hors couloir » réunit les affaires qu'aucun couloir ne retient ; elle n'existe que s'il y en a, et on ne la replie pas. Les nombres de l'en-tête des colonnes restent ceux de **toute la colonne**, bandes confondues.

![Le tableau du channel « Couloirs » : la rangée d'en-têtes des colonnes, la bande « Hors couloir », puis deux couloirs, « À traiter cette semaine » et « Négociations »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/tableau-a-couloirs.jpg)

**Deux sortes de couloirs.** Un couloir **par règle** retient toutes les affaires qui répondent à des critères — une étape, une étiquette, un mot cherché, des champs de l'affaire, ou « Sans activité depuis… jours » — et suit l'affaire quand elle change d'étape ou d'étiquette. Un couloir **par sélection** ne garde que les affaires qu'une personne y a rangées à la main : rien ne l'y met ni ne l'en retire d'elle-même.

**Quand plusieurs couloirs pourraient retenir une affaire**, un seul l'emporte, et elle n'est jamais dans deux bandes : le couloir **par sélection** prime ; à défaut, c'est le premier couloir par règle, dans l'ordre des bandes. Une affaire ne se range que dans **un seul couloir par sélection** par channel : la ranger dans un second la retire du premier, et l'écran le dit avant le geste.

**Un couloir général.** Un couloir peut être défini pour **un channel**, pour **tout le track** ou pour **tout l'espace** : les channels qui l'**importent** le montrent sous les leurs, avec une petite chaîne dans l'en-tête. Le modifier le modifie pour **tous les channels qui l'utilisent**. Le bouton à gauche de l'en-tête **replie** la bande, qui ne montre plus que son en-tête : pour qui écrit les affaires du channel, c'est un état **partagé** — tout le monde voit la bande repliée —, et c'est celui du couloir « Silencieuses depuis 30 jours » de notre exemple, vide parce qu'aucune affaire n'est restée trente jours sans événement.

![Un couloir général importé, « Prioritaires », avec sa petite chaîne, et un couloir replié, « Silencieuses depuis 30 jours », dont le bouton propose de le déplier](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/couloir-importe-et-couloir-replie.jpg)

**Créer un couloir.** Dans la barre du tableau, le bouton « Couloirs » ouvre un menu à trois lignes : « Nouveau couloir par règle… », « Nouveau couloir par sélection… » et « Importer un couloir… ». Il se parcourt au clavier (les flèches, `Entrée`, `Échap`).

![Le bouton « Couloirs » de la barre du tableau et son menu : un nouveau couloir par règle, un nouveau couloir par sélection, importer un couloir](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/menu-couloirs.jpg)

*Par règle.* Le formulaire demande un « Nom » et une « Portée » — « Ce channel », « Tout le track » ou « Tout l'espace » (les deux derniers sont réservés aux administrateurs de l'espace) —, puis les critères : l'« Étape », l'étiquette, un mot cherché, les champs de l'affaire, et « Sans activité depuis… jours ». Une règle sans aucun critère est refusée dès l'écran : elle retiendrait toutes les affaires. Avant d'enregistrer, une phrase sous les critères dit **combien d'affaires de ce channel la règle retient**, relue à chaque changement de critère. « Créer le couloir » enregistre ; l'écran annonce le couloir créé et place la bande sous les autres.

![Le formulaire d'un couloir par règle : le nom, la portée, l'étape « Négociation » et l'aperçu qui annonce trois affaires](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/formulaire-couloir-par-regle.jpg)

*Par sélection.* Une case à cocher apparaît sous chaque carte du tableau, et une barre, collée au bas de la fenêtre, dit combien d'affaires sont sélectionnées ; elle porte le champ « Nom » et « Créer le couloir ». Zéro affaire est permis : le couloir est alors créé vide, et la barre le dit. Quand une carte sélectionnée est déjà rangée à la main dans un autre couloir, la barre le dit **avant** le geste — « 1 de ces affaires quittera son couloir actuel. » — puisque l'affaire n'ira que dans le nouveau. Pendant la sélection, le glisser-déposer d'étape est suspendu : « Le glisser-déposer d'étape est suspendu pendant la sélection. » `Échap` quitte le mode sans rien enregistrer.

![La barre de sélection : deux affaires sélectionnées, l'avertissement sur l'affaire qui quittera son couloir, le nom du couloir à créer](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/selection-d-affaires.jpg)

**Importer un couloir.** « Importer un couloir… » ouvre, sous la barre, la liste des couloirs du **track** et de **l'espace** qui ne sont pas encore dans ce channel : pour chacun, son nom, sa nature (« Par règle » ou par sélection), sa portée (« Du track » ou celle de l'espace), le nombre total de channels qui l'utilisent (jamais un nom) et le bouton « Importer » — un geste par ligne. Le couloir s'ajoute sous ceux du channel. L'import d'un couloir par sélection est refusé si certaines de ses affaires sont déjà rangées dans un autre couloir par sélection de ce channel : l'écran dit combien.

![La liste des couloirs à importer : un couloir par règle, du track, déjà utilisé dans un channel, et son bouton Importer](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/importer-un-couloir.jpg)

**Modifier, ordonner, retirer, supprimer.** Chaque bande a son bouton « Actions du couloir … ». Selon le couloir, son menu propose : « Modifier… » (le formulaire s'ouvre pré-rempli, « Enregistrer » reste éteint tant que rien ne change), « Monter » et « Descendre » (l'ordre des bandes est celui du channel), « Ajouter des affaires… » et « Sortir des affaires… » pour un couloir par sélection, et, pour supprimer, « Supprimer… » (couloir de ce channel) ou « Retirer de ce channel » — **sans** le supprimer ailleurs — et « Supprimer pour tous les channels… » (couloir importé). Une confirmation, sous la barre, nomme le couloir et dit que **les affaires ne sont jamais touchées** ; seule la sélection d'un couloir par sélection est perdue avec lui.

![Le menu d'actions du couloir par sélection « À traiter cette semaine » : modifier, monter, descendre, ajouter des affaires, sortir des affaires, supprimer](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/menu-d-un-couloir-manuel.jpg)

![Le menu d'actions du couloir importé « Prioritaires » : modifier, monter, descendre, retirer de ce channel, supprimer pour tous les channels](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/menu-d-un-couloir-importe.jpg)

**Qui peut quoi.** Tout membre qui lit le channel lit ses couloirs. Qui **écrit les affaires** du channel crée, modifie, ordonne, importe et supprime les couloirs **de ce channel**, range les affaires et replie les bandes pour tous ; seul un **administrateur de l'espace** crée, modifie ou supprime un couloir **du track ou de l'espace**. Les lignes qu'on ne peut pas utiliser restent dans le menu, grisées, avec le motif en tête ; la base refuse aussi ce que l'écran n'offre pas. Un lecteur peut **déplier** une bande repliée pour sa seule session, sans rien changer pour les autres : un couloir vide dit alors « Aucune affaire dans ce couloir ».

![Un couloir vide qu'une lectrice a déplié pour sa session : « Aucune affaire dans ce couloir »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/couloir-vide-deplie-pour-la-session.jpg)

![Le menu « Couloirs » ouvert par une lectrice : ses trois lignes sont grisées, et le motif en tête dit qu'elle consulte ce channel](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/menu-couloirs-lecture-seule.jpg)

Un assistant relié au CRM par le connecteur ([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant)) lit et écrit les mêmes couloirs, avec les mêmes droits que vous.

### 9.11 La vue liste d'un channel

![La vue liste d'un channel : sa barre, ses filtres, le compte des affaires et le tableau](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/vue-liste.jpg)

![La pagination de la vue liste](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/pagination.jpg)

![La vue liste sans résultat pour les filtres, avec le bouton qui les efface](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/aucune-affaire-ne-correspond.jpg)

![Un channel dont aucune affaire n'est éveillée, avec le geste qui affiche les affaires en sommeil](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/aucune-affaire-eveillee.jpg)

![Un channel sans aucune affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/channel-vide.jpg)

![Une page de la liste qui n'existe plus](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/page-disparue.jpg)

![L'adresse d'un track qui n'existe pas, depuis la vue liste](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/track-introuvable-liste.jpg)

À côté du tableau, un channel se lit aussi **en liste**. La bascule **Tableau / Liste**, en haut de
la zone principale, passe de l'une à l'autre ; chaque vue a sa propre adresse.

**À quoi elle sert.** Le tableau répond à « où en est chaque affaire ? ». La liste répond à
« laquelle, parmi toutes, dois-je ouvrir ? ». Elle montre les mêmes affaires — celles qui ne sont
ni archivées ni en corbeille — rangées par leurs propres colonnes plutôt que par le workflow.

**Créer une affaire** depuis la liste : le bouton **Nouvelle affaire** vient en tête de la barre des
filtres, et ouvre le même formulaire que sur le tableau ([chapitre 9.10](#le-tableau-kanban-d-un-channel)) — même titre seul, même étape
initiale, même fiche qui s'ouvre.

**Ce que montre une ligne.** Le titre de l'affaire, qui est un **lien** vers sa fiche ; son **responsable** ; son
étape, en pastille de couleur ; son montant ; sa prochaine action ; et son échéance. Une ligne tient sur
**une seule ligne de texte** : un titre trop long est coupé, et la valeur entière apparaît en
survolant. C'est délibéré — une liste se balaye en diagonale, là où une carte de tableau se lit.

**Une case vide est vide.** Aucun tiret, aucun « non renseigné » : lorsqu'une affaire ne porte pas
de montant ou pas d'échéance, la case reste blanche. Un tiret serait un caractère que rien ne
distingue d'une donnée.

**Trier.** Trois colonnes se trient, en cliquant leur en-tête — ou en l'atteignant au clavier et en
pressant `Entrée` : **Affaire** (par ordre alphabétique), **Montant** (la plus grosse d'abord) et
**Échéance** (la plus proche d'abord). Un second clic inverse le sens. Une affaire sans montant ou
sans échéance se range **toujours en dernier**, dans les deux sens : une case vide n'est pas la plus
grosse affaire du channel.

**Filtrer.** Trois filtres, au-dessus du tableau :

- **Étape** — n'afficher que les affaires d'une étape donnée. Toutes les étapes du workflow sont
  proposées, y compris celles qu'aucune affaire n'occupe ;
- **Rechercher une affaire** — un ou plusieurs mots, cherchés dans le **titre et la description**.
  La recherche part lorsque vous validez, par le bouton ou par `Entrée`, et non à chaque frappe.
  Elle est faite pour le français : une affaire rédigée en anglais peut lui échapper ;
- **Afficher les affaires en sommeil** — une case à cocher, **décochée par défaut**. Les affaires
  mises en sommeil sont rangées hors de la liste jusqu'à leur échéance ; cette case les ramène.
  Voir le [chapitre 9.13](#mettre-une-affaire-en-sommeil-et-la-retrouver).

Le compte affiché à droite — « Affaires : 3 » — est celui des affaires **qui correspondent aux
filtres**, pas celui du channel entier.

**Filtrer sur les champs de l'affaire.** Si votre espace déclare des champs de l'affaire
([section 18.16](#les-champs-communs-a-toute-affaire)), le bouton « Champs de l'affaire » rejoint les filtres. Il ouvre,
sous la barre, un panneau avec un filtre par champ, selon son type : un texte se cherche par « Contient » — sans tenir
compte des majuscules ni des accents ; un champ à choix, par les choix que vous cochez ; un nombre ou un montant, entre
« De » et « À », chacun facultatif ; une date, entre deux jours ; une case, par oui, non ou vide ; une personne ou un
contact, en le choisissant dans la liste des membres ou dans le carnet ; un fichier, renseigné ou vide. Rien ne filtre avant
« Appliquer » ; le panneau reste ouvert pour corriger, et « Fermer » le replie. Le bouton dit combien de ces filtres
sont actifs. Une borne qui n'est pas un nombre est refusée sous son champ. Ces filtres s'inscrivent dans l'adresse comme
les autres ; une **vue sauvegardée** les retient, « Filtres modifiés depuis la vue » paraît dès qu'ils s'en écartent, et
**« Exporter en CSV »** les applique — une date et heure s'y lit à l'heure de votre appareil, comme dans la liste. Tous
les types de champ se filtrent.

![Le panneau « Champs de l'affaire » ouvert sous la barre de filtres : « Contient », les choix, « De » et « À », la case, et « Appliquer »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/filtrer-sur-les-champs.jpg)

**Paginer.** La liste affiche **25 affaires par page**. Les boutons *Page précédente* et *Page
suivante* encadrent le rang courant, écrit en toutes lettres (« Page 2 sur 5 ») ; ils restent
visibles aux extrémités, simplement inutilisables, plutôt que de disparaître.

**Tout est dans l'adresse.** Le tri, les filtres et le rang de page s'inscrivent dans l'adresse de
la page. Recharger la page vous ramène exactement où vous étiez, et l'adresse se partage telle
quelle. Une adresse abîmée à la main — un tri qui n'existe pas, un rang de page trop grand —
retombe sur les valeurs par défaut sans afficher d'erreur.

**Quand la liste ne montre rien.** Trois messages distincts, parce qu'ils n'appellent pas la même
réponse : « Aucune affaire dans ce channel » ; « Aucune affaire ne correspond », qui propose
d'effacer les filtres ; et « Aucune affaire éveillée dans ce channel », qui propose d'**afficher les
affaires en sommeil** — car les affaires endormies étant masquées par défaut, une liste vide n'est
plus la preuve d'un channel vide. Un quatrième existe : si le nombre d'affaires a diminué pendant
que la page était ouverte, une page devenue inexistante affiche « Cette page n'existe plus » et
propose de revenir à la première — jamais un message d'erreur technique.

**« Effacer les filtres » efface tout.** L'étape, la recherche, les filtres de champ **et** l'affichage des affaires
en sommeil reprennent leur valeur par défaut : le bouton rend la vue par défaut, et la vue par
défaut ne montre pas les affaires endormies. Il apparaît donc aussi sur une liste dont la seule
différence est que ces affaires y sont visibles.

**Les vues sauvegardées.** Un jeu de filtres qu'on reprend souvent — « mes affaires en négociation », « le secteur
public, par échéance » — s'enregistre comme une **vue**, et se retrouve en un geste.

- **Choisir une vue.** La liste **« Vue »**, juste après « Nouvelle affaire », propose « Mes vues », puis « Vues de
  l'espace ». Choisir une vue applique ses filtres et son tri, et revient à la première page ; l'adresse de la page porte
  la vue choisie, et se partage telle quelle. « Aucune vue » quitte la vue sans toucher aux filtres. Sans aucune vue sur
  ce channel, la liste « Vue » n'apparaît pas.
- **Filtres modifiés.** Si vous changez un filtre ou le tri après avoir choisi une vue, la vue reste nommée et l'écran
  écrit « Filtres modifiés depuis la vue ». **« Mettre à jour la vue »** remplace alors les filtres de la vue par ceux
  de l'écran. Changer de page ne modifie pas une vue.
- **Enregistrer une vue.** « Enregistrer la vue » ouvre un champ « Nom de la vue », sous la barre : la vue retient les
  filtres et le tri de l'écran, jamais la page. Deux de vos vues ne portent pas le même nom sur un même channel. Une fois
  enregistrée, elle devient la vue choisie.
- **Pour toute l'équipe.** Une vue est **personnelle** : personne d'autre ne la voit. Un administrateur de l'espace peut
  cocher « Publier pour tout l'espace » : la vue paraît alors sous « Vues de l'espace » pour chaque membre qui lit ce
  channel — c'est la façon de partager une revue d'équipe. Une vue publiée ne redevient pas personnelle : on la supprime.
- **Modifier, supprimer.** « Modifier » change le nom, et permet à un administrateur de publier une de ses vues ;
  « Supprimer la vue » la retire sans confirmation — elle se réenregistre en un geste. Les vues de l'espace se modifient
  et se suppriment par les administrateurs ; pour les autres membres, ces commandes sont grisées, avec la raison.
- **Une vue ne contourne aucun droit.** Elle ne fait que remplir des filtres : la liste ne montre jamais que les affaires
  que vous pouvez lire. Une vue dont l'étape ou l'étiquette a été retirée s'ouvre quand même, ce filtre en moins.

![La liste Vue, sans vue choisie, et le bouton qui enregistre une vue](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/selecteur-de-vue.jpg)

![Une vue de l'espace choisie, avec les commandes pour la modifier et la supprimer](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/vue-choisie.jpg)

![Un filtre changé après le choix d'une vue : l'écart est signalé, et la vue peut être mise à jour](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/filtres-modifies.jpg)

![Le panneau d'enregistrement d'une vue : son nom, et la case qui la publie pour tout l'espace](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/enregistrer-la-vue.jpg)

**Exporter la liste.** **« Exporter en CSV »**, au bout de la barre de filtres, télécharge **toutes** les affaires que
les filtres et le tri retiennent — pas seulement la page affichée —, dans le même ordre : le titre, les étiquettes, le
responsable, l'étape, le montant et sa devise, la prochaine action et son échéance, puis l'adresse de la fiche. Le
fichier s'ouvre dans un tableur : encodage UTF-8, point-virgule entre les colonnes ; une cellule qui commencerait par
« = », « + », « - » ou « @ » est précédée d'une apostrophe, pour qu'un tableur ne la prenne pas pour une formule. Il
ne contient que ce que vous pouvez lire, n'est conservé nulle part, et chaque export est inscrit au journal d'audit de
l'espace. Un export porte au plus 5 000 lignes : au-delà, l'écran demande de filtrer d'abord.

![Les boutons d'export et d'import, au bout de la barre de filtres](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/exporter-importer.jpg)

**Importer des affaires.** **« Importer un fichier »**, après « Exporter en CSV », ouvre sous la barre le même panneau en
trois étapes que celui du carnet ([chapitre 10](#le-carnet-de-contacts)) : le fichier, ses colonnes, puis une
vérification qui juge chaque ligne **sans rien écrire**, avant l'import proprement dit et son rapport. Les colonnes d'un export de la
liste sont reconnues d'office : un fichier exporté, retouché dans un tableur, se réimporte tel quel. Les champs sont le
**titre** (obligatoire), l'**étape**, le **responsable**, le **montant**, la **devise**, la **probabilité**, la **prochaine
action**, l'**échéance** et le **contact** ; l'identifiant, les étiquettes et l'adresse de la fiche sont ignorés.

![Le panneau d'import de la vue liste, ouvert sous la barre](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/importer-des-affaires.jpg)

- **L'affaire naît à l'étape nommée**, sans passer par les précédentes : un import est une création, pas un déplacement,
  et les conditions d'une transition ne s'appliquent pas. Sans étape, elle entre à l'étape initiale du workflow.
- **Le responsable** est un membre de l'espace, désigné par son email ou par son nom complet. **Le contact** est désigné par
  son email, et doit déjà figurer au carnet : il est rattaché à l'affaire, sans rôle.
- **Les valeurs s'écrivent comme dans un tableur** : un montant avec espaces et virgule (« 12 500,50 »), une devise en
  trois lettres (EUR par défaut), une probabilité de 0 à 100, une échéance `AAAA-MM-JJ` ou `JJ/MM/AAAA`, avec ou sans
  heure — une date seule vaut 9 h.
- **Une affaire de ce channel qui porte déjà le titre** — majuscules comprises, archivée ou non — **est ignorée**, jamais
  écrasée. Une ligne dont l'étape, le responsable, le contact ou une valeur ne se lit pas est refusée, avec son motif ;
  les autres sont importées.

Le fil de chaque affaire importée commence par « Affaire créée par import », à votre nom ; chaque import est inscrit au
journal d'audit de l'espace, avec ses comptes. La commande suit votre droit d'écrire dans le channel, comme « Nouvelle
affaire » : sans ce droit, elle reste visible mais inactive.

![La première ligne du fil d'une affaire importée : Affaire créée par import, avec la date et le nom de la personne](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/affaire-creee-par-import.jpg)

**Ce que la liste ne fait pas.** En dehors de la création et de l'import, elle **lit** : on n'y modifie, n'y archive et n'y déplace
aucune affaire. Le déplacement est le geste du tableau ([section 9.10](#le-tableau-kanban-d-un-channel)) ; le reste se
fait sur la fiche.

Pour un track que votre compte ne peut pas lire, cette adresse affiche « Track introuvable », comme
pour le tableau. Sinon, la liste réelle est consultable, triable et filtrable. Sans connexion,
l'adresse mène à l'écran de connexion.

### 9.12 L'historique et la discussion d'une affaire

![Le bouton Mentionner, sous le champ de commentaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/mentionner.jpg)

![La ligne Dossier changé dans l'historique d'une affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/dossier-change.jpg)

![La ligne Workflow modifié dans l'historique d'une affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/workflow-modifie.jpg)

![Toutes les familles du fil désactivées : aucun élément pour ces filtres](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/aucun-element-filtres.jpg)

À droite de la fiche d'une affaire — sous le formulaire lorsque l'écran est étroit — se trouve
**Historique et discussion**. C'est **un seul fil**, du plus ancien en haut au plus récent en bas
comme une conversation se lit, où se mêlent deux choses : ce que les gens ont **dit** — les
commentaires — et ce qui est **arrivé** à l'affaire.

**Ce que l'affaire retient d'elle-même.** Chaque fait laisse une trace, écrite au moment où il a
lieu :

| Ce qui s'est passé | Ce que le fil montre |
|---|---|
| L'affaire a été créée | *Affaire créée* |
| Elle a changé d'étape | *Étape franchie*, avec les deux étapes — par exemple « Prospection → Relance ». Chaque étape y porte le nom que le board lui donne : si un administrateur a renommé l'étape dans ce workflow, c'est ce nom qui paraît — « Signature → Réalisation en cours » |
| Son responsable a changé | *Responsable modifié* |
| Elle a été archivée, ou remise en service | *Affaire archivée* / *Affaire désarchivée* |
| Elle a été mise à la corbeille, ou restaurée | *Affaire mise à la corbeille* / *Affaire restaurée* |
| Une réponse de formulaire a été saisie ou changée | *Champ renseigné*, avec le nom du champ |
| Un courrier est arrivé sur l'affaire, ou en est parti | *Message reçu* / *Message envoyé*, avec son objet et son correspondant |
| Un contact a été rattaché à l'affaire, ou détaché | *Contact rattaché* / *Contact détaché*, avec son nom et son rôle |
| Le rôle d'un contact rattaché a changé | *Rôle du contact modifié*, avec l'ancien rôle et le nouveau |
| Un appel, une réunion ou une visio a été consigné ([chapitre 9.8](#les-activites-d-une-affaire-appels-reunions-visios)) | *Appel*, *Réunion* ou *Visio*, avec son sujet, à la date où l'activité a eu lieu ; *Activité retirée* une fois retirée |
| L'affaire a été mise en sommeil, ou réveillée | *Affaire mise en sommeil* / *Affaire réveillée*, avec l'échéance |
| L'affaire est restée trop longtemps dans son étape | *Relance automatique*, avec le retard et le seuil |

**Ces traces ne peuvent être ni fabriquées, ni corrigées, ni effacées.** Personne ne peut en écrire
une à la main — ni un utilisateur, ni un administrateur, ni un compte technique. C'est le serveur qui les écrit, au moment de l'acte. Une fois écrite, une trace ne
peut plus être modifiée par qui que ce soit. Ce que l'historique montre a donc **réellement eu
lieu**, et il dit désormais **qui** l'a fait lorsque l'acte a un auteur : le nom apparaît à côté de
la date. Certaines lignes n'en portent pas, et c'est normal — une relance nocturne n'a pas d'auteur,
c'est un fait de l'horloge.

**Le nom d'un contact rattaché est lu au moment où vous ouvrez le fil**, jamais recopié dans la
trace : si la personne est renommée, l'historique dit son nom d'aujourd'hui plutôt qu'un nom périmé.
Si elle a été supprimée entre-temps, la ligne reste — le geste a bien eu lieu — mais sans nom :
l'historique préfère se taire que d'inventer.

**Une action qui ne change rien ne laisse rien.** Réenregistrer une réponse identique, ou
réattribuer une affaire à la personne qui en est déjà responsable, n'ajoute aucune ligne au fil.

**Filtrer le fil.** Six bascules le trient par famille : *Discussion*, *Activités*, *Étapes*, *Champs*,
*Organisation*, *Cycle de vie*. Toutes sont actives à l'ouverture, et le nombre porté par chacune
compte ce que l'affaire contient — il ne bouge pas quand vous éteignez la famille. Éteindre tout
affiche « Aucun élément pour ces filtres », qui ne se confond pas avec « Aucun événement pour le moment » : le
premier dit que vous filtrez, le second qu'il n'y a rien. **Rien n'est retenu** : rouvrir la fiche
rétablit le fil complet, et aucune préférence n'est enregistrée sur votre appareil.

**La barre de filtres n'apparaît que s'il y a quelque chose à filtrer.** Sur une affaire dont le
fil est vide, elle est absente : six bascules affichant « 0 » au-dessus de « aucun événement pour
le moment » seraient un contrôle sans objet.

**Les changements de contexte sont nommés.** Lorsqu'une affaire change de dossier ([chapitre 9.14](#ranger-une-affaire-dans-un-autre-dossier)),
le serveur écrit une trace **« Dossier changé »**. Lorsqu'un administrateur remappe toutes les
affaires d'un dossier vers un autre processus, le fil dit **« Workflow modifié »**. Il ne donne pas
les noms avant/après : la vue ne résout pas ces noms historiques et n'en invente aucun.

**Qui peut écrire.** Toute personne qui a le droit d'**écrire** dans le channel de l'affaire. Un
compte en consultation seule **lit** la discussion sans pouvoir y ajouter quoi que ce soit : la
demande est refusée par le serveur, et l'écran l'explique. Ce n'est pas le bouton qui décide — il
est toujours là — mais le serveur, et lui seul.

**Écrire un commentaire.** Le champ se trouve sous le fil. Le bouton *Publier* reste indisponible
tant que le champ est vide ou ne contient que des espaces. Un commentaire fait au plus **10 000
caractères**. Si la publication est refusée, **votre texte reste dans le champ** : vous n'avez rien
à ressaisir. Après une publication réussie, le curseur **revient dans le champ**, prêt pour le
message suivant — vous n'avez pas à retraverser la page pour reprendre la parole.

**Corriger et supprimer vos commentaires.** Le serveur n'autorise la **correction** d'un commentaire
qu'à **son auteur**, et à personne d'autre — administrateur compris. C'est une règle de fond et non
une précaution : réécrire le propos d'un autre ne serait pas de la modération, ce serait lui faire
dire ce qu'il n'a pas dit. Les deux gestes de l'auteur sont offerts par l'écran.

**La suppression, elle, est aussi ouverte aux administrateurs du workspace depuis le 2026-08-14** —
afin qu'un propos déplacé puisse être retiré. Un administrateur peut **retirer** un commentaire, il
ne peut pas le **modifier**, et le retrait laisse une trace nominative : le serveur enregistre qui
a supprimé, et non seulement quand.

Placez le pointeur sur **votre** commentaire, ou atteignez-le avec la touche `Tab` : deux actions
apparaissent, *Modifier* et *Supprimer*. Elles ne s'affichent que sur vos propres commentaires,
parce qu'elles n'aboutiraient sur aucun autre.

**Si vous êtes administrateur du workspace**, le commentaire d'une autre personne vous offre une
action, et **une seule** : *Supprimer*. Vous n'y verrez jamais *Modifier* — réécrire le propos d'un
collègue n'est pas de la modération, et le serveur le refuse quel que soit votre rôle. La demande de
confirmation est différente de celle de vos propres commentaires : elle rappelle que le commentaire
appartient à quelqu'un d'autre, et que **le retrait sera enregistré sous votre nom**.

Un commentaire ainsi retiré affiche *Commentaire retiré par la modération*, là où celui que son
auteur a supprimé lui-même affiche *Commentaire supprimé*. La distinction se lit donc sans avoir à
demander à personne. **Le nom de la personne qui a retiré n'est pas affiché** : le produit dit qu'un
tiers est intervenu, pas qui. La trace nominative existe côté serveur.

Si vous n'êtes pas administrateur, le commentaire d'une autre personne ne vous offre aucune action :
ce n'est pas un bouton masqué par prudence, c'est un geste qui n'aboutirait pas.

*Modifier* remplace le texte par un champ, curseur placé à la fin, prêt à continuer votre phrase.
*Enregistrer* applique la correction, *Annuler* l'abandonne sans rien changer. Un commentaire
corrigé porte ensuite la mention *modifié*, avec sa date en infobulle. Cette mention n'est pas
décidée par l'écran : le serveur la pose lui-même dès que le texte change, et il n'y a donc aucun
moyen de corriger un commentaire sans que cela se voie.

*Supprimer* **demande d'abord confirmation**, en nommant ce qui va être perdu. Rien n'est effacé
tant que vous n'avez pas choisi *Supprimer définitivement* ; *Conserver* referme la demande. **La
suppression est définitive.** Un commentaire supprimé garde sa place dans la conversation, pour
qu'on voie qu'un tour de parole a existé, mais **son texte est détruit** : il n'est pas seulement
masqué, il n'est plus enregistré nulle part et rien ne permet de le retrouver. Il ne peut alors
plus être ni corrigé, ni restauré — les deux actions disparaissent, et la mention *Commentaire
supprimé* prend la place du texte.

**Si vos droits ont changé pendant que la fiche était ouverte**, le serveur refuse le geste sans
erreur visible : l'écran vous dit alors que rien n'a été modifié, plutôt que d'afficher une
correction qui n'a pas eu lieu.

**Le fil se met à jour tout seul, pour la discussion seulement.** Un commentaire publié par un
collègue apparaît sans que vous rechargiez la page — et seulement chez les personnes qui ont accès à
l'affaire. Une suppression se propage de la même façon. **Les faits, eux, ne s'affichent pas
d'eux-mêmes** : un déplacement effectué par un collègue pendant que vous regardez la fiche
n'apparaît qu'au prochain chargement.

**Ce que le fil ne fait pas encore.**

- **On lit, on filtre, on ne fait rien d'autre** : aucune action n'est proposée depuis une ligne
  d'historique.
- **Le motif d'un déplacement** n'est pas recopié dans la ligne d'historique : quand un chemin exige un motif, il est
  conservé une fois, comme un commentaire de la discussion.
- **Aucune recherche, aucun regroupement par jour, aucun export** du fil.
- **Écrire « @ » et un nom dans le texte ne prévient personne** : on prévient un collègue par la commande
  « Mentionner » du composeur ([section 5.5](#mentionner-quelqu-un-dans-un-commentaire)).
- **La mise en forme n'est pas interprétée** : le texte est affiché tel qu'il a été saisi, retours à
  la ligne compris, sans gras ni liens cliquables.
- **Un retrait par la modération n'apparaît pas dans l'historique** : le fil montre la pierre
  tombale du commentaire, il n'ajoute aucune ligne d'événement pour le retrait.

Après connexion, le composeur publie réellement le commentaire si votre compte peut écrire dans
le channel. Un profil en lecture seule reçoit un refus explicite et conserve son texte saisi.

### 9.13 Mettre une affaire en sommeil, et la retrouver

![Le panneau de sommeil : les échéances usuelles, ou une autre échéance à saisir](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/panneau-sommeil.jpg)

![Le titre d'une affaire endormie, avec la date de son réveil](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/en-sommeil.jpg)

![La case cochée, et une carte endormie qui reparaît dans sa colonne](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/afficher-les-affaires-en-sommeil.jpg)

![Le compte des affaires de la vue liste](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/compte-de-la-liste.jpg)

Certaines affaires n'attendent rien de vous avant plusieurs semaines : un client qui rappellera
après ses congés, une décision reportée au prochain comité. Les laisser dans le tableau et dans la
liste les fait relire chaque jour pour rien. Le **sommeil** les range jusqu'à une échéance que vous
choisissez, sans les archiver et sans rien leur retirer.

**Endormir une affaire, depuis sa fiche.** Le bouton **Mettre en sommeil** ouvre un petit panneau
qui propose quatre échéances usuelles — *Demain*, *Dans trois jours*, *La semaine prochaine*, *Le
mois prochain* — et une échéance libre, à saisir. L'affaire porte alors, à côté de son titre, la
mention **« En sommeil jusqu'au … »**.

**Ou depuis le tableau, sans quitter l'écran.** Le bouton **Actions** d'une carte ouvre son menu,
qui porte deux parties : les déplacements déclarés, puis **Sommeil**. Les quatre mêmes échéances y
sont proposées directement. La carte **quitte alors le tableau** — c'est tout l'intérêt du geste :
ranger une affaire sans changer d'écran — et le compteur de sa colonne suit.

L'**échéance libre**, elle, ne se saisit que depuis la fiche : une carte de tableau est trop étroite
pour un champ de date. Sur une affaire endormie que la case « Afficher les affaires en sommeil »
ramène, ce même menu porte **Réveiller** à la place des quatre échéances.

Quand vous lisez cette affaire sans avoir le droit de l'écrire, le geste est grisé et un bandeau
en tête de l'onglet dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Si le serveur refuse malgré tout — vos droits ont
changé entre-temps —, **le menu reste ouvert** et la raison s'affiche dessous, mot pour mot celle de
la fiche.

Une échéance **déjà passée** est refusée, et le message le dit sous le champ sans effacer votre
saisie. Une affaire peut être **à la fois archivée et endormie** : les deux mentions coexistent, car
elles ne disent pas la même chose.

**La réveiller.** Sur une affaire endormie, le même emplacement porte **Réveiller**. Le geste est
immédiat, sans confirmation : il n'y a rien à perdre, l'affaire redevient simplement visible.
Réveiller une affaire qui ne dormait pas ne produit rien — ce n'est pas une erreur, c'est un état
déjà atteint.

**Ce que le sommeil change dans les deux vues.** Une affaire endormie **sort du tableau et de la
liste** aussi longtemps que son échéance est future. C'est tout l'intérêt du geste : sans cela,
l'endormir ne changerait rien pour vous.

Elle n'est pour autant jamais perdue. Une case à cocher **Afficher les affaires en sommeil** — au
dessus des colonnes du tableau, et dans les filtres de la liste — les ramène d'un clic. Rendues
visibles, elles sont **marquées** d'une petite pastille portant l'icône de lune et leur date de
réveil, pour que vous ne les confondiez pas avec les autres.

**Le choix suit la vue.** Ce réglage s'inscrit dans l'adresse de la page : recharger vous ramène au
même état, l'adresse se partage telle quelle, et passer du tableau à la liste — ou l'inverse — le
conserve. Vous n'avez donc à le demander qu'une fois.

**Une échéance passée n'est plus un sommeil.** Le produit n'a besoin d'aucun réveil automatique :
dès que l'échéance est dépassée, l'affaire redevient visible partout, sans pastille et sans que
personne ait à intervenir. Sa date reste inscrite dans son historique, mais elle ne la range plus.
Rien ne clignote pour autant à la seconde près : la mention disparaît au prochain affichage de
l'écran, et une échéance de sommeil se compte en jours.

**L'historique garde les deux gestes.** Le fil de l'affaire nomme **« Mise en sommeil »** et
**« Réveil »**, avec l'échéance concernée. Comme tout le fil, ces lignes ne s'effacent pas
([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)).

**Les compteurs suivent ce que vous voyez.** Le nombre d'affaires d'une colonne du tableau, le total
de montants qui l'accompagne et le compte « Affaires : n » de la liste portent sur les affaires
**affichées** : ils changent donc lorsque vous cochez la case. Une colonne annonce ce qu'elle
montre, sinon son compteur désignerait des cartes introuvables à l'œil.

**Ce que le sommeil n'est pas.** Ce n'est ni une archive, ni une suppression, ni une permission : une
affaire endormie se déplace, se modifie et se commente exactement comme une autre, et toute personne
qui pouvait la lire peut encore la retrouver. Le sommeil **range**, il ne protège pas.

**Les fils de messagerie dorment aussi**, depuis l'inbox ([section 12.2](#l-inbox-lire-et-trier-le-courrier-recu)).
La **vue liste** n'offre pas le geste : elle laisse la case d'affichage et le lien vers la fiche.

### 9.14 Ranger une affaire dans un autre dossier

![Un changement de dossier, tel que l'historique de l'affaire l'inscrit](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/dossier-change-dans-le-fil.jpg)

Une affaire peut **changer d'onglet** — de dossier. Le geste répond à une situation banale : une
affaire a été ouverte au mauvais endroit, ou elle a changé de nature et relève désormais d'une
autre activité.

Ce n'est pas un déplacement d'étape ([chapitre 9.3](#faire-avancer-une-affaire-ce-que-le-produit-autorise-et-ce-qu-il-refuse)), et les deux ne se confondent pas : l'un fait
avancer une affaire **dans** son processus, l'autre la fait changer **de** dossier — et donc, si le
dossier d'arrivée suit un autre processus, **de processus**.

**Ce que le produit vérifie avant d'accepter :**

| Ce qui est vérifié | Ce que vous voyez si cela bloque |
|---|---|
| L'affaire existe, vous y avez accès, et elle n'est **ni archivée ni en corbeille** | « affaire introuvable » |
| Vous avez le droit d'**écrire** dans son onglet d'origine | « accès refusé » |
| L'onglet d'arrivée existe et vous y avez accès | « dossier introuvable » |
| Vous avez le droit d'**écrire** dans l'onglet d'arrivée | « accès refusé » |
| L'onglet d'arrivée n'est pas celui où l'affaire se trouve déjà | « c'est déjà son dossier » |
| Si le processus change, l'**étape d'arrivée est choisie explicitement** | « choisissez l'étape d'arrivée » |
| L'étape choisie appartient bien au processus du dossier d'arrivée | « cette étape n'est pas dans ce workflow » |
| Si des réponses de formulaire seraient perdues, **vous l'avez accepté** | « des réponses seraient perdues », suivi de leur nombre |

**L'étape d'arrivée n'est jamais devinée, et c'est délibéré.** Deux processus peuvent porter une
étape du même nom sans qu'elle veuille dire la même chose ; choisir à votre place la première du
graphe, ou celle qui porte le même nom, produirait un rangement qui *paraît* juste. Quand le
processus **ne change pas**, l'affaire garde son étape et vous n'avez rien à choisir — la préciser
reste possible, c'est alors un changement de dossier **et** de colonne en un geste.

**Les réponses au formulaire sont perdues quand le processus change.** Une réponse répond à la
question d'un processus donné ; changer de processus la laisse sans question. Le produit **refuse**
plutôt que de détruire en silence, et le refus dit **combien** de réponses seraient perdues. Il faut
accepter explicitement la perte pour que le rangement ait lieu. Rien n'est perdu lorsque le
processus reste le même.

**La mémoire, elle, survit à la donnée.** Les réponses disparaissent de la fiche ; les traces
*Champ renseigné* qu'elles ont laissées dans l'historique restent, avec leurs dates ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)).
Rien ne peut effacer l'historique d'une affaire.

**Deux effets accompagnent le rangement.** L'affaire est placée **en fin** de la colonne d'arrivée,
comme pour un déplacement d'étape. Sa date d'**entrée dans l'étape** n'est remise à zéro **que si
l'étape change** : ranger une affaire dans un autre dossier sans la faire avancer ne doit pas faire
croire qu'elle vient d'entrer dans son étape — sans quoi une affaire en négociation depuis trois
semaines paraîtrait y être entrée à l'instant.

**Une trace est écrite.** Le rangement laisse un événement **« Dossier changé »** dans
l'historique de l'affaire, y compris lorsque personne ne passe par l'application. Le fil ne nomme
pas les dossiers avant/après, car il ne résout pas leurs noms historiques ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)).

**Ce rangement ne se fait pas encore depuis l'écran** : aucune commande de la fiche ne le propose.

### 9.15 Mettre une affaire à la corbeille

![La confirmation de mise à la corbeille d'une affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/confirmation.jpg)

![L'affaire mise à la corbeille, avec les liens vers son channel et vers la corbeille](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/mise-a-la-corbeille.jpg)

![La mise à la corbeille restée sans effet, faute de droit d'écrire dans l'affaire](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/corbeille-refusee.jpg)

![L'adresse d'une affaire qui n'existe plus](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/card-introuvable-corbeille.jpg)

![Le filtre Cycle de vie de l'historique](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/cycle-de-vie.jpg)

**Où.** En bas de la colonne de gauche de la fiche, sous le formulaire : le bouton **« Mettre à la
corbeille »**. C'est le seul endroit d'où une affaire se retire — ni le tableau kanban ni la vue
liste ne l'offrent, et ce n'est pas un oubli : le menu d'une carte du tableau porte les gestes qui
se défont d'eux-mêmes — un déplacement, une mise en sommeil —, et un retrait y serait d'une autre
nature.

**Ce que le produit demande avant d'agir.** Une confirmation, sous le formulaire, qui **nomme
l'affaire** et rappelle ce que le geste fait : elle quitte le tableau, la vue liste et la recherche,
sans être supprimée, et se restaure depuis la corbeille. Tant que vous n'avez pas confirmé, **rien
n'est écrit**. « Annuler » referme la confirmation et vous rend le bouton — au clavier aussi.

Contrairement au retrait d'un track ou d'un channel ([chapitre 17](#administrer-l-arborescence-tracks-et-channels)), **aucun décompte n'accompagne la
question** : une affaire ne porte pas d'objet qui deviendrait inaccessible avec elle.

**Ce que vous voyez ensuite.** L'écran est remplacé par un message qui dit que l'affaire est à la
corbeille, avec deux chemins : **revenir au channel**, ou **ouvrir la corbeille** pour l'y retrouver
et la restaurer ([chapitre 20](#la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre)). Il ne dit pas « Card introuvable » : l'affaire existe, vous venez
de la retirer.

**Trois réponses sont possibles, et l'écran les distingue** :

| Ce que vous voyez | Ce qui s'est passé |
|---|---|
| Le message « Affaire mise à la corbeille » | Le retrait est enregistré, et votre nom avec lui |
| « Aucune modification : votre compte ne peut pas écrire dans cette affaire. » | Votre compte lit l'affaire mais n'a pas le droit d'y écrire. **Rien n'a changé** |
| « Votre compte n'a pas le droit de retirer cette affaire. » | Le serveur a refusé explicitement |

**Le bouton est grisé si vous ne pouvez pas écrire sur l'onglet**, et la fiche dit pourquoi
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). La règle reste celle du serveur : si vos droits changent entre l'ouverture de la fiche
et le clic, c'est sa réponse, ci-dessus, qui s'affiche.

**Qui peut le faire.** Toute personne ayant le droit d'**écrire** sur l'onglet de l'affaire — ce
n'est pas réservé à une administratrice, contrairement au retrait d'un track ou d'un channel. Une
personne en lecture seule obtient la deuxième réponse du tableau ci-dessus.

**Le retrait est inscrit dans l'historique de l'affaire** ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)), sous « Cycle de vie »,
avec son auteur et sa date. Vous le relisez après restauration.

### 9.16 Les étiquettes d'une affaire

**À quoi elles servent.** Une étiquette qualifie une affaire d'un mot commun à toute l'équipe — « Prioritaire », « Secteur
public », « Partenaire » —, pour la reconnaître d'un coup d'œil et retrouver toutes celles qui la portent. Une étiquette
appartient à l'affaire, et non à un dossier : elle la suit dans tous ses channels.

**Où elles se voient.** En pastilles de couleur, chacune avec son nom : sous le titre de la fiche ; sous le titre de la
carte du tableau, trois au plus, puis « +1 », « +2 »… dont l'infobulle nomme les autres ; dans la colonne
**« Étiquettes »** de la vue liste, toutes.

**Poser ou retirer une étiquette.** Sur la fiche, le bouton **« Étiquettes »**, à côté de « Mettre en sommeil », ouvre la
liste des étiquettes de l'espace, une case par étiquette. Cocher pose l'étiquette, décocher la retire : chaque case
s'enregistre aussitôt. Si l'enregistrement est refusé, la case revient, et la raison s'écrit dessous. Une étiquette
**archivée** encore posée sur l'affaire reste dans la liste, cochée : elle peut être retirée, mais plus posée à nouveau.
**« Fermer »**, ou la touche Échap, referme la liste. L'historique de l'affaire garde chaque pose et chaque retrait, avec
le nom de la personne ([section 9.12](#l-historique-et-la-discussion-d-une-affaire)).

![La liste des étiquettes de l'affaire : une case par étiquette, une cochée, et le bouton qui la ferme](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/poser-une-etiquette.jpg)

**Filtrer la vue liste.** La liste **« Étiquette »** de la barre de filtres ne montre que les affaires qui portent
l'étiquette choisie ; « Toutes les étiquettes » retire le filtre, comme « Effacer les filtres ». Le filtre est gardé
dans l'adresse de la page.

![La liste Étiquette de la barre de filtres, sur Toutes les étiquettes](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/filtre-etiquette.jpg)

![Le filtre posé sur une étiquette, avec le bouton qui efface les filtres](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/filtre-pose.jpg)

**Préparer les étiquettes.** **Réglages ▸ Étiquettes**, après « Modèles d'affaires », tient la liste des étiquettes de
l'espace.

![L'index des réglages : l'entrée Étiquettes, sous Modèles d'affaires](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/entree-etiquettes.jpg)

![Réglages, Étiquettes : la liste des étiquettes de l'espace, avec leurs commandes](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/reglages-etiquettes.jpg)

- **« Nouvelle étiquette »** ouvre une fiche : le **nom**, jusqu'à quarante caractères, et la **couleur**, à choisir
  parmi « Bleu », « Vert », « Jaune », « Rouge » et « Gris ». « Enregistrer » la pose ; « Annuler » ou Échap referme.
- **« Modifier »** change le nom ou la couleur ; les affaires qui la portent suivent aussitôt.
- **« Archiver »** retire l'étiquette des propositions, sans confirmation : les affaires qui la portent la gardent,
  marquée comme archivée. **« Afficher les archivées »** la ramène dans la liste, avec **« Désarchiver »**. Archiver
  libère son nom.
- Deux étiquettes non archivées ne portent jamais **le même nom**, majuscules comprises : l'écran le dit sous le champ
  et garde votre saisie.

![La fiche d'une nouvelle étiquette : son nom et sa couleur, à choisir parmi cinq](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/nouvelle-etiquette.jpg)

![Les étiquettes archivées affichées, l'une avec la commande qui la désarchive](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/etiquette-archivee.jpg)

**Qui peut le faire.** Préparer les étiquettes est réservé aux **administrateurs de l'espace** ; les autres voient
l'entrée des réglages grisée. Poser ou retirer une étiquette est ouvert à quiconque peut modifier l'affaire ; pour les
autres, le bouton de la fiche est grisé, avec la raison
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).

### 9.17 Rattacher une affaire à plusieurs channels

Une même affaire peut vivre dans **plusieurs channels** à la fois : une vente suivie par l'équipe commerciale et sa
réalisation suivie par l'équipe de production, par exemple. Chaque channel où elle se trouve est un **rattachement**.
Ce qui est **commun** à tous ses rattachements : le titre, la devise, les contacts, les activités, les recettes, les
coûts, le temps passé, les mails et le fil. Ce qui est **propre** à chacun : l'étape, les réponses du formulaire, le
responsable, le montant, la prochaine action, le sommeil, l'archivage, la checklist et la relance automatique.

L'affaire paraît dans le tableau et la vue liste de chacun de ses channels, à l'étape de **ce** rattachement
([section 9.10](#le-tableau-kanban-d-un-channel)). Vous ne voyez que les rattachements aux channels que vous pouvez
lire : rien ne vous signale ceux des autres.

**Une affaire rattachée à plusieurs channels a une fiche dans chacun.** L'adresse de la fiche nomme un track et un
channel : l'étape, le formulaire, le responsable, le montant, la prochaine action, le sommeil, la checklist et la relance
qu'elle montre sont ceux du rattachement à **ce** channel. Le titre, les contacts, les activités, les recettes, les
coûts, le temps, les mails et le fil sont communs à toutes ses fiches. Si l'adresse nomme un channel auquel l'affaire
n'est pas rattachée — ou que vous ne lisez pas —, la fiche affiche « Cette affaire n'est pas rattachée à ce channel » et
propose un lien vers chacun de ses rattachements que vous lisez. Le produit ne choisit pas pour vous : vous ouvrez celui
que vous visiez.

![L'adresse d'un channel où l'affaire n'est pas rattachée : un lien vers chacun de ses rattachements](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/pas-rattachee-ici.jpg)

**Le bloc « Rattachements »**, sous l'en-tête, liste les channels de l'affaire que vous lisez. Celui de la fiche porte la
mention « fiche ouverte » ; chacun des autres est un lien vers sa fiche, suivi de son étape, de son responsable — ou
de la mention qu'il n'en a pas —, de son montant, et des pastilles « Archivé » ou « En sommeil » s'il y a lieu. Chaque ligne porte
**« Archiver »**, ou **« Désarchiver »** pour un rattachement archivé : le geste n'archive que ce rattachement, l'affaire
reste visible dans ses autres channels, et il s'annule d'un clic. Il faut pouvoir modifier les affaires du channel
concerné ; sinon la commande reste visible mais inactive, et une phrase en tête du bloc dit pourquoi.

![Le bloc « Rattachements » : la fiche ouverte, et l'autre rattachement, archivé, en lien avec son étape](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/rattachements.jpg)

**« Rattacher à un channel »**, sous la liste, rattache l'affaire à un autre channel : choisissez-le dans la liste —
elle propose les channels ouverts que vous pouvez modifier et où l'affaire n'est pas encore —, puis « Rattacher ».
L'affaire entre dans ce channel à l'étape initiale de son workflow, sans responsable ni montant, et sa fiche s'ouvre à
l'adresse de ce nouveau rattachement, où vous les réglez. Pour rouvrir un rattachement archivé, utilisez « Désarchiver »
sur sa ligne. Rattacher demande de pouvoir modifier l'affaire et le channel choisi ; sinon la commande reste inactive, ou
le produit dit pourquoi il refuse.

![Le formulaire « Rattacher à un channel » : la liste des channels, « Rattacher » et « Annuler »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/rattacher.jpg)

**« Retirer »**, sur une ligne, supprime ce rattachement — ce n'est pas archiver : son étape, son responsable, son
montant, sa prochaine action et les réponses de son formulaire sont perdus, et l'affaire quitte ce channel. Une
confirmation le dit et nomme le rattachement ; « Retirer le rattachement » l'exécute, « Annuler » renonce. Seuls les
administrateurs de l'espace retirent un rattachement, et jamais le dernier d'une affaire : la commande reste alors
inactive, avec la raison en tête du bloc. Retirer le rattachement de la fiche ouverte vous emmène à la fiche d'un
rattachement restant. Le fil de l'affaire garde la trace des deux gestes : « Rattachée à un channel » et
« Rattachement retiré ».

![La confirmation du retrait, qui nomme le rattachement et ce qui est perdu](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/retirer.jpg)

![Le fil de l'affaire : « Rattachée à un channel » puis « Rattachement retiré »](manuel/images/l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre/fil-rattachements.jpg)

**Ailleurs dans le produit.** Le temps passé et la rentabilité d'une affaire partagée paraissent sous chacun de ses
channels, mais ne comptent qu'une fois dans les totaux ([section 28.4](#le-rapport-mensuel),
[section 29.3](#l-ecran-rentabilite)). Son courrier vit dans un seul dossier de la messagerie, hors de l'arborescence
des tracks ([section 12.2](#l-inbox-lire-et-trier-le-courrier-recu)). Une relance automatique s'arme sur un rattachement et en emploie
l'étape et le montant ([chapitre 16](#enchainer-des-relances-les-sequences)).

### 9.18 Ce qui n'est pas encore offert

- **Le choix du nombre de lignes par page** : la liste en affiche vingt-cinq, et cela ne se règle pas.
- **La recherche de la vue liste** est bornée au channel ouvert ; la recherche de l'en-tête cherche partout
  ([chapitre 4](#retrouver-n-importe-quoi-la-recherche)).
- **Le réordonnancement d'une affaire dans sa colonne** : le déplacement change d'étape, pas de rang.
- **Le rangement d'une affaire dans un autre dossier depuis l'écran** : la règle existe et le
  serveur l'applique ([section 9.14](#ranger-une-affaire-dans-un-autre-dossier)), mais aucune commande ne le propose.
- **Les documents** : une affaire ne porte pas de documents propres ; les pièces jointes de son courrier se trouvent
  avec ses messages ([chapitre 12](#l-inbox-lire-trier-et-repondre)).

## 10. Le carnet de contacts

L'entrée **Contacts** de la barre latérale ouvre le **carnet** de votre espace de travail : les
personnes avec qui vos affaires se traitent, et l'organisation à laquelle chacune appartient.

![Le carnet de contacts : la liste des personnes, leur organisation, leur fonction et leurs coordonnées](manuel/images/le-carnet-de-contacts/carnet.jpg)

Le carnet a **deux onglets**, en tête de page : **Contacts**, la liste des personnes, et
**Organisations**, la liste des organisations (voir plus bas). Chaque onglet a sa propre adresse :
vous pouvez l'ajouter à vos favoris ou la partager.

Le carnet se présente en tableau, une ligne par contact, rangé par nom :

| Colonne | Ce qu'elle porte |
|---|---|
| Nom | Le nom complet de la personne. Il est toujours renseigné. **C'est un lien** : il ouvre la fiche de ce contact |
| Organisation | L'organisation à laquelle la personne appartient, lorsqu'elle en a une. **C'est un lien** : il ouvre la fiche de cette organisation |
| Fonction | Sa fonction, par exemple « Directeur achats » |
| Email | Son adresse, lorsqu'elle est connue |
| Téléphone | Son numéro, lorsqu'il est connu |

**Si vous êtes membre de plusieurs espaces**, le carnet rassemble les contacts de tous, et une dernière colonne, **Espace**,
dit celui de chaque personne : deux homonymes de deux espaces s'y distinguent. Le bouton **Espace**, au-dessus du tableau,
n'en garde que certains (« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)). Les commandes de
création, d'export et d'import agissent, elles, dans l'espace où vous vous trouvez, et la rangée des commandes écrit son
nom à leur suite, comme le formulaire de création.

**Une cellule vide veut dire « pas renseigné », et rien d'autre.** Le carnet n'écrit ni tiret ni
« non renseigné » : un contact peut n'être qu'un nom et un téléphone, et c'est un cas ordinaire, pas
une donnée manquante à corriger.

**Qui voit quoi.** Tout membre de l'espace de travail lit le carnet, y compris un compte en lecture
seule. Une ligne que votre compte n'a pas le droit de lire n'apparaît simplement pas, et c'est la
règle générale du produit — un refus se manifeste par l'absence de donnée,
jamais par un message d'erreur technique.

**Ce que le carnet ne fait pas encore, et c'est dit plutôt que laissé à deviner.** Il permet de
**créer** un contact, mais ni de le modifier ni de le supprimer : ces deux gestes vivent sur la
**fiche** du contact, et non sur une ligne du carnet — on ne pose pas un geste irréversible au bout
de chaque ligne d'une liste que l'on parcourt. Cliquer sur un email n'ouvre pas votre logiciel de
messagerie. Il n'y a pas non plus de recherche ni de filtre : le carnet affiche l'ensemble des
contacts de l'espace.

**Exporter le carnet.** **« Exporter en CSV »**, à côté de « Nouveau contact », télécharge le carnet entier dans un
fichier que s'ouvre un tableur : une ligne par contact, avec son organisation et le domaine de celle-ci. Le fichier est
préparé dans votre navigateur et n'est conservé nulle part. Un contact anonymisé y figure tel qu'il est, sans
coordonnées. Chaque export est inscrit au journal d'audit de l'espace, avec le nombre de lignes, jamais leur contenu. Au-
delà de 5 000 contacts, l'export n'est pas possible d'un seul tenant, et l'écran le dit.

![Le bouton d'export du carnet en CSV, à côté du bouton Nouveau contact](manuel/images/le-carnet-de-contacts/exporter-contacts.jpg)

**Importer un fichier.** **« Importer un fichier »**, après « Exporter en CSV », ouvre sous les boutons un panneau en trois
étapes, qui ne touche au carnet qu'à la dernière :

1. **Fichier.** Choisissez un fichier CSV — celui d'un salon, d'un autre outil, ou un export du carnet retouché dans un
   tableur. Il est lu dans votre navigateur : 1 000 lignes et 2 Mo au plus, colonnes séparées par des points-virgules ou
   des virgules, encodage UTF-8 ou celui d'un tableur Windows. Un fichier vide, trop lourd ou illisible est refusé
   aussitôt, sous le champ.
2. **Colonnes.** Chaque colonne du fichier est présentée avec un exemple de sa première valeur, et associée à un champ du
   carnet d'après son en-tête : « Nom », « Email », « Téléphone », « Fonction », « Organisation », « Domaine de
   l'organisation », « Site de l'organisation » — ou « Ignorer ». Corrigez une association si besoin. Il faut au moins
   une colonne de nom ou d'organisation pour continuer.
3. **Vérification.** **« Vérifier »** juge chaque ligne **sans rien écrire** : combien seront créées, combien sont des
   doublons, combien sont refusées — et, pour chacune des lignes écartées, son rang dans le fichier et la raison.
   **« Importer 2 lignes »** (le nombre est celui des lignes valides) écrit alors ces lignes ; « Annuler » referme le panneau sans rien changer.

![Le bouton Importer un fichier, après le bouton d'export du carnet](manuel/images/le-carnet-de-contacts/importer-un-fichier.jpg)

![Le panneau d'import : le fichier lu, puis chaque colonne avec un exemple et le champ du carnet associé, dont une colonne ignorée](manuel/images/le-carnet-de-contacts/import-colonnes.jpg)

![La vérification : deux lignes seront créées, un doublon et une ligne refusée sont listés avec leur motif](manuel/images/le-carnet-de-contacts/import-verification.jpg)

Ce que l'import décide, ligne par ligne :

- **Un doublon est ignoré, jamais écrasé.** Une ligne dont l'email est déjà porté par un contact de l'espace — majuscules
  comprises — est laissée de côté ; la fiche existante n'est pas modifiée. Réimporter le même fichier ne crée donc rien de
  plus.
- **L'organisation est retrouvée par son domaine**, sinon par son nom, sans tenir compte des majuscules ; si elle
  n'existe pas, elle est créée avec le domaine et le site de la ligne. Une ligne qui ne nomme qu'une organisation la crée seule ; si elle existe déjà,
  la ligne est un doublon.
- **Une ligne est refusée** quand elle n'a ni nom ni organisation, quand son email, son domaine ou son site n'en est pas
  un, ou quand vous n'avez pas le droit de modifier le carnet. Les autres lignes du fichier sont importées quand même.

Après l'import, le panneau donne le **rapport** : les lignes créées, dont les organisations nouvelles, les doublons et
les refus. **« Télécharger le rapport »** fournit un fichier des lignes écartées avec leur motif, à corriger puis à
réimporter. **« Terminer »** referme le panneau, et le carnet affiche les nouveaux contacts. Chaque import est inscrit au
journal d'audit de l'espace, avec ses comptes, jamais le contenu des lignes. Comme « Nouveau contact », la commande est
réservée aux administrateurs et aux business developers de l'espace : pour une personne en lecture seule, elle reste
visible mais inactive, sous le bandeau qui dit pourquoi.

![Le rapport d'import, avec le téléchargement du rapport et le bouton qui referme le panneau](manuel/images/le-carnet-de-contacts/import-rapport.jpg)

Rattacher une personne à une affaire se fait depuis sa fiche
([section 10.6](#rattacher-une-personne-a-une-affaire)) ou depuis celle de l'affaire
([section 9.7](#les-contacts-d-une-affaire-les-rattacher-les-detacher)). Ce rattachement sert aussi à ranger le
courrier : un message dont l'expéditeur est un contact rattaché à une affaire est proposé pour cette affaire.

### 10.1 Créer un contact

![Le bouton Nouveau contact, au-dessus du carnet](manuel/images/le-carnet-de-contacts/nouveau-contact.jpg)

![Le formulaire de création d'un contact : nom, organisation, fonction, email et téléphone](manuel/images/le-carnet-de-contacts/formulaire-de-creation.jpg)

![Les commandes Modifier et Supprimer en tête de la fiche d'un contact](manuel/images/le-carnet-de-contacts/modifier-sur-la-fiche.jpg)

Le bouton **« Nouveau contact »**, au-dessus du tableau, ouvre un formulaire **dans la page** — pas
une fenêtre par-dessus : la liste reste visible, et c'est elle qui vous dit si la personne y figure
déjà.

Cinq champs, et un seul est obligatoire :

- **Nom** — obligatoire. Un nom vide est refusé avant même l'envoi.
- **Organisation** — au choix parmi celles de l'espace de travail où le contact est créé, ou aucune. Le formulaire ne crée
  pas d'organisation : créez-la d'abord dans l'onglet **Organisations**.
- **Fonction**, **Email**, **Téléphone** — facultatifs. Laissés vides, ils restent vides : le carnet
  n'écrit ni tiret ni « non renseigné ».

Le contact créé **rejoint aussitôt le tableau**, à sa place dans l'ordre alphabétique, sans que la
page ne se recharge.

**Si la création est refusée**, le message le dit en clair et **votre saisie est conservée** :

- *« Un contact porte déjà cette adresse email »* — l'adresse est unique dans l'espace de travail,
  quelle que soit la casse ;
- *« Cette organisation n'existe plus »* — la liste que vous aviez sous les yeux a vieilli ;
  relisez-la et choisissez-en une autre ;
- *« Votre rôle ne permet pas de créer un contact »* — d'ordinaire, « Nouveau contact » est grisé
  pour un compte qui ne peut pas créer ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) ; ce message ne paraît que si vos droits ont
  changé entre-temps ou n'ont pas pu être lus. Le serveur reste la règle.

**Ce que ce formulaire ne fait pas**, et c'est dit plutôt que caché : il ne **supprime** pas un
contact existant et il ne crée pas d'organisation ; il n'existe que sur le carnet — ni depuis la
fiche d'une affaire, ni depuis un champ de formulaire. Pour **modifier** une personne déjà créée,
ouvrez sa fiche : le bouton « Modifier » y attend.

### 10.2 La fiche d'un contact

![La fiche d'un contact : ses caractéristiques, puis le tableau des affaires auxquelles il est rattaché](manuel/images/le-carnet-de-contacts/fiche-contact.jpg)

![Une affaire archivée dans le tableau des affaires d'un contact, avec sa pilule Archivée](manuel/images/le-carnet-de-contacts/affaire-archivee.jpg)

![L'adresse d'un contact qui n'existe pas](manuel/images/le-carnet-de-contacts/contact-introuvable.jpg)

Cliquer sur le nom d'une personne — dans le carnet, ou dans la liste des contacts d'une
organisation — ouvre sa **fiche**. Elle porte son **nom en titre**, puis deux blocs :

- **ce qui la caractérise** — sa **fonction**, son **organisation**, son **email** et son
  **téléphone**. L'organisation est un lien vers sa propre fiche ; comme partout dans le carnet, une
  valeur absente laisse la place **vide** plutôt qu'un tiret ;
- **ses affaires** — un tableau à trois colonnes : l'affaire, le **rôle** que la personne y tient
  (par exemple « decideur »), et son **état**. Le titre de chaque affaire est un lien qui l'ouvre.

C'est la seule page qui répond à la question « sur quoi travaillons-nous avec cette personne ? »,
et c'est aussi d'ici que l'on **ajoute** une affaire à cette liste
([section 10.6](#rattacher-une-personne-a-une-affaire)).

**Le rôle dans l'affaire n'est pas la fonction.** La fonction qualifie la personne dans son
organisation ; le rôle dit ce qu'elle est **dans cette affaire-là**. Les deux portent le même mot
dans la langue courante, c'est pourquoi ils vivent dans deux blocs séparés.

**Quelles affaires sont listées.** Uniquement celles que **vous** avez le droit de lire : si une
affaire appartient à un univers qui vous est fermé, elle n'apparaît pas, et la page ne le signale
pas — elle ne peut pas vous parler de ce que vous ne pouvez pas voir. Une affaire **archivée** reste
listée, avec la mention **« Archivée »**, parce que l'historique d'une personne compte. Une affaire
**mise à la corbeille** n'est pas listée : c'est la corbeille qui en répond.

**Une adresse inconnue, un contact supprimé ou un contact que vous n'avez pas le droit de lire
donnent tous le même écran** : « Contact introuvable », avec un bouton de retour au carnet — même
règle que pour l'organisation, et pour la même raison.

### 10.3 Modifier un contact

![Le formulaire de modification d'un contact, prérempli](manuel/images/le-carnet-de-contacts/formulaire-de-modification.jpg)

![Le bouton Modifier, en tête de la fiche d'un contact](manuel/images/le-carnet-de-contacts/modifier-contact.jpg)

Le bouton **« Modifier »**, en haut de la fiche, ouvre un formulaire **dans la page** — pas une
fenêtre par-dessus : les deux blocs restent visibles en dessous, et vous corrigez en voyant ce que
vous corrigez.

Les cinq champs sont ceux de la création, **déjà remplis** avec les valeurs actuelles. Le **nom**
reste obligatoire ; les autres peuvent être vidés, et ils redeviennent alors vides sur la fiche.
Vider le champ **Organisation** détache la personne de son organisation, sans la supprimer. La liste des organisations
est celle de l'espace du contact.

Une fois enregistrée, la modification apparaît **immédiatement** dans le bloc du haut, et le titre
de la page suit le nouveau nom. Le tableau des affaires, lui, ne bouge pas : modifier une personne
ne change rien à ce sur quoi elle travaille.

**Si la modification est refusée**, le message le dit en clair et **votre saisie est conservée** :

- *« Un autre contact porte déjà cette adresse email »* — l'adresse est unique dans l'espace de
  travail, quelle que soit la casse. Vous pouvez en revanche réenregistrer la personne avec sa
  **propre** adresse sans rien changer : elle ne se heurte pas à elle-même ;
- *« Cette organisation n'existe plus »* — la liste que vous aviez sous les yeux a vieilli ;
- *« Une des valeurs saisies n'a pas la forme attendue »* — un email mal formé, par exemple ;
- *« Rien n'a été modifié »* — et ce message-là mérite une explication.

**Pourquoi « Rien n'a été modifié » ne dit pas pourquoi.** Deux situations donnent exactement la
même réponse du serveur, et le produit ne peut pas les distinguer : soit votre rôle ne vous permet
pas de modifier ce contact — d'ordinaire, « Modifier » est alors grisé ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) ; ce message ne paraît
que si vos droits ont changé entre-temps ou n'ont pas pu être lus —, soit le contact a été supprimé entre le moment où vous
avez ouvert sa fiche et celui où vous avez enregistré. Le message ne tranche donc pas, et vous
invite à **recharger la fiche** : son état actuel répondra à la question. Le formulaire reste
ouvert et votre saisie est intacte, pour que vous ne perdiez rien.

### 10.4 Supprimer un contact

![La confirmation de suppression d'un contact rattaché à une affaire](manuel/images/le-carnet-de-contacts/supprimer.jpg)

![La trace Contact détaché dans le fil de l'affaire, datée et signée](manuel/images/le-carnet-de-contacts/contact-detache.jpg)

Le bouton **« Supprimer »** se trouve à côté de **« Modifier »**, en haut de la fiche. Il vient en
second, et c'est délibéré : on lit d'abord le geste que l'on peut défaire.

Il ouvre une **confirmation dans la page**, qui **nomme la personne** et vous dit **deux choses que
l'écran ne montre pas** :

- **combien d'affaires perdent ce contact**, et que **chacune gardera dans son historique la trace
  de ce détachement**. Supprimer un contact retire tous ses rattachements d'un seul coup, et chaque
  affaire concernée reçoit une ligne « Contact détaché » dans son fil. Cette trace est
  **définitive** : l'historique d'une affaire ne s'efface pas, c'est ce qui en fait une mémoire ;
- **que les formulaires d'affaires qui désignent ce contact conservent leur valeur.** Ils
  n'affichent pas un champ vidé, mais une **« référence inconnue »** avec l'identifiant. C'est
  volontaire : effacer la valeur détruirait une donnée historique juste — cette affaire a bien été
  suivie par cette personne —, et un champ vidé donnerait à croire que rien n'y avait été saisi.

Quand la personne n'est rattachée à **aucune** affaire, la première phrase n'apparaît pas : il n'y
a rien à annoncer.

**Une suppression réussie vous ramène au carnet**, qui ne porte plus la ligne. C'est là que vous
vérifiez que le geste a abouti.

**Si rien n'a été supprimé, l'écran le dit.** Vous restez sur la fiche, elle est relue, et un
message vous annonce qu'« aucun contact n'a été supprimé ». Deux causes mènent là et le produit ne
peut pas les distinguer : soit vous n'avez pas le droit de supprimer ce contact — d'ordinaire, le
bouton est alors grisé ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) ; ce message ne paraît que si vos droits ont changé entre-temps
ou n'ont pas pu être lus —, soit le contact avait déjà été supprimé. La fiche relue répond à la question.

**La suppression est définitive : il n'y a pas de corbeille pour les contacts.** Les affaires en
ont une ([chapitre 20](#la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre)), les contacts n'en ont pas. Recréer un contact supprimé est possible,
mais ses rattachements aux affaires devront être refaits un par un, et leurs rôles ressaisis.

**Un seul geste ouvert à la fois.** Ouvrir la confirmation referme le formulaire de modification, et
inversement : deux questions posées en même temps sur la même personne ne diraient pas à laquelle
vous répondez.

**Ce que la fiche ne fait pas encore.** Elle ne montre pas les emails échangés avec la personne : la
messagerie d'une affaire reste dans l'affaire.

### 10.5 Les données personnelles d'un contact : les exporter, les anonymiser

![La zone des données personnelles d'un contact : exporter, ou anonymiser](manuel/images/le-carnet-de-contacts/zone-rgpd.jpg)

![La confirmation d'anonymisation : le nom du contact retapé rend le bouton actif](manuel/images/le-carnet-de-contacts/confirmation.jpg)

![Un contact anonymisé : sa date d'anonymisation, et des commandes qui ne le modifient plus](manuel/images/le-carnet-de-contacts/contact-anonymise.jpg)

En bas de la fiche, la zone **« Données personnelles (RGPD) »** porte deux gestes, réservés aux **administrateurs de
l'espace**. Pour un autre membre, les deux boutons restent visibles mais grisés, et une phrase dit pourquoi. Chaque geste
est inscrit au **journal d'audit** ([chapitre 22](#le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace)), sans le nom de la personne.

**« Exporter les données »** télécharge un fichier JSON nommé `contact-…-AAAA-MM-JJ.json`. Il réunit tout ce que le CRM
garde sur cette personne : sa fiche, son organisation, les affaires où elle est rattachée et son rôle, les activités dont
elle est participante, les messages où son adresse paraît, et les champs de formulaire qui la désignent. Le fichier
n'est enregistré nulle part dans le CRM : il n'existe que sur votre poste.

**« Anonymiser ce contact »** efface la personne sans effacer l'historique des affaires :

1. Le bouton ouvre une confirmation dans la page, qui dit ce qui va se passer : le nom, l'email, le téléphone et la
   fonction sont effacés ; les affaires gardent ce contact, anonyme ; les messages ne sont pas modifiés.
2. **Retapez le nom exact du contact** : le bouton **« Anonymiser définitivement »** ne s'active qu'à l'égalité.
3. La fiche se relit. Elle porte la mention **« Anonymisé le … »**, son nom devient « Contact anonymisé », et
   **« Modifier » est grisé** : un contact anonymisé ne se modifie plus, pour qu'aucune saisie ne le ré-identifie par
   mégarde. **« Supprimer » reste possible.**

L'anonymisation est **définitive**. **Les messages ne sont pas touchés** : ils sont la correspondance de l'entreprise, et
l'adresse ou la signature de la personne peuvent encore y paraître.

### 10.6 Rattacher une personne à une affaire

![Le bouton qui ouvre le rattachement à une affaire, sur la fiche d'un contact](manuel/images/le-carnet-de-contacts/rattacher-a-une-affaire.jpg)

![Le formulaire de rattachement : une affaire archivée choisie, et le rôle décideur](manuel/images/le-carnet-de-contacts/rattacher.jpg)

![Le rattachement refusé parce que le contact est déjà rattaché à cette affaire ; la saisie est conservée](manuel/images/le-carnet-de-contacts/deja-rattache.jpg)

Le bouton **« Rattacher à une affaire »** se trouve dans le bloc **Affaires**, juste sous son titre.
Il ouvre un formulaire **dans la page** — le tableau reste visible en dessous, et c'est voulu :
c'est lui qui vous dit à quelles affaires la personne est **déjà** rattachée.

Deux champs :

- **Affaire** — la liste des affaires de l'espace de travail que vous avez le droit de lire,
  rangées par titre. Les affaires auxquelles cette personne est **déjà** rattachée n'y figurent
  pas : les proposer serait proposer un geste qui échouerait ;
- **Rôle dans l'affaire** — facultatif, et libre : « décideur », « prescripteur », « contact
  technique »… Laissé vide, il reste vide.

**Une affaire archivée peut être rattachée**, et la liste le dit : son titre est suivi de
**« (archivée) »**. Rattacher quelqu'un à une affaire close est un geste ordinaire de mise à jour
d'un historique. Une affaire **mise à la corbeille**, en revanche, n'est pas proposée : elle
n'apparaîtrait pas dans le tableau, et vous auriez agi sans rien voir changer.

Une fois enregistré, le formulaire se referme et **le tableau se relit** : la nouvelle affaire
apparaît avec son rôle, son état et son lien.

**Si le rattachement est refusé**, le message le dit en clair et **votre saisie est conservée** :

- *« Ce contact est déjà rattaché à cette affaire »* — quelqu'un d'autre a agi entre-temps ;
- *« Le rattachement a été refusé »* — vous n'avez pas le droit d'écrire sur cette affaire, ou elle
  n'est plus accessible. Le message ne tranche pas entre les deux, parce que le serveur répond la
  même chose dans les deux cas, et il vous invite à recharger la liste.

**Pouvoir lire une affaire ne veut pas dire pouvoir y rattacher quelqu'un.** Les droits se règlent
**affaire par affaire** : le même compte peut réussir sur l'une et être refusé sur l'autre, et c'est
mesuré. Le bouton n'est donc jamais grisé d'avance — le produit ne devine pas ce que le serveur
décidera, il envoie et vous rapporte la réponse.

### 10.7 Détacher une personne d'une affaire

![La confirmation qui détache un contact d'une affaire, sous sa ligne](manuel/images/le-carnet-de-contacts/detacher.jpg)

Ce geste existe **des deux côtés** : ici, et sur la fiche de l'affaire
([section 9.7](#les-contacts-d-une-affaire-les-rattacher-les-detacher)).

Chaque ligne du tableau **Affaires** porte un bouton **« Détacher »**, dans une dernière colonne
« Commandes ». Toutes les lignes le portent, **y compris celle d'une affaire archivée** : détacher
une personne d'une affaire close est un geste ordinaire de correction d'historique.

Le bouton ouvre une **confirmation**, sur une ligne à elle, juste sous celle qu'elle concerne. Elle
**nomme l'affaire** et rappelle ce qui part avec le rattachement : **le rôle de la personne dans
cette affaire**. Vous pourrez la rattacher de nouveau, mais le rôle devra être ressaisi. Une seule
confirmation reste ouverte à la fois : en ouvrir une autre referme la précédente.

Une fois confirmé, **le tableau se relit** et la ligne disparaît. Si c'était la dernière affaire, le
bloc revient à son état vide, qui garde le bouton « Rattacher à une affaire ».

**Un détachement peut n'avoir aucun effet, et le produit vous le dit.** Sous le tableau apparaît
alors : *« Aucun rattachement n'a été retiré. Vous n'avez peut-être pas le droit de modifier cette
affaire, ou le rattachement avait déjà été supprimé. »* Le message **ne tranche pas** entre les deux
causes, parce que le serveur répond exactement la même chose dans les deux cas — et **la ligne
reste affichée**, parce qu'elle est toujours là. C'est délibéré : faire disparaître la ligne vous
aurait annoncé un détachement qui n'a pas eu lieu.

Comme pour le rattachement, **le bouton n'est jamais grisé d'avance**. Les droits se règlent affaire
par affaire : le même compte peut détacher sur l'une et se voir opposer ce message sur l'autre.

### 10.8 Corriger le rôle d'une personne dans une affaire

![Le rôle d'un contact dans une affaire, en cours de modification sous sa ligne](manuel/images/le-carnet-de-contacts/modifier-le-role.jpg)

Corriger un rôle mal saisi ne demande pas de **détacher puis rattacher** la personne : le rôle se modifie en place.

Chaque ligne du tableau **Affaires** porte un second bouton, **« Modifier le rôle »**, placé
**avant** « Détacher » dans la colonne « Commandes » : le geste qui corrige vient avant celui qui
retire. Toutes les lignes le portent, **y compris celle d'une affaire archivée**.

Le bouton ouvre un formulaire sur une ligne à lui, juste sous celle qu'il concerne. Il **nomme
l'affaire**, et son champ est **prérempli** du rôle actuel — c'est exactement ce que vous venez
corriger. Un rattachement sans rôle donne un champ **vide**.

**Un seul bloc reste ouvert à la fois dans le tableau**, quel que soit le geste : ouvrir ce
formulaire referme une confirmation de détachement en cours, et inversement. Deux questions
ouvertes en même temps ne diraient pas à laquelle vous répondez.

**Vider le champ efface le rôle**, et le rattachement à l'affaire est **conservé** : c'est la façon
de retirer un rôle saisi par erreur sans défaire le lien. Le texte sous le champ le rappelle.

Une fois enregistré, le formulaire se referme et **la cellule « Rôle dans l'affaire » porte la
nouvelle valeur**. Aucun message de succès n'est affiché : la cellule est la confirmation.

**Une modification peut n'avoir aucun effet, et le produit vous le dit.** Le formulaire affiche
alors : *« Aucun rôle n'a été modifié. Vous n'avez peut-être pas le droit de modifier cette affaire,
ou le rattachement n'existe plus. »* Comme pour le détachement, le message **ne tranche pas** entre
les deux causes — le serveur répond la même chose dans les deux cas. **Le formulaire reste ouvert,
votre saisie est conservée**, et la cellule garde son ancienne valeur : rien n'a changé, et l'écran
ne prétend pas le contraire.

Le rôle est un **texte libre** : aucune liste imposée, aucune longueur maximale. Les exemples du
texte d'aide — décideur, prescripteur, contact technique — ne sont que des exemples.

### 10.9 L'onglet « Organisations »

![L'onglet des organisations : la barre de recherche et de filtres, puis leur nom, leurs tracks, leur domaine et leur site web, leur nombre de contacts et le réel de leurs recettes sur le prévu](manuel/images/le-carnet-de-contacts/onglet-organisations.jpg)

![Le panneau « Tracks » déplié sous la barre, une case cochée : seules les organisations rattachées à ce track restent](manuel/images/le-carnet-de-contacts/filtrer-organisations.jpg)

![Le bouton Modifier de la fiche d'une organisation](manuel/images/le-carnet-de-contacts/modifier-organisation.jpg)

![Le bouton Modifier grisé pour une lectrice](manuel/images/le-carnet-de-contacts/lectrice.jpg)

L'onglet **Organisations** liste toutes les organisations de l'espace de travail, rangées par nom,
**y compris celles qui n'ont encore aucun contact** : c'est le seul chemin qui mène à elles.

| Colonne | Ce qu'elle porte |
|---|---|
| Nom | Le nom de l'organisation. **C'est un lien** : il ouvre sa fiche |
| Tracks | Les tracks auxquels l'organisation est rattachée, séparés par « · » : un track y paraît dès qu'**un contact de l'organisation est lié à une affaire** d'un channel de ce track. Une affaire à la corbeille, un rattachement, un channel ou un track archivés ne comptent pas. Vide quand aucun ne compte |
| Domaine et site web | Sur une première ligne, son domaine, par exemple `sogexia.example` ; sur une seconde, l'adresse de son site. Chacun n'apparaît que s'il est renseigné. Le site n'est pas un lien ici : la fiche le porte |
| Contacts | Le nombre de contacts du carnet rattachés à l'organisation |
| Réel sur prévu | Pour chaque devise, deux montants et, dessous, une barre : ce qui a été réellement encaissé sur ce qui était prévu, par exemple « 163 000,00 sur 210 000,00 EUR ». « Rien de saisi sur 72 000,00 » quand aucun montant réel n'est encore saisi |

**Les recettes d'une organisation** sont celles de ses affaires : une affaire compte pour une organisation dès qu'un
**contact rattaché à l'affaire** appartient à cette organisation. Elle compte une seule fois, même si plusieurs de ses
contacts en font partie ; si ses contacts viennent de deux organisations, elle compte pour les deux. Une affaire à la
corbeille ne compte pas ; une affaire archivée, si. Les devises ne s'additionnent jamais : chacune a sa ligne. La barre
ne change pas de couleur quand le réel dépasse le prévu ou reste bas — les montants disent tout. Une organisation sans
recette laisse la cellule **vide**, sans barre.

**Vous ne voyez que les affaires que vous pouvez lire** : deux personnes aux droits différents peuvent lire des montants
différents pour la même organisation. Ce n'est pas une erreur. Il en va de même des **tracks** : un track ne paraît que
par une affaire que vous lisez.

**Rechercher et filtrer.** Une barre au-dessus du tableau porte quatre commandes, qui agissent aussitôt, sans bouton de
validation :

- **Rechercher** : tapez quelques lettres ; la liste ne garde que les organisations dont le **nom**, le **domaine** ou le
  **site web** les contient, sans tenir compte des majuscules. Elle suit votre frappe après un court instant ;
- **Tracks** : le bouton déplie, sous la barre, une case par track de l'espace. Cocher un track ne garde que les
  organisations qui lui sont rattachées ; en cocher plusieurs garde celles qui sont rattachées à **l'un d'eux**. Le
  bouton dit combien sont cochés, par exemple « Tracks (2) ». La touche Échap replie le panneau ;
- **Catégories** : le bouton paraît dès que l'espace a des catégories ([section 10.13](#definir-les-categories-d-organisations)).
  Il déplie, sous la barre, une case par catégorie, les archivées en dernier, suivies de la mention *(archivée)*. Cocher une
  catégorie ne garde que les organisations qui la portent ; en cocher plusieurs garde celles qui portent **l'une
  d'elles**. Une catégorie archivée filtre encore : vous retrouvez ainsi les organisations qui la portent. Un seul
  panneau est ouvert à la fois : ouvrir celui-ci replie celui des tracks ;
- **Recettes** : toutes les organisations, celles **avec recettes** (au moins une recette prévue sur une de leurs
  affaires), ou celles **sans recettes** ;
- **Effacer les filtres** paraît dès qu'un filtre est posé, et les retire tous ; le tri reste.

Lorsqu'aucune organisation ne répond aux filtres, l'onglet le dit en toutes lettres, et propose d'effacer les filtres.

**Si vous êtes membre de plusieurs espaces**, l'onglet rassemble les organisations de tous, et une dernière colonne,
**Espace**, dit celui de chacune : deux homonymes de deux espaces s'y distinguent. La barre gagne, après **Catégories**,
un bouton **Espace**, qui n'en garde que certains (« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)) :
la liste repart alors des cinquante premières, et le compte sous le tableau ne compte plus que ces espaces. Les cases des
panneaux **Tracks** et **Catégories** sont celles des espaces affichés, rangées sous le nom de chacun dès qu'il y en a
deux : un track de même nom dans deux espaces y a deux cases. Un seul des trois panneaux est ouvert à la fois. Lorsque les
espaces choisis n'ont aucune organisation, l'onglet le dit, et propose d'afficher tous les espaces. La création d'une
organisation se fait, elle, dans l'espace où vous vous trouvez : la rangée de la commande écrit son nom à sa suite, comme
le formulaire. Pour une personne d'un seul espace, rien de cela ne paraît.

**Les catégories sous le nom.** Sous le nom de chaque organisation, ses catégories, chacune en pastille de sa couleur :
trois au plus, puis une pastille *+1*, *+2*… qui nomme les autres au survol. Une organisation sans catégorie n'a
qu'une ligne.

![Le panneau « Catégories » déplié, « Client » coché : les organisations qui portent cette catégorie, leurs catégories sous leur nom](manuel/images/le-carnet-de-contacts/filtrer-categories.jpg)

**Trier.** Cliquez sur l'en-tête **Nom** ou **Contacts** : la liste se range dans l'ordre croissant, puis décroissant au
second clic ; une flèche dans l'en-tête dit le sens. À égalité, le nom départage. Les autres colonnes ne se trient pas.

**Cinquante à la fois.** L'onglet montre cinquante organisations ; sous le tableau, « 50 sur 132 » dit combien répondent
en tout, et **Afficher plus** ajoute les cinquante suivantes. Changer la recherche, un filtre ou le tri repart des
cinquante premières.

**L'adresse garde vos choix.** La recherche, les filtres et le tri s'inscrivent dans l'adresse de la page : un lien copié
ou une page rechargée retrouvent la même liste.

Comme partout dans le carnet, une valeur absente laisse la cellule **vide**. Un texte trop long pour sa colonne se
termine par des points de suspension : survolez-le pour le lire en entier. Sur un téléphone, le tableau défile de côté dans son cadre ; la
page, elle, ne défile jamais de côté. Lorsque l'espace ne
compte aucune organisation, l'onglet le dit, et le bouton « Nouvelle organisation » reste offert.

**Qui voit quoi.** Tout membre de l'espace lit l'onglet. **Créer et modifier** une organisation sont
réservés aux **administrateurs** et aux **business developers** de l'espace : pour un compte en
lecture seule, « Nouvelle organisation » et « Modifier » restent visibles mais grisés, avec le motif
écrit au-dessus ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Le serveur applique la même règle.

### 10.10 La fiche d'une organisation

![Dans le carnet, la colonne Organisation, dont chaque nom ouvre la fiche](manuel/images/le-carnet-de-contacts/colonne-organisation.jpg)

![La fiche d'une organisation : ses caractéristiques, puis ses contacts](manuel/images/le-carnet-de-contacts/fiche-organisation.jpg)

![Le bloc « Recettes avec cette organisation » : le prévu, le réel et la part réalisée par devise, puis ce qui les fait compter](manuel/images/le-carnet-de-contacts/recettes-organisation.jpg)

![L'adresse d'une organisation qui n'existe pas](manuel/images/le-carnet-de-contacts/organisation-introuvable.jpg)

Cliquer sur le nom d'une organisation, dans la colonne **Organisation** du carnet ou dans l'onglet
**Organisations**, ouvre sa **fiche**.

La fiche porte le **nom de l'organisation en titre**, puis trois blocs :

- **ce qui la caractérise** — son **domaine** (par exemple `sogexia.example`, celui qui sert à
  reconnaître ses adresses email) et son **site web**. Le site est un lien : il s'ouvre dans un
  **nouvel onglet**, et vous quittez alors l'application. Le domaine, lui, n'est pas un lien : ce
  n'est pas une adresse à visiter. Comme dans le carnet, une valeur absente laisse la place **vide**
  plutôt qu'un tiret. Dessous, la ligne **Tracks** montre les tracks de l'organisation (comptés comme dans l'onglet,
  voir la [section 10.9](#l-onglet-organisations)), chacun en pastille de sa couleur : un clic ouvre le track. Sans
  track, la ligne le dit en toutes lettres. Puis la ligne **Catégories** montre ses catégories, les archivées en dernier ;
  sans catégorie, elle le dit. Le bouton « Catégories » ouvre, juste dessous, une case par catégorie : **cocher pose la
  catégorie, décocher la retire**, aussitôt, sans bouton de validation. Une catégorie archivée encore posée se décoche,
  mais ne se coche plus. « Fermer » ou Échap replie les cases ;
- **les recettes avec cette organisation** — un tableau, une ligne par devise : le **prévu**, le **réel** et la part
  réalisée (une barre et un pourcentage, qui peut dépasser 100 %). Sous le tableau, la fiche dit combien d'affaires
  comptent, combien comptent aussi pour une autre organisation, combien de lignes de recette n'ont pas encore de réel
  saisi, et rappelle que ces montants portent sur **les affaires que vous lisez, hors corbeille**. Les affaires comptent
  comme dans l'onglet (voir la [section 10.9](#l-onglet-organisations)). Sans recette, la fiche le dit : « Aucune recette
  prévue avec cette organisation. » Les recettes se saisissent sur la fiche d'une affaire, jamais ici. Si la lecture des
  recettes échoue, seul ce bloc le dit et propose de relancer la lecture ; le reste de la fiche reste affiché ;
- **ses contacts** — un tableau à quatre colonnes : nom, fonction, email et téléphone. La colonne
  « Organisation » du carnet n'y figure pas, puisqu'elle répéterait le titre de la page. Lorsque
  l'organisation n'a **aucun contact rattaché**, la fiche le dit explicitement au lieu d'afficher un
  tableau vide ;
- **ses commentaires** — le fil de l'organisation, comme celui d'une affaire : voir la
  [section 10.14](#commenter-une-organisation).

![La ligne « Catégories » de la fiche, et ses cases dépliées : les catégories posées sont cochées](manuel/images/le-carnet-de-contacts/fiche-categories.jpg)

**Une adresse inconnue, une organisation supprimée ou une organisation que vous n'avez pas le droit
de lire donnent toutes le même écran** : « Organisation introuvable », avec un bouton de retour au
carnet. C'est délibéré — distinguer ces cas révélerait à quelqu'un sans droit qu'une organisation
existe.

**Ce que la fiche ne fait pas.** Elle ne **supprime** pas une organisation — c'est délibéré : ses
contacts perdraient leur organisation sans laisser de trace —, et elle ne liste pas les affaires de
l'organisation : le bloc des recettes en donne les sommes, pas le détail. Le nom d'un contact, lui, est un lien vers sa fiche. Pour **modifier**
l'organisation, voir la [section 10.12](#modifier-une-organisation).

**Qui pose les catégories.** Poser et retirer une catégorie est ouvert aux **administrateurs** et aux **business
developers** ; pour une lectrice, le bouton est grisé, avec le motif écrit en tête de la fiche. Le serveur applique la
même règle.

### 10.11 Créer une organisation

![Le bouton Nouvelle organisation, au-dessus de la liste des organisations](manuel/images/le-carnet-de-contacts/nouvelle-organisation.jpg)

![La création refusée : le site web ne commence pas par http:// ou https://](manuel/images/le-carnet-de-contacts/site-web.jpg)

![La création refusée : le domaine est déjà celui d'une autre organisation de l'espace](manuel/images/le-carnet-de-contacts/domaine-pris.jpg)

![La création refusée : les droits de modifier les organisations ont été retirés entre-temps](manuel/images/le-carnet-de-contacts/droits-retires.jpg)

![Le bouton Modifier, sur la fiche de l'organisation créée](manuel/images/le-carnet-de-contacts/modifier-apres-creation.jpg)

Le bouton **« Nouvelle organisation »**, au-dessus du tableau, ouvre un formulaire **dans la page**.
Trois champs, et un seul est obligatoire :

- **Nom** — obligatoire.
- **Domaine** — facultatif. Minuscules, chiffres, tirets et points, par exemple `sogexia.fr`. Si
  vous tapez des majuscules, le domaine est enregistré **en minuscules** : la casse d'un domaine ne
  change rien.
- **Site web** — facultatif. Une adresse commençant par `http://` ou `https://`.

Après la création, **la fiche de la nouvelle organisation s'ouvre**. Vous pouvez ensuite lui
rattacher des contacts depuis le carnet : en créant un contact, ou depuis la fiche d'un contact
existant, avec « Modifier ».

**Si la création est refusée**, le message le dit en clair, dans le formulaire, et **votre saisie
est conservée** :

- *« Ce domaine est déjà celui d'une autre organisation de l'espace. »* — un domaine est unique
  dans l'espace de travail ;
- *« Le domaine n'a pas la bonne forme… »* ou *« Le site web doit commencer par http:// ou
  https://. »* — corrigez le champ et renvoyez ;
- *« Le nom est requis. »* ;
- *« Vous ne pouvez pas modifier les organisations de cet espace. »* — d'ordinaire, la commande est
  déjà grisée ; ce message ne paraît que si vos droits ont changé entre-temps.

### 10.12 Modifier une organisation

![Le bouton Modifier, qui ouvre le formulaire de l'organisation](manuel/images/le-carnet-de-contacts/modifier.jpg)

![Le formulaire de modification d'une organisation, prérempli](manuel/images/le-carnet-de-contacts/formulaire-organisation.jpg)

Sur la fiche d'une organisation, le bouton **« Modifier »** remplace les caractéristiques par le
même formulaire, **prérempli**. **Vider** le domaine ou le site web l'efface. « Enregistrer » relit
la fiche à jour, et l'annonce « Organisation enregistrée » le confirme ; « Annuler » rend la fiche
sans rien écrire. Les refus sont ceux de la création.

### 10.13 Définir les catégories d'organisations

**Réglages ▸ Catégories d'organisations**, juste après les étiquettes dans l'index des réglages, tient la liste des
catégories de l'espace : client, partenaire, fournisseur… Une organisation en porte autant qu'il le faut.

![Réglages, Catégories d'organisations : la liste des catégories de l'espace, avec leurs commandes](manuel/images/le-carnet-de-contacts/reglages-categories.jpg)

- **« Nouvelle catégorie »** ouvre une fiche dans la page : le **nom**, jusqu'à quarante caractères, et la **couleur**, à
  choisir parmi « Bleu », « Vert », « Jaune », « Rouge » et « Gris ». « Enregistrer » la crée ; « Annuler » ou Échap
  referme sans rien écrire.
- **« Modifier »** change le nom ou la couleur ; les organisations qui la portent suivent aussitôt.
- **« Archiver »** retire la catégorie des propositions, sans confirmation : les organisations qui la portent la gardent,
  marquée comme archivée, et le filtre de la liste la propose encore. **« Afficher les archivées »** la ramène dans la
  liste, avec la mention « Archivée » et la seule commande **« Désarchiver »**. Rien n'est jamais effacé.
- Deux catégories ne portent jamais **le même nom**, majuscules et archivées comprises : l'écran le dit sous le champ,
  garde votre saisie, et vous renvoie à « Afficher les archivées » quand c'est une archivée qui porte ce nom.

![La fiche d'une nouvelle catégorie : son nom et sa couleur, à choisir parmi cinq](manuel/images/le-carnet-de-contacts/nouvelle-categorie.jpg)

![Les catégories archivées affichées : l'archivée ne garde que la commande qui la désarchive](manuel/images/le-carnet-de-contacts/categorie-archivee.jpg)

**Qui peut le faire.** Tout membre de l'espace lit cet écran. Créer, modifier, archiver et désarchiver sont réservés aux
**administrateurs de l'espace** : pour les autres, les commandes restent visibles mais grisées, avec le motif écrit en tête
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Le serveur applique la même règle.

### 10.14 Commenter une organisation

Le bloc **Commentaires**, en bas de la fiche d'une organisation, est un fil de discussion **comme celui d'une affaire**
([section 5.5](#mentionner-quelqu-un-dans-un-commentaire)) : le plus ancien en haut, la zone d'écriture en bas.

![Le fil de commentaires d'une organisation : un commentaire modifié, un autre retiré par la modération, la zone d'écriture et le bouton Mentionner](manuel/images/le-carnet-de-contacts/commentaires-organisation.jpg)

- **Écrire** : tapez votre texte, puis « Publier ». Le texte est enregistré tel quel, sans mise en forme.
- **Mentionner** : « Mentionner » déplie la liste des membres de l'espace ; cochez ceux à prévenir. Chacun reçoit une
  notification qui nomme l'organisation et mène droit au commentaire sur la fiche
  ([section 5.2](#ce-que-le-panneau-montre)). Si une mention est refusée, le commentaire reste publié, et l'écran nomme
  la personne qui n'a pas été prévenue.
- **Corriger ou supprimer le sien** : survolez votre commentaire, ou atteignez-le au clavier ; **Modifier** et
  **Supprimer** paraissent. Un commentaire corrigé porte la mention « modifié ». Un commentaire supprimé garde sa place,
  sans texte.
- **Modérer** : un administrateur peut supprimer le commentaire de quelqu'un d'autre, jamais le réécrire. Le fil dit
  alors « Commentaire retiré par la modération », sans nommer qui l'a retiré.

**Qui peut écrire.** Commenter est ouvert aux **administrateurs** et aux **business developers** de l'espace. Une
lectrice lit le fil ; la zone d'écriture et ses boutons sont grisés pour elle, avec le motif écrit en tête de la fiche. Le
serveur applique la même règle. Le fil ne se met pas à jour tout seul : un commentaire d'un collègue paraît quand vous
rouvrez ou rechargez la fiche.

## 11. Les boîtes de réception et les adresses d'expédition

Le CRM ne remplace pas votre messagerie : il s'y raccorde. Une **boîte de réception** déclarée lui permet de relever
le courrier et de le ranger dans les affaires ([chapitre 12](#l-inbox-lire-trier-et-repondre)) ; une **adresse
d'expédition** lui permet d'écrire en votre nom. Ce chapitre dit comment les déclarer, et ce que le produit garantit
ensuite.

![L'écran Comptes de messagerie entrante : trois boîtes, dont une « Connectée », et le bouton « Configurer une boîte »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/comptes-de-messagerie.jpg)

### 11.1 Les boîtes de réception déclarées

**Ce que le produit sait faire.** Un espace de travail peut déclarer une **boîte système** — celle
qui reçoit tout ce qui est adressé aux affaires — et chaque personne peut déclarer **la sienne**.
Une boîte porte un serveur, un port, un mode de sécurité, un identifiant et un mot de passe.

**Où se fait la déclaration : « Réglages ▸ Comptes de messagerie entrante »**. L'écran
liste les boîtes que vous voyez, avec leur connexion et leur état, et porte un formulaire pour les
déclarer ou les corriger. Il vient **avant** « État de la messagerie » dans la liste des réglages :
on configure une boîte avant d'en superviser la relève.

![La liste des réglages : « Comptes de messagerie entrante » vient avant « État de la messagerie »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/reglages-boites.jpg)

![La liste des boîtes : serveur, sécurité, identifiant, état « Non testée » ou « Connectée », puis « Dossiers relevés », « Tester la connexion » et « Configurer » sous chaque ligne](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/liste-des-boites.jpg)

- **Choisissez d'abord la boîte visée.** La liste propose les boîtes que vous voyez, plus celle que
  vous pouvez créer — la vôtre si vous n'en avez pas encore, et la boîte système de l'espace de
  travail. Choisir une boîte déjà déclarée remplit le formulaire de ses valeurs.
- **La boîte système et celle d'un collègue sont réservées à une administratrice ou un
  administrateur.** L'option reste proposée à tout le monde ; si vous n'administrez pas l'espace,
  « Configurer » et « Enregistrer » sont grisés sur ces boîtes, et un bandeau en tête de l'écran dit
  pourquoi. Votre propre boîte reste configurable ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).
- **Le mot de passe est toujours vide à l'ouverture, et il n'est jamais affiché.** Le laisser vide
  **conserve** celui qui est enregistré ; le remplir le **remplace**. Sur une boîte qui n'existe
  pas encore, il est obligatoire — sans lui, aucune connexion ne serait possible.
- **Changer la connexion remet l'état à « Non testée »** et efface le dernier incident : un
  « Connectée » obtenu avec l'ancien serveur ne dirait plus rien du nouveau. « Non testée » veut
  seulement dire qu'aucun essai n'a eu lieu depuis : la relève, elle, n'attend rien.
- **La relève met aussi l'état à jour.** Une relève qui aboutit rend la boîte « Connectée », quelques instants après
  son enregistrement. Une relève refusée par le serveur la met en erreur, avec sa cause. Une boîte « Non testée »
  ne le reste donc que jusqu'au premier passage de la relève.
- **« Tester la connexion », sur chaque ligne, essaie la boîte tout de suite.** Le produit ouvre une
  vraie session avec le serveur, puis écrit le résultat sous la ligne — la connexion réussie, ou
  l'échec et sa cause — et l'état de la boîte se met à jour. L'essai dure quelques secondes, le temps
  que le serveur réponde ; le bouton dit alors qu'un test est en cours. Le droit de tester est celui
  de configurer : une boîte que vous ne pouvez pas configurer ne se teste pas non plus.
- **Un nouvel essai attend trente secondes.** Chaque essai est une vraie authentification, et un
  fournisseur peut verrouiller un compte après des échecs répétés : un second test trop rapproché
  est refusé, et la ligne le dit. Une boîte désactivée ne se teste pas, et une boîte sans mot de
  passe enregistré non plus — le message dit quoi faire.
- **Une boîte en erreur dit pourquoi**, à côté de sa pastille d'état, avec les mots du tableau
  ci-dessous.
- **L'historique relevé se règle au formulaire**, en mois. À 0, la relève prend le courrier reçu depuis le
  branchement de la boîte, et rien d'avant. Un nombre de mois fait descendre l'historique **par lots**, du plus récent au
  plus ancien, au fil des relèves : un historique profond arrive en plusieurs passages. La valeur va de 0 à 120 ; au-delà,
  le produit refuse et dit pourquoi. Réduire l'historique ne retire rien de ce qui a déjà été relevé.

![Le formulaire d'une boîte et son champ « Historique relevé, en mois »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/historique.jpg)

- **« Dossiers relevés », sur chaque ligne, choisit les dossiers de la boîte que le produit relève.** Le produit se
  connecte à la boîte pour lire la liste réelle de ses dossiers — c'est un test de connexion, avec la même attente de
  trente secondes —, puis propose une case par dossier, les sous-dossiers en retrait. Les dossiers déjà relevés sont
  cochés. Les dossiers que le produit crée lui-même pour ranger les affaires n'y paraissent pas. Cochez, décochez, puis
  enregistrez ; il faut au moins un dossier. Un dossier relevé que la boîte n'a plus reste dans la liste, coché et marqué
  absent : à vous de le décocher. Décocher un dossier arrête sa relève, sans retirer les messages déjà relevés ; le recocher
  reprend où elle s'était arrêtée.
- **À la création d'une boîte**, ce choix s'ouvre de lui-même sous la nouvelle ligne, une fois la boîte enregistrée.

![Les dossiers réels d'une boîte, INBOX et Junk Mail cochés, et le bouton « Enregistrer »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/dossiers-releves.jpg)

- **Ce que l'écran n'offre pas**, et c'est écrit plutôt que suggéré : aucune **suppression** de
  boîte ; aucun réglage du style de classement des dossiers.

![Une boîte testée : sous sa ligne, le verdict « Connexion réussie. », et l'état « Connectée »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/tester-une-boite.jpg)

![Le formulaire d'une boîte : boîte visée, libellé, serveur, port, sécurité, identifiant, mot de passe vide, « Enregistrer »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/configurer-une-boite.jpg)

Le reste du chapitre décrit ce que le produit garantit une fois la boîte déclarée.

**Le mot de passe n'est jamais relisible, par personne.** Il n'est pas conservé avec le reste de la configuration :
il part dans un coffre chiffré, qui n'est ouvert à aucune personne connectée — administrateur compris. Seul le service
de messagerie, qui doit ouvrir la connexion, peut obtenir le mot de passe en clair.

**Vous ne voyez que votre boîte.** Un administrateur voit la boîte système et celles de son équipe,
puisqu'il en répond. Une personne qui n'est pas administratrice ne voit **que la sienne** : la
boîte d'un collègue est sa correspondance, et le serveur ne la lui montre pas. Une personne sans
boîte voit une liste vide, ce qui n'est pas une erreur.

**Le produit essaie vraiment la connexion.** Il ne se contente pas d'enregistrer ce qui a été
saisi : il ouvre une session avec le serveur déclaré et regarde ce qui se passe. Le résultat est
enregistré, et il ne dit jamais plus que nécessaire. Ces mots sont ceux de la ligne d'une boîte en
erreur, du verdict d'un test et de l'état de la messagerie :

| Ce qui est affiché | Ce que cela veut dire |
|---|---|
| *Authentification refusée* | Le mot de passe est faux **ou** le compte n'existe pas — les serveurs de messagerie ne font pas la différence, et le produit ne l'invente pas |
| *Hôte injoignable* | Le nom du serveur ne correspond à rien, ou le serveur ne se laisse pas atteindre |
| *Connexion refusée* | Rien n'écoute à cette adresse et sur ce port |
| *Échec TLS* | Le certificat du serveur ne peut pas être vérifié |
| *Délai dépassé* | Le serveur n'a pas répondu à temps |
| *Erreur de protocole* | Le serveur a répondu, mais pas comme un serveur de messagerie |

**Le message d'origine du serveur n'est jamais conservé.** Un serveur tiers peut écrire n'importe
quoi dans son refus — l'identifiant essayé, une adresse interne, un numéro de dossier. Ce texte
finirait affiché, puis dans une capture d'écran. Le produit note **la cause**, et rien d'autre.

**La vérification de sécurité n'a pas de dérogation.** Si le certificat d'un serveur ne peut pas
être vérifié, la connexion est refusée — il n'existe aucune option pour passer outre. C'est
volontaire : une option de ce genre finit toujours par rester activée.

### 11.2 Les adresses d'expédition

**Où se fait la déclaration : « Réglages ▸ Identités d'expédition »**. L'écran liste
les adresses que vous voyez, avec leur connexion et leur état, et porte un formulaire pour les
déclarer ou les corriger. Il vient **après** « Comptes de messagerie entrante » et **avant** « État
de la messagerie » : on reçoit avant d'expédier, et on configure avant de superviser.

![L'entrée « Identités d'expédition » de la liste des réglages](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/reglages-adresses.jpg)

![La liste des adresses d'expédition : chaque adresse, ses pastilles « Par défaut » et « Signature », son serveur, « Tester la connexion » et « Configurer »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/liste-des-adresses.jpg)

- **Une ligne commence par l'adresse**, précédée du nom affiché quand il est renseigné — sous la
  forme `Nom <adresse>`, celle que verront vos destinataires. C'est cette adresse qui distingue
  deux identités, et non leur libellé, qui peut être le même.
- **Choisissez d'abord l'identité visée.** La liste propose celles que vous voyez, plus deux
  entrées pour en déclarer une nouvelle : la vôtre, ou celle de service de l'espace de travail.
- **Chaque ligne nomme son propriétaire** : « Service » pour l'adresse de l'espace de travail, ou le nom de la
  personne. Une administratrice ou un administrateur voit les adresses de tout l'espace, et chacune peut être « Par
  défaut » : **il y a une adresse par défaut par personne, et une pour le service**. Plusieurs pastilles « Par défaut »
  dans la liste ne se contredisent donc pas, puisque chacune appartient à quelqu'un d'autre.
- **L'identité de service et celle d'un collègue sont réservées à une administratrice ou un
  administrateur.** L'entrée reste proposée à tout le monde ; si vous n'administrez pas l'espace,
  « Configurer » et « Enregistrer » sont grisés sur ces identités, et un bandeau en tête de l'écran
  dit pourquoi. Vos propres identités restent configurables ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).
- **ATTENTION — changer l'adresse d'expédition ne renomme pas une identité : cela en déclare une
  seconde**, et la première demeure. L'adresse fait partie de ce qui identifie la configuration, au
  même titre que son propriétaire. L'écran vous le rappelle sous le champ, et la liste relue vous
  montre alors **deux** lignes. Si vous vouliez corriger une faute de frappe, retirez ensuite
  l'ancienne — ce que l'écran ne sait pas encore faire, voir plus bas.
- **Le mot de passe est toujours vide à l'ouverture, et il n'est jamais affiché.** Le laisser vide
  **conserve** celui qui est enregistré ; le remplir le **remplace**. Sur une identité qui n'existe
  pas encore, il est obligatoire. *Conséquence de la règle précédente* : si vous modifiez l'adresse
  sans saisir de mot de passe, le produit vous répond qu'un mot de passe est exigé — parce que la
  nouvelle adresse fait de votre enregistrement une déclaration, et non une correction.
- **Le nom d'expéditeur se vide en effaçant le champ**, contrairement au mot de passe : un champ
  vide y est une valeur, et non une absence de changement.
- **La case de l'identité par défaut dit ce qu'elle règle.** Sur l'adresse d'une personne, elle désigne l'adresse
  choisie d'avance quand cette personne écrit. Sur l'adresse de service, elle désigne l'adresse des envois
  automatiques. La case est cochée d'avance sur une déclaration, parce que c'est ce que le produit ferait de toute
  façon. La décocher n'est utile que si vous en avez déjà une.
- **« Tester la connexion », sur chaque ligne, essaie l'adresse tout de suite**, comme pour une boîte
  de réception : une vraie session avec le serveur d'envoi, sans envoyer de message, puis le résultat
  sous la ligne. Les mêmes règles valent — le droit de configurer, trente secondes entre deux essais,
  la cause d'une erreur écrite à côté de la pastille d'état.
- **Ce que l'écran n'offre pas**, et c'est écrit plutôt que suggéré : aucune **suppression**. Le **plafond quotidien**
  d'envois se règle au formulaire (voir plus bas). La
  **signature**, elle, se règle sur ce même écran ([chapitre 15](#signer-les-messages-expedies-depuis-une-identite)).

![Le formulaire d'une adresse d'expédition, avec la case « Identité par défaut de cette personne » cochée](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/configurer-une-adresse.jpg)

Le reste du chapitre décrit ce que le produit garantit une fois l'adresse déclarée.

**Recevoir et expédier sont deux choses distinctes.** Une personne peut relever sa boîte
`bizdev@…` et pourtant écrire à ses clients depuis `contact@…` : le produit ne lie pas les deux. Une adresse
d'expédition porte son serveur d'envoi, son
identifiant, son mot de passe — chiffré comme celui d'une boîte de réception —, un nom affiché et
une signature.

**Une adresse est « celle par défaut », et chaque personne en a exactement une, comme le service.** En déclarer une
nouvelle comme adresse par défaut **déplace** la marque : votre ancienne la perd au même instant. Vous
n'avez jamais à la retirer d'abord, et il n'existe aucun moment où vous n'auriez plus d'adresse par
défaut. Votre adresse par défaut est celle que le formulaire d'envoi choisit d'avance ; celle du service est l'adresse
des envois automatiques.

**L'adresse d'expédition est vérifiée à l'enregistrement.** C'est la seule donnée de cette
configuration que vos destinataires verront ; une chaîne qui n'est pas une adresse est refusée tout
de suite, plutôt que d'échouer plus tard, à l'envoi, sur un compte annoncé comme valide.

**Le produit essaie vraiment la connexion**, comme pour une boîte de réception, et **sans envoyer
aucun message** : il ouvre une session avec le serveur d'envoi, s'authentifie, et referme. Les
causes d'échec affichées sont les mêmes que celles du [chapitre 11.1](#les-boites-de-reception-declarees).

**Une adresse peut porter un plafond d'envois quotidien.** Par défaut, elle n'en a aucun. Il se règle au formulaire de
l'adresse, dans le champ des envois par jour : **vide**, aucun plafond ; **0**, aucun envoi depuis cette adresse ; un
nombre, le plafond du jour, jusqu'à 100 000. Vider le champ retire le plafond.

![Le formulaire d'une adresse et son champ « Envois par jour, au plus »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/plafond.jpg)

Quand un plafond est atteint, tout nouveau message est refusé au moment où vous l'envoyez — « Cette adresse
d'expédition a atteint son plafond du jour. » — et le compte repart au jour suivant, compté en temps universel. Les messages déjà en attente
d'envoi comptent : le plafond protège le serveur d'envoi, pas une statistique.

![Le formulaire d'envoi refusé : « Cette adresse d'expédition a atteint son plafond du jour. »](manuel/images/les-boites-de-reception-et-les-adresses-d-expedition/plafond-du-jour.jpg)

## 12. L'inbox : lire, trier et répondre

L'**Inbox** de la barre latérale rassemble le courrier que le CRM a relevé dans les boîtes déclarées
([chapitre 11](#les-boites-de-reception-et-les-adresses-d-expedition)) : celui qu'il a rangé dans les affaires, et
celui qui attend d'être trié. On y lit, on y range, et l'on écrit depuis une affaire.

![L'inbox et ses trois panneaux : les dossiers, la liste des messages non classés, et un message ouvert](manuel/images/l-inbox-lire-trier-et-repondre/inbox.jpg)

### 12.1 Ce que le produit fait d'un message reçu

**Les messages sont relevés, et rangés dans l'affaire à qui ils s'adressent.** Chaque affaire a son
adresse propre ([chapitre 9.2](#l-adresse-email-de-l-affaire)) ; un message envoyé à cette adresse est rattaché à l'affaire **tout
seul**, et une trace en apparaît dans son historique. Une réponse à un message déjà rangé suit la
même affaire.

**Un message qu'on ne sait pas rattacher n'est pas perdu** : il est conservé, et reste « non
classé » jusqu'à ce que quelqu'un le range. Le ranger exige le droit d'**écrire** sur l'affaire :
y ajouter un message, c'est y ajouter du contenu.

**Une affaire archivée ou en corbeille ne reçoit plus.** Un message qui lui était adressé reste non
classé plutôt que de revenir dans un dossier que vous avez fermé.

**Les pièces jointes sont analysées avant d'être proposées.** Une pièce se télécharge directement
une fois déclarée saine ; une pièce reconnue dangereuse est conservée mais **jamais**
téléchargeable. Une pièce que l'antivirus n'a pas pu examiner n'est pas un fichier sain : elle ne se
télécharge qu'**après un avertissement et votre confirmation**, et le CRM la fait analyser dès que
l'antivirus répond de nouveau.

**Le nom d'un fichier reçu est nettoyé sans être perdu** : le produit affiche un nom sûr, et
conserve le nom d'origine tel que l'expéditeur l'a écrit.

### 12.2 L'inbox : lire et trier le courrier reçu

*Écran « Inbox » de la barre latérale.*

L'inbox montre **trois panneaux** : les dossiers à gauche, la liste des messages au milieu, le
message lui-même à droite. Sous 1024 px de large, les trois deviennent une **pile** : on descend
d'un panneau au suivant, et un bouton « Retour » remonte d'un cran.

**Les dossiers.** En tête viennent les entrées de vos envois — « En file », « Envoyés », « Échecs »
([section 12.5](#suivre-ses-envois-en-file-envoyes-echecs)) —, précédées de « Mails préparés » quand l'assistant vous en a
préparé ([section 12.4](#relire-et-envoyer-un-mail-prepare-par-l-assistant)). « Non classés » ouvre ensuite le courrier
reçu, toujours, même quand il est vide : c'est l'entrée du travail de tri. Vient ensuite **« Affaires »**, qui liste par titre les affaires portant du courrier ; une
affaire rattachée à plusieurs channels n'y paraît qu'une fois, et ses messages vivent dans un seul dossier, sous
`CRM/Affaires` dans la boîte. **Une affaire sans courrier n'apparaît pas** : l'inbox est une vue du
courrier reçu, pas une seconde copie du board. Chaque ligne affiche le nombre de messages **que
vous pouvez voir**, ce qui explique que deux personnes n'y lisent pas les mêmes nombres. Quand un
dossier contient des messages que vous n'avez pas encore lus, une **pastille bleue** en donne le
nombre, juste avant ce total, et le nom du dossier passe en gras.

![L'entrée Inbox de la barre latérale et le dossier « Non classés », en tête du courrier reçu](manuel/images/l-inbox-lire-trier-et-repondre/dossiers.jpg)

**Seulement moi.** Au-dessus des dossiers, la case « **Seulement moi** » est cochée quand vous ouvrez l'inbox. Elle ne
montre alors que le courrier qui **vous concerne** :
- les messages adressés à l'une de **vos adresses d'expédition**, en destinataire, en copie ou en copie cachée ;
- ceux que vous avez envoyés depuis elles ;
- les **réponses reçues dans une affaire**, quand vous avez écrit dans la conversation, ou quand vous êtes **responsable
  de l'affaire** dans l'un de ses channels. Une réponse à un mail envoyé depuis une affaire est adressée à l'adresse de
  l'affaire, et non à la vôtre : c'est cette règle qui vous la montre. Elle arrive non lue, sans notification.

Les nombres des dossiers suivent la case, et une affaire dont aucun message ne vous concerne n'apparaît pas. Une
conversation n'y montre que ses messages qui vous concernent.

- **Décochez-la** pour voir tout le courrier que vous pouvez lire, comme avant. La case garde son état si vous rechargez
  la page, et un lien vers l'inbox le garde aussi.
- **Un dossier vide** sous la case le dit : « Aucun message de ce dossier ne vous concerne », avec « **Afficher tout le
  courrier** », qui la décoche.
- **Un message trouvé par la recherche** s'ouvre toujours : s'il ne vous concerne pas, la case se décoche d'elle-même.
- **Sans adresse d'expédition personnelle**, la case est grisée et décochée, et l'inbox montre tout. Le lien « **Ajouter
  une adresse d'expédition** » mène aux identités sortantes, où vous pouvez déclarer la vôtre. L'adresse de service de
  l'espace de travail n'est l'adresse de personne : elle ne compte jamais.

La case ne change pas ce que vous avez le **droit** de lire : elle choisit seulement ce qui s'affiche. La fiche d'une
affaire, elle, montre toujours son courrier entier.

![La case « Seulement moi », cochée : seuls les dossiers des affaires où vous avez écrit, ou dont vous êtes responsable, sont comptés](manuel/images/l-inbox-lire-trier-et-repondre/seulement-moi.jpg)

![« Non classés » sous la case : « Aucun message de ce dossier ne vous concerne », et « Afficher tout le courrier »](manuel/images/l-inbox-lire-trier-et-repondre/seulement-moi-vide.jpg)

**Qui voit quoi.** Un message déjà rangé dans une affaire se lit comme l'affaire : si vous pouvez
la lire, vous lisez son courrier. Un message **non classé**, lui, n'appartient encore à aucune
affaire : il est visible par le **propriétaire de la boîte** où il est arrivé, et par les
**administrateurs** de l'espace de travail. Si votre panneau « Non classés » affiche zéro, ce n'est
pas une panne : c'est qu'aucune boîte dont vous répondez n'a reçu de courrier en attente.

**La liste énumère des fils, pas des messages.** Une conversation — un premier message et les
réponses qui le citent — tient sur **une seule ligne**. Cette ligne porte l'expéditeur, l'objet et
la date de son **dernier** message, et, dès qu'elle en rassemble plusieurs, un petit **compte** à
côté de l'objet. Une conversation d'un seul message ressemble exactement à ce qu'elle était avant :
ni compte, ni rien d'autre à faire.

Le nombre affiché à côté d'un dossier, lui, continue de compter des **messages** : un dossier
annonçant « 2 » au-dessus d'une liste d'une seule ligne portant « 2 » dit la même chose deux fois,
et non deux choses différentes.

**Parcourir une conversation.** Ouvrir une ligne affiche son message le **plus récent**. Quand la
conversation en compte plusieurs, un encadré « Messages de ce fil » apparaît sous l'en-tête, avec
un bouton par message — le plus récent d'abord. Choisissez-en un autre et le panneau de lecture
change, **sans que la ligne perde sa sélection** : vous naviguez à l'intérieur de ce que vous avez
choisi, pas ailleurs.

![L'encadré « Messages de ce fil », un bouton par message de la conversation](manuel/images/l-inbox-lire-trier-et-repondre/messages-de-ce-fil.jpg)

**Lu et non lu.** Chaque personne a **son propre** état de lecture : ce que vous avez lu reste non
lu pour vos collègues, et inversement. Une conversation non lue se reconnaît à un **trait bleu** sur
son bord gauche et à son objet en gras ; un lecteur d'écran l'annonce par « Non lu ». **Ouvrir une
conversation la marque lue tout entière**, tous ses messages compris, et la pastille du dossier
baisse d'autant. Trois gestes complètent cela :

- dans la rangée de boutons sous l'en-tête du message ouvert, « **Marquer comme non lu** », à côté du sommeil,
  rend la conversation non lue — le message reste affiché, et il ne se remarque pas lu tant que vous
  ne l'avez pas rouvert. Le même bouton propose ensuite « **Marquer comme lu** » ;
- en tête de la liste, « **Tout marquer comme lu** » marque lues les conversations affichées. Il
  n'apparaît que lorsqu'il en reste au moins une non lue ;
- le courrier que vous **envoyez** n'est jamais « non lu » : seul le courrier reçu en porte l'état.

Seul l'écran de l'inbox marque un message comme lu. Le lire dans l'historique d'une affaire, le
retrouver par la recherche, ou le faire lire par un assistant à travers le connecteur ([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant))
**ne change pas** son état. Si l'enregistrement
échoue, un message rouge le dit et **l'état affiché ne change pas** : l'écran ne montre jamais lu ce
qui n'a pas été enregistré. L'état de lecture n'est pas partagé avec votre logiciel de messagerie :
lire un message dans le CRM ne le marque pas lu dans votre boîte, et inversement.

**Lire un message.** L'expéditeur, les destinataires et la date d'arrivée sont affichés en tête,
puis le corps du message. Un message **mis en forme** par son expéditeur s'affiche avec sa mise en
forme, dans un **cadre isolé** du reste de l'écran, qui a sa propre barre de défilement. Rien de ce
qu'il contient ne peut s'exécuter dans votre navigateur ; ses formulaires sont retirés ; ses liens
s'ouvrent dans un nouvel onglet, sans indiquer au site visité d'où vous venez. Un message écrit en
texte seul s'affiche tel quel, et ses adresses web sont des liens.

**Les images distantes.** Les images qu'un message va chercher sur un serveur extérieur sont
**bloquées** : les charger préviendrait l'expéditeur que vous avez ouvert son message. Un bandeau le
dit au-dessus du message, avec le bouton « **Afficher les images** ». Il les charge **pour ce message
seulement** : le message suivant que vous ouvrez, ou celui-ci quand vous y revenez, repart bloqué. Les
images **intégrées** au message, un logo de signature par exemple, s'affichent sans attendre, une fois
analysées par l'antivirus. Celle qui ne peut pas l'être est remplacée par la mention *image intégrée
indisponible*.

![Un courrier mis en forme dans son cadre, et le bandeau « Afficher les images » au-dessus](manuel/images/l-inbox-lire-trier-et-repondre/afficher-les-images.jpg)

**Un message trop volumineux.** Le CRM n'importe pas un message qui pèse plus de 40 Mo, pièces jointes comprises : il n'en garde que les en-têtes — l'expéditeur, les destinataires, l'objet et la date. À la place du texte, le message s'ouvre sur un encadré jaune : « Ce message pèse 41,5 Mo : il dépasse la taille que le CRM importe. Son contenu et ses pièces jointes n'ont pas été conservés ; seuls ses en-têtes le sont. Ouvrez-le dans la boîte d'où il vient. » Il n'a ni texte ni liste de pièces jointes : ouvrez-le dans la boîte d'où il vient pour le lire. Vous pouvez néanmoins le **classer**, le mettre en sommeil ou le supprimer, et **y répondre** — la réponse ne cite rien de son contenu. Dans la liste, il paraît sans extrait.

![Un message trop volumineux : ses en-têtes, et l'encadré qui remplace le texte](manuel/images/l-inbox-lire-trier-et-repondre/message-trop-volumineux.jpg)

**Les pièces jointes.** Une pièce déclarée saine porte un bouton « Télécharger ». Une pièce en
cours d'analyse ou écartée par l'antivirus n'en a **pas** : son état est écrit en toutes lettres à
côté de son nom. Un bouton grisé promettrait ce que le serveur refuserait.

![Une pièce jointe déclarée saine, son nom et son bouton « Télécharger »](manuel/images/l-inbox-lire-trier-et-repondre/telecharger.jpg)

**Une pièce non analysée.** Quand l'antivirus n'a pas pu examiner une pièce, sa ligne dit pourquoi : « non analysée :
antivirus indisponible », ou, si l'analyse tarde depuis plus d'un quart d'heure, que l'analyse est en attente. Elle
porte « **Télécharger quand même** », qui ouvre sous la pièce un avertissement : « Ce fichier n'a pas été analysé par
l'antivirus : il peut contenir un logiciel malveillant. Ne l'ouvrez que si vous connaissez l'expéditeur et attendiez ce
fichier. » « **Je comprends le risque, télécharger** » enregistre votre confirmation, puis télécharge le fichier ;
« **Annuler** », ou la touche Échap, referme l'avertissement sans rien enregistrer.

![Une pièce non analysée, « Télécharger quand même » et l'avertissement ouvert sous elle](manuel/images/l-inbox-lire-trier-et-repondre/piece-non-analysee.jpg)

- **La confirmation est la vôtre seulement.** Une fois donnée, la pièce porte « Télécharger » pour vous, et sa mention de
  non-analyse reste : confirmer n'analyse rien. Un collègue qui ouvre le même message voit toujours l'avertissement.
- **Le CRM reprend l'analyse de lui-même.** Dès que l'antivirus répond, les pièces non analysées sont examinées : saines,
  elles se téléchargent directement ; reconnues dangereuses, elles ne se téléchargent plus, confirmation ou non.
- **Une pièce trop volumineuse** — « non analysée : trop volumineuse, non conservée » — n'a pas été conservée par le CRM :
  elle n'a aucun bouton. Demandez-la à l'expéditeur par un autre moyen. Une pièce reconnue dangereuse — « écartée par
  l'antivirus » — n'en a pas davantage.

![Deux pièces sans bouton : l'une écartée par l'antivirus, l'autre trop volumineuse, non conservée](manuel/images/l-inbox-lire-trier-et-repondre/pieces-sans-bouton.jpg)
- Elle n'a pas d'**aperçu** : l'aperçu reste réservé aux pièces déclarées saines.

**L'aperçu d'une pièce.** Une image (PNG, JPEG, GIF, WebP), un PDF, un document Word, un classeur Excel ou un fichier
OpenDocument, déclarés sains, portent aussi « **Aperçu** ». L'aperçu s'ouvre **sous la pièce**, dans le message : l'image,
ou le PDF dans le lecteur de votre navigateur, puis le **texte extrait** du fichier, que « **Copier le texte** » met dans
votre presse-papiers. Pour un document Word ou un classeur, c'est le texte seul qui est montré. « **Fermer l'aperçu** », ou
la touche Échap, le referme ; un seul aperçu reste ouvert à la fois.

![L'aperçu d'un PDF sous la pièce : le lecteur du navigateur, puis le texte extrait](manuel/images/l-inbox-lire-trier-et-repondre/apercu-pdf.jpg)

![L'aperçu d'un document Word : son texte extrait et « Copier le texte »](manuel/images/l-inbox-lire-trier-et-repondre/apercu-texte-extrait.jpg)

Le texte est extrait par le CRM lui-même, sans service extérieur, quelques instants après l'arrivée du message : entre-temps,
l'aperçu dit que l'extraction est en cours, et le texte paraît à la réouverture. Un document **numérisé** n'a pas de texte
lisible — le CRM ne lit pas les images de texte —, et l'aperçu le dit : « Aucun texte lisible : le document est sans doute
numérisé. ». Une pièce de plus de 25 Mo n'a pas d'aperçu : elle se télécharge.

![Un document numérisé : « Aucun texte lisible : le document est sans doute numérisé. »](manuel/images/l-inbox-lire-trier-et-repondre/aucun-texte-lisible.jpg)

**Ranger un message.** Un message non classé propose « Classer dans une affaire ». Le formulaire s'ouvre sur un champ
« Rechercher une affaire » et, au-dessus, la case « **Expéditeur connu** », cochée.

- **Case cochée**, la liste ne montre que les affaires dont un **contact** porte l'adresse de l'expéditeur : c'est le plus
  souvent celle que vous cherchez. Quand il n'y en a qu'une, elle est déjà choisie.
- **Case décochée**, la liste montre toutes les affaires où vous pouvez ranger le message. Celles de l'expéditeur viennent
  en tête et portent la mention « Expéditeur connu ».
- **Tapez** une partie du titre de l'affaire, ou du nom de son track ou de son channel : la liste se resserre. Les
  majuscules et les accents ne comptent pas, « vitri » trouve « Refonte du site vitrine ».
- **Choisissez** l'affaire d'un clic, ou au clavier : les flèches parcourent la liste, `Entrée` choisit. L'affaire choisie
  est rappelée sous la liste, puis « **Classer** » range le message. `Échap` referme le formulaire.

Si l'expéditeur n'est le contact d'aucune affaire, le formulaire le dit et propose « **Voir toutes les affaires** », qui
décoche la case. La liste s'arrête aux 50 premières affaires, et le dit : une recherche la resserre. Les affaires
archivées ou en corbeille n'y figurent jamais.

![Le formulaire de classement : la case « Expéditeur connu », la recherche et l'affaire choisie](manuel/images/l-inbox-lire-trier-et-repondre/classer-expediteur-connu.jpg)

Le message rejoint l'affaire, son historique en garde la trace, et vous le retrouvez ensuite **des deux côtés** : dans
l'affaire et sous son dossier dans l'inbox. Ranger exige le droit d'**écrire** sur l'affaire choisie, et celui de **voir**
le message. La liste ne montre que les affaires que vous pouvez voir ; une affaire que vous voyez sans pouvoir y écrire
est refusée au moment de classer, avec son motif.

**La suggestion de classement.** Quand l'expéditeur d'un message non classé est un **contact** de
votre carnet et qu'il n'est rattaché qu'à **une seule** affaire en cours, le produit vous le dit :
un encadré « **Suggestion de classement** » apparaît au-dessus du bouton « Classer dans une
affaire ». Il nomme l'affaire, la rend cliquable pour que vous puissiez aller la vérifier, écrit la
raison de la suggestion — « l'expéditeur est un contact rattaché à cette affaire » —, et propose
« **Classer dans cette affaire** », qui range le message d'un seul geste.

![L'encadré « Suggestion de classement » : l'affaire proposée, sa raison et « Classer dans cette affaire », au-dessus de « Classer dans une affaire »](manuel/images/l-inbox-lire-trier-et-repondre/suggestion-de-classement.jpg)

C'est une **suggestion, pas une décision** :

- elle ne range **rien** toute seule. Tant que vous n'avez pas appuyé, le message reste non classé ;
- « Classer dans une affaire » reste offert à côté : décochez « Expéditeur connu », et il propose
  **toutes** les affaires. Une suggestion peut désigner la mauvaise, et vous gardez le dernier mot ;
- elle ne vous donne **aucun droit de plus**. Si vous n'avez pas le droit d'écrire sur l'affaire
  proposée, « Classer ici » est grisé et l'encadré dit pourquoi ; vous pouvez la consulter, ou
  ranger le message ailleurs ;
- elle n'apparaît que si vous **pouvez voir** l'affaire suggérée. Sinon, l'encadré n'est pas
  affiché du tout : le produit ne nomme jamais une affaire qui ne vous est pas ouverte ;
- elle est calculée **à l'arrivée du message** et n'est plus recalculée ensuite. Rattacher le
  contact à une seconde affaire ne la fait pas disparaître.

La plupart des messages n'en portent aucune, et c'est normal : la règle demande un expéditeur connu
**et** une seule affaire en cours.

**Tout se fait au clavier.** La tabulation parcourt les dossiers, la liste puis le message ;
Entrée ouvre. Le dossier retenu et le message ouvert sont annoncés aux lecteurs d'écran, et pas
seulement signalés par une couleur.

**Mettre un message en sommeil.** Sous l'en-tête du message ouvert, une rangée de boutons porte, dans cet ordre,
« **Mettre le message en sommeil** », « Marquer comme non lu », « **Réévaluer les pastilles** », « **Pastilles** »,
« **Supprimer ici** » et « **Supprimer partout** » ; les boutons des pastilles et de la suppression sont décrits plus bas. Le premier ouvre un petit panneau :
quatre échéances usuelles — demain, dans trois jours, la semaine prochaine, le mois prochain — ou une échéance de
votre choix. Le message dort **avec ses réponses** : toute la conversation dort. Une fois le message endormi :

- la conversation **entière disparaît de la liste** tant que l'échéance n'est pas passée — tous
  ses messages, pas seulement celui que la ligne montrait. Le message que vous êtes en train de
  lire, lui, reste affiché : rien ne disparaît sous votre doigt ;
- une **pastille** portant une petite lune et la date rappelle jusqu'à quand il dort, **une fois**
  sur la ligne de la conversation, et dans l'en-tête du message ;
- « **Réveiller le message** » le ramène immédiatement, avec ses réponses, sans confirmation ;
- la case « **Afficher les messages en sommeil** », en haut de la liste, les fait tous réapparaître,
  reconnaissables à leur pastille. Si un dossier ne contient plus que des messages endormis, la liste
  vous le dit et vous propose la case au lieu d'un vide muet.

![La rangée de boutons du message ouvert : « Mettre le message en sommeil », « Marquer comme non lu », « Réévaluer les pastilles », « Pastilles », « Supprimer ici », « Supprimer partout »](manuel/images/l-inbox-lire-trier-et-repondre/mettre-le-fil-en-sommeil.jpg)

![Le panneau « Jusqu'à quand ? » : quatre échéances usuelles, une autre échéance, « Mettre le message en sommeil » et « Annuler »](manuel/images/l-inbox-lire-trier-et-repondre/jusqu-a-quand.jpg)

Le sommeil est **partagé** : un message endormi l'est pour toute personne qui le voit. Il n'a pas besoin
d'être réveillé à la main — une échéance passée n'est plus un sommeil, et le message revient tout seul.
Une échéance déjà passée est refusée, avec son motif écrit sous le champ.

**La case se retient dans l'adresse de la page** : vous pouvez recharger la page, la mettre en favori ou en envoyer
le lien à un collègue sans que la case se décoche. Elle vaut pour **tous les dossiers** de la boîte tant qu'elle
est cochée, et le bouton « Précédent » du navigateur la décoche comme il défait n'importe quel autre
geste. C'est exactement ce que fait déjà la case « Afficher les affaires en sommeil » du tableau et
de la vue liste d'un channel.

![La case « Afficher les affaires en sommeil » du tableau d'un channel](manuel/images/l-inbox-lire-trier-et-repondre/afficher-les-affaires-en-sommeil.jpg)

**Les pastilles : trier d'un regard.** L'assistant IA du CRM lit chaque mail reçu et lui pose des **pastilles** —
« Spam », « Lead », « Devis / commande », « Facture / paiement », etc. — selon le **descriptif** de chacune
([section 12.6](#definir-les-pastilles-des-mails)). Il ne lit que l'**objet**, l'**expéditeur** et le **début du texte**
(2 000 caractères), jamais une pièce jointe. Un mail neuf est évalué dans la minute environ ; les mails déjà reçus le
sont aussi, en tâche de fond, après les nouveaux, ce qui peut prendre plusieurs heures sur une grosse boîte. Les mails que
vous envoyez ne sont pas évalués.

- **Dans la liste**, chaque conversation montre sous son objet jusqu'à **trois pastilles** — celles de son dernier
  message —, puis « +n » quand il y en a davantage ; survolez « +n » pour lire les autres.
- **Les filtres rapides**, en tête de la liste, sous « **Filtrer par pastille** » : un bouton par pastille de l'espace
  ouvert. Un clic l'active — il se teinte en bleu —, un second le désactive. Avec **plusieurs** pastilles actives, la
  liste garde les messages qui portent **l'une ou l'autre**. Les pastilles archivées sont rangées sous « **Pastilles
  archivées** », replié : un clic le déplie, pour retrouver les mails d'une pastille qu'on a retirée. « **Toutes les
  pastilles** » désactive tout d'un coup. Au clavier, Tab mène d'un bouton à l'autre, Espace ou Entrée l'active ou le
  désactive. Le filtre porte sur le dossier ouvert, se retient dans l'adresse de la page — le bouton Précédent du
  navigateur défait le dernier choix —, et ne propose que les pastilles de l'espace ouvert : changez d'espace pour
  filtrer les mails d'un autre. Si aucun message ne porte les pastilles choisies, la liste le dit et propose « **Toutes
  les pastilles** ».
- **Les pastilles cachées.** Une pastille peut être **cachée** — « Spam » l'est d'office
  ([section 12.6](#definir-les-pastilles-des-mails)) : les conversations qui la portent ne paraissent ni dans la liste, ni
  dans les compteurs des dossiers, ni dans la recherche, tant que vous ne l'activez pas dans les filtres rapides. Son
  bouton porte un **œil barré**. Sous la liste, une ligne compte ce qui est masqué, par exemple « **2 fils masqués
  (Spam)** » ; un clic active la pastille, et les conversations paraissent. Une conversation qui porte une pastille
  cachée et une autre — Spam et Lead — reste masquée sous « Lead » seule : il faut activer Spam. Activer une seule de
  ses pastilles cachées suffit. La fiche d'une affaire montre toujours tous les mails qui y sont classés, et un message
  ouvert par son lien s'ouvre toujours.
- **Dans le message ouvert**, ses pastilles viennent sous l'en-tête ; le survol de chacune dit qui l'a posée, l'IA ou
  une personne. Tant que l'IA ne l'a pas lu, la même ligne dit que les pastilles sont en attente d'évaluation ; si elle
  n'a pas pu, après plusieurs essais, elle dit en rouge que les pastilles n'ont pas pu être évaluées.
- **« Réévaluer les pastilles »** redemande à l'IA de lire le message, sans confirmation. Elle ne défait **jamais** un
  choix fait à la main. Elle est absente d'un mail envoyé.
- **« Pastilles »** ouvre, sous la rangée, la liste des pastilles de l'espace à **cocher ou décocher**. Chaque case
  écrit aussitôt ; à côté, un mot dit l'origine : posée par l'IA, « posée à la main » ou « retirée à la main ». **Un
  choix fait à la main l'emporte toujours** : une réévaluation ne remet pas une pastille que vous avez retirée, ni ne
  retire celle que vous avez posée. Une pastille archivée encore posée sur le message apparaît en dernier : elle se
  décoche, mais ne se recoche pas. « Fermer » ou Échap referment la liste ; ouvrir la confirmation de « Supprimer ici »
  ou de « Supprimer partout » la referme aussi.

Poser, retirer et réévaluer sont réservés aux **administrateurs** et aux **business developers** de l'espace. Les
autres voient les pastilles et la liste, boutons et cases grisés, avec un bandeau qui dit pourquoi. Sans assistant IA
configuré, rien n'est envoyé : les mails attendent, et vous pouvez toujours poser les pastilles à la main.

![La liste d'un dossier : les filtres rapides « Filtrer par pastille » en tête, une pastille active, « Pastilles archivées » déplié et « Toutes les pastilles », et sous l'objet de chaque conversation ses pastilles](manuel/images/l-inbox-lire-trier-et-repondre/pastilles-dans-la-liste.jpg)

![Sous la liste des non classés, la ligne « 2 fils masqués (Spam) », précédée de l'œil barré](manuel/images/l-inbox-lire-trier-et-repondre/fils-masques.jpg)

![La liste « Pastilles de ce message », ouverte sous la rangée de boutons : les cases, et l'origine de chaque pastille posée ou retirée](manuel/images/l-inbox-lire-trier-et-repondre/pastilles-d-un-message.jpg)

**Supprimer un message.** Deux boutons de la rangée suppriment le message ouvert :

- « **Supprimer ici** » le met dans la **corbeille de l'inbox** du CRM : il disparaît de la liste, de l'affaire et de la
  recherche, et ne compte plus nulle part ; votre boîte mail, chez votre fournisseur de messagerie, le garde ;
- « **Supprimer partout** » fait la même chose, et déplace **aussi** le message dans le dossier corbeille de la boîte mail
  qui l'a reçu, dans la minute ; une boîte qui ne répond pas est réessayée. **Restaurer ne l'en ressortira pas.** Ce bouton
  n'apparaît que si le message est arrivé dans une boîte que vous pouvez écrire : la vôtre, ou une boîte de l'espace si
  vous l'administrez.

Chacun ouvre d'abord, sous la rangée, une **confirmation** qui nomme le message, rappelle ce que le bouton va faire et
combien de jours vous pourrez le restaurer. Le curseur s'y pose sur « Annuler », et la touche Échap referme sans rien
faire ; le second bouton, rouge, supprime. Seul le message ouvert est supprimé : les autres messages de la conversation
restent. Peut supprimer qui peut écrire sur le message : sur son affaire s'il est classé, sur une boîte où il est arrivé
sinon — sa titulaire, ou un administrateur de l'espace.

![La confirmation de « Supprimer partout » sous la rangée de boutons : le message nommé, l'effet rappelé, la case « Ne plus demander pendant 1 heure », « Annuler » et « Supprimer partout »](manuel/images/l-inbox-lire-trier-et-repondre/effacer-un-message.jpg)

**Ne plus demander pendant 1 heure.** La confirmation porte cette case, décochée à chaque fois. Cochée, la suppression
suivante se fait, et pendant une heure les deux boutons suppriment **dès le clic**, sans confirmation. Sous la rangée, une
mention le rappelle — « Sans confirmation jusqu'à 17:45 », par exemple — avec « **Redemander** », qui rétablit tout de
suite la confirmation. Ce choix ne vaut que pour **l'onglet** du navigateur où vous l'avez fait : un autre onglet, un
autre appareil ou la fermeture de l'onglet redemandent. Il n'est enregistré nulle part ailleurs.

![La mention « Sans confirmation jusqu'à … » sous la rangée de boutons, et « Redemander »](manuel/images/l-inbox-lire-trier-et-repondre/sans-confirmation.jpg)


**La corbeille de l'inbox.** L'entrée « **Corbeille** », la dernière des dossiers, liste les messages supprimés —
« effacés », dit la corbeille, c'est le même geste — que vous pouvez voir : **ceux que vous avez effacés vous-même**, ou **tous ceux de l'espace** si vous l'administrez — la phrase en
tête de la liste vous le rappelle. Chaque ligne dit qui l'a effacé et quand, la date de son **effacement définitif**, et,
si vous avez choisi « Supprimer partout », l'état du déplacement dans votre boîte : « Déplacé dans la corbeille de la boîte » quand
il est fait, sinon un déplacement en attente, ou impossible, avec sa raison. « **Restaurer** » le remet où il était, sans
confirmation : dans son affaire, ou dans « Non classés ». Passé le délai — trente jours, celui de la corbeille des
affaires —, le message est effacé définitivement, avec ses pièces jointes. La corbeille se retient dans l'adresse de la
page.

![La corbeille de l'inbox : un message effacé, son auteur, sa date d'effacement définitif, son déplacement dans la boîte, et « Restaurer »](manuel/images/l-inbox-lire-trier-et-repondre/corbeille.jpg)

Dans l'historique d'une affaire, un message effacé laisse la ligne « **Message effacé** », avec son objet et la personne
qui l'a effacé ; restauré, il revient, suivi de la ligne « **Message restauré** ». Tout se fait au clavier.

**Agir sur plusieurs conversations à la fois.** Chaque ligne de la liste porte, à gauche, une **case** : cochez-en une
ou plusieurs — cocher n'ouvre pas la conversation. En tête de la liste, le nombre de conversations cochées s'affiche, avec
« **Désélectionner** », un menu **« Action »** et « **Continuer** ». Les actions sont celles d'un message, regroupées :
marquer comme lu ou non lu ; classer dans une affaire ou en retirer ; poser, retirer une pastille ou réévaluer les
pastilles ; mettre en sommeil ou réveiller ; transférer à un membre ; créer des contacts ; supprimer ici ou partout. Une
action que votre rôle ne permet pas reste dans le menu, grisée, avec la mention « non permis ».

![La barre des actions groupées : « 2 fils sélectionnés », « Désélectionner », le menu « Action » et « Continuer », et la case cochée d'une conversation](manuel/images/l-inbox-lire-trier-et-repondre/actions-groupees.jpg)

**Rien ne se fait sans confirmation.** « Continuer » ouvre, sous la barre, une confirmation qui **compte** ce qui sera
touché — « Marquer comme non lus 2 fils (2 messages) ? » — et demande ce qu'il faut : l'affaire, la pastille, l'échéance
du sommeil ou le membre. Une coche vaut pour **tous les messages de la conversation** que la liste montre. Une fois
confirmé, une jauge suit l'avancement, puis un **compte rendu** dit ce qui a été fait, et, s'il y en a, combien de
messages ont été refusés et pourquoi — un message que vos droits ne vous laissent pas modifier, par exemple. Échap
referme la confirmation sans rien faire.

![La confirmation d'une action groupée : ce qui sera touché, compté, puis « Annuler » et le bouton de l'action](manuel/images/l-inbox-lire-trier-et-repondre/confirmation-groupee.jpg)

**« Tout sélectionner ».** Quand un filtre est posé — une pastille, « Seulement moi » ou un expéditeur —, la ligne de
tête propose « **Tout sélectionner** » : toutes les conversations du filtre, **y compris celles que la liste n'affiche
pas**. Le nombre exact est compté et affiché avant d'agir. Sans filtre, le bouton n'apparaît pas : un dossier entier ne
se sélectionne pas d'un clic. Dans la **corbeille**, chaque message a sa case, et « **Restaurer** » restaure la
sélection.

**Filtrer sur un expéditeur.** Dans l'en-tête d'un message ouvert, sous « De : », « **Filtrer sur cet expéditeur** » ne
garde dans la liste que les messages de cette adresse. Une ligne sous les filtres rapides le rappelle — « Expéditeur : »
et l'adresse — avec « **Retirer le filtre** ». Le filtre se retient dans l'adresse de la page.

![Le filtre sur un expéditeur : la ligne « Expéditeur : » et « Retirer le filtre », la liste réduite à ses messages](manuel/images/l-inbox-lire-trier-et-repondre/filtre-expediteur.jpg)

**Transférer un message à un membre.** « **Transférer** », dans la rangée de boutons du message ouvert, ouvre un bloc :
choisissez un **membre** de l'espace, puis « Transférer ». Aucun email n'est envoyé : le membre peut désormais **lire ce
message dans le CRM**, il le retrouve sous « Seulement moi », et une notification le prévient
([section 5.2](#ce-que-le-panneau-montre)). Sous les pastilles du message, une ligne par transfert dit à qui, par qui
et quand ; « **Retirer** » l'annule — seuls celui qui a transféré et celui qui a reçu le voient. Transfèrent les
administrateurs et les business developers ; dans la barre groupée, l'action de transfert fait de même pour toute une
sélection, avec une seule notification.

![« Transférer » : le bloc ouvert et son menu « Membre », et la ligne d'un transfert déjà fait, avec « Retirer »](manuel/images/l-inbox-lire-trier-et-repondre/transferer-un-message.jpg)

**Bloquer un expéditeur.** Quand le **seul** filtre posé est un expéditeur, un administrateur voit « **Bloquer
l'expéditeur** » au bout de la ligne de tête. Le blocage vaut pour **tout l'espace** et se confirme deux fois : la
première fois dit combien de mails reçus de cette adresse iront à la corbeille de l'inbox ; la seconde, en rouge,
bloque. Ses mails déjà reçus passent à la corbeille, et **ses prochains mails y arrivent directement**, sans être classés
ni lus. Rien n'est détruit : ils restent restaurables pendant le délai de la corbeille. On débloque dans Réglages ▸
Expéditeurs bloqués ([section 12.7](#les-expediteurs-bloques)).

![La première confirmation du blocage : l'adresse, le nombre de mails qui iront à la corbeille, « Annuler » et « Continuer »](manuel/images/l-inbox-lire-trier-et-repondre/bloquer-un-expediteur.jpg)

**Créer des contacts depuis les expéditeurs inconnus.** Dans la barre groupée, « **Créer des contacts** » ouvre la liste
des expéditeurs de la sélection qui **ne sont pas encore des contacts**, chacun coché, avec son nom et, si le domaine de
son adresse est celui d'une organisation du carnet, cette organisation. Vérifiez, corrigez, décochez ce qui ne doit pas
l'être, puis « Créer 1 contact » — le bouton compte les lignes cochées. Le compte rendu dit combien de contacts sont créés, ignorés — déjà présents — ou refusés, et
pourquoi ; c'est le même chemin que l'import du carnet. Si tous les expéditeurs sont déjà des contacts, la liste le dit.

![La liste à vérifier : l'expéditrice inconnue cochée, son nom et l'organisation tirée de son domaine, puis « Créer 1 contact »](manuel/images/l-inbox-lire-trier-et-repondre/creer-des-contacts.jpg)

**Demander un plan à l'assistant IA.** Sur la liste des messages, une bulle ronde, « **Assistant IA** », est posée en bas à
droite de la page. Cochez des conversations — jusqu'à 50 — ou, sous un filtre, « **Tout sélectionner** » ; ouvrez la bulle :
un panneau s'ouvre **sans bloquer la page**, on peut continuer de cocher et de lire derrière lui. Écrivez ce que vous voulez
en une phrase libre, 1 000 caractères au plus — « Marque lu et supprime partout », par exemple —, puis « **Proposer un
plan** » (ou Ctrl + Entrée). L'assistant lit **l'objet, l'expéditeur, la date et le début du texte** de chaque conversation
cochée — jamais les pièces jointes — et propose, **conversation par conversation**, des actions : poser ou retirer une
pastille, classer dans une affaire ou en retirer, marquer lu ou non lu, mettre en sommeil, transférer à un membre, supprimer,
bloquer l'expéditeur. Le plan arrive **par lots de cinq conversations** : le panneau dit où il en est, et un bouton coupe la
demande. Chaque action porte son **motif**.

![L'assistant IA : la bulle, le panneau avec la demande écrite, « Proposer un plan », le plan d'une conversation avec ses actions et leurs motifs, « Accepter le plan », « Refuser le plan » et « Tout accepter »](manuel/images/l-inbox-lire-trier-et-repondre/assistant-ia.jpg)

**Rien ne se fait sans vous.** Le plan se lit, puis s'accepte ou se refuse **conversation par conversation** : « **Accepter le plan** »
applique toutes ses actions, dans l'ordre du plan ; « **Refuser le plan** » la laisse telle quelle. On ne modifie pas une action : on
refuse, ou on refait une demande, qui **remplace** le plan. Chaque action passe par le **même geste que sur la page**, avec
vos droits : ce que votre rôle ne permet pas est refusé par le CRM et dit sur la ligne de la conversation, qu'on peut
réessayer. Une action **irréversible** — supprimer partout, bloquer l'expéditeur — porte ce mot et demande **sa propre
confirmation**, la même que sur la page, sous la ligne. Refuser cette confirmation laisse les autres actions faites.
« **Tout accepter** » demande d'abord confirmation, en disant le nombre d'actions et de conversations, et n'applique que les
actions **sans** confirmation : les irréversibles restent proposées, à valider une à une. Après chaque action appliquée, la
liste se met à jour — une conversation classée ou supprimée la quitte —, et sa ligne reste dans le plan, marquée comme faite.

Le plan n'est **conservé nulle part** : le fermer, recharger la page ou changer de dossier le fait disparaître. Sans
assistant — non configuré, ou son serveur ne répond pas —, le panneau en dit la raison et ne propose rien : les gestes de la page
restent entiers. Au clavier, la bulle s'ouvre à Entrée ou à l'Espace, le curseur entre sur la demande, Échap referme le
panneau et rend la main à la bulle, et Tab parcourt les lignes du plan.

Tout cela se fait au clavier : la case se coche à l'Espace, le menu se parcourt aux flèches, et chaque confirmation rend
la main à ce qui l'a ouverte.

**Retirer un message d'une affaire.** Un message rangé dans la mauvaise affaire n'y reste pas.
Sous le message ouvert, en bas et séparée du reste, la commande « **Retirer de l'affaire** »
demande d'abord confirmation. La confirmation dit deux choses, et elles comptent toutes les deux :

- **rien n'est supprimé.** Le message quitte l'affaire et repasse dans les messages non classés,
  d'où vous pouvez le ranger ailleurs. Aucun courrier n'est détruit par ce geste ;
- **vous pourriez cesser de le voir.** Un message est visible soit parce que vous lisez l'affaire
  où il est rangé, soit parce qu'il est arrivé dans une boîte que vous suivez. Si seule la première
  raison s'applique à vous, le retrait vous en prive : le message existe toujours, mais il ne vous
  est plus ouvert, et c'est à une personne qui suit la boîte de le ranger de nouveau. La phrase
  vous le dit **avant** le geste, jamais après.

![La commande « Retirer de l'affaire », sous le message ouvert](manuel/images/l-inbox-lire-trier-et-repondre/retirer-de-l-affaire.jpg)

![La confirmation du retrait : rien n'est supprimé, vous pourriez cesser de voir le message ; « Retirer » et « Annuler »](manuel/images/l-inbox-lire-trier-et-repondre/confirmer-le-retrait.jpg)

« Annuler » referme sans rien envoyer. Si vous ne pouvez pas modifier l'affaire où le message est
rangé, la commande est grisée et un bandeau dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Le serveur reste la règle :
s'il refuse malgré tout, l'écran vous l'écrit sous la confirmation.

**L'affaire garde la mémoire des deux faits.** Dans l'historique de l'affaire, la ligne
« Message reçu » **reste** — le courrier y est bien arrivé, et le produit ne réécrit pas ce qui a
eu lieu — et une ligne « **Message retiré de l'affaire** » vient s'ajouter, avec l'objet du message
et le nom de la personne qui l'a retiré. Le geste se fait entièrement au clavier.

![La ligne « Message reçu » dans l'historique de l'affaire](manuel/images/l-inbox-lire-trier-et-repondre/message-recu.jpg)

**Les pièces d'un courrier dans l'historique.** Sous la ligne d'un message reçu ou envoyé, l'historique de l'affaire liste
ses pièces, avec leur taille, « Aperçu » et « Télécharger » : l'aperçu s'y ouvre comme dans l'inbox, sans quitter la fiche.

![Les pièces d'un message sous sa ligne de l'historique, l'aperçu d'un classeur ouvert](manuel/images/l-inbox-lire-trier-et-repondre/pieces-dans-l-historique.jpg)

**Ce qui n'est pas encore là.** L'inbox n'a pas de recherche propre — la recherche de l'en-tête trouve les messages
([chapitre 4](#retrouver-n-importe-quoi-la-recherche)). La liste montre les cinquante messages les plus récents d'un
dossier, et le dit lorsqu'elle en laisse de côté. **Ce sont bien cinquante messages, pas cinquante conversations** : une
conversation dont une partie seulement tient dans ces cinquante n'en affiche que cette partie, et son compte porte sur
ce qui est affiché. Un message dont l'expéditeur n'a pas transmis de quoi retrouver la conversation reste sur sa propre
ligne.

### 12.3 Écrire et répondre

*Depuis la fiche d'une affaire, ou depuis un message de l'inbox.* Pour enchaîner plusieurs envois à des délais
choisis, voyez les séquences ([chapitre 16](#enchainer-des-relances-les-sequences)).

**Écrire depuis une affaire.** La fiche porte un bouton « Écrire un message ». Choisissez l'adresse
d'expédition, un ou plusieurs destinataires — séparés par une virgule ou un point-virgule —, un
objet et un message, puis « Mettre en file ».

- **Votre adresse par défaut est choisie d'avance** dans le champ de l'adresse d'expédition : celle que vous avez
  cochée comme identité par défaut dans les réglages des identités d'expédition ([chapitre 11.2](#les-adresses-d-expedition)).
  Si vous n'avez qu'une adresse, c'est elle. Si vous en avez plusieurs et qu'aucune n'est par défaut, le champ reste à
  choisir.
- **Seules vos propres adresses sont proposées.** L'adresse de service de l'espace de travail ne sert qu'aux envois
  automatiques, comme le récapitulatif quotidien : personne ne l'emprunte pour écrire, même une administratrice ou un
  administrateur. Si vous n'avez aucune adresse à vous, le formulaire vous dit où en déclarer une.

![Le bouton « Écrire un message » de la fiche d'une affaire](manuel/images/l-inbox-lire-trier-et-repondre/ecrire-un-message.jpg)

**Une copie cachée.** Sous les destinataires, le lien « **Ajouter Cci** » ouvre le champ « Copie cachée (Cci) ». Ces
adresses reçoivent le message **sans qu'aucun autre destinataire ne le sache** : rien, dans le message reçu, ne les
nomme. Elles restent en revanche **visibles dans l'affaire** — l'inbox affiche « Cci : … » sur le message envoyé —, parce
que la copie cachée est cachée aux destinataires, pas à votre équipe.

![Le formulaire d'envoi : la copie cachée remplie, deux pièces jointes, leur total « 2 fichiers, 3,2 Mo sur 10 Mo » et « Mettre en file »](manuel/images/l-inbox-lire-trier-et-repondre/formulaire-d-envoi.jpg)

**Des pièces jointes.** « **Joindre des fichiers** » (le trombone) ouvre le sélecteur de votre ordinateur ; vous pouvez
aussi déposer des fichiers sur le formulaire. Chaque fichier part aussitôt vers le produit — la ligne dit « Envoi du
fichier… » — puis s'affiche avec sa taille et un bouton pour le retirer. Sous la liste, le total est écrit : « 2 fichiers,
3,4 Mo sur 10 Mo ».

![Une pièce jointe en cours d'envoi : « Envoi du fichier… »](manuel/images/l-inbox-lire-trier-et-repondre/envoi-du-fichier.jpg)

- **Dix fichiers et 10 Mo au total**, au plus, par message. Au-delà, le bouton « Mettre en file » s'éteint et le
  formulaire dit lequel des deux plafonds est dépassé ; retirez des fichiers pour continuer. Le bouton reste aussi éteint
  tant qu'un fichier est en cours d'envoi.
- **Un nom accentué est simplifié** : « Proposition révisée.pdf » part sous le nom « Proposition revisee.pdf ».
- **Retirer un fichier, ou annuler le formulaire, le supprime** du produit. Un fichier abandonné autrement — un onglet
  fermé — est effacé de lui-même au bout de 24 heures.
- **Les fichiers envoyés restent dans l'affaire** : le message envoyé les montre comme ceux d'un message reçu. Quand
  l'analyse antivirus est en place, un fichier sain se télécharge, et **un fichier infecté empêche le message de
  partir** : il est marqué en échec, et le dit. Sans antivirus, le message part et ses fichiers sont « non analysés » :
  ils ne se téléchargent qu'après l'avertissement et votre confirmation, comme les pièces reçues.

**Répondre depuis l'inbox.** Un message rangé dans une affaire porte un bouton « Répondre » : le
destinataire et l'objet sont déjà remplis, et votre réponse reste rattachée à la conversation. Un
message **non classé** n'offre pas de réponse : tant qu'il n'appartient à aucune affaire, il n'y a
pas d'adresse à laquelle votre correspondant pourrait répondre. Classez-le d'abord.

![Le bouton « Répondre » d'un message rangé dans une affaire](manuel/images/l-inbox-lire-trier-et-repondre/repondre.jpg)

**Les réponses de votre correspondant reviennent dans l'affaire**, quelle que soit sa messagerie :
le produit place dans chaque message qu'il envoie une adresse de retour qui pointe vers l'affaire.
C'est écrit sous le formulaire, parce que cette adresse n'est pas la vôtre.

**Quand l'espace n'a pas de domaine d'adresses d'affaire, aucun mail ne part.** L'adresse de retour de chaque affaire
est faite du domaine de l'espace ; sans lui, les réponses ne reviendraient nulle part. Le formulaire le dit **dès qu'il
s'ouvre**, en tête, avant que vous rédigiez, et « Mettre en file » reste éteint. Vous pouvez écrire votre message : rien
n'est perdu, et l'envoi redevient possible dès que le domaine est réglé. Seul un super-administrateur le règle, dans
Plateforme ▸ Espaces ([chapitre 32](#la-plateforme-espaces-membres-et-superadministrateurs)) ; s'il ouvre lui-même ce
formulaire, l'avertissement porte le lien vers la fiche de l'espace. Le même avertissement paraît quand vous relisez un
mail préparé par l'assistant.

![Le formulaire d'envoi dans un espace sans domaine : l'avertissement en tête, et « Mettre en file » éteint](manuel/images/l-inbox-lire-trier-et-repondre/envoi-sans-domaine.jpg)

**« Mis en file » n'est pas « envoyé ».** Le produit n'expédie pas au moment où vous validez : il
inscrit votre message dans une file, qu'un service vide ensuite. Tant que ce service n'a pas parlé,
le produit ne prétend pas que votre message est arrivé.

**Ce que le produit peut refuser, et pourquoi :**

| Refus | Ce qu'il faut faire |
|---|---|
| Vous ne pouvez pas écrire au nom de cette affaire | Demander le droit d'écriture sur son dossier |
| Cette adresse d'expédition ne vous est pas attribuée | En choisir une autre dans la liste |
| Aucun mail ne peut partir de cet espace pour l'instant | L'espace n'a pas de domaine d'adresses d'affaire : le demander à un super-administrateur |
| Cette affaire ne peut plus envoyer de mail | Elle est en corbeille, sans channel actif, ou d'un autre espace que l'adresse choisie : la restaurer, ou choisir une adresse de son espace |
| Ajoutez au moins un destinataire | Saisir une adresse |
| Le message est vide | Écrire le message |
| Cette adresse a atteint son plafond du jour | Attendre le lendemain, ou demander un plafond plus haut |
| Une pièce jointe n'est plus disponible | La retirer, puis la joindre de nouveau |
| Les pièces jointes dépassent le plafond | Retirer des fichiers : 10 au plus, 10 Mo au total |

**Votre texte n'est jamais perdu** : un refus laisse le formulaire ouvert, avec ce que vous aviez
écrit.

**Ce qui n'est pas encore là.** Joindre une pièce **déjà reçue** dans l'affaire : un fichier se prend sur votre
ordinateur. Un message qui échoue à partir est marqué en échec et le dit.

### 12.4 Relire et envoyer un mail préparé par l'assistant

*Depuis l'inbox, ou depuis la fiche d'une affaire.* Un assistant relié au CRM par le connecteur
([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant)) peut **préparer** un email pour vous. Il ne
l'envoie jamais : le mail attend que **vous** le relisiez, le modifiiez si besoin et le mettiez en file vous-même.
Personne d'autre que vous ne voit vos mails préparés.

**Dans l'inbox, l'entrée « Mails préparés »** paraît en tête des dossiers, avant « Non classés », dès qu'un mail vous
attend ; le nombre dit combien. Elle disparaît quand il n'en reste aucun. Choisissez-la : la liste montre vos mails
préparés, le plus ancien d'abord, avec leurs destinataires, leur objet, leur affaire et la mention « Préparé par
l'assistant ».

![L'entrée « Mails préparés » de l'inbox et un mail « Préparé par l'assistant » dans la liste](manuel/images/l-inbox-lire-trier-et-repondre/mails-prepares.jpg)

**Choisir un mail ouvre sa relecture** : un bandeau rappelle que le mail n'est pas envoyé, puis le formulaire d'envoi
habituel s'ouvre, déjà rempli — l'adresse d'expédition que l'assistant a proposée (si elle est toujours à vous, sinon
votre adresse par défaut), les destinataires, la copie s'il en a prévu une (un champ « Copie » paraît alors), la copie
cachée, l'objet et le message. Tout se modifie, et vous pouvez joindre des fichiers. **Les fichiers que l'assistant a
joints** sont déjà dans la liste des pièces jointes : ils partent avec le mail, et vous pouvez en retirer un. Le lien de
l'affaire, au-dessus, ouvre sa fiche.

![La relecture d'un mail préparé : le bandeau « Ce mail n'est pas envoyé », le formulaire rempli, « Mettre en file » et « Écarter »](manuel/images/l-inbox-lire-trier-et-repondre/relire-un-mail-prepare.jpg)

- **« Mettre en file »** envoie ce que vous avez sous les yeux, exactement comme un message écrit depuis l'affaire :
  il paraît ensuite dans son fil. Le mail quitte la liste.
- **« Écarter »** demande une confirmation : un mail écarté ne partira jamais. Il quitte la liste.
- **« Ce mail préparé n'est plus en attente »** : il a déjà été mis en file ou écarté — par vous, dans un autre onglet,
  ou par l'assistant à votre demande.

**Le lien que donne l'assistant** ouvre directement cette relecture.

**Sur la fiche d'une affaire**, un encadré « Mail préparé, à relire » paraît au-dessus du bouton « Écrire un message »
pour chaque mail que l'assistant vous a préparé sur cette affaire ; « Relire et envoyer » ouvre la relecture.

![L'encadré « Mail préparé, à relire » de la fiche d'une affaire et son lien « Relire et envoyer »](manuel/images/l-inbox-lire-trier-et-repondre/mail-prepare-sur-la-fiche.jpg)

**Les relances automatiques ne passent pas par là** : une séquence armée depuis la fiche envoie ses paliers seule, comme
avant ([chapitre 16](#enchainer-des-relances-les-sequences)).

### 12.5 Suivre ses envois : en file, envoyés, échecs

*Dans l'inbox, en tête des dossiers.* Un message que vous envoyez ne part pas à l'instant : il est **mis en file**, et le
service d'envoi le remet au serveur de votre adresse d'expédition dans la minute. Trois entrées, sous « Mails préparés »
et avant « Non classés », montrent ce qu'il en est, **pour toute l'équipe** : chacun voit les envois des affaires qu'il
peut lire, les siens comme ceux de ses collègues. Le nombre à côté de chaque entrée dit combien d'envois elle contient ;
« Échecs » porte en plus une pastille rouge tant qu'un envoi a échoué.

- **« En file »** : les envois qui attendent leur départ, du plus proche au plus lointain. Chaque ligne dit l'heure
  prévue, ou *au prochain passage* quand elle est passée. Un envoi qu'une panne a retardé dit aussi combien d'essais ont
  eu lieu et pourquoi : le service réessaie, de plus en plus espacé. Un envoi marqué *en cours d'envoi* est en train de
  partir.
- **« Envoyés »** : les envois partis, du plus récent au plus ancien, avec la date d'envoi. Un bouton sous la liste
  montre les plus anciens.
- **« Échecs »** : les envois que le service a renoncé à remettre, avec **le motif en toutes lettres** — par exemple « le
  serveur d'envoi a refusé l'identifiant ou le mot de passe ». Un motif que le produit ne reconnaît pas est dit *cause non
  reconnue*, sans jamais montrer le code technique.

![Les trois entrées « En file », « Envoyés » et « Échecs », un envoi en échec avec son motif, et « Réessayer »](manuel/images/l-inbox-lire-trier-et-repondre/outbox-echecs.jpg)

**Choisir un envoi ouvre son détail** : les destinataires, la copie et la copie cachée s'il y en a, l'adresse
d'expédition, l'auteur, l'affaire (le lien ouvre sa fiche), la date, le motif, puis le message.

- **« Annuler l'envoi »** (dossier « En file ») demande une confirmation qui nomme l'objet et rappelle que le message ne
  partira pas. Confirmé, l'envoi quitte la file, et le fil de l'affaire garde une ligne *Envoi annulé*, avec son objet et
  la personne qui l'a annulé. « Garder en file », ou la touche Échap, renonce.

  ![Un envoi en file retardé par une panne (« 1 essai — le serveur d'envoi a refusé la connexion ») et la confirmation « Annuler l'envoi »](manuel/images/l-inbox-lire-trier-et-repondre/outbox-annuler.jpg)

- **« Réessayer »** (dossier « Échecs ») remet l'envoi en file aussitôt, sans confirmation, sous l'adresse d'expédition
  choisie à l'origine. Corrigez d'abord la cause si elle dépend de vous — un mot de passe changé se met à jour dans
  Réglages ▸ Identités d'expédition ([section 11.2](#les-adresses-d-expedition)).
- **Un message en cours d'envoi ne s'annule plus** : il est déjà en train de partir.
- **« Un premier essai a été interrompu : le message a pu partir »** : le service s'est arrêté pendant un envoi, et
  personne ne peut savoir si le message est parti. Le produit refuse alors de l'annuler, plutôt que de vous dire
  « annulé » d'un message que votre correspondant a peut-être reçu. Le service le réessaiera.

**Qui peut annuler et réessayer.** L'auteur de l'envoi, et les administrateurs de l'espace de travail, à condition de
pouvoir modifier l'affaire. Les autres voient l'envoi, et les boutons sont grisés avec une phrase qui le dit : « Seuls son
auteur et les administrateurs de l'espace qui modifient l'affaire peuvent l'annuler ou le réessayer. » La règle est tenue
par le serveur, quel que soit l'écran.

**« Seulement moi » ne s'applique pas aux envois** : la case filtre le courrier reçu et classé ; les trois entrées
montrent tous les envois que vous pouvez lire.

### 12.6 Définir les pastilles des mails

*Réglages ▸ Pastilles des mails.*

Cet écran liste les pastilles que l'IA peut poser sur les mails reçus ([section 12.2](#l-inbox-lire-et-trier-le-courrier-recu)).
Chaque espace de travail en reçoit **neuf par défaut** : Spam, Lead, Devis / commande, Facture / paiement, Support
client, Partenariat, Recrutement, Newsletter et Administratif. Chaque ligne montre la pastille, puis son **descriptif** :
c'est le texte que l'IA lit pour décider si un mail porte la pastille. Un bon descriptif dit quels mails sont concernés,
en une ou deux phrases.

![Réglages ▸ Pastilles des mails : chaque pastille et son descriptif, « Nouvelle pastille » et « Afficher les archivées »](manuel/images/l-inbox-lire-trier-et-repondre/pastilles-des-mails.jpg)

- **« Nouvelle pastille »** ouvre la fiche dans la page : un **Nom** (40 caractères au plus, unique dans l'espace, sans
  tenir compte des majuscules), une **Couleur** parmi cinq, et le **Descriptif pour l'IA** (500 caractères au plus).
  « Modifier » rouvre la même fiche. Un nom déjà pris est refusé sous les champs ; s'il appartient à une pastille
  archivée, le message vous invite à cocher « Afficher les archivées » pour la retrouver et la désarchiver.
- **« Archiver »** demande une confirmation, dans la ligne : une pastille archivée **n'est plus posée**, ni par l'IA ni à
  la main, mais **elle reste affichée sur les mails qui la portent**, marquée archivée, et le filtre de l'inbox la
  propose encore. Rien n'est supprimé.
- **« Afficher les archivées »** les ramène en fin de liste, avec la mention « Archivée » et le seul bouton
  « **Désarchiver** », qui la rend aussitôt, sans confirmation.
- **« Cacher ses mails dans l'inbox »**, la case de la fiche, rend une pastille **cachée** : les conversations qui la
  portent ne paraissent dans l'inbox et dans la recherche que si on l'active dans les filtres rapides
  ([section 12.2](#l-inbox-lire-et-trier-le-courrier-recu)). Elle est décochée pour une pastille nouvelle ; **Spam** est
  cachée d'office, et vous pouvez la décocher. Une pastille cachée porte la mention « **Cachée** » dans la liste, et une
  pastille cachée puis archivée masque encore ses mails.

![Une pastille archivée, « Newsletter », en fin de liste : la mention « Archivée » et « Désarchiver »](manuel/images/l-inbox-lire-trier-et-repondre/pastille-archivee.jpg)

![La fiche d'une pastille : Nom, Couleur et Descriptif pour l'IA, avec son aide](manuel/images/l-inbox-lire-trier-et-repondre/fiche-d-une-pastille.jpg)

Tous les membres de l'espace lisent cet écran : chacun peut savoir ce que l'IA cherche. Seuls les **administrateurs**
créent, modifient et archivent ; les autres voient les boutons grisés, avec un bandeau qui dit pourquoi
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Une modification vaut pour les mails
évalués **ensuite** : les pastilles déjà posées ne changent pas d'elles-mêmes, et « Réévaluer les pastilles » relance un
message précis. Tout se fait au clavier.

### 12.7 Les expéditeurs bloqués

*Réglages ▸ Expéditeurs bloqués.*

Cet écran liste les adresses bloquées de l'espace ([section 12.2](#l-inbox-lire-et-trier-le-courrier-recu)) : chaque
ligne porte l'adresse, puis **qui l'a bloquée et quand**. Les mails de ces adresses vont directement à la corbeille de
l'inbox.

![Réglages ▸ Expéditeurs bloqués : l'adresse, « Bloqué par … le … » et « Débloquer »](manuel/images/l-inbox-lire-trier-et-repondre/expediteurs-bloques.jpg)

« **Débloquer** » ouvre une confirmation courte, sous la ligne : les prochains mails de l'adresse arriveront de nouveau
dans l'inbox ; **ceux qui sont déjà dans la corbeille y restent** — restaurez-les depuis la corbeille si vous en avez
besoin. Tous les membres lisent cet écran ; seuls les **administrateurs** débloquent, les autres voient le bouton grisé,
avec un bandeau qui dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). On ne
bloque pas d'ici, mais depuis l'inbox. Tout se fait au clavier.

## 13. Consulter l'état de la messagerie

**Où.** Barre latérale ▸ **Réglages** ▸ « État de la messagerie ».

![L'écran État de la messagerie : les deux compteurs et le tableau des boîtes](manuel/images/consulter-l-etat-de-la-messagerie/etat-de-la-messagerie.jpg)

**Qui.** Un administrateur de l'espace de travail voit **tous** les comptes de messagerie entrante
du workspace, la boîte système comprise. Un membre ordinaire ne voit que **sa propre boîte**, s'il en
possède une ; sans boîte propre et sans droit d'administration, l'écran affiche « Aucune boîte à
superviser » plutôt qu'un tableau vide qui prétendrait avoir cherché sans rien trouver.

![L'état vide « Aucune boîte à superviser »](manuel/images/consulter-l-etat-de-la-messagerie/aucune-boite.jpg)

**Ce que le tableau montre, par boîte :**

- **Dernière relève réussie** — la date et l'heure du dernier relevé qui a abouti. Une boîte jamais
  relevée l'annonce en toutes lettres : « Jamais relevée », et non une case vide.
- **Dernier incident** — si la boîte est en échec, un texte compréhensible : « Authentification
  refusée », « Hôte injoignable », « Connexion refusée », « Échec TLS », « Délai dépassé » ou
  « Erreur de protocole ». Le produit ne montre jamais le message technique brut renvoyé par votre
  serveur mail, qui peut contenir des détails de connexion.

  L'incident est écrit **par la relève elle-même**, comme par le test de connexion des réglages : une boîte
  que son fournisseur refuse paraît en échec dès le relevé suivant. Une relève qui aboutit efface l'incident.

![Une boîte « Jamais relevée »](manuel/images/consulter-l-etat-de-la-messagerie/jamais-relevee.jpg)

![Une boîte en échec : « Authentification refusée »](manuel/images/consulter-l-etat-de-la-messagerie/incident-auth-failed.jpg)

![Une boîte en échec : « Hôte injoignable »](manuel/images/consulter-l-etat-de-la-messagerie/incident-host-unreachable.jpg)

![Une boîte en échec : « Connexion refusée »](manuel/images/consulter-l-etat-de-la-messagerie/incident-connection-refused.jpg)

![Une boîte en échec : « Échec TLS »](manuel/images/consulter-l-etat-de-la-messagerie/incident-tls-failed.jpg)

![Une boîte en échec : « Délai dépassé »](manuel/images/consulter-l-etat-de-la-messagerie/incident-timeout.jpg)

![Une boîte en échec : « Erreur de protocole »](manuel/images/consulter-l-etat-de-la-messagerie/incident-protocol-error.jpg)

**Ce que les deux chiffres montrent :** le nombre de messages **en attente d'envoi** (mis en file ou
en cours d'envoi) et le nombre d'**échecs définitifs** — un envoi qui a épuisé ses tentatives de
reprise. Un membre ordinaire ne compte que la file des affaires qu'il a le droit de lire ; un
administrateur compte celle de tout l'espace de travail.

**Ce que cet écran ne fait pas.** Il **lit**, il n'agit pas : aucun bouton ne relance une relève,
n'acquitte un incident ni ne modifie un réglage depuis cette page. La donnée est lue à l'ouverture ;
rafraîchissez la page pour la mettre à jour.

### 13.1 Ce qui n'est pas encore là

- **Aucune alerte n'est envoyée** lorsqu'un compte tombe en erreur : cet écran est le seul endroit où
  le constater.
- **La relève n'est pas instantanée** : elle a lieu à intervalles réguliers, fixés à l'installation du CRM et non
  depuis cet écran. Un message arrivé dans votre boîte paraît dans le CRM au passage suivant.
- **Après un mot de passe refusé, le CRM espace ses essais.** Il attend 5, puis 10, 20 et 40 minutes, puis une heure
  au plus, pour ne pas faire verrouiller la boîte par votre fournisseur. Enregistrer un nouveau mot de passe, ou réussir
  un test de connexion dans Réglages ▸ Comptes de messagerie entrante, relance la relève aussitôt.
- **Aucun écran ne suspend une boîte.** Pour arrêter la relève d'une boîte, demandez-le à l'exploitant du CRM.

## 14. Écrire des modèles d'emails et les prévisualiser

**Où.** Barre latérale ▸ **Réglages** ▸ « Modèles d'emails ».

![L'écran Modèles d'emails : une ligne par modèle, son objet, « Prévisualiser », « Modifier » et « Nouveau modèle »](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/modeles-d-emails.jpg)

**À quoi cela sert.** Un modèle est un texte que vous écrivez **une fois** et que tout l'espace de
travail réemploie : une relance sans réponse, une prise de contact. Il porte des **trous** —
`{{card.title}}`, `{{contact.full_name}}` — que le produit remplace par les valeurs de l'affaire
concernée. Deux personnes qui écrivent au même prospect envoient ainsi le même texte.

**Qui.** Tout membre de l'espace de travail **lit** les modèles et peut les prévisualiser. Les
**écrire** — créer, modifier, supprimer — est réservé aux administrateurs et aux business developers. Pour un autre
rôle, ces commandes restent visibles, grisées, et un bandeau dit pourquoi
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).

**La liste.** Une ligne par modèle : son **nom** — unique dans l'espace de travail — puis son
**objet**. L'objet y est montré **tel qu'il est écrit**, trous compris : la liste n'est pas une
prévisualisation, et elle n'a pas d'affaire sur laquelle remplir les trous.

### 14.1 Écrire un modèle

« Nouveau modèle » ouvre la fiche, sous la liste — jamais dans une fenêtre qui recouvrirait l'écran.
Trois champs : le **nom**, l'**objet** et le **corps du message**.

**Les variables disponibles sont proposées sous le corps**, en douze boutons. Un clic insère la
variable **à l'endroit du curseur**, dans le champ que vous venez de quitter — l'objet ou le corps.
Vous pouvez aussi les taper à la main : rien ne vous en empêche.

**Les champs de l'affaire** de votre espace ([section 18.16](#les-champs-communs-a-toute-affaire)) forment un second
groupe de boutons, chacun sous le libellé du champ : un clic insère `{{card.field.<clé>}}`, par exemple
`{{card.field.siret}}`. À l'envoi, la variable prend la valeur du champ sur l'affaire, mise en forme selon son type — une
date en jour/mois/année, un choix par son libellé, une case par Oui ou Non, une personne ou un contact par son
nom ; un champ vide laisse un trou vide, que la prévisualisation signale comme les autres. Un champ archivé n'est plus
proposé, et un modèle ne peut plus le citer.

![La fiche d'un nouveau modèle : le corps du message, les variables disponibles et « Enregistrer »](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/nouveau-modele.jpg)

**Une variable qui n'existe pas est refusée**, et le produit dit **dans quel champ** elle se trouve :
« L'objet emploie une variable qui n'existe pas ». C'est le serveur qui refuse, pas l'écran — ce qui
signifie que la faute ne peut pas passer par un autre chemin et se découvrir chez le destinataire.
Votre saisie n'est pas effacée : corrigez la variable et réenregistrez.

Les autres refus sont dits de la même façon : un nom de plus de 120 caractères, un objet de plus de
300, un corps de plus de 20 000, ou un nom déjà employé par un autre modèle.

### 14.2 Prévisualiser un modèle sur une affaire réelle

« Prévisualiser », sur la ligne d'un modèle, ouvre un panneau à trois choix :

- **l'affaire** — obligatoire. Aucune n'est choisie d'avance : le produit ne devine pas de quelle
  affaire vous voulez parler ;
- **le contact** — facultatif. La liste porte **tous** les contacts que vous pouvez lire, et pas
  seulement ceux qui sont rattachés à l'affaire choisie. **Quand l'affaire choisie n'a qu'un seul
  contact rattaché, il est choisi pour vous** ; si elle en a plusieurs, ou aucun, le champ reste sur
  « Aucun contact », car le produit ne devine pas lequel vous visez. Un contact que vous avez choisi
  vous-même n'est jamais remplacé quand vous changez d'affaire ;
- **l'identité d'expédition** — facultative. Aucune n'est choisie d'avance non plus : plusieurs
  identités peuvent être « par défaut », chacune pour une personne ou pour le service, et le produit ne tranche pas à
  votre place.

**Une affaire rattachée à plusieurs channels** fait paraître un quatrième choix, **« Rattachement »**, juste après
l'affaire. Chaque rattachement a sa propre étape, son montant et sa prochaine action : le choix dit lesquels remplissent
`{{card.step}}`, `{{card.amount}}`, `{{card.next_action}}` et `{{card.channel}}`. Chaque option se lit « Track ›
Channel » ; le plus ancien rattachement est choisi d'avance, parce que c'est lui que le produit emploie quand rien
d'autre n'est désigné. Une affaire qui n'a qu'un rattachement ne montre pas ce choix. Une **relance** automatique
emploie, elle, le rattachement sur lequel sa séquence a été armée
([chapitre 16](#enchainer-des-relances-les-sequences)).

![Le choix « Rattachement » de la prévisualisation, sous une affaire rattachée à deux channels](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/rattachement.jpg)

« Prévisualiser » affiche alors l'**objet** et le **corps** exactement tels qu'ils partiront, retours
à la ligne compris.

**Les trous sans valeur sont NOMMÉS.** Si l'affaire n'a pas de montant, ou si vous n'avez choisi
aucune identité, le produit rend ces trous **vides** — jamais un tiret, qui se lirait comme une
valeur — et l'écrit sous le message : « 2 variables sans valeur », suivi de la liste des variables
concernées, dans la graphie exacte que vous avez tapée. C'est ce qui vous permet de voir le manque
**avant** l'envoi, plutôt que le destinataire après.

![La prévisualisation d'un modèle sur une affaire : l'objet, le corps rendu et la liste des variables sans valeur](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/previsualisation.jpg)

Quand toutes les variables employées ont une valeur, **rien n'est affiché** : l'absence de message
dit déjà que tout est rempli.

**Si aucune affaire n'est choisie**, ou si l'affaire choisie ne vous est plus lisible, le produit
écrit « Aucun rendu : choisissez une affaire, ou l'affaire choisie n'est plus lisible ». Les deux
causes sont volontairement dites ensemble : les distinguer révélerait l'existence d'affaires que vos
droits vous cachent.

### 14.3 Supprimer un modèle

Le bouton vit **dans la fiche** du modèle, et non sur sa ligne : un geste qui détruit ne se déclenche
pas depuis une liste qu'on parcourt du regard. Il demande une confirmation qui **nomme** le modèle et
dit ce qui est perdu : « Le texte du modèle est définitivement perdu. »

![La confirmation de suppression, qui nomme le modèle : « Le texte du modèle est définitivement perdu. »](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/supprimer.jpg)

Il n'y a **pas de corbeille** pour un modèle : il ne contient aucun travail, c'est un texte. Une fois
supprimé, il faut le réécrire.

### 14.4 Le fuseau horaire de l'espace

**Où.** Barre latérale ▸ **Réglages** ▸ « Fuseau horaire ».

![L'écran du fuseau horaire de l'espace : le champ « Fuseau horaire », l'heure qu'il est dans ce fuseau, et « Enregistrer »](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/fuseau-horaire.jpg)

**À quoi cela sert.** Les heures qu'un modèle écrit dans un message — la **prochaine action** de l'affaire,
`{{card.next_action_at}}`, et les champs de l'affaire de type « date et heure » — sont écrites à l'heure du **fuseau de
l'espace de travail**, heure d'été comprise. Un espace neuf est à `Europe/Paris` : une échéance à 11:00 à Paris s'écrit
11:00, et non 09:00 comme le faisait le temps universel. Un espace installé à Montréal choisit `America/Montreal`, et ses
messages portent l'heure de Montréal.

**Qui.** Tout membre de l'espace **lit** le fuseau. Le **régler** est réservé à l'administrateur de l'espace ; pour un
autre rôle, le champ et « Enregistrer » restent visibles, grisés, et un bandeau dit pourquoi
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).

**Le régler.** Choisissez le fuseau dans la liste, rangée par région ; **tapez le début de son nom** pour y aller
directement. Puis « Enregistrer ». Sous le champ, l'écran écrit l'heure qu'il est dans le fuseau choisi et, si votre
appareil est dans un autre fuseau, l'écart entre les deux : de quoi vérifier d'un coup d'œil que `Europe/Paris` est bien
ce que vous croyez. Rien n'est écrit avant « Enregistrer ». Le réglage vaut pour les messages écrits **ensuite** : un
message déjà écrit garde son texte. Le changement est inscrit au journal d'audit de l'espace.

**Ce que ce réglage ne change pas.** Les dates affichées à l'écran restent celles de votre appareil. Le récapitulatif
quotidien par e-mail garde son heure d'envoi. La liste ne propose que les noms de fuseau les plus courants : le fuseau
déjà réglé y figure toujours, même s'il porte un ancien nom, par exemple `America/Montreal`.

### 14.5 Ce qui n'est pas encore offert

- **Aucun envoi depuis cet écran.** La prévisualisation montre ; elle n'expédie rien. Un modèle part par une
  **séquence de relance** ([chapitre 16](#enchainer-des-relances-les-sequences)) ; le formulaire « Écrire un message »
  d'une affaire ne propose pas encore de partir d'un modèle.
- **La signature** n'appartient pas au modèle : elle est celle de l'identité d'expédition, ajoutée à la fin de chaque
  message ([chapitre 15](#signer-les-messages-expedies-depuis-une-identite)).

![Le bouton « Écrire un message » de la fiche d'une affaire, dont le formulaire ne part pas encore d'un modèle](manuel/images/ecrire-des-modeles-d-emails-et-les-previsualiser/ecrire-un-message.jpg)

## 15. Signer les messages expédiés depuis une identité

**Où.** Barre latérale ▸ **Réglages** ▸ « Identités d'expédition », puis « Configurer » sur
l'identité concernée.

![L'écran Identités d'expédition et le bouton « Configurer » d'une identité](manuel/images/signer-les-messages-expedies-depuis-une-identite/identites-d-expedition.jpg)

**À quoi cela sert.** Une signature est le pied de message que vos destinataires liront sous chaque
courriel parti depuis cette adresse : votre nom, votre fonction, votre société, un téléphone. Vous
l'écrivez **une fois**, et le produit l'ajoute ensuite à **tous** les messages expédiés depuis cette
identité — ceux que vous composez à la main comme ceux que le produit enverra pour vous.

**La signature appartient à l'ADRESSE, pas à vous.** Si vous expédiez depuis deux adresses —
`contact@` et `recrutement@`, par exemple —, chacune porte la sienne, et vous les remplissez
séparément. C'est voulu : on ne signe pas de la même façon selon l'adresse sous laquelle on écrit.
L'identité de service de l'espace de travail, qui n'appartient à personne en particulier, a elle
aussi la sienne.

### 15.1 Écrire, modifier, supprimer une signature

Le champ **Signature** se trouve dans le formulaire, juste après le nom d'expéditeur. Il accepte
plusieurs lignes, et les conserve telles que vous les écrivez : les retours à la ligne et les
alignements que vous posez sont ceux que votre destinataire verra.

![Le bouton « Configurer » d'une identité d'expédition](manuel/images/signer-les-messages-expedies-depuis-une-identite/configurer.jpg)

- **Écrire** : remplissez le champ, puis « Enregistrer ». C'est immédiat, et cela vaut pour le
  prochain message.
- **Modifier** : rouvrez « Configurer ». Le champ est prérempli avec la signature enregistrée — le
  produit ne vous demande jamais de la réécrire de mémoire.
- **Supprimer** : **videz le champ**, puis « Enregistrer ». La signature disparaît, et les messages
  suivants partent sans elle.

![Le formulaire d'une identité, son champ Signature rempli sur deux lignes, et « Enregistrer »](manuel/images/signer-les-messages-expedies-depuis-une-identite/champ-signature.jpg)

Une signature est limitée à **2 000 caractères**. Au-delà, l'enregistrement est refusé et le produit
vous le dit : rien n'est écrit à moitié.

### 15.2 Où la signature apparaît dans le message

Elle est ajoutée **à la fin** du corps, après une ligne vide et une ligne de séparation composée de
deux tirets. C'est la convention que les logiciels de messagerie reconnaissent pour replier ou
griser une signature :

```
Bonjour,

voici le devis dont nous avons parlé.

-- 
Camille Martin — Business developer
Votre société
```

**Ce que vous voyez dans le CRM est exactement ce qui est parti.** Le message conservé par le
produit porte sa signature : il n'y a pas d'un côté ce que vous avez écrit et de l'autre ce que
votre destinataire a reçu.

**Dans la liste des identités**, une pastille « Signature » marque les identités qui en portent une.
La signature elle-même n'y est pas montrée — elle serait trop longue pour une ligne de liste ; c'est
sa **présence** qui vous intéresse d'un coup d'œil.

![Une identité de la liste, avec sa pastille « Signature »](manuel/images/signer-les-messages-expedies-depuis-une-identite/signature.jpg)

### 15.3 Ce qui n'est pas offert

- **Une signature est du texte, jamais de la mise en forme riche.** Pas de gras, pas de logo, pas de
  lien cliquable : toute la messagerie du produit expédie du texte, et une signature en HTML
  arriverait chez votre destinataire avec ses balises en toutes lettres.
- **Aucun trou dans une signature.** `{{contact.full_name}}` écrit dans une signature part
  **littéralement**. Les trous sont une propriété des modèles d'emails ([chapitre 14](#ecrire-des-modeles-d-emails-et-les-previsualiser)), pas des
  signatures.
- **Un message vide ne part pas, même signé.** Si vous laissez le corps vide, le produit refuse
  l'envoi : une signature seule n'est pas un message.
- **Aucune signature commune à tout l'espace de travail.** Chaque identité porte la sienne, ou n'en
  porte pas.

## 16. Enchaîner des relances : les séquences

**Où.** Deux endroits, et le partage est délibéré : la **cadence** s'écrit dans Barre latérale ▸
**Réglages** ▸ « Séquences de relance » ; elle **s'arme** depuis la fiche de l'affaire qu'elle doit
relancer, dans le bloc « Relance automatique », sous les coûts.

![L'écran Séquences de relance : la séquence « Relance en trois temps », ses trois paliers, et « Nouvelle séquence »](manuel/images/enchainer-des-relances-les-sequences/sequences.jpg)

**À quoi cela sert.** Une séquence enchaîne plusieurs **modèles d'emails** ([chapitre 14](#ecrire-des-modeles-d-emails-et-les-previsualiser)) à des délais
choisis. Armée sur une affaire qui n'avance plus, elle expédie le premier modèle après son délai, le
deuxième après le sien, et ainsi de suite — **et elle s'arrête dès qu'une réponse arrive**.

![Le bloc « Relance automatique » de la fiche d'une affaire figée : la séquence et l'adresse d'expédition à choisir](manuel/images/enchainer-des-relances-les-sequences/relance-automatique.jpg)

**Qui.** Tout membre de l'espace de travail **lit** les séquences. Les **écrire** — créer, modifier,
réordonner, supprimer — est réservé aux administrateurs et aux business developers. **Armer** une relance sur une
affaire suppose le droit d'y **écrire**. Sans ce droit, les commandes restent visibles, grisées, et un bandeau dit
pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) ; le serveur reste la règle, et
un refus de dernière minute s'écrit sous la commande.

### 16.1 Écrire une cadence

« Nouvelle séquence » ouvre la fiche, sous la liste. Un seul champ pour commencer : le **nom**,
unique dans l'espace de travail.

**Les paliers n'apparaissent qu'une fois la séquence enregistrée**, et ce n'est pas une contrainte
d'écran : un palier appartient à une séquence, et il ne peut pas être posé avant qu'elle existe. La
fiche vous le dit — « Enregistrez la séquence pour lui ajouter des paliers ».

![La fiche d'une nouvelle séquence : le nom, « Enregistrer », et « Enregistrez la séquence pour lui ajouter des paliers »](manuel/images/enchainer-des-relances-les-sequences/nouvelle-sequence.jpg)

**Un palier, c'est un modèle et un délai.** Choisissez le modèle dans la liste, tapez le délai en
jours, « Ajouter le palier ». Le palier prend le **rang suivant** : vous n'avez jamais à saisir une
position.

![Le bouton « Ajouter le palier »](manuel/images/enchainer-des-relances-les-sequences/ajouter-le-palier.jpg)

**LE DÉLAI SE COMPTE DEPUIS LE PALIER PRÉCÉDENT**, et le tout premier depuis l'armement. C'est ce
que « J+3 », « J+7 », « J+14 » veulent dire dans la liste : trois jours après l'armement, puis sept
jours après le premier envoi, puis quatorze après le deuxième. Un palier glissé au milieu d'une
cadence ne vous oblige donc à rien renuméroter.

**Le délai va de 1 à 365 jours.** Zéro est refusé : un palier de délai nul partirait en même temps
que celui qui le précède, ce qui n'est pas une cadence mais un doublon.

**Un même modèle peut servir plusieurs paliers** : les paliers 1 et 3 d'une cadence peuvent employer tous deux
« Relance sans réponse ».

### 16.2 Changer l'ordre des paliers

Deux flèches par ligne, **Monter** et **Descendre**. La flèche qui n'a pas de sens — monter le
premier, descendre le dernier — reste **visible mais inactive** : elle ne disparaît pas, sans quoi
les boutons sauteraient d'une ligne à l'autre sous votre curseur.

![Les trois paliers d'une cadence, J+3, J+7 et J+14, avec leurs flèches Monter et Descendre et leur bouton « Retirer »](manuel/images/enchainer-des-relances-les-sequences/paliers.jpg)

**L'ordre est enregistré immédiatement**, et la liste est **relue** : ce que vous voyez après un
déplacement est ce que le produit a réellement retenu, jamais un affichage optimiste. Si vos droits
ne permettent pas l'écriture, le produit écrit « Aucun palier n'a été réordonné » — jamais un succès
qui n'a pas eu lieu.

**« Retirer » ne demande aucune confirmation**, et c'est voulu : retirer un palier ne détruit aucun
texte. Le modèle reste, la séquence reste, et reposer le palier est un formulaire de deux champs.

### 16.3 Prévisualiser les paliers sur des données d'exemple

Pour lire ce qu'une cadence enverra sans quitter la fiche, deux boutons :

- **« Aperçu »**, sur la ligne d'un palier, déplie sous elle l'**objet** et le **corps** de son modèle, suivis de votre
  signature. Un second clic replie. Un seul palier est déplié à la fois ;
- **« Prévisualiser la séquence »**, à droite du titre « Paliers », montre tous les paliers l'un sous l'autre, chacun
  titré par son rang et ses deux délais : « Palier 2 · J+7 — J+10 depuis l'armement ». « Fermer l'aperçu » le referme.

![« Aperçu » sur la ligne d'un palier : l'objet et le corps de son modèle, sur les données d'exemple](manuel/images/enchainer-des-relances-les-sequences/apercu-d-un-palier.jpg)

![Le titre « Paliers » et le bouton « Prévisualiser la séquence »](manuel/images/enchainer-des-relances-les-sequences/previsualiser-la-sequence.jpg)

![L'aperçu de la séquence : chaque palier, son rang et ses deux délais, puis « Fermer l'aperçu »](manuel/images/enchainer-des-relances-les-sequences/apercu-de-la-sequence.jpg)

**LES DONNÉES SONT FICTIVES**, et l'écran le dit au-dessus de chaque aperçu : « Aperçu avec des données d'exemple :
M. Dupont, ENTREPRISE INC, Projet exemple. » L'affaire et le contact sont toujours les mêmes, avec un montant de
12500.00 EUR et une prochaine action datée. Aucune variable ne reste vide. Pour voir un modèle appliqué à une **vraie**
affaire, et repérer ses trous, prévisualisez-le depuis l'écran des modèles
([chapitre 14.2](#previsualiser-un-modele-sur-une-affaire-reelle)).

**L'EXPÉDITEUR, LUI, EST LE VÔTRE** : votre identité d'envoi par défaut, ou à défaut votre unique identité, avec sa
signature. Si vous n'en avez aucune, ou plusieurs sans défaut, l'expéditeur est fictif, et l'écran le dit au-dessus de
l'aperçu.

**Rien n'est calculé avant votre clic**, et un modèle employé par deux paliers n'est rendu qu'une fois. Si le rendu
échoue, « Réessayer » le redemande ; un modèle devenu illisible est signalé en une phrase.

![Un aperçu qui n'a pas pu être rendu, et « Réessayer »](manuel/images/enchainer-des-relances-les-sequences/apercu-en-echec.jpg)

### 16.4 Supprimer une séquence

Le bouton vit **dans la fiche**, jamais sur la ligne de la liste : un geste destructeur ne se
déclenche pas depuis une liste qu'on parcourt. La confirmation **nomme la séquence** et dit combien
de paliers partiront avec elle.

**Une séquence qui relance actuellement une affaire ne peut pas être supprimée**, et la confirmation
vous en avertit avant que vous ne cliquiez. Interrompez la relance depuis l'affaire concernée, puis
réessayez.

**Un modèle employé par une séquence ne peut pas être supprimé non plus** ([chapitre 14](#ecrire-des-modeles-d-emails-et-les-previsualiser)) : retirez-le
d'abord des paliers qui l'emploient.

### 16.5 Armer une relance sur une affaire

Ouvrez la fiche de l'affaire, descendez jusqu'au bloc **« Relance automatique »**. Deux choix : la
**séquence**, et l'**adresse d'expédition** depuis laquelle les messages partiront. La séquence n'est jamais choisie
d'avance. L'adresse l'est **si vous êtes le responsable de l'affaire** : c'est alors votre adresse par défaut, ou votre
unique adresse. Sinon, vous la choisissez. Seules vos propres adresses sont proposées : l'adresse de service ne signe
pas de relance.

![Le bloc « Relance automatique » rempli : la séquence, l'adresse d'expédition, et « Armer la relance »](manuel/images/enchainer-des-relances-les-sequences/armer.jpg)

**L'affaire doit être « figée »**, c'est-à-dire immobile dans son étape depuis plus longtemps que le
seuil de relance de cette étape ([chapitre 7](#les-affaires-figees-ce-qui-dort-depuis-trop-longtemps)). Si elle ne l'est pas, le produit vous le
dit : « Cette affaire n'a pas dépassé le seuil d'inactivité de son étape ». Faites avancer l'affaire,
ou attendez — une relance automatique n'a de sens que sur une conversation qui s'est arrêtée.

**L'espace doit avoir un domaine d'adresses d'affaire** : sans lui, les réponses ne reviendraient nulle part, et le
produit refuse d'armer la relance en le disant. Seul un super-administrateur le règle.

**Une seule relance à la fois par affaire.** Si une autre personne en a armé une entre-temps, le
produit refuse la seconde plutôt que d'envoyer deux fois.

**Ce que le bloc montre ensuite** : le nom de la séquence, l'adresse qui expédie, et où en est la
cadence — « Aucun palier envoyé pour l'instant », puis « Palier 2 envoyé le 12/09/2026 ».

![Une relance armée : la séquence, l'adresse qui expédie, « Aucun palier envoyé pour l'instant » et « Interrompre la relance »](manuel/images/enchainer-des-relances-les-sequences/relance-armee.jpg)

**« Interrompre la relance »** ferme la cadence. Le bloc revient alors à son geste, et il ne
l'annonce qu'après avoir **vérifié** que la relance est bien close.

### 16.6 Ce qui arrête une relance, sans que vous ayez rien à faire

Cinq choses la terminent, et quatre d'entre elles ne vous demandent aucun geste :

1. **une réponse du destinataire arrive sur l'affaire** — c'est la raison d'être de la cadence, et
   relancer quelqu'un qui vient de répondre est le seul défaut qu'un système de relance ne doit
   jamais avoir ;
2. **l'affaire cesse d'être figée** : vous la faites avancer d'une étape, vous la mettez en sommeil,
   vous l'archivez ou vous la mettez à la corbeille ;
3. **le dernier palier est parti** : la cadence est épuisée ;
4. **vous l'interrompez** depuis le bloc ;
5. **l'espace n'a plus de domaine d'adresses d'affaire** quand un palier doit partir : rien ne part, et la relance
   s'arrête. Le bloc de la fiche le dit au-dessus de son geste ; une fois le domaine réglé, armez-la de nouveau.

![Le bloc « Relance automatique » d'une affaire dont la relance s'est arrêtée faute de domaine](manuel/images/enchainer-des-relances-les-sequences/relance-arretee-sans-domaine.jpg)

### 16.7 Ce qui n'est pas offert

- **Aucune date de prochain envoi n'est affichée.** La cadence **glisse** sur les envois réels : un
  palier parti avec un jour de retard décale tous les suivants d'autant. Une date annoncée serait
  fausse au premier décalage, et le produit préfère ne rien dire plutôt que dire faux.
- **Aucune prévisualisation d'une séquence sur une vraie affaire.** L'aperçu de la fiche emploie des données d'exemple
  ([section 16.3](#previsualiser-les-paliers-sur-des-donnees-d-exemple)) ; pour une affaire réelle, prévisualisez les
  modèles un par un depuis l'écran des modèles ([chapitre 14.2](#previsualiser-un-modele-sur-une-affaire-reelle)).
- **Aucune trace dans l'historique de l'affaire.** L'armement et l'interruption n'y écrivent rien.
- **Les relances passées ne sont pas listées.** Le bloc porte un geste, pas une histoire.
- **Aucun réordonnancement à la souris par glisser-déposer.** Les deux flèches font le même travail,
  et elles restent utilisables au clavier.
- **Aucune duplication de séquence**, aucun archivage, aucune corbeille : une séquence se supprime
  ou se garde.

## 17. Administrer l'arborescence : tracks et channels

**Où.** Barre latérale ▸ **Réglages** ▸ « Arborescence : tracks et channels ».

**L'index.** Ouvrir « Réglages » affiche d'abord l'index des sections de réglages, sous le titre « Sections de
réglages » ; « Arborescence : tracks et channels » en est une entrée.

![L'écran Administration de l'arborescence : les tracks de l'espace, chacun avec ses flèches, son crayon, son archivage et sa corbeille](manuel/images/administrer-l-arborescence-tracks-et-channels/arborescence.jpg)

![L'index des réglages : « Arborescence : tracks et channels » parmi les sections, sous l'entrée « Réglages » de la barre latérale](manuel/images/administrer-l-arborescence-tracks-et-channels/sections-de-reglages.jpg)

**Qui.** L'écriture est réservée aux **administrateurs** de l'espace de travail. Les autres membres
voient l'arborescence — ils ont le droit de la lire — et leurs modifications sont refusées par le
serveur avec le message « Seul un administrateur de cet espace de travail peut modifier
l'arborescence. »

**Les boutons ne sont pas masqués pour autant** : ils restent visibles, grisés, et un bandeau dit pourquoi
([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Si votre rôle change pendant que la page
est ouverte, c'est la réponse du serveur qui s'affiche.

![Le formulaire « Nouveau track » refusé par le serveur : « Seul un administrateur de cet espace de travail peut modifier l'arborescence. »](manuel/images/administrer-l-arborescence-tracks-et-channels/refus-role.jpg)

### 17.1 Un track

- **Créer** : bouton « Nouveau track ». Le **slug** — l'identifiant qui apparaît dans l'adresse — est
  proposé à partir du nom et reste modifiable tant que vous n'avez pas validé. Il n'accepte que des
  minuscules, des chiffres et des tirets simples ; le formulaire le dit avant l'envoi, et le serveur
  refuse un slug déjà pris dans l'espace de travail avec « Ce slug est déjà utilisé. »
- **Renommer** : le crayon. Vous modifiez le nom, la couleur, l'icône et la description.
- **Choisir la couleur** : le champ « Couleur » propose cinq couleurs, chacune avec sa pastille et son nom — Bleu,
  Vert, Jaune, Rouge, Gris. Cliquez sur celle que vous voulez, ou, au clavier, atteignez le groupe avec `Tab` et
  changez de couleur avec les flèches. Un nouveau track est Gris tant que vous n'en choisissez pas d'autre. La couleur
  colore sa pilule dans la barre latérale et dans cet écran.
  **Le slug ne se modifie pas depuis cet écran** : c'est l'adresse que vous partagez, et la changer
  romprait les liens déjà transmis sans que rien ne les rattrape.
- **Réordonner** : les flèches. Elles sont **désactivées** en tête et en fin de liste, et disent
  pourquoi plutôt que de disparaître.
- **Archiver** : la boîte. L'action demande une **confirmation** qui nomme le track. Un track archivé
  disparaît de la barre latérale et de son adresse, **sans être supprimé**.
- **Désarchiver** : cochez « Afficher les archivés » pour les faire réapparaître, puis utilisez la
  flèche de restauration. Aucune confirmation n'est demandée : ce geste ne retire rien.
- **Mettre à la corbeille** : la corbeille. L'action demande une **confirmation** qui nomme le track
  et **dit ce qui devient inaccessible avec lui** : le nombre de ses channels, puis celui de leurs
  affaires. Le track quitte
  alors l'arborescence et se retrouve dans **Réglages ▸ Corbeille**, d'où il se restaure
  ([chapitre 20](#la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre)).

![Le formulaire « Nouveau track » : nom, slug, les cinq couleurs, et le refus « Ce slug est déjà utilisé. »](manuel/images/administrer-l-arborescence-tracks-et-channels/nouveau-track.jpg)

![La case « Afficher les archivés » cochée : le track archivé « Pipeline 2024 » reparaît, avec sa flèche de restauration](manuel/images/administrer-l-arborescence-tracks-et-channels/afficher-les-archives.jpg)

**La barre latérale suit vos gestes, sans rechargement** : un track créé y paraît aussitôt, un track
renommé ou recoloré y change, un track archivé ou mis à la corbeille la quitte — et il y revient
dès que vous le désarchivez ou le restaurez depuis la corbeille. L'ancienne liste reste affichée le
temps de la mise à jour : la barre ne clignote pas.

**Aucun geste ne supprime définitivement**, et ce n'est pas un oubli : archiver masque ; mettre à la corbeille
retire. Les deux sont réversibles. Seul un objet resté **30 jours** dans la corbeille est effacé, automatiquement
([section 20.3](#l-effacement-definitif)).

**Archiver et mettre à la corbeille sont deux états distincts**, et ils ne se remplacent pas :

![Une ligne de la corbeille et son bouton « Restaurer »](manuel/images/administrer-l-arborescence-tracks-et-channels/restaurer.jpg)

| | Archiver | Mettre à la corbeille |
|---|---|---|
| Ce que cela veut dire | dossier clos, que l'on conserve | erreur que l'on retire |
| Où l'objet se retrouve | dans la même liste, en cochant « Afficher les archivés » | dans **Réglages ▸ Corbeille** |
| Comment on revient en arrière | « Désarchiver » | « Restaurer », depuis la corbeille |
| Confirmation demandée | oui | oui, **avec le décompte de ce qui devient inaccessible** |

Un track archivé peut être mis à la corbeille, et il **reste archivé** : le restaurer le rend
archivé, tel qu'il était.

**Archiver un track n'archive pas ses channels.** Ils restent dans l'état où ils étaient, et
réapparaissent exactement tels quels si vous désarchivez le track.

**Mettre un track à la corbeille n'y met pas ses channels** non plus — et c'est la raison d'être du
décompte de la confirmation. Ses channels et leurs affaires ne sont pas retirés : ils deviennent
**inaccessibles** tant que le track reste dans la corbeille, et redeviennent joignables dès qu'il est
restauré, exactement tels qu'ils étaient. C'est aussi pourquoi un channel dont le track est dans la
corbeille **ne se restaure pas seul** : le produit vous demande de restaurer le track d'abord.

### 17.2 Un channel

Dépliez un track avec le chevron : ses channels sont chargés à ce moment-là, et pas avant.

Les mêmes six gestes s'appliquent, avec deux différences :

- **L'ordre d'un channel se compte dans son track**, pas dans l'espace de travail entier. Depuis la barre d'onglets d'un
  track, le lien Réorganiser ouvre cet écran sur ce track, déplié, le curseur posé sur lui
  ([section 3.4](#les-onglets-d-un-track)) ;
- **choisir un workflow est obligatoire.** La liste ne propose que les workflows réellement
  affectables : ceux de l'espace de travail entier, et ceux propres à ce track. Le workflow par
  défaut est présenté en tête et signalé comme tel, **mais il n'est pas coché** — le produit ne
  choisit pas à votre place. Tant qu'aucun workflow n'est choisi, « Créer » reste indisponible.

![Le formulaire « Nouveau channel » : la couleur, la liste des workflows et le lien « Nouveau workflow » ; « Créer » reste indisponible](manuel/images/administrer-l-arborescence-tracks-et-channels/nouveau-channel.jpg)

**Un channel a sa propre couleur.** Elle se choisit comme celle d'un track, avec les mêmes cinq
couleurs, à la création comme en modification, et un nouveau channel est Gris tant que vous n'en choisissez pas
d'autre. Elle s'affiche en **pastille** devant le nom de son onglet ([section 3.4](#les-onglets-d-un-track)) et en **pilule** dans
l'arborescence. Elle aide à repérer un channel d'un coup d'œil ; elle ne remplace jamais son nom.

**Un channel s'archive aussi depuis sa vue**, et s'y désarchive ([section 9.10](#le-tableau-kanban-d-un-channel)) : c'est
le même archivage, avec les mêmes droits. Un channel archivé ici paraît dans le groupe des archivés de son track, et
inversement.

Si aucun workflow n'est affectable à ce track, l'écran vous le dit au lieu d'afficher un formulaire
que le serveur refuserait. C'est le cas d'un espace neuf : le guide de démarrage pose alors le
workflow de départ en un geste ([§2.4](#le-workflow-de-depart-en-un-geste)), et un formulaire resté ouvert le propose aussitôt.

**Le channel a besoin d'un workflow qui n'existe pas encore ?** Le lien **Nouveau workflow**, sous la
liste des workflows, ouvre l'éditeur de workflows avec son formulaire de création déjà ouvert, la
portée réglée sur ce track — vous pouvez choisir « Global ». Créez le workflow, ajoutez-lui ses
étapes, puis cliquez **Revenir au nouveau channel**, dans le bandeau en haut de l'éditeur : le
formulaire du channel se rouvre là où vous l'aviez laissé — dans la vue du track ou dans
l'arborescence —, avec le nom, l'identifiant, la couleur et la description déjà saisis, et le workflow créé déjà
choisi.

![L'éditeur ouvert depuis le formulaire d'un channel : le bandeau « Revenir au nouveau channel », et la portée réglée sur « Global »](manuel/images/administrer-l-arborescence-tracks-et-channels/nouveau-workflow.jpg)

- Le lien n'existe que dans le formulaire de **création** ; changer le workflow d'un channel existant
  reste un geste de modification.
- Un workflow créé **propre à un autre track** ne peut pas être choisi pour ce channel : le formulaire
  le dit sous la liste, et attend votre choix.
- Rien n'est créé tant que vous n'avez pas cliqué **Créer** dans le formulaire du channel : quitter
  l'éditeur par un autre chemin laisse le workflow créé, mais aucun channel.

**Changer le workflow d'un channel qui porte des affaires.** Le formulaire de
modification ne change que le workflow d'un channel **vide** : sur un channel qui porte des affaires, il refuse et vous
renvoie à la commande **Changer de workflow** de la ligne du channel (l'icône d'un petit schéma, entre le crayon et
l'archivage). Elle ouvre un panneau sous la ligne, qui nomme le workflow actuel :

![Le panneau « Changer de workflow » sous la ligne du channel « Partenariats » : le nouveau workflow, et sous « Où vont les affaires » la destination de l'étape Relance](manuel/images/administrer-l-arborescence-tracks-et-channels/changer-de-workflow.jpg)

1. Choisissez le **nouveau workflow** — un workflow global, ou propre à ce track, non archivé.
2. Sous « Où vont les affaires », chaque étape **occupée** du workflow actuel est listée avec son nombre d'affaires
   (affaires archivées et en corbeille comprises). Choisissez pour chacune sa **destination** dans le nouveau workflow.
   **Rien n'est choisi à votre place** : tant qu'une étape n'a pas sa destination, « Changer de workflow » reste
   indisponible. Un channel sans affaire le dit, et n'attend que le nouveau workflow.
3. Cliquez **Changer de workflow**. Si des affaires ont répondu à des questions de formulaire que le nouveau workflow
   ne connaît pas, le changement s'arrête et le panneau dit **combien de réponses seraient perdues**. Il ne les supprime
   jamais sans votre accord : cochez « J'accepte de perdre ces réponses », puis cliquez à nouveau sur **Changer de
   workflow** — ou annulez.

![Le panneau dit combien de réponses de formulaire seraient perdues, et attend la case « J'accepte de perdre ces réponses »](manuel/images/administrer-l-arborescence-tracks-et-channels/reponses-perdues.jpg)

Le changement est fait d'un bloc : toutes les affaires passent à leur destination en même temps, et chacune garde une
trace « workflow changé » dans son fil. Un message confirme le nouveau workflow. Comme les autres commandes de
l'arborescence, celle-ci demande d'administrer l'espace de travail.

### 17.3 Quand un déplacement est indisponible sans être en bout de liste

**Pour un channel, cela n'arrive plus** : chaque flèche enregistre l'ordre entier des channels du track, d'un seul coup,
et les renumérote. Une flèche de channel n'est désactivée qu'en tête ou en fin de liste. Si
quelqu'un a créé, archivé ou retiré un channel de ce track entre-temps, le déplacement n'est pas fait : un message dit
que la liste a changé, et elle est relue — recommencez sur la liste à jour.

**Pour un track**, il arrive encore qu'une flèche soit désactivée alors que la ligne n'est ni en tête ni en fin.
L'infobulle l'explique : deux positions voisines sont **indistinctes**, et le déplacement ne changerait rien à l'ordre
affiché. Le produit préfère le dire plutôt que d'écrire une valeur sans effet. Remettre une telle liste de tracks
d'aplomb demande une renumérotation, qui n'est pas encore livrée pour les tracks.

### 17.4 Ce qui n'est pas encore là

- Une **affaire** se met à la corbeille depuis sa fiche ([section 9.15](#mettre-une-affaire-a-la-corbeille)), pas
  depuis cet écran.
- Le **déplacement d'un channel vers un autre track** n'est pas proposé.
- La composition des **workflows** — étapes, transitions, questions et leur visibilité étape par étape — relève du
  [chapitre 18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire).
- Les **droits fins** par track et par channel relèvent de la [section 21.6](#les-droits-fins-restreindre-ou-rouvrir-un-track-ou-un-channel).

## 18. Composer un workflow : ses étapes, ses transitions et son formulaire

**Où.** Barre latérale ▸ **Réglages** ▸ « Workflows : étapes et composition ».

![L'éditeur de workflows : la liste à gauche, « Cycle commercial standard » ouvert à droite, ses étapes et ses transitions](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/editeur.jpg)

![L'entrée « Workflows : étapes et composition » de l'index des réglages](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/reglages.jpg)

**Ce que cet écran fait, et ce qu'il ne fait pas.** Il **compose** les workflows qui existent
déjà : il choisit leurs étapes dans le catalogue de nœuds, les ordonne, les surcharge, désigne
celle par laquelle les affaires entrent, déclare les **transitions** qui relient les étapes, et
définit les **questions du formulaire** posées sur chaque affaire. Il **crée** aussi un workflow
([section 18.1](#creer-un-workflow)), et son en-tête le renomme, le copie vers un track, le rend par défaut, l'archive
et le rétablit ([section 18.4](#choisir-un-workflow)).

**Qui.** L'écriture est réservée aux **administrateurs** de l'espace de travail. Comme au
[chapitre 17](#administrer-l-arborescence-tracks-et-channels), les boutons ne sont pas masqués aux autres membres : le refus affiché est celui du
serveur, « Seul un administrateur de cet espace de travail peut composer un workflow. »

![Le formulaire « Nouveau champ » refusé par le serveur : « Seul un administrateur de cet espace de travail peut composer un workflow. »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/refus-role.jpg)

### 18.1 Créer un workflow

Le bouton **« Nouveau workflow »**, au-dessus de la liste de gauche, ouvre un formulaire à deux ou
trois champs :

- le **nom**, obligatoire — deux workflows peuvent porter le même, rien ne l'interdit ;
- la **portée** : « Global », disponible pour tous les tracks, ou « Propre à un track », proposé
  aux seuls channels de ce track ;
- le **track**, qui n'apparaît que sous la seconde portée. Sous « Global », il n'existe pas : ce
  n'est pas un champ grisé, c'est un champ sans objet.

![Le formulaire « Nouveau workflow » : le nom, et la portée « Global »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/nouveau-workflow.jpg)

![La même fiche sous la portée « Propre à un track » : la liste des tracks apparaît](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/propre-a-un-track.jpg)

**Le workflow naît vide.** Il n'a aucune étape, et il n'est utilisable par aucun channel tant que
vous ne lui en avez pas donné au moins une, désignée comme initiale ([chapitre 18.5](#les-etapes)). L'écran le
dit dès la création : « Ce workflow n'a aucune étape. » Un workflow sans étape initiale est un
brouillon parfaitement licite, pas une erreur. Un channel qui le suit n'a pas de tableau : son onglet
le dit, et propose le lien **Ouvrir l'éditeur de workflows** ([chapitre 3.4](#les-onglets-d-un-track)).

![Le workflow créé, choisi aussitôt : « Ce workflow n'a aucune étape. », et la commande « Définir par défaut » de son en-tête](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/workflow-vide.jpg)

Le workflow créé devient aussitôt le workflow **choisi**, prêt à être composé.

**Ce que le formulaire ne propose pas, et pourquoi.** Aucune case « par défaut » : un espace de
travail n'a qu'un seul workflow par défaut, et le proposer à chaque création reviendrait à offrir
un réglage refusé neuf fois sur dix. Un workflow devient le défaut par la commande « Définir par défaut » de son
en-tête ([section 18.4](#choisir-un-workflow)).

**Arrivé depuis le formulaire d'un channel** (lien **Nouveau workflow**, [chapitre 17.2](#un-channel)), l'éditeur
s'ouvre formulaire de création ouvert, portée réglée sur le track du channel, et un bandeau rappelle
« Vous créez un channel ». Une fois le workflow créé — par ce formulaire ou par **Créer avec l'IA** —,
le bandeau le nomme : c'est lui qui sera choisi au retour. Composez-le, puis **Revenir au nouveau
channel**.

![Le bandeau « Vous créez un channel » au-dessus du formulaire de création, la portée réglée sur le track](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/vous-creez-un-channel.jpg)

**Si l'espace de travail est vide**, l'écran affiche « Aucun workflow dans cet espace de travail »
et porte le même bouton. Un workflow composé ainsi part d'un catalogue de nœuds **vide** dans un
espace neuf : le plus court est souvent le workflow de départ du guide ([§2.4](#le-workflow-de-depart-en-un-geste)), que vous
recomposez ensuite ici.

![Un espace sans workflow : « Aucun workflow dans cet espace de travail », avec « Nouveau workflow » et « Créer avec l'IA »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/aucun-workflow.jpg)

### 18.2 Créer un workflow avec l'IA

L'assistant IA **propose** un workflow à partir d'une description écrite en français ; **il ne crée
rien**. Ce qu'il rend est une **suggestion** : vous la relisez, la corrigez, la faites revoir autant de
fois que nécessaire, puis vous l'acceptez — et c'est seulement alors que le workflow existe — ou vous
l'abandonnez, sans que rien n'ait été écrit. Le panneau le rappelle en permanence : « Suggestion — rien
n'est créé avant « Accepter » ».

**Où.** Le bouton **« Créer avec l’IA »**, juste après « Nouveau workflow », au-dessus de la liste de
gauche — et dans l'écran vide d'un espace qui n'a encore aucun workflow.

**Qui.** L'assistant est réservé aux **administrateurs** de l'espace de travail. Le bouton est montré à
tout le monde ; un autre membre qui l'utilise reçoit le refus du serveur : « L’assistant est réservé aux
administrateurs de l’espace de travail. »

![Le refus du serveur dans le panneau : « L'assistant est réservé aux administrateurs de l'espace de travail. »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/refus.jpg)

**1. Demander.** Écrivez dans **« Décrivez le workflow »** ce dont vous avez besoin : les étapes, les
issues — gagné, perdu —, les informations à saisir sur une affaire. Le texte part vers le serveur d'IA
de LeLabs : **n'y collez aucune donnée personnelle** — ni nom de client, ni adresse, ni contenu de
message. Puis **« Générer la suggestion »**. La réponse prend environ une demi-minute ; le panneau le
dit, avec le temps écoulé. Si l'assistant est indisponible, le panneau le dit et vous pouvez toujours
créer le workflow à la main.

![Le panneau « Créer un workflow avec l'IA » : la mention « Suggestion — rien n'est créé avant « Accepter » », la description et « Générer la suggestion »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/demander.jpg)

**2. Relire.** La suggestion s'affiche à la place du workflow choisi, dans l'ordre de l'éditeur : le
nom, les étapes — chacune dit si son nœud est **nouveau** ou vient **du catalogue** —, les transitions
au départ de chaque étape, les champs, leur visibilité par étape et les champs exigés pour franchir une
transition. Si votre espace définit des **champs communs** à toutes ses affaires, l'IA peut aussi exiger
l'un d'eux pour franchir une transition : ces exigences sont rangées à part, sous **« Champs communs
exigés »**, chacune avec le nom du champ et sa clé. L'IA ne crée jamais de champ commun, elle exige
seulement ceux qui existent ; un champ archivé porte la mention **« Archivé »**, et une clé qu'aucun champ
ne porte s'affiche telle quelle. Si la proposition a des **défauts** — deux étapes initiales, une transition
vers une étape qui n'existe pas, une liste sans choix, un champ commun archivé ou inconnu… —, ils sont
listés en tête, et la suggestion **ne peut pas être acceptée** tant qu'ils demeurent.

![La section « Champs communs exigés » : le numéro de TVA exigé pour signer le devis, et un ancien code client archivé, chacun avec sa clé et la commande qui retire l'exigence](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/champs-communs.jpg)

![La suggestion relue : la demande, le nom proposé, et la première étape avec son nœud nouveau](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/relire.jpg)

**3. Corriger à la main.** Dans l'aperçu, vous pouvez renommer le workflow ; donner à **chaque étape**
son propre nom (**« Nom de l’étape »**) et sa propre probabilité (**« Probabilité de l’étape »**) — laissés
vides, l'étape garde le nom et la probabilité de son nœud, que le champ montre en gris (un nom qui ne
diffère de celui du nœud que par les majuscules n'est pas un nouveau nom : l'étape garde celui de son nœud, et
un nom déjà donné à l'étape ne change pas si seules ses majuscules changent) ; changer le
libellé, la nature et la probabilité d'un nœud nouveau ; choisir l'étape initiale ; retirer une étape, une
transition, un champ, une règle, une exigence ou un champ commun exigé ; ajouter une transition ; changer le type, les choix,
la devise ou l'aide d'un champ. Un retrait emporte ce qui en dépend — retirer une étape retire aussi
ses transitions et les règles qui la visent — et l'écran annonce ce qui a été emporté. Vos modifications
restent locales jusqu'à **« Enregistrer la correction »** ; « Rétablir » les annule. Ajouter une étape
ou un champ se demande à l'IA, ou se fait ici même une fois le workflow créé.

![Une étape corrigée à la main : « Nom de l'étape » et « Probabilité de l'étape »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/corriger.jpg)

**4. Faire revoir.** Écrivez une consigne — « ajoute une étape de relance », « rends perdu possible
depuis chaque étape » — puis **« Revoir avec l’IA »**. L'IA reprend la proposition **telle qu'elle est
affichée**, vos corrections comprises, avec les défauts relevés, et rend une nouvelle version.
L'historique, en bas du panneau, garde chaque version : proposée par l'IA ou corrigée à la main, avec
sa consigne.

![La consigne pour « Revoir avec l'IA », et la barre « Accepter et créer le workflow », « Enregistrer la correction », « Rétablir », « Abandonner la suggestion »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/gestes.jpg)

**5. Accepter ou abandonner.** **« Accepter et créer le workflow »** crée en une seule fois le workflow,
ses nouveaux nœuds de catalogue, ses étapes, transitions, champs, règles et exigences. Le serveur
revérifie tout à ce moment : si le catalogue a changé entre-temps, il refuse et dit combien de défauts
la proposition porte. Le workflow créé devient le workflow choisi, prêt à être affecté à un channel ;
il n'est pas le workflow par défaut si l'espace en a déjà un. **« Abandonner la suggestion »**, après
confirmation, la retire de la liste ; rien n'a été créé.

![La confirmation « Abandonner la suggestion » : rien n'a été créé](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/abandonner.jpg)

**Réutiliser le catalogue.** Une étape peut viser un nœud qui existe déjà au catalogue de l'espace tout en
portant un autre nom : l'IA y est invitée — par exemple l'étape « Premier contact » sur le nœud
« Prospection ». Quand elle redéclare malgré tout un nœud du catalogue, le défaut le dit, et
**« Utiliser le nœud du catalogue »** fait viser le nœud existant **en gardant le nom** que la suggestion
donnait à l'étape — et sa probabilité, si elle diffère ; un nom qui ne diffère de celui du catalogue que par
les majuscules n'est pas gardé. Le curseur passe dans le nom de l'étape ; l'écran
annonce le nom gardé. Une fois le workflow créé, l'éditeur montre l'étape sous ce nom, avec la mention
« Libellé surchargé ».

![Deux défauts empêchent l'acceptation : un nœud déjà au catalogue, et un champ « montant » qui reprend le montant de l'affaire](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/defauts.jpg)

![Une étape portée par le nœud « Réalisation » sous un autre nom, avec la mention « Libellé surchargé »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/libelle-surcharge.jpg)

![Une étape de la suggestion qui redéclare un nœud du catalogue, et le bouton « Utiliser le nœud du catalogue »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/utiliser-le-noeud-du-catalogue.jpg)

**Les informations que l'affaire porte déjà.** Toute affaire a déjà son titre, sa description, son
responsable, son montant et sa devise, sa probabilité, sa prochaine action et son échéance, ses contacts et
son organisation, ses coûts, ses recettes, son temps, ses commentaires et ses e-mails. L'IA ne doit pas
proposer de champ pour elles ; si un champ nouveau en reprend une — un champ « Montant », par exemple —, le
défaut le dit : « Le champ « montant » reprend le montant, déjà porté par l'affaire : retirez-le ou
renommez-le. » Un champ qui existe déjà dans un workflow n'est jamais signalé.

**Les champs de l'affaire de votre espace** ([section 18.16](#les-champs-communs-a-toute-affaire)) comptent de même :
l'IA les connaît, et ne doit pas en proposer un double dans le formulaire du workflow. Si un champ nouveau reprend
un champ de l'affaire actif — même clé, ou même libellé, comme un champ « SIRET » quand l'espace en porte déjà un —,
le défaut le nomme : « Le champ « siret » reprend le champ de l'affaire « SIRET », déjà porté par toute affaire de
l'espace : retirez-le ou renommez-le. » Tant qu'il demeure, « Accepter » reste retenu. Un champ de l'affaire
archivé ne compte pas. Pour qu'une transition exige un champ de l'affaire, l'IA le place parmi les « Champs
communs exigés », sans le recréer.

![Un champ « montant » proposé par l'IA, de type « Montant »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/champ-montant.jpg)

**Les suggestions en revue** sont listées sous les workflows, dans « Suggestions de l’IA en revue » :
elles survivent au rechargement de la page, et les autres administrateurs les voient et peuvent les
reprendre. Une suggestion dont la génération a échoué le dit, avec la raison, et « Réessayer » relance
la même demande.

![La liste « Suggestions de l'IA en revue », sous les workflows](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/suggestions-en-revue.jpg)

![Une suggestion dont la génération a échoué, et son bouton « Réessayer »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/echec.jpg)

**Ce que l'assistant ne fait pas.** Il ne touche ni aux affaires, ni aux contacts, ni aux messages. Pour
faire évoluer un workflow déjà en usage, voir le chapitre suivant.

### 18.3 Faire évoluer un workflow avec l'IA

Le même assistant fait évoluer un workflow **existant** — y compris un workflow qui porte des affaires.
Comme pour une création, il ne change rien lui-même : il **suggère** le workflow tel qu'il deviendrait, et
rien ne change avant « Accepter ». Le panneau le rappelle : « Suggestion — rien ne change avant
« Accepter » ».

**Où.** Ouvrez le workflow dans « Réglages ▸ Workflows ». Un bouton **« Suggérer »** est posé en tête de
chacun des trois blocs — **Étapes**, **Transitions déclarées**, **Champs du formulaire**. Il ouvre la
demande **au-dessus des étapes**, sans cacher le workflow : vous voyez ce que vous faites évoluer pendant
que vous le décrivez. Le titre du panneau dit ce qui est visé — « Faire évoluer les étapes de « Cycle
commercial standard » ». Le bloc d'où vous partez **oriente** l'IA ; vous pouvez tout corriger ensuite.

**Qui.** Les administrateurs de l'espace, comme pour une création ; un autre membre reçoit le refus du
serveur.

**1. Demander.** Écrivez dans **« Décrivez ce qui doit changer »** — « remplace la relance par une
qualification des besoins », « ajoute un champ pour le canal d'acquisition ». L'IA reçoit le workflow tel
qu'il est et le **nombre** d'affaires de chaque étape — rien d'autre des affaires : ni leur titre, ni
leurs contacts. N'écrivez aucune donnée personnelle. Puis **« Générer la suggestion »**.

![« Faire évoluer les étapes de « Cycle commercial standard » » : le panneau ouvert au-dessus des étapes, et « Décrivez ce qui doit changer »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/decrire-ce-qui-doit-changer.jpg)

**2. Relire ce qui change.** En tête de la suggestion, **« Ce qui change »** liste, collection par
collection, ce qui serait **ajouté**, **modifié** — avec la valeur d'avant et celle d'après — ou
**retiré**. Un champ retiré est dit « Retiré — archivé » : il n'est jamais supprimé, ses réponses restent
consultables. Si rien ne change, la phrase le dit. Le reste de l'aperçu se corrige comme pour une
création ; le type d'un champ existant, lui, ne se change pas.

![« Ce qui change » : une étape ajoutée, une étape retirée, et les transitions qui en découlent](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/ce-qui-change.jpg)

**3. Choisir où vont les affaires.** Quand la suggestion retire une étape qui porte des affaires, le bloc
**« Où vont les affaires des étapes retirées »** donne leur nombre et une liste **« Destination »**, ouverte
sur « Aucune destination » : **rien n'est deviné**. Tant qu'une étape n'a pas de destination, un défaut le
dit en tête et la suggestion ne peut pas être acceptée. Vous pouvez choisir une étape que la suggestion
**ajoute**. Votre choix s'enregistre avec la correction, ou au moment d'accepter.

![« Où vont les affaires des étapes retirées » : une affaire, et la liste « Destination » ouverte sur « Aucune destination »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/ou-vont-les-affaires.jpg)

**4. Accepter.** **« Accepter et faire évoluer le workflow »** applique tout en une fois : étapes,
transitions, champs, règles et exigences, et déplace les affaires vers leur destination. **Juste avant**,
le produit garde une **version** du workflow tel qu'il était — le *point de retour* — et l'annonce la
nomme : « Point de retour : version 4 ». Pour revenir en arrière, restaurez cette version depuis le bloc
« Versions » du même écran ([chapitre 18.13](#garder-une-photographie-d-un-workflow-et-y-revenir)).

![La barre de la suggestion, avec « Accepter et faire évoluer le workflow »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/accepter.jpg)

![Les étapes du workflow après l'évolution : la qualification a pris la place de la négociation](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/apres-evolution.jpg)

![Le bloc « Versions » après l'évolution : la version publiée comme point de retour](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/point-de-retour-dans-les-versions.jpg)

**Si le workflow a changé entre-temps** — un collègue a ajouté une étape, renommé une transition —,
l'acceptation est refusée : « Le workflow a changé depuis cette suggestion : elle ne peut plus être
acceptée. » Abandonnez-la, puis demandez une nouvelle suggestion, qui partira du workflow tel qu'il est.

**Les suggestions d'un workflow** sont listées au-dessus de ses étapes, dans « Suggestions de l’IA pour ce
workflow » ; celles qui créent un workflow restent sous la liste des workflows.

![« Suggestions de l'IA pour ce workflow », au-dessus des étapes](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/suggestions-du-workflow.jpg)

### 18.4 Choisir un workflow

La colonne de gauche liste les workflows de l'espace de travail, celui **par défaut** en tête, et
le premier est ouvert d'office. Chaque entrée dit sa portée — globale, ou propre à un track.

La case **Afficher les archivés**, au-dessus de la liste, y ajoute les workflows archivés ; chacun porte la mention
« Archivé ». Sans elle, un workflow archivé quitte la liste.

![« Afficher les archivés » coché : un workflow archivé reparaît dans la liste avec la mention « Archivé »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/afficher-les-archives.jpg)

**L'en-tête du workflow ouvert.** En haut de la colonne de droite, le nom du workflow, puis ses pastilles : sa portée
(« Global », ou le nom de son track), « Par défaut » s'il l'est, « Archivé » s'il l'est. Dessous, ses commandes :

![L'en-tête du workflow par défaut : ses pastilles « Global » et « Par défaut », puis « Renommer », « Copier vers un track » et « Archiver »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/en-tete.jpg)

- **Renommer** remplace le nom par un champ « Nom du workflow », déjà rempli. « Enregistrer » reste indisponible tant
  que le champ est vide ; `Échap` ou « Annuler » referme sans rien changer.
- **Définir par défaut** fait de ce workflow le workflow par défaut de l'espace de travail, en un geste et sans
  confirmation : l'ancien défaut cesse de l'être au même instant — il n'y en a jamais deux, ni aucun. Le défaut est le
  workflow proposé en tête quand on crée un channel. Seul un workflow **global** et **non archivé** peut l'être : la
  commande n'apparaît pas sur les autres, ni sur le défaut lui-même. Pour revenir en arrière, ouvrez l'ancien défaut et
  redéfinissez-le.
- **Copier vers un track** ouvre un petit formulaire : choisissez le **track**, et donnez si vous le voulez un **nom à la
  copie** (il reprend sinon celui du workflow). La copie reprend les étapes, les transitions et le formulaire, devient
  propre à ce track, puis évolue seule ; elle s'ouvre aussitôt, et dit de quel workflow elle vient. Seul un workflow
  global non archivé se copie ainsi.
- **Archiver** demande une confirmation, qui rappelle qu'aucun channel ne pourra plus choisir ce workflow. Sa structure
  et ses versions sont conservées. Deux refus sont possibles, et chacun dit quoi faire :
  - le workflow est **employé par des channels** — y compris des channels archivés : le refus en donne le nombre.
    Changez d'abord leur workflow depuis l'arborescence (« Changer de workflow », sur la ligne de chaque channel) ;
  - c'est le **workflow par défaut** : désignez d'abord un autre workflow par défaut.
- **Rétablir**, sur un workflow archivé (cochez « Afficher les archivés » pour le retrouver), le remet en service, sans
  confirmation.

![« Renommer » : le champ « Nom du workflow », avec « Enregistrer » et « Annuler »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/renommer.jpg)

![Dans l'arborescence, le panneau « Changer de workflow » d'un channel](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/changer-de-workflow.jpg)

Ces commandes demandent d'**administrer l'espace de travail**. Sans ce droit, elles restent visibles mais grisées, et
le motif est écrit en tête de l'éditeur.

### 18.5 Les étapes

Les étapes s'affichent dans l'ordre du graphe, avec pour chacune sa probabilité et son seuil de
relance — ceux du catalogue, ou ceux que vous avez surchargés.

![Les étapes du workflow par défaut, avec leur probabilité et leur seuil de relance](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/etapes.jpg)

![Le bouton « Ajouter une étape », sous la dernière étape](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/ajouter-une-etape.jpg)

- **Ajouter** : « Ajouter une étape » ouvre le catalogue des nœuds encore disponibles. Un nœud déjà
  employé par ce workflow n'y figure pas, un nœud archivé non plus. Lorsque tout le catalogue actif
  est employé, l'écran le dit plutôt que d'afficher une liste vide. Lorsque le catalogue est
  **vide** — le cas d'un espace neuf —, l'écran le dit aussi, autrement, et propose le lien **Ouvrir
  le catalogue de nœuds**.
- **Ordonner** : les flèches montent et descendent une étape. Une flèche désactivée sans être en
  bout de liste s'explique comme au [§17.3](#quand-un-deplacement-est-indisponible-sans-etre-en-bout-de-liste).
- **Surcharger** : le crayon ouvre un formulaire à quatre champs — libellé, probabilité, seuil de
  relance et **description de l'étape**. **Un champ laissé vide veut dire « prendre la valeur du catalogue »**, et ce
  n'est pas la même chose que zéro : une probabilité surchargée à `0` est une probabilité nulle voulue, que
  l'écran affiche comme telle. Vider un champ déjà surchargé retire la surcharge. Sous la description, l'aide **cite**
  celle du nœud, que l'étape reprend quand le champ est vide — ou dit que le nœud n'en porte aucune. La description
  paraît ensuite au survol de l'étape, sur le tableau et sur la fiche ([§3.6](#la-description-d-un-track-d-un-channel-ou-d-une-affaire-au-survol)).

  ![La description de l'étape « Négociation », propre à ce workflow, dans le formulaire de surcharge](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/description-etape.jpg)
- **Désigner l'étape initiale** : le fanion. C'est par elle que les nouvelles affaires entrent. Un
  workflow qui n'en a aucune l'annonce en tête de liste — aucune affaire ne peut y entrer tant
  qu'elle n'est pas désignée.
- **Retirer** : la corbeille, après confirmation. Une étape **occupée par des affaires** n'est pas
  retirable : le serveur refuse, et l'écran nomme le refus. Retirer une étape ne supprime pas son
  nœud du catalogue.

### 18.6 Les transitions

Sous les étapes, le bloc « Transitions déclarées » montre le graphe : chaque étape y figure avec
**ses sorties**, dans l'ordre du graphe. Une affaire ne peut aller que là où une transition la
mène ; une étape sans sortie est un point d'arrivée, et l'écran l'écrit — « Aucune sortie : les
cards s'y arrêtent » — plutôt que de la faire disparaître.

![Le bloc « Transitions déclarées » : les sorties de Prospection, dont « Vers Perdu » avec « Motif exigé »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/transitions.jpg)

Chaque sortie affiche l'étape d'arrivée, le **libellé du bouton** qui la déclenche depuis une
affaire, et la mention **« Motif exigé »** lorsqu'un commentaire est obligatoire pour l'emprunter.

- **Déclarer** : « Déclarer une transition » ouvre un formulaire à deux listes. La liste d'arrivée
  ne propose ni l'étape de départ elle-même — une étape ne va pas vers elle-même — ni les arrivées
  **déjà déclarées** depuis ce départ. Lorsqu'il ne reste aucune arrivée possible, le formulaire le
  dit. Un workflow d'une seule étape ne peut porter aucune transition, et l'écran l'annonce.
- **Le libellé du bouton est facultatif.** Laissé vide, le menu d'une affaire affiche le libellé de
  l'étape d'arrivée. Une valeur composée uniquement d'espaces est refusée.
- **Exiger un motif** : la case rend le commentaire obligatoire. Le déplacement d'une affaire par
  cette transition sera refusé sans lui — c'est la règle décrite au [§9.3](#faire-avancer-une-affaire-ce-que-le-produit-autorise-et-ce-qu-il-refuse), vue depuis son réglage.
- **Modifier** : le crayon change le libellé et le motif exigé, jamais les deux extrémités. Changer
  une extrémité, c'est une autre transition : déclarez-la, puis retirez l'ancienne.
- **Retirer** : la corbeille, après confirmation. Rien ne retient une transition — contrairement à
  une étape, aucune affaire ne la « porte » —, donc le retrait aboutit toujours si vous êtes
  administrateur. Les deux étapes, elles, restent dans le workflow ; seule la porte entre elles se
  ferme.

![Le bouton « Déclarer une transition », sous un point d'arrivée](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/declarer-une-transition.jpg)

Si un autre administrateur déclare la même transition pendant que votre formulaire est ouvert, le
serveur refuse la vôtre et l'écran affiche « Cette transition est déjà déclarée. » Rien n'est écrit
deux fois.

![Le formulaire « Nouvelle transition » refusé : « Cette transition est déjà déclarée. »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/deja-declaree.jpg)

### 18.7 Les questions du formulaire

Sous les transitions, le bloc « Champs du formulaire » liste les **questions posées sur chaque
affaire** de ce workflow, dans l'ordre où elles apparaissent sur la fiche ([§9.6](#la-fiche-d-une-affaire-son-en-tete-son-formulaire-et-ce-qu-ils-montrent)). Chaque ligne
montre le libellé de la question, sa **clé** entre parenthèses techniques, son **type**, et son
texte d'aide s'il en porte un.

![Le bouton « Déclarer un champ », sous la dernière question](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/declarer-un-champ.jpg)

![Le bloc « Champs du formulaire » et sa première question, avec sa clé et son type](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/champs-du-formulaire.jpg)

- **Déclarer** : « Déclarer un champ » ouvre le formulaire. Vous y saisissez une **clé**, un
  **libellé** et un **type**. La clé n'accepte que des minuscules, des chiffres et des tirets
  simples : c'est elle qui nomme la question dans les exports et dans les messages d'erreur. Une
  clé déjà employée dans ce workflow est refusée — l'écran affiche « Cette clé est déjà prise dans
  ce workflow. »
- **Les types à choix** — « Choix unique » et « Choix multiple » — font apparaître la liste des
  **choix proposés**. Chacun porte une clé et un libellé, et deux choix ne peuvent pas partager la
  même clé : les réponses seraient impossibles à distinguer. Un champ à choix a besoin d'au moins
  un choix pour être enregistré.
- **Le type « Montant »** demande une **devise**, en trois lettres majuscules, par exemple `EUR`.
- **Modifier** : le crayon change le **libellé**, le **texte d'aide** et, pour les types
  concernés, les **choix** ou la **devise**. La clé et le type, eux, ne se modifient plus : la clé
  est citée par les exports, et changer le type laisserait les réponses déjà saisies dans l'ancien
  format. Pour en changer, archivez la question et déclarez-en une nouvelle.
- **Réordonner** : les flèches déplacent la question dans le formulaire. L'ordre à l'écran est
  celui que voient les équipes sur chaque affaire.
- **Archiver** : la question disparaît des formulaires, **et les réponses déjà saisies sont
  conservées**. C'est le seul retrait que le produit connaisse : aucune question n'est jamais
  supprimée. Une question archivée reste dans la liste, marquée « Archivé », et le bouton de
  restauration la remet en place.

![Le formulaire « Nouveau champ » refusé : « Cette clé est déjà prise dans ce workflow. »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/cle-prise.jpg)

![Le type « Choix unique » fait paraître les choix proposés](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/choix-unique.jpg)

![Le type « Choix multiple »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/choix-multiple.jpg)

![Le type « Montant » demande une devise, ici EUR](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/montant.jpg)

![Une question archivée reste dans la liste, marquée « Archivé »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/question-archivee.jpg)

Si vous n'êtes pas administrateur de l'espace de travail, les commandes de l'éditeur sont grisées et
un bandeau dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) ; le serveur refuse de toute façon l'enregistrement.

### 18.8 La visibilité des questions, étape par étape

Sous les questions, le bloc « Visibilité des champs, étape par étape » est une **grille** : une
ligne par question, une colonne par étape, et sur chaque case ce que la question devient à cette
étape-là.

Quatre états par case :

![La grille « Visibilité des champs, étape par étape » : « Masqué », « Par défaut », « Affiché », « Exigé »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/grille.jpg)

- **Par défaut** — aucune règle n'est enregistrée pour ce couple, et la question est **affichée** ;
- **Masqué** — la question n'apparaît pas sur les affaires de cette étape, et n'y est pas demandée ;
- **Affiché** — la question apparaît, facultative ;
- **Exigé** — la question apparaît, et elle doit être renseignée **pour qu'une affaire entre dans
  cette étape**. Une affaire déjà arrivée n'en est jamais chassée : le manque est signalé sur sa
  fiche sans bloquer sa lecture.

« Par défaut » et « Affiché » produisent le même formulaire. Le premier n'enregistre rien, le
second enregistre une règle explicite ; la grille les distingue pour ne pas effacer une règle que
vous n'avez pas désignée. Le choix part **dès que vous le faites** : il n'y a pas de bouton
d'enregistrement, chaque case étant une règle à elle seule.

Deux précisions que l'écran écrit lui-même sous le tableau :

- une **question archivée n'apparaît pas** dans la grille — elle ne figure dans aucun formulaire.
  Ses règles sont conservées et redeviennent effectives si vous la restaurez ;
- sur un écran étroit, **le tableau défile de lui-même** vers la droite ; la page, elle, ne défile
  jamais horizontalement.

La grille se parcourt entièrement au clavier, chaque case annonçant la question **et** l'étape
qu'elle règle.

### 18.9 Ce qu'il faut avoir rempli pour emprunter un chemin

Sous la grille, le bloc « Champs exigés pour franchir une transition » reprend les chemins dans
l'ordre du graphe et écrit, sous chacun, ce qu'une affaire doit avoir renseigné pour l'emprunter.

![« Champs exigés pour franchir une transition » : la transition Prospection vers Relance, sans champ exigé, avec « Exiger un champ » et « Exiger un point »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/exigences.jpg)

Une exigence a **deux origines possibles**, et chaque ligne dit la sienne :

- **exigé par la règle de l'étape d'arrivée** — la question est réglée sur « Exigé » dans la grille
  ci-dessus, pour l'étape où ce chemin arrive. Elle vaut alors pour **tous** les chemins qui mènent
  à cette étape ;
- **exigé par cette transition** — la question n'est obligatoire que pour ce chemin-là, quels que
  soient les réglages de l'étape d'arrivée ;
- une même question peut porter **les deux** ; elle est alors écrite comme telle.

![Une ligne de la grille : la question réglée sur « Exigé » à certaines étapes](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/regle-exigee.jpg)

Cette distinction commande ce que vous pouvez faire depuis ce bloc. Une exigence venue d'une règle
**n'y porte aucune commande de retrait** : elle se modifie dans la grille, à la case correspondante.
Retirer ici ce qui a été réglé là-haut vous aurait laissé croire à un effet que le formulaire
n'aurait pas eu.

Deux gestes seulement, tous deux confirmés en base :

- **Exiger un champ** ouvre un court formulaire sous le chemin concerné. La liste ne propose que
  des questions qu'il est utile d'exiger : celles déjà liées à ce chemin en sont retirées, et les
  questions archivées n'y figurent jamais. Une question déjà exigée par la règle de l'étape
  d'arrivée reste proposée, avec un avertissement qui dit ce qu'elle changera — rien, tant que
  cette règle ne change pas.
- **Ne plus exiger** demande une confirmation nommant la question et le chemin. Elle rappelle que la
  question **reste dans le formulaire** : elle cesse seulement d'être obligatoire pour ce chemin.

**Exiger un champ de l'affaire.** Un chemin peut aussi exiger un champ commun à toute affaire de l'espace
([section 18.16](#les-champs-communs-a-toute-affaire)), par exemple un numéro de TVA avant la relance. Dès que l'espace en
déclare, la liste d'« Exiger un champ » les range dans un second groupe, après les questions du workflow, et l'aperçu dit
combien d'affaires en cours ne pourraient plus emprunter le chemin tant que ce champ est vide. Une fois exigé, le champ
s'écrit sur sa ligne avec la mention **« Champ de l'affaire »**, et « Ne plus exiger » le retire comme une question.

![Le chemin « Prospection vers Relance » exige le numéro de TVA, marqué « Champ de l'affaire », avec « Ne plus exiger »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/exigence-champ-commun.jpg)

Deux précisions que l'écran écrit lui-même :

- un chemin sans aucune exigence l'annonce en toutes lettres — « Aucun champ exigé » —, jamais par
  une liste vide ;
- une question **archivée** encore liée à un chemin est nommée **sans effet** : elle ne figure dans
  aucun formulaire, donc elle n'est demandée nulle part. La liaison est conservée et redevient
  effective si vous restaurez la question.

Si un autre administrateur déclare la même exigence pendant que vous remplissez le formulaire,
l'écran vous le dit — « Ce champ est déjà exigé par cette transition » — au lieu d'afficher une
erreur technique.

### 18.10 Les checklists des étapes, et les points qu'un chemin exige

**Les points d'une étape.** Juste avant les exigences, le bloc **« Checklists des étapes »** liste chaque étape du
workflow dans l'ordre du graphe, avec ses points. Ces points sont **ajoutés automatiquement aux affaires qui entrent dans
l'étape** ; elles les cochent ensuite sur leur fiche ([section 9.9](#la-checklist-d-une-affaire-les-points-a-cocher)).

![Le bloc « Checklists des étapes » : les points de Prospection, avec « Renommer » et « Archiver »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/checklists.jpg)

- **« Ajouter un point »**, sous chaque étape, ouvre un champ : saisissez le libellé, puis « Ajouter » ou Entrée.
- **« Monter »** et **« Descendre »** changent l'ordre ; ils sont grisés en tête et en queue de liste.
- **« Renommer »** corrige le libellé. Les affaires qui portent déjà ce point gardent l'ancien libellé : il a été copié
  à leur entrée dans l'étape.
- **« Archiver »** retire le point des affaires **à venir** : il n'est plus ajouté à celles qui entrent dans l'étape,
  mais celles qui le portent déjà le gardent. Le point reste dans la liste, marqué « Archivé », et **« Désarchiver »** le
  rétablit. Aucun de ces gestes ne demande de confirmation : chacun se défait d'un clic.

![Un point archivé, « Proposition envoyée », marqué « Archivé », avec « Désarchiver »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/point-archive.jpg)

![Le bouton « Ajouter un point » sous une étape](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/ajouter-un-point.jpg)

**Les points qu'un chemin exige.** Dans le bloc des exigences, sous chaque chemin et après les questions exigées, la
ligne **« Points de checklist exigés »** liste les points qu'une affaire doit avoir cochés pour emprunter ce chemin.

![« Points de checklist exigés » sous la transition Relance vers Négociation, avec « Ne plus exiger »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/points-exiges.jpg)

- **« Exiger un point »** propose les seuls points **de l'étape de départ** du chemin — ceux que l'affaire a reçus en y
  entrant —, non archivés et pas encore exigés. Quand il n'y en a aucun, une phrase le dit à la place du bouton.
- **« Ne plus exiger »** retire l'exigence, sans confirmation ; le point reste dans l'étape.
- **Un point archivé encore exigé reste exigé**, et l'écran le dit : « Toujours exigé : retirez l'exigence pour ne plus
  bloquer cette transition. »
- Un workflow **sans question** montre quand même ses chemins, pour leurs points.

![Un point archivé encore exigé : « Toujours exigé : retirez l'exigence pour ne plus bloquer cette transition. »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/toujours-exige.jpg)

![Le bouton « Exiger un point » sous un chemin](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/exiger-un-point.jpg)

Sur le tableau, un déplacement refusé faute de points cochés **nomme les points**, et le lien **« Cocher ces points »**
ouvre la fiche de l'affaire sur son bloc « Checklist », le premier point exigé prêt à être coché.

![Le refus du tableau nomme le point à cocher, avec le lien « Cocher ces points »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/cocher-ces-points.jpg)

![La fiche ouverte sur son bloc « Checklist », le point exigé à cocher](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/checklist-de-l-affaire.jpg)

Ces gestes sont réservés aux administrateurs de l'espace ; les autres voient le bloc, ses commandes grisées.

### 18.11 Ce qu'une exigence fera aux affaires en cours

Rendre une question obligatoire est le seul réglage de cet écran qui puisse **empêcher** une affaire
existante d'avancer. L'éditeur vous dit donc, **avant** d'enregistrer, ce que le réglage ferait.

Quand vous passez une case de la grille à **« Exigé »**, rien n'est enregistré tout de suite : une
confirmation s'ouvre sous le tableau et annonce **deux** nombres, qui ne se déduisent pas l'un de
l'autre :

![La confirmation d'une case passée à « Exigé » : les affaires déjà à l'étape, et celles qui ne pourront plus y entrer](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/exiger-une-case.jpg)

![Des lignes de la grille : « Masqué », « Affiché », « Par défaut » et « Exigé »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/etats-d-une-case.jpg)

- combien d'affaires sont **déjà** à cette étape — leur fiche signalera le manque, mais elles ne
  sont **jamais** déplacées ni bloquées en lecture ;
- combien d'affaires **ne pourront plus entrer** dans cette étape tant que la question sera vide.

Les deux peuvent être très différents. Sur l'étape initiale, aucun chemin n'arrive : le second
nombre est nul alors que le premier ne l'est pas. Sur une étape de fin, c'est souvent l'inverse.

Tant que vous n'avez pas confirmé, **rien n'est écrit** : « Annuler » rend la case à son état
enregistré. Les trois autres états — « Par défaut », « Masqué », « Affiché » — s'appliquent
immédiatement comme avant : aucun d'eux ne bloque une affaire.

Le formulaire **« Exiger un champ »** d'une transition affiche le même genre de nombre dès que vous
choisissez une question, sous la liste : combien d'affaires ne pourront plus emprunter **ce
chemin-là**. Une exigence de chemin ne concerne que lui, à la différence d'une case de la grille qui
vaut pour toutes les entrées dans l'étape.

![Le formulaire « Exiger un champ » d'un chemin : le nombre d'affaires qui ne pourront plus l'emprunter](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/exiger-un-champ.jpg)

![Le bouton « Exiger un champ » sous un chemin](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/exiger-un-champ-bouton.jpg)

Deux précisions honnêtes :

- ces nombres comptent les affaires **que vous avez le droit de voir** ;
- si la mesure échoue, l'écran le dit — « n'ont pas pu être mesurés » — et **laisse le geste
  possible** : c'est une aide à la décision, pas une autorisation. Le contrôle réel reste appliqué
  au moment où une affaire tente de changer d'étape.

### 18.12 Ce qui n'est pas encore là

- La prévisualisation ne montre **aucune liste nominative** des affaires concernées, seulement leur
  nombre.
- Retirer une exigence n'est pas prévisualisé : cela ne bloque rien, cela lève une contrainte.
- Exiger une même question sur **plusieurs chemins d'un coup** n'est pas possible : le geste se
  répète chemin par chemin.

### 18.13 Garder une photographie d'un workflow, et y revenir

**Où.** Le bloc **Versions**, tout en bas de l'éditeur de workflows, sous les exigences de chemin.

Un workflow change : ses étapes, ses transitions, ses questions et leurs règles se modifient à tout
moment. Une **version** est une photographie datée, numérotée et signée de sa composition entière.
Elle ne se modifie pas et ne se supprime pas — c'est tout son intérêt.

**Le tableau des versions** liste, de la plus récente à la plus ancienne : son numéro, la date de
publication, la personne qui l'a publiée, sa note éventuelle et le début de son empreinte — le
condensé qui identifie la composition. Un workflow qui n'a jamais été publié le dit en toutes
lettres.

![Le bloc « Versions » : la version 1, publiée comme point de retour avant une suggestion de l'IA](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/versions.jpg)

**Publier une version** fige la composition actuelle. Une note facultative aide à la retrouver plus
tard ; elle ne change rien à ce qui est conservé. Publier **ne change rien** au fonctionnement : les
affaires continuent de circuler sur le workflow vivant, une version est un témoin, pas une cible.
Publier deux fois de suite sans avoir rien modifié entre-temps est **refusé**, et l'écran l'écrit :
deux versions identiques ne seraient distinguables par personne.

**Comparer deux versions** dit ce que la version **cible** ajoute, retire ou modifie par rapport à
la version de **base** — le sens est celui que vous choisissez dans les deux listes. Le résultat est
rangé en six familles : le workflow lui-même, les étapes, les transitions, les questions, les règles
de visibilité et les questions exigées par un chemin. Chaque élément est marqué *Ajouté*, *Retiré*
ou *Modifié*, et une modification dit l'attribut concerné, sa valeur avant et sa valeur après.
Comparer une version à elle-même est permis, et l'écran répond simplement que rien ne les distingue.

**Prévoir une restauration** demande au produit, avant tout geste, où chaque affaire atterrirait si
cette version était rétablie. Le plan dit combien d'affaires sont concernées, combien ne bougeraient
pas, combien seraient déplacées et combien **attendent une instruction**. Les affaires **archivées**
et celles **en corbeille** y figurent comme les autres : elles occupent une étape, elles aussi.

Lorsque la restauration ferait disparaître une étape, celle-ci apparaît avec le nombre d'affaires
qu'elle porte, et une liste déroulante vous demande **où les envoyer**. Le produit ne choisit jamais
à votre place, même lorsqu'une étape disparue est sur le point d'être rétablie : il la nomme, il ne
la choisit pas. Chaque choix relance le calcul du plan, et le verdict est mis à jour.

**Restaurer** rétablit la composition photographiée, en une seule fois ou pas du tout. Avant toute
écriture, le produit **publie la composition actuelle comme point de retour** : revenir en arrière
est alors la même manœuvre, appliquée à cette nouvelle version. Le résultat reste affiché — le point
de retour, le nombre d'affaires déplacées, les étapes et les questions créées, supprimées ou
modifiées. Tant qu'une affaire attend une instruction, la restauration est **refusée** et le dit.

**Ce qui n'est pas restauré, et le produit l'écrit** : le **nom** du workflow, sa portée, son track
et son caractère par défaut. Ce sont son identité et son placement, pas sa composition. Une question
devenue surnuméraire est **archivée**, jamais supprimée : les réponses déjà saisies sont conservées.

**Qui peut le faire.** Publier, prévoir et restaurer sont réservés aux **administrateurs** de
l'espace de travail. Les commandes restent visibles pour tout le monde, grisées pour qui n'administre
pas l'espace, avec un bandeau qui dit pourquoi ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) ; le serveur refuse de toute façon.

### 18.14 Ce qui n'est pas encore là, côté versions

- La **liste des affaires** du plan est bornée à deux cents entrées, et l'écran écrit combien il en
  montre sur combien. Cette borne n'est pas réglable depuis l'interface.
- Aucune **purge** ni rétention : le nombre de versions ne fait que croître.
- Une version ne porte **aucune commande de ligne** : elle ne se renomme pas, ne se supprime pas, et
  sa note ne se modifie plus après coup.

### 18.15 Préparer des modèles d'affaires

Quand vos affaires se ressemblent — un audit, une formation, un atelier —, un **modèle** évite de tout ressaisir : choisi
dans « Nouvelle affaire » ([section 9.10](#le-tableau-kanban-d-un-channel)), il pose sur l'affaire qui naît un titre
proposé, une description, un montant, les réponses aux questions du workflow et des points de checklist. Un modèle sert
**les affaires d'un workflow** : il n'est proposé que dans les channels qui suivent ce workflow.

![Le bouton « Nouvelle affaire » d'un tableau](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/nouvelle-affaire.jpg)

![La création d'une affaire : le modèle « Audit flash » choisi a rempli le titre](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/choisir-un-modele.jpg)

**L'écran.** **Réglages ▸ Modèles d'affaires**, juste après les workflows, range les modèles par workflow. Chaque ligne
donne le nom du modèle, puis son titre proposé, son montant et son nombre de points.

![Réglages ▸ Modèles d'affaires : « Nouveau modèle », et le modèle « Audit flash » avec « Modifier » et « Archiver »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/modeles.jpg)

- **« Nouveau modèle »** ouvre une fiche dans la page : **Workflow**, **Nom**, **Titre proposé**, **Description**,
  **Montant** et **Devise**, puis les **points de checklist** — « Ajouter un point » ajoute une ligne, « Retirer » l'ôte.
  « Enregistrer » le pose ; « Annuler » ou `Échap` referme sans rien écrire.
- **« Modifier »** rouvre la fiche d'un modèle. Son workflow ne change plus : la fiche le dit en une phrase, parce que
  ses réponses répondent aux questions de ce workflow-là.
- **« Archiver »** retire le modèle de « Nouvelle affaire », sans confirmation ; la case **« Afficher les archivés »** le
  ramène dans la liste, marqué « Archivé », avec **« Désarchiver »**. Archiver libère son nom.
- Deux modèles non archivés ne peuvent pas porter **le même nom**, majuscules comprises : l'écran le dit sous les champs
  et garde votre saisie.

![La fiche d'un nouveau modèle : workflow, nom, titre proposé, montant, un point de checklist avec « Retirer », les questions du workflow](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/nouveau-modele.jpg)

![« Afficher les archivés » coché : le modèle archivé « Atelier découverte (2025) », avec « Désarchiver »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/modele-archive.jpg)

**Les réponses aux questions.** Sous les points, la fiche montre les questions du workflow, chacune avec le même
contrôle que sur la fiche d'une affaire. Elles s'enregistrent avec le modèle. Laissez une question vide pour qu'elle reste
sans réponse ; une case décochée reste aussi sans réponse. Les questions qui désignent une personne ou un fichier —
contact, membre, pièce jointe — ne se répondent pas dans un modèle : elles appartiennent à une affaire. Si le modèle en
porte une réponse, parce qu'il a été enregistré depuis une affaire, elle est conservée, et la fiche le dit. À la
création, changer de workflow efface les réponses déjà saisies : ce ne sont plus les mêmes questions. Une réponse mal
formée, comme une adresse incomplète, est refusée sous les champs, et votre saisie reste en place.

**Enregistrer une affaire comme modèle.** Sur la fiche d'une affaire, après « Mettre en sommeil », le bouton
**« Enregistrer comme modèle »** ouvre un petit panneau : le **nom du modèle**, prérempli du titre de l'affaire, puis
« Enregistrer ». Le modèle reprend le titre, la description, le montant, les réponses aux questions et les libellés des
points de checklist de l'affaire — **sans les cochages** : un modèle prépare une affaire, il ne dit pas où elle en est.
Un message confirme le nom du modèle enregistré.

![Dans l'en-tête d'une affaire, « Enregistrer comme modèle » après « Mettre en sommeil »](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/enregistrer-comme-modele.jpg)

**Qui peut le faire.** Préparer, modifier, archiver un modèle et enregistrer une affaire comme modèle sont réservés aux
**administrateurs de l'espace**. Les autres voient l'entrée des réglages grisée, et le bouton de la fiche grisé, avec la
raison ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Choisir un modèle à la création
d'une affaire est ouvert à quiconque peut créer une affaire dans le channel.

### 18.16 Les champs communs à toute affaire

Les questions d'un workflow ([section 18.7](#les-questions-du-formulaire)) ne valent que pour les affaires de ce
workflow. Certaines informations valent pour **toute affaire de l'espace**, quel que soit son channel : un numéro de
SIRET, un secteur d'activité. On les déclare une fois, dans **Réglages ▸ Champs de l'affaire**, juste après les
workflows.

![Réglages ▸ Champs de l'affaire : « Nouveau champ », « Afficher les archivés », et les champs de l'espace — SIRET, Secteur, Date de signature, Budget du client et d'autres — avec leur clé, leur type et leurs commandes](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/champs-de-l-affaire.jpg)

L'écran reprend exactement le formulaire et les commandes des questions d'un workflow : **« Nouveau champ »** demande une
clé, un libellé, un type, les choix d'une liste ou la devise d'un montant, et une aide ; les flèches réordonnent ; le
crayon modifie le libellé, l'aide, les choix ou la devise — la clé et le type ne changent plus ; l'archivage retire le
champ sans perdre les valeurs déjà saisies, et la case **« Afficher les archivés »** le ramène avec sa commande de
restauration.

**Un champ employé ne s'archive pas.** Si une transition d'un workflow exige le champ pour être franchie, ou si un modèle
d'email le cite ([section 14.1](#ecrire-un-modele)), l'archivage est refusé, et le message nomme chaque emploi — le
workflow, l'étape de départ et l'étape d'arrivée d'une transition, le nom d'un modèle. Retirez d'abord ces emplois ; le
lien **« Ouvrir l'éditeur de workflows »** mène aux exigences.

![L'archivage refusé : le champ est exigé par la transition « Prospection → Relance » du « Cycle commercial standard », et le lien vers l'éditeur](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/champ-commun-exige.jpg)

**Qui peut le faire.** Tout membre consulte cet écran ; déclarer, modifier, réordonner, archiver et restaurer sont réservés
aux **administrateurs de l'espace**. Pour les autres, les commandes restent visibles mais grisées, avec la raison en tête
de l'écran ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)).

Un chemin peut exiger l'un de ces champs pour être franchi ([section 18.9](#ce-qu-il-faut-avoir-rempli-pour-emprunter-un-chemin)).
Sur la fiche d'une affaire, ils se remplissent dans le bloc « Champs de l'affaire »
([section 9.6](#la-fiche-d-une-affaire-son-en-tete-son-formulaire-et-ce-qu-ils-montrent)).

Dans le formulaire d'un champ, la case « Afficher dans la liste des affaires » en fait une colonne de la vue liste de
chaque channel ([section 9.11](#la-vue-liste-d-un-channel)), après les colonnes habituelles ; la ligne du champ porte alors
la mention « Dans la liste ». Les champs qui désignent une personne, un contact ou un fichier ne s'affichent pas en
colonne : la case leur est refusée, et l'écran le dit. Le choix vaut pour tout l'espace. Chaque champ, listé ou non, se
filtre aussi dans la vue liste ([section 9.11](#la-vue-liste-d-un-channel)).

![Le formulaire du champ « Numéro de TVA » : la case « Afficher dans la liste des affaires » cochée, et la mention « Dans la liste » sur sa ligne](manuel/images/composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire/dans-la-liste.jpg)

## 19. Le catalogue de nœuds : le vocabulaire de vos workflows

Un **nœud** est un état par lequel une affaire peut passer : « Prospection », « Négociation »,
« Perdu ». Le catalogue est la liste de ceux qui ont un nom dans votre espace de travail, et les
workflows y puisent leurs étapes. Deux workflows différents qui emploient le même nœud parlent du
même état — c'est ce qui rend comparable le temps passé en « Relance » d'un channel à l'autre.

![L'écran Catalogue de nœuds : chaque nœud avec son libellé, sa clé, sa nature et sa probabilité](manuel/images/le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows/catalogue.jpg)

On y arrive par **« Réglages ▸ Catalogue de nœuds »**.

### 19.1 Ce que chaque ligne montre

![Les lignes du catalogue : « Ouvert », « Gagné », « Perdu », et un nœud « Archivé » avec « Rétablir »](manuel/images/le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows/lignes.jpg)

- le **libellé**, dans la couleur du nœud — la même que celle que le tableau kanban lui donnera ;
- sa **clé**, en petits caractères techniques : c'est l'identifiant durable sur lequel les
  statistiques s'appuient ;
- son **type** — « Ouvert », « Gagné » ou « Perdu » —, écrit en toutes lettres. C'est lui qui permet
  de calculer un taux de conversion sans deviner d'après le libellé ;
- sa **probabilité par défaut** et son **seuil de relance**, quand ils sont renseignés. Une case
  vide veut dire que le nœud ne se prononce pas, ce qui n'est **pas** la même chose que zéro :
  « Perdu » vaut réellement 0 %, alors qu'un autre nœud peut n'avoir aucune signification
  prévisionnelle ;
- la mention **« Archivé »**, le cas échéant.

### 19.2 Créer un nœud

![Le formulaire « Nouveau nœud » : libellé, clé, type, couleur, probabilité et seuil de relance](manuel/images/le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows/nouveau-noeud.jpg)

« Nouveau nœud » ouvre un formulaire sous l'en-tête. Le libellé propose une clé, que vous pouvez
corriger : elle doit être en minuscules, chiffres et tirets, et rester unique dans l'espace de
travail. La proposition est une commodité et rien de plus — pour « Nœud de suivi », elle rend
`n-ud-de-suivi`, la ligature « œ » n'étant pas convertible automatiquement ; corrigez-la avant
d'enregistrer.

Probabilité et seuil de relance sont facultatifs. Laissés vides, ils restent vides.

### 19.3 Modifier un nœud

![Un nœud du catalogue et sa commande « Modifier »](manuel/images/le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows/modifier.jpg)

« Modifier » ouvre le même formulaire à la place de la ligne, sans la clé : **la clé ne se modifie
pas**. Elle est ce sur quoi vos statistiques s'appuient, et la renommer réécrirait l'histoire de
toutes les affaires passées par ce nœud. Si un nœud ne convient plus, archivez-le et créez-en un
autre.

Les deux formulaires, création et modification, portent en dernier un champ de **description**, facultatif : quelques
lignes qui disent ce que l'étape signifie pour une affaire. Elle paraît au survol de l'étape, sur le tableau et sur la
fiche ([§3.6](#la-description-d-un-track-d-un-channel-ou-d-une-affaire-au-survol)), dans **tous** les workflows qui
emploient ce nœud — sauf là où une étape la remplace par la sienne ([§18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire)).
Vider le champ la retire. Elle ne s'affiche pas sur la ligne du nœud, qui ne montre que ses attributs courts.

![Le champ de description du nœud « Prospection », dans son formulaire](manuel/images/le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows/description-noeud.jpg)

### 19.4 Archiver un nœud, et le rétablir

![Un nœud archivé, marqué « Archivé », avec « Rétablir »](manuel/images/le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows/archive.jpg)

Archiver retire le nœud des workflows à composer, sans rien effacer. Le nœud reste dans la liste,
marqué « Archivé », et « Rétablir » le remet en service — ce geste-là ne demande aucune
confirmation, puisqu'il ne détruit rien.

**Un nœud sur lequel des affaires se trouvent encore ne s'archive pas.** Le produit refuse, dit
combien d'affaires en cours l'occupent, et vous demande de les déplacer d'abord. Ce refus vient du
serveur : la commande reste offerte, et c'est en la déclenchant que vous obtenez le compte exact.
Les affaires archivées ou mises à la corbeille ne comptent pas.

### 19.5 Réordonner le catalogue

Les deux flèches en tête des commandes d'une ligne la font monter ou descendre d'un cran. Chaque
clic écrit l'ordre immédiatement : il n'y a rien à valider.

- La flèche est **éteinte** quand le geste n'a nulle part où aller — sur la première ligne pour
  « monter », sur la dernière pour « descendre ». Survolez-la : elle dit pourquoi.
- Un nœud **archivé** ne se déplace pas, et ne porte donc aucune flèche. Il **garde sa place** dans
  la liste, et les nœuds actifs le franchissent normalement.
- Cet ordre est celui de l'écran et celui des listes où l'on choisit un nœud. Il ne change **rien**
  aux affaires en cours, ni aux workflows déjà composés : réordonner le vocabulaire ne réordonne
  aucun parcours.

Le geste reste possible sur un nœud que des affaires occupent — contrairement à l'archivage.
Déplacer un état dans la liste ne déplace aucune affaire.

### 19.6 Ce qui n'est pas encore là

- **Supprimer** un nœud n'existe pas, et n'est pas prévu : l'archivage tient lieu de retrait.
- Le nombre d'affaires posées sur un nœud n'est **pas affiché à l'avance** ; il apparaît dans le
  refus d'archivage.

## 20. La corbeille : ce qui a été retiré, et comment le rendre

**Où.** Barre latérale ▸ **Réglages** ▸ « Corbeille ».

![L'écran Corbeille d'un administrateur : un track, un channel et une affaire retirés](manuel/images/la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre/corbeille.jpg)

**Ce que l'écran montre.** Un tableau des objets retirés — tracks, channels et affaires mêlés —, du
plus récemment retiré au plus ancien. Chaque ligne dit son **type**, son **nom**, **qui** l'a
retiré, **quand**, **quand il sera effacé**, et **ce qu'il retient avec lui**.

![Le tableau de la corbeille : type, nom, retiré par, dates, ce qu'il retient avec lui, et « Restaurer »](manuel/images/la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre/tableau.jpg)

**Un objet reste 30 jours dans la corbeille, puis il est effacé définitivement, avec ce qu'il
contient.** Une phrase en tête de l'écran le rappelle. La colonne **« Effacement »** donne, pour
chaque ligne, la date à partir de laquelle l'objet sera effacé ; l'effacement a lieu **dans la nuit
qui suit**. La date de mise à la corbeille est celle du serveur, au moment du geste. Si la durée de
conservation n'a pas pu être lue, la phrase n'est pas affichée et la colonne écrit « Inconnue ».

**Ce que vous y voyez dépend de votre rôle.** Un **administrateur de l'espace** voit tout ce qui est
dans la corbeille. **Un autre membre n'y voit que ce qu'il y a lui-même mis** — une phrase le lui
rappelle en tête de l'écran : « Vous voyez ce que vous avez mis à la corbeille. ». C'est une règle
du serveur : une affaire qu'un autre a mise à la corbeille vous est introuvable, même par son
adresse. Dans tous les cas, vous n'y voyez que ce que vous avez par ailleurs le droit de lire, et le
nombre affiché dans « Retient avec lui » suit la même règle — c'est **votre** décompte, pas un
inventaire complet.

![La corbeille d'un membre qui n'administre pas l'espace : « Vous voyez ce que vous avez mis à la corbeille. »](manuel/images/la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre/corbeille-personnelle.jpg)

**« Auteur inconnu » n'est pas une anomalie.** Un objet peut avoir été retiré par un traitement
technique plutôt que par une personne, ou par un compte supprimé depuis. Le produit le dit au lieu
de laisser la case vide.

### 20.1 Restaurer

![Le refus de restaurer un channel dont le track est en corbeille : « Son parent est lui-même en corbeille : restaurez-le d'abord. »](manuel/images/la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre/parent-en-corbeille.jpg)

Le bouton **Restaurer** de la ligne. Aucune confirmation n'est demandée : restaurer ne détruit rien,
et le geste inverse est précisément celui qui a rempli cet écran.

Trois réponses sont possibles, et l'écran les distingue :

| Ce que vous voyez | Ce qui s'est passé |
|---|---|
| La ligne disparaît, un message confirme | L'objet est rendu, exactement dans l'état où il était |
| « Son parent est lui-même en corbeille : restaurez-le d'abord. » | Le rendre seul l'aurait rendu **à un endroit invisible** — un channel dans un track retiré, une affaire dans un channel retiré |
| « Rien n'a été restauré : cet objet n'est plus modifiable avec votre compte. » | Votre compte n'a pas le droit d'écrire sur cet objet. **Rien n'a changé** |

**« Restaurer » est grisé quand vous ne pouvez pas le faire** ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) : un track ou un channel se restaure
par un administrateur de l'espace, une affaire par qui peut écrire sur son onglet. Un bandeau en tête du
tableau dit lequel des deux cas vous concerne. Le message « Rien n'a été restauré » ne paraît plus que si
vos droits ont changé entre-temps ou n'ont pas pu être lus.

![Le refus « Rien n'a été restauré : cet objet n'est plus modifiable avec votre compte. » sous la ligne du track](manuel/images/la-corbeille-ce-qui-a-ete-retire-et-comment-le-rendre/plus-modifiable.jpg)

**La deuxième réponse est une règle du serveur, pas une précaution de l'écran** : elle vaut aussi
pour un script ou une intégration qui tenterait la même chose.

### 20.2 Ce que cet écran ne fait pas

- **On n'y retire rien, on y rend.** Le geste de mise à la corbeille vit là où vivent les objets —
  [chapitre 17](#administrer-l-arborescence-tracks-et-channels) pour un track et un channel, [chapitre 9.15](#mettre-une-affaire-a-la-corbeille) pour une affaire.
- **Aucun effacement manuel, et aucun « vider la corbeille ».** Seul l'effacement automatique, au
  bout de 30 jours, détruit un objet ([section 20.3](#l-effacement-definitif)).
- **Aucun filtre, aucun tri, aucune pagination** : la corbeille est rendue en entier, la plus
  récemment retirée d'abord.

### 20.3 L'effacement définitif

Chaque nuit, le produit efface ce qui est dans la corbeille depuis plus de 30 jours : les tracks
d'abord, puis les channels, puis les affaires. **Ce qui est effacé ne se restaure plus.**

- **Un objet emporte ce qu'il contient** : un track ses channels et leurs affaires, une affaire ses
  commentaires, ses activités, ses valeurs de champs, ses coûts et ses recettes. Les messages liés à
  une affaire effacée ne sont pas effacés : ils perdent seulement ce lien.
- **Le temps saisi n'est pas perdu avec son affaire.** Avant d'effacer une affaire, le produit
  reporte ses saisies de temps sur son channel ; avant d'effacer un channel, sur son track. Le temps
  et son coût restent dans les rapports, sous le dossier parent. Seul le temps saisi sur un **track**
  effacé disparaît, faute de parent.
- **Chaque effacement est inscrit au journal d'audit** ([chapitre 22](#le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace)), avec ce qu'il a emporté
  et ce qu'il a reporté, sans auteur : c'est le produit qui efface, pas une personne.
- **Un track peut rester bloqué.** Une affaire d'un autre track peut avoir imputé une dépense à l'un
  de ses budgets : effacer le track détruirait ce budget, et la dépense avec. Le produit ne le fait
  pas. La ligne du track porte alors la mention **« Bloqué »** dans la colonne « Effacement », et un
  administrateur dispose du bouton **« Réaffecter les dépenses »**. Il ouvre, sous la ligne, la liste
  de ces dépenses : pour chacune, choisissez le **budget cible** — un budget ouvert d'un autre track,
  de la même devise — et, pour un budget récurrent, son **occurrence**, puis **« Réaffecter »**. Une
  dépense rattachée à un budget clôturé se réaffecte après sa réouverture : le bouton **« Rouvrir le
  budget »** est proposé à sa place. Quand plus rien ne bloque, l'écran le dit, et le track sera
  effacé à sa date.

### 20.4 Ce qui n'est pas encore là

- Le retrait d'une **affaire** se fait depuis sa fiche ([chapitre 9.15](#mettre-une-affaire-a-la-corbeille)), et non depuis le
  tableau kanban ni la vue liste.
- La durée de conservation est la même pour tout l'espace ; elle ne se règle pas.

## 21. Les membres de votre espace : qui y travaille, avec quel rôle

Chaque espace de travail a ses **membres**, et chacun y tient un **rôle** : **Administrateur**, **Business developer**
ou **Lecteur**. Cet écran les montre à tous les membres ; seuls les administrateurs de l'espace y changent quelque chose.

![L'écran Membres : les trois membres et leur rôle, les attentes, et les droits fins](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/membres.jpg)

### 21.1 Ouvrir l'écran

![L'index des réglages : « Arborescence : tracks et channels », puis « Membres : personnes et rôles »](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/reglages.jpg)

Barre latérale ▸ **Réglages** ▸ **« Membres : personnes et rôles »**, juste après « Arborescence : tracks et channels ».

La liste montre une ligne par membre : son nom, son rôle et la date depuis laquelle il est membre. Les
administrateurs viennent en tête, puis les autres membres par ordre alphabétique. Une personne dont le profil n'a pas
de nom apparaît comme **« Compte sans nom »**.

### 21.2 Si vous n'administrez pas l'espace

Vous consultez la liste, mais vous ne la modifiez pas. Un bandeau le dit en tête de l'écran : les modifications sont
réservées aux administrateurs de l'espace. Les sélecteurs de rôle et les boutons **« Retirer »** restent visibles,
mais ils sont inactifs.

### 21.3 Changer le rôle d'un membre

![Le rôle de Farida Nowak changé, et le message « Rôle de Farida Nowak modifié. »](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/role-modifie.jpg)

Choisissez le nouveau rôle dans le sélecteur de sa ligne : le changement est enregistré **dès le choix**, sans bouton
à presser. Un message sous la liste le confirme — « Rôle de Jeanne Martin modifié. » —, puis la liste est relue.

**Un espace garde toujours au moins un administrateur.** Retirer le rôle d'administrateur au dernier d'entre eux est
refusé, et le message le dit : nommez d'abord un autre administrateur. Le sélecteur revient alors au rôle enregistré.

Vous pouvez changer votre propre rôle. Si vous cessez d'être administrateur, vous ne pourrez plus rien modifier sur
cet écran.

### 21.4 Retirer un membre de l'espace

**« Retirer »**, au bout de sa ligne, ouvre une confirmation sous la ligne. Elle nomme la personne et l'espace, et dit
ce que le retrait emporte : **ses droits fins sur les tracks et les channels de l'espace partent avec elle**. Le reste
de son compte n'est pas touché. **« Retirer de l'espace »** confirme ; **« Annuler »**, ou la touche Échap, referme
la confirmation sans rien changer.

![La confirmation « Retirer de l'espace » sous la ligne de Driss Lemoine](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/retirer.jpg)

**Vous retirer vous-même** est possible, et la confirmation vous prévient : vous ne serez plus membre de l'espace, et
vous perdrez l'accès à ses affaires comme à son administration. Le dernier administrateur ne peut pas se retirer.

### 21.5 Les attentes : les personnes qu'on attend

![Le bloc « Attentes » : une attente en suspens, une autre remplacée : « Lecteur devient Administrateur »](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/attentes.jpg)

Le CRM ne crée aucun compte : on y entre avec son identité LeLabs. Pour faire entrer quelqu'un dans l'espace, un
administrateur inscrit une **attente** — une adresse et un rôle. La personne devient membre, avec ce rôle, à sa
**première connexion LeLabs** avec cette adresse vérifiée ([chapitre 1](#se-connecter-et-se-deconnecter)).

La section **« Attentes »** vient sous la liste des membres. **Seuls les administrateurs de l'espace la voient** : pour
les autres membres, elle n'apparaît pas.

- **Inscrire une attente** ouvre un petit formulaire : **« Adresse »** et **« Rôle »**, puis **« Inscrire »**. La liste
  montre l'adresse, le rôle, qui l'a inscrite et depuis quand.
- **Changer le rôle d'une attente** : inscrivez de nouveau la même adresse avec le nouveau rôle. L'attente est
  **remplacée**, et le message le dit — « Attente de … remplacée : Lecteur devient Administrateur. ».
- **« Retirer »**, au bout de la ligne, retire l'attente aussitôt, sans confirmation : il suffit de la réinscrire pour
  revenir en arrière.
- Une attente **« En suspens »** ne se consommera qu'à l'arrivée d'un administrateur : c'est le cas d'une attente qui
  n'est pas administratrice, dans un espace qui n'a encore aucun administrateur membre. Vous ne la verrez que rarement
  ici, puisqu'un administrateur membre suffit à lever le suspens ; la plateforme la montre ([chapitre 32](#la-plateforme-espaces-membres-et-superadministrateurs)).
- **« Dernière tentative »** dit si la personne attendue a déjà essayé de se connecter, et pourquoi elle a été refusée :
  « Refusée le 21/10 : compte LeLabs pas encore vérifié », avec le nombre de refus quand il y en a eu plusieurs. Trois
  motifs existent : **adresse non vérifiée chez LeLabs** (la personne doit confirmer son adresse dans son compte
  LeLabs), **compte LeLabs pas encore vérifié** (LeLabs doit vérifier son compte), **l'espace n'a pas encore
  d'administrateur** (nommez-en un). « Aucune tentative refusée » veut dire que la personne n'a pas essayé — ou que son
  dernier essai date de plus de 90 jours : le CRM n'en garde pas la trace au-delà. Une adresse que personne n'attend ne
  laisse jamais de trace, et réinscrire une attente efface la sienne.

![Le formulaire d'une attente : « Adresse », « Rôle », et « Inscrire »](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/inscrire.jpg)

Une adresse mal formée est refusée, et le formulaire reste ouvert pour la corriger.

### 21.6 Les droits fins : restreindre ou rouvrir un track ou un channel

![Les droits fins de Farida Nowak : par track et par channel, le droit posé et l'accès effectif](manuel/images/les-membres-de-votre-espace-qui-y-travaille-avec-quel-role/droits-fins.jpg)

Le rôle d'un membre vaut pour tout l'espace. Les **droits fins** le précisent, track par track et channel par channel.
La section **« Droits fins »** vient en dernier ; **seuls les administrateurs de l'espace la voient**.

1. Choisissez la personne dans **« Membre »**. L'écran propose d'abord le premier membre qui n'est pas administrateur.
2. Le tableau liste chaque track, suivi de ses channels, par ordre alphabétique. Pour chacun :
   - **« Droit posé »** : **Hérité** (rien n'est posé : le droit vient du track, ou du rôle), **Membre** (lecture et
     écriture), **Lecture**, ou **Aucun accès** ;
   - **« Accès effectif »** : ce que la personne peut réellement faire — **Écriture**, **Lecture** ou **Aucun accès**.
     C'est le CRM qui le calcule, avec la même règle que partout ailleurs.
3. Choisissez un autre droit dans la liste : il est enregistré **dès le choix**, un message le confirme, et l'accès
   effectif est relu. **« Hérité »** retire le droit posé.

**Le droit le plus précis l'emporte** : celui d'un channel sur celui de son track, celui d'un track sur le rôle. On
peut donc fermer un track à quelqu'un et lui rouvrir un seul de ses channels. Le track apparaît alors « Aucun accès »,
avec la mention **« Lisible par l'un de ses channels »** : la personne voit son nom, pour atteindre le channel ouvert.

**Un administrateur n'est jamais restreint.** Sa matrice s'affiche, une phrase le rappelle, et ses droits ne se
modifient pas ici.

### 21.7 Quand un geste n'aboutit pas

Le message sous la liste dit pourquoi :

- **le dernier administrateur** : nommez-en un autre d'abord ;
- **rien n'a changé** : la personne n'était peut-être plus membre, ou vos droits ont changé entre-temps. La liste a été
  relue ;
- **ce geste est réservé aux administrateurs de l'espace** ;
- **le serveur n'a pas répondu** : vérifiez votre connexion et réessayez.

## 22. Le journal d'audit : ce qui s'est fait dans votre espace

Le CRM tient un **journal des gestes sensibles** de chaque espace. Ce sont les gestes qui changent qui peut faire quoi,
comment l'espace est configuré, et ce qui disparaît :

![L'écran Journal d'audit : les filtres, puis les entrées les plus récentes en tête](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/journal.jpg)

- **les droits et les appartenances** : un membre ajouté ou retiré, un rôle changé, une attente inscrite ou retirée, un
  accès à un track ou à un channel posé ou retiré ;
- **la configuration** : l'espace lui-même, les tracks, les channels, les workflows et leurs publications, les étapes,
  les transitions, le catalogue de nœuds, les champs de formulaire, les boîtes de réception et les identités
  d'expédition ;
- **les connexions** : chaque connexion réussie d'un membre ;
- **les effacements et la corbeille** : une affaire, un track ou un channel mis à la corbeille, restauré ou détruit, un
  commentaire ou une activité retirés, un contact ou une organisation supprimés ;
- **la rétention** : l'effacement des entrées de plus d'un an.

Le journal est tenu **par le CRM lui-même**. Un geste fait à l'écran, par l'API ou par l'assistant du connecteur MCP y
est inscrit de la même façon, avec la personne qui l'a fait. **Personne ne peut modifier ni supprimer une entrée**, pas
même un administrateur. Les entrées sont conservées **un an**, puis effacées chaque nuit, et cet effacement est
lui-même inscrit.

Le journal ne garde **jamais le nom d'un contact** : il ne garde que son identifiant, et l'écran lit le nom dans le
carnet au moment de l'affichage. Il ne garde pas non plus de contenu : ni le texte d'un commentaire, ni celui d'un
message, ni un mot de passe, ni la valeur d'un réglage.

### 22.1 Ouvrir le journal

![Les entrées « Membres » et « Journal d'audit » de l'index des réglages, ce dernier « Réservé aux administrateurs »](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/reglages.jpg)

![Le titre « Membres » de l'écran des membres](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/membres.jpg)

![Le journal ouvert par une lectrice : « Réservé aux administrateurs »](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/reserve-aux-administrateurs.jpg)

1. Ouvrez **« Réglages »** dans la barre latérale.
2. Choisissez **« Journal d'audit »**, juste après « Membres ».

Le journal est **réservé aux administrateurs de l'espace**. Pour un autre membre, l'entrée de l'index est grisée, et
l'adresse ouverte directement affiche **« Réservé aux administrateurs »**.

### 22.2 Lire une entrée

![Les colonnes « Date », « Acteur », « Geste » et « Détail » des premières entrées](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/entrees.jpg)

![Le bouton « Entrées plus anciennes », au bas du journal](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/entrees-plus-anciennes.jpg)

Le tableau montre les entrées les plus récentes en tête, sur quatre colonnes :

- **« Date »** : le jour et l'heure du geste ;
- **« Acteur »** : la personne qui l'a fait. **« Système ou compte supprimé »** désigne une entrée sans acteur : un geste
  du CRM lui-même (une tâche de nuit, par exemple), ou une personne dont le compte a été supprimé depuis ;
- **« Geste »** : une phrase qui dit ce qui s'est passé et sur quoi — « Webhook ajouté : Ancienne intégration »,
  « Données personnelles exportées : Contact anonymisé » ;
- **« Détail »** : ce qui a changé — « Modifié : activation » pour un webhook désactivé, l'ancien et le nouveau rôle
  pour un rôle changé, le droit posé pour un droit fin. Un texte trop long est coupé à l'écran ; survolez-le pour le lire
  en entier.

![Une entrée du journal sans acteur : « Système ou compte supprimé »](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/entree-sans-acteur.jpg)

Cinquante entrées s'affichent d'abord. **« Entrées plus anciennes »**, sous le tableau, ajoute les cinquante suivantes.

### 22.3 Filtrer

![Les filtres « Famille », « Acteur », « Du » et « Au » sur une période sans geste : « Aucun geste sur cette période »](manuel/images/le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace/periode-vide.jpg)

Au-dessus du tableau, quatre filtres se combinent :

- **« Famille »** : droits et appartenances, configuration, connexions, exports, effacements et corbeille, rétention ;
- **« Acteur »** : un membre de l'espace, ou « Système ou compte supprimé » ;
- **« Du »** et **« Au »** : une période, les deux jours compris.

Les filtres sont inscrits dans l'adresse de la page : vous pouvez la partager avec un autre administrateur.
**« Aucun geste sur cette période »** dit qu'aucune entrée ne correspond aux filtres. Les filtres restent au-dessus pour
les élargir.

### 22.4 Ce que le journal ne fait pas

- Il ne s'exporte pas : on le consulte à l'écran.
- Il n'inscrit pas les gestes ordinaires de la vie d'une affaire, comme un déplacement, un champ rempli ou un
  commentaire. L'historique de l'affaire les montre déjà.
- Il n'inscrit pas la déconnexion. Le CRM ne distingue pas une déconnexion d'une session expirée.
- Le superadministrateur garde son propre journal, celui de la plateforme ([chapitre 32](#la-plateforme-espaces-membres-et-superadministrateurs)).

## 23. Les budgets d'un track

**À quoi sert un budget.** Un budget est une **enveloppe de dépenses** d'un track — « Publicité
2026 », « Salon du web 2025 ». Les lignes de coût d'une affaire s'y rattachent, depuis la section
« Coûts » de sa fiche, et les écrans de coûts comparent, budget par budget, ce qui était prévu à ce qui
a été dépensé ([chapitre 24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)).

![Le bloc Budgets du track « Studio web » dans l'arborescence : nom, devise, enveloppe, récurrence, occurrences ouvertes, état](manuel/images/les-budgets-d-un-track/budgets-du-track.jpg)

![« Afficher les budgets clôturés » coché : le budget « Salon du web 2025 » paraît, marqué « Clôturé »](manuel/images/les-budgets-d-un-track/budgets-clotures.jpg)

![Le bouton « Nouveau budget »](manuel/images/les-budgets-d-un-track/bouton-nouveau-budget.jpg)

![Le formulaire « Nouveau budget » : nom, devise, enveloppe, seuil d'ancienneté, budget récurrent](manuel/images/les-budgets-d-un-track/nouveau-budget.jpg)

![La confirmation de clôture d'un budget, qui dit ce qu'il reste à saisir](manuel/images/les-budgets-d-un-track/cloturer.jpg)

![L'entrée « Arborescence : tracks et channels » de l'index des réglages, où vivent les budgets](manuel/images/les-budgets-d-un-track/reglages.jpg)

![Les onglets « Coûts » et « À saisir » de l'écran des coûts d'un track](manuel/images/les-budgets-d-un-track/onglets-des-couts.jpg)

![Le refus du serveur : « Ce budget porte des occurrences : supprimez-les avant de le rendre non récurrent. »](manuel/images/les-budgets-d-un-track/refus-non-recurrent.jpg)

![Le refus du serveur : « Seul un administrateur de cet espace de travail peut gérer les budgets. »](manuel/images/les-budgets-d-un-track/refus-role.jpg)

**Où.** Barre latérale ▸ **Réglages** ▸ « Arborescence : tracks et channels ». Dépliez un track avec
le chevron : sous ses channels paraît le bloc **« Budgets »**.

**Ce que le tableau montre**, une ligne par budget :

| Colonne | Contenu |
|---|---|
| Nom | le nom du budget |
| Devise | trois lettres — `EUR`, `CHF` |
| Enveloppe | le montant prévu ; **cellule vide** si l'enveloppe n'est pas décidée — ce n'est pas zéro |
| Récurrent | « Oui » ou « Non » |
| Occurrences ouvertes | pour un budget récurrent, le nombre de ses occurrences **non clôturées** ; c'est aussi le lien qui les déplie ([chapitre 23.1](#les-occurrences-d-un-budget-recurrent)). **Cellule vide** pour un budget non récurrent, qui n'en porte jamais |
| État | « Ouvert » ou « Clôturé », écrit en toutes lettres |
| Actions | monter, descendre, modifier, clôturer — ou rouvrir |

**Les budgets clôturés sont masqués par défaut.** Cochez **« Afficher les budgets clôturés »** pour
les faire reparaître : ils ne sont pas supprimés, ils sortent seulement du chemin.

**Créer un budget.** Le bouton **« Nouveau budget »**, sous le tableau, ouvre le formulaire dans la
page, le curseur dans le premier champ :

| Champ | Règle |
|---|---|
| Nom | obligatoire. Deux budgets **ouverts** d'un même track ne portent pas le même nom ; un budget clôturé peut, lui, garder un nom qu'un nouveau budget reprend — « Salon 2025 » l'année suivante |
| Devise | trois lettres majuscules, `EUR` par défaut. Une autre écriture est signalée sur le champ, et « Créer » reste indisponible |
| Enveloppe (facultative) | un nombre. **Laissez vide** si l'enveloppe n'est pas décidée ; un montant **négatif** est accepté — un avoir, un remboursement. Une saisie qui n'est pas un nombre est signalée sur le champ |
| Seuil d'ancienneté (facultatif) | un nombre de **jours entiers, à partir de 1**. Au delà, une dépense de ce budget qui attend son coût réel est signalée **en retard** dans l'onglet « À saisir » ([chapitre 27](#l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite)). **Laissez vide pour ne rien signaler** : aucun seuil n'est alors appliqué, pas même un seuil « par défaut ». « 0 » ou « 2,5 » sont signalés sur le champ |
| Budget récurrent (porte des occurrences) | à cocher pour un budget qui se décline en périodes — « Janvier 2026 », « Février 2026 ». Un budget récurrent ne reçoit aucune ligne de coût tant qu'il ne porte pas au moins une occurrence ouverte ([chapitre 23.1](#les-occurrences-d-un-budget-recurrent)) |

**Modifier un budget.** Le crayon rouvre le même formulaire, **prérempli** avec les valeurs
actuelles. Vider l'enveloppe ou le seuil les **efface** réellement. Un budget qui porte des
occurrences ne redevient pas non récurrent : retirez d'abord ses occurrences.

**Réordonner.** Les flèches montent ou descendent un budget d'un cran ; elles sont désactivées en tête
et en fin de liste, et le disent.

**Clôturer un budget.** Le cadenas demande une **confirmation**, dans la page : « Clôturer le budget
« … » ? ». Elle dit ce que la clôture fait — le budget sort du tableau sans être supprimé, et peut
être rouvert — et elle **compte** les dépenses du budget qui attendent encore leur coût réel : « Ce
budget porte n ligne(s) sans coût réel ; elles resteront saisissables après la clôture. » La clôture
n'est **pas empêchée** par ce décompte : c'est une décision de gestion, elle est seulement éclairée.
Un budget clôturé **ne reçoit plus de nouvelle ligne de coût** ; celles qu'il porte restent, et leur
coût réel se saisit encore — les factures arrivent souvent après la clôture.

**Rouvrir un budget.** Affichez les budgets clôturés, puis utilisez le cadenas ouvert. Aucune
confirmation n'est demandée. Si un budget ouvert du track a repris son nom entre-temps, la
réouverture est refusée : renommez l'un des deux.

**Un budget ne se supprime pas** : des dépenses le référencent, et le supprimer effacerait la
dépense constatée. On le clôture.

**Qui.** Créer, modifier, réordonner, clôturer et rouvrir un budget sont réservés aux
**administrateurs de l'espace de travail** — le serveur l'applique. Un autre membre voit le tableau
des budgets des tracks qu'il lit ; ses commandes restent à leur place, **grisées**, et le bandeau de
l'écran dit pourquoi ([chapitre 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)). Afficher les budgets clôturés et déplier les occurrences lui
restent ouverts.

| Message | Ce qu'il signifie |
|---|---|
| « Un budget ouvert de ce track porte déjà ce nom… » | Choisissez un autre nom, ou clôturez l'autre budget |
| « Ce budget porte des occurrences : supprimez-les avant de le rendre non récurrent. » | Retirez ses occurrences d'abord ([chapitre 23.1](#les-occurrences-d-un-budget-recurrent)) |
| « Cette valeur a été refusée : vérifiez le nom et la devise. » | Le serveur a refusé la forme d'une valeur |
| « Seul un administrateur de cet espace de travail peut gérer les budgets. » | Le geste demande un droit que votre compte n'a pas |
| « Rien n'a été modifié… » | Vos droits sur ce budget ont changé depuis l'ouverture de l'écran, ou il a disparu |

### 23.1 Les occurrences d'un budget récurrent

![Un budget récurrent et le nombre de ses occurrences ouvertes](manuel/images/les-budgets-d-un-track/occurrences.jpg)

![Le bloc « Budgets » et sa colonne « Occurrences ouvertes »](manuel/images/les-budgets-d-un-track/colonne-occurrences.jpg)

![Les occurrences du budget « Publicité 2026 » : ouvertes et clôturées, avec leurs commandes](manuel/images/les-budgets-d-un-track/occurrences-du-budget.jpg)

![L'onglet « À saisir » de l'écran des coûts, où se renseignent les réels des occurrences](manuel/images/les-budgets-d-un-track/onglet-a-saisir.jpg)

**Où.** Sous un track déplié, dans le tableau « Budgets ». Un budget déclaré **récurrent** affiche
dans la colonne « Occurrences ouvertes » un nombre **cliquable** : il déplie la liste de ses
occurrences sous le tableau. Un budget non récurrent affiche une cellule vide, et n'offre pas ce
geste — il ne peut porter aucune occurrence.

**Pourquoi c'est nécessaire.** Un budget récurrent ne peut recevoir aucune ligne de coût tant qu'il
ne porte pas au moins une occurrence : le sélecteur de la fiche d'affaire ne le propose pas. Avant
cet écran, cocher « récurrent » produisait donc un budget inutilisable.

**Ce que la liste montre**, de la plus récente à la plus ancienne : le libellé, la période si elle
est renseignée, l'enveloppe si elle est décidée, et l'état — « Ouverte » ou « Clôturée ».

**Les occurrences clôturées ne sont pas masquées**, contrairement aux budgets. C'est voulu : les
factures arrivent souvent après la clôture, et l'onglet « À saisir » des écrans de coûts liste
précisément leurs lignes.

**Les cinq gestes**, tous réservés à un **administrateur de l'espace de travail** :

| Geste | Ce qu'il fait |
|---|---|
| Ouvrir une occurrence | Déclare une instance — « Janvier 2026 ». Le libellé est obligatoire ; la période et l'enveloppe ne le sont pas |
| Modifier | Change le libellé, la période et l'enveloppe. Reste offert sur une occurrence **clôturée** |
| Clôturer | La retire des choix proposés à une nouvelle ligne de coût. **Sans confirmation** : elle se rouvre d'un clic |
| Rouvrir | L'inverse, également sans confirmation |
| Retirer | La supprime. **Avec confirmation**, et refusé si des lignes de coût y sont rattachées |

**Aucune occurrence n'est engendrée automatiquement.** On crée « janvier », puis « février », à la
main. Un mois sans occurrence est une information — il ne s'est rien passé — qu'une génération
automatique détruirait en fabriquant une occurrence vide.

**Vider un champ facultatif l'efface réellement.** Une enveloppe posée par erreur se retire en
laissant le champ vide, de même que les deux bornes de période.

**Les périodes ne contraignent rien.** Elles servent à ordonner et à libeller : aucune ligne de coût
n'est refusée parce que sa date sortirait de la période, et rien n'exige que la fin suive le début.

**Deux libellés qui ne diffèrent que par la casse coexistent.** « Janvier 2026 » et « janvier 2026 »
sont deux occurrences distinctes ; seuls les espaces de début et de fin sont ignorés. C'est la même
règle que pour le nom d'un budget.

**Ce que vous pouvez lire sans pouvoir l'écrire.** La liste est visible à qui lit le budget. Si vous
n'êtes pas administrateur, vos gestes sont refusés par le serveur et l'écran vous le dit — il ne les
masque pas, parce que vos droits peuvent avoir changé depuis l'ouverture de la page.

| Message | Ce qu'il signifie |
|---|---|
| « Ce budget porte déjà une occurrence de ce libellé » | Choisissez un autre libellé |
| « Ce budget n'est pas récurrent » | Rendez-le récurrent avant d'y ouvrir une occurrence |
| « Cette occurrence porte des lignes de coût » | Clôturez-la plutôt que de la retirer : la dépense constatée n'est pas effacée |
| « Seul un administrateur… » | Le geste demande un droit que votre compte n'a pas |
| « Rien n'a été modifié » | Vos droits sur ce budget ont changé depuis l'ouverture de l'écran |

### 23.2 Ce qui n'est pas là, côté budgets

Ces absences sont voulues, et non des oublis :

- **aucune conversion de devise** : chaque budget compte dans sa propre devise, et les écrans de coûts
  rendent un histogramme par devise plutôt qu'un total qui mélangerait des euros et des francs ;
- **aucune occurrence engendrée automatiquement**, aucun calendrier ([chapitre 23.1](#les-occurrences-d-un-budget-recurrent)) ;
- **aucune alerte de dépassement** ni aucun envoi d'email : un dépassement se lit sur l'histogramme ;
- **aucun export comptable**, aucun import de factures.

## 24. Les coûts d'un track : ce qui était prévu, ce qui a été dépensé

**Où.** Ouvrez un track, puis l'entrée **« Coûts »** de la barre d'onglets, à droite des channels et
séparée d'eux par un filet. L'adresse est partageable et rechargeable.

![L'écran Coûts du track « Studio web » : le graphique prévu et réel par budget, le tableau, le coût du personnel](manuel/images/les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense/couts-du-track.jpg)

**L'entrée est là même si le track n'a aucun channel.** Un track porte ses budgets indépendamment de
ses channels ; ne pas encore avoir ouvert de channel n'empêche pas d'avoir engagé des dépenses.

**Ce que l'écran montre.** Pour chaque budget **ouvert** du track, deux barres côte à côte : le
**prévisionnel** — la somme des coûts estimés des lignes rattachées à ce budget — et le **réel** — la
somme des coûts réellement saisis. La barre du réel passe au rouge lorsqu'elle **dépasse** le
prévisionnel, et le tableau sous le graphique l'écrit aussi en toutes lettres : une couleur ne porte
jamais seule une information dans ce produit.

**Le tableau sous le graphique n'est pas un doublon.** C'est la version que lit un lecteur d'écran,
et celle qui reste juste si les couleurs ne passent pas — à l'impression, sur un projecteur, ou pour
qui les distingue mal. Il porte les mêmes chiffres, plus une colonne **« Sans réel »** qui compte les
lignes dont le coût réel n'a pas encore été saisi, budget par budget.

**Un budget récurrent apparaît ici en UNE seule paire de barres**, toutes ses occurrences confondues.
Le détail occurrence par occurrence appartient à l'écran du budget : **le nom d'un
budget est un lien** vers sa fiche ([§25](#le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne)).

**Un budget clôturé n'apparaît pas sur cet écran.** Il n'a pas disparu : ses lignes existent
toujours, et leur coût réel reste saisissable — clôturer une campagne n'empêche pas les factures
d'arriver ensuite. Il sort simplement de la comparaison des budgets en cours.

### 24.1 La phrase sous le graphique, et pourquoi elle compte

![La phrase sous le graphique : les lignes sans coût réel saisi, et leur prévisionnel](manuel/images/les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense/phrase.jpg)

Quand des coûts réels manquent, l'écran écrit sous le graphique :

> « 1 ligne(s) sans coût réel saisi, pour 100 € de prévisionnel. »

**Sans elle, un réel bas se lirait comme une économie alors qu'il n'est qu'une saisie en retard**,
et c'est la principale façon dont un tel écran pourrait mentir. Une ligne sans coût réel **ne compte
pas** dans la barre du réel : le produit ne confond jamais « pas encore su » et « rien dépensé ».

**Elle disparaît quand tous les réels sont saisis**, au lieu d'afficher « 0 ligne ». Un
avertissement affiché en permanence cesse d'être lu, et c'est quand il apparaît qu'il doit se
remarquer.

### 24.2 Plusieurs devises

Si le track porte des budgets dans plusieurs devises, l'écran rend **un graphique par devise**,
chacun avec son propre total. Il n'additionne jamais deux devises : aucune conversion et aucun taux
de change n'existent dans le produit, et un total unique n'aurait donc aucun sens. Si tout est dans
la même devise — le cas courant — vous ne voyez rien de cette mécanique.

### 24.3 Les états que vous pouvez rencontrer

![« Track introuvable », pour une adresse qui ne mène à aucun track](manuel/images/les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense/track-introuvable.jpg)

![Un track sans budget : « Aucun budget sur ce track »](manuel/images/les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense/aucun-budget.jpg)

![Un budget sans dépense : « Aucune dépense rattachée. »](manuel/images/les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense/aucune-depense.jpg)

| Ce que vous voyez | Ce que cela veut dire |
|---|---|
| « Aucun budget sur ce track » | Aucun budget **ouvert** que vous ayez le droit de lire. Un administrateur en crée depuis « Réglages ▸ Arborescence » |
| Deux barres à zéro et « Aucune dépense rattachée. » | Le budget existe, aucune affaire n'y a encore rattaché de ligne de coût |
| « Accès refusé » | Votre compte n'a pas le droit de lire ces budgets |
| « Track introuvable » | L'adresse ne désigne aucun track que vous puissiez lire |

**Ce que vous voyez est ce que vos droits vous consentent.** Un budget que vous n'avez pas le droit
de lire n'entre pas dans le total, et **l'écran ne vous signale aucun manque** : le signaler
reviendrait à vous apprendre l'existence de ce qu'il cache. Votre total peut donc être plus petit
que celui d'un collègue, et c'est le comportement voulu.

### 24.4 Ce que cet écran ne fait pas

![L'onglet « Coûts » d'un track](manuel/images/les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense/onglet-couts.jpg)

- **On n'y saisit rien.** Les lignes de coût d'une affaire se créent et se modifient depuis la fiche
  de l'affaire, section « Coûts ». Les budgets s'administrent depuis « Réglages ▸ Arborescence ».
- **Aucun filtre, aucun tri, aucune période.** L'écran rend les budgets ouverts du track dans l'ordre
  de leur administration.

### 24.5 Deux onglets, et le second est celui où l'on saisit

Cet écran porte **deux onglets** : « Vue d'ensemble » — le graphique décrit ci-dessus — et
**« À saisir »**, qui liste les lignes de ce track en attente de leur coût réel et permet de les
saisir à la suite. L'onglet « À saisir » porte un **compteur** : le nombre de lignes qu'il liste.

Le second onglet vit dans l'adresse (`?onglet=saisir`) : il est donc **partageable et
rechargeable**, comme le reste du produit. Tout est décrit au **[§27](#l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite)*.

Le **cumul de l'espace de travail** a son propre écran ([chapitre 26](#les-couts-de-tout-l-espace-de-travail-un-cumul-par-track)).

## 25. Le détail d'un budget : occurrence par occurrence, ligne par ligne

**Où.** Depuis l'écran de coûts d'un track ([§24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)), **cliquez sur le nom d'un budget** dans
le tableau sous le graphique. L'adresse est partageable et rechargeable ; elle désigne le budget par
son identifiant, et non par son nom — deux budgets peuvent porter le même nom dès que l'un est clos.

![Le détail du budget récurrent « Publicité 2026 » : ses lignes, filtrables par occurrence](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/detail.jpg)

![Le détail du budget récurrent « Publicité 2026 » : ses lignes, leur occurrence, leur estimé et leur réel](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/budget-recurrent.jpg)

**Ce que l'écran montre, de haut en bas :**

1. **La devise du budget et son enveloppe**, quand une enveloppe a été décidée. Si aucune ne l'a été,
   la ligne n'apparaît pas du tout : le produit ne confond jamais « rien n'a été décidé » et
   « l'enveloppe vaut zéro ».
2. **Un graphique à deux barres par occurrence** — le prévisionnel et le réel —, dans l'ordre des
   périodes. C'est ce que l'écran du track agrège en une seule paire. Un budget **non récurrent**
   n'en rend qu'une, nommée « Sans occurrence ».
3. **La liste de ses lignes de coût** : l'affaire, la nature de la dépense, le coût estimé, le coût
   réel et l'auteur de la saisie. Le titre de l'affaire est un lien vers sa fiche.

**Une occurrence qui n'a rien coûté garde ses deux barres, à zéro.** Qu'il ne se soit rien passé en
février est une information ; la faire disparaître ferait lire le budget comme s'il n'avait jamais
porté ce mois-là.

**Sous le libellé d'une occurrence, sa période.** Le libellé est libre — rien n'oblige
« Janvier 2026 » à couvrir janvier —, et la période dit ce que le libellé ne garantit pas. Elle est
purement descriptive : elle ne refuse aucune ligne de coût.

### 25.1 Filtrer par occurrence

![La liste « Filtrer par occurrence », réglée sur « Toutes les occurrences »](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/filtrer.jpg)

Dès que le budget porte des occurrences, un sélecteur **« Filtrer par occurrence »** apparaît
au-dessus de la liste. Il ne retient que **la liste** : le graphique reste celui du budget entier,
sans quoi vous perdriez la comparaison entre occurrences, qui est ce que cet écran sert à voir.

L'option **« Toutes les occurrences »** lève le filtre. Un budget non récurrent, ou un budget
récurrent qui ne porte encore aucune occurrence, n'affiche aucun sélecteur : il n'y aurait rien à
filtrer.

### 25.2 La colonne « Réel » laissée vide

Une ligne dont le coût réel n'a pas encore été saisi laisse sa cellule **vide** — pas un tiret, pas
« non renseigné », et surtout pas `0 €`. Le produit ne confond jamais « pas encore su » et « rien
dépensé » : un zéro affiché ferait passer une saisie en retard pour une économie. Le compte de ces
lignes est donné une seule fois, par la phrase sous le graphique.

### 25.3 Les états que vous pouvez rencontrer

![« Budget introuvable » et le lien « Revenir aux coûts du track »](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/budget-introuvable.jpg)

![La colonne « Auteur » d'une ligne de dépense](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/auteur.jpg)

![Le bandeau « Budget clôturé — ses lignes restent lisibles et leur coût réel saisissable. »](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/budget-cloture.jpg)

![Le détail d'un budget sans dépense : « Aucune dépense rattachée. »](manuel/images/le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne/aucune-depense.jpg)

| Ce que vous voyez | Ce que cela veut dire |
|---|---|
| « Budget clôturé — ses lignes restent lisibles et leur coût réel saisissable. » | Le budget a été clos. Il ne figure plus sur l'écran du track, mais son histoire reste entière et les factures qui arrivent après coup restent saisissables |
| « Aucune occurrence ouverte. » | Le budget est récurrent mais n'en porte aucune. Tant que c'est le cas, aucune dépense ne peut lui être rattachée |
| Deux barres à zéro et « Aucune dépense rattachée. » | Le budget existe, aucune affaire n'y a encore rattaché de ligne |
| « Aucune dépense sur cette occurrence. » | Le filtre est posé sur une occurrence qui ne porte aucune ligne — ce n'est pas la même chose qu'un budget vide |
| « Budget introuvable » | Ce budget n'existe pas, **ou** il ne vous est pas accessible, **ou** l'adresse est mal formée. Les trois se ressemblent **volontairement** : distinguer les cas vous apprendrait l'existence d'un budget que vous n'avez pas le droit de voir |
| « Auteur inconnu » dans la colonne « Auteur » | Le compte qui a saisi la ligne a été supprimé depuis. La ligne, elle, est intacte |

**Le bouton « Revenir aux coûts du track »** de l'écran « Budget introuvable » vous ramène là d'où
vous venez, et là où les autres budgets sont listés.

### 25.4 Ce que cet écran ne fait pas

- **On n'y saisit rien.** Les lignes de coût se créent et se modifient depuis la fiche de l'affaire,
  section « Coûts » ; les budgets et leurs occurrences s'administrent depuis
  « Réglages ▸ Arborescence ».
- **Aucun tri, aucune période, aucun export.** La liste rend les lignes de la plus ancienne à la
  plus récente.

## 26. Les coûts de tout l'espace de travail : un cumul par track

**Où.** Barre latérale ▸ **« Coûts »**, entre « Objectifs » et « Pilotage ». L'adresse de la page est partageable et
rechargeable.

![L'écran Coûts de tout l'espace : un graphique et un tableau par devise, un cumul par track](manuel/images/les-couts-de-tout-l-espace-de-travail-un-cumul-par-track/cumul.jpg)

![L'entrée « Coûts » de la barre latérale, entre « Objectifs » et « Pilotage »](manuel/images/les-couts-de-tout-l-espace-de-travail-un-cumul-par-track/barre-laterale.jpg)

**Qui.** Tout membre de l'espace de travail. Ce que l'écran montre dépend de ce que vous avez le
droit de lire — voir le [§26.3](#votre-total-est-le-votre-et-il-peut-differer-de-celui-d-un-collegue), qui est la partie la plus importante de cette page.

### 26.1 Ce que l'écran montre

**Un groupe de deux barres par track**, cumulant **tous ses budgets ouverts** : le **prévisionnel**
— la somme des coûts estimés — et le **réel** — la somme des coûts réellement saisis. La barre du
réel passe au rouge lorsqu'elle dépasse le prévisionnel, et la légende nomme les trois séries.

C'est la différence exacte avec l'écran de coûts d'un track ([§24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)) : là-bas, une paire de
barres désigne **un budget** ; ici, elle désigne **un track entier**. Un track qui porte trois
budgets ouverts en euros rend donc **une** seule paire de barres, dont les montants sont la somme
des trois.

**Sous le graphique, le même tableau que partout ailleurs** : une ligne par track, le prévisionnel,
le réel, le nombre de lignes en attente de leur coût réel, et un **total**. Ce tableau est la
version lisible du graphique : il reste juste si la couleur ne passe pas, et c'est lui que lit un
lecteur d'écran.

**Le nom d'un track est un lien** vers ses propres coûts, budget par budget ([§24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)). C'est le
chemin normal : on lit d'abord quels tracks dépensent, puis on ouvre celui qu'on veut détailler.

**Si vous êtes membre de plusieurs espaces**, l'écran cumule les tracks de tous, et le tableau écrit sous le nom de chaque
track celui de son espace. Le bouton **Espace**, au-dessus des graphiques, n'en garde que certains ; les totaux suivent
(« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)).

**Un budget clôturé n'entre dans aucun cumul.** Il ne disparaît pas pour autant : ses lignes restent
lisibles depuis sa propre fiche ([§25](#le-detail-d-un-budget-occurrence-par-occurrence-ligne-par-ligne)).

**Un track archivé ou mis à la corbeille ne figure pas sur cet écran** — comme il ne figure pas dans
la barre latérale. Si un budget y est resté ouvert, il se lit depuis l'écran de coûts de ce track,
dont l'adresse continue de répondre.

### 26.2 Les devises ne se mélangent jamais

![Le titre « Coûts en EUR »](manuel/images/les-couts-de-tout-l-espace-de-travail-un-cumul-par-track/couts-en-eur.jpg)

![Le titre « Coûts en CHF »](manuel/images/les-couts-de-tout-l-espace-de-travail-un-cumul-par-track/couts-en-chf.jpg)

Si les budgets que vous lisez sont libellés dans **plusieurs devises**, l'écran rend **un graphique
par devise**, chacun avec son **titre** — « Coûts en EUR », « Coûts en CHF » — et son propre total.
Additionner des francs et des euros ne voudrait rien dire, et les poser sur un même axe rendrait la
comparaison fausse à l'œil.

Si tout est libellé dans une seule devise — le cas courant —, vous ne voyez rien de cette mécanique :
un seul graphique, sans titre de devise.

### 26.3 Votre total est le vôtre, et il peut différer de celui d'un collègue

**C'est la règle la plus importante de cet écran.** Le cumul est calculé **à partir de ce que vos
droits vous laissent lire**, jamais à partir de tout ce qui existe. Un budget qui appartient à un
track qui vous est fermé :

- n'apparaît nulle part ;
- n'entre dans **aucun** total ;
- et **n'est signalé par rien**.

Deux collègues aux droits différents lisent donc deux nombres différents sur le même écran, au même
instant. Ce n'est pas une erreur de calcul : afficher un total « complet » vous apprendrait, par
simple soustraction, l'existence et le montant d'un budget que vous n'avez pas le droit de voir.

L'écran l'écrit sous les graphiques, pour que personne n'ait à le deviner :

> « Ce cumul ne porte que sur les budgets ouverts des tracks que vous pouvez lire. Un track archivé
> ou mis à la corbeille n'y figure pas ; ses budgets restent lisibles depuis son propre écran de
> coûts. »

Si un montant vous paraît manquer, la question à poser n'est donc pas « l'écran s'est-il trompé ? »
mais « ai-je le droit de lire ce track ? ».

### 26.4 Ce que l'écran écrit quand il n'y a rien à montrer

![Les coûts de tout l'espace vus par une lectrice : seuls les tracks qu'elle lit](manuel/images/les-couts-de-tout-l-espace-de-travail-un-cumul-par-track/lectrice.jpg)

![Un espace sans budget : « Aucun budget ouvert »](manuel/images/les-couts-de-tout-l-espace-de-travail-un-cumul-par-track/aucun-budget-ouvert.jpg)

| Ce que vous lisez | Ce que cela veut dire |
|---|---|
| « n ligne(s) sans coût réel saisi, pour m € de prévisionnel. » | Des dépenses ont été engagées sans que leur coût réel ait encore été saisi. La barre du réel est donc plus basse que la réalité |
| « Aucune dépense rattachée. » | Les tracks de cette devise ont bien un budget ouvert, mais aucune affaire n'y a encore rattaché la moindre ligne de coût |
| « Aucun budget ouvert » | Aucun des tracks que vous pouvez lire ne porte de budget ouvert — **ou** vous n'en lisez aucun. Les deux cas se ressemblent volontairement : les distinguer vous apprendrait l'existence de ce que l'écran cache |
| « Aucun espace de travail » | Votre session a expiré, ou votre compte n'appartient à aucun espace de travail. Reconnectez-vous |

### 26.5 Ce que cet écran ne fait pas

- **On n'y saisit rien.** Les lignes de coût se créent depuis la fiche d'une affaire, section
  « Coûts » ; les budgets s'administrent depuis « Réglages ▸ Arborescence ».
- **Aucun filtre, aucune période, aucun export, aucune conversion de devise.** L'écran rend les
  tracks dans l'ordre de la barre latérale.
- **Aucun total toutes devises confondues** — voir le [§26.2](#les-couts-de-tout-l-espace-de-travail-un-cumul-par-track).

### 26.6 Deux onglets, ici aussi

Cet écran porte les **mêmes deux onglets** que celui d'un track ([§24.5](#deux-onglets-et-le-second-est-celui-ou-l-on-saisit)) : « Vue
d'ensemble » et **« À saisir »**. La différence est la **portée** : ici, l'onglet liste les lignes
en attente de **tous les tracks que vous lisez**, et non celles d'un seul. Tout est décrit au
[§27](#l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite).

## 27. L'onglet « À saisir » : renseigner les coûts réels à la suite

**Où.** Sur l'écran de coûts d'un track ([§24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)) ou sur celui de l'espace de travail
([§26](#les-couts-de-tout-l-espace-de-travail-un-cumul-par-track)), l'onglet **« À saisir »**, à droite de « Vue d'ensemble ». L'adresse gagne
`?onglet=saisir` : elle se partage et se recharge, et le bouton « précédent » du navigateur revient
à l'onglet d'avant.

![L'onglet « À saisir » du track « Studio web » : les lignes de coût sans réel, de la plus ancienne à la plus récente](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/a-saisir.jpg)

**À quoi il sert.** Le graphique dit **combien** de coûts réels manquent ; il ne permettait pas de
les saisir. Il fallait ouvrir une affaire après l'autre. Cet onglet est la surface de **saisie en
série** : une ligne par coût en attente, un champ par ligne, et le clavier pour aller de l'une à
l'autre.

**Ce que la table liste.** Toutes les lignes de coût **non soldées** que vous avez le droit de
**lire**, dans la portée de l'écran, **de la plus ancienne à la plus récente** — celle qui attend
depuis le plus longtemps est celle qu'on oublie. Une ligne reçoit autant de coûts réels qu'il en
faut — une facture, puis une autre — et reste dans la table tant qu'on ne l'a pas **soldée**. Chaque
ligne porte son **ancienneté**, son **budget**, son **occurrence** le cas échéant, son **affaire** (le
titre est un lien vers la fiche), la **nature** de la dépense, son **coût estimé**, et ce qui est
**« Déjà saisi »** — la somme de ses réels. Sur l'écran de l'espace de travail, si vous êtes membre de plusieurs espaces,
la table rassemble les lignes de tous, et le nom de l'espace s'écrit sous le titre de chaque affaire ; l'onglet n'a pas
de bouton **Espace**.

**Les budgets clôturés y figurent, et c'est voulu :** c'est précisément après la clôture que les
factures arrivent. La ligne d'un budget clos porte une pastille **« clôturé »** — une indication
neutre, jamais une alerte : la clôture n'empêche pas de saisir le coût réel, elle empêche seulement
de **changer le rattachement** d'une ligne.

### 27.1 Saisir, au clavier

![Une ligne de l'onglet : le budget, l'occurrence, l'affaire, le prévisionnel, le champ « Un réel de plus » et « Soldé »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/une-ligne.jpg)

![Le champ du libellé d'un réel, avec son exemple « Facture n° 42 »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/libelle.jpg)

![Une ligne après la saisie d'un réel : la marque « Enregistré »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/enregistre.jpg)

- **Tapez le montant dans le champ « Un réel de plus », puis `Entrée`.** Le réel s'ajoute à la
  ligne immédiatement — il n'y a **aucun bouton d'enregistrement** —, « Déjà saisi » montre la
  nouvelle somme, le champ se vide pour le réel suivant, et le curseur passe au champ de la **ligne
  suivante**. C'est cela, saisir à la suite.
- **La date et le libellé** (« Facture n° 42 ») se règlent à la demande, par le crayon à côté du
  champ ; sans eux, le réel est daté du jour et sans libellé.
- **Cochez « Soldé »** quand toutes les factures d'une ligne sont arrivées : elle quitte la table au
  prochain chargement. Soldée sans aucun réel, elle vaut **zéro** — « finalement rien dépensé ».
- **`Échap`** annule la saisie en cours et laisse la ligne intacte : rien n'est envoyé.
- **La ligne enregistrée ne disparaît pas sous vos doigts.** Elle reste à sa place, sur un fond
  vert, marquée « Enregistré », **jusqu'au prochain chargement de l'onglet**. La retirer aussitôt
  ferait remonter les lignes suivantes pendant que vous tapez, et vous feriez écrire une valeur dans
  la mauvaise ligne.
- **Un champ laissé vide n'envoie rien.** Un `0` saisi est un réel comme un autre ; c'est « Soldé »
  qui fait sortir une ligne de l'attente. La règle est écrite sous la table, avec la consigne
  clavier.

### 27.2 Ce que vous ne pouvez pas modifier reste visible

![La phrase de l'onglet pour un membre qui ne peut rien y modifier](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/lecture-seule.jpg)

Une ligne que vous pouvez **lire** mais pas **écrire** est rendue comme les autres, avec son champ
**désactivé** et la phrase « Vous ne pouvez pas modifier cette affaire. » sous lui. Elle n'est
**jamais masquée** : une table qui cacherait des lignes se lirait comme complète alors qu'elle ne
l'est pas.

Si **aucune** des lignes que vous lisez n'est modifiable — le cas d'un compte en lecture seule —, la
table est rendue entière et le dit **en tête** : « Aucune de ces lignes ne peut être modifiée avec
vos droits : ce tableau est en lecture seule. »

Ce droit est demandé à la base, ligne par ligne, et jamais déduit de votre rôle : les droits fins
ouvrent l'écriture channel par channel, et un rôle ne dirait pas la vérité.

### 27.3 Ce que l'écran écrit quand quelque chose ne va pas

![Une saisie refusée : « Ce montant n'est pas un nombre. »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/pas-un-nombre.jpg)

![La marque « Enregistré »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/enregistre-la-marque.jpg)

![Un track dont aucune ligne n'attend de réel : « Tous les coûts réels sont saisis »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/tout-est-saisi.jpg)

| Ce que vous lisez sous le champ | Ce que cela veut dire |
|---|---|
| « Enregistrement… » | L'envoi est en cours |
| « Enregistré » | La base a retenu le réel — « Déjà saisi » montre **la somme qu'elle tient** |
| « Ce montant n'est pas un nombre. » | La saisie n'a pas été envoyée, et elle reste à l'écran pour être corrigée |
| « Aucune ligne n'a été enregistrée. […] rechargez l'onglet. » | Ni un succès ni une erreur : vos droits ont pu changer depuis l'ouverture de l'écran. Rien n'a été écrit |
| « Vous ne pouvez pas modifier cette affaire. » | La base a refusé l'écriture |
| « Tous les coûts réels sont saisis » | Il n'y a rien à saisir dans cette portée. C'est une bonne nouvelle, pas un écran en panne |

### 27.4 Le compteur de l'onglet

![Le compteur de l'onglet « À saisir »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/compteur.jpg)

Le badge porte le nombre de lignes **que la table liste** — les lignes non soldées que vous lisez,
budgets clôturés compris, y compris celles que vous ne pouvez pas modifier.

**Il peut différer du nombre écrit sous le graphique** de la vue d'ensemble (« n ligne(s) sans coût
réel saisi »), et ce n'est pas une erreur : le graphique **exclut les budgets clôturés** et compte
**par devise**, là où le badge est un nombre unique. Les deux chiffres ne comptent pas la même
chose.

**L'écran le dit lui-même, et vous n'avez donc rien à deviner.** Dès que le badge paraît, l'onglet
« Vue d'ensemble » écrit sous la barre d'onglets :

> « Le compteur de l'onglet "À saisir" porte sur tout cet écran, budgets clôturés compris et toutes
> devises confondues ; les mentions sous les histogrammes ne comptent que les budgets qu'ils
> montrent. »

Un exemple : un track porte des lignes non soldées sur un budget ouvert et sur un budget clôturé, dont une qui a déjà
reçu un réel ; le badge les compte toutes, quand la mention sous le graphique ne compte que la ligne sans réel du
budget ouvert.

C'est la même règle que celle du cumul du workspace ([§26.3](#votre-total-est-le-votre-et-il-peut-differer-de-celui-d-un-collegue)) : quand deux nombres d'un même
écran ne comptent pas la même chose, l'écran écrit lequel compte quoi.

### 27.5 Ce que cet onglet ne fait pas

![L'onglet « Coûts » d'un track](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/onglet-couts.jpg)

- **Il ne crée aucune ligne de coût** : une dépense se crée depuis la fiche de son affaire, section
  « Coûts ».
- **Il ajoute des réels et solde des lignes** — il ne modifie ni la nature, ni le budget, ni
  l'occurrence, ni le coût estimé.
- **Il ne corrige ni ne retire un réel déjà saisi** : cela se fait depuis la fiche de son affaire
  ([§27.6](#les-reels-d-une-ligne-dans-la-fiche-d-une-affaire)).
- **Aucun import de fichier, aucun rapprochement automatique avec une facture.**

### 27.6 Les réels d'une ligne, dans la fiche d'une affaire

![Le bloc Coûts d'une affaire, une ligne dépliée : ses réels, « Soldé », et « Ajouter le réel »](manuel/images/l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite/reels-d-une-ligne.jpg)

Dans la section « Coûts » d'une fiche, la colonne « Réel » d'une ligne est la **somme de ses réels**,
et le formulaire d'une ligne ne porte plus de réel : il en règle la nature, le budget, l'occurrence
et le coût estimé. La flèche au début des actions de la ligne **déplie ses réels**, sous la table :

- la liste des réels — date, libellé ou « Sans libellé », montant —, chacun **modifiable** (crayon)
  et **retirable** (corbeille, après confirmation) ;
- la saisie d'un réel de plus : montant, date (celle du jour par défaut), libellé facultatif, puis
  « Ajouter le réel » ;
- la case **« Soldé »**. Une ligne soldée porte la pastille « Soldé » ; ses réels ne se modifient
  plus, et l'écran le dit : « Ligne soldée — décochez « Soldé » pour la modifier. » Décocher la
  rouvre.

Un budget clôturé n'empêche rien de tout cela : on clôt une campagne, puis les factures arrivent.

## 28. Le temps passé et le coût du personnel

L'écran **« Temps »**, dans la barre latérale, a deux onglets : **« Saisie »**, où chacun note le temps qu'il a passé,
et **« Rapport mensuel »**, où ce temps est valorisé par le coût du personnel.

![L'écran Temps : la semaine en cours, une ligne par track, channel ou affaire](manuel/images/le-temps-passe-et-le-cout-du-personnel/temps.jpg)

### 28.1 Saisir sa semaine

![La semaine : les jours en colonnes, les quarts saisis, la case « En heures » de chaque jour](manuel/images/le-temps-passe-et-le-cout-du-personnel/semaine.jpg)

![Les boutons « Semaine précédente » et « Semaine suivante »](manuel/images/le-temps-passe-et-le-cout-du-personnel/cette-semaine.jpg)

![Le bouton « Cette semaine », qui ramène à la semaine en cours](manuel/images/le-temps-passe-et-le-cout-du-personnel/revenir-a-cette-semaine.jpg)

![La liste « Ajouter une affaire », sous la grille de la semaine](manuel/images/le-temps-passe-et-le-cout-du-personnel/ajouter-une-affaire.jpg)

![Le refus d'un quart de plus sur un jour déjà plein : « Cette valeur dépasserait la journée de 7 heures. »](manuel/images/le-temps-passe-et-le-cout-du-personnel/journee-trop-longue.jpg)

La matrice montre une semaine, du lundi au dimanche. Ses lignes sont les tracks que vous lisez, chacun suivi de ses
channels, et sous eux les affaires qui portent déjà du temps — celles de la semaine affichée et de la précédente sont
reprises d'office. Pour une autre affaire, tapez son titre dans **« Ajouter une affaire »** et choisissez-la : sa ligne
paraît sous son channel.

Chaque cellule se saisit au **quart de journée** : une journée compte **7 heures**, un quart vaut donc 1 h 45, et une
cellule va de 0 à 4. La valeur **s'enregistre seule** quand vous quittez la cellule ou appuyez sur `Entrée` — qui
descend à la ligne suivante ; les flèches vont de cellule en cellule, `Échap` rétablit la valeur enregistrée. Une
cellule vide vaut zéro, et vider une cellule retire ce temps.

Le pied de la matrice dit, jour par jour, où vous en êtes — « 3 / 4 quarts » ; une journée pleine est surlignée. **Une
journée ne dépasse jamais 7 heures** : une valeur qui la dépasserait est refusée, avec le message « Cette valeur
dépasserait la journée de 7 heures. »

« Semaine précédente », « Semaine suivante » et « Cette semaine » changent de semaine ; l'adresse de l'écran garde la
semaine affichée.

**Si vous êtes membre de plusieurs espaces**, la grille les couvre tous : les lignes sont rangées **par espace**, chaque
groupe s'ouvrant sur le nom de l'espace, dans l'ordre du menu des espaces. Chaque cellule s'enregistre dans **l'espace de sa
ligne** — le temps passé sur un track de Studio Lumen est saisi dans Studio Lumen. Le total de chaque jour, au pied de la
grille, compte **tous vos espaces** à la fois, et la limite de 7 heures aussi : une note sous la grille le rappelle. Cet écran
de saisie n'a pas de bouton **Espace** : masquer un espace laisserait ses heures dans des totaux qui ne les montreraient plus.

### 28.2 Saisir une journée en heures

Plus de quatre affaires dans la journée : cochez **« En heures »** sous le jour. Ses cellules se saisissent alors en
heures, au quart d'heure — « 1,5 » pour une heure et demie, « 0,25 » pour un quart d'heure —, toujours dans la limite de
7 heures. Tant qu'une valeur de ce jour ne tombe pas sur un quart, la case reste cochée, et l'écran le dit.

### 28.3 Saisir pour quelqu'un d'autre

![La liste « Saisir pour », réglée sur « Moi-même »](manuel/images/le-temps-passe-et-le-cout-du-personnel/saisir-pour.jpg)

Un administrateur dispose de **« Saisir pour »** : il choisit une personne, et un bandeau rappelle « Vous saisissez le
temps de… ». Le produit garde la trace de qui a saisi. Un membre ne saisit que son propre temps, et seulement sur ce
qu'il peut lire.

**Si vous êtes membre de plusieurs espaces**, la liste groupe les collègues **par espace que vous administrez**, chaque
groupe portant le nom de l'espace ; un espace que vous n'administrez pas n'y figure pas. Choisir un collègue **restreint la
grille à son espace** : la saisie s'écrit dans cet espace, et la recherche d'affaire n'y propose que les affaires de cet
espace. Revenir à votre propre nom rend la grille de tous vos espaces. La limite de 7 heures porte sur la journée entière de la
personne, tous espaces confondus : si elle est atteinte par du temps saisi dans un autre espace, le refus le dit sans
préciser ni les heures ni l'espace.

### 28.4 Le rapport mensuel

![Le rapport mensuel : le mois, la personne, le temps et le coût par track](manuel/images/le-temps-passe-et-le-cout-du-personnel/rapport-mensuel.jpg)

![Le rapport mensuel de « Toute l'équipe »](manuel/images/le-temps-passe-et-le-cout-du-personnel/toute-l-equipe.jpg)

Le rapport s'ouvre sur le mois en cours. **« Mois précédent »** et **« Mois suivant »** changent de mois, et **« Ce
mois-ci »** y ramène. Le mois choisi reste dans l'adresse de l'écran : un rechargement ou un lien partagé le
conservent. Le rapport liste chaque track, channel et affaire où du temps a été passé, avec ce temps et son
coût. Le coût est celui de la personne **le jour où le temps a été passé** : une augmentation ne change pas le coût des
semaines d'avant. Les montants restent séparés par devise. Le temps d'une personne qui n'a pas encore de coût est
compté, et dit **« non valorisé »** — jamais zéro.

Un membre ne voit que **son** temps et **son** coût. Un administrateur choisit une personne, ou **« Toute l’équipe »**,
qui rend une section par personne.

**Si vous êtes membre de plusieurs espaces**, le rapport rassemble le temps passé dans tous, et une dernière colonne,
**Espace**, dit celui de chaque track, channel ou affaire. Le bouton **Espace**, après le choix de la personne, n'en garde
que certains : les lignes et le total ne comptent plus que ces espaces. Si le mois n'a du temps que dans d'autres espaces,
le rapport le dit, et propose d'afficher tous les espaces. Le choix de la personne offre les membres de **tous les espaces
que vous administrez**, sans doublon, puis **Toute l'équipe** ; un espace que vous n'administrez pas n'y figure pas.

![Une saisie sur une affaire rattachée à deux channels : la ligne de chacun, marquée « partagée », et le total qui la compte une fois](manuel/images/le-temps-passe-et-le-cout-du-personnel/rapport-partage.jpg)

**Une affaire rattachée à plusieurs channels** apparaît sous **chacun** des channels que vous lisez, avec le même
temps et le même coût : chaque ligne nomme son track et son channel, et porte la marque **« partagée »**. Le temps n'est pas compté deux fois : le total ne
le compte qu'une fois, et une phrase sous le tableau le rappelle. Le coût du personnel d'un track
([section 28.6](#le-cout-du-personnel-a-cote-des-couts)) fait de même quand l'affaire est rattachée à deux de ses
channels.

### 28.5 Régler le coût du personnel

![Réglages ▸ Coût du personnel : le coût d'un quart de journée de chaque personne, ses versions](manuel/images/le-temps-passe-et-le-cout-du-personnel/cout-du-personnel.jpg)

![Une nouvelle version du coût du personnel : « Coût par quart » et « Enregistrer la version »](manuel/images/le-temps-passe-et-le-cout-du-personnel/nouvelle-version.jpg)

![« Calculer depuis le coût mensuel » : le calcul du coût par quart, et « Utiliser ce coût »](manuel/images/le-temps-passe-et-le-cout-du-personnel/calcul.jpg)

![Le champ « Coût par quart » et le bouton « Calculer depuis le coût mensuel »](manuel/images/le-temps-passe-et-le-cout-du-personnel/calculer.jpg)

Dans **Réglages ▸ « Coût du personnel »**, réservé aux administrateurs — pour les autres, l'entrée des
réglages est un texte grisé ([section 3.11](#les-commandes-grisees-ce-que-votre-role-vous-laisse-faire)) —, chaque personne a sa carte : son coût en
vigueur, sa prochaine version s'il y en a une. **« Nouvelle version »** fixe un coût par quart, une devise et une date
d'effet : augmenter quelqu'un, c'est créer une version, qui vaut à partir de sa date. Une version ne se modifie jamais ;
une date d'effet n'est jamais passée, sauf pour la toute première version d'une personne, qui peut valoriser du temps
déjà saisi. **« Historique »** liste les versions ; une version **programmée** peut encore être retirée, une version
en vigueur jamais.

**Calculer le coût par quart.** Dans le formulaire « Nouvelle version », **« Calculer depuis le coût mensuel »** ouvre un
petit calcul. Saisissez le salaire brut mensuel, les charges sociales en pourcentage du brut,
les frais de gestion et les avantages par mois, et le nombre de jours travaillés par an — 218 par défaut, le forfait
jours ; un salarié qui n’est pas au forfait en travaille plutôt 228 environ (365 jours, moins les week-ends, 25 jours de congés et les
fériés). Le calcul affiche, à mesure que vous tapez, le coût mensuel complet et le coût par quart :

> coût mensuel complet = brut × (1 + charges) + frais + avantages ;
> coût par quart = coût mensuel complet × 12 ÷ (jours × 4).

Par exemple, 3 000 € de brut, 42 % de charges, 150 € de frais et 100 € d'avantages font 4 510 € par mois, soit
62,06 € par quart sur 218 jours. **« Utiliser ce coût »** recopie le résultat dans « Coût par quart » ; rien n'est
enregistré tant que vous n'avez pas cliqué **« Enregistrer la version »**, et seul le coût par quart l'est — le salaire
et les charges ne sont conservés nulle part.

### 28.6 Le coût du personnel à côté des coûts

![Le bloc « Coût du personnel » sous les coûts d'un track](manuel/images/le-temps-passe-et-le-cout-du-personnel/personnel-du-track.jpg)

![Le bloc « Temps passé » d'une affaire : « Le temps de toute l'équipe », puis votre semaine](manuel/images/le-temps-passe-et-le-cout-du-personnel/temps-de-l-affaire.jpg)

Sur l'écran de coûts d'un track ([chapitre 24](#les-couts-d-un-track-ce-qui-etait-prevu-ce-qui-a-ete-depense)), sous l'histogramme, **« Coût du personnel »** donne le temps et
son coût du mois choisi, channel par channel. Le mois se choisit comme dans le rapport mensuel, par « Mois précédent »,
« Mois suivant » et « Ce mois-ci », et il reste dans l'adresse de l'écran. Dans la fiche d'une affaire, **« Temps passé »** donne le temps passé
depuis le premier jour et son coût. Ces chiffres ne se mêlent ni aux budgets ni aux lignes de coût. Ils disent leur
portée : « Votre temps » pour un membre, « Le temps de toute l’équipe » pour un administrateur.

### 28.7 Saisir son temps depuis la fiche d'une affaire

![Le bloc Temps passé d'une affaire : le temps de l'équipe, son coût, et votre semaine](manuel/images/le-temps-passe-et-le-cout-du-personnel/temps-dans-la-fiche.jpg)

![Le bouton « Cette semaine » du bloc de la fiche](manuel/images/le-temps-passe-et-le-cout-du-personnel/cette-semaine-dans-la-fiche.jpg)

Sous le résumé « Temps passé », **« Votre semaine »** montre la ligne de l'affaire, du lundi au
dimanche : les mêmes cases que l'écran « Temps », au quart de journée ou, en cochant la case sous un jour, au quart
d'heure. Une case s'enregistre seule ; `Entrée` passe au jour suivant. Taper une nouvelle valeur **remplace** celle du jour ; vider
la case retire ce temps. Sous la bande, le total de la semaine sur l'affaire.

Le total sous chaque jour compte **tout** votre temps de la journée, sur toutes les cibles : c'est lui qui ne dépasse
pas 7 heures. « Semaine précédente », « Semaine suivante » et « Cette semaine » changent de semaine ;
**« Ouvrir dans Temps »** ouvre la matrice sur la même semaine, pour le reste de votre journée.

Chacun n'y saisit que **son** temps — un administrateur aussi : pour saisir le temps de quelqu'un d'autre, passez par
« Saisir pour », sur l'écran « Temps ». Une lectrice saisit son temps sur une affaire qu'elle lit, même si elle ne peut
pas modifier l'affaire.

### 28.8 Ce qui n'est pas offert

Aucune validation ni clôture d'un mois, aucun calendrier de congés ou de jours fériés, aucune facturation au temps
passé, aucune conversion de devise, aucun export.

## 29. Les recettes d'une affaire et sa rentabilité

Une affaire porte ce qu'elle doit rapporter et ce qu'elle a rapporté, comme elle porte ce qu'elle coûte. Le rapport
de rentabilité rapproche les trois : recettes, coûts et coût du personnel.

### 29.1 Saisir les recettes dans la fiche

![Le bloc Recettes d'une affaire : les lots, leur prévu et leur réel, « Nouvelle ligne de recette »](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/recettes.jpg)

![Une ligne de recette dépliée : ses réels, la case « Soldé »](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/reel-d-une-recette.jpg)

![Le titre du bloc « Coûts » de la fiche](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/couts-de-l-affaire.jpg)

Dans la fiche d'une affaire, le bloc **« Recettes »** vient avant « Coûts ». **« Nouvelle ligne de recette »** ajoute une
ligne : sa nature — « Acompte », « Solde », « Lot 1 » — et sa recette prévue. Les montants sont dans la devise de
l'affaire, rappelée dans l'en-tête des colonnes.

Chaque ligne se déplie : on y ajoute une **recette réelle** par facture ou par encaissement — un montant, une date
(celle du jour par défaut) et un libellé facultatif. La colonne « Réel » est leur somme ; tant qu'aucune n'est saisie,
elle montre un tiret : la recette réelle est **inconnue**, pas nulle. Quand tout est encaissé, cochez **« Soldé »** :
la ligne ne reçoit plus de recette réelle, et une ligne soldée sans recette réelle vaut zéro. Décocher la rouvre.

Il faut pouvoir modifier l'affaire pour saisir ses recettes. Tant qu'une affaire porte des lignes de recette, sa devise
ne change plus.

### 29.2 La rentabilité d'une affaire

![Le bloc Rentabilité d'une affaire : recettes, coûts, personnel et marge, prévus et réels](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/rentabilite-de-l-affaire.jpg)

![Le titre du bloc « Temps passé » de la fiche](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/temps-passe.jpg)

![Une ligne de l'écran Rentabilité, vue « Prévu » : une affaire en deux devises, une balance CHF et une balance EUR](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/plusieurs-devises.jpg)

Pour un administrateur de l'espace, le bloc **« Rentabilité »** suit « Temps passé » : recettes, coûts, coût du
personnel et marge, en **prévu** et en **réel**, et le taux de marge réelle. La marge est **recettes − coûts −
personnel**. Une marge négative est écrite avec son signe, sur fond rouge. La mention **« partielle »** dit qu'il manque
encore quelque chose — une recette ou un coût sans réel, du temps sans coût défini ; survolez-la pour savoir quoi.

La marge prévue soustrait le temps **déjà passé** : le CRM ne prévoit pas le temps.

Chaque montant est suivi de sa devise. Une affaire dont les montants sont dans **plusieurs devises** — facturée en CHF,
avec un coût payé en EUR, par exemple — a **une marge par devise**, l'une sous l'autre dans la même case : ce qu'elle
rapporte en CHF, ce qu'elle coûte en EUR. Le CRM ne convertit pas les devises et ne les additionne jamais : lisez les
deux balances ensemble. Son **taux de marge n'est pas affiché**, puisqu'il comparerait des montants de devises
différentes.

### 29.3 L'écran « Rentabilité »

![L'écran Rentabilité : un seul tableau, par track, channel et affaire, chaque montant suivi de sa devise](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/tableau.jpg)

![L'entrée « Rentabilité » de la barre latérale, après « Pilotage »](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/barre-laterale.jpg)

![L'écran Rentabilité ouvert par une lectrice : « Réservé aux administrateurs »](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/reserve-aux-administrateurs.jpg)

Barre latérale ▸ **« Rentabilité »**, après « Pilotage ». L'onglet **« Vue d'ensemble »** rend un seul tableau :
chaque track, ses channels et leurs affaires, avec un sous-total à chaque niveau et le total. Quand plusieurs devises
sont en jeu, chaque case donne **une valeur par devise**, l'une sous l'autre : le total montre ainsi une **balance
EUR** et une **balance CHF**, jamais leur somme. Un sous-total qui contient une affaire en plusieurs devises n'affiche
pas de taux de marge. Les filtres :

- **« Du »** et **« Au »** retiennent les recettes réelles, les coûts réels et le temps par leur date ; les montants
  prévus portent toujours sur toute l'affaire ;
- **« État »** : toutes les affaires, les gagnées, les en cours ou les perdues ;
- **« Réel »** et **« Prévu »** changent de vue ;
- le bouton **Espace**, si vous êtes membre de plusieurs espaces, n'en garde que certains (« Changer d'espace »,
  [chapitre 3](#naviguer-barre-laterale-onglets-etats)) ; chaque ligne de track nomme alors son espace après son nom,
  par exemple « Studio web · P2Enjoy SAS ».

![Une affaire rattachée à deux channels : sa ligne sous chacun, marquée « partagée », et le sous-total du track qui la compte une fois](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/affaire-partagee.jpg)

**Une affaire rattachée à plusieurs channels** apparaît sous **chacun**, avec l'état et le montant de ce rattachement ;
sa ligne porte la marque **« partagée »** dans la colonne de l'état. Ses recettes, ses coûts et son personnel sont
rappelés sur chaque ligne, mais ne comptent qu'une fois dans le sous-total d'un track qui la porte deux fois et dans le
total ; une phrase sous le tableau le rappelle. Le filtre **« État »** retient chaque rattachement selon son propre état.

Seuls les **administrateurs** de l'espace lisent ce rapport : il soustrait le coût du temps de toute l'équipe, que
seuls eux peuvent lire. Un autre membre lit « Réservé aux administrateurs » et un lien vers l'onglet « À saisir ».

### 29.4 L'onglet « À saisir »

![Les colonnes « Une recette de plus » et « Soldé » de l'onglet « À saisir » de la rentabilité](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/colonnes.jpg)

![L'onglet « À saisir » de l'écran Rentabilité](manuel/images/les-recettes-d-une-affaire-et-sa-rentabilite/onglet-a-saisir.jpg)

Il liste les lignes de recette **non soldées**, de la plus ancienne à la plus récente, pour tout membre ; si vous êtes
membre de plusieurs espaces, celles de tous, le nom de l'espace sous le titre de chaque affaire. Tapez un montant
dans **« Une recette de plus »** : `Entrée` l'enregistre, à la date du jour, et passe à la ligne suivante. Saisir 0
enregistre une recette nulle ; laisser le champ vide ne change rien. Cochez « Soldé » quand la ligne est encaissée. Une
ligne que vous ne pouvez pas modifier reste visible, son champ éteint, avec le motif.

### 29.5 Ce qui n'est pas offert

Aucune facturation ni relance d'impayé, aucune conversion de devise, aucune prévision du temps, aucune répartition d'une
recette entre plusieurs affaires, aucun export.

## 30. L'entonnoir de conversion : où se tiennent vos affaires

**Où.** Barre latérale ▸ **« Pilotage »**, entre « Coûts » et « Rentabilité ». L'adresse de la page est partageable et
rechargeable.

![L'écran Pilotage : la portée, le prévisionnel pondéré et le taux de conversion, puis un entonnoir par devise](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/pilotage.jpg)

![L'entrée « Pilotage » de la barre latérale, entre « Coûts » et « Rentabilité »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/barre-laterale.jpg)

**Qui.** Tout membre de l'espace de travail. Ce que l'écran montre dépend de ce que vous avez le
droit de lire — voir le [§30.5](#vos-nombres-sont-les-votres-et-ils-peuvent-differer-de-ceux-d-un-collegue), qui est la partie la plus importante de cette page.

### 30.1 Choisir la portée : tout l'espace, un track, un channel

![La liste « Portée », réglée sur « Studio web — tout le track »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/portee.jpg)

![Un channel sans affaire : « Aucune affaire active dans cette portée », la portée restant choisie](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/portee-sans-affaire.jpg)

En **tête** de l'écran, au-dessus des deux nombres, un champ **« Portée »** choisit ce que tout le
reste de la page mesure : **tout l'espace de travail** — le défaut —, **un track entier**, ou **un
channel**. Les options sont groupées par track, et chacune nomme son track : « Studio web — tout le
track », « Studio web — Refonte de site ». Vous ne voyez que les tracks et les channels que vous
avez le droit de lire.

**Si vous êtes membre de plusieurs espaces**, l'écran les rassemble. Le bouton **Espace**, en tête, n'en garde que certains
(« Changer d'espace », [chapitre 3](#naviguer-barre-laterale-onglets-etats)). Les deux nombres de tête — le prévisionnel
pondéré par devise et le taux de conversion — portent sur **tous les espaces affichés** : ils ne reposent que sur le genre des
étapes (ouvert, gagné, perdu), le même dans chaque espace, et ne mélangent jamais deux devises. Suit **une section par
espace**, titrée de son nom : chacun a son propre catalogue d'étapes, ses entonnoirs par devise dans l'ordre de ce catalogue,
et ses étapes sans affaire. La **portée** — un track, un channel — appartient à un espace : le champ ne paraît que lorsque le
bouton **Espace** n'en garde qu'un seul, avec les tracks et les channels de cet espace ; la choisir garde le filtre dans
l'adresse. Pour une personne d'un seul espace, rien de cela ne paraît.

**Changer de portée ne recharge rien.** Les nombres se replient instantanément : l'écran a lu une
seule fois, et la portée ne fait que choisir ce qu'il additionne. Les **deux nombres** du [chapitre 31](#le-previsionnel-pondere-et-le-taux-de-conversion)
et les **mentions** suivent la portée, comme les tableaux — un prévisionnel de tout l'espace
au-dessus d'un entonnoir d'un seul channel dirait le contraire de ce qu'il montre.

**L'adresse porte votre choix, et se partage** : recharger la page, la mettre en favori ou en envoyer le lien garde la
portée. Pour un channel, l'adresse nomme aussi son track, parce que le nom court d'un channel n'est unique qu'à
l'intérieur de son track.

**Une adresse que l'écran ne sait pas résoudre ne provoque aucune erreur.** Un track que vous ne
lisez pas, un nom mal recopié, un channel nommé sous un track qui ne le porte pas : l'écran retombe
sur la portée la plus large qu'il a comprise — le track, ou tout l'espace de travail — et **le champ
« Portée » affiche alors la portée réellement appliquée**. Rien ne vous dit si le nom que vous aviez
tapé existe ailleurs : ce serait vous renseigner sur ce que vos droits ferment.

**Une portée sans affaire garde son champ.** Si le track ou le channel choisi ne porte aucune
affaire active lisible, l'écran l'écrit — « Aucune affaire active dans cette portée » — **sans**
retirer le champ, pour que vous puissiez en choisir une autre sans repasser par l'adresse.

**Un track sans channel n'est pas proposé**, et un channel **archivé** ou **à la corbeille** non
plus : il n'y a rien d'actif à y mesurer.

### 30.2 Ce que l'écran montre

![L'entonnoir en EUR : une ligne par étape, son genre, ses affaires, leur montant et leur pondéré](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/entonnoir.jpg)

![La phrase qui nomme les étapes sans affaire active](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/etapes-sans-affaire.jpg)

Un **tableau par devise**, une **ligne par étape** de vos workflows, dans **l'ordre du catalogue** —
celui-là même que suivent les colonnes de vos boards. Chaque ligne porte :

| Colonne | Ce qu'elle dit |
|---|---|
| **Étape** | Le nom du nœud, tel que le catalogue le porte — jamais le nom qu'un workflow lui a donné localement. C'est ce qui permet de comparer deux workflows sur la même ligne |
| **Genre** | « Ouvert », « Gagné » ou « Perdu ». C'est lui, et lui seul, qui dit pourquoi une étape entre ou n'entre pas dans le prévisionnel du [§31](#le-previsionnel-pondere-et-le-taux-de-conversion) |
| **Affaires** | Combien d'affaires actives se tiennent à cette étape |
| **Montant (…)** | La somme de leurs montants, dans la devise que l'en-tête nomme |
| **Pondéré (…)** | La même somme, chaque affaire multipliée par sa **probabilité** ([§30.4](#la-probabilite-d-une-affaire-trois-niveaux-et-le-plus-precis-gagne)) |

**L'ordre ne se change pas, et aucune colonne ne se trie.** Un entonnoir est un **chemin** : le
reclasser par montant en ferait un palmarès, où « Perdu » remonterait au-dessus de « Prospection ».

**Une étape où aucune affaire ne se tient n'a pas de ligne — elle est NOMMÉE sous les tableaux.**
Elle n'est jamais rendue « à zéro » : un zéro affirmerait une mesure que l'écran n'a pas faite, et il
faudrait de surcroît le poser dans une devise qu'aucune affaire n'y porte. L'écran écrit donc, sous
les tableaux et dans l'ordre du catalogue : « Aucune affaire active aux étapes Signature et Perdu. »

C'est la lecture la plus utile de cet écran sous une portée restreinte : elle dit **de quelles
étapes** un track ou un channel est absent — où est le trou du chemin. Une étape **archivée** n'y
figure pas : elle n'est plus une étape du chemin, et la nommer « sans affaire » inviterait à y en
mettre une.

### 30.3 Quelles affaires y entrent, et lesquelles n'y entrent pas

![La colonne « Genre » : « Ouvert », « Gagné » pour Livré, « Perdu »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/genre.jpg)

**Y entrent** toutes vos affaires **actives** — celles qui ne sont ni archivées, ni à la corbeille.
Cela comprend :

- les affaires **gagnées** et **perdues**, qui ont leur propre ligne, marquée par la colonne
  « Genre » ;
- les affaires **en sommeil**. Mettre une affaire en sommeil dit « ne me réveille pas à son sujet »,
  jamais « cette affaire n'est plus au portefeuille » : la retirer ferait **disparaître un montant**
  d'un total du seul fait qu'on a demandé le silence.

**N'y entrent pas** les affaires **archivées** et celles qui sont **à la corbeille**. Une affaire
gagnée puis archivée ne compte donc ni dans l'entonnoir, ni dans le taux de conversion du
[§31.2](#le-taux-de-conversion-des-affaires-decidees).

### 30.4 La probabilité d'une affaire : trois niveaux, et le plus précis gagne

![Les colonnes « Affaires », « Montant » et « Pondéré »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/affaires-et-montants.jpg)

Le montant **pondéré** est le montant de l'affaire multiplié par sa probabilité. Cette probabilité
se résout à trois niveaux, du plus précis au plus général :

1. **la probabilité de l'affaire elle-même**, saisie sur sa fiche ;
2. sinon, **la probabilité de l'étape** du workflow, saisie dans l'éditeur de workflows ([§18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire)) ;
3. sinon, **la probabilité par défaut du nœud**, saisie au catalogue ([§19](#le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows)).

**Une probabilité absente n'est jamais remplacée par un défaut.** Si aucun des trois niveaux n'est
renseigné, la probabilité est **inconnue** : l'affaire est comptée dans la colonne « Affaires »,
elle est comptée dans la mention « n affaire(s) sans probabilité renseignée », et elle ne contribue
**pas** au montant pondéré. Écrire zéro à sa place transformerait « personne n'a dit ce que vaut
cette affaire » en « cette affaire ne vaut rien ».

**Un montant absent suit la même règle** : l'affaire est comptée, elle est signalée par la mention
« n affaire(s) sans montant renseigné », et elle ne contribue ni au montant ni au pondéré.

Ces deux mentions sont rendues **sous les tableaux**, et seulement lorsqu'elles ont un objet. Sans
elles, un prévisionnel bas se lirait comme un portefeuille **pauvre** au lieu d'un portefeuille
**mal renseigné**.

### 30.5 Vos nombres sont les vôtres, et ils peuvent différer de ceux d'un collègue

![La phrase sous les tableaux, pour tout l'espace de travail](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/portee-de-tout-l-espace.jpg)

![La même phrase, qui nomme le track choisi](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/portee-d-un-track.jpg)

**C'est la règle la plus importante de cet écran**, et c'est exactement celle du cumul des coûts
([§26.3](#votre-total-est-le-votre-et-il-peut-differer-de-celui-d-un-collegue)). L'entonnoir est calculé **à partir de ce que vos droits vous laissent lire**, jamais
à partir de tout ce qui existe. Une affaire d'un channel qui vous est fermé :

- n'apparaît dans aucune ligne ;
- n'entre dans **aucun** total ;
- et **n'est signalée par rien**.

Deux collègues aux droits différents lisent donc deux nombres différents sur le même écran, au même
instant. Ce n'est pas une erreur de calcul : afficher un total « complet » vous apprendrait, par
simple soustraction, l'existence et le montant d'une affaire que vous n'avez pas le droit de voir.

L'écran l'écrit sous les tableaux, pour que personne n'ait à le deviner — et la phrase **nomme la
portée courante** :

> « Ces nombres portent sur toutes les affaires actives que vous pouvez lire, tous tracks et tous
> channels confondus. Un collègue dont les droits diffèrent des vôtres lit d'autres totaux sur les
> mêmes données. »

> « Ces nombres portent sur les affaires actives du track « Studio web » que vous pouvez lire. […] »

**Le sélecteur de portée n'ouvre aucun droit.** Choisir un channel, ou l'écrire dans l'adresse, ne
montre rien de plus que ce que vos droits consentent déjà : la restriction s'applique **après** vos
droits, jamais à leur place.

### 30.6 Les devises ne se mélangent jamais

![Deux tableaux, « Entonnoir en CHF » et « Entonnoir en EUR »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/deux-devises.jpg)

Si vos affaires sont libellées dans **plusieurs devises**, l'écran rend **un tableau par devise**,
chacun avec son **titre** — « Entonnoir en EUR », « Entonnoir en CHF ». Si tout est libellé dans une
seule devise — le cas courant —, vous ne voyez pas ce titre ; les en-têtes des deux colonnes de
montant nomment la devise dans tous les cas.

Aucun total « toutes devises confondues » n'est affiché : additionner des francs et des euros
demanderait un taux de change que le produit ne connaît pas, et le nombre obtenu se lirait pourtant
comme un chiffre d'affaires.

### 30.7 Ce que l'écran écrit quand il n'y a rien à montrer

![« Aucune affaire active », dans un espace où rien n'est lisible](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/aucune-affaire-active.jpg)

![« Lecture refusée »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/lecture-refusee.jpg)

![« L'entonnoir n'a pas pu être lu », et le bouton « Réessayer »](manuel/images/l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires/lecture-impossible.jpg)

| Ce que vous lisez | Ce que cela veut dire |
|---|---|
| « Aucune affaire active » | Aucune affaire active ne vous est lisible — **ou** il n'en existe aucune. Les deux cas se ressemblent volontairement : les distinguer vous apprendrait l'existence de ce que l'écran cache |
| « Lecture refusée » | Votre session ne permet pas de lire l'entonnoir. Reconnectez-vous, puis revenez sur cet écran |
| « L'entonnoir n'a pas pu être lu » | La lecture a échoué. Le bouton « Réessayer » relance réellement la requête |
| « Aucun espace de travail » | Votre session a expiré, ou votre compte n'appartient à aucun espace de travail |

### 30.8 Ce que cet écran ne fait pas

- **On n'y saisit rien**, et aucune ligne n'est cliquable. Les probabilités se saisissent au
  catalogue ([§19](#le-catalogue-de-noeuds-le-vocabulaire-de-vos-workflows)), dans l'éditeur de workflows ([§18](#composer-un-workflow-ses-etapes-ses-transitions-et-son-formulaire)) et sur la fiche d'une affaire ([§9](#l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre)).
- **Aucun score de santé** : l'entonnoir compte des affaires, il ne les note pas. Les deux scores d'une affaire se
  lisent sur sa carte du tableau et sur sa fiche ([section 9.1](#ce-qu-une-affaire-porte)).
- **Aucune lecture d'historique.** L'entonnoir est un **instantané** de l'état courant, jamais une
  analyse par période : il dit où vos affaires se tiennent **aujourd'hui**, pas ce qu'elles sont
  devenues depuis janvier.
- **Aucun export, aucune période, aucune conversion de devise.**

## 31. Le prévisionnel pondéré et le taux de conversion

**Où.** En **tête** de l'écran « Pilotage » ([§30](#l-entonnoir-de-conversion-ou-se-tiennent-vos-affaires)), au-dessus des tableaux : deux nombres, et
c'est la lecture que la plupart des visites viennent chercher.

![L'écran Pilotage : le prévisionnel pondéré et le taux de conversion au-dessus des entonnoirs](manuel/images/le-previsionnel-pondere-et-le-taux-de-conversion/pilotage.jpg)

### 31.1 Le prévisionnel pondéré

![Le prévisionnel pondéré, une valeur par devise](manuel/images/le-previsionnel-pondere-et-le-taux-de-conversion/pondere.jpg)

![La colonne « Genre » de l'entonnoir : « Livré » est « Gagné »](manuel/images/le-previsionnel-pondere-et-le-taux-de-conversion/genre.jpg)

![« Aucune affaire ouverte à ce jour. », dans une portée dont les affaires sont toutes décidées](manuel/images/le-previsionnel-pondere-et-le-taux-de-conversion/aucune-affaire-ouverte.jpg)

C'est la somme des montants de vos affaires **ouvertes**, chacune multipliée par sa probabilité
([§30.4](#la-probabilite-d-une-affaire-trois-niveaux-et-le-plus-precis-gagne)), **par devise**.

**Les étapes terminales en sont exclues**, et les deux motifs sont distincts : une affaire **gagnée**
n'est plus une prévision, et une affaire **perdue** vaut zéro — l'inclure ne changerait aucun total
tout en laissant croire qu'elle compte. C'est pourquoi la colonne « Genre » de l'entonnoir n'est pas
décorative : elle vous dit quelles lignes du tableau alimentent ce nombre.

**Une devise dont toutes les affaires sont closes n'apparaît pas.** « CHF : 0,00 » se lirait comme
une prévision nulle au lieu d'une absence de prévision.

**S'il n'y a aucune affaire ouverte**, l'écran écrit « Aucune affaire ouverte à ce jour. » plutôt
qu'un zéro.

### 31.2 Le taux de conversion des affaires décidées

![Le taux de conversion des affaires décidées : « 7 gagnées sur 8 décidées »](manuel/images/le-previsionnel-pondere-et-le-taux-de-conversion/taux.jpg)

![« Aucune affaire décidée à ce jour. », dans une portée où rien n'est encore décidé](manuel/images/le-previsionnel-pondere-et-le-taux-de-conversion/aucune-affaire-decidee.jpg)

**Son nom entier compte, et l'écran ne l'abrège jamais.** Ce nombre est la part **gagnée** parmi les
affaires qui se tiennent **actuellement** à une étape terminale :

> gagnées ÷ (gagnées + perdues)

Il est accompagné de son numérateur et de son dénominateur en toutes lettres — « 7 gagnées sur
8 décidées » —, parce qu'un pourcentage seul ne dit pas sur combien il porte.

**Ce n'est pas « la part gagnée parmi les affaires ouvertes en janvier ».** Les deux lectures
diffèrent dès qu'une affaire décidée est archivée : une affaire gagnée puis archivée ne compte dans
**ni l'une ni l'autre** de ce que cet écran montre. L'analyse par période — dite par cohortes — n'est
pas livrée, et appeler ce nombre du nom de l'autre serait un compteur complaisant.

**Zéro affaire décidée rend « Aucune affaire décidée à ce jour. », jamais « 0 % ».** Un taux de 0 %
dit « tout a été perdu » ; l'absence de toute décision ne dit rien.

### 31.3 Aucun objectif chiffré n'est confronté à ce prévisionnel

Les **objectifs** existent dans le produit ([chapitre 8](#les-objectifs-le-tableau-blanc-de-l-equipe)) sous forme de tableaux de blocs et de flèches,
avec un **remplissage** que vous saisissez à la main. Rien n'y décrit un objectif **chiffré** qu'un
prévisionnel viendrait remplir automatiquement.

Cet écran donne donc le prévisionnel **seul** : il ne le compare à aucun objectif.

### 31.4 Ce que ces deux nombres ne sont pas

- **Ils ne sont pas un chiffre d'affaires.** Le prévisionnel est une espérance : il vaut ce que
  valent les probabilités saisies.
- **Ils ne sont pas comparables d'un collègue à l'autre** sans précaution : chacun lit les siens sur
  son propre portefeuille ([§30.5](#vos-nombres-sont-les-votres-et-ils-peuvent-differer-de-ceux-d-un-collegue)).
- **Le taux ne traverse pas les devises par accident** : il compte des **affaires**, pas de l'argent,
  et c'est la seule grandeur de cet écran qui le fasse légitimement.

## 32. La plateforme : espaces, membres et superadministrateurs

La **plateforme** est l'étage au-dessus des espaces de travail. On y crée un espace, on y désigne qui en est membre et
avec quel rôle, et on y inscrit les personnes attendues. Elle est réservée aux **superadministrateurs**.

![La plateforme, onglet « Espaces » : les espaces de travail, leur identifiant court, leur domaine entrant et leurs membres](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/plateforme.jpg)

### 32.1 Qui est superadministrateur

Deux sortes de personnes le sont :

- celles qui portent le rôle **`admin` chez LeLabs** : elles exploitent le SSO, et la règle du domaine fait d'elles les
  administratrices de toute application qui s'y branche ;
- celles qui ont reçu le **drapeau** dans le CRM.

**Le tout premier drapeau** est posé une seule fois, à la première connexion d'une adresse que l'exploitant a désignée
à l'installation. La connexion doit être vérifiée chez LeLabs. Dès qu'un superadministrateur existe, plus aucun ne
s'amorce de cette façon : les suivants reçoivent le drapeau de la main d'un superadministrateur.

**Être superadministrateur ne donne accès à aucune donnée commerciale.** On ne lit ni les tracks, ni les affaires, ni
les coûts d'un espace dont on n'est pas membre. Pour y travailler, un superadministrateur s'ajoute lui-même comme
membre de cet espace, et ce geste est inscrit au journal.

**Une seule exception : le déplacement d'un track** ([§32.6 bis](#deplacer-un-track-vers-un-autre-espace)). La fiche d'un
espace montre au superadministrateur le nom de ses tracks, avec le nombre de leurs channels et de leurs affaires. L'aperçu
d'un déplacement nomme ce que le track emploie et ce qui l'empêche de partir — des affaires, des personnes, des objets de
mail —, et chiffre la valeur des temps saisis. Il n'ouvre ni les affaires, ni leurs mails.

### 32.2 Ouvrir la plateforme

![L'entrée « Plateforme » de la barre latérale, après « Réglages »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/entree.jpg)

![Les onglets « Espaces », « Utilisateurs », « Superadministrateurs » et « Journal »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/onglets.jpg)

![La plateforme ouverte sans le drapeau : « Accès réservé »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/acces-reserve.jpg)

Un superadministrateur voit l'entrée **« Plateforme »** en bas de la barre latérale, après « Réglages ». Personne
d'autre ne la voit. Une adresse de la plateforme ouverte sans le drapeau affiche **« Accès réservé »**.

La plateforme a quatre onglets : **« Espaces »**, **« Utilisateurs »**, **« Superadministrateurs »** et **« Journal »**.

### 32.3 Créer un espace

![Le bouton « Nouvel espace »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/nouvel-espace.jpg)

![Le formulaire « Créer un espace » : « Nom », « Identifiant court », « Domaine entrant (facultatif) »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/formulaire.jpg)

![Un espace neuf dans la liste : « Aucun administrateur »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/aucun-administrateur.jpg)

Dans l'onglet « Espaces », **« Nouvel espace »** ouvre un formulaire à trois champs :

- **« Nom »** ;
- **« Identifiant court »** : en minuscules, chiffres et tirets. Il nomme les dossiers de la messagerie et **ne se
  modifie plus ensuite** ;
- **« Domaine entrant (facultatif) »** : le domaine des adresses de ses affaires.

**« Créer »** ouvre la fiche du nouvel espace. Un espace naît **sans membre** : sa fiche le dit, et la liste porte
« Aucun administrateur ». Donnez-lui son premier administrateur, comme décrit ci-dessous. À sa première connexion, cet
administrateur trouvera le guide de démarrage, qui pose le workflow de départ ([chapitre 2](#le-guide-de-demarrage-par-ou-commencer)).

### 32.4 Les membres d'un espace

![Les « Membres » de l'espace P2Enjoy SAS, leur rôle et la commande « Retirer »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/membres.jpg)

![« Ajouter un membre » : la recherche d'une personne par son nom, puis son rôle](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/ajouter-un-membre.jpg)

La fiche d'un espace liste ses **« Membres »**. Le rôle d'un membre se change dans sa ligne, et s'enregistre dès qu'on
le choisit.

- **« Ajouter un membre »** cherche une personne **par son nom**, deux caractères au moins, puis lui donne un rôle. Seules
  les personnes qui se sont déjà connectées au CRM y figurent.
- **« Retirer »** demande confirmation. Les droits fins de la personne sur les tracks et les channels de cet espace
  partent avec son appartenance.

**Un espace garde toujours au moins un administrateur.** Le premier membre d'un espace doit être administrateur, et le
dernier administrateur ne se retire ni ne se rétrograde. Le refus le dit, et indique quoi faire.

### 32.5 Les attentes

![Les attentes de l'espace : « Dernière tentative », « Refusée le … : compte LeLabs pas encore vérifié »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/attentes.jpg)

![Un espace sans administrateur : une attente de lecteur marquée « En suspens »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/en-suspens.jpg)

Une personne qui ne s'est jamais connectée n'a pas encore de nom dans le CRM. On l'**attend** à son adresse :
**« Inscrire une attente »**, avec l'adresse et le rôle. Elle devient membre à sa première connexion LeLabs, si son
adresse et son compte sont vérifiés ([chapitre 1](#se-connecter-et-se-deconnecter)). Réinscrire une adresse remplace son rôle, et **« Retirer »** efface
l'attente, sans confirmation.

Dans un espace qui n'a encore aucun administrateur, une attente qui n'est pas administratrice porte **« En
suspens »** : elle ne se consommera qu'après l'arrivée d'un administrateur. Inscrivez donc d'abord l'administrateur.

**« Dernière tentative »** dit si la personne attendue a déjà essayé de se connecter, et pourquoi elle a été refusée :
« Refusée le 21/10 : compte LeLabs pas encore vérifié », avec le nombre de refus quand il y en a eu plusieurs. Trois
motifs existent : **adresse non vérifiée chez LeLabs** (la personne doit confirmer son adresse dans son compte
LeLabs), **compte LeLabs pas encore vérifié** (LeLabs doit vérifier son compte), **l'espace n'a pas encore
d'administrateur** (nommez-en un). « Aucune tentative refusée » veut dire que la personne n'a pas essayé — ou que son
dernier essai date de plus de 90 jours : le CRM n'en garde pas la trace au-delà. Une adresse que personne n'attend ne
laisse jamais de trace, et réinscrire une attente efface la sienne.

### 32.6 Modifier ou supprimer un espace

![La commande « Modifier » de la fiche d'un espace](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/modifier.jpg)

![La confirmation de suppression : l'identifiant court saisi, et « Supprimer définitivement »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/supprimer.jpg)

![Le bouton « Supprimer l'espace », en bas de la fiche d'un espace](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/supprimer-l-espace.jpg)

![Le champ « Préfixe des adresses d’affaire » du formulaire « Modifier », et l'exemple d'adresse sous lui](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/prefixe.jpg)

![La section « Adresses des affaires » : le nombre d'affaires hors du préfixe, et « Régénérer les adresses »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/adresses-a-regenerer.jpg)

![La confirmation de la régénération : ce que le geste coûte, puis « Régénérer »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/regenerer.jpg)

**« Modifier »** change le nom, le domaine entrant et le **« Préfixe des adresses d’affaire »** d'un espace. Son
identifiant court ne change pas.

**Les adresses des affaires.** Une affaire reçoit une adresse faite du préfixe de son espace, de huit caractères tirés
au hasard, puis du domaine entrant : `app-3p55qdgw@votre-domaine.fr`. Le préfixe vaut `c-` par défaut. Réglez-le sur le
motif que votre serveur de messagerie remet au CRM — un alias `app-*` vers la boîte système, par exemple —, sans quoi
les messages envoyés aux affaires n'arrivent nulle part.

- **Le préfixe** s'écrit en minuscules, chiffres, points, tirets, « + » ou « _ », de 1 à 24 caractères, et commence par
  une lettre ou un chiffre. Sous le champ, l'**exemple** montre la forme qu'aura une adresse.
- **Changer le préfixe ne vaut que pour les affaires créées ensuite.** La section **« Adresses des affaires »** de la
  fiche dit combien d'affaires ont encore une adresse à l'ancien préfixe.
- **« Régénérer les adresses »** leur en donne une nouvelle, au préfixe courant — affaires en corbeille comprises. Une
  confirmation dit ce que cela coûte : un message écrit à une **ancienne** adresse ne sera plus rangé dans l'affaire.
  Les réponses aux messages déjà rangés le seront encore, tant que votre serveur remet l'ancien motif au CRM : gardez
  donc l'ancien alias le temps que les échanges en cours se terminent. Les messages déjà rangés ne changent pas
  d'affaire. Une affaire qui porte déjà le préfixe courant garde son adresse.
- **Dans l'ordre :** créez l'alias du nouveau préfixe sur votre serveur, réglez le préfixe, puis régénérez.

**« Supprimer l’espace »**, en bas de la fiche, ouvre une confirmation.

- **Ce qu'elle dit :** ce que l'espace emporte avec lui — ses appartenances, ses attentes, et tout son contenu.
- **Ce qu'elle demande :** de **saisir l'identifiant court** de l'espace. **« Supprimer définitivement »** reste
  inactif tant que la saisie diffère.
- **Ce qui ne se rattrape pas :** la suppression est définitive. Seule la restauration d'une sauvegarde la défait.

### 32.6 bis Déplacer un track vers un autre espace

![Le bloc « Tracks » de la fiche d'un espace : chaque track, ses channels, ses affaires, et « Déplacer vers un autre espace »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/tracks.jpg)

![L'« Espace d’arrivée » choisi, puis l'aperçu : ce qui part, les référentiels, les temps, l'adresse des affaires](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/apercu-deplacement.jpg)

![Le nom du track saisi pour confirmer, et « Déplacer le track »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/saisie-nom-track.jpg)

![Un déplacement refusé : les raisons sont listées, et aucune commande n'est offerte](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/refus-deplacement.jpg)

![Le déplacement fait : le message, et « Ouvrir la fiche de … »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/deplacement-fait.jpg)

![Le journal de la plateforme : « Track déplacé », le track et les deux espaces](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/journal-deplacement.jpg)

![L'historique de l'affaire : « Déplacée avec son track »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/historique-deplacement.jpg)

La fiche d'un espace liste ses **« Tracks »**, avec le nombre de leurs channels et de leurs affaires. **« Déplacer vers un
autre espace »** emporte un track **entier** dans un autre espace : ses channels, ses affaires, et tout ce qui leur est
rattaché — commentaires, pièces jointes, historique, mails, budgets, coûts, recettes et temps saisis.

1. **Choisissez l'« Espace d’arrivée ».** L'aperçu se calcule aussitôt. Rien n'est encore écrit.
2. **Lisez l'aperçu.**
   - **« Ce qui part »** : le nombre de channels, d'affaires, de mails, de pièces jointes, de commentaires, de temps saisis,
     de budgets, de coûts, de recettes et de webhooks.
   - **« Référentiels »** : ce que le track emploie — workflows, étapes, champs communs, étiquettes, contacts,
     organisations, pastilles des mails, séquences de relance, modèles de mail. Chacun est **réutilisé** si l'espace
     d'arrivée en a un du même nom (un contact du même e-mail, une organisation du même domaine), et **créé** sinon.
     L'aperçu sépare « Réutilisés à l'arrivée » et « Créés à l'arrivée ».
   - **« Temps et coûts »** : les temps saisis sont valorisés au coût du personnel de l'espace d'arrivée. L'aperçu donne
     la valeur au départ, à l'arrivée, l'écart, et les personnes qui n'ont pas de coût à l'arrivée.
   - **Les mails déjà présents à l'arrivée**, s'il y en a — le même mail relevé par les deux espaces : l'exemplaire de
     l'arrivée est gardé, rangé dans l'affaire s'il ne l'était nulle part, et celui du départ est retiré.
   - **« Adresses des affaires »** : les nouvelles adresses prendront le domaine de l'espace d'arrivée. L'ancienne adresse
     d'une affaire continue d'aboutir à la même affaire.
3. **Saisissez le nom du track**, puis **« Déplacer le track »**. Le bouton reste inactif tant que la saisie diffère. Le
   déplacement se fait d'un bloc : tout part, ou rien.

Le message dit où le track est parti, et **« Ouvrir la fiche de … »** mène à l'espace d'arrivée, qui le liste désormais.
**« Annuler »**, ou la touche `Échap`, referme le bloc sans rien changer.

**Quand le déplacement est refusé**, l'aperçu en liste les raisons, et n'offre aucune commande tant qu'il en reste une :

- le track est déjà dans cet espace, ou il est à la corbeille ;
- l'espace d'arrivée a un track du même nom ou de la même adresse ;
- des affaires sont aussi rattachées à un autre track, qui reste au départ ;
- des personnes que le track cite — ses membres, les responsables et les auteurs, les personnes mentionnées, celles qui ont
  saisi du temps — ne sont pas membres de l'espace d'arrivée : ajoutez-les d'abord ([§32.4](#les-membres-d-un-espace)) ;
- des relances sont armées, des envois attendent en file, ou des mails préparés attendent leur relecture ;
- un champ commun du même nom existe à l'arrivée, avec un autre type ;
- des temps saisis feraient dépasser 7 heures par jour à une personne, dans l'espace d'arrivée.

Levez chaque raison, puis rouvrez le déplacement.

**Ce qui reste au départ :** les boîtes mail et les adresses d'expédition, les tableaux d'objectifs, les coûts du personnel,
les journaux. Un bloc d'objectifs qui cite un channel déplacé garde son lien, et nomme l'espace où vit désormais le channel.

**Ce qui le dit :** le journal de la plateforme inscrit « Track déplacé », avec les deux espaces ([§32.8](#les-superadministrateurs-et-le-journal)). L'historique de chaque
affaire porte « Déplacée avec son track ».

**Pour défaire un déplacement**, déplacez le track en sens inverse : chacun retrouve ses référentiels d'origine. Ceux qui ont
été créés à l'arrivée y restent.

### 32.7 Les utilisateurs

![L'onglet « Utilisateurs » : « Rechercher un utilisateur », leurs espaces, la pilule « Superadministrateur », « Droits du connecteur »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/utilisateurs.jpg)

![Une personne sans espace : « Aucun espace »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/aucun-espace.jpg)

![Le champ « Rechercher un utilisateur »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/rechercher.jpg)

L'onglet **« Utilisateurs »** liste toutes les personnes admises au moins une fois dans le CRM. Pour chacune, il
affiche :

- ses **espaces**, chacun suivi de son rôle ; un clic sur un espace ouvre sa fiche. « Aucun espace » dit qu'elle n'en a
  plus ;
- la pilule **« Superadministrateur »**, si elle porte le drapeau ;
- sa **dernière activité au connecteur MCP**, ou « Jamais connecté » ;
- la date de sa première admission.

**« Rechercher un utilisateur »** filtre la liste par nom pendant que vous tapez, sans tenir compte des accents ni des
majuscules. La liste montre au plus 200 personnes ; au-delà, elle le dit, et la recherche affine.

L'onglet ne modifie rien. Pour ajouter une personne à un espace, ouvrez la fiche de l'espace ([§32.4](#les-membres-d-un-espace)). Pour lui donner
le drapeau, passez par l'onglet « Superadministrateurs » ([§32.8](#les-superadministrateurs-et-le-journal)). **« Droits du connecteur »**, sur chaque ligne, mène
à ses droits du connecteur MCP ([chapitre 33](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant)). Le rôle `admin` LeLabs n'y est pas affiché : le CRM
ne le connaît que par la connexion.

### 32.8 Les superadministrateurs et le journal

![L'onglet « Superadministrateurs » : le drapeau d'amorçage, « Retirer », « Accorder le drapeau »](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/superadministrateurs.jpg)

![Le journal de la plateforme : la date, l'acteur, le geste et son détail](manuel/images/la-plateforme-espaces-membres-et-superadministrateurs/journal.jpg)

L'onglet **« Superadministrateurs »** liste les drapeaux posés dans le CRM.

- **« Amorçage »** désigne le premier drapeau, posé à l'installation.
- **« Accorder le drapeau »** le donne à une personne déjà connectée ; **« Retirer »** le lui reprend, après
  confirmation. Le dernier drapeau ne se retire pas : accordez-en un autre d'abord.
- **Les porteurs du rôle `admin` LeLabs** sont aussi superadministrateurs, mais n'y figurent pas.

L'onglet **« Journal »** retrace chaque geste de la plateforme, du plus récent au plus ancien :

- la date ;
- qui a agi ;
- le geste, en mots ;
- son détail.

**« Entrées plus anciennes »** remonte le temps, une page après l'autre.

Le journal de la plateforme et celui des appels du connecteur sont **conservés un an**. Chaque nuit, le CRM efface les
entrées plus anciennes, et inscrit le geste **« Journaux purgés »** avec le nombre d'entrées effacées de chacun. Personne
ne peut modifier ni supprimer une entrée de ces journaux ([chapitre 22](#le-journal-d-audit-ce-qui-s-est-fait-dans-votre-espace)).

### 32.9 Ce que la plateforme n'offre pas

- **Gérer ses propres membres en tant qu'administrateur d'espace**, sans être superadministrateur : c'est l'écran
  « Réglages ▸ Membres » ([chapitre 21](#les-membres-de-votre-espace-qui-y-travaille-avec-quel-role)), avec les attentes et les droits fins par track et par channel.
- **Changer l'identifiant court d'un espace.**
- **Choisir l'adresse d'une affaire en particulier** : elle est toujours tirée au hasard, après le préfixe.
- **Annuler une suppression.**
- **Déplacer une affaire ou un channel seul vers un autre espace** : le déplacement emporte toujours le track entier.

## 33. Le connecteur MCP : piloter le CRM depuis votre assistant

Le **connecteur MCP** relie votre assistant — Claude, ChatGPT, ou tout client MCP — au CRM. L'assistant agit **en votre
nom** : il voit et modifie exactement ce que vous pourriez voir et modifier dans le CRM, jamais davantage.

![La plateforme, onglet « Connecteur MCP » : les comptes venus au connecteur, l'accord des droits, le journal des appels](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/connecteur.jpg)

### 33.1 Ce que l'assistant a le droit de faire

![La grille des droits du connecteur : les dix familles en lignes, les quatre actions en colonnes](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/familles-et-actions.jpg)

Deux règles se cumulent :

- **vos droits dans le CRM**, ceux de votre rôle dans chaque espace ;
- **les droits du connecteur**, qu'un superadministrateur vous accorde espace par espace, par **famille** et par
  **action**.

L'assistant ne peut faire que ce que **les deux** permettent. Un droit du connecteur dans un espace dont vous n'êtes pas
membre reste sans effet.

**Un outil agit dans un seul espace.** Chaque outil de l'assistant travaille dans l'espace qu'on lui nomme, ou dans celui de
l'élément qu'il touche (une affaire, un message, un track) ; un assistant lit donc vos espaces l'un après l'autre. Deux outils
font exception : la **liste de vos espaces** et la **recherche**, qui rendent tous les espaces que vous lisez, chaque résultat
nommant le sien. Quand l'assistant **prépare un mail**, le lien de relecture qu'il vous donne commence par le nom court de
l'espace du mail : il ouvre la relecture dans le bon espace, même si vous en avez ouvert un autre dans votre navigateur
([section 3.2 bis](#changer-d-espace)).

Les dix familles, et ce que chacune couvre :

- **Structure** : tracks, channels, couloirs du board, lecture des workflows ;
- **Workflows** : créer, modifier et archiver les workflows, leurs étapes, leurs transitions et leur formulaire, le
  catalogue de nœuds ; leurs versions, leur copie vers un track, le workflow d'un channel ; la lecture d'un workflow
  reste à « Structure » ;
- **Affaires** : affaires, champs, étapes, commentaires, contacts liés, activités (appels, réunions, visios), checklist ;
- **Contacts** : les contacts du carnet ;
- **Organisations** : les organisations du carnet, et leurs contacts en lecture ;
- **Budgets** : budgets, occurrences, lignes de coût, réels ;
- **Recettes** : lignes de recette d'une affaire et leurs réels ; le rapport de rentabilité, réservé aux
  administrateurs de l'espace ; le prévisionnel et le réel d'une organisation ;
- **Temps** : saisies de temps, et le coût du personnel en lecture ;
- **Objectifs** : tableaux d'objectifs ;
- **Messagerie** : lecture des fils, des envois (en file, envoyés, échecs) et de la corbeille de l'inbox ; préparer un
  email compte comme « ajouter », et l'envoi se fait toujours dans le CRM, par vous ; classer un email dans une affaire,
  le marquer lu ou non lu, le mettre en sommeil, le restaurer, annuler un envoi en file et réessayer un échec comptent
  comme « modifier » ; effacer un email compte comme « supprimer ». Lire les pastilles d'un email compte comme
  « consulter », et en poser ou en retirer comme « modifier ».

Les quatre actions sont **Consulter**, **Ajouter**, **Modifier** et **Supprimer**. « Supprimer » place en corbeille ou
archive, avec une seule exception : **retirer une étape ou une transition d'un workflow** (« Workflows ▸ Supprimer »)
la détruit définitivement, comme le fait l'éditeur de workflows, car le CRM ne garde pas d'étape ni de transition en
corbeille.

**Un superadministrateur franchit les droits du connecteur** : l'assistant lui ouvre tout ce que le CRM lui permet.

### 33.2 Ajouter le connecteur à votre assistant

![La page d'accueil du connecteur : « Copier l'adresse du connecteur », les étapes, et « Ouvrir la plateforme du CRM »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/page-d-accueil.jpg)

1. Ouvrez la **page d'accueil du connecteur**, et cliquez sur **« Copier l'adresse du connecteur »**.
2. Dans votre assistant, ajoutez un **connecteur personnalisé** avec cette adresse.
3. Sur la page de consentement, autorisez l'accès. Cochez **« Stay signed in »** pour rester connecté entre deux pauses.
4. Connectez-vous avec votre compte LeLabs.

Si aucun droit ne vous est encore accordé, une page **« Droits en attente »** le dit : demandez à un superadministrateur
de vous en accorder, puis relancez la connexion.

La page d'accueil porte aussi **« Ouvrir la plateforme du CRM »**, qui mène à l'administration décrite ci-dessous.

### 33.3 Accorder des droits du connecteur

![Les comptes venus au connecteur, dont un « Sans profil dans le CRM »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/comptes.jpg)

![« Accorder des droits à un utilisateur » : la recherche parmi tous les utilisateurs du CRM](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/accorder.jpg)

![La fiche de Farida Nowak : sa dernière activité au connecteur, et l'espace choisi avec son rôle](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/fiche.jpg)

![« Enregistrer les droits » et « Annuler les modifications », tant qu'une modification n'est pas enregistrée](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/modifications.jpg)

![« Droits enregistrés. »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/droits-enregistres.jpg)

![La ligne de Farida Nowak dans l'onglet « Utilisateurs », et son lien « Droits du connecteur »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/droits-du-connecteur.jpg)

![La grille des droits : « Toute la famille » sous chaque famille, « Toute l'action » sous chaque action](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/grille.jpg)

Dans la plateforme ([chapitre 32](#la-plateforme-espaces-membres-et-superadministrateurs)), l'onglet **« Connecteur MCP »** réunit trois blocs.

- **Les comptes venus au connecteur** : leur dernière activité et le nombre d'espaces où ils ont des droits. Un compte
  marqué **« Sans profil dans le CRM »** s'est connecté au connecteur sans avoir jamais été admis dans le CRM : il faut
  d'abord inscrire une attente à son adresse dans un espace ([§32.5](#les-attentes)).
- **« Accorder des droits à un utilisateur »** : cherchez une personne par son nom, parmi **tous** les utilisateurs du
  CRM, même ceux qui ne se sont jamais connectés au connecteur. Leurs droits vaudront dès leur première connexion.
  L'onglet « Utilisateurs » mène au même endroit, par **« Droits du connecteur »** sur chaque ligne.
- **Le journal des appels** ([§33.4](#le-journal-des-appels)).

**La fiche d'un utilisateur** montre :

- en haut, son nom et sa dernière activité au connecteur, ou « Jamais connecté » ;
- un **espace** à choisir, et son rôle dans cet espace. S'il n'en est pas membre, un avertissement rappelle que les
  droits resteront sans effet ;
- **la grille des droits** : les familles en lignes, les actions en colonnes, une case par droit. **« Toute la
  famille »** et **« Toute l’action »** cochent une ligne ou une colonne entière, ou la décochent quand elle est déjà
  pleine.

Rien ne s'écrit case par case : **« Enregistrer les droits »** enregistre la grille de l'espace en une fois, et
**« Annuler les modifications »** revient à l'état enregistré. Tant qu'une modification n'est pas enregistrée, le choix
de l'espace est verrouillé, pour qu'aucune saisie ne se perde. Une fois l'enregistrement fait, **« Droits
enregistrés. »** le confirme, et le geste est inscrit au journal de la plateforme.

Pour un superadministrateur, la grille reste visible mais ne se modifie pas, puisqu'il la franchit.

### 33.4 Le journal des appels

![Le journal des appels : le filtre des issues, et un appel « Réussi »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/journal-des-appels.jpg)

![Le filtre du journal des appels, sur « Refusé par la matrice »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/issue-matrice.jpg)

![Le filtre, sur « Refusé par le CRM »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/issue-crm.jpg)

![Le filtre, sur « Erreur »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/issue-erreur.jpg)

![Le filtre, sur « Réponse trop volumineuse »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/issue-volumineuse.jpg)

Chaque appel de l'assistant est inscrit, sans son contenu : la date, le compte, l'outil appelé, l'espace et l'issue —
« Réussi », « Refusé par la matrice », « Refusé par le CRM », « Erreur » ou « Réponse trop volumineuse ». Un filtre
retient une seule issue, et **« Entrées plus anciennes »** remonte le temps. La fiche d'un utilisateur montre ses
propres appels.

**« Refusé par le CRM »** couvre aussi une demande que le connecteur ne peut pas satisfaire telle quelle : une étape, un
membre ou une étiquette dont le nom n'existe pas, une date mal formée, un champ inconnu, un renseignement manquant.
L'assistant reçoit alors un message qui dit ce qui ne va pas et, quand il le peut, les valeurs possibles ; il peut
reformuler sa demande. **« Erreur »** ne signale qu'une panne : le CRM qui n'a pas répondu, ou un incident du
connecteur. Des erreurs répétées méritent d'être signalées ; des refus, en général, non.

### 33.5 Ce que l'assistant sait faire

![Les familles de la grille, chacune avec ce qu'elle couvre](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/familles.jpg)

![Le bouton « Nouvelle affaire » d'un tableau, que l'assistant remplace par son outil de création](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/nouvelle-affaire.jpg)

L'assistant ne voit que les outils que vos droits ouvrent : un outil fermé n'apparaît pas dans sa liste.

- **La liste des espaces** qui vous sont ouverts, dès qu'un droit du connecteur vous est accordé.
- **Recettes** :
  - *Consulter* : les lignes de recette d'une affaire ; les recettes réelles restant à saisir dans un espace ; le
    **rapport de rentabilité** d'un espace, qui demande aussi « Budgets ▸ Consulter » et « Temps ▸ Consulter »,
    puisqu'il montre les coûts et le coût du personnel. Le CRM le réserve aux administrateurs de l'espace : pour un
    autre membre, l'assistant reçoit un refus ; le **prévisionnel et le réel d'une organisation**, par devise, avec la
    part réalisée et le nombre d'affaires qui comptent — les mêmes sommes que le bloc des recettes de sa fiche
    ([section 10.10](#la-fiche-d-une-organisation)), sur les affaires que vous lisez ;
  - *Ajouter* : une ligne de recette, avec sa nature et son montant prévu, ou une recette réelle datée ;
  - *Modifier* : corriger une ligne ou une recette réelle, solder une ligne ou la rouvrir.

  Aucun outil ne supprime une ligne de recette. Les règles sont celles de la fiche ([chapitre 29](#les-recettes-d-une-affaire-et-sa-rentabilite)) : une ligne
  soldée n'accepte plus de recette réelle, la recette réelle d'une ligne est la somme de ses réels, et la marge du
  rapport se calcule comme sur l'écran « Rentabilité ». Ce que l'assistant écrit apparaît aussitôt dans la fiche.
- **Affaires, en lecture** (« Affaires ▸ Consulter ») :
  - **lister les affaires** d'un espace, par titre, avec leur track, leur channel, leur étape, leur responsable et leur
    prochaine action — filtrées au besoin par channel, par mots du titre, par étape ou par échéance (en retard,
    aujourd'hui, dans la semaine), ou par les **champs de l'affaire** de l'espace (un texte contenu, un choix, un montant
    ou un nombre borné, une période de dates, une case cochée ou non). Les affaires en sommeil n'y paraissent que si on
    le demande ;
  - **lister les champs de l'affaire** de l'espace ([section 18.16](#les-champs-communs-a-toute-affaire)), avec leur clé,
    leur type, leur aide et leurs choix ; les champs archivés seulement si on le demande ;
  - **lire une affaire** : son en-tête, sa description, sa probabilité, ses contacts liés et leur rôle, ses réponses au
    formulaire, ses **champs de l'affaire** — chaque champ actif, rempli ou vide, puis les champs archivés qui gardent une
    valeur, comme le bloc de la fiche —, si vous pouvez la modifier, et ses **deux scores de santé** avec leur détail ([chapitre 9.1](#ce-qu-une-affaire-porte)) — la liste
    des affaires les rend aussi ;
  - **lire son historique**, comme le fil de la fiche ([chapitre 9.12](#l-historique-et-la-discussion-d-une-affaire)) : événements, commentaires et activités, du plus
    ancien au plus récent ;
  - **lire ses commentaires**, et **ses activités** ([chapitre 9.8](#les-activites-d-une-affaire-appels-reunions-visios)) ;
  - **lister par étiquette** : la liste des affaires se filtre par le nom d'une étiquette, et chaque affaire, lue ou
    listée, dit ses étiquettes ([section 9.16](#les-etiquettes-d-une-affaire)) ;
  - **lister selon une vue sauvegardée** : l'assistant lit les vues d'un channel que vous voyez — les vôtres et celles de
    l'espace —, avec leurs filtres en clair, filtres sur les champs de l'affaire compris, et liste les affaires d'une vue
    désignée par son nom, dans le même ordre qu'à l'écran ([section 9.11](#la-vue-liste-d-un-channel)) ; le jour d'un
    champ date et heure s'y lit en temps universel (UTC), et non à l'heure de votre appareil. Il n'enregistre, ne modifie ni ne supprime aucune vue :
    ces gestes restent ceux de la vue liste ;
  - **lire sa checklist** ([section 9.9](#la-checklist-d-une-affaire-les-points-a-cocher)) : les points libres, ceux de l'étape
    courante et ceux des étapes passées, cochés ou non, par qui et quand, et les étapes pour lesquelles un point est
    exigé ;
  - **les affaires figées** de l'espace ([chapitre 7](#les-affaires-figees-ce-qui-dort-depuis-trop-longtemps)) ;
  - **votre journée** ([chapitre 6](#ma-journee-ce-qui-est-en-retard-ce-qui-est-du-aujourd-hui)) : ce qui est en retard, dû aujourd'hui ou à venir dans les sept jours, pour
    vos affaires ou pour tout ce que vous lisez.

  L'assistant lit ce que vous liriez dans la webapp, et rien de plus : une affaire d'un track qui vous est fermé est
  « introuvable » pour lui aussi.
- **Affaires, en écriture** :
  - *Ajouter* (« Affaires ▸ Ajouter ») : **créer une affaire** dans un channel, avec son titre — elle naît à l'étape
    initiale, comme par le bouton « Nouvelle affaire » ; **la commenter** ; y **consigner une activité** réalisée,
    avec ses participants ;
  - *Modifier* (« Affaires ▸ Modifier ») : changer son **en-tête** — titre, description, montant, probabilité,
    prochaine action et échéance, responsable désigné par son nom —, ses **réponses au formulaire** et ses **champs de
    l'affaire**, désignés par leur clé (une valeur vide efface le champ ; un champ archivé reste en lecture seule, et une
    valeur qui ne convient pas au type ou aux choix du champ est refusée, comme à l'écran) ; la
    **déplacer** vers une étape désignée par son nom, dans les seuls déplacements que le workflow déclare ; la **changer
    de channel** ; la **mettre en sommeil** ou la **réveiller** ; **lier ou délier un contact** (ce geste demande aussi
    « Contacts ▸ Consulter ») ; **corriger une activité** dont vous êtes l'auteur ; **cocher ou décocher un point de
    checklist** — le fil de l'affaire le dit à votre nom, comme depuis la fiche. L'assistant
    n'ajoute, ne renomme ni ne retire aucun point : ces gestes restent ceux de la fiche ; **poser ou retirer des
    étiquettes**, désignées par leur nom parmi celles de l'espace — un nom inconnu, ou celui d'une étiquette archivée à
    poser, est refusé avant toute écriture, et l'assistant reçoit la liste des étiquettes possibles. L'assistant ne crée,
    ne renomme ni n'archive aucune étiquette : ces gestes restent ceux des réglages ;
  - *Supprimer* (« Affaires ▸ Supprimer ») : la **mettre à la corbeille**, d'où un administrateur la restaure.
- **Une affaire dans plusieurs channels** ([section 9.17](#rattacher-une-affaire-a-plusieurs-channels)) : lue, une affaire
  dit ses **rattachements** que vous lisez — channel, étape, responsable, montant, état. L'assistant peut la **rattacher**
  à un autre channel (« Affaires ▸ Ajouter »), **régler un rattachement** — son montant, sa probabilité, sa prochaine
  action, son responsable, ses réponses au formulaire — et le **déplacer**, l'**endormir** ou le **réveiller**, en
  désignant celui qu'il vise (« Affaires ▸ Modifier ») ; et **archiver ou désarchiver** un rattachement (« Affaires ▸
  Supprimer »). Sans désignation, il agit sur le plus ancien. Il ne **retire** jamais un rattachement : ce geste reste
  celui des administrateurs, dans la fiche.

  Les règles sont celles de l'écran. Un déplacement non déclaré, un motif manquant, une question obligatoire sans
  réponse ou une date d'activité future sont refusés, et l'assistant reçoit le motif. Changer de channel vers un autre
  processus détruit les réponses au formulaire de l'ancien : l'assistant doit le dire et l'accepter explicitement. Ce que
  l'assistant écrit est signé de votre nom dans l'historique de l'affaire.

  **Ce que l'assistant ne fait pas** : corriger ou retirer un commentaire, retirer une activité, restaurer une affaire
  de la corbeille, l'archiver, mentionner quelqu'un. Ces gestes restent ceux de l'écran.

- **La recherche** : retrouver des affaires, des contacts, des
  organisations, des commentaires et des messages par des mots, comme la barre de recherche de l'en-tête. Un résultat
  n'est rendu que si le connecteur peut consulter sa famille dans son espace — « Affaires », « Contacts »,
  « Organisations » ou « Messagerie ». **Une organisation demande « Organisations ▸ Consulter »** : « Contacts » ne
  l'ouvre pas.
- **Structure** :
  - *Consulter* : les tracks d'un espace, un track et ses channels, un channel et son nombre d'affaires actives, et un
    **workflow** — ses étapes, les déplacements qu'il déclare, le motif ou les questions qu'ils exigent ; les **couloirs
    du board** d'un channel, dans l'ordre du board, chacun avec sa règle dite en clair (par exemple : étape Négociation, sans
    activité depuis 180 jours), son effectif et la portée où il est défini, avec le nombre d'affaires **hors couloir** ;
    et **l'aperçu d'une règle** — combien d'affaires du channel elle retiendrait —, que l'assistant demande avant de créer
    un couloir ;
  - *Ajouter* : créer un track, ou un channel avec son workflow ; créer un **couloir** — par règle, comme « les affaires
    froides depuis plus de six mois », ou manuel, avec ses premières affaires — dans un channel, un track ou l'espace ;
    **importer** dans un channel un couloir défini au niveau du track ou de l'espace ;
  - *Modifier* : renommer un track ou un channel, changer sa description, la couleur ou l'icône d'un track. Le slug
    — l'adresse — ne change jamais ; changer le workflow d'un channel relève de la famille « Workflows », et choisir la
    couleur d'un channel reste un geste de l'écran ; **modifier un couloir** : son nom, sa règle, les affaires d'un couloir
    manuel — une affaire ajoutée à un couloir manuel quitte celui qu'elle occupait dans ce channel, et l'assistant le dit —,
    sa place dans l'ordre du channel. Un couloir importé se modifie pour tous les channels qui l'emploient, et l'assistant
    vous en prévient ;
  - *Supprimer* : mettre un track ou un channel à la corbeille ; **supprimer un couloir** — ce qu'il retenait redevient
    « hors couloir », aucune affaire n'est touchée, mais la sélection d'un couloir manuel est perdue —, ou le **retirer
    d'un channel** quand il y est importé, sans le supprimer ailleurs ; supprimer un couloir importé pour tous les
    channels, l'assistant ne le fait que si vous le lui demandez ainsi ; **archiver un channel**, ou le désarchiver. Archivé, il
    quitte les onglets de son track pour tout l'espace et se retrouve sous « Archivés », ses affaires intactes. Comme à
    l'écran, le CRM le réserve aux administrateurs de l'espace, et votre assistant vous demande confirmation.

  Le CRM réserve ces écritures aux administrateurs de l'espace : pour un autre membre, l'assistant reçoit un refus. Pour
  les couloirs, il réserve ceux d'un track ou de l'espace aux administrateurs, et ceux d'un channel à qui écrit les
  affaires de ce channel. L'assistant ne replie ni ne déplie un couloir : c'est un état d'écran, partagé par le channel.

- **Workflows** :
  - *Consulter* : la liste des workflows d'un espace, le workflow par défaut en tête, avec leur portée (tout l'espace ou
    un seul track) et le workflow d'origine d'une copie ; le **formulaire** d'un workflow, tel que l'éditeur le montre —
    ses champs, archivés compris, la visibilité de chaque champ à chaque étape, ce que chaque déplacement exige ; et, avant
    d'exiger un champ, **combien d'affaires en cours seraient concernées** ; les **versions** publiées d'un workflow, et la
    comparaison de deux versions, ou d'une copie avec le workflow dont elle vient ; enfin, avant une restauration, **le
    plan** de ce qu'elle ferait des affaires — sans rien changer ; le **catalogue de nœuds**, dont les étapes sont faites,
    avec la description de chaque nœud. Lire un workflow, étape par étape — avec la description qui s'applique à chacune —,
    demande « Structure ▸ Consulter » ;
  - *Ajouter* : créer un workflow vide, pour tout l'espace ou pour un track — il reste un brouillon tant qu'il n'a pas
    d'étape initiale ; créer le **workflow de départ** dans un espace qui n'en a aucun, comme le panneau « Bien
    démarrer » ; ajouter une étape à partir d'un nœud du catalogue, avec un libellé, une probabilité, un seuil de
    relance ou une description qui lui sont propres ; déclarer un déplacement d'une étape vers une autre, avec son libellé et un motif
    exigé ; ajouter une question au formulaire — une clé, un libellé, l'un des quinze types, une aide, les choix d'une
    liste ou la devise d'un montant ; **publier une version** du workflow, avec une note ; **copier** un workflow global vers un track — la copie reprend
    ses étapes, ses déplacements et son formulaire, puis évolue seule ; ajouter un **nœud** au
    catalogue, avec sa description ; ajouter un **point de checklist** à une étape — les affaires qui y entrent ensuite le reçoivent ;
  - *Modifier* : **renommer** un workflow, ou le **désigner par défaut** — il y en a toujours un seul, et il est global ;
    **changer le workflow d'un channel** : chaque étape occupée reçoit sa destination, rien n'est deviné, et si des
    réponses de formulaire seraient perdues, le CRM refuse et l'assistant doit vous le dire et obtenir votre accord ;
    changer les valeurs propres d'une étape — sa description comprise —, ou les retirer pour reprendre celles du catalogue ;
    changer la description d'un nœud du catalogue, ou la retirer ; désigner
    l'**étape initiale** ; changer l'ordre des étapes ; changer le libellé d'un déplacement, ou s'il exige un motif ;
    changer le libellé, l'aide, les choix ou la devise d'une question — **jamais sa clé ni son type** — et l'ordre des
    questions ; régler la visibilité d'une question à une étape (masquée, affichée, exigée, ou par défaut) ; **exiger une
    question pour un déplacement**, ou ne plus l'exiger : une affaire ne passe alors plus sans y avoir répondu ;
    **restaurer une version** : le workflow reprend ses étapes, ses déplacements et son formulaire d'alors, et les affaires
    des étapes qu'elle retire vont où vous l'indiquez — l'assistant doit vous montrer le plan d'abord ; l'état d'avant
    reste disponible comme version ; changer le libellé, le type, la couleur ou les valeurs par défaut d'un nœud — jamais
    sa clé — et l'ordre du catalogue ; renommer un point de checklist d'étape — les affaires qui l'ont déjà gardent
    l'ancien libellé — ou changer son ordre ; **exiger un point** de l'étape de départ pour un déplacement, ou ne plus
    l'exiger : une affaire ne passe alors plus sans l'avoir coché ;
  - *Supprimer* : **retirer une étape** — avec les déplacements qui y mènent ou en partent — ou **retirer un
    déplacement**. Ces retraits sont **définitifs**. Le CRM refuse de retirer une étape sur laquelle se trouvent des
    affaires. **Archiver une question** du formulaire : elle quitte le formulaire, ses réponses sont gardées, et un
    administrateur la restaure dans l'éditeur. **Archiver un nœud** du catalogue : il n'est plus proposé aux nouvelles
    étapes ; le CRM refuse tant que des affaires actives se trouvent sur une étape qui en est faite. **Archiver un
    workflow** : aucun channel ne peut plus le choisir ; le CRM refuse tant que des channels le suivent, et pour le
    workflow par défaut. Le rétablir reste un geste de l'écran. **Archiver un point de checklist** d'une étape : les
    affaires qui y entrent ne le reçoivent plus, celles qui l'ont le gardent, et un déplacement qui l'exigeait l'exige
    toujours ; le désarchiver reste un geste de l'écran.

  Comme dans l'éditeur, le CRM réserve ces écritures aux administrateurs de l'espace.

- **Contacts** :
  - *Consulter* : lister les contacts du carnet, par mots du nom, de l'adresse ou de la fonction, ou par
    organisation ; lire la fiche d'un contact, avec les affaires auxquelles il est lié et son rôle dans chacune ;
  - *Ajouter* : créer un contact, avec une organisation qui existe déjà ;
  - *Modifier* : changer son nom, sa fonction, son adresse, son téléphone ou son organisation.

  **Aucun outil ne supprime un contact** : le CRM ne sait que le détruire, et l'assistant ne détruit rien. Le nom de
  l'organisation d'un contact fait partie du contact ; les organisations elles-mêmes sont la famille suivante.

- **Organisations** :
  - *Consulter* : lister les organisations du carnet, par mots du nom, du domaine ou du site web, ou par track (l'un de
    ceux donnés), avec le nombre de contacts et les tracks de chacune, et leur nombre total — y compris celles qui n'ont
    aucun contact ; lire la fiche d'une organisation, avec ses contacts ;
  - *Ajouter* : créer une organisation — un nom, et un domaine et un site web facultatifs. Le domaine est enregistré en
    minuscules, et il est unique dans l'espace : un domaine déjà pris est refusé ;
  - *Modifier* : changer son nom, son domaine ou son site web ; une valeur vide efface le domaine ou le site.

  Comme à l'écran, le CRM réserve la création et la modification aux administrateurs et aux business developers de
  l'espace. **Aucun outil ne supprime une organisation** : ses contacts la perdraient sans laisser de trace. Pour
  rattacher un contact à une organisation, l'assistant modifie le contact (famille « Contacts »).

- **Budgets** :
  - *Consulter* : les budgets des tracks, avec ce qui est prévu et ce qui est déjà connu de leurs dépenses ; le détail
    d'un budget, occurrence par occurrence, avec ses lignes et leur affaire ; les lignes de coût d'une affaire et leurs
    dépenses réelles ; les lignes « à saisir », comme l'onglet du même nom ;
  - *Ajouter* : une ligne de coût sur une affaire, rattachée à un budget ouvert — et à l'une de ses occurrences quand
    le budget est récurrent ; une dépense réelle sur une ligne ;
  - *Modifier* : le libellé, le montant prévu, le budget ou l'occurrence d'une ligne ; corriger une dépense réelle ;
    solder une ligne, ou la rouvrir.

  Comme à l'écran, le coût réel d'une ligne est la somme de ses dépenses, et une ligne soldée n'en accepte plus : il
  faut la rouvrir d'abord. Deux devises ne s'additionnent jamais. **Aucun outil ne supprime une ligne ni une dépense** —
  le CRM ne saurait que les détruire —, et **créer, modifier ou clôturer un budget** reste un geste de l'écran.

- **Temps** :
  - *Consulter* : vos saisies de temps sur une période de trois mois au plus — ou celles d'une personne nommée, ou de
    tout l'espace, que seul un administrateur peut lire —, chacune avec son jour et sa cible ; le rapport valorisé,
    minutes et coût par personne et cible, comme le rapport mensuel de l'écran « Temps » ;
  - *Modifier* : poser les minutes d'un jour sur une cible — un track, un channel ou une affaire —, comme une case de
    la grille : la case est créée ou remplacée, et **0 la vide**. Par quarts d'heure, sept heures au plus par jour.

  Vous saisissez votre propre temps ; un administrateur peut saisir celui d'un membre, **désigné par son nom**. Le coût
  du personnel — les taux — reste un geste de l'écran. Deux devises ne s'additionnent jamais, et une minute sans taux
  est comptée à part, jamais à zéro.

- **Objectifs** :
  - *Consulter* : les tableaux d'objectifs de l'espace ; un tableau lu comme un texte — ses blocs dans l'ordre de
    lecture, avec leur avancement et leur channel lié, et les flèches qui les relient ;
  - *Ajouter* : un bloc — titre, texte, avancement, channel lié facultatif —, posé à droite des blocs existants ; une
    flèche entre deux blocs du même tableau ;
  - *Modifier* : le titre, le texte, l'avancement ou le channel lié d'un bloc ;
  - *Supprimer* : archiver un tableau, ou le désarchiver.

  L'avancement d'un bloc est **saisi**, jamais calculé : l'assistant l'écrit quand vous le lui demandez. Déplacer,
  redimensionner ou colorer un bloc, créer ou renommer un tableau restent des gestes de l'écran. **Aucun outil ne
  supprime un bloc ni une flèche.**

- **Messagerie** :
  - *Consulter* : les emails classés dans une affaire, du plus ancien au plus récent — sens, date, expéditeur,
    destinataires, objet, un extrait, et la **liste** de ses pièces jointes — nom, type, taille, et si elle est
    disponible ; un email en entier, avec son texte. **Une pièce jointe disponible**, c'est-à-dire déclarée saine, l'assistant
    peut la **lire elle-même**, jusqu'à 25 Mo : il reçoit le fichier et le lit à sa façon. **Une pièce que l'antivirus n'a pas
    pu analyser**, il ne la lit que si vous le lui demandez après qu'il vous a prévenu du risque : votre confirmation est
    alors enregistrée, comme celle que vous donnez à l'écran avant de télécharger une telle pièce ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)).
    Une pièce reconnue dangereuse, en cours d'analyse ou trop volumineuse ne se lit jamais. Quand
    l'expéditeur n'a écrit qu'en HTML, l'assistant en reçoit le texte, et il le sait ; l'écran, lui, montre la mise en forme. **Un email trop volumineux**, que le CRM n'a pas importé en entier ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)), est lu pour ce qu'il est : l'assistant en reçoit les en-têtes et la taille annoncée, sans texte ni pièce jointe, **et il sait qu'il n'est pas vide** — il vous conseille de l'ouvrir dans la boîte d'où il vient. Chaque email dit
    aussi s'il est **lu ou non lu pour vous** ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)) ; le lire par l'assistant ne le marque pas lu :
    seul l'outil qui marque lu ou non lu, ci-dessous, change cet état. Sur votre demande, l'assistant peut ne lister que les emails **qui vous concernent**, comme la case
    de l'inbox ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)) ; sinon, il lit le courrier entier de l'affaire ;
  - *Consulter* (classement) : **les affaires où ranger un email**, comme le formulaire de classement de l'inbox
    ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)) — d'abord celles dont un contact porte l'adresse de
    l'expéditeur, cherchables par leur titre, leur track ou leur channel ;
  - *Modifier* : **classer un email dans une affaire**. Il faut pouvoir écrire sur l'affaire, et une affaire archivée ou en
    corbeille est refusée, comme à l'écran ;
  - *Ajouter* : **préparer un email depuis une affaire**. L'assistant rédige un email entièrement libre, rattaché à son
    affaire : destinataires, copie, **copie cachée**, objet et texte. Il peut répondre à un email **de cette affaire** ;
    l'objet est alors repris, précédé de « Re: ». Il peut **joindre des fichiers** : dix au plus, 10 Mo en tout ; vous les
    retrouvez dans la relecture, où vous pouvez en retirer.
  - *Consulter* (suite) : la liste de **vos** mails préparés qui attendent encore votre relecture ;
  - *Supprimer* : **écarter** un de vos mails préparés ; il ne partira jamais.
  - *Consulter* (envois) : **les envois de l'espace**, dans l'une des trois boîtes de l'inbox — en file, envoyés, échecs
    ([chapitre 12.5](#suivre-ses-envois-en-file-envoyes-echecs)) —, avec leurs destinataires, leur objet, l'adresse
    d'expédition, l'auteur, l'heure prévue ou d'envoi, les essais et le motif d'un échec en toutes lettres ; jamais leur
    texte ni leurs pièces jointes ;
  - *Modifier* (envois) : **annuler un envoi en file**, et **réessayer un échec**. L'assistant vous demande de confirmer
    avant d'annuler, car c'est définitif, et vous prévient avant de réessayer, car le message part. Seuls l'auteur d'un
    envoi et les administrateurs de l'espace qui modifient l'affaire le peuvent ; un envoi en cours d'envoi, déjà parti,
    ou dont un premier essai a été interrompu ne s'annule pas, et l'assistant vous dit pourquoi.
  - *Modifier* (inbox) : **marquer un email lu ou non lu** pour vous seul ; le **mettre en sommeil** jusqu'à une date, avec
    ses réponses, ou le **réveiller** ; **restaurer** un email de la corbeille — l'un des vôtres, ou n'importe lequel de
    l'espace si vous l'administrez ;
  - *Supprimer* (inbox) : **effacer un email** vers la corbeille de l'inbox, comme à l'écran
    ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)). L'assistant vous demande de confirmer avant, et vous
    demande aussi s'il doit l'effacer dans votre boîte mail ; la base le refuse si aucune boîte du message ne vous
    appartient ;
  - *Consulter* (corbeille) : **la corbeille de l'inbox** que vous voyez, avec l'auteur et la date de chaque effacement,
    la date d'effacement définitif et l'état du déplacement dans la boîte ; jamais le texte des emails.
  - *Consulter* (pastilles) : **les pastilles de l'espace** et leur descriptif, celui que l'IA du CRM lit pour décider
    ([section 12.6](#definir-les-pastilles-des-mails)) ; avec un email, les pastilles qu'il porte, qui les a posées (l'IA
    ou une personne), et si l'IA du CRM l'a déjà évalué. Dans la liste des emails d'une affaire, chaque email dit ses
    pastilles, et l'assistant peut ne garder que ceux qui portent **l'une des pastilles** que vous nommez, comme les
    filtres rapides de l'inbox ([chapitre 12.2](#l-inbox-lire-et-trier-le-courrier-recu)) ;
  - *Modifier* (pastilles) : **poser ou retirer une pastille** sur un email. L'assistant **juge lui-même**, à partir de
    l'email et des descriptifs : il ne demande rien à l'IA du CRM, et ne peut pas lui demander de réévaluer. Son choix
    compte comme un choix fait à la main : l'IA du CRM ne le défait jamais. Réservé aux administrateurs et aux business
    developers de l'espace, comme à l'écran ; une pastille archivée se retire, mais ne se pose plus.

  **L'assistant n'envoie jamais rien.** Un mail préparé attend dans le CRM que **vous** le relisiez, le modifiiez si
  besoin et l'envoyiez vous-même : l'assistant vous donne le lien qui l'ouvre
  ([chapitre 12.4](#relire-et-envoyer-un-mail-prepare-par-l-assistant)). Rien ne permet de le faire partir
  autrement, pas même en contournant l'assistant : le CRM refuse tout envoi venant du connecteur. Personne d'autre que
  vous ne voit vos mails préparés. Le mail proposera **votre** identité d'expédition, jamais celle du service ; si vous
  ne dites pas laquelle, votre adresse par défaut ; si vous en avez plusieurs sans adresse par défaut, l'assistant vous
  demande laquelle. Préparer exige aussi la case « Affaires — Consulter » et le droit d'écrire sur l'affaire. Le quota
  journalier de l'identité s'applique au moment où vous envoyez. Les relances automatiques ne changent pas : elles
  partent seules, comme avant.

### 33.6 Ce que le connecteur n'offre pas

Toutes les familles ont leurs outils. Restent des gestes de l'écran : **envoyer** — l'assistant prépare, joint des fichiers,
mais c'est vous qui envoyez ; **retirer un email de son affaire**, dans la boîte de réception ;
**les modèles et les séquences** de relance ; **les prompts du connecteur**, qui se modifient dans les réglages (§33.7).

### 33.7 Les prompts : des parcours guidés

![Réglages ▸ Prompts du connecteur : chaque prompt, son identifiant et sa description, « Modifier » et « Supprimer »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/prompts-du-connecteur.jpg)

Le connecteur propose à votre assistant des **prompts** : des textes prêts à l'emploi qui décrivent un parcours dans le
CRM, étape par étape, et nomment les outils à appeler. Dans Claude, ils paraissent dans le menu du connecteur, ou en
tapant « / » ; dans ChatGPT, là où l'application propose ceux d'un connecteur. En choisir un insère son texte dans la
conversation, comme si vous l'aviez tapé, précédé du nom de votre espace. Complétez-le si besoin — l'affaire, le montant —,
puis envoyez : l'assistant suit les étapes, et vous demande ce qui lui manque.

**Cinq prompts sont proposés d'emblée** dans chaque espace, tirés de l'usage réel du connecteur :

- **Créer une affaire complète** — l'affaire, son organisation et son contact (sans doublon), ses recettes prévues, et un
  commentaire de synthèse ;
- **Faire le point sur une affaire** — étape, prochaine action, recettes prévues et réelles, derniers échanges, points
  d'attention ; une lecture, qui ne modifie rien ;
- **Faire avancer une affaire** — la mettre à jour, vérifier ce que l'étape suivante exige, la déplacer **avec votre
  accord**, et laisser un commentaire ;
- **Retrouver une affaire** — par quelques mots, plutôt qu'en parcourant les listes ;
- **Enregistrer une recette réelle** — un montant encaissé ou facturé, sur la bonne ligne de recette.

**Un prompt n'ouvre aucun droit.** Les outils qu'il nomme restent soumis à la grille du connecteur (§33.3) et à vos droits
dans le CRM : un prompt qui fait créer une affaire n'aboutit que si vous pouvez la créer. Chaque prompt choisi est inscrit
au journal des appels (§33.4), sous le nom « prompt: » suivi de son identifiant.

**Les modifier.** Barre latérale ▸ **Réglages** ▸ « Prompts du connecteur ». Tout membre de l'espace y lit les prompts ;
seuls les **administrateurs de l'espace** en ajoutent (« Nouveau prompt »), les modifient (« Modifier ») et les suppriment
(« Supprimer », après une confirmation : un prompt supprimé ne se restaure pas, même un prompt d'origine). Pour les
autres, les boutons restent visibles mais inactifs, et un bandeau en dit la raison. Un prompt a quatre champs :

- **Titre** — ce que la liste montre ;
- **Identifiant** — en lettres minuscules, chiffres et tirets, de 2 à 40 caractères, unique dans l'espace : c'est le nom
  que l'assistant affiche, par exemple `creer-une-affaire` ;
- **Description** — une phrase qui dit à quoi sert le prompt ; l'assistant et vous la lisez dans la liste ;
- **Texte du prompt** — ce qui est inséré dans la conversation. Décrivez les étapes et nommez les outils du connecteur
  (`crm_search`, `crm_card_get`…).

![La fiche d'un prompt : titre, identifiant, description et texte, avec leurs aides](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/prompt-fiche.jpg)

Un texte modifié vaut dès le prompt suivant que vous choisissez ; la **liste** des prompts de votre assistant, elle, se
met à jour à sa prochaine connexion au connecteur. Si vous êtes membre de plusieurs espaces dont les prompts portent le
même identifiant, l'assistant les distingue par le nom de l'espace, ajouté à leur titre.

### 33.8 Les consignes de la plateforme

![Plateforme ▸ Connecteur MCP : le bloc « Consignes aux assistants », son texte, son compteur et « Enregistrer »](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/consignes-de-la-plateforme.jpg)

À sa connexion, chaque assistant reçoit du connecteur des **consignes** : comment s'y prendre dans le CRM, quels outils
appeler d'abord, ce qu'il ne doit jamais faire. Une partie est **fixe** : elle fait partie du connecteur. Un
superadministrateur peut la **compléter** par un texte propre à votre plateforme — vos usages, vos conventions.

**Où.** **Plateforme** ▸ onglet « Connecteur MCP » ▸ bloc « Consignes aux assistants », avant le journal des appels.
**Qui.** Les superadministrateurs seuls, comme le reste de la plateforme.

Écrivez dans le champ « Consignes de la plateforme », puis **« Enregistrer »**. Le texte tient en **4 000 caractères** ;
un compteur, sous le champ, dit où vous en êtes. Une fois enregistré, il vaut à la **prochaine connexion** d'un assistant :
une conversation déjà ouverte garde les consignes qu'elle a reçues. Sous le bouton, le bloc dit qui l'a modifié en dernier
et quand, ou qu'il ne l'a jamais été.

- **Le texte s'ajoute, il ne remplace rien.** L'assistant reçoit toujours les consignes fixes d'abord, puis votre texte,
  annoncé comme un complément. Un texte vide n'ajoute rien.
- **Il n'ouvre aucun droit.** Une consigne ne fait rien que la grille du connecteur (§33.3) et vos droits dans le CRM
  n'autorisent pas.
- **N'y écrivez ni donnée personnelle ni secret** : tout assistant connecté le lit.
- **Chaque modification est inscrite** au journal de la plateforme, avec la longueur du texte avant et après — jamais le
  texte lui-même.

Par exemple : « Avant de créer une affaire, cherchez-la avec crm_search pour éviter un doublon. », « Donnez toujours les
montants avec leur devise. »

**Les consignes fixes, pour les lire.** Le résumé « Consignes fixes du connecteur », sous le champ, se déplie : il montre le
texte exact que le connecteur envoie, en anglais, et la date à laquelle le connecteur l'a publié. Il ne se modifie pas
ici : il change avec le connecteur.

![Les consignes fixes du connecteur, dépliées, et leur date de publication](manuel/images/le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant/consignes-fixes.jpg)

## 34. Les webhooks : prévenir vos autres outils

Un **webhook** prévient un autre outil — un automate, un tableur, votre comptabilité — dès qu'un événement choisi survient
dans le CRM : une affaire est créée, change d'étape ou de responsable, un contact est modifié. Le CRM envoie à cet outil
un message signé, dans la minute, et le réessaie s'il échoue. C'est le pendant du [connecteur MCP](#le-connecteur-mcp-piloter-le-crm-depuis-votre-assistant) :
le connecteur laisse un assistant agir dans le CRM, le webhook laisse le CRM prévenir un outil.

**Où.** Barre latérale ▸ **Réglages** ▸ « Webhooks ».

**Qui.** Les administrateurs de l'espace. Pour les autres membres, l'entrée des réglages est visible mais inactive, et
l'écran ouvert par son adresse dit qu'il est réservé aux administrateurs.

![L'écran Webhooks : la liste des webhooks de l'espace, leur état et leur dernière remise](manuel/images/les-webhooks-prevenir-vos-autres-outils/ecran-webhooks.jpg)

Chaque ligne nomme le webhook, montre l'**hôte** de son adresse — jamais l'adresse entière, qui peut contenir un jeton
de l'outil —, le nombre d'événements qu'il écoute, le channel auquel il se limite, son état « Actif » ou « Désactivé », et
sa dernière remise : « Remise réussie », « Remise en échec », « En attente », ou « Aucune remise ».

![Les lignes de la liste, avec leurs états et leur dernière remise](manuel/images/les-webhooks-prevenir-vos-autres-outils/lignes-de-la-liste.jpg)

![Une ligne dont la dernière remise est en échec](manuel/images/les-webhooks-prevenir-vos-autres-outils/derniere-remise-en-echec.jpg)

### 34.1 Créer un webhook

« Nouveau webhook » ouvre la fiche sous le titre.

![Le bouton « Nouveau webhook »](manuel/images/les-webhooks-prevenir-vos-autres-outils/nouveau-webhook.jpg)

- « Nom » — le nom qui vous permet de le reconnaître ;
- « Adresse » — l'adresse de l'outil qui reçoit ; elle commence obligatoirement par `https://`. L'outil vous la donne ;
- « Channel » — « Tout l'espace » par défaut, ou un seul channel : le webhook ne reçoit alors que les événements des
  affaires de ce channel ;
- « Événements » — ce qui déclenche un message. Côté « Affaires » : « Affaire créée », « Étape changée », « Responsable
  changé », « Affaire archivée », « Affaire mise à la corbeille », « Affaire restaurée ». Côté « Contacts » : « Contact
  créé », « Contact modifié », « Contact supprimé ou anonymisé » ;
- « Actif » — décoché, le webhook n'envoie plus rien.

« Enregistrer » crée le webhook ; « Annuler » referme la fiche.

![La fiche d'un webhook : nom, adresse, channel, événements et la case « Actif »](manuel/images/les-webhooks-prevenir-vos-autres-outils/fiche-webhook.jpg)

**Un webhook limité à un channel ne reçoit pas les événements de contact** : un contact n'appartient à aucun channel.
Dès qu'un channel est choisi, les cases des contacts s'éteignent, et une phrase le dit.

![Les cases des contacts éteintes sous un channel choisi](manuel/images/les-webhooks-prevenir-vos-autres-outils/contacts-eteints.jpg)

**Les données personnelles.** Un message sur un contact porte son nom, son email et son organisation : vous les envoyez à
l'outil que vous désignez. Une suppression ou une anonymisation n'envoie que l'identifiant du contact, pour que l'outil
efface ce qu'il en garde. Un changement de téléphone ou de fonction est signalé, sans que la nouvelle valeur parte.

**Les refus.** Une adresse qui ne commence pas par `https://` est refusée sous les champs, et votre saisie reste en place.

![Le refus d'une adresse qui ne commence pas par https://](manuel/images/les-webhooks-prevenir-vos-autres-outils/refus-adresse.jpg)

### 34.2 Le secret de signature

À la création, le CRM affiche le **secret de signature** du webhook, sous le titre « Copiez ce secret maintenant ». Il
ne sera **plus jamais affiché** : copiez-le avec « Copier le secret », donnez-le à l'outil qui reçoit, puis refermez avec
« J'ai copié le secret ».

![Le secret de signature, montré une seule fois](manuel/images/les-webhooks-prevenir-vos-autres-outils/secret-de-signature.jpg)

**Perdu, ou divulgué ?** « Régénérer le secret » en crée un nouveau, après confirmation. L'ancien cesse aussitôt de
signer : l'outil qui reçoit refusera les messages tant qu'il n'a pas pris le nouveau.

![La confirmation avant de régénérer le secret](manuel/images/les-webhooks-prevenir-vos-autres-outils/regenerer-le-secret.jpg)

### 34.3 Ce que reçoit l'outil, et comment vérifier la signature

Chaque message est une requête `POST` en JSON. Son corps porte l'identifiant de l'événement, son nom, sa date et ses
données : pour une affaire, son titre, son channel, son étape, son responsable et son montant ; pour un changement
d'étape ou de responsable, l'étape ou la personne d'avant.

Trois en-têtes l'accompagnent : `X-P2Enjoy-Event` (l'événement), `X-P2Enjoy-Delivery` (la remise, utile pour
reconnaître un doublon) et `X-P2Enjoy-Signature`, de la forme `t=<horodatage>,v1=<signature>`. La signature est le
HMAC-SHA256, en hexadécimal, du texte `<horodatage>.<corps>`, calculé avec le secret entier. L'outil la recalcule et
refuse un message dont l'horodatage a plus de cinq minutes :

```python
import hashlib, hmac, time

def signature_valide(secret: str, entete: str, corps: bytes) -> bool:
    champs = dict(part.split("=", 1) for part in entete.split(","))
    attendue = hmac.new(secret.encode(), f"{champs['t']}.".encode() + corps, hashlib.sha256).hexdigest()
    recente = abs(time.time() - int(champs["t"])) < 300
    return recente and hmac.compare_digest(attendue, champs["v1"])
```

Une réponse `2xx` vaut réception. Sinon — erreur, ou pas de réponse en dix secondes —, le CRM réessaie, cinq fois au
total, une minute, cinq minutes, trente minutes puis deux heures après l'essai précédent. Le CRM ne joint jamais une
adresse interne à votre réseau.

### 34.4 L'historique des remises

« Historique » déplie, sous la ligne, les cinquante remises les plus récentes du webhook : leur date, leur événement, leur
état — « Remise », « En attente » ou « Échouée » —, le nombre d'essais, et le dernier résultat : le code rendu par l'outil,
ou un motif écrit en toutes lettres — un délai dépassé, une connexion refusée, une adresse interne refusée.

![L'historique des remises d'un webhook](manuel/images/les-webhooks-prevenir-vos-autres-outils/historique-des-remises.jpg)

![Une remise en attente de son prochain essai](manuel/images/les-webhooks-prevenir-vos-autres-outils/remise-en-attente.jpg)

![Une remise échouée après cinq essais](manuel/images/les-webhooks-prevenir-vos-autres-outils/remise-echouee.jpg)

« Voir le corps » montre le message exact qui est parti. « Renvoyer » renvoie une remise close, réussie ou échouée : une
nouvelle remise du même message, avec cinq essais à nouveau. Une remise encore en attente ne se renvoie pas : elle sera
réessayée d'elle-même. « Fermer l'historique » le replie.

![Le corps d'une remise, déplié](manuel/images/les-webhooks-prevenir-vos-autres-outils/corps-d-une-remise.jpg)

### 34.5 Modifier, désactiver, supprimer

« Modifier » rouvre la fiche, préremplie : changez l'adresse, les événements ou le channel, ou décochez « Actif » pour
suspendre l'envoi sans perdre le réglage. « Supprimer » demande confirmation, puis « Supprimer le webhook » le retire avec
son historique.

![Les commandes d'une ligne : historique, modifier, régénérer, supprimer](manuel/images/les-webhooks-prevenir-vos-autres-outils/commandes-d-une-ligne.jpg)

![La confirmation avant de supprimer un webhook](manuel/images/les-webhooks-prevenir-vos-autres-outils/supprimer-le-webhook.jpg)
