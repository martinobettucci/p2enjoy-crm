// @verifies CRM-057 (docs/BACKLOG.md) — inbox globale : arbre, réduction du HTML, requêtes, refus
// @verifies CRM-155 (docs/BACKLOG.md) — tranche T1 : le filtre à plusieurs pastilles, en OU (`in`), posées seulement —
//           docs/SPEC-mail-subsystem.md §31.12.2
// @verifies CRM-159 (docs/BACKLOG.md) — tranche T2 : la liste lue par `rpc/inbox_messages` avec tous ses filtres pour
//           arguments, la mention par `rpc/inbox_hidden_counts` sous les mêmes filtres — docs/SPEC-mail-subsystem.md
//           §31.13.4, §31.13.5
// @verifies CRM-141 (docs/BACKLOG.md) — tranche T4 : la liste embarque les pastilles posées, le filtre `pastille` —
//           docs/SPEC-mail-subsystem.md §31.7 ; docs/DESIGN_SYSTEM.md §5.103
// @verifies CRM-161 (docs/BACKLOG.md) — tranche T1 : chaque lecture de l'inbox passe l'espace (`p_workspace_id`) —
//           docs/SPEC-mail-subsystem.md §35.2, §35.6
// @verifies docs/SPEC-mail-subsystem.md §18.3 (l'arborescence ne montre que ce qui porte du
//           courrier, et « Non classés » reste), §18.4 (le HTML n'est jamais affiché), §18.8
// @verifies docs/DESIGN_SYSTEM.md §5.4 (inbox) ; docs/SPEC-webapp.md §6.4
// @verifies docs/JOURNAL.md décision 327
// @verifies CRM-057 (docs/BACKLOG.md) — tranche 2 : lu / non lu — docs/SPEC-mail-subsystem.md §18 bis.2 (fil non lu dès
//           qu'un message l'est, total gardé), §18 bis.3 (les deux fonctions), §18 bis.4 (un échec ne change rien) ;
//           docs/DESIGN_SYSTEM.md §5.4 quinquies (la pastille, « 99+ ») ; docs/JOURNAL.md décisions 715 et 716
// @verifies CRM-111 (docs/BACKLOG.md) — tranche T2.4.1 : le chemin et l'adresse d'une affaire sont ceux de son plus ancien
//           rattachement ; l'affaire est classable si l'un de ses rattachements est actif (docs/SPEC-rattachements.md §7)
//
// Ce fichier éprouve **la requête réellement émise** autant que la valeur rendue — même motif que
// `commentaires.test.ts` : la borne, le filtre et l'ordre total sont portés par la requête, et un
// test qui n'observerait que la réponse les laisserait disparaître sans bruit.
//
// LA RÉDUCTION DU HTML EST ÉPROUVÉE SANS NAVIGATEUR : c'est tout l'objet de la séparation entre
// `inbox.ts` et `RouteInbox.tsx`, et c'est la garantie de sécurité la plus importante de l'unité.
// @verifies CRM-111 (docs/BACKLOG.md) — tranche T6.1 : l'arbre porte les non classés puis le nœud « Affaires », sans track
//           ni channel (docs/DESIGN_SYSTEM.md §5.4 ; docs/SPEC-rattachements.md §7, décisions 657 et 818)

import { describe, expect, it } from 'vitest'
import {
	argumentsDeLaListe,
	COLONNES_LISTE,
	COLONNES_LISTE_INBOX,
	COLONNES_MESSAGE,
	MEME_SELECTION,
	MARQUAGE_MAX,
	MESSAGES_PAR_PAGE,
	OBJET_ABSENT,
	classerRefusClassement,
	construireArbre,
	corpsAffichable,
	filEstNonLu,
	idsNonLus,
	lireCheminCard,
	lireArborescence,
	lireFilsMasques,
	lireMessages,
	marquerLus,
	marquerNonLu,
	projeterMessage,
	reduireHtmlEnTexte,
	textePastille,
} from './inbox'
import type { ClientCrm } from './supabase'

