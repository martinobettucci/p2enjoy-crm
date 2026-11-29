// @verifies CRM-130 (docs/BACKLOG.md) — tranche T3 : la logique des gestes de l'écran sur les couloirs (règle depuis le formulaire,
//           bornes, règle vide, `p_after` d'un déplacement, effectif d'exclusivité, refus traduits, appels de la base)
// @verifies docs/SPEC-couloirs.md §5.4 (signatures et refus), §7.6 (formulaire par règle, réordonner, exclusivité, refus traduits) ;
//           docs/DESIGN_SYSTEM.md §5.119 ; CLAUDE.md §10 (aucun droit décidé par ce module : la base tranche), §23 (textes)

import { describe, expect, it, vi } from 'vitest'
import type { ChampDeclarable } from './administration-workflows'
import type { ContenuCouloirs, CouloirBoard } from './couloirs'
import {
	INACTIVITE_MAX,
	INACTIVITE_MIN,
	SAISIE_VIDE,
	apercuRegle,
	creerCouloir,
	deplacementDescendre,
	deplacementMonter,
	effectifExclusivite,
	importerCouloir,
	lireCandidatsImport,
	lireInactivite,
	lireRegle,
	lireRegleEnregistree,
	modifierCouloir,
	placerAffaires,
	communsModifies,
	regleDepuisSaisie,
	regleEstVide,
	regleModifiee,
	reglesEgales,
	reordonnerCouloir,
	retirerCouloir,
	saisieDepuisRegle,
	sortirAffaires,
	supprimerCouloir,
	traduireRefus,
} from './couloirs-ecriture'
import type { ClientCrm } from './supabase'

const ETAPE = '11111111-1111-4111-8111-111111111111'
const ETIQUETTE = '22222222-2222-4222-8222-222222222222'
const FUSEAU = 'Europe/Paris'

const CHAMPS: readonly ChampDeclarable[] = [
	{
		id: 'c1',
		key: 'secteur',
		label: 'Secteur',
		type: 'select',
		options: { choices: [{ key: 'btp', label: 'BTP' }] },
		help_text: null,
		position: 1,
		archived_at: null,
	},
]

describe('« Sans activité depuis… jours » (§7.6 : un entier de 1 à 3650, vide = sans critère)', () => {
	it('les bornes 0, 1, 3650 et 3651', () => {
		expect(lireInactivite('0')).toEqual({ statut: 'illisible' })
		expect(lireInactivite(String(INACTIVITE_MIN))).toEqual({ statut: 'ok', jours: 1 })
		expect(lireInactivite(String(INACTIVITE_MAX))).toEqual({ statut: 'ok', jours: 3650 })
		expect(lireInactivite('3651')).toEqual({ statut: 'illisible' })
	})

	it('vide ou blanc : sans critère ; décimal, négatif, texte : illisible', () => {
		expect(lireInactivite('')).toEqual({ statut: 'vide' })
		expect(lireInactivite('   ')).toEqual({ statut: 'vide' })
		for (const mauvaise of ['1,5', '1.5', '-3', 'abc', '12 jours', '1e3']) expect(lireInactivite(mauvaise)).toEqual({ statut: 'illisible' })
	})
})

