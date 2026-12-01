#!/bin/sh
# @spec CRM-001 (docs/BACKLOG.md) — conteneur d'application des migrations applicatives
# @spec CRM-087 (docs/BACKLOG.md) — rechargement du cache de PostgREST en fin de passage
# @spec CRM-096 (docs/BACKLOG.md) — tranche T2 : le registre des migrations
# @spec INC-286 (docs/BACKLOG.md « Lot K — INC-286 lot 5 », tranches 5a et 5c) — le registre n'a plus qu'UN nom, `app.applied_migrations` ; une base qui porte encore l'ancien est refusée
# @spec docs/SPEC-session-sso.md §17.4 (le registre du runner, en deux livraisons puis le retrait du repli), docs/JOURNAL.md décisions 1087, 1088 et 1108
# @spec docs/DAT.md §3.2 (base de données), §3.2 bis (le registre, ses refus, l'adoption), §9 (déploiement)
# @spec docs/SCHEMA.md §8 (`app.applied_migrations`, ex-`app.migrations_appliquees`)
# @spec docs/PROD_MIGRATIONS.md §3 (migrations en attente), §3.1 (fenêtre de maintenance)
# @spec docs/JOURNAL.md décision 489 (rechargement systématique du cache de schéma), décision 616 (registre)
#
# Applique en ordre lexicographique les fichiers `supabase/migrations/*.sql`, dans une transaction
# par fichier, en s'arrêtant à la première erreur. Les fichiers eux-mêmes sont livrés par
# `CRM-003` et les unités suivantes ; tant qu'aucun n'existe, ce conteneur se termine sans rien
# faire, ce qui est un succès et non un silence trompeur.
#
# **Le registre — `CRM-096`, décision 616.** La table `app.applied_migrations` (créée sous le nom `app.migrations_appliquees` par la migration `0082`,
# renommée par la `0214`, `INC-286` lot 5) porte une ligne par fichier appliqué, avec l'empreinte SHA-256 de son contenu. Quand elle en porte, le
# runner n'applique QUE les fichiers absents, chacun dans une seule transaction avec son inscription, après
# trois contrôles qui arrêtent le passage sans rien appliquer : un fichier inscrit modifié, un fichier
# inscrit absent, un fichier non inscrit qui précède le dernier inscrit. Quand elle est absente ou vide, le
# passage est une ADOPTION : tout le répertoire est rejoué, comme avant `CRM-096` — l'idempotence de chaque
# fichier le rend sûr —, puis tous les fichiers rejoués sont inscrits d'un seul geste.
#
# En production, ce chemin est **désactivé par défaut** (`APPLY_MIGRATIONS=false`) : les
# migrations s'appliquent dans une fenêtre de maintenance ouverte par `./runProd.sh --migrate`,
# qui surcharge `APPLY_MIGRATIONS` pour sa seule invocation (CLAUDE.md §9, décision 489).
#
# **Le registre à UN SEUL nom — `INC-286` lot 5, tranche 5c (décisions 1087, 1088 et 1108).** Le registre s'est renommé en deux livraisons : un
# runner qui servait les DEUX noms (tranche 5a) a appliqué la migration `0214`, qui a renommé la table `app.migrations_appliquees` (colonnes
# `fichier`, `empreinte`) en `app.applied_migrations` (colonnes `file`, `fingerprint`) ; la tranche 5c, CE runner, a retiré ce repli (aucun alias
# durable, `docs/DAT.md` §12 bis règle 10). Il ne lit et n'inscrit plus que `app.applied_migrations`. **UN SEUL CAS nomme encore l'ancien nom : un
# REFUS.** Une base où `app.migrations_appliquees` existe SANS `app.applied_migrations` n'a pas reçu la `0214` ; un runner qui ne connaît que le
# nouveau nom y verrait un registre « absent » et ADOPTERAIT — un rejeu complet des fichiers sur une base peuplée. Il refuse donc avant tout,
# sans rien appliquer, et dit quoi faire. Les deux noms ensemble ne sont PAS un refus : le registre est le nouveau, l'autre table est un reste
# vide (le rejeu de la `0082` par une adoption la recrée) qui ne gouverne rien.
#
# **Rechargement du cache de schéma de PostgREST — décision 489.** MESURÉ : 18 migrations sur 52
# se terminent par `notify pgrst, 'reload schema'` ; les 34 autres non. En développement, la
# différence est sans effet (`rest` attend la fin du runner). En production, sur pile en marche,
# une table créée par l'une des 34 répond `404` jusqu'au prochain redémarrage. Le runner émet
# donc la notification **une seule fois, en fin de passage réussi**, pour toutes les migrations
# et pour tous les chemins.
set -eu

