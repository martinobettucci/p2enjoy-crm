// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : l'import d'un couloir de track ou d'espace dans un channel
// @verifies docs/SPEC-couloirs.md §7.4 et §7.6 (« L'import » : la liste, nature, portée, « Utilisé dans N channels », « Importer » un geste par
//           ligne, le conflit écrit sous la ligne avec N, l'état vide, le chargement, l'échec de lecture) ; §5.4 (`lane_import_candidates`,
//           `lane_import`, `lane_import_conflict`) ; docs/DESIGN_SYSTEM.md §5.119 ; CLAUDE.md §10 (la base décide), §22

import { cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { FournisseurRefus } from '../components/ui/RefusCommandes'
import type { ClientCrm } from '../lib/supabase'
import { ImportCouloir } from './ImportCouloir'

afterEach(cleanup)

type Reponse = { data?: unknown; error?: { message: string; code?: string; details?: string } | null }

function client(gestionnaires: Readonly<Record<string, (args: Record<string, unknown>) => Reponse>>) {
	const appels: { nom: string; args: Record<string, unknown> }[] = []
	const instance = {
		rpc: (nom: string, args: Record<string, unknown>) => {
			appels.push({ nom, args })
			const reponse = gestionnaires[nom]?.(args) ?? { data: null }
			return Promise.resolve({ data: reponse.data ?? null, error: reponse.error ?? null, status: reponse.error ? 400 : 200 })
		},
	} as unknown as ClientCrm
	return { instance, appels }
}

const CANDIDATS = [
	{ lane_id: 'l-b', name: 'Tout l’espace froid', kind: 'rule', scope: 'workspace', channel_count: 3 },
	{ lane_id: 'l-a', name: 'À rappeler', kind: 'manual', scope: 'track', channel_count: 1 },
	{ lane_id: 'l-z', name: 'Zéro channel', kind: 'rule', scope: 'track', channel_count: 0 },
]

function monter(c: ClientCrm, extras: { lecture?: boolean } = {}) {
	const onImporte = vi.fn()
	const onFermer = vi.fn()
	const onRelire = vi.fn()
	render(
		<FournisseurRefus valeur={extras.lecture === true ? { disabled: true } : {}}>
			<ImportCouloir client={c} idChannel="ch-1" onImporte={onImporte} onFermer={onFermer} onRelire={onRelire} />
		</FournisseurRefus>,
	)
	return { onImporte, onFermer, onRelire }
}

describe('la liste (§7.4, §7.6)', () => {
	it('un squelette pendant la lecture, puis une ligne par couloir : nom, nature, portée et « Utilisé dans N channels »', async () => {
		const { instance } = client({ lane_import_candidates: () => ({ data: CANDIDATS }) })
		monter(instance)
		expect(screen.getByTestId('squelette')).toBeTruthy()
		const lignes = await screen.findAllByTestId('ligne-import-couloir')
		// Triées par nom : « À rappeler », « Tout l’espace froid », « Zéro channel ».
		expect(lignes.map((l) => within(l).getByText(/rappeler|froid|Zéro/).textContent)).toEqual(['À rappeler', 'Tout l’espace froid', 'Zéro channel'])
		// Un couloir que ce channel n'importe pas encore et qu'aucun autre n'emploie le dit : jamais « 0 channels ».
		expect(lignes[2]?.textContent).toContain('Utilisé dans aucun channel')
		expect(lignes[0]?.textContent).toContain('Par sélection')
		expect(lignes[0]?.textContent).toContain('Du track')
		expect(lignes[0]?.textContent).toContain('Utilisé dans 1 channel')
		expect(lignes[1]?.textContent).toContain('Par règle')
		expect(lignes[1]?.textContent).toContain('De l’espace')
		expect(lignes[1]?.textContent).toContain('Utilisé dans 3 channels')
	})

	it('ne montre jamais un nom de channel : seulement le nombre (§5.4)', async () => {
		const { instance } = client({ lane_import_candidates: () => ({ data: CANDIDATS }) })
		monter(instance)
		await screen.findAllByTestId('ligne-import-couloir')
		expect(screen.getByTestId('import-couloir').textContent).not.toMatch(/Refonte|Maintenance|Checklists/)
	})

	it('le focus entre sur la première ligne « Importer »', async () => {
		const { instance } = client({ lane_import_candidates: () => ({ data: CANDIDATS }) })
		monter(instance)
		await screen.findAllByTestId('ligne-import-couloir')
		await waitFor(() => expect(document.activeElement).toBe(screen.getAllByTestId('importer-couloir')[0]))
	})

	it('l’état vide dit pourquoi, et le focus va sur « Fermer »', async () => {
		const { instance } = client({ lane_import_candidates: () => ({ data: [] }) })
		monter(instance)
		expect((await screen.findByTestId('import-couloir-vide')).textContent).toContain('Aucun couloir à importer')
		await waitFor(() => expect(document.activeElement).toBe(screen.getByTestId('fermer-import-couloir')))
	})

	it('un échec de lecture se dit, avec « Réessayer » qui relit', async () => {
		let passe = 0
		const { instance, appels } = client({
			lane_import_candidates: () => (++passe === 1 ? { error: { message: 'channel_not_found' } } : { data: CANDIDATS }),
		})
		monter(instance)
		expect((await screen.findByTestId('import-couloir-echec')).textContent).toContain('n’ont pas pu être lus')
		await userEvent.click(screen.getByTestId('import-couloir-reessayer'))
		expect(await screen.findAllByTestId('ligne-import-couloir')).toHaveLength(3)
		expect(appels.filter((a) => a.nom === 'lane_import_candidates')).toHaveLength(2)
	})
})

describe('importer : un geste par ligne', () => {
	it('« Importer » exécute `lane_import` pour ce channel et ce couloir, puis le dit', async () => {
		const { instance, appels } = client({ lane_import_candidates: () => ({ data: CANDIDATS }), lane_import: () => ({ data: null }) })
		const { onImporte } = monter(instance)
		await screen.findAllByTestId('ligne-import-couloir')
		await userEvent.click(screen.getByRole('button', { name: 'Importer le couloir « Tout l’espace froid »' }))
		expect(appels.find((a) => a.nom === 'lane_import')?.args).toEqual({ p_channel: 'ch-1', p_lane: 'l-b' })
		await waitFor(() => expect(onImporte).toHaveBeenCalledWith('Tout l’espace froid'))
	})

	it('un conflit laisse le panneau ouvert et écrit sous la ligne le nombre d’affaires en conflit', async () => {
		const { instance } = client({
			lane_import_candidates: () => ({ data: CANDIDATS }),
			lane_import: () => ({ error: { message: 'lane_import_conflict', code: '22023', details: '2' } }),
		})
		const { onImporte, onFermer } = monter(instance)
		await screen.findAllByTestId('ligne-import-couloir')
		await userEvent.click(screen.getAllByTestId('importer-couloir')[0] as HTMLElement)
		const refus = await screen.findByTestId('refus-import-couloir')
		expect(refus.textContent).toBe('2 de ses affaires sont déjà dans un autre couloir manuel de ce channel : l’import est refusé.')
		expect(refus.closest('[data-candidat]')?.getAttribute('data-candidat')).toBe('l-a')
		expect(onImporte).not.toHaveBeenCalled()
		expect(onFermer).not.toHaveBeenCalled()
		expect(screen.getByTestId('import-couloir')).toBeTruthy()
	})

	it('« déjà lié » demande une relecture des couloirs et de la liste', async () => {
		let passes = 0
		const { instance } = client({
			lane_import_candidates: () => ({ data: ++passes === 1 ? CANDIDATS : [CANDIDATS[1]] }),
			lane_import: () => ({ error: { message: 'lane_already_linked' } }),
		})
		const { onRelire } = monter(instance)
		await screen.findAllByTestId('ligne-import-couloir')
		await userEvent.click(screen.getAllByTestId('importer-couloir')[0] as HTMLElement)
		await waitFor(() => expect(onRelire).toHaveBeenCalledTimes(1))
		await waitFor(() => expect(screen.getAllByTestId('ligne-import-couloir')).toHaveLength(1))
	})

	it('lecture seule : « Importer » est éteint (la base refuserait de toute façon)', async () => {
		const { instance } = client({ lane_import_candidates: () => ({ data: CANDIDATS }) })
		monter(instance, { lecture: true })
		await screen.findAllByTestId('ligne-import-couloir')
		for (const bouton of screen.getAllByTestId('importer-couloir')) expect((bouton as HTMLButtonElement).disabled).toBe(true)
	})
})

describe('fermer', () => {
	it('Échap referme le panneau, comme « Fermer »', async () => {
		const { instance } = client({ lane_import_candidates: () => ({ data: CANDIDATS }) })
		const { onFermer } = monter(instance)
		await screen.findAllByTestId('ligne-import-couloir')
		await userEvent.keyboard('{Escape}')
		expect(onFermer).toHaveBeenCalledTimes(1)
		await userEvent.click(screen.getByTestId('fermer-import-couloir'))
		expect(onFermer).toHaveBeenCalledTimes(2)
	})
})
