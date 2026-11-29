// @spec CRM-165 (docs/BACKLOG.md) tranche T3 — les consignes de la plateforme : lues et écrites par les deux fonctions du
//       super-administrateur, leurs deux refus, le geste `connector_instructions_set` ; docs/SPEC-mcp.md §18.3, §18.5
// @spec CRM-162 (docs/BACKLOG.md) tranche T2 — le geste `track_moved` du journal ; docs/SPEC-deplacement-track.md §10
// @spec CRM-161 (docs/BACKLOG.md) tranche T2.a — le refus `identifiant_reserve` dans le dictionnaire fermé (§15.1) ; docs/SPEC-espace-courant.md
// @spec CRM-101 (docs/BACKLOG.md) — tranche T3 : les appels de l'écran de la plateforme et leurs refus
// @spec docs/SPEC-plateforme.md §5.3 (`public.is_superadmin`, aide d'interface), §6 (les fonctions et le dictionnaire
//       des refus), §7 (l'écran) ; docs/DESIGN_SYSTEM.md §5.56 ; docs/SCHEMA.md §1 bis
// @spec docs/SPEC-webapp.md §6.4 (contrat asynchrone) ; CLAUDE.md §10 — ce module ne décide AUCUN droit
// @spec CRM-101 tranche T6 — docs/SPEC-plateforme.md §6.5 (`platform_list_users`), arbitrage A6
// @spec CRM-103 tranche T2 — docs/SPEC-mcp.md §8.1 (écrans), §8.2 (les quatre RPC d'administration, leurs refus), §6.1
//       (familles et actions), §7.1 (issues du journal) ; arbitrages A3, A5 et D9
// @spec CRM-108 tranche T3 — docs/SPEC-recettes.md §7 (la huitième famille, `recettes`) ; docs/SPEC-mcp.md §6.1
// @spec CRM-114 tranche T4 — docs/SPEC-organisations.md §5 (la neuvième famille, `organizations`, après `contacts`) ;
//       docs/SPEC-mcp.md §6.1, §9.2 sexies
// @spec CRM-118 tranche T2.a — docs/SPEC-mcp.md §9.2 undecies, §6.1 (la dixième famille, `workflows`, après `structure`) ;
//       décisions 752, 754 et 756
// @spec CRM-109 tranche T3 — docs/SPEC-refus-admission.md §3, §5 : `platform_list_invitations` rend la trace du dernier refus
// @spec CRM-123 tranche T3 — docs/SPEC-cards.md §3.6 (points 5, 7 et 9) : le préfixe des adresses d'affaire, le décompte
//       des affaires hors préfixe, la régénération, le refus `invalid_card_address_prefix` et le geste
//       `card_addresses_regenerated` ; docs/SPEC-plateforme.md §6.2 ; docs/JOURNAL.md décision 804
//
// Toutes les lectures et écritures passent par les fonctions `public.plateforme_*`, gardées en base par
// `app.require_superadmin()`. L'écran n'en déduit rien : il envoie, et traduit ce que la base rend. Un refus est
// reconnu par son CODE — le message que la fonction lève, et qu'un dictionnaire fermé traduit —, jamais par une
// déduction de rôle.

import { useEffect, useState } from 'react'
import { classerErreur, enChargement, enErreur, pret, type EtatAsync } from './async'
import { refusAdmissionDe, type RefusAdmission } from './refus-admission'
import type { ClientCrm } from './supabase'

/** Les trois rôles d'un espace (`docs/SPEC-permissions-rls.md` §2.1). */
export const ROLES_ESPACE = ['admin', 'business_developer', 'viewer'] as const
export type RoleEspace = (typeof ROLES_ESPACE)[number]

/**
 * Les refus que les fonctions de la plateforme lèvent par leur message (`docs/SPEC-plateforme.md` §6.1), et
 * l'invariant du dernier administrateur, remonté tel quel depuis `0021`.
 */
