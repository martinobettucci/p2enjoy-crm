// @verifies CRM-071 (docs/BACKLOG.md) — tranche T5 : garde révisée pour les contacts importés par le seed (décision 51)
// @verifies CRM-060 (docs/BACKLOG.md) — contacts et organisations, tranche 4 sous-tranche 4d
// @verifies docs/SPEC-contacts.md §13.1 (ce que la sous-tranche livre), §13.3 (les deux lectures),
//           §13.5 (cas a à d et f, éprouvés sur la pile réelle), §13.6 (le seed enrichi),
//           §13.7 (les autorisations, que l'écran ne calcule pas)
// @verifies docs/SPEC-form-composer.md §4 bis.3 (le moment de l'écriture), §4 bis.6 (les états),
//           §4 bis.7 (dictionnaire fermé des refus)
// @verifies docs/DESIGN_SYSTEM.md §5.22 (les deux sélecteurs), §7 (paliers) ; CLAUDE.md §16
// @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §13 — connexion par la vraie page du
//           SSO, fixture connecterAvecLeLabs (CRM-092 T5) : plus aucun mot de passe du CRM
// @verifies INC-395 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 », entrée INC-395) — le sélecteur reste « occupé » (`aria-busy`) tant que l'autorisation d'écrire n'est pas lue, liste arrivée ou non
//           (docs/SPEC-contacts.md §13.5 bis ; docs/DESIGN_SYSTEM.md §5.22 ; docs/JOURNAL.md décisions 1107 et 1109)
// @verifies INC-392 (docs/BACKLOG.md « Correctifs — INC-390, INC-391 et INC-392 ») — le scénario clavier attend que le sélecteur soit ACTIF, non seulement non occupé
//           (docs/SPEC-test-harness.md §3.28 (c) ; docs/INCONSISTENCY_REPORT.md INC-392 ; docs/JOURNAL.md décision 1103)
// @verifies CRM-093 (docs/BACKLOG.md) — le scénario de la lectrice révisé : la commande ou le champ refusé est inactif et cite son moti
//           f (docs/SPEC-droits-interface.md §3, §5)
//
// LE PARCOURS EST FAIT AU CLAVIER ET À LA SOURIS, comme un utilisateur réel : aucune fonction
// interne n'est appelée, et l'écriture passe par le sélecteur de l'écran.
//
// LE SEED EST RENDU INTACT, ET C'EST UNE CONTRAINTE (§13.9). Le seed pose `contact-principal` à
// Léo Marchand sur « Migration ERP Sogexia » ; le scénario d'écriture retient Élise Fabre, constate
// l'enregistrement, puis RÉTABLIT Léo par le même geste — le rétablissement n'est pas une commodité
// de test, c'est le même contrôle exercé une seconde fois. Un filet de sécurité en fin de fichier
// remet la valeur seedée si un scénario s'est interrompu entre les deux.

import {
	connecterAvecLeLabs,
	expect,
	test,
	type Page,
} from './fixtures'
import { CLE_SERVICE, URL_API } from '../api/jetons'
import { PALIERS, capturer } from './captures'

const UNITE = 'CRM-060'
const ADMIN = 'admin@p2enjoy.test'
const VIEWER = 'viewer@p2enjoy.test'

/** `Migration ERP Sogexia` : la seule affaire dont le seed renseigne les deux champs (§13.6). */
const AFFAIRE_ADMIN = {
	adresse: '/tracks/conseil-ia/grands-comptes/cards/5eed0000-0000-4000-8000-0000000000c2',
	titre: 'Migration ERP Sogexia',
}

/** L'affaire que la LECTRICE lit — son track lui est ouvert — et qu'elle ne peut pas écrire. */
const AFFAIRE_LECTRICE = {
	adresse: '/tracks/studio-web/refonte/cards/5eed0000-0000-4000-8000-0000000000c4',
	titre: 'Refonte intranet Ville de Lyon',
}

const CARD_ADMIN = '5eed0000-0000-4000-8000-0000000000c2'
const CHAMP_CONTACT = '5eed0000-0000-4000-8000-000000000088'
const CONTACT_LEO = '5eed0000-0000-4000-8000-000000000091'
const CONTACT_ELISE = '5eed0000-0000-4000-8000-000000000093'
const MEMBRE_DRISS = '5eed0000-0000-4000-8000-000000000012'

