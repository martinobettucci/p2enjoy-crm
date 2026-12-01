# @verifies CRM-051 (docs/BACKLOG.md), docs/SPEC-mail-subsystem.md §12.5 — JSONL UTC et liste
# blanche des métadonnées ; la portée couvre tous les cas de ce fichier.
# @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — l'événement `message_too_large` sort avec `message_id`, `taille_mio` et `limite_mio` — jamais une adresse, un objet ni un dossier
#           (docs/SPEC-mail-subsystem.md §38.5 ; docs/JOURNAL.md décision 1107 ; le formateur n'écrit que `SAFE_FIELDS`, INC-399)
# @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — l'événement `piece_en_echec` sort avec `message_id`, `rang` et `restantes` (docs/SPEC-mail-subsystem.md §37.5)

from __future__ import annotations

import json
import logging

from mail_sync.structured_logging import JsonFormatter


def test_formateur_json_emet_les_champs_surs_et_ignore_les_autres() -> None:
    record = logging.LogRecord(
        name="mail-sync",
        level=logging.INFO,
        pathname=__file__,
        lineno=1,
        msg="message ignored when event exists",
        args=(),
        exc_info=None,
    )
    record.created = 0
    record.event = "request_completed"
    record.correlation_id = "correlation-1"
    record.method = "GET"
    record.path = "/health/live"
    record.status_code = 200
    record.authorization = "Bearer secret"
    record.body = "private body"

    payload = json.loads(JsonFormatter().format(record))

    assert payload == {
        "timestamp": "1970-01-01T00:00:00.000Z",
        "level": "INFO",
        "service": "mail-sync",
        "event": "request_completed",
        "correlation_id": "correlation-1",
        "method": "GET",
        "path": "/health/live",
        "status_code": 200,
    }


def test_formateur_convertit_un_log_runtime_en_evenement_json() -> None:
    record = logging.LogRecord(
        name="uvicorn.error",
        level=logging.INFO,
        pathname=__file__,
        lineno=1,
        msg="Application startup complete.",
        args=(),
        exc_info=None,
    )

    payload = json.loads(JsonFormatter().format(record))

    assert payload["event"] == "Application startup complete."
    assert payload["level"] == "INFO"


def test_l_echec_d_une_piece_sort_avec_son_message_son_rang_et_ce_qui_reste_mais_jamais_un_nom() -> None:
    """INC-383 (§37.5) : `piece_en_echec` se lit dans le journal — le message, le rang, ce qu'il reste, la cause ; le nom du fichier, lui, n'est pas un champ sûr."""

    from mail_sync.structured_logging import log_event

    registre = logging.getLogger("test-piece-en-echec")
    registre.handlers.clear()
    capturees: list[str] = []

    class Capteur(logging.Handler):
        def emit(self, record: logging.LogRecord) -> None:
            capturees.append(JsonFormatter().format(record))

    registre.addHandler(Capteur())
    registre.setLevel(logging.WARNING)
    log_event(
        registre,
        logging.WARNING,
        "piece_en_echec",
        message_id="5eed0000-0000-4000-8000-0000000000aa",
        rang=2,
        restantes=4,
        panne="PostgrestError",
        postgrest_status=502,
        nom_du_fichier="plan-signe.pdf",
    )

    ligne = json.loads(capturees[0])
    assert (ligne["message_id"], ligne["rang"], ligne["restantes"], ligne["panne"], ligne["postgrest_status"]) == ("5eed0000-0000-4000-8000-0000000000aa", 2, 4, "PostgrestError", 502)
    assert "nom_du_fichier" not in ligne and "plan-signe" not in capturees[0]


def test_un_message_trop_volumineux_sort_avec_son_message_et_ses_deux_tailles_mais_jamais_une_adresse_ni_un_objet() -> None:
    """INC-393 (§38.5) : `message_too_large` se lit dans le journal avec le message en base et les tailles en Mio — des nombres et un UUID interne ; l'objet, l'expéditeur et le dossier ne sont pas des champs sûrs.

    LE FORMATEUR N'ÉCRIT QUE `SAFE_FIELDS` : une clé passée à `log_event` qui n'y figure pas est SILENCIEUSEMENT perdue (INC-399). Cette preuve lit la ligne qui SORT, non l'appel qui la demande.
    """

    from mail_sync.structured_logging import log_event

    registre = logging.getLogger("test-message-too-large")
    registre.handlers.clear()
    capturees: list[str] = []

    class Capteur(logging.Handler):
        def emit(self, record: logging.LogRecord) -> None:
            capturees.append(JsonFormatter().format(record))

    registre.addHandler(Capteur())
    registre.setLevel(logging.WARNING)
    log_event(
        registre,
        logging.WARNING,
        "message_too_large",
        message_id="5eed0000-0000-4000-8000-0000000000bb",
        taille_mio=45.0,
        limite_mio=40,
        subject="Export complet de la boîte",
        from_address="archives@exemple.test",
        folder="INBOX",
    )

    ligne = json.loads(capturees[0])
    assert (ligne["event"], ligne["message_id"], ligne["taille_mio"], ligne["limite_mio"]) == ("message_too_large", "5eed0000-0000-4000-8000-0000000000bb", 45.0, 40)
    for interdit in ("subject", "from_address", "folder", "Export complet", "archives@exemple.test", "INBOX"):
        assert interdit not in capturees[0], interdit
