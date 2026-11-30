-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot J » du backlog, décisions 658, 1004, 1050 et 1076) : l'assistant IA en anglais, DE BOUT EN BOUT — les deux tables
--       (`suggestions_ia` -> `ai_suggestions`, `suggestions_ia_revisions` -> `ai_suggestion_revisions`), leurs colonnes, contraintes et déclencheurs, les VALEURS stockées
--       (portée, statut, origine, derniers échecs des DEUX tables), les PROPOSITIONS stockées (format `version: 1` -> `2`), les défauts de chaque révision, les fonctions
--       et les politiques du domaine, la tâche `pg_cron` et les secrets du coffre de la passe des pastilles
-- @spec docs/SPEC-ia.md §18 ; docs/SCHEMA.md, « Migration `0213` » ; docs/DAT.md §12 bis (règles 1 à 10) ; docs/PROD_MIGRATIONS.md ; docs/JOURNAL.md décisions 1076 et 1077
--
-- CE QUE CETTE MIGRATION FAIT, DANS UNE SEULE TRANSACTION (le runner la rejoue en bloc ; REJOUABLE : la garde d'ensemble R3, voir §1, la rend sans effet sur une base où elle est acquise) :
--   1. relève ce qu'elle va convertir et REFUSE une valeur, un code, une clé ou une version hors des listes connues : une ligne d'un état que la contrainte aurait dû interdire
--      ne se convertit pas en silence ;
--   2. retire les contraintes qui portent des valeurs et les quatre déclencheurs, puis renomme les tables, les colonnes, les contraintes, les index ;
--   3. CONVERTIT les valeurs, les propositions (récursif, exact : aucune clé ni valeur perdue) et les défauts — une BIJECTION, vérifiée par les comptes, par l'empreinte des
--      colonnes qui ne changent pas et par la conversion inverse de chaque proposition — PUIS repose les contraintes avec les valeurs nouvelles et les déclencheurs ;
--   4. remplace les onze fonctions renommées (`drop` puis `create`) avec leurs PRIVILÈGES, un par un, tels que relevés ; reprend, par `create or replace`, les cinq qui
--      gardent leur nom ; renomme les cinq politiques, la tâche `pg_cron` et les secrets du coffre (la valeur d'un secret ne change JAMAIS) ;
--   5. VÉRIFIE qu'aucun ancien nom ne subsiste (corps, coffre, tâches, valeurs stockées, clés de propositions, codes de défauts) : il fait ÉCHOUER la migration au lieu de
--      laisser un domaine à demi converti.
--
-- Les révisions sont tenues immuables par déclencheur : la conversion est la SEULE écriture permise sur elles, un renommage de clés et de codes sans changement de sens
-- (les déclencheurs sont absents le temps de la conversion, dans la même transaction). Les messages d'exception PARTAGÉS avec le domaine des workflows
-- (`authentification requise`, `workflow archive`) ne changent pas : lot 7.
--
-- RETOUR ARRIÈRE : `supabase/rollback/0213_assistant_ia_anglais.inverse.sql` (hors du runner), avec la fonction `ia`, la webapp, le simulateur et le seed précédents.

-- =============================================================================================
-- 1. Le relevé, et le refus d'une valeur inconnue
-- =============================================================================================

-- GARDE D'ENSEMBLE (docs/SPEC-test-harness.md §3.24, R3 ; décisions 1056 et 1066, comme 0208 et 0211) : le corps de ce fichier ne se joue que si son effet n'est pas encore
-- acquis (`public.suggestions_ia` existe encore). Sur une base où il est acquis — le rejeu doublé de `verify-migrations.sh`, une adoption —, il ne change RIEN ; sur une base
-- qui précède, il s'applique tel quel. Le runner joue chaque fichier par `psql --single-transaction --file` : les commandes `\if` y sont de règle.
select pg_catalog.to_regclass('public.suggestions_ia') is not null as a_appliquer \gset
\if :a_appliquer

create function pg_temp.i4_conv_proposal(p jsonb) returns jsonb language plpgsql as $f$
declare
	sortie jsonb := '{}'::jsonb;
	k text; v jsonb; nk text; elt jsonb; items jsonb; nelt jsonb; ik text; iv jsonb; nik text;
begin
	if p ->> 'version' is distinct from '1' then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = 'version de proposition inattendue';
	end if;
	for k, v in select * from pg_catalog.jsonb_each(p) loop
		nk := case k when 'version' then 'version' when 'workflow' then 'workflow' when 'noeuds' then 'nodes' when 'etapes' then 'steps' when 'transitions' then 'transitions' when 'champs' then 'fields' when 'regles' then 'rules' when 'exigences' then 'required_fields' when 'exigences_communes' then 'required_common_fields' when 'remappages' then 'remappings' else null end;
		if nk is null then
			raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé de proposition inconnue : %s', k);
		end if;
		if k = 'version' then
			sortie := sortie || pg_catalog.jsonb_build_object('version', 2::integer);
		elsif k = 'workflow' then
			nelt := '{}'::jsonb;
			for ik, iv in select * from pg_catalog.jsonb_each(v) loop
				nik := case ik when 'nom' then 'name' else null end;
				if nik is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé inconnue dans workflow : %s', ik); end if;
				nelt := nelt || pg_catalog.jsonb_build_object(nik, iv);
			end loop;
			sortie := sortie || pg_catalog.jsonb_build_object('workflow', nelt);
		else
			items := '[]'::jsonb;
			for elt in select value from pg_catalog.jsonb_array_elements(v) loop
				if pg_catalog.jsonb_typeof(elt) <> 'object' then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('élément non objet dans %s', k); end if;
				nelt := '{}'::jsonb;
				for ik, iv in select * from pg_catalog.jsonb_each(elt) loop
					nik := case k
						when 'workflow' then case ik when 'nom' then 'name' else null end
						when 'noeuds' then case ik when 'cle' then 'key' when 'libelle' then 'label' when 'nature' then 'nature' when 'probabilite' then 'probability' else null end
						when 'etapes' then case ik when 'noeud' then 'node' when 'initiale' then 'is_initial' when 'label' then 'label' when 'probability' then 'probability' else null end
						when 'transitions' then case ik when 'de' then 'from' when 'vers' then 'to' when 'libelle' then 'label' when 'commentaire_requis' then 'require_comment' else null end
						when 'champs' then case ik when 'cle' then 'key' when 'libelle' then 'label' when 'type' then 'type' when 'choix' then 'options' when 'devise' then 'currency' when 'aide' then 'help_text' else null end
						when 'regles' then case ik when 'champ' then 'field' when 'etape' then 'step' when 'visibilite' then 'visibility' else null end
						when 'exigences' then case ik when 'de' then 'from' when 'vers' then 'to' when 'champ' then 'field' else null end
						when 'exigences_communes' then case ik when 'de' then 'from' when 'vers' then 'to' when 'champ' then 'field' else null end
						when 'remappages' then case ik when 'de' then 'from' when 'vers' then 'to' else null end
					end;
					if nik is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé inconnue dans %s : %s', k, ik); end if;
					nelt := nelt || pg_catalog.jsonb_build_object(nik, iv);
				end loop;
				items := items || pg_catalog.jsonb_build_array(nelt);
			end loop;
			sortie := sortie || pg_catalog.jsonb_build_object(nk, items);
		end if;
	end loop;
	return sortie;
end;
$f$;

create function pg_temp.i4_conv_path(c text) returns text language plpgsql as $f$
declare
	parts text[] := pg_catalog.string_to_array(c, '.'); r text[]; racine text; seg text; idx text; nouvelle text; sortie text[] := '{}';
	i integer; nroot text;
begin
	if c is null then return null; end if;
	for i in 1 .. pg_catalog.array_length(parts, 1) loop
		r := pg_catalog.regexp_match(parts[i], '^([a-z_]+)(\[[0-9]+\])?$');
		if r is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('chemin de défaut inconnu : %s', c); end if;
		seg := r[1]; idx := coalesce(r[2], '');
		if i = 1 then
			nroot := case seg when 'version' then 'version' when 'workflow' then 'workflow' when 'noeuds' then 'nodes' when 'etapes' then 'steps' when 'transitions' then 'transitions' when 'champs' then 'fields' when 'regles' then 'rules' when 'exigences' then 'required_fields' when 'exigences_communes' then 'required_common_fields' when 'remappages' then 'remappings' else null end;
			nouvelle := nroot;
			racine := seg;
		else
			nouvelle := case racine
								when 'workflow' then case seg when 'nom' then 'name' else null end
				when 'noeuds' then case seg when 'cle' then 'key' when 'libelle' then 'label' when 'nature' then 'nature' when 'probabilite' then 'probability' else null end
				when 'etapes' then case seg when 'noeud' then 'node' when 'initiale' then 'is_initial' when 'label' then 'label' when 'probability' then 'probability' else null end
				when 'transitions' then case seg when 'de' then 'from' when 'vers' then 'to' when 'libelle' then 'label' when 'commentaire_requis' then 'require_comment' else null end
				when 'champs' then case seg when 'cle' then 'key' when 'libelle' then 'label' when 'type' then 'type' when 'choix' then 'options' when 'devise' then 'currency' when 'aide' then 'help_text' else null end
				when 'regles' then case seg when 'champ' then 'field' when 'etape' then 'step' when 'visibilite' then 'visibility' else null end
				when 'exigences' then case seg when 'de' then 'from' when 'vers' then 'to' when 'champ' then 'field' else null end
				when 'exigences_communes' then case seg when 'de' then 'from' when 'vers' then 'to' when 'champ' then 'field' else null end
				when 'remappages' then case seg when 'de' then 'from' when 'vers' then 'to' else null end
			end;
		end if;
		if nouvelle is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('segment de chemin inconnu : %s dans %s', seg, c); end if;
		sortie := sortie || (nouvelle || idx);
	end loop;
	return pg_catalog.array_to_string(sortie, '.');
end;
$f$;

create function pg_temp.i4_conv_defect(d jsonb) returns jsonb language plpgsql as $f$
declare
	ncode text; vk text; vv jsonb; nvk text; nvals jsonb := '{}'::jsonb; k text;
begin
	for k in select * from pg_catalog.jsonb_object_keys(d) loop
		if k not in ('code', 'chemin', 'valeurs') then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé de défaut inconnue : %s', k); end if;
	end loop;
	ncode := case d ->> 'code' when 'nom_absent' then 'name_missing' when 'noeud_en_double' then 'node_duplicate' when 'noeud_inconnu' then 'node_unknown' when 'noeud_inutilise' then 'node_unused' when 'noeud_archive' then 'node_archived' when 'noeud_deja_au_catalogue' then 'node_already_in_catalog' when 'nature_invalide' then 'nature_invalid' when 'aucune_etape' then 'no_step' when 'etape_initiale' then 'initial_step_count' when 'etape_en_double' then 'step_duplicate' when 'probabilite_invalide' then 'probability_invalid' when 'transition_sans_libelle' then 'transition_label_missing' when 'transition_etape_absente' then 'transition_step_missing' when 'transition_en_double' then 'transition_duplicate' when 'transition_boucle' then 'transition_loop' when 'regle_champ_absent' then 'rule_field_missing' when 'regle_etape_absente' then 'rule_step_missing' when 'regle_en_double' then 'rule_duplicate' when 'exigence_champ_absent' then 'required_field_missing' when 'exigence_transition_absente' then 'required_field_transition_missing' when 'exigence_en_double' then 'required_field_duplicate' when 'exigence_commune_transition_absente' then 'required_common_field_transition_missing' when 'exigence_champ_commun_absent' then 'required_common_field_missing' when 'exigence_commune_en_double' then 'required_common_field_duplicate' when 'remappage_requis' then 'remapping_required' when 'remappage_origine_inconnue' then 'remapping_source_unknown' when 'remappage_cible_absente' then 'remapping_target_missing' when 'remappage_en_double' then 'remapping_duplicate' when 'libelle_absent' then 'label_missing' when 'cle_invalide' then 'key_invalid' when 'type_inconnu' then 'type_unknown' when 'type_non_modifiable' then 'type_not_editable' when 'choix_requis' then 'options_required' when 'choix_invalide' then 'options_invalid' when 'devise_requise' then 'currency_required' when 'champ_en_double' then 'field_duplicate' when 'visibilite_invalide' then 'visibility_invalid' else (case when d ->> 'code' in ('common_field', 'native_field', 'step_probability_invalid') then d ->> 'code' else null end) end;
	if ncode is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('code de défaut inconnu : %s', d ->> 'code'); end if;
	for vk, vv in select * from pg_catalog.jsonb_each(coalesce(d -> 'valeurs', '{}'::jsonb)) loop
		nvk := case when false then (case when vk in ('nature', 'type', 'key', 'native', 'common_key', 'common_label') or vk in ('count', 'cards') then vk else null end)
		            else (case vk when 'cle' then 'key' when 'de' then 'from' when 'vers' then 'to' when 'champ' then 'field' when 'etape' then 'step' when 'choix' then 'options' when 'visibilite' then 'visibility' when 'nombre' then 'count' when 'affaires' then 'cards' else (case when vk in ('nature', 'type', 'key', 'native', 'common_key', 'common_label') then vk else null end) end) end;
		if nvk is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé de valeurs de défaut inconnue : %s', vk); end if;
		nvals := nvals || pg_catalog.jsonb_build_object(nvk, vv);
	end loop;
	return pg_catalog.jsonb_build_object('code', ncode, 'path', pg_temp.i4_conv_path(d ->> 'chemin'), 'values', nvals);
end;
$f$;

do $$
declare
	hors integer;
	n_sugg integer; n_rev integer; n_eval integer;
begin
	select pg_catalog.count(*) into n_sugg from public.suggestions_ia;
	select pg_catalog.count(*) into n_rev from public.suggestions_ia_revisions;
	select pg_catalog.count(*) into n_eval from public.mail_label_evaluations;
	select pg_catalog.count(*) into hors from public.suggestions_ia
	 where portee not in ('workflow', 'etapes', 'transitions', 'champs') or statut not in ('en_revue', 'acceptee', 'abandonnee')
	    or (derniere_erreur is not null and derniere_erreur not in ('delai_depasse', 'serveur_injoignable', 'cle_refusee', 'reponse_invalide'));
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s suggestion(s) hors des listes fermées', hors);
	end if;
	select pg_catalog.count(*) into hors from public.suggestions_ia_revisions where origine not in ('ia', 'correction');
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s révision(s) d''origine inconnue', hors);
	end if;
	select pg_catalog.count(*) into hors from public.mail_label_evaluations where last_error is not null and last_error not in ('delai_depasse', 'serveur_injoignable', 'cle_refusee', 'reponse_invalide');
	if hors > 0 then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('%s évaluation(s) d''échec inconnu', hors);
	end if;
	-- chaque proposition et chaque défaut DOIT se convertir : la conversion de contrôle lève sur une clé, un code ou une version inconnus (le résultat est jeté ici)
	perform pg_temp.i4_conv_proposal(r.proposition) from public.suggestions_ia_revisions r;
	perform pg_temp.i4_conv_defect(e) from public.suggestions_ia_revisions r, pg_catalog.jsonb_array_elements(r.defauts) e;
	perform pg_catalog.set_config('inc286l4.suggestions', n_sugg::text, true);
	perform pg_catalog.set_config('inc286l4.revisions', n_rev::text, true);
	perform pg_catalog.set_config('inc286l4.evaluations', n_eval::text, true);
	-- l'empreinte des colonnes qui ne changent pas, et celle des valeurs (avant)
	perform pg_catalog.set_config('inc286l4.empreinte', coalesce((
		select pg_catalog.md5(pg_catalog.string_agg(pg_catalog.concat_ws('|', r.id, r.suggestion_id, r.workspace_id, r.numero, r.created_by, r.created_at,
		       r.modele, r.jetons_entree, r.jetons_sortie, r.duree_ms, r.consigne), E'\n' order by r.id)) from public.suggestions_ia_revisions r), ''), true);
	perform pg_catalog.set_config('inc286l4.empreinte_s', coalesce((
		select pg_catalog.md5(pg_catalog.string_agg(pg_catalog.concat_ws('|', s.id, s.workspace_id, s.workflow_id, s.demande, s.empreinte_initiale, s.generation_depuis,
		       s.version_retour_id, s.workflow_cree_id, s.created_by, s.decided_by, s.created_at, s.decided_at), E'\n' order by s.id)) from public.suggestions_ia s), ''), true);
	perform pg_catalog.set_config('inc286l4.nb_defauts', coalesce((select pg_catalog.sum(pg_catalog.jsonb_array_length(r.defauts)) from public.suggestions_ia_revisions r), 0)::text, true);
	perform pg_catalog.set_config('inc286l4.par_statut', coalesce((select pg_catalog.string_agg(statut || '=' || n, ',' order by statut) from (select statut, pg_catalog.count(*) n from public.suggestions_ia group by statut) x), ''), true);
end;
$$;


-- =============================================================================================
-- 2. Les contraintes de valeurs, les déclencheurs, puis les noms
-- =============================================================================================

alter table public.suggestions_ia drop constraint suggestions_ia_decision_check;
alter table public.suggestions_ia drop constraint suggestions_ia_erreur_check;
alter table public.suggestions_ia drop constraint suggestions_ia_portee_check;
alter table public.suggestions_ia drop constraint suggestions_ia_statut_check;
alter table public.suggestions_ia_revisions drop constraint suggestions_ia_revisions_mesures_check;
alter table public.suggestions_ia_revisions drop constraint suggestions_ia_revisions_origine_check;
alter table public.mail_label_evaluations drop constraint mail_label_evaluations_last_error_check;
drop trigger suggestions_ia_avant_creation on public.suggestions_ia;
drop trigger suggestions_ia_avant_maj on public.suggestions_ia;
drop trigger suggestions_ia_revisions_avant_creation on public.suggestions_ia_revisions;
drop trigger suggestions_ia_revisions_immuables on public.suggestions_ia_revisions;

alter table public.suggestions_ia rename to ai_suggestions;
alter table public.suggestions_ia_revisions rename to ai_suggestion_revisions;

alter table public.ai_suggestions rename column portee to scope;
alter table public.ai_suggestions rename column demande to request;
alter table public.ai_suggestions rename column statut to status;
alter table public.ai_suggestions rename column empreinte_initiale to initial_fingerprint;
alter table public.ai_suggestions rename column generation_depuis to generating_since;
alter table public.ai_suggestions rename column derniere_erreur to last_error;
alter table public.ai_suggestions rename column version_retour_id to rollback_version_id;
alter table public.ai_suggestions rename column workflow_cree_id to created_workflow_id;
alter table public.ai_suggestion_revisions rename column numero to number;
alter table public.ai_suggestion_revisions rename column origine to origin;
alter table public.ai_suggestion_revisions rename column consigne to instruction;
alter table public.ai_suggestion_revisions rename column proposition to proposal;
alter table public.ai_suggestion_revisions rename column defauts to defects;
alter table public.ai_suggestion_revisions rename column modele to model;
alter table public.ai_suggestion_revisions rename column jetons_entree to input_tokens;
alter table public.ai_suggestion_revisions rename column jetons_sortie to output_tokens;
alter table public.ai_suggestion_revisions rename column duree_ms to duration_ms;

alter table public.ai_suggestions rename constraint suggestions_ia_cible_check to ai_suggestions_target_check;
alter table public.ai_suggestions rename constraint suggestions_ia_created_by_fkey to ai_suggestions_created_by_fkey;
alter table public.ai_suggestions rename constraint suggestions_ia_decided_by_fkey to ai_suggestions_decided_by_fkey;
alter table public.ai_suggestions rename constraint suggestions_ia_demande_check to ai_suggestions_request_check;
alter table public.ai_suggestions rename constraint suggestions_ia_empreinte_check to ai_suggestions_initial_fingerprint_check;
alter table public.ai_suggestions rename constraint suggestions_ia_id_workspace_id_key to ai_suggestions_id_workspace_id_key;
alter table public.ai_suggestions rename constraint suggestions_ia_pkey to ai_suggestions_pkey;
alter table public.ai_suggestions rename constraint suggestions_ia_version_retour_id_fkey to ai_suggestions_rollback_version_id_fkey;
alter table public.ai_suggestions rename constraint suggestions_ia_workflow_cree_id_fkey to ai_suggestions_created_workflow_id_fkey;
alter table public.ai_suggestions rename constraint suggestions_ia_workflow_id_workspace_id_fkey to ai_suggestions_workflow_id_workspace_id_fkey;
alter table public.ai_suggestions rename constraint suggestions_ia_workspace_id_fkey to ai_suggestions_workspace_id_fkey;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_consigne_check to ai_suggestion_revisions_instruction_check;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_created_by_fkey to ai_suggestion_revisions_created_by_fkey;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_defauts_check to ai_suggestion_revisions_defects_check;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_numero_check to ai_suggestion_revisions_number_check;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_pkey to ai_suggestion_revisions_pkey;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_proposition_check to ai_suggestion_revisions_proposal_check;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_suggestion_fkey to ai_suggestion_revisions_suggestion_fkey;
alter table public.ai_suggestion_revisions rename constraint suggestions_ia_revisions_suggestion_id_numero_key to ai_suggestion_revisions_suggestion_id_number_key;

-- =============================================================================================
-- 3. La conversion : valeurs, propositions, défauts (les déclencheurs d'ajout seul et de gel sont absents)
-- =============================================================================================

update public.ai_suggestions set
	scope = case scope when 'etapes' then 'steps' when 'champs' then 'fields' else scope end,
	status = case status when 'en_revue' then 'in_review' when 'acceptee' then 'accepted' when 'abandonnee' then 'abandoned' else status end,
	last_error = case last_error when 'delai_depasse' then 'timeout' when 'serveur_injoignable' then 'server_unreachable' when 'cle_refusee' then 'key_rejected' when 'reponse_invalide' then 'invalid_response' else last_error end;
update public.ai_suggestion_revisions r set
	origin = case origin when 'ia' then 'ai' else origin end,
	proposal = pg_temp.i4_conv_proposal(proposal),
	defects = coalesce((select pg_catalog.jsonb_agg(pg_temp.i4_conv_defect(e.d) order by e.ord) from pg_catalog.jsonb_array_elements(r.defects) with ordinality as e (d, ord)), '[]'::jsonb);
update public.mail_label_evaluations set last_error = case last_error when 'delai_depasse' then 'timeout' when 'serveur_injoignable' then 'server_unreachable' when 'cle_refusee' then 'key_rejected' when 'reponse_invalide' then 'invalid_response' else last_error end where last_error is not null;

-- La preuve de la conversion : les comptes, l'empreinte des colonnes intactes et la conversion inverse de CHAQUE proposition.

create function pg_temp.i4_unconv_proposal(p jsonb) returns jsonb language plpgsql as $f$
declare
	sortie jsonb := '{}'::jsonb;
	k text; v jsonb; nk text; elt jsonb; items jsonb; nelt jsonb; ik text; iv jsonb; nik text;
begin
	if p ->> 'version' is distinct from '2' then
		raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = 'version de proposition inattendue';
	end if;
	for k, v in select * from pg_catalog.jsonb_each(p) loop
		nk := case k when 'version' then 'version' when 'workflow' then 'workflow' when 'nodes' then 'noeuds' when 'steps' then 'etapes' when 'transitions' then 'transitions' when 'fields' then 'champs' when 'rules' then 'regles' when 'required_fields' then 'exigences' when 'required_common_fields' then 'exigences_communes' when 'remappings' then 'remappages' else null end;
		if nk is null then
			raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé de proposition inconnue : %s', k);
		end if;
		if k = 'version' then
			sortie := sortie || pg_catalog.jsonb_build_object('version', 1::integer);
		elsif k = 'workflow' then
			nelt := '{}'::jsonb;
			for ik, iv in select * from pg_catalog.jsonb_each(v) loop
				nik := case ik when 'name' then 'nom' else null end;
				if nik is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé inconnue dans workflow : %s', ik); end if;
				nelt := nelt || pg_catalog.jsonb_build_object(nik, iv);
			end loop;
			sortie := sortie || pg_catalog.jsonb_build_object('workflow', nelt);
		else
			items := '[]'::jsonb;
			for elt in select value from pg_catalog.jsonb_array_elements(v) loop
				if pg_catalog.jsonb_typeof(elt) <> 'object' then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('élément non objet dans %s', k); end if;
				nelt := '{}'::jsonb;
				for ik, iv in select * from pg_catalog.jsonb_each(elt) loop
					nik := case k
						when 'workflow' then case ik when 'name' then 'nom' else null end
						when 'nodes' then case ik when 'key' then 'cle' when 'label' then 'libelle' when 'nature' then 'nature' when 'probability' then 'probabilite' else null end
						when 'steps' then case ik when 'node' then 'noeud' when 'is_initial' then 'initiale' when 'label' then 'label' when 'probability' then 'probability' else null end
						when 'transitions' then case ik when 'from' then 'de' when 'to' then 'vers' when 'label' then 'libelle' when 'require_comment' then 'commentaire_requis' else null end
						when 'fields' then case ik when 'key' then 'cle' when 'label' then 'libelle' when 'type' then 'type' when 'options' then 'choix' when 'currency' then 'devise' when 'help_text' then 'aide' else null end
						when 'rules' then case ik when 'field' then 'champ' when 'step' then 'etape' when 'visibility' then 'visibilite' else null end
						when 'required_fields' then case ik when 'from' then 'de' when 'to' then 'vers' when 'field' then 'champ' else null end
						when 'required_common_fields' then case ik when 'from' then 'de' when 'to' then 'vers' when 'field' then 'champ' else null end
						when 'remappings' then case ik when 'from' then 'de' when 'to' then 'vers' else null end
					end;
					if nik is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé inconnue dans %s : %s', k, ik); end if;
					nelt := nelt || pg_catalog.jsonb_build_object(nik, iv);
				end loop;
				items := items || pg_catalog.jsonb_build_array(nelt);
			end loop;
			sortie := sortie || pg_catalog.jsonb_build_object(nk, items);
		end if;
	end loop;
	return sortie;
end;
$f$;


do $$
declare
	empreinte text; empreinte_s text; n integer; par_statut text; hors integer;
begin
	select coalesce(pg_catalog.md5(pg_catalog.string_agg(pg_catalog.concat_ws('|', r.id, r.suggestion_id, r.workspace_id, r.number, r.created_by, r.created_at,
	       r.model, r.input_tokens, r.output_tokens, r.duration_ms, r.instruction), E'\n' order by r.id)), '') into empreinte from public.ai_suggestion_revisions r;
	if empreinte is distinct from pg_catalog.current_setting('inc286l4.empreinte') then
		raise exception 'inc286_empreinte_differente' using errcode = 'P0001', detail = 'les colonnes qui ne changent pas ont changé (révisions)';
	end if;
	select coalesce(pg_catalog.md5(pg_catalog.string_agg(pg_catalog.concat_ws('|', s.id, s.workspace_id, s.workflow_id, s.request, s.initial_fingerprint, s.generating_since,
	       s.rollback_version_id, s.created_workflow_id, s.created_by, s.decided_by, s.created_at, s.decided_at), E'\n' order by s.id)), '') into empreinte_s from public.ai_suggestions s;
	if empreinte_s is distinct from pg_catalog.current_setting('inc286l4.empreinte_s') then
		raise exception 'inc286_empreinte_differente' using errcode = 'P0001', detail = 'les colonnes qui ne changent pas ont changé (suggestions)';
	end if;
	select pg_catalog.count(*) into n from public.ai_suggestion_revisions;
	if n::text is distinct from pg_catalog.current_setting('inc286l4.revisions') then
		raise exception 'inc286_comptes_differents' using errcode = 'P0001', detail = 'le nombre de révisions a changé';
	end if;
	select coalesce(pg_catalog.sum(pg_catalog.jsonb_array_length(r.defects)), 0) into n from public.ai_suggestion_revisions r;
	if n::text is distinct from pg_catalog.current_setting('inc286l4.nb_defauts') then
		raise exception 'inc286_comptes_differents' using errcode = 'P0001', detail = 'le nombre de défauts a changé';
	end if;
	select coalesce(pg_catalog.string_agg(status || '=' || c, ',' order by status), '') into par_statut
	  from (select case status when 'in_review' then 'en_revue' when 'accepted' then 'acceptee' when 'abandoned' then 'abandonnee' else status end as status, pg_catalog.count(*) c from public.ai_suggestions group by status) x;
	if par_statut is distinct from pg_catalog.current_setting('inc286l4.par_statut') then
		raise exception 'inc286_comptes_differents' using errcode = 'P0001', detail = 'les comptes par statut ont changé';
	end if;
	-- chaque proposition convertie revient, par la conversion inverse, à une proposition de version 1 qui se reconvertit à l'identique
	select pg_catalog.count(*) into hors from public.ai_suggestion_revisions r
	 where pg_temp.i4_conv_proposal(pg_temp.i4_unconv_proposal(r.proposal)) is distinct from r.proposal;
	if hors > 0 then
		raise exception 'inc286_proposition_differente' using errcode = 'P0001', detail = pg_catalog.format('%s proposition(s) ne se reconvertissent pas à l''identique', hors);
	end if;
end;
$$;


-- =============================================================================================
-- 4. Les contraintes reposées avec les valeurs nouvelles
-- =============================================================================================

alter table public.ai_suggestions add constraint ai_suggestions_decision_check CHECK (((status = 'in_review'::text) = (decided_at IS NULL)));
alter table public.ai_suggestions add constraint ai_suggestions_last_error_check CHECK (((last_error IS NULL) OR (last_error = ANY (ARRAY['timeout'::text, 'server_unreachable'::text, 'key_rejected'::text, 'invalid_response'::text]))));
alter table public.ai_suggestions add constraint ai_suggestions_scope_check CHECK ((scope = ANY (ARRAY['workflow'::text, 'steps'::text, 'transitions'::text, 'fields'::text])));
alter table public.ai_suggestions add constraint ai_suggestions_status_check CHECK ((status = ANY (ARRAY['in_review'::text, 'accepted'::text, 'abandoned'::text])));
alter table public.ai_suggestion_revisions add constraint ai_suggestion_revisions_measures_check CHECK ( CASE origin WHEN 'ai'::text THEN ((model IS NOT NULL) AND (input_tokens >= 0) AND (output_tokens >= 0) AND (duration_ms >= 0)) ELSE ((model IS NULL) AND (input_tokens IS NULL) AND (output_tokens IS NULL) AND (duration_ms IS NULL)) END);
alter table public.ai_suggestion_revisions add constraint ai_suggestion_revisions_origin_check CHECK ((origin = ANY (ARRAY['ai'::text, 'correction'::text])));
alter table public.mail_label_evaluations add constraint mail_label_evaluations_last_error_check check (last_error = any (array['timeout', 'server_unreachable', 'key_rejected', 'invalid_response']));

-- =============================================================================================
-- 5. Les fonctions (privilèges relevés au catalogue, un par un), les déclencheurs, les politiques, la tâche, le coffre
-- =============================================================================================

drop function public.accepter_suggestion_ia(uuid);
CREATE FUNCTION public.accept_ai_suggestion(p_suggestion uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	appelant      uuid := auth.uid();
	la_suggestion public.ai_suggestions%rowtype;
	espace        uuid;
	proposal   jsonb;
	defects       jsonb;
	le_workflow   uuid;
	nodes        jsonb := '{}'::jsonb;
	steps        jsonb := '{}'::jsonb;
	aretes        jsonb := '{}'::jsonb;
	fields        jsonb := '{}'::jsonb;
	e             record;
	identifiant   uuid;
	options       jsonb;
	le_vivant     public.workflows;
	derniere      public.workflow_versions;
	point_retour  public.workflow_versions;
	doc           jsonb;
	remappings    jsonb;
	le_noeud      uuid;
	surcharges    jsonb;
begin
	-- 1. Appelant authentifié.
	if appelant is null then
		raise exception 'authentification requise' using errcode = '42501';
	end if;

	-- 2. La suggestion existe ET l'appelant administre son espace — indiscernables. `PT404` : PostgREST rend HTTP
	--    500 pour `P0002`, MESURÉ le 2026-10-02 par l'API aux jetons du commercial et de la lectrice ; un refus qui
	--    se lirait comme une panne du serveur. `PT<statut>` porte le statut, convention de `0042` (`PT409`).
	select * into la_suggestion from public.ai_suggestions where id = p_suggestion for update;
	if not found or not app.is_workspace_admin(la_suggestion.workspace_id) then
		raise exception 'suggestion_not_found' using errcode = 'PT404';
	end if;
	espace := la_suggestion.workspace_id;

	-- 3. à 6.
	if la_suggestion.status <> 'in_review' then
		raise exception 'suggestion_frozen' using errcode = 'P0001';
	end if;
	-- 4 bis et 4 ter — une MODIFICATION (docs/SPEC-ia.md §13.4) : le workflow ciblé est vivant, et n'a pas bougé depuis
	-- la création de la suggestion. `PT409` : l'état du monde a changé sous la demande — une revue est nécessaire.
	if la_suggestion.workflow_id is not null then
		select w.* into le_vivant from public.workflows w where w.id = la_suggestion.workflow_id for update;
		if le_vivant.archived_at is not null then
			raise exception 'workflow archive' using errcode = 'P0001';
		end if;
		if app.workflow_composition_fingerprint(le_vivant.id) is distinct from la_suggestion.initial_fingerprint then
			raise exception 'workflow_modified' using errcode = 'PT409',
				detail = 'la composition du workflow a change depuis la creation de la suggestion';
		end if;
	end if;
	if la_suggestion.generating_since is not null and la_suggestion.generating_since > now() - interval '180 seconds' then
		raise exception 'generation_in_progress' using errcode = 'P0001';
	end if;
	select r.proposal into proposal
	  from public.ai_suggestion_revisions r
	 where r.suggestion_id = p_suggestion
	 order by r.number desc
	 limit 1;
	if proposal is null then
		raise exception 'no_revision' using errcode = 'P0001';
	end if;

	-- 7. Recontrôlée MAINTENANT : le catalogue a pu changer depuis la révision.
	defects := app.ai_proposal_defects(espace, proposal, la_suggestion.workflow_id);
	if jsonb_array_length(defects) > 0 then
		raise exception 'proposal_not_conforming' using errcode = 'P0001',
			detail = format('%s defaut(s)', jsonb_array_length(defects));
	end if;

	-- UNE MODIFICATION — docs/SPEC-ia.md §13.4 : le point de retour, les nœuds proposés, la cible traduite en document
	-- de composition, puis le CŒUR DE LA RESTAURATION (`app.appliquer_composition`), qui l'applique.
	if la_suggestion.workflow_id is not null then
		-- Effet 1 — le point de retour, par la règle exacte de la restauration (§7 ter.13.5 du moteur) : publié si la
		-- dernière version ne photographie pas déjà la composition vivante.
		select v.* into derniere from public.workflow_versions v
		 where v.workflow_id = le_vivant.id order by v.version_number desc limit 1;
		if derniere.composition_fingerprint is distinct from la_suggestion.initial_fingerprint then
			point_retour := public.publish_workflow_version(le_vivant.id, 'Point de retour avant une suggestion de l''IA');
		else
			point_retour := derniere;
		end if;

		-- Effet 2 — les nœuds proposés entrent au catalogue.
		for e in select value as v from jsonb_array_elements(proposal -> 'nodes') loop
			insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability)
			values (espace, e.v ->> 'key', btrim(e.v ->> 'label'), e.v ->> 'nature',
			        case e.v ->> 'nature' when 'won' then 'success' when 'lost' then 'danger' else 'brand' end,
			        (e.v ->> 'probability')::numeric);
		end loop;

		-- Effet 3 — la cible en document, les remappages en `step_overrides`.
		doc := app.ai_target_document(le_vivant.id, proposal);
		select coalesce(jsonb_agg(jsonb_build_object(
				'from_step_id', (select x ->> 'id' from jsonb_array_elements(app.workflow_composition_document(le_vivant.id) -> 'steps') x
				                  where x ->> 'node_key' = r ->> 'from'),
				'to_step_id', (select x ->> 'id' from jsonb_array_elements(doc -> 'steps') x
				                where x ->> 'node_id' = (select n.id::text from public.workflow_nodes_catalog n
				                                          where n.workspace_id = espace and n.key = r ->> 'to' and n.archived_at is null)))), '[]'::jsonb)
		  into remappings
		  from jsonb_array_elements(coalesce(proposal -> 'remappings', '[]'::jsonb)) r;

		-- Effet 4 — le cœur de la restauration applique le document. Une affaire peut aller vers une étape que la
		-- suggestion AJOUTE : le cœur pose les étapes nouvelles avant de déplacer les affaires (INC-270).
		perform app.appliquer_composition(le_vivant.id, espace, doc, remappings);
		if btrim(proposal -> 'workflow' ->> 'name') <> le_vivant.name then
			update public.workflows set name = btrim(proposal -> 'workflow' ->> 'name') where id = le_vivant.id;
		end if;

		-- Effet 5 — la décision, avec son point de retour.
		update public.ai_suggestions
		   set status = 'accepted', rollback_version_id = point_retour.id
		 where id = p_suggestion;
		return le_vivant.id;
	end if;

	-- Effet 1 — le workflow ; le défaut de l'espace s'il n'en a aucun, archivé compris.
	insert into public.workflows (workspace_id, name, scope, is_default)
	values (espace, btrim(proposal -> 'workflow' ->> 'name'), 'global',
	        not exists (select 1 from public.workflows w where w.workspace_id = espace and w.is_default))
	returning id into le_workflow;

	-- Effet 2 — les nœuds proposés ; la couleur suit la nature.
	for e in select value as v from jsonb_array_elements(proposal -> 'nodes') loop
		insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability)
		values (espace, e.v ->> 'key', btrim(e.v ->> 'label'), e.v ->> 'nature',
		        case e.v ->> 'nature' when 'won' then 'success' when 'lost' then 'danger' else 'brand' end,
		        (e.v ->> 'probability')::numeric)
		returning id into identifiant;
		nodes := nodes || jsonb_build_object(e.v ->> 'key', identifiant);
	end loop;

	-- Effet 3 — les étapes, dans l'ordre de la proposition ; leur nom et leur probabilité en surcharge quand ils diffèrent
	-- de ceux de leur nœud (`CRM-113`, docs/SPEC-ia.md §14.3).
	for e in select value as v, ordinality as rang from jsonb_array_elements(proposal -> 'steps') with ordinality loop
		le_noeud := coalesce((nodes ->> (e.v ->> 'node'))::uuid,
		                     (select n.id from public.workflow_nodes_catalog n
		                       where n.workspace_id = espace and n.key = e.v ->> 'node' and n.archived_at is null));
		surcharges := app.ai_step_overrides(le_noeud, e.v, null, null, false);
		insert into public.workflow_steps (workflow_id, workspace_id, node_id, position, is_initial, label_override, probability_override)
		values (le_workflow, espace, le_noeud, e.rang, (e.v -> 'is_initial') = 'true'::jsonb,
		        surcharges ->> 'label_override', (surcharges ->> 'probability_override')::numeric)
		returning id into identifiant;
		steps := steps || jsonb_build_object(e.v ->> 'node', identifiant);
	end loop;

	-- Effet 4 — les transitions.
	for e in select value as v from jsonb_array_elements(proposal -> 'transitions') loop
		insert into public.workflow_transitions (workflow_id, workspace_id, from_step_id, to_step_id, label, require_comment)
		values (le_workflow, espace, (steps ->> (e.v ->> 'from'))::uuid, (steps ->> (e.v ->> 'to'))::uuid,
		        btrim(e.v ->> 'label'), (e.v -> 'require_comment') = 'true'::jsonb)
		returning id into identifiant;
		aretes := aretes || jsonb_build_object(format('%s>%s', e.v ->> 'from', e.v ->> 'to'), identifiant);
	end loop;

	-- Effet 5 — les champs ; la clé d'un choix est dérivée de son libellé.
	for e in select value as v, ordinality as rang from jsonb_array_elements(proposal -> 'fields') with ordinality loop
		options := case
			when e.v ->> 'type' in ('select', 'multiselect') then jsonb_build_object('choices',
				(select jsonb_agg(jsonb_build_object('key', app.ai_key_from_label(c.label), 'label', btrim(c.label)) order by c.rang)
				   from jsonb_array_elements_text(e.v -> 'options') with ordinality as c(label, rang)))
			when e.v ->> 'type' = 'money' then jsonb_build_object('currency', e.v ->> 'currency')
			else '{}'::jsonb
		end;
		insert into public.form_fields (workflow_id, workspace_id, key, label, type, options, help_text, position)
		values (le_workflow, espace, e.v ->> 'key', btrim(e.v ->> 'label'), e.v ->> 'type', options,
		        nullif(btrim(e.v ->> 'help_text'), ''), e.rang)
		returning id into identifiant;
		fields := fields || jsonb_build_object(e.v ->> 'key', identifiant);
	end loop;

	-- Effet 6 — les règles, puis les exigences.
	insert into public.form_field_rules (field_id, step_id, workflow_id, workspace_id, visibility)
	select (fields ->> (r ->> 'field'))::uuid, (steps ->> (r ->> 'step'))::uuid, le_workflow, espace, r ->> 'visibility'
	  from jsonb_array_elements(proposal -> 'rules') r;

	insert into public.workflow_transition_required_fields (transition_id, field_id)
	select (aretes ->> format('%s>%s', x ->> 'from', x ->> 'to'))::uuid, (fields ->> (x ->> 'field'))::uuid
	  from jsonb_array_elements(proposal -> 'required_fields') x;

	-- `CRM-112` T2.d.2 (décision 825) : les exigences de champ commun, résolues par clé dans l'espace.
	insert into public.workflow_transition_required_common_fields (transition_id, common_field_id)
	select (aretes ->> format('%s>%s', x ->> 'from', x ->> 'to'))::uuid, f.id
	  from jsonb_array_elements(coalesce(proposal -> 'required_common_fields', '[]'::jsonb)) x
	  join public.card_common_fields f on f.workspace_id = espace and f.key = x ->> 'field' and f.archived_at is null;

	-- Effet 7 — la décision ; `decided_by` et `decided_at` sont posés par le trigger.
	update public.ai_suggestions
	   set status = 'accepted', created_workflow_id = le_workflow
	 where id = p_suggestion;

	return le_workflow;
end;
$function$;
revoke all on function public.accept_ai_suggestion(uuid) from public, anon, authenticated, service_role;
grant execute on function public.accept_ai_suggestion(uuid) to authenticated, service_role;
comment on function public.accept_ai_suggestion(uuid) is 'Accepte une suggestion de l''assistant IA. Création : le workflow entier en une transaction (CRM-097 T2). Modification : point de retour publié, nœuds proposés, cible traduite en document, appliquée par le cœur de la restauration de CRM-078 (CRM-097 T3). SECURITY DEFINER, refus écrits à la main. docs/SPEC-ia.md §12.3, §13.4.';

drop function public.proposition_du_workflow(uuid);
CREATE FUNCTION public.workflow_proposal(p_workflow uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select jsonb_build_object(
		'version', 2,
		'workflow', jsonb_build_object('name', w.name),
		'nodes', '[]'::jsonb,
		'steps', coalesce((
			-- `CRM-113` (docs/SPEC-ia.md §14.4) : le nom et la probabilité EFFECTIFS de l'étape, tels que l'écran les montre.
			select jsonb_agg(jsonb_build_object('node', n.key, 'is_initial', s.is_initial,
			                                    'label', coalesce(s.label_override, n.label),
			                                    'probability', coalesce(s.probability_override, n.default_probability))
			                 order by s.position, s.id)
			  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
			 where s.workflow_id = w.id), '[]'::jsonb),
		'transitions', coalesce((
			select jsonb_agg(jsonb_build_object('from', nd.key, 'to', nv.key, 'label', coalesce(t.label, ''),
			                                    'require_comment', t.require_comment)
			                 order by sd.position, sv.position, t.id)
			  from public.workflow_transitions t
			  join public.workflow_steps sd on sd.id = t.from_step_id
			  join public.workflow_nodes_catalog nd on nd.id = sd.node_id
			  join public.workflow_steps sv on sv.id = t.to_step_id
			  join public.workflow_nodes_catalog nv on nv.id = sv.node_id
			 where t.workflow_id = w.id), '[]'::jsonb),
		'fields', coalesce((
			select jsonb_agg(jsonb_build_object(
				'key', f.key, 'label', f.label, 'type', f.type,
				'options', case when jsonb_typeof(f.options -> 'choices') = 'array'
				              then (select coalesce(jsonb_agg(c.options ->> 'label' order by c.rang), '[]'::jsonb)
				                      from jsonb_array_elements(f.options -> 'choices') with ordinality as c(options, rang))
				              else null end,
				'currency', f.options ->> 'currency',
				'help_text', f.help_text) order by f.position, f.id)
			  from public.form_fields f
			 where f.workflow_id = w.id and f.archived_at is null), '[]'::jsonb),
		'rules', coalesce((
			select jsonb_agg(jsonb_build_object('field', f.key, 'step', n.key, 'visibility', r.visibility)
			                 order by f.position, s.position)
			  from public.form_field_rules r
			  join public.form_fields f on f.id = r.field_id and f.archived_at is null
			  join public.workflow_steps s on s.id = r.step_id
			  join public.workflow_nodes_catalog n on n.id = s.node_id
			 where r.workflow_id = w.id), '[]'::jsonb),
		'required_fields', coalesce((
			select jsonb_agg(jsonb_build_object('from', nd.key, 'to', nv.key, 'field', f.key)
			                 order by sd.position, sv.position, f.position)
			  from public.workflow_transition_required_fields x
			  join public.workflow_transitions t on t.id = x.transition_id
			  join public.form_fields f on f.id = x.field_id and f.archived_at is null
			  join public.workflow_steps sd on sd.id = t.from_step_id
			  join public.workflow_nodes_catalog nd on nd.id = sd.node_id
			  join public.workflow_steps sv on sv.id = t.to_step_id
			  join public.workflow_nodes_catalog nv on nv.id = sv.node_id
			 where t.workflow_id = w.id), '[]'::jsonb)
	)
	-- `CRM-112` T2.d.2 (décision 825) : les exigences de champ commun VIVANTES, par clés — seulement s'il y en a, pour que
	-- le rendu d'un workflow sans elles reste celui d'avant.
	|| coalesce((
		select jsonb_build_object('required_common_fields', jsonb_agg(jsonb_build_object('from', nd.key, 'to', nv.key, 'field', f.key)
		                                                          order by sd.position, sv.position, f.position))
		  from public.workflow_transition_required_common_fields x
		  join public.workflow_transitions t on t.id = x.transition_id
		  join public.card_common_fields f on f.id = x.common_field_id and f.archived_at is null
		  join public.workflow_steps sd on sd.id = t.from_step_id
		  join public.workflow_nodes_catalog nd on nd.id = sd.node_id
		  join public.workflow_steps sv on sv.id = t.to_step_id
		  join public.workflow_nodes_catalog nv on nv.id = sv.node_id
		 where t.workflow_id = w.id
		having count(*) > 0), '{}'::jsonb)
	  from public.workflows w
	 where w.id = p_workflow
$function$;
revoke all on function public.workflow_proposal(uuid) from public, anon, authenticated, service_role;
grant execute on function public.workflow_proposal(uuid) to authenticated, service_role;

drop function app.defauts_proposition_ia(uuid,jsonb,uuid);
CREATE FUNCTION app.ai_proposal_defects(p_workspace uuid, p_proposal jsonb, p_workflow uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare
	defects    jsonb := '[]'::jsonb;
	cle_forme  constant text := '^[a-z0-9]+(-[a-z0-9]+)*$';
	vivants    text[];
	archives   text[];
	proposes   text[] := '{}';
	vises      text[] := '{}';
	steps     text[] := '{}';
	aretes     text[] := '{}';
	fields     text[] := '{}';
	couples    text[] := '{}';
	liaisons   text[] := '{}';
	e          record;
	c          record;
	entry_key        text;
	initiales  integer;
	vus        text[];
	-- `CRM-097` T3 (décision 620) : la composition vivante du workflow ciblé, pour une modification.
	vivantes   text[] := '{}';
	retirees   text[] := '{}';
	cibles     text[] := '{}';
	origines   text[] := '{}';
	r          record;
	-- `CRM-113` (docs/SPEC-ia.md §14.5) : les champs vivants du workflow ciblé, que le défaut `native_field` épargne.
	champs_vivants text[] := '{}';
	-- `CRM-112` T7 (docs/SPEC-ia.md §14.11, décision 851) : le champ de l'affaire que doublonne un champ nouveau.
	commun     record;
	natif      text;
begin
	if not app.ai_proposal_is_well_formed(p_proposal) then
		raise exception 'proposal_malformed' using errcode = '22023';
	end if;

	select coalesce(array_agg(n.key) filter (where n.archived_at is null), '{}'),
	       coalesce(array_agg(n.key) filter (where n.archived_at is not null), '{}')
	  into vivants, archives
	  from public.workflow_nodes_catalog n
	 where n.workspace_id = p_workspace;

	if btrim(p_proposal -> 'workflow' ->> 'name') = '' then
		defects := defects || jsonb_build_object('code', 'name_missing', 'path', 'workflow.name', 'values', '{}'::jsonb);
	end if;

	-- Les nœuds proposés.
	select coalesce(array_agg(x ->> 'node'), '{}') into vises from jsonb_array_elements(p_proposal -> 'steps') x;
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'nodes') with ordinality loop
		entry_key := e.v ->> 'key';
		if entry_key !~ cle_forme then
			defects := defects || jsonb_build_object('code', 'key_invalid', 'path', format('nodes[%s].key', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if entry_key = any (proposes) then
			defects := defects || jsonb_build_object('code', 'node_duplicate', 'path', format('nodes[%s]', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if entry_key = any (vivants) then
			defects := defects || jsonb_build_object('code', 'node_already_in_catalog', 'path', format('nodes[%s]', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if entry_key = any (archives) then
			defects := defects || jsonb_build_object('code', 'node_archived', 'path', format('nodes[%s]', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if btrim(e.v ->> 'label') = '' then
			defects := defects || jsonb_build_object('code', 'label_missing', 'path', format('nodes[%s].label', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if (e.v ->> 'nature') not in ('open', 'won', 'lost') then
			defects := defects || jsonb_build_object('code', 'nature_invalid', 'path', format('nodes[%s].nature', e.i), 'values', jsonb_build_object('key', entry_key, 'nature', e.v ->> 'nature'));
		end if;
		if jsonb_typeof(e.v -> 'probability') is distinct from 'number'
		   or (e.v ->> 'probability')::numeric not between 0 and 100 then
			defects := defects || jsonb_build_object('code', 'probability_invalid', 'path', format('nodes[%s].probability', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if not (entry_key = any (vises)) then
			defects := defects || jsonb_build_object('code', 'node_unused', 'path', format('nodes[%s]', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		proposes := proposes || entry_key;
	end loop;

	-- Les étapes : chacune vise un nœud connu et vivant, une seule fois ; exactement une est initiale.
	if jsonb_array_length(p_proposal -> 'steps') = 0 then
		defects := defects || jsonb_build_object('code', 'no_step', 'path', 'steps', 'values', '{}'::jsonb);
	end if;
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'steps') with ordinality loop
		entry_key := e.v ->> 'node';
		if entry_key = any (steps) then
			defects := defects || jsonb_build_object('code', 'step_duplicate', 'path', format('steps[%s]', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if not (entry_key = any (proposes)) and entry_key = any (archives) then
			defects := defects || jsonb_build_object('code', 'node_archived', 'path', format('steps[%s].node', e.i), 'values', jsonb_build_object('key', entry_key));
		elsif not (entry_key = any (proposes)) and not (entry_key = any (vivants)) then
			defects := defects || jsonb_build_object('code', 'node_unknown', 'path', format('steps[%s].node', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		steps := steps || entry_key;
	end loop;
	select count(*) into initiales from jsonb_array_elements(p_proposal -> 'steps') x where (x -> 'is_initial') = 'true'::jsonb;
	if jsonb_array_length(p_proposal -> 'steps') > 0 and initiales <> 1 then
		defects := defects || jsonb_build_object('code', 'initial_step_count', 'path', 'steps', 'values', jsonb_build_object('count', initiales));
	end if;
	-- `CRM-113` (docs/SPEC-ia.md §14.3) : une probabilité d'étape NON NULLE hors de 0 à 100. Rendue après `initial_step_count`.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'steps') with ordinality loop
		if jsonb_typeof(e.v -> 'probability') = 'number' and (e.v ->> 'probability')::numeric not between 0 and 100 then
			defects := defects || jsonb_build_object('code', 'step_probability_invalid', 'path', format('steps[%s].probability', e.i),
				'values', jsonb_build_object('key', e.v ->> 'node'));
		end if;
	end loop;

	-- Les transitions : entre deux étapes de la proposition, distinctes, une fois chacune, nommées.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'transitions') with ordinality loop
		if not ((e.v ->> 'from') = any (steps)) or not ((e.v ->> 'to') = any (steps)) then
			defects := defects || jsonb_build_object('code', 'transition_step_missing', 'path', format('transitions[%s]', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to'));
		end if;
		if (e.v ->> 'from') = (e.v ->> 'to') then
			defects := defects || jsonb_build_object('code', 'transition_loop', 'path', format('transitions[%s]', e.i), 'values', jsonb_build_object('key', e.v ->> 'from'));
		end if;
		if format('%s>%s', e.v ->> 'from', e.v ->> 'to') = any (aretes) then
			defects := defects || jsonb_build_object('code', 'transition_duplicate', 'path', format('transitions[%s]', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to'));
		end if;
		-- Pour une MODIFICATION, un libellé vide vaut l'absence de libellé propre — la transition prend celui de son
		-- étape d'arrivée, comme dans l'éditeur (docs/SPEC-ia.md §13.1). Pour une création, c'est un défaut.
		if p_workflow is null and btrim(e.v ->> 'label') = '' then
			defects := defects || jsonb_build_object('code', 'transition_label_missing', 'path', format('transitions[%s].label', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to'));
		end if;
		aretes := aretes || format('%s>%s', e.v ->> 'from', e.v ->> 'to');
	end loop;

	-- Les champs : une clé de la forme, unique, un libellé, un type connu, ses options.
	if p_workflow is not null then
		select coalesce(array_agg(f.key), '{}') into champs_vivants
		  from public.form_fields f
		 where f.workflow_id = p_workflow and f.archived_at is null;
	end if;
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'fields') with ordinality loop
		entry_key := e.v ->> 'key';
		if entry_key !~ cle_forme then
			defects := defects || jsonb_build_object('code', 'key_invalid', 'path', format('fields[%s].key', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if entry_key = any (fields) then
			defects := defects || jsonb_build_object('code', 'field_duplicate', 'path', format('fields[%s]', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		-- `CRM-113` (docs/SPEC-ia.md §14.5) : un champ NOUVEAU qui doublonne une information native de l'affaire, par sa
		-- clé ou par son libellé mis à la forme des clés ; comparaison EXACTE. Un champ vivant conservé n'est jamais relevé.
		if not (entry_key = any (champs_vivants)) then
			select coalesce(
				(select n.native_field from app.reserved_native_fields() n where n.key = entry_key),
				(select n.native_field from app.reserved_native_fields() n where n.key = app.ai_key_from_label(e.v ->> 'label')))
			  into natif;
			if natif is not null then
				defects := defects || jsonb_build_object('code', 'native_field', 'path', format('fields[%s]', e.i),
					'values', jsonb_build_object('key', entry_key, 'native', natif));
			end if;
			-- `CRM-112` T7 (docs/SPEC-ia.md §14.11, décision 851) : un champ NOUVEAU qui doublonne un champ de l'affaire
			-- NON archivé de l'espace — par les clés, ou par les libellés mis à la forme des clés ; égalités EXACTES. Le
			-- premier dans l'ordre `position`, puis `key`, est nommé.
			select f.key, f.label into commun
			  from public.card_common_fields f
			 where f.workspace_id = p_workspace and f.archived_at is null
			   and (f.key in (entry_key, app.ai_key_from_label(e.v ->> 'label'))
			        or app.ai_key_from_label(f.label) in (entry_key, app.ai_key_from_label(e.v ->> 'label')))
			 order by f.position, f.key
			 limit 1;
			if found then
				defects := defects || jsonb_build_object('code', 'common_field', 'path', format('fields[%s]', e.i),
					'values', jsonb_build_object('key', entry_key, 'common_key', commun.key, 'common_label', commun.label));
			end if;
		end if;
		if btrim(e.v ->> 'label') = '' then
			defects := defects || jsonb_build_object('code', 'label_missing', 'path', format('fields[%s].label', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		if (e.v ->> 'type') not in ('text', 'textarea', 'number', 'money', 'date', 'datetime', 'select', 'multiselect',
		                            'checkbox', 'url', 'email', 'phone', 'user', 'contact', 'file') then
			defects := defects || jsonb_build_object('code', 'type_unknown', 'path', format('fields[%s].type', e.i), 'values', jsonb_build_object('key', entry_key, 'type', e.v ->> 'type'));
		end if;
		if (e.v ->> 'type') in ('select', 'multiselect') then
			if jsonb_typeof(e.v -> 'options') is distinct from 'array' or jsonb_array_length(e.v -> 'options') = 0 then
				defects := defects || jsonb_build_object('code', 'options_required', 'path', format('fields[%s].options', e.i), 'values', jsonb_build_object('key', entry_key));
			else
				vus := '{}';
				for c in select value as label from jsonb_array_elements_text(e.v -> 'options') loop
					if app.ai_key_from_label(c.label) = '' or app.ai_key_from_label(c.label) = any (vus) then
						defects := defects || jsonb_build_object('code', 'options_invalid', 'path', format('fields[%s].options', e.i), 'values', jsonb_build_object('key', entry_key, 'options', c.label));
					end if;
					vus := vus || app.ai_key_from_label(c.label);
				end loop;
			end if;
		end if;
		if (e.v ->> 'type') = 'money' and coalesce(e.v ->> 'currency', '') !~ '^[A-Z]{3}$' then
			defects := defects || jsonb_build_object('code', 'currency_required', 'path', format('fields[%s].currency', e.i), 'values', jsonb_build_object('key', entry_key));
		end if;
		fields := fields || entry_key;
	end loop;

	-- Les règles de visibilité.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'rules') with ordinality loop
		if not ((e.v ->> 'field') = any (fields)) then
			defects := defects || jsonb_build_object('code', 'rule_field_missing', 'path', format('rules[%s].field', e.i), 'values', jsonb_build_object('key', e.v ->> 'field'));
		end if;
		if not ((e.v ->> 'step') = any (steps)) then
			defects := defects || jsonb_build_object('code', 'rule_step_missing', 'path', format('rules[%s].step', e.i), 'values', jsonb_build_object('key', e.v ->> 'step'));
		end if;
		if format('%s@%s', e.v ->> 'field', e.v ->> 'step') = any (couples) then
			defects := defects || jsonb_build_object('code', 'rule_duplicate', 'path', format('rules[%s]', e.i), 'values', jsonb_build_object('field', e.v ->> 'field', 'step', e.v ->> 'step'));
		end if;
		if (e.v ->> 'visibility') not in ('hidden', 'visible', 'required') then
			defects := defects || jsonb_build_object('code', 'visibility_invalid', 'path', format('rules[%s].visibility', e.i), 'values', jsonb_build_object('visibility', e.v ->> 'visibility'));
		end if;
		couples := couples || format('%s@%s', e.v ->> 'field', e.v ->> 'step');
	end loop;

	-- Les exigences de transition.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'required_fields') with ordinality loop
		if not (format('%s>%s', e.v ->> 'from', e.v ->> 'to') = any (aretes)) then
			defects := defects || jsonb_build_object('code', 'required_field_transition_missing', 'path', format('required_fields[%s]', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to'));
		end if;
		if not ((e.v ->> 'field') = any (fields)) then
			defects := defects || jsonb_build_object('code', 'required_field_missing', 'path', format('required_fields[%s].field', e.i), 'values', jsonb_build_object('key', e.v ->> 'field'));
		end if;
		if format('%s>%s@%s', e.v ->> 'from', e.v ->> 'to', e.v ->> 'field') = any (liaisons) then
			defects := defects || jsonb_build_object('code', 'required_field_duplicate', 'path', format('required_fields[%s]', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to', 'field', e.v ->> 'field'));
		end if;
		liaisons := liaisons || format('%s>%s@%s', e.v ->> 'from', e.v ->> 'to', e.v ->> 'field');
	end loop;

	-- `CRM-112` T2.d.2 (décision 825) : les exigences de champ COMMUN. Le champ est un champ commun NON archivé de
	-- l'espace, jamais un champ de la proposition ; la transition est l'une de la proposition.
	liaisons := '{}';
	for e in select value as v, ordinality - 1 as i
	           from jsonb_array_elements(coalesce(p_proposal -> 'required_common_fields', '[]'::jsonb)) with ordinality loop
		if not (format('%s>%s', e.v ->> 'from', e.v ->> 'to') = any (aretes)) then
			defects := defects || jsonb_build_object('code', 'required_common_field_transition_missing', 'path', format('required_common_fields[%s]', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to'));
		end if;
		if not exists (select 1 from public.card_common_fields f
		                where f.workspace_id = p_workspace and f.key = e.v ->> 'field' and f.archived_at is null) then
			defects := defects || jsonb_build_object('code', 'required_common_field_missing', 'path', format('required_common_fields[%s].field', e.i), 'values', jsonb_build_object('key', e.v ->> 'field'));
		end if;
		if format('%s>%s@%s', e.v ->> 'from', e.v ->> 'to', e.v ->> 'field') = any (liaisons) then
			defects := defects || jsonb_build_object('code', 'required_common_field_duplicate', 'path', format('required_common_fields[%s]', e.i), 'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to', 'field', e.v ->> 'field'));
		end if;
		liaisons := liaisons || format('%s>%s@%s', e.v ->> 'from', e.v ->> 'to', e.v ->> 'field');
	end loop;

	-- Les cinq codes d'une MODIFICATION (docs/SPEC-ia.md §13.3), dans l'ordre de la spécification.
	if p_workflow is not null then
		for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposal -> 'fields') with ordinality loop
			select f.type into entry_key
			  from public.form_fields f
			 where f.workflow_id = p_workflow and f.archived_at is null and f.key = e.v ->> 'key';
			if found and entry_key <> (e.v ->> 'type') then
				defects := defects || jsonb_build_object('code', 'type_not_editable', 'path', format('fields[%s].type', e.i),
					'values', jsonb_build_object('key', e.v ->> 'key', 'type', e.v ->> 'type'));
			end if;
		end loop;

		select coalesce(array_agg(n.key), '{}') into vivantes
		  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
		 where s.workflow_id = p_workflow;
		select coalesce(array_agg(v), '{}') into retirees from unnest(vivantes) v where not (v = any (steps));
		select coalesce(array_agg(x ->> 'from'), '{}') into origines
		  from jsonb_array_elements(coalesce(p_proposal -> 'remappings', '[]'::jsonb)) x;

		-- Une étape retirée qui porte des affaires sans remappage : AUCUNE destination n'est devinée. Les affaires
		-- archivées et en corbeille comptent (règle du §7 ter.12.5 du moteur).
		for r in
			select n.key as entry_key, s.position,
			       (select count(*) from public.card_placements carte where carte.current_step_id = s.id) as count
			  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
			 where s.workflow_id = p_workflow and n.key = any (retirees)
			 order by s.position, s.id
		loop
			if r.count > 0 and not (r.entry_key = any (origines)) then
				defects := defects || jsonb_build_object('code', 'remapping_required', 'path', 'remappings',
					'values', jsonb_build_object('key', r.entry_key, 'cards', r.count));
			end if;
		end loop;
	end if;

	for e in select value as v, ordinality - 1 as i
	           from jsonb_array_elements(coalesce(p_proposal -> 'remappings', '[]'::jsonb)) with ordinality loop
		if not ((e.v ->> 'from') = any (retirees)) then
			defects := defects || jsonb_build_object('code', 'remapping_source_unknown', 'path', format('remappings[%s].from', e.i),
				'values', jsonb_build_object('key', e.v ->> 'from'));
		end if;
		if not ((e.v ->> 'to') = any (steps)) then
			defects := defects || jsonb_build_object('code', 'remapping_target_missing', 'path', format('remappings[%s].to', e.i),
				'values', jsonb_build_object('from', e.v ->> 'from', 'to', e.v ->> 'to'));
		end if;
		if (e.v ->> 'from') = any (cibles) then
			defects := defects || jsonb_build_object('code', 'remapping_duplicate', 'path', format('remappings[%s]', e.i),
				'values', jsonb_build_object('key', e.v ->> 'from'));
		end if;
		cibles := cibles || (e.v ->> 'from');
	end loop;

	return defects;
end;
$function$;
revoke all on function app.ai_proposal_defects(uuid,jsonb,uuid) from public, anon, authenticated, service_role;
grant execute on function app.ai_proposal_defects(uuid,jsonb,uuid) to authenticated, service_role;

drop function app.proposition_ia_bien_formee(jsonb);
CREATE FUNCTION app.ai_proposal_is_well_formed(p jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
declare
	liste text;
	texte constant text := 'string';
begin
	if jsonb_typeof(p) is distinct from 'object'
	   or p -> 'version' is distinct from '2'::jsonb
	   or jsonb_typeof(p -> 'workflow') is distinct from 'object'
	   or jsonb_typeof(p -> 'workflow' -> 'name') is distinct from texte then
		return false;
	end if;
	foreach liste in array array['nodes', 'steps', 'transitions', 'fields', 'rules', 'required_fields'] loop
		if jsonb_typeof(p -> liste) is distinct from 'array' then
			return false;
		end if;
	end loop;
	-- `required_common_fields` est FACULTATIVE (`CRM-112` T2.d.2, décision 825) : absente, ou un tableau.
	if p ? 'required_common_fields' and jsonb_typeof(p -> 'required_common_fields') is distinct from 'array' then
		return false;
	end if;
	-- `remappings` est FACULTATIVE (docs/SPEC-ia.md §13.1, `CRM-097` T3) : absente, ou un tableau.
	if p ? 'remappings' and jsonb_typeof(p -> 'remappings') is distinct from 'array' then
		return false;
	end if;
	if jsonb_array_length(p -> 'nodes') + jsonb_array_length(p -> 'steps') + jsonb_array_length(p -> 'transitions')
	   + jsonb_array_length(p -> 'fields') + jsonb_array_length(p -> 'rules') + jsonb_array_length(p -> 'required_fields')
	   + coalesce(jsonb_array_length(p -> 'required_common_fields'), 0) > 200 then
		return false;
	end if;

	return coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'key') is not distinct from texte
		and jsonb_typeof(e -> 'label') is not distinct from texte
		and jsonb_typeof(e -> 'nature') is not distinct from texte
		and coalesce(jsonb_typeof(e -> 'probability'), 'null') in ('number', 'null'))
		from jsonb_array_elements(p -> 'nodes') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'node') is not distinct from texte
		and jsonb_typeof(e -> 'is_initial') is not distinct from 'boolean'
		-- `CRM-113` (docs/SPEC-ia.md §14.3) : le nom affiché et la probabilité effective de l'étape, FACULTATIFS.
		and coalesce(jsonb_typeof(e -> 'label'), 'null') in ('string', 'null')
		and coalesce(jsonb_typeof(e -> 'probability'), 'null') in ('number', 'null'))
		from jsonb_array_elements(p -> 'steps') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'from') is not distinct from texte
		and jsonb_typeof(e -> 'to') is not distinct from texte
		and jsonb_typeof(e -> 'label') is not distinct from texte
		and jsonb_typeof(e -> 'require_comment') is not distinct from 'boolean')
		from jsonb_array_elements(p -> 'transitions') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'key') is not distinct from texte
		and jsonb_typeof(e -> 'label') is not distinct from texte
		and jsonb_typeof(e -> 'type') is not distinct from texte
		and coalesce(jsonb_typeof(e -> 'options'), 'null') in ('array', 'null')
		and (jsonb_typeof(e -> 'options') is distinct from 'array'
		     or not jsonb_path_exists(e -> 'options', '$[*] ? (@.type() != "string")'))
		and coalesce(jsonb_typeof(e -> 'currency'), 'null') in ('string', 'null')
		and coalesce(jsonb_typeof(e -> 'help_text'), 'null') in ('string', 'null'))
		from jsonb_array_elements(p -> 'fields') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'field') is not distinct from texte
		and jsonb_typeof(e -> 'step') is not distinct from texte
		and jsonb_typeof(e -> 'visibility') is not distinct from texte)
		from jsonb_array_elements(p -> 'rules') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'from') is not distinct from texte
		and jsonb_typeof(e -> 'to') is not distinct from texte
		and jsonb_typeof(e -> 'field') is not distinct from texte)
		from jsonb_array_elements(p -> 'required_fields') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'from') is not distinct from texte
		and jsonb_typeof(e -> 'to') is not distinct from texte
		and jsonb_typeof(e -> 'field') is not distinct from texte)
		from jsonb_array_elements(coalesce(p -> 'required_common_fields', '[]'::jsonb)) e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'from') is not distinct from texte
		and jsonb_typeof(e -> 'to') is not distinct from texte)
		from jsonb_array_elements(coalesce(p -> 'remappings', '[]'::jsonb)) e), true);
end;
$function$;
revoke all on function app.ai_proposal_is_well_formed(jsonb) from public, anon, authenticated, service_role;
grant execute on function app.ai_proposal_is_well_formed(jsonb) to authenticated, service_role;

drop function app.document_cible_ia(uuid,jsonb);
CREATE FUNCTION app.ai_target_document(p_workflow uuid, p_proposal jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	vivant      jsonb := app.workflow_composition_document(p_workflow);
	espace      uuid;
	steps      jsonb := '{}'::jsonb;
	aretes      jsonb := '{}'::jsonb;
	fields      jsonb := '{}'::jsonb;
	l_etapes    jsonb := '[]'::jsonb;
	l_aretes    jsonb := '[]'::jsonb;
	l_champs    jsonb := '[]'::jsonb;
	l_regles    jsonb := '[]'::jsonb;
	l_exigences jsonb := '[]'::jsonb;
	e           record;
	existant    jsonb;
	identifiant uuid;
	options     jsonb;
	surcharges  jsonb;
	le_noeud    uuid;
begin
	select w.workspace_id into espace from public.workflows w where w.id = p_workflow;

	for e in select value as v, ordinality as rang from jsonb_array_elements(p_proposal -> 'steps') with ordinality loop
		select x into existant from jsonb_array_elements(vivant -> 'steps') x where x ->> 'node_key' = e.v ->> 'node';
		if existant is not null then
			-- `CRM-113` (docs/SPEC-ia.md §14.3) : la surcharge vivante n'est gardée que si la cible n'en dit rien.
			surcharges := app.ai_step_overrides((existant ->> 'node_id')::uuid, e.v,
				existant ->> 'label_override', (existant ->> 'probability_override')::numeric, true);
			l_etapes := l_etapes || jsonb_build_array(jsonb_build_object(
				'id', existant -> 'id', 'node_id', existant -> 'node_id', 'position', e.rang,
				'label_override', surcharges -> 'label_override', 'probability_override', surcharges -> 'probability_override',
				'stale_after_days', existant -> 'stale_after_days', 'is_initial', e.v -> 'is_initial')
				-- `CRM-133` (décision 882) : l'assistant ne propose aucune description ; l'étape existante garde la sienne.
				|| jsonb_strip_nulls(jsonb_build_object('description_override', existant -> 'description_override')));
			steps := steps || jsonb_build_object(e.v ->> 'node', existant -> 'id');
		else
			identifiant := gen_random_uuid();
			le_noeud := (select n.id from public.workflow_nodes_catalog n
			              where n.workspace_id = espace and n.key = e.v ->> 'node' and n.archived_at is null);
			surcharges := app.ai_step_overrides(le_noeud, e.v, null, null, false);
			l_etapes := l_etapes || jsonb_build_array(jsonb_build_object(
				'id', identifiant, 'node_id', le_noeud, 'position', e.rang,
				'label_override', surcharges -> 'label_override', 'probability_override', surcharges -> 'probability_override',
				'stale_after_days', null, 'is_initial', e.v -> 'is_initial'));
			steps := steps || jsonb_build_object(e.v ->> 'node', identifiant);
		end if;
		existant := null;
	end loop;

	for e in select value as v from jsonb_array_elements(p_proposal -> 'transitions') loop
		select x into existant from jsonb_array_elements(vivant -> 'transitions') x
		 where x ->> 'from_step_id' = steps ->> (e.v ->> 'from') and x ->> 'to_step_id' = steps ->> (e.v ->> 'to');
		identifiant := coalesce((existant ->> 'id')::uuid, gen_random_uuid());
		l_aretes := l_aretes || jsonb_build_array(jsonb_build_object(
			'id', identifiant, 'from_step_id', steps -> (e.v ->> 'from'), 'to_step_id', steps -> (e.v ->> 'to'),
			'label', nullif(btrim(e.v ->> 'label'), ''), 'require_comment', e.v -> 'require_comment'));
		aretes := aretes || jsonb_build_object(format('%s>%s', e.v ->> 'from', e.v ->> 'to'), identifiant);
		existant := null;
	end loop;

	for e in select value as v, ordinality as rang from jsonb_array_elements(p_proposal -> 'fields') with ordinality loop
		select x into existant from jsonb_array_elements(vivant -> 'fields') x
		 where x ->> 'key' = e.v ->> 'key' and x -> 'archived_at' = 'null'::jsonb;
		identifiant := coalesce((existant ->> 'id')::uuid, gen_random_uuid());
		options := coalesce(existant -> 'options', '{}'::jsonb) - 'choices' - 'currency';
		if e.v ->> 'type' in ('select', 'multiselect') then
			-- Un choix dont le libellé est inchangé garde sa clé : les réponses déjà données la portent.
			options := options || jsonb_build_object('choices', (
				select coalesce(jsonb_agg(jsonb_build_object(
					'key', coalesce(
						(select a ->> 'key' from jsonb_array_elements(coalesce(existant -> 'options' -> 'choices', '[]'::jsonb)) a
						  where btrim(a ->> 'label') = btrim(c.label) limit 1),
						app.ai_key_from_label(c.label)),
					'label', btrim(c.label)) order by c.rang), '[]'::jsonb)
				  from jsonb_array_elements_text(e.v -> 'options') with ordinality as c(label, rang)));
		elsif e.v ->> 'type' = 'money' then
			options := options || jsonb_build_object('currency', e.v ->> 'currency');
		end if;
		l_champs := l_champs || jsonb_build_array(jsonb_build_object(
			'id', identifiant, 'key', e.v ->> 'key', 'label', btrim(e.v ->> 'label'), 'type', e.v ->> 'type',
			'options', options, 'help_text', nullif(btrim(e.v ->> 'help_text'), ''), 'position', e.rang, 'archived_at', null));
		fields := fields || jsonb_build_object(e.v ->> 'key', identifiant);
		existant := null;
	end loop;
	-- Les champs déjà archivés restent tels quels.
	l_champs := l_champs || coalesce((select jsonb_agg(x) from jsonb_array_elements(vivant -> 'fields') x
	                                   where x -> 'archived_at' <> 'null'::jsonb), '[]'::jsonb);

	l_regles := coalesce((select jsonb_agg(jsonb_build_object(
			'field_id', fields -> (r ->> 'field'), 'step_id', steps -> (r ->> 'step'), 'visibility', r ->> 'visibility'))
		  from jsonb_array_elements(p_proposal -> 'rules') r), '[]'::jsonb)
		|| coalesce((select jsonb_agg(x) from jsonb_array_elements(vivant -> 'rules') x
		              where x ->> 'field_id' in (select f ->> 'id' from jsonb_array_elements(vivant -> 'fields') f
		                                          where f -> 'archived_at' <> 'null'::jsonb)
		                and x ->> 'step_id' in (select v #>> '{}' from jsonb_each(steps) as t(k, v))), '[]'::jsonb);

	l_exigences := coalesce((select jsonb_agg(jsonb_build_object(
			'transition_id', aretes -> format('%s>%s', x ->> 'from', x ->> 'to'), 'field_id', fields -> (x ->> 'field')))
		  from jsonb_array_elements(p_proposal -> 'required_fields') x), '[]'::jsonb)
		|| coalesce((select jsonb_agg(y) from jsonb_array_elements(vivant -> 'required_fields') y
		              where y ->> 'field_id' in (select f ->> 'id' from jsonb_array_elements(vivant -> 'fields') f
		                                          where f -> 'archived_at' <> 'null'::jsonb)
		                and y ->> 'transition_id' in (select v #>> '{}' from jsonb_each(aretes) as t(k, v))), '[]'::jsonb);

	-- CRM-112 T2.d.0 : les champs communs exigés VIVANTS sont repris tels quels sur les transitions que la proposition
	-- garde. Sans cette reprise, `app.appliquer_composition` lirait leur absence comme « aucune exigence » et les
	-- retirerait à l'acceptation (docs/SPEC-champs-communs.md §5). L'assistant ne les propose ni ne les retire.
	return jsonb_build_object('workflow', vivant -> 'workflow', 'steps', l_etapes, 'transitions', l_aretes,
	                          'fields', l_champs, 'rules', l_regles, 'required_fields', l_exigences)
	    || case
	       -- `CRM-112` T2.d.2 (décision 825) : une proposition qui PORTE `required_common_fields` décide, même vide ; ses clés
	       -- sont résolues dans l'espace. Une proposition qui ne la porte pas (révision antérieure) garde les exigences
	       -- vivantes des transitions gardées, comme la `0159`.
	       when p_proposal ? 'required_common_fields' then
	           coalesce((select jsonb_build_object('required_common_fields', jsonb_agg(jsonb_build_object(
	                        'transition_id', aretes -> format('%s>%s', x ->> 'from', x ->> 'to'),
	                        'common_field_id', f.id,
	                        'key', f.key)))
	                       from jsonb_array_elements(p_proposal -> 'required_common_fields') x
	                       join public.card_common_fields f
	                         on f.workspace_id = espace and f.key = x ->> 'field' and f.archived_at is null
	                     having count(*) > 0), '{}'::jsonb)
	       else
	           coalesce((select jsonb_build_object('required_common_fields', jsonb_agg(y))
	                       from jsonb_array_elements(vivant -> 'required_common_fields') y
	                      where y ->> 'transition_id' in (select v #>> '{}' from jsonb_each(aretes) as t(k, v))
	                     having count(*) > 0), '{}'::jsonb)
	       end;
end;
$function$;
revoke all on function app.ai_target_document(uuid,jsonb) from public, anon, authenticated, service_role;

drop function app.cle_de_libelle_ia(text);
CREATE FUNCTION app.ai_key_from_label(label text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select btrim(regexp_replace(lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(label, ''))),
	                            '[^a-z0-9]+', '-', 'g'), '-')
$function$;
revoke all on function app.ai_key_from_label(text) from public, anon, authenticated, service_role;
grant execute on function app.ai_key_from_label(text) to authenticated, service_role;

drop function app.suggestions_ia_avant_creation();
CREATE FUNCTION app.ai_suggestions_before_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
	new.status := 'in_review';
	new.decided_by := null;
	new.decided_at := null;
	new.rollback_version_id := null;
	new.created_workflow_id := null;
	new.last_error := null;
	new.initial_fingerprint := case
		when new.workflow_id is null then null
		else app.workflow_composition_fingerprint(new.workflow_id)
	end;
	return new;
end;
$function$;
revoke all on function app.ai_suggestions_before_insert() from public, anon, authenticated, service_role;

drop function app.suggestions_ia_avant_maj();
CREATE FUNCTION app.ai_suggestions_before_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	liens constant text[] := array['created_workflow_id', 'rollback_version_id', 'created_by', 'decided_by'];
begin
	if old.status <> 'in_review' then
		if (to_jsonb(new) - liens) = (to_jsonb(old) - liens)
		   and (new.created_workflow_id is null or new.created_workflow_id = old.created_workflow_id)
		   and (new.rollback_version_id is null or new.rollback_version_id = old.rollback_version_id)
		   and (new.created_by is null or new.created_by = old.created_by)
		   and (new.decided_by is null or new.decided_by = old.decided_by) then
			return new;
		end if;
		raise exception 'suggestion_frozen' using errcode = 'P0001';
	end if;
	if new.status = 'accepted' and current_user = 'authenticated' then
		raise exception 'acceptance_reserved' using errcode = '42501';
	end if;
	if new.status <> 'in_review' then
		new.decided_at := now();
		new.decided_by := coalesce(new.decided_by, auth.uid());
		new.generating_since := null;
	end if;
	return new;
end;
$function$;
revoke all on function app.ai_suggestions_before_update() from public, anon, authenticated, service_role;

drop function app.suggestions_ia_revisions_avant_creation();
CREATE FUNCTION app.ai_suggestion_revisions_before_insert()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	la_suggestion public.ai_suggestions%rowtype;
begin
	select * into la_suggestion from public.ai_suggestions where id = new.suggestion_id for update;
	-- `PT404` et non `P0002` (que `0083` levait) : PostgREST rend HTTP 500 pour `P0002`, mesuré le 2026-10-02 ; un
	-- `PT<statut>` porte le statut voulu (convention de `0042`).
	if not found then
		raise exception 'suggestion_not_found' using errcode = 'PT404';
	end if;
	if la_suggestion.status <> 'in_review' then
		raise exception 'suggestion_frozen' using errcode = 'P0001';
	end if;
	if current_user = 'authenticated' and new.origin <> 'correction' then
		raise exception 'correction_only' using errcode = '42501';
	end if;
	-- Une correction écrite pendant une génération serait aussitôt recouverte par la révision du modèle,
	-- calculée sur la version précédente (docs/SPEC-ia.md §12.2). Le verrou périmé ne compte plus (§11.4).
	if new.origin = 'correction'
	   and la_suggestion.generating_since is not null
	   and la_suggestion.generating_since > now() - interval '180 seconds' then
		raise exception 'generation_in_progress' using errcode = 'P0001';
	end if;
	new.workspace_id := la_suggestion.workspace_id;
	-- LA BASE JUGE, QUOI QUE L'APPELANT ENVOIE (décision 618) ; une forme invalide lève 22023.
	new.defects := app.ai_proposal_defects(la_suggestion.workspace_id, new.proposal, la_suggestion.workflow_id);
	new.number := coalesce(
		(select max(r.number) from public.ai_suggestion_revisions r where r.suggestion_id = new.suggestion_id), 0) + 1;
	return new;
end;
$function$;
revoke all on function app.ai_suggestion_revisions_before_insert() from public, anon, authenticated, service_role;

drop function app.suggestions_ia_revisions_refuser_mutation();
CREATE FUNCTION app.ai_suggestion_revisions_refuse_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
	if (to_jsonb(new) - 'created_by') = (to_jsonb(old) - 'created_by') and new.created_by is null then
		return new;
	end if;
	raise exception 'revision_immutable' using errcode = 'P0001';
end;
$function$;
revoke all on function app.ai_suggestion_revisions_refuse_update() from public, anon, authenticated, service_role;

drop function app.pastilles_reveiller();
CREATE FUNCTION app.labels_wake()
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_secret    text;
	v_scenario  text;
	v_entetes   jsonb;
begin
	if not exists (
		select 1 from public.mail_label_evaluations e
		  join public.mail_messages m on m.id = e.message_id and m.deleted_at is null
		 where e.state = 'pending' and e.next_attempt_at <= now()
		   and (e.leased_until is null or e.leased_until < now())) then
		return null;
	end if;
	-- `CRM-163` : une passe en cours garde le bail ; le réveil n'appelle pas.
	update app.label_pass_lease
	   set leased_until = now() + interval '160 seconds'
	 where id and (leased_until is null or leased_until < now());
	if not found then
		return null;
	end if;
	select s.decrypted_secret into v_secret from vault.decrypted_secrets s where s.name = 'p2enjoy-labels-dispatch';
	select s.decrypted_secret into v_scenario from vault.decrypted_secrets s where s.name = 'p2enjoy-labels-simulator';
	v_entetes := pg_catalog.jsonb_build_object('content-type', 'application/json', 'x-labels-dispatch', v_secret);
	if v_scenario is not null and v_scenario <> '' then
		v_entetes := v_entetes || pg_catalog.jsonb_build_object('x-ai-simulator', v_scenario);
	end if;
	return net.http_post(
		url := 'http://functions:9000/ai/labels/evaluate',
		body := '{}'::jsonb,
		headers := v_entetes,
		timeout_milliseconds := 150000);
end;
$function$;
revoke all on function app.labels_wake() from public, anon, authenticated, service_role;
comment on function app.labels_wake() is 'CRM-141, CRM-163 — docs/SPEC-mail-subsystem.md §31.5, docs/SPEC-ia.md §16.3. Réveille la passe des pastilles si une évaluation est due et si le bail de la passe est libre.';

CREATE OR REPLACE FUNCTION public.record_label_evaluation(p_message_id uuid, p_label_ids uuid[], p_error text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_eval public.mail_label_evaluations%rowtype;
begin
	select * into v_eval from public.mail_label_evaluations e where e.message_id = p_message_id for update;
	if v_eval.message_id is null then
		perform app.raise_http_error(404, 'evaluation_not_found');
	end if;
	if p_error is null then
		-- Les lignes `llm` sont REMPLACÉES ; une ligne `manual` n'est jamais touchée, et bloque la pose du modèle.
		delete from public.mail_message_labels x where x.message_id = p_message_id and x.source = 'llm';
		insert into public.mail_message_labels (message_id, label_id, workspace_id, source, applied, set_by, set_at)
		select p_message_id, l.id, l.workspace_id, 'llm', true, null, now()
		  from public.mail_labels l
		 where l.id = any (coalesce(p_label_ids, '{}'::uuid[]))
		   and l.workspace_id = v_eval.workspace_id
		   and l.archived_at is null
		on conflict (message_id, label_id) do nothing;
		update public.mail_label_evaluations e
		   set evaluated_at = now(), leased_until = null, last_error = null, attempts = 0,
		       -- Une demande arrivée pendant la passe reste en attente : elle sera reprise.
		       state = case when e.requested_at > coalesce(e.claimed_at, '-infinity') then 'pending' else 'done' end
		 where e.message_id = p_message_id;
	else
		if p_error not in ('timeout', 'server_unreachable', 'key_rejected', 'invalid_response') then
			raise exception 'invalid_error' using errcode = '22023';
		end if;
		update public.mail_label_evaluations e
		   set last_error = p_error,
		       leased_until = null,
		       state = case when e.attempts >= 5 then 'failed' else 'pending' end,
		       next_attempt_at = now() + case e.attempts
		                                     when 1 then interval '1 minute'
		                                     when 2 then interval '5 minutes'
		                                     when 3 then interval '30 minutes'
		                                     else interval '2 hours'
		                                 end
		 where e.message_id = p_message_id;
	end if;
end;
$function$;

CREATE OR REPLACE FUNCTION public.verify_label_dispatch(p_secret text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select coalesce(p_secret, '') <> '' and exists (
		select 1 from vault.decrypted_secrets s
		 where s.name = 'p2enjoy-labels-dispatch' and s.decrypted_secret = p_secret)
$function$;

CREATE OR REPLACE FUNCTION public.move_track(p_track_id uuid, p_target_workspace_id uuid, p_confirm_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track  public.tracks%rowtype;
	v_from   uuid;
	v        record;
	v_refus  jsonb;
	r        record;
	v_new    uuid;
	v_cle    text;
	v_bilan  jsonb;
	v_acteur uuid;
	v_claims text;
	v_noms   jsonb;
begin
	perform app.require_superadmin();
	v_acteur := auth.uid();
	select * into v_track from public.tracks t where t.id = p_track_id for update;
	if v_track.id is null then
		perform app.raise_http_error(404, 'track_not_found');
	end if;
	if not exists (select 1 from public.workspaces w where w.id = p_target_workspace_id) then
		perform app.raise_http_error(404, 'workspace_not_found');
	end if;
	if app.btrim_blancs(coalesce(p_confirm_name, '')) is distinct from app.btrim_blancs(v_track.name) then
		raise exception 'confirmation_mismatch' using errcode = '22023';
	end if;
	v_from := v_track.workspace_id;
	select * into v from app.track_move_scope(p_track_id);

	-- Les verrous : rien ne se crée entre l'aperçu et l'écriture que l'aperçu n'a pas vu.
	perform 1 from public.channels c where c.id = any (v.channel_ids) order by c.id for update;
	perform 1 from public.cards c where c.id = any (v.card_ids) order by c.id for update;

	v_refus := app.track_move_refusals(p_track_id, p_target_workspace_id);
	if jsonb_array_length(v_refus) > 0 then
		raise exception 'track_move_refused' using errcode = '22023', detail = v_refus::text;
	end if;

	-- Le drapeau de la transaction (décision 969), et les clés composites différées. LES LIGNES DÉPLACÉES S'ÉCRIVENT SANS
	-- IDENTITÉ DE REQUÊTE : un déclencheur qui pose son auteur (`updated_by := v_acteur`) les attribuerait sinon au
	-- super-administrateur, qui deviendrait une « personne citée » et bloquerait le retour (relevé au premier essai). L'acteur
	-- est gardé, et le journal le nomme.
	v_claims := pg_catalog.current_setting('request.jwt.claims', true);
	perform pg_catalog.set_config('request.jwt.claims', '', true);
	perform pg_catalog.set_config('app.track_move', 'on', true);
	set constraints all deferred;

	-- Les tables de travail de la transaction ; un second déplacement dans la même transaction les recrée.
	drop table if exists pg_temp.tm_map;
	drop table if exists pg_temp.tm_matches;
	create temporary table tm_map (family text, source_id uuid, target_id uuid, primary key (family, source_id)) on commit drop;
	create temporary table tm_matches on commit drop as
	select * from app.track_move_matches(p_track_id, p_target_workspace_id);
	insert into pg_temp.tm_map
	select m.family, m.source_id, m.target_id from pg_temp.tm_matches m where m.action = 'reuse' and m.family <> 'workflow';

	-- Les référentiels créés, dans l'ordre de leurs dépendances (§7).
	for r in select * from pg_temp.tm_matches m where m.family = 'node' and m.action = 'create' loop
		insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability,
		                                           default_stale_after_days, position, description)
		select p_target_workspace_id, n.key, n.label, n.kind, n.color, n.default_probability, n.default_stale_after_days,
		       n.position, n.description
		  from public.workflow_nodes_catalog n where n.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('node', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'common_field' and m.action = 'create' loop
		select f.key into v_cle from public.card_common_fields f where f.id = r.source_id;
		if exists (select 1 from public.card_common_fields t where t.workspace_id = p_target_workspace_id and t.key = v_cle) then
			v_cle := v_cle || '-' || substr(md5(r.source_id::text), 1, 4);
		end if;
		insert into public.card_common_fields (workspace_id, key, label, type, options, help_text, is_listed, position)
		select p_target_workspace_id, v_cle, f.label, f.type, f.options, f.help_text, f.is_listed, f.position
		  from public.card_common_fields f where f.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('common_field', r.source_id, v_new);
	end loop;
	-- Un champ de liste réutilisé reçoit les choix absents (§7.1) : une valeur déplacée y reste valide.
	update public.card_common_fields t
	   set options = jsonb_set(t.options, '{choices}',
	         coalesce(t.options -> 'choices', '[]'::jsonb) || coalesce((
	           select jsonb_agg(c) from jsonb_array_elements(f.options -> 'choices') c
	            where not exists (select 1 from jsonb_array_elements(t.options -> 'choices') d where d ->> 'key' = c ->> 'key')),
	           '[]'::jsonb))
	  from pg_temp.tm_matches m
	  join public.card_common_fields f on f.id = m.source_id
	 where m.family = 'common_field' and m.action = 'reuse' and t.id = m.target_id
	   and jsonb_typeof(f.options -> 'choices') = 'array';

	for r in select * from pg_temp.tm_matches m where m.family = 'label' and m.action = 'create' loop
		insert into public.labels (workspace_id, name, color, created_by)
		select p_target_workspace_id, l.name, l.color, v_acteur from public.labels l where l.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('label', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'organization' and m.action = 'create' loop
		insert into public.organizations (workspace_id, name, domain, website)
		select p_target_workspace_id, o.name, o.domain, o.website from public.organizations o where o.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('organization', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'contact' and m.action = 'create' loop
		insert into public.contacts (workspace_id, organization_id, full_name, email, phone, role_title, source)
		select p_target_workspace_id,
		       (select x.target_id from pg_temp.tm_map x where x.family = 'organization' and x.source_id = c.organization_id),
		       c.full_name, c.email, c.phone, c.role_title, c.source
		  from public.contacts c where c.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('contact', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'mail_label' and m.action = 'create' loop
		insert into public.mail_labels (workspace_id, name, color, description, hidden, archived_at, created_by)
		select p_target_workspace_id, l.name, l.color, l.description, l.hidden, l.archived_at, v_acteur
		  from public.mail_labels l where l.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('mail_label', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'template' and m.action = 'create' loop
		insert into public.mail_templates (workspace_id, name, subject, body_text, created_by)
		select p_target_workspace_id, t.name, t.subject, t.body_text, v_acteur from public.mail_templates t where t.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('template', r.source_id, v_new);
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'sequence' and m.action = 'create' loop
		insert into public.mail_sequences (workspace_id, name, created_by)
		select p_target_workspace_id, s.name, v_acteur from public.mail_sequences s where s.id = r.source_id
		returning id into v_new;
		insert into pg_temp.tm_map values ('sequence', r.source_id, v_new);
		insert into public.mail_sequence_steps (workspace_id, sequence_id, position, delai_jours, template_id)
		select p_target_workspace_id, v_new, st.position, st.delai_jours,
		       coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'template' and x.source_id = st.template_id),
		                st.template_id)
		  from public.mail_sequence_steps st where st.sequence_id = r.source_id;
	end loop;

	for r in select * from pg_temp.tm_matches m where m.family = 'workflow' loop
		if r.action = 'reuse' then
			perform app.track_move_map_workflow(r.source_id, r.target_id);
		else
			perform app.track_move_copy_workflow(r.source_id, p_target_workspace_id, r.target_name);
		end if;
	end loop;

	-- Les lignes déplacées (§3.1), des parents aux enfants ; les clés composites se contrôlent à la fin.
	update public.tracks set workspace_id = p_target_workspace_id where id = p_track_id;
	update public.channels c
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = c.workflow_id),
	                              c.workflow_id)
	 where c.id = any (v.channel_ids);

	update public.workflows set workspace_id = p_target_workspace_id where id = any (v.workflow_ids);
	update public.workflow_steps s
	   set workspace_id = p_target_workspace_id,
	       node_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'node' and x.source_id = s.node_id), s.node_id)
	 where s.workflow_id = any (v.workflow_ids);
	update public.workflow_transitions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_versions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.form_fields set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.form_field_rules set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_step_checklist_items set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.workflow_transition_required_common_fields q
	   set workspace_id = p_target_workspace_id,
	       common_field_id = coalesce((select x.target_id from pg_temp.tm_map x
	                                    where x.family = 'common_field' and x.source_id = q.common_field_id), q.common_field_id)
	 where q.transition_id in (select t.id from public.workflow_transitions t where t.workflow_id = any (v.workflow_ids));
	update public.card_templates set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);
	update public.ai_suggestion_revisions set workspace_id = p_target_workspace_id
	 where suggestion_id in (select s.id from public.ai_suggestions s where s.workflow_id = any (v.workflow_ids));
	update public.ai_suggestions set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);

	update public.cards set workspace_id = p_target_workspace_id where id = any (v.card_ids);
	update public.card_placements p
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = p.workflow_id),
	                              p.workflow_id),
	       current_step_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'step' and x.source_id = p.current_step_id),
	                                  p.current_step_id)
	 where p.card_id = any (v.card_ids);
	update public.card_field_values f
	   set workspace_id = p_target_workspace_id,
	       workflow_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'workflow' and x.source_id = f.workflow_id),
	                              f.workflow_id),
	       field_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'field' and x.source_id = f.field_id),
	                           f.field_id)
	 where f.card_id = any (v.card_ids);
	update public.card_checklist_items i
	   set workspace_id = p_target_workspace_id,
	       step_item_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'step_item' and x.source_id = i.step_item_id),
	                               i.step_item_id)
	 where i.card_id = any (v.card_ids);
	update public.card_common_field_values f
	   set workspace_id = p_target_workspace_id,
	       field_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'common_field' and x.source_id = f.field_id),
	                           f.field_id)
	 where f.card_id = any (v.card_ids);
	update public.card_labels l
	   set workspace_id = p_target_workspace_id,
	       label_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'label' and x.source_id = l.label_id), l.label_id)
	 where l.card_id = any (v.card_ids);
	update public.card_contacts c
	   set workspace_id = p_target_workspace_id,
	       contact_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'contact' and x.source_id = c.contact_id),
	                             c.contact_id)
	 where c.card_id = any (v.card_ids);
	update public.card_comment_mentions m set workspace_id = p_target_workspace_id
	 where m.comment_id in (select c.id from public.card_comments c where c.card_id = any (v.card_ids));
	update public.card_comments set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_activity_participants p
	   set contact_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'contact' and x.source_id = p.contact_id),
	                             p.contact_id)
	 where p.activity_id in (select a.id from public.card_activities a where a.card_id = any (v.card_ids)) and p.contact_id is not null;
	update public.card_activities set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_events set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.card_sequence_enrollments e
	   set workspace_id = p_target_workspace_id,
	       sequence_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'sequence' and x.source_id = e.sequence_id),
	                              e.sequence_id)
	 where e.card_id = any (v.card_ids);
	update public.time_entries set workspace_id = p_target_workspace_id
	 where track_id = p_track_id or channel_id = any (v.channel_ids) or card_id = any (v.card_ids);
	update public.saved_views set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);
	-- `CRM-130` T1 (docs/SPEC-couloirs.md §5.5) : les couloirs de portée `channel` et `track` suivent ; ceux de portée `workspace`
	-- restent dans l'espace de départ, et leurs liens vers les channels déplacés, avec les affectations des rattachements
	-- déplacés, sont retirés — un couloir général ne traverse pas deux espaces.
	delete from public.lane_members m
	 using public.lanes l
	 where l.id = m.lane_id and l.scope = 'workspace'
	   and m.placement_id in (select p.id from public.card_placements p where p.channel_id = any (v.channel_ids));
	delete from public.channel_lanes cl
	 using public.lanes l
	 where l.id = cl.lane_id and l.scope = 'workspace' and cl.channel_id = any (v.channel_ids);
	update public.lanes set workspace_id = p_target_workspace_id
	 where (scope = 'channel' and channel_id = any (v.channel_ids)) or (scope = 'track' and track_id = p_track_id);
	update public.channel_lanes set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);
	update public.lane_members set workspace_id = p_target_workspace_id
	 where placement_id in (select p.id from public.card_placements p where p.channel_id = any (v.channel_ids));
	update public.webhook_deliveries set workspace_id = p_target_workspace_id
	 where endpoint_id in (select w.id from public.webhook_endpoints w where w.channel_id = any (v.channel_ids));
	update public.webhook_endpoints set workspace_id = p_target_workspace_id where channel_id = any (v.channel_ids);

	-- Les mails déjà présents à l'arrivée (décision 972) : l'exemplaire d'arrivée est gardé, classé dans l'affaire s'il ne
	-- l'est nulle part ; les envois qui citent l'exemplaire de départ le citent désormais, puis il est retiré.
	for r in select m.id as depart, t.id as arrivee, t.card_id as carte_arrivee, m.card_id, m.classification, m.classified_at
	           from public.mail_messages m
	           join public.mail_messages t on t.workspace_id = p_target_workspace_id and t.rfc822_message_id = m.rfc822_message_id
	          where m.id = any (v.message_ids) loop
		if r.carte_arrivee is null then
			update public.mail_messages set card_id = r.card_id, classification = r.classification,
			       classified_at = coalesce(r.classified_at, now())
			 where id = r.arrivee;
		end if;
		update public.mail_outbox set sent_message_id = r.arrivee where sent_message_id = r.depart;
		update public.mail_outbox set in_reply_to_message_id = r.arrivee where in_reply_to_message_id = r.depart;
		update public.mail_drafts set in_reply_to_message_id = r.arrivee where in_reply_to_message_id = r.depart;
		delete from public.mail_messages where id = r.depart;
	end loop;

	update public.mail_thread_snoozes z set workspace_id = p_target_workspace_id
	 where z.workspace_id = v_from
	   and z.thread_key in (select app.cle_fil(m.references_ids, m.rfc822_message_id) from public.mail_messages m
	                         where m.id = any (v.message_ids))
	   and not exists (select 1 from public.mail_thread_snoozes y where y.workspace_id = p_target_workspace_id and y.thread_key = z.thread_key);
	update public.mail_message_labels l
	   set workspace_id = p_target_workspace_id,
	       label_id = coalesce((select x.target_id from pg_temp.tm_map x where x.family = 'mail_label' and x.source_id = l.label_id),
	                           l.label_id)
	 where l.message_id = any (v.message_ids);
	update public.mail_label_evaluations set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_message_transfers set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_trash_moves set workspace_id = p_target_workspace_id where message_id = any (v.message_ids);
	update public.mail_messages set workspace_id = p_target_workspace_id where id = any (v.message_ids);
	update public.mail_outbox set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.mail_drafts set workspace_id = p_target_workspace_id where card_id = any (v.card_ids);
	update public.notifications set workspace_id = p_target_workspace_id where subject_card_id = any (v.card_ids);

	-- Les adresses (§8) : l'ancienne aboutit par l'alias de l'espace quitté ; revenir dans un espace retire son alias.
	delete from public.card_address_aliases a where a.workspace_id = p_target_workspace_id and a.card_id = any (v.card_ids);
	insert into public.card_address_aliases (workspace_id, email_local_part, card_id)
	select v_from, c.email_local_part, c.id from public.cards c where c.id = any (v.card_ids) and c.email_local_part is not null
	on conflict (workspace_id, email_local_part) do update set card_id = excluded.card_id;

	-- Les clés différées se contrôlent ici, pour un refus lisible plutôt qu'un échec au commit.
	set constraints all immediate;
	perform pg_catalog.set_config('app.track_move', 'off', true);
	perform pg_catalog.set_config('request.jwt.claims', coalesce(v_claims, ''), true);

	-- Le journal (§10). `CRM-162` T2 (migration 0198) : les NOMS des deux espaces y sont écrits, pour que le journal de la
	-- plateforme et l'historique d'une affaire les disent sans relire un espace qui a pu changer de nom depuis.
	select jsonb_build_object('from_name', (select w.name from public.workspaces w where w.id = v_from),
	                          'to_name', (select w.name from public.workspaces w where w.id = p_target_workspace_id))
	  into v_noms;
	v_bilan := jsonb_build_object(
		'channels', pg_catalog.cardinality(v.channel_ids),
		'cards', pg_catalog.cardinality(v.card_ids),
		'messages', pg_catalog.cardinality(v.message_ids),
		'reused', (select count(*) from pg_temp.tm_matches m where m.action = 'reuse'),
		'created', (select count(*) from pg_temp.tm_matches m where m.action = 'create'));
	insert into public.track_moves (track_id, track_slug, from_workspace_id, to_workspace_id, moved_by)
	values (p_track_id, v_track.slug, v_from, p_target_workspace_id, v_acteur);
	insert into public.platform_events (actor_id, action, workspace_id, details)
	values (v_acteur, 'track_moved', p_target_workspace_id,
	        jsonb_build_object('track_id', p_track_id, 'track_name', v_track.name, 'from', v_from, 'to', p_target_workspace_id)
	        || v_noms || v_bilan);
	insert into public.card_events (card_id, workspace_id, type, actor_id, payload)
	select c.id, p_target_workspace_id, 'track_moved', v_acteur,
	       jsonb_build_object('track', v_track.name, 'from', v_from, 'to', p_target_workspace_id) || v_noms
	  from public.cards c where c.id = any (v.card_ids);

	return v_bilan || jsonb_build_object('track_id', p_track_id, 'from', v_from, 'to', p_target_workspace_id);