export const CODES_REFUS_PLATEFORME = [
	'reserve_aux_superadministrateurs',
	'espace_introuvable',
	'profil_introuvable',
	'nom_invalide',
	'identifiant_invalide',
	'domaine_invalide',
	'role_invalide',
	'adresse_invalide',
	'confirmation_incorrecte',
	'identifiant_pris',
	// `CRM-161` T2.a (docs/SPEC-espace-courant.md §15.1) : un slug qu'une route globale emploie.
	'identifiant_reserve',
	'last_workspace_admin',
	'dernier_superadministrateur',
	// `CRM-103` (docs/SPEC-mcp.md §8.2) : une matrice hors des familles et actions fermées, une issue inconnue.
	'droit_invalide',
	'issue_invalide',
	// `CRM-123` (docs/SPEC-cards.md §3.6 point 2) : un préfixe d'adresse d'affaire hors forme.
	'invalid_card_address_prefix',
	// `CRM-165` (docs/SPEC-mcp.md §18.3) : les consignes de la plateforme, trop longues ou absentes.
	'connector_instructions_too_long',
	'connector_instructions_invalid',
] as const
export type CodeRefusPlateforme = (typeof CODES_REFUS_PLATEFORME)[number]

/** Un refus reconnu, ou la nature d'un échec qui n'en est pas un (`network`, `unknown`). */
export type RefusPlateforme = CodeRefusPlateforme | 'network' | 'unknown'

/** L'issue d'une écriture : appliquée, ou refusée avec son code. */
export type Issue<T = null> = { readonly statut: 'ok'; readonly valeur: T } | { readonly statut: 'refus'; readonly refus: RefusPlateforme }

type ReponseRpc = {
	readonly data: unknown
	readonly error: { readonly message: string } | null
	readonly status: number
}

/**
 * Classe une réponse en échec. Le CODE est le message exact que la fonction a levé ; tout autre texte n'est jamais
 * affiché (`docs/DESIGN_SYSTEM.md` §5.56, dictionnaire fermé) et devient `unknown` — ou `network` si la requête n'a
 * pas abouti.
 */
export function classerRefus(statut: number | undefined, message: string | undefined): RefusPlateforme {
	if (message !== undefined && (CODES_REFUS_PLATEFORME as readonly string[]).includes(message)) {
		return message as CodeRefusPlateforme
	}
	if (statut === undefined || statut === 0) return 'network'
	return 'unknown'
}

async function appeler(client: ClientCrm, fonction: string, args: Record<string, unknown>): Promise<ReponseRpc> {
	// Le client est typé par le schéma généré ; les arguments sont ceux de `docs/SPEC-plateforme.md` §6, et la
	// conversion passe par `unknown` parce que le nom de la fonction est une variable de ce module.
	const rpc = client.rpc as unknown as (nom: string, a: Record<string, unknown>) => PromiseLike<ReponseRpc>
	return await rpc.call(client, fonction, args)
}

async function ecrire(client: ClientCrm, fonction: string, args: Record<string, unknown>): Promise<Issue<unknown>> {
	try {
		const reponse = await appeler(client, fonction, args)
		if (reponse.error !== null) return { statut: 'refus', refus: classerRefus(reponse.status, reponse.error.message) }
		return { statut: 'ok', valeur: reponse.data }
	} catch {
		return { statut: 'refus', refus: 'network' }
	}
}

