// @spec CRM-166 (docs/BACKLOG.md) — `generer` accepte un signal externe : le départ du client coupe la génération d'un plan (docs/SPEC-ia.md §17.8)
// @spec CRM-097 (docs/BACKLOG.md) — tranche T1 : le client du serveur Ollama
// @spec docs/SPEC-ia.md §3 (usage : sortie structurée, température basse, borne de 120 s, aucune
//       nouvelle tentative ; refus traduits), §11.3 (état : raisons `key_rejected`, `server_unreachable`,
//       `model_missing`), §11.4 (codes d'échec) ; docs/JOURNAL.md décision 617
// @spec CRM-141 (docs/BACKLOG.md) — tranche T2 : la température est un paramètre — 0 pour l'évaluation des pastilles,
//       0,2 par défaut pour l'assistant de conception, inchangé (docs/SPEC-ia.md §15.2)
//
// Module pur : `fetch` et les bornes sont injectés, ce qui rend chaque refus prouvable sans réseau. Aucun
// message brut du serveur ni du modèle ne ressort : seulement un code stable.

import type { Cible } from './configuration.ts'

type Fetch = (url: string, init?: RequestInit) => Promise<Response>

export const BORNE_ETAT_MS = 5_000
export const BORNE_GENERATION_MS = 120_000
export const TEMPERATURE = 0.2

export type RaisonIndisponible = 'key_missing' | 'server_unreachable' | 'key_rejected' | 'model_missing'
export type EchecGeneration = 'timeout' | 'server_unreachable' | 'key_rejected' | 'invalid_response'

export type Etat =
	| { readonly available: true; readonly model: string }
	| { readonly available: false; readonly reason: RaisonIndisponible; readonly model: string }

export type Message = { readonly role: 'system' | 'user'; readonly content: string }

export type Generation =
	| {
			readonly ok: true
			readonly contenu: unknown
			readonly jetonsEntree: number
			readonly jetonsSortie: number
			readonly dureeMs: number
	  }
	| { readonly ok: false; readonly failure: EchecGeneration }

const entetes = (cible: Cible) => ({
	authorization: `Bearer ${cible.key}`,
	'content-type': 'application/json',
	accept: 'application/json',
})

/**
 * Le dépassement de borne se reconnaît à son NOM, pas à sa classe : selon le runtime, l'erreur d'un
 * `AbortSignal.timeout` n'est pas une instance du même `DOMException` (mesuré sous Vitest et jsdom).
 */
const estDelai = (erreur: unknown) => {
	const nom = typeof erreur === 'object' && erreur !== null ? (erreur as { name?: unknown }).name : undefined
	return nom === 'TimeoutError' || nom === 'AbortError'
}

/** `401` : clé absente ; `403` : clé refusée pour cette origine (mesuré, docs/SPEC-ia.md §3). */
const estRefusDeCle = (statut: number) => statut === 401 || statut === 403

/** L'état : le serveur répond-il à cette clé, et sert-il le modèle configuré ? */
export async function lireEtat(
	cible: Cible | null,
	modele: string,
	requete: Fetch,
	borneMs = BORNE_ETAT_MS,
): Promise<Etat> {
	if (cible === null) return { available: false, reason: 'key_missing', model: modele }
	try {
		const reponse = await requete(`${cible.hote}/api/tags`, {
			headers: entetes(cible),
			signal: AbortSignal.timeout(borneMs),
		})
		if (estRefusDeCle(reponse.status)) return { available: false, reason: 'key_rejected', model: modele }
		if (!reponse.ok) return { available: false, reason: 'server_unreachable', model: modele }
		const corps = (await reponse.json()) as { models?: { name?: unknown }[] }
		const servis = Array.isArray(corps.models) ? corps.models.map((m) => m?.name) : []
		return servis.includes(modele)
			? { available: true, model: modele }
			: { available: false, reason: 'model_missing', model: modele }
	} catch {
		return { available: false, reason: 'server_unreachable', model: modele }
	}
}

/**
 * Une génération à sortie STRUCTURÉE : le schéma JSON est passé en `format`, et le contenu rendu est
 * analysé ici. Un contenu qui n'est pas du JSON est une `invalid_response` — sa conformité au schéma du
 * produit est jugée ensuite, par `controlerProposition`.
 */
export async function generer(
	cible: Cible,
	modele: string,
	contexte: number,
	messages: readonly Message[],
	schema: unknown,
	requete: Fetch,
	maintenantMs: () => number = () => Date.now(),
	borneMs = BORNE_GENERATION_MS,
	temperature = TEMPERATURE,
	/** `CRM-166` : le départ du client coupe la génération (docs/SPEC-ia.md §17.8) — la voie ne reste pas occupée pour rien. */
	signalExterne?: AbortSignal,
): Promise<Generation> {
	const debut = maintenantMs()
	let reponse: Response
	try {
		reponse = await requete(`${cible.hote}/api/chat`, {
			method: 'POST',
			headers: entetes(cible),
			body: JSON.stringify({
				model: modele,
				stream: false,
				format: schema,
				options: { num_ctx: contexte, temperature },
				messages,
			}),
			signal: signalExterne === undefined ? AbortSignal.timeout(borneMs) : AbortSignal.any([AbortSignal.timeout(borneMs), signalExterne]),
		})
	} catch (erreur) {
		return { ok: false, failure: estDelai(erreur) ? 'timeout' : 'server_unreachable' }
	}
	if (estRefusDeCle(reponse.status)) return { ok: false, failure: 'key_rejected' }
	if (!reponse.ok) return { ok: false, failure: 'server_unreachable' }
	try {
		const corps = (await reponse.json()) as {
			message?: { content?: unknown }
			prompt_eval_count?: unknown
			eval_count?: unknown
		}
		const texte = corps.message?.content
		if (typeof texte !== 'string') return { ok: false, failure: 'invalid_response' }
		const contenu: unknown = JSON.parse(texte)
		const compte = (valeur: unknown) => (typeof valeur === 'number' && valeur >= 0 ? Math.round(valeur) : 0)
		return {
			ok: true,
			contenu,
			jetonsEntree: compte(corps.prompt_eval_count),
			jetonsSortie: compte(corps.eval_count),
			dureeMs: Math.max(0, maintenantMs() - debut),
		}
	} catch (erreur) {
		return { ok: false, failure: estDelai(erreur) ? 'timeout' : 'invalid_response' }
	}
}
