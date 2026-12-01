# @spec INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T1 : `enregistrer_message` écrit `body_skip_reason` et `raw_size_bytes` d'un message trop volumineux (docs/SPEC-mail-subsystem.md §38.6 ; décision 1107)
# @spec CRM-138 (docs/BACKLOG.md) — tranche T2 : les déplacements vers la corbeille d'une boîte et la purge des messages effacés
#       (docs/SPEC-mail-subsystem.md §29.5, §29.6)
# @spec CRM-069 (docs/BACKLOG.md) — tranche T6 : le CRM n'ingère pas ses propres courriels (docs/SPEC-etiquettes-digest.md §5.3 bis,
#       INC-321, décision 780)
# @spec CRM-052 (docs/BACKLOG.md) — accès du service aux comptes entrants
# @spec CRM-053 (docs/BACKLOG.md) — et aux identités sortantes, par le même chemin
# @spec docs/SPEC-mail-subsystem.md §13.5 et §14.4 (la seule voie de sortie d'un secret)
# @spec docs/DAT.md §3.3 (le chemin d'accès aux secrets, en toutes lettres)
# @spec docs/JOURNAL.md décision 316
# @spec CRM-058 (docs/BACKLOG.md) — tranche 2 : la lecture et l'effacement des pièces à envoyer, l'archive des pièces
#       envoyées — docs/SPEC-mail-subsystem.md §19 bis.2 points 7 et 8, §19 bis.4
# @spec CRM-111 T2.4.2 et T6.1 (docs/BACKLOG.md) — le dossier d'une affaire ne nomme plus ses parents : `parents_de_card` est retiré
#       (docs/SPEC-rattachements.md §7, décisions 657 et 818)
# @spec CRM-074 (docs/BACKLOG.md) — tranche T2 : la prise et le résultat des extractions de texte, la lecture d'une pièce reçue
#       (docs/SPEC-pieces-jointes.md §3, §4.1)
# @spec CRM-127 (docs/BACKLOG.md) — tranche T2 : la relève réussie écrit `last_sync_at` (docs/SPEC-mail-subsystem.md §23.2,
#       INC-340, décision 816)
# @spec CRM-158 (docs/BACKLOG.md) — la lecture des envois dus en retard, pour la supervision de la boucle d'envoi
#       (docs/SPEC-mail-subsystem.md §34.6, décision 954)
#
# POURQUOI `urllib` ET NON UN CLIENT HTTP DE PLUS.
#
# Le service n'a besoin que de deux appels `POST /rest/v1/rpc/…`, sans flux, sans redirection, sans
# authentification négociée. `urllib.request` de la bibliothèque standard les couvre, et
# `CLAUDE.md` §19 demande de vérifier qu'une dépendance est nécessaire avant de l'ajouter :
# `httpx` ne l'est pas ici. IMAPClient, lui, l'est — aucune bibliothèque standard ne parle IMAP
# avec l'API orientée UID que `CRM-054` emploiera.
#
# LES APPELS SONT BLOQUANTS, ET LA ROUTE QUI LES UTILISE EST DÉCLARÉE `def` ET NON `async def` :
# FastAPI l'exécute alors dans un fil d'exécution séparé. Une entrée/sortie bloquante dans une
# coroutine gèlerait la boucle d'événements, donc les sondes de santé.

from __future__ import annotations

import json
import threading
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from typing import Any

from mail_sync.veille import CompteAVeiller


def _horodatage(brut: object) -> datetime | None:
    """Lit un `timestamptz` rendu par PostgREST, ou rend `None` — `CRM-059`.

    `None` n'est PAS un échec de lecture : c'est un compte jamais relevé, et le tri du §20.10.6
    s'appuie dessus. Une valeur illisible est traitée de même — la veille la place alors en tête,
    ce qui est le comportement sûr : elle sera relevée, pas oubliée.

    `fromisoformat` de Python 3.11 accepte le `Z` final ; les versions antérieures ne
    l'acceptent pas, et la substitution ci-dessous garde la lecture indépendante de ce détail.
    """

    if not isinstance(brut, str) or brut == "":
        return None
    try:
        return datetime.fromisoformat(brut.replace("Z", "+00:00"))
    except ValueError:
        return None


class PostgrestError(RuntimeError):
    """Échec d'un appel à PostgREST, sans jamais reproduire le corps de la réponse.

    Un corps d'erreur PostgREST peut contenir la valeur fautive d'une requête. Le service n'en
    conserve que le code HTTP, comme le §8 du sous-système l'exige pour les journaux.
    """

    def __init__(self, status_code: int) -> None:
        super().__init__(f"postgrest_status_{status_code}")
        self.status_code = status_code


