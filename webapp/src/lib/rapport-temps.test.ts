// @verifies CRM-098 (docs/BACKLOG.md) — tranche T3 : le rapport mensuel et la série « Personnel », sans rendu
// @verifies docs/SPEC-temps.md §4 (« non valorisé », jamais zéro ; devises séparées), §6.2 (lignes par personne × cible
//           × devise), §7.3 (une section par personne, une ligne par cible dans l'ordre du chemin), §7.5 (par channel)
// @verifies CRM-111 (docs/BACKLOG.md) — tranche T4.1 : une saisie partagée paraît sous chaque channel et un total ne la
//           compte qu'une fois ; docs/SPEC-rattachements.md §6 ; décision 814
// @verifies CRM-161 (docs/BACKLOG.md) — tranche T3.c : chaque cible du rapport porte l'espace de ses saisies
//           (docs/SPEC-espace-courant.md §16.8.2, §16.8.3). La fabrique ci-dessous pose l'espace « w1 » par défaut.

import { describe, expect, it } from 'vitest'
import { bornesDuMois, composerRapport, cumuler, idsANommer, parChannel, uneFoisChacune, type LigneValorisee } from './rapport-temps'

const l = (partiel: Partial<LigneValorisee>): LigneValorisee => ({
	profile_id: 'p1',
	track_id: 't1',
	channel_id: null,
	card_id: null,
	minutes: 105,
	amount: 120,
	currency: 'EUR',
	shared: false,
	workspace_id: 'w1',
	...partiel,
})

const NOMS: Record<string, string> = { t1: 'Studio web', t2: 'Conseil & IA', c1: 'Refonte de site', c2: 'Maintenance', a1: 'Audit', a2: 'Portail' }
const nom = (_genre: string, id: string) => NOMS[id] ?? id

describe('les bornes d’un mois', () => {
	it('du premier au dernier jour, années bissextiles comprises', () => {
		expect(bornesDuMois('2026-10')).toEqual({ debut: '2026-10-01', fin: '2026-10-31' })
		expect(bornesDuMois('2028-02')).toEqual({ debut: '2028-02-01', fin: '2028-02-29' })
		expect(bornesDuMois('2026-02')).toEqual({ debut: '2026-02-01', fin: '2026-02-28' })
	})
})

describe('cumuler', () => {
	it('additionne le temps, et les montants devise par devise', () => {
		expect(cumuler([l({}), l({ amount: 60.5 }), l({ amount: 200, currency: 'CHF' })])).toEqual({
			minutes: 315,
			montants: { EUR: 180.5, CHF: 200 },
			minutesNonValorisees: 0,
		})
	})
	it('une part sans version compte en temps, jamais en zéro euro', () => {
		expect(cumuler([l({ amount: null, currency: null, minutes: 60 }), l({})])).toEqual({
			minutes: 165,
			montants: { EUR: 120 },
			minutesNonValorisees: 60,
		})
	})
	it('les centimes ne dérivent pas', () => {
		expect(cumuler([l({ amount: 0.1 }), l({ amount: 0.2 })]).montants).toEqual({ EUR: 0.3 })
	})
})

describe('composer le rapport', () => {
	it('une section par personne ; dans chacune, les cibles dans l’ordre du chemin, les parts d’une cible réunies', () => {
		const rapport = composerRapport(
			[
				l({ track_id: 't1', channel_id: 'c1', card_id: 'a2', minutes: 210, amount: 240 }),
				l({ track_id: 't1', channel_id: 'c1', card_id: 'a2', minutes: 60, amount: null, currency: null }),
				l({ track_id: 't1' }),
				l({ track_id: 't2', channel_id: 'c2' }),
				l({ track_id: 't1', channel_id: 'c1', card_id: 'a1' }),
				l({ profile_id: 'p2', track_id: 't1', amount: null, currency: null }),
			],
			nom,
		)
		expect(rapport.map((s) => s.profil)).toEqual(['p1', 'p2'])
		const p1 = rapport[0]!
		expect(p1.lignes.map((x) => `${x.niveau}:${x.cle}`)).toEqual([
			'1:t2/c2/-', // « Conseil & IA » se range avant « Studio web »
			'0:t1/-/-',
			'2:t1/c1/a1',
			'2:t1/c1/a2',
		])
		expect(p1.lignes.find((x) => x.card_id === 'a2')?.cumul).toEqual({ minutes: 270, montants: { EUR: 240 }, minutesNonValorisees: 60 })
		expect(p1.total.minutes).toBe(105 + 270 + 105 + 105)
		expect(rapport[1]!.total).toEqual({ minutes: 105, montants: {}, minutesNonValorisees: 105 })
	})
})

