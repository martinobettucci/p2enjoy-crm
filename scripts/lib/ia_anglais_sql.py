#!/usr/bin/env python3
"""@spec INC-286 lot 4 (docs/BACKLOG.md, « Lot J ») ; docs/SPEC-ia.md §18.6 — l'analyse et la conversion des noms de contrat de l'assistant IA dans un fichier SQL (pgTAP, seed SQL) par SEGMENTS : code, chaînes, dollar-quotes, commentaires.

Code : mot entier S ou G (une table, une colonne, une fonction). Chaîne : une clé JSON `"nom"`, la chaîne ENTIÈRE si elle est un nom, un mot spécifique (S) n'importe où.
Dollar-quote `$$ … $$` : traité comme du code (avec ses chaînes). Commentaires : seulement les noms entre accents graves. Les marqueurs `ia-anglais: ancien nom` protègent une ligne.
usage : conv_sql.py [--ecrire] fichier…
"""
import re
import sys

import os
NOMS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ia-anglais-noms.txt')
rows = [l.rstrip('\n').split('\t') for l in open(NOMS, encoding='utf-8') if l.strip() and not l.startswith('#')]
S = {a: b for c, a, b in rows if c == 'S'}
G = {a: b for c, a, b in rows if c == 'G'}
M = {a: b for c, a, b in rows if c == 'M'}
ALL = {**G, **S}
MARQUEUR = 'ia-anglais: ancien nom'
MODES = {'valide': 'valid', 'incoherente': 'inconsistent', 'invalide': 'invalid', 'panne': 'outage', 'pastilles_lentes': 'labels_slow', 'catalogue': 'catalog',
         'champ_commun': 'common_field', 'inbox_lent': 'inbox_slow', 'inbox_invalide': 'inbox_invalid', 'pastilles': 'labels', 'cle_refusee': 'key_rejected',
         'delai_depasse': 'timeout', 'reponse_invalide': 'invalid_response', 'serveur_injoignable': 'server_unreachable'}
comptes = {}

def cpt(k, n=1):
    comptes[k] = comptes.get(k, 0) + n