async function lire<T>(client: ClientCrm, fonction: string, args: Record<string, unknown>, lignes: (data: unknown) => T): Promise<EtatAsync<T>> {
	try {
		const reponse = await appeler(client, fonction, args)
		if (reponse.error !== null) return enErreur(classerErreur(reponse.status, reponse.error.message))
		return pret(lignes(reponse.data))
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

const tableau = (data: unknown): readonly Record<string, unknown>[] => (Array.isArray(data) ? (data as Record<string, unknown>[]) : [])
const texte = (valeur: unknown): string => (typeof valeur === 'string' ? valeur : '')
const texteOuNul = (valeur: unknown): string | null => (typeof valeur === 'string' && valeur !== '' ? valeur : null)
const entier = (valeur: unknown): number => (typeof valeur === 'number' ? valeur : 0)

/** Un rôle lu est confronté à la liste, jamais casté : une valeur inconnue devient `null` (`lib/roles.ts`). */
export function roleConnu(valeur: unknown): RoleEspace | null {
	return (ROLES_ESPACE as readonly unknown[]).includes(valeur) ? (valeur as RoleEspace) : null
}

// --- Le drapeau, pour l'interface -------------------------------------------------------------------------------

/** Aide d'interface : `true` seulement quand la base l'a dit (`docs/DESIGN_SYSTEM.md` §5.56, frontière du §5.29 ter). */
export async function lireEstSuperadmin(client: ClientCrm): Promise<EtatAsync<boolean>> {
	return await lire(client, 'is_superadmin', {}, (data) => data === true)
}

/**
 * Le drapeau de l'appelant, lu une fois par la coquille. Hors session, rien n'est demandé : la réponse est connue.
 */
export function useEstSuperadmin(client: ClientCrm | null, idUtilisateur: string | null): EtatAsync<boolean> {
	const [etat, setEtat] = useState<EtatAsync<boolean>>(enChargement)
	useEffect(() => {
		if (client === null || idUtilisateur === null) {
			setEtat(pret(false))
			return
		}
		let vivant = true
		setEtat(enChargement())
		void lireEstSuperadmin(client).then((resultat) => {
			if (vivant) setEtat(resultat)
		})
		return () => {
			vivant = false
		}
	}, [client, idUtilisateur])
	return etat
}

// --- Espaces (§6.2) ----------------------------------------------------------------------------------------------

export type EspacePlateforme = {
	readonly id: string
	readonly nom: string
	readonly slug: string
	readonly domaineEntrant: string | null
	readonly membres: number
	readonly administrateurs: number
	readonly attentes: number
	/** Le préfixe des adresses d'affaire de l'espace (`CRM-123`), « c- » par défaut. */
	readonly prefixeAdresses: string
	/** Le nombre d'affaires dont l'adresse ne porte pas le préfixe courant : celles qu'une régénération réécrirait. */
	readonly adressesARegenerer: number
}

export async function lireEspaces(client: ClientCrm): Promise<EtatAsync<readonly EspacePlateforme[]>> {
	return await lire(client, 'platform_list_workspaces', {}, (data) =>
		tableau(data).map((ligne) => ({
			id: texte(ligne['id']),
			nom: texte(ligne['name']),
			slug: texte(ligne['slug']),
			domaineEntrant: texteOuNul(ligne['inbound_domain']),
			membres: entier(ligne['members']),
			administrateurs: entier(ligne['administrators']),
			attentes: entier(ligne['invitations']),
			prefixeAdresses: texte(ligne['card_address_prefix']),
			adressesARegenerer: entier(ligne['card_addresses_to_regenerate']),
		})),
	)
}

export async function creerEspace(client: ClientCrm, nom: string, slug: string, domaine: string): Promise<Issue<string | null>> {
	const issue = await ecrire(client, 'platform_create_workspace', {
		p_name: nom,
		p_slug: slug,
		p_inbound_domain: domaine.trim() === '' ? null : domaine,
	})
	return issue.statut === 'ok' ? { statut: 'ok', valeur: typeof issue.valeur === 'string' ? issue.valeur : null } : issue
}

/**
 * Le préfixe est envoyé tel que saisi : la base le normalise et le juge (docs/SPEC-cards.md §3.6 point 2), l'écran ne
 * double aucune contrainte (`docs/DESIGN_SYSTEM.md` §5.3 ter).
 */
export async function modifierEspace(client: ClientCrm, id: string, nom: string, domaine: string, prefixe: string): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_update_workspace', {
		p_id: id,
		p_name: nom,
		p_inbound_domain: domaine.trim() === '' ? null : domaine,
		p_card_address_prefix: prefixe,
	})
}

