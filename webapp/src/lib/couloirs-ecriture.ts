// @spec CRM-130 (docs/BACKLOG.md) — tranche T3 : les gestes de l'écran sur les couloirs du board — créer, modifier, supprimer,
//       importer, réordonner, ajouter et sortir des affaires
// @spec docs/SPEC-couloirs.md §5.4 (les signatures et les refus), §7.6 (la règle depuis le formulaire, `p_after` d'un déplacement,
//       l'effectif d'exclusivité, les refus traduits), §8 (qui écrit : la base tranche) ; docs/DESIGN_SYSTEM.md §5.119
// @spec CLAUDE.md §10 (aucune règle d'accès décidée ici : chaque fonction nomme son refus, la base tranche), §23 (textes centralisés)
//
// Ce module compose et classe ; il ne décide d'aucun droit. Les écritures sont les fonctions de la base (§5.2), et chaque refus
// qu'elles lèvent est traduit en une phrase de l'écran — jamais le code brut, jamais le message de la base.

import type { ChampDeclarable } from './administration-workflows'
import { communsVersStructure, filtreDeStructure, structureDe, structureVersCommuns, type FiltreStructure } from './filtres-communs'
import type { Json } from './database.types'
import type { CleTraduction } from '../i18n'
import type { ContenuCouloirs, CouloirBoard } from './couloirs'
import type { ClientCrm } from './supabase'

/** Les bornes que le formulaire dit et que la base garde (§3 de `docs/SPEC-couloirs.md`, §7.6). */
export const NOM_COULOIR_MAX = 60
export const RECHERCHE_MAX = 200
export const INACTIVITE_MIN = 1
export const INACTIVITE_MAX = 3650

/** La règle d'un couloir automatique : les clés fermées de la base, en anglais, et rien d'autre. */
export type RegleCouloir = {
	readonly step_id?: string
	readonly label_id?: string
	readonly search?: string
	readonly common_fields?: Readonly<Record<string, FiltreStructure>>
	readonly time_zone?: string
	readonly inactive_for_days?: number
}

/** Ce que le formulaire garde pendant la saisie : des chaînes, comme les contrôles de la vue liste. */
export type SaisieRegle = {
	/** L'identifiant de l'étape, ou `''` pour « Toutes ». */
	readonly etape: string
	readonly etiquette: string
	readonly recherche: string
	/** Les filtres de champ bruts, par clé de champ — la forme que le panneau de la vue liste compose. */
	readonly communs: Readonly<Record<string, string>>
	readonly inactif: string
}

export const SAISIE_VIDE: SaisieRegle = { etape: '', etiquette: '', recherche: '', communs: {}, inactif: '' }

export type LectureInactivite =
	| { readonly statut: 'vide' }
	| { readonly statut: 'ok'; readonly jours: number }
	| { readonly statut: 'illisible' }

/** « Sans activité depuis … jours » : un entier de 1 à 3650, vide = sans critère. Tout le reste est illisible. */
export function lireInactivite(saisie: string): LectureInactivite {
	const net = saisie.trim()
	if (net === '') return { statut: 'vide' }
	if (!/^\d+$/.test(net)) return { statut: 'illisible' }
	const jours = Number(net)
	return jours >= INACTIVITE_MIN && jours <= INACTIVITE_MAX ? { statut: 'ok', jours } : { statut: 'illisible' }
}

/**
 * La règle qu'envoie le formulaire : seulement les clés posées. `time_zone` est celui de l'espace et n'est envoyé QUE si des
 * champs de l'affaire filtrent (il ne sert qu'à lire le jour d'un champ date et heure). Une saisie d'inactivité illisible n'est
 * pas envoyée : le formulaire la refuse avant.
 */
