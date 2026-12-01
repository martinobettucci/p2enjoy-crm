# @verifies CRM-059 (docs/BACKLOG.md) — boucle de veille, source réelle des comptes à relever
# @verifies docs/SPEC-mail-subsystem.md §20.10.6 (quels comptes, dans quel ordre)
# @verifies docs/JOURNAL.md décision 348 bis (nom réel de la colonne, mesuré contre la vraie base)
# @verifies CRM-111 T2.4.2 (docs/BACKLOG.md) — le channel d'une card se lit sur son plus ancien rattachement (docs/SPEC-rattachements.md §7)
# @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 », tranche T1) — `enregistrer_message` écrit `body_skip_reason` et `raw_size_bytes` d'un message trop volumineux, et rien de plus pour un message ordinaire
#           (docs/SPEC-mail-subsystem.md §38.6 ; décision 1107)
# @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — la lecture des empreintes des pièces d'un message connu (docs/SPEC-mail-subsystem.md §37.1, §37.3)
#
# CE FICHIER N'EXISTAIT PAS : `test_veille.py` alimente `executer_un_tour` par un double de
# `SourceComptes` qui n'appelle jamais `PostgrestClient` — la DÉCISION de la veille est éprouvée,
# sa SOURCE réelle ne l'était par aucun test. `PostgrestClient.lire_comptes_a_veiller()` a donc pu
# interroger une colonne qui n'existe dans aucune migration (`password_secret_id`, au lieu de
# `secret_id` — migration `0024`) sans qu'aucune suite ne rougisse : la panne n'était visible qu'en
# exécutant la boucle contre la vraie base, ce qu'aucune session précédente n'avait fait
# (docs/JOURNAL.md décision 343). Ce fichier ferme cet angle mort en interceptant l'appel HTTP
# réel, sans dépendre d'un serveur.

from __future__ import annotations

import json
from typing import Any
from urllib.request import Request

import pytest

from mail_sync.postgrest import PostgrestClient


class FausseReponse:
    def __init__(self, corps: bytes, status: int = 200) -> None:
        self._corps = corps
        self.status = status

    def read(self) -> bytes:
        return self._corps

    def __enter__(self) -> "FausseReponse":
        return self

    def __exit__(self, *_args: object) -> None:
        return None


def _client() -> PostgrestClient:
    return PostgrestClient(base_url="http://kong-de-preuve:8000", service_role_key="cle-de-preuve")


