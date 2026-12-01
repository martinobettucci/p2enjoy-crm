# @spec CRM-069 (docs/BACKLOG.md) — tranche T6 : le CRM n'ingère pas ses propres courriels (docs/SPEC-etiquettes-digest.md §5.3 bis,
#       INC-321, décision 780)
# @spec CRM-054 (docs/BACKLOG.md) — relève, dédoublonnage, occurrences, pièces jointes
# @spec CRM-055 (docs/BACKLOG.md) — le classement suit l'ingestion, et ne la conditionne pas
# @spec docs/SPEC-mail-subsystem.md §4.1 (boucle), §4.2 (dédoublonnage), §4.3 (pièces jointes),
#       §15.1 (IDLE annoncé APRÈS authentification), §15.4 (dossiers surveillés),
#       §15.5 (ordre dépôt → analyse, chemin sans nom de fichier)
# @spec docs/JOURNAL.md décision 320
# @spec INC-266 (docs/INCONSISTENCY_REPORT.md, décision 619) — deux relèves d'un même compte ne se chevauchent pas
# @spec CRM-127 (docs/BACKLOG.md) — tranche T2 : la relève allée au bout écrit `last_sync_at` (docs/SPEC-mail-subsystem.md
#       §23.2, INC-340, décision 816)
# @spec CRM-111 (docs/BACKLOG.md) — tranche T6.1 : le dossier d'une affaire est `CRM/Affaires/<titre> (<id court>)`, hors de
#       l'arborescence ; plus aucun parent n'est inscrit (docs/SPEC-rattachements.md §7, décisions 657 et 818)
# @spec CRM-143 (docs/BACKLOG.md) — tranche T2 : la raison d'une pièce `skipped`, `too_large` ou `scanner_unavailable`
#       (docs/SPEC-pieces-jointes.md §17.3, décision 892)
# @spec CRM-140 (docs/BACKLOG.md) — tranche T1 : le `Content-ID` d'une pièce écrit avec elle, `_content_id`
#       (docs/SPEC-mail-subsystem.md §30.6)
# @spec CRM-135 (docs/BACKLOG.md) — `classer_echec_releve` et l'écriture de l'échec dans `relever_compte`
#       (docs/SPEC-mail-subsystem.md §24.3, INC-349, décisions 873 et 874)
# @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : la relève lit les tailles d'abord, les corps par lots bornés, et les seuls en-têtes d'un message au-delà de la borne
#       (docs/SPEC-mail-subsystem.md §38.3 à §38.5 ; docs/JOURNAL.md décision 1107)
#
# CE MODULE ORCHESTRE, IL NE DÉCIDE PAS. L'analyse MIME vit dans `mime_analyse`, l'antivirus dans
# `antivirus`, l'accès à la base dans `postgrest` : ce fichier enchaîne, et c'est tout. La
# séparation est ce qui rend chaque règle éprouvable sans serveur.
#
# CE QU'IL NE DÉCIDE PAS : le classement. Depuis `CRM-055`, la relève APPELLE la règle — qui vit en
# base, avec toutes les autres —, mais elle ne la porte pas. Un message qu'on ne sait pas classer est
# ingéré quand même et reste « non classé » (§4.4, règle 4).
#
# Il ne crée ni ne renomme aucun dossier IMAP — `CRM-056` —, et ne supprime jamais un message
# d'`INBOX` : il lit, il copie l'information, il laisse la boîte intacte (§4.5).

from __future__ import annotations

from datetime import date

import ssl
import threading
from collections import Counter
from dataclasses import dataclass

from imapclient import IMAPClient
from imapclient.exceptions import IMAPClientError

from mail_sync import antivirus
from mail_sync.dossiers import (
    copier_message,
    creer_arborescence,
    renommer_dossier,
    supporte_les_dossiers,
)
from mail_sync.lots import ENTETES_OCTETS_MAX, MESSAGE_MAX_MB_PAR_DEFAUT, AuDela, lire_tailles, planifier_lecture
from mail_sync.mime_analyse import MessageAnalyse, analyser, analyser_entetes
from mail_sync.backfill import (
    EtatDossier,
    PlanDossier,
    etendre,
    planifier_dossier,
    retenir_lot,
)
from mail_sync.imap_probe import traduire_panne
from mail_sync.postgrest import PostgrestClient, PostgrestError


#: Borne du nombre de renommages par relève. Elle n'est pas un réglage de confort : la liste des
#: divergences est relue à chaque tour, et une divergence qu'aucun renommage ne résout ferait
#: tourner la boucle indéfiniment. La borne transforme un blocage en fait observable.
RENOMMAGES_MAX = 50


