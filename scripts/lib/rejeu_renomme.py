#!/usr/bin/env python3
# @spec INC-286 lot 6 (docs/BACKLOG.md « Lot L ») — docs/SPEC-fonctions-publiques-anglais.md §6 (les harnais qui rejouent une migration historique) ;
#       docs/DAT.md §12 bis règle 10 (aucun mélange français/anglais dans le domaine) ; docs/SPEC-test-harness.md §7.2 (un harnais dégrade réellement et constate la restauration)
#
# REJEU À TRAVERS LA CORRESPONDANCE DU LOT 6. Une migration passée ne se réécrit JAMAIS ; mais plusieurs harnais `verify-*.sh` la DÉGRADENT (un motif remplacé dans son texte), la rejouent pour voir
# rougir la suite, puis la rejouent telle quelle pour restaurer. Depuis la `0216`, ce texte historique recrée une fonction à son ANCIEN nom (ou appelle une fonction qui n'existe plus) : la
# dégradation porterait sur la mauvaise fonction et la « restauration » réinstallerait un ancien nom. Ce filtre lit le SQL (fichier ou entrée standard) et écrit le MÊME SQL avec les noms du lot 6 :
#   - les noms de fonction (partout dans le code, jamais `app.<nom>` : les fonctions internes sont du lot 8) ;
#   - les paramètres et les colonnes rendues PROPRES À LA FONCTION que l'instruction définit (`create function X`), ainsi que celles des fonctions que son corps appelle ;
#   - les noms entre accents graves ou à tiret bas dans les commentaires et dans les textes de `comment on` ;
#   - les VALEURS posées par une fonction (`global_search.kind`), dans les chaînes de sa définition.
# La table est celle de la garde de clôture (`scripts/lib/fonctions-anglais-noms.txt`) : une seule source. Les motifs de dégradation d'un harnais restent ceux du texte HISTORIQUE (ils se cherchent
# dans le fichier, avant le rejeu) ; seul le rejeu passe par ce filtre.
# usage : rejeu_renomme.py [fichier.sql]   (sans argument : l'entrée standard)
import os
import re
import sys

TABLE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fonctions-anglais-noms.txt')


def lire_table(chemin=TABLE):
    """-> (fonctions {ancien: nouveau}, colonnes {fonction_ancienne: {ancien: nouveau}} (P, R et G), valeurs {fonction: {ancien: nouveau}}).
    Les clés des paramètres et des colonnes rendues sont les noms d'AVANT ; la fonction est désignée par son ancien nom (colonne 4)."""
    fonctions, noms, valeurs = {}, {}, {}
    with open(chemin, encoding='utf-8') as f:
        for ligne in f:
            ligne = ligne.rstrip('\n')
            if not ligne or ligne.startswith('#'):
                continue
            champs = ligne.split('\t')
            classe, ancien, nouveau = champs[0], champs[1], champs[2]
            fonction = champs[3] if len(champs) > 3 else ''
            if classe == 'F':
                fonctions[ancien] = nouveau
            elif classe in ('P', 'R', 'G'):
                noms.setdefault(fonction, {})[ancien] = nouveau
            elif classe == 'V':
                valeurs.setdefault(fonction.split('.')[0], {})[ancien] = nouveau
    return fonctions, noms, valeurs


def _segmenter(texte):
    """Découpe en segments (genre, texte) : 'code', 'chaine', 'commentaire', 'dollar' (le tag, puis le contenu rendu séparément). Un `;` de niveau zéro termine une instruction."""
    segments, i, n, tampon = [], 0, len(texte), []

    def vider():
        if tampon:
            segments.append(('code', ''.join(tampon)))
            tampon.clear()

    while i < n:
        c = texte[i]
        if texte.startswith('--', i):
            j = texte.find('\n', i)
            j = n if j < 0 else j
            vider(); segments.append(('commentaire', texte[i:j])); i = j; continue
        if texte.startswith('/*', i):
            j = texte.find('*/', i + 2)
            j = n if j < 0 else j + 2
            vider(); segments.append(('commentaire', texte[i:j])); i = j; continue
        if c == "'":
            j = i + 1
            while j < n:
                if texte[j] == "'" and j + 1 < n and texte[j + 1] == "'":
                    j += 2
                    continue
                if texte[j] == "'":
                    break
                j += 1
            vider(); segments.append(('chaine', texte[i:j + 1])); i = j + 1; continue
        if c == '$':
            m = re.match(r'\$([A-Za-z_]*)\$', texte[i:i + 40])
            if m:
                tag = m.group(0)
                j = texte.find(tag, i + len(tag))
                fin = n if j < 0 else j + len(tag)
                vider(); segments.append(('dollar', texte[i:fin])); i = fin; continue
        tampon.append(c)
        i += 1
    vider()
    return segments


def instructions(texte):
    """Les instructions du texte, `;` compris (le `;` d'un corps entre `$$` n'en coupe pas une)."""
    resultat, courante = [], []
    for genre, seg in _segmenter(texte):
        if genre == 'code':
            reste = seg
            while ';' in reste:
                avant, _, reste = reste.partition(';')
                courante.append(avant + ';')
                resultat.append(''.join(courante))
                courante = []
            courante.append(reste)
        else:
            courante.append(seg)
    if ''.join(courante):
        resultat.append(''.join(courante))
    return resultat


