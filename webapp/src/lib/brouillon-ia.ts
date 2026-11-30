// @spec CRM-097 (docs/BACKLOG.md) — tranche T2.c : la correction à la main d'une suggestion, sur un brouillon local
// @spec docs/SPEC-ia.md §6.1 (le format `version: 1`), §12.5 (« Corriger à la main » : ce qui se corrige dans
//       l'aperçu, et « un retrait emporte ce qui en dépend, comme la base l'emporterait ») ; docs/JOURNAL.md
//       décision 618 (point 7 : l'aperçu n'est pas un second éditeur)
// @spec CRM-097 tranche T3.c — docs/SPEC-ia.md §13.1 (`remappings` : où vont les affaires d'une étape retirée, en
//       clés), §13.6 (choisir une destination écrit le remappage dans le brouillon) ; décision 620
// @spec CRM-113 (docs/BACKLOG.md) tranche T3 — docs/SPEC-ia.md §14.3 (l'étape porte `label` et `probability`), §14.7
//       (le nom et la probabilité de toute étape se corrigent ; « Utiliser le nœud du catalogue » les garde) ;
//       docs/DESIGN_SYSTEM.md §5.52 bis (le nom effectif partout) ; décisions 646 et 677
// @spec CRM-113 tranche T5 — décision 679 : les clés `label` et `probability` de l'étape ; un libellé qui ne diffère de
//       celui du catalogue que par la casse n'est pas reporté (docs/SPEC-ia.md §14.3, §14.7)
// @spec CRM-112 (docs/BACKLOG.md) tranche T2.d.3 — docs/SPEC-ia.md §6.1 (`required_common_fields`, facultative : portée,
//       même vide, elle décide ; absente, les exigences vivantes restent) et §12.5 (une correction garde la liste telle
//       qu'elle est ; une exigence commune se retire ; les retraits en cascade l'emportent) ; docs/DESIGN_SYSTEM.md
//       §5.52 ter ; décision 825
//
// Module pur : chaque geste rend une NOUVELLE proposition, jamais une mutation, et les retraits disent ce qu'ils
// ont emporté — l'écran l'annonce (docs/DESIGN_SYSTEM.md §5.52). Rien n'est jugé ici : une correction peut
// introduire un défaut, et c'est la base qui le dira en écrivant la révision (docs/SPEC-ia.md §12.1).

export type NatureNoeud = 'open' | 'won' | 'lost'

export type NoeudIa = { readonly key: string; readonly label: string; readonly nature: string; readonly probability: number | null }
/**
 * `label` et `probability` : le nom affiché et la probabilité de l'étape, `null` ou absents quand le nœud convient
 * (docs/SPEC-ia.md §14.3). Absents d'une révision antérieure à `CRM-113`, ils le restent jusqu'à la normalisation.
 * Clés anglaises : elles sont nouvelles (décision 679) ; `node` et `is_initial` existaient avant l'unité.
 */
export type EtapeIa = {
	readonly node: string
	readonly is_initial: boolean
	readonly label?: string | null
	readonly probability?: number | null
}
/** Ce que le catalogue dit d'un nœud vivant : son libellé et sa probabilité par défaut. */
export type NoeudDuCatalogueIa = { readonly label: string; readonly probability: number | null }
export type TransitionIa = { readonly from: string; readonly to: string; readonly label: string; readonly require_comment: boolean }
export type ChampIa = {
	readonly key: string
	readonly label: string
	readonly type: string
	readonly options: readonly string[] | null
	readonly currency: string | null
	readonly help_text: string | null
}
export type RegleIa = { readonly field: string; readonly step: string; readonly visibility: string }
export type ExigenceIa = { readonly from: string; readonly to: string; readonly field: string }
/** L'exigence d'un champ COMMUN de l'espace, par sa clé : la proposition ne le crée pas (docs/SPEC-ia.md §6.1). */
export type ExigenceCommuneIa = { readonly from: string; readonly to: string; readonly field: string }
/** Où vont les affaires d'une étape retirée — une modification seulement (docs/SPEC-ia.md §13.1). */
export type RemappageIa = { readonly from: string; readonly to: string }

