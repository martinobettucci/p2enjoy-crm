// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T3 : un grand message ORDINAIRE — le plus gros que la borne par défaut admet — s'analyse encore sous le plafond de mémoire relevé du service
//           (512 Mio), sans être tué ; la mesure de sa mémoire de pointe valide la formule `plafond ≥ socle + 10 × taille` pour les DEUX formes de message, une pièce en base 64 et un corps de texte géant
// @verifies docs/SPEC-mail-subsystem.md §38.8 (la formule et la mesure des deux formes), §38.11 (preuve 5 : un grand message ordinaire s'analyse encore sous le plafond relevé) ; docs/SPEC-deploiement-spark.md §8 ;
//           docs/JOURNAL.md décision 1107 ; CLAUDE.md §8 (le vrai chemin : SMTP, puis la relève du vrai service)
//
// Un exemplaire jetable de l'image (`e2e/mail/exemplaire-plafonne.ts`), SANS veille, à 512 Mio — le plafond que `docker-compose.dev.yml` et `docker-compose.spark.yml` posent à `mail-sync` —, avec la borne PAR DÉFAUT (40 Mio) : un
// exemplaire frais par scénario, pour que la mémoire de pointe lue (cgroup, cumulée depuis le démarrage) soit celle du seul message. Les mesures sont écrites dans la sortie (`[mesure]`) et reportées au §38.8.

import { expect, test } from '@playwright/test'
import { urlApi } from '../env'
import { enTetesService } from '../api/jetons'
import { envoyer, etatDeLExemplaire, pointeDeMemoireMio, releverLeCompte, remplacerParUnExemplairePlafonne, rendreLeService, tailleAnnoncee } from './exemplaire-plafonne'
import { instantaneDesBoites, rendreLesBoites, type Boite } from './menage'

const URL_API = urlApi()
const BOITE: Boite = { adresse: 'bizdev@p2enjoy.test', motDePasse: 'SeedDev2026Local' }
const PLAFOND = '512m'
const MIO = 1024 * 1024
/** La formule du §38.8 : le socle du service (Mio) plus dix fois la taille ANNONCÉE du message. */
const SOCLE_MIO = 55
const COEFFICIENT = 10

type Message = { id: string; subject: string; body_text: string | null; body_skip_reason: string | null; mail_attachments: { filename: string; av_status: string; av_skip_reason: string | null }[] }

async function compteDeLaBoite(request: import('@playwright/test').APIRequestContext): Promise<string> {
	const comptes = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?select=id&imap_username=eq.${BOITE.adresse}`, { headers: enTetesService() })
	const [ligne] = (await comptes.json()) as { id: string }[]
	expect(ligne, `le compte entrant de ${BOITE.adresse}`).toBeDefined()
	return ligne!.id
}

async function jouer(
	request: import('@playwright/test').APIRequestContext,
	forme: string,
	options: { pieceOctets?: number; corpsOctets?: number },
	verifier: (message: Message, annoncee: number) => void,
): Promise<void> {
	const sujet = `inc393-grand-${forme}-${Date.now()}`
	const debut = new Date().toISOString()
	const avant = await instantaneDesBoites([BOITE])
	const compte = await compteDeLaBoite(request)
	try {
		remplacerParUnExemplairePlafonne({ plafond: PLAFOND })
		try {
			envoyer(BOITE, sujet, options)
			const annoncee = tailleAnnoncee(BOITE, sujet)
			expect(annoncee, 'le message de la preuve est au plus à la borne par défaut (40 Mio) : il doit être ADMIS').toBeLessThanOrEqual(40 * MIO)
			const releve = releverLeCompte(compte)
			const etat = etatDeLExemplaire()
			const pic = pointeDeMemoireMio()
			console.log(`[mesure] forme « ${forme} » : annoncé ${(annoncee / MIO).toFixed(1)} Mio, plafond ${PLAFOND} : mémoire de pointe de l'exemplaire = ${pic ?? 'non rendue'} Mio (formule : ${SOCLE_MIO} + ${COEFFICIENT} × ${(annoncee / MIO).toFixed(1)} = ${(SOCLE_MIO + (COEFFICIENT * annoncee) / MIO).toFixed(0)} Mio), relève = ${JSON.stringify(releve)}`)

			expect(etat.oomKilled, `le noyau a tué le service sous ${PLAFOND} : un message admis à la borne ne tient pas (code ${etat.code}) — relève : ${JSON.stringify(releve)}`).toBe(false)
			expect(etat.enCours && etat.redemarrages === 0, `le service tourne, sans redémarrage : ${JSON.stringify(etat)}`).toBe(true)
			expect(releve.erreur, `la relève a répondu : ${JSON.stringify(releve)}`).toBeUndefined()
			expect(releve.messages_too_large ?? 0, 'le message est ADMIS : il n\'est pas « trop volumineux »').toBe(0)
			if (pic !== null) expect(pic, `la mémoire de pointe (${pic} Mio) respecte la formule ${SOCLE_MIO} + ${COEFFICIENT} × ${(annoncee / MIO).toFixed(1)}`).toBeLessThanOrEqual(SOCLE_MIO + (COEFFICIENT * annoncee) / MIO)

			const reponse = await request.get(
				`${URL_API}/rest/v1/mail_messages?select=id,subject,body_text,body_skip_reason,mail_attachments(filename,av_status,av_skip_reason)&subject=eq.${sujet}`,
				{ headers: enTetesService() },
			)
			expect(reponse.status()).toBe(200)
			const [message] = (await reponse.json()) as Message[]
			expect(message, 'le message ordinaire est enregistré').toBeDefined()
			expect(message!.body_skip_reason, 'ni « trop volumineux » ni corps ignoré : il a été analysé').toBeNull()
			verifier(message!, annoncee)
		} finally {
			rendreLeService()
		}
	} finally {
		await rendreLesBoites(request, { boites: [BOITE], motif: sujet, avant, debut })
	}
}

test.describe('un grand message ordinaire s’analyse sous le plafond relevé (docs/SPEC-mail-subsystem.md §38.8)', () => {
	test('forme 1 — une pièce de la borne d’une pièce (25 Mio et un kilo-octet, ≈ 34 Mio en base 64) : analysée, la pièce écartée « trop volumineuse »', async ({ request }) => {
		test.setTimeout(900_000)
		await jouer(request, 'piece', { pieceOctets: 25 * MIO + 1024 }, (message, annoncee) => {
			expect(annoncee).toBeGreaterThan(30 * MIO)
			expect(message.mail_attachments).toHaveLength(1)
			expect(message.mail_attachments[0]).toMatchObject({ filename: 'piece.pdf', av_status: 'skipped', av_skip_reason: 'too_large' })
		})
	})

	test('forme 2 — un corps de texte géant (≈ 37 Mio) : analysé, le corps entier enregistré', async ({ request }) => {
		test.setTimeout(900_000)
		await jouer(request, 'corps', { corpsOctets: 37 * MIO }, (message, annoncee) => {
			expect(annoncee).toBeGreaterThan(36 * MIO)
			expect(message.body_text?.length ?? 0, 'le corps entier est enregistré').toBeGreaterThan(36 * MIO)
			expect(message.mail_attachments).toEqual([])
		})
	})
})
