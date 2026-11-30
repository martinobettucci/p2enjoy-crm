// @spec CRM-166 (docs/BACKLOG.md) — tranche T1 : la route `POST /ai/inbox/plan` — le plan d'actions de l'assistant de l'inbox, lu avec le jeton
//       de la personne, généré par lots de 5 fils, contrôlé, rendu en flux NDJSON ; la fonction n'écrit rien dans la messagerie
//       (docs/SPEC-ia.md §17 ; docs/SPEC-mail-subsystem.md §36 ; docs/JOURNAL.md décisions 994 et 997)
// @spec CRM-112 (docs/BACKLOG.md) — tranche T2.d.1 : les champs communs non archivés de l'espace, lus sous la RLS de
//       l'appelant et envoyés au modèle avec le catalogue (docs/SPEC-ia.md §6.1, décision 825)
// @spec CRM-097 (docs/BACKLOG.md) — tranche T1 : la fonction edge `ai`
// @spec docs/SPEC-ia.md §4 (architecture, concurrence, mode dégradé), §11.1 (la génération vit dans sa
//       requête : flux NDJSON, battement, issue en base — `oneshot` retire le worker après sa réponse),
//       §11.2 (qui écrit quoi), §11.3 (les routes et leurs réponses), §11.4 (verrou de 180 s, échec) ;
//       docs/JOURNAL.md décision 617
// @spec CRM-097 tranche T2.b — docs/SPEC-ia.md §12.1 (les défauts relus en base, jamais calculés ici), §12.6
//       (issue `superseded` ; revue sans consigne d'une suggestion sans révision ; défauts transmis à la revue) ;
//       docs/JOURNAL.md décision 618
// @spec CRM-097 tranche T3.b — docs/SPEC-ia.md §13.5 (les trois portées d'une modification, la composition
//       vivante relue avec le jeton de l'appelant AVANT la création, l'occupation et la portée au modèle, le
//       schéma d'une modification) ; docs/JOURNAL.md décision 620
// @spec CLAUDE.md §10 (le refus d'un non-administrateur vient de la base), §20 (journaux sans contenu)
// @spec CRM-163 (docs/BACKLOG.md) — la passe rend le bail de la passe en finissant, quelle qu'en soit l'issue
//       (docs/SPEC-ia.md §16.3 ; docs/SPEC-mail-subsystem.md §31.5)
// @spec CRM-141 (docs/BACKLOG.md) — tranche T2 : la route `POST /ai/labels/evaluate`, appelée par `pg_cron` avec le
//       secret que la base fait vérifier ; la passe bornée à 100 s, une évaluation à la fois, arrêtée au premier échec ;
//       le mode dégradé sans rien prendre (docs/SPEC-ia.md §15.4 ; docs/SPEC-mail-subsystem.md §31.5)
//
// Gestionnaire pur : la base, le modèle, l'horloge et le battement sont injectés. La base autorise
// l'appelant avec son propre jeton AVANT tout appel au modèle ; la génération se mène ensuite dans le flux
// de la réponse, et son issue s'écrit avec la clé de service, bornée à la suggestion autorisée.

import { cibleDe, type Cible, type ConfigurationIa } from './configuration.ts'
import {
	messagesDePremiereGeneration,
	messagesDeRevue,
	PORTEES_DE_MODIFICATION,
	type ContexteDeModification,
	type ChampCommun,
	type NoeudDuCatalogue,
	type PorteeDeModification,
} from './consignes.ts'
import type { EchecGeneration, Etat, Generation, Message } from './ollama.ts'
import { controlerPlan, demandeInbox, DEMANDE_MAX, LOT_FILS, type ContexteInbox, type FilLu, type PlanDeFil } from './inbox.ts'
import { BUDGET_PASSE_MS, controlerSortie, demandeDePastilles, type MessageAEvaluer } from './pastilles.ts'
import { mettreEnForme, SCHEMA_MODIFICATION, SCHEMA_WORKFLOW, type Defaut, type Proposition } from './proposition.ts'

