#!/usr/bin/env bash
# @verifies INC-286 lot 4 (docs/BACKLOG.md, « Lot J ») — la GARDE DE CLÔTURE de l'assistant IA : plus AUCUN ancien nom de contrat dans le domaine
# @verifies docs/SPEC-ia.md §18 (surtout §18.6, la garde de clôture) ; docs/DAT.md §12 bis (règles 1 à 10) ; docs/JOURNAL.md décisions 1076 et 1077
#
# POURQUOI. Le responsable a exigé (décision 1076) que le domaine de l'assistant IA soit converti DE BOUT EN BOUT, sans coexistence du français et de
# l'anglais, et que le désordre des lots précédents ne se répète pas. Une liste de noms écrite à la main laisse passer ce qu'elle ne nomme pas : cette garde
# BALAIE — le catalogue de la base ET les fichiers du domaine — et échoue à la moindre occurrence d'un ancien nom. Les anciens noms viennent de
# `scripts/lib/ia-anglais-noms.txt` (la table de correspondances du §18.2, générée, jamais recopiée à la main).
#
# CE QU'ELLE BALAIE.
#   Catalogue : tables, colonnes, contraintes, index, déclencheurs, politiques, fonctions (noms ET corps), secrets du coffre, tâches pg_cron, VALEURS stockées
#               (portée, statut, origine, derniers échecs des deux tables), codes et clés des défauts, clés des propositions.
#   Fichiers  : les noms SPÉCIFIQUES (classe S) dans tous les fichiers suivis, hors l'historique ; les noms GÉNÉRIQUES (classe G : `etapes`, `cle`, `statut`…)
#               seulement EN POSITION DE CONTRAT (littéral, clé d'objet, propriété) dans les fichiers du domaine — un mot français qui n'est qu'un nom de
#               variable du code (règle 9) n'est pas un contrat.
# CE QU'ELLE LAISSE. L'historique (`docs/`, `supabase/migrations/`, `supabase/rollback/`), les textes de l'interface et les consignes en langage naturel
# (du contenu, pas des identifiants). Une ligne qui CITE VOLONTAIREMENT un ancien nom (un test « l'ancienne route est refusée ») porte le marqueur
# `ia-anglais: ancien nom` ; la garde l'ignore, et la relecture la voit.
#
# Usage :
#   scripts/verify-ia-anglais.sh                  catalogue ET fichiers
#   scripts/verify-ia-anglais.sh --fichiers       les fichiers seuls (sans pile)
#   scripts/verify-ia-anglais.sh --catalogue      le catalogue seul (la pile de développement doit tourner)
#   scripts/verify-ia-anglais.sh --montrer        dit AUSSI chaque occurrence (par défaut : les vingt premières par catégorie)
#   IA_ANGLAIS_BASE=<base> scripts/verify-ia-anglais.sh --catalogue   vise une COPIE JETABLE du même serveur (la répétition de la migration), jamais une autre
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

NOMS=scripts/lib/ia-anglais-noms.txt
[ -s "$NOMS" ] || { echo "ERREUR : $NOMS absent ou vide." >&2; exit 2; }
total=0

# ── les fichiers ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
balayer_fichiers() {
	NOMS="$NOMS" MONTRER="$MONTRER" python3 - <<'PY'
import os, re, subprocess, sys

noms = [l.rstrip('\n').split('\t') for l in open(os.environ['NOMS'], encoding='utf-8') if l.strip() and not l.startswith('#')]
spec = [(a, b) for c, a, b in noms if c == 'S']
gen = [(a, b) for c, a, b in noms if c == 'G']
msg = [(a, b) for c, a, b in noms if c == 'M']
montrer = os.environ['MONTRER'] == 'true'

try:
    fichiers = subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True, check=True).stdout.split('\n')
except (subprocess.CalledProcessError, FileNotFoundError):   # hors d'un dépôt (copie de travail) : tout l'arbre, hors les dossiers lourds
    fichiers = [os.path.join(d, f)[2:] for d, ds, fs in os.walk('.') if not re.search(r'node_modules|/\.git', d) for f in fs]
