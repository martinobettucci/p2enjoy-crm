# @verifies CRM-130 (docs/BACKLOG.md) — tranche T5 : les six outils des couloirs du board contre le vrai Keycloak, la vraie base et le vrai service
#           `mcp`, par le parcours OAuth réel — l'administratrice crée, lit, modifie, importe, retire et supprime ; l'aperçu et l'effectif sont ceux de la
#           base ; l'exclusivité est dite ; le business developer et la lectrice sont refusés par le CRM malgré la case ouverte ; la case fermée retire l'outil
# @verifies docs/SPEC-mcp.md §9.2 « Les couloirs du board », §13 (par outil : succès, refus par la matrice, refus par le CRM malgré la matrice ouverte,
#           journal écrit sans argument) ; docs/SPEC-couloirs.md §4.3 (l'exclusivité), §5, §8 (qui peut quoi), §9 ; docs/JOURNAL.md décision 1032
"""Joué par `scripts/verify-mcp.sh` dans l'image `dev`, sur le réseau Compose (`CRM_MCP_INTEGRATION=1`) ; ignoré sinon.

Les couloirs et les affaires de la preuve portent le préfixe `tst-t5` et sont retirés par la clé de service avant et après ; les cases de la matrice posées
pour la preuve sont retirées. Le channel est « Refonte de site » : la preuve n'y laisse rien, et le jeu des couloirs (`CRM-130` T4) emploie un autre channel."""

from __future__ import annotations

import os
import time

import httpx2
import pytest
from fastmcp import Client
from fastmcp.exceptions import ToolError

from crm_mcp.jeton_interne import Identite, frapper

from .parcours_oauth import API
from .test_integration_oauth import ESPACE_SEEDE, MCP, _service, pytestmark  # noqa: F401
from .test_integration_recettes import DRISS, _attendre_outils, _attendre_visible, _dernier_journal, _jeton

CAMILLE = ("admin", "5eed0000-0000-4000-8000-000000000011")
FARIDA = ("viewer", "5eed0000-0000-4000-8000-000000000013")
REFONTE = "5eed0000-0000-4000-8000-000000000034"
PREFIXE = "tst-t5"
STRUCTURE = [("structure", a) for a in ("read", "create", "update", "delete")]


async def _poser(qui, cases) -> None:
    lignes = [{"sub": qui[1], "workspace_id": ESPACE_SEEDE, "family": f, "action": a} for f, a in cases]
    assert (await _service("POST", "/mcp_grants", json=lignes)).status_code == 201


async def _retirer(qui, cases) -> None:
    for famille, action in cases:
        await _service("DELETE", "/mcp_grants", params={"sub": f"eq.{qui[1]}", "family": f"eq.{famille}", "action": f"eq.{action}"})


async def _nettoyer() -> None:
    await _service("DELETE", "/lanes", params={"name": f"like.{PREFIXE}*"})
    await _service("DELETE", "/cards", params={"title": f"like.{PREFIXE}*"})


async def _rpc(qui, fonction: str, arguments: dict):
    """La vraie fonction de la base, sous le jeton de la personne frappé comme le connecteur le frappe : ce que l'écran lit."""
    jeton = frapper(os.environ["JWT_SECRET"], Identite(qui[1], None, None, True, False, None), int(time.time()))
    async with httpx2.AsyncClient(timeout=15) as http:
        return await http.post(f"{API}/rest/v1/rpc/{fonction}", json=arguments, headers={"apikey": os.environ["SUPABASE_ANON_KEY"], "Authorization": f"Bearer {jeton}"})


async def _sondes(combien: int) -> list[str]:
    identifiants = []
    for rang in range(combien):
        reponse = await _rpc(CAMILLE, "creer_affaire", {"p_channel": REFONTE, "p_titre": f"{PREFIXE} sonde {rang}"})
        assert reponse.status_code == 200, reponse.text
        identifiants.append(reponse.json())
    return identifiants


