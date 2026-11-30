// @verifies INC-125 (docs/INCONSISTENCY_REPORT.md) — `verify-harness.sh` ne joue pas ses suites sur une base qu'il sait cassée : il a joué 8 583 s sur une base seedée à moitié,
//           sous le témoin « RECONSTRUCTION INACHEVÉE », et rendu six anomalies qui n'étaient pas les siennes
// @verifies docs/SPEC-test-harness.md §3.26 (a) ; docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs » ; docs/JOURNAL.md décision 1078 (CLAUDE.md §18 : le test échoue avant la correction)
//
// Contrôle de sources : le harnais interroge le témoin de reconstruction (`base_connue`, qui appelle `scripts/lib/campagne.sh temoin`) AVANT toute autre instruction qui travaille — la chaîne Node,
// le seed, les suites — et à l'entrée de chacune de ses suites longues (`npm run test:sql`, `e2e:api`, `e2e:ui`, `e2e:mail`) et de ses dégradations. La preuve d'exécution du refus
// (code 76, en moins d'une seconde, sans rien jouer) est dans `scripts/verify-campagne.sh` section 10 ; celle d'un harnais vert, le rejeu de clôture d'INC-125.

import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

const SUITES = /^echo "(\d+(?: bis)?)\. npm run (test:sql|e2e:api|e2e:ui|e2e:mail)\b/
const DEGRADATIONS = /^echo "9\. Non-complaisance/

function lignesActives(texte: string): { numero: number; ligne: string }[] {
	return texte.split('\n').map((ligne, i) => ({ numero: i + 1, ligne })).filter(({ ligne }) => !ligne.trimStart().startsWith('#'))
}

/** Vrai si le harnais interroge le témoin avant sa première instruction qui travaille. */
export function gardeAvantTout(texte: string): boolean {
	const actives = lignesActives(texte)
	const garde = actives.find(({ ligne }) => /^base_connue\s+"/.test(ligne))
	const travail = actives.find(({ ligne }) => /^(source scripts\/lib\/node\.sh|node_toolchain_prepare|docker |npm run )/.test(ligne))
	return garde !== undefined && travail !== undefined && garde.numero < travail.numero
}

/** Les suites et dégradations (par leur titre) dont les deux lignes précédentes n'interrogent pas le témoin. */
export function suitesSansGarde(texte: string): string[] {
	const brut = texte.split('\n')
	const sans: string[] = []
	brut.forEach((ligne, i) => {
		const suite = SUITES.exec(ligne)
		if (!suite && !DEGRADATIONS.test(ligne)) return
		const precedentes = [brut[i - 1], brut[i - 2]].filter((l): l is string => l !== undefined)
		if (!precedentes.some((l) => /^base_connue\s+"/.test(l))) sans.push(suite ? (suite[1] as string) : '9')
	})
	return sans
}

describe('l’analyse du harnais long (INC-125)', () => {
	it('admet une garde placée avant tout travail, et nomme son absence', () => {
		expect(gardeAvantTout('cd x\nbase_connue "avant"\nsource scripts/lib/node.sh\n')).toBe(true)
		expect(gardeAvantTout('cd x\nsource scripts/lib/node.sh\nbase_connue "avant"\n')).toBe(false)
		expect(gardeAvantTout('cd x\nsource scripts/lib/node.sh\n')).toBe(false)
	})
	it('nomme chaque suite qui n’interroge pas le témoin à son entrée', () => {
		const sans = 'echo\necho "2. npm run test:sql — suites pgTAP"\necho\nbase_connue "3"\necho "3. npm run e2e:api — contrats"\n'
		expect(suitesSansGarde(sans)).toEqual(['2'])
		expect(suitesSansGarde('echo\nbase_connue "5 bis"\necho "5 bis. npm run e2e:mail — protocoles"\n')).toEqual([])
		expect(suitesSansGarde('base_connue "9"\necho "9. Non-complaisance : six dégradations"\n')).toEqual([])
	})
})

describe('scripts/verify-harness.sh (INC-125, décision 1078)', () => {
	const texte = readFileSync(join(__dirname, '../../../scripts/verify-harness.sh'), 'utf8')
	it('interroge le témoin de reconstruction avant tout travail', () => {
		expect(gardeAvantTout(texte)).toBe(true)
	})
	it('l’interroge à l’entrée de chacune de ses suites longues et de ses dégradations', () => {
		expect(suitesSansGarde(texte)).toEqual([])
		expect(texte).toMatch(/campagne\.sh temoin /)
	})
})
