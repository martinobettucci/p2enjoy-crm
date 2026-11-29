// @spec CRM-130 (docs/BACKLOG.md) — tranches T2 et T3 : les couloirs du board — bandes, « Hors couloir », repli (T2) ; menu, formulaire, mode sélection, import,
//       confirmation (T3) (docs/SPEC-couloirs.md §6 et §6.4, §7 et §7.6 ; docs/DESIGN_SYSTEM.md §5.118, §5.119)
// @spec CRM-161 (docs/BACKLOG.md) tranche T2.a — les liens des cartes mènent dans l'espace courant (§15.3) ; docs/SPEC-espace-courant.md
// @spec CRM-093 (docs/BACKLOG.md) tranche T4 — les gestes d'écriture lisent le refus du channel (docs/DESIGN_SYSTEM.md
// @spec CRM-066 (docs/BACKLOG.md) — tranche 4 : les deux pastilles de santé sur la carte — docs/DESIGN_SYSTEM.md §5.65,
//       docs/SPEC-analytique.md §13.6
//       §5.59)
// @spec CRM-068 (docs/BACKLOG.md) — tranche T3a : le compte « 3/5 » de la checklist sur la carte (docs/DESIGN_SYSTEM.md §5.70)
// @spec CRM-041 (docs/BACKLOG.md) — board kanban : colonnes, glisser-déposer, menu de transitions
// @spec CRM-022 (docs/BACKLOG.md) — avatar du responsable embarqué sur la card
// @spec docs/SPEC-workflow-engine.md §7.3 (composition des colonnes), §7.4 (carte de card),
//       §7.5 (transitions atteignables), §7.6 (glisser-déposer), §7.7 (déplacement au clavier),
//       §7.8 (commentaire exigé, jamais optimiste), §7.9 (optimisme et retour arrière),
//       §7.10 (les sept refus), §7.11 (états, responsive, accessibilité)
// @spec docs/DESIGN_SYSTEM.md §5.1 (carte de card), §5.2 (colonne), §5.5 (boutons), §5.6 (badges),
//       §5.8 (états), §6 (glisser-déposer optimiste), §7 (paliers), §8 (accessibilité),
//       §9 (icônes Lucide), §12.6 (indication de débordement)
// @spec CRM-081 (docs/BACKLOG.md) — tranche 2 b : la bascule du sommeil et la pastille compacte ;
//       tranche 2 d : le geste de sommeil dans le menu de la carte
// @spec docs/SPEC-cards.md §2.6 (ordre dans une colonne), §3.5 (adresse d'une card),
//       §16.12.4 (la bascule, portée par l'adresse), §16.12.7 (la carte porte la pastille compacte),
//       §16.13.1 (le menu devient celui des actions), §16.13.2 (les deux visages du geste),
//       §16.13.3 (ce que la carte devient après le geste), §16.13.4 (les refus),
//       §16.13.5 (ce que le board annonce)
// @spec docs/DESIGN_SYSTEM.md §5.3 quinquies (la barre de bascule et la pastille compacte),
//       §5.3 sexies (le menu des actions et le sommeil qui s'y loge)
// @spec CRM-095 (docs/BACKLOG.md) — tranche T2 : « Nouvelle affaire » en tête de la barre, le formulaire
//       sous elle, et l'action de la colonne initiale vide (docs/SPEC-cards.md §18.3 ;
//       docs/DESIGN_SYSTEM.md §5.50, §5.2) ; tranche T2 ter : la saisie du motif dit qu'il est conservé
//       (INC-259, décision 612 ; docs/SPEC-workflow-engine.md §7.8 révisé)
// @spec CRM-105 (docs/BACKLOG.md) — la description d'une affaire en infobulle sur le titre de sa carte
//       (docs/DESIGN_SYSTEM.md §5.58, docs/SPEC-workflow-engine.md §7.2, décision 629)
// @spec CRM-111 (docs/BACKLOG.md) — tranche T7.5 : la pastille « aussi rattachée à N » sur la carte (docs/DESIGN_SYSTEM.md
//       §5.85)
//
// Ce composant **rend** ; il ne compose pas. Les colonnes, l'ordre, les cumuls, l'ancienneté et
// la classification des refus vivent dans `webapp/src/lib/board.ts`, où ils sont vérifiables sans
// navigateur. Le composant décide de l'apparence et du geste, jamais de la règle.
//
// Aucune règle d'accès n'est portée ici : ce que le board montre est ce que la RLS a consenti à
// rendre, et ce qu'il n'offre pas, `move_card` le refuse de son côté (CLAUDE.md §10).
// @spec CRM-133 (docs/BACKLOG.md) — tranche T2 : la description effective de l'étape, par un bouton d'information après le
//       nom de la colonne (docs/SPEC-workflow-engine.md §7 sexies.4 ; docs/DESIGN_SYSTEM.md §5.58, révisé)

import { PastilleAussiRattachee } from '../components/ui/AussiRattachee'
import { PastillesEtiquettes } from '../components/ui/PastilleEtiquette'
import {
	ArrowDown,
	ArrowUp,
	CalendarClock,
	ChevronDown,
	ChevronRight,
	Clock,
	Filter,
	GripVertical,
	Link2,
	ListChecks,
	Moon,
	Ellipsis,
	Minus,
	Pencil,
	Plus,
	Rows3,
	SquareCheck,
	Sun,
	Trash2,
	TriangleAlert,
	Unlink,
} from 'lucide-react'
import { createContext, useCallback, useContext, useEffect, useId, useMemo, useState, type ReactNode } from 'react'
// `CRM-161` T2.a (docs/SPEC-espace-courant.md §15.3) : les liens et la navigation de cet écran d'un espace mènent dans
// l'espace courant.
import { LienEspace as Link } from './LienEspace'
import { Badge, type TonBadge } from '../components/ui/Badge'
import { Avatar } from '../components/ui/Avatar'
import { Button } from '../components/ui/Button'
import { Infobulle } from '../components/ui/Infobulle'
import { BoutonDescriptionEtape } from './BoutonDescriptionEtape'
import { PastilleSante } from '../components/ui/PastilleSante'
import { lireCommerciale, lireDynamique } from '../lib/sante'
import { LiveRegion } from '../components/ui/LiveRegion'
import {
	BasculeSommeil,
	CLE_PRESET_SOMMEIL,
	PastilleSommeil,
	mentionSommeil,
} from '../components/ui/Sommeil'
import { t } from '../i18n'
import type { ModeSommeil } from '../lib/filtre-sommeil'
import { idRattachement } from '../lib/rattachements'
import {
	ECHEANCES_USUELLES,
	echeanceUsuelle,
	formaterEcheanceSommeil,
	mettreEnSommeil,
	reveiller,
	type IssueSommeil,
} from '../lib/sommeil-card'
import {
	appliquerDeplacement,
	appliquerSommeil,
	deplacerCard,
	remplacerCard,
	type CardBoard,
	type CarteBoard,
	type ColonneBoard,
	type CompteChecklist,
	type CouleurNoeud,
	type ModeleBoard,
	type RefusDeplacement,
	type TransitionBoard,
} from '../lib/board'
import {
	type CouloirBoard,
	ecrireInversions,
	estReplie,
	lireInversions,
	rattachementDeLaCarte,
	repartirParCouloir,
	type BandeBoard,
	type ContenuCouloirs,
} from '../lib/couloirs'
import {
	creerCouloir,
	deplacementDescendre,
	deplacementMonter,
	effectifExclusivite,
	placerAffaires,
	reordonnerCouloir,
	retirerCouloir,
	sortirAffaires,
	supprimerCouloir,
	type RefusCouloir,
} from '../lib/couloirs-ecriture'
import type { EtatAsync } from '../lib/async'
import type { ClientCrm } from '../lib/supabase'
import {
	ActionColonneInitiale,
	CommandeNouvelleAffaire,
	FormulaireNouvelleAffaire,
	useCreationAffaire,
	type CreationAffaire,
} from './NouvelleAffaire'
import { useRefus } from '../components/ui/RefusCommandes'
import { BarreSelection, type ModeSelection } from './BarreSelection'
import { ConfirmationArchivage } from './ConfirmationArchivage'
import { FormulaireCouloir, type IssueFormulaire, type ModeFormulaireCouloir } from './FormulaireCouloir'
import { ImportCouloir } from './ImportCouloir'
import { MenuCouloirs, type LigneMenuCouloirs } from './MenuCouloirs'

/**
 * Liseré supérieur de 3 px à la couleur du nœud (docs/DESIGN_SYSTEM.md §5.1).
 *
 * La correspondance vit à un seul endroit, avec un repli documenté vers `neutral` : la valeur
 * vient du backend, et un type ne garantit jamais une valeur (docs/SPEC-types.md). C'est le même
 * procédé que `presentation-tracks.ts` pour les pilules.
 *
 * `neutral` emploie `--color-text-3` et non `--color-border` — DÉFAUT TROUVÉ EN REGARDANT UNE
 * CAPTURE, pas en lisant un test. Écrit d'abord en `bg-border`, le liseré d'un nœud neutre était
 * **invisible** sur fond blanc : la carte de `Prospection` paraissait n'en porter aucun à côté de
 * celles de `Relance`, qui portaient le leur. `--color-text-3` est le jeton que le point neutre
 * d'un badge emploie déjà (`webapp/src/components/ui/Badge.tsx`) : un neutre discret, mais lisible.
 */
const LISERES: Readonly<Record<CouleurNoeud, string>> = {
	brand: 'bg-brand',
	success: 'bg-success',
	accent: 'bg-accent',
	danger: 'bg-danger',
	neutral: 'bg-text-3',
}

/** Ton du badge de compteur d'une colonne, par nature de son nœud (docs/DESIGN_SYSTEM.md §1). */
const TONS_KIND: Readonly<Record<string, TonBadge>> = {
	won: 'success',
	lost: 'danger',
}

/** Largeur d'une colonne : la forme du contenu attendu, pas un espacement de l'échelle fermée. */
const CLASSES_COLONNE = 'w-[288px] shrink-0 snap-start flex flex-col gap-3 min-w-0'

/**
 * Le lien de reprise du bandeau de refus — variante **secondaire** du §5.5, portée par un lien.
 *
 * Les couleurs sont posées explicitement : le bandeau écrit en `--color-danger-on-soft`, et un
 * lien qui en hériterait se lirait comme une partie du message d'erreur plutôt que comme le geste
 * qui le répare. La cible reste ≥ 40 px (§8), comme pour tout lien-commande du produit.
 */
const CLASSES_REPRISE = [
	'inline-flex items-center justify-center self-start',
	'min-h-[var(--size-target)] px-4 rounded-sm',
	'bg-surface text-ink border border-border font-medium',
	'transition-colors duration-[var(--transition-duration-fast)] hover:bg-hover',
].join(' ')

