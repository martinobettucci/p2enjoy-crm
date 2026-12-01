-- @spec INC-286 (docs/INCONSISTENCY_REPORT.md ; « Lot L » du backlog, décisions 658, 1050, 1056, 1076 et 1107) : les fonctions publiques restantes en anglais, DE BOUT EN BOUT —
--       trente-huit noms (quarante et une signatures : quatre surcharges de `ecriture_permise`), les colonnes calculées exposées par PostgREST, leurs PARAMÈTRES et les COLONNES
--       qu'elles rendent, les cinq valeurs de `kind` de `global_search` — et une fonction au nom DÉJÀ anglais dont le paramètre est resté français (`search_hidden_mail_counts`)
-- @spec docs/SPEC-fonctions-publiques-anglais.md (§3 les correspondances, §4 la migration) ; docs/SCHEMA.md, « Migration `0216` » ; docs/DAT.md §12 bis (règles 2, 3 et 10) ; docs/PROD_MIGRATIONS.md
--
-- CE QUE CETTE MIGRATION FAIT, DANS UNE SEULE TRANSACTION (REJOUABLE : la garde d'ensemble R3, voir §1, la rend sans effet sur une base où elle est acquise) :
--   1. crée sous leur NOM NOUVEAU les quarante-deux signatures (corps, paramètres et colonnes rendues convertis ; l'appelé d'abord : un corps SQL valide ses appels à la création),
--      repose leurs DROITS tels que relevés au catalogue (rien n'est élargi, rien n'est retiré) et leur commentaire ;
--   2. reprend au corps, par `create or replace`, les huit fonctions qui les appellent (leur nom, leurs droits et leur commentaire ne changent pas) ;
--   3. supprime les anciennes, l'appelante d'abord ;
--   4. VÉRIFIE qu'aucun ancien nom ne subsiste (noms de fonctions, corps) : elle fait ÉCHOUER la migration au lieu de laisser un domaine à demi converti.
-- Aucune donnée stockée ne porte ces noms : AUCUNE ligne n'est touchée (un renommage de contrat, comme le lot 3). Les codes d'erreur levés par ces fonctions ne changent pas : lot 7.
--
-- RETOUR ARRIÈRE : `supabase/rollback/0216_fonctions_publiques_anglais.inverse.sql` (hors du runner), avec les images `mail-sync` et `mcp`, la webapp et les fonctions edge de la révision d'avant.

-- =============================================================================================
-- 1. La garde d'ensemble de rejeu
-- =============================================================================================

-- GARDE D'ENSEMBLE (docs/SPEC-test-harness.md §3.24, R3 ; décisions 1056 et 1066, comme 0208, 0211 et 0213) : le corps de ce fichier ne se joue que si son effet n'est pas encore
-- acquis (`public.creer_affaire(uuid, text, uuid)` existe encore). Sur une base où il est acquis — le rejeu doublé de `verify-migrations.sh`, une adoption —, il ne change RIEN.
-- Le runner joue chaque fichier par `psql --single-transaction --file` : les commandes `\if` y sont de règle.
select pg_catalog.to_regprocedure('public.creer_affaire(uuid, text, uuid)') is not null as a_appliquer \gset
\if :a_appliquer

-- =============================================================================================
-- 2. Les fonctions
-- =============================================================================================

-- 2.1 les quarante-deux signatures sous leur nom nouveau (l'appelé d'abord : un corps SQL valide ses appels à la création)
CREATE FUNCTION public.effective_member_access(p_ws uuid, p_user uuid)
 RETURNS TABLE(kind text, id uuid, track_id uuid, name text, is_archived boolean, granted_access text, effective_access text, is_readable_by_a_channel boolean)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	if not app.is_workspace_admin(p_ws) then
		raise exception 'reserve_aux_administrateurs' using errcode = '42501';
	end if;

	return query
	select 'track'::text,
	       t.id,
	       t.id,
	       t.name,
	       t.archived_at is not null,
	       tm.access,
	       app.resolve_access(app.workspace_role_pour(p_ws, p_user), tm.access, null),
	       exists (
	           select 1
	             from public.channels c2
	            where c2.track_id = t.id
	              and c2.deleted_at is null
	              and app.resolve_channel_access_pour(p_ws, t.id, c2.id, p_user) <> 'none'
	       )
	  from public.tracks t
	  left join public.track_members tm on tm.track_id = t.id and tm.user_id = p_user
	 where t.workspace_id = p_ws
	   and t.deleted_at is null
	union all
	select 'channel'::text,
	       c.id,
	       c.track_id,
	       c.name,
	       c.archived_at is not null,
	       cm.access,
	       app.resolve_channel_access_pour(p_ws, c.track_id, c.id, p_user),
	       null::boolean
	  from public.channels c
	  left join public.channel_members cm on cm.channel_id = c.id and cm.user_id = p_user
	 where c.workspace_id = p_ws
	   and c.deleted_at is null;
end;
$function$;
revoke all on function public.effective_member_access(uuid,uuid) from public, anon, authenticated, service_role;
grant execute on function public.effective_member_access(uuid,uuid) to authenticated, service_role;
comment on function public.effective_member_access(uuid,uuid) is 'CRM-070 — docs/SPEC-membres.md §3.3, §5 point 1. Pour chaque track et channel vivants de l''espace : le droit posé pour la personne et l''accès effectif (none, read, write) par les fonctions de la RLS ; pour un track, sa lisibilité par l''un de ses channels. Réservée à l''administrateur de l''espace (42501 sinon).';
CREATE FUNCTION public.is_administrable(w workspaces)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
	select app.is_workspace_admin(w.id);
$function$;
revoke all on function public.is_administrable(workspaces) from public, anon, authenticated, service_role;
grant execute on function public.is_administrable(workspaces) to anon, authenticated, service_role;
comment on function public.is_administrable(workspaces) is 'CRM-093 — docs/SPEC-droits-interface.md §2.2. Colonne CALCULÉE : l''appelant administre-t-il cet espace — la règle des politiques d''écriture de la structure (app.is_workspace_admin). Condition SUFFISANTE de refus, jamais nécessaire. SECURITY INVOKER obligatoire.';
CREATE FUNCTION public.stale_cards()
 RETURNS TABLE(card_id uuid, workspace_id uuid, channel_id uuid, title text, owner_id uuid, step_id uuid, entered_step_at timestamp with time zone, threshold_days integer, days_in_step integer, days_overdue integer)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select c.id,
	       c.workspace_id,
	       pl.channel_id,
	       c.title,
	       pl.owner_id,
	       ws.id,
	       pl.entered_step_at,
	       -- LE SEUIL EFFECTIF (§2.2) : celui de l'étape s'il est posé, sinon celui du nœud. Un
	       -- seuil absent n'est JAMAIS remplacé par un défaut — une étape sans seuil est une étape
	       -- dont personne n'a dit au bout de combien de temps elle est en retard. C'est la
	       -- résolution exacte de `resoudreEtape` dans `board.ts`.
	       coalesce(ws.stale_after_days, n.default_stale_after_days),
	       -- JOURS RÉVOLUS (§2.5), comme `Math.floor` sur des millisecondes dans `board.ts`.
	       floor(extract(epoch from (now() - pl.entered_step_at)) / 86400.0)::integer,
	       floor(extract(epoch from (now() - pl.entered_step_at)) / 86400.0)::integer
	         - coalesce(ws.stale_after_days, n.default_stale_after_days)
	  from public.cards c
	  join public.card_placements pl on pl.card_id = c.id
	  join public.workflow_steps ws on ws.id = pl.current_step_id
	  join public.workflow_nodes_catalog n on n.id = ws.node_id
	 -- LES TROIS EXCLUSIONS DU §2.4, et aucune quatrième.
	 --
	 -- Les nœuds terminaux (`kind` valant `won` ou `lost`) NE SONT PAS NOMMÉS ICI, et c'est une
	 -- décision écrite (§2.3) : ils ne portent aucun seuil au catalogue, donc la condition sur
	 -- `coalesce(...) is not null` les écarte déjà. Ajouter `kind not in ('won','lost')` créerait
	 -- une SECONDE définition de « terminal » à maintenir. La conséquence est assumée et figée par
	 -- une assertion : un administrateur qui poserait un seuil sur un nœud terminal rendrait ses
	 -- cards relançables — le §2.5 de `docs/SPEC-workflow-engine.md` lui en laisse le droit, et le
	 -- produit l'honore au lieu de le contredire en silence.
	 where pl.archived_at is null
	   and c.deleted_at is null
	   -- EN SOMMEIL : le prédicat d'`estEnSommeil` (`CRM-081` §16.2), au caractère près — non nul
	   -- ET STRICTEMENT postérieur. Une échéance ÉCHUE ne protège plus : la card est réveillée de
	   -- fait. Relancer une card encore endormie annulerait le seul geste que l'utilisateur a posé
	   -- contre les relances.
	   and (pl.snoozed_until is null or pl.snoozed_until <= now())
	   and coalesce(ws.stale_after_days, n.default_stale_after_days) is not null
	   and floor(extract(epoch from (now() - pl.entered_step_at)) / 86400.0)
	       >= coalesce(ws.stale_after_days, n.default_stale_after_days)
	 -- Le retard décroissant est le seul ordre que la donnée porte et que l'utilisateur attend ; le
	 -- titre départage, afin que deux appels successifs rendent la MÊME suite (§3.4).
	 order by 10 desc, c.title;
$function$;
revoke all on function public.stale_cards() from public, anon, authenticated, service_role;
grant execute on function public.stale_cards() to authenticated, service_role;
comment on function public.stale_cards() is 'CRM-062 tranche 1 — docs/SPEC-relances.md §2 et §3. Les affaires restées dans leur étape au-delà du seuil de relance de cette étape, pour le seul appelant. SECURITY INVOKER obligatoire : la RLS de « cards » décide seule, et le refus est ZÉRO LIGNE. Trois exclusions et aucune quatrième — archivée, en corbeille, en sommeil (échéance STRICTEMENT future). Les nœuds terminaux ne sont pas nommés : ils ne portent aucun seuil, et une seconde définition de « terminal » serait une définition de trop.';
CREATE FUNCTION public.arm_follow_up_sequence(p_placement uuid, p_sequence_id uuid, p_identity_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_appelant    uuid := (select auth.uid());
	v_placement   public.card_placements%rowtype;
	v_sequence    public.mail_sequences%rowtype;
	v_identite    public.mail_outbound_identities%rowtype;
	v_paliers     integer;
	v_figee       boolean;
	v_adresse     text;
	v_inscription uuid;
begin
	-- (a) Le geste est HUMAIN par construction (§12.2).
	if v_appelant is null then
		raise exception 'not_authenticated' using errcode = '42501';
	end if;

	-- (b) Relancer au nom d'une affaire, c'est y ajouter du contenu : l'appelant écrit le channel du RATTACHEMENT.
	-- Un rattachement inconnu rend le même refus, comme `app.can_write_card` le rendait pour une affaire inconnue.
	select p.* into v_placement from public.card_placements p where p.id = p_placement;
	if v_placement.id is null or not app.can_write_channel(v_placement.channel_id) then
		raise exception 'forbidden' using errcode = '42501';
	end if;

	-- (e) L'identité doit être empruntable — règle de `queue_outbound_email`, évaluée avant la séquence : elle fixe le
	-- workspace de référence.
	-- LA SIENNE, ET ELLE SEULE (décision 805, INC-335) : l'identité de service ne sert qu'aux envois automatiques, et
	-- aucun appelant ne l'emprunte, administrateur compris.
	select * into v_identite
	  from public.mail_outbound_identities i
	 where i.id = p_identity_id
	   and i.owner_id = v_appelant;
	if v_identite.id is null then
		raise exception 'identity_not_available' using errcode = '42501';
	end if;

	-- (c) La séquence existe DANS LE WORKSPACE de l'identité.
	select * into v_sequence
	  from public.mail_sequences s
	 where s.id = p_sequence_id
	   and s.workspace_id = v_identite.workspace_id;
	if v_sequence.id is null then
		raise exception 'sequence_not_available' using errcode = '23514';
	end if;

	-- (d) Une cadence VIDE n'enverrait jamais rien.
	select count(*)::integer into v_paliers
	  from public.mail_sequence_steps st
	 where st.sequence_id = p_sequence_id;
	if v_paliers = 0 then
		raise exception 'sequence_empty' using errcode = '23514';
	end if;

	-- (f) LE RATTACHEMENT DOIT ÊTRE FIGÉ, au sens de `public.stale_cards()` et d'aucun autre : sa ligne est celle de
	-- l'affaire DANS SON channel (§6, un rattachement peut être figé pendant que l'autre avance).
	select exists (
		select 1 from public.stale_cards() f
		 where f.card_id = v_placement.card_id and f.channel_id = v_placement.channel_id
	) into v_figee;
	if not v_figee then
		raise exception 'card_not_stalled' using errcode = '23514';
	end if;

	-- (g bis) `CRM-157` (docs/SPEC-mail-subsystem.md §33.2) : L'ESPACE SANS DOMAINE A SON REFUS NOMMÉ, avant celui de
	-- l'adresse. Une affaire d'un autre espace que l'identité ne passe pas ici : elle reste `card_not_available` en (g).
	if exists (
		select 1
		  from public.cards c join public.workspaces w on w.id = c.workspace_id
		 where c.id = v_placement.card_id
		   and c.workspace_id = v_identite.workspace_id
		   and w.inbound_domain is null
	) then
		raise exception 'workspace_reply_domain_missing' using errcode = '23514';
	end if;

	-- (g) L'AFFAIRE DOIT AVOIR UNE ADRESSE — celle de l'affaire, unique quels que soient ses rattachements (§7).
	select c.email_local_part || '@' || w.inbound_domain into v_adresse
	  from public.cards c join public.workspaces w on w.id = c.workspace_id
	 where c.id = v_placement.card_id
	   and c.workspace_id = v_identite.workspace_id
	   and c.email_local_part is not null;
	if v_adresse is null then
		raise exception 'card_not_available' using errcode = '23514';
	end if;

	-- (h) UNE SEULE INSCRIPTION ACTIVE PAR RATTACHEMENT ; l'index partiel l'impose, ce contrôle donne au refus un nom.
	if exists (
		select 1 from public.card_sequence_enrollments e
		 where e.placement_id = p_placement and e.status = 'active'
	) then
		raise exception 'enrollment_exists' using errcode = '23505';
	end if;

	insert into public.card_sequence_enrollments (
		workspace_id, card_id, placement_id, sequence_id, identity_id, armed_by
	)
	values (
		v_identite.workspace_id, v_placement.card_id, p_placement, p_sequence_id, p_identity_id,
		-- TRACE, JAMAIS UN DROIT (§2.2) : le profil est relu, jamais recopié depuis la revendication.
		(select p.id from public.profiles p where p.id = v_appelant)
	)
	returning id into v_inscription;

	return v_inscription;
end;
$function$;
revoke all on function public.arm_follow_up_sequence(uuid,uuid,uuid) from public, anon, authenticated, service_role;
grant execute on function public.arm_follow_up_sequence(uuid,uuid,uuid) to authenticated, service_role;
CREATE FUNCTION public.card_folder_path(p_card_id uuid)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	-- `CRM-111` T6.1 (décisions 657 et 818) : le dossier d'une affaire sort de l'arborescence des tracks et des channels,
	-- et se nomme de son titre assaini suivi des 8 DERNIERS caractères de son identifiant (décision 820 : les 8 premiers
	-- sont `5eed0000` pour tout le seed) — deux affaires de même titre ont deux dossiers, et le nom ne change qu'avec le
	-- titre.
	select 'CRM/Affaires/'
	       || app.assainir_segment_dossier(c.title)
	       || ' (' || pg_catalog.right(c.id::text, 8) || ')'
	  from public.cards c
	 where c.id = p_card_id;
$function$;
revoke all on function public.card_folder_path(uuid) from public, anon, authenticated, service_role;
grant execute on function public.card_folder_path(uuid) to service_role;
comment on function public.card_folder_path(uuid) is 'CRM-056 §4.5 — `CRM/<Track>/<Channel>/<Card>`, chaque segment assaini. C''est le chemin DEMANDÉ ; celui que le serveur crée peut différer, et `mail_folder_map` garde les deux.';
CREATE FUNCTION public.entity_folder_path(p_type text, p_id uuid)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select case p_type
		when 'track' then (
			select 'CRM/' || app.assainir_segment_dossier(t.name)
			  from public.tracks t where t.id = p_id
		)
		when 'channel' then (
			select 'CRM/' || app.assainir_segment_dossier(t.name)
			       || '/' || app.assainir_segment_dossier(ch.name)
			  from public.channels ch
			  join public.tracks t on t.id = ch.track_id
			 where ch.id = p_id
		)
		when 'card' then public.card_folder_path(p_id)
	end;
$function$;
revoke all on function public.entity_folder_path(text,uuid) from public, anon, authenticated, service_role;
grant execute on function public.entity_folder_path(text,uuid) to service_role;
comment on function public.entity_folder_path(text,uuid) is 'CRM-056 §4.5 — le chemin souhaité d''un track, d''un channel ou d''une card. Le chemin d''une card reste dérivé par `card_folder_path`, qui demeure la seule définition de la forme complète : deux définitions divergeraient.';
CREATE FUNCTION public.auto_classify_message(p_message_id uuid, p_in_reply_to text DEFAULT NULL::text, p_references text[] DEFAULT NULL::text[])
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_message         public.mail_messages%rowtype;
	v_card            uuid;
	v_cards_suggerees uuid[];
	v_suggestion      uuid;
begin
	select * into v_message from public.mail_messages m where m.id = p_message_id;
	if v_message.id is null then
		perform app.raise_http_error(404, 'message_not_found');
	end if;

	-- `CRM-156` T2 (§32.8) : un message EN CORBEILLE n'est pas classé — c'est le cas d'un mail d'un expéditeur bloqué, posé
	-- directement en corbeille par `app.mail_messages_expediteur_bloque`. Ni classement, ni suggestion, ni événement.
	if v_message.deleted_at is not null then
		return null;
	end if;

	-- Un message DÉJÀ classé n'est pas reclassé : la règle 1 a parlé une fois, et un second
	-- passage de la relève ne doit pas déplacer du courrier.
	if v_message.classification <> 'unclassified' then
		return v_message.card_id;
	end if;

	-- RÈGLE 1 — une adresse de card figure parmi les destinataires.
	v_card := app.card_par_adresse(
		v_message.workspace_id,
		v_message.to_addresses || v_message.cc_addresses
	);

	-- `CRM-162` (§8) — RÈGLE 1 BIS : une ANCIENNE adresse d'une affaire déplacée, alias de l'espace du message. Le message
	-- passe alors dans l'espace de l'affaire, puis la règle 1 s'y applique.
	if v_card is null then
		select a.card_id into v_card
		  from public.card_address_aliases a
		  join public.workspaces w on w.id = a.workspace_id
		 where a.workspace_id = v_message.workspace_id
		   and lower(a.email_local_part || '@' || w.inbound_domain) = any (
		         select lower(btrim(adresse)) from unnest(v_message.to_addresses || v_message.cc_addresses) as adresse)
		 limit 1;
		if v_card is not null then
			p_message_id := app.move_message_to_workspace(p_message_id,
			                  (select c.workspace_id from public.cards c where c.id = v_card));
			select * into v_message from public.mail_messages m where m.id = p_message_id;
			-- La règle 1 l'aurait exigé : l'affaire reçoit si l'un de ses rattachements est actif et qu'elle n'est pas
			-- à la corbeille. L'alias suffit, même sans domaine à l'arrivée (§5, « addresses »).
			if not exists (select 1 from public.cards c
			                where c.id = v_card and c.deleted_at is null and app.card_has_active_placement(c.id)) then
				v_card := null;
			end if;
			-- Déjà classé à l'arrivée (un exemplaire gardé, décision 972) : il n'est pas reclassé.
			if v_message.classification <> 'unclassified' then
				return v_message.card_id;
			end if;
		end if;
	end if;

	-- RÈGLE 2 — la filiation, et seulement si la règle 1 n'a rien dit.
	if v_card is null and (p_in_reply_to is not null or p_references is not null) then
		select m.card_id into v_card
		  from public.mail_messages m
		 where m.workspace_id = v_message.workspace_id
		   and m.card_id is not null
		   and m.rfc822_message_id = any (
		         coalesce(p_references, array[]::text[]) ||
		         case when p_in_reply_to is null then array[]::text[] else array[p_in_reply_to] end
		       )
		 order by m.received_at desc
		 limit 1;

		-- La card du parent peut avoir été archivée depuis : la règle 2 hérite alors du refus de
		-- la règle 1, faute de quoi la filiation contournerait la règle du §16.2.
		if v_card is not null and not exists (
			select 1 from public.cards c
			 where c.id = v_card and app.card_has_active_placement(c.id) and c.deleted_at is null
		) then
			v_card := null;
		end if;
	end if;

	-- RÈGLE 3 — l'expéditeur est un contact rattaché à EXACTEMENT UNE card active : on SUGGÈRE, on
	-- ne classe pas. Atteinte seulement quand les règles 1 et 2 sont muettes. L'unicité partielle
	-- (workspace_id, lower(email)) de `contacts` garantit AU PLUS un contact par email ; l'ambiguïté
	-- à trancher est donc du côté des CARDS. Une card archivée ou en corbeille ne compte pas, comme
	-- la règle 1 refuse de classer dans une card rangée (§16.2, docs/SPEC-contacts.md §8.2).
	if v_card is null then
		select array_agg(distinct cc.card_id)
		  into v_cards_suggerees
		  from public.contacts ct
		  join public.card_contacts cc
		    on cc.contact_id = ct.id and cc.workspace_id = ct.workspace_id
		  join public.cards c
		    on c.id = cc.card_id and c.workspace_id = cc.workspace_id
		 where ct.workspace_id = v_message.workspace_id
		   and ct.email is not null
		   and lower(ct.email) = lower(btrim(v_message.from_address))
		   and app.card_has_active_placement(c.id)
		   and c.deleted_at is null;

		-- EXACTEMENT une : zéro n'invente rien, deux ou plus se tait plutôt que de choisir au
		-- hasard. On écrit la suggestion calculée — ou on l'efface —, de sorte qu'un second passage
		-- de la relève rende un résultat déterministe (docs/SPEC-contacts.md §8.3).
		if v_cards_suggerees is not null and array_length(v_cards_suggerees, 1) = 1 then
			v_suggestion := v_cards_suggerees[1];
		else
			v_suggestion := null;
		end if;

		update public.mail_messages m
		   set suggested_card_id = v_suggestion,
		       suggested_at = case when v_suggestion is null then null else now() end
		 where m.id = p_message_id;

		-- RÈGLE 4 — la règle 3 ne classe pas : le message reste non classé. Ce n'est pas une erreur.
		return null;
	end if;

	update public.mail_messages m
	   set card_id = v_card,
	       classification = 'auto',
	       classified_at = now()
	 where m.id = p_message_id;

	perform app.card_event_ecrire(
		v_card,
		v_message.workspace_id,
		'mail_received',
		jsonb_build_object('message_id', p_message_id, 'rule', 'auto')
	);

	-- Les pièces jointes suivent leur message : `card_id` y est recopié pour un accès direct
	-- depuis la card (docs/SCHEMA.md §12).
	update public.mail_attachments a set card_id = v_card where a.message_id = p_message_id;

	return v_card;
end;
$function$;
revoke all on function public.auto_classify_message(uuid,text,text[]) from public, anon, authenticated, service_role;
grant execute on function public.auto_classify_message(uuid,text,text[]) to service_role;
comment on function public.auto_classify_message(uuid,text,text[]) is 'CRM-055 + CRM-060 tranche 2 — règles 1, 2, 3 et 4 du §4.4. Les règles 1 et 2 classent ; la règle 3 SUGGÈRE (expéditeur contact rattaché à exactement une card active) sans classer ; la règle 4 laisse non classé. Réservée à service_role : le classement automatique est un constat de la relève.';
CREATE FUNCTION public.create_card(p_channel uuid, p_title text, p_template uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	appelant   uuid := auth.uid();
	le_channel record;
	l_etape    uuid;
	l_affaire  uuid;
	le_modele  public.card_templates%rowtype;
	le_rattachement uuid;
	v_cle      text;
	v_valeur   jsonb;
	v_rang     integer := 0;
	v_point    jsonb;
begin
	-- 1. Appelant authentifié. L'anonyme est déjà refusé par le privilège (401) ; ce contrôle tient
	--    les appels qui ne passeraient pas par PostgREST.
	if appelant is null then
		raise exception 'authentification requise'
			using errcode = '42501';
	end if;

	-- 2. Le channel, lu sous la RLS de l'appelant : illisible et inexistant se confondent.
	select c.id, c.workspace_id, c.workflow_id, c.archived_at, c.deleted_at
	  into le_channel
	  from public.channels c
	 where c.id = p_channel;
	if not found then
		perform app.raise_http_error(404, 'channel introuvable');
	end if;

	-- 3. Un channel archivé ou à la corbeille ne reçoit plus d'affaire.
	if le_channel.archived_at is not null or le_channel.deleted_at is not null then
		raise exception 'channel ferme'
			using errcode = 'P0001',
			      detail  = 'le channel est archive ou a la corbeille';
	end if;

	-- 3 bis. `CRM-068` T4a — le modèle, lu sous la RLS : un modèle illisible, archivé ou inexistant se confondent ; un
	--        modèle d'un autre workflow que celui du channel est refusé (§3.6).
	if p_template is not null then
		select t.* into le_modele
		  from public.card_templates t
		 where t.id = p_template and t.archived_at is null;
		if not found then
			perform app.raise_http_error(404, 'template_not_found');
		end if;
		if le_modele.workflow_id <> le_channel.workflow_id then
			raise exception 'template_workflow_mismatch'
				using errcode = '22023';
		end if;
	end if;

	-- 4. L'étape d'entrée est l'étape INITIALE du workflow du channel.
	select s.id into l_etape
	  from public.workflow_steps s
	 where s.workflow_id = le_channel.workflow_id
	   and s.is_initial
	 order by s.position
	 limit 1;
	if l_etape is null then
		raise exception 'aucune etape initiale'
			using errcode = 'P0001',
			      detail  = 'designer l''etape initiale du workflow dans l''editeur';
	end if;

	-- 5. L'affaire, puis son premier rattachement (`CRM-111` T2.4.5, décision 768). Un titre blanc est refusé par la
	--    contrainte existante (`23514`) ; un channel que l'appelant ne peut pas écrire, par
	--    `app.poser_premier_rattachement` (`42501`), le refus que donnait `cards_insertion`.
	--    L'identifiant est tiré AVANT l'insertion : un `returning` relirait l'affaire sous la politique de lecture, qui ne
	--    la rend qu'une fois son rattachement posé.
	l_affaire := gen_random_uuid();
	insert into public.cards (id, workspace_id, title, created_by)
	values (l_affaire, le_channel.workspace_id, btrim(p_title), appelant);
	le_rattachement := app.poser_premier_rattachement(l_affaire, le_channel.id, l_etape);

	-- 6. `CRM-068` T4a — LE MODÈLE EST APPLIQUÉ DANS LA MÊME TRANSACTION, PAR LES MÊMES ÉCRITURES QU'À L'ÉCRAN, sous la RLS
	--    de l'appelant : description et devise sur l'affaire, montant sur son rattachement, valeurs de champ sur le
	--    rattachement (le déclencheur de `card_field_values` les valide encore), points libres sur l'affaire. Une question
	--    archivée depuis l'écriture du modèle est ignorée : elle ne serait demandée nulle part.
	if p_template is not null then
		update public.cards
		   set description = coalesce(le_modele.description, description),
		       currency    = le_modele.currency
		 where id = l_affaire;

		if le_modele.amount is not null then
			update public.card_placements set amount = le_modele.amount where id = le_rattachement;
		end if;

		for v_cle, v_valeur in select key, value from jsonb_each(le_modele.field_values) loop
			insert into public.card_field_values (card_id, placement_id, field_id, workflow_id, workspace_id, value)
			select l_affaire, le_rattachement, f.id, f.workflow_id, f.workspace_id, v_valeur
			  from public.form_fields f
			 where f.workflow_id = le_channel.workflow_id and f.key = v_cle and f.archived_at is null;
		end loop;

		for v_point in select value from jsonb_array_elements(le_modele.checklist) loop
			v_rang := v_rang + 1;
			insert into public.card_checklist_items (workspace_id, card_id, label, position)
			values (le_channel.workspace_id, l_affaire, v_point #>> '{}', v_rang);
		end loop;
	end if;

	return l_affaire;
end;
$function$;
revoke all on function public.create_card(uuid,text,uuid) from public, anon, authenticated, service_role;
grant execute on function public.create_card(uuid,text,uuid) to authenticated, service_role;
CREATE FUNCTION public.create_starter_workflow(p_workspace uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	appelant     uuid := auth.uid();
	le_workflow  uuid;
	un_defaut    boolean;
	modele       record;
	le_noeud     uuid;
	etapes       jsonb := '{}'::jsonb;
	archive      text;
begin
	-- 1. Appelant authentifié. L'anonyme est déjà refusé par le privilège (401) ; ce contrôle tient
	--    les appels qui ne passeraient pas par PostgREST.
	if appelant is null then
		raise exception 'authentification requise'
			using errcode = '42501';
	end if;

	-- 2. Réservé aux administrateurs de l'espace — revendication du domaine comprise (CRM-092 T8).
	--    Il précède le 3 : un non-administrateur n'apprend rien du contenu de l'espace.
	if not app.is_workspace_admin(p_workspace) then
		raise exception 'reserve aux administrateurs'
			using errcode = '42501',
			      detail  = 'le role requis est admin sur cet espace';
	end if;

	-- 3. Aucun workflow vivant : un double clic ne crée pas deux workflows.
	if exists (
		select 1 from public.workflows w
		 where w.workspace_id = p_workspace and w.archived_at is null
	) then
		raise exception 'workflow existant'
			using errcode = 'P0001',
			      detail  = 'cet espace a deja un workflow ; le composer depuis l''editeur';
	end if;

	-- 4. Aucune clé du modèle ne désigne un nœud ARCHIVÉ : le réactiver sans le dire changerait
	--    l'objet que l'administrateur a retiré.
	select n.key into archive
	  from public.workflow_nodes_catalog n
	 where n.workspace_id = p_workspace
	   and n.archived_at is not null
	   and n.key in ('prospection', 'relance', 'negociation', 'signature', 'realisation', 'livre', 'perdu')
	 order by n.key
	 limit 1;
	if archive is not null then
		raise exception 'noeud archive : %', archive
			using errcode = 'P0001',
			      detail  = 'restaurer ce noeud du catalogue, ou composer le workflow depuis l''editeur';
	end if;

	-- Le premier workflow d'un espace est son défaut — sauf si l'espace en porte déjà un, fût-il
	-- archivé : l'index `workflows_workspace_default_uk` le compte (§7 quater.2).
	un_defaut := not exists (
		select 1 from public.workflows w where w.workspace_id = p_workspace and w.is_default
	);

	insert into public.workflows (workspace_id, name, scope, is_default)
	values (p_workspace, 'Cycle commercial', 'global', un_defaut)
	returning id into le_workflow;

	-- Nœuds et étapes, dans l'ordre du modèle. Une clé vivante est réutilisée telle quelle : son
	-- libellé et ses réglages sont ceux de l'administrateur.
	for modele in
		select * from (values
			(1, 'prospection', 'Prospection', 'open', 'neutral', 10::numeric, 14,   true),
			(2, 'relance',     'Relance',     'open', 'accent',  20::numeric, 7,    false),
			(3, 'negociation', 'Négociation', 'open', 'brand',   50::numeric, 10,   false),
			(4, 'signature',   'Signature',   'open', 'brand',   90::numeric, 7,    false),
			(5, 'realisation', 'Réalisation', 'open', 'success', 100::numeric, 30,  false),
			(6, 'livre',       'Livré',       'won',  'success', 100::numeric, null, false),
			(7, 'perdu',       'Perdu',       'lost', 'danger',  0::numeric,  null, false)
		) as m(position, cle, libelle, genre, couleur, probabilite, seuil, initiale)
		order by m.position
	loop
		select n.id into le_noeud
		  from public.workflow_nodes_catalog n
		 where n.workspace_id = p_workspace and n.key = modele.cle;

		if le_noeud is null then
			insert into public.workflow_nodes_catalog (
				workspace_id, key, label, kind, color, default_probability, default_stale_after_days
			)
			values (
				p_workspace, modele.cle, modele.libelle, modele.genre, modele.couleur,
				modele.probabilite, modele.seuil
			)
			returning id into le_noeud;
		end if;

		insert into public.workflow_steps (workflow_id, workspace_id, node_id, position, is_initial)
		values (le_workflow, p_workspace, le_noeud, modele.position, modele.initiale)
		returning jsonb_build_object(modele.cle, id) || etapes into etapes;
	end loop;

	-- Onze transitions ; « Marquer perdu » exige un commentaire.
	insert into public.workflow_transitions (workflow_id, workspace_id, from_step_id, to_step_id, label, require_comment)
	select le_workflow, p_workspace, (etapes ->> t.de)::uuid, (etapes ->> t.vers)::uuid, t.libelle, t.commentaire
	  from (values
		('prospection', 'relance',     'Relancer',                false),
		('relance',     'negociation', 'Engager la négociation',  false),
		('negociation', 'relance',     'Revenir en relance',      false),
		('negociation', 'signature',   'Passer en signature',     false),
		('signature',   'realisation', 'Démarrer la réalisation', false),
		('realisation', 'livre',       'Marquer comme livré',     false),
		('prospection', 'perdu',       'Marquer perdu',           true),
		('relance',     'perdu',       'Marquer perdu',           true),
		('negociation', 'perdu',       'Marquer perdu',           true),
		('signature',   'perdu',       'Marquer perdu',           true),
		('realisation', 'perdu',       'Marquer perdu',           true)
	  ) as t(de, vers, libelle, commentaire);

	return le_workflow;
end;
$function$;
revoke all on function public.create_starter_workflow(uuid) from public, anon, authenticated, service_role;
grant execute on function public.create_starter_workflow(uuid) to authenticated, service_role;
comment on function public.create_starter_workflow(uuid) is 'Pose, en une transaction, le workflow de départ d''un espace sans workflow : le cycle commercial du seed (sept nœuds réutilisés ou créés, sept étapes, onze transitions). SECURITY INVOKER : la RLS des tables écrites fait foi. Quatre refus. CRM-094, docs/SPEC-workflow-engine.md §7 quater.';
CREATE FUNCTION public.set_notification_preference(p_type text, p_in_app boolean)
 RETURNS notification_preferences
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_appelant uuid := (select auth.uid());
	v_ligne    public.notification_preferences;
begin
	if v_appelant is null then
		raise exception 'preference_sans_session'
			using errcode = 'P0001',
			      hint    = 'Cette RPC écrit la préférence de l''appelant : elle exige une session.';
	end if;

	-- LA LISTE FERMÉE, MIROIR DES DEUX `check` (§13.3, `0190`) ; la contrainte reste le second refus.
	if p_type is null or p_type not in ('mention', 'mail_transfer') then
		raise exception 'preference_type_inconnu'
			using errcode = 'P0001',
			      hint    = 'Les types de notification produits sont « mention » et « mail_transfer ».';
	end if;

	if p_in_app is null then
		raise exception 'preference_valeur_absente'
			using errcode = 'P0001',
			      hint    = 'Une préférence vaut vrai ou faux ; l''absence de ligne vaut vrai (§43.4).';
	end if;

	insert into public.notification_preferences (profile_id, type, in_app)
	values (v_appelant, p_type, p_in_app)
	on conflict on constraint notification_preferences_pkey
		do update set in_app = excluded.in_app
	returning * into v_ligne;

	return v_ligne;
end;
$function$;
revoke all on function public.set_notification_preference(text,boolean) from public, anon, authenticated, service_role;
grant execute on function public.set_notification_preference(text,boolean) to authenticated, service_role;
comment on function public.set_notification_preference(text,boolean) is 'CRM-064 — docs/SPEC-notifications.md §46.3 ; CRM-156 T4 (migration 0191) : la liste fermée porte « mention » et « mail_transfer ». UNIQUE chemin d''écriture d''une préférence. SECURITY DEFINER par NÉCESSITÉ. Le DESTINATAIRE N''EST PAS UN PARAMÈTRE : la fonction lit `auth.uid()`. Idempotente, elle rend la LIGNE RETENUE.';
CREATE FUNCTION public.abandoned_outbound_uploads(p_age interval DEFAULT '24:00:00'::interval)
 RETURNS TABLE(name text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select o.name
	  from storage.objects o
	 where o.bucket_id = 'mail-outbound-attachments'
	   and o.created_at < now() - p_age
	   and not exists (
		select 1
		  from public.mail_outbox b, jsonb_array_elements(b.attachments) p
		 where p ->> 'path' = o.name
		   and b.status in ('queued', 'sending', 'failed')
	)
	   and not exists (
		select 1
		  from public.mail_drafts d, jsonb_array_elements(d.attachments) p
		 where p ->> 'path' = o.name
		   and d.status = 'pending'
	)
	 order by o.created_at;
$function$;
revoke all on function public.abandoned_outbound_uploads(interval) from public, anon, authenticated, service_role;
grant execute on function public.abandoned_outbound_uploads(interval) to service_role;
comment on function public.abandoned_outbound_uploads(interval) is 'CRM-058 tranche 2 §19 bis.2 point 8, CRM-143 §17.6 — les objets de `mail-outbound-attachments` plus vieux que `p_age` qu''aucun envoi EN COURS ni aucun mail préparé EN ATTENTE ne cite. Réservée à `service_role`.';
CREATE FUNCTION public.folders_to_rename(p_account_id uuid)
 RETURNS TABLE(entity_type text, entity_id uuid, depth integer, actual_path text, requested_path text, new_path text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select m.entity_type,
	       m.entity_id,
	       case m.entity_type when 'track' then 1 when 'channel' then 2 else 3 end,
	       m.actual_path,
	       m.requested_path,
	       public.entity_folder_path(m.entity_type, m.entity_id)
	  from public.mail_folder_map m
	 where m.account_id = p_account_id
	   and public.entity_folder_path(m.entity_type, m.entity_id) is not null
	   and public.entity_folder_path(m.entity_type, m.entity_id) <> m.requested_path
	 order by 3 asc, m.requested_path asc;
$function$;
revoke all on function public.folders_to_rename(uuid) from public, anon, authenticated, service_role;
grant execute on function public.folders_to_rename(uuid) to service_role;
comment on function public.folders_to_rename(uuid) is 'CRM-056 §4.5 — les dossiers dont le chemin souhaité a changé, du plus HAUT au plus bas. Renommer un track avant ses cards emporte les enfants d''un seul geste (§17.1) ; l''inverse déplacerait chaque card une à une et laisserait un dossier vide derrière.';
CREATE FUNCTION public.is_writable(p card_placements)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select app.can_write_channel(p.channel_id);
$function$;
revoke all on function public.is_writable(card_placements) from public, anon, authenticated, service_role;
grant execute on function public.is_writable(card_placements) to anon, authenticated, service_role;
CREATE FUNCTION public.is_writable(c cards)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
	select app.can_write_card(c.id);
$function$;
revoke all on function public.is_writable(cards) from public, anon, authenticated, service_role;
grant execute on function public.is_writable(cards) to anon, authenticated, service_role;
comment on function public.is_writable(cards) is 'CRM-093 — docs/SPEC-droits-interface.md §2.1, docs/SCHEMA.md §9 bis.8 ter. Colonne CALCULÉE : l''appelant peut-il écrire sur cette affaire — celle de son channel, comme app.can_write_card, sans relire la table. Condition SUFFISANTE de refus, jamais nécessaire. SECURITY INVOKER obligatoire.';
CREATE FUNCTION public.is_writable(ch channels)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
	select app.can_write_channel(ch.id);
$function$;
revoke all on function public.is_writable(channels) from public, anon, authenticated, service_role;
grant execute on function public.is_writable(channels) to anon, authenticated, service_role;
comment on function public.is_writable(channels) is 'CRM-093 — docs/SPEC-droits-interface.md §2.1, docs/SCHEMA.md §9 bis.8 ter. Colonne CALCULÉE : l''appelant peut-il écrire sur ce channel — rôle et droits fins, « le plus spécifique gagne » (app.can_write_channel). Condition SUFFISANTE de refus, jamais nécessaire. SECURITY INVOKER obligatoire.';
CREATE FUNCTION public.is_writable(board goal_boards)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
	select app.can_write_goal_board(board.id);
$function$;
revoke all on function public.is_writable(goal_boards) from public, anon, authenticated, service_role;
grant execute on function public.is_writable(goal_boards) to anon, authenticated, service_role;
comment on function public.is_writable(goal_boards) is 'CRM-083 — docs/SPEC-goals.md §5.7, docs/SCHEMA.md §9 bis.8 bis. Colonne CALCULÉE au sens de PostgREST : la capacité d''écriture effective du tableau, rendue par la base pour que le canevas puisse rendre son état de LECTURE SEULE sans jamais déduire un droit d''un rôle (INC-170, décision 546). Condition SUFFISANTE de refus, jamais nécessaire : poser un lien exige en outre app.can_write_channel. SECURITY INVOKER obligatoire : en DEFINER, elle rendrait « true » à tout le monde et l''état ne paraîtrait jamais.';
CREATE FUNCTION public.is_editable(w workspaces)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
	select coalesce(app.workspace_role(w.id) in ('admin', 'business_developer'), false);
$function$;
revoke all on function public.is_editable(workspaces) from public, anon, authenticated, service_role;
grant execute on function public.is_editable(workspaces) to anon, authenticated, service_role;
comment on function public.is_editable(workspaces) is 'CRM-093 — docs/SPEC-droits-interface.md §2.2. Colonne CALCULÉE : l''appelant édite-t-il les contacts, organisations, objectifs, modèles et séquences de cet espace — le prédicat de leurs politiques, recopié à l''identique. Condition SUFFISANTE de refus, jamais nécessaire. SECURITY INVOKER obligatoire.';
CREATE FUNCTION public.conversion_funnel()
 RETURNS TABLE(workspace_id uuid, track_id uuid, channel_id uuid, node_id uuid, node_key text, node_label text, node_kind text, node_position numeric, currency text, cards_count integer, cards_without_amount integer, cards_without_probability integer, amount numeric, weighted_amount numeric)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select c.workspace_id,
	       ch.track_id,
	       pl.channel_id,
	       n.id,
	       n.key,
	       -- LE LIBELLÉ DU CATALOGUE, JAMAIS `workflow_steps.label_override` (§5.1). Une étape
	       -- renomme son nœud À L'INTÉRIEUR d'un workflow ; l'entonnoir compare des affaires À
	       -- TRAVERS les workflows — c'est la raison pour laquelle `docs/MASTER_PLAN.md` §2 pose que
	       -- cette unité exige le catalogue partagé de `CRM-030`. Rendre le libellé de l'étape ferait
	       -- porter deux noms à une même ligne dès que deux workflows renomment le même nœud.
	       n.label,
	       n.kind,
	       n."position",
	       c.currency,
	       count(*)::integer,
	       -- CE QUE LE TOTAL NE DIT PAS, ET QUE L'ÉCRAN DOIT DIRE (§7.3). Un montant absent n'est
	       -- pas zéro (`docs/SPEC-costs.md` §2.3) : l'affaire est comptée, et son absence l'est
	       -- séparément. Sans ces deux compteurs, un prévisionnel bas se lirait comme un
	       -- portefeuille pauvre au lieu d'un portefeuille mal renseigné.
	       count(*) filter (where pl.amount is null)::integer,
	       count(*) filter (
	           where coalesce(pl.probability_override,
	                          s.probability_override,
	                          n.default_probability) is null)::integer,
	       -- ARRONDI UNE SEULE FOIS, SUR LA SOMME (§5.1). `coalesce` enveloppe la somme et non
	       -- chaque terme : `sum` d'un ensemble entièrement nul rend NULL, et le contrat annonce un
	       -- nombre. Ce `coalesce`-ci ne remplace aucune valeur absente par un défaut — il nomme le
	       -- total d'un ensemble vide, qui est bien zéro.
	       round(coalesce(sum(pl.amount), 0), 2),
	       -- LE PONDÉRÉ N'EXISTE QUE SI LES DEUX EXISTENT (§3). Le `filter` porte sur les DEUX
	       -- conditions : un montant connu ET une probabilité effective connue. Écrire
	       -- `coalesce(probabilite, 0)` transformerait « personne n'a estimé cette affaire » en
	       -- « cette affaire ne vaut rien », et `coalesce(amount, 0)` ferait de même pour le montant.
	       -- La probabilité effective se résout à TROIS niveaux, le plus spécifique gagnant :
	       -- l'affaire, puis son étape, puis le nœud du catalogue. C'est la résolution exacte du
	       -- seuil d'ancienneté dans `public.stale_cards`, appliquée à une seconde colonne.
	       round(coalesce(sum(
	           pl.amount * coalesce(pl.probability_override,
	                               s.probability_override,
	                               n.default_probability) / 100.0
	       ) filter (
	           where pl.amount is not null
	             and coalesce(pl.probability_override,
	                          s.probability_override,
	                          n.default_probability) is not null
	       ), 0), 2)
	  from public.cards c
	  join public.card_placements pl on pl.card_id = c.id
	  join public.channels ch on ch.id = pl.channel_id
	  join public.workflow_steps s on s.id = pl.current_step_id
	  join public.workflow_nodes_catalog n on n.id = s.node_id
	 -- DEUX EXCLUSIONS, ET AUCUNE TROISIÈME (§4).
	 --
	 -- `snoozed_until` N'EST PAS NOMMÉE, et c'est une divergence VOULUE avec `public.stale_cards`,
	 -- qui exclut les cards encore endormies. Ici, rien n'est relancé : le sommeil dit « ne me
	 -- réveille pas », jamais « cette affaire n'est plus au portefeuille ». L'écarter ferait
	 -- disparaître un montant d'un total du seul fait qu'on a demandé le silence — la perte
	 -- silencieuse que `CLAUDE.md` §18 interdit. Figé par une assertion.
	 --
	 -- Les nœuds ARCHIVÉS du catalogue ne sont pas nommés non plus : `workflow_steps` les référence
	 -- en `ON DELETE RESTRICT` et `workflow_nodes_catalog_refuser_archivage_occupe` refuse
	 -- d'archiver un nœud occupé, si bien qu'un nœud archivé ne peut porter aucune affaire. Une
	 -- condition sur `archived_at` serait une condition sans objet.
	 where pl.archived_at is null
	   and c.deleted_at is null
	 group by c.workspace_id, ch.track_id, pl.channel_id,
	          n.id, n.key, n.label, n.kind, n."position", c.currency
	 -- L'ordre du catalogue est celui de l'entonnoir ; la devise et le channel départagent, afin que
	 -- deux appels successifs rendent la MÊME suite (§5.1).
	 order by n."position", c.currency, pl.channel_id;
$function$;
revoke all on function public.conversion_funnel() from public, anon, authenticated, service_role;
grant execute on function public.conversion_funnel() to authenticated, service_role;
comment on function public.conversion_funnel() is 'CRM-066 tranche 2 a — docs/SPEC-analytique.md §3 à §6. Le portefeuille d''affaires ACTIVES du seul appelant, agrégé par (channel, nœud du catalogue, devise) : nombre d''affaires, affaires sans montant, affaires sans probabilité, montant et montant pondéré. SECURITY INVOKER obligatoire : la RLS de « cards » décide seule, un total étant une divulgation, et le refus est ZÉRO LIGNE. Deux exclusions et aucune troisième — archivée, en corbeille ; une affaire EN SOMMEIL compte, à la différence de « stale_cards ». La probabilité effective se résout à trois niveaux — affaire, étape, nœud — et une absence n''est JAMAIS remplacée par un défaut.';
CREATE FUNCTION public.mailbox_status()
 RETURNS TABLE(account_id uuid, label text, status text, last_error text, last_sync_at timestamp with time zone, pending_count bigint, failed_count bigint)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select a.id,
	       a.label,
	       a.status,
	       a.last_error,
	       a.last_sync_at,
	       -- LES COMPTEURS SUIVENT LE WORKSPACE, NON LE COMPTE : la file d'envoi porte une
	       -- identité sortante, pas une boîte entrante. Les rattacher au compte serait inventer un
	       -- lien que le modèle n'a pas.
	       (select count(*) from public.mail_outbox o
	         where o.workspace_id = a.workspace_id and o.status in ('queued', 'sending')),
	       (select count(*) from public.mail_outbox o
	         where o.workspace_id = a.workspace_id and o.status = 'failed')
	  from public.mail_inbound_accounts a
	 order by a.label;
$function$;
revoke all on function public.mailbox_status() from public, anon, authenticated, service_role;
grant execute on function public.mailbox_status() to authenticated, service_role;
comment on function public.mailbox_status() is 'CRM-059 §20.7 — l''état réel de chaque boîte et de la file, tel que l''APPELANT a le droit de le voir. `SECURITY INVOKER` : la RLS fait le tri, l''écran ne devine rien.';
CREATE FUNCTION public.stop_follow_up_sequence(p_enrollment_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_appelant uuid := (select auth.uid());
	v_card     uuid;
begin
	if v_appelant is null then
		raise exception 'not_authenticated' using errcode = '42501';
	end if;

	select e.card_id into v_card
	  from public.card_sequence_enrollments e
	 where e.id = p_enrollment_id;

	-- UNE INSCRIPTION INTROUVABLE ET UNE INSCRIPTION INTERDITE RENDENT LE MÊME REFUS, et c'est
	-- voulu : distinguer les deux dirait à qui n'a pas le droit de lire qu'une ligne existe.
	if v_card is null or not app.can_write_card(v_card) then
		raise exception 'forbidden' using errcode = '42501';
	end if;

	update public.card_sequence_enrollments
	   set status        = 'closed',
	       closed_reason = 'manual',
	       closed_at     = now()
	 where id     = p_enrollment_id
	   and status = 'active';
end;
$function$;
revoke all on function public.stop_follow_up_sequence(uuid) from public, anon, authenticated, service_role;
grant execute on function public.stop_follow_up_sequence(uuid) to authenticated, service_role;
comment on function public.stop_follow_up_sequence(uuid) is 'CRM-063 §12.4 — ferme une inscription active avec le motif `manual`. DEUX refus : not_authenticated, forbidden. IDEMPOTENTE : fermer une inscription déjà fermée ne lève rien et n''écrit rien. Introuvable et interdite rendent le MÊME refus — les distinguer dirait à qui n''a pas le droit de lire qu''une ligne existe.';
CREATE FUNCTION public.mail_folder_map_reparent(p_account_id uuid, p_old_prefix text, p_new_prefix text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_touchees integer;
begin
	update public.mail_folder_map m
	   set actual_path = p_new_prefix || substr(m.actual_path, length(p_old_prefix) + 1),
	       requested_path = public.entity_folder_path(m.entity_type, m.entity_id)
	 where m.account_id = p_account_id
	   and m.actual_path like p_old_prefix || '/%';

	get diagnostics v_touchees = row_count;
	return v_touchees;
end;
$function$;
revoke all on function public.mail_folder_map_reparent(uuid,text,text) from public, anon, authenticated, service_role;
grant execute on function public.mail_folder_map_reparent(uuid,text,text) to service_role;
comment on function public.mail_folder_map_reparent(uuid,text,text) is 'CRM-056 §4.5 — après le renommage d''un parent, les descendants suivent EN BASE comme ils ont suivi sur le serveur. Sans cela, la relève suivante croirait devoir les renommer encore.';
CREATE FUNCTION public.mail_template_workspace_variables(p_workspace uuid)
 RETURNS TABLE(name text, label text)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select v, null::text from unnest(app.mail_template_variables()) as v
	union all
	(select 'card.field.' || f.key, f.label
	   from public.card_common_fields f
	  where f.workspace_id = p_workspace and f.archived_at is null
	  order by f.position, f.label);
$function$;
revoke all on function public.mail_template_workspace_variables(uuid) from public, anon, authenticated, service_role;
grant execute on function public.mail_template_workspace_variables(uuid) to anon, authenticated, service_role;
CREATE FUNCTION public.mark_outbound_email_failed(p_outbox_id uuid, p_code text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
	update public.mail_outbox
	   set status = 'failed',
	       attempts = attempts + 1,
	       -- UN CODE, JAMAIS LE TEXTE DU SERVEUR (§13.7) : un message d'erreur brut expose la
	       -- version, l'hôte, parfois l'adresse. La forme est contrainte ici même.
	       last_error = left(regexp_replace(coalesce(p_code, 'unknown'), '[^a-z_]', '', 'g'), 64)
	 where id = p_outbox_id;
end;
$function$;
revoke all on function public.mark_outbound_email_failed(uuid,text) from public, anon, authenticated, service_role;
grant execute on function public.mark_outbound_email_failed(uuid,text) to service_role;
comment on function public.mark_outbound_email_failed(uuid,text) is 'CRM-058 §19.5 — un échec est nommé par un CODE assaini, jamais par le texte du serveur.';
CREATE FUNCTION public.mark_outbound_email_sent(p_outbox_id uuid, p_rfc822_message_id text, p_references text[] DEFAULT '{}'::text[], p_parts jsonb DEFAULT '[]'::jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_envoi   public.mail_outbox%rowtype;
	v_message uuid;
begin
	select * into v_envoi from public.mail_outbox o where o.id = p_outbox_id;
	if v_envoi.id is null then
		perform app.raise_http_error(404, 'outbox_not_found');
	end if;
	if v_envoi.status = 'sent' then
		return v_envoi.sent_message_id;
	end if;

	if v_envoi.kind = 'digest' then
		update public.mail_outbox
		   set status = 'sent', sent_at = now(), rfc822_message_id = p_rfc822_message_id, last_error = null
		 where id = p_outbox_id;
		return null;
	end if;

	insert into public.mail_messages (
		workspace_id, rfc822_message_id, card_id, classification, direction,
		from_address, to_addresses, cc_addresses, bcc_addresses, subject, body_text, references_ids, sent_at
	)
	values (
		v_envoi.workspace_id, p_rfc822_message_id, v_envoi.card_id, 'outbound', 'outbound',
		(select i.from_address from public.mail_outbound_identities i where i.id = v_envoi.identity_id),
		v_envoi.to_addrs, v_envoi.cc_addrs, v_envoi.bcc_addrs, v_envoi.subject, v_envoi.body_text,
		coalesce(p_references, array[]::text[]), now()
	)
	on conflict (workspace_id, rfc822_message_id) do update set subject = excluded.subject
	returning id into v_message;

	insert into public.mail_attachments (message_id, card_id, filename, mime_type, size_bytes, storage_path, sha256, av_status)
	select v_message, v_envoi.card_id, p ->> 'filename', p ->> 'mime_type', (p ->> 'size_bytes')::bigint,
	       p ->> 'storage_path', p ->> 'sha256', p ->> 'av_status'
	  from jsonb_array_elements(coalesce(p_parts, '[]'::jsonb)) p
	 where not exists (
		select 1 from public.mail_attachments a
		 where a.message_id = v_message and a.storage_path = p ->> 'storage_path'
	);

	update public.mail_outbox
	   set status = 'sent',
	       sent_at = now(),
	       rfc822_message_id = p_rfc822_message_id,
	       sent_message_id = v_message,
	       last_error = null
	 where id = p_outbox_id;

	perform app.card_event_ecrire(
		v_envoi.card_id,
		v_envoi.workspace_id,
		'mail_sent',
		jsonb_build_object('message_id', v_message, 'outbox_id', p_outbox_id)
	);

	return v_message;
end;
$function$;
revoke all on function public.mark_outbound_email_sent(uuid,text,text[],jsonb) from public, anon, authenticated, service_role;
grant execute on function public.mark_outbound_email_sent(uuid,text,text[],jsonb) to service_role;
comment on function public.mark_outbound_email_sent(uuid,text,text[],jsonb) is 'CRM-058 §19.5, révisée par CRM-058 tranche 2 §19 bis.2 point 7 — les effets d''un envoi réussi, solidaires : file marquée, message archivé en `outbound` avec sa copie cachée, pièces archivées dans `mail_attachments`, timeline écrite. Idempotent.';
CREATE FUNCTION public.mark_message_filed(p_message_id uuid)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
	update public.mail_messages set filed_at = now() where id = p_message_id;
$function$;
revoke all on function public.mark_message_filed(uuid) from public, anon, authenticated, service_role;
grant execute on function public.mark_message_filed(uuid) to service_role;
comment on function public.mark_message_filed(uuid) is 'CRM-059 §20.5 — ferme le fait qu''un message a été COPIÉ dans le dossier de sa card. Appelée uniquement après une copie IMAP réussie, jamais à la classification.';
CREATE FUNCTION public.mentionable_people(card_id uuid)
 RETURNS TABLE(profile_id uuid, full_name text, avatar_url text)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select p.id, p.full_name, p.avatar_url
	  from public.cards c
	  -- `workspace_members` EST L'UNIVERSEL, et le §5.1 le justifie : l'accès effectif se résout
	  -- depuis le rôle de workspace, puis les surcharges de track et de channel. Une personne
	  -- absente de cette table n'a aucun rôle, donc aucun accès — la joindre par une autre table
	  -- ajouterait un chemin qu'`app.resolve_access` ne connaît pas.
	  join public.workspace_members m on m.workspace_id = c.workspace_id
	  -- Un membre dont le profil n'est pas lisible est ÉCARTÉ plutôt que rendu sans nom : une
	  -- entrée de liste anonyme ne se choisit pas. C'est la règle de `lireMembresAffectables`
	  -- (`CRM-060`), transposée en SQL par la jointure interne.
	  join public.profiles p on p.id = m.user_id
	 where c.id = mentionable_people.card_id
	   -- L'APPELANT NE FIGURE PAS DANS SA PROPRE LISTE (§34.3). Le §14.3 a mesuré qu'une
	   -- auto-mention est ACCEPTÉE et ne produit AUCUNE notification : l'offrir serait offrir un
	   -- geste voué au néant, la commande morte du §5.10 du design system.
	   --
	   -- SOUS LA CLÉ DE SERVICE, `auth.uid()` EST NUL et personne n'est exclu : la fonction rend
	   -- alors tous les membres éligibles. C'est nommé plutôt que masqué — même limite que le
	   -- §14.3 pour le trigger de production. Le `coalesce` sur l'UUID nul est ce qui rend cette
	   -- limite explicite : sans lui, `p.id <> null` serait NULL, donc faux, et la fonction
	   -- rendrait ZÉRO LIGNE à la clé de service au lieu de tout rendre — un silence dont aucune
	   -- preuve n'aurait dit la cause.
	   and p.id <> coalesce((select auth.uid()), '00000000-0000-0000-0000-000000000000'::uuid)
	   -- LA RÈGLE, ET SON UNIQUE ÉCRITURE (§5.3). La fonction ne relit ni `track_members` ni
	   -- `channel_members` : elle délègue à la chaîne généralisée par la tranche 1.
	   and app.can_read_card_pour(c.id, p.id)
	 -- Ordonnés par nom : ni `workspace_members` ni `profiles` ne portent d'ordre, et une liste
	 -- dont l'ordre change d'un chargement à l'autre se parcourt mal. `collate "fr-FR-x-icu"`
	 -- plutôt que l'ordre binaire : « Émile » se rangerait après « Emma » avec le second, et
	 -- c'est le tri que `lireMembresAffectables` obtient déjà côté client par `localeCompare`.
	 order by p.full_name collate "fr-FR-x-icu";
$function$;
revoke all on function public.mentionable_people(uuid) from public, anon, authenticated, service_role;
grant execute on function public.mentionable_people(uuid) to authenticated, service_role;
comment on function public.mentionable_people(uuid) is 'CRM-064 sous-tranche 3b — docs/SPEC-notifications.md §34. Les personnes qu''un commentaire de cette affaire peut mentionner : les membres du workspace pour lesquels app.can_read_card_pour est vrai, l''appelant excepté. SECURITY INVOKER obligatoire : la RLS de « cards » décide seule, et le refus est ZÉRO LIGNE, jamais une erreur. L''appelant est retiré parce qu''une auto-mention ne produit aucune notification (§14.3) ; sous la clé de service, auth.uid() est nul et personne n''est retiré.';
CREATE FUNCTION public.messages_to_file(p_account_id uuid)
 RETURNS TABLE(message_id uuid, card_id uuid, folder text, uid bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
	select distinct on (m.id)
	       m.id, m.card_id, o.folder, o.uid
	  from public.mail_messages m
	  join public.mail_message_occurrences o
	    on o.message_id = m.id and o.account_id = p_account_id
	 where m.card_id is not null
	   and m.filed_at is null
	   and m.deleted_at is null
	 order by m.id, o.seen_at asc;
$function$;
revoke all on function public.messages_to_file(uuid) from public, anon, authenticated, service_role;
grant execute on function public.messages_to_file(uuid) to service_role;
comment on function public.messages_to_file(uuid) is 'CRM-059 §20.5 — les messages classés dont AUCUNE occurrence n''est rangée dans le dossier de leur card, pour ce compte. La relève les reprend à chaque tour, sans nouveau message.';
CREATE FUNCTION public.my_workspace_role(ws uuid)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select app.workspace_role(ws);
$function$;
revoke all on function public.my_workspace_role(uuid) from public, anon, authenticated, service_role;
grant execute on function public.my_workspace_role(uuid) to authenticated, service_role;
comment on function public.my_workspace_role(uuid) is 'CRM-092 T8 — docs/SPEC-session-sso.md §6.1 bis, point 7. Le rôle que la base applique à l''appelant dans l''espace.';
CREATE FUNCTION public.workflow_occupancy(p_workflow uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select coalesce(jsonb_object_agg(n.key, (select count(*) from public.card_placements c where c.current_step_id = s.id)), '{}'::jsonb)
	  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
	 where s.workflow_id = p_workflow
$function$;
revoke all on function public.workflow_occupancy(uuid) from public, anon, authenticated, service_role;
grant execute on function public.workflow_occupancy(uuid) to authenticated, service_role;
CREATE FUNCTION public.is_manageable(p_outbox_row mail_outbox)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select app.outbox_gestes_permis(p_outbox_row);
$function$;
revoke all on function public.is_manageable(mail_outbox) from public, anon, authenticated, service_role;
grant execute on function public.is_manageable(mail_outbox) to authenticated, service_role;
comment on function public.is_manageable(mail_outbox) is 'CRM-144 : colonne calculée de `mail_outbox` — l''appelant peut-il annuler ou réessayer cet envoi. Une aide d''écran : les deux fonctions refusent de toute façon. docs/SPEC-mail-subsystem.md §28.6.';
CREATE FUNCTION public.preview_requirement(p_field_id uuid, p_step_id uuid DEFAULT NULL::uuid, p_transition_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(in_step bigint, entering bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare
	v_champ_actif boolean;
begin
	-- EXACTEMENT UNE CIBLE. Zéro compterait un ensemble que personne n'a demandé ; deux rendraient
	-- un nombre dont on ne saurait pas de quel geste il parle (§7 bis.13.3).
	if (p_step_id is null) = (p_transition_id is null) then
		raise exception 'previsualisation_cible'
			using errcode = 'P0001',
			      detail  = 'Fournir exactement une cible : une étape OU une transition, jamais les deux, jamais aucune.';
	end if;

	-- UN CHAMP ARCHIVÉ REND `0, 0`, et un champ inconnu aussi. La sixième garde filtre
	-- `f.archived_at is null` : l'exigence serait sans effet, et annoncer un nombre reviendrait à
	-- promettre une contrainte que `move_card` n'appliquerait jamais. Une cible inconnue ne lève
	-- PAS : c'est une course ordinaire entre la lecture de l'écran et l'appel, et l'écriture qui
	-- suit la signalera elle-même par son `23503`.
	select exists (
		select 1
		  from public.form_fields f
		 where f.id = p_field_id
		   and f.archived_at is null
	) into v_champ_actif;

	if not v_champ_actif then
		return query select 0::bigint, 0::bigint;
		return;
	end if;

	return query
	select
		-- SUR PLACE — les affaires DÉJÀ à l'étape visée. Elles ne sont jamais chassées (§5.7) :
		-- leur fiche signalera un manque. Toujours `0` pour une cible de transition, qui ne porte
		-- pas sur une étape mais sur un chemin.
		coalesce((
			select count(*)
			  from public.card_placements c
			 where p_step_id is not null
			   and c.current_step_id = p_step_id
			   and c.archived_at is null
			   and not exists (
			       select 1
			         from public.card_field_values v
			        where v.placement_id = c.id
			          and v.field_id = p_field_id
			          and not app.valeur_de_champ_est_vide(v.value)
			   )
		), 0)::bigint,
		-- À L'ENTRÉE — les affaires qui, depuis leur étape courante, empruntent un chemin menant à
		-- la cible, et dont le champ est vide. `count(distinct c.id)` et non `count(*)` : cinq
		-- arêtes du seed mènent à `Perdu`, et une affaire qui en emprunte deux ne compte qu'une
		-- fois (§7 bis.13.3).
		coalesce((
			select count(distinct c.id)
			  from public.workflow_transitions t
			  join public.card_placements c
			    on c.current_step_id = t.from_step_id
			   and c.archived_at is null
			 where (
			       (p_step_id is not null and t.to_step_id = p_step_id)
			    or (p_transition_id is not null and t.id = p_transition_id)
			   )
			   and not exists (
			       select 1
			         from public.card_field_values v
			        where v.placement_id = c.id
			          and v.field_id = p_field_id
			          and not app.valeur_de_champ_est_vide(v.value)
			   )
		), 0)::bigint;
end;
$function$;
revoke all on function public.preview_requirement(uuid,uuid,uuid) from public, anon, authenticated, service_role;
grant execute on function public.preview_requirement(uuid,uuid,uuid) to authenticated, service_role;
comment on function public.preview_requirement(uuid,uuid,uuid) is 'CRM-076, sixième tranche (docs/SPEC-workflow-engine.md §7 bis.13) — combien d''affaires en cours une exigence ajouterait-elle de contrainte, si elle était posée maintenant. Miroir en lecture de la sixième garde de move_card, JAMAIS une garde : sur_place compte les affaires déjà à l''étape, a_l_entree celles qui ne pourraient plus y entrer. security invoker : le compte est celui de ce que l''appelant a le droit de lire.';
CREATE FUNCTION public.is_writable(line card_revenues)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	select app.can_write_card(line.card_id);
$function$;
revoke all on function public.is_writable(card_revenues) from public, anon, authenticated, service_role;
grant execute on function public.is_writable(card_revenues) to anon, authenticated, service_role;
comment on function public.is_writable(card_revenues) is 'CRM-108 — docs/SPEC-recettes.md §6.4. Colonne calculée : l''appelant peut-il écrire cette ligne de recette ?';
drop function public.search_hidden_mail_counts(text);
CREATE FUNCTION public.search_hidden_mail_counts(p_term text)
 RETURNS TABLE(label_id uuid, workspace_id uuid, workspace_name text, label_name text, mail_count integer)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare
	v_requete tsquery;
begin
	v_requete := app.search_query(p_term);
	if v_requete is null then
		return;
	end if;
	return query
	with masques as materialized (
		select t.workspace_id, t.thread_key, t.hidden_label_ids from app.mail_hidden_threads() t
	)
	select l.id, l.workspace_id, w.name, l.name, pg_catalog.count(*)::integer
	  from public.mail_messages m
	  join masques k on k.workspace_id = m.workspace_id
	                and k.thread_key = app.cle_fil(m.references_ids, m.rfc822_message_id)
	 cross join lateral pg_catalog.unnest(k.hidden_label_ids) x(id)
	  join public.mail_labels l on l.id = x.id
	  -- Le nom de l'espace : la palette nomme celui d'une pastille qui n'est pas de l'espace courant (§31.13.6).
	  join public.workspaces w on w.id = l.workspace_id
	 where (
				setweight(to_tsvector('app.francais_sans_accent', coalesce(m.subject, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent',
					coalesce(m.from_name, '') || ' ' || coalesce(m.from_address, '')), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(m.body_text, '')), 'C')
		   ) @@ v_requete
	 group by l.id, l.workspace_id, w.name, l.name
	 order by l.name collate "fr-FR-x-icu", l.id;
end;
$function$;
revoke all on function public.search_hidden_mail_counts(text) from public, anon, authenticated, service_role;
grant execute on function public.search_hidden_mail_counts(text) to authenticated, service_role;
comment on function public.search_hidden_mail_counts(text) is 'CRM-159 §31.13.6 — pour chaque pastille cachée, les mails qui répondent au terme et que global_search a écartés parce que leur fil est masqué.';
CREATE FUNCTION public.global_search(p_term text, p_limit integer DEFAULT 20)
 RETURNS TABLE(kind text, id uuid, workspace_id uuid, title text, subtitle text, excerpt text, rank real)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare
	v_limite  integer;
	v_requete tsquery;
begin
	-- ------------------------------------------------------------------------------------
	-- 4.1 La borne — §6.6, et lignes *g* et *h* du §6.7
	-- ------------------------------------------------------------------------------------
	-- Bornée à 50 CÔTÉ SERVEUR, parce qu'un client peut demander ce qu'il veut. Une palette
	-- n'affiche pas cent lignes.
	v_limite := least(coalesce(p_limit, 0), 50);

	if v_limite <= 0 then
		return;
	end if;

	-- ------------------------------------------------------------------------------------
	-- 4.2 Le terme devient une requête — §6.2
	-- ------------------------------------------------------------------------------------
	-- `CRM-159` (docs/SPEC-mail-subsystem.md §31.13.6) : la découpe vit dans `app.search_query`, que
	-- `search_hidden_mail_counts` lit aussi — une copie pourrait diverger. Son comportement est inchangé.
	v_requete := app.search_query(p_term);
	if v_requete is null then
		return;
	end if;

	-- ------------------------------------------------------------------------------------
	-- 4.3 Les cinq familles — §4, §6.4
	-- ------------------------------------------------------------------------------------
	-- TOUTES LES JOINTURES DE CONTEXTE SONT EXTERNES, et le motif est celui de la décision 104
	-- de `CRM-012` : une jointure interne transformerait une politique de lecture absente sur la
	-- table de contexte en DISPARITION du résultat principal, c'est-à-dire un refus par
	-- accident. Le contexte manquant se dit par `null` ; la ligne, elle, reste.
	--
	-- `deleted_at is null` là où la colonne existe — ligne *i* du §6.7. Une affaire à la
	-- corbeille reste lisible par la RLS, c'est précisément ce qui permet de la restaurer
	-- (`CRM-077`) : l'exclure est une décision de la RECHERCHE, pas une conséquence de la
	-- sécurité. `contacts`, `organizations` et `mail_messages` ne portent pas la colonne.
	return query
	with valeurs as materialized (
		-- `CRM-112` T6 : les valeurs qui répondent, lues D'ABORD par l'index de `value_tsv`, une seule fois ; la politique
		-- de lecture des valeurs (semi-jointure, `0164`) ne s'applique qu'à elles. Une par affaire : le premier champ ACTIF
		-- dans l'ordre de la partie commune.
		select distinct on (v.card_id)
		       v.card_id, f.label as libelle, app.card_common_field_texte(f.type, f.options, v.value) as texte, v.value_tsv as tsv
		  from public.card_common_field_values v
		  join public.card_common_fields f on f.id = v.field_id and f.archived_at is null
		 where v.value_tsv @@ v_requete
		 order by v.card_id, f.position, f.label
	),
	-- `CRM-159` (§31.13.6) : les fils masqués, lus une fois ; aucune pastille n'est activée dans une recherche.
	masques as materialized (
		select t.workspace_id, t.thread_key from app.mail_hidden_threads() t
	),
	resultats as (

		-- 4.3.1 `affaire`
		select
			'card'::text                                          as kind,
			c.id                                                     as id,
			c.workspace_id                                           as workspace_id,
			c.title                                                  as title,
			lu.channels                                              as subtitle,
			-- `CRM-112` T6 : l'extrait nomme le champ de l'affaire qui répond ; nul quand l'affaire répond par elle-même.
			case when cv.libelle is not null then cv.libelle || ' : ' || coalesce(cv.texte, '') end as excerpt,
			ts_rank_cd(
				setweight(to_tsvector('app.francais_sans_accent', coalesce(c.title, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(lu.actions, '')), 'B') ||
				setweight(coalesce(cv.tsv, ''::tsvector), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(c.description, '')), 'C'),
				v_requete
			)                                                        as rank
		  from public.cards c
		  -- `CRM-111` T4.1 (décision 814) : l'affaire est nommée par TOUS ses rattachements lisibles, dans l'ordre des tracks
		  -- puis des channels — l'identifiant du rattachement départage le reste, et la webapp range de même
		  -- (`premierDansLOrdreDesTracks`) —, et cherchée dans toutes leurs prochaines actions. La fonction est
		  -- `security invoker` : la RLS de `card_placements` et de `channels` ne laisse ici que ce que l'appelant lit.
		  left join lateral (
			select string_agg(ch.name, ', ' order by t.position, t.name collate "fr-FR-x-icu", ch.position, ch.name collate "fr-FR-x-icu", pl.id) as channels,
			       string_agg(coalesce(pl.next_action, ''), ' ' order by t.position, t.name collate "fr-FR-x-icu", ch.position, ch.name collate "fr-FR-x-icu", pl.id) as actions
			  from public.card_placements pl
			  join public.channels ch on ch.id = pl.channel_id
			  left join public.tracks t on t.id = ch.track_id
			 where pl.card_id = c.id
		  ) lu on true
		  left join valeurs cv on cv.card_id = c.id
		 where c.deleted_at is null
		   and (
				(setweight(to_tsvector('app.francais_sans_accent', coalesce(c.title, '')), 'A') ||
				 setweight(to_tsvector('app.francais_sans_accent', coalesce(lu.actions, '')), 'B') ||
				 setweight(to_tsvector('app.francais_sans_accent', coalesce(c.description, '')), 'C')) @@ v_requete
				or cv.libelle is not null
		   )

		union all

		-- 4.3.2 `contact`
		select
			'contact'::text,
			ct.id,
			ct.workspace_id,
			ct.full_name,
			coalesce(o.name, ct.email),
			null::text,
			ts_rank_cd(
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.full_name, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.email, '')), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.role_title, '')), 'C'),
				v_requete
			)
		  from public.contacts ct
		  left join public.organizations o on o.id = ct.organization_id
		 where (
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.full_name, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.email, '')), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(ct.role_title, '')), 'C')
		   ) @@ v_requete

		union all

		-- 4.3.3 `organisation`
		select
			'organization'::text,
			o.id,
			o.workspace_id,
			o.name,
			o.domain,
			null::text,
			ts_rank_cd(
				setweight(to_tsvector('app.francais_sans_accent', coalesce(o.name, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(o.domain, '')), 'B'),
				v_requete
			)
		  from public.organizations o
		 where (
				setweight(to_tsvector('app.francais_sans_accent', coalesce(o.name, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(o.domain, '')), 'B')
		   ) @@ v_requete

		union all

		-- 4.3.4 `commentaire`
		-- L'extrait est REPLIÉ sur une ligne : mesuré (§2 M11), `ts_headline` rend un corps
		-- court EN ENTIER, retours à la ligne compris, et une palette n'affiche qu'une ligne.
		-- `StartSel` et `StopSel` VIDES : la donnée rendue est du texte pur, sans balise à
		-- échapper côté client.
		select
			'comment'::text,
			cc.id,
			cc.workspace_id,
			c2.title,
			p.full_name,
			btrim(regexp_replace(
				ts_headline(
					'app.francais_sans_accent',
					coalesce(cc.body, ''),
					v_requete,
					'StartSel="", StopSel="", MaxWords=18, MinWords=6, ShortWord=2, MaxFragments=1, FragmentDelimiter=" … "'
				),
				'\s+', ' ', 'g'
			)),
			ts_rank_cd(
				setweight(to_tsvector('app.francais_sans_accent', coalesce(cc.body, '')), 'C'),
				v_requete
			)
		  from public.card_comments cc
		  left join public.cards c2 on c2.id = cc.card_id
		  left join public.profiles p on p.id = cc.author_id
		 where cc.deleted_at is null
		   -- UN COMMENTAIRE D'AFFAIRE MISE À LA CORBEILLE SORT AUSSI (§6.7, ligne *i*), et le
		   -- besoin a été trouvé par une assertion de la suite pgTAP, pas supposé : `card_comments`
		   -- porte son propre `deleted_at`, que mettre l'affaire à la corbeille ne touche pas. Sans
		   -- cette clause, la palette de la tranche 2 offrirait une destination morte — ce que le
		   -- §5.10 du design system interdit.
		   --
		   -- `not exists` et non une condition sur la jointure externe : si l'affaire n'est PAS
		   -- lisible, la sous-requête ne la voit pas non plus et le commentaire reste — le contexte
		   -- manquant se dit par `null`, il ne fait pas disparaître la ligne (§6.4). En pratique le
		   -- cas ne se produit pas, `card_comments_lecture` exigeant déjà de lire l'affaire.
		   and not exists (
				select 1
				  from public.cards cx
				 where cx.id = cc.card_id
				   and cx.deleted_at is not null
		   )
		   and (
				setweight(to_tsvector('app.francais_sans_accent', coalesce(cc.body, '')), 'C')
		   ) @@ v_requete

		union all

		-- 4.3.5 `message`
		select
			'message'::text,
			m.id,
			m.workspace_id,
			m.subject,
			coalesce(nullif(m.from_name, ''), m.from_address),
			btrim(regexp_replace(
				ts_headline(
					'app.francais_sans_accent',
					coalesce(m.body_text, ''),
					v_requete,
					'StartSel="", StopSel="", MaxWords=18, MinWords=6, ShortWord=2, MaxFragments=1, FragmentDelimiter=" … "'
				),
				'\s+', ' ', 'g'
			)),
			ts_rank_cd(
				setweight(to_tsvector('app.francais_sans_accent', coalesce(m.subject, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent',
					coalesce(m.from_name, '') || ' ' || coalesce(m.from_address, '')), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(m.body_text, '')), 'C'),
				v_requete
			)
		  from public.mail_messages m
		 where (
				setweight(to_tsvector('app.francais_sans_accent', coalesce(m.subject, '')), 'A') ||
				setweight(to_tsvector('app.francais_sans_accent',
					coalesce(m.from_name, '') || ' ' || coalesce(m.from_address, '')), 'B') ||
				setweight(to_tsvector('app.francais_sans_accent', coalesce(m.body_text, '')), 'C')
		   ) @@ v_requete
		   -- `CRM-159` : un mail dont le fil est masqué ne sort pas ; `search_hidden_mail_counts` le compte.
		   and not exists (
				select 1 from masques k
				 where k.workspace_id = m.workspace_id
				   and k.thread_key = app.cle_fil(m.references_ids, m.rfc822_message_id))
	)
	select r.kind, r.id, r.workspace_id, r.title, r.subtitle, r.excerpt, r.rank
	  from resultats r
	-- L'ORDRE PORTE TROIS CRITÈRES, ET LES DEUX DERNIERS NE SONT PAS DÉCORATIFS (§6.6) : sans
	-- eux, deux lignes de rang égal — cas courant d'un terme trouvé une seule fois dans deux
	-- titres — s'ordonneraient au gré du plan d'exécution, et la palette changerait d'ordre
	-- d'une frappe à l'autre. `collate "fr-FR-x-icu"` plutôt que l'ordre binaire : « Émile » se
	-- rangerait après « Emma » avec le second.
	 order by r.rank desc, r.title collate "fr-FR-x-icu", r.id
	 limit v_limite;
end;
$function$;
revoke all on function public.global_search(text,integer) from public, anon, authenticated, service_role;
grant execute on function public.global_search(text,integer) to authenticated, service_role;
comment on function public.global_search(text,integer) is 'CRM-065 tranche 1 — docs/SPEC-recherche.md §6. La recherche transverse sur cinq familles : affaire, contact, organisation, commentaire, message. SECURITY INVOKER obligatoire : la RLS de chaque table décide seule, et le refus est ZÉRO LIGNE, jamais une erreur. Le terme est découpé sur tout ce qui n''est pas alphanumérique, chaque fragment reçoit « :* » et les fragments sont joints par « & » — donc préfixe et conjonction. Bornée à 50 lignes côté serveur. N''ouvre aucune politique et n''accorde aucun privilège de table.';
CREATE FUNCTION public.is_actual_writable(line card_costs)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
	select app.can_write_card(line.card_id);
$function$;
revoke all on function public.is_actual_writable(card_costs) from public, anon, authenticated, service_role;
grant execute on function public.is_actual_writable(card_costs) to anon, authenticated, service_role;
comment on function public.is_actual_writable(card_costs) is 'CRM-086 — docs/SPEC-costs.md §4.8.1, docs/SCHEMA.md §9 bis.8. Colonne CALCULÉE au sens de PostgREST : le droit d''écriture effectif de la ligne, rendu par la base pour que l''onglet « À saisir » puisse rendre une ligne non écrivable en lecture seule AVEC SON MOTIF plutôt que de la refuser après coup. SECURITY INVOKER obligatoire : en DEFINER, elle rendrait « true » à tout le monde.';
CREATE FUNCTION public.render_email_template(p_template_id uuid, p_card_id uuid, p_contact_id uuid DEFAULT NULL::uuid, p_identity_id uuid DEFAULT NULL::uuid, p_placement_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(subject text, body_text text, null_variables text[])
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	with modele as (
		select m.subject, m.body_text
		  from public.mail_templates m
		 where m.id = p_template_id
	),
	affaire as (
		-- LES JOINTURES SONT INTERNES POUR LE CHANNEL ET L'ÉTAPE, ET EXTERNES POUR LE RESTE. Le
		-- channel et l'étape d'une card sont `not null` en base, et une card lisible dont le
		-- channel ne le serait pas rendrait un rendu amputé sans le dire. La RLS des deux tables
		-- dérive du même droit de lecture que celle de `cards`, si bien qu'une jointure interne
		-- ne retranche rien en pratique — et là où elle retrancherait, l'absence de ligne est
		-- préférable à un rendu partiel silencieux.
		select c.title,
		       pl.amount,
		       c.currency,
		       pl.next_action,
		       pl.next_action_at,
		       coalesce(ws.label_override, cat.label) as etape,
		       ch.name                                as channel,
		       -- INC-216 (décision 996) : le fuseau de l'ESPACE de l'affaire. `left join` + repli sur le défaut du produit : une
		       -- espace que la RLS masquerait ne doit pas faire disparaître l'affaire d'un rendu qui, sinon, la lit.
		       coalesce(sp.timezone, 'Europe/Paris') as fuseau
		  from public.cards c
		  left join public.workspaces sp on sp.id = c.workspace_id
		-- `CRM-111` T6.2 (§15.2) : le rattachement DÉSIGNÉ, s'il appartient à l'affaire et que l'appelant
		-- le lit ; à défaut de désignation, le plus ancien lisible. Un rattachement d'une autre affaire,
		-- inconnu ou masqué ne trouve aucune ligne : la jointure interne rend ZÉRO LIGNE, comme une
		-- affaire illisible (§8.3).
		  join lateral (select pl.channel_id, pl.current_step_id, pl.amount, pl.next_action, pl.next_action_at
		                  from public.card_placements pl
		                 where pl.card_id = c.id
		                   and (p_placement_id is null or pl.id = p_placement_id)
		                 order by pl.created_at, pl.id
		                 limit 1) pl on true
		  join public.channels             ch  on ch.id  = pl.channel_id
		  join public.workflow_steps       ws  on ws.id  = pl.current_step_id
		  join public.workflow_nodes_catalog cat on cat.id = ws.node_id
		 where c.id = p_card_id
	),
	personne as (
		select ct.full_name, ct.email, o.name as organisation
		  from public.contacts ct
		  left join public.organizations o on o.id = ct.organization_id
		 where ct.id = p_contact_id
	),
	expediteur as (
		select i.from_name, i.from_address
		  from public.mail_outbound_identities i
		 where i.id = p_identity_id
	),
	-- LA CARTE DES VALEURS EST LA SOURCE UNIQUE DES DEUX RÉSULTATS : la substitution la lit, et
	-- l'inventaire des trous nuls la lit aussi. En construire deux garantirait qu'un jour l'une
	-- dise « vide » là où l'autre dit « rempli ».
	--
	-- `jsonb_build_object` conserve les valeurs NULLES, que `->>` rend alors nulles : c'est ce qui
	-- permet de distinguer « la variable existe et vaut null » de « la variable n'existe pas », et
	-- les DEUX rendent la chaîne vide à la substitution (§8.4).
	valeurs as (
		select jsonb_build_object(
			'card.title',           a.title,
			'card.amount',          to_char(a.amount, 'FM999999999990.00'),
			'card.currency',        a.currency,
			'card.next_action',     a.next_action,
			'card.next_action_at',  to_char(a.next_action_at at time zone a.fuseau, 'DD/MM/YYYY HH24:MI'),
			'card.step',            a.etape,
			'card.channel',         a.channel,
			'contact.full_name',    p.full_name,
			'contact.email',        p.email,
			'contact.organization', p.organisation,
			'identity.from_name',   e.from_name,
			'identity.from_address', e.from_address
		)
		-- `CRM-112` T5 : une entrée par champ ACTIF de l'espace de l'affaire, mise en forme selon le type ; un champ vide
		-- vaut `null`, que la substitution rend vide et que `variables_nulles` nomme (§8.4).
		|| coalesce((
			select pg_catalog.jsonb_object_agg('card.field.' || f.key, app.card_common_field_texte(f.type, f.options, v.value, a.fuseau))
			  from public.cards c
			  join public.card_common_fields f on f.workspace_id = c.workspace_id and f.archived_at is null
			  left join public.card_common_field_values v on v.card_id = c.id and v.field_id = f.id
			 where c.id = p_card_id
		), '{}'::jsonb) as carte
		  from affaire a
		  left join personne   p on true
		  left join expediteur e on true
	)
	select
		app.mail_template_substituer(m.subject,   v.carte) as subject,
		app.mail_template_substituer(m.body_text, v.carte) as body_text,
		-- L'INVENTAIRE DES TROUS NULS — trié, dédoublonné, et BORNÉ AUX VARIABLES QUE LE MODÈLE
		-- EMPLOIE RÉELLEMENT (§8.4). Une variable que le modèle n'emploie pas n'est pas un trou :
		-- l'y faire figurer donnerait à lire une liste d'absences sans objet, et la sous-tranche 2b
		-- afficherait un avertissement pour un texte qui n'en porte pas la trace.
		--
		-- Les trous du modèle sont relus par le MÊME motif que la substitution : un nom qui ne
		-- serait pas découpé pareillement ici ferait mentir l'inventaire sur le texte rendu.
		coalesce(
			(
				select array_agg(distinct nom order by nom)
				  from (
					select btrim(trou[1]) as nom
					  from regexp_matches(m.subject || ' ' || m.body_text,
					                      '\{\{([^{}]*)\}\}', 'g') as trou
				  ) as trous
				 where v.carte ->> nom is null
			),
			array[]::text[]
		) as null_variables
	  from modele m
	 cross join valeurs v;
$function$;
revoke all on function public.render_email_template(uuid,uuid,uuid,uuid,uuid) from public, anon, authenticated, service_role;
grant execute on function public.render_email_template(uuid,uuid,uuid,uuid,uuid) to authenticated, service_role;
comment on function public.render_email_template(uuid,uuid,uuid,uuid,uuid) is 'CRM-063, CRM-111 T6.2 — docs/SPEC-modeles-emails.md §8.3, §15.2. Rend l''objet et le corps d''un modèle appliqués à une affaire et à l''un de ses rattachements (le plus ancien lisible à défaut), avec l''inventaire des trous dont la source est nulle. SECURITY INVOKER : un objet non lisible rend ZÉRO LIGNE, jamais une erreur.';
CREATE FUNCTION public.card_profitability(p_from date DEFAULT NULL::date, p_to date DEFAULT NULL::date, p_card uuid DEFAULT NULL::uuid)
 RETURNS TABLE(workspace_id uuid, track_id uuid, channel_id uuid, card_id uuid, node_kind text, is_archived boolean, currency text, planned_revenues numeric, actual_revenues numeric, revenue_lines integer, revenue_lines_without_actual integer, planned_costs numeric, actual_costs numeric, cost_lines integer, cost_lines_without_actual integer, staff_cost numeric, minutes bigint, unvalued_minutes bigint, shared boolean)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
#variable_conflict use_column
declare
	espace_carte uuid;
begin
	if not exists (select 1 from public.workspaces w where app.is_workspace_admin(w.id)) then
		raise exception 'rentabilite_reservee' using errcode = '42501',
			detail = 'La rentabilité soustrait le coût de toute l''équipe : elle est réservée aux administrateurs de l''espace.';
	end if;
	if p_card is not null then
		select c.workspace_id into espace_carte
		  from public.cards c where c.id = p_card and c.deleted_at is null;
		-- Une affaire qu'il ne lit pas rend zéro ligne ; une affaire qu'il lit sans administrer son espace est refusée.
		if espace_carte is not null and not app.is_workspace_admin(espace_carte) then
			raise exception 'rentabilite_reservee' using errcode = '42501',
				detail = 'La rentabilité soustrait le coût de toute l''équipe : elle est réservée aux administrateurs de l''espace.';
		end if;
	end if;

	return query
	-- `CRM-111` T5.1 (docs/SPEC-rattachements.md §6, décision 643) : une ligne par RATTACHEMENT lisible — son chemin, son
	-- état, son archivage —, `shared` vrai quand l'affaire en a plusieurs. Les sommes de l'affaire se calculent une fois,
	-- sur `cartes`, puis se rappellent sur chacune de ses lignes : la jointure par rattachement ne les multiplie jamais.
	with affaires as (
		select c.id, c.workspace_id, ch.track_id, pl.channel_id, n.kind, pl.archived_at is not null as is_archived, c.currency,
		       count(*) over (partition by c.id) > 1 as partagee
		  from public.cards c
		  join public.card_placements pl on pl.card_id = c.id
		  join public.channels ch on ch.id = pl.channel_id
		  join public.workflow_steps s on s.id = pl.current_step_id
		  join public.workflow_nodes_catalog n on n.id = s.node_id
		 where c.deleted_at is null
		   and app.is_workspace_admin(c.workspace_id)
		   and (p_card is null or c.id = p_card)
	),
	cartes as (
		select distinct a.id, a.currency from affaires a
	),
	recettes as (
		select r.card_id, a.currency,
		       sum(r.estimated_amount) as prevu,
		       count(*)::integer as lignes,
		       count(*) filter (where r.settled_at is null and r.actual_amount is null)::integer as sans_reel,
		       bool_or(r.settled_at is not null
		               and not exists (select 1 from public.card_revenue_actuals x where x.card_revenue_id = r.id)) as soldee_a_zero,
		       sum((select sum(x.amount) from public.card_revenue_actuals x
		             where x.card_revenue_id = r.id
		               and (p_from is null or x.received_on >= p_from)
		               and (p_to is null or x.received_on <= p_to))) as reel_periode
		  from public.card_revenues r
		  join cartes a on a.id = r.card_id
		 group by r.card_id, a.currency
	),
	couts as (
		select k.card_id, b.currency,
		       sum(k.estimated_cost) as prevu,
		       count(*)::integer as lignes,
		       count(*) filter (where k.settled_at is null and k.actual_cost is null)::integer as sans_reel,
		       bool_or(k.settled_at is not null
		               and not exists (select 1 from public.card_cost_actuals x where x.card_cost_id = k.id)) as soldee_a_zero,
		       sum((select sum(x.amount) from public.card_cost_actuals x
		             where x.card_cost_id = k.id
		               and (p_from is null or x.spent_on >= p_from)
		               and (p_to is null or x.spent_on <= p_to))) as reel_periode
		  from public.card_costs k
		  join cartes a on a.id = k.card_id
		  join public.budgets b on b.id = k.budget_id
		 group by k.card_id, b.currency
	),
	-- Le temps NON VALORISÉ (devise nulle) se range sous la devise de l'affaire : il n'a pas de montant, seulement des
	-- minutes, et une ligne de devise nulle laisserait l'écran sans tableau où ranger l'affaire (§5, précision de T2).
	temps as (
		select t.card_id, coalesce(t.currency, a.currency) as currency,
		       sum(t.amount) as montant,
		       sum(t.minutes)::bigint as minutes,
		       coalesce(sum(t.minutes) filter (where t.amount is null), 0)::bigint as non_valorisees
		  -- `CRM-111` T4.1 : une saisie partagée paraît sous chaque rattachement lisible ; l'affaire n'en compte qu'UNE ligne
		  -- par personne et devise (§6 : le temps de l'affaire est compté une fois). La ventilation par rattachement est T5.
		  from (select distinct on (tv.profile_id, tv.card_id, tv.currency) tv.*
		          from public.valued_time(coalesce(p_from, '-infinity'::date), coalesce(p_to, 'infinity'::date),
		                                     null, null, p_card) tv
		         order by tv.profile_id, tv.card_id, tv.currency, tv.channel_id) t
		  join cartes a on a.id = t.card_id
		 group by t.card_id, coalesce(t.currency, a.currency)
	),
	cles as (
		select x.card_id, x.currency from recettes x
		union select x.card_id, x.currency from couts x
		union select x.card_id, x.currency from temps x
	)
	select a.workspace_id, a.track_id, a.channel_id, a.id, a.kind, a.is_archived, k.currency,
	       round(r.prevu, 2),
	       round(case when r.reel_periode is not null or r.soldee_a_zero then coalesce(r.reel_periode, 0) end, 2),
	       coalesce(r.lignes, 0),
	       coalesce(r.sans_reel, 0),
	       round(c.prevu, 2),
	       round(case when c.reel_periode is not null or c.soldee_a_zero then coalesce(c.reel_periode, 0) end, 2),
	       coalesce(c.lignes, 0),
	       coalesce(c.sans_reel, 0),
	       round(t.montant, 2),
	       coalesce(t.minutes, 0)::bigint,
	       coalesce(t.non_valorisees, 0)::bigint,
	       a.partagee
	  from cles k
	  join affaires a on a.id = k.card_id
	  left join recettes r on r.card_id = k.card_id and r.currency is not distinct from k.currency
	  left join couts c    on c.card_id = k.card_id and c.currency is not distinct from k.currency
	  left join temps t    on t.card_id = k.card_id and t.currency is not distinct from k.currency
	 order by a.track_id, a.channel_id, a.id, k.currency nulls last;
end;
$function$;
revoke all on function public.card_profitability(date,date,uuid) from public, anon, authenticated, service_role;
grant execute on function public.card_profitability(date,date,uuid) to authenticated, service_role;
comment on function public.card_profitability(date,date,uuid) is 'CRM-108 et CRM-111 T5.1 — docs/SPEC-recettes.md §5, docs/SPEC-rattachements.md §6. Une ligne par rattachement lisible × devise des affaires des espaces que l''appelant administre ; recettes, coûts et personnel de l''affaire rappelés sur chaque ligne, `shared` vrai quand elle a plusieurs rattachements lisibles : un total les compte une fois. Réservée aux administrateurs de l''espace (42501 rentabilite_reservee).';
CREATE FUNCTION public.reorder_sequence_steps(p_sequence_id uuid, p_steps uuid[])
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	v_attendus integer;
	v_nommes   integer;
	v_communs  integer;
	v_reposes  integer;
begin
	-- (a) Réordonner sans ordre n'a pas de sens. Un tableau vide reposerait ZÉRO position en
	--     rendant `0`, ce qui serait indiscernable d'un refus de politique — la seule issue que
	--     l'appelant ne doit jamais confondre avec autre chose (§13.3).
	if p_steps is null or cardinality(p_steps) = 0 then
		raise exception 'paliers_requis' using errcode = '23514';
	end if;

	-- (b) Un doublon laisserait un rang inoccupé et un palier non repositionné. La base
	--     l'accepterait — `unnest` rendrait deux lignes pour le même `id`, et l'`update` en
	--     retiendrait une — sans qu'aucune contrainte ne le voie : c'est donc ici, et nulle part
	--     ailleurs, que le refus doit tomber.
	if cardinality(p_steps) <> (select count(distinct u.id) from unnest(p_steps) as u(id)) then
		raise exception 'paliers_dupliques' using errcode = '23514';
	end if;

	-- (c) L'ordre doit être EXACTEMENT l'ensemble des paliers LISIBLES de la séquence. Un ordre
	--     partiel laisserait des positions hors de `1..n`, ou en collision avec celles qu'il n'a
	--     pas nommées.
	--
	--     LES DEUX COMPTES SONT PRIS SOUS LA RLS DE L'APPELANT, et c'est délibéré (§13.3) : pour
	--     un appelant à qui la séquence est cachée, `v_attendus` vaut 0, `v_communs` vaut 0, et le
	--     refus tombe en `paliers_incomplets` — jamais en révélant qu'une séquence existe. Une
	--     séquence INCONNUE produit exactement le même refus, pour la même raison.
	select count(*) into v_attendus
	  from public.mail_sequence_steps s
	 where s.sequence_id = p_sequence_id;

	select count(*) into v_communs
	  from public.mail_sequence_steps s
	 where s.sequence_id = p_sequence_id
	   and s.id = any (p_steps);

	v_nommes := cardinality(p_steps);

	if v_attendus <> v_nommes or v_communs <> v_nommes then
		raise exception 'paliers_incomplets' using errcode = '23514';
	end if;

	-- UNE SEULE INSTRUCTION, et c'est ce qui rend `set constraints` inutile (§13.2). `with
	-- ordinality` numérote le tableau dans l'ordre reçu, à partir de 1 : c'est exactement la
	-- définition d'une position (§11.4), et aucune arithmétique n'est écrite ici.
	--
	-- `sequence_id = p_sequence_id` est REPOSÉ dans le `where`, bien que le refus (c) l'ait déjà
	-- établi : la garde vit alors dans la MÊME instruction que l'écriture, et un palier d'une
	-- autre séquence ne pourrait pas être repositionné même si le refus (c) était un jour
	-- assoupli.
	update public.mail_sequence_steps s
	   set position = o.rang
	  from (
	         select u.id, u.ord::integer as rang
	           from unnest(p_steps) with ordinality as u(id, ord)
	       ) o
	 where s.id          = o.id
	   and s.sequence_id = p_sequence_id;

	get diagnostics v_reposes = row_count;
	return v_reposes;
end;
$function$;
revoke all on function public.reorder_sequence_steps(uuid,uuid[]) from public, anon, authenticated, service_role;
grant execute on function public.reorder_sequence_steps(uuid,uuid[]) to authenticated, service_role;
comment on function public.reorder_sequence_steps(uuid,uuid[]) is 'CRM-063 §13.3 — repose les positions des paliers d''une séquence dans l''ordre du tableau reçu, en UNE instruction. `security invoker` : la RLS de la migration 59 fait tout le tri, et un refus de politique rend 0 — jamais une erreur. TROIS refus : paliers_requis, paliers_dupliques, paliers_incomplets. AUCUN `set constraints` : la contrainte de position est `deferrable initially immediate`, donc vérifiée en fin d''instruction (§13.2).';
CREATE FUNCTION public.resume_orphaned_outbound_emails(p_threshold_minutes integer DEFAULT 10)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_reprises integer;
begin
	update public.mail_outbox
	   set status = 'queued',
	       attempts = attempts + 1,
	       next_attempt_at = now(),
	       last_error = 'worker_interrompu'
	 where status = 'sending'
	   and coalesce(reserved_at, updated_at) < now() - make_interval(mins => greatest(p_threshold_minutes, 1));

	get diagnostics v_reprises = row_count;
	return v_reprises;
end;
$function$;
revoke all on function public.resume_orphaned_outbound_emails(integer) from public, anon, authenticated, service_role;
grant execute on function public.resume_orphaned_outbound_emails(integer) to service_role;
comment on function public.resume_orphaned_outbound_emails(integer) is 'CRM-059 §20.4 — un envoi `sending` abandonné par un worker mort repasse `queued`. Le seuil est généreux : reprendre trop tôt enverrait le message deux fois.';
CREATE FUNCTION public.reschedule_outbound_email(p_outbox_id uuid, p_code text, p_delay_seconds integer)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_tentatives integer;
begin
	if p_delay_seconds is null or p_delay_seconds <= 0 then
		-- UN DÉLAI NUL N'EST PAS UNE REPROGRAMMATION : ce serait une boucle de scrutation déguisée,
		-- qui harcèlerait le serveur en panne au lieu de lui laisser le temps de revenir.
		raise exception 'delai_invalide' using errcode = '23514';
	end if;

	update public.mail_outbox
	   set status = 'queued',
	       attempts = attempts + 1,
	       next_attempt_at = now() + make_interval(secs => p_delay_seconds),
	       -- LE CODE, JAMAIS LE TEXTE DU SERVEUR (§13.7), et il est conservé même en cas de succès
	       -- ultérieur : l'exploitant doit pouvoir lire qu'un envoi a d'abord échoué.
	       last_error = left(regexp_replace(coalesce(p_code, 'unknown'), '[^a-z_]', '', 'g'), 64)
	 where id = p_outbox_id
	   -- SEUL UN ENVOI EN COURS SE REPROGRAMME : reprogrammer un `sent` le renverrait.
	   and status in ('queued', 'sending')
	returning attempts into v_tentatives;

	if v_tentatives is null then
		perform app.raise_http_error(409, 'outbox_not_reschedulable');
	end if;
	return v_tentatives;
end;
$function$;
revoke all on function public.reschedule_outbound_email(uuid,text,integer) from public, anon, authenticated, service_role;
grant execute on function public.reschedule_outbound_email(uuid,text,integer) to service_role;
comment on function public.reschedule_outbound_email(uuid,text,integer) is 'CRM-059 §20.3 — remet un envoi en file après une PANNE, avec son délai et sa tentative comptée. La décision de rejouer appartient au service : une panne se rejoue, un refus non.';
CREATE FUNCTION public.claim_outbound_emails(p_limit integer DEFAULT 10)
 RETURNS TABLE(outbox_id uuid, card_id uuid, identity_id uuid, from_address text, reply_to text, to_addrs text[], cc_addrs text[], subject text, body_text text, in_reply_to text, references_ids text[], smtp_host text, smtp_port integer, smtp_security text, smtp_username text, attempts integer, bcc_addrs text[], attachments jsonb)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_ligne record;
begin
	for v_ligne in
		select o.*, i.daily_quota
		  from public.mail_outbox o
		  join public.mail_outbound_identities i on i.id = o.identity_id
		 where o.status = 'queued'
		   and o.next_attempt_at <= now()
		 order by o.created_at
		 limit greatest(p_limit, 0)
		 for update of o skip locked
	loop
		if v_ligne.daily_quota is not null
			and app.envois_du_jour(v_ligne.identity_id) > v_ligne.daily_quota then
			-- INC-354 : `attempts` désigne aussi la colonne rendue par la fonction (`0133`) ; qualifiée, la mise à jour
			-- n'est plus ambiguë, et un quota dépassé ne fait plus échouer la passe entière.
			update public.mail_outbox o
			   set status = 'failed', last_error = 'quota_exceeded', attempts = o.attempts + 1
			 where o.id = v_ligne.id;
			continue;
		end if;

		update public.mail_outbox
		   set status = 'sending', reserved_at = now()
		 where id = v_ligne.id;

		return query
		select v_ligne.id,
		       v_ligne.card_id,
		       v_ligne.identity_id,
		       i.from_address,
		       -- `CRM-069` : un digest n'a pas d'affaire, donc pas de `Reply-To`.
		       case when c.id is null then null else c.email_local_part || '@' || w.inbound_domain end,
		       v_ligne.to_addrs,
		       v_ligne.cc_addrs,
		       v_ligne.subject,
		       v_ligne.body_text,
		       parent.rfc822_message_id,
		       -- LA CHAÎNE COMPLÈTE, DANS L'ORDRE : les références du parent PUIS son propre identifiant (§19.3).
		       coalesce(parent.references_ids, array[]::text[])
		         || coalesce(array[parent.rfc822_message_id], array[]::text[]),
		       i.smtp_host,
		       i.smtp_port,
		       i.smtp_security,
		       i.smtp_username,
		       v_ligne.attempts,
		       v_ligne.bcc_addrs,
		       v_ligne.attachments
		  from public.mail_outbound_identities i
		  left join public.cards c on c.id = v_ligne.card_id
		  left join public.workspaces w on w.id = c.workspace_id
		  left join public.mail_messages parent on parent.id = v_ligne.in_reply_to_message_id
		 where i.id = v_ligne.identity_id;
	end loop;
end;
$function$;
revoke all on function public.claim_outbound_emails(integer) from public, anon, authenticated, service_role;
grant execute on function public.claim_outbound_emails(integer) to service_role;
comment on function public.claim_outbound_emails(integer) is 'CRM-058 §19.5, révisée par CRM-058 tranche 2 §19 bis.4 — réserve les envois dus pour le worker et rend tout ce qu''il compose, copie cachée et pièces comprises. Réservée à `service_role`.';
CREATE FUNCTION public.inbox_tree(p_workspace_id uuid, p_only_me boolean DEFAULT false)
 RETURNS TABLE(track_id uuid, track_name text, channel_id uuid, channel_name text, card_id uuid, card_title text, message_count bigint, unread_count bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
begin
	if p_workspace_id is null then
		raise exception 'workspace_required' using errcode = '22023';
	end if;
	-- `CRM-111` T6.1 (décision 657) : une affaire partagée n'a qu'un dossier ; le track et le channel d'une ligne
	-- d'affaire sont nuls. La ligne des NON CLASSÉS vient toujours en premier, et existe même à zéro (§18.3).
	-- `CRM-139` : `p_only_me` ne compte que ce qui concerne l'appelant. `CRM-159` (§31.13.3) : les fils masqués n'y
	-- sont pas. `CRM-161` (§35.2) : un seul espace.
	return query
	with masques as materialized (
		select t.workspace_id, t.thread_key from app.mail_hidden_threads() t where t.workspace_id = p_workspace_id
	),
	visibles as (
		select m.id
		  from public.mail_messages m
		 where m.workspace_id = p_workspace_id
		   and (not coalesce(p_only_me, false) or public.concerns_me(m))
		   and not exists (
				select 1 from masques k
				 where k.workspace_id = m.workspace_id
				   and k.thread_key = app.cle_fil(m.references_ids, m.rfc822_message_id))
	)
	select x.track_id, x.track_name, x.channel_id, x.channel_name, x.card_id, x.card_title, x.message_count, x.unread_count
	  from (
		select null::uuid as track_id, null::text as track_name, null::uuid as channel_id, null::text as channel_name,
		       null::uuid as card_id, null::text as card_title, count(*) as message_count,
		       count(*) filter (where not public.is_read(m)) as unread_count
		  from public.mail_messages m
		 where m.card_id is null
		   and m.id in (select v.id from visibles v)
		union all
		select null::uuid, null::text, null::uuid, null::text, c.id, c.title, count(*),
		       count(*) filter (where not public.is_read(m))
		  from public.mail_messages m
		  join public.cards c on c.id = m.card_id
		 where m.id in (select v.id from visibles v)
		 group by c.id, c.title
	  ) x
	 order by x.card_id is not null, x.card_title collate "fr-FR-x-icu", x.card_id;
end;
$function$;
revoke all on function public.inbox_tree(uuid,boolean) from public, anon, authenticated, service_role;
grant execute on function public.inbox_tree(uuid,boolean) to authenticated, service_role;
comment on function public.inbox_tree(uuid,boolean) is 'CRM-161 §35.2 — les dossiers de l''inbox d''UN espace (obligatoire) et leurs compteurs : « Non classés » d''abord, même à zéro, puis une ligne par affaire ; fils masqués exclus ; « Seulement moi » par concerns_me.';

-- 2.2 les huit fonctions qui les appellent, reprises au corps (create or replace : nom, droits et commentaire conservés)
CREATE OR REPLACE FUNCTION app.digest_corps(p_profile uuid, p_workspace uuid, p_maintenant timestamp with time zone)
 RETURNS TABLE(sujet text, corps text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_jour      date := (p_maintenant at time zone 'Europe/Paris')::date;
	v_debut     timestamptz := (v_jour::timestamp at time zone 'Europe/Paris');
	v_fin       timestamptz := ((v_jour + 1)::timestamp at time zone 'Europe/Paris');
	v_espace    text;
	v_retard    text[];
	v_jourdhui  text[];
	v_mentions  text[];
	v_figees    text[];
	v_actions   integer;
	v_n_mention integer;
	v_lignes    text[] := array[]::text[];
begin
	select w.name into v_espace from public.workspaces w where w.id = p_workspace;

	with actions as (
		select c.id, c.title, p.next_action, p.next_action_at, t.slug as track, ch.slug as channel
		  from public.card_placements p
		  join public.cards c on c.id = p.card_id
		  join public.channels ch on ch.id = p.channel_id
		  join public.tracks t on t.id = ch.track_id
		 where c.workspace_id = p_workspace
		   and p.owner_id = p_profile
		   and p.archived_at is null and c.deleted_at is null
		   and (p.snoozed_until is null or p.snoozed_until <= p_maintenant)
		   and p.next_action_at is not null and p.next_action_at < v_fin
		   and app.can_read_card_pour(c.id, p_profile)
	)
	select array_agg(format('- %s — %s%s{site}/tracks/%s/%s/cards/%s', a.title,
	                        coalesce(a.next_action || ' — ', ''), E'\n  ', a.track, a.channel, a.id)
	                 order by a.next_action_at) filter (where a.next_action_at < v_debut),
	       array_agg(format('- %s — %s%s{site}/tracks/%s/%s/cards/%s', a.title,
	                        coalesce(a.next_action || ' — ', ''), E'\n  ', a.track, a.channel, a.id)
	                 order by a.next_action_at) filter (where a.next_action_at >= v_debut),
	       count(*)
	  into v_retard, v_jourdhui, v_actions
	  from actions a;

	-- `INC-361` (décision 1000) : les mentions d'AFFAIRES (par `subject_card_id`) et celles du fil d'une ORGANISATION (par
	-- `subject_organization_id`, jamais posé avec l'autre), mêlées dans l'ordre de leur création. Chaque ligne est filtrée par le
	-- droit de lecture de la personne, lu ici, à l'instant du digest.
	with mentions as (
		select n.created_at,
		       format('- %s%s{site}/tracks/%s/%s/cards/%s', c.title, E'\n  ', t.slug, ch.slug, c.id) as ligne
		  from public.notifications n
		  join public.cards c on c.id = n.subject_card_id
		  join lateral (select p.channel_id from public.card_placements p where p.card_id = c.id
		                 order by p.created_at, p.id limit 1) r on true
		  join public.channels ch on ch.id = r.channel_id
		  join public.tracks t on t.id = ch.track_id
		 where n.recipient_id = p_profile and n.workspace_id = p_workspace and n.read_at is null
		   and c.deleted_at is null
		   and app.can_read_card_pour(c.id, p_profile)
		union all
		-- La fiche de l'organisation est une page globale : son adresse n'a pas de slug d'espace (`CRM-161`). L'ancre du
		-- commentaire est celle de la cloche ; sans identifiant de commentaire dans la charge utile, la fiche seule.
		select n.created_at,
		       format('- %s (organisation)%s{site}/contacts/organisations/%s%s', o.name, E'\n  ', o.id,
		              case when n.payload ->> 'comment_id' is not null then '#commentaire-' || (n.payload ->> 'comment_id') else '' end)
		  from public.notifications n
		  join public.organizations o on o.id = n.subject_organization_id
		 where n.recipient_id = p_profile and n.workspace_id = p_workspace and n.read_at is null
		   and app.can_read_organization_for(o.id, p_profile)
	)
	select array_agg(m.ligne order by m.created_at), count(*)
	  into v_mentions, v_n_mention
	  from mentions m;

	select array_agg(format('- %s — %s jours dans l''étape, seuil %s%s{site}/tracks/%s/%s/cards/%s', f.title,
	                        f.days_in_step, f.threshold_days, E'\n  ', t.slug, ch.slug, f.card_id)
	                 order by f.days_overdue desc)
	  into v_figees
	  from public.stale_cards() f
	  join public.channels ch on ch.id = f.channel_id
	  join public.tracks t on t.id = ch.track_id
	 where f.workspace_id = p_workspace and f.owner_id = p_profile
	   and app.can_read_card_pour(f.card_id, p_profile);

	if coalesce(v_actions, 0) = 0 and coalesce(v_n_mention, 0) = 0 and v_figees is null then
		return;
	end if;

	v_lignes := v_lignes || format('Bonjour,%sVoici ce qui vous attend aujourd''hui dans %s.', E'\n\n', v_espace);
	if v_retard is not null then
		v_lignes := v_lignes || (E'\nEn retard\n' || array_to_string(v_retard, E'\n'));
	end if;
	if v_jourdhui is not null then
		v_lignes := v_lignes || (E'\nAujourd''hui\n' || array_to_string(v_jourdhui, E'\n'));
	end if;
	if v_mentions is not null then
		v_lignes := v_lignes || (E'\nOn vous a mentionné\n' || array_to_string(v_mentions, E'\n'));
	end if;
	if v_figees is not null then
		v_lignes := v_lignes || (E'\nAffaires figées\n' || array_to_string(v_figees, E'\n'));
	end if;
	-- `::text` : sans lui, un littéral concaténé à un `text[]` est lu comme un littéral de tableau (mesuré : `22P02`).
	v_lignes := v_lignes || (E'\nVous recevez ce récapitulatif parce que vous l''avez demandé dans Réglages ▸ Notifications. '
	                         'Décochez la case pour ne plus le recevoir.')::text;

	sujet := format('Votre journée dans %s — %s action(s), %s mention(s)', v_espace, coalesce(v_actions, 0),
	                coalesce(v_n_mention, 0));
	corps := array_to_string(v_lignes, E'\n');
	return next;
end;
$function$;
CREATE OR REPLACE FUNCTION app.executer_sequences_relance()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_inscription record;
	v_palier      record;
	v_rendu       record;
	v_identite    public.mail_outbound_identities%rowtype;
	v_mises       integer := 0;
	v_dernier     integer;
	v_job_id      bigint;
begin
	-- --- 1 Fermer ce que l'affaire a rendu inéligible — motif `card_ineligible` ---------------
	-- UN SEUL PRÉDICAT COUVRE QUATRE INTERRUPTIONS (§12.7), et aucun n'est réécrit ici : le
	-- déplacement d'étape repose `entered_step_at` (migration 12), et le sommeil, l'archivage et
	-- la corbeille sont les trois exclusions du §2.4 de `docs/SPEC-relances.md`.
	--
	-- La fonction est APPELÉE, jamais recopiée (§9.2). MESURÉ le 2026-08-24 pour `CRM-062` :
	-- `postgres` porte `rolbypassrls`, donc `stale_cards()` — `SECURITY INVOKER` — lui rend
	-- l'ensemble GLOBAL, là où elle rend à chaque client ses seules affaires.
	--
	-- `CRM-111` T2.3.5 : le figement se juge sur le RATTACHEMENT inscrit, sa ligne de `stale_cards()` — une par
	-- rattachement (docs/SPEC-rattachements.md §6, §7). Un rattachement qui avance ferme sa cadence, même si un autre
	-- rattachement de la même affaire reste figé.
	update public.card_sequence_enrollments e
	   set status        = 'closed',
	       closed_reason = 'card_ineligible',
	       closed_at     = now()
	 where e.status = 'active'
	   and not exists (select 1 from public.stale_cards() f
	                     join public.card_placements pl on pl.id = e.placement_id
	                    where f.card_id = pl.card_id and f.channel_id = pl.channel_id);

	-- --- 2 Fermer ce qu'une réponse a terminé — motif `reply` ----------------------------------
	-- L'ANCRE EST `created_at` ET NON `sent_at`, ET C'EST UNE MESURE QUI L'IMPOSE (§12.1) :
	-- `sent_at` est NULLE sur les quatre messages du seed. C'est la date que l'en-tête DÉCLARE, et
	-- rien n'oblige un correspondant à la renseigner ni à la renseigner juste. `created_at` est
	-- l'instant où le produit a VU le message.
	--
	-- LA BORNE EST `armed_at` ET NON `last_sent_at` (§12.6) : un message arrivé entre l'armement et
	-- le premier palier est une réponse à la conversation, même si aucune relance n'est encore
	-- partie. Prendre `last_sent_at` laisserait partir un premier palier chez quelqu'un qui avait
	-- déjà répondu.
	--
	-- AUCUN TRIGGER SUR `mail_messages` : la détection est LUE au passage, comme l'idempotence de
	-- `CRM-062` est lue et non stockée. Un trigger ferait de l'ingestion IMAP — chemin chaud tenu
	-- par `mail-sync` — le porteur d'une règle de relance.
	update public.card_sequence_enrollments e
	   set status        = 'closed',
	       closed_reason = 'reply',
	       closed_at     = now()
	 where e.status = 'active'
	   and exists (
	       select 1
	         from public.mail_messages m
	        where m.card_id    = e.card_id
	          and m.direction  = 'inbound'
	          and m.created_at > e.armed_at
	   );

	-- --- 3 Mettre en file le palier dû, UN SEUL par passage — §12.5 ----------------------------
	for v_inscription in
		select e.*
		  from public.card_sequence_enrollments e
		 where e.status = 'active'
		 order by e.armed_at
	loop
		-- LE PALIER DÛ : celui qui suit immédiatement le dernier expédié, et dont le délai — compté
		-- DEPUIS LE PALIER PRÉCÉDENT, ou depuis l'armement pour le premier (§11.4) — est écoulé.
		--
		-- L'unité est `interval '1 day'` et non le `floor` sur 86 400 secondes du §2.5 de
		-- `docs/SPEC-relances.md` : là-bas il s'agit de compter des jours RÉVOLUS pour les comparer
		-- à un seuil affiché ; ici, d'AJOUTER un délai à un instant. `interval` respecte les
		-- changements d'heure, ce qu'une arithmétique en secondes ne fait pas.
		select st.* into v_palier
		  from public.mail_sequence_steps st
		 where st.sequence_id = v_inscription.sequence_id
		   and st.position    = coalesce(v_inscription.last_position, 0) + 1
		   and now() >= coalesce(v_inscription.last_sent_at, v_inscription.armed_at)
		               + (st.delai_jours * interval '1 day');

		-- UN SEUL PALIER PAR PASSAGE (§12.5) : un job resté arrêté trois jours ne doit pas déverser
		-- trois messages d'un coup chez le destinataire. La cadence GLISSE — le palier suivant se
		-- compte depuis l'envoi RÉEL —, conséquence directe du délai relatif.
		continue when v_palier.id is null;

		-- `CRM-157` (docs/SPEC-mail-subsystem.md §33.2 bis, décision 955) : UN ESPACE SANS DOMAINE FERME L'INSCRIPTION.
		-- L'adresse de l'affaire ne se compose pas : `array[null]` a une longueur de 1, `mail_outbox_destinataire` le
		-- laissait passer, et la relance partait avec un destinataire nul. Rien n'est mis en file ; la fiche dit pourquoi.
		if (select w.inbound_domain
		      from public.cards c join public.workspaces w on w.id = c.workspace_id
		     where c.id = v_inscription.card_id) is null then
			update public.card_sequence_enrollments
			   set status        = 'closed',
			       closed_reason = 'workspace_reply_domain_missing',
			       closed_at     = now()
			 where id = v_inscription.id;
			continue;
		end if;

		select * into v_identite
		  from public.mail_outbound_identities i
		 where i.id = v_inscription.identity_id;

		-- LE CORPS EST COMPOSÉ PAR `public.render_email_template`, JAMAIS RECOPIÉ. Elle est
		-- `SECURITY INVOKER` (mesuré, `prosecdef=false`) et `postgres` porte `rolbypassrls` : sous
		-- le job elle rend donc l'ensemble global, exactement comme `stale_cards()`. Le
		-- `p_identity_id` passé est celui de l'INSCRIPTION, de sorte que les variables
		-- d'expéditeur du §8.5 soient celles de l'adresse qui expédie réellement.
		--
		-- `CRM-111` T6.2 : les variables d'affaire sont celles du RATTACHEMENT INSCRIT (§15.3 de
		-- `docs/SPEC-modeles-emails.md`) — son étape, son channel, son montant, sa prochaine action.
		select r.subject, r.body_text into v_rendu
		  from public.render_email_template(
		         v_palier.template_id, v_inscription.card_id, null, v_inscription.identity_id,
		         v_inscription.placement_id) r;

		-- LE DESTINATAIRE EST L'ADRESSE DE L'AFFAIRE. Le sous-système la garantit non nulle : le
		-- refus (g) de l'armement l'a exigée, et `queue_outbound_email` l'exige aussi. Si elle a
		-- disparu depuis, le passage ÉCHOUE plutôt que d'expédier dans le vide — aucun `try/catch`
		-- vide, aucune valeur par défaut trompeuse (`CLAUDE.md` §18).
		perform app.mail_outbox_inserer(
			v_inscription.workspace_id,
			v_inscription.identity_id,
			v_inscription.card_id,
			null,
			array[(select c.email_local_part || '@' || w.inbound_domain
			         from public.cards c join public.workspaces w on w.id = c.workspace_id
			        where c.id = v_inscription.card_id)],
			'{}'::text[],
			v_rendu.subject,
			v_rendu.body_text,
			v_identite.signature_text,
			-- L'ACTEUR EST NUL (§9.5) : une relance automatique n'a pas d'auteur humain.
			null);

		update public.card_sequence_enrollments
		   set last_position = v_palier.position,
		       last_sent_at  = now()
		 where id = v_inscription.id;

		v_mises := v_mises + 1;

		-- --- 4 Fermer si le palier expédié était le dernier — motif `exhausted` -----------------
		select max(st.position) into v_dernier
		  from public.mail_sequence_steps st
		 where st.sequence_id = v_inscription.sequence_id;

		if v_palier.position >= v_dernier then
			update public.card_sequence_enrollments
			   set status        = 'closed',
			       closed_reason = 'exhausted',
			       closed_at     = now()
			 where id = v_inscription.id;
		end if;
	end loop;

	-- --- 5 Promotion de la cadence d'amorçage vers la cadence nominale -------------------------
	-- Démarrage observable du §3 de `docs/SPEC-scheduler.md`, repris tel quel. Un job QUOTIDIEN
	-- serait autrement invérifiable : une preuve froide attendrait jusqu'à vingt-quatre heures.
	--
	-- Mises en file et promotion sont dans la MÊME transaction : si `cron.alter_job` échoue, les
	-- messages de ce passage sont annulés et `cron.job_run_details` le dit.
	select jobid
	  into v_job_id
	  from cron.job
	 where jobname = 'p2enjoy-sequences-relance'
	   and username = 'postgres';

	if v_job_id is null then
		raise exception 'sequences_job_absent';
	end if;

	perform cron.alter_job(v_job_id, schedule => '41 3 * * *', database => 'postgres', active => true);

	return v_mises;
end;
$function$;
CREATE OR REPLACE FUNCTION app.mail_template_substituer(texte text, valeurs jsonb)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
	select coalesce(
		(
			select string_agg(morceau, '' order by rang, genre)
			from (
				-- Les littéraux : ce qui sépare les trous. `regexp_split_to_array` rend toujours
				-- au moins un élément, et un de plus qu'il n'y a de trous — y compris vide en
				-- tête ou en queue lorsque le texte commence ou finit par un trou.
				select ordinality * 2 as rang, 0 as genre, litteral as morceau
				  from unnest(regexp_split_to_array(coalesce(texte, ''), '\{\{[^{}]*\}\}'))
				       with ordinality as decoupe(litteral, ordinality)
				union all
				-- Les trous, dans l'ordre. Une valeur nulle ou absente rend la CHAÎNE VIDE : c'est
				-- la décision du §8.4, et elle n'est acceptable que parce que
				-- `public.render_email_template` NOMME ces trous dans son troisième retour.
				select ordinality * 2 + 1 as rang, 1 as genre,
				       coalesce(valeurs ->> btrim(trou[1]), '') as morceau
				  from regexp_matches(coalesce(texte, ''), '\{\{([^{}]*)\}\}', 'g')
				       with ordinality as trous(trou, ordinality)
			) as morceaux
		),
		''
	);
$function$;
CREATE OR REPLACE FUNCTION app.relancer_cards_figees()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_figee   record;
	v_ecrites integer := 0;
	v_job_id  bigint;
begin
	-- --- 1 Les rattachements à relancer -------------------------------------------------------
	-- `public.stale_cards()` est appelée, jamais recopiée (§9.2) : ses exclusions — rattachement archivé, affaire en
	-- corbeille, rattachement en sommeil — et l'absence de seuil sont héritées telles quelles.
	--
	-- L'IDEMPOTENCE EST ANCRÉE SUR L'ENTRÉE DU RATTACHEMENT DANS SON ÉTAPE (§9.4) : au plus un `stalled` par entrée.
	-- `created_at` est posé par `clock_timestamp()` (docs/SPEC-cards.md §14.3), donc postérieur à l'entrée qui l'a rendu
	-- possible : le rejeu du même jour n'écrit rien, et tout `move_card` réarme la relance de CE rattachement.
	for v_figee in
		select f.card_id, f.workspace_id, pl.id as placement_id, f.threshold_days, f.days_overdue
		  from public.stale_cards() f
		  join public.card_placements pl on pl.card_id = f.card_id and pl.channel_id = f.channel_id
		 where not exists (
			select 1
			  from public.card_events e
			 where e.placement_id = pl.id
			   and e.type         = 'stalled'
			   and e.created_at  >= f.entered_step_at
		 )
	loop
		-- L'écriture de `app.card_event_ecrire`, le rattachement en plus : l'acteur est nul hors PostgREST, et le payload
		-- porte deux nombres et aucun libellé (§9.6, docs/SPEC-cards.md §14.6).
		insert into public.card_events (card_id, workspace_id, placement_id, type, actor_id, payload)
		values (
			v_figee.card_id,
			v_figee.workspace_id,
			v_figee.placement_id,
			'stalled',
			(select p.id from public.profiles p where p.id = auth.uid()),
			jsonb_build_object('seuil_jours', v_figee.threshold_days, 'retard_jours', v_figee.days_overdue));
		v_ecrites := v_ecrites + 1;
	end loop;

	-- --- 2 Promotion de la cadence d'amorçage vers la cadence nominale -------------------------
	-- Repris tel quel de la 54 (§9.7) : inscription et promotion dans la même transaction, et l'absence du job est une
	-- incohérence de la base, levée plutôt que tue.
	select jobid
	  into v_job_id
	  from cron.job
	 where jobname = 'p2enjoy-relances-cards-figees'
	   and username = 'postgres';

	if v_job_id is null then
		raise exception 'relances_job_absent';
	end if;

	perform cron.alter_job(v_job_id, schedule => '23 3 * * *', database => 'postgres', active => true);

	return v_ecrites;
end;
$function$;
CREATE OR REPLACE FUNCTION public.cancel_outbound_email(p_outbox_id uuid)
 RETURNS timestamp with time zone
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_appelant uuid := (select auth.uid());
	v_envoi    public.mail_outbox%rowtype;
	v_date     timestamptz;
begin
	if v_appelant is null then
		raise exception 'not_authenticated' using errcode = '42501';
	end if;

	select * into v_envoi from public.mail_outbox o where o.id = p_outbox_id;
	-- L'ABSENCE ET L'INTERDIT NE SE DISTINGUENT PAS : un envoi d'une affaire illisible, ou le récapitulatif quotidien.
	if v_envoi.id is null or v_envoi.card_id is null or not app.can_read_card(v_envoi.card_id) then
		perform app.raise_http_error(404, 'outbox_not_found');
	end if;
	if not app.outbox_gestes_permis(v_envoi) then
		raise exception 'forbidden' using errcode = '42501';
	end if;

	-- LA TRANSITION CONDITIONNELLE, sous le verrou de ligne : `claim_outbound_emails` ne peut pas l'avoir prise entre-temps
	-- (§28.5). Un envoi à l'issue incertaine n'est jamais annulé (décision 906, Q3).
	update public.mail_outbox o
	   set status = 'cancelled', cancelled_at = now(), cancelled_by = v_appelant
	 where o.id = p_outbox_id
	   and o.status = 'queued'
	   and o.last_error is distinct from 'worker_interrompu'
	returning o.cancelled_at into v_date;

	if v_date is null then
		select * into v_envoi from public.mail_outbox o where o.id = p_outbox_id;
		perform app.outbox_refuser_etat(v_envoi.status, v_envoi.last_error);
	end if;

	perform app.card_event_ecrire(
		v_envoi.card_id,
		v_envoi.workspace_id,
		'mail_cancelled',
		jsonb_build_object('outbox_id', p_outbox_id, 'subject', v_envoi.subject)
	);
	return v_date;
end;
$function$;
CREATE OR REPLACE FUNCTION public.retry_outbound_email(p_outbox_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
	v_appelant uuid := (select auth.uid());
	v_envoi    public.mail_outbox%rowtype;
	v_quota    integer;
	v_retour   uuid;
begin
	if v_appelant is null then
		raise exception 'not_authenticated' using errcode = '42501';
	end if;

	select * into v_envoi from public.mail_outbox o where o.id = p_outbox_id;
	if v_envoi.id is null or v_envoi.card_id is null or not app.can_read_card(v_envoi.card_id) then
		perform app.raise_http_error(404, 'outbox_not_found');
	end if;
	if not app.outbox_gestes_permis(v_envoi) then
		raise exception 'forbidden' using errcode = '42501';
	end if;
	if v_envoi.status <> 'failed' then
		perform app.outbox_refuser_etat(v_envoi.status, null);
	end if;

	-- LES GARDES DE LA MISE EN FILE (§19.4), relues pour l'affaire et l'identité de l'envoi.
	if not exists (
		select 1
		  from public.cards c
		  join public.workspaces w on w.id = c.workspace_id
		 where c.id = v_envoi.card_id
		   and c.deleted_at is null
		   and c.email_local_part is not null
		   and app.card_has_active_placement(c.id)
	) then
		raise exception 'card_not_available' using errcode = '23514';
	end if;
	select i.daily_quota into v_quota from public.mail_outbound_identities i where i.id = v_envoi.identity_id;
	if v_quota is not null and app.envois_du_jour(v_envoi.identity_id) >= v_quota then
		raise exception 'quota_exceeded' using errcode = '23505';
	end if;

	update public.mail_outbox o
	   set status = 'queued', next_attempt_at = now(), last_error = null, reserved_at = null
	 where o.id = p_outbox_id
	   and o.status = 'failed'
	returning o.id into v_retour;

	if v_retour is null then
		select * into v_envoi from public.mail_outbox o where o.id = p_outbox_id;
		perform app.outbox_refuser_etat(v_envoi.status, null);
	end if;
	return v_retour;
end;
$function$;
CREATE OR REPLACE FUNCTION public.import_cards(p_channel uuid, p_rows jsonb, p_dry_run boolean DEFAULT true)
 RETURNS TABLE(line integer, outcome text, code text, card_id uuid)
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
	v_channel     record;
	v_initiale    uuid;
	v_issues      jsonb := '[]'::jsonb;
	v_ligne       jsonb;
	v_rang        integer := 0;
	v_titre       text;
	v_etape_nom   text;
	v_etape       uuid;
	v_resp_brut   text;
	v_resp        uuid;
	v_montant_brut text;
	v_montant     numeric;
	v_devise      text;
	v_proba_brut  text;
	v_proba       numeric;
	v_action      text;
	v_echeance_brut text;
	v_echeance    timestamptz;
	v_contact_brut text;
	v_contact     uuid;
	v_affaire     uuid;
	v_issue       text;
	v_code        text;
	v_crees       integer := 0;
	v_ignores     integer := 0;
	v_refuses     integer := 0;
begin
	if pg_catalog.jsonb_typeof(p_rows) is distinct from 'array' then
		raise exception 'invalid_rows' using errcode = '22023';
	end if;
	if pg_catalog.jsonb_array_length(p_rows) > 1000 then
		raise exception 'import_too_large' using errcode = '22023';
	end if;
	-- Le channel, lu sous la RLS de la personne : illisible et inexistant se confondent.
	select c.id, c.workspace_id, c.workflow_id, c.archived_at, c.deleted_at into v_channel
	  from public.channels c where c.id = p_channel;
	if not found then
		perform app.raise_http_error(404, 'channel_not_found');
	end if;
	if v_channel.archived_at is not null or v_channel.deleted_at is not null then
		raise exception 'channel_closed' using errcode = 'P0001';
	end if;
	select s.id into v_initiale from public.workflow_steps s
	 where s.workflow_id = v_channel.workflow_id and s.is_initial order by s.position limit 1;

	perform pg_catalog.set_config('app.card_creation_source', 'import', true);
	begin
		for v_ligne in select e.value from pg_catalog.jsonb_array_elements(p_rows) e loop
			v_rang := v_rang + 1;
			v_titre := nullif(pg_catalog.btrim(v_ligne ->> 'title'), '');
			v_etape_nom := nullif(pg_catalog.lower(pg_catalog.btrim(v_ligne ->> 'step')), '');
			v_resp_brut := nullif(pg_catalog.btrim(v_ligne ->> 'owner'), '');
			v_montant_brut := nullif(pg_catalog.btrim(v_ligne ->> 'amount'), '');
			v_devise := nullif(pg_catalog.upper(pg_catalog.btrim(v_ligne ->> 'currency')), '');
			v_proba_brut := nullif(pg_catalog.btrim(v_ligne ->> 'probability'), '');
			v_action := nullif(pg_catalog.btrim(v_ligne ->> 'next_action'), '');
			v_echeance_brut := nullif(pg_catalog.btrim(v_ligne ->> 'next_action_at'), '');
			v_contact_brut := nullif(pg_catalog.lower(pg_catalog.btrim(v_ligne ->> 'contact_email')), '');
			v_etape := v_initiale;
			v_resp := null;
			v_montant := app.import_numeric(v_montant_brut);
			v_proba := app.import_numeric(v_proba_brut);
			v_echeance := app.import_timestamp(v_echeance_brut);
			v_contact := null;
			v_affaire := null;
			v_issue := 'refused';
			v_code := null;
			if v_etape_nom is not null then
				select s.id into v_etape
				  from public.workflow_steps s join public.workflow_nodes_catalog n on n.id = s.node_id
				 where s.workflow_id = v_channel.workflow_id
				   and v_etape_nom in (pg_catalog.lower(pg_catalog.btrim(coalesce(s.label_override, n.label))),
				                       pg_catalog.lower(pg_catalog.btrim(n.label)))
				 order by s.position limit 1;
			end if;
			if v_resp_brut is not null then
				v_resp := app.workspace_member_by_contact(v_channel.workspace_id, v_resp_brut);
			end if;
			if v_contact_brut is not null then
				select c.id into v_contact from public.contacts c
				 where c.workspace_id = v_channel.workspace_id and pg_catalog.lower(c.email) = v_contact_brut limit 1;
			end if;

			-- Les refus se nomment dans l'ordre des colonnes de l'écran ; le doublon ne se juge que sur une ligne recevable.
			if v_titre is null then
				v_code := 'title_required';
			elsif v_etape is null then
				v_code := 'unknown_step';
			elsif v_resp_brut is not null and v_resp is null then
				v_code := 'not_a_member';
			elsif v_montant_brut is not null and v_montant is null then
				v_code := 'invalid_amount';
			elsif v_devise is not null and v_devise !~ '^[A-Z]{3}$' then
				v_code := 'invalid_currency';
			elsif v_proba_brut is not null and (v_proba is null or v_proba < 0 or v_proba > 100) then
				v_code := 'invalid_probability';
			elsif v_echeance_brut is not null and v_echeance is null then
				v_code := 'invalid_date';
			elsif v_contact_brut is not null and v_contact is null then
				v_code := 'unknown_contact';
			elsif exists (
			      select 1 from public.card_placements p join public.cards a on a.id = p.card_id
			       where p.channel_id = p_channel and a.deleted_at is null
			         and pg_catalog.lower(pg_catalog.btrim(a.title)) = pg_catalog.lower(v_titre)) then
				v_issue := 'skipped';
				v_code := 'duplicate_title';
			else
				begin
					-- L'identifiant est tiré avant l'insertion, comme dans `create_card` : un `returning` relirait l'affaire
					-- sous la politique de lecture, qui ne la rend qu'une fois son rattachement posé.
					v_affaire := pg_catalog.gen_random_uuid();
					insert into public.cards (id, workspace_id, title, currency, created_by)
					values (v_affaire, v_channel.workspace_id, v_titre, coalesce(v_devise, 'EUR'), auth.uid());
					perform app.place_imported_card(v_affaire, p_channel, v_etape, v_resp, v_montant, v_proba, v_action,
					                                v_echeance);
					if v_contact is not null then
						insert into public.card_contacts (workspace_id, card_id, contact_id)
						values (v_channel.workspace_id, v_affaire, v_contact);
					end if;
					v_issue := 'created';
				exception
					when insufficient_privilege then
						v_code := 'forbidden';
						v_affaire := null;
					when others then
						v_code := 'unknown';
						v_affaire := null;
				end;
			end if;
			if v_issue = 'created' then
				v_crees := v_crees + 1;
			elsif v_issue = 'skipped' then
				v_ignores := v_ignores + 1;
			else
				v_refuses := v_refuses + 1;
			end if;
			v_issues := v_issues || pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
				'line', v_rang, 'outcome', v_issue, 'code', v_code, 'card_id', v_affaire));
		end loop;
		if p_dry_run then
			raise exception 'dry_run' using errcode = 'ZZ071';
		end if;
	exception
		when sqlstate 'ZZ071' then
			null;
	end;
	perform pg_catalog.set_config('app.card_creation_source', '', true);

	if not p_dry_run then
		perform app.audit_import(v_channel.workspace_id, 'card', pg_catalog.jsonb_build_object(
			'created', v_crees, 'skipped', v_ignores, 'refused', v_refuses, 'channel_id', p_channel));
	end if;

	return query
	select r.line, r.outcome, r.code, r.card_id
	  from pg_catalog.jsonb_to_recordset(v_issues) as r(line integer, outcome text, code text, card_id uuid)
	 order by r.line;
end;
$function$;
CREATE OR REPLACE FUNCTION public.inbox_unread_by_workspace(p_only_me boolean DEFAULT false)
 RETURNS TABLE(workspace_id uuid, unread_count integer)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
	-- LES MÊMES RÈGLES QUE L'ARBORESCENCE, APPELÉE ET NON RECOPIÉE : la somme de ses non-lus, espace par espace. Les
	-- espaces sont ceux dont l'appelant est membre ; un espace sans non-lu rend 0.
	select w.id,
	       coalesce((select pg_catalog.sum(a.unread_count) from public.inbox_tree(w.id, p_only_me) a), 0)::integer
	  from public.workspaces w
	 where exists (select 1 from public.workspace_members wm
	                where wm.workspace_id = w.id and wm.user_id = (select auth.uid()))
	 order by w.name collate "fr-FR-x-icu", w.id;
$function$;

-- 2.2 bis les commentaires de fonctions hors lot qui citaient un ancien nom (le corps ne change pas)
comment on function app.relancer_cards_figees() is 'CRM-062 tranche 2 et CRM-111 T4.1 — docs/SPEC-relances.md §9.3, docs/SPEC-rattachements.md §5. Inscrit un événement `stalled` par ENTRÉE DANS L''ÉTAPE de chaque rattachement que `public.stale_cards()` rend au rôle d''exploitation, sur ce rattachement, puis ramène le job de son amorçage vers sa cadence quotidienne. Rend le nombre d''événements réellement inscrits. L''acteur est NUL hors PostgREST. Aucun libellé dans le payload.';
comment on function public.search_hidden_mail_counts(text) is 'CRM-159 §31.13.6 — pour chaque pastille cachée, les mails qui répondent au terme et que global_search a écartés parce que leur fil est masqué.';
comment on function public.inbox_unread_by_workspace(boolean) is 'CRM-161 §35.4 — les non-lus de l''inbox de chaque espace dont l''appelant est membre, 0 compris : la somme des non-lus de inbox_tree, mêmes règles. Lecture du menu des espaces (SPEC-espace-courant §9).';

-- 2.3 les anciennes, supprimées (l'appelante d'abord)
drop function public.inbox_arborescence(uuid,boolean);
drop function public.reserver_envois(integer);
drop function public.reprogrammer_envoi(uuid,text,integer);
drop function public.reprendre_envois_orphelins(integer);
drop function public.reordonner_paliers_sequence(uuid,uuid[]);
drop function public.rentabilite_affaires(date,date,uuid);
drop function public.rendre_modele_email(uuid,uuid,uuid,uuid,uuid);
drop function public.reel_saisissable(card_costs);
drop function public.recherche_globale(text,integer);
drop function public.recette_saisissable(card_revenues);
drop function public.previsualiser_exigence(uuid,uuid,uuid);
drop function public.outbox_gestes_permis(mail_outbox);
drop function public.occupation_du_workflow(uuid);
drop function public.mon_role_espace(uuid);
drop function public.messages_a_ranger(uuid);
drop function public.mentionnables(uuid);
drop function public.marquer_message_range(uuid);
drop function public.marquer_envoi_reussi(uuid,text,text[],jsonb);
drop function public.marquer_envoi_echoue(uuid,text);
drop function public.mail_template_variables_espace(uuid);
drop function public.mail_folder_map_reparenter(uuid,text,text);
drop function public.interrompre_sequence_relance(uuid);
drop function public.etat_messagerie();
drop function public.entonnoir_conversion();
drop function public.edition_permise(workspaces);
drop function public.ecriture_permise(goal_boards);
drop function public.ecriture_permise(channels);
drop function public.ecriture_permise(cards);
drop function public.ecriture_permise(card_placements);
drop function public.dossiers_a_renommer(uuid);
drop function public.depots_envoi_abandonnes(interval);
drop function public.definir_preference_notification(text,boolean);
drop function public.creer_workflow_de_depart(uuid);
drop function public.creer_affaire(uuid,text,uuid);
drop function public.classer_message_automatiquement(uuid,text,text[]);
drop function public.chemin_dossier_entite(text,uuid);
drop function public.chemin_dossier_card(uuid);
drop function public.armer_sequence_relance(uuid,uuid,uuid);
drop function public.cards_figees();
drop function public.administration_permise(workspaces);
drop function public.acces_effectif_membre(uuid,uuid);


-- =============================================================================================
-- 3. La garde finale : aucun ancien nom ne subsiste
-- =============================================================================================
do $$
declare
	reste text;
begin
	-- aucune fonction publique ne porte encore un ancien nom
	select string_agg(distinct p.proname, ', ') into reste
	  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
	 where n.nspname = 'public' and p.proname = any (array['acces_effectif_membre', 'administration_permise', 'armer_sequence_relance', 'cards_figees', 'chemin_dossier_card', 'chemin_dossier_entite', 'classer_message_automatiquement', 'creer_affaire', 'creer_workflow_de_depart', 'definir_preference_notification', 'depots_envoi_abandonnes', 'dossiers_a_renommer', 'ecriture_permise', 'edition_permise', 'entonnoir_conversion', 'etat_messagerie', 'inbox_arborescence', 'interrompre_sequence_relance', 'mail_folder_map_reparenter', 'mail_template_variables_espace', 'marquer_envoi_echoue', 'marquer_envoi_reussi', 'marquer_message_range', 'mentionnables', 'messages_a_ranger', 'mon_role_espace', 'occupation_du_workflow', 'outbox_gestes_permis', 'previsualiser_exigence', 'recette_saisissable', 'recherche_globale', 'reel_saisissable', 'rendre_modele_email', 'rentabilite_affaires', 'reordonner_paliers_sequence', 'reprendre_envois_orphelins', 'reprogrammer_envoi', 'reserver_envois']);
	if reste is not null then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'ces fonctions publiques gardent leur ancien nom : ' || reste;
	end if;
	-- aucun corps, public ou app, n'APPELLE plus un ancien nom (`public.<nom>(` ou `<nom>(` en tête de mot ; `app.<nom>` est une fonction INTERNE : lot 8)
	select string_agg(distinct n.nspname || '.' || p.proname || ' -> ' || m.nom, ', ') into reste
	  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
	  cross join unnest(array['acces_effectif_membre', 'administration_permise', 'armer_sequence_relance', 'cards_figees', 'chemin_dossier_card', 'chemin_dossier_entite', 'classer_message_automatiquement', 'creer_affaire', 'creer_workflow_de_depart', 'definir_preference_notification', 'depots_envoi_abandonnes', 'dossiers_a_renommer', 'ecriture_permise', 'edition_permise', 'entonnoir_conversion', 'etat_messagerie', 'inbox_arborescence', 'interrompre_sequence_relance', 'mail_folder_map_reparenter', 'mail_template_variables_espace', 'marquer_envoi_echoue', 'marquer_envoi_reussi', 'marquer_message_range', 'mentionnables', 'messages_a_ranger', 'mon_role_espace', 'occupation_du_workflow', 'outbox_gestes_permis', 'previsualiser_exigence', 'recette_saisissable', 'recherche_globale', 'reel_saisissable', 'rendre_modele_email', 'rentabilite_affaires', 'reordonner_paliers_sequence', 'reprendre_envois_orphelins', 'reprogrammer_envoi', 'reserver_envois']) as m(nom)
	 where n.nspname in ('public', 'app') and p.prokind in ('f', 'p')
	   and p.prosrc ~ ('(public\.|[^[:alnum:]_.])' || m.nom || '\s*\(')
	   and p.prosrc !~ 'ia-anglais: ancien nom';
	if reste is not null then
		raise exception 'inc286_ancien_nom' using errcode = 'P0001', detail = 'ces corps appellent encore un ancien nom : ' || reste;
	end if;
	raise notice 'INC-286 lot 6 : 42 fonctions publiques renommées, huit reprises';
end;
$$;

\endif
