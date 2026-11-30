# shellcheck shell=bash
# @spec CRM-111 (docs/BACKLOG.md) — tranche T1 bis : restaurer par reconstruction (INC-289)
# @spec CRM-115 (docs/BACKLOG.md) — tranche T4 : la reconstruction vérifie l'emplacement de ce checkout au registre des
#       sessions avant de rien arrêter, et garde son verrou et son journal dans le `P2ENJOY_TMP` de l'emplacement
#       (docs/SPEC-pile-par-session.md §3, §4.3)
# @spec docs/SPEC-test-harness.md §3.5 (reconstruire à neuf), §3.6 (le mode opératoire) ;
#       docs/DAT.md §3.2 (invariant révisé), §3.2 bis ; docs/JOURNAL.md décisions 675 et 682
#
# Un harnais qui DÉGRADE la structure de la base de développement la restaure en la RECONSTRUISANT : base
# vidée, répertoire appliqué dans l'ordre par le vrai runner, seed rejoué. Rejouer le répertoire sur une base
# peuplée ne restaure plus : un retrait de colonne ou un changement de signature rend les fichiers antérieurs
# non rejouables (INC-289, mesuré : `0089` échoue déjà depuis `0099`).
#
# Sont reconstruits la base et ses seuls DÉRIVÉS — mesuré, décision 682 : gardées, les boîtes de Stalwart et
# l'état de `mail-sync` décrivent les affaires de la base détruite, et le seed échoue. Le reste de la pile
# (MinIO, ClamAV, Keycloak, Kong, webapp, connecteur) n'est ni détruit ni recréé.
#
# @spec INC-298 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.6 (étape 5), §3.25 (étapes 8 et 9) ; docs/JOURNAL.md décisions 1067 et 1074 — la
#       remontée porte `--no-recreate` : elle ne CRÉE que ce qu'elle a retiré. Sans lui, un `webapp` dont l'image avait été reconstruite (`verify-scripts.sh` §7)
#       était recréé, démarrait avant `storage`, `realtime`, `meta` et `studio`, décalait toutes les adresses du réseau, et les workers de Kong qui tenaient l'ancienne
#       adresse de `rest` servaient la page de Studio — le seed échouait en 404 HTML.
#
# @spec INC-298 (b) (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.25 (étape 5, résultat de l'A/B du 2026-11-30) ; docs/JOURNAL.md décision 1101 — après la remontée, Kong est RECHARGÉ :
#       sur une adresse d'amont changée, chacun de ses seize workers garde l'ancienne (seize sur seize en échec sans geste, aucun après `kong reload`, mesuré). Voir `reconstruction_recharger_kong`.
#
# @spec INC-392 (docs/BACKLOG.md « Correctifs — INC-390, INC-391 et INC-392 »), docs/SPEC-test-harness.md §3.28 (c), docs/SPEC-seed.md §56 ; docs/JOURNAL.md décision 1103 — le service `mcp` PUBLIE son socle d'instructions
#       (`connector_instructions.base`) à son démarrage, et la reconstruction le conserve : la base neuve le portait vide (`consignes-connecteur.spec.ts:93`, 20 rouges sur 20). Voir `reconstruction_republier_socle`.
#
# RÉSERVÉ AU DÉVELOPPEMENT : refusé, sans rien arrêter, si le fichier d'environnement ne porte pas le profil
# `dev`. Deux sessions sur la même pile se suivent par un verrou de l'hôte.
#
# Usage : reconstruire_base_dev [--sans-seed]   — code 0 si et seulement si le constat final est tenu.
#         reconstruire_base_dev --migrations DIR — preuve d'idempotence locale de `scripts/verify-migrations.sh` :
#           sur la base neuve, seuls `db` et `storage` remontent, et le VRAI runner applique le répertoire DIR
#           (par `MIGRATIONS_DIR`) au lieu de `supabase/migrations`. Son journal sort sur la sortie standard et
#           son code est rendu. La pile reste à demi remontée et le registre porte DIR : une reconstruction
#           ordinaire doit suivre (docs/SPEC-test-harness.md §3.6).

