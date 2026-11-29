# @verifies CRM-071 (docs/BACKLOG.md) — tranche T3 : les vues sauvegardées par le connecteur contre le vrai Keycloak, la
#           vraie base et le vrai service `mcp`, par le parcours OAuth réel
# @verifies CRM-112 (docs/BACKLOG.md) — tranche T4.d.3 : une vue qui porte des filtres de champ — `crm_view_list` les rend
#           par libellé, `crm_card_list(view=…)` rend exactement les affaires que la base retient pour eux (décision 838)
# @verifies CRM-104 (docs/BACKLOG.md) — le catalogue du connecteur (docs/SPEC-mcp.md §9.2)
# @verifies docs/SPEC-mcp.md §13 (succès, refus par la matrice, journal écrit), §9.2 quattuordecies (la RLS de `saved_views` :
#           la vue privée d'autrui n'est jamais rendue ; les affaires d'une vue sont celles que la base retient pour ses
#           filtres) ; docs/SPEC-seed.md §32 (les deux vues du jeu)
"""Joué par `scripts/verify-mcp.sh` dans l'image `dev`, sur le réseau Compose (`CRM_MCP_INTEGRATION=1`) ; ignoré sinon.

Les vues sont celles du jeu (« Mes négociations », privée de Driss ; « Secteur public, par échéance », de l'espace) : la
preuve n'en écrit aucune. Les cases de la matrice posées pour la preuve sont retirées.

*Révisé le 2026-11-29 (`INC-378`)* : les affaires que les deux preuves lisent ne sont PLUS celles du jeu — les campagnes d'interface déplacent, endorment
et archivent les affaires de « Refonte de site », et la preuve rougissait après elles. Chacune POSE SES AFFAIRES DE SONDE (par la vraie fonction `creer_affaire`,
sous le jeton de Driss frappé comme le connecteur le frappe), les compare à la base, et les retire."""

from __future__ import annotations

import os
import time

import httpx2
import pytest
from fastmcp import Client
from fastmcp.exceptions import ToolError

from crm_mcp.jeton_interne import Identite, frapper

from .parcours_oauth import API
from .test_integration_oauth import ESPACE_SEEDE, FARIDA, MCP, _service, pytestmark  # noqa: F401
from .test_integration_recettes import DRISS, _attendre_outils, _attendre_visible, _dernier_journal, _jeton

REFONTE = "5eed0000-0000-4000-8000-000000000034"
NEGOCIATION = "5eed0000-0000-4000-8000-000000000063"
CASE = ("cards", "read")
SONDE = "tst-vues-sonde"


async def _poser_sondes(combien: int) -> list[str]:
    """`combien` affaires éveillées dans « Refonte de site », créées par la vraie fonction sous le jeton de Driss ; rendues par identifiant, dans l'ordre."""
    await _retirer_sondes()
    jeton = frapper(os.environ["JWT_SECRET"], Identite(DRISS[1], None, None, True, False, None), int(time.time()))
    identifiants: list[str] = []
    async with httpx2.AsyncClient(timeout=10) as http:
        for rang in range(combien):
            reponse = await http.post(f"{API}/rest/v1/rpc/creer_affaire", json={"p_channel": REFONTE, "p_titre": f"{SONDE} {rang}"}, headers={
                "apikey": os.environ["SUPABASE_ANON_KEY"], "Authorization": f"Bearer {jeton}"})
            assert reponse.status_code == 200, reponse.text
            identifiants.append(reponse.json())
    return identifiants


async def _a_l_etape(sondes: list[str], etape: str) -> None:
    """Place les affaires de sonde à l'étape voulue : une ÉCRITURE DE SERVICE sur leur rattachement, la sonde n'éprouve pas les transitions du workflow."""
    for sonde in sondes:
        reponse = await _service("PATCH", "/card_placements", params={"card_id": f"eq.{sonde}", "channel_id": f"eq.{REFONTE}"}, json={"current_step_id": etape})
        assert reponse.status_code in (200, 204), reponse.text


