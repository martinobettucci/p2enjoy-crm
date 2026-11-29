// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : le formulaire « par règle » d'un couloir — créer, modifier, aperçu, refus
// @verifies docs/SPEC-couloirs.md §7.2 et §7.6 (le formulaire : champs, portée, règle envoyée, règle vide refusée dès l'écran, aperçu relu à
//           chaque critère sauf recherche et « sans activité » validés par Entrée ou en quittant le champ, réponse périmée ignorée, échec
//           d'aperçu sans empêcher d'enregistrer, couloir importé, couloir manuel, envoi de ce qui a changé, refus sous le formulaire,
//           saisie conservée) ; §5.4 (`lane_create`, `lane_update`, `lane_rule_preview`) ; docs/DESIGN_SYSTEM.md §5.119 ;
//           CLAUDE.md §10 (le droit est celui de la base), §22, §23

import { act, cleanup, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { FournisseurRefus } from '../components/ui/RefusCommandes'
import type { EtapeBoard } from '../lib/board'
import type { CouloirBoard } from '../lib/couloirs'
import type { ClientCrm } from '../lib/supabase'
import { FormulaireCouloir, type ModeFormulaireCouloir } from './FormulaireCouloir'

afterEach(cleanup)

const ETAPES: readonly EtapeBoard[] = [
	{ id: '11111111-1111-4111-8111-111111111111', position: 1, libelle: 'Prospection', couleur: 'neutral', kind: 'open', seuilJours: 14, initiale: true, description: null },
	{ id: '22222222-2222-4222-8222-222222222222', position: 2, libelle: 'Négociation', couleur: 'accent', kind: 'open', seuilJours: 7, initiale: false, description: null },
]
const ETAPE_NEGO = '22222222-2222-4222-8222-222222222222'
const ETIQUETTE = '33333333-3333-4333-8333-333333333333'

type Reponse = { data?: unknown; error?: { message: string; code?: string; details?: string } | null }

type Config = {
	readonly tables?: Readonly<Record<string, unknown>>
	readonly rpc?: Readonly<Record<string, (args: Record<string, unknown>) => Reponse | Promise<Reponse>>>
}

/** Un client factice : `from(...)` est une chaîne qui rend la table configurée ; `rpc` est OBSERVÉ. */
function client(config: Config = {}) {
	const appels: { nom: string; args: Record<string, unknown> }[] = []
	const chaine = (table: string): unknown => {
		const donnees = config.tables?.[table] ?? []
		const resultat = { data: donnees, error: null, status: 200 }
		const unique = { data: Array.isArray(donnees) ? (donnees[0] ?? null) : donnees, error: null, status: 200 }
		const cible: object = {}
		const proxy: object = new Proxy(cible, {
			get: (_c, propriete) => {
				if (propriete === 'then') return (ok: (v: unknown) => unknown, ko: (e: unknown) => unknown) => Promise.resolve(resultat).then(ok, ko)
				if (propriete === 'maybeSingle') return () => Promise.resolve(unique)
				return () => proxy
			},
		})
		return proxy
	}
	const instance = {
		from: chaine,
		rpc: async (nom: string, args: Record<string, unknown>) => {
			appels.push({ nom, args })
			const reponse = (await config.rpc?.[nom]?.(args)) ?? { data: null }
			return { data: reponse.data ?? null, error: reponse.error ?? null, status: reponse.error ? 400 : 200 }
		},
	} as unknown as ClientCrm
	return { instance, appels }
}

const TABLES = {
	labels: [{ id: ETIQUETTE, name: 'Prioritaire', color: 'danger', archived_at: null }],
	workspaces: [{ id: 'ws-1', timezone: 'Europe/Paris' }],
	card_common_fields: [],
}

function monter(c: ClientCrm, extras: { mode?: ModeFormulaireCouloir; estAdmin?: boolean; lecture?: boolean } = {}) {
	const onTermine = vi.fn()
	const onAnnuler = vi.fn()
	const onRelire = vi.fn()
	render(
		<MemoryRouter>
			<FournisseurRefus valeur={extras.lecture === true ? { disabled: true } : {}}>
				<FormulaireCouloir
					mode={extras.mode ?? { genre: 'creer' }}
					client={c}
					idChannel="ch-1"
					idTrack="tr-1"
					idWorkspace="ws-1"
					etapes={ETAPES}
					estAdmin={extras.estAdmin ?? true}
					onTermine={onTermine}
					onAnnuler={onAnnuler}
					onRelire={onRelire}
				/>
			</FournisseurRefus>
		</MemoryRouter>,
	)
	return { onTermine, onAnnuler, onRelire }
}

const apercu = () => screen.getByTestId('couloir-apercu').textContent
const enregistrer = () => screen.getByTestId('enregistrer-couloir') as HTMLButtonElement

describe('l’ouverture', () => {
	it('le focus entre dans « Nom » ; les contrôles sont ceux de la vue liste (mêmes libellés)', async () => {
		const { instance } = client({ tables: TABLES })
		monter(instance)
		expect(document.activeElement).toBe(screen.getByLabelText('Nom'))
		expect(screen.getByLabelText('Étape')).toBeTruthy()
		expect(screen.getByLabelText('Rechercher une affaire')).toBeTruthy()
		expect(screen.getByLabelText('Sans activité depuis… jours')).toBeTruthy()
		expect(await screen.findByLabelText('Étiquette')).toBeTruthy()
		expect(within(screen.getByLabelText('Étape')).getAllByRole('option').map((o) => o.textContent)).toEqual(['Toutes les étapes', 'Prospection', 'Négociation'])
	})

	it('le champ « Nom » est borné à 60 caractères', () => {
		const { instance } = client({ tables: TABLES })
		monter(instance)
		expect(screen.getByLabelText('Nom').getAttribute('maxlength')).toBe('60')
	})

	it('l’étiquette n’est offerte que si l’espace en a', async () => {
		const { instance } = client({ tables: { ...TABLES, labels: [] } })
		monter(instance)
		await waitFor(() => expect(screen.getByTestId('couloir-apercu')).toBeTruthy())
		expect(screen.queryByLabelText('Étiquette')).toBeNull()
	})
})

describe('la règle vide est refusée dès l’écran (§7.6)', () => {
	it('le motif est visible, « Créer le couloir » reste éteint même avec un nom', async () => {
		const { instance } = client({ tables: TABLES })
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'Froides')
		expect(screen.getByTestId('couloir-regle-vide').textContent).toBe('Choisissez au moins un critère : une règle vide retiendrait toutes les affaires du channel.')
		expect(enregistrer().disabled).toBe(true)
	})

	it('un seul critère la lève', async () => {
		const { instance } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 4 }) } })
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'Froides')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		expect(screen.queryByTestId('couloir-regle-vide')).toBeNull()
		expect(enregistrer().disabled).toBe(false)
	})

	it('un nom blanc éteint aussi « Créer le couloir »', async () => {
		const { instance } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 4 }) } })
		monter(instance)
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.type(screen.getByLabelText('Nom'), '   ')
		expect(enregistrer().disabled).toBe(true)
	})
})

