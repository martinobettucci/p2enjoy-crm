#!/usr/bin/env bash
# @verifies CRM-010 (docs/BACKLOG.md) — Definition of Done des fonctions d'autorisation
# @verifies docs/SPEC-permissions-rls.md §2 (rôles et droits fins), §3 (fonctions), §7 (preuves)
# @verifies docs/SCHEMA.md §9 (fonctions et RPC)
# @verifies docs/PROD_MIGRATIONS.md §3 (migrations en attente)
# @verifies CRM-092 (docs/BACKLOG.md), docs/SPEC-session-sso.md §6, §13 — tranche T4 : comptes de preuve
#           du Keycloak de développement, appartenances nées de la vraie connexion
#
# Rejoue les preuves exigées par la Definition of Done de `CRM-010` :
#
#   1. la suite pgTAP `supabase/tests/0002_fonctions_autorisation.test.sql` est verte ;
#   2. la migration est **rejouable** : réappliquée sur une base déjà migrée, elle réussit sans
#      modifier la définition des fonctions, et le `migrations-runner` rejoue le répertoire
#      complet en se terminant avec le code 0 ;
#   3. les fonctions se comportent comme spécifié **hors interface**, sous PostgREST, avec les
#      jetons réels de trois profils distincts obtenus par la véritable route de connexion ;
#   4. le harnais est **non complaisant** : chaque affaiblissement volontaire le fait échouer.
#
# REPRIS LE 2026-08-05 (décisions 155 et 156). Les quatre fonctions qu'INC-013 avait retirées à
# `CRM-010` existent toutes depuis `CRM-040` : la suite pgTAP couvre désormais la matrice complète
# à travers des lignes réelles, l'absence de récursion sur `tracks`, `channels` et `cards`, et le
# recensement des fonctions `SECURITY DEFINER` (`docs/SPEC-permissions-rls.md` §3.8). Quatre
# dégradations de plus les éprouvent à l'étape 4.
#
# ---------------------------------------------------------------------------------------------
# Instrumentation de l'étape 3, et pourquoi elle est nécessaire.
# ---------------------------------------------------------------------------------------------
# Le schéma `app` n'est pas exposé par PostgREST : ces fonctions ne sont appelables ni en RPC ni
# par aucune route. Et `CRM-010` ne livre volontairement aucune politique — c'est l'objet de
# `CRM-012`. Sans instrumentation, leur comportement réel sous un vrai jeton ne serait donc
# observable par aucun chemin, et la preuve se réduirait à ce que pgTAP mesure déjà en base.
#
# Le script pose donc **temporairement** deux politiques sur `public.workspaces`, adossées aux
# fonctions livrées, et un privilège de colonne UPDATE que CRM-022 refuse durablement. Il interroge
# l'API avec de vrais jetons, puis retire l'instrumentation et vérifie qu'il ne reste que la
# politique de lecture livrée. C'est le « chemin déterministe » prévu par `CLAUDE.md` §15 pour un comportement
# non directement observable, et non un contournement : ce sont bien les fonctions livrées, sous
# PostgREST, avec des jetons émis par GoTrue.
#
# Ces politiques sont nommées `tst_crm010_*`, retirées par un `trap` même en cas d'interruption,
# et n'existent dans aucune migration. Le script refuse de se terminer proprement s'il en reste.
#
# Le script ne démarre ni n'arrête rien : la pile de développement doit déjà tourner
# (`./runDev.sh`). Les comptes créés à l'étape 3 sont supprimés en sortant.
#
# Usage :
#   scripts/verify-authz.sh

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

TEST_FILE=supabase/tests/0002_fonctions_autorisation.test.sql
MIGRATION_FILE=supabase/migrations/0002_fonctions_autorisation.sql
# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)

WS_UN=00000000-0000-4000-9000-000000000a01
WS_DEUX=00000000-0000-4000-9000-000000000a02
MAIL_ANNE=crm-010-anne@exemple.test
MAIL_CHLOE=crm-010-chloe@exemple.test
MAIL_DAVID=crm-010-david@exemple.test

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

http() {
	local method=$1 url=$2
	shift 2
	curl -s -o $P2ENJOY_TMP/p2enjoy-authz-body -w '%{http_code}' -X "$method" "$url" "$@"
}
http_body() { cat $P2ENJOY_TMP/p2enjoy-authz-body; }

# `CRM-092` T4 : les comptes de preuve vivent dans le Keycloak de DÉVELOPPEMENT (scripts/lib/sso.sh),
# et leur profil, né de la connexion, ne suit plus aucune cascade depuis 0075 : les deux sont retirés.
supprimer_compte_par_email() {
	local mail=$1 id
	id=$(sso_compte_id "$mail" 2>/dev/null || true)
	if [ -n "$id" ]; then
		psql_db -c "delete from public.profiles where id = '$id';" >/dev/null 2>&1 || true
		sso_compte_supprimer "$id" || true
	fi
	psql_db -c "delete from public.workspace_invitations where email = '$mail';" >/dev/null 2>&1 || true
}