/** Régénère les adresses hors du préfixe courant (§3.6 point 7) ; rend le nombre d'affaires réécrites. */
export async function regenererAdresses(client: ClientCrm, id: string): Promise<Issue<number>> {
	const issue = await ecrire(client, 'platform_regenerate_card_addresses', { p_workspace_id: id })
	return issue.statut === 'ok' ? { statut: 'ok', valeur: entier(issue.valeur) } : issue
}

/**
 * L'exemple d'adresse montré sous le champ du préfixe : le préfixe tel que la base le rangera — minuscules, sans blancs —,
 * huit « x » à la place du jeton, puis le domaine quand il y en a un. Une aide de lecture, jamais une garde.
 */
export function exempleAdresse(prefixe: string, domaine: string): string {
	const local = `${prefixe.trim().toLowerCase()}xxxxxxxx`
	const hote = domaine.trim().toLowerCase()
	return hote === '' ? local : `${local}@${hote}`
}

export async function supprimerEspace(client: ClientCrm, id: string, slugConfirme: string): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_delete_workspace', { p_id: id, p_confirm_slug: slugConfirme })
}

/**
 * La confirmation de suppression n'est ouverte qu'à la saisie EXACTE de l'identifiant court : c'est l'état de la
 * confirmation, pas un droit (`docs/DESIGN_SYSTEM.md` §5.56). Aucune normalisation : la base compare à l'identique.
 */
export function confirmationSuppressionValide(saisie: string, slug: string): boolean {
	return slug !== '' && saisie === slug
}

// --- Appartenances (§6.3) ----------------------------------------------------------------------------------------

export type MembrePlateforme = {
	readonly idUtilisateur: string
	readonly nom: string
	readonly role: RoleEspace | null
	readonly superadmin: boolean
	readonly depuis: string
}

export async function lireMembres(client: ClientCrm, idEspace: string): Promise<EtatAsync<readonly MembrePlateforme[]>> {
	return await lire(client, 'platform_list_members', { p_ws: idEspace }, (data) =>
		tableau(data).map((ligne) => ({
			idUtilisateur: texte(ligne['user_id']),
			nom: texte(ligne['name']),
			role: roleConnu(ligne['role']),
			superadmin: ligne['superadmin'] === true,
			depuis: texte(ligne['created_at']),
		})),
	)
}

export async function poserMembre(client: ClientCrm, idEspace: string, idUtilisateur: string, role: RoleEspace): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_set_member', { p_ws: idEspace, p_user: idUtilisateur, p_role: role })
}

export async function retirerMembre(client: ClientCrm, idEspace: string, idUtilisateur: string): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_remove_member', { p_ws: idEspace, p_user: idUtilisateur })
}

// --- Attentes (§6.4) ---------------------------------------------------------------------------------------------

export type AttentePlateforme = {
	readonly email: string
	readonly role: RoleEspace | null
	readonly invitePar: string | null
	readonly depuis: string
	/** Le dernier refus d'admission de l'adresse, 90 jours au plus (`CRM-109`) ; `null` sans tentative refusée. */
	readonly refus: RefusAdmission | null
}

export async function lireAttentes(client: ClientCrm, idEspace: string): Promise<EtatAsync<readonly AttentePlateforme[]>> {
	return await lire(client, 'platform_list_invitations', { p_ws: idEspace }, (data) =>
		tableau(data).map((ligne) => ({
			email: texte(ligne['email']),
			role: roleConnu(ligne['role']),
			invitePar: texteOuNul(ligne['invited_by_name']),
			depuis: texte(ligne['created_at']),
			refus: refusAdmissionDe(ligne['refusal_reason'], ligne['first_refused_at'], ligne['last_refused_at'], ligne['refusal_count']),
		})),
	)
}

/**
 * Une attente est EN SUSPENS quand l'espace n'a aucun administrateur et qu'elle n'est pas administratrice : elle ne
 * se consommera qu'après l'arrivée d'un administrateur (décision 593). Le calcul vient des données déjà lues, et il
 * ne décide rien — la base applique la même règle à la connexion.
 */
