// @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T2 : un message annoncé au-dessus de la borne d'import n'a pas de corps ; le panneau de lecture montre un bloc d'avertissement à sa place
//       (docs/SPEC-mail-subsystem.md §38.7 ; docs/DESIGN_SYSTEM.md §5.120, §5.95 (la forme), §8 (accessibilité), §10 (aucun texte en dur) ; décision 1107)
//
// LE BLOC REMPLACE LE CORPS, IL NE S'Y AJOUTE PAS : `CorpsMessage` n'est pas monté pour ce message — ni cadre isolé, ni « Afficher les images », ni texte —, et la liste des pièces n'est pas rendue (il n'y en a pas).
// Les en-têtes sont ceux de l'en-tête ordinaire du panneau. Un groupe nommé, jamais une alerte : c'est une consigne, pas une erreur (§5.79, §5.90) — la forme de l'avertissement de la pièce non analysée (§5.95).

import { TriangleAlert } from 'lucide-react'
import { t } from '../i18n'
import { tailleLisible } from '../lib/envoi'

export function MessageTropVolumineux({ tailleOctets }: { readonly tailleOctets: number }) {
	return (
		<div
			role="group"
			aria-label={t('inbox.message.tooLarge.region')}
			data-testid="message-trop-volumineux"
			className="flex items-start gap-2 rounded-lg bg-accent-soft p-3 text-accent-on-soft"
		>
			<TriangleAlert aria-hidden="true" size={16} className="mt-[2px] shrink-0" />
			<p>{t('inbox.message.tooLarge.warning', { taille: tailleLisible(tailleOctets) })}</p>
		</div>
	)
}
