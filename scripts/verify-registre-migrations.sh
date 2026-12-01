#!/usr/bin/env bash
# @verifies CRM-096 (docs/BACKLOG.md) — tranche T2 : le runner tient le registre des migrations
# @verifies docs/DAT.md §3.2 bis (le passage : contrôle des inscrits, contrôle de l'ordre, delta
#           transactionnel, adoption) ; docs/SCHEMA.md §8 (`app.applied_migrations`, ex-`app.migrations_appliquees`) ;
#           docs/JOURNAL.md décision 616
# @verifies INC-286 (docs/BACKLOG.md « Lot K — INC-286 lot 5 », tranche 5c) — le runner ne lit et n'inscrit plus que `app.applied_migrations` ; une base qui
#           porte encore l'ancien nom est REFUSÉE, jamais adoptée ; docs/SPEC-session-sso.md §17.4 et §17.9 (le runner) ; docs/SCHEMA.md §8 ;
#           docs/JOURNAL.md décisions 1087, 1088 et 1108
# @verifies CLAUDE.md §15 (preuve sur une vraie base, pas sur un simulacre), §18 (chaque garde vue
#           rouge sous dégradation)
#
# ---------------------------------------------------------------------------------------------
# Ce que ce harnais prouve.
# ---------------------------------------------------------------------------------------------
# Le VRAI runner (`supabase/docker/migrations-runner/apply-migrations.sh`), exécuté dans l'image de
# la pile (`postgres:17-alpine`, celle du service `migrations-runner`), contre un PostgreSQL 17
# JETABLE, sur des migrations de fixture dont la seconde est la vraie migration du registre (`0082`, copiée sous un autre numéro) SUIVIE du
# renommage que fait la `0214` (`app.migrations_appliquees` -> `app.applied_migrations`), gardé comme elle — sans effet si le nom nouveau existe :
#
#   A. base neuve : adoption, deux fichiers inscrits en mode `adoption`, aux empreintes des fichiers ;
#   B. second passage : RIEN n'est rejoué — la fixture `0001` insère une ligne à chaque application ;
#   C. fichier nouveau et NON idempotent : appliqué une fois, inscrit `application`, jamais rejoué ;
#   D. fichier inscrit modifié : refus, rien d'appliqué ;
#   E. fichier inscrit absent : refus, rien d'appliqué ;
#   F. fichier non inscrit inséré dans le passé : refus, rien d'appliqué ;
#   G. migration en échec : ni appliquée ni inscrite, son effet annulé ;
#   H. nom hors forme : refus avant tout ;
#   I. base peuplée sans registre, puis registre VIDE : deux adoptions, rejeu complet puis inscription ;
#   K. une base qui porte encore l'ancien nom SEUL (`INC-286` lot 5, tranche 5c, décision 1108) : REFUS avant tout, rien d'appliqué, aucune adoption (un
#      rejeu complet) ; une fois renommée (ce que fait la `0214`), la même base est lue sous le nom nouveau et le fichier nouveau est inscrit ;
#   L. les DEUX noms ensemble : le registre est le nouveau, l'ancien est un reste vide (le rejeu de la `0082` le recrée) qui ne gouverne rien ;
#   M. un registre nouveau VIDÉ : adoption, sous le nom nouveau ; le reste de l'ancien nom ne gêne pas le passage suivant (« 0 à appliquer ») ;
#   J. non-complaisance : chaque garde retirée du runner fait tomber sa preuve — dont le refus de l'ancien nom seul (le « rouge avant » de la tranche
#      5c est le runner de la tranche 5a : `RUNNER=<runner de la 5a> scripts/verify-registre-migrations.sh` y échoue).
#
# ---------------------------------------------------------------------------------------------
# Ce que ce harnais NE prouve PAS, et le dit.
# ---------------------------------------------------------------------------------------------
# L'adoption du VRAI répertoire (82 fichiers) sur la pile de développement : c'est la tranche T3
# (`./resetMe.sh`, puis `./runDev.sh` qui n'applique rien). Ici, `postgres` est superutilisateur, ce
# qu'il n'est pas dans l'image Supabase : le registre ne dépend que de sa qualité de PROPRIÉTAIRE de la
# table, que la pile réelle lui donne aussi (`docs/SCHEMA.md` §8).

