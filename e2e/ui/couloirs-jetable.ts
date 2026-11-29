// @spec CRM-130 (docs/BACKLOG.md) — tranche T4 : le report des E2E de T2 et de T3 sur le channel du jeu ; le channel JETABLE des gestes qui écrivent
// @spec docs/SPEC-seed.md §59.4 (« les gestes qui écrivent travaillent sur un channel jetable, retiré à la fin »), §59.1 (le channel « Couloirs » du jeu,
//       qu'aucune preuve n'écrit) ; docs/SPEC-couloirs.md §6.4, §7.6 ; docs/SPEC-test-harness.md §3.20 (les harnais qui comptent les channels)
//
// Une preuve qui ÉCRIT un couloir (créer, importer, replier, placer des affaires dans un couloir manuel) ne le fait jamais sur le channel du jeu : l'exclusivité d'un
// couloir manuel retirerait une affaire du couloir « À traiter cette semaine », et un repli changerait l'état que le manuel et `verify-couloirs.sh` constatent. Elle
// travaille sur un channel qu'elle crée, sur le workflow par défaut et dans `studio-web`, puis retire (le channel, ses affaires, et — par cascade — ses liens de
// couloirs). Les affaires sont posées par la clé de service (`posterAffaire`), comme les autres preuves d'interface : la preuve porte sur les couloirs, non sur
// `move_card`. Playwright joue un seul worker, un fichier après l'autre : le channel n'existe que le temps d'un test, et aucun harnais qui compte les channels ne le lit.

import type { APIRequestContext } from '@playwright/test'
import { posterAffaire, supprimerAffairesDuChannel } from '../affaire'
import { URL_API, enTetesService } from '../api/jetons'
import { expect } from './fixtures'

export const ESPACE = '5eed0000-0000-4000-8000-000000000001'
export const TRACK_STUDIO = '5eed0000-0000-4000-8000-000000000022'
/** Le workflow par défaut : celui des dix channels du jeu, dont « Couloirs » (docs/SPEC-seed.md §59.1). */
export const WORKFLOW_PAR_DEFAUT = '5eed0000-0000-4000-8000-000000000051'

/** Le channel « Couloirs » du jeu (docs/SPEC-seed.md §59.1) : dix affaires, quatre couloirs, que les preuves LISENT sans jamais y écrire. */
export const COULOIRS_DU_JEU = '5eed0000-0000-4000-8000-0000000c7041'
export const ADRESSE_COULOIRS_DU_JEU = '/p2enjoy/tracks/studio-web/couloirs'

/** Le nom du préfixe des couloirs qu'une preuve crée : retirés après chaque test. */
export const PREFIXE_COULOIRS = 'ZZ 130'

export type ChannelJetable = {
	readonly id: string
	readonly slug: string
	/** L'adresse du board dans l'application. */
	readonly adresse: string
}

const CANAL_PRINCIPAL: ChannelJetable = {
	id: '5eed0000-0000-4000-8000-0000000c7f01',
	slug: 'essai-couloirs',
	adresse: '/p2enjoy/tracks/studio-web/essai-couloirs',
}
const CANAL_SECOND: ChannelJetable = {
	id: '5eed0000-0000-4000-8000-0000000c7f02',
	slug: 'essai-couloirs-bis',
	adresse: '/p2enjoy/tracks/studio-web/essai-couloirs-bis',
}

const json = { ...enTetesService(), 'Content-Type': 'application/json' }

/** Les étapes du workflow par défaut, dans l'ordre du board. */
async function lireEtapes(request: APIRequestContext): Promise<string[]> {
	const lues = await request.get(`${URL_API}/rest/v1/workflow_steps?workflow_id=eq.${WORKFLOW_PAR_DEFAUT}&select=id&order=position`, { headers: enTetesService() })
	expect(lues.status(), 'lecture des étapes du workflow par défaut').toBe(200)
	return ((await lues.json()) as { id: string }[]).map((e) => e.id)
}

/**
 * Retire le channel jetable (et le second), leurs affaires, et les couloirs préfixés : idempotent, sans erreur si rien n'existe. Les couloirs d'abord (leurs
 * membres visent les rattachements), les affaires ensuite, le channel enfin.
 */
export async function retirerLesChannelsJetables(request: APIRequestContext): Promise<void> {
	await request.delete(`${URL_API}/rest/v1/lanes?name=like.${encodeURIComponent(`${PREFIXE_COULOIRS}*`)}`, { headers: enTetesService() })
	for (const canal of [CANAL_PRINCIPAL, CANAL_SECOND]) {
		await supprimerAffairesDuChannel(request, canal.id, enTetesService(), URL_API)
		const retire = await request.delete(`${URL_API}/rest/v1/channels?id=eq.${canal.id}`, { headers: enTetesService() })
		expect(retire.status(), `retrait du channel jetable « ${canal.slug} »`).toBeLessThan(300)
	}
}

/** Crée un channel jetable du track `studio-web`, sur le workflow par défaut : l'identifiant, le slug et la position sont ceux du canal donné. */
async function creerLeChannel(request: APIRequestContext, canal: ChannelJetable, nom: string, position: number): Promise<void> {
	const cree = await request.post(`${URL_API}/rest/v1/channels`, {
		headers: { ...json, Prefer: 'return=minimal' },
		data: { id: canal.id, workspace_id: ESPACE, track_id: TRACK_STUDIO, name: nom, slug: canal.slug, workflow_id: WORKFLOW_PAR_DEFAUT, position },
	})
	expect(cree.status(), `création du channel jetable « ${canal.slug} » : ${await cree.text()}`).toBe(201)
}

/**
 * Crée le channel jetable principal et sa garniture : SIX affaires sur les trois premières étapes du workflow (trois, deux, une), de quoi garnir un couloir de règle,
 * un couloir manuel et un couloir vide. Un reste d'un test interrompu est retiré d'abord : la création est rejouable.
 */
export async function creerLesChannelsJetables(request: APIRequestContext): Promise<{ principal: ChannelJetable }> {
	await retirerLesChannelsJetables(request)
	const etapes = await lireEtapes(request)
	expect(etapes.length, 'le workflow par défaut a au moins trois étapes').toBeGreaterThanOrEqual(3)
	await creerLeChannel(request, CANAL_PRINCIPAL, 'Essai couloirs', 98)
	// Six affaires : trois à la première étape, deux à la deuxième, une à la troisième — des titres uniques, un rang par affaire.
	const repartition = [0, 0, 0, 1, 1, 2]
	for (const [rang, etape] of repartition.entries()) {
		const cree = await posterAffaire(request, `${URL_API}/rest/v1/cards`, {
			headers: { ...json, Prefer: 'return=representation' },
			data: {
				workspace_id: ESPACE,
				channel_id: CANAL_PRINCIPAL.id,
				workflow_id: WORKFLOW_PAR_DEFAUT,
				current_step_id: etapes[etape]!,
				title: `Essai couloirs — affaire ${rang + 1}`,
				position: rang + 1,
			},
		})
		expect(cree.status(), `création de l'affaire jetable ${rang + 1} : ${await cree.text()}`).toBe(201)
	}
	return { principal: CANAL_PRINCIPAL }
}

/** Crée le second channel jetable, VIDE, du même track : un couloir de track s'y importe aussi (le scénario « deux channels »). Retiré avec le premier. */
export async function creerLeSecondChannelJetable(request: APIRequestContext): Promise<ChannelJetable> {
	await creerLeChannel(request, CANAL_SECOND, 'Essai couloirs bis', 99)
	return CANAL_SECOND
}
