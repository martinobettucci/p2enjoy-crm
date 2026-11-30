// @verifies CRM-097 (docs/BACKLOG.md) — tranche T2.c : la correction à la main d'une suggestion
// @verifies docs/SPEC-ia.md §12.5 (ce qui se corrige dans l'aperçu ; « un retrait emporte ce qui en dépend, comme la
//           base l'emporterait » ; l'ajout d'une transition) ; docs/DESIGN_SYSTEM.md §5.52 (ce qu'un retrait
//           emporte est annoncé : les comptes viennent d'ici)
// @verifies CRM-097 tranche T3.c — docs/SPEC-ia.md §13.1 (`remappings`, facultative), §13.6 (choisir une destination
//           écrit le remappage ; « Aucune destination » le retire) ; décision 620
// @verifies CRM-113 (docs/BACKLOG.md) tranches T3 et T5 — docs/SPEC-ia.md §14.3 (l'étape porte `label` et `probability`,
//           décision 679 ; un libellé qui ne diffère que par la casse est le même nom),
//           §14.7 (le nom et la probabilité de toute étape se corrigent ; « Utiliser le nœud du catalogue » les garde,
//           ou rien quand ils sont égaux) ; docs/DESIGN_SYSTEM.md §5.52 bis (le nom effectif) ; décision 677
// @verifies CRM-112 (docs/BACKLOG.md) tranche T2.d.3 — docs/SPEC-ia.md §6.1 (`required_common_fields`, facultative : portée,
//           elle décide ; absente, rien ne change) et §12.5 (une correction garde la liste telle qu'elle est ; une
//           exigence commune se retire, et les retraits en cascade l'emportent) ; docs/DESIGN_SYSTEM.md §5.52 ter
//           (les cascades comptées avec les exigences) ; décision 825

import { describe, expect, it } from 'vitest'
import {
	ajouterTransition,
	definirRemappage,
	designerInitiale,
	memeLibelle,
	memesPropositions,
	modifierChamp,
	modifierEtape,
	modifierNoeud,
	nomEffectifEtape,
	normaliser,
	retirerChamp,
	retirerEtape,
	retirerExigenceCommune,
	retirerTransition,
	utiliserNoeudDuCatalogue,
	type PropositionIa,
} from './brouillon-ia'

/** La proposition `valid` du simulateur, telle que la base la conserve (clés normalisées). */
const VALIDE: PropositionIa = {
	version: 2,
	workflow: { name: 'Cycle d’une agence web' },
	nodes: [
		{ key: 'prise-de-contact', label: 'Prise de contact', nature: 'open', probability: 10 },
		{ key: 'maquette', label: 'Maquette et devis', nature: 'open', probability: 40 },
		{ key: 'gagne-web', label: 'Gagné', nature: 'won', probability: 100 },
		{ key: 'perdu-web', label: 'Perdu', nature: 'lost', probability: 0 },
	],
	steps: [
		{ node: 'prise-de-contact', is_initial: true },
		{ node: 'maquette', is_initial: false },
		{ node: 'gagne-web', is_initial: false },
		{ node: 'perdu-web', is_initial: false },
	],
	transitions: [
		{ from: 'prise-de-contact', to: 'maquette', label: 'Lancer la maquette', require_comment: false },
		{ from: 'maquette', to: 'gagne-web', label: 'Devis signé', require_comment: false },
		{ from: 'prise-de-contact', to: 'perdu-web', label: 'Abandonner', require_comment: true },
		{ from: 'maquette', to: 'perdu-web', label: 'Abandonner', require_comment: true },
	],
	fields: [
		{ key: 'budget', label: 'Budget', type: 'money', options: null, currency: 'EUR', help_text: null },
		{ key: 'type-de-site', label: 'Type de site', type: 'select', options: ['Vitrine', 'E-commerce'], currency: null, help_text: null },
	],
	rules: [{ field: 'budget', step: 'maquette', visibility: 'required' }],
	required_fields: [{ from: 'maquette', to: 'gagne-web', field: 'budget' }],
}

