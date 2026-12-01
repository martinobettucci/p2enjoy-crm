// @verifies CRM-071 (docs/BACKLOG.md) — tranche T6 : « Affaire créée par import » quand l'événement porte `source`, et la
//           création ordinaire inchangée (docs/DESIGN_SYSTEM.md §5.78 ; docs/SPEC-vues-import-export.md §6.3 bis)
// @verifies CRM-044 (docs/BACKLOG.md) — rendu réel de la timeline unifiée
// @verifies CRM-043 (docs/BACKLOG.md) — le fil des commentaires, repris par cette unité
// @verifies CRM-022 (docs/BACKLOG.md) — auteurs et acteurs nommés
// @verifies docs/SPEC-cards.md §14.10 (ce que le fil unifié montre), §14.6 (aucun libellé dans le
//           `payload`), §13.4 (la pierre tombale garde sa place), §13.5 (mention « modifié »),
//           §13.6 (le refus vient du backend), §13.9 (recharger à l'abonnement), §13.10 (ce que
//           le panneau montre)
// @verifies docs/DESIGN_SYSTEM.md §5.11 (timeline unifiée), §5.10 (panneau de commentaires),
//           §5.8 (états systématiques), §8 (libellé de formulaire, état désactivé lisible),
//           §10 (aucun texte en dur)
// @verifies CRM-067 (docs/BACKLOG.md) — tranche T2 : les activités, troisième source du fil — une LIGNE rangée à la
//           date où elle a eu lieu, la sixième bascule « Activités », la pierre tombale, la relecture après un geste du
//           bloc de la fiche (docs/SPEC-activites.md §4 ; docs/DESIGN_SYSTEM.md §5.63 ; docs/JOURNAL.md décision 651)
// @verifies CRM-093 (docs/BACKLOG.md) — tranche T5 : sous le refus de la fiche, la zone de saisie et « Mentionner »
//           sont inactives et citent le motif, comme « Publier » (docs/SPEC-droits-interface.md §3 ; DESIGN_SYSTEM §5.59)
// @verifies CRM-044 (docs/BACKLOG.md) — tranche INC-301 : l'étape franchie nommée par sa surcharge, comme le board
//           (docs/SPEC-cards.md §14.10 ; docs/JOURNAL.md décision 693)
//
// Ces tests montent le **vrai** composant et isolent les formes du fil et ses refus par leurs rôles
// accessibles. La publication connectée réelle et le refus du `viewer` sont prouvés en complément
// par `e2e/ui/authentification.spec.ts`.

import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, describe, expect, it } from 'vitest'
import { PanneauTimeline } from './PanneauTimeline'
import { FournisseurRefus } from '../components/ui/RefusCommandes'
import { fr } from '../i18n'
import type { ActiviteLue } from '../lib/activites'
import type { CommentaireLu } from '../lib/commentaires'
import type { ClientCrm } from '../lib/supabase'
import type { EvenementLu } from '../lib/timeline'

afterEach(cleanup)

function ligne(partiel: Partial<CommentaireLu> & { id: string }): CommentaireLu {
	return {
		card_id: 'card-1',
		author_id: 'profil-1',
		body: 'Un commentaire.',
		created_at: '2026-08-05T10:00:00.000Z',
		edited_at: null,
		deleted_at: null,
		deleted_by: null,
		auteur: null,
		...partiel,
	}
}

function activite(partiel: Partial<ActiviteLue> & { id: string }): ActiviteLue {
	return {
		card_id: 'card-1',
		type: 'call',
		occurred_at: '2026-08-05T09:30:00+00:00',
		duration_minutes: 30,
		subject: 'Appel de découverte',
		body: null,
		author_id: 'profil-1',
		created_at: '2026-08-06T08:00:00+00:00',
		edited_at: null,
		deleted_at: null,
		deleted_by: null,
		auteur: { id: 'profil-1', full_name: 'Driss Lemoine', avatar_url: null },
		participants: [],
		...partiel,
	}
}

function evenement(partiel: Partial<EvenementLu> & { id: string }): EvenementLu {
	return {
		card_id: 'card-1',
		type: 'created',
		actor_id: null,
		payload: {},
		created_at: '2026-08-05T09:00:00.000Z',
		acteur: null,
		...partiel,
	}
}

type Journal = {
	/** Statuts successifs rendus à l'abonné, dans l'ordre. */
	readonly evenements: string[]
	/** Nombre de lectures réellement émises. */
	nbLectures: number
	/** Nombre d'abonnements ouverts, et nombre de canaux retirés — décision 315. */
	nbAbonnements: number
	nbRetraits: number
	/** Déblocage des lectures retenues, par rang — voir `lecturesRetenues`. */
	readonly liberer: Map<number, () => void>
	/** Dernière charge d'insertion. */
	charge?: Record<string, unknown>
	/** Dernière charge de mise à jour — les gestes d'auteur du §5.10. */
	miseAJour?: Record<string, unknown>
	/** Identifiant ciblé par le `eq('id', …)` de la mise à jour. */
	cible?: string
	/** Rappel enregistré par `on('postgres_changes', …)`, pour simuler un événement. */
	notifier?: () => void
	/** Nombre d'appels à `rpc('mentionable_people')` — la liste n'est lue qu'à l'ouverture (§36.3). */
	nbLecturesMentionnables: number
	/** Les charges de mention posées, DANS L'ORDRE : une par requête, jamais un tableau (§35.2). */
	readonly mentionsPosees: Record<string, unknown>[]
	/** Lectures de `card_activities` — la troisième source, `CRM-067`. */
	nbLecturesActivites: number
}

/**
 * Client factice : il rend les commentaires voulus, enregistre l'ordre des gestes, et permet de
 * **provoquer** un événement de temps réel.
 *
 * Le statut d'abonnement est paramétrable, parce que la règle du §13.9 en dépend : la lecture est
 * déclenchée par l'abonnement, et un abonnement en échec doit malgré tout charger le fil.
 */