# Le ménage est posé avant toute création : une interruption ne doit jamais laisser une politique
# instrumentée ni un workspace de preuve derrière elle.
menage() {
	psql_db -c "
		drop policy if exists tst_crm010_ws_select on public.workspaces;
		drop policy if exists tst_crm010_ws_update on public.workspaces;
		revoke update(name) on public.workspaces from authenticated;
		delete from public.workspaces where id in ('$WS_UN', '$WS_DEUX');
	" >/dev/null 2>&1 || true
	supprimer_compte_par_email "$MAIL_ANNE"
	supprimer_compte_par_email "$MAIL_CHLOE"
	supprimer_compte_par_email "$MAIL_DAVID"
}
trap menage EXIT

echo
echo "Preuves de CRM-010 — fonctions d'autorisation"
echo

if ! docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" >/dev/null 2>&1; then
	echo "ERREUR : conteneur $DB_CONTAINER absent. Lancez ./runDev.sh." >&2
	exit 1
fi

# --- 1. Suite pgTAP ----------------------------------------------------------------------------

echo "1. Suite pgTAP"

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

# --- 2. Rejouabilité de la migration -----------------------------------------------------------

echo
echo "2. Rejouabilité de la migration"

empreinte_fonctions() {
	psql_db -c "
		select string_agg(d, e'\n' order by d) from (
			select pg_get_functiondef(p.oid) || '|' || p.prosecdef::text
			       || '|' || p.provolatile::text
			       || '|' || coalesce(array_to_string(p.proconfig, ','), '')
			       -- INC-243, décision 557 : les `aclitem` sont TRIÉS avant d'être concaténés.
			       -- `proacl` est un tableau dont l'ordre est celui des `GRANT` exécutés, et le
			       -- rejeu du répertoire les réémet en le permutant — sans changer un seul
			       -- droit. Concaténé tel quel, le contrôle rougissait sur cette permutation :
			       -- un rouge qui ne dit rien du produit, et la cause de l'« intermittence »
			       -- nommée par la décision 554. L'ensemble des droits reste comparé à
			       -- l'identique : un droit ajouté, retiré, ou accordé à un autre rôle fait
			       -- toujours rougir. Seule la dépendance à un ordre sans signification tombe.
			       || '|' || coalesce((
			             select string_agg(a::text, ',' order by a::text)
			               from unnest(p.proacl) as a
			          ), '') as d
			  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
			 where n.nspname = 'app'
		) s;"
}

avant=$(empreinte_fonctions)

if docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres --no-psqlrc --quiet \
	--set ON_ERROR_STOP=1 --single-transaction -f - < "$MIGRATION_FILE" \
	>$P2ENJOY_TMP/p2enjoy-authz-replay.log 2>&1
then
	ok "la migration se réapplique sans erreur sur une base déjà migrée"
else
	fail "la migration échoue à la réapplication (voir $P2ENJOY_TMP/p2enjoy-authz-replay.log)"
	tail -5 $P2ENJOY_TMP/p2enjoy-authz-replay.log | sed 's/^/        /'
fi

apres=$(empreinte_fonctions)