async def _couloirs_en_base(qui) -> dict[str, dict]:
    reponse = await _rpc(qui, "board_lanes", {"p_channel": REFONTE})
    assert reponse.status_code == 200, reponse.text
    return {l["lane_id"]: l for l in reponse.json()}


async def _lanes_nommes() -> list[dict]:
    return (await _service("GET", "/lanes", params={"name": f"like.{PREFIXE}*", "select": "id,name,scope,kind"})).json()


async def test_l_administratrice_cree_lit_modifie_importe_retire_et_supprime_les_couloirs():
    await _nettoyer()
    await _poser(CAMILLE, STRUCTURE)
    try:
        sondes = await _sondes(2)
        async with Client(f"{MCP}/mcp", auth=await _jeton(CAMILLE)) as client:
            await _attendre_visible(client, "crm_lane_delete")

            async def appeler(outil: str, arguments: dict) -> dict:
                resultat = (await client.call_tool(outil, arguments)).structured_content
                assert await _dernier_journal(CAMILLE[1]) == (outil, "ok"), outil
                return resultat

            # L'aperçu : le compte de la base, sous le même jeton.
            apercu = await appeler("crm_lane_rule_preview", {"channel_id": REFONTE, "rule": {"inactive_for_days": 36}})
            direct = await _rpc(CAMILLE, "lane_rule_preview", {"p_channel": REFONTE, "p_rule": {"inactive_for_days": 36}})
            assert apercu["count"] == direct.json(), "l'outil rend le compte que la base rend à l'écran"

            # Un couloir par règle, de portée channel, qui retient les affaires de sonde (créées à l'instant).
            regle = (await appeler("crm_lane_create", {
                "workspace": "p2enjoy", "kind": "rule", "name": f"{PREFIXE} règle", "rule": {"search": f"{PREFIXE} sonde"}, "channel_id": REFONTE,
            }))["lane"]
            assert regle["scope"] == "channel" and regle["rule_text"] == f"recherche « {PREFIXE} sonde »"

            # Deux couloirs manuels ; l'exclusivité est dite quand une affaire change de manuel.
            premier = (await appeler("crm_lane_create", {
                "workspace": "p2enjoy", "kind": "manual", "name": f"{PREFIXE} premier", "channel_id": REFONTE, "card_ids": sondes,
            }))["lane"]
            second = (await appeler("crm_lane_create", {"workspace": "p2enjoy", "kind": "manual", "name": f"{PREFIXE} second", "channel_id": REFONTE}))["lane"]
            maj = await appeler("crm_lane_update", {"lane_id": second["lane_id"], "channel_id": REFONTE, "add_card_ids": [sondes[0]], "to_top": True})
            assert maj["moved_from_other_lanes"] == 1 and maj["done"] == ["add_card_ids", "order"]

            # La même réponse que l'écran : l'effectif et l'ordre de la liste sont ceux de la base.
            liste = await appeler("crm_lane_list", {"channel_id": REFONTE})
            base = await _couloirs_en_base(CAMILLE)
            assert [c["lane_id"] for c in liste["lanes"]] == [l["lane_id"] for l in sorted(base.values(), key=lambda l: (float(l["position"]), l["lane_id"]))]
            membres = {c["lane_id"]: c["member_count"] for c in liste["lanes"]}
            assert membres == {i: l["member_count"] for i, l in base.items()}
            assert membres[premier["lane_id"]] == 1 and membres[second["lane_id"]] == 1, "une affaire par manuel : l'autre a quitté le premier"
            assert liste["lanes"][0]["lane_id"] == second["lane_id"], "to_top : le second couloir est en tête du channel"

            # Modifier : le nom, la règle, un retrait ; un manuel n'a pas de règle (refus du CRM, rien n'est écrit).
            await appeler("crm_lane_update", {"lane_id": regle["lane_id"], "name": f"{PREFIXE} règle 2", "rule": {"search": f"{PREFIXE} autre"}})
            # Retirer une affaire d'un AUTRE couloir que celui qu'on nomme est refusé, et le couloir où elle est n'a pas bougé (`lane_unplace` n'a pas d'argument
            # de couloir : l'outil le vérifie avant d'écrire) — revue de 7a, F1.
            with pytest.raises(ToolError, match=f"card_not_in_lane.*{sondes[1]}.*Nothing was changed"):
                await client.call_tool("crm_lane_update", {"lane_id": second["lane_id"], "channel_id": REFONTE, "remove_card_ids": [sondes[1]]})
            apres = await _couloirs_en_base(CAMILLE)
            assert apres[premier["lane_id"]]["member_count"] == 1, "« premier » garde son affaire : l'outil n'a vidé aucun autre couloir"
            retrait = await appeler("crm_lane_update", {"lane_id": second["lane_id"], "channel_id": REFONTE, "remove_card_ids": [sondes[0]]})
            assert retrait["done"] == ["remove_card_ids"] and retrait["lane"]["member_count"] == 0
            with pytest.raises(ToolError, match="rule_on_manual_lane"):
                await client.call_tool("crm_lane_update", {"lane_id": second["lane_id"], "rule": {"search": "x"}})
            assert await _dernier_journal(CAMILLE[1]) == ("crm_lane_update", "crm_denied")

            # Un couloir de track : créé, importé dans le channel, retiré du channel (il reste défini), puis supprimé pour tous.
            track = (await _service("GET", "/channels", params={"id": f"eq.{REFONTE}", "select": "track_id"})).json()[0]["track_id"]
            partage = (await appeler("crm_lane_create", {"workspace": "p2enjoy", "kind": "manual", "name": f"{PREFIXE} partagé", "track_id": track}))["lane"]
            assert partage["scope"] == "track" and partage["channel_count"] == 0
            importe = (await appeler("crm_lane_import", {"channel_id": REFONTE, "lane_id": partage["lane_id"]}))["lane"]
            assert importe["is_imported"] is True and importe["channel_count"] == 1
            with pytest.raises(ToolError, match="channel_or_scope_required"):
                await client.call_tool("crm_lane_delete", {"lane_id": partage["lane_id"]})
            assert partage["lane_id"] in {l["id"] for l in await _lanes_nommes()}, "refusé : jamais une suppression par défaut"
            retire = await appeler("crm_lane_delete", {"lane_id": partage["lane_id"], "channel_id": REFONTE})
            assert retire["unlinked"] is True and retire["deleted"] is False
            assert partage["lane_id"] in {l["id"] for l in await _lanes_nommes()}, "retiré d'un channel : le couloir reste défini"
            supprime = await appeler("crm_lane_delete", {"lane_id": partage["lane_id"], "for_all_channels": True})
            assert supprime["deleted"] is True
            assert partage["lane_id"] not in {l["id"] for l in await _lanes_nommes()}

            # Un couloir de channel se supprime ; ses affaires, elles, ne sont pas touchées.
            for couloir in (regle, premier, second):
                assert (await appeler("crm_lane_delete", {"lane_id": couloir["lane_id"]}))["deleted"] is True
            assert await _lanes_nommes() == []
            restantes = (await _service("GET", "/cards", params={"title": f"like.{PREFIXE}*", "select": "id", "deleted_at": "is.null"})).json()
            assert {c["id"] for c in restantes} == set(sondes)
    finally:
        await _nettoyer()
        await _retirer(CAMILLE, STRUCTURE)


