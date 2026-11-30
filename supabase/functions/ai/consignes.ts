// @spec CRM-097 (docs/BACKLOG.md) — tranche T1 : ce qui est envoyé au modèle, et rien d'autre ; tranche T2.b : les
//       défauts relevés par la base accompagnent une revue (docs/SPEC-ia.md §12.6, décision 618) ; tranche T3.b :
//       le contexte d'une modification — composition vivante, occupation, portée (docs/SPEC-ia.md §13.5, décision 620)
// @spec CRM-113 (docs/BACKLOG.md) — tranche T2 : les règles qui font réutiliser le catalogue sous un libellé d'étape et
//       qui nomment les champs natifs de l'affaire ; le catalogue envoyé avec la probabilité par défaut de chaque nœud
//       (docs/SPEC-ia.md §14.5, §14.6 ; docs/JOURNAL.md décisions 646 et 677) ; tranche T5 : les clés `label` et
//       `probability` de l'étape (décision 679)
// @spec CRM-112 (docs/BACKLOG.md) — tranche T2.d.1 : la règle des « exigences_communes » et la liste des champs communs
//       de l'espace, envoyées au modèle (docs/SPEC-ia.md §6.1, décision 825 ; docs/SPEC-champs-communs.md §5)
// @spec CRM-112 (docs/BACKLOG.md) — tranche T7 : la consigne qui interdit de doublonner un champ de l'affaire dans
//       « champs », envoyée avec la liste des champs communs actifs (docs/SPEC-ia.md §14.11, décision 851)
// @spec docs/SPEC-ia.md §2 (rectifier : la dernière révision et la consigne), §3 (« ce qui est envoyé au
//       modèle » : jamais une affaire, un contact, un message ni une donnée personnelle ; pour un remappage, le
//       NOMBRE d'affaires par étape), §6.1 (le format) ; docs/JOURNAL.md décision 617
//
// Module pur. Les règles écrites ici guident le modèle ; elles ne garantissent rien : c'est la base, à
// l'écriture de chaque révision puis à l'acceptation, qui juge (docs/SPEC-ia.md §2, §12.1).

import type { Message } from './ollama.ts'
import type { Defaut } from './proposition.ts'

/** Un champ commun de l'espace, que le modèle peut exiger par sa clé sans le déclarer (décision 825). */
export type ChampCommun = { readonly key: string; readonly label: string; readonly type: string }

export type NoeudDuCatalogue = {
	readonly key: string
	readonly label: string
	readonly nature: string
	/** La probabilité par défaut du nœud, `null` quand le catalogue n'en pose pas. */
	readonly probability: number | null
}

/**
 * Ce que toute affaire porte déjà, sans champ à déclarer (docs/SPEC-ia.md §14.5). Une donnée statique du produit :
 * la liste des clés qui les doublonneraient vit en base, `app.reserved_native_fields()`, qui juge.
 */
export const INFORMATIONS_NATIVES = [
	'son titre et sa description',
	'son responsable',
	'son montant et sa devise',
	'sa probabilité',
	'sa prochaine action et son échéance',
	'ses contacts et son organisation',
	'ses coûts, ses recettes et son temps',
	'ses commentaires et ses e-mails',
] as const

/** Les portées d'une modification (docs/SPEC-ia.md §13.5) ; `workflow` est celle d'une création. */
export const PORTEES_DE_MODIFICATION = ['steps', 'transitions', 'fields'] as const
export type PorteeDeModification = (typeof PORTEES_DE_MODIFICATION)[number]

/**
 * Le workflow qu'une suggestion fait évoluer, tel que la base le rend avec le jeton de l'appelant
 * (`workflow_proposal`, `occupation_du_workflow`, docs/SPEC-ia.md §13.2). L'occupation est un NOMBRE
 * d'affaires par clé d'étape : rien d'une affaire ne l'accompagne (§3).
 */
export type ContexteDeModification = {
	/**
	 * La portée de la suggestion. La base admet aussi `workflow` avec une cible (une suggestion écrite par un client
	 * hors de la fonction) : aucune phrase de portée n'est alors envoyée, le modèle n'est pas orienté.
	 */
	readonly scope: string
	readonly composition: unknown
	readonly occupation: Readonly<Record<string, number>>
}

