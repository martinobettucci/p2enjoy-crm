// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T2 : le message trop volumineux du seed, sur la pile réelle — l'inbox l'ouvre sur un BLOC d'avertissement à la place du corps (un groupe nommé, la taille
//           lisible, seuls les en-têtes gardés), sans cadre ni texte ni liste de pièces ; un message ordinaire n'en montre pas ; le bloc se lit au clavier, dans l'ordre du panneau ; captures aux quatre paliers sans défilement horizontal
// @verifies docs/SPEC-mail-subsystem.md §38.7, §38.10, §38.11 (preuves 7 et 8) ; docs/DESIGN_SYSTEM.md §5.120 ; docs/SPEC-seed.md §60 ; CLAUDE.md §15, §16
//
// LE COURRIER VIENT DU SEED, PAR LE VRAI CHEMIN (SMTP, puis la relève du vrai service) : un texte de la borne d'import plus un mébioctet, dont le service n'a lu que les en-têtes. L'écran lit les deux colonnes de la base
// (`body_skip_reason`, `raw_size_bytes`) sous les politiques de l'administratrice.

import type { Page } from '@playwright/test'
import { connecterAvecLeLabs, expect, test } from './fixtures'
import { PALIERS, capturer } from './captures'
import { URL_API, enTetesService } from '../api/jetons'

const UNITE = 'INC-393'
const ADMIN = 'admin@p2enjoy.test'
const MSGID_GROS = '<seed-message-trop-volumineux@p2enjoy.test>'
const MSGID_ORDINAIRE = '<seed-inbox-non-classe@p2enjoy.test>'
const OBJET_GROS = 'Export complet de la boîte — archive trop volumineuse'

async function idDuMessage(page: Page, rfc822: string): Promise<string> {
	const reponse = await page.request.get(`${URL_API}/rest/v1/mail_messages?select=id&rfc822_message_id=eq.${encodeURIComponent(rfc822)}`, { headers: enTetesService() })
	const [ligne] = (await reponse.json()) as { id: string }[]
	expect(ligne, `le message ${rfc822} du seed (docs/SPEC-seed.md §60)`).toBeDefined()
	return ligne!.id
}

async function ouvrir(page: Page, rfc822: string): Promise<void> {
	await connecterAvecLeLabs(page, ADMIN)
	await page.goto(`/p2enjoy/inbox?courrier=tous&message=${await idDuMessage(page, rfc822)}`)
}

test.use({ viewport: { width: 1440, height: 900 } })

test('le message trop volumineux montre un bloc d’avertissement à la place du corps, sans pièce', async ({ page }) => {
	await ouvrir(page, MSGID_GROS)
	const panneau = page.getByTestId('inbox-message-ouvert')
	await expect(panneau.getByRole('heading', { name: OBJET_GROS })).toBeVisible() // les en-têtes sont gardés : l'objet se lit

	const bloc = panneau.getByRole('group', { name: 'Message trop volumineux' })
	await expect(bloc).toBeVisible()
	await expect(bloc).toContainText(/Ce message pèse \d+(,\d)? Mo : il dépasse la taille que le CRM importe/)
	await expect(bloc).toContainText('seuls ses en-têtes le sont')
	await expect(bloc).toContainText('Ouvrez-le dans la boîte d’où il vient'.replace('’', "'"))

	// AUCUN CORPS, AUCUN CADRE, AUCUNE LISTE DE PIÈCES : le bloc remplace le corps, il ne s'y ajoute pas.
	await expect(page.getByTestId('inbox-corps')).toHaveCount(0)
	await expect(page.getByTestId('inbox-corps-cadre')).toHaveCount(0)
	await expect(page.getByTestId('bandeau-images')).toHaveCount(0)
	await expect(panneau.getByRole('heading', { name: 'Pièces jointes' })).toHaveCount(0)
	await capturer(page, 'message-trop-volumineux-xl-1440', UNITE)
})

test('un message ordinaire ne montre pas le bloc', async ({ page }) => {
	await ouvrir(page, MSGID_ORDINAIRE)
	await expect(page.getByTestId('inbox-corps')).toBeVisible()
	await expect(page.getByTestId('message-trop-volumineux')).toHaveCount(0)
	await expect(page.getByRole('group', { name: 'Message trop volumineux' })).toHaveCount(0)
})

test('au clavier : le bloc est un groupe nommé dans l’ordre du panneau, sans piège de tabulation', async ({ page }) => {
	await ouvrir(page, MSGID_GROS)
	const bloc = page.getByRole('group', { name: 'Message trop volumineux' })
	await expect(bloc).toBeVisible()
	// Le bloc est une CONSIGNE : aucune commande dedans, donc aucun arrêt de tabulation propre ; la tabulation le traverse sans s'y enfermer.
	await expect(bloc.locator('button, a, input, select, textarea, [tabindex]')).toHaveCount(0)
	await page.getByTestId('inbox-message-ouvert').getByRole('heading', { name: OBJET_GROS }).focus().catch(() => undefined)
	for (let i = 0; i < 12; i += 1) {
		await page.keyboard.press('Tab')
		expect(await bloc.evaluate((groupe) => groupe.contains(document.activeElement)), 'le focus n’entre jamais dans le bloc').toBe(false)
	}
})

test.describe('les quatre paliers', () => {
	for (const palier of PALIERS) {
		test(`palier ${palier.nom} : le bloc tient, la page ne défile pas horizontalement`, async ({ page }) => {
			await page.setViewportSize({ width: palier.largeur, height: palier.hauteur })
			await ouvrir(page, MSGID_GROS)
			const bloc = page.getByTestId('message-trop-volumineux')
			await expect(bloc).toBeVisible()
			await bloc.scrollIntoViewIfNeeded()
			const deborde = await page.evaluate(() => document.documentElement.scrollWidth > document.documentElement.clientWidth + 1)
			expect(deborde, `la page défile horizontalement à ${palier.nom}`).toBe(false)
			await capturer(page, `message-trop-volumineux-${palier.nom}`, UNITE)
		})
	}
})
