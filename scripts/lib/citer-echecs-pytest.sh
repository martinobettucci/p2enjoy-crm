# shellcheck shell=bash
# @spec INC-397 (docs/BACKLOG.md « INC-397 ») — un échec d'intégration du connecteur se cite en entier
# @spec docs/SPEC-test-harness.md §3.29 ; docs/INCONSISTENCY_REPORT.md INC-397 ; docs/JOURNAL.md décision 1115
#
# POURQUOI. `scripts/verify-mcp.sh` répondait à « 15 failed, 109 passed » par les trois dernières lignes du journal : deux noms et le bilan.
# Les treize autres tests en échec, que la session de livraison cherchait, étaient dans un journal supprimé à la sortie du harnais.
#
# CE QUE CE MODULE FAIT. `citer_echecs_pytest <journal> [maximum=40]` lit le résumé court de `pytest -q` (`FAILED fichier::test - raison`, et
# `ERROR …` pour un test qui n'a pas pu démarrer), retire les couleurs, les doublons et la raison (qui allonge la ligne), et rend UNE ligne :
# les identifiants, quarante au plus, « et N autres » (le nombre exact, jamais une troncature muette), puis le bilan (la dernière ligne de `pytest`,
# « … in 129.11s »). Sur un journal sans échec
# nommé elle le dit et rend le bilan ; sur un journal absent elle le dit. Elle n'écrit rien ailleurs et ne rend jamais un code d'erreur : on
# l'appelle dans un message de verdict, sous `set -e`. Cette bibliothèque n'exécute rien à l'inclusion.

citer_echecs_pytest() {
	local journal=$1 maximum=${2:-40} propre noms bilan nombre
	if [ ! -f "$journal" ]; then
		printf 'journal absent (%s)' "$journal"
		return 0
	fi
	propre=$(sed 's/\x1b\[[0-9;]*m//g' "$journal")
	noms=$(printf '%s\n' "$propre" | sed -n 's/^\(FAILED\|ERROR\) \([^ ]*\).*/\2/p' | awk '!vu[$0]++')
	bilan=$(printf '%s\n' "$propre" | grep -E ' in [0-9.]+s' | tail -n 1 | sed 's/^[ =]*//; s/[ =]*$//' || true)
	if [ -z "$noms" ]; then
		printf 'aucun test nommé dans le journal ; %s' "${bilan:-sans bilan}"
		return 0
	fi
	nombre=$(printf '%s\n' "$noms" | wc -l | tr -d ' ')
	printf '%s' "$(printf '%s\n' "$noms" | head -n "$maximum" | tr '\n' ' ')"
	[ "$nombre" -le "$maximum" ] || printf 'et %d autres ' $((nombre - maximum))
	printf '— %s' "${bilan:-sans bilan}"
}
