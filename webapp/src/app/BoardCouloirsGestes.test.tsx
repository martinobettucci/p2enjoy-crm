// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : les gestes de l'écran sur le board — le bouton « Couloirs », le menu d'une bande, le mode
//           sélection (case sous la carte), l'exclusivité dite avant le geste, réordonner, retirer, supprimer, les refus, le focus
// @verifies docs/SPEC-couloirs.md §7.1, §7.3, §7.4 et §7.6 (la barre du board, le menu d'une bande et ses lignes éteintes, le mode sélection,
//           la confirmation de suppression, « Monter » et « Descendre », les annonces) ; §8 (qui écrit : la base tranche — l'écran éteint) ;
//           docs/DESIGN_SYSTEM.md §5.118, §5.119 ; CLAUDE.md §10, §22 (accessibilité clavier), §23

import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { FournisseurRefus } from '../components/ui/RefusCommandes'
import type { ProprietesCommande } from '../lib/capacites'
import { pret } from '../lib/async'
import { composerBoard, type CardBoard, type EtapeBoard } from '../lib/board'
import type { ContenuCouloirs, CouloirBoard } from '../lib/couloirs'
import type { ClientCrm } from '../lib/supabase'
import { Board, type ProprietesCouloirs, type ProprietesGestesCouloirs } from './Board'

afterEach(cleanup)

const nb = (texte: string): string => texte.replace(/« /g, '« ').replace(/ »/g, ' »')

const ETAPES: readonly EtapeBoard[] = [
	{ id: 's1', position: 1, libelle: 'Prospection', couleur: 'neutral', kind: 'open', seuilJours: 14, initiale: true, description: null },
	{ id: 's2', position: 2, libelle: 'Relance', couleur: 'accent', kind: 'open', seuilJours: 7, initiale: false, description: null },
]
const MAINTENANT = new Date('2026-11-29T12:00:00.000Z')

function carte(id: string, etape: string): CardBoard {
	return {
		id,
		title: `Affaire ${id}`,
		description: null,
		health_momentum: null,
		health_commercial: null,
		position: 1,
		amount: null,
		currency: 'EUR',
		next_action: null,
		current_step_id: etape,
		entered_step_at: MAINTENANT.toISOString(),
		snoozed_until: null,
		email_local_part: `c-${id}`,
		owner_id: null,
		responsable: null,
		card_placements: [{ id: `r-${id}`, created_at: MAINTENANT.toISOString() }],
	}
}

const CARDS = [carte('c1', 's1'), carte('c2', 's2'), carte('c3', 's1'), carte('c4', 's1'), carte('c5', 's1')]

const couloir = (partiel: Partial<CouloirBoard> & Pick<CouloirBoard, 'id' | 'nom'>): CouloirBoard => ({
	nature: 'rule',
	portee: 'channel',
	position: 1,
	replie: false,
	importe: false,
	nombreChannels: 1,
	...partiel,
})

const L_REGLE = couloir({ id: 'l1', nom: 'À relancer', position: 1 })
const L_MANUEL = couloir({ id: 'l2', nom: 'Gros comptes', position: 2, nature: 'manual' })
const L_IMPORTE = couloir({ id: 'l3', nom: 'Froides', position: 3, portee: 'workspace', importe: true, nombreChannels: 3 })
const L_AUTRE = couloir({ id: 'l4', nom: 'Vacances', position: 4, nature: 'manual' })

const CONTENU: ContenuCouloirs = {
	couloirs: [L_REGLE, L_MANUEL, L_IMPORTE, L_AUTRE],
	affectation: new Map<string, string | null>([
		['r-c1', 'l1'],
		['r-c2', 'l1'],
		['r-c3', 'l2'],
		['r-c4', 'l4'],
		['r-c5', null],
	]),
}

type Reponse = { data?: unknown; error?: { message: string; code?: string; details?: string } | null }

function clientRpc(gestionnaires: Readonly<Record<string, (args: Record<string, unknown>) => Reponse>> = {}) {
	const appels: { nom: string; args: Record<string, unknown> }[] = []
	const client = {
		rpc: (nom: string, args: Record<string, unknown>) => {
			appels.push({ nom, args })
			const reponse = gestionnaires[nom]?.(args) ?? { data: null }
			return Promise.resolve({ data: reponse.data ?? null, error: reponse.error ?? null, status: reponse.error ? 400 : 200 })
		},
		from: () => {
			throw new Error('non employé par ces preuves')
		},
	} as unknown as ClientCrm
	return { client, appels }
}

