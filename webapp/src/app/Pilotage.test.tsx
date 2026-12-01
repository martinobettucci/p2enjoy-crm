// @verifies CRM-066 (docs/BACKLOG.md) — analytique de conversion et prévisionnel pondéré,
//           TRANCHE 3 a : le MONTAGE de l'écran `/pilotage` ; TRANCHE 3 b : son sélecteur de portée
// @verifies docs/SPEC-analytique.md §7.1 (le taux porte son nom entier ; zéro décidée rend une
//           phrase et jamais « 0 % »), §7.2 (prévisionnel par devise, terminaux exclus),
//           §7.3 (les trois mentions obligatoires), §5.3 (le total est calculé APRÈS la RLS : une
//           réponse amputée rend un total amputé, sans compensation), §5.4 (l'anonyme est refusé
//           par le privilège, donc `401` et jamais zéro ligne), §8 (la portée workspace),
//           §11.2 (aucune addition de deux devises)
// @verifies docs/DESIGN_SYSTEM.md §5.48 (cet écran), §5.9 (le tableau et son `th scope="row"`),
//           §5.20 (la liste de définitions), §5.33 (le titre de devise conditionnel),
//           §5.8 (les états), §10 (aucun texte en dur, accord par clé)
// @verifies CRM-161 (docs/BACKLOG.md) — tranche T3.d : le Pilotage de plusieurs espaces — rien d'un seul espace ; à partir de
//           deux, le bouton « Espace » en tête, la TÊTE (prévisionnel par devise, taux, mentions) sur tous les espaces
//           affichés, une section par espace (ses entonnoirs, ses étapes sans affaire dans SON catalogue), la portée offerte
//           quand le filtre en isole un seul et gardant le filtre dans l'adresse, le vide sous le filtre (décision 982 ;
//           docs/SPEC-espace-courant.md §16.9.1 ; docs/DESIGN_SYSTEM.md §5.115, §5.48 bis)
//
// CE FICHIER ÉPROUVE L'ÉCRAN, PAS LE REPLI. `analytique.test.ts` couvre déjà la restriction de
// portée, le repli par nœud et par devise, les deux grandeurs dérivées et les deux compteurs
// d'absence ; les répéter ici les ferait diverger. Ce qui est éprouvé ici est ce que le MONTAGE
// ajoute : les cinq issues, la forme du tableau, le titre de devise conditionnel, les mentions
// obligatoires et la phrase de portée.
//
// LA PROPRIÉTÉ DU §5.3 EST ÉPROUVÉE PAR LA RÉPONSE, ET NON PAR UN RÔLE — la règle que
// `CoutsWorkspace.test.tsx` a déjà posée : une preuve unitaire ne peut pas poser une RLS, mais elle
// peut poser ce que la RLS PRODUIT et vérifier que l'écran rend alors des nombres plus petits, sans
// compenser ni signaler un manque qu'il ne connaît pas. C'est `e2e/ui/pilotage.spec.ts` qui exerce
// la RLS réelle avec deux profils.

import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import { userEvent } from '@testing-library/user-event'
import type { ReactElement } from 'react'
import { MemoryRouter } from 'react-router'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { Pilotage } from './Pilotage'
import { fr } from '../i18n/fr'
import type { LigneEntonnoirLue } from '../lib/analytique'
import { valeurOption } from '../lib/pilotage-portee'
import { FournisseurEspace } from './ContexteEspace'
import type { ClientCrm } from '../lib/supabase'

afterEach(cleanup)

/** Une ligne de l'entonnoir, telle que `public.conversion_funnel()` la rend. */
const ligne = (partiel: Partial<LigneEntonnoirLue>): LigneEntonnoirLue => ({
	workspace_id: 'ws1',
	track_id: 'tr1',
	channel_id: 'ch1',
	node_id: 'n1',
	node_key: 'prospection',
	node_label: 'Prospection',
	node_kind: 'open',
	node_position: 1,
	currency: 'EUR',
	cards_count: 1,
	cards_without_amount: 0,
	cards_without_probability: 0,
	amount: 1000,
	weighted_amount: 100,
	...partiel,
})

/**
 * Le jeu de démonstration replié — `docs/SPEC-analytique.md` M6, valeurs MESURÉES le 2026-08-30.
 *
 * Les mêmes nombres que la pile rend : 381 042,50 EUR et 34 600,00 CHF de prévisionnel, sept
 * gagnées contre une perdue. Une divergence entre ce fichier et la mesure se voit, au lieu de se
 * cacher derrière des valeurs inventées pour l'occasion.
 */
const SEED: readonly LigneEntonnoirLue[] = [
	ligne({ cards_count: 11, cards_without_amount: 1, amount: 294200, weighted_amount: 29420 }),
	ligne({
		node_id: 'n2',
		node_key: 'relance',
		node_label: 'Relance',
		node_position: 2,
		currency: 'CHF',
		cards_count: 1,
		amount: 47000,
		weighted_amount: 9400,
	}),
	ligne({
		node_id: 'n2',
		node_key: 'relance',
		node_label: 'Relance',
		node_position: 2,
		cards_count: 8,
		amount: 284350,
		weighted_amount: 56870,
	}),
	ligne({
		node_id: 'n3',
		node_key: 'negociation',
		node_label: 'Négociation',
		node_position: 3,
		cards_count: 9,
		amount: 366850,
		weighted_amount: 230752.5,
	}),
	ligne({
		node_id: 'n4',
		node_key: 'signature',
		node_label: 'Signature',
		node_position: 4,
		currency: 'CHF',
		cards_count: 1,
		amount: 28000,
		weighted_amount: 25200,
	}),
	ligne({
		node_id: 'n5',
		node_key: 'realisation',
		node_label: 'Réalisation',
		node_position: 5,
		cards_count: 1,
		amount: 64000,
		weighted_amount: 64000,
	}),
	ligne({
		node_id: 'n6',
		node_key: 'livre',
		node_label: 'Livré',
		node_kind: 'won',
		node_position: 6,
		cards_count: 7,
		amount: 311000,
		weighted_amount: 311000,
	}),
	ligne({
		node_id: 'n7',
		node_key: 'perdu',
		node_label: 'Perdu',
		node_kind: 'lost',
		node_position: 7,
		cards_count: 1,
		amount: 31000,
		weighted_amount: 0,
	}),
]

/**
 * Le montant tel que l'écran le rend.
 *
 * LE SÉPARATEUR DE MILLIERS DE `fr-FR` EST UNE ESPACE FINE INSÉCABLE (U+202F), et non l'espace
 * ordinaire : écrire `'381 042,50'` à la main dans une assertion la fait échouer sur un caractère
 * que personne ne voit, et invite à « corriger » l'écran. La valeur attendue est donc composée par
 * la MÊME API que le rendu. Ce que l'assertion éprouve n'est pas le format — c'est le NOMBRE, et
 * c'est lui qui change quand la lecture change.
 */
const montantAttendu = (valeur: number) =>
	new Intl.NumberFormat('fr-FR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }).format(
		valeur,
	)

