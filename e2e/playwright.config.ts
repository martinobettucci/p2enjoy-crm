// @spec CRM-007 (docs/BACKLOG.md) — harnais E2E de la coquille et des captures
// @spec CRM-008 (docs/BACKLOG.md) — projets Playwright, déclaration du webServer, rapport HTML
// @spec CRM-091 (docs/BACKLOG.md) — build de preuve configuré pour le Keycloak de développement
// @spec CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §8.6 — relais de l'échangeur au `vite preview`
// @spec INC-401 (docs/BACKLOG.md) — la garde du port de prévisualisation avant le build (docs/SPEC-test-harness.md §3.31)
// @spec CRM-117 (docs/BACKLOG.md) — tranche T4.0 : le projet `manuel`, qui produit les images du manuel (docs/SPEC-manual.md §11.4)
// @spec docs/SPEC-test-harness.md §4 (projets), §4.2 (webServer), §5 (rapport)
// @spec docs/SPEC-webapp.md §13 (commandes), §14 (preuves) ; docs/DESIGN_SYSTEM.md §11 (captures)
// @spec README.md §7 (tests)
//
// Trois projets sont déclarés : `api`, qui parle directement à Kong ; `mail`, qui parle aux
// serveurs de messagerie ; et `ui`, qui exerce l'application construite et servie.
//
// Le projet `mail` était annoncé par README.md §7 et laissé non déclaré par CRM-008, faute de
// sujet à exercer (docs/INCONSISTENCY_REPORT.md, INC-023). `CRM-050` lui en donne un : Stalwart,
// ses boîtes et ClamAV existent, et le projet les éprouve par le protocole. L'aller-retour
// d'email complet reste dû par CRM-054 et CRM-058.
//
// Le serveur sous test sert le **build de production**, pas le serveur de développement : ce
// qui est éprouvé doit être ce qui sera déployé. Le build est refait à chaque exécution, avec
// les mêmes variables que celles injectées ici — une preuve obtenue sur un `dist` périmé ne
// prouverait rien.

import { defineConfig, devices } from '@playwright/test'
import { execFileSync } from 'node:child_process'
import { join } from 'node:path'
import { RACINE, cleAnonyme, lireEnv, portPrevisualisation, urlApi } from './env'
import { verifierLePortReel } from '../scripts/lib/garde-port.mjs'

// @spec INC-177 (docs/BACKLOG.md « Correctif arbitré le 2026-11-25 — INC-177 »), docs/SPEC-test-harness.md §3.9
// LE VERROU DE CAMPAGNE. Une exécution Playwright mesure la base et le `webapp/dist` qu'une autre campagne mesure peut-être :
// lancées de front, elles rendent des verdicts qui ne disent rien du produit. La configuration est chargée par le processus
// principal AVANT tout scénario, et c'est là que la garde se pose : sans jeton, elle prend le verrou pour la durée de ce
// processus et le rend à sa sortie ; avec le jeton d'une campagne qui l'a ouvert (`scripts/lib/campagne.sh ouvrir -- …`), elle
// traverse ; sous un verrou vivant d'une autre campagne, elle refuse et nomme le détenteur. Les workers rechargent ce fichier
// et héritent du jeton posé ici : ils traversent.
function garderLaCampagne(): void {
	// `--list` ÉNUMÈRE sans exécuter : il ne mesure ni la base ni `webapp/dist`, et un harnais qui dérive ses comptes de cette liste (`scripts/lib/decomptes.sh`,
	// INC-297) le lance PENDANT une campagne — le refuser rendrait un décompte vide, donc un verdict faux.
	if (process.argv.includes('--list')) return
	const script = join(RACINE, 'scripts', 'lib', 'campagne.sh')
	let sortie: string
	try {
		sortie = execFileSync(
			script,
			['garde', 'playwright', '--pid', String(process.pid), '--commande', `playwright ${process.argv.slice(2).join(' ')}`.trim()],
			{ encoding: 'utf8', env: { ...process.env, CAMPAGNE_PORT_APERCU: String(portPrevisualisation()) }, stdio: ['ignore', 'pipe', 'pipe'] },
		)
	} catch (erreur) {
		const echec = erreur as { status?: number | null; stderr?: Buffer | string; message: string }
		if (echec.status === 75) throw new Error(String(echec.stderr ?? echec.message))
		// Un échec d'infrastructure (script absent, hôte sans bash) ne se tait pas, mais ne bloque pas une preuve légitime.
		process.stderr.write(`campagne : la garde n'a pas pu être posée (${echec.message}) ; les preuves continuent sans verrou.\n`)
		return
	}
	const jeton = /^CAMPAGNE_JETON=(.+)$/m.exec(sortie)?.[1]
	if (jeton === undefined) return
	process.env['CAMPAGNE_JETON'] = jeton
	if (/^CAMPAGNE_OUVERT=1$/m.test(sortie)) {
		process.once('exit', () => {
			try {
				execFileSync(script, ['liberer-jeton', jeton], { stdio: 'ignore' })
			} catch (erreur) {
				process.stderr.write(`campagne : le verrou n'a pas pu être rendu (${(erreur as Error).message}) ; il sera repris au prochain passage.\n`)
			}
		})
	}
}
garderLaCampagne()