function clientFactice({
	lignes = [],
	evenements = [],
	activites = [],
	etapes = [],
	statutCanal = 'SUBSCRIBED',
	insertion = { error: null, status: 201 },
	lecture = { error: null as { message: string; code?: string } | null, status: 200 },
	miseAJour = {
		error: null as { message: string; code?: string } | null,
		status: 200,
		data: [{ id: 'a' }] as readonly { id: string }[],
	},
	lecturesRetenues = [] as readonly number[],
	lignesParRang = {} as Readonly<Record<number, readonly CommentaireLu[]>>,
	mentionnables = {
		data: [] as readonly { profile_id: string; full_name: string; avatar_url: string | null }[],
		error: null as { message: string } | null,
		status: 200,
	},
	mentionsRefusees = new Set<string>(),
}: {
	lignes?: readonly CommentaireLu[]
	evenements?: readonly EvenementLu[]
	activites?: readonly ActiviteLue[]
	etapes?: readonly {
		id: string
		label_override?: string | null
		workflow_nodes_catalog: { label: string } | null
	}[]
	statutCanal?: string
	insertion?: { error: { message: string; code?: string } | null; status: number }
	lecture?: { error: { message: string; code?: string } | null; status: number }
	miseAJour?: {
		error: { message: string; code?: string } | null
		status: number
		data?: readonly { id: string }[]
	}
	/**
	 * Rangs des lectures **retenues** au lieu de répondre, libérées à la demande par le test.
	 *
	 * Sans ce levier, aucune assertion ne peut se placer PENDANT une relecture, et deux faits
	 * mesurés par la décision 315 resteraient invisibles : le vidage du fil, qui ne dure que le
	 * temps d'un aller-retour, et le croisement de deux lectures.
	 */
	lecturesRetenues?: readonly number[]
	/** Réponse propre à une lecture donnée, pour distinguer deux lectures qui se croisent. */
	lignesParRang?: Readonly<Record<number, readonly CommentaireLu[]>>
	/** Ce que `rpc('mentionable_people')` rend — `CRM-064` sous-tranche 3b, §34.2. */
	mentionnables?: {
		data?: readonly { profile_id: string; full_name: string; avatar_url: string | null }[]
		error: { message: string } | null
		status: number
	}
	/** Les profils dont la mention est REFUSÉE par le trigger, pour éprouver le résultat partiel. */
	mentionsRefusees?: ReadonlySet<string>
} = {}): { client: ClientCrm; journal: Journal } {
	const journal: Journal = {
		evenements: [],
		nbLectures: 0,
		nbAbonnements: 0,
		nbRetraits: 0,
		liberer: new Map(),
		nbLecturesMentionnables: 0,
		mentionsPosees: [],
		nbLecturesActivites: 0,
	}

	// LE CLIENT DISTINGUE LES TABLES, et il le doit : le panneau lit désormais TROIS sources —
	// les commentaires, les événements et les étapes du workflow. Un client qui rendrait la même
	// réponse à toutes projetterait des commentaires en événements, et le test serait vert sur un
	// produit faux.
	const chaineDe = (donnees: readonly unknown[], compter: boolean) => {
		const chaine = {
			eq: () => chaine,
			order: () => chaine,
			then: (resoudre: (valeur: unknown) => unknown) => {
				if (compter) journal.nbLectures += 1
				const rang = journal.nbLectures
				const rendues = compter ? (lignesParRang[rang] ?? donnees) : donnees
				const reponse = {
					data: compter && lecture.error !== null ? null : [...rendues],
					error: compter ? lecture.error : null,
					status: compter ? lecture.status : 200,
				}
				if (compter && lecturesRetenues.includes(rang)) {
					return new Promise((livrer) => {
						journal.liberer.set(rang, () => livrer(reponse))
					}).then(resoudre)
				}
				return Promise.resolve(reponse).then(resoudre)
			},
		}
		return chaine
	}

	const canal = {
		on: (_type: string, _filtre: unknown, rappel: () => void) => {
			journal.notifier = rappel
			return canal
		},
		subscribe: (rappel: (statut: string) => void) => {
			journal.evenements.push(statutCanal)
			journal.nbAbonnements += 1
			rappel(statutCanal)
			return canal
		},
	}

	const client = {
		// LA POSE D'UNE MENTION EST UNE TABLE À PART, ET LE DOUBLE LA DISTINGUE : confondre son
		// insertion avec celle d'un commentaire rendrait vert un produit qui poserait des mentions
		// dans la mauvaise table (`CRM-064` sous-tranche 3b, §35.2).
		from: (table: string) =>
			table === 'card_comment_mentions'
				? {
						insert: (charge: Record<string, unknown>) => {
							journal.mentionsPosees.push(charge)
							return Promise.resolve(
								mentionsRefusees.has(String(charge['profile_id']))
									? {
											error: {
												code: 'P0001',
												message: 'mention_destinataire_sans_acces',
											},
											status: 400,
										}
									: { error: null, status: 201 },
							)
						},
					}
				: ({
			select: () =>
				table === 'card_comments'
					? chaineDe(lignes, true)
					: table === 'card_events'
						? chaineDe(evenements, false)
						: table === 'card_activities'
							? ((journal.nbLecturesActivites += 1), chaineDe(activites, false))
							: chaineDe(etapes, false),
			// `insert(...).select('id')` : LA FORME EXACTE QUE LA BIBLIOTHÈQUE EMPLOIE DEPUIS
			// `CRM-064` SOUS-TRANCHE 3B. Le `select` final n'est pas décoratif — l'identifiant de
			// la ligne créée est le seul lien entre le commentaire et les mentions qu'il porte, la
			// clé primaire de `card_comment_mentions` étant `(comment_id, profile_id)`
			// (docs/SPEC-notifications.md §35.2). Ce double est RÉVISÉ, jamais contourné : il
			// suivait la forme de l'appel, il la suit toujours.
			insert: (charge: Record<string, unknown>) => {
				journal.charge = charge
				return {
					select: () =>
						Promise.resolve(
							insertion.error === null
								? { ...insertion, data: [{ id: 'commentaire-neuf' }] }
								: { ...insertion, data: null },
						),
				}
			},
			// `update(...).eq(...).select(...)` : la forme EXACTE que la bibliothèque emploie. Le
			// `select` final n'est pas décoratif — sans lui, PostgREST ne rend aucun corps et le
			// filtrage silencieux du `USING` serait indiscernable d'une modification.
			update: (charge: Record<string, unknown>) => {
				journal.miseAJour = charge
				const chaine = {
					eq: (_colonne: string, valeur: string) => {
						journal.cible = valeur
						return chaine
					},
					select: () =>
						Promise.resolve({
							data: miseAJour.error === null ? [...(miseAJour.data ?? [])] : null,
							error: miseAJour.error,
							status: miseAJour.status,
						}),
				}
				return chaine
			},
		} as unknown as ReturnType<ClientCrm['from']>),
		rpc: (_nom: string, _arguments: Record<string, unknown>) => {
			journal.nbLecturesMentionnables += 1
			return Promise.resolve({
				data: mentionnables.error === null ? [...(mentionnables.data ?? [])] : null,
				error: mentionnables.error,
				status: mentionnables.status,
			})
		},
		channel: () => canal,
		removeChannel: () => {
			journal.nbRetraits += 1
			return Promise.resolve('ok')
		},
	} as unknown as ClientCrm

	return { client, journal }
}

function monter(
	options: Parameters<typeof clientFactice>[0] = {},
	idUtilisateur: string | null = null,
	// Par défaut, l'appelant n'est PAS administrateur : les scénarios existants mesurent alors
	// exactement ce qu'ils mesuraient avant que la modération n'existe.
	estAdminWorkspace = false,
) {
	const { client, journal } = clientFactice(options)
	const panneau = (relectureActivites: number) => (
		<PanneauTimeline
			client={client}
			idCard="card-1"
			idWorkspace="ws-1"
			idWorkflow="wf-1"
			libellesChamps={new Map([['champ-1', 'Budget']])}
			idUtilisateur={idUtilisateur}
			estAdminWorkspace={estAdminWorkspace}
			relectureActivites={relectureActivites}
		/>
	)
	const { rerender } = render(panneau(0))
	// `CRM-067` : le bloc de la fiche incrémente ce compteur après un geste ; le test le rejoue.
	const relireActivites = (rang: number) => rerender(panneau(rang))
	return Object.assign(journal, { relireActivites })
}

describe('le fil (docs/DESIGN_SYSTEM.md §5.10)', () => {
	it('rend les commentaires du plus ancien au plus récent', async () => {
		monter({
			lignes: [
				ligne({ id: 'b', body: 'Second', created_at: '2026-08-05T11:00:00.000Z' }),
				ligne({ id: 'a', body: 'Premier', created_at: '2026-08-05T10:00:00.000Z' }),
			],
		})
		const articles = await screen.findAllByRole('article')
		expect(articles).toHaveLength(2)
		expect(articles[0]?.textContent).toContain('Premier')
		expect(articles[1]?.textContent).toContain('Second')
	})

	it('rend un commentaire supprimé À SA PLACE, réduit à sa mention', async () => {
		monter({
			lignes: [
				ligne({ id: 'a', body: 'Vivant', created_at: '2026-08-05T10:00:00.000Z' }),
				ligne({
					id: 'b',
					body: '',
					deleted_at: '2026-08-05T11:00:00.000Z',
					created_at: '2026-08-05T11:00:00.000Z',
				}),
			],
		})
		const articles = await screen.findAllByRole('article')
		// Le masquer ferait disparaître un tour de parole d'une conversation (§13.4).
		expect(articles).toHaveLength(2)
		expect(articles[1]?.textContent).toContain(fr['comments.deleted'])
	})

	it('porte la mention « modifié », et la date de modification en infobulle', async () => {
		monter({ lignes: [ligne({ id: 'a', edited_at: '2026-08-05T12:00:00.000Z' })] })
		const article = await screen.findByRole('article')
		const mention = within(article).getByText(fr['comments.edited'])
		expect(mention.getAttribute('title')).toContain(fr['comments.edited.title'])
	})

	it('ne porte AUCUNE mention « modifié » sur un commentaire intact', async () => {
		monter({ lignes: [ligne({ id: 'a' })] })
		await screen.findByRole('article')
		expect(screen.queryByText(fr['comments.edited'])).toBeNull()
	})

	it('affiche le nom et l’avatar embarqués de l’auteur, jamais son identifiant', async () => {
		monter({
			lignes: [
				ligne({
					id: 'a',
					author_id: 'profil-secret',
					auteur: {
						id: 'profil-secret',
						full_name: 'Camille Aubert',
						avatar_url: '/avatars/camille-aubert.svg',
					},
				}),
			],
		})
		const article = await screen.findByRole('article')
		expect(within(article).getByText('Camille Aubert')).toBeDefined()
		expect(within(article).getByTestId('avatar')).toBeDefined()
		expect(article.textContent).not.toContain('profil-secret')
	})

	it('nomme « Compte supprimé » quand la FK auteur a été détachée', async () => {
		monter({ lignes: [ligne({ id: 'a', author_id: null, auteur: null })] })
		const article = await screen.findByRole('article')
		expect(article.textContent).toContain(fr['comments.author.deleted'])
	})

	it('affiche l’état vide quand le fil est vide, jamais un panneau muet', async () => {
		monter({ lignes: [] })
		expect(await screen.findByText(fr['comments.empty.title'])).not.toBeNull()
	})

	it('affiche un état d’erreur avec reprise quand la lecture échoue', async () => {
		monter({ lecture: { error: { message: 'boum' }, status: 500 } })
		expect(await screen.findByText(fr['comments.error.title'])).not.toBeNull()
		expect(screen.getByRole('button', { name: fr['state.error.retry'] })).not.toBeNull()
	})
})