/**
 * L'arborescence que la seconde lecture rend — quatre tracks, six channels (M9).
 *
 * Les slugs et les noms sont ceux du jeu de démonstration, pour que ce fichier et la pile ne
 * puissent pas diverger en silence.
 */
const CHANNELS_SEED: readonly unknown[] = [
	{
		id: 'ch-prospection',
		slug: 'prospection',
		name: 'Prospection',
		tracks: { id: 'tr1', slug: 'conseil-ia', name: 'Conseil & IA', position: 1 },
	},
	{
		id: 'ch-grands-comptes',
		slug: 'grands-comptes',
		name: 'Grands comptes',
		tracks: { id: 'tr1', slug: 'conseil-ia', name: 'Conseil & IA', position: 1 },
	},
	{
		id: 'ch-refonte',
		slug: 'refonte',
		name: 'Refonte de site',
		tracks: { id: 'tr2', slug: 'studio-web', name: 'Studio web', position: 2 },
	},
	{
		id: 'ch-maintenance',
		slug: 'maintenance',
		name: 'Maintenance',
		tracks: { id: 'tr2', slug: 'studio-web', name: 'Studio web', position: 2 },
	},
]

/**
 * Un entonnoir réparti sur DEUX tracks et TROIS channels — la fixture des preuves de portée.
 *
 * `SEED` ci-dessous porte tout sur un seul couple `(tr1, ch1)`, ce qui suffisait à la tranche 3 a
 * mais ne distinguerait aucune portée. Les identifiants sont ceux de `CHANNELS_SEED`, sans quoi la
 * résolution d'un slug ne rendrait rien.
 *
 * `ch-maintenance` ne porte AUCUNE ligne, délibérément : c'est la portée vide, dont le §5.48 bis
 * exige qu'elle garde son sélecteur.
 */
const PORTEES: readonly LigneEntonnoirLue[] = [
	ligne({
		track_id: 'tr1',
		channel_id: 'ch-prospection',
		cards_count: 2,
		amount: 10000,
		weighted_amount: 1000,
	}),
	ligne({
		track_id: 'tr2',
		channel_id: 'ch-refonte',
		node_id: 'n3',
		node_key: 'negociation',
		node_label: 'Négociation',
		node_position: 3,
		cards_count: 1,
		amount: 72000,
		weighted_amount: 46800,
	}),
	ligne({
		track_id: 'tr1',
		channel_id: 'ch-grands-comptes',
		node_id: 'n6',
		node_key: 'livre',
		node_label: 'Livré',
		node_kind: 'won',
		node_position: 6,
		cards_count: 1,
		amount: 210000,
		weighted_amount: 210000,
	}),
]

/**
 * Le catalogue de nœuds, tel que la TROISIÈME lecture le rend — `docs/SPEC-analytique.md` M10.
 *
 * SEPT NŒUDS, ET NON HUIT, parce que la requête écarte les archivés côté serveur : le seed en porte
 * huit, dont `qualification` est ARCHIVÉ (`archived_at = 2026-03-01`, MESURÉ). Cette fixture est ce
 * que la lecture REND, jamais ce que la table contient — mettre le huitième ici ferait éprouver une
 * réponse que la base n'émet pas.
 *
 * Les identifiants sont ceux de `PORTEES` et de `SEED`, sans quoi aucun nœud ne serait reconnu comme
 * peuplé.
 */
const CATALOGUE_SEED: readonly unknown[] = [
	{ id: 'n1', key: 'prospection', label: 'Prospection', kind: 'open', position: 1 },
	{ id: 'n2', key: 'relance', label: 'Relance', kind: 'open', position: 2 },
	{ id: 'n3', key: 'negociation', label: 'Négociation', kind: 'open', position: 3 },
	{ id: 'n4', key: 'signature', label: 'Signature', kind: 'open', position: 4 },
	{ id: 'n5', key: 'realisation', label: 'Réalisation', kind: 'open', position: 5 },
	{ id: 'n6', key: 'livre', label: 'Livré', kind: 'won', position: 6 },
	{ id: 'n7', key: 'perdu', label: 'Perdu', kind: 'lost', position: 7 },
]

/**
 * Un client dont la RPC rend ce qu'on lui donne, et dont `from` rend l'arborescence des portées.
 *
 * **RÉVISÉ PAR LA TRANCHE 3 b, JAMAIS CONTOURNÉ.** Ce double ne portait que `rpc` : l'écran ne
 * faisait alors qu'une lecture. Il en fait désormais une SECONDE — les channels lisibles avec leur
 * track (`docs/SPEC-analytique.md` §8 bis.4) —, et un double qui ne la porterait pas ferait échouer
 * les vingt-deux preuves de la tranche 3 a sur `client.from is not a function`, c'est-à-dire sur le
 * double et non sur le produit. Le motif est écrit ici plutôt que laissé à deviner.
 */
function clientQuiRend(reponse: {
	data?: unknown
	error?: { message: string } | null
	status?: number
	channels?: readonly unknown[]
	erreurChannels?: { message: string; status: number }
	catalogue?: readonly unknown[]
	erreurCatalogue?: { message: string; status: number }
}): ClientCrm {
	// LE DOUBLE AIGUILLE SUR LA TABLE, et il le DOIT : l'écran lit deux tables différentes, et un
	// double qui rendrait les mêmes lignes aux deux ferait passer des channels pour des nœuds de
	// catalogue — une preuve verte sur une donnée que le produit ne rencontre jamais.
	const requetePour = (table: string) => {
		const echec = table === 'channels' ? reponse.erreurChannels : reponse.erreurCatalogue
		const lignes =
			table === 'channels' ? (reponse.channels ?? CHANNELS_SEED) : (reponse.catalogue ?? CATALOGUE_SEED)
		const requete: Record<string, unknown> = {
			select: () => requete,
			eq: () => requete,
			is: () => requete,
			order: () => requete,
			then: (resoudre: (valeur: unknown) => unknown) =>
				Promise.resolve({
					data: echec === undefined ? lignes : null,
					error: echec === undefined ? null : { message: echec.message },
					status: echec?.status ?? 200,
				}).then(resoudre),
		}
		return requete
	}
	return {
		rpc: vi.fn(() =>
			Promise.resolve({
				data: reponse.data ?? [],
				error: reponse.error ?? null,
				status: reponse.status ?? 200,
			}),
		),
		from: vi.fn((table: string) => requetePour(table)),
	} as unknown as ClientCrm
}

/**
 * Monte l'écran DANS UN ROUTEUR — révision de la tranche 3 b, elle aussi assumée.
 *
 * La portée vit dans la chaîne de requête (`docs/SPEC-analytique.md` §8 bis.2), et l'écran appelle
 * donc `useSearchParams`. Ce n'est pas une commodité de preuve : c'est le contrat de l'écran qui a
 * changé, et le monter hors routeur n'aurait plus aucun sens — `/pilotage` est une route.
 */
function rendre(element: ReactElement, adresse = '/pilotage') {
	return render(<MemoryRouter initialEntries={[adresse]}>{element}</MemoryRouter>)
}

/** Le tableau d'une devise, désigné par le nom accessible de sa région (§5.48). */
const tableauDe = (devise: string) =>
	screen.getByRole('region', {
		name: fr['pilotage.funnel.currency'].replace('{devise}', devise),
	})

