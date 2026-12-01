// @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T2 : `corpsIgnore` et `tailleAnnoncee` du message ouvert (docs/SPEC-mail-subsystem.md §38.5, §38.7 ; décision 1107)
// @spec CRM-161 (docs/BACKLOG.md) tranche T1 — la liste, la mention et l'arborescence lues dans l'espace passé (docs/SPEC-mail-subsystem.md §35.2, §35.6 ;
//       docs/SPEC-espace-courant.md §7)
// @spec CRM-057 (docs/BACKLOG.md) — inbox globale : arborescence, liste, message, classement
// @spec CRM-156 (docs/BACKLOG.md) — tranche T4 : la liste lit le filtre par expéditeur (docs/SPEC-mail-subsystem.md §32.9)
// @spec docs/SPEC-mail-subsystem.md §18.1 (qui voit quoi), §18.3 (les trois panneaux), §18.4 (le
//       HTML d'un expéditeur ne s'affiche jamais), §18.5 (la pièce jointe saine), §18.6 (le
//       message dans la card)
// @spec docs/DESIGN_SYSTEM.md §5.4 (inbox), §5.8 (états systématiques)
// @spec CRM-143 (docs/BACKLOG.md) — tranche T4 : une pièce porte sa raison de non-analyse, sa réception et la confirmation
//       de la personne (`COLONNES_PIECE`, `pieceDepuisLigne`) ; docs/SPEC-pieces-jointes.md §17.3, §17.4
// @spec docs/SPEC-webapp.md §6.4 (contrat asynchrone)
// @spec CRM-139 (docs/BACKLOG.md) — « Seulement moi » : l'arborescence et la liste demandent à la base le seul courrier qui
//       concerne la personne (`inbox_arborescence(p_only_me)`, `concerns_me`), et l'écran attend de savoir s'il le doit ;
//       docs/SPEC-mail-subsystem.md §27.3, §27.4 ; docs/DESIGN_SYSTEM.md §5.96
// @spec CRM-081 (docs/BACKLOG.md) — tranche 2 e : les trois colonnes du fil et la lecture des fils
//       endormis, docs/SPEC-cards.md §16.15.3
// @spec CRM-060 (docs/BACKLOG.md) — sous-tranche 2 bis : la SURFACE de la suggestion,
//       docs/SPEC-contacts.md §8.8.3 (ce que l'écran lit), §8.8.4 (les quatre états)
// @spec docs/JOURNAL.md décision 327, décision 481
// @spec CRM-138 (docs/BACKLOG.md) — tranche T3 : la capacité `mailbox_trash_permitted` lue avec le message ouvert
//       (`effacableDansBoite`) ; docs/SPEC-mail-subsystem.md §29.1 ; docs/SCHEMA.md « Migration `0181` »
// @spec CRM-057 (docs/BACKLOG.md) — tranche 2 : lu / non lu — docs/SPEC-mail-subsystem.md §18 bis.2 (état personnel,
//       fil marqué lu à l'ouverture, total gardé), §18 bis.3 (`is_read`, `unread_count`, les deux fonctions), §18 bis.4 ;
//       docs/DESIGN_SYSTEM.md §5.4 quinquies ; docs/JOURNAL.md décisions 715 et 716
// @spec CRM-111 T2.4.1 (docs/BACKLOG.md) — le classement situe l'affaire par son plus ancien rattachement (docs/SPEC-rattachements.md §5)
// @spec CRM-111 T6.1 (docs/BACKLOG.md) — l'arbre : les non classés, puis le nœud « Affaires » (docs/SPEC-rattachements.md §7,
//       décisions 657 et 818 ; docs/DESIGN_SYSTEM.md §5.4, « Les affaires hors de l'arborescence »)
// @spec CRM-141 (docs/BACKLOG.md) — tranche T4 : la liste lit les pastilles posées de chaque message, et le filtre
//       `pastille` retient les messages qui la portent — docs/SPEC-mail-subsystem.md §31.7 ; docs/DESIGN_SYSTEM.md §5.103
// @spec CRM-155 (docs/BACKLOG.md) — tranche T1 : le filtre prend PLUSIEURS pastilles, en OU — les messages qui portent au
//       moins l'une d'elles, posée (docs/SPEC-mail-subsystem.md §31.12.2 ; décisions 943 et 948)
// @spec CRM-159 (docs/BACKLOG.md) — tranche T2 : la liste lue par `rpc/inbox_messages`, qui porte tous ses filtres et
//       écarte les fils masqués par une pastille cachée ; la mention des fils masqués (`rpc/inbox_hidden_counts`) —
//       docs/SPEC-mail-subsystem.md §31.13.4, §31.13.5 ; décisions 957 et 958
//
// Ce module ne rend rien : il **lit, réduit et classe**. La séparation est ce qui rend la
// réduction du HTML, la construction de l'arbre et la classification des refus vérifiables
// **sans navigateur**.
//
// AUCUNE DE CES FONCTIONS N'APPLIQUE UN DROIT : la visibilité est tenue par la RLS (§18.1), et une
// requête qui ne rapporte rien est un refus déjà appliqué, non une erreur.

import { useCallback, useEffect, useRef, useState } from 'react'
import { classerErreur, enChargement, enErreur, pret, type ErreurDonnees, type EtatAsync } from './async'
import type { Database } from './database.types'
import { premierRattachement } from './rattachements'
import { cleFil, lireFilsEndormis, type FilsEndormis } from './sommeil-fil'
import { idsPosees } from './pastilles-message'
import type { ClientCrm } from './supabase'

/**
 * Un client absent n'est pas une panne réseau : c'est une configuration incomplète, et la nommer
 * ainsi évite de proposer un « réessayer » qui ne peut rien changer (docs/SPEC-webapp.md §6.4).
 */
const CONFIGURATION_ABSENTE = { nature: 'unknown', detail: 'configuration_absente' } as const

/**
 * Colonnes réellement demandées pour la LISTE — et `body_html` n'en fait toujours pas partie.
 *
 * Une liste affiche un expéditeur, un objet et une date. Rapporter le corps de chaque message pour
 * n'en montrer aucun multiplierait le poids de la réponse par la taille des courriers.
 *
 * TROIS COLONNES AJOUTÉES PAR LA TRANCHE 2 e (docs/SPEC-cards.md §16.15.3), et chacune est
 * NÉCESSAIRE : sans `references_ids` et `rfc822_message_id`, aucune clé de fil ne se calcule — la
 * décision du §16.14.2 laisse cette clé hors des colonnes de la table ; sans `workspace_id`, cette
 * clé ne se rattache à aucun workspace, et la mesure 5 du §16.14.1 interdit de l'ignorer.
 */