export type PropositionIa = {
	readonly version: 2
	readonly workflow: { readonly name: string }
	readonly nodes: readonly NoeudIa[]
	readonly steps: readonly EtapeIa[]
	readonly transitions: readonly TransitionIa[]
	readonly fields: readonly ChampIa[]
	readonly rules: readonly RegleIa[]
	readonly required_fields: readonly ExigenceIa[]
	/** Facultative : absente d'une création, elle le reste. */
	readonly remappings?: readonly RemappageIa[]
	/**
	 * Facultative, et sa PRÉSENCE est une donnée : portée, même vide, elle décide des exigences de champ commun ;
	 * absente — une révision antérieure à `CRM-112` —, elle les laisse telles qu'elles vivent (docs/SPEC-ia.md §6.1).
	 * Aucun geste ne l'ajoute ni ne la retire entière.
	 */
	readonly required_common_fields?: readonly ExigenceCommuneIa[]
}

/** Ce qu'un retrait a emporté avec lui, pour l'annonce. */
export type Emportes = { readonly transitions: number; readonly rules: number; readonly required_fields: number }

export type Retrait = { readonly proposal: PropositionIa; readonly emportes: Emportes }

const AUCUN: Emportes = { transitions: 0, rules: 0, required_fields: 0 }

/** Deux propositions sont les mêmes si elles s'écrivent pareil : l'ordre des clés est celui de ce module. */
export function memesPropositions(a: PropositionIa, b: PropositionIa): boolean {
	return JSON.stringify(normaliser(a)) === JSON.stringify(normaliser(b))
}

/** La forme canonique d'une proposition : l'ordre des clés fixé, pour comparer et pour envoyer. */
export function normaliser(p: PropositionIa): PropositionIa {
	return {
		version: 2,
		workflow: { name: p.workflow.name },
		nodes: p.nodes.map((n) => ({ key: n.key, label: n.label, nature: n.nature, probability: n.probability })),
		steps: p.steps.map((e) => ({ node: e.node, is_initial: e.is_initial, label: e.label ?? null, probability: e.probability ?? null })),
		transitions: p.transitions.map((t) => ({ from: t.from, to: t.to, label: t.label, require_comment: t.require_comment })),
		fields: p.fields.map((c) => ({ key: c.key, label: c.label, type: c.type, options: c.options, currency: c.currency, help_text: c.help_text })),
		rules: p.rules.map((r) => ({ field: r.field, step: r.step, visibility: r.visibility })),
		required_fields: p.required_fields.map((x) => ({ from: x.from, to: x.to, field: x.field })),
		...(p.remappings === undefined ? {} : { remappings: p.remappings.map((r) => ({ from: r.from, to: r.to })) }),
		...(p.required_common_fields === undefined
			? {}
			: { required_common_fields: p.required_common_fields.map((x) => ({ from: x.from, to: x.to, field: x.field })) }),
	}
}

/** Les exigences communes gardées par un filtre — et la liste absente reste absente. */
function filtrerCommunes(p: PropositionIa, garder: (x: ExigenceCommuneIa) => boolean): Pick<PropositionIa, 'required_common_fields'> {
	return p.required_common_fields === undefined ? {} : { required_common_fields: p.required_common_fields.filter(garder) }
}

const nombreCommunes = (p: PropositionIa) => p.required_common_fields?.length ?? 0

export function renommerWorkflow(p: PropositionIa, nom: string): PropositionIa {
	return { ...p, workflow: { name: nom } }
}

/** Le nœud proposé qui porte cette clé, s'il y en a un. */
export const noeudPropose = (p: PropositionIa, cle: string): NoeudIa | undefined => p.nodes.find((n) => n.key === cle)

export function modifierNoeud(p: PropositionIa, cle: string, modification: Partial<Omit<NoeudIa, 'key'>>): PropositionIa {
	return { ...p, nodes: p.nodes.map((n) => (n.key === cle ? { ...n, ...modification } : n)) }
}

/**
 * Le nom et la probabilité d'une étape (docs/SPEC-ia.md §14.7). Un libellé blanc vaut l'absence de surcharge : l'étape
 * revient au nom de son nœud. Rien n'est comparé ici au nœud : c'est la base qui rend `null` une valeur égale (§14.3).
 */