describe('la règle envoyée par le formulaire (§7.6 : seulement les clés posées)', () => {
	it('une saisie vide donne une règle vide, que le formulaire refuse', () => {
		const regle = regleDepuisSaisie(SAISIE_VIDE, CHAMPS, FUSEAU)
		expect(regle).toEqual({})
		expect(regleEstVide(regle)).toBe(true)
	})

	it('chaque critère pose sa clé, la recherche est rognée, et rien de plus', () => {
		const regle = regleDepuisSaisie({ ...SAISIE_VIDE, etape: ETAPE, etiquette: ETIQUETTE, recherche: '  froid  ', inactif: '180' }, CHAMPS, FUSEAU)
		expect(regle).toEqual({ step_id: ETAPE, label_id: ETIQUETTE, search: 'froid', inactive_for_days: 180 })
		expect(regleEstVide(regle)).toBe(false)
	})

	it('le fuseau de l’espace n’est envoyé QUE si des champs de l’affaire filtrent', () => {
		expect(regleDepuisSaisie({ ...SAISIE_VIDE, recherche: 'x' }, CHAMPS, FUSEAU)).not.toHaveProperty('time_zone')
		const avec = regleDepuisSaisie({ ...SAISIE_VIDE, communs: { secteur: 'btp' } }, CHAMPS, FUSEAU)
		expect(avec).toEqual({ common_fields: { secteur: { any_of: ['btp'] } }, time_zone: FUSEAU })
	})

	it('une inactivité illisible n’est pas envoyée (le formulaire la refuse avant)', () => {
		expect(regleDepuisSaisie({ ...SAISIE_VIDE, recherche: 'x', inactif: '9999' }, CHAMPS, FUSEAU)).toEqual({ search: 'x' })
	})

	it('une règle qui ne porte que « sans activité » n’est pas vide', () => {
		expect(regleEstVide({ inactive_for_days: 30 })).toBe(false)
	})
})

describe('relire une règle enregistrée, et la rendre au formulaire', () => {
	it('ignore ce qui n’est pas une clé posée ou n’est pas bien formé', () => {
		expect(lireRegle({ step_id: 'pas-un-uuid', label_id: ETIQUETTE, search: '   ', inactive_for_days: 5000, bidon: 1 })).toEqual({ label_id: ETIQUETTE })
		expect(lireRegle(null)).toEqual({})
		expect(lireRegle([1])).toEqual({})
		expect(lireRegle({ inactive_for_days: 2.5 })).toEqual({})
	})

	it('l’aller-retour règle → saisie → règle garde le sens', () => {
		const regle = { step_id: ETAPE, search: 'x', inactive_for_days: 90, common_fields: { secteur: { any_of: ['btp'] } }, time_zone: FUSEAU }
		const saisie = saisieDepuisRegle(lireRegle(regle))
		expect(saisie).toMatchObject({ etape: ETAPE, recherche: 'x', inactif: '90', communs: { secteur: 'btp' } })
		expect(reglesEgales(regleDepuisSaisie(saisie, CHAMPS, FUSEAU), regle)).toBe(true)
	})

	it('deux règles égales le sont quel que soit l’ordre de leurs clés', () => {
		expect(reglesEgales({ step_id: ETAPE, search: 'x' }, { search: 'x', step_id: ETAPE })).toBe(true)
		expect(reglesEgales({ search: 'x' }, { search: 'y' })).toBe(false)
	})
})

const couloir = (id: string, position: number, nature: 'rule' | 'manual' = 'rule'): CouloirBoard => ({
	id,
	nom: id,
	nature,
	portee: 'channel',
	position,
	replie: false,
	importe: false,
	nombreChannels: 1,
})

describe('réordonner (§7.6 : `p_after` d’un déplacement, aux extrémités)', () => {
	const trois = [couloir('a', 1), couloir('b', 2), couloir('c', 3), couloir('d', 4)]

	it('monter le deuxième le met en tête (`p_after` nul)', () => {
		expect(deplacementMonter(trois, 'b')).toEqual({ possible: true, apres: null, rang: 1, total: 4 })
	})

	it('monter le troisième le place juste avant son voisin du dessus : `p_after` est le couloir deux rangs plus haut', () => {
		expect(deplacementMonter(trois, 'c')).toEqual({ possible: true, apres: 'a', rang: 2, total: 4 })
	})

	it('le premier ne monte pas ; un inconnu non plus', () => {
		expect(deplacementMonter(trois, 'a')).toEqual({ possible: false })
		expect(deplacementMonter(trois, 'zzz')).toEqual({ possible: false })
	})

	it('descendre place le couloir juste après son voisin du dessous', () => {
		expect(deplacementDescendre(trois, 'a')).toEqual({ possible: true, apres: 'b', rang: 2, total: 4 })
		expect(deplacementDescendre(trois, 'c')).toEqual({ possible: true, apres: 'd', rang: 4, total: 4 })
	})

	it('le dernier ne descend pas ; un inconnu non plus', () => {
		expect(deplacementDescendre(trois, 'd')).toEqual({ possible: false })
		expect(deplacementDescendre(trois, 'zzz')).toEqual({ possible: false })
	})

	it('l’ordre est celui des positions, pas celui du tableau reçu', () => {
		const melange = [couloir('c', 3), couloir('a', 1), couloir('b', 2)]
		expect(deplacementMonter(melange, 'b')).toEqual({ possible: true, apres: null, rang: 1, total: 3 })
	})
})