describe('le temps réel (§13.9)', () => {
	// Décision 195 : la lecture est déclenchée par l'abonnement, jamais avant. Une insertion émise
	// juste après `SUBSCRIBED` a été reçue dans les quatre délais mesurés, mais une première sonde
	// ne l'a pas été — cas non reproduit, donc non expliqué.
	it('charge le fil APRÈS l’abonnement, et une seule fois', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a' })] })
		await screen.findByRole('article')
		expect(journal.evenements).toEqual(['SUBSCRIBED'])
		expect(journal.nbLectures).toBe(1)
	})

	// Un abonnement en échec ne doit pas laisser un panneau muet : le fil est chargé quand même, et
	// l'utilisateur garde l'action de rechargement.
	it('charge le fil MÊME quand l’abonnement échoue', async () => {
		monter({ lignes: [ligne({ id: 'a' })], statutCanal: 'CHANNEL_ERROR' })
		expect(await screen.findByRole('article')).not.toBeNull()
	})

	// Décision 201 : le flux DÉCLENCHE la lecture, il ne la remplace pas. Un événement ne porte pas
	// le fil — il dit qu'il a changé.
	it('relit le fil à chaque événement reçu, plutôt que de fusionner une charge', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a' })] })
		await screen.findByRole('article')
		expect(journal.nbLectures).toBe(1)
		journal.notifier?.()
		await waitFor(() => expect(journal.nbLectures).toBe(2))
	})

	// =============================================================================================
	// Décision 315 — une relecture n'est ni une reprise, ni une reconnexion
	// =============================================================================================
	//
	// DÉFAUT VU SUR UNE CAPTURE, pas à la lecture : `docs/captures/CRM-043/commentaire-supprime-…`
	// montrait un fil **entièrement vide** — « Discussion 0 », aucun événement — juste après une
	// suppression pourtant réussie. Toute la conversation disparaissait le temps de l'aller-retour,
	// parce que la relecture repassait par l'état de chargement ET recréait le canal.

	it('ne vide PAS le fil pendant la relecture qui suit une publication', async () => {
		const journal = monter({
			lignes: [ligne({ id: 'a', body: 'Déjà dit.' })],
			lecturesRetenues: [2],
		})
		await screen.findByText('Déjà dit.')

		await userEvent.type(screen.getByLabelText(fr['comments.compose.label']), 'Suite')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		// La seconde lecture est RETENUE : l'assertion se place donc pendant l'aller-retour, à
		// l'instant exact où le défaut se voyait.
		await waitFor(() => expect(journal.nbLectures).toBe(2))
		expect(screen.getByText('Déjà dit.')).not.toBeNull()

		journal.liberer.get(2)?.()
		await waitFor(() => expect(screen.getByText('Déjà dit.')).not.toBeNull())
	})

	// DEUXIÈME DÉFAUT DE LA MÊME DÉCISION, trouvé en rejouant la preuve d'interface complète : un
	// commentaire supprimé RÉAPPARAISSAIT. Deux lectures étaient en vol — celle de l'événement de
	// publication, celle du geste de suppression —, et la plus ancienne revenait en dernier.
	it('une lecture plus ANCIENNE n’écrase jamais une lecture plus récente', async () => {
		const journal = monter({
			lignes: [ligne({ id: 'a', body: 'Périmé.' })],
			lecturesRetenues: [2],
			lignesParRang: { 3: [ligne({ id: 'a', body: 'À jour.' })] },
		})
		await screen.findByText('Périmé.')

		// Deux relectures se croisent : la 2ᵉ est retenue, la 3ᵉ répond tout de suite.
		journal.notifier?.()
		await waitFor(() => expect(journal.nbLectures).toBe(2))
		journal.notifier?.()
		await screen.findByText('À jour.')

		// La lecture périmée revient EN DERNIER, et ne doit rien écraser.
		journal.liberer.get(2)?.()
		await waitFor(() => expect(screen.getByText('À jour.')).not.toBeNull())
		expect(screen.queryByText('Périmé.')).toBeNull()
	})

	it('ne DÉFAIT PAS l’abonnement pour relire', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a' })] })
		await screen.findByRole('article')
		expect(journal.nbAbonnements).toBe(1)

		await userEvent.type(screen.getByLabelText(fr['comments.compose.label']), 'Suite')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))
		await waitFor(() => expect(journal.nbLectures).toBe(2))

		// Recréer le canal ferait payer une reconnexion pour une relecture, et laisserait une
		// fenêtre sans abonnement à l'instant précis où le fil change.
		expect(journal.nbAbonnements).toBe(1)
		expect(journal.nbRetraits).toBe(0)
	})

	// La reprise explicite, elle, refait TOUT : une erreur peut venir du canal autant que de la
	// requête, et une reprise qui ne rejouerait que la lecture laisserait le panneau sans mise à
	// jour automatique sans que rien ne le dise.
	it('la reprise après erreur RÉABONNE, là où la relecture ne le fait pas', async () => {
		const journal = monter({
			lignes: [ligne({ id: 'a' })],
			lecture: { error: { message: 'boom' }, status: 500 },
		})
		await screen.findByText(fr['comments.error.title'])
		expect(journal.nbAbonnements).toBe(1)

		await userEvent.click(screen.getByRole('button', { name: fr['state.error.retry'] }))
		await waitFor(() => expect(journal.nbAbonnements).toBe(2))
		expect(journal.nbRetraits).toBe(1)
	})
})