set -euo pipefail
cd "$(dirname "$0")/.."

checks=0
failures=0
ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }
titre() { printf '\n\033[1m%s\033[0m\n' "$1"; }

# `RUNNER=<chemin>` rejoue le harnais contre une AUTRE version du runner (le « rouge avant » : celui de la tranche 5a, qui sait les deux noms).
RUNNER=${RUNNER:-"$PWD/supabase/docker/migrations-runner/apply-migrations.sh"}
REGISTRE="$PWD/supabase/migrations/0082_registre_migrations.sql"
IMAGE=postgres:17-alpine
BASE="crm-registre-$$"
RESEAU="crm-registre-net-$$"
TRAVAIL=$(mktemp -d)

nettoyer() {
	docker rm -f "$BASE" >/dev/null 2>&1 || true
	docker network rm "$RESEAU" >/dev/null 2>&1 || true
	rm -rf "$TRAVAIL"
}
trap nettoyer EXIT

printf '\033[1mPreuves de CRM-096 — le registre des migrations, sur une base jetable\033[0m\n'

# ---------------------------------------------------------------------------------------------
# La base jetable et ses rôles : ceux que la vraie migration du registre nomme.
# ---------------------------------------------------------------------------------------------
docker network create "$RESEAU" >/dev/null
docker run -d --name "$BASE" --network "$RESEAU" -e POSTGRES_PASSWORD=jetable "$IMAGE" >/dev/null
pret=false
for _ in $(seq 1 60); do
	if docker exec "$BASE" pg_isready -U postgres -q 2>/dev/null \
		&& docker exec "$BASE" psql -U postgres -qAtc 'select 1' >/dev/null 2>&1; then
		pret=true
		break
	fi
	sleep 1
done
[ "$pret" = true ] || { echo "la base jetable ne répond pas" >&2; exit 1; }

sql() { docker exec -i "$BASE" psql -U postgres -d "$1" -v ON_ERROR_STOP=1 -qAtc "$2"; }
sql postgres "create role supabase_admin superuser login password 'jetable';
	create role anon nologin; create role authenticated nologin; create role service_role nologin;"

nouvelle_base() {
	sql postgres "create database $1" >/dev/null
	sql "$1" "create schema app" >/dev/null
}

# Un passage du runner, comme Compose le lance : même image, mêmes variables, répertoire monté.
# $1 base, $2 répertoire de migrations, $3 journal, $4 runner (le vrai par défaut). Rend son code.
passage() {
	local runner=${4:-$RUNNER}
	set +e
	docker run --rm --network "$RESEAU" \
		-e PGHOST="$BASE" -e PGPORT=5432 -e PGUSER=postgres -e PGPASSWORD=jetable -e PGDATABASE="$1" \
		-e APPLY_MIGRATIONS=true -e MIGRATIONS_DIR=/migrations \
		-v "$2:/migrations:ro,z" -v "$runner:/usr/local/bin/apply-migrations.sh:ro,z" \
		"$IMAGE" sh /usr/local/bin/apply-migrations.sh >"$3" 2>&1
	local code=$?
	set -e
	return $code
}

empreinte() { sha256sum "$1" | cut -d ' ' -f 1; }
registre() { sql "$1" "select file || ':' || mode || ':' || fingerprint from app.applied_migrations order by file"; }
existe() { sql "$1" "select to_regclass('$2') is not null"; }

