// @spec CRM-097 (docs/BACKLOG.md) — tranche T3.c : ce qu'une suggestion change à un workflow existant
// @spec docs/SPEC-ia.md §13.1 (l'identité d'un objet est sa clé : conservé, nouveau ou retiré se déduisent de la
//       composition vivante), §13.6 (le différentiel en tête de l'aperçu ; les affaires des étapes retirées) ;
//       docs/DESIGN_SYSTEM.md §5.53 (une section par collection, le nom du workflow, l'attribut nommé, le rang parmi
//       les étapes conservées) ; docs/JOURNAL.md décision 620
// @spec CRM-113 (docs/BACKLOG.md) tranche T3 — docs/SPEC-ia.md §14.4 (une étape conservée dont le nom ou la probabilité
//       EFFECTIFS changent est modifiée ; la cible qui n'en dit rien garde la surcharge vivante) ;
//       docs/DESIGN_SYSTEM.md §5.52 bis ; décisions 646 et 677
// @spec CRM-113 tranche T5 — décision 679 : les clés `label` et `probability` ; une différence de casse seule du nom
//       d'une étape n'est pas un changement (docs/SPEC-ia.md §14.3, §14.4)
// @spec CRM-112 (docs/BACKLOG.md) tranche T2.d.3 — docs/SPEC-ia.md §6.1 (une cible qui porte `required_common_fields`
//       décide, même vide ; sans elle, les exigences vivantes restent) et §12.5 ; docs/DESIGN_SYSTEM.md §5.52 ter (la
//       section « Champs communs exigés » du différentiel, après « Exigences ») ; décision 825
//
// Module pur : il compare deux propositions `version: 1` — la composition vivante, telle que la base la rend
// (`workflow_proposal`), et la cible — et ne juge rien. Les défauts sont l'affaire de la base (§12.1) ; ce
// module dit seulement ce qui changerait. Les clés sont celles du §13.1 : étape par son nœud, transition par son
// couple, champ par sa clé, règle par le couple champ × étape, exigence par le triplet.

import { memeLibelle, type PropositionIa } from './brouillon-ia'

export type GenreChangement = 'ajout' | 'retrait' | 'modification'

export const COLLECTIONS_DIFFERENTIEL = ['workflow', 'steps', 'transitions', 'fields', 'rules', 'required_fields', 'required_common_fields'] as const
export type CollectionDifferentiel = (typeof COLLECTIONS_DIFFERENTIEL)[number]

export type ObjetDifferentiel =
	| { readonly collection: 'workflow' }
	| { readonly collection: 'steps'; readonly key: string }
	| { readonly collection: 'transitions'; readonly from: string; readonly to: string }
	| { readonly collection: 'fields'; readonly key: string }
	| { readonly collection: 'rules'; readonly field: string; readonly step: string }
	| { readonly collection: 'required_fields'; readonly from: string; readonly to: string; readonly field: string }
	| { readonly collection: 'required_common_fields'; readonly from: string; readonly to: string; readonly field: string }

export type CodeAttribut =
	| 'name'
	| 'is_initial'
	| 'rang'
	| 'nom_etape'
	| 'probability'
	| 'label'
	| 'require_comment'
	| 'type'
	| 'options'
	| 'currency'
	| 'help_text'
	| 'visibility'

export type ValeurAttribut = string | number | boolean | readonly string[] | null

export type AttributChange = { readonly code: CodeAttribut; readonly avant: ValeurAttribut; readonly apres: ValeurAttribut }

export type Changement = {
	readonly kind: GenreChangement
	readonly subject: ObjetDifferentiel
	/** Vide pour un ajout et un retrait ; au moins un attribut pour une modification. */
	readonly attributs: readonly AttributChange[]
}

const memeValeur = (a: ValeurAttribut, b: ValeurAttribut) => JSON.stringify(a) === JSON.stringify(b)

/**
 * Le nom qu'une étape conservée portera après l'acceptation, contre son nom vivant : une cible muette garde le nom
 * vivant ; une cible qui n'en diffère que par la casse aussi, la base gardant alors la surcharge (§14.3, décision 679).
 */
function nomCible(vivant: string | null | undefined, cible: string | null | undefined): string | null {
	const propose = cible?.trim() ?? ''
	return propose === '' || memeLibelle(propose, vivant) ? (vivant ?? null) : propose
}

function attributsChanges(paires: readonly (readonly [CodeAttribut, ValeurAttribut, ValeurAttribut])[]): AttributChange[] {
	return paires.filter(([, avant, apres]) => !memeValeur(avant, apres)).map(([code, avant, apres]) => ({ code, avant, apres }))
}

/**
 * Compare une collection par clé : les objets de la cible d'abord, dans son ordre — ajoutés ou modifiés —, puis
 * les objets vivants absents de la cible, dans l'ordre vivant — retirés.
 */
function comparer<T>(
	vivants: readonly T[],
	cibles: readonly T[],
	cle: (objet: T) => string,
	objet: (o: T) => ObjetDifferentiel,
	attributs: (avant: T, apres: T) => AttributChange[],
): Changement[] {
	const parCle = new Map(vivants.map((v) => [cle(v), v]))
	const dansCible = new Set(cibles.map(cle))
	const changements: Changement[] = []
	for (const c of cibles) {
		const v = parCle.get(cle(c))
		if (v === undefined) {
			changements.push({ kind: 'ajout', subject: objet(c), attributs: [] })
			continue
		}
		const changes = attributs(v, c)
		if (changes.length > 0) changements.push({ kind: 'modification', subject: objet(c), attributs: changes })
	}
	for (const v of vivants) {
		if (!dansCible.has(cle(v))) changements.push({ kind: 'retrait', subject: objet(v), attributs: [] })
	}
	return changements
}