describe('les retraits emportent ce qui en dépend, et le disent', () => {
	it('retirer une étape : ses transitions entrantes et sortantes, leurs exigences, ses règles et son nœud proposé', () => {
		const { proposal: proposition, emportes } = retirerEtape(VALIDE, 'maquette')
		expect(emportes).toEqual({ transitions: 3, rules: 1, required_fields: 1 })
		expect(proposition.steps.map((e) => e.node)).toEqual(['prise-de-contact', 'gagne-web', 'perdu-web'])
		expect(proposition.nodes.map((n) => n.key)).not.toContain('maquette')
		expect(proposition.transitions).toEqual([VALIDE.transitions[2]])
		expect(proposition.rules).toEqual([])
		expect(proposition.required_fields).toEqual([])
		// Rien n'est muté : la révision d'origine reste entière pour « Rétablir ».
		expect(VALIDE.steps).toHaveLength(4)
	})

	it('retirer une étape qui vise un nœud du catalogue ne retire aucun nœud proposé', () => {
		const avecCatalogue: PropositionIa = { ...VALIDE, steps: [...VALIDE.steps, { node: 'relance', is_initial: false }] }
		expect(retirerEtape(avecCatalogue, 'relance').proposal.nodes).toHaveLength(4)
	})

	it('retirer une transition emporte ses exigences, et seulement les siennes', () => {
		expect(retirerTransition(VALIDE, 1)).toMatchObject({ emportes: { transitions: 0, rules: 0, required_fields: 1 } })
		expect(retirerTransition(VALIDE, 0).emportes.required_fields).toBe(0)
		expect(retirerTransition(VALIDE, 9)).toEqual({ proposal: VALIDE, emportes: { transitions: 0, rules: 0, required_fields: 0 } })
	})

	it('retirer un champ emporte ses règles et ses exigences', () => {
		const { proposal: proposition, emportes } = retirerChamp(VALIDE, 0)
		expect(emportes).toEqual({ transitions: 0, rules: 1, required_fields: 1 })
		expect(proposition.fields.map((c) => c.key)).toEqual(['type-de-site'])
	})
})

describe('les corrections', () => {
	it('l’étape initiale est unique : la désigner retire la marque des autres', () => {
		expect(designerInitiale(VALIDE, 'maquette').steps.filter((e) => e.is_initial).map((e) => e.node)).toEqual(['maquette'])
	})

	it('« utiliser le nœud du catalogue » retire le nœud proposé et garde l’étape', () => {
		const corrigee = utiliserNoeudDuCatalogue(VALIDE, 'perdu-web')
		expect(corrigee.nodes.map((n) => n.key)).not.toContain('perdu-web')
		expect(corrigee.steps.map((e) => e.node)).toContain('perdu-web')
	})

	it('modifier un nœud, un champ, ajouter une transition', () => {
		expect(modifierNoeud(VALIDE, 'maquette', { probability: 55 }).nodes[1]?.probability).toBe(55)
		expect(modifierChamp(VALIDE, 1, { options: ['Vitrine', 'E-commerce', 'Intranet'] }).fields[1]?.options).toHaveLength(3)
		const ajoutee = ajouterTransition(VALIDE, { from: 'gagne-web', to: 'perdu-web', label: 'Annuler', require_comment: true })
		expect(ajoutee.transitions.at(-1)).toEqual({ from: 'gagne-web', to: 'perdu-web', label: 'Annuler', require_comment: true })
	})
})

describe('comparer et envoyer', () => {
	it('deux propositions égales à l’ordre des clés près sont les mêmes ; une correction les distingue', () => {
		const desordonnee = JSON.parse(JSON.stringify({ ...VALIDE, workflow: { name: VALIDE.workflow.name }, version: 1 })) as PropositionIa
		expect(memesPropositions(VALIDE, desordonnee)).toBe(true)
		expect(memesPropositions(VALIDE, modifierNoeud(VALIDE, 'maquette', { label: 'Maquette' }))).toBe(false)
	})

	it('la forme canonique ne porte que les clés du format `version: 1`', () => {
		const bruitee = { ...VALIDE, workflow: { name: 'x', autre: 1 } } as unknown as PropositionIa
		expect(Object.keys(normaliser(bruitee).workflow)).toEqual(['name'])
	})
})