describe('l’effectif d’exclusivité (§7.3, §7.6)', () => {
	const contenu: ContenuCouloirs = {
		couloirs: [couloir('manuel-1', 1, 'manual'), couloir('manuel-2', 2, 'manual'), couloir('auto', 3, 'rule')],
		affectation: new Map([
			['p1', 'manuel-1'],
			['p2', 'manuel-1'],
			['p3', 'manuel-2'],
			['p4', 'auto'],
			['p5', null],
		]),
	}

	it('compte les cartes dont le couloir courant est UN AUTRE couloir manuel', () => {
		expect(effectifExclusivite(['p1', 'p2', 'p3'], contenu, 'manuel-2')).toBe(2)
	})

	it('ne compte ni un couloir automatique, ni hors couloir : le manuel prime, ils ne quittent aucun couloir manuel', () => {
		expect(effectifExclusivite(['p4', 'p5'], contenu, 'manuel-1')).toBe(0)
	})

	it('une carte déjà dans la cible n’est pas comptée ; un rattachement inconnu non plus', () => {
		expect(effectifExclusivite(['p1', 'inconnu'], contenu, 'manuel-1')).toBe(0)
	})

	it('une création n’a pas de cible : toute carte d’un couloir manuel le quitte', () => {
		expect(effectifExclusivite(['p1', 'p3', 'p4'], contenu, null)).toBe(2)
	})
})

describe('les refus de la base, traduits (§7.6 : jamais le code brut)', () => {
	it.each([
		[{ message: 'lane_name_taken', code: '23505' }, 'lanes.error.nomPris', false],
		[{ message: 'invalid_rule', code: '22023' }, 'lanes.error.regle', false],
		[{ message: 'not_allowed', code: '42501' }, 'lanes.error.droit', false],
		[{ message: 'permission denied for table lanes', code: '42501' }, 'lanes.error.droit', false],
		[{ message: 'lane_not_found' }, 'lanes.error.introuvable', true],
		[{ message: 'lane_already_linked' }, 'lanes.error.dejaLie', true],
		[{ message: 'placement_not_linked' }, 'lanes.error.selection', true],
		[{ message: 'placement_not_in_channel' }, 'lanes.error.selection', true],
		[{ message: 'not_manual' }, 'lanes.error.selection', true],
		[{ message: 'quelque chose d’inattendu' }, 'lanes.error.autre', false],
		[null, 'lanes.error.autre', false],
	] as const)('%j → %s (relire : %s)', (erreur, cle, relire) => {
		const refus = traduireRefus(erreur)
		expect(refus.cle).toBe(cle)
		expect(refus.relire).toBe(relire)
	})

	it('le conflit d’import porte le nombre du détail, au singulier et au pluriel', () => {
		expect(traduireRefus({ message: 'lane_import_conflict', details: '3' })).toMatchObject({ cle: 'lanes.error.conflit.other', valeurs: { n: '3' } })
		expect(traduireRefus({ message: 'lane_import_conflict', details: '1' })).toMatchObject({ cle: 'lanes.error.conflit.one', valeurs: { n: '1' } })
	})

	it('un détail illisible n’invente pas un nombre', () => {
		expect(traduireRefus({ message: 'lane_import_conflict', details: 'peut-être' })).toMatchObject({ valeurs: { n: '0' } })
	})

	it('une sélection refusée pour son état est conservée ; un couloir disparu ne l’est pas', () => {
		expect(traduireRefus({ message: 'not_manual' }).garderSelection).toBe(true)
		expect(traduireRefus({ message: 'lane_not_found' }).garderSelection).toBe(false)
	})
})

