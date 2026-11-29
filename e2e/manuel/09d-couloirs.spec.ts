// @spec CRM-130 (docs/BACKLOG.md) — tranche T4 : les images de la section « Les couloirs d'un tableau » du chapitre 9 « L'affaire »
// @spec docs/SPEC-manual.md §11.1, §11.2 (un générateur, jamais une capture à la main), §12 (la ligne de l'unité) ; docs/manual.md section 9.10 bis
// @spec docs/SPEC-couloirs.md §6 (le board), §7 (les gestes) ; docs/SPEC-seed.md §59 (le channel « Couloirs » de démonstration) ; docs/JOURNAL.md décision 1034
//
// Tout se joue sur le channel « Couloirs » du seed (dix affaires, quatre couloirs) et ne lit que : AUCUN couloir n'est créé, importé, replié,
// modifié ni supprimé ici — les formulaires et les confirmations sont ouverts pour être photographiés, puis fermés par Échap ; le seul état
// posé est celui du navigateur de la lectrice (« déplier pour sa session », `sessionStorage`), jamais celui de la base. L'import se montre sur
// « Maintenance », où le couloir « Prioritaires » (du track `studio-web`) n'est pas encore lié.

import { expect, test, type Locator, type Page } from '@playwright/test'
import { illustrer } from './illustrer'
import { ADMIN, VIEWER, connecterAvecLeLabs } from './outils'

const CHAPITRE = 'l-affaire-ce-qu-elle-porte-son-adresse-ses-deux-facons-de-disparaitre'
const SECTION = 'les-couloirs-d-un-tableau'
const COULOIRS = '/p2enjoy/tracks/studio-web/couloirs'
const MAINTENANCE = '/p2enjoy/tracks/studio-web/maintenance'

const bandeNommee = (page: Page, nom: string): Locator =>
	page.getByTestId('bande').filter({ has: page.getByTestId('bande-nom').filter({ hasText: nom }) })

async function ouvrirBoard(page: Page, compte: string, adresse: string, hauteur = 1100): Promise<void> {
	await page.setViewportSize({ width: 1440, height: hauteur })
	await connecterAvecLeLabs(page, compte)
	await page.goto(adresse)
	await expect(page.getByTestId('board')).toBeVisible()
	await expect(page.getByRole('button', { name: 'Couloirs', exact: true })).toBeVisible()
}

async function ouvrirMenuCouloirs(page: Page): Promise<Locator> {
	await page.getByRole('button', { name: 'Couloirs', exact: true }).click()
	const panneau = page.getByTestId('couloirs-menu-panneau')
	await expect(panneau).toBeVisible()
	return panneau
}

test('lire un tableau à couloirs : les bandes, « Hors couloir », le couloir importé et le couloir replié', async ({ page }) => {
	// Les bandes se suivent sur plusieurs écrans : la fenêtre est assez haute pour que les cibles d'une image tiennent ensemble.
	await ouvrirBoard(page, ADMIN, COULOIRS, 2200)
	await expect(page.getByTestId('bande')).toHaveCount(4)
	await expect(page.getByTestId('bande-hors-couloir')).toBeVisible()
	await illustrer(page, {
		chapitre: CHAPITRE,
		section: SECTION,
		nom: 'tableau-a-couloirs',
		cibles: [
			page.getByTestId('entete-colonnes'),
			page.getByTestId('bande-hors-couloir'),
			bandeNommee(page, 'À traiter cette semaine'),
			bandeNommee(page, 'Négociations'),
		],
	})
	await illustrer(page, {
		chapitre: CHAPITRE,
		section: SECTION,
		nom: 'couloir-importe-et-couloir-replie',
		cibles: [bandeNommee(page, 'Prioritaires'), bandeNommee(page, 'Silencieuses depuis 30 jours')],
	})
})

