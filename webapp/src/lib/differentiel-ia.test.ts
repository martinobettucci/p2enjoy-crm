// @verifies CRM-097 (docs/BACKLOG.md) — tranche T3.c : ce qu'une suggestion change à un workflow existant
// @verifies docs/SPEC-ia.md §13.1 (identité par clés : conservé, nouveau, retiré), §13.6 (le différentiel ; les
//           affaires des étapes retirées) ; docs/DESIGN_SYSTEM.md §5.53 (le nom du workflow, le rang parmi les étapes
//           conservées, une étape retirée vide qui ne paraît pas) ; décision 620
// @verifies CRM-113 tranche T5 — décision 679 : les clés `label` et `probability` ; une différence de casse seule du nom
//           n'est pas un changement
// @verifies CRM-113 (docs/BACKLOG.md) tranche T3 — docs/SPEC-ia.md §14.4 (une étape conservée dont le nom ou la
//           probabilité EFFECTIFS changent est modifiée ; une cible muette garde la surcharge vivante) ;
//           docs/DESIGN_SYSTEM.md §5.52 bis ; décision 677
// @verifies CRM-112 (docs/BACKLOG.md) tranche T2.d.3 — docs/SPEC-ia.md §6.1 et §12.5 (les exigences de champ commun
//           comparées au vivant, seulement quand la cible porte la liste) ; docs/DESIGN_SYSTEM.md §5.52 ter ; décision 825

import { describe, expect, it } from 'vitest'
import type { PropositionIa } from './brouillon-ia'
import { differentiel, etapesRetireesOccupees } from './differentiel-ia'

/** Le workflow vivant, tel que `workflow_proposal` le rend : une transition sans libellé propre porte « ». */
const VIVANTE: PropositionIa = {
	version: 2,
	workflow: { name: 'Pipeline' },
	nodes: [],
	steps: [
		{ node: 'prospection', is_initial: true },
		{ node: 'relance', is_initial: false },
		{ node: 'negociation', is_initial: false },
		{ node: 'perdu', is_initial: false },
	],
	transitions: [
		{ from: 'prospection', to: 'relance', label: '', require_comment: false },
		{ from: 'relance', to: 'negociation', label: 'Relancer', require_comment: false },
		{ from: 'negociation', to: 'perdu', label: 'Perdre', require_comment: true },
	],
	fields: [
		{ key: 'budget', label: 'Budget', type: 'money', options: null, currency: 'EUR', help_text: null },
		{ key: 'source', label: 'Source', type: 'select', options: ['Salon', 'Site'], currency: null, help_text: null },
	],
	rules: [{ field: 'budget', step: 'negociation', visibility: 'required' }],
	required_fields: [{ from: 'negociation', to: 'perdu', field: 'source' }],
}

const copie = (): PropositionIa => structuredClone(VIVANTE) as PropositionIa

