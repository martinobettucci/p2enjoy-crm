#!/usr/bin/env bash
# @verifies CRM-111 (docs/BACKLOG.md) — tranche T1 bis : restaurer par reconstruction (INC-289)
# @verifies docs/SPEC-test-harness.md §3.6 (le mode opératoire et sa preuve) ; docs/DAT.md §3.2 (invariant
# @verifies INC-366 (docs/INCONSISTENCY_REPORT.md) — une reconstruction dont le seed échoue attend l'API, retente une fois, et dit « BASE NON
#           SEEDÉE » au lieu de laisser une base vide en silence (docs/SPEC-test-harness.md §3.6 bis)
# @verifies INC-383 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — l'échec final du seed d'une reconstruction verse la fin des journaux de `mail-sync`, `clamav`, `storage` et
#           `kong` dans son journal (docs/SPEC-test-harness.md §3.26 (b) ; docs/JOURNAL.md décision 1078)
# @verifies CRM-115 (docs/BACKLOG.md) tranche T4 — le contrôle des fichiers Compose ne juge que les conteneurs du projet de
#           la pile (docs/SPEC-pile-par-session.md §3)
#           révisé : une base neuve se construit dans l'ordre), §3.2 bis ; docs/JOURNAL.md décisions 675 et 682
# @verifies INC-298 (docs/INCONSISTENCY_REPORT.md) — la remontée ne recrée pas les services qu'elle n'a pas retirés : l'image de `webapp` reconstruite avant elle
#           (ce que fait `verify-scripts.sh` §7) ne le fait pas recréer, aucune adresse ne glisse, et Kong ne sert aucune page de Studio sur `/rest/v1/`
#           (docs/SPEC-test-harness.md §3.25, étapes 8 et 9 ; docs/JOURNAL.md décisions 1067 et 1074)
#
# Éprouve `reconstruire_base_dev` (`scripts/lib/reconstruction.sh`) sur la pile de développement réelle :
#
#   1. les refus ne touchent à rien : profil autre que `dev`, option inconnue, verrou tenu par une autre
#      session — le conteneur `db` reste le même, en marche ;
#   2. une reconstruction efface ce qu'une dégradation a posé (table sentinelle dans `public`), construit le
#      répertoire dans l'ordre (une ligne d'adoption par fichier), et rend une pile entièrement `healthy` ;
#   3. elle recrée la base et ses seuls dérivés, et rien d'autre : les conteneurs et volumes conservés gardent
#      leur identifiant, ceux du tableau du §3.6 en changent ;
#   3 bis. la sortie de la remontée et du seed est gardée dans un journal (INC-298) ;
#   3 ter. l'image de `webapp` est RECONSTRUITE avant la remontée (son identifiant change, son contenu non) : la remontée ne recrée pas le conteneur,
#      `rest` garde son adresse, et 200 requêtes à connexion neuve sur `/rest/v1/` ne rendent aucune page de Studio (INC-298, décision 1067) ;
#   4. le seed y est convergent (`scripts/verify-seed.sh` sans anomalie), et chaque conteneur cite les deux
#      fichiers Compose (docs/CloudWorker.md §2.2 bis).
#
# DESTRUCTIF POUR LA BASE DE DÉVELOPPEMENT, comme tout harnais qui restaure : elle est reconstruite et
# seedée. La pile doit tourner (`./runDev.sh`).
#
# Usage :
#   scripts/verify-reconstruction.sh
#   scripts/verify-reconstruction.sh --seed-seul   # la seule section 0 (INC-366) : rien n'est reconstruit

set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck source=scripts/lib/reconstruction.sh
source scripts/lib/reconstruction.sh

# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)
COMPOSE=(docker compose --env-file .env -f docker-compose.yml -f docker-compose.dev.yml)
TRAVAIL=$(mktemp -d)
# INC-298 : l'étiquette de l'image de `webapp` est RENDUE à son identifiant d'origine à la sortie, quoi qu'il arrive (section 2).
IMAGE_WEBAPP=''; IMAGE_WEBAPP_ID=''; IMAGE_ESSAI_ID=''; IMAGE_GARDE=''
# Un NOM garde l'image d'origine pendant l'essai : sans lui, déplacer l'étiquette la laisse sans référence, et le magasin d'images peut la supprimer (mesuré le 2026-11-29 : elle avait DISPARU).
rendre_image_webapp() {
	[ -n "$IMAGE_GARDE" ] || return 0
	docker tag "$IMAGE_GARDE" "$IMAGE_WEBAPP" >/dev/null 2>&1 || true
	docker rmi "$IMAGE_GARDE" >/dev/null 2>&1 || true
	[ -z "$IMAGE_ESSAI_ID" ] || docker rmi "$IMAGE_ESSAI_ID" >/dev/null 2>&1 || true
	IMAGE_GARDE=''
}
trap 'rendre_image_webapp; rm -rf "$TRAVAIL"' EXIT