async def test_le_business_developer_est_refuse_par_le_crm_malgre_la_case_ouverte_pour_un_couloir_d_espace():
    await _nettoyer()
    await _poser(DRISS, STRUCTURE)
    try:
        async with Client(f"{MCP}/mcp", auth=await _jeton(DRISS)) as client:
            await _attendre_visible(client, "crm_lane_create")
            # Un couloir de portée espace est réservé à l'administrateur : la case ouvre l'outil, la base refuse, le refus est uniforme.
            with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre"):
                await client.call_tool("crm_lane_create", {"workspace": "p2enjoy", "kind": "manual", "name": f"{PREFIXE} général"})
            assert await _dernier_journal(DRISS[1]) == ("crm_lane_create", "crm_denied")
            assert await _lanes_nommes() == [], "rien n'a été écrit"
            # Un couloir de channel, lui, est à qui écrit les affaires du channel.
            cree = (await client.call_tool("crm_lane_create", {"workspace": "p2enjoy", "kind": "manual", "name": f"{PREFIXE} driss", "channel_id": REFONTE})).structured_content
            assert await _dernier_journal(DRISS[1]) == ("crm_lane_create", "ok")
            assert cree["lane"]["scope"] == "channel"
            # Un couloir général, posé par l'administratrice : il ne le modifie ni ne le supprime pour tous — le CRM refuse malgré les cases ouvertes (SPEC-mcp §9.2).
            reponse = await _rpc(CAMILLE, "lane_create", {"p_scope": "workspace", "p_target": ESPACE_SEEDE, "p_kind": "manual", "p_name": f"{PREFIXE} général d'admin"})
            assert reponse.status_code == 200, reponse.text
            general = reponse.json()
            with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre"):
                await client.call_tool("crm_lane_update", {"lane_id": general, "name": f"{PREFIXE} volé"})
            assert await _dernier_journal(DRISS[1]) == ("crm_lane_update", "crm_denied")
            with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre"):
                await client.call_tool("crm_lane_delete", {"lane_id": general, "for_all_channels": True})
            assert await _dernier_journal(DRISS[1]) == ("crm_lane_delete", "crm_denied")
            assert [l["name"] for l in await _lanes_nommes() if l["id"] == general] == [f"{PREFIXE} général d'admin"], "le couloir général existe encore, sous son nom"
    finally:
        await _nettoyer()
        await _retirer(DRISS, STRUCTURE)