// --- Les écritures : ce que la base reçoit ---------------------------------------------------------------------------------------

type Appel = { readonly nom: string; readonly args: unknown }

function clientRpc(reponse: { data?: unknown; error?: { message: string; code?: string; details?: string } | null } = {}): { client: ClientCrm; appels: Appel[] } {
	const appels: Appel[] = []
	const client = {
		rpc: vi.fn((nom: string, args: unknown) => {
			appels.push({ nom, args })
			return Promise.resolve({ data: reponse.data ?? null, error: reponse.error ?? null, status: reponse.error ? 400 : 200 })
		}),
	} as unknown as ClientCrm
	return { client, appels }
}

describe('créer un couloir (`lane_create`, §5.4)', () => {
	it('un couloir par règle : la portée, la cible, la nature, le nom et la règle', async () => {
		const { client, appels } = clientRpc({ data: 'nouveau-id' })
		const issue = await creerCouloir(client, { portee: 'channel', cible: 'ch1', nature: 'rule', nom: 'Froides', regle: { inactive_for_days: 180 } })
		expect(issue).toEqual({ statut: 'ok', valeur: 'nouveau-id' })
		expect(appels).toEqual([
			{ nom: 'lane_create', args: { p_scope: 'channel', p_target: 'ch1', p_kind: 'rule', p_name: 'Froides', p_rule: { inactive_for_days: 180 } } },
		])
	})

	it('un couloir par sélection : aucun `p_rule`, les rattachements en `p_placements`', async () => {
		const { client, appels } = clientRpc({ data: 'id' })
		await creerCouloir(client, { portee: 'channel', cible: 'ch1', nature: 'manual', nom: 'À suivre', rattachements: ['p1', 'p2'] })
		expect(appels[0]?.args).toEqual({ p_scope: 'channel', p_target: 'ch1', p_kind: 'manual', p_name: 'À suivre', p_placements: ['p1', 'p2'] })
	})

	it('un refus de la base devient une phrase, la saisie n’est pas perdue par ce module', async () => {
		const { client } = clientRpc({ error: { message: 'lane_name_taken', code: '23505' } })
		const issue = await creerCouloir(client, { portee: 'channel', cible: 'ch1', nature: 'manual', nom: 'Doublon' })
		expect(issue).toMatchObject({ statut: 'refus', refus: { cle: 'lanes.error.nomPris' } })
	})

	it('une panne de transport est un refus « autre », jamais une exception', async () => {
		const client = { rpc: () => Promise.reject(new Error('réseau coupé')) } as unknown as ClientCrm
		const issue = await creerCouloir(client, { portee: 'channel', cible: 'ch1', nature: 'manual', nom: 'X' })
		expect(issue).toMatchObject({ statut: 'refus', refus: { cle: 'lanes.error.autre' } })
	})
})

