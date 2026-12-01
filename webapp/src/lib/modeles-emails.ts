// @spec CRM-161 (docs/BACKLOG.md) tranche T2.c — un choix fait pour un objet d'un espace ne lit que cet espace
//       (docs/SPEC-espace-courant.md §15.4 bis, « Les sélecteurs liés à un espace » ; décision 975)
// @spec CRM-161 (docs/BACKLOG.md) tranche T2.c — les modèles d'emails de l'espace de l'écran (docs/SPEC-espace-courant.md §15.4 bis)
// @spec CRM-063 (docs/BACKLOG.md) — modèles d'emails, tranche 2, sous-tranche 2b : L'ÉCRAN
// @spec docs/SPEC-modeles-emails.md §9.2 (ce que l'écran lit), §9.3 (le guichet des variables et
//       l'insertion dans le champ), §9.5 (les trois sources de la prévisualisation), §9.6 (ce que
//       `null_variables` rend), §9.8 (le dictionnaire fermé des refus)
// @spec docs/SPEC-modeles-emails.md §2.5 (ce que la base refuse), §2.7 (contrat d'API de la
//       table), §8.3 (contrat de `public.render_email_template`), §8.8 (contrat d'API du rendu)
// @spec docs/SPEC-modeles-emails.md §13.9 (le refus `modele-employe`, ajouté par la sous-tranche
//       4c : la migration 0059 a posé le `on delete restrict` que le §9.7 annonçait absent)
// @spec docs/DESIGN_SYSTEM.md §5.39 (la surface) ; docs/SPEC-permissions-rls.md §7 (le refus est
//       zéro ligne, jamais une erreur)
// @spec CRM-124 (docs/BACKLOG.md) T2 — `contactApresChoixAffaire`, le contact présélectionné de la
//       prévisualisation (docs/SPEC-modeles-emails.md §9.5, révision `CRM-124`, décision 806)
// @spec CRM-125 (docs/BACKLOG.md) T3 — `rendreApercuExemple`, l'aperçu sur le jeu d'exemple
//       (docs/SPEC-modeles-emails.md §14.2, §14.5, décision 809)
// @spec CRM-111 (docs/BACKLOG.md) T6.2 — `lireRattachementsPrevisualisation` et le rattachement passé au rendu
//       (docs/SPEC-modeles-emails.md §15.2, §15.4 ; docs/SPEC-rattachements.md §7 ; décision 821)
//
// CE MODULE N'OUVRE AUCUNE POLITIQUE ET N'AJOUTE AUCUNE RÈGLE. Il lit `mail_templates` sous la RLS
// de la migration `0055`, y écrit par les routes REST de cette même table — il n'existe aucune RPC
// d'écriture, et c'est un choix de la spécification (§2.6) : la règle tient entièrement dans les
// quatre politiques —, et appelle `public.render_email_template` (`0056`) et
// `public.mail_template_variables` (`0057`).
// @spec CRM-112 (docs/BACKLOG.md) — tranche T5 : la palette lit aussi les champs de l'affaire de l'espace
//       (`mail_template_workspace_variables`, docs/SPEC-champs-communs.md §9 précision T5, décision 842)
//
// IL NE REND JAMAIS LE MESSAGE DU SERVEUR, et le motif est ici plus étroit que l'INC-193 des
// identités : le corps d'un refus de contrainte de PostgREST porte le champ `details`, qui contient
// la LIGNE FAUTIVE ENTIÈRE — c'est-à-dire le corps du modèle, jusqu'à 20 000 caractères (§9.8). Un
// refus est **classé** en une issue du dictionnaire fermé ci-dessous, et rien du serveur n'atteint
// l'écran.

import { classerErreur, enErreur, pret, type EtatAsync } from './async'
import type { Database } from './database.types'
import type { ClientCrm } from './supabase'

// ---------------------------------------------------------------------------------------------
// Ce que l'écran lit — §9.2
// ---------------------------------------------------------------------------------------------

/** Un modèle d'email tel que la liste et la fiche ont besoin de le connaître — §9.2, §9.4. */
export type ModeleEmail = Pick<
	Database['public']['Tables']['mail_templates']['Row'],
	'id' | 'workspace_id' | 'name' | 'subject' | 'body_text'
