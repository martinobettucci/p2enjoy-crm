# @spec INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs »), docs/SPEC-mail-subsystem.md §37.7 (le recompte à la source), §37.1 (comparer par empreinte, avec multiplicité) ;
#       docs/JOURNAL.md décision 1078 ; CLAUDE.md §9 (aucune écriture de production sans instruction explicite), §20 (rien de sensible dans la sortie)
#
# RECOMPTER LES PIÈCES D'UNE BOÎTE À LA SOURCE. Aucune colonne ne porte le nombre de pièces qu'un message annonce : la seule vérité est la structure MIME du message dans la boîte IMAP,
# que `mail-sync` reparse à chaque relève. Cet outil relit les messages d'un compte, compte les pièces que l'analyse annonce, les compare à celles que la base porte — PAR EMPREINTE,
# AVEC MULTIPLICITÉ, comme la relève (§37.1) — et nomme les messages dont des pièces manquent.
#
#   python -m mail_sync.recompte --compte <uuid>                lecture seule (la « simulation » : l'état par défaut) — IMAP en `EXAMINE`, `BODY.PEEK`, aucune écriture en base
#   python -m mail_sync.recompte --compte <uuid> --simulation   la même chose, dite explicitement
#   python -m mail_sync.recompte --compte <uuid> --reparer      pose les pièces manquantes, par la MÊME fonction que la relève (`poser_pieces_du_message`) : rien n'est redéposé, rien n'est dupliqué
#   … --dossier D                                               ne relit que le dossier D (répétable) au lieu des dossiers surveillés du compte
#   … --taille-lot N / --taille-max-mio M                       un message à la fois par défaut ; un message de plus de 20 Mio n'est pas téléchargé, il est compté et signalé
#   … --delai-minutes N                                         avec --reparer : un message en base depuis moins de N minutes (15 par défaut) est laissé au service — l'outil est un AUTRE processus, le verrou par message ne les protège pas l'un de l'autre
#
# Code de sortie : 0 aucun écart (ou réparation faite), 3 des écarts trouvés en lecture seule, 2 usage ou compte inconnu. La sortie ne porte JAMAIS un nom de fichier, un objet de message,
# une adresse ni un contenu : des comptes, des identifiants de base et des rangs (CLAUDE.md §20). EN PRODUCTION, jouer cet outil lit la boîte IMAP de production : c'est un geste de la
# session de livraison avec le responsable, jamais d'une session de développement.

from __future__ import annotations

import argparse
import resource
import sys
from dataclasses import dataclass, field

from mail_sync.ingestion import _connecter, pieces_manquantes, poser_pieces_du_message
from mail_sync.mime_analyse import analyser

# MESURÉ le 2026-11-30 (un processus neuf, `mail_sync.mime_analyse.analyser` sur un message lu d'un fichier ; le même `analyser` que la relève emploie) : l'analyse MIME coûte ≈ NEUF FOIS la taille du message en mémoire
# — 5 Mio en base 64 : +47 Mio ; 10 Mio : +95 Mio ; 33 Mio : +296 Mio ; 47 Mio : +415 Mio — au-dessus d'un socle de 29 Mio (les imports). Un message de 20 Mio demande donc ≈ 210 Mio : le plafond par défaut de
# `--taille-max-mio` tient dans un conteneur à part de 384 Mio, et JAMAIS dans les 208 Mio que le conteneur du service laisse à un `docker exec`.
# Les tailles se lisent par groupes de deux cents messages : quelques octets chacun, jamais un corps.
TAILLE_TAILLES = 200


@dataclass(frozen=True)
class Ecart:
    dossier: str
    uid: int
    message_id: str
    annoncees: int
    en_base: int
    manquantes: int


@dataclass
class Bilan:
    messages_lus: int = 0
    sans_piece: int = 0
    inconnus: int = 0
    complets: int = 0
    ecarts: list[Ecart] = field(default_factory=list)
    reparees: int = 0
    trop_recents: int = 0
    trop_gros: int = 0