describe('Pilotage — les deux grandeurs dérivées (§7.1, §7.2)', () => {
	it('rend le prévisionnel PAR DEVISE, et aucun total toutes devises confondues', async () => {
		// §11.2 : aucun taux de change n'existe dans le dépôt, et un total « toutes devises » serait
		// un nombre que personne n'a arbitré. Les nœuds terminaux en sont exclus — 311 000 de
		// « Livré » n'y figure pas —, et c'est le §7.2.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		const previsionnel = await screen.findByTestId('pilotage-previsionnel')
		const devises = within(previsionnel).getAllByTestId('pilotage-previsionnel-devise')
		expect(devises.map((d) => d.getAttribute('data-devise'))).toEqual(['CHF', 'EUR'])
		expect(devises[0]?.textContent).toContain(montantAttendu(34600))
		expect(devises[1]?.textContent).toContain(montantAttendu(381042.5))
		// Le total qu'une addition naïve produirait — 415 642,50 — n'est écrit nulle part.
		expect(previsionnel.textContent).not.toContain('415')
	})

	it('LE CODE DEVISE OCCUPE SON PROPRE ÉLÉMENT, jamais un nœud accolé au nombre', async () => {
		// Défaut « Discussion1 » du §5.11 : un nœud de texte nu devient un élément flex anonyme que
		// `gap` ne sépare pas, et la capture rendait « 381 042,50EUR ».
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		const devises = await screen.findAllByTestId('pilotage-previsionnel-devise')
		const enfants = [...(devises[1]?.children ?? [])].map((n) => n.textContent)
		expect(enfants).toEqual([montantAttendu(381042.5), 'EUR'])
	})

	it('le taux porte SON NOM ENTIER, et son numérateur avec son dénominateur', async () => {
		// « Taux de conversion des affaires DÉCIDÉES », jamais « taux de conversion » tout court : le
		// nom est la moitié de la règle (§7.1). Et un pourcentage nu ne dit pas sur combien il porte.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		expect(await screen.findByText(fr['pilotage.rate.term'])).toBeTruthy()
		const taux = screen.getByTestId('pilotage-taux')
		expect(taux.textContent).toContain('87,5')
		expect(screen.getByTestId('pilotage-taux-detail').textContent).toBe(
			'7 gagnées sur 8 décidées',
		)
	})

	it('ZÉRO AFFAIRE DÉCIDÉE REND UNE PHRASE, JAMAIS « 0 % »', async () => {
		// Un taux de 0 % dit « tout a été perdu » ; l'absence de toute décision ne dit rien (§7.1).
		// La distinction est portée par le type — `taux` vaut `null` —, et l'écran doit la rendre.
		const ouvertes = SEED.filter((l) => l.node_kind === 'open')
		rendre(<Pilotage client={clientQuiRend({ data: ouvertes })} />)
		const taux = await screen.findByTestId('pilotage-taux')
		expect(taux.textContent).toBe(fr['pilotage.rate.unknown'])
		expect(taux.textContent).not.toContain('%')
		expect(screen.queryByTestId('pilotage-taux-detail')).toBeNull()
	})

	it('AUCUNE AFFAIRE OUVERTE REND UNE PHRASE, JAMAIS « 0,00 »', async () => {
		// Symétrique du cas ci-dessus, et pour son motif : un zéro se lirait comme une prévision
		// nulle au lieu d'une absence de prévision.
		const closes = SEED.filter((l) => l.node_kind !== 'open')
		rendre(<Pilotage client={clientQuiRend({ data: closes })} />)
		const previsionnel = await screen.findByTestId('pilotage-previsionnel')
		expect(previsionnel.textContent).toBe(fr['pilotage.forecast.none'])
	})

	it('l’accord se fait par CLÉ, jamais par un gabarit paramétré (§10)', async () => {
		// « 1 gagnées sur 2 décidées » serait faux. Une seule gagnée, une clé distincte.
		const uneGagnee = [
			ligne({ node_id: 'n6', node_key: 'livre', node_kind: 'won', node_position: 6, cards_count: 1 }),
			ligne({ node_id: 'n7', node_key: 'perdu', node_kind: 'lost', node_position: 7, cards_count: 1 }),
		]
		rendre(<Pilotage client={clientQuiRend({ data: uneGagnee })} />)
		expect((await screen.findByTestId('pilotage-taux-detail')).textContent).toBe(
			'1 gagnée sur 2 décidées',
		)
	})
})

describe('Pilotage — l’entonnoir (§5.48)', () => {
	it('rend UN TABLEAU PAR DEVISE, et n’en mêle jamais deux', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		expect(screen.getAllByRole('table')).toHaveLength(2)
		expect(tableauDe('CHF')).toBeTruthy()
		expect(tableauDe('EUR')).toBeTruthy()
	})

	it('LE TITRE DE DEVISE EST VISIBLE dès qu’il y en a plusieurs (§5.33)', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		expect(await screen.findByRole('heading', { name: 'Entonnoir en EUR' })).toBeTruthy()
		expect(screen.getByRole('heading', { name: 'Entonnoir en CHF' })).toBeTruthy()
	})

	it('LE TITRE DE DEVISE EST ABSENT sur une devise unique — le cas attendu', async () => {
		// « s'il n'y en a qu'une, l'utilisateur ne voit rien de cette mécanique » (§5.33) : un titre
		// permanent serait du bruit à chaque ouverture. Le nom ACCESSIBLE de la région, lui, reste.
		const euros = SEED.filter((l) => l.currency === 'EUR')
		rendre(<Pilotage client={clientQuiRend({ data: euros })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		expect(screen.queryByRole('heading', { name: 'Entonnoir en EUR' })).toBeNull()
		expect(tableauDe('EUR')).toBeTruthy()
	})

	it('L’ORDRE DES LIGNES EST CELUI DU CATALOGUE, jamais un classement par montant', async () => {
		// Un entonnoir est un CHEMIN (§5.48) : trié par montant, « Livré » — 311 000 — remonterait
		// au-dessus de « Prospection », et l'écran deviendrait un palmarès.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		const euros = within(tableauDe('EUR')).getAllByTestId('pilotage-ligne')
		expect(euros.map((l) => l.getAttribute('data-noeud'))).toEqual([
			'prospection',
			'relance',
			'negociation',
			'realisation',
			'livre',
			'perdu',
		])
	})

	it('LE GENRE EST UN MOT, et ce sont les mots exacts du §5.18', async () => {
		// C'est lui, et lui seul, qui dit pourquoi « Livré » ne figure pas dans le prévisionnel.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		const euros = within(tableauDe('EUR')).getAllByTestId('pilotage-ligne')
		const genres = euros.map((l) => within(l).getByTestId('pilotage-genre').textContent)
		expect(genres).toEqual([
			fr['admin.catalog.kind.open'],
			fr['admin.catalog.kind.open'],
			fr['admin.catalog.kind.open'],
			fr['admin.catalog.kind.open'],
			fr['admin.catalog.kind.won'],
			fr['admin.catalog.kind.lost'],
		])
	})

	it('le libellé du nœud est un `th scope="row"`, jamais une cellule ordinaire (§5.9)', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		const premiere = within(tableauDe('EUR')).getAllByTestId('pilotage-ligne')[0]!
		const entete = within(premiere).getByRole('rowheader')
		expect(entete.textContent).toBe('Prospection')
		expect(entete.getAttribute('scope')).toBe('row')
		// ALIGNÉ À GAUCHE EXPLICITEMENT : un `th` est centré par défaut, et l'alignement s'écrit sur
		// la cellule — la règle générale que le §5.30 a payée en regardant une capture.
		expect(entete.className).toContain('text-left')
	})

	it('AUCUN LIEN, et l’absence est assumée (§5.48)', async () => {
		// C'est l'écart avec le §5.33, dont chaque libellé de track mène à ses coûts : un NŒUD n'est
		// pas adressable, et un lien vers une adresse inexistante serait une commande morte.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		expect(screen.queryAllByRole('link')).toHaveLength(0)
	})

	it('AUCUNE COMMANDE D’ÉCRITURE, et aucune colonne triable', async () => {
		// L'écran MESURE, il n'agit pas (§5.48) ; et un tri ferait de l'entonnoir un palmarès. La
		// seule cible interactive de l'écran est la reprise de l'état d'erreur, éprouvée plus bas.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		expect(screen.queryAllByRole('button')).toHaveLength(0)
		expect(screen.queryAllByRole('columnheader', { name: /trier/i })).toHaveLength(0)
	})
})

