# @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — les pièces d'un message déjà connu se reprennent : un dépôt qui échoue une fois ne
#           fait plus perdre les pièces suivantes du message (rouge avant : les pièces 2 à 5 jamais posées ; vert après : les cinq, une fois chacune)
# @verifies docs/SPEC-mail-subsystem.md §37 (règles 1 à 5 : comparer par empreinte avec multiplicité, ne rien traiter deux fois, un message sans pièce ne coûte rien,
#           un verrou par message, l'échec journalisé sans nom ni contenu) ; docs/JOURNAL.md décision 1078 (CLAUDE.md §18)
#
# Les doubles sont ceux de `test_ingestion_backfill.py` : un IMAP qui rend un message, une base en mémoire qui garde ses lignes et dont le dépôt d'objet peut échouer une fois. Le traitement des
# pièces d'un message neuf reste prouvé de bout en bout par `e2e/mail` ; ce fichier prouve ce qui arrive APRÈS une relève interrompue.

from __future__ import annotations

import threading
import time
from collections import Counter
from email.message import EmailMessage

import pytest

from mail_sync import antivirus, ingestion
from mail_sync.mime_analyse import analyser
from mail_sync.postgrest import InboundCredentials, PostgrestError

COMPTE = InboundCredentials(account_id="acc-1", workspace_id="ws-1", host="imap.exemple", port=993, security="tls", username="boite@exemple", password="secret")
AUTRE_COMPTE = InboundCredentials(account_id="acc-2", workspace_id="ws-1", host="imap.exemple", port=993, security="tls", username="miroir@exemple", password="secret")


def courrier(*contenus: bytes, noms: tuple[str, ...] | None = None) -> bytes:
    """Un courrier de cinq pièces par défaut ; `contenus` donne le contenu de chacune, dans l'ordre."""

    message = EmailMessage()
    message["From"] = "driss@exemple.test"
    message["To"] = "boite@exemple"
    message["Subject"] = "Dossier de consultation"
    message["Message-ID"] = "<dossier-1@exemple.test>"
    message.set_content("Voici le dossier.")
    for i, contenu in enumerate(contenus):
        nom = noms[i] if noms else f"piece-{i + 1}.pdf"
        message.add_attachment(contenu, maintype="application", subtype="pdf", filename=nom)
    return message.as_bytes()


CINQ_PIECES = courrier(*[b"%PDF-1.7 piece numero " + str(n).encode() + b" " + b"x" * (10 * n) for n in range(1, 6)])


class ImapFactice:
    def __init__(self, brut: bytes) -> None:
        self._brut = brut

    def capabilities(self):
        return (b"IMAP4rev2", b"IDLE")

    def select_folder(self, _dossier, readonly=True):
        return {}

    def search(self, _criteres):
        return [1]

    def fetch(self, uids, _champs):
        return {uid: {b"RFC822": self._brut} for uid in uids}

    def logout(self):
        pass


class BaseEnMemoire:
    """Une base qui garde ses messages et ses pièces, dont le Nᵉ dépôt d'objet peut échouer UNE fois."""

    def __init__(self, echec_au_depot: int | None = None, pause_depot: float = 0.0) -> None:
        self.messages: dict[str, str] = {}
        self.lignes: list[dict] = []
        self.depots: list[str] = []
        self.lectures_de_pieces = 0
        self._echec_au_depot = echec_au_depot
        self._pause_depot = pause_depot
        self._verrou = threading.Lock()

    # --- ce que la relève lit ou écrit autour des messages ---
    def adresses_de_service(self, _workspace_id):
        return frozenset()

    def lire_progression(self, _account_id):
        return 0, {}

    def enregistrer_progression(self, _account_id, _sync_state):
        pass

    def record_sync(self, _account_id):
        return "2026-11-30T00:00:00+00:00"

    def dossiers_a_renommer(self, _account_id):
        return []

    def messages_a_ranger(self, _account_id):
        return []

    def classer_automatiquement(self, _message_id, _in_reply_to, _references):
        return None

    def enregistrer_occurrence(self, **_champs):
        return True

    # --- le message, ses pièces, le dépôt ---
    def enregistrer_message(self, *, workspace_id, analyse):
        with self._verrou:
            cle = (workspace_id, analyse.rfc822_message_id)
            if cle in self.messages:
                return self.messages[cle], False
            self.messages[cle] = f"msg-{len(self.messages) + 1}"
            return self.messages[cle], True

    def empreintes_des_pieces(self, message_id):
        with self._verrou:
            self.lectures_de_pieces += 1
            return [ligne["sha256"] for ligne in self.lignes if ligne["message_id"] == message_id]

    def deposer_objet(self, chemin, _contenu, _mime):
        with self._verrou:
            self.depots.append(chemin)
            rang = len(self.depots)
            doit_echouer = self._echec_au_depot == rang
        if self._pause_depot:
            time.sleep(self._pause_depot)
        if doit_echouer:
            raise PostgrestError(502)

    def enregistrer_piece(self, **champs):
        with self._verrou:
            self.lignes.append(champs)


