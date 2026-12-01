# @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : la route `/poll` passe la borne d'un message à la relève (docs/SPEC-mail-subsystem.md §38.3 ; décision 1107)
# @spec CRM-158 (docs/BACKLOG.md) — la route d'envoi appelle `executer_passe`, la passe de la boucle d'envoi
#       (docs/SPEC-mail-subsystem.md §34.4, décision 954)
# @spec CRM-138 (docs/BACKLOG.md) — tranche T2 : la route interne des déplacements vers la corbeille (docs/SPEC-mail-subsystem.md §29.5)
# @spec CRM-136 (docs/BACKLOG.md) — tranche T2 : la réponse du test d'une boîte entrante porte `folder_names`
#       (docs/SPEC-mail-subsystem.md §25.3)
# @spec CRM-069 (docs/BACKLOG.md) — tranche T6 : la relève rend les courriels automatiques écartés (`messages_skipped`,
#       docs/SPEC-etiquettes-digest.md §5.3 bis)
# @spec CRM-069 (docs/BACKLOG.md) — tranche T4 : le digest sans affaire — aucun `Reply-To`, le jeton `{site}` remplacé par `SITE_URL`
#       (docs/SPEC-etiquettes-digest.md §5.3, décision 772)
# @spec CRM-143 (docs/BACKLOG.md) — tranche T2 : la route interne de la reprise des pièces non analysées
#       (docs/SPEC-pieces-jointes.md §17.5, décision 892)
# @spec CRM-051 (docs/BACKLOG.md), docs/SPEC-mail-subsystem.md §12.3 et §12.5 — santé, API
# @spec CRM-058 (docs/BACKLOG.md) — tranche 2 : antivirus des pièces envoyées et purge des dépôts abandonnés —
#       docs/SPEC-mail-subsystem.md §19 bis.2 points 6 et 8
# interne, autorisation backend, corrélation et bornes ; la portée couvre toutes les routes.
# @spec CRM-074 (docs/BACKLOG.md) — tranche T2 : la route interne qui extrait un lot de textes de pièces jointes
#       (docs/SPEC-pieces-jointes.md §4.1)

from __future__ import annotations

import hmac
import logging
import re
from uuid import UUID, uuid4

from fastapi import Depends, FastAPI, HTTPException, Query, Request, status
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field

from mail_sync import __version__
from mail_sync.config import Settings
from mail_sync.envoi import RETENUE_MAX_SECONDES, RetenueEnvoi, executer_passe
from mail_sync.extraction import traiter_lot
from mail_sync.reprise import reprendre_lot
from mail_sync import antivirus
from mail_sync.imap_probe import probe_inbound_account
from mail_sync.postgrest import PANNE_DE_DEPOT, PostgrestClient, PostgrestError
from mail_sync.ingestion import relever_compte
from mail_sync.smtp_probe import probe_outbound_identity
from mail_sync.state import RuntimeState, StateStore
from mail_sync.structured_logging import log_event


MAX_BODY_BYTES = 1_024
REQUEST_ID_PATTERN = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._:-]{0,63}$")
WORKER_WAITING = "waiting_for_configuration"


class StrictModel(BaseModel):
    model_config = ConfigDict(extra="forbid")


class HealthResponse(StrictModel):
    status: str


class WorkerResponse(StrictModel):
    state: str


class StatusResponse(StrictModel):
    service: str
    version: str
    profile: str
    schema_version: int
    boot_count: int
    boot_id: UUID
    workers: dict[str, WorkerResponse]


class CheckpointRequest(StrictModel):
    checkpoint: UUID


class ConnectionTestResponse(StrictModel):
    """Verdict rendu à l'appelant — le MÊME que celui écrit en base.

    `error` porte l'un des six codes du §13.7, jamais la phrase du serveur distant. `folders` dit
    combien de dossiers `LIST` a rendus : une session qui s'ouvre puis ne sait rien lister n'est
    pas une session utilisable, et le nombre est ce qui distingue les deux.
    """

    account_id: UUID
    status: str
    error: str | None
    folders: int
    checked_at: str
    #: `CRM-136` (§25.3) : les dossiers sélectionnables d'une boîte ENTRANTE ; absents (`null`) pour une identité sortante.
    folder_names: list[str] | None = None