test('créer un couloir : le menu « Couloirs », le formulaire par règle, la sélection d’affaires', async ({ page }) => {
	await ouvrirBoard(page, ADMIN, COULOIRS)
	const panneau = await ouvrirMenuCouloirs(page)
	await illustrer(page, {
		chapitre: CHAPITRE,
		section: SECTION,
		nom: 'menu-couloirs',
		cibles: [page.getByRole('button', { name: 'Couloirs', exact: true }), panneau],
	})

	// Le formulaire par règle : une étape, et l'aperçu que la base compte. Rien n'est enregistré.
	await panneau.getByRole('menuitem', { name: 'Nouveau couloir par règle…' }).click()
	const formulaire = page.getByTestId('formulaire-couloir')
	await expect(formulaire).toBeVisible()
	await page.getByLabel('Nom', { exact: true }).fill('Négociations en cours')
	await page.getByLabel('Étape', { exact: true }).selectOption({ label: 'Négociation' })
	await expect(page.getByTestId('couloir-apercu')).toHaveText('Cette règle retient 3 affaires de ce channel.')
	await illustrer(page, { chapitre: CHAPITRE, section: SECTION, nom: 'formulaire-couloir-par-regle', cibles: [formulaire] })
	await page.keyboard.press('Escape')
	await expect(formulaire).toHaveCount(0)

	// Le mode sélection : deux cartes cochées, dont une déjà rangée à la main dans un autre couloir — l'exclusivité est dite avant le geste.
	await (await ouvrirMenuCouloirs(page)).getByRole('menuitem', { name: 'Nouveau couloir par sélection…' }).click()
	const barre = page.getByTestId('barre-selection')
	await expect(barre).toBeVisible()
	await page.getByRole('checkbox', { name: /Sélectionner «\s*Couloirs — Cerfrance, cadrage\s*»/ }).check()
	await page.getByRole('checkbox', { name: /Sélectionner «\s*Couloirs — Nordis, assistant\s*»/ }).check()
	await expect(page.getByTestId('selection-compte')).toHaveText('2 affaires sélectionnées')
	await expect(page.getByTestId('selection-exclusivite')).toHaveText('1 de ces affaires quittera son couloir actuel.')
	await illustrer(page, { chapitre: CHAPITRE, section: SECTION, nom: 'selection-d-affaires', cibles: [barre] })
	await page.keyboard.press('Escape')
	await expect(barre).toHaveCount(0)
})

test('importer un couloir : la liste de ce que le track offre, un geste par ligne', async ({ page }) => {
	await ouvrirBoard(page, ADMIN, MAINTENANCE)
	await (await ouvrirMenuCouloirs(page)).getByRole('menuitem', { name: 'Importer un couloir…' }).click()
	const panneau = page.getByTestId('import-couloir')
	await expect(panneau).toBeVisible()
	await expect(page.getByTestId('ligne-import-couloir').first()).toBeVisible()
	await illustrer(page, { chapitre: CHAPITRE, section: SECTION, nom: 'importer-un-couloir', cibles: [panneau] })
	await page.keyboard.press('Escape')
	await expect(panneau).toHaveCount(0)
})

test('le menu d’une bande : un couloir manuel, un couloir importé', async ({ page }) => {
	await ouvrirBoard(page, ADMIN, COULOIRS)
	for (const [nom, image] of [
		['À traiter cette semaine', 'menu-d-un-couloir-manuel'],
		['Prioritaires', 'menu-d-un-couloir-importe'],
	] as const) {
		const bouton = bandeNommee(page, nom).getByRole('button', { name: `Actions du couloir ${nom}` })
		await bouton.click()
		const panneau = page.getByTestId('couloir-menu-panneau')
		await expect(panneau).toBeVisible()
		await illustrer(page, { chapitre: CHAPITRE, section: SECTION, nom: image, cibles: [bouton, panneau] })
		await page.keyboard.press('Escape')
		await expect(panneau).toHaveCount(0)
	}
})

test('qui peut quoi : la lectrice voit les couloirs, déplie pour sa session, et le menu dit pourquoi il est éteint', async ({ page }) => {
	await ouvrirBoard(page, VIEWER, COULOIRS)
	await expect(page.getByTestId('bande')).toHaveCount(4)
	const silencieuses = bandeNommee(page, 'Silencieuses depuis 30 jours')
	await silencieuses.getByRole('button', { name: 'Déplier le couloir Silencieuses depuis 30 jours' }).click()
	await expect(silencieuses.getByTestId('bande-vide')).toBeVisible()
	await illustrer(page, { chapitre: CHAPITRE, section: SECTION, nom: 'couloir-vide-deplie-pour-la-session', cibles: [silencieuses] })
	const panneau = await ouvrirMenuCouloirs(page)
	await expect(page.getByTestId('couloirs-menu-motif')).toBeVisible()
	await illustrer(page, {
		chapitre: CHAPITRE,
		section: SECTION,
		nom: 'menu-couloirs-lecture-seule',
		cibles: [page.getByRole('button', { name: 'Couloirs', exact: true }), panneau],
	})
	await page.keyboard.press('Escape')
})
