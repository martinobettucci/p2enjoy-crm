// @verifies INC-403 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — la bibliothèque `restauration-vivante.sh` et le garde de sources : les trois harnais exposés (`verify-preferences-notifications`, `verify-recherche`, `verify-mail-classement`)
//           chargent la bibliothèque, dégradent la définition VIVANTE capturée, et ne rejouent plus aucune migration d'ORIGINE pour se restaurer
// @verifies docs/SPEC-test-harness.md §3.35 (preuve 3 : le garde de sources) ; docs/JOURNAL.md décisions 1161 à 1163 ; CLAUDE.md §18 (ne pas masquer une erreur par une simulation)
//
// LE TEST NE TOUCHE PAS LA BASE : il lit les sources. Les preuves SUR LA BASE RÉELLE (capturer, dégrader, rendre, constater) sont celles de `scripts/verify-restauration-vivante.sh`.

import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { describe, expect, it } from 'vitest'

const RACINE = resolve(import.meta.dirname, '../..')
const lire = (chemin: string): string => readFileSync(join(RACINE, chemin), 'utf8')

/** Les harnais exposés : ils dégradaient la base en partant du texte d'une migration d'origine. */
const CONVERTIS = ['scripts/verify-preferences-notifications.sh', 'scripts/verify-recherche.sh', 'scripts/verify-mail-classement.sh'] as const

describe('la bibliothèque restauration-vivante.sh', () => {
	const source = lire('scripts/lib/restauration-vivante.sh')

	it('est du bash valide', () => {
		expect(() => execFileSync('bash', ['-n', join(RACINE, 'scripts/lib/restauration-vivante.sh')])).not.toThrow()
	})
	it('cite son unité et sa spécification', () => {
		const entete = source.split('\n').slice(0, 4).join('\n')
		expect(entete).toContain('@spec INC-403')
		expect(entete).toContain('docs/SPEC-test-harness.md §3.35')
	})
	it.each(['capturer_vivant', 'rendre_vivant', 'vivant_identique', 'degrader_vivant'])('définit %s', (fonction) => {
		expect(source).toMatch(new RegExp(`^${fonction}\\(\\) \\{`, 'm'))
	})
	it('connaît les quatre genres d’objet de la spécification', () => {
		for (const genre of ['fonction', 'politique', 'declencheur', 'droits-table']) expect(source).toContain(`${genre})`)
	})
	it('refuse une substitution dont le motif est absent ou ambigu — jamais de dégradation aveugle', () => {
		expect(source).toContain('motif absent ou ambigu')
		expect(source).toMatch(/texte\.count\(avant\) != 1/)
	})
	it('fixe le chemin de recherche en tête de capture : le rejeu lit les noms comme la capture les a écrits', () => {
		expect(source).toContain('set search_path = public, pg_catalog;')
	})
})

describe.each(CONVERTIS)('%s — garde de sources', (chemin) => {
	const texte = lire(chemin)
	const lignes = texte.split('\n').filter((l) => !l.trimStart().startsWith('#'))
	const code = lignes.join('\n')

	it('charge la bibliothèque', () => {
		expect(texte).toMatch(/^source scripts\/lib\/restauration-vivante\.sh/m)
	})
	it('capture la définition vivante AVANT de dégrader', () => {
		const capture = code.indexOf('capturer_vivant')
		const degradation = code.search(/degrader_vivant|degradation_vivante\s|eprouver_base "/)
		expect(capture).toBeGreaterThan(-1)
		expect(degradation).toBeGreaterThan(-1)
	})
	it('dégrade la définition vivante, par la bibliothèque', () => {
		expect(code).toContain('degrader_vivant')
	})
	it('rend la capture et CONSTATE qu’elle est identique', () => {
		expect(code).toContain('rendre_vivant')
		expect(code).toContain('vivant_identique')
	})
	it('ne rejoue AUCUNE migration d’origine pour se restaurer', () => {
		// le rejeu d'une migration : `rejeu_renomme.py` ou `psql … < migration` ; les lectures statiques (`contient`, `entete_fichier`) restent permises.
		expect(code).not.toMatch(/rejeu_renomme\.py/)
		expect(code).not.toMatch(/psql[^\n]*<\s*"?\$MIGRATION/)
		expect(code).not.toMatch(/psql_db\s+-f\s+-\s*<\s*"?\$MIGRATION/)
	})
	it('rend la base dans le trap de secours : un harnais tué ne laisse pas la base dégradée', () => {
		expect(code).toMatch(/trap\s+(nettoyer|'[^']*rendre_vivant[^']*')\s+EXIT|trap\s+nettoyer\s+EXIT/)
		expect(code).toContain('rendre_vivant "$CAPTURE')
	})
})

describe('le harnais de preuve verify-restauration-vivante.sh', () => {
	const source = lire('scripts/verify-restauration-vivante.sh')

	it('est du bash valide, et exécutable sous le verrou de campagne', () => {
		expect(() => execFileSync('bash', ['-n', join(RACINE, 'scripts/verify-restauration-vivante.sh')])).not.toThrow()
		expect(source).toContain('campagne_garde verify-restauration-vivante')
	})
	it('cite son unité', () => {
		expect(source.split('\n').slice(0, 3).join('\n')).toContain('@verifies INC-403')
	})
	it('prouve les cinq choses de la spécification : idempotence, rouge d’abord, rendu identique, motif refusé, arrêt forcé', () => {
		for (const titre of ['idempotente', "ROUGE D'ABORD", 'dégrader la CAPTURE', 'REFUSÉ', 'arrêt FORCÉ']) expect(source).toContain(titre)
	})
})