>

/**
 * Colonnes réellement demandées. Exportées pour que les tests vérifient la requête émise.
 *
 * `created_by` en est ABSENTE, et ce n'est pas un oubli : la colonne est une **trace, jamais un
 * droit** (§2.2), aucune politique ne la lit (§2.7 ligne 14), et l'écran ne la montre pas. Ne pas
 * lire ce qu'on ne montre pas est la discipline des deux modules jumeaux.
 *
 * `created_at` et `updated_at` en sont absentes pour la même raison : la liste du §5.39 ne porte
 * aucune date, un modèle n'ayant pas d'histoire à rendre.
 *
 * LA COMPOSITION EST UN GABARIT `as const` : `supabase-js` type la réponse à partir du **littéral**
 * passé à `select`, et une concaténation élargirait le type à `string`, ce qui ferait retomber la
 * ligne rendue sur `GenericStringError`.
 */
export const COLONNES_MODELE_EMAIL = 'id, workspace_id, name, subject, body_text' as const

/**
 * Les modèles visibles par l'appelant, triés par nom.
 *
 * LE TRI SUIT LA TÊTE DE LIGNE (§9.4) : le nom est la clé, `mail_templates_workspace_name_key` le
 * rendant unique par workspace sur sa forme normalisée.
 *
 * La RLS de `0055` fait tout le tri des droits : tout membre du workspace LIT, y compris la
 * lectrice (§2.6). Un appelant anonyme reçoit `200` et zéro ligne — un filtrage, jamais une erreur
 * (§2.7 ligne 1).
 */
