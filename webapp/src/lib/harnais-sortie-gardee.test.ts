// @verifies INC-391 (docs/BACKLOG.md « Correctifs — INC-389, INC-390 et INC-391 ») — `verify-harness.sh` ne jette la sortie d'AUCUNE suite dont il rend le verdict : le §10 déclarait « e2e:api reste rouge après restauration »
//           avec `>/dev/null 2>&1`, sans citer un test ; il a fallu recouper le journal de la campagne pour nommer `demarrage.spec.ts:125` et `:173`
// @verifies docs/SPEC-test-harness.md §3.28 (b) ; docs/INCONSISTENCY_REPORT.md INC-298 (f), INC-387 (le même motif) ; docs/JOURNAL.md décision 1092 (CLAUDE.md §18 : le test échoue avant la correction)
//
// Contrôle de sources : une suite dont le verdict est un `if npm run … ; then ok … else fail …` garde sa sortie dans un fichier et la cite sur un échec (la fin ET la liste des tests en échec, `citer_suite`) ;
// un `|| true` (une exécution dont on ne juge que l'effet, comme le contrôle 4 du build) reste admis.

import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

/**
 * Les suites dont un VERT est attendu (`if npm run … ; then ok …`) et dont la sortie est jetée : si elles rougissent, rien ne dit quel test.
 * Les contrôles de NON-COMPLAISANCE (§9 : `then fail …` — une dégradation posée doit rendre la suite rouge) sont exclus : leur rouge est l'attendu, et il n'y a rien à citer.
 */
export function verdictsSansSortie(texte: string): string[] {
	const lignes = texte.split('\n')
	const sans: string[] = []
	lignes.forEach((ligne, i) => {
		if (ligne.trimStart().startsWith('#')) return
		if (!/^\s*if\s+npm run\b/.test(ligne) || !/>\/dev\/null 2>&1/.test(ligne)) return
		if (/^\s*ok\s+"/.test(lignes[i + 1] ?? '')) sans.push(ligne.trim())
	})
	return sans
}

/** Les échecs de suite (`fail "… échoue …"`) qui ne sont suivis d'aucune citation du journal. */
export function echecsSansCitation(texte: string): string[] {
	const lignes = texte.split('\n')
	const sans: string[] = []
	lignes.forEach((ligne, i) => {
		if (!/^\s*fail\s+"npm run (e2e|test):[a-z]+ (échoue|reste rouge)/.test(ligne)) return
		const suivantes = lignes.slice(i + 1, i + 4).join('\n')
		if (!/citer_suite\b|sed 's\/\^\/ {8}\/'/.test(suivantes)) sans.push(ligne.trim())
	})
	return sans
}

describe('l’analyse des verdicts de suite de verify-harness.sh (INC-391)', () => {
	it('nomme un vert attendu dont la sortie est jetée, et admet un rouge attendu ou un `|| true`', () => {
		expect(verdictsSansSortie('if npm run --silent e2e:api >/dev/null 2>&1; then\n\tok "vert"\n')).toHaveLength(1)
		expect(verdictsSansSortie('if npm run --silent e2e:api >/dev/null 2>&1; then\n\tfail "une dégradation n\'a rien rougi"\n')).toEqual([])
		expect(verdictsSansSortie('npm run --silent e2e:api >/dev/null 2>&1 || true\n')).toEqual([])
		expect(verdictsSansSortie('if npm run --silent e2e:api >"$TRAVAIL/a.log" 2>&1; then\n\tok "vert"\n')).toEqual([])
	})
	it('nomme un échec de suite que rien ne cite', () => {
		expect(echecsSansCitation('\tfail "npm run e2e:api reste rouge après restauration"\nfi\n')).toHaveLength(1)
		expect(echecsSansCitation('\tfail "npm run e2e:api reste rouge après restauration"\n\tciter_suite "$J" 12\n')).toEqual([])
	})
})

describe('scripts/verify-harness.sh (INC-391, décision 1092)', () => {
	const texte = readFileSync(join(__dirname, '../../../scripts/verify-harness.sh'), 'utf8')
	it('ne jette la sortie d’aucune suite dont un vert est attendu (les rouges attendus de la §9 sont exclus)', () => {
		expect(verdictsSansSortie(texte)).toEqual([])
	})
	it('cite le journal de chaque suite qui échoue, y compris après restauration', () => {
		expect(echecsSansCitation(texte)).toEqual([])
		expect(texte).toMatch(/citer_suite\(\)/)
	})
})
