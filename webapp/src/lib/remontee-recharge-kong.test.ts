// @verifies INC-298 (b) (docs/INCONSISTENCY_REPORT.md) — la remontée d'une reconstruction RECHARGE Kong avant de joindre l'API : sur une adresse d'amont changée, chacun de ses seize workers garde l'ancienne
//           (seize sur seize en échec sans geste, aucun après `kong reload`, l'A/B du 2026-11-30)
// @verifies docs/SPEC-test-harness.md §3.25 (étape 5 : résultat de l'A/B ; règle de décision) ; docs/JOURNAL.md décisions 1101 et suivante (CLAUDE.md §18 : le test échoue avant la correction)
//
// Contrôle de sources : dans la reconstruction, le rechargement de Kong (`reconstruction_recharger_kong`) suit la remontée de la pile ENTIÈRE (`compose up … --no-recreate`) et PRÉCÈDE la sonde d'INC-366
// (`reconstruction_attendre_api`) et le seed. La preuve d'exécution — une permutation forcée de l'adresse de `storage`, seize workers en échec sans rechargement, aucun avec —
// est `scripts/verify-reconstruction.sh` (section 5, `--kong-seul`).

import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

type Etape = 'remontee' | 'rechargement' | 'sonde'

/** Les trois gestes de la remontée, dans l'ordre où le script les écrit (lignes de code seulement, commentaires exclus). */
export function etapesDeLaRemontee(texte: string): Etape[] {
	const etapes: Etape[] = []
	for (const ligne of texte.split('\n')) {
		if (ligne.trimStart().startsWith('#')) continue
		if (/\(\)\s*\{/.test(ligne)) continue // une définition de fonction n'est pas un geste
		if (/\bcompose up\b[^|]*--no-recreate\b/.test(ligne) && !/\bcompose up\b.*\bdb storage\b/.test(ligne)) etapes.push('remontee')
		else if (/^\s*reconstruction_recharger_kong\b/.test(ligne)) etapes.push('rechargement')
		else if (/^\s*reconstruction_attendre_api\b/.test(ligne)) etapes.push('sonde')
	}
	return etapes
}

/** Vrai si la séquence est exactement : remontée, rechargement de Kong, puis sonde. */
export function rechargeAvantLaSonde(texte: string): boolean {
	return etapesDeLaRemontee(texte).join(',') === 'remontee,rechargement,sonde'
}

describe('l’analyse de la remontée d’une reconstruction (INC-298 b)', () => {
	it('admet le rechargement de Kong entre la remontée et la sonde', () => {
		const bon = 'compose up -d --wait --no-recreate >"$J" 2>&1 \\\n\t|| exit 1\nreconstruction_recharger_kong >>"$J" 2>&1 \\\n\t|| exit 1\nreconstruction_attendre_api "$u" "$k" 90 >>"$J"\n'
		expect(rechargeAvantLaSonde(bon)).toBe(true)
	})
	it('nomme l’absence du rechargement, et son mauvais ordre', () => {
		expect(rechargeAvantLaSonde('compose up -d --wait --no-recreate >"$J"\nreconstruction_attendre_api "$u" "$k" 90\n')).toBe(false)
		expect(rechargeAvantLaSonde('compose up -d --wait --no-recreate >"$J"\nreconstruction_attendre_api "$u" "$k" 90\nreconstruction_recharger_kong\n')).toBe(false)
		expect(rechargeAvantLaSonde('reconstruction_recharger_kong\ncompose up -d --wait --no-recreate >"$J"\nreconstruction_attendre_api "$u" "$k" 90\n')).toBe(false)
	})
	it('ne prend pas un commentaire ni la remontée partielle de `--migrations` pour un geste', () => {
		expect(etapesDeLaRemontee('# reconstruction_recharger_kong\ncompose up -d --wait db storage >/dev/null 2>&1\n')).toEqual([])
	})
})

describe('scripts/lib/reconstruction.sh (INC-298 b, décision 1101)', () => {
	const texte = readFileSync(join(__dirname, '../../../scripts/lib/reconstruction.sh'), 'utf8')
	it('recharge Kong après la remontée et avant la sonde d’INC-366', () => {
		expect(etapesDeLaRemontee(texte)).toEqual(['remontee', 'rechargement', 'sonde'])
	})
	it('définit le rechargement par `kong reload` dans le conteneur Kong de la pile', () => {
		expect(texte).toMatch(/reconstruction_recharger_kong\(\) \{\s*\n\s*docker exec "\$\(conteneur kong\)" kong reload\s*\n\}/)
	})
})
