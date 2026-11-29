// @spec CRM-130 (docs/BACKLOG.md) — tranche T3 : le formulaire « par règle » d'un couloir — créer et modifier — avec l'aperçu de la règle
// @spec docs/SPEC-couloirs.md §3 (la règle : les clés fermées du moteur de filtres), §5.4 (`lane_create`, `lane_update`,
//       `lane_rule_preview`), §7.2 et §7.6 (le formulaire : champs, règle envoyée, règle vide refusée, aperçu, couloir importé,
//       pendant l'envoi, refus, succès), §8 (qui écrit : la base tranche)
// @spec docs/DESIGN_SYSTEM.md §5.50 (le formulaire dans le flux, jamais une modale), §5.92 (le panneau des champs de l'affaire),
//       §5.119 (le formulaire d'un couloir), §8 (labels, focus, cibles ≥ 40 px)
// @spec CLAUDE.md §10 (le droit d'écrire est celui de la base ; l'écran éteint, la base refuse), §22 (accessibilité), §23 (textes)
//
// Les contrôles sont ceux de la barre de filtres de la vue liste — mêmes libellés, mêmes `label`, mêmes tailles — et le panneau des
// champs de l'affaire est réemployé tel quel : aucune seconde implémentation des filtres. La règle envoyée n'a que les clés posées.

import { SlidersHorizontal, TriangleAlert } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { Button } from '../components/ui/Button'
import { useRefus } from '../components/ui/RefusCommandes'
import { t, type CleTraduction } from '../i18n'
import type { EtatAsync } from '../lib/async'
import type { EtapeBoard } from '../lib/board'
import { lireChampsCommunsEspace, type ChampCommun } from '../lib/champs-communs'
import type { CouloirBoard, PorteeCouloir } from '../lib/couloirs'
import {
	NOM_COULOIR_MAX,
	RECHERCHE_MAX,
	SAISIE_VIDE,
	apercuRegle,
	creerCouloir,
	lireInactivite,
	lireRegleEnregistree,
	modifierCouloir,
	communsModifies,
	regleDepuisSaisie,
	regleEstVide,
	regleModifiee,
	reglesEgales,
	saisieDepuisRegle,
	type PorteeNouveauCouloir,
	type RefusCouloir,
	type RegleCouloir,
	type SaisieRegle,
} from '../lib/couloirs-ecriture'
import { lireEtiquettes, type Etiquette } from '../lib/etiquettes'
import { champsFiltrables } from '../lib/filtres-communs'
import { lireFuseauEspace } from '../lib/fuseau-espace'
import type { ClientCrm } from '../lib/supabase'
import { PanneauFiltresCommuns } from './PanneauFiltresCommuns'

export type ModeFormulaireCouloir =
	| { readonly genre: 'creer' }
	| { readonly genre: 'modifier'; readonly couloir: CouloirBoard }

export type IssueFormulaire = { readonly genre: 'cree' | 'enregistre'; readonly nom: string }

type Proprietes = {
	readonly mode: ModeFormulaireCouloir
	readonly client: ClientCrm
	readonly idChannel: string
	readonly idTrack: string
	readonly idWorkspace: string
	readonly etapes: readonly EtapeBoard[]
	/** Une aide d'interface (`estAdministrateur`) : la base applique le §8, jamais ce booléen. */
	readonly estAdmin: boolean
	readonly onTermine: (issue: IssueFormulaire) => void
	readonly onAnnuler: () => void
	/** Un refus qui demande de relire les couloirs (le couloir a disparu, le board a changé). */
	readonly onRelire: () => void
}

const CLES_PORTEE: Readonly<Record<PorteeCouloir, CleTraduction>> = {
	channel: 'lanes.form.portee.channel',
	track: 'lanes.form.portee.track',
	workspace: 'lanes.form.portee.workspace',
}

const CLASSES_CHAMP = 'min-h-[var(--size-target)] px-3 rounded-sm border border-border bg-surface text-base'

type Apercu = { readonly statut: 'aucun' } | { readonly statut: 'calcul' } | { readonly statut: 'ok'; readonly nombre: number } | { readonly statut: 'echec' }