function monter(
	client: ClientCrm,
	extras: { contenu?: ContenuCouloirs; gestes?: ProprietesGestesCouloirs | null; refus?: ProprietesCommande } = {},
) {
	const relire = vi.fn()
	const couloirs: ProprietesCouloirs = { etat: pret(extras.contenu ?? CONTENU), relire, repliPartage: () => Promise.resolve(true) }
	const modele = composerBoard({ etapes: ETAPES, cards: CARDS, transitions: [], maintenant: MAINTENANT, modeSommeil: 'masquees' })
	const gestes = extras.gestes === undefined ? { idTrack: 'tr-1', idWorkspace: 'ws-1', estAdmin: true } : extras.gestes
	render(
		<MemoryRouter>
			<FournisseurRefus valeur={extras.refus ?? {}}>
				<Board
					modele={modele}
					cards={CARDS}
					onCards={() => {}}
					libellesChamps={new Map()}
					client={client}
					idChannel="ch-1"
					slugTrack="conseil-ia"
					slugChannel="grands-comptes"
					modeSommeil="masquees"
					onModeSommeil={() => {}}
					couloirs={couloirs}
					{...(gestes === null ? {} : { gestes })}
				/>
			</FournisseurRefus>
		</MemoryRouter>,
	)
	return { relire }
}

/** Comme `monter`, mais le contenu des couloirs peut changer après coup : la relecture qui arrive (F4). */
function monterVivant(client: ClientCrm) {
	const relire = vi.fn()
	const modele = composerBoard({ etapes: ETAPES, cards: CARDS, transitions: [], maintenant: MAINTENANT, modeSommeil: 'masquees' })
	const rendre = (contenu: ContenuCouloirs) => (
		<MemoryRouter>
			<FournisseurRefus valeur={{}}>
				<Board
					modele={modele}
					cards={CARDS}
					onCards={() => {}}
					libellesChamps={new Map()}
					client={client}
					idChannel="ch-1"
					slugTrack="conseil-ia"
					slugChannel="grands-comptes"
					modeSommeil="masquees"
					onModeSommeil={() => {}}
					couloirs={{ etat: pret(contenu), relire, repliPartage: () => Promise.resolve(true) }}
					gestes={{ idTrack: 'tr-1', idWorkspace: 'ws-1', estAdmin: true }}
				/>
			</FournisseurRefus>
		</MemoryRouter>
	)
	const { rerender } = render(rendre(CONTENU))
	return { relire, changerContenu: (contenu: ContenuCouloirs) => rerender(rendre(contenu)) }
}

const bande = (id: string): HTMLElement => document.querySelector(`[data-couloir="${id}"]`) as HTMLElement
const ouvrirMenuBarre = () => userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
const ouvrirMenuBande = (nom: string) => userEvent.click(screen.getByRole('button', { name: `Actions du couloir ${nom}` }))
const ligne = (libelle: string) => screen.getByRole('menuitem', { name: libelle })

