#!/usr/bin/env bash
# @spec INC-311 a (docs/BACKLOG.md « Correctif — INC-311 (a) »), INC-311 et INC-292 (docs/INCONSISTENCY_REPORT.md)
# @spec docs/SPEC-test-harness.md §3.22 (règle de triage ; cette boucle de reproduction), docs/SPEC-edge-functions.md §2 (politique `oneshot`)
# @spec docs/JOURNAL.md décisions 1017 (le diagnostic) et 1018 (la boucle versée à `scripts/`) ; README.md §7 (commandes)
#
# POURQUOI. Le runtime des fonctions edge perd par intermittence la réponse d'un worker qui a pourtant fini : un `503` vide, et
# `connection aborted` dans son journal (INC-311, INC-292). Mesuré le 2026-11-28 : environ 3,3 × 10⁻⁴ par appel, sur machine calme,
# groupé dans le temps quand la machine est chargée. Cette boucle REPRODUIT la perte sans la pile : à chaque appel de la
# fonction réelle `session` (`POST /session/prolonger` sans cookie, qui n'appelle ni la base ni le SSO), elle compte les statuts.
# Elle sert à REMESURER — après une montée de version du runtime, ou quand une campagne porte plus de trois occurrences
# (docs/SPEC-test-harness.md §3.22) —, jamais à tester le produit.
#
# CE QU'ELLE FAIT. Un conteneur JETABLE du runtime, à l'image que le dépôt épingle dans `docker-compose.yml` (ou `--image`), les
# fonctions réelles montées en LECTURE SEULE, sur un port libre de `127.0.0.1`, HORS du réseau de la pile ; `--fils` fils
# concurrents émettent `--appels` appels, une connexion neuve par appel ; le conteneur est retiré à la fin, même sur échec.
# Elle ne touche ni la base, ni Kong, ni aucun conteneur de la pile, et n'a besoin d'aucun secret : l'environnement donné au
# conteneur est factice.
#
# À LA MAIN, JAMAIS EN CAMPAGNE. Elle charge la machine pendant des minutes (≈ 25 appels par seconde, un processeur par fil) :
# elle se joue SOUS LE VERROU DE CAMPAGNE (`scripts/lib/campagne.sh ouvrir --nom <nom> -- scripts/mesurer-perte-session.sh …`), pour
# ne pas fausser les E2E d'une autre session.
#
# Usage : scripts/mesurer-perte-session.sh [--appels N] [--fils N] [--image <image:tag>] [--policy oneshot|per_request]
#   --appels  nombre d'appels (défaut 6000 ; un taux de 3 × 10⁻⁴ en demande au moins 15 000 pour être vu quelques fois)
#   --fils    appels concurrents (défaut 8)
#   --image   image du runtime (défaut : celle de docker-compose.yml)
#   --policy  politique du runtime (défaut `oneshot`, celle de la pile ; `per_request` est écartée, décision 286, et coupe des
#             connexions sous charge soutenue — mesure de 2026-11-28)
# Sortie : une ligne de bilan « statuts, débit, latences, premiers échecs », puis le compte de « connection aborted » du runtime.
# Code 0 si la mesure a pu être faite (même avec des échecs : ils sont la mesure) ; 2 sur un défaut d'usage ou d'outil.
set -euo pipefail

cd "$(dirname "$0")/.."

APPELS=6000
FILS=8
IMAGE=""
POLICY="oneshot"
while [ $# -gt 0 ]; do
	case "$1" in
		--appels) APPELS="${2:?--appels exige un nombre}"; shift 2 ;;
		--fils) FILS="${2:?--fils exige un nombre}"; shift 2 ;;
		--image) IMAGE="${2:?--image exige une image}"; shift 2 ;;
		--policy) POLICY="${2:?--policy exige oneshot ou per_request}"; shift 2 ;;
		*) echo "usage : $0 [--appels N] [--fils N] [--image <image:tag>] [--policy oneshot|per_request]" >&2; exit 2 ;;
	esac
