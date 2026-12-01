// @verifies CRM-098 (docs/BACKLOG.md) — tranche T3 : le rapport mensuel, la série « Personnel » et les réglages du
//           coût du personnel, à l'écran
// @verifies docs/SPEC-temps.md §4 (« non valorisé », jamais zéro ; une devise par montant), §7.3 (rapport ; « Toute
//           l'équipe » réservé aux administrateurs), §7.4 (réglages ; refus pour un membre), §7.5 (portée écrite) ;
//           docs/DESIGN_SYSTEM.md §5.54
// @verifies CRM-111 (docs/BACKLOG.md) — tranche T4.2 : la pilule « partagée » et sa mention, dans le rapport et sous la
//           série du track ; docs/DESIGN_SYSTEM.md §5.54 (« La saisie partagée »), §5.60 ; docs/SPEC-temps.md §7.3, §7.5
// @verifies CRM-161 (docs/BACKLOG.md) — tranche T3.c : rien pour une personne d'un seul espace ; à partir de deux, la
//           colonne « Espace », la dernière ; le filtre « Espace » en mémoire, les totaux recomposés ; le vide sous le filtre
//           (docs/SPEC-espace-courant.md §16.8.3 ; docs/DESIGN_SYSTEM.md §5.115, §5.54)
// @verifies CRM-161 (docs/BACKLOG.md) — tranche T3.d : le choix de la personne offre les membres de TOUS les espaces que la
//           personne administre, dédoublonnés et par nom, puis « Toute l'équipe » (la limite de T3.c levée) ; rien d'offert
//           sans espace administré (docs/SPEC-espace-courant.md §16.9.2 ; docs/SPEC-temps.md §7.3)

import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { FournisseurEspace } from './ContexteEspace'
import { CelluleCout, RapportTemps, montantsEnMots } from './RapportTemps'
import { ReglagesCoutPersonnel } from './ReglagesCoutPersonnel'
import { BlocTempsCard, SeriePersonnelTrack } from './SeriePersonnel'
import type { ClientCrm } from '../lib/supabase'

afterEach(cleanup)

/** Client factice : `rpc` rend les lignes valorisées données ; `from` rend les noms ou les listes par table. */
function clientFactice(lignes: unknown[], tables: Record<string, unknown[]> = {}): ClientCrm {
	const chaine = (donnees: unknown[]) => {
		const c: Record<string, unknown> = {}
		for (const nom of ['eq', 'in', 'select', 'order', 'is']) c[nom] = () => c
		c.then = (ok: (r: unknown) => unknown) => Promise.resolve({ data: donnees, error: null, status: 200 }).then(ok)
		return c
	}
	return {
		rpc: () => Promise.resolve({ data: lignes, error: null, status: 200 }),
		from: (table: string) => chaine(tables[table] ?? []),
	} as unknown as ClientCrm
}

const NOMS = {
	tracks: [{ id: 't1', nom: 'Studio web' }],
	channels: [{ id: 'c1', nom: 'Refonte de site' }],
	cards: [],
	profiles: [{ id: 'p1', nom: 'Driss Lemoine' }],
}

describe('les montants', () => {
	it('une devise par montant, jamais additionnées entre elles', () => {
		expect(montantsEnMots({ minutes: 1, montants: { EUR: 1234.5, CHF: 10 }, minutesNonValorisees: 0 })).toEqual([
			'10,00 CHF',
			'1 234,50 EUR',
		])
	})
	it('une part sans version est dite « non valorisé », ou « dont … » à côté d’un montant — jamais « 0 »', () => {
		render(<CelluleCout cumul={{ minutes: 105, montants: {}, minutesNonValorisees: 105 }} />)
		expect(screen.getByTestId('temps-non-valorise').textContent).toBe('non valorisé')
		cleanup()
		render(<CelluleCout cumul={{ minutes: 165, montants: { EUR: 120 }, minutesNonValorisees: 60 }} />)
		expect(screen.getByTestId('temps-non-valorise').textContent).toBe('dont 1 h non valorisé')
	})
})