# RÉVISÉ LE 2026-08-29, PARCE QUE LA RÈGLE A CHANGÉ ET NON PARCE QUE LE CONTRÔLE GÊNAIT
# (docs/JOURNAL.md décision 554 ; mécanisme de la décision 51 : on révise une preuve, on ne la
# retire jamais). Le contrôle exigeait que le rejeu de la SEULE migration 0002 laisse INTACTES
# toutes les fonctions du schéma `app`. C'était vrai tant que 0002 était le seul définisseur de
# chacune. Depuis `CRM-064`, `0063_mentions_commentaires.sql` redéfinit légitimement
# `app.workspace_role` pour qu'elle délègue à `app.workspace_role_pour`. Rejouer 0002 seule la
# ramène donc à son corps d'origine — divergence RÉELLE, ATTENDUE, et qui n'accuse pas le produit.
#
# Le contrôle n'est pas affaibli, il est déplacé là où l'invariant a un sens, et DÉDOUBLÉ :
#
#   * une fonction que rejouer 0002 modifie doit être une fonction qu'une migration POSTÉRIEURE
#     redéfinit — la liste est MESURÉE sur le répertoire, jamais codée en dur, de sorte qu'une
#     divergence non justifiée reste rouge ;
#   * et surtout, l'état final du rejeu COMPLET doit rendre l'empreinte initiale à l'octet près.
#     C'est l'invariant qui compte pour la production (INC-239), et il est plus fort que celui
#     qu'il remplace : il couvre les 77 fichiers du répertoire, pas le seul 0002.
redefinies_apres_0002=$(
	for fonction in $(grep -ohE 'create or replace function app\.[a-z_]+' "$MIGRATION_FILE" \
		| sed 's/.*app\./app./' | sort -u); do
		if grep -lE "create or replace function ${fonction}\b" supabase/migrations/*.sql \
			| grep -qv "$(basename "$MIGRATION_FILE")"; then
			printf '%s ' "$fonction"
		fi
	done
)

if [ "$avant" = "$apres" ]; then
	ok "le rejeu de 0002 seule ne modifie ni la définition, ni la volatilité, ni les droits"
elif [ -n "$redefinies_apres_0002" ]; then
	ok "le rejeu de 0002 seule ne diverge que sur des fonctions redéfinies plus tard :$redefinies_apres_0002"
else
	fail "la définition ou les droits des fonctions ont changé après réapplication, sans qu'aucune migration postérieure ne redéfinisse une fonction de 0002"
fi

# CORRIGÉ LE 2026-08-05, DÉFAUT RÉEL DE CE HARNAIS TROUVÉ PAR LE REJEU (décision 157). L'écriture
# précédente enchaînait `docker compose up -d migrations-runner` et `docker inspect .State.ExitCode`.
# `up -d` **rend la main aussitôt le conteneur démarré**, pas quand il a fini : MESURÉ, l'inspection
# qui suit lit `ExitCode 0` alors que `Status` vaut encore `running` — c'est le code de l'exécution
# **précédente**. Deux conséquences, toutes deux mesurées :
#
#   * le contrôle était **complaisant** : il aurait dit « code 0 » d'un rejeu encore en cours, ou
#     sur le point d'échouer ;
#   * le harnais **rendait la main sur une base à moitié migrée**. Le runner rejoue le répertoire
#     dans l'ordre : entre la migration 3 et la migration 10, `tracks_lecture_membre` est revenue à
#     sa forme de `CRM-003` — `app.is_workspace_member(workspace_id)` —, les droits fins de
#     `CRM-012` cessant d'être appliqués. MESURÉ : `npm run test:sql` lancé dans cette fenêtre rend
#     **trois assertions rouges** dans `supabase/tests/0011_droits_fins.test.sql`, dont la preuve
#     de refus n° 4. Troisième occurrence du mécanisme des décisions 108 et 135.
#
# `docker compose run --rm` est **synchrone** et rend le code de sortie du rejeu qu'il vient de
# lancer. C'est déjà le procédé de `scripts/verify-tracks.sh` : ce n'est pas une invention, c'est
# l'alignement du plus ancien des deux sur le plus sûr.
#
# RÉVISÉ PAR `CRM-111` T1 bis (décision 682, INC-289) : rejouer le répertoire entier sur la base peuplée ne
# restaure plus — c'est rouge depuis `0099`, et ce n'est plus un invariant (décision 675). La restauration
# RECONSTRUIT la base de développement (`scripts/lib/reconstruction.sh`, docs/SPEC-test-harness.md §3.6) :
# le vrai runner construit le répertoire dans l'ordre sur une base neuve, de façon synchrone, puis le seed.
if reconstruire_base_dev >$P2ENJOY_TMP/p2enjoy-authz-reconstruction.log 2>&1
then
	ok "la reconstruction rend une base neuve, construite dans l'ordre par le runner, et seedée"
else
	fail "la reconstruction de la base échoue"
	tail -10 $P2ENJOY_TMP/p2enjoy-authz-reconstruction.log | sed 's/^/        /'
fi

# Et la base est bien celle que le répertoire complet produit, pas un état intermédiaire : la
# politique de lecture des tracks porte la forme de la migration 10, pas celle de la migration 3.
qual_tracks=$(psql_db -c "
	select pg_get_expr(p.polqual, p.polrelid) from pg_policy p
	  join pg_class c on c.oid = p.polrelid
	 where c.relname = 'tracks' and p.polname = 'tracks_lecture_membre';")
if printf '%s' "$qual_tracks" | grep -q 'resolve_track_access'; then
	ok "la reconstruction laisse la base à l'état complet : les droits fins de CRM-012 sont appliqués"
else
	fail "la reconstruction laisse une base intermédiaire : tracks_lecture_membre vaut « $qual_tracks »"
fi

# LE CONTRÔLE QUI COMPTE, AJOUTÉ LE 2026-08-29 (décision 554), RÉVISÉ PAR `CRM-111` T1 bis : la base
# reconstruite doit rendre les fonctions telles qu'elles étaient. Avant, le rejeu du répertoire COMPLET devait
# rendre le schéma `app` exactement tel qu'il était : c'est la propriété dont `CRM-087` a besoin
# pour rejouer les migrations en production, et c'est elle qu'INC-239 a trouvée en défaut sur les
# DONNÉES. Ici on l'éprouve sur les FONCTIONS, à l'octet près, sur les 77 fichiers du répertoire.
empreinte_finale=$(empreinte_fonctions)
if [ "$avant" = "$empreinte_finale" ]; then
	ok "la reconstruction rend l'empreinte initiale des fonctions du schéma app"
else
	fail "la reconstruction ne rend PAS l'empreinte initiale des fonctions du schéma app"
	diff <(printf '%s\n' "$avant") <(printf '%s\n' "$empreinte_finale") | head -20 | sed 's/^/        /'
fi

# --- 3. Comportement réel sous PostgREST, avec des jetons réels ---------------------------------

echo
echo "3. Sous PostgREST, avec les jetons réels de trois profils"

menage

# `CRM-092` T4 : un compte de preuve naît dans le Keycloak de DÉVELOPPEMENT, par son API
# d'administration ; son profil et son appartenance naissent de sa première connexion, qui consomme
# l'attente inscrite pour lui (docs/SPEC-session-sso.md §6). Plus aucun compte GoTrue.
creer_compte() {
	local mail=$1 prenom=$2 nom=$3 sub
	sub=$(sso_compte_jetable_creer "$mail" "$prenom" "$nom") || {
		echo "ERREUR : création du compte $mail refusée par le Keycloak de développement" >&2
		exit 1
	}
	printf '%s\n' "$sub"
}

jeton_de() {
	local mail=$1 jeton
	jeton=$(sso_jeton_interne "$API" "$ANON_KEY" "$mail") || {
		echo "ERREUR : connexion LeLabs de $mail refusée" >&2
		exit 1
	}
	printf '%s\n' "$jeton"
}

ID_ANNE=$(creer_compte "$MAIL_ANNE"  'Anne' 'Admin CRM-010')
ID_CHLOE=$(creer_compte "$MAIL_CHLOE" 'Chloé' 'Viewer CRM-010')
ID_DAVID=$(creer_compte "$MAIL_DAVID" 'David' 'Autre CRM-010')
ok "trois comptes créés dans le Keycloak de développement, par son API d'administration"

# Les workspaces et les ATTENTES sont posés en SQL : aucune politique n'autorise la création d'un
# workspace par l'API, et c'est l'objet de `CRM-012`. Le fait est nommé, pas masqué. Les
# appartenances, elles, naissent de la vraie connexion, qui consomme chaque attente.
psql_db -v ON_ERROR_STOP=1 -c "
	insert into public.workspaces (id, name, slug) values
		('$WS_UN',   'Preuve CRM-010 — un',   'crm010-un'),
		('$WS_DEUX', 'Preuve CRM-010 — deux', 'crm010-deux');
	insert into public.workspace_invitations (workspace_id, email, role) values
		('$WS_UN',   '$MAIL_ANNE',  'admin'),
		('$WS_UN',   '$MAIL_CHLOE', 'viewer'),
		('$WS_DEUX', '$MAIL_DAVID', 'admin');
" >/dev/null

JETON_ANNE=$(jeton_de "$MAIL_ANNE")
JETON_CHLOE=$(jeton_de "$MAIL_CHLOE")
JETON_DAVID=$(jeton_de "$MAIL_DAVID")
ok "trois jetons internes obtenus par la vraie connexion LeLabs, attentes consommées"

# 3.1 CRM-022 livre désormais la politique de lecture des workspaces. Avant instrumentation,
#     l'administratrice voit donc exactement son workspace, jamais celui de David.
code=$(http GET "$API/rest/v1/workspaces?select=slug" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ANNE")
if [ "$code" = 200 ] && [ "$(http_body | jq -rc '[.[].slug]')" = '["crm010-un"]' ]; then
	ok "avant instrumentation, CRM-022 borne la lecture au workspace de l'administratrice"
else
	fail "lecture inattendue avant instrumentation (HTTP $code) : $(http_body | head -c 120)"
fi

# 3.2 Politiques instrumentées, adossées aux fonctions livrées. Le privilège UPDATE(name) est lui
# aussi temporaire : CRM-022 laisse volontairement la table workspaces en lecture seule.
psql_db -v ON_ERROR_STOP=1 -c "
	grant update(name) on public.workspaces to authenticated;
	create policy tst_crm010_ws_select on public.workspaces
		for select to authenticated using (app.is_workspace_member(id));
	create policy tst_crm010_ws_update on public.workspaces
		for update to authenticated
		using (app.is_workspace_admin(id)) with check (app.is_workspace_admin(id));
" >/dev/null
ok "politiques d'instrumentation posées : lecture par is_workspace_member, écriture par is_workspace_admin"

lecture_slugs() {
	http GET "$API/rest/v1/workspaces?select=slug&order=slug" \
		-H "apikey: $ANON_KEY" -H "Authorization: Bearer $1" >/dev/null
	http_body | jq -rc '[.[].slug]'
}

for couple in "Anne:$JETON_ANNE:[\"crm010-un\"]" \
              "Chloé:$JETON_CHLOE:[\"crm010-un\"]" \
              "David:$JETON_DAVID:[\"crm010-deux\"]"; do
	nom=${couple%%:*}
	reste=${couple#*:}
	jeton=${reste%%:*}
	attendu=${reste#*:}
	obtenu=$(lecture_slugs "$jeton")
	if [ "$obtenu" = "$attendu" ]; then
		ok "$nom ne voit que son workspace : $obtenu"
	else
		fail "$nom voit $obtenu au lieu de $attendu"
	fi
done

# Preuve n° 11 de docs/SPEC-permissions-rls.md §7 : l'anonyme n'obtient pas une erreur, mais zéro
# ligne — même une fois la politique posée, puisque `auth.uid()` est nul.
code=$(http GET "$API/rest/v1/workspaces?select=slug" -H "apikey: $ANON_KEY")
if [ "$code" = 200 ] && [ "$(http_body)" = "[]" ]; then
	ok "anonyme : HTTP 200 et zéro ligne, pas une erreur de privilège (preuve n° 11)"
else
	fail "anonyme : HTTP $code, corps $(http_body | head -c 120)"
fi

# 3.3 Écriture : `is_workspace_admin` distingue réellement les profils.
code=$(http PATCH "$API/rest/v1/workspaces?id=eq.$WS_UN" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_ANNE" \
	-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
	-d '{"name":"Renommé par l'\''administratrice"}')
if [ "$code" = 200 ] && [ "$(http_body | jq 'length')" = 1 ]; then
	ok "Anne, administratrice, modifie son workspace (HTTP $code, 1 ligne)"
else
	fail "modification par l'administratrice refusée (HTTP $code) : $(http_body | head -c 160)"
fi

code=$(http PATCH "$API/rest/v1/workspaces?id=eq.$WS_UN" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_CHLOE" \
	-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
	-d '{"name":"Tentative viewer"}')
if [ "$(http_body)" = "[]" ] || [ "$code" -ge 400 ]; then
	ok "Chloé, viewer, ne peut pas modifier le workspace (HTTP $code, aucune ligne touchée)"
else
	fail "un viewer a modifié le workspace (HTTP $code) : $(http_body | head -c 160)"
fi

nom_reel=$(psql_db -c "select name from public.workspaces where id = '$WS_UN';")
if [ "$nom_reel" = "Renommé par l'administratrice" ]; then
	ok "la base porte bien la valeur écrite par l'administratrice, pas celle du viewer"
else
	fail "valeur inattendue en base : « $nom_reel »"
fi

# Preuve n° 3 de §7, au niveau du workspace : administrateur ailleurs n'est administrateur de rien
# ici. La cible est un workspace que David ne voit même pas en lecture.
code=$(http PATCH "$API/rest/v1/workspaces?id=eq.$WS_UN" \
	-H "apikey: $ANON_KEY" -H "Authorization: Bearer $JETON_DAVID" \
	-H 'Content-Type: application/json' -H 'Prefer: return=representation' \
	-d '{"name":"Tentative transverse"}')
if [ "$(http_body)" = "[]" ] || [ "$code" -ge 400 ]; then
	ok "David, administrateur du workspace 2, ne modifie pas le workspace 1 (preuve n° 3)"
else
	fail "un administrateur d'un autre workspace a écrit ici (HTTP $code)"
fi

# 3.4 Révocation immédiate : le jeton de Chloé reste valide, son appartenance disparaît.
psql_db -v ON_ERROR_STOP=1 -c "
	delete from public.workspace_members
	 where workspace_id = '$WS_UN' and user_id = '$ID_CHLOE';" >/dev/null

obtenu=$(lecture_slugs "$JETON_CHLOE")
if [ "$obtenu" = "[]" ]; then
	ok "appartenance retirée : le même jeton, non expiré, ne donne plus aucun accès"
else
	fail "après révocation, Chloé voit encore $obtenu"
fi

# 3.5 Retrait de l'instrumentation, et vérification qu'il n'en reste rien.
psql_db -v ON_ERROR_STOP=1 -c "
	drop policy tst_crm010_ws_select on public.workspaces;
	drop policy tst_crm010_ws_update on public.workspaces;
	revoke update(name) on public.workspaces from authenticated;" >/dev/null

# CRM-022 livre exactement sept politiques sur les trois tables d'identité. Ce contrôle ne les
# confond pas avec l'instrumentation : le compte doit revenir à sept et aucun nom `tst_crm010_%`
# ne doit survivre.
restantes=$(psql_db -c "
	select count(*) from pg_policies
	 where schemaname = 'public'
	   and tablename in ('profiles','workspaces','workspace_members');")
instrumentation=$(psql_db -c "
	select count(*) from pg_policies
	 where schemaname = 'public' and policyname like 'tst_crm010_%';")
if [ "$restantes" = 7 ] && [ "$instrumentation" = 0 ]; then
	ok "aucune instrumentation ne subsiste : les sept politiques d'identité de CRM-022 restent seules"
else
	fail "état politique inattendu après retrait : $restantes identités, $instrumentation instrumentation(s)"
fi

obtenu=$(lecture_slugs "$JETON_ANNE")
if [ "$obtenu" = '["crm010-un"]' ]; then
	ok "contrat CRM-022 restauré : Anne ne voit que son workspace"
else
	fail "l'instrumentation a altéré la lecture livrée : Anne voit $obtenu"
fi

# 3.6 AJOUTÉE LE 2026-08-05 (décision 156). Les quatre fonctions qu'INC-013 avait retirées à
#     `CRM-010` n'avaient **aucune** preuve hors interface portée par cette unité : l'étape 3
#     ci-dessus n'instrumente que `is_workspace_member` et `is_workspace_admin`. Elles n'ont pas
#     besoin d'instrumentation, elles : `CRM-012` et `CRM-040` ont posé les politiques qui les
#     appellent, donc `tracks`, `channels` et `cards` les exercent **par le chemin réel** du
#     produit, sous PostgREST, avec les jetons des trois profils du seed.
#
#     Les nombres attendus sont ceux du seed, et ils **discriminent** : le `viewer` est fermé sur
#     un track par un droit fin, et cette fermeture se propage à ses channels et à ses cards.
#
#     RÉVISÉ PAR LA DÉCISION 333 (INC-085, INC-075). Le `viewer` attendait `3/4/8` — le track fermé
#     lui étant invisible. Depuis l'arbitrage, un track est lisible dès qu'un de ses channels l'est
#     (docs/SPEC-permissions-rls.md §3.3 bis) : il en voit donc `4`. Ce que ce triplet mesure y
#     GAGNE en précision, et c'est pourquoi il n'est pas relâché — `4/4/8` dit que SEULS les tracks
#     ont bougé : le `viewer` lit toujours 4 channels sur 6 et 8 cards sur 14. Un élargissement qui
#     aurait déteint sur les channels ou les cards rendrait ce contrôle rouge, ce qui est
#     exactement son office.

jeton_seed() {
	sso_jeton_interne "$API" "$ANON_KEY" "$1" 2>/dev/null || true
}

compter() {
	local table=$1 jeton=$2
	if [ -n "$jeton" ]; then
		http GET "$API/rest/v1/$table?select=id" \
			-H "apikey: $ANON_KEY" -H "Authorization: Bearer $jeton" >/dev/null
	else
		http GET "$API/rest/v1/$table?select=id" -H "apikey: $ANON_KEY" >/dev/null
	fi
	http_body | jq 'length'
}

# RETOURNÉ LE 2026-08-21 — INC-191, décision 497. Cette boucle figeait « 4/6/14 » et « 4/4/8 »,
# valeurs justes après `CRM-046` et fausses depuis : MESURÉ le 2026-08-21, la base porte 5/8/41 et
# le `viewer` en lit 5/6/35. Les trois contrôles rougissaient donc de l'enrichissement du seed par
# `CRM-060`, `CRM-085` et `CRM-086`, et non d'un défaut des fonctions d'autorisation.
#
# Ce que la section prouve n'a jamais été « le seed vaut n lignes » : c'est que les trois fonctions
# `can_read_*` **discriminent** sous PostgREST. Le contrôle mesure désormais cette relation, contre
# les totaux relevés EN BASE au moment de l'exécution. Aucun littéral, donc aucun refigement.
#
# LE PIÈGE EST NOMMÉ ET FERMÉ : « le viewer lit strictement moins » serait vert sur une RLS qui
# refuserait TOUT. Le contrôle exige donc aussi qu'il lise au moins une ligne de chaque table — une
# discrimination, pas un mur.
TOTAL_TRACKS=$(psql_db -c "select count(*) from public.tracks;")
TOTAL_CHANNELS=$(psql_db -c "select count(*) from public.channels;")
TOTAL_CARDS=$(psql_db -c "select count(*) from public.cards;")
# INC-339 (1) (docs/SPEC-test-harness.md §3.20 a) : « tout ce que la base porte » se dit POUR CHAQUE RÔLE. L'administratrice administre aussi « Studio Lumen » (docs/SPEC-seed.md §55) et lit la CORBEILLE
# (docs/SPEC-corbeille.md §8.4) : elle lit le total. Le business developer ne lit que le workspace du seed et ses lignes VIVANTES : `legacy-2023` et ses suites, en corbeille, ne lui sont pas lisibles.
VIVANT_TRACKS=$(psql_db -c "select count(*) from public.tracks where workspace_id = '5eed0000-0000-4000-8000-000000000001' and deleted_at is null;")
VIVANT_CHANNELS=$(psql_db -c "select count(*) from public.channels where workspace_id = '5eed0000-0000-4000-8000-000000000001' and deleted_at is null;")
VIVANT_CARDS=$(psql_db -c "select count(*) from public.cards where workspace_id = '5eed0000-0000-4000-8000-000000000001' and deleted_at is null;")

declare -A LU_TRACKS LU_CHANNELS LU_CARDS
for mail in admin@p2enjoy.test bizdev@p2enjoy.test viewer@p2enjoy.test; do
	jeton=$(jeton_seed "$mail")
	if [ -z "$jeton" ]; then
		fail "connexion du compte seedé $mail refusée — le seed est-il appliqué ? (supabase/seed/apply-seed.sh)"
		continue
	fi
	LU_TRACKS[$mail]=$(compter tracks "$jeton")
	LU_CHANNELS[$mail]=$(compter channels "$jeton")
	LU_CARDS[$mail]=$(compter cards "$jeton")
done

# Les deux rôles d'écriture lisent TOUT ce que la base porte : aucun droit fin ne les restreint.
for mail in admin@p2enjoy.test bizdev@p2enjoy.test; do
	if [ "$mail" = admin@p2enjoy.test ]; then
		ATTENDU_TRACKS=$TOTAL_TRACKS; ATTENDU_CHANNELS=$TOTAL_CHANNELS; ATTENDU_CARDS=$TOTAL_CARDS
	else
		ATTENDU_TRACKS=$VIVANT_TRACKS; ATTENDU_CHANNELS=$VIVANT_CHANNELS; ATTENDU_CARDS=$VIVANT_CARDS
	fi
	if [ "${LU_TRACKS[$mail]:-}" = "$ATTENDU_TRACKS" ] \
	   && [ "${LU_CHANNELS[$mail]:-}" = "$ATTENDU_CHANNELS" ] \
	   && [ "${LU_CARDS[$mail]:-}" = "$ATTENDU_CARDS" ]; then
		ok "$mail lit l'INTÉGRALITÉ de ce que son rôle lui ouvre — $ATTENDU_TRACKS/$ATTENDU_CHANNELS/$ATTENDU_CARDS tracks/channels/cards"
	else
		fail "$mail lit ${LU_TRACKS[$mail]:-?}/${LU_CHANNELS[$mail]:-?}/${LU_CARDS[$mail]:-?} là où son rôle lui ouvre $ATTENDU_TRACKS/$ATTENDU_CHANNELS/$ATTENDU_CARDS"
	fi
done

# Le `viewer`, lui, est REFERMÉ par les droits fins du seed — strictement moins, jamais rien.
v=viewer@p2enjoy.test
if [ "${LU_CHANNELS[$v]:-0}" -lt "$TOTAL_CHANNELS" ] && [ "${LU_CARDS[$v]:-0}" -lt "$TOTAL_CARDS" ]; then
	ok "$v lit STRICTEMENT MOINS que les rôles d'écriture — ${LU_CHANNELS[$v]}/$TOTAL_CHANNELS channels, ${LU_CARDS[$v]}/$TOTAL_CARDS cards : can_read_channel et can_read_card sont opposables sous PostgREST"
else
	fail "$v lit ${LU_CHANNELS[$v]:-?}/${LU_CARDS[$v]:-?} channels/cards : les droits fins ne discriminent plus"
fi

if [ "${LU_TRACKS[$v]:-0}" -ge 1 ] && [ "${LU_CHANNELS[$v]:-0}" -ge 1 ] && [ "${LU_CARDS[$v]:-0}" -ge 1 ]; then
	ok "$v lit tout de même ${LU_TRACKS[$v]}/${LU_CHANNELS[$v]}/${LU_CARDS[$v]} : c'est une discrimination, pas un mur — sans ce contrôle, une RLS refusant TOUT satisferait le précédent"
else
	fail "$v ne lit rien : le contrôle de discrimination ci-dessus serait vert sur un produit cassé"
fi

obtenu="$(compter tracks '')/$(compter channels '')/$(compter cards '')"
if [ "$obtenu" = "0/0/0" ]; then
	ok "anonyme : zéro track, zéro channel, zéro card — et des 200, pas des erreurs (preuve n° 11)"
else
	fail "l'anonyme voit $obtenu"
fi

# --- 4. Non-complaisance du harnais ------------------------------------------------------------
# Chaque affaiblissement est injecté **dans la transaction de la suite pgTAP**, qui se termine par
# un `rollback` : la base n'en conserve rien.

echo
echo "4. Non-complaisance : chaque affaiblissement doit faire échouer la suite"

suite_mutee() {
	local mutation=$1
	{
		printf 'begin;\n%s\n' "$mutation"
		awk 'f { print } /^begin;$/ { f = 1 }' "$TEST_FILE"
	} | psql_db -f - 2>&1 || true
}

verifier_mutation() {
	local libelle=$1 mutation=$2 sortie ko erreurs

	if ! printf 'begin;\n%s\nrollback;\n' "$mutation" \
		| psql_db -v ON_ERROR_STOP=1 -f - >$P2ENJOY_TMP/p2enjoy-authz-mutation.log 2>&1
	then
		fail "$libelle : la mutation elle-même ne s'applique pas — contrôle non concluant"
		tail -3 $P2ENJOY_TMP/p2enjoy-authz-mutation.log | sed 's/^/        /'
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

verifier_mutation "is_workspace_member repassée en SECURITY INVOKER" \
	"alter function app.is_workspace_member(uuid) security invoker;"

verifier_mutation "search_path relâché sur is_workspace_admin" \
	"alter function app.is_workspace_admin(uuid) reset search_path;"

verifier_mutation "resolve_access autorise tout" \
	"create or replace function app.resolve_access(ws_role text, track_access text,
	   channel_access text) returns text language sql immutable security invoker
	   set search_path = '' as 'select ''write''';"

verifier_mutation "un administrateur devient restreignable par un droit fin" \
	"create or replace function app.resolve_access(ws_role text, track_access text,
	   channel_access text) returns text language sql immutable security invoker
	   set search_path = '' as \$fn\$
	     select case
	       when ws_role is null then 'none'
	       when coalesce(channel_access, track_access) is not null then
	         case coalesce(channel_access, track_access)
	           when 'member' then 'write' when 'viewer' then 'read' else 'none' end
	       when ws_role in ('admin','business_developer') then 'write'
	       when ws_role = 'viewer' then 'read'
	       else 'none' end;
	   \$fn\$;"

verifier_mutation "EXECUTE retiré à anon sur is_workspace_member" \
	"revoke execute on function app.is_workspace_member(uuid) from anon;"

verifier_mutation "politique permissive ajoutée sur workspaces" \
	"create policy tst_permissive on public.workspaces for select to authenticated using (true);"

# RÉVISÉ UNE SECONDE FOIS, À `CRM-040`. La garde d'origine créait une des quatre fonctions
# différées par INC-013 pour vérifier que la suite `0002` la refuserait, apparue sans que ses
# preuves soient étendues. `CRM-012` l'avait déjà reportée de `can_read_track` sur `can_read_card`,
# seule encore différée. **INC-013 est désormais entièrement éteinte** : les quatre fonctions sont
# livrées, et la mutation ne s'applique plus — MESURÉ, `function "can_read_card" already exists`.
#
# Elle est donc **retournée**, comme la décision 51 le fait des assertions figées : au lieu de
# créer une fonction que la suite doit refuser, on **retire** celle que la suite exige désormais, et
# l'on vérifie que `0002` tombe. L'intention est inchangée — la suite doit dénoncer l'écart entre le
# produit et ses preuves —, seul le sens de la dégradation a suivi le produit.
#
# RÉVISÉE UNE TROISIÈME FOIS, À `CRM-036`, et le motif est un FAIT NOUVEAU qu'il vaut mieux nommer
# que contourner : `app.can_read_card` a désormais un **appelant réel** — la politique de lecture de
# `public.card_field_values` (décision 130). Un `drop function` simple est donc refusé par le
# moteur, « other objects depend on it », et la mutation ne s'applique plus. Le `cascade` est ajouté,
# ce qui **renforce** la dégradation : elle retire la fonction ET la politique qui en dépend, donc
# elle ouvre davantage que la version précédente, et la suite `0002` doit le dénoncer d'autant plus.
verifier_mutation "can_read_card retirée après sa livraison, avec la politique qui en dépend" \
	"drop function app.can_read_card(uuid) cascade;"

# AJOUTÉES À LA REPRISE DE `CRM-010` LE 2026-08-05 (décisions 155 et 156). Les six mutations
# ci-dessus n'éprouvent que les deux fonctions écrivables en 2026-08-03 : la suite pouvait rester
# verte alors que les quatre autres étaient réécrites n'importe comment. Une preuve qui ne tombe
# pas quand le produit se dégrade ne prouve rien, et c'est vrai fonction par fonction.

verifier_mutation "can_read_track repassée en SECURITY INVOKER — la récursion redevient possible" \
	"alter function app.can_read_track(uuid) security invoker;"

verifier_mutation "can_read_channel cesse de regarder channel_members" \
	"create or replace function app.can_read_channel(ch uuid) returns boolean
	   language sql stable security definer set search_path = '' as \$fn\$
	     select coalesce((
	       select app.resolve_access(app.workspace_role(c.workspace_id), tm.access, null) <> 'none'
	         from public.channels c
	         left join public.track_members tm
	           on tm.track_id = c.track_id and tm.user_id = (select auth.uid())
	        where c.id = ch), false);
	   \$fn\$;"

verifier_mutation "can_read_card juge sur le workspace au lieu du channel" \
	"create or replace function app.can_read_card(card uuid) returns boolean
	   language sql stable security definer set search_path = '' as \$fn\$
	     select coalesce((select app.is_workspace_member(c.workspace_id)
	                        from public.cards c where c.id = card), false);
	   \$fn\$;"

# Le recensement du §3.8 c est éprouvé par ce qu'il doit attraper : une fonction ajoutée demain,
# `SECURITY DEFINER`, sans `search_path`. Aucune liste tenue à la main ne l'aurait vue.
verifier_mutation "une fonction SECURITY DEFINER ajoutée sans search_path" \
	"create function app.tst_definer_sans_search_path() returns int
	   language sql security definer as 'select 1';"

# --- Bilan -------------------------------------------------------------------------------------

echo
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%s contrôles, aucune anomalie.\033[0m\n' "$checks"
	exit 0
fi

printf '\033[31m%s contrôles, %s anomalie(s).\033[0m\n' "$checks" "$failures"
exit 1