export const LONGUEUR_MAX = 4_000
/** Un verrou plus ancien est périmé : la fonction qui l'avait posé a disparu (docs/SPEC-ia.md §11.4). */
export const VERROU_PERIME_MS = 180_000

export type Suggestion = {
	readonly id: string
	readonly workspace_id: string
	/** Le workflow qu'elle fait évoluer ; `null` pour une création. */
	readonly workflow_id: string | null
	readonly scope: string
	readonly status: string
	readonly request: string
	readonly generating_since: string | null
	readonly created_by: string | null
}

export type ResultatCreation =
	| { readonly ok: true; readonly suggestion: Suggestion }
	| { readonly ok: false; readonly status: 400 | 403 }

export type RevisionDuModele = {
	readonly suggestion_id: string
	readonly instruction: string
	readonly proposal: Proposition
	readonly model: string
	readonly input_tokens: number
	readonly output_tokens: number
	readonly duration_ms: number
	readonly created_by: string | null
}

export type DependancesIa = {
	readonly configuration: ConfigurationIa
	/** Avec le jeton de l'appelant : la RLS décide. */
	creerSuggestion(
		jeton: string,
		champs: { workspace_id: string; scope: string; request: string; workflow_id?: string },
	): Promise<ResultatCreation>
	verrouiller(jeton: string, id: string, avantLe: string): Promise<Suggestion | null>
	lireSuggestion(jeton: string, id: string): Promise<Suggestion | null>
	/** La dernière révision lisible, et les défauts que la base y a écrits. */
	lireDerniereRevision(jeton: string, id: string): Promise<{ readonly proposal: unknown; readonly defects: Defaut[] } | null>
	lireCatalogue(jeton: string, workspaceId: string): Promise<NoeudDuCatalogue[]>
	/** Avec le jeton de l'appelant : les champs communs NON archivés de l'espace (`CRM-112` T2.d.1, décision 825). */
	lireChampsCommuns(jeton: string, workspaceId: string): Promise<ChampCommun[]>
	/** Avec le jeton de l'appelant : la composition vivante au format d'une proposition, `null` si illisible. */
	lireComposition(jeton: string, workflowId: string): Promise<unknown | null>
	/** Avec le jeton de l'appelant : le nombre d'affaires par clé d'étape. */
	lireOccupation(jeton: string, workflowId: string): Promise<Record<string, number>>
	/**
	 * Avec la clé de service, sur la suggestion déjà autorisée. Rend le nombre de défauts que la BASE a écrits
	 * (docs/SPEC-ia.md §12.1), ou `ecrite: false` si elle a refusé la révision — suggestion décidée entre-temps.
	 */
	ecrireRevision(revision: RevisionDuModele): Promise<{ readonly ecrite: true; readonly defects: number } | { readonly ecrite: false }>
	ecrireEchec(id: string, echec: EchecGeneration): Promise<void>
	lireEtat(cible: Cible | null, modele: string): Promise<Etat>
	generer(cible: Cible, messages: readonly Message[], schema: unknown): Promise<Generation>
	/** Intervalle du battement qui tient la connexion ouverte (docs/SPEC-ia.md §11.1). */
	readonly battementMs: number
	maintenantMs(): number
	journaliser(evenement: Record<string, unknown>): void
	/** `CRM-141` T2 — la base dit si le secret d'appel de la passe est le bon (`verify_label_dispatch`). */
	verifierDispatch(secret: string): Promise<boolean>
	/**
	 * `CRM-163` — la passe rend le bail que `pg_cron` a pris pour la réveiller (`release_label_pass`, docs/SPEC-ia.md §16.3).
	 * Un échec se dit au journal, sans changer la réponse : le bail échoit de lui-même après 160 s.
	 */
	libererPasse(): Promise<void>
	/** Prend une évaluation due, sous la clé de service (`claim_label_evaluations`), ou `null` s'il n'y en a pas. */
	prendreEvaluation(): Promise<MessageAEvaluer | null>
	/** Clôt une évaluation : les pastilles rendues, ou l'échec nommé (`record_label_evaluation`). */
	cloreEvaluation(messageId: string, ids: readonly string[] | null, echec: EchecGeneration | null): Promise<void>
	/** Une génération bornée à 30 s, à température 0 (docs/SPEC-ia.md §15.2). */
	genererPastilles(cible: Cible, messages: readonly Message[], schema: unknown): Promise<Generation>
	/**
	 * `CRM-166` — avec le jeton de la personne : le contexte de l'espace que le modèle reçoit (`inbox_assistant_context`). `forbidden` si
	 * l'espace n'est pas le sien ; `null` si la lecture échoue (docs/SPEC-ia.md §17.6).
	 */
	lireContexteInbox(jeton: string, workspaceId: string): Promise<ContexteInbox | 'forbidden' | null>
	/** `CRM-166` — avec le jeton de la personne : le message de chaque fil de la portée (`inbox_assistant_messages`). */
	lireFilsInbox(jeton: string, portee: unknown): Promise<readonly FilLu[] | 'forbidden' | 'invalid_scope' | null>
	/** `CRM-166` — un plan borné à 90 s, à température 0, coupé par le départ du client (docs/SPEC-ia.md §17.7, §17.8). */
	genererInbox(cible: Cible, messages: readonly Message[], schema: unknown, signal: AbortSignal): Promise<Generation>
}

