// @verifies CRM-130 (docs/BACKLOG.md) — tranche T2 : le board d'un channel lit et rend ses couloirs, dans l'application réelle
// @verifies docs/SPEC-couloirs.md §6 (la bande, « Hors couloir », les états), §6.3 (replier : partagé pour qui écrit, de session pour qui lit),
//           §6.4 (la lecture avec le board, l'échec qui ne prive pas du board) ; docs/DESIGN_SYSTEM.md §5.118, §7 (paliers), §8 (clavier, annonces)
// @verifies CLAUDE.md §10 (le droit de replier est celui de la base : la lectrice n'écrit rien), §11 (`sessionStorage`), §16 (vérification visuelle)
//
// Les couloirs de la preuve sont créés par les FONCTIONS de la base, comme l'application les emploie, sur « Maintenance » — que la lectrice lit sans
// l'écrire —, et retirés à la fin (préfixe `ZZ 130`). Une seule substitution, nommée : la lecture des couloirs est mise en échec par le réseau
// (§6.3), jamais un état interne de l'application (docs/DESIGN_SYSTEM.md §12.5).

import { autoriserErreursConsole, connecterAvecLeLabs, ERREUR_RESSOURCE_HTTP, expect, test, type Page } from './fixtures'
import { PALIERS, capturer } from './captures'
import { URL_API, enTetesAuthentifies, enTetesService, jetonDe } from '../api/jetons'

const UNITE = 'CRM-130'
const MAINTENANCE = '5eed0000-0000-4000-8000-000000000035'
const ADRESSE = '/p2enjoy/tracks/studio-web/maintenance'
const PREFIXE = 'ZZ 130'

type Rattachement = { id: string; current_step_id: string; snoozed_until: string | null }