def recompter(  # type: ignore[no-untyped-def]
    *,
    imap,
    client_base,
    workspace_id: str,
    dossiers: list[str],
    reparer: bool = False,
    delai_minutes: int = 15,
    taille_lot: int = 1,
    taille_max_mio: int = 20,
    taille_max_octets: int = 25 * 1024 * 1024,
    clamav_hote: str = "clamav",
    clamav_port: int = 3310,
    timeout: float = 30.0,
    journal=lambda _evenement, **_details: None,
) -> Bilan:
    """Relit chaque dossier en lecture seule, compare, et — seulement avec `reparer` — pose ce qui manque."""

    bilan = Bilan()
    vus: set[str] = set()
    for dossier in dossiers:
        try:
            imap.select_folder(dossier, readonly=True)
        except Exception:  # noqa: BLE001
            continue  # un dossier absent d'une boîte n'arrête pas les autres (comme la relève)
        uids = sorted(int(u) for u in imap.search(["ALL"]))
        for debut in range(0, len(uids), TAILLE_TAILLES):
            # LES TAILLES D'ABORD (quelques octets par message) : un message au-delà de `taille_max_mio` n'est JAMAIS téléchargé — il est compté, et nommé au rapport, pour un traitement à part.
            tailles = imap.fetch(uids[debut : debut + TAILLE_TAILLES], ["RFC822.SIZE"])
            admis = []
            for uid in uids[debut : debut + TAILLE_TAILLES]:
                taille = int((tailles.get(uid) or {}).get(b"RFC822.SIZE", 0))
                if taille > taille_max_mio * 1024 * 1024:
                    bilan.trop_gros += 1
                else:
                    admis.append(uid)
            # LES CORPS PAR PETITS LOTS — UN SEUL par défaut : un conteneur de 256 Mio a été tué par le noyau (code 137) pour avoir tenu vingt-cinq messages à la fois (2026-11-30).
            for debut_lot in range(0, len(admis), max(1, taille_lot)):
                lot = admis[debut_lot : debut_lot + max(1, taille_lot)]
                for uid, donnees in imap.fetch(lot, ["BODY.PEEK[]"]).items():
                    brut = donnees.get(b"BODY[]") or donnees.get(b"RFC822")
                    if not brut:
                        continue
                    analyse = analyser(brut)
                    if analyse.rfc822_message_id in vus:
                        continue  # le même message dans deux dossiers : compté une fois
                    vus.add(analyse.rfc822_message_id)
                    bilan.messages_lus += 1
                    if not analyse.pieces:
                        bilan.sans_piece += 1
                        continue
                    message_id = client_base.message_par_rfc822(workspace_id, analyse.rfc822_message_id)
                    if message_id is None:
                        bilan.inconnus += 1  # jamais relevé : ce n'est pas une pièce perdue, c'est un message que la relève n'a pas encore vu
                        continue
                    en_base = client_base.empreintes_des_pieces(message_id)
                    manquantes = pieces_manquantes(analyse.pieces, en_base)
                    if not manquantes:
                        bilan.complets += 1
                        continue
                    bilan.ecarts.append(
                        Ecart(dossier=dossier, uid=int(uid), message_id=message_id, annoncees=len(analyse.pieces), en_base=len(en_base), manquantes=len(manquantes))
                    )
                    if reparer:
                        # L'outil est un AUTRE processus que le service : le verrou par message ne les protège pas l'un de l'autre. Un message récent — que la veille traite peut-être à cet instant — est laissé au service.
                        if not client_base.message_assez_ancien(message_id, delai_minutes):
                            bilan.trop_recents += 1
                            continue
                        poser_pieces_du_message(
                            client_base=client_base,
                            analyse=analyse,
                            workspace_id=workspace_id,
                            message_id=message_id,
                            cree=False,
                            taille_max_octets=taille_max_octets,
                            clamav_hote=clamav_hote,
                            clamav_port=clamav_port,
                            timeout=timeout,
                            journal=journal,
                        )
                        bilan.reparees += 1
    return bilan