describe('differentiel', () => {
	it('la composition vivante comparée à elle-même : rien ne change', () => {
		expect(differentiel(VIVANTE, copie())).toEqual([])
	})

	it('le nom du workflow, quand la cible le change, vient en tête', () => {
		const cible = { ...copie(), workflow: { name: 'Pipeline revu' } }
		expect(differentiel(VIVANTE, cible)[0]).toEqual({
			kind: 'modification',
			subject: { collection: 'workflow' },
			attributs: [{ code: 'name', avant: 'Pipeline', apres: 'Pipeline revu' }],
		})
	})

	it('une étape retirée, une ajoutée : aucune étape conservée ne paraît déplacée', () => {
		const cible = copie()
		const sansRelance = { ...cible, steps: cible.steps.filter((e) => e.node !== 'relance') }
		const avecQualification = {
			...sansRelance,
			steps: [sansRelance.steps[0]!, { node: 'qualification', is_initial: false }, ...sansRelance.steps.slice(1)],
		}
		const etapes = differentiel(VIVANTE, avecQualification).filter((c) => c.subject.collection === 'steps')
		expect(etapes).toEqual([
			{ kind: 'ajout', subject: { collection: 'steps', key: 'qualification' }, attributs: [] },
			{ kind: 'retrait', subject: { collection: 'steps', key: 'relance' }, attributs: [] },
		])
	})

	it('deux étapes conservées échangées : leur rang parmi les conservées change, et lui seul', () => {
		const cible = copie()
		const echangees = { ...cible, steps: [cible.steps[0]!, cible.steps[2]!, cible.steps[1]!, cible.steps[3]!] }
		expect(differentiel(VIVANTE, echangees)).toEqual([
			{ kind: 'modification', subject: { collection: 'steps', key: 'negociation' }, attributs: [{ code: 'rang', avant: 3, apres: 2 }] },
			{ kind: 'modification', subject: { collection: 'steps', key: 'relance' }, attributs: [{ code: 'rang', avant: 2, apres: 3 }] },
		])
	})

	it('l’étape initiale déplacée : deux modifications de « is_initial »', () => {
		const cible = copie()
		const initiale = { ...cible, steps: cible.steps.map((e) => ({ ...e, is_initial: e.node === 'relance' })) }
		expect(differentiel(VIVANTE, initiale).map((c) => [c.subject, c.attributs])).toEqual([
			[{ collection: 'steps', key: 'prospection' }, [{ code: 'is_initial', avant: true, apres: false }]],
			[{ collection: 'steps', key: 'relance' }, [{ code: 'is_initial', avant: false, apres: true }]],
		])
	})

	it('les transitions par leur couple : libellé et motif modifiés, une ajoutée, une retirée', () => {
		const cible = copie()
		const transitions = {
			...cible,
			transitions: [
				{ from: 'prospection', to: 'relance', label: 'Relancer le contact', require_comment: false },
				{ from: 'negociation', to: 'perdu', label: 'Perdre', require_comment: false },
				{ from: 'prospection', to: 'perdu', label: 'Abandonner', require_comment: true },
			],
		}
		expect(differentiel(VIVANTE, transitions)).toEqual([
			{
				kind: 'modification',
				subject: { collection: 'transitions', from: 'prospection', to: 'relance' },
				attributs: [{ code: 'label', avant: '', apres: 'Relancer le contact' }],
			},
			{
				kind: 'modification',
				subject: { collection: 'transitions', from: 'negociation', to: 'perdu' },
				attributs: [{ code: 'require_comment', avant: true, apres: false }],
			},
			{ kind: 'ajout', subject: { collection: 'transitions', from: 'prospection', to: 'perdu' }, attributs: [] },
			{ kind: 'retrait', subject: { collection: 'transitions', from: 'relance', to: 'negociation' }, attributs: [] },
		])
	})

	it('les champs par leur clé : choix et type modifiés, un champ retiré', () => {
		const cible = copie()
		const champs = {
			...cible,
			fields: [{ key: 'source', label: 'Source', type: 'multiselect', options: ['Salon', 'Site', 'Réseau'], currency: null, help_text: null }],
		}
		expect(differentiel(VIVANTE, champs).filter((c) => c.subject.collection === 'fields')).toEqual([
			{
				kind: 'modification',
				subject: { collection: 'fields', key: 'source' },
				attributs: [
					{ code: 'type', avant: 'select', apres: 'multiselect' },
					{ code: 'options', avant: ['Salon', 'Site'], apres: ['Salon', 'Site', 'Réseau'] },
				],
			},
			{ kind: 'retrait', subject: { collection: 'fields', key: 'budget' }, attributs: [] },
		])
	})

	it('une règle par son couple, une exigence par son triplet', () => {
		const cible = copie()
		const modifiee = {
			...cible,
			rules: [{ field: 'budget', step: 'negociation', visibility: 'visible' }],
			required_fields: [{ from: 'negociation', to: 'perdu', field: 'budget' }],
		}
		expect(differentiel(VIVANTE, modifiee)).toEqual([
			{
				kind: 'modification',
				subject: { collection: 'rules', field: 'budget', step: 'negociation' },
				attributs: [{ code: 'visibility', avant: 'required', apres: 'visible' }],
			},
			{ kind: 'ajout', subject: { collection: 'required_fields', from: 'negociation', to: 'perdu', field: 'budget' }, attributs: [] },
			{ kind: 'retrait', subject: { collection: 'required_fields', from: 'negociation', to: 'perdu', field: 'source' }, attributs: [] },
		])
	})
})

describe('etapesRetireesOccupees', () => {
	const cible = (): PropositionIa => ({ ...copie(), steps: copie().steps.filter((e) => e.node !== 'relance' && e.node !== 'perdu') })

	it('seules les étapes retirées QUI PORTENT des affaires, dans l’ordre vivant ; une étape vide ne paraît pas', () => {
		expect(etapesRetireesOccupees(VIVANTE, cible(), { prospection: 11, relance: 9, perdu: 0 })).toEqual([
			{ key: 'relance', cards: 9, destination: null },
		])
	})

	it('la destination vient des remappages de la cible ; aucune n’est devinée', () => {
		const avecRemappage = { ...cible(), remappings: [{ from: 'relance', to: 'negociation' }] }
		expect(etapesRetireesOccupees(VIVANTE, avecRemappage, { relance: 9, perdu: 1 })).toEqual([
			{ key: 'relance', cards: 9, destination: 'negociation' },
			{ key: 'perdu', cards: 1, destination: null },
		])
	})
})