/**
 * Un montant se rend en **donnée technique** (docs/DESIGN_SYSTEM.md §2 et §5.7 bis) : monospace,
 * chiffres tabulaires. Le formatage est délégué à `Intl`, jamais construit par concaténation —
 * la place du symbole et le séparateur des milliers sont des règles de langue, pas de composant.
 */
/**
 * Les deux pastilles de santé d'une carte — `CRM-066` tranche 4 (docs/DESIGN_SYSTEM.md §5.65, docs/SPEC-analytique.md
 * §13.6). Rien n'est rendu quand la base n'en rend aucun : une affaire décidée n'a pas de score, et un conteneur vide
 * ajouterait un écart visible.
 */
function ScoresCarte({ dynamique, commerciale }: { readonly dynamique: unknown; readonly commerciale: unknown }) {
	const d = lireDynamique(dynamique)
	const s = lireCommerciale(commerciale)
	if (d === null && s === null) return null
	return (
		<div className="flex flex-wrap items-center gap-2" data-testid="scores-sante-carte">
			{d === null ? null : (
				<PastilleSante libelle={t('health.momentum.short')} score={d.score} palier={d.palier} testId="score-dynamique" />
			)}
			{s === null ? null : (
				<PastilleSante libelle={t('health.commercial.short')} score={s.score} palier={s.palier} testId="score-commercial" />
			)}
		</div>
	)
}

function formaterMontant(montant: number, devise: string): string {
	try {
		return new Intl.NumberFormat('fr-FR', {
			style: 'currency',
			currency: devise,
			maximumFractionDigits: 0,
		}).format(montant)
	} catch {
		// Une devise que le navigateur ne connaît pas ne doit pas faire tomber l'écran : le
		// montant reste lisible, suivi du code que la base porte.
		return `${new Intl.NumberFormat('fr-FR', { maximumFractionDigits: 0 }).format(montant)} ${devise}`
	}
}

export type ProprietesBoard = {
	readonly modele: ModeleBoard
	/** Cards telles que le board les affiche, état optimiste compris. */
	readonly cards: readonly CardBoard[]
	readonly onCards: (cards: readonly CardBoard[]) => void
	readonly libellesChamps: ReadonlyMap<string, string>
	readonly client: ClientCrm | null
	/** Le channel du board : celui où naît une affaire créée ici (`CRM-095`, docs/SPEC-cards.md §18.2). */
	readonly idChannel: string
	readonly slugTrack: string
	readonly slugChannel: string
	/** Le mode courant de la bascule du sommeil (§16.12.4), lu de l'adresse par l'appelant. */
	readonly modeSommeil: ModeSommeil
	readonly onModeSommeil: (mode: ModeSommeil) => void
	/**
	 * `CRM-130` T2 (docs/SPEC-couloirs.md §6.4) : les couloirs du channel, lus avec lui. Absent ou sans couloir, le board se rend
	 * exactement comme avant ; en échec, il se rend sans couloir et dit pourquoi (un défaut de couloirs ne prive jamais du board).
	 */
	readonly couloirs?: ProprietesCouloirs
	/**
	 * `CRM-130` T3 (docs/SPEC-couloirs.md §7.6) : ce que les gestes de l'écran demandent en plus — le track et l'espace où naît un couloir
	 * général, et si la personne administre l'espace (une aide d'interface : la base décide, §8). Absent, le board ne montre aucun geste
	 * sur les couloirs (il les lit, les rend et les replie, T2).
	 */
	readonly gestes?: ProprietesGestesCouloirs
}

export type ProprietesGestesCouloirs = {
	readonly idTrack: string
	readonly idWorkspace: string
	readonly estAdmin: boolean
}

/**
 * `CRM-130` T3 (§7.6) : UNE SEULE surface ouverte à la fois — formulaire, import, confirmation ou mode sélection. En ouvrir une referme
 * l'autre, sans rien perdre qui n'ait été validé. `ouvreur` est l'identifiant de la commande qui l'a ouverte : le focus lui revient.
 */
type SurfaceCouloirs =
	| { readonly genre: 'aucune' }
	| { readonly genre: 'formulaire'; readonly mode: ModeFormulaireCouloir; readonly ouvreur: string }
	| { readonly genre: 'import'; readonly ouvreur: string }
	| { readonly genre: 'confirmation'; readonly couloir: CouloirBoard; readonly pourTous: boolean; readonly ouvreur: string }
	| { readonly genre: 'selection'; readonly mode: ModeSelection; readonly ouvreur: string }

/** Ce que chaque carte lit du mode sélection (§7.6) : sa case, cochée ou éteinte. `null` hors du mode. */
type ControleSelection = {
	readonly genre: ModeSelection['genre']
	/** Les rattachements déjà dans le couloir cible (mode « ajouter » : cochés et éteints ; mode « sortir » : les seuls à porter une case). */
	readonly dansLeCouloir: ReadonlySet<string>
	readonly coches: ReadonlySet<string>
	readonly basculer: (rattachement: string) => void
}

const ContexteSelection = createContext<ControleSelection | null>(null)

const ID_BOUTON_BARRE_COULOIRS = 'couloirs-menu-barre'

/** Le bouton « Couloirs » de la barre : un secondaire du §5.5, 40 px, icône Lucide `Rows3` (docs/DESIGN_SYSTEM.md §5.119). */
const CLASSES_BOUTON_MENU = [
	'inline-flex items-center justify-center gap-2 min-h-[var(--size-target)] px-4 rounded-sm font-medium',
	'bg-surface text-ink border border-border hover:bg-hover',
	'transition-colors duration-[var(--transition-duration-fast)]',
].join(' ')

/** Le bouton d'actions d'une bande : 40 × 40, `shrink-0` — sous 768 px le nom cède la place avant lui (§7.6). */
const CLASSES_BOUTON_ICONE =
	'inline-flex size-[var(--size-target)] shrink-0 items-center justify-center rounded-sm text-text-2 transition-colors duration-[var(--transition-duration-fast)] hover:bg-hover'

export type ProprietesCouloirs = {
	readonly etat: EtatAsync<ContenuCouloirs>
	readonly relire: () => void
	/** Écrit l'état replié PARTAGÉ du channel (`lane_set_collapsed`) ; `false` si la base l'a refusé (le retour arrière est fait). */
	readonly repliPartage: (idCouloir: string, replie: boolean) => Promise<boolean>
}

/**
 * Le board d'un channel.
 *
 * L'état des cards est **détenu par l'appelant** : le déplacement optimiste et son retour arrière
 * remplacent la liste entière, et un état interne au board serait réinitialisé à chaque
 * rechargement du contenu.
 */
