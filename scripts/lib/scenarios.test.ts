// @verifies INC-400 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — tranche A4 : `scenarios_juger` compte les scénarios IGNORÉS ATTENDUS, par leur nom — « e2e:api vert mais 1449 scénarios au lieu de 1450 » ne rougit plus pour P3 de
//           `pastilles-evaluation.spec.ts`, ignoré par construction, et tout AUTRE ignoré reste un échec
// @verifies docs/SPEC-test-harness.md §3.34 (tranche A4) ; docs/JOURNAL.md décision 1163+ ; docs/SPEC-ia.md §8 (un scénario ignoré n'est pas vert) ; CLAUDE.md §18 (ne pas masquer une erreur par une valeur par défaut trompeuse)

import { spawnSync } from 'node:child_process'
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { afterEach, describe, expect, it } from 'vitest'

const RACINE = resolve(import.meta.dirname, '../..')
const crees: string[] = []
afterEach(() => {
	for (const dossier of crees.splice(0)) rmSync(dossier, { recursive: true, force: true })
})

/** Le motif des ignorés ATTENDUS de `verify-harness.sh` pour le projet `api`. */
const ATTENDU_API = 'pastilles-evaluation\\.spec\\.ts:[0-9]+:[0-9]+ › P3 — contre le vrai modèle'
const LIGNE_P3 = '  -  1450 [api] › e2e/api/pastilles-evaluation.spec.ts:106:1 › P3 — contre le vrai modèle, quand il est joignable : la passe aboutit et ne rend que des comptes'
const LIGNE_AUTRE = '  -  812 [api] › e2e/api/ia-reel.spec.ts:20:1 › contrôle facultatif contre le serveur réel'

function juger(journal: string, enumeres: number, motif: string): { code: number; sortie: string } {
	const dossier = mkdtempSync(join(tmpdir(), 'scenarios-'))
	crees.push(dossier)
	const chemin = join(dossier, 'api.log')
	writeFileSync(chemin, journal)
	const r = spawnSync('bash', ['-c', 'source scripts/lib/scenarios.sh && scenarios_juger "$1" "$2" "$3"', '_', chemin, String(enumeres), motif], { cwd: RACINE, encoding: 'utf8' })
	return { code: r.status ?? -1, sortie: `${r.stdout}${r.stderr}` }
}

/** Un journal du reporter `list` : les ignorés nommés, puis le résumé. */
function journal(passes: number, lignesIgnores: string[]): string {
	const resume = [lignesIgnores.length > 0 ? `  ${lignesIgnores.length} skipped` : '', `  ${passes} passed (21.3m)`].filter(Boolean).join('\n')
	return ['  ✓  1 [api] › e2e/api/x.spec.ts:10:1 › un scénario vert (12ms)', ...lignesIgnores, '', resume, ''].join('\n')
}

describe('scenarios_juger — passés + ignorés ATTENDUS = énumérés', () => {
	it('1449 passés + P3 ignoré, 1450 énumérés : VERT — le cas du relevé de la session de livraison', () => {
		const r = juger(journal(1449, [LIGNE_P3]), 1450, ATTENDU_API)
		expect(r.code, r.sortie).toBe(0)
		expect(r.sortie).toContain('1449')
		expect(r.sortie).toContain('1')
	})
	it('1450 passés, aucun ignoré (le serveur réel est joignable) : VERT', () => {
		const r = juger(journal(1450, []), 1450, ATTENDU_API)
		expect(r.code, r.sortie).toBe(0)
	})
	it('1449 passés + un AUTRE ignoré : ROUGE — un ignoré hors liste n’est pas vert', () => {
		const r = juger(journal(1449, [LIGNE_AUTRE]), 1450, ATTENDU_API)
		expect(r.code).not.toBe(0)
		expect(r.sortie).toContain('ia-reel.spec.ts')
	})
	it('1448 passés + P3 ignoré, 1450 énumérés : ROUGE — un vrai scénario manque', () => {
		const r = juger(journal(1448, [LIGNE_P3]), 1450, ATTENDU_API)
		expect(r.code).not.toBe(0)
	})
	it('un résumé « 2 skipped » avec UNE seule ligne nommée : ROUGE — le journal est incohérent, rien n’est jugé à l’aveugle', () => {
		const brut = ['  ✓  1 [api] › e2e/api/x.spec.ts:10:1 › vert', LIGNE_P3, '', '  2 skipped', '  1448 passed (20m)', ''].join('\n')
		const r = juger(brut, 1450, ATTENDU_API)
		expect(r.code).not.toBe(0)
	})
	it('aucun ignoré attendu (projets ui et mail) : un ignoré, même P3, est ROUGE', () => {
		const r = juger(journal(1449, [LIGNE_P3]), 1450, '')
		expect(r.code).not.toBe(0)
	})
	it('un journal sans résumé « passed » : ROUGE, jamais un zéro par défaut qui égalerait zéro énuméré', () => {
		const r = juger('  ✓  1 [api] › e2e/api/x.spec.ts:10:1 › vert\n', 0, '')
		expect(r.code).not.toBe(0)
	})
})

describe('le journal RÉEL du reporter list, relevé sous verrou court le 2026-12-10', () => {
	// `npx playwright test --project=api e2e/api/pastilles-evaluation.spec.ts -g "P3"` — la ligne d'un ignoré et le résumé, tels que Playwright les écrit.
	const REEL = [
		'Running 1 test using 1 worker',
		'',
		'  -  1 [api] › e2e/api/pastilles-evaluation.spec.ts:106:1 › P3 — contre le vrai modèle, quand il est joignable : la passe aboutit et ne rend que des comptes',
		'',
		'  1 skipped',
		'',
	].join('\n')
	it('la ligne de P3 est reconnue comme l’ignoré ATTENDU, et le compte est juste (0 passé + 1 ignoré attendu = 1 énuméré)', () => {
		// Le journal réel n'a pas de résumé « passed » (aucun scénario n'a passé) : ajouté ici comme le reporter l'écrit quand d'autres passent.
		const r = juger(`${REEL}  0 passed (1s)\n`, 1, ATTENDU_API)
		expect(r.code, r.sortie).toBe(0)
	})
	it('le même journal, sans P3 dans la liste attendue : ROUGE', () => {
		const r = juger(`${REEL}  0 passed (1s)\n`, 1, '')
		expect(r.code).not.toBe(0)
	})
})

describe('verify-harness.sh juge les trois projets par scenarios_juger', () => {
	const source = spawnSync('cat', ['scripts/verify-harness.sh'], { cwd: RACINE, encoding: 'utf8' }).stdout
	it('charge la bibliothèque', () => {
		expect(source).toMatch(/^source scripts\/lib\/scenarios\.sh/m)
	})
	it.each(['api', 'ui', 'mail'])('le projet %s est jugé par scenarios_juger', (projet) => {
		expect(source).toMatch(new RegExp(`scenarios_juger "\\$TRAVAIL/${projet}\\.log" "\\$SCENARIOS_${projet.toUpperCase()}"`))
	})
	it('la liste des ignorés attendus de l’API est NOMMÉE (le fichier et le titre)', () => {
		expect(source).toContain('pastilles-evaluation\\.spec\\.ts')
		expect(source).toContain('P3 — contre le vrai modèle')
	})
})
