# @verifies CRM-130 (docs/BACKLOG.md) — tranche T5 : les six outils des couloirs du board devant un CRM simulé — leur déclaration (famille `structure`,
#           actions, ancres, `destructiveHint` du seul `crm_lane_delete`), la lecture (ordre, règle en clair, hors couloir), l'aperçu, la création
#           (portée déduite, `ambiguous_scope`, `card_not_in_channel` tout ou rien), l'import (le conflit chiffré), la modification (ordre des
#           gestes, exclusivité dite, premier refus qui arrête et dit ce qui est fait) et la suppression (trois branches, jamais par défaut)
# @verifies docs/SPEC-mcp.md §9.2 « Les couloirs du board » (liste, ancres, genre `lane`, portée déduite, trois branches de suppression, ce que la
#           tranche ne fait pas), §6.1, §9.1, §9.3 ; docs/SPEC-couloirs.md §3, §5, §8, §9 ; docs/JOURNAL.md décision 1032
"""Le CRM simulé rend un channel, deux couloirs et leurs affectations ; les fonctions de couloir enregistrent leurs appels. La vraie base — les droits,
l'exclusivité, le calcul — est éprouvée par `tests/test_integration_couloirs.py` et `supabase/tests/0194_couloirs.test.sql`."""

from __future__ import annotations

from typing import Any

import httpx2
import pytest
from fastmcp import Client, FastMCP
from fastmcp.exceptions import ToolError
from starlette.applications import Starlette
from starlette.requests import Request
from starlette.responses import JSONResponse, Response
from starlette.routing import Route

from crm_mcp.audit import AuditOutils
from crm_mcp.crm import ClientCrm
from crm_mcp.jeton_interne import Identite
from crm_mcp.outils import couloirs, reference
from crm_mcp.politique import MoteurPolitique, PolitiqueOutils
from crm_mcp.registre import Registre

from .conftest import CLE_ANONYME, CLE_SERVICE, ESPACE_A, ESPACE_B, SECRET, TRACK_A, CrmSimule

CHANNEL = "d0000000-0000-4000-8000-0000000000d1"
CHANNEL_B = "d0000000-0000-4000-8000-0000000000d2"
LANE_REGLE = "1a000000-0000-4000-8000-000000000001"
LANE_MANUEL = "1a000000-0000-4000-8000-000000000002"
LANE_TRACK = "1a000000-0000-4000-8000-000000000003"
LANE_AUTRE_ESPACE = "1a000000-0000-4000-8000-0000000000ff"
LANE_NEUVE = "1a000000-0000-4000-8000-0000000000aa"
ETAPE = "5a000000-0000-4000-8000-000000000001"
CARTE_1 = "ca000000-0000-4000-8000-000000000001"
CARTE_2 = "ca000000-0000-4000-8000-000000000002"
CARTE_3 = "ca000000-0000-4000-8000-000000000003"
RATT_1 = "ba000000-0000-4000-8000-000000000001"
RATT_2 = "ba000000-0000-4000-8000-000000000002"
THOMAS = Identite("sujet-thomas", "thomas@exemple.test", "Thomas", True, False, 4_000_000_000)

OUTILS = {"crm_lane_list", "crm_lane_rule_preview", "crm_lane_create", "crm_lane_import", "crm_lane_update", "crm_lane_delete"}
LECTURES = {"crm_lane_list", "crm_lane_rule_preview"}
TOUT = tuple(("structure", a) for a in ("read", "create", "update", "delete"))


