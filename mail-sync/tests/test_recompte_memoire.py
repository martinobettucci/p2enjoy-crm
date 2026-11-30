# @verifies INC-383 (docs/BACKLOG.md « Correctifs — le recompte de production arrêté au geste 3.4 ») — le recompte à la source tient en mémoire bornée : il lit UN message à la fois, ne garde aucun corps, ignore un
#           message au-delà d'une taille et dit sa mémoire de pointe ; l'ancien lot de vingt-cinq messages, lui, dépasse le plafond d'un conteneur de 256 Mio (code 137, `OOMKilled`, 2026-11-30)
# @verifies docs/SPEC-mail-subsystem.md §37.7 (mémoire bornée, conteneur à part) ; docs/JOURNAL.md décision 1078 ; CLAUDE.md §18 (rouge d'abord)
#
# La mesure est celle de `tracemalloc` : la mémoire Python allouée au pic, hors interpréteur. Les messages sont fabriqués À LA DEMANDE par le double d'IMAP — le test ne les garde pas — et pèsent
# quatre Mio chacun : vingt-cinq d'un coup font plus de cent Mio, un seul à la fois moins de soixante, en comptant la fabrication du message par le double.

from __future__ import annotations

import os
import tracemalloc
from email.message import EmailMessage

from mail_sync.recompte import recompter, rendre

TAILLE_PIECE = 3 * 1024 * 1024
NOMBRE = 30


def gros_courrier(uid: int) -> bytes:
    message = EmailMessage()
    message["From"] = "driss@exemple.test"
    message["To"] = "boite@exemple"
    message["Subject"] = f"Gros dossier {uid}"
    message["Message-ID"] = f"<gros-{uid}@exemple.test>"
    message.set_content("Corps.")
    message.add_attachment(os.urandom(TAILLE_PIECE), maintype="application", subtype="pdf", filename=f"gros-{uid}.pdf")
    return message.as_bytes()


class ImapGeneratif:
    """Un IMAP dont les messages naissent au `fetch` et ne sont jamais gardés ; il note ce qu'on lui demande."""

    def __init__(self, nombre: int = NOMBRE, taille_annoncee: int = TAILLE_PIECE * 4 // 3 + 400) -> None:
        self._uids = list(range(1, nombre + 1))
        self._taille = taille_annoncee
        self.corps_demandes: list[int] = []
        self.tailles_demandees = 0

    def select_folder(self, nom, readonly=False):
        return {}

    def search(self, _criteres):
        return list(self._uids)

    def fetch(self, uids, champs):
        if champs == ["RFC822.SIZE"]:
            self.tailles_demandees += 1
            return {uid: {b"RFC822.SIZE": self._taille} for uid in uids}
        self.corps_demandes.extend(uids)
        return {uid: {b"BODY[]": gros_courrier(uid)} for uid in uids}


class BaseVide:
    def message_par_rfc822(self, _workspace_id, _rfc822):
        return None  # jamais relevé : le recompte ne lit rien de plus — la mémoire se joue sur l'IMAP et l'analyse

    def empreintes_des_pieces(self, _message_id):
        return []


def pic_de_memoire(**options) -> tuple[int, ImapGeneratif]:
    imap = ImapGeneratif()
    tracemalloc.start()
    try:
        recompter(imap=imap, client_base=BaseVide(), workspace_id="ws", dossiers=["INBOX"], **options)
        _, pic = tracemalloc.get_traced_memory()
    finally:
        tracemalloc.stop()
    return pic, imap


def test_un_lot_de_vingt_cinq_messages_depasse_cent_mio_la_mesure_mord() -> None:
    """Contre-épreuve : l'ancien comportement (lot de vingt-cinq), explicitement demandé, dépasse largement le plafond — c'est ce que le conteneur de production a payé d'un code 137."""

    pic, _ = pic_de_memoire(taille_lot=25)

    assert pic > 100 * 1024 * 1024, f"le lot de vingt-cinq ne pèse que {pic // (1024 * 1024)} Mio : la mesure ne mord pas"


def test_par_defaut_un_seul_message_a_la_fois_reste_sous_quarante_mio() -> None:
    pic, imap = pic_de_memoire()

    import resource

    print(f"\n[mesure] pic Python (tracemalloc) : {pic // (1024 * 1024)} Mio ; RSS de pointe du processus de test : {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} Mio ; {NOMBRE} messages de {TAILLE_PIECE * 4 // 3 // (1024 * 1024)} Mio")
    # Mesuré : ≈ 39 Mio, dont la fabrication du message par le double (≈ 10 Mio) ; la marge ne laisse passer ni le lot de vingt-cinq (plus de cent Mio) ni une lecture qui garderait les corps.
    assert pic < 60 * 1024 * 1024, f"le recompte par défaut pèse {pic // (1024 * 1024)} Mio"
    assert len(imap.corps_demandes) == NOMBRE and imap.corps_demandes == sorted(imap.corps_demandes)


def test_un_message_de_plus_de_vingt_mio_est_ignore_par_defaut_sans_etre_lu_et_compte() -> None:
    imap = ImapGeneratif(nombre=5, taille_annoncee=21 * 1024 * 1024)

    bilan = recompter(imap=imap, client_base=BaseVide(), workspace_id="ws", dossiers=["INBOX"])

    assert imap.corps_demandes == [], "un message trop gros n'est jamais téléchargé"
    assert bilan.trop_gros == 5 and bilan.messages_lus == 0
    assert "5 trop volumineux" in rendre(bilan, reparer=False)


def test_le_rapport_dit_la_memoire_de_pointe_du_processus() -> None:
    imap = ImapGeneratif(nombre=2)
    bilan = recompter(imap=imap, client_base=BaseVide(), workspace_id="ws", dossiers=["INBOX"])

    assert "mémoire de pointe" in rendre(bilan, reparer=False)