def test_lire_comptes_a_veiller_interroge_la_vraie_colonne_secret_id(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """LA COLONNE EST `secret_id`, JAMAIS `password_secret_id` — mesuré contre `supabase/migrations/
    0024_ingestion_messages.sql`, qui ne déclare que la première. Une requête vers la seconde reçoit
    `42703` de PostgREST à chaque tour, et c'est exactement le défaut trouvé et corrigé ici."""

    requetes: list[Request] = []

    def faux_urlopen(requete: Request, timeout: float) -> FausseReponse:  # noqa: ARG001
        requetes.append(requete)
        return FausseReponse(b"[]")

    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", faux_urlopen)

    _client().lire_comptes_a_veiller()

    assert len(requetes) == 1
    url = requetes[0].full_url
    assert "select=id,last_sync_at,secret_id" in url
    assert "password_secret_id" not in url
    assert "order=last_sync_at.asc.nullsfirst" in url


def test_lire_comptes_a_veiller_traduit_la_presence_du_secret(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    corps: list[dict[str, Any]] = [
        {"id": "c1", "last_sync_at": None, "secret_id": "un-identifiant-de-secret"},
        {"id": "c2", "last_sync_at": "2026-08-11T08:00:00Z", "secret_id": None},
    ]

    def faux_urlopen(requete: Request, timeout: float) -> FausseReponse:  # noqa: ARG001
        return FausseReponse(json.dumps(corps).encode("utf-8"))

    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", faux_urlopen)

    comptes = _client().lire_comptes_a_veiller()

    assert [c.identifiant for c in comptes] == ["c1", "c2"]
    assert [c.secret_present for c in comptes] == [True, False]


# =================================================================================================
# La charge d'insertion d'un message reçu — docs/SPEC-cards.md §16.16.2
# =================================================================================================
#
# @verifies CRM-081 (docs/BACKLOG.md) — tranche 2 f, préalable mesuré du groupement
# @verifies docs/SPEC-cards.md §16.16.2 (la chaîne `References` est persistée à l'ingestion),
#           §16.16.1 mesures 3 à 5 ; docs/SPEC-mail-subsystem.md §19.3 (la colonne et son rôle)
#
# CE QUE CES DEUX TESTS ÉPROUVENT, ET QU'AUCUNE AUTRE PREUVE N'ÉPROUVAIT : la charge envoyée à
# PostgREST, et non le résultat visible d'une ingestion. Le défaut du §16.16.2 était INVISIBLE à
# toute assertion portant sur le message ingéré — la colonne existe, elle est `not null default
# '{}'`, donc l'insertion réussissait et rendait une ligne parfaitement valide. Seul le CONTENU de
# la charge dit si la chaîne de références a été transmise ou silencieusement perdue.


class _AnalyseDePreuve:
    """Le strict nécessaire de `MessageAnalyse` pour composer une charge d'insertion."""

    def __init__(self, references: list[str], corps_ignore: str | None = None, taille_octets: int | None = None) -> None:
        self.corps_ignore = corps_ignore
        self.taille_octets = taille_octets
        self.rfc822_message_id = "<reponse@client.test>"
        self.from_address = "solene@client.test"
        self.from_name = "Solène Ferrand"
        self.to_addresses = ["c-abc@crm.p2enjoy.test"]
        self.cc_addresses: list[str] = []
        self.subject = "Re: Demande de devis"
        self.body_text = "Merci."
        self.body_html = None
        self.sent_at = None
        self.references = references


def _charge_insertion(
    monkeypatch: pytest.MonkeyPatch, references: list[str], **analyse: Any
) -> dict[str, Any]:
    charges: list[dict[str, Any]] = []

    def faux_urlopen(requete: Request, timeout: float) -> FausseReponse:  # noqa: ARG001
        donnees = requete.data
        if donnees:
            charges.append(json.loads(donnees.decode()))
        return FausseReponse(b'[{"id":"11111111-1111-4111-8111-111111111111"}]')

    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", faux_urlopen)
    _client().enregistrer_message(
        workspace_id="5eed0000-0000-4000-8000-000000000001",
        analyse=_AnalyseDePreuve(references, **analyse),
    )
    assert len(charges) == 1
    return charges[0]


def test_enregistrer_message_persiste_la_chaine_de_references(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """SANS CETTE COLONNE DANS LA CHARGE, AUCUN FIL NE SE FORME À PARTIR DE COURRIER REÇU.

    Mesuré le 2026-08-19 (§16.16.1, mesures 3 et 4) : un message portant
    `References: <parent>` était ingéré avec `references_ids` = `[]`, et `app.cle_fil` rendait
    alors son `Message-ID` PROPRE — donc deux fils là où il n'y en avait qu'un.
    """

    charge = _charge_insertion(monkeypatch, ["<racine@client.test>", "<milieu@client.test>"])

    # L'ORDRE EST CELUI DE L'EN-TÊTE, et il compte : `app.cle_fil` prend le PREMIER élément
    # (§16.14.2). Le renverser rattacherait la réponse à son parent immédiat plutôt qu'à la
    # racine du fil, et le fil se couperait au deuxième aller-retour.
    assert charge["references_ids"] == ["<racine@client.test>", "<milieu@client.test>"]


def test_enregistrer_message_envoie_un_tableau_VIDE_et_jamais_null(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """Un message sans `References` porte `[]`, jamais `null`.

    LA DISTINCTION N'EST PAS COSMÉTIQUE : la colonne est `not null`, et un `null` explicite serait
    refusé par la base alors que le défaut par défaut est précisément `'{}'`. C'est aussi la forme
    que la mesure A du §16.15.1 a relevée sur les messages du seed, et sur laquelle `cleFil` au
    client comme `coalesce` au serveur s'accordent.
    """

    charge = _charge_insertion(monkeypatch, [])

    assert charge["references_ids"] == []
    assert charge["references_ids"] is not None


def test_un_message_trop_volumineux_ecrit_sa_raison_et_sa_taille_annoncee(monkeypatch: pytest.MonkeyPatch) -> None:
    """INC-393 (§38.6) : `body_skip_reason` et `raw_size_bytes` partent AVEC le message, ensemble (la contrainte de la base veut les deux ou aucun)."""

    charge = _charge_insertion(monkeypatch, [], corps_ignore="too_large", taille_octets=47_185_920)

    assert charge["body_skip_reason"] == "too_large"
    assert charge["raw_size_bytes"] == 47_185_920


def test_un_message_ordinaire_n_envoie_ni_raison_ni_taille(monkeypatch: pytest.MonkeyPatch) -> None:
    """INC-393 (§38.6) : les deux colonnes ne sont PAS dans la charge d'un message ordinaire — il s'écrit comme avant, même devant une base où la migration manquerait."""

    charge = _charge_insertion(monkeypatch, [])

    assert "body_skip_reason" not in charge and "raw_size_bytes" not in charge


def test_empreintes_des_pieces_lit_la_colonne_sha256_du_message_et_garde_les_doublons(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """INC-383 (§37.1, §37.3) : UNE lecture, sur la vraie colonne `sha256` de `mail_attachments`, bornée au message ; les doublons sont CONSERVÉS — la comparaison
    avec ce que l'analyse annonce se fait avec multiplicité, et deux pièces identiques d'un même message sont deux lignes."""

    requetes: list[Request] = []

    def faux_urlopen(requete: Request, timeout: float) -> FausseReponse:  # noqa: ARG001
        requetes.append(requete)
        return FausseReponse(json.dumps([{"sha256": "aa"}, {"sha256": "bb"}, {"sha256": "aa"}, {"sha256": None}]).encode())

    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", faux_urlopen)

    assert _client().empreintes_des_pieces("msg-42") == ["aa", "bb", "aa"]
    assert len(requetes) == 1
    assert requetes[0].get_method() == "GET"
    assert "/rest/v1/mail_attachments?select=sha256&message_id=eq.msg-42" in requetes[0].full_url


def test_message_assez_ancien_interroge_created_at_avec_une_borne_et_rend_un_booleen(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """INC-383 (§37.7) : une lecture, bornée au message et à `created_at < maintenant − N minutes` ; une ligne rendue = assez ancien."""

    requetes: list[Request] = []
    reponses = [json.dumps([{"id": "m-1"}]).encode(), b"[]"]

    def faux_urlopen(requete: Request, timeout: float) -> FausseReponse:  # noqa: ARG001
        requetes.append(requete)
        return FausseReponse(reponses[len(requetes) - 1])

    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", faux_urlopen)

    assert _client().message_assez_ancien("m-1", 15) is True
    assert _client().message_assez_ancien("m-2", 15) is False
    assert "/rest/v1/mail_messages?select=id&id=eq.m-1&created_at=lt.20" in requetes[0].full_url