export function Board({
	modele,
	cards,
	onCards,
	libellesChamps,
	client,
	idChannel,
	slugTrack,
	slugChannel,
	modeSommeil,
	onModeSommeil,
	couloirs,
	gestes,
}: ProprietesBoard) {
	const creation = useCreationAffaire()
	const droitReplier = useRefus()
	const peutReplier = droitReplier.disabled !== true
	// `CRM-130` T2 : le repli que la personne a inversé pour sa seule session (§6.4, catégorie 2 de `CLAUDE.md` §11).
	const [inversions, setInversions] = useState<ReadonlySet<string>>(() => lireInversions(idChannel))
	const contenuCouloirs = couloirs?.etat.statut === 'pret' ? couloirs.etat.donnees : null
	const bandes = useMemo(
		() => (contenuCouloirs === null ? [] : repartirParCouloir(modele, contenuCouloirs)),
		[contenuCouloirs, modele],
	)
	const [idGlissee, setIdGlissee] = useState<string | null>(null)
	const [cibleSurvolee, setCibleSurvolee] = useState<string | null>(null)
	const [enCours, setEnCours] = useState<string | null>(null)
	// Le refus voyage AVEC l'affaire qu'il concerne : le bandeau doit composer l'adresse de sa
	// fiche pour offrir la reprise de la saisie (docs/SPEC-form-composer.md §4 ter.1), et le board
	// n'a aucune sélection courante à laquelle se raccrocher.
	const [refus, setRefus] = useState<{
		readonly idCard: string
		readonly refus: RefusDeplacement
	} | null>(null)
	const [annonce, setAnnonce] = useState('')
	/** Transition en attente de motif (§7.8) : le geste est suspendu, la card n'a pas bougé. */
	const [motifAttendu, setMotifAttendu] = useState<{
		readonly idCard: string
		readonly transition: TransitionBoard
	} | null>(null)

	const cardsParId = useMemo(() => new Map(cards.map((card) => [card.id, card])), [cards])

	// --- `CRM-130` T3 (docs/SPEC-couloirs.md §7.6) : les gestes de l'écran sur les couloirs -------------------------------------------
	// Le board ne porte que le MODE (une surface à la fois) et la case sous la carte : la logique est dans `lib/couloirs-ecriture.ts`,
	// les surfaces sont `FormulaireCouloir`, `ImportCouloir`, `BarreSelection` et `MenuCouloirs`. Le droit d'écrire que l'écran lit
	// (`useRefus`, `estAdmin`) est une aide d'interface : la base applique le §8 (CLAUDE.md §10).
	const [surface, setSurface] = useState<SurfaceCouloirs>({ genre: 'aucune' })
	const [coches, setCoches] = useState<ReadonlySet<string>>(new Set())
	const [enGeste, setEnGeste] = useState(false)
	const [refusSelection, setRefusSelection] = useState<RefusCouloir | null>(null)
	const [refusConfirmation, setRefusConfirmation] = useState<string | null>(null)
	const [refusGeste, setRefusGeste] = useState<RefusCouloir | null>(null)
	const gestesActifs = gestes !== undefined && couloirs !== undefined && client !== null && contenuCouloirs !== null

	/** La sélection que les cartes du board portent encore : un rattachement disparu à la relecture n'est plus envoyé. */
	const cochesValides = useMemo(() => {
		const presents = new Set(cards.flatMap((card) => (card.card_placements ?? []).map((rattachement) => rattachement.id)))
		return new Set([...coches].filter((rattachement) => presents.has(rattachement)))
	}, [cards, coches])

	const ouvrirSurface = useCallback((suivante: SurfaceCouloirs) => {
		setSurface(suivante)
		setCoches(new Set())
		setRefusSelection(null)
		setRefusConfirmation(null)
		setRefusGeste(null)
	}, [])

	/** Referme la surface ; le focus revient à la commande qui l'a ouverte, ou à `versBarre` quand celle-ci va disparaître avec le geste. */
	const fermerSurface = useCallback(
		(rendreLeFocus: boolean, versBarre = false) => {
			const ouvreur = surface.genre === 'aucune' ? null : surface.ouvreur
			setSurface({ genre: 'aucune' })
			setCoches(new Set())
			setRefusSelection(null)
			setRefusConfirmation(null)
			if (rendreLeFocus && ouvreur !== null) {
				;(versBarre ? document.getElementById(ID_BOUTON_BARRE_COULOIRS) : (document.getElementById(ouvreur) ?? document.getElementById(ID_BOUTON_BARRE_COULOIRS)))?.focus()
			}
		},
		[surface],
	)

	/** Un succès : la base le dit à la relecture, la région vivante l'annonce, la surface se referme. */
	const termine = useCallback(
		(texte: string, versBarre = false) => {
			setAnnonce(texte)
			couloirs?.relire()
			fermerSurface(true, versBarre)
		},
		[couloirs, fermerSurface],
	)

	/** Un refus d'un geste sans surface (monter, descendre, retirer) : visible, annoncé, et la relecture suit si la base l'indique. */
	const refuser = useCallback(
		(refus: RefusCouloir) => {
			setRefusGeste(refus)
			setAnnonce(t(refus.cle, refus.valeurs))
			couloirs?.relire()
		},
		[couloirs],
	)

	const deplacer = useCallback(
		async (couloir: CouloirBoard, sens: 'monter' | 'descendre') => {
			if (client === null || contenuCouloirs === null) return
			const deplacement =
				sens === 'monter' ? deplacementMonter(contenuCouloirs.couloirs, couloir.id) : deplacementDescendre(contenuCouloirs.couloirs, couloir.id)
			if (!deplacement.possible) return
			setRefusGeste(null)
			const issue = await reordonnerCouloir(client, idChannel, couloir.id, deplacement.apres)
			if (issue.statut === 'refus') return refuser(issue.refus)
			setAnnonce(t(sens === 'monter' ? 'live.lanes.up' : 'live.lanes.down', { nom: couloir.nom, rang: String(deplacement.rang), total: String(deplacement.total) }))
			couloirs?.relire()
		},
		[client, contenuCouloirs, couloirs, idChannel, refuser],
	)

	const retirer = useCallback(
		async (couloir: CouloirBoard) => {
			if (client === null) return
			setRefusGeste(null)
			const issue = await retirerCouloir(client, idChannel, couloir.id)
			if (issue.statut === 'refus') return refuser(issue.refus)
			setAnnonce(t('live.lanes.unlinked', { nom: couloir.nom }))
			couloirs?.relire()
			// La bande qui portait la commande disparaît à la relecture : le focus passe au bouton « Couloirs ».
			document.getElementById(ID_BOUTON_BARRE_COULOIRS)?.focus()
		},
		[client, couloirs, idChannel, refuser],
	)

	const confirmerSuppression = useCallback(async () => {
		if (surface.genre !== 'confirmation' || client === null) return
		setEnGeste(true)
		setRefusConfirmation(null)
		const issue = await supprimerCouloir(client, surface.couloir.id)
		setEnGeste(false)
		if (issue.statut === 'ok') return termine(t('live.lanes.deleted', { nom: surface.couloir.nom }), true)
		setRefusConfirmation(t(issue.refus.cle, issue.refus.valeurs))
		if (issue.refus.relire) couloirs?.relire()
	}, [client, couloirs, surface, termine])

	const confirmerSelection = useCallback(
		async (nom: string | null) => {
			if (surface.genre !== 'selection' || client === null) return
			const mode = surface.mode
			const rattachements = [...cochesValides]
			setEnGeste(true)
			setRefusSelection(null)
			const issue =
				mode.genre === 'creer'
					? await creerCouloir(client, { portee: 'channel', cible: idChannel, nature: 'manual', nom: nom ?? '', rattachements })
					: mode.genre === 'ajouter'
						? await placerAffaires(client, mode.couloir.id, rattachements)
						: await sortirAffaires(client, rattachements)
			setEnGeste(false)
			if (issue.statut === 'refus') {
				// Tout ou rien : un refus dit son motif dans la barre, et la sélection est conservée si elle est toujours valable.
				setRefusSelection(issue.refus)
				setAnnonce(t(issue.refus.cle, issue.refus.valeurs))
				if (!issue.refus.garderSelection) setCoches(new Set())
				if (issue.refus.relire) couloirs?.relire()
				return
			}
			const n = rattachements.length
			const compte = String(n)
			termine(
				mode.genre === 'creer'
					? n === 0
						? t('live.lanes.created', { nom: nom ?? '' })
						: t(n === 1 ? 'live.lanes.createdWith.one' : 'live.lanes.createdWith.other', { nom: nom ?? '', n: compte })
					: mode.genre === 'ajouter'
						? t(n === 1 ? 'live.lanes.placed.one' : 'live.lanes.placed.other', { nom: mode.couloir.nom, n: compte })
						: t(n === 1 ? 'live.lanes.unplaced.one' : 'live.lanes.unplaced.other', { nom: mode.couloir.nom, n: compte }),
			)
		},
		[client, couloirs, cochesValides, idChannel, surface, termine],
	)

	// `Échap` quitte le mode sélection de n'importe où dans la page (le focus peut être sur une case) et rend le focus à la commande ouvrante.
	useEffect(() => {
		if (surface.genre !== 'selection') return
		const surTouche = (evenement: KeyboardEvent) => {
			if (evenement.key !== 'Escape' || enGeste) return
			evenement.preventDefault()
			fermerSurface(true)
		}
		document.addEventListener('keydown', surTouche)
		return () => document.removeEventListener('keydown', surTouche)
	}, [enGeste, fermerSurface, surface.genre])

	// « Ajouter » et « sortir » : le focus entre sur la première case atteignable ; « par sélection » : dans le champ « Nom » (la barre le fait).
	const modeSelection = surface.genre === 'selection' ? surface.mode.genre : null
	useEffect(() => {
		if (modeSelection === null || modeSelection === 'creer') return
		const cases = [...document.querySelectorAll<HTMLInputElement>('[data-testid="case-selection"]')]
		cases.find((c) => !c.disabled && c.closest('[hidden]') === null)?.focus()
	}, [modeSelection])

	const controleSelection = useMemo<ControleSelection | null>(() => {
		if (surface.genre !== 'selection' || contenuCouloirs === null) return null
		const cible = surface.mode.genre === 'creer' ? null : surface.mode.couloir.id
		const dansLeCouloir = new Set(cible === null ? [] : [...contenuCouloirs.affectation].filter(([, lane]) => lane === cible).map(([rattachement]) => rattachement))
		return {
			genre: surface.mode.genre,
			dansLeCouloir,
			coches: cochesValides,
			basculer: (rattachement) =>
				setCoches((precedentes) => {
					const suivantes = new Set(precedentes)
					if (!suivantes.delete(rattachement)) suivantes.add(rattachement)
					return suivantes
				}),
		}
	}, [surface, contenuCouloirs, cochesValides])

	// F4 (revue de 7a) : la confirmation « pour tous » dit le nombre de channels LU À L'AFFICHAGE — un autre administrateur a pu importer le couloir ailleurs
	// depuis l'ouverture du menu : les couloirs sont relus à l'ouverture de la confirmation, et le nombre suit la lecture.
	const couloirConfirme =
		surface.genre === 'confirmation' ? (contenuCouloirs?.couloirs.find((c) => c.id === surface.couloir.id) ?? surface.couloir) : null
	const quittent =
		surface.genre === 'selection' && contenuCouloirs !== null && surface.mode.genre !== 'sortir'
			? effectifExclusivite([...cochesValides], contenuCouloirs, surface.mode.genre === 'creer' ? null : surface.mode.couloir.id)
			: 0

	const lignesBarre: readonly LigneMenuCouloirs[] = [
		{
			cle: 'regle',
			libelle: t('lanes.menu.nouveauRegle'),
			icone: <Filter size={16} />,
			eteinte: !peutReplier,
			onChoisir: () => ouvrirSurface({ genre: 'formulaire', mode: { genre: 'creer' }, ouvreur: ID_BOUTON_BARRE_COULOIRS }),
		},
		{
			cle: 'selection',
			libelle: t('lanes.menu.nouveauSelection'),
			icone: <ListChecks size={16} />,
			eteinte: !peutReplier,
			onChoisir: () => ouvrirSurface({ genre: 'selection', mode: { genre: 'creer' }, ouvreur: ID_BOUTON_BARRE_COULOIRS }),
		},
		{
			cle: 'importer',
			libelle: t('lanes.menu.importer'),
			icone: <Link2 size={16} />,
			eteinte: !peutReplier,
			onChoisir: () => ouvrirSurface({ genre: 'import', ouvreur: ID_BOUTON_BARRE_COULOIRS }),
		},
	]

	/** Le menu d'une bande (§7.6) : les lignes selon la nature et la portée du couloir ; une ligne éteinte reste, `aria-disabled`. */
	const menuBande = (couloir: CouloirBoard, bande: BandeBoard) => {
		if (!gestesActifs || contenuCouloirs === null || gestes === undefined) return null
		const idBouton = `couloir-menu-${couloir.id}`
		const generale = couloir.portee !== 'channel'
		const reservee = generale && !gestes.estAdmin
		const monter = deplacementMonter(contenuCouloirs.couloirs, couloir.id)
		const descendre = deplacementDescendre(contenuCouloirs.couloirs, couloir.id)
		const lignes: LigneMenuCouloirs[] = [
			{
				cle: 'modifier',
				libelle: t('lanes.action.modifier'),
				icone: <Pencil size={16} />,
				eteinte: !peutReplier || reservee,
				onChoisir: () => ouvrirSurface({ genre: 'formulaire', mode: { genre: 'modifier', couloir }, ouvreur: idBouton }),
			},
			{
				cle: 'monter',
				libelle: t('lanes.action.monter'),
				icone: <ArrowUp size={16} />,
				eteinte: !peutReplier || !monter.possible,
				onChoisir: () => void deplacer(couloir, 'monter'),
			},
			{
				cle: 'descendre',
				libelle: t('lanes.action.descendre'),
				icone: <ArrowDown size={16} />,
				eteinte: !peutReplier || !descendre.possible,
				onChoisir: () => void deplacer(couloir, 'descendre'),
			},
			...(couloir.nature === 'manual'
				? [
						{
							cle: 'ajouter',
							libelle: t('lanes.action.ajouter'),
							icone: <Plus size={16} />,
							eteinte: !peutReplier,
							onChoisir: () => ouvrirSurface({ genre: 'selection', mode: { genre: 'ajouter', couloir }, ouvreur: idBouton }),
						},
						{
							cle: 'sortir',
							libelle: t('lanes.action.sortir'),
							icone: <Minus size={16} />,
							eteinte: !peutReplier || bande.nombre === 0,
							onChoisir: () => ouvrirSurface({ genre: 'selection', mode: { genre: 'sortir', couloir }, ouvreur: idBouton }),
						},
					]
				: []),
			...(couloir.importe
				? [
						{
							cle: 'retirer',
							libelle: t('lanes.action.retirer'),
							icone: <Unlink size={16} />,
							eteinte: !peutReplier,
							onChoisir: () => void retirer(couloir),
						},
						{
							cle: 'supprimer-tous',
							libelle: t('lanes.action.supprimerTous'),
							icone: <Trash2 size={16} />,
							danger: true,
							eteinte: !gestes.estAdmin,
							onChoisir: () => {
								ouvrirSurface({ genre: 'confirmation', couloir, pourTous: true, ouvreur: idBouton })
								couloirs?.relire()
							},
						},
					]
				: [
						{
							cle: 'supprimer',
							libelle: t('lanes.action.supprimer'),
							icone: <Trash2 size={16} />,
							danger: true,
							eteinte: !peutReplier,
							onChoisir: () => ouvrirSurface({ genre: 'confirmation', couloir, pourTous: false, ouvreur: idBouton }),
						},
					]),
		]
		const motif = !peutReplier ? t('rights.readonly.channel') : reservee ? t('lanes.menu.motif.admin') : null
		return (
			<MenuCouloirs
				idBouton={idBouton}
				testId="couloir-menu"
				libelleBouton={t('lanes.bande.menu', { nom: couloir.nom })}
				titrePanneau={t('lanes.bande.menu', { nom: couloir.nom })}
				contenuBouton={<Ellipsis aria-hidden="true" size={16} />}
				classeBouton={CLASSES_BOUTON_ICONE}
				lignes={lignes}
				motif={motif}
				{...(droitReplier['aria-describedby'] === undefined ? {} : { idMotifPage: droitReplier['aria-describedby'] })}
			/>
		)
	}

	/**
	 * Replier ou déplier un couloir (§6.4). Qui écrit les affaires du channel le fait POUR TOUT LE MONDE (`lane_set_collapsed`, refusé
	 * par la base à qui ne le peut pas) ; les autres inversent l'état pour leur seule session, sans toucher à l'état partagé.
	 */
	const basculerCouloir = useCallback(
		async (couloir: CouloirBoard) => {
			if (couloirs === undefined) return
			const cible = !estReplie(couloir, inversions)
			const suivantes = new Set(inversions)
			if (peutReplier) {
				if (suivantes.delete(couloir.id)) {
					setInversions(suivantes)
					ecrireInversions(idChannel, suivantes)
				}
				const accepte = await couloirs.repliPartage(couloir.id, cible)
				setAnnonce(t(!accepte ? 'live.lanes.refused' : cible ? 'live.lanes.collapsed' : 'live.lanes.expanded'))
				return
			}
			if (!suivantes.delete(couloir.id)) suivantes.add(couloir.id)
			setInversions(suivantes)
			ecrireInversions(idChannel, suivantes)
			setAnnonce(t(cible ? 'live.lanes.session.collapsed' : 'live.lanes.session.expanded'))
		},
		[couloirs, idChannel, inversions, peutReplier],
	)

	/**
	 * Début et fin d'un glissement. La fin éteint **aussi** l'indication de dépôt : c'est le seul
	 * endroit qui le fait, faute de pouvoir se fier à `dragleave` (voir la colonne ci-dessous).
	 */
	const glisser = useCallback((idCard: string | null) => {
		setIdGlissee(idCard)
		if (idCard === null) setCibleSurvolee(null)
	}, [])

	const executer = useCallback(
		async (idCard: string, transition: TransitionBoard, commentaire: string | null) => {
			if (client === null) return
			const avant = cards
			setRefus(null)
			setEnCours(idCard)
			// L'optimisme n'a pas lieu quand un motif était exigé : la card a déjà attendu la
			// saisie, la déplacer maintenant puis la remettre en place serait un clignotement.
			if (commentaire === null) onCards(appliquerDeplacement(cards, idCard, transition.versEtape.id))
			const carte = cardsParId.get(idCard)
			if (carte === undefined) return
			const resultat = await deplacerCard(
				client,
				carte,
				transition.versEtape.id,
				commentaire,
				libellesChamps,
			)
			setEnCours(null)
			if (resultat.statut === 'ok') {
				onCards(remplacerCard(avant, resultat.card))
				setAnnonce(`${t('live.board.moved')} ${transition.versEtape.libelle}`)
				// `CRM-130` T2 (§6.4) : un déplacement d'étape peut changer le couloir qu'une règle donne à l'affaire — la base le dit à la relecture.
				couloirs?.relire()
				return
			}
			// Retour arrière **exact** : la liste d'avant le geste, jamais une reconstruction
			// (docs/DESIGN_SYSTEM.md §6, docs/SPEC-workflow-engine.md §7.9).
			onCards(avant)
			setRefus({ idCard, refus: resultat.refus })
			setAnnonce(t('live.board.refused'))
		},
		[cards, cardsParId, client, couloirs, libellesChamps, onCards],
	)

	const demander = useCallback(
		(idCard: string, transition: TransitionBoard) => {
			if (transition.requiertCommentaire) {
				setRefus(null)
				setMotifAttendu({ idCard, transition })
				return
			}
			void executer(idCard, transition, null)
		},
		[executer],
	)

	/**
	 * Les deux gestes du sommeil, appelés depuis le menu d'une carte (§16.13.2).
	 *
	 * L'appel vit ICI plutôt que dans le menu pour la même raison que `executer` : la liste des
	 * cards est détenue par l'appelant du board, et c'est elle que le succès met à jour. Le menu,
	 * lui, reçoit l'issue en retour — il en tire sa mention et décide de rester ouvert ou non
	 * (§16.13.4), sans avoir à connaître le client ni la liste.
	 *
	 * AUCUN OPTIMISME (§16.13.3) : la carte ne bouge qu'après la réponse. Le déplacement, lui, est
	 * optimiste parce qu'il rend la main au geste suivant ; le sommeil fait **disparaître** sa
	 * carte, et une disparition qu'il faudrait annuler serait plus déroutante qu'une attente.
	 */
	const gesteSommeil = useCallback(
		async (idCard: string, until: string | null): Promise<IssueSommeil> => {
			// `until === null` n'est jamais émis par le board — les quatre échéances usuelles sont
			// toujours des dates —, et c'est ce qui distingue les deux gestes ici : réveiller, c'est
			// demander « plus d'échéance ».
			if (client === null) return 'reseau'
			// Le geste désigne le RATTACHEMENT de l'affaire (`CRM-111` T2.3.1). Une affaire dont aucun rattachement n'est
			// lisible est absente pour ce geste, comme le serveur le dirait (`card_not_found`).
			const carte = cardsParId.get(idCard)
			const rattachement = carte === undefined ? null : idRattachement(carte)
			if (rattachement === null) {
				setAnnonce(t(mentionSommeil('introuvable') ?? 'board.refusal.unknown'))
				return 'introuvable'
			}
			const resultat =
				until === null
					? await reveiller(client, rattachement)
					: await mettreEnSommeil(client, rattachement, until)
			if (resultat.issue !== 'endormie' && resultat.issue !== 'reveillee') {
				setAnnonce(t(mentionSommeil(resultat.issue) ?? 'board.refusal.unknown'))
				return resultat.issue
			}
			onCards(appliquerSommeil(cards, idCard, resultat.ligne.snoozed_until))
			if (resultat.issue === 'reveillee') {
				setAnnonce(t('live.board.woken'))
				return resultat.issue
			}
			// Une échéance que `Date` ne sait pas lire n'est pas un sommeil au sens du prédicat
			// (§16.11.1) : la carte reste rendue, et annoncer « mise en sommeil » serait faux. Le
			// serveur n'en rend pas, mais le type ne le garantit pas — l'annonce dit alors que la
			// demande n'a pas produit ce qui était attendu, plutôt que d'inventer une date.
			const courte = formaterEcheanceSommeil(resultat.ligne.snoozed_until)
			setAnnonce(
				courte === null
					? t('board.refusal.unknown')
					: t('live.board.snoozed', { echeance: courte }),
			)
			return resultat.issue
		},
		[cards, cardsParId, client, onCards],
	)

	const deposer = useCallback(
		(colonne: ColonneBoard) => {
			setCibleSurvolee(null)
			const idCard = idGlissee
			setIdGlissee(null)
			if (idCard === null) return
			const card = cardsParId.get(idCard)
			if (card === undefined) return
			const transition = transitionDepuis(modele, card.current_step_id, colonne.etape.id)
			// Une colonne non atteignable n'est pas une cible de dépôt (§7.6) : le navigateur
			// refuse déjà le geste faute de `preventDefault`. Ce garde-fou existe pour le cas où
			// l'état de glissement aurait changé entre le survol et le dépôt.
			if (transition === undefined) return
			demander(idCard, transition)
		},
		[cardsParId, demander, idGlissee, modele],
	)

	return (
		<div className="flex flex-col gap-3 min-h-0">
			<LiveRegion libelle={t('live.board.aria')} message={annonce} />
			{/* LA BARRE DU BOARD — deux contrôles depuis `CRM-095` (§5.50) : « Nouvelle affaire » EN TÊTE,
			    créer précédant filtrer, puis la bascule du sommeil (§5.3 quinquies). Elle reste rendue
			    **y compris sur un board vide** : la bascule est la cause possible de ce vide, et la
			    commande le geste qui le comble. La bascule garde son propre groupe étiqueté : la commande
			    n'est pas un réglage d'affichage, et l'étiquette du groupe la décrirait mal. */}
			<div data-testid="barre-board" className="flex flex-wrap items-center gap-3">
				<CommandeNouvelleAffaire creation={creation} />
				<div
					data-testid="barre-sommeil-board"
					role="group"
					aria-label={t('sommeil.barre.aria')}
					className="flex flex-wrap items-center gap-3"
				>
					<BasculeSommeil mode={modeSommeil} onMode={onModeSommeil} />
				</div>
				{/* `CRM-130` T3 (§7.6) : « Couloirs », après la commande et la bascule, rendu à tous les rôles — un lecteur l'ouvre et lit ses
				    trois lignes éteintes avec le motif de lecture seule de la page ; la base refuse (§8). */}
				{!gestesActifs ? null : (
					<MenuCouloirs
						idBouton={ID_BOUTON_BARRE_COULOIRS}
						testId="couloirs-menu"
						libelleBouton={t('lanes.menu.bouton')}
						titrePanneau={t('lanes.menu.panneau')}
						contenuBouton={
							<>
								<Rows3 aria-hidden="true" size={16} />
								<span>{t('lanes.menu.bouton')}</span>
							</>
						}
						classeBouton={CLASSES_BOUTON_MENU}
						lignes={lignesBarre}
						motif={peutReplier ? null : t('rights.readonly.channel')}
						{...(droitReplier['aria-describedby'] === undefined ? {} : { idMotifPage: droitReplier['aria-describedby'] })}
					/>
				)}
			</div>
			{/* Le formulaire s'ouvre SOUS la barre, sur toute la largeur utile (§5.50). */}
			{!creation.ouvert ? null : (
				<FormulaireNouvelleAffaire
					creation={creation}
					client={client}
					idChannel={idChannel}
					slugTrack={slugTrack}
					slugChannel={slugChannel}
				/>
			)}
			{/* `CRM-130` T3 (§7.6) : une seule surface à la fois, dans le flux sous la barre — jamais une modale. */}
			{!gestesActifs || gestes === undefined || client === null ? null : surface.genre === 'formulaire' ? (
				<FormulaireCouloir
					key={surface.mode.genre === 'modifier' ? surface.mode.couloir.id : 'nouveau'}
					mode={surface.mode}
					client={client}
					idChannel={idChannel}
					idTrack={gestes.idTrack}
					idWorkspace={gestes.idWorkspace}
					etapes={modele.colonnes.map((colonne) => colonne.etape)}
					estAdmin={gestes.estAdmin}
					onTermine={(issue: IssueFormulaire) =>
						termine(t(issue.genre === 'cree' ? 'live.lanes.created' : 'live.lanes.saved', { nom: issue.nom }))
					}
					onAnnuler={() => fermerSurface(true)}
					onRelire={() => couloirs?.relire()}
				/>
			) : surface.genre === 'import' ? (
				<ImportCouloir
					client={client}
					idChannel={idChannel}
					onImporte={(nom) => termine(t('live.lanes.imported', { nom }))}
					onFermer={() => fermerSurface(true)}
					onRelire={() => couloirs?.relire()}
				/>
			) : surface.genre === 'confirmation' ? (
				<ConfirmationArchivage
					question={t(surface.pourTous ? 'lanes.delete.tous.question' : 'lanes.delete.question', { nom: surface.couloir.nom })}
					corps={
						surface.pourTous
							? t((couloirConfirme ?? surface.couloir).nombreChannels === 1 ? 'lanes.delete.tous.corps.one' : 'lanes.delete.tous.corps.other', {
									n: String((couloirConfirme ?? surface.couloir).nombreChannels),
								})
							: t('lanes.delete.corps')
					}
					refus={refusConfirmation}
					enCours={enGeste}
					onConfirmer={() => void confirmerSuppression()}
					onAnnuler={() => fermerSurface(true)}
					fermerParEchap
					libelleAction={t('lanes.delete.action')}
				/>
			) : null}
			{/* Le refus d'un geste sans surface (monter, descendre, retirer) : visible, jamais le code de la base. */}
			{refusGeste === null ? null : (
				<div
					role="alert"
					data-testid="refus-geste-couloir"
					data-refus={refusGeste.cle}
					className="flex items-start gap-2 rounded-sm bg-danger-soft text-danger-on-soft p-3 text-sm"
				>
					<TriangleAlert aria-hidden="true" size={16} strokeWidth={2} className="shrink-0 mt-1" />
					<p className="min-w-0 grow">{t(refusGeste.cle, refusGeste.valeurs)}</p>
					<Button variante="discret" taille="compacte" onClick={() => setRefusGeste(null)} data-testid="fermer-refus-geste-couloir">
						{t('lanes.form.fermer')}
					</Button>
				</div>
			)}
			{refus === null ? null : (
				<BandeauRefus
					refus={refus.refus}
					cheminReprise={cheminReprise(slugTrack, slugChannel, refus.idCard, refus.refus)}
					onFermer={() => setRefus(null)}
				/>
			)}
			{motifAttendu === null ? null : (
				<SaisieMotif
					transition={motifAttendu.transition}
					onAnnuler={() => setMotifAttendu(null)}
					onValider={(motif) => {
						const attendu = motifAttendu
						setMotifAttendu(null)
						void executer(attendu.idCard, attendu.transition, motif)
					}}
				/>
			)}
			{/* Point de repère sémantique étiqueté (docs/DESIGN_SYSTEM.md §8), et conteneur du
			    défilement horizontal : la page ne défile jamais de ce côté (§7), et le débordement
			    est **signalé** par `.indique-debordement-x` — dont la portée annonçait nommément
			    « le board (`CRM-041`) » (§12.6). L'ancrage colonne par colonne sous 768 px est
			    obtenu par `scroll-snap`. */}
			{/* `CRM-130` T2 (§6.3) : un défaut de lecture des couloirs ne prive JAMAIS du board — il se rend sans couloir, et le dit. */}
			{couloirs?.etat.statut !== 'erreur' ? null : (
				<div
					role="status"
					data-testid="couloirs-erreur"
					className="flex flex-wrap items-center gap-3 rounded-lg border border-border bg-surface px-4 py-3 text-sm text-text-2"
				>
					<TriangleAlert aria-hidden="true" size={16} className="text-danger shrink-0" />
					<span>{t('lanes.error')}</span>
					<Button variante="discret" onClick={couloirs.relire} data-testid="couloirs-reessayer">
						{t('lanes.error.retry')}
					</Button>
				</div>
			)}
			<ContexteSelection.Provider value={controleSelection}>
			<section
				aria-label={t('board.aria')}
				data-testid="board"
				className="overflow-x-auto indique-debordement-x snap-x snap-mandatory pb-3 [container-type:inline-size]"
			>
				{bandes.length === 0 ? (
					<ol className="flex gap-4 items-start min-w-0">
						{modele.colonnes.map((colonne) => (
							<Colonne
								key={colonne.etape.id}
								colonne={colonne}
								modele={modele}
								idGlissee={idGlissee}
								survolee={cibleSurvolee === colonne.etape.id}
								enCours={enCours}
								slugTrack={slugTrack}
								slugChannel={slugChannel}
								cardsParId={cardsParId}
								creation={creation}
								onSurvol={setCibleSurvolee}
								onGlisser={glisser}
								onDeposer={deposer}
								onTransition={demander}
								onSommeil={gesteSommeil}
							/>
						))}
					</ol>
				) : (
					<div className="flex flex-col gap-4 w-max min-w-full">
						{/* UNE SEULE rangée d'en-têtes, collante : chaque bande ne répète que ses cartes (§6.1). */}
						<ol
							aria-label={t('lanes.columns.aria')}
							data-testid="entete-colonnes"
							className="flex gap-4 items-start sticky top-0 z-10"
						>
							{modele.colonnes.map((colonne) => (
								<li key={colonne.etape.id} className="w-[288px] shrink-0 min-w-0" data-etape={colonne.etape.id}>
									<EnteteColonne colonne={colonne} survolee={cibleSurvolee === colonne.etape.id} />
								</li>
							))}
						</ol>
						{bandes.map((bande) => (
							<BandeCouloir
								key={bande.id}
								bande={bande}
								replie={bande.couloir === null ? false : estReplie(bande.couloir, inversions)}
								modele={modele}
								idGlissee={idGlissee}
								cibleSurvolee={cibleSurvolee}
								enCours={enCours}
								slugTrack={slugTrack}
								slugChannel={slugChannel}
								cardsParId={cardsParId}
								creation={creation}
								onBasculer={basculerCouloir}
								onSurvol={setCibleSurvolee}
								onGlisser={glisser}
								onDeposer={deposer}
								onTransition={demander}
								onSommeil={gesteSommeil}
								actions={menuBande}
							/>
						))}
					</div>
				)}
			</section>
			</ContexteSelection.Provider>
			{surface.genre !== 'selection' ? null : (
				<BarreSelection
					key={surface.mode.genre === 'creer' ? 'creer' : `${surface.mode.genre}-${surface.mode.couloir.id}`}
					mode={surface.mode}
					nombre={cochesValides.size}
					quittent={quittent}
					enCours={enGeste}
					refus={refusSelection}
					onConfirmer={(nom) => void confirmerSelection(nom)}
					onAnnuler={() => fermerSurface(true)}
				/>
			)}
		</div>
	)
}