class CrmCouloirs(CrmSimule):
    def __init__(self) -> None:
        super().__init__()
        self.appels: list[tuple[str, dict[str, Any]]] = []
        #: Une réponse imposée à une fonction : (statut, corps).
        self.imposees: dict[str, tuple[int, Any]] = {}
        self.membres_manuels: list[dict[str, str]] = []
        self.channel_lanes: list[dict[str, str]] = [
            {"lane_id": LANE_REGLE, "channel_id": CHANNEL}, {"lane_id": LANE_MANUEL, "channel_id": CHANNEL},
            {"lane_id": LANE_TRACK, "channel_id": CHANNEL}, {"lane_id": LANE_TRACK, "channel_id": CHANNEL_B},
        ]
        self.hors_couloir = 1

    def lanes(self) -> list[dict[str, Any]]:
        return [
            {"id": LANE_REGLE, "workspace_id": ESPACE_A, "name": "Froides", "kind": "rule", "scope": "channel",
             "rule": {"step_id": ETAPE, "inactive_for_days": 180}},
            {"id": LANE_MANUEL, "workspace_id": ESPACE_A, "name": "À relancer", "kind": "manual", "scope": "channel", "rule": None},
            {"id": LANE_TRACK, "workspace_id": ESPACE_A, "name": "Partagé", "kind": "manual", "scope": "track", "rule": None},
            {"id": LANE_AUTRE_ESPACE, "workspace_id": ESPACE_B, "name": "Ailleurs", "kind": "manual", "scope": "workspace", "rule": None},
            {"id": LANE_NEUVE, "workspace_id": ESPACE_A, "name": "Neuf", "kind": "rule", "scope": "workspace", "rule": {"inactive_for_days": 180}},
        ]

    def board_lanes(self) -> list[dict[str, Any]]:
        return [
            {"lane_id": LANE_REGLE, "name": "Froides", "kind": "rule", "scope": "channel", "position": 1, "collapsed": False,
             "is_imported": False, "channel_count": 1, "member_count": 3},
            {"lane_id": LANE_TRACK, "name": "Partagé", "kind": "manual", "scope": "track", "position": 2, "collapsed": True,
             "is_imported": True, "channel_count": 2, "member_count": 0},
        ]

    async def rpc_couloirs(self, requete: Request) -> Response:
        fonction = requete.path_params["fonction"]
        if not fonction.startswith(("lane_", "board_lane")):
            return await self.rpc(requete)
        personne = self._personne(requete)
        if personne is None:
            return JSONResponse({"code": "PGRST301", "message": "JWT invalide"}, status_code=401)
        corps = await requete.json()
        self.appels.append((fonction, corps))
        if fonction in self.imposees:
            statut, reponse = self.imposees[fonction]
            return JSONResponse(reponse, status_code=statut)
        if fonction == "board_lanes":
            return JSONResponse(self.board_lanes())
        if fonction == "board_lane_assignment":
            return JSONResponse([{"placement_id": RATT_1, "lane_id": LANE_REGLE}] + [{"placement_id": f"hors-{n}", "lane_id": None} for n in range(self.hors_couloir)])
        if fonction == "lane_rule_preview":
            return JSONResponse(7)
        if fonction == "lane_create":
            return JSONResponse(LANE_NEUVE)
        if fonction in ("lane_place", "lane_unplace"):
            return JSONResponse(len(corps.get("p_placements") or []))
        return Response(status_code=204)

    async def table_couloirs(self, requete: Request) -> Response:
        personne = self._personne(requete)
        if personne is None:
            return JSONResponse({"code": "PGRST301", "message": "JWT invalide"}, status_code=401)
        lisibles = self._lisibles(personne)
        nom = requete.path_params["table"]
        parametres = dict(requete.query_params)
        tables: dict[str, list[dict[str, Any]]] = {
            "lanes": [l for l in self.lanes() if l["workspace_id"] in lisibles],
            "channels": [{"id": CHANNEL, "workspace_id": ESPACE_A, "track_id": TRACK_A}, {"id": CHANNEL_B, "workspace_id": ESPACE_A, "track_id": TRACK_A}],
            "channel_lanes": self.channel_lanes,
            "workflow_steps": [{"id": ETAPE, "noeud": {"label": "Négociation"}}],
            "labels": [],
            "card_common_fields": [],
            "card_placements": [{"id": RATT_1, "card_id": CARTE_1, "channel_id": CHANNEL}, {"id": RATT_2, "card_id": CARTE_2, "channel_id": CHANNEL}],
            "lane_members": self.membres_manuels,
        }
        if nom not in tables:
            return await self.table(requete)
        lignes = tables[nom]
        for cle, valeur in parametres.items():
            if valeur.startswith("eq."):
                lignes = [l for l in lignes if str(l.get(cle)) == valeur.removeprefix("eq.")]
            elif valeur.startswith("in.("):
                permis = valeur.removeprefix("in.(").removesuffix(")").split(",")
                lignes = [l for l in lignes if str(l.get(cle)) in permis]
        return JSONResponse(lignes)

    def application(self) -> Starlette:
        return Starlette(routes=[
            Route("/rest/v1/rpc/{fonction}", self.rpc_couloirs, methods=["POST"]),
            Route("/rest/v1/{table}", self.table_couloirs, methods=["GET"]),
        ])


