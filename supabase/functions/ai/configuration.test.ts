// @verifies CRM-097 (docs/BACKLOG.md) — tranche T1 : la configuration de l'assistant et sa cible
// @verifies docs/SPEC-ia.md §3 (variables et défauts), §4 (mode dégradé), §11.6 (le simulateur n'est visé
//           qu'en développement, et l'en-tête est ignoré en production)
// @verifies CRM-097 tranche T3.b — docs/SPEC-ia.md §13.5 (le scénario `modification` du simulateur) ; décision 620
// @verifies CRM-113 tranche T2 — docs/SPEC-ia.md §14.6 (le scénario `catalog` du simulateur) ; décision 677
// @verifies CRM-112 (docs/BACKLOG.md) tranche T7 — docs/SPEC-ia.md §14.11 (le scénario `common_field` du simulateur) ; décision 851

import { describe, expect, it } from 'vitest'
import { CONTEXTE_PAR_DEFAUT, MODELE_PAR_DEFAUT, cibleDe, lireConfiguration } from './configuration.ts'

const env = (valeurs: Record<string, string>) => (nom: string) => valeurs[nom]
const avecScenario = (scenario: string) => new Headers({ 'x-ai-simulator': scenario })

describe('lireConfiguration', () => {
	it('prend les défauts du gabarit pour le modèle et le contexte, et retire la barre finale de l’hôte', () => {
		const c = lireConfiguration(env({ OLLAMA_HOST: 'https://llm.example.test:21434/', OLLAMA_API_KEY: 'sk-x' }))
		expect(c).toEqual({
			hote: 'https://llm.example.test:21434',
			key: 'sk-x',
			model: MODELE_PAR_DEFAUT,
			contexte: CONTEXTE_PAR_DEFAUT,
			hoteSimulateur: null,
		})
	})

	it('un contexte illisible ou négatif retombe sur le défaut, jamais sur une valeur absurde', () => {
		expect(lireConfiguration(env({ OLLAMA_CONTEXT_LENGTH: 'beaucoup' })).contexte).toBe(CONTEXTE_PAR_DEFAUT)
		expect(lireConfiguration(env({ OLLAMA_CONTEXT_LENGTH: '-5' })).contexte).toBe(CONTEXTE_PAR_DEFAUT)
		expect(lireConfiguration(env({ OLLAMA_CONTEXT_LENGTH: '8192' })).contexte).toBe(8192)
	})
})

describe('cibleDe', () => {
	it('sans clé, ou sans serveur, aucune cible : l’assistant est indisponible', () => {
		expect(cibleDe(lireConfiguration(env({ OLLAMA_HOST: 'https://h' })), new Headers())).toBeNull()
		expect(cibleDe(lireConfiguration(env({ OLLAMA_API_KEY: '  ' , OLLAMA_HOST: 'https://h' })), new Headers())).toBeNull()
		expect(cibleDe(lireConfiguration(env({ OLLAMA_API_KEY: 'sk-x' })), new Headers())).toBeNull()
	})

	it('vise le serveur réel avec sa clé', () => {
		expect(cibleDe(lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x' })), new Headers())).toEqual({
			hote: 'https://h',
			key: 'sk-x',
			simulated: false,
		})
	})

	it('EN PRODUCTION — sans `AI_SIMULATOR_HOST` —, l’en-tête du simulateur est ignoré', () => {
		const production = lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x' }))
		expect(cibleDe(production, avecScenario('valid'))).toEqual({ hote: 'https://h', key: 'sk-x', simulated: false })
	})

	it('en développement, un scénario connu vise le simulateur et voyage comme clé', () => {
		const dev = lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x', AI_SIMULATOR_HOST: 'http://ollama-simulator:11434' }))
		expect(cibleDe(dev, avecScenario('inconsistent'))).toEqual({
			hote: 'http://ollama-simulator:11434',
			key: 'simulated-inconsistent',
			simulated: true,
		})
	})

	it('le scénario `modification` de T3.b (docs/SPEC-ia.md §13.5) vise lui aussi le simulateur', () => {
		const dev = lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x', AI_SIMULATOR_HOST: 'http://s' }))
		expect(cibleDe(dev, avecScenario('modification'))).toEqual({ hote: 'http://s', key: 'simulated-modification', simulated: true })
	})

	it('le scénario `catalogue` de `CRM-113` T2 (docs/SPEC-ia.md §14.6) vise lui aussi le simulateur', () => {
		const dev = lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x', AI_SIMULATOR_HOST: 'http://s' }))
		expect(cibleDe(dev, avecScenario('catalog'))).toEqual({ hote: 'http://s', key: 'simulated-catalog', simulated: true })
	})

	it('le scénario `common_field` de `CRM-112` T7 (docs/SPEC-ia.md §14.11) vise lui aussi le simulateur', () => {
		const dev = lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x', AI_SIMULATOR_HOST: 'http://s' }))
		expect(cibleDe(dev, avecScenario('common_field'))).toEqual({ hote: 'http://s', key: 'simulated-common_field', simulated: true })
	})

	it('un scénario inconnu n’ouvre pas le simulateur, même en développement', () => {
		const dev = lireConfiguration(env({ OLLAMA_HOST: 'https://h', OLLAMA_API_KEY: 'sk-x', AI_SIMULATOR_HOST: 'http://s' }))
		expect(cibleDe(dev, avecScenario('../../etc'))?.simulated).toBe(false)
	})
})
