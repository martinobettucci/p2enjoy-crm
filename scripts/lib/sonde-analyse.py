# @spec INC-298 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.20 (e) — lit les journaux de `scripts/sonde-reconstruction.sh` et nomme les fenêtres où `GET` ou `POST` sur /rest/v1/ ne rend pas du JSON.
# Usage : python3 scripts/lib/sonde-analyse.py <préfixe>   (lit <préfixe>-<i>.log)
import sys, glob, re
FORME = re.compile(r'(\w+)=(.*?)(?=\s\w+=|$)')
def mauvais(champ):
    st, taille, typ = (champ.split(':', 2) + ['', ''])[:3]
    return not (st.startswith('2') or st in ('400', '401', '403', '409')) or 'json' not in typ
for chemin in sorted(glob.glob(sys.argv[1] + '-*.log')):
    if 'reconstruction' in chemin: continue
    lignes = [l.split() for l in open(chemin) if l.strip()]
    fen = []; cur = None
    for l in lignes:
        t = float(l[0]); g = l[1][4:]; p = l[2][5:]
        ips = dict(FORME.findall(' '.join(l[3:])))
        mal = mauvais(g) or mauvais(p)
        if mal and cur is None: cur = [t, t, g, p, ips, ips]
        elif mal: cur[1] = t; cur[5] = ips
        elif cur is not None: fen.append(cur); cur = None
    if cur: fen.append(cur)
    print(chemin.split('/')[-1], ':', len(lignes), 'échantillons,', len(fen), 'fenêtre(s) hors JSON')
    for f in fen:
        print('   %.1f s, GET=%s POST=%s ; adresses début %s ; fin %s' % (f[1] - f[0], f[2], f[3], f[4], f[5]))
