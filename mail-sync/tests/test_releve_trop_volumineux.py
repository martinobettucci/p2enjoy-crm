# @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 », tranche T1) — la relève ne télécharge JAMAIS un message annoncé au-dessus de la borne : elle lit ses seuls en-têtes, l'enregistre
#           « trop volumineux » sans corps ni pièce, tient son UID pour relevé (la boucle de mémoire est rompue) ; les corps admis se lisent par lots bornés, un message de taille inconnue seul
# @verifies docs/SPEC-mail-subsystem.md §38.4 (les tailles d'abord, les corps par lots), §38.5 (en-têtes seuls, UID relevé, journal sans donnée sensible), §37 (les pièces d'un message ordinaire ne changent pas) ;
#           docs/JOURNAL.md décision 1107 ; CLAUDE.md §18 (le test échoue avant la correction), §20 (rien de sensible dans le journal)
#
# Le double d'IMAP REFUSE tout champ que la relève corrigée n'emploie pas (`RFC822`, `BODY[]`) : sur le code d'avant, c'est ce refus qui fait rougir ces scénarios. Les tailles ANNONCÉES sont des nombres que le test
# choisit : un message « de 45 Mio » n'a pas besoin d'exister pour prouver qu'il n'est pas téléchargé. Le plafond de mémoire réel est prouvé par l'E2E `e2e/mail/message-trop-volumineux.spec.ts`.

from __future__ import annotations

from email import policy
from email.message import EmailMessage

import pytest

from mail_sync import antivirus, ingestion
from mail_sync.lots import ENTETES_OCTETS_MAX, LOT_OCTETS_MAX
from mail_sync.postgrest import InboundCredentials, PostgrestError

MIO = 1024 * 1024
BORNE = 40 * MIO
COMPTE = InboundCredentials(account_id="acc-1", workspace_id="ws-1", host="imap.exemple", port=993, security="tls", username="boite@exemple", password="secret")
CHAMP_ENTETES = f"BODY.PEEK[HEADER]<0.{ENTETES_OCTETS_MAX}>"


def courrier(numero: int, *, piece: bytes | None = None, message_id: str | None = None) -> bytes:
    message = EmailMessage()
    message["From"] = "driss@exemple.test"
    message["To"] = "boite@exemple"
    message["Subject"] = f"Objet confidentiel {numero}"
    message["Message-ID"] = message_id or f"<m{numero}@exemple.test>"
    message.set_content(f"Corps confidentiel {numero}.")
    if piece is not None:
        message.add_attachment(piece, maintype="application", subtype="pdf", filename=f"piece-{numero}.pdf")
    return message.as_bytes(policy=policy.SMTP)  # des fins de ligne CRLF, comme un serveur réel : les en-têtes se terminent par une ligne vide CRLF


class ImapBorne:
    """Un IMAP à tailles annoncées librement choisies, qui note CE QU'ON LUI DEMANDE et refuse ce que la relève corrigée n'emploie pas."""

    def __init__(self, messages: dict[int, bytes], annoncees: dict[int, int | None] | None = None, entetes_vides: set[int] | None = None, panne_entetes: bool = False) -> None:
        self.messages = messages
        self.annoncees = {uid: len(brut) for uid, brut in messages.items()}
        self.annoncees.update(annoncees or {})
        self.entetes_vides = entetes_vides or set()
        self.panne_entetes = panne_entetes
        self.appels: list[tuple[str, tuple[int, ...]]] = []
        self.corps_lus: list[int] = []
        self.entetes_lus: list[int] = []

    def capabilities(self):
        return (b"IMAP4rev2", b"IDLE")

    def select_folder(self, _dossier, readonly=True):
        assert readonly is True, "la relève lit en lecture seule (EXAMINE) : aucun drapeau ne bouge"
        return {}

    def search(self, _criteres):
        return sorted(self.messages)

    def fetch(self, uids, champs):
        champs = list(champs)
        self.appels.append((champs[0], tuple(uids)))
        if champs == ["RFC822.SIZE"]:
            return {uid: {b"RFC822.SIZE": self.annoncees[uid], b"SEQ": 1} for uid in uids if self.annoncees.get(uid) is not None}
        if champs == ["BODY.PEEK[]"]:
            self.corps_lus.extend(uids)
            return {uid: {b"BODY[]": self.messages[uid], b"SEQ": 1} for uid in uids}
        if champs == [CHAMP_ENTETES]:
            if self.panne_entetes:
                raise OSError("connexion coupée")
            self.entetes_lus.extend(uids)
            rendus = {}
            for uid in uids:
                if uid in self.entetes_vides:
                    continue
                brut = self.messages[uid]
                rendus[uid] = {b"BODY[HEADER]<0>": brut[: brut.index(b"\r\n\r\n") + 4][:ENTETES_OCTETS_MAX], b"SEQ": 1}
            return rendus
        raise AssertionError(f"champ IMAP non prévu par la spécification (§38.4, §38.5) : {champs}")

    def logout(self):
        pass


