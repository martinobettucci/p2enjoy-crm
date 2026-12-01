// @verifies CRM-007 (docs/BACKLOG.md) — aucune erreur ou alerte navigateur silencieuse
// @verifies docs/SPEC-webapp.md §12.3, §14 ; docs/JOURNAL.md décision 248
// @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §4 (parcours), §8.5, §13 — la fixture
//           `connecterAvecLeLabs`, seule porte d'entrée des specs d'interface
// @verifies CRM-140 (docs/BACKLOG.md) — tranche T3 : `consommerTraceCadreIsole`, le seul message que l'instrumentation de
//           Playwright fait journaliser par un cadre sans `allow-scripts` (docs/SPEC-mail-subsystem.md §30.3, §30.11)
// @verifies INC-311 a (docs/BACKLOG.md), docs/SPEC-session-sso.md §8.4 bis — `ERREUR_RESSOURCE_HTTP[503]`, l'erreur du premier essai forcé
// @verifies CRM-161 (docs/BACKLOG.md) — la connexion n'est rendue qu'une fois la page d'arrivée au repos (docs/SPEC-espace-courant.md §2)
// @verifies CRM-001 tranche INC-299, docs/DAT.md §3.5 bis (décision 700) — `estUnCompte`, la forme d'un compte vue du navigateur
// @verifies INC-392 (docs/BACKLOG.md « Correctifs — INC-390, INC-391 et INC-392 ») — un scénario ROUGE joint le relevé de l'infrastructure à l'instant de l'échec (charge, mémoire, services redémarrés ou malsains) :
//           trois rouges de campagne n'ont jamais été reproduits seuls, et rien ne dit aujourd'hui ce que la machine faisait (docs/SPEC-test-harness.md §3.28 (c) ; docs/INCONSISTENCY_REPORT.md INC-392)

import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { expect, test as base, type Page, type Request, type TestInfo } from '@playwright/test'
import { lireEnv } from '../env'
import { MOT_DE_PASSE_SEED } from '../api/jetons'

export { expect }
export type { APIRequestContext, Page, Request, Route } from '@playwright/test'

/**
 * Un compte de la webapp tel que le navigateur l'émet (`webapp/src/lib/compter.ts`) : un `GET` avec
 * `Prefer: count=exact`, borné à zéro ligne. Il remplace le `HEAD`, que PostgREST ferme sans
 * l'annoncer (docs/DAT.md §3.5 bis, décision 700) — une preuve qui reconnaissait un compte à sa
 * méthode `HEAD` le reconnaît désormais ici.
 */
export function estUnCompte(requete: Request): boolean {
	return (
		requete.method() === 'GET' &&
		/count=exact/.test(requete.headers()['prefer'] ?? '') &&
		new URL(requete.url()).searchParams.get('limit') === '0'
	)
}

const ANOMALIES_PAR_PAGE = new WeakMap<Page, string[]>()

export const ERREUR_RESSOURCE_HTTP = {
	400: 'console.error: Failed to load resource: the server responded with a status of 400 (Bad Request)',
	// `401` AJOUTÉ PAR `CRM-057` : PostgREST rend `401` — et non `403` — à la clé ANONYME sur une
	// table ou une fonction dont `anon` n'a aucun privilège. Un visiteur non connecté qui ouvre
	// l'inbox provoque donc ce refus, que l'écran présente comme un refus et non comme une panne.
	401: 'console.error: Failed to load resource: the server responded with a status of 401 (Unauthorized)',
	403: 'console.error: Failed to load resource: the server responded with a status of 403 (Forbidden)',
	// `409` AJOUTÉ PAR `CRM-076` : PostgREST rend `409 Conflict` sur une violation de clé
	// étrangère — ici le `on delete restrict` d'une étape occupée par des cards, que l'écran
	// présente comme le refus métier qu'il est (docs/SPEC-workflow-engine.md §7 bis.4).
	409: 'console.error: Failed to load resource: the server responded with a status of 409 (Conflict)',
	416: 'console.error: Failed to load resource: the server responded with a status of 416 (Range Not Satisfiable)',
	// `503` AJOUTÉ PAR `INC-311 a` : le navigateur journalise le premier essai d'une prolongation de session que le scénario force à
	// échouer (docs/SPEC-session-sso.md §8.4 bis) ; la reprise n'efface pas cette ligne, le scénario la consomme par son nom.
	503: 'console.error: Failed to load resource: the server responded with a status of 503 (Service Unavailable)',
	// `429` AJOUTÉ PAR `CRM-127` T4 : la fonction `mail-connection-test` rend `429 too_soon` à un second test dans les
	// 30 secondes (docs/SPEC-mail-subsystem.md §23.3), que l'écran présente comme un refus et non comme une panne.
	429: 'console.error: Failed to load resource: the server responded with a status of 429 (Too Many Requests)',
} as const