describe('le composeur (§13.10)', () => {
	it('est TOUJOURS rendu : l’interface ne calcule aucun droit d’écriture', async () => {
		monter({ lignes: [] })
		expect(await screen.findByLabelText(fr['comments.compose.label'])).not.toBeNull()
		expect(screen.getByRole('button', { name: fr['comments.compose.submit'] })).not.toBeNull()
	})

	it('désactive la publication tant que le champ est vide ou blanc', async () => {
		const utilisateur = userEvent.setup()
		monter({ lignes: [] })
		const bouton = await screen.findByRole('button', { name: fr['comments.compose.submit'] })
		expect((bouton as HTMLButtonElement).disabled).toBe(true)
		await utilisateur.type(screen.getByLabelText(fr['comments.compose.label']), '   ')
		expect((bouton as HTMLButtonElement).disabled).toBe(true)
		await utilisateur.type(screen.getByLabelText(fr['comments.compose.label']), 'Bonjour')
		expect((bouton as HTMLButtonElement).disabled).toBe(false)
	})

	it('publie sans envoyer `author_id`, et vide le champ en cas de succès', async () => {
		const utilisateur = userEvent.setup()
		const journal = monter({ lignes: [] })
		const champ = await screen.findByLabelText(fr['comments.compose.label'])
		await utilisateur.type(champ, 'Bonjour')
		await utilisateur.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		await waitFor(() => expect(journal.charge).toBeDefined())
		expect(journal.charge).toEqual({ card_id: 'card-1', workspace_id: 'ws-1', body: 'Bonjour' })
		await waitFor(() => expect((champ as HTMLTextAreaElement).value).toBe(''))
	})

	// Décision 315 : « Publier » devient DÉSACTIVÉ dès que le brouillon est vidé, et le navigateur
	// rend alors le focus au `body`. Publier au clavier renvoyait donc l'utilisateur en haut du
	// document. Le champ qu'il vient de quitter est le seul endroit sensé (§8).
	it('rend le focus au champ après une publication réussie', async () => {
		const utilisateur = userEvent.setup()
		monter({ lignes: [] })
		const champ = await screen.findByLabelText(fr['comments.compose.label'])
		await utilisateur.type(champ, 'Bonjour')
		await utilisateur.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		await waitFor(() => expect(document.activeElement).toBe(champ))
	})

	// Le pendant du cas précédent : sur un refus, le texte reste ET le bouton reste actif, donc le
	// focus n'est pas perdu. Le déplacer d'autorité éloignerait l'utilisateur du message d'erreur.
	it('ne déplace PAS le focus quand la publication est refusée', async () => {
		const utilisateur = userEvent.setup()
		monter({ lignes: [], insertion: { error: { message: 'refusé', code: '42501' }, status: 403 } })
		const champ = await screen.findByLabelText(fr['comments.compose.label'])
		await utilisateur.type(champ, 'Un texte auquel je tiens')
		const bouton = screen.getByRole('button', { name: fr['comments.compose.submit'] })
		await utilisateur.click(bouton)

		await screen.findByText(fr['comments.refus.forbidden'])
		expect(document.activeElement).toBe(bouton)
	})

	// LE TEXTE SAISI EST CONSERVÉ (§5.10) : le vider ferait perdre à l'utilisateur un texte pour
	// une erreur qui n'est pas la sienne.
	it('affiche le refus du backend ET CONSERVE le texte saisi', async () => {
		const utilisateur = userEvent.setup()
		monter({ lignes: [], insertion: { error: { message: 'refusé', code: '42501' }, status: 403 } })
		const champ = await screen.findByLabelText(fr['comments.compose.label'])
		await utilisateur.type(champ, 'Un texte auquel je tiens')
		await utilisateur.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		expect((await screen.findByRole('alert')).textContent).toContain(fr['comments.refus.forbidden'])
		expect((champ as HTMLTextAreaElement).value).toBe('Un texte auquel je tiens')
	})

	it('distingue le refus du `CHECK` du refus d’autorisation', async () => {
		const utilisateur = userEvent.setup()
		monter({ lignes: [], insertion: { error: { message: 'trop long', code: '23514' }, status: 400 } })
		await utilisateur.type(await screen.findByLabelText(fr['comments.compose.label']), 'x')
		await utilisateur.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))
		expect((await screen.findByRole('alert')).textContent).toContain(fr['comments.refus.invalide'])
	})

	// L'ORDRE DE TABULATION DU COMPOSEUR A CHANGÉ AVEC `CRM-064` SOUS-TRANCHE 3B, et cette preuve
	// est RÉVISÉE pour le mesurer plutôt que contournée (mécanisme de la décision 51). Le sélecteur
	// de mentions vit entre la zone de saisie et le bouton de publication
	// (docs/DESIGN_SYSTEM.md §5.44), donc le clavier y fait désormais une halte. Elle n'ajoute pas
	// simplement une tabulation : elle VÉRIFIE la halte, sans quoi un contrôle inséré demain au
	// mauvais endroit passerait inaperçu.
	it('publie au CLAVIER, sans aucune souris — et le sélecteur de mentions est sur le chemin', async () => {
		const utilisateur = userEvent.setup()
		const journal = monter({ lignes: [] })
		const champ = await screen.findByLabelText(fr['comments.compose.label'])
		champ.focus()
		await utilisateur.keyboard('Au clavier')
		await utilisateur.tab()
		expect(document.activeElement).toBe(
			screen.getByRole('button', { name: fr['comments.mentions.toggle'] }),
		)
		await utilisateur.tab()
		expect(document.activeElement).toBe(
			screen.getByRole('button', { name: fr['comments.compose.submit'] }),
		)
		await utilisateur.keyboard('{Enter}')
		await waitFor(() => expect(journal.charge?.['body']).toBe('Au clavier'))
	})
})

describe('le fil unifié (docs/DESIGN_SYSTEM.md §5.11)', () => {
	it('range les événements et les commentaires dans un seul fil, du plus ancien au plus récent', async () => {
		monter({
			lignes: [ligne({ id: 'c', body: 'Une parole', created_at: '2026-08-05T10:00:00.000Z' })],
			evenements: [
				evenement({ id: 'e1', type: 'created', created_at: '2026-08-05T09:00:00.000Z' }),
				evenement({ id: 'e2', type: 'archived', created_at: '2026-08-05T11:00:00.000Z' }),
			],
		})

		const elements = await screen.findAllByRole('listitem')
		expect(elements).toHaveLength(3)
		expect(elements[0]?.textContent).toContain(fr['timeline.event.created'])
		expect(elements[1]?.textContent).toContain('Une parole')
		expect(elements[2]?.textContent).toContain(fr['timeline.event.archived'])
	})

	it('résout le libellé d’une étape franchie, sans jamais le lire dans le payload', async () => {
		monter({
			evenements: [
				evenement({
					id: 'e1',
					type: 'moved',
					payload: { from_step_id: 's1', to_step_id: 's2' },
				}),
			],
			etapes: [
				{ id: 's1', workflow_nodes_catalog: { label: 'Qualification' } },
				{ id: 's2', workflow_nodes_catalog: { label: 'Relance' } },
			],
		})

		await waitFor(() => {
			expect(screen.getByText(/Qualification → Relance/)).not.toBeNull()
		})
	})

	// INC-301 (décision 693) : le fil nomme l'étape comme le board, sa surcharge l'emporte sur le nœud.
	it('nomme l’étape franchie par sa surcharge quand elle est posée, comme le board', async () => {
		monter({
			evenements: [
				evenement({
					id: 'e1',
					type: 'moved',
					payload: { from_step_id: 's4', to_step_id: 's5' },
				}),
			],
			etapes: [
				{ id: 's4', label_override: null, workflow_nodes_catalog: { label: 'Signature' } },
				{ id: 's5', label_override: 'Réalisation en cours', workflow_nodes_catalog: { label: 'Réalisation' } },
			],
		})

		await waitFor(() => {
			expect(screen.getByText(/Signature → Réalisation en cours/)).not.toBeNull()
		})
	})

	// §5.11 : un libellé non résolu n'est PAS une phrase tronquée. La ligne montre le libellé
	// générique de son type, et aucune concaténation ne produit d'`undefined` à l'écran.
	it('se replie sur le libellé générique quand une étape est introuvable', async () => {
		monter({
			evenements: [
				evenement({ id: 'e1', type: 'moved', payload: { from_step_id: 's1', to_step_id: 's9' } }),
			],
			etapes: [{ id: 's1', workflow_nodes_catalog: { label: 'Qualification' } }],
		})

		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.moved'])).not.toBeNull()
		})
		expect(screen.queryByText(/Qualification/)).toBeNull()
		expect(screen.queryByText(/undefined/)).toBeNull()
	})

	it('nomme le champ d’un événement de valeur, d’après les libellés déjà chargés', async () => {
		monter({
			evenements: [
				evenement({ id: 'e1', type: 'field_changed', payload: { field_id: 'champ-1', to: 1 } }),
			],
		})

		await waitFor(() => {
			expect(screen.getByText('Budget')).not.toBeNull()
		})
	})

	it('nomme les changements de dossier et de workflow sans exposer leurs UUID', async () => {
		monter({
			evenements: [
				evenement({
					id: 'e-channel',
					type: 'channel_changed',
					payload: { from_channel_id: 'channel-secret-a', to_channel_id: 'channel-secret-b' },
				}),
				evenement({
					id: 'e-workflow',
					type: 'workflow_changed',
					payload: { from_workflow_id: 'workflow-secret-a', to_workflow_id: 'workflow-secret-b' },
				}),
			],
		})

		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.channel_changed'])).not.toBeNull()
			expect(screen.getByText(fr['timeline.event.workflow_changed'])).not.toBeNull()
		})
		expect(screen.queryByText(/secret/)).toBeNull()
	})

	// Le repli d'un type inconnu est DOCUMENTÉ : une mémoire ne cache pas ce qu'elle ne comprend
	// pas.
	//
	// RÉVISÉ UNE SECONDE FOIS — INC-220. Le témoin fut `mail_received`, révisé par `CRM-057` qui
	// l'a nommé ; puis `mail_sent`, réputé « pas encore livré » alors que la migration `0030`
	// l'écrivait depuis `CRM-058`. Ce test mesurait donc le repli sur un type que le produit
	// PRODUISAIT, et rendait ainsi invisible le fait que neuf lignes du fil se lisaient
	// « Événement ». Le témoin est désormais une valeur que `card_events_type_check` REFUSE : elle
	// ne peut pas être écrite en base, donc elle ne cessera jamais d'être inconnue (décision 408).
	it('montre un type inconnu plutôt que de le faire disparaître', async () => {
		monter({ evenements: [evenement({ id: 'e1', type: 'sonde_type_jamais_livre' })] })

		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.unknown'])).not.toBeNull()
		})
	})

	// `CRM-071` T6 (§5.78) : une affaire importée dit son origine ; une création ordinaire garde son libellé.
	it('dit « Affaire créée par import » quand la création vient d’un import', async () => {
		monter({
			evenements: [
				evenement({ id: 'e1', payload: { source: 'import' } }),
				evenement({ id: 'e2', created_at: '2026-08-05T10:00:00.000Z' }),
			],
		})

		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.created.import'])).not.toBeNull()
		})
		expect(screen.getByText(fr['timeline.event.created'])).not.toBeNull()
	})

	// `CRM-057` §18.6 — le courrier reçu n'est plus un événement anonyme : il porte son libellé.
	it('nomme le courrier reçu au lieu de le montrer sans détail', async () => {
		monter({ evenements: [evenement({ id: 'e1', type: 'mail_received' })] })

		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.mail_received'])).not.toBeNull()
		})
	})

	it('nomme l’acteur embarqué et n’affiche jamais son identifiant', async () => {
		monter({
			evenements: [
				evenement({
					id: 'e1',
					actor_id: '5eed0000-0000-4000-8000-000000000011',
					acteur: {
						id: '5eed0000-0000-4000-8000-000000000011',
						full_name: 'Camille Aubert',
						avatar_url: '/avatars/camille-aubert.svg',
					},
				}),
			],
		})

		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.created'])).not.toBeNull()
		})
		expect(screen.getByText('par Camille Aubert')).toBeDefined()
		expect(screen.queryByText(/5eed0000/)).toBeNull()
	})
})