const REGLES = `Tu conçois des workflows commerciaux pour un CRM. Réponds uniquement par le JSON demandé, en français.
Règles :
- un workflow est une suite d'étapes ; chaque étape vise un nœud (« node ») par sa clé ;
- une étape vise soit un nœud du catalogue existant, soit un nœud que tu déclares dans « nodes » ;
- un nœud n'est utilisé que par une seule étape ;
- exactement une étape est initiale (« is_initial » vrai) ;
- prévois des nœuds de nature « won » (gagné) et « lost » (perdu), et rends « perdu » atteignable depuis
  chaque étape ouverte où une affaire peut être abandonnée ;
- chaque transition relie deux étapes du workflow, de clé « from » vers clé « to », avec un libellé
  d'action court ; « require_comment » est vrai quand le passage exige un motif (par exemple perdu) ;
- les champs sont les informations à saisir sur une affaire ; un champ « select » ou « multiselect » a
  des « options » ; un champ « money » a une « currency » de trois lettres (EUR par défaut) ;
- les « rules » disent sur quelle étape un champ est visible, requis ou caché ; les « required_fields » disent
  quel champ doit être rempli pour franchir une transition ;
- les clés sont courtes, en minuscules, sans accent, mots séparés par des tirets ;
- quand un nœud du catalogue joue déjà le rôle d'une étape, vise ce nœud et écris le nom voulu dans le « label »
  de l'étape, et sa probabilité dans « probability » si elle diffère de celle du nœud ; ne déclare un nœud que si
  aucun nœud du catalogue ne joue ce rôle ; « label » et « probability » valent null quand le nœud convient tel quel ;
- toute affaire porte déjà, sans champ à déclarer :
${INFORMATIONS_NATIVES.map((information) => `  - ${information} ;`).join('\n')}
  ne déclare jamais de champ pour ces informations ;
  une règle ou une exigence ne vise qu'un champ déclaré, et un champ natif ne s'exige pas ici ;
- les « required_common_fields » disent quel champ COMMUN de l'espace doit être rempli pour franchir une transition :
  « field » est la clé d'un champ commun listé plus bas ; ne déclare jamais un champ commun dans « fields », et
  laisse « required_common_fields » vide quand aucun ne convient.`

const REGLES_DE_MODIFICATION = `Tu fais évoluer un workflow EXISTANT, décrit plus bas. Rends la composition cible ENTIÈRE, jamais une liste de différences :
- garde la clé de chaque étape (son nœud), de chaque transition (son couple « from » → « to ») et de chaque champ
  que tu conserves ; une clé nouvelle crée l'objet, une clé absente le retire ;
- ne change jamais le type d'un champ conservé ;
- une étape que tu retires et qui porte des affaires a besoin d'un remappage dans « remappings » :
  { « from » : la clé de l'étape retirée, « to » : la clé d'une étape de la cible } ; sans destination sûre,
  laisse « remappings » vide, l'administrateur choisira ;
- un libellé de transition vide garde le libellé de l'étape d'arrivée.`

const PHRASES_DE_PORTEE: Readonly<Record<PorteeDeModification, string>> = {
	steps: 'Ne fais évoluer que les étapes, et ce qui dépend d’une étape retirée ; garde les champs à l’identique.',
	transitions: 'Ne fais évoluer que les transitions et leurs exigences ; garde les étapes et les champs à l’identique.',
	fields:
		'Ne fais évoluer que les champs, leurs règles de visibilité et leurs exigences ; garde les étapes et les transitions à l’identique.',
}

function catalogueEnTexte(catalogue: readonly NoeudDuCatalogue[]): string {
	if (catalogue.length === 0) return 'Le catalogue de nœuds de l’espace est vide.'
	return [
		'Nœuds déjà au catalogue de l’espace (une étape peut les viser par leur clé, sans les redéclarer) :',
		...catalogue.map((n) => `- ${n.key} — ${n.label} (${n.nature}${n.probability === null ? '' : `, ${n.probability} %`})`),
	].join('\n')
}