export function FormulaireCouloir({ mode, client, idChannel, idTrack, idWorkspace, etapes, estAdmin, onTermine, onAnnuler, onRelire }: Proprietes) {
	const droit = useRefus()
	const enModification = mode.genre === 'modifier'
	const couloir = mode.genre === 'modifier' ? mode.couloir : null
	const manuel = couloir?.nature === 'manual'
	const idNom = useId()
	const idEtape = useId()
	const idEtiquette = useId()
	const idRecherche = useId()
	const idInactif = useId()
	const idPanneauCommuns = useId()
	const idRefus = useId()
	const idPorteeAide = useId()
	const champNom = useRef<HTMLInputElement | null>(null)
	const boutonCommuns = useRef<HTMLButtonElement | null>(null)

	const [nom, setNom] = useState(couloir?.nom ?? '')
	const [portee, setPortee] = useState<PorteeNouveauCouloir>('channel')
	const [saisie, setSaisie] = useState<SaisieRegle>(SAISIE_VIDE)
	/** La saisie dont l'aperçu est calculé : la recherche et « sans activité » n'y entrent qu'à `Entrée` ou en quittant le champ (§7.6). */
	const [saisieApercu, setSaisieApercu] = useState<SaisieRegle>(SAISIE_VIDE)
	const [regleInitiale, setRegleInitiale] = useState<RegleCouloir | null>(null)
	/** La lecture de la règle enregistrée : seule la modification d'un couloir de règle en a une. */
	const [lectureRegle, setLectureRegle] = useState<'chargement' | 'pret' | 'erreur'>(enModification && !manuel ? 'chargement' : 'pret')
	const [etiquettes, setEtiquettes] = useState<readonly Etiquette[]>([])
	const [champs, setChamps] = useState<readonly ChampCommun[]>([])
	const [fuseau, setFuseau] = useState<EtatAsync<string>>({ statut: 'chargement' })
	const [panneauOuvert, setPanneauOuvert] = useState(false)
	const [inactifTouche, setInactifTouche] = useState(false)
	const [apercu, setApercu] = useState<Apercu>({ statut: 'aucun' })
	const [enCours, setEnCours] = useState(false)
	const [refus, setRefus] = useState<RefusCouloir | null>(null)
	/** Les lectures qui garnissent le formulaire (étiquettes, champs de l'affaire) ont-elles échoué ? Dit, avec « Réessayer » : jamais un critère qui disparaît sans un mot. */
	const [lecturesEnEchec, setLecturesEnEchec] = useState(false)
	const [tentative, setTentative] = useState(0)
	const [tentativeRegle, setTentativeRegle] = useState(0)

	useEffect(() => {
		champNom.current?.focus()
	}, [])

	// Les trois lectures du formulaire, sous la RLS de la personne ; une lecture en panne n'empêche pas les autres critères.
	useEffect(() => {
		let actif = true
		setLecturesEnEchec(false)
		void lireEtiquettes(client, { idWorkspace }).then((lu) => {
			if (!actif) return
			if (lu.statut === 'pret') setEtiquettes(lu.donnees)
			else setLecturesEnEchec(true)
		})
		void lireChampsCommunsEspace(client, idWorkspace).then((lu) => {
			if (!actif) return
			if (lu.statut === 'pret') setChamps(champsFiltrables(lu.donnees))
			else setLecturesEnEchec(true)
		})
		void lireFuseauEspace(client, idWorkspace).then((lu) => {
			if (actif) setFuseau(lu)
		})
		return () => {
			actif = false
		}
	}, [client, idWorkspace, tentative])

	// Modifier un couloir de règle : la règle enregistrée pré-remplit le formulaire (un couloir manuel n'édite que son nom).
	const idCouloir = couloir?.id
	useEffect(() => {
		if (idCouloir === undefined || manuel) return
		let actif = true
		setLectureRegle('chargement')
		void lireRegleEnregistree(client, idCouloir).then((issue) => {
			if (!actif) return
			if (issue.statut === 'ok') {
				const initiale = saisieDepuisRegle(issue.valeur)
				setRegleInitiale(issue.valeur)
				setSaisie(initiale)
				setSaisieApercu(initiale)
				setLectureRegle('pret')
			} else {
				setLectureRegle('erreur')
			}
		})
		return () => {
			actif = false
		}
	}, [client, idCouloir, manuel, tentativeRegle])

	const fuseauConnu = fuseau.statut === 'pret' ? fuseau.donnees : null
	const inactivite = lireInactivite(saisie.inactif)
	// Créer compose la règle depuis le formulaire ; MODIFIER part de la règle ENREGISTRÉE et ne réécrit que ce que la personne a changé (revue de 7a, F2).
	const composer = (entree: SaisieRegle): RegleCouloir =>
		regleInitiale === null ? regleDepuisSaisie(entree, champs, fuseauConnu) : regleModifiee(regleInitiale, entree, champs, fuseauConnu)
	const regle = composer(saisie)
	const regleApercu = composer(saisieApercu)
	const vide = !manuel && regleEstVide(regle)
	// Des champs de l'affaire que la personne vient d'écrire demandent le fuseau de l'espace : sans lui, la règle ne s'enverrait pas (§7.6). Une règle enregistrée
	// dont les filtres de champ ne changent pas n'en a pas besoin : elle garde ce que la base garde.
	const fuseauManquant =
		!manuel &&
		regle.common_fields !== undefined &&
		regle.time_zone === undefined &&
		fuseauConnu === null &&
		(regleInitiale === null || communsModifies(regleInitiale, saisie))

	// L'aperçu : relu à chaque changement d'un critère ; une réponse périmée est ignorée (seule la dernière demande s'affiche).
	const demande = useRef(0)
	const cleApercu = JSON.stringify(regleApercu)
	const regleApercuCourante = useRef(regleApercu)
	regleApercuCourante.current = regleApercu
	const peutApercevoir = !manuel && !regleEstVide(regleApercu) && lectureRegle === 'pret' && !(regleApercu.common_fields !== undefined && regleApercu.time_zone === undefined && fuseauConnu === null && (regleInitiale === null || communsModifies(regleInitiale, saisieApercu)))
	useEffect(() => {
		if (!peutApercevoir) {
			demande.current++
			setApercu({ statut: 'aucun' })
			return
		}
		const rang = ++demande.current
		setApercu({ statut: 'calcul' })
		void apercuRegle(client, idChannel, regleApercuCourante.current).then((issue) => {
			if (rang !== demande.current) return
			setApercu(issue.statut === 'ok' ? { statut: 'ok', nombre: issue.valeur } : { statut: 'echec' })
		})
	}, [client, idChannel, cleApercu, peutApercevoir])

	const nomNet = nom.trim()
	const nomChange = couloir === null || nomNet !== couloir.nom
	const regleChange = !manuel && regleInitiale !== null && !reglesEgales(regle, regleInitiale)
	const aChange = enModification ? nomChange || regleChange : true
	const bloque =
		droit.disabled === true ||
		enCours ||
		nomNet === '' ||
		nomNet.length > NOM_COULOIR_MAX ||
		vide ||
		inactivite.statut === 'illisible' ||
		fuseauManquant ||
		lectureRegle !== 'pret' ||
		!aChange

	const adopterSaisie = (changement: Partial<SaisieRegle>, apercuAussi: boolean) => {
		const suivante = { ...saisie, ...changement }
		setSaisie(suivante)
		if (apercuAussi) setSaisieApercu(suivante)
	}
	// La recherche et « sans activité » se valident par `Entrée` ou en quittant le champ : aucune temporisation à régler.
	const validerApercu = () => setSaisieApercu(saisie)

	const fermer = () => {
		// Une écriture en vol n'est pas annulée : ni « Annuler » ni `Échap` n'agissent pendant l'envoi (§5.50).
		if (enCours) return
		onAnnuler()
	}

	const envoyer = async () => {
		if (bloque) return
		setRefus(null)
		setEnCours(true)
		const issue =
			couloir === null
				? await creerCouloir(client, {
						portee,
						cible: portee === 'channel' ? idChannel : portee === 'track' ? idTrack : idWorkspace,
						nature: 'rule',
						nom: nomNet,
						regle,
					})
				: await modifierCouloir(client, couloir.id, {
						...(nomChange ? { nom: nomNet } : {}),
						...(regleChange ? { regle } : {}),
					})
		if (issue.statut === 'ok') {
			onTermine({ genre: couloir === null ? 'cree' : 'enregistre', nom: nomNet })
			return
		}
		// Le refus s'écrit sous le formulaire, la saisie est conservée, et le focus revient au nom.
		setEnCours(false)
		setRefus(issue.refus)
		if (issue.refus.relire) onRelire()
		champNom.current?.focus()
	}

	const porteeDite = couloir === null ? null : t(CLES_PORTEE[couloir.portee])
	const nombreChannels = couloir?.nombreChannels ?? 1
	const generale = couloir === null ? portee !== 'channel' : couloir.portee !== 'channel'

	return (
		<form
			data-testid="formulaire-couloir"
			aria-label={t(enModification ? 'lanes.form.titre.modifier' : 'lanes.form.titre.creer', { nom: couloir?.nom ?? '' })}
			className="flex flex-col gap-3 bg-surface border border-border rounded-lg p-4"
			noValidate
			onSubmit={(evenement) => {
				evenement.preventDefault()
				void envoyer()
			}}
			onKeyDown={(evenement) => {
				if (evenement.key !== 'Escape') return
				// Le formulaire consomme sa touche : une surface voisine qui écoute `Échap` ne doit pas se refermer avec lui.
				evenement.preventDefault()
				evenement.stopPropagation()
				fermer()
			}}
		>
			<h3 className="font-medium">{t(enModification ? 'lanes.form.titre.modifier' : 'lanes.form.titre.creer', { nom: couloir?.nom ?? '' })}</h3>

			{couloir !== null && couloir.importe && nombreChannels > 1 ? (
				<p data-testid="couloir-partage" className="text-sm text-text-2">
					{t('lanes.form.partage', { n: String(nombreChannels) })}
				</p>
			) : null}

			<div className="flex flex-col gap-1 max-w-[72ch]">
				<label htmlFor={idNom} className="text-sm text-text-2">
					{t('lanes.form.nom')}
				</label>
				<input
					id={idNom}
					ref={champNom}
					data-testid="champ-nom-couloir"
					type="text"
					autoComplete="off"
					maxLength={NOM_COULOIR_MAX}
					value={nom}
					onChange={(evenement) => setNom(evenement.target.value)}
					{...(refus === null ? {} : { 'aria-describedby': idRefus })}
					className={CLASSES_CHAMP}
				/>
			</div>

			{couloir === null ? (
				<fieldset className="flex flex-col gap-1 max-w-[72ch]" aria-describedby={estAdmin ? undefined : idPorteeAide}>
					<legend className="text-sm text-text-2">{t('lanes.form.portee')}</legend>
					<div className="flex flex-wrap gap-4">
						{(['channel', 'track', 'workspace'] as const).map((valeur) => {
							const interdit = valeur !== 'channel' && !estAdmin
							return (
								<label key={valeur} className={['inline-flex items-center gap-2 min-h-[var(--size-target)]', interdit ? 'opacity-60' : ''].join(' ')}>
									<input
										type="radio"
										name="portee-couloir"
										data-testid={`portee-${valeur}`}
										value={valeur}
										checked={portee === valeur}
										disabled={interdit}
										onChange={() => setPortee(valeur)}
									/>
									<span>{t(CLES_PORTEE[valeur])}</span>
								</label>
							)
						})}
					</div>
					{estAdmin ? null : (
						<p id={idPorteeAide} className="text-sm text-text-3">
							{t('lanes.form.portee.admin')}
						</p>
					)}
				</fieldset>
			) : (
				<p data-testid="portee-dite" className="text-sm text-text-2">
					{t('lanes.form.portee.dite', { portee: porteeDite ?? '' })}
				</p>
			)}

			{manuel ? null : lectureRegle === 'chargement' ? (
				<p role="status" className="text-sm text-text-2">
					{t('lanes.form.chargement')}
				</p>
			) : lectureRegle === 'erreur' ? (
				<div role="alert" data-testid="couloir-regle-illisible" className="flex flex-wrap items-center gap-2 rounded-sm bg-danger-soft text-danger-on-soft p-3 text-sm max-w-[72ch]">
					<TriangleAlert aria-hidden="true" size={16} strokeWidth={2} className="shrink-0" />
					<span>{t('lanes.form.chargement.echec')}</span>
					<Button variante="discret" taille="compacte" data-testid="couloir-regle-reessayer" onClick={() => setTentativeRegle((n) => n + 1)}>
						{t('lanes.error.retry')}
					</Button>
				</div>
			) : (
				<>
					{lecturesEnEchec ? (
						<div role="alert" data-testid="couloir-lectures-echec" className="flex flex-wrap items-center gap-2 rounded-sm bg-danger-soft text-danger-on-soft p-3 text-sm max-w-[72ch]">
							<TriangleAlert aria-hidden="true" size={16} strokeWidth={2} className="shrink-0" />
							<span>{t('lanes.form.lectures.echec')}</span>
							<Button variante="discret" taille="compacte" data-testid="couloir-lectures-reessayer" onClick={() => setTentative((n) => n + 1)}>
								{t('lanes.error.retry')}
							</Button>
						</div>
					) : null}
					<div className="flex flex-wrap items-end gap-3 min-w-0">
						<div className="flex flex-col gap-1">
							<label htmlFor={idEtape} className="text-sm text-text-2">
								{t('liste.filtre.etape')}
							</label>
							<select
								id={idEtape}
								data-testid="couloir-filtre-etape"
								value={saisie.etape}
								onChange={(evenement) => adopterSaisie({ etape: evenement.target.value }, true)}
								className={CLASSES_CHAMP}
							>
								<option value="">{t('liste.filtre.etape.toutes')}</option>
								{etapes.map((etape) => (
									<option key={etape.id} value={etape.id}>
										{etape.libelle}
									</option>
								))}
							</select>
						</div>

						{etiquettes.length === 0 && saisie.etiquette === '' ? null : (
							<div className="flex flex-col gap-1">
								<label htmlFor={idEtiquette} className="text-sm text-text-2">
									{t('liste.filtre.etiquette')}
								</label>
								<select
									id={idEtiquette}
									data-testid="couloir-filtre-etiquette"
									value={saisie.etiquette}
									onChange={(evenement) => adopterSaisie({ etiquette: evenement.target.value }, true)}
									className={CLASSES_CHAMP}
								>
									<option value="">{t('liste.filtre.etiquette.toutes')}</option>
									{etiquettes.map((e) => (
										<option key={e.id} value={e.id}>
											{e.nom}
										</option>
									))}
								</select>
							</div>
						)}

						{champs.length === 0 && Object.keys(saisie.communs).length === 0 ? null : (
							<Button
								ref={boutonCommuns}
								data-testid="couloir-ouvrir-filtres-communs"
								aria-expanded={panneauOuvert}
								aria-controls={idPanneauCommuns}
								onClick={() => setPanneauOuvert(!panneauOuvert)}
							>
								<SlidersHorizontal aria-hidden="true" size={16} strokeWidth={2} />
								{Object.keys(saisie.communs).length === 0
									? t('liste.communs.bouton')
									: t('liste.communs.bouton.actifs', { nombre: String(Object.keys(saisie.communs).length) })}
							</Button>
						)}

						<div className="flex flex-col gap-1 min-w-0">
							<label htmlFor={idRecherche} className="text-sm text-text-2">
								{t('liste.filtre.recherche')}
							</label>
							<input
								id={idRecherche}
								data-testid="couloir-filtre-recherche"
								type="search"
								maxLength={RECHERCHE_MAX}
								value={saisie.recherche}
								onChange={(evenement) => adopterSaisie({ recherche: evenement.target.value }, false)}
								onBlur={validerApercu}
								onKeyDown={(evenement) => {
									if (evenement.key !== 'Enter') return
									evenement.preventDefault()
									validerApercu()
								}}
								className={CLASSES_CHAMP}
							/>
						</div>

						<div className="flex flex-col gap-1">
							<label htmlFor={idInactif} className="text-sm text-text-2">
								{t('lanes.form.inactif')}
							</label>
							<input
								id={idInactif}
								data-testid="couloir-filtre-inactif"
								type="text"
								inputMode="numeric"
								autoComplete="off"
								value={saisie.inactif}
								aria-invalid={inactifTouche && inactivite.statut === 'illisible' ? 'true' : undefined}
								onChange={(evenement) => adopterSaisie({ inactif: evenement.target.value }, false)}
								onBlur={() => {
									setInactifTouche(true)
									validerApercu()
								}}
								onKeyDown={(evenement) => {
									if (evenement.key !== 'Enter') return
									evenement.preventDefault()
									setInactifTouche(true)
									validerApercu()
								}}
								className={[CLASSES_CHAMP, 'w-[16ch]'].join(' ')}
							/>
						</div>
					</div>

					{inactifTouche && inactivite.statut === 'illisible' ? (
						<p role="alert" data-testid="couloir-inactif-erreur" className="text-sm text-danger">
							{t('lanes.form.inactif.erreur')}
						</p>
					) : (
						<p className="text-sm text-text-3">{t('lanes.form.inactif.aide')}</p>
					)}

					{panneauOuvert ? (
						<PanneauFiltresCommuns
							id={idPanneauCommuns}
							champs={champs}
							bruts={saisie.communs}
							// Les filtres sur un champ que le panneau ne propose plus (archivé) restent dans la saisie : appliquer le panneau ne les supprime pas.
							onAppliquer={(communs) =>
								adopterSaisie(
									{ communs: { ...Object.fromEntries(Object.entries(saisie.communs).filter(([cle]) => !champs.some((champ) => champ.key === cle))), ...communs } },
									true,
								)
							}
							onFermer={() => {
								setPanneauOuvert(false)
								boutonCommuns.current?.focus()
							}}
						/>
					) : null}

					{generale ? <p className="text-sm text-text-3">{t('lanes.form.etape.workflow')}</p> : null}

					{fuseauManquant ? (
						<p role="alert" data-testid="couloir-fuseau-echec" className="text-sm text-danger">
							{t('lanes.form.fuseau.echec')}
						</p>
					) : null}

					{vide ? (
						<p data-testid="couloir-regle-vide" className="text-sm text-text-2">
							{t('lanes.form.regleVide')}
						</p>
					) : null}

					<div role="status" data-testid="couloir-apercu" className="text-sm text-text-2 min-h-[1.5rem]">
						{apercu.statut === 'calcul'
							? t('lanes.form.apercu.calcul')
							: apercu.statut === 'echec'
								? t('lanes.form.apercu.echec')
								: apercu.statut === 'ok'
									? t(apercu.nombre === 1 ? 'lanes.form.apercu.one' : 'lanes.form.apercu.other', { n: String(apercu.nombre) })
									: ''}
						{apercu.statut === 'ok' && generale ? ` ${t('lanes.form.apercu.general')}` : ''}
					</div>
				</>
			)}

			{refus === null ? null : (
				<div
					id={idRefus}
					role="alert"
					data-testid="refus-couloir"
					data-refus={refus.cle}
					className="flex items-start gap-2 rounded-sm bg-danger-soft text-danger-on-soft p-3 text-sm max-w-[72ch]"
				>
					<TriangleAlert aria-hidden="true" size={16} strokeWidth={2} className="shrink-0 mt-1" />
					<p>{t(refus.cle, refus.valeurs)}</p>
				</div>
			)}

			<div className="flex flex-wrap items-center gap-2">
				<Button {...droit} variante="primaire" type="submit" disabled={droit.disabled === true || bloque} data-testid="enregistrer-couloir">
					{enModification
						? t(enCours ? 'lanes.form.enregistrer.encours' : 'lanes.form.enregistrer')
						: t(enCours ? 'lanes.form.creer.encours' : 'lanes.form.creer')}
				</Button>
				<Button variante="secondaire" disabled={enCours} data-testid="annuler-couloir" onClick={fermer}>
					{t('admin.action.cancel')}
				</Button>
			</div>
		</form>
	)
}
