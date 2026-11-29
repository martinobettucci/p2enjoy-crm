// @verifies CRM-077 (docs/BACKLOG.md), dixième tranche — docs/SPEC-corbeille.md §8.4 : une ligne en corbeille n'est lisible que par
//           l'administratrice et l'auteur du retrait (révision des comptes ci-dessous)
// @verifies CRM-021 (docs/BACKLOG.md) — channels : CRUD, ordre, archivage, cloisonnement
// @verifies docs/SPEC-channels.md §7 (contrat d'API mesuré, lignes b à o), §3 (ordre), §4, §2.4
// @verifies docs/SPEC-permissions-rls.md §7 (preuves de refus n° 3 et n° 11)
// @verifies docs/SPEC-test-harness.md §4.3 (projet `api`, hors interface)
// @verifies CLAUDE.md §10 (toute règle d'accès se prouve hors interface, avec le jeton réel)
//
// Ces scénarios exercent le backend **sans passer par l'interface**, avec les jetons réels des
// trois profils seedés, obtenus par la véritable route de connexion. Aucun navigateur n'est lancé.
//
// Ils reprennent une à une les quatorze lignes du tableau de `docs/SPEC-channels.md` §7, qui sont
// des **mesures** et non des prévisions : la spécification a été écrite après les avoir observées
// sur une table sonde, et ces scénarios les rejouent contre la table réelle.
//
// Ce que ce fichier ne fait jamais : prouver un refus avec la clé de service. Elle contourne la
// RLS, et ne sert donc qu'à **constater l'état de la base** — indispensable, car un « zéro ligne »
// sur une table vide serait vrai que la RLS refuse ou qu'elle autorise tout (décision 50).

import { expect, test, type APIRequestContext } from '@playwright/test'
import { COMPTES_SEED, enTetesAnonymes, enTetesAuthentifies, enTetesService, jetonDe } from './jetons'

/** Le workspace du seed socle (`docs/SPEC-seed.md` §2). */
const WORKSPACE_SEED = '5eed0000-0000-4000-8000-000000000001'

/** Le workflow par défaut du seed, auquel `CRM-031` rattache les six channels (§3.9). */
const WORKFLOW_SEED = '5eed0000-0000-4000-8000-000000000051'

/** Les tracks du seed qui portent des channels (`docs/SPEC-channels.md` §8). */
const TRACK_CONSEIL = '5eed0000-0000-4000-8000-000000000021'
const TRACK_STUDIO = '5eed0000-0000-4000-8000-000000000022'
const TRACK_FORMATION = '5eed0000-0000-4000-8000-000000000023'

/** Les channels actifs de `conseil-ia`, dans l'ordre de leur `position`. */
const CHANNELS_CONSEIL_ACTIFS = ['prospection', 'grands-comptes']
const CHANNEL_ARCHIVE = 'appels-offres'

/**
 * Le channel EN CORBEILLE du seed, et son frère resté VIVANT — `CRM-077`, `docs/SPEC-seed.md` §10.
 *
 * Tous deux sont sous le track `legacy-2023`, lui-même en corbeille, et ils démontrent les deux
 * situations que le §3.3 de `docs/SPEC-corbeille.md` distingue : l'un est horodaté et sa
 * restauration est refusée, l'autre ne l'est PAS et n'est injoignable que parce que son track ne
 * se résout plus.
 */
const CHANNEL_CORBEILLE = 'annexes-2023'
const CHANNEL_ENFANT_VIVANT = 'dossiers-2023'

const CHEMIN = '/rest/v1/channels'

type Channel = {
	id: string
	slug: string
	name: string
	position: number
	workflow_id: string | null
	archived_at: string | null
	/** `CRM-077` — corbeille. INDÉPENDANTE d'`archived_at` (`docs/SPEC-corbeille.md` §3.1). */
	deleted_at: string | null
	track_id: string
	workspace_id: string
}

/**
 * Crée un second workspace, son track et son channel, avec la clé de service.
 *
 * Il n'existe **aucun** moyen de les créer autrement : aucune politique n'autorise la création
 * d'un workspace par un client, et c'est voulu — `CRM-012` en décidera. Le fait est nommé ici
 * plutôt que masqué, comme `e2e/api/tracks.spec.ts` le fait déjà.
 */
