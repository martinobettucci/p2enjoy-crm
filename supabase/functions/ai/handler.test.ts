// @verifies CRM-097 (docs/BACKLOG.md) — tranche T1 : la fonction edge `ai`
// @verifies docs/SPEC-ia.md §4 (mode dégradé), §11.1 (la génération vit dans sa requête : flux NDJSON,
//           première ligne aussitôt, battement, issue), §11.2 (la base autorise AVANT tout appel au
//           modèle), §11.3 (routes et réponses), §11.4 (verrou, échec nommé) ; CLAUDE.md §20 (journaux
//           sans contenu ni secret)
// @verifies CRM-097 tranche T2.b — docs/SPEC-ia.md §12.1 (la fonction n'envoie aucun défaut : elle relit ceux que la
//           base a écrits), §12.6 (issue `superseded` ; revue sans consigne d'une suggestion sans révision ; les
//           défauts de la base transmis à la revue) ; décision 618
// @verifies CRM-097 tranche T3.b — docs/SPEC-ia.md §13.5 (portées et cible ; composition vivante lue AVANT la création,
//           avec le jeton de l'appelant ; occupation et portée au modèle, relues à la revue ; schéma d'une
//           modification ; journal sans contenu) ; décision 620

import { describe, expect, it } from 'vitest'
import { lireConfiguration } from './configuration.ts'
import type { DependancesIa, RevisionDuModele, Suggestion } from './handler.ts'
import { traiterIa } from './handler.ts'
import type { Generation, Message } from './ollama.ts'
import { SCHEMA_MODIFICATION, SCHEMA_WORKFLOW, type Defaut } from './proposition.ts'

const ESPACE = '0c970000-0000-4000-8000-0000000000e1'
const ID = '0c970000-0000-4000-8000-0000000000a1'
const ADM = '0c970000-0000-4000-8000-000000000011'
const WF = '0c970000-0000-4000-8000-0000000000f1'
const DEMANDE = 'Un cycle de vente pour une agence web — confidentiel'

const SUGGESTION: Suggestion = {
	id: ID, workspace_id: ESPACE, workflow_id: null, scope: 'workflow', status: 'in_review', request: DEMANDE,
	generating_since: null, created_by: ADM,
}
const MODIFICATION: Suggestion = { ...SUGGESTION, workflow_id: WF, scope: 'steps' }

/** La composition vivante telle que la base la rend (docs/SPEC-ia.md §13.2) ; son champ porte un libellé témoin. */
const VIVANTE = {
	version: 2,
	workflow: { name: 'Pipeline' },
	nodes: [],
	steps: [{ node: 'prospection', is_initial: true }, { node: 'relance', is_initial: false }],
	transitions: [{ from: 'prospection', to: 'relance', label: '', require_comment: false }],
	fields: [{ key: 'budget', label: 'Budget témoin', type: 'money', options: null, currency: 'EUR', help_text: null }],
	rules: [],
	required_fields: [],
}

const VALIDE = {
	workflow: { name: 'Refonte' },
	nodes: [{ key: 'contact', label: 'Contact', nature: 'open', probability: 10 }],
	steps: [{ node: 'contact', is_initial: true }],
	transitions: [], fields: [], rules: [], required_fields: [],
}

type Banc = {
	d: DependancesIa
	revisions: RevisionDuModele[]
	failures: string[]
	journal: string[]
	appelsModele: Message[][]
	schemas: unknown[]
	creations: number
	champsCreation: Record<string, unknown>[]
	/** L'ordre des lectures et écritures de la base, pour prouver ce qui précède quoi. */
	ordre: string[]
	liberer: () => void
}