if [ ! -f .env ]; then
	echo "ERREUR : fichier .env absent. Lancez ./runDev.sh, qui l'amorce depuis .env.example." >&2
	exit 1
fi
if ! docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" >/dev/null 2>&1; then
	echo "ERREUR : conteneur $DB_CONTAINER absent. Lancez ./runDev.sh." >&2
	exit 1
fi

failures=0
checks=0
ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }

psql_db() { docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA "$@"; }
id_conteneur() { docker inspect -f '{{.Id}}' "$1" 2>/dev/null || echo absent; }
etat_db() { echo "$(id_conteneur "$DB_CONTAINER") $(docker inspect -f '{{.State.Running}}' "$DB_CONTAINER")"; }
projet=$("${COMPOSE[@]}" config --format json | jq -r '.name')
# `CreatedAt` d'un volume change quand il est détruit puis recréé, et seulement alors.
cree_le() { docker volume inspect -f '{{.CreatedAt}}' "${projet}_$1" 2>/dev/null || echo absent; }

echo
echo "Preuves de CRM-111 T1 bis — reconstruire la base de développement"

# --- 0. INC-366 : le seed d'une reconstruction attend l'API et retente, SANS TOUCHER À LA PILE -----------------------------------
# Éprouvé avec de faux serveurs et de fausses commandes : rien de destructif, et aucune dépendance à l'état de la base.

echo
echo "0. Le seed d'une reconstruction ne laisse pas une base vide en silence (INC-366, docs/SPEC-test-harness.md §3.6 bis)"

serveur_faux() { # <corps> <statut> <type> — écoute sur un port libre, rend le port dans $port_faux
	port_faux=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1])')
	python3 - "$port_faux" "$1" "$2" "$3" <<'PY' &
import sys, http.server
port, corps, statut, type_ = int(sys.argv[1]), sys.argv[2].encode(), int(sys.argv[3]), sys.argv[4]
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(statut); self.send_header('Content-Type', type_); self.send_header('Content-Length', str(len(corps))); self.end_headers(); self.wfile.write(corps)
    def log_message(self, *a): pass
http.server.HTTPServer(('127.0.0.1', port), H).serve_forever()
PY
	serveur_pid=$!
	for _ in $(seq 1 30); do (exec 3<>"/dev/tcp/127.0.0.1/$port_faux") 2>/dev/null && break; sleep 0.1; done
}

