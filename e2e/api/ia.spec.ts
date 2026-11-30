// @verifies CRM-097 (docs/BACKLOG.md) — tranche T1 : la fonction `ai` sur la pile réelle, aux jetons réels
// @verifies docs/SPEC-ia.md §2 (rien dans la configuration), §4 (mode dégradé), §8 (le serveur réel n'est
//           jamais appelé : chaque requête porte l'en-tête du simulateur), §11.1 à §11.4 (asynchrone, qui
//           écrit quoi, routes, verrou, échec) ; docs/SCHEMA.md §9 ter
// @verifies CLAUDE.md §10 (refus prouvés hors interface, avec les jetons réels du commercial et de la
//           lectrice), §15 (effets en base vérifiés)
//
// Tout part du seed et de ses comptes réels, connectés par LeLabs. Les suggestions créées portent un préfixe
// et sont retirées par la clé de service après chaque scénario, retrait CONSTATÉ.

import { expect, test, type APIRequestContext, type APIResponse } from '@playwright/test'
import { COMPTES_SEED, URL_API, enTetesAnonymes, enTetesAuthentifies, enTetesService, jetonDe } from './jetons'

const ADMIN = COMPTES_SEED[0]
const BIZDEV = COMPTES_SEED[1]
const VIEWER = COMPTES_SEED[2]
const ESPACE = '5eed0000-0000-4000-8000-000000000001'
const PREFIXE = 'Sonde 097'
const IA = `${URL_API}/functions/v1/ai`
const rest = (chemin: string) => `${URL_API}/rest/v1/${chemin}`
const FILTRE = `request=like.${encodeURIComponent(`${PREFIXE}*`)}`

type Revision = { number: number; origin: string; instruction: string; defects: { code: string }[]; proposal: Record<string, unknown> }
type Suggestion = { id: string; status: string; generating_since: string | null; last_error: string | null }

const simule = (enTetes: Record<string, string>, scenario: string) => ({ ...enTetes, 'x-ai-simulator': scenario })

/** Les lignes NDJSON du flux (docs/SPEC-ia.md §11.1) : l'identifiant d'abord, l'issue en dernier. */
async function flux(reponse: APIResponse): Promise<Record<string, unknown>[]> {
	expect(reponse.headers()['content-type']).toContain('application/x-ndjson')
	return (await reponse.text()).split('\n').filter((l) => l !== '').map((l) => JSON.parse(l) as Record<string, unknown>)
}
const idDe = async (reponse: APIResponse) => (await flux(reponse))[0]?.suggestion_id as string

async function lireService<T>(requete: APIRequestContext, chemin: string): Promise<T[]> {
	const reponse = await requete.get(rest(chemin), { headers: enTetesService() })
	expect(reponse.status(), chemin).toBe(200)
	return (await reponse.json()) as T[]
}

/** La suggestion, relue par la clé de service : l'effet réel, attendu jusqu'à la fin de la génération. */
async function generationFinie(requete: APIRequestContext, id: string): Promise<Suggestion> {
	await expect
		.poll(async () => (await lireService<Suggestion>(requete, `ai_suggestions?id=eq.${id}&select=generating_since`))[0]?.generating_since, {
			timeout: 20_000,
		})
		.toBeNull()
	return (await lireService<Suggestion>(requete, `ai_suggestions?id=eq.${id}&select=id,status,generating_since,last_error`))[0] as Suggestion
}

async function creer(requete: APIRequestContext, jeton: string, scenario: string, demande = `${PREFIXE} — un cycle de vente`) {
	return requete.post(`${IA}/suggestions`, {
		headers: simule(enTetesAuthentifies(jeton), scenario),
		data: { workspace_id: ESPACE, scope: 'workflow', request: demande },
	})
}