function banc(options: {
	key?: string | null
	creation?: 'ok' | 403 | 400
	verrou?: Suggestion | null
	lue?: Suggestion | null
	derniere?: { proposal: unknown; defects: Defaut[] }
	/** Ce que la base rend à l'écriture d'une révision : le nombre de défauts qu'ELLE a calculés, ou un refus. */
	ecriture?: { ecrite: true; defects: number } | { ecrite: false }
	generation?: Generation
	/** Retient la génération jusqu'à `liberer()` : le flux devient observable en route. */
	retenir?: boolean
	battementMs?: number
	/** Ce que rend `workflow_proposal` ; `null` : workflow illisible. */
	composition?: unknown | null
	creee?: Suggestion
} = {}): Banc {
	let liberer = () => {}
	const retenue = new Promise<void>((resoudre) => (liberer = resoudre))
	const b: Banc = {
		d: undefined as never, revisions: [], failures: [], journal: [], appelsModele: [], schemas: [], creations: 0,
		champsCreation: [], ordre: [], liberer: () => liberer(),
	}
	const configuration = lireConfiguration((nom) =>
		({ OLLAMA_HOST: 'https://llm.example.test', OLLAMA_API_KEY: options.key === undefined ? 'sk-secret-du-serveur' : options.key ?? undefined })[nom] ?? undefined,
	)
	b.d = {
		configuration,
		async creerSuggestion(_jeton, champs) {
			b.creations++
			b.champsCreation.push(champs)
			b.ordre.push('creation')
			const c = options.creation ?? 'ok'
			return c === 'ok' ? { ok: true, suggestion: options.creee ?? SUGGESTION } : { ok: false, status: c }
		},
		verrouiller: async () => (options.verrou === undefined ? SUGGESTION : options.verrou),
		lireSuggestion: async () => options.lue ?? null,
		lireDerniereRevision: async () => options.derniere ?? null,
		lireCatalogue: async () => [{ key: 'relance', label: 'Relance', nature: 'open', probability: 20 }],
		lireChampsCommuns: async () => [{ key: 'siret', label: 'SIRET', type: 'text' }],
		lireComposition: async (jeton, workflowId) => (
			b.ordre.push(`composition:${workflowId}:${jeton}`), options.composition === undefined ? VIVANTE : options.composition
		),
		lireOccupation: async (jeton, workflowId) => (b.ordre.push(`occupation:${workflowId}:${jeton}`), { prospection: 11, relance: 9 }),
		ecrireRevision: async (r) => (b.revisions.push(r), options.ecriture ?? { ecrite: true, defects: 0 }),
		ecrireEchec: async (_id, e) => void b.failures.push(e),
		lireEtat: async (cible, modele) => (cible === null ? { available: false, reason: 'key_missing', model: modele } : { available: true, model: modele }),
		async generer(_cible, messages, schema) {
			b.appelsModele.push([...messages])
			b.schemas.push(schema)
			if (options.retenir) await retenue
			return options.generation ?? { ok: true, contenu: VALIDE, jetonsEntree: 537, jetonsSortie: 668, dureeMs: 32_500 }
		},
		battementMs: options.battementMs ?? 60_000,
		maintenantMs: () => Date.parse('2026-10-02T12:00:00Z'),
		journaliser: (e) => void b.journal.push(JSON.stringify(e)),
		// `CRM-141` T2 : la passe des pastilles a son propre banc (`pastilles.test.ts`) ; ici, des valeurs neutres.
		verifierDispatch: async () => false,
		libererPasse: async () => {},
		prendreEvaluation: async () => null,
		cloreEvaluation: async () => {},
		genererPastilles: async () => ({ ok: false, failure: 'server_unreachable' }),
		// `CRM-166` : le plan de l'inbox a son propre banc (`inbox.test.ts`) ; ici, des valeurs neutres.
		lireContexteInbox: async () => null,
		lireFilsInbox: async () => null,
		genererInbox: async () => ({ ok: false, failure: 'server_unreachable' }),
	}
	return b
}

const appel = (b: Banc, methode: string, chemin: string, corps?: unknown, jeton: string | null = 'jeton-de-l-appelant') =>
	traiterIa(
		new Request(`http://functions/${chemin}`, {
			method: methode,
			headers: { 'content-type': 'application/json', ...(jeton === null ? {} : { authorization: `Bearer ${jeton}` }) },
			...(corps === undefined ? {} : { body: JSON.stringify(corps) }),
		}),
		b.d,
	)
const creer = (b: Banc, corps: unknown = { workspace_id: ESPACE, scope: 'workflow', request: DEMANDE }, jeton?: string | null) =>
	appel(b, 'POST', 'ai/suggestions', corps, jeton)
const revoir = (b: Banc, consigne: unknown = 'Ajoute une étape de relance') =>
	appel(b, 'POST', `ai/suggestions/${ID}/review`, { instruction: consigne })

/** Les lignes NDJSON du flux, lu jusqu'à sa fin — c'est-à-dire jusqu'à la fin de la génération. */
async function lignes(reponse: Response): Promise<Record<string, unknown>[]> {
	expect(reponse.headers.get('content-type')).toContain('application/x-ndjson')
	return (await reponse.text()).split('\n').filter((l) => l !== '').map((l) => JSON.parse(l) as Record<string, unknown>)
}