@dataclass(frozen=True)
class ResultatReleve:
    """Ce qu'une relève a produit, en faits comptables."""

    dossiers: int = 0
    messages_vus: int = 0
    messages_nouveaux: int = 0
    messages_classes: int = 0
    occurrences: int = 0
    pieces: int = 0
    pieces_infectees: int = 0
    dossiers_crees: int = 0
    dossiers_renommes: int = 0
    rangements_repris: int = 0
    #: `CRM-069` T6 (§5.3 bis) : les courriels automatiques du CRM, relevés mais écartés.
    messages_ecartes: int = 0
    #: `INC-393` (§38.5) : les messages annoncés au-dessus de la borne, enregistrés « trop volumineux » sur leurs seuls en-têtes.
    messages_trop_volumineux: int = 0


def ecarter(analyse: MessageAnalyse, adresses_service: frozenset[str]) -> bool:
    """Un courriel automatique du CRM — `Auto-Submitted` **et** l'adresse d'une identité de service de l'espace (§5.3 bis).

    LA CONJONCTION EST VOULUE : l'identité de service envoie aussi des courriels écrits par une personne (un envoi depuis
    une affaire), qui doivent rester dans le fil ; et un `Auto-Submitted` d'ailleurs — un répondeur d'absence d'un
    contact — est un vrai message de l'échange.
    """

    return analyse.automatique and analyse.from_address.strip().lower() in adresses_service


def chemin_de_depot(workspace_id: str, message_id: str, sha256: str) -> str:
    """`<workspace_id>/<message_id>/<sha256>` — et JAMAIS le nom du fichier (§15.5).

    Un nom d'origine dans un chemin de stockage est une traversée de répertoire qui attend son
    heure ; l'empreinte suffit à distinguer deux pièces, et deux pièces identiques partagent alors
    le même objet, ce qui est exactement le comportement voulu.
    """

    return f"{workspace_id}/{message_id}/{sha256}"


def _content_id(piece) -> dict[str, str]:  # type: ignore[no-untyped-def]
    """`CRM-140` (§30.6) : le `Content-ID` d'une pièce, s'il existe. Une pièce sans lui n'envoie PAS la colonne : un message
    sans image intégrée s'écrit donc comme avant, même devant une base où la migration de `content_id` manquerait."""

    return {"content_id": piece.content_id} if piece.content_id else {}


def _connecter(compte, timeout: float) -> IMAPClient:  # type: ignore[no-untyped-def]
    client = IMAPClient(
        host=compte.host,
        port=compte.port,
        use_uid=True,
        ssl=compte.security == "ssl",
        ssl_context=ssl.create_default_context() if compte.security == "ssl" else None,
        timeout=timeout,
    )
    if compte.security == "starttls":
        client.starttls(ssl.create_default_context())
    client.login(compte.username, compte.password or "")
    return client


def ranger_dans_dossier(
    *,
    imap,  # IMAPClient
    client_base: PostgrestClient,
    account_id: str,
    card_id: str,
    dossier_source: str,
    uid: int,
) -> bool:
    """Crée `CRM/Affaires/<affaire>` s'il le faut, y COPIE le message, et mémorise le chemin (`CRM-111` T6.1).

    Le chemin RÉEL est relu après création — le serveur ré-encode les noms (§17.1) — et c'est lui
    qui sert de cible à la copie comme de valeur à la correspondance. Le dossier source est
    resélectionné ensuite : `copier_message` a changé de dossier courant, et la boucle de relève
    poursuit sur celui qu'elle croyait ouvert.
    """

    chemin = client_base.chemin_dossier_card(card_id)
    if chemin is None:
        return False

    cree = creer_arborescence(imap, chemin)

    # `CRM-111` T6.1 : le dossier d'une affaire ne vit plus sous son track et son channel, qui ne le contiennent plus.
    # Seule l'affaire est mémorisée : y inscrire encore des parents ferait renommer des dossiers qui ne la portent pas,
    # et un renommage refusé — un dossier de track absent — arrêterait la boucle des renommages (§4.5).
    client_base.enregistrer_dossier(
        account_id=account_id,
        entity_type="card",
        entity_id=card_id,
        requested_path=cree.requested_path,
        actual_path=cree.actual_path,
    )
    copie = copier_message(imap, dossier_source, uid, cree.actual_path)
    imap.select_folder(dossier_source, readonly=True)
    return copie