/** La transition déclarée d'une étape vers une autre, ou `undefined` s'il n'y en a pas (§7.5). */
function transitionDepuis(
	modele: ModeleBoard,
	depuisEtapeId: string,
	versEtapeId: string,
): TransitionBoard | undefined {
	return modele.colonnes
		.find((colonne) => colonne.etape.id === depuisEtapeId)
		?.transitions.find((transition) => transition.versEtape.id === versEtapeId)
}

function Colonne({
	colonne,
	modele,
	idGlissee,
	survolee,
	enCours,
	slugTrack,
	slugChannel,
	cardsParId,
	creation,
	onSurvol,
	onGlisser,
	onDeposer,
	onTransition,
	onSommeil,
	bande,
}: {
	/** `CRM-130` T2 : l'identifiant de la bande dont cette cellule est une part ; sans lui, c'est la colonne entière, avec son en-tête. */
	readonly bande?: string
	readonly colonne: ColonneBoard
	readonly modele: ModeleBoard
	readonly idGlissee: string | null
	readonly survolee: boolean
	readonly enCours: string | null
	readonly slugTrack: string
	readonly slugChannel: string
	readonly cardsParId: ReadonlyMap<string, CardBoard>
	readonly creation: CreationAffaire
	readonly onSurvol: (idEtape: string | null) => void
	readonly onGlisser: (idCard: string | null) => void
	readonly onDeposer: (colonne: ColonneBoard) => void
	readonly onTransition: (idCard: string, transition: TransitionBoard) => void
	readonly onSommeil: (idCard: string, until: string | null) => Promise<IssueSommeil>
}) {
	const glissee = idGlissee === null ? undefined : cardsParId.get(idGlissee)
	const atteignable =
		glissee !== undefined &&
		transitionDepuis(modele, glissee.current_step_id, colonne.etape.id) !== undefined

	return (
		<li
			data-testid="colonne"
			data-etape={colonne.etape.id}
			{...(bande === undefined ? {} : { 'data-bande': bande })}
			data-atteignable={atteignable ? 'oui' : 'non'}
			data-survolee={survolee ? 'oui' : 'non'}
			className={CLASSES_COLONNE}
			onDragOver={(evenement) => {
				// Une cible non atteignable n'appelle **pas** `preventDefault` : le dépôt est alors
				// refusé par le navigateur lui-même, le pointeur affiche l'interdit et aucun
				// `drop` n'est émis (§7.6). Le refus visuel ne coûte donc aucune comparaison au
				// moment du dépôt.
				if (!atteignable) return
				evenement.preventDefault()
				evenement.dataTransfer.dropEffect = 'move'
				onSurvol(colonne.etape.id)
			}}
			// AUCUN `onDragLeave`, ET C'EST UNE DÉGRADATION DU HARNAIS QUI L'A IMPOSÉ. La première
			// écriture y éteignait l'indication de dépôt. MESURÉ dans Chromium : `dragleave` remonte
			// des enfants, et son `relatedTarget` est **nul** pendant un glisser-déposer — il n'y a
			// donc aucun moyen de distinguer « le pointeur quitte la colonne » de « le pointeur
			// entre dans une carte de la colonne ». L'indication s'éteignait aussitôt allumée, ce
			// qui la rendait inobservable : la dégradation D7 passait inaperçue, et le clignotement
			// contredisait docs/DESIGN_SYSTEM.md §6.
			//
			// L'état de survol est **unique pour tout le board** : passer d'une colonne à l'autre
			// l'écrase, et la fin du glissement l'éteint (`onDragEnd` de la carte). Aucun événement
			// de sortie n'est nécessaire.
			onDrop={(evenement) => {
				if (!atteignable) return
				evenement.preventDefault()
				onDeposer(colonne)
			}}
		>
			{bande === undefined ? <EnteteColonne colonne={colonne} survolee={survolee} collant /> : null}

			{colonne.cartes.length === 0 && bande !== undefined ? (
				// Une cellule vide d'une bande ne répète pas « Aucune affaire à cette étape » dans chaque couloir : la zone garde sa place
				// de dépôt, et c'est la bande entière qui dit son vide (§6.3).
				<div aria-hidden="true" className={['min-h-[var(--size-target)] rounded-sm', survolee ? 'outline-2 outline-dashed outline-brand' : ''].join(' ')} />
			) : colonne.cartes.length === 0 ? (
				<div className="flex flex-col gap-3 px-3 py-4">
					<p data-testid="colonne-vide" className="text-sm text-text-3">
						{t('board.column.empty')}
					</p>
					{/* L'ACTION VIT DANS LA SEULE COLONNE DE L'ÉTAPE INITIALE (§5.2) : une affaire naît là et
					    nulle part ailleurs (docs/SPEC-cards.md §18.2), et les autres colonnes vides gardent
					    leur seul message — y offrir le geste ferait croire qu'il y dépose l'affaire. */}
					{!colonne.etape.initiale ? null : <ActionColonneInitiale creation={creation} />}
				</div>
			) : (
				<ol className="flex flex-col gap-3 min-w-0">
					{colonne.cartes.map((carte) => (
						<CarteDeCard
							key={carte.card.id}
							carte={carte}
							couleur={colonne.etape.couleur}
							transitions={colonne.transitions}
							enCours={enCours === carte.card.id}
							slugTrack={slugTrack}
							slugChannel={slugChannel}
							onGlisser={onGlisser}
							onTransition={onTransition}
							onSommeil={onSommeil}
						/>
					))}
				</ol>
			)}
		</li>
	)
}