/**
 * Ce que la cible change à la composition vivante, collection par collection, dans l'ordre de l'éditeur.
 *
 * LE RANG D'UNE ÉTAPE se compare PARMI LES ÉTAPES CONSERVÉES (docs/DESIGN_SYSTEM.md §5.53) : une étape insérée ou
 * retirée décale toutes celles qui la suivent, et les dire toutes « modifiées » noierait le seul déplacement voulu.
 */
export function differentiel(vivante: PropositionIa, cible: PropositionIa): readonly Changement[] {
	const changements: Changement[] = []

	if (vivante.workflow.name !== cible.workflow.name) {
		changements.push({
			kind: 'modification',
			subject: { collection: 'workflow' },
			attributs: [{ code: 'name', avant: vivante.workflow.name, apres: cible.workflow.name }],
		})
	}

	const clesCible = new Set(cible.steps.map((e) => e.node))
	const clesVivantes = new Set(vivante.steps.map((e) => e.node))
	const rangVivant = new Map(vivante.steps.filter((e) => clesCible.has(e.node)).map((e, i) => [e.node, i + 1]))
	const rangCible = new Map(cible.steps.filter((e) => clesVivantes.has(e.node)).map((e, i) => [e.node, i + 1]))
	changements.push(
		...comparer(
			vivante.steps,
			cible.steps,
			(e) => e.node,
			(e) => ({ collection: 'steps', key: e.node }),
			(avant, apres) =>
				attributsChanges([
					['is_initial', avant.is_initial, apres.is_initial],
					['rang', rangVivant.get(avant.node) ?? null, rangCible.get(apres.node) ?? null],
					// Le nom et la probabilité EFFECTIFS (§14.4) : la composition vivante les porte ; une cible muette (`null`,
					// absent, texte blanc) garde la surcharge vivante, et n'est donc pas un changement. Une différence de
					// casse seule n'en est pas un non plus (décision 679) : la base garde alors la surcharge vivante.
					['nom_etape', avant.label ?? null, nomCible(avant.label, apres.label)],
					['probability', avant.probability ?? null, apres.probability ?? avant.probability ?? null],
				]),
		),
	)

	changements.push(
		...comparer(
			vivante.transitions,
			cible.transitions,
			(t) => `${t.from}>${t.to}`,
			(t) => ({ collection: 'transitions', from: t.from, to: t.to }),
			(avant, apres) =>
				attributsChanges([
					['label', avant.label, apres.label],
					['require_comment', avant.require_comment, apres.require_comment],
				]),
		),
	)

	changements.push(
		...comparer(
			vivante.fields,
			cible.fields,
			(c) => c.key,
			(c) => ({ collection: 'fields', key: c.key }),
			(avant, apres) =>
				attributsChanges([
					['label', avant.label, apres.label],
					['type', avant.type, apres.type],
					['options', avant.options, apres.options],
					['currency', avant.currency, apres.currency],
					['help_text', avant.help_text, apres.help_text],
				]),
		),
	)

	changements.push(
		...comparer(
			vivante.rules,
			cible.rules,
			(r) => `${r.field}@${r.step}`,
			(r) => ({ collection: 'rules', field: r.field, step: r.step }),
			(avant, apres) => attributsChanges([['visibility', avant.visibility, apres.visibility]]),
		),
	)

	changements.push(
		...comparer(
			vivante.required_fields,
			cible.required_fields,
			(x) => `${x.from}>${x.to}@${x.field}`,
			(x) => ({ collection: 'required_fields', from: x.from, to: x.to, field: x.field }),
			() => [],
		),
	)

	// Une cible qui ne porte pas la liste garde les exigences vivantes (docs/SPEC-ia.md §6.1) : rien ne change.
	if (cible.required_common_fields !== undefined) {
		changements.push(
			...comparer(
				vivante.required_common_fields ?? [],
				cible.required_common_fields,
				(x) => `${x.from}>${x.to}@${x.field}`,
				(x) => ({ collection: 'required_common_fields', from: x.from, to: x.to, field: x.field }),
				() => [],
			),
		)
	}

	return changements
}

/** Une étape retirée qui porte des affaires : elle attend une destination (docs/SPEC-ia.md §13.6). */
export type EtapeRetireeOccupee = { readonly key: string; readonly cards: number; readonly destination: string | null }

/**
 * Les étapes vivantes que la cible retire et qui portent des affaires, dans l'ordre vivant, avec la destination
 * que la cible leur donne — ou `null`. Une étape retirée vide ne paraît pas (docs/DESIGN_SYSTEM.md §5.53).
 */
export function etapesRetireesOccupees(
	vivante: PropositionIa,
	cible: PropositionIa,
	occupation: Readonly<Record<string, number>>,
): readonly EtapeRetireeOccupee[] {
	const gardees = new Set(cible.steps.map((e) => e.node))
	return vivante.steps
		.filter((e) => !gardees.has(e.node) && (occupation[e.node] ?? 0) > 0)
		.map((e) => ({
			key: e.node,
			cards: occupation[e.node] ?? 0,
			destination: cible.remappings?.find((r) => r.from === e.node)?.to ?? null,
		}))
}