describe('les filtres (docs/DESIGN_SYSTEM.md §5.11)', () => {
	// SIX BASCULES DEPUIS `CRM-067` (docs/DESIGN_SYSTEM.md §5.63) : « Activités » s'ajoute aux cinq du §5.11.
	it('rend six bascules, toutes actives, dont le compte suit la SOURCE et non le filtre', async () => {
		monter({
			lignes: [ligne({ id: 'c' })],
			evenements: [
				evenement({ id: 'e1', type: 'created' }),
				evenement({ id: 'e2', type: 'moved' }),
			],
		})

		// La barre n'existe qu'une fois le fil chargé : elle n'a rien à filtrer avant (décision 212).
		const barre = await screen.findByRole('group', { name: fr['timeline.filters.aria'] })
		const bascules = within(barre).getAllByRole('button')
		expect(bascules).toHaveLength(6)
		for (const bascule of bascules) expect(bascule.getAttribute('aria-pressed')).toBe('true')

		await waitFor(() => {
			expect(within(barre).getByRole('button', { name: /Étapes/ }).textContent).toContain('1')
		})

		// Le compte ne bouge pas quand la famille est éteinte : il compte ce que la source porte.
		await userEvent.click(within(barre).getByRole('button', { name: /Étapes/ }))
		expect(within(barre).getByRole('button', { name: /Étapes/ }).textContent).toContain('1')
	})

	it('filtrer masque sans jamais relire : aucune requête supplémentaire n’est émise', async () => {
		const journal = monter({
			lignes: [ligne({ id: 'c', body: 'Une parole' })],
			evenements: [evenement({ id: 'e1', type: 'moved' })],
		})

		await screen.findByText('Une parole')
		const lecturesAvant = journal.nbLectures

		await userEvent.click(screen.getByRole('button', { name: /Discussion/ }))

		expect(screen.queryByText('Une parole')).toBeNull()
		expect(screen.getByText(fr['timeline.event.moved'])).not.toBeNull()
		expect(journal.nbLectures).toBe(lecturesAvant)
	})

	// DEUX VIDES DISTINCTS : les confondre ferait passer un filtre trop restrictif pour une
	// affaire sans histoire.
	it('distingue « aucun événement » de « aucun élément pour ces filtres »', async () => {
		monter({ evenements: [evenement({ id: 'e1', type: 'moved' })] })
		await waitFor(() => {
			expect(screen.getByText(fr['timeline.event.moved'])).not.toBeNull()
		})

		for (const nom of [/Discussion/, /Étapes/, /Champs/, /Organisation/, /Cycle de vie/]) {
			await userEvent.click(screen.getByRole('button', { name: nom }))
		}
		expect(screen.getByText(fr['timeline.filtered.title'])).not.toBeNull()

		cleanup()
		monter({})
		await waitFor(() => {
			expect(screen.getByText(fr['comments.empty.title'])).not.toBeNull()
		})
	})

	// `CLAUDE.md` §11 : aucune donnée n'est écrite sur l'appareil, pas même une préférence
	// d'interface. Le filtre repart complet à chaque ouverture.
	it('n’écrit aucune préférence sur l’appareil', async () => {
		monter({ evenements: [evenement({ id: 'e1', type: 'moved' })] })
		await userEvent.click(await screen.findByRole('button', { name: /Étapes/ }))

		expect(window.localStorage.length).toBe(0)
		expect(window.sessionStorage.length).toBe(0)
	})
})

// =================================================================================================
// Les deux gestes de l'auteur — docs/DESIGN_SYSTEM.md §5.10, docs/SPEC-cards.md §13.4 et §13.5
// =================================================================================================
//
// `CRM-043` avait écarté ces boutons faute de session : « un bouton offert à tous, qui échouerait
// pour tous sauf l'auteur, serait une aide d'interface trompeuse ». Le motif a disparu avec
// INC-021, et ces cas éprouvent ce qui le remplace.

describe('les gestes de l’auteur (docs/DESIGN_SYSTEM.md §5.10)', () => {
	it('n’offre aucun geste sur le commentaire d’autrui', async () => {
		monter({ lignes: [ligne({ id: 'a', author_id: 'profil-1' })] }, 'profil-2')
		await screen.findByText('Un commentaire.')

		expect(screen.queryByRole('button', { name: fr['comments.action.edit'] })).toBeNull()
		expect(screen.queryByRole('button', { name: fr['comments.action.delete'] })).toBeNull()
	})

	it('n’offre aucun geste hors session', async () => {
		monter({ lignes: [ligne({ id: 'a', author_id: 'profil-1' })] }, null)
		await screen.findByText('Un commentaire.')

		expect(screen.queryByRole('button', { name: fr['comments.action.edit'] })).toBeNull()
	})

	// Une pierre tombale est définitive (docs/SPEC-cards.md §13.4) : le trigger refuse toute
	// écriture ultérieure, et proposer le geste serait une commande morte.
	it('n’offre aucun geste sur son propre commentaire déjà supprimé', async () => {
		monter(
			{
				lignes: [
					ligne({ id: 'a', author_id: 'profil-1', body: '', deleted_at: '2026-08-05T12:00:00.000Z' }),
				],
			},
			'profil-1',
		)
		await screen.findByText(fr['comments.deleted'])

		expect(screen.queryByRole('button', { name: fr['comments.action.edit'] })).toBeNull()
		expect(screen.queryByRole('button', { name: fr['comments.action.delete'] })).toBeNull()
	})

	it('corrige le corps sans jamais envoyer `edited_at`, que le trigger seul écrit', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a', author_id: 'profil-1' })] }, 'profil-1')
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.edit'] }))
		const zone = screen.getByLabelText(fr['comments.edit.label'])
		await userEvent.clear(zone)
		await userEvent.type(zone, 'Corrigé.')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.edit.save'] }))

		await waitFor(() => {
			expect(journal.miseAJour).toEqual({ body: 'Corrigé.' })
		})
		expect(journal.cible).toBe('a')
		// `edited_at` est FERMÉE à `authenticated` : l'envoyer rendrait 403 (§13.5).
		expect(Object.keys(journal.miseAJour ?? {})).not.toContain('edited_at')
	})

	it('annuler une correction ne touche à rien', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a', author_id: 'profil-1' })] }, 'profil-1')
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.edit'] }))
		await userEvent.type(screen.getByLabelText(fr['comments.edit.label']), ' et encore')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.edit.cancel'] }))

		expect(journal.miseAJour).toBeUndefined()
		expect(screen.getByText('Un commentaire.')).not.toBeNull()
	})

	// §6 : une action destructive demande une confirmation explicite. Le premier clic ne supprime
	// donc rien — c'est la moitié de la règle que l'on vérifie ici.
	it('la suppression demande une confirmation, et le premier clic n’écrit rien', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a', author_id: 'profil-1' })] }, 'profil-1')
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.delete'] }))

		expect(journal.miseAJour).toBeUndefined()
		expect(screen.getByText(fr['comments.delete.confirm.title'])).not.toBeNull()

		await userEvent.click(screen.getByRole('button', { name: fr['comments.delete.confirm.cancel'] }))
		expect(journal.miseAJour).toBeUndefined()
	})

	it('la confirmation vide le corps ET pose la pierre tombale, comme le `CHECK` l’exige', async () => {
		const journal = monter({ lignes: [ligne({ id: 'a', author_id: 'profil-1' })] }, 'profil-1')
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.delete'] }))
		await userEvent.click(screen.getByRole('button', { name: fr['comments.delete.confirm.action'] }))

		await waitFor(() => {
			expect(journal.miseAJour?.['body']).toBe('')
		})
		// Les deux colonnes ensemble : `deleted_at` seul violerait le `CHECK` du §13.4 au lieu de
		// supprimer. La valeur envoyée est sans importance — le trigger la remplace par `now()`.
		expect(journal.miseAJour?.['deleted_at']).toEqual(expect.any(String))
	})

	// Ligne *j* du §13.8 : le `USING` de la politique FILTRE — 200 et zéro ligne. Ce n'est ni un
	// succès ni une erreur HTTP, et le confondre avec l'un des deux afficherait un effet qui n'a
	// pas eu lieu.
	it('un 200 rendant zéro ligne est dit, jamais pris pour un succès', async () => {
		monter(
			{
				lignes: [ligne({ id: 'a', author_id: 'profil-1' })],
				miseAJour: { error: null, status: 200, data: [] },
			},
			'profil-1',
		)
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.edit'] }))
		await userEvent.click(screen.getByRole('button', { name: fr['comments.edit.save'] }))

		expect(await screen.findByTestId('geste-sans-effet')).not.toBeNull()
	})

	it('le refus P0001 de la pierre tombale a son propre message', async () => {
		monter(
			{
				lignes: [ligne({ id: 'a', author_id: 'profil-1' })],
				miseAJour: { error: { message: 'comment_deleted', code: 'P0001' }, status: 400 },
			},
			'profil-1',
		)
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.edit'] }))
		await userEvent.click(screen.getByRole('button', { name: fr['comments.edit.save'] }))

		expect(await screen.findByText(fr['comments.refus.supprime'])).not.toBeNull()
	})
})