describe('GET /ai/status', () => {
	it('dit l’état de l’assistant ; sans clé : indisponible, clé absente', async () => {
		expect(await (await appel(banc(), 'GET', 'ai/status')).json()).toEqual({ available: true, model: 'gemma4:e2b' })
		expect(await (await appel(banc({ key: null }), 'GET', 'ai/status')).json()).toMatchObject({ available: false, reason: 'key_missing' })
	})

	it('toute autre méthode : 405 ; route inconnue : 404', async () => {
		expect((await appel(banc(), 'POST', 'ai/status')).status).toBe(405)
		expect((await appel(banc(), 'GET', 'ia/ailleurs')).status).toBe(404)
	})
})

describe('POST /ai/suggestions — le flux', () => {
	it('202 ; la première ligne part PENDANT la génération, la dernière porte l’issue, écrite aussi en base', async () => {
		const b = banc({ retenir: true })
		const reponse = await creer(b)
		expect(reponse.status).toBe(202)
		const lecteur = reponse.body!.getReader()
		const premiere = JSON.parse(new TextDecoder().decode((await lecteur.read()).value).trim())
		expect(premiere).toEqual({ suggestion_id: ID })
		expect(b.revisions).toHaveLength(0) // la génération est retenue : rien d'écrit encore
		b.liberer()
		let reste = ''
		for (let morceau = await lecteur.read(); !morceau.done; morceau = await lecteur.read()) reste += new TextDecoder().decode(morceau.value)
		expect(JSON.parse(reste.trim())).toEqual({ outcome: 'revision', defects: 0 })
		expect(b.revisions).toHaveLength(1)
		expect(b.revisions[0]).toMatchObject({
			suggestion_id: ID, instruction: DEMANDE, model: 'gemma4:e2b',
			input_tokens: 537, output_tokens: 668, duration_ms: 32_500, created_by: ADM,
		})
		expect(b.revisions[0]?.proposal.version).toBe(2)
		// La fonction n'envoie AUCUN défaut : la base les calcule (docs/SPEC-ia.md §12.1).
		expect(b.revisions[0]).not.toHaveProperty('defects')
	})

	it('un battement `{"waiting": true}` tient la connexion tant que la génération dure', async () => {
		const b = banc({ retenir: true, battementMs: 5 })
		const flux = lignes(await creer(b))
		await new Promise((resoudre) => setTimeout(resoudre, 30))
		b.liberer()
		const tout = await flux
		expect(tout[0]).toEqual({ suggestion_id: ID })
		expect(tout.filter((l) => l.waiting === true).length).toBeGreaterThan(0)
		expect(tout.at(-1)).toEqual({ outcome: 'revision', defects: 0 })
	})

	it('la demande et le catalogue de l’espace partent au modèle — rien d’autre', async () => {
		const b = banc()
		await lignes(await creer(b))
		const envoye = JSON.stringify(b.appelsModele[0])
		expect(envoye).toContain(DEMANDE)
		// Révisé par `CRM-113` T2 (docs/SPEC-ia.md §14.6) : la probabilité par défaut accompagne chaque nœud du catalogue.
		expect(envoye).toContain('relance — Relance (open, 20 %)')
	})

	it('le REFUS DE LA BASE (non-administrateur) rend 403, et le modèle n’est jamais appelé', async () => {
		const b = banc({ creation: 403 })
		expect((await creer(b)).status).toBe(403)
		expect(b.appelsModele).toHaveLength(0)
	})

	it('sans clé : 503 assistant indisponible, sans rien créer', async () => {
		const b = banc({ key: null })
		const reponse = await creer(b)
		expect(reponse.status).toBe(503)
		expect(await reponse.json()).toEqual({ error: 'assistant_unavailable', reason: 'key_missing' })
		expect(b.creations).toBe(0)
	})

	it.each([
		['sans session', undefined, null, 401],
		['demande vide', { workspace_id: ESPACE, scope: 'workflow', request: '  ' }, undefined, 400],
		['demande de plus de 4 000 caractères', { workspace_id: ESPACE, scope: 'workflow', request: 'a'.repeat(4001) }, undefined, 400],
		['espace qui n’est pas un identifiant', { workspace_id: 'mon-espace', scope: 'workflow', request: 'x' }, undefined, 400],
		['portée inconnue', { workspace_id: ESPACE, scope: 'tout', request: 'x' }, undefined, 400],
		['portée ciblée SANS workflow', { workspace_id: ESPACE, scope: 'steps', request: 'x' }, undefined, 400],
		['portée ciblée, workflow qui n’est pas un identifiant', { workspace_id: ESPACE, scope: 'fields', workflow_id: 'pipeline', request: 'x' }, undefined, 400],
		['portée `workflow` AVEC un workflow', { workspace_id: ESPACE, scope: 'workflow', workflow_id: WF, request: 'x' }, undefined, 400],
	] as const)('%s : %s', async (_nom, corps, jeton, statut) => {
		const b = banc()
		const reponse = await creer(b, corps ?? { workspace_id: ESPACE, scope: 'workflow', request: 'x' }, jeton)
		expect(reponse.status).toBe(statut)
		if (statut === 400) expect(await reponse.json()).toEqual({ error: 'invalid_request' })
		expect(b.creations).toBe(0)
		expect(b.ordre).toEqual([])
	})

	it('une CRÉATION : le schéma sans `remappages`, aucun workflow vivant lu ni envoyé', async () => {
		const b = banc()
		await lignes(await creer(b))
		expect(b.schemas).toEqual([SCHEMA_WORKFLOW])
		expect(b.ordre).toEqual(['creation'])
		expect(JSON.stringify(b.appelsModele[0])).not.toContain('Le workflow actuel')
		expect(b.champsCreation[0]).toEqual({ workspace_id: ESPACE, scope: 'workflow', request: DEMANDE })
	})

	it.each([
		['un échec du serveur', { ok: false, failure: 'key_rejected' } as Generation, 'key_rejected'],
		['le dépassement de la borne', { ok: false, failure: 'timeout' } as Generation, 'timeout'],
		['une sortie hors forme', { ok: true, contenu: 'Voici', jetonsEntree: 1, jetonsSortie: 1, dureeMs: 1 } as Generation, 'invalid_response'],
	])('%s s’écrit comme échec nommé, sans révision, et le flux le dit', async (_nom, generation, echec) => {
		const b = banc({ generation })
		const tout = await lignes(await creer(b))
		expect(tout.at(-1)).toEqual({ outcome: 'failure', failure: echec })
		expect(b.failures).toEqual([echec])
		expect(b.revisions).toHaveLength(0)
	})

	it('une proposition incohérente est conservée telle quelle, et le flux porte le nombre de défauts que la BASE a écrits', async () => {
		const b = banc({
			generation: {
				ok: true,
				contenu: { ...VALIDE, steps: [{ node: 'contact', is_initial: false }] },
				jetonsEntree: 1, jetonsSortie: 1, dureeMs: 1,
			},
			ecriture: { ecrite: true, defects: 1 },
		})
		expect((await lignes(await creer(b))).at(-1)).toEqual({ outcome: 'revision', defects: 1 })
		// Révisé par `CRM-113` T2 (docs/SPEC-ia.md §14.3) : une étape porte aussi `label` et `probability`, `null` quand
		// le modèle ne les rend pas — rien d'autre n'est corrigé. Clés anglaises depuis la décision 679 (T5).
		expect(b.revisions[0]?.proposal.steps).toEqual([{ node: 'contact', is_initial: false, label: null, probability: null }])
	})

	it('une révision que la base refuse — suggestion abandonnée pendant la génération — rend `superseded`', async () => {
		const b = banc({ ecriture: { ecrite: false } })
		expect((await lignes(await creer(b))).at(-1)).toEqual({ outcome: 'superseded' })
		expect(b.journal.some((l) => l.includes('generation_superseded'))).toBe(true)
	})

	it('AUCUN journal ni aucune ligne du flux ne porte la demande, la consigne ou la clé', async () => {
		const b = banc()
		const flux = JSON.stringify([...(await lignes(await creer(b))), ...(await lignes(await revoir(b, 'Ajoute une relance — secrète')))])
		const tout = `${b.journal.join('\n')}\n${flux}`
		expect(tout).not.toContain('confidentiel')
		expect(tout).not.toContain('secrète')
		expect(tout).not.toContain('sk-secret-du-serveur')
		expect(b.journal.length).toBeGreaterThan(0)
	})
})

