// @verifies INC-371 (docs/BACKLOG.md « Correctif — INC-371 ») — un jeton interne gardé par un harnais n'est jamais réemployé après une opération longue sans être redemandé :
//           le jeton interne d'un script vaut 300 s au plus (scripts/lib/sso.sh, CRM-092) et INC-370 a rendu 401 « JWT expired » au lieu de 403
// @verifies INC-339 (3) (docs/BACKLOG.md « Lot G ») — l'appel d'une FONCTION qui reconstruit sans redemander ses jetons est une opération longue (`verify-copie-workflow.sh`, 401 « JWT expired »)
// @verifies docs/SPEC-test-harness.md §3.18, §3.20 (d) ; docs/INCONSISTENCY_REPORT.md INC-370, INC-371, INC-339
//
// Le contrôle lit les sources, il ne mesure aucune durée : une opération longue (reconstruction de la base, build, suites e2e, `test:sql`) entre l'obtention d'un jeton et un emploi
// ultérieur exige une nouvelle affectation de la variable entre les deux. Un appel de fonction qui reconstruit PUIS redemande ses jetons (`rejouer_14`) est admis : c'est la définition
// de la fonction qui porte l'opération et la nouvelle affectation.

import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

const AFFECTATION = /^\s*([A-Za-z_][A-Za-z_0-9]*)=\$\((?:jeton_de|sso_jeton_interne)\b/
const OPERATION_LONGUE =
	/reconstruire_base_dev|npm run (?:build|e2e|test:sql)|playwright test|docker (?:compose )?(?:build|up)\b|supabase db reset/
const DEFINITION = /^([A-Za-z_][A-Za-z_0-9]*)\(\)\s*\{/

export interface Defaut {
	variable: string
	ligneEmploi: number
	ligneOperation: number
}

/** Les fonctions dont le corps reconstruit (opération longue) SANS redemander ensuite ses jetons : leur appel est une opération longue (INC-339 point 3). */
export function fonctionsQuiReconstruisent(lignes: string[]): Set<string> {
	const noms = new Set<string>()
	for (let i = 0; i < lignes.length; i++) {
		const m = DEFINITION.exec(lignes[i] as string)
		if (m === null) continue
		let fin = i
		if (!/\}\s*$/.test(lignes[i] as string)) {
			fin = i + 1
			while (fin < lignes.length && !/^\}/.test(lignes[fin] as string)) fin++
		}
		const corps = lignes.slice(i, fin + 1).map((l, k) => (k === 0 ? l.replace(DEFINITION, '') : l))
		let derniere = -1
		corps.forEach((l, k) => {
			if (!l.trimStart().startsWith('#') && OPERATION_LONGUE.test(l)) derniere = k
		})
		if (derniere === -1) continue
		const redemande = corps.some((l, k) => k > derniere && AFFECTATION.test(l))
		if (!redemande) noms.add(m[1] as string)
	}
	return noms
}

/** Les jetons réemployés après une opération longue sans nouvelle affectation entre les deux. */
export function jetonsReemployesApresOperationLongue(texte: string): Defaut[] {
	const lignes = texte.split('\n')
	const affectations = new Map<string, number[]>()
	lignes.forEach((ligne, i) => {
		const m = AFFECTATION.exec(ligne)
		if (m !== null) affectations.set(m[1] as string, [...(affectations.get(m[1] as string) ?? []), i + 1])
	})
	const operations: number[] = []
	const qui = fonctionsQuiReconstruisent(lignes)
	lignes.forEach((ligne, i) => {
		if (ligne.trimStart().startsWith('#')) return
		if (OPERATION_LONGUE.test(ligne)) {
			operations.push(i + 1)
			return
		}
		if (DEFINITION.test(ligne)) return
		for (const nom of qui) {
			if (new RegExp(`(?:^|[\\s;&|(!])${nom}(?=$|[\\s;&|)])`).test(ligne)) {
				operations.push(i + 1)
				return
			}
		}
	})
	const defauts: Defaut[] = []
	for (const [variable, lieux] of affectations) {
		const premiere = Math.min(...lieux)
		const emploi = new RegExp(`\\$\\{?${variable}\\b`)
		lignes.forEach((ligne, i) => {
			const numero = i + 1
			if (numero <= premiere || ligne.trimStart().startsWith('#') || lieux.includes(numero) || !emploi.test(ligne)) return
			const derniereOperation = Math.max(0, ...operations.filter((o) => o > premiere && o < numero))
			if (derniereOperation === 0) return
			const redemande = lieux.some((a) => a > derniereOperation && a < numero)
			if (!redemande) defauts.push({ variable, ligneEmploi: numero, ligneOperation: derniereOperation })
		})
	}
	return defauts
}

