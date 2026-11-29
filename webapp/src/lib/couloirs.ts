// @spec CRM-130 (docs/BACKLOG.md) — tranche T2 : le board lit et rend les couloirs d'un channel
// @spec docs/SPEC-couloirs.md §5.2 (les lectures), §5.3 (deux requêtes de plus, en parallèle), §6 et §6.4 (la bande, « Hors couloir »,
//       les états, le repli partagé et celui de session) ; docs/DESIGN_SYSTEM.md §5.118
// @spec CLAUDE.md §10 (aucun droit décidé ici : l'appartenance est rendue par la base), §11 (catégorie 2 : `sessionStorage`)
//
// Ce module ne décide ni de l'appartenance d'une affaire à un couloir, ni de qui replie : `board_lane_assignment` rend le couloir
// de chaque rattachement (le manuel prime, puis l'ordre — décisions 863 et 864), et `lane_set_collapsed` est refusée par la base à
// qui n'écrit pas le channel. La webapp LIT, répartit les cartes que le board montre déjà, et garde en session le repli que la
// personne a inversé pour elle seule.

import { useCallback, useEffect, useRef, useState } from 'react'
import { classerErreur, enChargement, enErreur, pret, type EtatAsync } from './async'
import type { CarteBoard, ColonneBoard, ModeleBoard } from './board'
import type { ClientCrm } from './supabase'

export type NatureCouloir = 'rule' | 'manual'
export type PorteeCouloir = 'channel' | 'track' | 'workspace'

/** Un couloir tel que `board_lanes` le rend pour ce channel : son rang et son état replié sont ceux du channel. */
export type CouloirBoard = {
	readonly id: string
	readonly nom: string
	readonly nature: NatureCouloir
	readonly portee: PorteeCouloir
	readonly position: number
	readonly replie: boolean
	/** Vrai pour un couloir général (portée `track` ou `workspace`) lié à ce channel : un lien, jamais une copie. */
	readonly importe: boolean
	/** Les channels qui l'utilisent, tous espaces confondus de lecture : un nombre, jamais un nom. */
	readonly nombreChannels: number
}

export type ContenuCouloirs = {
	readonly couloirs: readonly CouloirBoard[]
	/** Le couloir de chaque rattachement actif du channel ; `null` : hors couloir. Un rattachement absent est hors couloir. */
	readonly affectation: ReadonlyMap<string, string | null>
}

/** L'identifiant de la bande « Hors couloir » (§6.2) : elle n'est pas un couloir et n'a pas d'identifiant en base. */
export const BANDE_HORS_COULOIR = 'hors-couloir'

export type BandeBoard = {
	readonly id: string
	/** `null` pour « Hors couloir ». */
	readonly couloir: CouloirBoard | null
	/** Les mêmes colonnes que le board, chacune ne portant que les cartes de la bande ; le cumul n'est pas recalculé par bande. */
	readonly colonnes: readonly ColonneBoard[]
	/** Les affaires visibles de la bande, comme le board les compte. */
	readonly nombre: number
}

function lireNature(valeur: string): NatureCouloir | null {
	return valeur === 'rule' || valeur === 'manual' ? valeur : null
}

function lirePortee(valeur: string): PorteeCouloir | null {
	return valeur === 'channel' || valeur === 'track' || valeur === 'workspace' ? valeur : null
}

/**
 * Les deux lectures du §5.2, en parallèle. Une réponse que la forme ne reconnaît pas est un ÉCHEC, jamais « aucun couloir » :
 * un board sans couloir, rendu comme tel après une réponse illisible, mentirait sur ce que le channel porte.
 */
