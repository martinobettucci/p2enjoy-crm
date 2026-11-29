// @verifies CRM-130 (docs/BACKLOG.md) — tranche T2 : la lecture des couloirs, leur répartition en bandes, le repli de session
// @verifies docs/SPEC-couloirs.md §5.2 (les deux lectures), §6.1 et §6.2 (bandes, « Hors couloir »), §6.4 (repli partagé et de session) ;
//           docs/DESIGN_SYSTEM.md §5.118 ; CLAUDE.md §11 (`sessionStorage`, catégorie 2)

import { afterEach, describe, expect, it, vi } from 'vitest'
import { composerBoard, type CardBoard, type EtapeBoard } from './board'
import {
	BANDE_HORS_COULOIR,
	ecrireInversions,
	estReplie,
	lireCouloirs,
	lireInversions,
	rattachementDeLaCarte,
	repartirParCouloir,
	type ContenuCouloirs,
	type CouloirBoard,
} from './couloirs'
import type { ClientCrm } from './supabase'

afterEach(() => sessionStorage.clear())

const ETAPES: readonly EtapeBoard[] = [
	{ id: 's1', position: 1, libelle: 'Prospection', couleur: 'neutral', kind: 'open', seuilJours: 14, initiale: true, description: null },
	{ id: 's2', position: 2, libelle: 'Relance', couleur: 'accent', kind: 'open', seuilJours: 7, initiale: false, description: null },
]
const MAINTENANT = new Date('2026-11-29T12:00:00.000Z')

function card(id: string, etape: string, snoozed: string | null = null): CardBoard {
	return {
		id,
		title: id,
		description: null,
		health_momentum: null,
		health_commercial: null,
		position: 1,
		amount: null,
		currency: 'EUR',
		next_action: null,
		current_step_id: etape,
		entered_step_at: MAINTENANT.toISOString(),
		snoozed_until: snoozed,
		email_local_part: `c-${id}`,
		owner_id: null,
		responsable: null,
		card_placements: [{ id: `r-${id}`, created_at: MAINTENANT.toISOString() }],
	}
}

const lane = (partiel: Partial<CouloirBoard> & Pick<CouloirBoard, 'id' | 'nom'>): CouloirBoard => ({
	nature: 'rule',
	portee: 'channel',
	position: 1,
	replie: false,
	importe: false,
	nombreChannels: 1,
	...partiel,
})

function clientRpc(reponses: Readonly<Record<string, unknown>>): ClientCrm {
	return {
		rpc: vi.fn((nom: string) => {
			const r = reponses[nom]
			if (r instanceof Error) return Promise.reject(r)
			return Promise.resolve(r ?? { data: [], error: null, status: 200 })
		}),
	} as unknown as ClientCrm
}

describe('lireCouloirs (docs/SPEC-couloirs.md §5.2)', () => {
	it('lit les deux fonctions et range les couloirs par position', async () => {
		const client = clientRpc({
			board_lanes: {
				data: [
					{ lane_id: 'b', name: 'Second', kind: 'manual', scope: 'track', position: 2, collapsed: true, is_imported: true, channel_count: 3, member_count: 1 },
					{ lane_id: 'a', name: 'Premier', kind: 'rule', scope: 'channel', position: '1', collapsed: false, is_imported: false, channel_count: 1, member_count: 4 },
				],
				error: null,
			},
			board_lane_assignment: { data: [{ placement_id: 'p1', lane_id: 'a' }, { placement_id: 'p2', lane_id: null }], error: null },
		})
		const etat = await lireCouloirs(client, 'ch-1')
		expect(etat.statut).toBe('pret')
		if (etat.statut !== 'pret') return
		expect(etat.donnees.couloirs.map((c) => [c.id, c.nom, c.nature, c.portee, c.position, c.replie, c.importe, c.nombreChannels])).toEqual([
			['a', 'Premier', 'rule', 'channel', 1, false, false, 1],
			['b', 'Second', 'manual', 'track', 2, true, true, 3],
		])
		expect(etat.donnees.affectation.get('p1')).toBe('a')
		expect(etat.donnees.affectation.get('p2')).toBeNull()
		expect(client.rpc).toHaveBeenCalledWith('board_lanes', { p_channel: 'ch-1' })
		expect(client.rpc).toHaveBeenCalledWith('board_lane_assignment', { p_channel: 'ch-1' })
	})

	it('un échec de l’une des deux lectures est un échec — jamais « aucun couloir »', async () => {
		const erreur = { message: 'boom', details: null, code: null }
		for (const nom of ['board_lanes', 'board_lane_assignment'] as const) {
			const etat = await lireCouloirs(clientRpc({ [nom]: { data: null, error: erreur, status: 503 } }), 'ch-1')
			expect(etat.statut).toBe('erreur')
		}
	})

	it('un refus 403 se classe « interdit », un refus 404 « inconnu », une panne sans statut « réseau »', async () => {
		const erreur = { message: 'x', details: null, code: null }
		const lu = async (statut: number | undefined) => {
			const etat = await lireCouloirs(clientRpc({ board_lanes: { data: null, error: erreur, status: statut } }), 'ch-1')
			return etat.statut === 'erreur' ? etat.erreur.nature : etat.statut
		}
		expect(await lu(403)).toBe('forbidden')
		expect(await lu(404)).toBe('unknown')
		expect(await lu(undefined)).toBe('network')
	})

	it('une exception du client est un échec', async () => {
		const etat = await lireCouloirs(clientRpc({ board_lanes: new Error('réseau coupé') }), 'ch-1')
		expect(etat.statut).toBe('erreur')
	})

	it('une nature ou une portée inconnue rend le contenu illisible : un échec, pas un couloir de plus', async () => {
		const ligne = { lane_id: 'a', name: 'X', kind: 'inconnue', scope: 'channel', position: 1, collapsed: false, is_imported: false, channel_count: 1, member_count: 0 }
		const etat = await lireCouloirs(clientRpc({ board_lanes: { data: [ligne], error: null } }), 'ch-1')
		expect(etat.statut).toBe('erreur')
	})
})