// @spec CRM-008 (docs/BACKLOG.md) — INC-084, décision 282
// Playwright force la couleur de ses sous-processus. L'environnement de l'appelant peut demander
// NO_COLOR ; laisser les deux variables atteindre Node produit un avertissement avant chaque
// webServer et chaque worker. Cette suppression reste locale au processus du harnais.
delete process.env['NO_COLOR']

// `CRM-115` T4 : le port de l'emplacement de la pile, lu dans `.env` quand l'appelant ne le pose pas.
const PORT = portPrevisualisation()
const URL_BASE = `http://127.0.0.1:${PORT}`

const URL_API = urlApi()
const CLE_ANONYME = cleAnonyme()

/**
 * Projets demandés par l'appelant, déclarés et non déduits.
 *
 * Mesuré (docs/SPEC-test-harness.md §4.2, docs/JOURNAL.md décision 49) : Playwright 1.62.1
 * démarre le `webServer` pour **toute** exécution, quel que soit le filtre `--project` ; et la
 * configuration est réévaluée dans chaque worker, où `process.argv` ne contient pas ce filtre.
 * Le besoin ne peut donc pas être déduit — il est déclaré par le script npm qui lance
 * l'exécution.
 *
 * Variable absente : tous les projets sont supposés demandés, donc le serveur est déclaré.
 * C'est le défaut sûr — une invocation directe de `playwright test` continue de fonctionner.
 */
const PROJETS_DEMANDES = (process.env['E2E_PROJETS'] ?? 'api,mail,ui')
	.split(',')
	.map((nom) => nom.trim())
	.filter((nom) => nom.length > 0)

/** `ui` et `manuel` ont besoin de l'application construite et servie. */
const SERVEUR_REQUIS = PROJETS_DEMANDES.includes('ui') || PROJETS_DEMANDES.includes('manuel')

/**
 * Chemin d'un Chromium **fourni par l'environnement**, employé à la place de celui que Playwright
 * télécharge — `CRM-041`, `docs/SPEC-test-harness.md` §4.4 bis.
 *
 * MOTIF MESURÉ, et il n'est pas théorique. Sur une image qui préinstalle ses navigateurs et
 * interdit `playwright install`, Playwright 1.62.1 réclame la révision qu'il épingle — `Executable
 * doesn't exist at …/chromium_headless_shell-1234/…` — et **tous** les scénarios `ui` échouent au
 * lancement, y compris ceux livrés par les unités précédentes. Aucune preuve d'interface n'est
 * alors exécutable, quel que soit l'état du code, et la Definition of Done de toute unité touchant
 * l'écran devient inatteignable pour une raison qui ne regarde pas le produit.
 *
 * Variable **absente : rien ne change**. Playwright résout le navigateur comme il l'a toujours
 * fait, et le poste du responsable n'est pas touché. Ce n'est donc pas une dérogation permanente
 * inscrite dans le dépôt, mais une porte que l'environnement d'exécution ouvre lui-même.
 *
 * Ce que cette porte **ne fait pas** : elle ne désactive aucun contrôle, ne saute aucun scénario et
 * ne substitue aucune réponse. Une preuve obtenue par ce chemin exerce le même build, la même API
 * et les mêmes assertions ; seul le binaire du navigateur diffère, et sa révision est alors nommée
 * dans le compte rendu de livraison.
 */
const CHROMIUM_FOURNI = (process.env['PLAYWRIGHT_CHROMIUM_PATH'] ?? '').trim()

// `INC-401` (docs/SPEC-test-harness.md §3.31) : LA GARDE DU PORT, au chargement de la configuration par le processus PRINCIPAL — pas dans la commande du serveur : Playwright sonde l'adresse AVANT de lancer la commande, et refuse
// (« is already used ») sans nommer personne. Un `vite preview` laissé orphelin par un harnais tué par un délai (TERM puis KILL) occupe le port ; la garde refuse et NOMME le détenteur — pid, ligne de commande, parent, âge —, elle ne tue rien.
// Les workers rechargent ce fichier (`TEST_WORKER_INDEX` posé) et n'ont pas à la rejouer ; `--list` n'exécute rien.
if (SERVEUR_REQUIS && process.env['TEST_WORKER_INDEX'] === undefined && !process.argv.includes('--list')) {
	const verdict = verifierLePortReel(PORT)
	if (!verdict.libre) throw new Error(verdict.message)
	if (verdict.avertissement !== undefined) process.stderr.write(`${verdict.avertissement}\n`)
}