// UNE SEULE CHAÎNE LITTÉRALE, JAMAIS UNE CONCATÉNATION : `supabase-js` infère le type des lignes
// rendues à partir du littéral lui-même, et un `+` le réduit à `string` — la réponse devient alors
// `GenericStringError` et tout appelant cesse de compiler. Mesuré en ajoutant les trois colonnes.
//
// `is_read` est la colonne calculée de la tranche 2 (§18 bis.3) : l'état de lecture DE L'APPELANT, rendu par la base
// avec la ligne, sans jointure ni seconde requête.
export const COLONNES_LISTE =
	'id, workspace_id, card_id, classification, subject, from_address, from_name, received_at, references_ids, rfc822_message_id, is_read'

/**
 * Colonnes du panneau de lecture. Le corps y est demandé, puisqu'il y est montré.
 *
 * `suggested_card_id` REJOINT CETTE LISTE ET NON `COLONNES_LISTE` (docs/SPEC-contacts.md §8.8.3) :
 * la liste ne montre aucune suggestion — le §5.4 bis du design system y tient une densité que la
 * sous-tranche 2 bis ne défait pas —, et rapporter la colonne pour cinquante messages afin de n'en
 * afficher aucun contredirait le motif écrit en tête de `COLONNES_LISTE`.
 *
 * `suggested_at` N'EST PAS DEMANDÉE, et c'est une règle, pas un oubli : l'écran ne l'affiche nulle
 * part (§8.8.5), et demander une colonne qu'aucune surface ne rend laisserait croire qu'elle sert.
 */
// `bcc_addresses` — `CRM-058` tranche 2 §19 bis.2 point 2 : la copie cachée d'un message ENVOYÉ, lisible dans l'affaire.
// `mailbox_trash_permitted` — `CRM-138` T3 (§29.1, migration `0181`) : la capacité d'effacer aussi le message dans sa boîte
// mail, rendue par la base avec la ligne, et lue ici seulement : la case de la confirmation ne vit que sur le message ouvert.
/**
 * `CRM-141` T4 — les colonnes de la LISTE de l'inbox : celles de `COLONNES_LISTE`, et les pastilles du message, embarquées
 * dans la même requête (docs/SPEC-mail-subsystem.md §31.7). Une seule chaîne littérale, pour la même raison que plus haut.
 * `COLONNES_LISTE` reste sans elles : la timeline d'une affaire et les autres lecteurs n'en montrent aucune.
 */
export const COLONNES_LISTE_INBOX =
	'id, workspace_id, card_id, classification, subject, from_address, from_name, received_at, references_ids, rfc822_message_id, is_read, pastilles:mail_message_labels(label_id, applied)'

export const COLONNES_MESSAGE = `${COLONNES_LISTE}, to_addresses, cc_addresses, bcc_addresses, body_text, body_html, sent_at, suggested_card_id, mailbox_trash_permitted, direction, body_skip_reason, raw_size_bytes`

type LigneMessage = Database['public']['Tables']['mail_messages']['Row']

export type MessageListe = {
	readonly id: string
	/** Le workspace du message : la moitié de la clé d'un fil (docs/SPEC-cards.md §16.15.3). */
	readonly workspaceId: string
	/** La racine RFC 5322 du fil, calculée par `cleFil` — une définition, deux langages (§16.15.2). */
	readonly cleFil: string
	readonly cardId: string | null
	readonly classement: LigneMessage['classification']
	readonly objet: string
	readonly expediteur: string
	/** L'adresse SEULE — le libellé porte « Nom <adresse> », qu'un champ « À » ne saurait pas lire. */
	readonly expediteurAdresse: string
	readonly recuLe: string
	/** Lu PAR L'APPELANT (§18 bis.2) ; un message envoyé l'est toujours. */
	readonly lu: boolean
	/**
	 * `CRM-141` T4 : les pastilles POSÉES du message, par identifiant (§31.7). Présentes sur les lignes de la liste de
	 * l'inbox seulement ; absentes ailleurs, où aucune surface ne les montre.
	 */
	readonly pastilles?: readonly string[]
}

export type PieceJointe = {
	readonly id: string
	readonly nom: string
	readonly type: string
	readonly taille: number
	readonly chemin: string
	readonly statutAnalyse: Database['public']['Tables']['mail_attachments']['Row']['av_status']
	/** `CRM-143` : pourquoi une pièce `skipped` n'a pas été analysée — `scanner_unavailable` ou `too_large`. */
	readonly raisonNonAnalyse: string | null
	/** `CRM-143` : la réception, d'où se lit une analyse `pending` trop longue (docs/SPEC-pieces-jointes.md §17.3). */
	readonly recueLe: string
	/** `CRM-143` : la personne a confirmé le risque de cette pièce non analysée — une ligne que la base porte. */
	readonly confirmee: boolean
	/** `CRM-140` : le `Content-ID` de la partie, sans chevrons — ce qu'une image `cid:` du corps désigne (§30.6). */
	readonly contentId: string | null
}

/**
 * `CRM-143` T4 : les colonnes d'une pièce, et SA confirmation. La RLS de `mail_attachment_risk_acknowledgments` ne rend que
 * celles de la personne : une liste non vide dit qu'ELLE a confirmé, jamais une collègue (docs/SPEC-pieces-jointes.md
 * §17.3).
 */
export const COLONNES_PIECE =
	'id, filename, mime_type, size_bytes, storage_path, av_status, av_skip_reason, created_at, content_id, mail_attachment_risk_acknowledgments(user_id)' as const

type LignePiece = {
	readonly id: string
	readonly filename: string
	readonly mime_type: string
	readonly size_bytes: number
	readonly storage_path: string
	readonly av_status: string
	readonly av_skip_reason: string | null
	readonly created_at: string
	readonly content_id: string | null
	readonly mail_attachment_risk_acknowledgments: readonly unknown[] | null
}

/** Une ligne de `mail_attachments`, dans la forme de l'écran. */
export function pieceDepuisLigne(ligne: LignePiece): PieceJointe {
	return {
		id: ligne.id,
		nom: ligne.filename,
		type: ligne.mime_type,
		taille: ligne.size_bytes,
		chemin: ligne.storage_path,
		statutAnalyse: ligne.av_status,
		raisonNonAnalyse: ligne.av_skip_reason,
		recueLe: ligne.created_at,
		confirmee: (ligne.mail_attachment_risk_acknowledgments?.length ?? 0) > 0,
		contentId: ligne.content_id,
	}
}

