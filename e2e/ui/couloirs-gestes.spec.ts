// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : les gestes de l'écran sur les couloirs du board, dans l'application réelle — créer par règle
//           (avec son aperçu) et par sélection, ajouter (l'exclusivité dite avant le geste), sortir, modifier, monter, descendre, supprimer,
//           importer (et le conflit), retirer d'un channel, supprimer pour tous les channels
// @verifies CRM-130 (docs/BACKLOG.md) — tranche T4 : ces preuves travaillent sur un channel JETABLE, plus sur « Maintenance » (docs/SPEC-seed.md §59.4)
// @verifies docs/SPEC-couloirs.md §7.1 à §7.6 (la barre du board, le menu d'une bande, le formulaire, le mode sélection, l'import, la
//           confirmation, les refus traduits), §8 (qui lit, qui écrit : la base tranche — l'écran éteint, la requête directe est refusée) ;
//           docs/DESIGN_SYSTEM.md §5.119, §7 (paliers), §8 (clavier) ; CLAUDE.md §10 (refus par requête directe, jetons réels), §16 (captures)
//
// Les gestes ÉCRIVENT : créer, importer, placer des affaires dans un couloir manuel (l'exclusivité en retire d'un autre). Ils ne touchent donc jamais le channel
// « Couloirs » du jeu, que le manuel et `scripts/verify-couloirs.sh` constatent tel quel : chaque test crée un channel JETABLE de `studio-web` (six affaires sur
// trois étapes, `e2e/ui/couloirs-jetable.ts`) et le retire à la fin avec ses affaires et ses couloirs (préfixe « ZZ 130 »). Les couloirs de la preuve sont créés par les FONCTIONS de la base,
// comme l'application les emploie ; les gestes passent par l'interface ; l'effet est relu en base, par les mêmes fonctions que l'écran (`board_lanes`,
// `board_lane_assignment`).
// *Révisé par `CRM-130` T4 (décision 1069)* : la preuve travaillait sur « Maintenance », sous le verrou de campagne et sous des noms préfixés (décision 1033) ; le jeu
// existe, et le §59.4 prescrit le channel jetable pour ce qui écrit.

import type { APIRequestContext, Locator, Page } from '@playwright/test'
import { PALIERS, capturer } from './captures'
import { autoriserErreursConsole, connecterAvecLeLabs, ERREUR_RESSOURCE_HTTP, expect, test } from './fixtures'
import { URL_API, enTetesAuthentifies, enTetesService, jetonDe } from '../api/jetons'
import { creerLeSecondChannelJetable, creerLesChannelsJetables, ESPACE, PREFIXE_COULOIRS, retirerLesChannelsJetables, type ChannelJetable } from './couloirs-jetable'

const UNITE = 'CRM-130'
const TRACK_CONSEIL = '5eed0000-0000-4000-8000-000000000021'
const PREFIXE = PREFIXE_COULOIRS
const ADMIN = 'admin@p2enjoy.test'
const DRISS = 'bizdev@p2enjoy.test'
const FARIDA = 'viewer@p2enjoy.test'

/** Le channel jetable du test en cours (créé avant chaque test, retiré après) et, pour un seul scénario, un second channel vide du même track. */
let canal: ChannelJetable
let second: ChannelJetable

/**
 * `board_lanes` et `board_lane_assignment` évaluent chaque règle pour chaque rattachement, sous la RLS de la personne : mesuré à ≈ 3 s par lecture sur « Maintenance » (28 affaires,
 * un couloir de règle) avant la migration 0210 (INC-381, lecture par ensemble). Le channel jetable ne porte que six affaires ; le délai large reste la garde des
 * machines lentes, non une attente sur laquelle la preuve compterait.
 */
const DELAI_LECTURE = { timeout: 30_000 }

