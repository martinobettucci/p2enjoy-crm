// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : la base décide de l'état « trop volumineux » d'un message, par une requête directe qui contourne l'interface — le service
//           l'écrit, une personne authentifiée ne peut ni le poser ni l'effacer ni l'insérer, l'anonyme rien ; les deux colonnes vont ensemble
// @verifies docs/SPEC-mail-subsystem.md §38.6 (ce que la base garde ; preuve 3 : `PATCH /rest/v1/mail_messages` avec le jeton d'une personne authentifiée → refusé) ; docs/SCHEMA.md « Migration `0215` » ;
//           docs/JOURNAL.md décision 1107 ; CLAUDE.md §10 (un contrôle d'interface n'est jamais suffisant)
//
// TOUT SE MESURE HORS INTERFACE, avec de vrais jetons obtenus par la route de connexion. Le message de la preuve est écrit par la clé de service — le fait du service `mail-sync`, comme en production — puis retiré.

import { expect, test, type APIRequestContext } from '@playwright/test'
import { URL_API, enTetesAnonymes, enTetesAuthentifies, enTetesService, jetonDe } from './jetons'

const WORKSPACE = '5eed0000-0000-4000-8000-000000000001'
const TAILLE_ANNONCEE = 47_185_920
const REFUS = [400, 401, 403, 404]

type Message = { id: string; body_skip_reason: string | null; raw_size_bytes: number | null }

async function lire(request: APIRequestContext, id: string, entetes: Record<string, string>): Promise<Message | undefined> {
	const reponse = await request.get(`${URL_API}/rest/v1/mail_messages?select=id,body_skip_reason,raw_size_bytes&id=eq.${id}`, { headers: entetes })
	expect(reponse.status()).toBe(200)
	return ((await reponse.json()) as Message[])[0]
}

test.describe('un message trop volumineux — la base décide (§38.6)', () => {
	test('le service l’écrit ; aucune personne authentifiée ne pose, n’efface ni n’insère cet état ; l’anonyme rien', async ({ request }) => {
		const rfc822 = `<inc393-api-${Date.now()}@exemple.test>`
		const corps = {
			workspace_id: WORKSPACE,
			rfc822_message_id: rfc822,
			from_address: 'expediteur@exemple.test',
			subject: 'Gros message de la preuve INC-393',
		}
		let id: string | undefined

		try {
			// LE SERVICE écrit un message trop volumineux — les deux colonnes ensemble.
			const insertion = await request.post(`${URL_API}/rest/v1/mail_messages?select=id,body_skip_reason,raw_size_bytes`, {
				headers: { ...enTetesService(), Prefer: 'return=representation' },
				data: { ...corps, body_skip_reason: 'too_large', raw_size_bytes: TAILLE_ANNONCEE },
			})
			expect(insertion.status(), await insertion.text()).toBe(201)
			const [cree] = (await insertion.json()) as Message[]
			id = cree!.id
			expect(cree).toMatchObject({ body_skip_reason: 'too_large', raw_size_bytes: TAILLE_ANNONCEE })

			// LES CONTRAINTES, par la même voie : l'une sans l'autre, une raison inconnue, une taille nulle.
			for (const [nom, donnees] of [
				['la raison sans la taille', { body_skip_reason: 'too_large' }],
				['la taille sans la raison', { raw_size_bytes: 10 }],
				['une raison hors de la liste fermée', { body_skip_reason: 'trop_beau', raw_size_bytes: 10 }],
				['une taille nulle', { body_skip_reason: 'too_large', raw_size_bytes: 0 }],
			] as const) {
				const refus = await request.post(`${URL_API}/rest/v1/mail_messages`, {
					headers: enTetesService(),
					data: { ...corps, rfc822_message_id: `${rfc822}-refus`, ...donnees },
				})
				expect(refus.status(), `${nom} : ${await refus.text()}`).toBe(400)
				expect(await refus.text(), nom).toContain('23514')
			}

			// UNE PERSONNE AUTHENTIFIÉE — la requête directe de la preuve 3 — ne peut rien écrire de cet état.
			const admin = enTetesAuthentifies(await jetonDe('admin@p2enjoy.test'))
			const collegue = enTetesAuthentifies(await jetonDe('bizdev@p2enjoy.test'))
			for (const [qui, entetes] of [['l’administratrice', admin], ['le business developer', collegue]] as const) {
				const poser = await request.patch(`${URL_API}/rest/v1/mail_messages?id=eq.${id}`, {
					headers: { ...entetes, Prefer: 'return=representation' },
					data: { body_skip_reason: null, raw_size_bytes: null },
				})
				expect(REFUS, `${qui} efface l'état : ${poser.status()} ${await poser.text()}`).toContain(poser.status())
				const inserer = await request.post(`${URL_API}/rest/v1/mail_messages`, {
					headers: entetes,
					data: { ...corps, rfc822_message_id: `${rfc822}-auth`, body_skip_reason: 'too_large', raw_size_bytes: 10 },
				})
				expect(REFUS, `${qui} insère un message trop volumineux : ${inserer.status()} ${await inserer.text()}`).toContain(inserer.status())
			}
			// Rien n'a bougé : l'état est celui que le service a écrit.
			expect(await lire(request, id, enTetesService())).toMatchObject({ body_skip_reason: 'too_large', raw_size_bytes: TAILLE_ANNONCEE })

			// L'ANONYME ne lit ni n'écrit.
			const anonyme = await request.patch(`${URL_API}/rest/v1/mail_messages?id=eq.${id}`, {
				headers: enTetesAnonymes(),
				data: { body_skip_reason: null, raw_size_bytes: null },
			})
			expect(REFUS, `l'anonyme : ${anonyme.status()}`).toContain(anonyme.status())
			expect(await lire(request, id, enTetesService())).toMatchObject({ body_skip_reason: 'too_large' })
		} finally {
			if (id !== undefined) await request.delete(`${URL_API}/rest/v1/mail_messages?id=eq.${id}`, { headers: enTetesService() })
		}
	})
})
