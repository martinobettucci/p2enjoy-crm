// @verifies CRM-161 (docs/BACKLOG.md) — tranche T2.a : le refus `identifiant_reserve` dit en clair (docs/SPEC-espace-courant.md §15.1)
// @verifies CRM-101 (docs/BACKLOG.md) — tranche T3 : l'écran de la plateforme
// @verifies docs/SPEC-plateforme.md §7.1 (accès : refus sans le drapeau, aucune lecture métier), §7.2 à §7.5 ;
//           docs/DESIGN_SYSTEM.md §5.56 (onglets-liens, tableaux, formulaires et confirmations dans le flux, suppression
//           confirmée par l'identifiant court, refus traduits, « Amorçage », attente en suspens), §5.27, §5.41, §5.50
// @verifies CLAUDE.md §10 — l'écran ne décide aucun droit : il envoie et traduit le refus de la base
// @verifies CRM-101 T6 — docs/SPEC-plateforme.md §6.5, §7.2 ; docs/DESIGN_SYSTEM.md §5.56 (onglet « Utilisateurs » :
//           recherche par nom émise au repos, liste précédente gardée, espaces en liens vers leur fiche, « Aucun
//           espace », « Jamais connecté », troncature écrite, vide nommé avec le terme, erreur avec reprise)
// @verifies CRM-103 T2 — docs/SPEC-mcp.md §8.1 et docs/DESIGN_SYSTEM.md §5.56 (onglet « Connecteur MCP » : comptes, compte
//           sans profil, recherche d'un utilisateur jamais venu, journal des appels en mots et filtré ; fiche : espace dans
//           l'adresse, « pas membre », matrice à enregistrement unique, sélecteur verrouillé tant qu'une saisie n'est pas
//           enregistrée, « Toute la famille », superadministrateur qui franchit la matrice, compte sans profil sans
//           matrice, introuvable) ; le lien « Droits du connecteur » de l'onglet « Utilisateurs »
// @verifies CRM-123 (docs/BACKLOG.md) — tranche T3 : docs/SPEC-cards.md §3.6 points 5, 7, 8 et 9 ; docs/DESIGN_SYSTEM.md
//           §5.56 (adresses des affaires : préfixe et exemple, « Modifier » qui envoie le préfixe, refus traduit, décompte,
//           régénération confirmée dans le flux qui nomme ses conséquences, `Échap`, succès annoncé et focus au titre)

import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter, Route, Routes, useLocation } from 'react-router'
import { afterEach, describe, expect, it } from 'vitest'
import type { ClientCrm } from '../lib/supabase'
import { Plateforme, type VuePlateforme } from './Plateforme'

afterEach(cleanup)

type Reponse = { readonly data: unknown; readonly error: { readonly message: string } | null; readonly status: number }
type Gestionnaire = (args: Record<string, unknown>) => Reponse
const ok = (data: unknown): Reponse => ({ data, error: null, status: 200 })
const refus = (message: string, status = 400): Reponse => ({ data: null, error: { message }, status })

function client(gestionnaires: Readonly<Record<string, Gestionnaire>>, appels: string[] = []): ClientCrm {
	return {
		rpc: (nom: string, args: Record<string, unknown>) => {
			appels.push(nom)
			const gestionnaire = gestionnaires[nom]
			return Promise.resolve(gestionnaire === undefined ? refus('non_simule', 500) : gestionnaire(args))
		},
	} as unknown as ClientCrm
}

const ESPACE_ATELIER = { id: 'w-2', name: 'Atelier', slug: 'atelier', inbound_domain: null, members: 1, administrators: 1, invitations: 0 }
const ESPACE_VIDE = { id: 'w-3', name: 'Neuf', slug: 'neuf', inbound_domain: 'crm.neuf.test', members: 0, administrators: 0, invitations: 1 }
const DRISS = { user_id: 'u-12', name: 'Driss Lemoine', role: 'admin', superadmin: false, created_at: '2026-10-20T09:00:00Z' }

function Lieu() {
	const location = useLocation()
	return <output data-testid="lieu">{`${location.pathname}|${JSON.stringify(location.state ?? null)}`}</output>
}

function rendre(vue: VuePlateforme, adresse: string, c: ClientCrm) {
	const chemin = vue === 'espace' ? '/plateforme/espaces/:slug' : vue === 'mcp-compte' ? '/plateforme/mcp/:sub' : adresse.split('?')[0] ?? adresse
	return render(
		<MemoryRouter initialEntries={[adresse]}>
			<Routes>
				<Route path={chemin} element={<Plateforme vue={vue} client={c} />} />
				<Route path="*" element={<Lieu />} />
			</Routes>
			<Lieu />
		</MemoryRouter>,
	)
}

