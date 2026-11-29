// @spec CRM-130 (docs/BACKLOG.md) — tranche T3 : le panneau de menu des couloirs, partagé entre le bouton « Couloirs » de la barre du
//       board et le bouton « Actions du couloir X » de chaque bande
// @spec docs/SPEC-couloirs.md §7.1 et §7.6 (« Formes de surface » : un menu est un panneau flottant ancré à sa commande, le patron du
//       menu des espaces ; une ligne éteinte reste dans le menu, `aria-disabled`, le motif en tête du panneau)
// @spec docs/DESIGN_SYSTEM.md §5.113 (le patron du menu), §5.119 (le menu des couloirs), §8 (clavier, cibles ≥ 40 px)
// @spec CLAUDE.md §10 (une ligne éteinte est une aide d'interface, jamais le garde : la base décide), §22 (accessibilité clavier)
//
// Le panneau est posé en `fixed`, à la position de sa commande : l'en-tête d'une bande vit dans le conteneur de défilement du board, qui
// rognerait un panneau absolu. Un défilement ou un redimensionnement le REPLACE sous sa commande (jamais il ne flotte à côté d'elle), et
// le referme quand la commande sort de la fenêtre. Il ne se referme pas « sur tout défilement » : le navigateur peut faire défiler la page
// pour amener la commande sous le pointeur, et un événement de défilement tardif refermerait le menu qu'on vient d'ouvrir.

import { useCallback, useEffect, useId, useLayoutEffect, useRef, useState, type KeyboardEvent, type ReactNode } from 'react'

export type LigneMenuCouloirs = {
	readonly cle: string
	readonly libelle: string
	readonly icone?: ReactNode
	/** Éteinte : la ligne reste dans le menu, `aria-disabled`, et ne fait rien (§7.6). */
	readonly eteinte?: boolean
	readonly danger?: boolean
	readonly onChoisir: () => void
}

type Proprietes = {
	/** Stable : le board y rend le focus quand une surface qu'il a ouverte se referme. */
	readonly idBouton: string
	readonly testId: string
	/** Le nom accessible du bouton (« Couloirs », « Actions du couloir X »). */
	readonly libelleBouton: string
	readonly titrePanneau: string
	readonly contenuBouton: ReactNode
	readonly classeBouton: string
	readonly lignes: readonly LigneMenuCouloirs[]
	/** Le motif qui éteint des lignes, dit en tête du panneau ; `null` : aucune ligne n'est éteinte pour un motif de droit. */
	readonly motif?: string | null
	readonly idMotifPage?: string
}

const LARGEUR_PANNEAU = 288
const MARGE = 8
/** La hauteur supposée du panneau avant sa première mesure : corrigée dans la même peinture (effet de mise en page). */
const HAUTEUR_ESTIMEE = 240

