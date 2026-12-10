#!/usr/bin/env bash
# @verifies CRM-065 (docs/BACKLOG.md) — recherche globale, TRANCHE 1 : la recherche en base
# @verifies docs/SPEC-recherche.md §3 (le vocabulaire et ce qu'il garantit), §4 (les cinq familles
#           et leurs poids), §5 (les index d'expression, et les deux index GIN de `cards`),
#           §6.2 (le terme devient une requête), §6.3 (volatilité, `security invoker`, privilèges),
#           §6.6 (ordre et bornes), §6.7 (les quinze lignes du contrat), §9 (preuves dues)
# @verifies docs/SCHEMA.md §9 bis.9 ter ; docs/PROD_MIGRATIONS.md §3 (migration 68)
# @verifies docs/SPEC-test-harness.md §7.2 (un harnais dégrade réellement et constate la restauration)
# @verifies CLAUDE.md §10 (une règle d'accès se prouve hors interface)
#
# Le script ne démarre ni n'arrête la pile. Il exige la base locale de développement migrée et
# seedée, et Node 24 sourcé (`nvm use`).
#
#   scripts/verify-recherche.sh            série complète, dégradations comprises
#   scripts/verify-recherche.sh --rapide   n'exécute pas Playwright — les mesures et les
#                                          dégradations de la base seulement
#
# CE QUE CE HARNAIS ÉPROUVE, ET QU'AUCUN AUTRE N'ÉPROUVE. La tranche 1 ne livre AUCUNE surface :
# tout ce qu'elle promet vit dans une migration. Un harnais qui se bornerait à lire le catalogue
# certifierait la FORME de la fonction — sa volatilité, son `prosecdef`, ses privilèges — sans jamais
# établir que ces propriétés SERVENT à quelque chose. Les sept dégradations ci-dessous retirent
# chacune UNE promesse du §6, appliquent réellement la migration amputée, et regardent les preuves
# rougir.
#
# LA PREMIÈRE EST LA PLUS UTILE, ET ELLE EST SANS ÉQUIVALENT DANS LE DÉPÔT POUR CETTE UNITÉ : elle
# rend la fonction `SECURITY DEFINER` en laissant son corps, ses colonnes, ses index et ses
# privilèges intacts. La recherche continue de rendre des lignes, ordonnées, avec leurs extraits —
# mais elle les calcule pour `postgres`, qui traverse toute la RLS. Une suite qui resterait verte
# prouverait qu'elle ne mesure que la forme de la fonction, jamais QUI la calcule ; et le produit
# aurait, lui, une fuite silencieuse : chacun trouverait les affaires, les contacts et les messages
# de tous.
#
# LA TROISIÈME REMET `french` À LA PLACE DE `app.francais_sans_accent`, ce qui est exactement la
# « simplification » qu'un lecteur pressé pourrait faire un jour, la configuration dérivée ayant
# l'air redondante. Elle mesure ce que la contre-épreuve de la suite pgTAP interdit d'oublier :
# `french` ne trouve « créance » sur « creance » qu'une fois sur deux (§2 M2).

set -euo pipefail

cd "$(dirname "$0")/.."

# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)
# shellcheck source=scripts/lib/restauration-vivante.sh
source scripts/lib/restauration-vivante.sh
MIGRATION=supabase/migrations/0068_recherche_globale.sql
SUITE_SQL=supabase/tests/0065_recherche_globale.test.sql
SUITE_API=e2e/api/recherche-globale.spec.ts
SPEC=docs/SPEC-recherche.md
SCHEMA=docs/SCHEMA.md
CONTRAT=docs/PROD_MIGRATIONS.md
REGISTRE=docs/INCONSISTENCY_REPORT.md

# `INC-403` (docs/SPEC-test-harness.md §3.35) : la dégradation part de la définition VIVANTE — `recherche_globale` (renommée `global_search`) a été redéfinie par les `0109`, `0150`, `0168` et `0193`, et la `0068` rejouée  # fonctions-anglais: ancien nom (le nom de la fonction avant son renommage en `global_search`, cité en prose)
# échoue sur `cards.next_action` (déplacée aux rattachements par la `0108`). Deux captures : la fonction de recherche, et `app.search_query` (la découpe du terme, `CRM-159`), où vivent le suffixe `:*` et la conjonction.
OBJETS_SEARCH=("fonction:public.global_search(text,integer)")
OBJETS_REQUETE=("fonction:app.search_query(text)")