describe('le bouton « Couloirs » de la barre (§7.1, §7.6)', () => {
	it('absent sans les gestes de l’écran : le board lit, rend et replie (T2), rien de plus', () => {
		monter(clientRpc().client, { gestes: null })
		expect(screen.queryByRole('button', { name: 'Couloirs' })).toBeNull()
		expect(screen.queryAllByRole('button', { name: /Actions du couloir/ })).toHaveLength(0)
	})

	it('rendu APRÈS « Nouvelle affaire » et la bascule du sommeil, avec ses trois lignes', async () => {
		monter(clientRpc().client)
		const barre = screen.getByTestId('barre-board')
		const noms = within(barre).getAllByRole('button').map((b) => b.getAttribute('aria-label') ?? b.textContent)
		expect(noms.indexOf('Couloirs')).toBeGreaterThan(noms.findIndex((n) => /Nouvelle affaire/.test(n ?? '')))
		await ouvrirMenuBarre()
		expect(screen.getAllByRole('menuitem').map((l) => l.textContent)).toEqual([
			'Nouveau couloir par règle…',
			'Nouveau couloir par sélection…',
			'Importer un couloir…',
		])
	})

	it('un lecteur l’ouvre : les trois lignes sont éteintes, avec le motif de lecture seule en tête', async () => {
		monter(clientRpc().client, { refus: { disabled: true, 'aria-describedby': 'motif-page' } })
		await ouvrirMenuBarre()
		for (const l of screen.getAllByRole('menuitem')) expect(l.getAttribute('aria-disabled')).toBe('true')
		expect(screen.getByTestId('couloirs-menu-motif').textContent).toContain('Vous consultez ce channel')
		await userEvent.click(ligne('Nouveau couloir par règle…'))
		expect(screen.queryByTestId('formulaire-couloir')).toBeNull()
	})

	it('une seule surface à la fois : ouvrir l’import referme le formulaire', async () => {
		const { client } = clientRpc({ lane_import_candidates: () => ({ data: [] }) })
		const tables = {
			from: () => new Proxy({}, { get: (_c, p) => (p === 'then' ? (ok: (v: unknown) => unknown) => Promise.resolve({ data: [], error: null, status: 200 }).then(ok) : () => tables.from()) }),
		}
		;(client as unknown as { from: () => unknown }).from = tables.from
		monter(client)
		await ouvrirMenuBarre()
		await userEvent.click(ligne('Nouveau couloir par règle…'))
		expect(screen.getByTestId('formulaire-couloir')).toBeTruthy()
		await ouvrirMenuBarre()
		await userEvent.click(ligne('Importer un couloir…'))
		expect(screen.queryByTestId('formulaire-couloir')).toBeNull()
		expect(screen.getByTestId('import-couloir')).toBeTruthy()
	})
})

describe('le menu d’une bande (§7.6)', () => {
	it('un couloir de règle du channel : Modifier, Monter, Descendre, Supprimer', async () => {
		monter(clientRpc().client)
		await ouvrirMenuBande('À relancer')
		expect(screen.getAllByRole('menuitem').map((l) => l.textContent)).toEqual(['Modifier…', 'Monter', 'Descendre', 'Supprimer…'])
		// Le premier ne monte pas : la ligne reste, éteinte.
		expect(ligne('Monter').getAttribute('aria-disabled')).toBe('true')
		expect(ligne('Descendre').getAttribute('aria-disabled')).toBeNull()
	})

	it('un couloir manuel ajoute « Ajouter des affaires… » et « Sortir des affaires… »', async () => {
		monter(clientRpc().client)
		await ouvrirMenuBande('Gros comptes')
		expect(screen.getAllByRole('menuitem').map((l) => l.textContent)).toEqual([
			'Modifier…',
			'Monter',
			'Descendre',
			'Ajouter des affaires…',
			'Sortir des affaires…',
			'Supprimer…',
		])
	})

	it('un couloir importé : « Retirer de ce channel » et « Supprimer pour tous les channels… » ; le dernier ne descend pas', async () => {
		monter(clientRpc().client, { contenu: { ...CONTENU, couloirs: [L_REGLE, L_MANUEL, L_IMPORTE] } })
		await ouvrirMenuBande('Froides')
		expect(screen.getAllByRole('menuitem').map((l) => l.textContent)).toEqual([
			'Modifier…',
			'Monter',
			'Descendre',
			'Retirer de ce channel',
			'Supprimer pour tous les channels…',
		])
		expect(ligne('Descendre').getAttribute('aria-disabled')).toBe('true')
	})

	it('une personne qui n’administre pas l’espace : un couloir général se modifie et se supprime pour tous… éteint, avec le motif', async () => {
		monter(clientRpc().client, { gestes: { idTrack: 'tr-1', idWorkspace: 'ws-1', estAdmin: false } })
		await ouvrirMenuBande('Froides')
		expect(ligne('Modifier…').getAttribute('aria-disabled')).toBe('true')
		expect(ligne('Supprimer pour tous les channels…').getAttribute('aria-disabled')).toBe('true')
		expect(ligne('Retirer de ce channel').getAttribute('aria-disabled')).toBeNull()
		expect(screen.getByTestId('couloir-menu-motif').textContent).toContain('administrateurs de l’espace')
	})

	it('l’administratrice peut modifier un couloir général', async () => {
		monter(clientRpc().client)
		await ouvrirMenuBande('Froides')
		expect(ligne('Modifier…').getAttribute('aria-disabled')).toBeNull()
		expect(ligne('Supprimer pour tous les channels…').getAttribute('aria-disabled')).toBeNull()
	})

	it('lecture seule : toutes les lignes sont éteintes', async () => {
		monter(clientRpc().client, { refus: { disabled: true } })
		await ouvrirMenuBande('Gros comptes')
		for (const l of screen.getAllByRole('menuitem')) expect(l.getAttribute('aria-disabled')).toBe('true')
	})
})

