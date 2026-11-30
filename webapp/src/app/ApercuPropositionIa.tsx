// @spec CRM-097 (docs/BACKLOG.md) — tranche T2.c : l'aperçu modifiable d'une suggestion de workflow
// @spec docs/SPEC-ia.md §12.5 (« Relire » et « Corriger à la main » : ce qui se corrige, les retraits en cascade,
//       l'ajout d'une transition) ; docs/JOURNAL.md décision 618 (point 7)
// @spec docs/DESIGN_SYSTEM.md §5.52 (l'ordre de l'éditeur, nœud nommé par un mot, ce qui se corrige est un champ et
//       ce qui ne se corrige pas un texte, retraits sans confirmation et annoncés, l'étape initiale en radio),
//       §5.15 (listes et non diagramme, « Vers <étape> », clés en `code`, choix dans un `fieldset`), §5.7 (champs),
//       §8 (chaque contrôle nommé), §9 (icônes Lucide), §10 (aucun texte en dur)
// @spec CRM-097 tranche T3.c — docs/DESIGN_SYSTEM.md §5.53 (précisions : le type d'un champ CONSERVÉ se rend en texte
//       tant qu'il est celui du champ vivant ; un libellé de transition vide porte « Libellé de l'étape d'arrivée ») ;
//       docs/SPEC-ia.md §13.1 ; décision 620
// @spec CRM-113 (docs/BACKLOG.md) tranche T3 — docs/DESIGN_SYSTEM.md §5.52 bis (« Nom de l'étape » et « Probabilité de
//       l'étape » sur chaque étape, l'exemple à la valeur du nœud, le nom effectif partout, « Utiliser le nœud du
//       catalogue » qui garde le nom) ; docs/SPEC-ia.md §14.7 ; décisions 646 et 677
// @spec CRM-113 tranche T5 — décision 679 : l'étape lue et écrite par ses clés `label` et `probability`
// @spec CRM-112 (docs/BACKLOG.md) tranche T2.d.3 — docs/DESIGN_SYSTEM.md §5.52 ter (la section « Champs communs exigés »
//       après « Exigences », rendue seulement si la proposition porte la liste ; le champ nommé par son libellé, sa clé
//       en `code`, « Archivé », une clé inconnue rendue telle quelle ; retrait sans ajout) ; docs/SPEC-ia.md §6.1,
//       §12.5 ; décision 825
//
// Composant contrôlé : il ne garde que l'état d'ouverture du formulaire d'ajout. Chaque geste rend la proposition
// modifiée — et, pour un retrait, l'annonce de ce qu'il a emporté — au panneau, qui tient le brouillon.

import { useEffect, useId, useRef, useState } from 'react'
import { ArrowRight, Plus, Trash2 } from 'lucide-react'
import { Button } from '../components/ui/Button'
import { t } from '../i18n'
import type { CleTraduction } from '../i18n/fr'
import type { EtatAsync } from '../lib/async'
import type { ChampCommunIa } from '../lib/assistant-ia'
import {
	ajouterTransition,
	designerInitiale,
	modifierChamp,
	modifierEtape,
	modifierNoeud,
	modifierRegle,
	modifierTransition,
	noeudPropose,
	nomEffectifEtape,
	renommerWorkflow,
	retirerChamp,
	retirerEtape,
	retirerExigence,
	retirerExigenceCommune,
	retirerRegle,
	retirerTransition,
	utiliserNoeudDuCatalogue,
	type NoeudDuCatalogueIa,
	type PropositionIa,
} from '../lib/brouillon-ia'

