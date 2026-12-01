// @verifies INC-397 (docs/BACKLOG.md « INC-397 ») — `scripts/verify-mcp.sh` cite CHAQUE test en échec d'un passage d'intégration, garde le journal de
//           chaque passage et en cite le chemin : la campagne du 2026-12-01 a rendu « 15 failed, 109 passed » avec deux noms (`tail -n 3`) et un journal supprimé
// @verifies docs/SPEC-test-harness.md §3.29 (un échec d'intégration du connecteur se cite en entier), §3.28 (a) (`INC-391`, la classe) ; docs/INCONSISTENCY_REPORT.md
//           INC-397 ; docs/JOURNAL.md décision 1115 (CLAUDE.md §18 : le test échoue avant la correction)
//
// Deux familles de preuves. (1) La BIBLIOTHÈQUE `scripts/lib/citer-echecs-pytest.sh`, exécutée pour de bon par `bash` sur des journaux simulés au format de
// `pytest -q` : quinze échecs rendent quinze noms ; cinquante rendent quarante noms et « et 10 autres » ; un journal sans échec nommé le dit ; un journal absent
// le dit. (2) Le contrôle de SOURCES de `verify-mcp.sh` : aucune citation par `tail -n 3` du journal d'intégration, la bibliothèque est employée aux trois échecs
// d'intégration (en direct, à travers Caddy, après restauration), et les deux passages gardent leur journal sous des noms distincts.

import { execFileSync } from 'node:child_process'
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterAll, describe, expect, it } from 'vitest'

const RACINE = join(__dirname, '../../..')
const BIBLIOTHEQUE = join(RACINE, 'scripts/lib/citer-echecs-pytest.sh')
const dossier = mkdtempSync(join(tmpdir(), 'verify-mcp-citation-'))
afterAll(() => rmSync(dossier, { recursive: true, force: true }))

/** Un journal au format de `pytest -q` : des points, le résumé court (`FAILED fichier::test - raison`), le bilan. */
function journalPytest(echecs: string[], reussis: number, avecCouleurs = false): string {
	const rouge = avecCouleurs ? '\u001b[31m' : ''
	const fin = avecCouleurs ? '\u001b[0m' : ''
	const lignes = ['....F.....F.....', '', '=========================== short test summary info ============================']
	for (const nom of echecs) lignes.push(`${rouge}FAILED${fin} ${nom} - AssertionError: assert 0 >= 1`)
	lignes.push(`${echecs.length} failed, ${reussis} passed in 129.11s (0:02:09)`)
	return lignes.join('\n') + '\n'
}

function citer(journal: string, maximum?: number): string {
	const chemin = join(dossier, `journal-${Math.random().toString(36).slice(2)}.log`)
	writeFileSync(chemin, journal)
	const args = maximum === undefined ? `"${chemin}"` : `"${chemin}" ${maximum}`
	return execFileSync('bash', ['-c', `source "${BIBLIOTHEQUE}"; citer_echecs_pytest ${args}`], { encoding: 'utf8' })
}

const noms = (n: number): string[] => Array.from({ length: n }, (_, i) => `tests/test_integration_x${String(i + 1).padStart(2, '0')}.py::test_cas_${i + 1}`)
/** Le i-ème nom d'une liste (l'indice est connu : la liste n'est jamais plus courte). */
const nom = (liste: string[], i: number): string => liste[i] ?? ''

describe('scripts/lib/citer-echecs-pytest.sh (INC-397)', () => {
	it('cite les quinze tests en échec, pas seulement les deux derniers, puis le bilan', () => {
		const sortie = citer(journalPytest(noms(15), 109))
		for (const nom of noms(15)) expect(sortie).toContain(nom)
		expect(sortie).toContain('15 failed, 109 passed')
		expect(sortie).not.toContain('AssertionError')
		expect(sortie).not.toContain('\n')
	})
	it('plafonne à quarante noms et dit le nombre exact des autres', () => {
		const sortie = citer(journalPytest(noms(50), 74))
		expect(sortie).toContain(nom(noms(50), 39))
		expect(sortie).not.toContain(nom(noms(50), 40))
		expect(sortie).toContain('et 10 autres')
		expect(sortie).toContain('50 failed, 74 passed')
	})
	it('retire les couleurs et les doublons', () => {
		const sortie = citer(journalPytest([...noms(3), nom(noms(3), 0)], 5, true))
		expect(sortie).not.toContain('\u001b')
		expect(sortie.split(nom(noms(3), 0)).length - 1).toBe(1)
	})
	it('dit un journal sans échec nommé, avec son bilan, au lieu de se taire', () => {
		const sortie = citer('....\n124 passed in 129.11s (0:02:09)\n')
		expect(sortie).toContain('aucun test nommé dans le journal')
		expect(sortie).toContain('124 passed')
	})
	it('rend le bilan d’un journal sans échec, même tout ignoré (la dernière ligne de pytest, « … in 1.61s »)', () => {
		expect(citer('ssssssssssssssssssss    [100%]\n20 skipped in 1.61s\n')).toContain('20 skipped in 1.61s')
	})
	it('lit un vrai journal de pytest -q rouge (deux échecs sur trois, rendu par pytest lui-même)', () => {
		const reel = [
			'.F.F  [100%]', '=================================== FAILURES ===================================', '___ test_a ___',
			'=========================== short test summary info ============================',
			'FAILED ../tmp/test_x.py::test_a - assert 0', 'FAILED ../tmp/test_x.py::test_c - assert 0', '2 failed, 1 passed in 0.02s',
		].join('\n') + '\n'
		expect(citer(reel)).toBe('../tmp/test_x.py::test_a ../tmp/test_x.py::test_c — 2 failed, 1 passed in 0.02s')
	})
	it('dit un journal absent', () => {
		const sortie = execFileSync('bash', ['-c', `source "${BIBLIOTHEQUE}"; citer_echecs_pytest "${join(dossier, 'absent.log')}"`], { encoding: 'utf8' })
		expect(sortie).toContain('journal absent')
	})
})

describe('scripts/verify-mcp.sh (INC-397, décision 1115)', () => {
	const texte = readFileSync(join(RACINE, 'scripts/verify-mcp.sh'), 'utf8')
	const code = texte.split('\n').filter((ligne) => !ligne.trimStart().startsWith('#'))
	it('ne résume plus un échec d’intégration par les trois dernières lignes de son journal', () => {
		expect(code.filter((ligne) => /integration[^|]*\|[^|]*tail -n 3/.test(ligne) || /FAILED\|passed\|failed.*tail -n 3/.test(ligne))).toEqual([])
	})
	it('emploie la bibliothèque de citation aux trois échecs d’intégration (direct, Caddy, après restauration)', () => {
		expect(texte).toMatch(/source scripts\/lib\/citer-echecs-pytest\.sh/)
		expect(code.filter((ligne) => /citer_echecs_pytest /.test(ligne)).length).toBeGreaterThanOrEqual(3)
	})
	it('garde le journal de chaque passage sous un nom distinct', () => {
		expect(texte).toMatch(/p2enjoy-verify-mcp-integration-direct\.log/)
		expect(texte).toMatch(/p2enjoy-verify-mcp-integration-caddy\.log/)
	})
})