/** L'en-tête qui porte le secret d'appel de la passe des pastilles (`CRM-141` T2). */
export const EN_TETE_DISPATCH_PASTILLES = 'x-labels-dispatch'

/** Ce que rend une passe : des comptes, jamais un contenu (docs/SPEC-ia.md §15.4). */
export type BilanPasse = {
	readonly evaluated: number
	readonly failures: number
	readonly rejected: number
	readonly reason?: string
}

/**
 * La passe des pastilles — `CRM-141` T2, docs/SPEC-ia.md §15.4. Rien n'est pris quand l'assistant est indisponible : les
 * messages restent en attente. Sinon, une évaluation à la fois, tant que le budget de 100 s n'est pas épuisé ; un échec
 * s'écrit sur son message et ARRÊTE la passe — l'espacement de la base reprend la main. Aucune nouvelle tentative ici.
 */
export async function passePastilles(d: DependancesIa, cible: Cible | null): Promise<BilanPasse> {
	if (cible === null) {
		d.journaliser({ event: 'label_pass', reason: 'key_missing' })
		return { evaluated: 0, failures: 0, rejected: 0, reason: 'key_missing' }
	}
	const etat = await d.lireEtat(cible, d.configuration.model)
	if (!etat.available) {
		d.journaliser({ event: 'label_pass', reason: etat.reason, simulated: cible.simulated })
		return { evaluated: 0, failures: 0, rejected: 0, reason: etat.reason }
	}
	const debut = d.maintenantMs()
	let evalues = 0
	let echecs = 0
	let rejetees = 0
	while (d.maintenantMs() - debut < BUDGET_PASSE_MS) {
		const message = await d.prendreEvaluation()
		if (message === null) break
		// Un espace sans pastille active : rien à demander au modèle, le mail n'en porte aucune.
		if (message.labels.length === 0) {
			await d.cloreEvaluation(message.message_id, [], null)
			evalues += 1
			continue
		}
		const demande = demandeDePastilles(message)
		const generation = await d.genererPastilles(cible, demande.messages, demande.schema)
		const sortie = generation.ok ? controlerSortie(generation.contenu, demande.cles) : null
		if (sortie === null) {
			await d.cloreEvaluation(message.message_id, null, generation.ok ? 'invalid_response' : generation.failure)
			echecs += 1
			break
		}
		await d.cloreEvaluation(message.message_id, sortie.ids, null)
		evalues += 1
		rejetees += sortie.rejected
	}
	d.journaliser({
		event: 'label_pass',
		evaluated: evalues,
		failures: echecs,
		rejected_keys: rejetees,
		duration_ms: Math.max(0, d.maintenantMs() - debut),
		simulated: cible.simulated,
	})
	return { evaluated: evalues, failures: echecs, rejected: rejetees }
}

