// @verifies CRM-130 (docs/BACKLOG.md) — tranche T2 : le board d'un channel lit et rend ses couloirs, dans l'application réelle
// @verifies CRM-130 (docs/BACKLOG.md) — tranche T4 : le report sur le channel « Couloirs » du jeu (docs/SPEC-seed.md §59.1, §59.4)
// @verifies docs/SPEC-couloirs.md §6 (la bande, « Hors couloir », les états), §6.3 (replier : partagé pour qui écrit, de session pour qui lit),
//           §6.4 (la lecture avec le board, l'échec qui ne prive pas du board) ; docs/DESIGN_SYSTEM.md §5.118, §7 (paliers), §8 (clavier, annonces)
// @verifies CLAUDE.md §10 (le droit de replier est celui de la base : la lectrice n'écrit rien), §11 (`sessionStorage`), §16 (vérification visuelle)
//
// CE QUI SE LIT se prouve sur le channel « Couloirs » du jeu — dix affaires, quatre couloirs (« À traiter cette semaine » par sélection, « Négociations » par règle,
// « Prioritaires » importé du track, « Silencieuses depuis 30 jours » par règle, replié et vide), quatre affaires hors couloir (docs/SPEC-seed.md §59.1) : les bandes et
// leur ordre, leur nombre et leur nature, « Hors couloir », la rangée d'en-têtes unique, le repli partagé que la lectrice déplie pour sa session seule, l'échec de
// la lecture des couloirs, les quatre paliers. AUCUN scénario n'y écrit : replier est une écriture partagée, et le couloir « Silencieuses » est déjà replié par le jeu.
// CE QUI ÉCRIT (replier, déplier, au clavier comme à la souris) se prouve sur un channel JETABLE de `studio-web` (`e2e/ui/couloirs-jetable.ts`, docs/SPEC-seed.md §59.4),
// retiré à la fin avec ses couloirs : un repli sur le channel du jeu changerait l'état que le manuel et `scripts/verify-couloirs.sh` constatent.
// *Révisé par `CRM-130` T4 (décision 1069)* : la preuve travaillait sur « Maintenance », sous le verrou de campagne (décision 1033) ; le jeu existe désormais.
// Une seule substitution, nommée : la lecture des couloirs est mise en échec par le réseau (§6.3), jamais un état interne de l'application (docs/DESIGN_SYSTEM.md §12.5).

import { autoriserErreursConsole, connecterAvecLeLabs, ERREUR_RESSOURCE_HTTP, expect, test, type Page } from './fixtures'
import { PALIERS, capturer } from './captures'
import { URL_API, enTetesAuthentifies, jetonDe } from '../api/jetons'
import { ADRESSE_COULOIRS_DU_JEU, COULOIRS_DU_JEU, creerLesChannelsJetables, PREFIXE_COULOIRS, retirerLesChannelsJetables, type ChannelJetable } from './couloirs-jetable'

const UNITE = 'CRM-130'
const PREFIXE = PREFIXE_COULOIRS

type Rattachement = { id: string; current_step_id: string; snoozed_until: string | null }
type LigneBoardLanes = { lane_id: string; name: string; collapsed: boolean }

/** Les quatre couloirs du jeu, dans l'ordre du channel (docs/SPEC-seed.md §59.1) : nom, nature, effectif, importé, replié. */
const COULOIRS_DU_JEU_ATTENDUS = [
	{ nom: 'À traiter cette semaine', nature: 'Couloir par sélection', nombre: '2 affaires', importe: false, replie: false },
	{ nom: 'Négociations', nature: 'Couloir par règle', nombre: '3 affaires', importe: false, replie: false },
	{ nom: 'Prioritaires', nature: 'Couloir par règle', nombre: '1 affaire', importe: true, replie: false },
	{ nom: 'Silencieuses depuis 30 jours', nature: 'Couloir par règle', nombre: '0 affaires', importe: false, replie: true },
] as const