# Les conteneurs qui tiennent une connexion, un cache de schéma, un journal ou un état de la base détruite.
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
# shellcheck source=scripts/lib/conteneur.sh
source "$(dirname "${BASH_SOURCE[0]}")/conteneur.sh"
# shellcheck source=scripts/lib/emplacement.sh
source "$(dirname "${BASH_SOURCE[0]}")/emplacement.sh"
# @spec INC-177 (docs/BACKLOG.md), docs/SPEC-test-harness.md §3.9 : la reconstruction détruit la base que mesure une campagne.
# shellcheck source=scripts/lib/campagne.sh
source "$(dirname "${BASH_SOURCE[0]}")/campagne.sh"

RECONSTRUCTION_SERVICES=(db migrations-runner storage realtime rest meta studio mail-sync stalwart stalwart-init roundcube)
# Les volumes nommés qui ne sont qu'un dérivé de la base (docs/SPEC-test-harness.md §3.6).
RECONSTRUCTION_VOLUMES=(mail-sync-state stalwart-data roundcube-data)
# Le verrou et le journal vivent dans le répertoire de travail de l'EMPLACEMENT : deux piles de deux checkouts se
# reconstruisent sans s'attendre, deux reconstructions d'une même pile s'excluent (CRM-115 T4).
_RECONSTRUCTION_TMP=$(emplacement_tmp "${ENV_FILE:-${P2ENJOY_ENV_FILE:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/.env}}")
RECONSTRUCTION_VERROU=${RECONSTRUCTION_VERROU:-$_RECONSTRUCTION_TMP/reconstruction.lock}
# Attente maximale du verrou, en secondes : une reconstruction dure une minute, une série de harnais davantage.
RECONSTRUCTION_ATTENTE=${RECONSTRUCTION_ATTENTE:-1800}
# INC-298 : la sortie de la remontée et du seed est GARDÉE, et sa fin citée dans le motif d'un échec — un échec
# intermittent dont l'étape fautive est jetée ne se diagnostique pas. Réécrit à chaque reconstruction.
RECONSTRUCTION_JOURNAL=${RECONSTRUCTION_JOURNAL:-$_RECONSTRUCTION_TMP/reconstruction.log}

# @spec INC-366 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.6 bis — une reconstruction dont le seed échoue laissait une base
# migrée mais VIDE, sans le dire ni retenter : mesuré le 2026-11-25, le seed a rencontré, juste après la remontée de la pile « saine »,
# une page HTML 404 (le catch-all de Kong, Supabase Studio) là où il attendait la route REST — Kong ne servait pas encore `/rest/v1/`.

# Attend qu'une route REST réponde EN JSON sous un statut 2xx — pas seulement que la pile se dise saine. `<url> <clé de service> <délai en s>`.
reconstruction_attendre_api() {
	local url=$1 cle=$2 delai=${3:-60} limite entete
	limite=$(( $(date +%s) + delai ))
	while :; do
		entete=$(curl -s -o /dev/null -D - --max-time 5 -H "apikey: $cle" -H "Authorization: Bearer $cle" \
			"$url/rest/v1/workspaces?select=id&limit=1" 2>/dev/null || true)
		if printf '%s' "$entete" | head -n 1 | grep -qE ' 2[0-9][0-9]' && printf '%s' "$entete" | grep -qi '^content-type: *application/json'; then
			return 0
		fi
		[ "$(date +%s)" -lt "$limite" ] || return 1
		sleep 2
	done
}

# @spec INC-298 (b) (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.25 (étape 5 : l'A/B du 2026-11-30, neuf tours sur une permutation forcée de l'adresse de `storage`) ; docs/JOURNAL.md décision 1101
# — Kong garde, PAR WORKER, l'adresse qu'un amont avait quand le worker l'a résolue : l'amont recréé ou déplacé reçoit seize refus de connexion (un par worker, masqués au client par la reprise de Kong) jusqu'à ce que
# chaque worker l'ait essayé ; un `kong reload` purge cet état d'un coup (mesuré : 16 workers sur 16 en échec sans geste, 0 après le rechargement, comme Kong recréé). La reconstruction recrée la base et ses dérivés,
# jamais Kong : elle le recharge, après sa remontée et AVANT la sonde d'INC-366 (`reconstruction_attendre_api`). Développement seulement : en production, recharger ou recréer Kong est un arbitrage du responsable (CLAUDE.md §9).
reconstruction_recharger_kong() {
	docker exec "$(conteneur kong)" kong reload
}