const SUPERADMIN = { is_superadmin: () => ok(true) }

describe('accès (§7.1)', () => {
	it('rend le refus sans le drapeau, et n’émet AUCUNE lecture de la plateforme', async () => {
		const appels: string[] = []
		rendre('espaces', '/plateforme/espaces', client({ is_superadmin: () => ok(false) }, appels))
		expect(await screen.findByTestId('etat-refus')).toBeTruthy()
		expect(appels).toEqual(['is_superadmin'])
	})

	it('marque l’onglet « Espaces » sur la fiche d’un espace, par `aria-current`', async () => {
		rendre(
			'espace',
			'/plateforme/espaces/atelier',
			client({ ...SUPERADMIN, platform_list_workspaces: () => ok([ESPACE_ATELIER]), platform_list_members: () => ok([DRISS]), platform_list_invitations: () => ok([]) }),
		)
		const nav = await screen.findByRole('navigation', { name: 'Sections de la plateforme' })
		expect(within(nav).getByRole('link', { name: 'Espaces' }).getAttribute('aria-current')).toBe('page')
		expect(within(nav).getByRole('link', { name: 'Journal' }).getAttribute('aria-current')).toBeNull()
	})
})

describe('espaces (§5.56)', () => {
	it('liste les espaces et nomme celui qui n’a aucun administrateur, par un mot', async () => {
		rendre('espaces', '/plateforme/espaces', client({ ...SUPERADMIN, platform_list_workspaces: () => ok([ESPACE_ATELIER, ESPACE_VIDE]) }))
		const lignes = await screen.findAllByTestId('ligne-espace')
		expect(lignes).toHaveLength(2)
		expect(within(lignes[1] as HTMLElement).getByText('Aucun administrateur')).toBeTruthy()
		expect(within(lignes[0] as HTMLElement).queryByText('Aucun administrateur')).toBeNull()
	})

	it('l’état vide porte le geste de création', async () => {
		rendre('espaces', '/plateforme/espaces', client({ ...SUPERADMIN, platform_list_workspaces: () => ok([]) }))
		const vide = await screen.findByTestId('etat-vide')
		expect(within(vide).getByRole('button', { name: 'Nouvel espace' })).toBeTruthy()
	})

	it('« Créer » reste éteint tant qu’un champ requis est blanc ; un refus est traduit et la saisie conservée', async () => {
		const utilisateur = userEvent.setup()
		rendre(
			'espaces',
			'/plateforme/espaces',
			client({ ...SUPERADMIN, platform_list_workspaces: () => ok([ESPACE_ATELIER]), platform_create_workspace: () => refus('identifiant_pris', 409) }),
		)
		await utilisateur.click(await screen.findByRole('button', { name: 'Nouvel espace' }))
		const creer = screen.getByRole('button', { name: 'Créer' })
		expect((creer as HTMLButtonElement).disabled).toBe(true)
		expect(document.activeElement?.id).toBe('espace-nom')
		await utilisateur.type(screen.getByLabelText('Nom'), 'Atelier bis')
		await utilisateur.type(screen.getByLabelText('Identifiant court'), 'atelier')
		await utilisateur.click(screen.getByRole('button', { name: 'Créer' }))
		expect((await screen.findByTestId('refus-espace')).textContent).toContain('déjà employé')
		expect((screen.getByLabelText('Identifiant court') as HTMLInputElement).value).toBe('atelier')
	})

	it('CRM-161 T2.a (§15.1) : un identifiant réservé par l’application est dit en clair, la saisie conservée', async () => {
		const utilisateur = userEvent.setup()
		rendre(
			'espaces',
			'/plateforme/espaces',
			client({ ...SUPERADMIN, platform_list_workspaces: () => ok([ESPACE_ATELIER]), platform_create_workspace: () => refus('identifiant_reserve', 400) }),
		)
		await utilisateur.click(await screen.findByRole('button', { name: 'Nouvel espace' }))
		await utilisateur.type(screen.getByLabelText('Nom'), 'Atelier bis')
		await utilisateur.type(screen.getByLabelText('Identifiant court'), 'contacts')
		await utilisateur.click(screen.getByRole('button', { name: 'Créer' }))
		expect((await screen.findByTestId('refus-espace')).textContent).toContain('réservé par l’application')
		expect((screen.getByLabelText('Identifiant court') as HTMLInputElement).value).toBe('contacts')
	})

	it('un succès ouvre la fiche du nouvel espace', async () => {
		const utilisateur = userEvent.setup()
		rendre(
			'espaces',
			'/plateforme/espaces',
			client({ ...SUPERADMIN, platform_list_workspaces: () => ok([ESPACE_ATELIER]), platform_create_workspace: () => ok('w-9') }),
		)
		await utilisateur.click(await screen.findByRole('button', { name: 'Nouvel espace' }))
		await utilisateur.type(screen.getByLabelText('Nom'), 'Studio')
		await utilisateur.type(screen.getByLabelText('Identifiant court'), 'studio')
		await utilisateur.click(screen.getByRole('button', { name: 'Créer' }))
		await waitFor(() => expect(screen.getAllByTestId('lieu')[0]?.textContent).toContain('/plateforme/espaces/studio'))
	})
})

