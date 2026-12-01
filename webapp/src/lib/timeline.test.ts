// @verifies CRM-112 (docs/BACKLOG.md) tranche T3.d — le détail d'une valeur commune (docs/DESIGN_SYSTEM.md §5.89)
// @verifies CRM-111 (docs/BACKLOG.md) T7.4 — `attached` et `detached` nommés et rangés (docs/DESIGN_SYSTEM.md §5.84)
// @verifies CRM-069 (docs/BACKLOG.md) — tranche T2 : la pose et le retrait d'une étiquette rangés dans la famille « Champs » (docs/SPEC-etiquettes-digest.md §2.2)
// @verifies CRM-162 (docs/BACKLOG.md) — tranche T2 : `track_moved` nommé, rangé dans « Organisation », son détail lu dans le
//           `payload` (docs/SPEC-deplacement-track.md §10 ; docs/DESIGN_SYSTEM.md §5.112)
// @verifies CRM-138 (docs/BACKLOG.md) — tranche T3 : `mail_deleted` et `mail_restored` nommés, rangés dans « Discussion »,
//           leur détail lu (docs/DESIGN_SYSTEM.md §5.102 ; docs/SPEC-mail-subsystem.md §29.1)
// @verifies CRM-144 (docs/BACKLOG.md) — tranche T3 : `mail_cancelled` nommé, rangé dans « Discussion », son détail lu
//           dans le `payload` (docs/DESIGN_SYSTEM.md §5.98 ; docs/SPEC-mail-subsystem.md §28.3)
// @verifies CRM-044 (docs/BACKLOG.md) — fusion du fil, familles, filtres et résolution des libellés
// @verifies CRM-062 (docs/BACKLOG.md) — tranche 3b : le vocabulaire à quatorze et le détail d'une
//           relance (docs/SPEC-relances.md §10.3.1 ; docs/INCONSISTENCY_REPORT.md INC-207)
// @verifies CRM-022 (docs/BACKLOG.md) — acteur embarqué et auteur nommé
// @verifies docs/SPEC-cards.md §14.4 (les dix types), §14.6 (payloads, aucun libellé),
//           §14.10 (une requête par source, fusion en mémoire, ordre total)
// @verifies docs/DESIGN_SYSTEM.md §5.11 (timeline unifiée, cinq familles, compte de la source)
// @verifies docs/JOURNAL.md décisions 204 (`clock_timestamp()`), 209 (fusion à la lecture)
// @verifies CRM-067 (docs/BACKLOG.md) — tranche T2 : la troisième source, rangée à `occurred_at`, et la sixième famille
//           « Activités » (docs/SPEC-activites.md §4 ; docs/DESIGN_SYSTEM.md §5.63 ; docs/JOURNAL.md décision 651)
// @verifies CRM-044 (docs/BACKLOG.md) — tranche INC-301 : le nom d'une étape est celui du board, surcharge comprise
//           (docs/SPEC-cards.md §14.10 ; docs/INCONSISTENCY_REPORT.md INC-301 ; docs/JOURNAL.md décision 693)
//
// Ces tests portent sur la LOGIQUE, sans navigateur : c'est ce que la séparation du module rend
// possible. Le rendu est éprouvé par `webapp/src/app/PanneauTimeline.test.tsx`.

import { describe, expect, it } from 'vitest'
import { projeterActivites, type ActiviteLue } from './activites'
import type { CommentaireAffiche } from './commentaires'
import {
	COLONNES_EVENEMENT,
	FAMILLE_PAR_TYPE,
	FAMILLES,
	TYPES_EVENEMENT,
	compterParFamille,
	familleDe,
	familleDeLigne,
	filtrer,
	fusionnerFil,
	lireEtapesWorkflow,
	projeterEvenements,
	resoudreDetail,
	type EvenementLu,
	type Famille,
	type LigneEvenement,
} from './timeline'
import type { ClientCrm } from './supabase'

function evenement(partiel: Partial<EvenementLu> & { id: string }): EvenementLu {
	return {
		card_id: 'card-1',
		type: 'created',
		actor_id: null,
		payload: {},
		created_at: '2026-08-05T10:00:00.000Z',
		acteur: null,
		...partiel,
	}
}

function commentaire(partiel: Partial<CommentaireAffiche> & { id: string }): CommentaireAffiche {
	return {
		auteurId: 'profil-1',
		auteur: null,
		corps: 'Une parole.',
		creeLe: '2026-08-05T10:00:00.000Z',
		modifieLe: null,
		supprime: false,
		retireParModeration: false,
		...partiel,
	}
}

describe('la requête émise', () => {
	// `workspace_id` n'est pas demandée : une dénormalisation que l'écran n'affiche pas. Une
	// requête ne rapporte que ce que l'écran montre.
	it('embarque le profil de l’acteur et omet les dénormalisations invisibles', () => {
		expect(COLONNES_EVENEMENT).toContain('acteur:profiles!card_events_actor_id_fkey')
		expect(COLONNES_EVENEMENT).not.toContain('workspace_id')
	})
})