RAPIDE=false
for argument in "$@"; do
	case "$argument" in
		--rapide) RAPIDE=true ;;
		*) echo "ERREUR : option inconnue « $argument »." >&2; exit 2 ;;
	esac
done

controles=0
anomalies=0
TRAVAIL=$(mktemp -d)
base_degradee=false
CAPTURE_SEARCH="$TRAVAIL/vivant-search.sql"
CAPTURE_REQUETE="$TRAVAIL/vivant-requete.sql"
CAPTURE_EN_COURS=""

nettoyer() {
	local statut=$?
	trap - EXIT
	set +e
	# LA BASE EST RENDUE SANS CONDITION, et c'est le point le plus important de ce fichier : une
	# fonction laissée `SECURITY DEFINER` par un harnais interrompu serait une FUITE persistante,
	# invisible à `git diff` puisqu'elle ne vit que dans la base.
	if [ "$base_degradee" = true ] && [ -n "$CAPTURE_EN_COURS" ] && [ -f "$CAPTURE_EN_COURS" ]; then
		rendre_vivant "$CAPTURE_EN_COURS" >/dev/null 2>&1
		printf 'restauration de secours : la définition vivante capturée a été rendue.\n' >&2
	fi
	rm -rf -- "$TRAVAIL"
	exit "$statut"
}
trap nettoyer EXIT