class BaseEnMemoire:
    def __init__(self) -> None:
        self.analyses: list = []
        self.messages: dict[str, str] = {}
        self.pieces: list[dict] = []
        self.occurrences: list[dict] = []
        self.classements: list[str] = []
        self.progressions: list[dict] = []

    def adresses_de_service(self, _workspace_id):
        return frozenset()

    def lire_progression(self, _account_id):
        return 0, {}

    def enregistrer_progression(self, _account_id, sync_state):
        self.progressions.append(sync_state)

    def record_sync(self, _account_id):
        return "2026-12-01T00:00:00+00:00"

    def dossiers_a_renommer(self, _account_id):
        return []

    def messages_a_ranger(self, _account_id):
        return []

    def classer_automatiquement(self, message_id, _in_reply_to, _references):
        self.classements.append(message_id)
        return None

    def enregistrer_message(self, *, workspace_id, analyse):
        self.analyses.append(analyse)
        cle = (workspace_id, analyse.rfc822_message_id)
        if cle in self.messages:
            return self.messages[cle], False
        self.messages[cle] = f"msg-{len(self.messages) + 1}"
        return self.messages[cle], True

    def enregistrer_occurrence(self, **champs):
        self.occurrences.append(champs)
        return True

    def empreintes_des_pieces(self, message_id):
        return [piece["sha256"] for piece in self.pieces if piece["message_id"] == message_id]

    def deposer_objet(self, _chemin, _contenu, _mime):
        pass

    def enregistrer_piece(self, **champs):
        self.pieces.append(champs)


@pytest.fixture(autouse=True)
def antivirus_sain(monkeypatch):
    monkeypatch.setattr(antivirus, "analyser_contenu", lambda *_a, **_k: antivirus.VerdictAntivirus(statut=antivirus.CLEAN))


def relever(monkeypatch, imap, base, *, journal=None, borne=BORNE):
    monkeypatch.setattr(ingestion, "_connecter", lambda _compte, _timeout: imap)
    arguments = dict(
        client_base=base, compte=COMPTE, workspace_id="ws-1", dossiers=["INBOX"], clamav_hote="clamav", clamav_port=3310, taille_max_octets=10_000_000, taille_max_message_octets=borne
    )
    if journal is not None:
        arguments["journal"] = journal
    return ingestion.relever_compte(**arguments)


def test_un_message_annonce_au_dela_de_la_borne_n_est_jamais_telecharge_et_s_enregistre_trop_volumineux(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1)}, annoncees={1: 45 * MIO})
    base = BaseEnMemoire()

    resultat = relever(monkeypatch, imap, base)

    assert imap.corps_lus == []  # ni `RFC822`, ni `BODY[]` : le double les refuserait de toute façon
    assert imap.entetes_lus == [1]
    [analyse] = base.analyses
    assert analyse.corps_ignore == "too_large" and analyse.taille_octets == 45 * MIO
    assert analyse.body_text is None and analyse.body_html is None and analyse.pieces == []
    assert analyse.subject == "Objet confidentiel 1"  # les en-têtes sont là : le message se montre, il ne se perd pas
    assert base.pieces == [] and resultat.pieces == 0
    assert resultat.messages_vus == 1 and resultat.messages_nouveaux == 1 and resultat.messages_trop_volumineux == 1
    assert len(base.occurrences) == 1 and base.occurrences[0]["uid"] == 1  # l'occurrence est écrite : le message est dans son dossier
    assert base.classements == ["msg-1"]  # le classement par `In-Reply-To` et `References` se joue sur les en-têtes


def test_l_uid_du_message_trop_volumineux_entre_dans_la_progression_la_boucle_est_rompue(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1), 2: courrier(2)}, annoncees={2: 45 * MIO})
    base = BaseEnMemoire()

    relever(monkeypatch, imap, base)

    [progression] = base.progressions
    assert progression["INBOX"] == {"uid_min": 1, "uid_max": 2}  # l'UID 2 est tenu pour relevé : le tour suivant ne le redemande pas


def test_un_message_sous_la_borne_s_analyse_comme_avant_pieces_comprises(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1, piece=b"%PDF-1.7 " + b"x" * 5000)})
    base = BaseEnMemoire()

    resultat = relever(monkeypatch, imap, base)

    [analyse] = base.analyses
    assert analyse.corps_ignore is None and analyse.taille_octets is None
    assert (analyse.body_text or "").strip() == "Corps confidentiel 1."
    assert resultat.pieces == 1 and len(base.pieces) == 1
    assert imap.entetes_lus == []


def test_un_tour_mixte_garde_l_ordre_et_ne_lit_les_en_tetes_que_du_message_au_dela(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1), 2: courrier(2), 3: courrier(3), 4: courrier(4)}, annoncees={3: BORNE + 1})
    base = BaseEnMemoire()

    resultat = relever(monkeypatch, imap, base)

    assert [a.subject for a in base.analyses] == [f"Objet confidentiel {n}" for n in (1, 2, 3, 4)]
    assert imap.corps_lus == [1, 2, 4] and imap.entetes_lus == [3]
    assert resultat.messages_vus == 4
    assert [a.corps_ignore for a in base.analyses] == [None, None, "too_large", None]