describe('les familles (docs/DESIGN_SYSTEM.md §5.11)', () => {
	// RÉVISÉ PAR `CRM-057`, ET L'ASSERTION AVAIT BIEN JOUÉ. Elle figeait « dix types, quatre
	// familles » et est devenue rouge à l'arrivée du onzième : `mail_received`. Elle est révisée,
	// non retirée — les cinq familles sont désormais toutes portées.
	//
	// RÉVISÉE À NOUVEAU PAR `CRM-081`, tranche 2 a : `snoozed` et `woken` portent le vocabulaire de
	// l'écran à TREIZE (docs/SPEC-cards.md §16.11.5). Le compte est révisé avec son motif écrit
	// ici, jamais retiré (décision 51) : c'est un arbitrage, non une régression. Les cinq familles
	// restent cinq, et c'est précisément ce que cette assertion garde.
	//
	// RÉVISÉE UNE TROISIÈME FOIS PAR `CRM-062` tranche 3b, ET ELLE A JOUÉ EXACTEMENT COMME ATTENDU.
	// `stalled` porte le vocabulaire de l'écran à QUATORZE (docs/SPEC-relances.md §10.3.1). Le type
	// existait EN BASE depuis la migration `0054` sans être nommé ici, et le fil le rendait
	// « Événement » (INC-207) : cette assertion est devenue rouge à la ligne près où il fallait
	// qu'elle le devienne. Sixième évolution du vocabulaire, et aucune valeur n'a jamais été
	// retirée. Les cinq familles restent cinq.
	//
	// RÉVISÉE UNE QUATRIÈME FOIS PAR `CRM-060` tranche 5, ET ELLE A JOUÉ ENCORE UNE FOIS. Les trois
	// gestes de rattachement d'un contact — `contact_linked`, `contact_unlinked`,
	// `contact_role_changed` — portent le vocabulaire de l'écran à DIX-HUIT
	// (docs/SPEC-contacts.md §19.5). Cette fois le type n'a PAS vécu en base avant d'être nommé
	// ici : la migration `0061`, la table de familles, les libellés et la présentation sont du même
	// changement, et c'est l'assertion ci-dessous qui a exigé qu'ils le soient. Septième évolution
	// du vocabulaire, aucune valeur jamais retirée, et les cinq familles restent cinq.
	// RÉVISÉE PAR `CRM-068` T3a (décision 51) : `checklist_checked` et `checklist_unchecked`, écrits par la migration
	// `0125`, portent le vocabulaire à VINGT-ET-UN, rangés dans « Champs » (décision 748, Q2) ; aucune famille nouvelle.
	// RÉVISÉE PAR `CRM-144` T3 (décision 51) : `mail_cancelled`, écrit par la migration `0176`, porte le vocabulaire à
	// VINGT-SIX, rangé dans « Discussion » avec les autres gestes de courrier ; aucune famille nouvelle.
	// RÉVISÉE PAR `CRM-138` T3 (décision 51) : `mail_deleted` et `mail_restored`, écrits par la migration `0180`, portent le
	// vocabulaire à VINGT-HUIT, rangés dans « Discussion » ; aucune famille nouvelle.
	it('range les vingt-neuf types livrés dans exactement cinq familles d’événements', () => {
		// RÉVISÉE PAR `CRM-162` T2 (décision 51) : `track_moved`, écrit par `public.move_track` (migrations 0197, 0198),
		// famille « Organisation », avec l'écran qui fait le geste (docs/DESIGN_SYSTEM.md §5.112).
		// RÉVISÉE PAR `CRM-111` T7.4 (décision 51) : `attached` et `detached`, écrits par la migration `0148`, famille
		// « Organisation », avec l'écran qui fait les deux gestes (docs/DESIGN_SYSTEM.md §5.84).
		// RÉVISÉE PAR `CRM-069` T2 (décision 51) : `label_added` et `label_removed`, famille « Champs »
		// (docs/SPEC-etiquettes-digest.md §2.2).
		// RÉVISÉE, NON RETIRÉE (mécanisme de la décision 51) — DIX-NEUVIÈME type, `mail_unclassified`,
		// livré par `CRM-055` tranche 2 (§16.5.3). Le compte est le garde-fou : il rougit à chaque
		// extension et force à ranger le type neuf plutôt qu'à le laisser tomber sur le repli.
		expect(TYPES_EVENEMENT).toHaveLength(29)
		expect(FAMILLE_PAR_TYPE.track_moved).toBe('organisation')
		expect(FAMILLE_PAR_TYPE.attached).toBe('organisation')
		expect(FAMILLE_PAR_TYPE.detached).toBe('organisation')
		expect(FAMILLE_PAR_TYPE.label_added).toBe('champs')
		expect(FAMILLE_PAR_TYPE.label_removed).toBe('champs')
		const familles = new Set(TYPES_EVENEMENT.map((type) => familleDe(type)))
		expect([...familles].sort()).toEqual(['champs', 'cycle', 'discussion', 'etapes', 'organisation'])
		expect(TYPES_EVENEMENT).toContain('channel_changed')
		expect(TYPES_EVENEMENT).toContain('workflow_changed')
		expect(familleDe('channel_changed')).toBe('organisation')
		expect(familleDe('workflow_changed')).toBe('organisation')
		// LA FAMILLE DE `stalled` EST ASSÉRÉE SUR LA TABLE, ET NON SUR LA FONCTION — et cette
		// correction vient du HARNAIS, pas de la lecture.
		//
		// La première écriture assérait `familleDe('stalled') === 'cycle'` en affirmant dans son
		// commentaire que retirer la ligne de `FAMILLE_PAR_TYPE` ferait rougir. C'était FAUX, et
		// `scripts/verify-relances.sh` l'a mesuré : sa dégradation D-E retire la ligne, le repli
		// documenté rend `cycle` à son tour, et la suite restait VERTE. Une preuve qui interroge une
		// fonction dont le repli donne le même résultat ne mesure rien.
		//
		// L'assertion porte donc sur l'existence de la CLÉ dans la table, seule façon de distinguer
		// une valeur ÉCRITE d'une valeur obtenue par défaut (§10.3.1).
		expect(TYPES_EVENEMENT).toContain('stalled')
		expect(Object.hasOwn(FAMILLE_PAR_TYPE, 'stalled')).toBe(true)
		expect(FAMILLE_PAR_TYPE.stalled).toBe('cycle')
		// LES TROIS GESTES DE RATTACHEMENT SONT ASSÉRÉS SUR LA TABLE, pour le motif exact de
		// `stalled` juste au-dessus : le repli rendrait `cycle` et une assertion sur `familleDe`
		// ne distinguerait pas une valeur écrite d'une valeur obtenue par défaut. Ici le repli
		// donnerait même une famille FAUSSE — `cycle` au lieu d'`organisation` —, ce qu'aucune
		// preuve interrogeant la seule fonction ne verrait.
		for (const type of ['contact_linked', 'contact_unlinked', 'contact_role_changed'] as const) {
			expect(TYPES_EVENEMENT).toContain(type)
			expect(Object.hasOwn(FAMILLE_PAR_TYPE, type), `${type} n'est pas ÉCRIT dans la table`).toBe(
				true,
			)
			expect(FAMILLE_PAR_TYPE[type]).toBe('organisation')
		}
		// `mail_sent` EST ASSÉRÉ SUR LA TABLE, comme les trois ci-dessus : INC-220 a vécu cinq
		// unités en base sans être nommé ici, et le repli le rangeait silencieusement en `cycle`
		// alors qu'il appartient à la discussion.
		expect(TYPES_EVENEMENT).toContain('mail_sent')
		expect(Object.hasOwn(FAMILLE_PAR_TYPE, 'mail_sent')).toBe(true)
		expect(FAMILLE_PAR_TYPE.mail_sent).toBe('discussion')
		// `mail_unclassified` EST ASSÉRÉ SUR LA TABLE, pour la même raison : il est écrit en base par
		// la migration `0070`, et le repli l'aurait rangé en `cycle` alors qu'il ne se lit qu'avec
		// le `mail_received` qui le précède dans le fil.
		expect(TYPES_EVENEMENT).toContain('mail_unclassified')
		expect(Object.hasOwn(FAMILLE_PAR_TYPE, 'mail_unclassified')).toBe(true)
		expect(FAMILLE_PAR_TYPE.mail_unclassified).toBe('discussion')
		// LA TABLE COUVRE LES DIX-NEUF TYPES, sans exception : un type ajouté demain sans y être
		// rangé retomberait sur le repli, et c'est précisément l'oubli d'INC-207 qui se répéterait.
		for (const type of TYPES_EVENEMENT) {
			expect(Object.hasOwn(FAMILLE_PAR_TYPE, type), `${type} n'est rangé nulle part`).toBe(true)
		}
	})

	// RÉVISÉE ELLE AUSSI : la discussion n'était portée par aucun TYPE — seuls les commentaires y
	// tombaient. `CRM-057` y range le courrier reçu, parce qu'un message est une parole et non un
	// fait de cycle de vie (docs/SPEC-mail-subsystem.md §18.6). La famille reste unique.
	// RÉVISÉE : la discussion porte les DEUX sens du courrier depuis INC-220. `mail_sent` existait
	// en base depuis la migration `0030` et n'était nommé nulle part côté écran ; les ranger
	// différemment ferait disparaître la moitié d'une conversation quand l'utilisateur filtre.
	// RÉVISÉE UNE TROISIÈME FOIS, et toujours pas retirée : `CRM-055` tranche 2 y range le DÉPART
	// d'un message (§16.5.3). L'arrivée, l'envoi et le départ répondent à la même question — « que
	// s'est-il dit sur cette affaire ? » —, et séparer le départ de l'arrivée couperait en deux
	// l'histoire d'un même message dès que l'utilisateur filtre sur « Discussion ».
	// SIX FAMILLES DEPUIS `CRM-067` (décision 648, docs/DESIGN_SYSTEM.md §5.63) : « Activités » suit « Discussion », et
	// AUCUN type d'événement n'y est rangé — elle ne compte que la troisième source, les activités consignées.
	// RÉVISÉE PAR `CRM-144` T3 : QUATRE gestes de courrier — l'annulation d'un envoi (`mail_cancelled`) est une parole
	// retenue de la même conversation (docs/DESIGN_SYSTEM.md §5.98).
	// RÉVISÉE PAR `CRM-138` T3 : SIX gestes de courrier — l'effacement et la restauration d'un message sont de la même
	// conversation (docs/DESIGN_SYSTEM.md §5.102).
	it('déclare six familles, dont la discussion que les SIX gestes de courrier portent', () => {
		expect([...FAMILLES]).toEqual(['discussion', 'activites', 'etapes', 'champs', 'organisation', 'cycle'])
		expect(TYPES_EVENEMENT.filter((type) => familleDe(type) === 'activites')).toEqual([])
		expect(TYPES_EVENEMENT.filter((type) => familleDe(type) === 'discussion')).toEqual([
			'mail_received',
			'mail_sent',
			'mail_unclassified',
			'mail_cancelled',
			'mail_deleted',
			'mail_restored',
		])
	})

	it('`CRM-138` : le détail d’un message effacé ou restauré est son objet, lu dans l’événement', () => {
		const contexte = { etapes: new Map(), champs: new Map() } as unknown as Parameters<typeof resoudreDetail>[1]
		for (const type of ['mail_deleted', 'mail_restored'] as const) {
			const ligne = {
				genre: 'evenement',
				type,
				payload: { message_id: '00000000-0000-4000-8000-000000000002', subject: 'Devis signé' },
			} as unknown as Parameters<typeof resoudreDetail>[0]
			expect(resoudreDetail(ligne, contexte)).toEqual({ detail: 'Devis signé' })
			const sansObjet = { ...ligne, payload: { message_id: '00000000-0000-4000-8000-000000000002' } } as typeof ligne
			expect(resoudreDetail(sansObjet, contexte)).toEqual({ detail: null })
			expect(familleDe(type)).toBe('discussion')
		}
	})

	it('CRM-162 : `track_moved` dit le track et les deux espaces, lus dans le `payload` ; rangé dans « Organisation »', () => {
		const contexte = { etapes: new Map(), champs: new Map() } as unknown as Parameters<typeof resoudreDetail>[1]
		const ligne = {
			genre: 'evenement',
			type: 'track_moved',
			payload: { track: 'Formation', from_name: 'P2Enjoy SAS', to_name: 'Studio Lumen' },
		} as unknown as Parameters<typeof resoudreDetail>[0]
		expect(resoudreDetail(ligne, contexte)).toEqual({ detail: '« Formation » : P2Enjoy SAS → Studio Lumen' })
		expect(familleDe('track_moved')).toBe('organisation')
	})

	it('`CRM-144` : le détail d’un envoi annulé est son objet, lu dans l’événement', () => {
		const ligne = {
			genre: 'evenement',
			type: 'mail_cancelled',
			payload: { outbox_id: '00000000-0000-4000-8000-000000000001', subject: 'Proposition commerciale' },
		} as unknown as Parameters<typeof resoudreDetail>[0]
		expect(resoudreDetail(ligne, { etapes: new Map(), champs: new Map() } as unknown as Parameters<typeof resoudreDetail>[1])).toEqual({
			detail: 'Proposition commerciale',
		})
		const sansObjet = { ...ligne, payload: { outbox_id: '00000000-0000-4000-8000-000000000001' } } as typeof ligne
		expect(resoudreDetail(sansObjet, { etapes: new Map(), champs: new Map() } as unknown as Parameters<typeof resoudreDetail>[1])).toEqual({
			detail: null,
		})
	})

	// Le repli est DOCUMENTÉ : la valeur vient du backend, et un type ne garantit jamais une
	// valeur. Un événement inconnu doit rester VISIBLE — c'est une mémoire.
	//
	// LE TÉMOIN A ÉTÉ CHOISI DEUX FOIS PARMI DES TYPES QUE LE PRODUIT LIVRAIT DÉJÀ, ET C'EST
	// AINSI QU'UN DÉFAUT A SURVÉCU CINQ UNITÉS — INC-220. D'abord `mail_received`, révisé quand
	// `CRM-057` l'a nommé ; puis `mail_sent`, qui semblait « pas encore livré » alors que la
	// migration `0030` l'ÉCRIVAIT depuis `CRM-058` et que la base en portait NEUF, rendus
	// « Événement » à l'écran. La preuve s'était appropriée le manque au lieu de le dénoncer.
	//
	// LA RÈGLE DE LA DÉCISION 408 EST DONC APPLIQUÉE ICI : un témoin n'emploie jamais une valeur
	// que le produit peut livrer un jour. Celui-ci n'est pas dans `card_events_type_check` et ne
	// peut donc pas être écrit en base ; il ne cessera jamais d'être inconnu.
	it('replie un type inconnu sur le cycle de vie plutôt que de le perdre', () => {
		expect(familleDe('sonde_type_jamais_livre')).toBe('cycle')
		expect(familleDe('')).toBe('cycle')
	})
})

