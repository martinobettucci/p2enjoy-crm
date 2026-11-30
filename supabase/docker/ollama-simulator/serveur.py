# @spec CRM-097 (docs/BACKLOG.md) — tranche T1 : le simulateur du serveur Ollama, pour les preuves
# @spec docs/SPEC-ia.md §8 (les preuves n'appellent jamais le serveur réel), §11.6 (instrumentation du seul
#       développement ; scénarios), §3 (le contrat MESURÉ que le simulateur reproduit)
# @spec CRM-097 tranche T3.b — docs/SPEC-ia.md §13.5 (le scénario `modification`, dérivé du workflow vivant que la
#       fonction envoie) ; docs/JOURNAL.md décision 620
# @spec CRM-113 tranche T2 — docs/SPEC-ia.md §14.6 (le scénario `catalog` : un nœud du catalogue du seed sous un libellé
#       surchargé, un nœud du catalogue redéclaré, un champ `montant`) ; docs/JOURNAL.md décisions 646 et 677
# @spec CRM-113 tranche T5 — l'étape du scénario `catalog` porte `label` et `probability` (décision 679)
# @spec CRM-112 (docs/BACKLOG.md) — tranche T7 : le scénario `common_field`, un champ `siret` qui reprend un champ de
#       l'affaire de l'espace (docs/SPEC-ia.md §14.11, décision 851)
# @spec CRM-141 (docs/BACKLOG.md) — tranche T2 : les scénarios `labels` — déterministe, lu dans la demande, avec une clé
#       inconnue que la fonction doit rejeter — et `outage` — un `500` à chaque génération (docs/SPEC-ia.md §15.5)
# @spec CRM-163 (docs/BACKLOG.md) — le scénario `labels_slow` : la réponse de `labels`, après une attente, pour une
#       passe plus longue que les 10 s d'attente du runtime (docs/SPEC-ia.md §16.6)
# @spec CRM-166 (docs/BACKLOG.md) — tranche T1 : les scénarios `inbox`, `inbox_slow` et `inbox_invalid` — le plan de l'assistant de l'inbox,
#       déterministe, lu dans la demande (docs/SPEC-ia.md §17.9)
#
# Bibliothèque standard seule. Le scénario voyage comme clé — `Bearer simulated-<scénario>` —, là où le serveur
# réel attend la sienne : la fonction `ai` n'a qu'un chemin d'appel, et ce sont les preuves qui choisissent.
# Réponses calquées sur celles mesurées le 2026-10-02 : `401` « clé API manquante », `403` « origine non
# autorisée pour cette clé », `/api/tags` qui sert `gemma4:e2b`, `/api/chat` à sortie structurée.

import json
import re
import time
import unicodedata
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

MODELE = "gemma4:e2b"

VALIDE = {
    "workflow": {"name": "Cycle d'une agence web"},
    "nodes": [
        {"key": "Prise_de_Contact", "label": "Prise de contact", "nature": "open", "probability": 10},
        {"key": "Maquette", "label": "Maquette et devis", "nature": "open", "probability": 40},
        {"key": "Gagne_Web", "label": "Gagné", "nature": "won", "probability": 100},
        {"key": "Perdu_Web", "label": "Perdu", "nature": "lost", "probability": 0},
    ],
    "steps": [
        {"node": "Prise_de_Contact", "is_initial": True},
        {"node": "Maquette", "is_initial": False},
        {"node": "Gagne_Web", "is_initial": False},
        {"node": "Perdu_Web", "is_initial": False},
    ],
    "transitions": [
        {"from": "Prise_de_Contact", "to": "Maquette", "label": "Lancer la maquette", "require_comment": False},
        {"from": "Maquette", "to": "Gagne_Web", "label": "Devis signé", "require_comment": False},
        {"from": "Prise_de_Contact", "to": "Perdu_Web", "label": "Abandonner", "require_comment": True},
        {"from": "Maquette", "to": "Perdu_Web", "label": "Abandonner", "require_comment": True},
    ],
    "fields": [
        {"key": "Budget", "label": "Budget", "type": "money", "options": None, "currency": "EUR", "help_text": None},
        {"key": "Type_de_site", "label": "Type de site", "type": "select", "options": ["Vitrine", "E-commerce"], "currency": None, "help_text": None},
    ],
    "rules": [{"field": "Budget", "step": "Maquette", "visibility": "required"}],
    "required_fields": [{"from": "Maquette", "to": "Gagne_Web", "field": "Budget"}],
}