// TROIS CHAMPS AJOUTÉS PAR `CRM-081` TRANCHE 2 e (docs/SPEC-cards.md §16.15.3) : la projection
// calcule désormais la clé du fil, qui exige `references_ids` et `rfc822_message_id`, et rattache le
// message à son workspace. Le seed porte `references_ids` VIDE — mesure A du §16.15.1 —, et la
// fixture le reproduit plutôt que d'inventer une chaîne de références que le produit ne voit jamais.
const ligne = (partiel: Partial<Parameters<typeof projeterMessage>[0]> = {}) => ({
	id: 'm1',
	workspace_id: 'w1',
	references_ids: [] as string[],
	rfc822_message_id: '<m1@p2enjoy.test>',
	card_id: null,
	classification: 'unclassified',
	subject: 'Demande de devis',
	from_address: 'bizdev@p2enjoy.test',
	from_name: null,
	received_at: '2026-08-11T09:00:00.000Z',
	is_read: false as boolean | null,
	...partiel,
})

describe('la projection d’un message', () => {
	it('nomme l’expéditeur quand il a un nom, et son adresse seule sinon', () => {
		expect(projeterMessage(ligne()).expediteur).toBe('bizdev@p2enjoy.test')
		expect(projeterMessage(ligne({ from_name: 'Driss Lemoine' })).expediteur).toBe(
			'Driss Lemoine <bizdev@p2enjoy.test>',
		)
		// Un nom blanc ne vaut pas un nom : « ` ` <adresse> » serait un trou visible dans la liste.
		expect(projeterMessage(ligne({ from_name: '   ' })).expediteur).toBe('bizdev@p2enjoy.test')
	})

	it('remplace un objet absent ou blanc par un repli, jamais par une ligne muette', () => {
		expect(projeterMessage(ligne({ subject: null })).objet).toBe(OBJET_ABSENT)
		expect(projeterMessage(ligne({ subject: '  ' })).objet).toBe(OBJET_ABSENT)
	})
})

// --- La réduction du HTML — §18.4 ---------------------------------------------------------------

describe('la réduction du HTML en texte (§18.4)', () => {
	it('NE RESTITUE JAMAIS de balise : le HTML d’un expéditeur ne doit pas atteindre le DOM', () => {
		const reduit = reduireHtmlEnTexte('<p>Bonjour <b>Camille</b></p><p>Merci</p>')
		expect(reduit).toBe('Bonjour Camille\nMerci')
		expect(reduit).not.toContain('<')
	})

	it('retire un `script` AVEC son contenu — le laisser afficherait du code au fil du courrier', () => {
		const reduit = reduireHtmlEnTexte('<p>Avant</p><script>alert("xss")</script><p>Après</p>')
		expect(reduit).not.toContain('alert')
		expect(reduit).toBe('Avant\nAprès')
	})

	it('retire un `style` AVEC son contenu', () => {
		expect(reduireHtmlEnTexte('<style>p{color:red}</style><p>Texte</p>')).toBe('Texte')
	})

	it('ne laisse passer ni gestionnaire d’événement, ni source d’image distante', () => {
		const reduit = reduireHtmlEnTexte(
			'<img src="https://pisteur.example/p.gif" onerror="voler()"><div onclick="voler()">Clic</div>',
		)
		expect(reduit).toBe('Clic')
		expect(reduit).not.toContain('pisteur')
		expect(reduit).not.toContain('onerror')
	})

	it('transforme les balises de bloc et les sauts en retours à la ligne', () => {
		expect(reduireHtmlEnTexte('Une<br>Deux<br/>Trois')).toBe('Une\nDeux\nTrois')
		expect(reduireHtmlEnTexte('<ul><li>a</li><li>b</li></ul>')).toBe('a\nb')
	})

	it('décode les entités les plus courantes, sans réintroduire de balise', () => {
		expect(reduireHtmlEnTexte('<p>Conseil &amp; IA</p>')).toBe('Conseil & IA')
		// `&lt;script&gt;` était du TEXTE chez l'expéditeur : il le reste, décodé, et n'est jamais
		// réinterprété — la réduction produit une chaîne, que React échappe à l'affichage.
		expect(reduireHtmlEnTexte('<p>&lt;script&gt;</p>')).toBe('<script>')
	})

	it('réduit les lignes vides en excès plutôt que d’étirer le message', () => {
		expect(reduireHtmlEnTexte('<p>a</p><p></p><p></p><p></p><p>b</p>')).toBe('a\n\nb')
	})
})