describe('fiche d’un espace (§5.56)', () => {
	const fiche = (extra: Readonly<Record<string, Gestionnaire>> = {}, membres = [DRISS], attentes: unknown[] = [], espace = ESPACE_ATELIER) =>
		client({
			...SUPERADMIN,
			platform_list_workspaces: () => ok([espace]),
			platform_list_members: () => ok(membres),
			platform_list_invitations: () => ok(attentes),
			...extra,
		})

	it('écrit le rôle au choix et lit le refus du dernier administrateur SOUS le tableau', async () => {
		const utilisateur = userEvent.setup()
		rendre('espace', '/plateforme/espaces/atelier', fiche({ platform_set_member: () => refus('last_workspace_admin') }))
		await utilisateur.selectOptions(await screen.findByLabelText('Rôle de Driss Lemoine'), 'viewer')
		expect((await screen.findByTestId('message-membres')).textContent).toContain('au moins un administrateur')
		await waitFor(() => expect((screen.getByLabelText('Rôle de Driss Lemoine') as HTMLSelectElement).value).toBe('admin'))
	})

	it('retirer un membre ouvre une confirmation sur une ligne à elle ; `Échap` la referme et rend le focus', async () => {
		const utilisateur = userEvent.setup()
		rendre('espace', '/plateforme/espaces/atelier', fiche())
		const commande = await screen.findByRole('button', { name: 'Retirer Driss Lemoine de l’espace' })
		await utilisateur.click(commande)
		expect(screen.getByText(/Retirer Driss Lemoine de l’espace/u, { selector: 'p' })).toBeTruthy()
		expect((commande as HTMLButtonElement).disabled).toBe(true)
		await utilisateur.keyboard('{Escape}')
		expect(screen.queryByText(/Ses droits fins/u)).toBeNull()
		expect(document.activeElement).toBe(commande)
	})

	it('dit qu’une attente est en suspens dans un espace sans administrateur, et la retire sans confirmation', async () => {
		const utilisateur = userEvent.setup()
		const appels: string[] = []
		const c = client(
			{
				...SUPERADMIN,
				platform_list_workspaces: () => ok([ESPACE_VIDE]),
				platform_list_members: () => ok([]),
				platform_list_invitations: () => ok([{ email: 'lea@exemple.test', role: 'viewer', invited_by_name: null, created_at: '2026-10-20T09:00:00Z' }]),
				platform_remove_invitation: () => ok(null),
			},
			appels,
		)
		rendre('espace', '/plateforme/espaces/neuf', c)
		expect(await screen.findByRole('img', { name: /En suspens/u })).toBeTruthy()
		expect(screen.getByTestId('bandeau-sans-admin')).toBeTruthy()
		expect(screen.getByText('Auteur inconnu')).toBeTruthy()
		await utilisateur.click(screen.getByRole('button', { name: 'Retirer l’attente de lea@exemple.test' }))
		await waitFor(() => expect(appels).toContain('platform_remove_invitation'))
		expect((await screen.findByTestId('message-attentes')).textContent).toContain('retirée')
	})

	it('la suppression reste éteinte jusqu’à la saisie exacte de l’identifiant, puis quitte la fiche pour la liste', async () => {
		const utilisateur = userEvent.setup()
		rendre('espace', '/plateforme/espaces/atelier', fiche({ platform_delete_workspace: () => ok(null) }))
		await utilisateur.click(await screen.findByTestId('supprimer-espace'))
		const confirmer = screen.getByRole('button', { name: 'Supprimer définitivement' })
		expect((confirmer as HTMLButtonElement).disabled).toBe(true)
		await utilisateur.type(screen.getByLabelText(/Saisissez/u), 'Atelier')
		expect((confirmer as HTMLButtonElement).disabled).toBe(true)
		await utilisateur.clear(screen.getByLabelText(/Saisissez/u))
		await utilisateur.type(screen.getByLabelText(/Saisissez/u), 'atelier')
		expect((confirmer as HTMLButtonElement).disabled).toBe(false)
		await utilisateur.click(confirmer)
		await waitFor(() => expect(screen.getAllByTestId('lieu')[0]?.textContent).toBe('/plateforme/espaces|{"espaceSupprime":"Atelier"}'))
	})

	it('un espace inconnu rend « Espace introuvable » et son lien de retour', async () => {
		rendre('espace', '/plateforme/espaces/inconnu', fiche())
		expect(await screen.findByText('Espace introuvable')).toBeTruthy()
		expect(screen.getByRole('link', { name: 'Revenir aux espaces' })).toBeTruthy()
	})
})