def rendre(bilan: Bilan, *, reparer: bool) -> str:
    """Le rapport : des comptes et des identifiants de base, jamais un nom, un objet ni un contenu."""

    lignes = [
        f"messages relus : {bilan.messages_lus} (sans pièce : {bilan.sans_piece}, jamais relevés : {bilan.inconnus}, complets : {bilan.complets}, avec écart : {len(bilan.ecarts)}, {bilan.trop_gros} trop volumineux, ignorés)",
        f"mémoire de pointe du processus : {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} Mio",
    ]
    if bilan.trop_gros:
        lignes.append(f"{bilan.trop_gros} message(s) au-delà de la taille maximale n'ont PAS été lus : à compter à part (`--taille-max-mio`)")
    for ecart in bilan.ecarts:
        lignes.append(
            f"écart : message {ecart.message_id} — {ecart.annoncees} pièce(s) annoncée(s), {ecart.en_base} en base, {ecart.manquantes} manquante(s) (dossier {ecart.dossier}, uid {ecart.uid})"
        )
    if reparer:
        lignes.append(f"réparation : {bilan.reparees} message(s) repris, {bilan.trop_recents} laissé(s) au service (en base depuis moins de la durée demandée)")
    elif bilan.ecarts:
        lignes.append("lecture seule : rien n'a été écrit ; `--reparer` pose les pièces manquantes")
    return "\n".join(lignes)


def main(argv: list[str] | None = None) -> int:
    parseur = argparse.ArgumentParser(prog="python -m mail_sync.recompte", description="Recompte les pièces d'une boîte à la source (INC-383, §37.7).")
    parseur.add_argument("--compte", required=True, help="identifiant du compte entrant")
    parseur.add_argument("--dossier", action="append", help="ne relit que ce dossier (répétable) au lieu des dossiers surveillés du compte — pour une preuve sur un dossier jetable")
    parseur.add_argument("--taille-lot", type=int, default=1, help="messages lus à la fois (1 par défaut : la mémoire reste celle d'UN message ; 25 est l'ancien comportement, tué à 256 Mio)")
    parseur.add_argument("--taille-max-mio", type=int, default=20, help="un message plus gros n'est pas téléchargé : il est compté et signalé (20 Mio par défaut ; l'analyse MIME coûte ≈ 9 fois la taille du message en mémoire)")
    parseur.add_argument("--delai-minutes", type=int, default=15, help="avec --reparer : ne répare pas un message en base depuis moins de N minutes (15 par défaut ; 0 pour tout réparer)")
    groupe = parseur.add_mutually_exclusive_group()
    groupe.add_argument("--simulation", action="store_true", help="lecture seule (le comportement par défaut)")
    groupe.add_argument("--reparer", action="store_true", help="pose les pièces manquantes")
    arguments = parseur.parse_args(argv)

    from mail_sync.config import load_settings
    from mail_sync.postgrest import PostgrestClient

    settings = load_settings()
    client = PostgrestClient(settings.SUPABASE_URL, settings.SERVICE_ROLE_KEY.get_secret_value(), timeout=60.0)
    compte = client.read_credentials(arguments.compte)
    if compte is None or compte.password is None:
        print("compte inconnu ou sans secret", file=sys.stderr)
        return 2
    imap = _connecter(compte, settings.MAIL_SYNC_IMAP_TIMEOUT_SECONDS)
    try:
        bilan = recompter(
            imap=imap,
            client_base=client,
            workspace_id=compte.workspace_id,
            dossiers=arguments.dossier or client.lire_dossiers_surveilles(arguments.compte),
            reparer=arguments.reparer,
            delai_minutes=max(0, arguments.delai_minutes),
            taille_lot=max(1, arguments.taille_lot),
            taille_max_mio=max(1, arguments.taille_max_mio),
            taille_max_octets=settings.MAIL_MAX_ATTACHMENT_MB * 1024 * 1024,
            clamav_hote=settings.CLAMAV_HOST,
            clamav_port=settings.CLAMAV_PORT,
            timeout=settings.MAIL_SYNC_IMAP_TIMEOUT_SECONDS,
        )
    finally:
        try:
            imap.logout()
        except Exception:  # noqa: BLE001
            pass
    print(rendre(bilan, reparer=arguments.reparer))
    return 3 if (bilan.ecarts and not arguments.reparer) else 0


if __name__ == "__main__":
    raise SystemExit(main())
