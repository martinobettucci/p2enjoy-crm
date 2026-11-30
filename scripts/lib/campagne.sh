#!/usr/bin/env bash
# @spec INC-177 (docs/BACKLOG.md « Correctif arbitré le 2026-11-25 — INC-177 ») — le verrou de campagne
# @spec docs/SPEC-test-harness.md §3.9 ; docs/INCONSISTENCY_REPORT.md INC-177 ; docs/JOURNAL.md décision 990
# @spec docs/DAT.md §13 (commandes de développement)
# @spec INC-278 (docs/BACKLOG.md « Correctif — INC-278 ») — `seed-du-jour`, `seed-jour-enregistrer` et `ouvrir --seed-du-jour` : « aujourd'hui » est toujours aujourd'hui ;
#       docs/SPEC-test-harness.md §3.23 et §3.23 bis ; docs/INCONSISTENCY_REPORT.md INC-278 ; docs/JOURNAL.md décision 1052
#
# Le verrou de campagne : `test:sql`, `e2e:*`, le seed, la reconstruction de la base et un build servi par l'aperçu partagent
# UNE pile. Lancés de front, ils rendent des verdicts qui ne disent rien du produit (INC-177, décision 476). Ce fichier est
# à la fois une bibliothèque (`source scripts/lib/campagne.sh` puis `campagne_garde <nom> || exit $?`) et une commande :
#
#   scripts/lib/campagne.sh ouvrir [--nom <nom>] [--duree-max <s>] [--seed-du-jour] -- <commande…>   ouvre le verrou, (rejoue le seed si son jour est périmé), exécute, rend le code, libère
#                                                                  (`--duree-max` : en SECONDES — un seed coupé par le veilleur laisse la base à demi seedée, INC-278)
#   scripts/lib/campagne.sh seed-du-jour                           rejoue le seed ENTIER si le jour de son dernier passage n'est pas aujourd'hui
#   scripts/lib/campagne.sh statut                                 nomme le détenteur (code 1 s'il est vivant)
#   scripts/lib/campagne.sh liberer [--forcer]                     retire un verrou MORT (--forcer : même vivant)
#   scripts/lib/campagne.sh garde <nom> [--pid <pid>] [--commande <texte>]   la garde, pour un appelant qui n'est pas en bash
#   scripts/lib/campagne.sh garde-build                            la garde de `npm run build` (prebuild)
#   scripts/lib/campagne.sh chemin                                 le répertoire du verrou
#
# Le verrou vit HORS de l'arbre de travail : `${XDG_RUNTIME_DIR:-/tmp}/p2enjoy-crm-campagne/<empreinte du dépôt>/` ; jamais
# committé, jamais touché par `git clean`. Il porte un PID, l'instant de début du processus (un PID réutilisé n'est pas le
# détenteur), la commande, un nom et un jeton. Le jeton (`CAMPAGNE_JETON`) est hérité par tous les enfants de l'ouvreur : ils
# traversent le verrou. Une commande gardée SANS jeton refuse (code 75) tant qu'un verrou vivant existe ; un verrou mort est
# repris. Sorties de secours : `CAMPAGNE_ATTENDRE=<secondes>` attend ; `CAMPAGNE_FORCER=1` passe outre et l'écrit.
# DURÉE MAXIMALE (INC-367) : `ouvrir` arrête la commande et tous ses descendants au bout de `CAMPAGNE_DUREE_MAX` secondes (21 600, six
# heures, par défaut ; `--duree-max <s>` à l'ouverture), le dit (« durée maximale dépassée »), libère le verrou et rend 124 : un harnais
# qui pend ne gèle plus les autres sessions (mesuré : 13 h 24 dans une construction d'image). La borne se relève, ne s'ôte pas : seul un
# entier positif est accepté (sinon code 64).
# `CAMPAGNE_REPERTOIRE` déplace le verrou (le harnais `scripts/verify-campagne.sh` l'isole ainsi des vraies campagnes).

CAMPAGNE_RACINE=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

campagne_repertoire() {
	if [ -n "${CAMPAGNE_REPERTOIRE:-}" ]; then
		printf '%s\n' "$CAMPAGNE_REPERTOIRE"
		return
	fi
	local empreinte
	empreinte=$(printf '%s' "$CAMPAGNE_RACINE" | sha1sum | cut -c1-12)
	printf '%s\n' "${XDG_RUNTIME_DIR:-/tmp}/p2enjoy-crm-campagne/$empreinte"
}