describe('« Sans activité depuis… jours » (bornes 1 à 3650)', () => {
	it.each(['0', '3651', '1,5', 'abc', '-2'])('« %s » est refusée sous son champ, et « Créer » s’éteint', async (saisie) => {
		const { instance } = client({ tables: TABLES })
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.type(screen.getByLabelText('Rechercher une affaire'), 'a{Enter}')
		await userEvent.type(screen.getByLabelText('Sans activité depuis… jours'), `${saisie}{Enter}`)
		expect(screen.getByTestId('couloir-inactif-erreur').textContent).toBe('Indiquez un nombre entier de 1 à 3 650.')
		expect(enregistrer().disabled).toBe(true)
	})

	it.each(['1', '3650'])('« %s » est acceptée', async (saisie) => {
		const { instance } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 0 }) } })
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.type(screen.getByLabelText('Sans activité depuis… jours'), `${saisie}{Enter}`)
		expect(screen.queryByTestId('couloir-inactif-erreur')).toBeNull()
		expect(enregistrer().disabled).toBe(false)
	})
})

describe('l’aperçu (§7.6)', () => {
	it('dit combien d’affaires de ce channel la règle retient, au singulier et au pluriel', async () => {
		let nombre = 7
		const { instance, appels } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: nombre }) } })
		monter(instance)
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await waitFor(() => expect(apercu()).toBe('Cette règle retient 7 affaires de ce channel.'))
		expect(appels.at(-1)).toEqual({ nom: 'lane_rule_preview', args: { p_channel: 'ch-1', p_rule: { step_id: ETAPE_NEGO } } })
		nombre = 1
		await userEvent.selectOptions(screen.getByLabelText('Étape'), '')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await waitFor(() => expect(apercu()).toBe('Cette règle retient 1 affaire de ce channel.'))
	})

	it('l’aperçu est relu à chaque changement de critère (étape, étiquette)', async () => {
		const { instance, appels } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 2 }) } })
		monter(instance)
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.selectOptions(await screen.findByLabelText('Étiquette'), ETIQUETTE)
		await waitFor(() => expect(appels.filter((a) => a.nom === 'lane_rule_preview')).toHaveLength(2))
		expect(appels.at(-1)?.args['p_rule']).toEqual({ step_id: ETAPE_NEGO, label_id: ETIQUETTE })
	})

	it('la recherche et « sans activité » ne le relisent PAS à chaque frappe : par Entrée ou en quittant le champ', async () => {
		const { instance, appels } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 3 }) } })
		monter(instance)
		const recherche = screen.getByLabelText('Rechercher une affaire')
		await userEvent.type(recherche, 'froid')
		expect(appels.filter((a) => a.nom === 'lane_rule_preview')).toHaveLength(0)
		await userEvent.keyboard('{Enter}')
		await waitFor(() => expect(appels.filter((a) => a.nom === 'lane_rule_preview')).toHaveLength(1))
		expect(appels.at(-1)?.args['p_rule']).toEqual({ search: 'froid' })
		// Quitter le champ « sans activité » valide aussi.
		await userEvent.type(screen.getByLabelText('Sans activité depuis… jours'), '90')
		expect(appels.filter((a) => a.nom === 'lane_rule_preview')).toHaveLength(1)
		await userEvent.tab()
		await waitFor(() => expect(appels.filter((a) => a.nom === 'lane_rule_preview')).toHaveLength(2))
		expect(appels.at(-1)?.args['p_rule']).toEqual({ search: 'froid', inactive_for_days: 90 })
	})

	it('Entrée dans la recherche n’envoie PAS le formulaire', async () => {
		const { instance, appels } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 3 }) } })
		const { onTermine } = monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.type(screen.getByLabelText('Rechercher une affaire'), 'a{Enter}')
		expect(onTermine).not.toHaveBeenCalled()
		expect(appels.some((a) => a.nom === 'lane_create')).toBe(false)
	})

	it('une réponse périmée est ignorée : seule la dernière demande s’affiche', async () => {
		const resolutions: ((r: Reponse) => void)[] = []
		const { instance } = client({
			tables: TABLES,
			rpc: { lane_rule_preview: () => new Promise<Reponse>((resoudre) => resolutions.push(resoudre)) },
		})
		monter(instance)
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.selectOptions(await screen.findByLabelText('Étiquette'), ETIQUETTE)
		await waitFor(() => expect(resolutions).toHaveLength(2))
		// La seconde (la plus récente) répond d'abord, la première (périmée) ensuite : elle ne doit pas écraser l'affichage.
		await act(async () => resolutions[1]?.({ data: 5 }))
		await act(async () => resolutions[0]?.({ data: 99 }))
		expect(apercu()).toBe('Cette règle retient 5 affaires de ce channel.')
	})

	it('un échec d’aperçu le dit sans empêcher d’enregistrer', async () => {
		const { instance } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ error: { message: 'invalid_rule' } }) } })
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await waitFor(() => expect(apercu()).toBe('L’aperçu n’a pas pu être calculé.'))
		expect(enregistrer().disabled).toBe(false)
	})

	it('en portée générale, ajoute que les autres channels auront leur propre effectif', async () => {
		const { instance } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 2 }) } })
		monter(instance)
		await userEvent.click(screen.getByTestId('portee-track'))
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await waitFor(() => expect(apercu()).toContain('Les autres channels qui l’importent auront leur propre effectif.'))
		expect(screen.getByText(/dans un channel d’un autre workflow, cette règle ne retiendra rien/)).toBeTruthy()
	})
})

