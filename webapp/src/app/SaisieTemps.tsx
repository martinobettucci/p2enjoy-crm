// @spec INC-287 (docs/INCONSISTENCY_REPORT.md), Tri du lot des intermittents d'interface (docs/BACKLOG.md) — une flèche frappée dès la prise de focus d'une case
//       remplie la quitte (docs/SPEC-temps.md §6.3, §7.1)
// @spec CRM-161 (docs/BACKLOG.md) tranche T3.d — à partir de deux espaces lus, la grille couvre TOUS les espaces : les lignes
//       groupées par espace (une ligne de groupe à son nom), chaque cellule écrite dans l'espace de sa ligne, les totaux par jour
//       ceux de la personne tous espaces confondus ; « Saisir pour » groupe les membres par espace administré, et choisir un
//       collègue restreint la grille à cet espace ; pas de filtre « Espace » sur cet écran de saisie ; d'un seul espace, la
//       grille d'avant (docs/SPEC-espace-courant.md §16.9.2, décision 981 ; docs/DESIGN_SYSTEM.md §5.54, §5.115 ; docs/manual.md §28)
// @spec CRM-161 (docs/BACKLOG.md) tranche T2.c — un choix fait pour un objet d'un espace ne lit que cet espace
//       (docs/SPEC-espace-courant.md §15.4 bis, « Les sélecteurs liés à un espace » ; décision 975)
// @spec CRM-098 (docs/BACKLOG.md) — tranche T2 : l'onglet « Saisie » de l'écran « Temps »
// @spec docs/SPEC-temps.md §6.1 (la semaine et la précédente), §6.3 (le mode d'une journée, la case « En heures »),
//       §7.1 (« Saisir pour », administrateurs), §7.2 (la matrice : lignes, colonnes, cellule qui s'enregistre seule,
//       pied, navigation, ajout d'une affaire) ; docs/DESIGN_SYSTEM.md §5.54 (matrice, en-tête d'un jour, cellule,
//       clavier, pied, navigation, bandeau « Vous saisissez le temps de… »), §5.7 ter, §5.9, §5.21 (combobox), §8
//
// @spec INC-282 (docs/INCONSISTENCY_REPORT.md, docs/JOURNAL.md) — la cellule ne reprend pas l'ancienne valeur pendant un
//       envoi, et `Entrée` n'avance le focus que s'il est resté sur elle ; docs/DESIGN_SYSTEM.md §5.54 (une seule
//       écriture par cellule, `Entrée` descend d'une ligne)
// @spec CRM-106 (docs/BACKLOG.md) — tranche T2 : la cellule, l'en-tête d'un jour, son pied et la case « En heures »
//       sont exportés pour la bande de la fiche d'une affaire, qui les réemploie sans redessin ; docs/SPEC-temps.md
//       §7.6 (points 1 et 4) ; docs/DESIGN_SYSTEM.md §5.54 bis (`Entrée` passe au jour suivant dans la bande)
//
// L'écran n'impose aucune règle : il annonce avant l'envoi qu'une valeur dépasserait la journée, et dit le refus que la
// base rend. Le plafond, la cible lisible et qui saisit pour qui sont tenus en base (migration `0087`).

import { ChevronLeft, ChevronRight, Plus } from 'lucide-react'
import { useCallback, useEffect, useId, useMemo, useRef, useState, type KeyboardEvent, type ReactNode } from 'react'
import { useSearchParams } from 'react-router'
import { LiveRegion } from '../components/ui/LiveRegion'
import { SkeletonListe } from '../components/ui/Skeleton'
import { EtatErreur, EtatVide } from '../components/ui/States'
import { t } from '../i18n'
import type { CleTraduction } from '../i18n'
import { enChargement, type EtatAsync } from '../lib/async'
import { lireMembresAffectables, type MembreAffectable } from '../lib/entete-card'
import { provenanceVisible } from '../lib/provenance'
import { useEspacesAdministres } from '../lib/temps-espaces'
import {
	chercherAffaires,
	ecrireCellule,
	lireAffaires,
	lireArbreTemps,
	lireSaisies,
	type MotifRefusTemps,
} from '../lib/saisie-temps'
import type { ClientCrm } from '../lib/supabase'
import { useContexteEspace } from './ContexteEspace'
import {
	MINUTES_JOURNEE,
	MINUTES_QUART,
	affairesDesSaisies,
	cibleDe,
	cleCible,
	decalerJours,
	depasseLaJournee,
	enHeures,
	enJours,
	grouperLignesParEspace,
	joursDeLaSemaine,
	lignesMatrice,
	lireSaisie,
	lundiDe,
	minutesCellule,
	modeDuJour,
	modesDesJours,
	remplacerDansSaisies,
	totalJour,
	totalLigne,
	valeurDeChamp,
	type Affaire,
	type ArbreTrack,
	type Duree,
	type LigneMatrice,
	type ModeJour,
	type Saisie,
} from '../lib/temps'

/** Le paramètre d'adresse de la semaine affichée : le lundi, en ISO. Absent ou invalide, c'est la semaine du jour. */
export const CLE_URL_SEMAINE = 'semaine' as const

export function lireSemaine(valeur: string | null, aujourdhui: string): string {
	if (valeur !== null && /^\d{4}-\d{2}-\d{2}$/.test(valeur) && !Number.isNaN(Date.parse(`${valeur}T00:00:00Z`))) {
		return lundiDe(valeur)
	}
	return lundiDe(aujourdhui)
}