async function connecter(page: Page, email: string): Promise<void> {
	await connecterAvecLeLabs(page, email)
}

/**
 * Attend que le sélecteur ait REÇU sa liste.
 *
 * `aria-busy` est le signal du cas g, et c'est la seule condition d'attente honnête : tant qu'il
 * est posé, le contrôle n'offre rien à choisir. Attendre une option nommée reviendrait à supposer
 * l'issue de la lecture.
 */
async function selecteurPret(page: Page, cle: string, options: { readonly actif?: boolean } = {}) {
	const selecteur = page.getByTestId(`selecteur-${cle}`)
	await expect(selecteur).toBeVisible()
	await expect(selecteur).not.toHaveAttribute('aria-busy', 'true')
	// INC-392 — « prêt » n'est pas « actif » : le contrôle chargé reste `disabled` ~100 ms de plus, le temps que la lecture d'`ecriture_permise` revienne (mesuré : encore désactivé
	// à l'instant du « prêt » 6 fois sur 20). `focus()` sur un `select` désactivé est SANS EFFET : un scénario qui agit sur le contrôle demande `actif: true`, et attend ce que le produit
	// finit par rendre — jamais une durée. Les scénarios qui constatent un contrôle désactivé (la lectrice) ne le demandent pas.
	if (options.actif === true) await expect(selecteur).toBeEnabled()
	return selecteur
}