ok()   { controles=$((controles + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { controles=$((controles + 1)); anomalies=$((anomalies + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }

psql_db() {
	docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 "$@"
}

mesurer() {
	local libelle=$1 requete=$2 attendu=$3 obtenu
	obtenu=$(psql_db -c "$requete" 2>/dev/null | tr -d '[:space:]')
	if [ "$obtenu" = "$attendu" ]; then
		ok "$libelle"
	else
		fail "$libelle — attendu « $attendu », mesuré « $obtenu »"
	fi
}

contient() {
	local libelle=$1 fichier=$2 motif=$3
	if grep -qF -- "$motif" "$fichier"; then
		ok "$libelle"
	else
		fail "$libelle — motif absent de $fichier"
	fi
}

suite_sql_verte() {
	scripts/run-sql-tests.sh "$SUITE_SQL" >"$TRAVAIL/pgtap.log" 2>&1
}

suite_api_verte() {
	npx playwright test --config=e2e/playwright.config.ts --project=api \
		"$(basename "$SUITE_API")" >"$TRAVAIL/api.log" 2>&1
}

# Dégrade la BASE — la migration est copiée, amputée, appliquée, la suite pgTAP rejouée, puis la
# migration d'origine est réappliquée. `psql` doit avoir ACCEPTÉ la copie dégradée : sans cette
# vérification, une dégradation refusée laisserait le produit intact et le harnais accuserait à tort
# sa propre suite d'être complaisante (leçon de la décision 503).
eprouver_base() {
	local nom=$1 avant=$2 apres=$3 capture=${4:-$CAPTURE_SEARCH}
	local -a objets
	if [ "$capture" = "$CAPTURE_REQUETE" ]; then objets=("${OBJETS_REQUETE[@]}"); else objets=("${OBJETS_SEARCH[@]}"); fi
	# La substitution porte sur la définition VIVANTE capturée (le motif y est cherché UNE fois) ; la base doit l'ACCEPTER, sans quoi le produit est intact et le harnais accuserait à tort sa propre suite.
	if ! degrader_vivant "$capture" "$avant" "$apres" >"$TRAVAIL/degradation.log" 2>&1; then
		fail "dégradation « $nom » IMPOSSIBLE sur la définition vivante : $(tr '\n' ' ' <"$TRAVAIL/degradation.log" | cut -c1-200)"
		return 0
	fi
	base_degradee=true
	CAPTURE_EN_COURS="$capture"
	if suite_sql_verte; then
		fail "COMPLAISANT — « $nom » retirée, la suite pgTAP reste VERTE"
	else
		ok "dégradation « $nom » : la suite pgTAP rougit, comme elle doit"
	fi
	# LA BASE EST RENDUE PAR LA CAPTURE, puis CONSTATÉE identique — jamais par le texte de la migration d'origine (INC-403).
	if rendre_vivant "$capture" >/dev/null 2>&1 && vivant_identique "$capture" "${objets[@]}"; then
		ok "après « $nom » : la définition est rendue IDENTIQUE à sa capture"
	else
		fail "après « $nom » : la base n'est PAS identique à sa capture — l'état dégradé survit au harnais"
	fi
	base_degradee=false
	CAPTURE_EN_COURS=""
}

echo
echo "Preuves de CRM-065 tranche 1 — la recherche globale en base"
echo

if [ ! -f .env ] || ! grep -q '^P2ENJOY_ENV_PROFILE=dev$' .env; then
	echo "ERREUR : ce harnais exige le profil local dev dans .env." >&2
	exit 1
fi
if [ "$(docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" 2>/dev/null || true)" != running ]; then
	echo "ERREUR : conteneur $DB_CONTAINER absent ou arrêté. Lancez ./runDev.sh." >&2
	exit 1
fi
if [ "$RAPIDE" = false ] && ! command -v npx >/dev/null 2>&1; then
	echo "ERREUR : npx introuvable. Exécutez « nvm use » puis relancez." >&2
	exit 1
fi

# `INC-400` (décision 1160, A3) : « le harnais n'a rien écrit » se constate CONTRE UN INSTANTANÉ pris à l'entrée, non contre des totaux figés — le seed a grandi quatre fois depuis ce harnais (`CRM-161`, `CRM-130`, `CRM-156`...).
instantane_du_seed() {
	psql_db -c "select (select count(*) from public.cards) || '/' || (select count(*) from public.cards where deleted_at is not null) || '/' || (select count(*) from public.contacts)
	  || '/' || (select count(*) from public.card_comments) || '/' || (select count(*) from public.mail_messages);"
}
SEED_A_L_ENTREE=$(instantane_du_seed)

# =================================================================================================
echo "1. Traçabilité — CLAUDE.md §5"
# =================================================================================================

contient "la migration cite son unité de backlog" "$MIGRATION" '@spec CRM-065'
contient "la migration cite sa spécification" "$MIGRATION" 'docs/SPEC-recherche.md'
contient "la suite pgTAP cite ce qu'elle vérifie" "$SUITE_SQL" '@verifies CRM-065'
contient "le contrat d'API cite ce qu'il vérifie" "$SUITE_API" '@verifies CRM-065'
contient "la spécification porte le contrat de la fonction" "$SPEC" \
	'## 6. `public.recherche_globale` — le contrat'  # fonctions-anglais: ancien nom (titre du chapitre de `docs/SPEC-recherche.md`, document historique)
contient "la spécification porte les quinze lignes du contrat" "$SPEC" \
	'### 6.7 Refus et cas limites — le contrat ligne à ligne'
contient "le schéma décrit la fonction" "$SCHEMA" '### 9 bis.9 ter'
contient "le contrat de déploiement porte la migration 68" "$CONTRAT" \
	'| 68 — `CRM-065` |'
contient "le registre porte l'écart de vocabulaire laissé inchangé" "$REGISTRE" 'INC-230'

# =================================================================================================
echo "2. Le vocabulaire — docs/SPEC-recherche.md §3"
# =================================================================================================

mesurer "l'extension unaccent est installée" \
	"select count(*) from pg_extension where extname = 'unaccent';" 1
mesurer "la configuration app.francais_sans_accent existe" \
	"select count(*) from pg_ts_config c join pg_namespace n on n.oid = c.cfgnamespace
	  where n.nspname = 'app' and c.cfgname = 'francais_sans_accent';" 1

# LA CONTRE-ÉPREUVE DU VOCABULAIRE, MESURÉE ICI AUSSI. Elle ne coûte rien et elle empêche la
# question « à quoi sert cette configuration ? » de se reposer un jour sans réponse.
mesurer "french seule NE TROUVE PAS « créance » sur « creance »" \
	"select to_tsvector('pg_catalog.french','créance') @@ plainto_tsquery('pg_catalog.french','creance');" f
mesurer "la configuration dérivée la trouve" \
	"select to_tsvector('app.francais_sans_accent','créance')
	     @@ plainto_tsquery('app.francais_sans_accent','creance');" t
mesurer "et dans l'autre sens" \
	"select to_tsvector('app.francais_sans_accent','creance')
	     @@ plainto_tsquery('app.francais_sans_accent','créance');" t

# `default_text_search_config` N'A PAS BOUGÉ (§3.3). La changer altérerait silencieusement tout
# appel à un argument de `to_tsvector` écrit ailleurs dans le produit — `cards.search_tsv` la
# nomme explicitement, mais rien ne garantit que le prochain le fera.
mesurer "default_text_search_config est resté au défaut" \
	"select current_setting('default_text_search_config');" pg_catalog.english

# =================================================================================================
echo "3. Les index, et ce qu'ils n'ont pas changé — §5"
# =================================================================================================

# `INC-400` : `CRM-111` T2.4.5 (0134) a RETIRÉ `cards_recherche_idx` avec `cards.next_action` ; les affaires sont servies par `cards_search_tsv_idx` (docs/SPEC-recherche.md §5, note de révision) — les cinq sont NOMMÉS.
mesurer "les cinq index GIN de la recherche existent, nommés" \
	"select count(*) from pg_class c
	   join pg_namespace n on n.oid = c.relnamespace
	   join pg_am am on am.oid = c.relam
	  where n.nspname = 'public' and c.relname in ('cards_search_tsv_idx','contacts_recherche_idx','organizations_recherche_idx','card_comments_recherche_idx','mail_messages_recherche_idx') and am.amname = 'gin';" 5

# LA TRANCHE N'AJOUTE AUCUNE COLONNE, ET LA SEULE QUI EXISTE EST CELLE DE `CRM-040` (§5.4, M12).
mesurer "aucune colonne tsvector neuve : seule cards.search_tsv existe" \
	"select coalesce(string_agg(table_name || '.' || column_name, ','), '')
	   from information_schema.columns
	  where table_schema = 'public'
	    and table_name in ('cards','contacts','organizations','card_comments','mail_messages')
	    and data_type = 'tsvector';" cards.search_tsv
mesurer "l'index de la recherche LOCALE de CRM-040 est intact" \
	"select count(*) from pg_indexes
	  where tablename = 'cards' and indexname = 'cards_search_tsv_idx';" 1

# =================================================================================================
echo "4. La forme de la fonction et ses privilèges — §6.3"
# =================================================================================================

mesurer "security invoker — jamais definer" \
	"select prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'global_search';" f
mesurer "stable — donc joignable en GET par PostgREST" \
	"select provolatile from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'global_search';" s
mesurer "search_path vide" \
	"select array_to_string(proconfig, ',') from pg_proc p
	   join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'global_search';" 'search_path=""'
mesurer "anon n'a PAS execute" \
	"select has_function_privilege('anon','public.global_search(text,integer)','EXECUTE');" f
mesurer "authenticated a execute" \
	"select has_function_privilege('authenticated','public.global_search(text,integer)','EXECUTE');" t
mesurer "service_role a execute" \
	"select has_function_privilege('service_role','public.global_search(text,integer)','EXECUTE');" t

# =================================================================================================
echo "5. Ce que la tranche n'a PAS touché — §7"
# =================================================================================================
# Une migration qui n'ouvre rien doit se PROUVER, pas s'affirmer. Les cinq politiques de lecture
# qu'elle traverse sont celles d'avant, et le compte de politiques de `public` n'a pas bougé du
# fait de cette tranche.

mesurer "les cinq politiques de lecture traversées sont intactes" \
	"select count(*) from pg_policies
	  where schemaname = 'public' and cmd = 'SELECT'
	    and policyname in ('cards_lecture','contacts_lecture_membre','organizations_lecture_membre',
	                       'card_comments_lecture','mail_messages_lecture');" 5
mesurer "aucune politique n'est née sur les cinq tables cherchées" \
	"select count(*) from pg_policies
	  where schemaname = 'public'
	    and tablename in ('cards','contacts','organizations','card_comments','mail_messages');" 16

# =================================================================================================
echo "6. Le comportement, sous les jetons simulés des trois profils — §6.7"
# =================================================================================================

sous() {
	local libelle=$1 profil=$2 requete=$3 attendu=$4
	mesurer "$libelle" \
		"set local role authenticated;
		 set local request.jwt.claims to '{\"sub\":\"5eed0000-0000-4000-8000-0000000000$profil\",\"role\":\"authenticated\"}';
		 $requete" "$attendu"
}

# `INC-400` : « audi » trouve TROIS affaires — une du seed de `CRM-130` s'y ajoute (« Couloirs — Orange Cyberdefense, audit ») ; le contrôle garde les deux « Audit… » d'origine et exige au moins deux résultats.
sous "l'administratrice trouve les deux affaires « Audit… » d'origine par le préfixe « audi » — et toute autre qu'elle lit" 11 \
	"select (count(*) filter (where title in ('Audit de performance — portail Meunier', 'Audit sécurité applicative')) = 2 and count(*) >= 2) from public.global_search('audi', 20);" t
sous "« refonte » traverse trois familles" 11 \
	"select count(distinct kind) from public.global_search('refonte', 20);" 3
sous "« elise » trouve « Élise Fabre », saisie sans accent" 11 \
	"select count(*) from public.global_search('elise', 20);" 1
sous "la conjonction refuse « audit zzzzz »" 11 \
	"select count(*) from public.global_search('audit zzzzz', 20);" 0
sous "les mots vides seuls rendent zéro" 11 \
	"select count(*) from public.global_search('le la de', 20);" 0
sous "la lectrice ne trouve PAS l'affaire fermée" 13 \
	"select count(*) from public.global_search('vitrine', 20);" 0
sous "la lectrice ne trouve PAS son commentaire" 13 \
	"select count(*) from public.global_search('gabarit', 20);" 0
sous "la lectrice ne trouve PAS le message non classé" 13 \
	"select count(*) from public.global_search('candidature', 20);" 0
# LA CONTRE-ÉPREUVE DES TROIS REFUS : sans elle, ils seraient également verts sur une fonction
# muette, un vocabulaire cassé ou un index absent.
# `INC-400` (docs/SPEC-test-harness.md §3.34, tranche A3) : « astreint » rend SIX lignes à la lectrice — cinq affaires et un commentaire : le seed a grandi (« Astreinte week-end — Transports Béranger »). La contre-épreuve garde sa propriété — la fonction n'est
# PAS muette pour elle : au moins cinq lignes lisibles, dont le commentaire — et non un total que le seed d'une autre unité change.
sous "et la lectrice trouve bien les lignes qu'elle a le droit de lire — au moins cinq, dont un commentaire" 13 \
	"select (count(*) >= 5 and count(*) filter (where kind = 'comment') >= 1) from public.global_search('astreint', 20);" t
# « vitrine » est porté par DEUX familles — l'affaire, et le message dont le corps la nomme —, et
# c'est ce qui en fait un bon témoin : une fonction qui aurait perdu une famille rendrait encore
# une ligne. Le compte est donc mesuré par famille, pas globalement.
sous "le business developer lit l'affaire ET le message classé de « vitrine »" 12 \
	"select count(*) filter (where kind = 'card')::text || '/' ||
	        count(*) filter (where kind = 'message')::text
	   from public.global_search('vitrine', 20);" 1/1
sous "et il ne lit pas le message non classé" 12 \
	"select count(*) from public.global_search('candidature', 20);" 0

# =================================================================================================
echo "7. Les suites, avant toute dégradation"
# =================================================================================================

if suite_sql_verte; then
	ok "la suite pgTAP est VERTE avant dégradation"
else
	fail "la suite pgTAP est ROUGE avant toute dégradation — rien ne peut être éprouvé ensuite"
fi

if [ "$RAPIDE" = false ]; then
	if suite_api_verte; then
		ok "le contrat d'API est VERT avant dégradation"
	else
		fail "le contrat d'API est ROUGE avant toute dégradation"
	fi
else
	echo "  (--rapide : le contrat d'API n'est pas exécuté)"
fi

# `INC-403` : LES DÉFINITIONS VIVANTES SONT CAPTURÉES AVANT LA PREMIÈRE DÉGRADATION. Si une capture échoue, rien n'est dégradé à l'aveugle.
if capturer_vivant "$CAPTURE_SEARCH" "${OBJETS_SEARCH[@]}" && capturer_vivant "$CAPTURE_REQUETE" "${OBJETS_REQUETE[@]}"; then
	ok "la définition vivante de la recherche et de la découpe du terme est capturée avant toute dégradation"
else
	fail "la capture de la définition vivante est IMPOSSIBLE — aucune dégradation de la base n'est tentée"
	exit 1
fi

# =================================================================================================
echo "8. Les dégradations — docs/SPEC-test-harness.md §7.2"
# =================================================================================================

# 1. LA FUITE. La fonction répond pour `postgres`, qui traverse toute la RLS.
# `INC-403` : les motifs sont la FORME VIVANTE (`pg_get_functiondef` n'écrit pas `SECURITY INVOKER`, défaut du langage — la dégradation POSE `SECURITY DEFINER`).
eprouver_base "security invoker devient definer" \
	"STABLE
 SET search_path TO ''" \
	"STABLE
 SECURITY DEFINER
 SET search_path TO ''"

# 2. LE PRIVILÈGE RENDU À L'ANONYME. `200 []` au lieu de `401`, et la porte rouverte en silence.
eprouver_base "anon retrouve execute" \
	'grant execute on function global_search(text,integer) to authenticated;' \
	'grant execute on function global_search(text,integer) to authenticated;
grant execute on function global_search(text,integer) to anon;'

# 3. LE VOCABULAIRE REMIS À `french`. La « simplification » que la contre-épreuve interdit.
# L'ANCRAGE DOIT ÊTRE UNIQUE, ET AUCUNE EXPRESSION SEULE NE L'EST : le §5.2 impose que la clause
# `where` et le calcul du rang portent la MÊME expression, mot pour mot, sans quoi l'index cesse
# d'être retenu. Le motif ci-dessous prend donc la fin de la clause `where` du contact — le
# `) @@ v_requete` qui la termine —, que le calcul du rang n'a pas.
# LA PREMIÈRE VERSION DE CETTE DÉGRADATION ÉTAIT INERTE, ET C'EST CE HARNAIS QUI L'A DIT. Elle ne
# remplaçait que le DERNIER des trois termes de la clause : les deux premiers gardaient le bon
# vocabulaire, « elise » continuait de trouver « Élise Fabre », et la suite pgTAP restait
# légitimement verte. Le harnais a rendu « COMPLAISANT », ce qui était le bon signal sur la
# mauvaise cible — la preuve n'était pas complaisante, la dégradation était fausse. Elle porte
# désormais sur la clause ENTIÈRE.
eprouver_base "le vocabulaire redevient french dans la requête du contact" \
	"	 where (
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.full_name, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.email, '')), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.role_title, '')), 'C')
		   ) @@ v_requete" \
	"	 where (
				setweight(to_tsvector('pg_catalog.french', coalesce(ct.full_name, '')), 'A') ||
				setweight(to_tsvector('pg_catalog.french', coalesce(ct.email, '')), 'B') ||
				setweight(to_tsvector('pg_catalog.french', coalesce(ct.role_title, '')), 'C')
		   ) @@ v_requete"