EXCLUS = re.compile(r'^(docs/|supabase/migrations/|supabase/rollback/|node_modules/|webapp/dist/|e2e/output/|e2e/report/|e2e/test-results/|package-lock\.json$|'
                    r'scripts/verify-ia-anglais\.sh$|supabase/tests/0198_assistant_ia_anglais\.test\.sql$|scripts/lib/ia[-_]anglais[-_a-z]*\.(txt|mjs|py)$|CHANGELOG\.md$|\.git/)')
BINAIRE = re.compile(r'\.(jpg|jpeg|png|webp|gif|ico|woff2?|ttf|pdf|webm|zip|gz|lock)$')
# le DOMAINE : les fichiers où un mot générique en position de contrat est un nom de contrat
DOMAINE = re.compile(r'^(supabase/functions/(ia|ai|_ia-[a-z]+|_ai-[a-z]+)/|supabase/docker/ollama-simul[a-z]+/|'
                     r'supabase/tests/[0-9]+_(suggestion|generateur_ia|accepter_suggestion|pastilles|assistant)[^/]*$|'
                     r'e2e/api/(ia|assistant-ia|assistant-inbox|pastilles-evaluation|ia-generateur)[^/]*$)')
# Les specs d'INTERFACE et de MANUEL ne sont pas dans ce périmètre générique : leurs propriétés (`palier.nom`, `illustrer({ nom })`) sont celles de leurs propres aides ; leur conversion est
# prouvée par la pile réelle (E2E UI et manuel) et par le compilateur, et leurs noms SPÉCIFIQUES par la partie « nom spécifique » ci-dessus.
MARQUEUR = 'ia-anglais: ancien nom'

def code_sans_commentaire(ligne, ext):
    # les commentaires (`//`, `#`, `--`) disent l'historique en français : ils ne sont pas un contrat
    if ext in ('ts', 'tsx', 'js', 'mjs'):
        return re.sub(r'(^|\s)//.*$', '', ligne)
    if ext in ('py', 'sh', 'yml', 'yaml'):
        return re.sub(r'(^|\s)#.*$', '', ligne)
    if ext == 'sql':
        return re.sub(r'--.*$', '', ligne)
    return ligne

def positions_de_contrat(ligne, nom, ext):
    q = re.escape(nom)
    motifs = [r"""['"`]""" + q + r"""['"`]""", r'\.' + q + r'\b', r'(?<![\w.])' + q + r'\s*\??:', r'\[' + q + r'\]']
    if ext == 'sql':
        motifs = [r'(?<![\w\'])' + q + r'(?![\w\'])', r"'" + q + r"'"]
    return any(re.search(m, ligne) for m in motifs)

constats = {}
ts_domaine, ts_autres = [], []
for chemin in fichiers:
    if not chemin or EXCLUS.match(chemin) or BINAIRE.search(chemin) or not os.path.isfile(chemin):
        continue
    ext = chemin.rsplit('.', 1)[-1] if '.' in chemin else ''
    try:
        lignes = open(chemin, encoding='utf-8').read().split('\n')
    except (UnicodeDecodeError, OSError):
        continue
    en_domaine = bool(DOMAINE.match(chemin))
    if ext in ('ts', 'tsx'):                      # TypeScript : l'ARBRE SYNTAXIQUE décide (un paramètre ou une variable française n'est pas un contrat)
        (ts_domaine if en_domaine else ts_autres).append(chemin)
        continue
    if ext == 'py' and en_domaine:                 # Python du domaine (le simulateur) : les chaînes seules
        sys.path.insert(0, 'scripts/lib')
        import ia_anglais_sql
        for n, texte_ligne in ia_anglais_sql.lignes_a_convertir_py('\n'.join(lignes)):
            if MARQUEUR not in texte_ligne:
                constats.setdefault('G', []).append((chemin, n, '(nom de contrat)', '(voir la table)', texte_ligne.strip()))
        continue
    if ext == 'sql' and en_domaine:                # SQL du domaine : le module partagé (code, chaînes, dollar-quotes, commentaires)
        sys.path.insert(0, 'scripts/lib')
        import ia_anglais_sql
        for n, texte_ligne in ia_anglais_sql.lignes_a_convertir('\n'.join(lignes)):
            if MARQUEUR not in texte_ligne:
                constats.setdefault('G', []).append((chemin, n, '(nom de contrat)', '(voir la table)', texte_ligne.strip()))
        continue
    for n, brute in enumerate(lignes, 1):
        if MARQUEUR in brute:
            continue
        ligne = code_sans_commentaire(brute, ext)
        for ancien, nouveau in spec:
            if re.search(r'(?<![\w-])' + re.escape(ancien) + r'(?![\w-])', ligne) or (ancien.endswith('_') and ancien in ligne):
                constats.setdefault('S', []).append((chemin, n, ancien, nouveau, brute.strip()))
        for phrase, nouveau in msg:
            if re.search(r"""['"`]""" + re.escape(phrase) + r"""['"`]""", ligne):
                constats.setdefault('M', []).append((chemin, n, phrase, nouveau, brute.strip()))
        if en_domaine:
            for ancien, nouveau in gen:
                if positions_de_contrat(ligne, ancien, ext):
                    constats.setdefault('G', []).append((chemin, n, ancien, nouveau, brute.strip()))