export function regleDepuisSaisie(saisie: SaisieRegle, champs: readonly ChampDeclarable[], fuseau: string | null): RegleCouloir {
	const communs = communsVersStructure(champs, saisie.communs)
	const inactivite = lireInactivite(saisie.inactif)
	const recherche = saisie.recherche.trim()
	return {
		...(saisie.etape === '' ? {} : { step_id: saisie.etape }),
		...(saisie.etiquette === '' ? {} : { label_id: saisie.etiquette }),
		...(recherche === '' ? {} : { search: recherche }),
		...(Object.keys(communs).length === 0 ? {} : { common_fields: communs, ...(fuseau === null ? {} : { time_zone: fuseau }) }),
		...(inactivite.statut === 'ok' ? { inactive_for_days: inactivite.jours } : {}),
	}
}

/** Les filtres de champ bruts de la saisie diffèrent-ils de ceux de la règle enregistrée ? Comparés sous une forme canonique. */
export function communsModifies(initiale: RegleCouloir, saisie: SaisieRegle): boolean {
	return canonique(saisie.communs) !== canonique(saisieDepuisRegle(initiale).communs)
}

/**
 * La règle d'un couloir MODIFIÉ (revue de 7a, F2) : la règle ENREGISTRÉE, dont seules les clés que la personne a changées sont réécrites. Recomposer toute
 * la règle depuis le formulaire changeait le fuseau d'une règle posée par l'API ou le connecteur (le jour d'un champ date et heure passait de UTC au
 * fuseau de l'espace), et supprimait en silence le filtre d'un champ archivé, que le formulaire ne propose plus. Ici, une clé inchangée reste telle que
 * la base la garde ; un filtre de champ non proposé est conservé même quand les autres filtres de champ changent ; `time_zone` stocké est gardé, et
 * le fuseau de l'espace n'est posé que s'il manquait à des filtres de champ que la personne vient d'écrire.
 */
export function regleModifiee(initiale: RegleCouloir, saisie: SaisieRegle, champs: readonly ChampDeclarable[], fuseau: string | null): RegleCouloir {
	const depart = saisieDepuisRegle(initiale)
	const nouvelle = regleDepuisSaisie(saisie, champs, fuseau)
	const regle: { -readonly [K in keyof RegleCouloir]: RegleCouloir[K] } = { ...initiale }
	const reprendre = (modifie: boolean, cle: 'step_id' | 'label_id' | 'search' | 'inactive_for_days') => {
		if (!modifie) return
		const valeur = nouvelle[cle]
		if (valeur === undefined) delete regle[cle]
		else (regle as Record<string, unknown>)[cle] = valeur
	}
	reprendre(saisie.etape !== depart.etape, 'step_id')
	reprendre(saisie.etiquette !== depart.etiquette, 'label_id')
	reprendre(saisie.recherche.trim() !== depart.recherche.trim(), 'search')
	reprendre(saisie.inactif.trim() !== depart.inactif.trim(), 'inactive_for_days')
	if (communsModifies(initiale, saisie)) {
		const proposes = new Set(champs.map((champ) => champ.key))
		const gardes = Object.entries(initiale.common_fields ?? {}).filter(([cle]) => !proposes.has(cle))
		const filtres = { ...Object.fromEntries(gardes), ...(nouvelle.common_fields ?? {}) }
		if (Object.keys(filtres).length === 0) {
			delete regle.common_fields
			delete regle.time_zone
		} else {
			regle.common_fields = filtres
			// Le fuseau stocké reste ; sinon celui de l'espace, que ces filtres de champ viennent d'exiger.
			if (regle.time_zone === undefined && fuseau !== null) regle.time_zone = fuseau
		}
	}
	return regle
}

/** Une règle sans critère retiendrait toutes les affaires du channel : le formulaire la refuse (§7.6). */
export function regleEstVide(regle: RegleCouloir): boolean {
	return (
		regle.step_id === undefined &&
		regle.label_id === undefined &&
		regle.search === undefined &&
		regle.common_fields === undefined &&
		regle.inactive_for_days === undefined
	)
}

