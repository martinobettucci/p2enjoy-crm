// @spec CRM-097 (docs/BACKLOG.md) — tranche T2.c : ce que l'écran de l'assistant IA lit, envoie et refuse
// @spec docs/SPEC-ia.md §11.1 (le flux NDJSON : l'identifiant d'abord, un battement, l'issue en dernier), §11.3 et
//       §12.6 (les routes de la fonction `ai` et leurs réponses), §12.2 (corriger par PostgREST), §12.3 (accepter
//       par la RPC et ses refus), §12.4 (abandonner), §12.5 (l'écran), §12.7 (les refus traduits)
// @spec CRM-097 tranche T3.c — docs/SPEC-ia.md §13.2 (la composition vivante et l'occupation, lues sous la RLS),
//       §13.4 (accepter une modification : le point de retour ; `workflow_modified` en `PT409`, « workflow archive »),
//       §13.5 (portée et cible envoyées à la fonction ; `workflow_not_found`), §13.6 (les suggestions d'un
//       workflow) ; décision 620
// @spec CRM-112 (docs/BACKLOG.md) tranche T2.d.3 — docs/SPEC-ia.md §12.5 (l'aperçu lit les champs communs de l'espace
//       de la suggestion, archivés compris, sous la RLS, pour nommer ceux que `required_common_fields` vise) ;
//       docs/SPEC-champs-communs.md §4 (tout membre lit les définitions) ; décision 825
// @spec docs/SPEC-webapp.md §6.4 (contrat asynchrone : une panne n'est jamais un succès) ; CLAUDE.md §10
//
// Ce module ne rend rien : il appelle et CLASSE. Les refus sont classés ici, à un seul endroit, et l'écran les
// traduit. Aucune règle n'y vit : qui peut demander, corriger, accepter ou abandonner, la base en décide ; un
// non-administrateur reçoit son refus réel, jamais une commande éteinte d'avance.

import { classerErreur, enErreur, pret, type EtatAsync } from './async'
import type { PropositionIa } from './brouillon-ia'
import { normaliser } from './brouillon-ia'
import type { Database } from './database.types'
import { cleAnonymeCrm, porteurJeton, urlApiCrm, type ClientCrm } from './supabase'

// ---------------------------------------------------------------------------------------------
// Les données
// ---------------------------------------------------------------------------------------------

/** Un défaut tel que la base l'écrit (docs/SPEC-ia.md §12.1). */
export type DefautIa = { readonly code: string; readonly path: string; readonly values: Readonly<Record<string, unknown>> }

export type EchecGeneration = 'timeout' | 'server_unreachable' | 'key_rejected' | 'invalid_response'

/** Les portées d'une modification ; `workflow` est celle d'une création (docs/SPEC-ia.md §13.5). */
export type PorteeModification = 'steps' | 'transitions' | 'fields'
export const PORTEES_MODIFICATION: readonly PorteeModification[] = ['steps', 'transitions', 'fields']
export const estPorteeModification = (valeur: unknown): valeur is PorteeModification =>
	(PORTEES_MODIFICATION as readonly unknown[]).includes(valeur)

export type SuggestionEnRevue = {
	readonly id: string
	readonly scope: string
	readonly request: string
	readonly created_at: string
	readonly generating_since: string | null
	readonly last_error: EchecGeneration | null
}

export type SuggestionIa = SuggestionEnRevue & {
	readonly status: 'in_review' | 'accepted' | 'abandoned'
	/** L'espace de la suggestion : celui dont les champs communs sont lus (`CRM-112` T2.d.3). */
	readonly workspace_id: string
	/** Le workflow qu'elle fait évoluer ; `null` pour une création. */
	readonly workflow_id: string | null
	readonly created_workflow_id: string | null
	readonly rollback_version_id: string | null
}

export type RevisionIa = {
	readonly id: string
	readonly number: number
	readonly origin: 'ai' | 'correction'
	readonly instruction: string | null
	readonly proposal: PropositionIa
	readonly defects: readonly DefautIa[]
	readonly model: string | null
	readonly created_at: string
}