# 4. LE PRÉFIXE RETIRÉ. « audi » ne trouve plus rien avant le dernier caractère.
eprouver_base "le suffixe :* du préfixe disparaît" \
	"select coalesce(string_agg(mot || ':*', ' & '), '')" \
	"select coalesce(string_agg(mot, ' & '), '')" \
	"$CAPTURE_REQUETE"

# 5. LA CONJONCTION DEVIENT UNE UNION. La ligne cherchée se noie dès le deuxième mot.
eprouver_base "la conjonction devient une union" \
	"select coalesce(string_agg(mot || ':*', ' & '), '')" \
	"select coalesce(string_agg(mot || ':*', ' | '), '')" \
	"$CAPTURE_REQUETE"

# 6. LA BORNE DU SERVEUR DISPARAÎT. Un client demanderait alors ce qu'il veut.
eprouver_base "le plafond de 50 disparaît" \
	'v_limite := least(coalesce(p_limit, 0), 50);' \
	'v_limite := coalesce(p_limit, 0);'

# 7. LE COMMENTAIRE NE SUIT PLUS SON AFFAIRE À LA CORBEILLE. La palette offrirait une destination
#    morte — c'est la règle que la mesure M13 a imposée.
eprouver_base "le commentaire d'une affaire à la corbeille redevient trouvable" \
	'		   and not exists (
				select 1
				  from public.cards cx
				 where cx.id = cc.card_id
				   and cx.deleted_at is not null
		   )
