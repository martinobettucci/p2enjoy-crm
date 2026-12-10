# shellcheck shell=bash
# @spec INC-403 (docs/BACKLOG.md ; docs/INCONSISTENCY_REPORT.md) — un harnais restaure la définition VIVANTE d'un objet de base, non le texte de sa migration d'origine
# @spec docs/SPEC-test-harness.md §3.35 ; docs/JOURNAL.md décisions 1161 et 1162 ; CLAUDE.md §18 (ne pas masquer une erreur par une simulation), §9 (opérations destructives : vérifier la cible)
#
# Un harnais qui dégrade un objet de base (une fonction, une politique, un déclencheur, les droits d'une table) le restaurait en REJOUANT la migration qui l'avait créé. Si une migration ultérieure a redéfini l'objet
# (0191, 0190, 0188 pour les préférences de notification ; la 0109, la 0150… pour la recherche), le rejeu réinstalle la forme HISTORIQUE — ou échoue, la table ayant changé — et la base reste faussée pour tous les harnais
# suivants (INC-400, INC-403). Ce fichier fait l'inverse : on CAPTURE la définition vivante AVANT de dégrader, on dégrade CETTE définition, et on rend la capture.
#
# Chargée par les harnais (`source scripts/lib/restauration-vivante.sh`) ; elle n'exécute rien à l'inclusion. Elle attend `DB_CONTAINER` (le conteneur de la base) et `TRAVAIL` (un répertoire jetable).
#
#   capturer_vivant FICHIER OBJET…       écrit dans FICHIER le SQL qui rend chaque objet tel qu'il est, maintenant. Un objet qui n'existe pas fait échouer la capture (code 1) : rien n'est dégradé à l'aveugle.
#   rendre_vivant FICHIER                rejoue FICHIER ; code 1 si la base le refuse.
#   vivant_identique FICHIER OBJET…      recapture les mêmes objets et constate qu'ils sont IDENTIQUES à FICHIER (code 1 sinon) — la restauration est CONSTATÉE, jamais supposée.
#   degrader_vivant FICHIER AVANT APRES  applique à la CAPTURE la substitution AVANT → APRES (le motif doit s'y trouver UNE fois) et rejoue le résultat : la dégradation part de la définition vivante.
#
# OBJET — l'un de :
#   fonction:SCHEMA.NOM(TYPES)            ex. `fonction:public.global_search(text,integer)` — le corps ET les droits d'exécution
#   politique:SCHEMA.TABLE:NOM            ex. `politique:public.notifications:notifications_lecture`
#   declencheur:SCHEMA.TABLE:NOM          ex. `declencheur:public.notification_preferences:preferences_notifications_avant_ecriture`
#   droits-table:SCHEMA.TABLE             les privilèges de table accordés (les droits par COLONNE ne sont pas capturés : limite nommée)

_vivant_psql() {
	docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 "$@"
}