describe('repartirParCouloir (§6.1, §6.2)', () => {
	const modele = composerBoard({
		etapes: ETAPES,
		cards: [card('c1', 's1'), card('c2', 's2'), card('c3', 's1'), card('c4', 's1')],
		transitions: [],
		maintenant: MAINTENANT,
		modeSommeil: 'masquees',
	})
	const contenu = (affectation: readonly (readonly [string, string | null])[], couloirs = [lane({ id: 'l1', nom: 'Un' }), lane({ id: 'l2', nom: 'Deux', position: 2 })]): ContenuCouloirs => ({
		couloirs,
		affectation: new Map(affectation),
	})

	it('sans couloir, aucune bande : le board se rend comme avant', () => {
		expect(repartirParCouloir(modele, contenu([], []))).toEqual([])
	})

	it('chaque carte n’est que dans UNE bande ; les colonnes de la bande restent celles du board', () => {
		const bandes = repartirParCouloir(modele, contenu([['r-c1', 'l1'], ['r-c2', 'l1'], ['r-c3', 'l2']]))
		expect(bandes.map((b) => b.id)).toEqual([BANDE_HORS_COULOIR, 'l1', 'l2'])
		expect(bandes.map((b) => b.nombre)).toEqual([1, 2, 1])
		expect(bandes[0]?.couloir).toBeNull()
		for (const bande of bandes) expect(bande.colonnes.map((c) => c.etape.id)).toEqual(['s1', 's2'])
		const toutes = bandes.flatMap((b) => b.colonnes.flatMap((c) => c.cartes.map((carte) => carte.card.id)))
		expect(toutes.sort()).toEqual(['c1', 'c2', 'c3', 'c4'])
		expect(bandes[1]?.colonnes.map((c) => c.cartes.map((carte) => carte.card.id))).toEqual([['c1'], ['c2']])
	})

	it('le cumul n’est pas recalculé par bande ; « Hors couloir » disparaît quand aucune affaire n’y est', () => {
		const bandes = repartirParCouloir(modele, contenu([['r-c1', 'l1'], ['r-c2', 'l1'], ['r-c3', 'l2'], ['r-c4', 'l2']]))
		expect(bandes.map((b) => b.id)).toEqual(['l1', 'l2'])
		expect(bandes.every((b) => b.colonnes.every((c) => c.cumul === null))).toBe(true)
	})

	it('un couloir que la réponse cite sans que `board_lanes` le rende est ignoré : la carte est hors couloir', () => {
		const bandes = repartirParCouloir(modele, contenu([['r-c1', 'fantome'], ['r-c2', 'l1']]))
		expect(bandes.find((b) => b.id === BANDE_HORS_COULOIR)?.nombre).toBe(3)
	})

	it('les cartes en sommeil masquées ne comptent pas dans une bande, comme dans le board', () => {
		const dormant = composerBoard({
			etapes: ETAPES,
			cards: [card('c1', 's1'), card('c2', 's1', '2026-12-31T00:00:00.000Z')],
			transitions: [],
			maintenant: MAINTENANT,
			modeSommeil: 'masquees',
		})
		const bandes = repartirParCouloir(dormant, contenu([['r-c1', 'l1'], ['r-c2', 'l1']]))
		expect(bandes.find((b) => b.id === 'l1')?.nombre).toBe(1)
	})

	it('le rattachement d’une carte est le premier de ses `card_placements`', () => {
		const carte = modele.colonnes[0]?.cartes[0]
		expect(carte === undefined ? null : rattachementDeLaCarte(carte)).toBe('r-c1')
	})
})

describe('le repli de session (§6.4, CLAUDE.md §11 catégorie 2)', () => {
	it('inverse l’état partagé : un couloir replié se déplie, un déplié se replie', () => {
		const replie = lane({ id: 'l1', nom: 'R', replie: true })
		const ouvert = lane({ id: 'l2', nom: 'O', replie: false })
		const inverses = new Set(['l1', 'l2'])
		expect(estReplie(replie, new Set())).toBe(true)
		expect(estReplie(replie, inverses)).toBe(false)
		expect(estReplie(ouvert, new Set())).toBe(false)
		expect(estReplie(ouvert, inverses)).toBe(true)
	})

	it('s’écrit par channel dans `sessionStorage`, et s’efface quand il n’y a plus rien', () => {
		ecrireInversions('ch-1', new Set(['a', 'b']))
		expect([...lireInversions('ch-1')].sort()).toEqual(['a', 'b'])
		expect(lireInversions('ch-2').size).toBe(0)
		ecrireInversions('ch-1', new Set())
		expect(sessionStorage.getItem('p2enjoy-crm.couloirs.ch-1')).toBeNull()
	})

	it('une valeur illisible ou d’une autre forme ne casse jamais le board : elle est ignorée', () => {
		sessionStorage.setItem('p2enjoy-crm.couloirs.ch-1', '{pas du json')
		expect(lireInversions('ch-1').size).toBe(0)
		sessionStorage.setItem('p2enjoy-crm.couloirs.ch-1', '{"a": 1}')
		expect(lireInversions('ch-1').size).toBe(0)
		sessionStorage.setItem('p2enjoy-crm.couloirs.ch-1', '["a", 3, null, "b"]')
		expect([...lireInversions('ch-1')]).toEqual(['a', 'b'])
	})
})
