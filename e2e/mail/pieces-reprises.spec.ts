// @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — un courrier de cinq pièces dont UN dépôt d'objet échoue : la relève s'arrête, le message est
//           déjà connu, et la relève suivante POSE les pièces manquantes — les cinq, une fois chacune, sur le vrai `mail-sync`, le vrai Storage, le vrai ClamAV, la vraie base
// @verifies docs/SPEC-mail-subsystem.md §37 (règles 1, 2 et 5 ; preuves exigées, « E2E `mail` ») ; docs/JOURNAL.md décision 1078 ; CLAUDE.md §8 et §15
//
// AUCUNE TRACE FABRIQUÉE (CLAUDE.md §8). Le courrier est réellement envoyé par SMTP à Stalwart et relevé par le vrai `mail-sync`. L'échec du dépôt vient d'une route de DÉVELOPPEMENT, jamais d'une ligne
// forgée en base : `POST /internal/v1/dev/deposit-failure` arme UN échec, au dépôt qui suit N dépôts réussis (`404` hors du profil `dev`, `scripts` et E2E sont les seuls appelants). La preuve juge l'ÉTAT
// FINAL — comme `ingestion.spec.ts` (INC-271) : la veille relève la même boîte en fond et peut prendre l'échec armé avant la relève de ce scénario ; le verrou par compte les sérialise, et le message,
// quel que soit celui qui l'a relevé en premier, doit se retrouver complet. AVANT la correction, il restait à UNE pièce sur cinq.

// @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
import { conteneur } from '../conteneur'
import { execFileSync, spawnSync } from 'node:child_process'
import { expect, test } from '@playwright/test'
import { lireEnv, urlApi } from '../env'
import { enTetesService } from '../api/jetons'

const CONTENEUR = conteneur('mail-sync')
const IMAGE = 'python:3.13.13-slim-bookworm'
const JETON = lireEnv('MAIL_SYNC_INTERNAL_TOKEN')
const URL_API = urlApi()
const ESPACE = '5eed0000-0000-4000-8000-000000000001'
const NOMS = ['devis.pdf', 'plan.pdf', 'annexe-a.pdf', 'annexe-b.pdf', 'annexe-c.pdf']

function docker(...arguments_: string[]): string {
	return execFileSync('docker', arguments_, { encoding: 'utf8', timeout: 300_000 }).trim()
}

let reseauMemo: string | undefined
function reseau(): string {
	reseauMemo ??= docker('inspect', CONTENEUR, '--format', '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}{{end}}')
	return reseauMemo
}

function python(source: string, variables: Record<string, string> = {}): string {
	const arguments_ = ['run', '--rm', '--network', reseau()]
	for (const [nom, valeur] of Object.entries(variables)) arguments_.push('-e', `${nom}=${valeur}`)
	arguments_.push(IMAGE, 'python', '-c', source)
	return docker(...arguments_)
}

/** Un courrier de cinq pièces PDF distinctes, envoyé par le chemin authentifié (§15.4). */
function envoyer(identifiant: string): void {
	python(
		`
import os, smtplib
from email.message import EmailMessage

msg = EmailMessage()
msg['From'] = 'admin@p2enjoy.test'
msg['To'] = 'c-abcd1234@crm.p2enjoy.test'
msg['Subject'] = 'Reprise des pièces ' + os.environ['ID']
msg['Message-ID'] = '<' + os.environ['ID'] + '@p2enjoy.test>'
msg.set_content('Cinq pièces, dont un dépôt échoue.')
for rang, nom in enumerate(os.environ['NOMS'].split(','), start=1):
    msg.add_attachment(('%PDF-1.7 piece ' + str(rang) + ' ' + os.environ['ID'] + ' ' + 'x' * (40 * rang)).encode(),
                       maintype='application', subtype='pdf', filename=nom)
s = smtplib.SMTP('stalwart', 587, timeout=30)
s.ehlo()
s.login('admin@p2enjoy.test', 'SeedDev2026Local')
s.send_message(msg)
s.quit()
`,
		{ ID: identifiant, NOMS: NOMS.join(',') },
	)
}

/** Appelle la route de développement : arme (`apres` ≥ 0) ou désarme (`null`) UN échec de dépôt. */
function panneDeDepot(apres: number | null): void {
	python(
		`
import os, urllib.request
corps = b'{"after": ' + os.environ['APRES'].encode() + b'}'
requete = urllib.request.Request("http://mail-sync:8080/internal/v1/dev/deposit-failure",
    data=corps if os.environ['APRES'] != '' else None, method="POST" if os.environ['APRES'] != '' else "DELETE")
requete.add_header("Authorization", "Bearer " + os.environ["JETON"])
requete.add_header("Content-Type", "application/json")
urllib.request.urlopen(requete, timeout=30).read()
`,
		{ APRES: apres === null ? '' : String(apres), JETON },
	)
}

/** Relève un compte ; rend le code HTTP et le corps — un `502` est ce que rend une relève interrompue. */
function relever(compte: string): { code: number; corps: string } {
	const brut = python(
		`
import os, urllib.error, urllib.request
requete = urllib.request.Request(
    "http://mail-sync:8080/internal/v1/inbound-accounts/" + os.environ["COMPTE"] + "/poll",
    data=b"", method="POST")
requete.add_header("Authorization", "Bearer " + os.environ["JETON"])
try:
    with urllib.request.urlopen(requete, timeout=180) as r:
        print(r.status, r.read().decode(), end="")
except urllib.error.HTTPError as e:
    print(e.code, e.read().decode(), end="")
`,
		{ COMPTE: compte, JETON },
	)
	const [code, ...reste] = brut.split(' ')
	return { code: Number(code), corps: reste.join(' ') }
}