const json = (jeton: string) => ({ ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' })
const rpc = (nom: string) => `${URL_API}/rest/v1/rpc/${nom}`

/** Deux couloirs et un troisième au nom très long : un par règle (l'étape la plus peuplée), un manuel garni, un de 60 caractères. */
async function creerCouloirs(request: import('@playwright/test').APIRequestContext, replierLeManuel = false) {
	const camille = await jetonDe('admin@p2enjoy.test')
	const lus = await request.get(
		`${URL_API}/rest/v1/card_placements?channel_id=eq.${MAINTENANCE}&archived_at=is.null&cards.deleted_at=is.null&select=id,current_step_id,snoozed_until,cards!inner(id)`,
		{ headers: enTetesAuthentifies(camille) },
	)
	// Le board masque les affaires en sommeil (docs/SPEC-cards.md §16.12) : la preuve compte ce qu'il montre.
	const maintenant = Date.now()
	const placements = ((await lus.json()) as Rattachement[]).filter((p) => p.snoozed_until === null || new Date(p.snoozed_until).getTime() <= maintenant)
	const parEtape = new Map<string, Rattachement[]>()
	for (const p of placements) parEtape.set(p.current_step_id, [...(parEtape.get(p.current_step_id) ?? []), p])
	const [etape, deLEtape] = [...parEtape.entries()].sort((a, b) => b[1].length - a[1].length)[0]!
	const ailleurs = placements.filter((p) => p.current_step_id !== etape).slice(0, 2)
	const creer = async (donnees: Record<string, unknown>) => {
		const reponse = await request.post(rpc('lane_create'), { headers: json(camille), data: { p_scope: 'channel', p_target: MAINTENANCE, ...donnees } })
		expect(reponse.status(), await reponse.text()).toBe(200)
		return (await reponse.json()) as string
	}
	const regle = await creer({ p_kind: 'rule', p_name: `${PREFIXE} À relancer`, p_rule: { step_id: etape } })
	const manuel = await creer({ p_kind: 'manual', p_name: `${PREFIXE} À suivre de près`, p_placements: ailleurs.map((p) => p.id) })
	const long = await creer({ p_kind: 'manual', p_name: `${PREFIXE} ${'très long nom de couloir '.repeat(3)}`.slice(0, 60).trim() })
	if (replierLeManuel) {
		const replie = await request.post(rpc('lane_set_collapsed'), { headers: json(camille), data: { p_channel: MAINTENANCE, p_lane: manuel, p_collapsed: true } })
		expect(replie.status()).toBe(204)
	}
	return { camille, regle, manuel, long, nombreRegle: deLEtape.length, nombreManuel: ailleurs.length, total: placements.length }
}

async function ouvrirBoard(page: Page, adresse: string) {
	await connecterAvecLeLabs(page, adresse)
	await page.goto(ADRESSE)
	await expect(page.getByTestId('board')).toBeVisible()
}

test.describe('les couloirs du board', () => {
	test.afterEach(async ({ request }) => {
		await request.delete(`${URL_API}/rest/v1/lanes?name=like.${encodeURIComponent(`${PREFIXE}*`)}`, { headers: enTetesService() })
	})

	test('à la souris : les bandes, « Hors couloir », une seule rangée d’en-têtes, et le repli partagé qui survit au rechargement', async ({ page, request }) => {
		const c = await creerCouloirs(request)
		await ouvrirBoard(page, 'admin@p2enjoy.test')
		await expect(page.getByTestId('bande')).toHaveCount(3)
		await expect(page.getByTestId('entete-colonnes')).toHaveCount(1)
		const horsCouloir = page.getByTestId('bande-hors-couloir')
		await expect(horsCouloir).toBeVisible()
		const regle = page.locator(`[data-couloir="${c.regle}"]`)
		await expect(regle.getByTestId('bande-nombre')).toHaveText(c.nombreRegle === 1 ? '1 affaire' : `${c.nombreRegle} affaires`)
		await expect(regle.getByTestId('bande-nature')).toHaveAttribute('aria-label', 'Couloir par règle')
		const manuel = page.locator(`[data-couloir="${c.manuel}"]`)
		await expect(manuel.getByTestId('bande-nature')).toHaveAttribute('aria-label', 'Couloir par sélection')
		await expect(manuel.getByTestId('bande-nombre')).toHaveText(`${c.nombreManuel} affaires`)
		// Le couloir vide le dit.
		await expect(page.locator(`[data-couloir="${c.long}"]`).getByTestId('bande-vide')).toHaveText('Aucune affaire dans ce couloir')
		// Chaque affaire du channel est rendue UNE fois, quelle que soit la bande.
		await expect(page.getByTestId('carte-card')).toHaveCount(c.total)

		await regle.getByTestId('bande-bascule').click()
		await expect(regle.getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'false')
		await expect(page.getByRole('status').filter({ hasText: 'Couloir replié' })).toBeVisible()
		// La zone est masquée, non démontée : les cartes n'y sont plus visibles.
		await expect(regle.getByTestId('carte-card').first()).toBeHidden()
		// Partagé : la base le porte, et il survit au rechargement.
		await page.reload()
		await expect(page.locator(`[data-couloir="${c.regle}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'false')
		const lu = await request.post(rpc('board_lanes'), { headers: json(c.camille), data: { p_channel: MAINTENANCE } })
		expect(((await lu.json()) as { lane_id: string; collapsed: boolean }[]).find((l) => l.lane_id === c.regle)?.collapsed).toBe(true)
		await page.locator(`[data-couloir="${c.regle}"]`).getByTestId('bande-bascule').click()
		await expect(page.locator(`[data-couloir="${c.regle}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'true')
		await expect(page.locator(`[data-couloir="${c.regle}"]`).getByTestId('carte-card').first()).toBeVisible()
	})

	test('au clavier : le bouton se tabule, Entrée et Espace replient et déplient, le focus ne bouge pas', async ({ page, request }) => {
		const c = await creerCouloirs(request)
		await ouvrirBoard(page, 'admin@p2enjoy.test')
		const bouton = page.locator(`[data-couloir="${c.manuel}"]`).getByTestId('bande-bascule')
		await bouton.focus()
		await expect(bouton).toBeFocused()
		await page.keyboard.press('Enter')
		await expect(bouton).toHaveAttribute('aria-expanded', 'false')
		await expect(bouton).toBeFocused()
		await page.keyboard.press('Space')
		await expect(bouton).toHaveAttribute('aria-expanded', 'true')
		await expect(bouton).toBeFocused()
		await expect(page.getByRole('status').filter({ hasText: 'Couloir déplié' })).toBeVisible()
	})

	test('la lectrice déplie pour sa SESSION seule : aucune écriture partante, l’état partagé reste replié, et un rechargement garde son choix', async ({ page, request }) => {
		const c = await creerCouloirs(request, true)
		const ecritures: string[] = []
		page.on('request', (r) => {
			if (r.url().includes('/rpc/lane_set_collapsed')) ecritures.push(r.url())
		})
		await ouvrirBoard(page, 'viewer@p2enjoy.test')
		const bouton = page.locator(`[data-couloir="${c.manuel}"]`).getByTestId('bande-bascule')
		await expect(bouton).toHaveAttribute('aria-expanded', 'false')
		await bouton.click()
		await expect(bouton).toHaveAttribute('aria-expanded', 'true')
		await expect(page.getByRole('status').filter({ hasText: 'Couloir déplié pour vous seul' })).toBeVisible()
		expect(ecritures).toEqual([])
		expect(JSON.parse((await page.evaluate((k) => sessionStorage.getItem(k), `p2enjoy-crm.couloirs.${MAINTENANCE}`)) ?? 'null')).toEqual([c.manuel])
		await page.reload()
		await expect(page.locator(`[data-couloir="${c.manuel}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'true')
		// L'état partagé, lui, n'a pas bougé : replié pour tout le monde.
		const lu = await request.post(rpc('board_lanes'), { headers: json(c.camille), data: { p_channel: MAINTENANCE } })
		expect(((await lu.json()) as { lane_id: string; collapsed: boolean }[]).find((l) => l.lane_id === c.manuel)?.collapsed).toBe(true)
		// Et une écriture directe de la lectrice est refusée par la base.
		const farida = await jetonDe('viewer@p2enjoy.test')
		const refus = await request.post(rpc('lane_set_collapsed'), { headers: json(farida), data: { p_channel: MAINTENANCE, p_lane: c.manuel, p_collapsed: false } })
		expect(refus.status()).toBe(403)
	})

	test('une lecture des couloirs en échec ne prive pas du board : il se rend sans couloir, avec « Réessayer »', async ({ page, request }) => {
		const c = await creerCouloirs(request)
		await page.route('**/rest/v1/rpc/board_lanes', (route) => route.fulfill({ status: 503, contentType: 'application/json', body: '{}' }))
		await ouvrirBoard(page, 'admin@p2enjoy.test')
		await expect(page.getByTestId('couloirs-erreur')).toContainText('Les couloirs n’ont pas pu être lus')
		await expect(page.getByTestId('bande')).toHaveCount(0)
		await expect(page.getByTestId('carte-card')).toHaveCount(c.total)
		await page.unroute('**/rest/v1/rpc/board_lanes')
		await page.getByTestId('couloirs-reessayer').click()
		await expect(page.getByTestId('bande')).toHaveCount(3)
		await expect(page.getByTestId('couloirs-erreur')).toHaveCount(0)
		// Le navigateur a journalisé l'unique refus que le scénario a provoqué, et il est consommé par son nom.
		autoriserErreursConsole(page, [ERREUR_RESSOURCE_HTTP[503]])
	})

	for (const palier of PALIERS) {
		test(`palier ${palier.nom} : les bandes tiennent, la page ne défile pas, un nom de 60 caractères se tronque`, async ({ page, request }) => {
			// Le couloir manuel est replié par l'état partagé : la seconde capture montre une bande repliée et une dépliée.
			await creerCouloirs(request, true)
			await page.setViewportSize({ width: palier.largeur, height: palier.hauteur })
			await ouvrirBoard(page, 'admin@p2enjoy.test')
			await expect(page.getByTestId('bande')).toHaveCount(3)
			const debordement = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth)
			expect(debordement, 'la page ne défile jamais horizontalement (§7)').toBeLessThanOrEqual(0)
			// L'en-tête d'une bande reste dans la fenêtre à l'arrivée, et ses cibles font au moins 40 px (§8).
			const premier = page.getByTestId('bande').first().getByTestId('bande-bascule')
			const boite = await premier.boundingBox()
			expect(boite?.width ?? 0).toBeGreaterThanOrEqual(40)
			expect(boite?.height ?? 0).toBeGreaterThanOrEqual(40)
			expect(boite?.x ?? -1).toBeGreaterThanOrEqual(0)
			await capturer(page, `couloirs-board-${palier.nom}`, UNITE)
			// Les bandes de couloirs elles-mêmes (la bande « Hors couloir » les précède) : on les amène dans la fenêtre.
			await page.getByTestId('bande').nth(1).getByTestId('entete-bande').evaluate((element) => element.scrollIntoView({ block: 'start' }))
			await capturer(page, `couloirs-board-bandes-${palier.nom}`, UNITE)
		})
	}
})
