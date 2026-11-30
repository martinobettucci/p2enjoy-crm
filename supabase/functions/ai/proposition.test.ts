// @verifies CRM-097 (docs/BACKLOG.md) — tranche T1 : la proposition `version: 2` ; tranche T2.b : sa mise en forme
// @verifies docs/SPEC-ia.md §2 (la sortie du modèle n'est jamais crue), §6 (clés normalisées par le produit),
//           §6.1 (le format), §12.1 (la fonction ne juge plus le sens : la base le fait, décision 618)
// @verifies CRM-097 tranche T3.b — docs/SPEC-ia.md §13.1 (`remappings`, facultative), §13.5 (le schéma d'une
//           modification l'exige ; sa mise en forme) ; décision 620
// @verifies CRM-113 (docs/BACKLOG.md) tranche T2 — docs/SPEC-ia.md §14.3 (`label` et `probability` d'une étape),
//           §14.6 (le schéma les exige, `null` permis ; la mise en forme les garde, toute autre forme est une réponse
//           invalide) ; décisions 646 et 677 ; tranche T5 : les clés anglaises (décision 679)
// @verifies CRM-112 (docs/BACKLOG.md) tranche T2.d.1 — docs/SPEC-ia.md §6.1 : `required_common_fields`, facultative, mise en
//           forme comme `required_fields` ; absente, elle le reste (décision 825)
//
// Les défauts — le SENS d'une proposition — sont prouvés en base, code par code, par
// `supabase/tests/0078_accepter_suggestion_ia.test.sql`. Ce fichier prouve ce qui reste à la fonction : refuser
// ce qui n'a pas la forme, normaliser les clés partout à la fois, et ne rien corriger d'autre.

import { describe, expect, it } from 'vitest'
import { ELEMENTS_MAX, mettreEnForme, normaliserCle, SCHEMA_MODIFICATION, SCHEMA_WORKFLOW } from './proposition.ts'

/** La forme de la sortie MESURÉE de `gemma4:e2b` le 2026-10-02 (docs/SPEC-ia.md §3), clés comprises. */
const SORTIE_MESUREE = {
	workflow: { name: 'Workflow Refonte Site Web' },
	nodes: [
		{ key: 'A_Prise_de_Contact', label: 'Prise de contact', nature: 'open', probability: 10 },
		{ key: 'C_Maquette_Proposition', label: 'Maquette et devis', nature: 'open', probability: 40 },
		{ key: 'F_Gagne', label: 'Gagné', nature: 'won', probability: 100 },
		{ key: 'G_Perdu', label: 'Perdu', nature: 'lost', probability: 0 },
	],
	steps: [
		{ node: 'A_Prise_de_Contact', is_initial: true },
		{ node: 'C_Maquette_Proposition', is_initial: false },
		{ node: 'F_Gagne', is_initial: false },
		{ node: 'G_Perdu', is_initial: false },
	],
	transitions: [
		{ from: 'A_Prise_de_Contact', to: 'C_Maquette_Proposition', label: 'Lancer la maquette', require_comment: false },
		{ from: 'C_Maquette_Proposition', to: 'F_Gagne', label: 'Devis signé', require_comment: false },
		{ from: 'C_Maquette_Proposition', to: 'G_Perdu', label: 'Abandonner', require_comment: true },
	],
	fields: [
		{ key: 'Budget', label: 'Budget', type: 'money', options: null, currency: 'eur', help_text: null },
		{ key: 'Type de site', label: 'Type de site', type: 'select', options: ['Vitrine', ' ', 'E-commerce'], currency: null, help_text: '  ' },
	],
	rules: [{ field: 'Budget', step: 'C_Maquette_Proposition', visibility: 'required' }],
	required_fields: [{ from: 'C_Maquette_Proposition', to: 'F_Gagne', field: 'Budget' }],
}

type Liste = Record<string, unknown>[]
type Brute = { workflow: { name: string }; nodes: Liste; steps: Liste; transitions: Liste; fields: Liste; rules: Liste; required_fields: Liste }
const copie = () => structuredClone(SORTIE_MESUREE) as unknown as Brute

describe('normaliserCle', () => {
	it.each([
		['D_Présentation_Négociation', 'd-presentation-negociation'],
		['  Gagné !! ', 'gagne'],
		['Type de site', 'type-de-site'],
		['__', ''],
	])('« %s » devient « %s »', (brute, attendue) => {
		expect(normaliserCle(brute)).toBe(attendue)
	})
})

