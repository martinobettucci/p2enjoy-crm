// @spec CRM-097 (docs/BACKLOG.md) — tranche T1 : la proposition `version: 2` ; tranche T2.b : sa mise en forme seule ;
//       tranche T3.b : `remappings` et le schéma d'une modification (docs/SPEC-ia.md §13.1, §13.5 ; décision 620)
// @spec CRM-113 (docs/BACKLOG.md) — tranche T2 : `label` et `probability` d'une étape, exigés par le schéma, `null`
//       permis, gardés par la mise en forme (docs/SPEC-ia.md §14.3, §14.6 ; décisions 646 et 677) ; tranche T5 :
//       les clés passent à l'anglais (décision 679)
// @spec CRM-112 (docs/BACKLOG.md) — tranche T2.d.1 : `required_common_fields`, facultative, mise en forme comme `required_fields`
//       (docs/SPEC-ia.md §6.1, décision 825 ; docs/SPEC-champs-communs.md §5)
// @spec docs/SPEC-ia.md §2 (la sortie du modèle n'est jamais crue), §6 (clés normalisées par le produit),
//       §6.1 (le format), §11.5 ; §12.1 (la base, seule juge des défauts — la fonction ne vérifie plus que la
//       forme) ; docs/SCHEMA.md §3 et §4 (types de champ) ; docs/JOURNAL.md décisions 617 et 618
//
// Module pur. Deux issues seulement : une sortie qui n'a pas la FORME d'une proposition est une
// `invalid_response` (la génération échoue) ; une proposition de bonne forme est rendue, ses clés normalisées
// — la seule transformation que la spécification nomme, appliquée à toutes leurs références à la fois. Son
// SENS est jugé par la base, une fois, pour toute révision (`app.defauts_proposition_ia`, décision 618) : la
// forme rendue ici est celle que le trigger de la base accepte.

export const TYPES_DE_CHAMP = [
	'text', 'textarea', 'number', 'money', 'date', 'datetime', 'select', 'multiselect',
	'checkbox', 'url', 'email', 'phone', 'user', 'contact', 'file',
] as const
export const NATURES = ['open', 'won', 'lost'] as const
export const VISIBILITES = ['hidden', 'visible', 'required'] as const

/** Au-delà, la sortie n'est plus un workflow mais une dérive du modèle. */
export const ELEMENTS_MAX = 200

export type Noeud = { key: string; label: string; nature: string; probability: number | null }
/** `label` et `probability` : le nom affiché et la probabilité effective de l'étape, `null` quand le nœud convient. */
export type Etape = { node: string; is_initial: boolean; label: string | null; probability: number | null }
export type Transition = { from: string; to: string; label: string; require_comment: boolean }
export type Champ = { key: string; label: string; type: string; options: string[] | null; currency: string | null; help_text: string | null }
export type Regle = { field: string; step: string; visibility: string }
export type Exigence = { from: string; to: string; field: string }
/** Où vont les affaires d'une étape retirée (docs/SPEC-ia.md §13.1) — la forme de `step_overrides`, en clés. */
export type Remappage = { from: string; to: string }

export type Proposition = {
	version: 2
	workflow: { name: string }
	nodes: Noeud[]
	steps: Etape[]
	transitions: Transition[]
	fields: Champ[]
	rules: Regle[]
	required_fields: Exigence[]
	/** Facultative (décision 825) : les champs COMMUNS existants que des transitions exigent, par leur clé. */
	required_common_fields?: Exigence[]
	/** Facultative : une modification seulement. */
	remappings?: Remappage[]
}

/** Un défaut tel que la base l'écrit (docs/SPEC-ia.md §12.1) ; la fonction ne le calcule plus, elle le relit. */
export type Defaut = { readonly code: string; readonly path: string; readonly values: Record<string, unknown> }

export type MiseEnForme = { readonly ok: true; readonly proposal: Proposition } | { readonly ok: false }

