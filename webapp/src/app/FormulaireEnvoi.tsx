// @spec CRM-161 (docs/BACKLOG.md) tranche T3.a — les identités d'expédition offertes sont celles de l'espace de l'affaire
//       (docs/SPEC-espace-courant.md §16.4, la limite de la décision 975 levée)
// @spec CRM-093 (docs/BACKLOG.md) tranche T4 — les commandes d'écriture lisent le refus de la fiche quand la base refuse
//       l'écriture sur l'affaire (docs/SPEC-droits-interface.md §2.1, §3 ; docs/DESIGN_SYSTEM.md §5.59)
// @spec CRM-058 (docs/BACKLOG.md) — composer et répondre, par le même chemin
// @spec docs/SPEC-mail-subsystem.md §19.6 (le même chemin de code depuis la card et depuis
//       l'inbox), §19.4 (les refus tels que l'écran doit les présenter)
// @spec docs/DESIGN_SYSTEM.md §5.5 (boutons), §5.8 (états), §10 (clavier, labels)
// @spec CRM-058 (docs/BACKLOG.md) — tranche 2 : « Ajouter Cci », « Joindre des fichiers », le dépôt immédiat, le retrait,
//       les plafonds écrits, les refus nommés — docs/SPEC-mail-subsystem.md §19 bis.2, §19 bis.5 ;
//       docs/DESIGN_SYSTEM.md §5.4 sexies ; décisions 719 et 720
// @spec INC-335 (docs/BACKLOG.md, correctif de la décision 805, T2) — l'adresse présélectionnée est l'identité par défaut
//       de la personne, à défaut son unique identité, sinon aucune ; l'identité de service n'est plus proposée —
//       docs/SPEC-mail-subsystem.md §19.4, §22.14
// @spec CRM-128 (docs/BACKLOG.md) — tranche T4 : la relecture d'un mail préparé est CE formulaire, ouvert d'emblée et
//       prérempli — identité proposée, destinataires, copie (champ « Copie » quand il y en a une), copie cachée, objet,
//       corps, réponse —, « Mettre en file » par `send_email_draft` avec le contenu relu, « Écarter » et sa confirmation
//       dans le flux — docs/SPEC-mails-prepares.md §6.1 ; docs/DESIGN_SYSTEM.md §5.90 ; décision 829
//
// UN SEUL COMPOSANT POUR LES DEUX ORIGINES, et c'est le §19.6 qui l'exige : « le même chemin de
// code, seule la card sélectionnée diffère ». Deux formulaires jumeaux auraient divergé au premier
// correctif — l'un porterait la garde, l'autre l'aurait oubliée.
//
// L'ÉCRAN N'OUVRE AUCUNE CONNEXION : il met en file. Ce qu'il annonce, c'est « votre message part
// », jamais « votre message est arrivé » — le worker n'a pas encore parlé.
// @spec CRM-143 (docs/BACKLOG.md) — tranche T4 : la relecture d'un mail préparé précharge ses pièces, retirables, sans
//       effacer l'objet que le mail préparé cite encore (docs/SPEC-pieces-jointes.md §17.6 ; docs/DESIGN_SYSTEM.md §5.95)
// @spec CRM-157 (docs/BACKLOG.md) — tranche T2 : les refus d'envoi dits en clair, et l'espace sans domaine annoncé AVANT
//       qu'on rédige — l'avertissement en tête du formulaire, « Envoyer » éteint avec ce motif, le lien du
//       super-administrateur (docs/SPEC-mail-subsystem.md §33.3, §33.4 ; docs/DESIGN_SYSTEM.md §5.110, §5.59 ;
//       décisions 951 et 953)
// @spec INC-392 (docs/BACKLOG.md « Correctifs — INC-390, INC-391 et INC-392 ») — le focus entre dans le premier champ UNE FOIS par ouverture, et n'est jamais repris à la personne qui l'a déjà déplacé :
//       l'arrivée de la liste des identités ne le lui reprend plus (docs/SPEC-test-harness.md §3.28 (c) ; docs/DESIGN_SYSTEM.md règle « ouvrir un formulaire déplace le focus », §10 ; docs/JOURNAL.md décision 1103)

