// @verifies INC-298 (docs/INCONSISTENCY_REPORT.md) — la remontée d'une reconstruction ne RECRÉE pas les services qu'elle n'a pas retirés : un `webapp` recréé démarre
//           tôt, décale les adresses du réseau, `rest` change d’adresse, et l’écouteur qui prend l’ancienne — `studio`, quand il démarre le dernier — fait servir sa page par Kong sur `/rest/v1/`
// @verifies docs/SPEC-test-harness.md §3.25 (étapes 8 et 9, décision 1067), §3.6 ; docs/JOURNAL.md décisions 1067 et 1074 (CLAUDE.md §18 : le test échoue avant la correction)
//
// Contrôle de sources : toute commande `compose up` de `scripts/lib/reconstruction.sh` qui remonte la pile ENTIÈRE porte `--no-recreate`, et aucune ne porte `--force-recreate`.
// La remontée partielle de la preuve d'idempotence locale (`up -d --wait db storage`, branche `--migrations`) nomme ses services : elle n'est pas jugée. La preuve
// d'exécution est `scripts/verify-reconstruction.sh` (section 3 ter : l’image de `webapp` reconstruite avant la remontée, aucune recréation, aucun changement d’adresse de `rest`, aucune page de Studio).

import { readFileSync } from 'node:fs'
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

/** Les remontées de la pile entière (`compose up` sans service nommé) qui ne portent pas `--no-recreate`, et toute recréation forcée. */
export function remonteesQuiRecreent(texte: string): { numero: number; motif: string }[] {
	const fautes: { numero: number; motif: string }[] = []
	for (const { numero, ligne } of lignesLogiques(texte)) {
		if (ligne.trimStart().startsWith('#')) continue
		if (/--force-recreate/.test(ligne)) fautes.push({ numero, motif: '--force-recreate' })
		const m = /\bcompose\s+up\b(.*)$/.exec(ligne)
		if (!m) continue
		// les services nommés : ce qui reste après les options (`-d`, `--wait`, `--no-recreate`, `--no-deps`, `--scale x=n`) jusqu'à une redirection ou un séparateur
		const reste = (m[1] as string).split(/[>|&;]/)[0] as string
		const mots = reste.split(/\s+/).filter(Boolean)
		const services = mots.filter((mot, i) => !mot.startsWith('-') && !(mots[i - 1] === '--scale'))
		if (services.length > 0) continue
		if (!/--no-recreate\b/.test(ligne)) fautes.push({ numero, motif: 'la pile entière est remontée sans --no-recreate' })
	}
	return fautes
}

describe('l’analyse des remontées de reconstruction (INC-298)', () => {
	it('nomme la remontée de la pile entière qui peut recréer un service conservé', () => {
		expect(remonteesQuiRecreent('x\ncompose up -d --wait >"$J" 2>&1 \\\n\t|| exit 1\n')).toEqual([{ numero: 2, motif: 'la pile entière est remontée sans --no-recreate' }])
	})
	it('admet la remontée qui porte --no-recreate, et la remontée partielle qui nomme ses services', () => {
		expect(remonteesQuiRecreent('compose up -d --wait --no-recreate >"$J" 2>&1\n')).toEqual([])
		expect(remonteesQuiRecreent('compose up -d --wait db storage >/dev/null 2>&1 \\\n\t|| exit 1\n')).toEqual([])
		expect(remonteesQuiRecreent('# compose up -d --wait\n')).toEqual([])
	})
	it('refuse toute recréation forcée', () => {
		expect(remonteesQuiRecreent('compose up -d --force-recreate db\n')).toEqual([{ numero: 1, motif: '--force-recreate' }])
	})
})

describe('scripts/lib/reconstruction.sh (INC-298, décision 1067)', () => {
	const texte = readFileSync(join(__dirname, '../../../scripts/lib/reconstruction.sh'), 'utf8')
	it('remonte la pile entière sans recréer ce qu’elle n’a pas retiré', () => {
		expect(texte).toMatch(/compose up\b/)
		expect(remonteesQuiRecreent(texte)).toEqual([])
	})
})
