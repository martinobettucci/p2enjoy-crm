// @verifies CRM-077 (docs/BACKLOG.md), dixième tranche — docs/SPEC-corbeille.md §8.4 : une ligne en corbeille n'est lisible que par
//           l'administratrice et l'auteur du retrait (révision des comptes ci-dessous)
// @verifies CRM-093 (docs/BACKLOG.md) — tranche T1 : la capacité d'écriture, lue par la route REST avec les jetons réels
// @verifies docs/SPEC-droits-interface.md §2.1 (deux colonnes calculées : la capacité du rôle ET des droits fins ;
//           aucune ligne de plus que la RLS), §2.2 (les deux capacités de l'espace) ; docs/SPEC-permissions-rls.md §3.3 bis,
//           §7 ; CLAUDE.md §10
// @verifies CRM-111 (docs/BACKLOG.md) — tranche T2.4.5 : l'affaire d'un channel et sa capacité d'écriture se lisent sur son
//           rattachement (docs/SPEC-rattachements.md §3.2, §5)
//
// La colonne est une AIDE : la règle reste la politique. Ce fichier prouve donc aussi que ce que la colonne annonce
// est ce que la base fait — une affaire annoncée en lecture seule refuse réellement l'écriture, une affaire annoncée
// modifiable l'accepte —, avec les mêmes jetons, sur les droits fins du seed.

import { expect, test, type APIRequestContext } from '@playwright/test'
import { CLE_ANONYME, COMPTES_SEED, URL_API, enTetesAuthentifies, enTetesService, jetonDe } from './jetons'

const [ADMIN, BIZDEV, VIEWER] = COMPTES_SEED
const CHANNELS = `${URL_API}/rest/v1/channels`
const CARDS = `${URL_API}/rest/v1/cards`
const PROSPECTION = '5eed0000-0000-4000-8000-000000000031'
const MAINTENANCE = '5eed0000-0000-4000-8000-000000000035'

type Ligne = { id: string; is_writable: boolean }

async function ecrits(request: APIRequestContext, jeton: string): Promise<string[]> {
	const reponse = await request.get(`${CHANNELS}?select=id,is_writable&order=id`, {
		headers: enTetesAuthentifies(jeton),
	})
	expect(reponse.status(), await reponse.text()).toBe(200)
	return ((await reponse.json()) as Ligne[])
		.filter((ligne) => ligne.id.startsWith('5eed') && ligne.is_writable)
		.map((ligne) => ligne.id.slice(-3))
}

async function premiereAffaire(request: APIRequestContext, jeton: string, channel: string): Promise<Ligne & { title: string }> {
	// `CRM-111` T2.4.5 : le channel et l'archivage sont ceux du rattachement ; sa capacité d'écriture est celle qu'il
	// annonce (`is_writable(card_placements)`), le titre et la corbeille ceux de l'affaire.
	const reponse = await request.get(
		`/rest/v1/card_placements?select=id:card_id,is_writable,affaire:cards!card_placements_card_fk!inner(title,deleted_at)` +
			`&channel_id=eq.${channel}&archived_at=is.null&affaire.deleted_at=is.null&order=card_id&limit=1`,
		{ headers: enTetesAuthentifies(jeton) },
	)
	expect(reponse.status(), await reponse.text()).toBe(200)
	const [lue] = (await reponse.json()) as (Ligne & { affaire: { title: string } })[]
	expect(lue, `une affaire lisible dans le channel ${channel}`).toBeDefined()
	return { id: lue!.id, is_writable: lue!.is_writable, title: lue!.affaire.title }
}