MIGRATIONS_DIR=${MIGRATIONS_DIR:-/migrations}

if [ "${APPLY_MIGRATIONS:-true}" != "true" ]; then
	echo "migrations : application désactivée (APPLY_MIGRATIONS=${APPLY_MIGRATIONS:-true})."
	echo "migrations : appliquer par ./runProd.sh --migrate en fenêtre de maintenance (CRM-087)."
	exit 0
fi

if [ ! -d "$MIGRATIONS_DIR" ]; then
	echo "migrations : répertoire '$MIGRATIONS_DIR' absent." >&2
	exit 1
fi

# `set --` place les fichiers dans les paramètres positionnels : pas d'analyse de `ls`, et les
# noms comportant des espaces restent corrects.
set -- "$MIGRATIONS_DIR"/*.sql
if [ ! -e "$1" ]; then
	echo "migrations : aucun fichier .sql dans '$MIGRATIONS_DIR', rien à appliquer."
	exit 0
fi

# Une requête au registre, sous le rôle par défaut du runner. Sa valeur est toujours capturée par une
# AFFECTATION, jamais lue dans une condition : une panne de la base arrête alors le runner (`set -e`) au
# lieu de passer pour un registre vide.
lire() {
	psql --no-psqlrc --quiet --no-align --tuples-only --set ON_ERROR_STOP=1 --command "$1"
}

refuser() {
	echo "migrations : REFUS — $1" >&2
	echo "migrations : aucun fichier appliqué ; la base porte exactement ce que son registre décrit (docs/DAT.md §3.2 bis)." >&2
	exit 1
}

empreinte() {
	sha256sum "$1" | cut -d ' ' -f 1
}

# Une instruction d'inscription, écrite dans un fichier temporaire que `psql` lit APRÈS la migration,
# dans la même transaction. Le nom et l'empreinte y entrent tels quels : le nom a été contraint à
# `NNNN_nom.sql` (minuscules, chiffres, soulignés) et l'empreinte est l'hexadécimal de `sha256sum` —
# aucun des deux ne peut porter d'apostrophe.
INSCRIPTION=$(mktemp)
trap 'rm -f "$INSCRIPTION"' EXIT

# Écrit dans `$INSCRIPTION` l'instruction qui inscrit des fichiers. `$1` : leurs valeurs, `('nom', 'empreinte', 'mode'), …`.
ecrire_inscription() {
	printf 'insert into app.applied_migrations (file, fingerprint, mode) values %s;\n' "$1" > "$INSCRIPTION"
}

# Le NOM SEUL entre au registre ; sa forme est contrôlée avant tout usage, comme la base l'exige
# (`applied_migrations_file_check`).
for migration in "$@"; do
	nom=$(basename "$migration")
	printf '%s\n' "$nom" | grep -Eq '^[0-9]{4}_[a-z0-9_]+\.sql$' \
		|| refuser "nom de fichier hors de la forme NNNN_nom.sql : $nom"
done

# @spec INC-318 (docs/BACKLOG.md « Correctif — INC-318 »), docs/DAT.md §3.2 bis — UNE MIGRATION N'OUVRE NI NE FERME DE TRANSACTION.
# Le runner applique un fichier ET son inscription dans UNE transaction (`psql --single-transaction`). Un `begin;` ou un `commit;`
# de premier niveau dans le fichier ferme cette transaction avant l'inscription : « appliquée » ne veut plus dire « inscrite »,
# et un échec de l'inscription laisserait une migration appliquée que le passage suivant rejouerait. Onze fichiers, déjà
# inscrits, sont dans ce cas ; la liste ci-dessous est FERMÉE : aucun fichier nouveau n'y entre. Le contrôle porte sur TOUS les
# fichiers du passage, AVANT toute application : un refus ne laisse rien d'appliqué à moitié. Le motif ne prend que la ligne qui
# est, à elle seule, l'instruction — un `begin` de bloc PL/pgSQL n'a pas de point-virgule, et le `end;` qui le ferme n'est pas
# cherché. Mesuré sur les 204 migrations du dépôt : il nomme exactement ces onze.
MIGRATIONS_AVEC_TRANSACTION_PROPRE="
0034_lecture_track_transitive.sql
0035_commentaires_lot_g.sql
0036_previsualisation_exigence.sql
0037_corbeille.sql
0038_corbeille_restauration.sql
0039_versionnement_workflows.sql
0040_comparaison_versions_workflow.sql
0041_plan_remappage_cards.sql
0042_restauration_version_workflow.sql
0043_comparaison_copie_source.sql
0116_couleur_channels.sql
"
for migration in "$@"; do
	nom=$(basename "$migration")
	if grep -Eiq '^[[:space:]]*(begin([[:space:]]+transaction)?|commit|start[[:space:]]+transaction|rollback)[[:space:]]*;' "$migration"; then
		case "
$MIGRATIONS_AVEC_TRANSACTION_PROPRE" in
		*"
$nom
"*) continue ;;
		esac
		refuser "le fichier $nom ouvre ou ferme sa propre transaction (begin; / commit; / rollback;) : il fermerait celle du runner avant l'inscription au registre — retirez l'instruction, le runner enveloppe déjà chaque fichier (docs/DAT.md §3.2 bis, INC-318)"
	fi
done

# L'ancien nom SEUL : la base n'a pas reçu la `0214` (docs/SPEC-session-sso.md §17.4, décision 1108). Jamais une adoption : ce serait un rejeu complet.
ancien_seul=$(lire "select to_regclass('app.migrations_appliquees') is not null and to_regclass('app.applied_migrations') is null")
if [ "$ancien_seul" = t ]; then
	refuser "la base porte encore l'ancien registre app.migrations_appliquees et non app.applied_migrations : la migration 0214 ne l'a pas atteinte, et ce runner l'adopterait en rejouant tous les fichiers — appliquer d'abord la 0214 avec le runner de la tranche 5b (le dépôt à la révision 4b6710fc8), ou reconstruire la base de développement (./resetMe.sh)"
fi
inscrits=
registre_present=$(lire "select to_regclass('app.applied_migrations') is not null")
if [ "$registre_present" = t ]; then
	inscrits=$(lire "select file || ':' || fingerprint from app.applied_migrations order by file collate \"C\"")
fi

# Le rôle d'une migration : `postgres` par défaut, `supabase_admin` sur marqueur, rien d'autre.
role_de() {
	migration_role=$(sed -n 's/^-- @migration-role: \([a-z_][a-z_]*\)$/\1/p' "$1")
	if [ -z "$migration_role" ]; then
		migration_role=$PGUSER
	elif [ "$migration_role" != supabase_admin ]; then
		echo "migrations : rôle refusé '$migration_role' dans $(basename "$1")." >&2
		exit 1
	fi
}

appliquer() {
	# $1 : le fichier ; $2 : `inscrire` pour l'inscrire dans la même transaction.
	role_de "$1"
	if [ "${2:-}" = inscrire ]; then
		ecrire_inscription "('$(basename "$1")', '$(empreinte "$1")', 'application')"
		echo "migrations : application de $(basename "$1") (rôle $migration_role, inscrite au registre)"
		PGUSER=$migration_role psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 \
			--single-transaction --file "$1" --file "$INSCRIPTION"
	else
		echo "migrations : application de $(basename "$1") (rôle $migration_role)"
		PGUSER=$migration_role psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 \
			--single-transaction --file "$1"
	fi
}

appliques=0
if [ -z "$inscrits" ]; then
	# ADOPTION : registre absent ou vide. Tout est rejoué, puis inscrit d'un seul geste.
	echo "migrations : registre absent ou vide — adoption : rejeu complet de $# fichier(s), puis inscription."
	for migration in "$@"; do
		appliquer "$migration"
		appliques=$((appliques + 1))
	done
	# Le registre se relit APRÈS le rejeu : c'est la `0082` (sous l'ancien nom) puis la `0214` (qui le renomme) qui le créent.
	registre_present=$(lire "select to_regclass('app.applied_migrations') is not null")
	if [ "$registre_present" = t ]; then
		valeurs=
		for migration in "$@"; do
			valeurs="${valeurs:+$valeurs, }('$(basename "$migration")', '$(empreinte "$migration")', 'adoption')"
		done
		ecrire_inscription "$valeurs"
		psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 --single-transaction --file "$INSCRIPTION"
		echo "migrations : $# fichier(s) inscrit(s) au registre en mode adoption."
	else
		echo "migrations : le répertoire ne crée pas app.applied_migrations ; rien n'est inscrit."
	fi
else
	# 1. Les fichiers inscrits : présents, et de même empreinte.
	dernier=
	for ligne in $inscrits; do
		fichier=${ligne%%:*}
		attendue=${ligne#*:}
		[ -f "$MIGRATIONS_DIR/$fichier" ] \
			|| refuser "le fichier inscrit $fichier est absent du répertoire"
		[ "$(empreinte "$MIGRATIONS_DIR/$fichier")" = "$attendue" ] \
			|| refuser "le fichier inscrit $fichier a été modifié depuis son application : sa correction est une migration nouvelle (en développement, ./resetMe.sh reconstruit la base)"
		dernier=$fichier
	done
	# 2. L'ordre : un fichier non inscrit ne précède pas le dernier inscrit. Les deux listes sont en ordre
	#    d'octets (`collate "C"`, `LC_ALL=C`), celui du répertoire.
	a_appliquer=
	for migration in "$@"; do
		nom=$(basename "$migration")
		case "
$inscrits" in
		*"
$nom:"*) continue ;;
		esac
		if [ "$(printf '%s\n%s\n' "$nom" "$dernier" | LC_ALL=C sort | head -n 1)" = "$nom" ]; then
			refuser "le fichier non inscrit $nom précède le dernier fichier inscrit, $dernier"
		fi
		a_appliquer="$a_appliquer $nom"
	done
	# 3. Le delta, chaque fichier dans une seule transaction avec son inscription.
	echo "migrations : registre de $(printf '%s\n' "$inscrits" | wc -l | tr -d ' ') fichier(s) ; $(printf '%s' "$a_appliquer" | wc -w | tr -d ' ') à appliquer."
	# Les noms ne portent ni espace ni caractère spécial (forme contrôlée plus haut) : la liste se découpe
	# sans risque ; le répertoire, lui, reste entre guillemets.
	for nom in $a_appliquer; do
		appliquer "$MIGRATIONS_DIR/$nom" inscrire
		appliques=$((appliques + 1))
	done
fi

# @spec CRM-087 — le rechargement du cache est émis APRÈS toutes les migrations, une seule fois.
# `notify` n'est jamais transactionnel ; s'il échoue (base indisponible, canal absent), le passage
# reste un succès et le message est écrit sur stderr. Le rôle par défaut du runner suffit :
# `notify` ne demande aucun privilège particulier.
if psql --no-psqlrc --quiet --set ON_ERROR_STOP=1 \
	--command "notify pgrst, 'reload schema';" >/dev/null 2>&1; then
	echo "migrations : cache de schéma de PostgREST rechargé (notify pgrst)."
else
	echo "migrations : notification pgrst refusée ; recharger le cache manuellement." >&2
fi
echo "migrations : $appliques fichier(s) appliqué(s) avec succès."
