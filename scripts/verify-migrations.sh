#!/usr/bin/env bash
# @verifies CRM-003 (docs/BACKLOG.md) — Definition of Done des migrations d'amorçage
# @verifies CRM-022 (docs/BACKLOG.md) — retour du contrat d'identité après l'amorçage
# @verifies CRM-064 (docs/BACKLOG.md) — INC-240, convergence du répertoire de migrations
# @verifies CRM-062 (docs/BACKLOG.md) — INC-239, les deux gardes de convergence du vocabulaire
# @verifies docs/SPEC-notifications.md §7.4.1 (le retrait d'une colonne porte sur le répertoire
#           entier, pas sur la seule dernière autorité de la fonction)
# @verifies docs/SPEC-relances.md §9.8.1 (toute migration qui converge `card_events_type_check`
#           porte les DEUX gardes d'INC-144, y compris la plus large de son époque)
# @verifies docs/SCHEMA.md §1 (identité et cloisonnement)
# @verifies docs/SPEC-permissions-rls.md §4 (politiques), §7 (preuves de refus n° 3 et 11)
# @verifies docs/PROD_MIGRATIONS.md §3 (migrations en attente)
# @verifies CRM-096 (docs/BACKLOG.md) — tranche T3 : l'adoption, puis un passage qui n'applique rien
#           (docs/DAT.md §3.2 bis ; docs/JOURNAL.md décision 616)
# @verifies CRM-111 (docs/BACKLOG.md) — tranche T1 bis : base neuve construite dans l'ordre, idempotence locale
#           de chaque fichier par le vrai runner (docs/DAT.md §3.2 révisé ; docs/SPEC-test-harness.md §3.6 ;
#           docs/JOURNAL.md décisions 675 et 682)
# @verifies INC-374 (docs/BACKLOG.md, « Arbitré les 2026-11-29 »), docs/SPEC-test-harness.md §3.24 — les copies à transaction
#           propre du rejeu doublé (§2.1) et le rejeu doublé des seize migrations réécrites, sans exemption nommée ;
#           docs/DAT.md §3.2 bis ; docs/JOURNAL.md décisions 1056, 1066 et 1070
# @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §6, §13 — tranche T4 : le profil naît de
#           la vraie connexion LeLabs ; plus aucun compte GoTrue ; tranche T6 (§7.5, décision 589) :
#           le trigger GoTrue retiré, et la mutation qui le visait retournée
#
# Rejoue les preuves exigées par la Definition of Done de `CRM-003` :
#
#   1. la suite pgTAP `supabase/tests/0001_identite_et_cloisonnement.test.sql` est verte ;
#   2. RÉVISÉ par `CRM-111` T1 bis (décision 682) : une base NEUVE se construit dans l'ordre, et chaque
#      fichier du répertoire se rejoue sans erreur ni effet sur l'état qu'il vient de produire — prouvé par
#      le vrai runner sur un répertoire doublé ; un passage de plus n'applique rien ;
#   3. le profil naît par le **véritable** chemin applicatif — révisé par `CRM-092` T4 : compte du
#      Keycloak de développement, attente, vraie connexion LeLabs ; profil constaté par PostgREST ;
#   4. le refus anonyme reste réel et le contrat CRM-022 est mesuré **hors interface** avec un vrai
#      jeton : profil propre lisible, nom normalisé, locale protégée, workspace non créable et
#      schéma `app` injoignable par l'API ;
#   5. le harnais est **non complaisant** : chaque mutation volontaire de la structure le fait
#      échouer.
#
# La pile de développement doit déjà tourner (`./runDev.sh`). L'étape 2 RECONSTRUIT la base de
# développement trois fois (`scripts/lib/reconstruction.sh`) et la laisse neuve et seedée. Toutes les
# mutations de l'étape 5 vivent dans une transaction annulée ; le compte de démonstration créé à
# l'étape 3 est supprimé en fin de parcours.
#
# Usage :
#   scripts/verify-migrations.sh
#   scripts/verify-migrations.sh --runner-seul    la seule section 0 (INC-318), sans base ni pile

set -euo pipefail

cd "$(dirname "$0")/.."

# @spec CRM-115 (docs/BACKLOG.md) tranche T4 — docs/SPEC-pile-par-session.md §3 : les fichiers de travail vivent dans le
# `P2ENJOY_TMP` de l'emplacement de la pile, jamais dans un `/tmp` que deux sessions partageraient.
# shellcheck source=scripts/lib/emplacement.sh
source scripts/lib/emplacement.sh
P2ENJOY_TMP=$(emplacement_tmp "${P2ENJOY_ENV_FILE:-.env}")
# shellcheck source=scripts/lib/reconstruction.sh
source scripts/lib/reconstruction.sh

# shellcheck source=scripts/lib/sso.sh
source scripts/lib/sso.sh
sso_env_charger .env

TEST_FILE=supabase/tests/0001_identite_et_cloisonnement.test.sql
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)
PREUVE_EMAIL="crm-003-preuve@exemple.test"

if [ ! -f .env ]; then
	echo "ERREUR : fichier .env absent. Lancez ./runDev.sh, qui l'amorce depuis .env.example." >&2
	exit 1
fi

env_value() {
	sed -n "s/^[[:space:]]*$1=//p" .env | tail -n 1 \
		| sed -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/"
}

require_env() {
	local value
	value=$(env_value "$1")
	if [ -z "$value" ]; then
		echo "ERREUR : variable '$1' absente ou vide dans .env." >&2
		exit 1
	fi
	printf '%s' "$value"
}

KONG_HTTP_PORT=$(require_env KONG_HTTP_PORT)
ANON_KEY=$(require_env ANON_KEY)
SERVICE_ROLE_KEY=$(require_env SERVICE_ROLE_KEY)
API="http://127.0.0.1:${KONG_HTTP_PORT}"

failures=0
checks=0

ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }

psql_db() { docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA "$@"; }

# `curl` sans `--fail` : le code de statut fait partie de ce qui est mesuré. Le corps et le code
# sont séparés par un marqueur, afin de ne dépendre d'aucun formatage de sortie.
http() {
	local method=$1 url=$2
	shift 2
	curl -s -o $P2ENJOY_TMP/p2enjoy-http-body -w '%{http_code}' -X "$method" "$url" "$@"
}
http_body() { cat $P2ENJOY_TMP/p2enjoy-http-body; }

