// @spec CRM-165 (docs/BACKLOG.md) tranche T3 — le geste `connector_instructions_set`, « Consignes du connecteur modifiées »,
//       son détail (les longueurs avant et après, jamais le texte) et les deux refus des consignes ; docs/SPEC-mcp.md §18.3 ;
//       docs/DESIGN_SYSTEM.md §5.114
// @spec CRM-162 (docs/BACKLOG.md) tranche T2 — le geste `track_moved`, « Track déplacé », et son détail accordé par clé ;
//       docs/SPEC-deplacement-track.md §10 ; docs/DESIGN_SYSTEM.md §5.112
// @spec CRM-161 (docs/BACKLOG.md) tranche T2.a — le refus `identifiant_reserve` (§15.1) ; docs/SPEC-espace-courant.md
// @spec CRM-101 (docs/BACKLOG.md) — tranche T3 : ce que l'écran de la plateforme écrit, et comment
// @spec CRM-103 tranche T2 — docs/DESIGN_SYSTEM.md §5.56 (onglet « Connecteur MCP » : familles, actions et issues en MOT,
//       détail de `mcp_grants_set` accordé par clé), docs/SPEC-mcp.md §8.1, §6.1, §7.1
// @spec CRM-108 tranche T3 — docs/DESIGN_SYSTEM.md §5.60 (la ligne « Recettes » de la matrice, après « Budgets »)
// @spec CRM-114 tranche T4 — docs/DESIGN_SYSTEM.md §5.64 (la ligne « Organisations » de la matrice, après « Contacts » ;
//       la portée de « Contacts » devient « Contacts du carnet »)
// @spec CRM-072 tranche T2 — docs/DESIGN_SYSTEM.md §5.66 (le geste `logs_purged`, « Journaux purgés », et son détail
//       accordé par clé) ; docs/SPEC-audit.md §6.1
// @spec CRM-123 tranche T3 — docs/DESIGN_SYSTEM.md §5.56 (adresses des affaires : le refus du préfixe, le geste
//       `card_addresses_regenerated` et son détail accordé par clé) ; docs/SPEC-cards.md §3.6
// @spec docs/DESIGN_SYSTEM.md §5.56 (dictionnaire fermé des refus, geste du journal en MOT, détail composé par clé),
//       §10 (aucune phrase par concaténation) ; docs/SPEC-plateforme.md §5.2 (gestes), §6.1 (refus)
//
// Module sans rendu : les composants de la plateforme le partagent, et ses fonctions se prouvent seules.

import { t, type CleTraduction } from '../i18n'
import type { ActionMcp, EntreeJournal, FamilleMcp, GesteJournal, IssueMcp, RefusPlateforme, RoleEspace } from '../lib/plateforme'

/** Un texte par refus ; un code inconnu rend le texte générique, jamais le message brut de la base (§5.56). */
const CLES_REFUS: Readonly<Record<RefusPlateforme, CleTraduction>> = {
	reserve_aux_superadministrateurs: 'platform.refus.reserve',
	espace_introuvable: 'platform.refus.espaceIntrouvable',
	profil_introuvable: 'platform.refus.profilIntrouvable',
	nom_invalide: 'platform.refus.nom',
	identifiant_invalide: 'platform.refus.identifiant',
	domaine_invalide: 'platform.refus.domaine',
	role_invalide: 'platform.refus.role',
	adresse_invalide: 'platform.refus.adresse',
	confirmation_incorrecte: 'platform.refus.confirmation',
	identifiant_pris: 'platform.refus.identifiantPris',
	identifiant_reserve: 'platform.refus.identifiantReserve',
	last_workspace_admin: 'platform.refus.dernierAdministrateur',
	dernier_superadministrateur: 'platform.refus.dernierSuperadmin',
	droit_invalide: 'platform.refus.droit',
	issue_invalide: 'platform.refus.issue',
	invalid_card_address_prefix: 'platform.refus.prefixeAdresses',
	connector_instructions_too_long: 'platform.refus.consignesTropLongues',
	connector_instructions_invalid: 'platform.refus.consignesInvalides',
	network: 'platform.refus.reseau',
	unknown: 'platform.refus.inconnu',
}

