#!/usr/bin/env bash
# @verifies INC-286 lot 6 (docs/BACKLOG.md, « Lot L ») — la GARDE DE CLÔTURE des fonctions publiques en anglais : plus AUCUN ancien nom de fonction, de colonne calculée, de paramètre
#           ni de colonne rendue dans le catalogue de la base, ni aucun ancien nom de fonction dans les fichiers
# @verifies docs/SPEC-fonctions-publiques-anglais.md §6 (les preuves, surtout la garde de clôture) ; docs/DAT.md §12 bis (règles 2, 3 et 10) ; docs/JOURNAL.md décisions 1076, 1077 et 1107
#
# POURQUOI. Le responsable a exigé (décision 1076) que chaque domaine soit converti DE BOUT EN BOUT, sans coexistence du français et de l'anglais. Une liste de noms écrite à la main laisse
# passer ce qu'elle ne nomme pas : cette garde BALAIE — le catalogue de la base ET les fichiers — et échoue à la moindre occurrence d'un ancien nom. Les anciens noms viennent de
# `scripts/lib/fonctions-anglais-noms.txt` (la table de correspondances du §3, générée, jamais recopiée à la main). Elle COMPLÈTE la fenêtre sur la pile réelle (décision 1091) : elle ne la remplace pas.
#
# CE QU'ELLE BALAIE.
#   Catalogue : les fonctions publiques (noms), les corps de fonction (public ET app), les paramètres nommés et les colonnes rendues de chaque fonction du lot, les commentaires de fonction, et les
#               valeurs littérales que `global_search` rend.
#   Fichiers  : les noms de FONCTION et de colonne calculée (classe F) dans tous les fichiers suivis, hors l'historique ; `mentionnables`, aussi un mot français et un nom de variable du code
#               (DAT §12 bis, règle 9), seulement en contexte de contrat (`rpc/mentionnables`, `public.mentionnables`, entre guillemets droits) ; les paramètres et les colonnes rendues à NOM SPÉCIFIQUE
#               (classes P et R), hors la CHARGE d'un événement (`payload` : donnée stockée, hors lot). Les colonnes rendues à nom courant (classe G : `titre`, `objet`, `nom`…) ne se cherchent pas
#               dans les fichiers : le compilateur, les tests unitaires et la pile réelle les gardent.
# CE QU'ELLE LAISSE. L'historique (`docs/`, `supabase/migrations/`, `supabase/rollback/`, `CHANGELOG.md`) et les textes de l'interface. Une ligne qui CITE VOLONTAIREMENT un ancien nom (un test « l'ancien
# nom est refusé ») porte le marqueur `fonctions-anglais: ancien nom` ; la garde l'ignore, et la relecture la voit.
#
# Usage :
#   scripts/verify-fonctions-anglais.sh                  catalogue ET fichiers
#   scripts/verify-fonctions-anglais.sh --fichiers       les fichiers seuls (sans pile)
#   scripts/verify-fonctions-anglais.sh --catalogue      le catalogue seul (la pile de développement doit tourner)
#   scripts/verify-fonctions-anglais.sh --montrer        dit AUSSI chaque occurrence (par défaut : les vingt premières par catégorie)
#   FONCTIONS_ANGLAIS_BASE=<base> scripts/verify-fonctions-anglais.sh --catalogue   vise une COPIE JETABLE du même serveur (la répétition de la migration), jamais une autre
#   FONCTIONS_ANGLAIS_CONTENEUR=<conteneur>   nomme le conteneur de la base (hors du dépôt : une copie de travail)
# Code de sortie : 0 aucun ancien nom ; 1 au moins un.

set -uo pipefail
cd "$(dirname "$0")/.."

MODE=tout
MONTRER=false
for arg in "$@"; do
	case "$arg" in
		--fichiers) MODE=fichiers ;;
		--catalogue) MODE=catalogue ;;
		--montrer) MONTRER=true ;;
		-h | --help) sed -n '/^# Usage :/,/^# Code de sortie/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		*) echo "argument inconnu : $arg" >&2; exit 64 ;;
	esac
done

NOMS=scripts/lib/fonctions-anglais-noms.txt
[ -s "$NOMS" ] || { echo "ERREUR : $NOMS absent ou vide." >&2; exit 2; }
total=0

# ── les fichiers ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
balayer_fichiers() {
	NOMS="$NOMS" MONTRER="$MONTRER" python3 - <<'PY'
import os, re, subprocess, sys

lignes_noms = [l.rstrip('\n').split('\t') for l in open(os.environ['NOMS'], encoding='utf-8') if l.strip() and not l.startswith('#')]
fonctions = {a: b for c, a, b, *_ in lignes_noms if c == 'F'}
# les PARAMÈTRES propres à UNE fonction du catalogue (les autres noms, p_terme, p_limite, p_debut, p_fin, p_pieces, p_envoi, sont aussi ceux d'autres fonctions ou d'aides de test) ; le catalogue les garde
PARAMETRES_PROPRES = {'p_ancien_prefixe', 'p_nouveau_prefixe', 'p_delai_secondes', 'p_seuil_minutes', 'p_paliers'}
parametres = {a: b for c, a, b, *_ in lignes_noms if c == 'P' and a in PARAMETRES_PROPRES}
colonnes = {a: b for c, a, b, *_ in lignes_noms if c == 'R'}
valeurs = [(a, b) for c, a, b, *_ in lignes_noms if c == 'V']
montrer = os.environ['MONTRER'] == 'true'
MARQUEUR = 'fonctions-anglais: ancien nom'

try:
    fichiers = subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True, check=True).stdout.split('\n')