def uids_a_relever(imap, plan: PlanDossier) -> list[int]:  # type: ignore[no-untyped-def]
    """Traduit un plan en la liste d'UID à rapatrier, COURANT D'ABORD — `CRM-059`, §20.6 bis.3.

    L'ordre de concaténation EST la règle du §20.6 : « la relève traite la boîte courante d'abord,
    puis un lot d'historique borné — jamais l'inverse : le courrier du jour ne doit pas attendre que
    dix ans d'archives soient descendus ». Une preuve l'observe sur la liste rendue.

    Les deux recherches sont émises séparément parce qu'elles ne se combinent pas : l'une est bornée
    par un UID, l'autre par une date ET un UID, et `UID SEARCH` ne sait pas exprimer leur union en
    une passe. Deux recherches restent très inférieures à un `FETCH` de la boîte entière, qui est ce
    que ce module remplace.
    """

    courants: list[int] = []
    if plan.courante.depuis_uid is not None:
        courants = [int(uid) for uid in imap.search(["UID", f"{plan.courante.depuis_uid}:*"])]
    elif plan.courante.depuis_date is not None:
        courants = [int(uid) for uid in imap.search(["SINCE", plan.courante.depuis_date])]

    # `UID <n>:*` rend TOUJOURS au moins un message sur un dossier non vide — c'est une propriété
    # d'IMAP, non un défaut : la plage est bornée par le plus grand UID existant lorsqu'il est
    # inférieur à `n`. Les UID déjà connus sont donc écartés ici, faute de quoi le dernier message
    # de la boîte serait refetché à chaque tour.
    if plan.courante.depuis_uid is not None:
        courants = [uid for uid in courants if uid >= plan.courante.depuis_uid]

    anciens: list[int] = []
    if plan.historique is not None:
        trouves = imap.search(
            ["SINCE", plan.historique.borne, "UID", f"1:{plan.historique.jusqu_uid}"]
        )
        anciens = retenir_lot(
            [uid for uid in (int(u) for u in trouves) if uid <= plan.historique.jusqu_uid],
            plan.historique.lot,
        )

    return sorted(courants) + anciens


def reprendre_rangements_manques(
    *,
    imap,  # IMAPClient
    client_base: PostgrestClient,
    account_id: str,
    journal=lambda _evenement, **_details: None,  # type: ignore[no-untyped-def]
) -> int:
    """Reprend les messages classés dont AUCUNE occurrence n'a jamais été rangée — `CRM-059` §20.5,
    dette nommée de `CRM-056`.

    `CRM-056` tentait le rangement à la PREMIÈRE vue d'un message et journalisait un refus sans le
    rejouer : un dossier introuvable au moment du classement, ou une copie IMAP refusée, laissait
    le message classé en base et absent de son dossier pour toujours. La sélection vit en base
    (migration 32) ; ce qui vit ici est la SEULE décision qui appartient au service — appeler la
    même primitive de copie que la classification, sans en inventer une seconde.
    """

    reprises = 0
    for ligne in client_base.messages_a_ranger(account_id):
        if ranger_dans_dossier(
            imap=imap,
            client_base=client_base,
            account_id=account_id,
            card_id=ligne["card_id"],
            dossier_source=ligne["folder"],
            uid=int(ligne["uid"]),
        ):
            client_base.marquer_message_range(ligne["message_id"])
            reprises += 1
        else:
            # UN ÉCHEC N'EST PAS UN SILENCE (§13.7) : la relève suivante retentera, et l'événement
            # dit qu'un rangement manque encore, sans jamais bloquer le tour en cours.
            journal("rangement_repris_echoue", account_id=account_id)
    return reprises


# UNE SEULE RELÈVE À LA FOIS PAR COMPTE — INC-266, décision 619. La veille (un fil de fond) et la route interne
# `/poll` appellent toutes deux `relever_compte`, dans le même processus. Sans verrou, deux relèves du même compte
# lisaient la même divergence de dossier : la première renommait, la seconde renommait un dossier qui n'existait
# plus, et écrivait `folder_rename_refused` — mesuré pendant une campagne `e2e:mail`, rejoué par
# `tests/test_ingestion_concurrence.py`. Le verrou est PAR COMPTE : deux boîtes différentes ne s'attendent pas.
# Il vit dans le processus, qui est le seul : `mail-sync` ne tourne qu'en un exemplaire (docs/SPEC-mail-subsystem.md
# §12) ; un second exemplaire demanderait un verrou en base.
_VERROUS_PAR_COMPTE: dict[str, threading.Lock] = {}
_VERROU_DES_VERROUS = threading.Lock()


def _verrou_du_compte(account_id: str) -> threading.Lock:
    with _VERROU_DES_VERROUS:
        return _VERROUS_PAR_COMPTE.setdefault(account_id, threading.Lock())