describe('le corps affichable', () => {
	it('préfère le texte de l’expéditeur au HTML réduit', () => {
		expect(corpsAffichable('Bonjour', '<p>Bonjour en HTML</p>')).toEqual({
			corps: 'Bonjour',
			reduitDepuisHtml: false,
		})
	})

	it('réduit le HTML quand il n’y a que lui, et le DIT', () => {
		expect(corpsAffichable(null, '<p>Bonjour</p>')).toEqual({
			corps: 'Bonjour',
			reduitDepuisHtml: true,
		})
		// Un texte blanc n'est pas un texte : sans cela, l'écran afficherait un message vide alors
		// que le HTML en porte le contenu.
		expect(corpsAffichable('   ', '<p>Bonjour</p>').reduitDepuisHtml).toBe(true)
	})

	it('rend un corps vide quand le message n’a ni texte ni HTML — sans prétendre à une erreur', () => {
		expect(corpsAffichable(null, null)).toEqual({ corps: '', reduitDepuisHtml: false })
	})
})

// --- L'arborescence — §18.3 ---------------------------------------------------------------------

const ligneArbre = (partiel: Record<string, unknown>) => ({
	track_id: null,
	track_name: null,
	channel_id: null,
	channel_name: null,
	card_id: null,
	card_title: null,
	message_count: 0,
	unread_count: 0,
	...partiel,
}) as never

describe('la construction de l’arbre (§18.3 ; CRM-111 T6.1)', () => {
	it('porte le compte des non classés, et le garde MÊME À ZÉRO', () => {
		expect(construireArbre([ligneArbre({ message_count: 0 })])).toEqual({
			nonClasses: 0,
			nonClassesNonLus: 0,
			affaires: { nombre: 0, nonLus: 0, cards: [] },
		})
		expect(construireArbre([ligneArbre({ message_count: 3 })]).nonClasses).toBe(3)
	})

	it('range les affaires sous le seul nœud « Affaires », sans track ni channel, et en cumule les comptes', () => {
		const arbre = construireArbre([
			ligneArbre({ message_count: 1 }),
			ligneArbre({ card_id: 'c1', card_title: 'Intranet', message_count: 2 }),
			ligneArbre({ card_id: 'c2', card_title: 'Refonte', message_count: 5 }),
		])
		expect(arbre.nonClasses).toBe(1)
		expect(arbre.affaires.nombre).toBe(7)
		expect(arbre.affaires.cards.map((card) => [card.titre, card.nombre])).toEqual([
			['Intranet', 2],
			['Refonte', 5],
		])
	})

	it('ne fabrique aucune branche : sans courrier classé, le nœud « Affaires » est vide', () => {
		expect(construireArbre([ligneArbre({ message_count: 0 })]).affaires.cards).toEqual([])
	})

	it('conserve l’ORDRE rendu par la base, sans le retrier', () => {
		const arbre = construireArbre([
			ligneArbre({ message_count: 0 }),
			ligneArbre({ card_id: 'z', card_title: 'Zèbre', message_count: 1 }),
			ligneArbre({ card_id: 'a', card_title: 'Alpha', message_count: 1 }),
		])
		expect(arbre.affaires.cards.map((card) => card.titre)).toEqual(['Zèbre', 'Alpha'])
	})
})