/** Le schéma passé en `format` à Ollama : la FORME, que le modèle respecte ; le sens est jugé par la base. */
export const SCHEMA_WORKFLOW = {
	type: 'object',
	required: ['workflow', 'nodes', 'steps', 'transitions', 'fields', 'rules', 'required_fields'],
	properties: {
		workflow: { type: 'object', required: ['name'], properties: { name: { type: 'string' } } },
		nodes: {
			type: 'array',
			items: {
				type: 'object',
				required: ['key', 'label', 'nature', 'probability'],
				properties: {
					key: { type: 'string' },
					label: { type: 'string' },
					nature: { type: 'string', enum: [...NATURES] },
					probability: { type: 'number' },
				},
			},
		},
		steps: {
			type: 'array',
			items: {
				type: 'object',
				// `label` et `probability` EXIGÉS, `null` permis (docs/SPEC-ia.md §14.6) : un petit modèle omet plus
				// volontiers une clé facultative.
				required: ['node', 'is_initial', 'label', 'probability'],
				properties: {
					node: { type: 'string' },
					is_initial: { type: 'boolean' },
					label: { type: ['string', 'null'] },
					probability: { type: ['number', 'null'] },
				},
			},
		},
		transitions: {
			type: 'array',
			items: {
				type: 'object',
				required: ['from', 'to', 'label', 'require_comment'],
				properties: {
					from: { type: 'string' },
					to: { type: 'string' },
					label: { type: 'string' },
					require_comment: { type: 'boolean' },
				},
			},
		},
		fields: {
			type: 'array',
			items: {
				type: 'object',
				required: ['key', 'label', 'type'],
				properties: {
					key: { type: 'string' },
					label: { type: 'string' },
					type: { type: 'string', enum: [...TYPES_DE_CHAMP] },
					options: { type: ['array', 'null'], items: { type: 'string' } },
					currency: { type: ['string', 'null'] },
					help_text: { type: ['string', 'null'] },
				},
			},
		},
		rules: {
			type: 'array',
			items: {
				type: 'object',
				required: ['field', 'step', 'visibility'],
				properties: {
					field: { type: 'string' },
					step: { type: 'string' },
					visibility: { type: 'string', enum: [...VISIBILITES] },
				},
			},
		},
		required_fields: {
			type: 'array',
			items: {
				type: 'object',
				required: ['from', 'to', 'field'],
				properties: { from: { type: 'string' }, to: { type: 'string' }, field: { type: 'string' } },
			},
		},
		// Facultative, donc hors de `required` (décision 825) : une proposition sans champ commun exigé n'a pas à la porter.
		required_common_fields: {
			type: 'array',
			items: {
				type: 'object',
				required: ['from', 'to', 'field'],
				properties: { from: { type: 'string' }, to: { type: 'string' }, field: { type: 'string' } },
			},
		},
	},
} as const

/**
 * Le schéma d'une MODIFICATION (docs/SPEC-ia.md §13.5) : celui d'une création, et `remappings` EXIGÉ — un petit
 * modèle omet plus volontiers une clé facultative ; un tableau vide dit « aucun remappage ».
 */
export const SCHEMA_MODIFICATION = {
	...SCHEMA_WORKFLOW,
	required: [...SCHEMA_WORKFLOW.required, 'remappings'],
	properties: {
		...SCHEMA_WORKFLOW.properties,
		remappings: {
			type: 'array',
			items: {
				type: 'object',
				required: ['from', 'to'],
				properties: { from: { type: 'string' }, to: { type: 'string' } },
			},
		},
	},
} as const

/**
 * La forme de clé du produit, `^[a-z0-9]+(-[a-z0-9]+)*$` : minuscules, accents retirés, tout autre
 * caractère devient un tiret. « D_Présentation_Négociation » devient `d-presentation-negociation`.
 */
export function normaliserCle(brute: string): string {
	return brute
		.normalize('NFD')
		.replace(/[̀-ͯ]/g, '')
		.toLowerCase()
		.replace(/[^a-z0-9]+/g, '-')
		.replace(/^-+|-+$/g, '')
}

const estObjet = (v: unknown): v is Record<string, unknown> => typeof v === 'object' && v !== null && !Array.isArray(v)
const texte = (v: unknown) => (typeof v === 'string' ? v.trim() : '')

