# @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — la route de développement qui fait échouer UN dépôt d'objet, pour que l'E2E
#           de la reprise des pièces ait son échec déterministe (docs/SPEC-mail-subsystem.md §37, preuves exigées ; docs/JOURNAL.md décision 1078)
#
# La route n'existe qu'en profil `dev` (`404` ailleurs, comme `/internal/v1/dev/outbox-loop/hold`) ; l'échec armé est UNIQUE — le dépôt suivant réussit — et se désarme.

from __future__ import annotations

import pytest
from fastapi.testclient import TestClient

from conftest import TEST_TOKEN
from mail_sync.app import create_app
from mail_sync.postgrest import PANNE_DE_DEPOT, PostgrestClient, PostgrestError


class FausseReponse:
    status = 200

    def read(self) -> bytes:
        return b""

    def __enter__(self) -> "FausseReponse":
        return self

    def __exit__(self, *_args: object) -> None:
        return None


@pytest.fixture(autouse=True)
def panne_desarmee():  # type: ignore[no-untyped-def]
    PANNE_DE_DEPOT.desarmer()
    yield
    PANNE_DE_DEPOT.desarmer()


def _client() -> PostgrestClient:
    return PostgrestClient(base_url="http://kong-de-preuve:8000", service_role_key="cle-de-preuve")


def test_un_depot_armé_echoue_une_fois_apres_n_reussites_puis_tout_repasse(monkeypatch) -> None:  # type: ignore[no-untyped-def]
    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", lambda _requete, timeout: FausseReponse())  # noqa: ARG005
    client = _client()
    PANNE_DE_DEPOT.armer(apres=1)

    client.deposer_objet("a", b"1", "application/pdf")  # la première réussit
    with pytest.raises(PostgrestError) as erreur:
        client.deposer_objet("b", b"2", "application/pdf")  # la deuxième échoue
    assert erreur.value.status_code == 502
    client.deposer_objet("c", b"3", "application/pdf")  # l'échec était UNIQUE
    client.deposer_objet("d", b"4", "application/pdf")


def test_sans_armement_aucun_depot_n_echoue(monkeypatch) -> None:  # type: ignore[no-untyped-def]
    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", lambda _requete, timeout: FausseReponse())  # noqa: ARG005
    for chemin in ("a", "b", "c"):
        _client().deposer_objet(chemin, b"x", "application/pdf")


def test_desarmer_annule_l_echec_en_attente(monkeypatch) -> None:  # type: ignore[no-untyped-def]
    monkeypatch.setattr("mail_sync.postgrest.urllib.request.urlopen", lambda _requete, timeout: FausseReponse())  # noqa: ARG005
    PANNE_DE_DEPOT.armer(apres=0)
    PANNE_DE_DEPOT.desarmer()
    _client().deposer_objet("a", b"x", "application/pdf")


def test_les_routes_n_existent_qu_en_developpement_et_exigent_le_jeton(settings_factory) -> None:  # type: ignore[no-untyped-def]
    en_tetes = {"Authorization": f"Bearer {TEST_TOKEN}"}
    with TestClient(create_app(settings_factory("dev"))) as client:
        assert client.post("/internal/v1/dev/deposit-failure", json={"after": 1}).status_code == 401
        reponse = client.post("/internal/v1/dev/deposit-failure", json={"after": 1}, headers=en_tetes)
        assert reponse.status_code == 200 and reponse.json() == {"armed": True, "after": 1}
        assert client.post("/internal/v1/dev/deposit-failure", json={"after": -1}, headers=en_tetes).status_code == 422
        assert client.post("/internal/v1/dev/deposit-failure", json={"after": 1, "autre": 1}, headers=en_tetes).status_code == 422
        reponse = client.delete("/internal/v1/dev/deposit-failure", headers=en_tetes)
        assert reponse.status_code == 200 and reponse.json() == {"armed": False, "after": None}
    with TestClient(create_app(settings_factory("prod"))) as client:
        assert client.post("/internal/v1/dev/deposit-failure", json={"after": 1}, headers=en_tetes).status_code == 404
        assert client.delete("/internal/v1/dev/deposit-failure", headers=en_tetes).status_code == 404
    assert PANNE_DE_DEPOT.armee() is False, "la route de production n'a rien armé"


def test_la_route_arme_la_panne_du_processus(settings_factory) -> None:  # type: ignore[no-untyped-def]
    en_tetes = {"Authorization": f"Bearer {TEST_TOKEN}"}
    with TestClient(create_app(settings_factory("dev"))) as client:
        client.post("/internal/v1/dev/deposit-failure", json={"after": 2}, headers=en_tetes)
        assert PANNE_DE_DEPOT.armee() is True