const JSON_HEADERS = { 'content-type': 'application/json; charset=utf-8' }
const repondre = (statut: number, corps: unknown, entetes: Record<string, string> = {}) =>
	new Response(JSON.stringify(corps), { status: statut, headers: { ...JSON_HEADERS, ...entetes } })

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i

function jetonDe(requete: Request): string | null {
	const entete = requete.headers.get('authorization') ?? ''
	const jeton = /^Bearer\s+(.+)$/i.exec(entete)?.[1]?.trim()
	return jeton && jeton !== '' ? jeton : null
}

async function lireCorps(requete: Request): Promise<Record<string, unknown> | null> {
	try {
		const corps: unknown = await requete.json()
		return typeof corps === 'object' && corps !== null && !Array.isArray(corps) ? (corps as Record<string, unknown>) : null
	} catch {
		return null
	}
}

const texteBorne = (valeur: unknown): string | null =>
	typeof valeur === 'string' && valeur.trim() !== '' && valeur.length <= LONGUEUR_MAX ? valeur : null

/** La dernière ligne du flux : l'issue, écrite aussi en base. `superseded` : la base a refusé la révision. */
export type Issue =
	| { readonly outcome: 'revision'; readonly defects: number }
	| { readonly outcome: 'failure'; readonly failure: EchecGeneration }
	| { readonly outcome: 'superseded' }

/**
 * La génération proprement dite. Son issue s'écrit en base — une révision du modèle, ou un échec nommé —,
 * le verrou est levé dans les deux cas, et elle est rendue au flux.
 */
async function generation(
	d: DependancesIa,
	cible: Cible,
	suggestion: Suggestion,
	consigne: string,
	messages: readonly Message[],
): Promise<Issue> {
	const issue = await d.generer(cible, messages, suggestion.workflow_id === null ? SCHEMA_WORKFLOW : SCHEMA_MODIFICATION)
	if (!issue.ok) {
		await d.ecrireEchec(suggestion.id, issue.failure)
		d.journaliser({ event: 'generation_failed', code: issue.failure, simulated: cible.simulated })
		return { outcome: 'failure', failure: issue.failure }
	}
	const controle = mettreEnForme(issue.contenu)
	if (!controle.ok) {
		await d.ecrireEchec(suggestion.id, 'invalid_response')
		d.journaliser({ event: 'generation_failed', code: 'invalid_response', simulated: cible.simulated })
		return { outcome: 'failure', failure: 'invalid_response' }
	}
	const ecrite = await d.ecrireRevision({
		suggestion_id: suggestion.id,
		instruction: consigne,
		proposal: controle.proposal,
		model: d.configuration.model,
		input_tokens: issue.jetonsEntree,
		output_tokens: issue.jetonsSortie,
		duration_ms: issue.dureeMs,
		created_by: suggestion.created_by,
	})
	d.journaliser({
		event: ecrite.ecrite ? 'generation_written' : 'generation_superseded',
		duration_ms: issue.dureeMs,
		input_tokens: issue.jetonsEntree,
		output_tokens: issue.jetonsSortie,
		...(ecrite.ecrite ? { defects: ecrite.defects } : {}),
		simulated: cible.simulated,
	})
	return ecrite.ecrite ? { outcome: 'revision', defects: ecrite.defects } : { outcome: 'superseded' }
}

/**
 * Le flux NDJSON de la réponse (docs/SPEC-ia.md §11.1) : la première ligne part aussitôt, un battement
 * tient la connexion ouverte sous le délai de lecture de Kong, la dernière ligne porte l'issue.
 */