# Le SQL de capture d'UN objet, écrit sur la sortie standard ; code 1 si l'objet n'existe pas.
_vivant_un_objet() {
	local objet=$1 genre reste schema_table nom resultat
	genre=${objet%%:*}
	reste=${objet#*:}
	case "$genre" in
		fonction)
			# Le corps : `pg_get_functiondef` rend un `create or replace function` complet. Les droits : tout est retiré, puis les droits d'exécution VIVANTS sont accordés — `create or replace` en conserve l'ACL, mais une
			# dégradation qui l'a changée doit être défaite.
			resultat=$(_vivant_psql -c "select pg_get_functiondef('$reste'::regprocedure) || ';'
				|| E'\nrevoke all on function ' || '$reste'::regprocedure || ' from public, anon, authenticated, service_role;'
				|| coalesce((select E'\n' || string_agg(format('grant execute on function %s to %s;', p.oid::regprocedure,
				     case a.grantee when 0 then 'public' else quote_ident(r.rolname) end), E'\n')
				   from pg_proc p
				   cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
				   left join pg_roles r on r.oid = a.grantee
				  where p.oid = '$reste'::regprocedure and a.privilege_type = 'EXECUTE' and a.grantee <> p.proowner), '');") || return 1
			;;
		politique)
			schema_table=${reste%%:*}; nom=${reste#*:}
			resultat=$(_vivant_psql -c "select format('drop policy if exists %I on %s;' || E'\n' || 'create policy %I on %s as %s for %s to %s%s%s;',
				p.polname, p.polrelid::regclass, p.polname, p.polrelid::regclass,
				case when p.polpermissive then 'permissive' else 'restrictive' end,
				case p.polcmd when 'r' then 'select' when 'a' then 'insert' when 'w' then 'update' when 'd' then 'delete' else 'all' end,
				(select string_agg(case when x = 0 then 'public' else quote_ident(pg_get_userbyid(x)) end, ', ') from unnest(p.polroles) x),
				case when p.polqual is not null then E'\n  using (' || pg_get_expr(p.polqual, p.polrelid) || ')' else '' end,
				case when p.polwithcheck is not null then E'\n  with check (' || pg_get_expr(p.polwithcheck, p.polrelid) || ')' else '' end)
				from pg_policy p where p.polrelid = '$schema_table'::regclass and p.polname = '$nom';") || return 1
			;;
		declencheur)
			schema_table=${reste%%:*}; nom=${reste#*:}
			resultat=$(_vivant_psql -c "select format('drop trigger if exists %I on %s;', tgname, tgrelid::regclass) || E'\n' || pg_get_triggerdef(oid) || ';'
				from pg_trigger where tgrelid = '$schema_table'::regclass and tgname = '$nom' and not tgisinternal;") || return 1
			;;
		droits-table)
			resultat=$(_vivant_psql -c "select format('revoke all on table %s from public, anon, authenticated, service_role;', '$reste'::regclass)
				|| coalesce((select E'\n' || string_agg(format('grant %s on table %s to %s;', a.privilege_type, c.oid::regclass,
				     case a.grantee when 0 then 'public' else quote_ident(r.rolname) end), E'\n' order by a.privilege_type, r.rolname)
				   from pg_class c
				   cross join lateral aclexplode(coalesce(c.relacl, acldefault('r', c.relowner))) a
				   left join pg_roles r on r.oid = a.grantee
				  where c.oid = '$reste'::regclass and a.grantee <> c.relowner), '');") || return 1
			;;
		*)
			printf 'objet inconnu : %s\n' "$objet" >&2
			return 1
			;;
	esac
	if [ -z "$resultat" ]; then
		printf 'objet absent de la base : %s\n' "$objet" >&2
		return 1
	fi
	printf '%s\n\n' "$resultat"
}

capturer_vivant() {
	local fichier=$1 objet
	shift
	# Le chemin de recherche est FIXÉ en tête de capture : les noms rendus par `regclass`/`regprocedure` s'écrivent sans schéma pour `public`, et le rejeu doit les lire comme la capture les a écrits.
	printf 'set search_path = public, pg_catalog;\n\n' >"$fichier"
	for objet in "$@"; do
		{ printf -- '-- %s\n' "$objet"; _vivant_un_objet "$objet"; } >>"$fichier" || { printf 'capture impossible : %s\n' "$objet" >&2; return 1; }
	done
}

# LE SQL PASSE PAR L'ENTRÉE STANDARD, jamais par `-f` : `psql` tourne DANS le conteneur de la base, qui ne voit pas les fichiers temporaires de l'hôte (« No such file or directory », relevé au premier rejeu de `verify-recherche`).
rendre_vivant() {
	_vivant_psql <"$1" >/dev/null
}

vivant_identique() {
	local fichier=$1 refaite
	shift
	refaite=$(mktemp "${TRAVAIL:-/tmp}/vivant-refaite.XXXXXX")
	capturer_vivant "$refaite" "$@" || { rm -f "$refaite"; return 1; }
	if cmp -s "$fichier" "$refaite"; then rm -f "$refaite"; return 0; fi
	rm -f "$refaite"
	return 1
}

# La dégradation part de la définition VIVANTE capturée : la substitution doit y trouver son motif UNE fois — une substitution qui n'a rien changé laisserait le produit intact et ferait accuser la suite à tort.
degrader_vivant() {
	local fichier=$1 avant=$2 apres=$3 degradee
	degradee=$(mktemp "${TRAVAIL:-/tmp}/vivant-degradee.XXXXXX")
	if ! python3 - "$fichier" "$degradee" "$avant" "$apres" <<-'PY'
		import io, sys
		source, cible, avant, apres = sys.argv[1:5]
		texte = io.open(source, encoding='utf-8').read()
		if texte.count(avant) != 1:
		    sys.exit(f"motif absent ou ambigu dans la définition vivante ({texte.count(avant)} occurrence(s))")
		io.open(cible, 'w', encoding='utf-8').write(texte.replace(avant, apres))
	PY
	then
		rm -f "$degradee"
		return 1
	fi
	if ! _vivant_psql <"$degradee" >/dev/null 2>"$degradee.err"; then
		cat "$degradee.err" >&2
		rm -f "$degradee" "$degradee.err"
		return 2
	fi
	rm -f "$degradee" "$degradee.err"
}