export function texteRefus(refus: RefusPlateforme): string {
	return t(CLES_REFUS[refus])
}

const CLES_ROLE: Readonly<Record<RoleEspace, CleTraduction>> = {
	admin: 'platform.role.admin',
	business_developer: 'platform.role.business_developer',
	viewer: 'platform.role.viewer',
}

/** Le libellé d'un rôle ; un rôle inconnu laisse un texte vide, jamais la valeur brute (§5.14). */
export function libelleRole(role: RoleEspace | null): string {
	return role === null ? '' : t(CLES_ROLE[role])
}

const roleLu = (valeur: unknown): string =>
	valeur === 'admin' || valeur === 'business_developer' || valeur === 'viewer' ? t(CLES_ROLE[valeur]) : ''

/** Date et heure courtes, au format des autres tableaux du produit (`Corbeille.tsx`, `EtatMessagerie.tsx`). */
export function formaterDate(horodatage: string): string {
	const date = new Date(horodatage)
	if (Number.isNaN(date.getTime())) return horodatage
	return new Intl.DateTimeFormat('fr-FR', { dateStyle: 'short', timeStyle: 'short' }).format(date)
}

const CLES_GESTE: Readonly<Record<GesteJournal, CleTraduction>> = {
	superadmin_bootstrapped: 'platform.journal.geste.superadmin_bootstrapped',
	superadmin_granted: 'platform.journal.geste.superadmin_granted',
	superadmin_revoked: 'platform.journal.geste.superadmin_revoked',
	workspace_created: 'platform.journal.geste.workspace_created',
	workspace_updated: 'platform.journal.geste.workspace_updated',
	workspace_deleted: 'platform.journal.geste.workspace_deleted',
	member_set: 'platform.journal.geste.member_set',
	member_removed: 'platform.journal.geste.member_removed',
	invitation_created: 'platform.journal.geste.invitation_created',
	invitation_removed: 'platform.journal.geste.invitation_removed',
	mcp_grants_set: 'platform.journal.geste.mcp_grants_set',
	logs_purged: 'platform.journal.geste.logs_purged',
	card_addresses_regenerated: 'platform.journal.geste.card_addresses_regenerated',
	track_moved: 'platform.journal.geste.track_moved',
	connector_instructions_set: 'platform.journal.geste.connector_instructions_set',
}

/** Le geste en MOT ; un geste inconnu laisse la cellule vide (§5.56). */
export function libelleGeste(geste: GesteJournal | null): string {
	return geste === null ? '' : t(CLES_GESTE[geste])
}

const chaine = (valeur: unknown): string => (typeof valeur === 'string' ? valeur : '')
const sous = (cible: Readonly<Record<string, unknown>>, cle: string): Readonly<Record<string, unknown>> => {
	const valeur = cible[cle]
	return typeof valeur === 'object' && valeur !== null ? (valeur as Record<string, unknown>) : {}
}

/**
 * Le détail d'une entrée, composé par UNE CLÉ PAR GESTE (§10) à partir de ce que la base a inscrit. Une entrée dont
 * la cible manque de ce qu'il faut rend un texte vide, jamais un `undefined`.
 */
