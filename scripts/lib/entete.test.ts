// @verifies INC-402 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — `entete_fichier` (scripts/lib/entete.sh, décision 704), la fonction partagée qui lit TOUT l'en-tête d'un fichier : un en-tête RÉEL de plus de trois lignes, un shebang, un bloc `/* */`,
//           l'arrêt à la première ligne vide (limite nommée), la coupure du tube (SIGPIPE) sous `pipefail` (décision 1156), une ligne de code qui contient `@spec` plus bas ; et le garde de sources : aucun harnais ne juge plus la traçabilité par `head -N` (docs/SPEC-test-harness.md §3.33 ; docs/JOURNAL.md ; CLAUDE.md §18)

import { execFileSync, spawnSync } from 'node:child_process'
import { mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { afterEach, describe, expect, it } from 'vitest'

const RACINE = resolve(import.meta.dirname, '../..')
const crees: string[] = []

function enTete(chemin: string): string {
	return execFileSync('bash', ['-c', 'source scripts/lib/entete.sh && entete_fichier "$1"', '_', chemin], { cwd: RACINE, encoding: 'utf8' })
}

/** L'idiome que `entete_fichier` remplace : les N premières lignes. */
function tete(chemin: string, n: number): string {
	return readFileSync(chemin, 'utf8').split('\n').slice(0, n).join('\n')
}

function fichier(contenu: string, nom = 'f.txt'): string {
	const dossier = mkdtempSync(join(tmpdir(), 'entete-'))
	crees.push(dossier)
	const chemin = join(dossier, nom)
	writeFileSync(chemin, contenu)
	return chemin
}

afterEach(() => {
	for (const dossier of crees.splice(0)) rmSync(dossier, { recursive: true, force: true })
})

describe('un en-tête RÉEL de plus de trois lignes', () => {
	const reel = join(RACINE, 'mail-sync/src/mail_sync/mime_analyse.py')

	it('`head -3` ne voit pas la traçabilité de CRM-054, que des unités plus récentes ont repoussée', () => {
		expect(tete(reel, 3)).not.toContain('@spec CRM-054')
	})
	it('`entete_fichier` la voit', () => {
		expect(enTete(reel)).toContain('@spec CRM-054')
	})
})

describe('la lecture de l’en-tête', () => {
	it('lit les commentaires `#` d’un script à shebang, et s’arrête à la première ligne de code', () => {
		const sortie = enTete(fichier('#!/usr/bin/env bash\n# @spec CRM-001 — un\n# @spec CRM-002 — deux\n# trois\n# quatre\nset -e\necho "@spec CRM-999"\n'))
		expect(sortie).toContain('@spec CRM-001')
		expect(sortie).toContain('@spec CRM-002')
		expect(sortie).not.toContain('CRM-999')
	})
	it('s’arrête à la PREMIÈRE ligne vide — la limite nommée du §3.33', () => {
		const sortie = enTete(fichier('-- @spec CRM-001\n\n-- @spec CRM-002\nselect 1;\n', 'f.sql'))
		expect(sortie).toContain('CRM-001')
		expect(sortie).not.toContain('CRM-002')
	})
	it('lit les commentaires `//` d’un fichier TypeScript et s’arrête au premier import', () => {
		const sortie = enTete(fichier("// @verifies CRM-010\n// suite\nimport { x } from './x'\n// @verifies CRM-999\n", 'f.ts'))
		expect(sortie).toContain('CRM-010')
		expect(sortie).not.toContain('CRM-999')
	})
	it('lit un bloc `/* … */`', () => {
		const sortie = enTete(fichier('/**\n * @spec CRM-020\n */\nexport const a = 1\n', 'f.ts'))
		expect(sortie).toContain('CRM-020')
	})
	it('une ligne de code qui cite `@spec` n’est JAMAIS de l’en-tête', () => {
		expect(enTete(fichier('const a = "@spec CRM-777"\n// @spec CRM-778\n', 'f.ts'))).not.toContain('CRM-77')
	})
	it('un fichier vide, ou sans commentaire, rend un en-tête vide', () => {
		expect(enTete(fichier(''))).toBe('')
		expect(enTete(fichier('echo bonjour\n# @spec CRM-1\n'))).toBe('')
	})
})

describe('la lecture coupée par le lecteur — SIGPIPE sous `pipefail` (décision 1156)', () => {
	/** Un en-tête de ~380 Ko — plus que le tube — dont le motif est à la PREMIÈRE ligne : `grep -q` sort avant que `awk` ait fini d'écrire. */
	const gros = () => fichier(`-- @spec CRM-001\n${Array.from({ length: 6000 }, (_, i) => `-- remplissage ${String(i).padStart(6, '0')} ........................................\n`).join('')}select 1;\n`, 'gros.sql')
	const statut = (reglages: string, chemin: string) =>
		spawnSync('bash', ['-c', `${reglages}; source scripts/lib/entete.sh; entete_fichier "$1" | grep -q '@spec CRM-001'`, '_', chemin], { cwd: RACINE }).status

	it('`entete_fichier | grep -q` reste VRAI sous `pipefail` quand grep ferme le tube avant la fin', () => {
		expect(statut('set -o pipefail', gros())).toBe(0)
	})
	it('et sous `set -euo pipefail`, hors d’un `if`', () => {
		expect(statut('set -euo pipefail', gros())).toBe(0)
	})
	it('un fichier ABSENT reste un échec, et n’est pas pris pour une coupure du tube', () => {
		const sortie = spawnSync('bash', ['-c', 'source scripts/lib/entete.sh; entete_fichier "$1"', '_', '/chemin/qui/n/existe/pas'], { cwd: RACINE })
		expect(sortie.status).not.toBe(0)
		expect(sortie.status).not.toBe(141)
	})
})

describe('le garde de sources — aucun harnais ne juge la traçabilité par `head -N`', () => {
	const harnais = readdirSync(join(RACINE, 'scripts'))
		.filter((nom) => nom.endsWith('.sh'))
		.map((nom) => join(RACINE, 'scripts', nom))
	// Les DEUX graphies : `head -3` et `head -n 12` (décision 1155) — un garde qui n'en refuserait qu'une laisserait revenir l'idiome sous l'autre.
	const IDIOME = /head -(n ?)?\d+ "\$[A-Za-z_]+"\s*(2>\/dev\/null)?\s*\|\s*grep/

	it.each(harnais.map((chemin) => [chemin.slice(RACINE.length + 1), chemin]))('%s', (_nom, chemin) => {
		const lignes = readFileSync(chemin, 'utf8')
			.split('\n')
			.map((texte, i) => ({ texte, ligne: i + 1 }))
			.filter(({ texte }) => IDIOME.test(texte) && !texte.trimStart().startsWith('#'))
		expect(lignes, `l'idiome \`head -N "$fichier" | grep\` (ou \`head -n N\`) juge la POSITION d'une ligne : employer \`entete_fichier "$fichier" | grep\` (scripts/lib/entete.sh)`).toEqual([])
	})

	it('chaque harnais qui emploie `entete_fichier` charge la bibliothèque, et aucun n’en garde une copie locale', () => {
		for (const chemin of harnais) {
			const texte = readFileSync(chemin, 'utf8')
			if (!/(^|\s)entete_fichier "/m.test(texte)) continue
			expect(texte, `${chemin} emploie entete_fichier sans charger scripts/lib/entete.sh`).toMatch(/^\s*source scripts\/lib\/entete\.sh/m)
			expect(texte, `${chemin} garde une copie locale d'une fonction d'en-tête`).not.toMatch(/^(en_tete|entete_fichier)\(\)/m)
		}
	})
})
