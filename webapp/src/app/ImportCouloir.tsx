// @spec CRM-130 (docs/BACKLOG.md) — tranche T3 : l'import d'un couloir de track ou d'espace dans un channel — la liste, un geste par ligne
// @spec docs/SPEC-couloirs.md §2 (où naît un couloir, comment il s'importe), §5.4 (`lane_import_candidates`, `lane_import` et ses refus),
//       §7.4 et §7.6 (« L'import » : la liste, nature, portée, « Utilisé dans N channels », « Importer », le conflit, l'état vide,
//       l'état de chargement et l'échec de lecture)
// @spec docs/DESIGN_SYSTEM.md §5.50 (dans le flux, jamais une modale), §5.119 (la ligne d'import), §8 (clavier, cibles ≥ 40 px)
// @spec CLAUDE.md §10 (qui peut importer est décidé par la base : l'écran propose, la base refuse), §22, §23
//
// « Utilisé dans N channels » est le nombre TOTAL, jamais un nom (§5.4) : la liste ne révèle rien d'un channel qu'on ne lit pas.

import { Filter, Link2, ListChecks } from 'lucide-react'
import { useCallback, useEffect, useRef, useState } from 'react'
import { Button } from '../components/ui/Button'
import { useRefus } from '../components/ui/RefusCommandes'
import { SkeletonListe } from '../components/ui/Skeleton'
import { t } from '../i18n'
import {
	importerCouloir,
	lireCandidatsImport,
	type CandidatImport,
	type RefusCouloir,
} from '../lib/couloirs-ecriture'
import type { ClientCrm } from '../lib/supabase'

type Lecture =
	| { readonly statut: 'chargement' }
	| { readonly statut: 'pret'; readonly candidats: readonly CandidatImport[] }
	| { readonly statut: 'echec' }

type Proprietes = {
	readonly client: ClientCrm
	readonly idChannel: string
	readonly onImporte: (nom: string) => void
	readonly onFermer: () => void
	/** Un refus qui demande de relire les couloirs (déjà lié, introuvable). */
	readonly onRelire: () => void
}

export function ImportCouloir({ client, idChannel, onImporte, onFermer, onRelire }: Proprietes) {
	const droit = useRefus()
	const [lecture, setLecture] = useState<Lecture>({ statut: 'chargement' })
	const [tentative, setTentative] = useState(0)
	const [enCours, setEnCours] = useState<string | null>(null)
	const [refus, setRefus] = useState<{ readonly idCouloir: string; readonly refus: RefusCouloir } | null>(null)
	const fermer = useRef<HTMLButtonElement | null>(null)
	const premiere = useRef<HTMLButtonElement | null>(null)

	useEffect(() => {
		let actif = true
		setLecture({ statut: 'chargement' })
		void lireCandidatsImport(client, idChannel).then((issue) => {
			if (!actif) return
			setLecture(issue.statut === 'ok' ? { statut: 'pret', candidats: issue.valeur } : { statut: 'echec' })
		})
		return () => {
			actif = false
		}
	}, [client, idChannel, tentative])

	// Le focus entre sur la première ligne « Importer », ou sur « Fermer » quand il n'y a rien à importer.
	useEffect(() => {
		if (lecture.statut !== 'chargement') (premiere.current ?? fermer.current)?.focus()
	}, [lecture.statut])

	const importer = useCallback(
		async (candidat: CandidatImport) => {
			if (enCours !== null) return
			setRefus(null)
			setEnCours(candidat.id)
			const issue = await importerCouloir(client, idChannel, candidat.id)
			setEnCours(null)
			if (issue.statut === 'ok') {
				onImporte(candidat.nom)
				return
			}
			// Un conflit laisse le panneau ouvert et s'écrit sous la ligne ; les autres refus aussi, la liste est relue si besoin.
			setRefus({ idCouloir: candidat.id, refus: issue.refus })
			if (issue.refus.relire) {
				onRelire()
				setTentative((n) => n + 1)
			}
		},
		[client, enCours, idChannel, onImporte, onRelire],
	)

	return (
		<section
			data-testid="import-couloir"
			aria-label={t('lanes.import.titre')}
			className="flex flex-col gap-3 bg-surface border border-border rounded-lg p-4"
			onKeyDown={(evenement) => {
				if (evenement.key !== 'Escape') return
				evenement.preventDefault()
				evenement.stopPropagation()
				if (enCours === null) onFermer()
			}}
		>
			<h3 className="font-medium">{t('lanes.import.titre')}</h3>

			{lecture.statut === 'chargement' ? (
				<SkeletonListe lignes={3} libelle={t('lanes.import.chargement')} />
			) : lecture.statut === 'echec' ? (
				<div role="alert" data-testid="import-couloir-echec" className="flex flex-wrap items-center gap-3 text-sm text-text-2">
					<span>{t('lanes.import.echec')}</span>
					<Button variante="discret" onClick={() => setTentative((n) => n + 1)} data-testid="import-couloir-reessayer">
						{t('lanes.error.retry')}
					</Button>
				</div>
			) : lecture.candidats.length === 0 ? (
				<p data-testid="import-couloir-vide" className="text-sm text-text-2">
					{t('lanes.import.vide')}
				</p>
			) : (
				<ul className="flex flex-col divide-y divide-border">
					{lecture.candidats.map((candidat, rang) => (
						<li key={candidat.id} data-testid="ligne-import-couloir" data-candidat={candidat.id} className="flex flex-col gap-1 py-2">
							<div className="flex flex-wrap items-center gap-x-3 gap-y-1">
								<span className="font-medium text-ink min-w-0 break-words">{candidat.nom}</span>
								<span className="inline-flex items-center gap-1 text-sm text-text-2">
									{candidat.nature === 'rule' ? <Filter aria-hidden="true" size={14} /> : <ListChecks aria-hidden="true" size={14} />}
									{t(candidat.nature === 'rule' ? 'lanes.import.nature.rule' : 'lanes.import.nature.manual')}
								</span>
								<span className="inline-flex items-center gap-1 text-sm text-text-2">
									<Link2 aria-hidden="true" size={14} />
									{t(candidat.portee === 'track' ? 'lanes.import.portee.track' : 'lanes.import.portee.workspace')}
								</span>
								<span className="text-sm text-text-2">
									{candidat.nombreChannels === 0
										? t('lanes.import.utilise.zero')
										: candidat.nombreChannels === 1
											? t('lanes.import.utilise.one')
											: t('lanes.import.utilise.other', { n: String(candidat.nombreChannels) })}
								</span>
								<Button
									{...droit}
									{...(rang === 0 ? { ref: premiere } : {})}
									taille="compacte"
									className="ml-auto"
									disabled={droit.disabled === true || enCours !== null}
									aria-label={t('lanes.import.action.aria', { nom: candidat.nom })}
									data-testid="importer-couloir"
									onClick={() => void importer(candidat)}
								>
									{t('lanes.import.action')}
								</Button>
							</div>
							{refus !== null && refus.idCouloir === candidat.id ? (
								<p role="alert" data-testid="refus-import-couloir" data-refus={refus.refus.cle} className="rounded-sm bg-danger-soft text-danger-on-soft px-3 py-2 text-sm">
									{t(refus.refus.cle, refus.refus.valeurs)}
								</p>
							) : null}
						</li>
					))}
				</ul>
			)}

			<div>
				<Button ref={fermer} data-testid="fermer-import-couloir" disabled={enCours !== null} onClick={onFermer}>
					{t('lanes.form.fermer')}
				</Button>
			</div>
		</section>
	)
}