class Convertisseur:
    def __init__(self, chemin=TABLE):
        self.fonctions, self.noms, self.valeurs = lire_table(chemin)

    @staticmethod
    def _remplacer(texte, table, pas_app=False):
        for ancien, nouveau in sorted(table.items(), key=lambda kv: -len(kv[0])):
            garde = r'(?<![\w$-])' + (r'(?<!app\.)' if pas_app else '')
            texte = re.sub(garde + re.escape(ancien) + r'(?![\w$-])', nouveau, texte)
        return texte

    def _prose(self, texte):
        """Dans un commentaire ou un texte de `comment on` : les identifiants entre accents graves, et les noms à tiret bas."""
        morceaux = re.split(r'(`[^`\n]*`)', texte)
        sortie = []
        for m in morceaux:
            if m.startswith('`') and m.endswith('`') and len(m) > 1:
                sortie.append(self._remplacer(m, self.fonctions, True))
            else:
                sortie.append(self._remplacer(m, {a: b for a, b in self.fonctions.items() if '_' in a}, True))
        return ''.join(sortie)

    def _definie(self, instruction):
        """L'ancien nom de la fonction que l'instruction CRÉE (`create [or replace] function [public.]X(`), sinon None."""
        sans = '\n'.join(seg for genre, seg in _segmenter(instruction) if genre in ('code',))
        m = re.search(r'create\s+(?:or\s+replace\s+)?function\s+(?:(?:public|app)\.)?"?([a-z_0-9]+)"?\s*\(', sans, re.IGNORECASE)
        return m.group(1) if m else None

    def convertir_instruction(self, instruction):
        definie = self._definie(instruction)
        code = ' '.join(seg for genre, seg in _segmenter(instruction) if genre == 'code')
        est_comment = re.match(r'\s*comment\s+on\s', code, re.IGNORECASE) is not None  # un commentaire de tête (`-- …`) n'empêche pas l'instruction d'être un `comment on`
        colonnes, valeurs = {}, {}
        if definie:
            # les colonnes rendues et les paramètres de la fonction DÉFINIE (si elle est du lot), puis celles des fonctions du lot qu'elle APPELLE (y compris une fonction interne `app.<nom>` qui en lit une)
            appelees = [f for f in self.fonctions if re.search(r'(?<![\w$-])' + re.escape(f) + r'\s*\(', instruction)]
            for f in [definie] + appelees:
                colonnes.update(self.noms.get(f, {}))
            valeurs = self.valeurs.get(self.fonctions.get(definie, definie), {})  # la table des valeurs désigne la fonction par son NOUVEAU nom (`global_search.kind`)  # la table des valeurs désigne la fonction par son NOUVEAU nom (`global_search.kind`)
        sortie = []
        for genre, seg in _segmenter(instruction):
            if genre == 'code':
                seg = self._remplacer(seg, self.fonctions, True)
                seg = self._remplacer(seg, colonnes)
            elif genre == 'commentaire':
                seg = self._prose(seg)
            elif genre == 'chaine':
                brut = seg[1:-1].replace("''", "'")
                if brut in valeurs:
                    seg = "'" + valeurs[brut].replace("'", "''") + "'"
                elif est_comment:
                    seg = "'" + self._prose(brut).replace("'", "''") + "'"
            else:  # dollar : le tag et le contenu (un corps de fonction), converti avec le MÊME contexte
                tag = re.match(r'\$[A-Za-z_]*\$', seg).group(0)
                interieur = seg[len(tag):-len(tag)] if seg.endswith(tag) and len(seg) >= 2 * len(tag) else seg[len(tag):]
                fin = tag if seg.endswith(tag) and len(seg) >= 2 * len(tag) else ''
                sortie.append(tag + self._convertir_corps(interieur, colonnes, valeurs, est_comment) + fin)
                continue
            sortie.append(seg)
        return ''.join(sortie)

    def _convertir_corps(self, corps, colonnes, valeurs, est_comment):
        sortie = []
        for genre, seg in _segmenter(corps):
            if genre == 'code':
                seg = self._remplacer(seg, self.fonctions, True)
                seg = self._remplacer(seg, colonnes)
            elif genre == 'commentaire':
                seg = self._prose(seg)
            elif genre == 'chaine':
                brut = seg[1:-1].replace("''", "'")
                if brut in valeurs:
                    seg = "'" + valeurs[brut].replace("'", "''") + "'"
            elif genre == 'dollar':
                tag = re.match(r'\$[A-Za-z_]*\$', seg).group(0)
                sous = seg[len(tag):-len(tag)] if seg.endswith(tag) and len(seg) >= 2 * len(tag) else seg[len(tag):]
                fin = tag if seg.endswith(tag) and len(seg) >= 2 * len(tag) else ''
                seg = tag + self._convertir_corps(sous, colonnes, valeurs, est_comment) + fin
            sortie.append(seg)
        return ''.join(sortie)

    def convertir(self, texte):
        return ''.join(self.convertir_instruction(i) for i in instructions(texte))


def main(argv):
    texte = open(argv[1], encoding='utf-8').read() if len(argv) > 1 else sys.stdin.read()
    sys.stdout.write(Convertisseur().convertir(texte))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