function flux(d: DependancesIa, premiere: Record<string, unknown>, travail: () => Promise<Issue>): Response {
	const encodeur = new TextEncoder()
	const corps = new ReadableStream<Uint8Array>({
		start(controleur) {
			const ecrire = (ligne: unknown) => {
				try {
					controleur.enqueue(encodeur.encode(`${JSON.stringify(ligne)}\n`))
				} catch {
					// Le client est parti : la génération se poursuit tant que le worker vit.
				}
			}
			ecrire(premiere)
			const battement = setInterval(() => ecrire({ waiting: true }), d.battementMs)
			return travail()
				.then((issue) => ecrire(issue))
				.finally(() => {
					clearInterval(battement)
					try {
						controleur.close()
					} catch {
						// déjà fermé par le départ du client
					}
				})
		},
	})
	return new Response(corps, {
		status: 202,
		headers: { 'content-type': 'application/x-ndjson; charset=utf-8', 'cache-control': 'no-store' },
	})
}

async function mener(
	d: DependancesIa,
	jeton: string,
	cible: Cible,
	suggestion: Suggestion,
	consigne: string,
	messagesSelon: (catalogue: readonly NoeudDuCatalogue[], champsCommuns: readonly ChampCommun[]) => readonly Message[],
): Promise<Response> {
	const catalogue = await d.lireCatalogue(jeton, suggestion.workspace_id)
	const champsCommuns = await d.lireChampsCommuns(jeton, suggestion.workspace_id)
	return flux(d, { suggestion_id: suggestion.id }, () =>
		generation(d, cible, suggestion, consigne, messagesSelon(catalogue, champsCommuns)).catch(async () => {
			await d.ecrireEchec(suggestion.id, 'server_unreachable')
			d.journaliser({ event: 'generation_failed', code: 'internal_error' })
			return { outcome: 'failure', failure: 'server_unreachable' } as const
		}),
	)
}

/** L'issue d'un plan (docs/SPEC-ia.md §17.6) : le plan contrôlé, ou l'échec nommé du lot. */
export type IssuePlan =
	| { readonly outcome: 'plan'; readonly plans: readonly PlanDeFil[]; readonly rejected: number; readonly skipped: number }
	| { readonly outcome: 'failure'; readonly failure: EchecGeneration }

/**
 * Le flux NDJSON d'un plan (docs/SPEC-ia.md §17.6, comme le §11.1) : la première ligne part aussitôt, un battement tient la connexion
 * sous le délai de lecture de Kong, la dernière porte l'issue. **Le départ du client coupe la génération** (§17.8) : la voie ne reste pas
 * occupée par un plan que personne n'attend.
 */
function fluxPlan(d: DependancesIa, premiere: Record<string, unknown>, travail: (signal: AbortSignal) => Promise<IssuePlan>): Response {
	const encodeur = new TextEncoder()
	const coupure = new AbortController()
	let battement: ReturnType<typeof setInterval> | undefined
	const corps = new ReadableStream<Uint8Array>({
		start(controleur) {
			const ecrire = (ligne: unknown) => {
				try {
					controleur.enqueue(encodeur.encode(`${JSON.stringify(ligne)}\n`))
				} catch {
					// Le client est parti : la génération est coupée par `cancel`.
				}
			}
			ecrire(premiere)
			battement = setInterval(() => ecrire({ waiting: true }), d.battementMs)
			return travail(coupure.signal)
				.catch((): IssuePlan => {
					d.journaliser({ event: 'inbox_plan_failed', code: 'internal_error' })
					return { outcome: 'failure', failure: 'server_unreachable' }
				})
				.then((issue) => ecrire(issue))
				.finally(() => {
					clearInterval(battement)
					try {
						controleur.close()
					} catch {
						// déjà fermé par le départ du client
					}
				})
		},
		cancel() {
			clearInterval(battement)
			coupure.abort()
		},
	})
	return new Response(corps, {
		status: 202,
		headers: { 'content-type': 'application/x-ndjson; charset=utf-8', 'cache-control': 'no-store' },
	})
}

/**
 * La portée d'un lot (docs/SPEC-ia.md §17.6) : une description de portée de `CRM-156` qui désigne EXPLICITEMENT 1 à 5 fils d'un seul
 * espace. Sans fils cochés, la fonction ne lit rien : un lot ne se confond jamais avec « tout le filtre ». La base valide le reste.
 */