export const ERREUR_CONNEXION_REFUSEE =
	'console.error: Failed to load resource: net::ERR_CONNECTION_REFUSED'

/**
 * Observe les erreurs JavaScript et les messages console que l'utilisateur ne voit pas à l'écran.
 * Le tableau rendu reste vivant jusqu'à la fermeture de la page.
 */
export function surveillerConsole(page: Page): string[] {
	const anomalies: string[] = []
	ANOMALIES_PAR_PAGE.set(page, anomalies)
	page.on('console', (message) => {
		if (['error', 'warning', 'warn'].includes(message.type())) {
			anomalies.push(`console.${message.type()}: ${message.text()}`)
		}
	})
	page.on('pageerror', (erreur) => anomalies.push(`pageerror: ${erreur.message}`))
	return anomalies
}

/**
 * Consomme une liste exacte d'erreurs que le scénario vient de provoquer et d'expliquer à
 * l'utilisateur. Rien n'est filtré globalement : un statut, un nombre ou un ordre différent
 * échoue ici, et toute anomalie postérieure reste disponible pour le verdict final.
 */
/**
 * `CRM-140` (§30.3) : LE MESSAGE QUE LA TRACE DE PLAYWRIGHT FAIT NAÎTRE, NON L'APPLICATION. MESURÉ le 2026-11-11 par une
 * sonde isolée : le même cadre `sandbox` sans `allow-scripts` ne journalise RIEN sans trace, et journalise ce message une
 * fois par document chargé dès que `tracing.start({ snapshots: true })` est actif — le capteur d'instantanés injecte un
 * script dans chaque cadre, et Chromium le bloque. La configuration garde la trace en cas d'échec (`retain-on-failure`) :
 * la couper retirerait le diagnostic. Le message est donc consommé, NOMMÉ, et seul : toute autre anomalie reste fatale.
 */
export const ERREUR_TRACE_CADRE_ISOLE =
	"console.error: Blocked script execution in 'about:srcdoc' because the document's frame is sandboxed and the 'allow-scripts' permission is not set."

/** Retire les occurrences de `ERREUR_TRACE_CADRE_ISOLE`, et laisse toute autre anomalie au contrôle de fin de test. */
export function consommerTraceCadreIsole(page: Page): void {
	const anomalies = ANOMALIES_PAR_PAGE.get(page) ?? []
	const autres = anomalies.filter((anomalie) => anomalie !== ERREUR_TRACE_CADRE_ISOLE)
	anomalies.length = 0
	anomalies.push(...autres)
}

/**
 * `INC-382` : le message de la trace arrive avec le DOCUMENT du cadre, qui se charge à part de l'écran. Un scénario qui consomme TOUT DE SUITE après une assertion sur l'écran (qui n'attend
 * pas le cadre) peut voir le message arriver après la consommation, et la fixture échouer à son contrôle de fin (observé une fois sur deux en campagne). Celui-ci attend que le cadre du message ouvert
 * ait RENDU son document (le message, journalisé à sa création, est alors arrivé : les événements d'une même page sont ordonnés), PUIS consomme ; le message nommé reste seul toléré.
 * À n'employer que là où le message ouvert PORTE son cadre : où aucun n'est monté (un fil endormi, un message fermé), il n'y a rien à attendre, et l'appel immédiat
 * ci-dessus est le bon (`e2e/ui/sommeil-fil.spec.ts`). Prouvé par `e2e/ui/cadre-isole-tardif.spec.ts` (le stockage retardé de 2,5 s).
 */
export async function consommerTraceCadreIsoleApresRendu(page: Page): Promise<void> {
	await expect(page.frameLocator('[data-testid="inbox-corps-cadre"]').locator('body')).toBeVisible()
	consommerTraceCadreIsole(page)
}

export function autoriserErreursConsole(page: Page, attendues: readonly string[]): void {
	const anomalies = ANOMALIES_PAR_PAGE.get(page) ?? []
	expect(anomalies, 'les seules erreurs console sont celles que le scénario vient de vérifier').toEqual(
		attendues,
	)
	anomalies.length = 0
}

/**
 * `INC-392` — LE RELEVÉ DE L'INFRASTRUCTURE À L'INSTANT D'UN ÉCHEC. Trois scénarios rougissent en campagne et jamais seuls (`etat-messagerie`, `actions-groupees-inbox`, `pieces-non-analysees`) : leur cause est
 * « l'ordre ou la charge, sans preuve ». Ce relevé est joint au scénario ROUGE — jamais à un vert, et il ne modifie aucun verdict : la charge de la machine, la mémoire, et les services de la pile qui ne sont pas sains
 * ou ont redémarré. Aucune donnée personnelle, aucun secret : des nombres et des noms de services.
 */