describe('le rapport mensuel', () => {
	const lignes = [
		{ profile_id: 'p1', track_id: 't1', channel_id: null, card_id: null, minutes: 60, amount: 68.57, currency: 'EUR' },
		{ profile_id: 'p1', track_id: 't1', channel_id: 'c1', card_id: null, minutes: 105, amount: 120, currency: 'EUR' },
	]
	it('un membre : ses cibles, nommées, et le total ; aucun choix de personne', async () => {
		render(
			<MemoryRouter initialEntries={['/temps?onglet=rapport&mois=2027-03']}>
				<RapportTemps client={clientFactice(lignes, NOMS)} idWorkspace="w" idUtilisateur="p1" estAdmin={false} aujourdhui="2026-10-11" />
			</MemoryRouter>,
		)
		const rangees = await screen.findAllByTestId('temps-rapport-ligne')
		expect(rangees.map((r) => within(r).getByRole('rowheader').textContent)).toEqual(['Studio web', 'Refonte de site'])
		expect(screen.getByTestId('temps-rapport-total').textContent).toBe('2 h 45')
		expect(screen.queryByTestId('temps-rapport-personne')).toBeNull()
		// INC-333 : le mois est le titre du rapport, choisi par la navigation, jamais par un champ.
		expect(screen.getByRole('heading', { level: 2 }).textContent).toBe('Mars 2027')
		expect(document.querySelector('input[type="month"]')).toBeNull()
	})
	it('un mois sans temps le dit, en nommant le mois', async () => {
		render(
			<MemoryRouter initialEntries={['/temps?onglet=rapport&mois=2027-03']}>
				<RapportTemps client={clientFactice([])} idWorkspace="w" idUtilisateur="p1" estAdmin={false} aujourdhui="2026-10-11" />
			</MemoryRouter>,
		)
		expect(await screen.findByText('Aucun temps saisi en mars 2027')).toBeTruthy()
	})
})

describe('une saisie partagée entre plusieurs channels (CRM-111 T4.2)', () => {
	const PARTAGE = 'Saisie partagée : cette affaire est rattachée à plusieurs channels ; son temps paraît sous chacun et ne compte qu’une fois dans le total'
	const NOMS_PARTAGE = {
		tracks: [{ id: 't1', nom: 'Studio web' }, { id: 't2', nom: 'Conseil & IA' }],
		channels: [{ id: 'c1', nom: 'Refonte de site' }, { id: 'c2', nom: 'Grands comptes' }, { id: 'c3', nom: 'Maintenance' }],
		cards: [{ id: 'a1', nom: 'Refonte du portail' }, { id: 'a2', nom: 'Audit' }],
		profiles: [{ id: 'p1', nom: 'Driss Lemoine' }],
	}
	const saisie = (track: string, channel: string, card: string, shared: boolean) => ({
		profile_id: 'p1', track_id: track, channel_id: channel, card_id: card, minutes: 105, amount: 120, currency: 'EUR', shared,
	})

	it('la ligne de l’affaire porte « partagée » sous chaque channel, le total la compte une fois, et la mention le dit', async () => {
		render(
			<MemoryRouter initialEntries={['/temps?onglet=rapport&mois=2027-03']}>
				<RapportTemps
					client={clientFactice([saisie('t1', 'c1', 'a1', true), saisie('t2', 'c2', 'a1', true), saisie('t1', 'c1', 'a2', false)], NOMS_PARTAGE)}
					idWorkspace="w"
					idUtilisateur="p1"
					estAdmin={false}
					aujourdhui="2026-10-11"
				/>
			</MemoryRouter>,
		)
		const rangees = await screen.findAllByTestId('temps-rapport-ligne')
		const partagees = rangees.filter((r) => within(r).queryByTestId('temps-partagee') !== null)
		expect(partagees).toHaveLength(2)
		expect(screen.getAllByRole('img', { name: PARTAGE })).toHaveLength(2)
		// Deux lignes de même nom : le chemin de chacune dit de quel channel elle relève.
		expect(screen.getAllByTestId('temps-partagee-chemin').map((c) => c.textContent)).toEqual([
			'Conseil & IA › Grands comptes',
			'Studio web › Refonte de site',
		])
		const audit = rangees.find((r) => within(r).getByRole('rowheader').textContent === 'Audit')
		expect(audit && within(audit).queryByTestId('temps-partagee'), 'une affaire non partagée ne porte rien').toBeNull()
		// Deux saisies de 1 h 45 : la partagée une fois, l'autre une fois.
		expect(screen.getByTestId('temps-rapport-total').textContent).toBe('3 h 30')
		expect(screen.getByTestId('temps-partagee-mention').textContent).toBe(
			'Une saisie sur une affaire rattachée à plusieurs channels paraît sous chacun ; le total ne la compte qu’une fois.',
		)
	})

	it('sans saisie partagée, ni pilule ni mention', async () => {
		render(
			<MemoryRouter initialEntries={['/temps?onglet=rapport&mois=2027-03']}>
				<RapportTemps client={clientFactice([saisie('t1', 'c1', 'a2', false)], NOMS_PARTAGE)} idWorkspace="w" idUtilisateur="p1" estAdmin={false} aujourdhui="2026-10-11" />
			</MemoryRouter>,
		)
		await screen.findAllByTestId('temps-rapport-ligne')
		expect(screen.queryByTestId('temps-partagee')).toBeNull()
		expect(screen.queryByTestId('temps-partagee-mention')).toBeNull()
	})

	it('la série du track : la mention quand la saisie paraît sous deux de SES channels, rien quand l’autre est ailleurs', async () => {
		const deuxChannels = [saisie('t1', 'c1', 'a1', true), saisie('t1', 'c3', 'a1', true)]
		render(
			<MemoryRouter initialEntries={['/tracks/studio-web/couts?mois=2027-03']}>
				<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: true }}>
					<SeriePersonnelTrack client={clientFactice(deuxChannels, NOMS_PARTAGE)} idTrack="t1" aujourdhui="2026-10-11" />
				</FournisseurEspace>
			</MemoryRouter>,
		)
		expect((await screen.findByTestId('personnel-total')).textContent).toBe('1 h 45')
		expect(screen.getByTestId('temps-partagee-mention')).toBeTruthy()
		cleanup()
		render(
			<MemoryRouter initialEntries={['/tracks/studio-web/couts?mois=2027-03']}>
				<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: true }}>
					<SeriePersonnelTrack client={clientFactice([saisie('t1', 'c1', 'a1', true)], NOMS_PARTAGE)} idTrack="t1" aujourdhui="2026-10-11" />
				</FournisseurEspace>
			</MemoryRouter>,
		)
		expect((await screen.findByTestId('personnel-total')).textContent).toBe('1 h 45')
		expect(screen.queryByTestId('temps-partagee-mention'), 'le total du track ne diverge pas : rien n’est dit').toBeNull()
	})
})