decoder_jwt() {
	local charge
	charge=$(printf '%s' "$1" | cut -d. -f2 | tr '_-' '/+')
	case $(( ${#charge} % 4 )) in
		2) charge="${charge}==" ;;
		3) charge="${charge}=" ;;
	esac
	printf '%s' "$charge" | base64 -d 2>/dev/null
}

echo
echo "Preuves de CRM-003 — migrations d'amorçage"
echo

# --- 0. Le runner refuse une migration qui porte sa propre transaction (INC-318) --------------------

# @spec INC-318 (docs/BACKLOG.md « Correctif — INC-318 »), docs/DAT.md §3.2 bis — SANS BASE : le VRAI script du runner est joué avec un `psql` factice qui ne fait
# que noter qu'il a été appelé. Le garde porte sur TOUS les fichiers du passage, avant toute application : un fichier refusé ne laisse donc aucun appel à `psql`.
section_runner_transactions() {
	local travail runner psql_factice sortie code
	runner="$PWD/supabase/docker/migrations-runner/apply-migrations.sh"
	travail=$(mktemp -d)
	psql_factice="$travail/bin"
	mkdir -p "$psql_factice"
	printf '#!/bin/sh\necho appel >> "%s/appels"\nexit 0\n' "$travail" > "$psql_factice/psql"
	chmod +x "$psql_factice/psql"

	lancer() { # $1 : le répertoire de migrations ; rend le code, écrit la sortie dans $travail/sortie
		: > "$travail/appels"
		PATH="$psql_factice:$PATH" PGUSER=postgres APPLY_MIGRATIONS=true MIGRATIONS_DIR="$1" sh "$runner" >"$travail/sortie" 2>&1
	}

	# 1. Un NOUVEAU fichier avec begin; / commit; est refusé, nommé, et rien n'est appliqué.
	mkdir -p "$travail/neuf"
	printf 'create table public.zz_a(i int);\n' > "$travail/neuf/0001_ordinaire.sql"
	printf 'begin;\ncreate table public.zz_b(i int);\ncommit;\n' > "$travail/neuf/9999_transaction_propre.sql"
	code=0; lancer "$travail/neuf" || code=$?
	if [ "$code" -ne 0 ] && grep -q 'REFUS' "$travail/sortie" && grep -q '9999_transaction_propre.sql' "$travail/sortie" && [ ! -s "$travail/appels" ]; then
		ok "un nouveau fichier avec begin; / commit; est refusé, nommé, et rien n'est appliqué (aucun appel à psql)"
	else
		fail "le fichier 9999_transaction_propre.sql n'est pas refusé proprement (code $code) : $(tail -n 2 "$travail/sortie" | tr '\n' ' ')"
	fi

	# 2. Chaque forme de l'instruction : rollback;, start transaction;, begin transaction;, majuscules et retraits.
	local forme index=0
	for forme in 'rollback;' 'START TRANSACTION;' '   Begin Transaction ;' '	COMMIT;'; do
		index=$((index + 1))
		mkdir -p "$travail/forme$index"
		printf 'select 1;\n%s\n' "$forme" > "$travail/forme$index/9999_forme.sql"
		code=0; lancer "$travail/forme$index" || code=$?
		if [ "$code" -ne 0 ] && grep -q 'REFUS' "$travail/sortie" && [ ! -s "$travail/appels" ]; then
			ok "la forme « $(printf '%s' "$forme" | sed 's/^[[:space:]]*//') » est refusée"
		else
			fail "la forme « $forme » n'est pas refusée (code $code)"
		fi
	done

	# 3. Ce qui n'est PAS une transaction de premier niveau passe : un bloc PL/pgSQL (begin sans point-virgule, end;), un commentaire, une chaîne sur une ligne.
	mkdir -p "$travail/innocent"
	cat > "$travail/innocent/0001_innocent.sql" <<'SQL'
-- begin;  commit;  (un commentaire qui explique le mécanisme)
create or replace function public.zz_f() returns void language plpgsql as $$
begin
	perform 1;
end;
$$;
comment on function public.zz_f() is 'ne ferme pas de commit; sur sa ligne';
SQL
	code=0; lancer "$travail/innocent" || code=$?
	if [ "$code" -eq 0 ] && [ -s "$travail/appels" ]; then
		ok "un bloc PL/pgSQL (begin, end;), un commentaire et une chaîne ne sont pas pris pour une transaction"
	else
		fail "un fichier sans transaction de premier niveau est refusé à tort (code $code) : $(tail -n 2 "$travail/sortie" | tr '\n' ' ')"
	fi

	# 4. Un fichier de la liste fermée — inscrit, avec sa transaction propre — passe, comme avant.
	mkdir -p "$travail/liste"
	cp supabase/migrations/0034_lecture_track_transitive.sql supabase/migrations/0116_couleur_channels.sql "$travail/liste/"
	code=0; lancer "$travail/liste" || code=$?
	if [ "$code" -eq 0 ] && grep -Eiq '^[[:space:]]*begin;' "$travail/liste/0034_lecture_track_transitive.sql" && grep -q '2 fichier(s) appliqué(s)' "$travail/sortie"; then
		ok "0034 et 0116, de la liste fermée et porteurs de begin;, passent comme avant"
	else
		fail "un fichier de la liste fermée est refusé (code $code) : $(tail -n 2 "$travail/sortie" | tr '\n' ' ')"
	fi

	# 5. Le même contenu sous un NOM hors de la liste est refusé : la liste porte des noms, jamais un motif.
	mkdir -p "$travail/renomme"
	cp supabase/migrations/0034_lecture_track_transitive.sql "$travail/renomme/0999_lecture_track_transitive.sql"
	code=0; lancer "$travail/renomme" || code=$?
	if [ "$code" -ne 0 ] && grep -q 'REFUS' "$travail/sortie"; then
		ok "le contenu de 0034 sous un autre nom est refusé : la liste est fermée"
	else
		fail "un fichier hors de la liste mais de même contenu passe (code $code)"
	fi

	# 6. Le répertoire RÉEL passe tout entier : aucun fichier du dépôt n'est refusé à tort.
	nombre_reel=$(find supabase/migrations -maxdepth 1 -name '*.sql' | wc -l | tr -d ' ')
	code=0; lancer "$PWD/supabase/migrations" || code=$?
	if [ "$code" -eq 0 ] && grep -q "$nombre_reel fichier(s) appliqué(s) avec succès" "$travail/sortie"; then
		ok "les $nombre_reel migrations du dépôt passent le garde : seuls les onze fichiers de la liste portent une transaction propre"
	else
		fail "le répertoire réel est refusé (code $code) : $(grep REFUS "$travail/sortie" | head -n 1)"
	fi

	rm -rf "$travail"
}

echo "0. Le runner refuse une migration qui ouvre ou ferme sa propre transaction (INC-318)"
section_runner_transactions

if [ "${1:-}" = --runner-seul ]; then
	echo
	if [ "$failures" -eq 0 ]; then
		printf '\033[32m%s contrôles, aucune anomalie.\033[0m\n' "$checks"
		exit 0
	fi
	printf '\033[31m%s contrôles, %s anomalie(s).\033[0m\n' "$checks" "$failures"
	exit 1
fi

# --- 1. Suite pgTAP ----------------------------------------------------------------------------

echo "1. Suite pgTAP"

if ! docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" >/dev/null 2>&1; then
	echo "ERREUR : conteneur $DB_CONTAINER absent. Lancez ./runDev.sh." >&2
	exit 1
fi

tap_output=$(psql_db -v ON_ERROR_STOP=1 -f - < "$TEST_FILE" 2>&1 || true)
tap_ok=$(printf '%s\n' "$tap_output" | grep -cE '^ok ' || true)
tap_ko=$(printf '%s\n' "$tap_output" | grep -cE '^not ok ' || true)
tap_plan=$(printf '%s\n' "$tap_output" | grep -cE '^# Looks like you planned' || true)

if [ "$tap_ko" -eq 0 ] && [ "$tap_ok" -gt 0 ] && [ "$tap_plan" -eq 0 ]; then
	ok "$TEST_FILE : $tap_ok assertions, aucune anomalie"
else
	fail "$TEST_FILE : $tap_ok réussies, $tap_ko échouées, écart de plan=$tap_plan"
	printf '%s\n' "$tap_output" | grep -E '^(not ok|# )' | sed 's/^/        /'
fi

# --- 2. Une base neuve se construit dans l'ordre, et chaque fichier se rejoue sur son état -------------
# RÉVISÉ PAR `CRM-111` T1 bis (décision 682, INC-289 ; docs/SPEC-test-harness.md §3.6). Cette section
# réappliquait `0001` sur la base peuplée, puis prouvait l'ADOPTION du répertoire entier sur cette même base.
# Les deux preuves sont RETIRÉES, et leur motif reste écrit ici : l'adoption sur base peuplée est ROUGE depuis
# `0099` — MESURÉ le 2026-10-24, registre vidé puis runner relancé : code 3 sur `0089_plateforme.sql`,
# « cannot change return type of existing function » — et elle n'est plus un invariant (décision 675). Un
# fichier appliqué ne se corrige jamais (registre à empreintes) ; un retrait de colonne ou un changement de
# signature rend les fichiers antérieurs non rejouables sur l'état final.
#
# L'invariant éprouvé est désormais celui du `docs/DAT.md` §3.2 : une base NEUVE se construit en appliquant
# le répertoire dans l'ordre, et chaque fichier se rejoue sans erreur ni effet sur l'état qu'il vient de
# produire. Le VRAI runner reçoit un répertoire où chaque `NNNN_nom.sql` est suivi de sa copie à l'identique
# `NNNN_nom_rejeu.sql` — l'ordre des octets place la copie juste après l'original, avant `NNNN+1`. Trois
# reconstructions de la base de développement (`scripts/lib/reconstruction.sh`), une minute chacune au plus.

echo
echo "2. Base neuve dans l'ordre, et chaque fichier rejoué sur l'état qu'il produit (docs/DAT.md §3.2)"

# La structure que produisent les migrations : schémas `public` et `app`, compartiments et politiques du
# stockage, tâches planifiées. Une ligne par catégorie, chacune réduite à son empreinte — le détail n'est
# relu qu'en cas d'écart. MESURÉ le 2026-10-24, deux faux écarts écartés de l'empreinte : l'ORDRE des entrées
# d'une ACL change quand un `revoke` puis un `grant` la réécrivent à l'identique (`acl_triee` les trie), et la
# CADENCE d'une tâche `pg_cron` est un état d'exécution — amorcée à quelques secondes, chaque tâche se ramène
# elle-même à sa cadence nominale à son premier passage (`0018`, `0054`, `0060`) ; seuls son nom et sa
# commande sont de la structure.
REQUETE_EMPREINTE="
		create or replace function pg_temp.acl_triee(acl aclitem[]) returns text language sql as
			\$\$ select coalesce(array_to_string(array(select a::text from unnest(acl) a order by 1), ','), '') \$\$;
		with objets(categorie, t) as (
			select 'colonnes', n.nspname || '.' || c.relname || '.' || a.attname || ':' || format_type(a.atttypid, a.atttypmod)
			       || ':' || a.attnotnull || ':' || coalesce(pg_get_expr(d.adbin, d.adrelid), '')
			  from pg_attribute a join pg_class c on c.oid = a.attrelid join pg_namespace n on n.oid = c.relnamespace
			  left join pg_attrdef d on d.adrelid = a.attrelid and d.adnum = a.attnum
			 where n.nspname in ('public', 'app') and a.attnum > 0 and not a.attisdropped
			   and c.relname <> 'migrations_appliquees'
			union all
			select 'contraintes', conrelid::regclass || ':' || conname || ':' || pg_get_constraintdef(oid)
			  from pg_constraint where connamespace in ('public'::regnamespace, 'app'::regnamespace)
			union all
			select 'index', schemaname || '.' || indexname || ':' || indexdef from pg_indexes where schemaname in ('public', 'app')
			union all
			select 'politiques', schemaname || '.' || tablename || ':' || policyname || ':' || cmd || ':' || roles::text
			       || ':' || coalesce(qual, '') || ':' || coalesce(with_check, '')
			  from pg_policies where schemaname in ('public', 'app', 'storage')
			union all
			select 'privileges', n.nspname || '.' || c.relname || ':' || pg_temp.acl_triee(c.relacl) || ':' || c.relrowsecurity
			  from pg_class c join pg_namespace n on n.oid = c.relnamespace
			 where n.nspname in ('public', 'app') and c.relkind in ('r', 'v', 'm', 'S', 'p')
			union all
			select 'fonctions', p.oid::regprocedure::text || ':' || pg_get_function_result(p.oid) || ':' || p.provolatile::text
			       || ':' || p.prosecdef || ':' || pg_temp.acl_triee(p.proacl) || ':' || md5(p.prosrc)
			  from pg_proc p where p.pronamespace in ('public'::regnamespace, 'app'::regnamespace)
			union all
			select 'declencheurs', tgrelid::regclass || ':' || tgname || ':' || pg_get_triggerdef(oid)
			  from pg_trigger where not tgisinternal
			   and tgrelid in (select c.oid from pg_class c where c.relnamespace in ('public'::regnamespace, 'app'::regnamespace))
			union all
			select 'stockage', id || ':' || public || ':' || coalesce(file_size_limit::text, '') || ':' || coalesce(allowed_mime_types::text, '')
			  from storage.buckets
			union all
			select 'planification', jobname || ':' || md5(command) from cron.job
		)
		select categorie || ' ' || count(*) || ' ' || md5(string_agg(t, e'\n' order by t)) from objets group by categorie order by categorie;"
empreinte_structure() { psql_db -v ON_ERROR_STOP=1 -c "$REQUETE_EMPREINTE"; }
# La même empreinte, prise après une mutation posée dans une transaction annulée : la base n'en garde rien.
empreinte_mutee() { printf 'begin;\n%s\n%s\nrollback;\n' "$1" "$REQUETE_EMPREINTE" | psql_db -v ON_ERROR_STOP=1 -f -; }

DOUBLE=$(mktemp -d)
# INC-374 (docs/SPEC-test-harness.md §3.24) : le runner d'INC-318 refuse un fichier qui porte sa propre transaction (`begin;` / `commit;`) sauf s'il est NOMMÉ dans sa liste fermée — et la copie
# `NNNN_nom_rejeu.sql` d'un fichier de la liste a un autre nom. Elle est donc refusée avant même d'être jouée, et la section 2.1 était rouge depuis INC-318 sans rien prouver. La copie est
# l'original SANS ces instructions : le runner pose lui-même la transaction, et ce sont les MÊMES instructions qui sont rejouées. La liste est lue dans le runner, jamais recopiée ici.
LISTE_TRANSACTION_PROPRE=$(sed -n '/^MIGRATIONS_AVEC_TRANSACTION_PROPRE="/,/^"/p' supabase/docker/migrations-runner/apply-migrations.sh | grep '\.sql$')
copies_sans_transaction=0
for migration in supabase/migrations/*.sql; do
	cp "$migration" "$DOUBLE/"
	nom_migration=$(basename "$migration" .sql)
	if printf '%s\n' "$LISTE_TRANSACTION_PROPRE" | grep -qx "$nom_migration.sql"; then
		sed -E '/^[[:space:]]*(begin([[:space:]]+transaction)?|commit|start[[:space:]]+transaction|rollback)[[:space:]]*;/Id' "$migration" > "$DOUBLE/${nom_migration}_rejeu.sql"
		copies_sans_transaction=$((copies_sans_transaction + 1))
	else
		cp "$migration" "$DOUBLE/${nom_migration}_rejeu.sql"
	fi
done
if [ "$copies_sans_transaction" -gt 0 ] && [ "$copies_sans_transaction" -eq "$(printf '%s\n' "$LISTE_TRANSACTION_PROPRE" | wc -l)" ] \
	&& ! grep -Eiq '^[[:space:]]*(begin([[:space:]]+transaction)?|commit|start[[:space:]]+transaction|rollback)[[:space:]]*;' "$DOUBLE"/*_rejeu.sql
then
	ok "les $copies_sans_transaction copies des fichiers à transaction propre sont jouées sans ces instructions : le runner les accepte, ce sont les mêmes instructions"
else
	fail "les copies des fichiers à transaction propre ne sont pas toutes débarrassées de leurs instructions de transaction ($copies_sans_transaction) — le runner les refuserait"
fi
nombre_migrations=$(find supabase/migrations -maxdepth 1 -name '*.sql' | wc -l | tr -d ' ')

# INC-377 (docs/SPEC-test-harness.md §3.20 g) : la section 2.1 laisse « la pile à demi remontée et le registre sur DIR » ; un harnais qui dégrade la base la RESTAURE même quand il
# échoue. Ce piège rétablit la reconstruction ordinaire à toute sortie tant que la section 2.3 n'a pas joué la sienne — avant, le premier échec de 2.1 arrêtait le script (set -e) sans
# restauration, et les sous-harnais suivants de `verify-droits-fins.sh` mesuraient une base cassée.
trap 'reconstruire_base_dev >/dev/null 2>&1 || true' EXIT

# 2.1 Chaque fichier, rejoué aussitôt sur l'état qu'il vient de produire.
if reconstruire_base_dev --migrations "$DOUBLE" >$P2ENJOY_TMP/p2enjoy-runner-double.log 2>&1 \
	&& grep -q "$((2 * nombre_migrations)) fichier(s) appliqué(s) avec succès" $P2ENJOY_TMP/p2enjoy-runner-double.log
then
	ok "base neuve, répertoire doublé : le runner applique les $((2 * nombre_migrations)) fichiers en 0 — chaque migration se rejoue sur l'état qu'elle produit"
else
	fail "une migration ne se rejoue pas sur l'état qu'elle vient de produire (voir $P2ENJOY_TMP/p2enjoy-runner-double.log)"
	# INC-377 : `|| true` — un journal sans « application de » ni « ERROR » (un refus avant le runner) ne doit pas arrêter le script.
	{ grep -E 'application de|ERROR' $P2ENJOY_TMP/p2enjoy-runner-double.log || tail -3 $P2ENJOY_TMP/p2enjoy-runner-double.log; } | tail -3 | sed 's/^/        /' || true
fi
# INC-377 : si 2.1 a échoué, la base est à demi remontée et la lecture de l'empreinte échoue ; elle ne doit pas arrêter le script avant la reconstruction ordinaire de 2.3 (la comparaison plus bas dira l'écart).
empreinte_doublee=$(empreinte_structure 2>/dev/null || true)

# 2.2 Non-complaisance : une migration NON idempotente, doublée de même, doit arrêter le runner sur sa copie.
printf -- '-- sentinelle de verify-migrations.sh : crée une table sans « if not exists »\ncreate table public.sentinelle_rejeu (id int);\n' \
	> "$DOUBLE/9999_sentinelle_non_idempotente.sql"
cp "$DOUBLE/9999_sentinelle_non_idempotente.sql" "$DOUBLE/9999_sentinelle_non_idempotente_rejeu.sql"
if reconstruire_base_dev --migrations "$DOUBLE" >$P2ENJOY_TMP/p2enjoy-runner-sentinelle.log 2>&1; then
	fail "une migration non idempotente passe le répertoire doublé : la preuve 2.1 ne prouve rien"
elif grep -q "application de 9999_sentinelle_non_idempotente_rejeu.sql" $P2ENJOY_TMP/p2enjoy-runner-sentinelle.log \
	&& grep -q 'already exists' $P2ENJOY_TMP/p2enjoy-runner-sentinelle.log
then
	ok "non-complaisance : une migration non idempotente arrête le runner sur sa copie (« already exists »)"
else
	fail "la sentinelle échoue ailleurs que sur sa copie — contrôle non concluant"
	tail -3 $P2ENJOY_TMP/p2enjoy-runner-sentinelle.log | sed 's/^/        /'
fi
rm -rf "$DOUBLE"

# 2.3 Une base neuve, construite par le passage ordinaire du runner, puis seedée.
if reconstruire_base_dev >$P2ENJOY_TMP/p2enjoy-reconstruction.log 2>&1 \
	&& grep -q "adoption : rejeu complet de $nombre_migrations fichier(s)" <(docker logs "$(conteneur migrations-runner)" 2>&1) \
	&& [ "$(psql_db -c "select count(*) from app.migrations_appliquees where mode = 'adoption'")" = "$nombre_migrations" ]
then
	ok "base neuve : le runner construit les $nombre_migrations fichiers dans l'ordre, se termine en 0 et les inscrit"
else
	fail "la construction d'une base neuve échoue, ou n'inscrit pas chaque fichier"
	tail -5 $P2ENJOY_TMP/p2enjoy-reconstruction.log | sed 's/^/        /'
fi
# INC-377 : la reconstruction ordinaire de 2.3 a eu lieu (réussie ou non, son échec est nommé ci-dessus) : le piège de restauration a fait son office.
trap - EXIT

# 2.4 Les copies n'ont rien changé : la base doublée a exactement la structure de la base ordinaire.
empreinte_ordinaire=$(empreinte_structure)
if [ -n "$empreinte_ordinaire" ] && [ "$empreinte_doublee" = "$empreinte_ordinaire" ]; then
	ok "la structure de la base doublée égale celle de la base ordinaire ($(printf '%s\n' "$empreinte_ordinaire" | wc -l | tr -d ' ') catégories) : aucun rejeu n'a d'effet"
else
	fail "un rejeu modifie la structure : catégories divergentes"
	diff <(printf '%s\n' "$empreinte_doublee") <(printf '%s\n' "$empreinte_ordinaire") | sed 's/^/        /' || true
fi

# Contre-épreuve : l'égalité ne prouve rien si l'empreinte ne voit pas une vraie différence de structure.
for mutation in \
	"alter table public.tracks alter column name drop not null;" \
	"create or replace function app.set_updated_at() returns trigger language plpgsql as \$\$ begin return new; end; \$\$;" \
	"create policy sentinelle on public.tracks for select to anon using (true);"
do
	if [ "$(empreinte_mutee "$mutation")" != "$empreinte_ordinaire" ]; then
		ok "contre-épreuve : l'empreinte voit « ${mutation:0:60}… »"
	else
		fail "contre-épreuve : l'empreinte ne voit pas « ${mutation:0:60}… » — l'égalité 2.4 ne prouve rien"
	fi
done

# 2.5 Base à jour : un passage de plus n'applique rien.
if docker compose --env-file .env -f docker-compose.yml -f docker-compose.dev.yml \
	run --rm migrations-runner >$P2ENJOY_TMP/p2enjoy-runner-2.log 2>&1 \
	&& grep -q "; 0 à appliquer" $P2ENJOY_TMP/p2enjoy-runner-2.log
then
	ok "le passage suivant n'applique rien : le registre porte les $nombre_migrations fichiers"
else
	fail "le passage suivant applique encore quelque chose, ou échoue"
	tail -10 $P2ENJOY_TMP/p2enjoy-runner-2.log | sed 's/^/        /'
fi

# --- 3. Le profil par le véritable chemin applicatif — révisé par `CRM-092` T4 -------------------
# Aucune insertion directe dans `profiles` ici. Depuis `CRM-092`, un profil naît de la PREMIÈRE
# CONNEXION LeLabs d'une personne attendue (docs/SPEC-session-sso.md §6) : le compte naît dans le
# Keycloak de développement, par son API d'administration ; l'attente est inscrite dans un espace de
# preuve ; la vraie connexion la consomme et crée le profil. C'est le mécanisme que le produit
# emploie réellement (`CLAUDE.md` §8). Le trigger de GoTrue, lui, reste prouvé par la suite pgTAP
# jusqu'à son retrait (migration 0077, tranche T6).

echo
echo "3. Création de profil par la vraie connexion LeLabs (CRM-092)"

WS_PREUVE=c0030000-0000-4000-8000-00000000c003
# L'attente est ADMINISTRATRICE : la première appartenance d'un espace doit l'être, et la garde du
# dernier administrateur refuse toute autre (mesuré, INC-249).

nettoyer() {
	psql_db -c "delete from public.workspaces where id = '$WS_PREUVE';
	            delete from public.workspace_invitations where email = '$PREUVE_EMAIL';" >/dev/null 2>&1 || true
	local id
	id=${USER_ID:-$(sso_compte_id "$PREUVE_EMAIL" 2>/dev/null || true)}
	if [ -n "$id" ]; then
		psql_db -c "delete from public.profiles where id = '$id';" >/dev/null 2>&1 || true
		sso_compte_supprimer "$id" || true
	fi
}
trap nettoyer EXIT
# Ménage préalable : un compte de preuve resté d'une exécution interrompue est supprimé.
USER_ID=''
nettoyer

code=$(http POST "$API/rest/v1/workspaces" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	-H 'Content-Type: application/json' \
	-d "{\"id\":\"$WS_PREUVE\",\"name\":\"Preuve CRM-003\",\"slug\":\"preuve-crm003\"}")
code_attente=$(http POST "$API/rest/v1/workspace_invitations" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	-H 'Content-Type: application/json' \
	-d "{\"workspace_id\":\"$WS_PREUVE\",\"email\":\"$PREUVE_EMAIL\",\"role\":\"admin\"}")
USER_ID=$(sso_compte_jetable_creer "$PREUVE_EMAIL" 'Preuve' 'CRM-003' || true)

if [ "$code" = 201 ] && [ "$code_attente" = 201 ] && [ -n "$USER_ID" ]; then
	ok "compte créé dans le Keycloak de développement ($USER_ID), attendu par un espace de preuve"
else
	fail "préparation refusée : espace HTTP $code, attente HTTP $code_attente, compte « $USER_ID »"
fi

JETON=$(sso_jeton_interne "$API" "$ANON_KEY" "$PREUVE_EMAIL" 2>/dev/null || true)

code=$(http GET "$API/rest/v1/profiles?id=eq.$USER_ID&select=id,full_name,locale" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
nom=$(http_body | jq -r '.[0].full_name // empty')
langue=$(http_body | jq -r '.[0].locale // empty')

if [ -n "$JETON" ] && [ "$code" = 200 ] && [ "$nom" = "Preuve CRM-003" ] && [ "$langue" = "fr" ]; then
	ok "la première connexion crée le profil, avec le nom de LeLabs et la langue par défaut"
else
	fail "profil introuvable ou incorrect après la connexion (HTTP $code) : $(http_body | head -c 200)"
fi

# --- 4. Contrats d'identité, mesurés hors interface --------------------------------------------
# `docs/SPEC-permissions-rls.md` §7 : le refus anonyme reste zéro ligne. CRM-022 rend en revanche
# le profil propre lisible et ses seules colonnes éditables modifiables.

echo
echo "4. Refus anonyme et profil propre (contrat CRM-022)"

# 4.1 Anonyme — preuve de refus n° 11
for table in profiles workspaces workspace_members track_members channel_members; do
	code=$(http GET "$API/rest/v1/$table?select=*" -H "apikey: $ANON_KEY")
	corps=$(http_body)
	if [ "$code" = 200 ] && [ "$corps" = "[]" ]; then
		ok "anonyme sur $table : HTTP 200 et zéro ligne, pas une erreur"
	else
		fail "anonyme sur $table : HTTP $code, corps $(printf '%s' "$corps" | head -c 120)"
	fi
done

# 4.2 Compte authentifié réel — le jeton interne de la section 3, obtenu par la vraie connexion.
if [ -n "$JETON" ]; then
	role_jeton=$(decoder_jwt "$JETON" | jq -r '.role // empty')
	if [ "$role_jeton" = authenticated ]; then
		ok "connexion du compte de preuve : jeton interne authenticated obtenu"
	else
		fail "connexion obtenue avec un rôle JWT inattendu : « $role_jeton »"
	fi
else
	fail "connexion LeLabs du compte de preuve refusée"
fi

if [ -n "${JETON:-}" ]; then
	code=$(http GET "$API/rest/v1/profiles?select=id,full_name,locale&id=eq.$USER_ID" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON")
	corps=$(http_body)
	if [ "$code" = 200 ] && [ "$(printf '%s' "$corps" | jq -r '.[0].full_name // empty')" = "Preuve CRM-003" ]; then
		ok "compte authentifié : son propre profil est lisible, exactement comme CRM-022 le consent"
	else
		fail "profil propre illisible ou incorrect : HTTP $code, corps $(printf '%s' "$corps" | head -c 120)"
	fi

	code=$(http POST "$API/rest/v1/workspaces" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON" \
		-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
		-d '{"name":"Tentative","slug":"tentative-crm003"}')
	if [ "$code" != 201 ] && [ "$code" != 200 ]; then
		ok "compte authentifié : création de workspace refusée (HTTP $code)"
	else
		fail "une écriture a été acceptée alors qu'aucune politique ne l'autorise (HTTP $code)"
	fi

	code=$(http PATCH "$API/rest/v1/profiles?id=eq.$USER_ID" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON" \
		-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
		-d '{"full_name":"  Profil édité  "}')
	corps=$(http_body)
	if [ "$code" = 200 ] && [ "$(printf '%s' "$corps" | jq -r '.[0].full_name // empty')" = "Profil édité" ]; then
		ok "compte authentifié : son nom est modifié et normalisé par la base"
	else
		fail "modification du profil propre refusée ou non normalisée (HTTP $code) : $(printf '%s' "$corps" | head -c 120)"
	fi

	code=$(http PATCH "$API/rest/v1/profiles?id=eq.$USER_ID" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON" \
		-H 'Content-Type: application/json' \
		-d '{"locale":"en"}')
	code_lecture_locale=$(http GET "$API/rest/v1/profiles?id=eq.$USER_ID&select=locale" \
		-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
	locale_reelle=$(http_body | jq -r '.[0].locale // empty')
	if [ "$code" = 403 ] && [ "$code_lecture_locale" = 200 ] && [ "$locale_reelle" = fr ]; then
		ok "compte authentifié : locale reste protégée par le privilège de colonne (HTTP 403)"
	else
		fail "PATCH locale HTTP $code ; valeur réellement relue « $locale_reelle » (attendu : refus 403 et fr)"
	fi
fi

# 4.3 Le schéma `app` n'est pas exposé par PostgREST. RÉVISÉ par `CRM-092` T6 : la fonction visée,
# `app.handle_new_user`, est retirée par `0077` — un appel rendrait 404 qu'elle soit exposée ou non, et
# ne prouverait plus rien. `app.set_updated_at`, qui existe, porte la même preuve.
code=$(http POST "$API/rest/v1/rpc/set_updated_at" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
	-H 'Content-Type: application/json' -d '{}')
if [ "$code" -ge 400 ]; then
	ok 'le schéma app n'\''est pas joignable par l'\''API REST (HTTP '"$code"')'
else
	fail 'une fonction du schéma app est exposée par PostgREST (HTTP '"$code"')'
fi

# 4.4 Retrait du compte de preuve — révisé par `CRM-092` T4. Le compte est supprimé du Keycloak de
# développement et son profil retiré : depuis 0075, aucune cascade ne relie plus un profil à un
# compte, et c'est au geste qui retire une personne de retirer ses données.
id_retire=$USER_ID
nettoyer
USER_ID=''
code=$(http GET "$API/rest/v1/profiles?id=eq.$id_retire&select=id" \
	-H "apikey: $SERVICE_ROLE_KEY" -H "Authorization: Bearer $SERVICE_ROLE_KEY")
if [ "$code" = 200 ] && [ "$(http_body)" = "[]" ] && [ -z "$(sso_compte_id "$PREUVE_EMAIL")" ]; then
	ok "le compte de preuve et son profil sont retirés"
else
	fail "retrait incomplet : profil relu HTTP $code $(http_body | head -c 120)"
fi

# --- 5. Non-complaisance du harnais ------------------------------------------------------------
# Chaque mutation est injectée **dans la transaction de la suite pgTAP**, qui se termine par un
# `rollback` : la base n'en conserve rien. Le fichier de test est réutilisé tel quel, sa première
# ligne `begin;` étant remplacée par `begin;` suivi de la mutation.

echo
echo "5. Non-complaisance : chaque mutation doit faire échouer la suite"

suite_mutee() {
	local mutation=$1
	{
		printf 'begin;\n%s\n' "$mutation"
		awk 'f { print } /^begin;$/ { f = 1 }' "$TEST_FILE"
	} | psql_db -f - 2>&1 || true
}

verifier_mutation() {
	local libelle=$1 mutation=$2 sortie ko erreurs

	# La mutation est d'abord appliquée seule, dans une transaction annulée, avec arrêt à la
	# première erreur : une mutation qui ne s'applique pas ferait échouer la suite pour la
	# mauvaise raison, et la non-complaisance serait constatée à tort.
	if ! printf 'begin;\n%s\nrollback;\n' "$mutation" \
		| psql_db -v ON_ERROR_STOP=1 -f - >$P2ENJOY_TMP/p2enjoy-mutation.log 2>&1
	then
		fail "$libelle : la mutation elle-même ne s'applique pas — contrôle non concluant"
		tail -3 $P2ENJOY_TMP/p2enjoy-mutation.log | sed 's/^/        /'
		return
	fi

	sortie=$(suite_mutee "$mutation")
	ko=$(printf '%s\n' "$sortie" | grep -cE '^not ok ' || true)
	erreurs=$(printf '%s\n' "$sortie" | grep -cE '^psql:.*ERROR' || true)

	if [ "$ko" -gt 0 ]; then
		ok "$libelle : $ko assertion(s) en échec, comme attendu"
	elif [ "$erreurs" -gt 0 ]; then
		ok "$libelle : la suite s'interrompt sur erreur ($erreurs), comme attendu"
	else
		fail "$libelle : la suite reste verte — elle ne prouve donc rien"
	fi
}

# RÉVISÉE par `CRM-092` T6 (décision 589) : la mutation retirait le trigger GoTrue, que `0077` retire
# désormais pour de bon — elle ne s'appliquerait plus. Le contrat éprouvé est l'inverse : un trigger
# reposé sur `auth.users` doit rougir la suite (`0001` prouve son absence).
verifier_mutation "trigger rétabli sur auth.users" \
	"create trigger on_auth_user_created after insert on auth.users
	   for each row execute function app.set_updated_at();"

verifier_mutation "RLS désactivée sur profiles" \
	"alter table public.profiles disable row level security;"

verifier_mutation "politique permissive ajoutée sur workspaces" \
	"create policy tst_permissive on public.workspaces for select to authenticated using (true);"

verifier_mutation "SELECT retiré à anon sur profiles" \
	"revoke select on public.profiles from anon;"

verifier_mutation "contrainte de rôle relâchée" \
	"alter table public.workspace_members drop constraint workspace_members_role_check;"

# RÉVISÉE par `CRM-092` (décisions 582 et 587) : la mutation retirait une clé `profiles.id →
# auth.users` que la migration 0075 a supprimée — un profil naît désormais d'un `sub` LeLabs, sans
# ligne dans `auth.users`. Elle ne s'appliquait donc plus. Le contrat éprouvé est l'inverse : la clé
# ne doit PAS revenir, et la suite doit rougir si elle revient.
verifier_mutation "clé profiles → auth.users rétablie" \
	"alter table public.profiles add constraint profiles_id_fkey
	   foreign key (id) references auth.users (id) on delete cascade not valid;"

# --- 6. Convergence du répertoire : aucune migration ne cite une colonne supprimée --------------
# @verifies CRM-064 (docs/BACKLOG.md) — INC-240
# @verifies docs/SPEC-notifications.md §7.4.1 (le retrait porte sur le répertoire entier)
#
# CE CONTRÔLE EXISTE PARCE QU'AUCUN AUTRE NE POUVAIT TROUVER LE DÉFAUT, et c'est le point.
# `supabase/tests/0061_mentions_commentaires.test.sql` §7.4 vérifie déjà que le trigger final ne
# LIT plus `new.mentions` — mais il lit `pg_proc` APRÈS le rejeu complet, là où la dernière
# écriture a déjà gagné. Il est resté vert pendant que `0021` et `0035` citaient la colonne
# supprimée (INC-240). Ce contrôle-ci lit les FICHIERS, et c'est la seule façon de le voir.
#
# LA RÈGLE MESURÉE, ET ELLE EST GÉNÉRALE : une migration ne référence jamais, dans le corps d'un
# trigger, une colonne qu'une migration du répertoire supprime. Le répertoire n'est pas rejoué que
# complet — un harnais rejoue une migration isolée pour éprouver sa convergence, et `CRM-087`
# rejoue le répertoire intégral en production, une transaction par fichier, avec la possibilité
# mesurée de s'arrêter en chemin (INC-239). Une définition périmée reposée sur une base à jour sort
# alors en 42703.
#
# La liste des colonnes est MESURÉE sur le répertoire à chaque exécution, jamais codée en dur : une
# suppression future est couverte le jour où elle est écrite. `new.<col>` et `old.<col>` désignent
# sans ambiguïté une référence de colonne PL/pgSQL — le mot seul, lui, subsiste légitimement dans
# les commentaires qui expliquent le retrait, et les lignes de commentaire sont donc écartées.

echo
echo "6. Convergence du répertoire : aucune migration ne cite une colonne supprimée"

MIGRATIONS_DIR=supabase/migrations

# Retire les commentaires de ligne SQL avant toute recherche : le motif du retrait est écrit en
# commentaire dans 0015, 0021, 0035 et 0063, et il DOIT y rester.
sans_commentaires() { sed -E 's/--.*$//' "$1"; }

colonnes_supprimees() {
	grep -rhoiE 'alter table[[:space:]]+[a-z_.]+[[:space:]]+drop column[[:space:]]+(if exists[[:space:]]+)?[a-z_]+' \
		"$1"/*.sql 2>/dev/null \
		| sed -E 's/.*[[:space:]]drop column[[:space:]]+(if exists[[:space:]]+)?//I' \
		| sort -u
}

# Rend les occurrences `fichier:ligne:texte` fautives, ou rien. Prend le répertoire en argument
# afin d'être éprouvé plus bas sur une copie volontairement mutée.
references_colonnes_supprimees() {
	local repertoire=$1 colonne fichier
	for colonne in $(colonnes_supprimees "$repertoire"); do
		for fichier in "$repertoire"/*.sql; do
			# `|| true` : l'absence de correspondance est le cas NOMINAL, et `grep` la signale
			# par un statut 1 que `set -e` prendrait pour une panne du harnais.
			sans_commentaires "$fichier" \
				| { grep -nE "\b(new|old)\.${colonne}\b" || true; } \
				| sed "s|^|${fichier}:|"
		done
	done
	return 0
}

colonnes=$(colonnes_supprimees "$MIGRATIONS_DIR" | tr '\n' ' ')
fautives=$(references_colonnes_supprimees "$MIGRATIONS_DIR")

if [ -z "$colonnes" ]; then
	fail "aucune colonne supprimée recensée : le contrôle ne mesure rien"
elif [ -z "$fautives" ]; then
	ok "aucune migration ne référence une colonne supprimée (colonnes recensées : ${colonnes% })"
else
	fail "des migrations référencent une colonne supprimée par le répertoire"
	printf '%s\n' "$fautives" | sed 's/^/        /'
fi

# NON-COMPLAISANCE, ÉPROUVÉE DANS LES DEUX SENS. Le contrôle ci-dessus est vert ; s'il l'était
# aussi sur un répertoire fautif, il ne prouverait rien.
#
# Les deux éprouves portent sur un répertoire MINIMAL et non sur une copie du vrai : une copie
# hériterait des occurrences réelles, et le second sens ne mesurerait alors plus rien. Ce
# répertoire ne porte que la migration qui SUPPRIME la colonne — c'est elle qui alimente le
# recensement — et une sonde dont on fait varier la seule forme.
repertoire_mute=$(mktemp -d)
printf 'alter table public.card_comments drop column if exists mentions;\n' \
	> "$repertoire_mute/0001_sonde_drop.sql"

# Sens 1 : la forme EXACTE du défaut d'INC-240 — une porte étroite qui compare la colonne
# supprimée. Le contrôle doit la trouver.
{
	printf 'create or replace function app.sonde_inc_240()\nreturns trigger language plpgsql as $$\nbegin\n'
	printf '\tif new.mentions is not distinct from old.mentions then\n\t\treturn new;\n\tend if;\n'
	printf '\treturn new;\nend;\n$$;\n'
} > "$repertoire_mute/9999_sonde_inc_240.sql"

if [ -n "$(references_colonnes_supprimees "$repertoire_mute")" ]; then
	ok "le contrôle rougit sur un répertoire fautif — il n'est pas complaisant"
else
	fail "le contrôle reste vert sur un répertoire fautif — il ne prouve rien"
fi

# Sens 2 : le mot en COMMENTAIRE ne doit pas suffire à faire rougir, sans quoi le motif du retrait
# ne pourrait plus être écrit là où il DOIT l'être — 0015, 0021, 0035 et 0063 le portent tous.
printf -- '-- and new.mentions is not distinct from old.mentions\n' \
	> "$repertoire_mute/9999_sonde_inc_240.sql"

if [ -z "$(references_colonnes_supprimees "$repertoire_mute")" ]; then
	ok "le mot en commentaire ne fait pas rougir — le motif du retrait reste écrivable"
else
	fail "une occurrence en commentaire fait rougir : le contrôle interdirait d'expliquer le retrait"
fi

rm -rf "$repertoire_mute"

echo
echo "7. Convergence du répertoire : toute migration qui converge le vocabulaire porte les DEUX gardes"

# POURQUOI CE CONTRÔLE EXISTE, ET POURQUOI IL LIT LES FICHIERS — INC-239, docs/SPEC-relances.md
# §9.8.1.
#
# Neuf migrations réécrivent `card_events_type_check`. Chacune porte DEUX gardes (INC-144) : la
# première regarde la CONTRAINTE et ne fait rien si elle cite déjà la valeur ajoutée ; la seconde
# regarde les LIGNES et interdit de converger si l'une d'elles porte un type que cette migration ne
# connaît pas. Sans la seconde, une migration RÉTRÉCIT le vocabulaire dès que la contrainte a été
# ramenée à un état antérieur — ce que produit tout harnais qui la dégrade puis la restaure en
# rejouant une migration antérieure —, les lignes postérieures la violent, et le
# `migrations-runner` s'arrête au milieu du répertoire.
#
# L'omission a coûté DEUX incidents, sur deux migrations différentes : INC-210 sur la `0044` le
# 2026-08-25, INC-239 sur la `0054` le 2026-08-29. Les deux fois, la migration fautive était celle
# qui posait « le vocabulaire le plus large du dépôt » et se croyait dispensée. *Être la plus large*
# est un état DATÉ, que la migration suivante défait.
#
# AUCUNE PREUVE LISANT LA BASE NE PEUT TROUVER CE DÉFAUT sur un rejeu complet : la dernière autorité
# gagne, et le schéma final est correct des deux côtés de la correction. Le contrôle lit donc les
# FICHIERS. La liste des migrations concernées est MESURÉE sur le répertoire à chaque exécution et
# jamais codée en dur, de sorte qu'une migration future qui oublierait la garde rougisse d'elle-même.

# Rend les migrations du répertoire qui convergent le vocabulaire SANS porter la garde sur les
# lignes, ou rien. Prend le répertoire en argument afin d'être éprouvé plus bas sur un répertoire
# minimal volontairement muté.
#
# « Converger le vocabulaire » se reconnaît, commentaires retirés, à la citation du nom de la
# contrainte accompagnée d'une pose — `add constraint` — ou d'un appel à l'une des fonctions
# `converger_contrainte` des migrations 17 et 20. Une simple mention en commentaire ne compte donc
# pas : la `0059` en porte une, et elle DOIT pouvoir la porter.
#
# La garde sur les lignes se reconnaît à sa forme, la même dans les neuf migrations : une lecture de
# `public.card_events` filtrée par `type <> all (array[…])`.
migrations_sans_garde_lignes() {
	local repertoire=$1 fichier texte
	for fichier in "$repertoire"/*.sql; do
		texte=$(sans_commentaires "$fichier")
		printf '%s' "$texte" | grep -q 'card_events_type_check' || continue
		printf '%s' "$texte" | grep -qE 'add constraint|converger_contrainte' || continue
		printf '%s' "$texte" | grep -q 'public.card_events' \
			&& printf '%s' "$texte" | grep -q 'type <> all' && continue
		printf '%s\n' "$fichier"
	done
	return 0
}

convergentes=$(
	for f in "$MIGRATIONS_DIR"/*.sql; do
		t=$(sans_commentaires "$f")
		printf '%s' "$t" | grep -q 'card_events_type_check' || continue
		printf '%s' "$t" | grep -qE 'add constraint|converger_contrainte' || continue
		basename "$f"
	done | tr '\n' ' '
)
sans_garde=$(migrations_sans_garde_lignes "$MIGRATIONS_DIR")

if [ -z "$convergentes" ]; then
	fail "aucune migration convergente recensée : le contrôle ne mesure rien"
elif [ -z "$sans_garde" ]; then
	ok "les migrations convergentes portent toutes la garde sur les lignes (${convergentes% })"
else
	fail "des migrations convergent le vocabulaire sans garder les lignes — INC-239"
	printf '%s\n' "$sans_garde" | sed 's/^/        /'
fi

# NON-COMPLAISANCE, ÉPROUVÉE DANS LES DEUX SENS, sur un répertoire MINIMAL : une copie du vrai
# hériterait de ses gardes, et le premier sens ne mesurerait plus rien.
repertoire_mute=$(mktemp -d)

# Sens 1 : la forme EXACTE du défaut d'INC-239 — une convergence gardée sur la seule contrainte. Le
# contrôle doit la trouver.
{
	printf 'do $$\nbegin\n\tif not exists (\n'
	printf '\t\tselect 1 from pg_constraint\n'
	printf "\t\t where conname = 'card_events_type_check'\n"
	printf "\t\t   and pg_get_constraintdef(oid) like '%%sonde%%'\n"
	printf '\t) then\n'
	printf '\t\talter table public.card_events add constraint card_events_type_check\n'
	printf "\t\t\tcheck (type = any (array['created', 'sonde']));\n"
	printf '\tend if;\nend;\n$$;\n'
} > "$repertoire_mute/0001_sonde_inc_239.sql"

if [ -n "$(migrations_sans_garde_lignes "$repertoire_mute")" ]; then
	ok "le contrôle rougit sur une convergence non gardée — il n'est pas complaisant"
else
	fail "le contrôle reste vert sur une convergence non gardée — il ne prouve rien"
fi

# Sens 2 : la même migration MUNIE de sa seconde garde ne doit pas rougir, sans quoi le contrôle
# condamnerait la forme même qu'il exige.
{
	printf 'do $$\nbegin\n\tif not exists (\n'
	printf '\t\tselect 1 from pg_constraint\n'
	printf "\t\t where conname = 'card_events_type_check'\n"
	printf "\t\t   and pg_get_constraintdef(oid) like '%%sonde%%'\n"
	printf '\t) and not exists (\n'
	printf '\t\tselect 1 from public.card_events\n'
	printf "\t\t where type <> all (array['created', 'sonde'])\n"
	printf '\t) then\n'
	printf '\t\talter table public.card_events add constraint card_events_type_check\n'
	printf "\t\t\tcheck (type = any (array['created', 'sonde']));\n"
	printf '\tend if;\nend;\n$$;\n'
} > "$repertoire_mute/0001_sonde_inc_239.sql"

if [ -z "$(migrations_sans_garde_lignes "$repertoire_mute")" ]; then
	ok "la convergence munie de sa seconde garde ne fait pas rougir — la forme exigée est acceptée"
else
	fail "la forme exigée fait rougir : le contrôle se contredit lui-même"
fi

# Sens 3 : une simple MENTION du nom de la contrainte en commentaire ne doit pas suffire à ranger un
# fichier parmi les convergentes, sans quoi la `0059` — qui explique le mécanisme sans y toucher —
# rougirait pour avoir été documentée.
printf -- '-- card_events_type_check est reecrite par la migration 70, pas ici.\n' \
	> "$repertoire_mute/0001_sonde_inc_239.sql"

if [ -z "$(migrations_sans_garde_lignes "$repertoire_mute")" ]; then
	ok "une mention en commentaire ne compte pas — le mécanisme reste explicable"
else
	fail "une mention en commentaire fait rougir : le contrôle interdirait d'expliquer le mécanisme"
fi

rm -rf "$repertoire_mute"

# --- Bilan -------------------------------------------------------------------------------------

echo
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%s contrôles, aucune anomalie.\033[0m\n' "$checks"
	exit 0
fi

printf '\033[31m%s contrôles, %s anomalie(s).\033[0m\n' "$checks" "$failures"
exit 1
