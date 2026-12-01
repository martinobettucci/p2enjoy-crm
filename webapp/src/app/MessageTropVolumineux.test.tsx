// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T2 : le bloc d'avertissement d'un message trop volumineux — un groupe nommé, la taille lisible, aucune commande ni corps
// @verifies docs/SPEC-mail-subsystem.md §38.7 ; docs/DESIGN_SYSTEM.md §5.120 (la forme), §5.95 ; CLAUDE.md §18 (le test échoue avant le code)

import { cleanup, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'
import { MessageTropVolumineux } from './MessageTropVolumineux'

afterEach(cleanup)

describe('le bloc d’avertissement d’un message trop volumineux (docs/DESIGN_SYSTEM.md §5.120)', () => {
	it('est un groupe nommé « Message trop volumineux »', () => {
		render(<MessageTropVolumineux tailleOctets={47_185_920} />)
		expect(screen.getByRole('group', { name: 'Message trop volumineux' })).toBeDefined()
	})

	it('dit la taille annoncée, lisible, et que seuls les en-têtes sont gardés', () => {
		render(<MessageTropVolumineux tailleOctets={47_185_920} />)
		const bloc = screen.getByTestId('message-trop-volumineux')
		expect(bloc.textContent).toContain('Ce message pèse 45 Mo')
		expect(bloc.textContent).toContain('seuls ses en-têtes le sont')
		expect(bloc.textContent).toContain('Ouvrez-le dans la boîte d’où il vient'.replace('’', "'"))
	})

	it('porte l’icône décorative et aucune commande : une consigne, pas un geste', () => {
		render(<MessageTropVolumineux tailleOctets={47_185_920} />)
		const bloc = screen.getByTestId('message-trop-volumineux')
		expect(bloc.querySelector('svg')?.getAttribute('aria-hidden')).toBe('true')
		expect(within(bloc).queryAllByRole('button')).toHaveLength(0)
		expect(within(bloc).queryAllByRole('link')).toHaveLength(0)
	})

	it('emploie les jetons de l’accent doux, comme l’avertissement de la pièce non analysée', () => {
		render(<MessageTropVolumineux tailleOctets={47_185_920} />)
		const classes = screen.getByTestId('message-trop-volumineux').className
		expect(classes).toContain('bg-accent-soft')
		expect(classes).toContain('text-accent-on-soft')
		expect(classes).toContain('rounded-lg')
	})
})