async def test_la_lectrice_ne_cree_pas_de_couloir_et_la_case_fermee_retire_les_outils_d_ecriture():
    await _nettoyer()
    await _poser(FARIDA, STRUCTURE)
    try:
        async with Client(f"{MCP}/mcp", auth=await _jeton(FARIDA)) as client:
            await _attendre_visible(client, "crm_lane_create")
            with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre"):
                await client.call_tool("crm_lane_create", {"workspace": "p2enjoy", "kind": "manual", "name": f"{PREFIXE} lectrice", "channel_id": REFONTE})
            assert await _dernier_journal(FARIDA[1]) == ("crm_lane_create", "crm_denied")
            assert await _lanes_nommes() == []
            # Elle lit les couloirs du channel : la lecture est celle de la base.
            lu = (await client.call_tool("crm_lane_list", {"channel_id": REFONTE})).structured_content
            assert lu["channel_id"] == REFONTE
            # Elle ne modifie pas un couloir de channel qu'elle lit : la base refuse, le refus est uniforme, le couloir n'a pas changé.
            reponse = await _rpc(CAMILLE, "lane_create", {"p_scope": "channel", "p_target": REFONTE, "p_kind": "manual", "p_name": f"{PREFIXE} à lire"})
            assert reponse.status_code == 200, reponse.text
            with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre"):
                await client.call_tool("crm_lane_update", {"lane_id": reponse.json(), "name": f"{PREFIXE} lectrice change"})
            assert await _dernier_journal(FARIDA[1]) == ("crm_lane_update", "crm_denied")
            assert [l["name"] for l in await _lanes_nommes()] == [f"{PREFIXE} à lire"]
    finally:
        await _retirer(FARIDA, STRUCTURE)
        await _nettoyer()
    async with Client(f"{MCP}/mcp", auth=await _jeton(DRISS)) as client:
        await _attendre_outils(client, lambda noms: not noms & {"crm_lane_list", "crm_lane_create", "crm_lane_update", "crm_lane_delete"}, "les couloirs visibles sans droit")
