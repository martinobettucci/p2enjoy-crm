// @verifies CRM-052 (docs/BACKLOG.md) — comptes entrants IMAP, contrat d'API
// @verifies docs/SPEC-mail-subsystem.md §13.3 (le chemin d'écriture est unique), §13.4 (qui lit
//           quoi), §13.5 (la seule voie de sortie d'un secret), §13.7 (last_error est un code)
// @verifies docs/SPEC-permissions-rls.md §7, preuves de refus n° 6, n° 7 et n° 11
// @verifies docs/JOURNAL.md décision 316 ; CLAUDE.md §10 (toute règle se prouve hors interface)
// @verifies INC-390 (docs/BACKLOG.md « Correctifs — INC-390, INC-391 et INC-392 ») — le scénario du mot de passe réécrit rend la boîte système dans l'ÉTAT où il l'a prise, `pending` compris ;
//           docs/SPEC-test-harness.md §3.28 (b) ; docs/INCONSISTENCY_REPORT.md INC-390 ; docs/JOURNAL.md décision 1099
//
// CE FICHIER MESURE CE QUE LA PILE CONSENT, AVEC LES JETONS RÉELS DES TROIS COMPTES.
//
// Les preuves n° 6 et n° 7 étaient **figées comme non satisfaisables** depuis `CRM-013` et
// `CRM-014` : la table n'existait pas. Elles deviennent ici des mesures, sur des lignes que le
// seed a posées par le véritable chemin d'écriture.
//
// AUCUNE ÉCRITURE N'EST LAISSÉE DERRIÈRE. Les scénarios qui créent un compte l'écrivent dans un
// second workspace jetable, détruit en fin de fichier — le seed doit être rendu tel qu'il a été
// reçu, leçon d'INC-061.

import { expect, test } from '@playwright/test'
import {
	CLE_ANONYME,
	MOT_DE_PASSE_SEED,
	URL_API,
	enTetesAnonymes,
	enTetesAuthentifies,
	enTetesService,
	jetonDe,
} from './jetons'

const WORKSPACE = '5eed0000-0000-4000-8000-000000000001'
// Révisé le 2026-11-21 (`CRM-161` T2.b, docs/SPEC-seed.md §55, décision 51) : le seed porte un second espace, « Studio Lumen »,
// avec sa propre boîte système, et Camille l'administre ; chaque lecture de comptes qui en compte, ou de « la » boîte
// système (`owner_id=is.null`), nomme l'espace du seed.
const CAMILLE = '5eed0000-0000-4000-8000-000000000011'
const DRISS = '5eed0000-0000-4000-8000-000000000012'
const FARIDA = '5eed0000-0000-4000-8000-000000000013'

type CompteLu = {
	readonly id: string
	readonly label: string
	readonly owner_id: string | null
	readonly status: string
	readonly last_error: string | null
}