class Monde:
    def __init__(self) -> None:
        self.simule = CrmCouloirs()
        self.crm = ClientCrm("http://kong:8000", CLE_ANONYME, CLE_SERVICE, transport=httpx2.ASGITransport(app=self.simule.application()))
        self.moteur = MoteurPolitique(registre=Registre(self.crm, ()), crm=self.crm, jwt_secret=SECRET, identite_du_jeton=lambda _j: THOMAS)
        self.mcp = FastMCP("test")
        reference.ajouter(self.mcp, self.moteur, self.crm)
        couloirs.ajouter(self.mcp, self.moteur, self.crm)
        self.mcp.add_middleware(AuditOutils(self.moteur.registre, 200_000))
        self.mcp.add_middleware(PolitiqueOutils(self.moteur))
        self.simule.membres = {"sujet-thomas": {ESPACE_A: "admin"}}

    def ouvrir(self, *cases: tuple[str, str]) -> None:
        self.simule.droits |= {("sujet-thomas", ESPACE_A, f, a) for f, a in cases}

    async def outils(self) -> dict[str, Any]:
        self.moteur._visibilites.clear()
        async with Client(self.mcp) as client:
            return {o.name: o for o in await client.list_tools()}

    async def appel(self, outil: str, arguments: dict[str, Any]) -> Any:
        self.moteur._visibilites.clear()
        async with Client(self.mcp) as client:
            return (await client.call_tool(outil, arguments)).structured_content

    def ecritures(self) -> list[str]:
        return [f for f, _ in self.simule.appels if f in ("lane_create", "lane_update", "lane_place", "lane_unplace", "lane_reorder", "lane_import", "lane_unlink", "lane_delete")]

    def appels_crm(self) -> list[tuple[str, dict[str, Any]]]:
        return list(self.simule.appels)

    def sorties(self, fonction: str) -> list[dict[str, Any]]:
        return [a for f, a in self.simule.appels if f == fonction]


@pytest.fixture
async def monde():
    m = Monde()
    yield m
    await m.crm.fermer()


# --- La déclaration -------------------------------------------------------------------------------------------------------------


async def test_six_outils_de_la_famille_structure_et_un_seul_destructif(monde: Monde) -> None:
    assert OUTILS <= set(monde.moteur.declarations)
    d = monde.moteur.declarations
    assert {n: d[n].famille for n in OUTILS} == {n: "structure" for n in OUTILS}
    assert {n: d[n].action for n in OUTILS} == {
        "crm_lane_list": "read", "crm_lane_rule_preview": "read", "crm_lane_create": "create", "crm_lane_import": "create",
        "crm_lane_update": "update", "crm_lane_delete": "delete",
    }
    assert d["crm_lane_create"].espace == "workspace:workspace"
    assert d["crm_lane_update"].espace == "lane:lane_id" and d["crm_lane_delete"].espace == "lane:lane_id"
    assert monde.moteur.facultatives["crm_lane_create"] == frozenset({"channel_id", "track_id"})
    assert monde.moteur.facultatives["crm_lane_update"] == frozenset({"channel_id", "after_lane_id"})
    assert monde.moteur.facultatives["crm_lane_delete"] == frozenset({"channel_id"})
    monde.ouvrir(*TOUT)
    outils = await monde.outils()
    assert {n for n in OUTILS if outils[n].annotations.destructive_hint} == {"crm_lane_delete"}
    assert {n for n in OUTILS if outils[n].annotations.read_only_hint} == LECTURES


async def test_la_matrice_ouvre_les_outils_par_action_et_jamais_les_autres(monde: Monde) -> None:
    monde.ouvrir(("structure", "read"))
    assert OUTILS & set(await monde.outils()) == LECTURES
    monde.ouvrir(("structure", "create"))
    assert OUTILS & set(await monde.outils()) == LECTURES | {"crm_lane_create", "crm_lane_import"}