/**
 * Met une sortie du modèle à la forme `version: 2`, ou la refuse. Aucun défaut n'est calculé ici : la base
 * les écrit à la création de la révision (docs/SPEC-ia.md §12.1).
 */
export function mettreEnForme(sortie: unknown): MiseEnForme {
	if (!estObjet(sortie)) return { ok: false }
	const listes = ['nodes', 'steps', 'transitions', 'fields', 'rules', 'required_fields'] as const
	if (!estObjet(sortie.workflow) || listes.some((l) => !Array.isArray(sortie[l]))) return { ok: false }
	// `required_common_fields` : absente, elle le reste ; présente, un tableau d'objets — sinon la sortie n'a pas la forme.
	const communes = sortie.required_common_fields
	if (communes !== undefined && (!Array.isArray(communes) || !communes.every(estObjet))) return { ok: false }
	const total = listes.reduce((n, l) => n + (sortie[l] as unknown[]).length, 0) + (communes?.length ?? 0)
	if (total > ELEMENTS_MAX) return { ok: false }
	const brut = (l: (typeof listes)[number]) => (sortie[l] as unknown[]).filter(estObjet)
	if (listes.some((l) => brut(l).length !== (sortie[l] as unknown[]).length)) return { ok: false }
	// `remappings` : absente, elle le reste ; présente, un tableau d'objets — sinon la sortie n'a pas la forme.
	const remappages = sortie.remappings
	if (remappages !== undefined && (!Array.isArray(remappages) || !remappages.every(estObjet))) return { ok: false }
	// `label` et `probability` d'une étape : un texte, un nombre fini, `null` ou absents — sinon la sortie n'a pas la
	// forme (docs/SPEC-ia.md §14.6).
	const formeEtape = (e: Record<string, unknown>) =>
		(e.label === undefined || e.label === null || typeof e.label === 'string')
		&& (e.probability === undefined || e.probability === null
			|| (typeof e.probability === 'number' && Number.isFinite(e.probability)))
	if (!brut('steps').every(formeEtape)) return { ok: false }

	const cle = (valeur: unknown) => normaliserCle(texte(valeur))

	const proposition: Proposition = {
		version: 2,
		workflow: { name: texte(sortie.workflow.name) },
		nodes: brut('nodes').map((n) => ({
			key: cle(n.key),
			label: texte(n.label),
			nature: texte(n.nature),
			probability: typeof n.probability === 'number' && Number.isFinite(n.probability) ? n.probability : null,
		})),
		steps: brut('steps').map((e) => ({
			node: cle(e.node),
			is_initial: e.is_initial === true,
			label: texte(e.label) === '' ? null : texte(e.label),
			probability: typeof e.probability === 'number' ? e.probability : null,
		})),
		transitions: brut('transitions').map((t) => ({
			from: cle(t.from),
			to: cle(t.to),
			label: texte(t.label),
			require_comment: t.require_comment === true,
		})),
		fields: brut('fields').map((c) => ({
			key: cle(c.key),
			label: texte(c.label),
			type: texte(c.type),
			options: Array.isArray(c.options) ? c.options.map(texte).filter((x) => x !== '') : null,
			currency: typeof c.currency === 'string' && c.currency.trim() !== '' ? c.currency.trim().toUpperCase() : null,
			help_text: typeof c.help_text === 'string' && c.help_text.trim() !== '' ? c.help_text.trim() : null,
		})),
		rules: brut('rules').map((r) => ({
			field: cle(r.field),
			step: cle(r.step),
			visibility: texte(r.visibility),
		})),
		required_fields: brut('required_fields').map((x) => ({
			from: cle(x.from),
			to: cle(x.to),
			field: cle(x.field),
		})),
		...(communes === undefined
			? {}
			: {
					required_common_fields: (communes as Record<string, unknown>[]).map((x) => ({
						from: cle(x.from),
						to: cle(x.to),
						field: cle(x.field),
					})),
				}),
		...(remappages === undefined
			? {}
			: { remappings: (remappages as Record<string, unknown>[]).map((r) => ({ from: cle(r.from), to: cle(r.to) })) }),
	}

	return { ok: true, proposal: proposition }
}
