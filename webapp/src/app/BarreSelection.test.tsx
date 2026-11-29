// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : la barre du mode sélection
// @verifies docs/SPEC-couloirs.md §7.3 et §7.6 (« Le mode sélection » : région « Sélection d'affaires », le compte, le nom, « Créer le
//           couloir », « Ajouter N affaires au couloir X », « Sortir N affaires du couloir X », l'exclusivité dite avant le geste, le
//           couloir créé vide, le refus dit dans la barre) ; docs/DESIGN_SYSTEM.md §5.119 ; CLAUDE.md §22, §23

import { cleanup, render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { FournisseurRefus } from '../components/ui/RefusCommandes'
import type { CouloirBoard } from '../lib/couloirs'
import type { RefusCouloir } from '../lib/couloirs-ecriture'
import { BarreSelection, type ModeSelection } from './BarreSelection'

afterEach(cleanup)

/** Les guillemets français d'un texte encadrent leur contenu d'espaces INSÉCABLES (docs/DESIGN_SYSTEM.md §5.51). */
const nb = (texte: string): string => texte.replace(/« /g, '«\u00a0').replace(/ »/g, '\u00a0»')

const COULOIR: CouloirBoard = { id: 'l1', nom: 'À suivre', nature: 'manual', portee: 'channel', position: 1, replie: false, importe: false, nombreChannels: 1 }

function monter(mode: ModeSelection, extras: { nombre?: number; quittent?: number; enCours?: boolean; refus?: RefusCouloir | null; lecture?: boolean } = {}) {
	const onConfirmer = vi.fn()
	const onAnnuler = vi.fn()
	render(
		<FournisseurRefus valeur={extras.lecture === true ? { disabled: true } : {}}>
			<BarreSelection
				mode={mode}
				nombre={extras.nombre ?? 0}
				quittent={extras.quittent ?? 0}
				enCours={extras.enCours ?? false}
				refus={extras.refus ?? null}
				onConfirmer={onConfirmer}
				onAnnuler={onAnnuler}
			/>
		</FournisseurRefus>,
	)
	return { onConfirmer, onAnnuler }
}

describe('le compte et la région (§7.6)', () => {
	it.each([
		[0, 'Aucune affaire sélectionnée'],
		[1, '1 affaire sélectionnée'],
		[3, '3 affaires sélectionnées'],
	])('%i → « %s »', (nombre, texte) => {
		monter({ genre: 'creer' }, { nombre })
		expect(screen.getByRole('region', { name: 'Sélection d’affaires' })).toBeTruthy()
		expect(screen.getByRole('status', { name: '' }).textContent).toBe(texte)
	})

	it('dit que le glisser-déposer d’étape est suspendu', () => {
		monter({ genre: 'creer' })
		expect(screen.getByTestId('selection-glisser').textContent).toContain('suspendu')
	})
})

describe('« par sélection » (créer)', () => {
	it('le focus entre dans le champ « Nom » ; zéro affaire est permis et la barre le dit', () => {
		monter({ genre: 'creer' })
		expect(document.activeElement).toBe(screen.getByLabelText('Nom'))
		expect(screen.getByTestId('selection-vide').textContent).toBe('Le couloir sera créé vide.')
	})

	it('« Créer le couloir » reste éteint tant que le nom est blanc, puis envoie le nom rogné', async () => {
		const { onConfirmer } = monter({ genre: 'creer' }, { nombre: 2 })
		const creer = screen.getByRole('button', { name: 'Créer le couloir' })
		expect((creer as HTMLButtonElement).disabled).toBe(true)
		await userEvent.type(screen.getByLabelText('Nom'), '  Prioritaires ')
		expect((creer as HTMLButtonElement).disabled).toBe(false)
		await userEvent.click(creer)
		expect(onConfirmer).toHaveBeenCalledWith('Prioritaires')
	})

	it('Entrée dans le nom crée, comme le bouton', async () => {
		const { onConfirmer } = monter({ genre: 'creer' })
		await userEvent.type(screen.getByLabelText('Nom'), 'X{Enter}')
		expect(onConfirmer).toHaveBeenCalledWith('X')
	})

	it('le champ est borné à 60 caractères', () => {
		monter({ genre: 'creer' })
		expect(screen.getByLabelText('Nom').getAttribute('maxlength')).toBe('60')
	})
})

describe('« ajouter » et « sortir »', () => {
	it.each([
		[0, 'Ajouter au couloir « À suivre »'],
		[1, 'Ajouter 1 affaire au couloir « À suivre »'],
		[3, 'Ajouter 3 affaires au couloir « À suivre »'],
	])('ajouter : %i → « %s » (éteint à zéro)', (nombre, texte) => {
		monter({ genre: 'ajouter', couloir: COULOIR }, { nombre })
		const bouton = screen.getByTestId('selection-confirmer') as HTMLButtonElement
		expect(bouton.textContent).toBe(nb(texte))
		expect(bouton.disabled).toBe(nombre === 0)
	})

	it.each([
		[1, 'Sortir 1 affaire du couloir « À suivre »'],
		[4, 'Sortir 4 affaires du couloir « À suivre »'],
	])('sortir : %i → « %s »', (nombre, texte) => {
		monter({ genre: 'sortir', couloir: COULOIR }, { nombre })
		expect(screen.getByTestId('selection-confirmer').textContent).toBe(nb(texte))
	})

	it('confirmer sans nom (le couloir est déjà nommé)', async () => {
		const { onConfirmer } = monter({ genre: 'ajouter', couloir: COULOIR }, { nombre: 2 })
		await userEvent.click(screen.getByTestId('selection-confirmer'))
		expect(onConfirmer).toHaveBeenCalledWith(null)
	})

	it('ni champ « Nom » ni message « créé vide »', () => {
		monter({ genre: 'ajouter', couloir: COULOIR })
		expect(screen.queryByLabelText('Nom')).toBeNull()
		expect(screen.queryByTestId('selection-vide')).toBeNull()
	})
})

describe('l’exclusivité, dite avant le geste (§7.3)', () => {
	it.each([
		[1, '1 de ces affaires quittera son couloir actuel.'],
		[2, '2 de ces affaires quitteront leur couloir actuel.'],
	])('%i → « %s »', (quittent, texte) => {
		monter({ genre: 'ajouter', couloir: COULOIR }, { nombre: 3, quittent })
		expect(screen.getByTestId('selection-exclusivite').textContent).toBe(texte)
	})

	it('rien à dire quand aucune affaire ne quitte de couloir, ni en mode « sortir »', () => {
		monter({ genre: 'ajouter', couloir: COULOIR }, { nombre: 3, quittent: 0 })
		expect(screen.queryByTestId('selection-exclusivite')).toBeNull()
		cleanup()
		monter({ genre: 'sortir', couloir: COULOIR }, { nombre: 3, quittent: 2 })
		expect(screen.queryByTestId('selection-exclusivite')).toBeNull()
	})
})

describe('les refus, le droit, l’envoi en vol', () => {
	it('un refus se dit dans la barre, `role="alert"`, jamais le code de la base', () => {
		monter(
			{ genre: 'ajouter', couloir: COULOIR },
			{ nombre: 1, refus: { cle: 'lanes.error.selection', relire: true, garderSelection: true } },
		)
		const alerte = screen.getByRole('alert')
		expect(alerte.textContent).toContain('le board a changé')
		expect(alerte.textContent).not.toContain('placement_not_linked')
	})

	it('lecture seule : le bouton d’action est éteint', () => {
		monter({ genre: 'ajouter', couloir: COULOIR }, { nombre: 2, lecture: true })
		expect((screen.getByTestId('selection-confirmer') as HTMLButtonElement).disabled).toBe(true)
	})

	it('pendant l’envoi : tout est éteint, « Annuler » aussi', () => {
		monter({ genre: 'ajouter', couloir: COULOIR }, { nombre: 2, enCours: true })
		expect((screen.getByTestId('selection-confirmer') as HTMLButtonElement).disabled).toBe(true)
		expect((screen.getByTestId('selection-annuler') as HTMLButtonElement).disabled).toBe(true)
	})

	it('« Annuler » quitte le mode', async () => {
		const { onAnnuler } = monter({ genre: 'creer' })
		await userEvent.click(screen.getByTestId('selection-annuler'))
		expect(onAnnuler).toHaveBeenCalledTimes(1)
	})
})