describe('la série « Personnel » de l’affaire', () => {
	it('écrit sa portée : « Votre temps » pour un membre, « Le temps de toute l’équipe » pour un administrateur', async () => {
		const ligne = [{ profile_id: 'p1', track_id: 't1', channel_id: 'c1', card_id: 'a1', minutes: 210, amount: 240, currency: 'EUR' }]
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: false }}>
				<BlocTempsCard client={clientFactice(ligne)} idCard="a1" />
			</FournisseurEspace>,
		)
		expect((await screen.findByTestId('temps-card-duree')).textContent).toBe('3 h 30')
		expect(screen.getByTestId('personnel-portee').textContent).toBe('Votre temps')
		cleanup()
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: true }}>
				<BlocTempsCard client={clientFactice(ligne)} idCard="a1" />
			</FournisseurEspace>,
		)
		expect((await screen.findByTestId('personnel-portee')).textContent).toBe('Le temps de toute l’équipe')
	})
})

describe('les réglages du coût du personnel', () => {
	it('sont refusés quand la base refuse l’administration de l’espace, qui renvoie au rapport', () => {
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: false, capacites: { administration: 'refusee', edition: 'permise' } }}>
				<ReglagesCoutPersonnel client={clientFactice([])} aujourdhui="2026-10-11" />
			</FournisseurEspace>,
		)
		expect(screen.getByRole('heading', { name: 'Réservé aux administrateurs' })).toBeTruthy()
		expect(screen.queryByTestId('cout-personnel')).toBeNull()
	})
	it('lisent la capacité, pas le rôle : un rôle lu « admin » ne rouvre pas un refus de la base (CRM-093)', () => {
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: true, capacites: { administration: 'refusee', edition: 'permise' } }}>
				<ReglagesCoutPersonnel client={clientFactice([])} aujourdhui="2026-10-11" />
			</FournisseurEspace>,
		)
		expect(screen.getByRole('heading', { name: 'Réservé aux administrateurs' })).toBeTruthy()
	})
	it('ne disent aucun refus pendant la lecture de la capacité, ni sur une capacité inconnue (CRM-093 §4)', async () => {
		const client = clientFactice([], {
			workspace_members: [{ user_id: 'p1', profiles: { id: 'p1', full_name: 'Driss Lemoine' } }],
			time_entries: [],
			staff_costs: [],
		})
		const requetes = vi.spyOn(client, 'from')
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: false, capacites: { administration: 'en-lecture', edition: 'en-lecture' } }}>
				<ReglagesCoutPersonnel client={client} aujourdhui="2026-10-11" />
			</FournisseurEspace>,
		)
		expect(screen.queryByRole('heading', { name: 'Réservé aux administrateurs' })).toBeNull()
		expect(screen.queryByTestId('cout-personne')).toBeNull()
		expect(requetes, 'rien n’est lu tant que la capacité ne l’est pas').not.toHaveBeenCalled()
		cleanup()
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: false }}>
				<ReglagesCoutPersonnel client={client} aujourdhui="2026-10-11" />
			</FournisseurEspace>,
		)
		expect((await screen.findByTestId('cout-personne')).textContent).toContain('Driss Lemoine')
	})
	it('montrent à un administrateur le coût en vigueur et la prochaine version de chacun', async () => {
		render(
			<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: true }}>
				<ReglagesCoutPersonnel
					client={clientFactice([], {
						workspace_members: [{ user_id: 'p1', profiles: { id: 'p1', full_name: 'Driss Lemoine' } }],
						time_entries: [],
						staff_costs: [
							{ id: 'v2', profile_id: 'p1', effective_on: '2027-01-01', day_quarter_cost: 135, currency: 'EUR' },
							{ id: 'v1', profile_id: 'p1', effective_on: '2026-01-01', day_quarter_cost: 120, currency: 'EUR' },
						],
					})}
					aujourdhui="2026-10-11"
				/>
			</FournisseurEspace>,
		)
		expect((await screen.findByTestId('cout-en-vigueur')).textContent).toBe('120,00 EUR par quart')
		expect(screen.getByTestId('cout-prochain').textContent).toBe('135,00 EUR par quart à partir du 1 janvier 2027')
	})
})