describe('la comparaison de deux sélections', () => {
	it('distingue les non classés d’une card, et deux cards entre elles', () => {
		expect(MEME_SELECTION({ genre: 'non-classes' }, { genre: 'non-classes' })).toBe(true)
		expect(MEME_SELECTION({ genre: 'non-classes' }, { genre: 'card', cardId: 'c1' })).toBe(false)
		expect(MEME_SELECTION({ genre: 'card', cardId: 'c1' }, { genre: 'card', cardId: 'c2' })).toBe(false)
		expect(MEME_SELECTION({ genre: 'card', cardId: 'c1' }, { genre: 'card', cardId: 'c1' })).toBe(true)
		expect(MEME_SELECTION(null, null)).toBe(true)
		expect(MEME_SELECTION(null, { genre: 'non-classes' })).toBe(false)
	})
})

// --- La requête réellement émise ----------------------------------------------------------------

type Appel = {
	table?: string
	colonnes?: string
	egalites: [string, unknown][]
	/** `CRM-155` : les filtres `in` émis. */
	parmi?: [string, unknown[]][]
	nuls: string[]
	tris: [string, boolean | undefined][]
	limite?: number
	rpc?: string
	arguments?: unknown
}

type Reponse = { data: unknown[] | null; error: { message: string; code?: string } | null; status: number }

function clientEspion(reponse: Reponse): { client: ClientCrm; appel: Appel } {
	const appel: Appel = { egalites: [], nuls: [], tris: [] }
	const chaine = {
		eq: (colonne: string, valeur: unknown) => {
			appel.egalites.push([colonne, valeur])
			return chaine
		},
		in: (colonne: string, valeurs: unknown[]) => {
			appel.parmi = [...(appel.parmi ?? []), [colonne, valeurs]]
			return chaine
		},
		is: (colonne: string) => {
			appel.nuls.push(colonne)
			return chaine
		},
		order: (colonne: string, options?: { ascending?: boolean }) => {
			appel.tris.push([colonne, options?.ascending])
			return chaine
		},
		limit: (valeur: number) => {
			appel.limite = valeur
			return chaine
		},
		// `CRM-159` : `rpc(…).select(…)` — les colonnes de la liste, demandées sur le résultat de la fonction.
		select: (colonnes: string) => {
			appel.colonnes = colonnes
			return chaine
		},
		then: (resoudre: (valeur: Reponse) => unknown) => Promise.resolve(reponse).then(resoudre),
	}
	const client = {
		from: (table: string) => {
			appel.table = table
			return {
				select: (colonnes: string) => {
					appel.colonnes = colonnes
					return chaine
				},
			}
		},
		rpc: (nom: string, args?: unknown) => {
			appel.rpc = nom
			appel.arguments = args
			return chaine
		},
	} as unknown as ClientCrm
	return { client, appel }
}