describe('Pilotage — les mentions obligatoires du §7.3', () => {
	it('écrit « n affaires sans montant » dès que le compte est non nul', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		expect((await screen.findByTestId('pilotage-sans-montant')).textContent).toBe(
			'1 affaire sans montant renseigné.',
		)
	})

	it('n’écrit RIEN quand le compte est nul — « 0 affaire sans montant » ne dit rien', async () => {
		const complet = SEED.map((l) => ({ ...l, cards_without_amount: 0 }))
		rendre(<Pilotage client={clientQuiRend({ data: complet })} />)
		await screen.findAllByTestId('pilotage-entonnoir')
		expect(screen.queryByTestId('pilotage-sans-montant')).toBeNull()
	})

	it('les mentions TRAVERSENT les devises — ce sont des affaires, pas de l’argent', async () => {
		const melange = [
			ligne({ currency: 'EUR', cards_without_probability: 2 }),
			ligne({ currency: 'CHF', cards_without_probability: 3 }),
		]
		rendre(<Pilotage client={clientQuiRend({ data: melange })} />)
		expect((await screen.findByTestId('pilotage-sans-probabilite')).textContent).toBe(
			'5 affaires sans probabilité renseignée.',
		)
	})

	it('LA PORTÉE EST ÉCRITE, et sans elle l’écart entre deux profils se lirait comme une erreur', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		expect((await screen.findByTestId('pilotage-portee')).textContent).toBe(fr['pilotage.scope'])
	})
})

describe('Pilotage — les états (§5.8, §5.48)', () => {
	it('LE REFUS N’EST PAS DÉGUISÉ EN VIDE : un `401` rend le refus, jamais « aucune affaire »', async () => {
		// La fonction est refusée à l'anonyme PAR LE PRIVILÈGE (§5.4). Masquer ce `401` en « aucune
		// affaire » ferait lire une absence de DROIT comme un portefeuille vide.
		rendre(
			<Pilotage
				client={clientQuiRend({ error: { message: 'permission denied' }, status: 401 })}
			/>,
		)
		expect(await screen.findByTestId('etat-refus')).toBeTruthy()
		expect(screen.getByRole('heading').textContent).toBe(fr['pilotage.forbidden.title'])
		expect(screen.queryByTestId('etat-vide')).toBeNull()
	})

	it('une panne réseau rend l’erreur AVEC sa reprise, et la reprise relit réellement', async () => {
		const client = {
			rpc: vi
				.fn()
				.mockRejectedValueOnce(new Error('fetch failed'))
				.mockResolvedValue({ data: SEED, error: null, status: 200 }),
		} as unknown as ClientCrm
		rendre(<Pilotage client={client} />)
		const reprise = await screen.findByRole('button', { name: fr['state.error.retry'] })
		reprise.click()
		await waitFor(() => expect(screen.getAllByTestId('pilotage-entonnoir').length).toBe(2))
		expect(client.rpc).toHaveBeenCalledTimes(2)
	})

	it('UN ENTONNOIR VIDE REND L’ÉTAT VIDE, SANS AUCUNE ACTION', async () => {
		// L'écart au §5.8 que la corbeille, le carnet et les affaires figées prennent déjà : une
		// affaire se crée depuis un board, que cet écran ne connaît pas.
		rendre(<Pilotage client={clientQuiRend({ data: [] })} />)
		expect(await screen.findByTestId('etat-vide')).toBeTruthy()
		expect(screen.getByRole('heading').textContent).toBe(fr['pilotage.empty.title'])
		expect(screen.queryAllByRole('button')).toHaveLength(0)
		expect(screen.queryAllByRole('link')).toHaveLength(0)
		// La phrase de portée n'est PAS rendue sur l'état vide : il n'y a aucun nombre à qualifier.
		expect(screen.queryByTestId('pilotage-portee')).toBeNull()
	})

	it('AUCUN CLIENT EST UN ÉTAT, PAS UNE ATTENTE', async () => {
		rendre(<Pilotage client={null} />)
		expect(screen.getByTestId('etat-vide')).toBeTruthy()
		expect(screen.getByRole('heading').textContent).toBe(fr['pilotage.noworkspace.title'])
	})
})

describe('Pilotage — le total suit la LECTURE, et l’écran ne compense rien (§5.3)', () => {
	it('une réponse amputée rend des nombres plus petits, sans mention de ce qui manque', async () => {
		// Ce que la RLS PRODUIT pour la lectrice, mesuré : trois lignes repliées diffèrent —
		// `prospection` 11 → 10, `relance` 8 → 6, `livre` 7 → 6 —, et son prévisionnel vaut
		// 344 892,50 contre 381 042,50. L'écran rend ce que le backend consent, il ne complète pas.
		const lectrice = SEED.map((l) => {
			if (l.currency !== 'EUR') return l
			if (l.node_key === 'prospection') return { ...l, affaires: 10, weighted_amount: 26670 }
			if (l.node_key === 'relance') return { ...l, affaires: 6, weighted_amount: 47390 }
			if (l.node_key === 'livre') return { ...l, affaires: 6, weighted_amount: 261000 }
			return l
		})
		rendre(<Pilotage client={clientQuiRend({ data: lectrice })} />)
		const devises = await screen.findAllByTestId('pilotage-previsionnel-devise')
		// 26 670 + 47 390 + 230 752,50 + 64 000 = 368 812,50 : plus petit, et calculé sur ce qui a
		// été rendu. Le franc, lui, ne bouge pas — aucune des affaires manquantes n'est en francs.
		expect(devises[1]?.textContent).toContain(montantAttendu(368812.5))
		expect(devises[0]?.textContent).toContain(montantAttendu(34600))
		// L'ÉCRAN NE NOMME JAMAIS CE QU'IL NE MONTRE PAS : aucune phrase ne dit qu'une affaire est
		// masquée, et les divulguer par la bande est ce que le §5.48 interdit.
		expect(screen.queryByText(/masqué/i)).toBeNull()
	})
})