describe('modifier, supprimer, importer, retirer, réordonner', () => {
	it('modifier n’envoie que ce qui a changé', async () => {
		const { client, appels } = clientRpc()
		await modifierCouloir(client, 'l1', { nom: 'Nouveau nom' })
		await modifierCouloir(client, 'l1', { regle: { search: 'x' } })
		expect(appels).toEqual([
			{ nom: 'lane_update', args: { p_lane: 'l1', p_name: 'Nouveau nom' } },
			{ nom: 'lane_update', args: { p_lane: 'l1', p_rule: { search: 'x' } } },
		])
	})

	it('supprimer, importer et retirer nomment leurs arguments', async () => {
		const { client, appels } = clientRpc()
		await supprimerCouloir(client, 'l1')
		await importerCouloir(client, 'ch1', 'l2')
		await retirerCouloir(client, 'ch1', 'l3')
		expect(appels).toEqual([
			{ nom: 'lane_delete', args: { p_lane: 'l1' } },
			{ nom: 'lane_import', args: { p_channel: 'ch1', p_lane: 'l2' } },
			{ nom: 'lane_unlink', args: { p_channel: 'ch1', p_lane: 'l3' } },
		])
	})

	it('réordonner : `p_after` est absent en tête, présent sinon', async () => {
		const { client, appels } = clientRpc()
		await reordonnerCouloir(client, 'ch1', 'l1', null)
		await reordonnerCouloir(client, 'ch1', 'l1', 'l0')
		expect(appels).toEqual([
			{ nom: 'lane_reorder', args: { p_channel: 'ch1', p_lane: 'l1' } },
			{ nom: 'lane_reorder', args: { p_channel: 'ch1', p_lane: 'l1', p_after: 'l0' } },
		])
	})

	it('un import en conflit rend le nombre d’affaires du détail', async () => {
		const { client } = clientRpc({ error: { message: 'lane_import_conflict', code: '22023', details: '2' } })
		expect(await importerCouloir(client, 'ch1', 'l2')).toMatchObject({
			statut: 'refus',
			refus: { cle: 'lanes.error.conflit.other', valeurs: { n: '2' }, relire: false },
		})
	})
})

describe('ajouter et sortir des affaires, aperçu (§5.4)', () => {
	it('placer rend le nombre posé ; sortir ne nomme aucun couloir', async () => {
		const { client, appels } = clientRpc({ data: 3 })
		expect(await placerAffaires(client, 'l1', ['p1', 'p2', 'p3'])).toEqual({ statut: 'ok', valeur: 3 })
		expect(await sortirAffaires(client, ['p1'])).toEqual({ statut: 'ok', valeur: 3 })
		expect(appels).toEqual([
			{ nom: 'lane_place', args: { p_lane: 'l1', p_placements: ['p1', 'p2', 'p3'] } },
			{ nom: 'lane_unplace', args: { p_placements: ['p1'] } },
		])
	})

	it('une sélection que la base refuse (`placement_not_linked`) est à relire, et conservée', async () => {
		const { client } = clientRpc({ error: { message: 'placement_not_linked' } })
		expect(await placerAffaires(client, 'l1', ['p1'])).toMatchObject({ statut: 'refus', refus: { cle: 'lanes.error.selection', relire: true, garderSelection: true } })
	})

	it('l’aperçu rend le nombre de rattachements de ce channel', async () => {
		const { client, appels } = clientRpc({ data: 7 })
		expect(await apercuRegle(client, 'ch1', { search: 'x' })).toEqual({ statut: 'ok', valeur: 7 })
		expect(appels[0]).toEqual({ nom: 'lane_rule_preview', args: { p_channel: 'ch1', p_rule: { search: 'x' } } })
	})
})

describe('les couloirs à importer (`lane_import_candidates`)', () => {
	it('lit, trie par nom, et écarte une ligne dont la forme n’est pas reconnue', async () => {
		const { client } = clientRpc({
			data: [
				{ lane_id: 'b', name: 'Zèbre', kind: 'manual', scope: 'workspace', channel_count: 4 },
				{ lane_id: 'a', name: 'Alpha', kind: 'rule', scope: 'track', channel_count: 1 },
				{ lane_id: 'x', name: 'Étrange', kind: 'inconnu', scope: 'track', channel_count: 1 },
				{ lane_id: 'y', name: 'Canal', kind: 'rule', scope: 'channel', channel_count: 1 },
			],
		})
		const issue = await lireCandidatsImport(client, 'ch1')
		expect(issue).toEqual({
			statut: 'ok',
			valeur: [
				{ id: 'a', nom: 'Alpha', nature: 'rule', portee: 'track', nombreChannels: 1 },
				{ id: 'b', nom: 'Zèbre', nature: 'manual', portee: 'workspace', nombreChannels: 4 },
			],
		})
	})

	it('un refus (channel illisible) est rendu comme tel, jamais comme « aucun couloir »', async () => {
		const { client } = clientRpc({ error: { message: 'channel_not_found' } })
		expect(await lireCandidatsImport(client, 'ch1')).toMatchObject({ statut: 'refus' })
	})
})