export function releverLInfrastructure(): string {
	const lignes: string[] = []
	try {
		lignes.push(`charge (1, 5, 15 min) : ${readFileSync('/proc/loadavg', 'utf8').split(' ').slice(0, 3).join(' ')}`)
		const memoire = readFileSync('/proc/meminfo', 'utf8')
		const mio = (cle: string): number => Math.round(Number(new RegExp(`^${cle}:\\s+(\\d+) kB`, 'm').exec(memoire)?.[1] ?? 0) / 1024)
		lignes.push(`mémoire : ${mio('MemAvailable')} Mio disponibles sur ${mio('MemTotal')} Mio ; échange utilisé : ${mio('SwapTotal') - mio('SwapFree')} Mio`)
	} catch (cause) {
		lignes.push(`charge et mémoire illisibles : ${cause instanceof Error ? cause.message : String(cause)}`)
	}
	try {
		const services = execFileSync('docker', ['ps', '--format', '{{.Names}}\t{{.Status}}'], { encoding: 'utf8', timeout: 10_000 })
			.split('\n')
			.filter((ligne) => ligne !== '' && !/\(healthy\)|Up [^(]*$/.test(ligne.split('\t')[1] ?? ''))
		lignes.push(`services ni sains ni simplement démarrés : ${services.length === 0 ? 'aucun' : services.join(' ; ')}`)
		const redemarres = execFileSync('docker', ['ps', '-q'], { encoding: 'utf8', timeout: 10_000 })
			.split('\n')
			.filter((id) => id !== '')
			.map((id) => execFileSync('docker', ['inspect', id, '--format', '{{.Name}} {{.RestartCount}} {{.State.OOMKilled}}'], { encoding: 'utf8', timeout: 10_000 }).trim())
			.filter((ligne) => !/ 0 false$/.test(ligne))
		lignes.push(`services redémarrés ou tués par le noyau : ${redemarres.length === 0 ? 'aucun' : redemarres.join(' ; ')}`)
	} catch (cause) {
		lignes.push(`services illisibles : ${cause instanceof Error ? cause.message.split('\n')[0] : String(cause)}`)
	}
	return lignes.join('\n')
}

async function joindreLeReleve(testInfo: TestInfo): Promise<void> {
	const releve = releverLInfrastructure()
	console.log(`[INC-392 relevé] ${testInfo.titlePath.slice(1).join(' › ')}\n${releve.split('\n').map((ligne) => `  ${ligne}`).join('\n')}`)
	await testInfo.attach('releve-infrastructure', { body: releve, contentType: 'text/plain' })
}

/** Chaque scénario UI reçoit une page dont la console fait partie du verdict. */
export const test = base.extend({
	page: async ({ page }, utiliser, testInfo) => {
		const anomalies = surveillerConsole(page)
		await utiliser(page)
		// `INC-392` : un scénario rouge — l'échec est déjà inscrit — joint le relevé de la machine ; un vert n'en porte pas.
		if (testInfo.status !== testInfo.expectedStatus && testInfo.status !== 'skipped') await joindreLeReleve(testInfo)
		expect(anomalies, 'aucun warning, error ou pageerror ne reste dans le navigateur').toEqual([])
	},
})

const EMETTEUR_SSO = lireEnv('SSO_OIDC_ISSUER')
const HOTE_SSO = new URL(EMETTEUR_SSO).hostname

/**
 * Se connecte comme une personne : `/connexion`, « Se connecter avec LeLabs », la VRAIE page de
 * connexion du Keycloak de développement, puis le retour et l'échangeur de session
 * (docs/SPEC-session-sso.md §4). Aucune session n'est fabriquée.
 *
 * Les cookies du realm sont oubliés d'abord : une session LeLabs vivante reconnecterait sans
 * formulaire la personne PRÉCÉDENTE — c'est voulu en production (§8.5), pas dans une preuve qui
 * change de compte. Avec `naviguer: false`, la page est déjà sur `/connexion`, où une adresse de
 * retour a été retenue.
 */
export async function connecterAvecLeLabs(
	page: Page,
	adresse: string,
	options: { readonly naviguer?: boolean } = {},
): Promise<void> {
	await page.context().clearCookies({ domain: HOTE_SSO })
	if (options.naviguer !== false) await page.goto('/connexion')
	await page.getByRole('button', { name: 'Se connecter avec LeLabs' }).click()
	await page.waitForURL((url) => url.href.startsWith(EMETTEUR_SSO))
	await page.locator('#username').fill(adresse)
	await page.locator('#password').fill(MOT_DE_PASSE_SEED)
	await page.locator('#kc-login').click()
	await expect(page.getByRole('button', { name: 'Se déconnecter' })).toBeVisible()
	// `CRM-161` : la page d'arrivée (l'accueil, qui mesure le guide de démarrage) charge encore ses lectures quand l'en-tête
	// paraît. Un scénario qui écoute alors le réseau pour une AUTRE page y captait ces lectures-là (« le premier URL
	// `channels` » était le comptage de l'accueil) : la connexion n'est rendue qu'une fois la page d'arrivée au repos.
	await page.waitForLoadState('networkidle')
}
