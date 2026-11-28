// @verifies CRM-092 (docs/BACKLOG.md) — les trois gestes de la webapp vers l'échangeur de session
// @verifies docs/SPEC-session-sso.md §5.1 (chemin relatif, `apikey`, même origine), §5.4 (corps de
//           succès), §5.5 (refus), §8.2 (ce module), §9.2 (dictionnaire de l'écran) ; décisions 586, 587
// @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §5.5, §9.2 — INC-249, décision 593 :
//           l'attente `attente_administrateur` (espace sans administrateur encore)
// @verifies INC-311 a (docs/BACKLOG.md), docs/SPEC-session-sso.md §8.4 bis, décisions 1017 et 1018 — la prolongation reprise UNE fois sur une
//           perte de transport, jamais sur un refus de la fonction, jamais pour `ouvrir` ni `fermer`
// @verifies docs/JOURNAL.md décision 686 (INC-292) — aucune réponse `204` ; docs/SPEC-edge-functions.md §2 bis

import { describe, expect, it, vi } from 'vitest'
import { CHEMIN_ECHANGEUR, classerRefus, creerEchangeur, lireSession } from './session'

const b64 = (v: unknown) => btoa(JSON.stringify(v)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
const jeton = (charge: Record<string, unknown>) => `${b64({ alg: 'HS256', typ: 'JWT' })}.${b64(charge)}.signature`
const JETON = jeton({ iat: 1_790_180_130, exp: 1_790_180_430 })

const SUCCES = {
	jeton: JETON,
	expire_a: 1_790_180_430,
	identite: { id: '5eed0000-0000-4000-8000-000000000011', adresse: 'admin@exemple.tld', nom: 'Admin' },
}

function repondre(statut: number, corps: unknown = null) {
	return vi.fn(async (_url: RequestInfo | URL, _init?: RequestInit) =>
		new Response(corps === null ? null : JSON.stringify(corps), { status: statut }),
	)
}

describe('lireSession', () => {
	it('lit le corps exact du §5.4, l’adresse devenant l’email de la session, et la durée exp − iat', () => {
		expect(lireSession(SUCCES)).toEqual({
			jeton: JETON,
			expireA: 1_790_180_430,
			dureeS: 300,
			identite: { id: SUCCES.identite.id, email: 'admin@exemple.tld', nom: 'Admin' },
		})
	})

	it.each([
		['sans jeton', { ...SUCCES, jeton: '' }],
		['sans échéance numérique', { ...SUCCES, expire_a: '1790180430' }],
		['sans identité', { ...SUCCES, identite: null }],
		['sans identifiant', { ...SUCCES, identite: { ...SUCCES.identite, id: '' } }],
		['un tableau', [SUCCES]],
		['au jeton sans iat', { ...SUCCES, jeton: jeton({ exp: 1_790_180_430 }) }],
		['au jeton illisible', { ...SUCCES, jeton: 'pas.un-jwt.lisible' }],
		['échu avant son émission', { ...SUCCES, jeton: jeton({ iat: 1_790_180_500 }) }],
	])('refuse un corps %s', (_cas, corps) => {
		expect(lireSession(corps)).toBeNull()
	})
})

describe('classerRefus', () => {
	it.each([
		['adresse_non_verifiee'],
		['attente_verification'],
		['attente_espace'],
		['attente_administrateur'],
	] as const)('rend l’attente %s avec son adresse', (code) => {
		expect(classerRefus('ouvrir', 403, { erreur: code, adresse: 'a@b.tld' })).toEqual({ ok: false, nature: code, adresse: 'a@b.tld' })
	})

	it('ne rend pas une attente sans adresse : la réponse n’est pas conforme', () => {
		expect(classerRefus('ouvrir', 403, { erreur: 'attente_espace' })).toEqual({ ok: false, nature: 'sso_echec' })
	})

	it('distingue le jeton refusé à l’ouverture (échec) et à la prolongation (fin de session)', () => {
		expect(classerRefus('ouvrir', 401, { erreur: 'jeton_refuse' })).toEqual({ ok: false, nature: 'sso_echec' })
		expect(classerRefus('prolonger', 401, { erreur: 'jeton_refuse' })).toEqual({ ok: false, nature: 'session_expiree' })
	})

	it.each([
		[401, { erreur: 'session_absente' }, 'sso_echec'],
		[401, { erreur: 'session_expiree' }, 'session_expiree'],
		[502, { erreur: 'sso_injoignable' }, 'reseau'],
		[502, { erreur: 'service_indisponible' }, 'reseau'],
		[400, { erreur: 'requete_invalide' }, 'sso_echec'],
		[404, { erreur: 'geste_inconnu' }, 'sso_echec'],
		[405, { erreur: 'methode' }, 'sso_echec'],
		[503, null, 'reseau'],
		[418, { erreur: 'inconnu', message: 'jamais lu' }, 'sso_echec'],
	])('%i %j → %s', (statut, corps, nature) => {
		expect(classerRefus('prolonger', statut, corps)).toEqual({ ok: false, nature })
	})
})

describe('creerEchangeur', () => {
	it('ouvre par un chemin RELATIF, avec l’apikey, le corps exact et le cookie de même origine', async () => {
		const requete = repondre(200, SUCCES)
		const issue = await creerEchangeur({ cleAnonyme: 'cle-anonyme', requete }).ouvrir('le-code', 'le-verificateur', 'https://crm.tld/auth/retour')
		expect(issue).toEqual({ ok: true, session: lireSession(SUCCES) })
		const [url, init] = requete.mock.calls[0] ?? []
		expect(url).toBe(`${CHEMIN_ECHANGEUR}/ouvrir`)
		expect(CHEMIN_ECHANGEUR).toBe('/functions/v1/session')
		expect(init).toMatchObject({ method: 'POST', credentials: 'same-origin', cache: 'no-store' })
		expect(init?.headers).toEqual({ apikey: 'cle-anonyme', 'content-type': 'application/json' })
		expect(JSON.parse(String(init?.body))).toEqual({
			code: 'le-code',
			verificateur: 'le-verificateur',
			redirect_uri: 'https://crm.tld/auth/retour',
		})
	})

	it('prolonge sans corps : seule la poignée du cookie désigne la session', async () => {
		const requete = repondre(200, SUCCES)
		expect((await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).ok).toBe(true)
		const [url, init] = requete.mock.calls[0] ?? []
		expect(url).toBe('/functions/v1/session/prolonger')
		expect(init?.body).toBeUndefined()
		expect(init?.headers).toEqual({ apikey: 'k' })
		expect(init?.credentials).toBe('same-origin')
	})

	it('lit « absente » à la prolongation comme l’absence de session, sans rien d’un refus (décisions 587, 686)', async () => {
		const requete = repondre(200, { session: 'absente' })
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).toEqual({ ok: false, nature: 'session_absente' })
	})

	it('lit encore l’ancien 204 comme l’absence de session, le temps que fonctions et webapp soient livrées ensemble (décision 686)', async () => {
		const requete = repondre(204)
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).toEqual({ ok: false, nature: 'session_absente' })
	})

	it('rend le refus nommé de l’échangeur', async () => {
		const requete = repondre(403, { erreur: 'attente_verification', adresse: 'attendu@exemple.tld' })
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).ouvrir('c', 'v', 'https://crm.tld/auth/retour')).toEqual({
			ok: false,
			nature: 'attente_verification',
			adresse: 'attendu@exemple.tld',
		})
	})

	it('rend « réseau » sur une panne, et « échec » sur un succès au corps non conforme', async () => {
		const panne = vi.fn(async () => Promise.reject(new TypeError('Failed to fetch')))
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: panne }).prolonger()).toEqual({ ok: false, nature: 'reseau' })
		const illisible = vi.fn(async () => new Response('pas du json', { status: 200 }))
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: illisible }).prolonger()).toEqual({ ok: false, nature: 'sso_echec' })
	})

	it('ferme sur « fermee », ou sur l’ancien 204, et dit l’échec autrement (décision 686)', async () => {
		const ferme = repondre(200, { session: 'fermee' })
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: ferme }).fermer()).toEqual({ ok: true })
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: repondre(204) }).fermer()).toEqual({ ok: true })
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: repondre(200, SUCCES) }).fermer()).toEqual({ ok: false, nature: 'reseau' })
		expect(ferme.mock.calls[0]?.[0]).toBe('/functions/v1/session/fermer')
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: repondre(502, { erreur: 'service_indisponible' }) }).fermer()).toEqual({
			ok: false,
			nature: 'reseau',
		})
		const panne = vi.fn(async () => Promise.reject(new TypeError('Failed to fetch')))
		expect(await creerEchangeur({ cleAnonyme: 'k', requete: panne }).fermer()).toEqual({ ok: false, nature: 'reseau' })
	})
})