end;
$function$;

CREATE OR REPLACE FUNCTION public.track_move_preview(p_track_id uuid, p_target_workspace_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_track public.tracks%rowtype;
	v_from  public.workspaces%rowtype;
	v_to    public.workspaces%rowtype;
	v       record;
	v_refs  jsonb;
	v_costs jsonb;
	v_sans  jsonb;
	v_dups  jsonb;
begin
	perform app.require_superadmin();
	select * into v_track from public.tracks t where t.id = p_track_id;
	if v_track.id is null then
		perform app.raise_http_error(404, 'track_not_found');
	end if;
	select * into v_to from public.workspaces w where w.id = p_target_workspace_id;
	if v_to.id is null then
		perform app.raise_http_error(404, 'workspace_not_found');
	end if;
	select * into v_from from public.workspaces w where w.id = v_track.workspace_id;
	select * into v from app.track_move_scope(p_track_id);

	select coalesce(jsonb_object_agg(f.family, f.listes), '{}'::jsonb) into v_refs
	  from (
		select m.family, jsonb_build_object(
			'reused', coalesce(jsonb_agg(jsonb_build_object('source', m.source_name, 'target', m.target_name)
			                               order by m.source_name) filter (where m.action = 'reuse'), '[]'::jsonb),
			'created', coalesce(jsonb_agg(jsonb_build_object('source', m.source_name, 'target', coalesce(m.target_name, m.source_name))
			                               order by m.source_name) filter (where m.action = 'create'), '[]'::jsonb)) as listes
		  from app.track_move_matches(p_track_id, p_target_workspace_id) m
		 group by m.family) f;

	-- La valeur des temps déplacés, au coût du départ puis de l'arrivée, par devise (décision 966) : la règle de
	-- `valued_time`, le coût en vigueur le jour de la saisie, pour la personne, dans l'espace dit.
	with deplaces as (
		select s.* from public.time_entries s
		 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)),
	valeurs as (
		select e.espace, c.currency, sum(round(d.minutes * c.day_quarter_cost / 105, 2)) as montant
		  from deplaces d
		 cross join (values ('from', v_from.id), ('to', p_target_workspace_id)) e(espace, ws)
		  join lateral (select cp.day_quarter_cost, cp.currency from public.staff_costs cp
		                 where cp.workspace_id = e.ws and cp.profile_id = d.profile_id and cp.effective_on <= d.worked_on
		                 order by cp.effective_on desc limit 1) c on true
		 group by e.espace, c.currency)
	select jsonb_build_object(
		'minutes', (select coalesce(sum(d.minutes), 0) from deplaces d),
		'from', coalesce((select jsonb_agg(jsonb_build_object('currency', x.currency, 'amount', x.montant) order by x.currency)
		                    from valeurs x where x.espace = 'from'), '[]'::jsonb),
		'to', coalesce((select jsonb_agg(jsonb_build_object('currency', x.currency, 'amount', x.montant) order by x.currency)
		                  from valeurs x where x.espace = 'to'), '[]'::jsonb))
	  into v_costs;

	select jsonb_agg(jsonb_build_object('profile_id', p.id, 'name', p.full_name) order by p.full_name, p.id) into v_sans
	  from public.profiles p
	 where p.id in (select s.profile_id from public.time_entries s
	                 where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids))
	   and not exists (select 1 from public.staff_costs cp where cp.workspace_id = p_target_workspace_id and cp.profile_id = p.id);

	-- Les mails déjà présents à l'arrivée (décision 972).
	select jsonb_agg(jsonb_build_object('subject', m.subject, 'received_at', m.received_at,
	                                    'target_card', tc.title, 'kept_in_card', t.card_id is null) order by m.received_at)
	  into v_dups
	  from public.mail_messages m
	  join public.mail_messages t on t.workspace_id = p_target_workspace_id and t.rfc822_message_id = m.rfc822_message_id
	  left join public.cards tc on tc.id = t.card_id
	 where m.id = any (v.message_ids);

	return jsonb_build_object(
		'track', jsonb_build_object('id', v_track.id, 'name', v_track.name, 'slug', v_track.slug),
		'from', jsonb_build_object('id', v_from.id, 'name', v_from.name, 'slug', v_from.slug),
		'to', jsonb_build_object('id', v_to.id, 'name', v_to.name, 'slug', v_to.slug, 'inbound_domain', v_to.inbound_domain),
		'counts', jsonb_build_object(
			'channels', pg_catalog.cardinality(v.channel_ids),
			'cards', pg_catalog.cardinality(v.card_ids),
			'messages', pg_catalog.cardinality(v.message_ids),
			'attachments', (select count(*) from public.mail_attachments a where a.message_id = any (v.message_ids)),
			'comments', (select count(*) from public.card_comments c where c.card_id = any (v.card_ids) and c.deleted_at is null),
			'time_entries', (select count(*) from public.time_entries s
			                  where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)),
			'budgets', (select count(*) from public.budgets b where b.track_id = p_track_id),
			'costs', (select count(*) from public.card_costs c where c.card_id = any (v.card_ids)),
			'revenues', (select count(*) from public.card_revenues r where r.card_id = any (v.card_ids)),
			'webhooks', (select count(*) from public.webhook_endpoints w where w.channel_id = any (v.channel_ids)),
			'views', (select count(*) from public.saved_views s where s.channel_id = any (v.channel_ids))),
		'referentials', v_refs,
		'costs', v_costs || jsonb_build_object('without_cost', coalesce(v_sans, '[]'::jsonb)),
		'duplicates', coalesce(v_dups, '[]'::jsonb),
		'addresses', jsonb_build_object('inbound_domain', v_to.inbound_domain, 'cards', pg_catalog.cardinality(v.card_ids)),
		'refusals', app.track_move_refusals(p_track_id, p_target_workspace_id));