class PanneDeDepot:
    """`INC-383` (docs/SPEC-mail-subsystem.md §37, preuves exigées) — UN échec de dépôt d'objet, déterministe, pour l'E2E de la reprise des pièces.

    Armée par `POST /internal/v1/dev/deposit-failure` — profil `dev` SEULEMENT, `404` ailleurs —, elle fait échouer le dépôt qui suit `apres` dépôts réussis, UNE fois, puis se
    désarme d'elle-même. Désarmée (l'état par défaut, et le seul qu'un déploiement hors `dev` connaisse), elle est sans effet : aucune condition de panne ne s'évalue.
    """

    def __init__(self) -> None:
        self._verrou = threading.Lock()
        self._apres: int | None = None

    def armer(self, apres: int) -> None:
        with self._verrou:
            self._apres = apres

    def desarmer(self) -> None:
        with self._verrou:
            self._apres = None

    def armee(self) -> bool:
        with self._verrou:
            return self._apres is not None

    def apres(self) -> int | None:
        with self._verrou:
            return self._apres

    def doit_echouer(self) -> bool:
        with self._verrou:
            if self._apres is None:
                return False
            if self._apres == 0:
                self._apres = None
                return True
            self._apres -= 1
            return False


#: L'unique panne du processus : la veille, `/poll` et la reprise créent chacune leur `PostgrestClient`, et partagent celle-ci.
PANNE_DE_DEPOT = PanneDeDepot()


@dataclass(frozen=True)
class OutboundCredentials:
    """Ce que la base rend pour ouvrir une session SMTP — CRM-053, §14.4."""

    identity_id: str
    workspace_id: str
    host: str
    port: int
    security: str
    username: str
    from_address: str
    password: str | None


@dataclass(frozen=True)
class InboundCredentials:
    """Ce que la base rend pour ouvrir une session : les paramètres, et le secret déchiffré."""

    account_id: str
    workspace_id: str
    host: str
    port: int
    security: str
    username: str
    password: str | None