const FORME_UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i

/** Relit une règle venue du réseau : une clé inconnue ou mal formée est ignorée, jamais rejouée à la base. */
export function lireRegle(brut: unknown): RegleCouloir {
	if (brut === null || typeof brut !== 'object' || Array.isArray(brut)) return {}
	const r = brut as Record<string, unknown>
	const jours = r['inactive_for_days']
	return {
		...(typeof r['step_id'] === 'string' && FORME_UUID.test(r['step_id']) ? { step_id: r['step_id'] } : {}),
		...(typeof r['label_id'] === 'string' && FORME_UUID.test(r['label_id']) ? { label_id: r['label_id'] } : {}),
		...(typeof r['search'] === 'string' && r['search'].trim() !== '' ? { search: r['search'].trim() } : {}),
		...lireFiltresCommuns(r['common_fields']),
		...(typeof r['time_zone'] === 'string' ? { time_zone: r['time_zone'] } : {}),
		...(typeof jours === 'number' && Number.isInteger(jours) && jours >= INACTIVITE_MIN && jours <= INACTIVITE_MAX
			? { inactive_for_days: jours }
			: {}),
	}
}

/** Les filtres de champ d'une règle, relus un à un : une forme illisible est ignorée, comme l'adresse et les vues le font. */
function lireFiltresCommuns(brut: unknown): Pick<RegleCouloir, 'common_fields'> {
	if (brut === null || typeof brut !== 'object' || Array.isArray(brut)) return {}
	const lus = Object.entries(brut as Record<string, unknown>).flatMap(([cle, valeur]) => {
		const filtre = filtreDeStructure(valeur)
		return filtre === null ? [] : [[cle, structureDe(filtre)] as const]
	})
	return lus.length === 0 ? {} : { common_fields: Object.fromEntries(lus) }
}

/** La saisie qu'une règle enregistrée donne au formulaire de modification. */
export function saisieDepuisRegle(regle: RegleCouloir): SaisieRegle {
	return {
		etape: regle.step_id ?? '',
		etiquette: regle.label_id ?? '',
		recherche: regle.search ?? '',
		communs: structureVersCommuns(regle.common_fields),
		inactif: regle.inactive_for_days === undefined ? '' : String(regle.inactive_for_days),
	}
}

/** Deux règles disent-elles la même chose ? Comparées sous une forme canonique (clés triées), jamais par identité. */
export function reglesEgales(a: RegleCouloir, b: RegleCouloir): boolean {
	return canonique(a) === canonique(b)
}

function canonique(valeur: unknown): string {
	if (valeur === null || typeof valeur !== 'object') return JSON.stringify(valeur)
	if (Array.isArray(valeur)) return `[${valeur.map(canonique).join(',')}]`
	const objet = valeur as Record<string, unknown>
	return `{${Object.keys(objet)
		.sort()
		.map((cle) => `${JSON.stringify(cle)}:${canonique(objet[cle])}`)
		.join(',')}}`
}

// --- Réordonner (§7.6, « Réordonner ») ----------------------------------------------------------------------------------------

export type DeplacementCouloir =
	| { readonly possible: false }
	/** `apres` : le couloir après lequel placer (`null` : en tête) ; `rang` : la position 1-based qu'il aura, sur `total`. */
	| { readonly possible: true; readonly apres: string | null; readonly rang: number; readonly total: number }

const parPosition = (couloirs: readonly CouloirBoard[]): readonly CouloirBoard[] =>
	[...couloirs].sort((a, b) => a.position - b.position)

/**
 * « Monter » place le couloir JUSTE AVANT son voisin du dessus : `p_after` est le couloir deux rangs plus haut, ou nul (en tête) si
 * le couloir est le deuxième. Le premier ne monte pas. L'ordre est celui de `board_lanes` tel qu'affiché.
 */