if declare -F reconstruction_attendre_api >/dev/null && declare -F reconstruction_seeder >/dev/null; then
	serveur_faux '<!DOCTYPE html><html>404 Next.js</html>' 404 'text/html'; html=$serveur_pid; port_html=$port_faux
	debut=$(date +%s)
	if reconstruction_attendre_api "http://127.0.0.1:$port_html" cle 3 >/dev/null 2>&1; then
		fail "une page HTML 404 a été prise pour une API prête"
	else
		ok "une page HTML 404 (le cas mesuré : la route REST n'est pas encore servie) n'est PAS une API prête — attente bornée (3 s)"
	fi
	kill "$html" 2>/dev/null || true

	serveur_faux '[]' 200 'application/json; charset=utf-8'; json=$serveur_pid; port_json=$port_faux
	reconstruction_attendre_api "http://127.0.0.1:$port_json" cle 5 >/dev/null 2>&1 \
		&& ok "une réponse JSON 200 sur une route REST est une API prête" || fail "une API qui répond en JSON n'est pas reconnue prête"
	kill "$json" 2>/dev/null || true

	journal_faux="$TRAVAIL/seed-faux.log"; : > "$journal_faux"
	sortie=$(reconstruction_seeder "$journal_faux" 0 false 2>&1) && code=0 || code=$?
	if [ "$code" != 0 ] && printf '%s' "$sortie" | grep -q 'BASE NON SEEDÉE' && printf '%s' "$sortie" | grep -q 'nouvel essai'; then
		ok "un seed qui échoue deux fois : un nouvel essai, puis « BASE NON SEEDÉE » et un code d'échec"
	else
		fail "un seed qui échoue deux fois ne le dit pas (code $code) : « $sortie »"
	fi
	# INC-383 (b), docs/SPEC-test-harness.md §3.26 : l'échec FINAL verse la fin des journaux des services qui expliquent un seed mort — le reset suivant les détruit.
	manque=''
	for service in mail-sync clamav storage kong; do
		grep -q "=== docker logs --tail 200 $service " "$journal_faux" || manque="$manque $service"
	done
	[ -z "$manque" ] && ok "l'échec final du seed verse dans le journal la fin des journaux de mail-sync, clamav, storage et kong (INC-383 b)" \
		|| fail "l'échec final du seed ne verse pas les journaux de :$manque (INC-383 b)"

	essais="$TRAVAIL/essais"; : > "$essais"
	seed_capricieux() { echo x >> "$essais"; [ "$(wc -l < "$essais")" -ge 2 ]; }
	sortie=$(reconstruction_seeder "$journal_faux" 0 seed_capricieux 2>&1) && code=0 || code=$?
	if [ "$code" = 0 ] && [ "$(wc -l < "$essais")" = 2 ] && ! printf '%s' "$sortie" | grep -q 'BASE NON SEEDÉE'; then
		ok "un seed qui réussit au second essai : deux essais exactement, succès, rien d'alarmant"
	else
		fail "le second essai n'est pas fait ou mal rendu (code $code, $(wc -l < "$essais") essai(s)) : « $sortie »"
	fi

	journal_ok="$TRAVAIL/seed-ok.log"; : > "$journal_ok"; : > "$essais"
	reconstruction_seeder "$journal_ok" 0 seed_capricieux >/dev/null 2>&1 || true
	! grep -q '=== docker logs' "$journal_ok" && ok "un seed qui réussit (même au second essai) ne verse aucun journal de service (INC-383 b)" \
		|| fail "un seed réussi verse des journaux de service dans le journal de reconstruction"

	: > "$essais"
	seed_bon() { echo x >> "$essais"; true; }
	reconstruction_seeder "$journal_faux" 0 seed_bon >/dev/null 2>&1 \
		&& [ "$(wc -l < "$essais")" = 1 ] && ok "un seed qui réussit d'emblée n'est joué qu'une fois" || fail "un seed réussi est rejoué"
else
	fail "reconstruction_attendre_api et reconstruction_seeder n'existent pas : une reconstruction dont le seed échoue laisse une base vide en silence"
fi

# `--seed-seul` : ne joue que la section 0, qui ne touche à rien (ni base, ni pile) — la preuve d'INC-366 sans reconstruire.
if [ "${1:-}" = "--seed-seul" ]; then
	echo
	if [ "$failures" -eq 0 ]; then printf '\033[32m%d contrôles, aucune anomalie.\033[0m\n' "$checks"; exit 0; fi
	printf '\033[31m%d contrôles, %d en échec.\033[0m\n' "$checks" "$failures"
	exit 1
fi

# --- 1. Les refus ne touchent à rien ---------------------------------------------------------------

echo
echo "1. Refus, sans rien arrêter (docs/SPEC-test-harness.md §3.6, étapes 1 et 2)"

avant=$(etat_db)
sed 's/^P2ENJOY_ENV_PROFILE=.*/P2ENJOY_ENV_PROFILE=prod/' .env > "$TRAVAIL/env-prod"
if ENV_FILE="$TRAVAIL/env-prod" reconstruire_base_dev >"$TRAVAIL/refus.log" 2>&1; then
	fail "un fichier d'environnement de profil prod est accepté"
elif grep -q "« dev » exigé" "$TRAVAIL/refus.log" && [ "$(etat_db)" = "$avant" ]; then
	ok "profil prod : refus nommé, et la base est le même conteneur, toujours en marche"
else
	fail "profil prod : refus sans motif, ou la base a été touchée — $(cat "$TRAVAIL/refus.log")"
fi

if reconstruire_base_dev --tout >"$TRAVAIL/option.log" 2>&1; then
	fail "une option inconnue est acceptée"