// @verifies CRM-043 (docs/BACKLOG.md) — le geste de modération, INC-072
// @verifies docs/SPEC-cards.md §13.6 (l'admin supprime, ne modifie pas), §13.10 (à qui le geste
//           est offert), §13.13 point 7 (le nom du modérateur reste hors de l'écran)
// @verifies docs/DESIGN_SYSTEM.md §5.10 (action de modération, confirmation distincte)
// @verifies docs/JOURNAL.md décision 376
describe('la modération (docs/SPEC-cards.md §13.6, INC-072)', () => {
	const DAUTRUI = { id: 'a', author_id: 'profil-1' }

	// LE CŒUR DE L'UNITÉ. Avant la décision 376, `actionsOffertes = estAuteur && !supprime`
	// n'offrait rien ici, et aucun administrateur ne pouvait modérer depuis le produit — la forme
	// exacte d'INC-085 : un droit qui n'a pas de chemin n'est pas un droit.
	it('offre au seul administrateur UNE action sur le commentaire d’autrui — Supprimer', async () => {
		monter({ lignes: [ligne(DAUTRUI)] }, 'profil-2', true)
		await screen.findByText('Un commentaire.')

		expect(screen.getByRole('button', { name: fr['comments.action.delete'] })).not.toBeNull()
		// « Modifier » n'est PAS rendu — même pas désactivé. Un contrôle grisé annonce un droit
		// temporairement indisponible ; celui-ci ne le sera jamais (§13.6 : réécrire le propos
		// d'autrui est une falsification, pas une modération).
		expect(screen.queryByRole('button', { name: fr['comments.action.edit'] })).toBeNull()
		expect(screen.getByTestId('actions-moderation')).not.toBeNull()
	})

	// MESURÉ sur la pile réelle le 2026-08-14 : un `business_developer` qui tenterait le geste
	// reçoit `200` et ZÉRO ligne — donc une commande qui ne dit rien et ne fait rien. Le §5.10 du
	// design system refuse déjà exactement cela à propos de la pierre tombale.
	it('n’offre rien à un non-administrateur sur le commentaire d’autrui', async () => {
		monter({ lignes: [ligne(DAUTRUI)] }, 'profil-2', false)
		await screen.findByText('Un commentaire.')

		expect(screen.queryByTestId('actions-moderation')).toBeNull()
		expect(screen.queryByRole('button', { name: fr['comments.action.delete'] })).toBeNull()
	})

	// Un administrateur EST l'auteur de ses propres commentaires : il doit alors recevoir SES deux
	// actions, non celle d'un modérateur. Les deux régimes sont mutuellement exclusifs.
	it('rend à l’administrateur ses DEUX actions sur son propre commentaire', async () => {
		monter({ lignes: [ligne({ id: 'a', author_id: 'profil-2' })] }, 'profil-2', true)
		await screen.findByText('Un commentaire.')

		expect(screen.getByRole('button', { name: fr['comments.action.edit'] })).not.toBeNull()
		expect(screen.getByTestId('actions-commentaire')).not.toBeNull()
		expect(screen.queryByTestId('actions-moderation')).toBeNull()
	})

	// La pierre tombale reste définitive POUR TOUT LE MONDE, `admin` compris — le trigger refuse
	// toute écriture ultérieure, et la politique de modération ne l'ouvre pas davantage (§13.6).
	it('n’offre aucune modération sur un commentaire déjà supprimé', async () => {
		monter(
			{
				lignes: [
					ligne({ ...DAUTRUI, body: '', deleted_at: '2026-08-05T12:00:00.000Z' }),
				],
			},
			'profil-2',
			true,
		)
		await screen.findByText(fr['comments.deleted'])

		expect(screen.queryByTestId('actions-moderation')).toBeNull()
	})

	it('demande une confirmation DISTINCTE, qui nomme la trace nominative', async () => {
		monter({ lignes: [ligne(DAUTRUI)] }, 'profil-2', true)
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.delete'] }))

		expect(await screen.findByTestId('confirmation-moderation')).not.toBeNull()
		expect(screen.queryByTestId('confirmation-suppression')).toBeNull()
		expect(screen.getByText(fr['comments.moderation.confirm.body'])).not.toBeNull()
		expect(
			screen.getByRole('button', { name: fr['comments.moderation.confirm.action'] }),
		).not.toBeNull()
	})

	// §6 du design system : le premier clic DEMANDE, il ne retire pas. Le journal du client
	// factice le prouve mieux que l'absence de changement à l'écran.
	it('ne retire rien avant la confirmation, et pose les deux colonnes ensuite', async () => {
		const journal = monter({ lignes: [ligne(DAUTRUI)] }, 'profil-2', true)
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.delete'] }))
		expect(journal.miseAJour).toBeUndefined()

		await userEvent.click(
			screen.getByRole('button', { name: fr['comments.moderation.confirm.action'] }),
		)
		// Le MÊME `PATCH` que celui de l'auteur : c'est le trigger qui distingue les deux gestes,
		// pas le client (§13.6). `deleted_by` n'est jamais envoyée — elle est fermée au client.
		expect(journal.miseAJour?.['body']).toBe('')
		expect(journal.miseAJour?.['deleted_at']).toEqual(expect.any(String))
		expect(journal.miseAJour?.['deleted_by']).toBeUndefined()
	})

	// La pierre tombale d'un retrait par un tiers se lit dans la DONNÉE : `deleted_by` non nul et
	// différent d'`author_id`. Sans cette lecture, la colonne d'audit livrée par la migration
	// `0035` ne serait lue par personne (décision 376).
	it('nomme un retrait par la modération, sans nommer le modérateur', async () => {
		monter(
			{
				lignes: [
					ligne({
						...DAUTRUI,
						body: '',
						deleted_at: '2026-08-05T12:00:00.000Z',
						deleted_by: 'profil-2',
					}),
				],
			},
			'profil-2',
			true,
		)

		expect(await screen.findByText(fr['comments.deleted.moderation'])).not.toBeNull()
		expect(screen.queryByText(fr['comments.deleted'])).toBeNull()
		// §13.13, point 7 : l'écran dit qu'un tiers est intervenu, jamais qui.
		expect(screen.queryByText(/profil-2/)).toBeNull()
	})

	it('garde « Commentaire supprimé » quand l’auteur s’est supprimé lui-même', async () => {
		monter(
			{
				lignes: [
					ligne({
						...DAUTRUI,
						body: '',
						deleted_at: '2026-08-05T12:00:00.000Z',
						deleted_by: 'profil-1',
					}),
				],
			},
			'profil-2',
			true,
		)

		expect(await screen.findByText(fr['comments.deleted'])).not.toBeNull()
		expect(screen.queryByText(fr['comments.deleted.moderation'])).toBeNull()
	})

	// Le second `P0001` du trigger. Rendre ici le message de la pierre tombale serait faux : le
	// commentaire est vivant, c'est le geste qui est borné (décision 376).
	it('le refus `comment_moderation_limitee` a son propre message', async () => {
		monter(
			{
				lignes: [ligne(DAUTRUI)],
				miseAJour: {
					error: { message: 'comment_moderation_limitee', code: 'P0001' },
					status: 400,
				},
			},
			'profil-2',
			true,
		)
		await screen.findByText('Un commentaire.')

		await userEvent.click(screen.getByRole('button', { name: fr['comments.action.delete'] }))
		await userEvent.click(
			screen.getByRole('button', { name: fr['comments.moderation.confirm.action'] }),
		)

		expect(await screen.findByText(fr['comments.refus.moderation'])).not.toBeNull()
		expect(screen.queryByText(fr['comments.refus.supprime'])).toBeNull()
	})
})