export async function lireModelesEmails(
	client: ClientCrm,
	/** `CRM-161` T2.c (docs/SPEC-espace-courant.md §15.4 bis) : la liste de cet espace seul ; omis, tout ce que la RLS rend. */
	idWorkspace?: string,
): Promise<EtatAsync<readonly ModeleEmail[]>> {
	try {
		const tous = client.from('mail_templates').select(COLONNES_MODELE_EMAIL)
		const reponse = await (idWorkspace === undefined ? tous : tous.eq('workspace_id', idWorkspace))
			.order('name')
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		return pret(reponse.data)
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/**
 * La liste fermée des douze variables, telle que la base la porte — §9.3.
 *
 * ELLE N'EST JAMAIS RECOPIÉE ICI, et c'est la décision du §9.3 : `app.mail_template_variables()`
 * est la source unique (§3), le schéma `app` n'est pas exposé par PostgREST — mesuré,
 * `PGRST_DB_SCHEMAS` vaut `public,storage,graphql_public` —, et la migration `0057` pose donc un
 * guichet public qui DÉLÈGUE. Une treizième variable ajoutée au §2.4 paraîtra dans la palette de
 * l'écran sans qu'on touche à l'interface.
 */
export async function lireVariablesModele(
	client: ClientCrm,
): Promise<EtatAsync<readonly string[]>> {
	try {
		const reponse = await client.rpc('mail_template_variables')
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		return pret(reponse.data ?? [])
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** `CRM-112` T5 : une variable de la palette, et le libellé du champ de l'affaire qu'elle cite (`null` : une native). */
export type VariableModele = { readonly nom: string; readonly libelle: string | null }

/**
 * `CRM-112` T5 (docs/SPEC-champs-communs.md §9, précision T5) : les variables de l'espace — les douze natives, puis une par
 * champ de l'affaire actif, sous son libellé — par le guichet `mail_template_workspace_variables`. La liste vient de la base
 * et n'est jamais recopiée ici (§9.3, `docs/DESIGN_SYSTEM.md` §5.39).
 */
export async function lireVariablesModeleEspace(
	client: ClientCrm,
	idWorkspace: string,
): Promise<EtatAsync<readonly VariableModele[]>> {
	try {
		const reponse = await client.rpc('mail_template_workspace_variables', { p_workspace: idWorkspace })
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		return pret((reponse.data ?? []).map((ligne) => ({ nom: ligne.name, libelle: ligne.label ?? null })))
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

// ---------------------------------------------------------------------------------------------
// Ce que l'écran écrit — §9.8
// ---------------------------------------------------------------------------------------------

/**
 * La saisie de la fiche, telle que le composant la porte.
 *
 * `idModele` vaut `null` pour une création. Les trois textes partent **tels quels** vers la base,
 * sans `trim` ni garde : `app.btrim_blancs` est appliqué par les contraintes (§2.2), et normaliser
 * ici doublerait une règle de la base — ce que le §5.3 ter interdit.
 */
export type SaisieModeleEmail = {
	readonly idWorkspace: string
	/** `null` = création ; sinon, l'identifiant du modèle modifié. */
	readonly idModele: string | null
	readonly nom: string
	readonly objet: string
	readonly corps: string
}

/**
 * Les issues d'une écriture — dictionnaire fermé du §9.8.
 *
 * Chacune correspond à une réponse mesurée par `e2e/api/modeles-emails.spec.ts` (§2.7), jamais à
 * une hypothèse. `inconnu` est le **repli nommé** : nommer « je ne sais pas » est une réponse, la
 * déguiser en une cause précise n'en est pas une.
 */
export type IssueEcritureModele =
	/** `201` sur une création, `200` sur une modification : la ligne est rendue. */
	| 'enregistre'
	/** `403`, `42501` : la lectrice n'insère pas (§2.7 ligne 6). */
	| 'refus'
	/**
	 * `200` et `[]` sur un `PATCH` : la politique ne consent pas, et la base ne lève AUCUNE erreur
	 * (§2.7 ligne 7, `docs/SPEC-permissions-rls.md` §7). L'écran le dit en toutes lettres plutôt
	 * que d'annoncer un succès qui n'a pas eu lieu.
	 */
	| 'zero-ligne'
	/** `400`, `23514`, `mail_templates_subject_variables` ou `_body_variables` (§2.5 d et e). */
	| 'variable-inconnue-objet'
	| 'variable-inconnue-corps'
	/** `400`, `23514`, `mail_templates_name_borne` (§2.5 h). */
	| 'nom-borne'
	/** `400`, `23514`, `mail_templates_subject_borne` (§2.5 k, l). */
	| 'objet-borne'
	/** `400`, `23514`, `mail_templates_body_borne` (§2.5 k, l). */
	| 'corps-borne'
	/** `409`, `23505`, `mail_templates_workspace_name_key` (§2.5 i). */
	| 'nom-pris'
	/**
	 * `409`, `23503`, `mail_sequence_steps_template_id_fkey` — §13.9.
	 *
	 * AJOUTÉE PAR LA SOUS-TRANCHE 4c, ET LE §9.7 EST DEVENU FAUX LE JOUR OÙ LA MIGRATION `0059` A
	 * POSÉ CETTE CLÉ. Le §11.4 l'avait annoncé quatre tranches à l'avance — « c'est un travail de
	 * 4c ». MESURÉ le 2026-08-26 par la route, avec le jeton réel de l'administratrice.
	 *
	 * Sans elle, ce refus retomberait sur `inconnu` : l'écran dirait « l'enregistrement a échoué »
	 * là où la cause est connue, nommée par la base, et réparable par le rédacteur.
	 */
	| 'modele-employe'
	/** `401` : la session n'existe plus. */
	| 'session-expiree'
	/** Aucune réponse : la requête n'a jamais abouti. */
	| 'reseau'
	/** Tout le reste. L'interface ne prétend pas savoir, et ne recopie pas le serveur. */
	| 'inconnu'

/**
 * Classe une réponse d'écriture en une issue du dictionnaire fermé.
 *
 * ON CLASSE SUR DES IDENTIFIANTS STABLES, JAMAIS SUR DE LA PROSE : les noms de contrainte sont des
 * identifiants du schéma, versionnés par la migration `0055`, et `e2e/api/modeles-emails.spec.ts`
 * les mesure dans le message rendu par PostgREST. Le message n'est ni rendu, ni journalisé : il
 * entre ici, il en sort une issue.
 *
 * LES DEUX CONTRAINTES DE VARIABLES SONT DISTINGUÉES, et c'est pour cela que la migration `0055`
 * en nomme deux plutôt qu'une (§2.3) : sans cette distinction, l'écran devrait deviner près de quel
 * champ poser son message.
 *
 * L'ORDRE DES TESTS COMPTE : `mail_templates_subject_variables` contient `mail_templates_subject`,
 * si bien qu'un test de borne posé d'abord capturerait un refus de variable. Les deux contraintes
 * de variables sont donc examinées AVANT les bornes.
 */
export function classerEcritureModele(
	statutHttp: number | undefined,
	message: string | null,
): IssueEcritureModele {
	if (statutHttp === undefined || statutHttp === 0) return 'reseau'
	if (message === null) {
		return statutHttp >= 200 && statutHttp < 300 ? 'enregistre' : 'inconnu'
	}
	if (message.includes('mail_templates_subject_variables')) return 'variable-inconnue-objet'
	if (message.includes('mail_templates_body_variables')) return 'variable-inconnue-corps'
	if (message.includes('mail_templates_name_borne')) return 'nom-borne'
	if (message.includes('mail_templates_subject_borne')) return 'objet-borne'
	if (message.includes('mail_templates_body_borne')) return 'corps-borne'
	if (message.includes('mail_templates_workspace_name_key')) return 'nom-pris'
	// LE `on delete restrict` DE LA MIGRATION `0059`, VU PAR LA ROUTE — §13.9. Il est testé APRÈS les
	// contraintes de `mail_templates` et cela n'a aucune conséquence : `mail_sequence_steps_…` ne
	// partage aucun préfixe avec elles.
	if (message.includes('mail_sequence_steps_template_id_fkey')) return 'modele-employe'
	if (statutHttp === 401) return 'session-expiree'
	if (statutHttp === 403) return 'refus'
	return 'inconnu'
}

export type ResultatEcritureModele =
	| { readonly issue: 'enregistre'; readonly modele: ModeleEmail }
	| { readonly issue: Exclude<IssueEcritureModele, 'enregistre'> }

/** Le corps envoyé à la base, calculé depuis la saisie — `workspace_id` seulement à la création. */
export function corpsEcritureModele(
	saisie: SaisieModeleEmail,
): Record<string, string> {
	const corps: Record<string, string> = {
		name: saisie.nom,
		subject: saisie.objet,
		body_text: saisie.corps,
	}
	// `workspace_id` n'est envoyé QU'À LA CRÉATION : le renvoyer sur un `PATCH` proposerait de
	// déplacer un modèle d'un workspace à l'autre, geste qu'aucune spécification ne prend et que la
	// clause `with check` refuserait par zéro ligne — un refus qui se lirait comme un défaut.
	if (saisie.idModele === null) corps['workspace_id'] = saisie.idWorkspace
	return corps
}

/**
 * Écrit un modèle — création ou modification, selon que `idModele` est nul.
 *
 * LA LIGNE ÉCRITE EST RELUE PAR `select()`, et ce n'est pas un confort : c'est le seul moyen de
 * distinguer un `PATCH` **consenti** d'un `PATCH` que la politique a laissé passer sans rien
 * écrire. Sans `select()`, PostgREST rend `204` dans les deux cas, et l'écran annoncerait un succès
 * qui n'a pas eu lieu (§2.7 ligne 7).
 */
export async function enregistrerModeleEmail(
	client: ClientCrm,
	saisie: SaisieModeleEmail,
): Promise<ResultatEcritureModele> {
	try {
		const corps = corpsEcritureModele(saisie)
		const reponse =
			saisie.idModele === null
				? await client
						.from('mail_templates')
						.insert(corps as never)
						.select(COLONNES_MODELE_EMAIL)
				: await client
						.from('mail_templates')
						.update(corps as never)
						.eq('id', saisie.idModele)
						.select(COLONNES_MODELE_EMAIL)
		const issue = classerEcritureModele(
			reponse.status,
			reponse.error === null ? null : reponse.error.message,
		)
		if (issue !== 'enregistre') return { issue }
		const lignes = reponse.data ?? []
		// ZÉRO LIGNE N'EST PAS UN SUCCÈS. C'est le refus silencieux de la politique, et l'écran le
		// nomme (§9.8) plutôt que de le confondre avec un enregistrement.
		if (lignes.length === 0) return { issue: 'zero-ligne' }
		const premiere = lignes[0]
		if (premiere === undefined) return { issue: 'inconnu' }
		return { issue: 'enregistre', modele: premiere }
	} catch (cause) {
		// `supabase-js` peut relancer une panne de transport plutôt que la rendre.
		void cause
		return { issue: 'reseau' }
	}
}

/** Les issues d'une suppression — mêmes causes, et le même zéro-ligne (§2.7 ligne 8, §9.7). */
export type IssueSuppressionModele =
	| 'supprime'
	| 'zero-ligne'
	/** Le `on delete restrict` de la migration `0059`, vu par la route — §13.9. */
	| 'modele-employe'
	| 'refus'
	| 'session-expiree'
	| 'reseau'
	| 'inconnu'

/**
 * Supprime un modèle — §9.7.
 *
 * `select()` EST INDISPENSABLE ICI, et pour une raison mesurée : la lectrice qui confirme reçoit
 * `204` et **la ligne est toujours là** (§2.7 ligne 8). Sans relecture des lignes supprimées,
 * l'écran annoncerait une suppression que la base a refusée en silence.
 */
export async function supprimerModeleEmail(
	client: ClientCrm,
	idModele: string,
): Promise<IssueSuppressionModele> {
	try {
		const reponse = await client
			.from('mail_templates')
			.delete()
			.eq('id', idModele)
			.select('id')
		if (reponse.error !== null) {
			const issue = classerEcritureModele(reponse.status, reponse.error.message)
			if (
				issue === 'modele-employe' ||
				issue === 'refus' ||
				issue === 'session-expiree' ||
				issue === 'reseau'
			) {
				return issue
			}
			return 'inconnu'
		}
		return (reponse.data ?? []).length === 0 ? 'zero-ligne' : 'supprime'
	} catch (cause) {
		void cause
		return 'reseau'
	}
}

// ---------------------------------------------------------------------------------------------
// La prévisualisation — §9.5, §9.6
// ---------------------------------------------------------------------------------------------

/** Une affaire telle que le sélecteur de prévisualisation a besoin de la connaître — §9.5. */
export type AffairePrevisualisation = Pick<
	Database['public']['Tables']['cards']['Row'],
	'id' | 'title'
>

/** Deux colonnes, et pas une de plus : le sélecteur ne rend qu'un titre (§9.2). */
export const COLONNES_AFFAIRE_PREVISUALISATION = 'id, title' as const

/**
 * Les affaires visibles par l'appelant, triées par titre — §9.5.
 *
 * POURQUOI UNE LECTURE DÉDIÉE PLUTÔT QUE `lirePageCards`. Celle-là est **paginée** et porte une
 * vingtaine de colonnes destinées à la liste des affaires : l'employer ici rapatrierait tout un
 * écran pour n'en rendre que le titre, et sa pagination obligerait le sélecteur à défiler ou à
 * mentir sur ce qu'il propose. Deux colonnes non paginées sont la forme exacte du besoin.
 *
 * **AUCUNE LIMITE, ET C'EST UNE LIMITE NOMMÉE.** MESURÉ : le seed porte **41** affaires, ce qu'un
 * `select` rend sans peine. Un workspace qui en porterait des milliers ferait de ce sélecteur une
 * liste impraticable, et il faudrait alors une recherche — que personne n'a spécifiée. Poser
 * aujourd'hui une pagination sans mesure serait l'optimisation que `CLAUDE.md` §21 refuse ; la
 * limite est donc écrite ici plutôt que devinée par le prochain lecteur.
 *
 * Aucune affaire n'est filtrée : la RLS fait tout le tri des droits, et la lectrice ne voit pas les
 * affaires du track qui lui est fermé (§8.8 ligne 5).
 */
export async function lireAffairesPrevisualisation(
	client: ClientCrm,
	/** `CRM-161` T2.c (docs/SPEC-espace-courant.md §15.4 bis, décision 975) : les affaires de l'espace du modèle seul. */
	idWorkspace?: string,
): Promise<EtatAsync<readonly AffairePrevisualisation[]>> {
	try {
		const toutes = client.from('cards').select(COLONNES_AFFAIRE_PREVISUALISATION)
		const reponse = await (idWorkspace === undefined ? toutes : toutes.eq('workspace_id', idWorkspace)).order('title')
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		return pret(reponse.data)
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Un rattachement de l'affaire choisie, tel que le sélecteur le nomme — §15.4 (`CRM-111` T6.2). */
export type RattachementPrevisualisation = {
	readonly id: string
	readonly track: string
	readonly channel: string
}

/** L'identifiant et le chemin du rattachement, rien de plus (§15.4). */
export const COLONNES_RATTACHEMENT_PREVISUALISATION =
	'id, channels!card_placements_channel_fk(name, tracks(name))' as const

type LigneRattachementPrevisualisation = {
	readonly id: string
	readonly channels: { readonly name: string; readonly tracks: { readonly name: string } | null } | null
}

/**
 * Les rattachements lisibles d'une affaire, du plus ancien au plus récent — §15.4 (`CRM-111` T6.2).
 *
 * L'ORDRE EST CELUI DE LA BASE (`created_at`, puis `id`) : le premier est celui que `render_email_template` rend sans
 * rattachement désigné, et c'est sur lui que le sélecteur s'ouvre. La RLS de `card_placements` retranche ce que
 * l'appelant ne lit pas ; aucun filtre n'est recopié ici.
 */
export async function lireRattachementsPrevisualisation(
	client: ClientCrm,
	idAffaire: string,
): Promise<EtatAsync<readonly RattachementPrevisualisation[]>> {
	try {
		const reponse = await client
			.from('card_placements')
			.select(COLONNES_RATTACHEMENT_PREVISUALISATION)
			.eq('card_id', idAffaire)
			.order('created_at')
			.order('id')
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		const lignes = (reponse.data ?? []) as unknown as readonly LigneRattachementPrevisualisation[]
		return pret(
			lignes.map((ligne) => ({
				id: ligne.id,
				track: ligne.channels?.tracks?.name ?? '',
				channel: ligne.channels?.name ?? '',
			})),
		)
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

/** Ce que `public.render_email_template` rend — §8.3, les trois colonnes. */
export type RenduModeleEmail = {
	readonly subject: string
	readonly body_text: string
	/** Les trous dont la source est nulle, TRIÉS et DÉDOUBLONNÉS par la base (§8.4). */
	readonly null_variables: readonly string[]
}

/**
 * Les trois sources de la prévisualisation, telles que les sélecteurs les portent — §9.5.
 *
 * LES TROIS SONT DES CHAÎNES, ET LA CHAÎNE VIDE SIGNIFIE « AUCUN CHOIX » : c'est ce qu'un `select`
 * dont l'option de tête est vide rend, et la convertir dans le composant y ferait naître une garde
 * que le §5.3 ter interdit. La conversion vit ici.
 */
export type SourcesPrevisualisation = {
	readonly idModele: string
	readonly idAffaire: string
	readonly idContact: string
	readonly idIdentite: string
	/** Le rattachement choisi (§15.4) ; la chaîne vide, aucun : la base rend alors le plus ancien lisible. */
	readonly idRattachement?: string
}

/**
 * Rend un modèle appliqué à une affaire — §8.3, §9.5.
 *
 * `null` SIGNIFIE ZÉRO LIGNE, et zéro ligne N'EST PAS UNE ERREUR : la fonction rend zéro ligne
 * lorsque le modèle ou l'affaire n'est pas lisible, et **un identifiant inconnu et un identifiant
 * masqué rendent la même chose** (§8.3). L'écran les confond dans une seule phrase, parce que les
 * distinguer divulguerait ce que le zéro-ligne cache (§9.6).
 *
 * UNE AFFAIRE NON CHOISIE N'EST PAS TRAITÉE À PART : la chaîne vide part en `null`, la fonction
 * rend zéro ligne, et l'écran affiche la même phrase. Poser ici une garde ferait deux chemins pour
 * un seul état.
 */
export async function rendreModeleEmail(
	client: ClientCrm,
	sources: SourcesPrevisualisation,
): Promise<EtatAsync<RenduModeleEmail | null>> {
	try {
		const reponse = await client.rpc('render_email_template', {
			p_template_id: sources.idModele,
			p_card_id: sources.idAffaire === '' ? (null as never) : sources.idAffaire,
			p_contact_id: sources.idContact === '' ? (null as never) : sources.idContact,
			p_identity_id: sources.idIdentite === '' ? (null as never) : sources.idIdentite,
			// `CRM-111` T6.2 (§15.2) : absent plutôt que nul quand rien n'est choisi, le défaut de la base fait le reste.
			...(sources.idRattachement === undefined || sources.idRattachement === ''
				? {}
				: { p_placement_id: sources.idRattachement }),
		})
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		const lignes = (reponse.data ?? []) as readonly RenduModeleEmail[]
		const premiere = lignes[0]
		if (premiere === undefined) return pret(null)
		return pret({
			subject: premiere.subject,
			body_text: premiere.body_text,
			// La base rend `text[]`, jamais `null` — mais un cache de schéma périmé rend une colonne
			// absente, et un `.length` sur `undefined` ferait planter l'écran (`docs/SPEC-types.md`).
			null_variables: premiere.null_variables ?? [],
		})
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}

// ---------------------------------------------------------------------------------------------
// La palette de variables — §9.3
// ---------------------------------------------------------------------------------------------

/** Le texte d'un trou, dans la graphie EXACTE que la base accepte (§2.3). */
export function trouDe(variable: string): string {
	return `{{${variable}}}`
}

/**
 * Insère un trou dans un texte à une position donnée, et rend la position du curseur APRÈS.
 *
 * LA POSITION EST CELLE DU CURSEUR, ET NON LA FIN DU TEXTE : un rédacteur qui pose une variable au
 * milieu d'une phrase ne veut pas la voir atterrir à la fin du corps. Une position hors bornes —
 * qu'un `input` jamais visité peut rendre — est ramenée à la fin du texte, jamais rejetée : ce
 * repli est écrit ici plutôt que découvert par un `slice` silencieusement faux.
 *
 * UNE SÉLECTION EST REMPLACÉE, elle n'est pas doublée : `debut` et `fin` sont les deux bornes que
 * l'élément rend, et elles sont égales lorsque rien n'est sélectionné.
 */
export function insererTrou(
	texte: string,
	debut: number,
	fin: number,
	variable: string,
): { readonly texte: string; readonly curseur: number } {
	const trou = trouDe(variable)
	const borneDebut = Number.isFinite(debut) ? Math.min(Math.max(debut, 0), texte.length) : texte.length
	const borneFin = Number.isFinite(fin) ? Math.min(Math.max(fin, borneDebut), texte.length) : borneDebut
	return {
		texte: `${texte.slice(0, borneDebut)}${trou}${texte.slice(borneFin)}`,
		curseur: borneDebut + trou.length,
	}
}

/**
 * Le texte rendu pour une identité dans le sélecteur de prévisualisation — `libellé — adresse`.
 *
 * C'est la forme du §5.35, et pour son motif exact : deux identités d'une même personne peuvent
 * porter le même libellé, et l'adresse est leur clé.
 */
export function libelleIdentitePrevisualisation(identite: {
	readonly label: string
	readonly from_address: string
}): string {
	return `${identite.label} — ${identite.from_address}`
}

/**
 * Le texte rendu pour un contact dans le sélecteur — le nom, et l'adresse quand elle existe.
 *
 * Un contact sans adresse ne produit ni tiret ni valeur inventée : la règle de la cellule vide du
 * §5.9. Deux homonymes se distinguent alors par leur seule position, ce qui est l'état du produit —
 * `contacts` ne porte aucune autre donnée distinctive obligatoire.
 */
export function libelleContactPrevisualisation(contact: {
	readonly full_name: string
	readonly email: string | null
}): string {
	const adresse = contact.email?.trim() ?? ''
	return adresse === '' ? contact.full_name : `${contact.full_name} — ${adresse}`
}

/**
 * Le contact que la prévisualisation affiche après le choix d'une affaire — `CRM-124`.
 *
 * @spec CRM-124 (docs/BACKLOG.md) T2 ; docs/SPEC-modeles-emails.md §9.5 (révision `CRM-124`,
 *       décision 806) ; docs/DESIGN_SYSTEM.md §5.39
 *
 * Le contact par défaut d'une affaire est son UNIQUE contact rattaché : aucun ou plusieurs, il n'y
 * en a pas — choisir entre plusieurs serait deviner. UN CHOIX MANUEL N'EST JAMAIS ÉCRASÉ : le
 * contact courant n'est remplacé que s'il est vide ou s'il est encore la présélection précédente,
 * auquel cas une affaire qui n'en justifie aucune le ramène à « Aucun contact ».
 *
 * `rattaches` vaut `null` quand la lecture des rattachements a échoué : comme une affaire sans
 * rattachement, rien n'est présélectionné — et une présélection héritée de l'affaire précédente est
 * retirée, l'affaire choisie ne la justifiant pas.
 *
 * LE CONTACT PAR DÉFAUT N'EST RETENU QUE S'IL EST PROPOSÉ par le sélecteur (`idsProposes`) : sinon
 * le sélecteur afficherait « Aucun contact » pendant que le rendu recevrait un identifiant, et la
 * base doit recevoir l'identifiant affiché (§9.5).
 */
export function contactApresChoixAffaire({
	rattaches,
	idsProposes,
	idContactCourant,
	idPreselectionPrecedente,
}: {
	readonly rattaches: readonly { readonly contactId: string }[] | null
	readonly idsProposes: ReadonlySet<string>
	readonly idContactCourant: string
	readonly idPreselectionPrecedente: string
}): { readonly idContact: string; readonly idPreselection: string } {
	const libre = idContactCourant === '' || idContactCourant === idPreselectionPrecedente
	if (!libre) return { idContact: idContactCourant, idPreselection: '' }
	const unique = rattaches !== null && rattaches.length === 1 ? (rattaches[0]?.contactId ?? '') : ''
	const parDefaut = idsProposes.has(unique) ? unique : ''
	return { idContact: parDefaut, idPreselection: parDefaut }
}

// ---------------------------------------------------------------------------------------------
// L'aperçu sur un jeu d'exemple — `CRM-125`, §14
// ---------------------------------------------------------------------------------------------

/**
 * Un aperçu rendu par `public.render_mail_template_sample` (§14.2).
 *
 * @spec CRM-125 (docs/BACKLOG.md) T3 ; docs/SPEC-modeles-emails.md §14.2, §14.4
 */
export type ApercuExemple = {
	readonly subject: string
	readonly body_text: string
	/** Rendue telle quelle, jamais substituée (§10.8) ; `null` sans signature. */
	readonly signature_text: string | null
	/** Vrai quand l'expéditeur est fictif : la personne n'a ni identité par défaut, ni identité unique (§14.4). */
	readonly identity_is_sample: boolean
}

/**
 * Rend un modèle sur le jeu d'exemple du §14.3.
 *
 * @spec CRM-125 (docs/BACKLOG.md) T3 ; docs/SPEC-modeles-emails.md §14.2, §14.5
 *
 * `null` SIGNIFIE ZÉRO LIGNE : le modèle n'est pas lisible, et l'écran dit « Ce modèle n'est plus lisible. » —
 * jamais une erreur, comme `rendreModeleEmail`.
 */
export async function rendreApercuExemple(
	client: ClientCrm,
	idModele: string,
): Promise<EtatAsync<ApercuExemple | null>> {
	try {
		const reponse = await client.rpc('render_mail_template_sample', { p_template_id: idModele })
		if (reponse.error !== null) {
			return enErreur(classerErreur(reponse.status, reponse.error.message))
		}
		const premiere = ((reponse.data ?? []) as readonly ApercuExemple[])[0]
		if (premiere === undefined) return pret(null)
		return pret({
			subject: premiere.subject,
			body_text: premiere.body_text,
			signature_text: premiere.signature_text ?? null,
			identity_is_sample: premiere.identity_is_sample === true,
		})
	} catch (cause) {
		return enErreur(classerErreur(undefined, cause instanceof Error ? cause.message : String(cause)))
	}
}