except (subprocess.CalledProcessError, FileNotFoundError):   # hors d'un dépôt (copie de travail) : tout l'arbre, hors les dossiers lourds
    fichiers = [os.path.join(d, f)[2:] for d, ds, fs in os.walk('.') if not re.search(r'node_modules|/\.git', d) for f in fs]
EXCLUS = re.compile(r'^(docs/|supabase/migrations/|supabase/rollback/|node_modules/|webapp/dist/|e2e/output/|e2e/report/|e2e/test-results/|package-lock\.json$|CHANGELOG\.md$|\.git/|'
                    r'scripts/verify-fonctions-anglais\.sh$|scripts/lib/fonctions-anglais-noms\.txt$|supabase/tests/0200_fonctions_publiques_anglais\.test\.sql$|scripts/lib/test_rejeu_renomme\.py$)')
BINAIRE = re.compile(r'\.(jpg|jpeg|png|webp|gif|ico|woff2?|ttf|pdf|webm|zip|gz|lock)$')

def borne(a):
    return re.compile(r'(?<![\w$-])(?<!app\.)' + re.escape(a) + r'(?![\w$-])')

AVEC_TIRET_BAS = [(a, borne(a)) for a in fonctions if '_' in a]
# un nom SANS tiret bas (`mentionnables`) : seulement en contexte de contrat
SANS_TIRET_BAS = [(a, [re.compile(p) for p in (r'(?<=public\.)' + a + r'(?![\w$-])', r'(?<=rpc/)' + a + r'(?![\w$-])', r"(?<=['\"])" + a + r"(?=['\"])", r'(?<=from )' + a + r'(?=\()')]) for a in fonctions if '_' not in a]
PARAMS = [(a, borne(a)) for a in parametres]
COLS = [(a, borne(a)) for a in colonnes]
VALEURS = [(a, re.compile(r"'" + re.escape(a) + r"'")) for a, b in valeurs if a != b]

trouvees = {'fonction': [], 'paramètre': [], 'colonne': []}
for chemin in fichiers:
    if not chemin or EXCLUS.match(chemin) or BINAIRE.search(chemin) or not os.path.isfile(chemin):
        continue
    try:
        lignes = open(chemin, encoding='utf-8').read().split('\n')
    except (UnicodeDecodeError, OSError):
        continue
    for i, l in enumerate(lignes, 1):
        if MARQUEUR in l:
            continue
        for a, motif in AVEC_TIRET_BAS:
            if motif.search(l):
                trouvees['fonction'].append((chemin, i, a, fonctions[a], l.strip()[:110]))
        for a, motifs in SANS_TIRET_BAS:
            if any(m.search(l) for m in motifs):
                trouvees['fonction'].append((chemin, i, a, fonctions[a], l.strip()[:110]))
        if 'payload' in l:
            continue
        for a, motif in PARAMS:
            if motif.search(l):
                trouvees['paramètre'].append((chemin, i, a, parametres[a], l.strip()[:110]))
        for a, motif in COLS:
            if motif.search(l):
                trouvees['colonne'].append((chemin, i, a, colonnes[a], l.strip()[:110]))

n = 0
for categorie, liste in trouvees.items():
    n += len(liste)
    if not liste:
        print(f'  fichiers — {categorie} : aucun ancien nom')
        continue
    print(f'  fichiers — {categorie} : {len(liste)} occurrence(s)')
    for chemin, i, a, b, txt in (liste if montrer else liste[:20]):
        print(f'      {chemin}:{i}  {a} → {b}   {txt}')
sys.exit(1 if n else 0)
PY
}