async function poserWorkspaceB(
	requete: APIRequestContext,
	suffixe: string,
): Promise<{ workspaceId: string; trackId: string; workflowId: string }> {
	// Le suffixe complète un UUID : il vaut exactement cinq caractères hexadécimaux, sinon
	// l'identifiant produit est trop court et PostgREST refuse la requête en `400` — un échec qui
	// ressemblerait à un refus d'autorisation sans en être un.
	if (!/^[0-9a-f]{5}$/.test(suffixe)) throw new Error(`suffixe invalide : ${suffixe}`)
	const workspaceId = `c0000000-0000-4000-8000-0000000${suffixe}`
	const trackId = `c0000000-0000-4000-8000-0000001${suffixe}`
	// `CRM-033` rend `channels.workflow_id` obligatoire : la fixture de B doit porter un workflow,
	// sans quoi aucun channel n'y est créable (docs/SPEC-workflow-engine.md §4.12.5).
	const workflowId = `c0000000-0000-4000-8000-0000002${suffixe}`

	const ws = await requete.post('/rest/v1/workspaces', {
		headers: { ...enTetesService(), 'Content-Type': 'application/json' },
		data: { id: workspaceId, name: `Workspace CH B ${suffixe}`, slug: `workspace-ch-b-${suffixe}` },
	})
	expect(ws.status(), 'la fixture du workspace B doit être posée').toBeLessThan(300)
	const tr = await requete.post('/rest/v1/tracks', {
		headers: { ...enTetesService(), 'Content-Type': 'application/json' },
		data: {
			id: trackId,
			workspace_id: workspaceId,
			name: 'Track du workspace B',
			slug: 'track-ch-b',
			position: 1,
		},
	})
	expect(tr.status(), 'la fixture du track de B doit être posée').toBeLessThan(300)
	const wf = await requete.post('/rest/v1/workflows', {
		headers: { ...enTetesService(), 'Content-Type': 'application/json' },
		data: { id: workflowId, workspace_id: workspaceId, name: 'Workflow de B', scope: 'global' },
	})
	expect(wf.status(), 'la fixture du workflow de B doit être posée').toBeLessThan(300)
	return { workspaceId, trackId, workflowId }
}

/** Retire ce que le scénario a créé, pour que la base reste conforme au seed. */
async function retirerWorkspaceB(requete: APIRequestContext, workspaceId: string): Promise<void> {
	await requete.delete(`/rest/v1/workspaces?id=eq.${workspaceId}`, { headers: enTetesService() })
}