describe('adresses des affaires (§5.56, CRM-123)', () => {
	const ESPACE_APP = { ...ESPACE_ATELIER, inbound_domain: 'p2enjoy.fr', card_address_prefix: 'app-', card_addresses_to_regenerate: 12 }
	const fiche = (extra: Readonly<Record<string, Gestionnaire>> = {}, espace: Record<string, unknown> = ESPACE_APP, appels: string[] = []) =>
		client({ ...SUPERADMIN, platform_list_workspaces: () => ok([espace]), platform_list_members: () => ok([DRISS]), platform_list_invitations: () => ok([]), ...extra }, appels)

	it('montre le préfixe, la forme d’une adresse et le décompte des affaires hors préfixe', async () => {
		rendre('espace', '/plateforme/espaces/atelier', fiche())
		const section = await screen.findByTestId('adresses-affaires')
		expect(within(section).getByTestId('prefixe-adresses').textContent).toBe('app-')
		expect(within(section).getByText('app-xxxxxxxx@p2enjoy.fr')).toBeTruthy()
		expect(within(section).getByTestId('adresses-a-regenerer').textContent).toContain('12 affaires ont une adresse hors du préfixe')
		expect(within(section).getByRole('button', { name: 'Régénérer les adresses' })).toBeTruthy()
	})

	it('à jour, la section le dit et n’offre aucune régénération', async () => {
		rendre('espace', '/plateforme/espaces/atelier', fiche({}, { ...ESPACE_APP, card_addresses_to_regenerate: 0 }))
		const section = await screen.findByTestId('adresses-affaires')
		expect(within(section).getByTestId('adresses-a-jour').textContent).toContain('Toutes les affaires')
		expect(within(section).queryByRole('button', { name: 'Régénérer les adresses' })).toBeNull()
	})

	it('« Modifier » envoie le préfixe saisi, montre l’exemple pendant la frappe, et traduit le refus en gardant la saisie', async () => {
		const utilisateur = userEvent.setup()
		const recus: Record<string, unknown>[] = []
		rendre(
			'espace',
			'/plateforme/espaces/atelier',
			fiche({ platform_update_workspace: (args) => (recus.push(args), refus('invalid_card_address_prefix')) }),
		)
		await utilisateur.click(await screen.findByRole('button', { name: /^Modifier l’espace/ }))
		const champ = screen.getByLabelText('Préfixe des adresses d’affaire') as HTMLInputElement
		expect(champ.value).toBe('app-')
		await utilisateur.clear(champ)
		await utilisateur.type(champ, 'CRM*')
		expect(screen.getByTestId('exemple-adresse').textContent).toBe('Exemple : crm*xxxxxxxx@p2enjoy.fr')
		await utilisateur.click(screen.getByRole('button', { name: 'Enregistrer' }))
		expect((await screen.findByRole('alert')).textContent).toContain('minuscules')
		expect(recus[0]?.['p_card_address_prefix']).toBe('CRM*')
		expect(champ.value).toBe('CRM*')
	})

	it('la régénération se confirme dans le flux, dit ses conséquences, et `Échap` rend le focus à la commande', async () => {
		const utilisateur = userEvent.setup()
		const appels: string[] = []
		rendre('espace', '/plateforme/espaces/atelier', fiche({}, ESPACE_APP, appels))
		const commande = await screen.findByRole('button', { name: 'Régénérer les adresses' })
		await utilisateur.click(commande)
		const confirmation = screen.getByTestId('confirmation-regeneration')
		expect(within(confirmation).getByText('Régénérer les adresses de 12 affaires ?')).toBeTruthy()
		expect(confirmation.textContent).toContain('ne sera plus classé')
		expect(confirmation.textContent).toContain('gardez l’ancien alias')
		expect((commande as HTMLButtonElement).disabled).toBe(true)
		await utilisateur.keyboard('{Escape}')
		expect(screen.queryByTestId('confirmation-regeneration')).toBeNull()
		await waitFor(() => expect(document.activeElement).toBe(commande))
		expect(appels).not.toContain('platform_regenerate_card_addresses')
	})

	it('un succès annonce le nombre réécrit, relit la fiche et porte le focus au titre ; un refus se lit dans la confirmation', async () => {
		const utilisateur = userEvent.setup()
		let regenere = false
		rendre(
			'espace',
			'/plateforme/espaces/atelier',
			client({
				...SUPERADMIN,
				platform_list_workspaces: () => ok([{ ...ESPACE_APP, card_addresses_to_regenerate: regenere ? 0 : 12 }]),
				platform_list_members: () => ok([DRISS]),
				platform_list_invitations: () => ok([]),
				platform_regenerate_card_addresses: () => ((regenere = true), ok(12)),
			}),
		)
		await utilisateur.click(await screen.findByRole('button', { name: 'Régénérer les adresses' }))
		await utilisateur.click(screen.getByRole('button', { name: 'Régénérer' }))
		expect((await screen.findByTestId('message-adresses')).textContent).toBe('Adresses régénérées : 12 affaires.')
		await screen.findByTestId('adresses-a-jour')
		expect(document.activeElement?.id).toBe('titre-adresses')
	})

	it('le refus de la base se lit dans la confirmation, qui reste ouverte', async () => {
		const utilisateur = userEvent.setup()
		rendre('espace', '/plateforme/espaces/atelier', fiche({ platform_regenerate_card_addresses: () => refus('reserve_aux_superadministrateurs', 403) }))
		await utilisateur.click(await screen.findByRole('button', { name: 'Régénérer les adresses' }))
		await utilisateur.click(screen.getByRole('button', { name: 'Régénérer' }))
		const confirmation = screen.getByTestId('confirmation-regeneration')
		expect((await within(confirmation).findByRole('alert')).textContent).toContain('réservé aux superadministrateurs')
	})
})

