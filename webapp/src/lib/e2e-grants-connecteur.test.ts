// @verifies INC-397 (docs/BACKLOG.md « INC-397 ») (b) — la cause des quinze échecs d'intégration du connecteur après la campagne d'interface : le nettoyage d'un spec E2E qui nomme les ANCIENS noms
//           de la matrice (`famille`, `consulter`) ne supprime rien (la colonne n'existe plus : la requête est refusée), la case `cards:read` du business developer reste, et chaque preuve d'intégration qui la pose rend 409
// @verifies docs/SPEC-test-harness.md §3.29 (d) (un spec E2E ne nettoie que par des noms que la base connaît) ; docs/SPEC-mcp.md §6.1 (la matrice : dix familles, quatre actions) ; docs/INCONSISTENCY_REPORT.md INC-397 ;
//           docs/JOURNAL.md décisions 1115 et 1167 (CLAUDE.md §18 : le test échoue avant la correction)
//
// POURQUOI UN CONTRÔLE DE SOURCES. Une requête REST qui nomme une colonne absente est REFUSÉE (400) : un `DELETE` de nettoyage échoue sans qu'aucun test ne le voie, et le résidu s'accumule d'un spec à l'autre. Cette
// preuve lit TOUS les specs de `e2e/` et juge chaque filtre posé sur `mcp_grants?…` : une colonne que la table porte, et, quand la valeur est un littéral, une famille et une action de la liste fermée (FAMILLES_MCP,
// ACTIONS_MCP). Les valeurs calculées (`family=eq.${famille}`) ne se jugent pas ici : la valeur vient d'une constante du spec, relue par le typage.

import { readdirSync, readFileSync, statSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { ACTIONS_MCP, FAMILLES_MCP } from './plateforme'

const RACINE = join(__dirname, '../../..')
const COLONNES = ['sub', 'workspace_id', 'family', 'action', 'granted_by', 'granted_at']
const PARAMETRES_REST = ['select', 'order', 'limit', 'offset', 'on_conflict']

function fichiersTs(dossier: string): string[] {
	return readdirSync(dossier).flatMap((nom) => {
		const chemin = join(dossier, nom)
		if (nom === 'node_modules' || nom === 'output') return []
		return statSync(chemin).isDirectory() ? fichiersTs(chemin) : chemin.endsWith('.ts') ? [chemin] : []
	})
}

/** Chaque requête `mcp_grants?<filtres>` écrite dans un spec : (fichier, filtres). Le filtre s'arrête au guillemet, à l'accent grave, à l'espace ou à la parenthèse. */
function requetes(): { fichier: string; filtres: string }[] {
	const trouvees: { fichier: string; filtres: string }[] = []
	for (const fichier of fichiersTs(join(RACINE, 'e2e'))) {
		for (const m of readFileSync(fichier, 'utf8').matchAll(/mcp_grants\?([^`'"\s)]+)/g)) trouvees.push({ fichier: fichier.slice(RACINE.length + 1), filtres: m[1]! })
	}
	return trouvees
}

describe('INC-397 (b) — les filtres REST des specs E2E sur mcp_grants nomment ce que la base connaît', () => {
	const toutes = requetes()

	it('le contrôle n\'est pas vide : les specs du connecteur écrivent bien des requêtes sur mcp_grants', () => {
		expect(toutes.length).toBeGreaterThanOrEqual(10)
	})

	it('chaque colonne filtrée, sélectionnée ou ordonnée existe sur la table', () => {
		const inconnues: string[] = []
		for (const { fichier, filtres } of toutes) {
			for (const morceau of filtres.split('&')) {
				const [cle = '', valeur = ''] = morceau.split('=')
				if (PARAMETRES_REST.includes(cle)) {
					if (cle === 'select' || cle === 'order') {
						for (const col of valeur.split(',')) if (col && col !== '*' && !COLONNES.includes(col.split('.')[0]!)) inconnues.push(`${fichier} : ${cle}=${valeur} (« ${col} »)`)
					}
					continue
				}
				if (!COLONNES.includes(cle)) inconnues.push(`${fichier} : « ${cle} » dans ${filtres}`)
			}
		}
		expect(inconnues, `colonnes que mcp_grants ne porte pas :\n${inconnues.join('\n')}`).toEqual([])
	})

	it('une famille ou une action écrite en littéral est de la liste fermée de la matrice', () => {
		const inconnues: string[] = []
		for (const { fichier, filtres } of toutes) {
			for (const morceau of filtres.split('&')) {
				const m = /^(family|action)=eq\.([^$&]+)$/.exec(morceau)
				if (!m) continue
				const liste: readonly string[] = m[1] === 'family' ? FAMILLES_MCP : ACTIONS_MCP
				if (!liste.includes(m[2]!)) inconnues.push(`${fichier} : ${m[1]}=${m[2]} (liste : ${liste.join(', ')})`)
			}
		}
		expect(inconnues, `valeurs de la matrice inconnues :\n${inconnues.join('\n')}`).toEqual([])
	})
})