// @verifies CRM-066 — TRANCHE 3 b : le sélecteur de portée
// @verifies docs/SPEC-analytique.md §8 bis.2 (deux clés, et M8 ; le repli sans erreur),
//           §8 bis.3 (changer de portée ne relit rien ; les grandeurs suivent la portée),
//           §8 bis.4 (l'échec de la seconde lecture ne casse pas l'écran)
// @verifies docs/DESIGN_SYSTEM.md §5.48 bis (la place du sélecteur, ses `optgroup`, ses états,
//           la portée réellement appliquée, l'état vide qui garde son sélecteur)
describe('Pilotage — le sélecteur de portée (§8 bis, §5.48 bis)', () => {
	const selecteur = () => screen.getByTestId('pilotage-selecteur-portee') as HTMLSelectElement

	it('rend le sélecteur EN TÊTE, avant les deux grandeurs (§5.48 bis)', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />)
		await screen.findByTestId('pilotage-grandeurs')
		// Ce qui QUALIFIE se lit avant ce qu'il qualifie : la comparaison est de position dans le
		// document, pas de classe CSS — un ordre visuel obtenu par `order:` passerait à côté.
		const position = selecteur().compareDocumentPosition(screen.getByTestId('pilotage-grandeurs'))
		expect(position & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
	})

	it('groupe les options par track, l’intitulé du groupe étant une DONNÉE (§10)', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />)
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		const groupes = [...selecteur().querySelectorAll('optgroup')]
		expect(groupes.map((groupe) => groupe.label)).toEqual(['Conseil & IA', 'Studio web'])
		// CHAQUE OPTION NOMME SON TRACK — défaut trouvé en regardant une capture : un `select`
		// FERMÉ ne rend que le texte de l'option retenue, et l'intitulé du groupe y est invisible.
		// « Tout le track » s'y lisait sans dire lequel. L'ordre des channels, lui, est celui du
		// serveur, jamais retrié à l'écran.
		expect([...groupes[1]!.querySelectorAll('option')].map((o) => o.textContent)).toEqual([
			'Studio web — tout le track',
			'Studio web — Refonte de site',
			'Studio web — Maintenance',
		])
	})

	it('« Tout l’espace de travail » est HORS de tout groupe, et c’est le défaut', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />)
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		const tete = selecteur().querySelector('option')
		expect(tete?.textContent).toBe(fr['pilotage.scope.all'])
		expect(tete?.parentElement?.tagName).toBe('SELECT')
		expect(selecteur().value).toBe('')
	})

	it('`?track=` restreint les tableaux ET les deux grandeurs (§8 bis.3)', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />, '/pilotage?track=studio-web')
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		const devises = screen.getAllByTestId('pilotage-previsionnel-devise')
		// Le seul nœud de `studio-web` est `Négociation`, pondéré 46 800. Un prévisionnel d'espace
		// de travail — 47 800 — au-dessus d'un entonnoir de track serait un écran qui ment.
		expect(devises).toHaveLength(1)
		expect(devises[0]?.textContent).toContain(montantAttendu(46800))
		expect(screen.getAllByTestId('pilotage-ligne')).toHaveLength(1)
		// Aucune affaire décidée dans cette portée : le taux est INCONNU, jamais 0 % (§7.1).
		expect(screen.getByTestId('pilotage-taux').textContent).toBe(fr['pilotage.rate.unknown'])
	})

	it('`?track=` et `?channel=` ensemble restreignent au channel', async () => {
		rendre(
			<Pilotage client={clientQuiRend({ data: PORTEES })} />,
			'/pilotage?track=conseil-ia&channel=prospection',
		)
		// LA RESTRICTION N'EST APPLICABLE QU'UNE FOIS L'ARBRE LU : avant lui, aucun slug ne se
		// résout et l'écran rend l'espace entier — ce qui est exactement le repli voulu (§8 bis.2),
		// et non un état transitoire à masquer. L'attente porte donc sur l'état RÉSOLU.
		await waitFor(() =>
			expect((screen.getByTestId('pilotage-selecteur-portee') as HTMLSelectElement).disabled).toBe(
				false,
			),
		)
		const lignes = screen.getAllByTestId('pilotage-ligne')
		expect(lignes).toHaveLength(1)
		expect(within(lignes[0]!).getByTestId('pilotage-affaires').textContent).toBe('2')
	})

	it('`?channel=` SEUL ne désigne rien — et c’est M8, pas un oubli', async () => {
		// Un slug de channel n'est unique que dans son track. Deviner lequel des homonymes était
		// visé montrerait le portefeuille d'un autre track.
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />, '/pilotage?channel=prospection')
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		expect(selecteur().value).toBe('')
		expect(screen.getAllByTestId('pilotage-ligne')).toHaveLength(3)
	})

	it('un channel cherché dans le MAUVAIS track replie sur ce track, sans erreur', async () => {
		// `grands-comptes` existe, mais dans `conseil-ia`. Le repli garde ce qui a été compris —
		// le track — et abandonne ce qui ne l'a pas été.
		rendre(
			<Pilotage client={clientQuiRend({ data: PORTEES })} />,
			'/pilotage?track=studio-web&channel=grands-comptes',
		)
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		expect(selecteur().value).toBe('studio-web')
		expect(screen.queryByTestId('etat-erreur')).toBeNull()
	})

	it('un track inconnu replie sur l’espace de travail, et le SÉLECTEUR le dit', async () => {
		// Le repli n'est pas silencieux À L'ŒIL : le sélecteur montre la portée réellement
		// appliquée. L'écran n'écrit pour autant aucune erreur — « ce track n'existe pas »
		// renseignerait par la bande sur ce que la RLS ferme.
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />, '/pilotage?track=inexistant')
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		expect(selecteur().value).toBe('')
		expect(screen.queryByTestId('etat-erreur')).toBeNull()
		expect(screen.getAllByTestId('pilotage-ligne')).toHaveLength(3)
	})

	it('la phrase de portée NOMME le track puis le channel, et le nom est une donnée', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />, '/pilotage?track=studio-web')
		await waitFor(() =>
			expect(screen.getByTestId('pilotage-portee').textContent).toBe(
				fr['pilotage.scope.track'].replace('{nom}', 'Studio web'),
			),
		)
		cleanup()
		rendre(
			<Pilotage client={clientQuiRend({ data: PORTEES })} />,
			'/pilotage?track=conseil-ia&channel=prospection',
		)
		await waitFor(() =>
			expect(screen.getByTestId('pilotage-portee').textContent).toBe(
				fr['pilotage.scope.channel'].replace('{nom}', 'Prospection'),
			),
		)
	})

	it('CHANGER DE PORTÉE N’ÉMET AUCUNE REQUÊTE (§8 bis.3)', async () => {
		const client = clientQuiRend({ data: PORTEES })
		rendre(<Pilotage client={client} />)
		await waitFor(() => expect(selecteur().disabled).toBe(false))
		// TROIS lectures en tout, et une seule de chaque : l'entonnoir, l'arborescence des portées
		// et le catalogue des nœuds.
		expect(client.rpc).toHaveBeenCalledTimes(1)
		expect(client.from).toHaveBeenCalledTimes(2)

		await userEvent.selectOptions(selecteur(), 'studio-web')

		await waitFor(() => expect(screen.getAllByTestId('pilotage-ligne')).toHaveLength(1))
		// La fonction rend déjà le grain le plus fin (§5.2) : le sélecteur replie des lignes DÉJÀ
		// lues. Un appel par portée en ferait un filtre serveur, c'est-à-dire une seconde
		// définition de la restriction.
		expect(client.rpc).toHaveBeenCalledTimes(1)
		expect(client.from).toHaveBeenCalledTimes(2)
	})

	it('une portée VIDE garde son sélecteur au-dessus, et porte son propre texte', async () => {
		// Le remplacer par l'état vide enfermerait le lecteur dans une portée qu'il ne pourrait
		// plus quitter qu'en éditant l'adresse. Et « ouvrez une affaire depuis un board » serait
		// faux là où l'espace de travail en porte trois.
		rendre(
			<Pilotage client={clientQuiRend({ data: PORTEES })} />,
			'/pilotage?track=studio-web&channel=maintenance',
		)
		await screen.findByTestId('etat-vide')
		expect(selecteur()).toBeTruthy()
		expect(selecteur().value).toBe('studio-web/maintenance')
		expect(screen.getByRole('heading').textContent).toBe(fr['pilotage.empty.scope.title'])
	})

	it('un espace de travail SANS aucune ligne n’offre aucun sélecteur', async () => {
		// Il n'y a alors aucune portion à isoler, et aucune lecture d'arborescence n'a même pu
		// partir : `conversion_funnel()` ne rend aucun `workspace_id` à nommer.
		rendre(<Pilotage client={clientQuiRend({ data: [] })} />)
		await screen.findByTestId('etat-vide')
		expect(screen.queryByTestId('pilotage-selecteur-portee')).toBeNull()
		expect(screen.getByRole('heading').textContent).toBe(fr['pilotage.empty.title'])
	})

	it('L’ÉCHEC DE LA SECONDE LECTURE DÉSACTIVE LE SÉLECTEUR, ET REND L’ENTONNOIR (§8 bis.4)', async () => {
		// La liste des portées n'est pas la condition de la lecture : l'entonnoir est la lecture
		// principale. Un `select` vide mais actif serait la commande morte du §5.21.
		rendre(
			<Pilotage
				client={clientQuiRend({
					data: PORTEES,
					erreurChannels: { message: 'permission denied', status: 403 },
				})}
			/>,
		)
		const lignes = await screen.findAllByTestId('pilotage-ligne')
		expect(lignes).toHaveLength(3)
		expect(selecteur().disabled).toBe(true)
		expect(screen.queryByTestId('etat-erreur')).toBeNull()
	})

	it('une portée que l’arbre ne résout pas rend l’espace entier, jamais un entonnoir vide', async () => {
		// La seconde lecture ayant échoué, `?track=studio-web` ne se résout pas. L'écran rend
		// l'espace de travail — ce que le sélecteur affiche — plutôt qu'un vide qui ferait croire
		// que le track ne porte rien.
		rendre(
			<Pilotage
				client={clientQuiRend({
					data: PORTEES,
					erreurChannels: { message: 'boom', status: 500 },
				})}
			/>,
			'/pilotage?track=studio-web',
		)
		const lignes = await screen.findAllByTestId('pilotage-ligne')
		expect(lignes).toHaveLength(3)
		expect(screen.getByTestId('pilotage-portee').textContent).toBe(fr['pilotage.scope'])
	})
})