function harnais(): string[] {
	return readdirSync('scripts')
		.filter((nom) => /^verify-.*\.sh$/.test(nom))
		.map((nom) => join('scripts', nom))
		.filter((chemin) => readFileSync(chemin, 'utf8').includes('sso_jeton_interne'))
}

describe('l’analyse des jetons gardés (INC-371)', () => {
	it('refuse un jeton réemployé après une reconstruction sans être redemandé', () => {
		const texte = ['T_ADMIN=$(jeton_de "$MAIL")', 'reconstruire_base_dev', 'curl -H "Authorization: Bearer $T_ADMIN"'].join('\n')
		expect(jetonsReemployesApresOperationLongue(texte)).toEqual([{ variable: 'T_ADMIN', ligneEmploi: 3, ligneOperation: 2 }])
	})

	it('admet un jeton redemandé entre l’opération et l’emploi', () => {
		const texte = ['T_ADMIN=$(jeton_de "$MAIL")', 'reconstruire_base_dev', 'T_ADMIN=$(jeton_de "$MAIL")', 'curl "$T_ADMIN"'].join('\n')
		expect(jetonsReemployesApresOperationLongue(texte)).toEqual([])
	})

	it('admet un jeton employé avant l’opération longue, et ignore les commentaires', () => {
		const texte = ['T_ADMIN=$(jeton_de "$MAIL")', 'curl "$T_ADMIN"', '# reconstruire_base_dev', 'npm run build', '# $T_ADMIN'].join('\n')
		expect(jetonsReemployesApresOperationLongue(texte)).toEqual([])
	})

	it('admet la fonction qui reconstruit puis redemande, appelée ensuite', () => {
		const texte = [
			'T_ADMIN=$(jeton_de "$MAIL")',
			'rejouer() {',
			'\treconstruire_base_dev',
			'\tT_ADMIN=$(jeton_de "$MAIL")',
			'}',
			'rejouer',
			'curl "$T_ADMIN"',
		].join('\n')
		expect(jetonsReemployesApresOperationLongue(texte)).toEqual([])
	})
})

describe('l’analyse suit les fonctions qui reconstruisent (INC-339 (3))', () => {
	const sans_refresh = [
		'restaurer() {',
		'\treconstruire_base_dev',
		'}',
		'T_BIZDEV=$(jeton_de "$MAIL")',
		'restaurer || true',
		'curl "$T_BIZDEV"',
	].join('\n')

	it('refuse un jeton réemployé après l’appel d’une fonction définie AVANT lui, qui reconstruit', () => {
		expect(jetonsReemployesApresOperationLongue(sans_refresh)).toEqual([{ variable: 'T_BIZDEV', ligneEmploi: 6, ligneOperation: 5 }])
	})

	it('admet la même fonction quand elle redemande ses jetons après la reconstruction', () => {
		const avec = sans_refresh.replace("\treconstruire_base_dev", '\treconstruire_base_dev\n\tT_BIZDEV=$(jeton_de "$MAIL")')
		expect(jetonsReemployesApresOperationLongue(avec)).toEqual([])
	})

	it('une fonction à une ligne qui reconstruit compte aussi', () => {
		const une_ligne = ['r() { reconstruire_base_dev; }', 'T_A=$(jeton_de "$M")', 'r', 'echo "$T_A"'].join('\n')
		expect(jetonsReemployesApresOperationLongue(une_ligne)).toEqual([{ variable: 'T_A', ligneEmploi: 4, ligneOperation: 3 }])
	})

	it('le mot d’une fonction dans un commentaire ou dans un autre mot n’est pas un appel', () => {
		const faux = ['restaurer() {', '\treconstruire_base_dev', '}', 'T_A=$(jeton_de "$M")', '# restaurer plus tard', 'echo restaurer_autre "$T_A"'].join('\n')
		expect(jetonsReemployesApresOperationLongue(faux)).toEqual([])
	})
})

describe('aucun harnais ne réemploie un jeton interne après une opération longue (INC-371)', () => {
	it('il y a des harnais à lire', () => {
		expect(harnais().length).toBeGreaterThanOrEqual(19)
	})
	for (const chemin of harnais()) {
		it(`${chemin} redemande ses jetons après toute opération longue`, () => {
			expect(jetonsReemployesApresOperationLongue(readFileSync(chemin, 'utf8')), `${chemin} : jeton de 300 s réemployé`).toEqual([])
		})
	}
})