describe('une saisie partagée entre plusieurs channels (CRM-111)', () => {
	// L'affaire a1 est rattachée à c1 (track t1) et à c2 (track t2) : la base rend sa saisie sous chacun, `shared` vrai.
	const partagees = [
		l({ track_id: 't1', channel_id: 'c1', card_id: 'a1', shared: true }),
		l({ track_id: 't2', channel_id: 'c2', card_id: 'a1', shared: true }),
		l({ track_id: 't1', channel_id: 'c1', card_id: 'a1', amount: null, currency: null, minutes: 30, shared: true }),
		l({ track_id: 't2', channel_id: 'c2', card_id: 'a1', amount: null, currency: null, minutes: 30, shared: true }),
	]

	it('uneFoisChacune garde une ligne par personne, affaire et devise, et rien d’autre n’est retiré', () => {
		const autres = [l({ track_id: 't1', channel_id: 'c1', card_id: 'a2' }), l({ track_id: 't1', channel_id: 'c1', card_id: 'a2' })]
		expect(uneFoisChacune([...partagees, ...autres])).toEqual([partagees[0], partagees[2], ...autres])
		const deux = [l({ card_id: 'a1', shared: true }), l({ profile_id: 'p2', card_id: 'a1', shared: true })]
		expect(uneFoisChacune(deux)).toEqual(deux)
		expect(uneFoisChacune([])).toEqual([])
	})

	it('le rapport la montre sous chaque cible, et son total ne la compte qu’une fois', () => {
		const [p1] = composerRapport(partagees, nom)
		expect(p1!.lignes.map((x) => x.cle)).toEqual(['t2/c2/a1', 't1/c1/a1'])
		for (const ligne of p1!.lignes) expect(ligne.cumul).toEqual({ minutes: 135, montants: { EUR: 120 }, minutesNonValorisees: 30 })
		expect(p1!.total).toEqual({ minutes: 135, montants: { EUR: 120 }, minutesNonValorisees: 30 })
	})

	it('la série du track la compte sous chaque channel ; le total, une fois', () => {
		const duTrack = [l({ channel_id: 'c1', card_id: 'a1', shared: true }), l({ channel_id: 'c3', card_id: 'a1', shared: true })]
		expect(parChannel(duTrack).map((s) => s.cumul.minutes)).toEqual([105, 105])
		expect(cumuler(uneFoisChacune(duTrack)).minutes).toBe(105)
	})
})

describe('la série « Personnel » d’un track', () => {
	it('le temps saisi sur le track lui-même d’abord, puis un cumul par channel, ses affaires comprises', () => {
		const series = parChannel([
			l({ channel_id: 'c1', card_id: 'a1' }),
			l({ channel_id: 'c1' }),
			l({}),
			l({ channel_id: 'c2', amount: null, currency: null }),
		])
		expect(series).toEqual([
			{ channel_id: null, cumul: { minutes: 105, montants: { EUR: 120 }, minutesNonValorisees: 0 } },
			{ channel_id: 'c1', cumul: { minutes: 210, montants: { EUR: 240 }, minutesNonValorisees: 0 } },
			{ channel_id: 'c2', cumul: { minutes: 105, montants: {}, minutesNonValorisees: 105 } },
		])
	})
})

describe('les identifiants à nommer', () => {
	it('uniques, par sorte, sans les vides', () => {
		expect(idsANommer([l({ channel_id: 'c1' }), l({ channel_id: 'c1', card_id: 'a1', profile_id: 'p2' })])).toEqual({
			tracks: ['t1'],
			channels: ['c1'],
			cards: ['a1'],
			profils: ['p1', 'p2'],
		})
	})
})

describe('l’espace de chaque cible (`CRM-161` T3.c)', () => {
	it('une cible porte l’espace de ses saisies ; deux tracks homonymes de deux espaces restent deux lignes', () => {
		const [section] = composerRapport(
			[l({ track_id: 't1', workspace_id: 'w1' }), l({ track_id: 't3', workspace_id: 'w2' }), l({ track_id: 't1', amount: null, currency: null, workspace_id: 'w1' })],
			(_genre, id) => (id === 't3' ? 'Studio web' : (NOMS[id] ?? id)),
		)
		expect(section?.lignes.map((ligne) => [ligne.track_id, ligne.workspace_id])).toEqual([
			['t1', 'w1'],
			['t3', 'w2'],
		])
	})
})