export type MessageComplet = MessageListe & {
	readonly destinataires: readonly string[]
	readonly copies: readonly string[]
	/** La copie cachée d'un message envoyé — toujours vide pour un message reçu (§19 bis.2 point 2). */
	readonly copiesCachees: readonly string[]
	readonly corps: string
	/** Vrai lorsque le corps texte a été RÉDUIT depuis du HTML (§18.4) : c'est alors le repli du cadre, non sa source. */
	readonly corpsReduitDepuisHtml: boolean
	/** `CRM-140` (§30.2) : le HTML reçu, que le panneau nettoie et sert à son cadre ; `null` pour un message sans HTML. */
	readonly corpsHtml: string | null
	readonly pieces: readonly PieceJointe[]
	/**
	 * L'affaire SUGGÉRÉE par la règle 3 du classement (docs/SPEC-contacts.md §8.1, §8.8).
	 *
	 * C'est un INDICE, jamais un fait : la colonne ne vit que sur un message non classé, et elle
	 * n'accorde aucun droit. Nulle lorsque la règle 3 ne s'est pas déclenchée — le cas ordinaire.
	 */
	readonly suggestionCardId: string | null
	/**
	 * `CRM-138` T3 (§29.1) : la base permet-elle d'effacer aussi ce message dans une de ses boîtes mail ? `true` seulement
	 * quand elle l'a rendu vrai ; une valeur absente vaut `false` — la case n'est alors pas offerte, et la base refuserait.
	 */
	readonly effacableDansBoite: boolean
	/** `CRM-141` T4 (§31.4) : un mail envoyé n'est pas évalué — ni état ni « Réévaluer les pastilles ». */
	readonly envoye: boolean
	/**
	 * `INC-393` (docs/SPEC-mail-subsystem.md §38.5, §38.7) : pourquoi le CORPS de ce message n'a pas été lu — `too_large` pour un message annoncé au-dessus de la borne d'import (seuls ses en-têtes
	 * sont gardés) ; `null` pour un message lu en entier. La base l'écrit avec `tailleAnnoncee` : jamais l'un sans l'autre.
	 */
	readonly corpsIgnore: 'too_large' | null
	/** `INC-393` : la taille ANNONCÉE du message non lu, en octets ; `null` pour un message lu en entier. */
	readonly tailleAnnoncee: number | null
}

/** Objet de repli, jamais une chaîne vide : une ligne sans intitulé serait un trou dans la liste. */
export const OBJET_ABSENT = '(sans objet)'

const nomAffiche = (adresse: string, nom: string | null): string =>
	nom !== null && nom.trim() !== '' ? `${nom.trim()} <${adresse}>` : adresse

type ChampsListe = Pick<
	LigneMessage,
	| 'id'
	| 'workspace_id'
	| 'card_id'
	| 'classification'
	| 'subject'
	| 'from_address'
	| 'from_name'
	| 'received_at'
	| 'references_ids'
	| 'rfc822_message_id'
	| 'is_read'
>

/** `CRM-159` : une ligne de `rpc/inbox_messages` sous `COLONNES_LISTE_INBOX` — les champs de la liste et ses pilules. */
type LigneListeInbox = ChampsListe & {
	readonly pastilles: readonly { readonly label_id: string; readonly applied: boolean }[] | null
}

/** Projette une ligne de la base en une ligne de liste. */
export function projeterMessage(ligne: ChampsListe): MessageListe {
	return {
		id: ligne.id,
		workspaceId: ligne.workspace_id,
		// LA CLÉ EST CALCULÉE ICI, UNE SEULE FOIS PAR MESSAGE : la recalculer à chaque rendu de
		// ligne exposerait deux définitions au même endroit, et le §16.15.2 n'en veut qu'une.
		cleFil: cleFil(ligne.references_ids, ligne.rfc822_message_id),
		cardId: ligne.card_id,
		classement: ligne.classification,
		objet: ligne.subject !== null && ligne.subject.trim() !== '' ? ligne.subject : OBJET_ABSENT,
		expediteur: nomAffiche(ligne.from_address, ligne.from_name),
		expediteurAdresse: ligne.from_address,
		recuLe: ligne.received_at,
		// `null` N'EST PAS « lu » : la colonne calculée rend toujours un booléen, et une valeur absente ne doit pas
		// effacer un non lu. L'écran montre alors l'état qui invite à ouvrir, jamais celui qui le cache.
		lu: ligne.is_read === true,
	}
}

// =================================================================================================
// La réduction du HTML en texte — §18.4
// =================================================================================================
//
// LE HTML D'UN EXPÉDITEUR N'EST JAMAIS INJECTÉ DANS LE DOM, et ce n'est pas une limitation
// temporaire : ce serait lui accorder l'exécution de scripts, le chargement d'images distantes —
// donc le pistage à l'ouverture — et la réécriture de l'écran autour de son propre message.
//
// LA RÉDUCTION N'EST PAS UN ASSAINISSEMENT. Elle ne prétend pas rendre du HTML sûr ; elle le
// remplace par du texte. La différence est essentielle : un assainisseur qui laisse passer une
// balise a un défaut, une réduction qui laisse passer une balise produit du texte inesthétique.

