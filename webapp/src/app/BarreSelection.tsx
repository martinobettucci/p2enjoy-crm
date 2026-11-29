// @spec CRM-130 (docs/BACKLOG.md) — tranche T3 : la barre du mode sélection — par sélection (créer), ajouter, sortir
// @spec docs/SPEC-couloirs.md §7.3 et §7.6 (« Le mode sélection » : la barre dans le flux, collante en bas, le compte, le nom, les
//       boutons, l'exclusivité dite avant le geste, le couloir créé vide, le refus qui conserve la sélection)
// @spec docs/DESIGN_SYSTEM.md §5.119 (la barre du mode sélection), §7 (paliers : en colonne sous 768 px), §8 (clavier, annonces)
// @spec CLAUDE.md §10 (le geste enregistré est tout ou rien, décidé par la base), §22, §23
//
// La barre ne tient pas la sélection : le board la détient (chaque carte porte sa case) et la lui donne en nombre. Elle dit le compte,
// l'exclusivité avant le geste, et le refus ; `Échap` est entendu par le board, qui rend le focus à la commande ouvrante.
//
// COLLANTE EN BAS DE LA FENÊTRE, SANS `position: sticky` : le `<main>` de la coquille est un conteneur de défilement (`overflow-x-auto`) qui ne
// défile pas verticalement — la fenêtre, elle, défile —, et un `sticky bottom-0` y resterait collé au bas du CONTENU, hors de vue sous trente
// cartes (constaté sur la capture, `CLAUDE.md` §16). La barre est donc `fixed` au bas de la fenêtre, alignée sur la colonne de contenu par un
// EMPLACEMENT dans le flux (même hauteur, même largeur) : elle ne recouvre jamais la dernière carte, et la page garde sa place sous elle.
// Elle est en `z-10`, SOUS le guide flottant (`z-20`, docs/DESIGN_SYSTEM.md §5.49) : la pastille du guide, quand elle est visible, passe devant
// l'extrémité droite de la barre, qui ne porte aucune commande (le compte, le nom et les boutons sont à gauche).

import { TriangleAlert } from 'lucide-react'
import { useEffect, useId, useLayoutEffect, useRef, useState } from 'react'
import { Button } from '../components/ui/Button'
import { useRefus } from '../components/ui/RefusCommandes'
import { t, type CleTraduction } from '../i18n'
import type { CouloirBoard } from '../lib/couloirs'
import { NOM_COULOIR_MAX, type RefusCouloir } from '../lib/couloirs-ecriture'

export type ModeSelection =
	| { readonly genre: 'creer' }
	| { readonly genre: 'ajouter'; readonly couloir: CouloirBoard }
	| { readonly genre: 'sortir'; readonly couloir: CouloirBoard }

type Proprietes = {
	readonly mode: ModeSelection
	/** Le nombre d'affaires sélectionnées. */
	readonly nombre: number
	/** Les affaires sélectionnées qui quitteraient leur couloir actuel (`effectifExclusivite`), dites avant le geste. */
	readonly quittent: number
	readonly enCours: boolean
	readonly refus: RefusCouloir | null
	/** `nom` n'est donné que pour « par sélection ». */
	readonly onConfirmer: (nom: string | null) => void
	readonly onAnnuler: () => void
}

/** Les clés du bouton d'action : le singulier, le pluriel et le zéro sont trois clés, écrites en toutes lettres (§23), jamais une phrase construite. */
const CLES_ACTION: Readonly<Record<'ajouter' | 'sortir', Readonly<Record<'zero' | 'one' | 'other', CleTraduction>>>> = {
	ajouter: { zero: 'lanes.select.ajouter.zero', one: 'lanes.select.ajouter.one', other: 'lanes.select.ajouter.other' },
	sortir: { zero: 'lanes.select.sortir.zero', one: 'lanes.select.sortir.one', other: 'lanes.select.sortir.other' },
}

function cleAction(mode: ModeSelection, nombre: number): CleTraduction {
	if (mode.genre === 'creer') return 'lanes.form.creer'
	return CLES_ACTION[mode.genre][nombre === 0 ? 'zero' : nombre === 1 ? 'one' : 'other']
}

