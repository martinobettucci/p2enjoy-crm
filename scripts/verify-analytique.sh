#!/usr/bin/env bash
# @verifies CRM-066 (docs/BACKLOG.md) — analytique de conversion et prévisionnel pondéré,
#           TRANCHES 2 a, 2 b et 2 c
# @verifies docs/SPEC-analytique.md §9 (les deux surcharges que le seed porte, contrôle 8),
#           §3 (probabilité effective à trois niveaux, absence assumée),
#           §4 (les deux exclusions, et l'inclusion du sommeil), §5.1 (signature, grain, libellé du
#           catalogue), §5.3 (`security invoker` obligatoire), §5.4 (`anon` révoqué nommément),
#           §6 (contrat d'API), §7 (les deux grandeurs dérivées), §12 (preuves attendues)
# @verifies docs/SCHEMA.md §9 bis.11 ; docs/PROD_MIGRATIONS.md §3 (migration 73)
# @verifies docs/SPEC-test-harness.md §7.2 (un harnais dégrade réellement et constate la restauration)
# @verifies CRM-111 T2.4.4 (docs/BACKLOG.md) — les colonnes de rattachement se lisent et s'écrivent sur card_placements
#           (docs/SPEC-rattachements.md §3.2, §5)
# @verifies CRM-111 (docs/BACKLOG.md) — tranche T1 ter.3, INC-304 : la garde d'empreinte (docs/SPEC-test-harness.md §3.8) ;
#           l'entonnoir se dégrade depuis sa définition en base (§3.7)
#
# Le script ne démarre ni n'arrête la pile. Il exige la base locale de développement migrée et
# seedée. Il rejoue les preuves des deux tranches, puis DÉGRADE RÉELLEMENT le produit — une
# dégradation par règle qu'il porte — et exige que la preuve concernée rougisse. Aucun état dégradé
# ne subsiste, même en cas d'échec : la migration et le module sont restaurés par un `trap`.
#
# CE QU'UNE DÉGRADATION PROUVE, ET CE QU'ELLE NE PROUVE PAS. Qu'une suite soit verte ne dit rien tant
# qu'on n'a pas vu qu'elle sait rougir. Chaque dégradation retire UNE règle du produit et vérifie que
# la preuve concernée la dénonce ; une dégradation qui laisserait la preuve verte est un trou dans la
# preuve, et le harnais la nomme « COMPLAISANT » plutôt que de la passer sous silence.
#
# LA PREMIÈRE DÉGRADATION EST LA PLUS IMPORTANTE DU FICHIER. En `security definer`, la fonction
# rendrait à chaque appelant le portefeuille de tout le monde : la lectrice lirait 39 affaires au
# lieu de 35, et un prévisionnel incluant des affaires interdites les divulguerait par soustraction.
# Une suite qui n'éprouverait qu'un seul profil resterait verte sur cette régression.

set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck source=scripts/lib/entete.sh
source scripts/lib/entete.sh

# LES TROIS SUITES NODE PASSENT PAR `scripts/lib/node.sh`, comme les harnais qui en dépendent : sans
# elle, la chaîne retombe silencieusement sur le Node du système, que le dépôt n'exige pas.
# shellcheck source=lib/node.sh
source scripts/lib/node.sh

# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)
MIGRATION=supabase/migrations/0073_entonnoir_conversion.sql
SUITE_SQL=supabase/tests/0068_entonnoir_conversion.test.sql
SUITE_API=e2e/api/analytique.spec.ts
MODULE_TS=webapp/src/lib/analytique.ts
SUITE_TS=webapp/src/lib/analytique.test.ts
SPEC=docs/SPEC-analytique.md
SEED=supabase/seed/apply-seed.sh

# LES TROIS NIVEAUX QUE LE SEED POSE — `docs/SPEC-analytique.md` §9, tranche 2 c. Ils sont déclarés
# ici plutôt que relus dans le seed : le contrôle 8 doit pouvoir dire que la base s'écarte du
# contrat, ce qu'une lecture du seed lui-même ne saurait faire.
SEED_NOEUD=negociation
SEED_PROBA_NOEUD=50.00
SEED_ETAPE='5eed0000-0000-4000-8000-000000000063'
SEED_PROBA_ETAPE=65.00
SEED_CARD='5eed0000-0000-4000-8000-0000000000cf'
SEED_PROBA_CARD=30.00