# Conforme au schéma, mais deux étapes initiales et une transition vers une étape absente.
INCOHERENTE = json.loads(json.dumps(VALIDE))
INCOHERENTE["steps"][1]["is_initial"] = True
INCOHERENTE["transitions"].append({"from": "Gagne_Web", "to": "Relance", "label": "Relancer", "require_comment": False})

# Une création sur le catalogue du SEED (docs/SPEC-ia.md §14.6) : « prospection » visée sous le nom « Premier contact »
# et une autre probabilité ; « negociation » redéclarée sous sa propre clé (`node_already_in_catalog`) ; un champ
# `montant` (`native_field`). Exactement ces deux défauts, écrits par la base.
CATALOGUE = {
    "workflow": {"name": "Ventes accompagnées"},
    "nodes": [{"key": "negociation", "label": "Discussion commerciale", "nature": "open", "probability": 50}],
    "steps": [
        {"node": "prospection", "is_initial": True, "label": "Premier contact", "probability": 15},
        {"node": "negociation", "is_initial": False, "label": None, "probability": None},
        {"node": "livre", "is_initial": False, "label": None, "probability": None},
        {"node": "perdu", "is_initial": False, "label": None, "probability": None},
    ],
    "transitions": [
        {"from": "prospection", "to": "negociation", "label": "Engager la discussion", "require_comment": False},
        {"from": "negociation", "to": "livre", "label": "Conclure", "require_comment": False},
        {"from": "prospection", "to": "perdu", "label": "Abandonner", "require_comment": True},
        {"from": "negociation", "to": "perdu", "label": "Abandonner", "require_comment": True},
    ],
    "fields": [
        {"key": "montant", "label": "Montant", "type": "money", "options": None, "currency": "EUR", "help_text": None},
        {"key": "source", "label": "Source", "type": "select", "options": ["Salon", "Recommandation"], "currency": None, "help_text": None},
    ],
    "rules": [{"field": "source", "step": "prospection", "visibility": "visible"}],
    "required_fields": [],
}

# `CRM-112` T7 (docs/SPEC-ia.md §14.11, décision 851) : une création sur le catalogue du SEED, valide à un champ près —
# `siret`, au libellé « SIRET », qui reprend le champ de l'affaire `siret` de l'espace (`common_field`). Exactement ce
# défaut, écrit par la base, dans un espace qui déclare ce champ ; aucun ailleurs.
CHAMP_COMMUN = {
    "workflow": {"name": "Ventes aux entreprises"},
    "nodes": [],
    "steps": [
        {"node": "prospection", "is_initial": True, "label": None, "probability": None},
        {"node": "negociation", "is_initial": False, "label": None, "probability": None},
        {"node": "livre", "is_initial": False, "label": None, "probability": None},
        {"node": "perdu", "is_initial": False, "label": None, "probability": None},
    ],
    "transitions": [
        {"from": "prospection", "to": "negociation", "label": "Engager la discussion", "require_comment": False},
        {"from": "negociation", "to": "livre", "label": "Conclure", "require_comment": False},
        {"from": "prospection", "to": "perdu", "label": "Abandonner", "require_comment": True},
        {"from": "negociation", "to": "perdu", "label": "Abandonner", "require_comment": True},
    ],
    "fields": [
        {"key": "siret", "label": "SIRET", "type": "text", "options": None, "currency": None, "help_text": None},
        {"key": "source", "label": "Source", "type": "select", "options": ["Salon", "Recommandation"], "currency": None, "help_text": None},
    ],
    "rules": [{"field": "source", "step": "prospection", "visibility": "visible"}],
    "required_fields": [],
}

