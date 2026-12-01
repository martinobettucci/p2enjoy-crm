# @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 », tranche T1) — la lecture d'un tour se PLANIFIE sur les tailles annoncées : un message au-delà de la borne n'est jamais lu en entier,
#           les corps admis se rapatrient par lots dont la somme annoncée reste bornée, un message de taille inconnue se lit SEUL
# @verifies docs/SPEC-mail-subsystem.md §38.4 (les tailles d'abord, les corps par lots bornés), §38.3 (la borne) ; docs/JOURNAL.md décision 1107 (CLAUDE.md §18)
#
# Fonctions pures de `mail_sync.lots` : aucune connexion IMAP, aucune base. La lecture réelle, sur un IMAP qui note ce qu'on lui demande, est prouvée par `test_releve_trop_volumineux.py` ;
# le plafond de mémoire, par l'E2E `e2e/mail/message-trop-volumineux.spec.ts`.

from __future__ import annotations

from mail_sync.lots import (
    LOT_OCTETS_MAX,
    TAILLES_PAR_GROUPE,
    AuDela,
    LotAdmis,
    lire_tailles,
    planifier_lecture,
)

MIO = 1024 * 1024
BORNE = 40 * MIO


def aplati(etapes) -> list[int]:
    uids: list[int] = []
    for etape in etapes:
        uids.extend(etape.uids if isinstance(etape, LotAdmis) else [etape.uid])
    return uids


def test_les_constantes_sont_celles_de_la_specification() -> None:
    assert LOT_OCTETS_MAX == 8 * MIO
    assert TAILLES_PAR_GROUPE == 200


def test_des_petits_messages_forment_un_seul_lot() -> None:
    etapes = planifier_lecture([1, 2, 3], {1: 1000, 2: 2000, 3: 3000}, borne_octets=BORNE)
    assert etapes == [LotAdmis(uids=(1, 2, 3))]


def test_un_lot_se_referme_quand_la_somme_annoncee_depasserait_la_borne_du_lot() -> None:
    tailles = {1: 5 * MIO, 2: 2 * MIO, 3: 2 * MIO, 4: 1 * MIO}
    etapes = planifier_lecture([1, 2, 3, 4], tailles, borne_octets=BORNE)
    # 5 + 2 = 7 Mio tient ; + 2 = 9 Mio dépasserait 8 Mio : le lot se referme avant le message 3 ; 2 + 1 = 3 Mio tient
    assert etapes == [LotAdmis(uids=(1, 2)), LotAdmis(uids=(3, 4))]


def test_un_message_plus_gros_que_le_lot_forme_un_lot_a_lui_seul() -> None:
    tailles = {1: 1 * MIO, 2: 30 * MIO, 3: 1 * MIO}
    etapes = planifier_lecture([1, 2, 3], tailles, borne_octets=BORNE)
    assert etapes == [LotAdmis(uids=(1,)), LotAdmis(uids=(2,)), LotAdmis(uids=(3,))]


def test_jamais_plus_d_un_message_gros_a_la_fois_en_memoire() -> None:
    tailles = {uid: (20 * MIO if uid % 2 else 3 * MIO) for uid in range(1, 41)}
    for etape in planifier_lecture(list(tailles), tailles, borne_octets=BORNE):
        assert isinstance(etape, LotAdmis)
        annoncee = sum(tailles[uid] for uid in etape.uids)
        assert annoncee <= LOT_OCTETS_MAX or len(etape.uids) == 1, (etape, annoncee)


def test_un_message_au_dela_de_la_borne_est_nomme_et_n_entre_dans_aucun_lot() -> None:
    tailles = {1: 1000, 2: BORNE + 1, 3: 1000}
    etapes = planifier_lecture([1, 2, 3], tailles, borne_octets=BORNE)
    assert etapes == [LotAdmis(uids=(1,)), AuDela(uid=2, taille=BORNE + 1), LotAdmis(uids=(3,))]


def test_la_borne_est_inclusive_un_message_exactement_a_la_borne_est_admis() -> None:
    etapes = planifier_lecture([1, 2], {1: BORNE, 2: BORNE + 1}, borne_octets=BORNE)
    assert etapes == [LotAdmis(uids=(1,)), AuDela(uid=2, taille=BORNE + 1)]


def test_une_taille_absente_se_lit_seule_et_ne_rejoint_jamais_un_lot() -> None:
    etapes = planifier_lecture([1, 2, 3], {1: 1000, 3: 1000}, borne_octets=BORNE)  # 2 : pas de taille rendue
    assert etapes == [LotAdmis(uids=(1,)), LotAdmis(uids=(2,)), LotAdmis(uids=(3,))]


def test_l_ordre_du_tour_est_conserve() -> None:
    uids = [7, 3, 9, 4, 12, 5]  # le courant d'abord, puis l'historique : l'ordre est celui que `uids_a_relever` rend
    tailles = {7: 1000, 3: BORNE + 5, 9: 10 * MIO, 4: 1000, 12: None, 5: 2000}
    assert aplati(planifier_lecture(uids, tailles, borne_octets=BORNE)) == uids


def test_aucun_uid_aucune_etape() -> None:
    assert planifier_lecture([], {}, borne_octets=BORNE) == []


class ImapDeTailles:
    def __init__(self, tailles: dict[int, int]) -> None:
        self._tailles = tailles
        self.appels: list[tuple[list[str], list[int]]] = []

    def fetch(self, uids, champs):
        self.appels.append((list(champs), list(uids)))
        return {uid: {b"RFC822.SIZE": self._tailles[uid], b"SEQ": 1} for uid in uids if uid in self._tailles}


def test_les_tailles_se_lisent_par_groupes_de_deux_cents_et_jamais_un_corps() -> None:
    uids = list(range(1, 451))
    imap = ImapDeTailles({uid: uid * 10 for uid in uids if uid != 17})
    tailles = lire_tailles(imap, uids)
    assert [len(appel[1]) for appel in imap.appels] == [200, 200, 50]
    assert all(appel[0] == ["RFC822.SIZE"] for appel in imap.appels)
    assert tailles[1] == 10 and tailles[450] == 4500
    assert 17 not in tailles or tailles[17] is None  # le serveur n'a pas rendu de taille : elle est absente, jamais inventée