/**
 * L'en-tête d'une colonne : libellé, description, compteur et cumul — ceux de TOUTE la colonne, toutes bandes confondues (§6.1).
 * Collant seul, hors d'une rangée d'en-têtes qui l'est déjà.
 */
function EnteteColonne({
	colonne,
	survolee,
	collant = false,
}: {
	readonly colonne: ColonneBoard
	readonly survolee: boolean
	readonly collant?: boolean
}) {
	return (
		<div
			data-testid="entete-colonne"
			className={[
				collant ? 'sticky top-0 z-10' : '',
				'bg-bg rounded-sm px-3 py-2 flex flex-col gap-1',
				survolee ? 'outline-2 outline-dashed outline-brand' : '',
			].join(' ')}
		>
			<div className="flex items-center justify-between gap-2 min-w-0">
				<div className="flex items-center gap-1 min-w-0">
					<h3 className="truncate min-w-0" title={colonne.etape.libelle}>
						{colonne.etape.libelle}
					</h3>
					<BoutonDescriptionEtape
						etape={colonne.etape.libelle}
						description={colonne.etape.description}
						testId="description-colonne"
					/>
				</div>
				<Badge ton={TONS_KIND[colonne.etape.kind] ?? 'neutre'}>{colonne.cartes.length}</Badge>
			</div>
			{colonne.cumul === null ? null : (
				<code data-testid="cumul-colonne" className="text-text-2">
					{formaterMontant(colonne.cumul.montant, colonne.cumul.devise)}
				</code>
			)}
		</div>
	)
}