# @spec INC-392 (docs/BACKLOG.md), docs/SPEC-test-harness.md §3.28 (c), docs/SPEC-seed.md §56 ; docs/JOURNAL.md décision 1103 — le socle des consignes du connecteur n'est PAS posé par le seed : le service `mcp` le publie À SON DÉMARRAGE
# (le chemin réel, CLAUDE.md §8 : aucune trace fabriquée). La reconstruction recrée la base et garde `mcp` ; la ligne neuve porte `base` vide, et tout écran ou scénario qui lit le socle voit « rien ». `mcp` est donc REDÉMARRÉ après le seed
# (`docker restart` : le même conteneur, le même volume d'état) et l'on ATTEND que `connector_instructions.base` soit non vide — jusqu'à 120 s, puis qu'il soit `healthy` (120 s). Sans conteneur `mcp` dans la pile, il n'y a rien à republier.
reconstruction_republier_socle() {
	local mcp db i
	mcp=$(conteneur mcp); db=$(conteneur db)
	docker inspect "$mcp" >/dev/null 2>&1 || { echo "reconstruction_republier_socle : aucun conteneur mcp dans cette pile : rien à republier."; return 0; }
	docker restart "$mcp" >/dev/null || { echo "reconstruction_republier_socle : « docker restart $mcp » échoue." >&2; return 1; }
	for i in $(seq 60); do
		[ "$(docker exec -i "$db" psql -U postgres -d postgres -qtA -c 'select coalesce(length(base), 0) > 0 from public.connector_instructions limit 1' 2>/dev/null)" = t ] && break
		sleep 2
	done
	[ "$(docker exec -i "$db" psql -U postgres -d postgres -qtA -c 'select coalesce(length(base), 0) > 0 from public.connector_instructions limit 1' 2>/dev/null)" = t ] \
		|| { echo "reconstruction_republier_socle : le service mcp n'a pas publié son socle (connector_instructions.base vide) en 120 s." >&2; return 1; }
	# Le service publie tôt, mais le constat final de la reconstruction exige l'état `healthy` de TOUTE la pile : on l'attend aussi (120 s).
	for i in $(seq 60); do
		[ "$(docker inspect -f '{{.State.Health.Status}}' "$mcp" 2>/dev/null)" = healthy ] && return 0
		sleep 2
	done
	echo "reconstruction_republier_socle : le service mcp a publié son socle mais n'est pas healthy après 120 s." >&2
	return 1
}

# @spec INC-383 (b) (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.26 (b) ; docs/JOURNAL.md décision 1078 — un seed qui meurt de façon intermittente (une pièce sur cinq, le
# 2026-11-30) ne laissait que sa propre sortie : les journaux de `mail-sync`, de `clamav`, de `storage` et de `kong` qui disent POURQUOI étaient détruits par le reset suivant. À l'échec FINAL
# seulement, la fin (200 lignes) de chacun est versée dans le journal de la reconstruction, sous un titre par service. Lecture seule ; ces journaux ne portent pas de secret (CLAUDE.md §20).
reconstruction_diagnostiquer() { # <journal>
	local journal=$1 service
	for service in mail-sync clamav storage kong; do
		{
			printf '\n=== docker logs --tail 200 %s (INC-383 b, docs/SPEC-test-harness.md §3.26) ===\n' "$service"
			docker logs --tail 200 "$(conteneur "$service")" 2>&1 || printf '(journal illisible : le conteneur manque ou docker ne répond pas)\n'
		} >>"$journal" 2>&1 || true
	done
}

# Joue le seed (`<journal> <pause en s> <commande…>`), le rejoue UNE fois après la pause s'il échoue, et dit à voix haute que la base est vide si
# les deux essais échouent : rien ne doit laisser une base migrée sans seed sans que l'appelant ne le lise.
reconstruction_seeder() {
	local journal=$1 pause=$2
	shift 2
	if "$@" >>"$journal" 2>&1; then return 0; fi
	echo "reconstruire_base_dev : le seed a échoué ; nouvel essai dans ${pause} s (la pile vient de remonter)." >&2
	sleep "$pause"
	if "$@" >>"$journal" 2>&1; then return 0; fi
	reconstruction_diagnostiquer "$journal"
	printf '\033[31mreconstruire_base_dev : BASE NON SEEDÉE — la base est migrée et VIDE ; rejouez supabase/seed/apply-seed.sh. Journaux des services : %s\033[0m\n' "$journal" >&2
	return 1
}