/** `CRM-112` T7 (docs/SPEC-ia.md §14.11) : la consigne qui accompagne la liste des champs communs, jamais envoyée sans elle. */
export const CONSIGNE_CHAMPS_COMMUNS =
	'Toute affaire de l’espace porte déjà ces champs : ne déclare jamais dans « fields » un champ pour l’une de ces ' +
	'informations, même sous une autre clé ou un autre libellé ; pour en exiger un à une transition, utilise ' +
	'« required_common_fields ».'

function champsCommunsEnTexte(champs: readonly ChampCommun[]): string {
	if (champs.length === 0) return 'L’espace n’a aucun champ commun : « required_common_fields » reste vide.'
	return [
		'Champs communs de l’espace (une transition peut les exiger dans « required_common_fields », par leur clé) :',
		...champs.map((c) => `- ${c.key} — ${c.label} (${c.type})`),
		// `CRM-112` T7 (docs/SPEC-ia.md §14.11, décision 851) : la base relève `common_field` sur un tel doublon.
		CONSIGNE_CHAMPS_COMMUNS,
	].join('\n')
}

function systeme(
	catalogue: readonly NoeudDuCatalogue[],
	contexte: ContexteDeModification | null,
	champsCommuns: readonly ChampCommun[],
): Message {
	return {
		role: 'system',
		content: [
			REGLES,
			...(contexte === null ? [] : [REGLES_DE_MODIFICATION]),
			catalogueEnTexte(catalogue),
			champsCommunsEnTexte(champsCommuns),
		].join('\n\n'),
	}
}

/** Le workflow vivant, son occupation et la portée : relus par la fonction à chaque génération. */
function contexteEnMessages(contexte: ContexteDeModification | null): Message[] {
	if (contexte === null) return []
	return [
		{
			role: 'user',
			content: [
				'Le workflow actuel (JSON) :',
				JSON.stringify(contexte.composition),
				'Le nombre d’affaires par étape (JSON) :',
				JSON.stringify(contexte.occupation),
				...(Object.hasOwn(PHRASES_DE_PORTEE, contexte.scope)
					? [PHRASES_DE_PORTEE[contexte.scope as PorteeDeModification]]
					: []),
			].join('\n'),
		},
	]
}

/**
 * La première génération : la demande de l'administrateur — et, pour une modification, le workflow qu'elle
 * fait évoluer, AVANT la demande.
 */
export function messagesDePremiereGeneration(
	demande: string,
	catalogue: readonly NoeudDuCatalogue[],
	contexte: ContexteDeModification | null = null,
	champsCommuns: readonly ChampCommun[] = [],
): Message[] {
	return [systeme(catalogue, contexte, champsCommuns), ...contexteEnMessages(contexte), { role: 'user', content: demande }]
}

/**
 * Une revue : la DERNIÈRE révision — corrigée à la main ou non —, les défauts que la base y a relevés, et la
 * consigne. Le modèle reprend la proposition telle que l'administrateur l'a laissée, pas sa propre version
 * précédente. Les défauts sont transmis tels que la base les écrit — un code et ses valeurs —, sans phrase :
 * le modèle n'a pas à lire l'interface. Pour une modification, le workflow vivant précède la demande.
 */
export function messagesDeRevue(
	demande: string,
	derniere: unknown,
	defauts: readonly Defaut[],
	consigne: string,
	catalogue: readonly NoeudDuCatalogue[],
	contexte: ContexteDeModification | null = null,
	champsCommuns: readonly ChampCommun[] = [],
): Message[] {
	return [
		systeme(catalogue, contexte, champsCommuns),
		...contexteEnMessages(contexte),
		{ role: 'user', content: demande },
		{
			role: 'user',
			content: [
				'Voici la proposition actuelle, telle que l’administrateur l’a relue et éventuellement corrigée :',
				JSON.stringify(derniere),
				...(defauts.length === 0
					? []
					: ['Le produit y a relevé ces défauts (code et valeurs) ; corrige-les :', JSON.stringify(defauts.map(({ code, values: valeurs }) => ({ code, values: valeurs })))]),
				'Reprends-la en appliquant cette consigne, et rends la proposition complète :',
				consigne,
			].join('\n'),
		},
	]
}