# `INC-383` (§37.4) : UN VERROU PAR MESSAGE, dans le processus — la veille et `/poll` le partagent. Des verrous répartis (soixante-quatre), non un par message : la table ne grandit pas avec le courrier.
# Hypothèse tenue : UNE seule instance de `mail-sync` par déploiement (§37.4).
_VERROUS_PAR_MESSAGE = tuple(threading.Lock() for _ in range(64))


def _verrou_du_message(message_id: str) -> threading.Lock:
    return _VERROUS_PAR_MESSAGE[hash(message_id) % len(_VERROUS_PAR_MESSAGE)]


def pieces_manquantes(pieces: list, empreintes_enregistrees: list[str]) -> list:  # type: ignore[type-arg]
    """Les pièces annoncées que la base ne porte pas, dans l'ordre du message — `INC-383`, §37.1.

    PAR EMPREINTE, AVEC MULTIPLICITÉ : deux pièces de même contenu dans un message se comptent deux fois, et une seule ligne en base n'en couvre qu'une.
    """

    restantes = Counter(empreintes_enregistrees)
    manquantes = []
    for piece in pieces:
        if restantes[piece.sha256] > 0:
            restantes[piece.sha256] -= 1
        else:
            manquantes.append(piece)
    return manquantes


def _poser_piece(  # type: ignore[no-untyped-def]
    *, client_base, piece, workspace_id: str, message_id: str, taille_max_octets: int, clamav_hote: str, clamav_port: int, timeout: float
) -> str:
    """Dépose, analyse et enregistre UNE pièce ; rend son statut d'antivirus (`skipped` pour une pièce trop volumineuse, jamais déposée)."""

    if piece.size_bytes > taille_max_octets:
        # LA PIÈCE NE DISPARAÎT JAMAIS SILENCIEUSEMENT (§4.3) : elle est enregistrée `skipped`, donc non téléchargeable, et visible.
        client_base.enregistrer_piece(
            message_id=message_id,
            filename=piece.filename,
            original_name=piece.original_name,
            mime_type=piece.mime_type,
            size_bytes=piece.size_bytes,
            storage_path=chemin_de_depot(workspace_id, message_id, piece.sha256),
            sha256=piece.sha256,
            av_status=antivirus.SKIPPED,
            # `CRM-143` (§17.3) : trop volumineuse, jamais déposée — rien que la reprise puisse analyser.
            av_skip_reason="too_large",
            **_content_id(piece),
        )
        return antivirus.SKIPPED

    chemin = chemin_de_depot(workspace_id, message_id, piece.sha256)
    # LE DÉPÔT PRÉCÈDE L'ANALYSE (§15.5) : une pièce infectée est conservée pour investigation, ce qui serait impossible si le dépôt attendait un verdict.
    client_base.deposer_objet(chemin, piece.contenu, piece.mime_type)
    verdict = antivirus.analyser_contenu(piece.contenu, hote=clamav_hote, port=clamav_port, timeout=timeout)
    client_base.enregistrer_piece(
        message_id=message_id,
        filename=piece.filename,
        original_name=piece.original_name,
        mime_type=piece.mime_type,
        size_bytes=piece.size_bytes,
        storage_path=chemin,
        sha256=piece.sha256,
        av_status=verdict.statut,
        # `CRM-143` (§17.3) : un `skipped` ici est un antivirus muet ; la pièce est déposée, la reprise l'analysera quand il répondra.
        **({"av_skip_reason": "scanner_unavailable"} if verdict.statut == antivirus.SKIPPED else {}),
        **_content_id(piece),
    )
    return verdict.statut