@pytest.fixture(autouse=True)
def antivirus_sain(monkeypatch):
    monkeypatch.setattr(antivirus, "analyser_contenu", lambda *_a, **_k: antivirus.VerdictAntivirus(statut=antivirus.CLEAN))


def relever(monkeypatch, brut, base, compte=COMPTE, journal=None, taille_max_octets=10_000_000):
    monkeypatch.setattr(ingestion, "_connecter", lambda _compte, _timeout: ImapFactice(brut))
    arguments = dict(
        client_base=base, compte=compte, workspace_id="ws-1", dossiers=["INBOX"], clamav_hote="clamav", clamav_port=3310, taille_max_octets=taille_max_octets
    )
    if journal is not None:
        arguments["journal"] = journal
    return ingestion.relever_compte(**arguments)


def noms(base) -> list[str]:
    return sorted(ligne["filename"] for ligne in base.lignes)


def test_un_depot_qui_echoue_une_fois_ne_fait_perdre_aucune_piece(monkeypatch) -> None:
    base = BaseEnMemoire(echec_au_depot=2)
    with pytest.raises(PostgrestError):
        relever(monkeypatch, CINQ_PIECES, base)
    assert noms(base) == ["piece-1.pdf"]  # le message est connu, une seule pièce est posée

    relever(monkeypatch, CINQ_PIECES, base)

    assert noms(base) == [f"piece-{n}.pdf" for n in range(1, 6)]
    assert len(base.messages) == 1


def test_la_reprise_ne_redepose_ni_ne_duplique_la_piece_deja_posee(monkeypatch) -> None:
    base = BaseEnMemoire(echec_au_depot=2)
    with pytest.raises(PostgrestError):
        relever(monkeypatch, CINQ_PIECES, base)
    relever(monkeypatch, CINQ_PIECES, base)

    comptes = Counter(base.depots)
    # six dépôts au total : la pièce 1 une fois, la pièce 2 DEUX fois (l'échec, puis la reprise), les pièces 3 à 5 une fois
    assert len(base.depots) == 6
    assert sorted(comptes.values()) == [1, 1, 1, 1, 2]
    assert Counter(ligne["sha256"] for ligne in base.lignes).most_common(1)[0][1] == 1


def test_un_message_complet_n_est_ni_redepose_ni_rescanne(monkeypatch) -> None:
    base = BaseEnMemoire()
    relever(monkeypatch, CINQ_PIECES, base)
    depots = len(base.depots)

    relever(monkeypatch, CINQ_PIECES, base)

    assert len(base.depots) == depots == 5
    assert len(base.lignes) == 5


def test_deux_pieces_de_meme_contenu_se_comptent_deux_fois(monkeypatch) -> None:
    identique = b"%PDF-1.7 contrat signe en double"
    brut = courrier(identique, b"%PDF-1.7 une autre piece", identique, noms=("contrat.pdf", "autre.pdf", "contrat-copie.pdf"))
    base = BaseEnMemoire(echec_au_depot=2)
    with pytest.raises(PostgrestError):
        relever(monkeypatch, brut, base)
    assert noms(base) == ["contrat.pdf"]

    relever(monkeypatch, brut, base)

    assert noms(base) == ["autre.pdf", "contrat-copie.pdf", "contrat.pdf"]