// Clés écrites en toutes lettres, jamais composées (convention de `LIBELLES_TYPE` dans l'éditeur, contrôle des
// clés mortes de `i18n.test.ts`).
const LIBELLES_TYPE: Readonly<Record<string, CleTraduction>> = {
	text: 'admin.workflows.fields.type.text',
	textarea: 'admin.workflows.fields.type.textarea',
	number: 'admin.workflows.fields.type.number',
	money: 'admin.workflows.fields.type.money',
	date: 'admin.workflows.fields.type.date',
	datetime: 'admin.workflows.fields.type.datetime',
	select: 'admin.workflows.fields.type.select',
	multiselect: 'admin.workflows.fields.type.multiselect',
	checkbox: 'admin.workflows.fields.type.checkbox',
	url: 'admin.workflows.fields.type.url',
	email: 'admin.workflows.fields.type.email',
	phone: 'admin.workflows.fields.type.phone',
	user: 'admin.workflows.fields.type.user',
	contact: 'admin.workflows.fields.type.contact',
	file: 'admin.workflows.fields.type.file',
}
const TYPES = Object.keys(LIBELLES_TYPE)
const LIBELLES_NATURE: Readonly<Record<string, CleTraduction>> = {
	open: 'admin.catalog.kind.open',
	won: 'admin.catalog.kind.won',
	lost: 'admin.catalog.kind.lost',
}
const NATURES = Object.keys(LIBELLES_NATURE)
const LIBELLES_VISIBILITE: Readonly<Record<string, CleTraduction>> = {
	hidden: 'admin.workflows.rules.state.hidden',
	visible: 'admin.workflows.rules.state.visible',
	required: 'admin.workflows.rules.state.required',
}
const VISIBILITES = Object.keys(LIBELLES_VISIBILITE)

/** Un libellé connu, ou la valeur brute que la proposition porte — une valeur inconnue se montre, la base la dira. */
const libelleDe = (libelles: Readonly<Record<string, CleTraduction>>, valeur: string): string => {
	const cle = Object.hasOwn(libelles, valeur) ? libelles[valeur] : undefined
	return cle === undefined ? valeur : t(cle)
}

/** Le libellé d'un type de champ, d'une visibilité — partagés avec le différentiel (§5.53). */
export const libelleType = (type: string): string => libelleDe(LIBELLES_TYPE, type)
export const libelleVisibilite = (visibilite: string): string => libelleDe(LIBELLES_VISIBILITE, visibilite)

const CHAMP = 'min-h-[var(--size-target)] rounded-sm border border-border bg-surface px-3'
const LISTE = 'flex flex-col divide-y divide-border rounded-lg border border-border'
const LIGNE = 'flex flex-wrap items-center gap-2 px-3 py-2'
const LIGNE_DOUBLE = 'flex flex-col gap-2 px-3 py-2'
const CLE = 'rounded-sm bg-hover px-1'
const PILULE = 'rounded-full bg-hover px-2 text-xs text-text-2'

type ProprietesApercu = {
	readonly proposal: PropositionIa
	/** Les nœuds VIVANTS du catalogue : clé → libellé et probabilité par défaut. */
	readonly catalog: ReadonlyMap<string, NoeudDuCatalogueIa>
	readonly desactive: boolean
	readonly onChange: (proposition: PropositionIa, annonce?: string) => void
	/** La composition vivante, pour une suggestion qui fait évoluer un workflow existant (§5.53) ; absente sinon. */
	readonly vivante?: PropositionIa | null
	/** Les champs communs de l'espace, par clé, pour nommer ceux que la proposition exige (§5.52 ter). */
	readonly champsCommuns?: EtatAsync<ReadonlyMap<string, ChampCommunIa>> | null
}