describe('les lectures', () => {
	it('demande l’arborescence à la FONCTION, jamais en agrégeant les messages du client', async () => {
		const { client, appel } = clientEspion({ data: [], error: null, status: 200 })
		await lireArborescence(client, 'ws-1')
		expect(appel.rpc).toBe('inbox_tree')
		// `CRM-161` T1 (§35.2) : l'espace est toujours passé — la base n'en rend pas d'autre.
		expect(appel.arguments).toEqual({ p_workspace_id: 'ws-1', p_only_me: false })
	})

	it('CRM-159 (§31.13.4) : les non classés sont lus par la FONCTION, ses filtres en arguments, dans un ordre TOTAL et borné', async () => {
		const { client, appel } = clientEspion({ data: [], error: null, status: 200 })
		await lireMessages(client, 'ws-1', { genre: 'non-classes' })

		// La règle du masquage est en base : le client ne lit plus la table et ne compose plus le filtre.
		expect(appel.table).toBeUndefined()
		expect(appel.rpc).toBe('inbox_messages')
		// « Non classés » : l'affaire est OMISE, la base prend son défaut ; la limite est celle de la page.
		expect(appel.arguments).toEqual({ p_workspace_id: 'ws-1', p_only_me: false, p_label_ids: [], p_limit: MESSAGES_PAR_PAGE })
		// `CRM-141` T4 : la liste de l'inbox embarque les pastilles du message dans la même requête.
		expect(appel.colonnes).toBe(COLONNES_LISTE_INBOX)
		expect(COLONNES_LISTE_INBOX).toBe(`${COLONNES_LISTE}, pastilles:mail_message_labels(label_id, applied)`)
		expect(appel.nuls).toEqual([])
		expect(appel.egalites).toEqual([])
		// `received_at` PUIS `id`, décroissants : sans le second, l'ordre n'est pas total.
		expect(appel.tris).toEqual([
			['received_at', false],
			['id', false],
		])
	})

	it('CRM-155, CRM-159 : les pastilles du filtre, « Seulement moi », l’affaire et l’expéditeur passent en arguments', async () => {
		const { client, appel } = clientEspion({ data: [], error: null, status: 200 })
		await lireMessages(client, 'ws-1', { genre: 'card', cardId: 'c1' }, true, ['p-lead', 'p-spam'], 'nora@atelier.example')
		expect(appel.arguments).toEqual({
			p_workspace_id: 'ws-1',
			p_card_id: 'c1',
			p_only_me: true,
			p_label_ids: ['p-lead', 'p-spam'],
			p_sender: 'nora@atelier.example',
			p_limit: MESSAGES_PAR_PAGE,
		})
		// Aucun embarquement filtrant : les pilules de la ligne ne sont jamais amputées.
		expect(appel.colonnes).toBe(COLONNES_LISTE_INBOX)
		expect(appel.parmi).toBeUndefined()
	})

	it('CRM-159 : la liste rendue est la page de la fonction, ses pilules lues', async () => {
		const { client } = clientEspion({
			data: [{ ...ligne(), pastilles: [{ label_id: 'p-spam', applied: true }] }],
			error: null,
			status: 200,
		})
		const etat = await lireMessages(client, 'ws-1', { genre: 'non-classes' }, false, ['p-spam'])
		expect(etat.statut === 'pret' && etat.donnees.messages.map((m) => m.pastilles)).toEqual([['p-spam']])
	})

	it('CRM-141 T4 : une ligne porte les identifiants de ses pastilles POSÉES, jamais une retirée à la main', async () => {
		const { client } = clientEspion({
			data: [
				{
					...ligne(),
					pastilles: [
						{ label_id: 'p-lead', applied: true },
						{ label_id: 'p-devis', applied: false },
					],
				},
				{ ...ligne({ id: 'm2' }), pastilles: null },
			],
			error: null,
			status: 200,
		})
		const etat = await lireMessages(client, 'ws-1', { genre: 'non-classes' })
		expect(etat.statut === 'pret' && etat.donnees.messages.map((m) => m.pastilles)).toEqual([['p-lead'], []])
	})

	it('lit un dossier de card par son identifiant, en argument', async () => {
		const { client, appel } = clientEspion({ data: [], error: null, status: 200 })
		await lireMessages(client, 'ws-1', { genre: 'card', cardId: 'c1' })
		expect(appel.arguments).toMatchObject({ p_card_id: 'c1' })
		expect(appel.egalites).toEqual([])
		expect(appel.nuls).toEqual([])
	})

	it('CRM-159 (§31.13.5) : la mention lit les fils masqués sous les MÊMES filtres, sans limite, le sommeil dit', async () => {
		const { client, appel } = clientEspion({
			data: [
				{ label_id: 'p-promo', thread_count: 1 },
				{ label_id: 'p-spam', thread_count: 12 },
				{ label_id: 'p-vide', thread_count: 0 },
			],
			error: null,
			status: 200,
		})
		const etat = await lireFilsMasques(client, 'ws-1', { genre: 'card', cardId: 'c1' }, false, ['p-lead'], null, true)
		expect(appel.rpc).toBe('inbox_hidden_counts')
		expect(appel.arguments).toEqual({
			p_workspace_id: 'ws-1',
			p_card_id: 'c1',
			p_only_me: false,
			p_label_ids: ['p-lead'],
			p_snoozed_shown: true,
		})
		// L'ordre est celui de la base (le nom) ; une ligne à zéro ne se dit pas.
		expect(etat.statut === 'pret' && etat.donnees).toEqual([
			{ idPastille: 'p-promo', fils: 1 },
			{ idPastille: 'p-spam', fils: 12 },
		])
	})

	it('CRM-159 : un refus de la mention est un état d’erreur, jamais une mention vide inventée', async () => {
		const { client } = clientEspion({ data: null, error: { message: 'refusé' }, status: 500 })
		const etat = await lireFilsMasques(client, 'ws-1', { genre: 'non-classes' }, false, [], null, false)
		expect(etat.statut).toBe('erreur')
		expect((await lireFilsMasques(null, 'ws-1', { genre: 'non-classes' }, false, [], null, false)).statut).toBe('erreur')
	})

	it('CRM-159 : les arguments omettent l’affaire des non classés, l’expéditeur absent et la limite non demandée', () => {
		expect(argumentsDeLaListe('ws-1', { genre: 'non-classes' }, false, [], null)).toEqual({
			p_workspace_id: 'ws-1',
			p_only_me: false,
			p_label_ids: [],
		})
	})

	// L'écran DIT qu'il tronque : une liste bornée en silence se lit comme une liste complète.
	it('annonce la troncature exactement quand la page est pleine', async () => {
		const pleine = Array.from({ length: MESSAGES_PAR_PAGE }, (_, rang) => ligne({ id: `m${rang}` }))
		const { client } = clientEspion({ data: pleine, error: null, status: 200 })
		const etat = await lireMessages(client, 'ws-1', { genre: 'non-classes' })
		expect(etat.statut === 'pret' && etat.donnees.tronquee).toBe(true)

		const { client: court } = clientEspion({ data: [ligne()], error: null, status: 200 })
		const bref = await lireMessages(court, 'ws-1', { genre: 'non-classes' })
		expect(bref.statut === 'pret' && bref.donnees.tronquee).toBe(false)
	})

	it('ne demande PAS le corps pour une liste, et le demande pour un message', () => {
		expect(COLONNES_LISTE).not.toContain('body_text')
		expect(COLONNES_LISTE).not.toContain('body_html')
		expect(COLONNES_MESSAGE).toContain('body_text')
		expect(COLONNES_MESSAGE).toContain('body_html')
	})

	it('classe un refus du backend, et ne rend jamais une liste vide à la place', async () => {
		const { client } = clientEspion({ data: null, error: { message: 'refusé' }, status: 403 })
		const etat = await lireMessages(client, 'ws-1', { genre: 'non-classes' })
		expect(etat.statut).toBe('erreur')
		if (etat.statut === 'erreur') expect(etat.erreur.nature).toBe('forbidden')
	})

	// Un client absent est une CONFIGURATION incomplète, pas une panne réseau : proposer
	// « réessayer » ne changerait rien (docs/SPEC-webapp.md §6.4).
	it('distingue un client absent d’une panne réseau', async () => {
		const etat = await lireArborescence(null, 'ws-1')
		expect(etat.statut).toBe('erreur')
		if (etat.statut === 'erreur') {
			expect(etat.erreur.nature).toBe('unknown')
			expect(etat.erreur.detail).toBe('configuration_absente')
		}
	})
})