/**
 * Une bande du board (`CRM-130` T2, §6.1) : l'en-tête du couloir — replier, nom, nombre d'affaires, nature, import — puis, déplié,
 * une cellule par étape. « Hors couloir » est une bande qui ne se replie pas et n'est pas un couloir (§6.2). L'en-tête reste visible
 * à gauche quand le board défile (`sticky left-0`) ; aucune cellule n'est une cible de dépôt « pour le couloir » : déposer dans une
 * cellule est un déplacement d'étape, rien d'autre (§6.3).
 */
function BandeCouloir({
	bande,
	replie,
	modele,
	idGlissee,
	cibleSurvolee,
	enCours,
	slugTrack,
	slugChannel,
	cardsParId,
	creation,
	onBasculer,
	onSurvol,
	onGlisser,
	onDeposer,
	onTransition,
	onSommeil,
	actions,
}: {
	/** `CRM-130` T3 : le menu d'actions du couloir (§7.6), rendu après ses icônes ; absent, l'en-tête est celui de T2. */
	readonly actions?: (couloir: CouloirBoard, bande: BandeBoard) => ReactNode
	readonly bande: BandeBoard
	readonly replie: boolean
	readonly modele: ModeleBoard
	readonly idGlissee: string | null
	readonly cibleSurvolee: string | null
	readonly enCours: string | null
	readonly slugTrack: string
	readonly slugChannel: string
	readonly cardsParId: ReadonlyMap<string, CardBoard>
	readonly creation: CreationAffaire
	readonly onBasculer: (couloir: CouloirBoard) => void
	readonly onSurvol: (idEtape: string | null) => void
	readonly onGlisser: (idCard: string | null) => void
	readonly onDeposer: (colonne: ColonneBoard) => void
	readonly onTransition: (idCard: string, transition: TransitionBoard) => void
	readonly onSommeil: (idCard: string, until: string | null) => Promise<IssueSommeil>
}) {
	const idZone = useId()
	const couloir = bande.couloir
	const nom = couloir === null ? t('lanes.out') : couloir.nom
	const nombre = bande.nombre === 1 ? t('lanes.count.one') : t('lanes.count.other', { n: String(bande.nombre) })
	return (
		<section
			aria-label={couloir === null ? t('lanes.out.aria') : t('lanes.band.aria', { nom })}
			data-testid={couloir === null ? 'bande-hors-couloir' : 'bande'}
			data-bande={bande.id}
			{...(couloir === null ? {} : { 'data-couloir': couloir.id })}
			className="flex flex-col gap-3"
		>
			{/* Borné par la largeur VISIBLE du board (`100cqw`, le conteneur de défilement) et non par celle de ses colonnes : sous 768 px,
			    un nom long se tronque et laisse voir le nombre d'affaires et la nature du couloir (§6.1 ; DESIGN_SYSTEM §7). */}
			<div
				data-testid="entete-bande"
				className="sticky left-0 z-[1] flex w-fit max-w-[100cqw] items-center gap-2 rounded-lg border border-border bg-surface px-3 py-1 min-h-[var(--size-target)]"
			>
				{couloir === null ? null : (
					<button
						type="button"
						data-testid="bande-bascule"
						aria-expanded={!replie}
						aria-controls={idZone}
						aria-label={t(replie ? 'lanes.expand' : 'lanes.collapse', { nom })}
						onClick={() => onBasculer(couloir)}
						className="inline-flex size-[var(--size-target)] shrink-0 items-center justify-center rounded-sm text-text-2 transition-colors duration-[var(--transition-duration-fast)] hover:bg-hover"
					>
						{replie ? <ChevronRight aria-hidden="true" size={16} /> : <ChevronDown aria-hidden="true" size={16} />}
					</button>
				)}
				<h3 data-testid="bande-nom" className="min-w-0 truncate font-medium text-ink" title={nom}>
					{nom}
				</h3>
				{/* Le nombre ne se coupe jamais sur deux lignes : c'est le nom qui cède la place (§6.1). */}
				<span className="inline-flex shrink-0 whitespace-nowrap">
					<Badge ton="neutre">
						<span data-testid="bande-nombre">{nombre}</span>
					</Badge>
				</span>
				{couloir === null ? null : (
					<span
						data-testid="bande-nature"
						role="img"
						aria-label={t(couloir.nature === 'rule' ? 'lanes.kind.rule' : 'lanes.kind.manual')}
						title={t(couloir.nature === 'rule' ? 'lanes.kind.rule' : 'lanes.kind.manual')}
						className="inline-flex shrink-0 text-text-3"
					>
						{couloir.nature === 'rule' ? <Filter aria-hidden="true" size={16} /> : <ListChecks aria-hidden="true" size={16} />}
					</span>
				)}
				{couloir === null || !couloir.importe ? null : (
					<span
						data-testid="bande-importe"
						role="img"
						aria-label={t('lanes.imported')}
						title={t('lanes.imported')}
						className="inline-flex shrink-0 text-text-3"
					>
						<Link2 aria-hidden="true" size={16} />
					</span>
				)}
				{actions === undefined || couloir === null ? null : actions(couloir, bande)}
			</div>
			<div id={idZone} hidden={replie}>
				{bande.nombre === 0 ? (
					<p data-testid="bande-vide" className="px-3 py-2 text-sm text-text-3">
						{t('lanes.empty')}
					</p>
				) : null}
				{bande.nombre === 0 ? null : (
					<ol className="flex gap-4 items-start min-w-0">
						{bande.colonnes.map((colonne) => (
							<Colonne
								key={colonne.etape.id}
								bande={bande.id}
								colonne={colonne}
								modele={modele}
								idGlissee={idGlissee}
								survolee={cibleSurvolee === colonne.etape.id}
								enCours={enCours}
								slugTrack={slugTrack}
								slugChannel={slugChannel}
								cardsParId={cardsParId}
								creation={creation}
								onSurvol={onSurvol}
								onGlisser={onGlisser}
								onDeposer={onDeposer}
								onTransition={onTransition}
								onSommeil={onSommeil}
							/>
						))}
					</ol>
				)}
			</div>
		</section>
	)
}