describe('POST /ai/suggestions/:id/review', () => {
	it('202 ; le modèle reçoit la DERNIÈRE révision — corrigée à la main —, les défauts de la base, et la consigne', async () => {
		const corrigee = { ...VALIDE, workflow: { name: 'Refonte corrigée à la main' } }
		const b = banc({ derniere: { proposal: corrigee, defects: [{ code: 'node_unused', path: 'nodes[1]', values: { key: 'oublie' } }] } })
		const reponse = await revoir(b)
		expect(reponse.status).toBe(202)
		expect((await lignes(reponse)).at(-1)).toEqual({ outcome: 'revision', defects: 0 })
		const envoye = JSON.stringify(b.appelsModele[0])
		expect(envoye).toContain('Refonte corrigée à la main')
		expect(envoye).toContain('Ajoute une étape de relance')
		expect(envoye).toContain('node_unused')
		expect(envoye).toContain('oublie')
		expect(b.revisions[0]?.instruction).toBe('Ajoute une étape de relance')
	})

	it('sans consigne, une suggestion SANS révision rejoue sa demande — la reprise d’une première génération échouée', async () => {
		const b = banc()
		const reponse = await appel(b, 'POST', `ai/suggestions/${ID}/review`, {})
		expect(reponse.status).toBe(202)
		expect((await lignes(reponse)).at(-1)).toEqual({ outcome: 'revision', defects: 0 })
		expect(JSON.stringify(b.appelsModele[0])).toContain(DEMANDE)
		expect(b.revisions[0]?.instruction).toBe(DEMANDE)
	})

	it('sans consigne, une suggestion qui a déjà une révision est refusée (400), sans appel au modèle', async () => {
		const b = banc({ derniere: { proposal: VALIDE, defects: [] } })
		const reponse = await appel(b, 'POST', `ai/suggestions/${ID}/review`, {})
		expect([reponse.status, await reponse.json()]).toEqual([400, { error: 'invalid_instruction' }])
		expect(b.appelsModele).toHaveLength(0)
	})

	it('verrou refusé : 404 si la suggestion est illisible, 409 si elle est figée, 409 si une génération est en vol', async () => {
		expect((await revoir(banc({ verrou: null, lue: null }))).status).toBe(404)
		const figee = await revoir(banc({ verrou: null, lue: { ...SUGGESTION, status: 'abandoned' } }))
		expect([figee.status, await figee.json()]).toEqual([409, { error: 'suggestion_frozen' }])
		const occupee = await revoir(banc({ verrou: null, lue: SUGGESTION }))
		expect([occupee.status, await occupee.json()]).toEqual([409, { error: 'generation_in_progress' }])
	})

	it('identifiant invalide : 404 sans toucher la base ; consigne vide : 400', async () => {
		const b = banc()
		expect((await appel(b, 'POST', 'ai/suggestions/pas-un-uuid/review', { instruction: 'x' })).status).toBe(404)
		expect((await revoir(b, '')).status).toBe(400)
		expect(b.appelsModele).toHaveLength(0)
	})
})