node_toolchain_prepare "$PWD/.nvmrc" || exit 1

controles=0
anomalies=0
TRAVAIL=$(mktemp -d)
restauration_due=false
module_sauve=false
surcharge_seed_due=false

nettoyer() {
	local statut=$?
	trap - EXIT
	set +e
	if [ "$restauration_due" = true ]; then
		degradations_restaurer
	fi
	if [ "$surcharge_seed_due" = true ]; then
		if ! psql_db -c "update public.card_placements set probability_override = $SEED_PROBA_CARD where card_id = '$SEED_CARD';" >/dev/null 2>&1; then
			printf 'ERREUR : la restauration de secours de la surcharge seedée a échoué.\n' >&2
			statut=1
		fi
	fi
	if [ "$module_sauve" = true ] && [ -f "$TRAVAIL/module.orig" ]; then
		if ! cp "$TRAVAIL/module.orig" "$MODULE_TS"; then
			printf 'ERREUR : la restauration de secours de %s a échoué.\n' "$MODULE_TS" >&2
			statut=1
		fi
	fi
	# `CRM-111` T1 ter.3 (INC-304, décision 701) : la structure de public et app est-elle celle d'ouverture ? Sinon,
	# la base est reconstruite (docs/SPEC-test-harness.md §3.8).
	empreinte_garantir || statut=1
	rm -rf -- "$TRAVAIL" "${DEGRADATIONS_DOSSIER:-}"
	exit "$statut"
}
trap nettoyer EXIT
# shellcheck source=scripts/lib/empreinte.sh
source scripts/lib/empreinte.sh
empreinte_relever