describe('créer (§5.4 : `lane_create`)', () => {
	it('envoie la portée « Ce channel » par défaut, le nom rogné et la règle posée — rien d’autre', async () => {
		const { instance, appels } = client({
			tables: TABLES,
			rpc: { lane_rule_preview: () => ({ data: 2 }), lane_create: () => ({ data: 'nouveau' }) },
		})
		const { onTermine } = monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), '  Froides  ')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.type(screen.getByLabelText('Sans activité depuis… jours'), '180{Enter}')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(onTermine).toHaveBeenCalledWith({ genre: 'cree', nom: 'Froides' }))
		expect(appels.find((a) => a.nom === 'lane_create')?.args).toEqual({
			p_scope: 'channel',
			p_target: 'ch-1',
			p_kind: 'rule',
			p_name: 'Froides',
			p_rule: { step_id: ETAPE_NEGO, inactive_for_days: 180 },
		})
	})

	it('« Tout le track » vise le track, « Tout l’espace » l’espace', async () => {
		const { instance, appels } = client({
			tables: TABLES,
			rpc: { lane_rule_preview: () => ({ data: 2 }), lane_create: () => ({ data: 'nouveau' }) },
		})
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'Général')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.click(screen.getByTestId('portee-workspace'))
		await userEvent.click(enregistrer())
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_create')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_create')?.args).toMatchObject({ p_scope: 'workspace', p_target: 'ws-1' })
	})

	it('une personne qui n’administre pas l’espace ne peut pas choisir track ni espace (aide d’interface, la base refuse aussi)', () => {
		const { instance } = client({ tables: TABLES })
		monter(instance, { estAdmin: false })
		expect((screen.getByTestId('portee-channel') as HTMLInputElement).disabled).toBe(false)
		expect((screen.getByTestId('portee-track') as HTMLInputElement).disabled).toBe(true)
		expect((screen.getByTestId('portee-workspace') as HTMLInputElement).disabled).toBe(true)
		expect(screen.getByText('Réservé aux administrateurs de l’espace')).toBeTruthy()
	})

	it('pendant l’envoi, le bouton dit « Création… » et est éteint ; ni Annuler ni Échap n’agissent', async () => {
		let resoudre: (r: Reponse) => void = () => {}
		const { instance } = client({
			tables: TABLES,
			rpc: { lane_rule_preview: () => ({ data: 1 }), lane_create: () => new Promise<Reponse>((r) => (resoudre = r)) },
		})
		const { onAnnuler } = monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.click(enregistrer())
		expect(enregistrer().textContent).toBe('Création…')
		expect(enregistrer().disabled).toBe(true)
		await userEvent.keyboard('{Escape}')
		expect(onAnnuler).not.toHaveBeenCalled()
		await act(async () => resoudre({ data: 'id' }))
	})

	it('un refus s’écrit sous le formulaire en phrase, la saisie est conservée, le focus revient au nom', async () => {
		const { instance } = client({
			tables: TABLES,
			rpc: { lane_rule_preview: () => ({ data: 1 }), lane_create: () => ({ error: { message: 'lane_name_taken', code: '23505' } }) },
		})
		const { onTermine } = monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'Doublon')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.click(enregistrer())
		const refus = await screen.findByTestId('refus-couloir')
		expect(refus.textContent).toBe('Un couloir porte déjà ce nom.')
		expect(refus.getAttribute('role')).toBe('alert')
		expect(refus.textContent).not.toContain('lane_name_taken')
		expect((screen.getByLabelText('Nom') as HTMLInputElement).value).toBe('Doublon')
		expect((screen.getByLabelText('Étape') as HTMLSelectElement).value).toBe(ETAPE_NEGO)
		expect(document.activeElement).toBe(screen.getByLabelText('Nom'))
		expect(onTermine).not.toHaveBeenCalled()
		expect(enregistrer().textContent).toBe('Créer le couloir')
	})

	it('un refus de droit (42501) dit « Vous n’avez pas le droit de faire ce geste. »', async () => {
		const { instance } = client({
			tables: TABLES,
			rpc: { lane_rule_preview: () => ({ data: 1 }), lane_create: () => ({ error: { message: 'not_allowed', code: '42501' } }) },
		})
		monter(instance)
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		await userEvent.click(enregistrer())
		expect((await screen.findByTestId('refus-couloir')).textContent).toBe('Vous n’avez pas le droit de faire ce geste.')
	})

	it('Échap ferme comme « Annuler »', async () => {
		const { instance } = client({ tables: TABLES })
		const { onAnnuler } = monter(instance)
		await userEvent.keyboard('{Escape}')
		expect(onAnnuler).toHaveBeenCalledTimes(1)
		await userEvent.click(screen.getByTestId('annuler-couloir'))
		expect(onAnnuler).toHaveBeenCalledTimes(2)
	})

	it('lecture seule : « Créer le couloir » est éteint', async () => {
		const { instance } = client({ tables: TABLES, rpc: { lane_rule_preview: () => ({ data: 1 }) } })
		monter(instance, { lecture: true })
		await userEvent.type(screen.getByLabelText('Nom'), 'X')
		await userEvent.selectOptions(screen.getByLabelText('Étape'), ETAPE_NEGO)
		expect(enregistrer().disabled).toBe(true)
	})
})