def dans_chaine(t):
    """Contenu d'une chaîne SQL ('…', sans les apostrophes)."""
    if re.search(r'(?<![A-Za-z_-])/ia/', t):                           # une URL vers la fonction : 'http://functions:9000/ia/pastilles/evaluer' -> '…/ai/labels/evaluate'
        ROUTES = {'etat': 'status', 'revue': 'review', 'pastilles': 'labels', 'evaluer': 'evaluate'}
        t2 = re.sub(r'(?<![A-Za-z_-])/ia/', '/ai/', t)
        t2 = re.sub(r'(?<=/ai/)(?:[a-z]+/)*', lambda mo: mo.group(0), t2)
        t2 = re.sub(r'(?<=/)(etat|revue|pastilles|evaluer)(?=[/?]|$)', lambda mo: ROUTES[mo.group(1)], t2)
        cpt('/ia/'); return t2
    sans_doublons = t.replace("''", "'")
    if sans_doublons in M:                                       # un message d'exception (les apostrophes sont doublées dans une chaîne SQL)
        cpt(sans_doublons); return M[sans_doublons].replace("'", "''")
    if re.fullmatch(r'[a-z_]+(\[[^\]]*\])?(\.[a-z_]+(\[[^\]]*\])?)+|[a-z_]+\[[^\]]*\](\.[a-z_]+(\[[^\]]*\])?)*', t):
        # un chemin dans une proposition : 'etapes[%s].noeud' -> 'steps[%s].node'
        def seg(m):
            mot = m.group(0)
            if mot in ALL:
                cpt(mot); return ALL[mot]
            return mot
        return re.sub(r'(?<![\w%])[a-z_]+(?=\[|\.|$)|(?<=\.)[a-z_]+', seg, t)
    if re.fullmatch(r'\$(\.[a-z_]+(\[[^\]]*\])?)+', t):                  # un chemin jsonpath entier : '$.etapes[*].noeud' -> '$.steps[*].node'
        return re.sub(r'(?<=\.)[a-z_]+', lambda mo: (cpt(mo.group(0)) or ALL[mo.group(0)]) if mo.group(0) in ALL else mo.group(0), t)
    if '"chemin"' in t or '"path"' in t:                         # un JSON de défauts écrit en littéral : la valeur de `"path": "champs[0].choix"` est un chemin de la proposition
        def chemin_json(m):
            return m.group(1) + dans_chaine(m.group(2)) + m.group(3)
        t = re.sub(r'("(?:chemin|path)"\s*:\s*")([^"]+)(")', chemin_json, t)
    chemin = re.fullmatch(r'\{([a-z0-9_,]+)\}', t)
    if chemin:                                                   # un chemin jsonb : '{noeuds,0,probabilite}'
        morceaux = chemin.group(1).split(',')
        nouveaux = [ALL.get(m, m) for m in morceaux]
        for m in morceaux:
            if m in ALL:
                cpt(m)
        return '{' + ','.join(nouveaux) + '}'
    if t in M:
        cpt(t); return M[t]
    if t in ALL:
        cpt(t); return ALL[t]
    r = t
    if re.fullmatch(r'\s*[a-z0-9_.*:!()]+(\s*,\s*[a-z0-9_.*:!()]+)+\s*', r):      # une liste de colonnes PostgREST : chaque élément est UN identifiant
        r = re.sub(r'[a-z0-9_]+', lambda mo: (cpt(mo.group(0)) or ALL[mo.group(0)]) if mo.group(0) in ALL else mo.group(0), r)
    r = re.sub(r'(?<=[?&])([a-z_]+)(?==)', lambda mo: (cpt(mo.group(1)) or ALL[mo.group(1)]) if mo.group(1) in ALL else mo.group(1), r)
    r = re.sub(r'^([a-z_]+)(?==(?:eq|neq|like|ilike|in|is|not|gt|gte|lt|lte|cs|cd)\.)', lambda mo: (cpt(mo.group(1)) or ALL[mo.group(1)]) if mo.group(1) in ALL else mo.group(1), r)   # un filtre PostgREST qui OUVRE la chaîne
    r = re.sub(r'(?<=/functions/v1)/ia(?![-\w])', lambda mo: (cpt('/functions/v1/ia') or '/ai'), r)                 # la route sans barre finale
    for cle in ('select=', 'order='):
        r = re.sub(r'(?<=' + cle + r')([^&\s\'"`]+)', lambda mo: re.sub(r'[a-z0-9_]+', lambda x: (cpt(x.group(0)) or ALL[x.group(0)]) if x.group(0) in ALL else x.group(0), mo.group(1)), r)
    for a, b in S.items():
        r, n = re.subn(r'(?<![\w-])' + re.escape(a) + r'(?![\w-])', b, r)
        cpt(a, n) if n else None
    for a, b in G.items():
        r, n = re.subn(r'(\\?")' + re.escape(a) + r'(\\?")', lambda m, b=b: m.group(1) + b + m.group(2), r)
        cpt(a, n) if n else None
    r, n = re.subn(r'«\s*([a-z0-9_]+)\s*»', lambda m: '« ' + ALL.get(m.group(1), m.group(1)) + ' »', r)
    r, n = re.subn(r'(?<![\w-])simule-(\w+)', lambda m: 'simulated-' + MODES.get(m.group(1), m.group(1)), r)
    r, n = re.subn(r'(?<![\w-])simule-', 'simulated-', r)
    return r

def dans_code(t):
    r = t
    for a, b in ALL.items():                                      # un paramètre de fonction : p_proposition -> p_proposal
        r, n = re.subn(r'(?<![\w$-])p_' + re.escape(a) + r'(?![\w$-])', 'p_' + b, r)
        cpt('p_' + a, n) if n else None
    for a, b in ALL.items():
        r, n = re.subn(r'(?<![\w$-])' + re.escape(a) + r'(?![\w$-])', b, r)
        cpt(a, n) if n else None
    return r

