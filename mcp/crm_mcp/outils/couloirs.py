# @spec CRM-130 (docs/BACKLOG.md) — tranche T5 : les six outils des couloirs du board — `crm_lane_list`, `crm_lane_rule_preview`,
#       `crm_lane_create`, `crm_lane_import`, `crm_lane_update`, `crm_lane_delete` (famille `structure`)
# @spec docs/SPEC-mcp.md §9.2 « Les couloirs du board » (la liste fixée, les ancres, le genre `lane`, la portée déduite, les trois branches de
#       `crm_lane_delete`, l'exception assumée à A4, ce que la tranche ne fait pas), §6.1 (famille `structure`, aucune migration de la liste
#       fermée), §9.1 (aucun chemin parallèle : les fonctions du board), §9.3 (refus traduits) ; docs/SPEC-couloirs.md §3 (les clés de la règle),
#       §5 (calcul en base), §8 (qui peut quoi), §9 ; docs/JOURNAL.md décisions 861, 1009 et 1032 ; CLAUDE.md §10 (la base décide)
# @spec CRM-150 (docs/BACKLOG.md) — tranche T1 : les refus que l'outil fait lui-même sont des `RefusArgument`, journalisés `crm_denied`
#       (docs/SPEC-mcp.md §9.3, décision 933)
"""Les couloirs du board d'un channel, lus et écrits sous l'identité de la personne.

L'appartenance à un couloir est CALCULÉE EN BASE (`board_lane_assignment`) : le connecteur rend la même réponse que l'écran. Les écritures
sont celles du board — `lane_create`, `lane_update`, `lane_place`, `lane_unplace`, `lane_reorder`, `lane_import`, `lane_unlink`,
`lane_delete` — que la base réserve à l'administrateur de l'espace (portée `track` ou `workspace`) ou à qui écrit les affaires du channel
(portée `channel`). Le connecteur ne replie ni ne déplie un couloir : c'est un état d'écran partagé.
"""

from __future__ import annotations

import re
from typing import Annotated, Any, Literal

from fastmcp import FastMCP
from fastmcp.exceptions import ToolError
from pydantic import Field

from crm_mcp.crm import ClientCrm, Reponse
from crm_mcp.outils.vues import champs_des_filtres, filtres_communs_en_clair, noms_des_filtres
from crm_mcp.politique import Declaration, MoteurPolitique, RefusArgument, RefusCrm, appel_courant, introuvable, traduire_refus

#: Ce que la base lève pour un couloir, en une phrase pour le modèle (`docs/SPEC-couloirs.md` §5.4, §8).
PHRASES = {
    "invalid_rule": "the rule is not valid — use the closed keys step_id, label_id, search, common_fields, time_zone and inactive_for_days (1 to 3650), at least one of them.",
    "invalid_name": "a lane name is 1 to 60 characters once trimmed.",
    "invalid_kind": "a lane is kind rule or manual.",
    "invalid_scope": "a lane scope is channel, track or workspace.",
    "lane_name_taken": "another lane of the same scope already has this name; choose another.",
    "rule_on_manual_lane": "only a rule lane has a rule; a manual lane is a hand-picked selection of affaires.",
    "not_manual": "only a manual lane holds hand-picked affaires.",
    "lane_already_linked": "this lane is already linked to the channel.",
    "lane_scope_mismatch": "only a track lane of the channel's track, or a workspace lane of its workspace, can be imported.",
    "lane_not_linked": "this lane is not linked to the channel.",
    "lane_is_channel_scoped": "a lane defined in this channel is deleted, not unlinked.",
    "placement_not_linked": "an affaire is in a channel that does not hold the lane.",
    "placement_not_in_channel": "affaires can only be placed in a manual lane defined in a channel.",
}
#: Les refus d'un objet qu'on ne lit pas : le refus uniforme, avec le genre de l'objet que la fonction nomme.
GENRES_INTROUVABLES = {
    "lane_not_found": "lane",
    "channel_not_found": "channel",
    "track_not_found": "track",
    "workspace_not_found": "workspace",
}