// @verifies CRM-066 — TRANCHE 3 c : les nœuds du catalogue sans affaire, NOMMÉS
// @verifies docs/SPEC-analytique.md §8 bis.5 (un nom, jamais un zéro ; l'échec de la lecture ne
//           casse pas l'écran), §11.2 (aucune devise inventée)
// @verifies docs/DESIGN_SYSTEM.md §5.48 bis (la place, la graduation, l'ordre, l'accord par clé)
describe('Pilotage — les nœuds sans affaire (§8 bis.5, §5.48 bis)', () => {
	const vides = () => screen.getByTestId('pilotage-noeuds-vides')
	const portee = () => screen.getByTestId('pilotage-selecteur-portee') as HTMLSelectElement
	const attendreResolution = () => waitFor(() => expect(portee().disabled).toBe(false))

	it('NOMME le nœud vide, sans devise et SANS AUCUN MONTANT', async () => {
		// Restreint au channel `refonte`, seul `Négociation` est peuplé.
		rendre(
			<Pilotage client={clientQuiRend({ data: PORTEES })} />,
			'/pilotage?track=studio-web&channel=refonte',
		)
		await attendreResolution()
		expect(vides().textContent).toMatch(/^Aucune affaire active aux étapes /)
		// AUCUN MONTANT, AUCUNE DEVISE : un « 0,00 » aurait affirmé une mesure que l'écran n'a pas
		// faite, et un « Qualification / CHF / 0 » aurait inventé une devise à ce nœud.
		expect(vides().textContent).not.toMatch(/0,00/)
		expect(vides().textContent).not.toMatch(/EUR|CHF/)
		// Et aucune ligne de tableau n'est inventée pour un nœud vide.
		const lignes = screen.queryAllByTestId('pilotage-ligne')
		expect(lignes).toHaveLength(1)
		expect(lignes[0]?.textContent).toMatch(/Négociation/)
	})

	it('LES NOMME DANS L’ORDRE DU CATALOGUE, et l’accord se fait par clé (§10)', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: PORTEES })} />, '/pilotage?track=studio-web')
		await attendreResolution()
		const texte = vides().textContent ?? ''
		expect(texte.startsWith('Aucune affaire active aux étapes')).toBe(true)
		const rangs = ['Prospection', 'Relance', 'Signature', 'Réalisation', 'Livré', 'Perdu']
		const positions = rangs.map((libelle) => texte.indexOf(libelle))
		expect(positions.every((position) => position >= 0)).toBe(true)
		// L'entonnoir est un CHEMIN : l'ordre dit OÙ est le trou.
		expect([...positions].sort((a, b) => a - b)).toEqual(positions)
		// `Négociation` est peuplé dans cette portée : il n'est pas nommé.
		expect(texte).not.toMatch(/Négociation/)
	})

	it('L’ACCORD AU SINGULIER EST UNE AUTRE CLÉ, jamais un gabarit paramétré', async () => {
		// « 1 nœuds » est faux. Un catalogue d'un seul nœud, vide, rend la phrase singulière.
		rendre(
			<Pilotage
				client={clientQuiRend({
					data: PORTEES,
					catalogue: [{ id: 'nX', key: 'x', label: 'Qualification', kind: 'open', position: 9 }],
				})}
			/>,
		)
		await attendreResolution()
		expect(vides().textContent).toBe(
			fr['pilotage.empty.nodes.one'].replace('{noeuds}', 'Qualification'),
		)
	})

	it('LA MENTION SUIT LA PORTÉE : un nœud peuplé ailleurs y est vide', async () => {
		// C'est la lecture que cet écran vient faire — voir de quelles étapes un channel est absent.
		rendre(
			<Pilotage client={clientQuiRend({ data: PORTEES })} />,
			'/pilotage?track=conseil-ia&channel=prospection',
		)
		await attendreResolution()
		// Seul `Prospection` est peuplé dans ce channel ; `Livré`, peuplé dans `grands-comptes`, y
		// est vide.
		expect(vides().textContent).toMatch(/Livré/)
		expect(vides().textContent).not.toMatch(/Prospection/)
	})

	it('N’ÉCRIT RIEN quand tous les nœuds ACTIFS sont peuplés — et c’est le cas du seed', async () => {
		// MESURÉ : à portée workspace, l'entonnoir de l'administratrice touche les SEPT nœuds non
		// archivés du catalogue. Le huitième, `qualification`, est ARCHIVÉ et n'est donc pas rendu
		// par la lecture — la contre-épreuve de son exclusion, et non un manque.
		rendre(<Pilotage client={clientQuiRend({ data: SEED })} />)
		await screen.findAllByTestId('pilotage-ligne')
		expect(screen.queryByTestId('pilotage-noeuds-vides')).toBeNull()
	})

	it('N’EST JAMAIS RENDUE SUR L’ÉTAT VIDE — ce serait répéter l’état vide en le chiffrant', async () => {
		rendre(<Pilotage client={clientQuiRend({ data: [] })} />)
		await screen.findByTestId('etat-vide')
		expect(screen.queryByTestId('pilotage-noeuds-vides')).toBeNull()
	})

	it('L’ÉCHEC DE LA LECTURE DU CATALOGUE NE CASSE PAS L’ÉCRAN (§8 bis.5)', async () => {
		// Nommer un nœud vide ENRICHIT la lecture, il n'en est pas la condition : les tableaux sont
		// rendus, et la mention n'est simplement pas écrite.
		rendre(
			<Pilotage
				client={clientQuiRend({
					data: PORTEES,
					erreurCatalogue: { message: 'permission denied', status: 403 },
				})}
			/>,
			'/pilotage?track=studio-web',
		)
		await attendreResolution()
		expect(screen.getAllByTestId('pilotage-ligne').length).toBeGreaterThan(0)
		expect(screen.queryByTestId('pilotage-noeuds-vides')).toBeNull()
		expect(screen.queryByTestId('etat-erreur')).toBeNull()
	})
})