# Ce que la `0214` fait au registre (docs/SPEC-session-sso.md §17.4) : la table, ses trois colonnes qui changent de nom, ses contraintes. GARDÉ comme
# la `0214` (dont la garde d'ensemble saute le corps d'une base déjà migrée) : sans effet si le nom nouveau existe — c'est ce qui arrive quand un
# rejeu (l'adoption) repasse par la `0082`, qui recrée l'ancien nom, vide.
renommage_registre() {
	cat <<'SQL'
do $renommage$
begin
	if to_regclass('app.applied_migrations') is null then
		alter table app.migrations_appliquees rename to applied_migrations;
		alter table app.applied_migrations rename column fichier to file;
		alter table app.applied_migrations rename column empreinte to fingerprint;
		alter table app.applied_migrations rename column inscrite_le to registered_at;
		alter table app.applied_migrations rename constraint migrations_appliquees_pkey to applied_migrations_pkey;
		alter table app.applied_migrations rename constraint migrations_appliquees_fichier_check to applied_migrations_file_check;
		alter table app.applied_migrations rename constraint migrations_appliquees_empreinte_check to applied_migrations_fingerprint_check;
		alter table app.applied_migrations rename constraint migrations_appliquees_mode_check to applied_migrations_mode_check;
	end if;
end
$renommage$;
SQL
}

# Le répertoire de fixture : `0001` compte ses applications, `0002` est la vraie migration du registre SUIVIE de son renommage.
fixture() {
	local dossier="$TRAVAIL/$1"
	mkdir -p "$dossier"
	printf '%s\n' 'create table if not exists public.sonde (n int);' 'insert into public.sonde values (1);' \
		>"$dossier/0001_socle.sql"
	{ cat "$REGISTRE"; printf '\n'; renommage_registre; } >"$dossier/0002_registre_migrations.sql"
	printf '%s' "$dossier"
}

