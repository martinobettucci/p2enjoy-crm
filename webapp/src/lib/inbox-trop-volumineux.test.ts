// @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T2 : `lireMessage` lit `body_skip_reason` et `raw_size_bytes` et les rend en `corpsIgnore` et `tailleAnnoncee` ; un message ordinaire rend `null` pour les deux
// @verifies docs/SPEC-mail-subsystem.md §38.5, §38.6, §38.7 ; docs/JOURNAL.md décision 1107 ; CLAUDE.md §18
//
// Un client factice : la lecture réelle (les politiques, le seed) est prouvée par l'E2E `ui` (`e2e/ui/message-trop-volumineux.spec.ts`).

import { describe, expect, it } from 'vitest'
import { COLONNES_MESSAGE, lireMessage } from './inbox'
import type { ClientCrm } from './supabase'

function ligne(extra: Record<string, unknown> = {}): Record<string, unknown> {
	return {
		id: 'm-1',
		workspace_id: 'ws-1',
		card_id: null,
		classification: 'unclassified',
		subject: 'Enregistrement de la réunion',
		from_address: 'driss@p2enjoy.test',
		from_name: 'Driss Lemoine',
		received_at: '2026-12-01T08:00:00Z',
		references_ids: [],
		rfc822_message_id: '<m1@p2enjoy.test>',
		is_read: false,
		to_addresses: ['systeme@crm.p2enjoy.test'],
		cc_addresses: [],
		bcc_addresses: null,
		body_text: null,
		body_html: null,
		sent_at: null,
		suggested_card_id: null,
		mailbox_trash_permitted: false,
		direction: 'inbound',
		body_skip_reason: null,
		raw_size_bytes: null,
		...extra,
	}
}

function client(row: Record<string, unknown>): ClientCrm {
	const lectures: string[] = []
	return {
		from: (table: string) => {
			const chaine: Record<string, unknown> = {}
			for (const methode of ['select', 'eq', 'limit', 'order']) chaine[methode] = (...arguments_: unknown[]) => {
				if (methode === 'select') lectures.push(`${table}:${String(arguments_[0])}`)
				return chaine
			}
			chaine['then'] = (resoudre: (valeur: unknown) => unknown) =>
				Promise.resolve({ data: table === 'mail_messages' ? [row] : [], error: null, status: 200 }).then(resoudre)
			return chaine
		},
	} as unknown as ClientCrm
}

describe('lireMessage — le message trop volumineux (docs/SPEC-mail-subsystem.md §38.7)', () => {
	it('demande les deux colonnes', () => {
		expect(COLONNES_MESSAGE).toContain('body_skip_reason')
		expect(COLONNES_MESSAGE).toContain('raw_size_bytes')
	})

	it('rend corpsIgnore et tailleAnnoncee d’un message trop volumineux', async () => {
		const etat = await lireMessage(client(ligne({ body_skip_reason: 'too_large', raw_size_bytes: 47_185_920 })), 'm-1')
		expect(etat.statut).toBe('pret')
		if (etat.statut !== 'pret') return
		expect(etat.donnees.corpsIgnore).toBe('too_large')
		expect(etat.donnees.tailleAnnoncee).toBe(47_185_920)
		expect(etat.donnees.corps).toBe('')
		expect(etat.donnees.pieces).toEqual([])
	})

	it('rend null pour un message ordinaire', async () => {
		const etat = await lireMessage(client(ligne({ body_text: 'Bonjour.' })), 'm-1')
		if (etat.statut !== 'pret') throw new Error('lecture attendue')
		expect(etat.donnees.corpsIgnore).toBeNull()
		expect(etat.donnees.tailleAnnoncee).toBeNull()
	})

	it('ne lit pas « trop volumineux » une raison inconnue de la liste fermée (un message sans corps, non un avertissement)', async () => {
		const etat = await lireMessage(client(ligne({ body_skip_reason: 'raison_future', raw_size_bytes: 100 })), 'm-1')
		if (etat.statut !== 'pret') throw new Error('lecture attendue')
		expect(etat.donnees.corpsIgnore).toBeNull()
	})
})
