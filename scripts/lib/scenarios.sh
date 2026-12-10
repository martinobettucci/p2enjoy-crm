# shellcheck shell=bash
# @spec INC-400 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — tranche A4 : le harnais compte les scénarios IGNORÉS ATTENDUS, par leur nom — « e2e:api vert mais 1449 scénarios au lieu de 1450 »
# @spec docs/SPEC-test-harness.md §3.34 (tranche A4) ; docs/SPEC-ia.md §8 (un scénario ignoré n'est pas vert) ; docs/JOURNAL.md décision 1163+
#
# Un scénario IGNORÉ PAR CONSTRUCTION — `pastilles-evaluation.spec.ts`, P3, « contre le vrai modèle, quand il est joignable » : `test.skip(!disponible, …)` — est ÉNUMÉRÉ par `--list` et RANGÉ en « skipped » à l'exécution :
# `passés = énumérés − 1`, et le harnais qui jugeait `passés == énumérés` rougissait sur une pile sans serveur réel. Retirer 1 du compte tolérerait n'importe quel ignoré ; ne pas compter les ignorés du tout les laisserait passer.
# La propriété : `passés + ignorés ATTENDUS = énumérés`, ET tout ignoré HORS de la liste nommée est un échec.
#
# Chargée par `verify-harness.sh` ; elle n'exécute rien à l'inclusion.
#
#   scenarios_juger JOURNAL ENUMERES [MOTIF]   JOURNAL : la sortie du reporter `list` de Playwright ; ENUMERES : le compte de `--list` ; MOTIF : l'expression (grep -E) que doit vérifier la LIGNE d'un ignoré attendu
#                                              (« fichier:ligne:colonne › titre ») — vide : aucun ignoré n'est attendu. Rend 0 et dit « P passés + K ignorés attendus = E énumérés » ; sinon 1 et dit pourquoi.

scenarios_juger() {
	local journal=$1 enumeres=$2 motif=${3:-}
	local passes ignores lignes nommees attendus=0 inattendus="" ligne
	passes=$(grep -oE '[0-9]+ passed' "$journal" | tail -n 1 | grep -oE '^[0-9]+' || true)
	if [ -z "$passes" ]; then
		echo "le journal ne porte aucun résumé « passed » : rien n'est jugé (jamais un zéro par défaut)"
		return 1
	fi
	ignores=$(grep -oE '[0-9]+ skipped' "$journal" | tail -n 1 | grep -oE '^[0-9]+' || true)
	ignores=${ignores:-0}
	# La ligne d'un ignoré, dans le reporter `list` : « -  N [projet] › fichier:ligne:colonne › titre ».
	lignes=$(grep -E '^[[:space:]]+-[[:space:]]+[0-9]+ \[' "$journal" || true)
	nommees=$(printf '%s' "$lignes" | grep -c . || true)
	if [ "$nommees" -ne "$ignores" ]; then
		echo "le résumé annonce $ignores scénario(s) ignoré(s) mais le journal en nomme $nommees : le journal est incohérent, rien n'est jugé à l'aveugle"
		return 1
	fi
	while IFS= read -r ligne; do
		[ -n "$ligne" ] || continue
		if [ -n "$motif" ] && printf '%s' "$ligne" | grep -qE -- "$motif"; then
			attendus=$((attendus + 1))
		else
			inattendus="$inattendus
  $ligne"
		fi
	done <<<"$lignes"
	if [ -n "$inattendus" ]; then
		echo "scénario(s) IGNORÉ(S) hors de la liste attendue — un scénario ignoré n'est pas vert :$inattendus"
		return 1
	fi
	if [ $((passes + attendus)) -ne "$enumeres" ]; then
		echo "$passes passés + $attendus ignorés attendus ne font pas $enumeres énumérés"
		return 1
	fi
	echo "$passes passés + $attendus ignorés attendus = $enumeres énumérés"
}