_campagne_dossier() { printf '%s/verrou.d\n' "$(campagne_repertoire)"; }

# @spec INC-379 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.20 (i) — le TÉMOIN d'une reconstruction inachevée. `reconstruire_base_dev` l'écrit en prenant son verrou et ne le retire qu'à son constat
# final réussi : tué en route (SIGTERM puis SIGKILL), elle laisse une pile à demi arrêtée sans aucune trace ; depuis INC-375 rien ne relève un service arrêté. Tant que le témoin existe, la garde REFUSE (code 76)
# toute commande gardée autre qu'une reconstruction, et dit la commande qui répare ; `statut`, `./runDev.sh` le disent aussi. `CAMPAGNE_FORCER=1` le contourne, comme le verrou.
campagne_temoin() { printf '%s/reconstruction.inachevee\n' "$(campagne_repertoire)"; }
campagne_temoin_poser() { # <commande qui reconstruit>
	local fichier
	fichier=$(campagne_temoin)
	mkdir -p "$(dirname "$fichier")"
	printf 'depuis=%s\npid=%s\ncommande=%s\n' "$(date +%H:%M:%S)" "$$" "${1:-reconstruire_base_dev}" >"$fichier"
}
campagne_temoin_retirer() { rm -f -- "$(campagne_temoin)"; }
# 0 si aucune reconstruction n'est inachevée ; 76 et le message sinon. `<nom>` : ce qui demande à passer.
campagne_temoin_verifier() {
	local fichier depuis commande
	fichier=$(campagne_temoin)
	[ -e "$fichier" ] || return 0
	# La RÉPARATION se déroule sous le témoin : `reconstruire_base_dev` et `./resetMe.sh` exportent cette variable, et le seed qu'ils lancent (garde « seed ») doit passer — sans quoi la réparation s'interdirait elle-même.
	[ "${P2ENJOY_REPARATION_EN_COURS:-}" = 1 ] && return 0
	depuis=$(sed -n 's/^depuis=//p' "$fichier" 2>/dev/null | head -1)
	commande=$(sed -n 's/^commande=//p' "$fichier" 2>/dev/null | head -1)
	printf '\033[31mcampagne : RECONSTRUCTION INACHEVÉE depuis %s (%s) — « %s » refusé (code 76).\033[0m\n' "${depuis:-?}" "${commande:-?}" "${1:-?}" >&2
	printf '  La base de développement n'"'"'est pas dans un état connu : des services peuvent être arrêtés, la base vide ou non seedée.\n' >&2
	printf '  Pour réparer : `./resetMe.sh --yes` (détruit les données de développement, les reconstruit et les seede),\n' >&2
	printf '  ou, sous verrou de campagne : `source scripts/lib/reconstruction.sh; reconstruire_base_dev` (retire ce témoin à son constat final).\n' >&2
	return 76
}

# L'instant de début d'un processus (champ 22 de /proc/<pid>/stat) : ce qui distingue le détenteur d'un PID réutilisé.
_campagne_debut_processus() {
	[ -r "/proc/$1/stat" ] || return 1
	sed 's/^.*) //' "/proc/$1/stat" | awk '{print $20}'
}

_campagne_lire() { # <clé>
	local fichier
	fichier="$(_campagne_dossier)/infos"
	[ -r "$fichier" ] || return 1
	grep -m1 "^$1=" "$fichier" | cut -d= -f2-
}

# 0 si un verrou existe ET que son détenteur est vivant ; 1 sinon (libre, mort, ou en cours de pose depuis plus de 3 s).
_campagne_vivant() {
	local dossier pid debut courant
	dossier=$(_campagne_dossier)
	[ -d "$dossier" ] || return 1
	if [ ! -r "$dossier/infos" ]; then
		# Posé mais pas encore décrit : vivant pendant 3 s, mort ensuite.
		local age
		age=$(( $(date +%s) - $(stat -c %Y "$dossier" 2>/dev/null || echo 0) ))
		[ "$age" -le 3 ]
		return
	fi
	pid=$(_campagne_lire PID) || return 1
	debut=$(_campagne_lire DEBUT_PROC) || return 1
	courant=$(_campagne_debut_processus "$pid") || return 1
	[ "$courant" = "$debut" ]
}