/** Une suggestion et ses révisions, la plus récente d'abord. */
export type SuggestionLue = { readonly suggestion: SuggestionIa; readonly revisions: readonly RevisionIa[] }

export const COLONNES_SUGGESTION =
	'id, workspace_id, scope, request, status, created_at, generating_since, last_error, workflow_id, created_workflow_id, rollback_version_id'
const COLONNES_EN_REVUE = 'id, scope, request, created_at, generating_since, last_error'
export const COLONNES_REVISION = 'id, number, origin, instruction, proposal, defects, model, created_at'

/** Un verrou de génération plus ancien est périmé : la fonction qui l'avait posé a disparu (§11.4). */
export const VERROU_PERIME_MS = 180_000

/** Une génération est en vol si son verrou est posé et frais. */
export function generationEnVol(suggestion: Pick<SuggestionEnRevue, 'generating_since'>, maintenantMs: number): boolean {
	if (suggestion.generating_since === null) return false
	const depuis = Date.parse(suggestion.generating_since)
	return Number.isFinite(depuis) && maintenantMs - depuis < VERROU_PERIME_MS
}

// ---------------------------------------------------------------------------------------------
// Les lectures, sous la RLS : un non-administrateur ne lit rien, et l'écran ne rend alors rien
// ---------------------------------------------------------------------------------------------

