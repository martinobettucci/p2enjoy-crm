// @verifies INC-150 (docs/INCONSISTENCY_REPORT.md) — « les scripts sont la façade canonique, et `npm` ne les double jamais » (README.md §5, INC-008) : aucun harnais de vérification (`scripts/verify-*.sh`)
//           ne reçoit d'alias dans le `package.json`. `verify:identites` en était le seul des cinquante et un ; le responsable l'a fait retirer (docs/JOURNAL.md décision 1050, point 2).
// @verifies docs/SPEC-test-harness.md §3.20 (a) ; docs/BACKLOG.md « Correctif — INC-150 »
//
// Ce qui reste dans `package.json` : les commandes de la chaîne Node — types, build, tests, générateurs — dont l'implémentation se trouve être un shell (`test:sql`, `types:check`, `types:generate`).

import { readFileSync } from 'node:fs'
import { describe, expect, it } from 'vitest'

/** Les scripts `npm` dont la commande lance un harnais `scripts/verify-*.sh`. */
export function aliasDeHarnais(scripts: Record<string, string>): string[] {
	return Object.entries(scripts)
		.filter(([, commande]) => /(^|[\s;&|])(?:\.\/)?scripts\/verify-[a-z0-9-]+\.sh\b/.test(commande))
		.map(([nom]) => nom)
		.sort()
}

describe('l’analyse des alias de harnais (INC-150)', () => {
	it('nomme un script npm qui lance un harnais', () => {
		expect(aliasDeHarnais({ 'verify:identites': './scripts/verify-identites.sh', build: 'vite build' })).toEqual(['verify:identites'])
		expect(aliasDeHarnais({ x: 'bash scripts/verify-a-b.sh --rapide', y: 'cd . && scripts/verify-c.sh' })).toEqual(['x', 'y'])
	})
	it('laisse passer les commandes de la chaîne Node et les scripts qui ne sont pas des harnais', () => {
		expect(aliasDeHarnais({ 'test:sql': 'scripts/run-sql-tests.sh', 'types:check': 'scripts/generate-types.sh --check', build: 'vite build', typecheck: 'tsc -p tsconfig.json' })).toEqual([])
	})
})

describe('le package.json ne double aucun harnais (INC-150)', () => {
	it('aucun script npm ne lance un scripts/verify-*.sh', () => {
		const paquet = JSON.parse(readFileSync('package.json', 'utf8')) as { scripts: Record<string, string> }
		expect(aliasDeHarnais(paquet.scripts), 'ces alias doublent la façade des scripts').toEqual([])
	})
})