test.describe('L’assistant IA — la fonction `ai` (docs/SPEC-ia.md §11)', () => {
	test.afterEach(async ({ request }) => {
		await request.delete(rest(`ai_suggestions?${FILTRE}`), { headers: enTetesService() })
		expect(await lireService(request, `ai_suggestions?select=id&${FILTRE}`), 'aucune suggestion de sonde ne doit rester').toEqual([])
	})

	test('l’état : disponible avec le simulateur, clé refusée dite comme telle', async ({ request }) => {
		const disponible = await request.get(`${IA}/status`, { headers: simule(enTetesAnonymes(), 'valid') })
		expect(await disponible.json()).toEqual({ available: true, model: 'gemma4:e2b' })
		const refusee = await request.get(`${IA}/status`, { headers: simule(enTetesAnonymes(), 'key_rejected') })
		expect(await refusee.json()).toEqual({ available: false, reason: 'key_rejected', model: 'gemma4:e2b' })
	})

	test('l’administratrice demande : 202, puis une révision du modèle en base — clés normalisées, aucun workflow écrit', async ({ request }) => {
		const avant = (await lireService(request, `workflows?select=id&workspace_id=eq.${ESPACE}`)).length
		const reponse = await creer(request, await jetonDe(ADMIN.adresse), 'valid')
		expect(reponse.status(), await reponse.text()).toBe(202)
		const lignes = await flux(reponse)
		const id = lignes[0]?.suggestion_id as string
		expect(lignes.at(-1), 'la dernière ligne porte l’issue').toEqual({ outcome: 'revision', defects: 0 })

		const suggestion = await generationFinie(request, id)
		expect(suggestion).toMatchObject({ status: 'in_review', last_error: null })
		const [revision] = await lireService<Revision>(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=number,origin,instruction,defects,proposal`)
		expect(revision).toMatchObject({ number: 1, origin: 'ai', instruction: `${PREFIXE} — un cycle de vente`, defects: [] })
		expect(revision?.proposal).toMatchObject({ version: 2, workflow: { name: "Cycle d'une agence web" } })
		expect((revision?.proposal.steps as { node: string }[]).map((e) => e.node)).toEqual(['prise-de-contact', 'maquette', 'gagne-web', 'perdu-web'])
		// Rien dans la configuration avant « Accepter » (docs/SPEC-ia.md §2).
		expect((await lireService(request, `workflows?select=id&workspace_id=eq.${ESPACE}`)).length).toBe(avant)
	})

	test('une proposition incohérente est conservée avec ses défauts ; une sortie hors forme et une clé refusée sont des échecs nommés', async ({ request }) => {
		const jeton = await jetonDe(ADMIN.adresse)
		const incoherente = await idDe(await creer(request, jeton, 'inconsistent'))
		await generationFinie(request, incoherente)
		const [revision] = await lireService<Revision>(request, `ai_suggestion_revisions?suggestion_id=eq.${incoherente}&select=defects`)
		expect(revision?.defects.map((d) => d.code)).toEqual(['initial_step_count', 'transition_step_missing'])

		for (const [scenario, echec] of [['invalid', 'invalid_response'], ['key_rejected', 'key_rejected']] as const) {
			const id = await idDe(await creer(request, jeton, scenario))
			expect(await generationFinie(request, id), scenario).toMatchObject({ last_error: echec })
			expect(await lireService(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=id`), scenario).toEqual([])
		}
	})

	test('le commercial et la lectrice sont refusés PAR LA BASE (403), et rien n’est créé ; sans session, 401', async ({ request }) => {
		for (const compte of [BIZDEV, VIEWER]) {
			const reponse = await creer(request, await jetonDe(compte.adresse), 'valid', `${PREFIXE} — ${compte.role}`)
			expect(reponse.status(), compte.role).toBe(403)
		}
		expect(await lireService(request, `ai_suggestions?select=id&${FILTRE}`)).toEqual([])
		const anonyme = await request.post(`${IA}/suggestions`, {
			headers: simule(enTetesAnonymes(), 'valid'),
			data: { workspace_id: ESPACE, scope: 'workflow', request: `${PREFIXE} — anonyme` },
		})
		expect(anonyme.status()).toBe(401)
	})

	test('rectifier puis revoir : la correction de l’administratrice, puis une révision du modèle qui porte la consigne', async ({ request }) => {
		const jeton = await jetonDe(ADMIN.adresse)
		const id = await idDe(await creer(request, jeton, 'valid'))
		await generationFinie(request, id)
		const [premiere] = await lireService<Revision>(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=proposal`)

		// La correction s'écrit par PostgREST, sous la RLS, avec le jeton de l'administratrice.
		const correction = await request.post(rest('ai_suggestion_revisions'), {
			headers: { ...enTetesAuthentifies(jeton), prefer: 'return=minimal' },
			data: { suggestion_id: id, origin: 'correction', proposal: { ...premiere?.proposal, workflow: { name: 'Refonte corrigée' } } },
		})
		expect(correction.status(), await correction.text()).toBe(201)
		// Un client ne fait pas passer sa révision pour celle du modèle.
		const usurpation = await request.post(rest('ai_suggestion_revisions'), {
			headers: enTetesAuthentifies(jeton),
			data: { suggestion_id: id, origin: 'ai', proposal: { version: 2 } },
		})
		expect(usurpation.status()).toBe(403)

		const revue = await request.post(`${IA}/suggestions/${id}/review`, {
			headers: simule(enTetesAuthentifies(jeton), 'valid'),
			data: { instruction: 'Ajoute une étape de relance' },
		})
		expect(revue.status()).toBe(202)
		expect((await flux(revue)).at(-1)).toEqual({ outcome: 'revision', defects: 0 })
		await generationFinie(request, id)
		const revisions = await lireService<Revision>(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=number,origin,instruction&order=number`)
		expect(revisions.map((r) => `${r.number}:${r.origin}`)).toEqual(['1:ai', '2:correction', '3:ai'])
		expect(revisions[2]?.instruction).toBe('Ajoute une étape de relance')
	})

	test('une génération en vol refuse une seconde revue (409) ; une suggestion abandonnée est figée (409)', async ({ request }) => {
		const jeton = await jetonDe(ADMIN.adresse)
		const id = await idDe(await creer(request, jeton, 'valid'))
		await generationFinie(request, id)
		const revoir = () =>
			request.post(`${IA}/suggestions/${id}/review`, { headers: simule(enTetesAuthentifies(jeton), 'valid'), data: { instruction: 'Encore' } })

		// Le verrou posé par l'administratrice elle-même, comme le ferait une génération en vol.
		const verrou = await request.patch(rest(`ai_suggestions?id=eq.${id}`), {
			headers: enTetesAuthentifies(jeton),
			data: { generating_since: new Date().toISOString() },
		})
		expect(verrou.status()).toBe(204)
		const occupee = await revoir()
		expect([occupee.status(), await occupee.json()]).toEqual([409, { error: 'generation_in_progress' }])

		const abandon = await request.patch(rest(`ai_suggestions?id=eq.${id}`), {
			headers: enTetesAuthentifies(jeton),
			data: { status: 'abandoned' },
		})
		expect(abandon.status()).toBe(204)
		const figee = await revoir()
		expect([figee.status(), await figee.json()]).toEqual([409, { error: 'suggestion_frozen' }])

		// Accepter par une mise à jour est refusé : c'est un geste (T2).
		const id2 = await idDe(await creer(request, jeton, 'valid'))
		await generationFinie(request, id2)
		const acceptation = await request.patch(rest(`ai_suggestions?id=eq.${id2}`), {
			headers: enTetesAuthentifies(jeton),
			data: { status: 'accepted' },
		})
		expect(acceptation.status()).toBe(403)
	})

	test('la lectrice ne lit aucune suggestion ni révision, même existantes', async ({ request }) => {
		const id = await idDe(await creer(request, await jetonDe(ADMIN.adresse), 'valid'))
		await generationFinie(request, id)
		const jeton = await jetonDe(VIEWER.adresse)
		for (const chemin of [`ai_suggestions?id=eq.${id}&select=id`, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=id`]) {
			const reponse = await request.get(rest(chemin), { headers: enTetesAuthentifies(jeton) })
			expect([reponse.status(), await reponse.json()], chemin).toEqual([200, []])
		}
	})
})