export function ApercuPropositionIa({
	proposal: p,
	catalog: catalogue,
	desactive,
	onChange,
	vivante = null,
	champsCommuns = null,
}: ProprietesApercu) {
	const prefixe = useId()
	const [ajoutOuvert, setAjoutOuvert] = useState(false)
	// Les champs « Nom de l'étape », par clé : « Utiliser le nœud du catalogue » disparaît sous le doigt, et le focus
	// passe au nom de l'étape, qui reste monté et porte le nom gardé (§5.52 bis, §5.13).
	const champsNom = useRef(new Map<string, HTMLInputElement>())
	// Fermé, le formulaire d'ajout rend le focus à la commande qui l'a ouvert — différé d'un rendu, la commande
	// étant démontée pendant la saisie (§5.25). Aucune temporisation.
	const boutonAjout = useRef<HTMLButtonElement | null>(null)
	const [rendreFocus, setRendreFocus] = useState(false)
	useEffect(() => {
		if (!rendreFocus || ajoutOuvert) return
		boutonAjout.current?.focus()
		setRendreFocus(false)
	}, [rendreFocus, ajoutOuvert])
	const fermerAjout = () => {
		setAjoutOuvert(false)
		setRendreFocus(true)
	}

	// Le nom EFFECTIF partout (§5.52 bis) : celui de l'étape s'il est posé, sinon celui de son nœud.
	const nomEtape = (cle: string) => nomEffectifEtape(p, cle, catalogue)
	// Un groupe de radios ne sait montrer qu'UN choix : quand la proposition porte plusieurs étapes initiales — un
	// défaut, que la base dit —, aucun radio n'est coché, plutôt que le dernier rendu, qui mentirait (§5.52).
	const initiales = p.steps.filter((e) => e.is_initial).length
	const nomChamp = (cle: string) => p.fields.find((c) => c.key === cle)?.label || cle
	// Un champ commun : par son libellé quand l'espace le porte ; sinon sa clé, jamais un libellé inventé (§5.52 ter).
	const champCommun = (cle: string) => (champsCommuns?.statut === 'pret' ? champsCommuns.donnees.get(cle) : undefined)
	const departs = [
		...p.steps.map((e) => e.node),
		...p.transitions.map((x) => x.from).filter((de, i, toutes) => !p.steps.some((e) => e.node === de) && toutes.indexOf(de) === i),
	]

	return (
		<div className="flex flex-col gap-6" data-testid="ia-apercu">
			<div className="flex flex-col gap-1">
				<label htmlFor={`${prefixe}-nom`} className="text-sm text-text-2">
					{t('ia.apercu.nom')}
				</label>
				<input
					id={`${prefixe}-nom`}
					value={p.workflow.name}
					disabled={desactive}
					onChange={(e) => onChange(renommerWorkflow(p, e.target.value))}
					className={CHAMP}
				/>
			</div>

			<section className="flex flex-col gap-2" aria-labelledby={`${prefixe}-etapes`}>
				<h3 id={`${prefixe}-etapes`}>{t('ia.apercu.etapes')}</h3>
				{p.steps.length === 0 ? (
					<p className="text-sm text-text-2">{t('ia.apercu.etapes.vide')}</p>
				) : (
					<ol className={LISTE}>
						{p.steps.map((etape) => {
							const propose = noeudPropose(p, etape.node)
							const duCatalogue = catalogue.get(etape.node)
							const auCatalogue = duCatalogue !== undefined
							const nom = nomEtape(etape.node)
							// Ce que l'étape affiche quand elle ne surcharge rien : le libellé et la probabilité de son nœud.
							const libelleNoeud = propose?.label || duCatalogue?.label || etape.node
							const probabiliteNoeud = propose === undefined ? duCatalogue?.probability : propose.probability
							return (
								<li key={etape.node} className={LIGNE_DOUBLE} data-testid="ia-etape">
									{/* Deux lignes à tous les paliers : le nom et son retrait, puis les attributs — un repli régulier, jamais
									    variable d'une ligne à l'autre (§5.37, défaut vu sur les captures à 390 et 1152 px). */}
									<div className="flex items-center gap-2">
										{/* Le nom de l'ÉTAPE, pour toute étape (§5.52 bis) : vide, l'étape garde celui de son nœud, que
										    l'exemple montre. */}
										<input
											ref={(champ) => {
												if (champ === null) champsNom.current.delete(etape.node)
												else champsNom.current.set(etape.node, champ)
											}}
											aria-label={t('ia.apercu.nom_etape', { etape: etape.node })}
											value={etape.label ?? ''}
											placeholder={libelleNoeud}
											disabled={desactive}
											onChange={(e) => onChange(modifierEtape(p, etape.node, { label: e.target.value }))}
											className={`${CHAMP} min-w-0 flex-1 font-medium placeholder:font-normal placeholder:text-text-3`}
										/>
										<Button
											taille="compacte"
											variante="discret"
											aria-label={t('ia.apercu.retirer_etape', { etape: nom })}
											disabled={desactive}
											onClick={() => {
												const { proposal: proposition, emportes } = retirerEtape(p, etape.node)
												onChange(
													proposition,
													t('ia.annonce.retrait.etape', {
														etape: nom,
														transitions: String(emportes.transitions),
														regles: String(emportes.rules),
														exigences: String(emportes.required_fields),
													}),
												)
											}}
										>
											<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
										</Button>
									</div>
									{/* Deux groupes qui se replient ENTIERS : l'identité du nœud, puis ses réglages — dont la largeur est
									    la même à chaque ligne, si bien que le repli l'est aussi (vu à 390 px). */}
									<div className="flex flex-wrap items-center gap-2">
										<span className="flex items-center gap-2">
											<code className={CLE}>{etape.node}</code>
											<span className={PILULE}>
												{propose !== undefined
													? t('ia.apercu.noeud.nouveau')
													: auCatalogue
														? t('ia.apercu.noeud.catalogue')
														: t('ia.apercu.noeud.inconnu')}
											</span>
										</span>
										<span className="flex flex-wrap items-center gap-2">
										{propose === undefined ? null : (
											<>
												<input
													aria-label={t('ia.apercu.libelle_noeud', { etape: etape.node })}
													value={propose.label}
													disabled={desactive}
													onChange={(e) => onChange(modifierNoeud(p, etape.node, { label: e.target.value }))}
													className={`${CHAMP} min-w-0 flex-1 basis-[16rem]`}
												/>
												<select
													aria-label={t('ia.apercu.nature', { etape: nom })}
													value={propose.nature}
													disabled={desactive}
													onChange={(e) => onChange(modifierNoeud(p, etape.node, { nature: e.target.value }))}
													className={CHAMP}
												>
													{NATURES.includes(propose.nature) ? null : (
														<option value={propose.nature}>{propose.nature}</option>
													)}
													{NATURES.map((nature) => (
														<option key={nature} value={nature}>
															{libelleDe(LIBELLES_NATURE, nature)}
														</option>
													))}
												</select>
												{/* Deux probabilités peuvent se suivre — celle du nœud, celle de l'étape : chacune porte son étiquette
												    visible et son unité, sans quoi deux « 50 » côte à côte ne disent pas lequel est lequel (§5.52 bis,
												    défaut vu sur la capture). */}
												<label className="inline-flex items-center gap-2 text-sm text-text-2">
													<span>{t('ia.apercu.probabilite_noeud.visible')}</span>
													<input
														type="number"
														min={0}
														max={100}
														aria-label={t('ia.apercu.probabilite_noeud', { etape: etape.node })}
														value={propose.probability ?? ''}
														disabled={desactive}
														onChange={(e) =>
															onChange(modifierNoeud(p, etape.node, { probability: e.target.value === '' ? null : Number(e.target.value) }))
														}
														className={`${CHAMP} w-[6rem] text-base tabular-nums text-text`}
													/>
													<span aria-hidden="true">%</span>
												</label>
											</>
										)}
										<label className="inline-flex items-center gap-2 text-sm text-text-2">
											<span>{t('ia.apercu.probabilite_etape.visible')}</span>
											<input
												type="number"
												aria-label={t('ia.apercu.probabilite_etape', { etape: etape.node })}
												value={etape.probability ?? ''}
												placeholder={probabiliteNoeud === null || probabiliteNoeud === undefined ? undefined : String(probabiliteNoeud)}
												disabled={desactive}
												onChange={(e) =>
													onChange(modifierEtape(p, etape.node, { probability: e.target.value === '' ? null : Number(e.target.value) }))
												}
												className={`${CHAMP} w-[6rem] text-base tabular-nums text-text placeholder:text-text-3`}
											/>
											<span aria-hidden="true">%</span>
										</label>
										<label className="inline-flex min-h-[var(--size-target)] items-center gap-2 text-sm">
											<input
												type="radio"
												name={`${prefixe}-initiale`}
												className="size-6 accent-[var(--color-brand)]"
												aria-label={t('ia.apercu.initiale.choisir', { etape: nom })}
												checked={etape.is_initial && initiales === 1}
												disabled={desactive}
												onChange={() => onChange(designerInitiale(p, etape.node))}
											/>
											<span aria-hidden="true">{t('ia.apercu.initiale')}</span>
										</label>
										{propose !== undefined && auCatalogue ? (
											<Button
												taille="compacte"
												variante="discret"
												disabled={desactive}
												onClick={() => {
													// Le nom et la probabilité du nœud proposé passent sur l'étape quand ils diffèrent du catalogue
													// (§5.52 bis) ; l'annonce dit le nom gardé.
													const modifiee = utiliserNoeudDuCatalogue(p, etape.node, duCatalogue)
													const garde = modifiee.steps.find((e) => e.node === etape.node)?.label ?? null
													onChange(
														modifiee,
														garde === null
															? t('ia.annonce.noeud_catalogue', { etape: etape.node })
															: t('ia.annonce.noeud_catalogue.nom_garde', { etape: etape.node, nom: garde }),
													)
													champsNom.current.get(etape.node)?.focus()
												}}
											>
												{t('ia.apercu.utiliser_catalogue')}
											</Button>
										) : null}
										</span>
									</div>
								</li>
							)
						})}
					</ol>
				)}
			</section>

			<section className="flex flex-col gap-2" aria-labelledby={`${prefixe}-transitions`}>
				<h3 id={`${prefixe}-transitions`}>{t('ia.apercu.transitions')}</h3>
				{p.steps.length === 0 && p.transitions.length === 0 ? (
					<p className="text-sm text-text-2">{t('ia.apercu.transitions.vide')}</p>
				) : (
					<ul className="flex flex-col gap-3">
						{departs.map((de) => {
							const sorties = p.transitions.map((x, rang) => ({ x, rang })).filter(({ x }) => x.from === de)
							return (
								<li key={de} className="flex flex-col gap-1">
									<h4 className="text-sm font-medium text-text-2">{t('ia.apercu.depuis', { etape: nomEtape(de) })}</h4>
									{sorties.length === 0 ? (
										<p className="text-sm text-text-3">{t('ia.apercu.sorties.vide')}</p>
									) : (
										<ul className={LISTE}>
											{sorties.map(({ x, rang }) => (
												<li key={`${x.from}>${x.to}#${rang}`} className={LIGNE_DOUBLE} data-testid="ia-transition">
													<div className="flex items-center gap-2">
														<ArrowRight aria-hidden="true" size={16} strokeWidth={2} className="text-text-3" />
														<span className="min-w-0 flex-1 font-medium">{t('ia.apercu.vers', { etape: nomEtape(x.to) })}</span>
														<Button
															taille="compacte"
															variante="discret"
															aria-label={t('ia.apercu.retirer_transition', { de: nomEtape(x.from), vers: nomEtape(x.to) })}
															disabled={desactive}
															onClick={() => {
																const retrait = retirerTransition(p, rang)
																onChange(retrait.proposal, t('ia.annonce.retrait.transition', { exigences: String(retrait.emportes.required_fields) }))
															}}
														>
															<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
														</Button>
													</div>
													<div className="flex flex-wrap items-center gap-2">
														<input
															aria-label={t('ia.apercu.libelle.transition', { de: nomEtape(x.from), vers: nomEtape(x.to) })}
															value={x.label}
															// Pour une modification, un libellé vide est l'absence de libellé propre (§13.1) : l'indication dit
															// ce que la transition affichera.
															placeholder={vivante === null ? undefined : t('ia.apercu.libelle.arrivee')}
															disabled={desactive}
															onChange={(e) => onChange(modifierTransition(p, rang, { label: e.target.value }))}
															className={`${CHAMP} min-w-0 flex-1 basis-[12rem]`}
														/>
														<label className="inline-flex min-h-[var(--size-target)] items-center gap-2 text-sm">
															<input
																type="checkbox"
																className="size-6 accent-[var(--color-brand)]"
																aria-label={t('ia.apercu.motif.de', { de: nomEtape(x.from), vers: nomEtape(x.to) })}
																checked={x.require_comment}
																disabled={desactive}
																onChange={(e) => onChange(modifierTransition(p, rang, { require_comment: e.target.checked }))}
															/>
															<span aria-hidden="true">{t('ia.apercu.motif')}</span>
														</label>
													</div>
												</li>
											))}
										</ul>
									)}
								</li>
							)
						})}
					</ul>
				)}
				{ajoutOuvert ? (
					<FormulaireTransition
						steps={p.steps.map((e) => ({ key: e.node, name: nomEtape(e.node) }))}
						onAjouter={(transition) => {
							onChange(ajouterTransition(p, transition))
							fermerAjout()
						}}
						onAnnuler={fermerAjout}
					/>
				) : (
					<div>
						<Button ref={boutonAjout} variante="secondaire" taille="compacte" disabled={desactive} onClick={() => setAjoutOuvert(true)}>
							<Plus aria-hidden="true" size={16} strokeWidth={2} />
							{t('ia.apercu.ajouter_transition')}
						</Button>
					</div>
				)}
			</section>

			<section className="flex flex-col gap-2" aria-labelledby={`${prefixe}-champs`}>
				<h3 id={`${prefixe}-champs`}>{t('ia.apercu.champs')}</h3>
				{p.fields.length === 0 ? (
					<p className="text-sm text-text-2">{t('ia.apercu.champs.vide')}</p>
				) : (
					<ul className={LISTE}>
						{p.fields.map((champ, rang) => {
							const nom = champ.label || champ.key
							const aChoix = champ.type === 'select' || champ.type === 'multiselect'
							// Un champ CONSERVÉ garde son type (`type_not_editable`) : un texte, tant qu'il est celui du champ
							// vivant — sinon la liste, seul moyen de le rétablir (§5.53).
							const typeFixe = vivante?.fields.find((v) => v.key === champ.key)?.type === champ.type
							return (
								<li key={`${champ.key}#${rang}`} className="flex flex-col gap-2 px-3 py-2" data-testid="ia-champ">
									<div className="flex items-center gap-2">
										<input
											aria-label={t('ia.apercu.libelle.de', { objet: champ.key })}
											value={champ.label}
											disabled={desactive}
											onChange={(e) => onChange(modifierChamp(p, rang, { label: e.target.value }))}
											className={`${CHAMP} min-w-0 flex-1`}
										/>
										<Button
											taille="compacte"
											variante="discret"
											aria-label={t('ia.apercu.retirer_champ', { champ: nom })}
											disabled={desactive}
											onClick={() => {
												const { proposal: proposition, emportes } = retirerChamp(p, rang)
												onChange(
													proposition,
													t('ia.annonce.retrait.champ', { champ: nom, regles: String(emportes.rules), exigences: String(emportes.required_fields) }),
												)
											}}
										>
											<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
										</Button>
									</div>
									<div className="flex flex-wrap items-center gap-2">
										<code className={CLE}>{champ.key}</code>
										{typeFixe ? (
											<span className="text-sm text-text-2" data-testid="ia-type-fixe">
												{t('ia.apercu.type.fixe', { type: libelleDe(LIBELLES_TYPE, champ.type) })}
											</span>
										) : (
											<select
												aria-label={t('ia.apercu.type', { champ: nom })}
												value={champ.type}
												disabled={desactive}
												onChange={(e) => onChange(modifierChamp(p, rang, { type: e.target.value }))}
												className={CHAMP}
											>
												{TYPES.includes(champ.type) ? null : <option value={champ.type}>{champ.type}</option>}
												{TYPES.map((type) => (
													<option key={type} value={type}>
														{libelleDe(LIBELLES_TYPE, type)}
													</option>
												))}
											</select>
										)}
									</div>
									{aChoix ? (
										<fieldset className="flex flex-col gap-2">
											<legend className="text-sm text-text-2">{t('ia.apercu.choix', { champ: nom })}</legend>
											{(champ.options ?? []).map((choix, i) => (
												<div key={i} className="flex flex-wrap items-center gap-2">
													<input
														aria-label={t('ia.apercu.choix.libelle', { rang: String(i + 1), champ: nom })}
														value={choix}
														disabled={desactive}
														onChange={(e) =>
															onChange(modifierChamp(p, rang, { options: (champ.options ?? []).map((c, j) => (j === i ? e.target.value : c)) }))
														}
														className={`${CHAMP} min-w-0 flex-1 basis-[12rem]`}
													/>
													<Button
														taille="compacte"
														variante="discret"
														aria-label={t('ia.apercu.choix.retirer', { rang: String(i + 1), champ: nom })}
														disabled={desactive}
														onClick={() => onChange(modifierChamp(p, rang, { options: (champ.options ?? []).filter((_, j) => j !== i) }))}
													>
														<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
													</Button>
												</div>
											))}
											<div>
												<Button
													taille="compacte"
													variante="discret"
													disabled={desactive}
													onClick={() => onChange(modifierChamp(p, rang, { options: [...(champ.options ?? []), ''] }))}
												>
													<Plus aria-hidden="true" size={16} strokeWidth={2} />
													{t('ia.apercu.choix.ajouter')}
												</Button>
											</div>
										</fieldset>
									) : null}
									<div className="flex flex-wrap items-center gap-2">
										{champ.type === 'money' ? (
											<input
												aria-label={t('ia.apercu.devise', { champ: nom })}
												value={champ.currency ?? ''}
												maxLength={3}
												disabled={desactive}
												onChange={(e) => onChange(modifierChamp(p, rang, { currency: e.target.value === '' ? null : e.target.value.toUpperCase() }))}
												className={`${CHAMP} w-[6rem] uppercase`}
											/>
										) : null}
										<input
											aria-label={t('ia.apercu.aide', { champ: nom })}
											placeholder={t('ia.apercu.aide', { champ: nom })}
											value={champ.help_text ?? ''}
											disabled={desactive}
											onChange={(e) => onChange(modifierChamp(p, rang, { help_text: e.target.value === '' ? null : e.target.value }))}
											className={`${CHAMP} min-w-0 flex-1 basis-[12rem]`}
										/>
									</div>
								</li>
							)
						})}
					</ul>
				)}
			</section>

			<section className="flex flex-col gap-2" aria-labelledby={`${prefixe}-regles`}>
				<h3 id={`${prefixe}-regles`}>{t('ia.apercu.regles')}</h3>
				{p.rules.length === 0 ? (
					<p className="text-sm text-text-2">{t('ia.apercu.regles.vide')}</p>
				) : (
					<ul className={LISTE}>
						{p.rules.map((regle, rang) => {
							const noms = { champ: nomChamp(regle.field), etape: nomEtape(regle.step) }
							return (
								<li key={`${regle.field}@${regle.step}#${rang}`} className={LIGNE} data-testid="ia-regle">
									<span className="min-w-0 flex-1 basis-[12rem]">{t('ia.apercu.regle', noms)}</span>
									<select
										aria-label={t('ia.apercu.regle.visibilite', noms)}
										value={regle.visibility}
										disabled={desactive}
										onChange={(e) => onChange(modifierRegle(p, rang, e.target.value))}
										className={CHAMP}
									>
										{VISIBILITES.includes(regle.visibility) ? null : (
											<option value={regle.visibility}>{regle.visibility}</option>
										)}
										{VISIBILITES.map((visibilite) => (
											<option key={visibilite} value={visibilite}>
												{libelleDe(LIBELLES_VISIBILITE, visibilite)}
											</option>
										))}
									</select>
									<Button
										taille="compacte"
										variante="discret"
										aria-label={t('ia.apercu.retirer_regle', noms)}
										disabled={desactive}
										onClick={() => onChange(retirerRegle(p, rang), t('ia.annonce.retrait.regle'))}
									>
										<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
									</Button>
								</li>
							)
						})}
					</ul>
				)}
			</section>

			<section className="flex flex-col gap-2" aria-labelledby={`${prefixe}-exigences`}>
				<h3 id={`${prefixe}-exigences`}>{t('ia.apercu.exigences')}</h3>
				{p.required_fields.length === 0 ? (
					<p className="text-sm text-text-2">{t('ia.apercu.exigences.vide')}</p>
				) : (
					<ul className={LISTE}>
						{p.required_fields.map((exigence, rang) => {
							const noms = { de: nomEtape(exigence.from), vers: nomEtape(exigence.to), champ: nomChamp(exigence.field) }
							return (
								<li key={`${exigence.from}>${exigence.to}@${exigence.field}#${rang}`} className={LIGNE} data-testid="ia-exigence">
									<span className="min-w-0 flex-1 basis-[12rem]">{t('ia.apercu.exigence', noms)}</span>
									<Button
										taille="compacte"
										variante="discret"
										aria-label={t('ia.apercu.retirer_exigence', noms)}
										disabled={desactive}
										onClick={() => onChange(retirerExigence(p, rang), t('ia.annonce.retrait.exigence'))}
									>
										<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
									</Button>
								</li>
							)
						})}
					</ul>
				)}
			</section>

			{/* Rendue seulement si la proposition PORTE la liste : absente — une révision antérieure —, elle ne change rien aux
			    exigences vivantes, et une section vide affirmerait qu'il n'y en a aucune (§5.52 ter). */}
			{p.required_common_fields === undefined ? null : (
				<section className="flex flex-col gap-2" aria-labelledby={`${prefixe}-exigences-communes`} data-testid="ia-exigences-communes">
					<h3 id={`${prefixe}-exigences-communes`}>{t('ia.apercu.exigences_communes')}</h3>
					<p className="text-sm text-text-2">{t('ia.apercu.exigences_communes.aide')}</p>
					{champsCommuns?.statut === 'erreur' ? (
						<p className="text-sm text-text-2">{t('ia.apercu.exigences_communes.lecture')}</p>
					) : null}
					{p.required_common_fields.length === 0 ? (
						<p className="text-sm text-text-2">{t('ia.apercu.exigences_communes.vide')}</p>
					) : (
						<ul className={LISTE}>
							{p.required_common_fields.map((exigence, rang) => {
								const champ = champCommun(exigence.field)
								const noms = { de: nomEtape(exigence.from), vers: nomEtape(exigence.to), champ: champ?.libelle || exigence.field }
								return (
									<li
										key={`${exigence.from}>${exigence.to}@${exigence.field}#${rang}`}
										className={LIGNE}
										data-testid="ia-exigence-commune"
									>
										<span className="min-w-0 flex-1 basis-[12rem]">{t('ia.apercu.exigence_commune', noms)}</span>
										<span className="flex flex-wrap items-center gap-2">
											<code className={CLE}>{exigence.field}</code>
											{champ?.archive ? <span className={PILULE}>{t('ia.apercu.exigences_communes.archive')}</span> : null}
											<Button
												taille="compacte"
												variante="discret"
												aria-label={t('ia.apercu.retirer_exigence_commune', noms)}
												disabled={desactive}
												onClick={() => onChange(retirerExigenceCommune(p, rang), t('ia.annonce.retrait.exigence'))}
											>
												<Trash2 aria-hidden="true" size={16} strokeWidth={2} />
											</Button>
										</span>
									</li>
								)
							})}
						</ul>
					)}
				</section>
			)}
		</div>
	)
}

