// @verifies CRM-166 (docs/BACKLOG.md) — tranche T2 : la lib de l'assistant de l'inbox — les lots de 5, le flux NDJSON d'un lot, l'« assistant occupé »
//           relancé 6 fois de 5 s en 5 s puis en échec, l'annulation, les refus rendus avant le flux, chaque action vers le geste de la page, l'état
//           d'un fil, accepter un fil (confirmation, déclin, refus de la base), « Tout accepter » qui laisse les actions à confirmation
// @verifies docs/SPEC-ia.md §17.2, §17.4, §17.6, §17.8 ; docs/SPEC-mail-subsystem.md §36.2 à §36.4 ; docs/JOURNAL.md décisions 994 et 997

import { describe, expect, it, vi } from 'vitest'
import type { AccesAssistant } from './assistant-ia'
import {
	accepterFil,
	actionGroupeeDe,
	actionsDeToutAccepter,
	appelDeLAction,
	ATTENTE_OCCUPE_MS,
	decouperEnLots,
	demanderLot,
	etatDeFil,
	ligneProposee,
	LOT_FILS,
	refuserLeFil,
	RELANCES_OCCUPE,
	toutAccepter,
	type ActionDuPlan,
	type Executeur,
	type PlanDeFil,
} from './assistant-inbox'

const action = (nom: ActionDuPlan['action'], cible: ActionDuPlan['target'] = null, confirmation = false): ActionDuPlan => ({ action: nom, target: cible, reason: 'motif', confirmation })
const plan = (n: number, actions: ActionDuPlan[]): PlanDeFil => ({ workspace_id: 'espace', thread_key: `fil-${n}`, subject: `Objet ${n}`, sender: `e${n}@x.test`, actions })

describe('les lots', () => {
	it('5 fils au plus par lot, dans l’ordre', () => {
		const fils = Array.from({ length: 12 }, (_, n) => n)
		expect(decouperEnLots(fils).map((lot) => lot.length)).toEqual([5, 5, 2])
		expect(decouperEnLots(fils)[0]).toEqual([0, 1, 2, 3, 4])
		expect(LOT_FILS).toBe(5)
		expect(decouperEnLots([])).toEqual([])
	})
})

function flux(lignes: unknown[]): Response {
	return new Response(lignes.map((l) => JSON.stringify(l)).join('\n') + '\n', { status: 202, headers: { 'content-type': 'application/x-ndjson' } })
}
const acces = (requete: AccesAssistant['requete']): AccesAssistant => ({ url: 'https://api.test/', cleAnonyme: 'cle-anonyme', jeton: () => 'jeton', requete })
const options = { portee: { workspace_id: 'espace', threads: [] }, demande: 'Marque lu', attendre: async () => undefined }