// --- Les refus du classement --------------------------------------------------------------------

describe('la classification d’un refus de classement (§18.2)', () => {
	it('nomme le refus de droit, quel que soit celui des deux qui manque', () => {
		expect(classerRefusClassement(403, '42501', 'forbidden').nature).toBe('forbidden')
		expect(classerRefusClassement(401, undefined, 'not_authenticated').nature).toBe('forbidden')
	})

	it('distingue une card indisponible d’un refus de droit', () => {
		expect(classerRefusClassement(400, '23514', 'card_not_available').nature).toBe('card_indisponible')
	})

	it('distingue une requête qui n’a jamais abouti du reste', () => {
		expect(classerRefusClassement(undefined, undefined, 'offline').nature).toBe('network')
		expect(classerRefusClassement(500, undefined, 'boom').nature).toBe('unknown')
	})
})

// --- Lu / non lu — tranche 2 ----------------------------------------------------------------------

describe('l’état de lecture (§18 bis)', () => {
	it('projette `is_read`, et ne prend jamais une valeur absente pour « lu »', () => {
		expect(projeterMessage(ligne({ is_read: true })).lu).toBe(true)
		expect(projeterMessage(ligne({ is_read: false })).lu).toBe(false)
		expect(projeterMessage(ligne({ is_read: null })).lu).toBe(false)
	})

	it('demande `is_read` avec la liste, sans seconde requête', () => {
		expect(COLONNES_LISTE).toContain('is_read')
	})

	it('tient un fil pour non lu dès qu’UN de ses messages l’est', () => {
		expect(filEstNonLu([{ lu: true }, { lu: true }])).toBe(false)
		expect(filEstNonLu([{ lu: true }, { lu: false }])).toBe(true)
		expect(filEstNonLu([])).toBe(false)
	})

	it('ne marque que les non lus : un fil déjà lu n’appelle rien', () => {
		expect(idsNonLus([{ id: 'a', lu: true }, { id: 'b', lu: false }, { id: 'c', lu: false }])).toEqual(['b', 'c'])
		expect(idsNonLus([{ id: 'a', lu: true }])).toEqual([])
	})

	it('cumule les non lus À CÔTÉ du total, qui reste (décision 716)', () => {
		const arbre = construireArbre([
			ligneArbre({ message_count: 2, unread_count: 1 }),
			ligneArbre({ card_id: 'c1', card_title: 'Refonte', message_count: 3, unread_count: 2 }),
			ligneArbre({ card_id: 'c2', card_title: 'Support', message_count: 4, unread_count: 0 }),
		])
		expect([arbre.nonClasses, arbre.nonClassesNonLus]).toEqual([2, 1])
		expect([arbre.affaires.nombre, arbre.affaires.nonLus]).toEqual([7, 2])
		expect(arbre.affaires.cards.map((card) => [card.nombre, card.nonLus])).toEqual([
			[3, 2],
			[4, 0],
		])
	})

	it('écrit la pastille : absente à zéro, exacte jusqu’à 99, « 99+ » au-delà', () => {
		expect(textePastille(0)).toBeNull()
		expect(textePastille(-1)).toBeNull()
		expect(textePastille(Number.NaN)).toBeNull()
		expect(textePastille(1)).toBe('1')
		expect(textePastille(99)).toBe('99')
		expect(textePastille(100)).toBe('99+')
	})
})