export function detailJournal(entree: EntreeJournal): string {
	const c = entree.cible
	switch (entree.geste) {
		case 'superadmin_bootstrapped':
		case 'superadmin_granted':
		case 'superadmin_revoked':
			return chaine(c['user_name'])
		case 'workspace_created':
		case 'workspace_deleted':
			return t('platform.journal.detail.espace', { nom: chaine(c['name']), slug: chaine(c['slug']) })
		case 'workspace_updated':
			return t('platform.journal.detail.espaceModifie', {
				avant: chaine(sous(c, 'before')['name']),
				apres: chaine(sous(c, 'after')['name']),
			})
		case 'member_set':
			return c['before'] === null || c['before'] === undefined
				? t('platform.journal.detail.membreNouveau', {
						nom: chaine(c['user_name']),
						espace: chaine(c['workspace_name']),
						apres: roleLu(c['after']),
					})
				: t('platform.journal.detail.membreRole', {
						nom: chaine(c['user_name']),
						espace: chaine(c['workspace_name']),
						avant: roleLu(c['before']),
						apres: roleLu(c['after']),
					})
		case 'member_removed':
			return t('platform.journal.detail.membreRetire', {
				nom: chaine(c['user_name']),
				espace: chaine(c['workspace_name']),
				role: roleLu(c['role']),
			})
		case 'invitation_created':
			return t('platform.journal.detail.attenteInscrite', {
				email: chaine(c['email']),
				espace: chaine(c['workspace_name']),
				apres: roleLu(c['after']),
			})
		case 'invitation_removed':
			return t('platform.journal.detail.attenteRetiree', {
				email: chaine(c['email']),
				espace: chaine(c['workspace_name']),
				role: roleLu(c['role']),
			})
		case 'mcp_grants_set':
			return t('platform.journal.detail.mcpDroits', {
				nom: chaine(c['user_name']),
				espace: chaine(c['workspace_name']),
				avant: compter(Array.isArray(c['before']) ? c['before'].length : 0, CLES_CASES),
				apres: compter(Array.isArray(c['after']) ? c['after'].length : 0, CLES_CASES),
			})
		case 'logs_purged':
			return t('platform.journal.detail.logsPurged', {
				plateforme: compter(typeof c['platform'] === 'number' ? c['platform'] : 0, CLES_ENTREES),
				connecteur: compter(typeof c['connector'] === 'number' ? c['connector'] : 0, CLES_ENTREES),
			})
		case 'card_addresses_regenerated':
			return t('platform.journal.detail.adressesRegenerees', {
				adresses: compter(typeof c['count'] === 'number' ? c['count'] : 0, CLES_ADRESSES),
				prefixe: chaine(c['card_address_prefix']),
			})
		// `CRM-162` (migration 0198) : le track et les deux espaces, par leur nom écrit au moment du geste.
		case 'track_moved':
			return t('platform.journal.detail.trackDeplace', {
				nom: chaine(c['track_name']),
				depart: chaine(c['from_name']),
				arrivee: chaine(c['to_name']),
			})
		// `CRM-165` (migration 0200) : les longueurs avant et après, jamais le texte (docs/SPEC-mcp.md §18.3).
		case 'connector_instructions_set':
			return t('platform.journal.detail.consignes', {
				avant: compter(typeof c['length_before'] === 'number' ? c['length_before'] : 0, CLES_CARACTERES),
				apres: compter(typeof c['length_after'] === 'number' ? c['length_after'] : 0, CLES_CARACTERES),
			})
		case null:
			return ''
	}
}