describe('le rapport de tous les espaces (`CRM-161` T3.c, docs/DESIGN_SYSTEM.md §5.115)', () => {
	const P2ENJOY = { id: 'w', name: 'P2Enjoy', slug: 'p2enjoy' }
	const LUMEN = { id: 'w2', name: 'Studio Lumen', slug: 'studio-lumen' }
	const lignes = [
		{ profile_id: 'p1', track_id: 't1', channel_id: null, card_id: null, minutes: 60, amount: 68.57, currency: 'EUR', shared: false, workspace_id: 'w' },
		{ profile_id: 'p1', track_id: 't2', channel_id: null, card_id: null, minutes: 90, amount: null, currency: null, shared: false, workspace_id: 'w2' },
	]
	const noms = { ...NOMS, tracks: [{ id: 't1', nom: 'Studio web' }, { id: 't2', nom: 'Productions' }] }
	function monter(espaces: readonly (typeof P2ENJOY)[], donnees: unknown[] = lignes, adresse = '/temps?onglet=rapport&mois=2027-03') {
		render(
			<MemoryRouter initialEntries={[adresse]}>
				<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: false, espaces }}>
					<RapportTemps client={clientFactice(donnees, noms)} idWorkspace="w" idUtilisateur="p1" estAdmin={false} aujourdhui="2026-10-11" />
				</FournisseurEspace>
			</MemoryRouter>,
		)
	}

	it('d’un seul espace : ni colonne « Espace », ni bouton', async () => {
		monter([P2ENJOY], [lignes[0]])
		await screen.findAllByTestId('temps-rapport-ligne')
		expect(screen.getAllByRole('columnheader')).toHaveLength(3)
		expect(screen.queryByTestId('temps-rapport-espace')).toBeNull()
		expect(screen.queryByTestId('ouvrir-filtre-espaces')).toBeNull()
	})

	it('de deux espaces : la colonne « Espace », la dernière, nomme l’espace de chaque ligne', async () => {
		monter([P2ENJOY, LUMEN])
		const rangees = await screen.findAllByTestId('temps-rapport-ligne')
		const entetes = screen.getAllByRole('columnheader').map((c) => c.textContent)
		expect(entetes).toHaveLength(4)
		expect(entetes[3]).toBe('Espace')
		expect(rangees.map((r) => [within(r).getByRole('rowheader').textContent, within(r).getByTestId('temps-rapport-espace').textContent])).toEqual([
			['Productions', 'Studio Lumen'],
			['Studio web', 'P2Enjoy'],
		])
		expect(screen.getByTestId('temps-rapport-total').textContent).toBe('2 h 30')
	})

	it('le filtre « Espace » garde, en mémoire, les lignes des espaces choisis, et le total les siennes', async () => {
		monter([P2ENJOY, LUMEN])
		await screen.findAllByTestId('temps-rapport-ligne')
		await userEvent.click(screen.getByTestId('ouvrir-filtre-espaces'))
		await userEvent.click(within(screen.getByTestId('panneau-filtre-espaces')).getByRole('checkbox', { name: 'P2Enjoy' }))
		await waitFor(() => expect(screen.getAllByTestId('temps-rapport-ligne')).toHaveLength(1))
		expect(within(screen.getByTestId('temps-rapport-ligne')).getByRole('rowheader').textContent).toBe('Studio web')
		expect(screen.getByTestId('temps-rapport-total').textContent).toBe('1 h')
		expect(screen.getByTestId('ouvrir-filtre-espaces').textContent).toBe('Espace (1)')
	})

	it('du temps hors des espaces choisis : le vide sous le filtre, pas celui du mois ; « Afficher tous les espaces » le défait', async () => {
		monter([P2ENJOY, LUMEN], [lignes[0]], '/temps?onglet=rapport&mois=2027-03&espaces=studio-lumen')
		expect(await screen.findByTestId('vide-filtre-espaces')).toBeTruthy()
		await userEvent.click(screen.getByTestId('afficher-tous-les-espaces'))
		expect(await screen.findAllByTestId('temps-rapport-ligne')).toHaveLength(1)
		expect(document.activeElement).toBe(screen.getByTestId('ouvrir-filtre-espaces'))
	})
})

