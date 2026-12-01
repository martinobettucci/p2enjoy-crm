// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T3 : le plafond de mémoire de `mail-sync` est le MÊME en développement et dans la cellule, et couvre le socle du service plus dix fois
//           la borne d'un message (le coût de l'analyse MIME, mesuré) — sans quoi un message admis à la borne ferait tuer le service par le noyau, et le développement ne prouverait rien du plafond que la production applique
// @verifies docs/SPEC-mail-subsystem.md §38.8 (la formule `plafond ≥ socle + 10 × borne`, le garde de sources), §38.11 (preuve 6) ; docs/SPEC-deploiement-spark.md §8 (les plafonds de la cellule) ; docs/JOURNAL.md décision 1107 ; CLAUDE.md §18
//
// Contrôle de SOURCES : les trois fichiers Compose, lus tels quels. La preuve d'EXÉCUTION — un message de la taille de la borne s'analyse sous ce plafond sans être tué, la mémoire de pointe mesurée — est
// `e2e/mail/message-grand-plafond.spec.ts`.

import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'

/** Le socle de `mail-sync` — ses imports et son repos (43 Mio mesurés, `docs/SPEC-deploiement-spark.md` §8) plus l'analyse MIME — arrondi au-dessus (§38.8). */
export const SOCLE_MIO = 55
/** Le coût de l'analyse MIME : neuf à neuf et demi fois la taille du message mesurés (décision 1096), dix retenus. */
export const COEFFICIENT_ANALYSE = 10

/** Le bloc d'un service de premier niveau (`  <service>:` jusqu'au suivant), ou chaîne vide. */
export function blocDuService(texte: string, service: string): string {
	const lignes = texte.split('\n')
	const debut = lignes.findIndex((ligne) => ligne === `  ${service}:`)
	if (debut === -1) return ''
	let fin = lignes.length
	for (let i = debut + 1; i < lignes.length; i += 1) {
		if (/^ {2}\S/.test(lignes[i]!) && !lignes[i]!.trimStart().startsWith('#')) {
			fin = i
			break
		}
		if (/^\S/.test(lignes[i]!)) {
			fin = i
			break
		}
	}
	return lignes.slice(debut, fin).join('\n')
}

/** Le `mem_limit` d'un service en Mio (`512m` → 512, `1g` → 1024), ou `null` s'il n'en porte pas. Les commentaires sont ignorés. */
export function plafondEnMio(texte: string, service: string): number | null {
	for (const ligne of blocDuService(texte, service).split('\n')) {
		if (ligne.trimStart().startsWith('#')) continue
		const trouve = /^\s+mem_limit:\s*(\d+)\s*([mMgG])\b/.exec(ligne)
		if (trouve) return Number(trouve[1]) * (trouve[2]!.toLowerCase() === 'g' ? 1024 : 1)
	}
	return null
}

/** La borne d'un message par défaut, en Mio : `MAIL_MAX_MESSAGE_MB: ${MAIL_MAX_MESSAGE_MB:-40}` de l'assemblage commun. */
export function borneParDefautMio(texte: string): number | null {
	for (const ligne of blocDuService(texte, 'mail-sync').split('\n')) {
		if (ligne.trimStart().startsWith('#')) continue
		const trouve = /MAIL_MAX_MESSAGE_MB:\s*\$\{MAIL_MAX_MESSAGE_MB:-(\d+)\}/.exec(ligne)
		if (trouve) return Number(trouve[1])
	}
	return null
}

/** Le plafond minimal que la formule du §38.8 exige pour une borne donnée. */
export function plafondRequisMio(borneMio: number): number {
	return SOCLE_MIO + COEFFICIENT_ANALYSE * borneMio
}

const lire = (fichier: string): string => readFileSync(join(__dirname, '../../../', fichier), 'utf8')

describe('l’analyse des fichiers Compose (INC-393 T3)', () => {
	const exemple = ['services:', '  db:', '    mem_limit: 512m', '  mail-sync:', '    # mem_limit: 1m', '    mem_limit: 1g', '    restart: "no"', '  rest:', '    mem_limit: 128m', ''].join('\n')
	it('lit le plafond d’un service, en Mio, sans confondre ses voisins ni ses commentaires', () => {
		expect(plafondEnMio(exemple, 'mail-sync')).toBe(1024)
		expect(plafondEnMio(exemple, 'rest')).toBe(128)
		expect(plafondEnMio(exemple, 'db')).toBe(512)
	})
	it('rend null pour un service sans plafond ou absent', () => {
		expect(plafondEnMio('services:\n  mail-sync:\n    restart: "no"\n', 'mail-sync')).toBeNull()
		expect(plafondEnMio(exemple, 'mcp')).toBeNull()
	})
	it('lit la borne par défaut d’un message', () => {
		expect(borneParDefautMio('  mail-sync:\n    environment:\n      MAIL_MAX_MESSAGE_MB: ${MAIL_MAX_MESSAGE_MB:-40}\n')).toBe(40)
		expect(borneParDefautMio('  mail-sync:\n    environment:\n      AUTRE: 1\n')).toBeNull()
	})
	it('applique la formule : 55 Mio de socle plus dix fois la borne', () => {
		expect(plafondRequisMio(40)).toBe(455)
		expect(plafondRequisMio(20)).toBe(255)
	})
})

describe('le plafond de mémoire de mail-sync (INC-393 T3, docs/SPEC-mail-subsystem.md §38.8)', () => {
	const commun = lire('docker-compose.yml')
	const developpement = lire('docker-compose.dev.yml')
	const cellule = lire('docker-compose.spark.yml')

	it('la borne d’un message est posée par défaut dans l’assemblage commun', () => {
		expect(borneParDefautMio(commun), 'MAIL_MAX_MESSAGE_MB: ${MAIL_MAX_MESSAGE_MB:-<n>} dans docker-compose.yml').not.toBeNull()
	})
	it('le développement porte un plafond de mémoire pour mail-sync (sans lui, il ne prouverait rien du plafond de la production)', () => {
		expect(plafondEnMio(developpement, 'mail-sync'), 'mem_limit de mail-sync dans docker-compose.dev.yml').not.toBeNull()
	})
	it('la cellule porte un plafond de mémoire pour mail-sync', () => {
		expect(plafondEnMio(cellule, 'mail-sync'), 'mem_limit de mail-sync dans docker-compose.spark.yml').not.toBeNull()
	})
	it('le plafond du développement est celui de la cellule', () => {
		expect(plafondEnMio(developpement, 'mail-sync')).toBe(plafondEnMio(cellule, 'mail-sync'))
	})
	it('le plafond couvre le socle plus dix fois la borne par défaut', () => {
		const borne = borneParDefautMio(commun)!
		const plafond = plafondEnMio(cellule, 'mail-sync')!
		expect(plafond, `un plafond de ${plafond} Mio ne couvre pas ${plafondRequisMio(borne)} Mio (= ${SOCLE_MIO} + ${COEFFICIENT_ANALYSE} × ${borne})`).toBeGreaterThanOrEqual(plafondRequisMio(borne))
	})
	it('la production (assemblage prod) ne le contredit pas : aucun plafond propre', () => {
		expect(plafondEnMio(lire('docker-compose.prod.yml'), 'mail-sync')).toBeNull()
	})
})