describe('la fusion (décision 209)', () => {
	it('range les deux sources dans l’ordre CROISSANT', () => {
		const fil = fusionnerFil(
			[commentaire({ id: 'c1', creeLe: '2026-08-05T11:00:00.000Z' })],
			projeterEvenements([
				evenement({ id: 'e1', created_at: '2026-08-05T09:00:00.000Z' }),
				evenement({ id: 'e2', created_at: '2026-08-05T12:00:00.000Z' }),
			]),
		)
		expect(fil.map((ligne) => ligne.cle)).toEqual(['e:e1', 'c:c1', 'e:e2'])
	})

	// L'ordre doit être TOTAL **entre** les sources : deux `uuid` indépendants ne le rendraient pas
	// déterministe, le préfixe `c:` / `e:` si.
	it('reste déterministe quand une parole et un fait partagent l’horodatage', () => {
		const meme = '2026-08-05T10:00:00.000Z'
		const premier = fusionnerFil(
			[commentaire({ id: 'x', creeLe: meme })],
			projeterEvenements([evenement({ id: 'x', created_at: meme })]),
		)
		const second = fusionnerFil(
			[commentaire({ id: 'x', creeLe: meme })],
			projeterEvenements([evenement({ id: 'x', created_at: meme })]),
		)
		expect(premier.map((ligne) => ligne.cle)).toEqual(second.map((ligne) => ligne.cle))
		expect(premier.map((ligne) => ligne.cle)).toEqual(['c:x', 'e:x'])
	})

	// `CRM-067`, décision 651 : une activité se range à la date où elle a EU LIEU — consignée le lendemain, elle
	// s'insère à sa place dans l'histoire, jamais en queue du fil.
	it('range une activité à `occurred_at`, jamais à sa date de saisie, dans la famille « Activités »', () => {
		const activite: ActiviteLue = {
			id: 'a1',
			card_id: 'card-1',
			type: 'meeting',
			occurred_at: '2026-08-05T10:30:00.000Z',
			duration_minutes: null,
			subject: 'Réunion de cadrage',
			body: null,
			author_id: 'profil-1',
			created_at: '2026-08-06T08:00:00.000Z',
			edited_at: null,
			deleted_at: null,
			deleted_by: null,
			auteur: null,
			participants: [],
		}
		const fil = fusionnerFil(
			[commentaire({ id: 'c1', creeLe: '2026-08-05T11:00:00.000Z' })],
			projeterEvenements([evenement({ id: 'e1', created_at: '2026-08-05T10:00:00.000Z' })]),
			projeterActivites([activite]),
		)
		expect(fil.map((ligne) => ligne.cle)).toEqual(['e:e1', 'a:a1', 'c:c1'])
		expect(fil.map(familleDeLigne)).toEqual(['cycle', 'activites', 'discussion'])
		expect(compterParFamille(fil).activites).toBe(1)
		expect(filtrer(fil, new Set<Famille>(['activites'])).map((ligne) => ligne.cle)).toEqual(['a:a1'])
	})

	it('ne masque aucun commentaire supprimé : sa place est tenue', () => {
		const fil = fusionnerFil([commentaire({ id: 'c1', supprime: true, corps: '' })], [])
		expect(fil).toHaveLength(1)
	})

	it('rend un payload non objet comme un objet vide, sans jamais échouer', () => {
		const lignes = projeterEvenements([evenement({ id: 'e1', payload: 'texte' })])
		expect(lignes[0]?.genre).toBe('evenement')
		expect(lignes[0]).toMatchObject({ payload: {} })
	})
})