export function modifierEtape(
	p: PropositionIa,
	cle: string,
	modification: { readonly label?: string | null; readonly probability?: number | null },
): PropositionIa {
	return {
		...p,
		steps: p.steps.map((e) => {
			if (e.node !== cle) return e
			const libelle = modification.label === undefined ? e.label : modification.label?.trim() === '' ? null : modification.label
			const probabilite = modification.probability === undefined ? e.probability : modification.probability
			return { ...e, label: libelle ?? null, probability: probabilite ?? null }
		}),
	}
}

/**
 * Le nom EFFECTIF d'une étape, partout où l'écran la nomme (docs/DESIGN_SYSTEM.md §5.52 bis) : son nom s'il est posé,
 * sinon le libellé du nœud proposé, sinon celui du catalogue, sinon sa clé.
 */
export function nomEffectifEtape(p: PropositionIa, cle: string, catalogue: ReadonlyMap<string, NoeudDuCatalogueIa>): string {
	const etape = p.steps.find((e) => e.node === cle)
	return etape?.label?.trim() || noeudPropose(p, cle)?.label || catalogue.get(cle)?.label || cle
}

/**
 * Deux libellés d'étape sont le MÊME nom s'ils ne diffèrent que par la casse ou les espaces de bord : une différence de
 * casse seule n'est jamais un changement (docs/SPEC-ia.md §14.3, décision 679). La base compare de même.
 */
export function memeLibelle(a: string | null | undefined, b: string | null | undefined): boolean {
	return (a ?? '').trim().toLowerCase() === (b ?? '').trim().toLowerCase()
}

/** L'étape initiale est UNIQUE : la désigner retire la marque des autres. */
export function designerInitiale(p: PropositionIa, cle: string): PropositionIa {
	return { ...p, steps: p.steps.map((e) => ({ ...e, is_initial: e.node === cle })) }
}

/**
 * Un nœud proposé existe déjà au catalogue : l'étape le vise sans le redéclarer. Le nœud quitte la liste des
 * nœuds proposés ; l'étape reste, et vise désormais celui du catalogue.
 *
 * `CRM-113` (docs/SPEC-ia.md §14.7) : le nom et la probabilité que le nœud proposé portait passent sur l'étape quand ils
 * diffèrent de ceux du catalogue — sans quoi le nom voulu partirait avec le nœud. Une valeur que l'étape porte déjà
 * l'emporte : c'est son nom affiché. Un libellé qui ne diffère du catalogue que par la casse n'est pas reporté
 * (décision 679).
 */
export function utiliserNoeudDuCatalogue(p: PropositionIa, cle: string, duCatalogue?: NoeudDuCatalogueIa): PropositionIa {
	const propose = noeudPropose(p, cle)
	const sansNoeud = { ...p, nodes: p.nodes.filter((n) => n.key !== cle) }
	if (propose === undefined || duCatalogue === undefined) return sansNoeud
	const libelle = propose.label.trim()
	return {
		...sansNoeud,
		steps: p.steps.map((e) =>
			e.node !== cle
				? e
				: {
						...e,
						label: e.label?.trim() || (libelle !== '' && !memeLibelle(libelle, duCatalogue.label) ? libelle : null),
						probability: e.probability ?? (propose.probability !== duCatalogue.probability ? propose.probability : null),
					},
		),
	}
}

/**
 * Retire une étape, ses transitions entrantes et sortantes, leurs exigences — de champs communs comprises, comptées
 * avec les autres (docs/DESIGN_SYSTEM.md §5.52 ter) —, ses règles et son nœud proposé, et les remappages qui la
 * visaient : une destination absente n'en est plus une.
 */
export function retirerEtape(p: PropositionIa, cle: string): Retrait {
	const touchees = (t: { from: string; to: string }) => t.from === cle || t.to === cle
	const transitions = p.transitions.filter((t) => !touchees(t))
	const exigences = p.required_fields.filter((x) => !touchees(x))
	const communes = filtrerCommunes(p, (x) => !touchees(x))
	const regles = p.rules.filter((r) => r.step !== cle)
	return {
		proposal: {
			...p,
			nodes: p.nodes.filter((n) => n.key !== cle),
			steps: p.steps.filter((e) => e.node !== cle),
			transitions,
			rules: regles,
			required_fields: exigences,
			...(p.remappings === undefined ? {} : { remappings: p.remappings.filter((r) => r.to !== cle) }),
			...communes,
		},
		emportes: {
			transitions: p.transitions.length - transitions.length,
			rules: p.rules.length - regles.length,
			required_fields: p.required_fields.length - exigences.length + nombreCommunes(p) - (communes.required_common_fields?.length ?? 0),
		},
	}
}