const COULOIR_REGLE: CouloirBoard = { id: 'l1', nom: 'À relancer', nature: 'rule', portee: 'channel', position: 1, replie: false, importe: false, nombreChannels: 1 }

describe('modifier un couloir de règle (§7.6)', () => {
	const tables = { ...TABLES, lanes: [{ rule: { step_id: ETAPE_NEGO, inactive_for_days: 30 } }] }

	it('pré-remplit le nom et la règle enregistrée ; la portée est DITE, non éditable ; aucun changement : « Enregistrer » éteint', async () => {
		const { instance } = client({ tables, rpc: { lane_rule_preview: () => ({ data: 3 }) } })
		monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect((screen.getByLabelText('Étape') as HTMLSelectElement).value).toBe(ETAPE_NEGO))
		expect((screen.getByLabelText('Nom') as HTMLInputElement).value).toBe('À relancer')
		expect((screen.getByLabelText('Sans activité depuis… jours') as HTMLInputElement).value).toBe('30')
		expect(screen.getByTestId('portee-dite').textContent).toBe('Portée : Ce channel')
		expect(screen.queryByTestId('portee-track')).toBeNull()
		expect(enregistrer().textContent).toBe('Enregistrer')
		expect(enregistrer().disabled).toBe(true)
	})

	it('n’envoie que ce qui a changé : le nom seul, puis la règle seule', async () => {
		const { instance, appels } = client({ tables, rpc: { lane_rule_preview: () => ({ data: 3 }), lane_update: () => ({ data: null }) } })
		const { onTermine } = monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect((screen.getByLabelText('Étape') as HTMLSelectElement).value).toBe(ETAPE_NEGO))
		const nom = screen.getByLabelText('Nom')
		await userEvent.clear(nom)
		await userEvent.type(nom, 'Relancer vite')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(onTermine).toHaveBeenCalledWith({ genre: 'enregistre', nom: 'Relancer vite' }))
		expect(appels.find((a) => a.nom === 'lane_update')?.args).toEqual({ p_lane: 'l1', p_name: 'Relancer vite' })
	})

	it('une règle modifiée part, sans le nom inchangé', async () => {
		const { instance, appels } = client({ tables, rpc: { lane_rule_preview: () => ({ data: 3 }), lane_update: () => ({ data: null }) } })
		monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect((screen.getByLabelText('Étape') as HTMLSelectElement).value).toBe(ETAPE_NEGO))
		const jours = screen.getByLabelText('Sans activité depuis… jours')
		await userEvent.clear(jours)
		await userEvent.type(jours, '60{Enter}')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_update')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_update')?.args).toEqual({ p_lane: 'l1', p_rule: { step_id: ETAPE_NEGO, inactive_for_days: 60 } })
	})

	it('une règle enregistrée qu’on ne peut pas lire le dit, sans formulaire de règle', async () => {
		const c = {
			from: () => {
				throw new Error('réseau')
			},
			rpc: () => Promise.resolve({ data: null, error: null }),
		} as unknown as ClientCrm
		monter(c, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		expect((await screen.findByTestId('couloir-regle-illisible')).textContent).toContain('n’a pas pu être lue')
		expect(enregistrer().disabled).toBe(true)
	})

	it('« le couloir n’existe plus » demande de relire les couloirs', async () => {
		const { instance } = client({ tables, rpc: { lane_rule_preview: () => ({ data: 3 }), lane_update: () => ({ error: { message: 'lane_not_found' } }) } })
		const { onRelire } = monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect((screen.getByLabelText('Étape') as HTMLSelectElement).value).toBe(ETAPE_NEGO))
		const nom = screen.getByLabelText('Nom')
		await userEvent.type(nom, ' bis')
		await userEvent.click(enregistrer())
		expect((await screen.findByTestId('refus-couloir')).textContent).toBe('Ce couloir n’existe plus.')
		expect(onRelire).toHaveBeenCalledTimes(1)
	})
})