def test_les_tailles_se_lisent_avant_tout_corps_et_jamais_un_corps_est_demande_en_un_seul_champ_global(monkeypatch) -> None:
    imap = ImapBorne({n: courrier(n) for n in range(1, 6)})
    relever(monkeypatch, imap, BaseEnMemoire())

    assert imap.appels[0] == ("RFC822.SIZE", (1, 2, 3, 4, 5))
    assert all(champ in ("RFC822.SIZE", "BODY.PEEK[]", CHAMP_ENTETES) for champ, _ in imap.appels)


def test_les_corps_admis_se_lisent_par_lots_dont_la_somme_annoncee_est_bornee(monkeypatch) -> None:
    # douze messages de 3 Mio annoncés : un lot en tient deux (6 Mio ; un troisième ferait 9 Mio > 8 Mio)
    imap = ImapBorne({n: courrier(n) for n in range(1, 13)}, annoncees={n: 3 * MIO for n in range(1, 13)})
    relever(monkeypatch, imap, BaseEnMemoire())

    lots = [uids for champ, uids in imap.appels if champ == "BODY.PEEK[]"]
    assert [uid for lot in lots for uid in lot] == list(range(1, 13))
    assert all(len(lot) * 3 * MIO <= LOT_OCTETS_MAX for lot in lots), lots
    assert len(lots) == 6


def test_un_message_de_taille_inconnue_se_lit_seul_et_s_analyse(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1), 2: courrier(2), 3: courrier(3)}, annoncees={2: None})
    base = BaseEnMemoire()

    relever(monkeypatch, imap, base)

    lots = [uids for champ, uids in imap.appels if champ == "BODY.PEEK[]"]
    assert (2,) in lots  # lu seul
    assert [a.corps_ignore for a in base.analyses] == [None, None, None]
    assert len(base.analyses) == 3


def test_le_journal_nomme_le_message_et_les_tailles_jamais_une_adresse_ni_un_objet(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1)}, annoncees={1: 45 * MIO})
    evenements: list[tuple[str, dict]] = []

    relever(monkeypatch, imap, BaseEnMemoire(), journal=lambda evenement, **details: evenements.append((evenement, details)))

    [(evenement, details)] = [e for e in evenements if e[0] == "message_too_large"]
    assert details == {"message_id": "msg-1", "taille_mio": 45.0, "limite_mio": 40}
    assert "exemple" not in str(details) and "confidentiel" not in str(details).lower()


def test_une_lecture_d_en_tetes_vide_ne_fait_pas_avancer_l_uid_et_n_enregistre_rien(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1), 2: courrier(2)}, annoncees={2: 45 * MIO}, entetes_vides={2})
    base = BaseEnMemoire()

    relever(monkeypatch, imap, base)

    assert [a.subject for a in base.analyses] == ["Objet confidentiel 1"]  # le message 2 n'est pas enregistré
    assert base.progressions == [{"INBOX": {"uid_min": 1, "uid_max": 1}}]  # et son UID n'est pas tenu pour relevé : le tour suivant réessaie


def test_une_panne_de_lecture_des_en_tetes_remonte_et_n_ecrit_aucune_progression(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1)}, annoncees={1: 45 * MIO}, panne_entetes=True)
    base = BaseEnMemoire()

    with pytest.raises(OSError):
        relever(monkeypatch, imap, base)

    assert base.progressions == [] and base.analyses == []


def test_un_message_trop_volumineux_deja_connu_n_est_pas_reenregistre(monkeypatch) -> None:
    # le même message vu dans un second dossier : la base le connaît (`cree` faux), seule l'occurrence s'ajoute, rien n'est classé deux fois
    imap = ImapBorne({1: courrier(1, message_id="<meme@exemple.test>")}, annoncees={1: 45 * MIO})
    base = BaseEnMemoire()
    base.messages[("ws-1", "<meme@exemple.test>")] = "msg-existant"

    resultat = relever(monkeypatch, imap, base)

    assert resultat.messages_nouveaux == 0 and base.classements == []
    assert len(base.occurrences) == 1 and base.occurrences[0]["message_id"] == "msg-existant"


def test_un_echec_de_la_base_pendant_l_enregistrement_ne_fait_pas_avancer_la_progression(monkeypatch) -> None:
    imap = ImapBorne({1: courrier(1)}, annoncees={1: 45 * MIO})
    base = BaseEnMemoire()

    def echoue(**_champs):
        raise PostgrestError(502)

    base.enregistrer_message = echoue  # type: ignore[method-assign]

    with pytest.raises(PostgrestError):
        relever(monkeypatch, imap, base)

    assert base.progressions == []
