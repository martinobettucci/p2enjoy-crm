-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot J » du backlog) : la migration INVERSE de `0213_assistant_ia_anglais.sql` — hors du runner.
-- @spec docs/SPEC-ia.md §18.3 (retour arrière) ; docs/PROD_MIGRATIONS.md
--
-- RETOUR ARRIÈRE de l'assistant IA en anglais : les tables, colonnes, contraintes, valeurs, propositions (`version: 2` -> `1`), défauts, fonctions (droits relevés), déclencheurs,
-- politiques, tâche et secrets du coffre reviennent à leurs noms d'avant. À jouer avec la fonction `ia`, la webapp, le simulateur et le seed de la révision d'avant redéployés.
-- Une transaction. Les propositions écrites en `version: 2` depuis la migration REVIENNENT en `version: 1` (la conversion est une bijection).

begin;

create function pg_temp.i4_conv_proposal(p jsonb) returns jsonb language plpgsql as $f$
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
			nroot := case seg when 'version' then 'version' when 'workflow' then 'workflow' when 'nodes' then 'noeuds' when 'steps' then 'etapes' when 'transitions' then 'transitions' when 'fields' then 'champs' when 'rules' then 'regles' when 'required_fields' then 'exigences' when 'required_common_fields' then 'exigences_communes' when 'remappings' then 'remappages' else null end;
			nouvelle := nroot;
			racine := seg;
		else
			nouvelle := case racine
								when 'workflow' then case seg when 'name' then 'nom' else null end
				when 'nodes' then case seg when 'key' then 'cle' when 'label' then 'libelle' when 'nature' then 'nature' when 'probability' then 'probabilite' else null end
				when 'steps' then case seg when 'node' then 'noeud' when 'is_initial' then 'initiale' when 'label' then 'label' when 'probability' then 'probability' else null end
				when 'transitions' then case seg when 'from' then 'de' when 'to' then 'vers' when 'label' then 'libelle' when 'require_comment' then 'commentaire_requis' else null end
				when 'fields' then case seg when 'key' then 'cle' when 'label' then 'libelle' when 'type' then 'type' when 'options' then 'choix' when 'currency' then 'devise' when 'help_text' then 'aide' else null end
				when 'rules' then case seg when 'field' then 'champ' when 'step' then 'etape' when 'visibility' then 'visibilite' else null end
				when 'required_fields' then case seg when 'from' then 'de' when 'to' then 'vers' when 'field' then 'champ' else null end
				when 'required_common_fields' then case seg when 'from' then 'de' when 'to' then 'vers' when 'field' then 'champ' else null end
				when 'remappings' then case seg when 'from' then 'de' when 'to' then 'vers' else null end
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
		if k not in ('code', 'path', 'values') then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé de défaut inconnue : %s', k); end if;
	end loop;
	ncode := case d ->> 'code' when 'name_missing' then 'nom_absent' when 'node_duplicate' then 'noeud_en_double' when 'node_unknown' then 'noeud_inconnu' when 'node_unused' then 'noeud_inutilise' when 'node_archived' then 'noeud_archive' when 'node_already_in_catalog' then 'noeud_deja_au_catalogue' when 'nature_invalid' then 'nature_invalide' when 'no_step' then 'aucune_etape' when 'initial_step_count' then 'etape_initiale' when 'step_duplicate' then 'etape_en_double' when 'probability_invalid' then 'probabilite_invalide' when 'transition_label_missing' then 'transition_sans_libelle' when 'transition_step_missing' then 'transition_etape_absente' when 'transition_duplicate' then 'transition_en_double' when 'transition_loop' then 'transition_boucle' when 'rule_field_missing' then 'regle_champ_absent' when 'rule_step_missing' then 'regle_etape_absente' when 'rule_duplicate' then 'regle_en_double' when 'required_field_missing' then 'exigence_champ_absent' when 'required_field_transition_missing' then 'exigence_transition_absente' when 'required_field_duplicate' then 'exigence_en_double' when 'required_common_field_transition_missing' then 'exigence_commune_transition_absente' when 'required_common_field_missing' then 'exigence_champ_commun_absent' when 'required_common_field_duplicate' then 'exigence_commune_en_double' when 'remapping_required' then 'remappage_requis' when 'remapping_source_unknown' then 'remappage_origine_inconnue' when 'remapping_target_missing' then 'remappage_cible_absente' when 'remapping_duplicate' then 'remappage_en_double' when 'label_missing' then 'libelle_absent' when 'key_invalid' then 'cle_invalide' when 'type_unknown' then 'type_inconnu' when 'type_not_editable' then 'type_non_modifiable' when 'options_required' then 'choix_requis' when 'options_invalid' then 'choix_invalide' when 'currency_required' then 'devise_requise' when 'field_duplicate' then 'champ_en_double' when 'visibility_invalid' then 'visibilite_invalide' else (case when d ->> 'code' in ('common_field', 'native_field', 'step_probability_invalid') then d ->> 'code' else null end) end;
	if ncode is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('code de défaut inconnu : %s', d ->> 'code'); end if;
	for vk, vv in select * from pg_catalog.jsonb_each(coalesce(d -> 'values', '{}'::jsonb)) loop
		nvk := case when d ->> 'code' in ('common_field', 'native_field', 'step_probability_invalid') then (case when vk in ('nature', 'type', 'key', 'native', 'common_key', 'common_label') or vk in ('count', 'cards') then vk else null end)
		            else (case vk when 'key' then 'cle' when 'from' then 'de' when 'to' then 'vers' when 'field' then 'champ' when 'step' then 'etape' when 'options' then 'choix' when 'visibility' then 'visibilite' when 'count' then 'nombre' when 'cards' then 'affaires' else (case when vk in ('nature', 'type', 'key', 'native', 'common_key', 'common_label') then vk else null end) end) end;
		if nvk is null then raise exception 'inc286_valeur_inconnue' using errcode = '22023', detail = pg_catalog.format('clé de valeurs de défaut inconnue : %s', vk); end if;
		nvals := nvals || pg_catalog.jsonb_build_object(nvk, vv);
	end loop;
	return pg_catalog.jsonb_build_object('code', ncode, 'chemin', pg_temp.i4_conv_path(d ->> 'path'), 'valeurs', nvals);
end;
$f$;

alter table public.ai_suggestions drop constraint ai_suggestions_decision_check;
alter table public.ai_suggestions drop constraint ai_suggestions_last_error_check;
alter table public.ai_suggestions drop constraint ai_suggestions_scope_check;
alter table public.ai_suggestions drop constraint ai_suggestions_status_check;
alter table public.ai_suggestion_revisions drop constraint ai_suggestion_revisions_measures_check;
alter table public.ai_suggestion_revisions drop constraint ai_suggestion_revisions_origin_check;
alter table public.mail_label_evaluations drop constraint mail_label_evaluations_last_error_check;
drop trigger ai_suggestions_before_insert on public.ai_suggestions;
drop trigger ai_suggestions_before_update on public.ai_suggestions;
drop trigger ai_suggestion_revisions_before_insert on public.ai_suggestion_revisions;
drop trigger ai_suggestion_revisions_refuse_update on public.ai_suggestion_revisions;
alter policy ai_suggestions_insert_admin on public.ai_suggestions rename to suggestions_ia_creation_admin;
alter policy ai_suggestions_select_admin on public.ai_suggestions rename to suggestions_ia_lecture_admin;
alter policy ai_suggestions_update_admin on public.ai_suggestions rename to suggestions_ia_maj_admin;
alter policy ai_suggestion_revisions_insert_admin on public.ai_suggestion_revisions rename to suggestions_ia_revisions_creation_admin;
alter policy ai_suggestion_revisions_select_admin on public.ai_suggestion_revisions rename to suggestions_ia_revisions_lecture_admin;

update public.ai_suggestions set
	scope = case scope when 'steps' then 'etapes' when 'fields' then 'champs' else scope end,
	status = case status when 'in_review' then 'en_revue' when 'accepted' then 'acceptee' when 'abandoned' then 'abandonnee' else status end,
	last_error = case last_error when 'timeout' then 'delai_depasse' when 'server_unreachable' then 'serveur_injoignable' when 'key_rejected' then 'cle_refusee' when 'invalid_response' then 'reponse_invalide' else last_error end;
update public.ai_suggestion_revisions r set
	origin = case origin when 'ai' then 'ia' else origin end,
	proposal = pg_temp.i4_conv_proposal(proposal),
	defects = coalesce((select pg_catalog.jsonb_agg(pg_temp.i4_conv_defect(e.d) order by e.ord) from pg_catalog.jsonb_array_elements(r.defects) with ordinality as e (d, ord)), '[]'::jsonb);