ok()   { controles=$((controles + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { controles=$((controles + 1)); anomalies=$((anomalies + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }

psql_db() {
	docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 "$@"
}

suite_sql_verte() {
	scripts/run-sql-tests.sh "$SUITE_SQL" >"$TRAVAIL/tap.log" 2>&1 \
		&& grep -q 'aucune anomalie' "$TRAVAIL/tap.log"
}

suite_api_verte() {
	npm run --silent e2e:api -- "$SUITE_API" >"$TRAVAIL/api.log" 2>&1
}

suite_unitaire_verte() {
	npx vitest run --config webapp/vitest.config.ts "$SUITE_TS" >"$TRAVAIL/unit.log" 2>&1
}

# DÉGRADER SANS REJOUER LA 73 — `CRM-111` T1 ter.3, INC-304 (docs/SPEC-test-harness.md §3.7). Ce harnais dégradait une
# copie de la 73 et restaurait en la rejouant ; or la 109 a réécrit `public.entonnoir_conversion` pour lire le
# rattachement, et la 73 lit des colonnes que la 134 retire de `cards`. MESURÉ le 2026-11-01 : la copie dégradée ne
# s'appliquait plus, et comme son code de retour n'était pas lu, la suite restait verte et le harnais accusait à tort sa
# propre preuve d'être complaisante. La fonction se dégrade désormais depuis sa définition EN BASE, le fragment exigé
# une fois exactement, l'application vérifiée, et se restaure par `degradations_restaurer`.
# shellcheck source=scripts/lib/degradation.sh
source scripts/lib/degradation.sh
FONCTION_ENTONNOIR='public.entonnoir_conversion()'

degrader_sql() {
	local avant=$1 apres=$2 nom=$3
	restauration_due=true
	if degradation_fonction "$FONCTION_ENTONNOIR" "$avant" "$apres"; then
		return 0
	fi
	fail "dégradation « $nom » NON CONCLUANTE : fragment absent ou ambigu, ou définition dégradée refusée"
	return 1
}

restaurer_sql() {
	degradations_restaurer
	restauration_due=false
}

eprouver_degradation_sql() {
	local nom=$1 avant=$2 apres=$3
	degrader_sql "$avant" "$apres" "$nom" || return 0
	if suite_sql_verte; then
		fail "COMPLAISANT — « $nom » retirée, la suite pgTAP reste VERTE"
	else
		ok "dégradation « $nom » : la suite pgTAP rougit, comme elle doit"
	fi
	restaurer_sql
}

eprouver_degradation_module() {
	local nom=$1 avant=$2 apres=$3
	cp "$MODULE_TS" "$TRAVAIL/module.orig"
	module_sauve=true
	python3 - "$MODULE_TS" "$avant" "$apres" <<-'PY'
		import io, sys
		chemin, avant, apres = sys.argv[1:4]
		texte = io.open(chemin, encoding='utf-8').read()
		if texte.count(avant) != 1:
		    sys.exit(f"motif absent ou ambigu ({texte.count(avant)} occurrence(s))")
		io.open(chemin, 'w', encoding='utf-8').write(texte.replace(avant, apres))
	PY
	if cmp -s "$MODULE_TS" "$TRAVAIL/module.orig"; then
		fail "dégradation « $nom » IMPOSSIBLE : la substitution n'a rien changé"
	elif suite_unitaire_verte; then
		fail "COMPLAISANT — « $nom » appliquée, la suite unitaire reste VERTE"
	else
		ok "dégradation « $nom » : la suite unitaire rougit, comme elle doit"
	fi
	cp "$TRAVAIL/module.orig" "$MODULE_TS"
	module_sauve=false
}

echo
echo "Preuves de CRM-066 — l'entonnoir de conversion (tranche 2 a) et son module (tranche 2 b)"
echo

if [ ! -f .env ] || ! grep -q '^P2ENJOY_ENV_PROFILE=dev$' .env; then
	echo "ERREUR : ce harnais exige le profil local dev dans .env." >&2
	exit 1
fi
if [ "$(docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" 2>/dev/null || true)" != running ]; then
	echo "ERREUR : conteneur $DB_CONTAINER absent ou arrêté. Lancez ./runDev.sh." >&2
	exit 1
fi

# =================================================================================================
echo "1. Traçabilité : aucun fichier de l'unité n'est orphelin de sa spécification"
# =================================================================================================
# `CLAUDE.md` §5 : chaque fichier porte ses commentaires `@spec` / `@verifies` vers l'unité de
# backlog ET les chapitres.

for fichier in "$MIGRATION" "$MODULE_TS"; do
	if entete_fichier "$fichier" | grep -q '@spec CRM-066' \
		&& entete_fichier "$fichier" | grep -q 'docs/SPEC-analytique.md'; then
		ok "traçabilité : $fichier cite CRM-066 et sa spécification"
	else
		fail "traçabilité : $fichier n'a pas d'en-tête @spec complet"
	fi
done

for fichier in "$SUITE_SQL" "$SUITE_TS" "$SUITE_API"; do
	if entete_fichier "$fichier" | grep -q '@verifies CRM-066' \
		&& entete_fichier "$fichier" | grep -q 'docs/SPEC-analytique.md'; then
		ok "traçabilité : $fichier cite CRM-066 et sa spécification en @verifies"
	else
		fail "traçabilité : $fichier n'a pas d'en-tête @verifies complet"
	fi
done

if [ -f "$SPEC" ] \
	&& grep -q '^## 3. La probabilité effective' "$SPEC" \
	&& grep -q '^## 6. Contrat d' "$SPEC" \
	&& grep -q '^### 5.3 ' "$SPEC"; then
	ok "la spécification existe et porte les chapitres que les fichiers citent"
else
	fail "docs/SPEC-analytique.md absent ou amputé d'un chapitre cité"
fi

# =================================================================================================
echo
echo "2. Forme de la fonction dans le catalogue, et son ACL — mesurées, pas relues dans le SQL"
# =================================================================================================
# `security invoker` est le DÉFAUT et ne s'écrit donc pas : lire le fichier ne dirait rien. Seul le
# catalogue le dit.

forme=$(psql_db -F '|' -c "select p.prosecdef, p.provolatile, coalesce(array_to_string(p.proconfig, ','), '')
	from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	where n.nspname = 'public' and p.proname = 'entonnoir_conversion';")
if [ "$forme" = 'f|s|search_path=""' ]; then
	ok "public.entonnoir_conversion() : SECURITY INVOKER, STABLE, search_path vide"
else
	fail "forme inattendue : '$forme' au lieu de 'f|s|search_path=\"\"'"
fi

acl=$(psql_db -F '|' -c "select has_function_privilege('anon', 'public.entonnoir_conversion()', 'execute'),
	has_function_privilege('authenticated', 'public.entonnoir_conversion()', 'execute'),
	has_function_privilege('service_role', 'public.entonnoir_conversion()', 'execute');")
if [ "$acl" = 'f|t|t' ]; then
	ok "ACL : anon REFUSÉ nommément, authenticated et service_role autorisés"
else
	fail "ACL inattendue : '$acl' au lieu de 'f|t|t'"
fi

# =================================================================================================
echo
echo "3. Le module ne redéclare AUCUNE règle que la base porte"
# =================================================================================================
# `docs/SPEC-analytique.md` §5.2 et le préambule du module : la probabilité effective, les exclusions
# et le montant pondéré vivent en base. Un module qui les recalculerait créerait une SECONDE
# définition à maintenir — le mode de défaillance qu'INC-138, INC-241 et la décision 560 ont coûté au
# dépôt. Le contrôle porte sur le CODE, commentaires exclus : la règle y est nommée à dessein.

code_module=$(grep -v '^\s*\(//\|\*\|/\*\)' "$MODULE_TS" || true)

# **RÉVISÉ PAR LA TRANCHE 3 c, JAMAIS AFFAIBLI NI CONTOURNÉ** (`CLAUDE.md` §18, décision 51).
#
# Ce contrôle refusait les quatre colonnes dans TOUT le module, et il avait raison tant que le module
# ne lisait qu'`entonnoir_conversion()`. La tranche 3 c lui ajoute une lecture d'une AUTRE table —
# `workflow_nodes_catalog`, pour NOMMER les nœuds vides (`docs/SPEC-analytique.md` §8 bis.5) —, et
# cette lecture doit écarter les nœuds ARCHIVÉS : un nœud retiré du catalogue n'est plus une étape du
# chemin, et le nommer « sans affaire » inviterait à y en mettre une.
#
# CETTE RÈGLE N'EST PAS UNE RECOPIE : `entonnoir_conversion()` rend des lignes d'ENTONNOIR, jamais le
# catalogue, et elle ne porte donc aucun filtre sur les nœuds archivés. Il n'existe aucune seconde
# définition à faire diverger — le mode de défaillance que ce contrôle protège n'est pas en jeu.
#
# LE CONTRÔLE EST DONC PLUS STRICT QU'AVANT, ET NON PLUS LÂCHE : hors de `lireNoeudsCatalogue`, les
# quatre colonnes restent interdites ; DANS cette fonction, `archived_at` est désormais EXIGÉ. Retirer
# l'exclusion des nœuds archivés fait maintenant rougir ce harnais, là où elle passait inaperçue.
corps_catalogue=$(printf '%s\n' "$code_module" | awk '
	/^export async function lireNoeudsCatalogue\(/ { d = 1 }
	d { print }
	d && /^}$/ { d = 0 }')
hors_catalogue=$(printf '%s\n' "$code_module" | awk '
	/^export async function lireNoeudsCatalogue\(/ { d = 1 }
	!d { print }
	d && /^}$/ { d = 0 }')

if [ -z "$corps_catalogue" ]; then
	fail "lireNoeudsCatalogue est introuvable : le découpage de ce contrôle ne mesure plus rien"
else
	ok "lireNoeudsCatalogue est isolée du reste du module ($(printf '%s\n' "$corps_catalogue" | wc -l) lignes)"
fi

regle_recopiee=false
for motif in 'probability_override' 'archived_at' 'deleted_at' 'default_probability'; do
	if printf '%s' "$hors_catalogue" | grep -q "$motif"; then
		fail "le module recopie la règle de la base : « $motif » apparaît hors de lireNoeudsCatalogue"
		regle_recopiee=true
	fi
done
if [ "$regle_recopiee" = false ]; then
	ok "hors du catalogue, le module n'emploie aucune colonne de la règle : il replie ce que la base a agrégé"
fi

for motif in 'probability_override' 'deleted_at' 'default_probability'; do
	if printf '%s' "$corps_catalogue" | grep -q "$motif"; then
		fail "lireNoeudsCatalogue emploie « $motif », qui n'est pas de son ressort"
	fi
done

if printf '%s' "$corps_catalogue" | grep -q "archived_at"; then
	ok "lireNoeudsCatalogue ÉCARTE les nœuds archivés — §8 bis.5, règle qu'aucune fonction ne porte"
else
	fail "lireNoeudsCatalogue n'écarte plus les nœuds archivés : un nœud retiré serait nommé « sans affaire »"
fi

# =================================================================================================
echo
echo "4. Les trois preuves de l'unité sont vertes"
# =================================================================================================

if suite_sql_verte; then
	ok "suite pgTAP : $(grep -o '[0-9]* assertions' "$TRAVAIL/tap.log" | head -1), aucune anomalie"
else
	fail "suite pgTAP ROUGE — voir $TRAVAIL/tap.log"
fi

if suite_unitaire_verte; then
	ok "suite unitaire du module : verte"
else
	fail "suite unitaire ROUGE — voir $TRAVAIL/unit.log"
fi

if suite_api_verte; then
	ok "contrat d'API : $(grep -o '[0-9]* passed' "$TRAVAIL/api.log" | tail -1)"
else
	fail "contrat d'API ROUGE — voir $TRAVAIL/api.log"
fi

# =================================================================================================
echo
echo "5. Dégradations réelles de la fonction — la suite doit rougir sur chacune"
# =================================================================================================

# D-A — LA PLUS IMPORTANTE. En `definer`, la fonction répond pour `postgres` et rend à chacun le
# portefeuille de tout le monde : la lectrice lirait 39 affaires au lieu de 35.
# Le motif porte deux apostrophes SQL : `$'...'` (guillemets ANSI-C) est la seule écriture bash qui
# les conserve — `'…''''…'` les fait DISPARAÎTRE par concaténation de chaînes vides, et le motif
# devient introuvable. Défaut mesuré à la première exécution de ce harnais, le 2026-08-30.
eprouver_degradation_sql "security definer au lieu d'invoker" \
	$' SET search_path TO \'\'\nAS $function$' \
	$' SECURITY DEFINER\n SET search_path TO \'\'\nAS $function$'

# D-B — le `coalesce` de la probabilité réordonné : le nœud l'emporterait sur l'affaire, c'est-à-dire
# l'inverse de « le plus spécifique gagne » (§3).
# LE MOTIF PORTE SUR L'ARITHMÉTIQUE, ET NON SUR LE `filter`. Réordonner le `coalesce` du `filter`
# serait un NO-OP : `coalesce(a,b,c) is not null` a la même valeur quel que soit l'ordre, et la
# suite resterait verte à juste titre. Le harnais aurait alors crié « COMPLAISANT » contre une
# preuve qui ne l'est pas. Défaut mesuré à la première exécution de ce harnais, le 2026-08-30.
eprouver_degradation_sql "coalesce de la probabilité réordonné" \
	'	           pl.amount * coalesce(pl.probability_override,
	                               s.probability_override,
	                               n.default_probability) / 100.0' \
	'	           pl.amount * coalesce(n.default_probability,
	                               s.probability_override,
	                               pl.probability_override) / 100.0'

# D-C — l'exclusion des affaires archivées retirée : le total passerait de 39 à 40 (§4).
eprouver_degradation_sql "exclusion des affaires archivées retirée" \
	'	 where pl.archived_at is null
	   and c.deleted_at is null' \
	'	 where c.deleted_at is null'

# D-D — le compteur des affaires sans montant éteint. L'écran ne pourrait plus écrire la mention que
# le §7.3 lui impose, et un prévisionnel bas se lirait comme un portefeuille pauvre.
eprouver_degradation_sql "compteur des affaires sans montant éteint" \
	'	       count(*) filter (where pl.amount is null)::integer,' \
	'	       0::integer,'

# =================================================================================================
echo
echo "6. Dégradations réelles du module — la suite unitaire doit rougir sur chacune"
# =================================================================================================

# D-E — le taux inconnu devient zéro. « Tout a été perdu » et « rien n'a été décidé » cesseraient
# d'être distinguables (§7.1).
eprouver_degradation_module "taux inconnu remplacé par zéro" \
	'taux: decidees === 0 ? null : gagnees / decidees' \
	'taux: decidees === 0 ? 0 : gagnees / decidees'

# D-F — le prévisionnel cesse d'exclure les nœuds terminaux : une affaire gagnée redeviendrait une
# prévision, et le total EUR passerait de 381 042,50 à 692 042,50 (§7.2). Les deux nombres ont été
# révisés par la tranche 2 c : les surcharges du seed ont porté le pondéré de `negociation` de
# 183 425,00 à 230 752,50.
eprouver_degradation_module "nœuds terminaux réintégrés au prévisionnel" \
	"		if (genreDe(ligne.node_kind) !== 'open') continue" \
	'		if (false) continue'

# D-G — le repli fusionne les devises. Deux monnaies s'additionneraient sans taux de change (§11.2).
eprouver_degradation_module "repli fusionnant les deux devises" \
	'		const clef = `${ligne.node_id} ${ligne.currency}`' \
	'		const clef = `${ligne.node_id}`'

# =================================================================================================
echo
echo "7. Le produit est RESTAURÉ, et le harnais le constate en sortant"
# =================================================================================================

forme=$(psql_db -F '|' -c "select p.prosecdef, p.provolatile from pg_proc p
	join pg_namespace n on n.oid = p.pronamespace
	where n.nspname = 'public' and p.proname = 'entonnoir_conversion';")
if [ "$forme" = 'f|s' ]; then
	ok "la fonction est restaurée : SECURITY INVOKER, STABLE"
else
	fail "la fonction n'a PAS été restaurée : '$forme'"
fi

# `INC-400` : LA RESTAURATION SE CONSTATE CONTRE LA COPIE PRISE AVANT LA DÉGRADATION (`module.orig`), non contre l'index — dans l'arbre PARTAGÉ, le fichier peut porter la modification non committée d'une autre session
# (le lot 6 d'`INC-286` renomme ses fonctions), et `git diff` y voyait une restauration manquée qui n'en est pas une.
if cmp -s "$MODULE_TS" "$TRAVAIL/module.orig"; then
	ok "le module est restauré : aucun écart avec la copie prise avant la dégradation"
else
	fail "le module n'a PAS été restauré : $MODULE_TS diffère"
fi

if suite_sql_verte; then
	ok "la suite pgTAP est de nouveau verte après toutes les dégradations"
else
	fail "la suite pgTAP reste ROUGE après restauration"
fi

# =================================================================================================
echo
echo "8. Le SEED exerce les trois niveaux de la résolution — tranche 2 c"
# =================================================================================================
# `docs/SPEC-analytique.md` §9. Les preuves des lignes *m* et *n* posent leurs surcharges puis les
# retirent : elles éprouvent la RÈGLE. Rien n'y dit que les données de développement l'exercent, et
# `CLAUDE.md` §8 l'exige d'une règle métier neuve. Ce contrôle lit la base, jamais le seed : un seed
# qui déclarerait la surcharge sans que la base la porte passerait une relecture de fichier.

# `INC-400` (le catalogue des nœuds est PAR ESPACE) : « negociation » existe dans chaque espace — « Studio Lumen » (`CRM-161`) a le sien —, et la sous-requête sur la seule clé rendait deux lignes. Le nœud lu est celui de
# l'ESPACE de l'étape seedée : la propriété (trois niveaux distincts sur l'étape seedée) ne dépend plus du nombre d'espaces.
niveaux=$(psql_db -F '|' -c "select
	(select n.default_probability from public.workflow_nodes_catalog n
	  where n.key = '$SEED_NOEUD' and n.workspace_id = (select s.workspace_id from public.workflow_steps s where s.id = '$SEED_ETAPE')),
	(select s.probability_override from public.workflow_steps s where s.id = '$SEED_ETAPE'),
	(select c.probability_override from public.card_placements c where c.card_id = '$SEED_CARD');")
if [ "$niveaux" = "$SEED_PROBA_NOEUD|$SEED_PROBA_ETAPE|$SEED_PROBA_CARD" ]; then
	ok "le seed pose trois niveaux DISTINCTS : catalogue $SEED_PROBA_NOEUD, étape $SEED_PROBA_ETAPE, affaire $SEED_PROBA_CARD"
else
	fail "niveaux seedés inattendus : '$niveaux' au lieu de '$SEED_PROBA_NOEUD|$SEED_PROBA_ETAPE|$SEED_PROBA_CARD'"
fi

# L'ENCADREMENT 30 < 50 < 65 EST CE QUI REND LA RÈGLE OPPOSABLE, et il se vérifie plutôt qu'il ne
# se suppose : trois valeurs seedées croissantes laisseraient un `greatest` indiscernable de « le
# plus spécifique gagne », et deux valeurs égales laisseraient passer un `coalesce` à l'envers.
if awk -v c="$SEED_PROBA_CARD" -v n="$SEED_PROBA_NOEUD" -v e="$SEED_PROBA_ETAPE" \
	'BEGIN { exit !(c < n && n < e) }'; then
	# LES ACCENTS GRAVES SONT PROSCRITS DANS CES MESSAGES, et c'est MESURÉ le 2026-08-30 : entre
	# guillemets, bash y voit une substitution de commande et exécute le mot qu'ils entourent. Le
	# message rendait « ni  ni  ne rend le résultat attendu » et le shell écrivait deux
	# « command not found » sur la sortie d'erreur, au milieu d'un bilan par ailleurs vert.
	ok "l'affaire est SOUS le catalogue, lui-même sous l'étape : ni un maximum ni un minimum ne rend le résultat attendu"
else
	fail "les trois valeurs seedées ne s'encadrent plus : un maximum deviendrait indiscernable de la règle"
fi

# D-H — LA DÉGRADATION DU SEED, et elle porte sur la DONNÉE, non sur le code. La surcharge d'affaire
# retirée, la résolution n'est plus exercée qu'à ses deux niveaux supérieurs : la suite pgTAP doit
# le dénoncer. Sans ce contrôle, un seed qui cesserait de poser la surcharge — au fil d'une
# réécriture de son contrat de cards, par exemple — laisserait la tranche 2 c vide sans que rien
# ne rougisse.
surcharge_seed_due=true
psql_db -c "update public.card_placements set probability_override = null where card_id = '$SEED_CARD';" >/dev/null 2>&1
if suite_sql_verte; then
	fail "COMPLAISANT — la surcharge d'affaire du seed retirée, la suite pgTAP reste VERTE"
else
	ok "dégradation « surcharge d'affaire du seed retirée » : la suite pgTAP rougit, comme elle doit"
fi
psql_db -c "update public.card_placements set probability_override = $SEED_PROBA_CARD where card_id = '$SEED_CARD';" >/dev/null 2>&1
surcharge_seed_due=false

# ET LA RESTAURATION EST CONSTATÉE, jamais supposée — même règle qu'au contrôle 7.
retabli=$(psql_db -c "select probability_override from public.card_placements where card_id = '$SEED_CARD';")
if [ "$retabli" = "$SEED_PROBA_CARD" ]; then
	ok "la surcharge seedée est restaurée : la base porte de nouveau $SEED_PROBA_CARD"
else
	fail "la surcharge seedée n'a PAS été restaurée : '$retabli'"
fi

# Le seed DÉCLARE ce que la base porte : sans cette lecture, une surcharge posée à la main
# passerait pour une donnée de développement, et un `resetMe.sh` la ferait disparaître.
if grep -q "$SEED_CARD|${SEED_PROBA_CARD%.00}|" "$SEED" && grep -q "|${SEED_PROBA_ETAPE%.00}|5'" "$SEED"; then
	ok "les deux surcharges sont DÉCLARÉES dans $SEED : un redémarrage à froid les repose"
else
	fail "les surcharges de la tranche 2 c ne sont pas déclarées dans $SEED : la base les porte sans contrat"
fi

echo
if [ "$anomalies" -eq 0 ]; then
	echo "Bilan : $controles contrôles, aucune anomalie."
	exit 0
fi
echo "Bilan : $controles contrôles, $anomalies anomalie(s)." >&2
exit 1