test.describe('C0 — la table contient réellement des lignes', () => {
	// Condition de validité de tout ce qui suit (décision 50).
	// RÉVISÉ PAR `CRM-077`, non retiré : le seed pose désormais DEUX channels de plus, sous le track
	// `legacy-2023` lui-même en corbeille (`docs/SPEC-seed.md` §10). Le compte passe de six à huit
	// et les tracks porteurs de trois à quatre. Les dimensions ajoutées sont ASSERTÉES plutôt que
	// tolérées : ce scénario est la condition de validité de tout le fichier.
	test('le seed a posé dix channels, dont un archivé et un en corbeille, sur quatre tracks', async ({
		request,
	}) => {
		const reponse = await request.get(
			`${CHEMIN}?select=slug,track_id,archived_at,deleted_at,workflow_id&workspace_id=eq.${WORKSPACE_SEED}`,
			{ headers: enTetesService() },
		)
		expect(reponse.status()).toBe(200)
		const lignes = (await reponse.json()) as Channel[]
		// RÉVISÉ PAR `CRM-068` T3a (décision 51) : le channel « Checklists » du track `studio-web` (`docs/SPEC-seed.md` §28,
	// décision 755), servi par son propre workflow global, s'ajoute au jeu ; l'objet de l'assertion ne bouge pas.
		// RÉVISÉ PAR `CRM-130` T4 (décision 51) : le channel « Couloirs » du track `studio-web` (`docs/SPEC-seed.md` §59) porte le jeu à dix.
		expect(lignes).toHaveLength(10)
		expect(lignes.filter((c) => c.archived_at !== null)).toHaveLength(1)
		expect(lignes.filter((c) => c.deleted_at !== null)).toHaveLength(1)
		expect(lignes.find((c) => c.deleted_at !== null)?.slug).toBe(CHANNEL_CORBEILLE)
		expect(new Set(lignes.map((c) => c.track_id)).size).toBe(4)
		// L'ENFANT DU §3.3 N'EST PAS HORODATÉ, et c'est le point le plus facile à manquer :
		// `dossiers-2023` est, en colonne, parfaitement vivant. Il n'est injoignable que parce que
		// son track ne se résout plus. Descendre l'horodatage sur les enfants rendrait la
		// restauration ambiguë — cette assertion serait la première à le dire.
		expect(lignes.find((c) => c.slug === CHANNEL_ENFANT_VIVANT)?.deleted_at ?? null).toBeNull()
		// INC-029 est SOLDÉE par `CRM-033` : `workflow_id` est désormais obligatoire, et aucun
		// channel du seed n'est sans workflow. L'assertion « les six suivent le workflow par
		// défaut », posée par `CRM-031`, est **révisée** et non supprimée : `prospection` suit
		// depuis `CRM-033` la copie de portée `track` de son propre track, sans quoi le cas accepté
		// le plus intéressant de la règle du §4.12 serait documenté sans être démontrable.
		//
		// RÉVISÉ DE NOUVEAU PAR `CRM-077` : les deux channels du track en corbeille naissent
		// rattachés au workflow par défaut comme les autres — la contrainte `NOT NULL` de
		// `CRM-033` ne connaît pas la corbeille. Sept sur huit suivent donc le global ; le
		// huitième reste `prospection`, sur la copie de portée `track`.
		expect(lignes.every((c) => c.workflow_id !== null)).toBe(true)
		//
		// RÉVISÉ PAR `CRM-068` T3a (décision 51) : le neuvième, « Checklists », suit le workflow de démonstration des
		// checklists (`docs/SPEC-seed.md` §28). Deux channels hors du global : `prospection` et lui.
		// RÉVISÉ PAR `CRM-130` T4 (décision 51) : le dixième, « Couloirs » (`docs/SPEC-seed.md` §59), suit le workflow par défaut : huit sur dix.
		expect(lignes.filter((c) => c.workflow_id === WORKFLOW_SEED)).toHaveLength(8)
		expect(lignes.filter((c) => c.workflow_id !== WORKFLOW_SEED).map((c) => c.slug).sort()).toEqual(['checklists', 'prospection'])
	})
})