update public.mail_label_evaluations set last_error = case last_error when 'timeout' then 'delai_depasse' when 'server_unreachable' then 'serveur_injoignable' when 'key_rejected' then 'cle_refusee' when 'invalid_response' then 'reponse_invalide' else last_error end where last_error is not null;

alter table public.ai_suggestions rename column scope to portee;
alter table public.ai_suggestions rename column request to demande;
alter table public.ai_suggestions rename column status to statut;
alter table public.ai_suggestions rename column initial_fingerprint to empreinte_initiale;
alter table public.ai_suggestions rename column generating_since to generation_depuis;
alter table public.ai_suggestions rename column last_error to derniere_erreur;
alter table public.ai_suggestions rename column rollback_version_id to version_retour_id;
alter table public.ai_suggestions rename column created_workflow_id to workflow_cree_id;
alter table public.ai_suggestion_revisions rename column number to numero;
alter table public.ai_suggestion_revisions rename column origin to origine;
alter table public.ai_suggestion_revisions rename column instruction to consigne;
alter table public.ai_suggestion_revisions rename column proposal to proposition;
alter table public.ai_suggestion_revisions rename column defects to defauts;
alter table public.ai_suggestion_revisions rename column model to modele;
alter table public.ai_suggestion_revisions rename column input_tokens to jetons_entree;
alter table public.ai_suggestion_revisions rename column output_tokens to jetons_sortie;
alter table public.ai_suggestion_revisions rename column duration_ms to duree_ms;

alter table public.ai_suggestions rename constraint ai_suggestions_target_check to suggestions_ia_cible_check;
alter table public.ai_suggestions rename constraint ai_suggestions_created_by_fkey to suggestions_ia_created_by_fkey;
alter table public.ai_suggestions rename constraint ai_suggestions_decided_by_fkey to suggestions_ia_decided_by_fkey;
alter table public.ai_suggestions rename constraint ai_suggestions_request_check to suggestions_ia_demande_check;
alter table public.ai_suggestions rename constraint ai_suggestions_initial_fingerprint_check to suggestions_ia_empreinte_check;
alter table public.ai_suggestions rename constraint ai_suggestions_id_workspace_id_key to suggestions_ia_id_workspace_id_key;
alter table public.ai_suggestions rename constraint ai_suggestions_pkey to suggestions_ia_pkey;
alter table public.ai_suggestions rename constraint ai_suggestions_rollback_version_id_fkey to suggestions_ia_version_retour_id_fkey;
alter table public.ai_suggestions rename constraint ai_suggestions_created_workflow_id_fkey to suggestions_ia_workflow_cree_id_fkey;
alter table public.ai_suggestions rename constraint ai_suggestions_workflow_id_workspace_id_fkey to suggestions_ia_workflow_id_workspace_id_fkey;
alter table public.ai_suggestions rename constraint ai_suggestions_workspace_id_fkey to suggestions_ia_workspace_id_fkey;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_instruction_check to suggestions_ia_revisions_consigne_check;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_created_by_fkey to suggestions_ia_revisions_created_by_fkey;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_defects_check to suggestions_ia_revisions_defauts_check;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_number_check to suggestions_ia_revisions_numero_check;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_pkey to suggestions_ia_revisions_pkey;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_proposal_check to suggestions_ia_revisions_proposition_check;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_suggestion_fkey to suggestions_ia_revisions_suggestion_fkey;
alter table public.ai_suggestion_revisions rename constraint ai_suggestion_revisions_suggestion_id_number_key to suggestions_ia_revisions_suggestion_id_numero_key;
alter table public.ai_suggestions rename to suggestions_ia;
comment on table public.suggestions_ia is null;
alter table public.ai_suggestion_revisions rename to suggestions_ia_revisions;
comment on table public.suggestions_ia_revisions is null;
alter table public.suggestions_ia add constraint suggestions_ia_decision_check CHECK (((statut = 'en_revue'::text) = (decided_at IS NULL)));
alter table public.suggestions_ia add constraint suggestions_ia_erreur_check CHECK (((derniere_erreur IS NULL) OR (derniere_erreur = ANY (ARRAY['delai_depasse'::text, 'serveur_injoignable'::text, 'cle_refusee'::text, 'reponse_invalide'::text]))));
alter table public.suggestions_ia add constraint suggestions_ia_portee_check CHECK ((portee = ANY (ARRAY['workflow'::text, 'etapes'::text, 'transitions'::text, 'champs'::text])));
alter table public.suggestions_ia add constraint suggestions_ia_statut_check CHECK ((statut = ANY (ARRAY['en_revue'::text, 'acceptee'::text, 'abandonnee'::text])));
alter table public.suggestions_ia_revisions add constraint suggestions_ia_revisions_mesures_check CHECK ( CASE origine WHEN 'ia'::text THEN ((modele IS NOT NULL) AND (jetons_entree >= 0) AND (jetons_sortie >= 0) AND (duree_ms >= 0)) ELSE ((modele IS NULL) AND (jetons_entree IS NULL) AND (jetons_sortie IS NULL) AND (duree_ms IS NULL)) END);
alter table public.suggestions_ia_revisions add constraint suggestions_ia_revisions_origine_check CHECK ((origine = ANY (ARRAY['ia'::text, 'correction'::text])));
alter table public.mail_label_evaluations add constraint mail_label_evaluations_last_error_check check (last_error = any (array['delai_depasse', 'serveur_injoignable', 'cle_refusee', 'reponse_invalide']));