export function modifierTransition(
	p: PropositionIa,
	rang: number,
	modification: Partial<Pick<TransitionIa, 'label' | 'require_comment'>>,
): PropositionIa {
	return { ...p, transitions: p.transitions.map((t, i) => (i === rang ? { ...t, ...modification } : t)) }
}

export function ajouterTransition(p: PropositionIa, transition: TransitionIa): PropositionIa {
	return { ...p, transitions: [...p.transitions, transition] }
}

/** Retire une transition et les exigences — de champs communs comprises — qui portaient sur elle. */
export function retirerTransition(p: PropositionIa, rang: number): Retrait {
	const visee = p.transitions[rang]
	if (visee === undefined) return { proposal: p, emportes: AUCUN }
	const autre = (x: { from: string; to: string }) => !(x.from === visee.from && x.to === visee.to)
	const exigences = p.required_fields.filter(autre)
	const communes = filtrerCommunes(p, autre)
	return {
		proposal: { ...p, transitions: p.transitions.filter((_, i) => i !== rang), required_fields: exigences, ...communes },
		emportes: {
			transitions: 0,
			rules: 0,
			required_fields: p.required_fields.length - exigences.length + nombreCommunes(p) - (communes.required_common_fields?.length ?? 0),
		},
	}
}

export function modifierChamp(p: PropositionIa, rang: number, modification: Partial<Omit<ChampIa, 'key'>>): PropositionIa {
	return { ...p, fields: p.fields.map((c, i) => (i === rang ? { ...c, ...modification } : c)) }
}

/** Retire un champ, ses règles et ses exigences. */
export function retirerChamp(p: PropositionIa, rang: number): Retrait {
	const vise = p.fields[rang]
	if (vise === undefined) return { proposal: p, emportes: AUCUN }
	const regles = p.rules.filter((r) => r.field !== vise.key)
	const exigences = p.required_fields.filter((x) => x.field !== vise.key)
	return {
		proposal: { ...p, fields: p.fields.filter((_, i) => i !== rang), rules: regles, required_fields: exigences },
		emportes: { transitions: 0, rules: p.rules.length - regles.length, required_fields: p.required_fields.length - exigences.length },
	}
}

export function modifierRegle(p: PropositionIa, rang: number, visibilite: string): PropositionIa {
	return { ...p, rules: p.rules.map((r, i) => (i === rang ? { ...r, visibility: visibilite } : r)) }
}

export function retirerRegle(p: PropositionIa, rang: number): PropositionIa {
	return { ...p, rules: p.rules.filter((_, i) => i !== rang) }
}

export function retirerExigence(p: PropositionIa, rang: number): PropositionIa {
	return { ...p, required_fields: p.required_fields.filter((_, i) => i !== rang) }
}

/** Retire une exigence de champ commun ; la liste reste portée, même vidée — elle décide encore (§6.1). */
export function retirerExigenceCommune(p: PropositionIa, rang: number): PropositionIa {
	return { ...p, ...filtrerCommunes(p, (x) => p.required_common_fields?.indexOf(x) !== rang) }
}

/**
 * Les choix d'une liste, tels que l'écran les édite : une ligne vide est conservée pendant la saisie — sans
 * quoi la ligne qu'on vient d'ajouter disparaîtrait — et c'est la base qui dira un choix sans clé.
 */
export function modifierChoix(p: PropositionIa, rang: number, choix: readonly string[]): PropositionIa {
	return modifierChamp(p, rang, { options: choix })
}

/**
 * La destination des affaires d'une étape retirée (docs/SPEC-ia.md §13.6) : `null` retire le remappage — « Aucune
 * destination », jamais devinée. Un seul remappage par étape d'origine.
 */
export function definirRemappage(p: PropositionIa, de: string, vers: string | null): PropositionIa {
	const autres = (p.remappings ?? []).filter((r) => r.from !== de)
	return { ...p, remappings: vers === null ? autres : [...autres, { from: de, to: vers }] }
}