describe('T3.c — les remappages d’une modification', () => {
	it('choisir une destination l’écrit ; en choisir une autre la REMPLACE ; « Aucune destination » la retire', () => {
		const une = definirRemappage(VALIDE, 'relance', 'maquette')
		expect(une.remappings).toEqual([{ from: 'relance', to: 'maquette' }])
		expect(definirRemappage(une, 'relance', 'gagne-web').remappings).toEqual([{ from: 'relance', to: 'gagne-web' }])
		expect(definirRemappage(une, 'relance', null).remappings).toEqual([])
		expect(definirRemappage(definirRemappage(une, 'signature', 'maquette'), 'relance', null).remappings).toEqual([
			{ from: 'signature', to: 'maquette' },
		])
	})

	it('retirer une étape retire les remappages qui la visaient — une destination absente n’en est plus une', () => {
		const remappee = definirRemappage(definirRemappage(VALIDE, 'relance', 'maquette'), 'signature', 'gagne-web')
		expect(retirerEtape(remappee, 'maquette').proposal.remappings).toEqual([{ from: 'signature', to: 'gagne-web' }])
		expect(retirerEtape(VALIDE, 'maquette').proposal).not.toHaveProperty('remappings')
	})

	it('la forme canonique garde les remappages ; absents, ils restent absents — une création n’en porte pas', () => {
		expect(normaliser(definirRemappage(VALIDE, 'relance', 'maquette')).remappings).toEqual([{ from: 'relance', to: 'maquette' }])
		expect(normaliser(VALIDE)).not.toHaveProperty('remappings')
		expect(memesPropositions(VALIDE, definirRemappage(VALIDE, 'relance', 'maquette'))).toBe(false)
	})
})

// RÉVISÉ PAR LA DÉCISION 679 (CRM-113 T5) : les clés de l'étape passent à l'anglais, `label` et `probability` ; les
// gestes gardent leurs noms français, comme tout le code (CLAUDE.md, « La langue des identifiants »).
describe('CRM-113 T3 — le nom et la probabilité d’une étape (docs/SPEC-ia.md §14.3, §14.7)', () => {
	const CATALOGUE = new Map([
		['negociation', { label: 'Négociation', probability: 50 }],
		['maquette', { label: 'Maquette et devis', probability: 40 }],
	])
	const avecCatalogue: PropositionIa = {
		...VALIDE,
		nodes: [...VALIDE.nodes.filter((n) => n.key !== 'maquette'), { key: 'negociation', label: 'Discussion commerciale', nature: 'open', probability: 60 }],
		steps: [...VALIDE.steps.filter((e) => e.node !== 'maquette'), { node: 'negociation', is_initial: false }],
	}

	it('modifier le nom et la probabilité d’une étape ; un nom blanc vaut l’absence de surcharge', () => {
		const posee = modifierEtape(VALIDE, 'maquette', { label: 'Devis', probability: 45 })
		expect(posee.steps[1]).toEqual({ node: 'maquette', is_initial: false, label: 'Devis', probability: 45 })
		const videe = modifierEtape(posee, 'maquette', { label: '   ' })
		expect(videe.steps[1]).toEqual({ node: 'maquette', is_initial: false, label: null, probability: 45 })
		expect(modifierEtape(videe, 'maquette', { probability: null }).steps[1]?.probability).toBeNull()
		expect(posee.steps[0]).toBe(VALIDE.steps[0])
	})

	it('le nom effectif : celui de l’étape, sinon du nœud proposé, sinon du catalogue, sinon la clé', () => {
		const nommee = modifierEtape(avecCatalogue, 'negociation', { label: 'Échange' })
		expect(nomEffectifEtape(nommee, 'negociation', CATALOGUE)).toBe('Échange')
		expect(nomEffectifEtape(avecCatalogue, 'negociation', CATALOGUE)).toBe('Discussion commerciale')
		const sansNoeud = utiliserNoeudDuCatalogue(avecCatalogue, 'negociation')
		expect(nomEffectifEtape(sansNoeud, 'negociation', CATALOGUE)).toBe('Négociation')
		expect(nomEffectifEtape(VALIDE, 'inconnu', CATALOGUE)).toBe('inconnu')
	})

	it('« utiliser le nœud du catalogue » garde le nom et la probabilité qui diffèrent du catalogue', () => {
		const resultat = utiliserNoeudDuCatalogue(avecCatalogue, 'negociation', CATALOGUE.get('negociation'))
		expect(resultat.nodes.some((n) => n.key === 'negociation')).toBe(false)
		expect(resultat.steps.find((e) => e.node === 'negociation')).toEqual({
			node: 'negociation', is_initial: false, label: 'Discussion commerciale', probability: 60,
		})
	})

	it('égaux au catalogue, ils ne surchargent rien ; un nom que l’étape porte déjà l’emporte', () => {
		const egal = modifierNoeud(avecCatalogue, 'negociation', { label: ' Négociation ', probability: 50 })
		expect(utiliserNoeudDuCatalogue(egal, 'negociation', CATALOGUE.get('negociation')).steps.find((e) => e.node === 'negociation'))
			.toEqual({ node: 'negociation', is_initial: false, label: null, probability: null })
		const dejaNommee = modifierEtape(avecCatalogue, 'negociation', { label: 'Échange' })
		expect(utiliserNoeudDuCatalogue(dejaNommee, 'negociation', CATALOGUE.get('negociation')).steps.find((e) => e.node === 'negociation')?.label)
			.toBe('Échange')
	})

	it('la forme canonique porte le nom et la probabilité de chaque étape, `null` quand une révision antérieure ne les a pas', () => {
		expect(normaliser(VALIDE).steps[0]).toEqual({ node: 'prise-de-contact', is_initial: true, label: null, probability: null })
		expect(memesPropositions(VALIDE, normaliser(VALIDE))).toBe(true)
		expect(memesPropositions(VALIDE, modifierEtape(VALIDE, 'maquette', { label: 'Devis' }))).toBe(false)
	})

	it('T5 — un libellé qui ne diffère du catalogue que par la casse n’est pas reporté (décision 679)', () => {
		const casse = modifierNoeud(avecCatalogue, 'negociation', { label: 'NÉGOCIATION ', probability: 50 })
		expect(utiliserNoeudDuCatalogue(casse, 'negociation', CATALOGUE.get('negociation')).steps.find((e) => e.node === 'negociation'))
			.toEqual({ node: 'negociation', is_initial: false, label: null, probability: null })
	})

	it('T5 — le même libellé : à la casse et aux espaces de bord près, et rien d’autre', () => {
		expect(memeLibelle(' Négociation', 'NÉGOCIATION ')).toBe(true)
		expect(memeLibelle('Négociation', 'Negociation')).toBe(false)
		expect(memeLibelle(null, '  ')).toBe(true)
		expect(memeLibelle('Devis', null)).toBe(false)
	})
})