describe('Pilotage — de tous les espaces (`CRM-161` T3.d, décision 982, §16.9.1)', () => {
	const P2ENJOY = { id: 'ws1', name: 'P2Enjoy SAS', slug: 'p2enjoy' }
	const LUMEN = { id: 'ws2', name: 'Studio Lumen', slug: 'studio-lumen' }
	// Deux espaces, chacun avec SON catalogue : « Prospection » existe dans les deux, sous deux identifiants.
	const ligneP = (partiel: Partial<LigneEntonnoirLue>) => ligne({ workspace_id: 'ws1', ...partiel })
	const ligneL = (partiel: Partial<LigneEntonnoirLue>) =>
		ligne({
			workspace_id: 'ws2',
			track_id: 'trL',
			channel_id: 'chL',
			node_id: 'm1',
			node_key: 'prospection',
			node_label: 'Prospection',
			node_position: 1,
			...partiel,
		})
	const DES_DEUX: readonly LigneEntonnoirLue[] = [
		ligneP({ cards_count: 2, amount: 1000, weighted_amount: 100 }),
		ligneP({ node_id: 'n6', node_key: 'livre', node_label: 'Livré', node_kind: 'won', node_position: 6, cards_count: 1, amount: 500, weighted_amount: 500 }),
		ligneL({ cards_count: 3, amount: 2000, weighted_amount: 400 }),
		ligneL({ node_id: 'm2', node_key: 'perdu', node_label: 'Perdu', node_kind: 'lost', node_position: 2, cards_count: 1, amount: 100, weighted_amount: 0 }),
	]
	const CATALOGUES: Record<string, readonly unknown[]> = {
		ws1: [
			{ id: 'n1', key: 'prospection', label: 'Prospection', kind: 'open', position: 1 },
			{ id: 'n2', key: 'relance', label: 'Relance', kind: 'open', position: 2 },
			{ id: 'n6', key: 'livre', label: 'Livré', kind: 'won', position: 6 },
		],
		ws2: [
			{ id: 'm1', key: 'prospection', label: 'Prospection', kind: 'open', position: 1 },
			{ id: 'm2', key: 'perdu', label: 'Perdu', kind: 'lost', position: 2 },
		],
	}
	const CHANNELS: Record<string, readonly unknown[]> = {
		ws1: CHANNELS_SEED,
		ws2: [{ id: 'chL', slug: 'tournages', name: 'Tournages', tracks: { id: 'trL', slug: 'productions', name: 'Productions', position: 1 } }],
	}

	/** La base filtre par espace comme `eq('workspace_id', …)` : le catalogue et les channels sont ceux de l'espace lu. */
	function client(lignes: readonly LigneEntonnoirLue[] = DES_DEUX) {
		const lecturesEspaces: [string, unknown][] = []
		const from = vi.fn((table: string) => {
			let espace = ''
			const requete: Record<string, unknown> = {
				select: () => requete,
				is: () => requete,
				order: () => requete,
				eq: (colonne: string, valeur: unknown) => {
					if (colonne === 'workspace_id') {
						espace = String(valeur)
						lecturesEspaces.push([table, valeur])
					}
					return requete
				},
				then: (resoudre: (valeur: unknown) => unknown) =>
					Promise.resolve({
						data: (table === 'channels' ? CHANNELS : CATALOGUES)[espace] ?? [],
						error: null,
						status: 200,
					}).then(resoudre),
			}
			return requete
		})
		const rpc = vi.fn(() => Promise.resolve({ data: lignes, error: null, status: 200 }))
		return { client: { rpc, from } as unknown as ClientCrm, lecturesEspaces }
	}

	function monter(espaces: readonly (typeof P2ENJOY)[], c: ClientCrm, adresse = '/pilotage') {
		return rendre(
			<FournisseurEspace valeur={{ idWorkspace: 'ws1', estAdmin: false, espaces }}>
				<Pilotage client={c} />
			</FournisseurEspace>,
			adresse,
		)
	}

	it('d’un seul espace : l’écran d’avant — ni bouton « Espace », ni section, la phrase de portée d’avant', async () => {
		monter([P2ENJOY], client([ligneP({})]).client)
		await screen.findByTestId('pilotage-grandeurs')
		expect(screen.queryByTestId('ouvrir-filtre-espaces')).toBeNull()
		expect(screen.queryByTestId('pilotage-espace')).toBeNull()
		expect(screen.getByTestId('pilotage-selecteur-portee')).toBeTruthy()
		expect(screen.getByTestId('pilotage-portee').textContent).toBe(fr['pilotage.scope'])
	})

	it('de deux espaces : le bouton « Espace » en tête, avant les grandeurs ; aucun sélecteur de portée', async () => {
		monter([P2ENJOY, LUMEN], client().client)
		const grandeurs = await screen.findByTestId('pilotage-grandeurs')
		const bouton = screen.getByTestId('ouvrir-filtre-espaces')
		expect(bouton.compareDocumentPosition(grandeurs) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
		expect(screen.queryByTestId('pilotage-selecteur-portee')).toBeNull()
		expect(screen.getByTestId('pilotage-portee').textContent).toBe(fr['pilotage.scope.spaces'])
	})

	it('la TÊTE porte sur tous les espaces affichés : prévisionnel par devise et taux sur les deux', async () => {
		monter([P2ENJOY, LUMEN], client().client)
		const devises = await screen.findAllByTestId('pilotage-previsionnel-devise')
		// Prévisionnel des ouvertes : 100 (« P2Enjoy SAS ») + 400 (« Studio Lumen »), en EUR ; les terminales en sont exclues.
		expect(devises.map((d) => d.getAttribute('data-devise'))).toEqual(['EUR'])
		expect(devises[0]?.textContent).toContain(montantAttendu(500))
		// Un « Livré » (1 gagnée) et un « Perdu » (1 perdue) : 1 sur 2 décidées.
		expect(screen.getByTestId('pilotage-taux').textContent).toContain('50')
		expect(screen.getByTestId('pilotage-taux-detail').textContent).toBe('1 gagnée sur 2 décidées')
	})

	it('une section par espace, dans l’ordre du menu, chacune avec SES lignes — deux « Prospection » homonymes', async () => {
		monter([P2ENJOY, LUMEN], client().client)
		const sections = await screen.findAllByTestId('pilotage-espace')
		expect(sections.map((s) => s.querySelector('h2')?.textContent)).toEqual(['P2Enjoy SAS', 'Studio Lumen'])
		const lignes = (s: HTMLElement) => within(s).getAllByTestId('pilotage-ligne').map((l) => l.getAttribute('data-noeud'))
		expect(lignes(sections[0] as HTMLElement)).toEqual(['prospection', 'livre'])
		expect(lignes(sections[1] as HTMLElement)).toEqual(['prospection', 'perdu'])
		expect(within(sections[1] as HTMLElement).getAllByTestId('pilotage-affaires')[0]?.textContent).toBe('3')
	})

	it('les étapes sans affaire sont nommées dans le catalogue de CHAQUE espace', async () => {
		monter([P2ENJOY, LUMEN], client().client)
		const sections = await screen.findAllByTestId('pilotage-espace')
		// « Relance » est au catalogue de « P2Enjoy SAS » sans affaire ; celui de « Studio Lumen » est entièrement peuplé.
		await waitFor(() => expect(within(sections[0] as HTMLElement).getByTestId('pilotage-noeuds-vides').textContent).toBe('Aucune affaire active à l’étape Relance.'))
		expect(within(sections[1] as HTMLElement).queryByTestId('pilotage-noeuds-vides')).toBeNull()
	})

	it('un espace sans ligne n’a pas de section', async () => {
		monter([P2ENJOY, LUMEN], client([ligneP({})]).client)
		const sections = await screen.findAllByTestId('pilotage-espace')
		expect(sections.map((s) => s.getAttribute('data-slug'))).toEqual(['p2enjoy'])
	})

	it('le filtre isole un espace : la tête et la section suivent, l’adresse porte `espaces=`, la portée s’offre', async () => {
		const { client: c, lecturesEspaces } = client()
		monter([P2ENJOY, LUMEN], c)
		await screen.findAllByTestId('pilotage-espace')
		await userEvent.click(screen.getByTestId('ouvrir-filtre-espaces'))
		await userEvent.click(within(screen.getByTestId('panneau-filtre-espaces')).getByRole('checkbox', { name: 'Studio Lumen' }))
		await waitFor(() => expect(screen.getAllByTestId('pilotage-espace')).toHaveLength(1))
		expect(screen.getByTestId('pilotage-espace').getAttribute('data-slug')).toBe('studio-lumen')
		// La tête ne porte plus que « Studio Lumen » : 400 de prévisionnel, aucune gagnée et une perdue.
		expect(screen.getByTestId('pilotage-previsionnel-devise').textContent).toContain(montantAttendu(400))
		expect(screen.getByTestId('pilotage-taux-detail').textContent).toBe('0 gagnée sur 1 décidées')
		// La portée s'offre, et ses tracks sont ceux de l'espace isolé.
		const selecteur = await screen.findByTestId('pilotage-selecteur-portee')
		await waitFor(() => expect(within(selecteur).getAllByRole('group').map((g) => g.getAttribute('label'))).toEqual(['Productions']))
		expect(lecturesEspaces).toContainEqual(['channels', 'ws2'])
	})

	it('choisir une portée GARDE le filtre « Espace » dans l’adresse', async () => {
		monter([P2ENJOY, LUMEN], client().client, '/pilotage?espaces=studio-lumen')
		const selecteur = await screen.findByTestId('pilotage-selecteur-portee')
		await waitFor(() => expect(within(selecteur).getAllByRole('group')).toHaveLength(1))
		await userEvent.selectOptions(selecteur, valeurOption({ type: 'track', track: 'productions' }))
		await waitFor(() => expect(screen.getByTestId('pilotage-portee').textContent ?? '').toContain('Productions'))
		expect(screen.getByTestId('ouvrir-filtre-espaces').textContent).toBe('Espace (1)')
		expect(screen.getByTestId('pilotage-espace').getAttribute('data-slug')).toBe('studio-lumen')
	})

	it('une portée de l’adresse ne s’applique pas sans espace isolé : l’espace entier, sans erreur', async () => {
		monter([P2ENJOY, LUMEN], client().client, '/pilotage?track=productions&channel=tournages')
		expect(await screen.findAllByTestId('pilotage-espace')).toHaveLength(2)
		expect(screen.getByTestId('pilotage-portee').textContent).toBe(fr['pilotage.scope.spaces'])
	})

	it('du pilotage lu, mais aucun dans l’espace choisi : le vide sous le filtre, « Afficher tous les espaces » le défait', async () => {
		monter([P2ENJOY, LUMEN], client([ligneP({})]).client, '/pilotage?espaces=studio-lumen')
		expect(await screen.findByTestId('vide-filtre-espaces')).toBeTruthy()
		expect(screen.getByTestId('ouvrir-filtre-espaces')).toBeTruthy()
		await userEvent.click(screen.getByTestId('afficher-tous-les-espaces'))
		expect(await screen.findAllByTestId('pilotage-espace')).toHaveLength(1)
		expect(document.activeElement).toBe(screen.getByTestId('ouvrir-filtre-espaces'))
	})

	it('aucune ligne lue du tout : le vide de l’écran, sans bouton « Espace »', async () => {
		monter([P2ENJOY, LUMEN], client([]).client)
		expect(await screen.findByText(fr['pilotage.empty.title'])).toBeTruthy()
		expect(screen.queryByTestId('ouvrir-filtre-espaces')).toBeNull()
	})
})

