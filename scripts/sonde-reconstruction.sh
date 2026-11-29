#!/usr/bin/env bash
# @spec INC-298 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.20 (e) — la sonde des reconstructions : mesure, pendant N reconstructions ENCHAÎNÉES de la base de développement,
#       si `/rest/v1/` répond en JSON, par `GET` et par `POST` toutes les ~300 ms, avec l'adresse de rest, studio, meta, storage et realtime.
# @spec docs/JOURNAL.md (Lot G, la sonde) ; docs/SPEC-test-harness.md §3.6 (reconstruire à neuf), §3.9 (le verrou de campagne)
#
# POURQUOI. `INC-298` : le seed d'une reconstruction a reçu, une fois sur plusieurs, la page HTML de Supabase Studio (le catch-all de Kong) là où il attendait PostgREST. Douze reconstructions enchaînées
# (2026-11-29, 5 958 échantillons) n'ont montré QUE la fenêtre attendue d'environ 31 s où les services sont absents, et aucune réponse HTML : l'occurrence n'est pas reproduite. Cette sonde sert à la
# PROCHAINE : la jouer pendant une série, puis lire la fenêtre et les adresses (`python3 scripts/lib/sonde-analyse.py <préfixe>`).
#
# DESTRUCTIF : reconstruit la base N fois — sous verrou de campagne (`scripts/lib/campagne.sh ouvrir --nom … -- scripts/sonde-reconstruction.sh 6 serie1`), jamais pendant que
# d'autres sessions travaillent sur la base ; vérifier d'abord `git status supabase/migrations` (une reconstruction applique le répertoire de l'ARBRE, non poussé compris).
# Usage : scripts/sonde-reconstruction.sh <N> <nom-de-série>   — les journaux : $P2ENJOY_TMP/sonde/<série>-<i>.log
set -uo pipefail
cd "$(dirname "$0")/.."
N=${1:-6}; SERIE=${2:-serie}
source scripts/lib/emplacement.sh
P2ENJOY_TMP=$(emplacement_tmp "${P2ENJOY_ENV_FILE:-.env}")
SP="$P2ENJOY_TMP/sonde"; mkdir -p "$SP"
source scripts/lib/reconstruction.sh
source scripts/lib/conteneur.sh
source scripts/lib/sso.sh 2>/dev/null || true
CLE=$(grep -E '^SERVICE_ROLE_KEY=' .env | cut -d= -f2-)
PORT=$(grep -E '^KONG_HTTP_PORT=' .env | cut -d= -f2-)
API="http://127.0.0.1:$PORT"
PREFIXE=$(conteneur db | sed 's/-db-1$//')
echo_adresses() {
	local s out=""
	for s in rest studio meta storage realtime; do
		out="$out $s=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$PREFIXE-$s-1" 2>/dev/null || echo -)"
	done
	printf '%s' "$out"
}
echantillonner() { # fichier
	while :; do
		local t g p
		t=$(date +%s.%N)
		g=$(curl -s -o /dev/null -w '%{http_code}:%{size_download}:%{content_type}' --max-time 3 -H "apikey: $CLE" -H "Authorization: Bearer $CLE" "$API/rest/v1/workspaces?select=id&limit=1" 2>/dev/null); g=${g:-000:0:-}; g=${g%%;*}
		p=$(curl -s -o /dev/null -w '%{http_code}:%{size_download}:%{content_type}' --max-time 3 -X POST -H "apikey: $CLE" -H "Authorization: Bearer $CLE" -H 'Content-Type: application/json' -d '{}' "$API/rest/v1/workspaces" 2>/dev/null); p=${p:-000:0:-}; p=${p%%;*}
		printf '%s GET=%s POST=%s%s\n' "$t" "$g" "$p" "$(echo_adresses)" >>"$1"
		sleep 0.2
	done
}
for i in $(seq 1 "$N"); do
	J="$SP/$SERIE-$i.log"; : >"$J"
	echantillonner "$J" &
	ECH=$!
	d=$(date +%s)
	reconstruire_base_dev >"$SP/$SERIE-$i.reconstruction.log" 2>&1; code=$?
	# un échantillonnage encore 20 s après la fin : la fenêtre peut se rouvrir
	sleep 20
	kill "$ECH" 2>/dev/null; wait "$ECH" 2>/dev/null
	echo "reconstruction $i : code=$code durée=$(( $(date +%s) - d )) s ; échantillons=$(wc -l <"$J")"
done
python3 scripts/lib/sonde-analyse.py "$SP/$SERIE" || true
echo FINI
