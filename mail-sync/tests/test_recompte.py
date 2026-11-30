# @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — le recompte des pièces à la source : lecture seule par défaut (IMAP en EXAMINE, BODY.PEEK, aucune écriture),
#           les écarts nommés par message (annoncées, en base, manquantes), la réparation par la même fonction que la relève, aucun nom ni objet dans le rapport
# @verifies docs/SPEC-mail-subsystem.md §37.7 (recompte à la source), §37.1, §37.2 ; docs/JOURNAL.md décision 1078 ; CLAUDE.md §9 et §20

from __future__ import annotations

from email.message import EmailMessage

import pytest

from mail_sync import antivirus
from mail_sync.recompte import main, recompter, rendre


def courrier(identifiant: str, nombre: int) -> bytes:
    message = EmailMessage()
    message["From"] = "driss@exemple.test"
    message["To"] = "boite@exemple"
    message["Subject"] = "Objet confidentiel du dossier Vertuo"
    message["Message-ID"] = f"<{identifiant}@exemple.test>"
    message.set_content("Corps.")
    for n in range(1, nombre + 1):
        message.add_attachment(b"%PDF-1.7 " + identifiant.encode() + b" " + str(n).encode() + b" " + b"x" * (10 * n), maintype="application", subtype="pdf", filename=f"secret-{n}.pdf")
    return message.as_bytes()


class ImapFactice:
    def __init__(self, dossiers: dict[str, dict[int, bytes]]) -> None:
        self._dossiers = dossiers
        self._courant: str | None = None
        self.selections: list[tuple[str, bool]] = []
        self.champs_demandes: list[list[str]] = []

    def select_folder(self, nom, readonly=False):
        self.selections.append((nom, readonly))
        if nom not in self._dossiers:
            raise RuntimeError("dossier absent")
        self._courant = nom

    def search(self, _criteres):
        return list(self._dossiers[self._courant or ""].keys())

    def fetch(self, uids, champs):
        self.champs_demandes.append(list(champs))
        return {uid: {b"BODY[]": self._dossiers[self._courant or ""][uid]} for uid in uids}


class BaseEnMemoire:
    def __init__(self) -> None:
        self.messages: dict[str, str] = {}
        self.lignes: list[dict] = []
        self.depots: list[str] = []
        self.ecritures = 0
        self.recents: set[str] = set()

    def message_assez_ancien(self, message_id, minutes):
        return message_id not in self.recents

    def connaitre(self, rfc822: str, message_id: str) -> None:
        self.messages[rfc822] = message_id

    def message_par_rfc822(self, _workspace_id, rfc822_message_id):
        return self.messages.get(rfc822_message_id)

    def empreintes_des_pieces(self, message_id):
        return [ligne["sha256"] for ligne in self.lignes if ligne["message_id"] == message_id]

    def deposer_objet(self, chemin, _contenu, _mime):
        self.ecritures += 1
        self.depots.append(chemin)

    def enregistrer_piece(self, **champs):
        self.ecritures += 1
        self.lignes.append(champs)


@pytest.fixture(autouse=True)
def antivirus_sain(monkeypatch):
    monkeypatch.setattr(antivirus, "analyser_contenu", lambda *_a, **_k: antivirus.VerdictAntivirus(statut=antivirus.CLEAN))


def poser_les_lignes(base: BaseEnMemoire, brut: bytes, message_id: str, *, sauf: set[int] = frozenset()) -> None:  # type: ignore[assignment]
    from mail_sync.mime_analyse import analyser

    for rang, piece in enumerate(analyser(brut).pieces, start=1):
        if rang not in sauf:
            base.lignes.append({"message_id": message_id, "sha256": piece.sha256, "filename": piece.filename})


def rfc(identifiant: str) -> str:
    return f"<{identifiant}@exemple.test>"


def test_un_message_complet_n_est_pas_un_ecart() -> None:
    brut = courrier("complet", 3)
    base = BaseEnMemoire()
    base.connaitre(rfc("complet"), "msg-1")
    poser_les_lignes(base, brut, "msg-1")

    bilan = recompter(imap=ImapFactice({"INBOX": {1: brut}}), client_base=base, workspace_id="ws", dossiers=["INBOX"])

    assert (bilan.messages_lus, bilan.complets, bilan.ecarts) == (1, 1, [])


