// @verifies CRM-130 (docs/BACKLOG.md) — tranche T5 : l'effet des outils des couloirs, constaté dans la webapp — un couloir créé par le connecteur
//           paraît comme bande sur le board du channel, un couloir supprimé par lui disparaît à la relecture
// @verifies docs/SPEC-mcp.md §9.2 « Les couloirs du board » (« un couloir créé par le connecteur paraît comme bande sur le board du channel »),
//           §5 (sous l'identité de la personne) ; docs/SPEC-couloirs.md §6, §9 ; docs/DESIGN_SYSTEM.md §11 ; CLAUDE.md §16 (captures)
//
// Un VRAI client MCP crée un couloir au nom de l'administratrice ; la webapp, sous le même compte, le montre comme bande du board de « Refonte de
// site ». Il le supprime ; la relecture ne le montre plus. Les cases posées pour la preuve, et le couloir, sont retirés à la fin.

import type { Browser } from '@playwright/test'
import { connecterAvecLeLabs, expect, test, type APIRequestContext } from './fixtures'
import { capturer } from './captures'
import { MOT_DE_PASSE_SEED, URL_API, enTetesService } from '../api/jetons'
import { RETOUR_CLIENT, SessionMcp, echangerCode, preparerAutorisation } from '../mcp/client'

const UNITE = 'CRM-130'
const ESPACE = '5eed0000-0000-4000-8000-000000000001'
const CAMILLE = { adresse: 'admin@p2enjoy.test', sub: '5eed0000-0000-4000-8000-000000000011' }
const REFONTE = '5eed0000-0000-4000-8000-000000000034'
const NOM = 'tst-t5 E2E couloir'
const CASES: readonly [string, string][] = [
	['structure', 'read'],
	['structure', 'create'],
	['structure', 'delete'],
]
const rest = (chemin: string) => `${URL_API}/rest/v1/${chemin}`

test.use({ viewport: { width: 1440, height: 900 } })

async function retirer(request: APIRequestContext): Promise<void> {
	for (const [famille, action] of CASES) {
		await request.delete(rest(`mcp_grants?sub=eq.${CAMILLE.sub}&workspace_id=eq.${ESPACE}&family=eq.${famille}&action=eq.${action}`), {
			headers: enTetesService(),
		})
	}
	await request.delete(rest(`lanes?name=like.${encodeURIComponent('tst-t5*')}`), { headers: enTetesService() })
}

test.beforeEach(async ({ request }) => {
	await retirer(request)
	const pose = await request.post(rest('mcp_grants'), {
		headers: { ...enTetesService(), prefer: 'return=minimal' },
		data: CASES.map(([famille, action]) => ({ sub: CAMILLE.sub, workspace_id: ESPACE, family: famille, action })),
	})
	expect(pose.status()).toBe(201)
})

test.afterEach(async ({ request }) => retirer(request))

/** Un vrai client MCP connecté au nom de la personne, dans un autre contexte de navigateur que la webapp. */
async function sessionDe(browser: Browser, adresse: string): Promise<SessionMcp> {
	const contexte = await browser.newContext()
	try {
		const page = await contexte.newPage()
		const autorisation = await preparerAutorisation('Preuve des couloirs du connecteur')
		await page.goto(autorisation.url)
		await page.getByRole('button', { name: 'Allow Access' }).click()
		await expect(page.locator('#kc-form-login')).toBeVisible()
		await page.locator('#username').fill(adresse)
		await page.locator('#password').fill(MOT_DE_PASSE_SEED)
		const retour = page.waitForRequest((r) => r.url().startsWith(RETOUR_CLIENT), { timeout: 20_000 })
		await page.locator('#kc-login').click()
		const code = new URL((await retour).url()).searchParams.get('code') ?? ''
		const session = new SessionMcp((await echangerCode(autorisation, code)).access_token)
		await session.ouvrir()
		return session
	} finally {
		await contexte.close()
	}
}

test('un couloir créé par le connecteur paraît comme bande du board, et un couloir supprimé par lui disparaît à la relecture', async ({ page, browser, request }) => {
	const [channel] = (await (
		await request.get(rest(`channels?id=eq.${REFONTE}&select=slug,track:tracks(slug)`), { headers: enTetesService() })
	).json()) as { slug: string; track: { slug: string } }[]
	const adresse = `/p2enjoy/tracks/${channel!.track.slug}/${channel!.slug}`

	const session = await sessionDe(browser, CAMILLE.adresse)
	const creation = await session.appeler('tools/call', {
		name: 'crm_lane_create',
		arguments: { workspace: 'p2enjoy', kind: 'rule', name: NOM, rule: { inactive_for_days: 1 }, channel_id: REFONTE },
	})
	expect(creation.isError ?? false, JSON.stringify(creation)).toBe(false)
	const identifiant = creation.structuredContent.lane_id as string

	await connecterAvecLeLabs(page, CAMILLE.adresse)
	await page.goto(adresse)
	const bande = page.getByTestId('bande').filter({ has: page.getByTestId('bande-nom').filter({ hasText: NOM }) })
	await expect(bande).toBeVisible()
	await capturer(page, 'connecteur-couloir-bande-1440', UNITE)

	// L'assistant le relit : la liste du connecteur et le board disent la même chose.
	const liste = await session.appeler('tools/call', { name: 'crm_lane_list', arguments: { channel_id: REFONTE } })
	expect(liste.isError ?? false, JSON.stringify(liste)).toBe(false)
	const lu = (liste.structuredContent.lanes as { lane_id: string; member_count: number }[]).find((l) => l.lane_id === identifiant)
	expect(lu).toBeDefined()
	// Le board écrit « N affaire(s) » : le nombre en tête est celui que rend le connecteur.
	await expect(bande.getByTestId('bande-nombre')).toHaveText(new RegExp(`^${lu!.member_count}\\s`))

	const suppression = await session.appeler('tools/call', { name: 'crm_lane_delete', arguments: { lane_id: identifiant } })
	expect(suppression.isError ?? false, JSON.stringify(suppression)).toBe(false)
	await page.reload()
	await expect(page.getByTestId('bande-nom').filter({ hasText: NOM })).toHaveCount(0)
})