_campagne_decrire() { # une ligne lisible du détenteur
	local nom pid debut commande depuis
	nom=$(_campagne_lire NOM); pid=$(_campagne_lire PID); debut=$(_campagne_lire DEBUT); commande=$(_campagne_lire COMMANDE)
	depuis=$(( $(date +%s) - debut ))
	printf 'Détenteur : %s (pid %s), depuis %s (il y a %s min %s s)\n  Commande  : %s\n' \
		"$nom" "$pid" "$(date -d "@$debut" +%H:%M:%S)" "$((depuis / 60))" "$((depuis % 60))" "$commande"
}

_campagne_poser() { # <nom> <pid> <commande> — 0 si le verrou est posé
	local nom=$1 pid=$2 commande=$3 dossier jeton reprise=0
	dossier=$(_campagne_dossier)
	mkdir -p "$(campagne_repertoire)"
	if ! mkdir "$dossier" 2>/dev/null; then
		if _campagne_vivant; then return 1; fi
		reprise=1
		rm -rf "$dossier"
		mkdir "$dossier" 2>/dev/null || return 1
	fi
	jeton="$(date +%s%N)-$RANDOM-$pid"
	{
		printf 'JETON=%s\nPID=%s\nDEBUT_PROC=%s\nDEBUT=%s\nNOM=%s\nCOMMANDE=%s\n' \
			"$jeton" "$pid" "$(_campagne_debut_processus "$pid")" "$(date +%s)" "$nom" "$(printf '%s' "$commande" | tr '\n' ' ')"
	} >"$dossier/infos.tmp" && mv "$dossier/infos.tmp" "$dossier/infos"
	[ "$reprise" = 1 ] && printf 'campagne : un verrou mort a été repris.\n' >&2
	export CAMPAGNE_JETON="$jeton"
	CAMPAGNE_OUVERT_ICI=1
	return 0
}

_campagne_traverse() { # 0 si l'appelant présente le jeton du verrou vivant
	[ -n "${CAMPAGNE_JETON:-}" ] && _campagne_vivant && [ "$(_campagne_lire JETON)" = "$CAMPAGNE_JETON" ]
}

_campagne_liberer_jeton() { # <jeton> — retire le verrou s'il est celui du jeton
	[ -n "${1:-}" ] || return 0
	if [ "$(_campagne_lire JETON 2>/dev/null)" = "$1" ]; then
		rm -rf "$(_campagne_dossier)"
	fi
	return 0
}

_campagne_refuser() { # <nom de la commande refusée>
	{
		printf '\033[31mCAMPAGNE EN COURS — « %s » est refusée.\033[0m\n' "$1"
		printf '  %s\n' "$(_campagne_decrire)"
		printf '  Une commande qui mesure l'"'"'état partagé (base, webapp/dist, port 4173) ne se lance pas de front avec une\n'
		printf '  campagne : son verdict ne dirait rien du produit (INC-177, docs/SPEC-test-harness.md §3.9).\n'
		printf '  Attendre         : CAMPAGNE_ATTENDRE=600 <commande>\n'
		printf '  Ouvrir la sienne : scripts/lib/campagne.sh ouvrir -- <commande>\n'
		printf '  Passer outre     : CAMPAGNE_FORCER=1 <commande>  (invalide la mesure de l'"'"'autre)\n'
	} >&2
}

# La garde. Rend 0 (passe, ou a pris le verrou pour la durée de l'appelant) ou 75 (refusée).
campagne_garde() { # <nom> [pid]
	local nom=${CAMPAGNE_NOM:-$1} pid=${2:-$$} commande limite
	CAMPAGNE_OUVERT_ICI=0
	if [ "${CAMPAGNE_FORCER:-}" = 1 ]; then
		printf '\033[31mcampagne : CAMPAGNE_FORCER=1 — la garde « %s » est contournée ; une campagne en cours est peut-être invalidée.\033[0m\n' "$1" >&2
		return 0
	fi
	# INC-379 : avant le jeton lui-même — une session qui détient le verrou ne doit pas non plus travailler sur une base inachevée ; seule la reconstruction, qui la répare, passe.
	# `ouvrir` (CAMPAGNE_SANS_TEMOIN) n'est pas refusé : ouvrir un verrou, c'est ce qui permet de LANCER la réparation ; ce sont les commandes gardées qu'elle contient qui le sont.
	if [ "$1" != reconstruction ] && [ "${CAMPAGNE_SANS_TEMOIN:-}" != 1 ]; then
		campagne_temoin_verifier "$1" || return $?
	fi
	_campagne_traverse && return 0
	commande=${CAMPAGNE_COMMANDE:-$(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null)}
	limite=$(( $(date +%s) + ${CAMPAGNE_ATTENDRE:-0} ))
	while :; do
		if _campagne_poser "$nom" "$pid" "${commande:-$1}"; then
			# Appelée depuis un script (et non en commande) : le verrou est rendu à la sortie du script, à la suite de son
			# éventuel trap de sortie (relu par `trap -p` et réinstallé, jamais écrasé).
			if [ "$pid" = "$$" ] && [ "${BASH_SOURCE[0]}" != "$0" ]; then
				local ancien=() declaration
				declaration=$(trap -p EXIT)
				[ -n "$declaration" ] && eval "ancien=($declaration)"
				# shellcheck disable=SC2064
				trap "${ancien[2]:+${ancien[2]}; }_campagne_liberer_jeton '$CAMPAGNE_JETON'" EXIT
			fi
			return 0
		fi
		[ "$(date +%s)" -ge "$limite" ] && break
		sleep 2
	done
	_campagne_refuser "$1"
	return 75
}