reconstruire_base_dev() {
	local racine fichier profil seed=true repertoire=''
	racine=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
	fichier=${ENV_FILE:-$racine/.env}
	case "${1:-}" in
		'') ;;
		--sans-seed) seed=false ;;
		--migrations)
			repertoire=${2:-}
			[ -d "$repertoire" ] || { echo "reconstruire_base_dev : --migrations exige un répertoire existant." >&2; return 2; }
			repertoire=$(cd "$repertoire" && pwd) ;;
		*) echo "reconstruire_base_dev : option inconnue « $1 »." >&2; return 2 ;;
	esac
	campagne_garde reconstruction || return $?
	profil=$(sed -n 's/^P2ENJOY_ENV_PROFILE=//p' "$fichier" 2>/dev/null | tail -n 1 | tr -d "\"'\r")
	if [ "$profil" != dev ]; then
		echo "reconstruire_base_dev : profil « ${profil:-<vide>} » dans $fichier, « dev » exigé — refus, rien n'est arrêté." >&2
		return 1
	fi
	# La pile mesurée est bien celle de CE checkout, à son emplacement, sur la VM où elle a été lancée (§4.3) : sinon
	# refus, rien n'est arrêté.
	emplacement_verifier "$racine" "$fichier" >/dev/null \
		|| { echo "reconstruire_base_dev : l'emplacement de ce checkout n'est pas vérifié — refus, rien n'est arrêté." >&2; return 1; }
	(
		set -euo pipefail
		exec 9>"$RECONSTRUCTION_VERROU"
		flock -w "$RECONSTRUCTION_ATTENTE" 9 \
			|| { echo "reconstruire_base_dev : verrou $RECONSTRUCTION_VERROU non obtenu en ${RECONSTRUCTION_ATTENTE} s — rien n'est arrêté." >&2; exit 1; }
		# INC-379 : le témoin d'une reconstruction inachevée, posé dès le verrou pris ; retiré au constat final réussi, laissé par le mode `--migrations` (qui laisse la pile à demi remontée).
		campagne_temoin_poser "reconstruire_base_dev ${*:-}"
		export P2ENJOY_REPARATION_EN_COURS=1
		trap 'echo "reconstruire_base_dev : INTERROMPUE — la reconstruction est inachevée (témoin posé : la garde de campagne refuse tout le reste). Réparer : ./resetMe.sh --yes." >&2; exit 143' TERM INT
		cd "$racine"
		# Comme `./runDev.sh` (INC-291) : une construction de Compose 5 refuserait sinon le paquet CA.
		export BUILDX_BAKE_ENTITLEMENTS_FS=0
		compose() { docker compose --env-file "$fichier" -f docker-compose.yml -f docker-compose.dev.yml "$@"; }
		local projet image donnees=supabase/docker/volumes/db/data volume attendus inscrits hors_sante
		projet=$(compose config --format json | jq -r '.name')
		image=$(compose config --format json | jq -r '.services.db.image')
		[ -n "$projet" ] && [ -n "$image" ] && [ "$image" != null ] \
			|| { echo "reconstruire_base_dev : projet ou image du service db introuvable dans l'assemblage." >&2; exit 1; }

		compose rm -sf "${RECONSTRUCTION_SERVICES[@]}" >/dev/null 2>&1
		for volume in "${RECONSTRUCTION_VOLUMES[@]}"; do
			docker volume rm -f "${projet}_${volume}" >/dev/null
		done
		# Le cluster appartient au compte du conteneur : un conteneur jetable de la même image le détruit,
		# comme `./resetMe.sh`.
		docker run --rm -v "$racine/$(dirname "$donnees"):/cible" --entrypoint /bin/sh "$image" \
			-c "rm -rf /cible/$(basename "$donnees")"
		[ ! -e "$donnees" ] || { echo "reconstruire_base_dev : $donnees subsiste après destruction." >&2; exit 1; }

		if [ -n "$repertoire" ]; then
			compose up -d --wait db storage >/dev/null 2>&1 \
				|| { echo "reconstruire_base_dev : db et storage ne remontent pas." >&2; exit 1; }
			compose run --rm --no-deps -v "$repertoire:/migrations-essai:ro" -e MIGRATIONS_DIR=/migrations-essai \
				migrations-runner 2>&1
			exit $?
		fi
		# INC-383 (b) : la citation reste la fin de la sortie de la remontée ou du SEED — jamais celle des journaux de services que l'échec final y verse après (sous leurs titres).
		citer_journal() { sed '/^=== docker logs --tail 200 /,$d' "$RECONSTRUCTION_JOURNAL" | tail -n 15 | sed 's/^/        /' >&2; }
		compose up -d --wait --no-recreate >"$RECONSTRUCTION_JOURNAL" 2>&1 \
			|| { echo "reconstruire_base_dev : la pile ne remonte pas (docker compose up --wait) — $RECONSTRUCTION_JOURNAL :" >&2; citer_journal; exit 1; }
		# INC-298 (b) : Kong est rechargé AVANT la sonde d'INC-366 et le seed — il ne tient plus l'ancienne adresse d'un amont que la remontée vient de recréer.
		reconstruction_recharger_kong >>"$RECONSTRUCTION_JOURNAL" 2>&1 \
			|| { echo "reconstruire_base_dev : « kong reload » échoue — Kong peut tenir l'ancienne adresse d'un amont recréé (INC-298) — $RECONSTRUCTION_JOURNAL :" >&2; citer_journal; exit 1; }
		if [ "$seed" = true ]; then
			# INC-366 : l'API doit servir une route REST en JSON AVANT le seed ; puis un seul nouvel essai s'il échoue quand même.
			reconstruction_attendre_api "http://127.0.0.1:$(sed -n 's/^KONG_HTTP_PORT=//p' "$fichier" | tail -n 1 | tr -d "\"'\r")" \
				"$(sed -n 's/^SERVICE_ROLE_KEY=//p' "$fichier" | tail -n 1 | tr -d "\"'\r")" 90 >>"$RECONSTRUCTION_JOURNAL" 2>&1 \
				|| echo "reconstruire_base_dev : l'API ne sert pas encore /rest/v1/ en JSON après 90 s ; le seed est tenté quand même." >&2
			P2ENJOY_ENV_FILE="$fichier" reconstruction_seeder "$RECONSTRUCTION_JOURNAL" 20 supabase/seed/apply-seed.sh \
				|| { echo "reconstruire_base_dev : le seed échoue sur la base reconstruite — $RECONSTRUCTION_JOURNAL :" >&2; citer_journal; exit 1; }
		fi

		# INC-392 : `mcp` republie son socle d'instructions à son démarrage — la base neuve le porte vide, le service est conservé.
		reconstruction_republier_socle >>"$RECONSTRUCTION_JOURNAL" 2>&1 \
			|| { echo "reconstruire_base_dev : le socle des consignes n'est pas republié par mcp (INC-392) — $RECONSTRUCTION_JOURNAL :" >&2; citer_journal; exit 1; }

		# INC-278 : le jour du seed qui vient de s'appliquer, pour que `campagne.sh seed-du-jour` sache s'il est du jour.
		[ "$seed" = true ] && campagne_seed_jour_enregistrer
		# Constat : une base NEUVE construite dans l'ordre porte une ligne d'adoption par fichier du répertoire.
		attendus=$(find supabase/migrations -maxdepth 1 -name '*.sql' | wc -l | tr -d ' ')
		inscrits=$(docker exec -i "$(conteneur db)" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 \
			-c "select count(*) filter (where mode = 'adoption') || ':' || count(*) from app.applied_migrations")
		[ "$inscrits" = "$attendus:$attendus" ] \
			|| { echo "reconstruire_base_dev : registre « $inscrits » (adoption:total), $attendus fichiers attendus en adoption." >&2; exit 1; }
		hors_sante=$(compose ps --format '{{.Service}} {{.Health}}' | awk '$2 != "healthy" {print $1}' | tr '\n' ' ')
		[ -z "$hors_sante" ] \
			|| { echo "reconstruire_base_dev : services hors d'état healthy : $hors_sante" >&2; exit 1; }
		campagne_temoin_retirer
	)
}