export function attenteEnSuspens(attente: AttentePlateforme, administrateurs: number): boolean {
	return administrateurs === 0 && attente.role !== 'admin'
}

export async function inviter(client: ClientCrm, idEspace: string, email: string, role: RoleEspace): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_create_invitation', { p_ws: idEspace, p_email: email, p_role: role })
}

export async function retirerAttente(client: ClientCrm, idEspace: string, email: string): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_remove_invitation', { p_ws: idEspace, p_email: email })
}

// --- Personnes et superadministrateurs (§6.5) ---------------------------------------------------------------------

export type ProfilPlateforme = {
	readonly id: string
	readonly nom: string
	readonly superadmin: boolean
}

/** Une recherche de moins de deux caractères n'est pas émise : elle rendrait la moitié des profils. */
export const LONGUEUR_MIN_RECHERCHE = 2

export function rechercheEmissible(terme: string): boolean {
	return terme.trim().length >= LONGUEUR_MIN_RECHERCHE
}

export async function lireProfils(client: ClientCrm, terme: string): Promise<EtatAsync<readonly ProfilPlateforme[]>> {
	return await lire(client, 'platform_list_profiles', { p_search: terme.trim(), p_limit: 50 }, (data) =>
		tableau(data).map((ligne) => ({
			id: texte(ligne['id']),
			nom: texte(ligne['name']),
			superadmin: ligne['superadmin'] === true,
		})),
	)
}

// --- Utilisateurs (§6.5, `CRM-101` T6, arbitrage A6) -----------------------------------------------------------

/** La borne de `platform_list_users` : au-delà, la troncature est écrite (`docs/DESIGN_SYSTEM.md` §5.56). */
export const BORNE_UTILISATEURS = 200

export type AppartenanceUtilisateur = {
	readonly slug: string
	readonly nom: string
	/** Confronté à la liste des rôles, jamais casté : une valeur inconnue devient `null`. */
	readonly role: RoleEspace | null
}

export type UtilisateurPlateforme = {
	readonly id: string
	readonly nom: string
	readonly creeLe: string
	readonly superadmin: boolean
	readonly espaces: readonly AppartenanceUtilisateur[]
	/** `null` pour qui n'est jamais venu au connecteur : « Jamais connecté » à l'écran. */
	readonly connecteurDerniereActivite: string | null
}

/** Les utilisateurs du CRM — les profils —, filtrés par nom ; un terme vide les rend tous, dans la borne. */
export async function lireUtilisateurs(client: ClientCrm, terme: string): Promise<EtatAsync<readonly UtilisateurPlateforme[]>> {
	return await lire(client, 'platform_list_users', { p_search: terme.trim(), p_limit: BORNE_UTILISATEURS }, (data) =>
		tableau(data).map((ligne) => ({
			id: texte(ligne['id']),
			nom: texte(ligne['name']),
			creeLe: texte(ligne['created_at']),
			superadmin: ligne['superadmin'] === true,
			espaces: tableau(ligne['workspaces']).map((espace) => ({
				slug: texte(espace['slug']),
				nom: texte(espace['name']),
				role: roleConnu(espace['role']),
			})),
			connecteurDerniereActivite: texteOuNul(ligne['mcp_last_active_at']),
		})),
	)
}

export type SuperadminPlateforme = {
	readonly sub: string
	readonly nom: string
	/** `null` pour un drapeau amorcé, qui n'a pas d'auteur : « Amorçage » à l'écran (§5.56). */
	readonly accordePar: string | null
	readonly accordeLe: string
}

export async function lireSuperadmins(client: ClientCrm): Promise<EtatAsync<readonly SuperadminPlateforme[]>> {
	return await lire(client, 'platform_list_superadmins', {}, (data) =>
		tableau(data).map((ligne) => ({
			sub: texte(ligne['sub']),
			nom: texte(ligne['name']),
			accordePar: texteOuNul(ligne['granted_by_name']),
			accordeLe: texte(ligne['granted_at']),
		})),
	)
}