// @verifies CRM-064 (docs/BACKLOG.md) — sous-tranche 3b : le sélecteur de mentions du composeur
// @verifies docs/SPEC-notifications.md §36 (ce que l'écran rend, règle par règle),
//           §36.3 (la liste n'est lue qu'à l'ouverture), §36.4 (les quatre états),
//           §36.5 (le compte porté par la commande), §36.6 (ce que le sélecteur ne fait pas),
//           §35.2 (une requête par personne), §35.3 (le commentaire publié n'est jamais retiré),
//           §35.4 (les trois issues)
// @verifies docs/DESIGN_SYSTEM.md §5.44 (le sélecteur de mentions)
describe('le sélecteur de mentions du composeur (§5.44)', () => {
	const camille = { profile_id: 'p1', full_name: 'Camille Aubert', avatar_url: null }
	const driss = { profile_id: 'p2', full_name: 'Driss Lemoine', avatar_url: null }

	// LA LISTE N'EST PAS LUE AU CHARGEMENT DE LA FICHE (§36.3), et c'est mesurable : la plupart des
	// visites d'une affaire ne mentionnent personne. Une requête émise sur chaque ouverture d'écran
	// serait gratuite sur les neuf dixièmes.
	it('N’ÉMET AUCUNE lecture tant que le sélecteur n’a pas été ouvert', async () => {
		const journal = monter({ lignes: [], mentionnables: { data: [driss], error: null, status: 200 } })
		await screen.findByLabelText(fr['comments.compose.label'])

		expect(journal.nbLecturesMentionnables).toBe(0)
		expect(screen.queryByText(driss.full_name)).toBeNull()
	})

	it('lit la liste à l’ouverture, et rend une case par personne', async () => {
		const journal = monter({
			lignes: [],
			mentionnables: { data: [camille, driss], error: null, status: 200 },
		})
		await userEvent.click(
			await screen.findByRole('button', { name: fr['comments.mentions.toggle'] }),
		)

		expect(await screen.findByRole('checkbox', { name: camille.full_name })).not.toBeNull()
		expect(screen.getByRole('checkbox', { name: driss.full_name })).not.toBeNull()
		expect(journal.nbLecturesMentionnables).toBe(1)
	})

	// ELLE N'EST PAS RELUE À CHAQUE REPLI-DÉPLI : la liste ne change pas entre deux clics, et la
	// relire ferait payer une requête à un geste d'interface.
	it('ne RELIT PAS la liste au repli puis au dépli', async () => {
		const journal = monter({
			lignes: [],
			mentionnables: { data: [driss], error: null, status: 200 },
		})
		const commande = await screen.findByRole('button', { name: fr['comments.mentions.toggle'] })
		await userEvent.click(commande)
		await screen.findByRole('checkbox', { name: driss.full_name })
		await userEvent.click(commande)
		await userEvent.click(screen.getByRole('button', { name: fr['comments.mentions.toggle'] }))

		expect(journal.nbLecturesMentionnables).toBe(1)
	})

	// LE COMPTE VIT SUR LA COMMANDE (§36.5) : un auteur qui replie le sélecteur ne saurait plus,
	// sinon, qui son commentaire mentionne.
	it('porte le compte des personnes cochées sur sa commande, MÊME repliée', async () => {
		monter({ lignes: [], mentionnables: { data: [camille, driss], error: null, status: 200 } })
		const commande = await screen.findByRole('button', { name: fr['comments.mentions.toggle'] })
		await userEvent.click(commande)
		await userEvent.click(await screen.findByRole('checkbox', { name: driss.full_name }))

		const avecCompte = screen.getByRole('button', {
			name: fr['comments.mentions.toggle.count'].replace('{compte}', '1'),
		})
		await userEvent.click(avecCompte)
		expect(screen.queryByRole('checkbox', { name: driss.full_name })).toBeNull()
		expect(
			screen.getByRole('button', {
				name: fr['comments.mentions.toggle.count'].replace('{compte}', '1'),
			}),
		).not.toBeNull()
	})

	// L'ÉTAT VIDE DIT QUE L'ÉTAT EST SAIN, et n'offre AUCUNE action (§36.4) : être seul à lire une
	// affaire n'est pas un manque, et aucun écran du produit ne donne accès à une affaire.
	it('rend l’état vide sans aucune action quand personne d’autre ne lit l’affaire', async () => {
		monter({ lignes: [], mentionnables: { data: [], error: null, status: 200 } })
		await userEvent.click(
			await screen.findByRole('button', { name: fr['comments.mentions.toggle'] }),
		)

		expect(await screen.findByText(fr['comments.mentions.empty'])).not.toBeNull()
		expect(screen.queryByRole('button', { name: fr['comments.mentions.retry'] })).toBeNull()
	})

	// L'ERREUR PORTE SON ACTION DE REPRISE (§5.8) : une liste absente sans moyen de la redemander
	// est une impasse.
	it('rend l’erreur AVEC son action de reprise, qui relit la liste', async () => {
		const journal = monter({
			lignes: [],
			mentionnables: { error: { message: 'refusé' }, status: 401 },
		})
		await userEvent.click(
			await screen.findByRole('button', { name: fr['comments.mentions.toggle'] }),
		)
		expect(await screen.findByText(fr['comments.mentions.error'])).not.toBeNull()

		await userEvent.click(screen.getByRole('button', { name: fr['comments.mentions.retry'] }))
		await waitFor(() => expect(journal.nbLecturesMentionnables).toBe(2))
	})

	// UNE REQUÊTE PAR PERSONNE (§35.2), et la mesure M5 dit pourquoi : un `POST` groupé est tout ou
	// rien et ne nomme pas la mention en cause.
	it('pose UNE mention PAR PERSONNE cochée, après la publication du commentaire', async () => {
		const journal = monter({
			lignes: [],
			mentionnables: { data: [camille, driss], error: null, status: 200 },
		})
		await userEvent.type(
			await screen.findByLabelText(fr['comments.compose.label']),
			'Regardez ceci.',
		)
		await userEvent.click(screen.getByRole('button', { name: fr['comments.mentions.toggle'] }))
		await userEvent.click(await screen.findByRole('checkbox', { name: camille.full_name }))
		await userEvent.click(screen.getByRole('checkbox', { name: driss.full_name }))
		await userEvent.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		await waitFor(() => expect(journal.mentionsPosees).toHaveLength(2))
		expect(journal.mentionsPosees.map((charge) => charge['profile_id'])).toEqual(['p1', 'p2'])
		// L'identifiant est celui que `insert(...).select('id')` a rendu : sans lui, aucune mention
		// ne peut être posée, la clé primaire étant `(comment_id, profile_id)`.
		expect(journal.mentionsPosees[0]?.['comment_id']).toBe('commentaire-neuf')
	})

	// LE COMMENTAIRE PUBLIÉ N'EST JAMAIS RETIRÉ (§35.3), et le refus partiel NOMME la personne.
	// C'est la troisième issue du §35.4 : ni un succès, ni un échec.
	it('nomme la personne non mentionnée, VIDE le brouillon, et ne garde qu’elle de cochée', async () => {
		const journal = monter({
			lignes: [],
			mentionnables: { data: [camille, driss], error: null, status: 200 },
			mentionsRefusees: new Set(['p2']),
		})
		const champ = await screen.findByLabelText(fr['comments.compose.label'])
		await userEvent.type(champ, 'Regardez ceci.')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.mentions.toggle'] }))
		await userEvent.click(await screen.findByRole('checkbox', { name: camille.full_name }))
		await userEvent.click(screen.getByRole('checkbox', { name: driss.full_name }))
		await userEvent.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		const alerte = await screen.findByTestId('mentions-refusees')
		expect(alerte.textContent).toContain(driss.full_name)
		expect(alerte.textContent).not.toContain(camille.full_name)
		expect(alerte.textContent).toContain(fr['comments.mentions.refus.destinataire-sans-acces'])
		// LE BROUILLON EST VIDÉ : le commentaire EXISTE, et le reproposer ferait publier deux fois
		// le même propos. C'est l'écart assumé avec le refus de publication, qui le conserve.
		expect((champ as HTMLTextAreaElement).value).toBe('')
		// La mention refusée reste cochée, la posée ne l'est plus : ce qui reste coché est
		// exactement ce qu'il reste à faire.
		expect((screen.getByRole('checkbox', { name: driss.full_name }) as HTMLInputElement).checked).toBe(
			true,
		)
		expect(
			(screen.getByRole('checkbox', { name: camille.full_name }) as HTMLInputElement).checked,
		).toBe(false)
		expect(journal.charge?.['body']).toBe('Regardez ceci.')
	})

	// UN REFUS DE PUBLICATION NE TENTE AUCUNE MENTION (§35.4, troisième ligne) : il n'y a pas de
	// commentaire à mentionner. Le sélecteur GARDE ses choix, comme le texte est conservé.
	it('ne tente AUCUNE mention quand le commentaire lui-même est refusé', async () => {
		const journal = monter({
			lignes: [],
			insertion: { error: { message: 'refusé', code: '42501' }, status: 403 },
			mentionnables: { data: [driss], error: null, status: 200 },
		})
		await userEvent.type(await screen.findByLabelText(fr['comments.compose.label']), 'x')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.mentions.toggle'] }))
		await userEvent.click(await screen.findByRole('checkbox', { name: driss.full_name }))
		await userEvent.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		await screen.findByText(fr['comments.refus.forbidden'])
		expect(journal.mentionsPosees).toHaveLength(0)
		expect((screen.getByRole('checkbox', { name: driss.full_name }) as HTMLInputElement).checked).toBe(
			true,
		)
	})

	// LE SÉLECTEUR N'EXIGE RIEN (§36.6) : mentionner est facultatif, et le composeur reste ce que
	// `CRM-043` a livré.
	it('publie sans aucune mention, et n’émet alors AUCUNE insertion de mention', async () => {
		const journal = monter({
			lignes: [],
			mentionnables: { data: [driss], error: null, status: 200 },
		})
		await userEvent.type(await screen.findByLabelText(fr['comments.compose.label']), 'Sans mention.')
		await userEvent.click(screen.getByRole('button', { name: fr['comments.compose.submit'] }))

		await waitFor(() => expect(journal.charge?.['body']).toBe('Sans mention.'))
		expect(journal.mentionsPosees).toHaveLength(0)
		expect(screen.queryByTestId('mentions-refusees')).toBeNull()
	})
})

