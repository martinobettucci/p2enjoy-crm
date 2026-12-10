// @verifies INC-403 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — le garde de sources COMMUN : aucun harnais ne REJOUE une migration dont des objets ont été redéfinis depuis, sans restaurer la définition vivante, sans passer par le filtre
//           `rejeu_renomme.py`, ou sans reconstruire la base à la fin (docs/SPEC-test-harness.md §3.35, preuve 3 : une liste fermée, vérifiée contre `supabase/migrations/`)
// @verifies docs/SPEC-test-harness.md §3.35 ; docs/JOURNAL.md décisions 1161 à 1163 ; CLAUDE.md §18 (ne pas masquer une erreur par une simulation)
//
// LE TEST LIT LES SOURCES, jamais la base. La mesure est celle de l'inventaire d'`INC-403`, au NOM EXACT `schéma.objet` — une première version rapprochait les noms courts et comptait un faux positif (`verify-modeles-emails`).

import { readFileSync, readdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { describe, expect, it } from 'vitest'

const RACINE = resolve(import.meta.dirname, '../..')
const MIGRATIONS = join(RACINE, 'supabase/migrations')

type Classe = 'capture' | 'rejeu_renomme' | 'reconstruit' | 'aucune'
type Rejeu = { migration: string; objets: string[]; redefinis: Record<string, string[]> }

const fichiersMigration = readdirSync(MIGRATIONS).filter((f) => /^\d{4}_.*\.sql$/.test(f)).sort()
const texteMigration = new Map<string, string>()
const lireMigration = (nom: string): string => {
	if (!texteMigration.has(nom)) texteMigration.set(nom, readFileSync(join(MIGRATIONS, nom), 'utf8'))
	return texteMigration.get(nom) ?? ''
}
const echapper = (s: string): string => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')

/** Les objets qu'une migration CRÉE — fonctions `schéma.nom` et politiques `nom` sur `table`. */
function objetsDe(nom: string): { fonctions: string[]; politiques: { nom: string; table: string }[] } {
	const t = lireMigration(nom)
	const fonctions = [...t.matchAll(/create\s+(?:or\s+replace\s+)?function\s+((?:public|app)\.[a-z_0-9]+)\s*\(/gi)].map((m) => m[1]!)
	const politiques = [...t.matchAll(/create\s+policy\s+("?[a-z_0-9]+"?)\s+on\s+([a-z_.0-9]+)/gi)].map((m) => ({ nom: m[1]!, table: m[2]! }))
	return { fonctions: [...new Set(fonctions)], politiques }
}

/** Les migrations POSTÉRIEURES qui redéfinissent un objet de `nom` : `objet → [numéros]`. */
function redefinisDepuis(nom: string): Record<string, string[]> {
	const numero = nom.slice(0, 4)
	const { fonctions, politiques } = objetsDe(nom)
	const sortie: Record<string, string[]> = {}
	for (const autre of fichiersMigration) {
		if (autre.slice(0, 4) <= numero) continue
		const t = lireMigration(autre)
		for (const f of fonctions) {
			if (new RegExp(`create\\s+(?:or\\s+replace\\s+)?function\\s+${echapper(f)}\\s*\\(`, 'i').test(t)) (sortie[f] ??= []).push(autre.slice(0, 4))
		}
		for (const p of politiques) {
			if (new RegExp(`create\\s+policy\\s+${echapper(p.nom)}\\s+on\\s+${echapper(p.table)}`, 'i').test(t)) (sortie[`policy ${p.nom}`] ??= []).push(autre.slice(0, 4))
		}
	}
	return sortie
}

/** Les migrations qu'un harnais REJOUE : une ligne de code (hors commentaire) qui nomme `psql` ou `rejeu_renomme` et un chemin de migration, ou la variable qui le porte. */
function rejeuxDe(texte: string): string[] {
	const variables = new Map<string, string>()
	for (const m of texte.matchAll(/^([A-Z][A-Z0-9_]*)=(supabase\/migrations\/\d{4}_[a-z0-9_]+\.sql)/gm)) variables.set(m[1]!, m[2]!)
	const cibles = new Set<string>()
	for (const ligne of texte.split('\n')) {
		if (ligne.trimStart().startsWith('#')) continue
		if (!/psql|rejeu_renomme/.test(ligne)) continue
		for (const v of ligne.matchAll(/\$\{?([A-Z_0-9]+)/g)) {
			const chemin = variables.get(v[1]!)
			if (chemin !== undefined) cibles.add(chemin)
		}
		for (const m of ligne.matchAll(/supabase\/migrations\/(\d{4}_[a-z0-9_]+\.sql)/g)) cibles.add(`supabase/migrations/${m[1]}`)
	}
	return [...cibles].map((c) => c.replace('supabase/migrations/', '')).filter((nom) => fichiersMigration.includes(nom))
}

/**
 * LA LISTE FERMÉE des harnais dont le filtre `rejeu_renomme.py` SUFFIT : ceux dont l'écart entre la migration d'origine et la forme vivante est MÉCANIQUE (un nom du lot 6, un code du lot 7 d'`INC-286`), relu harnais par harnais par la session `3c`
 * (décision 1165). Le filtre ne rend PAS un écart SÉMANTIQUE — la `0191` qui ajoute `mail_transfer`, la `0188` qui ajoute une clause : un harnais qui l'employait seul (`preferences-notifications`, `recherche`) restait faussé. Y ajouter un harnais
 * est une décision, qui se lit : la liste dit QUI a constaté que l'écart est mécanique.
 */
const MECANIQUE_VERIFIE = new Set(['verify-coherence-workflow.sh', 'verify-colonnes-protegees.sh', 'verify-mentions-composeur.sh', 'verify-sequences-ecran.sh'])

function classes(texte: string, nom: string): Set<Classe> {
	const sortie = new Set<Classe>()
	if (texte.includes('restauration-vivante.sh')) sortie.add('capture')
	if (texte.includes('rejeu_renomme.py') && MECANIQUE_VERIFIE.has(nom)) sortie.add('rejeu_renomme')
	if (texte.includes('reconstruire_base_dev')) sortie.add('reconstruit')
	return sortie
}

/** Le jugement : un harnais qui rejoue une migration dont des objets ont été redéfinis depuis doit capturer le vivant, passer par le filtre d'un écart MÉCANIQUE vérifié, ou reconstruire la base à la fin. Rend les violations. */
function violations(texte: string, nom = 'verify-essai.sh'): string[] {
	const permises = classes(texte, nom)
	const sorties: string[] = []
	for (const migration of rejeuxDe(texte)) {
		const redefinis = redefinisDepuis(migration)
		const noms = Object.keys(redefinis)
		if (noms.length > 0 && permises.size === 0) {
			sorties.push(`${migration} rejouée sans restaurer la définition vivante alors que ${noms.join(', ')} ont été redéfinis depuis (${[...new Set(Object.values(redefinis).flat())].join(', ')})`)
		}
	}
	return sorties
}

describe('le jugement lui-même — rouge d’abord, sur des harnais d’essai', () => {
	const REJEU_NU = 'MIGRATION=supabase/migrations/0067_preferences_notifications.sql\npsql -U postgres -d postgres < "$MIGRATION"\n'
	it('une migration dont la `0188` et la `0191` ont redéfini des objets, rejouée EN NU : VIOLATION nommée', () => {
		const sortie = violations(REJEU_NU)
		expect(sortie).toHaveLength(1)
		expect(sortie[0]).toContain('0067_preferences_notifications.sql')
		expect(sortie[0]).toContain('definir_preference_notification') // fonctions-anglais: ancien nom (le nom que la migration 0067 portait, avant la 0216)
		expect(sortie[0]).toContain('0191')
	})
	it('le même rejeu avec la capture vivante, ou une reconstruction à la fin : aucune violation', () => {
		expect(violations(`${REJEU_NU}source scripts/lib/restauration-vivante.sh\n`)).toEqual([])
		expect(violations(`${REJEU_NU}reconstruire_base_dev\n`)).toEqual([])
	})
	it('le filtre `rejeu_renomme.py` SEUL ne suffit pas pour un écart sémantique — le défaut de `preferences-notifications` et de `recherche` — sauf harnais de la liste fermée', () => {
		const FILTRE = `${REJEU_NU}python3 scripts/lib/rejeu_renomme.py "$MIGRATION" | psql\n`
		expect(violations(FILTRE, 'verify-preferences-notifications.sh')).toHaveLength(1)
		expect(violations(FILTRE, 'verify-coherence-workflow.sh')).toEqual([])
	})
	it('une migration dont AUCUN objet n’a été redéfini, rejouée en nu : aucune violation', () => {
		expect(violations('MIGRATION=supabase/migrations/0057_guichet_variables_modeles.sql\npsql < "$MIGRATION"\n')).toEqual([])
	})
	it('un nom court identique dans un AUTRE schéma n’est pas une redéfinition (le faux positif de `modeles-emails`)', () => {
		expect(redefinisDepuis('0055_modeles_emails.sql')['app.mail_template_variables']).toBeUndefined()
	})
	it('les commentaires ne comptent pas : un rejeu cité dans un commentaire n’est pas un rejeu', () => {
		expect(rejeuxDe('MIGRATION=supabase/migrations/0067_preferences_notifications.sql\n# psql < "$MIGRATION"\n')).toEqual([])
	})
})

describe('le garde de sources — chaque harnais du dépôt', () => {
	const harnais = readdirSync(join(RACINE, 'scripts'))
		.filter((f) => /^verify-.*\.sh$/.test(f))
		.sort()
	it.each(harnais)('%s ne rejoue en nu aucune migration aux objets redéfinis', (nom) => {
		const sortie = violations(readFileSync(join(RACINE, 'scripts', nom), 'utf8'), nom)
		expect(sortie, `${nom} : charger scripts/lib/restauration-vivante.sh (capturer, dégrader la capture, rendre), finir par reconstruire_base_dev, ou — écart MÉCANIQUE vérifié — s'inscrire à la liste fermée MECANIQUE_VERIFIE`).toEqual([])
	})
})