describe('CRM-112 T2.d.3 — les champs communs exigés (docs/SPEC-ia.md §6.1, §12.5)', () => {
	const COMMUNES: PropositionIa = {
		...VALIDE,
		required_common_fields: [
			{ from: 'maquette', to: 'gagne-web', field: 'siret' },
			{ from: 'prise-de-contact', to: 'maquette', field: 'secteur' },
		],
	}

	it('la forme canonique GARDE la liste : une correction enregistrée ne l’efface pas', () => {
		expect(normaliser(COMMUNES).required_common_fields).toEqual(COMMUNES.required_common_fields)
		expect(memesPropositions(VALIDE, COMMUNES)).toBe(false)
	})

	it('portée vide, elle reste portée — elle décide ; absente, elle reste absente — une révision antérieure', () => {
		expect(normaliser({ ...VALIDE, required_common_fields: [] })).toHaveProperty('required_common_fields', [])
		expect(normaliser(VALIDE)).not.toHaveProperty('required_common_fields')
		expect(memesPropositions(VALIDE, { ...VALIDE, required_common_fields: [] })).toBe(false)
	})

	it('une exigence commune se retire, seule', () => {
		expect(retirerExigenceCommune(COMMUNES, 0).required_common_fields).toEqual([COMMUNES.required_common_fields?.[1]])
		expect(retirerExigenceCommune(COMMUNES, 9).required_common_fields).toEqual(COMMUNES.required_common_fields)
		expect(retirerExigenceCommune(VALIDE, 0)).not.toHaveProperty('required_common_fields')
	})

	it('retirer une étape ou une transition emporte les exigences communes qui la touchent, comptées avec les exigences', () => {
		const etape = retirerEtape(COMMUNES, 'maquette')
		expect(etape.proposal.required_common_fields).toEqual([])
		expect(etape.emportes).toEqual({ transitions: 3, rules: 1, required_fields: 3 })
		const transition = retirerTransition(COMMUNES, 1)
		expect(transition.proposal.required_common_fields).toEqual([COMMUNES.required_common_fields?.[1]])
		expect(transition.emportes.required_fields).toBe(2)
		// Absente, la liste le reste : un retrait n'invente pas une décision que la révision ne portait pas.
		expect(retirerEtape(VALIDE, 'maquette').proposal).not.toHaveProperty('required_common_fields')
		expect(retirerTransition(VALIDE, 1).proposal).not.toHaveProperty('required_common_fields')
	})

	it('retirer un champ de la proposition ne touche pas aux exigences communes', () => {
		expect(retirerChamp(COMMUNES, 0).proposal.required_common_fields).toEqual(COMMUNES.required_common_fields)
	})
})