describe('les comptes et les filtres (docs/DESIGN_SYSTEM.md §5.11)', () => {
	const fil = fusionnerFil(
		[commentaire({ id: 'c1' })],
		projeterEvenements([
			evenement({ id: 'e1', type: 'moved' }),
			evenement({ id: 'e2', type: 'field_changed' }),
			evenement({ id: 'e3', type: 'created' }),
			evenement({ id: 'e4', type: 'trashed' }),
			evenement({ id: 'e5', type: 'channel_changed' }),
		]),
	)

	it('compte chaque famille', () => {
		expect(compterParFamille(fil)).toEqual({
			discussion: 1,
			activites: 0,
			etapes: 1,
			champs: 1,
			organisation: 1,
			cycle: 2,
		})
	})

	// LE COMPTE SUIT LA SOURCE, PAS LE FILTRE : un compte qui suivrait le filtre vaudrait toujours
	// zéro sur une famille éteinte, et ne dirait plus rien.
	it('ne change pas quand une famille est éteinte', () => {
		const actives: ReadonlySet<Famille> = new Set(['discussion'])
		expect(compterParFamille(filtrer(fil, actives))).not.toEqual(compterParFamille(fil))
		expect(compterParFamille(fil).etapes).toBe(1)
	})

	it('filtre sans réordonner ni altérer les lignes', () => {
		const actives: ReadonlySet<Famille> = new Set(['etapes', 'champs'])
		expect(filtrer(fil, actives).map((ligne) => ligne.cle)).toEqual(['e:e1', 'e:e2'])
	})

	it('rend un fil vide quand toutes les familles sont éteintes', () => {
		expect(filtrer(fil, new Set())).toEqual([])
	})
})