/** Un compte de caractères, accordé par clé (`CRM-165`, §10). */
export const CLES_CARACTERES = {
	zero: 'platform.compte.caracteres.zero',
	un: 'platform.compte.caracteres.un',
	plusieurs: 'platform.compte.caracteres.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

/** Un compte d'entrées de journal, accordé par clé (`CRM-072`, §5.66). */
export const CLES_ENTREES = {
	zero: 'platform.compte.entrees.zero',
	un: 'platform.compte.entrees.un',
	plusieurs: 'platform.compte.entrees.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

/**
 * Un compte en toutes lettres, accordé PAR CLÉ — jamais « 1 appartenance(s) » ni « les 1 flèches » (§10, §5.29).
 */
export function compter(n: number, cles: { readonly zero: CleTraduction; readonly un: CleTraduction; readonly plusieurs: CleTraduction }): string {
	if (n === 0) return t(cles.zero)
	if (n === 1) return t(cles.un)
	return t(cles.plusieurs, { n: String(n) })
}

/** Un compte d'adresses d'affaire, accordé par clé (`CRM-123`, §10). */
export const CLES_ADRESSES = {
	zero: 'platform.compte.adresses.zero',
	un: 'platform.compte.adresses.un',
	plusieurs: 'platform.compte.adresses.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

/** Un compte d'affaires, accordé par clé (`CRM-123`, §10). */
export const CLES_AFFAIRES_ADRESSES = {
	zero: 'platform.compte.affaires.zero',
	un: 'platform.compte.affaires.un',
	plusieurs: 'platform.compte.affaires.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

export const CLES_APPARTENANCES = {
	zero: 'platform.compte.appartenances.zero',
	un: 'platform.compte.appartenances.un',
	plusieurs: 'platform.compte.appartenances.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

export const CLES_ATTENTES = {
	zero: 'platform.compte.attentes.zero',
	un: 'platform.compte.attentes.un',
	plusieurs: 'platform.compte.attentes.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

/** L'acteur : son nom, « Amorçage » pour l'amorçage, « Compte supprimé » sinon (§5.56, §5.10). */
export function libelleActeur(entree: EntreeJournal): string {
	if (entree.acteur !== null) return entree.acteur
	return entree.geste === 'superadmin_bootstrapped' ? t('platform.amorcage') : t('platform.journal.acteurSupprime')
}

// --- Le connecteur MCP (`CRM-103`) ------------------------------------------------------------------------------

/** Un compte de cases de la matrice, accordé par clé (§10). */
export const CLES_CASES = {
	zero: 'platform.mcp.cases.zero',
	un: 'platform.mcp.cases.un',
	plusieurs: 'platform.mcp.cases.plusieurs',
} as const satisfies Record<'zero' | 'un' | 'plusieurs', CleTraduction>

const CLES_FAMILLE: Readonly<Record<FamilleMcp, { readonly libelle: CleTraduction; readonly portee: CleTraduction }>> = {
	structure: { libelle: 'platform.mcp.family.structure', portee: 'platform.mcp.family.structure.portee' },
	// `CRM-118` T2.a (docs/SPEC-mcp.md §9.2 undecies).
	workflows: { libelle: 'platform.mcp.family.workflows', portee: 'platform.mcp.family.workflows.portee' },
	cards: { libelle: 'platform.mcp.family.cards', portee: 'platform.mcp.family.cards.portee' },
	contacts: { libelle: 'platform.mcp.family.contacts', portee: 'platform.mcp.family.contacts.portee' },
	// `CRM-114` T4 (docs/SPEC-mcp.md §9.2 sexies).
	organizations: { libelle: 'platform.mcp.family.organizations', portee: 'platform.mcp.family.organizations.portee' },
	budgets: { libelle: 'platform.mcp.family.budgets', portee: 'platform.mcp.family.budgets.portee' },
	revenues: { libelle: 'platform.mcp.family.revenues', portee: 'platform.mcp.family.revenues.portee' },
	time: { libelle: 'platform.mcp.family.time', portee: 'platform.mcp.family.time.portee' },
	goals: { libelle: 'platform.mcp.family.goals', portee: 'platform.mcp.family.goals.portee' },
	mail: { libelle: 'platform.mcp.family.mail', portee: 'platform.mcp.family.mail.portee' },
}

const CLES_ACTION: Readonly<Record<ActionMcp, CleTraduction>> = {
	read: 'platform.mcp.action.read',
	create: 'platform.mcp.action.create',
	update: 'platform.mcp.action.update',
	delete: 'platform.mcp.action.delete',
}

const CLES_ISSUE: Readonly<Record<IssueMcp, CleTraduction>> = {
	ok: 'platform.mcp.issue.ok',
	matrix_denied: 'platform.mcp.issue.matrix_denied',
	crm_denied: 'platform.mcp.issue.crm_denied',
	error: 'platform.mcp.issue.error',
	too_large: 'platform.mcp.issue.too_large',
}

export const libelleFamille = (famille: FamilleMcp): string => t(CLES_FAMILLE[famille].libelle)
export const porteeFamille = (famille: FamilleMcp): string => t(CLES_FAMILLE[famille].portee)
export const libelleAction = (action: ActionMcp): string => t(CLES_ACTION[action])
/** Une issue inconnue laisse un texte vide, jamais la valeur brute (§5.14). */
export const libelleIssue = (issue: IssueMcp | null): string => (issue === null ? '' : t(CLES_ISSUE[issue]))