class EnvoiResponse(StrictModel):
    """Ce qu'une passe du worker d'envoi a produit — des faits comptables, jamais un destinataire.

    `reserved` peut dépasser `sent + failed` : un envoi réservé dont le worker meurt reste
    `sending`, et c'est ce que `CRM-059` devra reprendre. Le compte le dit plutôt que de l'arrondir.
    """

    reserved: int
    sent: int
    failed: int
    #: Reprogrammés après une PANNE — ni partis, ni perdus (`CRM-059` §20.3).
    rescheduled: int = 0
    #: Orphelins repris d'un worker mort (§20.4).
    orphans: int = 0


class CorbeilleResponse(StrictModel):
    """Ce qu'un lot de déplacements vers la corbeille a produit (`CRM-138` §29.5) — des comptes, jamais un nom de boîte."""

    done: int
    failed: int
    retried: int


class RepriseResponse(StrictModel):
    """Ce qu'un lot de reprise a produit (`CRM-143` §17.5) — des comptes, jamais un nom de fichier."""

    scanned: int
    clean: int
    infected: int
    remaining: int
    scanner_unavailable: bool


class ExtractionResponse(StrictModel):
    """Ce qu'un lot d'extraction a produit (`CRM-074` §4.1) — des comptes, jamais un texte ni un nom de fichier."""

    claimed: int
    extracted: int
    empty: int
    unsupported: int
    failed: int
    #: Rendues à extraire après une panne passagère, sous bail.
    retried: int


class ReleveResponse(StrictModel):
    """Ce qu'une relève a produit, en faits comptables — jamais un contenu de message."""

    account_id: UUID
    folders: int
    messages_seen: int
    messages_new: int
    messages_classified: int
    occurrences: int
    attachments: int
    attachments_infected: int
    filed: int
    filed_retried: int
    renamed: int
    #: `CRM-069` T6 (docs/SPEC-etiquettes-digest.md §5.3 bis) : les courriels automatiques du CRM relevés et écartés.
    messages_skipped: int = 0
    #: `INC-393` (docs/SPEC-mail-subsystem.md §38.5) : les messages annoncés au-dessus de `MAIL_MAX_MESSAGE_MB`, enregistrés sur leurs seuls en-têtes.
    messages_too_large: int = 0


class RetenueResponse(StrictModel):
    """`CRM-158` §34.7 bis : les secondes de retenue de la boucle d'envoi qui restent — zéro quand elle est libre."""

    held_seconds: float


class PanneDepotRequest(StrictModel):
    """`INC-383` §37 : le dépôt qui échoue est celui qui suit `after` dépôts réussis."""

    after: int = Field(ge=0, le=100)


class PanneDepotResponse(StrictModel):
    armed: bool
    after: int | None


class CheckpointResponse(StrictModel):
    checkpoint: UUID | None


def _request_id(request: Request) -> str:
    candidate = request.headers.get("x-request-id", "")
    if REQUEST_ID_PATTERN.fullmatch(candidate):
        return candidate
    return str(uuid4())


def _bearer_is_valid(request: Request) -> bool:
    authorization = request.headers.get("authorization", "")
    scheme, separator, credentials = authorization.partition(" ")
    if separator != " " or scheme.lower() != "bearer" or not credentials or " " in credentials:
        return False
    expected = request.app.state.settings.MAIL_SYNC_INTERNAL_TOKEN.get_secret_value()
    return hmac.compare_digest(credentials, expected)


def require_internal_token(request: Request) -> None:
    if not _bearer_is_valid(request):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentification requise",
            headers={"WWW-Authenticate": "Bearer"},
        )


def require_dev_internal_token(request: Request) -> None:
    if request.app.state.settings.P2ENJOY_ENV_PROFILE != "dev":
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Not Found")
    require_internal_token(request)


def _status_response(state: RuntimeState, settings: Settings) -> StatusResponse:
    return StatusResponse(
        service="mail-sync",
        version=__version__,
        profile=settings.P2ENJOY_ENV_PROFILE,
        schema_version=state.schema_version,
        boot_count=state.boot_count,
        boot_id=state.boot_id,
        workers={
            "imap": WorkerResponse(state=WORKER_WAITING),
            "smtp": WorkerResponse(state=WORKER_WAITING),
        },
    )