classe_de = {a: c for c, a, b in noms} | {a: 'M' for a, b in msg}
def balayer_ts(liste, specifiques):
    for i in range(0, len(liste), 150):
        cmd = ['node', 'scripts/lib/ia-anglais-balayage.mjs'] + (['--specifiques'] if specifiques else []) + [os.environ['NOMS']] + liste[i:i + 150]
        sortie = subprocess.run(cmd, capture_output=True, text=True)
        if sortie.returncode != 0:
            print('  ECHEC balayage TypeScript :', sortie.stderr.strip()[:300]); sys.exit(2)
        for l in sortie.stdout.split('\n'):
            if not l.strip():
                continue
            morceaux = (l.split('\t', 4) + ['', '', '', '', ''])[:5]
            if not morceaux[1].isdigit():                # une ligne qui n'est pas une occurrence (suite d'un texte à retours chariot) : ignorée
                continue
            f, n, ancien, nouveau, texte = morceaux
            constats.setdefault(classe_de.get(ancien, 'G'), []).append((f, int(n), ancien, nouveau, texte))
balayer_ts(ts_domaine, False)
balayer_ts(ts_autres, True)

libelle = {'S': 'nom spécifique', 'G': 'nom générique en position de contrat (fichier du domaine)', 'M': 'message d\'exception'}
total = 0
for c in ('S', 'G', 'M'):
    lst = constats.get(c, [])
    total += len(lst)
    par_fichier = {}
    for chemin, *_ in lst:
        par_fichier[chemin] = par_fichier.get(chemin, 0) + 1
    print(f'  {"ECHEC" if lst else "OK   "} fichiers — {libelle[c]} : {len(lst)} occurrence(s) dans {len(par_fichier)} fichier(s)')
    for chemin, n, ancien, nouveau, texte in lst[: (len(lst) if montrer else 20)]:
        print(f'          {chemin}:{n}  {ancien} → {nouveau}   | {texte[:110]}')
    if not montrer and len(lst) > 20:
        print(f'          … {len(lst) - 20} de plus (--montrer)')
sys.exit(1 if total else 0)
PY
}