' \
	''

# =================================================================================================
echo "9. Après restauration — la base est rendue, et c'est CONSTATÉ"
# =================================================================================================

mesurer "security invoker est rétabli" \
	"select prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace
	  where n.nspname = 'public' and p.proname = 'global_search';" f
mesurer "anon est de nouveau sans execute" \
	"select has_function_privilege('anon','public.global_search(text,integer)','EXECUTE');" f
mesurer "les cinq index sont de nouveau là" \
	"select count(*) from pg_class c
	   join pg_namespace n on n.oid = c.relnamespace
	   join pg_am am on am.oid = c.relam
	  where n.nspname = 'public' and c.relname in ('cards_search_tsv_idx','contacts_recherche_idx','organizations_recherche_idx','card_comments_recherche_idx','mail_messages_recherche_idx') and am.amname = 'gin';" 5

# `INC-403` : la restauration est CONSTATÉE contre les captures d'avant les dégradations — `recherche_globale` a été redéfinie quatre fois depuis la `0068`, que le rejeu d'origine faisait échouer.  # fonctions-anglais: ancien nom (le nom de la fonction avant son renommage en `global_search`, cité en prose)
if vivant_identique "$CAPTURE_SEARCH" "${OBJETS_SEARCH[@]}" && vivant_identique "$CAPTURE_REQUETE" "${OBJETS_REQUETE[@]}"; then
	ok "après restauration : global_search et app.search_query sont IDENTIQUES à leur capture d'avant les dégradations"