import { useCallback, useEffect, useRef, useState, type DragEvent, type FormEvent } from 'react'
import { Paperclip, Trash2, TriangleAlert, X } from 'lucide-react'
import { Link } from 'react-router'
import { Button } from '../components/ui/Button'
import { t, type CleTraduction } from '../i18n'
import {
	PIECES_MAX,
	PIECES_OCTETS_MAX,
	cheminDeDepot,
	decouperDestinataires,
	depassementPlafond,
	deposerPiece,
	identiteAPreselectionner,
	lireDomaineDeLAffaire,
	lireIdentitesDisponibles,
	mettreEnFile,
	retirerPiece,
	tailleLisible,
	type DomaineDeLAffaire,
	type IdentiteEnvoi,
	type NatureRefusEnvoi,
} from '../lib/envoi'
import { lireEstSuperadmin } from '../lib/plateforme'
import { cheminFicheEspace } from './chemins'
import { ecarterMailPrepare, envoyerMailPrepare, type MailPrepare, type RefusMailPrepare } from '../lib/mails-prepares'
import { clientCrm } from '../lib/supabase'
import { useAuthentification } from './Authentification'
import { useRefus } from '../components/ui/RefusCommandes'

/** Les cinq refus possibles, nommés LITTÉRALEMENT — une clé composée échappe au contrôle des
 *  clés mortes, défaut mesuré sur l'inbox de `CRM-057`. */
const LIBELLE_REFUS: Readonly<Record<NatureRefusEnvoi, CleTraduction>> = {
	forbidden: 'envoi.refus.forbidden',
	domaine_absent: 'envoi.refus.domaine',
	affaire_indisponible: 'envoi.refus.affaire',
	destinataire_requis: 'envoi.refus.destinataire',
	corps_requis: 'envoi.refus.corps',
	invalide: 'envoi.refus.invalide',
	quota: 'envoi.refus.quota',
	piece_indisponible: 'envoi.refus.piece',
	pieces_plafond: 'envoi.refus.plafond',
	network: 'envoi.refus.network',
	unknown: 'envoi.refus.unknown',
}

/** Un fichier joint, du choix à la mise en file. `chemin` est nul tant que le dépôt n'a pas abouti. */
type PieceJointe = {
	readonly cle: string
	readonly nom: string
	readonly taille: number
	readonly chemin: string | null
	readonly etat: 'depot' | 'pret' | 'refuse'
	/**
	 * `CRM-143` T4 : une pièce du MAIL PRÉPARÉ, déposée par le connecteur. Retirée du formulaire, son objet n'est pas
	 * effacé : le mail préparé la cite encore tant qu'il n'est pas envoyé, et la purge des dépôts abandonnés s'en charge
	 * ensuite (docs/SPEC-pieces-jointes.md §17.6).
	 */
	readonly preparee?: boolean
}

export type ProprietesFormulaireEnvoi = {
	readonly idCard: string
	/** Destinataire pré-rempli — l'expéditeur du message auquel on répond. */
	readonly destinataire?: string
	readonly objet?: string
	/** Message auquel on répond : il porte le fil, et le worker en tirera `In-Reply-To`. */
	readonly repondA?: string
	readonly onEnvoye?: () => void
	/** `CRM-128` T4 : la relecture d'un mail préparé — le formulaire s'ouvre prérempli et envoie par `send_email_draft`. */
	readonly mailPrepare?: MailPrepare
	/** Le mail préparé a été écarté. */
	readonly onEcarte?: () => void
	/** Le mail préparé n'est plus en attente (envoyé ou écarté ailleurs) : l'écran relit sa liste. */
	readonly onPlusEnAttente?: () => void
}

/** Le texte d'un refus de la relecture : celui de l'envoi, ou la phrase des mails qui ne sont plus en attente. */
function texteRefusMailPrepare(refus: RefusMailPrepare): string {
	return refus.nature === 'plus_en_attente' ? t('mailsPrepares.refus.plusEnAttente') : t(LIBELLE_REFUS[refus.nature])
}