_campagne_apercu_ecoute() { (exec 3<>"/dev/tcp/127.0.0.1/${CAMPAGNE_PORT_APERCU:-4173}") 2>/dev/null; }

campagne_garde_build() {
	_campagne_apercu_ecoute || return 0
	if [ "${CAMPAGNE_FORCER:-}" = 1 ]; then
		printf '\033[31mcampagne : CAMPAGNE_FORCER=1 — un build écrase peut-être le webapp/dist servi.\033[0m\n' >&2
		return 0
	fi
	_campagne_traverse && return 0
	if _campagne_vivant; then
		_campagne_refuser "npm run build"
		printf '  (le build écraserait webapp/dist, que la campagne sert sur le port %s : INC-177, seconde forme du piège)\n' "${CAMPAGNE_PORT_APERCU:-4173}" >&2
		return 75
	fi
	printf 'campagne : un aperçu écoute sur le port %s sans verrou de campagne ; le build est lancé, mais il écrase son webapp/dist.\n' "${CAMPAGNE_PORT_APERCU:-4173}" >&2
	return 0
}

# Tue un processus et tous ses descendants (le plus profond d'abord, pour qu'aucun fils ne soit adopté par init avant d'être tué).
_campagne_tuer_arbre() { # <pid> [signal]
	local pid=$1 signal=${2:-TERM} fils
	for fils in $(pgrep -P "$pid" 2>/dev/null); do _campagne_tuer_arbre "$fils" "$signal"; done
	kill -"$signal" "$pid" 2>/dev/null
	return 0
}

# @spec INC-386 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs »), docs/SPEC-test-harness.md §3.27 ; docs/JOURNAL.md décision 1081 — UN SIGNAL REÇU PAR `ouvrir` ARRÊTE TOUT L'ARBRE.
# Le `trap` ne transmettait TERM qu'au fils DIRECT : `kill -TERM` sur `campagne.sh ouvrir` tuait le `bash -c` de la commande, `ouvrir` rendait le verrou, et ses descendants (`verify-droits-fins.sh`, son
# `e2e:ui`) couraient encore — trois minutes, puis un SIGKILL de la session de livraison (2026-11-30) : une commande sans verrou mesure la pile des autres. TERM va donc à tout l'arbre, le plus profond d'abord,
# puis `ouvrir` ATTEND (15 s au plus) que chacun soit mort, tue d'un KILL ce qui résiste, et ne rend le verrou qu'ensuite.
_campagne_descendants() { # <pid> — tous ses descendants, un par ligne
	local fils
	for fils in $(pgrep -P "$1" 2>/dev/null); do
		printf '%s\n' "$fils"
		_campagne_descendants "$fils"
	done
}
_campagne_arreter_et_attendre() { # <pid>
	local pid=$1 arbre vivants processus i
	arbre="$pid $(_campagne_descendants "$pid" | tr '\n' ' ')"
	_campagne_tuer_arbre "$pid" TERM
	for i in $(seq 1 150); do
		vivants=''
		for processus in $arbre; do kill -0 "$processus" 2>/dev/null && vivants="$vivants $processus"; done
		[ -z "$vivants" ] && return 0
		sleep 0.1
	done
	# shellcheck disable=SC2086
	kill -KILL $vivants 2>/dev/null
	return 0
}