function porteeDeLot(scope: unknown): { readonly espace: string; readonly threads: number } | null {
	if (typeof scope !== 'object' || scope === null || Array.isArray(scope)) return null
	const { workspace_id: espace, threads } = scope as Record<string, unknown>
	if (typeof espace !== 'string' || !UUID.test(espace) || !Array.isArray(threads)) return null
	if (threads.length < 1 || threads.length > LOT_FILS) return null
	const valides = threads.every(
		(fil) =>
			typeof fil === 'object' &&
			fil !== null &&
			(fil as Record<string, unknown>).workspace_id === espace &&
			typeof (fil as Record<string, unknown>).thread_key === 'string' &&
			((fil as Record<string, unknown>).thread_key as string).length > 0 &&
			((fil as Record<string, unknown>).thread_key as string).length <= 2_000,
	)
	return valides ? { espace, threads: threads.length } : null
}

const estPorteeDeModification = (valeur: unknown): valeur is PorteeDeModification =>
	(PORTEES_DE_MODIFICATION as readonly unknown[]).includes(valeur)

/** Le contexte d'une modification : la composition déjà lue, l'occupation, la portée de la suggestion. */
async function contexteDe(
	d: DependancesIa,
	jeton: string,
	suggestion: Suggestion,
	composition: unknown,
): Promise<ContexteDeModification> {
	return {
		scope: suggestion.scope,
		composition,
		occupation: await d.lireOccupation(jeton, suggestion.workflow_id as string),
	}
}