describe('la règle enregistrée d’un couloir (lue sous la RLS)', () => {
	function clientTable(ligne: unknown, erreur: { message: string } | null = null): ClientCrm {
		return {
			from: () => ({ select: () => ({ eq: () => ({ maybeSingle: () => Promise.resolve({ data: ligne, error: erreur, status: 200 }) }) }) }),
		} as unknown as ClientCrm
	}

	it('rend la règle relue', async () => {
		expect(await lireRegleEnregistree(clientTable({ rule: { inactive_for_days: 30 } }), 'l1')).toEqual({ statut: 'ok', valeur: { inactive_for_days: 30 } })
	})

	it('un couloir qu’on ne lit plus est `lane_not_found`, jamais une règle vide', async () => {
		expect(await lireRegleEnregistree(clientTable(null), 'l1')).toMatchObject({ statut: 'refus', refus: { cle: 'lanes.error.introuvable' } })
	})
})


describe('modifier : la règle enregistrée est gardée, seul ce qui change est réécrit (revue de 7a, F2)', () => {
	const STOCKEE = { search: 'x', inactive_for_days: 30, common_fields: { secteur: { any_of: ['btp'] }, archive: { contains: 'Lyon' } }, time_zone: 'America/Montreal' }

	it('sans changement, la règle est rendue À L’IDENTIQUE — fuseau stocké, filtre d’un champ archivé compris', () => {
		const regle = regleModifiee(STOCKEE, saisieDepuisRegle(STOCKEE), CHAMPS, FUSEAU)
		expect(reglesEgales(regle, STOCKEE)).toBe(true)
	})

	it('une règle sans fuseau n’en reçoit pas tant que ses filtres de champ ne changent pas', () => {
		const sansFuseau = { common_fields: { secteur: { any_of: ['btp'] } } }
		expect(regleModifiee(sansFuseau, saisieDepuisRegle(sansFuseau), CHAMPS, FUSEAU)).toEqual(sansFuseau)
	})

	it('changer un critère ne touche pas aux autres : le fuseau stocké reste, celui de l’espace n’est PAS substitué', () => {
		const saisie = { ...saisieDepuisRegle(STOCKEE), recherche: 'y' }
		expect(regleModifiee(STOCKEE, saisie, CHAMPS, FUSEAU)).toEqual({ ...STOCKEE, search: 'y' })
	})

	it('vider un critère le retire de la règle', () => {
		const saisie = { ...saisieDepuisRegle(STOCKEE), recherche: '', inactif: '' }
		expect(regleModifiee(STOCKEE, saisie, CHAMPS, FUSEAU)).toEqual({ common_fields: STOCKEE.common_fields, time_zone: 'America/Montreal' })
	})

	it('changer les filtres de champ garde ceux d’un champ que le formulaire ne propose plus', () => {
		// Le filtre « secteur » est levé par la personne ; « archive » (un champ archivé, que le panneau ne propose plus) reste.
		const saisie = { ...saisieDepuisRegle(STOCKEE), communs: { archive: 'Lyon' } }
		const regle = regleModifiee(STOCKEE, saisie, CHAMPS, FUSEAU)
		expect(regle.common_fields).toEqual({ archive: { contains: 'Lyon' } })
		expect(regle.time_zone).toBe('America/Montreal')
		expect(communsModifies(STOCKEE, saisie)).toBe(true)
	})

	it('des filtres de champ nouveaux sur une règle sans fuseau reçoivent celui de l’espace — et jamais « vide »', () => {
		const sans = { search: 'x' }
		const saisie = { ...saisieDepuisRegle(sans), communs: { secteur: 'btp' } }
		expect(regleModifiee(sans, saisie, CHAMPS, FUSEAU)).toEqual({ search: 'x', common_fields: { secteur: { any_of: ['btp'] } }, time_zone: FUSEAU })
		expect(regleModifiee(sans, saisie, CHAMPS, null)).toEqual({ search: 'x', common_fields: { secteur: { any_of: ['btp'] } } })
	})
})