def dans_commentaire(t):
    def sous(m):
        mot = m.group(1)
        v = S.get(mot) or G.get(mot) or M.get(mot)
        if v:
            cpt(mot); return '`' + v + '`'
        return m.group(0)
    return re.sub(r'`([a-z0-9_ \'-]+)`', sous, t)

def convertir(texte):
    out, i, n = [], 0, len(texte)
    code = []
    def vider():
        if code:
            out.append(dans_code(''.join(code))); code.clear()
    while i < n:
        c = texte[i]
        if texte.startswith('--', i):
            j = texte.find('\n', i)
            j = n if j < 0 else j
            ligne = texte[i:j]
            vider(); out.append(ligne if MARQUEUR in ligne else dans_commentaire(ligne)); i = j; continue
        if texte.startswith('/*', i):
            j = texte.find('*/', i + 2); j = n if j < 0 else j + 2
            vider(); out.append(dans_commentaire(texte[i:j])); i = j; continue
        if c == "'":
            j = i + 1
            while j < n:
                if texte[j] == "'" and j + 1 < n and texte[j + 1] == "'":
                    j += 2; continue
                if texte[j] == "'":
                    break
                j += 1
            brut = texte[i + 1:j]
            ligne_debut = texte.rfind('\n', 0, i) + 1
            ligne_fin = texte.find('\n', j); ligne_fin = n if ligne_fin < 0 else ligne_fin
            vider()
            out.append("'" + (brut if MARQUEUR in texte[ligne_debut:ligne_fin] else dans_chaine(brut)) + "'"); i = j + 1; continue
        m = re.match(r'\$([A-Za-z_]*)\$', texte[i:i + 40]) if c == '$' else None
        if m:
            tag = m.group(0)
            j = texte.find(tag, i + len(tag)); j = n if j < 0 else j
            vider(); out.append(tag + convertir(texte[i + len(tag):j]) + (tag if j < n else '')); i = j + (len(tag) if j < n else 0); continue
        code.append(c); i += 1
    vider()
    return ''.join(out)

if __name__ == '__main__':
    args = sys.argv[1:]
    ecrire = '--ecrire' in args
    for chemin in [a for a in args if not a.startswith('--')]:
        comptes.clear()
        brut = open(chemin, encoding='utf-8').read()
        nouveau = convertir(brut)
        if nouveau != brut:
            if ecrire:
                open(chemin, 'w', encoding='utf-8').write(nouveau)
            print(f'{"ÉCRIT" if ecrire else "à blanc"} {chemin} : {sum(comptes.values())} remplacement(s) — ' + ', '.join(f'{k}×{v}' for k, v in sorted(comptes.items(), key=lambda kv: -kv[1])[:7]))


def lignes_a_convertir(texte):
    """[(numéro de ligne, ligne actuelle)] : les lignes où `convertir` change quelque chose — ce que la garde de clôture reporte."""
    nouveau = convertir(texte)
    return [(i + 1, a) for i, (a, b) in enumerate(zip(texte.split('\n'), nouveau.split('\n'))) if a != b]


def lignes_a_convertir_py(texte):
    """Python : seules les CHAÎNES portent un nom de contrat (une variable française est du code) ; [(ligne, texte)] des lignes qu'une conversion changerait."""
    import io, re as _re, tokenize
    res = {}
    for t in tokenize.generate_tokens(io.StringIO(texte).readline):
        if t.type != tokenize.STRING:
            continue
        mo = _re.match(r'^([rRbBuUfF]*)("""|\'\'\'|"|\')(.*)(\2)$', t.string, _re.S)
        if not mo or 'f' in mo.group(1).lower():
            continue
        if mo.group(2) in ('"""', "'''") and t.string.count('\n') >= 1:        # une docstring (ou un texte multiligne) est de la PROSE : l'historique et les explications disent le français
            continue
        if dans_chaine(mo.group(3)) != mo.group(3):
            res[t.start[0]] = texte.split('\n')[t.start[0] - 1]
    return sorted(res.items())