describe('modifier un couloir manuel ou un couloir importé', () => {
	it('un couloir manuel n’édite que son nom : aucun critère de règle, aucune lecture de règle', async () => {
		const { instance, appels } = client({ tables: TABLES, rpc: { lane_update: () => ({ data: null }) } })
		const manuel: CouloirBoard = { ...COULOIR_REGLE, id: 'm1', nom: 'À suivre', nature: 'manual' }
		const { onTermine } = monter(instance, { mode: { genre: 'modifier', couloir: manuel } })
		expect(screen.queryByLabelText('Étape')).toBeNull()
		expect(screen.queryByTestId('couloir-apercu')).toBeNull()
		expect(screen.queryByTestId('couloir-regle-vide')).toBeNull()
		const nom = screen.getByLabelText('Nom')
		await userEvent.clear(nom)
		await userEvent.type(nom, 'À suivre de près')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(onTermine).toHaveBeenCalled())
		expect(appels.find((a) => a.nom === 'lane_update')?.args).toEqual({ p_lane: 'm1', p_name: 'À suivre de près' })
		expect(appels.some((a) => a.nom === 'lane_rule_preview')).toBe(false)
	})

	it('un couloir importé dit en tête qu’il est utilisé par N channels : le modifier le modifie pour tous', async () => {
		const { instance } = client({ tables: { ...TABLES, lanes: [{ rule: { search: 'x' } }] }, rpc: { lane_rule_preview: () => ({ data: 1 }) } })
		const importe: CouloirBoard = { ...COULOIR_REGLE, portee: 'workspace', importe: true, nombreChannels: 3 }
		monter(instance, { mode: { genre: 'modifier', couloir: importe } })
		expect((await screen.findByTestId('couloir-partage')).textContent).toBe('Ce couloir est utilisé par 3 channels : le modifier le modifie pour tous.')
		expect(screen.getByTestId('portee-dite').textContent).toBe('Portée : Tout l’espace')
	})

	it('un seul channel : l’avertissement n’est pas écrit', async () => {
		const { instance } = client({ tables: { ...TABLES, lanes: [{ rule: { search: 'x' } }] }, rpc: { lane_rule_preview: () => ({ data: 1 }) } })
		const importe: CouloirBoard = { ...COULOIR_REGLE, portee: 'track', importe: true, nombreChannels: 1 }
		monter(instance, { mode: { genre: 'modifier', couloir: importe } })
		await waitFor(() => expect((screen.getByLabelText('Rechercher une affaire') as HTMLInputElement).value).toBe('x'))
		expect(screen.queryByTestId('couloir-partage')).toBeNull()
	})
})