def create_app(
    settings: Settings,
    store: StateStore | None = None,
    logger: logging.Logger | None = None,
    retenue: RetenueEnvoi | None = None,
) -> FastAPI:
    state_store = store or StateStore(settings.MAIL_SYNC_STATE_PATH)
    app_logger = logger or logging.getLogger("mail-sync")

    # §12.3 : le service n'ouvre aucune ressource asynchrone, donc aucun lifespan applicatif
    # artificiel. L'état est ouvert ici, synchroniquement, avant que Uvicorn n'écoute : soit la
    # readiness est vraie, soit l'application n'a jamais été construite.
    state = state_store.start()
    log_event(
        app_logger,
        logging.INFO,
        "service_started",
        boot_id=str(state.boot_id),
        boot_count=state.boot_count,
    )

    application = FastAPI(
        title="P2Enjoy mail-sync internal API",
        version=__version__,
        docs_url=None,
        redoc_url=None,
        openapi_url=None,
    )
    application.state.settings = settings
    application.state.store = state_store
    # `CRM-158` §34.7 bis : la retenue partagée avec la boucle d'envoi de `__main__` ; une retenue neuve pour une preuve.
    application.state.retenue_envoi = retenue or RetenueEnvoi()

    @application.middleware("http")
    async def security_and_observability(request: Request, call_next):  # type: ignore[no-untyped-def]
        correlation_id = _request_id(request)
        raw_length = request.headers.get("content-length")
        if raw_length is not None:
            try:
                content_length = int(raw_length)
            except ValueError:
                response = JSONResponse(status_code=400, content={"detail": "Requête invalide"})
            else:
                if content_length < 0:
                    response = JSONResponse(status_code=400, content={"detail": "Requête invalide"})
                elif content_length > MAX_BODY_BYTES:
                    response = JSONResponse(status_code=413, content={"detail": "Corps trop volumineux"})
                else:
                    response = await call_next(request)
        else:
            response = await call_next(request)

        response.headers["X-Request-ID"] = correlation_id
        response.headers["Cache-Control"] = "no-store"
        response.headers["X-Content-Type-Options"] = "nosniff"
        log_event(
            app_logger,
            logging.INFO,
            "request_completed",
            correlation_id=correlation_id,
            method=request.method,
            path=request.url.path,
            status_code=response.status_code,
        )
        return response

    @application.get("/health/live", response_model=HealthResponse)
    async def live() -> HealthResponse:
        return HealthResponse(status="alive")

    @application.get("/health/ready", response_model=HealthResponse)
    async def ready() -> HealthResponse:
        return HealthResponse(status="ready")

    @application.get(
        "/internal/v1/status",
        response_model=StatusResponse,
        dependencies=[Depends(require_internal_token)],
    )
    async def internal_status(request: Request) -> StatusResponse:
        return _status_response(request.app.state.store.read(), request.app.state.settings)

    # =========================================================================================
    # CRM-052 — le test de connexion d'un compte entrant
    # =========================================================================================
    #
    # LA ROUTE EST `def` ET NON `async def`, DÉLIBÉRÉMENT. Elle enchaîne trois entrées/sorties
    # bloquantes — lecture PostgREST, session IMAP, écriture PostgREST — et FastAPI exécute une
    # route synchrone dans un fil séparé. Écrite `async`, elle gèlerait la boucle d'événements
    # pendant tout le test, donc les sondes de santé du §12.3.
    #
    # AUCUN IDENTIFIANT NE SORT DANS LES JOURNAUX (§8) : le service journalise l'identifiant du
    # compte et le code, jamais le nom d'utilisateur, jamais l'hôte, jamais le texte du serveur.
    @application.post(
        "/internal/v1/inbound-accounts/{account_id}/test",
        response_model=ConnectionTestResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def test_inbound_account(request: Request, account_id: UUID) -> ConnectionTestResponse:
        settings_courants: Settings = request.app.state.settings
        client = PostgrestClient(
            settings_courants.SUPABASE_URL,
            settings_courants.SERVICE_ROLE_KEY.get_secret_value(),
        )

        try:
            identifiants = client.read_credentials(str(account_id))
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "inbound_account_lookup_failed",
                account_id=str(account_id),
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None

        # « Ce compte n'existe pas » est une réponse, pas une panne — et un 404 la dit sans
        # révéler si l'identifiant a jamais existé.
        if identifiants is None:
            raise HTTPException(status_code=404, detail="Not Found")

        # Un compte sans secret ne peut pas être éprouvé. Le cas ne devrait pas exister — la
        # fonction d'écriture refuse un compte neuf sans mot de passe —, et le taire ferait
        # rendre `auth_failed` pour une cause qui n'est pas celle-là.
        if identifiants.password is None:
            raise HTTPException(status_code=409, detail="Secret absent")

        verdict = probe_inbound_account(
            host=identifiants.host,
            port=identifiants.port,
            security=identifiants.security,
            username=identifiants.username,
            password=identifiants.password,
            timeout=settings_courants.MAIL_SYNC_IMAP_TIMEOUT_SECONDS,
        )
        etat = "ok" if verdict.ok else "error"

        try:
            horodatage = client.record_check(str(account_id), etat, verdict.error)
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "inbound_account_record_failed",
                account_id=str(account_id),
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None

        log_event(
            app_logger,
            logging.INFO,
            "inbound_account_checked",
            account_id=str(account_id),
            status=etat,
            error=verdict.error,
        )
        return ConnectionTestResponse(
            account_id=account_id,
            status=etat,
            error=verdict.error,
            folders=verdict.folders,
            checked_at=str(horodatage),
            folder_names=list(verdict.folder_names),
        )

    # =========================================================================================
    # CRM-053 — le test de connexion d'une identité sortante
    # =========================================================================================
    #
    # Même forme que la route entrante, et même motif pour le `def` : trois entrées/sorties
    # bloquantes. Le DÉLAI, lui, est propre au SMTP — trente secondes, parce que le serveur
    # applique un délai de pénalité de dix secondes sur un échec d'authentification, et qu'un
    # réglage plus court rapporterait un mot de passe faux comme un `timeout` (décision 318).
    @application.post(
        "/internal/v1/outbound-identities/{identity_id}/test",
        response_model=ConnectionTestResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def test_outbound_identity(request: Request, identity_id: UUID) -> ConnectionTestResponse:
        settings_courants: Settings = request.app.state.settings
        client = PostgrestClient(
            settings_courants.SUPABASE_URL,
            settings_courants.SERVICE_ROLE_KEY.get_secret_value(),
        )

        try:
            identifiants = client.read_outbound_credentials(str(identity_id))
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "outbound_identity_lookup_failed",
                identity_id=str(identity_id),
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None

        if identifiants is None:
            raise HTTPException(status_code=404, detail="Not Found")
        if identifiants.password is None:
            raise HTTPException(status_code=409, detail="Secret absent")

        verdict = probe_outbound_identity(
            host=identifiants.host,
            port=identifiants.port,
            security=identifiants.security,
            username=identifiants.username,
            password=identifiants.password,
            timeout=settings_courants.MAIL_SYNC_SMTP_TIMEOUT_SECONDS,
        )
        etat = "ok" if verdict.ok else "error"

        try:
            horodatage = client.record_outbound_check(str(identity_id), etat, verdict.error)
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "outbound_identity_record_failed",
                identity_id=str(identity_id),
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None

        log_event(
            app_logger,
            logging.INFO,
            "outbound_identity_checked",
            identity_id=str(identity_id),
            status=etat,
            error=verdict.error,
        )
        return ConnectionTestResponse(
            account_id=identity_id,
            status=etat,
            error=verdict.error,
            folders=verdict.folders,
            checked_at=str(horodatage),
        )

    # =========================================================================================
    # CRM-054 — la relève d'un compte
    # =========================================================================================
    #
    # LA RELÈVE EST EXPLICITE, ET C'EST UN CHOIX ASSUMÉ pour cette unité : elle est déclenchée par
    # l'API interne, ce qui la rend observable et rejouable. La veille permanente — IDLE, mesuré
    # disponible APRÈS authentification (§15.1) — et la reprise appartiennent à `CRM-059`, qui
    # porte la résilience et la supervision.
    #
    # ELLE EST IDEMPOTENTE : le dédoublonnage est tenu par la base, et rejouer une relève n'ajoute
    # aucun message. C'est ce qui permet à la preuve de tourner deux fois sans nettoyage.
    @application.post(
        "/internal/v1/inbound-accounts/{account_id}/poll",
        response_model=ReleveResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def poll_inbound_account(request: Request, account_id: UUID) -> ReleveResponse:
        settings_courants: Settings = request.app.state.settings
        client = PostgrestClient(
            settings_courants.SUPABASE_URL,
            settings_courants.SERVICE_ROLE_KEY.get_secret_value(),
            timeout=60.0,
        )

        try:
            compte = client.read_credentials(str(account_id))
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "inbound_poll_lookup_failed",
                account_id=str(account_id),
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None

        if compte is None:
            raise HTTPException(status_code=404, detail="Not Found")
        if compte.password is None:
            raise HTTPException(status_code=409, detail="Secret absent")

        dossiers = client.lire_dossiers_surveilles(str(account_id))

        try:
            resultat = relever_compte(
                journal=lambda evenement, **details: log_event(
                    app_logger, logging.WARNING, evenement, **details
                ),
                client_base=client,
                compte=compte,
                workspace_id=compte.workspace_id,
                dossiers=dossiers,
                clamav_hote=settings_courants.CLAMAV_HOST,
                clamav_port=settings_courants.CLAMAV_PORT,
                taille_max_octets=settings_courants.MAIL_MAX_ATTACHMENT_MB * 1024 * 1024,
                taille_max_message_octets=settings_courants.MAIL_MAX_MESSAGE_MB * 1024 * 1024,
                timeout=settings_courants.MAIL_SYNC_IMAP_TIMEOUT_SECONDS,
            )
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "inbound_poll_write_failed",
                account_id=str(account_id),
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None
        except Exception:  # noqa: BLE001
            # UNE RELÈVE QUI ÉCHOUE NE MENT PAS : elle rend 502, et le journal porte le type de la
            # panne sans son texte — celui-ci peut contenir un identifiant de connexion.
            log_event(
                app_logger,
                logging.ERROR,
                "inbound_poll_failed",
                account_id=str(account_id),
            )
            raise HTTPException(status_code=502, detail="Relève impossible") from None

        log_event(
            app_logger,
            logging.INFO,
            "inbound_account_polled",
            account_id=str(account_id),
            messages_new=resultat.messages_nouveaux,
            attachments_infected=resultat.pieces_infectees,
            filed=resultat.dossiers_crees,
            filed_retried=resultat.rangements_repris,
            renamed=resultat.dossiers_renommes,
            messages_skipped=resultat.messages_ecartes,
            messages_too_large=resultat.messages_trop_volumineux,
        )
        return ReleveResponse(
            account_id=account_id,
            folders=resultat.dossiers,
            messages_seen=resultat.messages_vus,
            messages_new=resultat.messages_nouveaux,
            messages_classified=resultat.messages_classes,
            occurrences=resultat.occurrences,
            attachments=resultat.pieces,
            attachments_infected=resultat.pieces_infectees,
            filed=resultat.dossiers_crees,
            filed_retried=resultat.rangements_repris,
            renamed=resultat.dossiers_renommes,
            messages_skipped=resultat.messages_ecartes,
            messages_too_large=resultat.messages_trop_volumineux,
        )

    # --- Envoi sortant — `CRM-058` ------------------------------------------------------------
    #
    # ELLE ÉTAIT DÉCLENCHÉE SEULEMENT, et rien ne la déclenchait en production : `CRM-059` n'a cadencé que la relève.
    # *Révisé par `CRM-158` (§34, décision 954)* : la boucle d'envoi (`PiloteEnvoi`, `__main__`) fait la même passe toutes
    # les trente secondes ; la route reste, observable et rejouable — ce qu'une preuve peut mesurer.
    #
    # ELLE EST IDEMPOTENTE PAR CONSTRUCTION : la réservation `sending` est faite par la BASE dans
    # la même instruction que la lecture, si bien qu'une seconde passe ne reprend pas un envoi en
    # cours. Un envoi déjà `sent` n'est pas archivé deux fois.
    @application.post(
        "/internal/v1/outbox/flush",
        response_model=EnvoiResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def flush_outbox(request: Request, limit: int = 10) -> EnvoiResponse:
        # `CRM-158` (§34.4) : la MÊME passe que la boucle d'envoi — orphelins, réservation, envois, purge des dépôts
        # abandonnés, ligne `outbox_flushed`. La route reste pour les preuves et pour un exploitant pressé.
        try:
            resultat = executer_passe(request.app.state.settings, app_logger, limite=limit)
        except PostgrestError as erreur:
            log_event(
                app_logger,
                logging.ERROR,
                "outbox_flush_failed",
                postgrest_status=erreur.status_code,
            )
            raise HTTPException(status_code=502, detail="Base indisponible") from None

        return EnvoiResponse(
            reserved=resultat.reserves,
            sent=resultat.envoyes,
            failed=resultat.echoues,
            rescheduled=resultat.reprogrammes,
            orphans=resultat.orphelins,
        )

    # L'EXTRACTION D'UN LOT, DÉCLENCHÉE (`CRM-074` §4.1). La boucle du service fait la même chose toutes les trente
    # secondes ; la route rend le lot observable et rejouable, ce qu'une preuve mesure. Les deux prennent par la base, avec
    # bail : elles ne traitent jamais la même pièce.
    @application.post(
        "/internal/v1/attachments/extract",
        response_model=ExtractionResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def extract_attachment_texts(request: Request, limit: int = 10) -> ExtractionResponse:
        settings_courants: Settings = request.app.state.settings
        client = PostgrestClient(
            settings_courants.SUPABASE_URL,
            settings_courants.SERVICE_ROLE_KEY.get_secret_value(),
            timeout=60.0,
        )
        try:
            bilan = traiter_lot(
                client,
                limite=max(1, min(limit, 50)),
                journal=lambda evenement, **details: log_event(app_logger, logging.INFO, evenement, **details),
            )
        except PostgrestError as erreur:
            log_event(app_logger, logging.ERROR, "attachment_texts_failed", postgrest_status=erreur.status_code)
            raise HTTPException(status_code=502, detail="Base indisponible") from None
        return ExtractionResponse(
            claimed=bilan.prises,
            extracted=bilan.extraites,
            empty=bilan.vides,
            unsupported=bilan.non_reconnues,
            failed=bilan.echouees,
            retried=bilan.reprises,
        )

    # --- La reprise des pièces non analysées — `CRM-143` (docs/SPEC-pieces-jointes.md §17.5) --------------------------
    #
    # Le même lot que la boucle du service, à la demande : c'est le chemin des preuves, et celui d'un exploitant qui ne
    # veut pas attendre le quart d'heure.
    @application.post(
        "/internal/v1/attachments/rescan",
        response_model=RepriseResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def rescan_attachments(request: Request, limit: int = 20) -> RepriseResponse:
        settings_courants: Settings = request.app.state.settings
        client = PostgrestClient(
            settings_courants.SUPABASE_URL,
            settings_courants.SERVICE_ROLE_KEY.get_secret_value(),
            timeout=60.0,
        )
        try:
            bilan = reprendre_lot(
                client,
                analyser=lambda contenu: antivirus.analyser_contenu(
                    contenu,
                    hote=settings_courants.CLAMAV_HOST,
                    port=settings_courants.CLAMAV_PORT,
                    timeout=settings_courants.MAIL_SYNC_IMAP_TIMEOUT_SECONDS,
                ),
                journal=lambda evenement, **details: log_event(app_logger, logging.WARNING, evenement, **details),
                limite=max(1, min(limit, 100)),
            )
        except PostgrestError as erreur:
            log_event(app_logger, logging.ERROR, "reprise_antivirus_echouee", postgrest_status=erreur.status_code)
            raise HTTPException(status_code=502, detail="Base indisponible") from None
        return RepriseResponse(
            scanned=bilan.analysees,
            clean=bilan.saines,
            infected=bilan.infectees,
            remaining=bilan.restees,
            scanner_unavailable=bilan.antivirus_muet,
        )

    # --- La corbeille des messages — `CRM-138` (docs/SPEC-mail-subsystem.md §29.5) ---------------------------------------
    #
    # Le même lot que le pilote, à la demande : le chemin des preuves `mail`, et celui d'un exploitant pressé.
    @application.post(
        "/internal/v1/trash-moves/flush",
        response_model=CorbeilleResponse,
        dependencies=[Depends(require_internal_token)],
    )
    def flush_trash_moves(request: Request, limit: int = 20) -> CorbeilleResponse:
        from mail_sync.corbeille import executer_passes

        deplacements, _purge = executer_passes(request.app.state.settings, app_logger)
        try:
            bilan = deplacements(max(1, min(limit, 100)))
        except PostgrestError as erreur:
            log_event(app_logger, logging.ERROR, "corbeille_deplacements_echoues", postgrest_status=erreur.status_code)
            raise HTTPException(status_code=502, detail="Base indisponible") from None
        return CorbeilleResponse(done=bilan.faits, failed=bilan.echoues, retried=bilan.reessayes)

    @application.get(
        "/internal/v1/dev/checkpoint",
        response_model=CheckpointResponse,
        dependencies=[Depends(require_dev_internal_token)],
    )
    async def get_checkpoint(request: Request) -> CheckpointResponse:
        state = request.app.state.store.read()
        return CheckpointResponse(checkpoint=state.dev_checkpoint)

    @application.put(
        "/internal/v1/dev/checkpoint",
        response_model=CheckpointResponse,
        dependencies=[Depends(require_dev_internal_token)],
    )
    async def put_checkpoint(request: Request, body: CheckpointRequest) -> CheckpointResponse:
        state = request.app.state.store.set_dev_checkpoint(body.checkpoint)
        return CheckpointResponse(checkpoint=state.dev_checkpoint)

    # --- La retenue de la boucle d'envoi — `CRM-158` §34.7 bis, en développement seulement ----------------------------
    #
    # Une preuve qui met en file un envoi dû SANS vouloir qu'il parte retient la boucle le temps de son scénario. Hors du
    # profil `dev`, les deux routes rendent `404` : en production, la boucle ne peut pas être retenue.
    @application.post(
        "/internal/v1/dev/outbox-loop/hold",
        response_model=RetenueResponse,
        dependencies=[Depends(require_dev_internal_token)],
    )
    def hold_outbox_loop(
        request: Request, seconds: int = Query(ge=1, le=int(RETENUE_MAX_SECONDES))
    ) -> RetenueResponse:
        return RetenueResponse(held_seconds=request.app.state.retenue_envoi.retenir(seconds))

    @application.delete(
        "/internal/v1/dev/outbox-loop/hold",
        response_model=RetenueResponse,
        dependencies=[Depends(require_dev_internal_token)],
    )
    def release_outbox_loop(request: Request) -> RetenueResponse:
        request.app.state.retenue_envoi.liberer()
        return RetenueResponse(held_seconds=0)

    # --- La panne de dépôt — `INC-383` §37, en développement seulement ---------------------------------------------
    #
    # L'E2E de la reprise des pièces d'un message connu a besoin d'un dépôt d'objet qui échoue UNE fois, au rang voulu. Hors du profil `dev`, les routes rendent `404` :
    # en production, aucun dépôt ne peut être armé en échec.
    @application.post(
        "/internal/v1/dev/deposit-failure",
        response_model=PanneDepotResponse,
        dependencies=[Depends(require_dev_internal_token)],
    )
    def arm_deposit_failure(body: PanneDepotRequest) -> PanneDepotResponse:
        PANNE_DE_DEPOT.armer(body.after)
        return PanneDepotResponse(armed=True, after=PANNE_DE_DEPOT.apres())

    @application.delete(
        "/internal/v1/dev/deposit-failure",
        response_model=PanneDepotResponse,
        dependencies=[Depends(require_dev_internal_token)],
    )
    def disarm_deposit_failure() -> PanneDepotResponse:
        PANNE_DE_DEPOT.desarmer()
        return PanneDepotResponse(armed=False, after=None)

    return application