const json = (jeton: string) => ({ ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' })
const rpc = (nom: string) => `${URL_API}/rest/v1/rpc/${nom}`

/** Un couloir par règle (l'étape la plus peuplée), un manuel garni, un de 60 caractères, sur le channel JETABLE : de quoi replier sans toucher le jeu. */
async function creerCouloirsDuChannelJetable(request: import('@playwright/test').APIRequestContext, canal: ChannelJetable, replierLeManuel = false) {
	const camille = await jetonDe('admin@p2enjoy.test')
	const lus = await request.get(
		`${URL_API}/rest/v1/card_placements?channel_id=eq.${canal.id}&archived_at=is.null&cards.deleted_at=is.null&select=id,current_step_id,snoozed_until,cards!inner(id)`,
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
		const reponse = await request.post(rpc('lane_create'), { headers: json(camille), data: { p_scope: 'channel', p_target: canal.id, ...donnees } })
		expect(reponse.status(), await reponse.text()).toBe(200)
		return (await reponse.json()) as string
	}
	const regle = await creer({ p_kind: 'rule', p_name: `${PREFIXE} À relancer`, p_rule: { step_id: etape } })
	const manuel = await creer({ p_kind: 'manual', p_name: `${PREFIXE} À suivre de près`, p_placements: ailleurs.map((p) => p.id) })
	const long = await creer({ p_kind: 'manual', p_name: `${PREFIXE} ${'très long nom de couloir '.repeat(3)}`.slice(0, 60).trim() })
	if (replierLeManuel) {
		const replie = await request.post(rpc('lane_set_collapsed'), { headers: json(camille), data: { p_channel: canal.id, p_lane: manuel, p_collapsed: true } })
		expect(replie.status()).toBe(204)
	}
	return { camille, regle, manuel, long, nombreRegle: deLEtape.length, nombreManuel: ailleurs.length, total: placements.length }
}

/** Les couloirs du channel du jeu, lus par la base comme l'écran les lit : le nom rend l'identifiant, l'état replié est celui que la base partage. */
async function lireCouloirsDuJeu(request: import('@playwright/test').APIRequestContext, jeton: string): Promise<LigneBoardLanes[]> {
	const lus = await request.post(rpc('board_lanes'), { headers: json(jeton), data: { p_channel: COULOIRS_DU_JEU } })
	expect(lus.status(), await lus.text()).toBe(200)
	return (await lus.json()) as LigneBoardLanes[]
}

async function ouvrirBoard(page: Page, compte: string, adresse: string) {
	await connecterAvecLeLabs(page, compte)
	await page.goto(adresse)
	await expect(page.getByTestId('board')).toBeVisible()
}

test.describe('les couloirs du channel « Couloirs » du jeu — lecture seule', () => {
	test('à la souris : les quatre bandes du jeu dans leur ordre, « Hors couloir » en haut, une seule rangée d’en-têtes, chaque affaire une fois', async ({ page }) => {
		await ouvrirBoard(page, 'admin@p2enjoy.test', ADRESSE_COULOIRS_DU_JEU)
		await expect(page.getByTestId('bande')).toHaveCount(COULOIRS_DU_JEU_ATTENDUS.length)
		await expect(page.getByTestId('entete-colonnes')).toHaveCount(1)
		// Les quatre couloirs, dans l'ordre du channel : le nom, l'effectif, la nature, l'import et l'état replié sont ceux du jeu.
		await expect(page.getByTestId('bande').getByTestId('bande-nom')).toHaveText(COULOIRS_DU_JEU_ATTENDUS.map((c) => c.nom))
		for (const [rang, attendu] of COULOIRS_DU_JEU_ATTENDUS.entries()) {
			const bande = page.getByTestId('bande').nth(rang)
			await expect(bande.getByTestId('bande-nombre'), attendu.nom).toHaveText(attendu.nombre)
			await expect(bande.getByTestId('bande-nature'), attendu.nom).toHaveAttribute('aria-label', attendu.nature)
			await expect(bande.getByTestId('bande-importe'), attendu.nom).toHaveCount(attendu.importe ? 1 : 0)
			await expect(bande.getByTestId('bande-bascule'), attendu.nom).toHaveAttribute('aria-expanded', attendu.replie ? 'false' : 'true')
		}
		// « Hors couloir » : les quatre affaires qu'aucun couloir ne retient, sans bascule (elle ne se replie pas), AVANT les couloirs dans la page.
		const horsCouloir = page.getByTestId('bande-hors-couloir')
		await expect(horsCouloir).toBeVisible()
		await expect(horsCouloir.getByTestId('bande-nom')).toHaveText('Hors couloir')
		await expect(horsCouloir.getByTestId('bande-nombre')).toHaveText('4 affaires')
		await expect(horsCouloir.getByTestId('bande-bascule')).toHaveCount(0)
		const ordre = await page.locator('[data-testid="bande-hors-couloir"], [data-testid="bande"]').evaluateAll((n) => n.map((e) => e.getAttribute('data-testid')))
		expect(ordre).toEqual(['bande-hors-couloir', 'bande', 'bande', 'bande', 'bande'])
		// Le couloir par sélection garde Nordis (le manuel prime sur « Prioritaires »), que « Prioritaires » retiendrait aussi : la règle ne la compte qu'une fois.
		const manuel = page.getByTestId('bande').nth(0)
		await expect(manuel.getByRole('link', { name: /Nordis, assistant/ })).toHaveCount(1)
		await expect(page.getByTestId('bande').nth(2).getByRole('link', { name: /Nordis, assistant/ })).toHaveCount(0)
		// Le couloir vide, replié par le jeu, le dit — dans sa zone masquée, non démontée.
		await expect(page.getByTestId('bande').nth(3).getByTestId('bande-vide')).toHaveText('Aucune affaire dans ce couloir')
		await expect(page.getByTestId('bande').nth(3).getByTestId('bande-vide')).toBeHidden()
		// Chaque affaire du channel est rendue UNE fois, quelle que soit la bande : dix affaires.
		await expect(page.getByTestId('carte-card')).toHaveCount(10)
	})

	test('au clavier : le bouton d’une bande se tabule et porte son état, sans que le focus ne se déplace tant qu’on n’écrit pas', async ({ page }) => {
		await ouvrirBoard(page, 'admin@p2enjoy.test', ADRESSE_COULOIRS_DU_JEU)
		// Les quatre boutons se tabulent, dans l'ordre des bandes, chacun nommé par son couloir et son action (« Replier » / « Déplier »).
		const boutons = page.getByTestId('bande').getByTestId('bande-bascule')
		await expect(boutons).toHaveCount(4)
		await expect(boutons.nth(0)).toHaveAccessibleName(/Replier le couloir.*À traiter cette semaine/)
		await expect(boutons.nth(3)).toHaveAccessibleName(/Déplier le couloir.*Silencieuses depuis 30 jours/)
		await boutons.nth(0).focus()
		await expect(boutons.nth(0)).toBeFocused()
		await expect(boutons.nth(0)).toHaveAttribute('aria-expanded', 'true')
		// Le focus quitte le premier bouton vers le suivant : la bascule est un vrai bouton, atteint par `Tab` — la preuve d'écriture est sur le channel jetable.
		const atteint: string[] = []
		for (let pas = 0; pas < 80 && atteint.length < 3; pas++) {
			await page.keyboard.press('Tab')
			const nom = await page.evaluate(() => {
				const actif = document.activeElement as HTMLElement | null
				return actif?.getAttribute('data-testid') === 'bande-bascule' ? (actif.getAttribute('aria-label') ?? '') : ''
			})
			if (nom !== '') atteint.push(nom)
		}
		expect(atteint).toHaveLength(3)
	})

	test('la lectrice déplie « Silencieuses depuis 30 jours » pour sa SESSION seule : aucune écriture partante, l’état partagé reste replié, et un rechargement garde son choix', async ({ page, request }) => {
		const camille = await jetonDe('admin@p2enjoy.test')
		const silencieuses = (await lireCouloirsDuJeu(request, camille)).find((l) => l.name === 'Silencieuses depuis 30 jours')!
		expect(silencieuses.collapsed, 'le jeu replie ce couloir pour tout le monde').toBe(true)
		const ecritures: string[] = []
		page.on('request', (r) => {
			if (r.url().includes('/rpc/lane_set_collapsed')) ecritures.push(r.url())
		})
		await ouvrirBoard(page, 'viewer@p2enjoy.test', ADRESSE_COULOIRS_DU_JEU)
		const bouton = page.locator(`[data-couloir="${silencieuses.lane_id}"]`).getByTestId('bande-bascule')
		await expect(bouton).toHaveAttribute('aria-expanded', 'false')
		await bouton.click()
		await expect(bouton).toHaveAttribute('aria-expanded', 'true')
		await expect(page.getByRole('status').filter({ hasText: 'Couloir déplié pour vous seul' })).toBeVisible()
		expect(ecritures).toEqual([])
		expect(JSON.parse((await page.evaluate((k) => sessionStorage.getItem(k), `p2enjoy-crm.couloirs.${COULOIRS_DU_JEU}`)) ?? 'null')).toEqual([silencieuses.lane_id])
		await page.reload()
		await expect(page.locator(`[data-couloir="${silencieuses.lane_id}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'true')
		// L'état partagé, lui, n'a pas bougé : replié pour tout le monde.
		expect((await lireCouloirsDuJeu(request, camille)).find((l) => l.lane_id === silencieuses.lane_id)?.collapsed).toBe(true)
		// Et une écriture directe de la lectrice est refusée par la base.
		const farida = await jetonDe('viewer@p2enjoy.test')
		const refus = await request.post(rpc('lane_set_collapsed'), { headers: json(farida), data: { p_channel: COULOIRS_DU_JEU, p_lane: silencieuses.lane_id, p_collapsed: false } })
		expect(refus.status()).toBe(403)
	})

	test('une lecture des couloirs en échec ne prive pas du board : il se rend sans couloir, avec « Réessayer »', async ({ page }) => {
		await page.route('**/rest/v1/rpc/board_lanes', (route) => route.fulfill({ status: 503, contentType: 'application/json', body: '{}' }))
		await ouvrirBoard(page, 'admin@p2enjoy.test', ADRESSE_COULOIRS_DU_JEU)
		await expect(page.getByTestId('couloirs-erreur')).toContainText('Les couloirs n’ont pas pu être lus')
		await expect(page.getByTestId('bande')).toHaveCount(0)
		// Le board se rend sans couloir : les dix affaires du channel restent là.
		await expect(page.getByTestId('carte-card')).toHaveCount(10)
		await page.unroute('**/rest/v1/rpc/board_lanes')
		await page.getByTestId('couloirs-reessayer').click()
		await expect(page.getByTestId('bande')).toHaveCount(COULOIRS_DU_JEU_ATTENDUS.length)
		await expect(page.getByTestId('couloirs-erreur')).toHaveCount(0)
		// Le navigateur a journalisé l'unique refus que le scénario a provoqué, et il est consommé par son nom.
		autoriserErreursConsole(page, [ERREUR_RESSOURCE_HTTP[503]])
	})

	for (const palier of PALIERS) {
		test(`palier ${palier.nom} : les bandes du jeu tiennent, la page ne défile pas, les cibles font 40 px`, async ({ page }) => {
			await page.setViewportSize({ width: palier.largeur, height: palier.hauteur })
			await ouvrirBoard(page, 'admin@p2enjoy.test', ADRESSE_COULOIRS_DU_JEU)
			await expect(page.getByTestId('bande')).toHaveCount(COULOIRS_DU_JEU_ATTENDUS.length)
			const debordement = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth)
			expect(debordement, 'la page ne défile jamais horizontalement (§7)').toBeLessThanOrEqual(0)
			// L'en-tête d'une bande reste dans la fenêtre à l'arrivée, et ses cibles font au moins 40 px (§8).
			const premier = page.getByTestId('bande').first().getByTestId('bande-bascule')
			const boite = await premier.boundingBox()
			expect(boite?.width ?? 0).toBeGreaterThanOrEqual(40)
			expect(boite?.height ?? 0).toBeGreaterThanOrEqual(40)
			expect(boite?.x ?? -1).toBeGreaterThanOrEqual(0)
			// Le jeu montre, ensemble, trois bandes dépliées et une repliée (« Silencieuses depuis 30 jours »).
			await capturer(page, `couloirs-board-${palier.nom}`, UNITE)
			// Les bandes de couloirs elles-mêmes (la bande « Hors couloir » les précède) : on les amène dans la fenêtre.
			await page.getByTestId('bande').first().getByTestId('entete-bande').evaluate((element) => element.scrollIntoView({ block: 'start' }))
			await capturer(page, `couloirs-board-bandes-${palier.nom}`, UNITE)
		})
	}
})

test.describe('les couloirs d’un channel JETABLE — ce qui écrit (replier, déplier) et le nom de 60 caractères', () => {
	let canal: ChannelJetable

	test.beforeEach(async ({ request }) => {
		;({ principal: canal } = await creerLesChannelsJetables(request))
	})

	test.afterEach(async ({ request }) => {
		await retirerLesChannelsJetables(request)
	})

	test('à la souris : replier est PARTAGÉ — la base le porte, il survit au rechargement, et se déplie de même', async ({ page, request }) => {
		const c = await creerCouloirsDuChannelJetable(request, canal)
		await ouvrirBoard(page, 'admin@p2enjoy.test', canal.adresse)
		await expect(page.getByTestId('bande')).toHaveCount(3)
		const regle = page.locator(`[data-couloir="${c.regle}"]`)
		await expect(regle.getByTestId('bande-nombre')).toHaveText(c.nombreRegle === 1 ? '1 affaire' : `${c.nombreRegle} affaires`)
		const manuel = page.locator(`[data-couloir="${c.manuel}"]`)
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
		const lu = await request.post(rpc('board_lanes'), { headers: json(c.camille), data: { p_channel: canal.id } })
		expect(((await lu.json()) as LigneBoardLanes[]).find((l) => l.lane_id === c.regle)?.collapsed).toBe(true)
		await page.locator(`[data-couloir="${c.regle}"]`).getByTestId('bande-bascule').click()
		await expect(page.locator(`[data-couloir="${c.regle}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'true')
		await expect(page.locator(`[data-couloir="${c.regle}"]`).getByTestId('carte-card').first()).toBeVisible()
	})

	test('au clavier : Entrée et Espace replient et déplient, le focus ne bouge pas', async ({ page, request }) => {
		const c = await creerCouloirsDuChannelJetable(request, canal)
		await ouvrirBoard(page, 'admin@p2enjoy.test', canal.adresse)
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

	for (const palier of PALIERS) {
		test(`palier ${palier.nom} : un nom de 60 caractères se tronque, l’en-tête reste dans la fenêtre et la page ne défile pas`, async ({ page, request }) => {
			const c = await creerCouloirsDuChannelJetable(request, canal, true)
			await page.setViewportSize({ width: palier.largeur, height: palier.hauteur })
			await ouvrirBoard(page, 'admin@p2enjoy.test', canal.adresse)
			await expect(page.getByTestId('bande')).toHaveCount(3)
			const debordement = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth)
			expect(debordement, 'la page ne défile jamais horizontalement (§7)').toBeLessThanOrEqual(0)
			// Le nom de 60 caractères se tronque dans son en-tête, jamais ne le déborde : son titre porte le nom entier, son nombre et sa nature restent visibles (§6.1).
			const long = page.locator(`[data-couloir="${c.long}"]`)
			const nom = long.getByTestId('bande-nom')
			await expect(nom).toHaveAttribute('title', /très long nom de couloir/)
			await expect(long.getByTestId('bande-nombre')).toBeVisible()
			await expect(long.getByTestId('bande-nature')).toBeVisible()
			const enteteDansLaFenetre = await long.getByTestId('entete-bande').evaluate((e) => e.getBoundingClientRect().right <= window.innerWidth)
			expect(enteteDansLaFenetre, 'l’en-tête de la bande tient dans la fenêtre').toBe(true)
			// Le couloir manuel est replié par l'état partagé : une bande repliée et une dépliée.
			await expect(page.locator(`[data-couloir="${c.manuel}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'false')
			await expect(page.locator(`[data-couloir="${c.regle}"]`).getByTestId('bande-bascule')).toHaveAttribute('aria-expanded', 'true')
		})
	}
})
