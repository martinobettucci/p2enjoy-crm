// @spec CRM-166 (docs/BACKLOG.md) — les scénarios `inbox`, `inbox_slow` et `inbox_invalid` du simulateur (docs/SPEC-ia.md §17.9)
// @spec CRM-097 (docs/BACKLOG.md) — tranche T1 : la configuration de l'assistant IA et sa cible
// @spec docs/SPEC-ia.md §3 (les quatre variables `OLLAMA_*`), §4 (mode dégradé), §11.6 (le simulateur,
//       instrumentation du seul développement) ; docs/JOURNAL.md décision 617 ; tranche T3.b : le scénario
//       `modification` (docs/SPEC-ia.md §13.5, décision 620)
// @spec CRM-112 (docs/BACKLOG.md) — tranche T7 : le scénario `common_field` du simulateur (docs/SPEC-ia.md §14.11, décision 851)
// @spec CRM-141 (docs/BACKLOG.md) — tranche T2 : les scénarios `labels` et `outage` du simulateur (docs/SPEC-ia.md §15.5)
// @spec CRM-163 (docs/BACKLOG.md) — le scénario `labels_slow` du simulateur (docs/SPEC-ia.md §16.6)
//
// Module pur. La clé n'est lue qu'ici et ne ressort que dans l'en-tête `Authorization` de l'appel au
// serveur : aucune réponse ni aucun journal ne la porte.

type LireEnv = (nom: string) => string | undefined

/** Défauts du gabarit (`.env.example` §13). */
export const MODELE_PAR_DEFAUT = 'gemma4:e2b'
export const CONTEXTE_PAR_DEFAUT = 36_864

/** L'en-tête qui choisit un scénario du simulateur — honoré en développement SEULEMENT. */
export const EN_TETE_SIMULATEUR = 'x-ai-simulator'
/** `modification` (`CRM-097` T3.b, docs/SPEC-ia.md §13.5) : une cible dérivée du workflow vivant envoyé au modèle. */
/** `catalog` (`CRM-113` T2, docs/SPEC-ia.md §14.6) : un nœud du catalogue renommé, un nœud redéclaré, un champ natif. */
/** `common_field` (`CRM-112` T7, docs/SPEC-ia.md §14.11) : un champ `siret` qui reprend un champ de l'affaire de l'espace. */
export const SCENARIOS_SIMULATEUR = [
	'valid',
	'inconsistent',
	'invalid',
	'key_rejected',
	'modification',
	'catalog',
	'common_field',
	// `CRM-141` T2 (docs/SPEC-ia.md §15.5) : `labels`, déterministe ; `outage`, un `500` à chaque génération.
	'labels',
	'outage',
	// `CRM-163` (docs/SPEC-ia.md §16.6) : `labels_slow`, la réponse de `labels` après une attente de 4 s.
	'labels_slow',
	// `CRM-166` (docs/SPEC-ia.md §17.9) : `inbox`, déterministe, avec un fil et une cible que la fonction doit rejeter ; `inbox_slow`, la
	// réponse de `inbox` après 4 s ; `inbox_invalid`, un JSON hors schéma.
	'inbox',
	'inbox_slow',
	'inbox_invalid',
] as const

export type ConfigurationIa = {
	readonly hote: string | null
	readonly key: string | null
	readonly model: string
	readonly contexte: number
	/** Posée par le seul `docker-compose.dev.yml` ; absente en production. */
	readonly hoteSimulateur: string | null
}

/** Une cible d'appel : le serveur réel, ou le simulateur pour une preuve. */
export type Cible = { readonly hote: string; readonly key: string; readonly simulated: boolean }

const sansBarreFinale = (valeur: string) => valeur.trim().replace(/\/+$/, '')

export function lireConfiguration(lire: LireEnv): ConfigurationIa {
	const hote = lire('OLLAMA_HOST')
	const cle = lire('OLLAMA_API_KEY')?.trim()
	const modele = lire('OLLAMA_MODEL')?.trim()
	const contexte = Number.parseInt(lire('OLLAMA_CONTEXT_LENGTH') ?? '', 10)
	const simulateur = lire('AI_SIMULATOR_HOST')
	return {
		hote: hote && hote.trim() !== '' ? sansBarreFinale(hote) : null,
		key: cle && cle !== '' ? cle : null,
		model: modele && modele !== '' ? modele : MODELE_PAR_DEFAUT,
		contexte: Number.isInteger(contexte) && contexte > 0 ? contexte : CONTEXTE_PAR_DEFAUT,
		hoteSimulateur: simulateur && simulateur.trim() !== '' ? sansBarreFinale(simulateur) : null,
	}
}

/**
 * La cible de cette requête, ou `null` si l'assistant n'a ni serveur ni clé.
 *
 * Le simulateur n'est visé que si la configuration le CONNAÎT — la variable n'existe qu'en
 * développement — ET que la requête le demande par un scénario connu. En production, l'en-tête est
 * ignoré : la cible reste le serveur réel (docs/SPEC-ia.md §11.6). Le scénario voyage comme clé du
 * simulateur (`simule-<scénario>`), là où le serveur réel attend la sienne.
 */
export function cibleDe(configuration: ConfigurationIa, entetes: Headers): Cible | null {
	const scenario = entetes.get(EN_TETE_SIMULATEUR)
	if (
		configuration.hoteSimulateur !== null &&
		scenario !== null &&
		(SCENARIOS_SIMULATEUR as readonly string[]).includes(scenario)
	) {
		return { hote: configuration.hoteSimulateur, key: `simulated-${scenario}`, simulated: true }
	}
	if (configuration.hote === null || configuration.key === null) return null
	return { hote: configuration.hote, key: configuration.key, simulated: false }
}