CONTENUS = {
    "valid": json.dumps(VALIDE, ensure_ascii=False),
    "catalog": json.dumps(CATALOGUE, ensure_ascii=False),
    "common_field": json.dumps(CHAMP_COMMUN, ensure_ascii=False),
    "inconsistent": json.dumps(INCOHERENTE, ensure_ascii=False),
    "invalid": "Voici votre workflow : une prise de contact, puis un devis.",
}

# Le repère que la fonction pose devant le workflow vivant (`supabase/functions/ia/consignes.ts`).
REPERE_VIVANT = "Le workflow actuel (JSON) :"
QUALIFICATION = "qualification-ia"


def modification(messages):
    """La cible d'une modification : le workflow vivant SANS sa deuxième étape ni rien qui la vise, avec l'étape
    « qualification-ia » après l'initiale, reliée à l'initiale et à l'étape qui suivait la retirée. `remappages`
    reste vide : la destination des affaires de l'étape retirée revient à l'administrateur."""
    vivant = None
    for message in messages:
        lignes = str(message.get("content", "")).split("\n")
        if REPERE_VIVANT in lignes:
            vivant = json.loads(lignes[lignes.index(REPERE_VIVANT) + 1])
    if not isinstance(vivant, dict) or len(vivant.get("steps", [])) < 3:
        return "Je ne vois aucun workflow à faire évoluer."
    etapes = vivant["steps"]
    retiree, suivante = etapes[1]["node"], etapes[2]["node"]
    initiale = next((e["node"] for e in etapes if e["is_initial"]), etapes[0]["node"])
    cible = dict(vivant)
    cible["nodes"] = [{"key": QUALIFICATION, "label": "Qualification", "nature": "open", "probability": 30}]
    restantes = [e for e in etapes if e["node"] != retiree]
    rang = next(i for i, e in enumerate(restantes) if e["node"] == initiale) + 1
    cible["steps"] = restantes[:rang] + [{"node": QUALIFICATION, "is_initial": False}] + restantes[rang:]
    cible["transitions"] = [t for t in vivant["transitions"] if retiree not in (t["from"], t["to"])] + [
        {"from": initiale, "to": QUALIFICATION, "label": "Qualifier", "require_comment": False},
        {"from": QUALIFICATION, "to": suivante, "label": "Engager", "require_comment": False},
    ]
    cible["rules"] = [r for r in vivant["rules"] if r["step"] != retiree]
    cible["required_fields"] = [x for x in vivant["required_fields"] if retiree not in (x["from"], x["to"])]
    cible["remappings"] = []
    return json.dumps(cible, ensure_ascii=False)


# `CRM-141` T2 : les scénarios dont la réponse se calcule, et celui qui tombe en panne.
# `CRM-166` : `inbox`, `inbox_slow` et `inbox_invalid` — le plan de l'assistant de l'inbox (docs/SPEC-ia.md §17.9).
SCENARIOS_CALCULES = {"modification", "labels", "labels_slow", "outage", "inbox", "inbox_slow", "inbox_invalid"}

# `CRM-166` : l'attente de chaque génération du scénario `inbox_slow`, en secondes.
ATTENTE_INBOX_LENT = 4

# `CRM-163` : l'attente de chaque génération du scénario `labels_slow`, en secondes.
ATTENTE_PASTILLES_LENTES = 4


def _sans_accents(texte):
    return "".join(c for c in unicodedata.normalize("NFD", texte.lower()) if unicodedata.category(c) != "Mn")