def refus_couloir(reponse: Reponse, genre: str, valeur: Any) -> ToolError:
    """Un refus de la base pour le modèle : le code et une phrase. Un refus d'accès — `42501`, objet illisible — reste le refus uniforme (§9.3)."""
    corps = reponse.corps if isinstance(reponse.corps, dict) else {}
    message = corps.get("message")
    if message in GENRES_INTROUVABLES:
        return RefusCrm(introuvable(GENRES_INTROUVABLES[str(message)], valeur))
    if message == "lane_import_conflict":
        nombre = str(corps.get("details") or "").strip()
        return RefusCrm(
            f"Refusé par le CRM : lane_import_conflict — {nombre or 'some'} affaire(s) of this manual lane are already in another "
            "manual lane of this channel; an affaire is in one manual lane per channel. Remove them from one of the two first."
        )
    if isinstance(message, str) and message in PHRASES and reponse.statut < 500:
        return RefusCrm(f"Refusé par le CRM : {message} — {PHRASES[message]}")
    return traduire_refus(reponse, genre, valeur)


async def _rpc(crm: ClientCrm, jeton: str, fonction: str, arguments: dict[str, Any], genre: str, valeur: Any, *, lecture: bool = False) -> Any:
    reponse = await crm.rpc(jeton, fonction, arguments, idempotent=lecture)
    if not reponse.reussie:
        raise refus_couloir(reponse, genre, valeur)
    return reponse.corps


async def _lire(crm: ClientCrm, jeton: str, table: str, parametres: dict[str, str], genre: str, valeur: Any) -> list[dict[str, Any]]:
    reponse = await crm.lire(jeton, table, parametres)
    if not reponse.reussie:
        raise refus_couloir(reponse, genre, valeur)
    return [l for l in (reponse.corps if isinstance(reponse.corps, list) else []) if isinstance(l, dict)]


# --- La règle en clair -------------------------------------------------------------------------------------------------------------


def _citee(nom: str | None) -> str:
    """Un nom entre guillemets français ; une étape ou une étiquette qu'on ne lit plus s'écrit « (introuvable) »."""
    return f"« {nom} »" if nom else "« (introuvable) »"


def regle_en_clair(regle: dict[str, Any], noms_etapes: dict[str, str], noms_etiquettes: dict[str, str], champs: list[dict[str, Any]]) -> str:
    """La règle d'un couloir par règle telle qu'on la lit sur le board : « étape « Négociation », sans activité depuis 180 jours »."""
    parties: list[str] = []
    if regle.get("step_id"):
        parties.append(f"étape {_citee(noms_etapes.get(str(regle['step_id'])))}")
    if regle.get("label_id"):
        parties.append(f"étiquette {_citee(noms_etiquettes.get(str(regle['label_id'])))}")
    if regle.get("search"):
        parties.append(f"recherche « {regle['search']} »")
    if regle.get("common_fields"):
        parties.append("champs : " + ", ".join(str(c["field"]) for c in champs) if champs else "champs de l'affaire")
    if regle.get("inactive_for_days"):
        parties.append(f"sans activité depuis {regle['inactive_for_days']} jours")
    return ", ".join(parties)


async def _regles_en_clair(crm: ClientCrm, jeton: str, espace: str, regles: dict[str, dict[str, Any]]) -> dict[str, str]:
    """Le texte de chaque règle, par identifiant de couloir : les étapes, étiquettes et champs sont NOMMÉS, lus sous le jeton."""
    pseudo = [{"filters": regle} for regle in regles.values()]
    noms_etapes, noms_etiquettes = await noms_des_filtres(crm, jeton, espace, pseudo)
    champs = await champs_des_filtres(crm, jeton, espace, pseudo)
    return {
        lane: regle_en_clair(regle, noms_etapes, noms_etiquettes, filtres_communs_en_clair({"filters": regle}, champs))
        for lane, regle in regles.items()
    }


# --- Un couloir tel que `crm_lane_list` le montre ----------------------------------------------------------------------------------