type ProprietesFormulaireTransition = {
	readonly steps: readonly { readonly key: string; readonly name: string }[]
	readonly onAjouter: (transition: { from: string; to: string; label: string; require_comment: boolean }) => void
	readonly onAnnuler: () => void
}

/**
 * Le formulaire replié d'ajout d'une transition (§5.52) : deux `select` ouverts sur une option vide, un libellé,
 * la case du motif. « Ajouter » attend les deux étapes — des champs requis, non un droit (§5.50) ; le libellé
 * vide reste permis, et la base le dira.
 */
function FormulaireTransition({ steps: etapes, onAjouter, onAnnuler }: ProprietesFormulaireTransition) {
	const prefixe = useId()
	const premier = useRef<HTMLSelectElement | null>(null)
	// Le focus entre dans le premier champ à l'ouverture (§5.13).
	useEffect(() => {
		premier.current?.focus()
	}, [])
	const [de, setDe] = useState('')
	const [vers, setVers] = useState('')
	const [libelle, setLibelle] = useState('')
	const [motif, setMotif] = useState(false)
	return (
		<form
			aria-label={t('ia.apercu.ajouter_transition')}
			className="flex flex-col gap-3 rounded-lg border border-border bg-surface p-4"
			onSubmit={(e) => {
				e.preventDefault()
				if (de === '' || vers === '') return
				onAjouter({ from: de, to: vers, label: libelle, require_comment: motif })
			}}
			onKeyDown={(e) => {
				if (e.key === 'Escape') onAnnuler()
			}}
		>
			<div className="flex flex-wrap gap-3">
				{(
					[
						['depart', de, setDe, 'ia.apercu.transition.depart'],
						['arrivee', vers, setVers, 'ia.apercu.transition.arrivee'],
					] as const
				).map(([cle, valeur, poser, libelleCle], i) => (
					<div key={cle} className="flex min-w-0 flex-1 basis-[12rem] flex-col gap-1">
						<label htmlFor={`${prefixe}-${cle}`} className="text-sm text-text-2">
							{t(libelleCle)}
						</label>
						<select
							id={`${prefixe}-${cle}`}
							ref={i === 0 ? premier : undefined}
							value={valeur}
							onChange={(e) => poser(e.target.value)}
							className={CHAMP}
						>
							<option value="">{t('ia.apercu.transition.choisir')}</option>
							{etapes.map((etape) => (
								<option key={etape.key} value={etape.key}>
									{etape.name}
								</option>
							))}
						</select>
					</div>
				))}
			</div>
			<div className="flex flex-col gap-1">
				<label htmlFor={`${prefixe}-libelle`} className="text-sm text-text-2">
					{t('ia.apercu.libelle')}
				</label>
				<input id={`${prefixe}-libelle`} value={libelle} onChange={(e) => setLibelle(e.target.value)} className={CHAMP} />
			</div>
			<label className="inline-flex min-h-[var(--size-target)] items-center gap-2 text-sm">
				<input type="checkbox" className="size-6 accent-[var(--color-brand)]" checked={motif} onChange={(e) => setMotif(e.target.checked)} />
				{t('ia.apercu.motif')}
			</label>
			<div className="flex flex-wrap gap-2">
				<Button type="submit" variante="primaire" disabled={de === '' || vers === ''}>
					{t('ia.apercu.transition.ajouter')}
				</Button>
				<Button variante="discret" onClick={onAnnuler}>
					{t('admin.action.cancel')}
				</Button>
			</div>
		</form>
	)
}