describe('superadministrateurs et journal (§5.56)', () => {
	it('écrit « Amorçage » pour un drapeau amorcé, et traduit le refus du dernier superadministrateur', async () => {
		const utilisateur = userEvent.setup()
		rendre(
			'superadmins',
			'/plateforme/superadmins',
			client({
				...SUPERADMIN,
				platform_list_superadmins: () => ok([{ sub: 'u-18', name: 'Sabine Plateforme', granted_by_name: null, granted_at: '2026-10-20T09:00:00Z' }]),
				platform_set_superadmin: () => refus('dernier_superadministrateur', 400),
			}),
		)
		const ligne = await screen.findByTestId('ligne-superadmin')
		expect(within(ligne).getByText('Amorçage')).toBeTruthy()
		await utilisateur.click(screen.getByRole('button', { name: 'Retirer le drapeau de Sabine Plateforme' }))
		await utilisateur.click(screen.getByRole('button', { name: 'Retirer le drapeau' }))
		expect((await screen.findByTestId('message-superadmins')).textContent).toContain('au moins un superadministrateur')
	})

	it('rend le journal en mots, le détail par clé, et ne propose la suite que sur une page pleine', async () => {
		rendre(
			'journal',
			'/plateforme/journal',
			client({
				...SUPERADMIN,
				platform_list_events: () =>
					ok([
						{ id: 2, actor_name: 'Sabine Plateforme', action: 'workspace_created', workspace_id: 'w-2', details: { name: 'Atelier', slug: 'atelier' }, created_at: '2026-10-20T10:00:00Z' },
						{ id: 1, actor_name: null, action: 'superadmin_bootstrapped', workspace_id: null, details: { user_name: 'Sabine Plateforme' }, created_at: '2026-10-20T09:00:00Z' },
						{ id: 0, actor_name: null, action: 'geste_inconnu', workspace_id: null, details: {}, created_at: '2026-10-20T08:00:00Z' },
					]),
			}),
		)
		const lignes = await screen.findAllByTestId('ligne-journal')
		expect(within(lignes[0] as HTMLElement).getByText('Espace créé')).toBeTruthy()
		expect(within(lignes[0] as HTMLElement).getByText('Atelier (atelier)')).toBeTruthy()
		expect(within(lignes[1] as HTMLElement).getByText('Amorçage')).toBeTruthy()
		expect(lignes[2]?.textContent).not.toContain('geste_inconnu')
		expect(screen.queryByTestId('journal-suite')).toBeNull()
	})
})