async def _couloirs_du_channel(crm: ClientCrm, jeton: str, espace: str, channel_id: str) -> tuple[list[dict[str, Any]], int]:
    """Les couloirs du channel dans l'ordre du board, et les affaires hors couloir — le calcul de la base, comme l'écran."""
    couloirs = await _rpc(crm, jeton, "board_lanes", {"p_channel": channel_id}, "channel", channel_id, lecture=True)
    affectation = await _rpc(crm, jeton, "board_lane_assignment", {"p_channel": channel_id}, "channel", channel_id, lecture=True)
    couloirs = [c for c in (couloirs if isinstance(couloirs, list) else []) if isinstance(c, dict)]
    hors = sum(1 for a in (affectation if isinstance(affectation, list) else []) if isinstance(a, dict) and a.get("lane_id") is None)
    identifiants = [str(c["lane_id"]) for c in couloirs]
    regles: dict[str, dict[str, Any]] = {}
    if identifiants:
        lignes = await _lire(crm, jeton, "lanes", {"id": f"in.({','.join(identifiants)})", "select": "id,rule"}, "channel", channel_id)
        regles = {str(l["id"]): l["rule"] for l in lignes if isinstance(l.get("rule"), dict)}
    textes = await _regles_en_clair(crm, jeton, espace, regles) if regles else {}
    lus = []
    for c in couloirs:
        identifiant = str(c["lane_id"])
        lu: dict[str, Any] = {
            "lane_id": identifiant,
            "name": c["name"],
            "kind": c["kind"],
            "scope": c["scope"],
            "position": c.get("position"),
            "collapsed": c.get("collapsed") is True,
            "is_imported": c.get("is_imported") is True,
            "channel_count": c.get("channel_count"),
            "member_count": c.get("member_count"),
            "rule": regles.get(identifiant),
        }
        if identifiant in textes:
            lu["rule_text"] = textes[identifiant]
        lus.append(lu)
    return lus, hors


async def _couloir_lu(crm: ClientCrm, jeton: str, espace: str, lane_id: str, channel_id: str | None) -> dict[str, Any]:
    """Un couloir comme `crm_lane_list` le montrerait : dans son channel quand on le connaît, sinon par sa définition."""
    if channel_id:
        lus, _ = await _couloirs_du_channel(crm, jeton, espace, channel_id)
        trouve = next((c for c in lus if c["lane_id"] == lane_id), None)
        if trouve is not None:
            return trouve
    lignes = await _lire(crm, jeton, "lanes", {"id": f"eq.{lane_id}", "select": "id,name,kind,scope,rule"}, "lane", lane_id)
    if len(lignes) != 1:
        raise RefusCrm(introuvable("lane", lane_id))
    ligne = lignes[0]
    liens = await _lire(crm, jeton, "channel_lanes", {"lane_id": f"eq.{lane_id}", "select": "channel_id"}, "lane", lane_id)
    lu: dict[str, Any] = {
        "lane_id": lane_id, "name": ligne["name"], "kind": ligne["kind"], "scope": ligne["scope"],
        "channel_count": len(liens), "rule": ligne["rule"] if isinstance(ligne.get("rule"), dict) else None,
    }
    if lu["rule"]:
        lu["rule_text"] = (await _regles_en_clair(crm, jeton, espace, {lane_id: lu["rule"]}))[lane_id]
    return lu


_UUID = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", re.IGNORECASE)


def _uuids(argument: str, valeurs: list[str] | None) -> None:
    """Un identifiant mal formé est refusé en NOMMANT l'argument, avant tout appel : la base répondrait un 400 générique, sans dire lequel est faux."""
    mauvais = [v for v in (valeurs or []) if not _UUID.match(v)]
    if mauvais:
        raise RefusArgument(f"{argument} must be affaire ids (uuids); not an id: {', '.join(mauvais)}. Nothing was changed.")


