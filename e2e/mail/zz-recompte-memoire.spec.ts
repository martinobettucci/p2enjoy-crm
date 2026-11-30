// @verifies INC-383 (docs/BACKLOG.md « Correctifs — le recompte de production arrêté au geste 3.4 ») — le recompte à la source tient dans un conteneur à PART, à mémoire plafonnée, sur une boîte de gros messages :
//           l'ancien lot de vingt-cinq est tué par le noyau (code 137), le comportement par défaut — un message à la fois — rend 0 et dit sa mémoire de pointe
// @verifies docs/SPEC-mail-subsystem.md §37.7 ; docs/PROD_MIGRATIONS.md §2.93, geste 3 (la fonction `recompter` y est celle de ce scénario) ; docs/JOURNAL.md décision 1078 ; CLAUDE.md §15 et §18
//
// CE FICHIER PORTE UN `zz-` : il est joué EN DERNIER du projet `mail` — il dépose vingt-quatre messages de cinq Mio dans Stalwart et le charge ; joué avant `roundcube-dossiers.spec.ts`, il a fait
// rougir son M6 (le dossier des cards ne paraissait pas à temps dans Roundcube, 2026-11-30).
//
// MESURÉ (conteneur à 128 Mio, vingt-quatre messages de cinq Mio, un à la fois) : mémoire de pointe de l'outil = 103 Mio — le socle des imports (29 Mio) et l'analyse MIME (≈ neuf fois la taille du message) en tête.
//
// LE ROUGE EST CELUI DE LA PRODUCTION (2026-11-30, `OOMKilled`, code 137) : un conteneur au plafond abaissé (128 Mio) devant un dossier de vingt-quatre messages de cinq Mio. Le dossier est JETABLE : créé dans la boîte
// système, jamais surveillé — la veille de `mail-sync` ne l'ingère donc pas — et supprimé à la fin. La commande est celle du contrat, mot pour mot : `docker run --rm --network container:<service> --memory … --env-file <(…)`.

// @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
import { conteneur } from '../conteneur'
import { execFileSync, spawnSync } from 'node:child_process'
import { expect, test } from '@playwright/test'
import { urlApi } from '../env'
import { enTetesService } from '../api/jetons'

const CONTENEUR = conteneur('mail-sync')
const IMAGE_PYTHON = 'python:3.13.13-slim-bookworm'
const URL_API = urlApi()
const ESPACE = '5eed0000-0000-4000-8000-000000000001'
const NOMBRE = 24
const PLAFOND = '128m'

function docker(...arguments_: string[]): string {
	return execFileSync('docker', arguments_, { encoding: 'utf8', timeout: 300_000 }).trim()
}

function python(source: string, variables: Record<string, string> = {}): string {
	const reseau = docker('inspect', CONTENEUR, '--format', '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}{{end}}')
	const arguments_ = ['run', '--rm', '--network', reseau]
	for (const [nom, valeur] of Object.entries(variables)) arguments_.push('-e', `${nom}=${valeur}`)
	arguments_.push(IMAGE_PYTHON, 'python', '-c', source)
	return docker(...arguments_)
}

/** Un dossier jetable de la boîte système, avec `NOMBRE` messages de quatre Mio de pièce jointe (cinq Mio en base 64 : l'analyse en demande ≈ 76 Mio, un lot de vingt-cinq plus de 130 Mio avant même de les analyser). */
function remplir(dossier: string): void {
	python(
		`
import imaplib, os, time
from email.message import EmailMessage
m = imaplib.IMAP4('stalwart', 143)
m.login('systeme@crm.p2enjoy.test', 'SeedDev2026Local')
m.create(os.environ['DOSSIER'])
for n in range(int(os.environ['NOMBRE'])):
    msg = EmailMessage()
    msg['From'] = 'driss@p2enjoy.test'
    msg['To'] = 'systeme@crm.p2enjoy.test'
    msg['Subject'] = 'Gros dossier ' + str(n)
    msg['Message-ID'] = '<' + os.environ['DOSSIER'] + '-' + str(n) + '@p2enjoy.test>'
    msg.set_content('Corps.')
    msg.add_attachment(os.urandom(4 * 1024 * 1024), maintype='application', subtype='pdf', filename='gros-' + str(n) + '.pdf')
    m.append(os.environ['DOSSIER'], '', imaplib.Time2Internaldate(time.time()), msg.as_bytes())
m.logout()
`,
		{ DOSSIER: dossier, NOMBRE: String(NOMBRE) },
	)
}