done
case "$APPELS$FILS" in *[!0-9]*) echo "--appels et --fils sont des entiers positifs" >&2; exit 2 ;; esac
[ "$APPELS" -ge 1 ] && [ "$FILS" -ge 1 ] || { echo "--appels et --fils sont des entiers positifs" >&2; exit 2; }
case "$POLICY" in oneshot|per_request) ;; *) echo "--policy : oneshot ou per_request" >&2; exit 2 ;; esac
command -v docker >/dev/null 2>&1 || { echo "docker est requis" >&2; exit 2; }
command -v python3 >/dev/null 2>&1 || { echo "python3 est requis" >&2; exit 2; }

if [ -z "$IMAGE" ]; then
	IMAGE=$(sed -n 's/^[[:space:]]*image:[[:space:]]*\(public\.ecr\.aws\/supabase\/edge-runtime:[^[:space:]]*\).*/\1/p' docker-compose.yml | head -1)
	[ -n "$IMAGE" ] || { echo "image du runtime introuvable dans docker-compose.yml" >&2; exit 2; }
fi

NOM="mesure-perte-session-$$"
TMP=$(mktemp -d)
cleanup() {
	docker rm -f "$NOM" >/dev/null 2>&1 || true
	rm -rf "$TMP"
}
trap cleanup EXIT

# Environnement FACTICE : la fonction `session` le lit au démarrage ; `prolonger` sans cookie ne l'emploie pas.
docker run -d --rm --name "$NOM" -p 127.0.0.1::9000 \
	-v "$PWD/supabase/functions:/home/deno/functions:ro,z" \
	-e SUPABASE_URL=http://kong:8000 -e SUPABASE_ANON_KEY=factice -e SUPABASE_SERVICE_ROLE_KEY=factice \
	-e JWT_SECRET=0123456789abcdef0123456789abcdef -e SSO_OIDC_ISSUER=http://sso.invalide \
	-e SSO_OIDC_CLIENT_ID=factice -e OIDC_CLIENT_SECRET=factice \
	"$IMAGE" start --policy "$POLICY" --main-service /home/deno/functions/main >/dev/null
PORT=$(docker port "$NOM" 9000/tcp | head -1 | sed 's/.*://')
[ -n "$PORT" ] || { echo "port du conteneur introuvable" >&2; exit 2; }

# Attente de la disponibilité du runtime (santé de `main`), bornée.
pret=0
for _ in $(seq 1 30); do
	if curl -fs -o /dev/null --max-time 2 "http://127.0.0.1:$PORT/__health"; then pret=1; break; fi
	sleep 1
done
[ "$pret" = 1 ] || { echo "le runtime n'est pas prêt après 30 s" >&2; docker logs "$NOM" 2>&1 | tail -5 >&2; exit 2; }

cat > "$TMP/charge.py" <<'PY'
import collections, datetime, http.client, sys, threading, time
port, total, fils = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3])
compte = collections.Counter(); verrou = threading.Lock(); echecs = []; latences = []; restant = [total]
def travail():
    while True:
        with verrou:
            if restant[0] <= 0:
                return
            restant[0] -= 1
        debut = time.time()
        try:
            c = http.client.HTTPConnection("127.0.0.1", port, timeout=20)
            c.request("POST", "/session/prolonger", headers={"Origin": "http://127.0.0.1:4173", "Content-Length": "0"})
            r = c.getresponse(); r.read(); statut = r.status; c.close()
        except Exception as e:
            statut = type(e).__name__
        duree = time.time() - debut
        with verrou:
            compte[statut] += 1; latences.append(duree)
            if statut != 200:
                echecs.append((datetime.datetime.now(datetime.timezone.utc).strftime("%H:%M:%S.%f")[:-3], statut))
fils_ = [threading.Thread(target=travail) for _ in range(fils)]
debut = time.time(); [t.start() for t in fils_]; [t.join() for t in fils_]
latences.sort()
print(dict(compte), f"{total / (time.time() - debut):.0f} appels/s",
      f"p50={latences[len(latences) // 2] * 1000:.0f} ms p99={latences[int(len(latences) * .99)] * 1000:.0f} ms", echecs[:5])
PY

echo "image $IMAGE, politique $POLICY, $APPELS appels, $FILS fils, port $PORT"
python3 "$TMP/charge.py" "$PORT" "$APPELS" "$FILS"
echo "connection aborted (journal du runtime) : $(docker logs "$NOM" 2>&1 | grep -c 'connection aborted' || true)"