export function MenuCouloirs({ idBouton, testId, libelleBouton, titrePanneau, contenuBouton, classeBouton, lignes, motif = null, idMotifPage }: Proprietes) {
	const [ouvert, setOuvert] = useState(false)
	const [position, setPosition] = useState<{ top: number; left: number }>({ top: 0, left: 0 })
	const idPanneau = useId()
	const idMotif = useId()
	const bouton = useRef<HTMLButtonElement>(null)
	const panneau = useRef<HTMLDivElement>(null)
	const ancre = useRef<HTMLDivElement>(null)
	const rangs = useRef<(HTMLButtonElement | null)[]>([])
	/** Le focus à l'ouverture : la première ligne ACTIVE (§7.6), ou la première si toutes sont éteintes. */
	const premierRang = Math.max(0, lignes.findIndex((ligne) => ligne.eteinte !== true))

	const fermer = useCallback((rendreLeFocus: boolean) => {
		setOuvert(false)
		if (rendreLeFocus) bouton.current?.focus()
	}, [])

	/**
	 * Place le panneau sous sa commande, au-dessus s'il ne tient pas dessous, borné à la fenêtre ; `false` quand la commande n'est plus
	 * dans la fenêtre. Une ligne hors de la fenêtre serait inatteignable à la souris comme à l'écran : le panneau tient toujours dedans.
	 */
	const placer = useCallback((): boolean => {
		const zone = bouton.current?.getBoundingClientRect()
		if (zone === undefined) return true
		const hauteur = Math.min(panneau.current?.offsetHeight ?? HAUTEUR_ESTIMEE, globalThis.innerHeight - 2 * MARGE)
		const gauche = Math.min(Math.max(zone.left, MARGE), Math.max(MARGE, globalThis.innerWidth - LARGEUR_PANNEAU - MARGE))
		const dessous = zone.bottom + 4
		const dessus = zone.top - 4 - hauteur
		const haut =
			dessous + hauteur + MARGE <= globalThis.innerHeight
				? dessous
				: dessus >= MARGE
					? dessus
					: Math.max(MARGE, globalThis.innerHeight - hauteur - MARGE)
		setPosition({ top: haut, left: gauche })
		return zone.bottom > 0 && zone.top < globalThis.innerHeight
	}, [])

	const ouvrir = useCallback(() => {
		placer()
		setOuvert(true)
	}, [placer])

	// À l'ouverture : le panneau est mesuré et replacé avant la peinture, puis le focus entre sur la première ligne active.
	useLayoutEffect(() => {
		if (!ouvert) return
		placer()
		rangs.current[premierRang]?.focus()
	}, [ouvert, premierRang, placer])

	// Un clic extérieur referme SANS déplacer le focus (§5.62) ; un défilement ou un redimensionnement referme aussi.
	useEffect(() => {
		if (!ouvert) return
		const surClic = (evenement: MouseEvent) => {
			const cible = evenement.target
			if (cible instanceof Node && ancre.current?.contains(cible) === true) return
			setOuvert(false)
		}
		const surDeplacement = () => {
			if (!placer()) setOuvert(false)
		}
		globalThis.addEventListener('mousedown', surClic)
		globalThis.addEventListener('resize', surDeplacement)
		globalThis.addEventListener('scroll', surDeplacement, true)
		return () => {
			globalThis.removeEventListener('mousedown', surClic)
			globalThis.removeEventListener('resize', surDeplacement)
			globalThis.removeEventListener('scroll', surDeplacement, true)
		}
	}, [ouvert, placer])

	const surToucheBouton = (evenement: KeyboardEvent<HTMLButtonElement>) => {
		if (evenement.key === 'ArrowDown') {
			evenement.preventDefault()
			ouvrir()
		}
	}

	const surToucheLigne = (rang: number) => (evenement: KeyboardEvent<HTMLButtonElement>) => {
		const dernier = lignes.length - 1
		const aller = (cible: number) => {
			evenement.preventDefault()
			rangs.current[cible]?.focus()
		}
		if (evenement.key === 'ArrowDown') aller(rang === dernier ? 0 : rang + 1)
		else if (evenement.key === 'ArrowUp') aller(rang === 0 ? dernier : rang - 1)
		else if (evenement.key === 'Home') aller(0)
		else if (evenement.key === 'End') aller(dernier)
		else if (evenement.key === 'Escape') {
			evenement.preventDefault()
			evenement.stopPropagation()
			fermer(true)
		} else if (evenement.key === 'Tab') setOuvert(false)
	}

	return (
		<div ref={ancre} className="relative inline-flex shrink-0">
			<button
				ref={bouton}
				id={idBouton}
				type="button"
				data-testid={testId}
				aria-haspopup="menu"
				aria-expanded={ouvert}
				aria-controls={idPanneau}
				aria-label={libelleBouton}
				onClick={() => (ouvert ? fermer(false) : ouvrir())}
				onKeyDown={surToucheBouton}
				className={classeBouton}
			>
				{contenuBouton}
			</button>
			{ouvert ? (
				<div
					ref={panneau}
					id={idPanneau}
					role="menu"
					aria-label={titrePanneau}
					data-testid={`${testId}-panneau`}
					style={{ top: position.top, left: position.left, width: LARGEUR_PANNEAU }}
					className="fixed z-40 py-1 max-w-[calc(100vw-1rem)] max-h-[calc(100vh-1rem)] overflow-y-auto bg-surface border border-border rounded-lg shadow-[var(--shadow-card-hover)]"
				>
					{motif === null ? null : (
						<p id={idMotif} data-testid={`${testId}-motif`} className="px-3 py-2 text-sm text-text-2 border-b border-border">
							{motif}
						</p>
					)}
					{lignes.map((ligne, rang) => (
						<button
							key={ligne.cle}
							ref={(noeud) => {
								rangs.current[rang] = noeud
							}}
							type="button"
							role="menuitem"
							tabIndex={-1}
							data-testid="ligne-menu-couloirs"
							data-cle={ligne.cle}
							aria-disabled={ligne.eteinte === true ? 'true' : undefined}
							{...(ligne.eteinte === true && (motif !== null || idMotifPage !== undefined)
								? { 'aria-describedby': motif !== null ? idMotif : (idMotifPage as string) }
								: {})}
							onKeyDown={surToucheLigne(rang)}
							onClick={(evenement) => {
								if (ligne.eteinte === true) {
									evenement.preventDefault()
									return
								}
								fermer(true)
								ligne.onChoisir()
							}}
							className={[
								'flex w-full items-center gap-2 min-h-[var(--size-target)] px-3 text-left text-sm',
								ligne.eteinte === true ? 'text-text-3' : ligne.danger === true ? 'text-danger' : 'text-ink',
								// Une ligne éteinte reste LISIBLE (docs/DESIGN_SYSTEM.md §5.59, §8) : le texte tertiaire garde le contraste AA, jamais une opacité réduite.
								ligne.eteinte === true ? 'cursor-not-allowed' : 'hover:bg-hover focus-visible:bg-hover',
							].join(' ')}
						>
							{ligne.icone === undefined ? null : (
								<span aria-hidden="true" className="inline-flex size-4 shrink-0">
									{ligne.icone}
								</span>
							)}
							<span className="min-w-0 grow break-words">{ligne.libelle}</span>
						</button>
					))}
				</div>
			) : null}
		</div>
	)
}