def test_deux_pieces_manquantes_sont_nommees_sans_rien_ecrire_par_defaut() -> None:
    brut = courrier("troue", 5)
    base = BaseEnMemoire()
    base.connaitre(rfc("troue"), "msg-9")
    poser_les_lignes(base, brut, "msg-9", sauf={3, 5})
    imap = ImapFactice({"INBOX": {7: brut}})

    bilan = recompter(imap=imap, client_base=base, workspace_id="ws", dossiers=["INBOX"])

    assert len(bilan.ecarts) == 1
    ecart = bilan.ecarts[0]
    assert (ecart.message_id, ecart.annoncees, ecart.en_base, ecart.manquantes, ecart.uid, ecart.dossier) == ("msg-9", 5, 3, 2, 7, "INBOX")
    assert base.ecritures == 0, "lecture seule : aucun dépôt, aucune ligne"
    assert imap.selections == [("INBOX", True)], "IMAP en EXAMINE (readonly)"
    # la taille d'abord (jamais un corps), puis le corps par BODY.PEEK — aucun drapeau \\Seen posé, jamais un RFC822 ni un BODY[] qui n'est pas PEEK
    assert imap.champs_demandes == [["RFC822.SIZE"], ["BODY.PEEK[]"]]


def test_la_reparation_ne_pose_que_ce_qui_manque_une_fois_chacune() -> None:
    brut = courrier("repare", 5)
    base = BaseEnMemoire()
    base.connaitre(rfc("repare"), "msg-2")
    poser_les_lignes(base, brut, "msg-2", sauf={3, 5})

    bilan = recompter(imap=ImapFactice({"INBOX": {1: brut}}), client_base=base, workspace_id="ws", dossiers=["INBOX"], reparer=True)

    assert bilan.reparees == 1 and len(bilan.ecarts) == 1
    assert len(base.depots) == 2, "seules les deux pièces manquantes sont déposées"
    assert len(base.empreintes_des_pieces("msg-2")) == 5
    suivant = recompter(imap=ImapFactice({"INBOX": {1: brut}}), client_base=base, workspace_id="ws", dossiers=["INBOX"])
    assert suivant.ecarts == [] and suivant.complets == 1


def test_un_message_jamais_relevé_et_un_message_sans_piece_ne_sont_pas_des_ecarts() -> None:
    sans_piece = courrier("vide", 0)
    inconnu = courrier("inconnu", 2)
    base = BaseEnMemoire()

    bilan = recompter(imap=ImapFactice({"INBOX": {1: sans_piece, 2: inconnu}}), client_base=base, workspace_id="ws", dossiers=["INBOX"])

    assert (bilan.sans_piece, bilan.inconnus, bilan.ecarts) == (1, 1, [])


def test_le_meme_message_dans_deux_dossiers_est_compte_une_fois_et_un_dossier_absent_est_ignore() -> None:
    brut = courrier("double", 2)
    base = BaseEnMemoire()
    base.connaitre(rfc("double"), "msg-3")

    bilan = recompter(imap=ImapFactice({"INBOX": {1: brut}, "Archive": {4: brut}}), client_base=base, workspace_id="ws", dossiers=["INBOX", "Absent", "Archive"])

    assert bilan.messages_lus == 1 and len(bilan.ecarts) == 1


def test_le_rapport_ne_porte_ni_nom_de_fichier_ni_objet_ni_adresse() -> None:
    brut = courrier("rapport", 3)
    base = BaseEnMemoire()
    base.connaitre(rfc("rapport"), "msg-4")
    bilan = recompter(imap=ImapFactice({"INBOX": {1: brut}}), client_base=base, workspace_id="ws", dossiers=["INBOX"])

    texte = rendre(bilan, reparer=False)

    assert "msg-4" in texte and "3 pièce(s) annoncée(s), 0 en base, 3 manquante(s)" in texte
    for interdit in ("secret-", ".pdf", "Vertuo", "confidentiel", "driss", "exemple.test", "%PDF"):
        assert interdit not in texte
    assert "lecture seule" in texte


def test_simulation_et_reparer_s_excluent() -> None:
    with pytest.raises(SystemExit) as sortie:
        main(["--compte", "x", "--simulation", "--reparer"])
    assert sortie.value.code == 2


def test_un_message_recent_est_laisse_au_service_meme_avec_reparer() -> None:
    """L'outil est un AUTRE processus que le service : le verrou par message ne les protège pas — un message en base depuis moins du délai n'est pas réparé."""

    brut = courrier("recent", 4)
    base = BaseEnMemoire()
    base.connaitre(rfc("recent"), "msg-5")
    base.recents.add("msg-5")
    poser_les_lignes(base, brut, "msg-5", sauf={2, 3})

    bilan = recompter(imap=ImapFactice({"INBOX": {1: brut}}), client_base=base, workspace_id="ws", dossiers=["INBOX"], reparer=True)

    assert len(bilan.ecarts) == 1 and bilan.trop_recents == 1 and bilan.reparees == 0
    assert base.ecritures == 0 and len(base.empreintes_des_pieces("msg-5")) == 2
    assert "1 laissé(s) au service" in rendre(bilan, reparer=True)
