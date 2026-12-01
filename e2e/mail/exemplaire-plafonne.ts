// @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranches T1 et T3 : l'exemplaire JETABLE de `mail-sync` sous un plafond de mémoire, que les preuves de la borne d'un message
//       (`message-trop-volumineux.spec.ts`) et du plafond relevé (`message-grand-plafond.spec.ts`) partagent
// @spec docs/SPEC-mail-subsystem.md §38.11 (preuves 4 et 5), §38.8 (la mesure), §12.6 (règle 3 : l'exemplaire jetable, le service partagé arrêté) ; docs/JOURNAL.md décision 1107 ; CLAUDE.md §8 (le vrai chemin : SMTP, puis la relève du vrai service)
//
// Le service partagé est ARRÊTÉ le temps de la preuve, et un exemplaire de la même image, sans veille, à mémoire plafonnée, le remplace sous l'alias `mail-sync` ; il n'a pas `--rm` : tué par le noyau, il reste lisible
// (`State.OOMKilled`). L'environnement est relu sur le service et transmis par NOM — aucun secret dans une ligne de commande. `rendreLeService` rend le service partagé sain, quoi qu'il soit arrivé.

import { conteneur } from '../conteneur'
import { execFileSync, spawnSync } from 'node:child_process'
import { lireEnv } from '../env'
import type { Boite } from './menage'

const CONTENEUR = conteneur('mail-sync')
const EXEMPLAIRE = `${conteneur('mail-sync')}-gros`
const IMAGE = 'python:3.13.13-slim-bookworm'
const JETON = lireEnv('MAIL_SYNC_INTERNAL_TOKEN')