const FORMAT_JOUR_COURT = new Intl.DateTimeFormat('fr-FR', { weekday: 'short', day: 'numeric', timeZone: 'UTC' })
const FORMAT_JOUR_LONG = new Intl.DateTimeFormat('fr-FR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' })
const FORMAT_JOUR_MOIS = new Intl.DateTimeFormat('fr-FR', { day: 'numeric', month: 'long', timeZone: 'UTC' })
const FORMAT_JOUR_MOIS_AN = new Intl.DateTimeFormat('fr-FR', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' })
const enDate = (iso: string) => new Date(`${iso}T00:00:00Z`)

/** « lundi 12 octobre » : le nom d'un jour dans les libellés accessibles et les motifs. */
export const nomJourLong = (iso: string) => FORMAT_JOUR_LONG.format(enDate(iso))

/** « Semaine du 12 au 18 octobre 2026 », ou « du 26 octobre au 1 novembre 2026 » à cheval sur deux mois. */
export function libelleSemaine(lundi: string): string {
	const dimanche = decalerJours(lundi, 6)
	const memeMois = lundi.slice(0, 7) === dimanche.slice(0, 7)
	const memeAn = lundi.slice(0, 4) === dimanche.slice(0, 4)
	const debut = memeMois
		? String(enDate(lundi).getUTCDate())
		: (memeAn ? FORMAT_JOUR_MOIS : FORMAT_JOUR_MOIS_AN).format(enDate(lundi))
	return t('time.week.label', { debut, fin: FORMAT_JOUR_MOIS_AN.format(enDate(dimanche)) })
}

/** Une durée en mots courts : « 6 h 30 », « 45 min », « 1 j 3 h 05 », « 0 h ». */
export function formaterDuree(duree: Duree): string {
	const m = String(duree.minutes).padStart(2, '0')
	if (duree.jours > 0) {
		if (duree.heures === 0 && duree.minutes === 0) return t('time.duration.d', { j: String(duree.jours) })
		if (duree.minutes === 0) return t('time.duration.dh', { j: String(duree.jours), h: String(duree.heures) })
		return t('time.duration.dhm', { j: String(duree.jours), h: String(duree.heures), m })
	}
	if (duree.heures === 0 && duree.minutes > 0) return t('time.duration.m', { m: String(duree.minutes) })
	if (duree.minutes === 0) return t('time.duration.h', { h: String(duree.heures) })
	return t('time.duration.hm', { h: String(duree.heures), m })
}

export const REFUS: Readonly<Record<MotifRefusTemps, CleTraduction>> = {
	plafond: 'time.cell.refused.cap',
	droit: 'time.cell.refused.forbidden',
	conflit: 'time.cell.refused.conflict',
	reseau: 'time.cell.refused.network',
	inconnu: 'time.cell.refused.unknown',
}

type EtatCellule =
	| { readonly statut: 'repos' }
	| { readonly statut: 'envoi' }
	| { readonly statut: 'enregistre' }
	| { readonly statut: 'invalide'; readonly cle: CleTraduction }
	| { readonly statut: 'refus'; readonly cle: CleTraduction }

type Donnees = {
	readonly arbre: readonly ArbreTrack[]
	readonly saisies: readonly Saisie[]
	readonly affaires: readonly Affaire[]
}

/**
 * La case « En heures » de chaque jour (§6.3) : elle se coche à tout moment, et ne se décoche que si les saisies du
 * jour tombent toutes sur un quart — sinon `motifCase` nomme le jour, et l'écran dit pourquoi elle reste cochée.
 */
export function useCasesEnHeures(saisies: readonly Saisie[]) {
	const [heuresForcees, setHeuresForcees] = useState<ReadonlySet<string>>(new Set())
	const [motifCase, setMotifCase] = useState<string | null>(null)
	const basculer = (jour: string, coche: boolean) => {
		if (!coche && modeDuJour(saisies.filter((s) => s.worked_on === jour).map((s) => s.minutes)) === 'heures') {
			setMotifCase(jour)
			return
		}
		setMotifCase(null)
		setHeuresForcees((precedent) => {
			const suivant = new Set(precedent)
			if (coche) suivant.add(jour)
			else suivant.delete(jour)
			return suivant
		})
	}
	const reinitialiser = useCallback(() => {
		setHeuresForcees(new Set())
		setMotifCase(null)
	}, [])
	return { heuresForcees, motifCase, basculer, reinitialiser }
}

/** Le motif de la case qui ne se décoche pas, posé AU-DESSUS du tableau (§5.54). */
export function MotifCaseHeures({ jour }: { readonly jour: string | null }) {
	if (jour === null) return null
	return (
		<p role="status" className="text-sm text-danger" data-testid="temps-motif-case">
			{t('time.hours.locked', { jour: nomJourLong(jour) })}
		</p>
	)
}

export type ProprietesSaisieTemps = {
	readonly client: ClientCrm
	readonly idWorkspace: string
	readonly idUtilisateur: string
	readonly estAdmin: boolean
	/** Le jour local de la personne, en ISO (`jourLocal(new Date())`), injecté pour que les preuves le fixent. */
	readonly aujourdhui: string
}

export function SaisieTemps({ client, idWorkspace, idUtilisateur, estAdmin, aujourdhui }: ProprietesSaisieTemps) {
	const [parametres, setParametres] = useSearchParams()
	const lundi = lireSemaine(parametres.get(CLE_URL_SEMAINE), aujourdhui)
	const jours = useMemo(() => joursDeLaSemaine(lundi), [lundi])
	const [personne, setPersonne] = useState(idUtilisateur)
	// `CRM-161` T3.d (§16.9.2) : à partir de deux espaces lus, la grille couvre tous les espaces pour soi-même ; pour un
	// collègue, elle se restreint à l'espace choisi dans « Saisir pour » (`espaceDeLaPersonne`).
	const { espaces: espacesLus } = useContexteEspace()
	const multi = provenanceVisible(espacesLus)
	const espaces = useMemo(() => (multi ? (espacesLus ?? []) : []), [multi, espacesLus])
	const [espaceDeLaPersonne, setEspaceDeLaPersonne] = useState<string | null>(null)
	const administres = useEspacesAdministres(client, espaces, idUtilisateur, multi)
	const [membres, setMembres] = useState<readonly MembreAffectable[]>([])
	const [etat, setEtat] = useState<EtatAsync<Donnees>>(enChargement)
	const [tentative, setTentative] = useState(0)
	const [ajoutees, setAjoutees] = useState<readonly Affaire[]>([])
	const [annonce, setAnnonce] = useState('')
	const cases = useCasesEnHeures(etat.statut === 'pret' ? etat.donnees.saisies : [])
	const { reinitialiser: reinitialiserCases } = cases

	useEffect(() => {
		if (!estAdmin || multi) return
		let courant = true
		void lireMembresAffectables(client, idWorkspace).then((resultat) => {
			if (courant && resultat.statut === 'pret') setMembres(resultat.donnees)
		})
		return () => {
			courant = false
		}
	}, [client, idWorkspace, estAdmin, multi])

	// L'espace des lectures : celui de l'onglet d'un écran d'un seul espace (`CRM-161` T2.c, décision 975) ; à plusieurs espaces,
	// aucun — tous ceux que la RLS rend — pour soi-même, l'espace choisi pour un collègue (les seules lignes qu'il accepte).
	const pourSoi = personne === idUtilisateur
	const espaceLu: string | undefined = !multi ? idWorkspace : pourSoi ? undefined : (espaceDeLaPersonne ?? idWorkspace)

	useEffect(() => {
		let courant = true
		setEtat(enChargement)
		void (async () => {
			const [arbre, saisies] = await Promise.all([
				lireArbreTemps(client, espaceLu),
				lireSaisies(client, espaceLu, personne, decalerJours(lundi, -7), decalerJours(lundi, 6)),
			])
			if (!courant) return
			if (arbre.statut === 'erreur') return setEtat(arbre)
			if (saisies.statut === 'erreur') return setEtat(saisies)
			if (arbre.statut !== 'pret' || saisies.statut !== 'pret') return
			const affaires = await lireAffaires(client, [...affairesDesSaisies(saisies.donnees)])
			if (!courant) return
			if (affaires.statut === 'erreur') return setEtat(affaires)
			if (affaires.statut !== 'pret') return
			setEtat({ statut: 'pret', donnees: { arbre: arbre.donnees, saisies: saisies.donnees, affaires: affaires.donnees } })
		})()
		return () => {
			courant = false
		}
	}, [client, espaceLu, personne, lundi, tentative])

	// Changer de semaine ou de personne repart d'une matrice sans case forcée ni affaire ajoutée.
	useEffect(() => {
		setAjoutees([])
		reinitialiserCases()
	}, [personne, lundi, reinitialiserCases])

	const allerA = (nouveauLundi: string) => {
		const suivants = new URLSearchParams(parametres)
		if (nouveauLundi === lundiDe(aujourdhui)) suivants.delete(CLE_URL_SEMAINE)
		else suivants.set(CLE_URL_SEMAINE, nouveauLundi)
		setParametres(suivants)
	}

	const remplacerSaisie = useCallback((ancienne: Saisie | null, nouvelle: Saisie | null, cle: string, jour: string) => {
		setEtat((precedent) => {
			if (precedent.statut !== 'pret') return precedent
			return { statut: 'pret', donnees: { ...precedent.donnees, saisies: remplacerDansSaisies(precedent.donnees.saisies, ancienne, nouvelle, cle, jour) } }
		})
	}, [])

	// Les options de « Saisir pour » : les membres de l'espace de l'onglet (un seul espace), ou, par espace administré, ceux de
	// cet espace — la valeur d'une option d'un collègue porte son espace, `espace|personne`.
	const groupesMembres = administres.statut === 'pret' ? administres.donnees.filter((g) => g.membres.some((m) => m.id !== idUtilisateur)) : []
	const afficherSaisirPour = multi ? groupesMembres.length > 0 : estAdmin
	const valeurSaisirPour = personne === idUtilisateur || !multi ? personne : `${espaceDeLaPersonne ?? ''}|${personne}`
	const choisirPersonne = (valeur: string) => {
		const [espace, id] = valeur.includes('|') ? (valeur.split('|') as [string, string]) : [null, valeur]
		setPersonne(id)
		setEspaceDeLaPersonne(espace)
	}
	const nomPersonne = multi
		? (administres.statut === 'pret' ? administres.donnees.flatMap((g) => g.membres).find((m) => m.id === personne)?.nom : undefined) ?? null
		: (membres.find((m) => m.id === personne)?.nom ?? null)
	// La grille nomme les espaces qu'elle couvre : tous pour soi-même, l'espace choisi pour un collègue (§16.9.2).
	const espacesDeLaGrille = multi ? (pourSoi ? espaces : espaces.filter((e) => e.id === espaceDeLaPersonne)) : undefined

	return (
		<div className="flex flex-col gap-4" data-testid="temps-saisie">
			{afficherSaisirPour ? (
				<label className="inline-flex flex-wrap items-center gap-2 text-sm text-text-2">
					{t('time.for.label')}
					<select
						data-testid="temps-saisir-pour"
						value={valeurSaisirPour}
						onChange={(e) => choisirPersonne(e.target.value)}
						className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-3 text-text"
					>
						<option value={idUtilisateur}>{t('time.for.me')}</option>
						{multi
							? groupesMembres.map((groupe) => (
									// `CRM-161` T3.d : un groupe par espace administré, nommé de l'espace (une donnée, §10) ; l'option dit
									// l'espace où la saisie s'écrira.
									<optgroup key={groupe.espace.id} label={groupe.espace.name}>
										{groupe.membres
											.filter((m) => m.id !== idUtilisateur)
											.map((m) => (
												<option key={`${groupe.espace.id}|${m.id}`} value={`${groupe.espace.id}|${m.id}`}>
													{m.nom}
												</option>
											))}
									</optgroup>
								))
							: membres
									.filter((m) => m.id !== idUtilisateur)
									.map((m) => (
										<option key={m.id} value={m.id}>
											{m.nom}
										</option>
									))}
					</select>
				</label>
			) : null}
			{personne !== idUtilisateur && nomPersonne !== null ? (
				<p role="status" data-testid="temps-bandeau-autrui" className="rounded-md bg-brand-soft px-4 py-2 text-sm text-brand">
					{t('time.for.banner', { nom: nomPersonne })}
				</p>
			) : null}

			<div className="flex flex-wrap items-center gap-2">
				<button
					type="button"
					onClick={() => allerA(decalerJours(lundi, -7))}
					className="inline-flex min-h-[var(--size-target)] items-center gap-1 rounded-md border border-border px-3 hover:bg-hover"
				>
					<ChevronLeft aria-hidden="true" size={16} />
					{t('time.week.previous')}
				</button>
				<h2 className="text-h3" data-testid="temps-semaine">
					{libelleSemaine(lundi)}
				</h2>
				<button
					type="button"
					onClick={() => allerA(decalerJours(lundi, 7))}
					className="inline-flex min-h-[var(--size-target)] items-center gap-1 rounded-md border border-border px-3 hover:bg-hover"
				>
					{t('time.week.next')}
					<ChevronRight aria-hidden="true" size={16} />
				</button>
				{lundi !== lundiDe(aujourdhui) ? (
					<button
						type="button"
						onClick={() => allerA(lundiDe(aujourdhui))}
						className="inline-flex min-h-[var(--size-target)] items-center rounded-md px-3 text-brand hover:bg-hover"
					>
						{t('time.week.current')}
					</button>
				) : null}
			</div>

			{etat.statut === 'chargement' ? (
				<SkeletonListe lignes={6} libelle={t('state.loading.aria')} />
			) : etat.statut === 'erreur' ? (
				<EtatErreur
					titre={t('state.error.title')}
					corps={t(etat.erreur.nature === 'network' ? 'state.error.network' : 'state.error.unknown')}
					libelleReprise={t('state.error.retry')}
					onReprise={() => setTentative((n) => n + 1)}
				/>
			) : etat.donnees.arbre.length === 0 ? (
				<EtatVide titre={t('time.empty.title')} corps={t('time.empty.body')} />
			) : (
				<Matrice
					client={client}
					idWorkspace={idWorkspace}
					espaces={espacesDeLaGrille}
					personne={personne}
					jours={jours}
					aujourdhui={aujourdhui}
					donnees={etat.donnees}
					ajoutees={ajoutees}
					heuresForcees={cases.heuresForcees}
					motifCase={cases.motifCase}
					onBasculerHeures={cases.basculer}
					onEnregistre={remplacerSaisie}
					onAnnonce={setAnnonce}
				/>
			)}

			{etat.statut === 'pret' ? (
				<AjoutAffaire
					client={client}
					espaceUnique={multi && !pourSoi ? (espaceDeLaPersonne ?? idWorkspace) : undefined}
					dejaPresentes={new Set([...affairesDesSaisies(etat.donnees.saisies), ...ajoutees.map((a) => a.id)])}
					onAjouter={(affaire) => {
						setAjoutees((precedent) => [...precedent, affaire])
						setAnnonce(t('time.add.done', { titre: affaire.title }))
					}}
				/>
			) : null}
			<LiveRegion libelle={t('time.live.aria')} message={annonce} />
		</div>
	)
}

function Matrice({
	client,
	idWorkspace,
	espaces,
	personne,
	jours,
	aujourdhui,
	donnees,
	ajoutees,
	heuresForcees,
	motifCase,
	onBasculerHeures,
	onEnregistre,
	onAnnonce,
}: {
	readonly client: ClientCrm
	readonly idWorkspace: string
	/** `CRM-161` T3.d : les espaces que la grille couvre, pour la grouper ; `undefined` : un seul espace, la grille d'avant. */
	readonly espaces: readonly { readonly id: string; readonly name: string; readonly slug: string }[] | undefined
	readonly personne: string
	readonly jours: readonly string[]
	readonly aujourdhui: string
	readonly donnees: Donnees
	readonly ajoutees: readonly Affaire[]
	readonly heuresForcees: ReadonlySet<string>
	readonly motifCase: string | null
	readonly onBasculerHeures: (jour: string, coche: boolean) => void
	readonly onEnregistre: (ancienne: Saisie | null, nouvelle: Saisie | null, cle: string, jour: string) => void
	readonly onAnnonce: (message: string) => void
}) {
	const tableau = useRef<HTMLTableElement>(null)
	const affaires = useMemo(() => {
		const parId = new Map(donnees.affaires.map((a) => [a.id, a]))
		for (const a of ajoutees) parId.set(a.id, a)
		return [...parId.values()]
	}, [donnees.affaires, ajoutees])
	const lignes = useMemo(
		() => lignesMatrice(donnees.arbre, affaires, new Set([...affairesDesSaisies(donnees.saisies), ...ajoutees.map((a) => a.id)])),
		[donnees.arbre, affaires, donnees.saisies, ajoutees],
	)
	// `CRM-161` T3.d (§16.9.2) : à plusieurs espaces, les lignes se groupent par espace, et le RANG d'une ligne — l'index de
	// `data-ligne`, que les flèches suivent — est celui de l'ordre AFFICHÉ, jamais celui de la matrice.
	const groupes = useMemo(
		() => (espaces === undefined ? null : grouperLignesParEspace(lignes, espaces)),
		[espaces, lignes],
	)
	const lignesAffichees = useMemo(() => (groupes === null ? lignes : groupes.flatMap((g) => g.lignes)), [groupes, lignes])
	const modes = modesDesJours(donnees.saisies, jours, heuresForcees)

	/** Les flèches vont de cellule en cellule quand le champ est vide ou sa valeur entièrement sélectionnée (§5.54). */
	const deplacer = (ligne: number, colonne: number) => {
		tableau.current?.querySelector<HTMLInputElement>(`input[data-ligne="${ligne}"][data-colonne="${colonne}"]`)?.focus()
	}

	return (
		<div className="flex flex-col gap-2">
			{/* Le motif de la case qui ne se décoche pas vit AU-DESSUS de la matrice : posé dans l'en-tête, il élargissait la
			    colonne de son jour et déformait toute la grille (constaté sur la capture, §5.54). */}
			<MotifCaseHeures jour={motifCase} />
			<div className="overflow-x-auto rounded-lg border border-border indique-debordement-x">
				<table ref={tableau} className="w-full border-collapse text-sm" data-testid="temps-matrice">
					<caption className="sr-only">{t('time.matrix.caption')}</caption>
					<thead className="sticky top-0 bg-surface">
						<tr className="border-b border-border">
							<th scope="col" className="sticky left-0 z-10 w-[16ch] min-w-[16ch] bg-surface px-3 py-2 text-left font-medium md:w-[28ch] md:min-w-[28ch]">
								{t('time.matrix.target')}
							</th>
							{jours.map((jour) => (
								<EnTeteJour key={jour} jour={jour} aujourdhui={aujourdhui} mode={modes[jour] ?? 'quarts'} onBasculer={onBasculerHeures} />
							))}
							<th scope="col" className="px-3 py-2 text-right font-medium">
								{t('time.matrix.total')}
							</th>
						</tr>
					</thead>
					<tbody>
						{(groupes === null ? [{ espace: undefined, lignes }] : groupes).map((groupe, i) => (
							<GroupeLignes
								key={groupe.espace?.id ?? `sans-espace-${i}`}
								titre={groupe.espace === undefined ? null : (groupe.espace?.name ?? t('time.matrix.noSpace'))}
								colonnes={jours.length + 2}
								slug={groupe.espace?.slug}
							>
								{groupe.lignes.map((ligne) => {
									const rang = lignesAffichees.indexOf(ligne)
									return (
										<LigneTemps
											key={ligne.cle}
											ligne={ligne}
											rang={rang}
											nombreLignes={lignesAffichees.length}
											client={client}
											idWorkspace={idWorkspace}
											personne={personne}
											jours={jours}
											modes={modes}
											saisies={donnees.saisies}
											deplacer={deplacer}
											onEnregistre={onEnregistre}
											onAnnonce={onAnnonce}
										/>
									)
								})}
							</GroupeLignes>
						))}
					</tbody>
					<tfoot>
						<tr className="border-t border-border">
							<th scope="row" className="sticky left-0 bg-surface px-3 py-2 text-left font-medium">
								{t('time.matrix.dayTotal')}
							</th>
							{jours.map((jour) => (
								<PiedJour key={jour} jour={jour} total={totalJour(donnees.saisies, jour)} mode={modes[jour] ?? 'quarts'} />
							))}
							<td className="whitespace-nowrap px-3 py-2 text-right tabular-nums font-medium" data-testid="temps-total-semaine">
								{formaterDuree(enJours(jours.reduce((s, j) => s + totalJour(donnees.saisies, j), 0)))}
							</td>
						</tr>
					</tfoot>
				</table>
			</div>
			{espaces === undefined ? null : (
				<p data-testid="temps-note-espaces" className="text-sm text-text-2">
					{t('time.matrix.spacesNote')}
				</p>
			)}
		</div>
	)
}

/** L'en-tête d'un jour (§5.54) : le jour abrégé, souligné s'il est aujourd'hui, et sa case « En heures ». */
export function EnTeteJour({
	jour,
	aujourdhui,
	mode,
	onBasculer,
	libelleVisible = true,
}: {
	readonly jour: string
	readonly aujourdhui: string
	readonly mode: ModeJour
	readonly onBasculer: (jour: string, coche: boolean) => void
	/** Faux dans la bande de la fiche, trop étroite pour sept libellés : la case garde son nom accessible (§5.54 bis). */
	readonly libelleVisible?: boolean
}) {
	return (
		<th scope="col" className="px-1 py-2 text-center font-medium">
			<span
				className={`inline-block pb-1 ${jour === aujourdhui ? 'border-b-2 border-brand' : 'border-b-2 border-transparent'}`}
				{...(jour === aujourdhui ? { 'aria-current': 'date' as const } : {})}
			>
				{FORMAT_JOUR_COURT.format(enDate(jour))}
			</span>
			<label className="mt-1 flex min-h-[var(--size-target)] items-center justify-center gap-1 whitespace-nowrap px-1 text-[13px] font-normal text-text-2">
				<input
					type="checkbox"
					checked={mode === 'heures'}
					onChange={(e) => onBasculer(jour, e.target.checked)}
					aria-label={t('time.hours.toggle', { jour: nomJourLong(jour) })}
					data-testid={`temps-heures-${jour}`}
					className="size-6 accent-[var(--color-brand)]"
				/>
				{libelleVisible ? <span aria-hidden="true">{t('time.hours.short')}</span> : null}
			</label>
		</th>
	)
}

/** Le total d'un jour au pied du tableau (§5.54) : « 3 / 4 quarts » ou « 6 h 30 / 7 h », pastille quand il est plein. */
export function PiedJour({ jour, total, mode }: { readonly jour: string; readonly total: number; readonly mode: ModeJour }) {
	const texte =
		mode === 'quarts'
			? t('time.foot.quarters', { n: String(total / MINUTES_QUART) })
			: t('time.foot.hours', { duree: formaterDuree(enHeures(total)) })
	return (
		<td className="whitespace-nowrap px-1 py-2 text-center text-[13px] tabular-nums text-text-2" data-testid={`temps-total-${jour}`}>
			<span className={total === MINUTES_JOURNEE ? 'inline-flex rounded-full bg-success-soft px-2 text-success-on-soft' : ''}>{texte}</span>
		</td>
	)
}

// Les retraits de l'arborescence : un pas de 12 px par niveau (§5.54). `pl-[36px]` est une valeur arbitraire assumée,
// l'échelle close n'ayant pas de 36 px — la classe `pl-9` ne serait pas engendrée (leçon d'INC-231).
const RETRAITS = ['pl-3 text-[15px] font-medium', 'pl-6', 'pl-[36px]'] as const

/**
 * `CRM-161` T3.d (§5.54, §5.115) — un groupe de lignes de la grille : une ligne de groupe à son nom, `th scope="rowgroup"` sur
 * toute la largeur, puis ses lignes. Sans titre (un seul espace), les lignes seules : la grille d'avant.
 */
function GroupeLignes({
	titre,
	colonnes,
	slug,
	children,
}: {
	readonly titre: string | null
	readonly colonnes: number
	readonly slug?: string | undefined
	readonly children: ReactNode
}) {
	return (
		<>
			{titre === null ? null : (
				<tr className="border-b border-border bg-bg" data-testid="temps-groupe-espace" {...(slug === undefined ? {} : { 'data-slug': slug })}>
					<th scope="rowgroup" colSpan={colonnes} className="sticky left-0 px-3 py-2 text-left text-sm font-medium text-text-2">
						{titre}
					</th>
				</tr>
			)}
			{children}
		</>
	)
}

function LigneTemps({
	ligne,
	rang,
	nombreLignes,
	client,
	idWorkspace,
	personne,
	jours,
	modes,
	saisies,
	deplacer,
	onEnregistre,
	onAnnonce,
}: {
	readonly ligne: LigneMatrice
	readonly rang: number
	readonly nombreLignes: number
	readonly client: ClientCrm
	readonly idWorkspace: string
	readonly personne: string
	readonly jours: readonly string[]
	readonly modes: Readonly<Record<string, ModeJour>>
	readonly saisies: readonly Saisie[]
	readonly deplacer: (ligne: number, colonne: number) => void
	readonly onEnregistre: (ancienne: Saisie | null, nouvelle: Saisie | null, cle: string, jour: string) => void
	readonly onAnnonce: (message: string) => void
}) {
	return (
		<tr className="border-b border-border last:border-b-0" data-testid="temps-ligne" data-cible={ligne.cle}>
			<th scope="row" className={`sticky left-0 z-10 bg-surface py-1 pr-3 text-left font-normal ${RETRAITS[ligne.niveau]}`}>
				{ligne.libelle}
			</th>
			{jours.map((jour, colonne) => (
				<td key={jour} className="px-1 py-1 text-center">
					<CelluleTemps
						client={client}
						// `CRM-161` T3.d : la saisie s'écrit dans l'espace de la ligne — celui de son track ou de son affaire.
						idWorkspace={ligne.workspaceId ?? idWorkspace}
						personne={personne}
						ligne={ligne}
						jour={jour}
						mode={modes[jour] ?? 'quarts'}
						saisies={saisies}
						rang={rang}
						colonne={colonne}
						nombreLignes={nombreLignes}
						deplacer={deplacer}
						onEnregistre={onEnregistre}
						onAnnonce={onAnnonce}
					/>
				</td>
			))}
			{/* Un total nul reste vide, comme une cellule vide : une colonne de « 0 h » se lirait comme remplie (§5.54). */}
			<td className="whitespace-nowrap px-3 py-1 text-right tabular-nums text-text-2" data-testid="temps-total-ligne">
				{totalLigne(saisies, ligne.cle, jours) > 0 ? formaterDuree(enJours(totalLigne(saisies, ligne.cle, jours))) : ''}
			</td>
		</tr>
	)
}

export function CelluleTemps({
	client,
	idWorkspace,
	personne,
	ligne,
	jour,
	mode,
	saisies,
	rang,
	colonne,
	nombreLignes,
	entreeVers = 'ligne',
	deplacer,
	onEnregistre,
	onAnnonce,
}: {
	readonly client: ClientCrm
	readonly idWorkspace: string
	readonly personne: string
	readonly ligne: LigneMatrice
	readonly jour: string
	readonly mode: ModeJour
	readonly saisies: readonly Saisie[]
	readonly rang: number
	readonly colonne: number
	readonly nombreLignes: number
	/** Où `Entrée` mène après l'enregistrement : la ligne suivante dans la matrice, le jour suivant dans la bande (§5.54 bis). */
	readonly entreeVers?: 'ligne' | 'jour'
	readonly deplacer: (ligne: number, colonne: number) => void
	readonly onEnregistre: (ancienne: Saisie | null, nouvelle: Saisie | null, cle: string, jour: string) => void
	readonly onAnnonce: (message: string) => void
}) {
	const minutes = minutesCellule(saisies, ligne.cle, jour)
	const existante = saisies.find((s) => s.worked_on === jour && cleCible(cibleDe(s)) === ligne.cle) ?? null
	const [texte, setTexte] = useState(valeurDeChamp(minutes, mode))
	const [focus, setFocus] = useState(false)
	const [etat, setEtat] = useState<EtatCellule>({ statut: 'repos' })
	const idMotif = useId()

	// CE QUE LA BASE A RETENU POUR CETTE CELLULE, SU DÈS LA RÉPONSE — et non au rendu suivant. `Entrée` enregistre puis
	// déplace le focus, ce qui fait quitter le champ AVANT que la matrice ne soit rendue avec la nouvelle ligne : relu
	// dans les propriétés, l'état serait périmé, et la sortie du champ renverrait une seconde insertion (mesuré : `409`
	// d'unicité, ou `400` du plafond qui compte la valeur deux fois). Une seule écriture vole à la fois, pour la même
	// raison.
	const retenue = useRef<{ minutes: number; existante: Saisie | null }>({ minutes, existante })
	const enVol = useRef<Promise<boolean> | null>(null)
	useEffect(() => {
		if (enVol.current === null) retenue.current = { minutes, existante }
	}, [minutes, existante])

	// Hors du focus, le champ suit la valeur retenue et le mode du jour — SAUF PENDANT UN ENVOI (INC-282) : les propriétés
	// ne portent pas encore la valeur envoyée, et le champ, ramené à l'ancienne, la renverrait à la sortie suivante (mesuré
	// par l'E2E : la cellule quittée puis reprise pendant l'envoi émettait un `DELETE` de la ligne qu'elle venait de créer).
	useEffect(() => {
		if (!focus && enVol.current === null) setTexte(valeurDeChamp(minutes, mode))
	}, [minutes, mode, focus])
	const refChamp = useRef<HTMLInputElement>(null)
	// INC-287 : vrai entre la prise de focus et la pose de la sélection complète (image suivante), tant que rien n’a été saisi.
	const selectionAttendue = useRef(false)

	const nom = t('time.cell.aria', { cible: ligne.libelle, jour: nomJourLong(jour) })

	const enregistrer = (): Promise<boolean> => {
		if (enVol.current !== null) return enVol.current
		const envoi = envoyer().finally(() => {
			enVol.current = null
		})
		enVol.current = envoi
		return envoi
	}

	const envoyer = async (): Promise<boolean> => {
		const { minutes: minutesRetenues, existante: ligneRetenue } = retenue.current
		const lecture = lireSaisie(texte, mode)
		if (!lecture.ok) {
			const cle: CleTraduction =
				lecture.motif === 'borne' ? 'time.cell.invalid.bound' : lecture.motif === 'pas' ? (mode === 'quarts' ? 'time.cell.invalid.quarter' : 'time.cell.invalid.step') : 'time.cell.invalid.format'
			setEtat({ statut: 'invalide', cle })
			onAnnonce(t(cle))
			return false
		}
		if (lecture.minutes === minutesRetenues) {
			if (etat.statut !== 'enregistre') setEtat({ statut: 'repos' })
			return true
		}
		if (depasseLaJournee(saisies, ligne.cle, jour, lecture.minutes)) {
			setEtat({ statut: 'refus', cle: 'time.cell.refused.cap' })
			onAnnonce(t('time.cell.refused.cap'))
			return false
		}
		setEtat({ statut: 'envoi' })
		const issue = await ecrireCellule(client, {
			idWorkspace,
			idPersonne: personne,
			jour,
			cible: ligne.cible,
			minutes: lecture.minutes,
			existante: ligneRetenue,
		})
		if (issue.statut === 'applique') {
			retenue.current = { minutes: lecture.minutes, existante: issue.saisie }
			onEnregistre(ligneRetenue, issue.saisie, ligne.cle, jour)
			setEtat({ statut: 'enregistre' })
			onAnnonce(t('time.cell.saved', { cible: ligne.libelle }))
			return true
		}
		const cle = issue.statut === 'refus' ? REFUS[issue.motif] : 'time.cell.refused.unknown'
		setEtat({ statut: 'refus', cle })
		onAnnonce(t(cle))
		return false
	}

	const surTouche = (e: KeyboardEvent<HTMLInputElement>) => {
		const champ = e.currentTarget
		// INC-287 : la sélection complète est posée à l'image qui suit la prise de focus ; une flèche frappée avant elle — la cadence
		// d'une personne rapide, ou de Playwright — trouve la case remplie sans sélection. La sélection est alors due, non encore
		// posée : la case n'a pas été éditée, la quitter ne perd rien.
		const toutSelectionne =
			champ.value === '' ||
			selectionAttendue.current ||
			(champ.selectionStart === 0 && champ.selectionEnd === champ.value.length)
		if (e.key === 'Enter') {
			e.preventDefault()
			void enregistrer().then((ok) => {
				// INC-282 : le focus n'avance que s'il est encore ici. Parti ailleurs pendant l'envoi — un clic, la saisie
				// suivante —, le ramener le volerait à la cellule que la personne est en train de remplir.
				if (!ok || document.activeElement !== refChamp.current) return
				if (entreeVers === 'jour') {
					if (colonne < 6) deplacer(rang, colonne + 1)
				} else if (rang + 1 < nombreLignes) deplacer(rang + 1, colonne)
			})
		} else if (e.key === 'Escape') {
			e.preventDefault()
			setTexte(valeurDeChamp(minutes, mode))
			setEtat({ statut: 'repos' })
		} else if (toutSelectionne && e.key === 'ArrowDown' && rang + 1 < nombreLignes) {
			e.preventDefault()
			deplacer(rang + 1, colonne)
		} else if (toutSelectionne && e.key === 'ArrowUp' && rang > 0) {
			e.preventDefault()
			deplacer(rang - 1, colonne)
		} else if (toutSelectionne && e.key === 'ArrowRight' && colonne < 6) {
			e.preventDefault()
			deplacer(rang, colonne + 1)
		} else if (toutSelectionne && e.key === 'ArrowLeft' && colonne > 0) {
			e.preventDefault()
			deplacer(rang, colonne - 1)
		}
	}

	const enDefaut = etat.statut === 'invalide' || etat.statut === 'refus'
	const enregistree = etat.statut === 'enregistre'
	const bordure = enDefaut ? 'border-2 border-danger' : enregistree ? 'border border-success' : 'border border-border'
	const affiche = focus ? texte : mode === 'heures' && minutes > 0 ? formaterDuree(enHeures(minutes)) : texte

	return (
		<span className="relative inline-flex flex-col items-center">
			<input
				type="text"
				inputMode="decimal"
				value={affiche}
				aria-label={nom}
				aria-invalid={enDefaut}
				{...(enDefaut ? { 'aria-describedby': idMotif } : {})}
				data-ligne={rang}
				data-colonne={colonne}
				data-testid="temps-cellule"
				data-etat={etat.statut}
				ref={refChamp}
				onFocus={(e) => {
					setFocus(true)
					// Reprise pendant un envoi : le champ garde la valeur envoyée, non l'ancienne (INC-282).
					if (enVol.current === null) setTexte(valeurDeChamp(minutes, mode))
					const element = e.currentTarget
					selectionAttendue.current = true
					requestAnimationFrame(() => {
						selectionAttendue.current = false
						element.select()
					})
				}}
				onChange={(e) => {
					selectionAttendue.current = false
					setTexte(e.target.value)
					if (etat.statut !== 'repos') setEtat({ statut: 'repos' })
				}}
				onBlur={() => {
					setFocus(false)
					void enregistrer()
				}}
				onKeyDown={surTouche}
				className={`h-[var(--size-target)] w-[4rem] rounded-sm bg-surface text-center tabular-nums text-text ${bordure}`}
			/>
			{enDefaut ? (
				<span id={idMotif} role="status" className="mt-1 max-w-[8rem] text-[13px] leading-tight text-danger">
					{t(etat.cle)}
				</span>
			) : null}
		</span>
	)
}

/** « Ajouter une affaire » : une combobox de recherche par titre (§5.21), qui ajoute la ligne sous son channel. */
function AjoutAffaire({
	client,
	espaceUnique,
	dejaPresentes,
	onAjouter,
}: {
	readonly client: ClientCrm
	/** `CRM-161` T3.d : l'espace des seules affaires offertes — celui où une saisie pour un collègue s'écrit ; `undefined`, tous. */
	readonly espaceUnique?: string | undefined
	readonly dejaPresentes: ReadonlySet<string>
	readonly onAjouter: (affaire: Affaire) => void
}) {
	const [terme, setTerme] = useState('')
	const [resultats, setResultats] = useState<readonly Affaire[]>([])
	const [actif, setActif] = useState(-1)
	const idListe = useId()

	useEffect(() => {
		let courant = true
		const minuterie = setTimeout(() => {
			void chercherAffaires(client, terme).then((etat) => {
				if (courant) {
					setResultats(
						etat.statut === 'pret'
							? etat.donnees.filter(
									(a) => !dejaPresentes.has(a.id) && (espaceUnique === undefined || a.workspace_id === espaceUnique),
								)
							: [],
					)
					setActif(-1)
				}
			})
		}, 200)
		return () => {
			courant = false
			clearTimeout(minuterie)
		}
		// `dejaPresentes` est recalculé à chaque rendu : la recherche ne repart que sur le terme.
		// eslint-disable-next-line react-hooks/exhaustive-deps
	}, [client, terme, espaceUnique])

	const choisir = (affaire: Affaire) => {
		onAjouter(affaire)
		setTerme('')
		setResultats([])
	}

	const ouverte = terme.trim() !== '' && resultats.length > 0

	return (
		<div className="relative flex max-w-[480px] flex-col gap-1">
			<label className="inline-flex items-center gap-2 text-sm font-medium">
				<Plus aria-hidden="true" size={16} />
				{t('time.add.label')}
			</label>
			<input
				type="text"
				role="combobox"
				aria-label={t('time.add.label')}
				aria-expanded={ouverte}
				aria-controls={idListe}
				aria-autocomplete="list"
				{...(actif >= 0 ? { 'aria-activedescendant': `${idListe}-${actif}` } : {})}
				value={terme}
				placeholder={t('time.add.placeholder')}
				data-testid="temps-ajout-affaire"
				onChange={(e) => setTerme(e.target.value)}
				onKeyDown={(e) => {
					if (e.key === 'ArrowDown' && resultats.length > 0) {
						e.preventDefault()
						setActif((n) => Math.min(n + 1, resultats.length - 1))
					} else if (e.key === 'ArrowUp' && resultats.length > 0) {
						e.preventDefault()
						setActif((n) => Math.max(n - 1, 0))
					} else if (e.key === 'Enter' && actif >= 0) {
						e.preventDefault()
						const affaire = resultats[actif]
						if (affaire !== undefined) choisir(affaire)
					} else if (e.key === 'Escape') {
						setTerme('')
					}
				}}
				className="min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-3 text-text"
			/>
			{ouverte ? (
				<ul id={idListe} role="listbox" className="rounded-md border border-border bg-surface py-1 shadow-card">
					{resultats.map((affaire, i) => (
						<li
							key={affaire.id}
							id={`${idListe}-${i}`}
							role="option"
							aria-selected={i === actif}
							onMouseDown={(e) => {
								e.preventDefault()
								choisir(affaire)
							}}
							className={`flex min-h-[var(--size-target)] cursor-pointer items-center px-3 ${i === actif ? 'bg-hover' : ''}`}
						>
							{affaire.title}
						</li>
					))}
				</ul>
			) : terme.trim() !== '' ? (
				<p className="text-sm text-text-2">{t('time.add.none')}</p>
			) : null}
		</div>
	)
}
