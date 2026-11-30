// @verifies CRM-113 (docs/BACKLOG.md) — tranche T1 : le libellé et la probabilité d'une étape, et les champs natifs,
//           sur la pile réelle, aux jetons réels
// @verifies docs/SPEC-ia.md §14.3 (l'étape porte `label` et `probability` ; surcharge posée ou `null` à
//           l'acceptation), §14.4 (la composition vivante rend les noms effectifs), §14.5 (`native_field` écrit par la
//           base sur une correction, bloquant l'acceptation), §14.8 (preuves d'API) ; docs/JOURNAL.md décision 677
// @verifies CRM-113 tranche T2 — docs/SPEC-ia.md §14.6 (le scénario `catalog` du simulateur : ses deux défauts écrits
//           par la base ; le libellé et la probabilité de l'étape gardés par la mise en forme de la fonction)
// @verifies CRM-113 tranche T5 — décision 679 : les clés `label` et `probability` de l'étape, l'enveloppe `key` des codes
//           nouveaux, et un libellé égal au nœud à la casse près qui ne surcharge rien (docs/SPEC-ia.md §14.3)
// @verifies CRM-112 (docs/BACKLOG.md) — tranche T7 : le scénario `common_field` du simulateur, le défaut `common_field`
//           écrit par la base et bloquant l'acceptation, un champ de l'affaire archivé qui ne relève rien
//           (docs/SPEC-ia.md §14.11, décision 851)
// @verifies CLAUDE.md §10 (le commercial ne corrige pas une suggestion, avec son jeton réel), §15 (effets relus en base)
//
// La suggestion naît par la vraie fonction et le simulateur (scénario `valid`) ; les corrections passent par
// PostgREST comme celles de l'écran. Après chaque scénario, la clé de service retire le workflow créé, les nœuds que
// l'acceptation a ajoutés au catalogue, puis les suggestions — retrait CONSTATÉ.

import { expect, test, type APIRequestContext, type APIResponse } from '@playwright/test'
import { COMPTES_SEED, URL_API, enTetesAuthentifies, enTetesService, jetonDe } from './jetons'

const ADMIN = COMPTES_SEED[0]
const BIZDEV = COMPTES_SEED[1]
const ESPACE = '5eed0000-0000-4000-8000-000000000001'
const PREFIXE = 'Sonde 113 T1'
const IA = `${URL_API}/functions/v1/ai`
const rest = (chemin: string) => `${URL_API}/rest/v1/${chemin}`
const FILTRE = `request=like.${encodeURIComponent(`${PREFIXE}*`)}`
/** Les clés des nœuds que la proposition `valid` du simulateur ajoute au catalogue. */
const NOEUDS_SIMULES = ['prise-de-contact', 'maquette', 'gagne-web', 'perdu-web']

type Noeud = { key: string; label: string; probability: number }
type Etape = { node: string; is_initial: boolean; label?: string | null; probability?: number | null }
type Champ = { key: string; label: string; type: string; options: string[] | null; currency: string | null; help_text: string | null }
type Proposition = { nodes: Noeud[]; steps: Etape[]; fields: Champ[]; [cle: string]: unknown }
type Revision = { number: number; defects: { code: string; path: string; values: Record<string, unknown> }[] }

async function lireService<T>(requete: APIRequestContext, chemin: string): Promise<T[]> {
	const reponse = await requete.get(rest(chemin), { headers: enTetesService() })
	expect(reponse.status(), chemin).toBe(200)
	return (await reponse.json()) as T[]
}

async function lignesDuFlux(reponse: APIResponse): Promise<Record<string, unknown>[]> {
	return (await reponse.text()).split('\n').filter((l) => l !== '').map((l) => JSON.parse(l) as Record<string, unknown>)
}