export function deplacementMonter(couloirs: readonly CouloirBoard[], idCouloir: string): DeplacementCouloir {
	const ordre = parPosition(couloirs)
	const rang = ordre.findIndex((couloir) => couloir.id === idCouloir)
	if (rang <= 0) return { possible: false }
	return { possible: true, apres: rang === 1 ? null : (ordre[rang - 2]?.id ?? null), rang, total: ordre.length }
}

/** « Descendre » le place JUSTE APRÈS son voisin du dessous (`p_after` est ce voisin). Le dernier ne descend pas. */
export function deplacementDescendre(couloirs: readonly CouloirBoard[], idCouloir: string): DeplacementCouloir {
	const ordre = parPosition(couloirs)
	const rang = ordre.findIndex((couloir) => couloir.id === idCouloir)
	if (rang < 0 || rang >= ordre.length - 1) return { possible: false }
	return { possible: true, apres: ordre[rang + 1]?.id ?? null, rang: rang + 2, total: ordre.length }
}

// --- L'exclusivité, dite avant le geste (§7.3, §7.6) ----------------------------------------------------------------------------

/**
 * Parmi les rattachements sélectionnés, ceux qui quitteraient leur couloir actuel : ceux dont le couloir courant (celui de
 * `board_lane_assignment`) est UN AUTRE couloir MANUEL que la cible. Un couloir automatique ou « hors couloir » n'est pas compté :
 * le manuel prime (§5.1), ils ne quittent aucun couloir manuel.
 */
export function effectifExclusivite(
	rattachements: readonly string[],
	contenu: ContenuCouloirs,
	idCible: string | null,
): number {
	const manuels = new Set(contenu.couloirs.filter((couloir) => couloir.nature === 'manual').map((couloir) => couloir.id))
	let quittent = 0
	for (const rattachement of rattachements) {
		const actuel = contenu.affectation.get(rattachement) ?? null
		if (actuel !== null && actuel !== idCible && manuels.has(actuel)) quittent++
	}
	return quittent
}

// --- Les refus, traduits (§7.6, « Les refus, traduits ») ----------------------------------------------------------------------------

export type RefusCouloir = {
	readonly cle: CleTraduction
	readonly valeurs?: Readonly<Record<string, string>>
	/** Vrai : l'écran relit les couloirs (la bande a pu disparaître, le board a pu changer). */
	readonly relire: boolean
	/** Vrai : la sélection reste, si elle est toujours valable. */
	readonly garderSelection: boolean
}

/** Ce que le client rend d'une écriture refusée : le message de la base est le code ; `code` est l'état SQL ; `details`, le détail. */
export type ErreurEcriture = {
	readonly message?: string | undefined
	readonly code?: string | undefined
	readonly details?: string | undefined
}

/** Traduit un refus de la base en une phrase de l'écran. « Tout autre » est une phrase neutre, jamais le message de la base. */
export function traduireRefus(erreur: ErreurEcriture | null): RefusCouloir {
	const code = (erreur?.message ?? '').trim()
	if (erreur?.code === '42501' || code === 'not_allowed') return { cle: 'lanes.error.droit', relire: false, garderSelection: true }
	switch (code) {
		case 'lane_name_taken':
			return { cle: 'lanes.error.nomPris', relire: false, garderSelection: true }
		case 'invalid_rule':
			return { cle: 'lanes.error.regle', relire: false, garderSelection: true }
		case 'lane_not_found':
			return { cle: 'lanes.error.introuvable', relire: true, garderSelection: false }
		case 'lane_already_linked':
			return { cle: 'lanes.error.dejaLie', relire: true, garderSelection: false }
		case 'lane_import_conflict': {
			const n = /^\d+$/.test((erreur?.details ?? '').trim()) ? (erreur?.details ?? '').trim() : '0'
			return { cle: Number(n) === 1 ? 'lanes.error.conflit.one' : 'lanes.error.conflit.other', valeurs: { n }, relire: false, garderSelection: false }
		}
		case 'placement_not_linked':
		case 'placement_not_in_channel':
		case 'not_manual':
			return { cle: 'lanes.error.selection', relire: true, garderSelection: true }
		default:
			return { cle: 'lanes.error.autre', relire: false, garderSelection: true }
	}
}