const serveur = {
	command: 'npm run build && npm run preview',
	url: URL_BASE,
	cwd: RACINE,
	reuseExistingServer: false,
	timeout: 120_000,
	env: {
		VITE_SUPABASE_URL: URL_API,
		VITE_SUPABASE_ANON_KEY: CLE_ANONYME,
		// Connexion unique (CRM-092, docs/SPEC-session-sso.md §10) : le Keycloak de développement, dont le
		// realm autorise exactement l'origine de ce `vite preview` (keycloak/README.md).
		VITE_SSO_ISSUER: process.env['VITE_SSO_ISSUER'] ?? lireEnv('SSO_OIDC_ISSUER'),
		VITE_SSO_CLIENT_ID: process.env['VITE_SSO_CLIENT_ID'] ?? lireEnv('SSO_OIDC_CLIENT_ID'),
		WEBAPP_PREVIEW_PORT: String(PORT),
		// Le `vite preview` relaie l'échangeur de session vers Kong, sur l'origine de la webapp
		// (docs/SPEC-session-sso.md §8.6) : le cookie de la poignée y est posé comme en production.
		API_RELAIS_SESSION: URL_API,
	},
}

export default defineConfig({
	outputDir: join(import.meta.dirname, 'test-results'),
	fullyParallel: false,
	forbidOnly: true,
	retries: 0,
	workers: 1,
	// `open: 'never'` : une commande de test ne doit pas tenter d'ouvrir un navigateur, encore
	// moins sur une machine sans affichage. Le rapport se consulte par `npm run e2e:report`.
	reporter: [
		['list'],
		['html', { outputFolder: join(import.meta.dirname, 'report'), open: 'never' }],
	],
	use: {
		// Les traces et vidéos ne sont conservées qu'en cas d'échec : ce sont des pièces de
		// diagnostic, pas des artefacts de livraison.
		trace: 'retain-on-failure',
		video: 'retain-on-failure',
	},
	projects: [
		{
			name: 'api',
			testDir: join(import.meta.dirname, 'api'),
			// Le contrôle du serveur LLM RÉEL n'appartient à aucune campagne (`CRM-097`, docs/SPEC-ia.md §8) : il
			// n'est même pas énuméré sans `IA_SERVEUR_REEL=1`, sans quoi le harnais compterait un scénario ignoré.
			testIgnore: process.env['IA_SERVEUR_REEL'] === '1' ? [] : ['**/ia-reel.spec.ts'],
			// Aucun navigateur : ce projet n'emploie que le contexte de requête de Playwright.
			use: { baseURL: URL_API },
		},
		{
			// Messagerie : ce projet ne parle qu'aux serveurs — Stalwart, ClamAV, Roundcube. Il
			// n'a besoin ni du build de la webapp ni du `webServer`, et `CRM-050` le déclare
			// pour la première fois (docs/SPEC-mail-subsystem.md §11.9). Son unique scénario
			// d'interface — Roundcube — emploie un navigateur, d'où le même `device` que `ui`.
			name: 'mail',
			testDir: join(import.meta.dirname, 'mail'),
			use: {
				...devices['Desktop Chrome'],
				...(CHROMIUM_FOURNI === ''
					? {}
					: { launchOptions: { executablePath: CHROMIUM_FOURNI } }),
			},
		},
		{
			name: 'ui',
			testDir: join(import.meta.dirname, 'ui'),
			use: {
				baseURL: URL_BASE,
				...devices['Desktop Chrome'],
				...(CHROMIUM_FOURNI === ''
					? {}
					: { launchOptions: { executablePath: CHROMIUM_FOURNI } }),
			},
		},
		{
			// Les images du manuel — `CRM-117` T4, docs/SPEC-manual.md §11.4. Ces scénarios PRODUISENT des images et leur
			// manifeste ; ils ne prouvent rien eux-mêmes et ne sont pas comptés dans les campagnes de non-régression :
			// la preuve est `scripts/verify-manual.sh`. Projet demandé explicitement (`E2E_PROJETS=manuel`), jamais par
			// défaut.
			name: 'manuel',
			testDir: join(import.meta.dirname, 'manuel'),
			use: {
				baseURL: URL_BASE,
				...devices['Desktop Chrome'],
				viewport: { width: 1440, height: 900 },
				// Le manuel s'adresse à une équipe francophone : ses images montrent les contrôles natifs du navigateur en
				// français, comme sur son écran — « Choisir un fichier », « jj/mm/aaaa ». Chromium les tire de la langue de
				// son environnement, et seul le Chromium complet en porte les ressources : la coquille sans interface
				// (`chromium-headless-shell`) les écrit en anglais quoi qu'on lui dise (docs/SPEC-manual.md §11.4).
				locale: 'fr-FR',
				...(CHROMIUM_FOURNI === '' ? { channel: 'chromium' } : {}),
				launchOptions: {
					env: { ...process.env, LANGUAGE: 'fr', LANG: 'fr_FR.UTF-8', LC_ALL: 'fr_FR.UTF-8' },
					...(CHROMIUM_FOURNI === '' ? {} : { executablePath: CHROMIUM_FOURNI }),
				},
			},
		},
	],
	...(SERVEUR_REQUIS ? { webServer: serveur } : {}),
})

export const CONFIGURATION_PREUVES = { urlApi: URL_API, PORT, SERVEUR_REQUIS }