describe('réordonner (§7.6)', () => {
	it('« Monter » le troisième couloir : `p_after` est le couloir deux rangs plus haut', async () => {
		const { client, appels } = clientRpc({ lane_reorder: () => ({ data: null }) })
		const { relire } = monter(client)
		await ouvrirMenuBande('Froides')
		await userEvent.click(ligne('Monter'))
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_reorder')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_reorder')?.args).toEqual({ p_channel: 'ch-1', p_lane: 'l3', p_after: 'l1' })
		expect(relire).toHaveBeenCalled()
	})

	it('« Monter » le deuxième le met en tête : aucun `p_after`', async () => {
		const { client, appels } = clientRpc({ lane_reorder: () => ({ data: null }) })
		monter(client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Monter'))
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_reorder')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_reorder')?.args).toEqual({ p_channel: 'ch-1', p_lane: 'l2' })
	})

	it('« Descendre » place le couloir juste après son voisin du dessous', async () => {
		const { client, appels } = clientRpc({ lane_reorder: () => ({ data: null }) })
		monter(client)
		await ouvrirMenuBande('À relancer')
		await userEvent.click(ligne('Descendre'))
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_reorder')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_reorder')?.args).toEqual({ p_channel: 'ch-1', p_lane: 'l1', p_after: 'l2' })
	})

	it('l’annonce dit le couloir et sa nouvelle position', async () => {
		const { client } = clientRpc({ lane_reorder: () => ({ data: null }) })
		monter(client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Monter'))
		await waitFor(() => expect(document.body.textContent).toContain(nb('Couloir « Gros comptes » monté, position 1 sur 4')))
	})

	it('un refus (`lane_not_linked` → autre) s’écrit en phrase, et les couloirs sont relus dans tous les cas', async () => {
		const { client } = clientRpc({ lane_reorder: () => ({ error: { message: 'lane_not_linked' } }) })
		const { relire } = monter(client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Monter'))
		const alerte = await screen.findByTestId('refus-geste-couloir')
		expect(alerte.textContent).toContain('Le geste n’a pas pu être enregistré. Réessayez.')
		expect(alerte.textContent).not.toContain('lane_not_linked')
		expect(relire).toHaveBeenCalled()
	})
})