/** Les suggestions de création de workflow encore en revue, les plus récentes d'abord (§12.5). */
export async function lireSuggestionsEnRevue(
	client: ClientCrm,
	/** `CRM-161` T2.c (docs/SPEC-espace-courant.md §15.4 bis, décision 974) : celles de cet espace seul ; omis, tout ce que la RLS rend. */
	idWorkspace?: string,
): Promise<EtatAsync<readonly SuggestionEnRevue[]>> {
	try {
		const toutes = client.from('ai_suggestions').select(COLONNES_EN_REVUE)
		const reponse = await (idWorkspace === undefined ? toutes : toutes.eq('workspace_id', idWorkspace))
			.eq('status', 'in_review')
			.is('workflow_id', null)
			.order('created_at', { ascending: false })
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		return pret(reponse.data as readonly SuggestionEnRevue[])
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Les suggestions en revue QUI FONT ÉVOLUER ce workflow, les plus récentes d'abord (§13.6). */
export async function lireSuggestionsDuWorkflow(
	client: ClientCrm,
	idWorkflow: string,
): Promise<EtatAsync<readonly SuggestionEnRevue[]>> {
	try {
		const reponse = await client
			.from('ai_suggestions')
			.select(COLONNES_EN_REVUE)
			.eq('status', 'in_review')
			.eq('workflow_id', idWorkflow)
			.order('created_at', { ascending: false })
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		return pret(reponse.data as readonly SuggestionEnRevue[])
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Le workflow qu'une suggestion fait évoluer, tel que la base le rend (§13.2). */
export type WorkflowVivant = { readonly composition: PropositionIa; readonly occupation: Readonly<Record<string, number>> }

/**
 * La composition vivante et l'occupation (`workflow_proposal`, `occupation_du_workflow`, SECURITY INVOKER).
 * `null` : le workflow n'est pas lisible.
 */
export async function lireWorkflowVivant(client: ClientCrm, idWorkflow: string): Promise<EtatAsync<WorkflowVivant | null>> {
	try {
		const [composition, occupation] = await Promise.all([
			client.rpc('workflow_proposal', { p_workflow: idWorkflow }),
			client.rpc('occupation_du_workflow', { p_workflow: idWorkflow }),
		])
		if (composition.error !== null) return enErreur(classerErreur(composition.status, composition.error.message))
		if (occupation.error !== null) return enErreur(classerErreur(occupation.status, occupation.error.message))
		if (composition.data === null || typeof composition.data !== 'object' || Array.isArray(composition.data)) return pret(null)
		const nombres =
			occupation.data !== null && typeof occupation.data === 'object' && !Array.isArray(occupation.data)
				? Object.fromEntries(Object.entries(occupation.data).filter((e): e is [string, number] => typeof e[1] === 'number'))
				: {}
		return pret({ composition: composition.data as unknown as PropositionIa, occupation: nombres })
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Un champ commun de l'espace, tel que l'aperçu le nomme : sa clé, son libellé, et s'il est archivé. */
export type ChampCommunIa = { readonly cle: string; readonly libelle: string; readonly archive: boolean }

/**
 * Les champs communs d'un espace, archivés compris — un champ archivé qu'une proposition exige se nomme et porte
 * « Archivé » (docs/DESIGN_SYSTEM.md §5.52 ter). Filtrés par l'espace de la suggestion : la clé n'est unique que dans
 * son espace.
 */
export async function lireChampsCommuns(client: ClientCrm, idEspace: string): Promise<EtatAsync<readonly ChampCommunIa[]>> {
	try {
		const reponse = await client
			.from('card_common_fields')
			.select('key, label, archived_at')
			.eq('workspace_id', idEspace)
			.order('position')
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		return pret(reponse.data.map((c) => ({ cle: c.key, libelle: c.label, archive: c.archived_at !== null })))
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Le numéro de la version publiée en point de retour (§13.4) ; `null` s'il n'est pas lisible. */
export async function lireNumeroVersion(client: ClientCrm, idVersion: string): Promise<number | null> {
	try {
		const reponse = await client.from('workflow_versions').select('version_number').eq('id', idVersion).maybeSingle()
		return reponse.error === null && reponse.data !== null ? reponse.data.version_number : null
	} catch {
		return null
	}
}

/** Une suggestion et son historique. `null` : elle n'est pas (ou plus) lisible. */
export async function lireSuggestion(client: ClientCrm, id: string): Promise<EtatAsync<SuggestionLue | null>> {
	try {
		const [suggestion, revisions] = await Promise.all([
			client.from('ai_suggestions').select(COLONNES_SUGGESTION).eq('id', id).maybeSingle(),
			client.from('ai_suggestion_revisions').select(COLONNES_REVISION).eq('suggestion_id', id).order('number', { ascending: false }),
		])
		if (suggestion.error !== null) return enErreur(classerErreur(suggestion.status, suggestion.error.message))
		if (revisions.error !== null) return enErreur(classerErreur(revisions.status, revisions.error.message))
		if (suggestion.data === null) return pret(null)
		return pret({
			suggestion: suggestion.data as SuggestionIa,
			revisions: revisions.data as unknown as readonly RevisionIa[],
		})
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

// ---------------------------------------------------------------------------------------------
// La fonction `ai` : l'état, et les deux générations, lues comme un flux
// ---------------------------------------------------------------------------------------------

/** Ce qu'il faut pour appeler la fonction sans `supabase-js` : son adresse, la clé anonyme, le jeton de session. */
export type AccesAssistant = {
	readonly url: string
	readonly cleAnonyme: string
	readonly jeton: () => string | null
	readonly requete?: (url: string, init?: RequestInit) => Promise<Response>
}

export const accesAssistantCrm: AccesAssistant | null =
	urlApiCrm === null || cleAnonymeCrm === null ? null : { url: urlApiCrm, cleAnonyme: cleAnonymeCrm, jeton: () => porteurJeton.lire() }

export type RaisonIndisponible = 'key_missing' | 'server_unreachable' | 'key_rejected' | 'model_missing'
export type EtatAssistant = { readonly available: boolean; readonly reason?: RaisonIndisponible; readonly model: string }

const enTetes = (acces: AccesAssistant): Record<string, string> => {
	const jeton = acces.jeton()
	return {
		apikey: acces.cleAnonyme,
		'content-type': 'application/json',
		...(jeton === null ? {} : { authorization: `Bearer ${jeton}` }),
	}
}
const appeler = (acces: AccesAssistant, chemin: string, init: RequestInit) =>
	(acces.requete ?? fetch)(`${acces.url.replace(/\/+$/, '')}/functions/v1/ai/${chemin}`, init)

/** L'état de l'assistant (`GET /ai/status`) ; `null` si la fonction ne répond pas. */
export async function lireEtatAssistant(acces: AccesAssistant): Promise<EtatAssistant | null> {
	try {
		const reponse = await appeler(acces, 'status', { headers: enTetes(acces) })
		if (!reponse.ok) return null
		const corps = (await reponse.json()) as Partial<EtatAssistant>
		return typeof corps.available === 'boolean' && typeof corps.model === 'string' ? (corps as EtatAssistant) : null
	} catch {
		return null
	}
}

export type IssueFlux =
	| { readonly outcome: 'revision'; readonly defects: number }
	| { readonly outcome: 'failure'; readonly failure: EchecGeneration }
	| { readonly outcome: 'superseded' }

export type RefusGeneration =
	| 'workflow_not_found'
	| 'invalid_request'
	| 'invalid_instruction'
	| 'session'
	| 'refuse'
	| 'indisponible'
	| 'introuvable'
	| 'figee'
	| 'en_cours'
	| 'reseau'
	| 'inconnu'

/**
 * L'issue d'une génération. `fini` porte `issue: null` quand le flux s'est fermé sans la dire — connexion
 * coupée : l'écran relit alors la suggestion, seule source de vérité (§11.1).
 */
export type ResultatGeneration =
	| { readonly statut: 'fini'; readonly suggestionId: string; readonly issue: IssueFlux | null }
	| { readonly statut: 'refus'; readonly refus: RefusGeneration; readonly raison?: RaisonIndisponible }

/** Lit un flux NDJSON jusqu'au bout ; la première ligne porteuse d'un identifiant est signalée aussitôt. */
export async function lireFlux(
	reponse: Response,
	surIdentifiant: (id: string) => void,
): Promise<{ readonly suggestionId: string | null; readonly issue: IssueFlux | null }> {
	let suggestionId: string | null = null
	let issue: IssueFlux | null = null
	const traiter = (ligne: string) => {
		if (ligne.trim() === '') return
		let objet: Record<string, unknown>
		try {
			objet = JSON.parse(ligne) as Record<string, unknown>
		} catch {
			return
		}
		if (typeof objet.suggestion_id === 'string' && suggestionId === null) {
			suggestionId = objet.suggestion_id
			surIdentifiant(objet.suggestion_id)
		} else if (objet.outcome === 'revision' && typeof objet.defects === 'number') {
			issue = { outcome: 'revision', defects: objet.defects }
		} else if (objet.outcome === 'failure' && typeof objet.failure === 'string') {
			issue = { outcome: 'failure', failure: objet.failure as EchecGeneration }
		} else if (objet.outcome === 'superseded') {
			issue = { outcome: 'superseded' }
		}
	}
	const lecteur = reponse.body?.getReader()
	if (lecteur === undefined) {
		;(await reponse.text()).split('\n').forEach(traiter)
		return { suggestionId, issue }
	}
	const decodeur = new TextDecoder()
	let reste = ''
	try {
		for (let morceau = await lecteur.read(); !morceau.done; morceau = await lecteur.read()) {
			reste += decodeur.decode(morceau.value, { stream: true })
			const lignes = reste.split('\n')
			reste = lignes.pop() ?? ''
			lignes.forEach(traiter)
		}
	} catch {
		// Le flux coupé en route : ce qui a été lu reste vrai, l'issue manquera et l'écran relira.
	}
	traiter(reste)
	return { suggestionId, issue }
}

async function refusDe(reponse: Response): Promise<{ refus: RefusGeneration; raison?: RaisonIndisponible }> {
	let corps: { error?: string; reason?: RaisonIndisponible } = {}
	try {
		corps = (await reponse.json()) as typeof corps
	} catch {
		// un corps illisible ne change pas le statut
	}
	switch (reponse.status) {
		case 400:
			return { refus: corps.error === 'invalid_instruction' ? 'invalid_instruction' : 'invalid_request' }
		case 401:
			return { refus: 'session' }
		case 403:
			return { refus: 'refuse' }
		case 404:
			return { refus: corps.error === 'workflow_not_found' ? 'workflow_not_found' : 'introuvable' }
		case 409:
			return { refus: corps.error === 'suggestion_frozen' ? 'figee' : 'en_cours' }
		case 503:
			return corps.reason === undefined ? { refus: 'indisponible' } : { refus: 'indisponible', raison: corps.reason }
		default:
			return { refus: 'inconnu' }
	}
}

async function generer(
	acces: AccesAssistant,
	chemin: string,
	corps: unknown,
	surIdentifiant: (id: string) => void,
	idConnu: string | null,
): Promise<ResultatGeneration> {
	let reponse: Response
	try {
		reponse = await appeler(acces, chemin, { method: 'POST', headers: enTetes(acces), body: JSON.stringify(corps) })
	} catch {
		return { statut: 'refus', refus: 'reseau' }
	}
	if (reponse.status !== 202) return { statut: 'refus', ...(await refusDe(reponse)) }
	const lu = await lireFlux(reponse, surIdentifiant)
	const suggestionId = lu.suggestionId ?? idConnu
	return suggestionId === null ? { statut: 'refus', refus: 'inconnu' } : { statut: 'fini', suggestionId, issue: lu.issue }
}

/** Le workflow qu'une suggestion fait évoluer, et ce qu'elle en fait évoluer (docs/SPEC-ia.md §13.5). */
export type CibleModification = { readonly portee: PorteeModification; readonly idWorkflow: string }

/**
 * Crée une suggestion et mène sa première génération (`POST /ai/suggestions`) : un workflow neuf, ou — avec une
 * cible — l'évolution d'un workflow existant.
 */
export function genererSuggestion(
	acces: AccesAssistant,
	idWorkspace: string,
	demande: string,
	surIdentifiant: (id: string) => void,
	cible: CibleModification | null = null,
): Promise<ResultatGeneration> {
	const corps =
		cible === null
			? { workspace_id: idWorkspace, scope: 'workflow', request: demande }
			: { workspace_id: idWorkspace, scope: cible.portee, workflow_id: cible.idWorkflow, request: demande }
	return generer(acces, 'suggestions', corps, surIdentifiant, null)
}

/**
 * Revoit une suggestion (`POST /ai/suggestions/:id/review`). Sans consigne, c'est la reprise d'une première
 * génération échouée : le corps ne porte alors pas de consigne du tout (§12.6).
 */
export function revoirSuggestion(acces: AccesAssistant, id: string, consigne: string | null): Promise<ResultatGeneration> {
	return generer(acces, `suggestions/${id}/review`, consigne === null ? {} : { instruction: consigne }, () => {}, id)
}

// ---------------------------------------------------------------------------------------------
// Corriger, accepter, abandonner — par PostgREST, sous la RLS et les gestes de la base
// ---------------------------------------------------------------------------------------------

export type RefusCorrection = 'refuse' | 'introuvable' | 'figee' | 'en_cours' | 'mal_formee' | 'panne'
export type ResultatCorrection =
	| { readonly ok: true; readonly revision: RevisionIa }
	| { readonly ok: false; readonly refus: RefusCorrection }

/** Écrit une révision `correction` : la proposition entière ; la base en calcule les défauts (§12.2). */
export async function enregistrerCorrection(client: ClientCrm, id: string, proposition: PropositionIa): Promise<ResultatCorrection> {
	try {
		const reponse = await client
			.from('ai_suggestion_revisions')
			// `number` et `workspace_id` sont écrits par le trigger, et le client n'a AUCUN privilège sur eux ; le
			// générateur les voit pourtant obligatoires (ce qui lui échappe, `database.types.test-d.ts`). Même
			// conversion que `administration-arborescence.ts` pour un `position` posé par la base.
			.insert({ suggestion_id: id, origin: 'correction', proposal: normaliser(proposition) } as unknown as Database['public']['Tables']['ai_suggestion_revisions']['Insert'])
			.select(COLONNES_REVISION)
			.single()
		if (reponse.error === null) return { ok: true, revision: reponse.data as unknown as RevisionIa }
		const { code, message } = reponse.error
		if (code === '42501') return { ok: false, refus: 'refuse' }
		if (code === 'PT404') return { ok: false, refus: 'introuvable' }
		if (code === '22023') return { ok: false, refus: 'mal_formee' }
		if (code === 'P0001' && message === 'suggestion_frozen') return { ok: false, refus: 'figee' }
		if (code === 'P0001' && message === 'generation_in_progress') return { ok: false, refus: 'en_cours' }
		return { ok: false, refus: 'panne' }
	} catch {
		return { ok: false, refus: 'panne' }
	}
}

export type RefusAcceptation =
	| 'workflow_modifie'
	| 'workflow_archive'
	| 'session'
	| 'introuvable'
	| 'figee'
	| 'en_cours'
	| 'aucune_revision'
	| 'non_conforme'
	| 'panne'
export type ResultatAcceptation =
	| { readonly ok: true; readonly idWorkflow: string }
	| { readonly ok: false; readonly refus: RefusAcceptation; readonly defauts?: number }

const FORME_IDENTIFIANT = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const REFUS_ACCEPTATION: Readonly<Record<string, RefusAcceptation>> = {
	'suggestion_frozen': 'figee',
	'generation_in_progress': 'en_cours',
	'no_revision': 'aucune_revision',
	'proposal_not_conforming': 'non_conforme',
	'workflow archive': 'workflow_archive',
}

/**
 * Accepte une suggestion (`public.accepter_suggestion_ia`, §12.3, §13.4) : rend le workflow créé — ou, pour une
 * modification, le workflow modifié. `PT409` : le workflow a bougé depuis la suggestion, une revue est nécessaire.
 */
export async function accepterSuggestion(client: ClientCrm, id: string): Promise<ResultatAcceptation> {
	try {
		const reponse = await client.rpc('accept_ai_suggestion', { p_suggestion: id })
		if (reponse.error === null) {
			return typeof reponse.data === 'string' && FORME_IDENTIFIANT.test(reponse.data)
				? { ok: true, idWorkflow: reponse.data }
				: { ok: false, refus: 'panne' }
		}
		const { code, message, details } = reponse.error
		if (code === '42501') return { ok: false, refus: 'session' }
		if (code === 'PT404') return { ok: false, refus: 'introuvable' }
		if (code === 'PT409') return { ok: false, refus: 'workflow_modifie' }
		const refus = code === 'P0001' ? REFUS_ACCEPTATION[message] : undefined
		if (refus === 'non_conforme') {
			const nombre = Number.parseInt(details ?? '', 10)
			return Number.isFinite(nombre) ? { ok: false, refus, defauts: nombre } : { ok: false, refus }
		}
		return { ok: false, refus: refus ?? 'panne' }
	} catch {
		return { ok: false, refus: 'panne' }
	}
}

export type ResultatAbandon = { readonly ok: true } | { readonly ok: false; readonly refus: 'sans_effet' | 'figee' | 'panne' }

/**
 * Abandonne une suggestion (§12.4). Zéro ligne rendue est l'issue « sans effet » — suggestion illisible ou non
 * administrée — : l'annoncer comme un abandon serait annoncer ce qui n'a pas eu lieu.
 */
export async function abandonnerSuggestion(client: ClientCrm, id: string): Promise<ResultatAbandon> {
	try {
		const reponse = await client.from('ai_suggestions').update({ status: 'abandoned' }).eq('id', id).select('id')
		if (reponse.error === null) return reponse.data.length === 1 ? { ok: true } : { ok: false, refus: 'sans_effet' }
		if (reponse.error.code === 'P0001' && reponse.error.message === 'suggestion_frozen') return { ok: false, refus: 'figee' }
		return { ok: false, refus: 'panne' }
	} catch {
		return { ok: false, refus: 'panne' }
	}
}

/**
 * Un horodatage en donnée technique — date et heure courtes (docs/DESIGN_SYSTEM.md §2) —, ou `null` pour une
 * valeur que `Date` ne sait pas lire : jamais « Invalid Date » à l'écran (règle de `entete-card.ts`).
 */
export function formaterHorodatage(valeur: string, style: 'date-heure' | 'heure' = 'date-heure', locale = 'fr-FR'): string | null {
	const date = new Date(valeur)
	if (Number.isNaN(date.getTime())) return null
	return new Intl.DateTimeFormat(locale, style === 'heure' ? { timeStyle: 'short' } : { dateStyle: 'short', timeStyle: 'short' }).format(date)
}