def poser_pieces_du_message(  # type: ignore[no-untyped-def]
    *,
    client_base,
    analyse,
    workspace_id: str,
    message_id: str,
    cree: bool,
    taille_max_octets: int,
    clamav_hote: str,
    clamav_port: int,
    timeout: float,
    journal=lambda _evenement, **_details: None,
) -> tuple[int, int]:
    """Pose les pièces d'un message que la base ne porte pas encore ; rend `(posées, infectées)` — `INC-383`, `docs/SPEC-mail-subsystem.md` §37.

    « CONNU » NE VEUT PAS DIRE « COMPLET ». Une relève interrompue entre deux pièces laisse un message déjà enregistré dont des pièces manquent ; les sauter (« déjà déposées
    et analysées ») les perdait pour toujours. Les pièces que l'analyse annonce sont comparées à celles que la base porte, par empreinte et avec multiplicité, et seules les
    manquantes sont traitées : ce qui est posé n'est ni redéposé ni rescanné. Un message neuf (`cree`) n'a rien en base : aucune lecture de plus. Un message sans pièce, aucune.
    """

    if not analyse.pieces:
        return 0, 0
    posees = infectees = 0
    with _verrou_du_message(message_id):
        deja = [] if cree else client_base.empreintes_des_pieces(message_id)
        manquantes = pieces_manquantes(analyse.pieces, deja)
        for rang, piece in enumerate(manquantes, start=1):
            posees += 1
            try:
                statut = _poser_piece(
                    client_base=client_base,
                    piece=piece,
                    workspace_id=workspace_id,
                    message_id=message_id,
                    taille_max_octets=taille_max_octets,
                    clamav_hote=clamav_hote,
                    clamav_port=clamav_port,
                    timeout=timeout,
                )
            except Exception as erreur:  # noqa: BLE001
                # L'ÉCHEC EST DIT AVANT D'ÊTRE RELANCÉ (§37.5) : le rang, ce qu'il en reste, la cause — jamais le nom de la pièce ni son contenu (CLAUDE.md §20). La relève s'arrête
                # comme avant ; la suivante reprend ce message au point où il en est.
                journal(
                    "piece_en_echec",
                    message_id=message_id,
                    rang=rang,
                    restantes=len(manquantes) - rang + 1,
                    panne=type(erreur).__name__,
                    postgrest_status=getattr(erreur, "status_code", None),
                )
                raise
            if statut == antivirus.INFECTED:
                infectees += 1
    return posees, infectees


def _corps_rendu(donnees: dict) -> bytes | None:  # type: ignore[type-arg]
    """Le corps d'un `FETCH BODY.PEEK[]` : `BODY[]` chez un serveur réel, `RFC822` chez les doubles d'avant `INC-393` — le même choix que `recompte.py`."""

    return donnees.get(b"BODY[]") or donnees.get(b"RFC822") or None


def _entetes_rendus(donnees: dict) -> bytes | None:  # type: ignore[type-arg]
    """Les en-têtes d'un `FETCH BODY.PEEK[HEADER]<0.n>` : la clé rendue porte l'origine (`BODY[HEADER]<0>`), on la reconnaît par son préfixe."""

    for cle, valeur in donnees.items():
        if isinstance(cle, bytes) and cle.startswith(b"BODY[HEADER]") and valeur:
            return valeur
    return None


def messages_analyses(*, imap, uids: list[int], borne_octets: int):  # type: ignore[no-untyped-def]
    """Les messages d'un tour, ANALYSÉS UN À LA FOIS, dans l'ordre du tour — `INC-393`, §38.4 et §38.5. Rend des couples `(uid, analyse)`.

    C'EST L'UNIQUE SITE QUI LIT UN CORPS DE MESSAGE ENTIER. Les tailles annoncées se lisent d'abord ; un message au-dessus de la borne n'est JAMAIS téléchargé — ses seuls en-têtes le sont
    (`BODY.PEEK[HEADER]<0.n>`), et l'analyse porte `corps_ignore = "too_large"` ; les autres se rapatrient par lots dont la somme annoncée est bornée, un message de taille inconnue seul. `BODY.PEEK` : le dossier
    est ouvert en lecture seule, aucun drapeau ne bouge. Le générateur ne rend PAS l'UID d'un message dont rien n'a pu être lu (un lot qui n'en rend pas, des en-têtes vides) : il n'est pas tenu pour
    relevé, le tour suivant réessaie. Une panne de la connexion remonte, avant toute progression.
    """

    tailles = lire_tailles(imap, uids)
    for etape in planifier_lecture(uids, tailles, borne_octets=borne_octets):
        if isinstance(etape, AuDela):
            rendus = imap.fetch([etape.uid], [f"BODY.PEEK[HEADER]<0.{ENTETES_OCTETS_MAX}>"])
            entetes = _entetes_rendus(rendus.get(etape.uid) or {})
            if entetes is None:
                continue
            yield etape.uid, analyser_entetes(entetes, taille_octets=etape.taille)
            continue
        for uid, donnees in imap.fetch(list(etape.uids), ["BODY.PEEK[]"]).items():
            brut = _corps_rendu(donnees)
            if not brut:
                continue
            yield int(uid), analyser(brut)


def classer_echec_releve(erreur: BaseException) -> str | None:
    """Le code de l'échec d'une relève quand LA BOÎTE est en cause, `None` sinon — `CRM-135`, §24.3.

    `PostgrestError` d'abord, et l'ordre compte : c'est la BASE qui a failli, et `PostgrestError` n'est pas une
    `OSError`, mais une sous-classe future pourrait l'être. Une erreur IMAP, TLS ou réseau reçoit le code du test de
    connexion (§13.7). Tout le reste est un défaut du service : l'écrire en `protocol_error` ferait chercher chez le
    fournisseur une panne qui est ici.
    """

    if isinstance(erreur, PostgrestError):
        return None
    if isinstance(erreur, (IMAPClientError, ssl.SSLError, OSError)):
        return traduire_panne(erreur)
    return None