describe('les libellés d’étape lus pour le fil (§14.10, INC-301)', () => {
	/** Un client qui rend les lignes voulues de `workflow_steps`, et retient les colonnes demandées. */
	function clientEtapes(lignes: readonly Record<string, unknown>[]): {
		client: ClientCrm
		colonnes: () => string
	} {
		let colonnesDemandees = ''
		const client = {
			from: () => ({
				select: (colonnes: string) => {
					colonnesDemandees = colonnes
					return { eq: async () => ({ data: [...lignes], error: null, status: 200 }) }
				},
			}),
		} as unknown as ClientCrm
		return { client, colonnes: () => colonnesDemandees }
	}

	it('rend le libellé SURCHARGÉ de l’étape quand il est posé — celui que le board affiche', async () => {
		// MESURÉ sur le seed : l'étape `…065` surcharge « Réalisation » en « Réalisation en cours ».
		const { client, colonnes } = clientEtapes([
			{ id: 'etape-realisation', label_override: 'Réalisation en cours', workflow_nodes_catalog: { label: 'Réalisation' } },
		])
		const libelles = await lireEtapesWorkflow(client, 'workflow-1')
		expect(colonnes()).toContain('label_override')
		expect(libelles.get('etape-realisation')).toBe('Réalisation en cours')
	})

	it('rend le libellé du nœud quand l’étape ne surcharge rien, et omet une étape sans aucun libellé', async () => {
		const { client } = clientEtapes([
			{ id: 'etape-signature', label_override: null, workflow_nodes_catalog: { label: 'Signature' } },
			{ id: 'etape-orpheline', label_override: null, workflow_nodes_catalog: null },
		])
		const libelles = await lireEtapesWorkflow(client, 'workflow-1')
		expect(libelles.get('etape-signature')).toBe('Signature')
		// Absente, et non une chaîne vide : le `moved` qui la vise se replie sur son libellé générique.
		expect(libelles.has('etape-orpheline')).toBe(false)
	})
})

