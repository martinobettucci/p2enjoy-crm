// @verifies CRM-112 (docs/BACKLOG.md) — tranche T8 : les images de la fiche attendent la mise en page de la partie commune
//           (docs/SPEC-seed.md §38)
// @spec CRM-117 (docs/BACKLOG.md) — tranche T4.5 : les images des chapitres 27 à 29 — l'onglet « À saisir », le temps
//       passé et le coût du personnel, les recettes et la rentabilité
// @spec docs/SPEC-manual.md §11.1, §11.2 ; docs/manual.md chapitres 27, 28, 29 ; docs/SPEC-costs.md (les coûts réels,
//       l'onglet « À saisir »), docs/SPEC-temps.md (la saisie, le rapport, le coût du personnel), docs/SPEC-recettes.md
// @spec CRM-126 (docs/BACKLOG.md) — tranche T2 : l'image « tableau » montre le tableau unique en balance par devise
// @spec CRM-111 (docs/BACKLOG.md) — tranche T5.2 : l'image « affaire-partagee » montre une affaire partagée dans
//       « Rentabilité » (docs/manual.md §29.3 ; docs/DESIGN_SYSTEM.md §5.60, « Une affaire partagée »), posée et retirée
//       par la vraie API comme celle du temps.
// @spec CRM-111 (docs/BACKLOG.md) — tranche T4.2 : l'image « rapport-partage » montre une saisie partagée entre deux
//       channels (docs/manual.md §28.4 ; docs/DESIGN_SYSTEM.md §5.54, « La saisie partagée »). Le seed n'a pas encore
//       d'affaire à deux rattachements (T8) : le scénario en pose une jetable par la vraie API, puis la retire.
//
// Les écrans sont lus sur le seed — le track « Studio web », l'affaire « Refonte intranet Ville de Lyon », la semaine et
// le mois que le seed remplit. Rien n'est saisi : les formulaires sont ouverts puis refermés, et une valeur hors borne
// est montrée sans être envoyée.
// *Révisé le 2026-11-21 (`CRM-161` T2.a, docs/SPEC-espace-courant.md §15.5, décision 51)* : les pages d'un espace sont sous
// le slug de l'espace (`/p2enjoy/…`) ; les adresses et leurs attentes suivent, sans changer ce que la preuve prouve.

import { expect, test } from '@playwright/test'
import { illustrer } from './illustrer'
import { ADMIN, CHANNEL_GRANDS_COMPTES, VIEWER, WORKFLOW_GLOBAL, WORKSPACE_SEED, connecterAvecLeLabs, poserAffaire, rest, service } from './outils'
import { enTetesAuthentifies, enTetesService, jetonDe } from '../api/jetons'

const A_SAISIR = 'l-onglet-a-saisir-renseigner-les-couts-reels-a-la-suite'
const TEMPS = 'le-temps-passe-et-le-cout-du-personnel'
const RECETTES = 'les-recettes-d-une-affaire-et-sa-rentabilite'
const FICHE = '/p2enjoy/tracks/studio-web/refonte/cards/5eed0000-0000-4000-8000-0000000000c4'

test('l’onglet « À saisir » d’un track', async ({ page }) => {
	await connecterAvecLeLabs(page, ADMIN)
	await page.goto('/p2enjoy/tracks/studio-web/couts?onglet=saisir')
	const ligne = page.getByTestId('couts-a-saisir-ligne').first()
	await expect(ligne).toBeVisible()
	await illustrer(page, { chapitre: A_SAISIR, section: null, nom: 'a-saisir', cibles: [], pleinePage: true })
	await illustrer(page, { chapitre: A_SAISIR, section: 'saisir-au-clavier', nom: 'une-ligne', cibles: [ligne] })
	await illustrer(page, { chapitre: A_SAISIR, section: 'le-compteur-de-l-onglet', nom: 'compteur', cibles: [page.getByTestId('onglet-couts-saisir')] })
	await illustrer(page, { chapitre: A_SAISIR, section: 'ce-que-cet-onglet-ne-fait-pas', nom: 'onglet-couts', cibles: [page.getByTestId('onglet-couts-track')] })
	await ligne.getByTestId('couts-a-saisir-champ').fill('douze')
	await ligne.getByTestId('couts-a-saisir-champ').press('Tab')
	const refus = ligne.getByText('Ce montant n’est pas un nombre.')
	if ((await refus.count()) > 0) await illustrer(page, { chapitre: A_SAISIR, section: 'ce-que-l-ecran-ecrit-quand-quelque-chose-ne-va-pas', nom: 'pas-un-nombre', cibles: [ligne] })
	await ligne.getByTestId('couts-a-saisir-champ').fill('')

})

