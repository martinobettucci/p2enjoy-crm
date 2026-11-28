// @verifies INC-298 (docs/INCONSISTENCY_REPORT.md) — la sortie d'un seed rejoué par un harnais n'est pas jetée : un seed intermittent a échoué dans `verify-copie-workflow.sh`
//           sans que sa cause se lise (`>/dev/null 2>&1 || fail "le seed a échoué"`), huit harnais écrivant la même forme
// @verifies docs/SPEC-test-harness.md §3.20 (f) ; docs/BACKLOG.md « Lot G »
//
// Un harnais qui rejoue le seed et DÉCLARE son échec garde la sortie dans un fichier et la cite. Le contrôle lit chaque harnais de `scripts/` par lignes logiques
// (un `\` en fin de ligne continue l'instruction) et nomme toute instruction qui jette la sortie du seed ET en tire un échec. Les rejeux « pour restaurer »
// (`>/dev/null 2>&1 || true`) ne déclarent aucun échec et restent admis.

import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

function lignesLogiques(texte: string): { numero: number; ligne: string }[] {
	const sortie: { numero: number; ligne: string }[] = []
	const brutes = texte.split('\n')
	for (let i = 0; i < brutes.length; i++) {
		let ligne = brutes[i] as string
		const debut = i + 1
		while (ligne.endsWith('\\') && i + 1 < brutes.length) ligne = `${ligne.slice(0, -1)} ${(brutes[++i] as string).trim()}`
		sortie.push({ numero: debut, ligne })
	}
	return sortie
}

/** Les instructions qui jettent la sortie du seed et déclarent un échec. */
export function seedsJetesAvecEchec(texte: string): number[] {
	return lignesLogiques(texte)
		.filter(({ ligne }) => !ligne.trimStart().startsWith('#'))
		.filter(({ ligne }) => /apply-seed\.sh\s*>\s*\/dev\/null/.test(ligne) && /\|\|\s*fail\b/.test(ligne))
		.map(({ numero }) => numero)
}

describe('l’analyse des seeds rejoués (INC-298)', () => {
	it('nomme un seed dont la sortie est jetée et dont l’échec est déclaré', () => {
		expect(seedsJetesAvecEchec('a\n./supabase/seed/apply-seed.sh >/dev/null 2>&1 || fail "le seed a échoué"\n')).toEqual([2])
	})
	it('suit une instruction continuée par un antislash', () => {
		expect(seedsJetesAvecEchec('./supabase/seed/apply-seed.sh >/dev/null 2>&1 \\\n\t&& ok "x" \\\n\t|| fail "y"\n')).toEqual([1])
	})
	it('admet le seed dont la sortie est gardée, et le rejeu de restauration qui ne déclare rien', () => {
		expect(seedsJetesAvecEchec('./supabase/seed/apply-seed.sh >"$LOG" 2>&1 || fail "x — $(tail "$LOG")"\n')).toEqual([])
		expect(seedsJetesAvecEchec('supabase/seed/apply-seed.sh >/dev/null 2>&1 || true\n')).toEqual([])
		expect(seedsJetesAvecEchec('# apply-seed.sh >/dev/null 2>&1 || fail "commentaire"\n')).toEqual([])
	})
})

describe('aucun harnais ne jette la sortie d’un seed dont il déclare l’échec (INC-298)', () => {
	const harnais = readdirSync('scripts')
		.filter((nom) => /^verify-.*\.sh$/.test(nom))
		.map((nom) => join('scripts', nom))
		.filter((chemin) => readFileSync(chemin, 'utf8').includes('apply-seed.sh'))
	it('il y a des harnais à lire', () => {
		expect(harnais.length).toBeGreaterThanOrEqual(10)
	})
	for (const chemin of harnais) {
		it(`${chemin} garde et cite la sortie du seed qu’il rejoue`, () => {
			expect(seedsJetesAvecEchec(readFileSync(chemin, 'utf8')), `${chemin} : lignes qui jettent la sortie du seed`).toEqual([])
		})
	}
})
