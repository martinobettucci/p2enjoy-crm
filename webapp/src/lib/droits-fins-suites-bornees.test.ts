// @verifies INC-387 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — la section 9 de `verify-droits-fins.sh` ne rejoue PAS `e2e:api` et `e2e:ui` entiers par défaut (≈ 1 h 30 sous le verrou,
//           relevé par la session de livraison le 2026-11-30) : elle joue les specs de SON unité, `--suites-completes` rétablit les suites entières ; et la sortie d'une suite en échec est GARDÉE et citée
// @verifies docs/SPEC-test-harness.md §3.27 (b) ; docs/INCONSISTENCY_REPORT.md INC-368, INC-373, INC-376 (le même motif) ; docs/JOURNAL.md décision 1081 (CLAUDE.md §18 : le test échoue avant la correction)
//
// Contrôle de sources, sur le motif d'`INC-376` (`verify-tracks.sh`) : la section « Suites, tests unitaires et build » n'emploie `npm run e2e:api` / `npm run e2e:ui` que sous `--suites-completes`, joue
// sinon `npx playwright test … <specs de l'unité>`, et ne jette jamais la sortie d'une suite (`>/dev/null 2>&1`) : un « ECHEC npm run e2e:api » sans cause obligeait à rejouer 1 h 30 pour la lire.

import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

export function section9(texte: string): string[] {
	const lignes = texte.split('\n')
	const debut = lignes.findIndex((l) => /^titre "9\. Suites/.test(l))
	const fin = lignes.findIndex((l, i) => i > debut && /^titre "Résultat"/.test(l))
	return debut < 0 || fin < 0 ? [] : lignes.slice(debut, fin).filter((l) => !l.trimStart().startsWith('#'))
}

/** Les `npm run e2e:api|ui` de la section qui ne sont pas sous la condition `--suites-completes`. */
export function suitesEntieresSansCondition(section: string[]): string[] {
	const sans: string[] = []
	let sousCondition = false
	for (const ligne of section) {
		if (/"\$SUITES_COMPLETES" = true/.test(ligne)) sousCondition = true
		else if (/^\s*(else|fi)\b/.test(ligne)) sousCondition = false
		if (/npm run e2e:(api|ui)\b/.test(ligne) && !sousCondition) sans.push(ligne.trim())
	}
	return sans
}

/** Les suites dont la sortie est jetée. */
export function sortiesJetees(section: string[]): string[] {
	return section.filter((l) => /(npm run|npx playwright test)/.test(l) && />\/dev\/null 2>&1/.test(l)).map((l) => l.trim())
}

describe('l’analyse de la section « Suites » de verify-droits-fins.sh (INC-387)', () => {
	it('nomme une suite entière jouée sans la condition --suites-completes', () => {
		const section = ['titre "9. Suites, tests unitaires et build"', '\tnpm run e2e:api >/dev/null 2>&1 && ok "x" || fail "x"']
		expect(suitesEntieresSansCondition(section)).toHaveLength(1)
	})
	it('admet la suite entière SOUS la condition, et les specs de l’unité', () => {
		const section = [
			'\tif [ "$SUITES_COMPLETES" = true ]; then',
			'\t\tnpm run e2e:api >"$journal" 2>&1 && ok "x"',
			'\telse',
			'\t\tnpx playwright test --project=api "${SPECS_API_UNITE[@]}" >"$journal" 2>&1 && ok "y"',
			'\tfi',
		]
		expect(suitesEntieresSansCondition(section)).toEqual([])
		expect(sortiesJetees(section)).toEqual([])
	})
	it('nomme une sortie de suite jetée', () => {
		expect(sortiesJetees(['\tnpx playwright test x >/dev/null 2>&1 && ok "z"'])).toHaveLength(1)
	})
})

describe('scripts/verify-droits-fins.sh (INC-387, décision 1081)', () => {
	const texte = readFileSync(join(__dirname, '../../../scripts/verify-droits-fins.sh'), 'utf8')
	const section = section9(texte)
	it('trouve la section « Suites »', () => {
		expect(section.length).toBeGreaterThan(3)
	})
	it('ne rejoue e2e:api et e2e:ui entiers que sous --suites-completes', () => {
		expect(suitesEntieresSansCondition(section)).toEqual([])
		expect(texte).toMatch(/--suites-completes\)\s*SUITES_COMPLETES=true/)
		expect(section.join('\n')).toMatch(/SPECS_API_UNITE/)
		expect(section.join('\n')).toMatch(/SPECS_UI_UNITE/)
	})
	it('ne jette la sortie d’aucune suite', () => {
		expect(sortiesJetees(section)).toEqual([])
	})
})