describe('le choix de la personne du rapport, à plusieurs espaces (`CRM-161` T3.d, §16.9.2)', () => {
	const P2ENJOY = { id: 'w', name: 'P2Enjoy', slug: 'p2enjoy' }
	const LUMEN = { id: 'w2', name: 'Studio Lumen', slug: 'studio-lumen' }
	const MEMBRES: Record<string, unknown[]> = {
		w: [
			{ user_id: 'p1', workspace_id: 'w', profiles: { id: 'p1', full_name: 'Camille Aubert' } },
			{ user_id: 'p2', workspace_id: 'w', profiles: { id: 'p2', full_name: 'Driss Lemoine' } },
		],
		w2: [
			{ user_id: 'p1', workspace_id: 'w2', profiles: { id: 'p1', full_name: 'Camille Aubert' } },
			{ user_id: 'p2', workspace_id: 'w2', profiles: { id: 'p2', full_name: 'Driss Lemoine' } },
			{ user_id: 'p3', workspace_id: 'w2', profiles: { id: 'p3', full_name: 'Inès Arlo' } },
		],
	}
	function monter(roles: Record<string, string>) {
		const client = {
			rpc: (nom: string, args: { ws?: string }) =>
				Promise.resolve({ data: nom === 'my_workspace_role' ? (roles[args.ws ?? ''] ?? null) : [], error: null, status: 200 }),
			from: () => {
				let espace = ''
				const c: Record<string, unknown> = {
					select: () => c,
					in: () => c,
					eq: (_col: string, valeur: string) => {
						espace = valeur
						return c
					},
					then: (ok: (r: unknown) => unknown) => Promise.resolve({ data: MEMBRES[espace] ?? [], error: null, status: 200 }).then(ok),
				}
				return c
			},
		} as unknown as ClientCrm
		render(
			<MemoryRouter initialEntries={['/temps?onglet=rapport&mois=2027-03']}>
				<FournisseurEspace valeur={{ idWorkspace: 'w', estAdmin: roles['w'] === 'admin', espaces: [P2ENJOY, LUMEN] }}>
					<RapportTemps client={client} idWorkspace="w" idUtilisateur="p1" estAdmin={roles['w'] === 'admin'} aujourdhui="2026-10-11" />
				</FournisseurEspace>
			</MemoryRouter>,
		)
	}

	it('les membres des deux espaces administrés, sans doublon ni soi-même, puis « Toute l’équipe »', async () => {
		monter({ w: 'admin', w2: 'admin' })
		const select = await screen.findByTestId('temps-rapport-personne')
		await waitFor(() => expect(within(select).getAllByRole('option').length).toBe(4))
		expect(within(select).getAllByRole('option').map((o) => o.textContent)).toEqual(['Moi-même', 'Driss Lemoine', 'Inès Arlo', 'Toute l’équipe'])
	})

	it('administratrice d’un seul des deux espaces : seuls les membres de celui-là', async () => {
		monter({ w: 'viewer', w2: 'admin' })
		const select = await screen.findByTestId('temps-rapport-personne')
		await waitFor(() => expect(within(select).getAllByRole('option').length).toBe(4))
		expect(within(select).getAllByRole('option').map((o) => o.textContent)).toContain('Inès Arlo')
	})

	it('aucun espace administré : aucun choix de personne', async () => {
		monter({ w: 'business_developer', w2: 'viewer' })
		await screen.findByTestId('temps-rapport')
		await new Promise((ok) => setTimeout(ok, 30))
		expect(screen.queryByTestId('temps-rapport-personne')).toBeNull()
	})
})