# ── le catalogue ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
balayer_catalogue() {
	local base=${FONCTIONS_ANGLAIS_BASE:-postgres} db
	# shellcheck source=scripts/lib/conteneur.sh
	source scripts/lib/conteneur.sh
	db=${FONCTIONS_ANGLAIS_CONTENEUR:-$(conteneur db)} || { echo "ERREUR : la pile de développement ne tourne pas." >&2; return 2; }
	NOMS="$NOMS" DB="$db" BASE="$base" MONTRER="$MONTRER" python3 - <<'PY'
import os, re, subprocess, sys

lignes_noms = [l.rstrip('\n').split('\t') for l in open(os.environ['NOMS'], encoding='utf-8') if l.strip() and not l.startswith('#')]
fonctions = {a: b for c, a, b, *_ in lignes_noms if c == 'F'}
params = [(a, b, f) for c, a, b, f in (l for l in lignes_noms if l[0] == 'P')]
rendues = [(a, b, f) for c, a, b, f in (l for l in lignes_noms if l[0] in ('R', 'G'))]
valeurs = [(a, b) for c, a, b, *_ in lignes_noms if c == 'V' and a != b]
db, base, montrer = os.environ['DB'], os.environ['BASE'], os.environ['MONTRER'] == 'true'

def sql(requete):
    r = subprocess.run(['docker', 'exec', db, 'psql', '-U', 'postgres', '-d', base, '-qAt', '-F', '\x1f', '-c', requete], capture_output=True, text=True)
    if r.returncode != 0:
        print('ERREUR psql :', r.stderr.strip()[:300], file=sys.stderr); sys.exit(2)
    return [l.split('\x1f') for l in r.stdout.split('\n') if l]

anciens = sorted(fonctions)
liste = ', '.join("'" + a + "'" for a in anciens)
trouvees = []

def rapporter(categorie, lignes):
    global trouvees
    if not lignes:
        print(f'  catalogue — {categorie} : aucun ancien nom'); return
    print(f'  catalogue — {categorie} : {len(lignes)} occurrence(s)')
    for l in (lignes if montrer else lignes[:20]):
        print('      ' + ' | '.join(l))
    trouvees += lignes

rapporter('fonctions publiques à l\'ancien nom', sql(f"select p.proname, pg_get_function_identity_arguments(p.oid) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname in ({liste})"))
# un corps qui APPELLE un ancien nom (`public.<nom>(` ou `<nom>(` en tête de mot ; `app.<nom>` est une fonction INTERNE : lot 8)
rapporter('corps qui appellent un ancien nom', sql(f"""select n.nspname || '.' || p.proname, m.nom from pg_proc p join pg_namespace n on n.oid = p.pronamespace cross join unnest(array[{liste}]) as m(nom)
	where n.nspname in ('public', 'app') and p.prokind in ('f', 'p') and p.prosrc ~ ('(public\\.|[^[:alnum:]_.])' || m.nom || '\\s*\\(') and p.prosrc !~ 'fonctions-anglais: ancien nom'"""))
rapporter('commentaires de fonction qui citent un ancien nom', sql(f"""select n.nspname || '.' || p.proname, m.nom from pg_proc p join pg_namespace n on n.oid = p.pronamespace cross join unnest(array[{liste}]) as m(nom)
	where n.nspname in ('public', 'app') and p.prokind in ('f', 'p') and obj_description(p.oid, 'pg_proc') ~ ('(^|[^[:alnum:]_])' || m.nom || '([^[:alnum:]_]|$)')"""))
# les paramètres nommés et les colonnes rendues : par fonction du lot (sous son NOM NOUVEAU, ou son nom inchangé)
lg = []
for a, b, f in params:
    nouveau = fonctions.get(f, f)
    lg += sql(f"select p.proname, '{a}' from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname in ('{f}', '{nouveau}') and '{a}' = any (p.proargnames)")
rapporter('paramètres à l\'ancien nom', lg)
lg = []
for a, b, f in rendues:
    nouveau = fonctions.get(f, f)
    lg += sql(f"select p.proname, '{a}' from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname in ('{f}', '{nouveau}') and '{a}' = any (p.proargnames)")
rapporter('colonnes rendues à l\'ancien nom', lg)
# aucune fonction publique n'a un paramètre ou une colonne rendue qui est un mot français connu du lot (relevé complet, T1) : `p_terme`, `nombre`
lg = sql("select p.proname, x.n from pg_proc p join pg_namespace n on n.oid = p.pronamespace cross join lateral unnest(p.proargnames) as x(n) where n.nspname = 'public' and x.n in ('p_terme', 'nombre')")
rapporter('paramètres ou colonnes français restants (relevé complet)', lg)
# les valeurs littérales de `global_search` (kind)
lg = []
for a, b in valeurs:
    lg += sql(f"select p.proname, '{a}' from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname in ('recherche_globale', 'global_search') and p.prosrc ~ $q$'{a}'::text$q$")
rapporter('valeurs `kind` à l\'ancien nom (global_search)', lg)
sys.exit(1 if trouvees else 0)
PY
}

code=0
case "$MODE" in
	fichiers) balayer_fichiers || code=1 ;;
	catalogue) balayer_catalogue || code=$? ;;
	tout)
		balayer_catalogue || code=$?
		balayer_fichiers || code=1
		;;
esac
if [ "$code" = 0 ]; then
	echo "OK — aucun ancien nom de fonction, de colonne calculée, de paramètre ni de colonne rendue (INC-286 lot 6)."
else
	echo "ÉCHEC — au moins un ancien nom subsiste (voir ci-dessus)." >&2
fi
exit "$code"