elif grep -q "option inconnue" "$TRAVAIL/option.log" && [ "$(etat_db)" = "$avant" ]; then
	ok "option inconnue : refus nommé, rien n'est arrêté"
else
	fail "option inconnue : refus sans motif, ou la base a été touchée"
fi

# Une autre session tient le verrou : la reconstruction attend, puis renonce sans rien détruire.
flock "$TRAVAIL/verrou" sleep 30 &
porteur=$!
sleep 1
if RECONSTRUCTION_VERROU="$TRAVAIL/verrou" RECONSTRUCTION_ATTENTE=2 reconstruire_base_dev >"$TRAVAIL/verrou.log" 2>&1; then
	fail "la reconstruction passe outre un verrou tenu"
elif grep -q "non obtenu" "$TRAVAIL/verrou.log" && [ "$(etat_db)" = "$avant" ]; then
	ok "verrou tenu par une autre session : renonce après l'attente, rien n'est arrêté"
else
	fail "verrou tenu : échec sans motif, ou la base a été touchée — $(cat "$TRAVAIL/verrou.log")"
fi
kill "$porteur" 2>/dev/null || true
wait "$porteur" 2>/dev/null || true

# --- 2. Une reconstruction efface la dégradation et construit dans l'ordre --------------------------

echo
echo "2. Reconstruction (§3.6, étapes 3 à 7)"

CONSERVES=()
for s in keycloak kong minio webapp mcp functions; do CONSERVES+=("$(conteneur "$s")"); done
RECREES=("$DB_CONTAINER" "$(conteneur stalwart)" "$(conteneur mail-sync)")
declare -A id_avant
for c in "${CONSERVES[@]}" "${RECREES[@]}"; do id_avant[$c]=$(id_conteneur "$c"); done
declare -A vol_avant
for v in minio-data clamav-data mcp-etat webapp-node-modules "${RECONSTRUCTION_VOLUMES[@]}"; do vol_avant[$v]=$(cree_le "$v"); done

# La dégradation : une table que ni le répertoire ni le seed ne créent.
psql_db -v ON_ERROR_STOP=1 -c "create table public.reconstruction_sentinelle (id int); insert into public.reconstruction_sentinelle values (1);"
[ "$(psql_db -c "select to_regclass('public.reconstruction_sentinelle') is not null")" = t ] \
	&& ok "dégradation posée : public.reconstruction_sentinelle existe avant la reconstruction" \
	|| fail "la table sentinelle n'a pas pu être posée"

# --- INC-298 (docs/SPEC-test-harness.md §3.25, étapes 8 et 9, décision 1067) : l'image de `webapp` est RECONSTRUITE avant la remontée ----------------
# C'est ce que fait `verify-scripts.sh` §7 (« build sans cache »). Une remontée qui recrée alors `webapp` le démarre TÔT, avant `storage`, `realtime`, `meta` et `studio` :
# il prend une adresse de la bande basse, tout ce qui démarre après glisse d'un cran, `studio` prend l'ancienne adresse de `rest`, et les workers de Kong qui la tiennent
# encore servent la page de Studio. L'image d'essai a le même contenu et un autre identifiant (une étiquette) : c'est tout ce qu'un `compose up` regarde.
PORT_KONG=$(sed -n 's/^KONG_HTTP_PORT=//p' .env | tail -n 1 | tr -d "\"'\r")
CLE_SERVICE=$(sed -n 's/^SERVICE_ROLE_KEY=//p' .env | tail -n 1 | tr -d "\"'\r")
# `<n>` requêtes, chacune sur une connexion NEUVE (un worker de Kong après l'autre) : le nombre de réponses qui ne sont pas du JSON — la page de Studio.
pages_hors_json() {
	local n=$1 i hors=0 type
	for i in $(seq 1 "$n"); do
		type=$(curl -s -o /dev/null -w '%{content_type}' --max-time 5 -H "apikey: $CLE_SERVICE" -H "Authorization: Bearer $CLE_SERVICE" \
			"http://127.0.0.1:$PORT_KONG/rest/v1/workspaces?select=id&limit=1" 2>/dev/null || true)
		case "$type" in application/json*) ;; *) hors=$((hors + 1)) ;; esac
	done
	echo "$hors"
}
adresse_service() { docker inspect -f "{{(index .NetworkSettings.Networks \"${projet}_default\").IPAddress}}" "$(conteneur "$1")" 2>/dev/null || echo absente; }
WEBAPP=$(conteneur webapp)
# `webapp` est construit (`build:`), sa configuration ne porte pas de nom d'image : on lit celui du conteneur.
IMAGE_WEBAPP=$(docker inspect -f '{{.Config.Image}}' "$WEBAPP")
IMAGE_WEBAPP_ID=$(docker image inspect -f '{{.Id}}' "$IMAGE_WEBAPP")
ADRESSE_REST_AVANT=$(adresse_service rest)
chauffe=$(pages_hors_json 200)
[ "$chauffe" = 0 ] && ok "avant l'essai, 200 requêtes à connexion neuve sur /rest/v1/ : du JSON partout — les workers de Kong tiennent l'adresse de rest ($ADRESSE_REST_AVANT)" \
	|| fail "avant l'essai déjà, $chauffe réponses sur 200 ne sont pas du JSON"