test.describe('C1 — lecture (docs/SPEC-channels.md §7, lignes b, c, d)', () => {
	test('ligne b — PREUVE DE REFUS N° 11 : l’anonyme ne lit aucun channel', async ({ request }) => {
		const reponse = await request.get(`${CHEMIN}?select=*`, { headers: enTetesAnonymes() })

		// Le refus se manifeste par zéro ligne, **pas** par une erreur : les deux formes sont
		// vérifiées séparément (docs/SPEC-permissions-rls.md §7, dernier paragraphe).
		expect(reponse.status()).toBe(200)
		expect(await reponse.json()).toEqual([])
	})

	// RÉVISÉ À `CRM-012`, non retiré : le seed pose désormais des droits fins
	// (docs/SPEC-seed.md §2.11), et Farida Nowak ne voit plus les six channels. Ce que ce
	// scénario prouvait est conservé pour les deux profils qu'aucun droit fin ne vise ; le cas
	// du `viewer` est prouvé séparément, ci-dessous.
	for (const compte of COMPTES_SEED.filter((c) => c.role !== 'viewer')) {
		test(`lignes c et d — ${compte.role} lit les channels de son workspace`, async ({
			request,
		}) => {
			const jeton = await jetonDe(compte.adresse)
			// Révisé le 2026-11-21 (`CRM-161` T2.b, docs/SPEC-seed.md §55, décision 51) : la lecture nomme l'espace du seed ; Camille administre aussi « Studio Lumen ».
			const reponse = await request.get(`${CHEMIN}?select=slug&workspace_id=eq.${WORKSPACE_SEED}`, {
				headers: enTetesAuthentifies(jeton),
			})

			expect(reponse.status()).toBe(200)
			const lignes = (await reponse.json()) as Channel[]
			// Les huit pour l'administratrice, archivé ET mis en corbeille compris : c'est le **filtre de
			// la barre d'onglets** qui masque l'archivé, pas la politique de lecture.
			// RÉVISÉ PAR `CRM-077` DIXIÈME TRANCHE (`docs/SPEC-corbeille.md` §8.4, décision 707) : une
			// ligne en corbeille n'est plus lisible que par l'administratrice et l'auteur du retrait. Le
			// `business_developer` ne lit donc plus `annexes-2023`, retiré par l'administratrice : sept.
			const enCorbeilleLu = compte.role === 'admin'
			// RÉVISÉ PAR `CRM-068` T3a (décision 51) : le channel « Checklists » du track `studio-web` (`docs/SPEC-seed.md` §28,
			// décision 755), servi par son propre workflow global, s'ajoute au jeu ; l'objet de l'assertion ne bouge pas.
			// RÉVISÉ PAR `CRM-130` T4 (décision 51) : le channel « Couloirs » (`docs/SPEC-seed.md` §59) s'ajoute au jeu.
			expect(lignes).toHaveLength(enCorbeilleLu ? 10 : 9)
			if (enCorbeilleLu) expect(lignes.map((c) => c.slug)).toContain('annexes-2023')
			else expect(lignes.map((c) => c.slug)).not.toContain('annexes-2023')
			// Lire n'exige pas d'écrire : le `business_developer` voit ce que voit l'admin.
			expect(lignes.map((c) => c.slug)).toContain(CHANNEL_ARCHIVE)
		})
	}

	test('le `viewer` seedé ne voit que sept channels, dont un rouvert sous un track fermé', async ({
		request,
	}) => {
		// LE SCÉNARIO LE PLUS INSTRUCTIF DE CE FICHIER, et il porte sur les données du seed.
		// Farida Nowak est écartée de `conseil-ia` par un droit fin de **track**, ce qui masque
		// ses trois channels ; un droit fin de **channel** lui rouvre `prospection`, et lui seul.
		// « Le plus spécifique gagne » vaut dans les deux sens (§3.1).
		const jeton = await jetonDe(COMPTES_SEED[2].adresse)
		// Révisé le 2026-11-21 (`CRM-161` T2.b, docs/SPEC-seed.md §55, décision 51) : la lecture nomme l'espace du seed ; Camille administre aussi « Studio Lumen ».
		const reponse = await request.get(`${CHEMIN}?select=slug&workspace_id=eq.${WORKSPACE_SEED}&order=position`, {
			headers: enTetesAuthentifies(jeton),
		})

		expect(reponse.status()).toBe(200)
		const slugs = ((await reponse.json()) as Channel[]).map((c) => c.slug).sort()
		// `refonte` et `maintenance` relèvent de `studio-web`, `inter-entreprises` de
		// `formation` : aucun droit fin ne les vise. `prospection` est le seul channel de
		// `conseil-ia` qui subsiste, et il ne subsiste que parce qu'un droit fin le rouvre.
		//
		// RÉVISÉ PAR `CRM-077` : `annexes-2023` et `dossiers-2023` s'y ajoutent. Aucun droit fin ne
		// vise leur track `legacy-2023`, et la corbeille ne restreint PAS la lecture (§2.2) : le
		// `viewer` les lit donc, comme il lit l'archivé des tracks qu'aucun droit fin ne ferme. Ce
		// que ce scénario mesure — « le plus spécifique gagne, dans les deux sens » — est intact.
		//
		// RÉVISÉ PAR `CRM-077` DIXIÈME TRANCHE (§8.4, décision 707) : `annexes-2023` en sort. Il est en
		// corbeille, retiré par l'administratrice, et la corbeille personnelle le ferme au `viewer`.
		// RÉVISÉ PAR `CRM-068` T3a (décision 51) : le channel « Checklists » du track `studio-web` (`docs/SPEC-seed.md` §28,
	// décision 755), servi par son propre workflow global, s'ajoute au jeu ; l'objet de l'assertion ne bouge pas.
		// RÉVISÉ PAR `CRM-130` T4 (décision 51) : « Couloirs » (`docs/SPEC-seed.md` §59), du track `studio-web` qu'aucun droit fin ne vise, s'y ajoute.
		expect(slugs).toEqual([
			'checklists',
			'couloirs',
			'dossiers-2023',
			'inter-entreprises',
			'maintenance',
			'prospection',
			'refonte',
		])
		// Les deux autres channels de `conseil-ia` restent masqués, l'archivé compris.
		expect(slugs).not.toContain('grands-comptes')
		expect(slugs).not.toContain(CHANNEL_ARCHIVE)
	})

	test('la requête de la barre d’onglets rend l’ordre du track, sans l’archivé', async ({
		request,
	}) => {
		// La requête est exactement celle de `webapp/src/lib/channels.ts`.
		// L'administratrice, et non plus le `viewer` : celui-ci ne voit plus qu'un des deux
		// channels actifs de `conseil-ia` depuis `CRM-012`, et l'ordre se mesure sur la liste
		// complète du track.
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const reponse = await request.get(
			`${CHEMIN}?select=id,name,slug,position&track_id=eq.${TRACK_CONSEIL}` +
				'&archived_at=is.null&order=position,name',
			{ headers: enTetesAuthentifies(jeton) },
		)
		expect(reponse.status()).toBe(200)
		const lignes = (await reponse.json()) as Channel[]
		expect(lignes.map((c) => c.slug)).toEqual(CHANNELS_CONSEIL_ACTIFS)
		expect(lignes.map((c) => Number(c.position))).toEqual([1, 2])
	})

	test('un track qui n’a qu’un channel rend une barre à un seul onglet', async ({ request }) => {
		// Cas d'affichage réel, distinct de la barre vide : c'est pour lui que le seed donne un
		// unique channel à `formation` (docs/SPEC-channels.md §8).
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const reponse = await request.get(
			`${CHEMIN}?select=slug&track_id=eq.${TRACK_FORMATION}&archived_at=is.null`,
			{ headers: enTetesAuthentifies(jeton) },
		)
		expect((await reponse.json()) as Channel[]).toHaveLength(1)
	})
})