// Un autre compte, une autre page : la session de l'administratrice ne se quitte pas au milieu d'un test.
test('l’onglet « À saisir » vu par une lectrice', async ({ page }) => {
	await connecterAvecLeLabs(page, VIEWER)
	await page.goto('/p2enjoy/tracks/studio-web/couts?onglet=saisir')
	await expect(page.getByTestId('onglet-couts-saisir')).toBeVisible()
	const lecture = page.getByTestId('couts-a-saisir-lecture-seule')
	if ((await lecture.count()) > 0) await illustrer(page, { chapitre: A_SAISIR, section: 'ce-que-vous-ne-pouvez-pas-modifier-reste-visible', nom: 'lecture-seule', cibles: [lecture] })
})

test('les réels d’une ligne de coût, dans la fiche', async ({ page }) => {
	await connecterAvecLeLabs(page, ADMIN)
	await page.goto(FICHE)
	// `CRM-112` T8 (docs/SPEC-seed.md §38) : la partie commune, au-dessus, se lit à part et décale la fiche en paraissant ;
	// l'image attend sa mise en page.
	await expect(page.getByTestId('bloc-champs-communs')).toBeVisible()
	const bloc = page.getByTestId('bloc-couts-card')
	await expect(bloc).toBeVisible()
	const bascule = bloc.getByTestId('cout-reels-bascule').first()
	if ((await bascule.count()) > 0) await bascule.click()
	await illustrer(page, { chapitre: A_SAISIR, section: 'les-reels-d-une-ligne-dans-la-fiche-d-une-affaire', nom: 'reels-d-une-ligne', cibles: [bloc] })
	const recettes = page.getByTestId('bloc-recettes-card')
	await illustrer(page, { chapitre: RECETTES, section: 'saisir-les-recettes-dans-la-fiche', nom: 'recettes', cibles: [recettes] })
	const rentabilite = page.getByTestId('bloc-rentabilite-card')
	await illustrer(page, { chapitre: RECETTES, section: 'la-rentabilite-d-une-affaire', nom: 'rentabilite-de-l-affaire', cibles: [rentabilite] })
	const temps = page.getByTestId('temps-card')
	// `CRM-112` T8 : la fiche, plus haute, laissait le bloc au bord de la fenêtre ; l'image le centre.
	await temps.evaluate((bloc) => bloc.scrollIntoView({ block: 'center' }))
	await illustrer(page, { chapitre: TEMPS, section: 'saisir-son-temps-depuis-la-fiche-d-une-affaire', nom: 'temps-dans-la-fiche', cibles: [temps] })
})

test('le temps : la semaine, le rapport, le coût du personnel', async ({ page }) => {
	await connecterAvecLeLabs(page, ADMIN)
	await page.goto('/temps')
	const matrice = page.getByTestId('temps-matrice')
	await expect(matrice).toBeVisible()
	await illustrer(page, { chapitre: TEMPS, section: null, nom: 'temps', cibles: [], pleinePage: true })
	// La semaine dépasse la fenêtre de 900 px : elle est agrandie le temps de cette image (comme au chapitre 9).
	await page.setViewportSize({ width: 1440, height: 1400 })
	await illustrer(page, { chapitre: TEMPS, section: 'saisir-sa-semaine', nom: 'semaine', cibles: [page.getByTestId('temps-semaine'), matrice] })
	await page.setViewportSize({ width: 1440, height: 900 })
	const pour = page.getByTestId('temps-saisir-pour')
	if ((await pour.count()) > 0) await illustrer(page, { chapitre: TEMPS, section: 'saisir-pour-quelqu-un-d-autre', nom: 'saisir-pour', cibles: [pour] })
	await page.goto('/temps?onglet=rapport')
	const rapport = page.getByTestId('temps-rapport')
	await expect(rapport).toBeVisible()
	// Le mois précédent, que le seed remplit : l'image montre aussi « Ce mois-ci », rendu hors du mois du jour (INC-333).
	await rapport.getByRole('button', { name: 'Mois précédent' }).click()
	await expect(rapport.getByRole('button', { name: 'Ce mois-ci' })).toBeVisible()
	await expect(rapport.getByText('Chargement en cours')).toHaveCount(0)
	await illustrer(page, { chapitre: TEMPS, section: 'le-rapport-mensuel', nom: 'rapport-mensuel', cibles: [rapport] })
	await page.goto('/p2enjoy/reglages/cout-personnel')
	const cout = page.getByTestId('cout-personnel')
	await expect(cout).toBeVisible()
	await illustrer(page, { chapitre: TEMPS, section: 'regler-le-cout-du-personnel', nom: 'cout-du-personnel', cibles: [cout] })
	await page.goto('/p2enjoy/tracks/studio-web/couts')
	const personnel = page.getByTestId('personnel-track').or(page.getByTestId('personnel-portee')).first()
	if ((await personnel.count()) > 0) await illustrer(page, { chapitre: TEMPS, section: 'le-cout-du-personnel-a-cote-des-couts', nom: 'cout-a-cote-des-couts', cibles: [personnel] })
})