describe('le marquage (§18 bis.3)', () => {
	it('marque lus par la FONCTION, avec les identifiants donnés', async () => {
		const { client, appel } = clientEspion({ data: [2] as unknown[], error: null, status: 200 })
		expect(await marquerLus(client, ['a', 'b'])).toBeNull()
		expect(appel.rpc).toBe('mark_messages_read')
		expect(appel.arguments).toEqual({ p_message_ids: ['a', 'b'] })
	})

	it('n’appelle rien pour une liste vide', async () => {
		const { client, appel } = clientEspion({ data: [], error: null, status: 200 })
		expect(await marquerLus(client, [])).toBeNull()
		expect(appel.rpc).toBeUndefined()
	})

	it('borne l’envoi au plafond de la base', async () => {
		const { client, appel } = clientEspion({ data: [], error: null, status: 200 })
		await marquerLus(client, Array.from({ length: MARQUAGE_MAX + 5 }, (_, rang) => `m${rang}`))
		expect((appel.arguments as { p_message_ids: string[] }).p_message_ids).toHaveLength(MARQUAGE_MAX)
	})

	it('remet non lu par la FONCTION, avec l’identifiant du message affiché', async () => {
		const { client, appel } = clientEspion({ data: [true] as unknown[], error: null, status: 200 })
		expect(await marquerNonLu(client, 'm1')).toBeNull()
		expect(appel.rpc).toBe('mark_message_unread')
		expect(appel.arguments).toEqual({ p_message_id: 'm1' })
	})

	// UN ÉCHEC EST RENDU, JAMAIS AVALÉ : l'écran ne doit pas montrer lu ce que la base n'a pas enregistré.
	it('rend l’erreur classée d’un refus et d’une panne de transport', async () => {
		const { client } = clientEspion({ data: null, error: { message: 'refusé' }, status: 401 })
		expect((await marquerLus(client, ['a']))?.nature).toBe('forbidden')
		expect((await marquerNonLu(client, 'a'))?.nature).toBe('forbidden')

		const enPanne = { rpc: () => { throw new Error('réseau coupé') } } as unknown as ClientCrm
		expect((await marquerLus(enPanne, ['a']))?.nature).toBe('network')
		expect((await marquerNonLu(null, 'a'))?.detail).toBe('configuration_absente')
	})
})