# --- Lire -----------------------------------------------------------------------------------------------------------------------


async def test_la_liste_rend_les_couloirs_dans_l_ordre_du_board_la_regle_en_clair_et_les_affaires_hors_couloir(monde: Monde) -> None:
    monde.ouvrir(("structure", "read"))
    lu = await monde.appel("crm_lane_list", {"channel_id": CHANNEL})
    assert [c["lane_id"] for c in lu["lanes"]] == [LANE_REGLE, LANE_TRACK]
    regle, partage = lu["lanes"]
    assert regle["rule"] == {"step_id": ETAPE, "inactive_for_days": 180}
    assert regle["rule_text"] == "étape « Négociation », sans activité depuis 180 jours"
    assert regle["member_count"] == 3 and regle["collapsed"] is False and regle["is_imported"] is False
    assert partage["scope"] == "track" and partage["is_imported"] is True and partage["channel_count"] == 2 and partage["collapsed"] is True
    assert partage["rule"] is None and "rule_text" not in partage
    assert lu["unassigned_count"] == 1, "les affaires sans couloir, comme le board les montre"


async def test_une_etape_qu_on_ne_lit_plus_s_ecrit_introuvable() -> None:
    assert couloirs.regle_en_clair({"step_id": "x", "inactive_for_days": 30}, {}, {}, []) == "étape « (introuvable) », sans activité depuis 30 jours"
    assert couloirs.regle_en_clair({"label_id": "l", "search": "devis"}, {}, {"l": "Secteur public"}, []) == "étiquette « Secteur public », recherche « devis »"


async def test_l_apercu_passe_la_regle_telle_quelle_et_rend_le_compte(monde: Monde) -> None:
    monde.ouvrir(("structure", "read"))
    lu = await monde.appel("crm_lane_rule_preview", {"channel_id": CHANNEL, "rule": {"inactive_for_days": 180}})
    assert lu == {"channel_id": CHANNEL, "count": 7}
    assert monde.sorties("lane_rule_preview") == [{"p_channel": CHANNEL, "p_rule": {"inactive_for_days": 180}}]


async def test_une_regle_invalide_est_un_refus_nomme_et_en_clair(monde: Monde) -> None:
    monde.ouvrir(("structure", "read"))
    monde.simule.imposees["lane_rule_preview"] = (400, {"code": "22023", "message": "invalid_rule"})
    with pytest.raises(ToolError, match=r"invalid_rule — the rule is not valid"):
        await monde.appel("crm_lane_rule_preview", {"channel_id": CHANNEL, "rule": {"inconnue": 1}})


# --- Créer ----------------------------------------------------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("arguments", "portee", "cible"),
    [({"channel_id": CHANNEL}, "channel", CHANNEL), ({"track_id": TRACK_A}, "track", TRACK_A), ({}, "workspace", ESPACE_A)],
)
async def test_la_portee_se_deduit_des_identifiants(monde: Monde, arguments: dict[str, Any], portee: str, cible: str) -> None:
    monde.ouvrir(*TOUT)
    lu = await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "rule", "name": "Froides", "rule": {"inactive_for_days": 180}, **arguments})
    assert lu["lane_id"] == LANE_NEUVE and lu["lane"]["name"] == "Neuf"
    [envoye] = monde.sorties("lane_create")
    assert (envoye["p_scope"], envoye["p_target"], envoye["p_kind"], envoye["p_name"]) == (portee, cible, "rule", "Froides")
    assert envoye["p_rule"] == {"inactive_for_days": 180} and envoye["p_placements"] == []


async def test_un_channel_et_un_track_ensemble_sont_un_refus_sans_aucun_appel(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match="ambiguous_scope"):
        await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "manual", "name": "X", "channel_id": CHANNEL, "track_id": TRACK_A})
    assert monde.ecritures() == []


async def test_les_affaires_d_un_manuel_se_resolvent_en_rattachements_du_channel(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "manual", "name": "À relancer", "channel_id": CHANNEL, "card_ids": [CARTE_1, CARTE_2, CARTE_1]})
    [envoye] = monde.sorties("lane_create")
    assert envoye["p_placements"] == [RATT_1, RATT_2], "deux affaires distinctes, résolues en rattachements de CE channel"
    assert envoye["p_rule"] is None


