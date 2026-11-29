// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : le panneau de menu des couloirs, au clavier et à la souris
// @verifies docs/SPEC-couloirs.md §7.6 (« Formes de surface » : `role="menu"`, `menuitem`, `aria-haspopup`, `aria-expanded`, `aria-controls` ;
//           Entrée, Espace ou ↓ ouvre et porte le focus sur la première ligne active ; ↑ ↓ Début Fin ; Échap referme et rend le focus ;
//           Tab referme ; un clic hors du panneau le referme ; une ligne éteinte reste dans le menu, `aria-disabled`, le motif en tête)
//           ; docs/DESIGN_SYSTEM.md §5.113, §5.119 ; CLAUDE.md §22 (accessibilité clavier)

import { cleanup, render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { MenuCouloirs, type LigneMenuCouloirs } from './MenuCouloirs'

afterEach(cleanup)

function monter(lignes: readonly LigneMenuCouloirs[], extras: { motif?: string | null; idMotifPage?: string } = {}) {
	return render(
		<div>
			<MenuCouloirs
				idBouton="bouton-menu"
				testId="menu"
				libelleBouton="Couloirs"
				titrePanneau="Couloirs du board"
				contenuBouton={<span>Couloirs</span>}
				classeBouton="bouton"
				lignes={lignes}
				{...extras}
			/>
			<button type="button">Après</button>
		</div>,
	)
}

const ligne = (cle: string, partiel: Partial<LigneMenuCouloirs> = {}): LigneMenuCouloirs => ({
	cle,
	libelle: `Ligne ${cle}`,
	onChoisir: () => {},
	...partiel,
})

describe('le bouton et le panneau (§7.6, §5.113)', () => {
	it('le bouton annonce un menu : `aria-haspopup`, `aria-expanded`, `aria-controls`', async () => {
		monter([ligne('a')])
		const bouton = screen.getByRole('button', { name: 'Couloirs' })
		expect(bouton.getAttribute('aria-haspopup')).toBe('menu')
		expect(bouton.getAttribute('aria-expanded')).toBe('false')
		await userEvent.click(bouton)
		expect(bouton.getAttribute('aria-expanded')).toBe('true')
		const panneau = screen.getByRole('menu', { name: 'Couloirs du board' })
		expect(bouton.getAttribute('aria-controls')).toBe(panneau.id)
		expect(screen.getAllByRole('menuitem')).toHaveLength(1)
	})

	it('Entrée ouvre et porte le focus sur la première ligne ACTIVE', async () => {
		monter([ligne('a', { eteinte: true }), ligne('b'), ligne('c')])
		screen.getByRole('button', { name: 'Couloirs' }).focus()
		await userEvent.keyboard('{Enter}')
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne b' }))
	})

	it('↓ sur le bouton ouvre le menu', async () => {
		monter([ligne('a'), ligne('b')])
		screen.getByRole('button', { name: 'Couloirs' }).focus()
		await userEvent.keyboard('{ArrowDown}')
		expect(screen.getByRole('menu')).toBeTruthy()
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne a' }))
	})

	it('toutes éteintes : le focus entre sur la première ligne, que la personne peut lire', async () => {
		monter([ligne('a', { eteinte: true }), ligne('b', { eteinte: true })], { motif: 'Lecture seule.' })
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne a' }))
	})
})

describe('parcourir et refermer au clavier', () => {
	it('↑ ↓ parcourent et bouclent ; Début et Fin vont aux extrémités', async () => {
		monter([ligne('a'), ligne('b'), ligne('c')])
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		await userEvent.keyboard('{ArrowDown}')
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne b' }))
		await userEvent.keyboard('{End}')
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne c' }))
		await userEvent.keyboard('{ArrowDown}')
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne a' }))
		await userEvent.keyboard('{ArrowUp}')
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne c' }))
		await userEvent.keyboard('{Home}')
		expect(document.activeElement).toBe(screen.getByRole('menuitem', { name: 'Ligne a' }))
	})

	it('Échap referme et rend le focus au bouton', async () => {
		monter([ligne('a')])
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		await userEvent.keyboard('{Escape}')
		expect(screen.queryByRole('menu')).toBeNull()
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Couloirs' }))
	})

	it('Tab referme et laisse le focus suivre', async () => {
		monter([ligne('a')])
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		await userEvent.tab()
		expect(screen.queryByRole('menu')).toBeNull()
	})

	it('un clic hors du panneau le referme', async () => {
		monter([ligne('a')])
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		await userEvent.click(screen.getByRole('button', { name: 'Après' }))
		expect(screen.queryByRole('menu')).toBeNull()
	})
})

describe('les lignes', () => {
	it('choisir une ligne active l’exécute, referme le menu et rend le focus au bouton', async () => {
		const choisir = vi.fn()
		monter([ligne('a', { onChoisir: choisir })])
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		await userEvent.click(screen.getByRole('menuitem', { name: 'Ligne a' }))
		expect(choisir).toHaveBeenCalledTimes(1)
		expect(screen.queryByRole('menu')).toBeNull()
		expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Couloirs' }))
	})

	it('une ligne éteinte reste dans le menu, `aria-disabled`, et ne fait rien ; le motif est en tête du panneau', async () => {
		const choisir = vi.fn()
		monter([ligne('a', { eteinte: true, onChoisir: choisir })], { motif: 'Vous consultez ce channel.' })
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		const eteinte = screen.getByRole('menuitem', { name: 'Ligne a' })
		expect(eteinte.getAttribute('aria-disabled')).toBe('true')
		expect(screen.getByTestId('menu-motif').textContent).toBe('Vous consultez ce channel.')
		expect(eteinte.getAttribute('aria-describedby')).toBe(screen.getByTestId('menu-motif').id)
		await userEvent.click(eteinte)
		await userEvent.keyboard('{Enter}')
		expect(choisir).not.toHaveBeenCalled()
		expect(screen.getByRole('menu')).toBeTruthy()
	})

	it('sans motif propre, une ligne éteinte renvoie au motif de la page', async () => {
		monter([ligne('a', { eteinte: true })], { idMotifPage: 'motif-page' })
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		expect(screen.getByRole('menuitem', { name: 'Ligne a' }).getAttribute('aria-describedby')).toBe('motif-page')
	})

	it('le menu ne change pas de forme selon le rôle : les lignes éteintes restent présentes', async () => {
		monter([ligne('a'), ligne('b', { eteinte: true }), ligne('c', { eteinte: true })])
		await userEvent.click(screen.getByRole('button', { name: 'Couloirs' }))
		expect(screen.getAllByRole('menuitem').map((l) => l.textContent)).toEqual(['Ligne a', 'Ligne b', 'Ligne c'])
	})
})