function CarteDeCard({
	carte,
	couleur,
	transitions,
	enCours,
	slugTrack,
	slugChannel,
	onGlisser,
	onTransition,
	onSommeil,
}: {
	readonly carte: CarteBoard
	readonly couleur: CouleurNoeud
	readonly transitions: readonly TransitionBoard[]
	readonly enCours: boolean
	readonly slugTrack: string
	readonly slugChannel: string
	readonly onGlisser: (idCard: string | null) => void
	readonly onTransition: (idCard: string, transition: TransitionBoard) => void
	readonly onSommeil: (idCard: string, until: string | null) => Promise<IssueSommeil>
}) {
	const { card } = carte
	// `CRM-093` — refusée par la base, la carte ne se glisse pas : son menu porte les mêmes gestes, éteints avec le motif.
	const droit = useRefus()
	// `CRM-130` T3 (§7.6) : le mode sélection SUSPEND le glisser-déposer d'étape (poignées masquées) pour qu'un clic sur une case ne parte
	// jamais en glissement, et pose une case sous chaque carte.
	const selection = useContext(ContexteSelection)
	const rattachement = rattachementDeLaCarte(carte)
	return (
		<li
			data-testid="carte-card"
			data-card={card.id}
			data-en-cours={enCours ? 'oui' : 'non'}
			draggable={droit.disabled !== true && selection === null}
			onDragStart={(evenement) => {
				evenement.dataTransfer.effectAllowed = 'move'
				evenement.dataTransfer.setData('text/plain', card.id)
				onGlisser(card.id)
			}}
			onDragEnd={() => onGlisser(null)}
			className={[
				'bg-surface border border-border rounded-lg shadow-card overflow-hidden',
				'transition-shadow duration-[var(--transition-duration-fast)] hover:shadow-card-hover',
				enCours ? 'opacity-70' : '',
			].join(' ')}
		>
			<span aria-hidden="true" className={['block h-[3px]', LISERES[couleur]].join(' ')} />
			<div className="flex flex-col gap-2 p-3 min-w-0">
				<div className="flex items-start gap-2 min-w-0">
					{selection === null ? <GripVertical aria-hidden="true" size={16} strokeWidth={2} className="text-text-3 shrink-0" /> : null}
					{/* La description de l'affaire en infobulle sur son titre — `CRM-105`, §5.58. */}
					<Infobulle titre={card.title} description={card.description}>
						{({ idDescription }) => (
							<Link
								to={`/tracks/${slugTrack}/${slugChannel}/cards/${card.id}`}
								aria-describedby={idDescription}
								className="text-ink font-medium line-clamp-2 min-w-0 hover:text-brand"
							>
								{card.title}
							</Link>
						)}
					</Infobulle>
				</div>

				{/* LES ÉTIQUETTES — `CRM-069` T2, docs/DESIGN_SYSTEM.md §5.73 : sous le titre, trois au plus puis « +n ». */}
				<PastillesEtiquettes etiquettes={card.etiquettes ?? []} plafond={3} />

				{card.amount === null ? null : (
					<code data-testid="montant-card" className="text-text-2">
						{formaterMontant(card.amount, card.currency)}
					</code>
				)}

				{/* LES DEUX SCORES DE SANTÉ — `CRM-066` tranche 4, docs/DESIGN_SYSTEM.md §5.65 : sous le montant, avant les
				    échéances ; la ligne passe à la suivante plutôt que de déborder. Une affaire décidée n'en porte aucun —
				    l'absence n'est pas « 0 ». */}
				<ScoresCarte dynamique={card.health_momentum} commerciale={card.health_commercial} />

				{card.next_action === null ? null : (
					<p className="flex items-start gap-2 text-sm text-text-2 min-w-0">
						<CalendarClock aria-hidden="true" size={14} strokeWidth={2} className="shrink-0 mt-1" />
						<span className="line-clamp-2 min-w-0">{card.next_action}</span>
					</p>
				)}

				{card.responsable === null ? null : (
					<div className="flex justify-end">
						<Avatar
							profil={card.responsable}
							taille={32}
							libelleAccessible={t('identity.owner.aria', {
								nom: card.responsable.full_name,
							})}
						/>
					</div>
				)}

				{/* LES DEUX PASTILLES VIVENT CÔTE À CÔTE (§16.12.7), sur une ligne qui passe à la
				    suivante plutôt que de déborder : une carte fait 288 px, et « 12 jours » suivi
				    d'une date ne tient pas toujours. Le conteneur n'existe que si l'une des deux a
				    quelque chose à dire — un `div` vide ajouterait un `gap` visible sous l'avatar. */}
				{carte.seuilJours === null &&
				!carte.enSommeil &&
				card.checklist === undefined &&
				(card.autresRattachements ?? []).length === 0 ? null : (
					<div className="flex flex-wrap items-center gap-2">
						{carte.seuilJours === null ? null : (
							<p
								data-testid="anciennete"
								data-depassee={carte.ancienneteDepassee ? 'oui' : 'non'}
								className={[
									'inline-flex items-center gap-2 rounded-full px-3 py-1 text-sm w-fit',
									carte.ancienneteDepassee ? 'bg-danger-soft text-danger-on-soft' : 'bg-hover text-text-2',
								].join(' ')}
							>
								<Clock aria-hidden="true" size={14} strokeWidth={2} className="shrink-0" />
								{/* Le nombre est une donnée, le reste une traduction : jamais de phrase
								    construite par concaténation dans le composant (CLAUDE.md §23). */}
								<span>
									{carte.joursDansEtape} {t('board.age.days')}
								</span>
							</p>
						)}
						{/* Le prédicat vient de la COMPOSITION, avec l'instant du filtre (§16.12.3) : le
						    rendu ne le rejuge pas. */}
						<PastilleSommeil enSommeil={carte.enSommeil} echeance={card.snoozed_until} />
						{/* LA CHECKLIST DE L'ÉTAPE — `CRM-068` T3a, §5.70 : à côté de l'ancienneté, sa phrase pour nom accessible ;
						    tous cochés, la pastille passe en succès. */}
						{card.checklist === undefined ? null : <CompteChecklistCarte compte={card.checklist} />}
						{/* `CRM-111` T7.5, §5.85 : l'affaire est aussi dans d'autres channels — leur nom au survol et au focus. */}
						<PastilleAussiRattachee autres={card.autresRattachements ?? []} />
					</div>
				)}

				<MenuCarte
					idCard={card.id}
					titreCard={card.title}
					transitions={transitions}
					desactive={enCours}
					enSommeil={carte.enSommeil}
					onTransition={onTransition}
					onSommeil={onSommeil}
				/>
				{selection === null || rattachement === null ? null : (
					<CaseSelection selection={selection} rattachement={rattachement} titre={card.title} />
				)}
			</div>
		</li>
	)
}

/**
 * La case du mode sélection, SOUS la carte (§7.6) : un `input type="checkbox"` natif (`Tab`, `Espace`), nommé « Sélectionner « titre » ».
 * Mode « ajouter » : une carte déjà dans le couloir est cochée et éteinte, « Déjà dans ce couloir » ; mode « sortir » : seules les cartes
 * du couloir portent une case.
 */
function CaseSelection({
	selection,
	rattachement,
	titre,
}: {
	readonly selection: ControleSelection
	readonly rattachement: string
	readonly titre: string
}) {
	const dedans = selection.dansLeCouloir.has(rattachement)
	if (selection.genre === 'sortir' && !dedans) return null
	const dejaLa = selection.genre === 'ajouter' && dedans
	return (
		<label className="flex items-center gap-2 min-h-[var(--size-target)] border-t border-border pt-2 text-sm text-text-2">
			<input
				type="checkbox"
				data-testid="case-selection"
				checked={dejaLa || selection.coches.has(rattachement)}
				disabled={dejaLa}
				aria-label={dejaLa ? t('lanes.select.dejaLa') : t('lanes.select.case', { titre })}
				onChange={() => selection.basculer(rattachement)}
				className="size-6 shrink-0"
			/>
			<span aria-hidden="true">{dejaLa ? t('lanes.select.dejaLa') : t('lanes.select.court')}</span>
		</label>
	)
}

/** Le compte « 3/5 » des points de l'étape (docs/DESIGN_SYSTEM.md §5.70) ; le texte visible est caché aux lecteurs d'écran. */
function CompteChecklistCarte({ compte }: { readonly compte: CompteChecklist }) {
	const complet = compte.coches === compte.total
	const valeurs = { coches: String(compte.coches), total: String(compte.total) }
	return (
		<p
			data-testid="compte-checklist"
			data-complet={complet ? 'oui' : 'non'}
			className={[
				'relative inline-flex items-center gap-1 text-sm w-fit',
				complet ? 'rounded-full bg-success-soft px-2 text-success-on-soft' : 'text-text-2',
			].join(' ')}
		>
			<SquareCheck aria-hidden="true" size={14} strokeWidth={2} className="shrink-0" />
			<span aria-hidden="true">{t('board.checklist.count', valeurs)}</span>
			<span className="sr-only">{t(compte.coches <= 1 ? 'board.checklist.aria.one' : 'board.checklist.aria.many', valeurs)}</span>
		</p>
	)
}

/**
 * Le menu des ACTIONS d'une carte : ses déplacements, puis son sommeil — §16.13.1, §5.3 sexies.
 *
 * Patron : un bouton `aria-expanded` révélant une **liste de boutons**. Le patron ARIA
 * `menu` / `menuitem` avec `tabindex` glissant est écarté pour le motif déjà écrit au §12.1 du
 * design system à propos des onglets — il retire la navigation par `Tab` que des boutons
 * ordinaires donnent naturellement.
 *
 * IL NE S'ÉTEINT PLUS QUAND L'ÉTAPE NE DÉCLARE AUCUNE TRANSITION, et c'est une mesure qui l'impose
 * (§16.13.1) : `Socle analytique — Vertuo`, à l'étape `Livré` du seed, n'a **aucune** transition
 * sortante. Son menu éteint la privait de tout geste, alors qu'une affaire livrée est précisément
 * celle qu'on range. La phrase « Aucun déplacement déclaré depuis cette étape » n'est pas perdue :
 * elle entre dans le menu, au lieu de tenir lieu de libellé à un bouton mort.
 */