test.describe('C2 — écriture réservée aux administrateurs (lignes e, f, g, h)', () => {
	for (const compte of COMPTES_SEED.filter((c) => c.role !== 'admin')) {
		test(`lignes e et f — ${compte.role} ne crée aucun channel : 403, code 42501`, async ({
			request,
		}) => {
			const jeton = await jetonDe(compte.adresse)
			const slug = `refus-${compte.role.replace(/_/g, '-')}`
			const reponse = await request.post(CHEMIN, {
				headers: { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' },
				data: {
					workspace_id: WORKSPACE_SEED,
					track_id: TRACK_CONSEIL,
					name: 'Refusé',
					slug,
				},
			})

			expect(reponse.status()).toBe(403)
			expect(((await reponse.json()) as { code: string }).code).toBe('42501')

			// Le refus n'a rien laissé derrière lui : constaté avec la clé de service, qui
			// contourne la RLS — sans quoi l'absence de ligne pourrait n'être qu'un refus de
			// lecture.
			const controle = await request.get(`${CHEMIN}?select=slug&slug=eq.${slug}`, {
				headers: enTetesService(),
			})
			expect(await controle.json()).toEqual([])
		})
	}

	test('ligne g — l’administrateur crée un channel, `position` attribuée par le trigger', async ({
		request,
	}) => {
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const slug = `api-cree-${Date.now()}`
		const reponse = await request.post(CHEMIN, {
			headers: {
				...enTetesAuthentifies(jeton),
				'Content-Type': 'application/json',
				Prefer: 'return=representation',
			},
			// `workflow_id` est **obligatoire** depuis `CRM-033` : le désigner fait partie du contrat
			// de création d'un channel (docs/SPEC-workflow-engine.md §4.12.5).
			data: {
				workspace_id: WORKSPACE_SEED,
				track_id: TRACK_STUDIO,
				workflow_id: WORKFLOW_SEED,
				name: 'Créé par API',
				slug,
			},
		})

		expect(reponse.status()).toBe(201)
		const [cree] = (await reponse.json()) as Channel[]
		// `studio-web` porte déjà quatre channels — `refonte`, `maintenance`, `checklists` (depuis `CRM-068` T3a) et `couloirs` (depuis `CRM-130` T4)
		// (`docs/SPEC-seed.md` §28) : le trigger place celui-ci en cinquième position **de son track**, et non à la suite de
		// tous les channels du workspace (décision 61).
		// RÉVISÉ PAR `CRM-130` T4 (décision 51) : « Couloirs » (`docs/SPEC-seed.md` §59) est le quatrième channel de `studio-web` : le nouveau est le cinquième.
		expect(Number(cree?.position)).toBe(5)
		expect(cree?.workflow_id).toBe(WORKFLOW_SEED)

		await request.delete(`${CHEMIN}?id=eq.${cree?.id}`, { headers: enTetesService() })
	})

	test('ligne h — le même slug dans le même track est refusé : 409, code 23505', async ({
		request,
	}) => {
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const reponse = await request.post(CHEMIN, {
			headers: { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' },
			data: {
				workspace_id: WORKSPACE_SEED,
				track_id: TRACK_CONSEIL,
				workflow_id: WORKFLOW_SEED,
				name: 'Doublon',
				slug: 'prospection',
			},
		})

		expect(reponse.status()).toBe(409)
		expect(((await reponse.json()) as { code: string }).code).toBe('23505')
	})

	test('le même slug dans un **autre** track est accepté : l’unicité est par track', async ({
		request,
	}) => {
		// C'est la différence de fond avec `tracks`, dont le slug est unique par workspace.
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const reponse = await request.post(CHEMIN, {
			headers: {
				...enTetesAuthentifies(jeton),
				'Content-Type': 'application/json',
				Prefer: 'return=representation',
			},
			data: {
				workspace_id: WORKSPACE_SEED,
				track_id: TRACK_STUDIO,
				workflow_id: WORKFLOW_SEED,
				name: 'Prospection du studio',
				slug: 'prospection',
			},
		})

		expect(reponse.status()).toBe(201)
		const [cree] = (await reponse.json()) as Channel[]
		await request.delete(`${CHEMIN}?id=eq.${cree?.id}`, { headers: enTetesService() })
	})
})

test.describe('C3 — le cloisonnement, garanti par la clé composite (lignes n, o)', () => {
	test('ligne n — un `workspace_id` incohérent avec le track est refusé : 409, 23503', async ({
		request,
	}) => {
		// La preuve décisive de l'unité. L'appelant est administrateur de son workspace, le track
		// existe, le workspace existe : seule la clé composite peut refuser cette ligne, et sans
		// elle la RLS cloisonnerait sur une valeur fausse (docs/SPEC-channels.md §2.4).
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const { workspaceId, trackId } = await poserWorkspaceB(request, '000c3')
		try {
			const reponse = await request.post(CHEMIN, {
				headers: { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' },
				data: {
					workspace_id: WORKSPACE_SEED,
					track_id: trackId,
					workflow_id: WORKFLOW_SEED,
					name: 'Menteur',
					slug: 'menteur',
				},
			})

			expect(reponse.status()).toBe(409)
			const corps = (await reponse.json()) as { code: string; message: string }
			expect(corps.code).toBe('23503')
			expect(corps.message).toContain('channels_track_id_workspace_id_fkey')
		} finally {
			await retirerWorkspaceB(request, workspaceId)
		}
	})

	test('ligne o — un `track_id` inexistant est refusé par la même contrainte', async ({
		request,
	}) => {
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const reponse = await request.post(CHEMIN, {
			headers: { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' },
			data: {
				workspace_id: WORKSPACE_SEED,
				track_id: '00000000-0000-4000-8000-00000000dead',
				workflow_id: WORKFLOW_SEED,
				name: 'Orphelin',
				slug: 'orphelin',
			},
		})

		expect(reponse.status()).toBe(409)
		const corps = (await reponse.json()) as { code: string; message: string }
		// Même contrainte, même code que la ligne n : la clé composite ne distingue pas « ce track
		// n'existe pas » de « ce track n'est pas dans ce workspace ». Un appelant ne peut donc pas
		// s'en servir pour deviner l'existence d'un track d'un autre workspace.
		expect(corps.code).toBe('23503')
		expect(corps.message).toContain('channels_track_id_workspace_id_fkey')
	})
})

test.describe('C4 — cloisonnement entre workspaces (lignes j, k, l)', () => {
	test('ligne j — PREUVE DE REFUS N° 3 : un membre de A ne voit aucun channel de B', async ({
		request,
	}) => {
		const { workspaceId, trackId, workflowId } = await poserWorkspaceB(request, '000c4')
		try {
			await request.post(CHEMIN, {
				headers: { ...enTetesService(), 'Content-Type': 'application/json' },
				data: {
					workspace_id: workspaceId,
					track_id: trackId,
					workflow_id: workflowId,
					name: 'Channel de B',
					slug: 'channel-b',
					position: 1,
				},
			})

			// La ligne existe : constaté avec la clé de service, sans quoi le « zéro ligne » qui
			// suit serait vrai pour la mauvaise raison (décision 50).
			const avecService = await request.get(
				`${CHEMIN}?select=slug&workspace_id=eq.${workspaceId}`,
				{ headers: enTetesService() },
			)
			expect((await avecService.json()) as Channel[]).toHaveLength(1)

			const jeton = await jetonDe(COMPTES_SEED[0].adresse)
			const reponse = await request.get(`${CHEMIN}?select=slug&workspace_id=eq.${workspaceId}`, {
				headers: enTetesAuthentifies(jeton),
			})
			expect(reponse.status()).toBe(200)
			expect(await reponse.json()).toEqual([])
		} finally {
			await retirerWorkspaceB(request, workspaceId)
		}
	})

	test('ligne k — un administrateur de A ne crée aucun channel dans B', async ({ request }) => {
		const { workspaceId, trackId } = await poserWorkspaceB(request, '000c5')
		try {
			const jeton = await jetonDe(COMPTES_SEED[0].adresse)
			const reponse = await request.post(CHEMIN, {
				headers: { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' },
				data: { workspace_id: workspaceId, track_id: trackId, name: 'Intrusion', slug: 'intrusion' },
			})

			expect(reponse.status()).toBe(403)
			expect(((await reponse.json()) as { code: string }).code).toBe('42501')
		} finally {
			await retirerWorkspaceB(request, workspaceId)
		}
	})

	test('ligne l — le `WITH CHECK` interdit de déplacer un channel vers un autre workspace', async ({
		request,
	}) => {
		const { workspaceId, trackId } = await poserWorkspaceB(request, '000c6')
		try {
			const jeton = await jetonDe(COMPTES_SEED[0].adresse)
			const reponse = await request.patch(`${CHEMIN}?slug=eq.prospection`, {
				headers: { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' },
				data: { workspace_id: workspaceId, track_id: trackId },
			})

			// Sans `WITH CHECK`, le `USING` seul aurait laissé passer : la ligne d'origine
			// appartient bien à l'appelant.
			expect(reponse.status()).toBe(403)
			expect(((await reponse.json()) as { code: string }).code).toBe('42501')

			const controle = await request.get(`${CHEMIN}?select=workspace_id&slug=eq.prospection`, {
				headers: enTetesService(),
			})
			const [ligne] = (await controle.json()) as Channel[]
			expect(ligne?.workspace_id).toBe(WORKSPACE_SEED)
		} finally {
			await retirerWorkspaceB(request, workspaceId)
		}
	})
})

test.describe('C5 — archivage et suppression (lignes i, m)', () => {
	test('ligne m — un administrateur archive puis désarchive son channel', async ({ request }) => {
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const enTetes = { ...enTetesAuthentifies(jeton), 'Content-Type': 'application/json' }

		const archive = await request.patch(`${CHEMIN}?slug=eq.maintenance`, {
			headers: { ...enTetes, Prefer: 'return=representation' },
			data: { archived_at: '2026-03-01T00:00:00Z' },
		})
		expect(archive.status()).toBe(200)
		expect(((await archive.json()) as Channel[])[0]?.archived_at).not.toBeNull()

		// L'archivage est **réversible** : c'est une suppression douce, et la vérifier dans un
		// seul sens ne prouverait pas la réversibilité.
		const restaure = await request.patch(`${CHEMIN}?slug=eq.maintenance`, {
			headers: { ...enTetes, Prefer: 'return=representation' },
			data: { archived_at: null },
		})
		expect(restaure.status()).toBe(200)
		expect(((await restaure.json()) as Channel[])[0]?.archived_at).toBeNull()
	})

	test('ligne i — la suppression physique est refusée même à un administrateur', async ({
		request,
	}) => {
		const jeton = await jetonDe(COMPTES_SEED[0].adresse)
		const reponse = await request.delete(`${CHEMIN}?slug=eq.prospection`, {
			headers: enTetesAuthentifies(jeton),
		})

		// Le refus vient du **privilège**, pas de la politique : `DELETE` n'est accordé à
		// personne. Il se manifeste donc en `permission denied for table`.
		expect(reponse.status()).toBe(403)
		const corps = (await reponse.json()) as { code: string; message: string }
		expect(corps.code).toBe('42501')
		expect(corps.message).toContain('permission denied for table channels')

		const controle = await request.get(`${CHEMIN}?select=slug&slug=eq.prospection`, {
			headers: enTetesService(),
		})
		expect((await controle.json()) as Channel[]).toHaveLength(1)
	})
})

test.describe('C6 — INC-030 close : les droits fins sont appliqués', () => {
	// RÉVISÉ À `CRM-012`, non retiré. Ce scénario constatait qu'un `channel_members.access =
	// 'none'` ne masquait rien, et devait devenir rouge au resserrement de la politique
	// (décision 51). Il l'est devenu, et il est **retourné**.
	//
	// Il vise désormais un channel et un compte que le seed ne rapproche pas. La version
	// précédente posait sa restriction sur `prospection` pour le `viewer`, puis la supprimait dans
	// un `finally` — c'est-à-dire exactement la ligne que le seed pose depuis `CRM-012`. Elle
	// détruisait donc une donnée du contrat à chaque exécution, silencieusement (décision 108).
	test('un `channel_members.access = none` masque le channel à celui qu\'il vise', async ({
		request,
	}) => {
		const jeton = await jetonDe(COMPTES_SEED[1].adresse)
		const canal = await request.get(`${CHEMIN}?select=id&slug=eq.refonte`, {
			headers: enTetesService(),
		})
		const [cible] = (await canal.json()) as Channel[]
		const bizdevId = '5eed0000-0000-4000-8000-000000000012'

		// Condition de validité : la ligne est visible **avant** la restriction (décision 50).
		const avant = await request.get(`${CHEMIN}?select=slug&slug=eq.refonte`, {
			headers: enTetesAuthentifies(jeton),
		})
		expect((await avant.json()) as Channel[]).toHaveLength(1)

		await request.post('/rest/v1/channel_members', {
			headers: {
				...enTetesService(),
				'Content-Type': 'application/json',
				Prefer: 'resolution=merge-duplicates',
			},
			data: { channel_id: cible?.id, user_id: bizdevId, access: 'none' },
		})

		try {
			const reponse = await request.get(`${CHEMIN}?select=slug&slug=eq.refonte`, {
				headers: enTetesAuthentifies(jeton),
			})
			expect(reponse.status()).toBe(200)
			expect((await reponse.json()) as Channel[]).toHaveLength(0)
		} finally {
			await request.delete(
				`/rest/v1/channel_members?channel_id=eq.${cible?.id}&user_id=eq.${bizdevId}`,
				{ headers: enTetesService() },
			)
		}
	})
})