export async function lireCouloirs(client: ClientCrm, idChannel: string): Promise<EtatAsync<ContenuCouloirs>> {
	try {
		const [lanes, affectation] = await Promise.all([
			client.rpc('board_lanes', { p_channel: idChannel }),
			client.rpc('board_lane_assignment', { p_channel: idChannel }),
		])
		if (lanes.error !== null) return enErreur(classerErreur(lanes.status, lanes.error.message))
		if (affectation.error !== null) return enErreur(classerErreur(affectation.status, affectation.error.message))
		const couloirs: CouloirBoard[] = []
		for (const ligne of lanes.data) {
			const nature = lireNature(ligne.kind)
			const portee = lirePortee(ligne.scope)
			if (nature === null || portee === null) {
				return enErreur({ nature: 'unknown', detail: `couloir illisible : ${ligne.kind}, ${ligne.scope}` })
			}
			couloirs.push({
				id: ligne.lane_id,
				nom: ligne.name,
				nature,
				portee,
				position: Number(ligne.position),
				replie: ligne.collapsed,
				importe: ligne.is_imported,
				nombreChannels: ligne.channel_count,
			})
		}
		couloirs.sort((a, b) => a.position - b.position)
		return pret({
			couloirs,
			affectation: new Map(affectation.data.map((ligne) => [ligne.placement_id, ligne.lane_id] as const)),
		})
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Le rattachement que la carte du board représente (`card_placements[0]`, §14 de `docs/SPEC-rattachements.md`). */
export function rattachementDeLaCarte(carte: CarteBoard): string | null {
	return carte.card.card_placements?.[0]?.id ?? null
}

/**
 * Répartit les colonnes du board en bandes (§6.1, §6.2). Sans couloir, aucune bande : le board se rend comme avant. « Hors
 * couloir » ouvre la liste quand elle retient au moins une affaire visible. Une carte que la réponse ne nomme pas est hors couloir.
 */
export function repartirParCouloir(modele: ModeleBoard, contenu: ContenuCouloirs): readonly BandeBoard[] {
	if (contenu.couloirs.length === 0) return []
	const idCouloirs = new Set(contenu.couloirs.map((couloir) => couloir.id))
	const couloirDe = (carte: CarteBoard): string => {
		const rattachement = rattachementDeLaCarte(carte)
		const cible = rattachement === null ? null : (contenu.affectation.get(rattachement) ?? null)
		return cible !== null && idCouloirs.has(cible) ? cible : BANDE_HORS_COULOIR
	}
	const bande = (id: string, couloir: CouloirBoard | null): BandeBoard => {
		const colonnes = modele.colonnes.map((colonne) => ({
			...colonne,
			cartes: colonne.cartes.filter((carte) => couloirDe(carte) === id),
			cumul: null,
		}))
		return { id, couloir, colonnes, nombre: colonnes.reduce((total, colonne) => total + colonne.cartes.length, 0) }
	}
	const horsCouloir = bande(BANDE_HORS_COULOIR, null)
	const bandes = contenu.couloirs.map((couloir) => bande(couloir.id, couloir))
	return horsCouloir.nombre > 0 ? [horsCouloir, ...bandes] : bandes
}

// --- Le repli que la personne a inversé pour sa session (§6.3, `CLAUDE.md` §11, catégorie 2) --------------------------------------

const PREFIXE_SESSION = 'p2enjoy-crm.couloirs.'

/** Les couloirs dont la personne a inversé le repli pour sa seule session, dans ce channel. Jamais une exception. */
export function lireInversions(idChannel: string): ReadonlySet<string> {
	try {
		const brut = globalThis.sessionStorage?.getItem(`${PREFIXE_SESSION}${idChannel}`)
		if (brut === null || brut === undefined) return new Set()
		const liste: unknown = JSON.parse(brut)
		return new Set(Array.isArray(liste) ? liste.filter((x): x is string => typeof x === 'string') : [])
	} catch {
		return new Set()
	}
}

export function ecrireInversions(idChannel: string, inversions: ReadonlySet<string>): void {
	try {
		if (inversions.size === 0) globalThis.sessionStorage?.removeItem(`${PREFIXE_SESSION}${idChannel}`)
		else globalThis.sessionStorage?.setItem(`${PREFIXE_SESSION}${idChannel}`, JSON.stringify([...inversions]))
	} catch {
		// Le stockage de session peut être refusé (navigation privée, quota) : le repli reste alors celui de la page.
	}
}

/** L'état replié effectif d'un couloir : celui du channel, inversé si la personne l'a inversé pour sa session. */
export function estReplie(couloir: CouloirBoard, inversions: ReadonlySet<string>): boolean {
	return inversions.has(couloir.id) ? !couloir.replie : couloir.replie
}

/**
 * Les couloirs du board : lus avec le channel, relus à la demande, et leur repli partagé écrit par `lane_set_collapsed`.
 * `repliPartage` écrit en base et rend `true` ; la base peut refuser (qui n'écrit pas le channel) : le retour arrière est alors fait ici.
 */
export function useCouloirs(
	client: ClientCrm | null,
	idChannel: string | undefined,
): {
	readonly etat: EtatAsync<ContenuCouloirs>
	readonly relire: () => void
	readonly repliPartage: (idCouloir: string, replie: boolean) => Promise<boolean>
} {
	const [etat, setEtat] = useState<EtatAsync<ContenuCouloirs>>(enChargement)
	const [tentative, setTentative] = useState(0)
	const courant = useRef(0)

	useEffect(() => {
		if (client === null || idChannel === undefined) return
		const rang = ++courant.current
		void lireCouloirs(client, idChannel).then((lu) => {
			if (rang === courant.current) setEtat(lu)
		})
	}, [client, idChannel, tentative])

	// Changer de channel repart d'un état de chargement : le board ne montre jamais les couloirs d'un autre channel.
	useEffect(() => {
		setEtat(enChargement)
	}, [idChannel])

	const relire = useCallback(() => setTentative((n) => n + 1), [])

	const repliPartage = useCallback(
		async (idCouloir: string, replie: boolean): Promise<boolean> => {
			if (client === null || idChannel === undefined) return false
			const remplacer = (valeur: boolean) =>
				setEtat((precedent) =>
					precedent.statut !== 'pret'
						? precedent
						: pret({
								...precedent.donnees,
								couloirs: precedent.donnees.couloirs.map((couloir) =>
									couloir.id === idCouloir ? { ...couloir, replie: valeur } : couloir,
								),
							}),
				)
			remplacer(replie)
			try {
				const reponse = await client.rpc('lane_set_collapsed', { p_channel: idChannel, p_lane: idCouloir, p_collapsed: replie })
				if (reponse.error === null) return true
			} catch {
				// Le retour arrière ci-dessous : une écriture qui n'a pas abouti ne laisse pas un état que la base n'a pas.
			}
			remplacer(!replie)
			return false
		},
		[client, idChannel],
	)

	return { etat, relire, repliPartage }
}