def pastilles(messages):
    """Rend la clé de chaque pastille dont un mot du NOM (quatre lettres au moins) paraît dans l'objet ou le texte du
    mail, sans accents ni casse — plus `p99`, une clé que la demande n'a jamais posée et que la fonction doit rejeter
    (docs/SPEC-ia.md §15.3, §15.5). Le simulateur lit la demande telle que la fonction l'écrit."""
    demande = "\n".join(m.get("content", "") for m in messages if m.get("role") == "user")
    lignes = re.findall(r"^- (p\d+) : (.+?) — ", demande, re.M)
    mail = demande.split("\nMail :\n", 1)[1] if "\nMail :\n" in demande else ""
    objet = re.search(r"^Objet : (.*)$", mail, re.M)
    texte = mail.split("\nTexte :\n", 1)[1] if "\nTexte :\n" in mail else ""
    cible = _sans_accents((objet.group(1) if objet else "") + " " + texte)
    cles = [
        cle for cle, nom in lignes
        if any(len(mot) >= 4 and mot in cible for mot in re.findall(r"\w+", _sans_accents(nom)))
    ]
    return json.dumps({"labels": cles + ["p99"]}, ensure_ascii=False)


def inbox(messages):
    """Le plan de l'assistant de l'inbox, calculé du texte de la demande tel que la fonction l'écrit (docs/SPEC-ia.md §17.9) : une action
    par verbe reconnu dans la demande écrite — « non lu », « lu », « sommeil », « supprime ici », « supprime partout », « bloque »,
    « transfere », « pastille <nom> », « classe dans <titre> » — pour chaque fil du lot, plus DEUX entrées que la fonction doit
    rejeter : un fil `f99` et, sur le premier fil, une cible `p99`."""
    contenu = "\n".join(m.get("content", "") for m in messages if m.get("role") == "user")
    demande = _sans_accents(contenu.split("Demande de la personne :\n", 1)[1].split("\n\nPastilles possibles :", 1)[0]) if "Demande de la personne :" in contenu else ""
    pastilles = re.findall(r"^- (p\d+) : (.+?)(?: — .*)?$", contenu.split("Pastilles possibles :", 1)[1].split("Affaires où classer :", 1)[0], re.M) if "Pastilles possibles :" in contenu else []
    affaires = re.findall(r"^- (a\d+) : (.+)$", contenu.split("Affaires où classer :", 1)[1].split("Membres à qui transférer :", 1)[0], re.M) if "Affaires où classer :" in contenu else []
    membres = re.findall(r"^- (u\d+) : (.+)$", contenu.split("Membres à qui transférer :", 1)[1].split("Durées de sommeil", 1)[0], re.M) if "Membres à qui transférer :" in contenu else []
    fils = re.findall(r"^\[(f\d+)\]$", contenu, re.M)
    motif = "Demandé par la personne."

    def action(nom, cible=""):
        return {"action": nom, "target": cible, "reason": motif}

    actions = []
    for cle, nom in pastilles:
        if "pastille " + _sans_accents(nom) in demande:
            actions.append(action("set_label", cle))
    for cle, titre in affaires:
        if "classe dans " + _sans_accents(titre) in demande:
            actions.append(action("file_to_card", cle))
    if "non lu" in demande:
        actions.append(action("mark_unread"))
    elif re.search(r"\blu\b", demande):
        actions.append(action("mark_read"))
    if "sommeil" in demande:  # ia-anglais: ancien nom (un mot LU dans la demande, rédigée en français : ni un contrat ni une clé)
        actions.append(action("snooze", "tomorrow"))
    if "transfere" in demande and membres:  # ia-anglais: ancien nom (un mot LU dans la demande, rédigée en français : ni un contrat ni une clé)
        actions.append(action("forward_to_member", membres[0][0]))
    if "bloque" in demande:
        actions.append(action("block_sender"))
    if "supprime partout" in demande:
        actions.append(action("delete_everywhere"))
    elif "supprime ici" in demande:
        actions.append(action("delete_here"))
    plans = [{"thread": fil, "actions": list(actions)} for fil in fils if actions]
    if plans:
        plans[0]["actions"] = plans[0]["actions"] + [action("set_label", "p99")]
    plans.append({"thread": "f99", "actions": [action("mark_read")]})
    return json.dumps({"plans": plans}, ensure_ascii=False)


