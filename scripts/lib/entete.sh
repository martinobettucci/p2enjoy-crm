# shellcheck shell=bash
# @spec docs/JOURNAL.md décision 704 (INC-309, INC-296) — le bloc d'en-tête d'un fichier, pour les contrôles de traçabilité
# @spec CLAUDE.md §5 (« Chaque fichier de code commence par un commentaire de portée fichier au format @spec ») ;
#       docs/SPEC-test-harness.md §3.6 (série des harnais)
#
# Les harnais lisaient la traçabilité d'un fichier dans ses deux ou trois premières lignes (`head -3`). Un fichier qui
# gagne l'en-tête d'une unité de plus voit descendre la citation qu'on y cherche, et le contrôle accuse à tort le
# fichier : mesuré le 2026-10-25 sur sept harnais (INC-296, INC-309). Le commentaire de portée fichier est le BLOC de
# commentaires qui ouvre le fichier, quelle que soit sa longueur : c'est lui que ces contrôles lisent désormais.
#
# Usage : entete_fichier FICHIER — écrit les lignes de commentaire initiales (`//`, `--`, `#`, `/*`, `*`), et s'arrête
# à la première ligne de code ou vide.
#
# @spec INC-402 (docs/SPEC-test-harness.md §3.33 ; docs/JOURNAL.md décision 1156) — LA COUPURE DU TUBE N'EST PAS UN ÉCHEC. Sous `set -o pipefail`, `entete_fichier "$f" | grep -q …` rendait FAUX quand `grep -q` trouvait son
# motif et fermait le tube avant que `awk` ait fini d'écrire : `awk` mourait de SIGPIPE, le pipeline valait 141, et la traçabilité était déclarée absente alors qu'elle était là — 97 échecs sur 12 000 exécutions sous charge
# (huit processus en parallèle, comme pendant une campagne), 0 en série ; reproduit à chaque essai par un en-tête de 378 Ko. Le statut 141 est donc rendu 0 ; tout autre statut est gardé (un fichier absent reste un échec).
entete_fichier() {
	local statut=0
	awk '/^[[:space:]]*(\/\/|--|#|\/\*|\*)/ { print; next } { exit }' "$1" || statut=$?
	[ "$statut" -ne 141 ] || statut=0
	return "$statut"
}