# ---------------------------------------------------------------------------------------------
titre "A. Base neuve : l'adoption inscrit tout ce qu'elle a rejoué"
nouvelle_base a
DA=$(fixture a)
if passage a "$DA" "$TRAVAIL/a1.log" \
	&& [ "$(registre a)" = "0001_socle.sql:adoption:$(empreinte "$DA/0001_socle.sql")
0002_registre_migrations.sql:adoption:$(empreinte "$DA/0002_registre_migrations.sql")" ] \
	&& [ "$(sql a 'select count(*) from public.sonde')" = 1 ] \
	&& grep -q "adoption" "$TRAVAIL/a1.log"; then
	ok "deux fichiers rejoués puis inscrits en mode adoption, aux empreintes des fichiers"
else
	fail "l'adoption d'une base neuve n'inscrit pas ce qu'elle a rejoué : $(tr '\n' ' ' <"$TRAVAIL/a1.log")"
fi

titre "B. Second passage : rien n'est rejoué"
if passage a "$DA" "$TRAVAIL/a2.log" \
	&& [ "$(sql a 'select count(*) from public.sonde')" = 1 ] \
	&& [ "$(sql a 'select count(*) from app.applied_migrations')" = 2 ] \
	&& grep -q "0 à appliquer" "$TRAVAIL/a2.log"; then
	ok "le second passage n'applique rien : la sonde n'a reçu qu'une ligne"
else
	fail "le second passage a rejoué ou inscrit quelque chose : $(tr '\n' ' ' <"$TRAVAIL/a2.log")"
fi

titre "C. Un fichier nouveau et NON idempotent : appliqué une fois, jamais rejoué"
printf '%s\n' 'create table public.t3 (n int);' >"$DA/0003_non_idempotente.sql"
if passage a "$DA" "$TRAVAIL/a3.log" \
	&& [ "$(existe a public.t3)" = t ] \
	&& [ "$(sql a "select mode || ':' || fingerprint from app.applied_migrations where file = '0003_non_idempotente.sql'")" \
		= "application:$(empreinte "$DA/0003_non_idempotente.sql")" ] \
	&& passage a "$DA" "$TRAVAIL/a4.log"; then
	ok "0003 appliquée et inscrite en mode application ; le passage suivant ne la rejoue pas (elle échouerait)"
else
	fail "le fichier nouveau n'est pas appliqué une seule fois : $(tr '\n' ' ' <"$TRAVAIL/a3.log" "$TRAVAIL/a4.log" 2>/dev/null)"
fi

titre "D. Un fichier inscrit modifié : refus, rien d'appliqué"
cp "$DA/0001_socle.sql" "$TRAVAIL/0001.orig"
printf '%s\n' '-- corrigée après coup' >>"$DA/0001_socle.sql"
printf '%s\n' 'create table public.t4 (n int);' >"$DA/0004_nouvelle.sql"
if passage a "$DA" "$TRAVAIL/d.log"; then
	fail "le runner applique malgré un fichier inscrit modifié"
elif grep -q "0001_socle.sql a été modifié" "$TRAVAIL/d.log" && [ "$(existe a public.t4)" = f ]; then
	ok "refus qui nomme 0001_socle.sql, et 0004 n'est pas appliquée"
else
	fail "refus sans diagnostic, ou 0004 appliquée : $(tr '\n' ' ' <"$TRAVAIL/d.log")"
fi
cp "$TRAVAIL/0001.orig" "$DA/0001_socle.sql"

titre "E. Un fichier inscrit absent : refus, rien d'appliqué"
mv "$DA/0003_non_idempotente.sql" "$TRAVAIL/"
if passage a "$DA" "$TRAVAIL/e.log"; then
	fail "le runner applique malgré un fichier inscrit absent"
elif grep -q "0003_non_idempotente.sql est absent" "$TRAVAIL/e.log" && [ "$(existe a public.t4)" = f ]; then
	ok "refus qui nomme 0003_non_idempotente.sql, et 0004 n'est pas appliquée"
else
	fail "refus sans diagnostic, ou 0004 appliquée : $(tr '\n' ' ' <"$TRAVAIL/e.log")"
fi
mv "$TRAVAIL/0003_non_idempotente.sql" "$DA/"

titre "F. Un fichier non inscrit inséré dans le passé : refus, rien d'appliqué"
printf '%s\n' 'create table public.tz (n int);' >"$DA/0002_zz_inseree.sql"
if passage a "$DA" "$TRAVAIL/f.log"; then
	fail "le runner applique un fichier inséré avant le dernier inscrit"
elif grep -q "0002_zz_inseree.sql précède le dernier fichier inscrit" "$TRAVAIL/f.log" \
	&& [ "$(existe a public.tz)" = f ] && [ "$(existe a public.t4)" = f ]; then
	ok "refus qui nomme 0002_zz_inseree.sql ; ni elle ni 0004 ne sont appliquées"
else
	fail "refus sans diagnostic, ou fichier appliqué : $(tr '\n' ' ' <"$TRAVAIL/f.log")"
fi
rm "$DA/0002_zz_inseree.sql"

titre "G. Une migration en échec : ni appliquée ni inscrite"
printf '%s\n' 'create table public.t4 (n int);' 'select 1 / 0;' >"$DA/0004_nouvelle.sql"
if passage a "$DA" "$TRAVAIL/g.log"; then
	fail "le runner rend un succès malgré une migration en échec"
elif [ "$(existe a public.t4)" = f ] \
	&& [ "$(sql a "select count(*) from app.applied_migrations where file = '0004_nouvelle.sql'")" = 0 ] \
	&& ! grep -q "appliqué(s) avec succès" "$TRAVAIL/g.log"; then
	ok "la transaction est annulée : ni la table de 0004 ni son inscription, aucun succès annoncé"
else
	fail "l'échec laisse une trace : $(tr '\n' ' ' <"$TRAVAIL/g.log")"
fi
printf '%s\n' 'create table public.t4 (n int);' >"$DA/0004_nouvelle.sql"
if passage a "$DA" "$TRAVAIL/g2.log" && [ "$(existe a public.t4)" = t ]; then
	ok "corrigée, 0004 s'applique au passage suivant"
else
	fail "0004 corrigée ne s'applique pas : $(tr '\n' ' ' <"$TRAVAIL/g2.log")"
fi

titre "H. Un nom hors forme : refus avant tout"
printf '%s\n' 'create table public.t5 (n int);' >"$DA/0005_Majuscule.sql"
if passage a "$DA" "$TRAVAIL/h.log"; then
	fail "le runner accepte un nom hors de la forme NNNN_nom.sql"
elif grep -q "hors de la forme" "$TRAVAIL/h.log" && [ "$(existe a public.t5)" = f ]; then
	ok "0005_Majuscule.sql refusé, rien d'appliqué"
else
	fail "refus sans diagnostic : $(tr '\n' ' ' <"$TRAVAIL/h.log")"
fi
rm "$DA/0005_Majuscule.sql"

titre "I. Base peuplée sans registre, puis registre vide : deux adoptions"
nouvelle_base i
DI=$(fixture i)
sql i "create table if not exists public.sonde (n int); insert into public.sonde values (1);" >/dev/null
if passage i "$DI" "$TRAVAIL/i1.log" \
	&& [ "$(sql i 'select count(*) from public.sonde')" = 2 ] \
	&& [ "$(sql i "select count(*) from app.applied_migrations where mode = 'adoption'")" = 2 ]; then
	ok "base peuplée adoptée : 0001 rejouée (la sonde passe à deux lignes), deux fichiers inscrits"
else
	fail "l'adoption d'une base peuplée échoue : $(tr '\n' ' ' <"$TRAVAIL/i1.log")"
fi
sql i "delete from app.applied_migrations" >/dev/null
if passage i "$DI" "$TRAVAIL/i2.log" \
	&& [ "$(sql i 'select count(*) from public.sonde')" = 3 ] \
	&& [ "$(sql i "select count(*) from app.applied_migrations where mode = 'adoption'")" = 2 ]; then
	ok "registre vide : nouvelle adoption, jamais d'inscription en mode application de fichiers rejoués"
else
	fail "un registre vide n'est pas adopté : $(tr '\n' ' ' <"$TRAVAIL/i2.log")"
fi

# ---------------------------------------------------------------------------------------------
# INC-286 lot 5, tranche 5c : le registre n'a qu'UN nom ; l'ancien nom SEUL est un refus (docs/SPEC-session-sso.md §17.4, décision 1108).
# ---------------------------------------------------------------------------------------------

# Une base d'AVANT la `0214` : la vraie `0082` appliquée (le registre porte l'ANCIEN nom), les deux premiers fichiers inscrits, un fichier nouveau à appliquer.
# Le runner n'a, devant elle, aucun nom de registre à lui : il doit la REFUSER, non l'adopter.
base_ancienne() {
	nouvelle_base "$1"
	local dossier="$TRAVAIL/$1"
	mkdir -p "$dossier"
	printf '%s\n' 'create table if not exists public.sonde (n int);' 'insert into public.sonde values (1);' >"$dossier/0001_socle.sql"
	cp "$REGISTRE" "$dossier/0002_registre_migrations.sql"
	passage "$1" "$dossier" "$TRAVAIL/$1-ancienne.log" || true
	sql "$1" "insert into app.migrations_appliquees (fichier, empreinte, mode) values
		('0001_socle.sql', '$(empreinte "$dossier/0001_socle.sql")', 'adoption'),
		('0002_registre_migrations.sql', '$(empreinte "$dossier/0002_registre_migrations.sql")', 'adoption')
		on conflict do nothing" >/dev/null
	printf '%s\n' 'create table public.t3 (n int);' >"$dossier/0003_nouvelle.sql"
	printf '%s' "$dossier"
}

titre "K. Une base qui porte encore l'ANCIEN nom du registre : refus avant tout, jamais d'adoption"
DK=$(base_ancienne k)
if passage k "$DK" "$TRAVAIL/k1.log"; then
	fail "le runner passe sur une base à l'ancien nom du registre : adoption (rejeu complet) ou lecture de l'ancien nom — $(tr '\n' ' ' <"$TRAVAIL/k1.log")"
elif grep -q "ancien registre app.migrations_appliquees" "$TRAVAIL/k1.log" && grep -q "0214" "$TRAVAIL/k1.log" \
	&& [ "$(existe k public.t3)" = f ] && [ "$(sql k 'select count(*) from public.sonde')" = 1 ] \
	&& [ "$(existe k app.applied_migrations)" = f ] && [ "$(sql k 'select count(*) from app.migrations_appliquees')" = 2 ]; then
	ok "refus qui nomme l'ancien registre et la 0214 ; 0003 n'est pas appliquée, la sonde n'a pas été rejouée (une ligne), le registre n'est pas touché"
else
	fail "refus sans diagnostic, ou quelque chose a été appliqué : $(tr '\n' ' ' <"$TRAVAIL/k1.log")"
fi

sql k "$(renommage_registre)" >/dev/null
if passage k "$DK" "$TRAVAIL/k2.log" \
	&& [ "$(existe k public.t3)" = t ] && [ "$(sql k 'select count(*) from public.sonde')" = 1 ] \
	&& [ "$(sql k "select mode || ':' || fingerprint from app.applied_migrations where file = '0003_nouvelle.sql'")" = "application:$(empreinte "$DK/0003_nouvelle.sql")" ] \
	&& [ "$(sql k 'select count(*) from app.applied_migrations')" = 3 ] \
	&& passage k "$DK" "$TRAVAIL/k3.log" && grep -q "0 à appliquer" "$TRAVAIL/k3.log"; then
	ok "renommée (ce que fait la 0214), la même base est lue sous le nom nouveau : 0003 appliquée une fois, inscrite en mode application ; le passage suivant dit « 0 à appliquer »"
else
	fail "la base renommée n'est pas lue sous le nom nouveau : $(tr '\n' ' ' <"$TRAVAIL/k2.log")"
fi

titre "L. Les deux noms ensemble : le registre est le nouveau, l'ancien est un reste qui ne gouverne rien"
nouvelle_base l
DL=$(fixture l)
passage l "$DL" "$TRAVAIL/l0.log"
# le reste : l'ancien nom recréé, vide, comme le fait le rejeu de la `0082` par une adoption
sql l "$(cat "$REGISTRE")" >/dev/null
printf '%s\n' 'create table public.t3 (n int);' >"$DL/0003_nouvelle.sql"
if passage l "$DL" "$TRAVAIL/l1.log" \
	&& [ "$(existe l app.migrations_appliquees)" = t ] && [ "$(existe l public.t3)" = t ] \
	&& [ "$(sql l 'select count(*) from app.migrations_appliquees')" = 0 ] \
	&& [ "$(sql l "select mode || ':' || fingerprint from app.applied_migrations where file = '0003_nouvelle.sql'")" = "application:$(empreinte "$DL/0003_nouvelle.sql")" ] \
	&& ! grep -q "REFUS" "$TRAVAIL/l1.log"; then
	ok "avec l'ancien nom resté vide, 0003 est appliquée et inscrite sous le nom nouveau ; le reste n'est ni lu ni refusé ni rempli"
else
	fail "les deux noms ensemble gênent le passage : $(tr '\n' ' ' <"$TRAVAIL/l1.log")"
fi

titre "M. Un registre nouveau VIDÉ : adoption sous le nom nouveau ; le reste de l'ancien nom ne gêne pas le passage suivant"
nouvelle_base m
DM=$(fixture m)
passage m "$DM" "$TRAVAIL/m0.log"
sql m "delete from app.applied_migrations" >/dev/null
if passage m "$DM" "$TRAVAIL/m1.log" \
	&& [ "$(sql m "select count(*) from app.applied_migrations where mode = 'adoption'")" = 2 ] \
	&& [ "$(sql m 'select count(*) from public.sonde')" = 2 ] \
	&& [ "$(existe m app.migrations_appliquees)" = t ] \
	&& passage m "$DM" "$TRAVAIL/m2.log" && grep -q "0 à appliquer" "$TRAVAIL/m2.log"; then
	ok "adoption sous le nom nouveau (deux inscriptions, la sonde rejouée) ; le rejeu a recréé l'ancien nom vide, et le passage suivant dit « 0 à appliquer »"
else
	fail "un registre nouveau vidé n'est pas adopté sous le nom nouveau : $(tr '\n' ' ' <"$TRAVAIL/m1.log")"
fi

# ---------------------------------------------------------------------------------------------
titre "J. Non-complaisance : chaque garde retirée fait tomber sa preuve"
# Chaque dégradation est une copie du runner ; le vrai n'est jamais modifié.
degrader() {
	local nom=$1 avant=$2 apres=$3
	local copie="$TRAVAIL/runner-$nom.sh"
	python3 - "$RUNNER" "$copie" "$avant" "$apres" <<'PY'
import sys
source, cible, avant, apres = sys.argv[1:5]
texte = open(source, encoding='utf-8').read()
if texte.count(avant) != 1:
    sys.exit(f"motif introuvable ou ambigu : {avant!r}")
open(cible, 'w', encoding='utf-8').write(texte.replace(avant, apres, 1))
PY
	printf '%s' "$copie"
}

# Une base adoptée avec 0001, 0002 et 0003, pour chaque dégradation.
base_adoptee() {
	nouvelle_base "$1"
	local dossier
	dossier=$(fixture "$1")
	passage "$1" "$dossier" "$TRAVAIL/$1-adoption.log"
	printf '%s\n' 'create table public.t3 (n int);' >"$dossier/0003_non_idempotente.sql"
	passage "$1" "$dossier" "$TRAVAIL/$1-0003.log"
	printf '%s' "$dossier"
}

R=$(degrader empreinte '[ "$(empreinte "$MIGRATIONS_DIR/$fichier")" = "$attendue" ] \' 'true || [ "$(empreinte "$MIGRATIONS_DIR/$fichier")" = "$attendue" ] \')
DJ=$(base_adoptee j1)
printf '%s\n' '-- corrigée après coup' >>"$DJ/0001_socle.sql"
if passage j1 "$DJ" "$TRAVAIL/j1.log" "$R"; then
	ok "sans le contrôle d'empreinte, le fichier modifié passe : la preuve D tomberait"
else
	fail "dégradation de l'empreinte non vue : $(tr '\n' ' ' <"$TRAVAIL/j1.log")"
fi

R=$(degrader ordre '		if [ "$(printf '"'"'%s\n%s\n'"'"' "$nom" "$dernier" | LC_ALL=C sort | head -n 1)" = "$nom" ]; then' '		if false; then')
DJ=$(base_adoptee j2)
printf '%s\n' 'create table public.tz (n int);' >"$DJ/0002_zz_inseree.sql"
if passage j2 "$DJ" "$TRAVAIL/j2.log" "$R" && [ "$(existe j2 public.tz)" = t ]; then
	ok "sans le contrôle d'ordre, le fichier inséré dans le passé s'applique : la preuve F tomberait"
else
	fail "dégradation de l'ordre non vue : $(tr '\n' ' ' <"$TRAVAIL/j2.log")"
fi

R=$(degrader delta '		*"
$nom:"*) continue ;;' '		*"
$nom:"*) ;;')
DJ=$(base_adoptee j3)
# Sans le saut, un fichier inscrit tombe dans le contrôle d'ordre, qui le refuse : le second passage
# d'une base à jour échoue au lieu de ne rien appliquer.
if passage j3 "$DJ" "$TRAVAIL/j3.log" "$R"; then
	fail "dégradation du delta non vue : le passage d'une base à jour réussit encore"
else
	ok "sans le saut des inscrits, le passage d'une base à jour échoue : la preuve B tomberait"
fi

R=$(degrader transaction '			--single-transaction --file "$1" --file "$INSCRIPTION"' '			--single-transaction --file "$INSCRIPTION"
		PGUSER=$migration_role psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 \
			--single-transaction --file "$1"')
DJ=$(base_adoptee j4)
printf '%s\n' 'create table public.t4 (n int);' 'select 1 / 0;' >"$DJ/0004_nouvelle.sql"
passage j4 "$DJ" "$TRAVAIL/j4.log" "$R" || true
if [ "$(sql j4 "select count(*) from app.applied_migrations where file = '0004_nouvelle.sql'")" = 1 ]; then
	ok "inscrite hors de sa transaction, une migration en échec reste inscrite : la preuve G tomberait"
else
	fail "dégradation de la transaction non vue : $(tr '\n' ' ' <"$TRAVAIL/j4.log")"
fi

R=$(degrader adoption '		psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 --single-transaction --file "$INSCRIPTION"
		echo' '		echo')
nouvelle_base j5
DJ=$(fixture j5)
passage j5 "$DJ" "$TRAVAIL/j5.log" "$R" || true
if [ "$(sql j5 'select count(*) from app.applied_migrations')" = 0 ]; then
	ok "sans l'inscription de l'adoption, le registre reste vide : la preuve A tomberait"
else
	fail "dégradation de l'adoption non vue : $(tr '\n' ' ' <"$TRAVAIL/j5.log")"
fi


# --- la garde de la tranche 5c : l'ancien nom SEUL est refusé ; sans elle, la base est adoptée (rejeu complet) ------------------------------------------
R=$(degrader ancien_seul 'if [ "$ancien_seul" = t ]; then' 'if false; then')
if [ ! -f "$R" ]; then
	fail "dégradation impossible : ce runner n'a pas la garde de l'ancien nom seul (c'est le « rouge avant » : le runner de la tranche 5a)"
else
	DJ=$(base_ancienne j6)
	passage j6 "$DJ" "$TRAVAIL/j6.log" "$R" || true
	if [ "$(sql j6 'select count(*) from public.sonde')" = 2 ]; then
		ok "sans le refus de l'ancien nom seul, la base est adoptée : rejeu complet (la sonde a deux lignes) — la preuve K tomberait"
	else
		fail "dégradation du refus de l'ancien nom seul non vue : $(tr '\n' ' ' <"$TRAVAIL/j6.log")"
	fi
fi

# --- la lecture du registre, sous son seul nom : sans elle, une base à jour passe pour vierge ---------------------------------------------------------
R=$(degrader lecture 'inscrits=$(lire "select file ||' 'inscrits=$(true "select file ||')
DJ=$(base_adoptee j7)
passage j7 "$DJ" "$TRAVAIL/j7.log" "$R" || true
if [ "$(sql j7 'select count(*) from public.sonde')" = 2 ]; then
	ok "sans la lecture du registre sous app.applied_migrations, une base à jour passe pour vierge : rejeu complet (la sonde a deux lignes) — la preuve B tomberait"
else
	fail "dégradation de la lecture du registre non vue : $(tr '\n' ' ' <"$TRAVAIL/j7.log")"
fi

titre "Bilan"
if [ "$failures" -eq 0 ]; then
	printf '  \033[32m%s contrôles, aucune anomalie.\033[0m\n' "$checks"
else
	printf '  \033[31m%s contrôles, %s anomalie(s).\033[0m\n' "$checks" "$failures"
	exit 1
fi