function vider(dossier: string): void {
	python(
		`
import imaplib, os
m = imaplib.IMAP4('stalwart', 143)
m.login('systeme@crm.p2enjoy.test', 'SeedDev2026Local')
m.delete(os.environ['DOSSIER'])
m.logout()
`,
		{ DOSSIER: dossier },
	)
}

/** La fonction du contrat §2.93, geste 3 : l'outil dans un conteneur À PART, au plafond `memoire`, qui partage le réseau du service et reçoit son seul environnement. */
function recompter(compte: string, memoire: string, ...options: string[]): { code: number | null; sortie: string } {
	const image = docker('inspect', CONTENEUR, '--format', '{{.Config.Image}}')
	const script = `
docker run --rm --network container:${CONTENEUR} --memory ${memoire} --memory-swap ${memoire} --user 10001:10001 --read-only \\
  --env-file <(docker exec ${CONTENEUR} env | grep -E '^(P2ENJOY_ENV_PROFILE|MAIL_SYNC_INTERNAL_TOKEN|SUPABASE_URL|SERVICE_ROLE_KEY|CLAMAV_HOST|CLAMAV_PORT|MAIL_MAX_ATTACHMENT_MB|MAIL_SYNC_IMAP_TIMEOUT_SECONDS)=') \\
  ${image} python -m mail_sync.recompte --compte ${compte} ${options.join(' ')}
`
	const r = spawnSync('bash', ['-c', script], { encoding: 'utf8', timeout: 280_000 })
	return { code: r.status, sortie: `${r.stdout}${r.stderr}` }
}

test.describe('le recompte à la source tient en mémoire bornée, dans un conteneur à part (docs/PROD_MIGRATIONS.md §2.93)', () => {
	test('vingt-quatre messages de cinq Mio, plafond de 128 Mio : le lot de vingt-cinq est tué (137), un message à la fois rend 0', async ({ request }) => {
		test.setTimeout(420_000)
		const dossier = `inc383-memoire-${Date.now()}`
		const compteReponse = await request.get(`${URL_API}/rest/v1/mail_inbound_accounts?owner_id=is.null&workspace_id=eq.${ESPACE}&select=id`, { headers: enTetesService() })
		const [compte] = (await compteReponse.json()) as { id: string }[]
		expect(compte?.id).toBeDefined()

		try {
			remplir(dossier)

			// ROUGE : l'ancien comportement, demandé explicitement — vingt-cinq messages à la fois — est tué par le noyau.
			const ancien = recompter(compte!.id, PLAFOND, '--dossier', dossier, '--taille-lot', '25')
			expect(ancien.code, `l'ancien lot dépasse ${PLAFOND} : le noyau tue l'outil (137). Sortie : ${ancien.sortie.slice(0, 300)}`).toBe(137)

			// VERT : le comportement par défaut — un message à la fois — tient dans le même plafond.
			const defaut = recompter(compte!.id, PLAFOND, '--dossier', dossier)
			expect(defaut.code, defaut.sortie).toBe(0)
			expect(defaut.sortie).toContain(`messages relus : ${NOMBRE}`)
			const pic = /mémoire de pointe du processus : (\d+) Mio/.exec(defaut.sortie)
			expect(pic, 'le rapport dit la mémoire de pointe').not.toBeNull()
			console.log(`[mesure] ${NOMBRE} messages de cinq Mio, un à la fois, conteneur à ${PLAFOND} : mémoire de pointe de l'outil = ${pic![1]} Mio`)
			expect(Number(pic![1]), `la mémoire de pointe d'UN message de cinq Mio reste sous le plafond de ${PLAFOND} (mesurée : ${pic![1]} Mio)`).toBeLessThan(120)
			for (const interdit of ['gros-', 'Gros dossier', 'driss@', '%PDF']) expect(defaut.sortie, `la sortie ne dit pas « ${interdit} »`).not.toContain(interdit)
		} finally {
			vider(dossier)
		}
	})
})