def test_une_piece_trop_volumineuse_reste_enregistree_skipped_sans_depot_et_une_seule_fois(monkeypatch) -> None:
    brut = courrier(b"%PDF-1.7 " + b"G" * 3000, b"%PDF-1.7 petite", b"%PDF-1.7 petite deux", noms=("gros.pdf", "petite.pdf", "petite-deux.pdf"))
    base = BaseEnMemoire(echec_au_depot=1)
    with pytest.raises(PostgrestError):
        relever(monkeypatch, brut, base, taille_max_octets=1024)
    assert noms(base) == ["gros.pdf"]  # la grosse est posée `skipped`, sans dépôt ; le premier dépôt (la petite) a échoué

    relever(monkeypatch, brut, base, taille_max_octets=1024)

    assert noms(base) == ["gros.pdf", "petite-deux.pdf", "petite.pdf"]
    gros = next(ligne for ligne in base.lignes if ligne["filename"] == "gros.pdf")
    assert gros["av_status"] == antivirus.SKIPPED and gros["av_skip_reason"] == "too_large"
    assert len(base.depots) == 3  # la petite deux fois (l'échec, la reprise), la petite-deux une fois ; la grosse jamais


def test_un_message_sans_piece_ne_coute_aucune_lecture_de_plus(monkeypatch) -> None:
    sans_piece = courrier()
    base = BaseEnMemoire()
    relever(monkeypatch, sans_piece, base)
    relever(monkeypatch, sans_piece, base)

    assert base.lectures_de_pieces == 0
    assert base.lignes == [] and len(base.messages) == 1


def test_un_message_neuf_ne_lit_pas_ses_pieces_avant_de_les_poser(monkeypatch) -> None:
    base = BaseEnMemoire()
    relever(monkeypatch, CINQ_PIECES, base)

    assert base.lectures_de_pieces == 0  # neuf : rien à comparer, la première relève ne coûte pas une requête de plus


def test_un_message_connu_avec_pieces_coute_une_seule_lecture(monkeypatch) -> None:
    base = BaseEnMemoire()
    relever(monkeypatch, CINQ_PIECES, base)
    relever(monkeypatch, CINQ_PIECES, base)

    assert base.lectures_de_pieces == 1


def test_deux_releves_concurrentes_du_meme_message_n_ecrivent_aucun_doublon(monkeypatch) -> None:
    base = BaseEnMemoire(echec_au_depot=2, pause_depot=0.05)
    with pytest.raises(PostgrestError):
        relever(monkeypatch, CINQ_PIECES, base)
    assert noms(base) == ["piece-1.pdf"]

    erreurs: list[BaseException] = []

    def tour(compte) -> None:
        try:
            ingestion.relever_compte(
                client_base=base, compte=compte, workspace_id="ws-1", dossiers=["INBOX"], clamav_hote="clamav", clamav_port=3310, taille_max_octets=10_000_000
            )
        except BaseException as erreur:  # noqa: BLE001
            erreurs.append(erreur)

    monkeypatch.setattr(ingestion, "_connecter", lambda _compte, _timeout: ImapFactice(CINQ_PIECES))
    fils = [threading.Thread(target=tour, args=(compte,)) for compte in (COMPTE, AUTRE_COMPTE)]
    for fil in fils:
        fil.start()
    for fil in fils:
        fil.join(timeout=30)

    assert erreurs == []
    assert noms(base) == [f"piece-{n}.pdf" for n in range(1, 6)]


def test_l_echec_d_une_piece_est_journalise_sans_nom_ni_contenu(monkeypatch) -> None:
    base = BaseEnMemoire(echec_au_depot=2)
    evenements: list[tuple[str, dict]] = []
    with pytest.raises(PostgrestError):
        relever(monkeypatch, CINQ_PIECES, base, journal=lambda evenement, **details: evenements.append((evenement, details)))

    echecs = [details for evenement, details in evenements if evenement == "piece_en_echec"]
    assert len(echecs) == 1
    echec = echecs[0]
    assert echec["rang"] == 2 and echec["restantes"] == 4 and echec["panne"] == "PostgrestError" and echec["postgrest_status"] == 502
    assert echec["message_id"] == "msg-1"
    texte = repr(echec)
    assert "piece-2" not in texte and ".pdf" not in texte and "%PDF" not in texte


def test_l_analyse_du_message_annonce_bien_cinq_pieces_distinctes() -> None:
    pieces = analyser(CINQ_PIECES).pieces
    assert [p.filename for p in pieces] == [f"piece-{n}.pdf" for n in range(1, 6)]
    assert len({p.sha256 for p in pieces}) == 5