describe('CRM-113 T3 — le nom et la probabilité effectifs d’une étape (docs/SPEC-ia.md §14.4)', () => {
	/**
	 * La composition vivante telle que la base la rend depuis `0102`, et par les clés `label` et `probability` depuis
	 * `0103` (RÉVISÉ PAR LA DÉCISION 679) : chaque étape porte son nom et sa probabilité.
	 */
	const NOMMEE: PropositionIa = {
		...VIVANTE,
		steps: VIVANTE.steps.map((e) => ({ ...e, label: e.node === 'relance' ? 'Relance client' : e.node, probability: 20 })),
	}
	const cible = (modif: (e: PropositionIa['steps'][number]) => PropositionIa['steps'][number]): PropositionIa => ({
		...NOMMEE,
		steps: NOMMEE.steps.map(modif),
	})

	it('un nom et une probabilité qui changent : l’étape est modifiée, avec ses deux attributs', () => {
		const changements = differentiel(NOMMEE, cible((e) => (e.node === 'relance' ? { ...e, label: 'Rappel', probability: 30 } : e)))
		expect(changements).toEqual([
			{
				kind: 'modification',
				subject: { collection: 'steps', key: 'relance' },
				attributs: [
					{ code: 'nom_etape', avant: 'Relance client', apres: 'Rappel' },
					{ code: 'probability', avant: 20, apres: 30 },
				],
			},
		])
	})

	it('une cible muette — `null`, absente, blanche — garde la surcharge vivante : rien ne change', () => {
		expect(differentiel(NOMMEE, cible((e) => ({ ...e, label: null, probability: null })))).toEqual([])
		expect(differentiel(NOMMEE, cible(({ node: noeud, is_initial: initiale }) => ({ node: noeud, is_initial: initiale })))).toEqual([])
		expect(differentiel(NOMMEE, cible((e) => ({ ...e, label: '  ' })))).toEqual([])
	})

	it('T5 — un nom qui ne diffère du vivant que par la casse n’est pas un changement (décision 679)', () => {
		expect(differentiel(NOMMEE, cible((e) => (e.node === 'relance' ? { ...e, label: ' RELANCE CLIENT ' } : e)))).toEqual([])
		const accent = differentiel(NOMMEE, cible((e) => (e.node === 'relance' ? { ...e, label: 'Relance cliént' } : e)))
		expect(accent).toHaveLength(1)
	})
})

describe('CRM-112 T2.d.3 — les champs communs exigés (docs/SPEC-ia.md §6.1, §12.5)', () => {
	const vivante: PropositionIa = { ...copie(), required_common_fields: [{ from: 'relance', to: 'negociation', field: 'siret' }] }

	it('une cible qui porte la liste se compare au vivant : ajout et retrait, par le triplet', () => {
		const cible: PropositionIa = { ...copie(), required_common_fields: [{ from: 'negociation', to: 'perdu', field: 'siret' }] }
		expect(differentiel(vivante, cible).filter((c) => c.subject.collection === 'required_common_fields')).toEqual([
			{ kind: 'ajout', subject: { collection: 'required_common_fields', from: 'negociation', to: 'perdu', field: 'siret' }, attributs: [] },
			{ kind: 'retrait', subject: { collection: 'required_common_fields', from: 'relance', to: 'negociation', field: 'siret' }, attributs: [] },
		])
	})

	it('portée vide, elle retire tout ; un vivant sans liste n’a rien à retirer', () => {
		expect(differentiel(vivante, { ...copie(), required_common_fields: [] }).map((c) => c.kind)).toEqual(['retrait'])
		expect(differentiel(copie(), { ...copie(), required_common_fields: [] })).toEqual([])
	})

	it('une cible sans la liste — une révision antérieure — garde le vivant : rien à dire', () => {
		expect(differentiel(vivante, copie())).toEqual([])
	})

	it('la même liste ne change rien', () => {
		expect(differentiel(vivante, structuredClone(vivante) as PropositionIa)).toEqual([])
	})
})