describe('mettreEnForme — la forme', () => {
	it.each([
		['un texte', 'Voici le workflow'],
		['un tableau', []],
		['sans workflow', { ...copie(), workflow: undefined }],
		['une liste qui n’est pas un tableau', { ...copie(), steps: {} }],
		['un élément qui n’est pas un objet', { ...copie(), steps: ['prospection'] }],
	])('%s : réponse invalide, la génération échoue', (_nom, sortie) => {
		expect(mettreEnForme(sortie).ok).toBe(false)
	})

	it(`au-delà de ${ELEMENTS_MAX} éléments : réponse invalide — une dérive du modèle, pas un workflow`, () => {
		const enorme = { ...copie(), fields: Array.from({ length: ELEMENTS_MAX + 1 }, (_, i) => ({ key: `c${i}`, label: 'x', type: 'text' })) }
		expect(mettreEnForme(enorme).ok).toBe(false)
	})
})

describe('mettreEnForme — les clés, et rien d’autre', () => {
	it('la sortie mesurée : clés normalisées PARTOUT à la fois, version posée, aucun défaut calculé ici', () => {
		const forme = mettreEnForme(copie())
		expect(forme.ok).toBe(true)
		if (!forme.ok) return
		expect(forme).not.toHaveProperty('defects')
		expect(forme.proposal.version).toBe(2)
		expect(forme.proposal.steps.map((e) => e.node)).toEqual(['a-prise-de-contact', 'c-maquette-proposition', 'f-gagne', 'g-perdu'])
		expect(forme.proposal.transitions[0]).toEqual({
			from: 'a-prise-de-contact', to: 'c-maquette-proposition', label: 'Lancer la maquette', require_comment: false,
		})
		expect(forme.proposal.rules[0]).toEqual({ field: 'budget', step: 'c-maquette-proposition', visibility: 'required' })
		expect(forme.proposal.required_fields[0]).toEqual({ from: 'c-maquette-proposition', to: 'f-gagne', field: 'budget' })
	})

	it('la forme que la base attend (docs/SPEC-ia.md §12.1) : devise en capitales, choix et aide blancs retirés, probabilité nombre ou null', () => {
		const sortie = copie()
		sortie.nodes[0] = { ...sortie.nodes[0], probability: 'dix' }
		const forme = mettreEnForme(sortie)
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.fields[0]).toMatchObject({ key: 'budget', currency: 'EUR' })
		expect(forme.proposal.fields[1]).toMatchObject({ options: ['Vitrine', 'E-commerce'], help_text: null })
		expect(forme.proposal.nodes[0]?.probability).toBeNull()
		expect(JSON.parse(JSON.stringify(forme.proposal)).nodes[0].probability).toBeNull()
	})

	it('deux étapes initiales et une transition vers une étape absente : AUCUNE correction silencieuse, la base les dira', () => {
		const sortie = copie()
		sortie.steps[1] = { node: 'C_Maquette_Proposition', is_initial: true }
		sortie.transitions.push({ from: 'F_Gagne', to: 'Relance', label: 'Relancer', require_comment: false })
		const forme = mettreEnForme(sortie)
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.steps.filter((e) => e.is_initial)).toHaveLength(2)
		expect(forme.proposal.transitions).toHaveLength(4)
		expect(forme.proposal.transitions[3]).toMatchObject({ from: 'f-gagne', to: 'relance' })
	})
})

describe('T3.b — `remappages` et le schéma d’une modification', () => {
	it('présente : gardée, ses clés normalisées comme toutes les autres', () => {
		const forme = mettreEnForme({ ...copie(), remappings: [{ from: 'Relance', to: 'C_Maquette_Proposition' }] })
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.remappings).toEqual([{ from: 'relance', to: 'c-maquette-proposition' }])
	})

	it('vide : gardée vide — « aucun remappage » ; absente : reste ABSENTE, une création n’en porte pas', () => {
		const vide = mettreEnForme({ ...copie(), remappings: [] })
		if (!vide.ok) throw new Error('forme refusée')
		expect(vide.proposal.remappings).toEqual([])
		const absente = mettreEnForme(copie())
		if (!absente.ok) throw new Error('forme refusée')
		expect(absente.proposal).not.toHaveProperty('remappings')
	})

	it.each([
		['un objet', { from: 'relance', to: 'negociation' }],
		['un texte', 'relance → negociation'],
		['un élément qui n’est pas un objet', ['relance']],
		['null', null],
	])('d’une autre forme (%s) : réponse invalide', (_nom, remappages) => {
		expect(mettreEnForme({ ...copie(), remappings: remappages }).ok).toBe(false)
	})

	it('le schéma d’une modification EXIGE `remappages` et garde tout celui d’une création ; celui-ci ne la connaît pas', () => {
		expect(SCHEMA_MODIFICATION.required).toEqual([...SCHEMA_WORKFLOW.required, 'remappings'])
		expect(SCHEMA_MODIFICATION.properties.remappings.items.required).toEqual(['from', 'to'])
		expect(SCHEMA_MODIFICATION.properties.steps).toBe(SCHEMA_WORKFLOW.properties.steps)
		expect(SCHEMA_WORKFLOW.properties).not.toHaveProperty('remappings')
	})
})