# ── le catalogue ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
balayer_catalogue() {
	# shellcheck source=scripts/lib/conteneur.sh
	source scripts/lib/conteneur.sh
	local db sql
	db=$(conteneur db) || { echo "ERREUR : la base de développement ne tourne pas (./runDev.sh)." >&2; return 2; }
	sql=$(python3 - "$NOMS" <<'PY'
import sys
noms = [l.rstrip('\n').split('\t') for l in open(sys.argv[1], encoding='utf-8') if l.strip() and not l.startswith('#')]
q = lambda s: "'" + s.replace("'", "''") + "'"
print("create temp table n (cls text, old text);")
print("insert into n values " + ",".join(f"({q(c)},{q(a)})" for c, a, b in noms) + ";")
print("""
create temp table d (kind text, nom text, ancien text);
-- noms d'objets : spécifique = sous-chaîne ; générique = nom exact seulement
insert into d select 'table', c.relname, n.old from pg_class c join pg_namespace s on s.oid = c.relnamespace, n
 where s.nspname in ('public','app') and c.relkind in ('r','v','m','S','i') and ((n.cls = 'S' and c.relname like '%'||n.old||'%') or (n.cls = 'G' and c.relname = n.old))
   and c.relname ~ '^(ai_|suggestions_ia|mail_label_evaluations)';          -- les objets DU DOMAINE (un index de notifications n'est pas un contrat de l'assistant)
insert into d select 'colonne', c.relname||'.'||a.attname, n.old from pg_attribute a join pg_class c on c.oid = a.attrelid join pg_namespace s on s.oid = c.relnamespace, n
 where s.nspname in ('public','app') and c.relkind in ('r','v','m') and a.attnum > 0 and not a.attisdropped
   and ((n.cls = 'S' and a.attname like '%'||n.old||'%') or (n.cls = 'G' and a.attname = n.old))
   and c.relname ~ '^(ai_|suggestions_ia|mail_label_evaluations$)';
insert into d select 'contrainte', conrelid::regclass::text||'.'||conname, n.old from pg_constraint k, n
 where k.connamespace in (select oid from pg_namespace where nspname in ('public','app')) and ((n.cls = 'S' and conname like '%'||n.old||'%') or (n.cls = 'G' and conname = n.old))
   and k.conrelid::regclass::text ~ '^(public\\.)?(ai_|suggestions_ia|mail_label_evaluations)';
insert into d select 'déclencheur', t.tgrelid::regclass::text||'.'||t.tgname, n.old from pg_trigger t, n
 where not t.tgisinternal and ((n.cls = 'S' and t.tgname like '%'||n.old||'%') or (n.cls = 'G' and t.tgname = n.old));
insert into d select 'politique', p.tablename||'.'||p.policyname, n.old from pg_policies p, n
 where p.schemaname in ('public','app') and ((n.cls = 'S' and p.policyname like '%'||n.old||'%') or (n.cls = 'G' and p.policyname = n.old));
insert into d select 'fonction', sp.nspname||'.'||p.proname, n.old from pg_proc p join pg_namespace sp on sp.oid = p.pronamespace, n
 where sp.nspname in ('public','app') and p.prokind in ('f','p') and ((n.cls = 'S' and p.proname like '%'||n.old||'%') or (n.cls = 'G' and p.proname = n.old));
-- corps : spécifique = mot entier ; générique = littéral entre apostrophes, dans les fonctions du domaine seulement
insert into d select 'corps', sp.nspname||'.'||p.proname, n.old from pg_proc p join pg_namespace sp on sp.oid = p.pronamespace, n
 where sp.nspname in ('public','app') and p.prokind in ('f','p') and n.cls = 'S' and p.prosrc ~ ('(^|[^[:alnum:]_-])'||n.old||'([^[:alnum:]_-]|$)')
   and p.prosrc !~ 'ia-anglais: ancien nom';
insert into d select 'corps (littéral)', sp.nspname||'.'||p.proname, n.old from pg_proc p join pg_namespace sp on sp.oid = p.pronamespace, n
 where sp.nspname in ('public','app') and p.prokind in ('f','p') and n.cls in ('G','M') and p.prosrc like '%''' || n.old || '''%'
   and p.proname ~ '^(ai_|accept_ai|workflow_proposal|labels_wake|record_label_evaluation|verify_label_dispatch|move_track|track_move_|inbox_assistant|accepter_|proposition_|defauts_|suggestions_|pastilles_|document_cible|cle_de_libelle)';
insert into d select 'corps (route)', sp.nspname||'.'||p.proname, '/ia/' from pg_proc p join pg_namespace sp on sp.oid = p.pronamespace
 where sp.nspname in ('public','app') and p.prokind in ('f','p') and p.prosrc like '%/ia/%' and p.prosrc !~ 'ia-anglais: ancien nom';
insert into d select 'coffre', s.name, n.old from vault.secrets s, n where n.cls = 'S' and s.name like '%'||n.old||'%';
insert into d select 'tâche pg_cron', j.jobname, n.old from cron.job j, n where n.cls = 'S' and j.jobname like '%'||n.old||'%';
-- valeurs stockées (seulement si les tables existent sous leur nom nouveau ; sinon l'ancien état est lu tel quel)
do $b$
declare t text; c text;
begin
  for t, c in select * from (values ('ai_suggestions','scope'),('ai_suggestions','status'),('ai_suggestions','last_error'),('ai_suggestion_revisions','origin'),
                                    ('mail_label_evaluations','last_error'),
                                    ('suggestions_ia','portee'),('suggestions_ia','statut'),('suggestions_ia','derniere_erreur'),('suggestions_ia_revisions','origine')) v(t, c)
  loop
    if to_regclass('public.'||t) is not null then
      execute format('insert into d select %L, %L||%L||%L, n.old from n where n.cls in (''S'',''G'') and exists (select 1 from public.%I x where x.%I = n.old)', 'valeur stockée', t, '.', c, t, c);
    end if;
  end loop;
  if to_regclass('public.ai_suggestion_revisions') is not null then
    insert into d select 'clé de proposition', 'ai_suggestion_revisions.proposal', n.old from n
     where n.cls in ('S','G') and exists (select 1 from public.ai_suggestion_revisions r where r.proposal ? n.old);
    insert into d select 'code de défaut', 'ai_suggestion_revisions.defects', n.old from n
     where n.cls in ('S','G') and exists (select 1 from public.ai_suggestion_revisions r, jsonb_array_elements(r.defects) e where e ->> 'code' = n.old);
    insert into d select 'clé de défaut', 'ai_suggestion_revisions.defects', n.old from n
     where n.cls in ('S','G') and exists (select 1 from public.ai_suggestion_revisions r, jsonb_array_elements(r.defects) e where e ? n.old or (e -> 'values') ? n.old);
  end if;
end $b$;
select kind||' | '||nom||' | '||ancien from d order by 1;
""")
PY
)
	local sortie
	sortie=$(printf '%s\n' "$sql" | docker exec -i "$db" psql -U postgres -d "${IA_ANGLAIS_BASE:-postgres}" -qAt -v ON_ERROR_STOP=1 2>&1)
	local rc=$?
	if [ "$rc" != 0 ]; then
		echo "  ECHEC catalogue — la requête de balayage a échoué :"; printf '%s\n' "$sortie" | sed 's/^/          /' | head -12
		return 2
	fi
	local n
	n=$(printf '%s' "$sortie" | grep -c . || true)
	if [ "$n" -gt 0 ]; then
		echo "  ECHEC catalogue — $n occurrence(s) d'un ancien nom :"
		printf '%s\n' "$sortie" | sort | uniq -c | sort -rn | awk '{ $1=""; print "         " $0 }' | head -"$([ "$MONTRER" = true ] && echo 1000 || echo 25)"
		return 1
	fi
	echo "  OK    catalogue — aucun ancien nom (tables, colonnes, contraintes, déclencheurs, politiques, fonctions, corps, coffre, tâches, valeurs stockées)"
	return 0
}

printf '\nGarde de clôture de l'"'"'assistant IA (docs/SPEC-ia.md §18.6)\n'
rc=0
if [ "$MODE" != catalogue ]; then balayer_fichiers || rc=1; fi
if [ "$MODE" != fichiers ]; then balayer_catalogue || rc=1; fi
echo
if [ "$rc" = 0 ]; then
	printf '\033[32mAucun ancien nom : le domaine de l'"'"'assistant IA est converti.\033[0m\n\n'
else
	printf '\033[31mDes anciens noms subsistent : le domaine n'"'"'est pas converti.\033[0m\n\n'
fi
exit "$rc"