export function BarreSelection({ mode, nombre, quittent, enCours, refus, onConfirmer, onAnnuler }: Proprietes) {
	const droit = useRefus()
	const idNom = useId()
	const idRefus = useId()
	const champNom = useRef<HTMLInputElement | null>(null)
	const emplacement = useRef<HTMLDivElement | null>(null)
	const barre = useRef<HTMLDivElement | null>(null)
	const [boite, setBoite] = useState({ gauche: 0, largeur: 0, hauteur: 0 })
	const [nom, setNom] = useState('')
	const creation = mode.genre === 'creer'

	// La barre se cale sur l'emplacement (la colonne de contenu) et lui rend sa propre hauteur, pour que la page garde sa place sous elle.
	useLayoutEffect(() => {
		const mesurer = () => {
			const zone = emplacement.current?.getBoundingClientRect()
			const hauteur = barre.current?.offsetHeight ?? 0
			if (zone === undefined) return
			setBoite((precedente) =>
				precedente.gauche === zone.left && precedente.largeur === zone.width && precedente.hauteur === hauteur
					? precedente
					: { gauche: zone.left, largeur: zone.width, hauteur },
			)
		}
		mesurer()
		globalThis.addEventListener('resize', mesurer)
		const observateur = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(mesurer)
		if (emplacement.current !== null) observateur?.observe(emplacement.current)
		if (barre.current !== null) observateur?.observe(barre.current)
		return () => {
			globalThis.removeEventListener('resize', mesurer)
			observateur?.disconnect()
		}
	}, [])

	// « Par sélection » : le focus entre dans le champ « Nom » ; « ajouter » et « sortir » : le board le met sur la première case.
	useEffect(() => {
		if (creation) champNom.current?.focus()
	}, [creation])

	const nomNet = nom.trim()
	const bloque = droit.disabled === true || enCours || (creation ? nomNet === '' : nombre === 0)
	const compte =
		nombre === 0 ? t('lanes.select.compte.zero') : nombre === 1 ? t('lanes.select.compte.one') : t('lanes.select.compte.other', { n: String(nombre) })
	const valeurs = mode.genre === 'creer' ? undefined : { nom: mode.couloir.nom, n: String(nombre) }

	return (
		<>
			<div ref={emplacement} aria-hidden="true" data-testid="emplacement-barre-selection" style={{ height: boite.hauteur }} />
		<div
			ref={barre}
			role="region"
			aria-label={t('lanes.select.aria')}
			data-testid="barre-selection"
			data-mode={mode.genre}
			style={{ left: boite.gauche, width: boite.largeur === 0 ? undefined : boite.largeur }}
			className="fixed bottom-2 z-10 flex flex-col gap-2 rounded-lg border border-border bg-surface p-3 shadow-[var(--shadow-card-hover)] md:flex-row md:flex-wrap md:items-center md:gap-3"
		>
			<p role="status" data-testid="selection-compte" className="font-medium text-ink">
				{compte}
			</p>

			{creation ? (
				<div className="flex flex-col gap-1 md:flex-row md:items-center md:gap-2">
					<label htmlFor={idNom} className="text-sm text-text-2">
						{t('lanes.form.nom')}
					</label>
					<input
						id={idNom}
						ref={champNom}
						data-testid="selection-nom"
						type="text"
						autoComplete="off"
						maxLength={NOM_COULOIR_MAX}
						value={nom}
						onChange={(evenement) => setNom(evenement.target.value)}
						onKeyDown={(evenement) => {
							if (evenement.key !== 'Enter') return
							evenement.preventDefault()
							if (!bloque) onConfirmer(nomNet)
						}}
						{...(refus === null ? {} : { 'aria-describedby': idRefus })}
						className="min-h-[var(--size-target)] px-3 rounded-sm border border-border bg-surface text-base"
					/>
				</div>
			) : null}

			<Button
				{...droit}
				variante="primaire"
				data-testid="selection-confirmer"
				disabled={droit.disabled === true || bloque}
				onClick={() => onConfirmer(creation ? nomNet : null)}
			>
				{t(cleAction(mode, nombre), valeurs)}
			</Button>
			<Button variante="secondaire" disabled={enCours} data-testid="selection-annuler" onClick={onAnnuler}>
				{t('admin.action.cancel')}
			</Button>

			<div className="flex flex-col gap-1 text-sm text-text-2 md:basis-full">
				{creation && nombre === 0 ? <p data-testid="selection-vide">{t('lanes.select.vide')}</p> : null}
				{quittent > 0 && mode.genre !== 'sortir' ? (
					<p data-testid="selection-exclusivite">
						{t(quittent === 1 ? 'lanes.select.exclusivite.one' : 'lanes.select.exclusivite.other', { n: String(quittent) })}
					</p>
				) : null}
				<p data-testid="selection-glisser">{t('lanes.select.glisser')}</p>
			</div>

			{refus === null ? null : (
				<p
					id={idRefus}
					role="alert"
					data-testid="refus-selection"
					data-refus={refus.cle}
					className="flex items-start gap-2 rounded-sm bg-danger-soft text-danger-on-soft px-3 py-2 text-sm md:basis-full"
				>
					<TriangleAlert aria-hidden="true" size={16} strokeWidth={2} className="shrink-0 mt-[2px]" />
					<span>{t(refus.cle, refus.valeurs)}</span>
				</p>
			)}
		</div>
		</>
	)
}
