// @verifies INC-312 (docs/INCONSISTENCY_REPORT.md) — le seed attend sa ligne d'envoi `sent` AU-DELÀ du premier délai de reprise du worker : juste après une reconstruction, le worker a trouvé le
//           stockage injoignable et reprogrammé l'envoi à 60 s ; le seed n'attendait que 60 s et mourait sans rapport avec son sujet
// @verifies docs/SPEC-test-harness.md §3.20 (c) ; docs/BACKLOG.md « Lot G »
//
// Le contrôle LIT les deux constantes dans leurs sources — `DELAI_INITIAL_SECONDES` (mail-sync/src/mail_sync/backoff.py) et `INTERVALLE_SECONDES` de la boucle d'envoi
// (mail-sync/src/mail_sync/envoi.py) — et exige que la boucle d'attente du seed les dépasse ensemble : la reprise tombe au plus tôt à `délai`, et la boucle ne la voit qu'à sa passe suivante.
// Changer l'une des deux sans l'autre fait rougir ce test, au lieu d'un seed qui meurt une fois sur douze.

import { readFileSync } from 'node:fs'
import { describe, expect, it } from 'vitest'

/** La valeur entière d'une constante Python `NOM = 60`. */
export function constantePython(texte: string, nom: string): number | null {
	const trouve = new RegExp(`^${nom}\\s*=\\s*(\\d+)\\b`, 'm').exec(texte)
	return trouve === null ? null : Number((trouve[1] as string))
}

/** Le nombre d'itérations de la boucle `for _ in $(seq 1 N)` qui lit `etat_envoi_seed`. */
export function iterationsAttenteEnvoi(texte: string): number | null {
	const trouve = /for _ in \$\(seq 1 (\d+)\); do\s*\n\s*etat_envoi_seed=/.exec(texte)
	return trouve === null ? null : Number((trouve[1] as string))
}

describe('l’extraction des constantes (INC-312)', () => {
	it('lit une constante Python et refuse son absence', () => {
		expect(constantePython('A = 1\nDELAI_INITIAL_SECONDES = 60  # s\n', 'DELAI_INITIAL_SECONDES')).toBe(60)
		expect(constantePython('X = 1\n', 'DELAI_INITIAL_SECONDES')).toBeNull()
	})
	it('lit la boucle d’attente de l’envoi et refuse son absence', () => {
		expect(iterationsAttenteEnvoi('\tfor _ in $(seq 1 150); do\n\t\tetat_envoi_seed=$(curl x)\n')).toBe(150)
		expect(iterationsAttenteEnvoi('for _ in $(seq 1 60); do\n\tautre=1\n')).toBeNull()
	})
})

describe('le seed attend plus longtemps que la reprise du worker (INC-312)', () => {
	it('la boucle d’attente dépasse le premier délai de reprise plus une période de la boucle d’envoi', () => {
		const delai = constantePython(readFileSync('mail-sync/src/mail_sync/backoff.py', 'utf8'), 'DELAI_INITIAL_SECONDES')
		const periode = constantePython(readFileSync('mail-sync/src/mail_sync/envoi.py', 'utf8'), 'INTERVALLE_SECONDES')
		const attente = iterationsAttenteEnvoi(readFileSync('supabase/seed/apply-seed.sh', 'utf8'))
		expect(delai, 'DELAI_INITIAL_SECONDES est lisible').not.toBeNull()
		expect(periode, 'INTERVALLE_SECONDES est lisible').not.toBeNull()
		expect(attente, 'la boucle d’attente de l’envoi du seed est lisible').not.toBeNull()
		// 1 itération ≈ 1 s (`sleep 1`) : la reprise tombe à `délai`, la passe qui la voit à `délai + période` au plus.
		expect(attente as number, `le seed attend ${attente} s ; la reprise du worker vient à ${delai} s et sa boucle la voit à ${(delai as number) + (periode as number)} s au plus`).toBeGreaterThan((delai as number) + (periode as number))
	})
})
