// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : un message annoncé au-dessus de `MAIL_MAX_MESSAGE_MB` ne fait plus tuer le service par le noyau — il s'enregistre « trop volumineux »
//           sur ses seuls en-têtes, sa taille annoncée écrite, et n'est plus relu ; un message sous la borne, dans la même boîte, s'analyse normalement
// @verifies docs/SPEC-mail-subsystem.md §38.11 (preuve 4 : E2E `mail`, vraie Stalwart, vrai service, exemplaire JETABLE sous un plafond de mémoire abaissé) ; §38.5 (en-têtes seuls, UID relevé) ; §38.6 ;
//           §12.6 (règle 3 : l'exemplaire jetable, le service partagé arrêté) ; docs/JOURNAL.md décision 1107 ; CLAUDE.md §8 (le vrai chemin : SMTP, puis la relève du vrai service) et §18 (rouge d'abord)
//
// LE ROUGE EST CELUI DE LA PRODUCTION POSSIBLE (§38.1) : sur l'image d'AVANT `INC-393`, la relève rapatrie le message en entier et l'analyse en mémoire — ≈ dix fois sa taille — ; sous le plafond abaissé de l'exemplaire,
// le noyau tue le service (`OOMKilled`, code 137). Sur l'image corrigée, la taille annoncée (`RFC822.SIZE`, lue avant tout corps) dépasse la borne de l'exemplaire (1 Mio) : seuls les en-têtes sont lus.
//
// Les messages naissent du VRAI chemin — un courrier envoyé par SMTP authentifié —, jamais d'une ligne fabriquée en base. Le service partagé est arrêté le temps de la relève, pour qu'aucune relève de sa veille
// ne prenne le courrier avec la borne de 40 Mio (la règle 3 du §12.6). Les valeurs du plafond (128 Mio) et du message (douze Mio en base 64) sont celles de la mesure de l'écriture du code : voir `[mesure]` dans la sortie.

import { expect, test } from '@playwright/test'
import { urlApi } from '../env'
import { enTetesService } from '../api/jetons'
import { etatDeLExemplaire, envoyer, pointeDeMemoireMio, releverLeCompte, remplacerParUnExemplairePlafonne, rendreLeService, tailleAnnoncee } from './exemplaire-plafonne'
import { instantaneDesBoites, rendreLesBoites, type Boite } from './menage'

const URL_API = urlApi()
const BOITE: Boite = { adresse: 'bizdev@p2enjoy.test', motDePasse: 'SeedDev2026Local' }
const PLAFOND = '128m'
const BORNE_MIO = '1'
/** Neuf Mio d'octets aléatoires : douze Mio en base 64 — l'analyse d'avant en demande ≈ 110 Mio, plus le socle du service, bien au-delà de 128 Mio. */
const PIECE_GROSSE_OCTETS = 9 * 1024 * 1024

type Message = {
	id: string
	subject: string
	from_address: string
	body_text: string | null
	body_html: string | null
	body_skip_reason: string | null
	raw_size_bytes: number | null
	mail_attachments: { id: string }[]
}

test('un message annoncé au-dessus de la borne ne tue pas le service : trop volumineux sur ses en-têtes, jamais relu ; un message ordinaire s’analyse', async ({ request }) => {
	test.setTimeout(600_000)
	const horodatage = Date.now()
	const sujetGros = `inc393-gros-${horodatage}`
	const sujetPetit = `inc393-petit-${horodatage}`
	const debut = new Date().toISOString()
	const avant = await instantaneDesBoites([BOITE])
	const comptes = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?select=id&imap_username=eq.${BOITE.adresse}`, { headers: enTetesService() })
	const [ligneCompte] = (await comptes.json()) as { id: string }[]
	expect(ligneCompte, `le compte entrant de ${BOITE.adresse}`).toBeDefined()
	const compte = ligneCompte!.id

	try {
		remplacerParUnExemplairePlafonne({ plafond: PLAFOND, borneMio: BORNE_MIO })
		try {
			envoyer(BOITE, sujetGros, { pieceOctets: PIECE_GROSSE_OCTETS })
			envoyer(BOITE, sujetPetit, { pieceOctets: 10 * 1024 })
			const annoncee = tailleAnnoncee(BOITE, sujetGros)
			expect(annoncee, 'le message de la preuve dépasse la borne de l’exemplaire').toBeGreaterThan(Number(BORNE_MIO) * 1024 * 1024)

			const premiere = releverLeCompte(compte)
			const etat = etatDeLExemplaire()
			console.log(`[mesure] message annoncé ${(annoncee / 1024 / 1024).toFixed(1)} Mio, plafond ${PLAFOND}, borne ${BORNE_MIO} Mio : mémoire de pointe de l'exemplaire = ${pointeDeMemoireMio() ?? 'non rendue par le noyau'} Mio, relève = ${JSON.stringify(premiere)}`)

			// ROUGE sur l'image d'avant : le noyau tue le service (137), la relève ne répond jamais.
			expect(etat.oomKilled, `le noyau a tué le service sous ${PLAFOND} (code ${etat.code}) : le message était rapatrié et analysé en entier — relève : ${JSON.stringify(premiere)}`).toBe(false)
			expect(etat.enCours && etat.redemarrages === 0, `le service tourne, sans redémarrage : ${JSON.stringify(etat)}`).toBe(true)
			expect(premiere.erreur, `la relève a répondu : ${JSON.stringify(premiere)}`).toBeUndefined()
			expect(premiere.messages_too_large, 'la relève dit combien de messages elle a enregistrés trop volumineux').toBe(1)

			const lire = async (sujet: string): Promise<Message | undefined> => {
				const reponse = await request.get(
					`${URL_API}/rest/v1/mail_messages?select=id,subject,from_address,body_text,body_html,body_skip_reason,raw_size_bytes,mail_attachments(id)&subject=eq.${sujet}`,
					{ headers: enTetesService() },
				)
				expect(reponse.status()).toBe(200)
				return ((await reponse.json()) as Message[])[0]
			}

			// LE MESSAGE TROP VOLUMINEUX : les en-têtes, la raison, la taille annoncée ; ni corps ni pièce.
			const gros = await lire(sujetGros)
			expect(gros, 'le message trop volumineux est enregistré, jamais perdu en silence').toBeDefined()
			expect(gros).toMatchObject({ subject: sujetGros, from_address: BOITE.adresse, body_skip_reason: 'too_large', raw_size_bytes: annoncee, body_text: null, body_html: null })
			expect(gros!.mail_attachments, 'aucune pièce n’est posée').toEqual([])

			// LE MESSAGE ORDINAIRE, dans la même boîte : analysé comme avant, pièce comprise.
			const petit = await lire(sujetPetit)
			expect(petit, 'le message ordinaire est enregistré').toBeDefined()
			expect(petit).toMatchObject({ body_skip_reason: null, raw_size_bytes: null })
			expect(petit!.body_text).toContain(`Corps confidentiel de ${sujetPetit}`)
			expect(petit!.mail_attachments).toHaveLength(1)

			// LA RELÈVE SUIVANTE NE LE RELIT PAS : son UID est tenu pour relevé, la boucle est rompue.
			const seconde = releverLeCompte(compte)
			expect(seconde.messages_seen, `la relève suivante ne voit plus rien : ${JSON.stringify(seconde)}`).toBe(0)
			expect(etatDeLExemplaire().oomKilled).toBe(false)
		} finally {
			rendreLeService()
		}
	} finally {
		await rendreLesBoites(request, { boites: [BOITE], motif: `inc393-`, avant, debut })
	}
})