test('le rapport : une saisie sur une affaire rattachée à deux channels', async ({ page, request }) => {
	const affaire = '5eed0000-0000-4000-8000-00000000f111'
	const camille = '5eed0000-0000-4000-8000-000000000011'
	// « Refonte de site », à l'étape initiale de son workflow, puis rattachée à « Grands comptes » par l'administratrice.
	await poserAffaire(request, {
		id: affaire,
		titre: 'Portail partagé des adhérents',
		channel: '5eed0000-0000-4000-8000-000000000034',
		workflow: WORKFLOW_GLOBAL,
		etape: '5eed0000-0000-4000-8000-000000000061',
	})
	try {
		const rattache = await request.post(rest('rpc/attach_card'), {
			headers: enTetesAuthentifies(await jetonDe(ADMIN)),
			data: { p_card: affaire, p_channel: CHANNEL_GRANDS_COMPTES },
		})
		expect(rattache.status(), await rattache.text()).toBe(200)
		await service(request, 'post', 'time_entries', [
			{ workspace_id: WORKSPACE_SEED, profile_id: camille, worked_on: '2099-05-04', minutes: 210, card_id: affaire },
		])
		await connecterAvecLeLabs(page, ADMIN)
		await page.goto('/temps?onglet=rapport&mois=2099-05')
		const section = page.getByTestId('temps-rapport-section')
		await expect(section.getByTestId('temps-partagee')).toHaveCount(2)
		await expect(section.getByTestId('temps-partagee-mention')).toBeVisible()
		// La section seule — le tableau et sa mention —, sans le titre du mois, que les données de preuve placent en 2099.
		await illustrer(page, { chapitre: TEMPS, section: 'le-rapport-mensuel', nom: 'rapport-partage', cibles: [section] })
	} finally {
		await request.delete(rest(`time_entries?card_id=eq.${affaire}`), { headers: enTetesService() })
		await request.delete(rest(`cards?id=eq.${affaire}`), { headers: enTetesService() })
	}
})

test('« Rentabilité » : une affaire rattachée à deux channels', async ({ page, request }) => {
	const affaire = '5eed0000-0000-4000-8000-00000000f112'
	await poserAffaire(request, {
		id: affaire,
		titre: 'Portail partagé des adhérents',
		channel: '5eed0000-0000-4000-8000-000000000034',
		workflow: WORKFLOW_GLOBAL,
		etape: '5eed0000-0000-4000-8000-000000000061',
	})
	try {
		await service(request, 'post', 'card_revenues', [{ card_id: affaire, label: 'Acompte', estimated_amount: 12000 }])
		const rattache = await request.post(rest('rpc/attach_card'), {
			headers: enTetesAuthentifies(await jetonDe(ADMIN)),
			data: { p_card: affaire, p_channel: '5eed0000-0000-4000-8000-000000000035' },
		})
		expect(rattache.status(), await rattache.text()).toBe(200)
		await connecterAvecLeLabs(page, ADMIN)
		await page.goto('/rentabilite?vue=prevu')
		const lignes = page.locator(`[data-testid="rentab-ligne-affaire"][data-card="${affaire}"]`)
		await expect(lignes).toHaveCount(2)
		await expect(page.getByTestId('rentab-partagee-mention')).toBeVisible()
		// Le track « Studio web » — sa ligne de sous-total, ses deux channels et l'affaire sous chacun.
		const studio = page.getByRole('row').filter({ has: page.getByRole('rowheader', { name: 'Sous-total Studio web' }) })
		await illustrer(page, {
			chapitre: RECETTES,
			section: 'l-ecran-rentabilite',
			nom: 'affaire-partagee',
			cibles: [studio, lignes.first(), lignes.last()],
		})
	} finally {
		await request.delete(rest(`cards?id=eq.${affaire}`), { headers: enTetesService() })
	}
})

test('l’écran « Rentabilité »', async ({ page }) => {
	await connecterAvecLeLabs(page, ADMIN)
	await page.goto('/rentabilite')
	// Un seul tableau, une balance par devise (CRM-126, docs/SPEC-recettes.md §6.3 révisé).
	const tableau = page.getByRole('region', { name: 'Rentabilité des affaires, une balance par devise' })
	await expect(tableau).toBeVisible()
	await page.setViewportSize({ width: 1440, height: 1400 })
	await illustrer(page, { chapitre: RECETTES, section: 'l-ecran-rentabilite', nom: 'tableau', cibles: [page.getByTestId('onglet-rentab-ensemble'), tableau] })
	await page.goto('/rentabilite?onglet=saisir')
	const champ = page.getByTestId('recette-saisir-champ').first()
	if ((await champ.count()) > 0)
		await illustrer(page, { chapitre: RECETTES, section: 'l-onglet-a-saisir', nom: 'a-saisir', cibles: [champ.locator('xpath=ancestor::tr[1]')] })
})