test.describe('sélecteurs de contact et de membre (docs/SPEC-contacts.md §13)', () => {
	test('les deux champs seedés rendent des NOMS, pas des identifiants — cas b', async ({ page }) => {
		await connecter(page, ADMIN)
		await page.goto(AFFAIRE_ADMIN.adresse)

		const contact = await selecteurPret(page, 'contact-principal')
		// LA VALEUR EST UN IDENTIFIANT, LE LIBELLÉ EST UN NOM : c'est tout l'objet de la
		// sous-tranche. L'organisation distingue deux homonymes (§13.3).
		await expect(contact).toHaveValue(CONTACT_LEO)
		await expect(contact.locator('option:checked')).toHaveText('Léo Marchand — Sogexia')

		const membre = await selecteurPret(page, 'referent-technique')
		await expect(membre).toHaveValue(MEMBRE_DRISS)
		await expect(membre.locator('option:checked')).toHaveText('Driss Lemoine')

		await page.getByTestId('formulaire-card').scrollIntoViewIfNeeded()
		await capturer(page, 'formulaire-selecteurs-1440', UNITE)
	})

	test('les listes offrent les contacts et les membres du workspace, et une option vide', async ({
		page,
	}) => {
		await connecter(page, ADMIN)
		await page.goto(AFFAIRE_ADMIN.adresse)

		const contact = await selecteurPret(page, 'contact-principal')
		// Trois contacts seedés, plus l'option vide du §4 bis.5 : elle est le moyen de VIDER.
		// Cinq depuis `CRM-072` T3 (décision 51) : l'option vide, et le contact anonymisé du seed parmi les quatre
		// contacts (docs/SPEC-seed.md §26). Douze depuis `CRM-071` T5 (décision 51) : les sept contacts que le seed importe
		// de son fichier de salon (§33).
		await expect(contact.locator('option')).toHaveCount(12)
		await expect(contact.locator('option', { hasText: '— Aucun choix —' })).toHaveCount(1)
		await expect(contact.locator('option', { hasText: 'Sophie Dupont' })).toHaveCount(1)

		const membre = await selecteurPret(page, 'referent-technique')
		await expect(membre.locator('option')).toHaveCount(4)
		await expect(membre.locator('option', { hasText: 'Camille Aubert' })).toHaveCount(1)
		await expect(membre.locator('option', { hasText: 'Farida Nowak' })).toHaveCount(1)

		await page.getByTestId('champ-contact-principal').scrollIntoViewIfNeeded()
		await capturer(page, 'formulaire-selecteurs-liste-1440', UNITE)
	})

	test('retenir un autre contact ENREGISTRE, et le choix survit au rechargement — cas c', async ({
		page,
	}) => {
		await connecter(page, ADMIN)
		await page.goto(AFFAIRE_ADMIN.adresse)

		const contact = await selecteurPret(page, 'contact-principal')
		await contact.selectOption(CONTACT_ELISE)
		// La mention d'état vit SOUS le champ (§5.7 ter), et la confirmation REMPLACE l'envoi.
		await expect(page.getByTestId('etat-contact-principal')).toHaveText('Enregistré')
		await page.getByTestId('champ-contact-principal').scrollIntoViewIfNeeded()
		await capturer(page, 'formulaire-selecteurs-enregistre-1440', UNITE)

		// LA BASE A RAISON, PAS L'ÉCRAN : le rechargement relit ce que le serveur porte.
		await page.reload()
		const relu = await selecteurPret(page, 'contact-principal')
		await expect(relu).toHaveValue(CONTACT_ELISE)
		await expect(relu.locator('option:checked')).toHaveText('Élise Fabre — Studio Meunier')

		// LE SEED EST RÉTABLI PAR LE MÊME GESTE, et non par une requête de service.
		await relu.selectOption(CONTACT_LEO)
		await expect(page.getByTestId('etat-contact-principal')).toHaveText('Enregistré')
		await page.reload()
		await expect(await selecteurPret(page, 'contact-principal')).toHaveValue(CONTACT_LEO)
	})

	test('le parcours tient au CLAVIER, sans souris — §8', async ({ page }) => {
		await connecter(page, ADMIN)
		await page.goto(AFFAIRE_ADMIN.adresse)

		const membre = await selecteurPret(page, 'referent-technique', { actif: true })
		await membre.focus()
		await expect(membre).toBeFocused()
		// `selectOption` au clavier : la valeur est arrêtée par la plateforme, l'écriture part au
		// changement (§4 bis.3). Le contrôle GARDE le focus — un contrôle désactivé le perdrait,
		// ce que le §5.7 ter interdit pendant l'envoi.
		await membre.selectOption('5eed0000-0000-4000-8000-000000000011')
		await expect(page.getByTestId('etat-referent-technique')).toHaveText('Enregistré')
		await expect(membre).toBeFocused()

		await membre.selectOption(MEMBRE_DRISS)
		await expect(page.getByTestId('etat-referent-technique')).toHaveText('Enregistré')
	})

	test('INC-395 — la liste arrivée, le sélecteur reste « occupé » tant que l’autorisation d’écrire n’est pas lue, puis devient actif', async ({
		page,
	}) => {
		await connecter(page, ADMIN)
		// LA LECTURE DE LA CAPACITÉ EST RETENUE par le test jusqu'à ce qu'il la libère : aucune durée supposée. C'est la requête de `lireEcriturePermise` — `cards?select=ecriture_permise`.
		let liberer: () => void = () => undefined
		const retenue = new Promise<void>((resoudre) => {
			liberer = resoudre
		})
		await page.route(
			(url) => url.pathname.endsWith('/rest/v1/cards') && url.searchParams.get('select') === 'ecriture_permise',
			async (route) => {
				await retenue
				await route.continue()
			},
		)
		const contactsLus = page.waitForResponse((reponse) => reponse.url().includes('/rest/v1/contacts') && reponse.status() === 200)
		await page.goto(AFFAIRE_ADMIN.adresse)
		await contactsLus
		// Deux images après l'arrivée de la liste : le rendu qui la porte est passé.
		await page.evaluate(() => new Promise<void>((resoudre) => requestAnimationFrame(() => requestAnimationFrame(() => resoudre()))))

		const selecteur = page.getByTestId('selecteur-contact-principal')
		await expect(selecteur).toBeVisible()
		// ROUGE avant `INC-395` : le contrôle était alors désactivé et NON occupé — aucun signal d'attente.
		await expect(selecteur).toBeDisabled()
		await expect(selecteur).toHaveAttribute('aria-busy', 'true')
		// L'état « occupé » est observé À L'ŒIL (CLAUDE.md §16) : la capture reste dans les sorties du scénario, jamais versionnée.
		await page.getByTestId('champ-contact-principal').scrollIntoViewIfNeeded()
		await page.screenshot({ path: test.info().outputPath('selecteur-occupe.jpg'), type: 'jpeg', quality: 85 })

		liberer()
		const pret = await selecteurPret(page, 'contact-principal')
		await expect(pret).toBeEnabled()
		await expect(pret).not.toHaveAttribute('aria-busy', 'true')
		await expect(pret.locator('option', { hasText: 'Léo Marchand' })).toHaveCount(1)
	})

	test('la LECTRICE voit les deux sélecteurs INACTIFS, qui citent le motif de l’affaire — cas f (CRM-093)', async ({
		page,
	}) => {
		await connecter(page, VIEWER)
		await page.goto(AFFAIRE_LECTRICE.adresse)

		// RÉVISÉ PAR `CRM-093` (docs/SPEC-droits-interface.md §3, §5 ; docs/DESIGN_SYSTEM.md §5.59) : la capacité
		// d'écrire sur l'affaire est rendue par la base ; un champ qu'on ne peut pas enregistrer est inactif, sa valeur
		// restant lisible, et cite le motif de la fiche. Le `403` reste prouvé hors interface, et sa traduction par la
		// preuve unitaire du formulaire.
		for (const cle of ['contact-principal', 'referent-technique']) {
			const selecteur = await selecteurPret(page, cle)
			await expect(selecteur).toBeDisabled()
			// Attendre l'état LU : pendant la lecture de la capacité, le champ est inactif sans citer le motif (§4).
			await expect(selecteur).toHaveAttribute('aria-describedby', /fiche-affaire-lecture-seule/)
			const cites = ((await selecteur.getAttribute('aria-describedby')) ?? '').split(' ')
			const textes = await Promise.all(cites.map((id) => page.locator(`[id="${id}"]`).textContent()))
			expect(textes.join(' '), `le sélecteur ${cle} cite le motif`).toContain('Vos droits ne vous permettent pas de la modifier')
		}

		await page.getByTestId('champ-contact-principal').scrollIntoViewIfNeeded()
		await capturer(page, 'formulaire-selecteurs-refus-1440', UNITE)
	})

	test('les quatre paliers rendent les sélecteurs sans débordement horizontal — §7', async ({
		page,
	}) => {
		await connecter(page, ADMIN)
		await page.goto(AFFAIRE_ADMIN.adresse)
		await selecteurPret(page, 'contact-principal')

		for (const palier of PALIERS) {
			await page.setViewportSize({ width: palier.largeur, height: palier.hauteur })
			await page.getByTestId('champ-contact-principal').scrollIntoViewIfNeeded()
			await expect(page.getByTestId('selecteur-contact-principal')).toBeVisible()
			const deborde = await page.evaluate(
				() => document.documentElement.scrollWidth > document.documentElement.clientWidth + 1,
			)
			expect(deborde, `la page défile horizontalement à ${palier.nom}`).toBe(false)
			await capturer(page, `formulaire-selecteurs-${palier.nom}`, UNITE)
		}
	})
})

/**
 * FILET DE SÉCURITÉ — le seed est un contrat maintenu (§13.9).
 *
 * Le scénario d'écriture rétablit lui-même la valeur seedée par le geste de l'écran ; s'il
 * s'interrompt entre les deux, `contact-principal` désignerait Élise et la campagne suivante
 * mesurerait un seed dérivé. Ce rétablissement emploie la clé de service, jamais l'interface : il
 * ne prouve rien et ne prétend rien prouver.
 */
test.afterAll(async ({ playwright }) => {
	const contexte = await playwright.request.newContext({ baseURL: URL_API })
	try {
		await contexte.patch(
			`/rest/v1/card_field_values?card_id=eq.${CARD_ADMIN}&field_id=eq.${CHAMP_CONTACT}`,
			{
				headers: {
					apikey: CLE_SERVICE,
					Authorization: `Bearer ${CLE_SERVICE}`,
					'Content-Type': 'application/json',
				},
				data: { value: CONTACT_LEO },
			},
		)
	} finally {
		await contexte.dispose()
	}
})