/** Crée une suggestion par la vraie fonction et le simulateur, et rend son identifiant et sa première proposition. */
async function suggerer(requete: APIRequestContext, jeton: string, nom: string, scenario = 'valid'): Promise<{ id: string; proposal: Proposition }> {
	const reponse = await requete.post(`${IA}/suggestions`, {
		headers: { ...enTetesAuthentifies(jeton), 'x-ai-simulator': scenario },
		data: { workspace_id: ESPACE, scope: 'workflow', request: `${PREFIXE} — ${nom}` },
	})
	expect(reponse.status(), await reponse.text()).toBe(202)
	const id = (await lignesDuFlux(reponse))[0]?.suggestion_id as string
	const [premiere] = await lireService<{ proposal: Proposition }>(requete, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=proposal`)
	return { id, proposal: premiere?.proposal as Proposition }
}

const corriger = (requete: APIRequestContext, jeton: string, id: string, proposition: Proposition) =>
	requete.post(rest('ai_suggestion_revisions?select=number,defects'), {
		headers: { ...enTetesAuthentifies(jeton), prefer: 'return=representation' },
		data: { suggestion_id: id, origin: 'correction', proposal: proposition },
	})

const accepter = (requete: APIRequestContext, jeton: string, id: string) =>
	requete.post(rest('rpc/accept_ai_suggestion'), { headers: enTetesAuthentifies(jeton), data: { p_suggestion: id } })

test.describe('Le générateur connaît l’affaire et le catalogue — la base (docs/SPEC-ia.md §14)', () => {
	test.afterEach(async ({ request }) => {
		const creees = await lireService<{ created_workflow_id: string | null }>(request, `ai_suggestions?select=created_workflow_id&${FILTRE}&created_workflow_id=not.is.null`)
		for (const { created_workflow_id: workflow_cree_id } of creees) {
			const retrait = await request.delete(rest(`workflows?id=eq.${workflow_cree_id}`), { headers: enTetesService() })
			expect(retrait.status()).toBe(204)
		}
		await request.delete(rest(`workflow_nodes_catalog?workspace_id=eq.${ESPACE}&key=in.(${NOEUDS_SIMULES.join(',')})`), { headers: enTetesService() })
		await request.delete(rest(`ai_suggestions?${FILTRE}`), { headers: enTetesService() })
		expect(await lireService(request, `ai_suggestions?select=id&${FILTRE}`), 'aucune suggestion de sonde ne doit rester').toEqual([])
		expect(await lireService(request, `workflow_nodes_catalog?select=id&workspace_id=eq.${ESPACE}&key=in.(${NOEUDS_SIMULES.join(',')})`),
			'aucun nœud de sonde ne doit rester').toEqual([])
	})

	test('un champ « montant » proposé est relevé par la base (native_field) et bloque l’acceptation', async ({ request }) => {
		const jeton = await jetonDe(ADMIN.adresse)
		const { id, proposal: proposition } = await suggerer(request, jeton, 'champ natif')
		const avecMontant: Proposition = {
			...proposition,
			fields: [...proposition.fields, { key: 'montant', label: 'Montant', type: 'money', options: null, currency: 'EUR', help_text: null }],
		}
		const reponse = await corriger(request, jeton, id, avecMontant)
		expect(reponse.status(), await reponse.text()).toBe(201)
		const [ecrite] = (await reponse.json()) as Revision[]
		expect(ecrite?.defects).toEqual([
			{ code: 'native_field', path: `fields[${proposition.fields.length}]`, values: { key: 'montant', native: 'amount' } },
		])
		const refus = await accepter(request, jeton, id)
		expect(refus.status()).toBe(400)
		expect(await refus.json()).toMatchObject({ code: 'P0001', message: 'proposal_not_conforming', details: '1 defaut(s)' })
	})

	test('le libellé et la probabilité d’une étape deviennent ses surcharges ; égaux au nœud, même à la casse près, ils ne surchargent rien', async ({ request }) => {
		const jeton = await jetonDe(ADMIN.adresse)
		const { id, proposal: proposition } = await suggerer(request, jeton, 'surcharges')
		const noeudDe = (cle: string) => proposition.nodes.find((n) => n.key === cle) as Noeud
		const [premiere, seconde] = proposition.steps as [Etape, Etape]
		const corrigee: Proposition = {
			...proposition,
			steps: [
				{ ...premiere, label: 'Premier échange', probability: 15 },
				// Le libellé du nœud EN CAPITALES : une différence de casse seule n'est pas une surcharge (décision 679).
				{ ...seconde, label: noeudDe(seconde.node).label.toUpperCase(), probability: noeudDe(seconde.node).probability },
				...proposition.steps.slice(2),
			],
		}

		// Le commercial, avec son jeton réel : la base refuse sa correction. La RLS lui cache la suggestion, et le
		// déclencheur des révisions la dit introuvable — indiscernable d'une suggestion qui n'existe pas (§12.3).
		const parLeCommercial = await corriger(request, await jetonDe(BIZDEV.adresse), id, corrigee)
		expect([parLeCommercial.status(), ((await parLeCommercial.json()) as { message: string }).message]).toEqual([404, 'suggestion_not_found'])
		expect((await lireService(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=number`)).length).toBe(1)

		const reponse = await corriger(request, jeton, id, corrigee)
		expect(reponse.status(), await reponse.text()).toBe(201)
		expect(((await reponse.json()) as Revision[])[0]?.defects).toEqual([])
		const acceptation = await accepter(request, jeton, id)
		expect(acceptation.status(), await acceptation.text()).toBe(200)
		const idWorkflow = (await acceptation.json()) as string

		const etapes = await lireService<{ label_override: string | null; probability_override: number | null; workflow_nodes_catalog: { key: string } }>(
			request, `workflow_steps?workflow_id=eq.${idWorkflow}&select=label_override,probability_override,workflow_nodes_catalog(key)&order=position`)
		expect(etapes.slice(0, 2)).toEqual([
			{ label_override: 'Premier échange', probability_override: 15, workflow_nodes_catalog: { key: premiere.node } },
			{ label_override: null, probability_override: null, workflow_nodes_catalog: { key: seconde.node } },
		])

		// La composition vivante, lue par l'administratrice : le nom et la probabilité effectifs de chaque étape.
		const vivante = await request.post(rest('rpc/workflow_proposal'), { headers: enTetesAuthentifies(jeton), data: { p_workflow: idWorkflow } })
		expect(vivante.status()).toBe(200)
		const etapesVivantes = ((await vivante.json()) as Proposition).steps
		expect(etapesVivantes.slice(0, 2)).toEqual([
			{ node: premiere.node, is_initial: premiere.is_initial, label: 'Premier échange', probability: 15 },
			{ node: seconde.node, is_initial: seconde.is_initial, label: noeudDe(seconde.node).label, probability: noeudDe(seconde.node).probability },
		])
	})

	test('T2 — le scénario `catalogue` : la base écrit ses deux défauts, et l’étape garde son nom et sa probabilité', async ({ request }) => {
		const jeton = await jetonDe(ADMIN.adresse)
		const { id, proposal: proposition } = await suggerer(request, jeton, 'catalog', 'catalog')
		const [revision] = await lireService<Revision>(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=number,defects`)
		expect(revision?.defects).toEqual([
			{ code: 'node_already_in_catalog', path: 'nodes[0]', values: { key: 'negociation' } },
			{ code: 'native_field', path: 'fields[0]', values: { key: 'montant', native: 'amount' } },
		])
		// La mise en forme de la fonction a gardé le nom et la probabilité de l'étape, et `null` là où le nœud convient.
		expect(proposition.steps.slice(0, 2)).toEqual([
			{ node: 'prospection', is_initial: true, label: 'Premier contact', probability: 15 },
			{ node: 'negociation', is_initial: false, label: null, probability: null },
		])
		const refus = await accepter(request, jeton, id)
		expect(await refus.json()).toMatchObject({ code: 'P0001', message: 'proposal_not_conforming', details: '2 defaut(s)' })
	})

	// `CRM-112` T7 (docs/SPEC-ia.md §14.11, décision 851). Le champ de l'affaire `siret` est posé par la clé de service s'il
	// manque à l'espace, et retiré à la fin seulement s'il a été posé ici : le seed de `CRM-112` T8 le portera.
	test('T7 — le scénario `common_field` : la base relève common_field, bloquant ; archivé, le champ ne relève plus rien', async ({ request }) => {
		const existants = await lireService<{ id: string; archived_at: string | null }>(request,
			`card_common_fields?workspace_id=eq.${ESPACE}&key=eq.siret&select=id,archived_at`)
		let pose: string | null = null
		if (existants.length === 0) {
			const creation = await request.post(rest('card_common_fields?select=id'), {
				headers: { ...enTetesService(), prefer: 'return=representation' },
				data: { workspace_id: ESPACE, key: 'siret', label: 'SIRET', type: 'text', options: {}, position: 9701 },
			})
			expect(creation.status(), await creation.text()).toBe(201)
			pose = ((await creation.json()) as { id: string }[])[0]?.id ?? null
		}
		const [champ] = await lireService<{ id: string; label: string; archived_at: string | null }>(request,
			`card_common_fields?workspace_id=eq.${ESPACE}&key=eq.siret&select=id,label,archived_at`)
		expect(champ?.archived_at, 'le champ siret de l’espace doit être actif').toBeNull()
		try {
			const jeton = await jetonDe(ADMIN.adresse)
			const { id, proposal: proposition } = await suggerer(request, jeton, 'champ commun', 'common_field')
			const [revision] = await lireService<Revision>(request, `ai_suggestion_revisions?suggestion_id=eq.${id}&select=number,defects`)
			expect(revision?.defects).toEqual([
				{ code: 'common_field', path: 'fields[0]', values: { key: 'siret', common_key: 'siret', common_label: champ?.label } },
			])
			const refus = await accepter(request, jeton, id)
			expect(await refus.json()).toMatchObject({ code: 'P0001', message: 'proposal_not_conforming', details: '1 defaut(s)' })

			// Archivé, le champ de l'affaire ne relève plus rien : une correction identique est sans défaut.
			if (pose !== null) {
				const archivage = await request.patch(rest(`card_common_fields?id=eq.${pose}`), {
					headers: enTetesService(), data: { archived_at: new Date().toISOString() },
				})
				expect(archivage.status()).toBe(204)
				const reponse = await corriger(request, jeton, id, proposition)
				expect(reponse.status(), await reponse.text()).toBe(201)
				expect(((await reponse.json()) as Revision[])[0]?.defects).toEqual([])
			}
		} finally {
			if (pose !== null) {
				const retrait = await request.delete(rest(`card_common_fields?id=eq.${pose}`), { headers: enTetesService() })
				expect(retrait.status()).toBe(204)
			}
		}
	})
})