// --- Modifier ne réécrit QUE ce que la personne a changé (revue de 7a, F2) --------------------------------------------------------------

describe('modifier : la règle stockée est gardée, seul ce que le formulaire a changé est envoyé (F2)', () => {
	const CHAMP_SECTEUR = {
		id: 'c1',
		key: 'secteur',
		label: 'Secteur',
		type: 'select',
		options: { choices: [{ key: 'btp', label: 'BTP' }, { key: 'sante', label: 'Santé' }] },
		help_text: null,
		position: 1,
		archived_at: null,
		is_listed: true,
	}
	const avecRegle = (rule: unknown, champs: readonly unknown[] = [CHAMP_SECTEUR]) => ({ ...TABLES, lanes: [{ rule }], card_common_fields: champs })

	it('une règle SANS fuseau (posée par l’API ou le connecteur) : ouvrir « Modifier » ne la change pas, « Enregistrer » reste éteint', async () => {
		const { instance } = client({ tables: avecRegle({ common_fields: { secteur: { any_of: ['btp'] } } }), rpc: { lane_rule_preview: () => ({ data: 2 }) } })
		monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect(screen.getByTestId('couloir-ouvrir-filtres-communs').textContent).toContain('(1)'))
		expect(enregistrer().disabled).toBe(true)
	})

	it('une règle SANS fuseau : changer le nom n’envoie que le nom — jamais un `time_zone` que la personne n’a pas demandé', async () => {
		const { instance, appels } = client({ tables: avecRegle({ common_fields: { secteur: { any_of: ['btp'] } } }), rpc: { lane_rule_preview: () => ({ data: 2 }), lane_update: () => ({ data: null }) } })
		const { onTermine } = monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect(screen.getByTestId('couloir-ouvrir-filtres-communs').textContent).toContain('(1)'))
		const nom = screen.getByLabelText('Nom')
		await userEvent.clear(nom)
		await userEvent.type(nom, 'Renommé')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(onTermine).toHaveBeenCalled())
		expect(appels.find((a) => a.nom === 'lane_update')?.args).toEqual({ p_lane: 'l1', p_name: 'Renommé' })
	})

	it('un fuseau STOCKÉ qui n’est pas celui de l’espace est gardé quand on change un autre critère', async () => {
		const stockee = { search: 'x', common_fields: { secteur: { any_of: ['btp'] } }, time_zone: 'America/Montreal' }
		const { instance, appels } = client({ tables: avecRegle(stockee), rpc: { lane_rule_preview: () => ({ data: 2 }), lane_update: () => ({ data: null }) } })
		monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect((screen.getByLabelText('Rechercher une affaire') as HTMLInputElement).value).toBe('x'))
		const recherche = screen.getByLabelText('Rechercher une affaire')
		await userEvent.clear(recherche)
		await userEvent.type(recherche, 'y{Enter}')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_update')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_update')?.args).toEqual({
			p_lane: 'l1',
			p_rule: { search: 'y', common_fields: { secteur: { any_of: ['btp'] } }, time_zone: 'America/Montreal' },
		})
	})

	it('un filtre sur un champ qui n’est plus proposé (archivé) n’est pas supprimé en silence', async () => {
		const stockee = { search: 'x', common_fields: { archive: { contains: 'Lyon' }, secteur: { any_of: ['btp'] } }, time_zone: 'Europe/Paris' }
		const { instance, appels } = client({ tables: avecRegle(stockee), rpc: { lane_rule_preview: () => ({ data: 2 }), lane_update: () => ({ data: null }) } })
		monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		await waitFor(() => expect((screen.getByLabelText('Rechercher une affaire') as HTMLInputElement).value).toBe('x'))
		const recherche = screen.getByLabelText('Rechercher une affaire')
		await userEvent.clear(recherche)
		await userEvent.type(recherche, 'y{Enter}')
		await userEvent.click(enregistrer())
		await waitFor(() => expect(appels.some((a) => a.nom === 'lane_update')).toBe(true))
		expect(appels.find((a) => a.nom === 'lane_update')?.args).toEqual({ p_lane: 'l1', p_rule: { ...stockee, search: 'y' } })
	})
})