describe('demanderLot — la fonction ai', () => {
	it('envoie la portée et la demande avec le jeton, lit le flux jusqu’au plan', async () => {
		const requete = vi.fn(async () => flux([{ accepted: true, threads: 1 }, { waiting: true }, { outcome: 'plan', plans: [plan(1, [action('mark_read')])], rejected: 2, skipped: 1 }]))
		const resultat = await demanderLot(acces(requete), options)
		expect(resultat).toMatchObject({ statut: 'plan', rejetees: 2, ecartes: 1 })
		const [url, init] = requete.mock.calls[0] as unknown as [string, RequestInit]
		expect(url).toBe('https://api.test/functions/v1/ai/inbox/plan')
		expect(init.method).toBe('POST')
		expect((init.headers as Record<string, string>).authorization).toBe('Bearer jeton')
		expect(JSON.parse(init.body as string)).toEqual({ scope: options.portee, request: 'Marque lu' })
	})

	it('l’échec d’un lot est nommé ; un flux fermé sans issue est « flux coupé »', async () => {
		expect(await demanderLot(acces(async () => flux([{ accepted: true }, { outcome: 'failure', failure: 'timeout' }])), options)).toEqual({ statut: 'echec', echec: 'timeout' })
		expect(await demanderLot(acces(async () => flux([{ accepted: true }])), options)).toEqual({ statut: 'echec', echec: 'flux_coupe' })
	})

	it('les refus rendus avant le flux : session, refus, demande, indisponible (avec sa raison), lecture, réseau', async () => {
		const rend = (statut: number, corps: unknown = {}) => acces(async () => new Response(JSON.stringify(corps), { status: statut }))
		expect(await demanderLot(rend(401), options)).toEqual({ statut: 'echec', echec: 'session' })
		expect(await demanderLot(rend(403, { error: 'forbidden' }), options)).toEqual({ statut: 'echec', echec: 'refuse' })
		expect(await demanderLot(rend(400, { error: 'invalid_request' }), options)).toEqual({ statut: 'echec', echec: 'invalid_request' })
		expect(await demanderLot(rend(503, { error: 'assistant_unavailable', reason: 'key_missing' }), options)).toEqual({ statut: 'echec', echec: 'indisponible', raison: 'key_missing' })
		expect(await demanderLot(rend(503, { error: 'read_failed' }), options)).toEqual({ statut: 'echec', echec: 'read_failed' })
		expect(await demanderLot(acces(async () => Promise.reject(new TypeError('hors ligne'))), options)).toEqual({ statut: 'echec', echec: 'reseau' })
	})

	it('« assistant occupé » : un 502 avant le flux est relancé, avec la mention, de 5 s en 5 s ; la relance réussie rend le plan', async () => {
		const reponses = [new Response('{}', { status: 502 }), new Response('', { status: 503 }), flux([{ outcome: 'plan', plans: [], rejected: 0, skipped: 0 }])]
		const attentes: number[] = []
		const occupe: number[] = []
		const resultat = await demanderLot(acces(async () => reponses.shift()!), {
			...options,
			attendre: async (ms) => void attentes.push(ms),
			surOccupe: (essai) => void occupe.push(essai),
		})
		expect(resultat).toMatchObject({ statut: 'plan' })
		expect(attentes).toEqual([ATTENTE_OCCUPE_MS, ATTENTE_OCCUPE_MS])
		expect(occupe).toEqual([1, 2])
	})

	it('au-delà de 6 relances le lot est en échec « occupé » ; un 503 de la fonction n’est pas une attente', async () => {
		const requete = vi.fn(async () => new Response('{}', { status: 502 }))
		const resultat = await demanderLot(acces(requete), options)
		expect(resultat).toEqual({ statut: 'echec', echec: 'occupe' })
		expect(requete).toHaveBeenCalledTimes(RELANCES_OCCUPE + 1)
		const indisponible = vi.fn(async () => new Response(JSON.stringify({ error: 'read_failed' }), { status: 503 }))
		await demanderLot(acces(indisponible), options)
		expect(indisponible).toHaveBeenCalledTimes(1)
	})

	it('annuler coupe la requête et rend « annulé », sans relance', async () => {
		const controleur = new AbortController()
		const requete = vi.fn(async (_url: string, init?: RequestInit) => {
			controleur.abort()
			if (init?.signal?.aborted) throw new DOMException('annulé', 'AbortError')
			return flux([])
		})
		expect(await demanderLot(acces(requete), { ...options, signal: controleur.signal })).toEqual({ statut: 'annule' })
		expect(requete).toHaveBeenCalledTimes(1)
		const dejaAnnule = new AbortController()
		dejaAnnule.abort()
		expect(await demanderLot(acces(requete), { ...options, signal: dejaAnnule.signal })).toEqual({ statut: 'annule' })
	})
})