const ENTITES: ReadonlyArray<readonly [RegExp, string]> = [
	[/&nbsp;/gi, ' '],
	[/&amp;/gi, '&'],
	[/&lt;/gi, '<'],
	[/&gt;/gi, '>'],
	[/&quot;/gi, '"'],
	[/&#0*39;|&apos;/gi, "'"],
]

/**
 * Les deux retraits qui portent la garantie du §18.4, NOMMÉS plutôt qu'écrits en ligne.
 *
 * Ce ne sont pas des constantes de confort : un harnais doit pouvoir les neutraliser une par une
 * pour vérifier que la preuve les voit tomber. Une expression noyée dans une chaîne d'appels ne
 * se dégrade pas proprement, et une dégradation qui ne s'applique pas rend un contrôle vert pour
 * la mauvaise raison.
 */
const SCRIPTS_ET_STYLES = /<(script|style)\b[^>]*>[\s\S]*?<\/\1>/gi
const BALISES = /<[^>]+>/g

/**
 * Réduit un corps HTML en texte lisible.
 *
 * Les contenus de `<script>` et `<style>` sont retirés **avec leur balise** : les laisser
 * produirait du code source au milieu d'un courrier. Les balises de bloc deviennent des retours à
 * la ligne, faute de quoi un message entier arriverait sur une seule ligne.
 */
export function reduireHtmlEnTexte(html: string): string {
	let texte = html
		.replace(SCRIPTS_ET_STYLES, '')
		.replace(/<br\s*\/?>/gi, '\n')
		.replace(/<\/(p|div|tr|li|h[1-6]|blockquote)\s*>/gi, '\n')
		.replace(BALISES, '')
	for (const [motif, remplacement] of ENTITES) texte = texte.replace(motif, remplacement)
	return texte
		.split('\n')
		.map((ligne) => ligne.replace(/[ \t ]+/g, ' ').trim())
		.join('\n')
		.replace(/\n{3,}/g, '\n\n')
		.trim()
}

/**
 * Le corps à afficher, et d'où il vient.
 *
 * `body_text` est préféré **quand il existe et n'est pas vide** : c'est le texte que l'expéditeur a
 * lui-même composé, et le réduire depuis le HTML donnerait un résultat moins fidèle.
 */
export function corpsAffichable(
	texte: string | null,
	html: string | null,
): { readonly corps: string; readonly reduitDepuisHtml: boolean } {
	if (texte !== null && texte.trim() !== '') return { corps: texte.trim(), reduitDepuisHtml: false }
	if (html !== null && html.trim() !== '') {
		return { corps: reduireHtmlEnTexte(html), reduitDepuisHtml: true }
	}
	return { corps: '', reduitDepuisHtml: false }
}

// =================================================================================================
// L'arborescence — §18.3
// =================================================================================================

// `nonLus` (tranche 2, §18 bis.2 point 6) S'AJOUTE à `nombre` et ne le remplace pas : le total reste (décision 716).

export type NoeudCard = {
	readonly id: string
	readonly titre: string
	readonly nombre: number
	readonly nonLus: number
}

/**
 * `CRM-111` T6.1 (décisions 657 et 818, docs/DESIGN_SYSTEM.md §5.4) : les affaires ne se rangent plus sous leurs tracks et
 * leurs channels — le dossier d'une affaire vit sous `CRM/Affaires/`, et une affaire partagée n'en a qu'un. L'arbre porte
 * les non classés, puis le nœud « Affaires » et ses affaires.
 */
export type NoeudAffaires = {
	readonly nombre: number
	readonly nonLus: number
	readonly cards: readonly NoeudCard[]
}

export type ArbreInbox = {
	readonly nonClasses: number
	readonly nonClassesNonLus: number
	readonly affaires: NoeudAffaires
}

type LigneArbre = Database['public']['Functions']['inbox_arborescence']['Returns'][number]

/**
 * Construit l'arbre depuis les lignes plates rendues par la base.
 *
 * LE CUMUL DU NŒUD « Affaires » EST CALCULÉ ICI, et non demandé à la base : c'est la somme de ses affaires, que le
 * client tient déjà.
 *
 * L'ORDRE VIENT DE LA BASE et n'est pas retrié ici : la fonction ordonne les affaires par titre puis par identifiant, et
 * refaire ce tri côté client ferait diverger deux définitions du même ordre.
 */
export function construireArbre(lignes: readonly LigneArbre[]): ArbreInbox {
	let nonClasses = 0
	let nonClassesNonLus = 0
	let nombre = 0
	let nonLus = 0
	const cards: NoeudCard[] = []

	for (const ligne of lignes) {
		if (ligne.card_id === null) {
			nonClasses = Number(ligne.nombre)
			nonClassesNonLus = Number(ligne.unread_count)
			continue
		}
		const compte = Number(ligne.nombre)
		const nonLusCard = Number(ligne.unread_count)
		nombre += compte
		nonLus += nonLusCard
		cards.push({ id: ligne.card_id, titre: ligne.card_title ?? '', nombre: compte, nonLus: nonLusCard })
	}

	return { nonClasses, nonClassesNonLus, affaires: { nombre, nonLus, cards } }
}

/** Ce que le premier panneau désigne. `null` : rien n'est encore choisi, et c'est un état normal. */
export type Selection = { readonly genre: 'non-classes' } | { readonly genre: 'card'; readonly cardId: string }

export const MEME_SELECTION = (a: Selection | null, b: Selection | null): boolean => {
	if (a === null || b === null) return a === b
	if (a.genre !== b.genre) return false
	return a.genre !== 'card' || b.genre !== 'card' || a.cardId === b.cardId
}

// =================================================================================================
// Les lectures
// =================================================================================================

/**
 * Nombre maximal de messages rapportés par la liste.
 *
 * BORNE EXPLICITE PLUTÔT QUE LIMITE IMPLICITE : PostgREST en impose déjà une, et s'y fier laisserait
 * l'écran dépendre d'une configuration de serveur. L'écran DIT quand il tronque (`CLAUDE.md` §21).
 */
export const MESSAGES_PAR_PAGE = 50

export type PageMessages = {
	readonly messages: readonly MessageListe[]
	/** Vrai lorsque la page est pleine : d'autres messages existent, et l'écran le dit. */
	readonly tronquee: boolean
}

/**
 * Le dossier où un message se trouve — l'amorce du paramètre `?message=` (§15).
 *
 * @spec CRM-065 (docs/BACKLOG.md) — sous-tranche 2c : l'inbox adressable
 * @spec docs/SPEC-recherche.md §15 (ce que 2c livre), M16 (un message porte son affaire quand il
 *       est classé, et rien quand il ne l'est pas)
 *
 * ELLE NE LIT QUE DEUX COLONNES, et jamais le message entier : l'écran le relira de toute façon par
 * `useMessage` une fois la sélection posée. Demander ici le corps et les adresses ferait rapporter
 * deux fois le même courrier pour n'en employer qu'un identifiant.
 *
 * UN IDENTIFIANT INCONNU, UN IDENTIFIANT MAL FORMÉ ET UN MESSAGE QUE LA RLS FERME RENDENT TOUS
 * `null`, ET C'EST LA RÈGLE DE DISCRÉTION (docs/SPEC-permissions-rls.md §7) : un refus ne se
 * distingue pas d'une absence. L'appelant ouvre alors l'inbox sans sélection, comme si le paramètre
 * n'avait pas été écrit — jamais une erreur, qui apprendrait à l'utilisateur qu'un message existe
 * là où il n'a pas le droit de le savoir.
 *
 * L'ERREUR DE TRANSPORT REND `null` ELLE AUSSI, et ce n'est pas un `catch` vide : la valeur est la
 * même que celle d'une absence parce que la CONSÉQUENCE est la même — on arrive sur sa boîte. Un
 * bandeau d'erreur pour une amorce que l'utilisateur n'a pas demandée serait un bruit, et l'écran
 * porte déjà les siens pour l'arbre, la liste et le message.
 */
export async function lireDossierDuMessage(
	client: ClientCrm | null,
	id: string,
): Promise<Selection | null> {
	if (client === null) return null
	try {
		const reponse = await client.from('mail_messages').select('id, card_id').eq('id', id).limit(1)
		if (reponse.error !== null) return null
		const ligne = reponse.data[0]
		if (ligne === undefined) return null
		// M16 : `card_id` est nul tant que le message n'est pas classé, et le seed porte les deux cas.
		// Une amorce qui ne vaudrait que pour les messages classés laisserait la moitié de la famille
		// `message` de la palette sans dossier.
		return ligne.card_id === null
			? { genre: 'non-classes' }
			: { genre: 'card', cardId: ligne.card_id }
	} catch {
		return null
	}
}

/**
 * Le message concerne-t-il la personne (`concerns_me`, §27.2) ? `null` s'il ne se lit pas.
 *
 * `CRM-139` (§27.4) : l'adresse d'un message l'emporte sur la case. L'écran ne pose cette question que lorsque le filtre
 * s'applique, pour savoir s'il doit décocher la case afin de montrer le message demandé.
 */
export async function messageMeConcerne(client: ClientCrm | null, id: string): Promise<boolean | null> {
	if (client === null) return null
	try {
		const reponse = await client.from('mail_messages').select('id, concerns_me').eq('id', id).limit(1)
		if (reponse.error !== null) return null
		const ligne = reponse.data[0]
		return ligne === undefined ? null : ligne.concerns_me === true
	} catch {
		return null
	}
}

/**
 * Lit l'arborescence des dossiers, avec les compteurs de l'appelant.
 *
 * `seulementMoi` (`CRM-139`, §27.3) : les compteurs ne comptent que le courrier qui concerne la personne.
 */
export async function lireArborescence(
	client: ClientCrm | null,
	/** `CRM-161` T1 (§35.2) : l'espace dont on lit l'inbox — la base n'en rend pas d'autre. */
	idWorkspace: string,
	seulementMoi = false,
): Promise<EtatAsync<ArbreInbox>> {
	if (client === null) return enErreur(CONFIGURATION_ABSENTE)
	try {
		const reponse = await client.rpc('inbox_arborescence', { p_workspace_id: idWorkspace, p_only_me: seulementMoi })
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		return pret(construireArbre(reponse.data ?? []))
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/**
 * Lit les messages d'un dossier, du plus récent au plus ancien.
 *
 * `seulementMoi` (`CRM-139`, §27.3) : seuls les messages qui concernent la personne. Le filtre porte sur les MESSAGES ;
 * le groupement en fils se fait ensuite, sur ce qui reste.
 */
export async function lireMessages(
	client: ClientCrm | null,
	/** `CRM-161` T1 (§35.2) : l'espace dont on lit l'inbox. */
	idWorkspace: string,
	selection: Selection,
	seulementMoi = false,
	pastilles: readonly string[] = [],
	/** `CRM-156` T4 (§32.9) : l'adresse du filtre par expéditeur, déjà lue par `lireExpediteurFiltre` ; `null` sans filtre. */
	expediteur: string | null = null,
): Promise<EtatAsync<PageMessages>> {
	if (client === null) return enErreur(CONFIGURATION_ABSENTE)
	try {
		// `CRM-159` (§31.13.4) : la liste est lue par la FONCTION de la base, qui porte tous ses filtres — le dossier,
		// « Seulement moi » (`concerns_me`), les pastilles en OU, l'expéditeur sans casse — et écarte les fils masqués par
		// une pastille cachée, sauf si l'une d'elles est activée. Le filtre s'applique AVANT la limite : le client ne
		// compose plus la règle. Les colonnes et l'embarquement des pilules sont ceux de `CRM-141` T4.
		const reponse = await client
			.rpc('inbox_messages', argumentsDeLaListe(idWorkspace, selection, seulementMoi, pastilles, expediteur, MESSAGES_PAR_PAGE))
			.select(COLONNES_LISTE_INBOX)
			// L'ordre est TOTAL, terminé par `id` : deux messages reçus dans la même milliseconde
			// suffisent à rendre l'affichage instable d'un rechargement à l'autre (décision 185).
			.order('received_at', { ascending: false })
			.order('id', { ascending: false })
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		const lignes = (reponse.data ?? []) as unknown as readonly LigneListeInbox[]
		const messages = lignes.map((ligne) => ({ ...projeterMessage(ligne), pastilles: idsPosees(ligne.pastilles) }))
		return pret({ messages, tronquee: messages.length === MESSAGES_PAR_PAGE })
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/**
 * Les arguments de `inbox_messages` et de `inbox_hidden_counts` (§31.13.4, §31.13.5) : les mêmes filtres, pour que la
 * mention compte ce que la liste écarte. Un argument nul est OMIS — la base prend son défaut (« Non classés », aucun
 * expéditeur). `CRM-161` T1 (§35.2) : l'espace, lui, est toujours passé — la base le refuse absent.
 */
export function argumentsDeLaListe(
	idWorkspace: string,
	selection: Selection,
	seulementMoi: boolean,
	pastilles: readonly string[],
	expediteur: string | null,
	limite?: number,
): {
	p_workspace_id: string
	p_card_id?: string
	p_only_me: boolean
	p_label_ids: string[]
	p_sender?: string
	p_limit?: number
} {
	return {
		p_workspace_id: idWorkspace,
		...(selection.genre === 'card' ? { p_card_id: selection.cardId } : {}),
		p_only_me: seulementMoi,
		p_label_ids: [...pastilles],
		...(expediteur === null ? {} : { p_sender: expediteur }),
		...(limite === undefined ? {} : { p_limit: limite }),
	}
}

/** Une pastille cachée qui masque des fils du dossier, et combien (§31.13.5). */
export type FilsMasques = { readonly idPastille: string; readonly fils: number }

/**
 * `CRM-159` (§31.13.5) — pour chaque pastille cachée non activée, les fils masqués du dossier, sous les mêmes filtres, qui
 * paraîtraient si on l'activait ; dans l'ordre du nom, rendu par la base.
 */
export async function lireFilsMasques(
	client: ClientCrm | null,
	/** `CRM-161` T1 (§35.2) : l'espace dont on lit l'inbox. */
	idWorkspace: string,
	selection: Selection,
	seulementMoi: boolean,
	pastilles: readonly string[],
	expediteur: string | null,
	endormisMontres: boolean,
): Promise<EtatAsync<readonly FilsMasques[]>> {
	if (client === null) return enErreur(CONFIGURATION_ABSENTE)
	try {
		const reponse = await client.rpc('inbox_hidden_counts', {
			...argumentsDeLaListe(idWorkspace, selection, seulementMoi, pastilles, expediteur),
			p_snoozed_shown: endormisMontres,
		})
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		const lignes = (reponse.data ?? []) as readonly { label_id: string; thread_count: number }[]
		return pret(lignes.filter((l) => l.thread_count > 0).map((l) => ({ idPastille: l.label_id, fils: l.thread_count })))
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Lit un message et ses pièces jointes. */
export async function lireMessage(client: ClientCrm | null, id: string): Promise<EtatAsync<MessageComplet>> {
	if (client === null) return enErreur(CONFIGURATION_ABSENTE)
	try {
		const reponse = await client.from('mail_messages').select(COLONNES_MESSAGE).eq('id', id).limit(1)
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		const ligne = reponse.data[0]
		// AUCUNE LIGNE N'EST UN REFUS DÉJÀ APPLIQUÉ, non une erreur (docs/SPEC-webapp.md §6.3) :
		// la RLS rend `200` et zéro ligne. L'écran doit montrer un vide, pas une panne.
		if (ligne === undefined) return enErreur({ nature: 'forbidden', detail: 'message_invisible' })

		const pieces = await client
			.from('mail_attachments')
			.select(COLONNES_PIECE)
			.eq('message_id', id)
			.order('filename')
		if (pieces.error !== null) return enErreur(classerErreur(pieces.status, pieces.error.message))

		const { corps, reduitDepuisHtml } = corpsAffichable(ligne.body_text, ligne.body_html)
		return pret({
			...projeterMessage(ligne),
			destinataires: ligne.to_addresses,
			copies: ligne.cc_addresses,
			copiesCachees: ligne.bcc_addresses ?? [],
			corps,
			corpsReduitDepuisHtml: reduitDepuisHtml,
			corpsHtml: ligne.body_html !== null && ligne.body_html.trim() !== '' ? ligne.body_html : null,
			suggestionCardId: ligne.suggested_card_id,
			effacableDansBoite: ligne.mailbox_trash_permitted === true,
			envoye: ligne.direction === 'outbound',
			// `INC-393` : une raison inconnue — une liste fermée qu'une migration élargirait — ne se lit pas comme « trop volumineux » : le message se montre alors comme un message ordinaire sans corps.
			corpsIgnore: ligne.body_skip_reason === 'too_large' && typeof ligne.raw_size_bytes === 'number' ? 'too_large' : null,
			tailleAnnoncee: typeof ligne.raw_size_bytes === 'number' ? ligne.raw_size_bytes : null,
			pieces: pieces.data.map(pieceDepuisLigne),
		})
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/**
 * Les messages classés dans une card, par identifiant — pour la timeline (§18.6).
 *
 * Un événement `mail_received` porte un `message_id` dans sa charge utile ; la timeline y adjoint
 * l'objet et l'expéditeur. Un message absent de cette table — parce qu'il n'est pas lisible — laisse
 * l'événement s'afficher sans détail : la mémoire ne ment pas, elle se tait.
 */
export async function lireMessagesDeCard(
	client: ClientCrm | null,
	idCard: string,
): Promise<ReadonlyMap<string, MessageListe>> {
	if (client === null) return new Map()
	try {
		const reponse = await client.from('mail_messages').select(COLONNES_LISTE).eq('card_id', idCard)
		if (reponse.error !== null) return new Map()
		return new Map(reponse.data.map((ligne) => [ligne.id, projeterMessage(ligne)]))
	} catch {
		return new Map()
	}
}

// =================================================================================================
// Le classement, et ses refus
// =================================================================================================

export type NatureRefusClassement =
	/** `42501` : l'un des deux droits manque — voir le message, ou écrire dans la card (§18.2). */
	| 'forbidden'
	/** `23514` `card_not_available` : la card est archivée, en corbeille, ou d'un autre workspace. */
	| 'card_indisponible'
	| 'network'
	| 'unknown'

export type RefusClassement = { readonly nature: NatureRefusClassement; readonly detail: string }

/**
 * Classe le refus d'un classement.
 *
 * Les deux refus de droit — message invisible et card non modifiable — partagent volontairement le
 * même code et le même message : les distinguer renseignerait l'appelant sur l'existence d'un
 * message qu'il n'a pas le droit de voir (`docs/SPEC-permissions-rls.md` §7).
 */
export function classerRefusClassement(
	statutHttp: number | undefined,
	code: string | undefined,
	detail: string,
): RefusClassement {
	if (code === '23514') return { nature: 'card_indisponible', detail }
	if (statutHttp === 401 || statutHttp === 403) return { nature: 'forbidden', detail }
	if (statutHttp === undefined || statutHttp === 0) return { nature: 'network', detail }
	return { nature: 'unknown', detail }
}

/** Classe un message dans une card. Rend `null` en cas de succès, le refus sinon. */
export async function classerMessage(
	client: ClientCrm | null,
	idMessage: string,
	idCard: string,
): Promise<RefusClassement | null> {
	if (client === null) return { nature: 'unknown', detail: 'configuration_absente' }
	try {
		const reponse = await client.rpc('classify_message', {
			p_message_id: idMessage,
			p_card_id: idCard,
		})
		if (reponse.error !== null) {
			return classerRefusClassement(reponse.status, reponse.error.code, reponse.error.message)
		}
		return null
	} catch (cause) {
		return classerRefusClassement(undefined, undefined, cause instanceof Error ? cause.message : String(cause))
	}
}

// =================================================================================================
// Le déclassement — `CRM-055` tranche 2, docs/SPEC-mail-subsystem.md §16.5
// =================================================================================================

/**
 * Retire un message de l'affaire où il était classé.
 *
 * CE MODULE N'ANTICIPE AUCUN DROIT (`CLAUDE.md` §10). Il envoie, puis TRADUIT ce qu'il reçoit : la
 * règle vit dans `public.unclassify_message`, qui exige LES DEUX MÊMES droits que le classement —
 * voir le message, écrire la card —, jamais ici. Aucune commande n'est éteinte d'avance selon le
 * rôle (`docs/DESIGN_SYSTEM.md` §5.3, §5.13, §5.16, §5.21, §5.23, §5.25, §5.27, §5.28).
 *
 * LE DICTIONNAIRE DES REFUS EST CELUI DU CLASSEMENT, ET C'EST VOULU : les deux gestes opposent les
 * deux mêmes refus de droit, indistinguables à dessein (§7 des permissions). `card_indisponible`
 * n'y est simplement jamais rendu — le déclassement ne vise aucune card, il quitte celle où le
 * message se trouve —, et le nommer dans un second dictionnaire aurait inventé un refus que la
 * fonction ne lève pas.
 *
 * ELLE REND `{ refus: null, cardQuittee }` EN CAS DE SUCCÈS, et `cardQuittee` peut valoir `null` :
 * c'est la ligne e du §16.5.2, un message déjà non classé. L'appelant a besoin de cette valeur
 * parce que le geste peut lui retirer la visibilité du message dans le même mouvement (§16.5.2,
 * mesure 2) : une relecture derrière l'appel ne lui apprendrait plus rien.
 */
export type ResultatDeclassement =
	| { readonly refus: null; readonly cardQuittee: string | null }
	| { readonly refus: RefusClassement; readonly cardQuittee: null }

export async function declasserMessage(
	client: ClientCrm | null,
	idMessage: string,
): Promise<ResultatDeclassement> {
	if (client === null) {
		return { refus: { nature: 'unknown', detail: 'configuration_absente' }, cardQuittee: null }
	}
	try {
		const reponse = await client.rpc('unclassify_message', { p_message_id: idMessage })
		if (reponse.error !== null) {
			return {
				refus: classerRefusClassement(reponse.status, reponse.error.code, reponse.error.message),
				cardQuittee: null,
			}
		}
		return { refus: null, cardQuittee: reponse.data ?? null }
	} catch (cause) {
		return {
			refus: classerRefusClassement(
				undefined,
				undefined,
				cause instanceof Error ? cause.message : String(cause),
			),
			cardQuittee: null,
		}
	}
}

// =================================================================================================
// Lu / non lu — tranche 2, §18 bis.3
// =================================================================================================

/**
 * Le plafond d'un marquage, celui de `mark_messages_read` : au-delà, la base refuse (`too_many_messages`). Une page de
 * la liste en porte au plus `MESSAGES_PAR_PAGE`, très en deçà.
 */
export const MARQUAGE_MAX = 200

/** Un fil est non lu dès qu'un de ses messages l'est (§18 bis.2 point 4). */
export const filEstNonLu = (messages: readonly Pick<MessageListe, 'lu'>[]): boolean =>
	messages.some((message) => !message.lu)

/**
 * Les identifiants à marquer en ouvrant un fil, ou en marquant tout : les seuls NON LUS. Un fil déjà lu n'appelle
 * donc rien, et l'ouverture d'une ligne lue ne coûte aucune écriture.
 */
export const idsNonLus = (messages: readonly Pick<MessageListe, 'id' | 'lu'>[]): string[] =>
	messages.filter((message) => !message.lu).map((message) => message.id)

/** Le seuil de la pastille : au-delà, elle écrit « 99+ » et le nom accessible garde le compte (§5.4 quinquies). */
export const PASTILLE_MAX = 99

/** Le texte de la pastille des non lus, ou `null` à zéro — elle est alors absente (§5.4 quinquies). */
export function textePastille(nonLus: number): string | null {
	if (!(nonLus > 0)) return null
	return nonLus > PASTILLE_MAX ? `${PASTILLE_MAX}+` : String(nonLus)
}

/** `null` : le marquage est enregistré. Sinon l'erreur, et l'écran NE CHANGE PAS l'état affiché (§18 bis.4). */
export type ResultatMarquage = ErreurDonnees | null

/**
 * Marque lus, pour l'appelant, les messages donnés — ouvrir un fil, ou « Tout marquer comme lu ».
 *
 * UN MESSAGE INVISIBLE OU ENVOYÉ EST IGNORÉ PAR LA BASE SANS ERREUR (discrétion, §18 bis.3) : le nombre rendu n'est donc
 * pas un contrôle, et l'écran relit la liste plutôt que de le comparer. Une liste vide n'appelle rien.
 */
export async function marquerLus(client: ClientCrm | null, ids: readonly string[]): Promise<ResultatMarquage> {
	if (ids.length === 0) return null
	if (client === null) return CONFIGURATION_ABSENTE
	try {
		const reponse = await client.rpc('mark_messages_read', { p_message_ids: [...ids].slice(0, MARQUAGE_MAX) })
		return reponse.error === null ? null : classerErreur(reponse.status, reponse.error.message)
	} catch (cause) {
		return classerErreur(undefined, cause instanceof Error ? cause.message : String(cause))
	}
}

/** Remet non lu, pour l'appelant, le message affiché (§18 bis.2 point 4). */
export async function marquerNonLu(client: ClientCrm | null, id: string): Promise<ResultatMarquage> {
	if (client === null) return CONFIGURATION_ABSENTE
	try {
		const reponse = await client.rpc('mark_message_unread', { p_message_id: id })
		return reponse.error === null ? null : classerErreur(reponse.status, reponse.error.message)
	} catch (cause) {
		return classerErreur(undefined, cause instanceof Error ? cause.message : String(cause))
	}
}

/**
 * Une URL de téléchargement, valable quelques minutes.
 *
 * ELLE N'EST DEMANDÉE QUE POUR UNE PIÈCE `clean`, et le serveur refuserait les autres de toute
 * façon (§18.5). L'écran n'affiche pas de bouton grisé : un bouton qui promet ce que le serveur
 * refusera est pire qu'un bouton absent (docs/DESIGN_SYSTEM.md §5.4).
 */
export const VALIDITE_LIEN_SECONDES = 300

export async function urlPieceJointe(client: ClientCrm | null, chemin: string): Promise<string | null> {
	if (client === null) return null
	try {
		const reponse = await client.storage
			.from('mail-attachments')
			.createSignedUrl(chemin, VALIDITE_LIEN_SECONDES)
		if (reponse.error !== null || reponse.data === null) return null
		return reponse.data.signedUrl
	} catch {
		return null
	}
}

// =================================================================================================
// Les hooks — même contrat de relecture que le fil de commentaires (CRM-043)
// =================================================================================================

type Relecture<T> = {
	readonly etat: EtatAsync<T>
	readonly recharger: () => void
	readonly reprendre: () => void
}

/**
 * Charge une valeur et sait la relire.
 *
 * LE RANG EST PRIS PAR LECTURE, ET NON PAR ABONNEMENT : deux lectures lancées coup sur coup
 * peuvent revenir dans le désordre, et la plus ancienne écraserait alors la plus récente — défaut
 * mesuré sur le fil de commentaires, où un commentaire supprimé réapparaissait une fois sur trois.
 *
 * L'ÉTAT DE CHARGEMENT N'EST POSÉ QUE S'IL N'Y A RIEN À MONTRER : une relecture qui viderait
 * l'écran le temps de sa réponse ferait clignoter la liste à chaque classement.
 */
function useLecture<T>(charger: () => Promise<EtatAsync<T>>, cles: readonly unknown[]): Relecture<T> {
	const [etat, setEtat] = useState<EtatAsync<T>>(enChargement)
	const [tentative, setTentative] = useState(0)
	const courant = useRef(0)
	const relecture = useRef<() => void>(() => {})
	const chargerRef = useRef(charger)
	chargerRef.current = charger

	useEffect(() => {
		++courant.current
		setEtat(enChargement)
		const lire = () => {
			const rang = ++courant.current
			setEtat((precedent) => (precedent.statut === 'pret' ? precedent : enChargement()))
			void (async () => {
				const resultat = await chargerRef.current()
				if (rang !== courant.current) return
				setEtat(resultat)
			})()
		}
		relecture.current = lire
		lire()
		return () => {
			++courant.current
		}
		// eslint-disable-next-line react-hooks/exhaustive-deps
	}, [...cles, tentative])

	const recharger = useCallback(() => {
		relecture.current()
	}, [])
	const reprendre = useCallback(() => {
		setTentative((precedent) => precedent + 1)
	}, [])
	return { etat, recharger, reprendre }
}

/** Une lecture qui n'est pas encore demandée : elle reste en chargement, sans requête, jusqu'à ce qu'elle le soit. */
const EN_ATTENTE = new Promise<never>(() => {})

/**
 * `seulementMoi` à `null` (`CRM-139`, §27.4) : on ne sait pas encore si le filtre s'applique. L'arborescence reste en
 * chargement plutôt que de montrer un instant tout le courrier puis de le retirer.
 */
export function useArborescence(
	client: ClientCrm | null,
	/** `CRM-161` T1 (§35.6) : `null` tant que l'espace n'est pas lu — la lecture attend, elle ne part pas sans lui. */
	idWorkspace: string | null,
	seulementMoi: boolean | null = false,
): Relecture<ArbreInbox> {
	return useLecture(
		() => (seulementMoi === null || idWorkspace === null ? EN_ATTENTE : lireArborescence(client, idWorkspace, seulementMoi)),
		[client, idWorkspace, seulementMoi],
	)
}

export function useMessages(
	client: ClientCrm | null,
	/** `CRM-161` T1 (§35.6) : `null` tant que l'espace n'est pas lu — la lecture attend. */
	idWorkspace: string | null,
	selection: Selection | null,
	seulementMoi: boolean | null = false,
	/** `CRM-155` : les pastilles du filtre ; `null` tant qu'elles ne sont pas connues — la lecture attend (§31.12.3). */
	pastilles: readonly string[] | null = [],
	/** `CRM-156` T4 (§32.9) : l'adresse du filtre par expéditeur ; `null` sans filtre. */
	expediteur: string | null = null,
): Relecture<PageMessages> {
	const cle = selection === null ? '' : selection.genre === 'card' ? selection.cardId : 'non-classes'
	// Une clé de dépendance stable : la liste est recréée à chaque rendu, ses valeurs non ; `useLecture` relit la dernière
	// fonction de chargement, qui porte donc les pastilles courantes.
	const clePastilles = pastilles === null ? null : pastilles.join(',')
	return useLecture(
		async () =>
			selection === null
				? pret({ messages: [], tronquee: false })
				: seulementMoi === null || pastilles === null || idWorkspace === null
					? EN_ATTENTE
					: lireMessages(client, idWorkspace, selection, seulementMoi, pastilles, expediteur),
		[client, idWorkspace, cle, seulementMoi, clePastilles, expediteur],
	)
}

/**
 * `CRM-159` (§31.13.5) — la mention des fils masqués, sous les MÊMES filtres que la liste. Elle se relit avec la liste :
 * `relue` est l'état de la liste, dont chaque relecture change l'identité — un geste qui relit la liste relit la mention.
 */
export function useFilsMasques(
	client: ClientCrm | null,
	/** `CRM-161` T1 (§35.6) : `null` tant que l'espace n'est pas lu. */
	idWorkspace: string | null,
	selection: Selection | null,
	seulementMoi: boolean | null,
	pastilles: readonly string[] | null,
	expediteur: string | null,
	endormisMontres: boolean,
	relue: unknown,
): Relecture<readonly FilsMasques[]> {
	const cle = selection === null ? '' : selection.genre === 'card' ? selection.cardId : 'non-classes'
	const clePastilles = pastilles === null ? null : pastilles.join(',')
	return useLecture(
		async () =>
			selection === null || seulementMoi === null || pastilles === null || idWorkspace === null
				? pret([])
				: lireFilsMasques(client, idWorkspace, selection, seulementMoi, pastilles, expediteur, endormisMontres),
		[client, idWorkspace, cle, seulementMoi, clePastilles, expediteur, endormisMontres, relue],
	)
}

export function useMessage(client: ClientCrm | null, id: string | null): Relecture<MessageComplet | null> {
	return useLecture(async () => (id === null ? pret(null) : lireMessage(client, id)), [client, id])
}

/**
 * Les fils endormis, relus par le MÊME contrat que le reste de l'écran (docs/SPEC-cards.md §16.15.3).
 *
 * UNE SEULE LECTURE PAR CHARGEMENT, non une par message : la table ne porte que les gestes, jamais
 * les messages, et son volume est celui des fils endormis.
 *
 * ELLE N'A PAS D'ÉTAT D'ERREUR PROPRE, et c'est délibéré : `lireFilsEndormis` rend une table vide
 * lorsqu'elle échoue, donc un fil dont l'état est inconnu s'affiche comme éveillé — l'état par
 * défaut, et le moins surprenant. Ajouter ici un second bandeau d'erreur ferait deux messages pour
 * une seule liste, alors que celle des messages porte déjà le sien.
 */
export function useFilsEndormis(client: ClientCrm | null): Relecture<FilsEndormis> {
	return useLecture(async () => pret(await lireFilsEndormis(client)), [client])
}

// =================================================================================================
// Les affaires proposées au classement
// =================================================================================================
//
// `CRM-137` : elles sont lues par la base, `classification_candidates`, dans `candidats-classement.ts`
// (docs/SPEC-mail-subsystem.md §26). `lireCardsClassables` et sa borne de 200 sont retirées avec le `select`.

/**
 * L'affaire d'un message classé, et son adresse dans l'application.
 *
 * LA PILULE MÈNE QUELQUE PART (docs/DESIGN_SYSTEM.md §5.4), et l'adresse d'une card exige les
 * SLUGS de son track et de son channel — `/tracks/:track/:channel/cards/:id`. Ni la liste ni
 * l'arborescence ne les portent : elles nomment, elles n'adressent pas.
 *
 * Rend `null` lorsque la card n'est pas lisible : la pilule disparaît alors, plutôt que de mener à
 * un écran « affaire introuvable » que l'utilisateur croirait cassé.
 */
export async function lireCheminCard(
	client: ClientCrm | null,
	idCard: string,
): Promise<{ readonly titre: string; readonly adresse: string } | null> {
	if (client === null) return null
	try {
		// `CRM-111` T2.4.1 : l'adresse est celle du plus ancien rattachement de l'affaire.
		const card = await client
			.from('cards')
			.select('id, title, card_placements!card_placements_card_fk(id, channel_id, created_at)')
			.eq('id', idCard)
			.limit(1)
		const ligneCard = card.error === null ? card.data[0] : undefined
		if (ligneCard === undefined) return null
		const rattachement = premierRattachement(ligneCard.card_placements)
		if (rattachement === null) return null
		const channel = await client
			.from('channels')
			.select('slug, track_id')
			.eq('id', rattachement.channel_id)
			.limit(1)
		const ligneChannel = channel.error === null ? channel.data[0] : undefined
		if (ligneChannel === undefined) return null
		const track = await client.from('tracks').select('slug').eq('id', ligneChannel.track_id).limit(1)
		const ligneTrack = track.error === null ? track.data[0] : undefined
		if (ligneTrack === undefined) return null
		return {
			titre: ligneCard.title,
			adresse: `/tracks/${ligneTrack.slug}/${ligneChannel.slug}/cards/${idCard}`,
		}
	} catch {
		return null
	}
}