else
	fail "après restauration : une définition diffère de sa capture d'avant les dégradations"
fi

if suite_sql_verte; then
	ok "après restauration : la suite pgTAP est VERTE — la base est rendue"
else
	fail "après restauration : la suite pgTAP reste ROUGE, la base n'a PAS été rendue"
fi

if [ "$RAPIDE" = false ]; then
	if suite_api_verte; then
		ok "après restauration : le contrat d'API est VERT — la base est rendue"
	else
		fail "après restauration : le contrat d'API reste ROUGE, la base n'a PAS été rendue"
	fi
fi

# =================================================================================================
echo "10. Le seed est intact"
# =================================================================================================
# Le harnais ne devrait rien avoir écrit — la recherche est une lecture, et les dégradations ne
# touchent que des définitions. La vérification est faite plutôt que supposée : c'est le seul moyen
# de distinguer « je n'ai rien écrit » de « je ne l'ai pas regardé ».

# QUARANTE ET UNE, ET LA VALEUR A ÉTÉ PRISE SUR UNE BASE AU REPOS. Mesurée pendant qu'une autre
# série de harnais tournait, elle rend 42 : ces harnais posent et retirent leurs propres affaires.
# Un compteur relevé au milieu d'une série fige un état transitoire, pas le seed.
# `INC-400` : affaires / dont à la corbeille / contacts / commentaires / messages — l'instantané de l'entrée, jamais des totaux figés.
mesurer "le harnais n'a RIEN écrit : affaires, corbeille, contacts, commentaires et messages sont ceux de l'entrée ($SEED_A_L_ENTREE)" \
	"select (select count(*) from public.cards) || '/' || (select count(*) from public.cards where deleted_at is not null) || '/' || (select count(*) from public.contacts)
	  || '/' || (select count(*) from public.card_comments) || '/' || (select count(*) from public.mail_messages);" "$SEED_A_L_ENTREE"

echo
if [ "$anomalies" -eq 0 ]; then
	echo "Bilan : $controles contrôles, aucune anomalie."
	exit 0
fi
echo "Bilan : $controles contrôles, $anomalies anomalie(s)." >&2
exit 1