export async function traiterIa(requete: Request, d: DependancesIa): Promise<Response> {
	const chemin = new URL(requete.url).pathname.split('/').filter(Boolean)
	// Le routeur principal transmet `/ia/…` : le premier segment est le nom de la fonction.
	const [, route, id, action] = chemin
	const cible = cibleDe(d.configuration, requete.headers)

	// `CRM-141` T2 : la passe des pastilles. Aucun navigateur ne l'appelle : `pg_cron`, sur le réseau interne, avec le
	// secret d'appel que la base vérifie (docs/SPEC-ia.md §15.4).
	if (route === 'labels' && id === 'evaluate' && chemin.length === 3) {
		if (requete.method !== 'POST') return repondre(405, { error: 'method_not_allowed' }, { allow: 'POST' })
		const secret = requete.headers.get(EN_TETE_DISPATCH_PASTILLES)?.trim() ?? ''
		if (secret === '' || !(await d.verifierDispatch(secret))) return repondre(401, { error: 'dispatch_refused' })
		// `CRM-163` (docs/SPEC-ia.md §16.3) : quelle qu'en soit l'issue, la passe rend le bail ; un appel refusé n'y touche pas.
		try {
			return repondre(200, await passePastilles(d, cible))
		} finally {
			await d.libererPasse()
		}
	}

	// `CRM-166` : le plan de l'assistant de l'inbox (docs/SPEC-ia.md §17.6). La personne est authentifiée par son jeton, la base lit
	// ce qu'elle voit, et RIEN n'est écrit : le plan est rendu à l'écran, qui l'applique par les gestes de la page.
	if (route === 'inbox' && id === 'plan' && chemin.length === 3) {
		if (requete.method !== 'POST') return repondre(405, { error: 'method_not_allowed' }, { allow: 'POST' })
		const jeton = jetonDe(requete)
		if (jeton === null) return repondre(401, { error: 'session_required' })
		const corps = await lireCorps(requete)
		const demande = typeof corps?.request === 'string' ? corps.request.trim() : ''
		const lot = porteeDeLot(corps?.scope)
		if (demande === '' || demande.length > DEMANDE_MAX || lot === null) return repondre(400, { error: 'invalid_request' })
		if (cible === null) return repondre(503, { error: 'assistant_unavailable', reason: 'key_missing' })
		// L'AUTORISATION AVANT LE MODÈLE : un espace qui n'est pas le sien ne déclenche aucun appel au serveur.
		const contexte = await d.lireContexteInbox(jeton, lot.espace)
		if (contexte === 'forbidden') return repondre(403, { error: 'forbidden' })
		if (contexte === null) return repondre(503, { error: 'read_failed' })
		const lus = await d.lireFilsInbox(jeton, corps?.scope)
		if (lus === 'forbidden') return repondre(403, { error: 'forbidden' })
		if (lus === 'invalid_scope') return repondre(400, { error: 'invalid_request' })
		if (lus === null) return repondre(503, { error: 'read_failed' })
		// Les fils qu'elle ne voit pas, ou qui ont disparu depuis : écartés, comptés, dits (docs/SPEC-ia.md §17.3).
		const ecartes = Math.max(0, lot.threads - lus.length)
		d.journaliser({ event: 'inbox_plan_started', threads: lus.length, skipped: ecartes, simulated: cible.simulated })
		return fluxPlan(d, { accepted: true, threads: lus.length }, async (signal) => {
			if (lus.length === 0) return { outcome: 'plan', plans: [], rejected: 0, skipped: ecartes }
			const demandeModele = demandeInbox(demande, lus, contexte)
			const issue = await d.genererInbox(cible, demandeModele.messages, demandeModele.schema, signal)
			if (!issue.ok) {
				d.journaliser({ event: 'inbox_plan_failed', code: issue.failure, simulated: cible.simulated })
				return { outcome: 'failure', failure: issue.failure }
			}
			const controle = controlerPlan(issue.contenu, demandeModele.cles)
			if (controle === null) {
				d.journaliser({ event: 'inbox_plan_failed', code: 'invalid_response', simulated: cible.simulated })
				return { outcome: 'failure', failure: 'invalid_response' }
			}
			// JAMAIS le texte d'une demande, d'un objet, d'une adresse ni d'un titre : des comptes (CLAUDE.md §20).
			d.journaliser({
				event: 'inbox_plan_written',
				duration_ms: issue.dureeMs,
				input_tokens: issue.jetonsEntree,
				output_tokens: issue.jetonsSortie,
				threads: lus.length,
				actions: controle.plans.reduce((somme, plan) => somme + plan.actions.length, 0),
				rejected: controle.rejected,
				skipped: ecartes,
				simulated: cible.simulated,
			})
			return { outcome: 'plan', plans: controle.plans, rejected: controle.rejected, skipped: ecartes }
		})
	}

	if (route === 'status' && id === undefined) {
		if (requete.method !== 'GET') return repondre(405, { error: 'method_not_allowed' }, { allow: 'GET' })
		const etat = await d.lireEtat(cible, d.configuration.model)
		return repondre(200, etat)
	}

	if (route === 'suggestions' && id === undefined) {
		if (requete.method !== 'POST') return repondre(405, { error: 'method_not_allowed' }, { allow: 'POST' })
		const jeton = jetonDe(requete)
		if (jeton === null) return repondre(401, { error: 'session_required' })
		const corps = await lireCorps(requete)
		const demande = texteBorne(corps?.request)
		const espace = typeof corps?.workspace_id === 'string' && UUID.test(corps.workspace_id) ? corps.workspace_id : null
		if (demande === null || espace === null) return repondre(400, { error: 'invalid_request' })
		// Créer : la portée `workflow`, sans cible. Modifier : une des trois portées, avec un workflow (§13.5).
		const portee = corps?.scope
		const workflowId = typeof corps?.workflow_id === 'string' && UUID.test(corps.workflow_id) ? corps.workflow_id : null
		const creer = portee === 'workflow' && (corps?.workflow_id === undefined || corps.workflow_id === null)
		const modifier = estPorteeDeModification(portee) && workflowId !== null
		if (!creer && !modifier) return repondre(400, { error: 'invalid_request' })
		if (cible === null) return repondre(503, { error: 'assistant_unavailable', reason: 'key_missing' })
		// La composition vivante est lue AVANT la création : un workflow illisible n'ouvre aucune suggestion.
		const composition = modifier ? await d.lireComposition(jeton, workflowId) : null
		if (modifier && composition === null) return repondre(404, { error: 'workflow_not_found' })
		const creation = await d.creerSuggestion(jeton, {
			workspace_id: espace,
			scope: portee as string,
			request: demande,
			...(modifier ? { workflow_id: workflowId } : {}),
		})
		if (!creation.ok) {
			return creation.status === 403 ? repondre(403, { error: 'forbidden' }) : repondre(400, { error: 'invalid_request' })
		}
		const contexte = modifier ? await contexteDe(d, jeton, creation.suggestion, composition) : null
		d.journaliser({ event: 'generation_started', route: 'suggestions', scope: portee, simulated: cible.simulated })
		return await mener(d, jeton, cible, creation.suggestion, demande, (catalogue, champsCommuns) =>
			messagesDePremiereGeneration(demande, catalogue, contexte, champsCommuns),
		)
	}

	if (route === 'suggestions' && id !== undefined && action === 'review' && chemin.length === 4) {
		if (requete.method !== 'POST') return repondre(405, { error: 'method_not_allowed' }, { allow: 'POST' })
		if (!UUID.test(id)) return repondre(404, { error: 'suggestion_not_found' })
		const jeton = jetonDe(requete)
		if (jeton === null) return repondre(401, { error: 'session_required' })
		const corps = await lireCorps(requete)
		const consigne = texteBorne(corps?.instruction)
		// Sans consigne, la seule revue permise est la reprise d'une première génération échouée : la suggestion
		// n'a alors aucune révision, et c'est sa demande qui est rejouée (docs/SPEC-ia.md §12.6). Une consigne
		// présente mais vide ou trop longue reste un refus.
		if (consigne === null && corps?.instruction !== undefined) return repondre(400, { error: 'invalid_instruction' })
		if (cible === null) return repondre(503, { error: 'assistant_unavailable', reason: 'key_missing' })
		if (consigne === null && (await d.lireDerniereRevision(jeton, id)) !== null) {
			return repondre(400, { error: 'invalid_instruction' })
		}

		const perime = new Date(d.maintenantMs() - VERROU_PERIME_MS).toISOString()
		const verrouillee = await d.verrouiller(jeton, id, perime)
		if (verrouillee === null) {
			// Pourquoi le verrou n'a pas été posé : relu avec le même jeton, sans rien révéler de plus.
			const lue = await d.lireSuggestion(jeton, id)
			if (lue === null) return repondre(404, { error: 'suggestion_not_found' })
			if (lue.status !== 'in_review') return repondre(409, { error: 'suggestion_frozen' })
			return repondre(409, { error: 'generation_in_progress' })
		}
		const derniere = await d.lireDerniereRevision(jeton, id)
		// Une modification : le workflow vivant est RELU au moment de la revue. Illisible alors que la suggestion
		// vient d'être verrouillée par un administrateur, il a été supprimé — et la suggestion avec lui (cascade).
		let contexte: ContexteDeModification | null = null
		if (verrouillee.workflow_id !== null) {
			const composition = await d.lireComposition(jeton, verrouillee.workflow_id)
			if (composition === null) return repondre(404, { error: 'suggestion_not_found' })
			contexte = await contexteDe(d, jeton, verrouillee, composition)
		}
		d.journaliser({ event: 'generation_started', route: 'review', scope: verrouillee.scope, simulated: cible.simulated })
		return await mener(d, jeton, cible, verrouillee, consigne ?? verrouillee.request, (catalogue, champsCommuns) =>
			derniere === null
				? messagesDePremiereGeneration(
						consigne === null ? verrouillee.request : `${verrouillee.request}\n\n${consigne}`,
						catalogue,
						contexte,
						champsCommuns,
					)
				: messagesDeRevue(verrouillee.request, derniere.proposal, derniere.defects, consigne ?? '', catalogue, contexte, champsCommuns),
		)
	}

	return repondre(404, { error: 'unknown_route' })
}