test.describe('comptes entrants IMAP — ce que la pile consent', () => {
	test('l’administratrice voit les TROIS comptes du seed, la système comprise', async ({ request }) => {
		const jeton = await jetonDe('admin@p2enjoy.test')
		const reponse = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&select=id,label,owner_id,status,last_error&order=label`,
			{ headers: enTetesAuthentifies(jeton) },
		)

		expect(reponse.status()).toBe(200)
		const lignes = (await reponse.json()) as CompteLu[]
		expect(lignes).toHaveLength(3)
		expect(lignes.filter((ligne) => ligne.owner_id === null)).toHaveLength(1)
	})

	// PREUVE DE REFUS N° 7, et elle n'est plus figée : « lecture du compte mail d'un autre
	// utilisateur » rend ZÉRO LIGNE, pas une erreur. Les deux formes sont distinctes, et un test
	// qui vérifierait seulement l'absence d'erreur ne prouverait rien.
	test('REFUS N° 7 : un membre ne voit QUE sa boîte, ni la système, ni celle d’un collègue', async ({
		request,
	}) => {
		const jeton = await jetonDe('bizdev@p2enjoy.test')
		const reponse = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?select=id,label,owner_id,status,last_error`,
			{ headers: enTetesAuthentifies(jeton) },
		)

		expect(reponse.status()).toBe(200)
		const lignes = (await reponse.json()) as CompteLu[]
		expect(lignes).toHaveLength(1)
		expect(lignes[0]?.owner_id).toBe(DRISS)

		// La contre-épreuve : le compte de Camille EXISTE, et la clé de service le voit. Sans
		// elle, « zéro ligne » prouverait aussi bien la RLS qu'une table vide (décision 50).
		const parService = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?owner_id=eq.${CAMILLE}&select=id`,
			{ headers: enTetesService() },
		)
		expect((await parService.json()) as unknown[]).toHaveLength(1)
	})

	test('un membre sans boîte lit une liste VIDE, et ce n’est pas un refus', async ({ request }) => {
		const jeton = await jetonDe('viewer@p2enjoy.test')
		const reponse = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?select=id`, {
			headers: enTetesAuthentifies(jeton),
		})

		expect(reponse.status()).toBe(200)
		expect((await reponse.json()) as unknown[]).toHaveLength(0)
		void FARIDA
	})

	// PREUVE DE REFUS N° 6, mesurée sur une ligne que l'appelant lit PAR AILLEURS : sans cela, le
	// refus prouverait qu'il ne voit pas la ligne, non que la colonne est fermée.
	test('REFUS N° 6 : `secret_id` est illisible, même sur une ligne que l’on voit', async ({
		request,
	}) => {
		const jeton = await jetonDe('bizdev@p2enjoy.test')

		const visible = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?select=id,imap_username`,
			{ headers: enTetesAuthentifies(jeton) },
		)
		expect(visible.status()).toBe(200)
		expect((await visible.json()) as unknown[]).toHaveLength(1)

		const refuse = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?select=secret_id`, {
			headers: enTetesAuthentifies(jeton),
		})
		expect(refuse.status()).toBe(403)
		expect(await refuse.text()).toContain('42501')
	})

	test('REFUS N° 11 : un anonyme ne lit RIEN de cette table', async ({ request }) => {
		const reponse = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?select=id`, {
			headers: enTetesAnonymes(),
		})

		// La table est réellement peuplée — trois lignes —, donc « rien » est bien un refus et non
		// une table vide.
		expect([401, 403]).toContain(reponse.status())
	})

	test('aucune écriture directe : `INSERT`, `PATCH` et `DELETE` sont refusés', async ({ request }) => {
		const jeton = await jetonDe('admin@p2enjoy.test')
		const entetes = enTetesAuthentifies(jeton)

		const insertion = await request.post(`${URL_API}/rest/v1/mail_inbound_accounts`, {
			headers: entetes,
			data: {
				workspace_id: WORKSPACE,
				label: 'Boîte forgée',
				imap_host: 'stalwart',
				imap_port: 143,
				imap_security: 'none',
				imap_username: 'forge@crm.p2enjoy.test',
			},
		})
		expect(insertion.status()).toBe(403)

		const majDirecte = await request.patch(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null`,
			{ headers: entetes, data: { status: 'ok' } },
		)
		expect(majDirecte.status()).toBe(403)

		const suppression = await request.delete(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null`,
			{ headers: entetes },
		)
		expect(suppression.status()).toBe(403)
	})

	// LA SEULE VOIE DE SORTIE D'UN MOT DE PASSE, éprouvée dans les DEUX sens.
	test('la fonction qui déchiffre est refusée à un membre, et à un anonyme', async ({ request }) => {
		const jeton = await jetonDe('admin@p2enjoy.test')
		const compte = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=id`,
			{ headers: enTetesAuthentifies(jeton) },
		)
		const [systeme] = (await compte.json()) as { id: string }[]
		expect(systeme?.id).toBeDefined()

		for (const entetes of [enTetesAuthentifies(jeton), enTetesAnonymes()]) {
			const refus = await request.post(
				`${URL_API}/rest/v1/rpc/mail_inbound_account_credentials`,
				{ headers: entetes, data: { p_account_id: systeme?.id } },
			)
			expect([401, 403, 404]).toContain(refus.status())
		}

		const parService = await request.post(
			`${URL_API}/rest/v1/rpc/mail_inbound_account_credentials`,
			{ headers: enTetesService(), data: { p_account_id: systeme?.id } },
		)
		expect(parService.status()).toBe(200)
		const [identifiants] = (await parService.json()) as { password: string }[]
		// Le mot de passe revient EN CLAIR au service : Vault a fait l'aller-retour, et c'est
		// exactement ce que le chiffrement doit permettre à qui de droit.
		expect(identifiants?.password).toBe(MOT_DE_PASSE_SEED)
	})

	test('l’écriture du verdict est réservée au service : un membre ne peut pas se déclarer `ok`', async ({
		request,
	}) => {
		const jeton = await jetonDe('admin@p2enjoy.test')
		const refus = await request.post(
			`${URL_API}/rest/v1/rpc/mail_inbound_account_record_check`,
			{
				headers: enTetesAuthentifies(jeton),
				data: { p_account_id: WORKSPACE, p_status: 'ok', p_error: null },
			},
		)
		expect([401, 403, 404]).toContain(refus.status())
	})

	// LE CHEMIN D'ÉCRITURE, ET SES REFUS. Le second workspace est jetable : le seed n'est jamais
	// touché.
	test('le chemin d’écriture applique le droit, et ne rend jamais `secret_id`', async ({ request }) => {
		const jetonAdmin = await jetonDe('admin@p2enjoy.test')
		const jetonDriss = await jetonDe('bizdev@p2enjoy.test')

		// Driss ne peut ni configurer la boîte système, ni celle de Camille.
		for (const proprietaire of [null, CAMILLE]) {
			const refus = await request.post(`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`, {
				headers: enTetesAuthentifies(jetonDriss),
				data: {
					p_workspace_id: WORKSPACE,
					p_label: 'Tentative',
					p_imap_host: 'stalwart',
					p_imap_port: 143,
					p_imap_security: 'none',
					p_imap_username: 'tentative@crm.p2enjoy.test',
					p_password: 'peu-importe',
					p_owner_id: proprietaire,
				},
			})
			expect(refus.status()).toBe(403)
			expect(await refus.text()).toContain('forbidden')
		}

		// Le rejeu du geste légitime de l'administratrice ne duplique rien et ne perd pas le
		// secret : c'est le contrat de convergence du §13.8.
		const avant = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=id,secret_id`,
			{ headers: enTetesService() },
		)
		const [systemeAvant] = (await avant.json()) as { id: string; secret_id: string }[]

		const rejeu = await request.post(`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`, {
			headers: enTetesAuthentifies(jetonAdmin),
			data: {
				p_workspace_id: WORKSPACE,
				p_label: 'Boîte système du workspace',
				p_imap_host: 'stalwart',
				p_imap_port: 143,
				p_imap_security: 'none',
				p_imap_username: 'systeme@crm.p2enjoy.test',
				p_password: null,
			},
		})
		expect(rejeu.status()).toBe(200)
		// La valeur de retour est l'identifiant du COMPTE, jamais celui du secret.
		expect(await rejeu.json()).toBe(systemeAvant?.id)

		const apres = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=id,secret_id`,
			{ headers: enTetesService() },
		)
		const lignes = (await apres.json()) as { id: string; secret_id: string }[]
		expect(lignes).toHaveLength(1)
		expect(lignes[0]?.secret_id).toBe(systemeAvant?.secret_id)
	})

	test('un mot de passe fourni RÉÉCRIT le secret sans changer sa référence', async ({ request }) => {
		const jetonAdmin = await jetonDe('admin@p2enjoy.test')
		const avant = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=id,secret_id,status,last_error,last_checked_at`,
			{ headers: enTetesService() },
		)
		const [systeme] = (await avant.json()) as {
			id: string
			secret_id: string
			status: string
			last_error: string | null
			last_checked_at: string | null
		}[]

		try {
			const remplacement = await request.post(
				`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`,
				{
					headers: enTetesAuthentifies(jetonAdmin),
					data: {
						p_workspace_id: WORKSPACE,
						p_label: 'Boîte système du workspace',
						p_imap_host: 'stalwart',
						p_imap_port: 143,
						p_imap_security: 'none',
						p_imap_username: 'systeme@crm.p2enjoy.test',
						p_password: 'mot-de-passe-provisoire',
					},
				},
			)
			expect(remplacement.status()).toBe(200)

			const relu = await request.post(
				`${URL_API}/rest/v1/rpc/mail_inbound_account_credentials`,
				{ headers: enTetesService(), data: { p_account_id: systeme?.id } },
			)
			const [identifiants] = (await relu.json()) as { password: string }[]
			expect(identifiants?.password).toBe('mot-de-passe-provisoire')

			// `vault.update_secret` conserve la référence : sans cela, chaque changement de mot de
			// passe orphelinerait une ligne de `vault.secrets`.
			const apres = await request.get(
				`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=secret_id,status`,
				{ headers: enTetesService() },
			)
			const [ligne] = (await apres.json()) as { secret_id: string; status: string }[]
			expect(ligne?.secret_id).toBe(systeme?.secret_id)
			// Changer le mot de passe REMET l'état à `pending` : un `ok` obtenu avec l'ancien
			// secret ne dit rien du nouveau, et le laisser afficherait une certitude périmée.
			expect(ligne?.status).toBe('pending')
		} finally {
			// Le seed est rendu tel qu'il a été reçu — leçon d'INC-061.
			await request.post(`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`, {
				headers: enTetesAuthentifies(jetonAdmin),
				data: {
					p_workspace_id: WORKSPACE,
					p_label: 'Boîte système du workspace',
					p_imap_host: 'stalwart',
					p_imap_port: 143,
					p_imap_security: 'none',
					p_imap_username: 'systeme@crm.p2enjoy.test',
					p_password: MOT_DE_PASSE_SEED,
				},
			})
			// INC-390 — rendre le mot de passe remet `pending` (le même appel) : l'ÉTAT d'avant est rendu à son tour, par la clé de service, comme `tester-connexion.spec.ts` (leçon d'INC-061).
			await request.patch(`${URL_API}/rest/v1/mail_inbound_accounts?id=eq.${systeme?.id}`, {
				headers: { ...enTetesService(), prefer: 'return=minimal' },
				data: { status: systeme?.status, last_error: systeme?.last_error, last_checked_at: systeme?.last_checked_at },
			})
		}

		// INC-390 — LE SEED EST RENDU, ÉTAT COMPRIS. Rendre le mot de passe ne rend pas l'état : le même appel remet `pending` (§13, plus haut). La boîte système restait donc `pending` jusqu'au tick
		// suivant de la veille, et `demarrage.spec.ts` — qui compte les boîtes `ok` — courait contre elle (rouge 6 fois sur 6, mesuré). La relecture suit le `finally` : elle ne s'exécute que si le scénario a abouti.
		const rendue = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?id=eq.${systeme?.id}&select=status,last_error`,
			{ headers: enTetesService() },
		)
		expect(await rendue.json(), 'la boîte système est rendue dans l’état où elle a été prise (INC-390)').toEqual([
			{ status: systeme?.status, last_error: systeme?.last_error },
		])
	})

	// ---------------------------------------------------------------------------------------
	// CE QUE `CRM-088` EXERCE DEPUIS SON ÉCRAN, mesuré ici hors interface — §21.6.
	//
	// L'écran de configuration n'ouvre aucune politique : il appelle exactement cette fonction.
	// Les deux scénarios ci-dessous fixent ce que la base consent à une LECTRICE, c'est-à-dire au
	// profil le moins doté du seed — et c'est lui qui décide de la forme de l'écran (§21.4 : le
	// sélecteur de boîte visée n'est jamais restreint selon le rôle).
	// ---------------------------------------------------------------------------------------

	test('CRM-088 : une lectrice configure SA PROPRE boîte, et la base l’accepte', async ({
		request,
	}) => {
		const jeton = await jetonDe('viewer@p2enjoy.test')

		// Farida n'a pas de boîte au seed (§13.8), et c'est précisément le cas utile : l'écran doit
		// pouvoir en créer une pour un membre qui n'en a aucune.
		const avant = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?owner_id=eq.${FARIDA}&select=id`,
			{ headers: enTetesService() },
		)
		expect((await avant.json()) as unknown[]).toHaveLength(0)

		try {
			const creation = await request.post(
				`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`,
				{
					headers: enTetesAuthentifies(jeton),
					data: {
						p_workspace_id: WORKSPACE,
						p_label: 'Boîte de Farida Nowak',
						p_imap_host: 'stalwart',
						p_imap_port: 143,
						p_imap_security: 'none',
						p_imap_username: 'viewer@p2enjoy.test',
						p_password: MOT_DE_PASSE_SEED,
						p_owner_id: FARIDA,
					},
				},
			)
			expect(creation.status()).toBe(200)
			const idCompte = (await creation.json()) as string
			expect(typeof idCompte).toBe('string')

			// Elle LIT ensuite sa boîte, et elle seule — la RLS du §13.4 n'a pas bougé.
			const relu = await request.get(
				`${URL_API}/rest/v1/mail_inbound_accounts?select=id,label,owner_id,status`,
				{ headers: enTetesAuthentifies(jeton) },
			)
			const lignes = (await relu.json()) as CompteLu[]
			expect(lignes).toHaveLength(1)
			expect(lignes[0]?.owner_id).toBe(FARIDA)
			// Une boîte neuve naît `pending` : aucun test de connexion n'a eu lieu, et l'écran
			// n'en déclenche aucun (§21.9).
			expect(lignes[0]?.status).toBe('pending')
		} finally {
			// Le seed est rendu tel qu'il a été reçu — leçon d'INC-061. La ligne part ; son secret
			// Vault reste orphelin et sera REPRIS au prochain passage, jamais dupliqué (§13.8, la
			// contrainte d'unicité de `vault.secrets.name`). Les contrôles de
			// `scripts/verify-mail-inbound.sh` joignent `secret_id` : un orphelin n'y entre pas.
			await request.delete(`${URL_API}/rest/v1/mail_inbound_accounts?owner_id=eq.${FARIDA}`, {
				headers: enTetesService(),
			})
		}

		const apres = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&select=id`,
			{ headers: enTetesService() },
		)
		expect((await apres.json()) as unknown[]).toHaveLength(3)
	})

	test('CRM-088 : la même lectrice se voit refuser la boîte SYSTÈME', async ({ request }) => {
		const jeton = await jetonDe('viewer@p2enjoy.test')

		const refus = await request.post(`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`, {
			headers: enTetesAuthentifies(jeton),
			data: {
				p_workspace_id: WORKSPACE,
				p_label: 'Tentative sur la boîte système',
				p_imap_host: 'stalwart',
				p_imap_port: 143,
				p_imap_security: 'none',
				p_imap_username: 'systeme@crm.p2enjoy.test',
				p_password: 'peu-importe',
			},
		})

		expect(refus.status()).toBe(403)
		expect(await refus.text()).toContain('forbidden')

		// CONTRE-ÉPREUVE : la boîte système n'a pas bougé. Sans elle, `403` prouverait le code de
		// retour, pas l'absence d'écriture.
		const systeme = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=label`,
			{ headers: enTetesService() },
		)
		expect(((await systeme.json()) as { label: string }[])[0]?.label).toBe(
			'Boîte système du workspace',
		)
	})

	// LE REFUS DE CONTRAINTE DIVULGUE `secret_id` — INC-193, mesuré le 2026-08-20. Ce scénario
	// CONSIGNE le comportement plutôt que de le corriger (`CLAUDE.md` §18) : il devient rouge le
	// jour où l'arbitrage sera rendu et la divulgation fermée, ce qui est exactement ce qu'on
	// attend de lui. Il prouve aussi le motif de la règle du §21.7 : l'écran ne recopie jamais ce
	// corps d'erreur.
	test('CRM-088 / INC-193 : le corps d’un refus de contrainte porte la ligne entière', async ({
		request,
	}) => {
		const jeton = await jetonDe('admin@p2enjoy.test')

		const refus = await request.post(`${URL_API}/rest/v1/rpc/upsert_mail_inbound_account`, {
			headers: enTetesAuthentifies(jeton),
			data: {
				p_workspace_id: WORKSPACE,
				p_label: 'Boîte système du workspace',
				p_imap_host: 'stalwart',
				p_imap_port: 70000,
				p_imap_security: 'none',
				p_imap_username: 'systeme@crm.p2enjoy.test',
			},
		})

		expect(refus.status()).toBe(400)
		const corps = (await refus.json()) as { code: string; details: string | null }
		expect(corps.code).toBe('23514')

		const parService = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?workspace_id=eq.${WORKSPACE}&owner_id=is.null&select=secret_id`,
			{ headers: enTetesService() },
		)
		const [ligne] = (await parService.json()) as { secret_id: string }[]
		// La référence du secret — révoquée en lecture à `authenticated` (preuve de refus n° 6) —
		// se lit pourtant dans le corps du refus rendu à ce même appelant.
		expect(corps.details).toContain(ligne?.secret_id ?? 'référence introuvable')

		// Le chemin normal, lui, reste bien fermé : c'est ce qui fait de la ligne au-dessus un
		// SECOND chemin, et non une révocation qui n'aurait jamais fonctionné.
		const direct = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?select=secret_id`,
			{ headers: enTetesAuthentifies(jeton) },
		)
		expect(direct.status()).toBe(403)
	})

	test('la clé anonyme employée ici n’est pas la clé de service', async () => {
		// Sans cette garde, les contre-épreuves « par le service » pourraient mesurer exactement ce
		// que mesure l'appelant refusé, et l'ensemble du fichier deviendrait tautologique.
		expect(enTetesService()['apikey']).not.toBe(CLE_ANONYME)
	})
})