drop function if exists public.accept_ai_suggestion(uuid);
CREATE FUNCTION public.accepter_suggestion_ia(p_suggestion uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	appelant      uuid := auth.uid();
	la_suggestion public.suggestions_ia%rowtype;
	espace        uuid;
	proposition   jsonb;
	defauts       jsonb;
	le_workflow   uuid;
	noeuds        jsonb := '{}'::jsonb;
	etapes        jsonb := '{}'::jsonb;
	aretes        jsonb := '{}'::jsonb;
	champs        jsonb := '{}'::jsonb;
	e             record;
	identifiant   uuid;
	options       jsonb;
	le_vivant     public.workflows;
	derniere      public.workflow_versions;
	point_retour  public.workflow_versions;
	doc           jsonb;
	remappages    jsonb;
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
	select * into la_suggestion from public.suggestions_ia where id = p_suggestion for update;
	if not found or not app.is_workspace_admin(la_suggestion.workspace_id) then
		raise exception 'suggestion introuvable' using errcode = 'PT404';
	end if;
	espace := la_suggestion.workspace_id;

	-- 3. à 6.
	if la_suggestion.statut <> 'en_revue' then
		raise exception 'suggestion figee' using errcode = 'P0001';
	end if;
	-- 4 bis et 4 ter — une MODIFICATION (docs/SPEC-ia.md §13.4) : le workflow ciblé est vivant, et n'a pas bougé depuis
	-- la création de la suggestion. `PT409` : l'état du monde a changé sous la demande — une revue est nécessaire.
	if la_suggestion.workflow_id is not null then
		select w.* into le_vivant from public.workflows w where w.id = la_suggestion.workflow_id for update;
		if le_vivant.archived_at is not null then
			raise exception 'workflow archive' using errcode = 'P0001';
		end if;
		if app.workflow_composition_fingerprint(le_vivant.id) is distinct from la_suggestion.empreinte_initiale then
			raise exception 'workflow modifie' using errcode = 'PT409',
				detail = 'la composition du workflow a change depuis la creation de la suggestion';
		end if;
	end if;
	if la_suggestion.generation_depuis is not null and la_suggestion.generation_depuis > now() - interval '180 seconds' then
		raise exception 'generation en cours' using errcode = 'P0001';
	end if;
	select r.proposition into proposition
	  from public.suggestions_ia_revisions r
	 where r.suggestion_id = p_suggestion
	 order by r.numero desc
	 limit 1;
	if proposition is null then
		raise exception 'aucune revision' using errcode = 'P0001';
	end if;

	-- 7. Recontrôlée MAINTENANT : le catalogue a pu changer depuis la révision.
	defauts := app.defauts_proposition_ia(espace, proposition, la_suggestion.workflow_id);
	if jsonb_array_length(defauts) > 0 then
		raise exception 'proposition non conforme' using errcode = 'P0001',
			detail = format('%s defaut(s)', jsonb_array_length(defauts));
	end if;

	-- UNE MODIFICATION — docs/SPEC-ia.md §13.4 : le point de retour, les nœuds proposés, la cible traduite en document
	-- de composition, puis le CŒUR DE LA RESTAURATION (`app.appliquer_composition`), qui l'applique.
	if la_suggestion.workflow_id is not null then
		-- Effet 1 — le point de retour, par la règle exacte de la restauration (§7 ter.13.5 du moteur) : publié si la
		-- dernière version ne photographie pas déjà la composition vivante.
		select v.* into derniere from public.workflow_versions v
		 where v.workflow_id = le_vivant.id order by v.version_number desc limit 1;
		if derniere.composition_fingerprint is distinct from la_suggestion.empreinte_initiale then
			point_retour := public.publish_workflow_version(le_vivant.id, 'Point de retour avant une suggestion de l''IA');
		else
			point_retour := derniere;
		end if;

		-- Effet 2 — les nœuds proposés entrent au catalogue.
		for e in select value as v from jsonb_array_elements(proposition -> 'noeuds') loop
			insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability)
			values (espace, e.v ->> 'cle', btrim(e.v ->> 'libelle'), e.v ->> 'nature',
			        case e.v ->> 'nature' when 'won' then 'success' when 'lost' then 'danger' else 'brand' end,
			        (e.v ->> 'probabilite')::numeric);
		end loop;

		-- Effet 3 — la cible en document, les remappages en `step_overrides`.
		doc := app.document_cible_ia(le_vivant.id, proposition);
		select coalesce(jsonb_agg(jsonb_build_object(
				'from_step_id', (select x ->> 'id' from jsonb_array_elements(app.workflow_composition_document(le_vivant.id) -> 'steps') x
				                  where x ->> 'node_key' = r ->> 'de'),
				'to_step_id', (select x ->> 'id' from jsonb_array_elements(doc -> 'steps') x
				                where x ->> 'node_id' = (select n.id::text from public.workflow_nodes_catalog n
				                                          where n.workspace_id = espace and n.key = r ->> 'vers' and n.archived_at is null)))), '[]'::jsonb)
		  into remappages
		  from jsonb_array_elements(coalesce(proposition -> 'remappages', '[]'::jsonb)) r;

		-- Effet 4 — le cœur de la restauration applique le document. Une affaire peut aller vers une étape que la
		-- suggestion AJOUTE : le cœur pose les étapes nouvelles avant de déplacer les affaires (INC-270).
		perform app.appliquer_composition(le_vivant.id, espace, doc, remappages);
		if btrim(proposition -> 'workflow' ->> 'nom') <> le_vivant.name then
			update public.workflows set name = btrim(proposition -> 'workflow' ->> 'nom') where id = le_vivant.id;
		end if;

		-- Effet 5 — la décision, avec son point de retour.
		update public.suggestions_ia
		   set statut = 'acceptee', version_retour_id = point_retour.id
		 where id = p_suggestion;
		return le_vivant.id;
	end if;

	-- Effet 1 — le workflow ; le défaut de l'espace s'il n'en a aucun, archivé compris.
	insert into public.workflows (workspace_id, name, scope, is_default)
	values (espace, btrim(proposition -> 'workflow' ->> 'nom'), 'global',
	        not exists (select 1 from public.workflows w where w.workspace_id = espace and w.is_default))
	returning id into le_workflow;

	-- Effet 2 — les nœuds proposés ; la couleur suit la nature.
	for e in select value as v from jsonb_array_elements(proposition -> 'noeuds') loop
		insert into public.workflow_nodes_catalog (workspace_id, key, label, kind, color, default_probability)
		values (espace, e.v ->> 'cle', btrim(e.v ->> 'libelle'), e.v ->> 'nature',
		        case e.v ->> 'nature' when 'won' then 'success' when 'lost' then 'danger' else 'brand' end,
		        (e.v ->> 'probabilite')::numeric)
		returning id into identifiant;
		noeuds := noeuds || jsonb_build_object(e.v ->> 'cle', identifiant);
	end loop;

	-- Effet 3 — les étapes, dans l'ordre de la proposition ; leur nom et leur probabilité en surcharge quand ils diffèrent
	-- de ceux de leur nœud (`CRM-113`, docs/SPEC-ia.md §14.3).
	for e in select value as v, ordinality as rang from jsonb_array_elements(proposition -> 'etapes') with ordinality loop
		le_noeud := coalesce((noeuds ->> (e.v ->> 'noeud'))::uuid,
		                     (select n.id from public.workflow_nodes_catalog n
		                       where n.workspace_id = espace and n.key = e.v ->> 'noeud' and n.archived_at is null));
		surcharges := app.ai_step_overrides(le_noeud, e.v, null, null, false);
		insert into public.workflow_steps (workflow_id, workspace_id, node_id, position, is_initial, label_override, probability_override)
		values (le_workflow, espace, le_noeud, e.rang, (e.v -> 'initiale') = 'true'::jsonb,
		        surcharges ->> 'label_override', (surcharges ->> 'probability_override')::numeric)
		returning id into identifiant;
		etapes := etapes || jsonb_build_object(e.v ->> 'noeud', identifiant);
	end loop;

	-- Effet 4 — les transitions.
	for e in select value as v from jsonb_array_elements(proposition -> 'transitions') loop
		insert into public.workflow_transitions (workflow_id, workspace_id, from_step_id, to_step_id, label, require_comment)
		values (le_workflow, espace, (etapes ->> (e.v ->> 'de'))::uuid, (etapes ->> (e.v ->> 'vers'))::uuid,
		        btrim(e.v ->> 'libelle'), (e.v -> 'commentaire_requis') = 'true'::jsonb)
		returning id into identifiant;
		aretes := aretes || jsonb_build_object(format('%s>%s', e.v ->> 'de', e.v ->> 'vers'), identifiant);
	end loop;

	-- Effet 5 — les champs ; la clé d'un choix est dérivée de son libellé.
	for e in select value as v, ordinality as rang from jsonb_array_elements(proposition -> 'champs') with ordinality loop
		options := case
			when e.v ->> 'type' in ('select', 'multiselect') then jsonb_build_object('choices',
				(select jsonb_agg(jsonb_build_object('key', app.cle_de_libelle_ia(c.libelle), 'label', btrim(c.libelle)) order by c.rang)
				   from jsonb_array_elements_text(e.v -> 'choix') with ordinality as c(libelle, rang)))
			when e.v ->> 'type' = 'money' then jsonb_build_object('currency', e.v ->> 'devise')
			else '{}'::jsonb
		end;
		insert into public.form_fields (workflow_id, workspace_id, key, label, type, options, help_text, position)
		values (le_workflow, espace, e.v ->> 'cle', btrim(e.v ->> 'libelle'), e.v ->> 'type', options,
		        nullif(btrim(e.v ->> 'aide'), ''), e.rang)
		returning id into identifiant;
		champs := champs || jsonb_build_object(e.v ->> 'cle', identifiant);
	end loop;

	-- Effet 6 — les règles, puis les exigences.
	insert into public.form_field_rules (field_id, step_id, workflow_id, workspace_id, visibility)
	select (champs ->> (r ->> 'champ'))::uuid, (etapes ->> (r ->> 'etape'))::uuid, le_workflow, espace, r ->> 'visibilite'
	  from jsonb_array_elements(proposition -> 'regles') r;

	insert into public.workflow_transition_required_fields (transition_id, field_id)
	select (aretes ->> format('%s>%s', x ->> 'de', x ->> 'vers'))::uuid, (champs ->> (x ->> 'champ'))::uuid
	  from jsonb_array_elements(proposition -> 'exigences') x;

	-- `CRM-112` T2.d.2 (décision 825) : les exigences de champ commun, résolues par clé dans l'espace.
	insert into public.workflow_transition_required_common_fields (transition_id, common_field_id)
	select (aretes ->> format('%s>%s', x ->> 'de', x ->> 'vers'))::uuid, f.id
	  from jsonb_array_elements(coalesce(proposition -> 'exigences_communes', '[]'::jsonb)) x
	  join public.card_common_fields f on f.workspace_id = espace and f.key = x ->> 'champ' and f.archived_at is null;

	-- Effet 7 — la décision ; `decided_by` et `decided_at` sont posés par le trigger.
	update public.suggestions_ia
	   set statut = 'acceptee', workflow_cree_id = le_workflow
	 where id = p_suggestion;

	return le_workflow;
end;
$function$;
revoke all on function public.accepter_suggestion_ia(uuid) from public, anon, authenticated, service_role;
grant execute on function public.accepter_suggestion_ia(uuid) to authenticated, service_role;
comment on function public.accepter_suggestion_ia(uuid) is 'Accepte une suggestion de l''assistant IA. Création : le workflow entier en une transaction (CRM-097 T2). Modification : point de retour publié, nœuds proposés, cible traduite en document, appliquée par le cœur de la restauration de CRM-078 (CRM-097 T3). SECURITY DEFINER, refus écrits à la main. docs/SPEC-ia.md §12.3, §13.4.';

