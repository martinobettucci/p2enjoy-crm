// @verifies CRM-130 (docs/BACKLOG.md) — tranche T1 : les couloirs du board, hors interface, avec les vrais jetons
// @verifies docs/SPEC-couloirs.md §5.2 et §5.4 (les fonctions rendues par PostgREST, leurs refus), §8 (qui lit, qui écrit) ;
//           CLAUDE.md §10 (aucun contrôle d'interface ne suffit : refus par requête directe) ; docs/JOURNAL.md décisions 1009, 1028
//
// Les couloirs de la preuve portent le préfixe `ZZ 130` et sont retirés à la fin, par la clé de service (leurs liens et leurs
// affectations partent avec eux).

import { expect, test } from '@playwright/test'
import { URL_API, enTetesAnonymes, enTetesAuthentifies, enTetesService, jetonDe } from './jetons'

const ESPACE = '5eed0000-0000-4000-8000-000000000001'
const GRANDS_COMPTES = '5eed0000-0000-4000-8000-000000000032'
const REFONTE = '5eed0000-0000-4000-8000-000000000034'
const TRACK_CONSEIL = '5eed0000-0000-4000-8000-000000000021'
const PREFIXE = 'ZZ 130'

const json = (jeton: string) => ({ ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' })
const rpc = (nom: string) => `${URL_API}/rest/v1/rpc/${nom}`
const table = (nom: string) => `${URL_API}/rest/v1/${nom}`

test.describe('les couloirs du board — hors interface (docs/SPEC-couloirs.md §5)', () => {
	test.afterEach(async ({ request }) => {
		await request.delete(`${table('lanes')}?name=like.${encodeURIComponent(`${PREFIXE}*`)}`, { headers: enTetesService() })
	})

	test('aucune écriture directe sur les trois tables, quel que soit le rôle : tout passe par les fonctions', async ({ request }) => {
		const camille = await jetonDe('admin@p2enjoy.test')
		for (const [nom, cle] of [['lanes', 'id'], ['channel_lanes', 'lane_id'], ['lane_members', 'lane_id']] as const) {
			const pose = await request.post(table(nom), { headers: json(camille), data: {} })
			expect(pose.status(), `POST ${nom}`).toBe(403)
			const change = await request.patch(`${table(nom)}?${cle}=not.is.null`, { headers: json(camille), data: { workspace_id: ESPACE } })
			expect(change.status(), `PATCH ${nom}`).toBe(403)
			const retire = await request.delete(`${table(nom)}?${cle}=not.is.null`, { headers: json(camille) })
			expect(retire.status(), `DELETE ${nom}`).toBe(403)
		}
	})

	test('l’anonyme n’exécute ni ne lit rien', async ({ request }) => {
		const refus = await request.post(rpc('lane_create'), {
			headers: { ...enTetesAnonymes(), 'Content-Type': 'application/json' },
			data: { p_scope: 'channel', p_target: GRANDS_COMPTES, p_kind: 'manual', p_name: `${PREFIXE} anonyme` },
		})
		expect([401, 403]).toContain(refus.status())
		const lecture = await request.get(`${table('lanes')}?select=id`, { headers: enTetesAnonymes() })
		expect([401, 403]).toContain(lecture.status())
	})

	test('qui crée quoi : l’administratrice partout, le business developer sur ses channels, la lectrice nulle part', async ({ request }) => {
		const camille = await jetonDe('admin@p2enjoy.test')
		const driss = await jetonDe('bizdev@p2enjoy.test')
		const farida = await jetonDe('viewer@p2enjoy.test')
		const creer = (jeton: string, data: Record<string, unknown>) => request.post(rpc('lane_create'), { headers: json(jeton), data })

		const general = await creer(camille, { p_scope: 'workspace', p_target: ESPACE, p_kind: 'rule', p_name: `${PREFIXE} espace`, p_rule: { search: 'contrat' } })
		expect(general.status(), await general.text()).toBe(200)
		const track = await creer(camille, { p_scope: 'track', p_target: TRACK_CONSEIL, p_kind: 'rule', p_name: `${PREFIXE} track`, p_rule: { search: 'contrat' } })
		expect(track.status(), await track.text()).toBe(200)

		// Le business developer écrit « Grands comptes » : un couloir de ce channel, oui ; un couloir général, non.
		const sien = await creer(driss, { p_scope: 'channel', p_target: GRANDS_COMPTES, p_kind: 'manual', p_name: `${PREFIXE} de Driss` })
		expect(sien.status(), await sien.text()).toBe(200)
		for (const [portee, cible] of [['track', TRACK_CONSEIL], ['workspace', ESPACE]] as const) {
			const refus = await creer(driss, { p_scope: portee, p_target: cible, p_kind: 'manual', p_name: `${PREFIXE} général de Driss` })
			expect(refus.status(), `portée ${portee}`).toBe(403)
			expect(((await refus.json()) as { code: string }).code).toBe('42501')
		}

		// La lectrice lit « Refonte » sans l'écrire : refus de droit. « Grands comptes », qu'elle ne lit pas : le channel n'existe pas pour elle.
		const lectrice = await creer(farida, { p_scope: 'channel', p_target: REFONTE, p_kind: 'manual', p_name: `${PREFIXE} de Farida` })
		expect(lectrice.status()).toBe(403)
		const inconnu = await creer(farida, { p_scope: 'channel', p_target: GRANDS_COMPTES, p_kind: 'manual', p_name: `${PREFIXE} de Farida` })
		expect(inconnu.status()).toBe(404)
		const lecture = await request.get(`${table('lanes')}?select=name&name=like.${encodeURIComponent(`${PREFIXE}*`)}`, { headers: enTetesAuthentifies(farida) })
		const noms = ((await lecture.json()) as { name: string }[]).map((l) => l.name)
		expect(noms, 'la lectrice lit les couloirs de l’espace et du track qu’elle lit, jamais ceux de « Grands comptes »').not.toContain(`${PREFIXE} de Driss`)
		expect(noms).toContain(`${PREFIXE} espace`)
	})

	test('de la création à l’affichage : la règle, son aperçu, l’appartenance rendue par la base', async ({ request }) => {
		const camille = await jetonDe('admin@p2enjoy.test')
		const affaires = await request.get(`${table('card_placements')}?channel_id=eq.${GRANDS_COMPTES}&archived_at=is.null&cards.deleted_at=is.null&select=id,current_step_id,cards!inner(id)`, {
			headers: enTetesAuthentifies(camille),
		})
		const placements = (await affaires.json()) as { id: string; current_step_id: string }[]
		expect(placements.length).toBeGreaterThan(1)
		const etape = placements[0]!.current_step_id
		const attendus = placements.filter((p) => p.current_step_id === etape).length

		const apercu = await request.post(rpc('lane_rule_preview'), { headers: json(camille), data: { p_channel: GRANDS_COMPTES, p_rule: { step_id: etape } } })
		expect(apercu.status(), await apercu.text()).toBe(200)
		expect(await apercu.json()).toBe(attendus)
		const vide = await request.post(rpc('lane_rule_preview'), { headers: json(camille), data: { p_channel: GRANDS_COMPTES, p_rule: {} } })
		expect(vide.status()).toBe(400)
		expect(((await vide.json()) as { message: string }).message).toBe('invalid_rule')

		const cree = await request.post(rpc('lane_create'), {
			headers: json(camille),
			data: { p_scope: 'channel', p_target: GRANDS_COMPTES, p_kind: 'rule', p_name: `${PREFIXE} meme etape`, p_rule: { step_id: etape } },
		})
		const idCouloir = (await cree.json()) as string
		const doublon = await request.post(rpc('lane_create'), {
			headers: json(camille),
			data: { p_scope: 'channel', p_target: GRANDS_COMPTES, p_kind: 'rule', p_name: `  ${PREFIXE.toLowerCase()} MEME ETAPE `, p_rule: { search: 'x' } },
		})
		expect([400, 409], 'un nom déjà pris est refusé en base').toContain(doublon.status())

		const couloirs = await request.post(rpc('board_lanes'), { headers: json(camille), data: { p_channel: GRANDS_COMPTES } })
		const lanes = (await couloirs.json()) as { lane_id: string; member_count: number; kind: string; is_imported: boolean }[]
		const lui = lanes.find((l) => l.lane_id === idCouloir)
		expect(lui).toMatchObject({ kind: 'rule', is_imported: false, member_count: attendus })

		const affectation = await request.post(rpc('board_lane_assignment'), { headers: json(camille), data: { p_channel: GRANDS_COMPTES } })
		const lignes = (await affectation.json()) as { placement_id: string; lane_id: string | null }[]
		expect(lignes.filter((l) => l.lane_id === idCouloir)).toHaveLength(attendus)
		expect(lignes.length, 'chaque rattachement actif du channel figure une fois').toBe(placements.length)
	})

	test('l’exclusivité et le retrait d’un couloir général : par les fonctions, rendus tels par PostgREST', async ({ request }) => {
		const camille = await jetonDe('admin@p2enjoy.test')
		const affaires = await request.get(`${table('card_placements')}?channel_id=eq.${GRANDS_COMPTES}&archived_at=is.null&select=id&limit=1`, {
			headers: enTetesAuthentifies(camille),
		})
		const [placement] = (await affaires.json()) as { id: string }[]
		const creer = async (nom: string) =>
			(await (await request.post(rpc('lane_create'), {
				headers: json(camille),
				data: { p_scope: 'channel', p_target: GRANDS_COMPTES, p_kind: 'manual', p_name: `${PREFIXE} ${nom}` },
			})).json()) as string
		const a = await creer('A')
		const b = await creer('B')
		for (const lane of [a, b]) {
			const pose = await request.post(rpc('lane_place'), { headers: json(camille), data: { p_lane: lane, p_placements: [placement!.id] } })
			expect(pose.status(), await pose.text()).toBe(200)
		}
		const membres = await request.get(`${table('lane_members')}?placement_id=eq.${placement!.id}&select=lane_id`, { headers: enTetesAuthentifies(camille) })
		expect(((await membres.json()) as { lane_id: string }[]).map((m) => m.lane_id), 'l’affaire n’est que dans le dernier couloir manuel').toEqual([b])

		const retrait = await request.post(rpc('lane_unlink'), { headers: json(camille), data: { p_channel: GRANDS_COMPTES, p_lane: a } })
		expect(retrait.status()).toBe(400)
		expect(((await retrait.json()) as { message: string }).message).toBe('lane_is_channel_scoped')
	})
})