class Simulateur(BaseHTTPRequestHandler):
    def _repondre(self, statut, corps):
        donnees = json.dumps(corps, ensure_ascii=False).encode("utf-8")
        self.send_response(statut)
        self.send_header("content-type", "application/json; charset=utf-8")
        self.send_header("content-length", str(len(donnees)))
        self.end_headers()
        self.wfile.write(donnees)

    def _scenario(self):
        """Rend le scénario, ou répond lui-même le refus du serveur réel et rend None."""
        autorisation = self.headers.get("authorization", "")
        if not autorisation.startswith("Bearer ") or autorisation[7:].strip() == "":
            self._repondre(401, {"error": "clé API manquante"})
            return None
        cle = autorisation[7:].strip()
        scenario = cle[len("simulated-"):] if cle.startswith("simulated-") else ""
        if scenario == "key_rejected" or (scenario not in CONTENUS and scenario not in SCENARIOS_CALCULES):
            self._repondre(403, {"error": "origine non autorisée pour cette clé"})
            return None
        return scenario

    def do_GET(self):
        if self.path == "/sante":
            self._repondre(200, {"status": "ok"})
            return
        if self.path != "/api/tags":
            self._repondre(404, {"error": "introuvable"})
            return
        if self._scenario() is None:
            return
        self._repondre(200, {"models": [{"name": "all-minilm:latest"}, {"name": MODELE}]})

    def do_POST(self):
        if self.path != "/api/chat":
            self._repondre(404, {"error": "introuvable"})
            return
        longueur = int(self.headers.get("content-length", "0") or "0")
        corps = json.loads(self.rfile.read(longueur) or b"{}")
        scenario = self._scenario()
        if scenario is None:
            return
        if corps.get("stream") is not False or not isinstance(corps.get("format"), dict):
            self._repondre(400, {"error": "sortie structurée attendue"})
            return
        if scenario == "outage":
            self._repondre(500, {"error": "panne simulée"})
            return
        if scenario == "modification":
            contenu = modification(corps.get("messages", []))
        elif scenario == "labels":
            contenu = pastilles(corps.get("messages", []))
        elif scenario == "inbox":
            contenu = inbox(corps.get("messages", []))
        elif scenario == "inbox_slow":
            time.sleep(ATTENTE_INBOX_LENT)
            contenu = inbox(corps.get("messages", []))
        elif scenario == "inbox_invalid":
            contenu = json.dumps({"rien": 1})
        elif scenario == "labels_slow":
            # Le serveur est multi-fil : l'attente ne retient que cette requête.
            time.sleep(ATTENTE_PASTILLES_LENTES)
            contenu = pastilles(corps.get("messages", []))
        else:
            contenu = CONTENUS[scenario]
        self._repondre(200, {
            "model": corps.get("model", MODELE),
            "message": {
                "role": "assistant",
                "content": contenu,
            },
            "done": True,
            "prompt_eval_count": 537,
            "eval_count": 668,
            "total_duration": 1_000_000,
        })

    def log_message(self, format, *args):  # noqa: A002 — signature imposée par BaseHTTPRequestHandler
        # Une ligne par requête, sans corps ni en-tête : la clé n'est jamais écrite.
        print(json.dumps({"service": "ollama-simulator", "requete": self.requestline.split(" ")[:2]}), flush=True)


if __name__ == "__main__":
    ThreadingHTTPServer(("0.0.0.0", 11434), Simulateur).serve_forever()