describe('retirer et supprimer', () => {
	it('« Retirer de ce channel » (couloir importé) n’a AUCUNE confirmation : `lane_unlink` part aussitôt', async () => {
		const { client, appels } = clientRpc({ lane_unlink: () => ({ data: null }) })
		const { relire } = monter(client)
		await ouvrirMenuBande('Froides')
		await userEvent.click(ligne('Retirer de ce channel'))
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_unlink')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_unlink')?.args).toEqual({ p_channel: 'ch-1', p_lane: 'l3' })
		expect(screen.queryByTestId('confirmation-archivage')).toBeNull()
		expect(relire).toHaveBeenCalled()
		await waitFor(() => expect(document.body.textContent).toContain(nb('Couloir « Froides » retiré de ce channel')))
	})

	it('« Supprimer… » (couloir du channel) ouvre la confirmation, qui dit ce que le geste fait', async () => {
		const { client, appels } = clientRpc({ lane_delete: () => ({ data: null }) })
		monter(client)
		await ouvrirMenuBande('À relancer')
		await userEvent.click(ligne('Supprimer…'))
		const confirmation = screen.getByTestId('confirmation-archivage')
		expect(confirmation.textContent).toContain(nb('Supprimer le couloir « À relancer » ?'))
		expect(confirmation.textContent).toContain('Les affaires ne sont pas touchées')
		expect(confirmation.textContent).toContain('Une sélection manuelle est perdue')
		expect(document.activeElement).toBe(within(confirmation).getByRole('button', { name: 'Supprimer' }))
		expect(appels.some((a) => a.nom === 'lane_delete')).toBe(false)
	})

	it('confirmer exécute `lane_delete`, relit et annonce ; le focus passe au bouton « Couloirs »', async () => {
		const { client, appels } = clientRpc({ lane_delete: () => ({ data: null }) })
		const { relire } = monter(client)
		await ouvrirMenuBande('À relancer')
		await userEvent.click(ligne('Supprimer…'))
		await userEvent.click(within(screen.getByTestId('confirmation-archivage')).getByRole('button', { name: 'Supprimer' }))
		await waitFor(() => expect(appels.find((a) => a.nom === 'lane_delete')?.args).toEqual({ p_lane: 'l1' }))
		await waitFor(() => expect(screen.queryByTestId('confirmation-archivage')).toBeNull())
		expect(relire).toHaveBeenCalled()
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Couloirs' }))
		expect(document.body.textContent).toContain(nb('Couloir « À relancer » supprimé'))
	})

	it('Échap referme la confirmation comme « Annuler » et rend le focus à la commande', async () => {
		const { client, appels } = clientRpc()
		monter(client)
		await ouvrirMenuBande('À relancer')
		await userEvent.click(ligne('Supprimer…'))
		await userEvent.keyboard('{Escape}')
		expect(screen.queryByTestId('confirmation-archivage')).toBeNull()
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Actions du couloir À relancer' }))
		expect(appels.some((a) => a.nom === 'lane_delete')).toBe(false)
	})

	it('« Supprimer pour tous les channels… » nomme le nombre de channels', async () => {
		const { client } = clientRpc()
		monter(client)
		await ouvrirMenuBande('Froides')
		await userEvent.click(ligne('Supprimer pour tous les channels…'))
		const confirmation = screen.getByTestId('confirmation-archivage')
		expect(confirmation.textContent).toContain(nb('Supprimer le couloir « Froides » pour tous les channels ?'))
		expect(confirmation.textContent).toContain('Ce couloir est utilisé par 3 channels. Le supprimer le retire de tous.')
	})

	it('F4 — la confirmation « pour tous » relit les couloirs à l’ouverture et dit le nombre de channels LU, non celui d’il y a longtemps', async () => {
		const { client } = clientRpc()
		const { relire, changerContenu } = monterVivant(client)
		await ouvrirMenuBande('Froides')
		await userEvent.click(ligne('Supprimer pour tous les channels…'))
		expect(relire).toHaveBeenCalledTimes(1)
		expect(screen.getByTestId('confirmation-archivage').textContent).toContain('Ce couloir est utilisé par 3 channels')
		// Un autre administrateur l'a importé dans un quatrième channel : la relecture arrive, le nombre suit.
		changerContenu({ ...CONTENU, couloirs: CONTENU.couloirs.map((c) => (c.id === 'l3' ? { ...c, nombreChannels: 4 } : c)) })
		await waitFor(() => expect(screen.getByTestId('confirmation-archivage').textContent).toContain('Ce couloir est utilisé par 4 channels'))
	})

	it('un refus de la base à la suppression s’écrit dans la confirmation, qui reste ouverte', async () => {
		const { client } = clientRpc({ lane_delete: () => ({ error: { message: 'not_allowed', code: '42501' } }) })
		monter(client)
		await ouvrirMenuBande('À relancer')
		await userEvent.click(ligne('Supprimer…'))
		await userEvent.click(within(screen.getByTestId('confirmation-archivage')).getByRole('button', { name: 'Supprimer' }))
		expect(await screen.findByText('Vous n’avez pas le droit de faire ce geste.')).toBeTruthy()
		expect(screen.getByTestId('confirmation-archivage')).toBeTruthy()
	})
})

