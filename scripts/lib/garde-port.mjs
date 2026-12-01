#!/usr/bin/env node
// @spec INC-401 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — la garde du port de prévisualisation : un port occupé par un orphelin est REFUSÉ au démarrage, et son détenteur est NOMMÉ
//       (docs/SPEC-test-harness.md §3.31 ; rattachée à INC-386, §3.27 a ; docs/JOURNAL.md décision suivant 1147)
//
// Usage : `node scripts/lib/garde-port.mjs <port>` — code 0 si le port est libre (ou si la garde ne peut pas le savoir, et elle le dit), code 1 s'il est occupé, avec une phrase qui NOMME le détenteur sur la sortie d'erreur.
// La garde ne TUE RIEN : un processus qui occupe le port n'est pas à elle — peut-être celui d'une autre session. Elle écrit la commande qui l'arrêterait ; c'est à une personne de la jouer.
//
// POURQUOI UNE GARDE, ET NON UN PIÈGE `TERM`. Un harnais tué par un délai reçoit `TERM`, puis `KILL` : le `vite preview` que Playwright lance DÉTACHÉ (`webServer`) n'est pas arrêté, et un `KILL` ne se piège pas. Le port reste pris,
// et les E2E suivants échouent sans que rien ne nomme le coupable. Les fonctions de ce module sont pures : la sortie de `ss` et les lectures de `/proc` leur sont données.

import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'

const LIGNE_MAX = 200

/** Les processus qui ÉCOUTENT sur `port`, d'après la sortie de `ss -ltnpH`. Un pid masqué (un autre utilisateur) est `null` : le port est occupé quand même. */
export function analyserEcouteurs(sortie, port) {
	const trouves = []
	for (const ligne of sortie.split('\n')) {
		const champs = ligne.trim().split(/\s+/)
		const locale = champs[3] ?? ''
		if (!locale.endsWith(`:${port}`)) continue
		const pid = /pid=(\d+)/.exec(ligne)?.[1]
		trouves.push({ pid: pid === undefined ? null : Number(pid) })
	}
	return trouves
}

function age(secondes) {
	if (secondes < 60) return `${secondes} s`
	if (secondes < 3600) return `${Math.floor(secondes / 60)} min`
	return `${Math.floor(secondes / 3600)} h`
}

/** La phrase qui nomme le détenteur : qui, de qui, depuis quand — et la commande qui l'arrêterait, jamais jouée. */
export function decrire(port, detenteur) {
	const ligne = detenteur.ligne.length > LIGNE_MAX ? `${detenteur.ligne.slice(0, LIGNE_MAX)}…` : detenteur.ligne
	const orphelin = detenteur.parent === 1
	return [
		`Le port ${port} est OCCUPÉ : le serveur de prévisualisation de cette exécution ne pourrait pas démarrer, ou un build périmé serait servi.`,
		`  détenteur : processus ${detenteur.pid} — « ${ligne} »`,
		`  parent ${detenteur.parent}${orphelin ? ' — ORPHELIN : son lanceur est mort (typiquement un harnais tué par un délai : TERM puis KILL, qui ne nettoie pas ses serveurs)' : ''} ; lancé il y a ${age(detenteur.ageSecondes)}`,
		`  si ce processus n'est à personne, arrêtez-le : kill ${detenteur.pid} — la garde ne tue rien, il peut être celui d'une autre session — puis relancez.`,
	].join('\n')
}

/** Lectures réelles de `/proc` (Linux). */
const LECTURES_PROC = {
	ligne: (pid) => readFileSync(`/proc/${pid}/cmdline`, 'utf8').split('\0').join(' ').trim(),
	parent: (pid) => Number(/^\d+ \(.*\) \S (\d+) /.exec(readFileSync(`/proc/${pid}/stat`, 'utf8'))?.[1] ?? 0),
	age: (pid) => {
		const demarrage = Number(readFileSync(`/proc/${pid}/stat`, 'utf8').replace(/^.*\) /, '').split(' ')[19])
		const demarrageSysteme = Number(/^btime (\d+)/m.exec(readFileSync('/proc/stat', 'utf8'))?.[1] ?? 0)
		return Math.max(0, Math.round(Date.now() / 1000 - (demarrageSysteme + demarrage / 100)))
	},
}

/**
 * La garde. `executer` rend la sortie de `ss -ltnpH` ; `ligne`, `parent` et `age` lisent un processus. Rend `{ libre: true }`, `{ libre: false, message }`, ou `{ libre: true, avertissement }` quand elle ne peut pas savoir —
 * jamais un refus sur une ignorance : une garde qui bloquerait sans preuve ferait échouer des campagnes saines.
 */
export function verifierLePort(port, { executer, ligne, parent, age: ageDe }) {
	let sortie
	try {
		sortie = executer()
	} catch (cause) {
		return { libre: true, avertissement: `garde du port ${port} non jouée : \`ss\` est illisible (${cause instanceof Error ? cause.message : String(cause)})` }
	}
	const ecouteurs = analyserEcouteurs(sortie, port)
	if (ecouteurs.length === 0) return { libre: true }
	const [premier] = ecouteurs
	if (premier?.pid === null || premier === undefined) {
		return { libre: false, message: `Le port ${port} est OCCUPÉ par un processus que cet utilisateur ne peut pas nommer (pid masqué) : libérez-le, puis relancez.` }
	}
	let detenteur
	try {
		detenteur = { pid: premier.pid, ligne: ligne(premier.pid), parent: parent(premier.pid), ageSecondes: ageDe(premier.pid) }
	} catch {
		detenteur = { pid: premier.pid, ligne: '(ligne de commande illisible)', parent: 0, ageSecondes: 0 }
	}
	return { libre: false, message: decrire(port, detenteur) }
}

/** La garde sur la machine : `ss` et `/proc` réels. C'est ce qu'appelle la configuration de Playwright, au chargement — AVANT que Playwright ne sonde lui-même l'adresse (il refuse alors, sans nommer personne). */
export function verifierLePortReel(port) {
	return verifierLePort(port, {
		executer: () => execFileSync('ss', ['-ltnpH', `sport = :${port}`], { encoding: 'utf8', timeout: 10_000 }),
		...LECTURES_PROC,
	})
}

function principal() {
	const port = Number(process.argv[2])
	if (!Number.isInteger(port) || port < 1 || port > 65535) {
		process.stderr.write('usage : node scripts/lib/garde-port.mjs <port>\n')
		process.exit(2)
	}
	const resultat = verifierLePortReel(port)
	if (resultat.libre) {
		if (resultat.avertissement !== undefined) process.stderr.write(`${resultat.avertissement}\n`)
		process.exit(0)
	}
	process.stderr.write(`${resultat.message}\n`)
	process.exit(1)
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) principal()