async def test_une_affaire_hors_du_channel_refuse_tout_et_nomme_l_affaire(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match=f"card_not_in_channel.*{CARTE_3}.*Nothing was changed"):
        await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "manual", "name": "X", "channel_id": CHANNEL, "card_ids": [CARTE_1, CARTE_3]})
    assert monde.ecritures() == [], "tout ou rien : la fonction n'est pas appelée"


async def test_des_affaires_sans_manuel_de_channel_sont_refusees_avant_l_appel(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match="card_ids only go with a manual lane"):
        await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "rule", "name": "X", "rule": {"search": "a"}, "channel_id": CHANNEL, "card_ids": [CARTE_1]})
    assert monde.ecritures() == []


async def test_un_nom_pris_et_un_refus_du_crm_sont_traduits(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.imposees["lane_create"] = (409, {"code": "23505", "message": "lane_name_taken"})
    with pytest.raises(ToolError, match="lane_name_taken — another lane of the same scope already has this name"):
        await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "manual", "name": "À relancer", "channel_id": CHANNEL})
    # La base refuse à qui n'a pas le droit (portée espace réservée aux administrateurs) : le refus d'accès reste uniforme.
    monde.simule.imposees["lane_create"] = (403, {"code": "42501", "message": "not_allowed"})
    with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre"):
        await monde.appel("crm_lane_create", {"workspace": "atelier", "kind": "manual", "name": "Général"})


# --- Importer -------------------------------------------------------------------------------------------------------------------


async def test_l_import_rend_le_couloir_lie_et_le_conflit_est_chiffre(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    lu = await monde.appel("crm_lane_import", {"channel_id": CHANNEL, "lane_id": LANE_TRACK})
    assert lu["lane"]["lane_id"] == LANE_TRACK and lu["lane"]["channel_count"] == 2
    assert monde.sorties("lane_import") == [{"p_channel": CHANNEL, "p_lane": LANE_TRACK}]
    monde.simule.imposees["lane_import"] = (400, {"code": "22023", "message": "lane_import_conflict", "details": "3"})
    with pytest.raises(ToolError, match=r"lane_import_conflict — 3 affaire\(s\)"):
        await monde.appel("crm_lane_import", {"channel_id": CHANNEL, "lane_id": LANE_TRACK})


# --- Modifier -------------------------------------------------------------------------------------------------------------------


async def test_les_gestes_se_combinent_dans_l_ordre_nom_regle_ajouts_retraits_rang(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.membres_manuels = [{"lane_id": LANE_MANUEL, "placement_id": RATT_2}]
    lu = await monde.appel("crm_lane_update", {
        "lane_id": LANE_MANUEL, "channel_id": CHANNEL, "name": "À relancer vite", "add_card_ids": [CARTE_1], "remove_card_ids": [CARTE_2], "to_top": True,
    })
    assert [f for f in monde.ecritures()] == ["lane_update", "lane_place", "lane_unplace", "lane_reorder"]
    assert monde.sorties("lane_update") == [{"p_lane": LANE_MANUEL, "p_name": "À relancer vite", "p_rule": None}]
    assert monde.sorties("lane_place") == [{"p_lane": LANE_MANUEL, "p_placements": [RATT_1]}]
    assert monde.sorties("lane_unplace") == [{"p_placements": [RATT_2]}]
    assert monde.sorties("lane_reorder") == [{"p_channel": CHANNEL, "p_lane": LANE_MANUEL, "p_after": None}]
    assert lu["done"] == ["name", "add_card_ids", "remove_card_ids", "order"]


async def test_l_exclusivite_est_dite_le_nombre_d_affaires_qui_ont_quitte_un_autre_manuel(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.membres_manuels = [{"lane_id": LANE_TRACK, "placement_id": RATT_1}, {"lane_id": LANE_MANUEL, "placement_id": RATT_2}]
    lu = await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "add_card_ids": [CARTE_1, CARTE_2]})
    assert lu["moved_from_other_lanes"] == 1, "RATT_1 quittait un autre manuel ; RATT_2 était déjà ici"


async def test_modifier_un_couloir_importe_le_dit_pour_tous_les_channels(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    lu = await monde.appel("crm_lane_update", {"lane_id": LANE_TRACK, "channel_id": CHANNEL, "name": "Partagé 2"})
    assert lu["shared_by_channels"] == 2


async def test_le_premier_refus_arrete_l_appel_et_dit_ce_qui_est_fait(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.imposees["lane_place"] = (400, {"code": "22023", "message": "placement_not_linked"})
    with pytest.raises(ToolError, match=r"placement_not_linked.*Already done before this refusal: name"):
        await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "name": "Z", "add_card_ids": [CARTE_1], "to_top": True})
    assert monde.ecritures() == ["lane_update", "lane_place"], "ni le retrait ni le rang n'ont été tentés"


@pytest.mark.parametrize(
    "arguments",
    [{}, {"add_card_ids": [CARTE_1]}, {"remove_card_ids": [CARTE_1]}, {"to_top": True}, {"after_lane_id": LANE_REGLE}],
)
async def test_sans_rien_a_changer_ou_sans_channel_pour_les_gestes_de_channel_c_est_un_refus_sans_ecriture(monde: Monde, arguments: dict[str, Any]) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError):
        await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, **arguments})
    assert monde.ecritures() == []