function MenuCarte({
	idCard,
	titreCard,
	transitions,
	desactive,
	enSommeil,
	onTransition,
	onSommeil,
}: {
	readonly idCard: string
	readonly titreCard: string
	readonly transitions: readonly TransitionBoard[]
	readonly desactive: boolean
	readonly enSommeil: boolean
	readonly onTransition: (idCard: string, transition: TransitionBoard) => void
	readonly onSommeil: (idCard: string, until: string | null) => Promise<IssueSommeil>
}) {
	const droit = useRefus()
	const idMenu = useId()
	const [ouvert, setOuvert] = useState(false)
	const [issue, setIssue] = useState<IssueSommeil | null>(null)
	/** La clé du geste en vol, `null` si aucun : elle éteint la section et nomme le bouton appuyé. */
	const [enVol, setEnVol] = useState<string | null>(null)

	const mention = mentionSommeil(issue)

	const jouer = useCallback(
		async (cle: string, until: string | null) => {
			setEnVol(cle)
			setIssue(null)
			const resultat = await onSommeil(idCard, until)
			setEnVol(null)
			setIssue(resultat)
			// LE MENU RESTE OUVERT SUR UN REFUS (§16.13.4) : le refermer effacerait le message avant
			// qu'il soit lu. Sur un succès il se referme — la carte disparaît ou prend sa pastille, et
			// le menu d'une carte disparue n'a rien à montrer.
			if (resultat === 'endormie' || resultat === 'reveillee') setOuvert(false)
		},
		[idCard, onSommeil],
	)

	return (
		<div
			className="flex flex-col gap-2"
			onKeyDown={(evenement) => {
				if (evenement.key !== 'Escape' || !ouvert) return
				evenement.stopPropagation()
				setOuvert(false)
				// Le focus revient au déclencheur : le perdre renverrait l'utilisateur au début
				// du document (docs/DESIGN_SYSTEM.md §8).
				evenement.currentTarget.querySelector<HTMLButtonElement>('[data-testid="menu-transitions"]')?.focus()
			}}
		>
			<Button
				variante="secondaire"
				className="w-full"
				// L'IDENTIFIANT DE TEST EST CONSERVÉ : c'est le même dévoilement, qui porte désormais
				// deux sections. Le renommer réécrirait dix-neuf assertions de deux fichiers de preuve
				// qui n'ont rien à voir avec cette tranche (CLAUDE.md §1).
				data-testid="menu-transitions"
				// Un déplacement en vol interdit d'en commencer un second sur la même card : la
				// réponse de `move_card` remplace la ligne, et deux appels concurrents feraient
				// gagner le plus lent (docs/SPEC-workflow-engine.md §7.9). Le menu n'est PLUS éteint
				// pour une absence de transition — voir l'en-tête de ce composant.
				disabled={desactive}
				aria-expanded={ouvert}
				aria-controls={idMenu}
				aria-label={`${t('board.menu.open')} ${titreCard}`}
				onClick={() => setOuvert((precedent) => !precedent)}
			>
				{t('board.menu.open')}
			</Button>
			{!ouvert ? null : (
				<div id={idMenu} data-testid="menu-carte" className="flex flex-col gap-2">
					<p className="text-xs text-text-3">{t('board.menu.section.transitions')}</p>
					{transitions.length === 0 ? (
						<p data-testid="aucune-transition" className="text-sm text-text-2">
							{t('board.menu.none')}
						</p>
					) : (
						<ul data-testid="liste-transitions" className="flex flex-col gap-2">
							{transitions.map((transition) => (
								<li key={transition.id}>
									<Button {...droit}
										variante="discret"
										className="w-full justify-start text-left"
										data-testid="transition"
										data-vers={transition.versEtape.id}
										onClick={() => {
											setOuvert(false)
											onTransition(idCard, transition)
										}}
									>
										{/* Un libellé absent est légal : le repli nomme l'étape cible par une clé
										    **paramétrée**, jamais par concaténation ici — l'ordre des mots appartient
										    à la traduction, pas au composant (§7.5, CLAUDE.md §23). */}
										{transition.libelle ??
											t('board.transition.fallback', { etape: transition.versEtape.libelle })}
									</Button>
								</li>
							))}
						</ul>
					)}

					{/* Le séparateur de 1 px entre les deux sections (§5.3 sexies). */}
					<hr aria-hidden="true" className="border-border" />
					<p className="text-xs text-text-3">{t('board.menu.section.sommeil')}</p>
					{/* LES QUATRE ÉCHÉANCES SONT RENDUES DÈS L'OUVERTURE (§16.13.2) : un panneau ouvert
					    dans un menu ouvert ferait trois niveaux pour un choix de quatre boutons. La
					    fiche, elle, garde son panneau — elle a la place, et elle porte aussi l'échéance
					    choisie, que 288 px n'admettent pas. */}
					{enSommeil ? (
						<Button {...droit}
							variante="discret"
							className="w-full justify-start text-left"
							data-testid="carte-reveiller"
							disabled={droit.disabled === true || (enVol !== null)}
							aria-label={t('card.sleep.wake.aria')}
							onClick={() => void jouer('reveil', null)}
						>
							<Sun aria-hidden="true" size={16} strokeWidth={2} />
							{t(enVol === 'reveil' ? 'card.sleep.pending' : 'card.sleep.wake')}
						</Button>
					) : (
						<ul data-testid="liste-echeances" className="flex flex-col gap-2">
							{ECHEANCES_USUELLES.map((usuelle) => (
								<li key={usuelle.cle}>
									<Button {...droit}
										variante="discret"
										className="w-full justify-start text-left"
										data-testid={`carte-sommeil-${usuelle.cle}`}
										disabled={droit.disabled === true || (enVol !== null)}
										// L'ÉCHÉANCE EST COMPTÉE DEPUIS L'INSTANT DU GESTE (§16.13.2), jamais
										// depuis l'instant du rendu du board : une carte rendue le matin et
										// endormie le soir doit dormir un jour à partir du soir.
										onClick={() => void jouer(usuelle.cle, echeanceUsuelle(usuelle.jours))}
									>
										<Moon aria-hidden="true" size={16} strokeWidth={2} />
										{t(
											enVol === usuelle.cle ? 'card.sleep.pending' : CLE_PRESET_SOMMEIL[usuelle.cle],
										)}
									</Button>
								</li>
							))}
						</ul>
					)}
					{/* Le refus est DIT, jamais avalé (§5.7, §16.13.4), avec la mention même de la fiche. */}
					{mention === null ? null : (
						<p role="alert" data-testid="carte-sommeil-mention" className="text-sm text-danger">
							{t(mention)}
						</p>
					)}
				</div>
			)}
		</div>
	)
}

/**
 * Saisie du motif exigé par une transition (§7.8).
 *
 * Elle **dit** ce que la base fait du motif — RÉVISÉ le 2026-09-29 (INC-259, décision 612) : depuis la
 * clôture d'INC-048, `move_card` l'écrit dans `card_comments`, et la saisie dit qu'il rejoint
 * l'historique de l'affaire. Elle disait jusque-là qu'il n'était pas conservé, ce qui était devenu faux.
 * Dire autre chose que ce que la base fait serait la valeur trompeuse que `CLAUDE.md` §18 proscrit.
 */
function SaisieMotif({
	transition,
	onAnnuler,
	onValider,
}: {
	readonly transition: TransitionBoard
	readonly onAnnuler: () => void
	readonly onValider: (motif: string) => void
}) {
	const droit = useRefus()
	const idChamp = useId()
	const [motif, setMotif] = useState('')
	const vide = motif.trim() === ''

	return (
		<form
			data-testid="saisie-motif"
			className="flex flex-col gap-2 bg-surface border border-border rounded-lg p-4"
			onSubmit={(evenement) => {
				evenement.preventDefault()
				if (!vide) onValider(motif)
			}}
		>
			<label htmlFor={idChamp} className="text-sm text-text-2">
				{t('board.comment.label')} {transition.versEtape.libelle}
			</label>
			<textarea
				id={idChamp}
				data-testid="champ-motif"
				rows={3}
				value={motif}
				onChange={(evenement) => setMotif(evenement.target.value)}
				className="border border-border rounded-sm p-3 text-base"
			/>
			<p data-testid="motif-conserve" className="text-sm text-text-3">
				{t('board.comment.stored')}
			</p>
			<div className="flex gap-2">
				<Button {...droit} variante="primaire" type="submit" disabled={droit.disabled === true || vide} data-testid="valider-motif">
					{t('board.comment.submit')}
				</Button>
				<Button variante="discret" onClick={onAnnuler} data-testid="annuler-motif">
					{t('board.comment.cancel')}
				</Button>
			</div>
		</form>
	)
}

/**
 * Le refus, affiché **en toutes lettres** (§7.10).
 *
 * Un message inconnu n'est pas absorbé : le libellé générique est suivi du message brut du
 * backend. Un refus muet ferait croire à un défaut d'interface.
 */
/**
 * L'adresse de reprise de la saisie — `docs/SPEC-form-composer.md` §4 ter.2.
 *
 * `null` dès que la reprise n'aurait aucun objet : un refus d'une autre nature, ou un refus pour
 * champs manquants dont le `DETAIL` n'a rendu **aucune** clé. Offrir un lien vers une fiche sans
 * rien à y mettre en évidence serait une commande morte (docs/DESIGN_SYSTEM.md §5.16).
 *
 * Les clés sont encodées : elles viennent de la base, et le §2.5 du composeur ne leur interdit
 * aucun caractère.
 */
export function cheminReprise(
	slugTrack: string,
	slugChannel: string,
	idCard: string,
	refus: RefusDeplacement,
): string | null {
	// `CRM-068` T3b (docs/DESIGN_SYSTEM.md §5.7 quinquies) : les points à cocher se reprennent dans le bloc « Checklist »
	// de la fiche, que l'ancre désigne ; sans point nommé, aucun lien — il n'y aurait rien à y mettre en évidence.
	if (refus.cle === 'checklist_incomplete') {
		return refus.pointsManquants.length === 0 ? null : `/tracks/${slugTrack}/${slugChannel}/cards/${idCard}#checklist`
	}
	if (refus.cle !== 'missing_required_fields') return null
	if (refus.clesManquantes.length === 0) return null
	const exiges = encodeURIComponent(refus.clesManquantes.join(','))
	return `/tracks/${slugTrack}/${slugChannel}/cards/${idCard}?exiges=${exiges}`
}

function BandeauRefus({
	refus,
	cheminReprise: chemin,
	onFermer,
}: {
	readonly refus: RefusDeplacement
	readonly cheminReprise: string | null
	readonly onFermer: () => void
}) {
	return (
		<div
			role="alert"
			data-testid="refus-deplacement"
			data-cle={refus.cle ?? 'inconnu'}
			className="flex items-start gap-3 bg-danger-soft text-danger-on-soft rounded-lg p-3"
		>
			<TriangleAlert aria-hidden="true" size={20} strokeWidth={2} className="shrink-0 mt-1" />
			<div className="flex flex-col gap-1 min-w-0">
				<p>{libelleRefus(refus)}</p>
				{refus.champsManquants.length === 0 ? null : (
					<ul data-testid="champs-manquants" className="list-disc pl-6">
						{refus.champsManquants.map((champ) => (
							<li key={champ}>{champ}</li>
						))}
					</ul>
				)}
				{refus.pointsManquants.length === 0 ? null : (
					<ul data-testid="points-manquants" className="list-disc pl-6">
						{refus.pointsManquants.map((point) => (
							<li key={point}>{point}</li>
						))}
					</ul>
				)}
				{refus.cle !== null ? null : (
					<code data-testid="refus-brut" className="text-text-2">
						{refus.brut}
					</code>
				)}
				{/* LA REPRISE DE LA SAISIE — docs/SPEC-form-composer.md §4 ter.1, §4 ter.2. C'est un
				    LIEN et non un bouton (docs/DESIGN_SYSTEM.md §5.7 quater) : il change d'adresse,
				    et en faire un contrôle lui retirerait le clic du milieu, le nouvel onglet et la
				    copie de l'adresse. */}
				{chemin === null ? null : (
					<Link to={chemin} data-testid="reprendre-saisie" className={CLASSES_REPRISE}>
						{refus.cle === 'checklist_incomplete' ? t('board.refusal.check') : t('board.refusal.fill')}
					</Link>
				)}
			</div>
			<Button variante="discret" onClick={onFermer} data-testid="fermer-refus" className="ml-auto">
				{t('board.refusal.dismiss')}
			</Button>
		</div>
	)
}

function libelleRefus(refus: RefusDeplacement): string {
	switch (refus.cle) {
		case 'card_not_found':
			return t('board.refusal.card_not_found')
		case 'forbidden':
			return t('board.refusal.forbidden')
		case 'step_not_in_workflow':
			return t('board.refusal.step_not_in_workflow')
		case 'transition_not_allowed':
			return t('board.refusal.transition_not_allowed')
		case 'comment_required':
			return t('board.refusal.comment_required')
		case 'missing_required_fields':
			return t('board.refusal.missing_required_fields')
		case 'checklist_incomplete':
			return t('board.refusal.checklist_incomplete')
		case 'anonyme':
			return t('board.refusal.anonyme')
		default:
			return t('board.refusal.unknown')
	}
}