campagne_ouvrir() { # [--nom N] [--duree-max S] [--seed-du-jour] -- commande…
	local nom=${CAMPAGNE_NOM:-} duree=${CAMPAGNE_DUREE_MAX:-21600} enfant code veilleur depassement sommeils seed_du_jour=0
	while [ $# -gt 0 ]; do
		case "$1" in
			--nom) nom=$2; shift 2 ;;
			--seed-du-jour) seed_du_jour=1; shift ;;
			--duree-max) duree=${2-}; shift $(( $# > 1 ? 2 : 1 )) ;;
			--) shift; break ;;
			*) break ;;
		esac
	done
	case "$duree" in
		'' | *[!0-9]* | 0) printf 'campagne : la durée maximale doit être un entier positif de secondes, reçu « %s ».\n' "$duree" >&2; return 64 ;;
	esac
	[ $# -gt 0 ] || { printf 'usage : campagne.sh ouvrir [--nom <nom>] [--duree-max <s>] -- <commande…>\n' >&2; return 64; }
	if _campagne_traverse && [ "${CAMPAGNE_FORCER:-}" != 1 ]; then
		[ "$seed_du_jour" = 1 ] && { campagne_seed_du_jour || return $?; }
		"$@"
		return $?
	fi
	if [ "${CAMPAGNE_FORCER:-}" = 1 ]; then
		CAMPAGNE_SANS_TEMOIN=1 campagne_garde ouvrir $$ || return $?
		[ "$seed_du_jour" = 1 ] && { campagne_seed_du_jour || return $?; }
		"$@"
		return $?
	fi
	CAMPAGNE_SANS_TEMOIN=1 CAMPAGNE_COMMANDE="$*" campagne_garde "${nom:-ouvrir}" $$ || return $?
	local jeton=$CAMPAGNE_JETON
	# INC-278 : le seed du jour, sous le verrou et avant la commande ; son échec rend le verrou et la main.
	if [ "$seed_du_jour" = 1 ]; then
		campagne_seed_du_jour || { code=$?; _campagne_liberer_jeton "$jeton"; return "$code"; }
	fi
	depassement=$(mktemp)
	rm -f "$depassement"
	"$@" <&0 &
	enfant=$!
	# Le veilleur : à l'échéance, il pose un témoin, arrête l'arbre de la commande (TERM, puis KILL 15 s plus tard).
	# `kill -0` : une commande déjà finie n'est jamais « arrêtée » (le sommeil tué à la fin de la commande rendait la main au veilleur).
	( sleep "$duree" || exit 0; kill -0 "$enfant" 2>/dev/null || exit 0; : >"$depassement"; _campagne_tuer_arbre "$enfant" TERM; sleep 15; _campagne_tuer_arbre "$enfant" KILL ) &
	veilleur=$!
	trap '_campagne_arreter_et_attendre "$enfant"' TERM INT
	code=0
	while kill -0 "$enfant" 2>/dev/null; do
		wait "$enfant"
		code=$?
	done
	trap - TERM INT
	# Le veilleur d'abord, son sommeil ensuite : tuer le sommeil seul le ferait passer à l'étape suivante, et il déclarerait un dépassement.
	sommeils=$(pgrep -P "$veilleur" 2>/dev/null)
	kill "$veilleur" 2>/dev/null
	[ -z "$sommeils" ] || kill $sommeils 2>/dev/null
	wait "$veilleur" 2>/dev/null
	if [ -e "$depassement" ]; then
		rm -f "$depassement"
		printf 'CAMPAGNE : durée maximale dépassée (%s s) — « %s » arrêtée par « %s », verrou libéré.\n' "$duree" "$nom" "$*" >&2
		code=124
	fi
	_campagne_liberer_jeton "$jeton"
	return "$code"
}