export type IssueEcriture<T = undefined> =
	| { readonly statut: 'ok'; readonly valeur: T }
	| { readonly statut: 'refus'; readonly refus: RefusCouloir }

function refuse<T>(erreur: ErreurEcriture | null): IssueEcriture<T> {
	return { statut: 'refus', refus: traduireRefus(erreur) }
}

/**
 * Une écriture qui rend une valeur (l'identifiant créé, un nombre). Une réponse sans valeur est un refus « autre » : on ne devine
 * jamais un succès. Une panne de transport (le client lève) en est un aussi.
 */
async function ecrire<T>(
	appel: () => PromiseLike<{ readonly data: T | null; readonly error: ErreurEcriture | null }>,
): Promise<IssueEcriture<T>> {
	try {
		const reponse = await appel()
		if (reponse.error !== null) return refuse(reponse.error)
		return reponse.data === null || reponse.data === undefined ? refuse(null) : { statut: 'ok', valeur: reponse.data }
	} catch {
		return refuse(null)
	}
}

/** Une écriture qui ne rend rien (`lane_update`, `lane_delete`, …) : seul l'absence d'erreur dit le succès. */
async function ecrireVide(appel: () => PromiseLike<{ readonly error: ErreurEcriture | null }>): Promise<IssueEcriture<undefined>> {
	try {
		const reponse = await appel()
		return reponse.error === null ? { statut: 'ok', valeur: undefined } : refuse(reponse.error)
	} catch {
		return refuse(null)
	}
}

// --- Les écritures : les fonctions du §5.2, une par geste ----------------------------------------------------------------------------

export type PorteeNouveauCouloir = 'channel' | 'track' | 'workspace'

export type DemandeCreation = {
	readonly portee: PorteeNouveauCouloir
	/** Le channel, le track ou l'espace, selon la portée (§5.4). */
	readonly cible: string
	readonly nature: 'rule' | 'manual'
	readonly nom: string
	readonly regle?: RegleCouloir
	/** Un couloir manuel de portée `channel` seulement : ses premiers rattachements. */
	readonly rattachements?: readonly string[]
}

export function creerCouloir(client: ClientCrm, demande: DemandeCreation): Promise<IssueEcriture<string>> {
	return ecrire(() =>
		client.rpc('lane_create', {
			p_scope: demande.portee,
			p_target: demande.cible,
			p_kind: demande.nature,
			p_name: demande.nom,
			...(demande.regle === undefined ? {} : { p_rule: demande.regle as unknown as Json }),
			...(demande.rattachements === undefined ? {} : { p_placements: [...demande.rattachements] }),
		}),
	)
}

/** L'envoi ne porte que ce qui a changé (§7.6) : un nom ou une règle absents ne sont pas envoyés. */
export function modifierCouloir(
	client: ClientCrm,
	idCouloir: string,
	changements: { readonly nom?: string; readonly regle?: RegleCouloir },
): Promise<IssueEcriture<undefined>> {
	return ecrireVide(() =>
		client.rpc('lane_update', {
			p_lane: idCouloir,
			...(changements.nom === undefined ? {} : { p_name: changements.nom }),
			...(changements.regle === undefined ? {} : { p_rule: changements.regle as unknown as Json }),
		}),
	)
}

export function supprimerCouloir(client: ClientCrm, idCouloir: string): Promise<IssueEcriture<undefined>> {
	return ecrireVide(() => client.rpc('lane_delete', { p_lane: idCouloir }))
}