drop function if exists public.workflow_proposal(uuid);
CREATE FUNCTION public.proposition_du_workflow(p_workflow uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select jsonb_build_object(
		'version', 1,
		'workflow', jsonb_build_object('nom', w.name),
		'noeuds', '[]'::jsonb,
		'etapes', coalesce((
			-- `CRM-113` (docs/SPEC-ia.md §14.4) : le nom et la probabilité EFFECTIFS de l'étape, tels que l'écran les montre.
			select jsonb_agg(jsonb_build_object('noeud', n.key, 'initiale', s.is_initial,
			                                    'label', coalesce(s.label_override, n.label),
			                                    'probability', coalesce(s.probability_override, n.default_probability))
			                 order by s.position, s.id)
			  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
			 where s.workflow_id = w.id), '[]'::jsonb),
		'transitions', coalesce((
			select jsonb_agg(jsonb_build_object('de', nd.key, 'vers', nv.key, 'libelle', coalesce(t.label, ''),
			                                    'commentaire_requis', t.require_comment)
			                 order by sd.position, sv.position, t.id)
			  from public.workflow_transitions t
			  join public.workflow_steps sd on sd.id = t.from_step_id
			  join public.workflow_nodes_catalog nd on nd.id = sd.node_id
			  join public.workflow_steps sv on sv.id = t.to_step_id
			  join public.workflow_nodes_catalog nv on nv.id = sv.node_id
			 where t.workflow_id = w.id), '[]'::jsonb),
		'champs', coalesce((
			select jsonb_agg(jsonb_build_object(
				'cle', f.key, 'libelle', f.label, 'type', f.type,
				'choix', case when jsonb_typeof(f.options -> 'choices') = 'array'
				              then (select coalesce(jsonb_agg(c.choix ->> 'label' order by c.rang), '[]'::jsonb)
				                      from jsonb_array_elements(f.options -> 'choices') with ordinality as c(choix, rang))
				              else null end,
				'devise', f.options ->> 'currency',
				'aide', f.help_text) order by f.position, f.id)
			  from public.form_fields f
			 where f.workflow_id = w.id and f.archived_at is null), '[]'::jsonb),
		'regles', coalesce((
			select jsonb_agg(jsonb_build_object('champ', f.key, 'etape', n.key, 'visibilite', r.visibility)
			                 order by f.position, s.position)
			  from public.form_field_rules r
			  join public.form_fields f on f.id = r.field_id and f.archived_at is null
			  join public.workflow_steps s on s.id = r.step_id
			  join public.workflow_nodes_catalog n on n.id = s.node_id
			 where r.workflow_id = w.id), '[]'::jsonb),
		'exigences', coalesce((
			select jsonb_agg(jsonb_build_object('de', nd.key, 'vers', nv.key, 'champ', f.key)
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
		select jsonb_build_object('exigences_communes', jsonb_agg(jsonb_build_object('de', nd.key, 'vers', nv.key, 'champ', f.key)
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
revoke all on function public.proposition_du_workflow(uuid) from public, anon, authenticated, service_role;
grant execute on function public.proposition_du_workflow(uuid) to authenticated, service_role;

drop function if exists app.ai_proposal_defects(uuid,jsonb,uuid);
CREATE FUNCTION app.defauts_proposition_ia(p_workspace uuid, p_proposition jsonb, p_workflow uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare
	defauts    jsonb := '[]'::jsonb;
	cle_forme  constant text := '^[a-z0-9]+(-[a-z0-9]+)*$';
	vivants    text[];
	archives   text[];
	proposes   text[] := '{}';
	vises      text[] := '{}';
	etapes     text[] := '{}';
	aretes     text[] := '{}';
	champs     text[] := '{}';
	couples    text[] := '{}';
	liaisons   text[] := '{}';
	e          record;
	c          record;
	cle        text;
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
	if not app.proposition_ia_bien_formee(p_proposition) then
		raise exception 'proposition mal formee' using errcode = '22023';
	end if;

	select coalesce(array_agg(n.key) filter (where n.archived_at is null), '{}'),
	       coalesce(array_agg(n.key) filter (where n.archived_at is not null), '{}')
	  into vivants, archives
	  from public.workflow_nodes_catalog n
	 where n.workspace_id = p_workspace;

	if btrim(p_proposition -> 'workflow' ->> 'nom') = '' then
		defauts := defauts || jsonb_build_object('code', 'nom_absent', 'chemin', 'workflow.nom', 'valeurs', '{}'::jsonb);
	end if;

	-- Les nœuds proposés.
	select coalesce(array_agg(x ->> 'noeud'), '{}') into vises from jsonb_array_elements(p_proposition -> 'etapes') x;
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'noeuds') with ordinality loop
		cle := e.v ->> 'cle';
		if cle !~ cle_forme then
			defauts := defauts || jsonb_build_object('code', 'cle_invalide', 'chemin', format('noeuds[%s].cle', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if cle = any (proposes) then
			defauts := defauts || jsonb_build_object('code', 'noeud_en_double', 'chemin', format('noeuds[%s]', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if cle = any (vivants) then
			defauts := defauts || jsonb_build_object('code', 'noeud_deja_au_catalogue', 'chemin', format('noeuds[%s]', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if cle = any (archives) then
			defauts := defauts || jsonb_build_object('code', 'noeud_archive', 'chemin', format('noeuds[%s]', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if btrim(e.v ->> 'libelle') = '' then
			defauts := defauts || jsonb_build_object('code', 'libelle_absent', 'chemin', format('noeuds[%s].libelle', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if (e.v ->> 'nature') not in ('open', 'won', 'lost') then
			defauts := defauts || jsonb_build_object('code', 'nature_invalide', 'chemin', format('noeuds[%s].nature', e.i), 'valeurs', jsonb_build_object('cle', cle, 'nature', e.v ->> 'nature'));
		end if;
		if jsonb_typeof(e.v -> 'probabilite') is distinct from 'number'
		   or (e.v ->> 'probabilite')::numeric not between 0 and 100 then
			defauts := defauts || jsonb_build_object('code', 'probabilite_invalide', 'chemin', format('noeuds[%s].probabilite', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if not (cle = any (vises)) then
			defauts := defauts || jsonb_build_object('code', 'noeud_inutilise', 'chemin', format('noeuds[%s]', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		proposes := proposes || cle;
	end loop;

	-- Les étapes : chacune vise un nœud connu et vivant, une seule fois ; exactement une est initiale.
	if jsonb_array_length(p_proposition -> 'etapes') = 0 then
		defauts := defauts || jsonb_build_object('code', 'aucune_etape', 'chemin', 'etapes', 'valeurs', '{}'::jsonb);
	end if;
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'etapes') with ordinality loop
		cle := e.v ->> 'noeud';
		if cle = any (etapes) then
			defauts := defauts || jsonb_build_object('code', 'etape_en_double', 'chemin', format('etapes[%s]', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if not (cle = any (proposes)) and cle = any (archives) then
			defauts := defauts || jsonb_build_object('code', 'noeud_archive', 'chemin', format('etapes[%s].noeud', e.i), 'valeurs', jsonb_build_object('cle', cle));
		elsif not (cle = any (proposes)) and not (cle = any (vivants)) then
			defauts := defauts || jsonb_build_object('code', 'noeud_inconnu', 'chemin', format('etapes[%s].noeud', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		etapes := etapes || cle;
	end loop;
	select count(*) into initiales from jsonb_array_elements(p_proposition -> 'etapes') x where (x -> 'initiale') = 'true'::jsonb;
	if jsonb_array_length(p_proposition -> 'etapes') > 0 and initiales <> 1 then
		defauts := defauts || jsonb_build_object('code', 'etape_initiale', 'chemin', 'etapes', 'valeurs', jsonb_build_object('nombre', initiales));
	end if;
	-- `CRM-113` (docs/SPEC-ia.md §14.3) : une probabilité d'étape NON NULLE hors de 0 à 100. Rendue après `etape_initiale`.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'etapes') with ordinality loop
		if jsonb_typeof(e.v -> 'probability') = 'number' and (e.v ->> 'probability')::numeric not between 0 and 100 then
			defauts := defauts || jsonb_build_object('code', 'step_probability_invalid', 'chemin', format('etapes[%s].probability', e.i),
				'valeurs', jsonb_build_object('key', e.v ->> 'noeud'));
		end if;
	end loop;

	-- Les transitions : entre deux étapes de la proposition, distinctes, une fois chacune, nommées.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'transitions') with ordinality loop
		if not ((e.v ->> 'de') = any (etapes)) or not ((e.v ->> 'vers') = any (etapes)) then
			defauts := defauts || jsonb_build_object('code', 'transition_etape_absente', 'chemin', format('transitions[%s]', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers'));
		end if;
		if (e.v ->> 'de') = (e.v ->> 'vers') then
			defauts := defauts || jsonb_build_object('code', 'transition_boucle', 'chemin', format('transitions[%s]', e.i), 'valeurs', jsonb_build_object('cle', e.v ->> 'de'));
		end if;
		if format('%s>%s', e.v ->> 'de', e.v ->> 'vers') = any (aretes) then
			defauts := defauts || jsonb_build_object('code', 'transition_en_double', 'chemin', format('transitions[%s]', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers'));
		end if;
		-- Pour une MODIFICATION, un libellé vide vaut l'absence de libellé propre — la transition prend celui de son
		-- étape d'arrivée, comme dans l'éditeur (docs/SPEC-ia.md §13.1). Pour une création, c'est un défaut.
		if p_workflow is null and btrim(e.v ->> 'libelle') = '' then
			defauts := defauts || jsonb_build_object('code', 'transition_sans_libelle', 'chemin', format('transitions[%s].libelle', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers'));
		end if;
		aretes := aretes || format('%s>%s', e.v ->> 'de', e.v ->> 'vers');
	end loop;

	-- Les champs : une clé de la forme, unique, un libellé, un type connu, ses options.
	if p_workflow is not null then
		select coalesce(array_agg(f.key), '{}') into champs_vivants
		  from public.form_fields f
		 where f.workflow_id = p_workflow and f.archived_at is null;
	end if;
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'champs') with ordinality loop
		cle := e.v ->> 'cle';
		if cle !~ cle_forme then
			defauts := defauts || jsonb_build_object('code', 'cle_invalide', 'chemin', format('champs[%s].cle', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if cle = any (champs) then
			defauts := defauts || jsonb_build_object('code', 'champ_en_double', 'chemin', format('champs[%s]', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		-- `CRM-113` (docs/SPEC-ia.md §14.5) : un champ NOUVEAU qui doublonne une information native de l'affaire, par sa
		-- clé ou par son libellé mis à la forme des clés ; comparaison EXACTE. Un champ vivant conservé n'est jamais relevé.
		if not (cle = any (champs_vivants)) then
			select coalesce(
				(select n.native_field from app.reserved_native_fields() n where n.key = cle),
				(select n.native_field from app.reserved_native_fields() n where n.key = app.cle_de_libelle_ia(e.v ->> 'libelle')))
			  into natif;
			if natif is not null then
				defauts := defauts || jsonb_build_object('code', 'native_field', 'chemin', format('champs[%s]', e.i),
					'valeurs', jsonb_build_object('key', cle, 'native', natif));
			end if;
			-- `CRM-112` T7 (docs/SPEC-ia.md §14.11, décision 851) : un champ NOUVEAU qui doublonne un champ de l'affaire
			-- NON archivé de l'espace — par les clés, ou par les libellés mis à la forme des clés ; égalités EXACTES. Le
			-- premier dans l'ordre `position`, puis `key`, est nommé.
			select f.key, f.label into commun
			  from public.card_common_fields f
			 where f.workspace_id = p_workspace and f.archived_at is null
			   and (f.key in (cle, app.cle_de_libelle_ia(e.v ->> 'libelle'))
			        or app.cle_de_libelle_ia(f.label) in (cle, app.cle_de_libelle_ia(e.v ->> 'libelle')))
			 order by f.position, f.key
			 limit 1;
			if found then
				defauts := defauts || jsonb_build_object('code', 'common_field', 'chemin', format('champs[%s]', e.i),
					'valeurs', jsonb_build_object('key', cle, 'common_key', commun.key, 'common_label', commun.label));
			end if;
		end if;
		if btrim(e.v ->> 'libelle') = '' then
			defauts := defauts || jsonb_build_object('code', 'libelle_absent', 'chemin', format('champs[%s].libelle', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		if (e.v ->> 'type') not in ('text', 'textarea', 'number', 'money', 'date', 'datetime', 'select', 'multiselect',
		                            'checkbox', 'url', 'email', 'phone', 'user', 'contact', 'file') then
			defauts := defauts || jsonb_build_object('code', 'type_inconnu', 'chemin', format('champs[%s].type', e.i), 'valeurs', jsonb_build_object('cle', cle, 'type', e.v ->> 'type'));
		end if;
		if (e.v ->> 'type') in ('select', 'multiselect') then
			if jsonb_typeof(e.v -> 'choix') is distinct from 'array' or jsonb_array_length(e.v -> 'choix') = 0 then
				defauts := defauts || jsonb_build_object('code', 'choix_requis', 'chemin', format('champs[%s].choix', e.i), 'valeurs', jsonb_build_object('cle', cle));
			else
				vus := '{}';
				for c in select value as libelle from jsonb_array_elements_text(e.v -> 'choix') loop
					if app.cle_de_libelle_ia(c.libelle) = '' or app.cle_de_libelle_ia(c.libelle) = any (vus) then
						defauts := defauts || jsonb_build_object('code', 'choix_invalide', 'chemin', format('champs[%s].choix', e.i), 'valeurs', jsonb_build_object('cle', cle, 'choix', c.libelle));
					end if;
					vus := vus || app.cle_de_libelle_ia(c.libelle);
				end loop;
			end if;
		end if;
		if (e.v ->> 'type') = 'money' and coalesce(e.v ->> 'devise', '') !~ '^[A-Z]{3}$' then
			defauts := defauts || jsonb_build_object('code', 'devise_requise', 'chemin', format('champs[%s].devise', e.i), 'valeurs', jsonb_build_object('cle', cle));
		end if;
		champs := champs || cle;
	end loop;

	-- Les règles de visibilité.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'regles') with ordinality loop
		if not ((e.v ->> 'champ') = any (champs)) then
			defauts := defauts || jsonb_build_object('code', 'regle_champ_absent', 'chemin', format('regles[%s].champ', e.i), 'valeurs', jsonb_build_object('cle', e.v ->> 'champ'));
		end if;
		if not ((e.v ->> 'etape') = any (etapes)) then
			defauts := defauts || jsonb_build_object('code', 'regle_etape_absente', 'chemin', format('regles[%s].etape', e.i), 'valeurs', jsonb_build_object('cle', e.v ->> 'etape'));
		end if;
		if format('%s@%s', e.v ->> 'champ', e.v ->> 'etape') = any (couples) then
			defauts := defauts || jsonb_build_object('code', 'regle_en_double', 'chemin', format('regles[%s]', e.i), 'valeurs', jsonb_build_object('champ', e.v ->> 'champ', 'etape', e.v ->> 'etape'));
		end if;
		if (e.v ->> 'visibilite') not in ('hidden', 'visible', 'required') then
			defauts := defauts || jsonb_build_object('code', 'visibilite_invalide', 'chemin', format('regles[%s].visibilite', e.i), 'valeurs', jsonb_build_object('visibilite', e.v ->> 'visibilite'));
		end if;
		couples := couples || format('%s@%s', e.v ->> 'champ', e.v ->> 'etape');
	end loop;

	-- Les exigences de transition.
	for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'exigences') with ordinality loop
		if not (format('%s>%s', e.v ->> 'de', e.v ->> 'vers') = any (aretes)) then
			defauts := defauts || jsonb_build_object('code', 'exigence_transition_absente', 'chemin', format('exigences[%s]', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers'));
		end if;
		if not ((e.v ->> 'champ') = any (champs)) then
			defauts := defauts || jsonb_build_object('code', 'exigence_champ_absent', 'chemin', format('exigences[%s].champ', e.i), 'valeurs', jsonb_build_object('cle', e.v ->> 'champ'));
		end if;
		if format('%s>%s@%s', e.v ->> 'de', e.v ->> 'vers', e.v ->> 'champ') = any (liaisons) then
			defauts := defauts || jsonb_build_object('code', 'exigence_en_double', 'chemin', format('exigences[%s]', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers', 'champ', e.v ->> 'champ'));
		end if;
		liaisons := liaisons || format('%s>%s@%s', e.v ->> 'de', e.v ->> 'vers', e.v ->> 'champ');
	end loop;

	-- `CRM-112` T2.d.2 (décision 825) : les exigences de champ COMMUN. Le champ est un champ commun NON archivé de
	-- l'espace, jamais un champ de la proposition ; la transition est l'une de la proposition.
	liaisons := '{}';
	for e in select value as v, ordinality - 1 as i
	           from jsonb_array_elements(coalesce(p_proposition -> 'exigences_communes', '[]'::jsonb)) with ordinality loop
		if not (format('%s>%s', e.v ->> 'de', e.v ->> 'vers') = any (aretes)) then
			defauts := defauts || jsonb_build_object('code', 'exigence_commune_transition_absente', 'chemin', format('exigences_communes[%s]', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers'));
		end if;
		if not exists (select 1 from public.card_common_fields f
		                where f.workspace_id = p_workspace and f.key = e.v ->> 'champ' and f.archived_at is null) then
			defauts := defauts || jsonb_build_object('code', 'exigence_champ_commun_absent', 'chemin', format('exigences_communes[%s].champ', e.i), 'valeurs', jsonb_build_object('cle', e.v ->> 'champ'));
		end if;
		if format('%s>%s@%s', e.v ->> 'de', e.v ->> 'vers', e.v ->> 'champ') = any (liaisons) then
			defauts := defauts || jsonb_build_object('code', 'exigence_commune_en_double', 'chemin', format('exigences_communes[%s]', e.i), 'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers', 'champ', e.v ->> 'champ'));
		end if;
		liaisons := liaisons || format('%s>%s@%s', e.v ->> 'de', e.v ->> 'vers', e.v ->> 'champ');
	end loop;

	-- Les cinq codes d'une MODIFICATION (docs/SPEC-ia.md §13.3), dans l'ordre de la spécification.
	if p_workflow is not null then
		for e in select value as v, ordinality - 1 as i from jsonb_array_elements(p_proposition -> 'champs') with ordinality loop
			select f.type into cle
			  from public.form_fields f
			 where f.workflow_id = p_workflow and f.archived_at is null and f.key = e.v ->> 'cle';
			if found and cle <> (e.v ->> 'type') then
				defauts := defauts || jsonb_build_object('code', 'type_non_modifiable', 'chemin', format('champs[%s].type', e.i),
					'valeurs', jsonb_build_object('cle', e.v ->> 'cle', 'type', e.v ->> 'type'));
			end if;
		end loop;

		select coalesce(array_agg(n.key), '{}') into vivantes
		  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
		 where s.workflow_id = p_workflow;
		select coalesce(array_agg(v), '{}') into retirees from unnest(vivantes) v where not (v = any (etapes));
		select coalesce(array_agg(x ->> 'de'), '{}') into origines
		  from jsonb_array_elements(coalesce(p_proposition -> 'remappages', '[]'::jsonb)) x;

		-- Une étape retirée qui porte des affaires sans remappage : AUCUNE destination n'est devinée. Les affaires
		-- archivées et en corbeille comptent (règle du §7 ter.12.5 du moteur).
		for r in
			select n.key as cle, s.position,
			       (select count(*) from public.card_placements carte where carte.current_step_id = s.id) as nombre
			  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
			 where s.workflow_id = p_workflow and n.key = any (retirees)
			 order by s.position, s.id
		loop
			if r.nombre > 0 and not (r.cle = any (origines)) then
				defauts := defauts || jsonb_build_object('code', 'remappage_requis', 'chemin', 'remappages',
					'valeurs', jsonb_build_object('cle', r.cle, 'affaires', r.nombre));
			end if;
		end loop;
	end if;

	for e in select value as v, ordinality - 1 as i
	           from jsonb_array_elements(coalesce(p_proposition -> 'remappages', '[]'::jsonb)) with ordinality loop
		if not ((e.v ->> 'de') = any (retirees)) then
			defauts := defauts || jsonb_build_object('code', 'remappage_origine_inconnue', 'chemin', format('remappages[%s].de', e.i),
				'valeurs', jsonb_build_object('cle', e.v ->> 'de'));
		end if;
		if not ((e.v ->> 'vers') = any (etapes)) then
			defauts := defauts || jsonb_build_object('code', 'remappage_cible_absente', 'chemin', format('remappages[%s].vers', e.i),
				'valeurs', jsonb_build_object('de', e.v ->> 'de', 'vers', e.v ->> 'vers'));
		end if;
		if (e.v ->> 'de') = any (cibles) then
			defauts := defauts || jsonb_build_object('code', 'remappage_en_double', 'chemin', format('remappages[%s]', e.i),
				'valeurs', jsonb_build_object('cle', e.v ->> 'de'));
		end if;
		cibles := cibles || (e.v ->> 'de');
	end loop;

	return defauts;
end;
$function$;
revoke all on function app.defauts_proposition_ia(uuid,jsonb,uuid) from public, anon, authenticated, service_role;
grant execute on function app.defauts_proposition_ia(uuid,jsonb,uuid) to authenticated, service_role;

drop function if exists app.ai_proposal_is_well_formed(jsonb);
CREATE FUNCTION app.proposition_ia_bien_formee(p jsonb)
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
	   or p -> 'version' is distinct from '1'::jsonb
	   or jsonb_typeof(p -> 'workflow') is distinct from 'object'
	   or jsonb_typeof(p -> 'workflow' -> 'nom') is distinct from texte then
		return false;
	end if;
	foreach liste in array array['noeuds', 'etapes', 'transitions', 'champs', 'regles', 'exigences'] loop
		if jsonb_typeof(p -> liste) is distinct from 'array' then
			return false;
		end if;
	end loop;
	-- `exigences_communes` est FACULTATIVE (`CRM-112` T2.d.2, décision 825) : absente, ou un tableau.
	if p ? 'exigences_communes' and jsonb_typeof(p -> 'exigences_communes') is distinct from 'array' then
		return false;
	end if;
	-- `remappages` est FACULTATIVE (docs/SPEC-ia.md §13.1, `CRM-097` T3) : absente, ou un tableau.
	if p ? 'remappages' and jsonb_typeof(p -> 'remappages') is distinct from 'array' then
		return false;
	end if;
	if jsonb_array_length(p -> 'noeuds') + jsonb_array_length(p -> 'etapes') + jsonb_array_length(p -> 'transitions')
	   + jsonb_array_length(p -> 'champs') + jsonb_array_length(p -> 'regles') + jsonb_array_length(p -> 'exigences')
	   + coalesce(jsonb_array_length(p -> 'exigences_communes'), 0) > 200 then
		return false;
	end if;

	return coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'cle') is not distinct from texte
		and jsonb_typeof(e -> 'libelle') is not distinct from texte
		and jsonb_typeof(e -> 'nature') is not distinct from texte
		and coalesce(jsonb_typeof(e -> 'probabilite'), 'null') in ('number', 'null'))
		from jsonb_array_elements(p -> 'noeuds') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'noeud') is not distinct from texte
		and jsonb_typeof(e -> 'initiale') is not distinct from 'boolean'
		-- `CRM-113` (docs/SPEC-ia.md §14.3) : le nom affiché et la probabilité effective de l'étape, FACULTATIFS.
		and coalesce(jsonb_typeof(e -> 'label'), 'null') in ('string', 'null')
		and coalesce(jsonb_typeof(e -> 'probability'), 'null') in ('number', 'null'))
		from jsonb_array_elements(p -> 'etapes') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'de') is not distinct from texte
		and jsonb_typeof(e -> 'vers') is not distinct from texte
		and jsonb_typeof(e -> 'libelle') is not distinct from texte
		and jsonb_typeof(e -> 'commentaire_requis') is not distinct from 'boolean')
		from jsonb_array_elements(p -> 'transitions') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'cle') is not distinct from texte
		and jsonb_typeof(e -> 'libelle') is not distinct from texte
		and jsonb_typeof(e -> 'type') is not distinct from texte
		and coalesce(jsonb_typeof(e -> 'choix'), 'null') in ('array', 'null')
		and (jsonb_typeof(e -> 'choix') is distinct from 'array'
		     or not jsonb_path_exists(e -> 'choix', '$[*] ? (@.type() != "string")'))
		and coalesce(jsonb_typeof(e -> 'devise'), 'null') in ('string', 'null')
		and coalesce(jsonb_typeof(e -> 'aide'), 'null') in ('string', 'null'))
		from jsonb_array_elements(p -> 'champs') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'champ') is not distinct from texte
		and jsonb_typeof(e -> 'etape') is not distinct from texte
		and jsonb_typeof(e -> 'visibilite') is not distinct from texte)
		from jsonb_array_elements(p -> 'regles') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'de') is not distinct from texte
		and jsonb_typeof(e -> 'vers') is not distinct from texte
		and jsonb_typeof(e -> 'champ') is not distinct from texte)
		from jsonb_array_elements(p -> 'exigences') e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'de') is not distinct from texte
		and jsonb_typeof(e -> 'vers') is not distinct from texte
		and jsonb_typeof(e -> 'champ') is not distinct from texte)
		from jsonb_array_elements(coalesce(p -> 'exigences_communes', '[]'::jsonb)) e), true)
	and coalesce((select bool_and(
		jsonb_typeof(e) = 'object'
		and jsonb_typeof(e -> 'de') is not distinct from texte
		and jsonb_typeof(e -> 'vers') is not distinct from texte)
		from jsonb_array_elements(coalesce(p -> 'remappages', '[]'::jsonb)) e), true);
end;
$function$;
revoke all on function app.proposition_ia_bien_formee(jsonb) from public, anon, authenticated, service_role;
grant execute on function app.proposition_ia_bien_formee(jsonb) to authenticated, service_role;

drop function if exists app.ai_target_document(uuid,jsonb);
CREATE FUNCTION app.document_cible_ia(p_workflow uuid, p_proposition jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	vivant      jsonb := app.workflow_composition_document(p_workflow);
	espace      uuid;
	etapes      jsonb := '{}'::jsonb;
	aretes      jsonb := '{}'::jsonb;
	champs      jsonb := '{}'::jsonb;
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

	for e in select value as v, ordinality as rang from jsonb_array_elements(p_proposition -> 'etapes') with ordinality loop
		select x into existant from jsonb_array_elements(vivant -> 'steps') x where x ->> 'node_key' = e.v ->> 'noeud';
		if existant is not null then
			-- `CRM-113` (docs/SPEC-ia.md §14.3) : la surcharge vivante n'est gardée que si la cible n'en dit rien.
			surcharges := app.ai_step_overrides((existant ->> 'node_id')::uuid, e.v,
				existant ->> 'label_override', (existant ->> 'probability_override')::numeric, true);
			l_etapes := l_etapes || jsonb_build_array(jsonb_build_object(
				'id', existant -> 'id', 'node_id', existant -> 'node_id', 'position', e.rang,
				'label_override', surcharges -> 'label_override', 'probability_override', surcharges -> 'probability_override',
				'stale_after_days', existant -> 'stale_after_days', 'is_initial', e.v -> 'initiale')
				-- `CRM-133` (décision 882) : l'assistant ne propose aucune description ; l'étape existante garde la sienne.
				|| jsonb_strip_nulls(jsonb_build_object('description_override', existant -> 'description_override')));
			etapes := etapes || jsonb_build_object(e.v ->> 'noeud', existant -> 'id');
		else
			identifiant := gen_random_uuid();
			le_noeud := (select n.id from public.workflow_nodes_catalog n
			              where n.workspace_id = espace and n.key = e.v ->> 'noeud' and n.archived_at is null);
			surcharges := app.ai_step_overrides(le_noeud, e.v, null, null, false);
			l_etapes := l_etapes || jsonb_build_array(jsonb_build_object(
				'id', identifiant, 'node_id', le_noeud, 'position', e.rang,
				'label_override', surcharges -> 'label_override', 'probability_override', surcharges -> 'probability_override',
				'stale_after_days', null, 'is_initial', e.v -> 'initiale'));
			etapes := etapes || jsonb_build_object(e.v ->> 'noeud', identifiant);
		end if;
		existant := null;
	end loop;

	for e in select value as v from jsonb_array_elements(p_proposition -> 'transitions') loop
		select x into existant from jsonb_array_elements(vivant -> 'transitions') x
		 where x ->> 'from_step_id' = etapes ->> (e.v ->> 'de') and x ->> 'to_step_id' = etapes ->> (e.v ->> 'vers');
		identifiant := coalesce((existant ->> 'id')::uuid, gen_random_uuid());
		l_aretes := l_aretes || jsonb_build_array(jsonb_build_object(
			'id', identifiant, 'from_step_id', etapes -> (e.v ->> 'de'), 'to_step_id', etapes -> (e.v ->> 'vers'),
			'label', nullif(btrim(e.v ->> 'libelle'), ''), 'require_comment', e.v -> 'commentaire_requis'));
		aretes := aretes || jsonb_build_object(format('%s>%s', e.v ->> 'de', e.v ->> 'vers'), identifiant);
		existant := null;
	end loop;

	for e in select value as v, ordinality as rang from jsonb_array_elements(p_proposition -> 'champs') with ordinality loop
		select x into existant from jsonb_array_elements(vivant -> 'fields') x
		 where x ->> 'key' = e.v ->> 'cle' and x -> 'archived_at' = 'null'::jsonb;
		identifiant := coalesce((existant ->> 'id')::uuid, gen_random_uuid());
		options := coalesce(existant -> 'options', '{}'::jsonb) - 'choices' - 'currency';
		if e.v ->> 'type' in ('select', 'multiselect') then
			-- Un choix dont le libellé est inchangé garde sa clé : les réponses déjà données la portent.
			options := options || jsonb_build_object('choices', (
				select coalesce(jsonb_agg(jsonb_build_object(
					'key', coalesce(
						(select a ->> 'key' from jsonb_array_elements(coalesce(existant -> 'options' -> 'choices', '[]'::jsonb)) a
						  where btrim(a ->> 'label') = btrim(c.libelle) limit 1),
						app.cle_de_libelle_ia(c.libelle)),
					'label', btrim(c.libelle)) order by c.rang), '[]'::jsonb)
				  from jsonb_array_elements_text(e.v -> 'choix') with ordinality as c(libelle, rang)));
		elsif e.v ->> 'type' = 'money' then
			options := options || jsonb_build_object('currency', e.v ->> 'devise');
		end if;
		l_champs := l_champs || jsonb_build_array(jsonb_build_object(
			'id', identifiant, 'key', e.v ->> 'cle', 'label', btrim(e.v ->> 'libelle'), 'type', e.v ->> 'type',
			'options', options, 'help_text', nullif(btrim(e.v ->> 'aide'), ''), 'position', e.rang, 'archived_at', null));
		champs := champs || jsonb_build_object(e.v ->> 'cle', identifiant);
		existant := null;
	end loop;
	-- Les champs déjà archivés restent tels quels.
	l_champs := l_champs || coalesce((select jsonb_agg(x) from jsonb_array_elements(vivant -> 'fields') x
	                                   where x -> 'archived_at' <> 'null'::jsonb), '[]'::jsonb);

	l_regles := coalesce((select jsonb_agg(jsonb_build_object(
			'field_id', champs -> (r ->> 'champ'), 'step_id', etapes -> (r ->> 'etape'), 'visibility', r ->> 'visibilite'))
		  from jsonb_array_elements(p_proposition -> 'regles') r), '[]'::jsonb)
		|| coalesce((select jsonb_agg(x) from jsonb_array_elements(vivant -> 'rules') x
		              where x ->> 'field_id' in (select f ->> 'id' from jsonb_array_elements(vivant -> 'fields') f
		                                          where f -> 'archived_at' <> 'null'::jsonb)
		                and x ->> 'step_id' in (select v #>> '{}' from jsonb_each(etapes) as t(k, v))), '[]'::jsonb);

	l_exigences := coalesce((select jsonb_agg(jsonb_build_object(
			'transition_id', aretes -> format('%s>%s', x ->> 'de', x ->> 'vers'), 'field_id', champs -> (x ->> 'champ')))
		  from jsonb_array_elements(p_proposition -> 'exigences') x), '[]'::jsonb)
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
	       -- `CRM-112` T2.d.2 (décision 825) : une proposition qui PORTE `exigences_communes` décide, même vide ; ses clés
	       -- sont résolues dans l'espace. Une proposition qui ne la porte pas (révision antérieure) garde les exigences
	       -- vivantes des transitions gardées, comme la `0159`.
	       when p_proposition ? 'exigences_communes' then
	           coalesce((select jsonb_build_object('required_common_fields', jsonb_agg(jsonb_build_object(
	                        'transition_id', aretes -> format('%s>%s', x ->> 'de', x ->> 'vers'),
	                        'common_field_id', f.id,
	                        'key', f.key)))
	                       from jsonb_array_elements(p_proposition -> 'exigences_communes') x
	                       join public.card_common_fields f
	                         on f.workspace_id = espace and f.key = x ->> 'champ' and f.archived_at is null
	                     having count(*) > 0), '{}'::jsonb)
	       else
	           coalesce((select jsonb_build_object('required_common_fields', jsonb_agg(y))
	                       from jsonb_array_elements(vivant -> 'required_common_fields') y
	                      where y ->> 'transition_id' in (select v #>> '{}' from jsonb_each(aretes) as t(k, v))
	                     having count(*) > 0), '{}'::jsonb)
	       end;
end;
$function$;
revoke all on function app.document_cible_ia(uuid,jsonb) from public, anon, authenticated, service_role;

drop function if exists app.ai_key_from_label(text);
CREATE FUNCTION app.cle_de_libelle_ia(libelle text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select btrim(regexp_replace(lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(libelle, ''))),
	                            '[^a-z0-9]+', '-', 'g'), '-')
$function$;
revoke all on function app.cle_de_libelle_ia(text) from public, anon, authenticated, service_role;
grant execute on function app.cle_de_libelle_ia(text) to authenticated, service_role;

drop function if exists app.ai_suggestions_before_insert();
CREATE FUNCTION app.suggestions_ia_avant_creation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
	new.statut := 'en_revue';
	new.decided_by := null;
	new.decided_at := null;
	new.version_retour_id := null;
	new.workflow_cree_id := null;
	new.derniere_erreur := null;
	new.empreinte_initiale := case
		when new.workflow_id is null then null
		else app.workflow_composition_fingerprint(new.workflow_id)
	end;
	return new;
end;
$function$;
revoke all on function app.suggestions_ia_avant_creation() from public, anon, authenticated, service_role;

drop function if exists app.ai_suggestions_before_update();
CREATE FUNCTION app.suggestions_ia_avant_maj()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	liens constant text[] := array['workflow_cree_id', 'version_retour_id', 'created_by', 'decided_by'];
begin
	if old.statut <> 'en_revue' then
		if (to_jsonb(new) - liens) = (to_jsonb(old) - liens)
		   and (new.workflow_cree_id is null or new.workflow_cree_id = old.workflow_cree_id)
		   and (new.version_retour_id is null or new.version_retour_id = old.version_retour_id)
		   and (new.created_by is null or new.created_by = old.created_by)
		   and (new.decided_by is null or new.decided_by = old.decided_by) then
			return new;
		end if;
		raise exception 'suggestion figee' using errcode = 'P0001';
	end if;
	if new.statut = 'acceptee' and current_user = 'authenticated' then
		raise exception 'acceptation reservee au geste d''acceptation' using errcode = '42501';
	end if;
	if new.statut <> 'en_revue' then
		new.decided_at := now();
		new.decided_by := coalesce(new.decided_by, auth.uid());
		new.generation_depuis := null;
	end if;
	return new;
end;
$function$;
revoke all on function app.suggestions_ia_avant_maj() from public, anon, authenticated, service_role;

drop function if exists app.ai_suggestion_revisions_before_insert();
CREATE FUNCTION app.suggestions_ia_revisions_avant_creation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	la_suggestion public.suggestions_ia%rowtype;
begin
	select * into la_suggestion from public.suggestions_ia where id = new.suggestion_id for update;
	-- `PT404` et non `P0002` (que `0083` levait) : PostgREST rend HTTP 500 pour `P0002`, mesuré le 2026-10-02 ; un
	-- `PT<statut>` porte le statut voulu (convention de `0042`).
	if not found then
		raise exception 'suggestion introuvable' using errcode = 'PT404';
	end if;
	if la_suggestion.statut <> 'en_revue' then
		raise exception 'suggestion figee' using errcode = 'P0001';
	end if;
	if current_user = 'authenticated' and new.origine <> 'correction' then
		raise exception 'seule une correction s''ecrit par le client' using errcode = '42501';
	end if;
	-- Une correction écrite pendant une génération serait aussitôt recouverte par la révision du modèle,
	-- calculée sur la version précédente (docs/SPEC-ia.md §12.2). Le verrou périmé ne compte plus (§11.4).
	if new.origine = 'correction'
	   and la_suggestion.generation_depuis is not null
	   and la_suggestion.generation_depuis > now() - interval '180 seconds' then
		raise exception 'generation en cours' using errcode = 'P0001';
	end if;
	new.workspace_id := la_suggestion.workspace_id;
	-- LA BASE JUGE, QUOI QUE L'APPELANT ENVOIE (décision 618) ; une forme invalide lève 22023.
	new.defauts := app.defauts_proposition_ia(la_suggestion.workspace_id, new.proposition, la_suggestion.workflow_id);
	new.numero := coalesce(
		(select max(r.numero) from public.suggestions_ia_revisions r where r.suggestion_id = new.suggestion_id), 0) + 1;
	return new;
end;
$function$;
revoke all on function app.suggestions_ia_revisions_avant_creation() from public, anon, authenticated, service_role;

drop function if exists app.ai_suggestion_revisions_refuse_update();
CREATE FUNCTION app.suggestions_ia_revisions_refuser_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
	if (to_jsonb(new) - 'created_by') = (to_jsonb(old) - 'created_by') and new.created_by is null then
		return new;
	end if;
	raise exception 'revision immuable' using errcode = 'P0001';
end;
$function$;
revoke all on function app.suggestions_ia_revisions_refuser_mutation() from public, anon, authenticated, service_role;

drop function if exists app.labels_wake();
CREATE FUNCTION app.pastilles_reveiller()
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
	select s.decrypted_secret into v_secret from vault.decrypted_secrets s where s.name = 'p2enjoy-pastilles-dispatch';
	select s.decrypted_secret into v_scenario from vault.decrypted_secrets s where s.name = 'p2enjoy-pastilles-simulateur';
	v_entetes := pg_catalog.jsonb_build_object('content-type', 'application/json', 'x-pastilles-dispatch', v_secret);
	if v_scenario is not null and v_scenario <> '' then
		v_entetes := v_entetes || pg_catalog.jsonb_build_object('x-ia-simulateur', v_scenario);
	end if;
	return net.http_post(
		url := 'http://functions:9000/ia/pastilles/evaluer',
		body := '{}'::jsonb,
		headers := v_entetes,
		timeout_milliseconds := 150000);
end;
$function$;
revoke all on function app.pastilles_reveiller() from public, anon, authenticated, service_role;
comment on function app.pastilles_reveiller() is 'CRM-141, CRM-163 — docs/SPEC-mail-subsystem.md §31.5, docs/SPEC-ia.md §16.3. Réveille la passe des pastilles si une évaluation est due et si le bail de la passe est libre.';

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
		if p_error not in ('delai_depasse', 'serveur_injoignable', 'cle_refusee', 'reponse_invalide') then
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
		 where s.name = 'p2enjoy-pastilles-dispatch' and s.decrypted_secret = p_secret)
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
	update public.suggestions_ia_revisions set workspace_id = p_target_workspace_id
	 where suggestion_id in (select s.id from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids));
	update public.suggestions_ia set workspace_id = p_target_workspace_id where workflow_id = any (v.workflow_ids);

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
		union all select s.created_by, 'suggestions_ia' from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids)
		union all select s.decided_by, 'suggestions_ia' from public.suggestions_ia s where s.workflow_id = any (v.workflow_ids)
		union all select r.created_by, 'suggestions_ia_revisions' from public.suggestions_ia_revisions r
		            join public.suggestions_ia s on s.id = r.suggestion_id where s.workflow_id = any (v.workflow_ids)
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

CREATE TRIGGER suggestions_ia_avant_creation BEFORE INSERT ON public.suggestions_ia FOR EACH ROW EXECUTE FUNCTION app.suggestions_ia_avant_creation();
CREATE TRIGGER suggestions_ia_avant_maj BEFORE UPDATE ON public.suggestions_ia FOR EACH ROW EXECUTE FUNCTION app.suggestions_ia_avant_maj();
CREATE TRIGGER suggestions_ia_revisions_avant_creation BEFORE INSERT ON public.suggestions_ia_revisions FOR EACH ROW EXECUTE FUNCTION app.suggestions_ia_revisions_avant_creation();
CREATE TRIGGER suggestions_ia_revisions_immuables BEFORE UPDATE ON public.suggestions_ia_revisions FOR EACH ROW EXECUTE FUNCTION app.suggestions_ia_revisions_refuser_mutation();

do $$
declare j record; nouveau bigint;
begin
	select jobid, schedule, active into j from cron.job where jobname = 'p2enjoy-label-evaluation';
	if found then
		perform cron.unschedule('p2enjoy-label-evaluation');
		select cron.schedule('p2enjoy-pastilles-evaluation', j.schedule, 'select app.pastilles_reveiller();') into nouveau;
		if not j.active then perform cron.alter_job(nouveau, active := false); end if;
	end if;
end;
$$;
select vault.update_secret(s.id, null, 'p2enjoy-pastilles-dispatch') from vault.secrets s where s.name = 'p2enjoy-labels-dispatch';
select vault.update_secret(s.id, case when s.decrypted_secret = 'labels' then 'pastilles' else null end, 'p2enjoy-pastilles-simulateur')
  from vault.decrypted_secrets s where s.name = 'p2enjoy-labels-simulator';
commit;