describe('T3.b — faire évoluer un workflow existant (docs/SPEC-ia.md §13.5)', () => {
	const modifier = (b: Banc, portee = 'steps', jeton?: string | null) =>
		creer(b, { workspace_id: ESPACE, scope: portee, workflow_id: WF, request: DEMANDE }, jeton)

	it.each(['steps', 'transitions', 'fields'])('portée « %s » avec un workflow : 202, la suggestion naît sur ce workflow', async (portee) => {
		const b = banc({ creee: { ...MODIFICATION, scope: portee } })
		const reponse = await modifier(b, portee)
		expect(reponse.status).toBe(202)
		expect((await lignes(reponse)).at(-1)).toEqual({ outcome: 'revision', defects: 0 })
		expect(b.champsCreation[0]).toEqual({ workspace_id: ESPACE, scope: portee, request: DEMANDE, workflow_id: WF })
		expect(b.schemas).toEqual([SCHEMA_MODIFICATION])
	})

	it('la composition est lue AVANT la création, puis l’occupation — toutes deux avec le jeton de l’appelant', async () => {
		const b = banc({ creee: MODIFICATION })
		await lignes(await modifier(b))
		expect(b.ordre).toEqual([`composition:${WF}:jeton-de-l-appelant`, 'creation', `occupation:${WF}:jeton-de-l-appelant`])
	})

	it('le modèle reçoit les règles de modification, le workflow vivant, l’occupation, la portée — puis la demande', async () => {
		const b = banc({ creee: MODIFICATION })
		await lignes(await modifier(b))
		const [systeme, contexte, demande] = b.appelsModele[0] ?? []
		expect(systeme?.content).toContain('Tu fais évoluer un workflow EXISTANT')
		// Révisé par `CRM-113` T2 (docs/SPEC-ia.md §14.6) : la probabilité par défaut accompagne chaque nœud du catalogue.
		expect(systeme?.content).toContain('relance — Relance (open, 20 %)')
		expect(contexte?.content).toContain(JSON.stringify(VIVANTE))
		expect(contexte?.content).toContain('{"prospection":11,"relance":9}')
		expect(contexte?.content).toContain('Ne fais évoluer que les étapes')
		expect(demande).toEqual({ role: 'user', content: DEMANDE })
	})

	it.each([
		['transitions', 'Ne fais évoluer que les transitions'],
		['fields', 'Ne fais évoluer que les champs'],
	])('la portée « %s » oriente le modèle par sa phrase', async (portee, phrase) => {
		const b = banc({ creee: { ...MODIFICATION, scope: portee } })
		await lignes(await modifier(b, portee))
		expect(b.appelsModele[0]?.[1]?.content).toContain(phrase)
	})

	it('un workflow ILLISIBLE : 404 workflow_not_found, aucune suggestion créée, le modèle jamais appelé', async () => {
		const b = banc({ composition: null })
		const reponse = await modifier(b)
		expect([reponse.status, await reponse.json()]).toEqual([404, { error: 'workflow_not_found' }])
		expect(b.creations).toBe(0)
		expect(b.appelsModele).toHaveLength(0)
	})

	it('le REFUS DE LA BASE (non-administrateur) rend 403 : ni occupation lue, ni modèle appelé', async () => {
		const b = banc({ creation: 403 })
		expect((await modifier(b)).status).toBe(403)
		expect(b.ordre).toEqual([`composition:${WF}:jeton-de-l-appelant`, 'creation'])
		expect(b.appelsModele).toHaveLength(0)
	})

	it('sans clé : 503 AVANT toute lecture de la base', async () => {
		const b = banc({ key: null })
		expect((await modifier(b)).status).toBe(503)
		expect(b.ordre).toEqual([])
	})

	it('une REVUE d’une modification relit le workflow vivant et l’envoie avant la dernière révision', async () => {
		const corrigee = { ...VIVANTE, remappings: [{ from: 'relance', to: 'prospection' }] }
		const b = banc({ verrou: MODIFICATION, derniere: { proposal: corrigee, defects: [] } })
		await lignes(await revoir(b, 'Garde la relance'))
		expect(b.ordre).toEqual([`composition:${WF}:jeton-de-l-appelant`, `occupation:${WF}:jeton-de-l-appelant`])
		const messages = b.appelsModele[0] ?? []
		expect(messages.map((m) => m.role)).toEqual(['system', 'user', 'user', 'user'])
		expect(messages[1]?.content).toContain('Le workflow actuel (JSON) :')
		expect(messages[3]?.content).toContain('"remappings":[{"from":"relance","to":"prospection"}]')
		expect(messages[3]?.content).toContain('Garde la relance')
		expect(b.schemas).toEqual([SCHEMA_MODIFICATION])
	})

	it('la reprise sans consigne d’une modification sans révision rejoue la demande, avec le workflow vivant', async () => {
		const b = banc({ verrou: MODIFICATION })
		await lignes(await appel(b, 'POST', `ai/suggestions/${ID}/review`, {}))
		expect(b.appelsModele[0]?.[1]?.content).toContain('Le workflow actuel (JSON) :')
		expect(b.appelsModele[0]?.[2]).toEqual({ role: 'user', content: DEMANDE })
	})

	it('une revue dont le workflow est devenu illisible — supprimé, la suggestion avec lui — rend 404', async () => {
		const b = banc({ verrou: MODIFICATION, composition: null })
		const reponse = await revoir(b)
		expect([reponse.status, await reponse.json()]).toEqual([404, { error: 'suggestion_not_found' }])
		expect(b.appelsModele).toHaveLength(0)
	})

	it('une suggestion `workflow` AVEC une cible (écrite hors de la fonction) : le contexte part, sans phrase de portée', async () => {
		const b = banc({ verrou: { ...MODIFICATION, scope: 'workflow' }, derniere: { proposal: VIVANTE, defects: [] } })
		await lignes(await revoir(b))
		const contexte = b.appelsModele[0]?.[1]?.content ?? ''
		expect(contexte).toContain('Le workflow actuel (JSON) :')
		expect(contexte).not.toContain('Ne fais évoluer que')
	})

	it('le journal porte la portée, jamais la composition ni la demande', async () => {
		const b = banc({ creee: MODIFICATION })
		await lignes(await modifier(b))
		const journal = b.journal.join('\n')
		expect(journal).toContain('"scope":"steps"')
		expect(journal).not.toContain('Budget témoin')
		expect(journal).not.toContain('confidentiel')
	})
})
