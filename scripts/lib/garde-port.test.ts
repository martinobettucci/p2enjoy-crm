// @verifies INC-401 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — la garde du port de prévisualisation : un port libre laisse passer ; un port occupé est refusé et le message NOMME le détenteur (pid, ligne de commande, parent, âge ;
//           un parent `1` : orphelin) sans rien tuer ; sans `ss`, la garde le dit et ne bloque pas (docs/SPEC-test-harness.md §3.31 ; docs/JOURNAL.md décision suivant 1147 ; CLAUDE.md §18)
//
// Le module est pur : chaque cas donne à la garde la sortie de `ss` et les lectures de `/proc` ; aucun processus n'est lu ni arrêté. L'exécution réelle (un écouteur, puis Playwright) est éprouvée sous verrou.

import { describe, expect, it } from 'vitest'
import { analyserEcouteurs, decrire, verifierLePort } from './garde-port.mjs'

const SS_OCCUPE = 'LISTEN 0 511 0.0.0.0:4173 0.0.0.0:* users:(("node",pid=850004,fd=21))\nLISTEN 0 4096 127.0.0.1:8000 0.0.0.0:* users:(("docker-proxy",pid=991,fd=7))\n'

describe('la lecture de `ss`', () => {
	it('rend le pid qui écoute sur le port demandé, et lui seul', () => {
		expect(analyserEcouteurs(SS_OCCUPE, 4173)).toEqual([{ pid: 850004 }])
		expect(analyserEcouteurs(SS_OCCUPE, 8000)).toEqual([{ pid: 991 }])
		expect(analyserEcouteurs(SS_OCCUPE, 5000)).toEqual([])
	})
	it('lit une écoute IPv6 et un port qui en termine un autre sans les confondre', () => {
		const ss = 'LISTEN 0 511 [::]:4173 [::]:* users:(("node",pid=12,fd=3))\nLISTEN 0 511 0.0.0.0:14173 0.0.0.0:* users:(("node",pid=13,fd=3))\n'
		expect(analyserEcouteurs(ss, 4173)).toEqual([{ pid: 12 }])
	})
	it('un écouteur dont le pid est masqué (un autre utilisateur) est quand même un écouteur', () => {
		expect(analyserEcouteurs('LISTEN 0 511 0.0.0.0:4173 0.0.0.0:*\n', 4173)).toEqual([{ pid: null }])
	})
})

describe('la phrase', () => {
	it('un orphelin se dit orphelin, avec son âge, sa commande et la commande pour l’arrêter — jamais exécutée', () => {
		const phrase = decrire(4173, { pid: 850004, ligne: 'node /app/node_modules/.bin/vite preview --port 4173', parent: 1, ageSecondes: 2280 })
		expect(phrase).toContain('4173')
		expect(phrase).toContain('850004')
		expect(phrase).toContain('vite preview')
		expect(phrase).toMatch(/orphelin/i)
		expect(phrase).toContain('38 min')
		expect(phrase).toContain('kill 850004')
	})
	it('un détenteur vivant (parent différent de 1) n’est pas dit orphelin', () => {
		const phrase = decrire(4173, { pid: 77, ligne: 'node playwright', parent: 4242, ageSecondes: 90 })
		expect(phrase).not.toMatch(/orphelin/i)
		expect(phrase).toContain('parent 4242')
		expect(phrase).toContain('1 min')
	})
	it('une ligne de commande interminable est bornée', () => {
		const phrase = decrire(4173, { pid: 1, ligne: 'x'.repeat(5000), parent: 1, ageSecondes: 5 })
		expect(phrase.length).toBeLessThan(900)
	})
})

describe('la garde', () => {
	const lectures = {
		ligne: () => 'node vite preview',
		parent: () => 1,
		age: () => 600,
	}
	it('un port libre : rien ne change', () => {
		expect(verifierLePort(4173, { executer: () => '', ...lectures })).toEqual({ libre: true })
	})
	it('un port occupé : refusé, le message nomme le détenteur', () => {
		const resultat = verifierLePort(4173, { executer: () => SS_OCCUPE, ...lectures })
		expect(resultat.libre).toBe(false)
		expect(resultat.libre === false && resultat.message).toContain('850004')
	})
	it('sans `ss` : la garde le DIT et ne bloque pas', () => {
		const resultat = verifierLePort(4173, {
			executer: () => {
				throw Object.assign(new Error('spawn ss ENOENT'), { code: 'ENOENT' })
			},
			...lectures,
		})
		expect(resultat).toEqual({ libre: true, avertissement: expect.stringContaining('ss') })
	})
})