const json = (jeton: string) => ({ ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' })
const rpc = (nom: string) => `${URL_API}/rest/v1/rpc/${nom}`

type Rattachement = { id: string; current_step_id: string; title: string }
type LigneCouloir = { lane_id: string; name: string; kind: string; scope: string; position: number; member_count: number; channel_count: number }

/** Les rattachements actifs du channel jetable que le board montre (hors sommeil), par étape : de quoi garnir des couloirs. */
async function lireRattachements(request: APIRequestContext, jeton: string): Promise<Rattachement[]> {
	const lus = await request.get(
		`${URL_API}/rest/v1/card_placements?channel_id=eq.${canal.id}&archived_at=is.null&snoozed_until=is.null&select=id,current_step_id,cards!inner(title)`,
		{ headers: enTetesAuthentifies(jeton) },
	)
	expect(lus.status()).toBe(200)
	return ((await lus.json()) as { id: string; current_step_id: string; cards: { title: string } }[]).map((p) => ({
		id: p.id,
		current_step_id: p.current_step_id,
		title: p.cards.title,
	}))
}

async function creerCouloir(request: APIRequestContext, jeton: string, donnees: Record<string, unknown>): Promise<string> {
	const reponse = await request.post(rpc('lane_create'), { headers: json(jeton), data: donnees })
	expect(reponse.status(), await reponse.text()).toBe(200)
	return (await reponse.json()) as string
}

async function appeler(request: APIRequestContext, jeton: string, nom: string, donnees: Record<string, unknown>) {
	return request.post(rpc(nom), { headers: json(jeton), data: donnees })
}

async function lireCouloirs(request: APIRequestContext, jeton: string): Promise<LigneCouloir[]> {
	const lus = await appeler(request, jeton, 'board_lanes', { p_channel: canal.id })
	expect(lus.status()).toBe(200)
	return (await lus.json()) as LigneCouloir[]
}

async function lireAffectation(request: APIRequestContext, jeton: string): Promise<Map<string, string | null>> {
	const lus = await appeler(request, jeton, 'board_lane_assignment', { p_channel: canal.id })
	expect(lus.status()).toBe(200)
	return new Map(((await lus.json()) as { placement_id: string; lane_id: string | null }[]).map((l) => [l.placement_id, l.lane_id]))
}

async function ouvrirBoard(page: Page, compte: string, adresse = canal.adresse) {
	await connecterAvecLeLabs(page, compte)
	await page.goto(adresse)
	await expect(page.getByTestId('board')).toBeVisible()
	await expect(page.getByRole('button', { name: 'Couloirs', exact: true })).toBeVisible()
}

const bande = (page: Page, id: string): Locator => page.locator(`[data-testid="bande"][data-couloir="${id}"]`)
const nomDeBande = (page: Page, nom: string): Locator => page.getByTestId('bande').filter({ has: page.getByTestId('bande-nom').filter({ hasText: nom }) })

async function ouvrirMenu(page: Page, nomBouton: string | RegExp) {
	await page.getByRole('button', { name: nomBouton, exact: typeof nomBouton === 'string' }).click()
	await expect(page.getByRole('menu')).toBeVisible()
}

async function choisir(page: Page, ligne: string) {
	await page.getByRole('menuitem', { name: ligne }).click()
}

/** Un champ par son libellé EXACT : « Étape » seul, jamais « Étapes du board ». */
const champ = (page: Page, libelle: string): Locator => page.getByLabel(libelle, { exact: true })

const annonce = (page: Page, texte: string | RegExp): Locator => page.getByRole('status').filter({ hasText: texte })

test.describe('les gestes de l’écran sur les couloirs', () => {
	test.beforeEach(async ({ request }) => {
		;({ principal: canal } = await creerLesChannelsJetables(request))
	})

	test.afterEach(async ({ request }) => {
		await retirerLesChannelsJetables(request)
	})

	test('à la souris : créer un couloir par règle, avec son aperçu égal à celui de la base, puis le modifier', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		const parEtape = new Map<string, number>()
		for (const p of placements) parEtape.set(p.current_step_id, (parEtape.get(p.current_step_id) ?? 0) + 1)
		const [etape, attendu] = [...parEtape.entries()].sort((a, b) => b[1] - a[1])[0]!
		await ouvrirBoard(page, ADMIN)

		await ouvrirMenu(page, 'Couloirs')
		await expect(page.getByRole('menuitem')).toHaveText(['Nouveau couloir par règle…', 'Nouveau couloir par sélection…', 'Importer un couloir…'])
		await choisir(page, 'Nouveau couloir par règle…')
		const formulaire = page.getByTestId('formulaire-couloir')
		await expect(formulaire).toBeVisible()
		await expect(champ(page, 'Nom')).toBeFocused()

		// La règle vide est refusée dès l'écran, avec son motif.
		await champ(page, 'Nom').fill(`${PREFIXE} À relancer`)
		await expect(page.getByTestId('couloir-regle-vide')).toBeVisible()
		await expect(page.getByTestId('enregistrer-couloir')).toBeDisabled()

		await champ(page, 'Étape').selectOption(etape)
		await expect(page.getByTestId('couloir-regle-vide')).toHaveCount(0)
		// L'aperçu dit ce que la base compte : le même nombre que `lane_rule_preview`, relu directement.
		const direct = await appeler(request, camille, 'lane_rule_preview', { p_channel: canal.id, p_rule: { step_id: etape } })
		const nombre = Number(await direct.json())
		expect(nombre).toBeGreaterThanOrEqual(attendu)
		await expect(page.getByTestId('couloir-apercu')).toHaveText(nombre === 1 ? 'Cette règle retient 1 affaire de ce channel.' : `Cette règle retient ${nombre} affaires de ce channel.`)

		await page.getByTestId('enregistrer-couloir').click()
		await expect(formulaire).toHaveCount(0)
		const creee = nomDeBande(page, `${PREFIXE} À relancer`)
		await expect(creee).toBeVisible()
		// Le board masque les affaires en sommeil : la bande compte ce qu'il montre, la base ce que la règle retient.
		await expect(creee.getByTestId('bande-nombre')).toHaveText(attendu === 1 ? '1 affaire' : `${attendu} affaires`)
		await expect(annonce(page, /Couloir «\s*ZZ 130 À relancer\s*» créé/)).toBeVisible()
		await expect(page.getByRole('button', { name: 'Couloirs', exact: true })).toBeFocused()
		const lu = (await lireCouloirs(request, camille)).find((l) => l.name === `${PREFIXE} À relancer`)
		expect(lu).toMatchObject({ kind: 'rule', scope: 'channel', member_count: nombre })

		// Le modifier : le formulaire se pré-remplit de la règle enregistrée ; sans changement, « Enregistrer » reste éteint.
		await creee.getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Modifier…')
		await expect(champ(page, 'Étape')).toHaveValue(etape)
		await expect(page.getByTestId('enregistrer-couloir')).toBeDisabled()
		await champ(page, 'Nom').fill(`${PREFIXE} À relancer vite`)
		await expect(page.getByTestId('enregistrer-couloir')).toBeEnabled()
		await page.getByTestId('enregistrer-couloir').click()
		await expect(nomDeBande(page, `${PREFIXE} À relancer vite`)).toBeVisible()
		expect((await lireCouloirs(request, camille)).some((l) => l.name === `${PREFIXE} À relancer vite`)).toBe(true)
	})

	test('à la souris : un nom déjà pris s’écrit sous le formulaire, la saisie est conservée', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'rule', p_name: `${PREFIXE} Doublon`, p_rule: { step_id: placements[0]!.current_step_id } })
		await ouvrirBoard(page, ADMIN)
		await ouvrirMenu(page, 'Couloirs')
		await choisir(page, 'Nouveau couloir par règle…')
		await champ(page, 'Nom').fill(`${PREFIXE} Doublon`)
		await champ(page, 'Étape').selectOption(placements[0]!.current_step_id)
		await page.getByTestId('enregistrer-couloir').click()
		const refus = page.getByTestId('refus-couloir')
		await expect(refus).toHaveText('Un couloir porte déjà ce nom.')
		// Le refus est celui de la base (`23505`, rendu en 409) : la console du navigateur le journalise, la preuve le vérifie.
		autoriserErreursConsole(page, [ERREUR_RESSOURCE_HTTP[409]])
		await expect(refus).toHaveAttribute('role', 'alert')
		await expect(champ(page, 'Nom')).toHaveValue(`${PREFIXE} Doublon`)
		await expect(champ(page, 'Étape')).toHaveValue(placements[0]!.current_step_id)
		await expect(champ(page, 'Nom')).toBeFocused()
	})

	test('à la souris : créer par sélection, ajouter avec l’exclusivité dite avant le geste, puis sortir', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		const [a, b, c] = placements
		expect(placements.length).toBeGreaterThanOrEqual(3)
		const m1 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} M1`, p_placements: [a!.id, b!.id] })
		await ouvrirBoard(page, ADMIN)

		// Créer par sélection : une case sous la carte, la barre dit le compte et l'exclusivité.
		await ouvrirMenu(page, 'Couloirs')
		await choisir(page, 'Nouveau couloir par sélection…')
		const barre = page.getByRole('region', { name: 'Sélection d’affaires' })
		await expect(barre).toBeVisible()
		await expect(page.getByTestId('case-selection')).toHaveCount(placements.length)
		await expect(barre.getByTestId('selection-vide')).toHaveText('Le couloir sera créé vide.')
		await expect(champ(page, 'Nom')).toBeFocused()
		// Le glisser-déposer d'étape est suspendu pendant la sélection.
		await expect(page.getByTestId('carte-card').first()).toHaveAttribute('draggable', 'false')
		await page.getByRole('checkbox', { name: new RegExp(`Sélectionner «\\s*${escapeRegex(c!.title)}\\s*»`) }).check()
		await expect(barre.getByTestId('selection-compte')).toHaveText('1 affaire sélectionnée')
		await expect(barre.getByTestId('selection-exclusivite')).toHaveCount(0)
		await page.getByRole('checkbox', { name: new RegExp(`Sélectionner «\\s*${escapeRegex(a!.title)}\\s*»`) }).check()
		// `a` est dans « M1 » (manuel) : il quittera ce couloir.
		await expect(barre.getByTestId('selection-exclusivite')).toHaveText('1 de ces affaires quittera son couloir actuel.')
		await champ(page, 'Nom').fill(`${PREFIXE} M2`)
		await barre.getByRole('button', { name: 'Créer le couloir' }).click()
		await expect(barre).toHaveCount(0)
		const m2band = nomDeBande(page, `${PREFIXE} M2`)
		await expect(m2band.getByTestId('bande-nombre')).toHaveText('2 affaires')
		await expect(annonce(page, /créé avec 2 affaires/)).toBeVisible()
		let affectation = await lireAffectation(request, camille)
		const m2 = (await lireCouloirs(request, camille)).find((l) => l.name === `${PREFIXE} M2`)!.lane_id
		expect([affectation.get(a!.id), affectation.get(c!.id), affectation.get(b!.id)]).toEqual([m2, m2, m1])
		await expect(bande(page, m1).getByTestId('bande-nombre')).toHaveText('1 affaire')

		// Ajouter à M1 : `b` y est déjà (cochée, éteinte, « Déjà dans ce couloir »), `a` quitte M2.
		await bande(page, m1).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Ajouter des affaires…')
		const dejaLa = page.getByRole('checkbox', { name: 'Déjà dans ce couloir' })
		await expect(dejaLa).toBeChecked()
		await expect(dejaLa).toBeDisabled()
		await page.getByRole('checkbox', { name: new RegExp(`Sélectionner «\\s*${escapeRegex(a!.title)}\\s*»`) }).check()
		await expect(page.getByTestId('selection-exclusivite')).toHaveText('1 de ces affaires quittera son couloir actuel.')
		await page.getByTestId('selection-confirmer').click()
		await expect(page.getByTestId('barre-selection')).toHaveCount(0)
		await expect(annonce(page, /1 affaire ajoutée au couloir/)).toBeVisible()
		affectation = await lireAffectation(request, camille)
		expect([affectation.get(a!.id), affectation.get(b!.id), affectation.get(c!.id)]).toEqual([m1, m1, m2])
		await expect(bande(page, m1).getByTestId('bande-nombre')).toHaveText('2 affaires')
		await expect(bande(page, m2).getByTestId('bande-nombre')).toHaveText('1 affaire')

		// Sortir : seules les cartes du couloir portent une case ; `lane_unplace` ne nomme aucun couloir.
		await bande(page, m1).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Sortir des affaires…')
		await expect(page.getByTestId('case-selection')).toHaveCount(2)
		await page.getByRole('checkbox', { name: new RegExp(`Sélectionner «\\s*${escapeRegex(a!.title)}\\s*»`) }).check()
		await page.getByTestId('selection-confirmer').click()
		await expect(annonce(page, /1 affaire sortie du couloir/)).toBeVisible()
		affectation = await lireAffectation(request, camille)
		expect(affectation.get(a!.id)).toBeNull()
		await expect(page.getByTestId('bande-hors-couloir').getByRole('link', { name: a!.title })).toBeVisible()
	})

	test('à la souris : monter, descendre, puis supprimer avec confirmation', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		const etape = placements[0]!.current_step_id
		const l1 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'rule', p_name: `${PREFIXE} A`, p_rule: { step_id: etape } })
		const l2 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} B` })
		const l3 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} C` })
		await ouvrirBoard(page, ADMIN)
		const ordre = async () => (await lireCouloirs(request, camille)).filter((l) => l.name.startsWith(PREFIXE)).sort((x, y) => x.position - y.position).map((l) => l.lane_id)
		const ordreEcran = async () => page.getByTestId('bande').evaluateAll((noeuds) => noeuds.map((n) => n.getAttribute('data-couloir')))
		expect(await ordre()).toEqual([l1, l2, l3])

		// « Monter » C : juste avant B.
		await bande(page, l3).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Monter')
		await expect(annonce(page, /monté, position 2 sur 3/)).toBeVisible()
		await expect.poll(ordre, DELAI_LECTURE).toEqual([l1, l3, l2])
		await expect.poll(ordreEcran, DELAI_LECTURE).toEqual([l1, l3, l2])
		// Le premier ne monte pas : la ligne reste, éteinte.
		await bande(page, l1).getByRole('button', { name: /Actions du couloir/ }).click()
		await expect(page.getByRole('menuitem', { name: 'Monter' })).toHaveAttribute('aria-disabled', 'true')
		await page.keyboard.press('Escape')

		// « Descendre » A : juste après C.
		await bande(page, l1).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Descendre')
		await expect.poll(ordre, DELAI_LECTURE).toEqual([l3, l1, l2])
		await expect.poll(ordreEcran, DELAI_LECTURE).toEqual([l3, l1, l2])

		// Supprimer B : la confirmation dit ce que le geste fait, puis la bande disparaît.
		await bande(page, l2).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Supprimer…')
		const confirmation = page.getByTestId('confirmation-archivage')
		await expect(confirmation).toContainText(/Supprimer le couloir «\s*ZZ 130 B\s*» \?/)
		await expect(confirmation).toContainText('Les affaires ne sont pas touchées')
		await expect(confirmation.getByRole('button', { name: 'Supprimer' })).toBeFocused()
		await confirmation.getByRole('button', { name: 'Supprimer' }).click()
		await expect(bande(page, l2)).toHaveCount(0)
		await expect(annonce(page, /supprimé/)).toBeVisible()
		expect((await lireCouloirs(request, camille)).some((l) => l.lane_id === l2)).toBe(false)
	})

	test('à la souris : importer un couloir du track, le retirer sans confirmation, puis le supprimer pour tous les channels', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		const piste = await request.get(`${URL_API}/rest/v1/tracks?slug=eq.studio-web&select=id`, { headers: enTetesAuthentifies(camille) })
		const idTrack = ((await piste.json()) as { id: string }[])[0]!.id
		const general = await creerCouloir(request, camille, { p_scope: 'track', p_target: idTrack, p_kind: 'rule', p_name: `${PREFIXE} Du track`, p_rule: { step_id: placements[0]!.current_step_id } })
		await ouvrirBoard(page, ADMIN)

		await ouvrirMenu(page, 'Couloirs')
		await choisir(page, 'Importer un couloir…')
		const ligne = page.getByTestId('ligne-import-couloir').filter({ hasText: `${PREFIXE} Du track` })
		await expect(ligne).toBeVisible()
		await expect(ligne).toContainText('Par règle')
		await expect(ligne).toContainText('Du track')
		await expect(ligne).toContainText('Utilisé dans aucun channel')
		await ligne.getByRole('button', { name: 'Importer' }).click()
		await expect(page.getByTestId('import-couloir')).toHaveCount(0)
		await expect(annonce(page, /importé/)).toBeVisible()
		const importee = bande(page, general)
		await expect(importee).toBeVisible()
		await expect(importee.getByTestId('bande-importe')).toBeVisible()

		// « Retirer de ce channel » : aucune confirmation ; le couloir reste défini ailleurs.
		await importee.getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Retirer de ce channel')
		await expect(bande(page, general)).toHaveCount(0)
		await expect(page.getByTestId('confirmation-archivage')).toHaveCount(0)
		await expect(annonce(page, /retiré de ce channel/)).toBeVisible()
		const survivant = await request.get(`${URL_API}/rest/v1/lanes?id=eq.${general}&select=id`, { headers: enTetesService() })
		expect(await survivant.json()).toHaveLength(1)

		// Réimporté, puis « Supprimer pour tous les channels » : la confirmation nomme le nombre de channels.
		const relie = await appeler(request, camille, 'lane_import', { p_channel: canal.id, p_lane: general })
		expect(relie.status()).toBe(204)
		await page.reload()
		await bande(page, general).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Supprimer pour tous les channels…')
		const confirmation = page.getByTestId('confirmation-archivage')
		await expect(confirmation).toContainText(/Supprimer le couloir «\s*ZZ 130 Du track\s*» pour tous les channels \?/)
		await expect(confirmation).toContainText('Ce couloir est utilisé par 1 channel')
		await confirmation.getByRole('button', { name: 'Supprimer' }).click()
		await expect(bande(page, general)).toHaveCount(0)
		const disparu = await request.get(`${URL_API}/rest/v1/lanes?id=eq.${general}&select=id`, { headers: enTetesService() })
		expect(await disparu.json()).toHaveLength(0)
	})

	test('à la souris : supprimer pour tous les channels nomme DEUX channels, et les deux bandes disparaissent (revue de 7a, F5)', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		const piste = await request.get(`${URL_API}/rest/v1/tracks?slug=eq.studio-web&select=id`, { headers: enTetesAuthentifies(camille) })
		const idTrack = ((await piste.json()) as { id: string }[])[0]!.id
		const general = await creerCouloir(request, camille, { p_scope: 'track', p_target: idTrack, p_kind: 'rule', p_name: `${PREFIXE} Pour deux`, p_rule: { step_id: placements[0]!.current_step_id } })
		// Le même couloir de track, dans le channel jetable ET dans un second channel jetable du même track (`studio-web`), retiré avec lui.
		second = await creerLeSecondChannelJetable(request)
		for (const channel of [canal.id, second.id]) expect((await appeler(request, camille, 'lane_import', { p_channel: channel, p_lane: general })).status()).toBe(204)
		await ouvrirBoard(page, ADMIN)
		await bande(page, general).getByRole('button', { name: /Actions du couloir/ }).click()
		await choisir(page, 'Supprimer pour tous les channels…')
		const confirmation = page.getByTestId('confirmation-archivage')
		await expect(confirmation).toContainText('Ce couloir est utilisé par 2 channels. Le supprimer le retire de tous.')
		await confirmation.getByRole('button', { name: 'Supprimer' }).click()
		await expect(bande(page, general)).toHaveCount(0)
		const disparu = await request.get(`${URL_API}/rest/v1/lanes?id=eq.${general}&select=id`, { headers: enTetesService() })
		expect(await disparu.json()).toHaveLength(0)
		// Le second channel ne le montre plus non plus.
		await page.goto(second.adresse)
		await expect(page.getByTestId('board')).toBeVisible()
		await expect(bande(page, general)).toHaveCount(0)
	})

	test('à la souris : un import en conflit est refusé, le panneau reste ouvert et dit le nombre d’affaires', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const [q] = await lireRattachements(request, camille)
		// Le scénario de la base (pgTAP 0194, 82 à 87) : un couloir manuel général dont un membre est déjà rangé dans un autre couloir manuel du channel.
		const general = await creerCouloir(request, camille, { p_scope: 'workspace', p_target: ESPACE, p_kind: 'manual', p_name: `${PREFIXE} Général manuel` })
		expect((await appeler(request, camille, 'lane_import', { p_channel: canal.id, p_lane: general })).status()).toBe(204)
		expect((await appeler(request, camille, 'lane_place', { p_lane: general, p_placements: [q!.id] })).status()).toBe(200)
		expect((await appeler(request, camille, 'lane_unlink', { p_channel: canal.id, p_lane: general })).status()).toBe(204)
		await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} Local`, p_placements: [q!.id] })
		await ouvrirBoard(page, ADMIN)
		await ouvrirMenu(page, 'Couloirs')
		await choisir(page, 'Importer un couloir…')
		const ligne = page.getByTestId('ligne-import-couloir').filter({ hasText: `${PREFIXE} Général manuel` })
		await ligne.getByRole('button', { name: 'Importer' }).click()
		await expect(ligne.getByTestId('refus-import-couloir')).toHaveText('1 de ses affaires est déjà dans un autre couloir manuel de ce channel : l’import est refusé.')
		// Le refus est celui de la base (`22023`, rendu en 400) : la console du navigateur le journalise, la preuve le vérifie.
		autoriserErreursConsole(page, [ERREUR_RESSOURCE_HTTP[400]])
		await expect(page.getByTestId('import-couloir')).toBeVisible()
		await expect(bande(page, general)).toHaveCount(0)
		const liens = await request.get(`${URL_API}/rest/v1/channel_lanes?lane_id=eq.${general}&select=lane_id`, { headers: enTetesService() })
		expect(await liens.json()).toHaveLength(0)
	})

	test('au clavier : le bouton « Couloirs », le formulaire, le mode sélection par Espace, Échap à chaque niveau', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		await ouvrirBoard(page, ADMIN)
		const bouton = page.getByRole('button', { name: 'Couloirs', exact: true })
		await bouton.focus()
		await page.keyboard.press('Enter')
		await expect(page.getByRole('menu')).toBeVisible()
		await expect(page.getByRole('menuitem', { name: 'Nouveau couloir par règle…' })).toBeFocused()
		// Les flèches parcourent, Fin va au bout, Échap referme et rend le focus au bouton.
		await page.keyboard.press('ArrowDown')
		await expect(page.getByRole('menuitem', { name: 'Nouveau couloir par sélection…' })).toBeFocused()
		await page.keyboard.press('End')
		await expect(page.getByRole('menuitem', { name: 'Importer un couloir…' })).toBeFocused()
		await page.keyboard.press('Escape')
		await expect(page.getByRole('menu')).toHaveCount(0)
		await expect(bouton).toBeFocused()

		// Le formulaire : ouvert au clavier, le focus entre dans « Nom », Échap le ferme et rend le focus.
		await page.keyboard.press('ArrowDown')
		await page.keyboard.press('Enter')
		await expect(page.getByTestId('formulaire-couloir')).toBeVisible()
		await expect(champ(page, 'Nom')).toBeFocused()
		await page.keyboard.press('Escape')
		await expect(page.getByTestId('formulaire-couloir')).toHaveCount(0)
		await expect(bouton).toBeFocused()

		// Le mode sélection : par sélection, le focus entre dans « Nom » ; les cases sont natives, l'Espace coche ; Échap quitte le mode.
		await page.keyboard.press('ArrowDown')
		await page.keyboard.press('ArrowDown')
		await page.keyboard.press('Enter')
		await expect(page.getByRole('region', { name: 'Sélection d’affaires' })).toBeVisible()
		await expect(champ(page, 'Nom')).toBeFocused()
		const premiere = page.getByRole('checkbox', { name: new RegExp(`Sélectionner «\\s*${escapeRegex(placements[0]!.title)}\\s*»`) })
		await premiere.focus()
		await page.keyboard.press('Space')
		await expect(premiere).toBeChecked()
		await expect(page.getByTestId('selection-compte')).toHaveText('1 affaire sélectionnée')
		await page.keyboard.press('Escape')
		await expect(page.getByTestId('barre-selection')).toHaveCount(0)
		await expect(bouton).toBeFocused()
		// Rien n'a été écrit : aucun couloir n'est né.
		expect((await lireCouloirs(request, camille)).filter((l) => l.name.startsWith(PREFIXE))).toHaveLength(0)
	})

	test('au clavier : le menu d’une bande, la confirmation de suppression (Échap la referme), puis « Supprimer » à Entrée', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const l1 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} Clavier` })
		await ouvrirBoard(page, ADMIN)
		const menu = bande(page, l1).getByRole('button', { name: /Actions du couloir/ })
		await menu.focus()
		await page.keyboard.press('ArrowDown')
		await expect(page.getByRole('menuitem', { name: 'Modifier…' })).toBeFocused()
		await page.keyboard.press('End')
		await expect(page.getByRole('menuitem', { name: 'Supprimer…' })).toBeFocused()
		await page.keyboard.press('Enter')
		const confirmation = page.getByTestId('confirmation-archivage')
		await expect(confirmation.getByRole('button', { name: 'Supprimer' })).toBeFocused()
		await page.keyboard.press('Escape')
		await expect(confirmation).toHaveCount(0)
		await expect(menu).toBeFocused()
		expect((await lireCouloirs(request, camille)).some((l) => l.lane_id === l1)).toBe(true)
		// Rouvert, Entrée sur « Supprimer » supprime.
		await page.keyboard.press('ArrowDown')
		await page.keyboard.press('End')
		await page.keyboard.press('Enter')
		await page.keyboard.press('Enter')
		await expect(bande(page, l1)).toHaveCount(0)
		expect((await lireCouloirs(request, camille)).some((l) => l.lane_id === l1)).toBe(false)
	})

	test('refus d’autorisation : la lectrice et le business developer, par REQUÊTE DIRECTE avec leurs vrais jetons — et la même chose à l’écran', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const driss = await jetonDe(DRISS)
		const farida = await jetonDe(FARIDA)
		// Le business developer écrit les affaires de `studio-web` (comme celles du channel « Couloirs » du jeu, docs/SPEC-seed.md §59.2) : c'est là que le geste lui est offert.
		const general = await creerCouloir(request, camille, { p_scope: 'workspace', p_target: ESPACE, p_kind: 'rule', p_name: `${PREFIXE} Général`, p_rule: { search: 'a' } })
		expect((await appeler(request, camille, 'lane_import', { p_channel: canal.id, p_lane: general })).status()).toBe(204)

		// La lectrice ne crée rien : `42501`, jamais une réponse vide.
		const lectrice = await appeler(request, farida, 'lane_create', { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} de Farida` })
		expect(lectrice.status()).toBe(403)
		// Le business developer écrit les affaires du channel : un couloir de channel passe ; un couloir de track, d'espace — non.
		expect((await appeler(request, driss, 'lane_create', { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} de Driss` })).status()).toBe(200)
		for (const [portee, cible] of [['track', TRACK_CONSEIL], ['workspace', ESPACE]] as const) {
			const refus = await appeler(request, driss, 'lane_create', { p_scope: portee, p_target: cible, p_kind: 'manual', p_name: `${PREFIXE} général de Driss` })
			expect(refus.status(), `portée ${portee}`).toBe(403)
		}
		// … et il ne modifie ni ne supprime un couloir général.
		expect((await appeler(request, driss, 'lane_update', { p_lane: general, p_name: `${PREFIXE} Volé` })).status()).toBe(403)
		expect((await appeler(request, driss, 'lane_delete', { p_lane: general })).status()).toBe(403)
		const lus = await appeler(request, camille, 'board_lanes', { p_channel: canal.id })
		expect(((await lus.json()) as LigneCouloir[]).find((l) => l.lane_id === general)?.name).toBe(`${PREFIXE} Général`)

		// À l'écran : le business developer voit les commandes d'un couloir général ÉTEINTES, avec leur motif ; celles qu'il peut, ouvertes.
		await ouvrirBoard(page, DRISS, canal.adresse)
		await bande(page, general).getByRole('button', { name: /Actions du couloir/ }).click()
		await expect(page.getByRole('menuitem', { name: 'Modifier…' })).toHaveAttribute('aria-disabled', 'true')
		await expect(page.getByRole('menuitem', { name: 'Supprimer pour tous les channels…' })).toHaveAttribute('aria-disabled', 'true')
		await expect(page.getByRole('menuitem', { name: 'Retirer de ce channel' })).not.toHaveAttribute('aria-disabled', 'true')
		await expect(page.getByTestId('couloir-menu-motif')).toContainText('administrateurs de l’espace')
		await page.keyboard.press('Escape')
	})

	test('la lectrice : « Couloirs » s’ouvre, ses trois lignes sont éteintes avec le motif de lecture seule', async ({ page, request }) => {
		const camille = await jetonDe(ADMIN)
		const placements = await lireRattachements(request, camille)
		const l1 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'rule', p_name: `${PREFIXE} Lecture`, p_rule: { step_id: placements[0]!.current_step_id } })
		await ouvrirBoard(page, FARIDA)
		await ouvrirMenu(page, 'Couloirs')
		for (const l of await page.getByRole('menuitem').all()) await expect(l).toHaveAttribute('aria-disabled', 'true')
		await expect(page.getByTestId('couloirs-menu-motif')).toContainText('Vous consultez ce channel')
		// Playwright ne clique pas ce qui est `aria-disabled` : le clic est forcé, pour prouver que la ligne éteinte ne fait RIEN.
		await page.getByRole('menuitem', { name: 'Nouveau couloir par règle…' }).click({ force: true })
		await expect(page.getByTestId('formulaire-couloir')).toHaveCount(0)
		await page.keyboard.press('Escape')
		await bande(page, l1).getByRole('button', { name: /Actions du couloir/ }).click()
		for (const l of await page.getByRole('menuitem').all()) await expect(l).toHaveAttribute('aria-disabled', 'true')
	})

	for (const palier of PALIERS) {
		test(`palier ${palier.nom} : le menu ouvert, le formulaire avec son aperçu, la barre de sélection et la confirmation tiennent sans défilement horizontal de la page`, async ({ page, request }) => {
			const camille = await jetonDe(ADMIN)
			const placements = await lireRattachements(request, camille)
			const l1 = await creerCouloir(request, camille, { p_scope: 'channel', p_target: canal.id, p_kind: 'manual', p_name: `${PREFIXE} ${'très long nom de couloir '.repeat(3)}`.slice(0, 60).trim(), p_placements: placements.slice(0, 2).map((p) => p.id) })
			await page.setViewportSize({ width: palier.largeur, height: palier.hauteur })
			await connecterAvecLeLabs(page, ADMIN)
			await page.goto(canal.adresse)
			await expect(page.getByTestId('board')).toBeVisible()
			const sansDefilementHorizontal = async () =>
				expect(await page.evaluate(() => document.documentElement.scrollWidth <= document.documentElement.clientWidth)).toBe(true)

			await page.getByRole('button', { name: 'Couloirs', exact: true }).click()
			await expect(page.getByRole('menu')).toBeVisible()
			await capturer(page, `couloirs-menu-${palier.nom}`, UNITE)
			await sansDefilementHorizontal()
			await page.getByRole('menuitem', { name: 'Nouveau couloir par règle…' }).click()
			await champ(page, 'Nom').fill(`${PREFIXE} Aperçu`)
			await champ(page, 'Étape').selectOption(placements[0]!.current_step_id)
			await expect(page.getByTestId('couloir-apercu')).toContainText('Cette règle retient')
			await capturer(page, `couloirs-formulaire-${palier.nom}`, UNITE)
			await sansDefilementHorizontal()
			await page.keyboard.press('Escape')

			await page.getByRole('button', { name: 'Couloirs', exact: true }).click()
			await page.getByRole('menuitem', { name: 'Nouveau couloir par sélection…' }).click()
			await page.getByTestId('case-selection').first().check()
			// La barre est collée au bas de la FENÊTRE, quelle que soit la longueur du board : constaté sur la capture, un `sticky` restait au bas du contenu.
			await expect(page.getByTestId('barre-selection')).toBeInViewport({ ratio: 1 })
			await capturer(page, `couloirs-selection-${palier.nom}`, UNITE)
			await sansDefilementHorizontal()
			await page.keyboard.press('Escape')

			await bande(page, l1).getByRole('button', { name: /Actions du couloir/ }).click()
			await capturer(page, `couloirs-menu-bande-${palier.nom}`, UNITE)
			await page.getByRole('menuitem', { name: 'Supprimer…' }).click()
			await expect(page.getByTestId('confirmation-archivage')).toBeVisible()
			await capturer(page, `couloirs-confirmation-${palier.nom}`, UNITE)
			await sansDefilementHorizontal()
		})
	}
})

function escapeRegex(texte: string): string {
	return texte.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
}