# @spec INC-278 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.23, docs/JOURNAL.md décision 1050 (point 3) — « aujourd'hui » est toujours aujourd'hui : le seed recale ses échéances sur le jour local de SON passage ; une
# campagne qui mesure des échéances le fait sur un seed du jour. Le jour du dernier seed est un fichier-témoin du répertoire de campagne (`seed.jour`), écrit par la reconstruction, `./resetMe.sh` et `seed-du-jour`.
# C'est le seed ENTIER qui se rejoue : la translation des échéances part d'une ancre, rejouée seule sur une base déjà translatée elle ferait glisser les dates deux fois.
campagne_seed_jour_fichier() { printf '%s/seed.jour\n' "$(campagne_repertoire)"; }
_campagne_jour_local() { # le jour AAAA-MM-JJ dans le fuseau du seed (`scripts/lib/fuseau.sh`)
	declare -F fuseau_local >/dev/null || source "$CAMPAGNE_RACINE/scripts/lib/fuseau.sh"
	TZ="$(fuseau_local)" date +%F
}
campagne_seed_jour_enregistrer() {
	mkdir -p "$(campagne_repertoire)"
	_campagne_jour_local >"$(campagne_seed_jour_fichier)"
}
campagne_seed_du_jour() {
	local jour vu commande=${CAMPAGNE_SEED_COMMANDE:-./supabase/seed/apply-seed.sh}
	jour=$(_campagne_jour_local)
	vu=$(cat "$(campagne_seed_jour_fichier)" 2>/dev/null || true)
	if [ "$vu" = "$jour" ]; then
		printf 'campagne : le seed du jour est déjà appliqué (%s).\n' "$jour"
		return 0
	fi
	printf 'campagne : dernier seed appliqué le %s, nous sommes le %s — le seed est rejoué avant de mesurer (INC-278).\n' "${vu:-jamais}" "$jour" >&2
	(cd "$CAMPAGNE_RACINE" && "$commande") || return $?
	campagne_seed_jour_enregistrer
}

campagne_statut() {
	local dossier
	# INC-379 : une reconstruction inachevée se DIT d'abord, sans changer le code rendu (0 libre, 1 occupé).
	[ -e "$(campagne_temoin)" ] && printf 'RECONSTRUCTION INACHEVÉE depuis %s (%s) : relancer `./resetMe.sh --yes`, ou `reconstruire_base_dev` sous verrou\n' \
		"$(sed -n 's/^depuis=//p' "$(campagne_temoin)" | head -1)" "$(sed -n 's/^commande=//p' "$(campagne_temoin)" | head -1)"
	dossier=$(_campagne_dossier)
	if [ ! -d "$dossier" ]; then
		printf 'libre\n'
		return 0
	fi
	if _campagne_vivant; then
		printf 'EN COURS — %s\n' "$(_campagne_decrire)"
		return 1
	fi
	printf 'libre : un verrou mort (%s, pid %s) attend d'"'"'être repris\n' "$(_campagne_lire NOM 2>/dev/null)" "$(_campagne_lire PID 2>/dev/null)"
	return 0
}

campagne_liberer() {
	local dossier
	dossier=$(_campagne_dossier)
	[ -d "$dossier" ] || return 0
	if _campagne_vivant && [ "${1:-}" != --forcer ]; then
		printf 'campagne : le verrou est tenu par un processus vivant ; --forcer pour le retirer quand même.\n' >&2
		return 1
	fi
	rm -rf "$dossier"
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
	set -uo pipefail
	commande=${1:-aide}
	[ $# -gt 0 ] && shift
	case "$commande" in
		ouvrir) campagne_ouvrir "$@"; exit $? ;;
		statut) campagne_statut; exit $? ;;
		liberer) campagne_liberer "$@"; exit $? ;;
		chemin) campagne_repertoire; exit 0 ;;
		garde-build) campagne_garde_build; exit $? ;;
		temoin) campagne_temoin_verifier "${1:-?}"; exit $? ;;
		temoin-retirer) campagne_temoin_retirer; exit 0 ;;
		seed-du-jour) campagne_seed_du_jour; exit $? ;;
		seed-jour-enregistrer) campagne_seed_jour_enregistrer; exit 0 ;;
		liberer-jeton) _campagne_liberer_jeton "${1:-}"; exit 0 ;;
		garde)
			nom=${1:-garde}; [ $# -gt 0 ] && shift
			pid=$$
			while [ $# -gt 0 ]; do
				case "$1" in
					--pid) pid=$2; shift 2 ;;
					--commande) CAMPAGNE_COMMANDE=$2; export CAMPAGNE_COMMANDE; shift 2 ;;
					*) shift ;;
				esac
			done
			campagne_garde "$nom" "$pid"
			code=$?
			[ "$code" = 0 ] && printf 'CAMPAGNE_JETON=%s\nCAMPAGNE_OUVERT=%s\n' "${CAMPAGNE_JETON:-}" "${CAMPAGNE_OUVERT_ICI:-0}"
			exit "$code"
			;;
		*)
			sed -n '/^# Le verrou de campagne/,/^CAMPAGNE_RACINE/p' "${BASH_SOURCE[0]}" | sed '$d;s/^# \{0,1\}//'
			exit 0
			;;
	esac
fi