function retirerDeLaBoite(identifiant: string): void {
	python(
		`
import os, imaplib
c = imaplib.IMAP4('stalwart', 143)
c.login('systeme@crm.p2enjoy.test', 'SeedDev2026Local')
for dossier in ('INBOX', 'Junk Mail'):
    c.select('"%s"' % dossier)
    typ, ids = c.uid('search', None, 'ALL')
    for uid in ids[0].split():
        typ, brut = c.uid('fetch', uid, '(BODY.PEEK[HEADER.FIELDS (MESSAGE-ID)])')
        if os.environ['ID'].encode() in brut[0][1]:
            c.uid('store', uid, '+FLAGS', '(\\\\Deleted)')
    c.expunge()
c.logout()
`,
		{ ID: identifiant },
	)
}

test.describe('la reprise des pièces d’un message connu — par le vrai mail-sync (docs/SPEC-mail-subsystem.md §37)', () => {
	test('un dépôt qui échoue une fois ne fait perdre aucune des cinq pièces : elles sont toutes posées, une fois chacune', async ({ request }) => {
		test.setTimeout(420_000)
		const identifiant = `reprise-${Date.now()}`
		const compteReponse = await request.get(
			`${URL_API}/rest/v1/mail_inbound_accounts?owner_id=is.null&workspace_id=eq.${ESPACE}&select=id`,
			{ headers: enTetesService() },
		)
		const [compte] = (await compteReponse.json()) as { id: string }[]
		expect(compte?.id).toBeDefined()

		const lire = async () => {
			const messages = await request.get(
				`${URL_API}/rest/v1/mail_messages?rfc822_message_id=eq.${encodeURIComponent(`<${identifiant}@p2enjoy.test>`)}&select=id`,
				{ headers: enTetesService() },
			)
			const ids = (await messages.json()) as { id: string }[]
			const pieces = ids[0]
				? ((await (
						await request.get(`${URL_API}/rest/v1/mail_attachments?message_id=eq.${ids[0].id}&select=filename,sha256,storage_path,av_status&order=filename`, {
							headers: enTetesService(),
						})
					).json()) as { filename: string; sha256: string; storage_path: string; av_status: string }[])
				: []
			return { messages: ids, pieces }
		}

		try {
			// Le premier dépôt réussit, le deuxième échoue : le message sera connu, avec UNE pièce sur cinq.
			panneDeDepot(1)
			envoyer(identifiant)

			// Une première relève, que la panne armée interrompt (502) — ou que la veille, en fond, a déjà subie à sa place : l'état final est le même.
			const premiere = relever(compte!.id)
			expect([200, 502], `la première relève rend 200 (la veille a pris la panne) ou 502 : « ${premiere.corps} »`).toContain(premiere.code)

			// La relève suivante — la nôtre, ou celle de la veille — pose ce qui manque.
			relever(compte!.id)
			await expect
				.poll(async () => (await lire()).pieces.length, {
					message: 'les cinq pièces doivent être posées : une pièce sur cinq est ce que laissait le message connu, ses pièces sautées (INC-383)',
					timeout: 120_000,
					intervals: [2_000],
				})
				.toBe(5)

			const { messages, pieces } = await lire()
			expect(messages, 'un seul message : la reprise ne le recrée pas').toHaveLength(1)
			expect(pieces.map((p) => p.filename).sort(), 'les cinq noms, chacun une fois').toEqual([...NOMS].sort())
			expect(new Set(pieces.map((p) => p.sha256)).size, 'cinq empreintes distinctes : aucune pièce en double').toBe(5)
			expect(new Set(pieces.map((p) => p.storage_path)).size, 'cinq objets distincts').toBe(5)
			for (const piece of pieces) expect(piece.av_status, `${piece.filename} est analysée par le vrai ClamAV`).toBe('clean')

			// Une relève de plus n'ajoute rien : le message est complet, la comparaison par empreinte ne trouve rien à poser.
			relever(compte!.id)
			expect((await lire()).pieces, 'le rejeu ne duplique aucune pièce').toHaveLength(5)

			// L'échec a été DIT par le service, sans nom de fichier ni contenu (§37.5).
			// `docker logs` rend le flux de sortie ET le flux d'erreur du conteneur, sur deux flux : le journal JSON de `mail-sync` sort sur le second.
			const lu = spawnSync('docker', ['logs', '--since', '10m', CONTENEUR], { encoding: 'utf8', timeout: 60_000 })
			const journal = `${lu.stdout}${lu.stderr}`
			expect(journal, 'l’échec du dépôt est journalisé (piece_en_echec)').toContain('piece_en_echec')
			const lignes = journal.split('\n').filter((l) => l.includes('piece_en_echec'))
			for (const ligne of lignes) for (const nom of NOMS) expect(ligne, 'le journal ne nomme aucune pièce').not.toContain(nom)
			// …et il porte le message, le rang et ce qu'il en reste : de quoi lire l'échec sans rien ouvrir.
			expect(lignes[0], 'le rang et ce qu\'il reste sont dits').toMatch(/"rang":\s*2/)
			expect(lignes[0]).toMatch(/"restantes":\s*4/)
			expect(lignes[0]).toMatch(/"message_id":\s*"[0-9a-f-]{36}"/)
		} finally {
			panneDeDepot(null)
			retirerDeLaBoite(identifiant)
			await request.delete(
				`${URL_API}/rest/v1/mail_messages?rfc822_message_id=eq.${encodeURIComponent(`<${identifiant}@p2enjoy.test>`)}`,
				{ headers: enTetesService() },
			)
		}
	})
})
