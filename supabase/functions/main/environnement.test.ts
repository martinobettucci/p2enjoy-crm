// @verifies CRM-092 (docs/BACKLOG.md) — la clé de signature n'atteint que l'échangeur de session
// @verifies docs/SPEC-session-sso.md §5.5 (environnement par fonction) ; docs/SPEC-edge-functions.md §2
// @verifies docs/JOURNAL.md décisions 584 et 586 (le secret du client confidentiel)
// @verifies CRM-097 (docs/BACKLOG.md) — tranche T1 : la clé du serveur LLM n'atteint que `ai`, et sa borne
//           de 150 s ne s'étend à aucune autre fonction (docs/SPEC-ia.md §11.1, §11.6)
// @verifies CRM-101 (docs/BACKLOG.md) — tranche T2 : la liste d'amorçage n'atteint que `session`
//           (docs/SPEC-plateforme.md §3)
// @verifies CRM-073 (docs/BACKLOG.md) — tranche T2 : les deux variables de développement des webhooks n'atteignent que
//           `webhooks`, et sa borne de 30 s ne s'étend à aucune autre fonction (docs/SPEC-webhooks.md §5.2, §6, §12)
// @verifies CRM-127 (docs/BACKLOG.md) — tranche T3 : l'adresse et le jeton interne de `mail-sync` n'atteignent que
//           `mail-connection-test`, et sa borne de 45 s ne s'étend à aucune autre fonction (docs/SPEC-mail-subsystem.md §23.4)

import { describe, expect, it } from 'vitest'
import { DELAI_COMMUN_MS, ENVIRONNEMENT_COMMUN, ENVIRONNEMENT_PROPRE, delaiDe, environnementDe } from './environnement.ts'

const CONTENEUR: Record<string, string> = {
	SUPABASE_URL: 'http://kong:8000',
	SUPABASE_ANON_KEY: 'cle-anonyme',
	SUPABASE_SERVICE_ROLE_KEY: 'cle-de-service',
	JWT_SECRET: 'secret-de-signature',
	SSO_OIDC_ISSUER: 'http://sso.localhost:18480/realms/lelabs',
	SSO_OIDC_CLIENT_ID: 'lelabs-crm-serveur',
	OIDC_CLIENT_SECRET: 'secret-du-client',
	POSTGRES_PASSWORD: 'jamais-transmis',
	OLLAMA_HOST: 'https://llm.example.test:21434',
	OLLAMA_API_KEY: 'sk-ollama-jamais-ailleurs',
	OLLAMA_MODEL: 'gemma4:e2b',
	OLLAMA_CONTEXT_LENGTH: '36864',
	AI_SIMULATOR_HOST: 'http://ollama-simulator:11434',
	CRM_SUPERADMINS_INITIAUX: 'plateforme@p2enjoy.test',
	WEBHOOKS_ALLOWED_HOSTS: 'webhook-sink',
	WEBHOOKS_DEV_CA_URL: 'http://webhook-sink:8080/ca.pem',
	MAIL_SYNC_URL: 'http://mail-sync:8080',
	MAIL_SYNC_INTERNAL_TOKEN: 'jeton-interne-jamais-ailleurs',
}
const lire = (nom: string) => CONTENEUR[nom]
const noms = (valeurs: [string, string][]) => valeurs.map(([nom]) => nom).sort()

describe('environnementDe', () => {
	it('remet à `session` le commun, la clé de signature, la configuration SSO et le secret du client', () => {
		expect(noms(environnementDe('session', lire))).toEqual(
			['CRM_SUPERADMINS_INITIAUX', 'JWT_SECRET', 'OIDC_CLIENT_SECRET', 'SSO_OIDC_CLIENT_ID', 'SSO_OIDC_ISSUER', 'SUPABASE_ANON_KEY', 'SUPABASE_SERVICE_ROLE_KEY', 'SUPABASE_URL'],
		)
	})

	it('ne remet JAMAIS la clé de signature à une autre fonction, présente ou future', () => {
		for (const fonction of ['example', 'une-fonction-future', 'toString', '__proto__', 'constructor']) {
			const recu = noms(environnementDe(fonction, lire))
			expect(recu, fonction).toEqual([...ENVIRONNEMENT_COMMUN].sort())
			expect(recu, fonction).not.toContain('JWT_SECRET')
			expect(recu, fonction).not.toContain('OIDC_CLIENT_SECRET')
			expect(recu, fonction).not.toContain('CRM_SUPERADMINS_INITIAUX')
		}
	})

	it('ne remet aucune variable qui n’est pas nommée, même présente dans le conteneur', () => {
		expect(noms(environnementDe('session', lire))).not.toContain('POSTGRES_PASSWORD')
	})

	it('omet une variable absente plutôt que de transmettre une valeur vide', () => {
		expect(environnementDe('session', (nom) => (nom === 'JWT_SECRET' ? undefined : CONTENEUR[nom])).map(([n]) => n))
			.not.toContain('JWT_SECRET')
	})

	// RÉVISÉ PAR `CRM-097` T1, non relâché : la liste reste NOMMÉE. `ai` y entre pour la clé du serveur
	// LLM (docs/SPEC-ia.md §11.6) ; toute autre entrée fait rougir ce test et doit se justifier.
	// RÉVISÉ PAR `CRM-073` T2, non relâché : `webhooks` y entre pour ses deux variables de développement
	// (docs/SPEC-webhooks.md §6, §12).
	// RÉVISÉ PAR `CRM-127` T3, non relâché : `mail-connection-test` y entre pour l'adresse et le jeton interne de
	// `mail-sync` (docs/SPEC-mail-subsystem.md §23.4).
	it('seules `session`, `ia`, `webhooks` et `mail-connection-test` ont un environnement propre', () => {
		expect(Object.keys(ENVIRONNEMENT_PROPRE).sort()).toEqual(['ai', 'mail-connection-test', 'session', 'webhooks'])
	})
})