export function importerCouloir(client: ClientCrm, idChannel: string, idCouloir: string): Promise<IssueEcriture<undefined>> {
	return ecrireVide(() => client.rpc('lane_import', { p_channel: idChannel, p_lane: idCouloir }))
}

export function retirerCouloir(client: ClientCrm, idChannel: string, idCouloir: string): Promise<IssueEcriture<undefined>> {
	return ecrireVide(() => client.rpc('lane_unlink', { p_channel: idChannel, p_lane: idCouloir }))
}

export function reordonnerCouloir(
	client: ClientCrm,
	idChannel: string,
	idCouloir: string,
	apres: string | null,
): Promise<IssueEcriture<undefined>> {
	return ecrireVide(() =>
		client.rpc('lane_reorder', { p_channel: idChannel, p_lane: idCouloir, ...(apres === null ? {} : { p_after: apres }) }),
	)
}

export function placerAffaires(client: ClientCrm, idCouloir: string, rattachements: readonly string[]): Promise<IssueEcriture<number>> {
	return ecrire(() => client.rpc('lane_place', { p_lane: idCouloir, p_placements: [...rattachements] }))
}

export function sortirAffaires(client: ClientCrm, rattachements: readonly string[]): Promise<IssueEcriture<number>> {
	return ecrire(() => client.rpc('lane_unplace', { p_placements: [...rattachements] }))
}

/** L'aperçu d'une règle : combien de rattachements DE CE CHANNEL elle retiendrait (§5.2). */
export function apercuRegle(client: ClientCrm, idChannel: string, regle: RegleCouloir): Promise<IssueEcriture<number>> {
	return ecrire(() => client.rpc('lane_rule_preview', { p_channel: idChannel, p_rule: regle as unknown as Json }))
}

export type CandidatImport = {
	readonly id: string
	readonly nom: string
	readonly nature: 'rule' | 'manual'
	readonly portee: 'track' | 'workspace'
	/** Le nombre total de channels qui l'utilisent : un nombre, jamais un nom (§5.4). */
	readonly nombreChannels: number
}

/** Les couloirs que ce channel peut importer. Une ligne dont la forme n'est pas reconnue est écartée, jamais devinée. */
export async function lireCandidatsImport(
	client: ClientCrm,
	idChannel: string,
): Promise<IssueEcriture<readonly CandidatImport[]>> {
	const issue = await ecrire(() => client.rpc('lane_import_candidates', { p_channel: idChannel }))
	if (issue.statut === 'refus') return issue
	const candidats: CandidatImport[] = []
	for (const ligne of issue.valeur) {
		const nature = ligne.kind === 'rule' || ligne.kind === 'manual' ? ligne.kind : null
		const portee = ligne.scope === 'track' || ligne.scope === 'workspace' ? ligne.scope : null
		if (nature === null || portee === null) continue
		candidats.push({ id: ligne.lane_id, nom: ligne.name, nature, portee, nombreChannels: Number(ligne.channel_count) })
	}
	candidats.sort((a, b) => a.nom.localeCompare(b.nom, 'fr', { sensitivity: 'base' }))
	return { statut: 'ok', valeur: candidats }
}

/** La règle enregistrée d'un couloir de règle, lue sous la RLS de la personne (le formulaire de modification s'en pré-remplit). */
export async function lireRegleEnregistree(client: ClientCrm, idCouloir: string): Promise<IssueEcriture<RegleCouloir>> {
	try {
		const reponse = await client.from('lanes').select('rule').eq('id', idCouloir).maybeSingle()
		if (reponse.error !== null) return refuse(reponse.error)
		// Un couloir qu'on ne lit plus (supprimé ailleurs) n'a pas de ligne : c'est `lane_not_found`, comme la base le dirait.
		if (reponse.data === null) return refuse({ message: 'lane_not_found' })
		return { statut: 'ok', valeur: lireRegle(reponse.data.rule) }
	} catch {
		return refuse(null)
	}
}