describe('chaque action est le geste de la page (§36.3)', () => {
	const maintenant = new Date('2026-11-25T08:00:00Z')
	const cible = (kind: 'label' | 'card' | 'member' | 'duration', id: string) => ({ kind, id, label: id })
	it('vers `inbox_bulk_apply` : le même p_action et le même p_argument que les actions groupées', () => {
		expect(appelDeLAction(action('set_label', cible('label', 'p-id')))).toEqual({ p_action: 'set_label', p_argument: { label_id: 'p-id', applied: true } })
		expect(appelDeLAction(action('remove_label', cible('label', 'p-id')))).toEqual({ p_action: 'set_label', p_argument: { label_id: 'p-id', applied: false } })
		expect(appelDeLAction(action('file_to_card', cible('card', 'a-id')))).toEqual({ p_action: 'classify', p_argument: { card_id: 'a-id' } })
		expect(appelDeLAction(action('unfile_from_card'))).toEqual({ p_action: 'unclassify', p_argument: {} })
		expect(appelDeLAction(action('mark_read'))).toEqual({ p_action: 'mark_read', p_argument: {} })
		expect(appelDeLAction(action('mark_unread'))).toEqual({ p_action: 'mark_unread', p_argument: {} })
		expect(appelDeLAction(action('delete_here'))).toEqual({ p_action: 'delete', p_argument: { also_mailbox: false } })
		expect(appelDeLAction(action('delete_everywhere', null, true))).toEqual({ p_action: 'delete', p_argument: { also_mailbox: true } })
		expect(appelDeLAction(action('forward_to_member', cible('member', 'u-id')))).toEqual({ p_action: 'transfer', p_argument: { recipient_id: 'u-id' } })
	})

	it('le sommeil reçoit l’échéance usuelle de la page, calculée par l’écran ; bloquer l’expéditeur n’est pas une action groupée', () => {
		expect(appelDeLAction(action('snooze', cible('duration', 'tomorrow')), maintenant)).toEqual({ p_action: 'snooze', p_argument: { until: '2026-11-26T08:00:00.000Z' } })
		expect(appelDeLAction(action('snooze', cible('duration', 'next_week')), maintenant)).toEqual({ p_action: 'snooze', p_argument: { until: '2026-12-02T08:00:00.000Z' } })
		expect(appelDeLAction(action('snooze', cible('duration', 'next_month')), maintenant)).toEqual({ p_action: 'snooze', p_argument: { until: '2026-12-25T08:00:00.000Z' } })
		expect(actionGroupeeDe(action('block_sender', null, true))).toBeNull()
		expect(actionGroupeeDe(action('snooze', cible('duration', 'jamais')))).toBeNull()
		expect(actionGroupeeDe(action('file_to_card'))).toBeNull() // sans cible : rien à appeler
	})
})

function executeur(options: { refus?: Record<string, string>; confirme?: boolean } = {}) {
	const appels: string[] = []
	const confirmations: string[] = []
	const e: Executeur = {
		appliquer: async (a, p) => {
			appels.push(`${p.thread_key}:${a.action}`)
			const code = options.refus?.[`${p.thread_key}:${a.action}`]
			return code === undefined ? { statut: 'fait' } : { statut: 'refuse', code }
		},
		confirmer: async (a, p) => (confirmations.push(`${p.thread_key}:${a.action}`), options.confirme ?? true),
	}
	return { e, appels, confirmations }
}

