// @verifies INC-382 (docs/INCONSISTENCY_REPORT.md) — le message que la trace de Playwright fait journaliser par le cadre isolé est consommé APRÈS le rendu du cadre, y compris quand le cadre se monte tard
// @verifies CRM-140 (docs/BACKLOG.md) — tranche T3 : `consommerTraceCadreIsole` (e2e/ui/fixtures.ts) ; docs/SPEC-mail-subsystem.md §30.3 (le cadre isolé), §30.6 (les images intégrées lues sous la session), §30.11
// @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §13 — connexion par la vraie page du SSO
//
// LE DÉFAUT QUE CE SCÉNARIO FIGE. Un message dont le HTML porte une image intégrée (`cid:`) ne monte son cadre qu'après la lecture de cette image dans le stockage (`CorpsMessage.tsx` : le
// gabarit « corps-preparation », puis le cadre). Le message de console « Blocked script execution in 'about:srcdoc' » naît avec le DOCUMENT du cadre (`e2e/ui/fixtures.ts`, `CRM-140`) : un scénario qui
// l'a consommé tout de suite après une assertion de l'écran, sans attendre le cadre, le consommait AVANT sa naissance, et la fixture échouait à son contrôle de fin (INC-382,
// `pastilles-inbox` et `filtres-rapides-pastilles`, une fois sur deux sous charge). La lecture du stockage est ici RETARDÉE de 2,5 s par le réseau — le cas défavorable, rendu déterministe : le cadre
// ne peut pas exister quand l'écran est déjà prêt. Une seule substitution, nommée : le délai du stockage ; l'application n'est pas modifiée.

import { connecterAvecLeLabs, consommerTraceCadreIsoleApresRendu, expect, test } from './fixtures'
import { URL_API, enTetesService } from '../api/jetons'

const DELAI_STOCKAGE_MS = 2500

test('un cadre isolé qui se monte tard : le message de la trace est consommé après son rendu, non avant', async ({ page, request }) => {
	const lues = await request.get(`${URL_API}/rest/v1/mail_messages?select=id&subject=like.${encodeURIComponent('Invitation — journée partenaires*')}`, { headers: enTetesService() })
	const [invitation] = (await lues.json()) as { id: string }[]
	expect(invitation?.id, 'le seed porte l’invitation HTML à image intégrée (docs/SPEC-seed.md §44, §46)').toBeTruthy()
	await connecterAvecLeLabs(page, 'admin@p2enjoy.test')
	await page.route('**/storage/v1/**', async (route) => {
		await new Promise((resolu) => setTimeout(resolu, DELAI_STOCKAGE_MS))
		await route.continue()
	})
	await page.goto(`/p2enjoy/inbox?courrier=tous&message=${invitation!.id}`)
	// L'écran est prêt (le message est ouvert, son corps se prépare) ; le cadre n'existe PAS encore : c'est la fenêtre de la course.
	const ouvert = page.getByTestId('inbox-message-ouvert')
	await expect(ouvert.getByTestId('corps-preparation')).toBeVisible()
	await expect(page.getByTestId('inbox-corps-cadre')).toHaveCount(0)
	await consommerTraceCadreIsoleApresRendu(page)
	await expect(page.getByTestId('inbox-corps-cadre')).toBeVisible()
})