test.describe('la capacité d’écriture lue par l’interface (docs/SPEC-droits-interface.md §2.1)', () => {
	test('par channel : l’administratrice écrit tout, le business developer tout sauf « maintenance », la lectrice « prospection » seul', async ({
		request,
	}) => {
		// RÉVISÉ PAR `CRM-068` T3a (décision 51) : le channel « Checklists » du track `studio-web` (`docs/SPEC-seed.md` §28,
	// décision 755), servi par son propre workflow global, s'ajoute au jeu ; l'objet de l'assertion ne bouge pas.
		expect(await ecrits(request, await jetonDe(ADMIN.adresse))).toEqual(['031', '032', '033', '034', '035', '036', '037', '038', '841', '041'])
		// RÉVISÉ PAR `CRM-077` DIXIÈME TRANCHE (§8.4) : …038 est en corbeille, retiré par l'administratrice, et le business
		// developer ne le lit plus — il n'en reçoit donc aucune capacité.
		// RÉVISÉ PAR `CRM-130` T4 (décision 51) : « Couloirs » (`…c7041`, `docs/SPEC-seed.md` §59), en dernier de l'ordre des identifiants, est écrit comme « Checklists ».
		expect(await ecrits(request, await jetonDe(BIZDEV.adresse))).toEqual(['031', '032', '033', '034', '036', '037', '841', '041'])
		expect(await ecrits(request, await jetonDe(VIEWER.adresse))).toEqual(['031'])
	})

	test('ce que la colonne annonce est ce que la base fait : lecture seule refusée, modifiable acceptée', async ({ request }) => {
		const jetonLectrice = await jetonDe(VIEWER.adresse)
		const enLecture = await premiereAffaire(request, jetonLectrice, MAINTENANCE)
		expect(enLecture.is_writable).toBe(false)
		const refus = await request.patch(`${CARDS}?id=eq.${enLecture.id}`, {
			headers: { ...enTetesAuthentifies(jetonLectrice), 'Content-Type': 'application/json', Prefer: 'return=representation' },
			data: { title: enLecture.title },
		})
		expect(await refus.json(), 'annoncée en lecture seule, l’affaire n’est pas modifiée').toEqual([])

		const modifiable = await premiereAffaire(request, jetonLectrice, PROSPECTION)
		expect(modifiable.is_writable).toBe(true)
		const accord = await request.patch(`${CARDS}?id=eq.${modifiable.id}`, {
			headers: { ...enTetesAuthentifies(jetonLectrice), 'Content-Type': 'application/json', Prefer: 'return=representation' },
			// Le titre est réécrit à l'identique : l'écriture est réelle, l'affaire est rendue intacte.
			data: { title: modifiable.title },
		})
		expect(((await accord.json()) as { id: string }[]).map((ligne) => ligne.id), 'annoncée modifiable, elle l’est').toEqual([
			modifiable.id,
		])
	})

	test('le business developer : une affaire de « maintenance » est annoncée en lecture seule', async ({ request }) => {
		const affaire = await premiereAffaire(request, await jetonDe(BIZDEV.adresse), MAINTENANCE)
		expect(affaire.is_writable).toBe(false)
	})

	test('par espace : l’administratrice administre et édite, le business developer édite, la lectrice ni l’un ni l’autre', async ({
		request,
	}) => {
		const capacites = async (adresse: string) => {
			const reponse = await request.get(
				`${URL_API}/rest/v1/workspaces?select=is_administrable,is_editable&id=eq.5eed0000-0000-4000-8000-000000000001`,
				{ headers: enTetesAuthentifies(await jetonDe(adresse)) },
			)
			expect(reponse.status(), await reponse.text()).toBe(200)
			return (await reponse.json()) as { is_administrable: boolean; is_editable: boolean }[]
		}
		expect(await capacites(ADMIN.adresse)).toEqual([{ is_administrable: true, is_editable: true }])
		expect(await capacites(BIZDEV.adresse)).toEqual([{ is_administrable: false, is_editable: true }])
		expect(await capacites(VIEWER.adresse)).toEqual([{ is_administrable: false, is_editable: false }])
	})

	test('un channel illisible n’est pas rendu, et l’anonyme ne reçoit aucune ligne, sans erreur', async ({ request }) => {
		const lectrice = await request.get(`${CHANNELS}?select=id,is_writable&id=eq.5eed0000-0000-4000-8000-000000000032`, {
			headers: enTetesAuthentifies(await jetonDe(VIEWER.adresse)),
		})
		expect(await lectrice.json()).toEqual([])
		for (const adresse of [CHANNELS, CARDS]) {
			const anonyme = await request.get(`${adresse}?select=id,is_writable&limit=5`, {
				headers: { apikey: CLE_ANONYME, Authorization: `Bearer ${CLE_ANONYME}` },
			})
			expect(anonyme.status(), await anonyme.text()).toBe(200)
			expect(await anonyme.json()).toEqual([])
		}
		// La clé de service traverse la RLS : la colonne y répond `false` faute d'utilisateur — elle ne dit rien de plus.
		const service = await request.get(`${CHANNELS}?select=id,is_writable&id=eq.${PROSPECTION}`, { headers: enTetesService() })
		expect(((await service.json()) as Ligne[])[0]?.is_writable).toBe(false)
	})
})