IMAGE_GARDE="inc298-webapp-origine:$$"
docker tag "$IMAGE_WEBAPP_ID" "$IMAGE_GARDE"
# borné (INC-367, `scripts-bornes.test.ts`) : un réseau muet ne gèle pas le verrou ; la construction ne tire rien (`FROM` local) et dure quelques secondes.
printf 'FROM %s\nLABEL inc298.essai=%s\n' "$IMAGE_GARDE" "$$" | timeout 180 docker build -q -t "$IMAGE_WEBAPP" - >/dev/null
IMAGE_ESSAI_ID=$(docker image inspect -f '{{.Id}}' "$IMAGE_WEBAPP")
[ "$IMAGE_ESSAI_ID" != "$IMAGE_WEBAPP_ID" ] \
	&& ok "l'image de webapp est reconstruite : son identifiant change, son contenu non (comme verify-scripts.sh §7)" \
	|| fail "l'identifiant de l'image de webapp n'a pas changé : l'essai ne prouve rien"

debut=$(date +%s)
if reconstruire_base_dev >"$TRAVAIL/reconstruction.log" 2>&1; then
	ok "reconstruire_base_dev se termine en 0, en $(( $(date +%s) - debut )) s"
else
	fail "reconstruire_base_dev échoue : $(cat "$TRAVAIL/reconstruction.log")"
fi

# INC-298 : la sortie de la remontée et du seed est gardée, pour qu'un échec intermittent reste diagnosticable.
grep -q "Container $DB_CONTAINER" "$RECONSTRUCTION_JOURNAL" && grep -q "verify-seed.sh" "$RECONSTRUCTION_JOURNAL" \
	&& ok "le journal $RECONSTRUCTION_JOURNAL garde la sortie de la remontée et du seed (INC-298)" \
	|| fail "le journal de reconstruction ne garde pas la sortie de la remontée et du seed (INC-298)"

[ "$(psql_db -c "select to_regclass('public.reconstruction_sentinelle') is null")" = t ] \
	&& ok "la table sentinelle a disparu : la base est neuve, pas rejouée" \
	|| fail "la table sentinelle subsiste : la base n'a pas été reconstruite"

attendus=$(find supabase/migrations -maxdepth 1 -name '*.sql' | wc -l | tr -d ' ')
inscrits=$(psql_db -c "select count(*) filter (where mode = 'adoption') || ':' || count(*) from app.migrations_appliquees")
[ "$inscrits" = "$attendus:$attendus" ] \
	&& ok "le registre porte les $attendus fichiers du répertoire, tous en adoption : construits dans l'ordre sur une base vide" \
	|| fail "registre « $inscrits » (adoption:total) pour $attendus fichiers"
grep -q "registre absent ou vide — adoption" <(docker logs "$(conteneur migrations-runner)" 2>&1) \
	&& ok "le journal du runner nomme l'adoption sur base vide" \
	|| fail "le journal du runner ne nomme pas l'adoption"

hors_sante=$("${COMPOSE[@]}" ps --format '{{.Service}} {{.Health}}' | awk '$2 != "healthy" {print $1}' | tr '\n' ' ')
[ -z "$hors_sante" ] && ok "tous les services de la pile sont healthy" || fail "services hors d'état healthy : $hors_sante"

# --- 3. La base et ses seuls dérivés ------------------------------------------------------------------