describe('utilisateurs (§5.56, T6)', () => {
	const SABINE_U = {
		id: 'u-18',
		name: 'Sabine Plateforme',
		created_at: '2026-10-20T09:00:00Z',
		superadmin: true,
		workspaces: [],
		mcp_last_active_at: '2026-10-21T08:30:00Z',
	}
	const DRISS_U = {
		id: 'u-12',
		name: 'Driss Lemoine',
		created_at: '2026-10-01T09:00:00Z',
		superadmin: false,
		workspaces: [
			{ slug: 'atelier', name: 'Atelier', role: 'admin' },
			{ slug: 'p2enjoy', name: 'P2Enjoy', role: 'business_developer' },
		],
		mcp_last_active_at: null,
	}

	it('marque l’onglet, lit tous les utilisateurs, et rend espaces, drapeau et connecteur', async () => {
		const appels: string[] = []
		rendre('utilisateurs', '/plateforme/utilisateurs', client({ ...SUPERADMIN, platform_list_users: () => ok([DRISS_U, SABINE_U]) }, appels))
		const lignes = await screen.findAllByTestId('ligne-utilisateur')
		expect(screen.getByRole('link', { name: 'Utilisateurs' }).getAttribute('aria-current')).toBe('page')
		const driss = lignes[0] as HTMLElement
		expect(within(driss).getByRole('link', { name: 'Atelier' }).getAttribute('href')).toBe('/plateforme/espaces/atelier')
		expect(within(driss).getByRole('link', { name: 'P2Enjoy' }).getAttribute('href')).toBe('/plateforme/espaces/p2enjoy')
		expect(within(driss).getByText('Business developer')).toBeTruthy()
		expect(within(driss).getByText('Jamais connecté')).toBeTruthy()
		expect(within(driss).queryByText('Superadministrateur')).toBeNull()
		const sabine = lignes[1] as HTMLElement
		expect(within(sabine).getByText('Aucun espace')).toBeTruthy()
		expect(within(sabine).getByText('Superadministrateur')).toBeTruthy()
		expect(sabine.textContent).not.toContain('Jamais connecté')
		expect(appels).toContain('platform_list_users')
		expect(screen.queryByTestId('troncature-utilisateurs')).toBeNull()
	})

	it('cherche par nom au repos, garde la liste pendant la lecture, et nomme le terme quand rien ne répond', async () => {
		const utilisateur = userEvent.setup()
		const termes: unknown[] = []
		rendre(
			'utilisateurs',
			'/plateforme/utilisateurs',
			client({
				...SUPERADMIN,
				platform_list_users: (args) => {
					termes.push(args['p_search'])
					return ok(args['p_search'] === '' ? [DRISS_U, SABINE_U] : [])
				},
			}),
		)
		await screen.findAllByTestId('ligne-utilisateur')
		await utilisateur.type(screen.getByLabelText('Rechercher un utilisateur'), 'Zoé')
		// La liste reste affichée, sous `aria-busy`, tant que la nouvelle lecture n'a pas répondu (§5.46).
		expect(screen.getAllByTestId('ligne-utilisateur')).toHaveLength(2)
		expect(screen.getByTestId('tableau-utilisateurs').closest('[aria-busy]')?.getAttribute('aria-busy')).toBe('true')
		// La normalisation de testing-library ramène les espaces insécables du texte rendu à des espaces ordinaires.
		expect(await screen.findByText('Aucun utilisateur ne correspond à « Zoé ».')).toBeTruthy()
		expect(termes[0]).toBe('')
		expect(termes.at(-1)).toBe('Zoé')
		expect(termes.length).toBeLessThan(4)
	})

	it('écrit la troncature à la borne, et rend l’erreur avec sa reprise', async () => {
		const pleins = Array.from({ length: 200 }, (_, i) => ({ ...DRISS_U, id: `u-${i}`, name: `Personne ${String(i).padStart(3, '0')}` }))
		rendre('utilisateurs', '/plateforme/utilisateurs', client({ ...SUPERADMIN, platform_list_users: () => ok(pleins) }))
		expect((await screen.findByTestId('troncature-utilisateurs')).textContent).toBe('Les 200 premiers utilisateurs\u00a0: affinez la recherche.')
		cleanup()

		const utilisateur = userEvent.setup()
		let essais = 0
		rendre(
			'utilisateurs',
			'/plateforme/utilisateurs',
			client({
				...SUPERADMIN,
				platform_list_users: () => {
					essais += 1
					return essais === 1 ? refus('panne', 500) : ok([SABINE_U])
				},
			}),
		)
		await utilisateur.click(await screen.findByRole('button', { name: 'Réessayer' }))
		expect(await screen.findByTestId('ligne-utilisateur')).toBeTruthy()
	})
})