export async function poserSuperadmin(client: ClientCrm, idUtilisateur: string, actif: boolean): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_set_superadmin', { p_user: idUtilisateur, p_active: actif })
}

// --- Journal -----------------------------------------------------------------------------------------------------

/** Les gestes du journal (`docs/SPEC-plateforme.md` §5.2) ; un geste inconnu n'est jamais affiché brut. */
export const GESTES_JOURNAL = [
	'superadmin_bootstrapped',
	'superadmin_granted',
	'superadmin_revoked',
	'workspace_created',
	'workspace_updated',
	'workspace_deleted',
	'member_set',
	'member_removed',
	'invitation_created',
	'invitation_removed',
	'mcp_grants_set',
	// `CRM-072` T1 (migration 115) : la purge d'un an des journaux de la plateforme et du connecteur (docs/SPEC-audit.md §6).
	'logs_purged',
	// `CRM-123` (migration 0144) : la régénération des adresses d'affaire d'un espace (docs/SPEC-cards.md §3.6 point 7).
	'card_addresses_regenerated',
	// `CRM-162` (migrations 0197, 0198) : le déplacement d'un track d'un espace à un autre (docs/SPEC-deplacement-track.md §10).
	'track_moved',
	// `CRM-165` (migration 0200) : les consignes de la plateforme modifiées (docs/SPEC-mcp.md §18.3).
	'connector_instructions_set',
] as const
export type GesteJournal = (typeof GESTES_JOURNAL)[number]

export type EntreeJournal = {
	readonly id: number
	readonly acteur: string | null
	readonly geste: GesteJournal | null
	readonly cible: Readonly<Record<string, unknown>>
	readonly creeLe: string
}

/** Taille d'une page du journal ; une page pleine laisse supposer des entrées plus anciennes. */
export const PAGE_JOURNAL = 50

export async function lireJournal(client: ClientCrm, avant: number | null): Promise<EtatAsync<readonly EntreeJournal[]>> {
	return await lire(client, 'platform_list_events', { p_before: avant, p_limit: PAGE_JOURNAL }, (data) =>
		tableau(data).map((ligne) => ({
			id: entier(ligne['id']),
			acteur: texteOuNul(ligne['actor_name']),
			geste: (GESTES_JOURNAL as readonly unknown[]).includes(ligne['action']) ? (ligne['action'] as GesteJournal) : null,
			cible: typeof ligne['details'] === 'object' && ligne['details'] !== null ? (ligne['details'] as Record<string, unknown>) : {},
			creeLe: texte(ligne['created_at']),
		})),
	)
}

/** Le curseur de la page suivante : l'identifiant le plus ancien de la page, ou `null` quand elle n'est pas pleine. */
export function curseurSuivant(page: readonly EntreeJournal[]): number | null {
	if (page.length < PAGE_JOURNAL) return null
	return page.reduce((plusAncien, entree) => Math.min(plusAncien, entree.id), Number.POSITIVE_INFINITY)
}

// --- Les consignes de la plateforme (`CRM-165`, docs/SPEC-mcp.md §18) --------------------------------------------

/** La borne de la base (`connector_instructions.body`, migration 0200) : le champ la reprend, sans garde de plus (§5.34). */
export const LONGUEUR_CONSIGNES = 4000

export type ConsignesConnecteur = {
	/** Le texte que le super-administrateur ajoute au socle ; vide, rien ne s'ajoute. */
	readonly texte: string
	/** `null` tant que personne ne l'a modifié. */
	readonly modifieesLe: string | null
	/** Le nom de l'auteur ; `null` s'il est parti ou si personne n'a modifié le texte. */
	readonly modifieesPar: string | null
	/** Le socle tel que le service `mcp` l'a publié ; vide tant qu'il ne l'a pas fait. */
	readonly socle: string
	readonly soclePublieLe: string | null
}