async def _retirer_sondes() -> None:
    # La cascade emporte les lignes satellites (rattachement, événements).
    await _service("DELETE", "/cards", params={"title": f"like.{SONDE}*"})


async def _poser(qui) -> None:
    ligne = {"sub": qui[1], "workspace_id": ESPACE_SEEDE, "family": CASE[0], "action": CASE[1]}
    assert (await _service("POST", "/mcp_grants", json=ligne)).status_code == 201


async def _retirer(qui) -> None:
    await _service("DELETE", "/mcp_grants", params={"sub": f"eq.{qui[1]}", "family": f"eq.{CASE[0]}", "action": f"eq.{CASE[1]}"})


async def test_sans_la_case_consulter_les_vues_n_existent_pas():
    async with Client(f"{MCP}/mcp", auth=await _jeton(DRISS)) as client:
        await _attendre_outils(client, lambda noms: "crm_view_list" not in noms, "crm_view_list visible sans droit")
        with pytest.raises(ToolError):
            await client.call_tool("crm_view_list", {"channel_id": REFONTE})


async def test_driss_lit_sa_vue_et_celle_de_l_espace_et_liste_les_affaires_de_sa_vue():
    sondes = await _poser_sondes(1)
    await _a_l_etape(sondes, NEGOCIATION)
    await _poser(DRISS)
    try:
        async with Client(f"{MCP}/mcp", auth=await _jeton(DRISS)) as client:
            await _attendre_visible(client, "crm_view_list")
            vues = (await client.call_tool("crm_view_list", {"channel_id": REFONTE})).structured_content["views"]
            assert await _dernier_journal(DRISS[1]) == ("crm_view_list", "ok")
            par_nom = {v["name"]: v for v in vues}
            assert par_nom["Mes négociations"]["visibility"] == "private"
            assert par_nom["Mes négociations"]["filters"]["step"] == "Négociation"
            assert par_nom["Secteur public, par échéance"]["visibility"] == "workspace"
            assert par_nom["Secteur public, par échéance"]["filters"]["label"] == "Secteur public"

            liste = (await client.call_tool("crm_card_list", {"workspace": "p2enjoy", "view": "mes négociations"})).structured_content
            assert liste["view"]["name"] == "Mes négociations"
            # Les mêmes affaires que la base retient pour les filtres de la vue : le channel, l'étape, éveillées.
            attendues = (await _service("GET", "/card_placements", params={
                "channel_id": f"eq.{REFONTE}", "current_step_id": f"eq.{NEGOCIATION}", "archived_at": "is.null",
                "snoozed_until": "is.null", "select": "card_id",
            })).json()
            assert sorted(c["id"] for c in liste["cards"]) == sorted(a["card_id"] for a in attendues)
            assert sondes[0] in [c["id"] for c in liste["cards"]], "l'affaire de sonde, posée en négociation, est dans la vue"

            with pytest.raises(ToolError, match="No saved view named 'Revue du lundi'"):
                await client.call_tool("crm_card_list", {"workspace": "p2enjoy", "view": "Revue du lundi"})
    finally:
        await _retirer(DRISS)
        await _retirer_sondes()


async def test_la_lectrice_ne_lit_jamais_la_vue_privee_de_driss():
    await _poser(FARIDA)
    try:
        async with Client(f"{MCP}/mcp", auth=await _jeton(FARIDA)) as client:
            await _attendre_visible(client, "crm_view_list")
            vues = (await client.call_tool("crm_view_list", {"channel_id": REFONTE})).structured_content["views"]
            assert [v["name"] for v in vues] == ["Secteur public, par échéance"]
            with pytest.raises(ToolError, match="No saved view named 'Mes négociations'"):
                await client.call_tool("crm_card_list", {"workspace": "p2enjoy", "view": "Mes négociations"})
    finally:
        await _retirer(FARIDA)