describe('connecteur MCP (§5.56, CRM-103 T2)', () => {
	const DRISS_MCP = { sub: 'u-12', name: 'Driss Lemoine', email: 'driss@exemple.test', last_active_at: '2026-10-21T08:30:00Z', open_workspaces: 1, superadmin: false, has_profile: true }
	const SANS_PROFIL = { sub: 'u-x', name: 'Sans Profil', email: 'x@exemple.test', last_active_at: '2026-10-21T08:00:00Z', open_workspaces: 0, superadmin: false, has_profile: false }
	const APPEL = { id: 9, sub: 'u-12', name: 'Driss Lemoine', tool: 'crm_workspace_list', workspace_id: null, workspace_name: null, outcome: 'matrix_denied', duration_ms: 12, created_at: '2026-10-21T08:30:00Z' }
	const fiche = (surcharge: Record<string, unknown> = {}) => ({
		sub: 'u-y',
		name: 'Yannick Témoin',
		email: null,
		has_profile: true,
		is_connected: false,
		last_active_at: null,
		superadmin: false,
		workspaces: [
			{ workspace_id: 'w-1', slug: 'atelier', name: 'Atelier', role: null, grants: [] },
			{ workspace_id: 'w-2', slug: 'p2enjoy', name: 'P2Enjoy', role: 'viewer', grants: [['cards', 'read']] },
		],
		...surcharge,
	})

	it('liste les comptes, dit un compte sans profil, et rend le journal des appels en mots', async () => {
		rendre(
			'mcp',
			'/plateforme/mcp',
			client({ ...SUPERADMIN, mcp_list_accounts: () => ok([DRISS_MCP, SANS_PROFIL]), mcp_list_calls: () => ok([APPEL]) }),
		)
		const lignes = await screen.findAllByTestId('ligne-compte-mcp')
		expect(screen.getByRole('link', { name: 'Connecteur MCP' }).getAttribute('aria-current')).toBe('page')
		expect(within(lignes[0] as HTMLElement).getByRole('link', { name: 'Driss Lemoine' }).getAttribute('href')).toBe('/plateforme/mcp/u-12')
		expect(within(lignes[1] as HTMLElement).getByText('Sans profil dans le CRM')).toBeTruthy()
		const appel = await screen.findByTestId('ligne-appel')
		expect(within(appel).getByText('Refusé par la matrice')).toBeTruthy()
		expect(within(appel).getByText('crm_workspace_list').tagName).toBe('CODE')
	})

	it('filtre le journal par issue, et cherche un utilisateur jamais venu pour ouvrir sa fiche', async () => {
		const utilisateur = userEvent.setup()
		const issues: unknown[] = []
		rendre(
			'mcp',
			'/plateforme/mcp',
			client({
				...SUPERADMIN,
				mcp_list_accounts: () => ok([]),
				mcp_list_calls: (args) => {
					issues.push(args['p_outcome'])
					return ok([])
				},
				platform_list_users: () => ok([{ id: 'u-y', name: 'Yannick Témoin', created_at: '2026-10-21T08:00:00Z', superadmin: false, workspaces: [], mcp_last_active_at: null }]),
			}),
		)
		expect(await screen.findByText('Personne n’est encore venu au connecteur.')).toBeTruthy()
		await utilisateur.selectOptions(await screen.findByTestId('filtre-issue'), 'crm_denied')
		await waitFor(() => expect(issues.at(-1)).toBe('crm_denied'))
		expect(await screen.findByText('Aucun appel avec cette issue.')).toBeTruthy()
		await utilisateur.type(screen.getByTestId('recherche-accorder'), 'Yan')
		const lien = await screen.findByRole('link', { name: 'Yannick Témoin' })
		expect(lien.getAttribute('href')).toBe('/plateforme/mcp/u-y')
		expect(within(screen.getByTestId('resultats-accorder')).getByText('Jamais connecté')).toBeTruthy()
	})

	it('la fiche : espace de l’adresse, « pas membre », saisie qui verrouille le sélecteur, matrice envoyée entière', async () => {
		const utilisateur = userEvent.setup()
		const envois: unknown[] = []
		rendre(
			'mcp-compte',
			'/plateforme/mcp/u-y?espace=atelier',
			client({
				...SUPERADMIN,
				mcp_account: () => ok(fiche()),
				mcp_set_grants: (args) => {
					envois.push(args)
					return ok(null)
				},
			}),
		)
		expect(await screen.findByText('Jamais connecté au connecteur\u00a0: ces droits vaudront dès sa première connexion.', { normalizer: (s) => s })).toBeTruthy()
		expect(screen.getByTestId('fiche-mcp-hors-espace')).toBeTruthy()
		const choix = screen.getByTestId('choix-espace-mcp') as HTMLSelectElement
		expect(choix.value).toBe('atelier')
		expect(screen.getByRole('button', { name: 'Enregistrer les droits' })).toHaveProperty('disabled', true)

		await utilisateur.click(screen.getByRole('button', { name: 'Cocher toute la famille Affaires' }))
		await utilisateur.click(screen.getByRole('checkbox', { name: /^Structure\s:\sconsulter$/u }))
		expect(screen.getByText('Modifications non enregistrées')).toBeTruthy()
		expect(choix.disabled).toBe(true)
		expect(screen.getByRole('button', { name: 'Décocher toute la famille Affaires' })).toBeTruthy()
		await utilisateur.click(screen.getByRole('button', { name: 'Enregistrer les droits' }))
		expect(await screen.findByText('Droits enregistrés.')).toBeTruthy()
		expect(envois[0]).toEqual({
			p_sub: 'u-y',
			p_ws: 'w-1',
			p_grants: [['structure', 'read'], ['cards', 'read'], ['cards', 'create'], ['cards', 'update'], ['cards', 'delete']],
		})
	})

	it('la fiche : un refus est traduit et la saisie gardée ; « Annuler » rend l’état enregistré', async () => {
		const utilisateur = userEvent.setup()
		rendre(
			'mcp-compte',
			'/plateforme/mcp/u-y?espace=p2enjoy',
			client({ ...SUPERADMIN, mcp_account: () => ok(fiche()), mcp_set_grants: () => refus('droit_invalide', 400) }),
		)
		expect((await screen.findByTestId('fiche-mcp-role')).textContent).toContain('Lecteur')
		const caseConsulter = screen.getByRole('checkbox', { name: /^Affaires\s:\sconsulter$/u }) as HTMLInputElement
		expect(caseConsulter.checked).toBe(true)
		await utilisateur.click(caseConsulter)
		await utilisateur.click(screen.getByRole('button', { name: 'Enregistrer les droits' }))
		expect((await screen.findByTestId('message-mcp')).getAttribute('role')).toBe('alert')
		expect(caseConsulter.checked).toBe(false)
		await utilisateur.click(screen.getByRole('button', { name: 'Annuler les modifications' }))
		expect(caseConsulter.checked).toBe(true)
	})

	it('un superadministrateur franchit la matrice : cases lisibles et désactivées ; un compte sans profil n’a pas de matrice', async () => {
		rendre('mcp-compte', '/plateforme/mcp/u-y', client({ ...SUPERADMIN, mcp_account: () => ok(fiche({ superadmin: true })) }))
		expect(await screen.findByTestId('fiche-mcp-franchie')).toBeTruthy()
		expect((screen.getByRole('checkbox', { name: /^Temps\s:\ssupprimer$/u }) as HTMLInputElement).disabled).toBe(true)
		cleanup()

		rendre('mcp-compte', '/plateforme/mcp/u-x', client({ ...SUPERADMIN, mcp_account: () => ok(fiche({ sub: 'u-x', has_profile: false, is_connected: true, email: 'x@exemple.test', last_active_at: '2026-10-21T08:00:00Z' })), mcp_list_calls: () => ok([]) }))
		expect(await screen.findByTestId('fiche-mcp-sans-profil')).toBeTruthy()
		expect(screen.queryByTestId('matrice-mcp')).toBeNull()
		cleanup()

		rendre('mcp-compte', '/plateforme/mcp/inconnu', client({ ...SUPERADMIN, mcp_account: () => refus('profil_introuvable', 404) }))
		expect(await screen.findByText('Utilisateur introuvable')).toBeTruthy()
		expect(screen.getByRole('link', { name: 'Tous les comptes du connecteur' }).getAttribute('href')).toBe('/plateforme/mcp')
	})

	it('l’onglet « Utilisateurs » mène aux droits du connecteur de chaque personne', async () => {
		rendre(
			'utilisateurs',
			'/plateforme/utilisateurs',
			client({ ...SUPERADMIN, platform_list_users: () => ok([{ id: 'u-y', name: 'Yannick Témoin', created_at: '2026-10-21T08:00:00Z', superadmin: false, workspaces: [], mcp_last_active_at: null }]) }),
		)
		const lien = await screen.findByRole('link', { name: 'Droits du connecteur de Yannick Témoin' })
		expect(lien.getAttribute('href')).toBe('/plateforme/mcp/u-y')
	})
})
