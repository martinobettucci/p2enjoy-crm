// @verifies INC-392 (docs/BACKLOG.md « Correctifs — INC-390, INC-391 et INC-392 ») — la reconstruction de la base de développement REDÉMARRE `mcp` après le seed : le service publie son socle d'instructions
//           (`connector_instructions.base`) À SON DÉMARRAGE, et la base neuve le porte vide — `consignes-connecteur.spec.ts:93` rougissait 20 fois sur 20 jusqu'au redémarrage du service (3 341 caractères ensuite)
// @verifies docs/SPEC-test-harness.md §3.28 (c) ; docs/SPEC-seed.md §56 (« le socle n'est pas posé ici : le service `mcp` le publie à son démarrage ») ; docs/JOURNAL.md décisions 1103 et suivante (CLAUDE.md §18, §8)
//
// Contrôle de sources : dans la reconstruction, `reconstruction_republier_socle` suit le seed (`reconstruction_seeder`) et PRÉCÈDE le constat final (`campagne_seed_jour_enregistrer`). La preuve d'exécution —
// la base reconstruite porte un socle non vide — est `scripts/verify-reconstruction.sh` (section 2 et option `--socle-seul`).

import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

type Etape = 'seed' | 'socle' | 'constat'

/** Les trois gestes, dans l'ordre où le script les écrit (lignes de code seulement ; une définition de fonction n'est pas un geste). */
export function etapesDuSocle(texte: string): Etape[] {
	const etapes: Etape[] = []
	for (const ligne of texte.split('\n')) {
		if (ligne.trimStart().startsWith('#')) continue
		if (/\(\)\s*\{/.test(ligne)) continue
		if (/\breconstruction_seeder\b/.test(ligne)) etapes.push('seed')
		else if (/^\s*reconstruction_republier_socle\b/.test(ligne)) etapes.push('socle')
		else if (/\bcampagne_seed_jour_enregistrer\b/.test(ligne)) etapes.push('constat')
	}
	return etapes
}

describe('l’analyse de la reconstruction (INC-392, le socle de `mcp`)', () => {
	it('admet le redémarrage de `mcp` entre le seed et le constat', () => {
		expect(etapesDuSocle('P2ENJOY_ENV_FILE=x reconstruction_seeder "$J" 20 apply.sh\nreconstruction_republier_socle >>"$J"\n[ "$seed" = true ] && campagne_seed_jour_enregistrer\n')).toEqual(['seed', 'socle', 'constat'])
	})
	it('nomme son absence et son mauvais ordre', () => {
		expect(etapesDuSocle('reconstruction_seeder "$J"\ncampagne_seed_jour_enregistrer\n')).toEqual(['seed', 'constat'])
		expect(etapesDuSocle('reconstruction_republier_socle\nreconstruction_seeder "$J"\ncampagne_seed_jour_enregistrer\n')).toEqual(['socle', 'seed', 'constat'])
	})
	it('ne prend pas un commentaire ni une définition de fonction pour un geste', () => {
		expect(etapesDuSocle('# reconstruction_republier_socle\nreconstruction_republier_socle() {\n}\n')).toEqual([])
	})
})

describe('scripts/lib/reconstruction.sh (INC-392, décision 1103)', () => {
	const texte = readFileSync(join(__dirname, '../../../scripts/lib/reconstruction.sh'), 'utf8')
	it('redémarre `mcp` après le seed et avant le constat', () => {
		expect(etapesDuSocle(texte)).toEqual(['seed', 'socle', 'constat'])
	})
	it('attend que le service ait PUBLIÉ son socle — un redémarrage sans attente ne prouverait rien', () => {
		expect(texte).toMatch(/reconstruction_republier_socle\(\) \{[\s\S]*docker restart[\s\S]*connector_instructions[\s\S]*\n\}/)
	})
})