end;
$function$;

CREATE OR REPLACE FUNCTION app.track_move_people(p_track_id uuid)
 RETURNS TABLE(profile_id uuid, source text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v record;
begin
	select * into v from app.track_move_scope(p_track_id);
	return query
	select x.pid, x.src from (
		select t.deleted_by as pid, 'tracks' as src from public.tracks t where t.id = p_track_id
		union all select c.deleted_by, 'channels' from public.channels c where c.id = any (v.channel_ids)
		union all select wv.published_by, 'workflow_versions' from public.workflow_versions wv where wv.workflow_id = any (v.workflow_ids)
		union all select i.created_by, 'workflow_step_checklist_items' from public.workflow_step_checklist_items i where i.workflow_id = any (v.workflow_ids)
		union all select ct.created_by, 'card_templates' from public.card_templates ct where ct.workflow_id = any (v.workflow_ids)
		union all select s.created_by, 'ai_suggestions' from public.ai_suggestions s where s.workflow_id = any (v.workflow_ids)
		union all select s.decided_by, 'ai_suggestions' from public.ai_suggestions s where s.workflow_id = any (v.workflow_ids)
		union all select r.created_by, 'ai_suggestion_revisions' from public.ai_suggestion_revisions r
		            join public.ai_suggestions s on s.id = r.suggestion_id where s.workflow_id = any (v.workflow_ids)
		union all select c.created_by, 'cards' from public.cards c where c.id = any (v.card_ids)
		union all select c.deleted_by, 'cards' from public.cards c where c.id = any (v.card_ids)
		union all select p.created_by, 'card_placements' from public.card_placements p where p.card_id = any (v.card_ids)
		union all select p.owner_id, 'card_placements' from public.card_placements p where p.card_id = any (v.card_ids)
		union all select f.updated_by, 'card_field_values' from public.card_field_values f where f.card_id = any (v.card_ids)
		union all select i.checked_by, 'card_checklist_items' from public.card_checklist_items i where i.card_id = any (v.card_ids)
		union all select i.created_by, 'card_checklist_items' from public.card_checklist_items i where i.card_id = any (v.card_ids)
		union all select f.updated_by, 'card_common_field_values' from public.card_common_field_values f where f.card_id = any (v.card_ids)
		union all select l.created_by, 'card_labels' from public.card_labels l where l.card_id = any (v.card_ids)
		union all select c.author_id, 'card_comments' from public.card_comments c where c.card_id = any (v.card_ids)
		union all select c.deleted_by, 'card_comments' from public.card_comments c where c.card_id = any (v.card_ids)
		union all select m.profile_id, 'card_comment_mentions' from public.card_comment_mentions m
		            join public.card_comments c on c.id = m.comment_id where c.card_id = any (v.card_ids)
		union all select a.author_id, 'card_activities' from public.card_activities a where a.card_id = any (v.card_ids)
		union all select a.deleted_by, 'card_activities' from public.card_activities a where a.card_id = any (v.card_ids)
		union all select p.profile_id, 'card_activity_participants' from public.card_activity_participants p
		            join public.card_activities a on a.id = p.activity_id where a.card_id = any (v.card_ids)
		-- L'auteur d'un déplacement n'est pas une personne du track : l'événement `track_moved` ne le cite pas.
		union all select e.actor_id, 'card_events' from public.card_events e
		           where e.card_id = any (v.card_ids) and e.type <> 'track_moved'
		union all select e.armed_by, 'card_sequence_enrollments' from public.card_sequence_enrollments e where e.card_id = any (v.card_ids)
		union all select s.profile_id, 'time_entries' from public.time_entries s
		           where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		union all select s.created_by, 'time_entries' from public.time_entries s
		           where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		union all select s.updated_by, 'time_entries' from public.time_entries s
		           where s.track_id = p_track_id or s.channel_id = any (v.channel_ids) or s.card_id = any (v.card_ids)
		union all select sv.owner_id, 'saved_views' from public.saved_views sv where sv.channel_id = any (v.channel_ids)
		union all select w.created_by, 'webhook_endpoints' from public.webhook_endpoints w where w.channel_id = any (v.channel_ids)
		union all select m.classified_by, 'mail_messages' from public.mail_messages m where m.id = any (v.message_ids)
		union all select m.deleted_by, 'mail_messages' from public.mail_messages m where m.id = any (v.message_ids)
		union all select l.set_by, 'mail_message_labels' from public.mail_message_labels l where l.message_id = any (v.message_ids)
		union all select t.recipient_id, 'mail_message_transfers' from public.mail_message_transfers t where t.message_id = any (v.message_ids)
		union all select t.transferred_by, 'mail_message_transfers' from public.mail_message_transfers t where t.message_id = any (v.message_ids)
		union all select t.requested_by, 'mail_trash_moves' from public.mail_trash_moves t where t.message_id = any (v.message_ids)
		union all select r.user_id, 'mail_message_reads' from public.mail_message_reads r where r.message_id = any (v.message_ids)
		union all select k.user_id, 'mail_attachment_risk_acknowledgments' from public.mail_attachment_risk_acknowledgments k
		            join public.mail_attachments a on a.id = k.attachment_id where a.message_id = any (v.message_ids)
		union all select z.snoozed_by, 'mail_thread_snoozes' from public.mail_thread_snoozes z
		           where (z.workspace_id, z.thread_key) in (
				select m.workspace_id, app.cle_fil(m.references_ids, m.rfc822_message_id)
				  from public.mail_messages m where m.id = any (v.message_ids))
		union all select o.created_by, 'mail_outbox' from public.mail_outbox o where o.card_id = any (v.card_ids)
		union all select o.cancelled_by, 'mail_outbox' from public.mail_outbox o where o.card_id = any (v.card_ids)
		union all select d.created_by, 'mail_drafts' from public.mail_drafts d where d.card_id = any (v.card_ids)
		union all select n.recipient_id, 'notifications' from public.notifications n where n.subject_card_id = any (v.card_ids)
		union all select b.created_by, 'budgets' from public.budgets b where b.track_id = p_track_id
		union all select c.created_by, 'card_costs' from public.card_costs c where c.card_id = any (v.card_ids)
		union all select c.settled_by, 'card_costs' from public.card_costs c where c.card_id = any (v.card_ids)
		union all select a.created_by, 'card_cost_actuals' from public.card_cost_actuals a
		            join public.card_costs c on c.id = a.card_cost_id where c.card_id = any (v.card_ids)
		union all select r.created_by, 'card_revenues' from public.card_revenues r where r.card_id = any (v.card_ids)
		union all select r.settled_by, 'card_revenues' from public.card_revenues r where r.card_id = any (v.card_ids)
		union all select a.created_by, 'card_revenue_actuals' from public.card_revenue_actuals a
		            join public.card_revenues r on r.id = a.card_revenue_id where r.card_id = any (v.card_ids)
		union all select m.user_id, 'track_members' from public.track_members m where m.track_id = p_track_id
		union all select m.user_id, 'channel_members' from public.channel_members m where m.channel_id = any (v.channel_ids)
	) x
	where x.pid is not null;
end;
$function$;

CREATE TRIGGER ai_suggestions_before_insert BEFORE INSERT ON public.ai_suggestions FOR EACH ROW EXECUTE FUNCTION app.ai_suggestions_before_insert();
CREATE TRIGGER ai_suggestions_before_update BEFORE UPDATE ON public.ai_suggestions FOR EACH ROW EXECUTE FUNCTION app.ai_suggestions_before_update();
CREATE TRIGGER ai_suggestion_revisions_before_insert BEFORE INSERT ON public.ai_suggestion_revisions FOR EACH ROW EXECUTE FUNCTION app.ai_suggestion_revisions_before_insert();
CREATE TRIGGER ai_suggestion_revisions_refuse_update BEFORE UPDATE ON public.ai_suggestion_revisions FOR EACH ROW EXECUTE FUNCTION app.ai_suggestion_revisions_refuse_update();

alter policy suggestions_ia_creation_admin on public.ai_suggestions rename to ai_suggestions_insert_admin;
alter policy suggestions_ia_lecture_admin on public.ai_suggestions rename to ai_suggestions_select_admin;
alter policy suggestions_ia_maj_admin on public.ai_suggestions rename to ai_suggestions_update_admin;
alter policy suggestions_ia_revisions_creation_admin on public.ai_suggestion_revisions rename to ai_suggestion_revisions_insert_admin;
alter policy suggestions_ia_revisions_lecture_admin on public.ai_suggestion_revisions rename to ai_suggestion_revisions_select_admin;

-- La tâche de la passe des pastilles : même planification, même état, au nom nouveau et à la fonction renommée.
do $$
declare
	j record;
	nouveau bigint;
begin
	select jobid, schedule, active, database, username into j from cron.job where jobname = 'p2enjoy-pastilles-evaluation';
	if found then
		perform cron.unschedule('p2enjoy-pastilles-evaluation');
		select cron.schedule('p2enjoy-label-evaluation', j.schedule, 'select app.labels_wake();') into nouveau;
		if not j.active then perform cron.alter_job(nouveau, active := false); end if;
	end if;
end;
$$;

-- Les secrets du coffre : RENOMMÉS, jamais réécrits (la valeur ne change pas : aucun geste de secret en production).
select vault.update_secret(s.id, null, 'p2enjoy-labels-dispatch') from vault.secrets s where s.name = 'p2enjoy-pastilles-dispatch';
-- La VALEUR du secret du simulateur est un NOM DE SCÉNARIO du simulateur (`pastilles`, devenu `labels`) : elle suit (développement seulement ; une autre valeur reste telle quelle).
select vault.update_secret(s.id, case when s.decrypted_secret = 'pastilles' then 'labels' else null end, 'p2enjoy-labels-simulator')
  from vault.decrypted_secrets s where s.name = 'p2enjoy-pastilles-simulateur';

comment on table public.ai_suggestions is 'CRM-097, INC-286 — docs/SPEC-ia.md §5, §18. Les suggestions de l''assistant IA (ex-`suggestions_ia`).';
comment on table public.ai_suggestion_revisions is 'CRM-097, INC-286 — docs/SPEC-ia.md §5, §18. Les révisions d''une suggestion : la proposition `version: 2` et ses défauts, immuables (ex-`suggestions_ia_revisions`).';


-- =============================================================================================
-- 6. La dernière vérification : plus aucun ancien nom du domaine (la preuve de clôture, côté base)
-- =============================================================================================

do $$
declare
	reste text;
begin
	if pg_catalog.to_regclass('public.suggestions_ia') is not null or pg_catalog.to_regclass('public.suggestions_ia_revisions') is not null then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'une ancienne table subsiste';
	end if;
	-- un corps de fonction qui cite un ancien nom SPÉCIFIQUE (mot entier)
	select pg_catalog.string_agg(distinct n.nspname || '.' || p.proname, ', ') into reste
	  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace, pg_catalog.unnest(array['IA_SIMULATEUR_HOST', '_ia-inbox', '_ia-pastilles', 'abandonnee', 'acceptee', 'accepter_suggestion_ia', 'assistant_indisponible', 'aucune_etape', 'bail_passe_non_rendu', 'bloque_expediteur', 'champ_commun', 'champ_en_double', 'choix_invalide', 'choix_requis', 'cible_check', 'cle_absente', 'cle_de_libelle_ia', 'cle_invalide', 'cle_refusee', 'cles_rejetees', 'consigne_check', 'consigne_invalide', 'defauts_check', 'defauts_proposition_ia', 'delai_depasse', 'demande_check', 'demande_invalide', 'derniere_erreur', 'devise_requise', 'dispatch_refuse', 'document_cible_ia', 'empreinte_check', 'empreinte_initiale', 'en_revue', 'erreur_check', 'erreur_interne', 'etape_en_double', 'etape_initiale', 'exigence_champ_absent', 'exigence_champ_commun_absent', 'exigence_commune_en_double', 'exigence_commune_transition_absente', 'exigence_en_double', 'exigence_transition_absente', 'generation_depuis', 'generation_echouee', 'generation_ecrite', 'generation_en_cours', 'generation_lancee', 'generation_sans_suite', 'inbox_invalide', 'inbox_lent', 'incoherente', 'jetons_entree', 'jetons_sortie', 'lecture_impossible', 'libelle_absent', 'mesures_check', 'methode_refusee', 'modele_absent', 'mois_prochain', 'nature_invalide', 'noeud_archive', 'noeud_deja_au_catalogue', 'noeud_en_double', 'noeud_inconnu', 'noeud_inutilise', 'nom_absent', 'non_lu', 'numero_check', 'ollama-simule', 'origine_check', 'p2enjoy-pastilles-dispatch', 'p2enjoy-pastilles-evaluation', 'p2enjoy-pastilles-simulateur', 'passe_pastilles', 'pastilles_lentes', 'pastilles_reveiller', 'plan_inbox_echoue', 'plan_inbox_ecrit', 'plan_inbox_lance', 'portee_check', 'portee_invalide', 'pose_pastille', 'probabilite_invalide', 'proposition_check', 'proposition_du_workflow', 'proposition_ia_bien_formee', 'regle_champ_absent', 'regle_en_double', 'regle_etape_absente', 'remappage_cible_absente', 'remappage_en_double', 'remappage_origine_inconnue', 'remappage_requis', 'reponse_invalide', 'retire_pastille', 'route_inconnue', 'sans_suite', 'semaine_prochaine', 'serveur_injoignable', 'session_requise', 'statut_check', 'suggestion_figee', 'suggestion_id_numero_key', 'suggestion_introuvable', 'suggestions_ia', 'suggestions_ia_avant_creation', 'suggestions_ia_avant_maj', 'suggestions_ia_creation_admin', 'suggestions_ia_lecture_admin', 'suggestions_ia_maj_admin', 'suggestions_ia_revisions', 'suggestions_ia_revisions_avant_creation', 'suggestions_ia_revisions_creation_admin', 'suggestions_ia_revisions_immuables', 'suggestions_ia_revisions_lecture_admin', 'suggestions_ia_revisions_refuser_mutation', 'supprime_ici', 'supprime_partout', 'transition_boucle', 'transition_en_double', 'transition_etape_absente', 'transition_sans_libelle', 'type_inconnu', 'type_non_modifiable', 'version_retour_id', 'version_retour_id_fkey', 'visibilite_invalide', 'workflow_cree_id', 'workflow_cree_id_fkey', 'workflow_introuvable', 'x-ia-simulateur', 'x-pastilles-dispatch']) as ancien
	 where n.nspname in ('public', 'app') and p.prokind in ('f', 'p') and p.prosrc ~ ('(^|[^[:alnum:]_-])' || ancien || '([^[:alnum:]_-]|$)');
	if reste is not null then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'ces fonctions citent encore un ancien nom : ' || reste;
	end if;
	-- un littéral GÉNÉRIQUE entre apostrophes dans le corps d'une fonction du domaine
	select pg_catalog.string_agg(distinct p.proname, ', ') into reste
	  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace, pg_catalog.unnest(array['accepte', 'affaire', 'affaires', 'aide', 'attente', 'catalogue', 'champ', 'champs', 'chemin', 'choix', 'cible', 'classe', 'cle', 'commentaire_requis', 'consigne', 'de', 'declasse', 'defauts', 'demain', 'demande', 'devise', 'disponible', 'duree', 'duree_ms', 'ecartes', 'echec', 'echecs', 'erreur', 'etape', 'etapes', 'etat', 'evaluer', 'evalues', 'evenement', 'exigences', 'exigences_communes', 'expediteur', 'fil', 'fils', 'fonction', 'genre', 'ia', 'initiale', 'invalide', 'issue', 'libelle', 'lu', 'membre', 'modele', 'motif', 'noeud', 'noeuds', 'nom', 'nombre', 'numero', 'objet', 'origine', 'panne', 'pastille', 'pastilles', 'portee', 'probabilite', 'proposition', 'raison', 'refuse', 'regles', 'rejetees', 'remappages', 'revue', 'simulee', 'sommeil', 'statut', 'transfere', 'valeurs', 'valide', 'vers', 'visibilite']) as ancien
	 where n.nspname in ('public', 'app') and p.prokind in ('f', 'p')
	   and p.proname ~ '^(ai_|accept_ai|workflow_proposal|labels_wake|record_label_evaluation|verify_label_dispatch)' and p.prosrc like '%''' || ancien || '''%';
	if reste is not null then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'ces fonctions du domaine citent encore un nom français : ' || reste;
	end if;
	-- le coffre et les tâches
	if exists (select 1 from vault.secrets where name in ('p2enjoy-pastilles-dispatch', 'p2enjoy-pastilles-simulateur')) or exists (select 1 from cron.job where jobname = 'p2enjoy-pastilles-evaluation') then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'un secret ou une tâche garde son ancien nom';
	end if;
	if exists (select 1 from vault.decrypted_secrets where name = 'p2enjoy-labels-simulator' and decrypted_secret = 'pastilles') then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'le secret du simulateur garde son ancien nom de scénario';
	end if;
	-- les valeurs stockées, les clés de propositions et les codes de défauts : seuls les nouveaux subsistent
	if exists (select 1 from public.ai_suggestions where scope not in ('workflow', 'steps', 'transitions', 'fields') or status not in ('in_review', 'accepted', 'abandoned'))
	   or exists (select 1 from public.ai_suggestion_revisions where origin not in ('ai', 'correction') or proposal ->> 'version' is distinct from '2')
 then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'une valeur stockée garde son ancien nom';
	end if;
	if exists (select 1 from public.ai_suggestion_revisions r where r.proposal ?| array['noeuds', 'etapes', 'champs', 'regles', 'exigences', 'exigences_communes', 'remappages']) then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'une proposition garde une clé de version 1';
	end if;
	if exists (select 1 from public.ai_suggestion_revisions r, pg_catalog.jsonb_array_elements(r.defects) e where (e ->> 'code') <> all (array['common_field', 'currency_required', 'field_duplicate', 'initial_step_count', 'key_invalid', 'label_missing', 'name_missing', 'native_field', 'nature_invalid', 'no_step', 'node_already_in_catalog', 'node_archived', 'node_duplicate', 'node_unknown', 'node_unused', 'options_invalid', 'options_required', 'probability_invalid', 'remapping_duplicate', 'remapping_required', 'remapping_source_unknown', 'remapping_target_missing', 'required_common_field_duplicate', 'required_common_field_missing', 'required_common_field_transition_missing', 'required_field_duplicate', 'required_field_missing', 'required_field_transition_missing', 'rule_duplicate', 'rule_field_missing', 'rule_step_missing', 'step_duplicate', 'step_probability_invalid', 'transition_duplicate', 'transition_label_missing', 'transition_loop', 'transition_step_missing', 'type_not_editable', 'type_unknown', 'visibility_invalid']) or e ? 'chemin' or e ? 'valeurs') then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'un défaut garde un ancien code ou une ancienne clé';
	end if;
	raise notice 'INC-286 lot 4 : % suggestion(s), % révision(s), % évaluation(s) converties',
		pg_catalog.current_setting('inc286l4.suggestions'), pg_catalog.current_setting('inc286l4.revisions'), pg_catalog.current_setting('inc286l4.evaluations');
end;
$$;
\endif