def relever_compte(*, compte, **arguments) -> ResultatReleve:  # type: ignore[no-untyped-def]
    """Relève un compte une fois, après la relève en cours du même compte s'il y en a une (INC-266).

    *`CRM-135` (§24.3)* : un échec de la boîte s'écrit sur la ligne, puis l'exception D'ORIGINE est relancée — la veille
    la compte, `/poll` rend `502`. L'écriture vit ici pour couvrir les deux chemins, comme la datation (§23.2).
    """

    with _verrou_du_compte(compte.account_id):
        try:
            return _relever_compte(compte=compte, **arguments)
        except Exception as erreur:
            code = classer_echec_releve(erreur)
            if code is not None:
                _ecrire_echec(arguments, compte.account_id, code)
            raise


def _ecrire_echec(arguments: dict, account_id: str, code: str) -> None:  # type: ignore[type-arg]
    """Écrit l'échec ; une écriture qui échoue est DITE, et n'efface pas l'exception d'origine (§24.3).

    L'`except Exception` est large parce que l'exception d'origine doit remonter quoi qu'il arrive ici : laisser
    l'écriture lever la remplacerait, et le journal de la veille nommerait la panne de l'écriture au lieu de celle de
    la boîte.
    """

    journal = arguments.get("journal") or (lambda _evenement, **_details: None)
    try:
        arguments["client_base"].record_poll_failure(account_id, code)
    except Exception as ecriture:  # noqa: BLE001
        journal(
            "releve_echec_non_ecrit",
            account_id=account_id,
            error=code,
            panne=type(ecriture).__name__,
            postgrest_status=getattr(ecriture, "status_code", None),
        )