export function FormulaireEnvoi({
	idCard,
	destinataire = '',
	objet = '',
	repondA: repondAPropre,
	onEnvoye,
	mailPrepare,
	onEcarte,
	onPlusEnAttente,
}: ProprietesFormulaireEnvoi) {
	const droit = useRefus()
	// LA RELECTURE S'OUVRE D'EMBLÉE ET PRÉREMPLIE (§5.90) : c'est le mail que l'assistant a préparé, et rien ne doit en
	// être tu — la copie qu'il prévoit a son champ, la copie cachée ouvre le sien.
	const repondA = mailPrepare === undefined ? repondAPropre : (mailPrepare.repondA ?? undefined)
	const [ouvert, setOuvert] = useState(mailPrepare !== undefined)
	const [identites, setIdentites] = useState<readonly IdentiteEnvoi[]>([])
	const [identite, setIdentite] = useState('')
	const [a, setA] = useState(mailPrepare === undefined ? destinataire : mailPrepare.destinataires.join(', '))
	const [copie, setCopie] = useState(mailPrepare?.copies.join(', ') ?? '')
	const [sujet, setSujet] = useState(mailPrepare === undefined ? objet : mailPrepare.objet)
	const [corps, setCorps] = useState(mailPrepare?.corps ?? '')
	const [cciVisible, setCciVisible] = useState((mailPrepare?.copiesCachees.length ?? 0) > 0)
	const [cci, setCci] = useState(mailPrepare?.copiesCachees.join(', ') ?? '')
	const [confirmationEcart, setConfirmationEcart] = useState(false)
	const [ecart, setEcart] = useState(false)
	const commandeEcart = useRef<HTMLButtonElement | null>(null)
	const boutonConfirmationEcart = useRef<HTMLButtonElement | null>(null)
	// LES PIÈCES DU MAIL PRÉPARÉ SONT PRÉCHARGÉES (§17.6, §5.95) : des fichiers joints comme les autres, retirables.
	const [pieces, setPieces] = useState<readonly PieceJointe[]>(
		() =>
			mailPrepare?.pieces.map((piece) => ({
				cle: piece.chemin,
				nom: piece.nom,
				taille: piece.taille,
				chemin: piece.chemin,
				etat: 'pret' as const,
				preparee: true,
			})) ?? [],
	)
	const [survol, setSurvol] = useState(false)
	const [idEspace, setIdEspace] = useState<string | null>(null)
	// `CRM-157` (§33.4) : le domaine de l'espace, lu avec lui — `null` pendant la lecture.
	const [domaine, setDomaine] = useState<DomaineDeLAffaire | null>(null)
	const [superadmin, setSuperadmin] = useState(false)
	const champCci = useRef<HTMLInputElement | null>(null)
	const selecteurFichiers = useRef<HTMLInputElement | null>(null)
	const [envoi, setEnvoi] = useState(false)
	const [refus, setRefus] = useState<string | null>(null)
	const [annonce, setAnnonce] = useState('')
	const premierChamp = useRef<HTMLSelectElement | null>(null)
	// INC-392 : le focus d'ouverture n'est posé qu'UNE fois par ouverture (`focusDOuverturePose`), et seulement si la personne ne l'a pas déjà déplacé (`pointDOuverture` : l'élément qui l'avait à l'ouverture).
	const focusDOuverturePose = useRef(false)
	const pointDOuverture = useRef<Element | null>(null)
	const authentification = useAuthentification()
	const idUtilisateur =
		authentification.etat.statut === 'authentifie' ? authentification.etat.utilisateur.id : null

	// L'ESPACE DE L'AFFAIRE, premier segment du chemin de dépôt (§19 bis.2 point 5) : la politique de stockage ne laisse
	// déposer que dans un espace dont on est membre, et la file vérifie que la pièce est de l'espace de l'affaire.
	// `CRM-157` (§33.4) : LA MÊME LECTURE DIT AUSSI LE DOMAINE DE L'ESPACE. Absent, le formulaire prévient avant qu'on
	// rédige ; inconnu (lecture en échec), rien n'est éteint, et la base dira son refus nommé (§5.59).
	useEffect(() => {
		if (!ouvert) return
		let vivant = true
		void (async () => {
			const lu = await lireDomaineDeLAffaire(clientCrm, idCard)
			if (!vivant) return
			setDomaine(lu)
			// SANS ESPACE, « Joindre des fichiers » reste offert et le dépôt est refusé sur sa ligne : le refus est dit.
			setIdEspace(lu.idEspace)
			// LE LIEN VERS LE RÉGLAGE n'est offert qu'à qui peut le suivre : la base le dit (`is_superadmin`), jamais un rôle lu.
			if (lu.statut === 'absent' && clientCrm !== null) {
				const drapeau = await lireEstSuperadmin(clientCrm)
				if (vivant) setSuperadmin(drapeau.statut === 'pret' && drapeau.donnees)
			}
		})()
		return () => {
			vivant = false
		}
	}, [idCard, ouvert])

	useEffect(() => {
		// Ouvert par « Ajouter Cci », le champ prend le focus ; ouvert d'emblée par un mail préparé, il ne le vole pas.
		if (cciVisible && mailPrepare === undefined) champCci.current?.focus()
	}, [cciVisible, mailPrepare])

	useEffect(() => {
		if (confirmationEcart) boutonConfirmationEcart.current?.focus()
	}, [confirmationEcart])

	const joindre = useCallback(
		(fichiers: readonly File[]) => {
			for (const fichier of fichiers) {
				const cle = crypto.randomUUID()
				setPieces((precedentes) => [
					...precedentes,
					{ cle, nom: fichier.name, taille: fichier.size, chemin: null, etat: 'depot' },
				])
				void (async () => {
					const chemin =
						idEspace !== null && idUtilisateur !== null
							? cheminDeDepot(idEspace, idUtilisateur, fichier.name, crypto.randomUUID())
							: null
					const erreur = chemin === null ? { nature: 'forbidden' } : await deposerPiece(clientCrm, chemin, fichier)
					setPieces((precedentes) =>
						precedentes.map((piece) =>
							piece.cle !== cle
								? piece
								: erreur === null
									? { ...piece, chemin, etat: 'pret' }
									: { ...piece, etat: 'refuse' },
						),
					)
				})()
			}
		},
		[idEspace, idUtilisateur],
	)

	const retirer = useCallback((cle: string) => {
		setPieces((precedentes) => {
			const piece = precedentes.find((candidate) => candidate.cle === cle)
			if (piece?.chemin && piece.preparee !== true) void retirerPiece(clientCrm, piece.chemin)
			return precedentes.filter((candidate) => candidate.cle !== cle)
		})
	}, [])

	const annuler = useCallback(() => {
		// UN FORMULAIRE ANNULÉ RETIRE SES DÉPÔTS : la purge des 24 heures ne rattrape que ce qu'un onglet fermé a laissé.
		for (const piece of pieces) if (piece.chemin && piece.preparee !== true) void retirerPiece(clientCrm, piece.chemin)
		setPieces([])
		setOuvert(false)
	}, [pieces])

	// `CRM-161` T3.a (docs/SPEC-espace-courant.md §16.4) : les identités offertes sont celles de L'ESPACE DE L'AFFAIRE, lu avec
	// son domaine ; elles attendent cette lecture. Un espace illisible ne filtre rien : la base refusera, et le dira.
	const espaceDeLAffaire = domaine === null ? undefined : (domaine.idEspace ?? null)
	useEffect(() => {
		if (!ouvert || espaceDeLAffaire === undefined) return
		let vivant = true
		void (async () => {
			const lues = await lireIdentitesDisponibles(clientCrm, idUtilisateur, espaceDeLAffaire ?? undefined)
			if (!vivant) return
			setIdentites(lues)
			// LE DÉFAUT DE LA PERSONNE, non la première identité venue (décision 805, INC-335). Un mail préparé propose la
			// sienne : elle est prise si elle est encore parmi celles de la personne (§5.90).
			const proposee = lues.find((candidate) => candidate.id === mailPrepare?.idIdentite)?.id
			setIdentite((precedent) => (precedent === '' ? (proposee ?? identiteAPreselectionner(lues)) : precedent))
		})()
		return () => {
			vivant = false
		}
	}, [idUtilisateur, ouvert, mailPrepare?.idIdentite, espaceDeLAffaire])

	// LE FOCUS SUIT L'OUVERTURE : sans cela, le clavier resterait sur un bouton qui vient de
	// disparaître et repartirait du début du document (docs/DESIGN_SYSTEM.md §10).
	// MAIS UNE FOIS SEULEMENT, ET JAMAIS CONTRE LA PERSONNE (INC-392) : le premier champ n'existe qu'une fois les identités arrivées ; l'effet dépend donc de leur liste, et la reposait
	// à CHAQUE changement — y compris quand elle arrivait après que la personne avait mis le focus sur « Écarter » (mesuré : 5 passages sur 60, l'Entrée suivante ne confirmait rien).
	// Le focus n'est pris que s'il est encore là où l'ouverture l'a laissé (le corps du document, ou la commande qui a ouvert).
	useEffect(() => {
		if (!ouvert) {
			focusDOuverturePose.current = false
			pointDOuverture.current = null
			return
		}
		if (pointDOuverture.current === null) pointDOuverture.current = document.activeElement
		if (focusDOuverturePose.current) return
		const champ = premierChamp.current
		if (champ === null) return // les identités ne sont pas arrivées : on retentera à leur arrivée
		focusDOuverturePose.current = true
		const actif = document.activeElement
		if (actif === null || actif === document.body || actif === pointDOuverture.current) champ.focus()
	}, [ouvert, identites])

	const soumettre = useCallback(
		async (evenement: FormEvent) => {
			evenement.preventDefault()
			const destinataires = decouperDestinataires(a)
			if (identite === '' || destinataires.length === 0 || corps.trim() === '') {
				// L'ÉCRAN DIT CE QUI MANQUE plutôt que d'envoyer un message que la garde refusera :
				// le refus serveur existe et reste la règle, mais faire l'aller-retour pour une
				// saisie incomplète ferait attendre l'utilisateur pour rien.
				setRefus(t('envoi.refus.incomplet'))
				return
			}
			setEnvoi(true)
			const piecesPretes = pieces.flatMap((piece) =>
				piece.etat === 'pret' && piece.chemin !== null ? [piece.chemin] : [],
			)
			if (mailPrepare !== undefined) {
				// CE QUI PART EST CE QUI A ÉTÉ RELU : le contenu du formulaire, l'affaire et la réponse du mail préparé (§3.4).
				const refusPrepare = await envoyerMailPrepare(clientCrm, mailPrepare.id, {
					idIdentite: identite,
					destinataires,
					objet: sujet,
					corps,
					copies: decouperDestinataires(copie),
					copiesCachees: decouperDestinataires(cci),
					pieces: piecesPretes,
				})
				setEnvoi(false)
				if (refusPrepare !== null) {
					setRefus(texteRefusMailPrepare(refusPrepare))
					if (refusPrepare.nature === 'plus_en_attente') onPlusEnAttente?.()
					return
				}
				setRefus(null)
				setAnnonce(t('envoi.file'))
				onEnvoye?.()
				return
			}
			const echec = await mettreEnFile(clientCrm, {
				idCard,
				idIdentite: identite,
				destinataires,
				objet: sujet,
				corps,
				...(repondA === undefined ? {} : { repondA }),
				copiesCachees: decouperDestinataires(cci),
				pieces: piecesPretes,
			})
			setEnvoi(false)
			if (echec !== null) {
				// LE TEXTE SAISI EST CONSERVÉ : un refus ne doit jamais faire perdre ce qu'on a
				// écrit (docs/DESIGN_SYSTEM.md §5.10, même règle que le fil de commentaires).
				setRefus(t(LIBELLE_REFUS[echec.nature]))
				return
			}
			setRefus(null)
			setCorps('')
			setCci('')
			setCciVisible(false)
			// LES DÉPÔTS APPARTIENNENT DÉSORMAIS À L'ENVOI : ils ne sont pas retirés, la file les cite.
			setPieces([])
			setOuvert(false)
			// « MIS EN FILE », ET NON « ENVOYÉ » : le worker n'a pas encore parlé, et annoncer une
			// remise qui n'a pas eu lieu serait une simulation de succès (`CLAUDE.md` §18).
			setAnnonce(t('envoi.file'))
			onEnvoye?.()
		},
		[a, cci, copie, corps, idCard, identite, mailPrepare, onEnvoye, onPlusEnAttente, pieces, repondA, sujet],
	)

	const ecarter = useCallback(async () => {
		if (mailPrepare === undefined) return
		setEcart(true)
		const refusEcart = await ecarterMailPrepare(clientCrm, mailPrepare.id)
		setEcart(false)
		if (refusEcart !== null) {
			setRefus(texteRefusMailPrepare(refusEcart))
			setConfirmationEcart(false)
			if (refusEcart.nature === 'plus_en_attente') onPlusEnAttente?.()
			return
		}
		onEcarte?.()
	}, [mailPrepare, onEcarte, onPlusEnAttente])

	// LE FOCUS REVIENT À « ÉCARTER » APRÈS LE RENDU QUI LA RÉACTIVE (§5.29, §5.52) : désactivée pendant la question, elle
	// refuserait le focus si on le lui rendait dans le gestionnaire. Un drapeau, puis un effet ; aucune temporisation.
	const [rendreFocusEcart, setRendreFocusEcart] = useState(false)
	const annulerEcart = useCallback(() => {
		setConfirmationEcart(false)
		setRendreFocusEcart(true)
	}, [])
	useEffect(() => {
		if (confirmationEcart || !rendreFocusEcart) return
		setRendreFocusEcart(false)
		commandeEcart.current?.focus()
	}, [confirmationEcart, rendreFocusEcart])

	// PENDANT UN GESTE, TOUTES LES COMMANDES DU FORMULAIRE SONT INACTIVES (§5.52, §5.90) : deux gestes simultanés sur un
	// même mail préparé ne diraient pas lequel l'a emporté.
	const gesteEnVol = envoi || ecart
	// `CRM-157` (§33.4, §5.59) : pendant la lecture du domaine, « Envoyer » est éteint SANS motif ; absent, il l'est AVEC.
	const domaineAbsent = domaine?.statut === 'absent'
	const domaineEnLecture = domaine === null

	const plafond = depassementPlafond(pieces.map((piece) => piece.taille))
	const depotEnCours = pieces.some((piece) => piece.etat === 'depot')
	const totalOctets = pieces.reduce((somme, piece) => somme + piece.taille, 0)
	const motifBlocage =
		plafond === 'nombre'
			? t('envoi.pieces.plafond.nombre', { max: String(PIECES_MAX) })
			: plafond === 'taille'
				? t('envoi.pieces.plafond.taille', { max: tailleLisible(PIECES_OCTETS_MAX) })
				: depotEnCours
					? t('envoi.pieces.attente')
					: null

	if (!ouvert) {
		return (
			<div className="flex flex-col gap-1">
				<Button {...droit} variante="secondaire" onClick={() => setOuvert(true)} data-testid="envoi-ouvrir">
					{repondA === undefined ? t('envoi.open') : t('envoi.reply')}
				</Button>
				{/* UNE RÉGION VIVE DE PLUS, ET C'EST VOULU : la coquille en porte déjà une, la
				    discussion aussi, et une annonce noyée dans celle d'un autre écran ne se
				    distingue pas. `aria-label` la nomme pour que les trois restent lisibles. */}
				{annonce === '' ? null : (
					<p
						role="status"
						aria-label={t('envoi.file.aria')}
						data-testid="envoi-confirmation"
						className="text-sm text-success"
					>
						{annonce}
					</p>
				)}
			</div>
		)
	}

	return (
		<form
			className={[
				'flex flex-col gap-2 rounded-sm',
				// LE GLISSER-DÉPOSER EST SIGNALÉ PAR LA BORDURE DE MARQUE, pendant le survol d'un fichier seulement (§5.4 sexies).
				survol ? 'outline-2 outline-dashed outline-brand' : '',
			].join(' ')}
			onSubmit={(evenement) => void soumettre(evenement)}
			onDragOver={(evenement: DragEvent) => {
				if (!evenement.dataTransfer.types.includes('Files')) return
				evenement.preventDefault()
				setSurvol(true)
			}}
			onDragLeave={() => setSurvol(false)}
			onDrop={(evenement: DragEvent) => {
				if (evenement.dataTransfer.files.length === 0) return
				evenement.preventDefault()
				setSurvol(false)
				joindre(Array.from(evenement.dataTransfer.files))
			}}
			data-testid="envoi-formulaire"
		>
			{/* `CRM-157` (§5.110) : L'AVERTISSEMENT EN TÊTE, une consigne et non une erreur — le bandeau de la relecture
			    (§5.90). Il ne se ferme pas : il dit un état de l'espace, qui demeure tant que le domaine manque. */}
			{domaineAbsent ? (
				<div
					id="envoi-domaine-absent"
					role="note"
					data-testid="envoi-domaine-absent"
					className="flex items-start gap-2 rounded-sm bg-accent-soft px-3 py-2 text-sm text-accent-on-soft"
				>
					<TriangleAlert aria-hidden="true" size={16} className="mt-[2px] shrink-0" />
					<p className="flex flex-col gap-1 min-w-0">
						<span>{t('envoi.domaine.absent')}</span>
						{superadmin && domaine?.slugEspace ? (
							<Link
								to={cheminFicheEspace(domaine.slugEspace)}
								className="font-medium underline min-h-[var(--size-target)] inline-flex items-center"
								data-testid="envoi-domaine-lien"
							>
								{t('envoi.domaine.lien')}
							</Link>
						) : (
							<span>{t('envoi.domaine.qui')}</span>
						)}
					</p>
				</div>
			) : null}
			<label htmlFor="envoi-identite" className="text-sm text-text-2">
				{t('envoi.identity')}
			</label>
			{identites.length === 0 ? (
				<p className="text-sm text-text-3">{t('envoi.identity.empty')}</p>
			) : (
				<select
					id="envoi-identite"
					ref={premierChamp}
					value={identite}
					onChange={(evenement) => setIdentite(evenement.target.value)}
					className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-2 focus-visible:outline-2 focus-visible:outline-brand"
				>
					{/* SANS DÉFAUT NI IDENTITÉ UNIQUE, RIEN N'EST PRÉSÉLECTIONNÉ (décision 805) : l'option vide le montre, au lieu
					    d'un sélecteur qui afficherait la première adresse sans l'avoir choisie. */}
					{identite === '' && <option value="">{t('envoi.identity.choose')}</option>}
					{identites.map((candidate) => (
						<option key={candidate.id} value={candidate.id}>
							{candidate.libelle} — {candidate.adresse}
						</option>
					))}
				</select>
			)}

			<label htmlFor="envoi-a" className="text-sm text-text-2">
				{t('envoi.to')}
			</label>
			<input
				id="envoi-a"
				type="text"
				value={a}
				onChange={(evenement) => setA(evenement.target.value)}
				placeholder={t('envoi.to.placeholder')}
				className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-2 focus-visible:outline-2 focus-visible:outline-brand"
			/>

			{/* LA COPIE QU'UN MAIL PRÉPARÉ PRÉVOIT A SON CHAMP (§5.90) : le formulaire n'en porte pas d'ordinaire (§5.4 sexies),
			    mais la taire enverrait autre chose que ce qui a été préparé. */}
			{mailPrepare !== undefined && mailPrepare.copies.length > 0 ? (
				<>
					<label htmlFor="envoi-copie" className="text-sm text-text-2">
						{t('mailsPrepares.copie')}
					</label>
					<input
						id="envoi-copie"
						type="text"
						value={copie}
						onChange={(evenement) => setCopie(evenement.target.value)}
						placeholder={t('envoi.to.placeholder')}
						className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-2 focus-visible:outline-2 focus-visible:outline-brand"
					/>
				</>
			) : null}

			{/* LA COPIE CACHÉE SE RÉVÈLE PAR UN LIEN DISCRET, et ne se replie plus une fois ouverte (§5.4 sexies) : un geste
			    rare ne doit pas alourdir chaque envoi. */}
			{cciVisible ? (
				<>
					<label htmlFor="envoi-cci" className="text-sm text-text-2">
						{t('envoi.bcc')}
					</label>
					<input
						id="envoi-cci"
						ref={champCci}
						type="text"
						value={cci}
						onChange={(evenement) => setCci(evenement.target.value)}
						placeholder={t('envoi.to.placeholder')}
						aria-describedby="envoi-cci-aide"
						className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-2 focus-visible:outline-2 focus-visible:outline-brand"
					/>
					<p id="envoi-cci-aide" className="text-sm text-text-3">
						{t('envoi.bcc.hint')}
					</p>
				</>
			) : (
				<button
					type="button"
					data-testid="envoi-ajouter-cci"
					onClick={() => setCciVisible(true)}
					className="self-start min-h-[var(--size-target)] text-sm text-brand underline-offset-2 hover:underline focus-visible:outline-2 focus-visible:outline-brand rounded-sm"
				>
					{t('envoi.bcc.add')}
				</button>
			)}

			<label htmlFor="envoi-objet" className="text-sm text-text-2">
				{t('envoi.subject')}
			</label>
			<input
				id="envoi-objet"
				type="text"
				value={sujet}
				onChange={(evenement) => setSujet(evenement.target.value)}
				className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-2 focus-visible:outline-2 focus-visible:outline-brand"
			/>

			<label htmlFor="envoi-corps" className="text-sm text-text-2">
				{t('envoi.body')}
			</label>
			<textarea
				id="envoi-corps"
				value={corps}
				rows={5}
				onChange={(evenement) => setCorps(evenement.target.value)}
				className="rounded-sm border border-border bg-surface p-2 focus-visible:outline-2 focus-visible:outline-brand"
			/>

			<div className="flex flex-col gap-1">
				<input
					ref={selecteurFichiers}
					type="file"
					multiple
					hidden
					data-testid="envoi-fichiers"
					onChange={(evenement) => {
						joindre(Array.from(evenement.target.files ?? []))
						// Le même fichier doit pouvoir être rechoisi après un retrait.
						evenement.target.value = ''
					}}
				/>
				<Button
					variante="secondaire"
					taille="compacte"
					className="self-start"
					data-testid="envoi-joindre"
					onClick={() => selecteurFichiers.current?.click()}
				>
					<Paperclip aria-hidden="true" size={16} />
					{t('envoi.attach')}
				</Button>
				{pieces.length === 0 ? null : (
					<ul aria-label={t('envoi.pieces.aria')} className="flex flex-col">
						{pieces.map((piece) => (
							<li
								key={piece.cle}
								data-testid="envoi-piece"
								data-etat={piece.etat}
								className="flex items-center gap-2 border-b border-border min-w-0"
							>
								<span className="truncate min-w-0 flex-1 text-sm">{piece.nom}</span>
								<span className="shrink-0 text-sm text-text-3 tabular-nums">{tailleLisible(piece.taille)}</span>
								{piece.etat === 'depot' ? (
									<span className="shrink-0 text-sm text-text-3">{t('envoi.pieces.depot')}</span>
								) : null}
								{piece.etat === 'refuse' ? (
									<span role="alert" className="shrink-0 text-sm text-danger">
										{t('envoi.pieces.refuse')}
									</span>
								) : null}
								<button
									type="button"
									onClick={() => retirer(piece.cle)}
									aria-label={t('envoi.pieces.retirer', { nom: piece.nom })}
									title={t('envoi.pieces.retirer', { nom: piece.nom })}
									className="shrink-0 inline-flex items-center justify-center size-[var(--size-target)] rounded-sm text-text-2 hover:bg-hover focus-visible:outline-2 focus-visible:outline-brand"
								>
									<X aria-hidden="true" size={16} />
								</button>
							</li>
						))}
					</ul>
				)}
				{pieces.length === 0 ? null : (
					<p data-testid="envoi-pieces-total" className="text-sm text-text-3 tabular-nums">
						{pieces.length === 1
							? t('envoi.pieces.total.one', {
									taille: tailleLisible(totalOctets),
									max: tailleLisible(PIECES_OCTETS_MAX),
								})
							: t('envoi.pieces.total.many', {
									n: String(pieces.length),
									taille: tailleLisible(totalOctets),
									max: tailleLisible(PIECES_OCTETS_MAX),
								})}
					</p>
				)}
			</div>

			{refus === null ? null : (
				<p role="alert" className="text-sm text-danger">
					{refus}
				</p>
			)}
			{motifBlocage === null ? null : (
				<p id="envoi-blocage" className="text-sm text-text-2">
					{motifBlocage}
				</p>
			)}

			<div className="flex flex-wrap gap-2">
				<Button
					{...droit}
					variante="primaire"
					type="submit"
					disabled={
						droit.disabled === true || gesteEnVol || motifBlocage !== null || domaineAbsent || domaineEnLecture
					}
					// LE MOTIF DE REFUS DE LA FICHE (§5.59) EST GARDÉ, et celui du blocage s'y ajoute : écraser le premier
					// laisserait un bouton éteint sans dire pourquoi. `CRM-157` : l'avertissement du domaine aussi.
					aria-describedby={
						[
							droit['aria-describedby'],
							motifBlocage === null ? undefined : 'envoi-blocage',
							domaineAbsent ? 'envoi-domaine-absent' : undefined,
						]
							.filter((id) => id !== undefined)
							.join(' ') || undefined
					}
					data-testid="envoi-valider"
				>
					{envoi ? t('envoi.sending') : t('envoi.submit')}
				</Button>
				{mailPrepare === undefined ? (
					<Button variante="secondaire" onClick={annuler}>
						{t('envoi.cancel')}
					</Button>
				) : (
					// « ÉCARTER » VIENT APRÈS LA MISE EN FILE, le geste qui retire après celui qui engage (§5.52) ; il reste offert
					// quand la base refuse d'écrire l'affaire : écarter son propre brouillon n'écrit rien sur elle (§5.90).
					<Button
						ref={commandeEcart}
						variante="secondaire"
						onClick={() => setConfirmationEcart(true)}
						disabled={gesteEnVol || confirmationEcart}
						data-testid="mail-prepare-ecarter"
					>
						<Trash2 aria-hidden="true" size={16} />
						{t('mailsPrepares.ecarter')}
					</Button>
				)}
			</div>
			{mailPrepare !== undefined && confirmationEcart ? (
				<div
					className="flex flex-col gap-2 rounded-sm border border-border bg-surface p-3"
					data-testid="mail-prepare-confirmation-ecart"
					onKeyDown={(evenement) => {
						if (evenement.key === 'Escape') annulerEcart()
					}}
				>
					<p className="text-sm">{t('mailsPrepares.ecarter.question')}</p>
					<div className="flex flex-wrap gap-2">
						<Button
							ref={boutonConfirmationEcart}
							variante="destructif"
							onClick={() => void ecarter()}
							aria-busy={ecart || undefined}
							disabled={envoi}
							data-testid="mail-prepare-ecarter-confirmer"
						>
							{ecart ? t('mailsPrepares.ecarter.enCours') : t('mailsPrepares.ecarter.confirmer')}
						</Button>
						<Button variante="secondaire" onClick={annulerEcart} disabled={gesteEnVol}>
							{t('envoi.cancel')}
						</Button>
					</div>
				</div>
			) : null}
			{/* L'ADRESSE DE RETOUR EST DITE, parce qu'elle n'est pas celle de l'expéditeur : les
			    réponses reviendront dans l'affaire, et l'utilisateur doit le savoir (§5). */}
			{/* `CRM-157` (§33.4) : SANS DOMAINE, LA PROMESSE SE TAIT — les réponses ne reviendraient nulle part, et
			    l'avertissement en tête le dit ; la laisser ferait dire au même formulaire deux choses contraires. */}
			{domaineAbsent ? null : <p className="text-sm text-text-3">{t('envoi.replyto.hint')}</p>}
		</form>
	)
}