describe('CRM-113 T2 — le libellé et la probabilité d’une étape (docs/SPEC-ia.md §14.3, §14.6 ; clés anglaises, décision 679)', () => {
	const avecEtapes = (etapes: unknown[]) => ({ ...copie(), steps: etapes })

	it('le schéma EXIGE `label` et `probability` sur chaque étape, `null` permis', () => {
		const etape = SCHEMA_WORKFLOW.properties.steps.items
		expect(etape.required).toEqual(['node', 'is_initial', 'label', 'probability'])
		expect(etape.properties.label.type).toEqual(['string', 'null'])
		expect(etape.properties.probability.type).toEqual(['number', 'null'])
	})

	it('gardés : le libellé sans ses espaces de bord, la probabilité telle quelle ; un libellé blanc vaut null', () => {
		const forme = mettreEnForme(avecEtapes([
			{ node: 'Prospection', is_initial: true, label: '  Premier contact ', probability: 15 },
			{ node: 'Gagne', is_initial: false, label: '   ', probability: null },
		]))
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.steps).toEqual([
			{ node: 'prospection', is_initial: true, label: 'Premier contact', probability: 15 },
			{ node: 'gagne', is_initial: false, label: null, probability: null },
		])
	})

	it('absents (une sortie antérieure au schéma) : `null`, rien d’autre n’est inventé', () => {
		const forme = mettreEnForme(avecEtapes([{ node: 'prospection', is_initial: true }]))
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.steps).toEqual([{ node: 'prospection', is_initial: true, label: null, probability: null }])
	})

	it.each([
		['un libellé nombre', { label: 12 }],
		['un libellé objet', { label: { texte: 'A' } }],
		['une probabilité texte', { probability: '40' }],
		['une probabilité infinie', { probability: Number.POSITIVE_INFINITY }],
	])('d’une autre forme (%s) : réponse invalide', (_nom, trait) => {
		expect(mettreEnForme(avecEtapes([{ node: 'prospection', is_initial: true, ...trait }])).ok).toBe(false)
	})

	it('une probabilité hors de 0 à 100 est GARDÉE : c’est la base qui la relève (`step_probability_invalid`)', () => {
		const forme = mettreEnForme(avecEtapes([{ node: 'prospection', is_initial: true, label: null, probability: 140 }]))
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.steps[0]?.probability).toBe(140)
	})
})

describe('CRM-112 T2.d.1 — les exigences de champ commun (docs/SPEC-ia.md §6.1, décision 825)', () => {
	it('le schéma les décrit, sans les exiger : une proposition sans champ commun exigé n’a pas à les porter', () => {
		expect(SCHEMA_WORKFLOW.properties).toHaveProperty('required_common_fields')
		expect(SCHEMA_WORKFLOW.required).not.toContain('required_common_fields')
	})

	it('absentes, elles le restent : rien n’est inventé', () => {
		const forme = mettreEnForme(copie())
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal).not.toHaveProperty('required_common_fields')
	})

	it('présentes, leurs clés sont normalisées comme celles des exigences', () => {
		const forme = mettreEnForme({ ...copie(), required_common_fields: [{ from: 'C_Maquette_Proposition', to: 'F_Gagne', field: ' SIRET ' }] })
		if (!forme.ok) throw new Error('forme refusée')
		expect(forme.proposal.required_common_fields).toEqual([{ from: 'c-maquette-proposition', to: 'f-gagne', field: 'siret' }])
	})

	it('une liste qui n’est pas un tableau d’objets n’a pas la forme', () => {
		expect(mettreEnForme({ ...copie(), required_common_fields: 'siret' }).ok).toBe(false)
		expect(mettreEnForme({ ...copie(), required_common_fields: ['siret'] }).ok).toBe(false)
	})

	it('elles comptent dans le plafond d’éléments', () => {
		const base = copie()
		const deja = ['nodes', 'steps', 'transitions', 'fields', 'rules', 'required_fields'].reduce((n, l) => n + (base[l as keyof Brute] as unknown[]).length, 0)
		const trop = Array.from({ length: ELEMENTS_MAX - deja + 1 }, () => ({ from: 'a', to: 'b', field: 'c' }))
		expect(mettreEnForme({ ...base, required_common_fields: trop }).ok).toBe(false)
	})
})