def _relever_compte(
    *,
    journal=lambda _evenement, **_details: None,  # type: ignore[no-untyped-def]
    client_base: PostgrestClient,
    compte,  # InboundCredentials
    workspace_id: str,
    dossiers: list[str],
    clamav_hote: str,
    clamav_port: int,
    taille_max_octets: int,
    taille_max_message_octets: int = MESSAGE_MAX_MB_PAR_DEFAUT * 1024 * 1024,
    timeout: float = 30.0,
) -> ResultatReleve:
    """Relève un compte une fois, et rend ce qu'elle a produit.

    LA RELÈVE EST IDEMPOTENTE, et c'est le dédoublonnage qui le garantit : un message déjà connu
    n'est pas réinséré, seule une **occurrence** est ajoutée (§4.2). Rejouer une relève ne crée
    donc rien de neuf, ce qui rend la preuve rejouable sans nettoyage.
    """

    vus = nouveaux = classes = occurrences = pieces = infectees = ranges = renommes = reprises = ecartes = trop_volumineux = 0
    # Les adresses de service de l'espace, lues une fois par relève : elles ne changent pas pendant le tour (§5.3 bis).
    adresses_service = client_base.adresses_de_service(workspace_id)
    imap = _connecter(compte, timeout)
    try:
        # LA CAPACITÉ EST RELUE APRÈS AUTHENTIFICATION (§15.1) : `IDLE` n'est pas annoncé avant, et
        # un client qui lirait la capacité initiale conclurait à tort que le serveur ne sait pas
        # veiller. La valeur n'est pas employée ici — la relève est explicite — mais elle est
        # journalisable, et `CRM-059` s'en servira.
        capacites = imap.capabilities()
        # LE MODÈLE DE DOSSIERS EST ÉCARTÉ SUR UN SERVEUR À LABELS (§4.5) : copier dans un dossier
        # y créerait un doublon visible. La détection est positive sur l'inadaptation.
        dossiers_utilisables = supporte_les_dossiers(tuple(capacites))

        # LE RENOMMAGE PRÉCÈDE LA RELÈVE, et l'ordre compte : un dossier renommé après coup
        # laisserait les messages de ce passage dans l'ancien chemin, et l'arborescence
        # divergerait pour de bon (§4.5).
        if dossiers_utilisables:
            # LA LISTE EST RELUE À CHAQUE TOUR, et non parcourue une fois : renommer un track
            # emporte ses enfants, donc les divergences de ces enfants disparaissent d'elles-mêmes.
            # Les parcourir sur une photographie périmée les renommerait une seconde fois, vers un
            # chemin que le serveur ne connaît plus.
            for _tour in range(RENOMMAGES_MAX):
                divergences = client_base.dossiers_a_renommer(compte.account_id)
                if not divergences:
                    break
                divergence = divergences[0]
                nouveau = renommer_dossier(
                    imap, divergence["actual_path"], divergence["nouveau_chemin"]
                )
                if nouveau is None:
                    # UN RENOMMAGE REFUSÉ EST DIT, PAS SEULEMENT SUBI. Le tour suivant retomberait
                    # sur la même divergence — la boucle s'arrête donc ici plutôt que de tourner à
                    # vide —, mais un arrêt muet serait un blocage permanent invisible : le dossier
                    # de destination peut exister déjà, et rien ne le résoudra tout seul.
                    journal(
                        "folder_rename_refused",
                        entity_type=divergence["entity_type"],
                        entity_id=divergence["entity_id"],
                    )
                    break
                client_base.enregistrer_dossier(
                    account_id=compte.account_id,
                    entity_type=divergence["entity_type"],
                    entity_id=divergence["entity_id"],
                    requested_path=divergence["nouveau_chemin"],
                    actual_path=nouveau,
                )
                # LE SERVEUR A DÉJÀ DÉPLACÉ LES ENFANTS ; la base l'ignore encore.
                client_base.reparenter_dossiers(
                    compte.account_id, divergence["actual_path"], nouveau
                )
                renommes += 1

        # LA PROGRESSION EST LUE UNE FOIS PAR RELÈVE, et non par dossier : c'est une seule ligne
        # de `mail_inbound_accounts`, et la relire à chaque dossier ferait N requêtes pour une
        # donnée qui ne change pas pendant le tour (`CRM-059`, §20.6 bis).
        backfill_months, sync_state = client_base.lire_progression(compte.account_id)
        progression_modifiee = False

        for dossier in dossiers:
            try:
                imap.select_folder(dossier, readonly=True)
            except Exception:  # noqa: BLE001
                # Un dossier absent d'une boîte n'arrête pas la relève des autres : `Junk Mail`
                # n'existe pas sur tous les serveurs, et l'exiger rendrait le produit dépendant
                # d'une convention qui n'est pas universelle.
                continue

            # `search(["ALL"])` A DISPARU ICI, et c'était la dette du §20.6 bis.1 : il redescendait
            # la boîte entière à chaque tour. La base dédoublonnait, donc rien n'était dupliqué —
            # mais le réseau payait dix mille `FETCH` par minute pour zéro message neuf dès que la
            # boucle de veille de la décision 341 s'est mise à relever toute seule.
            etat_dossier = EtatDossier.depuis_json(sync_state.get(dossier))
            plan = planifier_dossier(
                etat=etat_dossier,
                aujourd_hui=date.today(),
                backfill_months=backfill_months,
            )
            uids = uids_a_relever(imap, plan)
            if not uids:
                continue

            uids_traites: list[int] = []
            # `INC-393` (§38.4) : LES TAILLES D'ABORD, puis les corps par lots bornés, un message au-delà de la borne n'est jamais téléchargé (ses seuls en-têtes). Un seul `FETCH RFC822` sur tout le tour tenait
            # tous les messages en mémoire à la fois — et la progression n'étant étendue qu'après le dossier, le même message était relu au redémarrage du service tué par le noyau : une boucle.
            for uid, analyse in messages_analyses(imap=imap, uids=uids, borne_octets=taille_max_message_octets):
                uids_traites.append(int(uid))
                vus += 1

                if ecarter(analyse, adresses_service):
                    # UN COURRIEL AUTOMATIQUE DU CRM N'EST PAS UN MESSAGE DE L'ESPACE (§5.3 bis) : ni enregistré, ni classé,
                    # ni rangé. Son UID est tenu pour relevé — sinon il serait relu à chaque tour —, et rien de son
                    # contenu n'est journalisé.
                    ecartes += 1
                    continue

                message_id, cree = client_base.enregistrer_message(
                    workspace_id=workspace_id,
                    analyse=analyse,
                )
                if cree:
                    nouveaux += 1

                if analyse.corps_ignore:
                    # `INC-393` (§38.5) : un message trop volumineux est enregistré sur ses en-têtes, jamais en silence. Le journal nomme le message en base et les tailles — ni adresse, ni objet, ni dossier (CLAUDE.md §20).
                    trop_volumineux += 1
                    journal(
                        "message_too_large",
                        message_id=message_id,
                        taille_mio=round((analyse.taille_octets or 0) / (1024 * 1024), 1),
                        limite_mio=taille_max_message_octets // (1024 * 1024),
                    )

                if cree:
                    # LE CLASSEMENT SUIT L'INGESTION, ET NE LA CONDITIONNE PAS : un message qu'on
                    # ne sait pas classer est ingéré quand même, et reste « non classé » (§4.4,
                    # règle 4). L'inverse perdrait du courrier faute d'une adresse reconnue.
                    carte = client_base.classer_automatiquement(
                        message_id, analyse.in_reply_to, analyse.references
                    )
                    if carte is not None:
                        classes += 1
                        # LE DOSSIER SUIT LE CLASSEMENT, ET NE LE CONDITIONNE PAS : un dossier
                        # qu'on ne sait pas créer ne doit pas empêcher un message d'être rangé en
                        # base. La copie est un confort d'exploitation, le classement est le fait.
                        if dossiers_utilisables and ranger_dans_dossier(
                            imap=imap,
                            client_base=client_base,
                            account_id=compte.account_id,
                            card_id=carte,
                            dossier_source=dossier,
                            uid=int(uid),
                        ):
                            ranges += 1
                            # LE FAIT EST FERMÉ ICI, PAS À LA CLASSIFICATION (`CRM-059` §20.5) :
                            # une copie qui échoue doit rester reprenable, et la marquer avant de
                            # savoir si elle a réussi masquerait l'échec à la relève suivante.
                            client_base.marquer_message_range(message_id)

                if client_base.enregistrer_occurrence(
                    message_id=message_id,
                    account_id=compte.account_id,
                    folder=dossier,
                    uid=int(uid),
                ):
                    occurrences += 1

                # `INC-383` (docs/SPEC-mail-subsystem.md §37) : « CONNU » NE VEUT PAS DIRE « COMPLET » — voir `poser_pieces_du_message`.
                posees, nouvelles_infectees = poser_pieces_du_message(
                    client_base=client_base,
                    analyse=analyse,
                    workspace_id=workspace_id,
                    message_id=message_id,
                    cree=cree,
                    taille_max_octets=taille_max_octets,
                    clamav_hote=clamav_hote,
                    clamav_port=clamav_port,
                    timeout=timeout,
                    journal=journal,
                )
                pieces += posees
                infectees += nouvelles_infectees
            # LA PROGRESSION N'EST ÉTENDUE QU'APRÈS le traitement du dossier, et avec les UID
            # RÉELLEMENT rapatriés — `imap.fetch` peut en rendre moins que demandé si un message a
            # été supprimé entre la recherche et la lecture. Enregistrer la liste demandée ferait
            # croire à une plage descendue qui ne l'est pas, et le trou ne serait jamais comblé.
            if uids_traites:
                sync_state[dossier] = etendre(etat_dossier, uids_traites).vers_json()
                progression_modifiee = True

        # LA REPRISE SUIT LA RELÈVE COURANTE, ET NE LA CONDITIONNE PAS (`CRM-059` §20.5) : elle
        # porte sur TOUT le compte, pas seulement les dossiers surveillés de ce tour, puisqu'un
        # message rangé la première fois peut avoir été vu dans un dossier retiré depuis de
        # `watch_folders` sans que le message ait quitté la boîte pour autant.
        if dossiers_utilisables:
            reprises = reprendre_rangements_manques(
                imap=imap, client_base=client_base, account_id=compte.account_id, journal=journal
            )
    finally:
        try:
            imap.logout()
        except Exception:  # noqa: BLE001
            pass

    # L'ÉCRITURE EST HORS DU `try` DE LA SESSION IMAP, et unique. Dans le `finally`, elle
    # s'exécuterait aussi lorsqu'une exception traverse la relève — enregistrant une progression
    # dont on ne sait pas si les messages ont été traités. Ici, une relève qui échoue ne fait pas
    # avancer le plancher, et le tour suivant reprend où celui-ci s'était arrêté.
    if progression_modifiee:
        client_base.enregistrer_progression(compte.account_id, sync_state)

    # `CRM-127` (§23.2) : la relève est allée au bout, elle se date. Même place que la progression, pour la même raison :
    # une relève qui lève n'arrive pas ici. Un échec de cette écriture n'est pas avalé — il remonte comme une panne de la
    # relève, que la veille journalise et que `/poll` rend en `502` ; la relève suivante, idempotente, réessaie.
    client_base.record_sync(compte.account_id)

    return ResultatReleve(
        dossiers=len(dossiers),
        messages_vus=vus,
        messages_nouveaux=nouveaux,
        messages_classes=classes,
        occurrences=occurrences,
        pieces=pieces,
        pieces_infectees=infectees,
        dossiers_crees=ranges,
        dossiers_renommes=renommes,
        rangements_repris=reprises,
        messages_ecartes=ecartes,
        messages_trop_volumineux=trop_volumineux,
    )
