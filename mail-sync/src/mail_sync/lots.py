# @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : la lecture d'un tour se planifie sur les tailles ANNONCÉES
# @spec docs/SPEC-mail-subsystem.md §38.3 (la borne `MAIL_MAX_MESSAGE_MB`), §38.4 (les tailles d'abord, les corps par lots bornés), §38.5 (les en-têtes seuls d'un message au-delà) ;
#       docs/JOURNAL.md décision 1107 (l'arbitrage du responsable) ; docs/SPEC-mail-subsystem.md §37.7 / `recompte.py` (le motif des tailles par groupes de deux cents)
#
# CE MODULE NE PARLE QU'À UN OBJET QUI A `fetch` — jamais à un serveur, jamais à la base. `planifier_lecture` est une fonction PURE : des UID et leurs tailles annoncées en entrée, une suite d'étapes ordonnée
# en sortie — des lots de messages ADMIS dont la somme annoncée reste bornée, ou un message AU-DELÀ de la borne, qui ne sera jamais lu en entier. La relève (`ingestion.py`) exécute les étapes ; elle seule lit un corps.

from __future__ import annotations

from dataclasses import dataclass

#: La somme des tailles ANNONCÉES d'un lot de corps admis ne dépasse pas cette valeur, sauf pour un message seul plus gros (il forme alors un lot à lui seul). 8 Mio : un lot ordinaire reste petit devant le
#: plafond du service, et le coût de l'analyse (≈ 10 fois la taille, mesuré, §38.8) se paie message après message — jamais sur tout un tour.
LOT_OCTETS_MAX = 8 * 1024 * 1024

#: Les tailles se lisent par groupes de cet effectif : quelques octets par message, jamais un corps (le motif de `recompte.py`).
TAILLES_PAR_GROUPE = 200

#: Les en-têtes d'un message au-delà de la borne se lisent sur au plus ce nombre d'octets (256 Kio, §38.5) : une borne, pas une promesse — un message dont les en-têtes la dépassent est tronqué.
ENTETES_OCTETS_MAX = 262144

#: La valeur par défaut de la borne d'un message, en Mio — celle de `Settings.MAIL_MAX_MESSAGE_MB` (une preuve les compare). 25 Mio de pièce pèsent ≈ 34,2 Mio en base 64 : 40 Mio laissent une marge (§38.3).
MESSAGE_MAX_MB_PAR_DEFAUT = 40


@dataclass(frozen=True)
class LotAdmis:
    """Des messages à rapatrier ensemble, dans l'ordre du tour."""

    uids: tuple[int, ...]


@dataclass(frozen=True)
class AuDela:
    """Un message annoncé au-dessus de la borne : ses seuls en-têtes se lisent, son corps jamais."""

    uid: int
    taille: int


Etape = LotAdmis | AuDela


def lire_tailles(imap, uids: list[int]) -> dict[int, int]:  # type: ignore[no-untyped-def]
    """Les tailles annoncées (`RFC822.SIZE`) des UID donnés, par groupes de `TAILLES_PAR_GROUPE`.

    Un UID dont le serveur ne rend pas de taille est ABSENT du résultat — jamais inventé à zéro : l'absence d'une taille ne cache pas un message, `planifier_lecture` le lit seul.
    """

    tailles: dict[int, int] = {}
    for debut in range(0, len(uids), TAILLES_PAR_GROUPE):
        groupe = uids[debut : debut + TAILLES_PAR_GROUPE]
        for uid, donnees in imap.fetch(groupe, ["RFC822.SIZE"]).items():
            taille = donnees.get(b"RFC822.SIZE")
            if isinstance(taille, int) and not isinstance(taille, bool) and taille >= 0:
                tailles[int(uid)] = taille
    return tailles


def planifier_lecture(
    uids: list[int],
    tailles: dict[int, int | None],
    *,
    borne_octets: int,
    lot_octets_max: int = LOT_OCTETS_MAX,
) -> list[Etape]:
    """Transforme un tour (les UID, dans l'ordre où la relève les traite) en étapes de lecture.

    - Une taille ANNONCÉE au-dessus de `borne_octets` (la borne est inclusive : un message exactement à la borne est admis) donne une étape `AuDela` — le message n'entre dans aucun lot.
    - Une taille inconnue donne un lot d'UN message : `RFC822.SIZE` est obligatoire en IMAP4rev1, son absence est anormale, et un message dont on ne sait rien ne se mêle à aucun autre en mémoire.
    - Les messages admis se groupent dans l'ordre ; un lot se referme dès que la somme annoncée dépasserait `lot_octets_max`, et un message plus gros que cela forme un lot à lui seul.

    L'ORDRE DU TOUR EST CONSERVÉ : l'aplatissement des étapes rend les UID d'entrée tels quels (le courrier du jour avant l'historique, `uids_a_relever`).
    """

    etapes: list[Etape] = []
    lot: list[int] = []
    somme = 0

    def refermer() -> None:
        nonlocal lot, somme
        if lot:
            etapes.append(LotAdmis(uids=tuple(lot)))
        lot, somme = [], 0

    for uid in uids:
        taille = tailles.get(uid)
        if taille is None:
            refermer()
            etapes.append(LotAdmis(uids=(uid,)))
            continue
        if taille > borne_octets:
            refermer()
            etapes.append(AuDela(uid=uid, taille=taille))
            continue
        if lot and somme + taille > lot_octets_max:
            refermer()
        lot.append(uid)
        somme += taille
        if somme > lot_octets_max:
            # un message plus gros que le lot : il part seul, le suivant ne s'y ajoute pas
            refermer()
    refermer()
    return etapes