async def test_une_affaire_hors_du_channel_refuse_la_modification_avant_toute_ecriture(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match=f"card_not_in_channel.*{CARTE_3}"):
        await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "name": "Z", "add_card_ids": [CARTE_3]})
    assert monde.ecritures() == [], "même le nom n'a pas été écrit : les affaires se résolvent d'abord"


# --- Retirer : seulement d'UN couloir dont l'affaire est membre (revue de 7a, F1) ----------------------------------------------------------


async def test_retirer_une_affaire_d_un_autre_couloir_est_refuse_et_rien_n_est_ecrit(monde: Monde) -> None:
    """`lane_unplace` n'a aucun argument de couloir : il sort l'affaire de CELUI où elle est. L'outil nomme un couloir — il ne doit jamais
    en vider un autre (`docs/SPEC-mcp.md` §9.2 : « retirer, couloir manuel » ; `docs/SPEC-couloirs.md` §7.6 : seules les cartes de ce couloir)."""
    monde.ouvrir(*TOUT)
    monde.simule.membres_manuels = [{"lane_id": LANE_TRACK, "placement_id": RATT_2}]  # l'affaire est dans un AUTRE couloir manuel
    with pytest.raises(ToolError, match=f"card_not_in_lane.*{CARTE_2}.*Nothing was changed"):
        await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "remove_card_ids": [CARTE_2]})
    assert monde.ecritures() == [], "tout ou rien : ni `lane_unplace`, ni aucune autre écriture"


async def test_retirer_une_affaire_sans_couloir_est_refuse_aussi(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.membres_manuels = []  # hors couloir
    with pytest.raises(ToolError, match=f"card_not_in_lane.*{CARTE_1}"):
        await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "remove_card_ids": [CARTE_1]})
    assert monde.ecritures() == []


async def test_un_retrait_mixte_refuse_tout_et_ne_nomme_que_les_affaires_etrangeres(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.membres_manuels = [{"lane_id": LANE_MANUEL, "placement_id": RATT_1}, {"lane_id": LANE_TRACK, "placement_id": RATT_2}]
    with pytest.raises(ToolError) as erreur:
        await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "name": "Z", "remove_card_ids": [CARTE_1, CARTE_2]})
    assert CARTE_2 in str(erreur.value) and CARTE_1 not in str(erreur.value)
    assert monde.ecritures() == [], "même le nom n'a pas été écrit : les affaires se vérifient d'abord"