export async function lireConsignesConnecteur(client: ClientCrm): Promise<EtatAsync<ConsignesConnecteur>> {
	return await lire(client, 'platform_connector_instructions', {}, (data) => {
		const ligne = tableau(data)[0] ?? {}
		return {
			texte: texte(ligne['body']),
			modifieesLe: texteOuNul(ligne['updated_at']),
			modifieesPar: texteOuNul(ligne['updated_by_name']),
			socle: texte(ligne['base']),
			soclePublieLe: texteOuNul(ligne['base_published_at']),
		}
	})
}

/** La base normalise (fins de ligne, blancs des bords) et ne journalise qu'un texte changé (§18.3). */
export async function poserConsignesConnecteur(client: ClientCrm, corps: string): Promise<Issue<unknown>> {
	return await ecrire(client, 'platform_set_connector_instructions', { p_body: corps })
}

// --- Le connecteur MCP (`CRM-103`, docs/SPEC-mcp.md §8) ---------------------------------------------------------

/** Les dix familles de la matrice, dans l'ordre du §6.1 : l'ordre des lignes, et celui que la base rend. */
// `recettes` depuis `CRM-108` (docs/SPEC-recettes.md §7, migration 0095) : après `budgets`, l'ordre de la base.
// `organizations` depuis `CRM-114` T4 (docs/SPEC-organisations.md §5, migration 0101) : après `contacts`.
// `workflows` depuis `CRM-118` T2.a (docs/SPEC-mcp.md §9.2 undecies, migration 0129) : après `structure`.
export const FAMILLES_MCP = [
	'structure',
	'workflows',
	'cards',
	'contacts',
	'organizations',
	'budgets',
	'revenues',
	'time',
	'goals',
	'mail',
] as const
export type FamilleMcp = (typeof FAMILLES_MCP)[number]
/** Les quatre actions, dans l'ordre des colonnes. « Supprimer » veut dire corbeille ou archive, jamais purge (A4). */
export const ACTIONS_MCP = ['read', 'create', 'update', 'delete'] as const
export type ActionMcp = (typeof ACTIONS_MCP)[number]
/** Les cinq issues d'un appel au journal du connecteur (§7.1). */
export const ISSUES_MCP = ['ok', 'matrix_denied', 'crm_denied', 'error', 'too_large'] as const
export type IssueMcp = (typeof ISSUES_MCP)[number]

/** Une case de la matrice, sous la forme `famille:action` : la clé d'un ensemble, et ce que la base attend en couple. */
export type CaseMcp = `${FamilleMcp}:${ActionMcp}`

export function caseMcp(famille: FamilleMcp, action: ActionMcp): CaseMcp {
	return `${famille}:${action}`
}

const familleConnue = (v: unknown): v is FamilleMcp => (FAMILLES_MCP as readonly unknown[]).includes(v)
const actionConnue = (v: unknown): v is ActionMcp => (ACTIONS_MCP as readonly unknown[]).includes(v)

export type CompteMcp = {
	readonly sub: string
	readonly nom: string
	readonly email: string
	readonly derniereActivite: string
	readonly espacesOuverts: number
	readonly superadmin: boolean
	readonly avecProfil: boolean
}

export async function lireComptesMcp(client: ClientCrm): Promise<EtatAsync<readonly CompteMcp[]>> {
	return await lire(client, 'mcp_list_accounts', {}, (data) =>
		tableau(data).map((ligne) => ({
			sub: texte(ligne['sub']),
			nom: texte(ligne['name']),
			email: texte(ligne['email']),
			derniereActivite: texte(ligne['last_active_at']),
			espacesOuverts: entier(ligne['open_workspaces']),
			superadmin: ligne['superadmin'] === true,
			avecProfil: ligne['has_profile'] === true,
		})),
	)
}

export type EspaceFicheMcp = {
	readonly workspaceId: string
	readonly slug: string
	readonly nom: string
	/** Le rôle d'appartenance, ou `null` hors de l'espace : les droits resteraient alors sans effet (A2). */
	readonly role: RoleEspace | null
	readonly droits: ReadonlySet<CaseMcp>
}

export type FicheMcp = {
	readonly sub: string
	readonly nom: string
	readonly email: string | null
	readonly avecProfil: boolean
	readonly connecte: boolean
	readonly derniereActivite: string | null
	readonly superadmin: boolean
	readonly espaces: readonly EspaceFicheMcp[]
}