describe('INC-311 a — la prolongation est reprise une fois sur une perte de transport (docs/SPEC-session-sso.md §8.4 bis)', () => {
	/** Un `fetch` qui rend, dans l'ordre, les réponses données (ou rejette), et compte ses appels. */
	function sequence(...issues: ReadonlyArray<() => Promise<Response>>) {
		const appels = vi.fn(async (_url: RequestInfo | URL, _init?: RequestInit) => {
			const suivante = issues[Math.min(appels.mock.calls.length - 1, issues.length - 1)]
			if (suivante === undefined) throw new Error('aucune issue prévue')
			return suivante()
		})
		return appels
	}
	const vide503 = () => Promise.resolve(new Response(null, { status: 503 }))
	const succes = () => Promise.resolve(new Response(JSON.stringify(SUCCES), { status: 200 }))
	const json = (statut: number, corps: unknown) => () => Promise.resolve(new Response(JSON.stringify(corps), { status: statut }))
	const panne = () => Promise.reject(new TypeError('Failed to fetch'))

	it('un 503 vide puis un 200 rendent la session, en DEUX appels', async () => {
		const requete = sequence(vide503, succes)
		expect((await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).ok).toBe(true)
		expect(requete).toHaveBeenCalledTimes(2)
	})

	it('un 503 vide deux fois rend « réseau », en DEUX appels exactement — une seule reprise', async () => {
		const requete = sequence(vide503, vide503, vide503)
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).toEqual({ ok: false, nature: 'reseau' })
		expect(requete).toHaveBeenCalledTimes(2)
	})

	it('502 et 504 au corps vide sont repris de même', async () => {
		for (const statut of [502, 504]) {
			const requete = sequence(() => Promise.resolve(new Response(null, { status: statut })), succes)
			expect((await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).ok).toBe(true)
			expect(requete).toHaveBeenCalledTimes(2)
		}
	})

	it('une exception réseau puis un 200 rendent la session', async () => {
		const requete = sequence(panne, succes)
		expect((await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).ok).toBe(true)
		expect(requete).toHaveBeenCalledTimes(2)
	})

	it('un refus de la fonction (503 portant `erreur`) n’est PAS repris : la fonction a répondu', async () => {
		const requete = sequence(json(503, { erreur: 'service_indisponible' }), succes)
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).toEqual({ ok: false, nature: 'reseau' })
		expect(requete).toHaveBeenCalledTimes(1)
	})

	it('`session_expiree` et `jeton_refuse` ne sont pas repris', async () => {
		for (const erreur of ['session_expiree', 'jeton_refuse']) {
			const requete = sequence(json(401, { erreur }), succes)
			expect((await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).ok).toBe(false)
			expect(requete).toHaveBeenCalledTimes(1)
		}
	})

	it('un 200 « absente » n’est pas repris', async () => {
		const requete = sequence(json(200, { session: 'absente' }), succes)
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).prolonger()).toEqual({ ok: false, nature: 'session_absente' })
		expect(requete).toHaveBeenCalledTimes(1)
	})

	it('`ouvrir` n’est jamais repris : le code d’autorisation est à usage unique', async () => {
		const requete = sequence(vide503, succes)
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).ouvrir('c', 'v', 'https://crm.tld/auth/retour')).toEqual({ ok: false, nature: 'reseau' })
		expect(requete).toHaveBeenCalledTimes(1)
	})

	it('`fermer` n’est jamais repris', async () => {
		const requete = sequence(vide503, json(200, { session: 'fermee' }))
		expect(await creerEchangeur({ cleAnonyme: 'k', requete }).fermer()).toEqual({ ok: false, nature: 'reseau' })
		expect(requete).toHaveBeenCalledTimes(1)
	})
})