describe('le mode sélection (§7.3, §7.6)', () => {
	async function ouvrirSelection() {
		await ouvrirMenuBarre()
		await userEvent.click(ligne('Nouveau couloir par sélection…'))
	}

	it('une case sous chaque carte, nommée « Sélectionner « titre » » ; les poignées sont masquées et le glisser suspendu', async () => {
		monter(clientRpc().client)
		const avant = screen.getAllByTestId('carte-card')
		expect(avant.every((c) => c.getAttribute('draggable') === 'true')).toBe(true)
		await ouvrirSelection()
		expect(screen.getAllByTestId('case-selection')).toHaveLength(5)
		expect(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') })).toBeTruthy()
		expect(screen.getAllByTestId('carte-card').every((c) => c.getAttribute('draggable') === 'false')).toBe(true)
		expect(document.querySelectorAll('[data-testid="carte-card"] svg.lucide-grip-vertical')).toHaveLength(0)
		expect(screen.getByRole('region', { name: 'Sélection d’affaires' })).toBeTruthy()
	})

	it('le compte suit les cases ; « Créer le couloir » envoie les rattachements cochés, de portée channel', async () => {
		const { client, appels } = clientRpc({ lane_create: () => ({ data: 'nouveau' }) })
		const { relire } = monter(client)
		await ouvrirSelection()
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') }))
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c5 »') }))
		expect(screen.getByTestId('selection-compte').textContent).toBe('2 affaires sélectionnées')
		await userEvent.type(screen.getByLabelText('Nom'), 'Prioritaires')
		await userEvent.click(screen.getByRole('button', { name: 'Créer le couloir' }))
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_create')).toBe(true))
		const args = appels.find((a) => a.nom === 'lane_create')?.args
		expect(args).toMatchObject({ p_scope: 'channel', p_target: 'ch-1', p_kind: 'manual', p_name: 'Prioritaires' })
		expect([...((args?.['p_placements'] as string[]) ?? [])].sort()).toEqual(['r-c1', 'r-c5'])
		await waitFor(() => expect(screen.queryByTestId('barre-selection')).toBeNull())
		expect(relire).toHaveBeenCalled()
		expect(document.body.textContent).toContain(nb('Couloir « Prioritaires » créé avec 2 affaires'))
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Couloirs' }))
	})

	it('zéro affaire est permis : un couloir manuel vide, dit « créé vide »', async () => {
		const { client, appels } = clientRpc({ lane_create: () => ({ data: 'nouveau' }) })
		monter(client)
		await ouvrirSelection()
		expect(screen.getByTestId('selection-vide').textContent).toBe('Le couloir sera créé vide.')
		await userEvent.type(screen.getByLabelText('Nom'), 'Vide')
		await userEvent.click(screen.getByRole('button', { name: 'Créer le couloir' }))
		await waitFor(() => expect(appels.find((a) => a.nom === 'lane_create')?.args).toMatchObject({ p_placements: [] }))
		await waitFor(() => expect(document.body.textContent).toContain(nb('Couloir « Vide » créé')))
	})

	it('Échap quitte le mode de n’importe où, rend le focus à la commande ouvrante et n’envoie rien', async () => {
		const { client, appels } = clientRpc()
		monter(client)
		await ouvrirSelection()
		screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') }).focus()
		await userEvent.keyboard('{Escape}')
		expect(screen.queryByTestId('barre-selection')).toBeNull()
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Couloirs' }))
		expect(appels).toHaveLength(0)
		expect(screen.queryAllByTestId('case-selection')).toHaveLength(0)
	})

	it('les cases se cochent à l’Espace (case native)', async () => {
		monter(clientRpc().client)
		await ouvrirSelection()
		const premiere = screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') })
		premiere.focus()
		await userEvent.keyboard(' ')
		expect((premiere as HTMLInputElement).checked).toBe(true)
		expect(screen.getByTestId('selection-compte').textContent).toBe('1 affaire sélectionnée')
	})

	it('l’exclusivité est dite avant le geste : seules les cartes d’un AUTRE couloir manuel quittent leur couloir', async () => {
		monter(clientRpc().client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Ajouter des affaires…'))
		// c3 est déjà dans « Gros comptes » : cochée et éteinte ; c4 est dans « Vacances » (manuel) ; c1 dans un couloir de RÈGLE ; c5 hors couloir.
		const dejaLa = screen.getByRole('checkbox', { name: 'Déjà dans ce couloir' }) as HTMLInputElement
		expect(dejaLa.checked).toBe(true)
		expect(dejaLa.disabled).toBe(true)
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') }))
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c5 »') }))
		expect(screen.queryByTestId('selection-exclusivite')).toBeNull()
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c4 »') }))
		expect(screen.getByTestId('selection-exclusivite').textContent).toBe('1 de ces affaires quittera son couloir actuel.')
		expect(screen.getByTestId('selection-confirmer').textContent).toBe(nb('Ajouter 3 affaires au couloir « Gros comptes »'))
	})

	it('« Ajouter » envoie `lane_place` pour ce couloir et ces rattachements, le dit et relit', async () => {
		const { client, appels } = clientRpc({ lane_place: () => ({ data: 2 }) })
		const { relire } = monter(client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Ajouter des affaires…'))
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') }))
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c5 »') }))
		await userEvent.click(screen.getByTestId('selection-confirmer'))
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_place')).toBe(true))
		const args = appels.find((a) => a.nom === 'lane_place')?.args
		expect(args?.['p_lane']).toBe('l2')
		expect([...((args?.['p_placements'] as string[]) ?? [])].sort()).toEqual(['r-c1', 'r-c5'])
		expect(relire).toHaveBeenCalled()
		await waitFor(() => expect(document.body.textContent).toContain(nb('2 affaires ajoutées au couloir « Gros comptes »')))
		await waitFor(() => expect(screen.queryByTestId('barre-selection')).toBeNull())
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Actions du couloir Gros comptes' }))
	})

	it('« Sortir » : seules les cartes de ce couloir portent une case ; `lane_unplace` ne nomme aucun couloir', async () => {
		const { client, appels } = clientRpc({ lane_unplace: () => ({ data: 1 }) })
		monter(client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Sortir des affaires…'))
		expect(screen.getAllByTestId('case-selection')).toHaveLength(1)
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c3 »') }))
		expect(screen.getByTestId('selection-confirmer').textContent).toBe(nb('Sortir 1 affaire du couloir « Gros comptes »'))
		await userEvent.click(screen.getByTestId('selection-confirmer'))
		await waitFor(() => expect(appels.find((a) => a.nom === 'lane_unplace')?.args).toEqual({ p_placements: ['r-c3'] }))
		await waitFor(() => expect(document.body.textContent).toContain(nb('1 affaire sortie du couloir « Gros comptes »')))
	})

	it('un refus de la base se dit dans la barre, la sélection est CONSERVÉE, et les couloirs sont relus', async () => {
		const { client } = clientRpc({ lane_place: () => ({ error: { message: 'placement_not_linked' } }) })
		const { relire } = monter(client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Ajouter des affaires…'))
		await userEvent.click(screen.getByRole('checkbox', { name: nb('Sélectionner « Affaire c1 »') }))
		await userEvent.click(screen.getByTestId('selection-confirmer'))
		const alerte = await screen.findByTestId('refus-selection')
		expect(alerte.textContent).toBe('La sélection ne peut pas être enregistrée : le board a changé. Relisez-le.')
		expect(screen.getByTestId('selection-compte').textContent).toBe('1 affaire sélectionnée')
		expect(screen.getByTestId('barre-selection')).toBeTruthy()
		expect(relire).toHaveBeenCalled()
	})

	it('le focus entre sur la première case en mode « ajouter »', async () => {
		monter(clientRpc().client)
		await ouvrirMenuBande('Gros comptes')
		await userEvent.click(ligne('Ajouter des affaires…'))
		await waitFor(() => expect(document.activeElement?.getAttribute('data-testid')).toBe('case-selection'))
		expect((document.activeElement as HTMLInputElement).disabled).toBe(false)
	})

	it('la barre est APRÈS le board et son emplacement dans le flux ; collée au bas de la fenêtre (`fixed`), non `sticky` (§7.6, constaté sur capture)', async () => {
		monter(clientRpc().client)
		await ouvrirSelection()
		const board = screen.getByTestId('board')
		const barre = screen.getByTestId('barre-selection')
		const emplacement = screen.getByTestId('emplacement-barre-selection')
		expect(board.compareDocumentPosition(emplacement) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
		expect(board.compareDocumentPosition(barre) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
		expect(barre.className).toContain('fixed')
		expect(barre.className).toContain('bottom-')
		expect(barre.className).not.toContain('sticky')
		expect(bande('l1')).toBeTruthy()
	})
})