/** Les couples rendus par la base ; un couple hors des listes fermées est ignoré, jamais deviné. */
function cases(valeur: unknown): ReadonlySet<CaseMcp> {
	const ensemble = new Set<CaseMcp>()
	for (const couple of Array.isArray(valeur) ? valeur : []) {
		if (Array.isArray(couple) && familleConnue(couple[0]) && actionConnue(couple[1])) ensemble.add(caseMcp(couple[0], couple[1]))
	}
	return ensemble
}

export async function lireFicheMcp(client: ClientCrm, sub: string): Promise<EtatAsync<FicheMcp>> {
	return await lire(client, 'mcp_account', { p_sub: sub }, (data) => {
		const fiche = typeof data === 'object' && data !== null ? (data as Record<string, unknown>) : {}
		return {
			sub: texte(fiche['sub']),
			nom: texte(fiche['name']),
			email: texteOuNul(fiche['email']),
			avecProfil: fiche['has_profile'] === true,
			connecte: fiche['is_connected'] === true,
			derniereActivite: texteOuNul(fiche['last_active_at']),
			superadmin: fiche['superadmin'] === true,
			espaces: tableau(fiche['workspaces']).map((espace) => ({
				workspaceId: texte(espace['workspace_id']),
				slug: texte(espace['slug']),
				nom: texte(espace['name']),
				role: roleConnu(espace['role']),
				droits: cases(espace['grants']),
			})),
		}
	})
}

/** Remplace la matrice d'un espace (§8.2) : l'ensemble entier part, dans l'ordre des familles puis des actions. */
export async function poserDroitsMcp(client: ClientCrm, sub: string, workspaceId: string, droits: ReadonlySet<CaseMcp>): Promise<Issue<null>> {
	const couples: [FamilleMcp, ActionMcp][] = []
	for (const famille of FAMILLES_MCP) {
		for (const action of ACTIONS_MCP) if (droits.has(caseMcp(famille, action))) couples.push([famille, action])
	}
	const issue = await ecrire(client, 'mcp_set_grants', { p_sub: sub, p_ws: workspaceId, p_grants: couples })
	return issue.statut === 'ok' ? { statut: 'ok', valeur: null } : issue
}

export type AppelMcp = {
	readonly id: number
	readonly nom: string
	readonly outil: string
	readonly espaceNom: string | null
	/** `null` pour une issue que l'écran ne connaît pas : la cellule reste vide (§5.14). */
	readonly issue: IssueMcp | null
	readonly dureeMs: number
	readonly creeLe: string
}

export async function lireJournalMcp(
	client: ClientCrm,
	filtre: { readonly sub?: string | null; readonly issue?: IssueMcp | null; readonly avant?: number | null },
): Promise<EtatAsync<readonly AppelMcp[]>> {
	return await lire(
		client,
		'mcp_list_calls',
		{ p_sub: filtre.sub ?? null, p_outcome: filtre.issue ?? null, p_before: filtre.avant ?? null, p_limit: PAGE_JOURNAL },
		(data) =>
			tableau(data).map((ligne) => ({
				id: entier(ligne['id']),
				nom: texte(ligne['name']),
				outil: texte(ligne['tool']),
				espaceNom: texteOuNul(ligne['workspace_name']),
				issue: (ISSUES_MCP as readonly unknown[]).includes(ligne['outcome']) ? (ligne['outcome'] as IssueMcp) : null,
				dureeMs: entier(ligne['duration_ms']),
				creeLe: texte(ligne['created_at']),
			})),
	)
}

/** Le curseur de la page suivante du journal des appels, comme celui de la plateforme. */
export function curseurSuivantMcp(page: readonly AppelMcp[]): number | null {
	if (page.length < PAGE_JOURNAL) return null
	return page.reduce((plusAncien, appel) => Math.min(plusAncien, appel.id), Number.POSITIVE_INFINITY)
}
