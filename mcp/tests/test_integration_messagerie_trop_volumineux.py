# @verifies CRM-104 (docs/BACKLOG.md) — les deux outils de lecture de messages de la famille `messagerie` contre la vraie pile (docs/SPEC-mcp.md §9.2 decies ; la famille `mail`, action `read`)
# @verifies INC-393 (docs/BACKLOG.md « Correctifs — INC-393 et INC-394 ») — tranche T4 : un message trop volumineux contre le vrai Keycloak, la vraie base et le vrai service `mcp`, par le parcours OAuth réel —
#           `crm_card_mail_list` et `crm_mail_get` rendent `body_skip_reason` et `raw_size_bytes`, un extrait et un corps vides, aucune pièce ; un message ordinaire rend `null` pour les deux ; le message trop volumineux
#           du SEED (déposé par SMTP, relevé par le vrai service) se lit sous le jeton de l'administratrice ; famille `mail`, action `read` (aucune case nouvelle)
# @verifies docs/SPEC-mcp.md §9.2 « Un message trop volumineux se lit sans corps », §13 ; docs/SPEC-mail-subsystem.md §38.9, §38.11 (preuve 9) ; docs/SPEC-seed.md §60 ; décisions 1107 et 1111
"""Joué par `scripts/verify-mcp.sh` dans l'image `dev`, sur le réseau Compose (`CRM_MCP_INTEGRATION=1`) ; ignoré sinon.

La preuve pose son propre message trop volumineux sous la clé de service — dans c1, que Driss lit — par la table elle-même, dont les contraintes (la raison et la taille vont ensemble) font foi, et le retire à la fin.
Le message du seed, lui, n'est pas posé : il existe déjà, venu du vrai chemin."""

from __future__ import annotations

import uuid

import httpx2
from fastmcp import Client

from .parcours_oauth import API, CAMILLE, CLE_SERVICE
from .test_integration_budgets import _manquantes
from .test_integration_contacts import _poser, _retirer
from .test_integration_oauth import MCP, _service, pytestmark  # noqa: F401
from .test_integration_recettes import DRISS, _attendre_visible, _jeton

ESPACE = "5eed0000-0000-4000-8000-000000000001"
CARD_C1 = "5eed0000-0000-4000-8000-0000000000c1"
MARQUE = "inc393-mcp"
TAILLE_ANNONCEE = 47_185_920
MESSAGE_DU_SEED = "<seed-message-trop-volumineux@p2enjoy.test>"
CASES = [("mail", "read")]


async def _poser_message_gros() -> str:
    service = {"apikey": CLE_SERVICE, "Authorization": f"Bearer {CLE_SERVICE}", "Prefer": "return=representation"}
    async with httpx2.AsyncClient(timeout=10) as http:
        pose = await http.post(f"{API}/rest/v1/mail_messages", headers=service, json={
            "workspace_id": ESPACE, "rfc822_message_id": f"<{MARQUE}-{uuid.uuid4()}@exemple.test>", "card_id": CARD_C1,
            "classification": "manual", "direction": "inbound", "from_address": "archives@exemple.test",
            "subject": "Export complet — preuve INC-393", "body_skip_reason": "too_large", "raw_size_bytes": TAILLE_ANNONCEE})
        assert pose.status_code == 201, pose.text
        return pose.json()[0]["id"]


async def _nettoyer() -> None:
    await _service("DELETE", "/mail_messages", params={"rfc822_message_id": f"like.<{MARQUE}-*"})


async def test_driss_lit_un_message_trop_volumineux_dans_le_fil_et_en_detail():
    await _nettoyer()
    posees = await _manquantes(DRISS, CASES)
    await _poser(DRISS, posees)
    try:
        message = await _poser_message_gros()
        async with Client(f"{MCP}/mcp", auth=await _jeton(DRISS)) as client:
            await _attendre_visible(client, "crm_mail_get")
            fil = (await client.call_tool("crm_card_mail_list", {"card_id": CARD_C1, "limit": 100})).structured_content
            [gros] = [m for m in fil["messages"] if m["id"] == message]
            assert (gros["body_skip_reason"], gros["raw_size_bytes"]) == ("too_large", TAILLE_ANNONCEE)
            assert (gros["excerpt"], gros["attachments"]) == ("", [])
            assert gros["subject"] == "Export complet — preuve INC-393" and gros["from"]["address"] == "archives@exemple.test"
            ordinaires = [m for m in fil["messages"] if m["id"] != message]
            assert ordinaires and all((m["body_skip_reason"], m["raw_size_bytes"]) == (None, None) for m in ordinaires)

            lu = (await client.call_tool("crm_mail_get", {"message_id": message})).structured_content
            assert (lu["body_skip_reason"], lu["raw_size_bytes"]) == ("too_large", TAILLE_ANNONCEE)
            assert (lu["body"], lu["body_from_html"], lu["attachments"]) == ("", False, [])
            ordinaire = (await client.call_tool("crm_mail_get", {"message_id": ordinaires[0]["id"]})).structured_content
            assert (ordinaire["body_skip_reason"], ordinaire["raw_size_bytes"]) == (None, None)
    finally:
        await _retirer(DRISS, posees)
        await _nettoyer()


async def test_camille_lit_le_message_trop_volumineux_du_seed_deposé_par_le_vrai_chemin():
    seed = (await _service("GET", "/mail_messages", params={
        "rfc822_message_id": f"eq.{MESSAGE_DU_SEED}", "select": "id,body_skip_reason,raw_size_bytes"})).json()
    assert len(seed) == 1, "le message trop volumineux du seed (docs/SPEC-seed.md §60) est absent : le seed est-il rejoué ?"
    assert seed[0]["body_skip_reason"] == "too_large"
    posees = await _manquantes(CAMILLE, CASES)
    await _poser(CAMILLE, posees)
    try:
        async with Client(f"{MCP}/mcp", auth=await _jeton(CAMILLE)) as client:
            await _attendre_visible(client, "crm_mail_get")
            lu = (await client.call_tool("crm_mail_get", {"message_id": seed[0]["id"]})).structured_content
            assert lu["body_skip_reason"] == "too_large"
            assert lu["raw_size_bytes"] == seed[0]["raw_size_bytes"] and lu["raw_size_bytes"] > 40 * 1024 * 1024
            assert (lu["body"], lu["attachments"]) == ("", [])
            assert lu["subject"] == "Export complet de la boîte — archive trop volumineuse"
    finally:
        await _retirer(CAMILLE, posees)