describe('la résolution des libellés (§14.6)', () => {
	const etapes = new Map([
		['s1', 'Qualification'],
		['s2', 'Relance'],
	])
	const champs = new Map([['f1', 'Budget']])
	const libelles = { etapes, champs }

	const ligne = (partiel: Partial<EvenementLu> & { id: string }): LigneEvenement => {
		const projetee = projeterEvenements([evenement(partiel)])[0]
		if (projetee === undefined || projetee.genre !== 'evenement') throw new Error('projection')
		return projetee
	}

	it('nomme les deux étapes d’un déplacement', () => {
		const detail = resoudreDetail(
			ligne({ id: 'e1', type: 'moved', payload: { from_step_id: 's1', to_step_id: 's2' } }),
			libelles,
		)
		expect(detail.detail).toBe('Qualification → Relance')
	})

	// LES DEUX, OU AUCUN. Une flèche dont un seul côté porte un nom est une phrase tronquée, et le
	// §5.11 l'interdit explicitement.
	it('ne rend AUCUN détail si une seule des deux étapes est connue', () => {
		const detail = resoudreDetail(
			ligne({ id: 'e1', type: 'moved', payload: { from_step_id: 's1', to_step_id: 's9' } }),
			libelles,
		)
		expect(detail.detail).toBeNull()
	})

	// ------------------------------------------------------------------------------------------
	// `CRM-055` tranche 2 — le détail d'un DÉPART de message (docs/SPEC-mail-subsystem.md §16.5.3)
	// ------------------------------------------------------------------------------------------
	// CE DÉTAIL EST LU DANS LE `payload`, ET C'EST LA SEULE VOIE POSSIBLE. Le geste a détaché le
	// message de la card : `lireMessagesDeCard` ne le rend plus, donc la carte de libellés ne peut
	// pas le nommer. Le résoudre à la lecture rendrait « Événement » sur toutes les lignes de
	// départ — exactement le symptôme d'INC-207 et d'INC-220, obtenu cette fois par le chemin
	// inverse.

	it('nomme le DÉPART d’un message par l’objet porté dans son payload', () => {
		const detail = resoudreDetail(
			ligne({
				id: 'e1',
				type: 'mail_unclassified',
				payload: { message_id: 'm1', subject: 'Demande de devis — refonte' },
			}),
			libelles,
		)
		expect(detail.detail).toBe('Demande de devis — refonte')
	})

	// UN MESSAGE SANS OBJET EST UN CAS RÉEL — la colonne est nullable, et le seed en porte. La
	// ligne reste alors VISIBLE et sans détail : un événement qui disparaîtrait du fil serait une
	// mémoire perdue, ce que le repli documenté de `familleDe` interdit déjà.
	it('rend le départ SANS détail quand le message n’avait pas d’objet', () => {
		const detail = resoudreDetail(
			ligne({ id: 'e2', type: 'mail_unclassified', payload: { message_id: 'm1' } }),
			libelles,
		)
		expect(detail.detail).toBeNull()
	})

	// ------------------------------------------------------------------------------------------
	// `CRM-062` tranche 3b — le détail d'une relance (docs/SPEC-relances.md §10.3.1)
	// ------------------------------------------------------------------------------------------
	// LA PHRASE EST COMPOSÉE PAR UNE CLÉ DE TRADUCTION, jamais par concaténation (§10 du design
	// system). Ces assertions portent sur le TEXTE RENDU, et non sur la clé choisie : une clé
	// exacte pointant vers une phrase fausse serait verte si l'on n'assérait que la clé.

	it('dit le retard d’une relance avec son seuil', () => {
		expect(
			resoudreDetail(
				ligne({ id: 'e1', type: 'stalled', payload: { seuil_jours: 14, retard_jours: 16 } }),
				libelles,
			).detail,
		).toBe('16 jours de retard, pour un seuil de 14 jours')
	})

	// L'ACCORD EST POSÉ, JAMAIS CONSTRUIT. « 1 jours de retard » serait faux, et c'est exactement
	// la faute que le §10 du design system nomme — une phrase ne se fabrique pas en collant un
	// nombre à un pluriel.
	it('accorde au singulier un retard d’un seul jour', () => {
		expect(
			resoudreDetail(
				ligne({ id: 'e1', type: 'stalled', payload: { seuil_jours: 7, retard_jours: 1 } }),
				libelles,
			).detail,
		).toBe('1 jour de retard, pour un seuil de 7 jours')
	})

	// LA BORNE DU §2.5 EST LARGE, DONC ZÉRO EST UNE VALEUR LÉGITIME — une affaire atteinte
	// exactement sur son seuil est figée. « 0 jours de retard » se lirait comme une erreur de
	// calcul ; la phrase change, elle ne se tait pas.
	it('dit autrement une affaire atteinte EXACTEMENT sur son seuil', () => {
		expect(
			resoudreDetail(
				ligne({ id: 'e1', type: 'stalled', payload: { seuil_jours: 5, retard_jours: 0 } }),
				libelles,
			).detail,
		).toBe('atteint son seuil de 5 jours')
	})

	// UN PAYLOAD AMPUTÉ NE REND AUCUN DÉTAIL, et surtout pas un `undefined` traversé jusqu'à
	// l'écran : la ligne retombe sur son seul libellé, comme un libellé d'étape non résolu
	// (§14.10). La valeur vient du backend, et un type ne garantit jamais une valeur.
	it('ne rend AUCUN détail sur un payload de relance incomplet ou mal typé', () => {
		for (const payload of [
			{ seuil_jours: 14 }, // fonctions-anglais: ancien nom (clés de la charge d'un événement : donnée stockée, hors lot)
			{ retard_jours: 16 }, // fonctions-anglais: ancien nom (clés de la charge d'un événement : donnée stockée, hors lot)
			{},
			{ seuil_jours: '14', retard_jours: '16' }, // fonctions-anglais: ancien nom (clés de la charge d'un événement : donnée stockée, hors lot)
			{ seuil_jours: 14, retard_jours: Number.NaN }, // fonctions-anglais: ancien nom (clés de la charge d'un événement : donnée stockée, hors lot)
			{ seuil_jours: 14, retard_jours: 2.5 }, // fonctions-anglais: ancien nom (clés de la charge d'un événement : donnée stockée, hors lot)
		]) {
			expect(resoudreDetail(ligne({ id: 'e1', type: 'stalled', payload }), libelles).detail).toBeNull()
		}
	})

	// LE DÉTAIL D'UNE RELANCE NE LIT QUE SES DEUX NOMBRES. Un `payload` qui prétendrait porter un
	// libellé d'étape ne doit rien changer : c'est la règle du §14.6, déjà tenue pour `moved`
	// juste en dessous, et le §9.6 refuse explicitement d'y mettre autre chose.
	it('ignore ce qu’un payload de relance prétendrait porter en plus', () => {
		expect(
			resoudreDetail(
				ligne({
					id: 'e1',
					type: 'stalled',
					payload: { seuil_jours: 14, retard_jours: 16, step_label: 'Prospection' },
				}),
				libelles,
			).detail,
		).toBe('16 jours de retard, pour un seuil de 14 jours')
	})

	it('nomme le champ d’un événement de valeur, et rien s’il est inconnu', () => {
		expect(
			resoudreDetail(ligne({ id: 'e1', type: 'field_changed', payload: { field_id: 'f1' } }), libelles)
				.detail,
		).toBe('Budget')
		expect(
			resoudreDetail(ligne({ id: 'e2', type: 'field_changed', payload: { field_id: 'f9' } }), libelles)
				.detail,
		).toBeNull()
	})

	// `CRM-112` T3.d (docs/DESIGN_SYSTEM.md §5.89) : une valeur de la partie commune le dit ; inconnue, elle se tait aussi.
	it('nomme le champ d’une valeur commune, suivi de « champ de l’affaire »', () => {
		expect(
			resoudreDetail(ligne({ id: 'e3', type: 'field_changed', payload: { field_id: 'f1', scope: 'common' } }), libelles).detail,
		).toBe('Budget — champ de l’affaire')
		expect(
			resoudreDetail(ligne({ id: 'e4', type: 'field_changed', payload: { field_id: 'f9', scope: 'common' } }), libelles).detail,
		).toBeNull()
	})

	// Les libellés ne sont JAMAIS lus dans le `payload` : une trace qui les recopierait dirait
	// demain ce qui était vrai hier.
	it('ignore un libellé qu’un payload prétendrait porter', () => {
		const detail = resoudreDetail(
			ligne({
				id: 'e1',
				type: 'moved',
				payload: { from_step_id: 's9', to_step_id: 's8', to_label: 'Signature' },
			}),
			libelles,
		)
		expect(detail.detail).toBeNull()
	})

	// LE SEUL CAS OÙ LE FIL LIT UNE VALEUR DU `payload` (§16.11.5) : une date n'est pas un libellé
	// qui pourrait changer de sens demain, c'est la valeur même du fait.
	// Les deux instants sont construits en heure LOCALE — INC-203 : écrits en `Z`, ils figeaient le
	// jour civil d'un hôte réglé en UTC, et la preuve changeait de verdict selon le fuseau de la
	// machine. Midi local d'un jour donné est ce jour-là partout.
	it('rend l’échéance en date courte pour `snoozed` et pour `woken`', () => {
		const midiLocal26Aout = new Date(2026, 7, 26, 12, 0, 0).toISOString()
		const midiLocal4Septembre = new Date(2026, 8, 4, 12, 0, 0).toISOString()
		expect(
			resoudreDetail(
				ligne({ id: 'e-s', type: 'snoozed', payload: { until: midiLocal26Aout } }),
				libelles,
			).detail,
		).toBe('26/08/2026')
		expect(
			resoudreDetail(
				ligne({ id: 'e-w', type: 'woken', payload: { from: midiLocal4Septembre } }),
				libelles,
			).detail,
		).toBe('04/09/2026')
	})

	it('rend un détail ABSENT plutôt qu’« Invalid Date » quand l’échéance est illisible', () => {
		expect(
			resoudreDetail(ligne({ id: 'e-s2', type: 'snoozed', payload: { until: 'demain' } }), libelles)
				.detail,
		).toBeNull()
		expect(resoudreDetail(ligne({ id: 'e-w2', type: 'woken', payload: {} }), libelles).detail)
			.toBeNull()
	})

	it('les deux gestes du sommeil sont des faits de CYCLE DE VIE (§16.11.5)', () => {
		expect(familleDe('snoozed')).toBe('cycle')
		expect(familleDe('woken')).toBe('cycle')
	})

	it('ne rend aucun détail pour les types qui n’en ont pas', () => {
		for (const type of [
			'created',
			'channel_changed',
			'workflow_changed',
			'assigned',
			'archived',
			'unarchived',
			'trashed',
			'restored',
		]) {
			expect(resoudreDetail(ligne({ id: `e-${type}`, type }), libelles).detail).toBeNull()
		}
	})
})