async def test_un_retrait_d_affaires_membres_passe_et_ne_touche_que_celles_ci(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.membres_manuels = [{"lane_id": LANE_MANUEL, "placement_id": RATT_1}, {"lane_id": LANE_MANUEL, "placement_id": RATT_2}]
    lu = await monde.appel("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "remove_card_ids": [CARTE_1, CARTE_2]})
    assert monde.sorties("lane_unplace") == [{"p_placements": [RATT_1, RATT_2]}]
    assert lu["done"] == ["remove_card_ids"]


# --- Des arguments mal formés, un aperçu illisible (revue de 7a, F7 b et c) ------------------------------------------------------------------


@pytest.mark.parametrize(
    ("outil", "arguments", "argument"),
    [
        ("crm_lane_create", {"workspace": "atelier", "kind": "manual", "name": "X", "channel_id": CHANNEL, "card_ids": ["pas-un-id"]}, "card_ids"),
        ("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "add_card_ids": [CARTE_1, "42"]}, "add_card_ids"),
        ("crm_lane_update", {"lane_id": LANE_MANUEL, "channel_id": CHANNEL, "remove_card_ids": ["x"]}, "remove_card_ids"),
    ],
)
async def test_un_identifiant_d_affaire_mal_forme_nomme_l_argument_et_n_ecrit_rien(monde: Monde, outil: str, arguments: dict[str, Any], argument: str) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match=f"{argument} must be affaire ids.*Nothing was changed"):
        await monde.appel(outil, arguments)
    assert monde.appels_crm() == [], "aucune requête n'est partie vers le CRM"


async def test_un_apercu_dont_le_nombre_est_illisible_est_une_panne_jamais_zero(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    monde.simule.imposees["lane_rule_preview"] = (200, "beaucoup")
    with pytest.raises(ToolError, match="n'a pas rendu le nombre"):
        await monde.appel("crm_lane_rule_preview", {"channel_id": CHANNEL, "rule": {"search": "a"}})


# --- Supprimer ------------------------------------------------------------------------------------------------------------------


async def test_un_couloir_de_channel_se_supprime(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    lu = await monde.appel("crm_lane_delete", {"lane_id": LANE_MANUEL})
    assert lu == {"deleted": True, "unlinked": False, "channel_count": 1}
    assert monde.ecritures() == ["lane_delete"]


async def test_un_couloir_importe_se_retire_d_un_channel_sans_etre_supprime(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    lu = await monde.appel("crm_lane_delete", {"lane_id": LANE_TRACK, "channel_id": CHANNEL})
    assert lu == {"deleted": False, "unlinked": True, "channel_count": 1}
    assert monde.ecritures() == ["lane_unlink"] and monde.sorties("lane_unlink") == [{"p_channel": CHANNEL, "p_lane": LANE_TRACK}]


async def test_supprimer_pour_tous_dit_combien_de_channels_l_employaient(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    lu = await monde.appel("crm_lane_delete", {"lane_id": LANE_TRACK, "for_all_channels": True})
    assert lu == {"deleted": True, "unlinked": False, "channel_count": 2}
    assert monde.ecritures() == ["lane_delete"]


async def test_sans_choix_la_suppression_d_un_couloir_partage_est_refusee_jamais_par_defaut(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match=r"channel_or_scope_required.*all of its 2 channel\(s\).*Nothing was deleted"):
        await monde.appel("crm_lane_delete", {"lane_id": LANE_TRACK})
    with pytest.raises(ToolError, match="not both"):
        await monde.appel("crm_lane_delete", {"lane_id": LANE_TRACK, "channel_id": CHANNEL, "for_all_channels": True})
    assert monde.ecritures() == []


async def test_un_couloir_d_un_autre_espace_est_introuvable_avant_toute_lecture_de_ses_donnees(monde: Monde) -> None:
    monde.ouvrir(*TOUT)
    with pytest.raises(ToolError, match="Introuvable ou hors de votre périmètre : couloir"):
        await monde.appel("crm_lane_delete", {"lane_id": LANE_AUTRE_ESPACE})
    assert monde.ecritures() == []


async def test_la_matrice_fermee_refuse_l_ecriture_meme_pour_un_couloir_lisible(monde: Monde) -> None:
    monde.ouvrir(("structure", "read"), ("structure", "create"), ("structure", "update"))
    assert "crm_lane_delete" not in await monde.outils(), "sans la case `delete`, l'outil n'existe pas pour ce compte"
    with pytest.raises(ToolError):
        await monde.appel("crm_lane_delete", {"lane_id": LANE_MANUEL})
    assert monde.ecritures() == []