describe('la fonction `ai` (CRM-097)', () => {
	it('reçoit le commun, les quatre variables OLLAMA_* et le simulateur — et rien de session', () => {
		expect(noms(environnementDe('ai', lire))).toEqual(
			['AI_SIMULATOR_HOST', 'OLLAMA_API_KEY', 'OLLAMA_CONTEXT_LENGTH', 'OLLAMA_HOST', 'OLLAMA_MODEL', 'SUPABASE_ANON_KEY', 'SUPABASE_SERVICE_ROLE_KEY', 'SUPABASE_URL'],
		)
		expect(noms(environnementDe('ai', lire))).not.toContain('JWT_SECRET')
	})

	it('la clé du serveur LLM n’atteint aucune autre fonction', () => {
		for (const fonction of ['session', 'example', 'une-fonction-future', '__proto__']) {
			expect(noms(environnementDe(fonction, lire)), fonction).not.toContain('OLLAMA_API_KEY')
		}
	})

	it('seule `ia` a une borne de 150 s ; toute autre garde la borne commune', () => {
		expect(delaiDe('ai')).toBe(150_000)
		for (const fonction of ['session', 'example', 'toString', '__proto__', 'constructor']) {
			expect(delaiDe(fonction), fonction).toBe(DELAI_COMMUN_MS)
		}
	})
})

describe('la fonction `webhooks` (CRM-073)', () => {
	it('reçoit le commun et ses deux variables de développement — ni clé de session ni clé du serveur LLM', () => {
		expect(noms(environnementDe('webhooks', lire))).toEqual(
			['SUPABASE_ANON_KEY', 'SUPABASE_SERVICE_ROLE_KEY', 'SUPABASE_URL', 'WEBHOOKS_ALLOWED_HOSTS', 'WEBHOOKS_DEV_CA_URL'],
		)
	})

	it('ses variables n’atteignent aucune autre fonction ; sa borne de 30 s non plus', () => {
		for (const fonction of ['session', 'ai', 'example', '__proto__']) {
			expect(noms(environnementDe(fonction, lire)), fonction).not.toContain('WEBHOOKS_ALLOWED_HOSTS')
		}
		expect(delaiDe('webhooks')).toBe(30_000)
		expect(delaiDe('example')).toBe(DELAI_COMMUN_MS)
	})
})

describe('la fonction `mail-connection-test` (CRM-127)', () => {
	it('reçoit le commun, l’adresse et le jeton interne de `mail-sync` — ni clé de session ni clé du serveur LLM', () => {
		expect(noms(environnementDe('mail-connection-test', lire))).toEqual(
			['MAIL_SYNC_INTERNAL_TOKEN', 'MAIL_SYNC_URL', 'SUPABASE_ANON_KEY', 'SUPABASE_SERVICE_ROLE_KEY', 'SUPABASE_URL'],
		)
	})

	it('le jeton interne de `mail-sync` n’atteint aucune autre fonction ; sa borne de 45 s non plus', () => {
		for (const fonction of ['session', 'ai', 'webhooks', 'example', 'une-fonction-future', '__proto__']) {
			expect(noms(environnementDe(fonction, lire)), fonction).not.toContain('MAIL_SYNC_INTERNAL_TOKEN')
		}
		expect(delaiDe('mail-connection-test')).toBe(45_000)
		expect(delaiDe('example')).toBe(DELAI_COMMUN_MS)
	})
})