// --- Les états d'erreur ne sont pas muets (revue de 7a, F3) ---------------------------------------------------------------------------------

describe('une lecture qui échoue le dit, avec « Réessayer » (F3)', () => {
	it('étiquettes ou champs de l’affaire illisibles : un message, et « Réessayer » relit', async () => {
		let essai = 0
		const instance = {
			from: (table: string) => {
				const reponse = () => ({ data: table === 'labels' && essai > 0 ? TABLES.labels : [], error: table === 'labels' && essai === 0 ? { message: 'panne', code: '500' } : null, status: table === 'labels' && essai === 0 ? 503 : 200 })
				const proxy: object = new Proxy({}, { get: (_c, p) => (p === 'then' ? (ok: (v: unknown) => unknown) => Promise.resolve(reponse()).then(ok) : p === 'maybeSingle' ? () => Promise.resolve({ data: null, error: null }) : () => proxy) })
				return proxy
			},
			rpc: () => Promise.resolve({ data: null, error: null, status: 200 }),
		} as unknown as ClientCrm
		monter(instance)
		expect((await screen.findByTestId('couloir-lectures-echec')).textContent).toContain('n’ont pas pu être lus')
		expect(screen.queryByLabelText('Étiquette')).toBeNull()
		essai = 1
		await userEvent.click(screen.getByTestId('couloir-lectures-reessayer'))
		expect(await screen.findByLabelText('Étiquette')).toBeTruthy()
		expect(screen.queryByTestId('couloir-lectures-echec')).toBeNull()
	})

	it('la règle enregistrée illisible : « Réessayer » la relit et rend le formulaire', async () => {
		let essai = 0
		const instance = {
			from: (table: string) => {
				const proxy: object = new Proxy({}, {
					get: (_c, p) =>
						p === 'then'
							? (ok: (v: unknown) => unknown) => Promise.resolve({ data: table === 'lanes' ? [] : [], error: null, status: 200 }).then(ok)
							: p === 'maybeSingle'
								? () => (essai === 0 ? Promise.resolve({ data: null, error: { message: 'panne', code: '500' } }) : Promise.resolve({ data: { rule: { search: 'x' } }, error: null }))
								: () => proxy,
				})
				return proxy
			},
			rpc: () => Promise.resolve({ data: 1, error: null, status: 200 }),
		} as unknown as ClientCrm
		monter(instance, { mode: { genre: 'modifier', couloir: COULOIR_REGLE } })
		expect(await screen.findByTestId('couloir-regle-illisible')).toBeTruthy()
		essai = 1
		await userEvent.click(screen.getByTestId('couloir-regle-reessayer'))
		await waitFor(() => expect((screen.getByLabelText('Rechercher une affaire') as HTMLInputElement).value).toBe('x'))
		expect(screen.queryByTestId('couloir-regle-illisible')).toBeNull()
	})
})