export function docker(...arguments_: string[]): string {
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

/** Attend une condition relue, jamais une durée supposée ; échoue en nommant ce qu'elle attendait. */
export function attendre(quoi: string, condition: () => boolean, delaiMs = 120_000): void {
	const limite = Date.now() + delaiMs
	while (Date.now() < limite) {
		if (condition()) return
		execFileSync('sleep', ['1'])
	}
	throw new Error(`délai dépassé en attendant : ${quoi}`)
}

function pret(nom: string): boolean {
	return (
		spawnSync('docker', ['exec', nom, 'python', '-c', "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health/ready', timeout=2)"], {
			encoding: 'utf8',
			timeout: 30_000,
		}).status === 0
	)
}

/**
 * Arrête le service partagé et le remplace par un exemplaire SANS VEILLE, à mémoire PLAFONNÉE (`--memory` et `--memory-swap` égaux : aucune bascule sur le disque), sous l'alias `mail-sync`.
 * `borneMio`, si elle est donnée, remplace `MAIL_MAX_MESSAGE_MB` de l'exemplaire ; sinon il garde celle du service.
 */
export function remplacerParUnExemplairePlafonne(options: { plafond: string; borneMio?: string }): void {
	const configuration = JSON.parse(docker('inspect', CONTENEUR, '--format', '{{json .Config}}')) as { Image: string; Env: string[] }
	const environnement: Record<string, string> = {}
	for (const entree of configuration.Env) {
		const egal = entree.indexOf('=')
		environnement[entree.slice(0, egal)] = entree.slice(egal + 1)
	}
	environnement['MAIL_SYNC_POLL_INTERVAL'] = '0'
	if (options.borneMio !== undefined) environnement['MAIL_MAX_MESSAGE_MB'] = options.borneMio
	const reseauDuService = reseau()
	docker('stop', CONTENEUR)
	spawnSync('docker', ['rm', '-f', EXEMPLAIRE], { encoding: 'utf8', timeout: 60_000 })
	const arguments_ = ['run', '-d', '--name', EXEMPLAIRE, '--memory', options.plafond, '--memory-swap', options.plafond, '--network', reseauDuService, '--network-alias', 'mail-sync', '--volumes-from', CONTENEUR]
	for (const nom of Object.keys(environnement)) arguments_.push('-e', nom)
	arguments_.push(configuration.Image)
	execFileSync('docker', arguments_, { encoding: 'utf8', timeout: 120_000, env: { ...process.env, ...environnement } })
	attendre('l’exemplaire plafonné prêt, sans veille', () => {
		const journal = spawnSync('docker', ['logs', EXEMPLAIRE], { encoding: 'utf8' })
		return `${journal.stdout}${journal.stderr}`.includes('"veille_desactivee"') && pret(EXEMPLAIRE)
	})
}

/** Retire l'exemplaire et rend le service partagé, sain — appelé dans le `finally`, quoi qu'il soit arrivé. */
export function rendreLeService(): void {
	spawnSync('docker', ['rm', '-f', EXEMPLAIRE], { encoding: 'utf8', timeout: 60_000 })
	docker('start', CONTENEUR)
	attendre(
		'le service partagé redémarré et sain',
		() => spawnSync('docker', ['inspect', CONTENEUR, '--format', '{{.State.Health.Status}}'], { encoding: 'utf8' }).stdout.trim() === 'healthy',
		180_000,
	)
}

/**
 * Un vrai courrier, par le chemin SMTP authentifié : une pièce de `pieceOctets` octets aléatoires, ou un corps de texte de `corpsOctets` octets (des lignes de 76 caractères : il reste en 7 bits, sans
 * recodage) — l'une ou l'autre, ou les deux. Le corps ordinaire reste une phrase quand `corpsOctets` n'est pas donné.
 */
export function envoyer(boite: Boite, sujet: string, options: { pieceOctets?: number; corpsOctets?: number }): void {
	python(
		`
import os, smtplib
from email.message import EmailMessage
msg = EmailMessage()
msg['From'] = os.environ['BOITE']
msg['To'] = os.environ['BOITE']
msg['Subject'] = os.environ['SUJET']
msg['Message-ID'] = '<' + os.environ['SUJET'] + '@p2enjoy.test>'
corps = int(os.environ['CORPS'])
if corps:
    ligne = ('Corps de preuve, une ligne de soixante-seize caracteres ' * 2)[:75] + '\\n'
    msg.set_content('Corps confidentiel de ' + os.environ['SUJET'] + '\\n' + ligne * (corps // len(ligne)))
else:
    msg.set_content('Corps confidentiel de ' + os.environ['SUJET'])
piece = int(os.environ['PIECE'])
if piece:
    msg.add_attachment(os.urandom(piece), maintype='application', subtype='pdf', filename='piece.pdf')
s = smtplib.SMTP('stalwart', 587, timeout=300)
s.ehlo()
s.login(os.environ['BOITE'], os.environ['MDP'])
s.send_message(msg)
s.quit()
`,
		{ BOITE: boite.adresse, MDP: boite.motDePasse, SUJET: sujet, PIECE: String(options.pieceOctets ?? 0), CORPS: String(options.corpsOctets ?? 0) },
	)
}

/** La taille annoncée par le serveur (`RFC822.SIZE`) du message de ce sujet — celle que le service lit avant tout corps. */
export function tailleAnnoncee(boite: Boite, sujet: string): number {
	const sortie = python(
		`
import imaplib, os, re, time
m = imaplib.IMAP4('stalwart', 143)
m.login(os.environ['BOITE'], os.environ['MDP'])
# La remise d'un gros message est asynchrone : l'attente est relue, jamais supposée.
trouves = [b'']
for _ in range(90):
    m.select('INBOX', readonly=True)
    _, trouves = m.search(None, 'SUBJECT', os.environ['SUJET'])
    if trouves[0]:
        break
    time.sleep(1)
uid = trouves[0].split()[-1]
_, donnees = m.fetch(uid, '(RFC822.SIZE)')
print(re.search(rb'RFC822.SIZE (\\d+)', donnees[0]).group(1).decode(), end='')
m.logout()
`,
		{ BOITE: boite.adresse, MDP: boite.motDePasse, SUJET: sujet },
	)
	return Number(sortie)
}

export type Releve = { messages_seen?: number; messages_new?: number; messages_too_large?: number; attachments?: number; erreur?: string }

/** La relève du compte par la route interne de l'exemplaire — qui peut ne jamais répondre s'il est tué : l'échec est rendu, non levé (c'est le rouge). */
export function releverLeCompte(compte: string): Releve {
	const resultat = spawnSync(
		'docker',
		[
			'run', '--rm', '--network', reseau(), '-e', 'COMPTE', '-e', 'JETON', IMAGE, 'python', '-c',
			`
import os, urllib.error, urllib.request
requete = urllib.request.Request("http://mail-sync:8080/internal/v1/inbound-accounts/" + os.environ["COMPTE"] + "/poll", data=b"", method="POST")
requete.add_header("Authorization", "Bearer " + os.environ["JETON"])
try:
    with urllib.request.urlopen(requete, timeout=420) as r:
        print(r.read().decode(), end="")
except urllib.error.HTTPError as e:
    print('{"erreur": "HTTP ' + str(e.code) + '"}', end="")
except Exception as e:
    print('{"erreur": "' + type(e).__name__ + '"}', end="")
`,
		],
		{ encoding: 'utf8', timeout: 480_000, env: { ...process.env, COMPTE: compte, JETON } },
	)
	return JSON.parse(resultat.stdout || '{"erreur":"aucune réponse"}') as Releve
}

/** Ce que le noyau a fait de l'exemplaire. */
export function etatDeLExemplaire(): { oomKilled: boolean; code: number; redemarrages: number; enCours: boolean } {
	const [oom, code, redemarrages, enCours] = docker('inspect', EXEMPLAIRE, '--format', '{{.State.OOMKilled}} {{.State.ExitCode}} {{.RestartCount}} {{.State.Running}}').split(' ')
	return { oomKilled: oom === 'true', code: Number(code), redemarrages: Number(redemarrages), enCours: enCours === 'true' }
}

/** La mémoire de pointe de l'exemplaire en Mio (cgroup v2), ou `null` si le noyau ne la rend pas — une mesure à lire, non une condition. */
export function pointeDeMemoireMio(): number | null {
	const lue = spawnSync('docker', ['exec', EXEMPLAIRE, 'cat', '/sys/fs/cgroup/memory.peak'], { encoding: 'utf8', timeout: 30_000 })
	return lue.status === 0 ? Math.round(Number(lue.stdout.trim()) / 1024 / 1024) : null
}