describe('l’état d’un fil et son acceptation (§36.2, §36.3)', () => {
	const trois = plan(1, [action('mark_read'), action('set_label', { kind: 'label', id: 'p', label: 'P' }), action('delete_everywhere', null, true)])

	it('un fil proposé devient appliqué : toutes ses actions, dans l’ordre du plan, chaque confirmation demandée une fois', async () => {
		const { e, appels, confirmations } = executeur()
		const apres = await accepterFil(ligneProposee(trois), e)
		expect(appels).toEqual(['fil-1:mark_read', 'fil-1:set_label', 'fil-1:delete_everywhere'])
		expect(confirmations).toEqual(['fil-1:delete_everywhere'])
		expect(etatDeFil(apres)).toBe('applique')
	})

	it('décliner une confirmation n’annule pas le fil : l’action est déclinée, les autres sont faites, le fil est partiel', async () => {
		const { e, appels } = executeur({ confirme: false })
		const apres = await accepterFil(ligneProposee(trois), e)
		expect(appels).toEqual(['fil-1:mark_read', 'fil-1:set_label'])
		expect(apres.etats).toEqual(['faite', 'faite', 'declinee'])
		expect(etatDeFil(apres)).toBe('partiel')
	})

	it('un refus de la base est dit sur l’action, n’arrête pas le fil, et se réessaie', async () => {
		const { e } = executeur({ refus: { 'fil-1:set_label': 'forbidden' } })
		const apres = await accepterFil(ligneProposee(trois), e)
		expect(apres.etats).toEqual(['faite', 'refusee', 'faite'])
		expect(apres.refus).toEqual({ 1: 'forbidden' })
		expect(etatDeFil(apres)).toBe('partiel')
		// Réessayé : seules les actions non faites repartent, et le refus levé s'efface.
		const second = executeur()
		const reessaye = await accepterFil(apres, second.e)
		expect(second.appels).toEqual(['fil-1:set_label'])
		expect(etatDeFil(reessaye)).toBe('applique')
		expect(reessaye.refus).toEqual({})
		// Tout refusé : « en échec ».
		const tout = await accepterFil(ligneProposee(plan(2, [action('mark_read')])), executeur({ refus: { 'fil-2:mark_read': 'forbidden' } }).e)
		expect(etatDeFil(tout)).toBe('echec')
	})

	it('refuser un fil le rend sans suite ; un fil appliqué ou refusé ne se rejoue pas', async () => {
		const refuse = refuserLeFil(ligneProposee(trois))
		expect(etatDeFil(refuse)).toBe('refuse')
		const { e, appels } = executeur()
		const applique = await accepterFil(ligneProposee(plan(3, [action('mark_read')])), e)
		expect(refuserLeFil(applique)).toBe(applique)
		await toutAccepter([refuse, applique], e)
		expect(appels).toEqual(['fil-3:mark_read']) // seul l'appel de l'acceptation ci-dessus : rien de plus
	})
})

describe('« Tout accepter » (§36.4)', () => {
	const lignes = [
		ligneProposee(plan(1, [action('mark_read'), action('delete_everywhere', null, true)])),
		ligneProposee(plan(2, [action('snooze', { kind: 'duration', id: 'tomorrow', label: 'tomorrow' })])),
		ligneProposee(plan(3, [action('block_sender', null, true)])),
	]

	it('compte ce qu’il applique et ce qui reste à valider une à une', () => {
		expect(actionsDeToutAccepter(lignes)).toEqual({ actions: 2, fils: 2, aConfirmer: 2 })
	})

	it('n’applique que les actions sans confirmation ; celles qui en demandent restent proposées, sans qu’aucune confirmation soit posée', async () => {
		const { e, appels, confirmations } = executeur()
		const progression: number[] = []
		const apres = await toutAccepter(lignes, e, (rang) => void progression.push(rang))
		expect(appels).toEqual(['fil-1:mark_read', 'fil-2:snooze'])
		expect(confirmations).toEqual([])
		expect(apres[0]!.etats).toEqual(['faite', 'proposee'])
		expect(etatDeFil(apres[0]!)).toBe('partiel')
		expect(etatDeFil(apres[1]!)).toBe('applique')
		expect(apres[2]!.etats).toEqual(['proposee'])
		expect(etatDeFil(apres[2]!)).toBe('propose')
		expect(progression).toEqual([0, 1, 2])
	})

	it('un fil refusé par la base n’arrête pas les suivants', async () => {
		const { e, appels } = executeur({ refus: { 'fil-1:mark_read': 'forbidden' } })
		const apres = await toutAccepter(lignes, e)
		expect(appels).toEqual(['fil-1:mark_read', 'fil-2:snooze'])
		expect(etatDeFil(apres[0]!)).toBe('echec')
		expect(etatDeFil(apres[1]!)).toBe('applique')
	})

	it('l’action à confirmation restée proposée s’accepte ensuite, fil par fil, avec sa confirmation', async () => {
		const { e } = executeur()
		const apres = await toutAccepter(lignes, e)
		const suite = executeur()
		const final = await accepterFil(apres[0]!, suite.e)
		expect(suite.confirmations).toEqual(['fil-1:delete_everywhere'])
		expect(suite.appels).toEqual(['fil-1:delete_everywhere'])
		expect(etatDeFil(final)).toBe('applique')
	})
})