echo
echo "3. Ce qui est recréé, et ce qui ne l'est pas"

for c in "${CONSERVES[@]}"; do
	[ "$(id_conteneur "$c")" = "${id_avant[$c]}" ] && ok "$c conservé : même conteneur" || fail "$c a été recréé"
done
for c in "${RECREES[@]}"; do
	[ "$(id_conteneur "$c")" != "${id_avant[$c]}" ] && ok "$c recréé" || fail "$c n'a pas été recréé"
done
for v in minio-data clamav-data mcp-etat webapp-node-modules; do
	[ "$(cree_le "$v")" = "${vol_avant[$v]}" ] && ok "volume $v conservé" || fail "volume $v détruit"
done
for v in "${RECONSTRUCTION_VOLUMES[@]}"; do
	[ "$(cree_le "$v")" != "${vol_avant[$v]}" ] && [ "$(cree_le "$v")" != absent ] \
		&& ok "volume dérivé $v détruit puis recréé" || fail "volume dérivé $v non recréé"
done

# --- 3 ter. L'image de webapp reconstruite avant la remontée (INC-298, décision 1067) --------------------------------

echo
echo "3 ter. L'image de webapp reconstruite avant la remontée : rien n'est recréé, les adresses ne glissent pas (INC-298, §3.25 étapes 8 et 9)"

grep -qE "Container $WEBAPP +Recreate" "$RECONSTRUCTION_JOURNAL" \
	&& fail "la remontée a RECRÉÉ webapp (« Container $WEBAPP Recreate » au journal) : il démarre tôt et décale les adresses" \
	|| ok "le journal de la remontée ne recrée pas webapp"
[ "$(adresse_service rest)" = "$ADRESSE_REST_AVANT" ] \
	&& ok "rest garde son adresse ($ADRESSE_REST_AVANT) : aucune adresse n'a glissé" \
	|| fail "rest a changé d'adresse : $ADRESSE_REST_AVANT puis $(adresse_service rest) — studio est à $(adresse_service studio)"
pages=$(pages_hors_json 200)
[ "$pages" = 0 ] \
	&& ok "200 requêtes à connexion neuve sur /rest/v1/ après la remontée : aucune page de Studio, du JSON partout" \
	|| fail "$pages réponses sur 200 ne sont pas du JSON après la remontée : la page de Studio est servie à la place de /rest/v1/"
rendre_image_webapp
[ "$(docker image inspect -f '{{.Id}}' "$IMAGE_WEBAPP")" = "$IMAGE_WEBAPP_ID" ] \
	&& ok "l'étiquette de l'image de webapp est rendue à son identifiant d'origine" \
	|| fail "l'étiquette de l'image de webapp n'est pas rendue"
IMAGE_WEBAPP_ID=''; IMAGE_ESSAI_ID=''

# --- 4. Seed convergent et composition intacte --------------------------------------------------------

echo
echo "4. Seed convergent, deux fichiers Compose"

if scripts/verify-seed.sh >"$TRAVAIL/seed.log" 2>&1; then
	ok "scripts/verify-seed.sh : $(grep -o '[0-9]* contrôles, aucune anomalie' "$TRAVAIL/seed.log" | tail -n 1)"
else
	fail "scripts/verify-seed.sh rougit sur la base reconstruite"
	grep -E 'ECHEC' "$TRAVAIL/seed.log" | sed 's/^/        /' | head -10
fi

nus=''
# Les conteneurs de CETTE pile seulement : un poste peut porter d'autres projets — une autre pile du CRM depuis la
# T4 de `CRM-115`, ou un projet étranger —, que ce contrôle n'a pas à juger.
for c in $(docker ps --filter "label=com.docker.compose.project=$projet" --format '{{.Names}}'); do
	n=$(docker inspect "$c" --format '{{index .Config.Labels "com.docker.compose.project.config_files"}}' | tr ',' '\n' | grep -c .)
	[ "$n" = 2 ] || nus="$nus $c"
done
[ -z "$nus" ] && ok "chaque conteneur cite les deux fichiers Compose" || fail "conteneurs recréés nus :$nus"

echo
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%d contrôles, aucune anomalie.\033[0m\n' "$checks"
else
	printf '\033[31m%d contrôles, %d en échec.\033[0m\n' "$checks" "$failures"
	exit 1
fi