class PostgrestClient:
    """Client minimal, réservé aux quatre fonctions que `CRM-052` et `CRM-053` livrent."""

    def __init__(self, base_url: str, service_role_key: str, timeout: float = 10.0) -> None:
        self._base_url = base_url.rstrip("/")
        self._key = service_role_key
        self._timeout = timeout

    def _rpc(self, name: str, payload: dict[str, Any]) -> Any:
        requete = urllib.request.Request(
            f"{self._base_url}/rest/v1/rpc/{name}",
            data=json.dumps(payload).encode("utf-8"),
            method="POST",
            headers={
                "apikey": self._key,
                "Authorization": f"Bearer {self._key}",
                "Content-Type": "application/json",
                "Accept": "application/json",
            },
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout) as reponse:
                corps = reponse.read()
        except urllib.error.HTTPError as erreur:
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            # Ni code, ni corps : la passerelle n'a pas répondu. `0` distingue ce cas d'un refus.
            raise PostgrestError(0) from None
        return json.loads(corps) if corps else None

    def read_credentials(self, account_id: str) -> InboundCredentials | None:
        """Lit les paramètres et le mot de passe déchiffré d'un compte.

        C'est l'unique voie par laquelle un secret sort de la base, et elle n'est ouverte qu'au
        rôle `service_role` (§13.5). Un compte inconnu rend `None` — pas une exception : « ce
        compte n'existe pas » est une réponse, pas une panne.
        """

        lignes = self._rpc("mail_inbound_account_credentials", {"p_account_id": account_id})
        if not lignes:
            return None
        ligne = lignes[0]
        return InboundCredentials(
            account_id=ligne["account_id"],
            workspace_id=ligne["workspace_id"],
            host=ligne["imap_host"],
            port=int(ligne["imap_port"]),
            security=ligne["imap_security"],
            username=ligne["imap_username"],
            password=ligne["password"],
        )

    def read_outbound_credentials(self, identity_id: str) -> OutboundCredentials | None:
        """Même contrat que `read_credentials`, pour les identités sortantes (§14.4)."""

        lignes = self._rpc("mail_outbound_identity_credentials", {"p_identity_id": identity_id})
        if not lignes:
            return None
        ligne = lignes[0]
        return OutboundCredentials(
            identity_id=ligne["identity_id"],
            workspace_id=ligne["workspace_id"],
            host=ligne["smtp_host"],
            port=int(ligne["smtp_port"]),
            security=ligne["smtp_security"],
            username=ligne["smtp_username"],
            from_address=ligne["from_address"],
            password=ligne["password"],
        )

    def record_outbound_check(self, identity_id: str, status: str, error: str | None) -> str:
        return self._rpc(
            "mail_outbound_identity_record_check",
            {"p_identity_id": identity_id, "p_status": status, "p_error": error},
        )

    # ---------------------------------------------------------------------------------------
    # CRM-054 — écriture des messages, occurrences et pièces jointes, et dépôt dans Storage
    # ---------------------------------------------------------------------------------------
    #
    # LES ÉCRITURES PASSENT PAR POSTGREST EN `upsert`, ET LE DÉDOUBLONNAGE EST TENU PAR LA BASE :
    # la contrainte `(workspace_id, rfc822_message_id)` décide, pas le service. Un service qui
    # déciderait lui-même de l'unicité la perdrait au premier redémarrage concurrent.

    def _rest(
        self, methode: str, chemin: str, corps: Any = None, entetes: dict[str, str] | None = None
    ) -> tuple[int, bytes]:
        en_tetes = {
            "apikey": self._key,
            "Authorization": f"Bearer {self._key}",
            "Content-Type": "application/json",
        }
        en_tetes.update(entetes or {})
        donnees = None if corps is None else json.dumps(corps).encode("utf-8")
        requete = urllib.request.Request(
            f"{self._base_url}{chemin}", data=donnees, method=methode, headers=en_tetes
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout) as reponse:
                return reponse.status, reponse.read()
        except urllib.error.HTTPError as erreur:
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            raise PostgrestError(0) from None

    def lire_comptes_a_veiller(self) -> list[CompteAVeiller]:
        """Les comptes que la boucle de veille doit relever — `CRM-059`, §20.10.6.

        Le tri est demandé **au serveur** (`last_sync_at.asc.nullsfirst`) plutôt que refait en
        mémoire : c'est la même règle que partout ailleurs dans ce projet — ce que la base sait
        faire, le client ne le refait pas. `ordonner_comptes` le rejoue néanmoins, et ce n'est pas
        une redondance : la décision doit rester vérifiable **sans base**, et un `Protocol` peut
        être alimenté par une source qui ne trie pas.

        `secret_id` n'est pas lue pour sa valeur — un identifiant de secret n'a rien à faire dans
        ce service — mais pour sa seule PRÉSENCE : un compte sans secret ne peut pas être relevé,
        et la route `poll` rend déjà `409` dans ce cas.

        DÉFAUT RÉEL TROUVÉ EN EXÉCUTANT LA BOUCLE CONTRE LA VRAIE BASE, PAS EN LISANT LE CODE
        (CLAUDE.md §1) : la colonne réelle de `mail_inbound_accounts` (migration `0024`) s'appelle
        `secret_id`, jamais `password_secret_id` — un nom qui n'a jamais existé dans aucune
        migration. PostgREST refusait donc CHAQUE tour avec `42703` (colonne inconnue), journalisé
        en `veille_source_indisponible` : la boucle de veille livrée par `CRM-059` n'avait jamais
        relevé un seul compte, `except Exception` (ci-dessus) absorbant l'échec sans jamais le
        distinguer d'une base réellement injoignable. Les tests de `test_veille.py` ne l'attrapaient
        pas : ils alimentent `SourceComptes` par un double qui n'interroge jamais PostgREST. C'est
        la première fois que cette méthode s'exécute contre la vraie table (docs/JOURNAL.md
        décision 343 : « aucune session précédente n'avait atteint ce point »).
        """

        # `CRM-135` (§24.5) : une boîte `disabled` n'est pas demandée. `status` est lu pour l'espacement (§24.4).
        _, corps = self._rest(
            "GET",
            "/rest/v1/mail_inbound_accounts"
            "?select=id,last_sync_at,secret_id,status"
            "&status=neq.disabled"
            "&order=last_sync_at.asc.nullsfirst",
        )
        lignes = json.loads(corps) if corps else []
        comptes: list[CompteAVeiller] = []
        for ligne in lignes:
            brut = ligne.get("last_sync_at")
            comptes.append(
                CompteAVeiller(
                    identifiant=str(ligne["id"]),
                    derniere_releve=_horodatage(brut),
                    secret_present=ligne.get("secret_id") is not None,
                    statut=str(ligne.get("status") or "pending"),
                )
            )
        return comptes

    def adresses_de_service(self, workspace_id: str) -> frozenset[str]:
        """Les adresses des identités de service d'un espace (`owner_id` nul), en minuscules — `CRM-069` T6, §5.3 bis.

        Lues par une requête REST, comme la progression : seule l'adresse est lue, jamais un secret.
        """

        _, corps = self._rest(
            "GET",
            f"/rest/v1/mail_outbound_identities?workspace_id=eq.{workspace_id}&owner_id=is.null&select=from_address",
        )
        lignes = json.loads(corps) if corps else []
        return frozenset(str(ligne["from_address"]).strip().lower() for ligne in lignes if ligne.get("from_address"))

    def lire_progression(self, account_id: str) -> tuple[int, dict[str, Any]]:
        """La profondeur d'historique déclarée et la progression par dossier — `CRM-059`, §20.6.

        Lue par une requête REST et non par la RPC de secrets : `mail_inbound_account_credentials`
        rend le mot de passe déchiffré, et lui faire porter deux colonnes de configuration
        élargirait la seule voie par laquelle un secret sort de la base (§13.5). Une migration a
        aussi été écartée — `service_role` a déjà tous les privilèges sur cette table, et changer
        une RPC pour ce que `select` sait faire serait un contrat de plus à maintenir.

        Un compte inconnu rend `(0, {})` : aucun historique, aucune progression. C'est le
        comportement sûr — la relève descendra le courant du jour — et non une valeur trompeuse.
        """

        _, corps = self._rest(
            "GET",
            f"/rest/v1/mail_inbound_accounts?id=eq.{account_id}"
            "&select=backfill_months,sync_state",
        )
        lignes = json.loads(corps) if corps else []
        if not lignes:
            return 0, {}
        ligne = lignes[0]
        etat = ligne.get("sync_state")
        return int(ligne.get("backfill_months") or 0), etat if isinstance(etat, dict) else {}

    def enregistrer_progression(self, account_id: str, sync_state: dict[str, Any]) -> None:
        """Écrit la progression du backfill — `CRM-059`, §20.6 bis.2.

        L'écriture porte `sync_state` SEULE. Un `PATCH` qui emporterait `last_sync_at` mêlerait deux
        faits distincts : « jusqu'où ai-je descendu » et « quand ai-je relevé », que le §20.7
        distingue précisément pour que l'écran d'état ne les confonde pas.
        """

        self._rest(
            "PATCH",
            f"/rest/v1/mail_inbound_accounts?id=eq.{account_id}",
            {"sync_state": sync_state},
            {"Prefer": "return=minimal"},
        )

    def lire_dossiers_surveilles(self, account_id: str) -> list[str]:
        """Les dossiers que l'exploitant a déclarés pour ce compte (§15.4).

        La valeur vient de la BASE, jamais d'un défaut du service : `watch_folders` existe
        précisément pour porter la question « faut-il relever les indésirables », et y répondre
        dans le code la retirerait à l'exploitant.
        """

        _, corps = self._rest(
            "GET", f"/rest/v1/mail_inbound_accounts?id=eq.{account_id}&select=watch_folders"
        )
        lignes = json.loads(corps) if corps else []
        return list(lignes[0]["watch_folders"]) if lignes else ["INBOX"]

    def enregistrer_message(self, *, workspace_id: str, analyse: Any) -> tuple[str, bool]:
        """Insère un message, ou retrouve celui que la base connaît déjà.

        Rend `(identifiant, cree)`. `cree` distingue un message NEUF d'une seconde vue du même
        message : c'est ce qui décide si des occurrences suffisent (§4.2).
        """

        charge = {
            "workspace_id": workspace_id,
            "rfc822_message_id": analyse.rfc822_message_id,
            "from_address": analyse.from_address,
            "from_name": analyse.from_name,
            "to_addresses": analyse.to_addresses,
            "cc_addresses": analyse.cc_addresses,
            "subject": analyse.subject,
            "body_text": analyse.body_text,
            "body_html": analyse.body_html,
            # LA CHAÎNE `References` EST PERSISTÉE ICI, ET SON ABSENCE ÉTAIT UN DÉFAUT MESURÉ
            # (docs/SPEC-cards.md §16.16.2, mesures 3 à 5). L'analyse MIME la lisait déjà et
            # `auto_classify_message` la recevait pour sa règle 2, mais cette charge ne
            # la portait pas : la colonne retombait sur son `default '{}'`, `app.cle_fil` rendait
            # alors le `Message-ID` PROPRE de chaque réponse, et aucun fil ne pouvait jamais se
            # former à partir de courrier REÇU. Une réponse émise par le produit se rattachait,
            # elle, parce que `mark_outbound_email_sent` compose la chaîne en SQL — d'où un
            # groupement qui n'aurait marché que dans un sens.
            #
            # UNE LISTE, JAMAIS LE TUPLE : `json.dumps` refuse un tuple de la même façon qu'il
            # refuse un ensemble, et `analyse.references` est déjà une liste — la copie protège
            # simplement la charge d'une mutation ultérieure de l'analyse.
            "references_ids": list(analyse.references),
            "sent_at": None if analyse.sent_at is None else analyse.sent_at.isoformat(),
        }
        if analyse.corps_ignore:
            # `INC-393` (§38.6) : un message trop volumineux dit pourquoi son corps manque, et de quelle taille il était. Les deux colonnes ne s'envoient QUE dans ce cas : un message ordinaire s'écrit comme avant,
            # même devant une base où la migration manquerait.
            charge["body_skip_reason"] = analyse.corps_ignore
            charge["raw_size_bytes"] = analyse.taille_octets
        # `on_conflict` N'EST PAS FACULTATIF, ET C'EST MESURÉ : sans lui, `resolution=
        # ignore-duplicates` ne s'applique pas et PostgREST rend un `409 / 23505`. Le paramètre
        # nomme la contrainte sur laquelle l'`upsert` doit se résoudre — la clé de dédoublonnage
        # du §4.2, qui n'est pas la clé primaire. Le corps rendu est vide quand la ligne existait.
        statut, corps = self._rest(
            "POST",
            "/rest/v1/mail_messages?on_conflict=workspace_id,rfc822_message_id",
            charge,
            {"Prefer": "return=representation,resolution=ignore-duplicates"},
        )
        lignes = json.loads(corps) if corps else []
        if lignes:
            return lignes[0]["id"], True

        filtre = urllib.parse.quote(analyse.rfc822_message_id, safe="")
        _, existant = self._rest(
            "GET",
            f"/rest/v1/mail_messages?workspace_id=eq.{workspace_id}"
            f"&rfc822_message_id=eq.{filtre}&select=id",
        )
        connues = json.loads(existant) if existant else []
        if not connues:
            raise PostgrestError(statut)
        return connues[0]["id"], False

    def enregistrer_occurrence(
        self, *, message_id: str, account_id: str, folder: str, uid: int
    ) -> bool:
        """Ajoute une occurrence, ou constate qu'elle existe. Rend `True` si elle est neuve."""

        _, corps = self._rest(
            "POST",
            "/rest/v1/mail_message_occurrences?on_conflict=message_id,account_id,folder",
            {"message_id": message_id, "account_id": account_id, "folder": folder, "uid": uid},
            {"Prefer": "return=representation,resolution=ignore-duplicates"},
        )
        return bool(json.loads(corps) if corps else [])

    def classer_automatiquement(
        self, message_id: str, in_reply_to: str | None, references: list[str]
    ) -> str | None:
        """Applique les règles 1, 2 et 4 du §4.4. Rend la card retenue, ou `None`.

        LA RÈGLE VIT EN BASE, PAS ICI : le service transmet la filiation qu'il a lue et laisse
        PostgreSQL trancher. Décider côté service dupliquerait une règle métier hors de l'endroit
        où vivent toutes les autres.
        """

        resultat = self._rpc(
            "auto_classify_message",
            {
                "p_message_id": message_id,
                "p_in_reply_to": in_reply_to,
                "p_references": references or None,
            },
        )
        return resultat if isinstance(resultat, str) else None

    def reparenter_dossiers(self, account_id: str, ancien: str, nouveau: str) -> int:
        """Fait suivre en base les descendants que le serveur a déjà déplacés (§4.5)."""

        resultat = self._rpc(
            "mail_folder_map_reparent",
            {
                "p_account_id": account_id,
                "p_old_prefix": ancien,
                "p_new_prefix": nouveau,
            },
        )
        return int(resultat) if isinstance(resultat, int) else 0

    def card_folder_path(self, card_id: str) -> str | None:
        """Le chemin SOUHAITÉ du dossier d'une card — `CRM/<Track>/<Channel>/<Card>` (§4.5).

        La dérivation vit en base, avec les noms qu'elle assemble : un track se renomme par une
        mise à jour, et la règle doit être au même endroit que la donnée.
        """

        resultat = self._rpc("card_folder_path", {"p_card_id": card_id})
        return resultat if isinstance(resultat, str) else None

    def folders_to_rename(self, account_id: str) -> list[dict[str, Any]]:
        """Les dossiers dont le chemin souhaité a divergé depuis leur création (§4.5)."""

        resultat = self._rpc("folders_to_rename", {"p_account_id": account_id})
        return list(resultat) if isinstance(resultat, list) else []

    def messages_to_file(self, account_id: str) -> list[dict[str, Any]]:
        """Les messages classés dont AUCUNE occurrence n'est rangée, pour ce compte — `CRM-059` §20.5.

        La sélection vit en base (migration 32) : elle y a déjà accès à l'occurrence la plus
        ancienne de chaque message, ce qu'une seconde requête depuis le service redemanderait pour
        rien.
        """

        resultat = self._rpc("messages_to_file", {"p_account_id": account_id})
        return list(resultat) if isinstance(resultat, list) else []

    def mark_message_filed(self, message_id: str) -> None:
        """Ferme le fait qu'un message a été COPIÉ dans le dossier de sa card — `CRM-059` §20.5.

        Appelée UNIQUEMENT après une copie IMAP réussie : l'appeler à la classification enverrait
        la relève suivante croire un rangement fait qui ne l'est pas, et plus personne ne le
        reprendrait.
        """

        self._rpc("mark_message_filed", {"p_message_id": message_id})

    def enregistrer_dossier(
        self, *, account_id: str, entity_type: str, entity_id: str,
        requested_path: str, actual_path: str,
    ) -> None:
        """Écrit la correspondance, ou la met à jour si le serveur a changé d'avis.

        `merge-duplicates` et non `ignore` : un dossier renommé côté serveur doit faire suivre la
        correspondance, sans quoi le produit chercherait indéfiniment un chemin qui n'existe plus.
        """

        self._rest(
            "POST",
            "/rest/v1/mail_folder_map?on_conflict=account_id,entity_type,entity_id",
            {
                "account_id": account_id,
                "entity_type": entity_type,
                "entity_id": entity_id,
                "requested_path": requested_path,
                "actual_path": actual_path,
            },
            {"Prefer": "return=minimal,resolution=merge-duplicates"},
        )

    def enregistrer_piece(self, **champs: Any) -> None:
        self._rest(
            "POST",
            "/rest/v1/mail_attachments?on_conflict=id",
            champs,
            {"Prefer": "return=minimal,resolution=ignore-duplicates"},
        )

    def message_par_rfc822(self, workspace_id: str, rfc822_message_id: str) -> str | None:
        """L'identifiant d'un message de l'espace, par son `Message-ID` (chevrons compris, tel que la base le garde), ou `None` s'il n'a jamais été relevé — `INC-383`, §37.7 (recompte à la source)."""

        _, corps = self._rest(
            "GET",
            f"/rest/v1/mail_messages?select=id&workspace_id=eq.{workspace_id}&rfc822_message_id=eq.{urllib.parse.quote(rfc822_message_id, safe='')}",
        )
        lignes = json.loads(corps) if corps else []
        return str(lignes[0]["id"]) if lignes else None

    def message_assez_ancien(self, message_id: str, minutes: int) -> bool:
        """Vrai si le message est en base depuis au moins `minutes` minutes — `INC-383`, §37.7 : le recompte ne répare pas un message que le SERVICE est peut-être en train de traiter (un autre processus que lui).

        Le verrou par message est local au processus du service ; l'outil de recompte tourne dans un autre. Un message récent est donc laissé au service, qui le reprendra à sa prochaine relève si elle l'a interrompu.
        """

        limite = (datetime.now(UTC) - timedelta(minutes=minutes)).strftime("%Y-%m-%dT%H:%M:%SZ")
        _, corps = self._rest("GET", f"/rest/v1/mail_messages?select=id&id=eq.{message_id}&created_at=lt.{urllib.parse.quote(limite, safe='')}")
        return bool(json.loads(corps)) if corps else False

    def empreintes_des_pieces(self, message_id: str) -> list[str]:
        """Les empreintes (`sha256`) des pièces DÉJÀ enregistrées d'un message — `INC-383`, `docs/SPEC-mail-subsystem.md` §37.1.

        Une ligne par pièce, doublons compris : la comparaison avec ce que l'analyse annonce se fait AVEC multiplicité. Une seule lecture par message connu qui porte des pièces.
        """

        _, corps = self._rest("GET", f"/rest/v1/mail_attachments?select=sha256&message_id=eq.{message_id}")
        lignes = json.loads(corps) if corps else []
        return [str(ligne["sha256"]) for ligne in lignes if ligne.get("sha256")]

    def deposer_objet(self, chemin: str, contenu: bytes, mime_type: str) -> None:
        """Dépose une pièce jointe dans le bucket privé.

        `x-upsert` : deux messages peuvent porter la même pièce, et le chemin est dérivé de son
        empreinte. Refuser le second dépôt ferait échouer une relève pour une raison qui n'en est
        pas une.
        """

        if PANNE_DE_DEPOT.doit_echouer():
            # `INC-383` : l'échec armé par la route de développement — jamais atteint hors de `dev`, où rien ne l'arme.
            raise PostgrestError(502)
        requete = urllib.request.Request(
            f"{self._base_url}/storage/v1/object/mail-attachments/{chemin}",
            data=contenu,
            method="POST",
            headers={
                "apikey": self._key,
                "Authorization": f"Bearer {self._key}",
                "Content-Type": mime_type or "application/octet-stream",
                "x-upsert": "true",
            },
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout):
                return
        except urllib.error.HTTPError as erreur:
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            raise PostgrestError(0) from None

    def record_check(self, account_id: str, status: str, error: str | None) -> str:
        """Écrit le verdict du test. Rend l'horodatage que la base a posé, jamais celui du service.

        La distinction n'est pas cosmétique : l'heure d'un conteneur et celle de la base peuvent
        diverger, et c'est la seconde qui fait foi pour tout ce qui est relu ensuite.
        """

        return self._rpc(
            "mail_inbound_account_record_check",
            {"p_account_id": account_id, "p_status": status, "p_error": error},
        )

    def record_sync(self, account_id: str) -> str:
        """Date une relève allée au bout — `CRM-127`, §23.2. Rend l'horodatage posé par la base.

        Distincte de `record_check` : « quand ai-je relevé » n'est pas « quand la connexion a-t-elle été
        éprouvée » (§13.2). *`CRM-135` (§24.3)* : la base rend aussi la boîte `ok` et efface `last_error`, sauf une ligne
        `disabled`.
        """

        return self._rpc("mail_inbound_account_record_sync", {"p_account_id": account_id})

    def record_poll_failure(self, account_id: str, error: str) -> None:
        """Écrit l'échec d'une relève sur la boîte — `CRM-135`, §24.3 : `status = 'error'` et l'un des six codes.

        Ni `last_checked_at` ni `last_sync_at` ne bougent : la première porte la garde de 30 s du test (§23.3), la seconde
        la dernière relève réussie. La base laisse une ligne `disabled` intacte.
        """

        self._rpc("mail_inbound_account_record_poll_failure", {"p_account_id": account_id, "p_error": error})

    # --- Envoi sortant — `CRM-058` ------------------------------------------------------------

    def claim_outbound_emails(self, limite: int = 10) -> list[dict[str, Any]]:
        """Réserve les envois à traiter et rend ce qu'il faut pour les composer (§19.5).

        LA RÉSERVATION EST FAITE PAR LA BASE, dans la même instruction que la lecture : deux
        workers qui liraient puis marqueraient séparément enverraient deux fois le même message.
        """

        return list(self._rpc("claim_outbound_emails", {"p_limit": limite}) or [])

    def mark_outbound_email_sent(
        self,
        outbox_id: str,
        rfc822_message_id: str,
        references: list[str],
        pieces: list[dict[str, Any]] | None = None,
    ) -> str:
        """Marque l'envoi, archive le message et ses pièces, écrit la timeline — en une seule transaction."""

        return self._rpc(
            "mark_outbound_email_sent",
            {
                "p_outbox_id": outbox_id,
                "p_rfc822_message_id": rfc822_message_id,
                "p_references": references,
                "p_parts": pieces or [],
            },
        )

    def lire_objet_envoi(self, chemin: str) -> bytes | None:
        """Lit une pièce à envoyer dans `mail-outbound-attachments` (`CRM-058` tranche 2 §19 bis.4).

        `None` pour un objet absent — `400` ou `404` selon la version de l'API de stockage —, que l'envoi refuse en
        `attachment_missing`. Toute autre erreur est une panne (`PostgrestError`), qui se rejoue.
        """

        requete = urllib.request.Request(
            f"{self._base_url}/storage/v1/object/mail-outbound-attachments/{urllib.parse.quote(chemin)}",
            method="GET",
            headers={"apikey": self._key, "Authorization": f"Bearer {self._key}"},
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout) as reponse:
                return reponse.read()
        except urllib.error.HTTPError as erreur:
            if erreur.code in (400, 404):
                return None
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            raise PostgrestError(0) from None

    def prendre_extractions(self, limite: int = 10) -> list[dict[str, Any]]:
        """Prend les pièces dont le texte est à extraire (`CRM-074`, docs/SPEC-pieces-jointes.md §3).

        LA BASE PREND ET POSE LE BAIL dans la même instruction : deux boucles ne prennent jamais la même pièce.
        """

        return list(self._rpc("claim_attachment_texts", {"p_limit": limite}) or [])

    def rendre_extraction(self, attachment_id: str, statut: str, texte: str | None, tronque: bool) -> str:
        """Rend le résultat d'une extraction prise ; la base dit l'état final (`retry` peut devenir `failed`)."""

        return self._rpc(
            "record_attachment_text",
            {"p_attachment": attachment_id, "p_status": statut, "p_text": texte, "p_truncated": tronque},
        )

    def lire_piece(self, chemin: str) -> bytes | None:
        """Lit une pièce de `mail-attachments` sous la clé de service (`CRM-074` §4.1).

        `None` pour un objet absent (`400` ou `404`) ; toute autre erreur est une panne (`PostgrestError`), qui se rejoue.
        """

        requete = urllib.request.Request(
            f"{self._base_url}/storage/v1/object/mail-attachments/{urllib.parse.quote(chemin)}",
            method="GET",
            headers={"apikey": self._key, "Authorization": f"Bearer {self._key}"},
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout) as reponse:
                return reponse.read()
        except urllib.error.HTTPError as erreur:
            if erreur.code in (400, 404):
                return None
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            raise PostgrestError(0) from None

    # --- La corbeille des messages — `CRM-138` (docs/SPEC-mail-subsystem.md §29.5, §29.6) ---------------------------------

    def deplacements_a_faire(self, limite: int = 20) -> list[dict[str, Any]]:
        """Les déplacements IMAP échus, réservés pour ce lot (`for update skip locked`)."""

        return list(self._rpc("trash_moves_to_process", {"p_limit": limite}) or [])

    def enregistrer_deplacement(self, move_id: str, issue: str, erreur: str | None) -> str:
        """L'issue d'un essai — `done`, `failed` ou `retry` ; rend l'état que la base retient."""

        return str(self._rpc("trash_move_record", {"p_move_id": move_id, "p_outcome": issue, "p_error": erreur}))

    def messages_a_purger(self, limite: int = 50) -> list[dict[str, Any]]:
        """Les messages effacés depuis plus que la rétention, sans déplacement en attente, avec les objets de leurs pièces."""

        return list(self._rpc("mail_messages_to_purge", {"p_limit": limite}) or [])

    def supprimer_objet_piece(self, chemin: str) -> None:
        """Efface un objet de `mail-attachments`. Déjà absent (`400`, `404`) : rien à faire ; toute autre erreur est une
        panne (`PostgrestError`), et le message n'est pas purgé (§29.6)."""

        requete = urllib.request.Request(
            f"{self._base_url}/storage/v1/object/mail-attachments/{urllib.parse.quote(chemin)}",
            method="DELETE",
            headers={"apikey": self._key, "Authorization": f"Bearer {self._key}"},
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout):
                return None
        except urllib.error.HTTPError as erreur:
            if erreur.code in (400, 404):
                return None
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            raise PostgrestError(0) from None

    def purger_message(self, message_id: str) -> bool:
        """Supprime la ligne d'un message effacé depuis plus que la rétention, et la journalise (`purge_mail_message`)."""

        return bool(self._rpc("purge_mail_message", {"p_message_id": message_id}))

    def pieces_a_reprendre(self, limite: int = 20) -> list[dict[str, Any]]:
        """Les pièces non analysées, les plus anciennes d'abord — `CRM-143`, docs/SPEC-pieces-jointes.md §17.5."""

        return list(self._rpc("mail_attachments_to_rescan", {"p_limit": limite}) or [])

    def enregistrer_verdict(self, attachment_id: str, statut: str) -> None:
        """Écrit le verdict de la reprise ; la base n'écrit que sur une pièce encore non analysée (§17.5)."""

        self._rpc("mail_attachment_record_scan", {"p_attachment_id": attachment_id, "p_status": statut})

    def echeances_en_retard(self, avant: datetime, limite: int = 1000) -> list[datetime]:
        """Les échéances des envois `queued` dus avant `avant`, la plus ancienne d'abord — `CRM-158` §34.6.

        Seule l'échéance est lue : la supervision compte et date, elle ne nomme ni un objet ni un destinataire. La borne
        de mille lignes suffit à dire « la file vieillit » ; au-delà, le compte dit « au moins mille ».
        """

        repere = urllib.parse.quote(avant.isoformat(), safe="")
        _, corps = self._rest(
            "GET",
            "/rest/v1/mail_outbox?select=next_attempt_at&status=eq.queued"
            f"&next_attempt_at=lt.{repere}&order=next_attempt_at.asc&limit={max(1, limite)}",
        )
        lignes = json.loads(corps) if corps else []
        echeances = [_horodatage(ligne.get("next_attempt_at")) for ligne in lignes]
        return [echeance for echeance in echeances if echeance is not None]

    def abandoned_outbound_uploads(self) -> list[str]:
        """Les dépôts à effacer (§19 bis.2 point 8) — la base dit lesquels, l'API de stockage les efface."""

        return [ligne["name"] for ligne in (self._rpc("abandoned_outbound_uploads", {}) or [])]

    def effacer_objets_envoi(self, chemins: list[str]) -> None:
        """Efface des dépôts de `mail-outbound-attachments` par l'API de stockage, jamais par un `delete` SQL — qui
        laisserait le fichier dans MinIO ou S3."""

        if not chemins:
            return
        requete = urllib.request.Request(
            f"{self._base_url}/storage/v1/object/mail-outbound-attachments",
            data=json.dumps({"prefixes": chemins}).encode("utf-8"),
            method="DELETE",
            headers={
                "apikey": self._key,
                "Authorization": f"Bearer {self._key}",
                "Content-Type": "application/json",
            },
        )
        try:
            with urllib.request.urlopen(requete, timeout=self._timeout):
                return
        except urllib.error.HTTPError as erreur:
            raise PostgrestError(erreur.code) from None
        except urllib.error.URLError:
            raise PostgrestError(0) from None

    def reschedule_outbound_email(self, outbox_id: str, code: str, delai_secondes: int) -> int:
        """Remet un envoi en file après une PANNE, avec son délai (`CRM-059` §20.3)."""

        return int(
            self._rpc(
                "reschedule_outbound_email",
                {
                    "p_outbox_id": outbox_id,
                    "p_code": code,
                    "p_delay_seconds": delai_secondes,
                },
            )
            or 0
        )

    def resume_orphaned_outbound_emails(self, seuil_minutes: int = 10) -> int:
        """Repasse `queued` les envois qu'un worker mort a laissés `sending` (§20.4)."""

        return int(self._rpc("resume_orphaned_outbound_emails", {"p_threshold_minutes": seuil_minutes}) or 0)

    def mark_outbound_email_failed(self, outbox_id: str, code: str) -> None:
        """Nomme l'échec par un CODE, jamais par le texte du serveur (§13.7)."""

        self._rpc("mark_outbound_email_failed", {"p_outbox_id": outbox_id, "p_code": code})
