// @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — le recompte des pièces à la source (`python -m mail_sync.recompte`, `docs/SPEC-mail-subsystem.md` §37.7) :
//           lecture seule par défaut, il nomme le message dont des pièces manquent ; `--reparer` les pose ; le rejeu n'en trouve plus
// @verifies docs/JOURNAL.md décision 1078 ; CLAUDE.md §9, §15 et §20
//
// Le courrier est réellement envoyé par SMTP et relevé par le vrai `mail-sync` (trois pièces). L'ÉTAT « PIÈCES MANQUANTES » est celui qu'une relève interrompue d'AVANT la correction laissait : il est posé par une
// DÉGRADATION VOLONTAIRE, nommée comme telle — deux lignes de `mail_attachments` retirées sous la clé de service —, car aucun chemin de développement ne reproduit plus la perte (la reprise la répare seule).
// L'outil relit la boîte IMAP en `EXAMINE`, compare par empreinte, et ne dit ni nom de fichier ni objet.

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
const NOMS = ['devis-recompte.pdf', 'annexe-a-recompte.pdf', 'annexe-b-recompte.pdf']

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

/** Un courrier de trois pièces PDF distinctes, envoyé par le chemin authentifié (§15.4). */
function envoyer(identifiant: string): void {
	python(
		`
import os, smtplib
from email.message import EmailMessage

msg = EmailMessage()
msg['From'] = 'admin@p2enjoy.test'
msg['To'] = 'c-abcd1234@crm.p2enjoy.test'
msg['Subject'] = 'Recompte des pièces ' + os.environ['ID']
msg['Message-ID'] = '<' + os.environ['ID'] + '@p2enjoy.test>'
msg.set_content('Trois pièces, dont deux seront retirées de la base.')
for rang, nom in enumerate(os.environ['NOMS'].split(','), start=1):
    msg.add_attachment(('%PDF-1.7 recompte ' + str(rang) + ' ' + os.environ['ID'] + ' ' + 'x' * (40 * rang)).encode(),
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

/** L'outil de recompte, dans le conteneur de `mail-sync` : le code de sortie et ce qu'il écrit. */
function recompter(compte: string, ...options: string[]): { code: number | null; sortie: string } {
	const r = spawnSync('docker', ['exec', CONTENEUR, 'python', '-m', 'mail_sync.recompte', '--compte', compte, ...options], { encoding: 'utf8', timeout: 300_000 })
	return { code: r.status, sortie: `${r.stdout}${r.stderr}` }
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


test.describe('le recompte des pièces à la source — par le vrai mail-sync (docs/SPEC-mail-subsystem.md §37.7)', () => {
	test('il nomme le message aux pièces manquantes sans rien écrire, la réparation les pose, le rejeu n’en trouve plus', async ({ request }) => {
		test.setTimeout(420_000)
		const identifiant = `recompte-${Date.now()}`
		const compteReponse = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?owner_id=is.null&workspace_id=eq.${ESPACE}&select=id`, { headers: enTetesService() })
		const [compte] = (await compteReponse.json()) as { id: string }[]
		expect(compte?.id).toBeDefined()

		const messageId = async (): Promise<string | undefined> => {
			const r = await request.get(`${URL_API}/rest/v1/mail_messages?rfc822_message_id=eq.${encodeURIComponent(`<${identifiant}@p2enjoy.test>`)}&select=id`, { headers: enTetesService() })
			return ((await r.json()) as { id: string }[])[0]?.id
		}
		const lignes = async (): Promise<string[]> => {
			const id = await messageId()
			if (!id) return []
			const r = await request.get(`${URL_API}/rest/v1/mail_attachments?message_id=eq.${id}&select=filename&order=filename`, { headers: enTetesService() })
			return ((await r.json()) as { filename: string }[]).map((l) => l.filename)
		}

		try {
			envoyer(identifiant)
			relever(compte!.id)
			await expect.poll(lignes, { timeout: 120_000, intervals: [2_000] }).toHaveLength(3)
			const id = (await messageId())!

			// La dégradation volontaire : l'état qu'une relève interrompue laissait.
			const retrait = await request.delete(
				`${URL_API}/rest/v1/mail_attachments?message_id=eq.${id}&filename=in.(${encodeURIComponent('annexe-a-recompte.pdf')},${encodeURIComponent('annexe-b-recompte.pdf')})`,
				{ headers: enTetesService() },
			)
			expect(retrait.status()).toBeLessThan(300)
			expect(await lignes()).toHaveLength(1)

			// Lecture seule (la « simulation ») : le message est nommé, rien n'est écrit.
			const lecture = recompter(compte!.id, '--simulation')
			expect(lecture.code, lecture.sortie).toBe(3)
			expect(lecture.sortie).toContain(`message ${id} — 3 pièce(s) annoncée(s), 1 en base, 2 manquante(s)`)
			expect(lecture.sortie).toContain('lecture seule')
			for (const interdit of [...NOMS, 'Recompte', 'admin@p2enjoy.test', '%PDF']) expect(lecture.sortie, `la sortie ne dit pas « ${interdit} »`).not.toContain(interdit)
			expect(await lignes(), 'la lecture seule n’a rien écrit').toHaveLength(1)

			// Le message vient d'arriver : l'outil est un AUTRE processus que le service, il le LAISSE au service (délai par défaut : quinze minutes) — rien n'est écrit.
			const prudente = recompter(compte!.id, '--reparer')
			expect(prudente.code, prudente.sortie).toBe(0)
			expect(prudente.sortie).toMatch(/laissé\(s\) au service/)
			expect(await lignes(), 'un message récent n’est pas réparé par l’outil').toHaveLength(1)

			// Avec `--delai-minutes 0`, la réparation pose les deux pièces manquantes, une fois chacune.
			const reparation = recompter(compte!.id, '--reparer', '--delai-minutes', '0')
			expect(reparation.code, reparation.sortie).toBe(0)
			expect(reparation.sortie).toContain('réparation :')
			expect((await lignes()).sort()).toEqual([...NOMS].sort())

			// Le rejeu ne trouve plus rien pour ce message.
			const rejeu = recompter(compte!.id, '--simulation')
			expect(rejeu.sortie).not.toContain(`message ${id}`)
			expect(await lignes(), 'aucune pièce en double').toHaveLength(3)
		} finally {
			retirerDeLaBoite(identifiant)
			await request.delete(`${URL_API}/rest/v1/mail_messages?rfc822_message_id=eq.${encodeURIComponent(`<${identifiant}@p2enjoy.test>`)}`, { headers: enTetesService() })
		}
	})
})