// --- `CRM-111` T2.4.1 : les affaires classables et le chemin d'une affaire passent par ses rattachements ---------------

/** Un client qui rend, table par table, des réponses fixées, et note ce que la lecture de `cards` a demandé. */
function clientParTable(reponses: Record<string, unknown[]>) {
	const demandes: { colonnes?: string; nuls: string[] } = { nuls: [] }
	const client = {
		from: (table: string) => {
			const reponse = { data: reponses[table] ?? [], error: null, status: 200 }
			const chaine: Record<string, unknown> = {
				then: (resoudre: (valeur: unknown) => unknown) => Promise.resolve(reponse).then(resoudre),
			}
			for (const nom of ['eq', 'order', 'limit']) chaine[nom] = () => chaine
			chaine['is'] = (colonne: string) => {
				if (table === 'cards') demandes.nuls.push(colonne)
				return chaine
			}
			return {
				select: (colonnes: string) => {
					if (table === 'cards') demandes.colonnes = colonnes
					return chaine
				},
			}
		},
	} as unknown as ClientCrm
	return { client, demandes }
}

const RATTACHEMENTS_C1 = [
	{ id: 'r2', channel_id: 'ch-recent', created_at: '2026-10-02T09:00:00+00:00' },
	{ id: 'r1', channel_id: 'ch-ancien', created_at: '2026-10-01T09:00:00+00:00' },
]

describe('le chemin d’une affaire (`CRM-111` T2.4.1)', () => {
	it('adresse l’affaire par le channel de son plus ancien rattachement', async () => {
		const { client } = clientParTable({
			cards: [{ id: 'c1', title: 'Refonte', card_placements: RATTACHEMENTS_C1 }],
			channels: [{ slug: 'grands-comptes', track_id: 't1' }],
			tracks: [{ slug: 'conseil-ia' }],
		})
		expect(await lireCheminCard(client, 'c1')).toEqual({
			titre: 'Refonte',
			adresse: '/tracks/conseil-ia/grands-comptes/cards/c1',
		})
	})

	it('rend `null` quand aucun rattachement n’est lisible : la pilule disparaît', async () => {
		const { client } = clientParTable({ cards: [{ id: 'c1', title: 'Refonte', card_placements: [] }] })
		expect(await lireCheminCard(client, 'c1')).toBeNull()
	})
})
