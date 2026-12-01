// @spec CRM-130 (docs/BACKLOG.md) — tranches T2 et T3 : les textes `lanes.*` et `live.lanes.*` du board à couloirs et de ses gestes (docs/SPEC-couloirs.md §6, §7.6 ;
//       docs/DESIGN_SYSTEM.md §5.118, §5.119 ; docs/DAT.md §23)
// @spec CRM-161 (docs/BACKLOG.md) tranche T2.a — « Espace introuvable », la redirection, le refus `identifiant_reserve` (§8.3, §15.1, §15.4) ; docs/SPEC-espace-courant.md
// @spec CRM-007 (docs/BACKLOG.md) — dictionnaire des textes visibles
// @spec CRM-009 (docs/BACKLOG.md) — textes de connexion, session et déconnexion
// @spec CRM-091 (docs/BACKLOG.md) — textes de la connexion unique (docs/SPEC-auth.md §10.4)
// @spec CRM-092 (docs/BACKLOG.md) — connexion par le seul SSO : refus et attentes nommés
//       (docs/SPEC-session-sso.md §9.1, §9.2)
// @spec CRM-022 (docs/BACKLOG.md) — noms, avatars, responsables, auteurs et acteurs
// @spec CRM-075 (docs/BACKLOG.md) — textes de l'administration de l'arborescence
// @spec docs/DESIGN_SYSTEM.md §5.12, §5.13, §10 ; docs/SPEC-auth.md §9 ; docs/SPEC-webapp.md §10
// @spec docs/SPEC-administration-arborescence.md §9 (chaque refus a son texte)
// @spec CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §5.5, §9.2 — INC-249, décision 593 :
//       l'attente `attente_administrateur` (espace sans administrateur encore)
// @spec CRM-097 (docs/BACKLOG.md) tranche T2.c — les textes de l'assistant IA : docs/SPEC-ia.md §12.1 (une phrase
//       par code de défaut), §12.5, §12.7 (les refus traduits) ; docs/DESIGN_SYSTEM.md §5.52, §5.51 (insécables)
//
// **Toute** chaîne visible de l'application est ici, et nulle part ailleurs. Les libellés
// métier — tracks, channels, nœuds, champs — sont des **données**, pas des traductions
// (docs/DESIGN_SYSTEM.md §10) : ils n'ont donc pas vocation à rejoindre ce fichier.
//
// Aucune bibliothèque d'internationalisation n'est ajoutée (docs/JOURNAL.md décision 43) :
// une clé inconnue ne compile pas, ce qu'aucun format de messages ne garantit.

export const fr = {
	'app.name': 'P2Enjoy CRM',

	// --- Navigation ---------------------------------------------------------------------
	'nav.aria': 'Navigation principale',
	'nav.sidebar.aria': 'Barre latérale',
	'nav.sidebar.collapse': 'Replier la barre latérale',
	'nav.sidebar.expand': 'Déplier la barre latérale',
	'nav.sidebar.open': 'Ouvrir la navigation',
	'nav.sidebar.close': 'Fermer la navigation',
	'nav.section.tracks': 'Tracks',
	'nav.item.board': 'Board',
	'nav.item.inbox': 'Inbox',
	'nav.item.contacts': 'Contacts',
	'nav.item.goals': 'Objectifs',
	'nav.item.costs': 'Coûts',
	'nav.item.pilotage': 'Pilotage',
	'nav.item.rentabilite': 'Rentabilité',
	'nav.item.time': 'Temps',
	'nav.item.today': 'Ma journée',
	'nav.item.stalled': 'Affaires figées',
	'nav.item.settings': 'Réglages',

	'skip.toContent': 'Aller au contenu',

	// --- En-tête ------------------------------------------------------------------------
	'header.aria': "En-tête de l'application",
	'header.breadcrumb.aria': "Fil d'Ariane",
	// CRM-110 (docs/DESIGN_SYSTEM.md §5.62) : le repli des niveaux que l'en-tête n'a pas la place de montrer.
	'header.breadcrumb.more': 'Afficher le chemin complet',
	'header.breadcrumb.panel.aria': 'Chemin complet',
	'header.workspace.unknown': 'Aucun workspace accessible',
	'header.workspace.loading': 'Chargement du workspace',
	// CRM-161 T2.a (docs/SPEC-espace-courant.md §8.3, §15.4) : un slug d'adresse qui ne nomme aucun espace lu ; la
	// résolution d'une ancienne adresse.
	'espace.introuvable.titre': 'Espace introuvable',
	'espace.introuvable.corps':
		"Cette adresse désigne un espace que vous ne pouvez pas ouvrir, ou qui n'existe pas. Vérifiez le lien, ou ouvrez l'un de vos espaces.",
	'espace.introuvable.lien': 'Ouvrir mon premier espace',
	'espace.redirection.chargement': "Ouverture de l'espace",
	// CRM-161 T2.b (docs/DESIGN_SYSTEM.md §5.113) : le menu des espaces et la bascule annoncée.
	'espace.bascule': 'Vous êtes passé dans l’espace {espace}.',
	'espace.menu.bouton': 'Changer d’espace — {espace}',
	'espace.menu.bouton.nonLus': 'Changer d’espace — {espace} — des messages non lus dans un autre espace',
	'espace.menu.panneau': 'Vos espaces',
	'espace.menu.ligne.nonLu': '{espace} — 1 message non lu',
	'espace.menu.ligne.nonLus': '{espace} — {nombre} messages non lus',
	'espace.menu.section': 'Espaces',
	'header.auth.logout': 'Se déconnecter',
	'header.auth.logout.error': "La déconnexion n'a pas abouti. Réessayez.",

	// --- Cloche et panneau de notifications — CRM-064 tranche 3a -------------------------------
	// docs/SPEC-notifications.md §26 ; docs/DESIGN_SYSTEM.md §5.43.
	//
	// LE NOM ACCESSIBLE DE LA CLOCHE PORTE LE COMPTE EXACT, jamais la forme tronquée « 99+ » :
	// un chiffre dessiné sur une icône n'existe pas pour un lecteur d'écran (§5.43). L'accord se
	// fait par CLÉ et jamais par un gabarit paramétré — « 1 notifications » est faux (§10).
	'notifications.bell.none': 'Notifications — aucune non lue',
	'notifications.bell.one': 'Notifications — 1 non lue',
	'notifications.bell.many': 'Notifications — {compte} non lues',
	'notifications.bell.unknown': 'Notifications',
	'notifications.panel.aria': 'Vos notifications',
	'notifications.panel.title': 'Notifications',
	'notifications.panel.close': 'Fermer les notifications',
	'notifications.loading': 'Chargement de vos notifications',
	'notifications.empty': 'Aucune notification.',
	'notifications.empty.body': 'Vous serez prévenu ici lorsqu’on vous mentionnera dans une affaire.',
	'notifications.error.title': 'Notifications indisponibles',
	'notifications.error.body': 'Vos notifications n’ont pas pu être lues.',
	'notifications.error.retry': 'Réessayer',
	// LA TRONCATURE EST ÉCRITE, jamais laissée à deviner (§26.5, §5.43).
	'notifications.truncated': 'Les {compte} plus récentes.',
	// LE PROPOS N'EST PAS RENDU quand il n'est plus lisible : la ligne garde sa place, son affaire
	// et son lien, et ne dit NI que le propos a été supprimé NI qu'il est illisible (§24.3).
	'notifications.mention.author': '{auteur} vous a mentionné',
	'notifications.mention.anonymous': 'Vous avez été mentionné',
	'notifications.transfer.1': '{auteur} vous a transféré 1 mail',
	'notifications.transfer.n': '{auteur} vous a transféré {n} mails',
	'notifications.transfer.anonymous.1': 'Un membre vous a transféré 1 mail',
	'notifications.transfer.anonymous.n': 'Un membre vous a transféré {n} mails',
	'notifications.transfer.noSubject': '(sans objet)',
	'notifications.item.openMail': 'Ouvrir le mail {objet}',
	'notifications.item.open': 'Ouvrir {affaire}',
	'notifications.item.markRead': 'Marquer comme lue',
	'notifications.item.markUnread': 'Marquer comme non lue',
	// AUCUNE CLÉ « Non lue » : l'état de lecture est porté par le liseré du §5.43 ET par le nom
	// accessible des deux commandes ci-dessus, qui disent lequel des deux gestes elles portent. Une
	// troisième formulation du même fait divergerait au premier ajustement, et le contrôle de clés
	// mortes de ce dictionnaire l'a d'ailleurs dénoncée avant qu'elle ne soit rendue.
	// L'ISSUE « SANS EFFET » EST DITE, et elle n'affirme ni le refus ni la disparition — les deux
	// sont indistinguables (§26.4, docs/DESIGN_SYSTEM.md §5.40).
	'notifications.mark.noEffect':
		'Aucune notification n’a été modifiée. Vos droits ont peut-être changé depuis l’ouverture : rechargez la page.',
	'notifications.mark.error': 'La notification n’a pas pu être modifiée.',
	'identity.owner.aria': 'Responsable : {nom}',

	// --- Authentification ---------------------------------------------------------------
	// `CRM-092` — le SSO seule source d'identité : une seule action, des refus et des attentes
	// (docs/SPEC-session-sso.md §9.1, §9.2). L'adresse des attentes est interpolée, jamais concaténée.
	'auth.route.title': 'Se connecter',
	'auth.intro':
		"L'accès est réservé aux personnes inscrites par un administrateur de leur espace, avec un compte LeLabs vérifié.",
	'auth.error.network': "Le serveur n'a pas répondu. Vérifiez votre connexion, puis réessayez.",
	'auth.error.configuration': "La connexion n'est pas configurée sur ce déploiement.",
	'auth.loading': 'Restauration de votre session',
	'auth.sso.submit': 'Se connecter avec LeLabs',
	'auth.sso.submitting': 'Redirection vers LeLabs…',
	'auth.sso.returning': 'Connexion LeLabs en cours',
	'auth.sso.error.cancelled': 'La connexion LeLabs a été annulée.',
	'auth.sso.error.failed': "La connexion LeLabs n'a pas abouti. Recommencez depuis cet écran.",
	'auth.session.expired': 'Votre session a pris fin. Reconnectez-vous avec LeLabs.',
	'auth.wait.title': 'Accès en attente',
	'auth.wait.unverifiedAddress':
		"Votre adresse {adresse} n'est pas encore vérifiée auprès de LeLabs. Vérifiez-la depuis votre compte LeLabs, puis reconnectez-vous.",
	'auth.wait.verification':
		"Votre compte LeLabs {adresse} n'est pas encore vérifié. Un administrateur de LeLabs doit confirmer votre identité avant que le CRM vous ouvre ses espaces ; ce geste est humain et peut prendre du temps.",
	'auth.wait.workspace':
		"Aucun espace du CRM ne vous attend à l'adresse {adresse}. Demandez à un administrateur de votre espace de vous inscrire avec cette adresse, puis reconnectez-vous.",
	// INC-249, décision 593 : l'espace attend la personne, mais n'a pas encore d'administrateur.
	'auth.wait.administrator':
		"Un espace du CRM vous attend à l'adresse {adresse}, mais son administrateur ne s'y est pas encore connecté. Votre accès s'ouvrira dès qu'il l'aura fait : reconnectez-vous alors.",

	// --- Onglets ------------------------------------------------------------------------
	'tabs.aria': 'Channels du track courant',
	'tabs.empty': 'Aucun channel',
	'tabs.empty.hint': 'Les channels apparaîtront ici une fois un track ouvert.',
	// CRM-131 (docs/SPEC-channels.md §5.5, décision 868) : hors d'un track, à qui LIT des channels.
	'tabs.pick': 'Ouvrez un track pour voir ses channels',

	// --- Tracks -------------------------------------------------------------------------
	// Les libellés des tracks eux-mêmes sont des **données** et ne passent pas par ce
	// dictionnaire (docs/DESIGN_SYSTEM.md §10). Seul le vide est un texte d'interface.
	'tracks.empty.title': 'Aucun track',

	// --- Routes -------------------------------------------------------------------------
	'route.board.title': 'Board',
	'route.board.empty.title': 'Aucun board à afficher',
	// Corrigé par `CRM-020`, sur observation d'une capture. Le texte précédent affirmait
	// « Aucun track n'est accessible » alors que la barre latérale en listait trois : l'écran se
	// contredisait lui-même. Ce qui manque réellement pour ouvrir un board, ce sont les channels.
	'route.board.empty.body':
		"Un board affiche les cards d'un channel. Aucun channel n'est disponible dans cet espace de travail.",
	// CRM-129 (docs/SPEC-onboarding.md §4.2, décision 859) : l'accueil quand la personne LIT des channels.
	'route.board.pick.title': 'Choisissez un channel',
	'route.board.pick.body':
		"Un board affiche les affaires d'un channel. Ouvrez un track dans la barre latérale, puis l'un de ses channels.",
	'route.inbox.title': 'Inbox',
	// L'état vide « la messagerie n'est pas encore raccordée » de `CRM-007` est RETIRÉ : il ne
	// décrivait plus rien depuis que `CRM-057` livre l'écran, et une clé qui ment est pire qu'une
	// clé absente. Les états vides de l'inbox sont désormais ceux de chaque panneau.

	// --- Inbox globale — CRM-057, docs/DESIGN_SYSTEM.md §5.4 -----------------------------
	'inbox.folders.aria': 'Dossiers de la messagerie',
	'inbox.folders.title': 'Dossiers',
	'inbox.folders.unclassified': 'Non classés',
	'inbox.folders.empty.title': 'Aucun courrier rangé',
	// `CRM-111` T6.1 (§5.4) : les affaires ne se rangent plus sous leur track ; elles ont leur nœud, « Affaires ».
	'inbox.folders.empty.body': 'Les messages classés dans une affaire apparaîtront ici, sous « Affaires ».',
	'inbox.folders.cards': 'Affaires',
	'inbox.folders.expand': 'Déplier',
	'inbox.folders.collapse': 'Replier',
	'inbox.folders.unread.one': '1 message non lu',
	'inbox.folders.unread.many': '{n} messages non lus',
	'inbox.read.markAll': 'Tout marquer comme lu',
	// `CRM-156` T3 — la sélection et les actions groupées (docs/DESIGN_SYSTEM.md §5.109, docs/SPEC-mail-subsystem.md §32.6).
	// Les nombres s'accordent par clé (§10) ; la portée se compose de deux nombres accordés.
	'inbox.bulk.selectAll': 'Tout sélectionner',
	'inbox.bulk.deselect': 'Désélectionner',
	'inbox.bulk.case.fil': 'Sélectionner le fil {objet}',
	'inbox.bulk.case.message': 'Sélectionner le message {objet}',
	'inbox.bulk.compte.un': '1 fil sélectionné',
	'inbox.bulk.compte.plusieurs': '{n} fils sélectionnés',
	'inbox.bulk.compte.tout': 'Tout le filtre : {portee}',
	'inbox.bulk.compte.toutSansNombre': 'Tout le filtre',
	'inbox.bulk.compte.messages.un': '1 message sélectionné',
	'inbox.bulk.compte.messages.plusieurs': '{n} messages sélectionnés',
	'inbox.bulk.comptage': 'Comptage…',
	'inbox.bulk.comptage.erreur': 'Le nombre de messages n’a pas pu être lu.',
	'inbox.bulk.reessayer': 'Réessayer',
	'inbox.bulk.fils.un': '1 fil',
	'inbox.bulk.fils.plusieurs': '{n} fils',
	'inbox.bulk.messages.un': '1 message',
	'inbox.bulk.messages.plusieurs': '{n} messages',
	'inbox.bulk.portee': '{fils} ({messages})',
	'inbox.bulk.action.label': 'Action',
	'inbox.bulk.action.vide': 'Choisir une action',
	'inbox.bulk.groupe.lecture': 'Lecture',
	'inbox.bulk.groupe.classement': 'Classement',
	'inbox.bulk.groupe.pastilles': 'Pastilles',
	'inbox.bulk.groupe.sommeil': 'Sommeil',
	'inbox.bulk.groupe.suppression': 'Suppression',
	'inbox.bulk.option.mark_read': 'Marquer comme lu',
	'inbox.bulk.option.mark_unread': 'Marquer comme non lu',
	'inbox.bulk.option.classify': 'Classer dans une affaire',
	'inbox.bulk.option.unclassify': 'Retirer de l’affaire',
	'inbox.bulk.option.label_on': 'Poser une pastille',
	'inbox.bulk.option.label_off': 'Retirer une pastille',
	'inbox.bulk.option.reevaluate': 'Réévaluer les pastilles',
	'inbox.bulk.option.snooze': 'Mettre en sommeil',
	'inbox.bulk.option.wake': 'Réveiller',
	'inbox.bulk.option.delete_here': 'Supprimer ici',
	'inbox.bulk.option.delete_everywhere': 'Supprimer partout',
	'inbox.bulk.option.restore': 'Restaurer',
	'inbox.bulk.option.nonPermis': '{action} — non permis',
	'inbox.bulk.continuer': 'Continuer',
	'inbox.bulk.question.mark_read': 'Marquer comme lus {portee} ?',
	'inbox.bulk.question.mark_unread': 'Marquer comme non lus {portee} ?',
	'inbox.bulk.question.classify': 'Classer {portee} dans une affaire ?',
	'inbox.bulk.question.unclassify': 'Retirer {portee} de cette affaire ?',
	'inbox.bulk.question.label_on': 'Poser une pastille sur {portee} ?',
	'inbox.bulk.question.label_off': 'Retirer une pastille de {portee} ?',
	'inbox.bulk.question.reevaluate': 'Réévaluer les pastilles de {portee} ?',
	'inbox.bulk.question.snooze': 'Mettre en sommeil {portee} ?',
	'inbox.bulk.question.wake': 'Réveiller {portee} ?',
	'inbox.bulk.question.delete_here': 'Supprimer {portee} ici ?',
	'inbox.bulk.question.delete_everywhere': 'Supprimer {portee} partout ?',
	'inbox.bulk.question.restore': 'Restaurer {portee} ?',
	'inbox.bulk.consequence.delete_here':
		'Ils iront dans la corbeille de l’inbox, d’où vous pourrez les restaurer pendant {n} jours. Votre boîte mail les garde.',
	'inbox.bulk.consequence.delete_here.sansDuree':
		'Ils iront dans la corbeille de l’inbox, d’où vous pourrez les restaurer. Votre boîte mail les garde.',
	'inbox.bulk.consequence.delete_everywhere':
		'Ils iront dans la corbeille de l’inbox, d’où vous pourrez les restaurer pendant {n} jours, et dans la corbeille de la boîte mail qui les a reçus, d’où restaurer ne les ressortira pas.',
	'inbox.bulk.consequence.delete_everywhere.sansDuree':
		'Ils iront dans la corbeille de l’inbox, d’où vous pourrez les restaurer, et dans la corbeille de la boîte mail qui les a reçus, d’où restaurer ne les ressortira pas.',
	'inbox.bulk.consequence.unclassify': 'Rien n’est supprimé : les messages repasseront en non classés.',
	'inbox.bulk.consequence.sommeil': 'Le sommeil porte sur le fil entier, avec ses réponses.',
	'inbox.bulk.classify.sansAncre': 'Aucun message affiché ne permet de chercher une affaire.',
	'inbox.bulk.pastille.label': 'Pastille',
	'inbox.bulk.pastille.vide': 'Choisir une pastille',
	'inbox.bulk.pastille.archivee': '{nom} (archivée)',
	'inbox.bulk.annuler': 'Annuler',
	'inbox.bulk.traitement': 'Traitement…',
	'inbox.bulk.progression': '{traites} messages traités sur {total}',
	'inbox.bulk.rien': 'Aucun message ne répond à cette sélection.',
	'inbox.bulk.fait': 'Fait : {quantite}.',
	'inbox.bulk.refuses': '{n} refusés :',
	'inbox.bulk.refus.ligne': '{n} — {motif}',
	'inbox.bulk.refus.forbidden': 'vous n’avez pas le droit de faire ce geste sur ces messages',
	'inbox.bulk.refus.message_not_found': 'messages introuvables ou devenus illisibles',
	'inbox.bulk.refus.card_not_available': 'l’affaire n’accepte plus de messages',
	'inbox.bulk.refus.no_writable_mailbox': 'aucune boîte mail que vous pouvez écrire ne les contient',
	'inbox.bulk.refus.label_not_found': 'la pastille n’est pas de l’espace de ces messages',
	'inbox.bulk.refus.label_archived': 'la pastille est archivée',
	'inbox.bulk.refus.outbound_message': 'messages envoyés : ils ne sont pas évalués',
	'inbox.bulk.refus.thread_not_found': 'fils introuvables ou devenus illisibles',
	'inbox.bulk.refus.snooze_date_in_past': 'l’échéance est passée',
	'inbox.bulk.refus.snooze_date_required': 'aucune échéance choisie',
	'inbox.bulk.refus.unknown': 'refus non reconnu',
	'inbox.bulk.interrompu': 'Action interrompue : {traites} traités avant l’arrêt ; le reste n’a pas changé.',
	'inbox.bulk.fermer': 'Fermer',
	// `CRM-156` T4 — le filtre par expéditeur (docs/DESIGN_SYSTEM.md §5.109 bis).
	'inbox.sender.filter': 'Filtrer sur cet expéditeur',
	'inbox.sender.label': 'Expéditeur :',
	'inbox.sender.remove': 'Retirer le filtre',
	'inbox.sender.empty': 'Aucun message de « {adresse} » dans ce dossier.',
	'inbox.transfer.command': 'Transférer',
	'inbox.transfer.group': 'Transférer ce message',
	'inbox.transfer.member': 'Membre',
	'inbox.transfer.member.empty': 'Choisir un membre',
	'inbox.transfer.members.loading': 'Chargement des membres…',
	'inbox.transfer.members.error': 'Les membres de l’espace n’ont pas pu être lus.',
	'inbox.transfer.members.none': 'Aucun autre membre dans cet espace.',
	'inbox.transfer.cancel': 'Annuler',
	'inbox.transfer.confirm': 'Transférer',
	'inbox.transfer.done': 'Message transféré à {membre}.',
	'inbox.transfer.line': 'Transféré à {membre} par {auteur}, le {date}',
	'inbox.transfer.deleted': 'Compte supprimé',
	'inbox.transfer.remove': 'Retirer',
	'inbox.transfer.remove.label': 'Retirer le transfert à {membre}',
	'inbox.transfer.removed': 'Transfert retiré.',
	'inbox.transfer.error.read': 'Les transferts de ce message n’ont pas pu être lus.',
	'inbox.transfer.refus.introuvable': 'Ce message ou ce transfert n’existe plus.',
	'inbox.transfer.refus.interdit': 'Vous n’avez pas le droit de faire ce geste.',
	'inbox.transfer.refus.pas_membre': 'Cette personne n’est pas membre de l’espace du message.',
	'inbox.transfer.refus.soi_meme': 'Un message ne se transfère pas à soi-même.',
	'inbox.transfer.refus.reseau': 'Le serveur n’a pas pu être joint. Réessayez.',
	'inbox.transfer.refus.inconnu': 'Le geste a échoué. Réessayez.',
	'inbox.bulk.groupe.partage': 'Partage',
	'inbox.bulk.groupe.contacts': 'Contacts',
	'inbox.bulk.option.transfer': 'Transférer à un membre',
	'inbox.bulk.option.contacts': 'Créer des contacts',
	'inbox.bulk.question.transfer': 'Transférer {portee} à un membre ?',
	'inbox.bulk.refus.recipient_not_member': 'la personne choisie n’est pas membre de l’espace de ces messages',
	'inbox.bulk.refus.self_transfer': 'un message ne se transfère pas à soi-même',
	'inbox.block.command': 'Bloquer l’expéditeur',
	'inbox.block.question': 'Bloquer {adresse} ?',
	'inbox.block.impact.0':
		'Aucun mail reçu de cette adresse n’ira à la corbeille de l’inbox ; ses prochains mails y arriveront directement. On le débloque dans Réglages ▸ Expéditeurs bloqués.',
	'inbox.block.impact.1':
		'1 mail reçu de cette adresse ira à la corbeille de l’inbox, et ses prochains mails y arriveront directement. On le débloque dans Réglages ▸ Expéditeurs bloqués.',
	'inbox.block.impact.n':
		'{n} mails reçus de cette adresse iront à la corbeille de l’inbox, et ses prochains mails y arriveront directement. On le débloque dans Réglages ▸ Expéditeurs bloqués.',
	'inbox.block.impact.loading': 'Comptage des mails reçus de cette adresse…',
	'inbox.block.impact.error': 'Le nombre de mails reçus de cette adresse n’a pas pu être lu.',
	'inbox.block.continue': 'Continuer',
	'inbox.block.cancel': 'Annuler',
	'inbox.block.confirmQuestion': 'Confirmez le blocage de {adresse}.',
	'inbox.block.confirm': 'Bloquer {adresse}',
	'inbox.block.busy': 'Blocage…',
	'inbox.block.done.0': 'Fait : aucun mail mis à la corbeille.',
	'inbox.block.done.1': 'Fait : 1 mail mis à la corbeille.',
	'inbox.block.done.n': 'Fait : {n} mails mis à la corbeille.',
	'inbox.block.refus.forbidden': 'Seul un administrateur de l’espace bloque un expéditeur.',
	'inbox.block.refus.invalid': 'Cette adresse ne peut pas être bloquée.',
	'inbox.block.refus.reseau': 'Le serveur n’a pas pu être joint. Réessayez.',
	'inbox.block.refus.inconnu': 'Le blocage a échoué. Réessayez.',
	'inbox.contacts.legend': 'Expéditeurs inconnus de la sélection',
	'inbox.contacts.loading': 'Recherche des expéditeurs inconnus…',
	'inbox.contacts.error': 'Les expéditeurs de la sélection n’ont pas pu être lus.',
	'inbox.contacts.none': 'Tous les expéditeurs de la sélection sont déjà des contacts.',
	'inbox.contacts.case': 'Créer le contact {adresse}',
	'inbox.contacts.mails.1': '1 mail',
	'inbox.contacts.mails.n': '{n} mails',
	'inbox.contacts.name': 'Nom',
	'inbox.contacts.organization': 'Organisation',
	'inbox.contacts.organization.help': 'Une organisation de ce nom est reprise, sinon créée.',
	'inbox.contacts.create.1': 'Créer 1 contact',
	'inbox.contacts.create.n': 'Créer {n} contacts',
	'inbox.contacts.create.0': 'Créer des contacts',
	'inbox.contacts.busy': 'Création…',
	'inbox.contacts.bilan.crees.1': '1 contact créé',
	'inbox.contacts.bilan.crees.n': '{n} contacts créés',
	'inbox.contacts.bilan.ignores.1': '1 ignoré',
	'inbox.contacts.bilan.ignores.n': '{n} ignorés',
	'inbox.contacts.bilan.refuses.1': '1 refusé',
	'inbox.contacts.bilan.refuses.n': '{n} refusés',
	'inbox.contacts.bilan': '{crees} ; {ignores} ; {refuses}.',
	'inbox.contacts.refus.ligne': '{adresse} — {motif}',
	'inbox.contacts.panne': 'La création des contacts n’a pas pu aboutir. Réessayez.',
	'inbox.read.markRead': 'Marquer comme lu',
	'inbox.read.markUnread': 'Marquer comme non lu',
	'inbox.read.unreadPrefix': 'Non lu, ',
	'inbox.read.announce.read': 'Message marqué comme lu.',
	'inbox.read.announce.unread': 'Message marqué comme non lu.',
	'inbox.read.announce.all': 'Les fils affichés sont marqués comme lus.',
	'inbox.read.error.network': "Le serveur n'a pas répondu : l'état de lecture n'a pas changé.",
	'inbox.read.error.forbidden': "Votre session ne permet pas d'enregistrer la lecture : l'état n'a pas changé.",
	'inbox.read.error.unknown': "La lecture n'a pas pu être enregistrée : l'état n'a pas changé.",
	'inbox.list.title': 'Messages',
	'inbox.list.empty.title': 'Aucun message dans ce dossier',
	'inbox.list.empty.body': 'Rien à trier ici pour le moment.',
	'inbox.list.truncated': 'Seuls les 50 messages les plus récents sont affichés.',
	'inbox.list.unselected.title': 'Choisissez un dossier',
	'inbox.list.unselected.body': 'La liste des messages apparaîtra ici.',
	// Le GROUPEMENT en fils — CRM-081 tranche 2 f, docs/SPEC-cards.md §16.16,
	// docs/DESIGN_SYSTEM.md §5.4 bis.
	// LA LISTE ÉNUMÈRE DES FILS, et son nom accessible le dit : « Messages du dossier » décrivait
	// ce qu'elle énumérait avant le groupement, et le laisser aurait fait annoncer des messages là
	// où un lecteur d'écran parcourt des fils.
	'inbox.thread.list.aria': 'Fils du dossier',
	// UNE PHRASE ENTIÈRE EN NOM ACCESSIBLE, jamais le chiffre nu : un « 2 » lu seul ne dit pas ce
	// qu'il compte (docs/DESIGN_SYSTEM.md §5.4 bis). Le badge n'apparaît qu'au-delà de un, donc ce
	// libellé ne se lit jamais au singulier.
	'inbox.thread.count': '{n} messages dans ce fil',
	'inbox.thread.picker.title': 'Messages de ce fil',
	'inbox.thread.picker.aria': 'Choisir un message du fil',
	// Le sommeil d'un FIL dans l'inbox — CRM-081 tranche 2 e, docs/SPEC-cards.md §16.15,
	// docs/DESIGN_SYSTEM.md §5.3 septies.
	// LES MENTIONS NOMMENT LE FIL, ET NON L'AFFAIRE : un même refus se formule d'une seule façon,
	// mais il ne se trompe pas de sujet (§16.15.6).
	// `CRM-138` (docs/SPEC-cards.md §16.14.11, décisions 878 et 917) : les mots disent « message » ; le fil entier dort
	// toujours, et les annonces le disent par « avec ses réponses ».
	'inbox.sleep.filter': 'Afficher les messages en sommeil',
	// `CRM-141` T4 — les pastilles d'un mail dans l'inbox (docs/DESIGN_SYSTEM.md §5.103, docs/SPEC-mail-subsystem.md §31.7).
	'inbox.labels.more.aria': '{n} autres pastilles : {noms}',
	// @spec CRM-155 (docs/BACKLOG.md) T1, docs/DESIGN_SYSTEM.md §5.108 — les filtres rapides : le titre du bloc, le volet
	//       des archivées, son groupe, le vide à plusieurs pastilles
	'inbox.labels.filter': 'Filtrer par pastille',
	'inbox.labels.filter.all': 'Toutes les pastilles',
	'inbox.labels.filter.archivedPanel': 'Pastilles archivées ({n})',
	'inbox.labels.filter.archivedGroup': 'Pastilles archivées',
	'inbox.labels.filter.empty.title': 'Aucun message ne porte la pastille « {nom} » dans ce dossier.',
	'inbox.labels.filter.empty.titleMany': 'Aucun message ne porte l’une des pastilles {noms} dans ce dossier.',
	'inbox.labels.filter.empty.body': 'Choisissez « Toutes les pastilles » pour revoir tout le dossier.',
	// @spec CRM-159 (docs/BACKLOG.md) T2, docs/DESIGN_SYSTEM.md §5.111 — les pastilles cachées : la bascule, la mention des
	//       fils masqués sous la liste et dans la palette, la case et la mention des réglages
	'inbox.labels.filter.hidden': '{nom}, pastille cachée',
	'inbox.labels.filter.hiddenArchived': '{nom}, pastille cachée et archivée',
	'inbox.labels.hidden.one': '1 fil masqué ({nom})',
	'inbox.labels.hidden.many': '{n} fils masqués ({nom})',
	'search.hidden.one': '1 mail masqué ({nom})',
	'search.hidden.many': '{n} mails masqués ({nom})',
	'search.hidden.otherWorkspace.one': '1 mail masqué ({nom}, espace {espace})',
	'search.hidden.otherWorkspace.many': '{n} mails masqués ({nom}, espace {espace})',
	'inbox.labels.origin.llm': "posée par l'IA",
	'inbox.labels.origin.manual': 'posée à la main',
	'inbox.labels.origin.removed': 'retirée à la main',
	'inbox.labels.pill.origin': '{nom}, {origine}',
	'inbox.labels.pill.archivedOrigin': '{nom}, pastille archivée, {origine}',
	'inbox.labels.state.pending': "Pastilles en attente d'évaluation",
	'inbox.labels.state.failed': "Les pastilles n'ont pas pu être évaluées",
	'inbox.labels.reevaluate': 'Réévaluer les pastilles',
	'inbox.labels.reevaluate.done': 'Réévaluation demandée.',
	'inbox.labels.toggle': 'Pastilles',
	'inbox.labels.panel.legend': 'Pastilles de ce message',
	'inbox.labels.panel.close': 'Fermer',
	'inbox.labels.panel.empty': 'Aucune pastille active dans cet espace : elles se créent dans Réglages ▸ Pastilles des mails.',
	'inbox.labels.set.done': 'Pastille « {nom} » posée.',
	'inbox.labels.unset.done': 'Pastille « {nom} » retirée.',
	'inbox.labels.error.read': "Les pastilles de ce message n'ont pas pu être lues.",
	'inbox.labels.refus.message': "Ce message n'est plus accessible.",
	'inbox.labels.refus.forbidden': "Seuls les administrateurs et les business developers de l'espace posent ou retirent une pastille.",
	'inbox.labels.refus.pastille': "Cette pastille n'existe plus : rechargez la page.",
	'inbox.labels.refus.archivee': 'Cette pastille est archivée : elle ne se pose plus.',
	'inbox.labels.refus.envoye': "Un mail envoyé n'est pas évalué.",
	'inbox.labels.refus.reseau': "La demande n'a pas abouti. Vérifiez la connexion, puis réessayez.",
	'inbox.labels.refus.inconnu': 'La demande a échoué. Réessayez.',
	'inbox.sleep.empty.title': 'Tous les messages de ce dossier sont en sommeil',
	'inbox.sleep.empty.body':
		'Cochez « Afficher les messages en sommeil » pour les retrouver, ou choisissez un autre dossier.',
	'inbox.sleep.open': 'Mettre le message en sommeil',
	'inbox.sleep.wake': 'Réveiller le message',
	'inbox.sleep.announce.slept': 'Message mis en sommeil, avec ses réponses.',
	'inbox.sleep.announce.woken': 'Message réveillé, avec ses réponses.',
	// L'issue `refus` n'existe PAS ici, et c'est mesuré : `snooze_thread` n'oppose aucun
	// `forbidden`, aucun droit d'écriture n'étant défini sur un fil (§16.14.4).
	'inbox.sleep.refus.notfound': 'Ce message n’est plus disponible.',
	'inbox.sleep.refus.required': 'Une échéance est nécessaire.',
	'inbox.sleep.refus.past': 'L’échéance doit être future.',
	'inbox.sleep.refus.network': 'La demande n’a pas abouti : réessayez.',
	'inbox.sleep.refus.unknown': 'La demande a échoué.',
	'inbox.message.title': 'Message',
	'inbox.message.unselected.title': 'Aucun message ouvert',
	'inbox.message.unselected.body': 'Choisissez un message dans la liste pour le lire.',
	'inbox.message.from': 'De',
	'inbox.message.to': 'À',
	'inbox.message.cc': 'Copie',
	'inbox.message.received': 'Reçu le',
	'inbox.message.empty.body': 'Ce message ne comporte aucun texte.',
	// `INC-393` (docs/SPEC-mail-subsystem.md §38.7, docs/DESIGN_SYSTEM.md §5.120) : un message annoncé au-dessus de la borne d'import n'a pas de corps — le bloc d'avertissement le dit.
	'inbox.message.tooLarge.region': 'Message trop volumineux',
	'inbox.message.tooLarge.warning':
		"Ce message pèse {taille} : il dépasse la taille que le CRM importe. Son contenu et ses pièces jointes n'ont pas été conservés ; seuls ses en-têtes le sont. Ouvrez-le dans la boîte d'où il vient.",
	// `CRM-140` (docs/SPEC-mail-subsystem.md §30, docs/DESIGN_SYSTEM.md §5.100) : le HTML s'affiche dans un cadre isolé, et
	// la phrase « mise en forme retirée » disparaît avec la réduction qu'elle annonçait.
	'inbox.message.html.frameTitle': 'Contenu du message',
	'inbox.message.html.imagesBlocked':
		'Les images distantes de ce message sont bloquées : les afficher préviendrait l’expéditeur que vous l’avez ouvert.',
	'inbox.message.html.showImages': 'Afficher les images',
	'inbox.message.html.imagesShown': 'Images affichées pour ce message.',
	'inbox.message.html.preparing': 'Préparation du message…',
	'inbox.message.html.cidUnavailable': 'image intégrée indisponible',
	'inbox.message.card': 'Classé dans',
	'inbox.message.unclassified': 'Ce message n’est classé dans aucune affaire.',
	'inbox.attachments.title': 'Pièces jointes',
	'inbox.attachments.download': 'Télécharger',
	'inbox.attachments.status.pending': 'en cours d’analyse',
	'inbox.attachments.status.infected': 'écartée par l’antivirus',
	'inbox.attachments.status.skipped': 'non analysée',
	'inbox.attachments.status.unknown': 'statut d’analyse inconnu',
	// CRM-143 T4 — la pièce non analysée et son avertissement (docs/DESIGN_SYSTEM.md §5.95).
	'inbox.attachments.status.unscanned.unavailable': 'non analysée : antivirus indisponible',
	'inbox.attachments.status.unscanned.waiting': 'non analysée : analyse en attente',
	'inbox.attachments.status.tooLarge': 'non analysée : trop volumineuse, non conservée',
	'inbox.attachments.risk.open': 'Télécharger quand même',
	'inbox.attachments.risk.open.name': 'Télécharger quand même {nom}',
	'inbox.attachments.risk.region': 'Avertissement : {nom} n’a pas été analysé',
	'inbox.attachments.risk.warning':
		'Ce fichier n’a pas été analysé par l’antivirus : il peut contenir un logiciel malveillant. Ne l’ouvrez que si vous connaissez l’expéditeur et attendiez ce fichier.',
	'inbox.attachments.risk.confirm': 'Je comprends le risque, télécharger',
	'inbox.attachments.risk.confirming': 'Téléchargement…',
	'inbox.attachments.risk.cancel': 'Annuler',
	'inbox.attachments.risk.refus.introuvable': 'Cette pièce n’est plus disponible.',
	'inbox.attachments.risk.refus.infectee': 'L’antivirus a écarté cette pièce : elle ne se télécharge pas.',
	'inbox.attachments.risk.refus.en_cours': 'Cette pièce est en cours d’analyse : réessayez dans quelques minutes.',
	'inbox.attachments.risk.refus.non_conservee': 'Cette pièce, trop volumineuse, n’a pas été conservée.',
	'inbox.attachments.risk.refus.reseau': 'La confirmation n’a pas pu être envoyée : vérifiez votre connexion.',
	'inbox.attachments.risk.refus.inconnu': 'La confirmation n’a pas abouti.',
	'inbox.attachments.unavailable': 'Le lien de téléchargement n’a pas pu être obtenu.',
	// `CRM-074` T3 (docs/DESIGN_SYSTEM.md §5.80) : l’aperçu d’une pièce jointe et son texte extrait.
	'inbox.attachments.preview': 'Aperçu',
	'inbox.attachments.preview.name': 'Aperçu de {nom}',
	'inbox.attachments.download.name': 'Télécharger {nom}',
	'inbox.attachments.preview.close': 'Fermer l’aperçu',
	'inbox.attachments.preview.loading': 'Chargement de la pièce…',
	'inbox.attachments.preview.error': 'La pièce n’a pas pu être chargée.',
	'inbox.attachments.preview.retry': 'Réessayer',
	'inbox.attachments.text.title': 'Texte extrait',
	'inbox.attachments.text.region': 'Texte extrait de {nom}',
	'inbox.attachments.text.loading': 'Lecture du texte…',
	'inbox.attachments.text.error': 'Le texte n’a pas pu être lu.',
	'inbox.attachments.text.pending': 'Extraction en cours : le texte paraîtra dans quelques instants.',
	'inbox.attachments.text.empty': 'Aucun texte lisible : le document est sans doute numérisé.',
	'inbox.attachments.text.unsupported': 'Le contenu de ce fichier n’a pas pu être lu.',
	'inbox.attachments.text.failed': 'Le texte de ce fichier n’a pas pu être extrait.',
	'inbox.attachments.text.truncated': 'Texte tronqué aux 200 000 premiers caractères.',
	'inbox.attachments.text.copy': 'Copier le texte',
	'inbox.attachments.text.copied': 'Texte copié',
	'inbox.attachments.text.copyFailed': 'Le texte n’a pas pu être copié : il est sélectionné, copiez-le au clavier.',
	'inbox.classify.open': 'Classer dans une affaire',
	'inbox.classify.submit': 'Classer',
	'inbox.classify.cancel': 'Annuler',
	'inbox.classify.working': 'Classement…',
	// `CRM-137` (docs/DESIGN_SYSTEM.md §5.94) : le sélecteur cherchable et « Expéditeur connu ».
	'inbox.classify.known': 'Expéditeur connu',
	'inbox.classify.known.help.before': 'Seulement les affaires dont un contact porte l’adresse ',
	'inbox.classify.search': 'Rechercher une affaire',
	'inbox.classify.loading': 'Chargement des affaires',
	'inbox.classify.error': 'La liste des affaires n’a pas pu être lue.',
	'inbox.classify.retry': 'Réessayer',
	'inbox.classify.truncated': 'Les 50 premières affaires : affinez la recherche.',
	'inbox.classify.empty.known': '{adresse} n’est le contact d’aucune affaire.',
	'inbox.classify.empty.term': 'Aucune affaire ne correspond à « {terme} »',
	'inbox.classify.empty.all': 'Aucune affaire ne peut recevoir ce message.',
	'inbox.classify.widen': 'Voir toutes les affaires',
	'inbox.classify.widen.term': 'Chercher dans toutes les affaires',
	'inbox.classify.pill.known': 'Expéditeur connu',
	'inbox.classify.pill.known.aria': 'L’expéditeur est un contact de cette affaire',
	'inbox.classify.chosen': 'Affaire choisie : {titre}',
	'inbox.classify.chosen.path': 'Affaire choisie : {titre} — {chemin}',
	'inbox.classify.count.zero': 'Aucune affaire',
	'inbox.classify.count.one': '1 affaire',
	'inbox.classify.count.other': '{n} affaires',
	'inbox.classify.done': 'Message classé.',
	// --- « Seulement moi » — CRM-139, docs/SPEC-mail-subsystem.md §27.4, docs/DESIGN_SYSTEM.md §5.96 ---------------------
	'inbox.mine.label': 'Seulement moi',
	'inbox.mine.none': 'Aucune adresse d’expédition personnelle : tous les mails sont affichés.',
	'inbox.mine.none.link': 'Ajouter une adresse d’expédition',
	'inbox.mine.error': 'Vos adresses d’expédition n’ont pas pu être lues : tous les mails sont affichés.',
	'inbox.mine.retry': 'Réessayer',
	'inbox.mine.empty.title': 'Aucun message de ce dossier ne vous concerne',
	// CRM-160 (docs/SPEC-mail-subsystem.md §27.7, docs/DESIGN_SYSTEM.md §5.96 révisé) : la phrase nomme aussi les réponses
	// reçues dans une affaire, que la règle élargie de `concerns_me` retient.
	'inbox.mine.empty.body':
		'Seuls sont affichés les messages adressés à vos adresses d’expédition ou envoyés par elles, et les réponses reçues dans une affaire dont vous êtes responsable ou où vous avez écrit.',
	'inbox.mine.empty.action': 'Afficher tout le courrier',
	'inbox.classify.refus.forbidden': 'Vous ne pouvez pas classer ce message dans cette affaire.',
	'inbox.classify.refus.card_indisponible': 'Cette affaire est archivée ou en corbeille : elle ne reçoit pas de courrier.',
	'inbox.classify.refus.network': "Le classement n'a pas pu être envoyé. Vérifiez votre connexion, puis réessayez.",
	'inbox.classify.refus.unknown': "Le classement n'a pas abouti.",
	// --- Le RETRAIT d'un message de son affaire — CRM-055 tranche 2 -------------------------
	// docs/SPEC-mail-subsystem.md §16.5.5, docs/DESIGN_SYSTEM.md §5.3 quater.
	//
	// UN DICTIONNAIRE DISTINCT DE CELUI DU CLASSEMENT, ET C'EST LA LEÇON DE LA DÉCISION 535 :
	// réemployer « Vous ne pouvez pas classer ce message dans cette affaire » sur un RETRAIT
	// décrirait le geste inverse de celui qui vient d'être tenté. Un refus qui nomme mal le geste
	// est pire qu'un refus muet — il envoie l'utilisateur corriger ce qui n'est pas en cause.
	//
	// `card_indisponible` N'EST PAS TRADUIT ICI, ET C'EST VOULU : `unclassify_message` ne vise
	// aucune card — elle quitte celle où le message se trouve — et ne lève donc jamais `23514`.
	// Écrire une phrase pour un refus que la fonction ne rend pas inventerait un comportement.
	'inbox.unclassify.open': 'Retirer de l’affaire',
	'inbox.unclassify.confirm': 'Ce message quittera l’affaire ci-dessus. Rien n’est supprimé : il repassera dans les messages non classés.',
	'inbox.unclassify.consequence': 'S’il n’est arrivé dans aucune boîte que vous suivez, vous ne le verrez plus après ce retrait.',
	'inbox.unclassify.submit': 'Retirer',
	'inbox.unclassify.cancel': 'Annuler',
	'inbox.unclassify.working': 'Retrait…',
	'inbox.unclassify.refus.forbidden': 'Vous ne pouvez pas retirer ce message de cette affaire.',
	'inbox.unclassify.refus.network': "Le retrait n'a pas pu être envoyé. Vérifiez votre connexion, puis réessayez.",
	'inbox.unclassify.refus.unknown': "Le retrait n'a pas abouti.",
	// --- La SUGGESTION de classement — CRM-060 sous-tranche 2 bis --------------------------
	// docs/SPEC-contacts.md §8.8.5, docs/DESIGN_SYSTEM.md §5.4 ter.
	// LA RÈGLE EST ÉCRITE EN TOUTES LETTRES : la colonne `suggested_card_id` n'est écrite que par
	// la règle 3, et sans cette phrase l'utilisateur lirait un nom d'affaire sans savoir d'où il
	// sort — un indice dont on ignore l'origine ne se confirme pas, il se subit.
	'inbox.suggestion.title': 'Suggestion de classement',
	'inbox.suggestion.rule': 'L’expéditeur est un contact rattaché à cette affaire.',
	'inbox.suggestion.accept': 'Classer dans cette affaire',
	// --- Composition et réponse — CRM-058, docs/SPEC-mail-subsystem.md §19.6 --------------
	'health.title': 'Santé de l’affaire',
	'health.error': 'Les scores de santé n’ont pas pu être lus.',
	'health.momentum.short': 'Dynamique',
	'health.commercial.short': 'Santé',
	'health.momentum.detail': 'Détail de la dynamique',
	'health.commercial.detail': 'Détail de la santé commerciale',
	'health.badge.aria': '{libelle} {score} sur 100, {palier}',
	'health.tier.healthy': 'sain',
	'health.tier.watch': 'à surveiller',
	'health.tier.danger': 'en danger',
	'health.penalty.none': 'Aucune pénalité.',
	'health.penalty.stale_step': 'Étape figée depuis {jours} jours (seuil {seuil})',
	'health.penalty.next_action_overdue': 'Prochaine action en retard de {jours} jours',
	'health.penalty.next_action_missing': 'Aucune prochaine action',
	'health.penalty.no_contact_14': 'Aucun contact depuis {jours} jours',
	'health.penalty.no_contact_30': 'Aucun contact depuis {jours} jours',
	'health.signal.probability': 'Probabilité de l’étape',
	'health.signal.contact_freshness': 'Fraîcheur du dernier contact',
	'health.signal.next_action_timeliness': 'Ponctualité de la prochaine action',
	'health.signal.step_age': 'Ancienneté dans l’étape',
	'health.signal.value': '{note}/100, poids {poids} %',
	'health.signal.unknown': 'inconnu, poids {poids} % réparti',
	'envoi.open': 'Écrire un message',
	'envoi.reply': 'Répondre',
	'envoi.identity': 'Expédier depuis',
	'envoi.identity.empty':
		"Aucune adresse d'expédition ne vous est attribuée : déclarez la vôtre dans Réglages ▸ Identités d'expédition.",
	'envoi.identity.choose': 'Choisir une adresse',
	'envoi.to': 'Destinataires',
	'envoi.to.placeholder': 'adresse@exemple.fr, autre@exemple.fr',
	'envoi.subject': 'Objet',
	'envoi.body': 'Message',
	'envoi.submit': 'Mettre en file',
	'envoi.sending': 'Mise en file…',
	'envoi.cancel': 'Annuler',
	// « MIS EN FILE », ET NON « ENVOYÉ » : le worker n'a pas encore parlé, et annoncer une remise
	// qui n'a pas eu lieu serait une simulation de succès.
	'envoi.file': 'Message mis en file : il partira à la prochaine passe d’envoi.',
	'envoi.file.aria': 'Confirmation d’envoi',
	'envoi.replyto.hint': "Les réponses reviendront dans cette affaire, quelle que soit l'adresse de votre correspondant.",
	'envoi.refus.forbidden': "Vous ne pouvez pas écrire au nom de cette affaire, ou emprunter cette adresse d'expédition.",
	// @spec CRM-157 (docs/BACKLOG.md) T2, docs/SPEC-mail-subsystem.md §33.3, §33.4 — les refus d'envoi dits en clair, un par
	//       cause, et l'avertissement de l'espace sans domaine
	'envoi.refus.domaine':
		'Aucun mail ne peut partir de cet espace pour l’instant : il n’a pas de domaine d’adresses d’affaire, et les réponses ne reviendraient nulle part. Un super-administrateur le règle dans Plateforme ▸ Espaces.',
	'envoi.refus.affaire':
		'Cette affaire ne peut plus envoyer de mail : elle est en corbeille, n’est rangée dans aucun channel actif, ou appartient à un autre espace que l’adresse d’expédition choisie.',
	'envoi.refus.destinataire': 'Ajoutez au moins un destinataire.',
	'envoi.refus.corps': 'Le message est vide : écrivez-le avant de l’envoyer.',
	'envoi.refus.invalide': 'Le message a été refusé par le CRM. Vérifiez-le, puis réessayez.',
	'envoi.domaine.absent':
		'Aucun mail ne peut partir de cet espace pour l’instant : il n’a pas de domaine d’adresses d’affaire, et les réponses ne reviendraient nulle part. Vous pouvez rédiger ; «\u00a0Mettre en file\u00a0» s’activera une fois le domaine réglé.',
	'envoi.domaine.lien': 'Régler le domaine de l’espace',
	'envoi.domaine.qui': 'Un super-administrateur le règle dans Plateforme ▸ Espaces.',
	'envoi.refus.quota': "Cette adresse d'expédition a atteint son plafond du jour.",
	'envoi.refus.network': "Le message n'a pas pu être mis en file. Vérifiez votre connexion, puis réessayez.",
	'envoi.refus.unknown': "Le message n'a pas pu être mis en file.",
	'envoi.refus.piece': "Une pièce jointe n'est plus disponible : retirez-la, puis joignez-la de nouveau.",
	'envoi.refus.plafond': 'Les pièces jointes dépassent le plafond : 10 fichiers et 10 Mo au total.',
	'envoi.bcc': 'Copie cachée (Cci)',
	'envoi.bcc.add': 'Ajouter Cci',
	'envoi.bcc.hint': 'Ces adresses reçoivent le message sans que les autres destinataires le sachent. Elles restent visibles dans l’affaire.',
	'envoi.attach': 'Joindre des fichiers',
	'envoi.pieces.aria': 'Pièces jointes',
	'envoi.pieces.depot': 'Envoi du fichier…',
	'envoi.pieces.refuse': 'Fichier refusé',
	'envoi.pieces.retirer': 'Retirer {nom}',
	'envoi.pieces.total.one': '1 fichier, {taille} sur {max}',
	'envoi.pieces.total.many': '{n} fichiers, {taille} sur {max}',
	'inbox.message.bcc': 'Cci',
	'envoi.pieces.plafond.nombre': 'Retirez des fichiers : {max} au plus par message.',
	'envoi.pieces.plafond.taille': 'Retirez des fichiers : {max} au plus au total.',
	'envoi.pieces.attente': 'Attendez la fin de l’envoi des fichiers.',
	// `CRM-144` T3 — l'outbox (docs/DESIGN_SYSTEM.md §5.98, docs/SPEC-mail-subsystem.md §28.6 et §28.7).
	'outbox.groupe': 'Envois',
	'outbox.dossier.file': 'En file',
	'outbox.dossier.envoyes': 'Envoyés',
	'outbox.dossier.echecs': 'Échecs',
	'outbox.dossier.aria.one': '{dossier} : 1 envoi',
	'outbox.dossier.aria.many': '{dossier} : {n} envois',
	'outbox.dossier.aria.lecture': '{dossier}',
	'outbox.liste.vide.file': 'Aucun envoi en file.',
	'outbox.liste.vide.envoyes': 'Aucun envoi pour le moment.',
	'outbox.liste.vide.echecs': 'Aucun échec d’envoi.',
	'outbox.liste.erreur': 'Les envois n’ont pas pu être lus.',
	'outbox.liste.plus': 'Afficher plus',
	'outbox.liste.prochainPassage': 'au prochain passage',
	'outbox.liste.prevu': 'Départ prévu {date}',
	'outbox.liste.envoyeLe': 'Envoyé le {date}',
	'outbox.liste.echecLe': 'Échec le {date}',
	'outbox.liste.enCours': 'En cours d’envoi',
	'outbox.liste.essais.one': '1 essai — {motif}',
	'outbox.liste.essais': '{n} essais — {motif}',
	'outbox.liste.par': 'par {auteur}',
	'outbox.retour': 'Retour aux envois',
	'outbox.detail.titre': 'Envoi',
	'outbox.detail.aucun.titre': 'Aucun envoi sélectionné',
	'outbox.detail.aucun.corps': 'Choisissez un envoi dans la liste pour le voir.',
	'outbox.detail.introuvable': 'Cet envoi n’est plus dans ce dossier.',
	'outbox.detail.destinataires': 'Destinataires',
	'outbox.detail.copie': 'Copie',
	'outbox.detail.copieCachee': 'Copie cachée',
	'outbox.detail.expediteur': 'Expédié depuis',
	'outbox.detail.auteur': 'Auteur',
	'outbox.detail.affaire': 'Affaire',
	'outbox.detail.prevu': 'Départ prévu',
	'outbox.detail.envoyeLe': 'Envoyé le',
	'outbox.detail.echecLe': 'Échec le',
	'outbox.detail.motif': 'Motif',
	'outbox.detail.essais': 'Essais',
	'outbox.detail.inconnu': 'Inconnu',
	'outbox.annuler': 'Annuler l’envoi',
	'outbox.annuler.question': 'Annuler l’envoi de « {objet} » ? Le message ne partira pas.',
	'outbox.annuler.confirmer': 'Annuler l’envoi',
	'outbox.annuler.garder': 'Garder en file',
	'outbox.annuler.enCours': 'Annulation…',
	'outbox.annule': 'Envoi annulé',
	'outbox.reessayer': 'Réessayer',
	'outbox.reessayer.enCours': 'Remise en file…',
	'outbox.reessaye': 'Envoi remis en file',
	'outbox.enCours.phrase': 'Ce message est en cours d’envoi : il ne peut plus être annulé.',
	'outbox.incertain.phrase': 'Un premier essai a été interrompu : le message a pu partir. Il ne peut pas être annulé.',
	'outbox.motifLectureSeule':
		'Vous pouvez consulter cet envoi. Seuls son auteur et les administrateurs de l’espace qui modifient l’affaire peuvent l’annuler ou le réessayer.',
	'outbox.refus.parti': 'Ce message est déjà parti.',
	'outbox.refus.en_cours': 'Ce message est en cours d’envoi : il ne peut plus être annulé.',
	'outbox.refus.deja_annule': 'Cet envoi a déjà été annulé.',
	'outbox.refus.en_echec': 'Cet envoi est en échec : il n’y a rien à annuler.',
	'outbox.refus.deja_en_file': 'Cet envoi est déjà en file.',
	'outbox.refus.incertain': 'Un premier essai a été interrompu : le message a pu partir. Il ne peut pas être annulé.',
	'outbox.refus.introuvable': 'Cet envoi est introuvable.',
	'outbox.refus.refuse': 'Vous ne pouvez pas annuler ni réessayer cet envoi.',
	'outbox.refus.affaire_indisponible': 'L’affaire de cet envoi n’accepte plus d’envoi : archivée, en corbeille ou sans adresse.',
	'outbox.refus.quota': 'Le quota d’envoi du jour de cette adresse est atteint. Réessayez demain.',
	'outbox.refus.reseau': 'Le serveur n’a pas pu être joint. Réessayez.',
	'outbox.refus.inconnu': 'Le geste a échoué pour une raison inconnue.',
	'outbox.motif.auth_failed': 'le serveur d’envoi a refusé l’identifiant ou le mot de passe',
	'outbox.motif.tls_failed': 'la connexion sécurisée au serveur d’envoi a échoué',
	'outbox.motif.timeout': 'le serveur d’envoi n’a pas répondu à temps',
	'outbox.motif.host_unreachable': 'le serveur d’envoi est injoignable',
	'outbox.motif.connection_refused': 'le serveur d’envoi a refusé la connexion',
	'outbox.motif.protocol_error': 'le serveur d’envoi a répondu de façon inattendue',
	'outbox.motif.quota_exceeded': 'le quota d’envoi du jour de cette adresse était atteint',
	'outbox.motif.credentials_missing': 'le mot de passe de l’adresse d’expédition n’est pas enregistré',
	'outbox.motif.storage_unavailable': 'les pièces jointes n’ont pas pu être lues',
	'outbox.motif.attachment_infected': 'une pièce jointe a été écartée par l’antivirus',
	'outbox.motif.attachment_missing': 'une pièce jointe n’est plus disponible',
	'outbox.motif.worker_interrompu': 'un premier essai a été interrompu',
	'outbox.motif.inconnu': 'cause non reconnue',
	'timeline.event.mail_cancelled': 'Envoi annulé',
	// `CRM-138` T3 (docs/DESIGN_SYSTEM.md §5.102) : famille Discussion, des faits neutres.
	'timeline.event.mail_deleted': 'Message effacé',
	'timeline.event.mail_restored': 'Message restauré',
	// `CRM-128` T4 — les mails préparés (docs/DESIGN_SYSTEM.md §5.90). Ils ne sont jamais dits « envoyés ».
	'mailsPrepares.entree': 'Mails préparés',
	'mailsPrepares.entree.aria.one': 'Mails préparés : 1 en attente de relecture',
	'mailsPrepares.entree.aria.many': 'Mails préparés : {n} en attente de relecture',
	'mailsPrepares.liste.vide': 'Aucun mail préparé en attente.',
	'mailsPrepares.origine.mcp': 'Préparé par l’assistant',
	'mailsPrepares.origine.web': 'Préparé dans le CRM',
	'mailsPrepares.relecture.titre': 'Relecture',
	'mailsPrepares.retour': 'Retour aux mails préparés',
	'mailsPrepares.relecture.aucun.titre': 'Aucun mail préparé ouvert',
	'mailsPrepares.relecture.aucun.corps': 'Choisissez un mail préparé dans la liste pour le relire.',
	'mailsPrepares.relecture.consigne':
		'Ce mail n’est pas envoyé. Relisez-le, modifiez-le si besoin, puis mettez-le en file d’envoi.',
	'mailsPrepares.copie': 'Copie',
	'mailsPrepares.ecarter': 'Écarter',
	'mailsPrepares.ecarter.question': 'Écarter ce mail préparé ? Il ne sera jamais envoyé.',
	'mailsPrepares.ecarter.confirmer': 'Écarter le mail',
	'mailsPrepares.ecarter.enCours': 'Écart…',
	'mailsPrepares.ecarte': 'Mail préparé écarté.',
	'mailsPrepares.refus.plusEnAttente': 'Ce mail préparé n’est plus en attente : il a été envoyé ou écarté.',
	'mailsPrepares.refus.plusEnAttente.titre': 'Ce mail préparé n’est plus en attente.',
	'mailsPrepares.fiche.titre': 'Mail préparé, à relire',
	'mailsPrepares.fiche.relire': 'Relire et envoyer',
	'mailsPrepares.fiche.relire.aria': 'Relire et envoyer le mail préparé « {objet} »',
	'envoi.refus.incomplet': 'Choisissez une adresse d’expédition, au moins un destinataire, et écrivez un message.',

	'inbox.error.title': 'Messagerie indisponible',
	'inbox.back.folders': 'Retour aux dossiers',
	// `CRM-148` (docs/DESIGN_SYSTEM.md §5.58, « Épinglée ») : la croix et le texte d'une infobulle de description épinglée.
	'infobulle.fermer': 'Fermer la description de {titre}',
	'infobulle.texte': 'Description de {titre}',
	// `CRM-138` T3 — effacer le message ouvert, la corbeille de l'inbox, restaurer (docs/SPEC-mail-subsystem.md §29 ;
	// docs/DESIGN_SYSTEM.md §5.102). La durée est LUE EN BASE (`trash_retention_days()`), jamais écrite ici.
	// `CRM-151` (§29.11, docs/DESIGN_SYSTEM.md §5.102 révisé ; décisions 928 et 934) : « Supprimer ici » et « Supprimer
	// partout » remplacent « Effacer » ; la corbeille et le fil de l'affaire gardent « effacé ».
	'inbox.delete.here': 'Supprimer ici',
	'inbox.delete.everywhere': 'Supprimer partout',
	'inbox.delete.confirm.group': 'Supprimer ce message',
	// Espaces insécables autour des guillemets et fine insécable avant « ? » : vu en capture à 900 px, le « ? » partait
	// seul sur sa ligne après un objet long (`CRM-138`).
	'inbox.delete.confirm.question.here': 'Supprimer «\u00a0{objet}\u00a0» ici\u202f?',
	'inbox.delete.confirm.question.everywhere': 'Supprimer «\u00a0{objet}\u00a0» partout\u202f?',
	'inbox.delete.confirm.effect.here':
		"Il ira dans la corbeille de l'inbox, d'où vous pourrez le restaurer pendant {n} jours. Votre boîte mail le garde.",
	'inbox.delete.confirm.effect.hereUnknown':
		"Il ira dans la corbeille de l'inbox, d'où vous pourrez le restaurer. Votre boîte mail le garde.",
	'inbox.delete.confirm.effect.everywhere':
		"Il ira dans la corbeille de l'inbox, d'où vous pourrez le restaurer pendant {n} jours, et dans la corbeille de la boîte mail qui l'a reçu, d'où restaurer ne le ressortira pas.",
	'inbox.delete.confirm.effect.everywhereUnknown':
		"Il ira dans la corbeille de l'inbox, d'où vous pourrez le restaurer, et dans la corbeille de la boîte mail qui l'a reçu, d'où restaurer ne le ressortira pas.",
	'inbox.delete.confirm.skip': 'Ne plus demander pendant 1 heure',
	'inbox.trash.confirm.cancel': 'Annuler',
	'inbox.delete.confirm.pending': 'Suppression…',
	'inbox.delete.suspended': 'Sans confirmation jusqu’à {heure}',
	'inbox.delete.ask': 'Redemander',
	'inbox.delete.announce.here': 'Message supprimé ici.',
	'inbox.delete.announce.everywhere': 'Message supprimé partout.',
	'inbox.trash.refus.introuvable': "Ce message n'est plus disponible.",
	'inbox.trash.refus.refuse': 'Vous ne pouvez pas effacer ce message.',
	'inbox.trash.refus.aucune_boite':
		'Vous ne pouvez écrire aucune boîte où figure ce message : effacez-le sans cocher la case.',
	'inbox.trash.refus.reseau': "Le serveur n'a pas répondu : le message n'a pas été effacé.",
	'inbox.trash.refus.inconnu': "Le message n'a pas pu être effacé.",
	'inbox.trash.folder': 'Corbeille',
	'inbox.trash.folder.aria.lecture': 'Corbeille',
	'inbox.trash.folder.aria.one': 'Corbeille : 1 message',
	'inbox.trash.folder.aria.many': 'Corbeille : {n} messages',
	'inbox.trash.retention': 'Un message reste {n} jours dans la corbeille, puis il est effacé définitivement.',
	'inbox.trash.personal': 'Vous voyez les messages que vous avez effacés.',
	'inbox.trash.empty': 'La corbeille est vide.',
	'inbox.trash.error': "La corbeille n'a pas pu être lue.",
	'inbox.trash.list.aria': 'Messages de la corbeille',
	'inbox.trash.deletedBy': 'Effacé le {date} par {auteur}',
	'inbox.trash.unknownAuthor': 'Auteur inconnu',
	'inbox.trash.purgeOn': 'Effacement définitif le {date}',
	'inbox.trash.unknownDate': 'Inconnue',
	'inbox.trash.move.done': 'Déplacé dans la corbeille de la boîte',
	'inbox.trash.move.pending': 'Déplacement en attente',
	'inbox.trash.move.failed': 'Déplacement impossible : {motif}',
	'inbox.trash.motif.no_trash_folder': "la boîte n'annonce aucun dossier corbeille",
	'inbox.trash.motif.move_unsupported': 'le serveur de la boîte ne sait pas déplacer un message',
	'inbox.trash.motif.account_not_found': "la boîte n'est plus configurée",
	'inbox.trash.motif.auth_failed': 'la connexion à la boîte a été refusée',
	'inbox.trash.motif.timeout': "la boîte n'a pas répondu à temps",
	'inbox.trash.motif.tls_failed': 'la connexion sécurisée à la boîte a échoué',
	'inbox.trash.motif.connection_failed': 'la boîte est injoignable',
	'inbox.trash.motif.inconnu': 'cause non reconnue',
	'inbox.trash.restore': 'Restaurer',
	'inbox.trash.restore.aria': 'Restaurer « {objet} »',
	'inbox.trash.restore.pending': 'Restauration…',
	'inbox.trash.announce.restored': 'Message restauré.',
	'inbox.trash.restore.refus.introuvable': "Ce message n'est plus dans la corbeille.",
	'inbox.trash.restore.refus.refuse': 'Vous ne pouvez pas restaurer ce message.',
	'inbox.trash.restore.refus.reseau': "Le serveur n'a pas répondu : le message n'a pas été restauré.",
	'inbox.trash.restore.refus.inconnu': "Le message n'a pas pu être restauré.",
	'inbox.back.list': 'Retour aux messages',
	// --- Carnet de contacts — CRM-060, docs/SPEC-contacts.md §10 ------------------------
	'route.contacts.title': 'Contacts',
	'contacts.aria': 'Carnet de contacts',
	'contacts.table.aria': 'Contacts de l’espace de travail',
	'contacts.table.name': 'Nom',
	'contacts.table.organization': 'Organisation',
	'contacts.table.role': 'Fonction',
	'contacts.table.email': 'Email',
	'contacts.table.phone': 'Téléphone',
	'contacts.empty.title': 'Aucun contact pour le moment',
	'contacts.empty.body':
		'Les personnes avec qui vos affaires se traitent apparaîtront ici, avec leur organisation.',
	'contacts.error.title': 'Le carnet n’a pas pu être chargé',
	'contacts.error.body':
		'La lecture des contacts a échoué. Vérifiez votre connexion, puis réessayez.',
	'contacts.error.retry': 'Réessayer',
	'contacts.noWorkspace.title': 'Aucun espace de travail',
	'contacts.noWorkspace.body':
		'Connectez-vous à un espace de travail pour consulter son carnet de contacts.',

	// --- Création d'un contact — CRM-060 tranche 4e, docs/SPEC-contacts.md §14 ----------
	'contacts.creation.open': 'Nouveau contact',
	'contacts.creation.title': 'Nouveau contact',
	'contacts.creation.name': 'Nom',
	'contacts.creation.organization': 'Organisation',
	'contacts.creation.organization.none': 'Aucune organisation',
	'contacts.creation.organization.loading': 'Chargement…',
	'contacts.creation.organization.error': 'La liste des organisations n’a pas pu être lue.',
	'contacts.creation.organization.retry': 'Relire la liste',
	'contacts.creation.organization.empty':
		'Aucune organisation n’existe encore dans cet espace de travail.',
	'contacts.creation.role': 'Fonction',
	'contacts.creation.email': 'Email',
	'contacts.creation.phone': 'Téléphone',
	'contacts.creation.submit': 'Créer le contact',
	'contacts.creation.cancel': 'Annuler',
	'contacts.creation.nameRequired': 'Le nom est obligatoire.',
	'contacts.creation.refus.interdit':
		'Votre rôle ne permet pas de créer un contact dans cet espace de travail.',
	'contacts.creation.refus.doublon': 'Un contact porte déjà cette adresse email.',
	'contacts.creation.refus.organisation':
		'Cette organisation n’existe plus. Relisez la liste et choisissez-en une autre.',
	'contacts.creation.refus.saisie': 'Une des valeurs saisies n’a pas la forme attendue.',
	'contacts.creation.refus.indisponible': 'Le contact n’a pas pu être créé. Réessayez.',

	// --- Fiche d'organisation — CRM-060 tranche 4b, docs/SPEC-contacts.md §11 -----------
	'organization.route.title': 'Organisation',
	'organization.aria': 'Fiche d’organisation',
	'organization.details.aria': 'Caractéristiques de l’organisation',
	'organization.field.domain': 'Domaine',
	'organization.field.website': 'Site web',
	'organization.website.newTab': 'Ouvre un nouvel onglet',
	'organization.contacts.title': 'Contacts',
	// CRM-146 T2 : le bloc « Recettes avec cette organisation » (docs/SPEC-recettes.md §12.5, docs/DESIGN_SYSTEM.md §5.97).
	'organization.revenues.title': 'Recettes avec cette organisation',
	'organization.revenues.aria': 'Prévu et réel des recettes avec cette organisation, par devise',
	'organization.revenues.column.currency': 'Devise',
	'organization.revenues.column.estimated': 'Prévu',
	'organization.revenues.column.actual': 'Réel',
	'organization.revenues.column.progress': 'Réel sur prévu',
	'organization.revenues.percent': '{n} %',
	'organization.revenues.cards.one':
		'{n} affaire compte pour cette organisation : celle dont un contact rattaché en fait partie.',
	'organization.revenues.cards.many':
		'{n} affaires comptent pour cette organisation : celles dont un contact rattaché en fait partie.',
	'organization.revenues.shared.one': 'Dont {n} compte aussi pour une autre organisation.',
	'organization.revenues.shared.many': 'Dont {n} comptent aussi pour une autre organisation.',
	'organization.revenues.withoutActual.one': '{n} ligne de recette sans réel saisi.',
	'organization.revenues.withoutActual.many': '{n} lignes de recette sans réel saisi.',
	'organization.revenues.scope': 'Les affaires que vous lisez, hors corbeille.',
	'organization.revenues.empty.title': 'Aucune recette prévue avec cette organisation.',
	'organization.revenues.empty.body':
		'Les recettes se prévoient sur la fiche d’une affaire dont un contact de l’organisation fait partie.',
	'organization.revenues.error.title': 'Les recettes n’ont pas pu être chargées',
	'organization.revenues.error.body': 'La lecture des recettes a échoué. Vérifiez votre connexion, puis réessayez.',
	'organization.revenues.error.retry': 'Réessayer',
	'organization.contacts.aria': 'Contacts de cette organisation',
	'organization.contacts.empty.title': 'Aucun contact rattaché',
	'organization.contacts.empty.body':
		'Aucun contact du carnet n’est rattaché à cette organisation pour le moment.',
	'organization.notFound.title': 'Organisation introuvable',
	'organization.notFound.body':
		'Cette organisation n’existe pas, ou elle ne vous est pas accessible.',
	'organization.notFound.action': 'Revenir au carnet',
	'organization.error.title': 'La fiche n’a pas pu être chargée',
	'organization.error.body':
		'La lecture de l’organisation a échoué. Vérifiez votre connexion, puis réessayez.',
	'organization.error.retry': 'Réessayer',
	'organization.noWorkspace.title': 'Aucun espace de travail',
	'organization.noWorkspace.body':
		'Connectez-vous à un espace de travail pour consulter ses organisations.',

	// --- Fiche d'un contact — CRM-060 tranche 4f, docs/SPEC-contacts.md §15 -------------
	// Le RÔLE d'un rattachement n'est PAS traduit — c'est une valeur métier libre que la base
	// n'énumère pas (§2.3), au même titre qu'un libellé de track.
	'contact.route.title': 'Contact',
	'contact.aria': 'Fiche de contact',
	'contact.details.aria': 'Caractéristiques du contact',
	'contact.field.role': 'Fonction',
	'contact.field.organization': 'Organisation',
	'contact.field.email': 'Email',
	'contact.field.phone': 'Téléphone',
	'contact.deals.title': 'Affaires',
	'contact.deals.aria': 'Affaires de ce contact',
	'contact.deals.table.deal': 'Affaire',
	'contact.deals.table.role': 'Rôle dans l’affaire',
	'contact.deals.table.state': 'État',
	'contact.deals.archived': 'Archivée',
	'contact.deals.empty.title': 'Aucune affaire',
	'contact.deals.empty.body':
		'Ce contact n’est rattaché à aucune affaire qui vous soit accessible.',
	// Sous-tranche 4h — le rattachement d'une affaire depuis la fiche (docs/SPEC-contacts.md §17).
	'contact.attach.action': 'Rattacher à une affaire',
	'contact.attach.deal': 'Affaire',
	'contact.attach.dealPlaceholder': 'Choisir une affaire',
	// La mention d'archivage est un TEXTE dans le libellé de l'option : une `option` native
	// n'admet ni icône ni pilule, et le §1 du design system interdit qu'une couleur porte seule
	// une information (docs/SPEC-contacts.md §17.3, docs/DESIGN_SYSTEM.md §5.26).
	'contact.attach.dealArchived': '{titre} (archivée)',
	'contact.attach.role': 'Rôle dans l’affaire (facultatif)',
	'contact.attach.roleHelp':
		'Par exemple : décideur, prescripteur, contact technique. Laissez vide si vous ne savez pas.',
	'contact.attach.submit': 'Rattacher',
	'contact.attach.cancel': 'Annuler',
	'contact.attach.pending': 'Rattachement…',
	'contact.attach.loading': 'Chargement…',
	'contact.attach.noneAvailable':
		'Aucune affaire accessible à rattacher : soit cet espace de travail n’en contient aucune que vous puissiez lire, soit ce contact est déjà rattaché à toutes.',
	'contact.attach.list.error': 'La liste des affaires n’a pas pu être chargée.',
	'contact.attach.list.retry': 'Réessayer',
	'contact.attach.refus.alreadyAttached':
		'Ce contact est déjà rattaché à cette affaire. Choisissez-en une autre.',
	// Un même texte pour le droit manquant ET pour l'affaire disparue : les deux rendent 403 et
	// sont indistinguables par construction (docs/SPEC-contacts.md §17.4, mesures 9 et 12).
	'contact.attach.refus.forbidden':
		'Le rattachement a été refusé. Vous n’avez peut-être pas le droit de modifier cette affaire, ou elle n’est plus accessible. Rechargez la liste pour voir son état réel.',
	'contact.attach.refus.network':
		'Le rattachement n’a pas pu être envoyé. Vérifiez votre connexion, puis réessayez.',
	'contact.attach.refus.unknown': 'Le rattachement a échoué. Réessayez dans un instant.',
	// Sous-tranche 4i — le détachement d'une affaire depuis la fiche (docs/SPEC-contacts.md §18).
	'contact.detach.column': 'Commandes',
	'contact.detach.action': 'Détacher',
	// LA CONFIRMATION NOMME L'AFFAIRE, ET NON LE CONTACT (docs/SPEC-contacts.md §18.6) : c'est le
	// §12.6 retourné, le contact étant ici le décor — on lit sa fiche — et l'affaire la variable.
	'contact.detach.confirm.title': 'Détacher ce contact de « {titre} » ?',
	'contact.detach.confirm.body':
		'Le rattachement sera retiré, ainsi que le rôle du contact dans cette affaire. Vous pourrez le rattacher de nouveau, mais le rôle devra être ressaisi.',
	'contact.detach.confirm.action': 'Détacher',
	'contact.detach.cancel': 'Annuler',
	'contact.detach.pending': 'Détachement…',
	// LA TROISIÈME ISSUE, QUI N'EST NI UN SUCCÈS NI UNE ERREUR (docs/SPEC-contacts.md §18.3,
	// mesures 2 et 3) : la clause `USING` rend la ligne invisible à l'écriture, et le serveur rend
	// `200` avec zéro ligne, SANS erreur. Le texte n'affirme ni le refus ni la disparition — les
	// deux causes sont indistinguables par construction —, et il dit ce qui est vrai des deux.
	'contact.detach.noeffect':
		'Aucun rattachement n’a été retiré. Vous n’avez peut-être pas le droit de modifier cette affaire, ou le rattachement avait déjà été supprimé.',
	'contact.detach.refus.forbidden':
		'Le détachement a été refusé. Rechargez la fiche pour voir son état réel.',
	'contact.detach.refus.network':
		'Le détachement n’a pas pu être envoyé. Vérifiez votre connexion, puis réessayez.',
	'contact.detach.refus.unknown': 'Le détachement a échoué. Réessayez dans un instant.',
	// Tranche 6 — la SUPPRESSION d'un contact depuis sa fiche (docs/SPEC-contacts.md §20).
	'contact.delete.action': 'Supprimer',
	// LA CONFIRMATION NOMME LE CONTACT (docs/SPEC-contacts.md §20.6) : c'est le §18.6 retourné,
	// puisque c'est le contact lui-même que l'on retire, et non son lien avec une affaire.
	'contact.delete.confirm.title': 'Supprimer « {nom} » ?',
	// CONSÉQUENCE 1 — CE QUE LE GESTE EMPORTE, mesuré le 2026-08-26 (§20.2, mesure 7) : la
	// suppression cascade sur `card_contacts`, et le trigger de la migration 0061 écrit
	// `contact_unlinked` dans le fil de chaque affaire encore vivante. C'est la seule conséquence
	// que l'utilisateur ne peut PAS lire sur l'écran qu'il regarde. Deux clés et non une
	// concaténation (`CLAUDE.md` §23) : le moteur de traduction n'a délibérément aucune règle de
	// pluriel, et l'ordre des mots du français ne doit pas se figer dans du JSX.
	'contact.delete.confirm.deals.one':
		'Ce contact est rattaché à 1 affaire. Le rattachement sera retiré, et l’affaire gardera dans son historique la trace de ce détachement.',
	'contact.delete.confirm.deals.many':
		'Ce contact est rattaché à {compte} affaires. Les rattachements seront retirés, et chaque affaire gardera dans son historique la trace de ce détachement.',
	// CONSÉQUENCE 2 — CE QUE LE GESTE NE DÉTRUIT PAS (décision 516, §20.2 mesure 9). Propriété
	// rassurante et contre-intuitive : la taire laisserait croire à une purge.
	'contact.delete.confirm.values':
		'Les formulaires d’affaires qui désignent ce contact conservent leur valeur : ils afficheront une référence inconnue plutôt qu’un champ vidé.',
	'contact.delete.confirm.action': 'Supprimer définitivement',
	'contact.delete.cancel': 'Annuler',
	'contact.delete.pending': 'Suppression…',
	// LA TROISIÈME ISSUE, QUI N'EST NI UN SUCCÈS NI UNE ERREUR (§20.2, mesures 3 et 5) : la clause
	// `USING` rend la ligne invisible à l'écriture, et le serveur rend `200` avec zéro ligne, SANS
	// erreur. Le texte n'affirme ni le refus ni la disparition — les deux causes sont
	// indistinguables par construction —, et il dit ce qui est vrai des deux.
	'contact.delete.noeffect':
		'Aucun contact n’a été supprimé. Vous n’avez peut-être pas le droit de supprimer ce contact, ou il avait déjà été supprimé. La fiche a été relue.',
	'contact.delete.refus.forbidden':
		'La suppression a été refusée. Rechargez la fiche pour voir son état réel.',
	'contact.delete.refus.unavailable': 'La suppression a échoué. Réessayez dans un instant.',
	// Sous-tranche 4j — la modification du rôle d'un rattachement (docs/SPEC-contacts.md §19).
	'contact.role.action': 'Modifier le rôle',
	// LE FORMULAIRE NOMME L'AFFAIRE (docs/SPEC-contacts.md §19.6) : sur cette page le contact est
	// le décor et l'affaire varie, et un formulaire ouvert sous une ligne d'un tableau qui défile
	// ne dirait plus quel rattachement il modifie.
	'contact.role.title': 'Rôle dans « {titre} »',
	'contact.role.field': 'Rôle',
	// VIDER LE CHAMP EFFACE LE RÔLE, et c'est MESURÉ (§19.3, mesure 9) : la base accepte `null`.
	// Le §6 du design system exige qu'un geste dise ce qu'il fait, et celui-ci retire la seule
	// donnée du rattachement sans détruire la ligne.
	'contact.role.help':
		'Par exemple : décideur, prescripteur, contact technique. Videz le champ pour effacer le rôle : le rattachement à l’affaire est conservé.',
	'contact.role.submit': 'Enregistrer le rôle',
	'contact.role.cancel': 'Annuler',
	'contact.role.pending': 'Enregistrement…',
	// LA TROISIÈME ISSUE (docs/SPEC-contacts.md §19.3, mesures 2 et 3) : la clause `USING` de
	// `card_contacts_maj` rend la ligne invisible à l'écriture, et le serveur rend `200` avec zéro
	// ligne, SANS erreur. Le texte n'affirme ni le refus ni la disparition — les deux causes sont
	// indistinguables par construction —, et il dit ce qui est vrai des deux.
	'contact.role.noeffect':
		'Aucun rôle n’a été modifié. Vous n’avez peut-être pas le droit de modifier cette affaire, ou le rattachement n’existe plus.',
	'contact.role.refus.forbidden':
		'La modification a été refusée. Rechargez la fiche pour voir son état réel.',
	'contact.role.refus.network':
		'Le rôle n’a pas pu être envoyé. Vérifiez votre connexion, puis réessayez.',
	// `23514` est ATTEIGNABLE EN BASE et nulle part ailleurs sur cette fiche (§19.5) : la chaîne
	// vide comme la chaîne blanche violent `card_contacts_role_check`. La fonction ne l'émet jamais
	// — elle normalise —, mais lui donner le texte fourre-tout d'`unknown` masquerait une cause
	// connue derrière une erreur générique.
	'contact.role.refus.invalid':
		'Ce rôle n’est pas accepté. Saisissez au moins un caractère, ou videz le champ pour effacer le rôle.',
	'contact.role.refus.unknown': 'La modification du rôle a échoué. Réessayez dans un instant.',
	'contact.rgpd.title': 'Données personnelles (RGPD)',
	'contact.rgpd.intro': 'Exporter les données de cette personne, ou les effacer en l’anonymisant. Les deux gestes sont réservés aux administrateurs de l’espace et inscrits au journal d’audit.',
	'contact.rgpd.export': 'Exporter les données',
	'contact.rgpd.export.loading': 'Préparation…',
	'contact.rgpd.export.done': 'Fichier téléchargé : {fichier}',
	'contact.rgpd.anonymize': 'Anonymiser ce contact',
	'contact.rgpd.anonymize.question': 'Anonymiser « {nom} » ?',
	'contact.rgpd.anonymize.effect': 'Le nom, l’email, le téléphone et la fonction seront effacés. Les affaires gardent ce contact, anonyme. Les messages ne sont pas modifiés. Ce geste est définitif.',
	'contact.rgpd.anonymize.label': 'Nom du contact',
	'contact.rgpd.anonymize.help': 'Retapez « {nom} » pour confirmer.',
	'contact.rgpd.anonymize.confirm': 'Anonymiser définitivement',
	'contact.rgpd.anonymize.loading': 'Anonymisation…',
	'contact.rgpd.anonymize.cancel': 'Annuler',
	'contact.rgpd.anonymize.done': 'Contact anonymisé.',
	'contact.rgpd.anonymized.since': 'Ce contact a été anonymisé le {date}.',
	'contact.rgpd.anonymized.pill': 'Anonymisé le {date}',
	'contact.rgpd.anonymized.readonly': 'Un contact anonymisé ne se modifie plus.',
	'contact.rgpd.refused.reserved': 'Ce geste est réservé aux administrateurs de l’espace.',
	'contact.rgpd.refused.notFound': 'Ce contact n’existe plus, ou vous ne pouvez plus le lire.',
	'contact.rgpd.refused.confirmation': 'Le nom retapé ne correspond pas à celui du contact.',
	'contact.rgpd.refused.alreadyAnonymized': 'Ce contact est déjà anonymisé.',
	'contact.rgpd.refused.network': 'Le serveur n’a pas répondu. Vérifiez votre connexion et réessayez.',
	'contact.rgpd.refused.unknown': 'Le geste n’a pas abouti. Réessayez dans un instant.',
	'contact.notFound.title': 'Contact introuvable',
	'contact.notFound.body': 'Ce contact n’existe pas, ou il ne vous est pas accessible.',
	'contact.notFound.action': 'Revenir au carnet',
	'contact.error.title': 'La fiche n’a pas pu être chargée',
	'contact.error.body':
		'La lecture du contact a échoué. Vérifiez votre connexion, puis réessayez.',
	'contact.error.retry': 'Réessayer',
	'contact.noWorkspace.title': 'Aucun espace de travail',
	'contact.noWorkspace.body':
		'Connectez-vous à un espace de travail pour consulter ses contacts.',

	// --- Modification d'un contact — CRM-060 tranche 4g, docs/SPEC-contacts.md §16 -------
	// Les LIBELLÉS DES CHAMPS ne sont pas redéclarés : ce sont ceux du formulaire de création
	// (`contacts.creation.*`), partagés par `ChampsContact` (§16.2). Seuls le titre, les deux
	// commandes et les six refus appartiennent à ce formulaire-ci.
	//
	// `sansEffet` EST LA CLÉ QUI SÉPARE 4g DE 4e (§16.3, mesures 3, 12 et 19) : un refus
	// d'autorisation, un contact disparu et une ligne devenue invisible rendent tous les trois
	// `200` et zéro ligne, indistinguables par construction. Le message n'affirme donc NI le
	// refus NI la disparition — il dit ce qui est certain, que rien n'a changé, et il invite à
	// relire la fiche.
	'contact.modification.open': 'Modifier',
	'contact.modification.title': 'Modifier le contact',
	'contact.modification.submit': 'Enregistrer',
	'contact.modification.cancel': 'Annuler',
	'contact.modification.refus.sansEffet':
		'Rien n’a été modifié. Vous n’avez peut-être pas le droit de modifier ce contact, ou il n’existe plus. Rechargez la fiche pour voir son état actuel.',
	'contact.modification.refus.doublon': 'Un autre contact porte déjà cette adresse email.',
	'contact.modification.refus.organisation':
		'Cette organisation n’existe plus. Rechargez la liste, puis choisissez-en une autre.',
	'contact.modification.refus.saisie': 'Une des valeurs saisies n’a pas la forme attendue.',
	'contact.modification.refus.interdit':
		'Vous n’avez pas le droit de modifier ce contact.',
	'contact.modification.refus.indisponible':
		'Le contact n’a pas pu être modifié. Réessayez.',

	// --- Contacts d'une affaire — CRM-060 tranche 4c, docs/SPEC-contacts.md §12 ----------
	// Les refus forment un DICTIONNAIRE FERMÉ (§12.5) : le message du serveur n'atteint jamais
	// l'écran. Le rôle d'un rattachement, lui, n'est PAS traduit — c'est une valeur métier libre
	// que la base n'énumère pas (§2.3), au même titre qu'un libellé de track.
	'cardContacts.title': 'Contacts de l’affaire',
	'cardContacts.list.aria': 'Liste des contacts rattachés',
	'cardContacts.empty': 'Aucun contact n’est rattaché à cette affaire.',
	'cardContacts.error.body': 'Les contacts de l’affaire n’ont pas pu être chargés.',
	'cardContacts.error.retry': 'Réessayer',
	'cardContacts.attach.action': 'Rattacher un contact',
	'cardContacts.attach.contact': 'Contact',
	'cardContacts.attach.contactPlaceholder': 'Choisir un contact',
	'cardContacts.attach.role': 'Rôle dans l’affaire (facultatif)',
	'cardContacts.attach.roleHelp':
		'Par exemple : décideur, prescripteur, technique. Laissez vide si le rôle n’est pas connu.',
	'cardContacts.attach.submit': 'Rattacher',
	'cardContacts.attach.cancel': 'Annuler',
	'cardContacts.attach.pending': 'Rattachement…',
	'cardContacts.attach.allAttached':
		'Tous les contacts du carnet sont déjà rattachés à cette affaire.',
	// RÉVISÉ le 2026-09-29 (INC-259, décision 612) : le carnet crée des contacts depuis CRM-060 (4e) —
	// la phrase disait « une surface que le produit ne livre pas encore ».
	'cardContacts.attach.noContact':
		'Cet espace de travail n’a encore aucun contact. Créez-le dans le carnet, avec « Nouveau contact ».',
	'cardContacts.attach.noContact.action': 'Ouvrir le carnet',
	'cardContacts.detach.action': 'Détacher',
	'cardContacts.detach.confirm.title': 'Détacher {nom} de cette affaire ?',
	'cardContacts.detach.confirm.body':
		'Le rattachement et son rôle sont perdus. Le contact reste au carnet, et peut être rattaché de nouveau.',
	'cardContacts.detach.confirm.action': 'Détacher',
	'cardContacts.detach.cancel': 'Annuler',
	'cardContacts.detach.pending': 'Détachement…',
	'cardContacts.noeffect': 'Aucun rattachement n’a été retiré.',
	'cardContacts.refus.alreadyAttached': 'Ce contact est déjà rattaché à cette affaire.',
	'cardContacts.refus.unknownContact':
		'Ce contact n’existe pas dans cet espace de travail. La liste affichée est peut-être périmée.',
	'cardContacts.refus.forbidden': 'Vous ne pouvez pas modifier cette affaire.',
	'cardContacts.refus.network': 'La requête n’a pas abouti. Vérifiez votre connexion, puis réessayez.',
	'cardContacts.refus.unknown': 'Une erreur inattendue est survenue.',

	// --- Objectifs — CRM-083, docs/SPEC-goals.md §5 --------------------------------------
	// Le canevas ne porte AUCUN texte qui nommerait ce qu'il cache : un bloc masqué par la RLS
	// n'a ni libellé, ni infobulle, ni ligne dédiée (§4.1 et §5.4). Les clés ci-dessous sont
	// donc volontairement muettes sur l'absence — « extrémité hors de portée » ne dit pas
	// qu'un bloc existe, il dit que la flèche ne joint rien de visible.
	'route.goals.title': 'Objectifs',
	'goals.aria': 'Tableaux d’objectifs',
	'goals.list.blocks': '{compte} blocs',
	'goals.list.blocks.one': '1 bloc',
	'goals.list.blocks.none': 'Aucun bloc',
	'goals.noWorkspace.title': 'Aucun espace de travail',
	'goals.noWorkspace.body':
		'Votre compte n’appartient à aucun espace de travail, ou votre session a expiré. Reconnectez-vous pour retrouver vos tableaux d’objectifs.',
	'goals.list.empty.title': 'Aucun tableau d’objectifs',
	'goals.list.empty.body':
		'Un tableau d’objectifs est une surface libre : on y pose des blocs, on les relie, et on indique à la main où chacun en est.',
	'goals.error.title': 'Les objectifs n’ont pas pu être chargés',
	'goals.error.body': 'La requête n’a pas abouti. Vérifiez votre connexion, puis réessayez.',
	'goals.error.retry': 'Réessayer',
	'goals.board.empty.title': 'Aucun objectif sur ce tableau',
	'goals.board.empty.body': 'Posez un premier bloc pour commencer à dessiner vos objectifs.',
	'goals.board.notfound.title': 'Tableau introuvable',
	'goals.board.notfound.body':
		'Aucun tableau d’objectifs de cet espace de travail ne correspond à cette adresse, ou votre compte n’y a pas accès.',
	'goals.canvas.aria': 'Canevas des objectifs',
	'goals.block.fill': 'Remplissage {valeur} %',
	'goals.block.aria': '{titre} — remplissage {valeur} %',
	'goals.block.aria.channel': '{titre} — remplissage {valeur} %, lié à {track} › {channel}',
	'goals.block.link.lost': 'Lien perdu',
	'goals.block.link.lost.hint': 'La destination de ce bloc n’existe plus. Reposez un lien.',
	'goals.block.open': 'Ouvrir le channel lié',
	'goals.diagram.title': 'Liens du diagramme',
	'goals.diagram.aria': 'Équivalent textuel du diagramme',
	'goals.diagram.empty': 'Aucun lien entre les blocs de ce tableau.',
	'goals.diagram.unreachable': 'extrémité hors de portée',
	'goals.diagram.line': '{source} {symbole} {cible}',
	'goals.diagram.line.labelled': '{source} {symbole} {cible} ({libelle})',
	'goals.block.pill': '{track} › {channel}',
	// @spec CRM-162 (docs/BACKLOG.md) T2, docs/DESIGN_SYSTEM.md §5.112 — un channel déplacé dans un autre espace.
	'goals.block.pill.espace': '· {espace}',
	'goals.zoom.in': 'Agrandir le canevas',
	'goals.zoom.out': 'Réduire le canevas',
	'goals.zoom.value': '{valeur} %',
	'goals.back.list': 'Retour aux tableaux',

	// --- Objectifs, tranche 2a : la géométrie — CRM-083, docs/SPEC-goals.md §3 et §5.5 ----
	// AUCUN de ces textes n'anticipe un droit : les commandes sont offertes à tous, et c'est le
	// refus du backend qui est traduit (CLAUDE.md §10, docs/DESIGN_SYSTEM.md §5.26).
	'goals.place.start': 'Poser un bloc',
	'goals.place.cancel': 'Annuler la pose',
	'goals.place.hint':
		'Cliquez sur le canevas pour poser le bloc. Au clavier, déplacez le repère avec les flèches, validez par Entrée, annulez par Échap.',
	'goals.place.marker': 'Repère de pose, position {x} sur {y}',
	'goals.place.title.default': 'Nouvel objectif',
	'goals.block.keyboard.hint':
		'Flèches pour déplacer le bloc, Maj et flèches pour l’ajuster au pixel, Alt et flèches pour le redimensionner, Entrée pour ouvrir sa fiche, Espace pour tracer une flèche vers un autre bloc.',
	'goals.write.saving': 'Enregistrement…',
	'goals.write.saved': 'Enregistré',
	'goals.write.noeffect':
		'Aucune modification n’a été enregistrée. Rechargez le tableau pour voir son état réel.',
	'goals.write.refused.forbidden': 'Vous ne pouvez pas modifier ce tableau.',
	'goals.write.refused.invalid': 'La valeur envoyée a été refusée.',
	'goals.write.refused.unavailable': 'L’enregistrement n’a pas abouti. Réessayez.',

	// --- Objectifs, tranche 3 : l'état de LECTURE SEULE — CRM-083, docs/SPEC-goals.md §5.7 -----
	// LA PHRASE DIT CE QUE LE TABLEAU PERMET AVANT CE QU'IL REFUSE (docs/DESIGN_SYSTEM.md
	// §5.29 ter) : l'ordre inverse se lit comme un reproche. Elle ne nomme AUCUN rôle — ce n'est
	// pas un rôle qui produit cet état, mais la capacité que la base rend sur la ligne du tableau
	// (INC-170, décision 546) —, et elle ne promet aucune démarche : qui accorde ce droit dépend du
	// workspace, et l'écran l'ignore.
	// --- Gestes offerts selon les droits — CRM-093, docs/SPEC-droits-interface.md §3, DESIGN_SYSTEM §5.59 -----------
	// Chaque motif dit d'abord ce que l'écran permet — consulter —, puis ce qu'il refuse, et à qui le geste revient. Il
	// ne promet aucune démarche : qui accorde un droit dépend de l'espace, et l'écran l'ignore (§5.29 ter).
	'rights.readonly.administration':
		'Vous consultez cet écran. Ses modifications sont réservées aux administrateurs de l’espace : les commandes restent visibles mais sont inactives.',
	'rights.readonly.edition':
		'Vous consultez cet écran. Ses modifications sont réservées aux administrateurs et aux business developers de l’espace : les commandes restent visibles mais sont inactives.',
	'rights.readonly.channel':
		'Vous consultez ce channel. Vos droits ne vous permettent pas d’en modifier les affaires : les commandes restent visibles mais sont inactives.',
	// `CRM-111` T7.2 : le bloc « Rattachements » mêle des channels permis et refusés (docs/DESIGN_SYSTEM.md §5.82).
	'rights.readonly.placements':
		'Vos droits ne vous permettent pas de modifier les rattachements aux channels que vous ne pouvez pas modifier : leurs commandes restent visibles mais sont inactives.',
	'rights.readonly.card':
		'Vous consultez cette affaire. Vos droits ne vous permettent pas de la modifier : les commandes restent visibles mais sont inactives.',
	// La corbeille mêle la structure et les affaires : chaque motif dit quelles lignes il éteint (CRM-093 T4).
	'rights.readonly.trash.structure':
		'Restaurer un track ou un channel est réservé aux administrateurs de l’espace : leurs commandes restent visibles mais sont inactives.',
	'rights.readonly.trash.card':
		'Vos droits ne vous permettent pas de restaurer les affaires des channels que vous ne pouvez pas modifier : leurs commandes restent visibles mais sont inactives.',
	'rights.readonly.inbox.unclassify':
		'Vos droits ne vous permettent pas de modifier l’affaire où ce message est classé : la commande de retrait reste visible mais inactive.',
	'rights.readonly.inbox.suggestion':
		'Vos droits ne vous permettent pas de modifier l’affaire suggérée : vous pouvez la consulter, ou classer ce message ailleurs.',
	'rights.readonly.mail.accounts':
		'Vous consultez ces boîtes. La boîte système et celles des autres membres sont configurées par les administrateurs de l’espace : leurs commandes restent visibles mais sont inactives. Votre propre boîte reste configurable.',
	'rights.readonly.mail.identities':
		'Vous consultez ces identités. L’identité de service et celles des autres membres sont configurées par les administrateurs de l’espace : leurs commandes restent visibles mais sont inactives. Vos propres identités restent configurables.',
	'rights.readonly.settings':
		'Vous consultez les réglages. « Journal d’audit », « Modèles d’affaires », « Étiquettes », « Webhooks » et « Coût du personnel » sont réservés aux administrateurs de l’espace : leurs entrées restent visibles mais inactives.',
	'goals.readonly.notice':
		'Vous consultez ce tableau. Vous n’avez pas le droit d’y écrire : les commandes de modification restent visibles mais sont inactives.',
	// LA FICHE A SA PROPRE PHRASE, plus courte : elle REMPLACE la consigne d'édition, qui serait
	// fausse ici — aucun champ ne s'enregistre. Elle ne redit pas le motif complet de la mention du
	// canevas, qui reste la source ; elle dit ce que CETTE surface fait.
	'goals.edit.hint.readonly':
		'Vous consultez ce bloc. Ce tableau est en lecture seule : les champs sont inactifs. Échap ferme la fiche.',

	// --- Objectifs, tranche 2b-1 : le contenu — CRM-083, docs/SPEC-goals.md §3 et §5.5 --------
	// Chaque champ s'enregistre POUR LUI-MÊME (docs/DESIGN_SYSTEM.md §5.7 ter) : la fiche n'a donc
	// aucun libellé de bouton « Enregistrer », et il ne faut pas en ajouter un.
	'goals.edit.title': 'Fiche du bloc « {titre} »',
	'goals.edit.aria': 'Fiche d’édition du bloc',
	'goals.edit.close': 'Fermer la fiche',
	'goals.edit.hint':
		'Chaque champ s’enregistre dès que sa valeur est arrêtée. Échap ferme la fiche.',
	'goals.edit.field.title': 'Titre',
	'goals.edit.field.title.required': 'Le titre est exigé : un bloc sans titre ne se lit pas.',
	'goals.edit.field.body': 'Corps',
	'goals.edit.field.body.hint': 'Facultatif. Deux lignes en sont rendues sur le bloc.',
	'goals.edit.field.color': 'Couleur',
	'goals.edit.field.fill': 'Remplissage',
	'goals.edit.fill.slider': 'Remplissage au curseur',
	'goals.edit.fill.number': 'Remplissage en pourcentage',
	'goals.edit.fill.hint':
		'Vous décidez de ce que ce pourcentage signifie : il n’est jamais calculé à partir des affaires du channel lié.',
	'goals.edit.color.brand': 'Bleu',
	'goals.edit.color.success': 'Vert',
	'goals.edit.color.accent': 'Jaune',
	'goals.edit.color.danger': 'Rouge',
	'goals.edit.color.neutral': 'Gris',

	// --- Objectifs, tranche 2b-2a : le lien vers un channel — CRM-083, docs/SPEC-goals.md §3 ----
	// LE TEXTE N'ANNONCE AUCUN DROIT. Poser un lien exige « app.can_write_channel » et le retirer
	// non (§4.2) : le sélecteur propose donc des destinations que la base refusera parfois, et
	// « goals.edit.link.refused » traduit ce refus SANS prétendre l'avoir prévu.
	'goals.edit.field.link': 'Channel visé',
	'goals.edit.link.none': 'Aucun channel',
	'goals.edit.link.hint':
		'Facultatif. Le bloc désigne le dossier sur lequel porte cet objectif ; le remplissage reste saisi à la main.',
	'goals.edit.link.remove': 'Retirer le lien',
	'goals.edit.link.loading': 'Chargement des channels…',
	'goals.edit.link.error':
		'La liste des channels n’a pas pu être chargée. Le lien existant, lui, reste inchangé.',
	'goals.edit.link.empty': 'Aucun channel à viser.',
	'goals.edit.link.refused.forbidden':
		'Vous ne pouvez pas lier ce bloc à ce channel : lier un objectif à un dossier demande d’y écrire.',

	// --- Objectifs, tranche 2b-2b : les flèches — CRM-083, docs/SPEC-goals.md §2.3, §3 et §5.5 ---
	// LES TROIS DIRECTIONS SONT NOMMÉES EN CLAIR, jamais par le seul symbole : « → » ne se lit pas
	// à haute voix, et une flèche dont la direction ne serait qu'un caractère laisserait un
	// utilisateur au lecteur d'écran choisir entre trois options indistinctes. Les clés sont
	// écrites LITTÉRALEMENT dans le code — une clé construite survit à la suppression de son
	// appelant, et le détecteur de clés mortes a déjà eu raison sur les cinq couleurs.
	'goals.link.start': 'Tracer une flèche',
	'goals.link.cancel': 'Annuler le tracé',
	'goals.link.armed': 'Flèche en cours depuis « {titre} ».',
	'goals.link.hint.start':
		'Choisissez le bloc de départ : cliquez dessus, ou atteignez-le au clavier et appuyez sur Entrée ou Espace.',
	'goals.link.hint':
		'Choisissez un second bloc pour tracer la flèche : cliquez dessus, ou atteignez-le au clavier et appuyez sur Entrée ou Espace. Le bloc de départ, Échap, ou le bouton annulent.',
	'goals.link.direction.legend': 'Direction',
	'goals.link.direction.forward': 'Du départ vers l’arrivée (→)',
	'goals.link.direction.backward': 'De l’arrivée vers le départ (←)',
	'goals.link.direction.both': 'Dans les deux sens (↔)',
	'goals.link.direction.change': 'Direction de la flèche {source} {symbole} {cible}',
	'goals.link.traced': 'Flèche tracée',
	'goals.link.refused.duplicate':
		'Une flèche relie déjà ces deux blocs. Corrigez sa direction dans la liste des liens plutôt que d’en tracer une seconde.',
	'goals.link.refused.forbidden':
		'Vous ne pouvez pas tracer cette flèche : elle demande de pouvoir écrire les deux blocs qu’elle relie.',
	'goals.link.refused.invalid': 'Cette flèche a été refusée : elle ne relie pas deux blocs de ce tableau.',
	'goals.link.refused.unavailable': 'Le tracé n’a pas abouti. Réessayez.',

	// --- Objectifs, tranche 2b-2c : les suppressions — CRM-083, docs/SPEC-goals.md §2.3 et §3 ---
	// CHAQUE CONFIRMATION NOMME CE QU'ELLE DÉTRUIT (`docs/DESIGN_SYSTEM.md` §6), et celle du bloc
	// nomme AUSSI ce qui part avec lui : la cascade du §2.3 emporte ses flèches, et c'est la seule
	// perte que le geste cause au-delà de son objet. Les deux textes sont distincts, comme le §5.27
	// l'exige d'une confirmation qui nomme son objet : « ce bloc » et « cette flèche » n'engagent
	// pas la même chose.
	'goals.block.delete': 'Supprimer le bloc',
	'goals.block.delete.confirm.title': 'Supprimer le bloc « {titre} » ?',
	'goals.block.delete.confirm.body':
		'Le bloc est supprimé définitivement, et les flèches qui le relient à d’autres blocs partent avec lui. Un bloc ne s’archive pas : il n’y a aucune reprise.',
	'goals.block.delete.confirm.body.link':
		'Le bloc est supprimé définitivement, et la flèche qui le relie à un autre bloc part avec lui. Un bloc ne s’archive pas : il n’y a aucune reprise.',
	'goals.block.delete.confirm.body.links':
		'Le bloc est supprimé définitivement, et les {compte} flèches qui le relient à d’autres blocs partent avec lui. Un bloc ne s’archive pas : il n’y a aucune reprise.',
	'goals.block.delete.confirm.action': 'Supprimer définitivement',
	'goals.block.delete.cancel': 'Annuler la suppression',
	'goals.block.deleted': 'Bloc supprimé',
	'goals.link.delete': 'Supprimer la flèche',
	'goals.link.delete.aria': 'Supprimer la flèche {source} {symbole} {cible}',
	'goals.link.delete.confirm': 'Supprimer la flèche {source} {symbole} {cible} ? Elle ne se restaure pas.',
	'goals.link.delete.confirm.action': 'Supprimer',
	'goals.link.delete.cancel': 'Annuler',
	'goals.link.deleted': 'Flèche supprimée',
	'goals.delete.noeffect.block':
		'Aucun bloc n’a été supprimé. Il a peut-être déjà été retiré, ou vous ne pouvez pas l’écrire. Rechargez le tableau.',
	'goals.delete.noeffect.link':
		'Aucune flèche n’a été supprimée. Elle a peut-être déjà été retirée, ou vous ne pouvez pas écrire les deux blocs qu’elle relie. Rechargez le tableau.',
	'goals.delete.refused.block': 'Vous ne pouvez pas supprimer ce bloc.',
	'goals.delete.refused.link':
		'Vous ne pouvez pas supprimer cette flèche : elle demande de pouvoir écrire les deux blocs qu’elle relie.',
	'goals.delete.refused.unavailable': 'La suppression n’a pas abouti. Réessayez.',

	// --- Objectifs, tranche 2c : les tableaux — CRM-083, docs/SPEC-goals.md §2.1, §3 et §5.1 ----
	// L'ARCHIVAGE DIT SA CONSÉQUENCE, et il la dit parce que rien ne la défait : le §5.1 ne décrit
	// qu'une liste des tableaux NON archivés, et aucun écran ne rend un tableau archivé. Le refus de
	// doublon, lui, nomme un cas que seule cette table produit — l'index unique est TOTAL, si bien
	// qu'un tableau archivé retient encore son nom. Taire ce point ferait chercher, dans une liste où
	// il ne paraît plus, le tableau qui bloque.
	'goals.list.title': 'Tableaux d’objectifs',
	'goals.board.create': 'Créer un tableau',
	'goals.board.create.cancel': 'Annuler la création',
	'goals.board.create.title': 'Nouveau tableau d’objectifs',
	'goals.board.create.submit': 'Créer le tableau',
	'goals.board.field.name': 'Nom',
	'goals.board.field.description': 'Description',
	'goals.board.field.description.hint':
		'Facultative. Elle est lue sous le nom du tableau, dans cette liste.',
	'goals.board.form.cancel': 'Annuler',
	'goals.board.created': 'Tableau créé',
	'goals.board.rename': 'Renommer',
	'goals.board.rename.aria': 'Renommer le tableau {nom}',
	'goals.board.rename.title': 'Renommer « {nom} »',
	'goals.board.rename.submit': 'Enregistrer',
	'goals.board.renamed': 'Tableau enregistré',
	'goals.board.move.up': 'Monter',
	'goals.board.move.up.aria': 'Monter le tableau {nom}',
	'goals.board.move.down': 'Descendre',
	'goals.board.move.down.aria': 'Descendre le tableau {nom}',
	'goals.board.moved': 'Ordre enregistré',
	'goals.board.move.impossible':
		'L’ordre n’a pas pu être changé : les positions de ces tableaux ne se distinguent plus.',
	'goals.board.archive': 'Archiver',
	'goals.board.archive.aria': 'Archiver le tableau {nom}',
	'goals.board.archive.confirm.title': 'Archiver « {nom} » ?',
	// RÉVISÉ le 2026-08-28 (CRM-083 tranche 2 h, docs/SPEC-goals.md §5.6) : « aucun écran ne le rend
	// plus » est devenu FAUX le jour où la case « Afficher les archivés » a été posée. Le texte est
	// corrigé plutôt que conservé — une confirmation qui décrit un produit qui n'existe plus est la
	// valeur trompeuse que CLAUDE.md §18 proscrit, et elle dissuaderait d'un geste réversible.
	'goals.board.archive.confirm.body':
		'Le tableau et son travail sont conservés, mais il quitte cette liste. Vous le retrouverez en cochant « Afficher les archivés », et vous pourrez le reprendre. Son nom, lui, reste pris : un tableau archivé le retient.',
	'goals.board.archive.confirm.action': 'Archiver le tableau',
	'goals.board.archive.cancel': 'Annuler',
	'goals.board.archived': 'Tableau archivé',
	'goals.board.showArchived': 'Afficher les archivés',
	'goals.board.archived.mention': 'Archivé',
	'goals.board.unarchive': 'Désarchiver',
	'goals.board.unarchive.aria': 'Désarchiver le tableau {nom}',
	'goals.board.unarchived': 'Tableau désarchivé',
	// LE TEXTE DU SANS-EFFET LUI EST PROPRE, et ce n'est pas un doublon : celui de l'écriture
	// ordinaire invoque « le tableau a peut-être été archivé entre-temps », ce qui est absurde ici —
	// il l'EST, et c'est ce qu'on tente de défaire. Défaut vu à la capture (CLAUDE.md §16).
	'goals.board.unarchive.noeffect':
		'Le tableau n’a pas été repris. Vous ne pouvez pas l’écrire, ou quelqu’un vient de le reprendre avant vous. Rechargez la liste.',
	'goals.board.write.noeffect':
		'Rien n’a été enregistré. Le tableau a peut-être été archivé entre-temps, ou vous ne pouvez pas l’écrire. Rechargez la liste.',
	'goals.board.refused.duplicate':
		'Un tableau de cet espace de travail porte déjà ce nom. Un tableau archivé retient le sien : cochez « Afficher les archivés » pour le retrouver, ou choisissez un autre nom.',
	'goals.board.refused.forbidden': 'Vous ne pouvez pas administrer les tableaux de cet espace de travail.',
	'goals.board.refused.invalid': 'Le nom est exigé : un tableau sans nom ne se retrouve pas.',

	'route.today.title': 'Ma journée',
	// `CRM-117` — l'aide : l'icône de l'en-tête, son panneau, le sommaire et un chapitre du manuel (docs/SPEC-manual.md §13,
	// docs/DESIGN_SYSTEM.md §5.69).
	'route.help.title': 'Aide',
	'route.help.chapter.title': 'Chapitre',
	'help.header.button': 'Aide',
	'help.panel.aria': 'Aide',
	'help.panel.title': 'Aide',
	'help.panel.close': 'Fermer l’aide',
	'help.panel.screen': 'Aide sur cet écran',
	'help.panel.screenFallback': 'Le chapitre de cet écran',
	'help.panel.contents': 'Sommaire du manuel',
	'help.contents.loading': 'Chargement du sommaire du manuel',
	'help.contents.aria': 'Chapitres du manuel',
	'help.error.title': 'Le manuel n’a pas pu être chargé',
	'help.error.body': 'Vérifiez votre connexion, puis réessayez.',
	'help.retry': 'Réessayer',
	'help.chapter.loading': 'Chargement du chapitre',
	'help.chapter.notfound.title': 'Chapitre introuvable',
	'help.chapter.notfound.body': 'Ce chapitre n’existe pas, ou plus, dans le manuel.',
	'help.chapter.toc': 'Dans ce chapitre',
	'help.chapter.neighbours': 'Chapitres voisins',
	'help.chapter.previous': 'Chapitre précédent : {titre}',
	'help.chapter.next': 'Chapitre suivant : {titre}',
	'help.image.loading': 'Chargement de l’image : {alt}',
	'help.image.fullsize': 'Voir en taille réelle',
	'help.image.fullsize.aria': 'Voir en taille réelle, dans un nouvel onglet : {alt}',
	// `CRM-062` tranche 3c — docs/SPEC-relances.md §10.4.
	'route.stalled.title': 'Affaires figées',

	// « Ma journée » — CRM-061, docs/SPEC-cards.md §17, docs/DESIGN_SYSTEM.md §5.36.
	// `route.today.empty.*` a été RETIRÉ : l'écran ne rend plus un état vide inconditionnel, et ses
	// deux vides sont désormais distincts (§17.8). Une clé que rien ne rend est une clé morte.
	'today.aria': 'Ma journée',
	'today.scope.aria': 'Portée de la journée',
	'today.scope.mine': 'Mes affaires',
	'today.scope.all': 'Tout l’espace de travail',
	'today.live.aria': 'Contenu de la journée',
	'today.live.message': '{portee} : {total} affaire(s) à échéance.',
	'today.pill.open': 'Ouvrir {track} › {channel}',
	'today.section.late': 'En retard',
	'today.section.today': 'Aujourd’hui',
	'today.section.upcoming': 'À venir',
	'today.empty.mine.title': 'Aucune échéance dans votre journée',
	'today.empty.mine.body':
		'Aucune affaire dont vous êtes responsable n’a d’échéance en retard, aujourd’hui, ni dans les {jours} prochains jours.',
	'today.empty.mine.action': 'Voir tout l’espace de travail',
	'today.empty.all.title': 'Aucune échéance dans les {jours} prochains jours',
	'today.empty.all.body':
		'Aucune affaire lisible ne porte d’échéance en retard, aujourd’hui, ni dans les jours qui viennent.',
	'today.error.title': 'La journée n’a pas pu être chargée',
	'today.error.body':
		'La liste des échéances n’a pas pu être lue. Vérifiez votre connexion, puis réessayez.',
	'today.error.retry': 'Réessayer',
	// ---------------------------------------------------------------------------------------
	// Le filtre « Espace » des pages globales — `CRM-161` T3.a, docs/DESIGN_SYSTEM.md §5.115
	// ---------------------------------------------------------------------------------------
	'spaces.filter.aria': 'Filtres',
	'spaces.filter.button': 'Espace',
	'spaces.filter.button.count': 'Espace ({nombre})',
	'spaces.filter.legend': 'Espaces affichés',
	// LE VIDE SOUS LE FILTRE N'EST PAS LE VIDE DE LA PAGE (§5.115, §5.8) : il dit sa cause et offre de la défaire.
	'spaces.filter.empty.title': 'Rien dans les espaces choisis',
	'spaces.filter.empty.body': 'Les autres espaces que vous lisez en ont peut-être : affichez-les tous.',
	'spaces.filter.empty.all': 'Afficher tous les espaces',
	'spaces.creation.in': 'Dans l’espace {nom}',
	'spaces.column': 'Espace',
	// ---------------------------------------------------------------------------------------
	// Affaires figées — `CRM-062` tranche 3c, docs/SPEC-relances.md §10
	// ---------------------------------------------------------------------------------------
	'stalled.aria': 'Affaires figées',
	'stalled.live.aria': 'Contenu des affaires figées',
	'stalled.live.message': '{total} affaire(s) figée(s).',
	// L'unité occupe SON PROPRE ÉLÉMENT à côté du nombre, jamais un nœud de texte accolé (§5.18).
	'stalled.unit.days': 'j',
	'stalled.threshold': 'seuil {seuil} j',
	// Un dossier dont la seconde lecture n'a pas rapporté le nom garde son groupe : le retirer
	// ferait disparaître des affaires en retard de la liste qui existe pour les montrer (§10.5).
	'stalled.group.unknown': 'Dossier non identifié',
	'stalled.pill.open': 'Ouvrir {track} › {channel}',
	// L'ÉTAT VIDE DIT QUE L'ÉTAT EST SAIN, pas qu'il manque quelque chose, et il n'offre AUCUNE
	// action : il n'y a rien à faire d'une liste d'affaires en retard qui est vide (§10.9).
	'stalled.empty.title': 'Aucune affaire figée',
	'stalled.empty.body':
		'Aucune affaire ne dort dans son étape au-delà de son seuil de relance. C’est une bonne nouvelle.',
	'stalled.error.title': 'Les affaires figées n’ont pas pu être chargées',
	'stalled.error.body':
		'La liste n’a pas pu être lue. Réessayez ; si le problème persiste, prévenez un administrateur.',
	'stalled.error.retry': 'Réessayer',
	'stalled.noWorkspace.title': 'Aucun espace de travail',
	'stalled.noWorkspace.body':
		'Aucun espace de travail n’est configuré : il n’y a donc aucune affaire à suivre.',
	'today.noWorkspace.title': 'Aucun espace de travail',
	'today.noWorkspace.body':
		'Aucune configuration d’espace de travail n’est disponible : la journée ne peut pas être lue.',
	'route.settings.title': 'Réglages',
	'route.track.title': 'Track',
	'route.track.notfound.title': 'Track introuvable',
	'route.track.notfound.body':
		"Aucun track de cet espace de travail ne correspond à cette adresse, ou votre compte n'y a pas accès.",
	'route.track.nochannel.title': 'Aucun channel dans ce track',
	// RÉVISÉ le 2026-09-29 (INC-258, décision 611, docs/SPEC-cards.md §18.4 bis) : ce texte disait
	// « par l'API » alors que « Nouveau channel » vit dans l'arborescence depuis CRM-075.
	// RÉVISÉ le 2026-10-11 (CRM-100, décision 623, docs/DESIGN_SYSTEM.md §5.51 et §5.55) : « Nouveau channel » vit
	// désormais dans la barre d'onglets de ce track ; le geste étant sur l'écran même, l'état vide le nomme sans lien.
	'route.track.nochannel.body':
		"Un channel se crée avec « Nouveau channel », dans la barre d'onglets ci-dessus.",
	'route.track.pickchannel.title': 'Choisissez un channel',
	'route.track.pickchannel.body': 'Les onglets ci-dessus ouvrent les channels de ce track.',
	'route.channel.empty.title': 'Aucune card dans ce channel',
	// RÉVISÉ par CRM-095 T2 (docs/SPEC-cards.md §18.4 bis) : le bouton est à l'écran, au-dessus des
	// colonnes — aucun lien n'est ajouté, deux commandes pour un geste (docs/DESIGN_SYSTEM.md §5.51).
	'route.channel.empty.body':
		"Créez la première avec « Nouvelle affaire », au-dessus des colonnes : elle entre à l'étape initiale du workflow de ce channel.",
	// Le board, LUI, sait combien il en masque : il a lu toutes les cards actives du channel
	// (§16.12.3). Son état vide peut donc affirmer ce que la liste ne peut que suggérer.
	'route.channel.empty.sommeil.title': 'Toutes les affaires de ce channel sont en sommeil',
	'route.channel.empty.sommeil.body':
		'Aucune affaire éveillée ne reste à traiter ici. Affichez les affaires en sommeil pour les retrouver.',
	'route.channel.noworkflow.title': 'Aucun workflow sur ce channel',
	'route.channel.noworkflow.body':
		"Un board a besoin des étapes d'un workflow : ce channel n'en désigne aucun que votre compte puisse lire.",
	'route.channel.nostep.title': 'Ce workflow ne déclare aucune étape',
	// RÉVISÉ le 2026-09-29 (INC-258, décision 611) : l'éditeur ajoute des étapes depuis CRM-076.
	'route.channel.nostep.body':
		"Un board sans étape n'a aucune colonne. Les étapes d'un workflow s'ajoutent dans l'éditeur de workflows.",
	'route.channel.nostep.action': "Ouvrir l'éditeur de workflows",
	'route.card.title': 'Card',
	'cardPlacements.title': 'Rattachements',
	'cardPlacements.path': '{track} › {channel}',
	'cardPlacements.current': 'fiche ouverte',
	'cardPlacements.archive': 'Archiver',
	'cardPlacements.unarchive': 'Désarchiver',
	'cardPlacements.archive.refused': 'Rien n’a été enregistré : vos droits ne permettent pas d’écrire dans ce channel.',
	'cardPlacements.attach': 'Rattacher à un channel',
	'cardPlacements.attach.channel': 'Channel',
	'cardPlacements.attach.channel.none': 'Choisissez un channel',
	'cardPlacements.attach.none': 'Aucun autre channel que vous pouvez modifier.',
	'cardPlacements.attach.submit': 'Rattacher',
	'cardPlacements.attach.cancel': 'Annuler',
	'cardPlacements.attach.refused.channel': 'Choisissez un channel dans la liste : celui-ci n’existe plus ou ne vous est pas lisible.',
	'cardPlacements.attach.refused.closed': 'Ce channel est archivé ou à la corbeille : on n’y rattache plus d’affaire.',
	'cardPlacements.attach.refused.forbidden': 'Vos droits ne permettent pas de rattacher cette affaire à ce channel.',
	'cardPlacements.attach.refused.already': 'Cette affaire est déjà rattachée à ce channel.',
	'cardPlacements.attach.refused.initial': 'Le workflow de ce channel n’a pas d’étape initiale.',
	'cardPlacements.attach.refused.card': 'Cette affaire n’est plus lisible : elle a peut-être été mise à la corbeille.',
	'cardPlacements.attach.refused.network': 'Rien n’a été enregistré : le serveur n’a pas répondu. Réessayez.',
	'cardPlacements.also.title': 'Aussi rattachée à',
	'cardPlacements.also.one': 'Aussi rattachée à {nombre} autre channel',
	'cardPlacements.also.many': 'Aussi rattachée à {nombre} autres channels',
	'cardPlacements.detach': 'Retirer',
	'cardPlacements.detach.readonly.administration':
		'Retirer un rattachement est réservé aux administrateurs de l’espace : la commande reste visible mais inactive.',
	'cardPlacements.detach.readonly.last': 'Une affaire garde au moins un rattachement : le dernier ne se retire pas.',
	'cardPlacements.detach.confirm.title': 'Retirer le rattachement à {chemin} ?',
	'cardPlacements.detach.confirm.body':
		'Son étape, son responsable, son montant, sa prochaine action et les réponses de son formulaire sont perdus. L’affaire reste dans ses autres channels.',
	'cardPlacements.detach.confirm.action': 'Retirer le rattachement',
	'cardPlacements.detach.refused.forbidden': 'Retirer un rattachement est réservé aux administrateurs de l’espace.',
	'cardPlacements.detach.refused.last': 'C’est le dernier rattachement de l’affaire : il ne se retire pas.',
	'cardPlacements.detach.refused.card': 'Ce rattachement n’existe plus ou ne vous est plus lisible.',
	'cardPlacements.detach.refused.network': 'Rien n’a été retiré : le serveur n’a pas répondu. Réessayez.',
	'cardPlacements.archive.network': 'Rien n’a été enregistré : le serveur n’a pas répondu. Réessayez.',
	'route.card.elsewhere.title': 'Cette affaire n’est pas rattachée à ce channel',
	'route.card.elsewhere.body': 'Elle est rattachée ailleurs. Ouvrez-la dans l’un de ses channels :',
	'route.card.elsewhere.link': '{track} › {channel}',
	'route.card.notfound.title': 'Card introuvable',
	'route.card.notfound.body':
		"Aucune card ne correspond à cette adresse, ou votre compte n'y a pas accès.",
	'route.card.nostep.title': 'Étape introuvable',
	'route.card.nostep.body':
		"Cette card désigne une étape que votre compte n'a pas le droit de lire : son formulaire ne peut pas être composé.",
	// Les champs d'en-tête de la fiche d'affaire — CRM-040, docs/SPEC-cards.md §15.
	// Les libellés d'affaire — titre, prochaine action — sont des DONNÉES, pas des traductions
	// (docs/DESIGN_SYSTEM.md §10) : seuls les termes de la liste vivent ici.
	'card.header.owner': 'Responsable',
	// « Aucun responsable » est une PHRASE et non une ligne omise (§5.3 bis) : n'avoir personne à
	// qui s'adresser est un fait de l'affaire.
	'card.header.owner.none': 'Aucun responsable',
	'card.header.amount': 'Montant',
	'card.header.nextaction': 'Prochaine action',
	'card.header.archived': 'Archivé',
	'card.header.email.copy': "Copier l'adresse",
	'card.header.email.copied': 'Copié',
	'card.header.email.copy.aria': "Copier l'adresse email de l'affaire",
	// L'explication d'usage est un TEXTE, pas seulement un `title` : une infobulle native
	// n'apparaît ni au clavier, ni au toucher (§15.5).
	'card.header.email.hint':
		"Mettez cette adresse en copie : les messages rejoignent le fil de l'affaire.",
	'card.header.email.unavailable': 'Adresse indisponible',
	// Un bouton qui ne ferait rien en silence serait une simulation de succès (CLAUDE.md §18) :
	// le refus nomme la manœuvre de remplacement.
	'card.header.email.failed':
		"La copie n'a pas abouti : sélectionnez l'adresse pour la copier à la main.",
	// L'ÉCRITURE des six champs d'en-tête — CRM-040, docs/SPEC-cards.md §15 bis,
	// docs/DESIGN_SYSTEM.md §5.3 ter.
	// Mise en sommeil d'une affaire — docs/SPEC-cards.md §16.11, docs/DESIGN_SYSTEM.md §5.3 quater.
	// La pastille porte l'échéance : « jusqu'à quand » est la moitié de l'information.
	'card.sleep.badge': 'En sommeil jusqu’au {echeance}',
	'card.sleep.open': 'Mettre en sommeil',
	// « Enregistrer comme modèle » — CRM-068 T4b1, docs/DESIGN_SYSTEM.md §5.71.
	'card.template.save.open': 'Enregistrer comme modèle',
	'card.template.save.readonly': 'Enregistrer une affaire comme modèle est réservé aux administrateurs de l’espace.',
	'card.template.save.aria': 'Enregistrer cette affaire comme modèle',
	'card.template.save.name': 'Nom du modèle',
	'card.template.save.hint':
		'Le modèle reprend le titre, la description, le montant, les réponses aux questions et les libellés des points de checklist de cette affaire — sans les cochages.',
	'card.template.save.submit': 'Enregistrer',
	'card.template.save.pending': 'Enregistrement…',
	'card.template.save.cancel': 'Annuler',
	'card.template.save.close': 'Fermer',
	'card.template.save.done': 'Modèle « {nom} » enregistré.',
	'card.template.save.refus.reserve': 'Enregistrer une affaire comme modèle est réservé aux administrateurs de l’espace.',
	'card.template.save.refus.nom': 'Un modèle porte déjà ce nom : choisissez-en un autre.',
	'card.template.save.refus.forme': 'Ce nom ne convient pas : il doit compter de 1 à 120 caractères.',
	'card.template.save.refus.introuvable': "Cette affaire n'est plus rattachée ici : rechargez la fiche.",
	'card.template.save.refus.panne': "Le modèle n'a pas pu être enregistré. Réessayez.",
	'card.sleep.open.aria': 'Mettre cette affaire en sommeil',
	'card.sleep.wake': 'Réveiller',
	'card.sleep.wake.aria': 'Réveiller cette affaire',
	'card.sleep.cancel': 'Annuler',
	'card.sleep.legend': 'Jusqu’à quand ?',
	'card.sleep.preset.demain': 'Demain',
	'card.sleep.preset.troisjours': 'Dans trois jours',
	'card.sleep.preset.semaine': 'La semaine prochaine',
	'card.sleep.preset.mois': 'Le mois prochain',
	'card.sleep.custom': 'Une autre échéance',
	'card.sleep.submit': 'Mettre en sommeil',
	'card.sleep.pending': 'Enregistrement…',
	// Les huit issues du dictionnaire fermé du §16.11.4. Aucune ne prétend savoir ce que le
	// serveur n'a pas dit.
	'card.sleep.refus.required': 'Une échéance est nécessaire.',
	'card.sleep.refus.past': 'L’échéance doit être future.',
	'card.sleep.refus.notfound': 'Cette affaire n’est plus disponible.',
	'card.sleep.refus.forbidden': 'Vous ne pouvez pas modifier cette affaire.',
	'card.sleep.refus.network': 'La demande n’a pas abouti : réessayez.',
	'card.sleep.refus.unknown': 'La demande a échoué.',
	'card.header.edit.open': 'Modifier',
	// Le nom accessible nomme CE QU'ELLE MODIFIE : « Modifier » seul ne dirait pas quoi, hors
	// contexte visuel (§15 bis.9).
	'card.header.edit.open.aria': "Modifier les informations de l'affaire",
	// « Terminer » et non « Enregistrer » : chaque champ a DÉJÀ écrit sa valeur (§5.7 ter), et
	// promettre une écriture qui a eu lieu ferait croire qu'elle restait à faire.
	'card.header.edit.close': 'Terminer',
	'card.header.edit.title': 'Titre',
	'card.header.edit.currency': 'Devise',
	'card.header.edit.deadline': 'Échéance',
	'card.header.edit.owner.none': 'Aucun responsable',
	'card.header.edit.owner.loading': 'Chargement des membres…',
	// Une liste que l'on n'a pas pu lire est NOMMÉE, jamais vide en silence : un sélecteur sans
	// option se lirait comme un workspace sans membre.
	'card.header.edit.owner.failed': "La liste des membres n'a pas pu être lue.",
	'card.header.edit.saving': 'Enregistrement…',
	'card.header.edit.saved': 'Enregistré',
	// LES SIX ISSUES DE REFUS, dictionnaire fermé classé sur le code HTTP et le SQLSTATE
	// (§15 bis.7) — jamais le message du serveur, qui n'est pas un texte pour un humain.
	//
	// « Sans effet » n'est NI un succès NI une erreur : la politique a filtré la ligne avant la
	// mise à jour, et le serveur rend 200 avec zéro ligne. C'est MESURÉ avec le jeton du lecteur.
	'card.header.edit.refus.noeffect':
		"Rien n'a été enregistré : votre compte ne peut pas modifier cette affaire.",
	'card.header.edit.refus.invalid': 'Cette valeur ne convient pas à ce champ.',
	'card.header.edit.refus.notfound':
		"Cette personne n'est plus membre de l'espace de travail : rouvrez la liste.",
	'card.header.edit.refus.forbidden': "L'enregistrement a été refusé.",
	'card.header.edit.refus.network': "La connexion a échoué : réessayez.",
	'card.header.edit.refus.unknown': "L'enregistrement a échoué.",
	// Le geste de mise à la corbeille d'une affaire — CRM-077, docs/SPEC-corbeille.md §4 ter.
	// Le libellé de la commande nomme le GESTE, jamais l'objet : c'est la confirmation qui nomme
	// l'affaire (docs/DESIGN_SYSTEM.md §5.3, §6).
	'card.trash.action': 'Mettre à la corbeille',
	'card.trash.confirm.title': "Mettre l'affaire « {titre} » à la corbeille ?",
	'card.trash.confirm.body':
		"Elle sera retirée du board, de la vue liste et de la recherche sans être supprimée, et se restaure depuis la corbeille.",
	'card.trash.confirm.action': 'Mettre à la corbeille',
	'card.trash.cancel': 'Annuler',
	// « Sans effet » n'est ni un succès ni une erreur (§4 ter.3) : la politique a filtré la ligne
	// avant la mise à jour, et l'écran le dit plutôt que d'annoncer un retrait qui n'a pas eu lieu.
	'card.trash.noeffect': "Aucune modification : votre compte ne peut pas écrire dans cette affaire.",
	'card.trash.refus.forbidden': "Votre compte n'a pas le droit de retirer cette affaire.",
	'card.trash.refus.network': "La requête n'a pas abouti. Réessayer relance le retrait.",
	'card.trash.refus.unknown': "Le retrait a été refusé, sans motif exploitable.",
	'card.trashed.title': 'Affaire mise à la corbeille',
	'card.trashed.body':
		"Elle n'apparaît plus dans le channel et reste restaurable depuis la corbeille, où son nom et la date du retrait sont conservés.",
	'card.trashed.channel': 'Revenir au channel',
	'card.trashed.trash': 'Ouvrir la corbeille',

	'route.notfound.title': 'Page introuvable',
	'route.notfound.body': "Cette adresse ne correspond à aucun écran de l'application.",
	'route.notfound.action': "Revenir à l'accueil",

	// --- Formulaire conditionnel (docs/SPEC-form-composer.md §4) ---------------------------
	'form.title': 'Formulaire de la card',
	'form.step.prefix': 'Étape courante :',
	'form.empty': 'Aucun champ à afficher pour cette étape.',
	'form.required.sr': '(champ requis)',
	// Révisé par la décision 688 (INC-134) : l'étape nommée est toujours l'étape COURANTE — « pour passer à » demandait
	// de rejoindre l'étape où l'affaire se trouve déjà (docs/SPEC-form-composer.md §4.4).
	'form.required.reason': "Requis à l'étape {etape}",
	'form.missing': "Ce champ est requis et n'est pas renseigné.",
	'form.select.none': '— Aucun choix —',
	'form.other.summary': "Informations d'autres étapes",
	'form.other.readonly': "Ces champs ne sont pas demandés à l'étape courante : ils sont consultables, pas modifiables.",

	// --- Reprise d'un déplacement refusé (docs/SPEC-form-composer.md §4 ter) ---------------
	// L'étape de DESTINATION n'est pas nommée : l'adresse ne la porte pas, et l'inventer serait une
	// invention (§4 ter.5, §4 ter.9).
	'form.demanded': 'Exigé par le déplacement que vous avez demandé',

	// --- Saisie depuis la fiche (docs/SPEC-form-composer.md §4 bis) ------------------------
	'form.save.saving': 'Enregistrement…',
	'form.save.saved': 'Enregistré',
	'form.save.refus.invalid': "Cette valeur ne convient pas au type de ce champ. Elle n'a pas été enregistrée.",
	'form.save.refus.forbidden':
		"Vous n'avez pas le droit d'écrire sur ce channel. La valeur n'a pas été enregistrée.",
	'form.save.refus.network': "La connexion a échoué : la valeur n'a pas été enregistrée. Réessayez.",
	'form.save.refus.unknown': "L'enregistrement a échoué. Réessayez.",

	// --- Sélecteurs de contact et de membre (docs/SPEC-contacts.md §13.5) ------------------
	// `{identifiant}` est un paramètre, jamais une concaténation (CLAUDE.md §23) : une langue qui
	// place son complément avant son verbe doit pouvoir déplacer le marqueur.
	'form.reference.loading': 'Chargement…',
	'form.reference.retry': 'Réessayer',
	'form.reference.unknown': 'Référence inconnue ({identifiant})',
	'form.reference.empty.contact': "Cet espace de travail n'a aucun contact.",
	'form.reference.empty.user': "Cet espace de travail n'a aucun membre.",
	'form.reference.error.contact': "La liste des contacts n'a pas pu être lue.",
	'form.reference.error.user': "La liste des membres n'a pas pu être lue.",

	// --- Board kanban (docs/SPEC-workflow-engine.md §7) ------------------------------------
	'board.aria': 'Board du channel',
	'board.column.empty': 'Aucune affaire à cette étape.',

	// --- Les couloirs du board (CRM-130 T2, docs/SPEC-couloirs.md §6, docs/DESIGN_SYSTEM.md §5.118) -------------------
	'lanes.columns.aria': 'Étapes du board',
	'lanes.band.aria': 'Couloir {nom}',
	'lanes.out': 'Hors couloir',
	'lanes.out.aria': 'Affaires hors couloir',
	'lanes.collapse': 'Replier le couloir {nom}',
	'lanes.expand': 'Déplier le couloir {nom}',
	'lanes.count.one': '1 affaire',
	'lanes.count.other': '{n} affaires',
	'lanes.kind.rule': 'Couloir par règle',
	'lanes.kind.manual': 'Couloir par sélection',
	'lanes.imported': 'Couloir général, importé : le modifier le modifie pour tous les channels qui l’utilisent',
	'lanes.empty': 'Aucune affaire dans ce couloir',
	'lanes.error': 'Les couloirs n’ont pas pu être lus.',
	'lanes.error.retry': 'Réessayer',
	'live.lanes.collapsed': 'Couloir replié',
	'live.lanes.expanded': 'Couloir déplié',
	'live.lanes.session.collapsed': 'Couloir replié pour vous seul',
	'live.lanes.session.expanded': 'Couloir déplié pour vous seul',
	'live.lanes.refused': 'Le repli n’a pas pu être enregistré pour tout le monde',

	// --- Les gestes de l'écran sur les couloirs (CRM-130 T3, docs/SPEC-couloirs.md §7.6, docs/DESIGN_SYSTEM.md §5.119) -----------
	// Les guillemets français encadrent leur contenu d'espaces INSÉCABLES (§5.51) : jamais un « X » qui se coupe en fin de ligne.
	'lanes.menu.bouton': 'Couloirs',
	'lanes.menu.panneau': 'Couloirs du board',
	'lanes.menu.nouveauRegle': 'Nouveau couloir par règle…',
	'lanes.menu.nouveauSelection': 'Nouveau couloir par sélection…',
	'lanes.menu.importer': 'Importer un couloir…',
	'lanes.menu.motif.admin':
		'Un couloir du track ou de l’espace ne se modifie que par les administrateurs de l’espace : ses commandes restent visibles mais sont inactives.',
	'lanes.bande.menu': 'Actions du couloir {nom}',
	'lanes.action.modifier': 'Modifier…',
	'lanes.action.monter': 'Monter',
	'lanes.action.descendre': 'Descendre',
	'lanes.action.ajouter': 'Ajouter des affaires…',
	'lanes.action.sortir': 'Sortir des affaires…',
	'lanes.action.retirer': 'Retirer de ce channel',
	'lanes.action.supprimer': 'Supprimer…',
	'lanes.action.supprimerTous': 'Supprimer pour tous les channels…',
	'lanes.form.titre.creer': 'Nouveau couloir par règle',
	'lanes.form.titre.modifier': 'Modifier le couloir «\u00a0{nom}\u00a0»',
	'lanes.form.nom': 'Nom',
	'lanes.form.portee': 'Portée',
	'lanes.form.portee.channel': 'Ce channel',
	'lanes.form.portee.track': 'Tout le track',
	'lanes.form.portee.workspace': 'Tout l’espace',
	'lanes.form.portee.admin': 'Réservé aux administrateurs de l’espace',
	'lanes.form.portee.dite': 'Portée : {portee}',
	'lanes.form.etape.workflow':
		'L’étape est celle du workflow de ce channel ; dans un channel d’un autre workflow, cette règle ne retiendra rien.',
	'lanes.form.inactif': 'Sans activité depuis… jours',
	'lanes.form.inactif.aide': 'Un nombre entier de 1 à 3 650 ; vide : sans ce critère.',
	'lanes.form.inactif.erreur': 'Indiquez un nombre entier de 1 à 3 650.',
	'lanes.form.regleVide': 'Choisissez au moins un critère : une règle vide retiendrait toutes les affaires du channel.',
	'lanes.form.apercu.calcul': 'Calcul de l’aperçu…',
	'lanes.form.apercu.one': 'Cette règle retient 1 affaire de ce channel.',
	'lanes.form.apercu.other': 'Cette règle retient {n} affaires de ce channel.',
	'lanes.form.apercu.echec': 'L’aperçu n’a pas pu être calculé.',
	'lanes.form.apercu.general': 'Les autres channels qui l’importent auront leur propre effectif.',
	'lanes.form.partage': 'Ce couloir est utilisé par {n} channels : le modifier le modifie pour tous.',
	'lanes.form.chargement': 'Lecture de la règle…',
	'lanes.form.fuseau.echec':
		'Le fuseau de l’espace n’a pas pu être lu : les champs de l’affaire ne peuvent pas filtrer pour le moment.',
	'lanes.form.lectures.echec':
		'Les étiquettes ou les champs de l’affaire n’ont pas pu être lus : ces critères ne sont pas proposés pour le moment.',
	'lanes.form.chargement.echec': 'La règle du couloir n’a pas pu être lue.',
	'lanes.form.creer': 'Créer le couloir',
	'lanes.form.creer.encours': 'Création…',
	'lanes.form.enregistrer': 'Enregistrer',
	'lanes.form.enregistrer.encours': 'Enregistrement…',
	'lanes.form.fermer': 'Fermer',
	'lanes.select.aria': 'Sélection d’affaires',
	'lanes.select.compte.zero': 'Aucune affaire sélectionnée',
	'lanes.select.compte.one': '1 affaire sélectionnée',
	'lanes.select.compte.other': '{n} affaires sélectionnées',
	'lanes.select.vide': 'Le couloir sera créé vide.',
	'lanes.select.glisser': 'Le glisser-déposer d’étape est suspendu pendant la sélection.',
	'lanes.select.ajouter.zero': 'Ajouter au couloir «\u00a0{nom}\u00a0»',
	'lanes.select.ajouter.one': 'Ajouter 1 affaire au couloir «\u00a0{nom}\u00a0»',
	'lanes.select.ajouter.other': 'Ajouter {n} affaires au couloir «\u00a0{nom}\u00a0»',
	'lanes.select.sortir.zero': 'Sortir du couloir «\u00a0{nom}\u00a0»',
	'lanes.select.sortir.one': 'Sortir 1 affaire du couloir «\u00a0{nom}\u00a0»',
	'lanes.select.sortir.other': 'Sortir {n} affaires du couloir «\u00a0{nom}\u00a0»',
	'lanes.select.exclusivite.one': '1 de ces affaires quittera son couloir actuel.',
	'lanes.select.exclusivite.other': '{n} de ces affaires quitteront leur couloir actuel.',
	'lanes.select.case': 'Sélectionner «\u00a0{titre}\u00a0»',
	'lanes.select.dejaLa': 'Déjà dans ce couloir',
	'lanes.select.court': 'Sélectionner',
	'lanes.import.titre': 'Importer un couloir',
	'lanes.import.nature.rule': 'Par règle',
	'lanes.import.nature.manual': 'Par sélection',
	'lanes.import.portee.track': 'Du track',
	'lanes.import.portee.workspace': 'De l’espace',
	'lanes.import.utilise.zero': 'Utilisé dans aucun channel',
	'lanes.import.utilise.one': 'Utilisé dans 1 channel',
	'lanes.import.utilise.other': 'Utilisé dans {n} channels',
	'lanes.import.action': 'Importer',
	'lanes.import.action.aria': 'Importer le couloir «\u00a0{nom}\u00a0»',
	'lanes.import.vide': 'Aucun couloir à importer : ceux du track et de l’espace sont déjà dans ce channel, ou n’existent pas encore.',
	'lanes.import.chargement': 'Lecture des couloirs à importer',
	'lanes.import.echec': 'Les couloirs à importer n’ont pas pu être lus.',
	'lanes.delete.question': 'Supprimer le couloir «\u00a0{nom}\u00a0» ?',
	'lanes.delete.corps':
		'Les affaires ne sont pas touchées : elles reviennent hors couloir ou dans un autre couloir. Une sélection manuelle est perdue.',
	'lanes.delete.tous.question': 'Supprimer le couloir «\u00a0{nom}\u00a0» pour tous les channels ?',
	'lanes.delete.tous.corps.one': 'Ce couloir est utilisé par 1 channel. Le supprimer le retire de tous. Les affaires ne sont pas touchées.',
	'lanes.delete.tous.corps.other':
		'Ce couloir est utilisé par {n} channels. Le supprimer le retire de tous. Les affaires ne sont pas touchées.',
	'lanes.delete.action': 'Supprimer',
	'lanes.error.nomPris': 'Un couloir porte déjà ce nom.',
	'lanes.error.regle': 'Cette règle n’est pas valide.',
	'lanes.error.droit': 'Vous n’avez pas le droit de faire ce geste.',
	'lanes.error.introuvable': 'Ce couloir n’existe plus.',
	'lanes.error.dejaLie': 'Ce couloir est déjà dans ce channel.',
	'lanes.error.conflit.one': '1 de ses affaires est déjà dans un autre couloir manuel de ce channel : l’import est refusé.',
	'lanes.error.conflit.other': '{n} de ses affaires sont déjà dans un autre couloir manuel de ce channel : l’import est refusé.',
	'lanes.error.selection': 'La sélection ne peut pas être enregistrée : le board a changé. Relisez-le.',
	'lanes.error.autre': 'Le geste n’a pas pu être enregistré. Réessayez.',
	'live.lanes.created': 'Couloir «\u00a0{nom}\u00a0» créé',
	'live.lanes.createdWith.one': 'Couloir «\u00a0{nom}\u00a0» créé avec 1 affaire',
	'live.lanes.createdWith.other': 'Couloir «\u00a0{nom}\u00a0» créé avec {n} affaires',
	'live.lanes.saved': 'Couloir «\u00a0{nom}\u00a0» enregistré',
	'live.lanes.deleted': 'Couloir «\u00a0{nom}\u00a0» supprimé',
	'live.lanes.unlinked': 'Couloir «\u00a0{nom}\u00a0» retiré de ce channel',
	'live.lanes.imported': 'Couloir «\u00a0{nom}\u00a0» importé',
	'live.lanes.up': 'Couloir «\u00a0{nom}\u00a0» monté, position {rang} sur {total}',
	'live.lanes.down': 'Couloir «\u00a0{nom}\u00a0» descendu, position {rang} sur {total}',
	'live.lanes.placed.one': '1 affaire ajoutée au couloir «\u00a0{nom}\u00a0»',
	'live.lanes.placed.other': '{n} affaires ajoutées au couloir «\u00a0{nom}\u00a0»',
	'live.lanes.unplaced.one': '1 affaire sortie du couloir «\u00a0{nom}\u00a0»',
	'live.lanes.unplaced.other': '{n} affaires sorties du couloir «\u00a0{nom}\u00a0»',

	// --- Nouvelle affaire (CRM-095, docs/SPEC-cards.md §18.3, docs/DESIGN_SYSTEM.md §5.50) ----------
	// Les quatre refus sont ceux du §18.3, mot pour mot : un même refus ne se formule pas de deux façons
	// selon l'écran — le board ou la vue liste — d'où il a été demandé (§5.3 sexies).
	'affaire.creation.commande': 'Nouvelle affaire',
	// L'action de la colonne initiale vide dit « une » et non « la première » : une colonne vide en mode
	// masqué peut porter des affaires en sommeil (docs/SPEC-cards.md §16.12), et « la première » mentirait.
	'affaire.creation.colonne': 'Créer une affaire',
	'affaire.creation.aria': 'Nouvelle affaire',
	'affaire.creation.titre': 'Titre',
	'affaire.creation.creer': 'Créer',
	'affaire.creation.encours': 'Création…',
	'affaire.creation.annuler': 'Annuler',
	'affaire.creation.refus.ferme': "Ce channel est archivé ou à la corbeille : une affaire n'y naît plus.",
	'affaire.creation.refus.initiale': "Le workflow de ce channel n'a pas d'étape initiale.",
	'affaire.creation.refus.initiale.lien': "Ouvrir l'éditeur de workflows",
	'affaire.creation.refus.interdit': "Vous ne pouvez pas créer d'affaire dans ce channel.",
	'affaire.creation.refus.modele': "Ce modèle n'est plus proposé pour ce channel : choisissez-en un autre, ou aucun.",
	'affaire.creation.modele': 'Modèle',
	'affaire.creation.modele.aucun': 'Aucun modèle',
	'affaire.creation.refus.panne': "L'affaire n'a pas pu être créée. Réessayez.",
	'board.age.days': 'j dans cette étape',
	// LE MENU EST CELUI DES ACTIONS DE LA CARTE, PLUS CELUI DE SES SEULS DÉPLACEMENTS
	// (docs/SPEC-cards.md §16.13.1) : il porte le sommeil, donc « Déplacer » ne le nomme plus.
	'board.menu.open': 'Actions',
	'board.menu.section.transitions': 'Déplacer vers',
	'board.menu.section.sommeil': 'Sommeil',
	'board.menu.none': 'Aucun déplacement déclaré depuis cette étape',
	// Clé **paramétrée** : le repli du libellé d'une transition nomme son étape d'arrivée sans que
	// le composant construise la phrase (docs/SPEC-workflow-engine.md §7.5, CLAUDE.md §23).
	'board.transition.fallback': 'Passer à {etape}',
	'board.comment.label': 'Motif exigé pour passer à',
	// RÉVISÉ le 2026-09-29 (INC-259, décision 612) : `move_card` écrit le motif dans `card_comments`
	// depuis la clôture d'INC-048 — la phrase disait qu'il n'était « pas encore conservé ».
	'board.comment.stored':
		"Ce motif est exigé pour valider le déplacement. Il est conservé dans l'historique de l'affaire, comme un commentaire.",
	'board.comment.submit': 'Déplacer',
	'board.comment.cancel': 'Annuler',
	'board.refusal.dismiss': 'Fermer',
	'board.refusal.fill': 'Renseigner ces champs',
	'board.refusal.card_not_found':
		"Cette affaire n'est plus accessible. Rechargez le board pour voir son état réel.",
	'board.refusal.forbidden': "Votre compte n'a pas le droit d'écrire dans ce channel.",
	'board.refusal.step_not_in_workflow':
		"Cette étape n'appartient pas au workflow de l'affaire.",
	'board.refusal.transition_not_allowed':
		"Ce déplacement n'est pas déclaré dans le workflow de l'affaire.",
	'board.refusal.comment_required': 'Ce déplacement exige un motif.',
	'board.refusal.missing_required_fields':
		"Ces questions doivent avoir une réponse avant d'entrer dans cette étape :",
	// CRM-068 T2 — docs/SPEC-checklists.md §3.4, docs/DESIGN_SYSTEM.md §5.7 quinquies.
	// `CRM-068` T3b — le lien du bandeau vers le bloc « Checklist » de la fiche (docs/DESIGN_SYSTEM.md §5.7 quinquies).
	'board.refusal.check': 'Cocher ces points',
	'board.refusal.checklist_incomplete': 'Ces points de la checklist doivent être cochés avant ce déplacement :',
	'board.refusal.anonyme':
		'Déplacer une affaire exige une session. Connectez-vous, puis réessayez.',
	'board.refusal.unknown': 'Le serveur a refusé ce déplacement sans motif connu de cet écran :',

	// --- Vue liste (docs/SPEC-cards.md §12) ------------------------------------------------
	'liste.aria': 'Affaires du channel',
	'liste.vue.aria': 'Vue du channel',
	'liste.vue.board': 'Tableau',
	'liste.vue.liste': 'Liste',
	'liste.filtres.aria': 'Filtres de la liste',
	'liste.filtre.etape': 'Étape',
	'liste.filtre.etape.toutes': 'Toutes les étapes',
	'liste.filtre.recherche': 'Rechercher une affaire',
	'liste.filtre.recherche.submit': 'Rechercher',
	'liste.filtre.effacer': 'Effacer les filtres',
	// UNE SEULE CLÉ POUR LA CASE ET POUR L'ACTION DES ÉTATS VIDES (§16.12.6) : c'est le même geste,
	// et deux libellés pour un geste unique se mettraient à diverger.
	'sommeil.afficher': 'Afficher les affaires en sommeil',
	'sommeil.barre.aria': 'Affichage des affaires en sommeil',
	'liste.colonne.title': 'Affaire',
	'liste.colonne.owner': 'Responsable',
	'liste.colonne.etape': 'Étape',
	'liste.colonne.amount': 'Montant',
	'liste.colonne.next_action': 'Prochaine action',
	'liste.colonne.next_action_at': 'Échéance',
	// Paramétrée, jamais construite par concaténation (CLAUDE.md §23, décision 180).
	'liste.tri.aria': 'Trier par {colonne}',
	'liste.total': 'Affaires : {total}',
	'liste.page.position': 'Page {rang} sur {pages}',
	'liste.page.precedente': 'Page précédente',
	'liste.page.suivante': 'Page suivante',
	'liste.empty.title': 'Aucune affaire dans ce channel',
	// RÉVISÉ par CRM-095 T2 (docs/SPEC-cards.md §18.4 bis) : le bouton est au-dessus du tableau.
	'liste.empty.body': 'Créez la première avec « Nouvelle affaire », ci-dessus.',
	// LE SOMMEIL A SON PROPRE ÉTAT VIDE, et ce n'est pas une nuance de rédaction (§16.12.6) : le
	// défaut masque les affaires endormies, donc « aucune affaire dans ce channel » serait FAUX sur
	// un channel dont toutes les affaires dorment. La liste ne prétend pourtant pas savoir s'il en
	// dort — « aucune affaire éveillée » est vrai dans les deux cas, et un second comptage à chaque
	// page pour les distinguer serait une requête payée sur tous les chargements pour un cas de bord.
	'liste.empty.sommeil.title': 'Aucune affaire éveillée dans ce channel',
	'liste.empty.sommeil.body':
		'Les affaires en sommeil sont masquées par défaut. Affichez-les pour voir si ce channel en porte.',
	'liste.filtered.title': 'Aucune affaire ne correspond',
	'liste.filtered.body':
		'Aucune affaire de ce channel ne répond aux filtres appliqués. Effacez-les pour revoir la liste entière.',
	'liste.gone.title': "Cette page n'existe plus",
	'liste.gone.body':
		"Le nombre d'affaires a diminué depuis l'ouverture de cette page : le rang demandé dépasse désormais la dernière page.",
	'liste.gone.action': 'Revenir à la première page',

	// --- États (docs/DESIGN_SYSTEM.md §5.8) ----------------------------------------------
	'state.loading.aria': 'Chargement en cours',
	'state.error.title': 'Chargement impossible',
	'state.error.network': "Le serveur n'a pas répondu. Vérifiez que l'instance est démarrée, puis réessayez.",
	'state.error.unknown': "Une erreur inattendue s'est produite pendant le chargement.",
	'state.error.retry': 'Réessayer',
	'state.forbidden.title': 'Accès refusé',
	'state.forbidden.body': "Votre compte n'a pas les droits nécessaires sur cette ressource. Demandez l'accès à un administrateur de l'espace de travail.",

	// --- Configuration ------------------------------------------------------------------
	'config.error.title': 'Configuration incomplète',
	'config.error.body':
		"L'application n'a pas reçu l'adresse de l'API ou sa clé publique. Elle ne peut donc joindre aucun serveur.",
	'config.error.detail': 'Variables attendues au build : VITE_SUPABASE_URL et VITE_SUPABASE_ANON_KEY.',

	// --- Panneau de commentaires — CRM-043, docs/DESIGN_SYSTEM.md §5.10 ------------------
	'comments.title': 'Historique et discussion',
	'comments.aria': 'Fil de cette affaire',
	'comments.empty.title': 'Aucun événement pour le moment',
	'comments.empty.body': 'Cette affaire n’a encore aucune histoire à raconter.',
	'timeline.filters.aria': 'Filtres du fil',
	'timeline.filter.discussion': 'Discussion',
	'timeline.filter.activites': 'Activités',
	'timeline.filter.etapes': 'Étapes',
	'timeline.filter.champs': 'Champs',
	'timeline.filter.organisation': 'Organisation',
	'timeline.filter.cycle': 'Cycle de vie',
	'timeline.filtered.title': 'Aucun élément pour ces filtres',
	'timeline.filtered.body': 'Réactivez une famille pour revoir le fil complet.',
	'timeline.event.created': 'Affaire créée',
	'timeline.event.created.import': 'Affaire créée par import',
	'timeline.event.moved': 'Étape franchie',
	'timeline.event.channel_changed': 'Dossier changé',
	'timeline.event.workflow_changed': 'Workflow modifié',
	'timeline.event.assigned': 'Responsable modifié',
	'timeline.event.archived': 'Affaire archivée',
	'timeline.event.unarchived': 'Affaire désarchivée',
	'timeline.event.trashed': 'Affaire mise à la corbeille',
	'timeline.event.restored': 'Affaire restaurée',
	'timeline.event.field_changed': 'Champ renseigné',
	// `CRM-112` T3.d — docs/DESIGN_SYSTEM.md §5.89.
	'timeline.detail.commonField': '{nom} — champ de l’affaire',
	'timeline.event.mail_received': 'Message reçu',
	// `CRM-058` §19.5 — INC-220. Le type existait en base depuis la migration `0030` et n'avait
	// jamais eu de libellé : neuf lignes du fil se lisaient « Événement ».
	'timeline.event.mail_sent': 'Message envoyé',
	// `CRM-055` tranche 2 §16.5.3 — le libellé nomme le GESTE du point de vue de l'affaire, non
	// celui du message : « Message déclassé » emploierait le vocabulaire de la base, que l'écran
	// n'expose jamais. Le détail porte l'objet du message, lu dans le payload faute de pouvoir
	// être résolu — le geste vient précisément de le détacher de cette affaire.
	'timeline.event.mail_unclassified': 'Message retiré de l’affaire',
	'timeline.event.snoozed': 'Affaire mise en sommeil',
	'timeline.event.woken': 'Affaire réveillée',
	// `CRM-062` tranche 3b — docs/SPEC-relances.md §10.3.1. Le libellé nomme le FAIT, pas la
	// mécanique : « Affaire figée » décrirait un état, or la ligne du fil date un geste. Le mot
	// `stalled` est le vocabulaire de la base, jamais celui de l'écran.
	'timeline.event.stalled': 'Relance automatique',
	// `CRM-060` tranche 5 — docs/SPEC-contacts.md §19.5. Les libellés nomment le GESTE, et le
	// détail porte le nom du contact, résolu à la lecture : le payload n'en porte aucun (§14.6),
	// un nom recopié dans un événement immuable deviendrait faux au premier renommage.
	'timeline.event.attached': 'Rattachée à un channel',
	'timeline.event.detached': 'Rattachement retiré',
	'timeline.event.track_moved': 'Déplacée avec son track',
	'timeline.event.track_moved.detail': '« {track} » : {depart} → {arrivee}',
	'timeline.event.contact_linked': 'Contact rattaché',
	'timeline.event.contact_unlinked': 'Contact détaché',
	'timeline.event.contact_role_changed': 'Rôle du contact modifié',
	// `CRM-068` T3a — docs/SPEC-checklists.md §3.6. Le détail porte le libellé du point, lu dans le payload.
	'timeline.event.checklist_checked': 'Point de checklist coché',
	'timeline.event.checklist_unchecked': 'Point de checklist décoché',
	// Le récapitulatif quotidien — CRM-069 T5, docs/DESIGN_SYSTEM.md §5.74.
	'settings.digest.legend': 'Par email',
	'settings.digest.label': 'Recevoir chaque matin le récapitulatif de {espace}',
	'settings.digest.body':
		'Vers 7 h : vos actions en retard ou dues aujourd’hui, vos mentions non lues, vos affaires figées. Rien n’est envoyé les jours où il n’y a rien.',
	'settings.digest.loading': 'Chargement du récapitulatif…',
	'settings.digest.error': 'Le récapitulatif n’a pas pu être lu.',
	'settings.digest.saved.on': 'Vous recevrez le récapitulatif chaque matin.',
	'settings.digest.saved.off': 'Vous ne recevrez plus le récapitulatif.',
	'settings.digest.refus.forbidden': 'Ce récapitulatif n’est pas ouvert à votre compte dans cet espace.',
	'settings.digest.refus.panne': 'Votre choix n’a pas pu être enregistré. Réessayez.',
	'timeline.event.label_added': 'Étiquette posée',
	'timeline.event.label_removed': 'Étiquette retirée',
	// Deux formes, et l'accord est POSÉ plutôt que construit par concaténation (§10) : un
	// rattachement sans rôle est légitime — le §12 laisse le rôle libre et facultatif.
	'timeline.contact.avecRole': '{contact} ({role})',
	'timeline.contact.roleChange': '{contact} : {avant} → {apres}',
	'timeline.contact.sansRole': 'aucun rôle',
	// Trois formes, et l'accord est POSÉ plutôt que construit par concaténation (§10). La borne du
	// §2.5 étant large, un retard de zéro est légitime : il se dit autrement, sans quoi « 0 jours
	// de retard » se lirait comme une erreur de calcul.
	'timeline.stalled.days': '{retard} jours de retard, pour un seuil de {seuil} jours',
	'timeline.stalled.oneDay': '1 jour de retard, pour un seuil de {seuil} jours',
	'timeline.stalled.onThreshold': 'atteint son seuil de {seuil} jours',
	'timeline.event.unknown': 'Événement',
	// Le fil nomme le courrier qu'il annonce — un événement qui ne dit pas de quel message il
	// parle n'est pas une mémoire (docs/SPEC-mail-subsystem.md §18.6).
	'timeline.mail.summary': '{objet} — de {expediteur}',
	'comments.error.title': 'Discussion indisponible',
	'comments.deleted': 'Commentaire supprimé',
	'comments.author.deleted': 'Compte supprimé',
	'comments.author.unavailable': 'Auteur indisponible',
	'comments.edited': 'modifié',
	'comments.edited.title': 'Modifié le',
	'comments.compose.label': 'Votre commentaire',
	'comments.compose.placeholder': 'Écrire un commentaire…',
	'comments.compose.submit': 'Publier',
	'comments.compose.sending': 'Publication…',
	'comments.refus.forbidden': "Vous ne pouvez pas commenter cette affaire. Votre texte est conservé ci-dessus.",
	'comments.refus.invalide': 'Un commentaire ne peut être vide ni dépasser 10 000 caractères.',
	'comments.refus.network': "Le commentaire n'a pas pu être envoyé. Vérifiez votre connexion, puis réessayez.",
	'comments.refus.unknown': "Le commentaire n'a pas pu être publié.",
	'comments.refus.supprime': 'Ce commentaire a été supprimé : il ne peut plus être modifié.',
	// Le second `P0001` du trigger, distingué du premier (décision 376). Le message dit ce que
	// l'appelant PEUT faire, et non seulement ce qui lui est refusé : un modérateur bloqué sans
	// autre indication chercherait la panne là où il n'y en a pas.
	'comments.refus.moderation':
		"Le commentaire d'une autre personne ne peut pas être modifié. Vous pouvez seulement le retirer.",
	// Actions de l'auteur — docs/DESIGN_SYSTEM.md §5.10. Le libellé de suppression nomme le
	// caractère irréversible du geste plutôt que de le laisser à la confirmation seule.
	'comments.action.edit': 'Modifier',
	'comments.action.delete': 'Supprimer',
	'comments.edit.label': 'Corriger votre commentaire',
	'comments.edit.save': 'Enregistrer',
	'comments.edit.saving': 'Enregistrement…',
	'comments.edit.cancel': 'Annuler',
	'comments.delete.confirm.title': 'Supprimer ce commentaire ?',
	'comments.delete.confirm.body':
		'Le texte sera définitivement effacé. La place du commentaire reste visible dans le fil.',
	'comments.delete.confirm.action': 'Supprimer définitivement',
	'comments.delete.confirm.cancel': 'Conserver',
	'comments.delete.deleting': 'Suppression…',
	// Modération — docs/DESIGN_SYSTEM.md §5.10, docs/SPEC-cards.md §13.6. Le libellé de l'action est
	// celui de l'auteur : c'est le MÊME geste, et lui inventer un mot de métier — « modérer »,
	// « retirer » — obligerait l'utilisateur à deviner qu'ils désignent la même chose. La
	// confirmation, elle, est DISTINCTE : elle nomme le propriétaire du propos et la trace laissée.
	'comments.moderation.confirm.title': 'Retirer le commentaire d’une autre personne ?',
	'comments.moderation.confirm.body':
		'Le texte sera définitivement effacé et la place du commentaire restera visible dans le fil. '
		+ 'Ce retrait sera enregistré sous votre nom.',
	'comments.moderation.confirm.action': 'Retirer définitivement',
	// La pierre tombale d'un retrait par un tiers, distinguée de celle d'une suppression par
	// l'auteur. Le NOM du modérateur n'est pas nommé — docs/SPEC-cards.md §13.13, point 7.
	'comments.deleted.moderation': 'Commentaire retiré par la modération',
	'comments.geste.sans-effet':
		"Ce commentaire n'est plus le vôtre, ou vous n'écrivez plus sur cette affaire : rien n'a été modifié.",

	// --- Sélecteur de mentions du composeur — `CRM-064` sous-tranche 3b -------------------
	// docs/SPEC-notifications.md §33 à §36, docs/DESIGN_SYSTEM.md §5.44.
	//
	// LE LIBELLÉ DE LA COMMANDE PORTE LE COMPTE, et il est paramétré plutôt que concaténé
	// (`CLAUDE.md` §23) : un auteur qui replie le sélecteur ne saurait plus, sinon, qui son
	// commentaire mentionne. Deux clés et non une, parce que « Mentionner » et « Mentionner
	// (2) » ne sont pas la même phrase avec un morceau optionnel : une langue peut les
	// construire tout autrement.
	'comments.mentions.toggle': 'Mentionner',
	'comments.mentions.toggle.count': 'Mentionner ({compte})',
	'comments.mentions.legend': 'Personnes à prévenir',
	'comments.mentions.loading': 'Chargement des personnes…',
	'comments.mentions.error': 'La liste des personnes n’a pas pu être chargée.',
	'comments.mentions.retry': 'Réessayer',
	// L'ÉTAT VIDE EST UN ÉTAT SAIN, PAS UN MANQUE, et il n'offre aucune action : aucun écran du
	// produit ne donne accès à une affaire, et un bouton y serait un chemin vers nulle part.
	'comments.mentions.empty': 'Personne d’autre ne peut lire cette affaire.',
	// LE REFUS PARTIEL NOMME LES PERSONNES (§35.4). La liste des noms est une DONNÉE, composée
	// par le module et passée en paramètre ; la phrase, elle, reste dans le dictionnaire.
	'comments.mentions.partiel':
		'Votre commentaire est publié, mais {noms} n’a pas pu être mentionné : {cause}',
	'comments.mentions.partiel.pluriel':
		'Votre commentaire est publié, mais ces personnes n’ont pas pu être mentionnées : {noms} — {cause}',
	// Les causes, telles que le §35.4 les traduit. Aucune n'invente de message pour un code
	// inconnu : `unknown` dit ce qu'il sait, c'est-à-dire rien de plus que l'échec.
	'comments.mentions.refus.destinataire-sans-acces':
		'cette personne ne peut pas lire cette affaire.',
	'comments.mentions.refus.commentaire-supprime':
		'ce commentaire a été supprimé et ne reçoit plus de mention.',
	'comments.mentions.refus.commentaire-introuvable': 'ce commentaire est introuvable.',
	'comments.mentions.refus.forbidden': 'vous ne pouvez pas mentionner sur ce commentaire.',
	'comments.mentions.refus.network': 'la mention n’a pas pu être envoyée. Vérifiez votre connexion.',
	'comments.mentions.refus.unknown': 'la mention n’a pas pu être posée.',
	'timeline.actor': 'par {nom}',

	// --- Région d'annonces (docs/DESIGN_SYSTEM.md §8) ------------------------------------
	'live.aria': 'Annonces',
	'live.workspaces.loaded': 'Espaces de travail chargés',
	'live.workspaces.empty': 'Aucun espace de travail accessible',
	'live.workspaces.error': 'Le chargement des espaces de travail a échoué',
	'live.tracks.loaded': 'Tracks chargés',
	'live.tracks.empty': 'Aucun track accessible',
	'live.tracks.error': 'Le chargement des tracks a échoué',
	'live.liste.aria': 'Annonces de la liste',
	'live.liste.loaded': 'Liste des affaires mise à jour',
	'live.board.aria': 'Annonces du board',
	'live.board.moved': 'Affaire déplacée vers',
	'live.board.refused': 'Déplacement refusé',
	// UNE CARTE QUI DISPARAÎT SANS UN MOT MENT À CELUI QUI NE LA VOIT PAS (§16.13.5) : les deux
	// gestes du sommeil empruntent la région du board, ils n'en créent pas une seconde.
	'live.board.snoozed': 'Affaire mise en sommeil jusqu’au {echeance}',
	'live.board.woken': 'Affaire réveillée',
	'live.comments.aria': 'Annonces de la discussion',
	'live.comments.published': 'Commentaire publié',
	'live.comments.edited': 'Commentaire modifié',
	'live.comments.deleted': 'Commentaire supprimé',
	'live.comments.moderated': 'Commentaire retiré',

	// --- Administration de l'arborescence — CRM-075 --------------------------------------
	// docs/SPEC-administration-arborescence.md, docs/DESIGN_SYSTEM.md §5.13.
	'admin.settings.index.title': 'Sections de réglages',
	'admin.settings.index.tree': "Arborescence : tracks et channels",
	'admin.settings.index.tree.body':
		"Créer, renommer, réordonner et archiver les tracks et les channels de l'espace de travail.",
	// `CRM-070` T2 — Réglages ▸ Membres (docs/SPEC-membres.md §3.1). Le tableau réemploie `platform.membres.*` (DS §5.61).
	'admin.settings.index.members': 'Membres : personnes et rôles',
	'admin.settings.index.members.body': 'Les personnes de l’espace et leur rôle : changer un rôle, retirer quelqu’un de l’espace.',
	'admin.settings.index.audit': 'Journal d’audit',
	'admin.settings.index.audit.body': 'Les gestes sensibles de l’espace : droits, configuration, connexions, effacements. Réservé aux administrateurs.',
	'audit.title': 'Journal d’audit',
	'audit.intro': 'Les gestes sensibles de l’espace, les plus récents en tête. Le journal est tenu par la base : personne ne le modifie, et il est conservé un an.',
	'audit.forbidden.title': 'Réservé aux administrateurs',
	'audit.forbidden.body': 'Le journal d’audit de l’espace se consulte par ses administrateurs.',
	'audit.noworkspace.body': 'Le journal d’audit appartient à un espace de travail.',
	'audit.filters.aria': 'Filtres du journal',
	'audit.filter.family': 'Famille',
	'audit.filter.family.all': 'Toutes les familles',
	'audit.filter.actor': 'Acteur',
	'audit.filter.actor.all': 'Tous les acteurs',
	'audit.filter.from': 'Du',
	'audit.filter.to': 'Au',
	'audit.column.date': 'Date',
	'audit.column.actor': 'Acteur',
	'audit.column.geste': 'Geste',
	'audit.column.detail': 'Détail',
	'audit.acteur.systeme': 'Système ou compte supprimé',
	'audit.empty.title': 'Aucun geste sur cette période',
	'audit.empty.body': 'Aucune entrée du journal ne correspond à ces filtres.',
	'audit.error.title': 'Le journal n’a pas pu être lu',
	'audit.more': 'Entrées plus anciennes',
	'audit.more.loading': 'Lecture…',
	'audit.more.failed': 'Les entrées plus anciennes n’ont pas pu être lues. Réessayez.',
	'audit.family.access': 'Droits et appartenances',
	'audit.family.configuration': 'Configuration',
	'audit.family.sign_in': 'Connexions',
	'audit.family.export': 'Exports',
	'audit.family.import': 'Imports',
	'audit.family.deletion': 'Effacements et corbeille',
	'audit.family.retention': 'Rétention',
	'audit.objet.contactSupprime': 'contact supprimé',
	'audit.objet.sansLibelle': 'sans libellé',
	'audit.geste.member.added': 'Membre ajouté : {objet}',
	'audit.geste.member.role_changed': 'Rôle changé : {objet}',
	'audit.geste.member.removed': 'Membre retiré : {objet}',
	'audit.geste.invitation.created': 'Attente inscrite : {objet}',
	'audit.geste.invitation.removed': 'Attente retirée : {objet}',
	'audit.geste.track_access.granted': 'Accès à un track posé : {objet}',
	'audit.geste.track_access.revoked': 'Accès à un track retiré : {objet}',
	'audit.geste.channel_access.granted': 'Accès à un channel posé : {objet}',
	'audit.geste.channel_access.revoked': 'Accès à un channel retiré : {objet}',
	'audit.geste.workspace.updated': 'Espace modifié : {objet}',
	'audit.geste.track.created': 'Track créé : {objet}',
	'audit.geste.track.updated': 'Track modifié : {objet}',
	'audit.geste.track.trashed': 'Track mis à la corbeille : {objet}',
	'audit.geste.track.restored': 'Track restauré : {objet}',
	'audit.geste.track.destroyed': 'Track détruit : {objet}',
	'audit.geste.channel.created': 'Channel créé : {objet}',
	'audit.geste.channel.updated': 'Channel modifié : {objet}',
	'audit.geste.channel.trashed': 'Channel mis à la corbeille : {objet}',
	'audit.geste.channel.restored': 'Channel restauré : {objet}',
	'audit.geste.channel.destroyed': 'Channel détruit : {objet}',
	'audit.geste.workflow.created': 'Workflow créé : {objet}',
	'audit.geste.workflow.updated': 'Workflow modifié : {objet}',
	'audit.geste.workflow.archived': 'Workflow archivé : {objet}',
	'audit.geste.workflow.deleted': 'Workflow supprimé : {objet}',
	'audit.geste.workflow.published': 'Workflow publié : {objet}',
	'audit.geste.workflow_step.created': 'Étape ajoutée : {objet}',
	'audit.geste.workflow_step.updated': 'Étape modifiée : {objet}',
	'audit.geste.workflow_step.deleted': 'Étape retirée : {objet}',
	'audit.geste.workflow_transition.created': 'Transition ajoutée : {objet}',
	'audit.geste.workflow_transition.updated': 'Transition modifiée : {objet}',
	'audit.geste.workflow_transition.deleted': 'Transition retirée : {objet}',
	'audit.geste.workflow_node.created': 'Nœud du catalogue ajouté : {objet}',
	'audit.geste.workflow_node.updated': 'Nœud du catalogue modifié : {objet}',
	'audit.geste.workflow_node.archived': 'Nœud du catalogue archivé : {objet}',
	'audit.geste.workflow_node.deleted': 'Nœud du catalogue retiré : {objet}',
	'audit.geste.form_field.created': 'Champ ajouté : {objet}',
	'audit.geste.form_field.updated': 'Champ modifié : {objet}',
	'audit.geste.form_field.archived': 'Champ archivé : {objet}',
	'audit.geste.form_field.deleted': 'Champ retiré : {objet}',
	'audit.geste.form_field_rule.created': 'Règle de visibilité posée : {objet}',
	'audit.geste.form_field_rule.updated': 'Règle de visibilité modifiée : {objet}',
	'audit.geste.form_field_rule.deleted': 'Règle de visibilité retirée : {objet}',
	'audit.geste.mail_account.created': 'Boîte de réception ajoutée : {objet}',
	'audit.geste.mail_account.updated': 'Boîte de réception modifiée : {objet}',
	'audit.geste.mail_account.deleted': 'Boîte de réception retirée : {objet}',
	'audit.geste.mail_identity.created': 'Identité d’expédition ajoutée : {objet}',
	'audit.geste.mail_identity.updated': 'Identité d’expédition modifiée : {objet}',
	'audit.geste.mail_identity.deleted': 'Identité d’expédition retirée : {objet}',
	'audit.geste.webhook.created': 'Webhook ajouté : {objet}',
	'audit.geste.webhook.updated': 'Webhook modifié : {objet}',
	'audit.geste.webhook.deleted': 'Webhook supprimé : {objet}',
	'audit.geste.card.trashed': 'Affaire mise à la corbeille : {objet}',
	'audit.geste.card.restored': 'Affaire restaurée : {objet}',
	'audit.geste.card.destroyed': 'Affaire détruite : {objet}',
	'audit.geste.comment.deleted': 'Commentaire retiré',
	'audit.geste.activity.deleted': 'Activité retirée',
	'audit.geste.contact.deleted': 'Contact supprimé',
	'audit.geste.contact.anonymized': 'Contact anonymisé',
	'audit.geste.contact.exported': 'Données personnelles exportées : {objet}',
	'audit.geste.contact.imported': 'Contacts importés',
	'audit.geste.card.imported': 'Affaires importées',
	'audit.geste.contact_list.exported': 'Carnet exporté en CSV',
	'audit.geste.card_list.exported': 'Affaires exportées en CSV',
	'audit.geste.organization.deleted': 'Organisation supprimée : {objet}',
	'audit.geste.session.signed_in': 'Connexion',
	'audit.geste.audit_log.purged': 'Entrées de plus d’un an effacées',
	'audit.detail.role': 'Rôle : {role}',
	'audit.detail.roleChange': 'Rôle : {avant} → {apres}',
	'audit.detail.accesPose': 'Accès : {apres}',
	'audit.detail.accesChange': 'Accès : {avant} → {apres}',
	'audit.detail.accesRetire': 'Accès retiré : {avant}',
	'audit.detail.version': 'Version {numero}',
	'audit.detail.exigenceAjoutee': 'Champ exigé ajouté',
	'audit.detail.exigenceRetiree': 'Champ exigé retiré',
	'audit.detail.renomme': 'Nom : {avant} → {apres}',
	'audit.detail.reglages': 'Réglages modifiés : {cles}',
	'audit.detail.modifie': 'Modifié : {colonnes}',
	'audit.detail.import': 'Créées : {crees} · ignorées : {ignores} · refusées : {refuses}',
	'audit.detail.importOrganisations': '{base} · organisations créées : {organisations}',
	'audit.detail.export.un': '1 ligne exportée',
	'audit.detail.export.plusieurs': '{nombre} lignes exportées',
	'audit.detail.purge.un': '1 entrée de plus d’un an effacée',
	'audit.detail.purge.plusieurs': '{nombre} entrées de plus d’un an effacées',
	'audit.colonne.name': 'nom',
	'audit.colonne.timezone': 'fuseau horaire',
	'audit.colonne.slug': 'identifiant court',
	'audit.colonne.label': 'libellé',
	'audit.colonne.key': 'clé',
	'audit.colonne.type': 'type',
	'audit.colonne.kind': 'genre',
	'audit.colonne.color': 'couleur',
	'audit.colonne.options': 'choix',
	'audit.colonne.help_text': 'aide',
	'audit.colonne.archived_at': 'archivage',
	'audit.colonne.inbound_domain': 'domaine entrant',
	'audit.colonne.settings': 'réglages',
	'audit.colonne.workflow_id': 'workflow',
	'audit.colonne.node_id': 'nœud',
	'audit.colonne.probability': 'probabilité',
	'audit.colonne.stale_after_days': 'seuil de relance',
	'audit.colonne.is_initial': 'étape initiale',
	'audit.colonne.from_step_id': 'étape de départ',
	'audit.colonne.to_step_id': 'étape d’arrivée',
	'audit.colonne.require_comment': 'motif exigé',
	'audit.colonne.secret_id': 'mot de passe',
	'audit.colonne.webhookSecret': 'secret',
	'audit.colonne.url': 'adresse',
	'audit.colonne.events': 'événements',
	'audit.colonne.channel_id': 'channel',
	'audit.colonne.enabled': 'activation',
	'audit.colonne.server': 'serveur',
	'audit.colonne.port': 'port',
	'audit.colonne.security': 'sécurité',
	'audit.colonne.username': 'identifiant',
	'audit.colonne.from_address': 'adresse d’expédition',
	'audit.colonne.from_name': 'nom d’expéditeur',
	'audit.colonne.signature_text': 'signature',
	'audit.colonne.is_default': 'identité par défaut',
	'audit.colonne.daily_quota': 'quota quotidien',
	'audit.colonne.watch_folders': 'dossiers relevés',
	'audit.colonne.folder_style': 'style des dossiers',
	'audit.colonne.backfill_months': 'historique relevé',
	'audit.colonne.visibility': 'visibilité',
	'platform.journal.geste.logs_purged': 'Journaux purgés',
	'platform.compte.entrees.zero': 'aucune entrée',
	'platform.compte.entrees.un': '1 entrée',
	'platform.compte.entrees.plusieurs': '{n} entrées',
	'platform.journal.detail.logsPurged': '{plateforme} de la plateforme et {connecteur} du connecteur, de plus d’un an',
	// `CRM-123` (docs/SPEC-cards.md §3.6 point 7, docs/DESIGN_SYSTEM.md §5.56) : la régénération des adresses d’affaire.
	'platform.journal.geste.card_addresses_regenerated': 'Adresses d’affaire régénérées',
	// @spec CRM-162 (docs/BACKLOG.md) T2, docs/DESIGN_SYSTEM.md §5.112 — le déplacement d'un track : le bloc « Tracks » de la
	//       fiche d'un espace, l'aperçu, les refus, la saisie, le journal et l'historique d'une affaire
	'platform.journal.geste.track_moved': 'Track déplacé',
	'platform.journal.detail.trackDeplace': '« {nom} » : {depart} → {arrivee}',
	'platform.tracks.titre': 'Tracks',
	'platform.tracks.erreur': 'Les tracks de cet espace n’ont pas pu être lus',
	'platform.tracks.vide': 'Aucun track dans cet espace.',
	'platform.tracks.col.nom': 'Track',
	'platform.tracks.col.channels': 'Channels',
	'platform.tracks.col.affaires': 'Affaires',
	'platform.tracks.col.commandes': 'Commandes',
	'platform.tracks.deplacer': 'Déplacer vers un autre espace',
	'platform.tracks.deplacer.aria': 'Déplacer le track {nom} vers un autre espace',
	'platform.tracks.deplace': 'Track « {nom} » déplacé vers {espace}.',
	'platform.tracks.ouvrirArrivee': 'Ouvrir la fiche de {espace}',
	'platform.tracks.deplacement.titre': 'Déplacer le track « {nom} »',
	'platform.tracks.arrivee': 'Espace d’arrivée',
	'platform.tracks.arrivee.choisir': 'Choisir un espace',
	'platform.tracks.apercu.erreur': 'L’aperçu du déplacement n’a pas pu être calculé',
	'platform.tracks.part': 'Ce qui part',
	'platform.tracks.part.channels': 'Channels',
	'platform.tracks.part.affaires': 'Affaires',
	'platform.tracks.part.mails': 'Mails',
	'platform.tracks.part.pieces': 'Pièces jointes',
	'platform.tracks.part.commentaires': 'Commentaires',
	'platform.tracks.part.saisies': 'Temps saisis',
	'platform.tracks.part.budgets': 'Budgets',
	'platform.tracks.part.couts': 'Coûts',
	'platform.tracks.part.recettes': 'Recettes',
	'platform.tracks.part.webhooks': 'Webhooks',
	'platform.tracks.referentiels': 'Référentiels',
	'platform.tracks.reutilises': 'Réutilisés à l’arrivée :',
	'platform.tracks.crees': 'Créés à l’arrivée :',
	'platform.tracks.famille.workflow': 'Workflows',
	'platform.tracks.famille.node': 'Étapes de workflow',
	'platform.tracks.famille.common_field': 'Champs communs',
	'platform.tracks.famille.label': 'Étiquettes',
	'platform.tracks.famille.contact': 'Contacts',
	'platform.tracks.famille.organization': 'Organisations',
	'platform.tracks.famille.mail_label': 'Pastilles des mails',
	'platform.tracks.famille.sequence': 'Séquences de relance',
	'platform.tracks.famille.template': 'Modèles de mail',
	'platform.tracks.couts': 'Temps et coûts',
	'platform.tracks.couts.aucun': 'Aucun temps saisi ne part avec ce track.',
	'platform.tracks.couts.depart': 'Valeur au départ',
	'platform.tracks.couts.arrivee': 'Valeur à l’arrivée',
	'platform.tracks.couts.ecart': 'Écart',
	'platform.tracks.couts.sansCout': 'Sans coût à l’arrivée :',
	'platform.tracks.doublons': 'Mails déjà présents à l’arrivée',
	'platform.tracks.doublons.regle': 'L’exemplaire de l’arrivée est gardé, classé dans l’affaire s’il ne l’est nulle part ; celui du départ est retiré.',
	'platform.tracks.adresses': 'Adresses des affaires',
	'platform.tracks.adresses.domaine': 'Elles passeront au domaine {domaine} ; l’ancienne adresse continue d’aboutir.',
	'platform.tracks.adresses.sansDomaine': 'L’espace d’arrivée n’a pas de domaine d’adresses d’affaire : les affaires n’y auront d’adresse qu’une fois le domaine réglé. L’ancienne adresse continue d’aboutir.',
	'platform.tracks.refus.titre': 'Le track ne peut pas être déplacé :',
	'platform.tracks.refus.same_workspace': 'Le track est déjà dans cet espace.',
	'platform.tracks.refus.track_trashed': 'Le track est à la corbeille.',
	'platform.tracks.refus.homonym_track': 'Un track du même nom ou de la même adresse existe à l’arrivée :',
	'platform.tracks.refus.shared_card': 'Affaires rattachées aussi à un autre track :',
	'platform.tracks.refus.non_member': 'Personnes qui ne sont pas membres de {espace} :',
	'platform.tracks.refus.armed_sequence': 'Relances armées :',
	'platform.tracks.refus.queued_send': 'Envois en file :',
	'platform.tracks.refus.pending_draft': 'Mails préparés en attente :',
	'platform.tracks.refus.field_type_conflict': 'Champ commun d’un autre type à l’arrivée :',
	'platform.tracks.refus.daily_cap_exceeded': 'Plus de 7 h de temps saisis par jour à l’arrivée :',
	'platform.tracks.saisie': 'Saisissez le nom du track pour confirmer',
	'platform.tracks.saisie.aide': 'Nom à saisir : « {nom} ».',
	'platform.tracks.confirmer': 'Déplacer le track',
	'platform.tracks.echec.confirmation': 'Le nom saisi ne correspond pas au nom du track.',
	'platform.tracks.echec.forbidden': 'Seul un super-administrateur déplace un track.',
	'platform.tracks.echec.introuvable': 'Le track ou l’espace n’existe plus : rechargez la page.',
	'platform.tracks.echec.network': 'La demande n’a pas abouti. Vérifiez la connexion, puis réessayez.',
	'platform.tracks.echec.unknown': 'Le déplacement a échoué. Réessayez.',
	'platform.journal.detail.adressesRegenerees': '{adresses} au préfixe « {prefixe} »',
	'platform.compte.adresses.zero': 'aucune adresse',
	'platform.compte.adresses.un': '1 adresse',
	'platform.compte.adresses.plusieurs': '{n} adresses',
	'members.title': 'Membres',
	'members.intro': 'Les personnes de cet espace et leur rôle. Chaque membre consulte cette liste ; les administrateurs de l’espace changent les rôles et retirent une personne.',
	'members.noworkspace.body': 'Les membres se règlent dans un espace de travail.',
	'members.unnamed': 'Compte sans nom',
	'members.confirmation.self': 'C’est votre propre compte : vous ne serez plus membre de cet espace, et vous perdrez l’accès à ses affaires comme à son administration.',
	'members.refused.noEffect': 'Rien n’a changé : cette personne n’est peut-être plus membre de l’espace, ou vos droits ont changé. La liste a été relue.',
	'members.refused.forbidden': 'Ce geste est réservé aux administrateurs de l’espace.',
	// `CRM-070` T3 — les attentes (docs/SPEC-membres.md §3.2). Le bloc réemploie `platform.attentes.*` (DS §5.61).
	'members.attentes.remplacee': 'Attente de {email} remplacée : {avant} devient {apres}.',
	// `CRM-070` T4 — les droits fins d'un membre (docs/SPEC-membres.md §3.3, DS §5.61).
	'members.rights.title': 'Droits fins',
	'members.rights.intro': 'Restreindre ou rouvrir l’accès d’un membre à un track ou à un channel. Le droit le plus précis l’emporte : celui d’un channel sur celui de son track, celui d’un track sur le rôle.',
	'members.rights.member': 'Membre',
	'members.rights.admin': 'Un administrateur n’est jamais restreint : ses droits posés restent affichés, sans effet, et ne se modifient pas ici.',
	'members.rights.empty': 'Cet espace n’a encore aucun track.',
	'members.rights.caption': 'Droits fins de {nom}',
	'members.rights.column.object': 'Track ou channel',
	'members.rights.column.posed': 'Droit posé',
	'members.rights.column.effective': 'Accès effectif',
	'members.rights.archived': 'archivé',
	'members.rights.posed.aria': 'Droit posé sur {objet}',
	'members.rights.posed.inherited': 'Hérité',
	'members.rights.posed.member': 'Membre',
	'members.rights.posed.viewer': 'Lecture',
	'members.rights.posed.none': 'Aucun accès',
	'members.rights.effective.write': 'Écriture',
	'members.rights.effective.read': 'Lecture',
	'members.rights.effective.none': 'Aucun accès',
	'members.rights.readableByChannel': 'Lisible par l’un de ses channels',
	'members.rights.changed': 'Droit de {nom} sur « {objet} » : {droit}.',
	'admin.settings.index.notifications': 'Notifications : ce que vous recevez',
	'admin.settings.index.notifications.body':
		"Choisir les notifications qui vous parviennent dans l'application. Ce réglage est le vôtre, et personne d'autre ne le voit.",

	// --- Préférences de notification — CRM-064 tranche 4 -----------------------------------
	// docs/SPEC-notifications.md §42 à §46, docs/DESIGN_SYSTEM.md §5.45.
	'settings.notifications.title': 'Notifications',
	'settings.notifications.intro':
		"Décochez ce que vous ne voulez plus voir arriver dans la cloche. Rien n'est supprimé : les notifications continuent d'être conservées, elles sont simplement masquées, et recocher les rend.",
	'settings.notifications.legend': 'Ce que vous recevez dans l\'application',
	'settings.notifications.live': 'État des préférences de notification',
	'settings.notifications.loading': 'Chargement de vos préférences',

	'settings.notifications.type.mention': 'Recevoir les mentions',
	'settings.notifications.type.mention.body':
		"Quand quelqu'un vous nomme dans un commentaire, sur une affaire ou sur une organisation.",
	'settings.notifications.type.mail_transfer': 'Recevoir les transferts de mails',
	'settings.notifications.type.mail_transfer.body': 'Quand un membre vous transfère des mails de l’inbox.',

	'settings.notifications.saving': 'Enregistrement…',
	'settings.notifications.saved': 'Enregistré',
	'settings.notifications.saved.on': 'Vous recevrez ces notifications.',
	'settings.notifications.saved.off': 'Ces notifications ne vous seront plus montrées.',

	'settings.notifications.error.title': "Vos préférences n'ont pas pu être chargées",
	'settings.notifications.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'settings.notifications.error.retry': 'Réessayer',

	'settings.notifications.refusal.unknownType':
		"Ce réglage n'existe pas encore sur ce serveur. Rechargez la page ; s'il persiste, l'application est en avance sur sa base.",
	'settings.notifications.refusal.session':
		'Votre session a expiré. Reconnectez-vous pour enregistrer ce réglage.',
	'settings.notifications.refusal.forbidden':
		"Ce réglage n'a pas été accepté. Reconnectez-vous, puis réessayez.",
	'settings.notifications.refusal.network':
		"Le serveur n'a pas répondu. Le réglage n'a pas été enregistré ; réessayez.",
	'settings.notifications.refusal.unknown':
		"Le réglage n'a pas été enregistré, et la cause n'est pas connue. Réessayez.",

	'admin.settings.instance':
		"La configuration de l'instance elle-même reste tenue par le fichier d'environnement du serveur.",

	'admin.tree.title': "Administration de l'arborescence",
	'admin.tree.aria': "Tracks et channels de l'espace de travail",
	'admin.tree.showArchived': 'Afficher les archivés',
	// CRM-118 T1.b — changer le workflow d'un channel (docs/SPEC-workflow-engine.md §7 quinquies.3, DESIGN_SYSTEM §5.72).
	'admin.action.changeWorkflow': 'Changer le workflow du channel {nom}',
	'admin.tree.workflowChange.aria': 'Changer le workflow du channel {channel}',
	'admin.tree.workflowChange.title': 'Changer de workflow — « {channel} » suit aujourd’hui « {workflow} »',
	'admin.tree.workflowChange.title.sans-nom': 'Changer de workflow — « {channel} »',
	'admin.tree.workflowChange.error': 'Ce qu’il faut pour changer de workflow n’a pas pu être chargé. Fermez et rouvrez le panneau.',
	'admin.tree.workflowChange.workflow': 'Nouveau workflow',
	'admin.tree.workflowChange.workflow.choose': 'Choisir un workflow…',
	'admin.tree.workflowChange.workflow.none':
		'Aucun autre workflow n’est affectable à ce channel : créez-en un dans l’éditeur de workflows.',
	'admin.tree.workflowChange.mapping.title': 'Où vont les affaires',
	'admin.tree.workflowChange.mapping.empty': 'Aucune affaire dans ce channel : rien à déplacer.',
	'admin.tree.workflowChange.cards.one': '1 affaire',
	'admin.tree.workflowChange.cards.other': '{n} affaires',
	'admin.tree.workflowChange.destination': 'Destination',
	'admin.tree.workflowChange.destination.of': ' des affaires de « {etape} »',
	'admin.tree.workflowChange.destination.choose': 'Choisir une étape…',
	'admin.tree.workflowChange.loss.one':
		'1 réponse de formulaire serait perdue : son champ n’existe pas dans le nouveau workflow.',
	'admin.tree.workflowChange.loss.other':
		'{n} réponses de formulaire seraient perdues : leurs champs n’existent pas dans le nouveau workflow.',
	'admin.tree.workflowChange.loss.accept': 'J’accepte de perdre ces réponses',
	'admin.tree.workflowChange.submit': 'Changer de workflow',
	'admin.tree.workflowChange.done': 'Le channel « {channel} » suit désormais « {workflow} ».',
	'admin.tree.workflowChange.refus.meme-workflow': 'Ce channel suit déjà ce workflow.',
	'admin.tree.workflowChange.refus.mapping-incomplet':
		'Chaque étape occupée doit recevoir une destination. Le channel a peut-être reçu une affaire entre-temps : fermez et rouvrez le panneau.',
	'admin.tree.workflowChange.refus.mapping-invalide': 'Les destinations choisies ne sont pas valides. Fermez et rouvrez le panneau.',
	'admin.tree.workflowChange.refus.etape-hors-workflow':
		'Une destination n’appartient plus au nouveau workflow : il a peut-être changé entre-temps. Choisissez-la à nouveau.',
	'admin.tree.workflowChange.refus.workflow-introuvable': 'Ce workflow est introuvable : il a peut-être été archivé entre-temps.',
	'admin.tree.workflowChange.refus.workflow-incompatible': 'Ce workflow n’est pas affectable au track de ce channel.',
	'admin.tree.workflowChange.refus.channel-introuvable': 'Ce channel est introuvable : il a peut-être été retiré entre-temps.',
	'admin.tree.workflowChange.refus.interdit': 'Seul un administrateur de l’espace de travail peut changer le workflow d’un channel.',
	'admin.tree.workflowChange.refus.reseau': 'Le serveur n’a pas pu être joint. Vérifiez la connexion et réessayez.',
	'admin.tree.workflowChange.refus.inconnu': 'Le changement n’a pas abouti. Réessayez, ou rechargez l’écran.',
	'admin.refus.channel-occupe':
		'Ce channel porte des affaires : son workflow se change par la commande « Changer de workflow » de sa ligne, qui dit où va chaque affaire.',
	// `CRM-154` (docs/SPEC-administration-arborescence.md §15.3) : la fonction a refusé une liste périmée ; l'écran relit.
	'admin.refus.ordre-perime': 'La liste des channels a changé entre-temps : elle a été relue.',
	'admin.tree.archived': 'Archivé',
	'admin.tree.channels.aria': 'Channels du track {track}',

	'admin.tree.empty.title': 'Aucun track dans cet espace de travail',
	'admin.tree.empty.body':
		'Un track regroupe des channels, qui portent les affaires. Créez le premier pour commencer.',
	'admin.tree.error.title': "L'arborescence n'a pas pu être chargée",
	'admin.tree.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.tree.error.retry': 'Réessayer',
	'admin.tree.noWorkspace.title': 'Aucun espace de travail accessible',
	'admin.tree.noWorkspace.body':
		"Sans espace de travail, il n'y a pas d'arborescence à administrer.",

	'admin.tree.channels.empty': "Ce track n'a aucun channel.",
	'admin.tree.channels.error': 'Les channels de ce track n’ont pas pu être chargés.',

	// Commandes de ligne.
	'admin.action.expand': 'Déplier {nom}',
	'admin.action.collapse': 'Replier {nom}',
	'admin.action.up': 'Monter {nom}',
	'admin.action.down': 'Descendre {nom}',
	'admin.action.rename': 'Modifier {nom}',
	'admin.action.archive': 'Archiver {nom}',
	'admin.action.unarchive': 'Désarchiver {nom}',
	'admin.action.trash': 'Mettre {nom} à la corbeille',
	'admin.action.newTrack': 'Nouveau track',
	'admin.action.newChannel': 'Nouveau channel',
	'admin.action.save': 'Enregistrer',
	'admin.action.create': 'Créer',
	'admin.action.cancel': 'Annuler',

	'admin.move.disabled.top': 'Déjà en tête de liste',
	'admin.move.disabled.bottom': 'Déjà en fin de liste',
	'admin.move.impossible':
		"Ce déplacement n'aurait aucun effet visible : deux positions voisines sont indistinctes. Le réordonnancement demande une renumérotation, qui n'est pas encore livrée.",

	// Formulaires.
	'admin.form.track.create': 'Nouveau track',
	'admin.form.track.edit': 'Modifier le track',
	'admin.form.channel.create': 'Nouveau channel',
	'admin.form.channel.edit': 'Modifier le channel',
	'admin.form.name': 'Nom',
	'admin.form.slug': 'Slug',
	'admin.form.slug.help': "Identifiant d'URL : minuscules, chiffres et tirets.",
	'admin.form.slug.invalid':
		'Ce slug ne respecte pas la forme attendue : minuscules, chiffres et tirets simples.',
	'admin.form.slug.locked':
		"Le slug ne se modifie pas depuis cet écran : c'est l'adresse partageable du track.",
	'admin.form.color': 'Couleur',
	'admin.form.icon': 'Icône',
	'admin.form.description': 'Description',
	'admin.form.workflow': 'Workflow',
	'admin.form.workflow.choose': 'Choisir un workflow…',
	'admin.form.workflow.default': '{nom} (par défaut)',
	'admin.form.workflow.none':
		"Aucun workflow n'est affectable à ce track. Un channel doit en suivre un ; créez d'abord un workflow global ou propre à ce track.",
	'admin.form.workflow.none.action': 'Ouvrir l’éditeur de workflows',
	'admin.form.workflow.loading': 'Chargement des workflows…',
	// CRM-100 (docs/SPEC-administration-arborescence.md §13.2, docs/DESIGN_SYSTEM.md §5.55).
	'admin.form.workflow.new': 'Nouveau workflow',
	'admin.form.workflow.notAssignable':
		'Le workflow créé n’est pas affectable à ce track : il est propre à un autre track.',
	'admin.form.workflow.error': 'Les workflows n’ont pas pu être chargés.',

	// Confirmation d'archivage (docs/DESIGN_SYSTEM.md §6).
	'admin.archive.confirm.track': 'Archiver le track « {nom} » ?',
	'admin.archive.confirm.channel': 'Archiver le channel « {nom} » ?',
	'admin.archive.confirm.body':
		"Il sera masqué des écrans, sans être supprimé, et pourra être désarchivé. Les channels d'un track archivé ne sont pas archivés avec lui.",
	'admin.archive.confirm.action': 'Archiver',

	// Confirmation de mise à la corbeille — CRM-077, docs/SPEC-corbeille.md §4 bis.3.
	// Elle est DISTINCTE de celle de l'archivage : les deux états sont indépendants (§3.1), et une
	// phrase partagée aurait laissé croire qu'un objet retiré est un objet archivé.
	'admin.trash.confirm.track': 'Mettre le track « {nom} » à la corbeille ?',
	'admin.trash.confirm.channel': 'Mettre le channel « {nom} » à la corbeille ?',
	'admin.trash.confirm.body':
		"Il sera retiré des écrans sans être supprimé, et se restaure depuis la corbeille. Ses enfants ne sont pas mis à la corbeille avec lui : ils deviennent inaccessibles tant qu'il y reste.",
	'admin.trash.confirm.holds': 'Deviennent inaccessibles avec lui :',
	'admin.trash.confirm.holds.none': 'Aucun objet ne devient inaccessible.',
	'admin.trash.confirm.action': 'Mettre à la corbeille',

	// Refus (docs/SPEC-administration-arborescence.md §9).
	'admin.refus.forbidden':
		"Seul un administrateur de cet espace de travail peut modifier l'arborescence.",
	'admin.refus.slug-pris': 'Ce slug est déjà utilisé.',
	'admin.refus.workflow-hors-track': "Ce workflow n'est pas affectable à ce track.",
	'admin.refus.forme-refusee': 'Cette valeur a été refusée : vérifiez le nom et le slug.',
	'admin.refus.reference-absente':
		"Ce track n'existe plus, ou n'appartient pas à cet espace de travail.",
	'admin.refus.network': "La requête n'a pas abouti. Réessayez.",
	'admin.refus.unknown': "L'enregistrement a échoué.",
	'admin.refus.sans-effet':
		"Rien n'a été modifié : vous n'avez plus le droit d'écrire sur cet objet, ou il a disparu.",

	// Administration des budgets d'un track — CRM-084 tranche 2, docs/SPEC-costs.md §4.1.
	// Le bloc vit SOUS l'administration de l'arborescence, dans la ligne du track dépliée : le §4.1
	// s'intitule « Administration des budgets — dans le track », et un budget appartient à un track.
	'admin.budgets.title': 'Budgets',
	'admin.budgets.aria': 'Budgets du track {track}',
	'admin.budgets.showClosed': 'Afficher les budgets clôturés',
	'admin.budgets.empty': 'Aucun budget.',
	'admin.budgets.error': 'Les budgets de ce track n’ont pas pu être chargés.',
	'admin.budgets.column.name': 'Nom',
	'admin.budgets.column.currency': 'Devise',
	'admin.budgets.column.planned': 'Enveloppe',
	'admin.budgets.column.recurrent': 'Récurrent',
	'admin.budgets.column.occurrences': 'Occurrences ouvertes',
	'admin.budgets.column.state': 'État',
	'admin.budgets.column.actions': 'Actions',
	// « Oui » et « non » sont des MOTS, pas une pastille de couleur : le §1 du design system interdit
	// que la couleur porte seule l'information, et une case cochée non modifiable se lirait comme un
	// contrôle éteint.
	'admin.budgets.recurrent.yes': 'Oui',
	'admin.budgets.recurrent.no': 'Non',
	// La colonne des occurrences ne s'applique pas à un budget simple : la cellule reste VIDE
	// (§5.9 — la cellule vide est réservée à une donnée qui n'existe pas pour cette ligne), là où un
	// budget récurrent sans occurrence ouverte affiche « 0 ».
	'admin.budgets.occurrences.loading': '…',
	'admin.budgets.occurrences.failed': 'non mesuré',
	'admin.budgets.state.open': 'Ouvert',
	'admin.budgets.state.closed': 'Clôturé',
	'admin.budgets.action.new': 'Nouveau budget',
	'admin.budgets.action.rename': 'Modifier le budget {nom}',
	'admin.budgets.action.close': 'Clôturer le budget {nom}',
	'admin.budgets.action.reopen': 'Rouvrir le budget {nom}',
	'admin.budgets.form.create': 'Nouveau budget',
	'admin.budgets.form.edit': 'Modifier le budget',
	'admin.budgets.form.name': 'Nom',
	'admin.budgets.form.currency': 'Devise',
	'admin.budgets.form.currency.help': 'Trois lettres majuscules — EUR, CHF, USD.',
	'admin.budgets.form.currency.invalid': 'La devise s’écrit en trois lettres majuscules.',
	'admin.budgets.form.planned': 'Enveloppe (facultative)',
	'admin.budgets.form.planned.help':
		'Laissez vide si l’enveloppe n’est pas décidée. Un montant négatif est accepté.',
	'admin.budgets.form.planned.invalid': 'Ce montant n’est pas un nombre.',
	// Le seuil d'ancienneté — §2.1 bis, arbitrage d'INC-183. L'aide dit ce que le VIDE signifie,
	// parce que c'est exactement ce que l'utilisateur ne peut pas deviner : un champ laissé vide
	// n'éteint pas un signal « par défaut », il déclare qu'aucun rythme n'a été décidé.
	'admin.budgets.form.stale': 'Seuil d’ancienneté (facultatif)',
	'admin.budgets.form.stale.help':
		'Nombre de jours au delà duquel une dépense sans coût réel est signalée en retard dans l’onglet « À saisir ». Laissez vide pour ne rien signaler.',
	'admin.budgets.form.stale.invalid': 'Le seuil s’écrit en jours entiers, à partir de 1.',
	'admin.budgets.form.recurrent': 'Budget récurrent (porte des occurrences)',
	// Clôture — §4.1. La clôture n'est PAS empêchée, c'est une décision de gestion ; elle n'est pas
	// silencieuse pour autant.
	'admin.budgets.close.confirm': 'Clôturer le budget « {nom} » ?',
	'admin.budgets.close.body':
		'Il sortira de cette table, sans être supprimé, et pourra être rouvert. Son nom redevient disponible pour un nouveau budget — s’il est repris, la réouverture sera refusée.',
	// Le décompte des lignes sans coût réel exigé par le §4.1, MESURÉ dans `card_costs` depuis
	// CRM-085 tranche 1. Quatre phrases et non une : le compte en cours, le compte à zéro, le compte
	// non nul, et l'échec de la mesure. Ranger les deux derniers sous une phrase unique dirait « rien
	// à saisir » là où la lecture a échoué — un mensonge tranquille (CLAUDE.md §18).
	'admin.budgets.close.pending.loading': 'Décompte des lignes sans coût réel en cours…',
	'admin.budgets.close.pending.none':
		'Aucune ligne de coût de ce budget n’attend son coût réel.',
	'admin.budgets.close.pending.some':
		'Ce budget porte {nombre} ligne(s) sans coût réel ; elles resteront saisissables après la clôture.',
	'admin.budgets.close.pending.failed':
		'Les lignes sans coût réel n’ont pas pu être comptées. La clôture reste possible.',
	'admin.budgets.close.action': 'Clôturer',

	// --- Occurrences d'un budget récurrent — CRM-084 tranche 3c, docs/SPEC-costs.md §4.1 bis ---
	// La sous-surface a son PROPRE jeu de refus : ils appellent des gestes différents de ceux des
	// budgets — rendre le budget récurrent, clôturer plutôt que retirer —, et les ranger sous les
	// phrases des budgets dirait « vérifiez la devise » là où aucune devise n'existe ici.
	'admin.occurrences.title': 'Occurrences de « {budget} »',
	'admin.occurrences.aria': 'Occurrences du budget {budget}',
	'admin.occurrences.toggle': 'Occurrences du budget {nom} : {nombre} ouverte(s)',
	'admin.occurrences.error': 'Les occurrences n’ont pas pu être chargées.',
	// « Aucune occurrence » n'est pas un état vide en défaut : c'est l'invitation au seul geste qui
	// vaille, et le §2.2 rappelle qu'aucune occurrence n'est jamais générée automatiquement.
	'admin.occurrences.empty':
		'Ce budget ne porte aucune occurrence. Tant qu’il n’en porte pas, aucune ligne de coût ne peut lui être rattachée.',
	'admin.occurrences.state.open': 'Ouverte',
	'admin.occurrences.state.closed': 'Clôturée',
	'admin.occurrences.period.range': 'du {debut} au {fin}',
	'admin.occurrences.period.from': 'à partir du {debut}',
	'admin.occurrences.period.until': 'jusqu’au {fin}',
	'admin.occurrences.action.new': 'Ouvrir une occurrence',
	'admin.occurrences.action.edit': 'Modifier l’occurrence {nom}',
	'admin.occurrences.action.close': 'Clôturer l’occurrence {nom}',
	'admin.occurrences.action.reopen': 'Rouvrir l’occurrence {nom}',
	'admin.occurrences.action.remove': 'Retirer l’occurrence {nom}',
	'admin.occurrences.form.create': 'Ouvrir une occurrence',
	'admin.occurrences.form.edit': 'Modifier l’occurrence',
	'admin.occurrences.form.label': 'Libellé',
	'admin.occurrences.form.label.help':
		'Par exemple « Janvier 2026 ». Deux occurrences du même budget ne peuvent pas porter le même libellé.',
	'admin.occurrences.form.start': 'Début de période (facultatif)',
	'admin.occurrences.form.end': 'Fin de période (facultative)',
	'admin.occurrences.form.planned': 'Enveloppe (facultative)',
	'admin.occurrences.form.planned.help':
		'Laissez vide si l’enveloppe n’est pas décidée. Un montant négatif est accepté. Les périodes servent à ordonner et à libeller : elles ne refusent aucune ligne de coût.',
	'admin.occurrences.form.planned.invalid': 'Ce montant n’est pas un nombre.',
	// Le retrait est le seul geste confirmé : la clôture et la réouverture se défont d'un clic.
	'admin.occurrences.remove.confirm': 'Retirer l’occurrence « {nom} » ?',
	'admin.occurrences.remove.body':
		'Elle sera supprimée. Si des lignes de coût y sont rattachées, le retrait sera refusé : clôturez-la plutôt, ce qui la retire des choix sans effacer la dépense.',
	'admin.occurrences.remove.action': 'Retirer',
	'admin.occurrences.refus.forbidden':
		'Seul un administrateur de cet espace de travail peut gérer les occurrences.',
	'admin.occurrences.refus.libelle-pris':
		'Ce budget porte déjà une occurrence de ce libellé.',
	'admin.occurrences.refus.libelle-vide': 'Le libellé ne peut pas être vide.',
	'admin.occurrences.refus.budget-non-recurrent':
		'Ce budget n’est pas récurrent : rendez-le récurrent avant d’y ouvrir une occurrence.',
	'admin.occurrences.refus.occurrence-referencee':
		'Cette occurrence porte des lignes de coût : clôturez-la plutôt que de la retirer.',
	'admin.occurrences.refus.reference-absente':
		'Le budget visé n’existe plus. Rechargez la page.',
	'admin.occurrences.refus.network':
		'La demande n’a pas abouti. Vérifiez votre connexion, puis réessayez.',
	'admin.occurrences.refus.unknown': 'Cette demande a été refusée.',
	'admin.occurrences.refus.sans-effet':
		'Rien n’a été modifié : vos droits sur ce budget ont peut-être changé depuis l’ouverture de l’écran.',
	// Refus propres aux budgets — ils appellent des gestes différents de ceux de l'arborescence, et
	// les ranger sous les mêmes phrases dirait « vérifiez le slug » là où aucun slug n'existe.
	'admin.budgets.refus.forbidden':
		'Seul un administrateur de cet espace de travail peut gérer les budgets.',
	'admin.budgets.refus.nom-pris':
		'Un budget ouvert de ce track porte déjà ce nom. Un budget clôturé peut l’avoir repris.',
	'admin.budgets.refus.forme-refusee':
		'Cette valeur a été refusée : vérifiez le nom et la devise.',
	'admin.budgets.refus.recurrence-occupee':
		'Ce budget porte des occurrences : supprimez-les avant de le rendre non récurrent.',
	'admin.budgets.refus.reference-absente': 'Ce track n’existe plus.',
	'admin.budgets.refus.network': 'La requête n’a pas abouti. Réessayez.',
	'admin.budgets.refus.unknown': 'L’enregistrement a échoué.',
	'admin.budgets.refus.sans-effet':
		'Rien n’a été modifié : vous n’avez pas le droit d’écrire sur ce budget, ou il a disparu.',

	// Section « Coûts » de la fiche d'affaire — CRM-085 tranche 2, docs/SPEC-costs.md §4.6.
	// Elle vit dans la colonne GAUCHE de la fiche (docs/DESIGN_SYSTEM.md §5.3), entre les contacts
	// et le geste de corbeille : une dépense appartient au dossier de l'affaire, et la colonne
	// droite raconte sans accueillir de geste.
	'card.costs.title': 'Coûts',
	'card.costs.aria': 'Lignes de coût de l’affaire {titre}',
	'card.costs.empty': 'Aucune dépense rattachée à cette affaire.',
	'card.costs.error': 'Les lignes de coût de cette affaire n’ont pas pu être chargées.',
	'card.costs.budgets.error':
		'Les budgets de ce track n’ont pas pu être chargés : le choix d’un budget n’est pas disponible.',
	// État « aucun budget » du §4.7, dit du point de vue de la fiche : ce qui manque ici n'est pas
	// une dépense, c'est l'enveloppe à laquelle la rattacher. Le geste d'en créer une appartient à
	// l'administration du track, jamais à cette section.
	'card.costs.nobudget':
		'Aucun budget ouvert sur le track de cette affaire : une dépense ne peut pas encore y être rattachée.',
	'card.costs.column.label': 'Nature',
	'card.costs.column.budget': 'Budget',
	'card.costs.column.occurrence': 'Occurrence',
	'card.costs.column.estimated': 'Estimé',
	'card.costs.column.actual': 'Réel',
	'card.costs.column.actions': 'Actions',
	'card.costs.budget.closed': 'clôturé',
	'card.costs.budget.unknown': 'Budget non lisible',
	// « Non saisi » et non « 0 » : un réel inconnu n'est PAS un réel nul (§2.3). Le tableau porte un
	// tiret cadratin pour l'œil et cette phrase pour le lecteur d'écran.
	'card.costs.actual.unknown': 'Coût réel non saisi',
	'card.costs.action.new': 'Ajouter une dépense',
	'card.costs.action.add': 'Ajouter',
	'card.costs.action.edit': 'Modifier la dépense {nom}',
	'card.costs.action.delete': 'Supprimer la dépense {nom}',
	'card.costs.form.create': 'Nouvelle dépense',
	'card.costs.form.edit': 'Modifier la dépense',
	'card.costs.form.label': 'Nature de la dépense',
	'card.costs.form.label.help': 'Par exemple « Publicité » ou « Production ».',
	'card.costs.form.budget': 'Budget',
	'card.costs.form.budget.none': 'Choisir un budget',
	'card.costs.form.budget.option': '{nom} ({devise})',
	'card.costs.form.occurrence': 'Occurrence',
	'card.costs.form.occurrence.none': 'Choisir une occurrence',
	'card.costs.form.occurrence.help':
		'Ce budget est récurrent : la dépense se rattache à l’une de ses occurrences ouvertes.',
	'card.costs.form.estimated': 'Coût estimé',
	'card.costs.form.estimated.help': 'Obligatoire. Un montant négatif est accepté — avoir, remise.',
	'card.costs.form.amount.invalid': 'Ce montant n’est pas un nombre.',
	'card.costs.delete.confirm': 'Supprimer la dépense « {nom} » ?',
	'card.costs.delete.body':
		'La ligne est retirée de cette affaire et de son budget. Ce geste ne se défait pas.',
	'card.costs.delete.action': 'Supprimer',
	// La commande éteinte dit POURQUOI (§5.13) : c'est une propriété de l'objet, pas un droit de
	// l'utilisateur — la base refuse ce geste à tout le monde sur un rattachement clos (§2.3).
	'card.costs.delete.closed':
		'Cette dépense est rattachée à un budget ou à une occurrence clôturés : elle ne peut plus être supprimée. Son coût réel reste saisissable.',
	// Totaux — §4.6, et la mention du §4.4 sans laquelle un réel bas se lirait comme une économie.
	// Les devises ne se mélangent pas (§4.5) : un total par devise présente.
	'card.costs.total': 'Total {devise} — estimé {estime}, réel {reel}',
	'card.costs.pending':
		'{nombre} ligne(s) sans coût réel saisi, pour {estime} {devise} de prévisionnel.',
	'card.costs.refus.forbidden':
		'Vous n’avez pas le droit d’écrire sur cette affaire, ou de lire ce budget.',
	'card.costs.refus.occurrence-exigee':
		'Ce budget est récurrent : choisissez l’occurrence à laquelle rattacher la dépense.',
	'card.costs.refus.occurrence-interdite':
		'Ce budget n’est pas récurrent : une dépense ne s’y rattache à aucune occurrence.',
	'card.costs.refus.occurrence-etrangere': 'Cette occurrence appartient à un autre budget.',
	'card.costs.refus.rattachement-clos':
		'Ce budget ou cette occurrence ont été clôturés : le rattachement ne change plus. Rechargez la fiche pour voir l’état à jour.',
	'card.costs.refus.forme-refusee': 'Cette valeur a été refusée : vérifiez la nature de la dépense.',
	'card.costs.refus.reference-absente':
		'L’affaire, le budget ou l’occurrence n’existent plus. Rechargez la fiche.',
	'card.costs.refus.network': 'La requête n’a pas abouti. Réessayez.',
	'card.costs.refus.unknown': 'L’enregistrement a échoué.',
	'card.costs.refus.sans-effet':
		'Rien n’a été modifié : vous n’avez pas le droit d’écrire sur cette dépense, son budget est clôturé, ou elle a disparu.',

	'live.card.cost.created': 'Dépense ajoutée',
	'live.card.cost.updated': 'Dépense modifiée',
	'live.card.cost.deleted': 'Dépense supprimée',

	'live.admin.budget.created': 'Budget créé',
	'live.admin.budget.updated': 'Budget modifié',
	'live.admin.budget.closed': 'Budget clôturé',
	'live.admin.budget.reopened': 'Budget rouvert',
	'live.admin.occurrence.created': 'Occurrence ouverte',
	'live.admin.occurrence.updated': 'Occurrence modifiée',
	'live.admin.occurrence.closed': 'Occurrence clôturée',
	'live.admin.occurrence.reopened': 'Occurrence rouverte',
	'live.admin.occurrence.removed': 'Occurrence retirée',

	'live.admin.aria': "Annonces de l'administration",
	'live.admin.created': 'Créé',
	'live.admin.updated': 'Modifié',
	'live.admin.moved': 'Déplacé',
	'live.admin.archived': 'Archivé',
	'live.admin.unarchived': 'Désarchivé',
	'live.admin.trashed': 'Mis à la corbeille',

	// --- Éditeur de workflows — CRM-076, docs/SPEC-workflow-engine.md §7 bis ---------------
	'admin.settings.index.workflows': 'Workflows : étapes et composition',
	'admin.settings.index.workflows.body':
		"Composer un workflow : choisir ses étapes dans le catalogue, les ordonner, surcharger leur libellé, leur probabilité et leur seuil de relance, désigner l'étape initiale, et déclarer les transitions qui relient les étapes.",
	// La partie commune de la fiche — CRM-112 T3.c, docs/DESIGN_SYSTEM.md §5.88.
	'card.commonFields.title': 'Champs de l’affaire',
	'card.commonFields.intro': 'Ces informations valent pour l’affaire dans tous ses channels.',
	'card.commonFields.loading': 'Chargement des champs de l’affaire',
	'card.commonFields.error': 'Les champs de l’affaire n’ont pas pu être lus.',
	'card.commonFields.archived': 'Archivé',
	// Réglages ▸ Champs de l’affaire — CRM-112 T3.a, docs/DESIGN_SYSTEM.md §5.86.
	'admin.settings.index.commonFields': 'Champs de l’affaire',
	'admin.settings.index.commonFields.body': 'Les champs que porte toute affaire de l’espace, quel que soit son channel : les déclarer, les ordonner, les archiver.',
	'admin.commonFields.title': 'Champs de l’affaire',
	'admin.commonFields.intro': 'Ces champs paraissent sur toute affaire de l’espace, quel que soit son channel. Une transition peut les exiger.',
	'admin.commonFields.noworkspace': 'Aucun espace de travail : les champs de l’affaire appartiennent à un espace.',
	'admin.commonFields.new': 'Nouveau champ',
	'admin.commonFields.showArchived': 'Afficher les archivés',
	'admin.commonFields.error.title': 'Les champs de l’affaire n’ont pas pu être lus.',
	'admin.commonFields.empty.title': 'Aucun champ de l’affaire dans cet espace.',
	'admin.commonFields.empty.body': 'Déclarez-en un avec « Nouveau champ ».',
	'admin.commonFields.moved': 'Champ déplacé.',
	'admin.commonFields.saved': 'Champ « {nom} » enregistré.',
	'admin.commonFields.archived': 'Champ « {nom} » archivé.',
	'admin.commonFields.restored': 'Champ « {nom} » restauré.',
	'admin.commonFields.archive.confirm': 'Archiver le champ « {nom} » ?',
	'admin.commonFields.archive.confirm.body': 'Il quitte la partie commune de chaque affaire. Ses valeurs sont gardées, et « Restaurer » les rend.',
	'admin.commonFields.refus.cle': 'Un champ de l’espace porte déjà cette clé, archivés compris : choisissez-en une autre.',
	'admin.commonFields.refus.forme': 'La base refuse cette forme : vérifiez la clé, le libellé, les choix ou la devise.',
	'admin.commonFields.refus.forbidden': 'Les champs de l’affaire sont réservés aux administrateurs de l’espace.',
	'admin.commonFields.refus.sansEffet': 'Rien n’a changé : ce champ n’est plus accessible.',
	'admin.commonFields.refus.panne': 'L’enregistrement n’a pas abouti. Réessayez.',
	// RÉVISÉ PAR `CRM-112` T5 (§5.39) : l'emploi nomme aussi les modèles d'email qui citent le champ.
	'admin.commonFields.refus.employe': 'Ce champ est employé — {transitions}. Retirez ces emplois avant de l’archiver.',
	'admin.commonFields.refus.employe.lien': 'Ouvrir l’éditeur de workflows',
	// `CRM-112` T4.a — docs/DESIGN_SYSTEM.md §5.91.
	'liste.commun.oui': 'Oui',
	'liste.commun.non': 'Non',
	'admin.commonFields.form.listed': 'Afficher dans la liste des affaires',
	'admin.commonFields.form.listed.help': 'Le champ devient une colonne de la vue liste de chaque channel.',
	'admin.commonFields.form.listed.unavailable': 'Ce type de champ ne s’affiche pas en colonne.',
	'admin.commonFields.listed.pill': 'Dans la liste',
	// Les étiquettes — CRM-069 T2, docs/DESIGN_SYSTEM.md §5.73.
	'labels.pill.archived': '{nom}, étiquette archivée',
	'labels.list.aria': 'Étiquettes',
	'labels.more.aria': '{n} autres étiquettes : {noms}',
	'admin.settings.index.labels': 'Étiquettes',
	'admin.settings.index.labels.body':
		'Préparer les étiquettes de l’espace : un nom et une couleur, que l’équipe pose ensuite sur ses affaires pour les qualifier et les filtrer.',
	'admin.settings.index.webhooks': 'Webhooks',
	'admin.settings.index.webhooks.body':
		'Prévenir vos autres outils : à chaque événement choisi sur les affaires ou les contacts, le CRM leur envoie un message signé.',
	'admin.labels.title': 'Étiquettes',
	'admin.labels.intro':
		'Les étiquettes qualifient les affaires d’un mot commun à l’équipe. Toute personne qui peut modifier une affaire y pose une étiquette de cette liste.',
	'admin.labels.noworkspace': 'Choisissez un espace de travail pour en voir les étiquettes.',
	'admin.labels.forbidden.title': 'Réservé aux administrateurs',
	'admin.labels.forbidden.body': 'Les étiquettes de l’espace se gèrent par ses administrateurs.',
	'admin.labels.error.title': 'Les étiquettes n’ont pas pu être lues',
	'admin.labels.empty.title': 'Aucune étiquette.',
	'admin.labels.empty.body': 'Posez la première par « Nouvelle étiquette ».',
	'admin.labels.new': 'Nouvelle étiquette',
	'admin.labels.showArchived': 'Afficher les archivées',
	'admin.labels.archived': 'Archivée',
	'admin.labels.edit': 'Modifier',
	'admin.labels.edit.aria': 'Modifier l’étiquette {nom}',
	'admin.labels.archive': 'Archiver',
	'admin.labels.archive.aria': 'Archiver l’étiquette {nom}',
	'admin.labels.unarchive': 'Désarchiver',
	'admin.labels.unarchive.aria': 'Désarchiver l’étiquette {nom}',
	'admin.labels.form.new': 'Nouvelle étiquette',
	'admin.labels.form.edit': 'Modifier l’étiquette',
	'admin.labels.field.name': 'Nom',
	'admin.labels.field.color': 'Couleur',
	'admin.labels.color.brand': 'Bleu',
	'admin.labels.color.success': 'Vert',
	'admin.labels.color.accent': 'Jaune',
	'admin.labels.color.danger': 'Rouge',
	'admin.labels.color.neutral': 'Gris',
	'admin.labels.save': 'Enregistrer',
	'admin.labels.pending': 'Enregistrement…',
	'admin.labels.cancel': 'Annuler',
	'admin.labels.saved': 'Étiquette « {nom} » enregistrée.',
	'admin.labels.archived.done': 'Étiquette « {nom} » archivée.',
	'admin.labels.unarchived': 'Étiquette « {nom} » désarchivée.',
	'admin.labels.refus.nom': 'Une étiquette non archivée porte déjà ce nom : choisissez-en un autre.',
	'admin.labels.refus.forme': 'Le nom d’une étiquette compte de 1 à 40 caractères.',
	'admin.labels.refus.forbidden': 'Les étiquettes de l’espace se gèrent par ses administrateurs.',
	'admin.labels.refus.sansEffet': 'Rien n’a été enregistré : cette étiquette n’est plus modifiable par vous, ou elle a disparu.',
	'admin.labels.refus.panne': 'L’étiquette n’a pas pu être enregistrée. Réessayez.',
	// `CRM-073` T3 — Réglages ▸ Webhooks (docs/DESIGN_SYSTEM.md §5.79).
	'admin.webhooks.title': 'Webhooks',
	'admin.webhooks.intro':
		'Un webhook prévient un autre outil — un automate, un tableur, la comptabilité — dès qu’un événement choisi survient. Le CRM lui envoie un message signé dans la minute, et le réessaie s’il échoue.',
	'admin.webhooks.noworkspace': 'Aucun espace de travail : les webhooks se règlent dans un espace.',
	'admin.webhooks.forbidden.title': 'Réservé aux administrateurs',
	'admin.webhooks.forbidden.body': 'Seuls les administrateurs de l’espace règlent ses webhooks.',
	'admin.webhooks.error.title': 'Les webhooks n’ont pas pu être lus',
	'admin.webhooks.empty.title': 'Aucun webhook dans cet espace.',
	'admin.webhooks.empty.body': 'Créez-en un avec « Nouveau webhook » pour prévenir un autre outil.',
	'admin.webhooks.new': 'Nouveau webhook',
	'admin.webhooks.created': 'Webhook « {nom} » créé.',
	'admin.webhooks.saved': 'Webhook « {nom} » enregistré.',
	'admin.webhooks.deleted': 'Webhook « {nom} » supprimé.',
	'admin.webhooks.rotated': 'Secret du webhook « {nom} » régénéré.',
	'admin.webhooks.active': 'Actif',
	'admin.webhooks.inactive': 'Désactivé',
	'admin.webhooks.events.one': '{n} événement',
	'admin.webhooks.events.many': '{n} événements',
	'admin.webhooks.events.aria': 'Événements : {liste}',
	'admin.webhooks.last.none': 'Aucune remise',
	'admin.webhooks.last.delivered': 'Remise réussie',
	'admin.webhooks.last.failed': 'Remise en échec',
	'admin.webhooks.last.pending': 'En attente',
	'admin.webhooks.last.aria': 'Dernière remise : {etat}, le {date}',
	'admin.webhooks.history': 'Historique',
	'admin.webhooks.history.aria': 'Historique des remises de {nom}',
	'admin.webhooks.edit': 'Modifier',
	'admin.webhooks.edit.aria': 'Modifier le webhook {nom}',
	'admin.webhooks.rotate': 'Régénérer le secret',
	'admin.webhooks.rotate.aria': 'Régénérer le secret du webhook {nom}',
	'admin.webhooks.rotate.question': 'Régénérer le secret du webhook « {nom} » ?',
	'admin.webhooks.rotate.consequence':
		'L’ancien secret cesse aussitôt de signer : l’outil qui reçoit refusera les messages tant qu’il n’a pas pris le nouveau.',
	'admin.webhooks.rotate.confirm': 'Régénérer le secret',
	'admin.webhooks.rotate.pending': 'Régénération…',
	'admin.webhooks.delete': 'Supprimer',
	'admin.webhooks.delete.aria': 'Supprimer le webhook {nom}',
	'admin.webhooks.delete.question': 'Supprimer le webhook « {nom} » ?',
	'admin.webhooks.delete.consequence': 'Son historique de remises est supprimé avec lui. Aucun message ne partira plus vers cet outil.',
	'admin.webhooks.delete.confirm': 'Supprimer le webhook',
	'admin.webhooks.delete.pending': 'Suppression…',
	'admin.webhooks.form.new': 'Nouveau webhook',
	'admin.webhooks.form.edit': 'Modifier le webhook',
	'admin.webhooks.field.name': 'Nom',
	'admin.webhooks.field.url': 'Adresse',
	'admin.webhooks.field.url.help': 'Une adresse https:// de l’outil qui reçoit.',
	'admin.webhooks.field.channel': 'Channel',
	'admin.webhooks.field.channel.all': 'Tout l’espace',
	'admin.webhooks.field.channel.noTrack': 'Autres channels',
	'admin.webhooks.field.events': 'Événements',
	'admin.webhooks.field.events.cards': 'Affaires',
	'admin.webhooks.field.events.contacts': 'Contacts',
	'admin.webhooks.field.events.contactsOff':
		'Un webhook limité à un channel ne reçoit pas les événements de contact : les contacts n’appartiennent à aucun channel.',
	'admin.webhooks.field.events.personalData': 'Le nom et l’email des contacts sont envoyés à l’outil que vous désignez.',
	'admin.webhooks.field.active': 'Actif',
	'admin.webhooks.save': 'Enregistrer',
	'admin.webhooks.pending': 'Enregistrement…',
	'admin.webhooks.cancel': 'Annuler',
	'admin.webhooks.event.cardCreated': 'Affaire créée',
	'admin.webhooks.event.cardStepChanged': 'Étape changée',
	'admin.webhooks.event.cardOwnerChanged': 'Responsable changé',
	'admin.webhooks.event.cardArchived': 'Affaire archivée',
	'admin.webhooks.event.cardTrashed': 'Affaire mise à la corbeille',
	'admin.webhooks.event.cardRestored': 'Affaire restaurée',
	'admin.webhooks.event.contactCreated': 'Contact créé',
	'admin.webhooks.event.contactUpdated': 'Contact modifié',
	'admin.webhooks.event.contactDeleted': 'Contact supprimé ou anonymisé',
	'admin.webhooks.secret.title': 'Copiez ce secret maintenant',
	'admin.webhooks.secret.body':
		'C’est le secret de signature du webhook « {nom} ». Il ne sera plus affiché : l’outil qui reçoit s’en sert pour vérifier la signature.',
	'admin.webhooks.secret.label': 'Secret de signature',
	'admin.webhooks.secret.copy': 'Copier le secret',
	'admin.webhooks.secret.copied': 'Secret copié.',
	'admin.webhooks.secret.copyFailed': 'La copie a échoué : le secret est sélectionné, copiez-le au clavier.',
	'admin.webhooks.secret.done': 'J’ai copié le secret',
	'admin.webhooks.history.title': 'Remises de « {nom} »',
	'admin.webhooks.history.error': 'L’historique n’a pas pu être lu',
	'admin.webhooks.history.empty': 'Aucune remise pour ce webhook.',
	'admin.webhooks.history.col.date': 'Date',
	'admin.webhooks.history.col.event': 'Événement',
	'admin.webhooks.history.col.state': 'État',
	'admin.webhooks.history.col.attempts': 'Essais',
	'admin.webhooks.history.col.result': 'Dernier résultat',
	'admin.webhooks.history.col.commands': 'Commandes',
	'admin.webhooks.history.state.delivered': 'Remise',
	'admin.webhooks.history.state.pending': 'En attente',
	'admin.webhooks.history.state.failed': 'Échouée',
	'admin.webhooks.history.attempts': '{n} sur 5',
	'admin.webhooks.history.body': 'Voir le corps',
	'admin.webhooks.history.body.aria': 'Voir le corps de la remise du {date}',
	'admin.webhooks.history.resend': 'Renvoyer',
	'admin.webhooks.history.resend.aria': 'Renvoyer la remise du {date}',
	'admin.webhooks.history.resent': 'Remise renvoyée.',
	'admin.webhooks.history.truncated': 'Les {n} remises les plus récentes.',
	'admin.webhooks.history.close': 'Fermer l’historique',
	'admin.webhooks.motif.timeout': 'Délai dépassé',
	'admin.webhooks.motif.connectionRefused': 'Connexion refusée',
	'admin.webhooks.motif.addressForbidden': 'Adresse interne refusée',
	'admin.webhooks.motif.tls': 'Certificat refusé',
	'admin.webhooks.motif.dns': 'Nom introuvable',
	'admin.webhooks.motif.network': 'Erreur réseau',
	'admin.webhooks.refus.adresse': 'L’adresse doit commencer par https:// et tenir en 2 048 caractères.',
	'admin.webhooks.refus.nom': 'Le nom est obligatoire et tient en 80 caractères.',
	'admin.webhooks.refus.evenements':
		'Choisissez au moins un événement ; un webhook limité à un channel ne reçoit pas les événements de contact.',
	'admin.webhooks.refus.channel': 'Ce channel n’existe plus dans l’espace : choisissez-en un autre.',
	'admin.webhooks.refus.enAttente': 'Cette remise est encore en attente : elle sera réessayée d’elle-même.',
	'admin.webhooks.refus.desactive': 'Ce webhook est désactivé : activez-le pour renvoyer une remise.',
	'admin.webhooks.refus.forbidden': 'Seuls les administrateurs de l’espace règlent ses webhooks.',
	'admin.webhooks.refus.introuvable': 'Ce webhook n’est plus disponible. Rechargez la page.',
	'admin.webhooks.refus.panne': 'L’opération n’a pas abouti. Réessayez.',
	'card.labels.open': 'Étiquettes',
	'card.labels.legend': 'Étiquettes de l’affaire',
	'card.labels.close': 'Fermer',
	'card.labels.empty': 'Aucune étiquette dans cet espace.',
	'card.labels.empty.link': 'Préparer les étiquettes',
	'card.labels.loading': 'Chargement des étiquettes…',
	'card.labels.error': 'Les étiquettes n’ont pas pu être lues.',
	'card.labels.refus.archivee': 'Cette étiquette est archivée : elle ne se pose plus.',
	'card.labels.refus.forbidden': 'Vos droits ne vous permettent pas de modifier les étiquettes de cette affaire.',
	'card.labels.refus.panne': 'L’étiquette n’a pas pu être modifiée. Réessayez.',
	'liste.filtre.etiquette': 'Étiquette',
	'liste.filtre.etiquette.toutes': 'Toutes les étiquettes',
	// `CRM-112` T4.b — docs/DESIGN_SYSTEM.md §5.92.
	'liste.communs.bouton': 'Champs de l’affaire',
	'liste.communs.bouton.actifs': 'Champs de l’affaire ({nombre})',
	'liste.communs.panneau.aria': 'Filtrer sur les champs de l’affaire',
	'liste.communs.contient': 'Contient',
	'liste.communs.choix.aide': 'Est l’un des choix cochés.',
	'liste.communs.multi.aide': 'Contient l’un des choix cochés.',
	'liste.communs.de': 'De',
	'liste.communs.a': 'À',
	'liste.communs.du': 'Du',
	'liste.communs.au': 'Au',
	'liste.communs.case.indifferent': 'Indifférent',
	'liste.communs.case.oui': 'Oui',
	'liste.communs.case.non': 'Non',
	'liste.communs.case.vide': 'Vide',
	// `CRM-112` T4.c — docs/DESIGN_SYSTEM.md §5.92.
	'liste.communs.reference.personnes': 'Toutes les personnes',
	'liste.communs.reference.contacts': 'Tous les contacts',
	'liste.communs.fichier.renseigne': 'Renseigné',
	'liste.communs.fichier.vide': 'Vide',
	'liste.communs.erreur.nombre': 'Saisissez un nombre.',
	'liste.communs.appliquer': 'Appliquer',
	'liste.communs.fermer': 'Fermer',
	'liste.colonne.etiquettes': 'Étiquettes',
	// Réglages ▸ Modèles d'affaires — CRM-068 T4b1, docs/DESIGN_SYSTEM.md §5.71.
	'admin.settings.index.cardTemplates': "Modèles d'affaires",
	'admin.settings.index.cardTemplates.body':
		"Préparer les affaires qui se ressemblent : un titre proposé, une description, un montant et des points de checklist, repris à la création d'une affaire.",
	'admin.cardTemplates.title': "Modèles d'affaires",
	'admin.cardTemplates.intro':
		"Un modèle sert les affaires d'un workflow. Choisi dans « Nouvelle affaire », il pose son titre proposé, sa description, son montant, ses réponses et ses points de checklist sur l'affaire qui naît.",
	'admin.cardTemplates.noworkspace': "Choisissez un espace de travail pour en voir les modèles d'affaires.",
	'admin.cardTemplates.forbidden.title': 'Réservé aux administrateurs',
	'admin.cardTemplates.forbidden.body': "Les modèles d'affaires se gèrent par les administrateurs de l'espace.",
	'admin.cardTemplates.error.title': "Les modèles d'affaires n'ont pas pu être lus",
	'admin.cardTemplates.empty.title': "Aucun modèle d'affaire.",
	'admin.cardTemplates.empty.body':
		"Posez un modèle par « Nouveau modèle », ou enregistrez une affaire existante comme modèle depuis sa fiche.",
	'admin.cardTemplates.new': 'Nouveau modèle',
	'admin.cardTemplates.showArchived': 'Afficher les archivés',
	'admin.cardTemplates.archived': 'Archivé',
	'admin.cardTemplates.points.one': '{n} point',
	'admin.cardTemplates.points.many': '{n} points',
	'admin.cardTemplates.edit': 'Modifier',
	'admin.cardTemplates.edit.aria': 'Modifier le modèle {nom}',
	'admin.cardTemplates.archive': 'Archiver',
	'admin.cardTemplates.archive.aria': 'Archiver le modèle {nom}',
	'admin.cardTemplates.unarchive': 'Désarchiver',
	'admin.cardTemplates.unarchive.aria': 'Désarchiver le modèle {nom}',
	'admin.cardTemplates.archived.done': 'Modèle « {nom} » archivé.',
	'admin.cardTemplates.unarchived': 'Modèle « {nom} » désarchivé.',
	'admin.cardTemplates.saved': 'Modèle « {nom} » enregistré.',
	'admin.cardTemplates.form.new': "Nouveau modèle d'affaire",
	'admin.cardTemplates.form.edit': "Modifier le modèle d'affaire",
	'admin.cardTemplates.field.workflow': 'Workflow',
	'admin.cardTemplates.field.workflow.fixed': 'Ce modèle sert les affaires du workflow « {workflow} ».',
	'admin.cardTemplates.field.name': 'Nom',
	'admin.cardTemplates.field.title': 'Titre proposé',
	'admin.cardTemplates.field.description': 'Description',
	'admin.cardTemplates.field.amount': 'Montant',
	'admin.cardTemplates.field.currency': 'Devise',
	'admin.cardTemplates.field.points': 'Points de checklist',
	'admin.cardTemplates.point.aria': 'Point {n}',
	'admin.cardTemplates.point.remove': 'Retirer',
	'admin.cardTemplates.point.remove.aria': 'Retirer le point {n}',
	'admin.cardTemplates.point.add': 'Ajouter un point',
	'admin.cardTemplates.answers.legend': 'Réponses aux questions',
	'admin.cardTemplates.answers.loading': 'Chargement des questions…',
	'admin.cardTemplates.answers.error':
		'Les questions de ce workflow n’ont pas pu être lues : le modèle garde ses réponses si vous l’enregistrez.',
	'admin.cardTemplates.answers.none': 'Ce workflow ne pose aucune question.',
	'admin.cardTemplates.answers.onCard': 'Se renseigne sur l’affaire.',
	'admin.cardTemplates.answers.kept': 'Réponse reprise d’une affaire, conservée.',
	'admin.cardTemplates.answers.archived.one': '{n} réponse à une question archivée, conservée.',
	'admin.cardTemplates.answers.archived.many': '{n} réponses à des questions archivées, conservées.',
	'admin.cardTemplates.answers.workflowChange': 'Changer de workflow efface les réponses saisies.',
	'admin.cardTemplates.save': 'Enregistrer',
	'admin.cardTemplates.pending': 'Enregistrement…',
	'admin.cardTemplates.cancel': 'Annuler',
	'admin.cardTemplates.refus.nom': 'Un modèle non archivé porte déjà ce nom : choisissez-en un autre.',
	'admin.cardTemplates.refus.forme':
		'Ce modèle ne convient pas : le nom compte de 1 à 120 caractères, le titre au plus 500, et la devise trois lettres majuscules.',
	'admin.cardTemplates.refus.point': 'Un point de checklist est vide ou dépasse 200 caractères.',
	'admin.cardTemplates.refus.reponse':
		'Une réponse ne convient pas à sa question — une adresse, un nombre ou une date mal formés : corrigez-la.',
	'admin.cardTemplates.refus.forbidden': "Les modèles d'affaires se gèrent par les administrateurs de l'espace.",
	'admin.cardTemplates.refus.sansEffet': "Rien n'a été enregistré : ce modèle n'est plus modifiable par vous, ou il a disparu.",
	'admin.cardTemplates.refus.panne': "Le modèle n'a pas pu être enregistré. Réessayez.",
	'admin.cardTemplates.refus.montant': 'Le montant doit être un nombre, avec au plus deux décimales.',
	'admin.workflows.title': 'Éditeur de workflows',
	'admin.workflows.aria': "Workflows de l'espace de travail",
	'admin.workflows.list.aria': 'Choisir un workflow',
	'admin.workflows.steps.aria': 'Étapes de {workflow}',
	'admin.workflows.steps.title': 'Étapes',
	'admin.workflows.default': 'Par défaut',
	'admin.workflows.scope.global': 'Global',
	'admin.workflows.scope.track': 'Propre à un track',
	// CRM-118 T1.b — l'en-tête du workflow choisi (docs/SPEC-workflow-engine.md §7 quinquies.2, docs/DESIGN_SYSTEM.md §5.72).
	'admin.workflows.archived': 'Archivé',
	'admin.workflows.showArchived': 'Afficher les archivés',
	'admin.workflows.header.toolbar': 'Commandes du workflow {nom}',
	'admin.workflows.header.rename': 'Renommer',
	'admin.workflows.header.rename.aria': 'Renommer le workflow {nom}',
	'admin.workflows.header.rename.field': 'Nom du workflow',
	'admin.workflows.header.default': 'Définir par défaut',
	'admin.workflows.header.default.aria': 'Définir le workflow {nom} par défaut',
	'admin.workflows.header.copy': 'Copier vers un track',
	'admin.workflows.header.copy.aria': 'Copier le workflow {nom} vers un track',
	'admin.workflows.header.copy.title': 'Copier « {nom} » vers un track',
	'admin.workflows.header.copy.track': 'Track',
	'admin.workflows.header.copy.name': 'Nom de la copie',
	'admin.workflows.header.copy.name.help':
		'La copie reprend les étapes, les transitions et le formulaire, puis évolue seule. Laissé vide, le nom reprend celui du workflow.',
	'admin.workflows.header.copy.submit': 'Copier',
	'admin.workflows.header.archive': 'Archiver',
	'admin.workflows.header.archive.aria': 'Archiver le workflow {nom}',
	'admin.workflows.header.archive.confirm.title': 'Archiver le workflow « {nom} » ?',
	'admin.workflows.header.archive.confirm.body':
		'Aucun channel ne pourra plus le choisir. Sa structure et ses versions sont conservées, et vous pourrez le rétablir en cochant « Afficher les archivés ».',
	'admin.workflows.header.archive.confirm.action': 'Archiver',
	'admin.workflows.header.restore': 'Rétablir',
	'admin.workflows.header.restore.aria': 'Rétablir le workflow {nom}',
	'admin.workflows.header.live.renamed': 'Le workflow s’appelle désormais « {nom} ».',
	'admin.workflows.header.live.default': 'Le workflow « {nom} » est désormais le workflow par défaut.',
	'admin.workflows.header.live.copied': 'La copie de « {nom} » est créée, et c’est elle qui est ouverte.',
	'admin.workflows.header.live.archived': 'Le workflow « {nom} » est archivé.',
	'admin.workflows.header.live.restored': 'Le workflow « {nom} » est rétabli.',
	'admin.workflows.header.refus.employe.one':
		'Un channel emploie encore ce workflow : changez-lui de workflow depuis l’arborescence d’abord.',
	'admin.workflows.header.refus.employe.other':
		'{n} channels emploient encore ce workflow : changez-leur de workflow depuis l’arborescence d’abord.',
	'admin.workflows.header.refus.par-defaut':
		'C’est le workflow par défaut : désignez un autre workflow par défaut d’abord.',
	'admin.workflows.header.refus.non-global':
		'Seul un workflow global peut être le défaut, ou être copié vers un track.',
	'admin.workflows.header.refus.archive': 'Ce workflow est archivé : rétablissez-le d’abord.',
	'admin.workflows.header.refus.nom-vide': 'Le nom du workflow ne peut pas être vide.',
	'admin.workflows.header.refus.track-introuvable': 'Ce track est introuvable dans cet espace de travail.',
	'admin.workflows.header.refus.introuvable': 'Ce workflow est introuvable : il a peut-être été retiré entre-temps.',
	'admin.workflows.header.refus.interdit': 'Seul un administrateur de l’espace de travail peut faire ce geste.',
	'admin.workflows.header.refus.reseau': 'Le serveur n’a pas pu être joint. Vérifiez la connexion et réessayez.',
	'admin.workflows.header.refus.inconnu': 'Le geste n’a pas abouti. Réessayez, ou rechargez l’écran.',
	'admin.workflows.header.refus.sans-effet': 'Rien n’a changé : ce workflow ne vous est peut-être plus accessible.',
	'admin.workflows.empty.title': "Aucun workflow dans cet espace de travail",
	// L'état vide portait « un workflow se crée par l'API » : c'était vrai jusqu'à CRM-031, dont le
	// §3 bis livre le geste ici. Un état vide d'écran d'administration doit porter l'issue qui le
	// comble (docs/DESIGN_SYSTEM.md §5.15), et non renvoyer à un outil que l'administrateur n'a pas.
	'admin.workflows.empty.body':
		"Créez le premier workflow de cet espace de travail : il naîtra sans étape, et cet écran servira à le composer. La copie vers un track reste un geste d'API.",

	// La création d'un workflow — CRM-031, docs/SPEC-workflow-engine.md §3 bis.
	'admin.workflows.create.action': 'Nouveau workflow',
	'admin.workflows.create.title': 'Nouveau workflow',
	'admin.workflows.create.name': 'Nom',
	'admin.workflows.create.scope': 'Portée',
	'admin.workflows.create.scope.global': 'Global',
	'admin.workflows.create.scope.track': 'Propre à un track',
	'admin.workflows.create.scope.help':
		"Un workflow global est disponible pour tous les tracks ; un workflow propre à un track n'est proposé qu'aux channels de ce track.",
	'admin.workflows.create.track': 'Track',
	'admin.workflows.create.track.choose': 'Choisir un track…',
	'admin.workflows.create.track.loading': 'Chargement des tracks…',
	'admin.workflows.create.track.none':
		"Aucun track n'existe encore dans cet espace de travail. Un workflow propre à un track en demande un ; créez-le depuis l'administration de l'arborescence.",
	'admin.workflows.create.track.error': 'Les tracks n’ont pas pu être chargés.',
	'admin.workflows.create.empty':
		"Il naîtra sans étape : ajoutez-les ensuite depuis cet écran, et désignez celle par laquelle une affaire commence.",
	'admin.workflows.create.done': 'Le workflow « {nom} » est créé. Il n’a encore aucune étape.',
	// CRM-100 (docs/SPEC-administration-arborescence.md §13.5, docs/DESIGN_SYSTEM.md §5.55) : le bandeau de retour.
	'admin.workflows.retour.aria': 'Création d’un channel en cours',
	'admin.workflows.retour.body': 'Vous créez un channel. Créez puis composez son workflow, et revenez-y.',
	'admin.workflows.retour.body.created': 'Le workflow « {nom} » sera présélectionné au retour.',
	'admin.workflows.retour.action': 'Revenir au nouveau channel',
	'admin.workflows.refus.creation.forbidden':
		"Vous n'avez pas le droit de créer un workflow dans cet espace de travail.",
	'admin.workflows.refus.creation.forme-refusee':
		'La base a refusé ces valeurs : un nom ne peut pas être vide, et une portée propre à un track en exige un.',
	'admin.workflows.refus.creation.reference-absente':
		"Le track choisi n'existe plus, ou n'appartient pas à cet espace de travail.",
	'admin.workflows.error.title': "Les workflows n'ont pas pu être chargés",
	'admin.workflows.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.workflows.choose.title': 'Choisissez un workflow',
	'admin.workflows.choose.body': 'Ses étapes apparaîtront ici, dans leur ordre.',
	'admin.workflows.steps.empty': "Ce workflow n'a aucune étape.",
	'admin.workflows.steps.empty.hint':
		"Ajoutez une première étape depuis le catalogue : elle deviendra l'étape initiale si vous la désignez.",
	'admin.workflows.steps.error': 'Les étapes de ce workflow n’ont pas pu être chargées.',
	'admin.workflows.initial': 'Étape initiale',
	'admin.workflows.initial.none':
		"Ce workflow n'a aucune étape initiale : aucune card ne peut y entrer tant qu'elle n'est pas désignée.",
	// La mention de divergence — CRM-032, docs/SPEC-workflow-engine.md §4 bis.4. Trois phrases
	// distinctes plutôt qu'une seule construite par morceaux : le §10 du design system interdit la
	// concaténation, et « la source a changé » n'est pas une variante de « elle n'a pas changé ».
	'admin.workflows.derived.from': 'Ce workflow dérive de « {source} ».',
	'admin.workflows.derived.unchanged': "La source n'a pas changé depuis la copie du {date}.",
	'admin.workflows.derived.changed':
		'La source a changé depuis la copie du {date}. Les modifications ne sont pas reportées automatiquement.',
	'admin.workflows.derived.sourceArchived': 'Cette source est archivée.',
	'admin.workflows.derived.error': "L'origine de ce workflow n'a pas pu être lue.",

	// Le geste « comparer à la source » — CRM-032, docs/SPEC-workflow-engine.md §4 quater.
	// Le libellé du bouton ne change PAS pendant l'appel (§4 quater.4) : une commande qui se renomme
	// sous le doigt fait douter de ce qui a été pressé. C'est la phrase à côté qui porte l'attente.
	'admin.workflows.compareSource.action': 'Comparer à la source',
	'admin.workflows.compareSource.aria': 'Comparer ce workflow à sa source « {source} »',
	'admin.workflows.compareSource.running': 'Comparaison en cours',
	'admin.workflows.compareSource.title': 'Écart avec la source',
	'admin.workflows.compareSource.identical': 'Cette copie est identique à sa source.',
	'admin.workflows.compareSource.summary':
		'{ajouts} ajout(s), {retraits} retrait(s), {modifications} modification(s).',
	// Une collection vide est nommée par la clé du bloc des versions, `…versions.compare.empty` :
	// le rendu des collections est PARTAGÉ entre les deux comparaisons (`CollectionsComparees`), et
	// une seconde phrase pour dire la même chose ferait diverger deux écrans qui doivent se lire
	// pareil. C'est aussi ce qui a fait retirer d'ici une clé jumelle restée sans emploi.
	// L'en-tête non comparé est ÉCRIT, jamais tu (§4 quater.4) : rendre un intitulé « Workflow »
	// toujours vide enseignerait qu'on a regardé et que c'est identique, ce qui est faux.
	'admin.workflows.compareSource.headerExcluded':
		"Le nom, la portée et le track ne sont pas comparés : la copie ne les reprend pas de sa source.",
	'admin.workflows.compareSource.refus.authentification':
		'Cette comparaison demande une session ouverte.',
	'admin.workflows.compareSource.refus.workflow-introuvable':
		"Ce workflow n'est plus lisible. Rechargez l'écran.",
	'admin.workflows.compareSource.refus.workflow-non-derive':
		"Ce workflow n'est la copie d'aucun autre.",
	'admin.workflows.compareSource.refus.source-introuvable':
		"La source de ce workflow n'est plus lisible.",
	'admin.workflows.compareSource.refus.generique': "La comparaison n'a pas abouti.",

	'admin.workflows.overridden': 'Libellé surchargé',
	'admin.workflows.fromCatalog': 'Du catalogue : {libelle}',
	'admin.workflows.probability': 'Probabilité : {valeur} %',
	'admin.workflows.probability.default': 'Probabilité du catalogue',
	'admin.workflows.stale': 'Relance après {valeur} j',
	'admin.workflows.stale.default': 'Seuil du catalogue',

	'admin.workflows.action.add': 'Ajouter une étape',
	'admin.workflows.action.addNode': 'Ajouter {nom}',
	'admin.workflows.action.override': 'Surcharger {nom}',
	'admin.workflows.action.setInitial': 'Désigner {nom} comme étape initiale',
	'admin.workflows.action.remove': 'Retirer {nom}',
	'admin.workflows.catalogue.title': 'Nœuds ajoutables',
	'admin.workflows.catalogue.empty':
		'Tous les nœuds actifs du catalogue sont déjà des étapes de ce workflow.',
	'admin.workflows.catalogue.none':
		'Le catalogue ne porte encore aucun nœud. Créez-y vos étapes — Prospection, Négociation… — pour les ajouter ici ; le guide de démarrage peut aussi poser un workflow de départ complet.',
	'admin.workflows.catalogue.none.action': 'Ouvrir le catalogue de nœuds',
	'admin.workflows.catalogue.loading': 'Chargement du catalogue…',
	'admin.workflows.catalogue.error': 'Le catalogue n’a pas pu être chargé.',

	'admin.workflows.form.override': 'Surcharges de {nom}',
	'admin.workflows.form.label': 'Libellé surchargé',
	'admin.workflows.form.label.help':
		'Laisser vide reprend le libellé du catalogue. Une valeur blanche est refusée.',
	'admin.workflows.form.probability': 'Probabilité (%)',
	'admin.workflows.form.probability.help':
		'De 0 à 100. Laisser vide reprend la probabilité du catalogue ; 0 est une valeur, pas une absence.',
	'admin.workflows.form.probability.invalid': 'La probabilité doit être comprise entre 0 et 100.',
	'admin.workflows.form.stale': 'Seuil de relance (jours)',
	'admin.workflows.form.stale.help':
		'Nombre entier de jours, strictement positif. Laisser vide reprend le seuil du catalogue.',
	'admin.workflows.form.description': 'Description de l’étape',
	'workflow.step.descriptionButton': 'Description de l’étape {etape}',
	'admin.workflows.form.description.help': 'Vide, l’étape reprend celle du nœud : « {description} ».',
	'admin.workflows.form.description.helpNone': 'Vide, l’étape n’a pas de description : le nœud n’en porte aucune.',
	'admin.workflows.form.stale.invalid':
		'Le seuil de relance doit être un nombre entier de jours strictement positif.',

	'admin.workflows.remove.confirm': 'Retirer l’étape « {nom} » ?',
	'admin.workflows.remove.confirm.body':
		"Elle est retirée du workflow, et le nœud reste au catalogue. Une étape occupée par des cards ne peut pas être retirée : la base le refuse.",
	'admin.workflows.remove.confirm.action': 'Retirer',

	'admin.workflows.refus.forbidden':
		'Seul un administrateur de cet espace de travail peut composer un workflow.',
	'admin.workflows.refus.noeud-deja-employe': 'Ce nœud est déjà une étape de ce workflow.',
	'admin.workflows.refus.etape-occupee':
		"Cette étape porte des affaires : elle ne peut pas être retirée tant qu'elles l'occupent.",
	'admin.workflows.refus.reference-absente':
		"Ce workflow ou ce nœud n'existe plus, ou n'appartient pas à cet espace de travail.",
	'admin.workflows.refus.forme-refusee':
		'Cette valeur a été refusée : vérifiez le libellé, la probabilité et le seuil.',
	'admin.workflows.refus.network': "La requête n'a pas abouti. Réessayez.",
	'admin.workflows.refus.unknown': "L'enregistrement a échoué.",

	// --- Les arêtes du graphe — deuxième tranche, docs/SPEC-workflow-engine.md §7 bis.9 -----
	'admin.workflows.transitions.aria': 'Transitions de {workflow}',
	'admin.workflows.transitions.title': 'Transitions déclarées',
	'admin.workflows.transitions.intro':
		"Une card ne peut aller que là où une transition la mène. Une étape sans sortie est un point d'arrivée.",
	'admin.workflows.transitions.loading': 'Chargement des transitions…',
	'admin.workflows.transitions.error': 'Les transitions de ce workflow n’ont pas pu être chargées.',
	'admin.workflows.transitions.none': 'Aucune sortie : les cards s’y arrêtent.',
	'admin.workflows.transitions.toward': 'Vers {arrivee}',
	'admin.workflows.transitions.label.default': 'Libellé de l’étape d’arrivée',
	'admin.workflows.transitions.requireComment': 'Motif exigé',
	'admin.workflows.transitions.tooFewSteps':
		'Une transition relie deux étapes : ajoutez-en une seconde avant d’en déclarer une.',

	'admin.workflows.transitions.action.declare': 'Déclarer une transition',
	'admin.workflows.transitions.action.edit': 'Modifier la transition {depart} vers {arrivee}',
	'admin.workflows.transitions.action.remove': 'Retirer la transition {depart} vers {arrivee}',

	'admin.workflows.transitions.form.declare': 'Nouvelle transition',
	'admin.workflows.transitions.form.edit': 'Transition {depart} vers {arrivee}',
	'admin.workflows.transitions.form.from': 'Étape de départ',
	'admin.workflows.transitions.form.to': 'Étape d’arrivée',
	'admin.workflows.transitions.form.to.empty':
		'Toutes les arrivées possibles depuis cette étape sont déjà déclarées.',
	'admin.workflows.transitions.form.label': 'Libellé du bouton',
	'admin.workflows.transitions.form.label.help':
		'Laisser vide affiche le libellé de l’étape d’arrivée dans le menu d’une card. Une valeur blanche est refusée.',
	'admin.workflows.transitions.form.label.invalid': 'Le libellé ne peut pas être blanc.',
	'admin.workflows.transitions.form.requireComment': 'Exiger un motif',
	'admin.workflows.transitions.form.requireComment.help':
		'Le déplacement d’une card par cette transition sera refusé sans commentaire.',

	'admin.workflows.transitions.remove.confirm': 'Retirer la transition {depart} vers {arrivee} ?',
	'admin.workflows.transitions.remove.confirm.body':
		'Les cards ne pourront plus emprunter ce chemin. Les deux étapes restent dans le workflow.',
	'admin.workflows.transitions.remove.confirm.action': 'Retirer la transition',

	'admin.workflows.refus.arete-deja-declaree': 'Cette transition est déjà déclarée.',
	'admin.workflows.refus.transition.reference-absente':
		'Une des deux étapes n’existe plus dans ce workflow.',
	'admin.workflows.refus.transition.forme-refusee':
		'Cette transition a été refusée : une étape ne va pas vers elle-même, et un libellé fourni ne peut pas être blanc.',
	'admin.workflows.refus.sans-effet':
		"Rien n'a été modifié : vous n'avez plus le droit d'écrire sur ce workflow, ou l'étape a disparu.",

	'live.workflows.added': 'Étape ajoutée',
	'live.workflows.moved': 'Étape déplacée',
	'live.workflows.overridden': 'Surcharges enregistrées',
	'live.workflows.initial': 'Étape initiale désignée',
	'live.workflows.removed': 'Étape retirée',
	'live.workflows.transition.declared': 'Transition déclarée',
	'live.workflows.transition.updated': 'Transition modifiée',
	'live.workflows.transition.removed': 'Transition retirée',

	// --- Les champs du formulaire — troisième tranche, docs/SPEC-workflow-engine.md §7 bis.10 ---
	'admin.workflows.fields.aria': 'Champs du formulaire de {workflow}',
	'admin.workflows.fields.title': 'Champs du formulaire',
	'admin.workflows.fields.intro':
		'Les questions posées sur chaque affaire de ce workflow. Leur visibilité étape par étape se règle dans la grille ci-dessous.',
	'admin.workflows.fields.loading': 'Chargement des champs…',
	'admin.workflows.fields.error': 'Les champs de ce workflow n’ont pas pu être chargés.',
	'admin.workflows.fields.empty': 'Aucun champ dans ce formulaire',
	'admin.workflows.fields.empty.hint':
		'Les affaires de ce workflow n’ont aucune question à renseigner. Déclarez un premier champ pour en poser une.',
	'admin.workflows.fields.archived': 'Archivé',

	'admin.workflows.fields.action.declare': 'Déclarer un champ',
	'admin.workflows.fields.action.edit': 'Modifier le champ {nom}',
	'admin.workflows.fields.action.archive': 'Archiver le champ {nom}',
	'admin.workflows.fields.action.restore': 'Restaurer le champ {nom}',

	'admin.workflows.fields.form.declare': 'Nouveau champ',
	'admin.workflows.fields.form.edit': 'Champ « {nom} »',
	'admin.workflows.fields.form.key': 'Clé',
	'admin.workflows.fields.form.key.help':
		'Minuscules, chiffres et tirets simples. Elle identifie le champ dans les exports et les messages d’erreur, et ne se modifie plus ensuite.',
	'admin.workflows.fields.form.key.invalid':
		'La clé n’accepte que des minuscules, des chiffres et des tirets simples, sans tiret au début ni à la fin.',
	'admin.workflows.fields.form.key.frozen':
		'Clé : {cle}. Elle ne se modifie pas : les exports et les messages d’erreur la citent. Archivez ce champ et redéclarez-en un pour en changer.',
	'admin.workflows.fields.form.label': 'Libellé',
	'admin.workflows.fields.form.label.help': 'Le texte affiché au-dessus de la question, sur chaque affaire.',
	'admin.workflows.fields.form.label.invalid': 'Le libellé ne peut pas être blanc.',
	'admin.workflows.fields.form.type': 'Type',
	'admin.workflows.fields.form.type.help':
		'Il détermine ce qu’une réponse peut contenir. Il se choisit maintenant et ne se modifie plus ensuite.',
	'admin.workflows.fields.form.type.frozen':
		'Type : {type}. Il ne se modifie pas : les réponses déjà saisies resteraient dans l’ancien format, et aucune conversion n’existe encore.',
	'admin.workflows.fields.form.help': 'Texte d’aide',
	'admin.workflows.fields.form.help.help':
		'Facultatif. Affiché sous la question pour expliquer ce qui est attendu.',
	'admin.workflows.fields.form.help.invalid': 'Le texte d’aide ne peut pas être blanc : laissez-le vide.',
	'admin.workflows.fields.form.currency': 'Devise',
	'admin.workflows.fields.form.currency.help': 'Code de trois lettres, par exemple EUR.',
	'admin.workflows.fields.form.currency.invalid':
		'La devise s’écrit en trois lettres majuscules, par exemple EUR.',
	'admin.workflows.fields.form.choices': 'Choix proposés',
	'admin.workflows.fields.form.choices.help':
		'Au moins un choix. La clé identifie la réponse et ne doit apparaître qu’une fois ; le libellé est ce que l’équipe lit.',
	'admin.workflows.fields.form.choices.key': 'Clé du choix',
	'admin.workflows.fields.form.choices.label': 'Libellé du choix',
	'admin.workflows.fields.form.choices.add': 'Ajouter un choix',
	'admin.workflows.fields.form.choices.remove': 'Retirer le choix {nom}',
	'admin.workflows.fields.form.choices.invalid.aucun-choix':
		'Un champ à choix a besoin d’au moins un choix.',
	'admin.workflows.fields.form.choices.invalid.cle-vide': 'Chaque choix a besoin d’une clé.',
	'admin.workflows.fields.form.choices.invalid.libelle-vide': 'Chaque choix a besoin d’un libellé.',
	'admin.workflows.fields.form.choices.invalid.cle-dupliquee':
		'Deux choix portent la même clé : les réponses seraient impossibles à distinguer.',

	'admin.workflows.fields.archive.confirm': 'Archiver le champ « {nom} » ?',
	'admin.workflows.fields.archive.confirm.body':
		'Il disparaît des formulaires, les réponses déjà saisies sont conservées, et la restauration le remet en place. Le produit ne supprime aucun champ.',
	'admin.workflows.fields.archive.confirm.action': 'Archiver',

	// Les quinze types de docs/SPEC-form-composer.md §2.3.
	'admin.workflows.fields.type.text': 'Texte court',
	'admin.workflows.fields.type.textarea': 'Texte long',
	'admin.workflows.fields.type.number': 'Nombre',
	'admin.workflows.fields.type.money': 'Montant',
	'admin.workflows.fields.type.date': 'Date',
	'admin.workflows.fields.type.datetime': 'Date et heure',
	'admin.workflows.fields.type.select': 'Choix unique',
	'admin.workflows.fields.type.multiselect': 'Choix multiple',
	'admin.workflows.fields.type.checkbox': 'Case à cocher',
	'admin.workflows.fields.type.url': 'Adresse web',
	'admin.workflows.fields.type.email': 'Adresse email',
	'admin.workflows.fields.type.phone': 'Téléphone',
	'admin.workflows.fields.type.user': 'Membre de l’espace',
	'admin.workflows.fields.type.contact': 'Contact',
	'admin.workflows.fields.type.file': 'Fichier',

	'admin.workflows.refus.champ.cle-deja-prise': 'Cette clé est déjà prise dans ce workflow.',
	'admin.workflows.refus.champ.reference-absente':
		'Ce workflow n’existe plus, ou n’appartient pas à cet espace de travail.',
	'admin.workflows.refus.champ.forme-refusee':
		'Ce champ a été refusé : vérifiez la clé, le libellé, le texte d’aide, le type et ses options.',

	// --- La grille champ × étape — quatrième tranche, docs/SPEC-workflow-engine.md §7 bis.11 ---
	'admin.workflows.rules.aria': 'Règles de visibilité de {workflow}',
	'admin.workflows.rules.title': 'Visibilité des champs, étape par étape',
	'admin.workflows.rules.intro':
		'Ce que chaque champ devient à chaque étape. Un champ exigé doit être renseigné pour qu’une affaire entre dans l’étape.',
	'admin.workflows.rules.loading': 'Chargement des règles de visibilité…',
	'admin.workflows.rules.error': 'Les règles de visibilité n’ont pas pu être chargées.',
	'admin.workflows.rules.column.field': 'Champ',
	'admin.workflows.rules.cell.aria': 'Visibilité de « {champ} » à l’étape « {etape} »',
	'admin.workflows.rules.state.defaut': 'Par défaut',
	'admin.workflows.rules.state.hidden': 'Masqué',
	'admin.workflows.rules.state.visible': 'Affiché',
	'admin.workflows.rules.state.required': 'Exigé',
	'admin.workflows.rules.note.default':
		'« Par défaut » affiche le champ, comme « Affiché » : les deux produisent le même formulaire, le premier sans enregistrer aucune règle, le second en enregistrant une règle explicite.',
	'admin.workflows.rules.note.archived.one':
		'Un champ archivé n’apparaît pas dans cette grille : il ne figure dans aucun formulaire. Ses règles sont conservées et redeviennent effectives s’il est restauré.',
	'admin.workflows.rules.note.archived.many':
		'{nombre} champs archivés n’apparaissent pas dans cette grille : ils ne figurent dans aucun formulaire. Leurs règles sont conservées et redeviennent effectives s’ils sont restaurés.',
	'admin.workflows.rules.noFields':
		'Aucun champ actif : déclarez un champ, ou restaurez-en un, pour régler sa visibilité.',
	'admin.workflows.rules.noSteps': 'Aucune étape : ajoutez une étape pour régler la visibilité des champs.',

	'admin.workflows.refus.regle.reference-absente':
		'Ce champ ou cette étape n’existe plus, ou n’appartient pas à ce workflow.',
	'admin.workflows.refus.regle.forme-refusee':
		'Cette visibilité a été refusée : seuls « masqué », « affiché » et « exigé » existent.',

	// --- Les exigences de transition — cinquième tranche, docs/SPEC-workflow-engine.md §7 bis.12 ---
	// --- Les checklists dans l'éditeur de workflows — CRM-068 T3b (docs/SPEC-checklists.md §4 ; DESIGN_SYSTEM §5.70 bis) ---
	'admin.workflows.checklists.aria': 'Checklists des étapes de {workflow}',
	'admin.workflows.checklists.title': 'Checklists des étapes',
	'admin.workflows.checklists.intro': 'Les points d’une étape sont ajoutés aux affaires qui y entrent. Un point archivé n’est plus ajouté ; ceux déjà copiés restent.',
	'admin.workflows.checklists.loading': 'Chargement des checklists des étapes',
	'admin.workflows.checklists.error': 'Les checklists des étapes n’ont pas pu être chargées.',
	'admin.workflows.checklists.empty': 'Aucun point pour cette étape.',
	'admin.workflows.checklists.archived': 'Archivé',
	'admin.workflows.checklists.add': 'Ajouter un point',
	'admin.workflows.checklists.add.aria': 'Ajouter un point à l’étape {etape}',
	'admin.workflows.checklists.add.label': 'Libellé du point',
	'admin.workflows.checklists.add.submit': 'Ajouter',
	'admin.workflows.checklists.rename': 'Renommer',
	'admin.workflows.checklists.rename.aria': 'Renommer le point {libelle}',
	'admin.workflows.checklists.rename.label': 'Nouveau libellé',
	'admin.workflows.checklists.rename.submit': 'Renommer',
	'admin.workflows.checklists.up': 'Monter',
	'admin.workflows.checklists.up.aria': 'Monter le point {libelle}',
	'admin.workflows.checklists.down': 'Descendre',
	'admin.workflows.checklists.down.aria': 'Descendre le point {libelle}',
	'admin.workflows.checklists.archive': 'Archiver',
	'admin.workflows.checklists.archive.aria': 'Archiver le point {libelle}',
	'admin.workflows.checklists.unarchive': 'Désarchiver',
	'admin.workflows.checklists.unarchive.aria': 'Désarchiver le point {libelle}',
	'admin.workflows.checklists.saving': 'Enregistrement…',
	'admin.workflows.checklists.cancel': 'Annuler',
	'admin.workflows.checklists.required.title': 'Points de checklist exigés',
	'admin.workflows.checklists.required.none': 'Aucun point exigé.',
	'admin.workflows.checklists.required.archived': 'Toujours exigé : retirez l’exigence pour ne plus bloquer cette transition.',
	'admin.workflows.checklists.required.remove': 'Ne plus exiger',
	'admin.workflows.checklists.required.remove.aria': 'Ne plus exiger le point {libelle} pour {transition}',
	'admin.workflows.checklists.required.add': 'Exiger un point',
	'admin.workflows.checklists.required.add.aria': 'Exiger un point pour {transition}',
	'admin.workflows.checklists.required.select': 'Point',
	'admin.workflows.checklists.required.select.empty': 'Choisir un point…',
	'admin.workflows.checklists.required.submit': 'Exiger',
	'admin.workflows.checklists.required.noPoints': 'L’étape de départ n’a aucun point.',
	'admin.workflows.checklists.required.allRequired': 'Tous les points de l’étape de départ sont déjà exigés.',
	'admin.workflows.checklists.live.added': 'Point « {libelle} » ajouté à l’étape {etape}',
	'admin.workflows.checklists.live.renamed': 'Point renommé « {libelle} »',
	'admin.workflows.checklists.live.moved': 'Point « {libelle} » déplacé',
	'admin.workflows.checklists.live.archived': 'Point « {libelle} » archivé',
	'admin.workflows.checklists.live.unarchived': 'Point « {libelle} » désarchivé',
	'admin.workflows.checklists.live.required': 'Point « {libelle} » exigé',
	'admin.workflows.checklists.live.unrequired': 'Point « {libelle} » n’est plus exigé',
	'admin.workflows.checklists.refus.libelle': 'Un point porte un libellé de 1 à 200 caractères.',
	'admin.workflows.checklists.refus.hors-etape': 'Une transition n’exige que des points de son étape de départ.',
	'admin.workflows.checklists.refus.deja-exige': 'Cette transition exige déjà ce point.',
	'admin.workflows.checklists.refus.forbidden': 'Seul un administrateur de l’espace modifie les checklists des étapes.',
	'admin.workflows.checklists.refus.sans-effet': 'Rien n’a changé : ce point a peut-être été modifié entre-temps. Les checklists ont été relues.',
	'admin.workflows.checklists.refus.network': 'La connexion a échoué : rien n’a été enregistré.',
	'admin.workflows.checklists.refus.unknown': 'L’enregistrement a échoué : rien n’a été modifié.',
	'admin.workflows.requirements.aria': 'Exigences des transitions de {workflow}',
	'admin.workflows.requirements.title': 'Champs exigés pour franchir une transition',
	'admin.workflows.requirements.intro':
		'Ce qu’une affaire doit avoir renseigné pour emprunter chaque chemin. Une exigence vient de la règle de l’étape d’arrivée, ou de la transition elle-même.',
	'admin.workflows.requirements.loading': 'Chargement des exigences…',
	'admin.workflows.requirements.error': 'Les exigences des transitions n’ont pas pu être chargées.',
	'admin.workflows.requirements.none': 'Aucun champ exigé : ce chemin se franchit sans rien renseigner.',
	'admin.workflows.requirements.noTransitions':
		'Aucune transition déclarée : déclarez un chemin pour lui donner des exigences.',
	'admin.workflows.requirements.noFields':
		'Aucun champ actif : déclarez un champ, ou restaurez-en un, pour pouvoir l’exiger.',
	'admin.workflows.requirements.origin.regle': 'exigé par la règle de l’étape d’arrivée',
	'admin.workflows.requirements.origin.transition': 'exigé par cette transition',
	'admin.workflows.requirements.origin.les-deux':
		'exigé par la règle de l’étape d’arrivée et par cette transition',
	'admin.workflows.requirements.origin.hint':
		'Une exigence venue d’une règle se modifie dans la grille de visibilité ci-dessus.',
	'admin.workflows.requirements.remove.aria': 'Ne plus exiger « {champ} » pour « {transition} »',
	'admin.workflows.requirements.remove.confirm':
		'Ne plus exiger « {champ} » pour « {transition} » ?',
	'admin.workflows.requirements.remove.confirm.body':
		'Le champ reste dans le formulaire. Il ne sera simplement plus obligatoire pour emprunter ce chemin.',
	'admin.workflows.requirements.remove.confirm.action': 'Ne plus exiger',
	'admin.workflows.requirements.action.add': 'Exiger un champ',
	'admin.workflows.requirements.add.aria': 'Exiger un champ pour « {transition} »',
	'admin.workflows.requirements.add.field': 'Champ à exiger',
	'admin.workflows.requirements.add.submit': 'Exiger ce champ',
	'admin.workflows.requirements.add.none':
		'Tous les champs actifs sont déjà exigés pour cette transition.',
	'admin.workflows.requirements.add.alreadyByRule':
		'Ce champ est déjà exigé par la règle de l’étape d’arrivée : l’exiger ici ne change rien tant que cette règle ne change pas.',
	'admin.workflows.requirements.void.one':
		'Un champ archivé est exigé par cette transition sans effet : un champ archivé ne figure dans aucun formulaire. L’exigence est conservée et redevient effective s’il est restauré.',
	'admin.workflows.requirements.void.many':
		'{nombre} champs archivés sont exigés par cette transition sans effet : un champ archivé ne figure dans aucun formulaire. Les exigences sont conservées et redeviennent effectives s’ils sont restaurés.',

	'admin.workflows.refus.exigence.deja-exige':
		'Ce champ est déjà exigé par cette transition : quelqu’un vient probablement de le déclarer.',
	'admin.workflows.refus.exigence.reference-absente':
		'Cette transition ou ce champ n’existe plus, ou n’appartient pas à ce workflow.',
	'admin.workflows.refus.exigence.workflow-different':
		'Ce champ et cette transition n’appartiennent pas au même workflow.',

	// --- La prévisualisation des effets — sixième tranche, docs/SPEC-workflow-engine.md §7 bis.13 ---
	'admin.workflows.effets.loading': 'Mesure des effets sur les affaires en cours…',
	// « Zéro se dit en toutes lettres » (§7 bis.13.4) : un bloc muet se lirait comme un chargement
	// qui n'a pas abouti.
	'admin.workflows.effets.aucun': 'Aucune affaire en cours n’est concernée.',
	'admin.workflows.effets.indisponible':
		'Les effets sur les affaires en cours n’ont pas pu être mesurés. Le geste reste possible.',
	'admin.workflows.effets.surPlace.one':
		'1 affaire est déjà à cette étape : sa fiche signalera le manque, sans la déplacer.',
	'admin.workflows.effets.surPlace.many':
		'{nombre} affaires sont déjà à cette étape : leur fiche signalera le manque, sans les déplacer.',
	'admin.workflows.effets.aLEntree.one':
		'1 affaire ne pourra plus entrer dans cette étape tant que ce champ sera vide.',
	'admin.workflows.effets.aLEntree.many':
		'{nombre} affaires ne pourront plus entrer dans cette étape tant que ce champ sera vide.',
	'admin.workflows.effets.transition.one':
		'1 affaire ne pourra plus emprunter ce chemin tant que ce champ sera vide.',
	'admin.workflows.effets.transition.many':
		'{nombre} affaires ne pourront plus emprunter ce chemin tant que ce champ sera vide.',
	'admin.workflows.effets.confirm.title': 'Exiger « {champ} » à l’étape « {etape} » ?',
	'admin.workflows.effets.confirm.body':
		'Le champ devra être renseigné pour qu’une affaire entre dans cette étape. Les affaires déjà arrivées n’en sont jamais chassées.',
	'admin.workflows.effets.confirm.action': 'Exiger ce champ',

	'live.workflows.requirement.added': 'Champ exigé',
	'live.workflows.requirement.removed': 'Champ plus exigé',

	'live.workflows.rule.set': 'Visibilité réglée',
	'live.workflows.rule.reset': 'Visibilité rendue au défaut',

	'live.workflows.field.declared': 'Champ déclaré',
	'live.workflows.field.updated': 'Champ modifié',
	'live.workflows.field.moved': 'Champ déplacé',
	'live.workflows.field.archived': 'Champ archivé',
	'live.workflows.field.restored': 'Champ restauré',

	// --- État de la messagerie — CRM-059, docs/SPEC-mail-subsystem.md §20.11 --------------
	'admin.settings.index.mail': 'État de la messagerie',
	'admin.settings.index.mail.body':
		'Dernière relève de chaque boîte entrante, dernier incident, file sortante en attente et en échec définitif.',

	'admin.mail.title': 'État de la messagerie',
	'admin.mail.aria': 'État des comptes de messagerie et de la file sortante',
	'admin.mail.noWorkspace.title': 'Aucun espace de travail accessible',
	'admin.mail.noWorkspace.body': "Sans espace de travail, il n'y a pas de messagerie à superviser.",
	'admin.mail.empty.title': 'Aucune boîte à superviser',
	'admin.mail.empty.body':
		"Aucun compte de messagerie entrante n'est visible avec ce compte.",
	'admin.mail.error.title': "L'état de la messagerie n'a pas pu être chargé",
	'admin.mail.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.mail.error.retry': 'Réessayer',

	'admin.mail.counters.queued': "En attente d'envoi",
	'admin.mail.counters.failed': 'Échecs définitifs',

	'admin.mail.table.aria': 'Comptes de messagerie entrante',
	'admin.mail.table.label': 'Boîte',
	'admin.mail.table.lastSync': 'Dernière relève réussie',
	'admin.mail.table.incident': 'Dernier incident',
	'admin.mail.table.never': 'Jamais relevée',

	// Dictionnaire fermé des six codes de `mail_inbound_accounts_erreur_code` (migration 0022) —
	// jamais le texte du serveur distant (docs/SPEC-mail-subsystem.md §13.7, §20.11.4).
	'admin.mail.incident.auth_failed': 'Authentification refusée',
	'admin.mail.incident.host_unreachable': 'Hôte injoignable',
	'admin.mail.incident.connection_refused': 'Connexion refusée',
	'admin.mail.incident.tls_failed': 'Échec TLS',
	'admin.mail.incident.timeout': 'Délai dépassé',
	'admin.mail.incident.protocol_error': 'Erreur de protocole',
	// @spec CRM-127 (docs/BACKLOG.md) T4 — « Tester la connexion » (docs/SPEC-mail-subsystem.md §23.5,
	//       docs/DESIGN_SYSTEM.md §5.93) : la commande, son vol, le verdict et les refus, partagés par les deux écrans.
	'admin.mail.incident.unknown': 'cause non reconnue',
	'admin.mailTest.command': 'Tester la connexion',
	'admin.mailTest.command.aria': 'Tester la connexion de {ligne}',
	'admin.mailTest.inFlight': 'Test en cours…',
	'admin.mailTest.success': 'Connexion réussie.',
	'admin.mailTest.failure': 'Échec : {incident}',
	'admin.mailTest.failure.unknown': 'Échec : cause non reconnue',
	'admin.mailTest.refusal.tooSoon': 'Un test vient d’avoir lieu sur cette ligne. Réessayez dans quelques secondes.',
	'admin.mailTest.refusal.notFound': 'Cette ligne n’est plus disponible pour vous.',
	'admin.mailTest.refusal.disabled': 'Cette ligne est désactivée : elle ne se teste pas.',
	'admin.mailTest.refusal.secretMissing': 'Aucun mot de passe n’est enregistré : configurez-le avant de tester.',
	'admin.mailTest.refusal.session': 'Votre session a expiré. Reconnectez-vous, puis réessayez.',
	'admin.mailTest.refusal.service': 'Le service de messagerie n’a pas répondu : rien n’a été testé.',

	// --- Configuration des comptes entrants — CRM-088, docs/SPEC-mail-subsystem.md §21 --------
	'admin.settings.index.mailAccounts': 'Comptes de messagerie entrante',
	'admin.settings.index.mailAccounts.body':
		"Serveur, port, sécurité, identifiant et mot de passe de chaque boîte relevée par le produit.",

	'admin.mailAccounts.title': 'Comptes de messagerie entrante',
	'admin.mailAccounts.aria': 'Configuration des comptes de messagerie entrante',
	'admin.mailAccounts.live.aria': 'Enregistrement des comptes de messagerie',
	'admin.mailAccounts.noWorkspace.title': 'Aucun espace de travail accessible',
	'admin.mailAccounts.noWorkspace.body':
		"Sans espace de travail, il n'y a aucune boîte à configurer.",
	'admin.mailAccounts.empty.title': 'Aucune boîte configurée',
	'admin.mailAccounts.empty.body':
		"Aucun compte de messagerie entrante n'est visible avec ce compte. Configurez-en un pour que le produit relève votre courrier.",
	'admin.mailAccounts.error.title': 'Les comptes de messagerie n’ont pas pu être chargés',
	'admin.mailAccounts.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.mailAccounts.error.retry': 'Réessayer',

	'admin.mailAccounts.open': 'Configurer une boîte',
	'admin.mailAccounts.configure': 'Configurer',
	'admin.mailAccounts.configure.aria': 'Configurer la boîte {boite}',
	'admin.mailAccounts.form.title': 'Configuration de la boîte',
	'admin.mailAccounts.save': 'Enregistrer',
	'admin.mailAccounts.saving': 'Enregistrement…',
	'admin.mailAccounts.saved': 'Boîte enregistrée.',
	'admin.mailAccounts.cancel': 'Annuler',

	'admin.mailAccounts.target.system': 'Boîte système de l’espace de travail',
	'admin.mailAccounts.target.mine': 'Ma boîte personnelle',

	'admin.mailAccounts.field.target': 'Boîte visée',
	'admin.mailAccounts.field.label': 'Libellé',
	'admin.mailAccounts.field.host': 'Serveur IMAP',
	'admin.mailAccounts.field.port': 'Port',
	'admin.mailAccounts.field.security': 'Sécurité',
	'admin.mailAccounts.field.username': 'Identifiant',
	'admin.mailAccounts.field.password': 'Mot de passe',
	'admin.mailAccounts.field.password.help':
		"Laissé vide, le mot de passe enregistré est conservé. Il n'est jamais affiché.",
	'admin.mailAccounts.field.password.help.new':
		"Obligatoire pour une boîte qui n'existe pas encore : sans lui, aucune connexion ne serait possible.",

	// Les quatre valeurs de `mail_inbound_accounts_statut` (migration 0022) — jamais le code brut
	// (docs/SPEC-mail-subsystem.md §21.3, docs/DESIGN_SYSTEM.md §5.34).
	// @spec CRM-127 T4 (docs/SPEC-mail-subsystem.md §23.5) : « En attente » se lisait comme une relève en suspens.
	'admin.mailAccounts.status.pending': 'Non testée',
	'admin.mailAccounts.status.ok': 'Connectée',
	'admin.mailAccounts.status.error': 'En erreur',
	'admin.mailAccounts.status.disabled': 'Désactivée',

	// Les trois modes de `mail_inbound_accounts_securite`, en toutes lettres (§1, §5.34).
	'admin.mailAccounts.security.ssl': 'SSL',
	'admin.mailAccounts.security.starttls': 'STARTTLS',
	'admin.mailAccounts.security.none': 'Aucune',

	// Dictionnaire fermé des refus — docs/SPEC-mail-subsystem.md §21.7. Aucun corps d'erreur du
	// serveur n'est affiché : il divulguerait `secret_id` (INC-193).
	'admin.mailAccounts.refusal.forbidden':
		"Vous ne pouvez pas configurer cette boîte : seule une administratrice ou un administrateur de l'espace de travail configure la boîte système et celle d'un collègue.",
	'admin.mailAccounts.refusal.session': 'Votre session a expiré. Reconnectez-vous, puis réessayez.',
	'admin.mailAccounts.refusal.passwordRequired':
		'Un mot de passe est exigé pour créer une boîte : sans lui, aucune connexion ne serait possible.',
	'admin.mailAccounts.refusal.label': 'Le libellé est obligatoire, et ne dépasse pas 200 caractères.',
	'admin.mailAccounts.refusal.host': 'Le serveur est obligatoire, et ne dépasse pas 253 caractères.',
	'admin.mailAccounts.refusal.port': 'Le port doit être un nombre entier compris entre 1 et 65535.',
	'admin.mailAccounts.refusal.security': "Le mode de sécurité n'est pas reconnu.",
	'admin.mailAccounts.refusal.username':
		"L'identifiant est obligatoire, et ne dépasse pas 320 caractères.",
	'admin.mailAccounts.refusal.owner':
		"Le propriétaire de cette boîte n'est pas membre de l'espace de travail.",
	'admin.mailAccounts.refusal.network':
		"L'enregistrement n'a pas abouti : le serveur n'a pas répondu.",
	// `CRM-136` T3 — l'historique et les dossiers relevés (docs/DESIGN_SYSTEM.md §5.99).
	'admin.mailAccounts.refusal.backfill': 'L’historique doit être un nombre entier de mois, de 0 à 120.',
	'admin.mailAccounts.refusal.noFolder': 'Choisissez au moins un dossier.',
	'admin.mailAccounts.field.backfill': 'Historique relevé, en mois',
	'admin.mailAccounts.field.backfill.help':
		'0 relève le courrier reçu depuis le branchement de la boîte, et rien d’avant. Un nombre de mois fait descendre l’historique par lots, du plus récent au plus ancien, au fil des relèves.',
	'admin.mailAccounts.folders': 'Dossiers relevés',
	'admin.mailAccounts.folders.aria': 'Dossiers relevés de {boite}',
	'admin.mailAccounts.folders.legend': 'Dossiers relevés de {boite}',
	'admin.mailAccounts.folders.reading': 'Lecture des dossiers…',
	'admin.mailAccounts.folders.retry': 'Réessayer',
	'admin.mailAccounts.folders.absent': 'absent de la boîte',
	'admin.mailAccounts.folders.absent.aria': '{dossier}, absent de la boîte',
	'admin.mailAccounts.folders.saved': 'Dossiers relevés enregistrés',
	'admin.mailAccounts.folders.opened': 'Choisissez les dossiers relevés de la nouvelle boîte',
	'admin.mailAccounts.refusal.unknown':
		"L'enregistrement a été refusé, et la cause n'est pas reconnue par le produit.",

	// --- Identités sortantes SMTP — CRM-089, docs/SPEC-mail-subsystem.md §22 -------------------
	'admin.settings.index.mailIdentities': 'Identités d’expédition',
	'admin.settings.index.mailIdentities.body':
		"Adresse d'expédition, nom affiché, serveur SMTP et mot de passe de chaque identité employée pour répondre.",

	'admin.mailIdentities.title': 'Identités d’expédition',
	'admin.mailIdentities.aria': 'Configuration des identités d’expédition SMTP',
	'admin.mailIdentities.live.aria': 'Enregistrement des identités d’expédition',
	'admin.mailIdentities.noWorkspace.title': 'Aucun espace de travail accessible',
	'admin.mailIdentities.noWorkspace.body':
		"Sans espace de travail, il n'y a aucune identité d'expédition à configurer.",
	'admin.mailIdentities.empty.title': 'Aucune identité d’expédition',
	'admin.mailIdentities.empty.body':
		"Aucune identité d'expédition n'est visible avec ce compte. Déclarez-en une pour pouvoir répondre depuis le produit.",
	'admin.mailIdentities.error.title': 'Les identités d’expédition n’ont pas pu être chargées',
	'admin.mailIdentities.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.mailIdentities.error.retry': 'Réessayer',

	'admin.mailIdentities.open': 'Déclarer une identité',
	'admin.mailIdentities.configure': 'Configurer',
	'admin.mailIdentities.configure.aria': 'Configurer l’identité {identite}',
	'admin.mailIdentities.form.title': 'Configuration de l’identité d’expédition',
	'admin.mailIdentities.save': 'Enregistrer',
	'admin.mailIdentities.saving': 'Enregistrement…',
	'admin.mailIdentities.saved': 'Identité enregistrée.',
	'admin.mailIdentities.cancel': 'Annuler',
	'admin.mailIdentities.default': 'Par défaut',

	// Les deux entrées de DÉCLARATION du sélecteur — une identité existante y est nommée par ses
	// données, libellé et adresse (docs/SPEC-mail-subsystem.md §22.5, docs/DESIGN_SYSTEM.md §5.35).
	'admin.mailIdentities.target.newMine': 'Nouvelle identité personnelle',
	'admin.mailIdentities.target.newSystem': 'Nouvelle identité de service',

	'admin.mailIdentities.field.target': 'Identité visée',
	'admin.mailIdentities.field.fromAddress': 'Adresse d’expédition',
	'admin.mailIdentities.field.fromAddress.help':
		"Changer cette adresse ne renomme pas cette identité : cela en déclare une seconde, et celle-ci demeure.",
	'admin.mailIdentities.field.fromName': 'Nom d’expéditeur',
	// La signature — CRM-063 tranche 3 (docs/SPEC-modeles-emails.md §10.6). L'aide dit ce que la
	// BASE fera, comme celle du mot de passe : elle explique, elle n'empêche pas.
	'admin.mailIdentities.field.signature': 'Signature',
	'admin.mailIdentities.field.signature.help':
		"Ajoutée à la fin de chaque message expédié depuis cette identité, après une ligne de séparation. Videz le champ pour la supprimer.",
	'admin.mailIdentities.badge.signature': 'Signature',
	'admin.mailIdentities.field.label': 'Libellé',
	'admin.mailIdentities.field.host': 'Serveur SMTP',
	'admin.mailIdentities.field.port': 'Port',
	'admin.mailIdentities.field.security': 'Sécurité',
	'admin.mailIdentities.field.username': 'Identifiant',
	'admin.mailIdentities.field.default.person': 'Identité par défaut de cette personne',
	'admin.mailIdentities.field.default.service': 'Identité par défaut des envois automatiques',
	'admin.mailIdentities.owner.service': 'Service',
	'admin.mailIdentities.owner.unknown': 'Propriétaire non lisible',
	'admin.mailIdentities.owner.aria': 'Propriétaire : {proprietaire}',
	'admin.mailIdentities.field.password': 'Mot de passe',
	'admin.mailIdentities.field.password.help':
		"Laissé vide, le mot de passe enregistré est conservé. Il n'est jamais affiché.",
	'admin.mailIdentities.field.password.help.new':
		"Obligatoire pour une identité qui n'existe pas encore : sans lui, aucune expédition ne serait possible.",

	// Les quatre valeurs de `mail_outbound_identities_statut` (migration 0023) — jamais le code
	// brut (docs/SPEC-mail-subsystem.md §22.3, docs/DESIGN_SYSTEM.md §5.35).
	// @spec CRM-127 T4 (docs/SPEC-mail-subsystem.md §23.5) : « En attente » se lisait comme une relève en suspens.
	'admin.mailIdentities.status.pending': 'Non testée',
	'admin.mailIdentities.status.ok': 'Connectée',
	'admin.mailIdentities.status.error': 'En erreur',
	'admin.mailIdentities.status.disabled': 'Désactivée',

	// Les trois modes de `mail_outbound_identities_securite`, en toutes lettres (§1, §5.35).
	'admin.mailIdentities.security.ssl': 'SSL',
	'admin.mailIdentities.security.starttls': 'STARTTLS',
	'admin.mailIdentities.security.none': 'Aucune',

	// Dictionnaire fermé des refus — docs/SPEC-mail-subsystem.md §22.8. Aucun corps d'erreur du
	// serveur n'est affiché : il divulguerait `secret_id` (INC-193).
	'admin.mailIdentities.refusal.forbidden':
		"Vous ne pouvez pas configurer cette identité : seule une administratrice ou un administrateur de l'espace de travail configure l'identité de service et celle d'un collègue.",
	'admin.mailIdentities.refusal.session':
		'Votre session a expiré. Reconnectez-vous, puis réessayez.',
	'admin.mailIdentities.refusal.passwordRequired':
		"Un mot de passe est exigé pour déclarer une identité : sans lui, aucune expédition ne serait possible.",
	// LA BORNE EST 120, ET NON 200 : `mail_outbound_identities_label_borne` est une contrainte
	// DISTINCTE de celle des comptes entrants, relue en base (§22.5).
	'admin.mailIdentities.refusal.label':
		'Le libellé est obligatoire, et ne dépasse pas 120 caractères.',
	'admin.mailIdentities.refusal.host':
		'Le serveur est obligatoire, et ne dépasse pas 253 caractères.',
	'admin.mailIdentities.refusal.port':
		'Le port doit être un nombre entier compris entre 1 et 65535.',
	'admin.mailIdentities.refusal.security': "Le mode de sécurité n'est pas reconnu.",
	'admin.mailIdentities.refusal.username':
		"L'identifiant est obligatoire, et ne dépasse pas 320 caractères.",
	// `CRM-136` T3 — le quota journalier (docs/DESIGN_SYSTEM.md §5.99).
	'admin.mailIdentities.refusal.quota': 'Le plafond doit être un nombre entier, de 0 à 100 000.',
	'admin.mailIdentities.field.quota': 'Envois par jour, au plus',
	'admin.mailIdentities.field.quota.help': 'Vide : aucun plafond. 0 : aucun envoi depuis cette adresse. Un nombre : le plafond d’envois par jour.',
	'admin.mailIdentities.refusal.fromAddress':
		"L'adresse d'expédition doit être une adresse électronique, de la forme nom@domaine.test.",
	'admin.mailIdentities.refusal.owner':
		"Le propriétaire de cette identité n'est pas membre de l'espace de travail.",
	'admin.mailIdentities.refusal.network':
		"L'enregistrement n'a pas abouti : le serveur n'a pas répondu.",
	'admin.mailIdentities.refusal.unknown':
		"L'enregistrement a été refusé, et la cause n'est pas reconnue par le produit.",

	// --- Corbeille — CRM-077, docs/SPEC-corbeille.md §4 ---------------------------------------
	'admin.settings.index.trash': 'Corbeille',
	'admin.settings.index.trash.body':
		'Tracks, channels et affaires retirés : qui les a retirés, quand, ce qu\'ils retiennent, et leur restauration.',

	'admin.trash.title': 'Corbeille',
	'admin.trash.aria': 'Objets mis à la corbeille',
	'admin.trash.noWorkspace.title': 'Aucun espace de travail accessible',
	'admin.trash.noWorkspace.body': "Sans espace de travail, il n'y a pas de corbeille à consulter.",

	'admin.trash.empty.title': 'La corbeille est vide',
	'admin.trash.empty.body':
		"Aucun track, channel ni affaire n'est actuellement retiré. Les objets mis à la corbeille apparaissent ici jusqu'à leur restauration ou leur effacement.",

	// La règle de rétention et la corbeille personnelle — CRM-077, docs/SPEC-corbeille.md §8.5. Le nombre de
	// jours est LU EN BASE (`trash_retention_days()`), jamais écrit ici.
	'admin.trash.rule':
		"Un objet reste {jours} jours dans la corbeille, puis il est effacé définitivement, avec ce qu'il contient.",
	'admin.trash.personal': 'Vous voyez ce que vous avez mis à la corbeille.',

	'admin.trash.error.title': "La corbeille n'a pas pu être chargée",
	'admin.trash.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.trash.error.retry': 'Réessayer',

	'admin.trash.table.aria': 'Objets retirés, du plus récemment retiré au plus ancien',
	'admin.trash.table.type': 'Type',
	'admin.trash.table.name': 'Nom',
	'admin.trash.table.by': 'Retiré par',
	'admin.trash.table.at': 'Retiré le',
	'admin.trash.table.purge': 'Effacement',
	'admin.trash.table.holds': 'Retient avec lui',
	'admin.trash.table.action': 'Action',

	// Le type est un MOT, jamais une icône seule (docs/DESIGN_SYSTEM.md §5.16).
	'admin.trash.type.track': 'Track',
	'admin.trash.type.channel': 'Channel',
	'admin.trash.type.card': 'Affaire',

	// L'auteur non enregistré est un FAIT à nommer, pas une cellule vide (§4.3).
	'admin.trash.author.unknown': 'Auteur inconnu',
	// Une rétention qui n'a pas pu être lue ne fait jamais deviner une date (docs/DESIGN_SYSTEM.md §5.16).
	'admin.trash.purge.unknown': 'Inconnue',

	// Les trois états de la colonne d'énumération ne se confondent pas (docs/DESIGN_SYSTEM.md §5.16).
	'admin.trash.holds.loading': 'En cours de mesure',
	'admin.trash.holds.failed': "N'a pas pu être mesuré",
	'admin.trash.holds.none': 'Rien de plus',
	// Singulier et pluriel sont DEUX CLÉS, jamais une phrase concaténée (CLAUDE.md §23).
	'admin.trash.holds.channels.one': '{compte} channel',
	'admin.trash.holds.channels.many': '{compte} channels',
	'admin.trash.holds.cards.one': '{compte} affaire',
	'admin.trash.holds.cards.many': '{compte} affaires',

	'admin.trash.restore': 'Restaurer',
	'admin.trash.restore.aria': 'Restaurer {nom}',
	'admin.trash.restore.running': 'Restauration en cours',
	'admin.trash.restored': '{nom} a été restauré et ne figure plus dans la corbeille.',

	// Les refus, un texte par geste attendu (§4.5).
	'admin.trash.refus.parent': 'Son parent est lui-même en corbeille : restaurez-le d\'abord.',
	'admin.trash.refus.forbidden': "Votre compte n'a pas le droit de restaurer cet objet.",
	'admin.trash.refus.sansEffet':
		"Rien n'a été restauré : cet objet n'est plus modifiable avec votre compte.",
	'admin.trash.refus.network': "La requête n'a pas abouti. Réessayer relance la restauration.",
	'admin.trash.refus.unknown': "La restauration a été refusée, sans raison exploitable.",

	// Les dépenses qui bloquent l'effacement d'un track — CRM-077 onzième tranche, docs/SPEC-corbeille.md §9.3,
	// docs/DESIGN_SYSTEM.md §5.16. Les guillemets portent des espaces insécables (§5.51).
	'admin.trash.blocked': 'Bloqué',
	'admin.trash.blocked.one': "Effacement bloqué : 1 dépense d'une autre affaire est imputée à ses budgets",
	'admin.trash.blocked.many': "Effacement bloqué : {compte} dépenses d'autres affaires sont imputées à ses budgets",
	'admin.trash.reassign.command': 'Réaffecter les dépenses',
	'admin.trash.reassign.command.aria': 'Réaffecter les dépenses de {nom}',
	'admin.trash.reassign.title': 'Dépenses à réaffecter — {track}',
	'admin.trash.reassign.why':
		"Ces dépenses d'autres affaires sont imputées à un budget de ce track. Réaffectez-les pour qu'il puisse être effacé.",
	'admin.trash.reassign.loading': 'Lecture des dépenses…',
	'admin.trash.reassign.error': "Les dépenses n'ont pas pu être lues.",
	'admin.trash.reassign.budgetsError': "Les budgets cibles n'ont pas pu être lus.",
	'admin.trash.reassign.current': 'Budget actuel : {budget}',
	'admin.trash.reassign.closed': 'Ce budget est clôturé : rouvrez-le pour réaffecter cette dépense.',
	'admin.trash.reassign.occurrenceClosed': 'Cette occurrence est clôturée : rouvrez-la pour réaffecter cette dépense.',
	'admin.trash.reassign.reopenBudget': 'Rouvrir le budget',
	'admin.trash.reassign.reopenOccurrence': "Rouvrir l'occurrence",
	'admin.trash.reassign.reopened': 'Rouvert : vous pouvez réaffecter cette dépense.',
	'admin.trash.reassign.reopen.sansEffet': "Rien n'a été rouvert : ce budget n'est plus modifiable avec votre compte.",
	'admin.trash.reassign.reopen.refus': 'La réouverture a été refusée.',
	'admin.trash.reassign.target': 'Budget cible',
	'admin.trash.reassign.target.empty': 'Choisir un budget',
	'admin.trash.reassign.target.option': '{track} — {budget}',
	'admin.trash.reassign.occurrence': 'Occurrence',
	'admin.trash.reassign.occurrence.empty': 'Choisir une occurrence',
	'admin.trash.reassign.submit': 'Réaffecter',
	'admin.trash.reassign.running': 'Réaffectation…',
	'admin.trash.reassign.done': 'Dépense réaffectée au budget « {budget} ».',
	'admin.trash.reassign.noTarget': "Aucun budget ouvert en {devise} hors de ce track : créez-en un dans l'arborescence.",
	'admin.trash.reassign.close': 'Fermer',
	'admin.trash.reassign.unblocked': "Plus aucune dépense ne bloque l'effacement de « {nom} » : il sera effacé à sa date.",
	'admin.trash.reassign.refus.reserve': 'Ce geste est réservé aux administrateurs de l’espace.',
	'admin.trash.reassign.refus.introuvable': "Cette dépense ou ce budget n'existe plus.",
	'admin.trash.reassign.refus.nonBloquante': "Cette dépense ne bloque plus l'effacement : rechargez la corbeille.",
	'admin.trash.reassign.refus.memeTrack': 'Choisissez un budget d’un autre track.',
	'admin.trash.reassign.refus.trackEnCorbeille': 'Ce budget appartient à un track en corbeille : choisissez-en un autre.',
	'admin.trash.reassign.refus.devise': 'Choisissez un budget de la même devise : les montants ne se convertissent pas.',
	'admin.trash.reassign.refus.regle':
		"Ce budget ou cette occurrence n'accepte pas la dépense : il est clôturé, ou l'occurrence manque.",
	'admin.trash.reassign.refus.reseau': "La requête n'a pas abouti. Réessayez.",
	'admin.trash.reassign.refus.inconnu': 'La réaffectation a été refusée, sans raison exploitable.',

	// --- Catalogue de nœuds — CRM-030, docs/SPEC-workflow-engine.md §2 bis ---------------------
	'admin.settings.index.catalog': 'Catalogue de nœuds',
	'admin.settings.index.catalog.body':
		"Les états qu'une affaire peut occuper dans cet espace de travail : leur nom, leur type, leur couleur et leurs valeurs par défaut.",

	'admin.catalog.title': 'Catalogue de nœuds',
	'admin.catalog.aria': 'Catalogue de nœuds du workspace',
	'admin.catalog.intro':
		"Un nœud est un état qu'une affaire peut occuper. Les workflows en composent leurs étapes ; sa clé est ce sur quoi l'analytique s'appuie, et elle ne se modifie pas.",
	'admin.catalog.noWorkspace.title': 'Aucun espace de travail accessible',
	'admin.catalog.noWorkspace.body': "Sans espace de travail, il n'y a pas de catalogue à administrer.",

	'admin.catalog.empty.title': 'Aucun nœud dans ce catalogue',
	'admin.catalog.empty.body':
		"Aucun workflow ne peut être composé tant qu'aucun état n'est déclaré. Créez le premier nœud pour commencer.",

	'admin.catalog.error.title': "Le catalogue n'a pas pu être chargé",
	'admin.catalog.error.body': "La requête n'a pas abouti. Réessayer relance le chargement.",
	'admin.catalog.error.retry': 'Réessayer',

	// Le type est un MOT, jamais une teinte (docs/DESIGN_SYSTEM.md §5.18).
	'admin.catalog.kind.open': 'Ouvert',
	'admin.catalog.kind.won': 'Gagné',
	'admin.catalog.kind.lost': 'Perdu',

	'admin.catalog.color.brand': 'Bleu',
	'admin.catalog.color.success': 'Vert',
	'admin.catalog.color.accent': 'Jaune',
	'admin.catalog.color.danger': 'Rouge',
	'admin.catalog.color.neutral': 'Neutre',

	// La valeur et son unité dans un seul texte traduit, jamais concaténées (CLAUDE.md §23).
	'admin.catalog.probability.value': '{valeur} %',
	'admin.catalog.stale.value': '{valeur} j',
	'admin.catalog.archived': 'Archivé',

	'admin.catalog.create': 'Nouveau nœud',
	'admin.catalog.edit': 'Modifier',
	'admin.catalog.edit.aria': 'Modifier le nœud {nom}',
	'admin.catalog.archive': 'Archiver',
	'admin.catalog.archive.aria': 'Archiver le nœud {nom}',
	'admin.catalog.archive.confirm':
		'Archiver « {nom} » ? Il ne sera plus proposé aux workflows, et vous pourrez le rétablir ici.',
	'admin.catalog.archive.confirmAction': 'Archiver ce nœud',
	'admin.catalog.unarchive': 'Rétablir',
	'admin.catalog.unarchive.aria': 'Rétablir le nœud {nom}',
	// Les commandes d'ordre du §2 ter : icône seule, nom accessible ici (docs/DESIGN_SYSTEM.md
	// §5.18). Les DEUX causes d'indisponibilité réemploient `admin.move.*`, déjà écrites pour
	// l'arborescence : ce sont les mêmes phrases pour la même arithmétique.
	'admin.catalog.moveUp.aria': 'Monter le nœud {nom}',
	'admin.catalog.moveDown.aria': 'Descendre le nœud {nom}',
	'admin.catalog.save': 'Enregistrer',
	'admin.catalog.cancel': 'Annuler',

	'admin.catalog.form.createTitle': 'Nouveau nœud',
	'admin.catalog.form.editTitle': 'Modifier le nœud',
	'admin.catalog.field.label': 'Libellé',
	'admin.catalog.field.key': 'Clé',
	'admin.catalog.field.keyFixed':
		'Clé : {cle}. Elle ne se modifie pas : archivez ce nœud et créez-en un autre.',
	'admin.catalog.field.kind': 'Type',
	'admin.catalog.field.color': 'Couleur',
	'admin.catalog.field.probability': 'Probabilité par défaut',
	'admin.catalog.field.stale': 'Seuil de relance',
	'admin.catalog.field.description': 'Description',
	'admin.catalog.field.descriptionHelp':
		'Elle s’affiche au survol de l’étape, sur le board et sur la fiche ; une étape peut la remplacer.',
	'admin.catalog.field.optional':
		"Probabilité et seuil de relance sont facultatifs. Laissés vides, le nœud ne se prononce pas — ce qui n'est pas la même chose que zéro.",

	'admin.catalog.created': 'Le nœud {nom} a été créé.',
	'admin.catalog.updated': 'Le nœud {nom} a été modifié.',
	'admin.catalog.archived.done': 'Le nœud {nom} a été archivé.',
	'admin.catalog.unarchived': 'Le nœud {nom} a été rétabli.',
	'admin.catalog.moved': 'Le nœud {nom} a été déplacé.',

	// Les refus mesurés du §2 bis.5. Le nœud occupé porte SON NOMBRE, et un compte absent ne
	// devient jamais zéro : deux clés, jamais une phrase concaténée (CLAUDE.md §23).
	'admin.catalog.refus.occupied.one':
		"{compte} affaire en cours se trouve encore sur ce nœud : déplacez-la avant de l'archiver.",
	'admin.catalog.refus.occupied.many':
		"{compte} affaires en cours se trouvent encore sur ce nœud : déplacez-les avant de l'archiver.",
	'admin.catalog.refus.occupied.unknown':
		"Des affaires en cours se trouvent encore sur ce nœud : déplacez-les avant de l'archiver.",
	'admin.catalog.refus.forbidden': "Votre compte n'a pas le droit de modifier le catalogue.",
	'admin.catalog.refus.keyTaken': 'Cette clé est déjà employée dans cet espace de travail.',
	'admin.catalog.refus.shape':
		'Une valeur saisie a été refusée : la clé doit être en minuscules, chiffres et tirets, la probabilité de 0 à 100 et le seuil strictement positif.',
	'admin.catalog.refus.missing': "L'espace de travail visé n'existe plus.",
	'admin.catalog.refus.sansEffet':
		"Rien n'a été modifié : ce nœud n'est pas modifiable avec votre compte.",
	'admin.catalog.refus.network': "La requête n'a pas abouti. Réessayer relance l'enregistrement.",
	'admin.catalog.refus.unknown': "L'écriture a été refusée, sans raison exploitable.",

	// --- Versions d'un workflow — CRM-078, docs/SPEC-workflow-engine.md §7 ter.14 ---------
	'admin.workflows.versions.title': 'Versions',
	'admin.workflows.versions.aria': 'Versions de {workflow}',
	'admin.workflows.versions.intro':
		'Une version photographie la composition du workflow à une date. Elle ne se modifie pas et ne se supprime pas.',
	'admin.workflows.versions.loading': 'Chargement des versions',
	'admin.workflows.versions.error': "Les versions de ce workflow n'ont pas pu être chargées.",
	'admin.workflows.versions.empty': "Ce workflow n'a encore aucune version publiée.",
	'admin.workflows.versions.column.number': 'Version',
	'admin.workflows.versions.column.published': 'Publiée le',
	'admin.workflows.versions.column.author': 'Par',
	'admin.workflows.versions.column.note': 'Note',
	'admin.workflows.versions.column.fingerprint': 'Empreinte',
	'admin.workflows.versions.number': 'Version {numero}',
	'admin.workflows.versions.author.unknown': 'Auteur inconnu',

	'admin.workflows.versions.publish.title': 'Publier la composition actuelle',
	'admin.workflows.versions.publish.note': 'Note (facultative)',
	'admin.workflows.versions.publish.note.hint':
		'Elle aide à retrouver une version ; elle ne change rien à la composition conservée.',
	'admin.workflows.versions.publish.action': 'Publier une version',

	'admin.workflows.versions.compare.title': 'Comparer deux versions',
	'admin.workflows.versions.compare.hint':
		'La comparaison dit ce que la cible ajoute, retire ou modifie par rapport à la base.',
	'admin.workflows.versions.compare.base': 'Version de base',
	'admin.workflows.versions.compare.target': 'Version cible',
	'admin.workflows.versions.compare.action': 'Comparer',
	'admin.workflows.versions.compare.running': 'Comparaison en cours',
	'admin.workflows.versions.compare.identical':
		'Les deux versions portent la même composition : rien ne les distingue.',
	'admin.workflows.versions.compare.summary':
		'{ajouts} ajout(s), {retraits} retrait(s), {modifications} modification(s).',
	'admin.workflows.versions.compare.empty': "Rien n'a changé de ce côté.",
	'admin.workflows.versions.collection.workflow': 'Workflow',
	'admin.workflows.versions.collection.steps': 'Étapes',
	'admin.workflows.versions.collection.transitions': 'Transitions',
	'admin.workflows.versions.collection.fields': 'Champs de formulaire',
	'admin.workflows.versions.collection.rules': 'Règles de visibilité',
	'admin.workflows.versions.collection.required_fields': 'Champs exigés par une transition',
	// `CRM-112` T3.b — exiger un champ commun dans l'éditeur (docs/DESIGN_SYSTEM.md §5.87).
	'admin.workflows.requirements.common.pill': 'Champ de l’affaire',
	'admin.workflows.requirements.group.workflow': 'Champs du workflow',
	'admin.workflows.requirements.group.common': 'Champs de l’affaire',
	// `CRM-112` T2.c.2 — docs/DESIGN_SYSTEM.md §5.87.
	'admin.workflows.versions.collection.required_common_fields': 'Champs de l’affaire exigés par une transition',
	'admin.workflows.versions.change.ajout': 'Ajouté',
	'admin.workflows.versions.change.retrait': 'Retiré',
	'admin.workflows.versions.change.modification': 'Modifié',
	'admin.workflows.versions.renamed': '{avant} → {apres}',
	'admin.workflows.versions.attribute': '{attribut} : {avant} → {apres}',
	'admin.workflows.versions.value.none': 'aucune valeur',

	'admin.workflows.versions.plan.title': 'Prévoir une restauration',
	'admin.workflows.versions.plan.hint':
		'Le plan dit, affaire par affaire, où chacune atterrirait si cette version était restaurée.',
	'admin.workflows.versions.plan.version': 'Version à restaurer',
	'admin.workflows.versions.plan.action': 'Calculer le plan',
	'admin.workflows.versions.plan.running': 'Calcul du plan en cours',
	'admin.workflows.versions.plan.summary':
		'{total} affaire(s) : {inchangees} inchangée(s), {remappees} remappée(s), {nonResolues} sans instruction.',
	'admin.workflows.versions.plan.ready': 'Plus aucune affaire n’attend une décision.',
	'admin.workflows.versions.plan.notReady':
		'Des affaires attendent une instruction : la restauration sera refusée tant qu’il en reste.',
	'admin.workflows.versions.plan.removed': 'Étapes retirées par cette restauration',
	'admin.workflows.versions.plan.restored': 'Étapes rétablies par cette restauration',
	'admin.workflows.versions.plan.restored.hint':
		'Une étape rétablie revient vide : aucune affaire n’y est versée d’office.',
	'admin.workflows.versions.plan.step.cards': '{total} affaire(s), dont {bloquees} sans instruction',
	'admin.workflows.versions.plan.step.target': 'Destination des affaires de {etape}',
	'admin.workflows.versions.plan.step.none': 'Aucune instruction',
	'admin.workflows.versions.plan.cards': 'Affaires concernées',
	'admin.workflows.versions.plan.cards.truncated': '{rendues} affaire(s) listées sur {total}.',
	'admin.workflows.versions.plan.cards.all': '{total} affaire(s) listées.',
	'admin.workflows.versions.plan.column.card': 'Affaire',
	'admin.workflows.versions.plan.column.state': 'État',
	'admin.workflows.versions.plan.column.resolution': 'Issue',
	'admin.workflows.versions.plan.state.active': 'Active',
	'admin.workflows.versions.plan.state.archived': 'Archivée',
	'admin.workflows.versions.plan.state.deleted': 'En corbeille',
	'admin.workflows.versions.plan.resolution.unchanged': 'Inchangée',
	'admin.workflows.versions.plan.resolution.remapped': 'Remappée',
	'admin.workflows.versions.plan.resolution.unresolved': 'Sans instruction',

	'admin.workflows.versions.restore.action': 'Restaurer cette version',
	'admin.workflows.versions.restore.confirm':
		'Restaurer la version {numero} de ce workflow ?',
	'admin.workflows.versions.restore.confirm.body':
		'La composition actuelle est d’abord publiée comme point de retour, puis remplacée. Les affaires sont déplacées selon le plan ci-dessus.',
	'admin.workflows.versions.restore.confirm.action': 'Restaurer',
	'admin.workflows.versions.restore.running': 'Restauration en cours',
	'admin.workflows.versions.restore.done': 'Version {numero} restaurée.',
	'admin.workflows.versions.restore.rollback.published':
		'Point de retour publié : version {numero}.',
	'admin.workflows.versions.restore.rollback.existing':
		'Point de retour : la version {numero}, qui jouait déjà ce rôle.',
	'admin.workflows.versions.restore.counters':
		'{affaires} affaire(s) déplacée(s) ; étapes créées {creees}, supprimées {supprimees}, modifiées {majes} ; champs créés {champsCrees}, désarchivés {desarchives}, archivés {archives}, modifiés {champsMajes}.',
	'admin.workflows.versions.restore.matches': 'La composition obtenue est celle de la version.',
	'admin.workflows.versions.restore.differs':
		'La composition obtenue diffère de la version : le nom, la portée et les champs archivés ne sont pas restaurés.',

	// Les refus, dictionnaire fermé (§7 ter.14.7) — jamais le message brut de la base.
	'admin.workflows.versions.refus.composition-inchangee':
		"La composition n'a pas changé depuis la dernière version : il n'y a rien à publier.",
	'admin.workflows.versions.refus.workflow-archive':
		'Ce workflow est archivé : il ne peut être ni publié ni restauré.',
	'admin.workflows.versions.refus.introuvable':
		"L'objet visé n'est plus lisible avec votre compte. Rechargez l'écran.",
	'admin.workflows.versions.refus.administrateurs':
		'Ce geste est réservé aux administrateurs de cet espace de travail.',
	'admin.workflows.versions.refus.workflows-differents':
		"Ces deux versions n'appartiennent pas au même workflow.",
	'admin.workflows.versions.refus.plan-non-applicable':
		'Des affaires attendent encore une instruction : la restauration a été refusée.',
	'admin.workflows.versions.refus.structure-modifiee':
		'La structure a changé depuis le plan. Recalculez-le avant de restaurer.',
	'admin.workflows.versions.refus.remappage-refuse':
		"L'instruction de remappage a été refusée : la destination choisie n'est pas admise.",
	'admin.workflows.versions.refus.limite-invalide':
		'La borne demandée pour la liste des affaires est hors des valeurs admises.',
	'admin.workflows.versions.refus.generique':
		'Le geste a été refusé, sans raison exploitable par cet écran.',

	// --- CRM-079, guide de démarrage (docs/SPEC-onboarding.md) -----------------------------------
	//
	// Les libellés d'étape non accomplie disent ce que L'APPELANT VOIT, jamais ce qui existe : le
	// comptage est borné par les droits fins, et le `viewer` seedé compte 5 channels là où la base
	// en porte 6 (§3.1 de la spécification). Écrire « aucun channel n'existe » serait faux.
	'admin.settings.index.onboarding': 'Guide de démarrage',
	'admin.settings.index.onboarding.body':
		'Les huit étapes du premier lancement, et où chacune se fait. Consultable à tout moment.',

	'onboarding.title': 'Guide de démarrage',
	'onboarding.intro':
		'Huit étapes pour rendre le CRM utilisable. Chacune renvoie vers l’écran qui la réalise, et son état est mesuré à chaque affichage.',
	'onboarding.progress': '{faites} étape(s) sur {total}',
	'onboarding.progress.loading': 'Mesure des étapes en cours',
	'onboarding.hide': 'Masquer le guide',
	'onboarding.hide.help':
		'Le guide disparaît de l’accueil pour cette session. Il reste accessible depuis les réglages.',
	'onboarding.reopen': 'Rouvrir le guide de démarrage',

	'onboarding.step.loading': 'Mesure de l’étape en cours',
	'onboarding.step.done': 'Fait',
	'onboarding.step.todo': 'À faire',
	'onboarding.step.unmeasured': 'Cette étape n’a pas pu être vérifiée',

	'onboarding.step.espace.title': 'Rejoindre un espace de travail',
	'onboarding.step.espace.body':
		'Un espace de travail contient vos tracks, vos channels et vos affaires. Sans lui, rien n’est lisible.',
	'onboarding.step.espace.vide': 'Vous n’appartenez à aucun espace de travail visible.',
	'onboarding.step.track.title': 'Créer un premier track',
	'onboarding.step.track.body':
		'Un track regroupe des activités proches — un métier, un marché, une équipe.',
	'onboarding.step.track.vide': 'Vous n’en voyez aucun pour le moment.',
	'onboarding.step.track.action': 'Ouvrir l’administration de l’arborescence',
	'onboarding.step.workflow.title': 'Préparer un premier workflow',
	'onboarding.step.workflow.body':
		'Un workflow décrit les étapes d’une affaire, de la prospection à la signature. Chaque channel en suit un : il faut donc un workflow avant le premier channel.',
	'onboarding.step.workflow.vide': 'Vous n’en voyez aucun pour le moment.',
	'onboarding.step.workflow.action': 'Ouvrir l’éditeur de workflows',
	'onboarding.step.workflow.create': 'Créer le workflow de départ',
	'onboarding.step.workflow.create.encours': 'Création…',
	'onboarding.step.workflow.create.aide':
		'Le cycle commercial type — Prospection, Relance, Négociation, Signature, Réalisation, Livré, Perdu —, que vous pourrez modifier ensuite dans l’éditeur.',
	'onboarding.step.workflow.create.ok': 'Workflow de départ créé',
	'onboarding.step.workflow.create.refus.reserve':
		'Seul un administrateur de l’espace peut créer le workflow de départ.',
	'onboarding.step.workflow.create.existant':
		'Cet espace a déjà un workflow : ouvrez l’éditeur pour le composer.',
	'onboarding.step.workflow.create.refus.noeud-archive':
		'Le nœud « {cle} » est archivé dans le catalogue : restaurez-le, ou composez votre workflow depuis l’éditeur.',
	'onboarding.step.workflow.create.refus.panne': 'Le workflow de départ n’a pas pu être créé. Réessayez.',
	'onboarding.flottant.titre': 'Démarrage',
	'onboarding.flottant.pastille': 'Démarrage · {faites} sur {total}',
	'onboarding.flottant.pastille.courte': '{faites}/{total}',
	'onboarding.flottant.reduire': 'Réduire',
	'onboarding.flottant.masquer': 'Masquer pour la session',
	'onboarding.step.channel.title': 'Ouvrir un channel dans ce track',
	'onboarding.step.channel.body':
		'Un channel porte un workflow et ses étapes. C’est lui qui donne son board à vos affaires.',
	'onboarding.step.channel.vide': 'Vous n’en voyez aucun pour le moment.',
	'onboarding.step.channel.action': 'Créer un channel',
	'onboarding.step.affaire.title': 'Créer une première affaire',
	'onboarding.step.affaire.body':
		'Une affaire avance d’étape en étape sur le board de son channel, et rassemble ses messages et ses commentaires.',
	'onboarding.step.affaire.vide': 'Vous n’en voyez aucune pour le moment.',
	'onboarding.step.affaire.action': 'Choisir un channel où créer l’affaire',
	// `CRM-095` (docs/SPEC-onboarding.md §10.7) : dès qu'un channel existe, l'étape mène à son board, où
	// vit « Nouvelle affaire » — l'impasse relevée (INC-256) tenait à l'absence de ce chemin.
	'onboarding.step.affaire.action.board': 'Ouvrir le board et créer l’affaire',
	// @spec CRM-157 (docs/BACKLOG.md) T3, docs/SPEC-onboarding.md §11.2 — la messagerie en trois étapes. Textes nouveaux :
	//       les guillemets encadrent leur contenu d'espaces insécables (§5.51).
	'onboarding.step.boiteSysteme.title': 'Raccorder la boîte de réception de l’espace',
	'onboarding.step.boiteSysteme.body':
		'La boîte système reçoit les réponses à vos affaires. Saisissez-la, puis «\u00a0Tester la connexion\u00a0».',
	'onboarding.step.boiteSysteme.vide': 'Aucune boîte système testée avec succès pour cet espace.',
	'onboarding.step.boiteSysteme.action': 'Ouvrir les comptes entrants',
	'onboarding.step.domaine.title': 'Régler le domaine des adresses d’affaire',
	'onboarding.step.domaine.body':
		'Chaque affaire reçoit une adresse faite du préfixe de l’espace, de huit caractères et du domaine. Chez l’hébergeur du domaine, créez l’alias qui remet ces adresses à la boîte système, puis réglez le domaine et le préfixe de l’espace. Sans domaine, aucun mail ne part.',
	'onboarding.step.domaine.exemple': 'c-3p55qdgw@votre-domaine.fr',
	'onboarding.step.domaine.vide': 'Cet espace n’a pas encore de domaine.',
	'onboarding.step.domaine.action': 'Régler le domaine de l’espace',
	'onboarding.step.domaine.qui': 'Un super-administrateur le règle dans Plateforme ▸ Espaces.',
	'onboarding.step.identite.title': 'Déclarer votre adresse d’expédition',
	'onboarding.step.identite.body':
		'Votre adresse d’expédition envoie vos mails : déclarez son serveur d’envoi, puis «\u00a0Tester la connexion\u00a0».',
	'onboarding.step.identite.vide':
		'Vous n’avez pas encore d’adresse d’expédition testée avec succès dans cet espace.',
	'onboarding.step.identite.action': 'Ouvrir les identités d’envoi',

	'live.workflows.version.published': 'Version publiée',
	'live.workflows.version.compared': 'Comparaison rendue',
	'live.workflows.version.planned': 'Plan rendu',
	'live.workflows.version.restored': 'Version restaurée',

	// -------------------------------------------------------------------------------------------
	// Histogramme prévisionnel / réel — `CRM-086`, docs/SPEC-costs.md §4.2 et §4.4,
	// docs/DESIGN_SYSTEM.md §5.30. Ces clés sont partagées par les TROIS écrans de coûts : elles ne
	// nomment donc jamais « le track » ni « le budget », que seul l'appelant connaît — c'est
	// `legendeColonne` qui porte cette nuance, en propriété du composant.
	// -------------------------------------------------------------------------------------------
	'costs.chart.region': 'Histogramme des coûts en {devise}',
	// La légende NOMME les trois séries : le §5.30 pose que la couleur ne porte jamais seule
	// l'information, et « dépassement » est bien une série au même titre que les deux autres —
	// c'est la même barre du réel, dans un état que le seul rouge ne dirait pas à qui ne le voit pas.
	'costs.chart.legend.planned': 'Prévisionnel',
	'costs.chart.legend.actual': 'Réel',
	'costs.chart.legend.over': 'Réel dépassant le prévisionnel',
	// État vide du §4.7 : « deux barres nulles sans texte se lisent comme un défaut d'affichage ».
	'costs.chart.empty': 'Aucune dépense rattachée.',
	'costs.chart.table.caption':
		'Équivalent textuel de l’histogramme des coûts en {devise} : prévisionnel, réel et lignes en attente de leur coût réel.',
	'costs.chart.table.pending': 'Sans réel',
	'costs.chart.table.total': 'Total',
	// Le dépassement est dit en TEXTE dans le tableau, et pas seulement par la couleur de la barre.
	'costs.chart.table.over': 'dépassement',
	// La mention OBLIGATOIRE du §4.4, dans la formulation exacte de la spécification. Elle reprend
	// celle de la fiche d'affaire (`card.costs.pending`) sans la partager : la fiche compose son
	// montant et sa devise séparément, l'histogramme reçoit un montant déjà formaté par `Intl` —
	// deux contrats différents pour une même phrase, et les confondre casserait l'un des deux.
	'costs.chart.pending.notice':
		'{lignes} ligne(s) sans coût réel saisi, pour {montant} de prévisionnel.',

	// -------------------------------------------------------------------------------------------
	// Écran de coûts d'un track — `CRM-086` tranche 3, docs/SPEC-costs.md §4.0, §4.2 et §4.7.
	// Ces clés-ci nomment bien « le track », contrairement à celles de l'histogramme ci-dessus :
	// elles appartiennent à UN écran et non au composant partagé par les trois.
	// -------------------------------------------------------------------------------------------
	// Entrée de la barre d'onglets. Le libellé est court parce qu'il vit à côté des noms de
	// channels, qui sont des données de longueur libre. Depuis `CRM-110`, c'est aussi le titre de
	// l'écran et son niveau dans le fil d'Ariane : le track le précède et n'a plus à être nommé ici.
	'tabs.track.costs': 'Coûts',
	'tabs.track.aria': 'Vues du track',
	// CRM-100 (docs/SPEC-administration-arborescence.md §13.3, docs/DESIGN_SYSTEM.md §5.55).
	'tabs.newChannel': 'Nouveau channel',
	// CRM-154 T4 (docs/SPEC-administration-arborescence.md §15.4, docs/DESIGN_SYSTEM.md §5.106 ; décisions 935 et 938).
	'tabs.reorganize': 'Réorganiser',
	'tabs.move.handle': 'Déplacer « {channel} »',
	'tabs.move.instructions':
		'Espace ou Entrée saisit l’onglet ; flèches gauche et droite, Début et Fin le déplacent ; Entrée le pose ; Échap annule.',
	'tabs.move.grabbed':
		'« {channel} » saisi, rang {rang} sur {n}. Flèches gauche et droite pour le déplacer, Entrée pour le poser, Échap pour annuler.',
	'tabs.move.rank': 'Rang {rang} sur {n}.',
	'tabs.move.cancelled': 'Déplacement annulé.',
	'tabs.move.saved': '« {channel} » placé au rang {rang} sur {n}.',
	'tabs.move.refus.forbidden': 'Seul un administrateur de cet espace de travail peut réorganiser les channels.',
	'tabs.move.refus.stale': 'La liste des channels a changé entre-temps : elle a été relue.',
	'tabs.move.refus.error': 'Le nouvel ordre n’a pas pu être enregistré. Réessayez.',
	'live.tabs.aria': 'Annonces de la barre d’onglets',

	// CRM-134 T1 — archiver un channel depuis sa vue, et le groupe « Archivés » de la barre d'onglets
	// (docs/SPEC-channels.md §11 ; docs/DESIGN_SYSTEM.md §5.101 ; décision 919). La mention « Archivé » d'une ligne du
	// panneau réemploie `admin.tree.archived`, et la question de la confirmation `admin.archive.confirm.channel` : le
	// même état et le même geste portent les mêmes mots que dans Réglages.
	'tabs.archives': 'Archivés ({nombre})',
	'channel.archive.action': 'Archiver le channel',
	'channel.archive.confirm.body':
		"Il quittera les onglets de ce track pour tout l'espace de travail, sans être supprimé : ses affaires restent intactes. Vous le retrouverez sous « Archivés », au bout des onglets, d'où il se désarchive.",
	'channel.archives.title': 'Channels archivés de ce track',
	'channel.archives.unarchive': 'Désarchiver',
	'channel.archives.unarchive.aria': 'Désarchiver le channel {nom}',
	'live.channel.archived': '« {nom} » est archivé ; vous le retrouvez sous « Archivés ».',
	'live.channel.unarchived': '« {nom} » est désarchivé.',
	'live.track.channel.created': 'Channel « {nom} » créé.',
	// L'en-tête de la première colonne du tableau équivalent (§5.30) : sur cet écran, une paire de
	// barres désigne un budget.
	'costs.track.column': 'Budget',
	// L'état « aucun budget sur le track » du §4.7. Il n'offre aucune action : la création vit dans
	// l'administration de l'arborescence (§4.1), et y renvoyer conditionnellement au rôle ferait
	// calculer un droit à l'interface.
	'costs.track.empty.title': 'Aucun budget sur ce track',
	'costs.track.empty.body':
		'Les budgets ouverts d’un track apparaissent ici, comparés à leurs coûts réels. Un administrateur peut en créer depuis l’administration de l’arborescence.',
	// Le nom accessible du lien qui mène au détail d'un budget depuis le tableau équivalent. Le nom
	// du budget est une DONNÉE : il est passé en paramètre, jamais concaténé (§10).
	'costs.track.detail.aria': 'Voir le détail du budget {nom}',

	// -------------------------------------------------------------------------------------------
	// Écran de détail d'un budget — `CRM-086` tranche 4, docs/SPEC-costs.md §4.0, §4.3 et §4.7.
	// Le titre de la route est le NOM DU BUDGET, une donnée ; la clé ci-dessous n'est que son repli
	// pendant le chargement, comme `route.costs.track.title` l'est du nom du track.
	// -------------------------------------------------------------------------------------------
	'route.costs.budget.title': 'Détail d’un budget',
	'costs.budget.identity.aria': 'Caractéristiques du budget',
	'costs.budget.currency': 'Devise',
	'costs.budget.planned': 'Enveloppe',
	// La pilule du §5.6 : un mot, jamais une teinte seule. Un budget clos n'est pas une erreur —
	// ses lignes restent lisibles, et leur coût réel reste saisissable (§2.3).
	'costs.budget.closed': 'Budget clôturé — ses lignes restent lisibles et leur coût réel saisissable.',
	// L'état « budget récurrent sans occurrence » du §4.7. Il nomme aussi la conséquence, faute de
	// quoi on chercherait pourquoi ce budget n'apparaît pas dans le sélecteur d'une fiche d'affaire.
	'costs.budget.nooccurrence':
		'Aucune occurrence ouverte. Tant que ce budget récurrent n’en porte aucune, aucune dépense ne peut lui être rattachée.',
	// Le groupe de barres sans occurrence : la seule paire d'un budget non récurrent, ou le reliquat
	// d'un budget récurrent dont des lignes ne relèvent d'aucune occurrence listée.
	'costs.budget.nooccurrence.group': 'Sans occurrence',
	// L'en-tête de la première colonne du tableau équivalent (§5.30) : sur cet écran, une paire de
	// barres désigne une occurrence.
	'costs.budget.column': 'Occurrence',
	// Les trois formes d'une période, composées par une CLÉ et jamais par concaténation (§10) : les
	// deux bornes sont facultatives et indépendantes (§2.2).
	'costs.budget.period.range': 'du {debut} au {fin}',
	'costs.budget.period.from': 'à partir du {debut}',
	'costs.budget.period.until': 'jusqu’au {fin}',
	'costs.budget.lines.title': 'Lignes de coût',
	'costs.budget.lines.aria': 'Lignes de coût rattachées à ce budget',
	'costs.budget.lines.caption':
		'Lignes de coût rattachées à ce budget : affaire, nature, coût estimé, coût réel et auteur de la saisie.',
	'costs.budget.lines.column.card': 'Affaire',
	'costs.budget.lines.column.label': 'Nature',
	'costs.budget.lines.column.author': 'Auteur',
	// Un profil supprimé détache son auteur (`on delete set null`) : c'est un fait à NOMMER, jamais
	// une cellule vide — la règle du §5.16 du design system.
	'costs.budget.lines.author.unknown': 'Auteur inconnu',
	'costs.budget.lines.card.unknown': 'Affaire non lisible',
	'costs.budget.lines.card.archived': 'Archivée',
	// Deux vides DISTINCTS : un budget sans aucune dépense, et un filtre qui n'en laisse aucune.
	// Les confondre ferait passer un filtre trop restrictif pour un budget sans histoire (§5.11).
	'costs.budget.lines.empty': 'Aucune dépense rattachée à ce budget.',
	'costs.budget.lines.empty.filtered': 'Aucune dépense sur cette occurrence.',
	'costs.budget.filter.label': 'Filtrer par occurrence',
	'costs.budget.filter.all': 'Toutes les occurrences',
	// Un budget inexistant, un budget fermé à l'appelant et un identifiant mal formé rendent le même
	// écran (docs/SPEC-permissions-rls.md §7) : le texte ne prétend donc rien savoir de la cause.
	'costs.budget.notfound.title': 'Budget introuvable',
	'costs.budget.notfound.body':
		'Ce budget n’existe pas, ou il ne vous est pas accessible. Les budgets ouverts de ce track sont listés sur son écran de coûts.',
	'costs.budget.notfound.action': 'Revenir aux coûts du track',

	// -------------------------------------------------------------------------------------------
	// Cumul des coûts du workspace — `CRM-086` tranche 5, docs/SPEC-costs.md §4.0, §4.5 et §4.7.
	// Ces clés-ci nomment « le track » et « l'espace de travail », contrairement à celles de
	// l'histogramme partagé : elles appartiennent à UN écran.
	// -------------------------------------------------------------------------------------------
	'route.costs.workspace.title': 'Coûts',
	// L'en-tête de la première colonne du tableau équivalent (§5.30) : sur cet écran, une paire de
	// barres désigne un track.
	'costs.workspace.column': 'Track',
	// Le titre d'un histogramme de devise, rendu UNIQUEMENT quand plusieurs devises sont présentes
	// (§4.5 : « s'il n'y en a qu'une, l'utilisateur ne voit rien de cette mécanique »). Le code de
	// devise est une DONNÉE, passée en paramètre et jamais concaténée (§10).
	'costs.workspace.currency': 'Coûts en {devise}',
	// Le nom accessible du lien qui mène aux coûts d'un track depuis le tableau équivalent. Le nom
	// du track est une DONNÉE : il est passé en paramètre, jamais concaténé (§10).
	'costs.workspace.detail.aria': 'Voir les coûts du track {nom}',
	// L'état vide du §4.7, transposé au workspace. Il n'offre AUCUNE action, pour le motif exact de
	// l'écran du track : la création d'un budget vit dans l'administration de l'arborescence (§4.1),
	// et y renvoyer conditionnellement au rôle ferait calculer un droit à l'interface.
	// Aucun client d'API : configuration absente, ou session perdue. C'est un ÉTAT, jamais une
	// attente — laisser le squelette serait la page blanche déguisée que le §5.8 refuse.
	'costs.workspace.noworkspace.title': 'Aucun espace de travail',
	'costs.workspace.noworkspace.body':
		'Votre compte n’appartient à aucun espace de travail, ou votre session a expiré. Reconnectez-vous pour retrouver le cumul des coûts.',
	'costs.workspace.empty.title': 'Aucun budget ouvert',
	'costs.workspace.empty.body':
		'Les budgets ouverts des tracks que vous pouvez lire sont cumulés ici, comparés à leurs coûts réels. Un administrateur peut en créer depuis l’administration de l’arborescence.',
	// La portée du cumul est ÉCRITE, jamais supposée comprise : le §4.5 pose que l'écran « ne montre
	// que les tracks lisibles par l'appelant », et deux profils y lisent donc deux totaux différents
	// sur les mêmes données. Sans cette phrase, l'écart se lirait comme une erreur de calcul.
	'costs.workspace.scope':
		'Ce cumul ne porte que sur les budgets ouverts des tracks que vous pouvez lire. Un track archivé ou mis à la corbeille n’y figure pas ; ses budgets restent lisibles depuis son propre écran de coûts.',

	// -------------------------------------------------------------------------------------------
	// Tableau de pilotage — `CRM-066` tranche 3 a, docs/SPEC-analytique.md §7 et §8,
	// docs/DESIGN_SYSTEM.md §5.48.
	// -------------------------------------------------------------------------------------------
	'route.pilotage.title': 'Pilotage',
	'route.time.title': 'Temps',
	'route.rentabilite.title': 'Rentabilité',
	'pilotage.aria': 'Tableau de pilotage',
	// Le terme de la première paire de la liste de définitions. La valeur est rendue PAR DEVISE, et
	// jamais totalisée : aucun taux de change n'existe dans le dépôt (§11.2).
	'pilotage.forecast.term': 'Prévisionnel pondéré',
	// Aucune affaire ouverte ne rend AUCUN montant, jamais « 0,00 » : un zéro se lirait comme une
	// prévision nulle au lieu d'une absence de prévision.
	'pilotage.forecast.none': 'Aucune affaire ouverte à ce jour.',
	// LE NOM ENTIER, et jamais « taux de conversion » tout court (§7.1) : ce nombre mesure la part
	// gagnée parmi les affaires ACTUELLEMENT à un nœud terminal, non parmi les affaires entrées dans
	// une période. L'abréger ferait dire au produit ce qu'il ne mesure pas.
	'pilotage.rate.term': 'Taux de conversion des affaires décidées',
	// Zéro affaire décidée rend une PHRASE, jamais « 0 % » : un taux de 0 % dit « tout a été perdu »,
	// l'absence de toute décision ne dit rien.
	'pilotage.rate.unknown': 'Aucune affaire décidée à ce jour.',
	// Le numérateur et le dénominateur, en toutes lettres : un pourcentage nu ne dit pas sur combien
	// il porte. L'accord se fait par CLÉ (§10), jamais par un gabarit paramétré.
	'pilotage.rate.detail': '{gagnees} gagnées sur {decidees} décidées',
	'pilotage.rate.detail.one': '{gagnees} gagnée sur {decidees} décidées',
	// Le titre d'un tableau de devise, rendu VISIBLEMENT seulement quand plusieurs devises sont
	// présentes (§5.33, §5.48) — il reste le nom accessible de la région dans tous les cas. Le code
	// de devise est une DONNÉE, passée en paramètre et jamais concaténée (§10).
	'pilotage.funnel.currency': 'Entonnoir en {devise}',
	'pilotage.funnel.node': 'Étape',
	'pilotage.funnel.kind': 'Genre',
	'pilotage.funnel.deals': 'Affaires',
	// LES DEUX EN-TÊTES DE MONTANT NOMMENT LA DEVISE — défaut trouvé en regardant une capture
	// (`CLAUDE.md` §16, 2026-08-30). Le titre `h2` de la devise n'est rendu que s'il y en a
	// PLUSIEURS (§5.33) : sur une devise unique — le cas attendu — rien à l'œil ne disait de quelle
	// monnaie ces nombres sont. Le code est une DONNÉE, passée en paramètre et jamais concaténée.
	'pilotage.funnel.amount': 'Montant ({devise})',
	'pilotage.funnel.weighted': 'Pondéré ({devise})',
	// Les deux mentions OBLIGATOIRES du §7.3. Sans la première, un prévisionnel bas se lit comme un
	// portefeuille PAUVRE au lieu d'un portefeuille MAL RENSEIGNÉ. Elles TRAVERSENT les devises :
	// ce sont des affaires, pas de l'argent.
	'pilotage.missing.amount': '{compte} affaires sans montant renseigné.',
	'pilotage.missing.amount.one': '{compte} affaire sans montant renseigné.',
	'pilotage.missing.probability': '{compte} affaires sans probabilité renseignée.',
	'pilotage.missing.probability.one': '{compte} affaire sans probabilité renseignée.',
	// La portée est ÉCRITE, jamais supposée comprise : l'entonnoir est calculé APRÈS la RLS (§5.3),
	// et deux profils lisent donc deux nombres différents sur les mêmes données. Elle dit aussi la
	// portée workspace de la tranche 3 a, qui ne livre aucun sélecteur (§8).
	'pilotage.scope':
		'Ces nombres portent sur toutes les affaires actives que vous pouvez lire, tous tracks et tous channels confondus. Un collègue dont les droits diffèrent des vôtres lit d’autres totaux sur les mêmes données.',
	// `CRM-161` T3.d (§16.9.1) — à partir de deux espaces lus : les nombres de tête portent sur les espaces affichés.
	'pilotage.scope.spaces':
		'Ces nombres portent sur toutes les affaires actives que vous pouvez lire dans les espaces affichés, tous tracks et tous channels confondus. Un collègue dont les droits diffèrent des vôtres lit d’autres totaux sur les mêmes données.',
	// TRANCHE 3 b — la phrase NOMME la portée courante (§5.48 bis), là où la tranche 3 a déclarait
	// l'espace de travail en dur. Le nom du track ou du channel est une DONNÉE, jamais une
	// traduction (§10).
	'pilotage.scope.track':
		'Ces nombres portent sur les affaires actives du track « {nom} » que vous pouvez lire. Un collègue dont les droits diffèrent des vôtres lit d’autres totaux sur les mêmes données.',
	'pilotage.scope.channel':
		'Ces nombres portent sur les affaires actives du channel « {nom} » que vous pouvez lire. Un collègue dont les droits diffèrent des vôtres lit d’autres totaux sur les mêmes données.',
	// Le sélecteur de portée. Son `label` est VISIBLE (§8) : c'est un champ de formulaire, et la
	// règle du §5.22 ne souffre pas d'exception ici.
	'pilotage.scope.label': 'Portée',
	'pilotage.scope.all': 'Tout l’espace de travail',
	// CHAQUE OPTION NOMME SON TRACK, ET C'EST UN DÉFAUT TROUVÉ EN REGARDANT UNE CAPTURE
	// (`CLAUDE.md` §16). Un `select` FERMÉ ne rend que le texte de l'option retenue : l'intitulé de
	// son `optgroup` est invisible dans cet état, qui est celui que l'utilisateur voit en
	// permanence. « Tout le track » s'y lisait donc sans dire LEQUEL, et « Refonte de site » sans
	// dire de quel track — alors qu'un nom de channel n'est unique que dans son track (M8). C'est
	// la règle générale du §5.48 : quand un titre de regroupement est conditionnel — ici invisible —,
	// ce qu'il qualifie doit être nommé ailleurs de façon INCONDITIONNELLE.
	'pilotage.scope.wholeTrack': '{track} — tout le track',
	'pilotage.scope.channelOption': '{track} — {channel}',
	'pilotage.scope.loading': 'Chargement des portées…',
	// Le refus n'est jamais déguisé en vide : la fonction est refusée à l'anonyme PAR LE PRIVILÈGE
	// (§5.4), et masquer ce `401` en « aucune affaire » ferait lire une absence de droit comme un
	// portefeuille vide.
	'pilotage.forbidden.title': 'Lecture refusée',
	'pilotage.forbidden.body':
		'Votre session ne permet pas de lire l’entonnoir de conversion. Reconnectez-vous, puis revenez sur cet écran.',
	'pilotage.error.title': 'L’entonnoir n’a pas pu être lu',
	// L'état vide n'offre AUCUNE action : une affaire se crée depuis un board, que cet écran ne
	// connaît pas, et y renvoyer conditionnellement au rôle ferait calculer un droit à l'interface.
	// Il recouvre DEUX situations sans les distinguer — aucune affaire lisible, aucune affaire
	// active — parce que les distinguer divulguerait ce que la RLS ferme.
	'pilotage.empty.title': 'Aucune affaire active',
	'pilotage.empty.body':
		'Les affaires actives que vous pouvez lire se répartissent ici par étape, avec leur montant et leur prévisionnel pondéré. Ouvrez une affaire depuis un board pour la voir apparaître.',
	// TRANCHE 3 c — LES NŒUDS DU CATALOGUE QUE LA PORTÉE NE PEUPLE PAS SONT NOMMÉS, sans devise et
	// sans montant (§8 bis.5). Ce que l'écran sait d'eux est un COMPTE d'affaires — zéro —, qui
	// traverse licitement les devises parce qu'il n'additionne aucun argent. Un « 0,00 » dans le
	// tableau d'une devise aurait inventé à ce nœud une devise qu'aucune affaire n'y porte.
	// L'accord se fait par clé (§10), jamais par un gabarit paramétré.
	'pilotage.empty.nodes': 'Aucune affaire active aux étapes {noeuds}.',
	'pilotage.empty.nodes.one': 'Aucune affaire active à l’étape {noeuds}.',
	// TRANCHE 3 b — l'état vide d'une PORTÉE choisie n'est pas celui de l'espace de travail entier :
	// « ouvrez une affaire depuis un board » serait faux là où l'espace en porte trente-neuf. Le
	// sélecteur reste au-dessus, sans quoi le lecteur serait enfermé dans une portée qu'il ne
	// pourrait plus quitter qu'en éditant l'adresse (§5.48 bis).
	'pilotage.empty.scope.title': 'Aucune affaire active dans cette portée',
	'pilotage.empty.scope.body':
		'Le track ou le channel que vous avez choisi ne porte aucune affaire active que vous puissiez lire. Choisissez une autre portée, ou revenez à tout l’espace de travail.',
	// Aucun client d'API : configuration absente, ou session perdue. C'est un ÉTAT, jamais une
	// attente — laisser le squelette serait la page blanche déguisée que le §5.8 refuse.
	'pilotage.noworkspace.title': 'Aucun espace de travail',
	'pilotage.noworkspace.body':
		'Votre compte n’appartient à aucun espace de travail, ou votre session a expiré. Reconnectez-vous pour retrouver le tableau de pilotage.',

	// -------------------------------------------------------------------------------------------
	// Onglet « À saisir » — `CRM-086` tranche 6b, docs/SPEC-costs.md §4.8, §4.8.1 et §4.8.2,
	// docs/DESIGN_SYSTEM.md §5.31. Ces clés sont partagées par les DEUX écrans à onglets — celui du
	// track et celui du workspace : elles ne nomment donc ni l'un ni l'autre, la portée étant celle
	// de l'écran d'où l'onglet est ouvert.
	// -------------------------------------------------------------------------------------------
	'costs.tabs.aria': 'Vues des coûts',
	'costs.tabs.overview': 'Vue d’ensemble',
	'costs.tabs.pending': 'À saisir',
	// Le badge porte un CHIFFRE, et son nom accessible une phrase entière : un nombre nu ne dit pas
	// ce qu'il compte (docs/DESIGN_SYSTEM.md §5.4 bis). Il compte les lignes que le tableau LISTE,
	// budgets clôturés compris.
	//
	// LE NOM ACCESSIBLE NOMME LA POPULATION, ET PAS SEULEMENT LE FAIT DE COMPTER — arbitrage
	// d'INC-182, docs/SPEC-costs.md §4.8.3. Ce badge et la mention du §4.4 affichent deux nombres
	// différents sur le même écran ; sans dire ce que chacun compte, l'écart se lit comme une
	// erreur de calcul.
	'costs.tabs.pending.count':
		'{n} ligne(s) en attente de leur coût réel, budgets clôturés compris, toutes devises confondues',
	// La phrase de PORTÉE du §4.8.3, rendue sous la barre d'onglets sur le seul onglet « Vue
	// d'ensemble », dès que le badge paraît. Elle nomme l'écart avec la mention du §4.4 plutôt que
	// de le masquer — la règle que le §4.5 tient déjà pour le cumul du workspace.
	//
	// ELLE NE RÉPÈTE PAS LE NOMBRE DU BADGE. Le répéter en ferait une seconde source pour un même
	// compte, et les deux divergeraient au premier écart de lecture ; la phrase dit ce que le badge
	// compte, le badge dit combien.
	'costs.tabs.pending.scope':
		'Le compteur de l’onglet « À saisir » porte sur tout cet écran, budgets clôturés compris et toutes devises confondues ; les mentions sous les histogrammes ne comptent que les budgets qu’ils montrent.',
	'costs.pending.caption':
		'Lignes de coût en attente de leur coût réel, de la plus ancienne à la plus récente : ancienneté, budget, occurrence, affaire, nature, coût estimé et saisie du coût réel.',
	'costs.pending.column.age': 'Ancienneté',
	'costs.pending.column.budget': 'Budget',
	'costs.pending.column.occurrence': 'Occurrence',
	'costs.pending.column.card': 'Affaire',
	'costs.pending.column.label': 'Nature',
	'costs.pending.column.actual': 'Un réel de plus',
	// L'ancienneté est « formulée en durée » (§5.31), et se compose par une CLÉ : « 12 jours » ne se
	// construit pas en collant un nombre à un mot (§10).
	'costs.pending.age.days': '{n} jour(s)',
	// LE SIGNAL DE RETARD NE REPOSE PAS SUR LA SEULE COULEUR, et ces deux clés sont ce qui l'évite
	// (§5.31, §8). Le §5.31 rend « seuil non franchi » et « aucun seuil » de la MÊME façon — les
	// deux cellules sont neutres — ; le nom accessible, lui, les distingue, et dit en toutes lettres
	// pourquoi une cellule est rouge. Sans lui, l'information n'existerait pas pour qui ne voit pas
	// la teinte. Composé par une clé, jamais par concaténation (§10).
	'costs.pending.age.late': '{n} jour(s), au delà du seuil de {seuil} jour(s) fixé pour ce budget',
	'costs.pending.age.ontime': '{n} jour(s), en deçà du seuil de {seuil} jour(s) fixé pour ce budget',
	// La pilule du §5.31 : jetons NEUTRES, jamais `--color-danger`. Un budget clos n'est pas une
	// erreur, et sa ligne reste saisissable — c'est même la raison d'être de cet onglet.
	'costs.pending.closed': 'clôturé',
	'costs.pending.closed.aria':
		'Budget ou occurrence clôturé — cette ligne reste saisissable après la clôture.',
	'costs.pending.card.unknown': 'Affaire non lisible',
	// « C'est une bonne nouvelle, pas un état vide en défaut » (§4.8).
	'costs.pending.empty.title': 'Tous les coûts réels sont saisis',
	'costs.pending.empty.body':
		'Aucune ligne de coût n’attend son coût réel dans cette portée. Les lignes créées sans coût réel apparaîtront ici, budgets clôturés compris.',
	// L'état « aucune ligne écrivable, mais des lignes lisibles » du §4.8 : le tableau est rendu
	// ENTIER, et le dit en tête. Le masquer se lirait comme un tableau complet qui ne l'est pas.
	'costs.pending.readonly.all':
		'Aucune de ces lignes ne peut être modifiée avec vos droits : ce tableau est en lecture seule.',
	'costs.pending.readonly.line': 'Vous ne pouvez pas modifier cette affaire.',
	// RÉVISÉE PAR `CRM-099` (docs/SPEC-costs.md §2.3 bis) : une ligne ne sort plus de l'attente par un réel saisi,
	// fût-il zéro, mais par la case « Soldé » ; soldée sans réel, elle vaut zéro. La règle reste ÉCRITE sous le tableau.
	'costs.pending.zero.notice':
		'Chaque montant saisi s’ajoute aux réels de la ligne. Cochez « Soldé » quand toutes les factures sont arrivées : la ligne quitte l’attente ; soldée sans réel, elle vaut zéro.',
	// La consigne clavier est la raison d'être de cet écran (§5.31) : elle est ÉCRITE, jamais
	// devinée. Un geste qui n'existe qu'au clavier doit être annoncé (§5.29).
	'costs.pending.keyboard.notice':
		'Entrée ajoute le réel et place le curseur sur la ligne suivante ; Échap annule la saisie en cours.',
	// Le nom accessible du champ NOMME sa ligne : « Réel » répété sur douze lignes ne dirait pas
	// laquelle on saisit (§5.29, commandes répétées d'une liste).
	'costs.pending.field.aria': 'Coût réel de la ligne {nom}',
	// Les trois mentions du §5.7 ter, sous le champ et dans la ligne, jamais deux à la fois.
	'costs.pending.saving': 'Enregistrement…',
	'costs.pending.saved': 'Enregistré',
	'costs.pending.invalid': 'Ce montant n’est pas un nombre.',
	// La troisième issue : `200` et zéro ligne, ni un succès ni une erreur (§4.8.1).
	'costs.pending.refus.sans-effet':
		'Aucune ligne n’a été enregistrée. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	'costs.pending.refus.forbidden': 'Vous ne pouvez pas modifier cette affaire.',
	'costs.pending.refus.montant-hors-echelle': 'Ce montant est trop grand pour être enregistré.',
	'costs.pending.refus.forme-refusee': 'Cette valeur a été refusée par la base.',
	'costs.pending.refus.reference-absente':
		'Cette ligne n’existe plus. Rechargez l’onglet pour repartir de l’état réel.',
	'costs.pending.refus.network': 'La requête n’a pas abouti. Réessayez.',
	'costs.pending.refus.unknown': 'L’enregistrement a échoué.',

	// --- CRM-063 sous-tranche 2b : l'écran des modèles d'emails ---------------------------------
	// docs/SPEC-modeles-emails.md §9, docs/DESIGN_SYSTEM.md §5.39.
	'admin.mailTemplates.title': 'Modèles d’emails',
	'admin.settings.index.mailTemplates': 'Modèles d’emails',
	'admin.settings.index.mailTemplates.body':
		'Écrire les textes réutilisables, à trous, et les prévisualiser sur une affaire réelle.',
	'admin.mailTemplates.aria': 'Administration des modèles d’emails',
	'admin.mailTemplates.live.aria': 'Modèles d’emails',
	'admin.mailTemplates.noWorkspace.title': 'Aucun espace de travail',
	'admin.mailTemplates.noWorkspace.body':
		'Les modèles d’emails appartiennent à un espace de travail, et aucun n’est accessible.',
	'admin.mailTemplates.error.title': 'Les modèles n’ont pas pu être chargés',
	'admin.mailTemplates.error.body':
		'La liste des modèles d’emails n’a pas pu être lue. Réessayez ; si le problème persiste, la pile est peut-être arrêtée.',
	'admin.mailTemplates.error.retry': 'Réessayer',
	'admin.mailTemplates.empty.title': 'Aucun modèle d’email',
	'admin.mailTemplates.empty.body':
		'Un modèle est un texte réutilisable, à trous, partagé par tout l’espace de travail.',
	'admin.mailTemplates.open': 'Nouveau modèle',
	'admin.mailTemplates.edit': 'Modifier',
	'admin.mailTemplates.edit.aria': 'Modifier le modèle {modele}',
	'admin.mailTemplates.preview': 'Prévisualiser',
	'admin.mailTemplates.preview.aria': 'Prévisualiser le modèle {modele}',
	'admin.mailTemplates.saved': 'Modèle enregistré.',
	'admin.mailTemplates.deleted': 'Modèle supprimé.',
	// La fiche — §9.3, §9.8.
	'admin.mailTemplates.form.title.new': 'Nouveau modèle',
	'admin.mailTemplates.form.title.edit': 'Modifier le modèle',
	'admin.mailTemplates.field.name': 'Nom',
	'admin.mailTemplates.field.name.help':
		'Le nom identifie le modèle dans la liste. Il est unique dans l’espace de travail.',
	'admin.mailTemplates.field.subject': 'Objet',
	'admin.mailTemplates.field.body': 'Corps du message',
	'admin.mailTemplates.save': 'Enregistrer',
	'admin.mailTemplates.saving': 'Enregistrement…',
	'admin.mailTemplates.cancel': 'Annuler',
	// La palette — §9.3. Le nom accessible dit ce que le bouton FAIT, jamais seulement la variable.
	'admin.mailTemplates.variables.title': 'Variables disponibles',
	'admin.mailTemplates.variables.body':
		'Ces trous sont remplacés à l’envoi par la valeur de l’affaire. Un clic insère la variable à l’endroit du curseur.',
	'admin.mailTemplates.variables.insert.aria': 'Insérer la variable {variable}',
	'admin.mailTemplates.variables.fields.title': 'Champs de l’affaire',
	'admin.mailTemplates.variables.error':
		'La liste des variables n’a pas pu être lue. Les modèles restent modifiables, mais aucune variable n’est proposée.',
	// Les refus de la fiche — §9.8, dictionnaire fermé. Aucune phrase du serveur n'atteint l'écran.
	'admin.mailTemplates.refusal.forbidden':
		'Vous ne pouvez pas écrire de modèle : cette action est réservée à l’administration et au développement commercial.',
	'admin.mailTemplates.refusal.zeroLigne':
		'Aucun modèle n’a été enregistré. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	'admin.mailTemplates.refusal.subjectVariable':
		'L’objet emploie une variable qui n’existe pas. Reprenez-la dans la liste ci-dessous.',
	'admin.mailTemplates.refusal.bodyVariable':
		'Le corps emploie une variable qui n’existe pas. Reprenez-la dans la liste ci-dessous.',
	'admin.mailTemplates.refusal.name': 'Le nom doit faire de 1 à 120 caractères.',
	'admin.mailTemplates.refusal.subject': 'L’objet doit faire de 1 à 300 caractères.',
	'admin.mailTemplates.refusal.body': 'Le corps doit faire de 1 à 20 000 caractères.',
	'admin.mailTemplates.refusal.nameTaken': 'Ce nom est déjà employé par un autre modèle.',
	'admin.mailTemplates.refusal.session': 'Votre session a expiré. Reconnectez-vous, puis réessayez.',
	'admin.mailTemplates.refusal.network': 'La requête n’a pas abouti. Réessayez.',
	'admin.mailTemplates.refusal.unknown': 'L’enregistrement a échoué.',
	// La suppression — §9.7. La confirmation NOMME le modèle et n'annonce AUCUNE cascade.
	'admin.mailTemplates.delete': 'Supprimer ce modèle',
	'admin.mailTemplates.delete.confirm.title': 'Supprimer « {modele} » ?',
	'admin.mailTemplates.delete.confirm.body': 'Le texte du modèle est définitivement perdu.',
	'admin.mailTemplates.delete.confirm.action': 'Supprimer définitivement',
	'admin.mailTemplates.delete.cancel': 'Annuler',
	'admin.mailTemplates.delete.refusal.zeroLigne':
		'Aucun modèle n’a été supprimé. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	// La prévisualisation — §9.5, §9.6.
	'admin.mailTemplates.previewPane.title': 'Prévisualisation de « {modele} »',
	'admin.mailTemplates.previewPane.card': 'Affaire',
	'admin.mailTemplates.previewPane.card.none': 'Choisissez une affaire',
	'admin.mailTemplates.previewPane.placement': 'Rattachement',
	'admin.mailTemplates.previewPane.placement.path': '{track} › {channel}',
	'admin.mailTemplates.previewPane.contact': 'Contact',
	'admin.mailTemplates.previewPane.contact.none': 'Aucun contact',
	'admin.mailTemplates.previewPane.identity': 'Identité d’expédition',
	'admin.mailTemplates.previewPane.identity.none': 'Aucune identité',
	'admin.mailTemplates.previewPane.run': 'Prévisualiser',
	'admin.mailTemplates.previewPane.running': 'Rendu…',
	'admin.mailTemplates.previewPane.close': 'Fermer',
	'admin.mailTemplates.previewPane.subject': 'Objet',
	'admin.mailTemplates.previewPane.body': 'Corps',
	'admin.mailTemplates.previewPane.idle':
		'Choisissez une affaire, puis lancez le rendu pour voir le message tel qu’il partira.',
	'admin.mailTemplates.previewPane.empty':
		'Aucun rendu : choisissez une affaire, ou l’affaire choisie n’est plus lisible.',
	'admin.mailTemplates.previewPane.error':
		'Le rendu n’a pas abouti. Réessayez ; si le problème persiste, la pile est peut-être arrêtée.',
	// `variables_nulles` — §9.6. Le compte est en TOUTES LETTRES, dans son propre élément, et
	// l'accord se fait PAR CLÉ : « les 1 variables » serait faux (§10 du design system).
	'admin.mailTemplates.previewPane.nulls.one': '1 variable sans valeur',
	'admin.mailTemplates.previewPane.nulls.many': '{compte} variables sans valeur',
	'admin.mailTemplates.previewPane.nulls.body':
		'Ces variables sont rendues vides dans le message ci-dessus.',
	// LA CONFIRMATION DE SUPPRESSION, RÉVISÉE PAR LA SOUS-TRANCHE 4c — §13.9. Elle annonce la RÈGLE
	// sans compter : l'écran des modèles ne lit pas `mail_sequence_steps`, et un nombre lu pour
	// l'occasion pourrait changer entre la lecture et le geste.
	'admin.mailTemplates.delete.confirm.sequenceRule':
		'Un modèle employé par une séquence de relance ne peut pas être supprimé.',
	'admin.mailTemplates.refusal.templateUsed':
		'Ce modèle est employé par une séquence de relance et ne peut pas être supprimé. Retirez-le de ses paliers, puis réessayez.',

	// --- CRM-063 sous-tranche 4c : l'écran des séquences de relance -----------------------------
	// docs/SPEC-modeles-emails.md §13, docs/DESIGN_SYSTEM.md §5.41.
	'admin.sequences.title': 'Séquences de relance',
	'admin.settings.index.sequences': 'Séquences de relance',

	// CRM-141 T3 — Réglages ▸ Pastilles des mails (docs/SPEC-mail-subsystem.md §31.7 ; docs/DESIGN_SYSTEM.md §5.103).
	'admin.settings.index.mailLabels': 'Pastilles des mails',
	'admin.settings.index.mailLabels.body': "Les pastilles que l'IA pose sur les mails reçus, et ce qu'elle lit pour décider.",
	// CRM-156 T4 — Réglages ▸ Expéditeurs bloqués (docs/SPEC-mail-subsystem.md §32.8 ; docs/DESIGN_SYSTEM.md §5.109 bis).
	'admin.settings.index.blockedSenders': 'Expéditeurs bloqués',
	'admin.settings.index.blockedSenders.body': 'Les adresses dont les mails vont directement à la corbeille de l’inbox.',
	'admin.blockedSenders.title': 'Expéditeurs bloqués',
	'admin.blockedSenders.intro': 'Les mails de ces adresses vont directement à la corbeille de l’inbox.',
	'admin.blockedSenders.noworkspace': 'Choisissez un espace pour voir ses expéditeurs bloqués.',
	'admin.blockedSenders.error.title': 'Les expéditeurs bloqués n’ont pas pu être lus.',
	'admin.blockedSenders.empty': 'Aucun expéditeur bloqué.',
	'admin.blockedSenders.by': 'Bloqué par {nom} le {date}',
	'admin.blockedSenders.unblock': 'Débloquer',
	'admin.blockedSenders.unblock.aria': 'Débloquer {adresse}',
	'admin.blockedSenders.unblock.confirm':
		'Débloquer {adresse} ? Ses prochains mails arriveront de nouveau dans l’inbox. Ceux qui sont déjà dans la corbeille y restent.',
	'admin.blockedSenders.unblocked': '{adresse} est débloqué.',
	'admin.blockedSenders.refus.forbidden': 'Seul un administrateur de l’espace débloque un expéditeur.',
	'admin.blockedSenders.refus.panne': 'Le déblocage n’a pas pu aboutir. Réessayez.',
	'admin.mailLabels.title': 'Pastilles des mails',
	'admin.mailLabels.intro':
		"L'IA de l'assistant lit chaque mail reçu et lui pose les pastilles dont le descriptif lui correspond. Une pastille posée ou retirée à la main n'est jamais défaite par l'IA.",
	'admin.mailLabels.noworkspace': "Aucun espace de travail n'est ouvert : les pastilles appartiennent à un espace.",
	'admin.mailLabels.new': 'Nouvelle pastille',
	'admin.mailLabels.showArchived': 'Afficher les archivées',
	'admin.mailLabels.saved': 'Pastille « {nom} » enregistrée.',
	'admin.mailLabels.archived.done': 'Pastille « {nom} » archivée.',
	'admin.mailLabels.unarchived': 'Pastille « {nom} » désarchivée.',
	'admin.mailLabels.archived': 'Archivée',
	'admin.mailLabels.hidden': 'Cachée',
	'admin.mailLabels.field.hidden': 'Cacher ses mails dans l’inbox',
	'admin.mailLabels.field.hidden.help':
		'Les fils qui portent cette pastille ne paraissent que si on l’active dans les filtres. Spam est cachée d’office.',
	'admin.mailLabels.edit': 'Modifier',
	'admin.mailLabels.edit.aria': 'Modifier la pastille {nom}',
	'admin.mailLabels.archive': 'Archiver',
	'admin.mailLabels.archive.aria': 'Archiver la pastille {nom}',
	'admin.mailLabels.unarchive': 'Désarchiver',
	'admin.mailLabels.unarchive.aria': 'Désarchiver la pastille {nom}',
	'admin.mailLabels.archive.confirm': 'Archiver la pastille « {nom} » ?',
	'admin.mailLabels.archive.confirm.body':
		'Elle ne sera plus posée, ni par l’IA ni à la main. Les mails qui la portent la garderont, marquée archivée.',
	'admin.mailLabels.error.title': 'Les pastilles n’ont pas pu être chargées',
	'admin.mailLabels.empty.title': 'Aucune pastille.',
	'admin.mailLabels.empty.body': 'Créez-en une avec « Nouvelle pastille » : l’IA la posera sur les mails que son descriptif décrit.',
	'admin.mailLabels.form.new': 'Nouvelle pastille',
	'admin.mailLabels.form.edit': 'Modifier la pastille',
	'admin.mailLabels.field.name': 'Nom',
	'admin.mailLabels.field.description': 'Descriptif pour l’IA',
	'admin.mailLabels.field.description.help':
		'Le modèle lit ce texte pour décider si un mail porte cette pastille. Décrivez les mails concernés.',
	'admin.mailLabels.save': 'Enregistrer',
	'admin.mailLabels.pending': 'Enregistrement…',
	'admin.mailLabels.cancel': 'Annuler',
	'admin.mailLabels.refus.nom': 'Une pastille porte déjà ce nom : choisissez-en un autre.',
	'admin.mailLabels.refus.nomArchivee':
		'Une pastille archivée porte déjà ce nom : cochez « Afficher les archivées » pour la retrouver et la désarchiver.',
	'admin.mailLabels.refus.forme': 'Le nom (40 caractères au plus) et le descriptif (500 au plus) ne peuvent pas être vides.',
	'admin.mailLabels.refus.forbidden': 'Seuls les administrateurs de l’espace modifient les pastilles.',
	'admin.mailLabels.refus.sansEffet':
		"Rien n'a été modifié : vous n'avez plus le droit d'écrire sur cette pastille, ou elle a disparu.",
	'admin.mailLabels.refus.panne': "L'enregistrement a échoué. Réessayez.",
	'mailLabels.pill.archived': '{nom}, pastille archivée',
	// CRM-153 T2 — Réglages ▸ Catégories d'organisations (docs/SPEC-organisations.md §9.3 ; docs/DESIGN_SYSTEM.md §5.107).
	// Textes nouveaux : les guillemets français encadrent leur contenu d'espaces insécables (§5.51).
	'admin.settings.index.orgCategories': "Catégories d'organisations",
	'admin.settings.index.orgCategories.body': 'Les catégories qui classent les organisations du carnet : client, partenaire, fournisseur…',
	'admin.orgCategories.title': "Catégories d'organisations",
	'admin.orgCategories.intro':
		'Une organisation porte autant de catégories qu’il le faut. Une catégorie archivée ne se pose plus, mais reste affichée sur les organisations qui la portent.',
	'admin.orgCategories.noworkspace': "Aucun espace de travail n'est ouvert : les catégories appartiennent à un espace.",
	'admin.orgCategories.new': 'Nouvelle catégorie',
	'admin.orgCategories.showArchived': 'Afficher les archivées',
	'admin.orgCategories.saved': 'Catégorie « {nom} » enregistrée.',
	'admin.orgCategories.archived.done': 'Catégorie « {nom} » archivée.',
	'admin.orgCategories.unarchived': 'Catégorie « {nom} » désarchivée.',
	'admin.orgCategories.archived': 'Archivée',
	'admin.orgCategories.edit': 'Modifier',
	'admin.orgCategories.edit.aria': 'Modifier la catégorie {nom}',
	'admin.orgCategories.archive': 'Archiver',
	'admin.orgCategories.archive.aria': 'Archiver la catégorie {nom}',
	'admin.orgCategories.unarchive': 'Désarchiver',
	'admin.orgCategories.unarchive.aria': 'Désarchiver la catégorie {nom}',
	'admin.orgCategories.error.title': 'Les catégories n’ont pas pu être chargées',
	'admin.orgCategories.empty.title': 'Aucune catégorie.',
	'admin.orgCategories.empty.body':
		'Créez-en une avec « Nouvelle catégorie » : elle se posera ensuite depuis la fiche d’une organisation.',
	'admin.orgCategories.form.new': 'Nouvelle catégorie',
	'admin.orgCategories.form.edit': 'Modifier la catégorie',
	'admin.orgCategories.field.name': 'Nom',
	'admin.orgCategories.save': 'Enregistrer',
	'admin.orgCategories.pending': 'Enregistrement…',
	'admin.orgCategories.cancel': 'Annuler',
	'admin.orgCategories.refus.nom': 'Une catégorie porte déjà ce nom : choisissez-en un autre.',
	'admin.orgCategories.refus.nomArchivee':
		'Une catégorie archivée porte déjà ce nom : cochez « Afficher les archivées » pour la retrouver et la désarchiver.',
	'admin.orgCategories.refus.forme': 'Le nom ne peut pas être vide, ni dépasser 40 caractères.',
	'admin.orgCategories.refus.forbidden': 'Seuls les administrateurs de l’espace modifient les catégories.',
	'admin.orgCategories.refus.sansEffet':
		"Rien n'a été modifié : vous n'avez plus le droit d'écrire sur cette catégorie, ou elle a disparu.",
	'admin.orgCategories.refus.panne': "L'enregistrement a échoué. Réessayez.",
	'orgCategories.pill.archived': '{nom}, catégorie archivée',
	// CRM-153 T3 — la fiche d'une organisation : la ligne « Catégories » et son panneau, le fil de commentaires
	// (docs/SPEC-organisations.md §9.3 ; docs/DESIGN_SYSTEM.md §5.107).
	'organization.field.categories': 'Catégories',
	'organization.categories.none': 'Aucune catégorie',
	'organization.categories.error': 'Les catégories n’ont pas pu être lues.',
	'organization.categories.open': 'Catégories',
	'organization.categories.legend': 'Catégories de cette organisation',
	'organization.categories.loading': 'Chargement des catégories…',
	'organization.categories.catalogError': 'Le catalogue des catégories n’a pas pu être lu.',
	'organization.categories.empty': 'Aucune catégorie dans cet espace.',
	'organization.categories.empty.link': 'Préparer les catégories',
	'organization.categories.close': 'Fermer',
	'organization.categories.refus.archivee': 'Cette catégorie est archivée : elle ne se pose plus.',
	'organization.categories.refus.forbidden': 'Vous ne pouvez pas modifier les catégories de cette organisation.',
	'organization.categories.refus.panne': 'La catégorie n’a pas pu être enregistrée. Réessayez.',
	'organization.comments.title': 'Commentaires',
	'organization.comments.error': 'Les commentaires n’ont pas pu être chargés',
	'organization.comments.empty': 'Aucun commentaire pour le moment.',
	'organization.comments.sansEffet':
		"Ce commentaire n'est plus le vôtre, ou vous ne modifiez plus cette organisation : rien n'a été modifié.",
	'organization.comments.refus.forbidden': 'Vous ne pouvez pas commenter cette organisation. Votre texte est conservé ci-dessus.',
	'organization.comments.mentions.refus.destinataire': 'cette personne ne peut pas lire cette organisation.',
	'organization.comments.mentions.empty': 'Personne d’autre n’est membre de cet espace.',
	'notifications.mention.organization': '{auteur} vous a mentionné à propos de {organisation}',
	'notifications.mention.organization.anonymous': 'Vous avez été mentionné à propos de {organisation}',
	'notifications.item.openOrganization': 'Ouvrir la fiche de {organisation}',
	// CRM-153 T4 — la liste : les catégories sous le nom, le filtre « Catégories » (docs/DESIGN_SYSTEM.md §5.107).
	'organizations.categories.aria': 'Catégories',
	'organizations.categories.more.aria': '{n} autres catégories : {noms}',
	'organizations.categories.more.aria.one': 'Une autre catégorie : {noms}',
	'organizations.filter.categories': 'Catégories',
	'organizations.filter.categories.count': 'Catégories ({nombre})',
	'organizations.filter.categories.legend': 'Organisations qui portent l’une de ces catégories',
	'organizations.filter.categories.loading': 'Chargement des catégories…',
	'organizations.filter.categories.error': 'Les catégories n’ont pas pu être lues.',
	'organizations.filter.categories.archived': '{nom} (archivée)',
	// INC-216 T2 — Réglages ▸ Fuseau horaire de l'espace (docs/SPEC-modeles-emails.md §8.6 ter ; docs/DESIGN_SYSTEM.md §5.117).
	'admin.settings.index.timezone': 'Fuseau horaire',
	'admin.settings.index.timezone.body': 'L’heure écrite dans les e-mails de cet espace.',
	'admin.timezone.title': 'Fuseau horaire de l’espace',
	'admin.timezone.intro':
		'Les dates et heures écrites dans les e-mails de cet espace — la prochaine action, les champs « date et heure » — suivent ce fuseau. Les dates affichées à l’écran restent celles de votre navigateur.',
	'admin.timezone.noworkspace': 'Aucun espace de travail n’est ouvert : le fuseau horaire appartient à un espace.',
	'admin.timezone.field': 'Fuseau horaire',
	'admin.timezone.now': 'Il est {heure} dans ce fuseau.',
	'admin.timezone.now.diff': 'Il est {heure} dans ce fuseau, contre {heureNavigateur} dans votre navigateur (écart : {ecart}).',
	'admin.timezone.save': 'Enregistrer',
	'admin.timezone.pending': 'Enregistrement…',
	'admin.timezone.saved': 'Fuseau enregistré : {fuseau}.',
	'admin.timezone.error.title': 'Le fuseau n’a pas pu être lu',
	'admin.timezone.refus.forbidden': 'Seul un administrateur de cet espace règle le fuseau.',
	'admin.timezone.refus.inconnu': 'Ce fuseau n’est pas reconnu. Choisissez-en un autre dans la liste.',
	'admin.timezone.refus.panne': 'Le fuseau n’a pas pu être enregistré. Réessayez.',
	'admin.timezone.region.Africa': 'Afrique',
	'admin.timezone.region.America': 'Amérique',
	'admin.timezone.region.Antarctica': 'Antarctique',
	'admin.timezone.region.Arctic': 'Arctique',
	'admin.timezone.region.Asia': 'Asie',
	'admin.timezone.region.Atlantic': 'Atlantique',
	'admin.timezone.region.Australia': 'Australie',
	'admin.timezone.region.Europe': 'Europe',
	'admin.timezone.region.Indian': 'Océan Indien',
	'admin.timezone.region.Pacific': 'Pacifique',
	// CRM-149 T3 — Réglages ▸ Prompts du connecteur (docs/SPEC-mcp.md §17.7 ; docs/DESIGN_SYSTEM.md §5.104).
	'admin.settings.index.mcpPrompts': 'Prompts du connecteur',
	'admin.settings.index.mcpPrompts.body':
		'Les parcours guidés que votre assistant propose : créer une affaire, faire le point, faire avancer…',
	'admin.mcpPrompts.title': 'Prompts du connecteur',
	'admin.mcpPrompts.intro':
		'Votre assistant (Claude, ChatGPT) propose ces textes depuis le connecteur MCP du CRM. Choisi, un prompt est inséré dans la conversation comme votre message.',
	'admin.mcpPrompts.noworkspace': "Aucun espace de travail n'est ouvert : les prompts appartiennent à un espace.",
	'admin.mcpPrompts.new': 'Nouveau prompt',
	'admin.mcpPrompts.saved': 'Prompt « {titre} » enregistré.',
	'admin.mcpPrompts.deleted': 'Prompt « {titre} » supprimé.',
	'admin.mcpPrompts.edit': 'Modifier',
	'admin.mcpPrompts.edit.aria': 'Modifier le prompt {titre}',
	'admin.mcpPrompts.delete': 'Supprimer',
	'admin.mcpPrompts.delete.aria': 'Supprimer le prompt {titre}',
	'admin.mcpPrompts.delete.confirm': 'Supprimer le prompt « {titre} » ?',
	'admin.mcpPrompts.delete.confirm.body': 'Il disparaît du connecteur pour tout l’espace. Il ne se restaure pas.',
	'admin.mcpPrompts.delete.confirm.action': 'Supprimer',
	'admin.mcpPrompts.error.title': 'Les prompts n’ont pas pu être chargés',
	'admin.mcpPrompts.empty.title': 'Aucun prompt.',
	'admin.mcpPrompts.empty.body': 'Ajoutez un parcours guidé pour votre assistant.',
	'admin.mcpPrompts.form.new': 'Nouveau prompt',
	'admin.mcpPrompts.form.edit': 'Modifier le prompt',
	'admin.mcpPrompts.field.title': 'Titre',
	'admin.mcpPrompts.field.key': 'Identifiant',
	'admin.mcpPrompts.field.key.help':
		'Lettres minuscules, chiffres et tirets. C’est le nom que l’assistant affiche, par exemple creer-une-affaire.',
	'admin.mcpPrompts.field.description': 'Description',
	'admin.mcpPrompts.field.description.help':
		'Une phrase qui dit à quoi sert le prompt. L’assistant et la personne la lisent dans la liste.',
	'admin.mcpPrompts.field.body': 'Texte du prompt',
	'admin.mcpPrompts.field.body.help':
		'Inséré dans la conversation comme le message de la personne. Décrivez les étapes et nommez les outils du connecteur (crm_search, crm_card_get…).',
	'admin.mcpPrompts.save': 'Enregistrer',
	'admin.mcpPrompts.pending': 'Enregistrement…',
	'admin.mcpPrompts.cancel': 'Annuler',
	'admin.mcpPrompts.refus.cle': 'Un prompt de cet espace porte déjà cet identifiant.',
	'admin.mcpPrompts.refus.forme':
		'Vérifiez la forme : identifiant en lettres minuscules, chiffres et tirets, de 2 à 40 caractères ; titre, description et texte non vides.',
	'admin.mcpPrompts.refus.forbidden': 'Réservé aux administrateurs de l’espace.',
	'admin.mcpPrompts.refus.sansEffet':
		"Rien n'a été modifié : vous n'avez plus le droit d'écrire sur ce prompt, ou il a disparu.",
	'admin.mcpPrompts.refus.panne': "L'enregistrement a échoué. Réessayez.",
	'admin.mcpPrompts.refus.suppression': 'La suppression a échoué. Réessayez.',
	'admin.settings.index.sequences.body':
		'Enchaîner plusieurs modèles à des délais choisis, pour relancer une affaire qui ne répond plus.',
	'admin.sequences.aria': 'Administration des séquences de relance',
	'admin.sequences.live.aria': 'Séquences de relance',
	'admin.sequences.noWorkspace.title': 'Aucun espace de travail',
	'admin.sequences.noWorkspace.body':
		'Les séquences de relance appartiennent à un espace de travail, et aucun n’est accessible.',
	'admin.sequences.error.title': 'Les séquences n’ont pas pu être chargées',
	'admin.sequences.error.body':
		'La liste des séquences de relance n’a pas pu être lue. Réessayez ; si le problème persiste, la pile est peut-être arrêtée.',
	'admin.sequences.error.retry': 'Réessayer',
	'admin.sequences.empty.title': 'Aucune séquence de relance',
	'admin.sequences.empty.body':
		'Une séquence enchaîne plusieurs modèles à des délais choisis. Elle s’arme depuis une affaire qui ne répond plus.',
	'admin.sequences.open': 'Nouvelle séquence',
	'admin.sequences.edit': 'Modifier',
	'admin.sequences.edit.aria': 'Modifier la séquence {sequence}',
	'admin.sequences.saved': 'Séquence enregistrée.',
	'admin.sequences.deleted': 'Séquence supprimée.',
	'admin.sequences.reordered': 'Ordre des paliers enregistré.',
	// LE COMPTE EST EN TOUTES LETTRES, ET L'ACCORD SE FAIT PAR CLÉ (§10) : « 1 paliers » serait faux.
	'admin.sequences.steps.none': 'aucun palier',
	'admin.sequences.steps.one': '1 palier',
	'admin.sequences.steps.many': '{compte} paliers',
	// La fiche — §13.6.
	'admin.sequences.form.title.new': 'Nouvelle séquence',
	'admin.sequences.form.title.edit': 'Modifier la séquence',
	'admin.sequences.field.name': 'Nom',
	'admin.sequences.save': 'Enregistrer',
	'admin.sequences.saving': 'Enregistrement…',
	'admin.sequences.cancel': 'Annuler',
	// La zone des paliers — §13.6.
	'admin.sequences.steps.title': 'Paliers',
	'admin.sequences.steps.help':
		'Chaque palier envoie un modèle après un délai compté depuis le palier précédent — le premier depuis l’armement.',
	'admin.sequences.steps.deferred': 'Enregistrez la séquence pour lui ajouter des paliers.',
	'admin.sequences.steps.empty':
		'Aucun palier. Une séquence sans palier n’envoie rien et ne peut pas être armée.',
	'admin.sequences.steps.error':
		'Les paliers n’ont pas pu être lus. Fermez la fiche et rouvrez-la pour réessayer.',
	'admin.sequences.steps.field.template': 'Modèle',
	'admin.sequences.steps.field.template.none': 'Choisissez un modèle',
	'admin.sequences.steps.field.delay': 'Délai (jours)',
	'admin.sequences.steps.add': 'Ajouter le palier',
	'admin.sequences.steps.added': 'Palier ajouté.',
	'admin.sequences.steps.removed': 'Palier retiré.',
	// Les noms accessibles NOMMENT le palier : deux flèches identiques répétées sur trois lignes ne
	// diraient pas ce que chacune déplace (§5.41).
	'admin.sequences.steps.up.aria': 'Monter le palier {palier}',
	'admin.sequences.steps.down.aria': 'Descendre le palier {palier}',
	'admin.sequences.steps.remove.aria': 'Retirer le palier {palier}',
	// Les refus — §13.7, dictionnaire fermé. Aucune phrase du serveur n'atteint l'écran.
	'admin.sequences.refusal.forbidden':
		'Vous ne pouvez pas écrire de séquence : cette action est réservée à l’administration et au développement commercial.',
	'admin.sequences.refusal.zeroLigne':
		'Aucune séquence n’a été enregistrée. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	'admin.sequences.refusal.name': 'Le nom doit faire de 1 à 120 caractères.',
	'admin.sequences.refusal.nameTaken': 'Ce nom est déjà employé par une autre séquence.',
	'admin.sequences.refusal.delay': 'Le délai doit faire de 1 à 365 jours.',
	'admin.sequences.refusal.position': 'Une séquence porte au plus 50 paliers.',
	'admin.sequences.refusal.positionTaken':
		'Un palier occupe déjà ce rang. Rechargez l’onglet pour repartir de l’état réel.',
	'admin.sequences.refusal.order':
		'L’ordre envoyé ne décrit plus cette séquence. Rechargez l’onglet pour repartir de l’état réel.',
	'admin.sequences.refusal.armed':
		'Cette séquence relance actuellement une affaire et ne peut pas être supprimée. Interrompez la relance depuis l’affaire, puis réessayez.',
	'admin.sequences.refusal.templateGone':
		'Ce modèle n’existe plus. Rechargez l’onglet pour repartir de l’état réel.',
	'admin.sequences.refusal.session': 'Votre session a expiré. Reconnectez-vous, puis réessayez.',
	'admin.sequences.refusal.network': 'La requête n’a pas abouti. Réessayez.',
	'admin.sequences.refusal.unknown': 'L’enregistrement a échoué.',
	'admin.sequences.reorder.refusal.zeroLigne':
		'Aucun palier n’a été réordonné. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	'admin.sequences.steps.refusal.zeroLigne':
		'Aucun palier n’a été ajouté. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	'admin.sequences.steps.remove.refusal.zeroLigne':
		'Aucun palier n’a été retiré. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',
	// L'aperçu des paliers sur un jeu d'exemple — `CRM-125`, docs/SPEC-modeles-emails.md §14.5.
	'admin.sequences.preview.step': 'Aperçu',
	'admin.sequences.preview.step.aria': 'Aperçu du palier {rang}',
	'admin.sequences.preview.sequence': 'Prévisualiser la séquence',
	'admin.sequences.preview.title': 'Aperçu de la séquence',
	'admin.sequences.preview.close': 'Fermer l’aperçu',
	'admin.sequences.preview.stepTitle': 'Palier {rang} · J+{delai} — J+{cumul} depuis l’armement',
	'admin.sequences.preview.notice':
		'Aperçu avec des données d’exemple : M. Dupont, ENTREPRISE INC, Projet exemple.',
	'admin.sequences.preview.identitySample':
		'Vous n’avez pas d’identité d’envoi par défaut : l’expéditeur est fictif.',
	'admin.sequences.preview.unreadable': 'Ce modèle n’est plus lisible.',
	'admin.sequences.preview.error': 'L’aperçu n’a pas pu être rendu.',
	'admin.sequences.preview.retry': 'Réessayer',
	// La suppression — §13.6. La confirmation NOMME la séquence, ANNONCE la cascade comptée depuis
	// la donnée déjà lue, et dit la règle qu'elle ne peut pas promettre — sans chiffre.
	'admin.sequences.delete': 'Supprimer cette séquence',
	'admin.sequences.delete.confirm.title': 'Supprimer « {sequence} » ?',
	'admin.sequences.delete.confirm.noSteps': 'Cette séquence ne porte aucun palier.',
	'admin.sequences.delete.confirm.oneStep': 'Son palier sera supprimé avec elle.',
	'admin.sequences.delete.confirm.manySteps': 'Ses {compte} paliers seront supprimés avec elle.',
	'admin.sequences.delete.confirm.armedRule':
		'Une séquence qui relance actuellement une affaire ne peut pas être supprimée.',
	'admin.sequences.delete.confirm.action': 'Supprimer définitivement',
	'admin.sequences.delete.cancel': 'Annuler',
	'admin.sequences.delete.refusal.zeroLigne':
		'Aucune séquence n’a été supprimée. Vos droits ont peut-être changé depuis l’ouverture : rechargez l’onglet.',

	// --- CRM-063 sous-tranche 4c : armer une relance depuis l'affaire ---------------------------
	// docs/SPEC-modeles-emails.md §13.8, docs/DESIGN_SYSTEM.md §5.42.
	'card.sequence.title': 'Relance automatique',
	'card.sequence.help':
		'Une séquence enchaîne plusieurs modèles à des délais choisis. Elle s’arrête dès qu’une réponse arrive.',
	'card.sequence.field.sequence': 'Séquence',
	'card.sequence.field.sequence.none': 'Choisissez une séquence',
	'card.sequence.field.identity': 'Adresse d’expédition',
	'card.sequence.field.identity.none': 'Choisissez une adresse',
	'card.sequence.arm': 'Armer la relance',
	'card.sequence.arming': 'Armement…',
	'card.sequence.armed': 'Relance armée.',
	'card.sequence.stop': 'Interrompre la relance',
	'card.sequence.stopping': 'Interruption…',
	'card.sequence.stopped': 'Relance interrompue.',
	'card.sequence.empty':
		'Aucune relance n’est armée sur cette affaire.',
	'card.sequence.noSequences':
		'Aucune séquence de relance n’est définie. Créez-en une dans les réglages.',
	'card.sequence.noIdentities':
		'Aucune adresse d’expédition ne vous est ouverte. Déclarez-en une dans les réglages.',
	'card.sequence.error':
		'L’état de la relance n’a pas pu être lu. Rechargez la page pour réessayer.',
	// L'état d'une inscription active — §13.8. AUCUNE DATE DE PROCHAIN ENVOI : la cadence glisse sur
	// l'envoi réel, et une échéance affichée serait fausse dès qu'un passage manquerait.
	'card.sequence.active.sequence': 'Séquence : {sequence}',
	'card.sequence.active.identity': 'Expédiée depuis {adresse}',
	'card.sequence.active.noStepSent': 'Aucun palier envoyé pour l’instant.',
	'card.sequence.active.lastStep': 'Palier {position} envoyé le {date}.',
	// Les refus de l'armement — §13.8, dictionnaire fermé et MESURÉ.
	'card.sequence.refusal.alreadyArmed':
		'Une relance est déjà armée sur cette affaire. Interrompez-la avant d’en armer une autre.',
	'card.sequence.refusal.notStalled':
		'Cette affaire n’a pas dépassé le seuil d’inactivité de son étape. Une relance ne s’arme que sur une affaire qui n’avance plus.',
	'card.sequence.refusal.emptySequence':
		'Cette séquence ne porte aucun palier et n’enverrait rien.',
	'card.sequence.refusal.unavailableSequence': 'Cette séquence n’est pas disponible.',
	// @spec CRM-157 (docs/BACKLOG.md) T2, docs/SPEC-mail-subsystem.md §33.2 bis, §33.3 — l'espace sans domaine, pour les relances
	'card.sequence.refusal.noDomain':
		'Aucune relance ne peut partir de cet espace pour l’instant : il n’a pas de domaine d’adresses d’affaire, et les réponses ne reviendraient nulle part. Un super-administrateur le règle dans Plateforme ▸ Espaces.',
	'card.sequence.stopped.noDomain':
		'La relance s’est arrêtée : l’espace n’a pas de domaine d’adresses d’affaire, et les réponses ne reviendraient nulle part. Réarmez-la une fois le domaine réglé.',
	'card.sequence.refusal.noAddress':
		'L’adresse de réponse de cette affaire ne se compose pas. Les réponses ne reviendraient nulle part.',
	'card.sequence.refusal.identity':
		'Vous ne pouvez pas expédier depuis cette adresse. Choisissez-en une autre.',
	'card.sequence.refusal.forbidden': 'Vous ne pouvez pas écrire au nom de cette affaire.',
	'card.sequence.refusal.session': 'Votre session a expiré. Reconnectez-vous, puis réessayez.',
	'card.sequence.refusal.network': 'La requête n’a pas abouti. Réessayez.',
	'card.sequence.refusal.unknown': 'L’armement a échoué.',
	'card.sequence.stop.refusal.stillActive':
		'La relance n’a pas été interrompue. Vos droits ont peut-être changé depuis l’ouverture : rechargez la page.',

	// --- Palette de recherche de l'en-tête — CRM-065 sous-tranche 2b ---------------------------
	// docs/SPEC-recherche.md §14 ; docs/DESIGN_SYSTEM.md §5.46.
	//
	// LE LIBELLÉ DU CHAMP EST VISUELLEMENT MASQUÉ, JAMAIS RETIRÉ (§12.3) : l'icône et la place
	// disent déjà ce qu'il est, et un libellé visible dans une ligne d'en-tête déjà dense
	// pousserait le titre de route hors du cadre (§12.2).
	'search.field.label': 'Rechercher dans le CRM',
	'search.field.placeholder': 'Rechercher…',
	'search.field.shortcut': 'Ctrl+K',
	'search.open': 'Ouvrir la recherche',
	'search.panel.aria': 'Résultats de la recherche',
	// AUCUNE CLÉ « Fermer » : le panneau n'a ni barre de titre ni commande de fermeture, et c'est
	// l'écart au §5.43 que le §5.46 motive — le champ reste rendu au-dessus de lui et EST son
	// ancre, là où la cloche disparaîtrait derrière son propre panneau.
	// L'ÉTAT D'ARRIVÉE N'EST PAS UN VIDE (§14.4) : la phrase dit ce que la recherche cherche,
	// plutôt que d'annoncer une absence que personne n'a demandée.
	'search.idle': 'Cherchez une affaire, un contact, une organisation, un commentaire ou un message.',
	'search.loading': 'Recherche en cours',
	'search.empty': 'Aucun résultat pour ce terme.',
	'search.error.title': 'Recherche indisponible',
	'search.error.body': 'La recherche n’a pas abouti.',
	'search.error.retry': 'Réessayer',
	// LA TRONCATURE EST ÉCRITE, jamais laissée à deviner (§14.2) — la règle du §5.43 et du §5.15.
	'search.truncated': '{compte} résultats affichés.',
	// LES CINQ FAMILLES SONT DES MOTS, jamais des icônes ni des teintes (§1, §9). Ce sont des
	// libellés de PRODUIT et non des données : la base rend un discriminant technique — `affaire`,
	// `commentaire` — que le §10 interdit de laisser atteindre l'écran.
	'search.family.affaire': 'Affaire',
	'search.family.contact': 'Contact',
	'search.family.organisation': 'Organisation',
	'search.family.commentaire': 'Commentaire',
	'search.family.message': 'Message',
	// UNE LIGNE SANS DESTINATION RESTE RENDUE, SANS LIEN (§13.4). La mention dit le fait, elle
	// n'en nomme pas la cause : les trois causes possibles sont indistinguables, et les
	// distinguer divulguerait ce que la RLS ferme.
	'search.result.unreachable': 'Objet non atteignable',
	'search.result.untitled': 'Sans titre',
	// CRM-097 T2 — l’assistant IA : créer un workflow par suggestion (docs/SPEC-ia.md §12, docs/DESIGN_SYSTEM.md §5.52).
	// Les guillemets des textes nouveaux portent des espaces INSÉCABLES (§5.51).
	'ia.action.creer': 'Créer avec l’IA',
	'ia.liste.titre': 'Suggestions de l’IA en revue',
	'ia.liste.creee': 'créée le {date}',
	'ia.liste.en_cours': 'génération en cours',
	'ia.liste.echec': 'dernière génération échouée',
	'ia.panneau.titre': 'Suggestion de l’IA',
	'ia.panneau.principe': 'Suggestion — rien n’est créé avant « Accepter »',
	'ia.panneau.demande': 'Demande',
	'ia.panneau.chargement': 'Lecture de la suggestion',
	'ia.panneau.erreur.titre': 'Suggestion illisible',
	'ia.panneau.erreur.corps': 'La suggestion n’a pas pu être lue.',
	'ia.panneau.introuvable.titre': 'Suggestion introuvable',
	'ia.panneau.introuvable.corps': 'Elle a pu être décidée par un autre administrateur.',
	'ia.panneau.acceptee': 'Cette suggestion a été acceptée.',
	'ia.panneau.abandonnee': 'Cette suggestion a été abandonnée.',
	'ia.panneau.sans_revision': 'Aucune proposition n’a encore été rendue.',
	'ia.demande.titre': 'Créer un workflow avec l’IA',
	'ia.demande.champ': 'Décrivez le workflow',
	'ia.demande.aide': 'Ses étapes, ses issues, les informations à saisir sur une affaire. 4 000 caractères au plus.',
	'ia.demande.donnees': 'Le texte est envoyé au serveur d’IA de LeLabs : n’y collez aucune donnée personnelle.',
	'ia.demande.generer': 'Générer la suggestion',
	'ia.etat.indisponible': 'L’assistant est indisponible : {raison}. Les gestes manuels restent entiers.',
	'ia.etat.illisible': 'L’état de l’assistant n’a pas pu être lu.',
	'ia.etat.raison.cle_absente': 'il n’est pas configuré',
	'ia.etat.raison.serveur_injoignable': 'son serveur ne répond pas',
	'ia.etat.raison.cle_refusee': 'son serveur refuse sa clé',
	'ia.etat.raison.modele_absent': 'son modèle n’est pas servi',
	// L’OPÉRATION EST LONGUE ET ELLE LE DIT (§6) ; le temps écoulé vit hors de la région vivante.
	'ia.generation.creation': 'L’assistant prépare une proposition — environ une demi-minute.',
	'ia.generation.revue': 'L’assistant revoit la proposition — environ une demi-minute.',
	'ia.generation.ecoule': 'Temps écoulé : {secondes} s',
	'ia.generation.en_vol': 'Une génération est en cours depuis {heure}.',
	'ia.action.relire': 'Relire',
	'ia.action.reessayer': 'Réessayer',
	'ia.echec.titre': 'La dernière génération a échoué',
	'ia.echec.delai_depasse': 'L’assistant n’a pas répondu à temps.',
	'ia.echec.serveur_injoignable': 'L’assistant ne répond pas.',
	'ia.echec.cle_refusee': 'L’assistant est mal configuré : son serveur refuse sa clé.',
	'ia.echec.reponse_invalide': 'L’assistant a rendu une réponse inutilisable.',
	'ia.issue.sans_suite': 'La suggestion a été décidée pendant la génération : rien n’a été ajouté.',
	'ia.issue.coupee': 'La connexion a été coupée avant la fin de la génération.',
	'ia.refus.demande_invalide': 'La demande est vide ou dépasse 4 000 caractères.',
	'ia.refus.consigne_invalide': 'La consigne est vide ou dépasse 4 000 caractères.',
	'ia.refus.session': 'Votre session a expiré : reconnectez-vous.',
	'ia.refus.refuse': 'L’assistant est réservé aux administrateurs de l’espace de travail.',
	'ia.refus.indisponible': 'L’assistant est indisponible : {raison}.',
	'ia.refus.indisponible.sans_raison': 'L’assistant est indisponible.',
	'ia.refus.introuvable': 'Cette suggestion est introuvable.',
	'ia.refus.figee': 'Cette suggestion a déjà été décidée.',
	'ia.refus.en_cours': 'Une génération est en cours pour cette suggestion.',
	'ia.refus.reseau': 'L’assistant ne répond pas. Vérifiez la connexion, puis réessayez.',
	'ia.refus.inconnu': 'La demande n’a pas abouti.',
	'ia.refus.mal_formee': 'La correction n’a pas la forme d’une proposition.',
	'ia.refus.panne': 'L’enregistrement n’a pas abouti. Réessayez.',
	'ia.refus.aucune_revision': 'Il n’y a encore rien à accepter.',
	'ia.refus.non_conforme': 'La proposition n’est plus conforme : relisez ses défauts.',
	'ia.refus.non_conforme.un': 'La proposition porte 1 défaut : corrigez-le avant d’accepter.',
	'ia.refus.non_conforme.plusieurs': 'La proposition porte {nombre} défauts : corrigez-les avant d’accepter.',
	'ia.refus.sans_effet': 'L’abandon n’a pas été pris en compte.',
	// LE COMPTE EST EN TOUTES LETTRES ET PAR CLÉ (§10) : « 1 défauts » est faux.
	'ia.defauts.titre.un': '1 défaut empêche l’acceptation',
	'ia.defauts.titre.plusieurs': '{nombre} défauts empêchent l’acceptation',
	'ia.defaut.nom_absent': 'Le workflow n’a pas de nom.',
	'ia.defaut.cle_invalide': 'La clé « {key} » n’a pas la forme d’une clé : minuscules, chiffres et tirets.',
	'ia.defaut.noeud_en_double': 'Le nœud « {key} » est déclaré deux fois.',
	'ia.defaut.noeud_deja_au_catalogue': 'Le nœud « {key} » existe déjà au catalogue : utilisez-le sans le redéclarer.',
	'ia.defaut.noeud_archive': 'Le nœud « {key} » est archivé au catalogue : restaurez-le, ou retirez l’étape.',
	'ia.defaut.libelle_absent': '« {key} » n’a pas de libellé.',
	'ia.defaut.nature_invalide': 'La nature « {nature} » du nœud « {key} » n’existe pas.',
	'ia.defaut.probabilite_invalide': 'La probabilité du nœud « {key} » doit être comprise entre 0 et 100.',
	'ia.defaut.noeud_inutilise': 'Le nœud « {key} » n’est visé par aucune étape.',
	'ia.defaut.aucune_etape': 'Le workflow n’a aucune étape.',
	'ia.defaut.etape_en_double': 'Deux étapes visent le nœud « {key} ».',
	'ia.defaut.noeud_inconnu': 'L’étape « {key} » vise un nœud ni proposé ni au catalogue.',
	'ia.defaut.etape_initiale': 'Il faut exactement une étape initiale ; la proposition en a {count}.',
	'ia.defaut.transition_etape_absente': 'La transition « {from} » vers « {to} » touche une étape absente.',
	'ia.defaut.transition_boucle': 'Une transition mène de « {key} » à elle-même.',
	'ia.defaut.transition_en_double': 'La transition « {from} » vers « {to} » est déclarée deux fois.',
	'ia.defaut.transition_sans_libelle': 'La transition « {from} » vers « {to} » n’a pas de libellé.',
	'ia.defaut.champ_en_double': 'Le champ « {key} » est déclaré deux fois.',
	// `CRM-113` (docs/SPEC-ia.md §14.5, docs/DESIGN_SYSTEM.md §5.52 bis) : l'information native nommée par un mot traduit.
	// `CRM-113` T5 (décision 679) : les deux codes nouveaux écrivent `key` dans leur enveloppe, les codes antérieurs `cle`.
	'ia.defaut.native_field': 'Le champ « {key} » reprend {native}, déjà porté par l’affaire : retirez-le ou renommez-le.',
	'ia.defaut.step_probability_invalid': 'La probabilité de l’étape « {key} » doit être comprise entre 0 et 100.',
	'ia.natif.title': 'le titre',
	'ia.natif.description': 'la description',
	'ia.natif.owner': 'le responsable',
	'ia.natif.amount': 'le montant',
	'ia.natif.currency': 'la devise',
	'ia.natif.probability': 'la probabilité',
	'ia.natif.next_action': 'la prochaine action',
	'ia.natif.next_action_at': 'l’échéance',
	'ia.natif.contacts': 'les contacts',
	'ia.natif.organization': 'l’organisation',
	'ia.natif.inconnu': 'une information de l’affaire',
	'ia.defaut.type_inconnu': 'Le type « {type} » du champ « {key} » n’existe pas.',
	'ia.defaut.choix_requis': 'La liste « {key} » n’a aucun choix.',
	'ia.defaut.choix_invalide': 'Le choix « {options} » de la liste « {key} » ne donne pas de clé unique.',
	'ia.defaut.devise_requise': 'Le montant « {key} » n’a pas de devise de trois lettres capitales.',
	'ia.defaut.regle_champ_absent': 'Une règle vise le champ absent « {key} ».',
	'ia.defaut.regle_etape_absente': 'Une règle vise l’étape absente « {key} ».',
	'ia.defaut.regle_en_double': 'Deux règles visent le champ « {field} » à l’étape « {step} ».',
	'ia.defaut.visibilite_invalide': 'La visibilité « {visibility} » n’existe pas.',
	'ia.defaut.exigence_transition_absente': 'Une exigence vise la transition absente « {from} » vers « {to} ».',
	'ia.defaut.exigence_champ_absent': 'Une exigence vise le champ absent « {key} ».',
	'ia.defaut.exigence_en_double': 'L’exigence du champ « {field} » sur « {from} » vers « {to} » est déclarée deux fois.',
	'ia.defaut.exigence_champ_commun_absent': 'Une exigence vise « {key} », qui n’est pas un champ commun actif de l’espace.',
	'ia.defaut.exigence_commune_transition_absente': 'Une exigence de champ commun vise la transition absente « {from} » vers « {to} ».',
	'ia.defaut.exigence_commune_en_double': 'L’exigence du champ commun « {field} » sur « {from} » vers « {to} » est déclarée deux fois.',
	// `CRM-112` T7 (docs/SPEC-ia.md §14.11, docs/DESIGN_SYSTEM.md §5.52 ter, décision 851) : le champ de l’affaire repris.
	'ia.defaut.common_field': 'Le champ « {key} » reprend le champ de l’affaire « {libelleCommun} », déjà porté par toute affaire de l’espace : retirez-le ou renommez-le.',
	// `CRM-097` T3 — les cinq défauts d'une modification (docs/SPEC-ia.md §13.3).
	'ia.defaut.type_non_modifiable': 'Le type du champ « {key} » ne se modifie pas : il reste celui du champ existant.',
	'ia.defaut.remappage_requis': 'Affaires sans destination : l’étape retirée « {key} » en porte {cards}.',
	'ia.defaut.remappage_origine_inconnue': 'Un remappage part de « {key} », qui n’est pas une étape retirée.',
	'ia.defaut.remappage_cible_absente': 'Les affaires de « {from} » vont vers « {to} », absente du workflow proposé.',
	'ia.defaut.remappage_en_double': 'Deux remappages partent de « {key} ».',
	'ia.defaut.inconnu': 'Défaut « {code} ».',
	'ia.apercu.nom': 'Nom du workflow',
	'ia.apercu.etapes': 'Étapes',
	'ia.apercu.etapes.vide': 'Aucune étape proposée.',
	'ia.apercu.noeud.nouveau': 'Nouveau nœud',
	'ia.apercu.noeud.catalogue': 'Du catalogue',
	'ia.apercu.noeud.inconnu': 'Nœud inconnu',
	'ia.apercu.initiale': 'Initiale',
	'ia.apercu.initiale.choisir': 'Étape initiale : {etape}',
	'ia.apercu.libelle': 'Libellé',
	'ia.apercu.libelle.de': 'Libellé de {objet}',
	'ia.apercu.nature': 'Nature de {etape}',
	'ia.apercu.probabilite_noeud': 'Probabilité du nœud {etape}, en %',
	// `CRM-113` T3 (docs/DESIGN_SYSTEM.md §5.52 bis) : le nom et la probabilité de l'ÉTAPE, distincts de ceux de son nœud.
	'ia.apercu.libelle_noeud': 'Libellé du nœud {etape}',
	'ia.apercu.nom_etape': 'Nom de l’étape {etape}',
	'ia.apercu.probabilite_etape': 'Probabilité de l’étape {etape}, en %',
	'ia.apercu.probabilite_noeud.visible': 'Probabilité du nœud',
	'ia.apercu.probabilite_etape.visible': 'Probabilité de l’étape',
	'ia.apercu.utiliser_catalogue': 'Utiliser le nœud du catalogue',
	'ia.apercu.retirer_etape': 'Retirer l’étape {etape}',
	'ia.apercu.transitions': 'Transitions',
	'ia.apercu.transitions.vide': 'Aucune transition proposée.',
	'ia.apercu.sorties.vide': 'Aucune sortie : cette étape est un cul-de-sac.',
	'ia.apercu.depuis': 'Depuis {etape}',
	'ia.apercu.vers': 'Vers {etape}',
	'ia.apercu.motif': 'Motif exigé',
	'ia.apercu.motif.de': 'Motif exigé de {de} vers {vers}',
	'ia.apercu.libelle.transition': 'Libellé de la transition de {de} vers {vers}',
	'ia.apercu.retirer_transition': 'Retirer la transition de {de} vers {vers}',
	'ia.apercu.ajouter_transition': 'Ajouter une transition',
	'ia.apercu.transition.depart': 'Départ',
	'ia.apercu.transition.arrivee': 'Arrivée',
	'ia.apercu.transition.choisir': 'Choisir une étape',
	'ia.apercu.transition.ajouter': 'Ajouter',
	'ia.apercu.champs': 'Champs',
	'ia.apercu.champs.vide': 'Aucun champ proposé.',
	'ia.apercu.type': 'Type de {champ}',
	'ia.apercu.choix': 'Choix de {champ}',
	'ia.apercu.choix.libelle': 'Choix {rang} de {champ}',
	'ia.apercu.choix.ajouter': 'Ajouter un choix',
	'ia.apercu.choix.retirer': 'Retirer le choix {rang} de {champ}',
	'ia.apercu.devise': 'Devise de {champ}',
	'ia.apercu.aide': 'Aide de {champ}',
	'ia.apercu.retirer_champ': 'Retirer le champ {champ}',
	'ia.apercu.regles': 'Visibilité des champs',
	'ia.apercu.regles.vide': 'Aucune règle de visibilité proposée.',
	'ia.apercu.regle': '{champ} à l’étape {etape}',
	'ia.apercu.regle.visibilite': 'Visibilité de {champ} à l’étape {etape}',
	'ia.apercu.retirer_regle': 'Retirer la règle de {champ} à l’étape {etape}',
	'ia.apercu.exigences': 'Exigences de transition',
	'ia.apercu.exigences.vide': 'Aucune exigence proposée.',
	'ia.apercu.exigence': '{de} vers {vers} exige {champ}',
	'ia.apercu.retirer_exigence': 'Retirer l’exigence de {champ} de {de} vers {vers}',
	// `CRM-112` T2.d.3 — les champs communs exigés (docs/DESIGN_SYSTEM.md §5.52 ter).
	'ia.apercu.exigences_communes': 'Champs communs exigés',
	'ia.apercu.exigences_communes.aide': 'Ces champs sont définis pour tout l’espace, dans Réglages : l’assistant les exige sans les créer.',
	'ia.apercu.exigences_communes.vide': 'Aucun champ commun exigé.',
	'ia.apercu.exigences_communes.lecture': 'Les libellés des champs communs n’ont pas pu être lus : leurs clés sont affichées.',
	'ia.apercu.exigences_communes.archive': 'Archivé',
	'ia.apercu.exigence_commune': '{de} vers {vers} exige le champ commun {champ}',
	'ia.apercu.retirer_exigence_commune': 'Retirer l’exigence du champ commun {champ} de {de} vers {vers}',
	'ia.apercu.modifie': 'Modifications non enregistrées',
	'ia.consigne.champ': 'Consigne pour l’IA',
	'ia.consigne.aide': 'Ce que l’IA doit changer. Elle revoit la proposition telle qu’elle est affichée.',
	'ia.action.revoir': 'Revoir avec l’IA',
	'ia.action.accepter': 'Accepter et créer le workflow',
	'ia.action.accepter.encours': 'Acceptation…',
	'ia.action.enregistrer': 'Enregistrer la correction',
	'ia.action.enregistrer.encours': 'Enregistrement…',
	'ia.action.retablir': 'Rétablir',
	'ia.action.abandonner': 'Abandonner la suggestion',
	'ia.accepter.bloque': 'Corrigez les défauts, à la main ou par une revue, avant d’accepter.',
	'ia.abandon.question': 'Abandonner la suggestion « {demande} » ?',
	'ia.abandon.corps': 'Elle restera dans l’historique, et ne pourra plus être revue ni acceptée. Rien n’a été créé.',
	'ia.abandon.confirmer': 'Abandonner',
	'ia.abandon.garder': 'Garder la suggestion',
	'ia.historique.titre.un': 'Historique — 1 révision',
	'ia.historique.titre.plusieurs': 'Historique — {nombre} révisions',
	'ia.historique.revision': 'Révision {numero}',
	'ia.historique.origine.ia': 'Proposée par l’IA',
	'ia.historique.origine.correction': 'Corrigée à la main',
	'ia.historique.defauts.zero': 'aucun défaut',
	'ia.historique.defauts.un': '1 défaut',
	'ia.historique.defauts.plusieurs': '{nombre} défauts',
	'ia.annonce.prete.zero': 'Suggestion prête, sans défaut.',
	'ia.annonce.prete.un': 'Suggestion prête, avec 1 défaut.',
	'ia.annonce.prete.plusieurs': 'Suggestion prête, avec {nombre} défauts.',
	'ia.annonce.correction.zero': 'Correction enregistrée, sans défaut.',
	'ia.annonce.correction.un': 'Correction enregistrée, avec 1 défaut.',
	'ia.annonce.correction.plusieurs': 'Correction enregistrée, avec {nombre} défauts.',
	'ia.annonce.acceptee': 'Workflow « {nom} » créé depuis la suggestion de l’IA.',
	'ia.annonce.abandonnee': 'Suggestion abandonnée.',
	'ia.annonce.retablie': 'Révision rétablie.',
	// CE QU’UN RETRAIT EMPORTE EST ANNONCÉ (§5.52) ; les comptes sont écrits après leur nom pour ne pas accorder.
	'ia.annonce.retrait.etape': 'Étape {etape} retirée. Retirées avec elle — transitions : {transitions}, règles : {regles}, exigences : {exigences}.',
	'ia.annonce.retrait.transition': 'Transition retirée. Exigences retirées avec elle : {exigences}.',
	'ia.annonce.retrait.champ': 'Champ {champ} retiré. Retirées avec lui — règles : {regles}, exigences : {exigences}.',
	'ia.annonce.retrait.regle': 'Règle retirée.',
	'ia.annonce.retrait.exigence': 'Exigence retirée.',
	'ia.annonce.noeud_catalogue': 'L’étape « {etape} » vise désormais le nœud du catalogue.',
	'ia.annonce.noeud_catalogue.nom_garde': 'L’étape vise le nœud « {etape} » du catalogue et garde son nom « {nom} ».',
	// `CRM-097` T3.c — faire évoluer un workflow existant (docs/DESIGN_SYSTEM.md §5.53, docs/SPEC-ia.md §13.6).
	'ia.action.suggerer': 'Suggérer',
	'ia.suggerer.etapes': 'Suggérer des étapes pour « {workflow} »',
	'ia.suggerer.transitions': 'Suggérer des transitions pour « {workflow} »',
	'ia.suggerer.champs': 'Suggérer des champs pour « {workflow} »',
	'ia.modification.titre.etapes': 'Faire évoluer les étapes de « {workflow} »',
	'ia.modification.titre.transitions': 'Faire évoluer les transitions de « {workflow} »',
	'ia.modification.titre.champs': 'Faire évoluer les champs de « {workflow} »',
	'ia.modification.principe': 'Suggestion — rien ne change avant « Accepter »',
	'ia.modification.champ': 'Décrivez ce qui doit changer',
	'ia.modification.aide':
		'L’IA reçoit le workflow tel qu’il est et le nombre d’affaires de chaque étape — rien d’autre des affaires. 4 000 caractères au plus.',
	'ia.liste.workflow.titre': 'Suggestions de l’IA pour ce workflow',
	'ia.vivant.chargement': 'Lecture du workflow actuel',
	'ia.vivant.erreur': 'Le workflow actuel n’a pas pu être lu : ce que la suggestion change n’est pas affiché.',
	'ia.vivant.introuvable': 'Le workflow que cette suggestion fait évoluer n’est plus lisible.',
	'ia.differentiel.titre': 'Ce qui change',
	'ia.differentiel.aucun': 'La suggestion ne change rien au workflow.',
	'ia.differentiel.workflow': 'Workflow',
	'ia.differentiel.nom_workflow': 'Nom du workflow',
	'ia.differentiel.retire_archive': 'Retiré — archivé',
	'ia.differentiel.oui': 'oui',
	'ia.differentiel.non': 'non',
	'ia.differentiel.attribut.nom': 'Nom',
	'ia.differentiel.attribut.initiale': 'Étape initiale',
	'ia.differentiel.attribut.rang': 'Rang',
	'ia.differentiel.attribut.nom_etape': 'Nom de l’étape',
	'ia.differentiel.attribut.probabilite': 'Probabilité',
	'ia.differentiel.pourcentage': '{valeur} %',
	'ia.differentiel.attribut.libelle': 'Libellé',
	'ia.differentiel.attribut.commentaire_requis': 'Motif exigé',
	'ia.differentiel.attribut.type': 'Type',
	'ia.differentiel.attribut.choix': 'Choix',
	'ia.differentiel.attribut.devise': 'Devise',
	'ia.differentiel.attribut.aide': 'Aide',
	'ia.differentiel.attribut.visibilite': 'Visibilité',
	'ia.apercu.transition.nom': '{de} vers {vers}',
	'ia.apercu.libelle.arrivee': 'Libellé de l’étape d’arrivée',
	'ia.apercu.type.fixe': 'Type : {type}',
	'ia.remappage.titre': 'Où vont les affaires des étapes retirées',
	'ia.remappage.affaires.un': '1 affaire',
	'ia.remappage.affaires.plusieurs': '{nombre} affaires',
	'ia.remappage.destination': 'Destination',
	'ia.remappage.destination.de': 'Destination des affaires de {etape}',
	'ia.remappage.aucune': 'Aucune destination',
	'ia.action.accepter.modification': 'Accepter et faire évoluer le workflow',
	'ia.annonce.modifiee': 'Workflow « {nom} » modifié depuis la suggestion de l’IA. Point de retour : version {version}.',
	'ia.annonce.modifiee.sans_version': 'Workflow « {nom} » modifié depuis la suggestion de l’IA.',
	'ia.refus.workflow_modifie':
		'Le workflow a changé depuis cette suggestion : elle ne peut plus être acceptée. Abandonnez-la, puis demandez une nouvelle suggestion sur le workflow tel qu’il est.',
	'ia.refus.workflow_archive': 'Ce workflow a été archivé : la suggestion ne peut plus s’appliquer.',
	'ia.refus.workflow_introuvable': 'Ce workflow est introuvable.',
	// `CRM-098` T2 — l'écran « Temps » (docs/SPEC-temps.md §7, docs/DESIGN_SYSTEM.md §5.54).
	'time.noworkspace.title': 'Aucun espace de travail',
	'time.noworkspace.body': 'La saisie de temps se fait dans un espace de travail : ouvrez une session dans un espace pour saisir votre temps.',
	'time.empty.title': 'Aucun track à afficher',
	'time.empty.body': 'Le temps se saisit sur les tracks, les channels et les affaires que vous lisez. Aucun track ne vous est ouvert pour l’instant.',
	'time.for.label': 'Saisir pour',
	'time.for.me': 'Moi-même',
	'time.for.banner': 'Vous saisissez le temps de {nom}.',
	'time.week.label': 'Semaine du {debut} au {fin}',
	'time.week.previous': 'Semaine précédente',
	'time.week.next': 'Semaine suivante',
	'time.week.current': 'Cette semaine',
	'time.matrix.caption': 'Temps passé par cible et par jour de la semaine',
	'time.matrix.target': 'Track, channel ou affaire',
	'time.matrix.total': 'Total',
	'time.matrix.dayTotal': 'Total du jour',
	// `CRM-161` T3.d (§16.9.2) — la grille de tous les espaces : la note des totaux, et le groupe d'une ligne sans espace connu.
	'time.matrix.spacesNote': 'Le total de chaque jour compte tous vos espaces : la journée est de 7 heures au plus, espaces confondus.',
	'time.matrix.noSpace': 'Autres lignes',
	'time.hours.short': 'En heures',
	'time.hours.toggle': 'Saisir le {jour} en heures',
	'time.hours.locked': 'Le {jour} reste en heures : des saisies de ce jour ne tombent pas sur un quart.',
	'time.foot.quarters': '{n} / 4 quarts',
	'time.foot.hours': '{duree} / 7 h',
	'time.duration.h': '{h} h',
	'time.duration.hm': '{h} h {m}',
	'time.duration.m': '{m} min',
	'time.duration.d': '{j} j',
	'time.duration.dh': '{j} j {h} h',
	'time.duration.dhm': '{j} j {h} h {m}',
	'time.cell.aria': '{cible}, {jour}',
	'time.cell.saved': 'Temps enregistré pour {cible}.',
	'time.cell.invalid.format': 'Saisissez un nombre.',
	'time.cell.invalid.quarter': 'Un nombre entier de quarts, de 0 à 4.',
	'time.cell.invalid.step': 'Au quart d’heure : 0,25, 0,5, 0,75…',
	'time.cell.invalid.bound': 'Une journée compte 7 heures au plus.',
	'time.cell.refused.cap': 'Cette valeur dépasserait la journée de 7 heures.',
	'time.cell.refused.forbidden': 'Vous ne pouvez pas saisir de temps sur cette cible.',
	'time.cell.refused.conflict': 'Cette cellule vient d’être modifiée ailleurs : rechargez la semaine.',
	'time.cell.refused.network': 'Le serveur ne répond pas : la valeur n’est pas enregistrée.',
	'time.cell.refused.unknown': 'La valeur n’a pas pu être enregistrée.',
	'time.add.label': 'Ajouter une affaire',
	'time.add.placeholder': 'Titre de l’affaire',
	'time.add.none': 'Aucune affaire ne correspond.',
	'time.add.done': '« {titre} » ajoutée à la matrice.',
	'time.live.aria': 'Annonces de la saisie de temps',
	// `CRM-098` T3 — les onglets de l'écran « Temps » et le rapport mensuel (docs/SPEC-temps.md §7.3).
	'time.tabs.aria': 'Vues du temps',
	'time.tabs.entry': 'Saisie',
	'time.tabs.report': 'Rapport mensuel',
	'time.amount': '{montant} {devise}',
	'time.month.previous': 'Mois précédent',
	'time.month.next': 'Mois suivant',
	'time.month.current': 'Ce mois-ci',
	'time.report.person': 'Personne',
	'time.report.team': 'Toute l’équipe',
	'time.report.empty.title': 'Aucun temps saisi en {mois}',
	'time.report.empty.body': 'Le rapport reprend le temps saisi dans l’onglet « Saisie », valorisé par le coût du personnel.',
	'time.report.unvalued': 'non valorisé',
	'time.report.unvaluedPart': 'dont {duree} non valorisé',
	'time.report.unnamed': 'Cible non lisible',
	'time.report.unnamedPerson': 'Personne sans nom lisible',
	'time.report.time': 'Temps',
	'time.report.cost': 'Coût',
	'time.report.total': 'Total',
	// `CRM-111` T4.2 (docs/DESIGN_SYSTEM.md §5.54, « La saisie partagée ») : la marque et la mention d'une saisie partagée.
	'time.report.shared': 'partagée',
	'time.report.shared.path': '{track} › {channel}',
	'time.report.shared.aria':
		'Saisie partagée : cette affaire est rattachée à plusieurs channels ; son temps paraît sous chacun et ne compte qu’une fois dans le total',
	'time.report.shared.note': 'Une saisie sur une affaire rattachée à plusieurs channels paraît sous chacun ; le total ne la compte qu’une fois.',
	// `CRM-098` T3 — Réglages ▸ « Coût du personnel » (docs/SPEC-temps.md §7.4).
	'admin.settings.index.staffCost': 'Coût du personnel',
	'admin.settings.index.staffCost.body': 'Le coût d’un quart de journée de chacun, versionné par date d’effet, qui valorise le temps saisi.',
	'staffCost.title': 'Coût du personnel',
	'staffCost.intro': 'Le coût d’un quart de journée (1 h 45) de chaque personne. Augmenter quelqu’un, c’est créer une version : elle vaut à partir de sa date d’effet, et le temps déjà passé garde l’ancien coût.',
	'staffCost.noworkspace.body': 'Le coût du personnel se règle dans un espace de travail.',
	'staffCost.forbidden.title': 'Réservé aux administrateurs',
	'staffCost.forbidden.body': 'Seuls les administrateurs de l’espace règlent le coût du personnel. Vous voyez votre propre coût dans le rapport mensuel de l’écran « Temps ».',
	'staffCost.empty.title': 'Aucune personne dans l’espace',
	'staffCost.empty.body': 'Les membres de l’espace paraîtront ici.',
	'staffCost.perQuarter': '{montant} {devise} par quart',
	'staffCost.none': 'Aucun coût défini',
	'staffCost.next': '{cout} à partir du {date}',
	'staffCost.from': '{cout}, à partir du {date}',
	'staffCost.inForce': 'En vigueur',
	'staffCost.past': 'Remplacée',
	'staffCost.add': 'Nouvelle version',
	'staffCost.history': 'Historique',
	'staffCost.form.amount': 'Coût par quart',
	'staffCost.form.currency': 'Devise',
	'staffCost.form.date': 'Date d’effet',
	'staffCost.form.submit': 'Enregistrer la version',
	'staffCost.form.cancel': 'Annuler',
	'staffCost.form.hint': 'À partir d’aujourd’hui au plus tôt : une version ne prend jamais effet dans le passé.',
	'staffCost.form.firstHint': 'Première version : elle peut porter une date passée, pour valoriser le temps déjà saisi.',
	// `CRM-107` T2 — le calculateur du coût par quart (docs/SPEC-temps.md §7.4 bis).
	'staffCost.calc.toggle': 'Calculer depuis le coût mensuel',
	'staffCost.calc.legend': 'Calcul du coût par quart',
	'staffCost.calc.gross': 'Salaire brut mensuel ({devise})',
	'staffCost.calc.charges': 'Charges sociales (% du brut)',
	'staffCost.calc.fees': 'Frais de gestion par mois ({devise})',
	'staffCost.calc.benefits': 'Avantages par mois ({devise})',
	'staffCost.calc.days': 'Jours travaillés par an',
	'staffCost.calc.monthly': 'Coût mensuel complet : {montant} {devise}',
	'staffCost.calc.quarter': 'Coût par quart : {montant} {devise}',
	'staffCost.calc.missingGross': 'Saisissez le salaire brut pour calculer.',
	'staffCost.calc.formula': 'Coût mensuel × 12 ÷ ({jours} jours × 4 quarts)',
	'staffCost.calc.use': 'Utiliser ce coût',
	'staffCost.calc.used': 'Coût par quart rempli.',
	'staffCost.calc.invalid.format': 'Saisissez un nombre positif, par exemple 3 000,50.',
	'staffCost.calc.invalid.percent': 'Entre 0 et 100 %.',
	'staffCost.calc.invalid.days': 'Entre 1 et 366 jours.',
	'staffCost.calc.invalid.integer': 'Un nombre entier de jours.',
	'staffCost.invalid.amount': 'Saisissez un coût, par exemple 120 ou 120,50.',
	'staffCost.created': 'Nouvelle version enregistrée pour {nom}.',
	'staffCost.deleted': 'Version programmée retirée pour {nom}.',
	'staffCost.delete.aria': 'Retirer la version du {date}',
	'staffCost.delete.confirm': 'Retirer la version de {nom} : {cout} à partir du {date} ?',
	'staffCost.delete.action': 'Retirer la version',
	'staffCost.refused.retroactive': 'Une version ne prend pas effet dans le passé : choisissez aujourd’hui ou une date future.',
	'staffCost.refused.inForce': 'Cette version est déjà en vigueur : elle ne se retire plus.',
	'staffCost.refused.duplicate': 'Une version existe déjà à cette date pour cette personne.',
	'staffCost.refused.outside': 'Cette personne n’appartient pas à l’espace.',
	'staffCost.refused.shape': 'Le coût doit être positif ou nul, et la devise un code de trois lettres (EUR, CHF…).',
	'staffCost.refused.forbidden': 'Seuls les administrateurs règlent le coût du personnel.',
	'staffCost.refused.network': 'Le serveur ne répond pas : rien n’a été enregistré.',
	'staffCost.refused.unknown': 'L’opération n’a pas abouti.',
	'staffCost.live.aria': 'Annonces du coût du personnel',
	// `CRM-098` T3 — la série « Personnel » (docs/SPEC-temps.md §7.5).
	'personnel.scope.mine': 'Votre temps',
	'personnel.scope.team': 'Le temps de toute l’équipe',
	'personnel.track.title': 'Coût du personnel',
	'personnel.track.channel': 'Channel',
	'personnel.track.direct': 'Le track lui-même',
	'personnel.track.empty': 'Aucun temps saisi sur ce track en {mois}.',
	'personnel.card.title': 'Temps passé',
	'personnel.card.empty': 'Aucun temps saisi sur cette affaire.',
	'personnel.error': 'Le temps passé n’a pas pu être lu.',
	// `CRM-106` T2 — la bande de la semaine dans la fiche d'une affaire (docs/SPEC-temps.md §7.6).
	'personnel.card.week.title': 'Votre semaine',
	'personnel.card.week.open': 'Ouvrir dans Temps',
	'personnel.card.week.caption': 'Votre temps sur {titre}, jour par jour',
	'personnel.card.week.dayTotal': 'Total de la journée, toutes cibles',
	'personnel.card.week.hoursHint': 'Cochez la case sous un jour pour le saisir en heures.',
	'personnel.card.week.total': 'Total de la semaine sur cette affaire :',
	// `CRM-099` T2 — plusieurs réels par ligne de coût, et la case « Soldé » (docs/SPEC-costs.md §2.3 bis).
	'costs.pending.column.already': 'Déjà saisi',
	'costs.pending.column.settled': 'Soldé',
	'costs.pending.details.aria': 'Date et libellé du prochain réel de « {nom} »',
	'costs.pending.settle.aria': 'Soldé : {nom} de {affaire}',
	'costs.actuals.title': 'Réels de « {nature} »',
	'costs.actuals.toggle': 'Réels de « {nom} »',
	'costs.actuals.amount': '{montant} {devise}',
	'costs.actuals.add': 'Ajouter le réel',
	'costs.actuals.save': 'Enregistrer le réel',
	'costs.actuals.cancel': 'Annuler',
	'costs.actuals.added': 'Réel ajouté à « {nature} ».',
	'costs.actuals.updated': 'Réel de « {nature} » corrigé.',
	'costs.actuals.deleted': 'Réel de « {nature} » retiré.',
	'costs.actuals.edit.aria': 'Modifier le réel du {date}',
	'costs.actuals.delete.aria': 'Retirer le réel du {date}',
	'costs.actuals.delete.confirm': 'Retirer le réel de {montant} du {date} ?',
	'costs.actuals.delete.action': 'Retirer le réel',
	'costs.actuals.error': 'Les réels de cette ligne n’ont pas pu être lus.',
	'costs.actuals.form.amount': 'Montant',
	'costs.actuals.form.date': 'Date',
	'costs.actuals.form.label': 'Libellé',
	'costs.actuals.form.label.placeholder': 'Facture n° 42',
	'costs.actuals.nolabel': 'Sans libellé',
	'costs.actuals.none': 'Aucun réel saisi : le réel de la ligne est encore inconnu.',
	'costs.actuals.none.settled': 'Aucun réel saisi : soldée ainsi, la ligne vaut zéro.',
	'costs.actuals.settle': 'Soldé',
	'costs.actuals.settle.aria': 'Soldé : {nature}',
	'costs.actuals.settled.pill': 'Soldé',
	'costs.actuals.settled.done': '« {nature} » est soldée.',
	'costs.actuals.settled.undone': '« {nature} » est rouverte.',
	'costs.actuals.settled.reason': 'Ligne soldée — décochez « Soldé » pour la modifier.',
	'costs.actuals.refused.settled': 'Cette ligne est soldée : décochez « Soldé » pour y ajouter, modifier ou retirer un réel.',
	'costs.actuals.refused.shape': 'Ce réel n’a pas été accepté : vérifiez le montant, la date et le libellé.',
	'costs.actuals.refused.scale': 'Ce montant est trop grand.',
	'costs.actuals.refused.forbidden': 'Vous ne pouvez pas modifier les coûts de cette affaire.',
	'costs.actuals.refused.network': 'Le serveur ne répond pas : rien n’a été enregistré.',
	'costs.actuals.refused.unknown': 'L’opération n’a pas abouti.',
	// CRM-101 — la plateforme (docs/SPEC-plateforme.md §7, docs/DESIGN_SYSTEM.md §5.56)
	'nav.item.platform': 'Plateforme',
	'platform.title': 'Plateforme',
	'platform.tabs.aria': 'Sections de la plateforme',
	'platform.tabs.espaces': 'Espaces',
	'platform.tabs.utilisateurs': 'Utilisateurs',
	'platform.tabs.superadmins': 'Superadministrateurs',
	'platform.tabs.journal': 'Journal',
	'platform.refusAcces.title': 'Accès réservé',
	'platform.refusAcces.body': 'Cette section est réservée aux superadministrateurs de la plateforme.',
	'platform.erreurAcces.title': 'Impossible de vérifier votre accès',
	'platform.erreurAcces.body': 'La plateforme n’a pas pu confirmer votre accès. Réessayez dans un instant.',
	'platform.amorcage': 'Amorçage',
	'platform.auteurInconnu': 'Auteur inconnu',
	'platform.annuler': 'Annuler',
	'platform.enregistrer': 'Enregistrer',
	'platform.envoi': 'Enregistrement…',
	'platform.colonne.depuis': 'Depuis',
	'platform.colonne.commandes': 'Commandes',
	'platform.role.admin': 'Administrateur',
	'platform.role.business_developer': 'Business developer',
	'platform.role.viewer': 'Lecteur',
	'platform.refus.reserve': 'Ce geste est réservé aux superadministrateurs de la plateforme.',
	'platform.refus.espaceIntrouvable': 'Cet espace n’existe plus. Rechargez la liste des espaces.',
	'platform.refus.profilIntrouvable': 'Cette personne n’a pas de profil dans le CRM. Inscrivez plutôt une attente à son adresse.',
	'platform.refus.nom': 'Le nom est obligatoire et ne dépasse pas 120 caractères.',
	'platform.refus.identifiant': 'L’identifiant court s’écrit en minuscules, chiffres et tirets, de 2 à 63 caractères, sans tiret au début ni à la fin.',
	'platform.refus.domaine': 'Le domaine entrant doit être un nom de domaine, par exemple crm.exemple.fr.',
	'platform.refus.role': 'Ce rôle n’existe pas.',
	'platform.refus.adresse': 'Cette adresse n’est pas une adresse électronique valide.',
	'platform.refus.confirmation': 'L’identifiant saisi ne correspond pas : l’espace n’a pas été supprimé.',
	'platform.refus.identifiantPris': 'Cet identifiant court est déjà employé par un autre espace. Choisissez-en un autre.',
	// CRM-161 T2.a (docs/SPEC-espace-courant.md §15.1) : l'identifiant court est en tête des adresses de l'espace.
	'platform.refus.identifiantReserve': 'Ce nom d’adresse est réservé par l’application. Choisissez-en un autre.',
	'platform.refus.dernierAdministrateur': 'Un espace garde au moins un administrateur : nommez-en un autre avant de changer ce rôle ou de retirer cette personne.',
	'platform.refus.dernierSuperadmin': 'La plateforme garde au moins un superadministrateur : accordez le drapeau à quelqu’un d’autre d’abord.',
	'platform.refus.reseau': 'Le serveur n’a pas répondu. Vérifiez votre connexion et réessayez.',
	'platform.refus.inconnu': 'Le geste n’a pas abouti. Réessayez ; si le refus persiste, rechargez la page.',
	'platform.espaces.titre': 'Espaces de travail',
	'platform.espaces.nouveau': 'Nouvel espace',
	'platform.espaces.creation.titre': 'Créer un espace',
	'platform.espaces.creer': 'Créer',
	'platform.espaces.champ.nom': 'Nom',
	'platform.espaces.champ.slug': 'Identifiant court',
	'platform.espaces.champ.slug.aide': 'Minuscules, chiffres et tirets. Il nomme les dossiers de la messagerie et ne se modifie plus ensuite.',
	'platform.espaces.champ.domaine': 'Domaine entrant (facultatif)',
	'platform.espaces.champ.domaine.aide': 'Le domaine des adresses de ses affaires, par exemple crm.exemple.fr. Laissé vide, l’espace n’en a pas.',
	'platform.espaces.colonne.nom': 'Nom',
	'platform.espaces.colonne.slug': 'Identifiant court',
	'platform.espaces.colonne.domaine': 'Domaine entrant',
	'platform.espaces.colonne.membres': 'Membres',
	'platform.espaces.colonne.administrateurs': 'Administrateurs',
	'platform.espaces.colonne.attentes': 'Attentes',
	'platform.espaces.sansAdministrateur': 'Aucun administrateur',
	'platform.espaces.supprime': 'Espace « {nom} » supprimé.',
	'platform.espaces.vide.title': 'Aucun espace de travail',
	'platform.espaces.vide.body': 'Créez le premier espace, puis donnez-lui un administrateur.',
	'platform.espaces.erreur.title': 'Les espaces n’ont pas pu être lus',
	'platform.espaces.erreur.body': 'La liste n’a pas pu être chargée. Réessayez dans un instant.',
	'platform.espace.introuvable.title': 'Espace introuvable',
	'platform.espace.introuvable.body': 'Cet espace n’existe pas, ou il a été supprimé.',
	'platform.espace.retourListe': 'Revenir aux espaces',
	'platform.espace.erreur.title': 'Cet espace n’a pas pu être lu',
	'platform.espace.erreur.body': 'La fiche n’a pas pu être chargée. Réessayez dans un instant.',
	'platform.espace.modifier': 'Modifier',
	'platform.espace.modifier.aria': 'Modifier l’espace « {nom} »',
	'platform.espace.modifie': 'Espace modifié.',
	'platform.espace.aucunDomaine': 'Aucun domaine entrant',
	'platform.espace.slugFixe': 'Identifiant court : {slug}. Il ne se modifie pas.',
	'platform.espace.sansAdministrateur': 'Aucun administrateur : inscrivez une attente administratrice ou ajoutez un administrateur.',
	// `CRM-123` (docs/SPEC-cards.md §3.6 points 5, 7 et 9, docs/DESIGN_SYSTEM.md §5.56) : les adresses des affaires.
	'platform.espace.prefixe': 'Préfixe des adresses d’affaire',
	'platform.adresses.titre': 'Adresses des affaires',
	'platform.adresses.exemple': 'Forme d’une adresse',
	'platform.adresses.aJour': 'Toutes les affaires de l’espace ont une adresse au préfixe « {prefixe} ».',
	'platform.espaces.champ.prefixe': 'Préfixe des adresses d’affaire',
	'platform.espaces.champ.prefixe.aide': 'Il précède les huit caractères aléatoires de chaque adresse et suit le motif d’alias de votre serveur de messagerie, app-* par exemple. Il ne vaut que pour les affaires créées ensuite : les autres se régénèrent sur la fiche.',
	'platform.espace.prefixe.exemple': 'Exemple : {adresse}',
	'platform.adresses.aRegenerer.un': 'Une affaire a une adresse hors du préfixe « {prefixe} » : elle ne le suivra qu’après régénération.',
	'platform.adresses.aRegenerer.plusieurs': '{n} affaires ont une adresse hors du préfixe « {prefixe} » : elles ne le suivront qu’après régénération.',
	'platform.adresses.regenerer': 'Régénérer les adresses',
	'platform.adresses.question.un': 'Régénérer l’adresse d’une affaire ?',
	'platform.adresses.question.plusieurs': 'Régénérer les adresses de {n} affaires ?',
	'platform.adresses.effet': 'Chacune reçoit une nouvelle adresse au préfixe « {prefixe} », y compris les affaires en corbeille. Les messages déjà classés ne changent pas d’affaire.',
	'platform.adresses.consequence': 'Un message écrit à une ancienne adresse ne sera plus classé. Les réponses aux messages déjà classés le seront encore tant que votre serveur remet l’ancien motif à la boîte système : gardez l’ancien alias le temps que les échanges en cours se terminent.',
	'platform.adresses.confirmer': 'Régénérer',
	'platform.adresses.regenerees': 'Adresses régénérées : {affaires}.',
	'platform.membres.titre': 'Membres',
	'platform.membres.vide': 'Cet espace n’a encore aucun membre.',
	'platform.membres.colonne.nom': 'Nom',
	'platform.membres.colonne.role': 'Rôle',
	'platform.membres.colonne.superadmin': 'Superadministrateur',
	'platform.membres.superadmin': 'Superadministrateur',
	'platform.membres.role.aria': 'Rôle de {nom}',
	'platform.membres.roleChange': 'Rôle de {nom} modifié.',
	'platform.membres.retirer': 'Retirer',
	'platform.membres.retirer.aria': 'Retirer {nom} de l’espace',
	'platform.membres.retirer.confirmer': 'Retirer de l’espace',
	'platform.membres.confirmation': 'Retirer {nom} de l’espace « {espace} » ?',
	'platform.membres.confirmation.consequence': 'Ses droits fins sur les tracks et les channels de cet espace partent avec son appartenance. Le reste de son compte n’est pas touché.',
	'platform.membres.retire': '{nom} a été retiré de l’espace.',
	'platform.membres.ajouter': 'Ajouter un membre',
	'platform.membres.ajouter.confirmer': 'Ajouter',
	'platform.membres.ajoute': '{nom} a été ajouté à l’espace.',
	'platform.membres.recherche.aide': 'Cherchez par le nom, deux caractères au moins. Une personne qui ne s’est jamais connectée n’a pas de profil : inscrivez plutôt une attente à son adresse.',
	'platform.attentes.titre': 'Attentes',
	'platform.attentes.vide': 'Aucune attente : personne n’est attendu dans cet espace.',
	'platform.attentes.colonne.adresse': 'Adresse',
	'platform.attentes.colonne.role': 'Rôle',
	'platform.attentes.colonne.invitePar': 'Inscrite par',
	// `CRM-109` T3 — la dernière tentative refusée d'une attente (docs/SPEC-refus-admission.md §5, DS §5.61).
	'platform.attentes.colonne.tentative': 'Dernière tentative',
	'platform.attentes.tentative.aucune': 'Aucune tentative refusée',
	'platform.attentes.tentative.refusee': 'Refusée le {date} : {motif}',
	'platform.attentes.tentative.compte': '({nombre} fois depuis le {date})',
	'platform.attentes.tentative.motif.adresseNonVerifiee': 'adresse non vérifiée chez LeLabs',
	'platform.attentes.tentative.motif.compteNonVerifie': 'compte LeLabs pas encore vérifié',
	'platform.attentes.tentative.motif.sansAdministrateur': 'l’espace n’a pas encore d’administrateur',
	'platform.attentes.enSuspens': 'En suspens',
	'platform.attentes.enSuspens.aria': 'En suspens : l’espace n’a pas encore d’administrateur',
	'platform.attentes.retirer': 'Retirer',
	'platform.attentes.retirer.aria': 'Retirer l’attente de {email}',
	'platform.attentes.retiree': 'Attente de {email} retirée.',
	'platform.attentes.inscrire': 'Inscrire une attente',
	'platform.attentes.inscrire.confirmer': 'Inscrire',
	'platform.attentes.inscrite': 'Attente de {email} inscrite.',
	'platform.attentes.aide': 'La personne devient membre à sa première connexion LeLabs avec cette adresse vérifiée. Réinscrire une adresse remplace son rôle.',
	'platform.danger.titre': 'Zone de danger',
	'platform.danger.supprimer': 'Supprimer l’espace',
	'platform.danger.question': 'Supprimer définitivement l’espace « {nom} » ?',
	'platform.danger.emporte': 'Il emporte {membres}, {attentes}, et tout ce qu’il contient : tracks, channels, affaires, workflows, budgets, messagerie et réglages.',
	'platform.compte.appartenances.zero': 'aucune appartenance',
	'platform.compte.appartenances.un': 'une appartenance',
	'platform.compte.appartenances.plusieurs': '{n} appartenances',
	'platform.compte.attentes.zero': 'aucune attente',
	'platform.compte.attentes.un': 'une attente',
	'platform.compte.attentes.plusieurs': '{n} attentes',
	'platform.compte.affaires.zero': 'aucune affaire',
	'platform.compte.affaires.un': 'une affaire',
	'platform.compte.affaires.plusieurs': '{n} affaires',
	'platform.danger.definitif': 'La suppression est définitive : seule la restauration d’une sauvegarde la défait.',
	'platform.danger.saisie': 'Saisissez « {slug} » pour confirmer',
	'platform.danger.confirmer': 'Supprimer définitivement',
	// --- CRM-103 T2 : l'onglet « Connecteur MCP » (docs/DESIGN_SYSTEM.md §5.56, docs/SPEC-mcp.md §8.1) ---
	'platform.tabs.mcp': 'Connecteur MCP',
	'platform.refus.droit': 'Ces droits ne correspondent à aucune famille ou action du connecteur. Rechargez la fiche.',
	'platform.refus.issue': 'Ce filtre ne correspond à aucune issue du journal. Rechargez la page.',
	'platform.refus.prefixeAdresses': 'Le préfixe s’écrit en minuscules, chiffres, points, tirets, « + » ou « _ », de 1 à 24 caractères, commence par une lettre ou un chiffre et ne contient pas « .. ».',
	'platform.journal.detail.mcpDroits': 'Droits de {nom} dans « {espace} » : {avant} → {apres}',
	'platform.mcp.cases.zero': 'aucune case',
	'platform.mcp.cases.un': '1 case',
	'platform.mcp.cases.plusieurs': '{n} cases',
	'platform.mcp.comptes.titre': 'Comptes venus au connecteur',
	'platform.mcp.comptes.colonne.adresse': 'Adresse',
	'platform.mcp.comptes.colonne.activite': 'Dernière activité',
	'platform.mcp.comptes.colonne.espaces': 'Espaces ouverts',
	'platform.mcp.sansProfil': 'Sans profil dans le CRM',
	'platform.mcp.comptes.vide': 'Personne n’est encore venu au connecteur.',
	'platform.mcp.comptes.erreur.title': 'Les comptes du connecteur n’ont pas pu être lus',
	'platform.mcp.comptes.erreur.body': 'La liste n’a pas pu être chargée. Réessayez dans un instant.',
	'platform.mcp.accorder.titre': 'Accorder des droits à un utilisateur',
	'platform.mcp.accorder.aide': 'Cherchez par nom parmi tous les utilisateurs du CRM, venus ou non au connecteur.',
	'platform.mcp.accorder.erreur': 'La recherche n’a pas abouti. Réessayez.',
	'platform.mcp.journal.titre': 'Journal des appels',
	// `CRM-165` (docs/SPEC-mcp.md §18.5, docs/DESIGN_SYSTEM.md §5.114) : le bloc « Consignes aux assistants », le geste du journal
	'platform.mcp.consignes.titre': 'Consignes aux assistants',
	'platform.mcp.consignes.intro': 'Ce texte s’ajoute aux consignes fixes du connecteur, que chaque assistant reçoit à sa connexion. Il vaut à la prochaine connexion d’un assistant.',
	'platform.mcp.consignes.champ': 'Consignes de la plateforme',
	'platform.mcp.consignes.aide': 'N’y écrivez ni donnée personnelle ni secret : tout assistant connecté le lit.',
	'platform.mcp.consignes.compteur': '{n} / {max} caractères',
	'platform.mcp.consignes.enregistrer': 'Enregistrer',
	'platform.mcp.consignes.enCours': 'Enregistrement…',
	'platform.mcp.consignes.enregistrees': 'Consignes enregistrées. Elles valent à la prochaine connexion d’un assistant.',
	'platform.mcp.consignes.modifiees': 'Modifiées par {nom} le {date}',
	'platform.mcp.consignes.modifieesSansAuteur': 'Modifiées le {date}',
	'platform.mcp.consignes.jamais': 'Jamais modifiées.',
	'platform.mcp.consignes.socle': 'Consignes fixes du connecteur',
	'platform.mcp.consignes.soclePublie': 'Publiées par le connecteur le {date}.',
	'platform.mcp.consignes.socleAbsent': 'Le connecteur ne les a pas encore publiées : il le fait à son démarrage.',
	'platform.mcp.consignes.refus.longueur': 'Le texte dépasse 4 000 caractères.',
	'platform.mcp.consignes.refus.reserve': 'Réservé aux superadministrateurs.',
	'platform.mcp.consignes.refus.panne': 'Le texte n’a pas pu être enregistré. Réessayez.',
	'platform.mcp.consignes.erreur.title': 'Les consignes n’ont pas pu être lues',
	'platform.mcp.consignes.erreur.body': 'Le texte n’a pas pu être chargé. Réessayez dans un instant.',
	'platform.refus.consignesTropLongues': 'Le texte dépasse 4 000 caractères.',
	'platform.refus.consignesInvalides': 'Le texte n’a pas pu être enregistré. Réessayez.',
	'platform.journal.geste.connector_instructions_set': 'Consignes du connecteur modifiées',
	'platform.journal.detail.consignes': 'Consignes de la plateforme : {avant} → {apres}',
	'platform.compte.caracteres.zero': 'aucun caractère',
	'platform.compte.caracteres.un': '1 caractère',
	'platform.compte.caracteres.plusieurs': '{n} caractères',
	'platform.mcp.journal.colonne.date': 'Date',
	'platform.mcp.journal.colonne.compte': 'Compte',
	'platform.mcp.journal.colonne.outil': 'Outil',
	'platform.mcp.journal.colonne.espace': 'Espace',
	'platform.mcp.journal.colonne.issue': 'Issue',
	'platform.mcp.journal.colonne.duree': 'Durée',
	'platform.mcp.journal.unite': 'ms',
	'platform.mcp.journal.filtre': 'Issue',
	'platform.mcp.journal.filtre.toutes': 'Toutes les issues',
	'platform.mcp.journal.vide': 'Aucun appel pour le moment.',
	'platform.mcp.journal.videFiltre': 'Aucun appel avec cette issue.',
	'platform.mcp.journal.erreur.title': 'Le journal des appels n’a pas pu être lu',
	'platform.mcp.journal.erreur.body': 'Le journal n’a pas pu être chargé. Réessayez dans un instant.',
	'platform.mcp.journal.suite': 'Entrées plus anciennes',
	'platform.mcp.journal.suite.lecture': 'Lecture…',
	'platform.mcp.journal.suite.echec': 'Les entrées plus anciennes n’ont pas pu être lues. Réessayez.',
	'platform.mcp.issue.ok': 'Réussi',
	'platform.mcp.issue.matrix_denied': 'Refusé par la matrice',
	'platform.mcp.issue.crm_denied': 'Refusé par le CRM',
	'platform.mcp.issue.error': 'Erreur',
	'platform.mcp.issue.too_large': 'Réponse trop volumineuse',
	'platform.mcp.fiche.retour': 'Tous les comptes du connecteur',
	'platform.mcp.fiche.activite': 'Dernière activité au connecteur : {date}',
	'platform.mcp.fiche.jamais': 'Jamais connecté au connecteur : ces droits vaudront dès sa première connexion.',
	'platform.mcp.fiche.sansProfil': 'Cette personne n’a pas de profil dans le CRM : des droits du connecteur resteraient sans effet. Inscrivez une attente à son adresse dans un espace, depuis l’onglet « Espaces ».',
	'platform.mcp.fiche.espace': 'Espace',
	'platform.mcp.fiche.espace.option': '{nom} — {role}',
	'platform.mcp.fiche.espace.pasMembre': 'pas membre',
	'platform.mcp.fiche.espace.verrou': 'Enregistrez ou annulez les modifications avant de changer d’espace.',
	'platform.mcp.fiche.role': 'Rôle dans cet espace : {role}',
	'platform.mcp.fiche.horsEspace': 'Ces droits resteront sans effet tant que cette personne n’est pas membre de l’espace : le connecteur agit en son nom.',
	'platform.mcp.fiche.superadmin': 'Superadministrateur : le connecteur lui ouvre tout ce que le CRM lui permet, sans consulter la matrice. Les cases restent lisibles.',
	'platform.mcp.fiche.aucunEspace': 'Aucun espace n’existe encore : créez-en un depuis l’onglet « Espaces ».',
	'platform.mcp.fiche.erreur.title': 'La fiche n’a pas pu être lue',
	'platform.mcp.fiche.erreur.body': 'La fiche n’a pas pu être chargée. Réessayez dans un instant.',
	'platform.mcp.fiche.introuvable.title': 'Utilisateur introuvable',
	'platform.mcp.fiche.introuvable.body': 'Cette personne n’a ni profil dans le CRM, ni compte du connecteur.',
	'platform.mcp.fiche.journal': 'Ses appels',
	'platform.mcp.matrice.titre': 'Droits du connecteur dans « {espace} »',
	'platform.mcp.matrice.famille': 'Famille',
	'platform.mcp.family.structure': 'Structure',
	'platform.mcp.family.structure.portee': 'Tracks, channels, couloirs du board, lecture des workflows',
	// `CRM-118` : la phrase grandit avec les tranches de la famille (docs/SPEC-mcp.md §9.2 undecies).
	'platform.mcp.family.workflows': 'Workflows',
	'platform.mcp.family.workflows.portee': "Créer, modifier et archiver les workflows, leurs étapes, transitions et formulaire, le catalogue de nœuds ; versions, copie, workflow d'un channel. La lecture d'un workflow reste à Structure.",
	'platform.mcp.family.cards': 'Affaires',
	'platform.mcp.family.cards.portee': 'Affaires, champs, étapes, commentaires, contacts liés, activités',
	'platform.mcp.family.contacts': 'Contacts',
	'platform.mcp.family.contacts.portee': 'Contacts du carnet',
	'platform.mcp.family.organizations': 'Organisations',
	'platform.mcp.family.organizations.portee': 'Organisations du carnet, et leurs contacts en lecture',
	'platform.mcp.family.budgets': 'Budgets',
	'platform.mcp.family.budgets.portee': 'Budgets, occurrences, lignes de coût, réels',
	'platform.mcp.family.revenues': 'Recettes',
	// CRM-146 T4 : la portée gagne le prévisionnel et le réel d'une organisation (docs/SPEC-mcp.md §9.2 vicies). RESSERRÉE
	// à la campagne du lot : sur deux lignes, elle faisait passer la grille du connecteur à 913 px, au-delà de la fenêtre
	// de 900 où le manuel la capture (docs/SPEC-manual.md §11) ; une ligne suffit, et le manuel §33 garde le détail.
	'platform.mcp.family.revenues.portee':
		'Lignes de recette et réels ; rentabilité, réservée aux administrateurs ; prévu et réel d’une organisation',
	// --- CRM-108 : recettes d'une affaire et rentabilité (docs/SPEC-recettes.md §6, docs/DESIGN_SYSTEM.md §5.60) ---
	'card.revenues.title': 'Recettes',
	'card.revenues.aria': 'Lignes de recette de l’affaire « {titre} »',
	'card.revenues.empty': 'Aucune recette prévue pour cette affaire.',
	'card.revenues.error': 'Les recettes de cette affaire n’ont pas pu être lues.',
	'card.revenues.error.retry': 'Réessayer',
	'card.revenues.column.label': 'Nature',
	'card.revenues.column.label.short': 'Nature',
	'card.revenues.column.estimated': 'Prévu ({devise})',
	'card.revenues.column.actual': 'Réel ({devise})',
	'card.revenues.actual.unknown': 'Recette réelle non saisie',
	'card.revenues.total': 'Total {devise} — prévu {prevu}, réel {reel}',
	'card.revenues.pending.one': '1 ligne sans recette réelle saisie, pour {prevu} {devise} de prévu.',
	'card.revenues.pending.many': '{nombre} lignes sans recette réelle saisie, pour {prevu} {devise} de prévu.',
	'card.revenues.action.new': 'Nouvelle ligne de recette',
	'card.revenues.action.add': 'Ajouter la ligne',
	'card.revenues.action.edit': 'Modifier la ligne « {nom} »',
	'card.revenues.action.delete': 'Supprimer la ligne « {nom} »',
	'card.revenues.form.create': 'Nouvelle ligne de recette',
	'card.revenues.form.edit': 'Modifier la ligne de recette',
	'card.revenues.form.label': 'Nature',
	'card.revenues.form.label.help': 'Par exemple « Acompte », « Solde », « Lot 1 ».',
	'card.revenues.form.estimated': 'Recette prévue ({devise})',
	'card.revenues.form.estimated.help': 'Obligatoire. Les recettes réelles se saisissent ensuite, une par facture ou encaissement.',
	'card.revenues.delete.confirm': 'Supprimer la ligne « {nom} » ?',
	'card.revenues.delete.body': 'La ligne et toutes ses recettes réelles seront supprimées définitivement.',
	'card.revenues.delete.action': 'Supprimer la ligne',
	'card.revenues.refus.forbidden': 'Vous ne pouvez pas modifier les recettes de cette affaire.',
	'card.revenues.refus.forme-refusee': 'Cette saisie n’a pas été acceptée : vérifiez la nature et le montant.',
	'card.revenues.refus.montant-hors-echelle': 'Ce montant est trop grand.',
	'card.revenues.refus.reference-absente': 'Cette affaire n’existe plus.',
	'card.revenues.refus.network': 'Le serveur ne répond pas : rien n’a été enregistré.',
	'card.revenues.refus.unknown': 'L’opération n’a pas abouti.',
	'card.revenues.refus.sans-effet': 'Rien n’a été modifié : la ligne n’est plus accessible. Rechargez la fiche.',
	'revenues.actuals.refused.forbidden': 'Vous ne pouvez pas modifier les recettes de cette affaire.',
	'live.card.revenue.created': 'Ligne de recette ajoutée',
	'live.card.revenue.updated': 'Ligne de recette modifiée',
	'live.card.revenue.deleted': 'Ligne de recette supprimée',
	'rentab.noworkspace.title': 'Aucun espace de travail',
	'rentab.noworkspace.body': 'La rentabilité se lit dans un espace de travail ; aucun n’est disponible pour cette session.',
	'rentab.card.title': 'Rentabilité',
	'rentab.card.open': 'Ouvrir dans Rentabilité',
	'rentab.card.error': 'La rentabilité de cette affaire n’a pas pu être lue.',
	'rentab.card.empty': 'Aucune recette, aucun coût et aucun temps sur cette affaire.',
	'rentab.card.caption': 'Rentabilité de l’affaire, prévu et réel, une valeur par devise',
	'rentab.card.quantity': 'Grandeur',
	'rentab.card.rate': 'Taux de marge réelle : {taux} %',
	'rentab.view.aria': 'Vue du rapport',
	'rentab.view.reel': 'Réel',
	'rentab.view.prevu': 'Prévu',
	'rentab.column.card': 'Affaire',
	'rentab.column.state': 'État',
	'rentab.column.amount': 'Montant de l’affaire',
	'rentab.column.revenues': 'Recettes',
	'rentab.column.costs': 'Coûts',
	'rentab.column.staff': 'Personnel',
	'rentab.column.margin': 'Marge',
	// CRM-126 (docs/SPEC-recettes.md §6.3, révision) : un seul tableau, chaque montant porte son code devise — les en-têtes
	// n'en nomment plus.
	'rentab.column.revenues.prevu': 'Recettes prévues',
	'rentab.column.costs.prevu': 'Coûts prévus',
	'rentab.column.margin.prevu': 'Marge prévue',
	'rentab.column.rate': 'Taux',
	'rentab.partial': 'partielle',
	// `CRM-111` T5.2 (docs/DESIGN_SYSTEM.md §5.60, « Une affaire partagée ») : la raison de la pilule et la mention.
	'rentab.shared.aria':
		'Affaire partagée : elle est rattachée à plusieurs channels ; ses recettes, coûts et personnel paraissent sous chacun et ne comptent qu’une fois dans le total',
	'rentab.mention.shared':
		'Une affaire rattachée à plusieurs channels paraît sous chacun ; le sous-total d’un track et le total ne comptent ses montants qu’une fois.',
	'rentab.partial.aria': 'Marge partielle : {raisons}',
	'rentab.partial.revenues.one': '1 ligne de recette sans réel',
	'rentab.partial.revenues.many': '{n} lignes de recette sans réel',
	'rentab.partial.costs.one': '1 ligne de coût sans réel',
	'rentab.partial.costs.many': '{n} lignes de coût sans réel',
	'rentab.partial.time': '{duree} non valorisées',
	'rentab.duration.minutes': '{m} min',
	'rentab.duration.hours': '{h} h',
	'rentab.duration.hoursMinutes': '{h} h {m}',
	'rentab.kind.open': 'En cours',
	'rentab.kind.won': 'Gagnée',
	'rentab.kind.lost': 'Perdue',
	'rentab.archived': 'Archivée',
	'rentab.tabs.aria': 'Vues de la rentabilité',
	'rentab.tabs.overview': 'Vue d’ensemble',
	'rentab.tabs.pending': 'À saisir',
	'rentab.tabs.pending.count.one': '1 ligne en attente de sa recette réelle, toutes devises confondues',
	'rentab.tabs.pending.count.many': '{n} lignes en attente de leur recette réelle, toutes devises confondues',
	'rentab.filter.from': 'Du',
	'rentab.filter.to': 'Au',
	'rentab.filter.state': 'État',
	'rentab.filter.state.all': 'Toutes',
	'rentab.filter.state.won': 'Gagnées',
	'rentab.filter.state.open': 'En cours',
	'rentab.filter.state.lost': 'Perdues',
	'rentab.table.aria': 'Rentabilité des affaires, une balance par devise',
	'rentab.subtotal': 'Sous-total',
	'rentab.total': 'Total',
	'rentab.empty': 'Aucune affaire ne porte encore de recette, de coût ni de temps.',
	'rentab.empty.filtered': 'Aucune affaire ne porte de recette, de coût ni de temps pour ces filtres.',
	'rentab.mention.revenues.one': '1 ligne de recette sans recette réelle saisie.',
	'rentab.mention.revenues.many': '{n} lignes de recette sans recette réelle saisie.',
	'rentab.mention.costs.one': '1 ligne de coût sans coût réel saisi.',
	'rentab.mention.costs.many': '{n} lignes de coût sans coût réel saisi.',
	'rentab.mention.time': '{duree} de temps passé non valorisé : la personne n’a pas de coût défini.',
	'rentab.note.prevu': 'La marge prévue soustrait le temps déjà passé : le produit ne prévoit pas le temps.',
	'rentab.note.period': 'La période retient les réels par leur date ; les prévus portent sur toute l’affaire.',
	'rentab.scope': 'Toutes les affaires de l’espace que vous administrez, corbeille exclue.',
	'rentab.refused.title': 'Réservé aux administrateurs',
	'rentab.refused.body': 'La rentabilité soustrait le coût du temps de toute l’équipe, que seuls les administrateurs de l’espace peuvent lire.',
	'rentab.refused.toPending': 'Saisir des recettes réelles dans l’onglet « À saisir »',
	'rentab.pending.caption': 'Lignes de recette en attente de leur recette réelle',
	'rentab.pending.empty': 'Toutes les recettes réelles sont saisies.',
	'rentab.pending.readonly.all': 'Vous pouvez consulter ces lignes, mais pas y saisir de recette : vous n’écrivez aucune de ces affaires.',
	'rentab.pending.column.age': 'Ancienneté',
	'rentab.pending.column.estimated': 'Prévu',
	'rentab.pending.column.done': 'Déjà saisi',
	'rentab.pending.column.add': 'Une recette de plus',
	'rentab.pending.age.one': '{n} jour',
	'rentab.pending.age.many': '{n} jours',
	'rentab.pending.input.aria': 'Recette réelle de plus : {nature} de {affaire}',
	'rentab.pending.settle.aria': 'Soldé : {nature} de {affaire}',
	'rentab.pending.zero': 'Saisir 0 enregistre une recette nulle ; laisser le champ vide ne change rien. Entrée enregistre et passe à la ligne suivante.',
	'rentab.pending.saving': 'Enregistrement…',
	'rentab.pending.saved': 'Enregistré',
	'platform.mcp.family.time': 'Temps',
	'platform.mcp.family.time.portee': 'Saisies de temps, coût du personnel en lecture',
	'platform.mcp.family.goals': 'Objectifs',
	'platform.mcp.family.goals.portee': 'Tableaux d’objectifs',
	'platform.mcp.family.mail': 'Messagerie',
	'platform.mcp.family.mail.portee':
		'Lecture des fils et de l’outbox ; préparer un email compte comme « ajouter », classer un email, annuler et réessayer un envoi comme « modifier », l’envoi se fait toujours dans le CRM',
	'platform.mcp.action.read': 'Consulter',
	'platform.mcp.action.create': 'Ajouter',
	'platform.mcp.action.update': 'Modifier',
	'platform.mcp.action.delete': 'Supprimer',
	'platform.mcp.case.aria': '{famille} : {action}',
	'platform.mcp.toute.famille': 'Toute la famille',
	'platform.mcp.toute.famille.cocher': 'Cocher toute la famille {famille}',
	'platform.mcp.toute.famille.decocher': 'Décocher toute la famille {famille}',
	'platform.mcp.toute.action': 'Toute l’action',
	'platform.mcp.toute.action.cocher': 'Cocher l’action {action} dans toutes les familles',
	'platform.mcp.toute.action.decocher': 'Décocher l’action {action} dans toutes les familles',
	'platform.mcp.enregistrer': 'Enregistrer les droits',
	'platform.mcp.enregistrement': 'Enregistrement…',
	'platform.mcp.annuler': 'Annuler les modifications',
	'platform.mcp.nonEnregistre': 'Modifications non enregistrées',
	'platform.mcp.enregistre': 'Droits enregistrés.',
	'platform.utilisateurs.droitsConnecteur': 'Droits du connecteur',
	'platform.utilisateurs.droitsConnecteur.aria': 'Droits du connecteur de {nom}',
	'platform.utilisateurs.titre': 'Utilisateurs',
	'platform.utilisateurs.lelabs': 'Toutes les personnes admises au moins une fois dans le CRM. Le rôle admin LeLabs n’y est pas affiché : le CRM ne le connaît que par la connexion.',
	'platform.utilisateurs.recherche': 'Rechercher un utilisateur',
	'platform.utilisateurs.colonne.nom': 'Nom',
	'platform.utilisateurs.colonne.espaces': 'Espaces',
	'platform.utilisateurs.colonne.connecteur': 'Connecteur MCP',
	'platform.utilisateurs.colonne.depuis': 'Depuis',
	'platform.utilisateurs.aucunEspace': 'Aucun espace',
	'platform.utilisateurs.jamaisConnecte': 'Jamais connecté',
	'platform.utilisateurs.troncature': 'Les {n} premiers utilisateurs : affinez la recherche.',
	'platform.utilisateurs.vide.title': 'Aucun utilisateur',
	'platform.utilisateurs.vide.body': 'Personne n’a encore été admis dans le CRM.',
	'platform.utilisateurs.vide.recherche': 'Aucun utilisateur ne correspond à « {terme} ».',
	'platform.utilisateurs.erreur.title': 'Les utilisateurs n’ont pas pu être lus',
	'platform.utilisateurs.erreur.body': 'La liste n’a pas pu être chargée. Réessayez dans un instant.',
	'platform.superadmins.titre': 'Superadministrateurs',
	'platform.superadmins.lelabs': 'Les porteurs du rôle admin LeLabs sont aussi superadministrateurs, sans figurer dans cette liste : le CRM ne les connaît que par leur connexion.',
	'platform.superadmins.colonne.accordePar': 'Accordé par',
	'platform.superadmins.retirer': 'Retirer',
	'platform.superadmins.retirer.aria': 'Retirer le drapeau de {nom}',
	'platform.superadmins.retirer.confirmer': 'Retirer le drapeau',
	'platform.superadmins.confirmation': 'Retirer le drapeau de superadministrateur de {nom} ? Son accès à la plateforme cesse à sa prochaine requête.',
	'platform.superadmins.retire': 'Drapeau de {nom} retiré.',
	'platform.superadmins.accorder': 'Accorder le drapeau',
	'platform.superadmins.accorder.confirmer': 'Accorder',
	'platform.superadmins.accorde': '{nom} est désormais superadministrateur.',
	'platform.superadmins.recherche.aide': 'Cherchez par le nom, deux caractères au moins, parmi les personnes qui se sont déjà connectées.',
	'platform.superadmins.erreur.title': 'Les superadministrateurs n’ont pas pu être lus',
	'platform.superadmins.erreur.body': 'La liste n’a pas pu être chargée. Réessayez dans un instant.',
	'platform.recherche.champ': 'Personne',
	'platform.recherche.resultats': 'Personnes trouvées',
	'platform.recherche.aucunChoix': 'Choisissez une personne',
	'platform.recherche.chargement': 'Recherche…',
	'platform.recherche.erreur': 'La recherche n’a pas abouti. Modifiez le nom pour la relancer.',
	'platform.recherche.vide': 'Aucune personne trouvée sous ce nom.',
	'platform.journal.titre': 'Journal de la plateforme',
	'platform.journal.colonne.date': 'Date',
	'platform.journal.colonne.acteur': 'Acteur',
	'platform.journal.colonne.geste': 'Geste',
	'platform.journal.colonne.detail': 'Détail',
	'platform.journal.acteurSupprime': 'Compte supprimé',
	'platform.journal.suite': 'Entrées plus anciennes',
	'platform.journal.suite.lecture': 'Lecture…',
	'platform.journal.suite.echec': 'Les entrées plus anciennes n’ont pas pu être lues. Réessayez.',
	'platform.journal.vide.title': 'Aucune entrée',
	'platform.journal.vide.body': 'Aucun geste de la plateforme n’a encore été journalisé.',
	'platform.journal.erreur.title': 'Le journal n’a pas pu être lu',
	'platform.journal.erreur.body': 'Le journal n’a pas pu être chargé. Réessayez dans un instant.',
	'platform.journal.geste.superadmin_bootstrapped': 'Superadministrateur amorcé',
	'platform.journal.geste.superadmin_granted': 'Drapeau accordé',
	'platform.journal.geste.superadmin_revoked': 'Drapeau retiré',
	'platform.journal.geste.workspace_created': 'Espace créé',
	'platform.journal.geste.workspace_updated': 'Espace modifié',
	'platform.journal.geste.workspace_deleted': 'Espace supprimé',
	'platform.journal.geste.member_set': 'Appartenance posée',
	'platform.journal.geste.member_removed': 'Appartenance retirée',
	'platform.journal.geste.invitation_created': 'Attente inscrite',
	'platform.journal.geste.invitation_removed': 'Attente retirée',
	'platform.journal.geste.mcp_grants_set': 'Droits du connecteur posés',
	'platform.journal.detail.espace': '{nom} ({slug})',
	'platform.journal.detail.espaceModifie': '{avant} → {apres}',
	'platform.journal.detail.membreNouveau': '{nom} dans « {espace} » : {apres}',
	'platform.journal.detail.membreRole': '{nom} dans « {espace} » : {avant} → {apres}',
	'platform.journal.detail.membreRetire': '{nom} retiré de « {espace} » ({role})',
	'platform.journal.detail.attenteInscrite': '{email} dans « {espace} » : {apres}',
	'platform.journal.detail.attenteRetiree': '{email} retirée de « {espace} » ({role})',
	// --- La checklist d'une affaire — CRM-068 T3a (docs/SPEC-checklists.md §4 ; docs/DESIGN_SYSTEM.md §5.70) -----------
	'checklist.title': 'Checklist',
	'checklist.count': '{coches} sur {total}',
	'checklist.group.step': 'Étape {etape}',
	'checklist.group.orphan': 'Étape supprimée',
	'checklist.group.free': 'Points libres',
	'checklist.checkedBy': 'Coché par {nom}, le {date}',
	'checklist.checkedAt': 'Coché le {date}',
	'checklist.required': 'Exigé pour passer à {etape}',
	'checklist.remove': 'Retirer',
	'checklist.remove.aria': 'Retirer le point {libelle}',
	'checklist.add.label': 'Nouveau point',
	'checklist.add.submit': 'Ajouter',
	'checklist.empty': 'Aucun point pour cette affaire.',
	'checklist.error.body': 'La checklist de cette affaire n’a pas pu être chargée.',
	'checklist.error.retry': 'Réessayer',
	'checklist.live.aria': 'Annonces de la checklist',
	'checklist.live.checked': 'Point « {libelle} » coché',
	'checklist.live.unchecked': 'Point « {libelle} » décoché',
	'checklist.live.added': 'Point « {libelle} » ajouté',
	'checklist.live.removed': 'Point « {libelle} » retiré',
	'checklist.refus.libelle': 'Un point porte un libellé de 1 à 200 caractères.',
	'checklist.refus.forbidden': 'Vous ne pouvez pas modifier la checklist de cette affaire.',
	'checklist.refus.sans-effet': 'Ce point a changé entre-temps : rien n’a été modifié, la checklist a été relue.',
	'checklist.refus.network': 'La connexion a échoué : rien n’a été enregistré.',
	'checklist.refus.unknown': 'L’enregistrement a échoué : rien n’a été modifié.',
	// Le compte de la carte du board, et sa phrase accessible ; « 0 point coché » prend le singulier, comme « 1 ».
	'board.checklist.count': '{coches}/{total}',
	'board.checklist.aria.one': '{coches} point coché sur {total} dans cette étape',
	'board.checklist.aria.many': '{coches} points cochés sur {total} dans cette étape',
	// --- Activités d'une affaire — CRM-067 T2 (docs/SPEC-activites.md §4, §5 ; docs/DESIGN_SYSTEM.md §5.63) -----
	'activities.title': 'Activités',
	'activities.list.aria': 'Activités de l’affaire, la plus récente en tête',
	'activities.add': 'Consigner une activité',
	'activities.empty': 'Aucune activité consignée sur cette affaire.',
	'activities.error.body': 'Les activités de cette affaire n’ont pas pu être chargées.',
	'activities.error.retry': 'Réessayer',
	'activities.type.call': 'Appel',
	'activities.type.meeting': 'Réunion',
	'activities.type.visio': 'Visio',
	'activities.duration': '{minutes} min',
	'activities.author': 'par {nom}',
	'activities.author.deleted': 'Compte supprimé',
	'activities.edited': 'modifiée',
	'activities.edited.title': 'Corrigée le {date}',
	'activities.with': 'Avec {noms}',
	'activities.body': 'Compte rendu',
	'activities.retired': 'Activité retirée',
	'activities.retired.moderation': 'Activité retirée par la modération',
	'activities.action.edit': 'Corriger',
	'activities.action.edit.aria': 'Corriger l’activité « {sujet} »',
	'activities.action.retire': 'Retirer',
	'activities.action.retire.aria': 'Retirer l’activité « {sujet} »',
	'activities.form.new': 'Nouvelle activité',
	'activities.form.edit': 'Corriger l’activité',
	'activities.form.type': 'Type',
	'activities.form.date': 'Date et heure',
	'activities.form.duration': 'Durée (minutes)',
	'activities.form.duration.help': 'Facultative. Elle ne compte pas dans le temps passé : votre temps se saisit dans « Temps ».',
	'activities.form.subject': 'Sujet',
	'activities.form.body': 'Compte rendu',
	'activities.form.participants': 'Participants',
	'activities.form.participants.contacts': 'Contacts de l’affaire',
	'activities.form.participants.members': 'Membres de l’espace',
	'activities.form.participants.noContact': 'Aucun contact lié à cette affaire.',
	'activities.form.participants.noMember': 'Aucun membre lisible dans cet espace.',
	'activities.form.participants.contactsError': 'Les contacts de l’affaire n’ont pas pu être chargés ; un participant reste facultatif.',
	'activities.form.participants.membersError': 'Les membres de l’espace n’ont pas pu être chargés ; un participant reste facultatif.',
	'activities.form.participants.loading': 'Chargement des participants…',
	'activities.form.submit.new': 'Consigner',
	'activities.form.submit.edit': 'Enregistrer',
	'activities.form.pending': 'Enregistrement…',
	'activities.form.cancel': 'Annuler',
	'activities.retire.title': 'Retirer l’activité « {sujet} » ?',
	'activities.retire.body': 'Son sujet, son compte rendu et ses participants seront effacés. La ligne restera, marquée « Activité retirée ».',
	'activities.retire.body.moderation': 'Cette activité a été consignée par {nom}. Le retrait sera enregistré sous votre nom ; son sujet, son compte rendu et ses participants seront effacés.',
	'activities.retire.confirm': 'Retirer l’activité',
	'activities.retire.pending': 'Retrait…',
	'activities.retire.cancel': 'Annuler',
	'activities.refus.date': 'La date et l’heure sont requises.',
	'activities.refus.future': 'La date est dans le futur : une activité consignée a déjà eu lieu.',
	'activities.refus.sujet': 'Le sujet est requis et tient en 200 caractères au plus.',
	'activities.refus.duree': 'La durée est un nombre entier de minutes, de 1 à 1440.',
	'activities.refus.compte-rendu': 'Le compte rendu dépasse 20 000 caractères.',
	'activities.refus.participant': 'Un participant n’est ni un contact lié à cette affaire ni un membre de l’espace.',
	'activities.refus.retiree': 'Cette activité a été retirée : elle ne se corrige plus.',
	'activities.refus.moderation': 'Vous ne pouvez que retirer l’activité d’une autre personne, pas la corriger.',
	'activities.refus.forbidden': 'Vous ne pouvez pas modifier les activités de cette affaire.',
	'activities.refus.sans-effet': 'Rien n’a changé : cette activité ne vous est pas ouverte, ou elle a changé entre-temps. La liste a été relue.',
	'activities.refus.network': 'Le serveur n’a pas répondu. Réessayez.',
	'activities.refus.unknown': 'L’enregistrement a échoué. Réessayez.',
	'activities.participants.partial.one': '1 participant n’a pas pu être enregistré.',
	'activities.participants.partial.many': '{nombre} participants n’ont pas pu être enregistrés.',
	'activities.live.aria': 'Annonces des activités',
	'activities.live.created': 'Activité consignée',
	'activities.live.edited': 'Activité corrigée',
	'activities.live.retired': 'Activité retirée',
	'timeline.activity.retired': 'Activité retirée',
	// --- Organisations — CRM-114 T2 (docs/SPEC-organisations.md §2 à §4 ; docs/DESIGN_SYSTEM.md §5.64) -----------
	'route.organizations.title': 'Organisations',
	'contacts.tabs.aria': 'Sections du carnet',
	'contacts.tabs.contacts': 'Contacts',
	'contacts.tabs.organizations': 'Organisations',
	'organizations.aria': 'Organisations de l’espace',
	'organizations.table.aria': 'Organisations de l’espace',
	'organizations.table.name': 'Nom',
	'organizations.table.contacts': 'Contacts',
	// CRM-146 T2 : la colonne « Réel sur prévu » (docs/SPEC-recettes.md §12.4, docs/DESIGN_SYSTEM.md §5.97).
	'organizations.table.revenues': 'Réel sur prévu',
	'organizations.revenues.progress': '{reel} sur {prevu}',
	'organizations.revenues.noActual': 'Rien de saisi sur {prevu}',
	'organizations.empty.title': 'Aucune organisation dans cet espace.',
	'organizations.empty.body': 'Une organisation créée ici peut ensuite recevoir des contacts depuis le carnet.',
	'organizations.error.title': 'Les organisations n’ont pas pu être chargées',
	'organizations.error.body': 'Le serveur n’a pas répondu comme prévu.',
	'organizations.error.retry': 'Réessayer',
	'organizations.creation.open': 'Nouvelle organisation',
	'organizations.creation.title': 'Nouvelle organisation',
	'organizations.creation.submit': 'Créer',
	'organizations.creation.pending': 'Création…',
	'organizations.edition.open': 'Modifier',
	'organizations.edition.title': 'Modifier l’organisation',
	'organizations.edition.submit': 'Enregistrer',
	'organizations.edition.pending': 'Enregistrement…',
	'organizations.form.name': 'Nom',
	'organizations.form.domain': 'Domaine',
	'organizations.form.domain.help': 'Facultatif. Minuscules, chiffres, tirets et points, par exemple sogexia.fr.',
	'organizations.form.website': 'Site web',
	'organizations.form.website.help': 'Facultatif. Une adresse commençant par http:// ou https://.',
	'organizations.form.cancel': 'Annuler',
	'organizations.refus.nom': 'Le nom est requis.',
	'organizations.refus.domaine': 'Le domaine n’a pas la bonne forme : minuscules, chiffres, tirets et points, par exemple sogexia.fr.',
	'organizations.refus.site': 'Le site web doit commencer par http:// ou https://.',
	'organizations.refus.domainePris': 'Ce domaine est déjà celui d’une autre organisation de l’espace.',
	'organizations.refus.interdit': 'Vous ne pouvez pas modifier les organisations de cet espace.',
	'organizations.refus.reseau': 'Le serveur n’a pas répondu. Réessayez.',
	'organizations.refus.inconnu': 'L’enregistrement a échoué. Réessayez.',
	'organizations.live.aria': 'Annonces de la fiche d’organisation',
	'organizations.live.saved': 'Organisation enregistrée',
	// CRM-152 T2 — rechercher, filtrer, trier, « Afficher plus », les tracks (docs/DESIGN_SYSTEM.md §5.105)
	'organizations.filters.aria': 'Filtres des organisations',
	'organizations.filter.search': 'Rechercher',
	'organizations.filter.search.help': 'Nom, domaine ou site web',
	'organizations.filter.tracks': 'Tracks',
	'organizations.filter.tracks.count': 'Tracks ({nombre})',
	'organizations.filter.tracks.legend': 'Rattachées à l’un de ces tracks',
	'organizations.filter.tracks.loading': 'Chargement des tracks…',
	'organizations.filter.tracks.error': 'Les tracks n’ont pas pu être lus.',
	'organizations.filter.tracks.retry': 'Réessayer',
	'organizations.filter.tracks.empty': 'Aucun track dans cet espace.',
	'organizations.filter.revenues': 'Recettes',
	'organizations.filter.revenues.all': 'Toutes les organisations',
	'organizations.filter.revenues.with': 'Avec recettes',
	'organizations.filter.revenues.without': 'Sans recettes',
	'organizations.filter.clear': 'Effacer les filtres',
	'organizations.table.tracks': 'Tracks',
	'organizations.table.web': 'Domaine et site web',
	'organizations.empty.filtered.title': 'Aucune organisation ne correspond à ces filtres',
	'organizations.more.count': '{affichees} sur {total}',
	'organizations.more.button': 'Afficher plus',
	'organizations.more.loading': 'Chargement…',
	'organizations.more.error': 'Les organisations suivantes n’ont pas pu être chargées.',
	'organizations.more.retry': 'Réessayer',
	'organizations.more.live.one': '1 organisation de plus',
	'organizations.more.live': '{nombre} organisations de plus',
	'organizations.list.live.aria': 'Annonces de la liste des organisations',
	'organization.field.tracks': 'Tracks',
	'organization.tracks.none': 'Aucun track',
	'organization.tracks.error': 'Les tracks n’ont pas pu être lus.',
	// Les vues sauvegardées de la vue liste — CRM-071 T2, docs/DESIGN_SYSTEM.md §5.75.
	'vues.selecteur': 'Vue',
	'vues.aucune': 'Aucune vue',
	'vues.groupe.miennes': 'Mes vues',
	'vues.groupe.espace': 'Vues de l’espace',
	'vues.chargement': 'Chargement…',
	'vues.erreur': 'Les vues n’ont pas pu être lues.',
	'vues.reessayer': 'Réessayer',
	'vues.ecart': 'Filtres modifiés depuis la vue',
	'vues.enregistrer': 'Enregistrer la vue',
	'vues.mettreAJour': 'Mettre à jour la vue',
	'vues.mettreAJour.aria': 'Mettre à jour la vue « {nom} » avec les filtres actuels',
	'vues.modifier': 'Modifier',
	'vues.modifier.aria': 'Modifier la vue « {nom} »',
	'vues.supprimer': 'Supprimer la vue',
	'vues.supprimer.aria': 'Supprimer la vue « {nom} »',
	'vues.motif.espace': 'Une vue de l’espace se modifie par ses administrateurs.',
	'vues.panneau.enregistrer': 'Enregistrer la vue',
	'vues.panneau.modifier': 'Modifier la vue « {nom} »',
	'vues.champ.nom': 'Nom de la vue',
	'vues.publier': 'Publier pour tout l’espace',
	'vues.publier.aide': 'Tous les membres qui lisent ce channel la verront.',
	'vues.publier.refusee': 'Publier une vue pour l’espace est réservé à ses administrateurs.',
	'vues.valider': 'Enregistrer',
	'vues.enCours': 'Enregistrement…',
	'vues.annuler': 'Annuler',
	'vues.live': 'Annonces des vues',
	'vues.annonce.enregistree': 'Vue « {nom} » enregistrée',
	'vues.annonce.modifiee': 'Vue « {nom} » modifiée',
	'vues.annonce.miseAJour': 'Vue « {nom} » mise à jour',
	'vues.annonce.supprimee': 'Vue « {nom} » supprimée',
	'vues.refus.nomPris': 'Une vue porte déjà ce nom : choisissez-en un autre.',
	'vues.refus.forme': 'Le nom d’une vue compte de 1 à 60 caractères.',
	'vues.refus.depublication': 'Une vue publiée ne redevient pas privée : supprimez-la pour la retirer.',
	'vues.refus.forbidden': 'Ce geste sur une vue de l’espace est réservé à ses administrateurs.',
	'vues.refus.sansEffet': 'Rien n’a changé : cette vue n’est plus modifiable par vous, ou elle a disparu. Rechargez la page.',
	'vues.refus.panne': 'La vue n’a pas pu être enregistrée. Réessayez.',
	// L'export CSV — CRM-071 T4, docs/DESIGN_SYSTEM.md §5.76.
	'export.commande': 'Exporter en CSV',
	'export.commande.affaires.aria': 'Exporter en CSV les affaires de « {channel} »',
	'export.commande.contacts.aria': 'Exporter en CSV le carnet de contacts',
	'export.preparation': 'Préparation…',
	'export.live': 'Annonces de l’export',
	'export.telecharge': 'Fichier téléchargé : {nom}',
	'export.refus.affaires.tropGrand': 'Plus de 5 000 affaires : filtrez la liste avant d’exporter.',
	'export.refus.contacts.tropGrand': 'Plus de 5 000 contacts : l’export du carnet n’est pas possible d’un seul tenant.',
	'export.refus.introuvable': 'Cette liste n’est plus disponible. Rechargez la page.',
	'export.refus.panne': 'L’export n’a pas pu être préparé. Réessayez.',
	'export.colonne.id': 'Identifiant',
	'export.colonne.affaire': 'Affaire',
	'export.colonne.etiquettes': 'Étiquettes',
	'export.colonne.responsable': 'Responsable',
	'export.colonne.etape': 'Étape',
	'export.colonne.montant': 'Montant',
	'export.colonne.devise': 'Devise',
	'export.colonne.action': 'Prochaine action',
	'export.colonne.echeance': 'Échéance',
	'export.colonne.adresse': 'Adresse de la fiche',
	'export.colonne.nom': 'Nom',
	'export.colonne.email': 'Email',
	'export.colonne.telephone': 'Téléphone',
	'export.colonne.fonction': 'Fonction',
	'export.colonne.organisation': 'Organisation',
	'export.colonne.domaine': 'Domaine de l’organisation',
	'export.colonne.creeLe': 'Créé le',
	'export.colonne.anonymiseLe': 'Anonymisé le',
	// L'import CSV du carnet — CRM-071 T5, docs/DESIGN_SYSTEM.md §5.77.
	'import.commande': 'Importer un fichier',
	'import.aria': 'Importer des contacts depuis un fichier CSV',
	'import.etape.fichier': 'Fichier',
	'import.fichier': 'Fichier CSV',
	'import.fichier.aide': '1 000 lignes et 2 Mo au plus ; séparateur point-virgule ou virgule.',
	'import.fichier.lecture': 'Lecture du fichier…',
	'import.fichier.vide': 'Ce fichier ne porte aucune ligne sous ses en-têtes.',
	'import.fichier.lourd': 'Ce fichier dépasse 2 Mo : découpez-le avant de l’importer.',
	'import.fichier.long': 'Ce fichier dépasse 1 000 lignes : découpez-le avant de l’importer.',
	'import.fichier.illisible': 'Ce fichier n’a pas pu être lu.',
	'import.fichier.lu': '{lignes} lignes lues dans {nom}.',
	'import.etape.colonnes': 'Colonnes',
	'import.colonnes.aria': 'Correspondance des colonnes du fichier',
	'import.colonnes.entete': 'Colonne du fichier',
	'import.colonnes.exemple': 'Exemple',
	'import.colonnes.champ': 'Champ',
	'import.colonnes.champ.aria': 'Champ pour la colonne « {colonne} »',
	'import.colonnes.aide': 'Associez au moins une colonne au nom du contact ou à l’organisation.',
	'import.champ.ignorer': 'Ignorer',
	'import.champ.full_name': 'Nom',
	'import.champ.email': 'Email',
	'import.champ.phone': 'Téléphone',
	'import.champ.role_title': 'Fonction',
	'import.champ.organization_name': 'Organisation',
	'import.champ.organization_domain': 'Domaine de l’organisation',
	'import.champ.organization_website': 'Site de l’organisation',
	'import.verifier': 'Vérifier',
	'import.verification.enCours': 'Vérification…',
	'import.etape.verification': 'Vérification',
	'import.comptes.crees.0': 'Aucune ligne ne sera créée',
	'import.comptes.crees.1': '1 ligne sera créée',
	'import.comptes.crees.n': '{n} lignes seront créées',
	'import.comptes.ignores.0': 'aucun doublon',
	'import.comptes.ignores.1': '1 doublon ignoré',
	'import.comptes.ignores.n': '{n} doublons ignorés',
	'import.comptes.refuses.0': 'aucune ligne refusée',
	'import.comptes.refuses.1': '1 ligne refusée',
	'import.comptes.refuses.n': '{n} lignes refusées',
	'import.comptes.phrase': '{crees}, {ignores}, {refuses}.',
	'import.ecartees.aria': 'Lignes ignorées ou refusées',
	'import.ecartees.ligne': 'Ligne',
	'import.ecartees.nom': 'Nom',
	'import.ecartees.motif': 'Motif',
	'import.confirmer.1': 'Importer 1 ligne',
	'import.confirmer.n': 'Importer {n} lignes',
	'import.confirmer.0': 'Rien à importer',
	'import.import.enCours': 'Import…',
	'import.annuler': 'Annuler',
	'import.rapport.titre': 'Rapport',
	'import.rapport.crees.0': 'Aucune ligne créée',
	'import.rapport.crees.1': '1 ligne créée',
	'import.rapport.crees.n': '{n} lignes créées',
	'import.rapport.organisations.0': 'aucune organisation créée',
	'import.rapport.organisations.1': 'dont 1 organisation',
	'import.rapport.organisations.n': 'dont {n} organisations',
	'import.rapport.phrase': '{crees}, {organisations} ; {ignores} ; {refuses}.',
	'import.rapport.telecharger': 'Télécharger le rapport',
	'import.rapport.terminer': 'Terminer',
	'import.rapport.ligne': 'Ligne',
	'import.rapport.motif': 'Motif',
	'import.motif.duplicate_email': 'Un contact de l’espace porte déjà cet email.',
	'import.motif.duplicate_organization': 'Cette organisation existe déjà.',
	'import.motif.name_required': 'Ni nom de contact ni organisation.',
	'import.motif.invalid_email': 'Email invalide.',
	'import.motif.invalid_domain': 'Domaine invalide : minuscules, chiffres, tirets et points.',
	'import.motif.invalid_website': 'Site invalide : il commence par http:// ou https://.',
	'import.motif.forbidden': 'Vos droits ne permettent pas de créer ce contact.',
	'import.motif.unknown': 'Ligne refusée par la base.',
	'import.refus.tropGrand': 'Plus de 1 000 lignes : découpez le fichier.',
	'import.refus.introuvable': 'Cet espace n’est plus disponible. Rechargez la page.',
	'import.refus.panne': 'L’import n’a pas pu aboutir. Réessayez.',
	// `CRM-071` T6 — l'import des affaires d'un channel (docs/DESIGN_SYSTEM.md §5.78, docs/SPEC-vues-import-export.md §6.3 bis).
	'import.aria.affaires': 'Importer des affaires depuis un fichier CSV',
	'import.colonnes.aide.affaires': 'Associez au moins une colonne au titre de l’affaire.',
	'import.champ.title': 'Titre',
	'import.champ.step': 'Étape',
	'import.champ.owner': 'Responsable',
	'import.champ.amount': 'Montant',
	'import.champ.currency': 'Devise',
	'import.champ.probability': 'Probabilité',
	'import.champ.next_action': 'Prochaine action',
	'import.champ.next_action_at': 'Échéance',
	'import.champ.contact_email': 'Contact (email)',
	'import.ecartees.titre': 'Affaire',
	'import.rapport.phrase.affaires': '{crees} ; {ignores} ; {refuses}.',
	'import.motif.duplicate_title': 'Une affaire de ce channel porte déjà ce titre.',
	'import.motif.title_required': 'Titre manquant.',
	'import.motif.unknown_step': 'Aucune étape de ce channel ne porte ce nom.',
	'import.motif.not_a_member': 'Aucun membre de l’espace n’a cet email ou ce nom.',
	'import.motif.unknown_contact': 'Aucun contact du carnet n’a cet email.',
	'import.motif.invalid_amount': 'Montant illisible.',
	'import.motif.invalid_currency': 'Devise invalide : trois lettres, comme EUR.',
	'import.motif.invalid_probability': 'Probabilité invalide : un nombre de 0 à 100.',
	'import.motif.invalid_date': 'Échéance illisible : AAAA-MM-JJ ou JJ/MM/AAAA.',
	'import.motif.forbidden.affaire': 'Vos droits ne permettent pas de créer une affaire dans ce channel.',
	'import.refus.ferme': 'Ce channel est archivé ou à la corbeille : il ne reçoit plus d’affaire.',
	'import.refus.introuvable.channel': 'Ce channel n’est plus disponible. Rechargez la page.',
	// `CRM-166` T2 (docs/DESIGN_SYSTEM.md §5.116, docs/SPEC-mail-subsystem.md §36) — la bulle et le plan de l'assistant de l'inbox.
	'inbox.assistant.bulle.nom': 'Assistant IA',
	'inbox.assistant.bulle.nom.encours': 'Assistant IA, demande en cours',
	'inbox.assistant.titre': 'Assistant IA',
	'inbox.assistant.fermer': 'Fermer l’assistant',
	'inbox.assistant.lecture': 'Lecture de l’état de l’assistant…',
	'inbox.assistant.sans.selection': 'Cochez des mails dans la liste.',
	'inbox.assistant.sans.selection.motif': 'Cochez des mails dans la liste pour demander un plan.',
	'inbox.assistant.selection.un': '1 fil choisi',
	'inbox.assistant.selection.plusieurs': '{n} fils choisis',
	'inbox.assistant.selection.filtre': 'Tout le filtre',
	'inbox.assistant.trop': 'Ce filtre compte plus de 50 fils : cochez-en moins.',
	'inbox.assistant.demande.label': 'Que faut-il faire de ces mails ?',
	'inbox.assistant.demande.placeholder': 'Par exemple : pose la pastille Facture sur les factures et mets le reste en sommeil.',
	'inbox.assistant.demande.compteur': '{n} / 1000',
	'inbox.assistant.demande.rappel': 'Au modèle de l’assistant partent l’objet, l’expéditeur, la date et le début du texte de chaque mail choisi, jamais les pièces jointes.',
	'inbox.assistant.envoyer': 'Proposer un plan',
	'inbox.assistant.envoyer.aide': 'Ctrl ou ⌘ + Entrée envoie la demande.',
	'inbox.assistant.annuler': 'Annuler la demande',
	'inbox.assistant.progression': 'Lot {k} sur {n}',
	'inbox.assistant.occupe': 'L’assistant est occupé, nouvel essai ({essai} sur 6)…',
	'inbox.assistant.echec.lots': '{n} lots sur {total} n’ont pas abouti : {raison}.',
	'inbox.assistant.echec.lot.un': '1 lot sur {total} n’a pas abouti : {raison}.',
	'inbox.assistant.echec.reessayer': 'Réessayer',
	'inbox.assistant.echec.delai_depasse': 'l’assistant a mis trop de temps à répondre',
	'inbox.assistant.echec.serveur_injoignable': 'son serveur ne répond pas',
	'inbox.assistant.echec.cle_refusee': 'son serveur refuse sa clé',
	'inbox.assistant.echec.reponse_invalide': 'sa réponse n’était pas exploitable',
	'inbox.assistant.echec.occupe': 'il est resté occupé',
	'inbox.assistant.echec.indisponible': 'il est indisponible',
	'inbox.assistant.echec.session': 'votre session a expiré, reconnectez-vous',
	'inbox.assistant.echec.refuse': 'ces mails ne sont pas de votre espace',
	'inbox.assistant.echec.demande_invalide': 'la demande n’est pas valide',
	'inbox.assistant.echec.lecture_impossible': 'les mails n’ont pas pu être lus',
	'inbox.assistant.echec.reseau': 'le réseau a coupé la demande',
	'inbox.assistant.echec.flux_coupe': 'la réponse s’est interrompue',
	'inbox.assistant.plan.vide': 'L’assistant ne propose rien pour ces mails.',
	'inbox.assistant.plan.titre': 'Plan proposé',
	'inbox.assistant.actions.un': '1 action',
	'inbox.assistant.actions.plusieurs': '{n} actions',
	'inbox.assistant.mails.un': '1 mail',
	'inbox.assistant.mails.plusieurs': '{n} mails',
	'inbox.assistant.rejetees.un': '1 action ignorée : l’assistant a proposé une pastille, une affaire ou un fil qui n’existe pas.',
	'inbox.assistant.rejetees.plusieurs': '{n} actions ignorées : l’assistant a proposé une pastille, une affaire ou un fil qui n’existe pas.',
	'inbox.assistant.ecartes.un': '1 mail n’est plus visible.',
	'inbox.assistant.ecartes.plusieurs': '{n} mails ne sont plus visibles.',
	'inbox.assistant.sansproposition.un': '1 mail sans proposition.',
	'inbox.assistant.sansproposition.plusieurs': '{n} mails sans proposition.',
	'inbox.assistant.sans.objet': '(sans objet)',
	'inbox.assistant.action.pose_pastille': 'Poser la pastille {cible}',
	'inbox.assistant.action.retire_pastille': 'Retirer la pastille {cible}',
	'inbox.assistant.action.classe': 'Classer dans {cible}',
	'inbox.assistant.action.declasse': 'Sortir de son affaire',
	'inbox.assistant.action.sommeil': 'Mettre en sommeil : {cible}',
	'inbox.assistant.action.lu': 'Marquer comme lu',
	'inbox.assistant.action.non_lu': 'Marquer comme non lu',
	'inbox.assistant.action.supprime_ici': 'Supprimer ici',
	'inbox.assistant.action.supprime_partout': 'Supprimer partout',
	'inbox.assistant.action.transfere': 'Transférer à {cible}',
	'inbox.assistant.action.bloque_expediteur': 'Bloquer l’expéditeur',
	'inbox.assistant.action.faite': 'faite',
	'inbox.assistant.action.refusee': 'refusée',
	'inbox.assistant.action.declinee': 'déclinée',
	'inbox.assistant.irreversible': 'irréversible',
	'inbox.assistant.etat.applique.un': 'Appliqué (1 action)',
	'inbox.assistant.etat.applique.plusieurs': 'Appliqué ({n} actions)',
	'inbox.assistant.etat.refuse': 'Refusé',
	'inbox.assistant.etat.partiel': '{faites} sur {total} faites',
	'inbox.assistant.etat.echec': 'Non appliqué',
	'inbox.assistant.accepter': 'Accepter le plan',
	'inbox.assistant.accepter.fil': 'Accepter le plan pour {objet}',
	'inbox.assistant.refuser': 'Refuser le plan',
	'inbox.assistant.refuser.fil': 'Refuser le plan pour {objet}',
	'inbox.assistant.reessayer.fil': 'Réessayer le plan pour {objet}',
	'inbox.assistant.en.application': 'Application en cours…',
	'inbox.assistant.tout.accepter': 'Tout accepter',
	'inbox.assistant.tout.question': '{actions} seront appliquées sur {mails}.',
	'inbox.assistant.tout.irreversibles.un': '1 action irréversible reste à valider une à une.',
	'inbox.assistant.tout.irreversibles.plusieurs': '{n} actions irréversibles restent à valider une à une.',
	'inbox.assistant.tout.rien': 'Rien n’est à appliquer sans confirmation.',
	'inbox.assistant.tout.appliquer': 'Appliquer',
	'inbox.assistant.tout.annuler': 'Annuler',
	'inbox.assistant.refus.reseau': 'le réseau a coupé le geste',
	'inbox.assistant.refus.inconnu': 'Cette action n’a pas pu être appliquée.',
	'inbox.assistant.confirmation.titre.suppression': 'Supprimer ce fil partout ?',
	'inbox.assistant.annonce.lot': 'Lot {k} sur {n} reçu.',
	'inbox.assistant.annonce.pret': 'Plan prêt : {actions} actions sur {mails} mails.',
	'inbox.assistant.annonce.applique': 'Plan appliqué pour {objet}.',
	'inbox.assistant.annonce.refuse': 'Plan refusé pour {objet}.',
	'inbox.assistant.annonce.echec': 'Le plan n’a pas pu être appliqué pour {objet}.',
} as const

export type CleTraduction = keyof typeof fr