# --- `CRM-112` T4.d.3 : une vue qui porte des filtres de champ ------------------------------------------------------

PREFIXE = "tst-t4d3"


async def _ranger_filtres_communs() -> None:
    await _service("DELETE", "/saved_views", params={"name": f"like.{PREFIXE}*"})
    champs = (await _service("GET", "/card_common_fields", params={"key": f"like.{PREFIXE}*", "select": "id"})).json()
    for champ in champs:
        await _service("DELETE", "/card_common_field_values", params={"field_id": f"eq.{champ['id']}"})
        await _service("DELETE", "/card_common_fields", params={"id": f"eq.{champ['id']}"})


async def test_une_vue_aux_filtres_de_champ_rend_les_memes_affaires_que_la_base():
    await _ranger_filtres_communs()
    sondes = await _poser_sondes(2)
    await _poser(DRISS)
    try:
        creation = (await _service("POST", "/card_common_fields", json=[
            {"workspace_id": ESPACE_SEEDE, "key": f"{PREFIXE}-secteur", "label": "Secteur (sonde)", "type": "select",
             "options": {"choices": [{"key": "btp", "label": "BTP"}, {"key": "sante", "label": "Santé"}]}},
            {"workspace_id": ESPACE_SEEDE, "key": f"{PREFIXE}-signe", "label": "Signé (sonde)", "type": "checkbox", "options": {}},
        ]))
        assert creation.status_code == 201, creation.text
        champs = (await _service("GET", "/card_common_fields", params={"key": f"like.{PREFIXE}*", "select": "id,key"})).json()
        secteur = next(c["id"] for c in champs if c["key"].endswith("secteur"))
        signe = next(c["id"] for c in champs if c["key"].endswith("signe"))
        a, b = sondes
        # A : BTP, sans case ; B : BTP, signé — la vue retient BTP ET case vide : A seule.
        reponse = await _service("POST", "/card_common_field_values", json=[
            {"card_id": a, "field_id": secteur, "workspace_id": ESPACE_SEEDE, "value": "btp"},
            {"card_id": b, "field_id": secteur, "workspace_id": ESPACE_SEEDE, "value": "btp"},
            {"card_id": b, "field_id": signe, "workspace_id": ESPACE_SEEDE, "value": True},
        ])
        assert reponse.status_code == 201, reponse.text
        vue = await _service("POST", "/saved_views", json={
            "workspace_id": ESPACE_SEEDE, "channel_id": REFONTE, "owner_id": DRISS[1], "name": f"{PREFIXE} BTP à signer",
            "visibility": "private",
            "filters": {"common_fields": {f"{PREFIXE}-secteur": {"any_of": ["btp"]}, f"{PREFIXE}-signe": {"is": "empty"}}},
        })
        assert vue.status_code == 201, vue.text

        async with Client(f"{MCP}/mcp", auth=await _jeton(DRISS)) as client:
            await _attendre_visible(client, "crm_view_list")
            vues = (await client.call_tool("crm_view_list", {"channel_id": REFONTE})).structured_content["views"]
            la_vue = next(v for v in vues if v["name"] == f"{PREFIXE} BTP à signer")
            assert la_vue["filters"]["fields"] == [
                {"field": "Secteur (sonde)", "key": f"{PREFIXE}-secteur", "any_of": ["btp"]},
                {"field": "Signé (sonde)", "key": f"{PREFIXE}-signe", "is": "empty"},
            ]
            liste = (await client.call_tool(
                "crm_card_list", {"workspace": "p2enjoy", "view": f"{PREFIXE} BTP à signer"}
            )).structured_content
            assert [c["id"] for c in liste["cards"]] == [a], "BTP et case vide : l'affaire A seule, comme à l'écran"
    finally:
        await _retirer(DRISS)
        await _ranger_filtres_communs()
        await _retirer_sondes()