describe('la composition sous le refus de la fiche (CRM-093)', () => {
	it('la zone de saisie, « Mentionner » et « Publier » sont inactifs et citent le motif de la fiche', async () => {
		const { client } = clientFactice({})
		render(
			<FournisseurRefus valeur={{ disabled: true, 'aria-describedby': 'motif-fiche' }}>
				<PanneauTimeline
					client={client}
					idCard="card-1"
					idWorkspace="ws-1"
					idWorkflow="wf-1"
					libellesChamps={new Map()}
					idUtilisateur="moi"
					estAdminWorkspace={false}
				/>
			</FournisseurRefus>,
		)
		const zone = await screen.findByLabelText(fr['comments.compose.label'])
		expect((zone as HTMLTextAreaElement).disabled).toBe(true)
		expect(zone.getAttribute('aria-describedby')).toBe('motif-fiche')
		const mentionner = screen.getByRole('button', { name: fr['comments.mentions.toggle'] })
		expect((mentionner as HTMLButtonElement).disabled).toBe(true)
		expect(mentionner.getAttribute('aria-describedby')).toBe('motif-fiche')
		expect((screen.getByRole('button', { name: fr['comments.compose.submit'] }) as HTMLButtonElement).disabled).toBe(true)
	})
})

describe('les activités dans le fil — CRM-067 (docs/DESIGN_SYSTEM.md §5.63)', () => {
	it('une activité est une LIGNE rangée à la date où elle a EU LIEU, avec le type en mot puis le sujet', async () => {
		monter({
			lignes: [ligne({ id: 'c', body: 'Une parole', created_at: '2026-08-05T10:00:00.000Z' })],
			evenements: [evenement({ id: 'e1', type: 'created', created_at: '2026-08-05T09:00:00.000Z' })],
			// Consignée le LENDEMAIN (`created_at` le 6), elle a eu lieu le 5 à 9 h 30 : entre la création et la parole.
			activites: [activite({ id: 'a1' })],
		})
		const ligneActivite = await screen.findByTestId('activite-fil')
		expect(ligneActivite.textContent).toContain(fr['activities.type.call'])
		expect(ligneActivite.textContent).toContain('Appel de découverte')
		expect(ligneActivite.textContent).toContain('30 min')
		expect(ligneActivite.textContent).toContain('Driss Lemoine')
		const elements = within(screen.getByRole('list')).getAllByRole('listitem')
		const rang = (texte: string) => elements.findIndex((element) => element.textContent?.includes(texte))
		expect(rang(fr['timeline.event.created'])).toBeLessThan(rang('Appel de découverte'))
		expect(rang('Appel de découverte')).toBeLessThan(rang('Une parole'))
		// Une ligne, pas une carte : aucune activité n'est rendue comme un commentaire.
		expect(within(ligneActivite).queryByRole('article')).toBeNull()
	})

	it('la bascule « Activités » compte la source, et l’éteindre masque la ligne sans rien relire', async () => {
		const journal = monter({ activites: [activite({ id: 'a1' }), activite({ id: 'a2', type: 'visio', subject: 'Démo' })] })
		const barre = await screen.findByRole('group', { name: fr['timeline.filters.aria'] })
		const bascule = within(barre).getByRole('button', { name: new RegExp(fr['timeline.filter.activites']) })
		await waitFor(() => expect(bascule.textContent).toContain('2'))
		const lectures = journal.nbLecturesActivites
		await userEvent.click(bascule)
		expect(screen.queryByTestId('activite-fil')).toBeNull()
		expect(bascule.getAttribute('aria-pressed')).toBe('false')
		expect(bascule.textContent).toContain('2')
		expect(journal.nbLecturesActivites).toBe(lectures)
	})

	it('une activité retirée dit « Activité retirée », sans sujet ni auteur', async () => {
		monter({
			activites: [
				activite({ id: 'a1', subject: '', deleted_at: '2026-08-06T09:00:00+00:00', deleted_by: 'profil-1' }),
			],
		})
		const ligneActivite = await screen.findByTestId('activite-fil')
		expect(ligneActivite.textContent).toContain(fr['timeline.activity.retired'])
		expect(ligneActivite.textContent).not.toContain('Driss Lemoine')
		expect(ligneActivite.textContent).not.toContain('30 min')
	})

	it('le fil relit sa troisième source quand le bloc de la fiche le demande', async () => {
		const journal = monter({ activites: [activite({ id: 'a1' })] })
		await screen.findByTestId('activite-fil')
		const avant = journal.nbLecturesActivites
		journal.relireActivites(1)
		await waitFor(() => expect(journal.nbLecturesActivites).toBe(avant + 1))
	})
})
