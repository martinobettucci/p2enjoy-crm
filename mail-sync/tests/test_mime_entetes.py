# @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 », tranche T1) — `analyser_entetes` lit les seuls en-têtes d'un message trop volumineux : jamais son corps, aucune pièce,
#           le fait « corps ignoré » et la taille annoncée portés par l'analyse
# @verifies docs/SPEC-mail-subsystem.md §38.5 (un message au-delà de la borne : ses en-têtes, jamais son corps), §15.3 (l'empreinte de repli) ; docs/JOURNAL.md décision 1107 (CLAUDE.md §18)

from __future__ import annotations

from datetime import datetime, timezone
from email.message import EmailMessage

from mail_sync.mime_analyse import FALLBACK_PREFIX, analyser, analyser_entetes

MIO = 1024 * 1024


def entetes(*, message_id: str | None = "<gros-1@exemple.test>", automatique: bool = False) -> bytes:
    lignes = [
        "From: Jeanne Dupont <Jeanne.Dupont@Exemple.TEST>",
        "To: c-abcd1234@crm.p2enjoy.test, autre@exemple.test",
        "Cc: copie@exemple.test",
        "Subject: Enregistrement de la réunion",
        "Date: Mon, 10 Aug 2026 12:00:00 +0000",
        "In-Reply-To: <parent@exemple.test>",
        "References: <racine@exemple.test> <parent@exemple.test>",
    ]
    if message_id is not None:
        lignes.append(f"Message-ID: {message_id}")
    if automatique:
        lignes.append("Auto-Submitted: auto-generated")
    lignes.append("MIME-Version: 1.0")
    lignes.append("Content-Type: multipart/mixed; boundary=frontiere")
    return ("\r\n".join(lignes) + "\r\n\r\n").encode("utf-8")


def test_les_en_tetes_sont_lus_comme_ceux_d_un_message_ordinaire() -> None:
    analyse = analyser_entetes(entetes(), taille_octets=45 * MIO)
    assert analyse.rfc822_message_id == "<gros-1@exemple.test>"
    assert analyse.from_address == "jeanne.dupont@exemple.test"
    assert analyse.from_name == "Jeanne Dupont"
    assert analyse.to_addresses == ["c-abcd1234@crm.p2enjoy.test", "autre@exemple.test"]
    assert analyse.cc_addresses == ["copie@exemple.test"]
    assert analyse.subject == "Enregistrement de la réunion"
    assert analyse.sent_at == datetime(2026, 8, 10, 12, 0, tzinfo=timezone.utc)
    assert analyse.in_reply_to == "<parent@exemple.test>"
    assert analyse.references == ["<racine@exemple.test>", "<parent@exemple.test>"]
    assert analyse.automatique is False
    assert analyse.identifiant_derive is False


def test_aucun_corps_aucune_piece_et_le_fait_nomme() -> None:
    analyse = analyser_entetes(entetes(), taille_octets=45 * MIO)
    assert analyse.body_text is None and analyse.body_html is None
    assert analyse.pieces == []
    assert analyse.corps_ignore == "too_large"
    assert analyse.taille_octets == 45 * MIO


def test_un_message_ordinaire_ne_porte_ni_corps_ignore_ni_taille() -> None:
    message = EmailMessage()
    message["From"] = "a@exemple.test"
    message["Message-ID"] = "<petit@exemple.test>"
    message.set_content("Bonjour.")
    analyse = analyser(message.as_bytes())
    assert analyse.corps_ignore is None and analyse.taille_octets is None


def test_le_corps_n_est_jamais_ouvert_meme_s_il_est_present_dans_les_octets_lus() -> None:
    corps = b"--frontiere\r\nContent-Type: text/plain\r\n\r\nSECRET-DU-CORPS\r\n--frontiere\r\nContent-Type: application/pdf\r\nContent-Disposition: attachment; filename=\"gros.pdf\"\r\n\r\n%PDF-1.7 contenu\r\n--frontiere--\r\n"
    analyse = analyser_entetes(entetes() + corps, taille_octets=45 * MIO)
    assert analyse.body_text is None and analyse.body_html is None
    assert analyse.pieces == []


def test_des_en_tetes_tronques_en_plein_milieu_se_lisent_quand_meme() -> None:
    coupe = entetes()[: len(entetes()) - 60]  # coupé dans « Content-Type » : ni ligne vide, ni fin d'en-tête
    analyse = analyser_entetes(coupe, taille_octets=45 * MIO)
    assert analyse.subject == "Enregistrement de la réunion"
    assert analyse.corps_ignore == "too_large"


def test_un_courriel_automatique_est_reconnu_par_ses_en_tetes() -> None:
    assert analyser_entetes(entetes(automatique=True), taille_octets=45 * MIO).automatique is True


def test_sans_message_id_l_empreinte_de_repli_est_stable_et_distingue_les_tailles() -> None:
    premiere = analyser_entetes(entetes(message_id=None), taille_octets=45 * MIO)
    seconde = analyser_entetes(entetes(message_id=None), taille_octets=45 * MIO)
    autre_taille = analyser_entetes(entetes(message_id=None), taille_octets=46 * MIO)
    assert premiere.identifiant_derive is True
    assert premiere.rfc822_message_id.startswith(FALLBACK_PREFIX)
    assert premiere.rfc822_message_id == seconde.rfc822_message_id  # deux dossiers voient le même message : la même empreinte
    assert premiere.rfc822_message_id != autre_taille.rfc822_message_id  # deux messages de même objet et de même date, de tailles différentes : deux empreintes