async def _rattachements(crm: ClientCrm, jeton: str, channel_id: str, card_ids: list[str]) -> list[str]:
    """Les rattachements ACTIFS de ces affaires dans CE channel, par la RLS. Une affaire non rattachée au channel : `card_not_in_channel`,
    qui les nomme, tout ou rien — aucun appel d'écriture n'a eu lieu (`docs/SPEC-mcp.md` §9.2 couloirs)."""
    demandees = list(dict.fromkeys(card_ids))
    lignes = await _lire(
        crm, jeton, "card_placements",
        {"channel_id": f"eq.{channel_id}", "card_id": f"in.({','.join(demandees)})", "archived_at": "is.null", "select": "id,card_id"},
        "channel", channel_id,
    )
    par_affaire = {str(l["card_id"]): str(l["id"]) for l in lignes}
    absentes = [c for c in demandees if c not in par_affaire]
    if absentes:
        raise RefusArgument(
            "card_not_in_channel — these affaires are not placed in this channel (or you cannot read them): "
            + ", ".join(absentes) + ". Nothing was changed."
        )
    return [par_affaire[c] for c in demandees]


# --- Les outils --------------------------------------------------------------------------------------------------------------------


def ajouter(serveur: FastMCP, moteur: MoteurPolitique, crm: ClientCrm) -> None:
    async def crm_lane_list(
        channel_id: Annotated[str, Field(description="The channel id")],
    ) -> dict[str, Any]:
        appel = appel_courant()
        lus, hors = await _couloirs_du_channel(crm, appel.jeton or "", appel.espace or "", channel_id)
        return {"channel_id": channel_id, "lanes": lus, "unassigned_count": hors}

    moteur.enregistrer(
        serveur,
        crm_lane_list,
        Declaration(famille="structure", action="read", espace="channel:channel_id"),
        titre="List the lanes of a channel board",
        description=(
            "Lists the lanes (FR: couloirs) of a channel's board, in the board's order. A lane groups the channel's affaires: by a rule "
            "(kind rule) or by a hand-picked selection (kind manual). Each lane gives its scope (channel, track or workspace — an imported "
            "lane is shared), its position, whether it is collapsed, how many channels use it and how many affaires it holds now. A rule "
            "lane gives its rule and rule_text, the rule in plain French. unassigned_count is the affaires outside any lane. "
            "An affaire is in one lane per channel: the manual lane wins, then the first rule lane in order."
        ),
    )

    async def crm_lane_rule_preview(
        channel_id: Annotated[str, Field(description="The channel id")],
        rule: Annotated[
            dict[str, Any],
            Field(
                description=(
                    "The rule, with closed keys: step_id, label_id, search, common_fields, time_zone, inactive_for_days (1 to 3650 — an affaire "
                    "with no event for that many days; \"cold for six months\" is {\"inactive_for_days\": 180}). At least one criterion."
                )
            ),
        ],
    ) -> dict[str, Any]:
        appel = appel_courant()
        nombre = await _rpc(crm, appel.jeton or "", "lane_rule_preview", {"p_channel": channel_id, "p_rule": rule}, "channel", channel_id, lecture=True)
        if not isinstance(nombre, int) or isinstance(nombre, bool):
            # Jamais « 0 » par défaut : un compte illisible dit autre chose que « aucune affaire » (CLAUDE.md §18).
            raise ToolError("Le CRM n'a pas rendu le nombre d'affaires de l'aperçu.")
        return {"channel_id": channel_id, "count": nombre}

    moteur.enregistrer(
        serveur,
        crm_lane_rule_preview,
        Declaration(famille="structure", action="read", espace="channel:channel_id"),
        titre="Preview how many affaires a lane rule keeps",
        description=(
            "Counts the affaires of this channel a lane rule would keep, without creating anything. Call it BEFORE crm_lane_create for a "
            "rule lane, and tell the person the count."
        ),
    )

    async def crm_lane_create(
        workspace: Annotated[str, Field(description="Workspace slug or id")],
        kind: Annotated[Literal["rule", "manual"], Field(description="rule: affaires placed by a rule; manual: a hand-picked selection")],
        name: Annotated[str, Field(min_length=1, max_length=60, description="1 to 60 characters, unique among the lanes of the same scope")],
        rule: Annotated[dict[str, Any] | None, Field(description="Required for a rule lane, refused for a manual lane; see crm_lane_rule_preview")] = None,
        channel_id: Annotated[str | None, Field(description="Give it for a lane that belongs to this channel; omit both ids for a workspace-wide lane")] = None,
        track_id: Annotated[str | None, Field(description="Give it for a lane shared by the channels of this track")] = None,
        card_ids: Annotated[list[str] | None, Field(description="Manual lane in a channel only: the first affaires to place, all placed in that channel")] = None,
    ) -> dict[str, Any]:
        appel = appel_courant()
        _uuids("card_ids", card_ids)
        if channel_id and track_id:
            raise RefusArgument("ambiguous_scope — give channel_id (a lane of this channel) or track_id (a lane of this track), not both; neither makes a workspace lane.")
        if card_ids and not (kind == "manual" and channel_id):
            raise RefusArgument("card_ids only go with a manual lane defined in a channel (give channel_id).")
        placements = await _rattachements(crm, appel.jeton or "", channel_id, card_ids) if card_ids and channel_id else []
        portee, cible = ("channel", channel_id) if channel_id else ("track", track_id) if track_id else ("workspace", appel.espace)
        arguments: dict[str, Any] = {"p_scope": portee, "p_target": cible, "p_kind": kind, "p_name": name, "p_rule": rule, "p_placements": placements}
        identifiant = await _rpc(crm, appel.jeton or "", "lane_create", arguments, portee, cible)
        if not isinstance(identifiant, str):
            raise ToolError("Le CRM n'a pas rendu le couloir créé.")
        return {"lane_id": identifiant, "lane": await _couloir_lu(crm, appel.jeton or "", appel.espace or "", identifiant, channel_id)}

    moteur.enregistrer(
        serveur,
        crm_lane_create,
        Declaration(famille="structure", action="create", espace="workspace:workspace", autres=("channel:channel_id", "track:track_id")),
        titre="Create a lane",
        description=(
            "Creates a lane (FR: couloir). The scope follows the ids: channel_id makes a lane of that channel, track_id a lane shared by the "
            "track's channels, neither a workspace-wide lane (administrators only for track and workspace lanes; for a channel lane, "
            "administrators or whoever writes the channel's affaires). A rule lane needs a rule — preview it first with crm_lane_rule_preview. "
            "A manual lane in a channel can start with card_ids. Never creates a lane the person did not ask for."
        ),
    )

    async def crm_lane_import(
        channel_id: Annotated[str, Field(description="The channel that gets the lane")],
        lane_id: Annotated[str, Field(description="A track lane of the channel's track, or a workspace lane")],
    ) -> dict[str, Any]:
        appel = appel_courant()
        await _rpc(crm, appel.jeton or "", "lane_import", {"p_channel": channel_id, "p_lane": lane_id}, "lane", lane_id)
        return {"lane": await _couloir_lu(crm, appel.jeton or "", appel.espace or "", lane_id, channel_id)}

    moteur.enregistrer(
        serveur,
        crm_lane_import,
        Declaration(famille="structure", action="create", espace="channel:channel_id", autres=("lane:lane_id",)),
        titre="Import a shared lane into a channel",
        description=(
            "Links a track lane or a workspace lane to a channel, below the lanes the channel already has. The lane stays defined once and "
            "is shared: changing it changes it for every channel that uses it. A manual lane whose affaires are already in another manual "
            "lane of this channel is refused, with the number of affaires in conflict."
        ),
    )

    async def crm_lane_update(
        lane_id: Annotated[str, Field(description="The lane id")],
        channel_id: Annotated[str | None, Field(description="Required to add or remove affaires, and to move the lane in a channel's order")] = None,
        name: Annotated[str | None, Field(min_length=1, max_length=60)] = None,
        rule: Annotated[dict[str, Any] | None, Field(description="Rule lanes only; replaces the whole rule")] = None,
        add_card_ids: Annotated[list[str] | None, Field(description="Manual lanes only; needs channel_id. An affaire leaves its other manual lane")] = None,
        remove_card_ids: Annotated[list[str] | None, Field(description="Manual lanes only; needs channel_id. Every affaire must be in THIS lane, else the call is refused and nothing changes")] = None,
        after_lane_id: Annotated[str | None, Field(description="Move the lane just after this lane, in this channel's order; needs channel_id")] = None,
        to_top: Annotated[bool, Field(description="Move the lane first, in this channel's order; needs channel_id")] = False,
    ) -> dict[str, Any]:
        appel = appel_courant()
        jeton, espace = appel.jeton or "", appel.espace or ""
        _uuids("add_card_ids", add_card_ids)
        _uuids("remove_card_ids", remove_card_ids)
        if (add_card_ids or remove_card_ids or after_lane_id or to_top) and not channel_id:
            raise RefusArgument("channel_id is required to add or remove affaires and to move a lane: they act in one channel.")
        if after_lane_id and to_top:
            raise RefusArgument("Give after_lane_id or to_top, not both.")
        if name is None and rule is None and not (add_card_ids or remove_card_ids or after_lane_id or to_top):
            raise RefusArgument("Give at least one thing to change: name, rule, add_card_ids, remove_card_ids, after_lane_id or to_top.")
        # Les affaires se résolvent AVANT toute écriture : une affaire hors du channel refuse l'appel entier, sans rien changer.
        ajouts = await _rattachements(crm, jeton, channel_id, add_card_ids) if add_card_ids and channel_id else []
        retraits = await _rattachements(crm, jeton, channel_id, remove_card_ids) if remove_card_ids and channel_id else []
        if retraits:
            # `lane_unplace` n'a AUCUN argument de couloir : il sort l'affaire de CELUI où elle est. Le couloir nommé doit donc être celui où elle est
            # — sans quoi l'outil viderait un autre couloir en disant avoir touché celui-ci. Tout ou rien, avant la moindre écriture.
            membres_du_couloir = await _lire(
                crm, jeton, "lane_members", {"lane_id": f"eq.{lane_id}", "placement_id": f"in.({','.join(retraits)})", "select": "placement_id"}, "lane", lane_id
            )
            presents = {str(m["placement_id"]) for m in membres_du_couloir}
            etrangeres = [carte for carte, rattachement in zip(dict.fromkeys(remove_card_ids or []), retraits) if rattachement not in presents]
            if etrangeres:
                raise RefusArgument(
                    "card_not_in_lane — these affaires are not in this lane (they are in another lane, or in none): "
                    + ", ".join(etrangeres) + ". Nothing was changed."
                )
        faits: list[str] = []
        quittes = 0
        try:
            if name is not None or rule is not None:
                await _rpc(crm, jeton, "lane_update", {"p_lane": lane_id, "p_name": name, "p_rule": rule}, "lane", lane_id)
                faits += (["name"] if name is not None else []) + (["rule"] if rule is not None else [])
            if ajouts:
                # L'exclusivité (§4.3) : une affaire qui est dans un AUTRE couloir manuel de ce channel le quitte, et on le dit.
                membres = await _lire(
                    crm, jeton, "lane_members", {"placement_id": f"in.({','.join(ajouts)})", "select": "lane_id,placement_id"}, "lane", lane_id
                )
                quittes = len({str(m["placement_id"]) for m in membres if str(m["lane_id"]) != lane_id})
                await _rpc(crm, jeton, "lane_place", {"p_lane": lane_id, "p_placements": ajouts}, "lane", lane_id)
                faits.append("add_card_ids")
            if retraits:
                await _rpc(crm, jeton, "lane_unplace", {"p_placements": retraits}, "lane", lane_id)
                faits.append("remove_card_ids")
            if after_lane_id or to_top:
                await _rpc(crm, jeton, "lane_reorder", {"p_channel": channel_id, "p_lane": lane_id, "p_after": after_lane_id or None}, "lane", lane_id)
                faits.append("order")
        except ToolError as erreur:
            if faits:
                raise type(erreur)(f"{erreur} Already done before this refusal: {', '.join(faits)}.") from erreur
            raise
        lu = await _couloir_lu(crm, jeton, espace, lane_id, channel_id)
        resultat: dict[str, Any] = {"lane": lu, "done": faits}
        if add_card_ids:
            resultat["moved_from_other_lanes"] = quittes
        if lu.get("scope") != "channel":
            resultat["shared_by_channels"] = lu.get("channel_count")
        return resultat

    moteur.enregistrer(
        serveur,
        crm_lane_update,
        Declaration(famille="structure", action="update", espace="lane:lane_id", autres=("channel:channel_id", "lane:after_lane_id")),
        titre="Update a lane",
        description=(
            "Renames a lane, changes a rule lane's rule, adds or removes affaires of a manual lane, or moves the lane in a channel's order — "
            "any of these in one call, done in this order; the first refusal stops the call and says what was already done. An affaire is in one "
            "manual lane per channel: adding it to a manual lane takes it out of another, and moved_from_other_lanes says how many. "
            "Changing an imported lane changes it for EVERY channel that uses it: shared_by_channels says how many — tell the person."
        ),
    )

    async def crm_lane_delete(
        lane_id: Annotated[str, Field(description="The lane id")],
        channel_id: Annotated[str | None, Field(description="An imported lane: unlink it from THIS channel (it stays defined elsewhere)")] = None,
        for_all_channels: Annotated[bool, Field(description="An imported lane: delete it for EVERY channel (workspace administrators only)")] = False,
    ) -> dict[str, Any]:
        appel = appel_courant()
        jeton = appel.jeton or ""
        lignes = await _lire(crm, jeton, "lanes", {"id": f"eq.{lane_id}", "select": "id,scope"}, "lane", lane_id)
        if len(lignes) != 1:
            raise RefusCrm(introuvable("lane", lane_id))
        liens = await _lire(crm, jeton, "channel_lanes", {"lane_id": f"eq.{lane_id}", "select": "channel_id"}, "lane", lane_id)
        usages = len(liens)
        if channel_id:
            # Le nombre de channels que l'ÉCRAN dit est celui de `board_lanes` — le total, sans filtre de lecture (§5.4) ; `channel_lanes` sous la RLS de la personne
            # ne rend que les channels qu'elle lit, et sous-compterait pour qui ne lit pas tous les channels du couloir (revue de 7a, F7 a).
            lus = await _rpc(crm, jeton, "board_lanes", {"p_channel": channel_id}, "channel", channel_id, lecture=True)
            ici = next((c for c in (lus if isinstance(lus, list) else []) if isinstance(c, dict) and str(c.get("lane_id")) == lane_id), None)
            if ici is not None and isinstance(ici.get("channel_count"), int):
                usages = ici["channel_count"]
        if lignes[0]["scope"] == "channel":
            await _rpc(crm, jeton, "lane_delete", {"p_lane": lane_id}, "lane", lane_id)
            return {"deleted": True, "unlinked": False, "channel_count": usages}
        if channel_id and for_all_channels:
            raise RefusArgument("Give channel_id (unlink the lane from that channel) or for_all_channels=true (delete it for all), not both.")
        if for_all_channels:
            await _rpc(crm, jeton, "lane_delete", {"p_lane": lane_id}, "lane", lane_id)
            return {"deleted": True, "unlinked": False, "channel_count": usages}
        if not channel_id:
            raise RefusArgument(
                "channel_or_scope_required — this lane is shared: give channel_id to unlink it from that channel, or for_all_channels=true to delete it for "
                f"all of its {usages} channel(s). Nothing was deleted."
            )
        await _rpc(crm, jeton, "lane_unlink", {"p_channel": channel_id, "p_lane": lane_id}, "lane", lane_id)
        return {"deleted": False, "unlinked": True, "channel_count": max(usages - 1, 0)}

    moteur.enregistrer(
        serveur,
        crm_lane_delete,
        Declaration(famille="structure", action="delete", espace="lane:lane_id", autres=("channel:channel_id",)),
        titre="Delete a lane, or unlink it from a channel",
        description=(
            "DESTROYS a lane definition — a lane holds no business data: a rule lane is recreated from its rule, and deleting a manual lane loses "
            "its hand-picked selection (no affaire is touched). A lane of one channel is deleted. A SHARED lane needs a choice: channel_id unlinks it "
            "from that channel only (it stays defined for the others); for_all_channels=true deletes it for every channel that uses it (workspace "
            "administrators only), and channel_count says how many used it — tell the person BEFORE calling. Without either it refuses; it never "
            "deletes by default. Confirm with the person first."
        ),
        destructif=True,
    )
