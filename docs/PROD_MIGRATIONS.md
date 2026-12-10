# Contrat de déploiement — P2Enjoy CRM

*Session de livraison : session interactive 4522fa9c (p2enjoy-crm-c3, ex-c2, ex-11 et ex-0a, poste du responsable) depuis 2026-11-25 — rôle durable (décision 830) ; aucun lot en cours : le lot `INC-393` et `INC-286` lot 6 (migrations 0215 et 0216) a été livré le 2026-12-10 à la révision `9c2d65f6`, décision 1169. **Relevé en production, antérieur au lot : la boîte entrante (`imap_host`, port 993) refuse la connexion depuis le 2026-12-02 02:46 UTC (`host_unreachable`, TCP refusé) — aucun courrier relevé depuis ; à regarder par le responsable.***

Ce document décrit **ce qu'un humain doit appliquer** pour déployer ou mettre à jour la
production. Il ne dérive jamais de l'état réel du projet : toute modification du schéma, des
services déployés ou des variables d'environnement le met à jour **dans le même changement**.

Aucune migration ne s'applique **par accident** en production : ni un lancement ordinaire, ni une
reprise après panne d'hôte, ni le redéploiement d'un service ne touchent au schéma. Aucune opération
décrite ici ne s'exécute sans instruction humaine explicite.

**Arbitrage du responsable du 2026-08-20 — `docs/JOURNAL.md`, décision 489.** L'application manuelle
fichier par fichier ne passe pas à l'échelle : le dépôt porte 52 migrations, et une livraison
ordinaire en ajoute. La production les applique donc **par le `migrations-runner`**, sur un geste
explicite — `./runProd.sh --migrate` — et le retour arrière est la **restauration de l'instantané de
la machine virtuelle**, que la production prend avant la fenêtre. Le §3 décrit cette procédure et le
§6 sa reprise.

**Ce geste est livré par `CRM-087`.** `./runProd.sh --migrate` surcharge `APPLY_MIGRATIONS` pour la
seule invocation (sans jamais écrire dans `.env`), force la recréation du `migrations-runner`, exige
la confirmation que l'instantané de VM est pris — « oui » demandé au terminal, ou
`--instantane-verifie` hors terminal —, et le runner émet `notify pgrst, 'reload schema'` une seule
fois en fin de passage réussi. La voie manuelle du §3.3 reste utile pour appliquer une migration
isolée hors fenêtre.

**Préparation de toute livraison : le renouvellement des captures (`CRM-122`, `docs/SPEC-captures.md` §4).** Avant
chaque livraison en production, une campagne de renouvellement est jouée (`CAPTURES_RENOUVELLEMENT=1 npm run e2e:ui`,
puis `npm run captures:rapport`) ; les images changées sont observées une à une et le tout est committé en un seul commit,
avant `scripts/spark/livrer.sh`, qui exige un arbre propre.

---

## 1. Baseline de production

**Cellule Spark `crm`, premier déploiement du 2026-09-23, reprise `CRM-092` du 2026-09-24** (§8). La
pile tourne et est publiée en `https://crm.lelabs.tech` ; on s'y connecte par le SSO LeLabs, seule
source d'identité.

| Élément | État |
|---|---|
| Environnement de production | Cellule Spark `crm` (`docs/SPEC-deploiement-spark.md`), assemblage à trois fichiers : neuf services sains et deux conteneurs à usage unique (runner, bucket) ; GoTrue retiré le 2026-09-24 |
| Schéma appliqué | Les **213 migrations** du dépôt (0215 et 0216 par la fenêtre du 2026-12-10, décision 1169 ; 0214 par la fenêtre du 2026-12-01, décision 1112 ; 0212 et 0213 par la fenêtre du 2026-11-30 après-midi, décision 1094 ; 0211 par la fenêtre du 2026-11-30, décision 1079, après la réinscription des seize empreintes d'INC-374 ; 0210 par la fenêtre du 2026-11-29 au soir, décision 1068 ; 0208 et 0209 par la fenêtre du 2026-11-29, décision 1035 ; 0207 par la fenêtre du 2026-11-28 au soir, décision 1015 ; 0203, 0204 et 0206 par la fenêtre du 2026-11-26 au matin, décision 1003 ; 0201 et 0202 par la fenêtre du 2026-11-25 au soir, décision 993 ; 0200 par la fenêtre du 2026-11-24 au soir, décision 987 ; 0195 à 0199 par la seconde fenêtre du 2026-11-21, décision 977 ; 0193 et 0194 par la fenêtre du 2026-11-21, décision 962 ; 0192 par la fenêtre du 2026-11-20, décision 956 ; 0188 à 0191 par la fenêtre du 2026-11-19, décision 950 ; 0186 et 0187 par la seconde fenêtre du 2026-11-18, décision 941 ; 0185 par la fenêtre du 2026-11-18, décision 937 ; 0183 et 0184 par la fenêtre du 2026-11-12, décision 927 ; 0179 à 0182 par la seconde fenêtre du 2026-11-11, décision 925 ; 0172 à 0178 par la fenêtre du 2026-11-11, décision 922 ; 0171 par la troisième fenêtre du 2026-11-10, décision 896 ; 0170 par la fenêtre du 2026-11-10, décision 894 ; 0169 par la seconde fenêtre du 2026-11-05, décision 854 ; 0168 par la fenêtre du 2026-11-05, décision 852 ; 0167 par la quatrième fenêtre du 2026-11-04, décision 845 ; 0166 par la troisième fenêtre du 2026-11-04, décision 843 ; 0165 par la seconde fenêtre du 2026-11-04, décision 840 ; 0164 par la fenêtre du 2026-11-04, décision 836 ; 0162 et 0163 par la troisième fenêtre du 2026-11-03, décision 834 ; 0161 par la seconde fenêtre du 2026-11-03, décision 828 ; 0150 à 0160 par la fenêtre du 2026-11-03, décision 827 ; 0144, 0145, 0148 et 0149 par la fenêtre du 2026-11-02, décisions 815 et 817 ; 0146 et 0147 n'existent pas) : 1 à 73 par `--migrate --premier-deploiement` sur une base mesurée vierge (2026-09-23), 74 à 79 par la reprise `CRM-092` (2026-09-24), 80 par `CRM-094` (2026-09-28), 81 par `CRM-095` (2026-09-29), 82 par `CRM-096` (2026-10-01), 83 à 86 par `CRM-097` T4 (2026-10-03), 87 par `CRM-098` T5 et 88 par `CRM-099` T3 (2026-10-11), 89 par `CRM-101` T5 et 90 par `CRM-102` T5 (2026-10-21), 91 à 98 par une même fenêtre (2026-10-23 : `CRM-093`, `CRM-101` T6, `CRM-103`, `CRM-108`, `CRM-070`, `CRM-109`), 99 par une seconde fenêtre le même jour (`CRM-109` T3), 100 par la troisième (`CRM-067`), 101 le 2026-10-24 (`CRM-114`), 102 à 105 par une même fenêtre le 2026-10-26 (`CRM-113` T1 et T5, `CRM-013` INC-238, `CRM-057` tranche 2 ; décisions 717 et 718), 106 à 141 par une même fenêtre le 2026-11-01 (décisions 786 et 792), 142 le même jour (INC-326, décision 796), 143 le même jour (`CRM-120`, décision 798). **Le registre `app.migrations_appliquees` le dit** : 164 lignes le 2026-11-04 (163 après la seconde fenêtre du jour, 162 après la première, 161 au soir du 2026-11-03, 159 après la seconde fenêtre du jour, 158 après la première, 143 au soir du 2026-11-01, 105 avant les fenêtres du 2026-11-01) — les 82 premières en `adoption`, les 83 à 105 en `application` —, empreintes égales à celles du dépôt livré |
| Dernière migration appliquée | `0216_fonctions_publiques_anglais.sql`, le 2026-12-10 (décision 1169), après `0215_messages_trop_volumineux.sql` — relue : 213 lignes sous `app.applied_migrations`, les deux en mode `application` (le constat de la tranche 5c est achevé). Avant elles, `0214_session_admission_anglais.sql`, le 2026-12-01 (décision 1112) — relue : 211 lignes, inscrite en mode `application` sous le registre renommé `app.applied_migrations` (l'ancien nom n'existe plus). Avant elle, `0213_assistant_ia_anglais.sql`, le 2026-11-30 (décision 1094), après `0212` — relue : 210 lignes, inscrites par le runner à double nom sous `app.migrations_appliquees`. Avant elles, `0211_plateforme_anglais.sql`, le 2026-11-30 (décision 1079) — relue : 208 lignes, et les seize empreintes d'INC-374 égales aux fichiers. Avant elle, `0210_couloirs_lecture_par_ensemble.sql`, le 2026-11-29 au soir (décision 1068) — relue : 207 lignes. Avant elle, `0209_couloirs.sql`, le 2026-11-29 (décision 1035), après `0208` — relue : 206 lignes. Avant elles, `0207_assistant_inbox.sql`, le 2026-11-28 (décision 1015) — relue : 204 lignes. Avant elle, `0206_digest_mentions_organisation.sql`, le 2026-11-26 (décision 1003), après `0203` et `0204` (aucune `0205` au dépôt) — relue : 203 lignes. Avant elles, `0202_temps_valorise_espace.sql`, le 2026-11-25 (décision 993), après `0201` — relue : 200 lignes. Avant elles, `0200_consignes_connecteur.sql`, le 2026-11-24 (décision 987) — relue : 198 lignes ; socle des consignes publié par `mcp` (3 369 caractères), texte de la plateforme vide. Avant elle, `0199_bail_passe_pastilles.sql`, le 2026-11-21 (décision 977), après `0195` à `0198` — relue : 197 lignes ; slug d'espace `crm` ; `pastilles_reveiller` vise toujours `http://functions:9000/ia/pastilles/evaluer`. Avant elles, `0194_concerne_reponses_affaire.sql`, le 2026-11-21 (décision 962), après `0193` — relue : 192 lignes ; Spam cachée ; `concerns_me` lit `card_placements`. Avant elles, `0192_domaine_absent_envoi.sql`, le 2026-11-20 (décision 956) — relue : 190 lignes. Avant elle, `0191_preference_transfert_mails.sql`, le 2026-11-19 (décision 950), après `0188` à `0190` — relue : 189 lignes. Avant elles, `0187_reorganiser_channels.sql`, le 2026-11-18 (décision 941), après `0186_liste_organisations.sql` — relue : 185 lignes ; `organization_list`, `organization_tracks` et `reorder_channels` présentes. Avant elles, `0185_prompts_connecteur.sql`, le 2026-11-18 (décision 937) — relue : 183 lignes ; cinq prompts par défaut dans l'unique espace. Avant elle, `0184_cadence_pastilles.sql`, le 2026-11-12 (décision 927), après `0183_pastilles_mail.sql` — relue : 182 lignes ; neuf pastilles par défaut, 49 évaluations en file ; la tâche `p2enjoy-pastilles-evaluation` active chaque minute. **La clé de LeLabs de la production est refusée** (`cle_refusee`, `simulee: false`) : aucune évaluation n'aboutit tant que le responsable ne l'a pas corrigée ; la passe reste active sur sa décision (927). Avant elle, `0182_espace_message_corbeille.sql`, le 2026-11-11 (décision 925), avec `0179` à `0181` dans la même fenêtre — relue : 180 lignes ; `content_id` sur `mail_attachments`, `delete_message` et `restore_message`, `mailbox_trash_permitted` et `trashed_message_workspace` présentes. Avant elle, `0178_quota_identite_effacable.sql`, le 2026-11-11 (décision 922), avec `0172` à `0177` dans la même fenêtre — relue : 176 lignes ; les fonctions de la 172, de la 175, de la 177 et de la 178 sous leur signature, les colonnes de la 174, aucun envoi sans `from_address` (176), 16 pièces reprises par l'antivirus, toutes saines (173). Avant elle, `0171_sante_un_controle.sql`, le 2026-11-10 (décision 896) — relue : 169 lignes ; le board de « Partenariats marques » mesuré à 346 ms (8 586 ms avant). Avant elle, `0170_releve_echec_ecrit.sql`, le même jour (décision 894) — relue : 168 lignes ; la relève de la boîte de production réussit (`ok`, `last_sync_at` daté, 15 messages). Avant elle, `0169_suggestion_ia_champs_communs.sql`, le 2026-11-05 (décision 854) — relue : 167 lignes ; `app.defauts_proposition_ia` connaît le défaut `common_field`. Avant elle, `0168_recherche_champs_communs.sql`, le même jour (décision 852) — relue : 166 lignes ; `value_tsv` et son index GIN présents, aucune valeur textuelle laissée sans `value_tsv`, `recherche_globale` toujours `security invoker`. Avant elle, `0167_modeles_champs_communs.sql`, le 2026-11-04 (décision 845) — relue : 165 lignes ; le déclencheur `mail_templates_valider_variables` présent, les deux CHECK retirés, `mail_template_variables_espace` et `app.card_common_field_texte` présentes, 12 modèles intacts. Avant elle, `0166_filtres_references_fichiers.sql`, le même jour (décision 843) — relue : 164 lignes ; `{"is": "filled"}` acceptée. Avant elle, `0165_vues_filtres_communs.sql`, le même jour (décision 840) — relue : 163 lignes ; `app.card_common_filters_match` et `app.common_field_filter_shape_valid` présentes. Avant elle, `0164_filtres_champs_communs.sql`, le même jour (décision 836) — relue : 162 lignes ; les trois colonnes de recherche ; la politique de lecture des valeurs en semi-jointure ; `app.card_common_value_columns` présente ; aucune valeur commune à reprendre. Avant elle, `0163_fil_valeurs_communes.sql`, le 2026-11-03, avec `0162` (décision 834) — relues : 161 lignes ; les deux déclencheurs `%refuser_connecteur` ; `mail_drafts` présente et vide ; la contrainte `card_events_placement_by_type` porte l'exception de la partie commune ; aucun `field_changed` hors partie commune sans rattachement. Avant elles, `0161_champs_communs_comparaisons_apercu.sql`, le même jour (décision 828) — relue : 159 lignes, `preview_common_field_requirement` présente, 93 affaires. Avant elle, `0160_suggestion_ia_exigences_communes.sql`, le même jour, avec les 150 à 159 (décision 827) — relues : 158 lignes, les onze en `application`, `rendre_modele_email` à cinq arguments, les trois tables des champs communs, aucune affaire sans rattachement. Avant elle, `0149_identite_service_reservee.sql`, le 2026-11-02, avec `0144`, `0145` et `0148` (décisions 812, 815 et 817) — relues : 147 lignes, préfixe `c-`, aucune adresse hors forme, aucune cadence active sur l'identité de service. Avant elles, `0143_refus_404.sql`, le 2026-11-01 (décision 798) — relue : 143 lignes, aucune levée `errcode = 'P0002'`, un refus réel en 404. Avant elle, `0142_heritage_affaire_pieces.sql`, le même jour (décision 796) — relue en base en lecture seule : 142 lignes au registre, le déclencheur présent, l'invariant à `0` (§8). Avant elle, `0141_texte_pieces_jointes.sql`, par la fenêtre du même jour. Auparavant, `0099_attentes_refus.sql`, par la seconde fenêtre du 2026-10-23 — relue en base en lecture seule : 99 lignes au registre ; `plateforme_attentes` rend `refus_motif`, `refus_premier`, `refus_dernier`, `refus_nombre` ; `401` sans session par la route publique. Avant elle : `0098_refus_admission.sql` et les 91 à 97, par la première fenêtre du même jour |
| Version déployée | La révision inscrite dans `/srv/crm/REVISION` — celle que `scripts/spark/verifier.sh --revision <condensé>` compare au condensé livré ; **`9c2d65f6`** le 2026-12-10 (migrations 215 et 216, `mail-sync` et `mcp` reconstruits et recréés, `functions` recréée, webapp, manuel ; décision 1169) ; après **`889d76af`** le 2026-12-01 au matin (tranche 5c : le script du runner seul, aucune migration ; décision 1116) ; après **`43bca0ad`** le 2026-12-01 (migration 214, `functions` recréée avec `session`, images `mcp` et `mail-sync`, webapp, manuel ; décision 1112) ; après **`b4fdd548`** le 2026-11-30 après-midi (migrations 212 et 213, `functions` recréée avec `ai`, images `mcp` et `mail-sync`, webapp, manuel ; décision 1094) ; après **`7cc4d8ea`** le 2026-11-30 (seize empreintes réinscrites, migration 211, webapp bâtie dans la cellule, manuel ; décision 1079) ; après **`a052796a`** le 2026-11-29 au soir (migration 210, webapp bâtie dans la cellule, image `mcp` reconstruite, manuel ; décision 1068) ; après **`ce1a65d6`** le 2026-11-29 (migrations 208 et 209, webapp bâtie dans la cellule, image `mcp` reconstruite, manuel ; décision 1035) ; après **`a297907d`** le 2026-11-28 au soir (migration 207, webapp bâtie dans la cellule, `functions` recréée, manuel ; décision 1015) ; après **`66a7bb3a`** le 2026-11-26 au matin (migrations 203, 204 et 206, webapp bâtie dans la cellule, image `mcp` reconstruite, runner, manuel ; décision 1003) ; après **`e550be2d`** le 2026-11-25 au soir (migrations 201 et 202, webapp bâtie dans la cellule, manuel, `rest` recréé ; décision 993) ; après **`ff2804ee`** le 2026-11-24, tard (aucune migration ; webapp bâtie dans la cellule, manuel ; décision 988) ; après **`3e0bdc47`** le 2026-11-24 au soir (migration 200, webapp bâtie dans la cellule, `mcp` reconstruit après la 200, manuel ; décision 987) ; après **`4d836b4e`** le 2026-11-24 (aucune migration ; webapp bâtie dans la cellule, `mcp` reconstruit, manuel ; décision 984) ; après **`377ac6e5`** le 2026-11-21 au soir (migrations 195 à 199, webapp bâtie dans la cellule, `functions` redémarré, manuel ; décision 977) ; après **`dd9ac2c3`** le 2026-11-21 (migrations 193 et 194, webapp bâtie dans la cellule, `mcp` reconstruit, manuel ; décision 962) ; après **`3df3bd7e`** le 2026-11-20 (migration 192, webapp bâtie dans la cellule, `mail-sync` reconstruit avec la boucle d'envoi, manuel ; décision 956) ; après **`39662806`** le 2026-11-19 (migrations 188 à 191, webapp bâtie dans la cellule, `mcp` reconstruit, manuel ; décision 950) ; après **`249813f1`** le 2026-11-18, seconde fenêtre (migrations 186 et 187, webapp bâtie dans la cellule, `mcp` reconstruit, manuel ; décision 941) ; après **`499cb253`** le 2026-11-18 (migration 185, `mcp` reconstruit, webapp bâtie dans la cellule, manuel ; décision 937) ; après **`1ccc1fbb`** le 2026-11-12 (migrations 183 et 184, `functions` recréé pour la fonction `ia`, `mcp` reconstruit, webapp bâtie dans la cellule, manuel ; décision 927) ; après **`08cc9091`** le 2026-11-11, seconde fenêtre (migrations 179 à 182, images `mail-sync` et `mcp`, webapp bâtie dans la cellule, manuel ; décision 925) ; après **`8ada0ab9`** le même jour (migrations 172 à 178, `clamav`, images `mail-sync` et `mcp`, `functions`, webapp bâtie dans la cellule, Caddy `crm-145`, manuel ; décision 922 — **la première livraison par condensé** : `/srv/crm` est désormais un clone git, détaché sur le condensé) ; après **`e15dd487`** le 2026-11-10 (migration 171 ; décision 896) ; après `315adc18` le même jour (migration 170, image `mail-sync`, manuel ; décision 894) ; après `b4e1b924` le même jour (webapp de `main` et manuel, aucune migration ; décision 880) ; après `dc24db3c` le 2026-11-06 (webapp de `main` et manuel, aucune migration ; décision 857) ; après `ae9888f9` le 2026-11-05 (migration 169, fonction `ia` par le redémarrage de `functions`, webapp de `main`, manuel ; décision 854) ; après `b9fa4d11` le même jour (migration 168, webapp de `main`, image `mcp`, manuel ; décision 852) ; après `a914f9b3` le 2026-11-04 (migration 167, webapp de `main`, manuel ; décision 845) ; après `6a190ad9` le même jour (migration 166, webapp de `main`, image `mcp`, manuel ; décision 843) ; après `d1dcff73` le même jour (migration 165, webapp de `main`, image `mcp`, manuel ; décision 840) ; après `1a6af590` le même jour (migration 164, webapp de `main`, manuel ; décision 836) ; après `52da28ac` le 2026-11-03 (migrations 162 et 163, webapp de `main`, image `mcp`, manuel ; décision 834) ; après `fbc71e59` le même jour (migration 161, webapp de `main`, manuel ; décision 828) ; après `e44d04aa` le même jour (migrations 150 à 160, webapp de `main`, images `mcp` et `mail-sync`, service `functions`, manuel) ; après `9e64cb73` le 2026-11-02 (migrations 144, 145, 148 et 149, image `mcp`, manuel) ; après `c7dd1e57` le 2026-11-01 (migration 143) ; après `98a6a032` le même jour (migration 142) ; après `a2bf617c` le même jour (image MinIO dérivée, INC-329 ; `minio` et `minio-createbucket` recréés) ; après `6d94d829` le même jour (archive déposée sans démarrage pour INC-327, la publication du manuel) ; après `6e7d6266` le même jour (fenêtre 106 à 141 : webapp, images `mcp` et `mail-sync` reconstruites, `functions` redémarré) ; après `8934079d` le 2026-10-26 ; après `a95e15f7` le 2026-10-24 (aucune migration ; image `mcp` reconstruite : `CRM-104` T6) ; après `62654375` le même jour (aucune migration ; image `mcp` reconstruite : `CRM-104` T5) ; après `bf45dc14` le même jour (aucune migration ; image `mcp` reconstruite : `CRM-104` T4) ; après `5e55a437` le même jour (migration 101, webapp et image `mcp` reconstruite : `CRM-114` T1 à T4) ; après `e4f8a8e5` le même jour (aucune migration ; image `mcp` reconstruite : `CRM-104` T3) ; après `20ad7541` le même jour (`CRM-104` T1) ; après `b57de7b5` le 2026-10-23, cinquième fenêtre (aucune migration ; image `mcp` reconstruite : `CRM-104` T2.b) ; après `0242d845` le même jour, quatrième fenêtre (aucune migration ; **image `mcp` reconstruite** : `CRM-104` T2.a, outils « Recettes » de `CRM-108`, `CRM-102` T6, `opentelemetry-api` 1.45.1) ; après `77b17fa1` le même jour, troisième fenêtre (migration 100 et webapp de `CRM-067` T1 à T3 ; image `mcp` non reconstruite) ; après `e9255249` le même jour, seconde fenêtre (migration 99, `CRM-109` T3, `CRM-110`, `CRM-103` T3 ; image `mcp` non reconstruite) ; après `8026e90e` le même jour (migrations 91 à 98, webapp et échangeur de session de `CRM-093`, `CRM-101` T6, `CRM-103`, `CRM-105`, `CRM-106`, `CRM-107`, `CRM-108`, `CRM-070`, `CRM-109` ; **l'image `mcp` n'est pas reconstruite** — elle reste celle du 2026-10-21) ; après `85d8bb7b` le 2026-10-21 (`CRM-101` T1 à T4 et `CRM-102` T1 à T4, migrations 89 et 90, service `mcp`), après **`7d819786`** — `CRM-099` T1 et T2, migration 88 —, après `521b3f5d` — `CRM-098` T1 à T4, migration 87, et la webapp de `CRM-100` —, après `38237656` — `CRM-097` T1 à T3, INC-266, INC-268, INC-270, migrations 83 à 86 —, après `2ff0c703` — `CRM-096`, migration 82 —, INC-262 et INC-263 — `09d3abcc` —, `CRM-095` et INC-258 à INC-261 — `796aa3c1`, migration 81 —, `CRM-094`, INC-254 et INC-255) |
| Assistant IA | **Clé remplacée le 2026-11-20** : l'ancienne était morte (clé « internal-crm » réémise à la passerelle après le 2026-10-23) ; la nouvelle, importée en console (secret) et `functions` recréé ; constaté : passe des pastilles sur le vrai modèle, `echecs: 0` (`docs/JOURNAL.md`, `CRM-141`, diagnostic du 2026-11-20 ; §8). Variables `OLLAMA_HOST`, `OLLAMA_CONTEXT_LENGTH` et secret `OLLAMA_API_KEY` **présents** dans la cellule et remis à `functions` (relevé du 2026-10-03, présence seule) ; `OLLAMA_MODEL` absent, d'où le défaut `gemma4:e2b` de Compose. Refusée le 2026-10-03 (403), la cellule est **autorisée par LeLabs** : `GET /functions/v1/ia/etat` rend `{"disponible":true,"modele":"gemma4:e2b"}` le 2026-10-11 (§2.9, geste 7) |
| Données | Un espace, « P2Enjoy CRM » (`crm`), réamorcé par la reprise `CRM-092`, et les données qu'y écrit le responsable — relevé du 2026-10-01, en lecture seule : 2 profils, 2 workflows dont celui de départ, 8 affaires ; aucun seed. La ligne `auth.users` de l'ancien compte invité reste, inerte |
| Route publique | `crm.lelabs.tech 8080 tls`, active : `https://crm.lelabs.tech`, certificat Let's Encrypt présenté par la Forge (décision 576) |
| Client OIDC `lelabs-crm` | Déclaré et créé au realm le 2026-09-23 à 16:08:44 (`docs/SSO-client-lelabs-crm.md`), **supprimé du realm avant le déploiement de `CRM-092`** : sonde `400` « Client non trouvé » le 2026-09-24 à 18 h, retrait confirmé par l'instantané de reprise du dépôt du SSO (décision 598). Sans effet sur le service : aucune connexion n'avait encore été faite, elle attend `CRM-092` (§3) |
| Client OIDC `lelabs-crm-serveur` | **Déclaré et créé** : sonde `302` vers `https://crm.lelabs.tech/auth/retour`, PKCE exigé, le 2026-09-24 (décision 598). Son secret est **saisi** dans la cellule (relu le 2026-09-24, présence seule, décision 599) ; `SSO_OIDC_CLIENT_ID` y vaut encore `lelabs-crm` (§2.5, étapes 2 et 3). **Redéclaré le 2026-10-21** (§2.14, geste 1) avec le retour du connecteur `https://crm.mcp.lelabs.tech/auth/callback` et `HORS_LIGNE=oui` : récapitulatif versé à `docs/SSO-client-lelabs-crm.md` §1, sonde `200` sur les deux retours |
| Plateforme (`CRM-101`) | Livrée le 2026-10-21 (§2.13). `CRM_SUPERADMINS_INITIAUX` posée ; **le drapeau est amorcé** : une ligne dans `superadmins` et l'entrée `superadmin_amorce` au journal de la plateforme, le 2026-10-20 à 23:04:00 UTC, à la première connexion du responsable après la livraison (relevé en lecture seule) |
| Connecteur MCP (`CRM-102`) | Livré le 2026-10-21 (§2.14) : service `mcp` sain, image construite dans la cellule, volume `p2enjoy-crm_mcp-etat` ; `https://crm.mcp.lelabs.tech` (route `crm.mcp.lelabs.tech 8080 tls`), origine publique dérivée par Compose. Registre vide au relevé : aucun compte, aucun droit, aucun appel. Seul outil livré : `crm_workspace_list` |
| Relais SMTP | **Sans objet depuis la reprise `CRM-092`** : GoTrue a quitté la pile ; `SMTP_HOST`, `SMTP_PORT`, `SMTP_ADMIN_EMAIL` et `ADDITIONAL_REDIRECT_URLS` restent dans la cellule, inertes, à retirer en console si souhaité |
| Reprise `CRM-092` | **Exécutée le 2026-09-24** (§2.5, §8) : migrations 74 à 79, client confidentiel `lelabs-crm-serveur`, GoTrue retiré, compte invité repris ; connexion réelle du responsable relue en base. Notes du Spark reproposées et acceptées (2026-09-25) |

## 2. Prérequis à provisionner avant le premier déploiement

Ces éléments ne sont pas fournis par le dépôt et exigent une action humaine.

### 2.1 Infrastructure

| Élément | Détail |
|---|---|
| Hôte | Docker et Compose v2, ressources dimensionnées pour la pile Supabase complète |
| Ports `80` et `443` | Libres sur l'hôte : ce sont les seuls que la production publie. `./runProd.sh` refuse de démarrer si l'un est tenu, en nommant son détenteur (`docs/JOURNAL.md`, décision 99) |
| Nom de domaine applicatif | Pour la webapp et l'API |
| Certificats TLS | Obtenus par Caddy, ou fournis manuellement |
| Stockage objet | Bucket S3 ou compatible, avec ses accès dédiés |
| Sauvegardes | Destination et planification définies avant la mise en service |
| **Clé racine de Vault** | `/etc/postgresql-custom/pgsodium_root.key`, porté par le volume `db-config`. **Hors de `PGDATA`** : à inclure explicitement dans le périmètre de sauvegarde, avec les mêmes précautions qu'un secret (`CRM-004`, `docs/DAT.md` §10) |

### 2.2 Messagerie

Le produit **lit des boîtes en IMAP** et n'expose aucun serveur SMTP entrant : aucun
enregistrement MX ni ouverture du port 25 n'est nécessaire.

| Élément | Détail |
|---|---|
| Domaine des adresses de card | Renseigné dans `workspaces.inbound_domain`, par exemple `crm.exemple.tld` |
| Boîte système | **Deux montages** (`CRM-123`, décision 804). Un domaine réservé aux affaires, dont une boîte catch-all reçoit tout le courrier ; ou un **motif d'alias** `<préfixe>*` sur un domaine existant — `app-*` par exemple —, remis à la boîte système, le préfixe des adresses d'affaire étant réglé à l'identique sur la fiche de l'espace (Plateforme). Accessible en IMAP |
| Identifiants IMAP de la boîte système | Saisis **dans l'application**, jamais dans un fichier du dépôt |
| SPF, DKIM, DMARC | À publier pour chaque domaine utilisé comme adresse d'expédition, faute de quoi les envois seront classés en indésirables |
| Quotas d'envoi | Vérifier les limites du fournisseur SMTP avant de configurer `daily_quota` |

### 2.3 Variables d'environnement

Toutes documentées dans `.env.example`. À produire spécifiquement pour la production, avec des
valeurs distinctes de celles du développement.

**Ces valeurs sont produites par un humain.** `./runProd.sh` n'amorce aucun fichier
d'environnement et n'invente aucun secret : il se contente de refuser de démarrer tant que le
fichier n'est pas conforme. Partir de `.env.example`, remplacer chaque valeur `CHANGE_ME_*`, et
positionner `P2ENJOY_ENV_PROFILE=prod`.

| Variable | Rôle | Obligatoire |
|---|---|---|
| `P2ENJOY_ENV_PROFILE` | Doit valoir `prod`. Garde de `./runProd.sh`, qui refuse un fichier de développement, et de `./resetMe.sh`, qui refuse de détruire un environnement qui n'est pas local | Oui |
| `POSTGRES_PASSWORD` | Mot de passe de la base | Oui |
| `JWT_SECRET` | Signature des jetons | Oui |
| `ANON_KEY`, `SERVICE_ROLE_KEY` | Clés d'API Supabase, dérivées de `JWT_SECRET` | Oui |
| `SECRET_KEY_BASE` | Secret de session de Realtime | Oui |
| `REALTIME_DB_ENC_KEY` | Chiffrement interne de Realtime | Oui |
| `API_EXTERNAL_URL`, `SUPABASE_PUBLIC_URL` | URL publiques | Oui |
| `GLOBAL_S3_BUCKET`, `GLOBAL_S3_ENDPOINT`, `GLOBAL_S3_PROTOCOL`, `GLOBAL_S3_FORCE_PATH_STYLE`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `REGION` | Stockage des pièces jointes | Oui |
| `S3_PROTOCOL_ACCESS_KEY_ID`, `S3_PROTOCOL_ACCESS_KEY_SECRET`, `STORAGE_TENANT_ID`, `STORAGE_FILE_SIZE_LIMIT` | Paramétrage du service Storage | Oui |
| ~~`SMTP_HOST`, `SMTP_PORT`, `SMTP_ADMIN_EMAIL`~~ | **Retirées par `CRM-092` T6** (décision 589) : courriels transactionnels de GoTrue, parti avec elles. Restées dans la cellule, elles sont inertes ; un import de la console ne les retire pas | — |
| `CRM_INBOUND_DOMAIN` | Domaine des adresses de card | Oui |
| `MAIL_MAX_ATTACHMENT_MB` | Borne d'ingestion des pièces jointes | Oui |
| `MAIL_MAX_MESSAGE_MB` | Borne d'un MESSAGE entier (taille annoncée avant téléchargement ; au-delà, seuls les en-têtes sont gardés), entier de 1 à 200, défaut 40 — `INC-393`, §2.98 | Non |
| `MAIL_SYNC_INTERNAL_TOKEN` | Jeton dédié à l'API interne de `mail-sync`, aléatoire, 32 caractères ou plus ; distinct de toute clé Supabase | Oui |
| `MAIL_SYNC_LOG_LEVEL` | Niveau JSONL de `mail-sync` parmi `DEBUG`, `INFO`, `WARNING`, `ERROR`, `CRITICAL` ; `INFO` recommandé | Non |
| `OLLAMA_HOST` | Serveur Ollama de LeLabs, `https://hôte:port` (`CRM-097`, à livrer) | Non — sans elle, l'assistant IA est indisponible |
| `OLLAMA_MODEL` | Modèle de génération, `gemma4:e2b` | Non — défaut `gemma4:e2b` |
| `OLLAMA_CONTEXT_LENGTH` | Fenêtre de contexte demandée au modèle, en jetons | Non — défaut `36864` |
| `OLLAMA_API_KEY` | **Secret** : clé du serveur Ollama, saisie en console du Spark ; la plage d'adresses de la cellule doit être autorisée côté serveur LLM | Non — vide, l'assistant IA est indisponible |
| ~~`DISABLE_SIGNUP`~~, ~~`PASSWORD_MIN_LENGTH`~~, ~~`ADDITIONAL_REDIRECT_URLS`~~ | **Retirées par `CRM-092` T6** (décision 589) : réglages de GoTrue. Le CRM ne connaît plus ni inscription ni mot de passe | — |
| `APP_DOMAIN` | Domaine servi par Caddy | Oui |
| `CADDY_ACME_EMAIL` | Adresse de contact pour l'émission des certificats | Oui |
| `APPLY_MIGRATIONS` | Doit valoir `false`, **et le rester** : c'est ce qui garantit qu'un lancement ordinaire, un redémarrage d'hôte ou le redéploiement d'un service ne migrent rien. La fenêtre de migration surcharge la valeur pour sa seule invocation et ne réécrit jamais le fichier (§3.1, `CRM-087`) | Oui |
| `STACK_RLIMIT_NOFILE` | Descripteurs de fichiers réclamés par Realtime ; défaut `10000`, à abaisser si la limite dure de l'hôte est inférieure | Non |
| `SSO_OIDC_ISSUER` | **Nouvelle variable (`CRM-091`).** Émetteur exact du SSO, `https://oauth.lelabs.tech/realms/lelabs` ; lu par l'échangeur de session depuis `CRM-092` (par GoTrue avant lui) et figé au build de la webapp | Oui |
| `SSO_OIDC_CLIENT_ID` | **Nouvelle variable (`CRM-091`), révisée par `CRM-092` (décision 586).** Identifiant du client OIDC **réellement créé** par le realm : le client **confidentiel** `lelabs-crm-serveur` à déclarer (`docs/SPEC-session-sso.md` §12), et non plus le client public `lelabs-crm`. Lu par l'échangeur de session et figé au build de la webapp | Oui |
| `OIDC_CLIENT_SECRET` | **Renommée le 2026-09-26 (décision 604)** : `SSO_OIDC_CLIENT_SECRET` jusque-là — même valeur, voir §2.6. **Introduite par `CRM-092`, décision 586.** Secret du client confidentiel, affiché une seule fois à l'administrateur du realm, **qui le pose lui-même** comme variable secrète de la cellule — il ne transite par aucun dépôt ni message. Remis au seul worker `session` | Oui |
| `SPARK_HTTP_PORT` | **Nouvelle variable (`CRM-090`).** Port de la cellule Spark servi en clair par Caddy, égal au port de la route ; défaut `8080`. Sans effet hors de la cellule | Oui dans la cellule |

**Deux variables du service `mail-sync` deviennent obligatoires avec `CRM-052`.** Le conteneur ne
recevait pas `SERVICE_ROLE_KEY` tant qu'il ne consommait aucune table ; il la reçoit désormais, et
**refuse de démarrer sans elle** — un service qui écouterait sans clé offrirait une route de test
qui ne peut pas aboutir, et rendrait une erreur de configuration en guise de diagnostic de
connexion. `SUPABASE_URL` doit désigner la passerelle **sur le réseau interne** ; aucun port publié
n'est employé. `MAIL_SYNC_IMAP_TIMEOUT_SECONDS` reste facultative, avec un défaut de 10 secondes, et
`MAIL_SYNC_SMTP_TIMEOUT_SECONDS` également, avec un défaut de **30**. Cette dernière ne doit jamais
être ramenée au niveau de la première : un serveur d'envoi applique couramment un délai de pénalité
sur un échec d'authentification, et le test rapporterait alors un mot de passe faux comme un
dépassement de délai (`docs/JOURNAL.md`, décision 318).

La liste exhaustive, développement compris, figure dans `.env.example`, où chaque variable est
documentée avec son rôle, son format et son caractère obligatoire. `scripts/verify-scripts.sh`
vérifie que ce gabarit couvre exactement les variables consommées par les fichiers Compose.

**Aucune opération de production pour `NPM_CA_FILE` (`CRM-015`).** Cette variable facultative ne
sert qu'au secret BuildKit de l'image Vite de développement. La production sert `webapp/dist`
construit sur l'hôte et `docker-compose.prod.yml` ne consomme ni `NPM_CA_FILE`, ni `npm_ca`.

Aucune clé de production n'est utilisée pour les tests. Aucun environnement local n'est relié en
écriture à la base de production.

### 2.4 Cellule Spark `crm` — la production réelle (`CRM-090`)

`docs/SPEC-deploiement-spark.md` décrit l'assemblage ; cette section dit **ce qu'un humain applique,
dans l'ordre**. Dans la cellule, aucun `.env` n'existe : les variables et les secrets sont posés par
la **console** du plan de contrôle dans `/etc/spark/env` et `/run/spark/secrets`, que
`./runProd.sh --spark` fusionne à chaque invocation. Le poste qui livre joint la cellule **par ses
adresses IP, jamais par un alias** (décision 603) : `SPARK_SSH_HOTE=<IP de la cellule>` (obligatoire)
et `SPARK_SSH_REBOND=ubuntu@<IP du rebond>`, lus dans la ligne `ssh -J` du §1 du dossier de cellule —
aucune adresse n'est écrite dans ce dépôt. Les gestes manuels s'écrivent de même :
`ssh -J ubuntu@<IP du rebond> spark-docker@<IP de la cellule> '…'`.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 0 | Créer le répertoire de l'application et le confier au compte de la pile | `root` de la cellule | `install -d -o spark-docker -g spark-docker /srv/crm` |
| 1 | Déposer le dépôt, sans build ni lancement | poste qui livre | `scripts/spark/livrer.sh --archive-seule` |
| 2 | Déposer les propositions de variables, de secrets et de route | `spark-docker`, dans la cellule | `cd /srv/crm && scripts/spark/proposer.sh` |
| 3 | Enregistrement DNS `crm.lelabs.tech` vers la Forge ; accepter la route `crm.lelabs.tech 8080 tls` — **`tls`, pas `clair`** : le mode dit ce que la Forge expose au public ; une route `clair` n'est servie qu'en `http://`, que le SSO refuse (décision 576). Pour la reproposer seule, secrets en service : `cd /srv/crm && scripts/spark/proposer.sh --route-seule` | propriétaire du Spark | console |
| 4 | Importer variables et secrets proposés. **Depuis `CRM-092`**, la seule valeur laissée en demande est `OIDC_CLIENT_SECRET`, que l'administrateur du realm saisit (étape 7) ; plus aucune variable SMTP n'est proposée | propriétaire du Spark | console ; les fichiers `.?` redeviennent vides une fois tranchés |
| 5 | Premier déploiement | poste qui livre | `scripts/spark/livrer.sh -- --migrate --premier-deploiement` |
| 6 | Vérifications | poste, en lecture seule | `scripts/spark/verifier.sh` — révision, santé, mémoire, ports, `/auth/v1/health` en `404` et aucun conteneur de GoTrue, API et échangeur de session par Caddy, disque, mode `tls` de la route active, accès `https://` public et sonde du client OIDC ; ce qui attend un geste extérieur est rendu « EN ATTENTE », jamais compté comme un succès. Puis le §5 ci-dessous |
| 7 | Déclarer le client OIDC **confidentiel** et saisir son secret dans la cellule, puis corriger `SSO_OIDC_CLIENT_ID` si le realm l'a renommé et relivrer | administrateur du realm, puis propriétaire du Spark | `docs/SPEC-session-sso.md` §12 (point 1) ; `docs/SSO-client-lelabs-crm.md` |
| 8 | Créer le premier espace et **attendre** son administrateur — **arbitré (décision 574)** : `--email martino@p2enjoy.studio --espace "P2Enjoy CRM" --slug crm` | opérateur, dans la cellule, sur instruction explicite | `scripts/spark/amorcer-espace.sh --email <adresse> --espace "<nom>" --slug <identifiant>` : espace, puis **attente** `admin` à l'adresse donnée ; aucun compte n'est créé (`CRM-092` T4) ; idempotent. La personne devient administratrice à sa première connexion LeLabs, adresse vérifiée et rôle `verified` exigés. Consigner l'opération au §8 |
| 9 | Accepter les trois notes du Spark (README, CONTRIBUTORS, INSTALL) | propriétaire du Spark | console ; déposées le 2026-09-23 depuis `docs/spark-notes/` par `ssh … 'cat > /etc/spark/notes/<NOM>.md.?' < docs/spark-notes/<NOM>.md` |

**Realtime ne se tire pas dans la cellule, et c'est mesuré** (décisions 571 et 575) : la cellule ne
dispose que de 65 536 UID, et l'image d'origine attribue des fichiers à l'UID 65534 — et y bascule
ses migrations par `sudo`. `scripts/spark/livrer.sh` construit sur le poste l'image dérivée
`p2enjoy/realtime-spark:v2.102.3`, où `nobody` porte l'UID 64000, et la charge dans la cellule quand
son **contenu** y diffère (décision 577) ; ne jamais lancer `docker pull supabase/realtime` dans la
cellule pour « réparer » : il échouera toujours.

**Le relais d'envoi — sans objet depuis `CRM-092` T6.** Il ne servait que les courriels
transactionnels de GoTrue, retiré. Pour mémoire, la Forge ferme `25`, `465` et `587` en sortie : un
relais futur devra employer un port de repli.

**Après un redémarrage de la cellule.** Le démon rootless repart seul et recrée les conteneurs avec
leur configuration enregistrée : la pile revient **sans** attendre `/run/spark/secrets`. Une
commande `./runProd.sh --spark` lancée avant que le plan de contrôle ait reposé ce fichier est
refusée, en le nommant : attendre, puis relancer.

**Ce que la cellule ne porte pas, et c'est écrit plutôt que tu** : ClamAV (mémoire) — une pièce
jointe reçue y reste `pending`, non téléchargeable ; les sauvegardes hors site — `age` n'y est pas
installé, et `scripts/backup.sh` le refuse sans repli (`CRM-080`).

### 2.5 Reprise `CRM-092` — le SSO LeLabs, seule identité (EXÉCUTÉE le 2026-09-24)

**À n'exécuter que sur instruction explicite du responsable**, l'ensemble dans une même fenêtre. Spécifiée
par `docs/SPEC-session-sso.md` §12 ; décisions 578, 579, 586, 589 et 590. Elle remplace GoTrue par le
client **confidentiel** `lelabs-crm-serveur` et l'échangeur de session, et reprend le compte invité de
l'amorçage du 2026-09-23 (§8), qui n'a jamais été connecté.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 0 | **Préalables chez LeLabs** — client serveur **créé le 2026-09-24** (sonde `302`, PKCE exigé ; décision 598), rôle `verified` de `martino@p2enjoy.studio` encore à confirmer : déclarer le client serveur (`CLIENTID=lelabs-crm-serveur`, `NOM=P2Enjoy CRM`, `TYPE=serveur`, `REDIRECT=https://crm.lelabs.tech/auth/retour`, `ROLE=verified`, `SECRET_VAR=SSO_OIDC_CLIENT_SECRET` — décision 592) ; s'assurer que `martino@p2enjoy.studio` a une adresse vérifiée et le rôle de realm `verified` | administrateur du realm `lelabs` | hors du dépôt. L'identifiant **retenu par le service** fait foi |
| 1 | Déposer le code, **sans build ni lancement** : la pile en service n'est pas touchée ; les fichiers supprimés depuis la révision déployée sont retirés | poste qui livre | `scripts/spark/livrer.sh --archive-seule` |
| 2 | **Reposer les demandes** : le client serveur et la demande de son secret, sans rien tirer (décision 590) | `spark-docker`, dans la cellule | `cd /srv/crm && scripts/spark/proposer.sh --demandes-seules` — la sortie nomme aussi les variables de GoTrue restées inertes |
| 3 | Importer `SSO_OIDC_CLIENT_ID` ; **saisir `OIDC_CLIENT_SECRET`**, affiché une seule fois par LeLabs, sans qu'il transite par aucun dépôt ni message | propriétaire du Spark ; le secret, par l'administrateur du realm | console. Les variables de GoTrue (`SMTP_*`, `ADDITIONAL_REDIRECT_URLS`, `DISABLE_SIGNUP`…) peuvent être retirées à la console : un import ne retire rien, et plus rien ne les lit |
| 4 | **Lecture seule d'abord** : l'espace `crm` ne porte que l'appartenance du compte invité — aucune card, aucun commentaire, aucune attente, aucune donnée | opérateur | `docker exec -i p2enjoy-db psql -U postgres -d postgres -At -c "select (select count(*) from public.workspace_members m join public.workspaces w on w.id = m.workspace_id where w.slug = 'crm'), (select count(*) from public.cards), (select count(*) from public.card_comments), (select count(*) from public.profiles)"` rend `1|0|0|1`. **Tout autre résultat arrête la reprise** |
| 5 | Prendre l'**instantané de VM** — seul retour arrière de la fenêtre (décision 489) | propriétaire de la cellule | console de l'hébergeur |
| 6 | Livrer et migrer : build de la webapp avec le nouveau client, migrations 74 à 79 (la 74 sous `supabase_admin`), fonction `session` et son environnement, Kong et Caddy recréés par leurs labels `crm-092` | poste qui livre, puis `spark-docker` dans la cellule | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `cd /srv/crm && ./runProd.sh --spark` : sur une pile en service, `--migrate` n'applique que les migrations et rend la main **sans redémarrer aucun service** (seul le premier déploiement enchaîne le démarrage) — la webapp neuve est alors servie par Caddy devant un échangeur, un Kong et un Caddy anciens. Mesuré le 2026-09-24 (§8) |
| 7 | **Arrêter et supprimer GoTrue et ses gabarits**, que `./runProd.sh` ne retire pas | `spark-docker`, dans la cellule | `docker rm -f p2enjoy-auth p2enjoy-auth-templates` |
| 8 | **Reprise du compte invité** : supprimer l'espace vide et le profil du compte invité — l'unique administrateur d'un espace ne peut être retiré autrement (`docs/SPEC-identite.md` §5), et le `sub` LeLabs n'est connu qu'à la première connexion —, puis réamorcer | opérateur, dans la cellule | **l'espace d'abord, puis le profil** — l'ordre inverse est refusé par la garde du dernier administrateur (mesuré le 2026-09-24 sur la base de développement, transaction annulée) : `docker exec -i p2enjoy-db psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c "begin; create temp table compte_invite on commit drop as select m.user_id from public.workspace_members m join public.workspaces w on w.id = m.workspace_id where w.slug = 'crm'; delete from public.workspaces where slug = 'crm'; delete from public.profiles where id in (select user_id from compte_invite); commit;"` puis `scripts/spark/amorcer-espace.sh --email martino@p2enjoy.studio --espace "P2Enjoy CRM" --slug crm` — il n'inscrit qu'une **attente** `admin`. La ligne `auth.users` du compte invité reste, inerte (§15 de la spécification). Consigner au §8 |
| 9 | Vérifier | poste, en lecture seule | `scripts/spark/verifier.sh` : `/auth/v1/health` en `404`, aucun conteneur de GoTrue, échangeur en `204` sans session, sonde du **nouveau** client (`302` et PKCE exigé). Puis le §5 |
| 10 | **Connexion réelle** de `martino@p2enjoy.studio` par « Se connecter avec LeLabs », puis relecture en base : attente consommée, `profiles.id` égal au `sub` LeLabs, appartenance `admin`, une session dans `public.sessions_sso` dont le jeton est chiffré (`v1.…`) ; aucun jeton LeLabs dans le stockage du navigateur | la personne, puis l'opérateur en lecture seule | `select id, full_name from public.profiles; select role from public.workspace_members; select count(*), bool_and(rafraichissement like 'v1.%') from public.sessions_sso;` |
| 11 | **Fait avant l'heure** : `lelabs-crm` a été supprimé le 2026-09-24, avant le déploiement (décision 598) ; le second avis à l'exploitant du SSO est sans objet. Consigne d'origine : après une connexion réelle réussie, **supprimer le client public `lelabs-crm`**, désormais sans emploi — onglet *Intégrations*, action **Supprimer** avec confirmation par frappe de l'identifiant. **Irréversible** : jamais avant cette connexion réussie, la production tournant sur lui jusque-là | administrateur du realm | hors du dépôt. **Prévenir l'exploitant du SSO à deux moments** — après la création de `lelabs-crm-serveur` (étape 0), puis après ce retrait — : il rapatrie et committe l'instantané de reprise du realm, faute de quoi une réinstallation recréerait un état périmé (message de l'agent du dépôt du SSO, 2026-09-24) |
| 12 | Reproposer les notes du Spark réécrites (`docs/spark-notes/`) — les précédentes décrivaient GoTrue et le relais SMTP | poste qui livre | `ssh -J ubuntu@<IP du rebond> spark-docker@<IP de la cellule> 'cat > /etc/spark/notes/<NOM>.md.?' < docs/spark-notes/<NOM>.md`, pour `README`, `CONTRIBUTORS` et `INSTALL` ; le propriétaire du Spark les accepte en console |

**Retour arrière.** Avant l'étape 6 : rien à défaire — l'archive déposée ne change pas la pile en service,
et les variables importées ne sont lues qu'au prochain démarrage. À partir de l'étape 6 : **restaurer
l'instantané de VM** de l'étape 5, puis relivrer la révision précédente ; les migrations 74 à 79 n'ont
pas de retour arrière pris isolément qui soit plus sûr (§3.2). Depuis la suppression de `lelabs-crm`
(décision 598), ce retour arrière rend une production **sans aucune connexion possible** — l'état
d'avant la reprise, où aucune connexion n'avait jamais été faite ; y redonner une connexion exigerait
de redéclarer un client public.

**Risques.** Une panne de LeLabs empêche toute nouvelle connexion, les sessions ouvertes survivant
jusqu'à leur prolongation. Un secret mal saisi fait rendre `service_indisponible` à l'ouverture de
session, sans autre effet : le corriger en console et recréer `functions`.

### 2.6 Le secret sous `OIDC_CLIENT_SECRET` — bascule directe (EXÉCUTÉE les 2026-09-26 et 27, sauf les gestes 6 et 8 du responsable)

**Décision 604**, `docs/SPEC-session-sso.md` §12 bis. Le code livré après cette opération ne lit plus que
`OIDC_CLIENT_SECRET` : **la variable doit exister dans la cellule AVANT la livraison**, sinon
`./runProd.sh --spark` refuse de démarrer (variable obligatoire absente) — ou, si elle existait vide, la
connexion tombe. Aucune migration.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Déposer la **demande vide** `OIDC_CLIENT_SECRET` dans `/run/spark/secrets.?`, étiquetée | poste, par les IP | écriture de la seule demande ; aucun secret n'est tiré ni lu |
| 2 | Y saisir **la même valeur** que `SSO_OIDC_CLIENT_SECRET` — aucun nouveau secret n'est émis chez LeLabs | responsable | console du Spark |
| 3 | Vérifier que les deux valeurs sont égales, sans en afficher aucune | poste, lecture seule | comparaison dans la cellule, qui ne rend que « égales » ou « différentes » |
| 4 | Livrer la révision qui lit le nouveau nom ; `functions` est recréé par le changement d'environnement | poste, par les IP | `scripts/spark/livrer.sh` |
| 5 | Vérifier, puis **connexion réelle** | poste, puis responsable | `scripts/spark/verifier.sh` ; « Se connecter avec LeLabs » |
| 6 | Retirer `SSO_OIDC_CLIENT_SECRET`, désormais inerte | responsable | console du Spark |
| 7 | Prévenir l'agent du dépôt du SSO, qui normalise l'attribut du client `lelabs-crm-serveur` | poste | message |
| 8 | Reproposer la note `CONTRIBUTORS` du Spark, qui nomme désormais `OIDC_CLIENT_SECRET` | poste, puis responsable | `docs/spark-notes/CONTRIBUTORS.md` déposée en `.?`, acceptée en console |

**Retour arrière** : avant l'étape 6, relivrer la révision précédente suffit — l'ancien nom est encore
là. Après, recopier la valeur sous l'ancien nom avant de relivrer.

### 2.7 `CRM-094` — le workflow de départ et le guide flottant (EXÉCUTÉE le 2026-09-28 ; geste 4 constaté le 2026-10-01)

`docs/SPEC-onboarding.md` §10, `docs/SPEC-workflow-engine.md` §7 quater ; décisions 606 et 607. Une
migration, pure addition d'une fonction ; aucune variable, aucun service nouveau. La webapp des tranches
T2 et T3 — six étapes, guide flottant, écrans qui se relisent — part dans la **même** livraison : le
signal entre écrans vit dans le navigateur, il n'ajoute rien à la cellule.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Instantané de VM, avant la fenêtre de migration (§3.1) | propriétaire de la cellule | console de l'hébergeur |
| 2 | Livrer et migrer — la 80 seule est en attente | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` dans la cellule (§2.5, étape 6) |
| 3 | Vérifier, puis les contrôles de la ligne 80 du §3.2 | poste, lecture seule | `scripts/spark/verifier.sh` |
| 4 | Depuis le guide flottant : « Créer le workflow de départ », puis le premier channel du premier track | le responsable | l'application |

**Retour arrière** : la 80 se retire par sa ligne du §3.2 ; les workflows posés restent, ce sont des
données.

### 2.8 `CRM-095` — créer une affaire depuis le board (EXÉCUTÉE le 2026-09-29 ; geste 4 constaté le 2026-10-01)

`docs/SPEC-cards.md` §18, `docs/SPEC-onboarding.md` §10.7 ; décision 609. Une migration, pure addition
d'une fonction ; aucune variable, aucun service nouveau. La webapp de l'unité — le bouton « Nouvelle
affaire », son formulaire, le guide qui mène au board, et les correctifs d'interface INC-258 à INC-260
(décisions 611 et 612) — part dans la **même** livraison que la 81 : sans elle, le bouton appellerait une
fonction absente.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Instantané de VM, avant la fenêtre de migration (§3.1) | propriétaire de la cellule | console de l'hébergeur |
| 2 | Livrer et migrer — la 81 seule est en attente | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` dans la cellule (§2.5, étape 6) |
| 3 | Vérifier, puis les contrôles de la ligne 81 du §3.2 | poste, lecture seule | `scripts/spark/verifier.sh` |
| 4 | Depuis le guide : « Ouvrir le board et créer l'affaire », puis « Nouvelle affaire » — la fiche s'ouvre | le responsable | l'application |

**Retour arrière** : la 81 se retire par sa ligne du §3.2, avec la révision précédente de la webapp ; les
affaires créées restent, ce sont des données.

### 2.9 `CRM-097` — l'assistant IA, avec INC-266, INC-268 et INC-270 (EXÉCUTÉE ; geste 7 constaté le 2026-10-11, génération réelle à constater par le responsable)

`docs/SPEC-ia.md` §11 à §13, `docs/SPEC-deploiement-spark.md` §4.3 et §4.4 ; décisions 617 à 620. Quatre
migrations — **83 à 86**, appliquées d'une traite par le registre (§3.1) —, la fonction `ia`, la webapp de T2 et T3,
et la reconstruction de `mail-sync` (INC-266). Les variables `OLLAMA_*` sont **facultatives** : sans elles,
l'assistant se déclare indisponible et rien d'autre ne change. Elles sont donc proposées **après** la livraison,
par le `proposer.sh` livré.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Instantané de VM, avant la fenêtre de migration (§3.1) | propriétaire de la cellule | console de l'hébergeur |
| 2 | Livrer et migrer — les 83 à 86 sont en attente | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` dans la cellule (§2.5, étape 6) |
| 3 | Reconstruire `mail-sync` (INC-266) : `up -d` ne reconstruit pas une image présente | cellule | `bash -c 'source scripts/lib/env.sh; ENV_FILE=$(spark_env_merge); docker compose --env-file "$ENV_FILE" "${SPARK_COMPOSE[@]}" up -d --build --no-deps mail-sync'` depuis `/srv/crm` |
| 4 | Vérifier, puis les contrôles des lignes 83 à 86 du §3.2 ; l'assistant répond « indisponible : cle_absente » | poste, lecture seule | `scripts/spark/verifier.sh` ; registre relu : 86 lignes |
| 5 | Proposer l'assistant IA | cellule | `scripts/spark/proposer.sh --assistant-ia --ollama-host https://…` — l'URL du serveur Ollama de LeLabs ; aucune valeur affichée |
| 6 | Importer les trois variables, **saisir `OLLAMA_API_KEY`**, et faire autoriser la plage d'adresses de la cellule par le serveur LLM de LeLabs | propriétaire de la cellule | console du Spark ; LeLabs |
| 7 | Recréer `functions` avec la clé, puis constater `GET /functions/v1/ia/etat` → `disponible` | cellule, puis poste en lecture seule | `./runProd.sh --spark` (Compose recrée ce dont l'environnement change) |

**État au 2026-10-03.** Gestes 1 à 4 exécutés (§8). **Geste 5 sans objet** : la cellule portait déjà `OLLAMA_HOST`,
`OLLAMA_CONTEXT_LENGTH` et une clé `OLLAMA_API_KEY` non vide — relevé de présence seule ; `OLLAMA_MODEL`, absent, prend
le défaut `gemma4:e2b` de Compose, la valeur attendue. **Geste 6 en attente** : le serveur LLM répond **403 « origine
non autorisée pour cette clé »** à une sonde faite depuis la cellule, la clé jamais affichée. LeLabs autorise le **nom**
`crm.lelabs.tech` ; mesuré le 2026-10-03 : l'adresse de sortie de la cellule est bien celle vers laquelle ce nom résout,
mais son nom inverse est celui de l'hébergeur, et aucun en-tête (`Origin`, `Referer`, `X-Forwarded-Host`) ne change la
réponse. LeLabs doit donc autoriser l'**adresse** vers laquelle `crm.lelabs.tech` résout (`dig +short crm.lelabs.tech`),
ou résoudre le nom au moment du contrôle (`docs/JOURNAL.md`, diagnostic du 2026-10-03). **Geste 7** suivra : aucune recréation n'est nécessaire, la clé étant déjà
remise au conteneur ; il reste à constater `disponible`, puis une génération par le responsable.

**Retour arrière** : par l'instantané si la fenêtre échoue (§6) ; après la fenêtre, chaque migration se retire par sa
ligne du §3.2, dans l'ordre inverse — la 86 d'abord. Les workflows créés ou modifiés par des acceptations restent :
ce sont des configurations, et chaque modification a son point de retour.

### 2.10 `CRM-100` — « Nouveau channel » depuis le track, et l'aller-retour vers l'éditeur de workflows (GESTES 1 ET 2 EXÉCUTÉS le 2026-10-11 par la livraison du §2.11 ; geste 3 à constater par le responsable)

`docs/SPEC-administration-arborescence.md` §13, `docs/DESIGN_SYSTEM.md` §5.55 ; décision 623. **Webapp seule** : aucune
migration, aucune variable, aucun service nouveau, aucun droit changé — la création d'un channel et celle d'un workflow
sont les écritures existantes, sous les mêmes politiques. La lecture du track par sa route demande une colonne de plus,
`workspace_id`, déjà lisible par tout membre. La baseline de migrations ne bouge pas.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer la webapp — aucune migration en attente pour cette unité | poste, par les IP | `scripts/spark/livrer.sh` (sans `--migrate`), `./runProd.sh --spark` enchaîné par le script |
| 2 | Vérifier | poste, lecture seule | `scripts/spark/verifier.sh` |
| 3 | Ouvrir un track : « Nouveau channel » paraît dans la barre d'onglets ; ouvrir le formulaire, cliquer « Nouveau workflow », constater l'éditeur création ouverte et le bandeau « Revenir au nouveau channel », puis revenir — le formulaire est rempli. **Annuler** : aucun channel ni workflow n'est créé pour la preuve | le responsable | l'application |

**Retour arrière** : la révision précédente de la webapp. Les channels et workflows créés entre-temps restent : ce sont
des données ordinaires, créées par les écritures existantes.

### 2.11 `CRM-098` — la saisie de temps et le coût du personnel (GESTES 1 À 3 EXÉCUTÉS le 2026-10-11 ; geste 4 à constater par le responsable)

`docs/SPEC-temps.md`, `docs/DESIGN_SYSTEM.md` §5.54 ; décision 621. **Une migration, la 87**, et la webapp (l'écran
« Temps », Réglages ▸ « Coût du personnel », la série « Personnel »). Aucune variable, aucun service, aucune fonction
Edge nouvelle. La livraison emporte aussi la webapp de `CRM-100` (§2.10), déjà sur la branche.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Instantané de VM, avant la fenêtre de migration (§3.1) | propriétaire de la cellule | console de l'hébergeur |
| 2 | Livrer et migrer — la 87 est en attente | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` dans la cellule |
| 3 | Vérifier ; registre relu : 87 lignes, empreinte de la 87 égale à celle du dépôt ; refus anonyme sur `saisies_temps` (`401`) | poste, lecture seule | `scripts/spark/verifier.sh` |
| 4 | Donner une première version de coût, saisir une journée dans « Temps », la relire dans le « Rapport mensuel » | le responsable | l'application |

**Retour arrière** : par l'instantané si la fenêtre échoue (§6) ; après la fenêtre, par la ligne 87 du §3.2. La webapp
précédente ignore les deux tables : revenir à elle seule ne casse rien.

**INC-333, le mois du rapport (2026-11-01, décision 801) — webapp seule, en attente de la prochaine livraison.** La
navigation de mois remplace le champ `type="month"` du rapport et du bloc « Coût du personnel » d'un track. Aucune
migration, aucune variable, aucun service. **Le geste 4 s'y étend** : dans **Firefox**, ouvrir « Temps ▸ Rapport
mensuel », passer au mois précédent, recharger la page (le mois reste), puis revenir par « Ce mois-ci ». Faire de même
sur le bloc « Coût du personnel » de l'écran de coûts d'un track. Retour arrière : la webapp précédente seule.

### 2.12 `CRM-099` — plusieurs coûts réels par ligne de coût, jusqu'à « Soldé » (GESTES 1 À 4 EXÉCUTÉS le 2026-10-11 ; geste 5 à constater par le responsable)

`docs/SPEC-costs.md` §2.3 bis, `docs/DESIGN_SYSTEM.md` §5.31 bis ; décision 622. **Une migration, la 88**, qui
**reprend des données**, et la webapp (onglet « À saisir », fiche d'une affaire, détail d'un budget). Aucune variable,
aucun service nouveau. **Ordre** : migration et webapp ensemble — l'ancienne webapp écrivait `actual_cost`, que la 88
refuse ; la nouvelle lit `card_cost_actuals`, que l'ancienne base n'a pas.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Instantané de VM, avant la fenêtre de migration (§3.1) — **la 88 transforme des données** | propriétaire de la cellule | console de l'hébergeur |
| 2 | Relever, en lecture seule, le nombre de lignes de coût dont le réel est connu | poste, lecture seule | `select count(*) from card_costs where actual_cost is not null` |
| 3 | Livrer et migrer — la 88 est en attente | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` dans la cellule |
| 4 | Vérifier ; registre à 88 lignes, empreinte de la 88 égale au dépôt ; autant de réels repris que de lignes relevées au geste 2, chaque `actual_cost` égal à la somme de ses réels, aucune ligne soldée | poste, lecture seule | `scripts/spark/verifier.sh` ; requêtes en lecture seule |
| 5 | Ajouter un réel à une ligne depuis la fiche d'une affaire, puis solder une ligne dans l'onglet « À saisir » | le responsable | l'application |

**Conséquence visible, voulue (décision 622, point 3)** : les lignes dont le réel était déjà saisi **reviennent dans
l'onglet « À saisir »** jusqu'à ce qu'on les solde — y compris celles où « 0 » avait été saisi pour dire « rien
dépensé ».

**Retour arrière** : par l'instantané si la fenêtre échoue (§6) ; après la fenêtre, par la ligne 88 du §3.2, **puis**
la webapp précédente — jamais la webapp seule.

### 2.13 `CRM-101` — la plateforme et son superadministrateur (GESTES 1 À 4 EXÉCUTÉS le 2026-10-21 ; geste 5 : drapeau amorcé constaté en base, l'écran reste à constater par le responsable)

`docs/SPEC-plateforme.md` ; décision 627. **Ce qui sera livré :**

- **une migration, la 89** ;
- **la fonction Edge `session`**, révisée : elle amorce le superadministrateur et révise l'admission ;
- **la webapp**, avec l'écran `/plateforme` ;
- **une variable facultative**, `CRM_SUPERADMINS_INITIAUX`.

Les gestes ci-dessous ont été exécutés le 2026-10-21 sur l'instruction du responsable (« livre ») ; le relevé est au §8.
Le geste 1 a été écrit à la main dans la proposition de la cellule, faute d'option de `proposer.sh` (INC-276).

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Poser `CRM_SUPERADMINS_INITIAUX` (l'adresse LeLabs du responsable) dans `/etc/spark/env`, **par saisie directe** : aucune option de `scripts/spark/proposer.sh` ne la propose — une adresse ne se devine pas (INC-276, tranché le 2026-11-25) | propriétaire du Spark | console, éditeur de la variable de la cellule |
| 2 | Instantané de VM, avant la fenêtre de migration (§3.1) | propriétaire de la cellule | console de l'hébergeur |
| 3 | Livrer et migrer : la 89, la fonction `session` et la webapp | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` dans la cellule |
| 4 | Vérifier : registre à 89 lignes, refus anonyme de `plateforme_espaces` | poste, lecture seule | `scripts/spark/verifier.sh` |
| 5 | Se connecter : le drapeau est amorcé, et `/plateforme` liste les espaces | le responsable | l'application |

**Retour arrière.** Par l'instantané si la fenêtre échoue. Après la fenêtre, par la ligne 89 du §3.2, puis la
fonction `session` et la webapp précédentes.

**`CRM-101` T6, à livrer** (l'onglet « Utilisateurs », arbitrage A6) : la migration **93** et la webapp. Gestes :
instantané, puis `scripts/spark/livrer.sh -- --migrate --instantane-verifie` ; vérifier que la 93 est inscrite au
registre et que la fonction est refusée sans session. Constat du responsable : l'onglet liste les utilisateurs. L'amorçage n'écrit qu'une ligne et le journal : les retirer n'enlève
aucune donnée métier.

### 2.14 `CRM-102` à `CRM-104` — le connecteur MCP (`CRM-102` : GESTES 1 À 5 EXÉCUTÉS le 2026-10-21 ; geste 6 à constater par le responsable ; `CRM-103` et `CRM-104` restent à livrer)

`docs/SPEC-mcp.md` §15 ; décision 627. **Ce qui sera livré :**

- **une migration, la 90**, puis celle des RPC d'administration de `CRM-103` ;
- **un service nouveau**, `mcp`, avec un volume `mcp-etat` ;
- **un bloc d'hôte Caddy** ;
- **des variables :** `CRM_MCP_HOTE`, qui allume le connecteur (vide, il reste éteint), et les facultatives de
  `docs/SPEC-mcp.md` §10 ; `CRM_MCP_ORIGINE_PUBLIQUE` n'est jamais posée à la main, Compose la dérive.

**Les préalables sont des gestes extérieurs au dépôt.**

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Renvoyer la déclaration **complète** du client confidentiel `lelabs-crm-serveur` — le texte exact est au §3.2 de `docs/SPEC-mcp.md` : les deux `REDIRECT` (l'URL absente d'une redéclaration est retirée), `ACCUEIL`, `ROLE=verified`, `HORS_LIGNE=oui` ; le secret n'est ni retouché ni réémis (`docs/SSO.md`, « Changer une intégration déjà créée ») | administrateur du realm LeLabs | `https://oauth.lelabs.tech/verification/`, onglet *Intégrations* |
| 2 | DNS `crm.mcp.lelabs.tech` vers la Forge, et route `crm.mcp.lelabs.tech 8080 tls` vers la cellule `crm`. **La possibilité d'une seconde route vers la même cellule est à confirmer** (`docs/SPEC-mcp.md` §2.2) | propriétaire du Spark | console de la Forge ; proposition par `scripts/spark/proposer.sh --connecteur-mcp`, qui propose aussi le geste 3 |
| 3 | Poser `CRM_MCP_HOTE=crm.mcp.lelabs.tech` : elle active le service `mcp` (profil Compose) et l'aiguillage de Caddy ; Compose en dérive `CRM_MCP_ORIGINE_PUBLIQUE` (`docs/SPEC-mcp.md` §2.1, §10). Sans elle, le connecteur reste éteint et ne reçoit aucun secret | propriétaire du Spark | console ; proposition par `scripts/spark/proposer.sh --connecteur-mcp` |
| 4 | Instantané, puis livrer et migrer (la 90, **après** la 89 de `CRM-101`, dont elle emploie `app.amorcer_superadmin` et `app.est_superadmin_pour`), et démarrer le service `mcp` | poste, puis cellule | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, **puis** `./runProd.sh --spark` |
| 5 | Vérifier : `GET https://crm.mcp.lelabs.tech/pret` rend `200`, `POST /mcp` sans jeton rend `401` avec `resource_metadata`, et le refus de redirection d'un client non listé | poste, lecture seule | `scripts/spark/verifier.sh`, qui porte **depuis `CRM-102` T5** (2026-10-24, décision 683) les contrôles du connecteur faits à la main les 2026-10-21 et 2026-10-23 : conteneur présent, `/pret` par Caddy depuis la cellule avec l'en-tête `Host`, route `tls`, puis par la route publique `/pret`, `401` et `resource_metadata`, retour non listé refusé, `/plateforme` en `302` (`docs/SPEC-deploiement-spark.md` §7, point 7). Chaque exécution consomme un enregistrement du quota de la garde pour l'adresse du poste. **Première exécution réelle à la prochaine livraison** : rien n'est à déployer pour ce contrôle, qui s'exécute sur le poste |
| 6 | Ajouter le connecteur dans Claude ou ChatGPT, se connecter avec « Stay signed in », poser une matrice dans `/plateforme`, puis voir l'appel au journal. **Tant que `CRM-103` n'est pas livré**, aucun écran ne pose de matrice : seul un superadministrateur, qui la franchit, peut appeler `crm_workspace_list` ; tout autre compte voit « Droits en attente » | le responsable | l'assistant et l'application |

**État au 2026-10-21, relevé en lecture seule après les gestes du propriétaire du Spark** : `CRM_MCP_HOTE` et
`CRM_SUPERADMINS_INITIAUX` **importées** dans `/etc/spark/env`, route `crm.mcp.lelabs.tech 8080 tls` **acceptée**, plus
aucune proposition pendante ; DNS `crm.mcp.lelabs.tech → 51.158.54.202` **publié** (résolveurs publics) ; certificat TLS
de la Forge **valide** pour ce nom ; l'hôte mène encore à la webapp, l'aiguillage n'étant pas livré (`/srv/crm` à
`7d819786`). **Reste à faire chez LeLabs (geste 1)** : la sonde du point d'autorisation rend `400 Paramètre invalide :
redirect_uri` pour `https://crm.mcp.lelabs.tech/auth/callback` — la redéclaration n'est pas appliquée —, et `302` pour le
retour de la webapp, inchangé. Reste aussi l'instantané, puis la livraison (geste 4).

**Geste 1 constaté le 2026-10-21, en lecture seule.** Le responsable a transmis le récapitulatif `llms.txt` du
service pour `lelabs-crm-serveur` : les deux `redirect_uri`, les deux origines web, `offline_access` parmi les portées,
PKCE S256 obligatoire, aucune `post_logout_redirect_uri`. La sonde du point d'autorisation (PKCE S256, portée
`openid offline_access`) le confirme : `200` pour `https://crm.mcp.lelabs.tech/auth/callback` et pour
`https://crm.lelabs.tech/auth/retour`, `400 Paramètre invalide : redirect_uri` pour une adresse témoin non déclarée
(`https://crm.mcp.lelabs.tech/auth/autre`). La découverte publie `offline_access` et `S256`. Le mandataire transmet
PKCE S256 en amont : le client du realm de développement l'impose aussi, et le parcours OAuth y passe.

**Gestes 4 et 5 exécutés le 2026-10-21** sur l'instruction du responsable (« livre ») : révision `85d8bb7b`, migrations 89
et 90, service `mcp` démarré et sain. Relevé complet au §8.

**`CRM-103` T1, en base seulement** : la migration **94** (quatre fonctions d'administration, et la clé de
`mcp_droits.sub` vers `profiles`, D9). Elle peut partir avec la 93 ; l'écran qui la sert vient avec `CRM-103` T2. Avant la
fenêtre, relever en lecture seule `select count(*) from mcp_droits d where not exists (select 1 from profiles p where
p.id = d.sub)` : c'est le nombre de droits que la migration retirera, et que son `raise notice` écrira.

**Revue de sécurité du 2026-10-23, à livrer avec la même reconstruction** : l'image `mcp` embarque
`opentelemetry-api` 1.45.1 au lieu de 1.45.0 (CVE-2026-114603). Aucun autre geste : la reconstruction explicite de
l'image, prévue ci-dessous pour T6, l'emporte.

**`CRM-102` T6, à livrer** (le lien de l'accueil et les redirections `/plateforme` et `/admin`, `docs/SPEC-mcp.md` §2.2) :
aucune migration, aucune variable nouvelle — `SITE_URL` est déjà posée dans la cellule (`https://crm.lelabs.tech`,
relevée en lecture seule le 2026-10-21). Gestes : `scripts/spark/livrer.sh` **sans** `--migrate`, puis la
**reconstruction explicite** de l'image `mcp` (§4 : `up -d` ne reconstruit pas une image présente) ; vérifier ensuite
que `https://crm.mcp.lelabs.tech/plateforme` rend `302` vers `https://crm.lelabs.tech/plateforme`.

**`CRM-104` T7, à livrer sur instruction du responsable** (la famille `messagerie` : `crm_card_mail_list`, `crm_mail_get`,
`crm_mail_send`, `docs/SPEC-mcp.md` §9.2 *decies*, décision 684) : aucune migration — la famille est dans la liste fermée
depuis la 90 —, aucune variable nouvelle. Gestes : `scripts/spark/livrer.sh` **sans** `--migrate`, puis la
**reconstruction explicite** de l'image `mcp` (§4). Vérifier ensuite que le module `messagerie` est présent dans le
conteneur et que `/mcp` sans jeton rend `401`. **Constat du responsable** : un assistant connecté, la case
`messagerie:ajouter` cochée, lit le fil d'une affaire et y envoie un email — un envoi réel, qui sort du CRM : l'outil le
dit (`destructiveHint`) et l'assistant demande confirmation. Retour arrière : reconstruire l'image de la révision
précédente.

**Avant cela, propositions déposées dans la cellule, rien n'était importé.** Sur instruction du responsable,
`/etc/spark/env.?` porte `CRM_MCP_HOTE=crm.mcp.lelabs.tech` (geste 3) et `CRM_SUPERADMINS_INITIAUX=martino@p2enjoy.studio`
(geste 1 du §2.13, écrit à la main faute d'option de `proposer.sh` : INC-276), et `/etc/spark/routes.?` la route
`crm.mcp.lelabs.tech 8080 tls` (geste 2). Déposées par `proposer.sh --connecteur-mcp` de `HEAD`, extrait dans un
répertoire temporaire de la cellule puis retiré : `/srv/crm` est resté à la révision `7d819786`. Le DNS de
`crm.mcp.lelabs.tech` n'existe pas encore (relevé le 2026-10-21) ; il vise `51.158.54.202`, comme `crm.lelabs.tech`.

**Retour arrière.** Arrêter le service `mcp` et retirer le bloc d'hôte. La 90 n'est lue par rien d'autre que le
connecteur : la garder ne gêne pas la webapp.

### 2.15 `CRM-105` — la description en infobulle (EXÉCUTÉE le 2026-10-23 avec la fenêtre des migrations 91 à 98)

`docs/DESIGN_SYSTEM.md` §5.58 ; décision 629. **Webapp seule** : aucune migration, aucune variable, aucun service
nouveau, aucun droit changé. Quatre lectures demandent une colonne de plus, `description`, déjà lisible sous les mêmes
politiques. La baseline de migrations ne bouge pas. Le seed n'est pas joué en production : les descriptions de
production sont celles que les administrateurs ont saisies dans l'arborescence.

**Elle ne se livre plus seule — relevé le 2026-10-23.** `CRM-105` ne demande aucune migration, mais la webapp de `main`
qui la porte contient aussi `CRM-093`, `CRM-101` T6 et `CRM-103`, dont les écrans lisent les migrations **91 à 94**,
absentes de la production (§3). Livrer cette webapp sans `--migrate` mettrait en ligne des écrans qui lisent des
colonnes et des fonctions que la base n'a pas. `CRM-105` part donc avec la **prochaine livraison de `main`**, dans la
fenêtre qui applique les migrations en attente (§3.1), sur l'instruction du responsable ; seul le geste 3 ci-dessous
lui est propre.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer la webapp **avec** la fenêtre des migrations en attente (§3.1) — aucune migration propre à cette unité | poste, par les IP | `scripts/spark/livrer.sh --migrate`, après l'instantané, `./runProd.sh --spark` enchaîné par le script |
| 2 | Vérifier | poste, lecture seule | `scripts/spark/verifier.sh` |
| 3 | Survoler la pilule d'un track dont la description est renseignée dans Réglages ▸ Arborescence : la bulle paraît à sa droite, nom puis description ; `Échap` la ferme | le responsable | l'application |

**Retour arrière** : la révision précédente de la webapp. Aucune donnée n'est écrite par cette unité.

### 2.16 `CRM-108` — recettes d'une affaire et rapport de rentabilité (MIGRATION 95 ET WEBAPP EXÉCUTÉES le 2026-10-23 ; l'image `mcp` des outils « Recettes » reste à reconstruire)

`docs/SPEC-recettes.md` ; décision 632. **Spécifiée le 2026-10-23, aucun code encore.** Ce qu'elle demandera, écrit ici
avant le code pour que le contrat ne dérive pas :

- **la migration `0095_recettes.sql`** (T2) — deux tables neuves, un déclencheur sur `cards` (devise verrouillée par les
  recettes), une colonne calculée, la fonction `rentabilite_affaires`, et la huitième famille `recettes` du connecteur
  (le `check` de `mcp_droits`, `mcp_autorise`, `mcp_compte`, `mcp_poser_droits`). Aucune donnée existante réécrite.
  Elle se range dans la fenêtre de migrations (§3.1), après les 91 à 94, avec instantané ;
- **la webapp** reconstruite (écran « Rentabilité », blocs de la fiche, matrice du connecteur) ;
- **le service `mcp`** reconstruit (famille `recettes`, huit outils) — seulement si le connecteur est allumé
  (`CRM_MCP_HOTE` posée) ;
- **aucune variable d'environnement, aucun secret.**

**Retour arrière** (à détailler avec la migration) : la révision précédente de la webapp et du service ; la `0095` se
retire par sa ligne du §3.2, refusée tant qu'un droit `recettes` existe dans la matrice. Les lignes de recette saisies
entre-temps seraient perdues avec les tables : l'instantané de la fenêtre les garde.

### 2.17 `CRM-093` — l'interface n'offre plus les gestes que le serveur refuse (EXÉCUTÉE le 2026-10-23 : migrations 91 et 92 et webapp)

**Différée par le responsable le 2026-10-23 (décision 633)** : `main` ne part qu'une fois `CRM-106`, `CRM-107` et
`CRM-108` terminées. L'instantané confirmé ce jour-là sera redemandé au moment d'ouvrir la fenêtre.

`docs/SPEC-droits-interface.md` ; décision 628 ; INC-279 à INC-281. **Migrations 91 et 92** (§3.2) : quatre colonnes
calculées, `security invoker`, aucune table, politique ni donnée touchée. **Webapp** : chaque écran lit sa capacité sur
la ligne que la base rend, et une commande refusée reste montée, désactivée, avec son motif. Aucune variable, aucun
service nouveau, aucun droit changé : la règle reste la politique ; les colonnes ne sont qu'une aide d'affichage.

**Ordre.** Les migrations précèdent la webapp, dans la même fenêtre (§3.1) : livrée sans elles, la webapp lirait des
colonnes absentes — ses lectures de capacité tomberaient en erreur, donc en capacité « inconnue », commandes offertes
comme avant : une dégradation sans casse, mais pas la livraison attendue. `CRM-093` part avec la prochaine livraison
de `main`, sur l'instruction du responsable et après la confirmation de l'instantané.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer `main` **avec** la fenêtre des migrations en attente (§3.1), 91 et 92 comprises | poste, par les IP | `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, après l'instantané confirmé, puis `./runProd.sh --spark` |
| 2 | Vérifier en lecture seule : avec un jeton `viewer` de production, `GET /rest/v1/workspaces?select=administration_permise,edition_permise` rend `false/false`, et `GET /rest/v1/channels?select=id,ecriture_permise` ne rend pas `true` partout | poste, lecture seule | `scripts/spark/verifier.sh`, puis la requête |
| 3 | Ouvrir un channel où l'on ne peut pas écrire : « Nouvelle affaire » est grisée, un bandeau dit pourquoi ; dans Réglages, « Coût du personnel » est un texte pour qui n'administre pas | le responsable | l'application |

**Retour arrière** : la révision précédente de la webapp ; les colonnes peuvent rester en place (sans lecteur, elles ne
changent rien), ou être retirées par les `drop function` de leurs lignes au §3.2.

### 2.18 INC-290 — MinIO depuis Chainguard dans la cellule (gestes 1 à 3 accomplis le 2026-11-01, décisions 793 et 794 : image dérivée d'INC-329, `minio` sain, `minio-createbucket` en `0`, un objet existant relu à l'identique ; le constat applicatif du responsable reste à faire ; images de `quay.io` gardées en cache)

`docker-compose.spark.yml` remplace `quay.io/minio/minio` et `quay.io/minio/mc`, que `quay.io` ne sert plus (`401`), par
**une seule image** : `cgr.dev/chainguard/minio@sha256:73297936408b731668ca0e835ac9add1a35cb6026a125c2f0cd476d9ef48222c` (décision 681),
**dérivée pour la cellule** depuis INC-329 (décision 794) : `p2enjoy/minio-spark:RELEASE.2026-10-23T20-06-51Z`, `nonroot`
renuméroté de 65532 en 64532, construite sur le poste et transférée par `scripts/spark/livrer.sh`, jamais tirée. Les deux services tournent en `user: "0:0"`, comme l'image de `quay.io` : le
volume `minio-data` garde son propriétaire, **aucun geste sur les données**. Aucune migration, aucune variable, aucun
secret nouveau. Le serveur passe de la publication du 2025-04-22 à `RELEASE.2026-10-23T20-06-51Z`. Mesuré en
développement sur une copie d'un volume écrit par la version d'avril 2025 : le serveur démarre et les objets se
relisent à l'identique (taille et ETag).

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Prendre l'**instantané de VM** et le faire confirmer par le responsable, comme pour toute fenêtre (en-tête de ce document) : il couvre le volume `minio-data` | propriétaire de la cellule | console de l'hébergeur |
| 2 | Livrer `main` : `livrer.sh` construit l'image dérivée et la charge dans la cellule ; `./runProd.sh --spark` recrée `minio`, puis rejoue `minio-createbucket` (`--ignore-existing`) | poste, par les IP | `scripts/spark/livrer.sh`, qui lance `./runProd.sh --spark` |
| 3 | Vérifier en lecture seule : `minio` sain, `minio-createbucket` terminé en `0`, et une pièce jointe ancienne se télécharge depuis l'application | poste, lecture seule ; le responsable | `scripts/spark/verifier.sh`, puis l'application |

**Retour arrière** : remettre les deux lignes `image:` précédentes. **Limite** : `quay.io` ne servant plus ces images,
le retour ne fonctionne que si la cellule les garde en cache — ne pas purger les images avant d'avoir validé le geste 3.
Le serveur de 2025 relit un volume ouvert par celui de 2026 tant qu'aucune fonction nouvelle n'a été activée (aucune
ne l'est par ce changement) ; en cas de doute, restaurer l'instantané du geste 1.

### 2.19 INC-292 — aucune fonction edge ne rend `204` (gestes 1 et 2 accomplis le 2026-11-01 par la fenêtre 106 à 141 : `functions` redémarré, aucune ligne `edge_reponse_204` ; le constat 3 du responsable reste à faire)

Le runtime des fonctions perdait par intermittence la réponse `204` d'un worker : le serveur de base rendait `503` à la
place (12 fois sur 3000 mesuré en développement), ce qui laissait une erreur dans la console du navigateur lors d'une
restauration de session anonyme ou d'une déconnexion (décision 686). `session/prolonger` sans session rend désormais
`200` et `{"session":"absente"}`, `session/fermer` `200` et `{"session":"fermee"}`, `OPTIONS` `200` ; `main` journalise
`edge_reponse_204` si un worker en rendait encore un. **Aucune migration, aucune variable, aucun secret.** La webapp
accepte l'ancien et le nouveau contrat : l'ordre des deux gestes ci-dessous est donc indifférent.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer `main` (sources des fonctions, webapp reconstruite), puis **redémarrer `functions`** : ses sources sont montées et sa définition ne change pas, si bien que `./runProd.sh` ne le recrée pas et que `main` garderait l'ancien code en mémoire | poste, par les IP, puis `spark-docker` dans la cellule | `scripts/spark/livrer.sh`, puis `./runProd.sh --spark`, puis `docker restart p2enjoy-functions` (un redémarrage garde la configuration ; jamais un `docker compose` nu, `docs/CloudWorker.md` §2.2 *bis*) |
| 2 | Vérifier en lecture seule : la section 5 de `verifier.sh` attend désormais `200` et le corps `{"session":"absente"}` ; aucune ligne `edge_reponse_204` au journal de `functions` | poste, lecture seule | `scripts/spark/verifier.sh`, puis `docker logs p2enjoy-functions 2>&1 \| grep -c edge_reponse_204` (`0` attendu) |
| 3 | Constater : se déconnecter, recharger une page sans session ; la console du navigateur reste vierge | le responsable | l'application |

**Retour arrière** : relivrer la révision précédente ; la webapp nouvelle tolère l'ancien `204`. **Risque** : un
`verifier.sh` ancien, joué contre la production nouvelle, rendrait « 204 attendu » — employer celui de la révision livrée.

### 2.20 `CRM-037`, INC-134 et décision 690 — la mention d'une question obligatoire et le nom de l'étape (webapp livrée le 2026-11-01 par la fenêtre 106 à 141 ; les constats 3 à 5 du responsable restent à faire)

Sur la fiche d'une affaire, la mention d'une question obligatoire à l'étape courante devient « Requis à l'étape
<étape> » (décision 688). **Webapp seule : aucune migration, aucune fonction, aucune variable, aucun secret, aucun
changement du service `mcp`.**

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer `main` (webapp reconstruite) | poste, par les IP | `scripts/spark/livrer.sh`, puis `./runProd.sh --spark` dans la cellule |
| 2 | Vérifier en lecture seule | poste, lecture seule | `scripts/spark/verifier.sh` |
| 3 | Constater : ouvrir une affaire dont l'étape exige une question ; la mention se lit « Requis à l'étape <étape> » | le responsable | l'application |
| 4 | Constater (décision 690, même livraison) : ouvrir une affaire dont l'étape porte un nom surchargé dans son workflow ; « Étape courante » dit le même nom que la colonne du board | le responsable | l'application |
| 5 | Constater (`CRM-044`, INC-301, décision 693, même livraison) : sur une affaire qui a franchi une étape au nom surchargé, la ligne *Étape franchie* du fil dit ce même nom | le responsable | l'application |

**Retour arrière** : relivrer la révision précédente de la webapp. **Risque** : aucun connu — un texte d'interface, et
une colonne de plus lue sur `workflow_steps` (`label_override`), déjà lue par le board.

### 2.21 `CRM-001`, INC-299, décisions 696 et 700 — Kong et Caddy ferment une connexion amont inactive après 3 s ; la webapp ne compte plus par `HEAD` (gestes 1 et 2 accomplis le 2026-11-01, décision 793 : `upstream_keepalive_idle_timeout = 3`, Caddy à `crm-001` ; le constat 3 du responsable reste à faire)

Un `502` intermittent naissait d'une connexion que Kong (60 s) ou Caddy (2 min) gardait plus longtemps que son amont
(PostgREST, 30 à 60 s ; `mcp`, 5 s ; Kong côté client, 75 s). Les deux relais ferment désormais une connexion inactive
après 3 s (`docs/DAT.md` §3.5 bis). **Aucune migration, aucune fonction, aucun secret ; une variable d'environnement
nouvelle, posée par `docker-compose.yml` et non par `.env`** (`KONG_UPSTREAM_KEEPALIVE_IDLE_TIMEOUT: 3`) ; le label
`com.p2enjoy.caddy-routes-revision` passe à `crm-001`. Kong et Caddy sont recréés par le `up` ordinaire : leur
définition change. **Et la webapp, reconstruite** (décision 700) : elle compte par `GET … limit=0` et n'émet plus de
`HEAD`, dont PostgREST ferme la connexion sans l'annoncer.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer `main` (webapp reconstruite) | poste, par les IP, puis `spark-docker` dans la cellule | `scripts/spark/livrer.sh`, puis `./runProd.sh --spark` |
| 2 | Vérifier en lecture seule : Kong recréé avec le délai, Caddy à la révision `crm-001` | poste, lecture seule | `scripts/spark/verifier.sh` ; `docker exec p2enjoy-kong grep upstream_keepalive_idle_timeout /usr/local/kong/.kong_env` (`= 3` attendu) ; `docker inspect p2enjoy-caddy --format '{{index .Config.Labels "com.p2enjoy.caddy-routes-revision"}}'` (`crm-001` attendu) |
| 3 | Constater : aucune ligne `upstream prematurely closed` ni `reset by peer` au journal de Kong sur une journée d'usage | le responsable, lecture seule | `docker logs --since 24h p2enjoy-kong 2>&1 \| grep -c -E "prematurely closed\|reset by peer"` (`0` attendu) |

**Retour arrière** : relivrer la révision précédente ; Kong et Caddy reprennent leurs défauts. **Risque** : une
reconnexion de plus par connexion restée inactive plus de 3 s, de l'ordre de la milliseconde sur le réseau interne.

### 2.22 `CRM-115` T2, décisions 702 et 703 — la production garde ses noms ; Kong joint Realtime par un alias réseau (gestes 1 et 2 accomplis le 2026-11-01, décision 793 : Kong à `crm-115`, l'alias résolu, noms inchangés ; le constat 3 du responsable reste à faire)

Le développement ne nomme plus aucun conteneur, pour que plusieurs piles coexistent sur un démon
(`docs/SPEC-pile-par-session.md` §6). **La production garde exactement ses noms** (`p2enjoy-db`, `p2enjoy-kong`…) : les
neuf `container_name` du fichier commun passent dans `docker-compose.prod.yml`, dont la cellule hérite. Mesuré par
`docker compose … config` avant et après : dix noms de production, douze de la cellule, identiques
(`scripts/verify-noms-conteneurs.sh` §3). `scripts/spark/verifier.sh`, `scripts/backup.sh` en production et les gestes
de ce document ne changent pas. **Ce qui change dans la définition de production** : Kong joint Realtime par l'alias
réseau `realtime-dev.realtime`, posé sur le service `realtime` du fichier commun, au lieu du nom de conteneur
`realtime-dev.p2enjoy-realtime` — le premier segment, qui porte le tenant, est le même. Le label
`com.p2enjoy.kong-config-revision` passe à `crm-115`. **Aucune migration, aucune fonction, aucun secret, aucune
variable.** Kong et Realtime sont recréés par le `up` ordinaire : leur définition change.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer `main` | poste, par les IP, puis `spark-docker` dans la cellule | `scripts/spark/livrer.sh`, puis `./runProd.sh --spark` |
| 2 | Vérifier en lecture seule : noms inchangés, Kong à la révision `crm-115`, l'alias résolu | poste, lecture seule | `scripts/spark/verifier.sh` ; `docker inspect p2enjoy-kong --format '{{index .Config.Labels "com.p2enjoy.kong-config-revision"}}'` (`crm-115` attendu) ; `docker exec p2enjoy-kong getent hosts realtime-dev.realtime` (une adresse attendue) |
| 3 | Constater : le temps réel répond à travers Kong (une notification reçue sans recharger la page) | le responsable | l'application, deux sessions ouvertes |

**Retour arrière** : relivrer la révision précédente ; Kong reprend le nom de conteneur, que la production porte
toujours. **Risque** : aucun connu — l'alias et le nom désignent le même conteneur sur le même réseau.

### 2.23 INC-309, décision 704 — `anyio` épinglé dans l'image de `mail-sync` (accomplie le 2026-11-01 : image reconstruite par la fenêtre 106 à 141, `mail-sync` `healthy`, `pip show anyio` rend 4.14.2)

`mail-sync/requirements.txt` fige désormais `anyio==4.14.2`, dépendance de `starlette` qui n'était pas épinglée : une
reconstruction de l'image tirait 4.15.1, qui déprécie un alias qu'emploie `starlette` 1.3.1. **Aucune migration, aucune
variable, aucun secret** ; le comportement du service est inchangé.

| # | Geste | Qui | Commande ou lieu |
|---|---|---|---|
| 1 | Livrer `main` et reconstruire l'image `mail-sync` à la prochaine fenêtre | le responsable | `scripts/spark/livrer.sh` |
| 2 | Vérifier en lecture seule : `mail-sync` `healthy`, et `pip show anyio` dans le conteneur rend 4.14.2 | le responsable | la cellule |

**Retour arrière** : relivrer la révision précédente. **Risque** : aucun connu ; 4.14.2 est la version qui précède la
dépréciation.

### 2.24 `CRM-121`, décision 763 — les verrous de `mcp/` renommés (À LA PROCHAINE RECONSTRUCTION de l'image `mcp`)

`mcp/requirements.lock` et `mcp/requirements-dev.lock` deviennent `requirements.txt` et `requirements-dev.txt`, au
contenu identique : le `pip freeze` de l'image est le même avant et après (69 paquets). **Aucune migration, aucune
variable, aucun secret, aucun comportement changé.** Aucun geste propre : la prochaine reconstruction explicite de
l'image `mcp` (§4) prend le nouveau nom. **Retour arrière** : sans objet.

### 2.25 INC-332, décision 808 — à 390 px, l'en-tête garde une seule ligne de commandes (LIVRÉE le 2026-11-02, révision `9e64cb73` ; constat du responsable en attente)

Sous `md`, le nom de la session passe en `sr-only` (`webapp/src/app/Header.tsx`, `docs/DESIGN_SYSTEM.md` §12.2). **Webapp
seule : aucune migration, aucune image, aucune variable.** Part avec le prochain lot (décision 808) ; le constat : à
390 px, la cloche et l'avatar tiennent sur la ligne du tiroir. **Retour arrière** : relivrer la révision précédente.

### 2.26 INC-335, décision 805 — l'identité de service ne sert qu'aux envois automatiques (LIVRÉE le 2026-11-02, révision `9e64cb73`, décisions 815 et 817 ; gestes 4 et 5 du responsable en attente)

`docs/SPEC-mail-subsystem.md` §14.2, §19.4, §22.14. **Une migration, la 149** (sa ligne au §3.2), la webapp de `main`,
et l'image `mcp` (outil `crm_mail_send`). Aucune variable, aucun secret. **Après la livraison, l'identité de service ne
s'emprunte plus pour envoyer ni pour armer une cadence, même par un administrateur.** Un administrateur qui envoyait avec
elle doit donc avoir sa propre identité **avant** la livraison.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Relever les cadences actives armées avec l'identité de service, **avant** la fenêtre | responsable, lecture seule | `select e.card_id, c.title from public.card_sequence_enrollments e join public.mail_outbound_identities i on i.id = e.identity_id join public.cards c on c.id = e.card_id where e.status = 'active' and i.owner_id is null` ; noter les affaires et leur nombre : ce sont celles que la migration fermera |
| 2 | Déclarer son identité personnelle, s'il n'en a pas | chaque administrateur qui envoyait avec l'identité de service | Réglages ▸ Identités d'expédition ▸ « Nouvelle identité », cocher « Identité par défaut de cette personne » |
| 3 | Appliquer la 149, livrer la webapp, reconstruire l'image `mcp` | fenêtre (§3.1) | rien de propre |
| 4 | Réarmer, s'il le faut, les cadences fermées au geste 3 | responsable | fiche de chaque affaire notée au geste 1, bloc « Relance automatique » : aucune relance n'y est plus armée ; l'armer de nouveau avec une identité personnelle |
| 5 | Constater | responsable | Réglages ▸ Identités d'expédition : chaque ligne nomme son propriétaire. Fiche d'une affaire ▸ « Écrire un message » : votre identité par défaut est présélectionnée, et l'identité de service n'est pas proposée |

**Vérification après la fenêtre**, en lecture seule : la requête du geste 1 ne rend aucune ligne, et
`select count(*) from public.card_sequence_enrollments where closed_reason = 'identity_withdrawn'` rend le nombre noté au
geste 1. **Retour arrière** : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0149` », avec la webapp et l'image
`mcp` précédentes. Les cadences fermées ne se rouvrent pas : on les réarme.

### 2.27 `CRM-126`, décision 810 — la rentabilité en balance par devise (LIVRÉE le 2026-11-02, révision `9e64cb73` ; constat du responsable en attente)

`docs/SPEC-recettes.md` §4.4, §6.2, §6.3 et §7 (révision `CRM-126`) ; `docs/DESIGN_SYSTEM.md` §5.60. **Aucune
migration** : `public.rentabilite_affaires` ne change pas. La webapp de `main`, et l'image `mcp` (outil
`crm_profitability_report`). Aucune variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp et reconstruire l'image `mcp` | fenêtre (§3.1), ou `scripts/spark/livrer.sh` sans `--migrate` | rien de propre |
| 2 | Constater | responsable | Rentabilité ▸ « Vue d'ensemble » : un seul tableau ; « Vidéo 5min Tripo AI » (USD et EUR) sur une ligne, une valeur par devise dans chaque case, son taux vide ; « Non calculable — plusieurs devises » n'apparaît nulle part ; le total donne une balance EUR et une balance USD. Puis la fiche de cette affaire, bloc « Rentabilité » : un seul tableau, une marge par devise |

**Retour arrière** : relivrer la webapp et l'image `mcp` précédentes ; aucune donnée n'est touchée.

### 2.28 `CRM-124`, décision 806 — la prévisualisation d'un modèle présélectionne l'unique contact rattaché (LIVRÉE le 2026-11-02, révision `9e64cb73` ; constat du responsable en attente)

`docs/SPEC-modeles-emails.md` §9.5 (révision `CRM-124`). **Webapp seule : aucune migration, aucune image, aucune
variable.** Part avec le prochain lot. Le constat : Réglages ▸ Modèles d'emails ▸ « Prévisualiser », choisir une affaire
qui n'a qu'un contact rattaché ; le champ « Contact » le montre aussitôt. Une affaire à plusieurs contacts, ou sans
contact, laisse « Aucun contact ». **Retour arrière** : relivrer la révision précédente de la webapp.

### 2.29 `CRM-123`, décision 804 — le préfixe des adresses d'affaire, et la régénération (LIVRÉE le 2026-11-02, révision `9e64cb73`, migration 144 ; l'alias `app-*` chez l'hébergeur AVANT toute régénération, puis le constat, restent au responsable)

`docs/SPEC-cards.md` §3.6 ; `docs/DESIGN_SYSTEM.md` §5.56. **Une migration, la 144** (sa ligne au §3.2), et la webapp de
`main`. Aucune variable, aucun secret, aucune image : `mail-sync` et le connecteur ne changent pas.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la 144 et livrer la webapp | fenêtre (§3.1) | rien de propre : la migration donne `c-` à tout espace, aucune adresse ne change |
| 2 | Créer sur le serveur de messagerie l'alias du nouveau préfixe vers la boîte système — **avant** toute régénération | responsable, chez son hébergeur de messagerie | `app-*` → la boîte système relevée par le CRM ; **garder** un alias `c-*` tant que des échanges en cours visent les anciennes adresses |
| 3 | Régler le préfixe | superadministrateur, Plateforme ▸ fiche de l'espace ▸ « Modifier » | « Préfixe des adresses d'affaire » : `app-` ; l'exemple dit la forme d'une adresse |
| 4 | Régénérer les adresses | superadministrateur, même fiche, section « Adresses des affaires » | « Régénérer les adresses », puis « Régénérer » ; le décompte tombe à zéro |
| 5 | Constater | responsable | depuis une boîte externe, écrire à l'adresse `app-…` d'une affaire (en-tête de sa fiche) : le message paraît dans le fil de l'affaire après la relève |

**Vérification après la fenêtre**, en lecture seule : `select card_address_prefix from public.workspaces` rend `c-` pour
chaque espace, et `select count(*) from public.cards where email_local_part !~ '^[a-z0-9][a-z0-9._+-]{0,23}[0-9abcdefghjkmnpqrstvwxyz]{8}$'`
rend `0`. **Retour arrière** : avant le geste 4, la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0144` » ; après lui,
les adresses régénérées sont celles que les correspondants reçoivent désormais, et revenir en arrière demande de régler
`c-` puis de régénérer à nouveau.

### 2.30 `CRM-127` T4, décision 849 — « Tester la connexion » sur les comptes entrants et les identités sortantes (À LIVRER : webapp de `main` seule)

`docs/SPEC-mail-subsystem.md` §23.5 ; `docs/DESIGN_SYSTEM.md` §5.93. **La webapp de `main` seule** : la migration 151, la
fonction edge `mail-connection-test`, l'image `mail-sync` et la variable `MAIL_SYNC_URL` du service `functions` sont en
production depuis la fenêtre du 2026-11-03 (§8). Aucune migration, aucune variable, aucun secret, aucune image.
**Rectifié le 2026-11-09 (INC-349, décision 872)** : la variable n'était **pas** en production — le conteneur `functions`
datait du 2026-10-20, et un `docker restart` ne relit pas l'environnement. Il a été **recréé** le 2026-11-09 (§8) ; un
service dont l'environnement change se recrée (`up --force-recreate --no-deps`), il ne se redémarre pas.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison, dans une fenêtre (§3.1) | rien de propre à cette tranche |
| 2 | Constater le test d'une boîte | responsable, Réglages ▸ Comptes de messagerie entrante | « Tester la connexion » sur la boîte de production : sous la ligne, « Connexion réussie. », ou « Échec : » et sa cause ; l'état de la boîte suit |
| 3 | Constater la date de relève | responsable, Réglages ▸ État de la messagerie | la « Dernière relève réussie » de la boîte montre une date, et non « Jamais relevée » (INC-340, INC-343) |

**Vérification après la fenêtre**, en lecture seule : `select status, last_error, last_checked_at from
public.mail_inbound_accounts` montre le verdict du geste 2 écrit par le service. **Retour arrière** : la webapp
précédente ; aucune donnée n'est touchée.

### 2.31 `CRM-129`, décision 859 — l'accueil ne prétend plus une absence de channel (À LIVRER : webapp de `main` seule)

`docs/SPEC-onboarding.md` §4.2 (précision du 2026-11-06) ; `docs/DESIGN_SYSTEM.md` §5.17. Aucune migration, aucune variable,
aucun secret, aucune image.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison, dans une fenêtre (§3.1) | rien de propre à cette unité |
| 2 | Constater l'accueil | responsable, connecté, sur `/` | « Choisissez un channel », et non plus « Aucun channel n'est disponible dans cet espace de travail » |

**Retour arrière** : la webapp précédente ; aucune donnée n'est touchée.

### 2.32 `CRM-131`, décision 868 — hors d'un track, la barre des channels ne prétend plus une absence (À LIVRER : webapp de `main` seule, avec le §2.31)

`docs/SPEC-channels.md` §5.5 ; `docs/DESIGN_SYSTEM.md` §4. Aucune migration, aucune variable, aucun secret, aucune image.
Le manuel (chapitre 3, image `hors-d-un-track.jpg`) part avec la webapp. Le lot porte le correctif INC-350 (décision 876,
2026-11-10) : la barre lit sa présence par une ligne au plus, sans comptage du guide ; aucun geste de plus.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison, dans la fenêtre du §2.31 | rien de propre à cette unité |
| 2 | Constater la barre | responsable, connecté, sur l'Inbox | sous l'en-tête, « Ouvrez un track pour voir ses channels », et non plus « Aucun channel » |

**Retour arrière** : la webapp précédente ; aucune donnée n'est touchée.

### 2.33 `CRM-135`, décisions 873 et 874 — la veille dit pourquoi elle échoue, l'écrit, espace les refus et ignore une boîte désactivée (À LIVRER : migration 170 et image `mail-sync`, ensemble)

`docs/SPEC-mail-subsystem.md` §24 ; `docs/SCHEMA.md` « Migration `0170` » ; INC-349. **La migration 170 et l'image
`mail-sync` de `main`, dans la même fenêtre, la migration d'abord** : l'image appelle
`mail_inbound_account_record_poll_failure` à chaque relève en échec, et une image sans la migration journaliserait chaque
échec en `releve_echec_non_ecrit` sans l'écrire. Aucune variable, aucun secret, aucune fonction edge, aucune webapp : les
écrans lisent déjà `status` et `last_error`.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 170 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Reconstruire `mail-sync` | session de livraison, après le geste 1 | `up -d --build --no-deps --wait mail-sync`, par `compose_prod` (§4) : `up -d` seul ne reconstruit pas l'image |
| 3 | Constater le motif | responsable, Réglages ▸ État de la messagerie | tant que le fournisseur refuse l'IMAP de la boîte (INC-349), la ligne montre « Authentification refusée » en « Dernier incident », et les réglages la pilule « En erreur » |
| 4 | Constater l'espacement et le journal | session de livraison, en lecture seule | `docker logs` de `mail-sync` : `veille_compte_echoue` porte `account_id`, `panne` (`LoginError`), `error` (`auth_failed`), `refus_consecutifs` et `retry_in_seconds`, sans hôte ni identifiant de connexion ; deux refus de la même boîte sont espacés de 5 puis 10 minutes, et non plus d'environ 70 s |

**Vérification après la fenêtre**, en lecture seule : registre à **168** lignes, empreinte de la 170 égale au dépôt. `select status, last_error from public.mail_inbound_accounts`
montre `error` et `auth_failed` pour la boîte refusée. **Suspendre une boîte** (§24.5) : aucun écran ne le fait. Sur
instruction du responsable seulement, la session de livraison pose `status = 'disabled'` en base, et la veille cesse de
la relever. **Retour arrière** : l'image `mail-sync` précédente, puis la migration retirée comme le dit `docs/SCHEMA.md`
« Migration `0170` », dans cet ordre. Aucune donnée n'est perdue : `status` et `last_error` sont réécrits au prochain
test ou à la prochaine relève.

### 2.34 `CRM-142`, décisions 887, 888 et 890 — le board d'un channel chargé s'ouvre sous le délai (À LIVRER : migration 171 seule)

`docs/SPEC-analytique.md` §13.10 ; `docs/SCHEMA.md` « Migration `0171` » ; INC-352. **La migration 171 seule** :
`app.health_context` reprise en `SECURITY DEFINER` sous un seul contrôle de droits. Aucune table, aucune colonne, aucune
donnée, aucune politique, aucune webapp, aucune image, aucune variable, aucun secret ; sans verrou notable (une fonction).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 171 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Mesurer le board | session de livraison, en lecture seule | le script d'`EXPLAIN (ANALYZE, BUFFERS)` d'INC-352 (B), sous le rôle `authenticated` d'un membre, sur « Partenariats marques » : sous 8 s avec marge (8 586 ms avant) |
| 3 | Constater le board | responsable | « Partenariats marques » s'ouvre en board, avec ses pastilles de santé |

**Vérification après la fenêtre**, en lecture seule : registre augmenté d'une ligne, empreinte de la 171 égale au dépôt ;
`select prosecdef from pg_proc where oid = 'app.health_context(public.card_placements)'::regprocedure` rend `true`.
**Retour arrière** : reposer `app.health_context` de la `0134` (`SECURITY INVOKER`), comme le dit `docs/SCHEMA.md`
« Migration `0171` ». Aucune donnée n'est touchée.

### 2.35 `CRM-143`, décisions 889 et 892 — ClamAV dans la cellule, le repli confirmé, la reprise, les pièces du connecteur (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-pieces-jointes.md` §17 ; `docs/SCHEMA.md` « Migration `0173` ». **Ensemble, dans une fenêtre, dans l'ordre
ci-dessous.** La migration d'abord : les images appellent ses fonctions. Le service `clamav` avant `mail-sync` : sa
reprise analyse les pièces dès son démarrage, et un antivirus absent la ferait seulement attendre (§17.5). Aucune variable,
aucun secret nouveau : `CLAMAV_HOST=clamav` est déjà posé (`docker-compose.yml`).

**État des tranches** : les six tranches sont dans `main` et vérifiées en développement ; `CRM-143` est `[P]` (2026-11-10). Elles forment le lot :
- la migration 173 ;
- la reprise de `mail-sync` ;
- le service `clamav` ;
- l'écran du repli et le préchargement des pièces d'un mail préparé ;
- les outils du connecteur, d'où la reconstruction de l'image `mcp` ;
- le seed, qui ne concerne que le développement.

Le lot part avec `CRM-137` (§2.36), selon la session de livraison. **Jamais l'image `mail-sync` de `main` sans la migration 173** : elle écrit `av_skip_reason` à chaque pièce reçue, et sans la colonne l'ingestion échouerait.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 0 | Mesurer avant | session de livraison, lecture seule | `df -h /` : au moins 1,5 Go libres (l'image et les signatures pèsent environ 650 Mo) ; `free -m` : la cellule à 16 Go |
| 1 | **Prouver que `freshclam` joint ses miroirs**, AVANT tout démarrage | session de livraison, dans la cellule | un conteneur jetable de l'image épinglée : `docker run --rm -v clamav-preuve:/var/lib/clamav clamav/clamav:1.4.3 freshclam --stdout`, puis la présence de `daily.cvd` ou `daily.cld` dans le volume (`docker run --rm -v clamav-preuve:/d alpine ls /d`), puis `docker volume rm clamav-preuve`. Le réseau de diffusion filtre `curl` en `403` (mesuré le 2026-11-10) : seul `freshclam` prouve. **Refusé** : ne pas poursuivre, et soumettre au responsable le recours, un miroir privé ou des définitions déposées avec l'image |
| 2 | Appliquer la migration 173 | session de livraison | `./runProd.sh --migrate`, l'instantané de VM pris |
| 3 | Démarrer `clamav` | session de livraison | `up -d --wait clamav` par `compose_prod` ; le premier démarrage télécharge les signatures, `start_period` 120 s |
| 4 | Reconstruire `mail-sync` et `mcp` | session de livraison, après le geste 3 | `up -d --build --no-deps --wait mail-sync`, puis `mcp` (§4) |
| 5 | Livrer la webapp de `main` | session de livraison | `scripts/spark/livrer.sh` (§3.1) |
| 6 | **Mesurer la mémoire dans la cellule** | session de livraison, lecture seule | `docker stats --no-stream p2enjoy-clamav` au repos, puis pendant un rechargement (`docker exec p2enjoy-clamav clamdscan --reload`, relevé toutes les 2 s une minute) : consigner les deux valeurs au §8 de `docs/SPEC-deploiement-spark.md`. Mesuré en développement : 894 Mio au repos, environ 1,8 Gio au pic, sous le plafond de 4 Go |
| 7 | Constater la reprise | session de livraison, lecture seule | les journaux de `mail-sync` : `reprise_antivirus_demarree`, puis `reprise_antivirus_lot` avec ses compteurs. `select av_status, av_skip_reason, count(*) from public.mail_attachments group by 1, 2` : les 4 pièces `skipped` de production sont devenues `clean` ou `infected` |
| 8 | Constater à l'écran | responsable | une pièce reçue se télécharge ; une pièce non analysée, s'il en reste, propose « Télécharger quand même » et son avertissement ; une pièce infectée n'offre rien |

**Vérification après la fenêtre**, en lecture seule : registre à **171** lignes (ou plus si d'autres migrations sont parties
avant), empreinte de la 173 égale au dépôt ; `docker inspect p2enjoy-clamav --format '{{.State.Health.Status}}'` rend
`healthy`. **Retour arrière** : arrêter `clamav` (les pièces naissent alors `skipped`, et le produit échoue fermé), reposer
les images `mail-sync` et `mcp` et la webapp précédentes, puis retirer la migration comme le dit `docs/SCHEMA.md` ; les
confirmations et les pièces des mails préparés sont perdues. **Risques** : la sortie vers les miroirs de signatures (geste 1) ;
l'image de ClamAV dans la cellule rootless, prouvée par le même geste 1, qui la tire et l'exécute.

**Livrée le 2026-11-11** (décision 922). *Geste 0* : la cellule compte **8 Go et 8 cœurs**, non 16 (mesuré : `MemTotal`
8 388 608 kB, `docker info` 8 Gio) ; le responsable a choisi de livrer sur 8 Go. *Geste 1* : `freshclam` a joint ses
miroirs (`daily.cvd` 28180 téléchargé et testé), volume de preuve retiré. *Gestes 2 à 5* : migration 173 avec le lot,
`clamav` sain, `mail-sync` puis `mcp` reconstruits, webapp. *Geste 6* : **948 Mio au repos, pic de 1,85 Gio pendant un
rechargement** (`memory.peak` 1,86 Gio), plafond effectif 4 Gio (`memory.max`), aucun `OOMKilled` ; `docker stats`
affiche « 2 GiB » à tort dans la cellule rootless. *Geste 7* : `reprise_antivirus_lot` — 16 analysées, 16 saines, 0
infectée, 0 restée. *Geste 8* : au responsable.

### 2.36 `CRM-137`, décisions 877, 891 et 893 — classer un mail : les affaires candidates, cherchables, l'expéditeur connu d'abord (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §26 ; `docs/SCHEMA.md` « Migration `0172` » ; `docs/SPEC-mcp.md` §9.2 *septendecies*.
**La migration 172 d'abord, puis la webapp et l'image `mcp` de `main`, dans la même fenêtre** : le formulaire de
classement de l'inbox et les deux outils `crm_mail_classification_candidates` et `crm_mail_classify` appellent
`classification_candidates`. Une webapp sans la migration rendrait l'erreur « La liste des affaires n'a pas pu être
lue. » à chaque ouverture du formulaire, sans pouvoir classer. La migration ajoute une fonction : pas de table, pas de
colonne, pas de donnée, pas de politique, et pas de verrou notable. Aucune variable, aucun secret, aucune fonction edge.

**État, à relire avant la fenêtre** : la migration 172 et ses preuves sont dans `main`. L'écran, les outils du connecteur
et leurs preuves suivent. **Ne pas livrer avant que `CRM-137` soit signalée `[P]`.**

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 172 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Livrer la webapp de `main` | session de livraison, après le geste 1 | `scripts/spark/livrer.sh` (§3.1) |
| 3 | Reconstruire `mcp` | session de livraison, après le geste 1 | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) |
| 4 | Constater le classement | responsable, Inbox ▸ Non classés | « Classer dans une affaire » ouvre la case « Expéditeur connu », cochée, et le champ « Rechercher une affaire ». Pour un expéditeur contact d'une seule affaire, elle est déjà choisie. Décochée, la liste montre toutes les affaires ; une frappe la resserre |
| 5 | Constater le connecteur | responsable, depuis un assistant connecté | sur un message non classé, l'assistant liste les affaires candidates, puis classe, dans les droits de la famille `messagerie` |

**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, et l'empreinte de la 172 est égale au
dépôt. `select has_function_privilege('authenticated', 'public.classification_candidates(uuid, boolean, text, integer)',
'execute')` rend `true`, et la même requête pour `anon` rend `false`. **Retour arrière** : reposer la webapp et l'image
`mcp` précédentes, puis `drop function public.classification_candidates(uuid, boolean, text, integer)`, comme le dit
`docs/SCHEMA.md` « Migration `0172` ». Aucune donnée n'est touchée.

### 2.37 `CRM-145`, décision 899 — chaque livraison vue au prochain chargement : `Cache-Control` sur la webapp (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-deploiement-spark.md` §3.2 bis. **Aucune migration, aucune image, aucune variable, aucun secret.** Seuls
`caddy/routes.caddy` et le label `com.p2enjoy.caddy-routes-revision` (`crm-001` → **`crm-145`**) changent : la livraison
ordinaire de `main` extrait le fichier, et le `up` recrée Caddy parce que son label a changé (Caddy ne relit pas un fichier
monté). Indépendante des migrations du lot ; elle part avec lui. Un bref redémarrage de Caddy, quelques secondes.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer `main` | session de livraison, dans la fenêtre du lot | `scripts/spark/livrer.sh` (§3.1) ; Caddy recréé au `up` |
| 2 | Lire les en-têtes réels, en lecture seule | session de livraison | `curl -sI` sur la route publique : `/` et une route profonde → `Cache-Control: no-cache` ; le fichier `/assets/index-*.js` nommé par `index.html` → `public, max-age=31536000, immutable` ; `Strict-Transport-Security`, `X-Frame-Options`, `X-Content-Type-Options` toujours présents ; `docker inspect` : label `crm-145` |
| 3 | Constater | responsable | après cette livraison et la suivante, la page montre la nouvelle version au premier rechargement ordinaire, sans vider le cache. *Une fois seulement* : la page déjà en cache avant cette livraison peut demander un rechargement forcé |

**Retour arrière** : reposer `caddy/routes.caddy` et le label `crm-001` de la révision précédente, puis `up` ; aucune donnée
n'est touchée.

### 2.38 `CRM-139`, décisions 879, 901 et 902 — « Seulement moi » dans l'inbox (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §27 ; `docs/SCHEMA.md` « Migration `0175` » ; `docs/SPEC-mcp.md` §9.2 *duodevicies*. **La
migration d'abord, puis la webapp et l'image `mcp` de `main`, dans la même fenêtre** : la webapp appelle
`inbox_arborescence(p_only_me)` et lit `concerns_me`, et l'outil `crm_card_mail_list` filtre par `concerns_me`. Une webapp
sans la migration rendrait l'inbox en erreur. Deux fonctions, aucune table, aucune donnée, sans verrou notable. Aucune
variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 175 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Livrer la webapp de `main` | session de livraison, après le geste 1 | `scripts/spark/livrer.sh` (§3.1) |
| 3 | Reconstruire `mcp` | session de livraison, après le geste 1 | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) |
| 4 | Constater la case | responsable, Inbox | la case « Seulement moi » est cochée ; seuls les dossiers où un message vous est adressé, ou part de vous, sont comptés ; la décocher montre tout, et l'adresse porte `?courrier=tous` |
| 5 | Constater la personne sans identité | responsable, avec un compte sans identité personnelle | la case est grisée, l'explication et le lien « Ajouter une adresse d'expédition » paraissent, et tout est montré |

**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, l'empreinte de la 175 est égale au
dépôt ; `select pg_get_function_identity_arguments('public.inbox_arborescence'::regproc)` rend `p_only_me boolean`.
**Retour arrière** : reposer la webapp et l'image `mcp` précédentes, puis retirer les deux fonctions et reposer
`inbox_arborescence()` de la `0154`, comme le dit `docs/SCHEMA.md`. Aucune donnée n'est touchée.

### 2.39 `CRM-144`, décisions 898 et 906 — l'outbox : annuler, réessayer ; INC-354, la passe d'envoi au quota dépassé (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §28 ; `docs/SCHEMA.md` « Migration `0176` » ; `docs/INCONSISTENCY_REPORT.md` INC-354. **Hors du
lot annoncé (0172 à 0175)** : la session de livraison décide si elle l'y ajoute. **La migration d'abord, puis la webapp
et l'image `mcp` de `main`** (T3 et T4, livrées en développement le 2026-11-10) : l'écran de l'outbox lit la colonne
calculée `outbox_gestes_permis` et appelle `cancel_outbound_email` et `retry_outbound_email` ; une webapp sans la
migration rendrait les trois dossiers d'envois en erreur — le reste de l'inbox fonctionnerait. Les trois outils
`crm_mail_outbox_*` du connecteur dépendent de même de la migration. La migration seule reste sûre : sans la webapp, rien ne
l'appelle. L'image `mail-sync` est inchangée. Elle corrige **INC-354**, actif en
production : dès qu'une identité a dépassé son quota au moment d'envoyer, `reserver_envois` échoue en entier et **plus
aucun envoi ne part**, de toutes les identités, tant que la ligne en cause reste due. Trois colonnes facultatives sur
`mail_outbox` (la reprise de `from_address` met à jour chaque ligne de l'outbox, une fois), un type d'événement, quatre
fonctions nouvelles, trois reprises ; sans verrou notable au-delà de cette mise à jour. Aucune variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 176 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Constater la passe d'envoi | session de livraison, en lecture seule | les journaux de `mail-sync` ne portent plus `column reference "attempts" is ambiguous` ; un envoi dû part |
| 3 | Livrer la webapp de `main` | session de livraison, après le geste 1 | `scripts/spark/livrer.sh` (§3.1) |
| 4 | Reconstruire `mcp` | session de livraison, après le geste 1 | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) |
| 5 | Constater l'outbox | responsable, Inbox | « En file », « Envoyés » et « Échecs » paraissent sous « Mails préparés », avec leurs comptes ; « Envoyés » liste les envois partis ; le détail d'un envoi s'ouvre |
| 6 | Constater l'annulation (si un envoi est en file) | responsable | « Annuler l'envoi », confirmé : la ligne quitte « En file », et le fil de l'affaire porte « Envoi annulé » |

**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, l'empreinte de la 176 est égale au
dépôt ; `select count(*) from mail_outbox o join mail_outbound_identities i on i.id = o.identity_id where o.from_address is null` rend 0.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0176` » ; reposer `reserver_envois` de sa définition
précédente rétablit INC-354. Aucun envoi n'est perdu.

### 2.40 `CRM-146` T1 à T4, décisions 900, 903 et 908 — le prévisionnel et le réel d'une organisation (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-recettes.md` §12.3 ; `docs/SCHEMA.md` « Migration `0177` ». Une fonction `security invoker`, aucune table,
aucune colonne, aucune donnée, sans verrou notable. Aucune variable, aucun secret.

**L'ORDRE, DEPUIS T2 (2026-11-10) : LA 177 PART AVEC LA WEBAPP DE `main`, OU AVANT ELLE, JAMAIS APRÈS.** La liste des
organisations lit `organization_revenue_totals()` à côté de `organizations` et attend les deux (`docs/SPEC-recettes.md`
§12.4) : une webapp livrée sans la 177 rendrait l'état d'erreur de tout l'onglet « Organisations », et le bloc de la fiche
le sien. Un lot qui livre la webapp d'un `main` postérieur à T2 emporte donc la 177.

**DEPUIS T4 (2026-11-11), L'IMAGE `mcp` DE `main` PORTE `crm_organization_revenues`**, qui appelle la même fonction : un
connecteur livré sans la 177 rendrait une erreur sur cet outil seul, les autres intacts. La même règle vaut : la 177 part
avec l'image `mcp`, ou avant elle. Aucune variable, aucun secret, aucune case nouvelle (famille `recettes`, action
`consulter`, déjà en base).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 177 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Reconstruire l'image `mcp` (T4) | session de livraison | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) |
| 3 | Constater l'écran | responsable, Contacts ▸ Organisations | la colonne « Réel sur prévu » et, sur la fiche d'une organisation à recettes, le bloc « Recettes avec cette organisation » |
| 4 | Constater le connecteur | responsable, depuis son assistant | demander le prévisionnel et le réel d'une organisation : l'outil répond par devise, sous ses droits |

**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, l'empreinte de la 177 est égale au
dépôt ; `select pg_get_function_identity_arguments('public.organization_revenue_totals'::regproc)` rend
`p_organization_id uuid`. **Retour arrière** : `drop function public.organization_revenue_totals(uuid);`. Aucune donnée
n'est touchée.

### 2.41 `CRM-136` T1 et T2, décisions 875, 884 et 885 — le quota d'une identité effaçable, la liste des dossiers d'une boîte (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §25.6 ; `docs/SCHEMA.md` « Migration `0178` ». **La migration fonctionne seule** : elle recrée
`upsert_mail_outbound_identity` avec un paramètre de plus, faux par défaut, et la webapp actuelle, qui ne l'envoie pas,
garde exactement son comportement. L'écran du quota (T3) en dépendra. Une fonction, aucune table, aucune donnée, sans
verrou notable. Aucune variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 178 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Constater qu'une identité s'enregistre toujours | responsable, Réglages ▸ Identités d'expédition | modifier le libellé d'une identité et enregistrer : accepté, le quota inchangé |
| 3 | Reconstruire `mail-sync` (T2) | session de livraison | `up -d --build --no-deps --wait mail-sync`, par `compose_prod` (§4) : le test d'une boîte rend `folder_names` |
| 4 | Recréer `functions` (T2) | session de livraison | `up -d --force-recreate --no-deps --wait functions` (§4) : `mail-connection-test` relaie `folder_names` pour une boîte entrante |
| 5 | Constater le test d'une boîte | responsable, Réglages ▸ Comptes de messagerie entrante | « Tester la connexion » : « Connexion réussie. », comme avant — aucun écran ne montre encore les dossiers (T3) |

*T2 est rétrocompatible dans les deux sens* : une fonction edge à jour devant un `mail-sync` d'avant rend le verdict sans
dossiers ; un `mail-sync` à jour devant une fonction d'avant voit le champ ignoré. Aucun ordre n'est donc imposé entre les
gestes 3 et 4, ni avec la migration.

**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, l'empreinte de la 178 est égale au
dépôt ; `select pg_get_function_identity_arguments('public.upsert_mail_outbound_identity'::regproc)` finit par
`p_daily_quota_set boolean`.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0178` ».

### 2.42 `CRM-147`, décisions 905, 909, 911, 912 et 915 — livrer un condensé choisi, récupéré par git dans la cellule (LIVRÉE le 2026-11-11, révision `8ada0ab9`, décision 922 ; constat du responsable à faire)

`docs/SPEC-deploiement-spark.md` §5.1 bis. **Aucune migration, aucune image, aucune variable, aucun secret au dépôt.** Le
changement est l'outil de livraison lui-même : `livrer.sh` exige `--revision <condensé>`, et la cellule récupère ce condensé
par git avec la clé de `spark-docker` (posée par le responsable, décision 912). **La première livraison par condensé
convertit `/srv/crm` en clone** (décision 915) : les fichiers suivis prennent leur état du condensé, les données — non
suivies — ne sont pas touchées.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Épingler la clé d'hôte de GitHub pour `spark-docker` | responsable, ou session de livraison sur son instruction | ajouter à `~/.ssh/known_hosts` de `spark-docker` la ligne `github.com` de l'empreinte **publiée par GitHub** (vérifiée contre sa page officielle), jamais par une première connexion acceptée à l'aveugle ; `livrer.sh` refuse tant qu'elle manque |
| 2 | Constater l'accès au registre npm depuis la cellule | session de livraison, avant la première livraison par condensé | sous `spark-docker`, un conteneur jetable `node:24-alpine` qui interroge le registre (`npm ping`) ; refusé, le recours est une décision du responsable (miroir, ou build sur le poste) |
| 3 | Première livraison par condensé | session de livraison, sur instruction du responsable, dans une fenêtre | `scripts/spark/livrer.sh --revision <condensé>` ; `pg_dump` avant, comme pour toute fenêtre |
| 4 | Vérifier en lecture seule | session de livraison | `git -C /srv/crm rev-parse HEAD` et `REVISION` égaux au condensé ; `git -C /srv/crm status --porcelain --untracked-files=no` vide ; la webapp sert l'`index-*.js` du build (§2.37) |
| 5 | Constater | responsable | la livraison suivante d'un lot ne porte que le condensé choisi |

**Retour arrière** : `livrer.sh --revision <condensé antérieur>` ; les migrations ne se défont pas par ce geste (leurs propres
procédures). Avant la conversion, `--archive-seule` reste l'amorçage d'une cellule neuve.

**Épinglée le 2026-11-11** (décision 922), geste 1 : `~/.ssh` de `spark-docker` appartient à root, qui seul peut y
écrire ; sur décision du responsable, la ligne `github.com ssh-ed25519` publiée par GitHub (empreinte
`SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU`, égale à celle que voit la cellule) est épinglée dans
**`/home/spark-docker/.config/p2enjoy-crm/known_hosts`** (`spark-docker`, `600`). **Toute livraison passe donc
`SPARK_HOTES_CONNUS=/home/spark-docker/.config/p2enjoy-crm/known_hosts`** à `livrer.sh`. Compromis consigné :
`spark-docker` peut modifier cette ancre. Geste 2 : `npm ping` constaté avant. Gestes 3 et 4 : faits, `HEAD` et `REVISION`
égaux à `8ada0ab9`, `git status` vide, `index-Bsz51EhZ.js` servi. Geste 5 : au responsable.

### 2.43 `CRM-140`, décisions 881 et 918 — le corps HTML d'un mail dans un cadre confiné (LIVRÉE le 2026-11-11, révision `08cc9091`, décision 925 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §30 ; `docs/SCHEMA.md` « Migration `0179` ». Une colonne facultative, sans donnée à
reprendre et sans verrou notable. Aucune variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 179 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Reconstruire `mail-sync` | session de livraison | `up -d --build --no-deps --wait mail-sync`, par `compose_prod` (§4), **après** la migration |
| 3 | Livrer la webapp | session de livraison | le chemin ordinaire de la webapp (§4) ; elle embarque `dompurify` |
| 4 | Constater le rendu | responsable, Inbox | ouvrir un courrier mis en forme : il s'affiche dans son cadre ; s'il porte des images distantes, le bandeau « Afficher les images » paraît, et le clic les charge pour ce message seulement |

**L'ordre compte entre les gestes 1 et 2** : `mail-sync` n'envoie `content_id` que pour une pièce qui en porte un, mais une
telle pièce, écrite devant une base sans la colonne, ferait refuser l'enregistrement de la pièce. La webapp, elle, lit
la colonne : elle se livre **après** la migration, comme toute webapp qui lit une colonne nouvelle.
**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, et l'empreinte de la 179 est
égale à celle du dépôt ; `select count(*) from information_schema.columns where table_name = 'mail_attachments' and
column_name = 'content_id'` rend 1.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0179` ». Les messages relevés avant la migration
n'ont pas de `content_id` ; leurs images `cid:` montrent la mention « indisponible » (§30.12).


### 2.44 `CRM-134` T1 et T2, décisions 871 et 919 — archiver un channel depuis sa vue, le groupe « Archivés », l'outil du connecteur (LIVRÉE le 2026-11-11, révision `08cc9091`, décision 925 ; constat du responsable à faire)

`docs/SPEC-channels.md` §11. **Aucune migration, aucune fonction, aucune variable, aucun secret** : l'écriture est celle de
Réglages (`archived_at`, sous la politique existante), et la lecture de la barre retire son filtre d'archivage. La webapp
de `main` postérieure à T1 suffit, dans n'importe quel ordre avec les autres gestes.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison | avec le lot qui l'emporte |
| 2 | Constater le geste | responsable, sur un channel de test | « Archiver le channel », confirmer : l'onglet part, « Archivés (1) » paraît ; le déplier, « Désarchiver » : l'onglet revient |
| 3 | Reconstruire l'image `mcp` (T2) | session de livraison | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) : `crm_channel_archive` paraît sous la case « Supprimer » de « Structure » |

**Retour arrière** : la webapp précédente ; aucune donnée n'est touchée, un channel archivé par ce geste l'est comme par
Réglages, et s'y désarchive.

### 2.45 `CRM-138` T1 à T5, décisions 878, 917, 920 et 921 — effacer un message : la corbeille de l'inbox, la boîte mail en option, « non lu » et le sommeil à portée, les outils du connecteur (LIVRÉE le 2026-11-11, révision `08cc9091`, décision 925 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §29 ; `docs/SCHEMA.md` « Migration `0180` », « `0181` », « `0182` ». **Aucune variable, aucun
secret** : la purge et le déplacement IMAP tournent dans `mail-sync`, avec ses réglages existants. L'ordre compte (§3).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la 180, puis la 181, puis la 182 | session de livraison | par le runner, dans l'ordre (§3) ; aucune donnée reprise |
| 2 | Reconstruire l'image `mail-sync` (T2) | session de livraison | `up -d --build --no-deps --wait mail-sync`, par `compose_prod` (§4), **après la 180** |
| 3 | Livrer la webapp de `main` (T3) | session de livraison | avec le lot, **après la 181** — une webapp sans elle ne lit plus le message ouvert |
| 4 | Reconstruire l'image `mcp` (T4) | session de livraison | `up -d --build --no-deps --wait mcp`, **après la 182** : cinq outils paraissent sous « Messagerie », sans case nouvelle |
| 5 | Constater l'écran | responsable, sur un message de test | ouvrir un message : la rangée « Mettre le message en sommeil », « Marquer comme non lu », « Effacer » ; « Effacer », puis « Annuler » ; « Effacer » pour de bon : il quitte la liste et paraît dans « Corbeille » ; « Restaurer » : il revient |
| 6 | Constater la boîte mail | responsable, sur un message de test de **sa** boîte | effacer avec « L'effacer aussi dans la boîte mail » : dans la minute, la ligne de la corbeille dit « Déplacé dans la corbeille de la boîte », et le message est dans la corbeille de sa messagerie |

**Retour arrière** : la webapp, `mail-sync` et `mcp` précédents ; les migrations se défont dans l'ordre inverse (`docs/SCHEMA.md`,
« Retour arrière » de chacune). Un message effacé redevient alors visible ; un déplacement déjà fait dans une boîte n'est pas
défait.

### 2.46 `CRM-141` T1, décisions 883, 923, 924 et 926 — les pastilles d'un mail, en base (LIVRÉE le 2026-11-12, révision `1ccc1fbb`, décision 927 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §31 ; `docs/SCHEMA.md` « Migration `0183` ». **La migration fonctionne seule** : trois tables
neuves, quatre fonctions, deux déclencheurs (l'arrivée d'un mail reçu, la création d'un espace), les neuf pastilles par
défaut dans chaque espace et **tous les mails reçus existants inscrits en rattrapage** (décision 923). Aucune table
existante n'est modifiée ; rien n'appelle encore le modèle — la cadence vient avec T2 —, si bien que la file attend sans
effet. Aucune variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 183 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |

**Vérification après la fenêtre**, en lecture seule : le registre gagne une ligne, l'empreinte de la 183 est égale au
dépôt ; `select count(*) from public.mail_labels` vaut neuf fois le nombre d'espaces ; `select state, priority, count(*)
from public.mail_label_evaluations group by 1, 2` rend les mails reçus existants en `pending`, priorité 1.
**Retour arrière** : supprimer les deux déclencheurs, les quatre fonctions et les trois tables (dans l'ordre inverse de
leurs dépendances) ; aucune donnée existante n'est touchée.

### 2.47 `CRM-141` T2, décisions 883 et 923 — l'évaluation des pastilles par le modèle (LIVRÉE le 2026-11-12, révision `1ccc1fbb`, décision 927 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §31.5 ; `docs/SPEC-ia.md` §15 ; `docs/SCHEMA.md` « Migration `0184` ». **Aucune variable, aucun
secret à poser** : `OLLAMA_HOST`, `OLLAMA_API_KEY` et `OLLAMA_MODEL` sont ceux de l'assistant IA, déjà en production ; le
secret d'appel est tiré par la migration dans Vault.

**Ce qui part vers le serveur réel, à quel débit, sous quel plafond** (question de la session de livraison) :
- **Oui, en production, la passe appelle le serveur Ollama de LeLabs** — le seul qu'elle connaisse : aucun simulateur n'y
  existe (ni la variable `IA_SIMULATEUR_HOST`, ni le secret `p2enjoy-pastilles-simulateur`). **Aucun modèle n'est chargé
  dans la cellule** : sa mémoire de 8 Go ne porte que la tâche `pg_cron`, un worker de la fonction `ia` par minute et des
  requêtes HTTP.
- **Le plafond** : une passe par minute, **une évaluation à la fois** (jamais deux en vol), qui s'arrête de prendre après
  **100 s** ; chaque évaluation est bornée à **30 s** ; un échec arrête la passe et espace la suivante (1 min, 5 min,
  30 min, 2 h ; état `failed` au cinquième). Sans évaluation due, la tâche n'appelle rien.
- **Le débit** : non mesuré contre le serveur réel — il refuse aujourd'hui la clé du poste de développement :
  `401` « clé API invalide ou désactivée » (`cle_refusee`, constaté le 2026-11-11). La clé de la production
  n'a pas été éprouvée depuis le poste. **Estimation**, sur la mesure du §3 de `docs/SPEC-ia.md` (environ vingt jetons de sortie
  par seconde ; une réponse de pastilles en compte une dizaine, pour un millier en entrée) : quelques secondes par mail,
  soit **une dizaine à une vingtaine de mails par minute**. **Le rattrapage de tous les mails existants** (décision 923),
  inscrit par la 183, part dès la 184 appliquée ; sur une grosse boîte, il dure des heures, et les mails neufs passent
  devant lui.
- **Ce qui est envoyé** : l'objet, l'expéditeur et 2 000 caractères du texte de chaque mail reçu ; jamais une pièce
  jointe (`docs/SPEC-ia.md` §15.1). C'est un envoi de données de la messagerie vers LeLabs, voulu par le responsable
  (décision 883).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 184, **après la 183** | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate`, instantané de VM pris |
| 2 | Recréer `functions` (la route `pastilles/evaluer`) | session de livraison | `up -d --force-recreate --no-deps --wait functions` (§4) |
| 3 | Constater la passe | session de livraison, en lecture seule | dans les minutes qui suivent : `select state, count(*) from public.mail_label_evaluations group by 1` voit des `done` apparaître ; le journal de `functions` porte `passe_pastilles` avec des comptes |

*Ordre* : la 184 sans la fonction à jour fait appeler une route que l'ancienne fonction ne connaît pas — `404` sans
effet, la file attend ; la fonction sans la 184 n'est jamais appelée. Les deux gestes se suivent dans la même fenêtre.
**Retour arrière** : `select cron.unschedule('p2enjoy-pastilles-evaluation')` arrête tout appel au serveur réel, sans rien
défaire de ce qui a été évalué ; puis la fonction précédente.

### 2.48 `CRM-141` T3, T4 et T5 — les écrans et le connecteur des pastilles (LIVRÉE le 2026-11-12, révision `1ccc1fbb`, décision 927 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §31.7, §31.8 ; `docs/SPEC-mcp.md` §9.2 duovicies. **Aucune migration nouvelle, aucune
variable, aucun secret.** Réglages ▸ Pastilles des mails (T3) ; les pastilles dans l'inbox (T4) ; `crm_mail_label_list`,
`crm_mail_label_set` et `crm_mail_get` révisé (T5), famille « Messagerie », cases existantes.

**LA WEBAPP DE T4 EXIGE LA 183** : la liste de l'inbox embarque `mail_message_labels` dans sa requête. Servie avant la 183,
cette requête est refusée par PostgREST (relation inconnue), et **la liste de l'inbox ne se charge plus**. De même,
l'image `mcp` de T5 sans la 183 fait échouer `crm_mail_get`.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Constater la 183 appliquée | session de livraison, en lecture seule | `select to_regclass('public.mail_message_labels')` non nul |
| 2 | Livrer la webapp | session de livraison | bâtie dans la cellule (§4) |
| 3 | Reconstruire l'image `mcp` | session de livraison | `up -d --build --no-deps --wait mcp` (§4) |
| 4 | Constater | session de livraison, en lecture seule | Réglages ▸ Pastilles des mails liste les neuf pastilles ; l'inbox se charge, et un mail évalué porte ses pilules ; `tools/list` du connecteur nomme `crm_mail_label_set` pour un compte qui a la case `modifier` de la messagerie |

**Retour arrière** : la webapp et l'image précédentes ; rien n'est écrit en base par la livraison.
### 2.49 `CRM-149` T1, décision 930 — les prompts du connecteur MCP, en base (LIVRÉE le 2026-11-18, révision `499cb253`, décision 937 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §17.2 à §17.4 ; `docs/SCHEMA.md` « Migration `0185` ». Une table nouvelle, `mcp_prompts`, ses quatre
politiques, deux fonctions et un déclencheur sur `workspaces` ; **aucune table existante modifiée**, aucun verrou notable.
Elle pose les cinq prompts par défaut dans chaque espace existant. Aucune variable, aucun secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 185 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 185 égale celle du dépôt ; `select workspace_id, count(*) from public.mcp_prompts group by 1` rend 5 par espace |

**Seule, elle ne change rien de visible** : ni la webapp ni le connecteur ne lisent encore la table. L'image `mcp` (T2) et
la webapp (T3) qui la lisent se livrent **après** elle.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0185` » ; seuls les cinq défauts sont perdus tant que
personne n'a édité de prompt.

### 2.50 `CRM-150`, décision 933 — les refus du connecteur journalisés « Refusé par le CRM » (LIVRÉE le 2026-11-18, révision `499cb253`, décision 937 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §9.3 ; INC-357. **Aucune migration, aucune variable, aucun secret** ; aucun outil, aucune case, aucune
réponse ne change : seule l'issue que le journal inscrit pour un refus fait par le connecteur (nom inconnu, valeur mal
formée, argument manquant) passe de `erreur` à `refus_crm`.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Reconstruire l'image `mcp` | session de livraison | `up -d --build --no-deps --wait mcp` (§4) |
| 2 | Constater | session de livraison, en lecture seule | dans `public.mcp_journal`, après le premier appel refusé de cette sorte : `refus_crm`, non `erreur` ; les issues `erreur` qui restent sont des pannes |

**Retour arrière** : l'image précédente ; rien n'est écrit en base par la livraison. Les lignes déjà inscrites ne sont pas
reclassées : le relevé d'avant la livraison garde ses `erreur`.

### 2.51 `CRM-149` T2, décision 930 — les prompts dans le connecteur MCP (LIVRÉE le 2026-11-18, révision `499cb253`, décision 937 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §17.5. **Aucune migration nouvelle, aucune variable, aucun secret** ; aucune case de la matrice. Le
serveur annonce la capacité `prompts` et lit `mcp_prompts` sous le jeton de la personne.

**L'IMAGE EXIGE LA 185** : sans la table, `prompts/list` rend une liste vide (la lecture est refusée, l'assistant garde ses
outils) ; elle se livre **après** la 185 (§2.49).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Constater la 185 appliquée | session de livraison, en lecture seule | `select to_regclass('public.mcp_prompts')` non nul |
| 2 | Reconstruire l'image `mcp` | session de livraison | `up -d --build --no-deps --wait mcp` (§4) |
| 3 | Constater | responsable, dans Claude ou ChatGPT | le menu du connecteur propose les cinq prompts de l'espace ; en choisir un insère son texte, précédé de « Espace : … » ; le journal des appels du connecteur porte une ligne `prompt:<identifiant>` |

**Retour arrière** : l'image précédente ; rien n'est écrit en base par la livraison.

### 2.52 `CRM-149` T3, décision 930 — Réglages ▸ Prompts du connecteur (LIVRÉE le 2026-11-18, révision `499cb253`, décision 937 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §17.7 ; `docs/DESIGN_SYSTEM.md` §5.104. **Aucune migration nouvelle, aucune variable, aucun secret.**
L'écran lit et écrit `mcp_prompts` : **la webapp exige la 185** — servie avant, l'écran rend son état d'erreur (relation
inconnue), le reste de l'application n'est pas touché. Elle se livre **après** la 185 (§2.49).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp | session de livraison | bâtie dans la cellule (§4) |
| 2 | Constater | responsable | Réglages ▸ « Prompts du connecteur » liste les cinq prompts ; un administrateur en ajoute un, le modifie, le supprime ; un membre non administrateur voit les commandes inactives |
| 3 | Publier le manuel | session de livraison | `scripts/manuel/publier.sh`, après la fenêtre, comme à chaque livraison : il porte le §33.7 et ses deux images (`CRM-149` T4) |

**Retour arrière** : la webapp précédente ; rien n'est écrit en base par la livraison.


### 2.53 `CRM-148`, décision 929 — l'infobulle de description épinglée (LIVRÉE le 2026-11-18, révision `499cb253`, décision 937 ; constat du responsable à faire)

`docs/DESIGN_SYSTEM.md` §5.58, « Épinglée — `CRM-148` ». **Aucune migration, aucune fonction, aucune variable, aucun
secret** : le seul composant `Infobulle` de la webapp change.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison | avec le lot qui l'emporte |
| 2 | Constater | responsable, sur un track ou un channel à description | survoler l'élément, cliquer dans la bulle : la croix paraît ; éloigner la souris, cliquer ailleurs : la bulle reste ; faire défiler son texte ; la croix la ferme. Au clavier : `Tab` jusqu'à l'élément, `Flèche bas`, `Échap` |

**Retour arrière** : la webapp précédente ; rien n'est écrit en base.

### 2.54 `CRM-151`, décisions 928 et 934 — « Supprimer ici » et « Supprimer partout » (LIVRÉE le 2026-11-18, révision `499cb253`, décision 937 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §29.11 ; `docs/DESIGN_SYSTEM.md` §5.102 (révisé par `CRM-151`). **Aucune migration, aucune
fonction, aucune variable, aucun secret** : les deux gestes appellent `public.delete_message` comme « Effacer » le faisait,
sans ou avec le déplacement dans la boîte ; le connecteur MCP ne change pas. La suspension d'une heure vit dans l'onglet
du navigateur (`sessionStorage`), jamais en base.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison | avec le lot qui l'emporte |
| 2 | Constater | responsable, sur un message de test de sa boîte | Inbox ▸ un message : « Supprimer ici » ouvre sa confirmation, « Annuler » la referme ; « Supprimer partout » rappelle le déplacement dans la boîte ; cocher « Ne plus demander pendant 1 heure » et supprimer : la rangée dit « Sans confirmation jusqu'à … », le message suivant se supprime au clic, « Redemander » rétablit la confirmation ; le message supprimé est dans « Corbeille » et se restaure |

**Retour arrière** : la webapp précédente ; rien n'est écrit en base par la livraison.

### 2.55 `CRM-152` T1 à T4, décisions 931 et 936 — les tracks d'une organisation ; rechercher, filtrer et trier la liste (LIVRÉE le 2026-11-18, révision `249813f1`, décision 941 ; constat du responsable à faire)

`docs/SPEC-organisations.md` §8 ; `docs/SCHEMA.md` « Migration `0186` » ; `docs/SPEC-mcp.md` §9.2 *tervicies*. Deux
fonctions `SECURITY INVOKER`, `organization_tracks` et `organization_list` ; **aucune table, aucune politique, aucune
donnée**, aucun verrou notable. Aucune variable, aucun secret ; aucune case nouvelle dans la matrice du connecteur.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 186 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 186 égale celle du dépôt ; `select to_regprocedure('public.organization_list(uuid, text, uuid[], text, text, boolean, integer, integer)')` non nul |
| 3 | Livrer la webapp et le manuel | session de livraison | **après le geste 1**, avec le lot qui les emporte (§4) |
| 4 | Reconstruire l'image `mcp` | session de livraison | **après le geste 1** : `up -d --build --no-deps --wait mcp` (§4) |
| 5 | Constater | responsable | Contacts ▸ Organisations : la colonne « Tracks » ; taper quelques lettres d'un nom dans « Rechercher » ne garde que les organisations qui les contiennent ; « Tracks », cocher un track ; « Recettes » ▸ « Avec recettes » ; trier par « Contacts » ; recharger la page : filtres et tri restent ; la fiche d'une organisation porte la ligne « Tracks » ; depuis l'assistant, `crm_organization_list` rend les tracks et le total |

**L'ordre compte** : la webapp ou l'image `mcp` livrées avant la 186 appelleraient des fonctions absentes — l'onglet
« Organisations » rendrait son erreur, l'outil un refus.
**Retour arrière** : la webapp et l'image précédentes ; la 186 peut rester (deux fonctions, rien d'autre), ou se retirer
comme le dit `docs/SCHEMA.md` « Migration `0186` ».

### 2.56 `CRM-154` T2, décisions 935 et 938 — réorganiser les channels d'un track, en base (LIVRÉE le 2026-11-18, révision `249813f1`, décision 941 ; constat du responsable à faire)

`docs/SPEC-administration-arborescence.md` §15.2 ; `docs/SCHEMA.md` « Migration `0187` ». Une fonction `SECURITY INVOKER`,
`reorder_channels` ; **aucune table, aucune politique, aucune donnée**, aucun verrou notable. Aucune variable, aucun
secret.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 187 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 187 égale celle du dépôt ; `select to_regprocedure('public.reorder_channels(uuid, uuid[])')` non nul |

**Seule, elle ne change rien de visible** : la webapp (T3, T4) qui l'appelle se livre **avec ou après** elle, jamais
avant.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0187` » : retirer la fonction, ce qui n'efface rien.

### 2.57 `CRM-154` T3 et T4, décisions 935 et 938 — réorganiser les channels : l'arborescence et la barre d'onglets (LIVRÉE le 2026-11-18, révision `249813f1`, décision 941 ; constat du responsable à faire)

`docs/SPEC-administration-arborescence.md` §15.3, §15.4 ; `docs/DESIGN_SYSTEM.md` §5.106. **Aucune migration de plus,
aucune variable, aucun secret** ; le connecteur MCP ne change pas. **Jamais avant la 187** (§2.56) : sans la fonction,
« Monter » et « Descendre » d'un channel et la poignée seraient refusés.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison | avec le lot qui l'emporte, la 187 appliquée |
| 2 | Constater | responsable, sur un track de plusieurs channels | tirer la poignée d'un onglet ailleurs : l'ordre change et tient au rechargement ; au clavier : `Tab` jusqu'à une poignée, `Espace`, `→`, `Entrée` ; `Échap` annule ; « Réorganiser » ouvre l'arborescence sur le track, déplié ; « Monter » d'un channel y fonctionne ; remettre l'ordre voulu |

**Retour arrière** : la webapp précédente ; l'ordre posé reste valide pour elle (des positions entières).

### 2.58 `CRM-153` T1 à T6, décisions 932, 939 et 942 — les catégories et le fil de commentaires d'une organisation : la base, les écrans, le connecteur (LIVRÉE le 2026-11-19, révision `39662806`, décision 950 ; constat du responsable à faire)

`docs/SPEC-organisations.md` §9.1 à §9.5 ; `docs/SPEC-mcp.md` §9.2 *quatervicies* ; `docs/SCHEMA.md` « Migration `0188` » ; `docs/SPEC-notifications.md` §51. Quatre
tables (`organization_categories`, `organization_category_links`, `organization_comments`,
`organization_comment_mentions`), treize politiques, quatre fonctions du schéma `app` et cinq déclencheurs ; la colonne
`notifications.subject_organization_id`, sa clé et un `check` ; les deux politiques des notifications remplacées ;
`organization_list` remplacée (`p_category_ids` en dernier). **Aucune donnée** : le catalogue naît vide (décision 939).
Verrou bref sur `notifications` (une colonne nulle sans défaut, une contrainte vérifiée sur une table petite). Aucune
variable, aucun secret ; aucune case nouvelle dans la matrice du connecteur (famille `organisations`, décision 932).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 188 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 188 égale celle du dépôt ; `select to_regprocedure('public.organization_list(uuid, text, uuid[], text, text, boolean, integer, integer, uuid[])')` non nul, l'ancienne signature nulle ; `select count(*) from public.organization_categories` vaut 0 |
| 3 | Livrer la webapp et le manuel | session de livraison | **après le geste 1**, avec le lot qui les emporte (§4) : Réglages ▸ Catégories d'organisations (T2), la fiche (T3), la liste (T4), le manuel §5.2, §10.9, §10.10, §10.13, §10.14 (T6) |
| 4 | Reconstruire l'image `mcp` | session de livraison | **après le geste 1** : `up -d --build --no-deps --wait mcp` (§4) — les quatre outils de T5 |
| 5 | Constater | responsable | Réglages ▸ Catégories d'organisations : « Nouvelle catégorie », en créer une ; la fiche d'une organisation : « Catégories », la cocher — elle paraît sous le nom dans la liste ; « Catégories » de la liste ne garde que les organisations qui la portent ; écrire un commentaire qui mentionne un collègue : sa cloche dit « … vous a mentionné à propos de … » et mène au commentaire ; archiver la catégorie : elle reste sur l'organisation, marquée archivée ; depuis l'assistant, `crm_organization_category_list` et `crm_organization_comment_list` |

**Seule, elle ne change rien de visible** : la webapp et l'image `mcp` livrées continuent d'appeler `organization_list`
par arguments nommés, sans `p_category_ids` — preuve : l'E2E `liste-organisations` et l'intégration du connecteur, rejoués
sur la 188. Les écrans (T2 à T4) et les outils (T5) se livrent **avec ou après** elle, jamais avant : sans elle, la fiche,
la liste et les outils rendraient leur erreur. **Aucune donnée n'est posée en production** : le seed §50 ne vit qu'en
développement ; le catalogue de production naît vide, et l'équipe le remplit.
**Retour arrière** : la webapp et l'image `mcp` précédentes ; puis, s'il le faut, la 188 comme le dit `docs/SCHEMA.md`
« Migration `0188` » ; les catégories et commentaires saisis
entre-temps sont perdus — un `pg_dump` des quatre tables d'abord.

### 2.59 `CRM-156` T1, décisions 944, 946 et 949 — les actions groupées de l'inbox, en base (LIVRÉE le 2026-11-19, révision `39662806`, décision 950 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §32.2 à §32.5 bis ; `docs/SCHEMA.md` « Migration `0189` ». **Aucune table, aucune colonne,
aucune donnée** : quatre fonctions — `app.inbox_scope_messages`, `app.code_refus_unitaire`, `public.inbox_bulk_count`,
`public.inbox_bulk_apply` —, `EXECUTE` des deux dernières à `authenticated` seul. Aucune variable, aucun secret ; pas de
connecteur (décision 944).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 189 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 189 égale celle du dépôt ; `select to_regprocedure('public.inbox_bulk_apply(jsonb, text, jsonb)')` et `select to_regprocedure('public.inbox_bulk_count(jsonb)')` non nuls ; `select has_function_privilege('anon', 'public.inbox_bulk_apply(jsonb, text, jsonb)', 'execute')` faux |

**Seule, elle ne change rien de visible** : aucun écran ne l'appelle avant T3. Les écrans (T3, T4) se livrent **avec ou
après** elle, jamais avant.
**Retour arrière** : supprimer les quatre fonctions (`docs/SCHEMA.md` « Migration `0189` ») ; aucune donnée n'est perdue.

### 2.60 `CRM-156` T2, décisions 945 et 947 — transfert, blocage d'un expéditeur, contacts depuis l'inbox, en base (LIVRÉE le 2026-11-19, révision `39662806`, décision 950 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §32.7, §32.8, §32.10 ; `docs/SCHEMA.md` « Migration `0190` » ; `docs/SPEC-notifications.md`
§52. Deux tables (`mail_message_transfers`, `mail_blocked_senders`), deux politiques, un déclencheur `BEFORE INSERT` sur
`mail_messages` ; **la politique `mail_messages_lecture` et `app.peut_voir_message` réécrites** (la voie du transfert) ;
`concerns_me` et `classer_message_automatiquement` reprises avec un ajout ; les listes fermées des types de notification
gagnent `mail_transfer` ; `import_contacts` change de signature (`p_source`, défaut `import`) ; `inbox_bulk_apply` reprise
avec l'action `transfer`. **Aucune donnée.** Verrou bref sur `mail_messages` (politique et déclencheur) et sur
`notifications` (contrainte vérifiée). Aucune variable, aucun secret ; pas de connecteur (décision 945). **Exige la 189.**

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 190, après la 189 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 190 égale celle du dépôt ; `select to_regclass('public.mail_message_transfers')` et `select to_regclass('public.mail_blocked_senders')` non nuls ; `select to_regprocedure('public.import_contacts(uuid, jsonb, boolean, text)')` non nul, `select to_regprocedure('public.import_contacts(uuid, jsonb, boolean)')` nul ; `select count(*) from pg_policies where schemaname = 'public'` vaut le compte d'avant plus deux |

**Seule, elle ne change rien de visible** : sans transfert ni blocage, la lecture des messages et « Seulement moi » rendent
exactement ce qu'ils rendaient ; la webapp livrée appelle `import_contacts` par arguments nommés, sans `p_source` — preuve :
pgTAP `0127` et l'E2E de l'import, rejoués sur la 190. Les écrans (T3, T4) se livrent **avec ou après** elle.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0190` » ; les transferts et blocages saisis entre-temps sont
perdus — un `pg_dump` des deux tables d'abord ; les mails mis à la corbeille par un blocage y restent, restaurables.

**La 191 s'y joint** (`CRM-156` T4, `docs/SCHEMA.md` « Migration `0191` ») : `definir_preference_notification` accepte
`mail_transfer` — sans elle, la case « Recevoir les transferts de mails » de Réglages ▸ Notifications est refusée à
l'écriture. Une fonction redéfinie, aucune donnée, aucun verrou durable. **Exige la 190 ; se livre avec la webapp de T4.**

| # | Geste | Qui | Comment |
|---|---|---|---|
| 3 | Appliquer la migration 191, après la 190 | session de livraison, dans la même fenêtre | `./runProd.sh --migrate` |
| 4 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 191 égale celle du dépôt ; `select prosrc like '%mail_transfer%' from pg_proc where oid = 'public.definir_preference_notification(text, boolean)'::regprocedure` vaut vrai |

**Retour arrière de la 191** : rejouer le corps de la `0067` ; rien n'est perdu.

**L'écran de `CRM-156` (T3, T4) se livre dans la même fenêtre, après les 189 à 191**, avec la webapp ; le seed n'y est
pour rien (il ne touche jamais la production). Aucune variable, aucun secret, aucun service nouveau.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 5 | Livrer la webapp | session de livraison, dans la même fenêtre | la livraison ordinaire de la webapp (§3.1) |
| 6 | Constater, à l'écran | responsable, en production | dans l'inbox : cocher deux conversations, « Marquer comme non lu », la confirmation compte, le compte rendu dit le fait ; « Filtrer sur cet expéditeur » sur un mail, puis « Retirer le filtre » ; « Transférer » un mail à un membre, qui le voit sous « Seulement moi » et reçoit la notification ; Réglages ▸ Notifications porte « Recevoir les transferts de mails » et l'enregistre ; Réglages ▸ Expéditeurs bloqués s'ouvre (vide). **Ne pas bloquer d'adresse réelle pour constater** : le blocage vaut pour tout l'espace |

**Retour arrière de l'écran** : la webapp précédente ; les transferts écrits restent lisibles par leur destinataire.

### 2.61 `CRM-155` T1 et T2, décisions 943 et 948 — les pastilles en filtres rapides dans l'inbox, et le filtre du connecteur (LIVRÉE le 2026-11-19, révision `39662806`, décision 950 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §31.12 ; `docs/DESIGN_SYSTEM.md` §5.108 ; `docs/SPEC-mcp.md` §9.2 *duovicies* (révisé).
**Aucune migration, aucune variable, aucun secret** : le filtre lit `mail_messages` et `mail_message_labels` sous la RLS
de `CRM-141` (migrations 183 et 184, livrées). Le connecteur garde sa matrice : famille `messagerie`, case « Consulter ».
**Indépendante du lot `CRM-156`** : elle se livre seule ou avec lui ; si `CRM-156` T3 (l'écran) part dans le même lot, la
webapp de `main` porte les deux.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison | avec le lot qui l'emporte |
| 2 | Reconstruire l'image `mcp` | session de livraison | avec la webapp, comme au §4 (`mcp`) ; sans elle, `crm_card_mail_list` n'a pas l'argument `labels` et ses mails ne disent pas leurs pastilles |
| 3 | Constater, à l'écran | responsable, dans l'inbox, un dossier qui a des mails à pastilles | « Filtrer par pastille » en tête de la liste ; un clic sur une pastille la teinte et filtre ; une seconde pastille élargit la liste (l'une ou l'autre) ; « Pastilles archivées » se déplie ; « Toutes les pastilles » efface ; au clavier, `Tab` puis `Espace` ; l'adresse garde le filtre au rechargement |
| 4 | Constater, au connecteur | responsable, depuis son assistant | demander les mails d'une affaire « qui portent la pastille Lead » : la réponse ne garde que ceux-là, et chaque mail dit ses pastilles |

**Retour arrière** : la webapp et l'image `mcp` précédentes ; aucune donnée n'est écrite. Une adresse à plusieurs
`pastille` ouverte par la webapp précédente n'en lit que la première valeur (`get`) — rien ne casse.

### 2.62 `CRM-157` T1, décisions 951, 953 et 955 — l'espace sans domaine refusé par son nom, et une relance due arrêtée, en base (LIVRÉE le 2026-11-20, révision `3df3bd7e`, décision 956 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §33.2, §33.2 bis ; `docs/SCHEMA.md` « Migration `0192` ». Trois fonctions redéfinies, une
contrainte élargie ; **aucune donnée, aucune variable, aucun secret**. Verrou bref sur `card_sequence_enrollments` (la
contrainte vérifiée sur les lignes existantes).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 192 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 192 égale celle du dépôt ; `select pg_get_constraintdef(oid) like '%workspace_reply_domain_missing%' from pg_constraint where conname = 'card_sequence_enrollments_motif_borne'` vrai ; `select prosrc like '%workspace_reply_domain_missing%' from pg_proc where proname = 'queue_outbound_email'` vrai |
| 3 | Lire l'effet attendu | session de livraison, en lecture seule | `select id, slug from public.workspaces where inbound_domain is null` : les espaces dont l'envoi est désormais refusé **par son nom** (il l'était déjà, sous `card_not_available`) ; `select count(*) from public.card_sequence_enrollments e join public.workspaces w on w.id = e.workspace_id where e.status = 'active' and w.inbound_domain is null` : les relances que le prochain passage du job fermera au lieu de les mettre en file sans destinataire |

**Seule, elle ne change rien de visible** à qui a un domaine. Sans domaine, l'écran livré dit encore son ancien texte
jusqu'à la webapp de T2 — il classait déjà tout `23514` sous « invalide » —, mais plus aucune relance ne part sans
destinataire. **Avant ou avec la webapp de T2 et T3.**
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0192` ».

### 2.63 `CRM-158`, décisions 952 et 954 — la file d'envoi vidée par la boucle de `mail-sync` (LIVRÉE le 2026-11-20, révision `3df3bd7e`, décision 956 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §34. **Aucune migration, aucune variable, aucun secret** : le correctif est une boucle de
`mail-sync` (`PiloteEnvoi`), qui vide la file toutes les trente secondes ; il suffit de **reconstruire l'image**. Aujourd'hui,
rien ne vide la file en production, et aucun mail ne part (décision 952). **Pas d'envoi déclenché à la main** en attendant
(décision 952). Indépendante des autres unités du lot.

**À la reconstruction, tout envoi `queued` déjà dû part dans la première minute**, aussi ancien soit-il. Les deux mails de
Thomas en sont l'objet. D'autres envois en file depuis longtemps (un digest, une relance) partiraient aussi : le geste 1 les
fait voir **avant**.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Relire la file, avant la fenêtre | session de livraison, en lecture seule | `select id, status, subject, created_at, next_attempt_at, attempts from public.mail_outbox where status in ('queued', 'sending') order by created_at` dans le conteneur de la base. Au-delà des deux mails de Thomas, montrer la liste au responsable : un envoi qu'il ne veut plus voir partir est **annulé par son auteur**, depuis l'outbox (« En file », « Annuler »), avant le geste 2 |
| 2 | Reconstruire `mail-sync` | session de livraison, dans la fenêtre | `up -d --build --no-deps --wait mail-sync`, par `compose_prod` (§4) : `up -d` seul ne reconstruit pas l'image |
| 3 | Constater le démarrage | session de livraison, en lecture seule | `docker logs` de `mail-sync` : une ligne `outbox_loop_started` avec `intervalle_secondes` à 30, puis, dans la minute, `outbox_flushed` avec ses compteurs (`reserved`, `sent`) |
| 4 | Constater le départ | session de livraison, en lecture seule, une minute après le geste 2 | la requête du geste 1 ne rend plus les deux mails de Thomas : ils sont `sent` (ou `failed` avec un code, si leur serveur d'envoi les refuse — à dire au responsable). `scripts/spark/verifier.sh --revision <condensé>` rend le contrôle 10 « OK » (aucun envoi dû depuis plus de cinq minutes, aucun orphelin) |
| 5 | Constater, à l'écran | responsable, en production | Thomas reçoit ses deux mails ; l'inbox, « Envoyés », les montre ; un mail neuf mis en file depuis une affaire passe dans « Envoyés » en moins d'une minute |

**Retour arrière** : l'image `mail-sync` précédente. La file cesse alors de se vider, comme avant la livraison ; rien n'est
perdu, et les envois mis en file entre-temps attendent la livraison suivante.

### 2.64 `CRM-157` T2 et T3, décisions 951, 953 et 955 — l'envoi impossible dit avant qu'on rédige, et la messagerie dans le guide de démarrage (LIVRÉE le 2026-11-20, révision `3df3bd7e`, décision 956 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §33.3, §33.4 ; `docs/SPEC-onboarding.md` §11 ; `docs/DESIGN_SYSTEM.md` §5.110. **La webapp
seule** : aucune migration de plus, aucune variable, aucun secret, aucun connecteur (décision 951). **Avec ou après la
192** (§2.62) : sans elle, le refus d'un espace sans domaine reste `card_not_available`, que l'écran dit alors
« affaire indisponible » au lieu du domaine absent ; rien ne casse.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp de `main` | session de livraison | avec le lot qui l'emporte, la 192 appliquée |
| 2 | Constater, l'envoi | responsable | dans un espace **sans** domaine (s'il en reste un), « Écrire un message » sur une affaire : l'avertissement en tête, « Mettre en file » éteint, et le lien « Régler le domaine de l'espace » pour un super-administrateur ; dans un espace **avec** domaine, rien ne change, et un message vide est refusé par « Le message est vide : écrivez-le avant de l'envoyer. » |
| 3 | Constater, le guide | responsable | Réglages ▸ Guide de démarrage : huit étapes ; la boîte système, le domaine et votre adresse d'expédition, « Fait » ou « À faire » selon l'espace ouvert ; à faire, l'étape dit où la régler |

**Retour arrière** : la webapp précédente ; rien n'est écrit en base par ces écrans.

### 2.65 `CRM-159` T1 à T4, décisions 957 et 958 — les pastilles cachées : Spam cachée, la liste de l'inbox, ses compteurs et la recherche masqués, l'écran, le connecteur et le manuel (LIVRÉE le 2026-11-21, révision `dd9ac2c3`, décision 962 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §31.13 ; `docs/SCHEMA.md` « Migration `0193` ». Une colonne (`mail_labels.hidden`), une
donnée (Spam cochée dans chaque espace), cinq fonctions nouvelles, cinq redéfinies ; **aucune variable, aucun secret**.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 193 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 193 égale celle du dépôt ; `select count(*) from public.mail_labels where hidden` égal au nombre d'espaces qui ont une pastille « Spam » (`select count(*) from public.mail_labels where lower(btrim(name)) = 'spam'`) ; `select to_regprocedure('public.inbox_messages(uuid,boolean,uuid[],text,integer)') is not null` vrai |
| 3 | Lire l'effet attendu | session de livraison, en lecture seule | `select count(distinct (m.workspace_id, app.cle_fil(m.references_ids, m.rfc822_message_id))) from public.mail_message_labels x join public.mail_labels l on l.id = x.label_id and l.hidden join public.mail_messages m on m.id = x.message_id where x.applied and m.deleted_at is null` : les fils que l'inbox masquera par défaut (le spam que l'IA a déjà posé) |
| 4 | Livrer la webapp de T2 | session de livraison, dans la même fenêtre que le geste 1 | la webapp bâtie à la révision du lot : la liste lue par `rpc/inbox_messages`, la mention, la case des réglages, la palette |
| 5 | Livrer l'image `mcp` de T3 | session de livraison | l'image reconstruite à la révision du lot ; `crm_mail_label_list` rend `hidden`, `crm_search` rend `hidden_mails` |
| 6 | Publier le manuel | session de livraison | §4.6, §12.2 et §12.6, et leurs images (`mails-masques`, `fils-masques`, `fiche-d-une-pastille`) |
| 7 | Constater | le responsable | dans l'inbox, les fils Spam masqués et « N fils masqués (Spam) » sous la liste ; « Spam » activée les montre ; Réglages ▸ Pastilles des mails : « Cachée » sur Spam, la case dans la fiche ; la palette dit les mails masqués |

**Avec la webapp de T2, et non avant** : la 193 seule masque les fils Spam des compteurs et de la recherche, mais la liste de
l'écran déjà livré lit encore la table et les montre — les compteurs ne compteraient plus ce que la liste affiche. Livrer
la 193 et la webapp de T2 dans la même fenêtre. **Indépendante de la 194** (`CRM-160`), qui redéfinit `concerns_me` : la 193
l'appelle.
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0193` ».

### 2.66 `CRM-160`, décisions 959 et 960 — « Seulement moi » retient les réponses reçues dans une affaire (LIVRÉE le 2026-11-21, révision `dd9ac2c3`, décision 962 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §27.7 ; `docs/SCHEMA.md` « Migration `0194` ». Une seule fonction redéfinie
(`public.concerns_me`, même signature) ; **aucune table, aucune donnée, aucune variable, aucun secret**.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 194 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 194 égale celle du dépôt ; `select pg_get_functiondef('public.concerns_me(public.mail_messages)'::regprocedure) like '%card_placements%'` vrai |
| 3 | Lire l'effet attendu | session de livraison, en lecture seule | `select count(*) from public.mail_messages m where m.direction = 'inbound' and m.card_id is not null and m.deleted_at is null and exists (select 1 from public.card_placements p where p.card_id = m.card_id and p.archived_at is null and p.owner_id is not null)` : les mails reçus rattachés qui concerneront au moins leur responsable (mesuré le 2026-11-20 : 5 des 12 reçus rattachés ne concernaient personne) |
| 4 | Livrer la webapp | session de livraison, dans la même fenêtre | la webapp bâtie à la révision du lot : le corps de l'état vide de « Seulement moi » nomme les réponses reçues dans une affaire |
| 5 | Livrer l'image `mcp` | session de livraison | l'image reconstruite à la révision du lot : la description de `crm_card_mail_list` dit la règle élargie de `only_me` (le comportement suit la 194 sans elle) |
| 6 | Publier le manuel | session de livraison | §12.2 « Seulement moi », et ses images `seulement-moi` et `seulement-moi-vide` |
| 7 | Constater | le responsable | dans l'inbox, « Seulement moi » cochée : une réponse reçue à l'adresse d'une affaire dont il est responsable, ou d'un fil où il a écrit, paraît dans le dossier de l'affaire, non lue |

**Indépendante de la 193** (`CRM-159`), qui appelle `concerns_me` : l'ordre des deux est indifférent. La 194 seule suffit au
comportement ; la webapp, l'image `mcp` et le manuel n'en changent que les textes.
**Retour arrière** : rejouer la définition de `concerns_me` de la 190 (`docs/SCHEMA.md` « Migration `0194` »).

### 2.67 `CRM-161` T1, décisions 965 et 967 — l'inbox d'un espace : la liste, ses compteurs et ses actions groupées ne lisent que l'espace demandé (LIVRÉE le 2026-11-21, révision `377ac6e5`, décision 977 ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §35 ; `docs/SCHEMA.md` « Migration `0195` ». Trois fonctions remplacées (l'ancienne signature
supprimée), une redéfinie, une ajoutée ; **aucune table, aucune donnée, aucune variable, aucun secret**.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 195 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` |
| 2 | Livrer la webapp | session de livraison, **dans la même fenêtre** | la webapp bâtie à la révision du lot. **Indispensable** : la 195 supprime les anciennes signatures de `inbox_messages`, `inbox_hidden_counts` et `inbox_arborescence` ; une webapp antérieure ne lit plus l'inbox (`404`, `PGRST202`) tant que la nouvelle n'est pas servie |
| 3 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 195 égale celle du dépôt ; `select count(*) from pg_proc where proname in ('inbox_messages','inbox_hidden_counts','inbox_arborescence') and pronamespace = 'public'::regnamespace` vaut **3** (une signature chacune) ; `inbox_unread_by_workspace` existe |
| 4 | Constater | le responsable | dans l'inbox, rien ne change pour un espace unique ; un membre de plusieurs espaces ne voit plus, dans « Non classés », que les mails de l'espace courant (le premier par nom, jusqu'à la tranche T2) |

**L'image `mcp` n'est pas concernée** : aucun outil n'appelle ces fonctions (`docs/SPEC-espace-courant.md` §6).
**Retour arrière** : supprimer les quatre fonctions publiques de la 195, rejouer les sections 3 à 6 de la 193, et servir la
webapp précédente dans la même fenêtre.

### 2.68 `CRM-161` T2.a, décision 967 — l'espace en tête des adresses de l'inbox, des tracks et des réglages ; les anciennes adresses redirigées (LIVRÉE le 2026-11-21, révision `377ac6e5`, décision 977 ; constat du responsable à faire)

`docs/SPEC-espace-courant.md` §15 ; `docs/SCHEMA.md` « Migration `0196` ». Une contrainte, une fonction redéfinie ; **aucune
table, aucune donnée, aucune variable, aucun secret**.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Relire les slugs | session de livraison, en lecture seule, juste avant la fenêtre | `select slug from public.workspaces where slug = any (array['aide','plateforme','contacts','objectifs','couts','pilotage','temps','rentabilite','ma-journee','affaires-figees','demarrage','connexion','auth','inbox','tracks','reglages'])` rend **zéro ligne**. *Constaté le 2026-11-21 : un espace, `crm`.* |
| 2 | Appliquer la migration 196 | session de livraison, dans la fenêtre du §2.67 (§3.1) | `./runProd.sh --migrate` (la 195 et la 196 ensemble) |
| 3 | Livrer la webapp | session de livraison, dans la même fenêtre | la webapp bâtie à la révision du lot |
| 4 | Constater | session de livraison | `/inbox` mène à `/crm/inbox` ; un lien d'affaire du résumé quotidien (`/tracks/…/cards/…`) mène à `/crm/tracks/…/cards/…` |
| 5 | Constater | le responsable | les adresses de l'inbox, des tracks et des réglages portent `crm` ; un ancien favori fonctionne encore |

**L'état intermédiaire entre les deux lots** (accord de la session de livraison, 2026-11-21) : jusqu'à `CRM-161` T3, Carnet,
Organisations, Objectifs et Pilotage suivent l'espace courant de l'onglet au lieu d'être globaux. Sans effet en production tant
qu'elle n'a qu'un espace.
**L'image `mcp` n'est pas concernée en T2.a** : `crm_mail_prepare` rend encore `/inbox?brouillon=…`, que la redirection sert
(T4 la reprendra). *Reprise par T4 : §2.84.*
**Retour arrière** : la webapp précédente ; la contrainte se retire sans perte (`docs/SCHEMA.md` « Migration `0196` »).

### 2.69 `CRM-162` T1, décisions 964, 966, 968, 969 et 972 — déplacer un track entier d'un espace à un autre, en base (LIVRÉE le 2026-11-21, révision `377ac6e5`, décision 977 ; constat du responsable à faire)

`docs/SPEC-deplacement-track.md` ; `docs/SCHEMA.md` « Migration `0197` ». Deux tables, sept fonctions nouvelles, dix-neuf
reprises (dix-huit gardes de déclencheurs, le classement d'un mail entrant), deux contraintes élargies, **toutes les clés
étrangères composites rendues différables** (`DEFERRABLE INITIALLY IMMEDIATE`, sans revalidation) ; **aucune donnée,
aucune variable, aucun secret**. Verrou bref sur les tables dont une contrainte change.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 197 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` ; **après la 195 et la 196** (`CRM-161`) |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 197 égale celle du dépôt ; `select count(*) from pg_constraint where contype = 'f' and connamespace = 'public'::regnamespace and cardinality(conkey) > 1 and not condeferrable` vaut 0 ; `select to_regprocedure('public.move_track(uuid,uuid,text)') is not null` vrai |

**Seule, elle ne change rien de visible** : le geste n'a pas encore d'écran (T2), et aucune donnée n'est déplacée. Le
classement d'un mail entrant gagne la règle 1 bis, sans effet tant qu'aucun alias n'existe. **Avant ou avec la webapp de T2.**
**Retour arrière** : comme le dit `docs/SCHEMA.md` « Migration `0197` ».

### 2.70 `CRM-162` T2 — l'écran du déplacement d'un track : Plateforme ▸ Espaces ▸ la fiche d'un espace (LIVRÉE le 2026-11-21, révision `377ac6e5`, décision 977 ; constat du responsable à faire)

`docs/SPEC-deplacement-track.md` §10, §13 ; `docs/DESIGN_SYSTEM.md` §5.112 ; `docs/SCHEMA.md` « Migration `0198` ». Une
fonction nouvelle (`plateforme_tracks`), une reprise (`move_track`, qui écrit aussi les noms des deux espaces) ; la webapp.
**Aucune donnée, aucune variable, aucun secret** ; l'image `mcp` n'est pas concernée (connecteur : non, décision 964).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 198 | session de livraison, dans la fenêtre de la 197 (§3.1) | `./runProd.sh --migrate` ; **après la 197** |
| 2 | Livrer la webapp | session de livraison | dans la même fenêtre : l'écran appelle `plateforme_tracks`, absente sans la 198 |
| 3 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 198 égale celle du dépôt ; `select to_regprocedure('public.plateforme_tracks(uuid)') is not null` vrai ; la fiche d'un espace, sous le super-administrateur, montre le bloc « Tracks » ; **aucun déplacement n'est joué en production** pour constater |

**Ce qui devient visible** : au seul super-administrateur, le bloc « Tracks » de la fiche d'un espace et sa commande
« Déplacer vers un autre espace » ; le journal de la plateforme et l'historique d'une affaire savent dire un déplacement.
Avec un seul espace en production, l'arrivée ne propose aucun choix. **Retour arrière** : la webapp précédente ; puis
comme le dit `docs/SCHEMA.md` « Migration `0198` ».

### 2.71 `CRM-162` T3 — l'ancienne adresse d'un track déplacé, le manuel (LIVRÉE le 2026-11-21, révision `377ac6e5`, décision 977 ; constat du responsable à faire)

`docs/SPEC-deplacement-track.md` §12, §14 ; `docs/manual.md` §32.6 bis. **Aucune migration, aucune variable, aucun secret** ;
le seed (« Studio Lumen » et ses homonymes, `docs/SPEC-seed.md` §54) ne vaut que pour le développement.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp | session de livraison | la même que celle des §2.69 et §2.70 ; la redirection lit `track_current_address` (la 197) et suppose le filtre par espace de `CRM-161` (21153c73) |
| 2 | Publier le manuel | session de livraison | `scripts/manuel/publier.sh --spark` : la section 32.6 bis et ses sept images |
| 3 | Constater | le responsable | la fiche de l'espace, sous le superadministrateur : le bloc « Tracks » ; le manuel : §32.6 bis et ses images. **Aucun déplacement n'est joué en production pour constater** : avec un seul espace, l'arrivée ne propose aucun choix |

**Retour arrière** : la webapp et le manuel précédents.

### 2.72 `CRM-163`, décision 973 — la passe des pastilles ne bloque plus l'assistant (LIVRÉE le 2026-11-21, révision `377ac6e5`, décision 977 ; constat du responsable à faire)

`docs/SPEC-ia.md` §16 ; `docs/SCHEMA.md` « Migration `0199` ». Une migration (le bail de la passe), les sources de `functions`
(`main`, le répertoire nouveau `_ia-pastilles`, `ia`). **Aucune variable, aucun secret** ; le simulateur
(`pastilles_lentes`) n'existe qu'en développement.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 199 | session de livraison, dans la fenêtre du lot (§3.1) | `./runProd.sh --migrate` ; **après la 198** |
| 2 | Livrer les sources de `functions`, puis **redémarrer `functions`** dans la même fenêtre : ses sources sont montées et sa définition ne change pas, si bien que `./runProd.sh` ne le recrée pas et que `main` garderait l'ancien routage en mémoire | session de livraison | `scripts/spark/livrer.sh`, puis `docker restart p2enjoy-functions` (jamais un `docker compose` nu, `docs/CloudWorker.md` §2.2 *bis*) |
| 3 | Constater, en lecture seule | session de livraison | le registre gagne la 199 ; `select command from cron.job where jobname = 'p2enjoy-pastilles-evaluation'` rend toujours `select app.pastilles_reveiller();`, et `pg_get_functiondef('app.pastilles_reveiller()'::regprocedure)` vise toujours `http://functions:9000/ia/pastilles/evaluer` ; `select leased_until from app.label_pass_lease` se pose puis se vide au fil des passes ; le journal de `functions` porte `"voie":"_ia-pastilles"` pour la passe |
| 4 | Constater sur une journée | le responsable, avec la session de livraison | aucune ligne `edge_request_failed` de `ia` au journal de `functions` (`docker logs p2enjoy-functions 2>&1 \| grep edge_request_failed \| grep -c '"function":"ia"'`, `0` attendu) ; l'assistant répond pendant une passe |

**Ce qui devient visible** : rien, sinon que l'assistant répond pendant une passe des pastilles. **Retour arrière** : les
sources précédentes de `functions`, puis un redémarrage ; la migration comme le dit `docs/SCHEMA.md` « Migration `0199` » —
sans elle, l'ancienne fonction de réveil revient, et la nouvelle passe appelle en vain `release_label_pass`, ce qu'elle dit
au journal sans échouer.

### 2.73 `CRM-164`, décisions 978 et 979 — un renouvellement répété ne coupe plus la session du connecteur ; les erreurs de protocole journalisées (LIVRÉE le 2026-11-24, révision `4d836b4e`, décision 984 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §3.3 bis et §11. L'image `mcp` seule : la fenêtre de renouvellement (`crm_mcp/autorisation.py`) et
l'enveloppe du journal (`crm_mcp/journal_protocole.py`). **Aucune migration, aucune variable, aucun secret**. Le volume
`mcp-etat` n'est pas touché : les connexions en cours survivent à la reconstruction.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Reconstruire l'image `mcp` | session de livraison, dans la fenêtre du lot | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) |
| 2 | Constater, en lecture seule | session de livraison | `/sante` et `/pret` à `200` ; au journal du service, `docker logs p2enjoy-mcp 2>&1 \| grep -c '"evenement": "protocole_erreur"'` compte des lignes dès les premières connexions (le `401` de découverte, en `info`) ; aucune ligne ne porte de jeton, de message ni d'adresse |
| 3 | Constater sur un long travail | le responsable | un long travail ChatGPT (plus d'une heure, des centaines d'appels) va au bout sans reconnexion ; au journal, des `renouvellement_rejoue` peuvent paraître, et aucun `invalid_grant` ne suit une rotation de quelques secondes |

**Ce qui devient visible** : rien à l'écran ; un assistant qui renouvelle deux fois le même jeton n'est plus déconnecté. Un
redémarrage du service ferme les fenêtres ouvertes (elles vivent en mémoire), ce qui ne fait que rendre le refus d'avant.
**Retour arrière** : l'image précédente du connecteur, reconstruite à la révision d'avant.

### 2.74 `CRM-165` T1, décisions 980 et 983 — les consignes de la plateforme, en base (LIVRÉE le 2026-11-24, révision `3e0bdc47`, décision 987 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §18 ; `docs/SCHEMA.md` « Migration `0200` ». Une table d'une ligne, quatre fonctions, le geste
`connector_instructions_set` ajouté au journal de la plateforme ; **aucune donnée, aucune variable, aucun secret**. Verrou bref
sur `plateforme_journal` (sa contrainte est reposée).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration 200 | session de livraison, dans une fenêtre (§3.1) | `./runProd.sh --migrate` ; **après la 199** |
| 2 | Constater | session de livraison, en lecture seule | le registre gagne une ligne, l'empreinte de la 200 égale celle du dépôt ; `select count(*) from public.connector_instructions` vaut 1 ; `select to_regprocedure('public.platform_set_connector_instructions(text)') is not null` vrai |

**Seule, elle ne change rien de visible** : l'image `mcp` qui envoie le texte (T2) et l'écran qui l'écrit (T3) suivent. **Avant
ou avec l'image `mcp` de T2.** Sans elle, le service de T2 rend le socle seul (son mode dégradé). **Retour arrière** : comme le dit
`docs/SCHEMA.md` « Migration `0200` ».

### 2.75 `CRM-165` T2, décisions 980 et 983 — le connecteur envoie les consignes de la plateforme (LIVRÉE le 2026-11-24, révision `3e0bdc47`, décision 987 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §18.4. L'image `mcp` seule : le middleware des consignes (`crm_mcp/consignes.py`) et son inscription
(`crm_mcp/application.py`). **Aucune variable, aucun secret** ; le volume `mcp-etat` n'est pas touché. **Après la 200**
(§2.74) : sans elle, le service part en mode dégradé (le socle seul) et le journal le dit à chaque connexion.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Reconstruire l'image `mcp`, **explicitement** | session de livraison, dans la fenêtre du lot, après la 200 | `up -d --build --no-deps --wait mcp`, par `compose_prod` (§4) : la livraison ne reconstruit pas cette image d'elle-même |
| 2 | Constater, en lecture seule | session de livraison | `/sante` et `/pret` à `200` ; au journal du service, une ligne `"evenement": "socle_publie"` au démarrage ; `select length(base) > 0 and base_published_at is not null from public.connector_instructions` vrai ; aucune ligne `consignes_plateforme_indisponibles` après une connexion |

**Ce qui devient visible** : rien à l'écran tant que T3 n'est pas livrée ; le texte de la plateforme est vide en production,
et un texte vide n'ajoute rien : les assistants reçoivent les mêmes consignes qu'avant. **Retour arrière** : l'image
précédente du connecteur, reconstruite à la révision d'avant.

### 2.76 `CRM-161` T3.a — le filtre « Espace » et la provenance, sur « Affaires figées » (LIVRÉE le 2026-11-24, révision `3e0bdc47`, décision 987 ; constat du responsable à faire)

`docs/SPEC-espace-courant.md` §16.2 et §16.5 ; `docs/DESIGN_SYSTEM.md` §5.115. La webapp seule : `lib/provenance.ts`,
`FiltreEspaces`, la page « Affaires figées ». **Aucune migration, aucune variable, aucun secret** ; la règle `cards_figees`
rendait déjà `workspace_id`. Le manuel construit (chapitres 3 et 7) part avec elle.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp et le manuel construit | session de livraison, dans la fenêtre du lot | comme toute livraison de la webapp (§4) |
| 2 | Constater | le responsable | une personne d'un seul espace voit « Affaires figées » inchangée : ni bouton « Espace », ni nom d'espace ; une personne de deux espaces voit le nom de l'espace après le compte de chaque groupe, et le bouton « Espace » isole un espace, l'adresse portant `?espaces=` |

**Ce qui devient visible** : rien pour une personne d'un seul espace, ce qui est le cas de toute la production aujourd'hui.
**Retour arrière** : la webapp de la révision d'avant.

### 2.77 `CRM-165` T3, décisions 980 et 983 — l'écran des consignes, le journal traduit, le manuel (LIVRÉE le 2026-11-24, révision `3e0bdc47`, décision 987 ; constat du responsable à faire)

`docs/SPEC-mcp.md` §18.5, §18.6 ; `docs/DESIGN_SYSTEM.md` §5.114. La webapp et le manuel : le bloc « Consignes aux
assistants » de Plateforme ▸ Connecteur MCP, le geste `connector_instructions_set` traduit au journal de la plateforme, le
§33.8 du manuel. **Aucune variable, aucun secret.** **Après la 200 et avec l'image `mcp` de T2** (§2.74, §2.75) : sans la
200, le bloc rend son erreur de lecture ; sans l'image, le socle s'affiche « pas encore publié ».

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp et le manuel | session de livraison, dans la fenêtre du lot | comme toute livraison de la webapp (§4) |
| 2 | Constater, en lecture seule | session de livraison | Plateforme ▸ Connecteur MCP montre le bloc, « Jamais modifiées. », et le socle déplié avec sa date de publication |
| 3 | Constater | le responsable | écrire un texte, « Enregistrer » ; le journal de la plateforme porte « Consignes du connecteur modifiées » sans le texte ; un assistant **reconnecté** reçoit le texte après les consignes fixes |

**Retour arrière** : la webapp de la révision d'avant ; un texte déjà écrit reste en base, et l'image `mcp` continue de
l'envoyer : le vider avant, si l'on revient en arrière.

### 2.78 `INC-365`, décisions 985 et 986 — le bloc « Relance automatique » attend ses lectures (LIVRÉE le 2026-11-24, révision `3e0bdc47`, décision 987 ; constat du responsable à faire)

`docs/DESIGN_SYSTEM.md` §5.42 ; `docs/SPEC-modeles-emails.md` §13.8. La webapp seule : `BlocSequenceCard`. **Aucune migration,
aucune variable, aucun secret.**

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp | session de livraison, dans la fenêtre du lot | comme toute livraison de la webapp (§4) |
| 2 | Constater | le responsable | à l'ouverture d'une fiche d'affaire, le bloc « Relance automatique » montre un bref squelette, puis « Aucune relance n'est armée » et le geste, ou l'état d'une relance armée — jamais l'un puis l'autre |

**Ce qui devient visible** : le squelette, le temps des trois lectures. **Retour arrière** : la webapp de la révision d'avant.
### 2.79 `CRM-161` T3.b — le filtre « Espace » et la provenance des listes sans backend (« Rentabilité », « Coûts » et leurs onglets « À saisir », « Ma journée », le carnet, les objectifs, la cloche, la recherche) (LIVRÉE le 2026-11-24, révision `ff2804ee`, décision 988 ; constat du responsable à faire)

`docs/SPEC-espace-courant.md` §16.3 et §16.5 ; `docs/DESIGN_SYSTEM.md` §5.115. La webapp seule : `FiltreEspaces` scindé
(bouton et panneau), « Rentabilité » (filtre en mémoire, la ligne de chaque track nomme son espace), « Coûts » (la lecture des
tracks restreinte au filtre, le nom de l'espace sous chaque track du tableau), « Ma journée » (`card_placements.workspace_id`
lu, le nom de l'espace sous chaque affaire, filtre en mémoire, la portée qui garde le filtre), le carnet (global : la
colonne « Espace », le filtre, « Dans l'espace X » sur les commandes ; le sélecteur d'organisations de la création et de
la modification ne lit que l'espace concerné), la liste des objectifs (une section par espace, la création dite), la cloche et la recherche (le nom de l'espace sous
chaque élément, sans filtre, décision 963), les onglets « À saisir » (le nom de l'espace sous l'affaire, lu par la relation
`cards.workspace_id`). **Aucune migration, aucune variable, aucun secret** :
`rentabilite_affaires` rendait déjà `workspace_id`, et `tracks`, `card_placements`, `contacts`, `organizations` et
`goal_boards` et `notifications` portent leur `workspace_id`, lu sous la RLS existante ; `recherche_globale` le rendait
déjà. Le manuel construit (chapitres 3, 4, 5, 6, 8, 10, 26 et 29) part avec elle. *T3.b complète en développement le 2026-11-24 (7a) ; la session de livraison groupe le lot.*

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp et le manuel construit | session de livraison, dans la fenêtre du lot | comme toute livraison de la webapp (§4) |
| 2 | Constater | le responsable | une personne d'un seul espace voit « Rentabilité », « Coûts », « Ma journée », le carnet, les objectifs, la cloche et la recherche inchangés : ni bouton « Espace », ni nom d'espace ; une personne de deux espaces voit le nom de l'espace sur la ligne de chaque track (« Rentabilité »), sous chaque track du tableau (« Coûts ») , sous chaque affaire (« Ma journée ») et dans la dernière colonne du carnet, où « Nouveau contact » dit « Dans l'espace X » et n'offre que les organisations de cet espace, , en une section par espace dans la liste des objectifs, et sous chaque notification et chaque résultat de recherche (sans bouton) ; le bouton « Espace » isole un espace, l'adresse portant `?espaces=` |

**Ce qui devient visible** : rien pour une personne d'un seul espace, ce qui est le cas de toute la production aujourd'hui.
**Retour arrière** : la webapp de la révision d'avant.

### 2.80 `CRM-161` T3.c — `organization_list` lit plusieurs espaces et `temps_valorise` rend l'espace de chaque ligne (les migrations 201 et 202) ; les organisations et Temps ▸ Rapport de tous les espaces (webapp et manuel) (LIVRÉE le 2026-11-25, révision `e550be2d`, décision 993 ; constat du responsable à faire)

`docs/SPEC-espace-courant.md` §16.8 ; `docs/SCHEMA.md` « Migrations `0201` et `0202` ». **Deux fonctions remplacées, aucune
table, aucune variable, aucun secret.** La 201 : `organization_list` gagne `p_workspace_ids uuid[]`, en dernier, et rend
`workspace_id` avant `total_count` ; `p_workspace_id` devient facultatif. La 202 : `temps_valorise` rend `workspace_id` en
dernière colonne. **Compatibles avec la webapp livrée et avec le connecteur** : tous deux appellent ces fonctions par le nom
de leurs paramètres, avec `p_workspace_id`, et ne lisent que les colonnes qu'ils nomment ; l'appel positionnel d'avant garde
son sens. Elles peuvent donc partir **seules, avant la webapp de T3.c**, qui les appelle avec `p_workspace_ids` et lit
`workspace_id` et ne part qu'avec elles ou après elles. Aucune image `mcp` à reconstruire. *Écrites et prouvées en
développement le 2026-11-24 (7a) : pgTAP `0187` et `0188`, et les suites des deux fonctions ; empreintes identiques avant
et après.*

**La webapp et le manuel de T3.c** (`docs/SPEC-espace-courant.md` §16.8.3 ; `docs/DESIGN_SYSTEM.md` §5.115) : l'onglet
« Organisations » de tous les espaces lus — la colonne « Espace », la dernière ; le bouton « Espace » dans la barre, le filtre
par la lecture (`p_workspace_ids`) ; les cases « Tracks » et « Catégories » des espaces affichés, groupées par espace ; « Dans
l'espace X » sur la création — et Temps ▸ Rapport — la colonne « Espace », le filtre en mémoire. Le manuel construit
(chapitres 10 et 28) part avec elle. **La webapp exige les migrations 201 et 202** : elle part avec elles ou après elles,
jamais avant. *Complète en développement le 2026-11-25 (7a).*

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la 201 puis la 202 | session de livraison, dans la fenêtre du lot | `runProd.sh --migrate` (§3), après la 200 ; registre à 200 lignes |
| 2 | Relire | session de livraison | une seule `organization_list`, à dix arguments, rendant `workspace_id` ; `temps_valorise` rendant `workspace_id` en dernière colonne ; la liste des organisations de la webapp et `crm_organization_list` rendent ce qu'elles rendaient |
| 3 | Livrer la webapp et le manuel construit | session de livraison, dans la même fenêtre ou une suivante | comme toute livraison de la webapp (§4), après les gestes 1 et 2 |
| 4 | Constater | le responsable | une personne d'un seul espace voit l'onglet « Organisations » et le rapport de temps inchangés : ni bouton « Espace », ni colonne ; une personne de deux espaces y voit la dernière colonne « Espace », le bouton « Espace » qui isole un espace (`?espaces=`), les cases « Tracks » et « Catégories » groupées sous le nom de chaque espace, et « Dans l'espace X » à côté de « Nouvelle organisation » |

**Retour arrière** : pour la 201, supprimer la signature à dix arguments puis rejouer la section 7 de la `0188` ; pour la
202, supprimer la fonction puis rejouer sa section 2 de la `0150`. La webapp de T3.c, si elle est livrée, se retire avec
elles.

### 2.81 `CRM-161` T3.d — le plafond journalier de la saisie du temps compte tous les espaces de la personne (la migration 203 ; le Pilotage et Temps ▸ Saisie suivent) (LIVRÉE le 2026-11-26, révision `66a7bb3a`, décision 1003 ; constat du responsable à faire)

`docs/SPEC-espace-courant.md` §16.9.3 ; `docs/SCHEMA.md` « Migration `0203` » ; décisions 981 et 989. **Une fonction de déclencheur
remplacée** (`app.saisies_temps_plafond`), aucune table, aucune variable, aucun secret : le verrou et la somme portent la
personne et le jour, sans l'espace ; le message `plafond journalier` est gardé, son détail ne dit plus de minutes. **Compatible
avec la webapp et le connecteur livrés** (`crm_time_set` reconnaît le refus par son message). **Après la 202.** Elle peut partir
seule, avant la webapp de T3.d. *Écrite et prouvée en développement le 2026-11-25 (7a) : pgTAP `0189`, `0082` et `0184` révisées ;
API `plafond-tous-espaces`.*

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Lire la production avant** | session de livraison | compter les couples personne × jour dont le total des saisies, tous espaces confondus, dépasse 420 minutes : `select count(*) from (select profile_id, jour from public.saisies_temps group by 1, 2 having sum(minutes) > 420) t` — lecture seule. Attendu : **0** (la production n'a qu'un espace, et le plafond par espace tenait) ; un compte au-delà de zéro rend toute écriture de ces jours refusée jusqu'à correction : à signaler au responsable avant la fenêtre |
| 2 | Appliquer la 203 | session de livraison, dans la fenêtre du lot | `runProd.sh --migrate` (§3), après la 202 |
| 3 | Relire | session de livraison | `app.saisies_temps_plafond()` sans filtre d'espace dans sa somme ; le message de refus `plafond journalier` |

**Retour arrière** : rejouer la définition de la `0197` (`create or replace function app.saisies_temps_plafond()`).
**La webapp et le manuel de T3.d** (`docs/SPEC-espace-courant.md` §16.9.1 et §16.9.2 ; `docs/DESIGN_SYSTEM.md` §5.115) : le Pilotage
de tous les espaces — le bouton « Espace » en tête, la tête (prévisionnel, taux, mentions) sur tous les espaces affichés, une
section par espace avec son catalogue, la portée offerte quand le filtre en isole un et gardant le filtre — ; Temps ▸ Saisie —
la grille de tous les espaces, groupée par espace, chaque cellule écrite dans l'espace de sa ligne, les totaux tous espaces, « Saisir
pour » groupé par espace administré — ; le choix de la personne du rapport de temps sur les membres de tous les espaces administrés.
Le manuel construit (chapitres 28 et 30) part avec elle. **La webapp exige la 203** pour que le plafond de la grille tienne en
base ; elle part avec elle ou après, jamais avant. Aucune autre migration, variable ni secret. *Complète en développement le
2026-11-25 (7a).*

| # | Geste | Qui | Comment |
|---|---|---|---|
| 4 | Livrer la webapp et le manuel construit | session de livraison, après les gestes 1 à 3 | comme toute livraison de la webapp (§4) |
| 5 | Constater | le responsable | une personne d'un seul espace voit le Pilotage et la saisie du temps inchangés ; une personne de deux espaces voit, au Pilotage, le bouton « Espace », une section par espace et la portée quand un seul est gardé ; à la saisie, les lignes groupées par espace, la note sous la grille, et « Saisir pour » groupé par espace administré |

### 2.82 `INC-314` et `INC-334`, lot A du tri des incohérences — trois classes d'interface retrouvées (LIVRÉE le 2026-11-26, révision `66a7bb3a`, décision 1003 ; constat du responsable à faire)

`docs/DESIGN_SYSTEM.md` §3, §11. La webapp seule : `PlateformeTracks` (retrait et alignement des listes de refus), `ReglagesSequencesRelance`
(largeur du champ de délai). Le contrôle des classes (`scripts/lib/classes-css.mjs`) est un outil de développement. **Aucune migration, aucune variable,
aucun secret.**

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la webapp | session de livraison, dans la fenêtre du lot | comme toute livraison de la webapp (§4) |
| 2 | Constater | le responsable | dans « Plateforme ▸ Tracks », le refus d'un déplacement liste ses personnes en puces retirées du bord, et l'icône est alignée sur la première ligne ; le champ « Délai (jours) » d'un palier de séquence est large d'une quinzaine de caractères |

**Ce qui devient visible** : un retrait et une largeur qui manquaient. **Retour arrière** : la webapp de la révision d'avant.

### 2.83 `INC-216` T1 — le fuseau de l'espace : les horodatages d'un e-mail se rendent à l'heure de l'espace (la migration 204) (LIVRÉE le 2026-11-26, révision `66a7bb3a`, décision 1003 ; constat du responsable à faire)

`docs/SPEC-modeles-emails.md` §8.6 bis ; `docs/SCHEMA.md` « Migration `0204` » ; décisions 992 et 996. **Une colonne ajoutée**
(`workspaces.timezone`, non nulle, défaut `Europe/Paris`, contrainte `workspaces_timezone_valide` sur `pg_timezone_names`), **une fonction
de validation** (`app.is_valid_timezone`), **une fonction de réglage** (`public.workspace_set_timezone`, l'administrateur de l'espace ou un
superadministrateur, refus en base), **deux fonctions redéfinies** (`public.rendre_modele_email`, `app.card_common_field_texte` — une version à
quatre paramètres, celle à trois restant en UTC pour l'index de recherche), **un déclencheur recréé** (`workspaces_audit`, qui nomme aussi la
colonne `timezone`). Aucune variable, aucun secret. **Compatible avec la webapp et le connecteur livrés** : une colonne avec défaut et une
fonction neuve. **Après la 203** (l'ordre numérique ; les deux sont indépendantes).
**Changement de comportement VOULU, à annoncer** : dès la 204, tout espace existant prend `Europe/Paris`, et les e-mails rendus à partir
d'un modèle (relances, séquences, envois) écrivent leurs heures à Paris et non plus en UTC. Un e-mail déjà rendu garde son texte.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Lire la production avant** | session de livraison | que le fuseau existe côté base : `select count(*) from pg_timezone_names where name = 'Europe/Paris'` doit rendre `1` ; et les espaces : `select slug from public.workspaces` |
| 2 | Appliquer la 204 | session de livraison, dans la fenêtre du lot | `runProd.sh --migrate` (§3), après la 203 |
| 3 | Relire | session de livraison | `select slug, timezone from public.workspaces` : tous à `Europe/Paris` ; `select to_char('2026-07-15 09:00+00'::timestamptz at time zone 'Europe/Paris', 'HH24:MI')` rend `11:00` |
| 4 | Régler un espace qui n'est pas à Paris | le responsable, s'il y en a | l'écran **Réglages ▸ Fuseau horaire** (`INC-216` T2, livré avec la webapp du lot, sans migration), ou `workspace_set_timezone(<espace>, '<fuseau IANA>')` sous le jeton de l'administrateur de l'espace |
| 5 | Constater l'écran | le responsable, après la livraison | ouvrir Réglages ▸ Fuseau horaire d'un espace : le champ porte le fuseau lu en base (`Europe/Paris` par défaut) et l'heure qu'il est dans ce fuseau |

**Retour arrière** : rejouer, dans cet ordre, les définitions de la `0167` (`create or replace function public.rendre_modele_email` et
`app.card_common_field_texte` à trois paramètres), puis `drop function app.card_common_field_texte(text, jsonb, jsonb, text)`,
`drop function public.workspace_set_timezone(uuid, text)`, `alter table public.workspaces drop constraint workspaces_timezone_valide`, rejouer le
déclencheur de la `0144` (`workspaces_audit` sans `timezone`), `drop function app.is_valid_timezone(text)`, puis
`alter table public.workspaces drop column timezone`. **Risque connu** : aucun sur les données ; un espace réglé entre-temps perd son réglage.

### 2.84 `CRM-161` T4 — le connecteur : le lien de relecture d'un mail préparé porte le slug de l'espace (l'image `mcp`) (LIVRÉE le 2026-11-26, révision `66a7bb3a`, décision 1003 ; constat du responsable à faire)

`docs/SPEC-espace-courant.md` §17 ; `docs/SPEC-mcp.md` §9.2 « L'espace courant » ; `docs/SPEC-mails-prepares.md` §6.1 ; décision 998.
**Une image `mcp` à reconstruire et redéployer** ; **aucune migration, aucune variable, aucun secret** (`SITE_URL` existe). `crm_mail_prepare` et
`crm_mail_draft_list` rendent `{SITE_URL}/<slug>/inbox?brouillon=<id>` au lieu de `{SITE_URL}/inbox?brouillon=<id>` ; le slug est lu sous le jeton de
la personne, avant `prepare_email`. **Aucune famille, aucune case, aucun outil nouveau** : le catalogue est inchangé (135 outils, audités par
`mcp/tests/test_espace_courant.py`). **Compatible dans les deux sens** : l'ancienne adresse reste servie par la redirection de la webapp
(`CRM-161` T2.a), et l'ancienne image rend l'ancienne adresse, que la webapp redirige — l'ordre de livraison avec la webapp est indifférent.
*Écrit et prouvé en développement le 2026-11-25 (7a) : unitaires du connecteur, garde d'audit, intégration contre les deux espaces du seed.*

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer l'image `mcp` | session de livraison, dans la fenêtre du lot | comme toute livraison de l'image `mcp` (§4) |
| 2 | Constater | le responsable | demander à l'assistant de préparer un mail depuis une affaire de chaque espace : le lien rendu commence par `<site>/<slug de l'espace>/inbox?brouillon=` et ouvre la relecture dans l'espace de l'affaire |

**Retour arrière** : l'image `mcp` précédente (le lien redevient `/inbox?brouillon=…`, redirigé par la webapp).

### 2.85 `INC-361` — le résumé quotidien cite les mentions non lues du fil d'une organisation (la migration 206) (LIVRÉE le 2026-11-26, révision `66a7bb3a`, décision 1003 ; constat du responsable à faire)

`docs/SPEC-etiquettes-digest.md` §5.2 bis ; `docs/SCHEMA.md` « Migration `0206` » ; décisions 992 et 1000. **Une fonction redéfinie** (`app.digest_corps`), aucune
table, aucune colonne, aucune variable, aucun secret ; signature et droits inchangés. **Compatible avec la webapp, le connecteur et `mail-sync` livrés** (le corps
du résumé reste du texte brut, ses liens au jeton `{site}`). **Après la 205** (l'ordre numérique) ; elle peut partir seule. **Changement de comportement
VOULU, à annoncer** : dès la 206, le résumé du matin cite aussi les mentions non lues du fil d'une organisation, et une personne dont c'est la seule nouveauté
reçoit son résumé. *Écrite et prouvée en développement le 2026-11-25 (7a) : pgTAP `0191`, E2E `digest` jusqu'à la boîte de développement.*

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la 206 | session de livraison, dans la fenêtre du lot | `runProd.sh --migrate` (§3), après la 205 |
| 2 | Relire | session de livraison | `select position('(organisation)' in pg_get_functiondef('app.digest_corps(uuid,uuid,timestamptz)'::regprocedure))` rend un nombre positif |
| 3 | Constater | le responsable | le lendemain matin, une personne abonnée au résumé, mentionnée sur une organisation et non lue, voit « Nom (organisation) » et le lien de la fiche dans son email |

**Retour arrière** : rejouer la définition de la `0133` (`create or replace function app.digest_corps`). **Risque connu** : aucun sur les données.

### 2.86 `INC-318` — le runner refuse une migration qui porte sa propre transaction (le script du runner, sans migration) (LIVRÉE le 2026-11-26, révision `66a7bb3a`, décision 1003 ; constat du responsable à faire)

`docs/DAT.md` §3.2 bis « Une migration n'ouvre ni ne ferme de transaction » ; fiche INC-318. **Le script `supabase/docker/migrations-runner/apply-migrations.sh`** (monté dans le service `migrations-runner` de la cellule) **refuse**, avant d'appliquer quoi que ce soit, tout fichier dont une ligne est à elle seule
`begin;`, `begin transaction;`, `start transaction;`, `commit;` ou `rollback;`, **sauf** les onze fichiers déjà inscrits (`0034` à `0043`, `0116`) d'une liste fermée de noms. Aucune migration, aucune table, aucune variable, aucun secret. **Il part avec le script du runner, au prochain lot, SANS GESTE DU RESPONSABLE** : `livrer.sh` dépose le script comme le reste du dépôt ;
le garde ne s'exerce que sur un fichier à appliquer. **Effet en production : nul** — les onze fichiers sont inscrits, aucun fichier du dépôt (204) n'est refusé, et le garde ne change rien à un passage sans fichier nouveau. **Il refusera, à la fenêtre où il paraîtrait, une migration future qui porterait sa propre transaction** : le refus nomme le fichier, et la correction est de retirer l'instruction (le runner enveloppe déjà chaque fichier).
**Vérification** (`scripts/verify-migrations.sh --runner-seul`, 9 contrôles, sans base) : un nouveau fichier avec `begin;` / `commit;` est refusé et rien n'est appliqué ; chacune des formes (`rollback;`, `start transaction;`, majuscules, retraits) l'est ; un bloc PL/pgSQL n'est pas pris ; `0034` et `0116`, de la liste, passent ; le contenu de `0034` sous un autre nom est refusé ; les 204 migrations du dépôt passent. Rejoué aussi sous l'interpréteur réel du runner (`postgres:17-alpine`, busybox). **Retour arrière** : redéposer l'ancien script.

### 2.87 `CRM-166`, décisions 994 et 997 — l'assistant IA de l'inbox : la bulle, le plan et sa fonction (LIVRÉE le 2026-11-28, révision `a297907d`, décision 1015 ; constat du responsable à faire)

`docs/SPEC-ia.md` §17 ; `docs/SPEC-mail-subsystem.md` §36 ; `docs/DESIGN_SYSTEM.md` §5.116 ; `docs/SCHEMA.md` « Migration `0207` » ; manuel §12.2. Trois morceaux, **livrés ensemble** :
la migration `0207` (trois fonctions de **lecture**, aucune table), la fonction `ia` — la voie `supabase/functions/_ia-inbox/`, la route `POST /ia/inbox/plan`, le routage de `main` — et la webapp (la bulle « Assistant IA »
de la liste des messages). Le manuel (`docs/manual.md`, chapitre 12) et ses images sont livrés avec la webapp.

**Aucune variable, aucun secret, aucun geste du responsable avant la fenêtre.** Le plan appelle **le même serveur de modèle que l'assistant de conception et la passe des pastilles** (`OLLAMA_HOST`, `OLLAMA_MODEL`,
`OLLAMA_API_KEY`, `OLLAMA_CONTEXT_LENGTH`) : ils sont déjà posés en production (clé remplacée le 2026-11-20, passe des pastilles constatée sur le vrai modèle, §1). Sans eux, la bulle dit « indisponible » et
ne propose rien. **La seule chose qu'aucune preuve de développement ne couvre** : la qualité et la durée d'un plan sur le **vrai** modèle (le développement emploie le simulateur local, qui calcule le plan de la demande) —
d'où le constat du responsable ci-dessous.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Appliquer la migration `0207` | session de livraison, sur instruction du responsable | le runner, comme toute migration (§4) ; un `pg_dump` avant |
| 2 | Recréer la fonction `functions` | session de livraison | `compose_prod up -d --no-deps --force-recreate --wait functions` : `main` et le répertoire `_ia-inbox` sont lus au démarrage ; sans ce geste, la route n'existe pas et la bulle dit « n'a pas pu être lu » |
| 3 | Livrer la webapp | session de livraison, dans la fenêtre du lot | comme toute livraison de la webapp (§4) |
| 4 | Constater (technique) | la session de livraison | `GET /functions/v1/ia/etat` rend `200` ; `POST /functions/v1/ia/inbox/plan` avec un fil du responsable rend un flux NDJSON, 202 ; aucune ligne `plan_inbox_*` du journal ne porte de texte de mail |
| 5 | Constater (usage) | le responsable | dans l'inbox, cocher deux conversations, ouvrir la bulle, écrire « Marque lu » : un plan arrive en quelques dizaines de secondes, « Accepter le plan » applique, la conversation quitte ou change dans la liste ; une demande qui dépasse 90 s dit « l'assistant a mis trop de temps à répondre » et se réessaie |

**Ce qui devient visible** : la bulle ronde en bas à droite de la liste des messages, pour tout membre qui voit l'inbox ; elle n'ajoute **aucun droit** — chaque action passe par le geste de la page, que la base refuse à qui n'a pas le droit.
**Retour arrière** : la webapp et la fonction `functions` de la révision d'avant ; supprimer les trois fonctions de la migration (`docs/SCHEMA.md`) — aucune donnée n'est écrite par l'assistant.
**Risque connu** : un plan sur de gros fils peut approcher la borne de 90 s par lot de cinq conversations ; la demande se coupe alors proprement (message, « Réessayer »).

### 2.88 `INC-286` lot 1, décisions 992 et 1004 — le connecteur MCP en anglais : la migration 0208, le service `mcp` et la webapp (LIVRÉE le 2026-11-29, révision `ce1a65d6`, décision 1035 ; constat d'usage du responsable à faire)

`docs/SPEC-mcp.md` §19 ; `docs/SCHEMA.md` « Migration `0208` » ; `docs/DAT.md` §12 bis. Quatre morceaux, **livrés ensemble dans une même fenêtre** — base, service et webapp se parlent par des noms qui changent tous à la fois : la migration `0208`
(trois tables, leurs colonnes, huit fonctions, les valeurs des familles, des actions et des issues ; les droits accordés et les lignes du journal sont **convertis**, jamais révoqués), l'image `mcp`, la webapp et le seed.
**Aucune variable, aucun secret.** Aucun objet nouveau pour l'utilisateur : l'onglet « Plateforme ▸ Connecteur MCP » est identique à l'œil, les outils gardent leurs noms.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Sauvegarde** | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) |
| 2 | **Lecture de la production avant** (lecture seule) | session de livraison | `select family || '|' || action, count(*) from mcp_droits group by 1` et `select issue, count(*) from mcp_journal group by 1`, plus les comptes de `mcp_comptes` : à conserver pour le geste 6 |
| 3 | Appliquer la migration `0208` | session de livraison, sur instruction du responsable | le runner (§4) ; **une transaction** ; elle refuse une valeur inconnue et lève si les comptes avant et après diffèrent ; elle dit `INC-286 lot 1 : n compte(s), n droit(s), n appel(s) convertis ou renommés, aucun perdu` |
| 4 | Redéployer l'image `mcp` | session de livraison | **dans la même fenêtre** : entre le 3 et le 4, le connecteur est indisponible (le registre répond « indisponible », jamais « accordé ») ; les assistants relisent la liste des outils à leur prochaine connexion |
| 5 | Livrer la webapp | session de livraison | comme toute livraison de la webapp (§4) |
| 6 | Constater (technique) | session de livraison | les comptes par (famille, action) et par issue **égalent** ceux du geste 2 par la table de correspondance (`docs/SPEC-mcp.md` §19.2) ; `select count(*) from pg_proc where prosrc ~ '\mmcp_(droits|journal|comptes)\M'` rend 0 ; `GET /sante` du connecteur rend 200 |
| 7 | Constater (usage) | le responsable | depuis son assistant (Claude ou ChatGPT) : se reconnecter au connecteur, constater que les outils d'avant sont là (ses droits n'ont pas bougé) et qu'un outil répond ; dans « Plateforme ▸ Connecteur MCP », la matrice d'un compte, le journal et son filtre par issue se lisent comme avant |

**Ce que la migration ne touche pas** : le journal de la plateforme (`plateforme_journal`, son geste `mcp_droits_poses` et son détail), les codes d'erreur — lots 2 et 7 d'`INC-286`.
**Retour arrière** : `supabase/rollback/0208_connecteur_mcp_anglais.inverse.sql` (hors du runner, mêmes gestes renversés, conversion inverse, anciennes définitions des fonctions), **avec** l'image `mcp` et la webapp de la révision d'avant redéployées ; sauvegarde du geste 1 en dernier recours.
**Risques connus** : une session d'assistant ouverte pendant la fenêtre reçoit « registre indisponible » puis se reconnecte ; les valeurs que lisent les assistants changent (`cards:read` au lieu de `affaires:consulter`, dans `crm_workspace_list` et les messages de refus).

### 2.89 `CRM-130` T1, décisions 860 à 864, 1007, 1009 et 1028 — les couloirs du board : la migration 0209 (LIVRÉE le 2026-11-29, révision `ce1a65d6`, décision 1035 ; l'écran est la tranche T2)

`docs/SPEC-couloirs.md` ; `docs/SCHEMA.md` « Migration `0209` ». **Une migration, aucun service, aucune variable, aucun secret.** Elle ne montre rien à personne : le board se rend comme avant tant que la webapp de `CRM-130` T2 n'est pas livrée. Elle peut donc partir **seule**, ou avec la webapp de T2, jamais après.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Sauvegarde | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) |
| 2 | Appliquer la migration `0209` | session de livraison, sur instruction du responsable | le runner (§4) ; **après la 208** ; elle redéfinit `move_track` (`CRM-162`) |
| 3 | Constater (technique) | session de livraison | `select to_regclass('public.lanes'), to_regprocedure('public.lane_create(text, uuid, text, text, jsonb, uuid[])')` rend les deux objets ; `public.board_lanes` d'un channel rend zéro ligne |

**Retour arrière** : `supabase/rollback/0209_couloirs.inverse.sql` (hors du runner), avec la webapp de la révision d'avant. **Risque connu** : aucun couloir n'existe à la livraison ; le déplacement d'un track garde son comportement tant qu'il n'en porte pas.

### 2.90 `CRM-130` T2, T3, T4 et T5, décisions 861, 1031, 1032, 1045, 1046, 1047 et 1054 — le board à couloirs et ses gestes (la webapp), les six outils `crm_lane_*` (l'image `mcp`) et la migration `0210` (la lecture par ensemble), ENSEMBLE, avec le manuel de T4 (À LIVRER ; UNE migration, la `0210`, AVANT la webapp) (LIVRÉE le 2026-11-29, révision `a052796a`, décision 1068 ; constat du responsable à faire)

`docs/SPEC-couloirs.md` §6 et §6.4 (le board), §9 (le connecteur) ; `docs/SPEC-mcp.md` §9.2 « Les couloirs du board » ; `docs/DESIGN_SYSTEM.md` §5.118. **Une migration, la `0210`** (`INC-381`, décision 1054, `docs/SCHEMA.md` « Migration `0210` »), **aucune variable, aucun secret** : la `0210` ne change **aucune signature, aucune table, aucun droit** — elle ajoute `app.lane_rule_set` et réécrit `app.lane_assignment`, `public.board_lanes` et `public.lane_rule_preview`, pour que la lecture des couloirs s'évalue **par ensemble** (mesuré sur la base de développement : cent affaires et cinq règles, **31,6 s → 152 ms** ; le channel de démonstration « Couloirs », 880 → 88 ms ; mêmes appartenances avant et après, `supabase/tests/0196_couloirs_lecture_par_ensemble.test.sql`). **Elle part AVANT la webapp** : sans elle le board s'ouvrirait en plusieurs secondes dès la première règle créée (la production n'a aucun couloir aujourd'hui : la `0210` y est invisible, et sans risque). Le board et les outils s'appuient sur les treize fonctions de la `0209` (§2.89), déjà en production, et sur la famille `structure`, déjà dans la liste fermée. Deux choses partent, **dans la même fenêtre** (décision de la session de livraison, 2026-11-29 : des outils qui créent des couloirs que le board ne montre pas encore seraient déroutants) : **la webapp** (T2) et **l'image `mcp`** (T5). **Après la `0209`** (§2.89) — sans elle, le board lirait des fonctions absentes et les outils répondraient « fonction introuvable ».

| # | Geste | Qui | Comment |
|---|---|---|---|
| 0 | Appliquer la migration `0210` | session de livraison, sur instruction du responsable | fenêtre de migration (§3), **avant** les lignes suivantes ; instantané de VM pris ; vérifier ensuite que `app.lane_rule_set` existe (`select to_regprocedure('app.lane_rule_set(uuid,jsonb)')`) et que le registre porte **207** lignes |
| 1 | Redéployer l'image `mcp` | session de livraison | comme toute livraison du connecteur (§4) ; les assistants relisent la liste des outils à leur prochaine connexion (six outils de plus pour qui a des cases de la famille `structure`) |
| 2 | Livrer la webapp | session de livraison | comme toute livraison de la webapp (§4) ; un channel **sans couloir** se rend exactement comme avant |
| 3 | Constater (technique) | session de livraison | `GET /sante` du connecteur rend 200 ; `tools/list` d'un compte dont la matrice ouvre `structure` montre `crm_lane_list`, `crm_lane_rule_preview`, `crm_lane_create`, `crm_lane_import`, `crm_lane_update`, `crm_lane_delete` ; avec la case fermée, aucun des six ; le board d'un channel de production s'ouvre comme avant (aucun couloir n'existe) |
| 4 | Constater (usage) | le responsable | depuis son assistant, avec « Structure » ouverte (ajouter, modifier, supprimer) : demander « les affaires froides depuis plus de six mois dans <un channel> » — l'assistant chiffre la règle (`crm_lane_rule_preview`), crée le couloir, que **le board montre aussitôt comme une bande** ; replier la bande à l'écran ; puis supprimer le couloir de test |

**Retour arrière** : redéployer la webapp et l'image `mcp` de la révision d'avant ; les couloirs créés restent en base, rien à défaire, et le board d'avant les ignore. La `0210` se défait par `supabase/rollback/0210_couloirs_lecture_par_ensemble.inverse.sql` (hors du runner, sur instruction du responsable, après l'instantané de VM) : elle rend leur définition d'avant à trois fonctions et retire `app.lane_rule_set` ; aucune donnée n'est touchée, les lectures redeviennent correctes mais lentes dès qu'un couloir de règle existe.
**Risques connus** : `crm_lane_delete` **détruit** un couloir (aucune corbeille) : un couloir manuel perd sa sélection, les affaires ne bougent pas ; l'outil porte `destructiveHint`, son texte le dit, et l'assistant demande confirmation. Les gestes de l'écran (T3) créent, modifient, rangent, importent et suppriment un couloir sous les droits de la base : un business developer crée un couloir de channel, **seul l'administrateur de l'espace** crée, modifie ou supprime un couloir de track ou d'espace ; l'écran éteint ce que la base refuserait, et la base refuse aussi les requêtes directes.

### 2.91 `INC-374` et `INC-339` (4), décisions 1050 (1), 1056 et 1066 — la réinscription au registre de PRODUCTION des empreintes de seize migrations réécrites (JOUÉ le 2026-11-30, décision 1079 : seize empreintes réinscrites au registre de production, relues égales aux fichiers)

`docs/SPEC-test-harness.md` §3.24 ; fiche `INC-374`. **Aucune migration nouvelle, aucune variable, aucun secret, aucun service à redéployer** : seul le TEXTE de seize fichiers du dépôt change, pour qu'ils se rejouent sans erreur sur l'état qu'ils produisent (le harnais `verify-migrations.sh` section 2.1) ; ce qu'ils posent au premier passage ne change pas. Le runner compare l'empreinte (SHA-256) de chaque fichier inscrit à celle de son registre et **refuse tout passage** — code non nul, rien d'appliqué — si un fichier inscrit a été modifié (§3.1) : les seize empreintes du registre de production doivent donc être mises à jour, **dans la même fenêtre que la livraison des fichiers et avant tout `--migrate`**. Les seize fichiers sont déjà inscrits en production : le runner ne les y rejoue jamais, leur nouveau texte ne s'y exécute pas. **Le responsable a autorisé ce geste** (décisions 1056 et 1059), pour ces seize lignes et aucune autre.

| Fichier | Empreinte actuelle (à LIRE avant) | Empreinte nouvelle |
|---|---|---|
| `0106_envoi_cci_pieces_jointes.sql` | `b9782ea5eaa7e4abfca0fd0b2207490e0692582e9efb0a253bac272ad3f3699b` | `26ba7862de3c434f1251ed445101dc417d47607510f6c445425f97bae125a211` |
| `0125_checklists.sql` | `5fb11784064ecd52b7b3c4f78497210d22a9bf7d4bbd4230f5f97d31b418a3b2` | `a911ba8bf2ea83f0053fbb1c3fdbf39fec028c6d9cb1feaf2c447d68a4dbc364` |
| `0132_etiquettes.sql` | `925cb80daafc066165c4a658ba612fdc6c02cd0bacf79e0a61c6d2f9bdd45618` | `463ef79ff8c324d97bab1c9c68d9f34d1c1025f8f40d68f96e6578824fb3e9bc` |
| `0134_retrait_colonnes_rattachement_cards.sql` | `83852c2b230d5af414fe5b877b3221f299270900c2175ab25fad947407b516f2` | `d75d250132dc69bdd38fa735f75033886056d9c62e204a92546bf805ae7c0c80` |
| `0148_rattacher_retirer.sql` | `b560d9626bc7c448fb5cc5d56cda733a66b6a50388ad68943fc308596a2ad380` | `f7aece844e40855ab0c877415dd7fbc5616c9d956318050e043855c7f5f9d8a4` |
| `0152_champs_communs.sql` | `3da58fefd232548411f735e15acee0f049af411d941fcf79e516992162129a7a` | `75bbdf1bb585ac387ada46b1845671938dbc63104206aa5d94a8e8c8b38cb3e0` |
| `0174_description_noeuds_etapes.sql` | `7157d02044b55f6d91d462a67ff7677b500beac3b86f130df95b89df925b6507` | `763d13a3ffe57373e202b636d5f10bb8ed23f2f9b51775ae877601c0dad787eb` |
| `0176_outbox_annuler_reessayer.sql` | `e8e6f6b6f5a82e033cd5bfd153c3151809ad723d3115e3c358a2272a03789c2b` | `20194e7381b4461bb5b94fe9544180af70073876e60ba6a0b07f08dd8b42626d` |
| `0178_quota_identite_effacable.sql` | `13df22854d91d4288245cc94798a2638f71ec1ca949aae462b9b475346073c00` | `f683378808fa38447c1d5c9043265e0bf1bdeac604b38b42904495c885b9776e` |
| `0179_mail_attachments_content_id.sql` | `6ff6aa1cf16fb47c202d8aac1dd449f329668159d57d3ac02b7cbca015441f75` | `80ceebcbf770a8eacf07acc11b51fd2896c726dc7853740911a8a0c3773c6099` |
| `0180_effacer_message.sql` | `e3edf38c1ad62e8a4e55b07659cc3abf92caa3f6fc7c116d5e9341dba7c541f3` | `bb2e99b8e3b057e323a83b2c2352e498404d87d02cb9c5cd3522678c5494967d` |
| `0183_pastilles_mail.sql` | `da74fc6931ab2db9779554b2e50c04ad0de018f221ae502dc0c168229959e8cb` | `7b3b3f5982340a8af91076a32e4eb2596cb2209ada734afdfd5dd35186deb812` |
| `0185_prompts_connecteur.sql` | `92ec328848bd6b75d482b090bcb6458c9e8277d2f6a2fa8281698c31191a0203` | `ad6840ca53e8a6aecdd625b6b937018550cd956b78d9fa1a6fd497c4c64033f5` |
| `0197_deplacement_track.sql` | `a8b300dc95a97f47c2e13b2a681d5c7fe872954be98574f12e2f2417a9359053` | `e4de8bf987b2d974c1914c39e59d4fbd7e80f2ab4edba17c3794ccddf26b5379` |
| `0201_organisations_plusieurs_espaces.sql` | `d366a676078154b00726f66d5b94bbb3ab29c3324f8d63b13a1650be8e4e226a` | `e46afd4875351074b12c106b8e5f6654afb35738c742f8fdd295354cf03ee3ad` |
| `0208_connecteur_mcp_anglais.sql` | `3cd2edef4fb735fa5c9daa401ce309f2f393a10313ec022da949ecb57c08a08d` | `af1056b5d9ae01ac98453915dc5105b5c637c951f1e86c50c5de5578b7e5b433` |

*Les empreintes « nouvelles » sont celles de la réécriture préparée le 2026-11-29 ; le commit qui livre les fichiers confirme cette table ou la remplace, et le contrat est alors mis à jour dans le même changement. **Mise à jour du 2026-11-29 (décision 1066)** : la décision d'`INC-374` a été renumérotée de 1059 à 1066 ; les trois fichiers structurels (`0134`, `0152`, `0208`) la citent dans leur en-tête, leur texte et donc leur empreinte « nouvelle » ont changé — les neuf occurrences (tableau, geste, inverse) sont recalculées ; les treize autres lignes, et les seize empreintes « actuelles », sont inchangées. **Confirmé le 2026-11-29 (décision 1070)** : les seize fichiers sont livrés par le commit de cette décision ; **ils portent en dernière ligne le marqueur « sans effet de types »** que le crochet `pre-push` d'`INC-165` exige d'une migration poussée sans le contrat de types — leur texte, donc leurs seize empreintes « nouvelles », a changé une seconde fois : le tableau, le geste et l'inverse sont recalculés (48 occurrences), les seize « actuelles » sont inchangées ; régénérés depuis les sources, les fichiers égalent le tableau (16 sur 16) ; le geste ci-dessous — le même `UPDATE`, mot pour mot — a été joué sur le registre de **développement** (16 lignes ; le runner passe de refusé à vert ; l'inverse, puis le geste, rejoués ; le geste refusé, sans rien changer, sur un registre déjà à jour). **Aucune écriture en production.***

| # | Geste | Qui | Comment |
|---|---|---|---|
| 0 | Instantané et sauvegarde du registre | session de livraison, sur instruction du responsable | instantané de VM ; puis `pg_dump --data-only --table=app.migrations_appliquees` vers un fichier **hors de la base**, et noter `select count(*) from app.migrations_appliquees` |
| 1 | LIRE avant | session de livraison | `select fichier, empreinte from app.migrations_appliquees where fichier in ('0106_envoi_cci_pieces_jointes.sql', '0125_checklists.sql', '0132_etiquettes.sql', '0134_retrait_colonnes_rattachement_cards.sql', '0148_rattacher_retirer.sql', '0152_champs_communs.sql', '0174_description_noeuds_etapes.sql', '0176_outbox_annuler_reessayer.sql', '0178_quota_identite_effacable.sql', '0179_mail_attachments_content_id.sql', '0180_effacer_message.sql', '0183_pastilles_mail.sql', '0185_prompts_connecteur.sql', '0197_deplacement_track.sql', '0201_organisations_plusieurs_espaces.sql', '0208_connecteur_mcp_anglais.sql') order by fichier;` — **seize lignes**, chacune égale à la colonne « actuelle » du tableau. **Une seule différence arrête le geste** : le fichier appliqué n'est pas celui du dépôt, rien n'est écrit, on le signale |
| 2 | Mettre à jour, en UNE transaction | session de livraison | le script ci-dessous, joué par `psql --set ON_ERROR_STOP=1 --single-transaction --file` avec le rôle d'administration ; il **annule tout** s'il ne met pas à jour exactement seize lignes |
| 3 | LIRE après | session de livraison | la même requête : seize lignes, chacune égale à la colonne « nouvelle » ; `count(*)` du registre inchangé ; `mode` et `inscrite_le` inchangés |
| 4 | Livrer les fichiers et lancer le runner | session de livraison | comme toute livraison du runner (§3.1) : le passage n'applique que les fichiers ABSENTS du registre (la `0210`, et ceux qui la suivent) et ne refuse aucun fichier inscrit ; sa sortie dit « N à appliquer » avec N le nombre des migrations en attente, jamais seize |

**Le script du geste 2** (le même sera joué mot pour mot sur le registre de développement avant la livraison, preuve d'`INC-374` ; il est ici sous sa forme finale) :

```sql
do $$
declare
	n integer;
begin
	update app.migrations_appliquees m
	   set empreinte = v.nouvelle
	  from (values
		('0106_envoi_cci_pieces_jointes.sql', 'b9782ea5eaa7e4abfca0fd0b2207490e0692582e9efb0a253bac272ad3f3699b', '26ba7862de3c434f1251ed445101dc417d47607510f6c445425f97bae125a211'),
		('0125_checklists.sql', '5fb11784064ecd52b7b3c4f78497210d22a9bf7d4bbd4230f5f97d31b418a3b2', 'a911ba8bf2ea83f0053fbb1c3fdbf39fec028c6d9cb1feaf2c447d68a4dbc364'),
		('0132_etiquettes.sql', '925cb80daafc066165c4a658ba612fdc6c02cd0bacf79e0a61c6d2f9bdd45618', '463ef79ff8c324d97bab1c9c68d9f34d1c1025f8f40d68f96e6578824fb3e9bc'),
		('0134_retrait_colonnes_rattachement_cards.sql', '83852c2b230d5af414fe5b877b3221f299270900c2175ab25fad947407b516f2', 'd75d250132dc69bdd38fa735f75033886056d9c62e204a92546bf805ae7c0c80'),
		('0148_rattacher_retirer.sql', 'b560d9626bc7c448fb5cc5d56cda733a66b6a50388ad68943fc308596a2ad380', 'f7aece844e40855ab0c877415dd7fbc5616c9d956318050e043855c7f5f9d8a4'),
		('0152_champs_communs.sql', '3da58fefd232548411f735e15acee0f049af411d941fcf79e516992162129a7a', '75bbdf1bb585ac387ada46b1845671938dbc63104206aa5d94a8e8c8b38cb3e0'),
		('0174_description_noeuds_etapes.sql', '7157d02044b55f6d91d462a67ff7677b500beac3b86f130df95b89df925b6507', '763d13a3ffe57373e202b636d5f10bb8ed23f2f9b51775ae877601c0dad787eb'),
		('0176_outbox_annuler_reessayer.sql', 'e8e6f6b6f5a82e033cd5bfd153c3151809ad723d3115e3c358a2272a03789c2b', '20194e7381b4461bb5b94fe9544180af70073876e60ba6a0b07f08dd8b42626d'),
		('0178_quota_identite_effacable.sql', '13df22854d91d4288245cc94798a2638f71ec1ca949aae462b9b475346073c00', 'f683378808fa38447c1d5c9043265e0bf1bdeac604b38b42904495c885b9776e'),
		('0179_mail_attachments_content_id.sql', '6ff6aa1cf16fb47c202d8aac1dd449f329668159d57d3ac02b7cbca015441f75', '80ceebcbf770a8eacf07acc11b51fd2896c726dc7853740911a8a0c3773c6099'),
		('0180_effacer_message.sql', 'e3edf38c1ad62e8a4e55b07659cc3abf92caa3f6fc7c116d5e9341dba7c541f3', 'bb2e99b8e3b057e323a83b2c2352e498404d87d02cb9c5cd3522678c5494967d'),
		('0183_pastilles_mail.sql', 'da74fc6931ab2db9779554b2e50c04ad0de018f221ae502dc0c168229959e8cb', '7b3b3f5982340a8af91076a32e4eb2596cb2209ada734afdfd5dd35186deb812'),
		('0185_prompts_connecteur.sql', '92ec328848bd6b75d482b090bcb6458c9e8277d2f6a2fa8281698c31191a0203', 'ad6840ca53e8a6aecdd625b6b937018550cd956b78d9fa1a6fd497c4c64033f5'),
		('0197_deplacement_track.sql', 'a8b300dc95a97f47c2e13b2a681d5c7fe872954be98574f12e2f2417a9359053', 'e4de8bf987b2d974c1914c39e59d4fbd7e80f2ab4edba17c3794ccddf26b5379'),
		('0201_organisations_plusieurs_espaces.sql', 'd366a676078154b00726f66d5b94bbb3ab29c3324f8d63b13a1650be8e4e226a', 'e46afd4875351074b12c106b8e5f6654afb35738c742f8fdd295354cf03ee3ad'),
		('0208_connecteur_mcp_anglais.sql', '3cd2edef4fb735fa5c9daa401ce309f2f393a10313ec022da949ecb57c08a08d', 'af1056b5d9ae01ac98453915dc5105b5c637c951f1e86c50c5de5578b7e5b433')
	  ) as v(fichier, ancienne, nouvelle)
	 where m.fichier = v.fichier and m.empreinte = v.ancienne;
	get diagnostics n = row_count;
	if n <> 16 then
		raise exception 'INC-374 : % ligne(s) mise(s) à jour au lieu de 16 — rien n''est changé', n;
	end if;
end;
$$;
```

**Retour arrière** : redéployer la révision d'avant (les seize fichiers d'avant) et jouer le script inverse — le même, ancienne et nouvelle échangées —, ou restaurer les lignes depuis le `pg_dump` du geste 0 :

```sql
do $$
declare
	n integer;
begin
	update app.migrations_appliquees m
	   set empreinte = v.ancienne
	  from (values
		('0106_envoi_cci_pieces_jointes.sql', 'b9782ea5eaa7e4abfca0fd0b2207490e0692582e9efb0a253bac272ad3f3699b', '26ba7862de3c434f1251ed445101dc417d47607510f6c445425f97bae125a211'),
		('0125_checklists.sql', '5fb11784064ecd52b7b3c4f78497210d22a9bf7d4bbd4230f5f97d31b418a3b2', 'a911ba8bf2ea83f0053fbb1c3fdbf39fec028c6d9cb1feaf2c447d68a4dbc364'),
		('0132_etiquettes.sql', '925cb80daafc066165c4a658ba612fdc6c02cd0bacf79e0a61c6d2f9bdd45618', '463ef79ff8c324d97bab1c9c68d9f34d1c1025f8f40d68f96e6578824fb3e9bc'),
		('0134_retrait_colonnes_rattachement_cards.sql', '83852c2b230d5af414fe5b877b3221f299270900c2175ab25fad947407b516f2', 'd75d250132dc69bdd38fa735f75033886056d9c62e204a92546bf805ae7c0c80'),
		('0148_rattacher_retirer.sql', 'b560d9626bc7c448fb5cc5d56cda733a66b6a50388ad68943fc308596a2ad380', 'f7aece844e40855ab0c877415dd7fbc5616c9d956318050e043855c7f5f9d8a4'),
		('0152_champs_communs.sql', '3da58fefd232548411f735e15acee0f049af411d941fcf79e516992162129a7a', '75bbdf1bb585ac387ada46b1845671938dbc63104206aa5d94a8e8c8b38cb3e0'),
		('0174_description_noeuds_etapes.sql', '7157d02044b55f6d91d462a67ff7677b500beac3b86f130df95b89df925b6507', '763d13a3ffe57373e202b636d5f10bb8ed23f2f9b51775ae877601c0dad787eb'),
		('0176_outbox_annuler_reessayer.sql', 'e8e6f6b6f5a82e033cd5bfd153c3151809ad723d3115e3c358a2272a03789c2b', '20194e7381b4461bb5b94fe9544180af70073876e60ba6a0b07f08dd8b42626d'),
		('0178_quota_identite_effacable.sql', '13df22854d91d4288245cc94798a2638f71ec1ca949aae462b9b475346073c00', 'f683378808fa38447c1d5c9043265e0bf1bdeac604b38b42904495c885b9776e'),
		('0179_mail_attachments_content_id.sql', '6ff6aa1cf16fb47c202d8aac1dd449f329668159d57d3ac02b7cbca015441f75', '80ceebcbf770a8eacf07acc11b51fd2896c726dc7853740911a8a0c3773c6099'),
		('0180_effacer_message.sql', 'e3edf38c1ad62e8a4e55b07659cc3abf92caa3f6fc7c116d5e9341dba7c541f3', 'bb2e99b8e3b057e323a83b2c2352e498404d87d02cb9c5cd3522678c5494967d'),
		('0183_pastilles_mail.sql', 'da74fc6931ab2db9779554b2e50c04ad0de018f221ae502dc0c168229959e8cb', '7b3b3f5982340a8af91076a32e4eb2596cb2209ada734afdfd5dd35186deb812'),
		('0185_prompts_connecteur.sql', '92ec328848bd6b75d482b090bcb6458c9e8277d2f6a2fa8281698c31191a0203', 'ad6840ca53e8a6aecdd625b6b937018550cd956b78d9fa1a6fd497c4c64033f5'),
		('0197_deplacement_track.sql', 'a8b300dc95a97f47c2e13b2a681d5c7fe872954be98574f12e2f2417a9359053', 'e4de8bf987b2d974c1914c39e59d4fbd7e80f2ab4edba17c3794ccddf26b5379'),
		('0201_organisations_plusieurs_espaces.sql', 'd366a676078154b00726f66d5b94bbb3ab29c3324f8d63b13a1650be8e4e226a', 'e46afd4875351074b12c106b8e5f6654afb35738c742f8fdd295354cf03ee3ad'),
		('0208_connecteur_mcp_anglais.sql', '3cd2edef4fb735fa5c9daa401ce309f2f393a10313ec022da949ecb57c08a08d', 'af1056b5d9ae01ac98453915dc5105b5c637c951f1e86c50c5de5578b7e5b433')
	  ) as v(fichier, ancienne, nouvelle)
	 where m.fichier = v.fichier and m.empreinte = v.nouvelle;
	get diagnostics n = row_count;
	if n <> 16 then
		raise exception 'INC-374 : % ligne(s) mise(s) à jour au lieu de 16 — rien n''est changé', n;
	end if;
end;
$$;
```

**Risques connus** : (1) *le geste est oublié ou joué à moitié* : le runner **refuse** le passage (« le fichier inscrit … a été modifié depuis son application »), sans rien appliquer — la fenêtre s'arrête là, on joue le geste puis on relance ; (2) *un fichier de production n'est pas celui du dépôt* : le geste 1 le révèle avant toute écriture ; (3) *les fichiers sont livrés sans le geste, ou le geste sans les fichiers* : même refus, même issue ; entre le geste 2 et la livraison des fichiers, **aucun `--migrate` ne doit être lancé**. Le geste ne touche que la colonne `empreinte` de seize lignes.

### 2.92 `INC-286` lot 2, décisions 1050 et 1053 — la plateforme en anglais : la migration 0211, la webapp et le seed (LIVRÉE le 2026-11-30, révision `7cc4d8ea`, décision 1079 ; constat du responsable à faire)

`docs/SPEC-plateforme.md` §13 ; `docs/SCHEMA.md` « Migration `0211` » ; `docs/DAT.md` §12 bis. Trois morceaux, **livrés ensemble dans une même fenêtre** — base et webapp se parlent par des noms qui changent tous à la fois : la migration `0211` (la table du journal
`plateforme_journal` devient `platform_events` et ses colonnes, les deux colonnes de `superadmins`, vingt-huit fonctions renommées, seize reprises ; **les lignes du journal sont converties** — actions et clés du détail —, le drapeau est conservé), la webapp et le seed.
**Aucune variable, aucun secret, aucune image** : le service `mcp` n'appelle aucune fonction renommée (ses fonctions `mcp_*` sont reprises par la migration, leurs noms inchangés), la fonction edge `session` non plus. **Ordre : le geste du §2.91 d'abord** (la réinscription des seize empreintes au registre : sans elle, le runner refuse le premier fichier réécrit), **puis la `0211`** ; la `0210` est déjà appliquée (§2.90). La `0211` est **rejouable** (garde d'ensemble R3 de `docs/SPEC-test-harness.md` §3.24, comme la `0208`) : son rejeu sur une base qui l'a déjà ne change rien, et `verify-migrations.sh` la rejoue sans exemption.
Aucun objet nouveau pour l'utilisateur : l'écran « Plateforme » (réservé aux superadministrateurs) est identique à l'œil.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Sauvegarde** | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) |
| 2 | **Lecture de la production avant** (lecture seule) | session de livraison | `select geste, count(*) from plateforme_journal group by 1`, **et les clés de détail par action** (`select geste, array_agg(distinct k) from plateforme_journal, jsonb_object_keys(cible) k group by 1`), `select count(*) from superadmins` ; à conserver pour le geste 5. **Une action ou une clé hors de la liste de `docs/SPEC-plateforme.md` §13.2 fait lever la migration** (aucune modification : une transaction) : la lire ici évite la surprise |
| 3 | Appliquer la migration `0211` | session de livraison, sur instruction du responsable | le runner (§4) ; **après le geste du §2.91** ; **une transaction** ; elle refuse une action ou une clé inconnue, lève si les comptes ou l'empreinte des colonnes intactes diffèrent après, et **lève si un corps de fonction cite encore un ancien nom** ; elle dit `INC-286 lot 2 : n ligne(s) du journal converties, n drapeau(x) conservé(s)` |
| 4 | Livrer la webapp | session de livraison | **dans la même fenêtre** : entre le 3 et le 4, l'écran « Plateforme » répond « indisponible » (il appelle les anciens noms), la webapp seule le rend ; **personne d'autre n'est touché** (le board, les fiches, le connecteur n'appellent aucune fonction renommée) ; la connexion et l'amorçage passent par des fonctions reprises par la migration |
| 5 | Constater (technique) | session de livraison | les comptes du journal par action **égalent** ceux du geste 2 par la table de correspondance (`docs/SPEC-plateforme.md` §13.2) ; `select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname in ('public','app') and p.prosrc ~ '\m(plateforme_journal|exiger_superadmin|amorcer_superadmin|journaliser_plateforme|est_superadmin|plateforme_[a-z_]+)\M'` rend **0** ; `select count(*) from superadmins` égale celui du geste 2 ; `select to_regclass('public.plateforme_journal')` est nul |
| 6 | Constater (usage) | le responsable | « Plateforme ▸ Journal » : les entrées **d'avant** se lisent (même texte, mêmes noms d'espace) ; créer puis supprimer un espace d'essai, poser puis retirer un membre : chaque geste paraît au journal ; « Plateforme ▸ Superadministrateurs » et « Utilisateurs » s'ouvrent |

**Ce que la migration ne touche pas** : les codes d'erreur (lot 7), les noms et paramètres des fonctions de session (lot 5), le verrou consultatif `p2enjoy-crm/superadmins`, la variable `CRM_SUPERADMINS_INITIAUX` (renommée au lot 5, décision 1056).
**Retour arrière** : `supabase/rollback/0211_plateforme_anglais.inverse.sql` (hors du runner, mêmes gestes renversés : actions et clés du détail reviennent aux mots d'avant — une paire du connecteur écrite en anglais avant le lot revient, elle aussi, aux mots d'avant —, anciennes définitions des fonctions, privilèges rétablis), **avec** la webapp de la révision d'avant redéployée ; sauvegarde du geste 1 en dernier recours.
**Risques connus** : la migration **échoue de façon franche** (rien n'est appliqué) si la production porte une action ou une clé de détail que la spécification ne connaît pas — la lecture du geste 2 le dit d'avance ; l'écran « Plateforme » est indisponible entre le 3 et le 4 (quelques minutes) ; les fichiers de journal de la fonction `session` ne changent pas.

### 2.93 `INC-286` lot 3, décisions 1050, 1056 et 1073 — le temps et le coût du personnel en anglais : la migration 0212, la webapp, l'image `mcp` et le seed (LIVRÉE le 2026-11-30, révision `b4fdd548`, décision 1094 ; constat du responsable à faire)

`docs/SPEC-temps.md` §12 ; `docs/SCHEMA.md` « Migration `0212` » ; `docs/DAT.md` §12 bis. Quatre morceaux, **livrés ensemble dans une même fenêtre** — base, webapp et connecteur se parlent par des noms qui changent tous à la fois : la migration `0212` (`saisies_temps` devient `time_entries` et `couts_personnel` `staff_costs`, quatre colonnes, `temps_valorise` devient `valued_time`, sept politiques, six fonctions d'appui, sept fonctions reprises ; **un renommage pur : aucune ligne n'est touchée**), la webapp, l'**image `mcp`** (`mcp/crm_mcp/outils/temps.py` lit les tables et la fonction renommées) et le seed.
**Aucune variable, aucun secret.** **Ordre : la `0211` d'abord** (§2.92), **puis la `0212`** ; le geste du §2.91 est déjà joué si la `0211` l'est. La `0212` est **rejouable** (garde d'ensemble R3, comme les `0208` et `0211`) : son rejeu sur une base qui l'a déjà ne change rien, et `verify-migrations.sh` la rejoue sans exemption. Aucun objet nouveau pour l'utilisateur : les écrans « Temps » et « Coût du personnel » sont identiques à l'œil.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Sauvegarde** | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) |
| 2 | **Lecture de la production avant** (lecture seule) | session de livraison | `select count(*) from saisies_temps` et `select count(*) from couts_personnel`, **et leur empreinte** : `select md5(coalesce(string_agg(s::text, '\|' order by s.id), '')) from saisies_temps s` (idem pour `couts_personnel c`) ; à conserver pour le geste 5. La migration les relève elle-même et **lève si l'une diffère après** : la lire ici permet de les confronter |
| 3 | Appliquer la migration `0212` | session de livraison, sur instruction du responsable | le runner (§4) ; **après la `0211`** ; **une transaction** ; elle refuse une base à demi migrée, lève si les comptes ou l'empreinte des lignes diffèrent après, et **lève si un nom ancien subsiste** (catalogue ou corps de fonction) ; elle dit `INC-286 lot 3 : n saisie(s) de temps et n version(s) de coût renommées, empreintes identiques` |
| 4 | Livrer la webapp et l'image `mcp` | session de livraison | **dans la même fenêtre** : entre le 3 et le 4, les écrans « Temps » (matrice, rapport), « Réglages ▸ Coût du personnel », la bande « Temps » d'une affaire et les outils `crm_time_*` du connecteur répondent en erreur (ils appellent les anciens noms) ; **personne d'autre n'est touché** (le board, les fiches, l'inbox n'appellent aucun nom renommé) |
| 5 | Constater (technique) | session de livraison | `select count(*) from time_entries` et `staff_costs` **égalent** ceux du geste 2, leur empreinte aussi ; `select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname in ('public','app') and p.prosrc ~ '\m(couts_personnel\|temps_valorise\|saisie_temps_permise\|cout_quart\|date_effet)\M\|\msaisies_temps\M(?!:)'` rend **0** ; `select to_regclass('public.saisies_temps')` est nul |
| 6 | Constater (usage) | le responsable | « Temps » : une semaine se saisit et se relit, le rapport mensuel rend les mêmes montants qu'avant ; « Réglages ▸ Coût du personnel » : les versions d'avant se lisent, une version programmée se crée et se supprime ; sur une affaire, la bande « Temps » ; au connecteur, `crm_time_report` répond |

**Ce que la migration ne touche pas** : les codes d'erreur (lot 7), les colonnes de réponse de `rentabilite_affaires` (lot 6), la chaîne `'saisies_temps:'` que hache le verrou consultatif du plafond (une valeur, non un identifiant).
**Retour arrière** : `supabase/rollback/0212_temps_cout_anglais.inverse.sql` (hors du runner, mêmes gestes renversés : anciens noms, anciennes définitions des fonctions, privilèges rétablis), **avec** la webapp, l'image `mcp` et le seed de la révision d'avant redéployés ; sauvegarde du geste 1 en dernier recours.
**Risques connus** : la migration **échoue de façon franche** (rien n'est appliqué) si une table nouvelle existe déjà ou si un corps de fonction cite encore un ancien nom — par exemple une fonction ajoutée entre-temps : la vérification finale le dit ; les écrans du temps et les outils `crm_time_*` sont indisponibles entre le 3 et le 4 (quelques minutes).

### 2.93 bis `INC-383`, décisions 1078 et 1083 — la reprise des pièces d'un message connu : l'image `mail-sync` (IMAGE LIVRÉE le 2026-11-30, révision `b4fdd548`, décision 1094 ; geste 3, le recompte, JOUÉ le 2026-12-01 par l'outil corrigé dans un conteneur à part, décision 1112 : aucun écart, rien à réparer ; constat du responsable à faire)

`docs/SPEC-mail-subsystem.md` §37 ; fiche `INC-383`. **Aucune migration, aucune variable, aucun secret, aucun schéma** : seule l'image `mail-sync` change (`ingestion.py`, `postgrest.py`, `app.py`, et l'outil `recompte.py`). Une relève interrompue entre deux pièces d'un message ne perd plus les suivantes : la relève suivante les pose, par empreinte, sans rien redéposer. Aucun objet nouveau pour l'utilisateur.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer l'image `mail-sync` | session de livraison | le déploiement ordinaire de la cellule : le seul service `mail-sync` est recréé ; la veille reprend à son premier tour |
| 2 | Constater (technique) | session de livraison | le conteneur tourne sur la nouvelle image, sans erreur au journal à son premier tour ; **`POST /internal/v1/dev/deposit-failure` rend `404`** (profil de production : la route de développement n'existe pas) |
| 3 | **Recompte à la source de la boîte de production, avec réparation** (décision 1085 du responsable) | session de livraison | **dans cet ordre : sauvegarde, simulation consignée, réparation, simulation muette, constat** — les commandes exactes sont données sous le tableau (« Le geste 3, pas à pas ») ; l'outil **lit la boîte IMAP de production** (`EXAMINE`, `BODY.PEEK`) et n'écrit, avec `--reparer`, que des lignes `mail_attachments` et des objets Storage **AJOUTÉS** |

**Le geste 3, pas à pas** (décision 1085 ; `docs/SPEC-mail-subsystem.md` §37.7). **Rien n'est supprimé ni modifié** : la réparation AJOUTE les lignes et les objets que la relève interrompue n'a jamais posés, au chemin dérivé de l'empreinte. L'outil lit les mêmes boîtes que le service à chaque relève, et sa sortie ne porte **ni nom de fichier, ni objet, ni adresse, ni contenu** : des identifiants de base et des comptes. Le conteneur de production est `p2enjoy-mail-sync`, la base `p2enjoy-db`.

**Où se joue l'outil — la leçon du 2026-11-30.** *Première tentative, arrêtée au geste 3.4 : code 137, `OOMKilled`, rien écrit.* L'outil, lancé par `docker exec` DANS le conteneur du service, partageait son plafond de 256 Mio, déjà occupé à 48 Mio : il en disposait de ≈ 208. Or l'analyse MIME (`mail_sync.mime_analyse.analyser`, celle de la relève) coûte **≈ neuf fois la taille du message** en mémoire — mesuré, un processus neuf lisant un message d'un fichier : 5 Mio en base 64 → +47 Mio, 10 Mio → +95, 33 Mio → +296, 47 Mio → +415, sur un socle de 29 Mio d'imports. **Le correctif a deux moitiés.** (a) **L'outil** lit UN message à la fois (il lit d'abord les tailles, jamais un corps), **ne télécharge pas un message de plus de 20 Mio** (`--taille-max-mio` : il le compte et le dit), et écrit sa **mémoire de pointe**. (b) **Il se joue dans un conteneur à part**, au plafond de **384 Mio**, qui partage le réseau du service et ne reçoit que l'environnement dont il a besoin : **jamais `docker exec` dans le conteneur du service**. Mesuré en développement, dans un conteneur à 128 Mio : vingt-quatre messages de cinq Mio, **un à la fois : pic de 103 Mio, code 0** ; le même dossier lu par lots de vingt-cinq : **code 137**. Pic ≈ 55 Mio + dix fois la taille du message : au plafond de 20 Mio, ≈ 255 Mio, sous les 384. **La fonction** (à coller dans le terminal de la cellule ; l'environnement passe par un descripteur anonyme `<(…)` : aucun secret sur la ligne de commande ni sur le disque) :

```bash
recompter() { # <uuid du compte> <options de l'outil…>
	docker run --rm --network container:p2enjoy-mail-sync --memory 384m --memory-swap 384m --user 10001:10001 --read-only \
	  --env-file <(docker exec p2enjoy-mail-sync env | grep -E '^(P2ENJOY_ENV_PROFILE|MAIL_SYNC_INTERNAL_TOKEN|SUPABASE_URL|SERVICE_ROLE_KEY|CLAMAV_HOST|CLAMAV_PORT|MAIL_MAX_ATTACHMENT_MB|MAIL_SYNC_IMAP_TIMEOUT_SECONDS)=') \
	  "$(docker inspect p2enjoy-mail-sync --format '{{.Config.Image}}')" python -m mail_sync.recompte --compte "$1" "${@:2}"
}
```

**Avant de jouer** : la mémoire disponible de l'hôte, `free -m`, colonne `available`, **≥ 500 Mio** — la cellule a 2 Gio, le conteneur de l'outil en prend 384 au plus. **Si un code 137 revient** : on s'arrête, on ne relance pas, on consigne la sortie de `docker stats --no-stream` : la limite est trop basse pour un message, non à contourner.

| # | Quoi | Commande exacte | Attendu |
|---|---|---|---|
| 3.0 | L'image porte l'outil, et le conteneur à part démarre (après les gestes 1 et 2) | coller la fonction `recompter` ci-dessus, puis `recompter x --help` | code **0** et l'aide de l'outil sur la sortie. Un autre code : l'image livrée n'est pas celle du §2.93, ou `docker run` ne démarre pas — on s'arrête |
| 3.1 | **Sauvegarde** (CLAUDE.md §9), après l'instantané de VM de la fenêtre | `docker exec p2enjoy-db pg_dump -U postgres -Fc "$POSTGRES_DB" > sauvegardes/avant-recompte-INC383-$(date -u +%Y%m%dT%H%M%SZ).dump` puis `ls -l sauvegardes/avant-recompte-INC383-*.dump` | un fichier non vide, **hors de la base** ; code **0** |
| 3.2 | **Lire les comptes à recompter** (lecture seule) | `docker exec -i p2enjoy-db psql -U postgres -d "$POSTGRES_DB" -At -F ' ' -c "select id, (owner_id is null) as boite_systeme, status, (secret_id is not null) as a_un_secret, last_sync_at from public.mail_inbound_accounts order by created_at;"` | une ligne par compte entrant : **son `uuid`** (colonne 1), `t` pour la boîte système, `t` à « a_un_secret » pour ceux que l'outil peut lire. **Les `uuid` des comptes où `a_un_secret` vaut `t` sont ceux des gestes suivants** ; un compte sans secret est refusé par l'outil (code 2). Aucune adresse, aucun secret n'est sélectionné |
| 3.3 | **Noter l'état avant** (lecture seule) | `docker exec -i p2enjoy-db psql -U postgres -d "$POSTGRES_DB" -At -c "select now() at time zone 'utc', count(*), count(distinct message_id) from public.mail_attachments;"` | **l'instant `T0` (UTC)**, le nombre de lignes et de messages porteurs : à consigner |
| 3.4 | **Simulation, consignée** — par compte, lecture seule | `for c in <uuid1> <uuid2> …; do recompter "$c" --simulation > "sauvegardes/recompte-simulation-$c.txt"; echo "$c code=$?"; done` | par compte : code **0** (aucun écart) ou **3** (des écarts, listés : « écart : message `<uuid>` — N pièce(s) annoncée(s), M en base, K manquante(s) »). **La sortie dit sa « mémoire de pointe du processus »** (attendu : sous 300 Mio) **et « N trop volumineux, ignorés »** — des messages de plus de 20 Mio, **non lus**, à compter à part (on peut rejouer avec `--taille-max-mio 30` : pic ≈ 355 Mio, sous les 384). **Tout autre code arrête le geste** : **137** la mémoire (voir ci-dessus), **1** une panne (IMAP, base, antivirus) dite sur la sortie d'erreur — rien n'a été écrit —, **2** un compte inconnu ou sans secret, **125 à 127** `docker` lui-même. Les fichiers `sauvegardes/recompte-simulation-*.txt` sont à garder avec la fenêtre |
| 3.5 | **Décider** | lire les fichiers de 3.4 | tous les codes à **0** : **fin du geste**, rien à réparer — on consigne la simulation et on passe au constat. Au moins un **3** : la liste des messages et leurs manquantes (la somme des « K manquante(s) » est le nombre de lignes attendues) |
| 3.6 | **Réparer** — seulement les comptes dont le code était **3** (écriture : lignes `mail_attachments` et objets Storage ajoutés) | `recompter <uuid> --reparer ; echo "code=$?"` | code **0** ; la sortie dit « réparation : N message(s) repris, P laissé(s) au service ». **P** : un message en base depuis **moins de quinze minutes** est laissé au service (l'outil est un autre processus que lui) ; **on rejoue 3.6 quinze minutes plus tard** si P n'est pas nul (`--delai-minutes N` règle le délai ; **ne pas le passer à 0 en production**) |
| 3.7 | **Simulation muette** — les mêmes comptes | la commande de 3.4 (`recompter "$c" --simulation`), vers `sauvegardes/recompte-apres-$c.txt` | code **0** pour chaque compte réparé, **aucune ligne « écart : »**. Un code 3 : les messages restants (P de 3.6, ou une pièce qui échoue encore : la sortie d'erreur et `docker logs p2enjoy-mail-sync` portent `piece_en_echec`) — on s'arrête et on consigne |
| 3.8 | **Constat** (lecture seule) | `docker exec -i p2enjoy-db psql -U postgres -d "$POSTGRES_DB" -At -c "select av_status, count(*) from public.mail_attachments where created_at >= '<T0>' group by 1 order by 1;"` | la somme des lignes égale la somme des « K manquante(s) » de 3.4 **plus** les pièces des messages relevés depuis T0 par la veille ; les statuts sont `clean` (les pièces trop volumineuses `skipped`, une infectée `infected` : à nommer). Le service **extrait le texte** des nouvelles pièces à sa boucle de trente secondes |

**Retour arrière du geste 3** : supprimer **seulement les lignes que la réparation a ajoutées** — `delete from public.mail_attachments where created_at >= '<T0>' and message_id in (<les uuid des messages de 3.4>);` — la clause sur les messages est **indispensable** : la veille ajoute, depuis T0, les pièces de messages neufs, qui ne sont pas à retirer. Les objets Storage ajoutés restent, orphelins et inoffensifs (leur chemin dérive de l'empreinte). Pour tout rétablir, restaurer le `pg_dump` de 3.1. **Risques** : la durée de la lecture IMAP (quelques centaines de messages en production) ; une pièce qui échoue encore est dite par `piece_en_echec`, la simulation muette la nomme.

**Lectures de production déjà faites** (lecture seule, 2026-11-30) : une seule relève interrompue (le 2026-11-24, 502, la fenêtre d'`INC-299`) ; trois `cid:` sans pièce, tous antérieurs à la migration `0179` ; aucune perte prouvée.
**Retour arrière** : l'image précédente de `mail-sync`. **Risques connus** : une instance de `mail-sync` par déploiement (le verrou par message est local au processus : à deux instances, une pièce pourrait être dupliquée, jamais perdue) ; une lecture de plus par message connu qui porte des pièces.

### 2.94 `INC-286` lot 4, décisions 1050, 1076 et 1077 — l'assistant IA en anglais : la migration 0213, la fonction `ai`, la webapp, le seed (LIVRÉE le 2026-11-30, révision `b4fdd548`, décision 1094 ; constat du responsable à faire)

`docs/SPEC-ia.md` §18 ; `docs/SCHEMA.md` « Migration `0213` » ; `docs/DAT.md` §12 bis (règle 10). Quatre morceaux **livrés ensemble, dans une même fenêtre et dans cet ordre exact** — base, fonction et webapp se parlent par des noms qui changent tous à la fois : (1) la migration `0213` ; (2) le service `functions` **recréé** avec le répertoire renommé `supabase/functions/ai` (ex-`ia`), ses deux voies `_ai-labels` et `_ai-inbox` et le routeur `main` ; (3) la webapp ; (4) le constat. **Aucune variable ni aucun secret à saisir** : `OLLAMA_*` ne changent pas, les secrets du coffre de la passe des pastilles sont **renommés par la migration** — `p2enjoy-pastilles-dispatch` → `p2enjoy-labels-dispatch`, **valeur conservée** ; `p2enjoy-pastilles-simulateur` → `p2enjoy-labels-simulator`, un secret **de développement seulement** (il n'existe pas en production) dont la **valeur**, un nom de scénario du simulateur, passe de `pastilles` à `labels`. La variable `AI_SIMULATOR_HOST` et le service `ollama-simulator` n'existent qu'en développement (jamais en production). **Aucune image** à reconstruire (le service `mcp` ne cite aucun nom du domaine). **Ordre : le geste du §2.91 est joué** (seize empreintes réinscrites, 2026-11-30) ; la `0212` (lot 3) d'abord.
La migration est **rejouable** (garde R3) : un rejeu sur une base qui l'a ne change rien. Elle **refuse de s'appliquer** (aucune modification : une transaction) si la production porte une valeur, un code de défaut, une clé de proposition ou une version que `docs/SPEC-ia.md` §18.2 ne connaît pas — **lire la production avant** (geste 2) évite la surprise.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Sauvegarde** | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) |
| 2 | **Lecture de la production avant** (lecture seule) | session de livraison | les comptes par portée, statut, origine (`select portee, statut, count(*) from suggestions_ia group by 1, 2`), les `derniere_erreur` des **deux** tables (`suggestions_ia`, `mail_label_evaluations.last_error`), **les clés de chaque proposition** (`select distinct jsonb_object_keys(proposition) from suggestions_ia_revisions`, puis celles de chaque tableau) et **les codes et clés des défauts** (`select distinct e ->> 'code' from suggestions_ia_revisions r, jsonb_array_elements(r.defauts) e`) ; les noms des secrets du coffre (`select name from vault.secrets where name like 'p2enjoy-pastilles%'`) et de la tâche (`select jobname, active from cron.job`) ; à conserver pour le geste 5 |
| 3 | Appliquer la migration `0213` | session de livraison, sur instruction du responsable | le runner (§4) ; **après la `0212`** ; **une transaction** ; elle dit `INC-286 lot 4 : n suggestion(s), n révision(s), n évaluation(s) converties` ; **à partir d'ici** `suggestions_ia` n'existe plus : l'ancienne fonction `ia` et l'ancienne webapp ne lisent ni n'écrivent plus rien du domaine |
| 4 | **Recréer `functions`** avec la fonction `ai` | session de livraison | le répertoire `supabase/functions/ai` (ex-`ia`), `_ai-labels`, `_ai-inbox` et le routeur `main` de la révision ; le service est recréé (comme au §4) ; **`/functions/v1/ia/…` n'existe plus** ; **entre 3 et 4**, la passe des pastilles (`pg_cron`, chaque minute) appelle déjà `/ai/labels/evaluate`, qui n'existe pas encore : l'appel échoue, **les évaluations restent en attente** (`pending`) et reprennent **au plus 160 s après le 4** (le bail de la passe), rien n'est perdu |
| 5 | Livrer la webapp | session de livraison | **dans la même fenêtre** : la webapp appelle `/functions/v1/ai/…` dès sa livraison |
| 6 | Constater (technique) | session de livraison | les comptes par portée, statut et origine **égalent** ceux du geste 2 par la table de correspondance (`docs/SPEC-ia.md` §18.2) ; `select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname in ('public','app') and p.prosrc ~ '\m(suggestions_ia|accepter_suggestion_ia|proposition_du_workflow|defauts_proposition_ia|pastilles_reveiller)\M'` rend **0** ; `select to_regclass('public.suggestions_ia')` est nul ; `scripts/verify-ia-anglais.sh --catalogue` sur la base vérifiée ; une génération réelle de chaque portée (création, étapes, transitions, champs) **par la vraie fonction** ; la passe des pastilles repart (`mail_label_evaluations.state`) ; `select count(*) from pg_proc where proname = 'labels_wake' and prosrc like '%http://functions:9000/ai/labels/evaluate%'` rend **1** (l'URL du corps est un contrat) ; avec la clé anonyme, `GET /functions/v1/ai/status` répond **200** et `GET /functions/v1/ia/etat` **404** |
| 7 | Constater (usage) | le responsable | « Réglages ▸ Workflows » : la liste des suggestions s'ouvre, une suggestion **d'avant** se lit et s'accepte (sa proposition convertie) ; « Créer avec l'IA » et « Suggérer » génèrent ; l'assistant de l'inbox propose un plan ; les pastilles d'un mail reçu s'évaluent |

**Ce que voit la personne entre 3 et 5** (quelques minutes) : seul **le domaine de l'assistant** est touché ; le board, les fiches, la messagerie et les réglages n'appellent rien de renommé. **Un onglet resté ouvert sur l'ancienne webapp** appelle `/functions/v1/ia/…` (la fonction n'existe plus : la requête est refusée) et lit `suggestions_ia` (`404`) : le panneau de l'assistant affiche l'état « indisponible », les lectures de suggestions échouent avec leur message d'erreur habituel, l'assistant de l'inbox affiche son erreur de réseau ; **aucune écriture n'aboutit, rien n'est perdu** ; recharger la page charge la nouvelle webapp. Ce comportement est **observé en développement avant la livraison** (`docs/SPEC-ia.md` §18.6, « onglet ancien ») — **observé le 2026-11-30** (décision 1091), webapp ancienne ouverte avant la migration puis le panneau ouvert après la recréation de `functions` : « L’état de l’assistant n’a pas pu être lu. », « Générer la suggestion » éteint, `GET /functions/v1/ia/etat` → `404`, aucune écriture, le reste de l'écran répond.
**Ce que la migration ne touche pas** : les messages d'exception **partagés** avec les workflows (`authentification requise`, `workflow archive` : lot 7), les noms des fonctions des autres domaines qu'elle reprend (`move_track`…).
**Retour arrière** : `supabase/rollback/0213_assistant_ia_anglais.inverse.sql` (hors du runner : tables, colonnes, valeurs, **propositions `version: 2` → `1`**, défauts, fonctions, privilèges, tâche, secrets), **avec** la fonction `ia`, la webapp et le simulateur de la révision d'avant redéployés ; sauvegarde du geste 1 en dernier recours.
**Risques connus** : la migration **échoue de façon franche** (rien n'est appliqué) si la production porte une valeur, une clé ou un code inconnus — la lecture du geste 2 le dit d'avance ; l'assistant est indisponible entre 3 et 5 ; la fonction `ia` est **recréée** (un geste de production de plus que les lots 1 à 3) ; la passe des pastilles reprend jusqu'à 160 s après le 4.

### 2.95 `INC-286` lot 5, tranche 5a, décisions 1087 et 1088 — le runner lit et inscrit sous l'un OU l'autre nom du registre (LIVRÉE et CONSTATÉE le 2026-11-30, révision `b4fdd548`, décision 1094 : registre lu sous app.migrations_appliquees, 0212 et 0213 inscrites en mode application aux empreintes des fichiers)

`docs/SPEC-session-sso.md` §17.4 ; `docs/DAT.md` §3.2 bis ; `docs/SCHEMA.md` §8. **Un seul fichier change** : `supabase/docker/migrations-runner/apply-migrations.sh`, **monté depuis le dépôt** (`docker-compose.yml`, service `migrations-runner`) — il arrive avec la révision déployée, **sans image à reconstruire ni service à recréer**. **Aucun effet tant que le registre porte l'ancien nom**, et il le porte (la `0214` n'est pas livrée) : un passage dit « registre lu sous le nom app.migrations_appliquees », applique ce qui manque et l'inscrit comme avant. **C'est la première moitié du renommage du registre**, que le responsable a voulu en **deux livraisons** (décision 1087) : la seconde, la migration `0214` (§2.96, à venir), ne part **qu'après le constat de celle-ci** — et jamais dans cette fenêtre.

**Pourquoi d'abord.** La `0214` renomme le registre dans sa propre transaction. Un runner qui ne connaît que l'ancien nom **perd** son inscription (la table qu'il vise n'existe plus : la migration entière est annulée) ; un runner qui ne connaît que le nouveau prend un registre ancien pour **absent** et veut **rejouer tout le répertoire** (mesuré sur la copie du registre réel : « adoption : rejeu complet »). Livré et constaté avant, il retire cette inconnue de la fenêtre qui touchera la connexion de tout le monde.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Livrer la révision qui porte ce runner | session de livraison | **avec** les migrations des lots 3 et 4 (`0212`, `0213`, §2.93 et §2.94) : le runner les applique — c'est le constat ; **la `0214` n'y est pas** |
| 2 | Constater (technique) | session de livraison | la sortie du runner dit « registre lu sous le nom app.migrations_appliquees » ; les lignes de `0212` et de `0213` sont inscrites **en mode `application`, à l'empreinte du fichier** (`select fichier, mode, empreinte from app.migrations_appliquees where fichier like '0212%' or fichier like '0213%'`, relu contre `sha256sum`) ; le passage suivant dit « 0 à appliquer » |
| 3 | Dire le constat | session de livraison | à la session du lot 5, qui ouvre alors la livraison 2 (§2.96) |

**Retour arrière** : redéployer la révision précédente (le runner d'avant lit l'ancien nom, le seul présent). **Risques connus** : aucun pour la base — le script ne lit ni n'écrit rien de plus tant que le registre garde son ancien nom ; un passage qui verrait **les deux** registres s'arrête (refus nommé, rien d'appliqué).

### 2.96 `INC-286` lot 5, tranche 5b, décisions 1050, 1056, 1057, 1086, 1087 et 1088 — la session et l'admission en anglais, le registre renommé et la variable `CRM_INITIAL_SUPERADMINS` : la migration 0214, la fonction `session`, la webapp et l'image `mcp` (LIVRÉE le 2026-12-01, révision `43bca0ad`, décision 1112 ; CONSTATÉE en usage par le responsable le même matin, décision 1116 ; reste le geste 8, le retrait de l'ancienne variable, au responsable)

`docs/SPEC-session-sso.md` §17 ; `docs/SCHEMA.md` « Migration `0214` » ; `docs/DAT.md` §3.2 bis et §12 bis. **Livraison 2 des deux du registre** (décision 1087) : le runner à deux noms (§2.95) est **déjà livré et constaté** ; la `0214` le renomme. Quatre morceaux **livrés ensemble, dans une même fenêtre et dans cet ordre exact** : (0) la variable, **posée avant tout** ; (1) la migration `0214` ; (2) le service `functions` **recréé** avec la fonction `session` nouvelle ; (3) l'image `mcp` et la webapp ; (4) le constat. **Un seul secret** n'est ici en jeu : aucun — la variable est une liste d'adresses facultative, **inerte en production** (elle n'amorce un superadministrateur que sur une base qui n'en a aucun) ; son geste est de **nom**, non de valeur.

**Ce qui arrive aux sessions en cours.** **Aucune n'est perdue** : `sso_sessions` n'est que renommée (même empreinte de poignée, même jeton de rafraîchissement chiffré, mêmes échéances), la clé de chiffrement dérive de `JWT_SECRET` (inchangé) et les jetons internes de 300 secondes se signent de la même manière. **Mais la connexion est indisponible entre la `0214` et la recréation de `functions`** : l'ancienne fonction `session` appelle des noms qui n'existent plus, et **chaque appel de base qui échoue y devient `service_indisponible` (`502`)** ; **le cookie de poignée n'est jamais effacé par ce refus** (seuls `session_expiree`, un jeton refusé ou une poignée qui ne désigne plus rien l'effacent) ; la webapp lit un `502` sans corps comme une perte de transport, qu'elle reprend une fois puis dit « indisponible », **sans déconnecter** (`INC-311`). **Dès que la fonction nouvelle est servie, la même poignée désigne la même session** : aucune reconnexion. **À annoncer** : pendant l'écart (quelques minutes, celui qui sépare les gestes 3 et 4), tout rafraîchissement de session et toute **nouvelle** connexion répondent « service indisponible ».

| # | Geste | Qui | Comment |
|---|---|---|---|
| 0 | **Poser la variable** (avant tout) | propriétaire de la cellule | `CRM_INITIAL_SUPERADMINS`, **même valeur** que `CRM_SUPERADMINS_INITIAUX`, par **saisie directe** dans l'éditeur de la variable de la cellule (`/etc/spark/env`) — aucune option de `scripts/spark/proposer.sh` ne la propose, une adresse ne se devine pas (`INC-276`) ; **l'ancienne reste** ; la session de livraison relit en lecture seule que la cellule l'a importée |
| 1 | **Sauvegarde** | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) ; **instantané de VM** si le responsable le demande (§3.1) |
| 2 | **Lecture de la production avant** (lecture seule) | session de livraison | `select count(*) from sessions_sso`, `select motif, count(*) from admission_refus group by 1`, `select count(*) from app.migrations_appliquees` ; **et** le responsable laisse **un onglet ouvert et connecté** (la session de preuve) |
| 3 | Appliquer la migration `0214` | session de livraison, sur instruction du responsable | le runner (§4) **à deux noms** ; **après le constat de la tranche 5a (§2.95), la `0213` et la `0212`** ; **une transaction** ; elle dit `INC-286 lot 5 : n session(s) et m refus renommés, empreintes identiques, motifs convertis` ; **à partir d'ici** `sessions_sso` et `app.migrations_appliquees` n'existent plus |
| 4 | **Recréer `functions`** avec la fonction `session` nouvelle | session de livraison | **sans attendre**, derrière le geste 3 : le service est recréé (comme au §4) avec `supabase/functions/session` et le routeur `main` de la révision (la variable nouvelle y est remise au seul worker `session`) |
| 5 | Livrer l'image `mcp` et la webapp | session de livraison | dans la même fenêtre : l'image lit `CRM_INITIAL_SUPERADMINS` ; la webapp appelle `create_invitation` et lit `admission_refusals` |
| 6 | Constater (technique) | session de livraison | `CRM_INITIAL_SUPERADMINS` **présente et non vide** dans le conteneur `functions` et dans le conteneur `mcp` (sa longueur, par `printenv`, **jamais sa valeur**) ; les comptes de `sso_sessions` et d'`admission_refusals` **égalent** ceux du geste 2, les motifs convertis un à un ; **aucun ancien nom** (`select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname in ('public','app') and p.prosrc ~ '\m(sessions_sso|admission_refus|ouvrir_session_sso|…)\M'` rend 0) ; le **registre** porte la `0214` en mode `application`, et le passage suivant dit « registre lu sous le nom app.applied_migrations … 0 à appliquer » |
| 7 | Constater (usage) | le responsable | **l'onglet resté ouvert depuis avant le geste 3 se prolonge sans nouvelle connexion** ; une connexion neuve aboutit ; « Réglages ▸ Membres » inscrit, remplace et retire une attente, la trace d'un refus se lit ; « Plateforme ▸ Attentes » ; les écrans sont **identiques à l'œil** (aucun libellé ne change) |
| 8 | Retirer l'ancienne variable | propriétaire de la cellule | `CRM_SUPERADMINS_INITIAUX`, **après** le constat des gestes 6 et 7 (avant, c'est le retour arrière) |
| 9 | Retirer le repli à deux noms du runner | session de livraison | **tranche 5c** (§2.97), livraison à part, **après** le constat de celle-ci |

**Ce que la migration ne touche pas** : les codes d'erreur (lot 7), **les codes de refus rendus à la webapp** (`adresse_non_verifiee`, `attente_verification`, `attente_administrateur`), les noms du connecteur `mcp_*` (lots précédents). **Retour arrière** : `supabase/rollback/0214_session_admission_anglais.inverse.sql` (hors du runner : tables, colonnes, motifs, fonctions, privilèges, tâche, **registre**), **avec** la fonction `session`, l'image `mcp`, la webapp et le seed de la révision d'avant redéployés ; **l'ancienne variable est encore posée jusqu'au geste 8**, donc le code précédent la lit. **Risques connus** : la migration **échoue de façon franche** (rien n'est appliquée) si un motif inconnu ou un corps de fonction citant un ancien nom existe — la lecture du geste 2 le dit d'avance ; la connexion est indisponible entre 3 et 4 (annoncée, aucune session perdue) ; un runner **sans** la tranche 5a perdrait l'inscription de la `0214` — c'est pourquoi la tranche 5a est livrée et constatée **avant**.

### 2.97 `INC-286` lot 5, tranche 5c, décisions 1087, 1088, 1108 et 1114 — le runner ne connaît plus que `app.applied_migrations` : le retrait du repli (LIVRÉE le 2026-12-01, révision `889d76af`, décision 1116 ; CONSTATÉE le 2026-12-10 : la `0215` et la `0216` inscrites sous `app.applied_migrations` en mode `application`, décision 1169)

`docs/SPEC-session-sso.md` §17.4 ; `docs/DAT.md` §3.2 bis ; `docs/SCHEMA.md` §8. **Livraison 3 des trois du registre** (décision 1087), **petite** : `supabase/docker/migrations-runner/apply-migrations.sh` n'est **pas** une migration, il est monté depuis le dépôt (service `migrations-runner`) et arrive avec la révision déployée. **Aucune migration, aucune variable, aucun service à redéployer, aucune écriture en production** ; le runner ne s'exécute qu'à `./runProd.sh --migrate`, en fenêtre de maintenance, et **aucune fenêtre n'est ouverte pour cette seule livraison**.

**Pourquoi après le constat de la tranche 5b.** Le runner à un seul nom **refuse** une base qui porte encore l'ancien nom (décision 1108) : livré avant que la `0214` ait atteint la production, il refuserait la fenêtre de la livraison 2. **Le dépôt monté pendant la livraison 2 doit donc rester celui de la tranche 5b** ; la 5c ne se déploie qu'**après** son constat.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Constat préalable (lecture seule) | session de livraison | la livraison 2 est **constatée** (§2.96, gestes 6 et 7) ; en production `to_regclass('app.applied_migrations')` est non nul et `to_regclass('app.migrations_appliquees')` est nul (ou, s'il existe, il est vide : un reste que le rejeu de la `0082` peut recréer) |
| 2 | Livrer la révision | session de livraison, sur instruction du responsable | le script arrive avec la révision déployée (§4) ; **rien d'autre à redémarrer** |
| 3 | Constater | session de livraison, lecture seule | **au premier passage du runner qui suit** — la fenêtre suivante qui applique une migration — : le passage lit le registre **sans refus**, applique la migration et l'inscrit sous `app.applied_migrations`, mode `application`, à l'empreinte du fichier ; le passage d'après dit « 0 à appliquer ». **Aucune fenêtre n'est ouverte pour ce seul constat** ; entre-temps, `select count(*) from app.applied_migrations` (lecture seule) dit le registre |

**Retour arrière** : remettre le script de la révision précédente (le runner à deux noms) ; **aucune donnée n'est touchée**. **Risques connus** : une base de développement d'un autre poste, restée à l'ancien nom, est **refusée** avec un message qui dit quoi faire (appliquer la `0214` avec le runner de la tranche 5b, ou `./resetMe.sh`) — c'est voulu (décision 1108) ; le rejeu complet d'une base peuplée reste le fait d'une **adoption** voulue, jamais d'un nom de registre inconnu.

### 2.98 `INC-393`, décisions 1107, 1109 et 1121 — un message trop volumineux se reçoit sans s'analyser : la migration 0215, l'image `mail-sync`, la variable `MAIL_MAX_MESSAGE_MB`, le plafond de mémoire à 512 Mio, la webapp et l'image `mcp` (LIVRÉE le 2026-12-10, révision `9c2d65f6`, décision 1169 ; constat d'usage du responsable à faire)

`docs/SPEC-mail-subsystem.md` §38 ; `docs/SCHEMA.md` « Migration `0215` » ; `docs/DAT.md` (la relève) ; `README.md` (la variable). **Ce que T1 livre** : (1) **la migration `0215_messages_trop_volumineux.sql`** — deux colonnes nulles de `mail_messages` ; l'image d'avant les ignore, donc **migration d'abord, image ensuite** ; (2) **l'image `mail-sync` reconstruite** (la borne, les tailles d'abord, les lots, les en-têtes seuls) ; (3) **la variable `MAIL_MAX_MESSAGE_MB`** — facultative, 40 par défaut : rien à poser, sauf à vouloir une autre borne (elle se relit avec `MAIL_MAX_ATTACHMENT_MB` : une borne de message sous la taille d'une pièce admise la rendrait inopérante). **Ce que T3 ajoute** : (4) **le plafond de mémoire de la cellule passe de 256 à 512 Mio** (`docker-compose.spark.yml`, `mem_limit: 512m`) — il ne s'applique qu'à la CRÉATION du conteneur : le geste 2 ci-dessous le RECRÉE. **Ce que T2 ajoute** : (5) **la webapp** — le bloc d'avertissement d'un message trop volumineux ; elle lit les deux colonnes de la `0215` : **elle ne se livre qu'APRÈS la migration** (une webapp qui les demanderait à une base sans la `0215` ferait échouer la lecture de tout message ouvert) ; le manuel construit et son image arrivent avec la révision. **Ce que T4 ajoute** : (6) **l'image `mcp` reconstruite ET recréée** — les deux outils de lecture de messages rendent `body_skip_reason` et `raw_size_bytes`, et le service publie les nouvelles consignes à son démarrage (`connector_instructions.base`) ; **le connecteur lit les deux colonnes de la `0215`** : il ne se livre qu'APRÈS la migration (sans elles, la lecture d'un message échouerait). Aucune case, aucune variable, aucune migration de la matrice.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Migration | session de livraison, dans la fenêtre | `./runProd.sh --migrate` (ou le geste de la cellule), **avant** l'image : la `0215` ajoute deux colonnes nulles, sans reprise ; relue ensuite — `body_skip_reason` et `raw_size_bytes` existent sur `public.mail_messages`, le registre compte une ligne de plus |
| 2 | Reconstruire et RECRÉER `mail-sync` (le plafond ne s'applique qu'à la création) | session de livraison | `scripts/spark/livrer.sh` reconstruit l'image et recrée le service ; à défaut, `up -d --build --no-deps mail-sync` (comme le §2.23) ; le service est sain (`/health/ready`) ; la variable, absente, prend 40 ; relu : `docker inspect --format '{{.HostConfig.Memory}}' p2enjoy-mail-sync` rend `536870912` (512 Mio) |
| 2 ter | Reconstruire et recréer `mcp` | session de livraison | `scripts/spark/livrer.sh` (l'image `mcp` est construite dans la cellule, §2.14) — **après** le geste 1 ; relu : le service sain, `select length(base) from connector_instructions` non nul et contenant « body_skip_reason » |
| 2 bis | Livrer la webapp et le manuel | session de livraison | `scripts/spark/livrer.sh` (la webapp, le manuel construit) — **après** le geste 1 ; le seed de développement n'est pas rejoué en production |
| 3 | Constater | session de livraison, lecture seule | l'inbox s'ouvre ; un message ordinaire se lit comme avant ; le journal du service ne porte aucune erreur de relève après le redémarrage ; `select count(*) from mail_messages where body_skip_reason is not null` : un compte (zéro tant qu'aucun message n'a dépassé la borne), jamais une erreur |

**Retour arrière** : l'image précédente ignore les colonnes (nulles par défaut) ; la migration n'a pas de retour arrière nécessaire (`supabase/rollback/0215_messages_trop_volumineux.inverse.sql` : les deux colonnes se suppriment, rien d'autre ne les lit avant la tranche T2). **Risques connus** : sans le plafond relevé, un message admis à la borne de 40 Mio (≈ 400 Mio d'analyse mesurés) tiendrait plus que les 256 Mio de l'ancien plafond — **T1 et T3 se livrent ensemble** (c'est le cas : la même révision) ; à défaut du recréement du geste 2, le service garde son ancien plafond. **Aucune autre limite de la cellule ne bouge** ; la somme des plafonds dépasse déjà les 2 Gio de la cellule, et c'est voulu (`docs/SPEC-deploiement-spark.md` §8).

### 2.99 `INC-400`, décision 1148 — la minute de la purge des webhooks : la migration 0220 (À POSER après la 0219, puis À LIVRER)

`docs/SPEC-webhooks.md` §14 ; `docs/SPEC-modeles-emails.md` §12.9. **Une migration, aucun service à redémarrer, aucune variable** : `supabase/migrations/0220_webhooks_purge_minute_distincte.sql` replanifie `p2enjoy-webhooks-purge` de `41 3 * * *` à `47 3 * * *` (sous son nom, idempotente) ; elle vient APRÈS la `0219` du lot O (`INC-286`), jamais avant : le runner refuse un fichier non inscrit qui précède le dernier inscrit.

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | Migration | session de livraison, dans la fenêtre | `./runProd.sh --migrate`, avec la `0219` qui la précède ; relu : `select schedule from cron.job where jobname = 'p2enjoy-webhooks-purge'` rend `47 3 * * *`, et aucune autre tâche à cadence fixe ne porte la minute `47` |
| 2 | Constater | session de livraison, lecture seule | le registre compte une ligne de plus ; `cron.job` porte toujours dix tâches ; la première purge a lieu à 03:47 (heure de la base) le lendemain |

**Retour arrière** : `supabase/rollback/0220_webhooks_purge_minute_distincte.inverse.sql` (la minute `41`) — hors du runner. **Risques connus** : aucun ; la purge quotidienne d'un historique de remises se déplace de six minutes.

### 2.100 `INC-286` lot 6, décisions 1050, 1056, 1076, 1107 et 1125 — les fonctions publiques restantes en anglais : la migration 0216, les images `mail-sync` et `mcp`, la fonction `ai`, la webapp et le seed (LIVRÉE le 2026-12-10, révision `9c2d65f6`, décision 1169 ; geste 9, le constat d'usage, au responsable)

`docs/SPEC-fonctions-publiques-anglais.md` (§3 les correspondances, §10 le relevé complet) ; `docs/SCHEMA.md` « Migration `0216` » ; `docs/DAT.md` §12 bis (règle 10). **Cinq morceaux livrés ensemble, dans une même fenêtre et dans cet ordre exact** : ils se parlent par des noms qui changent tous à la fois, et **les images `mail-sync` et `mcp` appellent les fonctions renommées** — sans elles, la messagerie n'envoie, ne classe ni ne range plus, et le connecteur ne crée plus d'affaire. **Aucune ligne n'est touchée** : la migration est un renommage de contrat (**quarante-deux signatures** recréées sous leur nom nouveau, droits, propriétaire et commentaires reposés tels que relevés, **huit** fonctions appelantes reprises), **rejouable** (garde R3 : un rejeu ne change rien), **une transaction**. Elle **fait échouer** la transaction (rien n'est appliqué) si un ancien nom subsiste dans un nom de fonction, un corps ou un commentaire (`inc286_ancien_nom`).

| # | Geste | Qui | Comment |
|---|---|---|---|
| 1 | **Sauvegarde** | session de livraison | un `pg_dump` de la base avant tout geste (`CLAUDE.md` §9) |
| 2 | **Lecture de la production avant** (lecture seule) | session de livraison | `select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname in ('creer_affaire', 'cards_figees', 'recherche_globale', 'reserver_envois', 'inbox_arborescence')` rend **5** ; `select count(*) from public.mail_outbox where status = 'sending'` : **zéro** avant le geste 3 (sinon attendre ou le noter) ; la liste des fonctions `public` à l'ancien nom est relevée (`scripts/verify-fonctions-anglais.sh --catalogue` rend l'état d'avant : rouge, c'est attendu) |
| 3 | **Arrêter `mail-sync`** (le temps de la migration) | session de livraison | `docker compose stop mail-sync` (ou le geste de la cellule) : une image d'avant qui appelle `marquer_envoi_reussi` **après** la migration recevrait `404` pour un e-mail **déjà parti** — il serait repris comme orphelin et **renvoyé** ; arrêtée avant, elle ne réserve rien |
| 4 | Appliquer la migration `0216` | session de livraison, sur instruction du responsable | le runner (§4) ; **après la `0215`** ; **une transaction** ; elle dit `INC-286 lot 6 : 42 fonctions publiques renommées, huit reprises` ; **à partir d'ici**, l'ancienne webapp, l'ancienne image `mcp` et l'ancien `mail-sync` appellent des noms qui n'existent plus (`404`) |
| 5 | **Recréer `mail-sync` et `mcp`** avec les images de la révision | session de livraison | `scripts/spark/livrer.sh` (ou `up -d --build --no-deps mail-sync mcp`, comme au §2.23) ; **recréés**, pas seulement redémarrés ; sains (`/health/ready`) ; le journal de `mail-sync` ne porte aucune erreur `404` sur un `rpc/` |
| 6 | **Recréer `functions`** | session de livraison | la fonction edge `ai` appelle `workflow_occupancy` : le service est recréé avec la révision (comme au §4) |
| 7 | Livrer la webapp | session de livraison | **dans la même fenêtre** : la webapp appelle les noms nouveaux dès sa livraison |
| 8 | Constater (technique) | session de livraison | `scripts/verify-fonctions-anglais.sh --catalogue` rend **OK** ; `select count(*) from public.mail_outbox where status = 'sending'` revient à zéro ; types régénérés propres (`npm run types:check`) |
| 9 | Constater (usage) | le responsable | créer une affaire depuis le board ; la recherche globale (une affaire, un contact, une organisation, un commentaire, un message se trouvent) ; « Pilotage » (entonnoir) et « Rentabilité » ; les affaires figées ; l'écran des droits fins d'un membre ; l'envoi d'un e-mail réel et son classement ; un outil du connecteur (`crm_search`, `crm_card_create`) |

**Ce que voit la personne entre 4 et 7** (quelques minutes) : **tout écran qui appelle une fonction renommée** rend son état « erreur » habituel (board, recherche, pilotage, rentabilité, fiche, réglages des séquences et des modèles, droits fins…) ; **aucune écriture n'aboutit** (les anciens noms n'existent plus) ; la messagerie est à l'arrêt (geste 3). **Ce que la migration ne touche pas** : les codes d'erreur (lot 7, migration `0217`), les fonctions `app.*` (lot 8), les clés `seuil_jours` et `retard_jours` de la charge des événements `stalled` (une donnée stockée).
**Le connecteur MCP rend des valeurs nouvelles** : l'outil `crm_search` rend `kind` = `card`, `comment`, `organization`, `contact`, `message` (les valeurs de la base, anglaises) au lieu de `affaire`, `commentaire`, `organisation` — **à annoncer aux utilisateurs du connecteur** (Claude, ChatGPT : le texte de l'outil le dit).
**Retour arrière** : `supabase/rollback/0216_fonctions_publiques_anglais.inverse.sql` (hors du runner : les quarante-deux anciennes signatures avec leurs droits et commentaires relevés, les huit reprises remises), **avec** les images `mail-sync` et `mcp`, la fonction `ai`, la webapp et le seed de la révision d'avant redéployés.
**Risques connus** : la migration **échoue de façon franche** (rien n'est appliqué) si un ancien nom subsiste ; **un e-mail en cours d'envoi** à l'instant du geste 3 est le seul risque de doublon (le geste 2 le mesure) ; le cache de schéma de PostgREST est rechargé par le runner après la migration (`notify pgrst`) ; entre 4 et 7 les écrans sont en erreur.

## 3. Migrations en attente

**Le runner à deux noms** (`INC-286` lot 5, tranche 5a, §2.95) est un script, non une migration : il part avec la `0212` et la `0213` et **n'ajoute aucune migration en attente**. **La `0214`** (lot 5, tranche 5b : la session, l'admission, le registre) **n'est pas dans le dépôt** : elle ne viendra qu'après le constat de cette livraison.

**La `0215`** (`INC-393`, tranche T1, §2.98 : deux colonnes nulles de `mail_messages`) est **en attente** : à appliquer **avant** l'image `mail-sync` reconstruite.

**La 216** (`INC-286` lot 6, décisions 1050, 1056, 1076, 1107 et 1125), *en attente de livraison* : les fonctions publiques restantes en anglais — quarante-deux signatures recréées, huit reprises, **aucune ligne touchée** (§2.100, `docs/SCHEMA.md` « Migration `0216` »). **Après la `0215`** (`INC-393`) ; **avec les images `mail-sync` et `mcp`, la fonction `ai`, la webapp et le seed du même changement, dans la même fenêtre** — `mail-sync` arrêté pendant la migration. Rejouable. Retour arrière : l'inverse, hors du runner (§2.100).

**Le runner à un seul nom** (`INC-286` lot 5, tranche 5c, §2.97) est un script, non une migration : il **n'ajoute aucune migration en attente** ; il ne se livre qu'après le constat de la `0214`.

**Geste préalable à toute fenêtre qui livre les fichiers d'`INC-374`** (décisions 1056 et 1066) : la **réinscription de SEIZE empreintes** au registre, §2.91 — sans migration, sans effet de schéma, à jouer **avant** le `--migrate`.

**Fenêtre du 2026-11-29** : la 208 (`INC-286` lot 1, §2.88) et la 209 (`CRM-130` T1, §2.89) ont été appliquées par elle, dans cet ordre (révision `ce1a65d6`, décision 1035) ; registre à **206** lignes.

**La 210** (`CRM-130` T4, `INC-381`, décision 1054), *appliquée le 2026-11-29 au soir (décision 1068)* : la lecture des couloirs par ensemble — une fonction de plus, trois réécrites, aucune signature changée (§2.90, `docs/SCHEMA.md` « Migration `0210` »). **Après la 209** (appliquée par la fenêtre ci-dessus). Compatible avec la webapp et l'image `mcp` livrées : elle peut partir seule ; **elle part avant la webapp de T2, jamais après**. Aucun geste préalable du responsable. Retour arrière : l'inverse, hors du runner (§2.90). *(La mention « En attente : la 209 », devenue fausse après la fenêtre du 2026-11-29, est retirée dans ce changement.)*

**La 211** (`INC-286` lot 2, décisions 1050 et 1053), *appliquée le 2026-11-30 (décision 1079)* : la plateforme en anglais — la table du journal, les deux colonnes du drapeau, vingt-huit fonctions renommées, seize reprises, les lignes du journal converties (§2.92, `docs/SCHEMA.md` « Migration `0211` »). **Après le geste du §2.91** (la réinscription des seize empreintes) et **avec la webapp du même changement, dans la même fenêtre** : elles se parlent par des noms qui changent ensemble. Rejouable. Retour arrière : l'inverse, hors du runner (§2.92).

**La 212** (`INC-286` lot 3, décisions 1050, 1056 et 1073), *appliquée le 2026-11-30 (décision 1094)* : le temps et le coût du personnel en anglais — deux tables, quatre colonnes, une fonction publique, sept politiques, six fonctions d'appui renommées, sept reprises ; **aucune ligne touchée** (§2.93, `docs/SCHEMA.md` « Migration `0212` »). **Après la `0211`** et **avec la webapp, l'image `mcp` et le seed du même changement, dans la même fenêtre**. Rejouable. Retour arrière : l'inverse, hors du runner (§2.93).

**La 213** (`INC-286` lot 4, décisions 1050, 1076 et 1077), *appliquée le 2026-11-30 (décision 1094)* : l'assistant IA en anglais — deux tables, onze fonctions renommées, les propositions stockées converties en `version: 2`, la fonction `ia` devenue `ai` (§2.94). **Après la `0212`** (lot 3) ; avec la fonction `ai` recréée et la webapp, dans la même fenêtre. Rejouable. Retour arrière : l'inverse, hors du runner (§2.94).

**La 214** (`INC-286` lot 5, tranche 5b, décisions 1050, 1056, 1057, 1086, 1087 et 1088), *appliquée le 2026-12-01 (décision 1112)* : la session et l'admission en anglais — deux tables, sept fonctions, deux fonctions d'appui, trois motifs convertis, la tâche de purge, **le registre du runner** (§2.96, `docs/SCHEMA.md` « Migration `0214` »). **Après la `0213`**, **après le constat du runner à deux noms** (§2.95), avec la fonction `session` recréée, l'image `mcp` et la webapp dans la même fenêtre ; **la variable `CRM_INITIAL_SUPERADMINS` posée avant tout**. Rejouable. Retour arrière : l'inverse, hors du runner (§2.96).

**Aucune migration en attente depuis la fenêtre du 2026-11-28 au soir** : la 207 (`CRM-166`, §2.87) a été appliquée par elle (révision `a297907d`, décision 1015) ; registre à **204** lignes.

**Aucune migration en attente depuis la fenêtre du 2026-11-26 au matin** : la 203 (`CRM-161` T3.d, §2.81), la 204 et la 206 ont été appliquées par elle (révision `66a7bb3a`, décision 1003) ; registre à **203** lignes. Les paragraphes qui suivent décrivent l'attente telle qu'elle était.

**La 206** (`INC-361`, décisions 992 et 1000), *appliquée le 2026-11-26 (décision 1003)* : le résumé quotidien cite les mentions non lues du fil d'une organisation (§2.85,
`docs/SCHEMA.md` « Migration `0206` »). **Après la 205.** Compatible avec la webapp, l'image `mcp` et `mail-sync` livrées ; elle peut partir seule. Aucun geste préalable du
responsable ; **changement de comportement voulu à annoncer** (le résumé cite aussi les mentions d'organisation).

**La 204** (`INC-216` T1, décisions 992 et 996), *appliquée le 2026-11-26 (décision 1003)* : le fuseau de l'espace — les horodatages d'un e-mail se rendent à l'heure de l'espace
(§2.83, `docs/SCHEMA.md` « Migration `0204` »). **Après la 203.** Compatible avec la webapp et l'image `mcp` livrées ; elle peut partir seule, avant l'écran de
T2. Aucun geste préalable du responsable ; **changement de comportement voulu à annoncer** (heures à Paris dans les e-mails rendus).

**La 201 et la 202** (`CRM-161` T3.c, décisions 963 et 965), *appliquées le 2026-11-25 (décision 993)* : `organization_list` lit plusieurs espaces, et
`temps_valorise` rend l'espace de chaque ligne (§2.80, `docs/SCHEMA.md` « Migrations `0201` et `0202` »). **Après la 200**,
la 201 avant la 202, indépendantes l'une de l'autre. Compatibles avec la webapp et l'image `mcp` livrées : elles peuvent partir
seules, ou avec la webapp de T3.c, jamais après elle. Aucun geste préalable du responsable.

**Aucune migration en attente depuis la fenêtre du 2026-11-24 au soir** : la 200 a été appliquée par elle (révision `3e0bdc47`, décision 987) ; registre à **198** lignes. *Historique de l'attente* — le paragraphe qui suit décrit la 200 telle qu'elle attendait.

**La 200** (`CRM-165` T1, décisions 980 et 983), *appliquée le 2026-11-24* : les consignes de la plateforme (§2.74, `docs/SCHEMA.md`
« Migration `0200` »). Après la 199. Avant ou avec l'image `mcp` de `CRM-165` T2. Aucun geste préalable du responsable.

**Avant la 200, aucune migration n'attendait depuis la seconde fenêtre du 2026-11-21** : la 195 à la 199 ont été appliquées par elle (révision `377ac6e5`, décision 977) ; registre à **197** lignes. *Historique de l'attente* — les paragraphes qui suivent décrivent la 195 à la 199 telles qu'elles attendaient.

**La 195** (`CRM-161` T1, décisions 965 et 967), *appliquée le 2026-11-21* : l'inbox d'un espace (§2.67, `docs/SCHEMA.md` « Migration `0195` »). Elle part avec la webapp, dans la même fenêtre.

**La 196** (`CRM-161` T2.a, décision 967), *appliquée le 2026-11-21* : les slugs d'espace réservés (§2.68). Elle part avec la 195 et la webapp.

**La 197** (`CRM-162` T1, décisions 964, 966, 968, 969 et 972), *appliquée le 2026-11-21* : le déplacement d'un track entre espaces (§2.69,
`docs/SCHEMA.md` « Migration `0197` »). **Après la 196.** Avant ou avec la webapp de `CRM-162` T2. Aucun geste préalable du
responsable.

**La 198** (`CRM-162` T2), *appliquée le 2026-11-21* : l'écran du déplacement — la liste des tracks d'un espace pour le
super-administrateur, les noms des espaces dans le journal (§2.70, `docs/SCHEMA.md` « Migration `0198` »). **Après la 197**,
avec la webapp, dans la même fenêtre. Aucun geste préalable du responsable.

**La 199** (`CRM-163`, décision 973), *appliquée le 2026-11-21* : le bail de la passe des pastilles (§2.72, `docs/SCHEMA.md` « Migration
`0199` »). **Après la 198**, avec les sources de `functions` et son redémarrage, dans la même fenêtre. Aucun geste préalable
du responsable.

**Aucune migration en attente depuis la fenêtre du 2026-11-21** : la 193 et la 194 ont été appliquées par elle (révision `dd9ac2c3`, décision 962) ; registre à **192** lignes. *Historique de l'attente* — les paragraphes qui suivent décrivent la 193 et la 194 telles qu'elles attendaient.

**La 193** (`CRM-159` T1, décisions 957 et 958), *appliquée le 2026-11-21* : les pastilles cachées (`docs/SCHEMA.md` « Migration `0193` ») — une
colonne, Spam cochée, cinq fonctions nouvelles, cinq redéfinies. §2.65. **Avec la webapp de T2 et l'image `mcp` de T3**,
dans la même fenêtre.
Indépendante de la 194. Aucun geste préalable du responsable.

**La 194** (`CRM-160`, décisions 959 et 960), *appliquée le 2026-11-21* : « Seulement moi » retient les réponses reçues dans une affaire
(`docs/SCHEMA.md` « Migration `0194` ») — `concerns_me` redéfinie, même signature, aucune donnée. §2.66. Indépendante de la
193. **Avec la webapp, l'image `mcp` et le manuel du lot**, dont seuls les textes changent. Aucun geste préalable du
responsable.

**Aucune migration en attente depuis la fenêtre du 2026-11-20** : la 192 a été appliquée par elle (révision `3df3bd7e`, décision 956) ; registre à **190** lignes. *Historique de l'attente* — le paragraphe qui suit décrit la 192 telle qu'elle attendait.

**La 192** (`CRM-157` T1, décisions 951, 953 et 955), *appliquée le 2026-11-20* : l'espace sans domaine refusé par son nom, et une
relance due arrêtée (`docs/SCHEMA.md` « Migration `0192` ») — trois fonctions, une contrainte élargie, aucune donnée.
Seule (§2.62). **Avant ou avec la webapp de T2 et T3.** Aucun geste préalable du responsable.

**Aucune migration en attente depuis la fenêtre du 2026-11-19** : la 188 à la 191 ont été appliquées par elle (révision `39662806`, décision 950) ; registre à **189** lignes. *Historique de l'attente* — les paragraphes qui suivent décrivent ces migrations telles qu'elles attendaient.

**La 191** (`CRM-156` T4), *appliquée le 2026-11-19* : `definir_preference_notification` accepte `mail_transfer`
(`docs/SCHEMA.md` « Migration `0191` ») — une fonction redéfinie, aucune donnée. **Après la 190** (§2.60). **Avec la
webapp de T4.** Aucun geste préalable du responsable.

**La 190** (`CRM-156` T2, décisions 945 et 947), *appliquée le 2026-11-19* : le transfert, le blocage d'un expéditeur et la source des
contacts créés depuis l'inbox (`docs/SCHEMA.md` « Migration `0190` ») — deux tables, la lecture des messages réécrite,
aucune donnée. **Après la 189** (§2.60). **Avant ou avec la webapp de T3 et T4.** Aucun geste préalable du responsable.

**La 189** (`CRM-156` T1, décisions 944, 946 et 949), *appliquée le 2026-11-19* : les actions groupées de l'inbox
(`docs/SCHEMA.md` « Migration `0189` ») — quatre fonctions, aucune donnée. Indépendante de la 188 (§2.59). **Avant ou avec
la webapp de T3 et T4.** Aucun geste préalable du responsable.

**La 188** (`CRM-153` T1, décisions 932, 939 et 942), *appliquée le 2026-11-19* : les catégories et le fil de commentaires d'une
organisation (`docs/SCHEMA.md` « Migration `0188` ») — quatre tables, treize politiques, une colonne des notifications,
`organization_list` remplacée ; aucune donnée. Seule (§2.58). **Avant ou avec la webapp de T2 à T4 et l'image `mcp` de
T5.** Aucun geste préalable du responsable.

**Avant la 188, aucune migration en attente depuis la seconde fenêtre du 2026-11-18** : la 186 et la 187 ont été appliquées par elle (révision `249813f1`, décision 941) ; registre à **185** lignes. *Historique de l'attente* — les paragraphes qui suivent décrivent ces migrations telles qu'elles attendaient.

**La 187** (`CRM-154` T2, décisions 935 et 938), *appliquée le 2026-11-18* : réorganiser les channels d'un
track (`docs/SCHEMA.md` « Migration `0187` ») — une fonction, aucune donnée. Indépendante de la 186 (§2.56). **Avant ou
avec la webapp de T3 et T4.** Aucun geste préalable du responsable.

**La 186** (`CRM-152` T1, décisions 931 et 936), *appliquée le 2026-11-18* : les tracks d'une organisation
et la liste paginée (`docs/SCHEMA.md` « Migration `0186` ») — deux fonctions, aucune donnée. Seule (§2.55).
**Avant ou avec la webapp de T2 et l'image `mcp` de T3.** Aucun geste préalable du responsable.

**Avant la 186, aucune migration en attente depuis la fenêtre du 2026-11-18** : la 185 a été appliquée par elle (révision `499cb253`, décision 937) ; registre à **183** lignes. *Historique de l'attente* — le paragraphe qui suit décrit la 185 telle qu'elle attendait.

**La 185** (`CRM-149` T1, décision 930), *appliquée le 2026-11-18* : les prompts du connecteur
(`docs/SCHEMA.md` « Migration `0185` ») — une table, quatre politiques, deux fonctions, un déclencheur, et les cinq
défauts de chaque espace existant. Seule (§2.49). **Avant l'image `mcp` de T2 et la webapp de T3.** Aucun geste préalable
du responsable.

**Avant la 185, aucune migration en attente depuis la fenêtre du 2026-11-12** : la 183 et la 184 ont été appliquées par elle (révision
`1ccc1fbb`, décision 927) ; registre à **182** lignes. *Historique de l'attente* — les deux paragraphes qui suivent
décrivent ce lot tel qu'il attendait.

**La 184, après la 183** (`CRM-141` T2, décisions 883 et 923), *appliquée le 2026-11-12* : la cadence de
l'évaluation des pastilles (`docs/SCHEMA.md` « Migration `0184` ») — le secret d'appel, `verify_label_dispatch`, la tâche
`pg_cron`. **Avec la fonction `ia` de `CRM-141` T2** (§2.47). Elle fait appeler le serveur Ollama réel en production :
débit et plafond au §2.47. Aucun geste préalable du responsable.

**La 183** (`CRM-141` T1, décisions 883, 923, 924 et 926), *appliquée le 2026-11-12* : les pastilles d'un mail
(`docs/SCHEMA.md` « Migration `0183` ») — trois tables, quatre fonctions, deux déclencheurs, les neuf pastilles par défaut
et le rattrapage de tous les mails reçus existants. Seule (§2.46) ; elle n'appelle aucun modèle, et la file attend la
cadence de T2. Aucun geste préalable du responsable.

**Avant la 183, aucune migration en attente depuis la seconde fenêtre du 2026-11-11** : les 179 à 182 ont été appliquées par elle
(révision `08cc9091`, décision 925), les 172 à 178 par la première (révision `8ada0ab9`, décision 922) ; registre à
**180** lignes. *Historique de l'attente* — les paragraphes qui suivent, jusqu'à la 172, décrivent ces lots tels qu'ils
attendaient.

**La 182, après la 181** (`CRM-138` T4), *appliquée le 2026-11-11* : `trashed_message_workspace(uuid)`, l'espace d'un message de la
corbeille visible, que le connecteur appelle pour l'ancre de `crm_mail_restore` (`docs/SCHEMA.md` « Migration `0182` »). Une
fonction, aucune donnée. **L'image `mcp` de `CRM-138` T4** (les cinq outils `crm_mail_set_read`, `crm_mail_snooze`,
`crm_mail_delete`, `crm_mail_restore`, `crm_mail_trash_list`, famille « Messagerie », cases existantes) **se reconstruit
après la 182** : sans elle, `crm_mail_restore` rend toujours « introuvable ». Aucun geste préalable du responsable.

**La 181, après la 180** (`CRM-138` T3), *appliquée le 2026-11-11* : la colonne calculée `mailbox_trash_permitted(mail_messages)`
(`docs/SCHEMA.md` « Migration `0181` »). Une fonction, aucune donnée, sans verrou notable. **La webapp de `CRM-138` T3 la
demande avec le message ouvert : elle part avec la webapp, ou avant elle, jamais après** — une webapp sans elle ne lit plus
le message. La 180 peut partir seule ; la 181 ne part qu'avec ou après elle. Aucun geste préalable du responsable.

**La 180, après la 179** (`CRM-138` T1, décisions 878 et 917), *appliquée le 2026-11-11* : effacer un message (`docs/SCHEMA.md` « Migration
`0180` ») — deux colonnes, une table, des fonctions, la politique de lecture de `mail_messages` reprise ; aucune donnée
reprise. Sans écran ni `mail-sync` à jour, rien ne paraît. Aucun geste préalable du responsable. Elle n'efface rien : la
purge ne vise qu'un message effacé depuis 30 jours, et aucun ne l'est. **L'image `mail-sync` de `CRM-138` T2** (la passe
« corbeille » et la route `trash-moves/flush`) se reconstruit **après** la 180, dont elle appelle les fonctions ; sans
message effacé, elle ne fait rien.

**La 179** (`CRM-140` T1, décisions 881 et 918), *appliquée le 2026-11-11* : la colonne
`mail_attachments.content_id` (`docs/SCHEMA.md` « Migration `0179` »). Seule (§2.43). **Avant `mail-sync` et la
webapp de `CRM-140`.** Aucun geste préalable du responsable.

**La 178** (`CRM-136` T1), *appliquée le 2026-11-11* : `p_daily_quota_set` sur `upsert_mail_outbound_identity`
(`docs/SCHEMA.md` « Migration `0178` »). Seule (§2.41). Aucun geste préalable du responsable.

**La 177** (`CRM-146` T1, décisions 900, 903 et 908), *appliquée le 2026-11-11* : `organization_revenue_totals`, le prévu et le réel d'une organisation par devise (`docs/SCHEMA.md` « Migration `0177` »). Une fonction, aucune donnée, sans verrou notable. **La webapp de `main` l'appelle depuis `CRM-146` T2 : elle part avec la webapp, ou avant elle, jamais après** (§2.40). Aucun geste préalable du responsable.

**La 176** (`CRM-144`, décisions 898 et 906), *appliquée le 2026-11-11* : annuler et réessayer un envoi,
l'adresse d'expédition gardée, et la correction d'INC-354 (`docs/SCHEMA.md` « Migration `0176` »). **Seule** pour T1
(§2.39), **puis la webapp de `main` et l'image `mcp`** (T3 et T4). Aucun geste préalable du responsable.

**La 175** (`CRM-139`, décisions 879 et 902), *appliquée le 2026-11-11* : `concerns_me` et `inbox_arborescence(p_only_me)`, le courrier qui concerne l'appelant (`docs/SCHEMA.md` « Migration `0175` »). Deux fonctions, aucune donnée, sans verrou notable. **Avec la webapp et l'image `mcp` de `main`, après elle** (§2.38). Aucun geste préalable du responsable.

**La 174, après la 173** (`CRM-133`, décisions 869, 870 et 882), *appliquée le 2026-11-11* : la description d'un nœud et sa surcharge
par l'étape (`docs/SCHEMA.md` « Migration `0174` ») — deux colonnes facultatives, cinq fonctions de composition reprises,
deux déclencheurs d'audit recréés ; aucune donnée reprise. **En avance de son unité** (décision 904 : la session de
livraison décide du lot) : la 174, la webapp de `main` (T2, les écrans) et l'**image `mcp`** à reconstruire (T3, les
outils `workflows`) partent ensemble, la migration d'abord ; ils fonctionnent seuls — sans description posée, rien ne
paraît. Le seed (T4) n'existe qu'en développement. Aucun geste préalable du responsable.

**La 172** (`CRM-137`, décisions 877, 891 et 893), *appliquée le 2026-11-11* : `classification_candidates`, les affaires candidates au classement d'un message (`docs/SCHEMA.md` « Migration `0172` »). Une fonction, aucune donnée, sans verrou notable. **Avec la webapp et l'image `mcp` de `main`, après elle** (§2.36). Aucun geste préalable du responsable.

**La 173, après la 172** (`CRM-143`, décisions 889 et 892), *appliquée le 2026-11-11* : les pièces non analysées (`docs/SCHEMA.md` « Migration `0173` ») — la colonne `mail_attachments.av_skip_reason` reprise depuis le stockage, la table `mail_attachment_risk_acknowledgments`, la confirmation `acknowledge_unscanned_attachment`, la lecture des objets redéfinie, les deux fonctions de reprise réservées à `service_role`, la colonne `mail_drafts.attachments` et `prepare_email` à neuf arguments. La reprise de `av_skip_reason` parcourt les pièces `skipped` une fois (quatre en production le 2026-11-10), sans verrou notable. **Avec le service `clamav` et les images `mail-sync` et `mcp` de `main`, après elle** (§2.35). Geste préalable : la preuve de `freshclam` (§2.35, geste 1).

**Aucune migration en attente depuis la troisième fenêtre du 2026-11-10** : la 171 a été appliquée (révision `e15dd487`,
décision 896 ; §8), registre à **169** lignes.

**La 171** (`CRM-142`, décisions 888 et 890), *en attente* : `app.health_context` sous un seul contrôle de droits
(`docs/SCHEMA.md` « Migration `0171` »). Une fonction, aucune donnée, sans verrou notable. Seule, sans webapp (§2.34).
Aucun geste préalable du responsable.

**Aucune migration en attente depuis la fenêtre du 2026-11-10 (CRM-135)** : la 170 a été appliquée avec l'image `mail-sync`
(révision `315adc18`, décision 894 ; §8), registre à **168** lignes.

**La 170** (`CRM-135`, décisions 873 et 874), *appliquée le 2026-11-10, décision 894* : les deux fonctions de la relève en échec et réussie
(`docs/SCHEMA.md` « Migration `0170` »). Aucune table, aucune colonne, aucune donnée, sans verrou notable. **Avec l'image
`mail-sync` de `main`, après elle** (§2.33). Aucun geste préalable du responsable.

**Aucune migration en attente depuis la seconde fenêtre du 2026-11-05** : la 169 a été appliquée avec la fonction `ia` et la
webapp de `main` (révision `ae9888f9`, décision 854 ; §8), registre à **167** lignes.

**La 169, après la 168** (`CRM-112` T7, décision 851) — *appliquée le 2026-11-05, décision 854.* Le générateur de workflow relève le défaut bloquant
`common_field` quand l'IA propose un champ qui reprend un champ de l'affaire actif de l'espace (`docs/SCHEMA.md`
« Migration `0169` ») : `app.defauts_proposition_ia` est reprise avec ce seul ajout. Aucune table, aucune donnée, sans
verrou notable. **Avec la fonction `ia` redéployée** (la consigne au modèle) **et la webapp de `main`** (la phrase du
défaut) ; le simulateur `ollama-simule` et son scénario `champ_commun` n'existent qu'en développement. Aucun geste
préalable du responsable. **Vérification** : la ligne 169 du tableau ci-dessous.

*Avant elle* — **Aucune migration en attente depuis la fenêtre du 2026-11-05** : la 168 a été appliquée avec la webapp de `main` et
l'image `mcp` (révision `b9fa4d11`, décision 852 ; §8), registre à **166** lignes.

**La 168, après la 167** (`CRM-112` T6, décision 848) — *appliquée le 2026-11-05, décision 852.* La recherche globale trouve une affaire par un
champ de l'affaire, et son extrait nomme le champ. **Avec la webapp de `main`** — rien n'y change de forme, la palette
rend déjà l'extrait —, et sans geste préalable du responsable. La reprise pose `value_tsv` sur les valeurs existantes en
une mise à jour, déclencheur de validation suspendu : quelques centaines de lignes en production, sans verrou notable.

*Avant elle* — **Aucune migration en attente depuis la quatrième fenêtre du 2026-11-04** : la 167 a été appliquée avec la webapp de
`main` (révision `a914f9b3`, décision 845 ; §8), registre à **165** lignes.

**La 167, après la 166** (`CRM-112` T5, décision 842) — *appliquée le 2026-11-04, décision 845.*

*Avant elle* — **Aucune migration en attente depuis la troisième fenêtre du 2026-11-04** : la 166 a été appliquée avec la webapp de
`main` et l'image `mcp` (révision `6a190ad9`, décision 843 ; §8), registre à **164** lignes.

**La 166, après la 165** (`CRM-112` T4.c, décision 839) — *appliquée le 2026-11-04, décision 843.*

*Avant elle* — **Aucune migration en attente depuis la seconde fenêtre du 2026-11-04** : la 165 a été appliquée avec la webapp de
`main` et l'image `mcp` (révision `d1dcff73`, décision 840 ; §8), registre à **163** lignes. *Historique de l'attente* — les
paragraphes qui suivent décrivent les lots tels qu'ils attendaient.

**La 165, après la 164** (`CRM-112` T4.d.1, décision 838) — *appliquée le 2026-11-04, décision 840.*

*Avant elle* — **Aucune migration en attente depuis le 2026-11-04** : la 164 a été appliquée avec la webapp de `main` (révision
`1a6af590`, décision 836 ; §8), registre à **162** lignes. *Historique de l'attente* — les paragraphes qui suivent
décrivent les lots tels qu'ils attendaient.

**La 164, après la 163** (`CRM-112` T4.b, décision 831) — *appliquée le 2026-11-04, décision 836.* Les colonnes de
recherche des valeurs communes et leur politique de lecture en semi-jointure.

*Avant elle* — **Aucune migration en attente depuis la nuit du 2026-11-03** : la 162 et la 163 ont été appliquées par la troisième
fenêtre du jour (révision `52da28ac`, décision 834 ; §8), avec l'image `mcp` et la webapp de `main` ; registre à
**161** lignes. *Historique de l'attente* — les paragraphes qui suivent décrivent les lots tels qu'ils attendaient.

**La 163, après la 162** (`CRM-112` T3.d) — *appliquée le 2026-11-03, décision 834.* Une valeur commune écrit
`field_changed` au fil, sans rattachement ; aucune donnée ne change. Vérifiée : `0` événement hors partie commune sans
rattachement.

**La 162** (`CRM-128` T2, décision 829) — *appliquée le 2026-11-03 avec l'image `mcp` et la webapp de `CRM-128`,
décision 834.* Les mails préparés du connecteur, et le refus par la base de tout envoi direct sous son jeton (INC-341).

*Avant elle* — **aucune migration en attente depuis le soir du 2026-11-03** : la 161 a été appliquée par la seconde fenêtre du jour
(révision `fbc71e59`, décision 828 ; §8), registre à **159** lignes. Avant elle, la fenêtre du 2026-11-03 (révision `e44d04aa`, décision 827) a
appliqué la 150 à la 160, avec la webapp de `main`, les images `mcp` et `mail-sync` et le service `functions`.
*Historique de l'attente* — les paragraphes qui suivent, jusqu'à la 150, décrivent ce lot tel qu'il attendait.

**Sans migration** (`CRM-112` T3.c) — *livrée le 2026-11-03, décision 834* : la webapp de `main` — le bloc « Champs de l'affaire » de
la fiche, et le libellé d'un champ commun dans le bandeau de refus du board. Elle s'appuie sur les tables de la `0152`,
déjà en production.

**Sans migration, avec la prochaine livraison** (`CRM-111` T7, T8, T9) : la webapp de `main` (la fiche au rattachement de
l'adresse, le bloc « Rattachements », la pastille « aussi rattachée à ») et l'**image `mcp` reconstruite** (les outils des
rattachements, §9.2 quindecies de `docs/SPEC-mcp.md`). Le seed ne se joue jamais en production. Vérification : un
assistant connecté voit `crm_card_attach` dès que « Affaires ▸ Ajouter » lui est ouvert.

**La 158, après la 157** (`CRM-111` T6.2 ; sa ligne au §3.2). Le rendu d'un modèle prend le rattachement désigné ;
une relance rend avec celui de son inscription. Aucune table ni donnée ; avec la webapp de `main`. Appliquée en
développement le 2026-11-03.

**La 160, après la 159** (`CRM-112` T2.d.2, décision 825 ; sa ligne au §3.2). L'assistant peut exiger un champ commun
existant. **Dans la même fenêtre que le service `functions`** de `main`, dont la fonction `ia` envoie les champs communs
au modèle. Aucune table ni donnée. Appliquée en développement le 2026-11-03. **Avec la webapp de `main`** (T2.d.3) : sans
elle, une correction à la main d'une suggestion effacerait les exigences de champ commun que l'assistant a proposées.

**La 159, après la 158** (`CRM-112` T2.d.0 ; sa ligne au §3.2). Elle corrige la 157 : sans elle, accepter une
suggestion de l'assistant retirerait les champs communs exigés. **Toujours dans la même fenêtre que la 157.** Appliquée en
développement le 2026-11-03.

**La 157, après la 156** (`CRM-112` T2.c.1 ; sa ligne au §3.2). Les versions, la restauration et la copie d'un
workflow portent les champs communs exigés, et le journal d'audit les inscrit. Aucune table ni donnée, aucune image ni
webapp. Appliquée en développement le 2026-11-03.

**La 156, après la 155** (`CRM-112` T2.b ; sa ligne au §3.2). `move_card` refuse aussi un déplacement quand un champ
commun exigé par la transition manque à l'affaire. Aucune table ni donnée ; tant qu'aucune exigence n'est posée, rien ne
change. Appliquée en développement le 2026-11-03.

**La 155, après la 154** (`CRM-112` T2.a, décision 819 ; sa ligne au §3.2). Une table neuve,
`workflow_transition_required_common_fields`, et le refus d'archiver un champ commun exigé. Aucune donnée existante ne
change, et aucune image ni webapp n'en dépend. Appliquée en développement le 2026-11-03.

**La 152, après la 151** (`CRM-112` T1, décisions 664 et 665 ; sa ligne au §3.2). Deux tables neuves,
`card_common_fields` et `card_common_field_values`, leurs politiques et leurs privilèges, et la validation par type
factorisée dans `app.validate_field_value`, que `app.valider_valeur_champ` appelle désormais sans changer de signature.
**Aucune donnée existante ne change ; aucune image ni webapp n'en dépend** : aucun écran ne lit encore ces tables (T3).
Appliquée en développement le 2026-11-02.

**La 151, après la 150** (`CRM-127` T2 et T3, décision 816 ; sa ligne au §3.2). Deux fonctions, aucune table ni donnée :
la relève date `last_sync_at` (INC-340), et la base décide du droit de tester une connexion. **Dans la même fenêtre que
l'image `mail-sync` de `main` et le service `functions`, jamais séparément** : l'image de `main` appelle
`mail_inbound_account_record_sync` à chaque relève, et sans la 151 **chaque relève échouerait**. Le service `functions`
reçoit `MAIL_SYNC_URL` (posée par `docker-compose.yml`) et `MAIL_SYNC_INTERNAL_TOKEN` (la variable déjà fournie à
`mail-sync`, rien à ajouter au `.env`). Le bouton « Tester la connexion » des écrans (T4) n'est pas encore livré : la
fonction edge n'est appelée par aucun écran. Appliquée en développement le 2026-11-02.

**La 154 aussi** (`CRM-111` T6.1 ; sa ligne au §3.2), **après la 153**, **avec l'image `mail-sync` reconstruite** : le
dossier IMAP d'une affaire devient `CRM/Affaires/<titre> (<identifiant court>)`, et la première relève déplace les
dossiers existants. Appliquée en développement le 2026-11-03, prouvée sur le vrai serveur IMAP (`e2e/mail/dossiers.spec.ts`).

**La 153 aussi** (`CRM-111` T5.1 ; sa ligne au §3.2), **après la 150 et la 152** : `rentabilite_affaires` rend une ligne
par rattachement × devise, avec `shared` ; avec la webapp et l'image `mcp` de `main`. Appliquée en développement le
2026-11-03.

**Une migration en attente : la 150** (`CRM-111` T4.1, décision 814 ; sa ligne au §3.2), **après la 149**. Quatre
fonctions réécrites, aucune table ni donnée : la recherche nomme les channels lisibles d'une affaire, `temps_valorise`
est recréée avec la colonne `shared`, la rentabilité compte une saisie partagée une fois, la relance des affaires figées
désigne le rattachement figé. **Avec la webapp et l'image `mcp` de `main`, dans la même fenêtre** : elles lisent `shared`
et ne comptent une saisie partagée qu'une fois ; tant qu'aucune affaire n'a plus d'un rattachement, rien ne change à
l'écran. Appliquée en développement le 2026-11-02.

*Avant elle* — **aucune migration en attente du 2026-11-02 jusqu'à la 150** : la fenêtre du 2026-11-02 (révision `9e64cb73`, décisions 815 et 817) a appliqué la 144, la 145, la 148 et la 149 ; le registre de production compte **147** lignes (§1). *Historique de l'attente* — **la 149, dans ce lot** (INC-335, décisions 805 et 817 ; sa ligne au §3.2, ses gestes au §2.26, dont le geste
préalable des administrateurs), **après la 148**. Elle redéfinit `queue_outbound_email` et `armer_sequence_relance` (l'identité de service ne s'emprunte plus) et
ferme les cadences armées avec elle. Appliquée en développement le 2026-11-02.

**La 148, dans ce lot** (`CRM-111` T3 — rattacher et retirer ; sa ligne au §3.2), **après la 134**. Elle ajoute deux fonctions
et retire l'index d'un rattachement par affaire ; aucune donnée ne change. Seul le connecteur MCP (`CRM-111` T9) et la
fiche (T7) les emploieront : livrée seule, elle n'est appelée par rien. Appliquée en développement le 2026-11-01. **Les numéros 146 et 147 ne sont pas employés** : le contrôle d'ordre du registre (`docs/DAT.md` §3.2 bis) refuserait un fichier inscrit après la 148 qui la précède ; les sessions qui les visaient prennent le premier numéro libre au-delà.

**La 144, dans ce lot, avec la 145** (`CRM-123` T2 ; `CRM-125` T2 pour la 145, décision 804 ; sa ligne au §3.2, ses gestes au §2.29). Une colonne
de `workspaces` à `'c-'` par défaut, des fonctions réécrites, aucune donnée existante changée ; la webapp de `main` porte
le réglage et la régénération. Appliquée en développement le 2026-11-01.

*Avant elle* — **aucune migration en attente depuis le 2026-11-01** : la 143 est appliquée (§8, « 2026-11-01 — migration 143 ») ; le
registre de production compte **143** lignes. *Historique de l'attente* — **une migration en attente : la 143** (`CRM-120` T2 ; sa ligne au §3.2). Les refus « introuvable » rendent 404
(409 pour `outbox_not_reschedulable`) ; aucune donnée, aucune image ni webapp obligatoire — les clients lisent le même
corps. Appliquée en développement le 2026-11-01. **Vérification après la fenêtre** : un `POST /rest/v1/rpc/record_attachment_text`
à la clé de service, pour une pièce inconnue, rend `404` et `{"code":"P0002",…,"message":"attachment_not_found"}`
(`mcp_compte` ne convient pas : sa garde de superadministrateur passe avant et rend `403` à la clé de service).

*Avant elle* — **aucune migration en attente depuis le 2026-11-01** : la 142 est appliquée (§8, « 2026-11-01 — migration 142 ») ; le
registre de production compte **142** lignes. *Historique de l'attente* — **une migration en attente : la 142** (INC-326, décision 795 ; sa ligne au §3.2). Un déclencheur sur
`mail_attachments` et le rattrapage des pièces sans affaire d'un message classé ; aucune image, aucune webapp, aucune
variable. Appliquée en développement le 2026-11-01. **Vérification après la fenêtre** : `select count(*) from
public.mail_attachments a join public.mail_messages m on m.id = a.message_id where a.card_id is distinct from m.card_id`
rend `0`.

*Avant elle* — **aucune migration en attente depuis le 2026-11-01** : la fenêtre décrite au §8 (« 2026-11-01 — migrations 106 à
141 ») les a appliquées ; le registre de production compte **141** lignes. *Historique de l'attente, conservé pour ses
gestes et ses vérifications* :

**Un seul lot, de la 106 à la 141** (décision 786, 2026-10-31 ; **étendu à la 141 par la décision 792**, 2026-11-01 — la
fenêtre est ordonnée ce jour-là) : une seule fenêtre (§3.1) applique les migrations `0106` à
`0141`, avec la webapp de `main` et les images `mcp` et `mail-sync` reconstruites, ainsi que la fonction edge `webhooks` et le
redémarrage de `functions` (ligne 140 du §3.2). La condition de la décision 783 — la fin de `CRM-117` — est **remplie le
2026-10-31** : l'unité est `[P]`, sa campagne finale (T5) close ; l'instantané de la machine virtuelle du
2026-10-31 au matin en est le retour arrière, à condition que la production soit restée inchangée (révision servie et
registre des migrations relus en lecture seule le jour de la fenêtre). La condition posée sur `CRM-073` T3 — close avant
la fenêtre — est remplie. **Une seule session livre** (décision 790) : elle ouvre la fenêtre et y
fait aussi `CRM-117` T6 (les deux migrations du manuel, `scripts/manuel/publier.sh`, la webapp), décrits ci-dessous (« Les
126 et 127 aussi »).

**La 138 aussi** (`CRM-071` T6 — l'import des affaires ; sa ligne au §3.2), **après la 137**. Cinq fonctions et le
déclencheur de création redéfini, sans donnée existante touchée ; la webapp de `main` porte « Importer un fichier » dans
la vue liste et « Affaire créée par import » au fil. Appliquée en développement le 2026-10-30.

**La 137 aussi** (`CRM-071` T5 — l'import du carnet ; sa ligne au §3.2), **après la 136**. Deux fonctions et deux
contraintes du journal réécrites, sans donnée existante touchée ; la webapp de `main` porte « Importer un fichier ».
Appliquée en développement le 2026-10-30.

**La 136 aussi** (`CRM-071` T4 — l'export CSV ; sa ligne au §3.2), **après la 135**. Trois fonctions et une contrainte
du journal réécrite, sans donnée existante touchée ; la webapp de `main` porte les deux commandes. Appliquée en
développement le 2026-10-30.

**La 135 aussi** (`CRM-071` T1 — les vues sauvegardées ; sa ligne au §3.2), **après la 134**. Une table neuve, sans
donnée existante touchée ; aucun service à redéployer pour elle seule. Appliquée en développement le 2026-10-30. **`CRM-071` T3**
ajoute au connecteur `crm_view_list` et l'argument `view` de `crm_card_list` : l'**image `mcp`** est à reconstruire
explicitement (§4), après la 135 ; vérifier ensuite que `crm_view_list` paraît pour un compte qui a « Affaires ▸
Consulter ».

**La 134 aussi** (`CRM-111` T2.4.5 — le retrait : les colonnes de rattachement quittent `cards` ; sa ligne au §3.2),
**après la 133, et après les 108 à 124 de `CRM-111`**. **Sauvegarde préalable exigée** : la migration supprime treize
colonnes de `cards`, dont les valeurs vivent déjà dans `card_placements` depuis la 108. **Avec la webapp, l'image `mcp` et
l'image `mail-sync` de `main`**, qui lisent les rattachements depuis T2.4.1 et T2.4.2 et créent une affaire par
`creer_affaire` : une image antérieure lirait des colonnes absentes, et chacune de ses lectures d'affaire rendrait
`400`. **Vérification après la fenêtre** : le board d'un channel, la fiche d'une affaire, « Nouvelle affaire » et
`crm_card_list` rendent ce qu'ils rendaient ; une affaire créée paraît dans son channel, à l'étape initiale, avec son
événement « Affaire créée ». Appliquée en développement le 2026-10-28.

**La 133 aussi** (`CRM-069` T4 — le récapitulatif quotidien ; sa ligne au §3.2), **après la 132**, avec l'image
`mail-sync` de `main` et sa variable `SITE_URL` (l'adresse publique de la webapp, la même que celle des autres services ;
Compose la passe désormais à `mail-sync`). Sans identité de service dans un espace, aucun digest n'y part, et
`digest_runs` l'inscrit. Appliquée en développement le 2026-10-28. **`CRM-069` T6 (INC-321)**, sans migration : la même
image `mail-sync` de `main` pose `Auto-Submitted` sur le digest et écarte, à la relève, un courriel automatique de
l'identité de service — à livrer avec la 133, sinon le digest d'une personne qui synchronise sa boîte revient dans le CRM.

**La 132 aussi** (`CRM-069` T1 — les étiquettes ; sa ligne au §3.2), **après la 131**. Seule, elle n'est lue par rien :
ses écrans arrivent avec `CRM-069` T2. Aucune donnée ne change. Appliquée en développement le 2026-10-28.

**La 131 aussi** (`CRM-068` T4a — les modèles d'affaires ; sa ligne au §3.2), **après la 130**. **Avec la webapp de
`main`**, qui l'emploie depuis T4b1 et T4b2 : Réglages ▸ Modèles d'affaires, le choix d'un modèle dans « Nouvelle
affaire » et « Enregistrer comme modèle ». Sans elle, ces écrans échouent en lecture. **L'image `mcp` de `CRM-068` T5**
(`crm_card_checklist_list`, `crm_card_checklist_set`, `docs/SPEC-mcp.md` §9.2 *duodecies*) n'a pas de migration
propre ; elle s'appuie sur les tables de checklist (125, 128) et se livre avec elles. **Vérification après la
fenêtre** : un point coché par le connecteur paraît coché sur la fiche, au nom de la personne. Appliquée en développement
le 2026-10-27.

**La 130 aussi** (`CRM-118` T1.b — le workflow par défaut en une transaction, la garde d'archivage ; sa ligne au §3.2),
**après la 129**. Elle ajoute une fonction et un déclencheur ; aucune donnée ne change. **À livrer avec la webapp de
`CRM-118` T1.b** (l'en-tête du workflow et ses refus nommés) ; sans elle, un archivage refusé s'afficherait en refus
inconnu. **L'image `mcp` de `CRM-118` T2.e** (`crm_workflow_update`, `crm_workflow_archive`, `crm_workflow_copy_to_track`,
`crm_channel_workflow_change`) **s'appuie aussi sur elle** : la livrer après la 130, jamais avant — sans elle,
`make_default` rend un refus inconnu. Appliquée en développement le 2026-10-27.

**La 129 aussi** (`CRM-118` T2.a — la famille `workflows` du connecteur MCP ; sa ligne au §3.2), **après la 128**. Elle
ne change que les quatre listes fermées des familles ; aucune table ni donnée. **À livrer avec l'image `mcp` qui porte les
outils de la famille et la webapp dont l'onglet « Connecteur MCP » montre sa ligne** — seule, elle rend une case que rien
n'emploie. Appliquée en développement le 2026-10-26.

**Les 126 et 127 aussi** (`CRM-117` — le bucket privé `manual` et sa seule politique, de lecture pour
`authenticated` ; leurs lignes au §3.2), **après la 125 et avant la 128**, dans cet ordre (le runner refuse un fichier
non inscrit qui précède le dernier inscrit, §3.1). **Après la fenêtre, publier le manuel** : `scripts/manuel/publier.sh
--spark` dans la cellule — sans quoi l'aide de la webapp rend « Le manuel n'a pas pu être chargé ». Aucune donnée ne
change. `CRM-117` est **terminée en développement** (`[P]` le 2026-10-31) : le manuel est réécrit pour ses lecteurs,
34 chapitres et 483 images (479 à la clôture de `CRM-117`, quatre de plus au chapitre 12 par `CRM-074` T3). **Gestes de la fenêtre** : (1) les 126 et 127 à leur rang ; (2) la webapp de `main`, qui porte
l'icône « Aide » et les pages `/aide` ; (3) `scripts/manuel/publier.sh --spark`, qui doit dire « Manuel publié : 518
fichier(s) déposé(s) » — 34 chapitres, le sommaire, 483 images ; le script s'exécute dans la cellule depuis INC-327 — et, rejoué, ne rien retirer (« 0 objet(s) retiré(s) »).
**Vérification** : connecté, l'icône « Aide » d'un écran ouvre son panneau et mène au chapitre de cet écran ; `/aide`
montre le sommaire, un chapitre ses images ; déconnecté, `/aide` mène à la connexion. **Retrait** : celui des lignes 126
et 127 du §3.2 ; la webapp précédente n'a pas d'aide et n'en lit rien.

**La 116 aussi** (`CRM-116` — la couleur d'un channel ; sa ligne au §3.2), **après la 115 de `CRM-072`, jamais avant** :
le runner refuse un fichier non inscrit qui précède le dernier inscrit (§3.1), si bien qu'une 116 livrée avant la 115
rendrait celle-ci inapplicable. **Avec la webapp de `main`**, qui lit et écrit `channels.color` ; l'image `mcp` n'a pas à
être reconstruite (pas de connecteur, décision 729). Aucune donnée ne change : les channels existants prennent `neutral`.

**La 115 aussi** (`CRM-072` T1 — le journal d'audit en base ; sa ligne au §3.2), après la 114. Elle n'exige **aucune
webapp ni image** nouvelle : elle ajoute une table, des déclencheurs et une tâche pg_cron, et ne change aucune signature.
**Après la fenêtre, recharger le cache de PostgREST et constater une connexion** (sa ligne au §3.2, décision 727).

**La 113 aussi** (`CRM-066` tranche 4 — les deux scores de santé d'une affaire, deux colonnes calculées ; sa ligne au
§3.2), après la 112, **avec la webapp et l'image `mcp` de `main`** (le board, la fiche et `crm_card_get` /
`crm_card_list` demandent `health_momentum` et `health_commercial`). Aucune donnée ne change.

**La 118 aussi** (`CRM-072` T3 — le volet RGPD d'un contact ; sa ligne au §3.2), après la 117, **avec la webapp de
`main`** (la fiche d'un contact demande `anonymized_at`). Aucune donnée existante ne change.

**La 124 aussi** (`CRM-111` T2.4.3 — le seed écrit les rattachements par la clé de service ; sa ligne au §3.2), après la 122. Privilèges seulement ; aucun écran ni image n'en dépend.

**`CRM-111` T2.4.1 et T2.4.2 — aucune migration, trois images** : la webapp, l'image `mcp` et l'image `mail-sync` de
`main` lisent les rattachements (`card_placements`) au lieu des colonnes de rattachement de `cards`. Elles exigent la 108
et la 109 appliquées (la table et ses lectures) ; elles se livrent ensemble, après elles. **Vérification** : le board
d'un channel, `crm_card_list` et le classement d'un mail dans le dossier d'une affaire rendent ce qu'ils rendaient.

**La 122 aussi** (`CRM-111` T2.3.7 — les remappages portent sur les rattachements ; sa ligne au §3.2), après la 121. Aucun écran ni le connecteur n'appellent `change_channel_workflow` ; la webapp n'est pas concernée. **La 121 aussi** (`CRM-111` T2.3.6 — les valeurs de bloc appartiennent au rattachement ; sa ligne au §3.2), après la 120, **avec la webapp et l'image `mcp` de `main`** (la saisie et `crm_card_update` écrivent sur la clé `(placement_id, field_id)` ; une webapp d'avant rendrait `42P10` à chaque saisie). **La 119 aussi** (`CRM-111` T2.3.5 — armer une cadence sur un rattachement ; sa ligne au §3.2), après la 118, **avec la webapp de `main`** (le bloc d'armement de la fiche envoie le rattachement). **La 117 aussi** (`CRM-111` T2.3.4 — changer de channel un rattachement ; sa ligne au §3.2), après la 116, **avec l'image `mcp` de `main`** (`crm_card_move_to_channel` désigne le rattachement) ; la webapp n'appelle pas ce geste. **La 114 aussi** (`CRM-111` T2.3.3 — faire avancer un rattachement ; sa ligne au §3.2), après la 113, **avec la webapp et l'image `mcp` de `main`**. **La 112 aussi** (`CRM-111` T2.3.2 — les colonnes ouvertes s'écrivent sur le rattachement ; sa ligne au §3.2), après la 111, **avec la webapp et l'image `mcp` de `main`**. **La 111 aussi** (`CRM-111` T2.3.1 — le sommeil d'un rattachement ; sa ligne au §3.2), après la 110, **avec la webapp et l'image `mcp` de `main`** : leurs appels passent au rattachement. **La 110 aussi** (`CRM-111` T2.3.0 — la fondation des écritures par rattachement ; sa ligne au §3.2), après la 109. **La 109 est en attente aussi** (`CRM-111` T2.2 — les lectures passent aux rattachements, sans rien de visible ; sa ligne au §3.2), après la 108 dont elle dépend. **La 108 est en attente** (`CRM-111` T2.1 — la table des rattachements et la reprise, sans rien de visible ; sa ligne au §3.2). **Elle ne part jamais avant la 106 et la 107 de `CRM-058`**, réservées avant elle : le runner refuse un fichier absent du registre qui précède le dernier inscrit (§3.1), si bien qu'une 108 livrée seule rendrait la 106 et la 107 inapplicables. La livrer avec elles, ou après elles.

**Trois migrations en attente au total : la 106, la 107, puis la 108.** **La 106 puis la 107, à livrer ensemble et dans cet ordre** (`CRM-058` tranche 2 — copie
cachée et pièces jointes à l'envoi ; leurs lignes au §3.2). Elles se livrent avec la webapp de `main`, l'**image
`mail-sync` reconstruite** (le worker joint les pièces et écrit l'enveloppe de la copie cachée) et l'**image `mcp`
reconstruite** (`bcc`). La 107 s'exécute sous `supabase_admin`, comme la 29 : le runner le lit dans son en-tête.

*Avant elles* — **aucune migration en attente depuis le 2026-10-26** : la fenêtre décrite au §8 (« 2026-10-26 — migrations 102 à 105 ») a
appliqué les quatre migrations ci-dessous, le registre de production compte **105** lignes. *Historique de l'attente* —
**quatre migrations en attente, de la 102 à la 105, à livrer par une même fenêtre** (décision 718 : le responsable lève
pour cette fenêtre la réserve de la décision 679 sur la 102 et la 103). **La 105** (`CRM-057` tranche 2 — lu / non lu dans
l'inbox : une table, deux fonctions de marquage, une colonne calculée, `inbox_arborescence` recréée avec `unread_count` ;
sa ligne au §3.2) se livre avec la webapp et l'image `mcp` de `main`, qui lisent `is_read` et `unread_count`. **La 102 puis la 103, à livrer ensemble et dans cet ordre, et la 104** (`CRM-013`, INC-238 — la date de naissance d'une ligne de coût et de recette fermée à l'appelant ordinaire ; privilèges seulement, indépendante des deux autres, sa ligne au §3.2). Pour la 102 et la 103 : (`CRM-113` T1 — le générateur de workflow connaît les champs natifs de l'affaire et le catalogue ; `CRM-113` T5 — tout en anglais, la casse ignorée, décision 679 ; leurs lignes au §3.2). Elles ne touchent aucune table : elles n'exigent pas d'instantané au-delà de celui de la procédure nominale (§3.1), et elles se livrent avec la fonction `ia` et la webapp de `CRM-113` (T2, T3, T5). **Le responsable s'en charge** (décision 679). Avant elle, la **101** (`CRM-114` T1 — la famille `organizations` du connecteur ; sa ligne de retrait au §3.2) a été appliquée le 2026-10-24 après l'instantané confirmé par le responsable (§8). La troisième fenêtre du 2026-10-23 (§8) a appliqué la **100** (`CRM-067` T1 — les activités d'une affaire et leurs participants ; sa ligne de retrait au §3.2) ; la seconde, la **99** (`CRM-109` T3). Avant elles, les migrations **91 à 98** (`CRM-093`, `CRM-101` T6, `CRM-103`, `CRM-108`, `CRM-070`, `CRM-109`), appliquées le 2026-10-23 par une même fenêtre après l'instantané confirmé par le responsable ; leurs lignes de retrait sont au §3.2. Avant elles, les migrations **89** (`CRM-101`) et **90**
(`CRM-102`), décision 627, appliquées le 2026-10-21 par une même fenêtre après l'instantané (§2.13, §2.14, §8) ; leurs
lignes de retrait sont au §3.2. Avant elles, la migration **88**
(`CRM-099`, décision 622), appliquée le 2026-10-11 par une fenêtre avec instantané (§2.12, §8) ; avant elle, la **87**
(`CRM-098`, décision 621), appliquée le 2026-10-11 par une fenêtre avec instantané (§2.11, §8) — son retrait est sa
ligne du §3.2 ; avant elle, la **86**
(`CRM-097` T3, décision 620), appliquée avec les 83 à 85 le 2026-10-03 par une fenêtre avec instantané (§2.9, §8) ;
la 82 (`CRM-096`) l'avait été le 2026-10-01, la 81 (`CRM-095`) le 2026-09-29 (§2.8), la 80 (`CRM-094`) le 2026-09-28
(§2.7), les six migrations de `CRM-092` (74 à 79) le 2026-09-24 par la reprise (§2.5). **Le registre de production
fait foi** : la prochaine fenêtre n'appliquera que les fichiers qui n'y sont pas.

**`CRM-096`, le registre des migrations** (décision 616, `docs/DAT.md` §3.2 bis) : livré le 2026-10-01.
Sa fenêtre était une **adoption** — tout le répertoire rejoué une dernière fois, puis les 82 fichiers
inscrits. Les fenêtres suivantes n'appliquent plus que les fichiers absents du registre (§3.1) — mesuré le
2026-10-03 : « 4 fichier(s) appliqué(s) avec succès », les 83 à 86 et elles seules.

### 3.1 Procédure nominale — la fenêtre de maintenance (`CRM-087`, livrée)

**Depuis `CRM-096` (décision 616), le `migrations-runner` tient un registre**, `app.migrations_appliquees`
(`docs/DAT.md` §3.2 bis). Il applique en ordre lexicographique les **seuls fichiers absents** du registre,
chacun dans une transaction avec son inscription, en s'arrêtant à la première erreur. Avant d'appliquer
quoi que ce soit, il **refuse** — code non nul, rien d'appliqué — un fichier inscrit modifié ou absent, et
un fichier non inscrit qui précède le dernier inscrit : la base porte alors autre chose que ce que le dépôt
livré décrit, et la fenêtre s'arrête là (§6). Une base **sans registre ou au registre vide** est adoptée :
tout le répertoire est rejoué, comme avant `CRM-096`, puis inscrit d'un seul geste — c'est le cas de la
**première fenêtre qui livre `CRM-096`** (T4). Il n'y a rien à choisir, rien à extraire d'un tableau, rien
à ordonner à la main.

*Une livraison sans `--migrate` dépose le nouveau runner dans la cellule sans l'exécuter : hors fenêtre,
`APPLY_MIGRATIONS=false` l'arrête avant toute lecture de la base. Rien ne change donc avant la fenêtre.*

La contrepartie est que la migration est une **fenêtre de maintenance**, dans cet ordre :

1. **Annoncer la fenêtre et fermer l'accès utilisateur.** Ce qui sera écrit pendant la fenêtre sera
   perdu si l'on doit reprendre — voir §6.
2. **Dérouler les contrôles de données préalables énoncés sous le tableau du §3.2** — notamment le
   `NOT NULL` de la migration 8 et la restriction d'accès de la migration 10. Ils ne peuvent plus
   être intercalés entre deux fichiers : le runner applique tout d'une traite.
3. **Prendre l'instantané de la machine virtuelle**, et vérifier qu'il est complet. C'est le seul
   filet de la fenêtre.
4. **Appliquer** : `./runProd.sh --migrate`. Le script exige la confirmation que l'instantané est
   pris, surcharge `APPLY_MIGRATIONS` **pour cette seule invocation** — le fichier `.env` conserve
   `false` et n'est jamais réécrit —, force la recréation du conteneur de migrations, et recharge le
   cache de schéma de PostgREST après un passage réussi.
5. **Vérifier** : §5 de ce document, intégralement.
6. **Rouvrir l'accès**, ou reprendre par l'instantané (§6).

Un `./runProd.sh` sans `--migrate` **n'applique rien** : `APPLY_MIGRATIONS=false` reste l'invariant
du fichier d'environnement de production, et la garde qui l'exige est conservée. Un redémarrage
d'hôte ou le redéploiement d'un service unique ne migrent jamais.

**Le premier déploiement ne suit pas cette procédure, et c'est mesuré** (`docs/JOURNAL.md`,
décision 570). Sur une base vierge, la pile entière ne démarre pas — PostgREST attend le schéma
`app` de la migration 1 —, si bien que « démarrer, puis `--migrate` » échoue à sa première étape. Le
premier déploiement est `./runProd.sh [--spark] --migrate --premier-deploiement` : il démarre les
seules dépendances du runner, **mesure** que le schéma `public` ne porte aucune table — mesure qui
remplace la confirmation d'instantané, sans objet sur une base vide —, migre, recrée PostgREST et
démarre tout. Sur une base peuplée, il refuse et renvoie ici.

### 3.2 Le tableau ci-dessous n'est plus une liste de gestes

Il conserve, pour chaque migration, son **objectif**, ses **dépendances** et son **annulation
chirurgicale**. Ces trois colonnes servent à juger le risque avant la fenêtre et à annuler une
migration précise quand la perte de la fenêtre est inacceptable. Elles ne décrivent plus la
procédure nominale, qui est le rejeu intégral du §3.1.

| Ordre | Fichier | Objectif | Dépendances | Retour arrière |
|---|---|---|---|---|
| 1 | `supabase/migrations/0001_identite_et_cloisonnement.sql` | Extension `pgcrypto`, schéma `app`, `profiles` et son trigger de création, `workspaces`, `workspace_members`, `track_members`, `channel_members`. RLS activée sans politique : refus par défaut. | Schéma `auth` créé par GoTrue : le service doit avoir démarré **avant** l'application. | `drop schema app cascade;` puis `drop table` des cinq tables et `drop trigger on_auth_user_created on auth.users`. Aucune donnée applicative n'est encore présente, donc aucune perte : ce retour arrière cessera d'être anodin dès la première mise en service. |
| 2 | `supabase/migrations/0002_fonctions_autorisation.sql` | Fonctions d'autorisation `app.resolve_access`, `app.workspace_role`, `app.is_workspace_member`, `app.is_workspace_admin`, et leurs privilèges d'exécution. **Aucune politique RLS** : le refus par défaut reste inchangé. | Migration 1 : le schéma `app` et la table `public.workspace_members` doivent exister. | `drop function` des quatre fonctions. Sans objet tant qu'aucune politique ne les appelle ; dès `CRM-012`, les retirer rendrait les politiques inopérantes et devra donc précéder ou suivre le retour arrière de celles-ci. |
| 3 | `supabase/migrations/0003_tracks.sql` | Table `public.tracks` (organisation de premier niveau), ses contraintes de valeur, le trigger d'attribution de `position`, ses **trois politiques RLS** — lecture par les membres du workspace, insertion et mise à jour par ses administrateurs — et la clé étrangère `track_members.track_id → tracks.id` qu'INC-010 avait différée. | Migrations 1 et 2 : `public.workspaces`, `public.track_members` et les fonctions `app.is_workspace_member` / `app.is_workspace_admin` doivent exister. | `drop table public.tracks cascade;` — la cascade retire la clé étrangère de `track_members` **et détruit tous les tracks**. Dès la première mise en service, ce retour arrière est destructif : il exige une sauvegarde préalable de `public.tracks`. |
| 4 | `supabase/migrations/0004_channels.sql` | Table `public.channels` (organisation de second niveau), l'unicité du slug **par track**, le trigger d'attribution de `position` dans la portée du track, ses **trois politiques RLS**, la contrainte d'unicité `tracks (id, workspace_id)` et la **clé étrangère composite** `channels (track_id, workspace_id) → tracks (id, workspace_id)` qui garantit que le `workspace_id` dénormalisé ne peut pas mentir à la RLS, ainsi que la clé étrangère `channel_members.channel_id → channels.id` qu'INC-010 avait différée. | Migrations 1 à 3 : `public.workspaces`, `public.tracks`, `public.channel_members` et les fonctions `app.is_workspace_member` / `app.is_workspace_admin` doivent exister. | `drop table public.channels cascade;` puis `alter table public.tracks drop constraint tracks_id_workspace_id_key;` — la cascade retire la clé étrangère de `channel_members` **et détruit tous les channels**. Dès la première mise en service, ce retour arrière est destructif : il exige une sauvegarde préalable de `public.channels`. |
| 5 | `supabase/migrations/0005_workflow_nodes_catalog.sql` | Table `public.workflow_nodes_catalog` (vocabulaire des états d'une card), l'unicité de la clé **par workspace**, ses contraintes de valeur — forme de la clé, libellé non blanc, `kind`, jeton de couleur, bornes de la probabilité, seuil de relance strictement positif —, le trigger d'attribution de `position` dans la portée du workspace, l'index partiel du catalogue actif et ses **trois politiques RLS** : lecture par les membres du workspace, insertion et mise à jour par ses administrateurs. **Aucune suppression n'est exposée.** | Migrations 1 et 2 : `public.workspaces` et les fonctions `app.is_workspace_member` / `app.is_workspace_admin` doivent exister. Aucune dépendance envers `tracks` ni `channels` : le catalogue n'a pas de parent intermédiaire. | `drop table public.workflow_nodes_catalog cascade;` — **destructif dès la première mise en service** : il détruit le vocabulaire du workspace, et avec lui toute comparabilité analytique historique. Il exige une sauvegarde préalable. À partir de `CRM-031`, la cascade emportera aussi les `workflow_steps` qui référencent ces nœuds, donc les workflows eux-mêmes : ce retour arrière devra alors être précédé de celui de la migration de `CRM-031`. |
| 6 | `supabase/migrations/0006_workflows.sql` | Tables `public.workflows`, `public.workflow_steps` et `public.workflow_transitions` (graphe des états d'une card), la cohérence de portée `scope` / `track_id`, l'unicité du workflow par défaut **par workspace**, l'unicité `(workflow, nœud)`, l'index unique partiel qui garantit **au plus une étape initiale**, les **clés étrangères composites** qui empêchent une transition de sortir de son workflow et une étape d'instancier le nœud d'un autre workspace, le trigger d'attribution de `position` dans la portée du workflow, **neuf politiques RLS**, et la clé étrangère `channels (workflow_id, workspace_id) → workflows (id, workspace_id)` qu'INC-029 avait différée. La suppression physique est exposée aux **étapes et transitions uniquement**, jamais aux workflows. | Migrations 1 à 5 : `public.workspaces`, `public.tracks`, `public.channels`, `public.workflow_nodes_catalog` et les fonctions `app.is_workspace_member` / `app.is_workspace_admin` doivent exister. | `alter table public.channels drop constraint channels_workflow_id_workspace_id_fkey;` puis `drop table public.workflow_transitions, public.workflow_steps, public.workflows cascade;` et enfin `alter table public.workflow_nodes_catalog drop constraint workflow_nodes_catalog_id_workspace_id_key;` — **destructif dès la première mise en service** : il détruit tous les workflows du workspace, donc les boards de tous les channels. Il exige une sauvegarde préalable. |
| 7 | `supabase/migrations/0007_copie_workflow.sql` | Fonction `public.copy_workflow_to_track(workflow_id, track_id, new_name)` — copie tracée d'un workflow global vers un track, arêtes remappées par le nœud — et vue `public.workflow_derivations`, qui porte le signal de divergence. Les **privilèges sont posés en nommant les rôles** : `revoke … from public` ne retire pas ce que les privilèges par défaut de l'image accordent nommément à `anon` (MESURÉ, `docs/JOURNAL.md` décision 80). La fonction n'est exécutable que par `authenticated` et `service_role` ; la vue est en lecture seule. | Migrations 1 à 6 : `public.tracks`, `public.workflows`, `public.workflow_steps`, `public.workflow_transitions` et les fonctions `app.is_workspace_member` / `app.is_workspace_admin` doivent exister. | `drop view public.workflow_derivations; drop function public.copy_workflow_to_track(uuid, uuid, text);` — **non destructif** : les copies déjà créées survivent, ce sont des workflows ordinaires. Seuls le geste de copie et le signal de divergence disparaissent. |
| 8 | `supabase/migrations/0008_coherence_workflow_channel.sql` | **Deux** triggers de cohérence workflow ↔ channel — `channels_verifier_workflow` (`BEFORE INSERT OR UPDATE OF workflow_id, track_id, workspace_id`) et `workflows_verifier_portee_occupee` (`BEFORE UPDATE OF scope, track_id`) — et la contrainte **`NOT NULL`** sur `channels.workflow_id` qu'INC-029 laissait due depuis `CRM-021`. Le second trigger n'était demandé par aucune spécification : la mesure a établi que **deux** des quatre écritures capables de casser la cohérence passent par `workflows` et non par `channels` (INC-040, `docs/JOURNAL.md` décision 89). | Migrations 1 à 6 : `public.channels`, `public.workflows` et `public.tracks` doivent exister. **Et une condition de données**, ci-dessous. | `drop trigger channels_verifier_workflow on public.channels; drop trigger workflows_verifier_portee_occupee on public.workflows; alter table public.channels alter column workflow_id drop not null; drop function app.channels_verifier_workflow(); drop function app.workflows_verifier_portee_occupee();` — **non destructif** : aucune donnée n'est perdue, seules les gardes disparaissent. Les rattachements incohérents créés après le retour arrière ne seront pas détectés. |

| 9 | `supabase/migrations/0009_champs_formulaire.sql` | Les deux tables du form composer : `public.form_fields` (champs d'un workflow, quinze types, options exigées pour `select`, `multiselect` et `money`, unicité **totale** de la clé par workflow, trigger d'attribution de `position`) et `public.form_field_rules` (visibilité d'un champ à une étape, clé primaire `(field_id, step_id)`, **trois clés étrangères composites** qui rendent structurellement impossible une règle croisant deux workflows). Six politiques RLS, privilèges explicites, et **aucun** privilège `DELETE` sur les champs — l'archivage tient lieu de suppression (`docs/JOURNAL.md` décisions 94 à 98). | Migrations 1 à 6 : `public.workflows` et `public.workflow_steps` doivent exister. **Aucune condition de données** : les deux tables sont créées vides. | `drop table public.form_field_rules; drop table public.form_fields; drop function app.form_fields_attribuer_position();` — **destructif au sens strict** : les définitions de formulaires et leurs règles sont perdues. Aucune autre table n'en dépend aujourd'hui, `card_field_values` n'étant pas livrée (`CRM-036`). |
| 10 | `supabase/migrations/0010_droits_fins.sql` | Les droits fins deviennent **opposables** : cinq fonctions `SECURITY DEFINER` (`app.can_read_track`, `app.can_read_channel`, `app.can_write_channel`, plus `app.track_workspace` et `app.channel_workspace`) et deux fonctions de résolution employées par les politiques (`app.resolve_track_access`, `app.resolve_channel_access`). Les politiques de **lecture** de `public.tracks` et de `public.channels` sont **redéfinies** pour appliquer les droits fins ; `public.track_members` et `public.channel_members` reçoivent leurs quatre politiques chacune — lecture par l'administrateur et par l'intéressé, écriture et **suppression** par l'administrateur (`docs/SPEC-permissions-rls.md` §4.1). `app.can_read_card` reste différée : `cards` arrive à `CRM-040`. | Migrations 1 à 4 : `public.tracks`, `public.channels`, `public.track_members`, `public.channel_members` et les fonctions de la migration 2 doivent exister. **DÉPENDANCE D'ORDRE STRICTE** : cette migration redéfinit `tracks_lecture_membre` et `channels_lecture_membre`, créées par les migrations 3 et 4. Réappliquer 3 ou 4 **après** celle-ci ramène les politiques à leur version sans droits fins — toute réapplication partielle doit donc se terminer par la 10 (`docs/JOURNAL.md` décision 108). | `drop policy` des huit politiques de `track_members` et `channel_members`, puis réapplication des migrations 3 et 4 pour restaurer les politiques de lecture d'origine, puis `drop function` des sept fonctions. **Non destructif** : aucune donnée n'est perdue. **Effet immédiat et visible** : les droits fins cessent d'être appliqués, et tout membre du workspace retrouve l'accès à tous les tracks et channels — c'est un **élargissement** d'accès, à ne pas exécuter sans l'avoir voulu. |


**VÉRIFICATION OBLIGATOIRE AVANT D'APPLIQUER LA MIGRATION 8.** Elle pose `NOT NULL` sur
`channels.workflow_id`. Si une seule ligne de `public.channels` portait `workflow_id` nul,
l'`alter table` échouerait — et comme PostgREST attend la terminaison réussie du
`migrations-runner`, **la pile ne redémarrerait plus**. Le comportement est voulu : une base dont le
contrat de schéma n'est pas tenable doit le dire, plutôt que démarrer en laissant croire qu'il l'est.

Elle pose également deux triggers de cohérence. Ils ne valident **pas** les lignes existantes — un
trigger ne s'applique qu'aux écritures futures. Une base qui porterait déjà un rattachement
incohérent le conserverait sans être signalée : la seconde requête ci-dessous le détecte.

```sql
-- Les deux doivent rendre zéro ligne. Sinon, arbitrer AVANT d'appliquer la migration 8.
select id, slug, track_id from public.channels where workflow_id is null;

select c.id, c.slug, c.track_id, w.scope, w.track_id as track_du_workflow
  from public.channels c
  join public.workflows w on w.id = c.workflow_id
 where not (w.scope = 'global' or (w.scope = 'track' and w.track_id = c.track_id));
```

**Reprise possible si la première requête rend des lignes** : rattacher chaque channel au workflow
par défaut de son workspace, puis vérifier de nouveau. Aucune reprise automatique n'est écrite ici —
choisir le workflow d'un channel est une décision métier, non une valeur par défaut
(`docs/JOURNAL.md`, décision 91).

**AUCUNE VÉRIFICATION PRÉALABLE POUR LA MIGRATION 9**, et la raison est écrite plutôt que
supposée : elle ne crée que des tables neuves, ne modifie aucune table existante et ne pose aucune
contrainte sur des données déjà présentes. Une production qui l'applique voit apparaître deux tables
vides ; aucun formulaire n'existe tant qu'un administrateur n'en a pas défini.

**CE QUE LA MIGRATION 10 CHANGE POUR LES UTILISATEURS EXISTANTS, ET QU'IL FAUT MESURER AVANT.**
Elle **restreint** des accès, ce qu'aucune migration précédente n'avait fait. Toute ligne déjà
présente dans `public.track_members` ou `public.channel_members` portant `access = 'none'` ou
`access = 'viewer'` devient **opposable au moment de l'application**, sans autre signal. Avant
d'appliquer :

```sql
select 'track' as portee, tm.access, count(*)
  from public.track_members tm group by 1, 2
union all
select 'channel', cm.access, count(*)
  from public.channel_members cm group by 1, 2;
```

Un résultat vide signifie qu'aucun accès n'est modifié. Sinon, chaque ligne restrictive doit être
confirmée avec le responsable du workspace concerné : un droit fin posé « pour plus tard » à une
époque où il ne produisait aucun effet deviendrait actif sans que personne l'ait décidé.

| 11 | `supabase/migrations/0011_cards.sql` | Table `public.cards` — l'objet métier principal —, ses **trois clés étrangères composites** (cloisonnement, workflow du channel, étape du workflow), le trigger de génération de `email_local_part` (`c-<8 base32 Crockford>`, non devinable), le trigger d'attribution de `position` dans la portée `(channel, étape)`, la colonne générée `search_tsv` et **cinq index** dont l'unicité globale de l'adresse, **trois politiques RLS** appliquant les droits fins dès la première ligne, `app.can_read_card` (dernier point d'INC-013), et la **garde d'archivage d'un nœud occupé** du catalogue qu'INC-031 attendait depuis `CRM-030`. Ajoute au passage à `public.channels` deux unicités **redondantes** — `channels_id_workspace_id_key` et `channels_id_workflow_id_key` — sans lesquelles les clés composites sont refusées à la création. | Migrations 1 à 10 : `public.workspaces`, `public.profiles`, `public.channels`, `public.workflows`, `public.workflow_steps`, `public.workflow_nodes_catalog` et les fonctions `app.can_read_channel` / `app.can_write_channel` doivent exister. **CONSÉQUENCE À CONNAÎTRE AVANT D'APPLIQUER** : la clé `cards_channel_id_workflow_id_fkey` rend **refusé** tout changement de `channels.workflow_id` sur un channel qui porte au moins une card (`23503`). Règle non spécifiée, consignée en INC-046 — arbitrage attendu. Aucune ligne n'existe sur les bases du projet hors du seed. | `drop table public.cards cascade;` puis `drop function app.can_read_card(uuid), app.cards_generer_email_local_part(), app.cards_attribuer_position(), app.catalogue_refuser_archivage_noeud_occupe();` et `alter table public.channels drop constraint channels_id_workflow_id_key, drop constraint channels_id_workspace_id_key;` — **destructif dès la première mise en service** : il détruit toutes les affaires du workspace. Il exige une sauvegarde préalable. Retirer le trigger d'archivage rouvre en outre l'archivage d'un nœud occupé, ce qui ferait disparaître une colonne de board sous ses cards. |
| 12 | `supabase/migrations/0012_move_card.sql` | Fonction `public.move_card(card_id, to_step_id, comment)` — **garde centrale de transition**, seul chemin par lequel une card change d'étape. Rend `public.cards`, remet `entered_step_at` à `now()`, recalcule `position` en fin de colonne d'arrivée. `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué nommément à `public` et `anon`**, accordé à `authenticated` et `service_role`. **ET LA PROTECTION DE COLONNE QUI VA AVEC** : `revoke update on public.cards from authenticated`, suivi d'un `grant update (…)` énumérant treize colonnes. | Migration 11 : `public.cards`, `public.workflow_steps`, `public.workflow_transitions` et les fonctions `app.can_read_channel` / `app.can_write_channel` doivent exister. **CONSÉQUENCE À CONNAÎTRE AVANT D'APPLIQUER, et c'est un changement de contrat pour tout client existant** : `authenticated` perd l'`UPDATE` de **table** sur `cards`. Toute intégration qui écrivait `current_step_id`, `entered_step_at`, `workflow_id`, `channel_id`, `health_score` ou `workspace_id` par un `PATCH` direct recevra désormais `403`/`42501` et **doit passer par `move_card`**. Les treize colonnes énumérées restent ouvertes. `service_role` n'est pas touché : les scripts d'exploitation qui l'emploient sont inchangés. | `revoke update on public.cards from authenticated; grant update on public.cards to authenticated; drop function public.move_card(uuid, uuid, text);` — **rouvre la porte que cette migration ferme** : une card pourra de nouveau franchir une arête non déclarée par un simple `PATCH`. À n'exécuter que pour débloquer une intégration en production, et à refermer aussitôt. |
| 13 | `supabase/migrations/0013_valeurs_champs.sql` | Table `public.card_field_values` (réponses d'une card aux questions de son workflow), ses **trois clés étrangères composites**, la contrainte `UNIQUE (id, workflow_id)` ajoutée à `public.cards` — condition de la première, MESURÉ —, la **validation par type** de `value` par trigger `SECURITY DEFINER` (un `CHECK` ne peut porter aucune sous-requête, MESURÉ), `app.valeur_de_champ_est_vide`, `app.can_write_card`, deux index, trois politiques RLS, les privilèges explicites précédés d'un `revoke all` — sans lui, les privilèges par défaut de l'image laissent `DELETE` et `INSERT` à `anon` (`docs/JOURNAL.md` décision 134) —, et la **redéfinition de `public.move_card` avec sa SIXIÈME vérification**, `missing_required_fields`, dont le `DETAIL` porte la liste des clés manquantes. | Migrations 1 à 12 : `public.cards`, `public.form_fields`, `public.form_field_rules`, `public.workflows` et `public.profiles` doivent exister. **DÉPENDANCE D'ORDRE STRICTE** : cette migration **remplace** la définition de `public.move_card` posée par la migration 12. Réappliquer la 12 **après** celle-ci retire la sixième vérification, sans aucun signal — toute réapplication partielle doit donc se terminer par la 13. `scripts/verify-valeurs-champs.sh` mesure cette dépendance dans les deux sens. | `drop table public.card_field_values;` puis réapplication de la migration 12 pour restaurer `move_card` à cinq vérifications, puis `drop function app.card_field_values_valider(), app.valeur_de_champ_est_vide(jsonb), app.can_write_card(uuid);` et enfin `alter table public.cards drop constraint cards_id_workflow_id_key;` — **destructif au sens strict** : toutes les réponses de formulaire sont perdues, et elles ne se reconstituent pas. Il exige une sauvegarde préalable de `public.card_field_values`. **Effet immédiat sur le comportement** : les transitions redeviennent franchissables sans que les champs requis soient renseignés — c'est un **relâchement** de garde, à ne pas exécuter sans l'avoir voulu. |
| 14 | `supabase/migrations/0014_colonnes_protegees.sql` | **Protection de colonne** : retire à `authenticated` le privilège `UPDATE` sur `public.cards.email_local_part`, par la seule forme que PostgreSQL admette — `revoke update` de table, puis `grant update (…)` énumérant les **douze** colonnes qui restent ouvertes. Met à jour le commentaire de la colonne. **Aucune donnée n'est touchée, aucune structure n'est modifiée** : la migration ne pose que des privilèges. | Migrations 1 à 13 : `public.cards` doit exister. **DÉPENDANCE D'ORDRE STRICTE** : la section 2 de la migration 12 réapplique les mêmes privilèges **avec** `email_local_part` dans la liste. Réappliquer la 12 **après** celle-ci **rouvre** la colonne, sans aucun signal — toute réapplication partielle doit donc se terminer par la 13 **puis** la 14. `scripts/verify-colonnes-protegees.sh` mesure cette dépendance dans les deux sens, et `scripts/verify-cards.sh` comme `scripts/verify-valeurs-champs.sh` ont dû être repris pour chaîner la 14 derrière leurs rejeux de la 12 — la dépendance est **rétroactive** sur tout harnais antérieur. | Réapplication de la seule section 2 de la migration 12, qui rend `email_local_part` à la liste des colonnes ouvertes. **Non destructif** : aucune donnée n'est perdue. **Effet immédiat sur le comportement** : l'adresse entrante d'une card redevient réécrivable par tout membre qui écrit sur son channel, donc remplaçable par une valeur devinable — c'est un **relâchement** de garde, à ne pas exécuter sans l'avoir voulu. |
| 15 | `supabase/migrations/0015_commentaires.sql` | Table `public.card_comments` (fil de discussion d'une card), la contrainte `UNIQUE (id, workspace_id)` ajoutée à `public.cards` — condition de la clé étrangère composite, MESURÉ —, deux triggers `SECURITY INVOKER` (dérivation du workspace à l'insertion ; **pierre tombale**, colonnes gelées et `edited_at` à la mise à jour), un `CHECK` **conditionnel** sur `body` — 1 à 10 000 caractères tant que le commentaire vit, **chaîne vide** dès qu'il est supprimé —, un index, **trois politiques RLS** (aucune `DELETE`), les privilèges précédés d'un `revoke all` avec `update` limité à `(body, deleted_at)`, et l'**ajout de la table à la publication `supabase_realtime`**. | Migrations 1 à 13 : `public.cards`, `public.profiles` et `app.can_read_card` / `app.can_write_card` doivent exister. **AUCUNE dépendance d'ordre nouvelle** : cette migration ne repose aucun privilège d'une table qu'une autre migration touche — le piège 12 → 14 ne se reproduit pas. **CONSÉQUENCE À CONNAÎTRE AVANT D'APPLIQUER** : c'est la **première table du produit publiée au temps réel**. La publication `supabase_realtime` est créée si elle manque. Un flux de réplication logique s'ouvre donc sur cette table : le service `realtime` doit tourner, et le slot `supabase_realtime_replication_slot_` être actif — un slot inactif fait croître le WAL sans borne. | `alter publication supabase_realtime drop table public.card_comments; drop table public.card_comments; drop function app.card_comments_avant_insertion(), app.card_comments_avant_maj(); alter table public.cards drop constraint cards_id_workspace_id_key;` — **destructif au sens strict** : tous les commentaires sont perdus, et ils ne se reconstituent pas. Il exige une sauvegarde préalable de `public.card_comments`. Le retrait de la publication est, lui, non destructif et réversible. |

| 16 | `supabase/migrations/0016_timeline.sql` | Table `public.card_events` (mémoire d'une affaire, **append-only**), son `CHECK` de vocabulaire à **huit** valeurs, la clé étrangère composite vers `cards (id, workspace_id)` avec `ON DELETE CASCADE`, l'index de `docs/SCHEMA.md` §10, **une seule politique RLS** — la lecture —, des privilèges réduits à `SELECT` **pour les trois rôles, `service_role` compris**, un trigger `BEFORE UPDATE` d'immuabilité, et **cinq triggers `SECURITY DEFINER`** d'alimentation : deux sur `cards`, un sur `card_field_values`, plus la fonction d'écriture commune `app.card_event_ecrire`. | Migrations 1 à 15 : `public.cards`, `public.profiles`, `public.card_field_values`, `app.can_read_card`, et **l'unicité `cards (id, workspace_id)` posée par la migration 15**. **AUCUNE dépendance d'ordre nouvelle.** **CONSÉQUENCES À CONNAÎTRE AVANT D'APPLIQUER** : toute écriture existante sur `cards` et `card_field_values` produit désormais des lignes dans une table qui ne se purge pas — voir le contrat d'exploitation ci-dessous. | `drop table public.card_events cascade; drop function app.card_event_ecrire(uuid,uuid,text,jsonb), app.card_events_apres_insertion_card(), app.card_events_apres_maj_card(), app.card_events_apres_ecriture_valeur(), app.card_events_refuser_maj();` — **destructif au sens strict** : toute la mémoire des affaires est perdue et ne se reconstitue pas. Il exige une sauvegarde préalable de `public.card_events`. Les triggers tombent avec la table par la `cascade`. |
| 17 | `supabase/migrations/0017_move_card_to_channel.sql` | La fonction `public.move_card_to_channel(card_id, to_channel_id, to_step_id, discard_field_values)`, `SECURITY DEFINER`, `search_path` vide, `EXECUTE` **révoqué de `public` ET nommément d'`anon`** ; l'extension du `CHECK` de `card_events` de **huit à neuf** valeurs — `channel_changed` ; et le remplacement de `app.card_events_apres_maj_card()`, qui surveille désormais **cinq** colonnes et dont la garde `moved` est **conditionnée à `channel_id` inchangé**. **AUCUN privilège de colonne n'est posé ni retiré** : `channel_id`, `workflow_id` et `current_step_id` sont déjà fermés à `authenticated` depuis la migration 14 (décision 214). | Migrations 1 à 16 : `public.cards` (11), `public.move_card` (12), `public.card_field_values` (13), les privilèges de colonne (14), `card_events` et ses triggers (16). **AUCUNE dépendance d'ordre nouvelle.** **CONSÉQUENCE À CONNAÎTRE AVANT D'APPLIQUER, ET ELLE EST DESTRUCTIVE** : appelée avec `discard_field_values` à `true`, la fonction **supprime définitivement** les réponses de formulaire de la card déplacée lorsque le workflow change. La perte est explicite — le défaut est `false`, et le refus `field_values_would_be_lost` porte le nombre de réponses en `DETAIL` — mais elle est irréversible, et `card_field_values` n'a pas d'historique (décision 216). Les `field_changed` de `card_events`, eux, survivent. | `drop function public.move_card_to_channel(uuid, uuid, uuid, boolean);` puis rejouer la migration 16 pour restaurer `app.card_events_apres_maj_card()` dans sa forme à quatre gardes, et ramener le `CHECK` à huit valeurs — **ce dernier point exige d'abord de supprimer les lignes `channel_changed` déjà écrites**, MESURÉ : PostgreSQL refuse une contrainte que les lignes présentes violent. Or `card_events` n'accorde `DELETE` à personne : le retour arrière du vocabulaire suppose donc une intervention sous `postgres`, et il **détruit de la mémoire d'affaire**. |
| 18 — `CRM-017` | `supabase/migrations/0018_pg_cron.sql` | Installe `pg_cron`, ferme le schéma `cron` aux rôles API, crée le heartbeat privé `app.scheduler_heartbeat`, sa fonction et l'unique job nommé. Le premier passage après migration est attendu en quelques secondes puis le job revient à la minute 7 de chaque heure. | **Appliquer ce fichier en se connectant comme `supabase_admin`**, conformément à son marqueur ; il reprend ensuite le rôle `postgres` pour les objets et le job. PostgreSQL doit précharger `pg_cron` et `cron.database_name` doit viser `postgres` — propriétés déjà mesurées sur l'image épinglée. **Aucune donnée métier n'est modifiée.** Sur une production où `pg_cron` porterait déjà des jobs étrangers, l'installation les conserve ; le nom `p2enjoy-scheduler-heartbeat` doit être libre ou déjà conforme. | `select cron.unschedule('p2enjoy-scheduler-heartbeat'); drop function app.scheduler_heartbeat_tick(); drop table app.scheduler_heartbeat;` — ne pas supprimer l'extension, que des jobs ultérieurs peuvent partager. Seul l'état de supervision est perdu. |
| 19 — `CRM-018` | `supabase/migrations/0019_transition_required_fields.sql` | Migre `workflow_transitions.require_fields` vers `workflow_transition_required_fields`, pose les deux cascades, la cohérence de workflow et RLS, puis remplace `copy_workflow_to_track` et `move_card`. La copie remappe aussi champs, règles et exigences, stocke l'empreinte SHA-256 de composition source et la vue de dérivation compare cette empreinte pour voir jusqu'aux suppressions. | **Précontrôle obligatoire** : tout élément des tableaux doit résoudre un `form_fields` du même workspace ; sinon la migration s'arrête au lieu de perdre l'exigence. Un écart de workflow dans ce même workspace est recensé puis écarté conformément à INC-056. Migrations 6, 7, 9 et 13 appliquées. Les clients qui sélectionnent encore `require_fields` doivent être déployés dans le même changement. Une copie existante sans formulaire n'est pas complétée silencieusement : le plan de déploiement la recopie par le vrai geste après sauvegarde de ses éventuelles personnalisations. | Recréer la colonne, y agréger les liaisons par transition dans un ordre stable, restaurer les anciennes fonctions et la vue temporelle, puis supprimer la table et la colonne d'empreinte. Réversible pour les exigences effectives, mais réintroduit le défaut structurel d'INC-033 et perd la détection exacte des suppressions source ; retour arrière temporaire uniquement. |
| 20 — `CRM-019` | `supabase/migrations/0020_change_channel_workflow.sql` | Rend `cards_channel_id_workflow_id_fkey` différable mais initialement immédiate, livre `change_channel_workflow(channel_id, workflow_id, step_mapping, discard_field_values) returns setof cards`, étend la timeline à `workflow_changed` et rend exclusifs changement de channel, changement de workflow et transition. | **Aucune donnée métier n'est modifiée à l'application.** Avant déploiement, recenser les intégrations qui font un `PATCH` direct de `channels.workflow_id` : un channel occupé reste refusé hors RPC. L'appel détruit les réponses du channel uniquement avec `discard_field_values=true`; le défaut refuse en donnant leur compte. Le mapping doit couvrir exactement toutes les étapes occupées, cards archivées et corbeille comprises. | Retirer la RPC puis rendre la clé `NOT DEFERRABLE` est non destructif. Ramener le vocabulaire à neuf valeurs exige de supprimer sous `postgres` tous les `workflow_changed` existants : **destruction irréversible de timeline**, sauvegarde obligatoire. Conserver le dixième type est le retour arrière recommandé. |
| 21 — `CRM-022` | `supabase/migrations/0021_identites_et_memberships_surs.sql` | Ferme INC-014 : sept politiques sur profils, workspaces et memberships ; édition du profil propre bornée au nom/avatar ; contraintes de nom et d'avatar ; invariant différable du dernier admin ; auteur de commentaire nullable avec `ON DELETE SET NULL`. | **Précontrôle intégré et bloquant** : aucun nom legacy hors bornes, aucune URL d'avatar non sûre et aucun workspace peuplé sans admin. Un état faux lève `23514` avant toute modification. Le changement d'ACL peut rendre immédiatement visibles les identités d'une équipe ; vérifier que chaque membership existant est volontaire. La suppression d'un compte conserve désormais ses commentaires au lieu d'être refusée. | Le retour exact n'est plus non destructif dès qu'un compte a été supprimé : remettre `author_id NOT NULL` exigerait de supprimer sa parole ou de fabriquer un auteur. **Retour recommandé : conserver FK, nullabilité et contraintes**, redéployer l'application précédente et, si nécessaire, retirer seulement les sept politiques pour revenir temporairement au refus par défaut. Cela rend les identités invisibles mais ne détruit aucune donnée. |
| 22 — `CRM-052` | `supabase/migrations/0022_comptes_entrants_imap.sql` | Crée `mail_inbound_accounts`, ses deux index uniques partiels, ses quatre politiques et ses privilèges de colonne — `secret_id`, `status`, `last_error`, `last_checked_at`, `last_sync_at` et `sync_state` fermées en écriture à `authenticated`, `secret_id` révoquée aussi en **lecture**. Livre `app.upsert_mail_inbound_account` (seul chemin d'écriture, écrit le mot de passe dans Vault) et `app.mail_inbound_account_credentials` (`SECURITY DEFINER`, exécution réservée à `service_role`). | **Vault est un prérequis dur** : `supabase_vault` doit être installée et sa clé racine présente **hors de `PGDATA`**. Sa perte rend tout secret enregistré définitivement indéchiffrable — `docs/DAT.md` §10. Aucune donnée métier n'est modifiée à l'application : la table naît vide. Le service `mail-sync` doit recevoir `SERVICE_ROLE_KEY` **dans le même déploiement**, sans quoi le test de connexion rendra une erreur de configuration au lieu d'un diagnostic. | Retirer les deux fonctions puis la table est non destructif tant qu'aucun compte n'a été enregistré. **Dès qu'un compte existe, le retour détruit ses secrets Vault** : les lignes de `vault.secrets` référencées ne sont plus rattachables. Retour recommandé : conserver la table, retirer seulement les deux fonctions et le `SERVICE_ROLE_KEY` du service, ce qui rend la configuration inerte sans rien détruire. |
| 23 — `CRM-053` | `supabase/migrations/0023_identites_sortantes_smtp.sql` | Crée `mail_outbound_identities`, ses deux index uniques partiels d'identité par défaut, son trigger de rabattement **`BEFORE`**, ses deux politiques de lecture et ses privilèges de colonne — `secret_id`, `status`, `last_error` et `last_checked_at` fermées à `authenticated`, `secret_id` révoquée aussi en lecture. Livre `upsert_mail_outbound_identity`, `mail_outbound_identity_credentials` et `mail_outbound_identity_record_check`. | **Mêmes prérequis que la migration 22** : Vault installée et sa clé racine hors de `PGDATA`. Aucune donnée métier n'est modifiée : la table naît vide. `MAIL_SYNC_SMTP_TIMEOUT_SECONDS` doit rester **supérieure au délai de pénalité du serveur d'envoi** — mesuré à dix secondes sur la pile de développement —, sans quoi un mot de passe faux sera rapporté comme un dépassement de délai. `daily_quota` n'est appliqué par rien : l'envoi appartient à `CRM-058`. | Retirer les trois fonctions puis la table est non destructif tant qu'aucune identité n'a été enregistrée. **Dès qu'une identité existe, le retour détruit ses secrets Vault.** Retour recommandé : conserver la table, retirer seulement les fonctions. |
| 24 — `CRM-054` | `supabase/migrations/0024_ingestion_messages.sql` | Crée `mail_messages`, `mail_message_occurrences` et `mail_attachments`, leurs politiques de lecture — qui suivent la card, ou le compte pour une occurrence — et le bucket **privé** `mail-attachments`. Aucune écriture n'est ouverte au client : un message est un fait reçu. | **Le bucket naît privé et SANS politique de lecture, et c'est ce qui protège** : `storage.objects` accorde tous les privilèges à `anon` et `authenticated` — défaut de Supabase —, si bien que seule l'absence de politique refuse. Toute politique ajoutée ultérieurement **doit** être conditionnée à `av_status = 'clean'`, faute de quoi une pièce jointe infectée deviendrait téléchargeable. ClamAV doit être joignable depuis le service : sans lui, les pièces sont enregistrées `skipped`, donc non téléchargeables — jamais `clean`. | Retirer les trois tables et le bucket est non destructif tant qu'aucun message n'a été ingéré. **Dès qu'un message existe, le retour détruit les pièces jointes déposées** : les objets du bucket ne sont plus rattachables. Retour recommandé : conserver les tables et le bucket, retirer seulement la route de relève du service. |
| 25 — `CRM-055` | `supabase/migrations/0025_classement_messages.sql` | Ajoute `classified_by` et `classified_at` à `mail_messages`, étend `card_events_type_check` à un **onzième** type (`mail_received`), livre `app.card_par_adresse`, `public.classer_message_automatiquement` (règles 1, 2 et 4 du §4.4) et `public.classify_message` (classement manuel, réservé à `authenticated`). | L'extension du vocabulaire d'événements est **conditionnée** : elle ne s'applique que si la contrainte ne porte pas déjà `mail_received`, de sorte qu'un rejeu de tout le répertoire ne la re-rétrécit pas. La **règle 3** du classement est désactivée faute de table de contacts (`CRM-060`) ; ce n'est pas une panne. | Retirer les deux fonctions est non destructif. Ramener `card_events_type_check` à dix types exige qu'aucun événement `mail_received` n'existe : la contrainte serait refusée sinon. Retour recommandé : conserver le type, retirer les fonctions. |
| 26 — `CRM-056` | `supabase/migrations/0026_dossiers_imap.sql` | Crée `mail_folder_map` — correspondance entre une entité du produit et le dossier IMAP réellement créé, les **deux** chemins conservés —, sa politique de lecture qui suit le compte, `app.assainir_segment_dossier` et `public.chemin_dossier_card`. | Aucune donnée métier n'est modifiée : la table naît vide. La correspondance est le **seul** chemin de retour vers un dossier existant ; la perdre obligerait à recréer une arborescence à côté de l'ancienne, sans y déplacer les messages déjà rangés. | Retirer la table et les deux fonctions est non destructif côté base. **Les dossiers IMAP déjà créés survivent sur le serveur de messagerie** et deviendront orphelins : leur suppression est une opération manuelle, jamais automatique (`docs/SPEC-mail-subsystem.md` §4.5). |
| 27 — `CRM-056` | `supabase/migrations/0027_dossiers_renommage.sql` | Livre `public.chemin_dossier_entite(text, uuid)`, `public.dossiers_a_renommer(uuid)` — six colonnes, ordonnées de la **plus haute** profondeur à la plus basse — et `public.mail_folder_map_reparenter`. | **DÉPENDANCE D'ORDRE STRICTE** : cette migration `drop` puis recrée `dossiers_a_renommer`, dont le type de retour a changé — `CREATE OR REPLACE` le refuse, mesuré. La fonction n'est déclarée que **par ce fichier** ; la 26 ne la déclare pas, sans quoi les deux se disputeraient la signature à chaque rejeu du répertoire. | Retirer les trois fonctions est non destructif : le renommage des dossiers cesse, l'arborescence existante reste en place et la relève continue de classer dans les dossiers déjà connus. |
| 28 — `CRM-057` | `supabase/migrations/0028_inbox_visibilite.sql` | Tranche la visibilité d'un message **non classé** : elle suit la **boîte** où il a été vu (`app.boite_du_message_lisible`), et non plus personne. Révise les politiques de `mail_messages` et de `mail_attachments`, livre `app.peut_voir_message` et `app.piece_jointe_telechargeable`, ajoute à `classify_message` la garde « voir le message » en plus de « écrire dans la card », et livre `public.inbox_arborescence()`. | **ÉLARGISSEMENT D'ACCÈS VOULU** : les messages non classés deviennent lisibles par le propriétaire de la boîte et par les administrateurs du workspace, alors qu'ils ne l'étaient par personne. Vérifier avant application qu'aucun compte entrant n'a de `owner_id` inattendu. `app.boite_du_message_lisible` ne relit pas `mail_messages` : la politique de cette table l'appelle, et un prédicat qui relirait sa propre table casserait le `RETURNING` d'une écriture (décision 107). | Réappliquer les politiques de la migration 24 restaure l'état antérieur — les non classés redeviennent invisibles à tous —, puis `drop function` des quatre fonctions. **Non destructif** : aucune donnée n'est perdue. La garde de `classify_message` disparaîtrait avec elles : c'est un **retour en arrière de sécurité**, à ne pas exécuter sans l'avoir voulu. |
| 29 — `CRM-057` | `supabase/migrations/0029_pieces_jointes_telechargeables.sql` | Pose l'**unique** politique de lecture du bucket `mail-attachments` sur `storage.objects` : bucket ∩ statut `clean` ∩ message visible. Aucune écriture n'est ouverte. | **S'EXÉCUTE SOUS `supabase_admin`**, déclaré par `-- @migration-role: supabase_admin` : `storage.objects` appartient à `supabase_storage_admin`, dont `postgres` n'est pas membre — mesuré. La migration **28 doit être appliquée avant**, elle porte le prédicat. Rien d'autre n'est créé ici : une fonction `SECURITY DEFINER` créée sous un superutilisateur s'exécuterait avec ses droits. | `drop policy mail_attachments_objets_lecture on storage.objects`, sous `supabase_admin`. Le bucket redevient totalement fermé — état de la migration 24. **Non destructif** : les objets déposés restent en place. |
| 30 — `CRM-058` | `supabase/migrations/0030_envoi_sortant.sql` | Ajoute `direction` et `references_ids` à `mail_messages`, étend `card_events_type_check` à un **douzième** type (`mail_sent`), crée la file `mail_outbox` et sa politique de lecture, livre `queue_outbound_email` (six refus), `app.envois_du_jour`, `reserver_envois`, `marquer_envoi_reussi` et `marquer_envoi_echoue`. **Rend `daily_quota` nullable** et convertit les zéros non configurés en `NULL`. | **LE CHANGEMENT DE `daily_quota` EST INDISPENSABLE, ET MESURÉ** : `CRM-053` l'avait créée `not null default 0` en écrivant qu'aucun consommateur n'existait. Dès qu'un consommateur existe, ce zéro interdit **tout** envoi à **toutes** les identités — le premier appel de la garde a rendu `quota_exceeded`. `NULL` signifie désormais « aucun plafond », `0` garde son sens littéral. Vérifier avant application qu'aucune identité n'a de quota délibérément posé à zéro : la conversion le remonterait à « sans plafond ». | Retirer les quatre fonctions et la table est non destructif tant qu'aucun envoi n'a été mis en file. **Dès qu'un envoi existe, le retour perd l'historique de la file** ; les messages archivés, eux, restent dans `mail_messages`. Ramener `card_events_type_check` à onze types exige qu'aucun événement `mail_sent` n'existe. Restaurer `daily_quota not null default 0` **réinterdirait tout envoi** : à ne faire qu'avec le retrait de la garde. |
| 31 à 33 | `supabase/migrations/0031_resilience_envoi.sql`, `0032_reprise_rangement.sql`, `0033_quota_par_defaut.sql` | **LIGNES MANQUANTES — dérive consignée en INC-095.** Ces trois migrations existent dans le dépôt et ne sont décrites par aucune ligne de ce tableau. Leur objectif, leurs dépendances et leur retour arrière restent donc à documenter par les unités qui les ont livrées (`CRM-059`, `CRM-056`, `CRM-053`). Ne pas appliquer en production avant que cette dérive ne soit résorbée : le contrat ne décrit pas ce qu'elles font. | À documenter | À documenter |
| 34 — `CRM-012` | `supabase/migrations/0034_lecture_track_transitive.sql` | Livre `app.track_has_readable_channel(uuid)` (`STABLE`, `SECURITY DEFINER`, `search_path` vide, `EXECUTE` à `anon`, `authenticated` et `service_role`) et **élargit la politique de lecture** `tracks_lecture_membre` : un track est lisible dès qu'un de ses channels l'est. Ferme INC-085 et INC-075 — un droit fin de channel accordé sous un track fermé n'avait aucun chemin de navigation (décision 333, `docs/SPEC-permissions-rls.md` §3.3 bis). **Aucun changement de schéma** : ni table, ni colonne, ni contrainte. **N'ouvre aucun channel supplémentaire** et **ne confère aucun droit d'écriture** — les politiques de `channels` et l'écriture de `tracks` sont inchangées. | Migrations 1 à 4 et 10 : `public.tracks`, `public.channels`, `app.can_read_channel` et `app.resolve_track_access` doivent exister. | **Non destructif.** Rejouer le bloc §5 de `0010_droits_fins.sql` pour restaurer le prédicat étroit, puis `drop function app.track_has_readable_channel(uuid);`. Aucune donnée n'est touchée : le retour arrière **referme** l'accès en lecture au track porteur, et le défaut d'INC-085 réapparaît tel quel. |
| 35 — lot G (`CRM-034`, `CRM-036`, `CRM-043`) | `supabase/migrations/0035_commentaires_lot_g.sql` | Livre les quatre entrées du lot G en un seul geste, parce qu'elles touchent une seule table. **(1)** `app.btrim_blancs(text)` (`IMMUTABLE`, `SECURITY INVOKER`, `search_path` vide, `EXECUTE` à `anon`, `authenticated` et `service_role`) porte la classe des blancs au sens de `String.prototype.trim()`, énumérée en points de code pour ne pas dépendre du `ctype` de l'instance ; `app.valeur_de_champ_est_vide(jsonb)` et `public.move_card` l'appellent (INC-052). **(2)** `public.move_card` conserve le motif fourni dans `card_comments`, dans sa propre transaction, et borne sa longueur à 10 000 caractères par `comment_too_long` (INC-048). **(3)** Colonne `card_comments.deleted_by` (`uuid`, nullable, FK `profiles` `ON DELETE SET NULL`), écrite par le trigger et fermée au client : audit de la modération. **(4)** Politique `card_comments_moderation` — un `admin` du workspace supprime un commentaire qu'il peut lire —, bornée par `app.card_comments_avant_maj()` à la seule pose de `deleted_at` (`comment_moderation_limitee`). INC-072. | Migrations 2, 11, 13, 15 et 19 : `app.is_workspace_admin`, `app.can_read_card`, `app.valeur_de_champ_est_vide`, `public.card_comments` et `public.move_card` doivent exister. | **Changement de schéma ADDITIF et non destructif** — une colonne nullable, aucune suppression, aucune réécriture de donnée. Retour arrière : `drop policy card_comments_moderation on public.card_comments;`, puis rejouer les sections 4 et 6 de `0015_commentaires.sql` et la section 7 de `0019_transition_required_fields.sql` pour restaurer le trigger et `move_card` d'avant, puis `drop function app.btrim_blancs(text);` **après** avoir rejoué la section 4 de `0013_valeurs_champs.sql`, qui la référence. `deleted_by` peut rester : elle ne gêne rien. **Ce que le retour arrière REND** : le motif d'une transition redevient perdu, une tabulation redevient un motif valide, et plus aucun modérateur ne peut retirer un propos déplacé. |
| 36 — `CRM-076` | `supabase/migrations/0036_previsualisation_exigence.sql` | Livre `public.previsualiser_exigence(uuid, uuid, uuid)` (`STABLE`, **`SECURITY INVOKER`**, `search_path` vide, `EXECUTE` à `authenticated` et `service_role`, révoqué de `public` et `anon`) : miroir **en lecture seule** de la sixième garde de `move_card`, qui rend `sur_place` — les affaires déjà à l'étape visée — et `a_l_entree` — celles qui ne pourraient plus y entrer, champ vide au sens d'`app.valeur_de_champ_est_vide`. Sixième tranche de l'éditeur de workflows (`docs/SPEC-workflow-engine.md` §7 bis.13). `SECURITY INVOKER` est ici une **propriété de sécurité** et non un détail : un `DEFINER` annoncerait un nombre d'affaires que son lecteur n'a pas le droit d'ouvrir. Refuse par `previsualisation_cible` (`P0001`) un appel sans cible ou à deux cibles ; rend `0, 0` sur un champ archivé ou une cible inconnue. | Migrations 11, 13, 15, 19 et 35 : `public.cards`, `public.card_field_values`, `public.form_field_rules`, `public.workflow_transition_required_fields`, `public.workflow_transitions` et `app.valeur_de_champ_est_vide` doivent exister. | **Aucun changement de schéma** : ni table, ni colonne, ni contrainte, ni politique. La fonction ne garde rien et n'écrit rien — la garde reste `move_card`. Retour arrière : `drop function public.previsualiser_exigence(uuid, uuid, uuid);`. **Ce que le retour arrière REND** : l'éditeur de workflows cesse d'annoncer les effets d'une exigence et le dit à l'écran, sans que le geste lui-même soit empêché. |
| 37 — `CRM-077` | `supabase/migrations/0037_corbeille.sql` | Première tranche de la corbeille (`docs/SPEC-corbeille.md` §3.2). **(1)** `deleted_at timestamptz` et `deleted_by uuid` (FK `profiles` `ON DELETE SET NULL`) sur `public.tracks` et `public.channels` ; `deleted_by` seule sur `public.cards`, dont `deleted_at` datait de `CRM-040`. **(2)** `app.corbeille_avant_ecriture()` — une fonction pour les trois tables, trois triggers `BEFORE INSERT OR UPDATE` — écrit `deleted_by` côté serveur, la fige tant que la ligne reste en corbeille, l'efface à la restauration, et laisse passer le détachement référentiel d'un profil supprimé par une porte étroite (patron d'INC-076). **(3)** `UPDATE` sur `tracks` et `channels` passe du niveau TABLE au niveau COLONNE, `deleted_by` EXCLUE : un privilège de table implique toutes les colonnes et PostgreSQL n'en laisse pas retirer une seule. `cards` portait déjà ce patron depuis `CRM-013`. | Migrations 2, 5, 6 et 11 : `public.profiles`, `public.tracks`, `public.channels` et `public.cards` doivent exister. | **ADDITIF et non destructif** : trois colonnes nullables, aucune donnée réécrite, aucune cascade touchée, aucune politique ajoutée, aucune purge. **ATTENTION AU RETOUR ARRIÈRE** : `revoke update on tracks/channels from authenticated;` puis `grant update on public.tracks, public.channels to authenticated;` restaure le droit de table — l'omettre laisserait ces tables en lecture-écriture partielle. Ensuite `drop trigger tracks_corbeille on public.tracks;` (idem channels, cards), `drop function app.corbeille_avant_ecriture();`, puis les colonnes. **Ce que le retour arrière REND** : tracks et channels perdent toute corbeille, et l'audit des cards disparaît — les lignes déjà en corbeille restent en corbeille, leur `deleted_at` n'étant pas touché. | **TOUTE COLONNE AJOUTÉE PLUS TARD à `tracks` ou `channels` devra être accordée EXPLICITEMENT** en `UPDATE`, faute de quoi elle sera silencieusement non modifiable par le client. C'est le coût assumé du droit colonne par colonne, déjà porté par `cards`. |
| 38 — `CRM-077` | `supabase/migrations/0038_corbeille_restauration.sql` | Deuxième tranche de la corbeille (`docs/SPEC-corbeille.md` §3.4). Deux fonctions et deux triggers `BEFORE UPDATE` : `app.channels_restauration_verifier_parent()` refuse de restaurer un channel dont le track est en corbeille ; `app.cards_restauration_verifier_parent()` refuse une affaire dont le channel **OU** le track l'est — les DEUX niveaux, un seul laisserait rendre l'affaire à un endroit tout aussi introuvable d'un cran plus haut. Refus `parent_en_corbeille` (`P0001`). Les gardes ne se déclenchent QUE sur la transition « était en corbeille, ne l'est plus » : toute autre écriture passe sans lecture du parent. | Migration 37 : `deleted_at` doit exister sur `tracks`, `channels` et `cards`. | **AUCUN changement de schéma** : ni table, ni colonne, ni contrainte, ni politique, ni privilège. Retour arrière : `drop trigger channels_restauration_parent on public.channels;`, `drop trigger cards_restauration_parent on public.cards;`, puis les deux fonctions. **Ce que le retour arrière REND** : il redevient possible de restaurer un enfant sous un parent supprimé, c'est-à-dire de le rendre à un endroit où personne ne le verra — l'écran répondrait « c'est fait » sans que rien ne soit rendu. | La garde s'applique à TOUS les rôles, propriétaire et clé de service compris : c'est une règle de cohérence, non une règle d'autorisation. Un script de reprise qui restaurerait en masse doit donc remonter l'arborescence des parents avant les enfants. |
| 39 — `CRM-078` | `supabase/migrations/0039_versionnement_workflows.sql` | Première tranche du versionnement des workflows (`docs/SPEC-workflow-engine.md` §7 ter). Extrait `app.workflow_composition_document(uuid)` du corps de `app.workflow_composition_fingerprint(uuid)`, qui devient son appelant — **la valeur rendue est inchangée**, ce que deux assertions pgTAP figent sur les workflows du seed. Crée `public.workflow_versions` (photographie immuable, numérotée par workflow), son trigger `BEFORE UPDATE` de refus de mutation, son unique politique de lecture, ses privilèges, et la RPC `public.publish_workflow_version(uuid, text)` avec ses cinq refus. | Migrations 6 à 9 et 19 : `workflows`, `workflow_steps`, `workflow_transitions`, `form_fields`, `form_field_rules` et `workflow_transition_required_fields` doivent exister — le document canonique les lit toutes les six. | **Table, trigger, politique, privilèges et deux fonctions ajoutés ; rien de retiré ni de modifié en place** hors la réécriture du corps de `app.workflow_composition_fingerprint`, dont la valeur rendue est identique. Retour arrière : `drop function public.publish_workflow_version(uuid, text);`, `drop table public.workflow_versions;`, puis restaurer le corps historique de `app.workflow_composition_fingerprint` **avant** de supprimer `app.workflow_composition_document` — l'ordre inverse laisserait l'empreinte cassée et ferait diverger la vue `public.workflow_derivations`. | Publier une version **ne change rien** au comportement du produit : `move_card` ne consulte aucune version, et les cards circulent toujours sur la structure vivante. Aucun appelant existant n'est cassé. La table croît d'une ligne par publication explicite, jamais automatiquement. |
| 40 — `CRM-078` | `supabase/migrations/0040_comparaison_versions_workflow.sql` | Deuxième tranche du versionnement des workflows (`docs/SPEC-workflow-engine.md` §7 ter.11). Crée `app.composition_collection_diff(jsonb, jsonb, text[])` — l'algorithme de différence, appelé six fois — et la RPC `public.compare_workflow_versions(uuid, uuid)`, `STABLE` et **`SECURITY INVOKER`**, avec ses quatre refus. | Migration 39 : `public.workflow_versions` doit exister, et les documents conservés portent les six clés du §7 ter.2. | **Deux fonctions ajoutées ; aucune table, aucune politique, aucun privilège de table modifiés.** La RPC n'écrit RIEN : elle est `STABLE`. Retour arrière : `drop function public.compare_workflow_versions(uuid, uuid);` puis `drop function app.composition_collection_diff(jsonb, jsonb, text[]);` — dans cet ordre, la seconde étant appelée par la première. | Aucun appelant existant n'est cassé : les deux fonctions sont neuves. `EXECUTE` est **révoqué nommément à `anon`** sur la RPC ; vérifier après application que `\df+ public.compare_workflow_versions` ne montre pas `anon`. |
| 41 — `CRM-078` | `supabase/migrations/0041_plan_remappage_cards.sql` | Troisième tranche du versionnement des workflows (`docs/SPEC-workflow-engine.md` §7 ter.12). Crée la RPC `public.plan_card_remapping(uuid, jsonb, integer)`, `STABLE` et **`SECURITY INVOKER`**, avec ses huit refus : avant de restaurer une version, elle dit **card par card où l'affaire atterrit** — `unchanged` quand l'étape existe des deux côtés, `remapped` quand l'appelant a donné une instruction, `unresolved` sinon. **Aucune destination n'est devinée.** La liste des affaires est bornée par `card_limit` (défaut 200, maximum 1000) et sa troncature est annoncée ; les compteurs, eux, portent sur la totalité. | Migrations 6, 11, 39 : `workflow_steps`, `workflow_nodes_catalog`, `cards` et `public.workflow_versions` doivent exister, et les documents conservés portent les six clés du §7 ter.2. | **Une fonction ajoutée ; aucune table, aucune colonne, aucune politique, aucun privilège de table modifiés.** La RPC n'écrit RIEN : elle est `STABLE`, et elle ne crée aucune table temporaire — PostgREST autorisant `GET` sur une fonction `STABLE`, donc une transaction en lecture seule. Retour arrière : `drop function public.plan_card_remapping(uuid, jsonb, integer);`. **Ce que le retour arrière REND** : rien du produit livré ne cesse de fonctionner — aucune restauration n'existe encore pour en dépendre. | Aucun appelant existant n'est cassé : la fonction est neuve. `EXECUTE` est **révoqué nommément à `anon`** ; vérifier après application que `\df+ public.plan_card_remapping` ne montre pas `anon`. **Le résultat n'est exhaustif que pour un administrateur** — c'est la vérification 3 qui le garantit, la règle 2 d'`app.resolve_access` voulant qu'un administrateur ne soit jamais restreint par un droit fin. |
| 42 — `CRM-078` | `supabase/migrations/0042_restauration_version_workflow.sql` | Quatrième tranche du versionnement des workflows (`docs/SPEC-workflow-engine.md` §7 ter.13). Crée la RPC `public.restore_workflow_version(uuid, jsonb, text)`, `VOLATILE` et **`SECURITY DEFINER`**, propriétaire `postgres` : elle rend la composition vivante égale à celle qu'une version a photographiée, **en une transaction ou pas du tout**. Elle rejoue `plan_card_remapping` dans sa propre transaction et exige `ready` ; publie d'abord la composition vivante comme **point de retour** par la vraie RPC `publish_workflow_version`, sauf lorsque la dernière version joue déjà ce rôle. | Migrations 6, 9, 11, 19, 39, 41 : `workflow_steps`, `workflow_transitions`, `form_fields`, `form_field_rules`, `workflow_transition_required_fields`, `cards`, `workflow_versions` et `plan_card_remapping` doivent exister. | **Une fonction ajoutée ; aucune table, aucune colonne, aucune politique, aucun privilège de table modifiés.** La fonction ÉCRIT, à la différence des trois précédentes de l'unité : elle déplace des affaires, supprime et recrée des étapes, des arêtes, des règles et des champs requis, et **archive** — jamais ne supprime — les champs surnuméraires. Retour arrière : `drop function public.restore_workflow_version(uuid, jsonb, text);`. **Ce que le retour arrière REND** : rien du produit livré ne cesse de fonctionner — aucun écran ne l'appelle encore, l'interface appartenant à la cinquième tranche. | `EXECUTE` est **révoqué nommément à `anon`** ; vérifier après application que `\df+ public.restore_workflow_version` ne montre pas `anon` et que le propriétaire est bien `postgres`, faute de quoi le `SECURITY DEFINER` prêterait les droits d'un autre rôle. **Le geste est réservé aux administrateurs**, et sa vérification 2 porte `app.is_workspace_member` écrite à la main : sous `definer`, la RLS ne masque plus les versions d'autrui. **Vérifier aussi que la vérification 5 rend bien `409` et non `400`** : elle lève le `SQLSTATE` `PT409`, le seul mécanisme par lequel une fonction choisit son code HTTP sous PostgREST, et c'est le seul refus de cette fonction dont le `SQLSTATE` n'est pas `P0001`. Un appel avec un `expected_live_fingerprint` volontairement faux doit rendre `409` ; un `400` signalerait que la migration appliquée est l'ancienne rédaction. |
| 43 — `CRM-032` | `supabase/migrations/0043_comparaison_copie_source.sql` | Dernière tranche de `CRM-032` (`docs/SPEC-workflow-engine.md` §4 ter). Crée `app.workflow_composition_naturel(uuid)`, qui ré-exprime le document canonique en clés naturelles — `node_id` pour les étapes, le couple de nœuds pour les arêtes, `key` pour les champs —, et la RPC `public.compare_workflow_with_source(uuid)`, `STABLE` et **`SECURITY INVOKER`**, qui dit en quoi une copie s'écarte de sa source. Elle réutilise `app.composition_collection_diff` de la migration 40, appelée cinq fois. | Migrations 6, 7, 9, 19, 39 et 40 : `workflows` avec `derived_from_workflow_id`, `workflow_steps`, `workflow_transitions`, `form_fields`, `form_field_rules`, `workflow_transition_required_fields`, `app.workflow_composition_document` et `app.composition_collection_diff` doivent exister. | **Deux fonctions ajoutées ; aucune table, aucune colonne, aucune politique, aucun privilège de table modifiés.** Les deux sont `STABLE` et **n'écrivent rien** : le §4.1 interdit toute réapplication automatique. Retour arrière : `drop function public.compare_workflow_with_source(uuid); drop function app.workflow_composition_naturel(uuid);`. **Ce que le retour arrière REND** : rien du produit livré ne cesse de fonctionner — aucun écran ne l'appelle, le geste d'interface restant dû (§4 ter.7). | `EXECUTE` est **révoqué nommément à `anon`** sur `public.compare_workflow_with_source` ; vérifier après application que `\df+ public.compare_workflow_with_source` ne montre pas `anon`, faute de quoi un appelant anonyme rendrait `403` au lieu de `401` et le contrôle 1 serait le seul rempart. Vérifier aussi qu'un appel sur le workflow **par défaut** rend `400` / `workflow non derive` : un `200` signalerait que le refus n° 3 manque. |
| 44 — `CRM-081` | `supabase/migrations/0044_snooze_cards.sql` | Première tranche de la mise en sommeil (`docs/SPEC-cards.md` §16). Étend le vocabulaire de `card_events` de douze à **quatorze** valeurs — `snoozed`, `woken` — et devient la **dernière autorité** sur `card_events_type_check` — **RÉVISÉE le 2026-08-25** : sa convergence reçoit la SECONDE garde d'INC-144, présente sur les migrations 20, 25 et 30 et omise ici ; sans elle, une base portant un `stalled` (migration 54) et une contrainte réduite faisait échouer le rejeu du répertoire en `23514`, laissant les migrations 45 à 54 non appliquées (INC-210). La révision ne touche aucune donnée et ne relâche aucune contrainte : elle ajoute une condition d'abstention. Une production déjà migrée n'a RIEN à appliquer de ce fait ; ajoute le trigger `card_events_apres_maj_sommeil` sur `public.cards` et sa fonction `app.card_events_apres_maj_sommeil()` ; **RETIRE à `authenticated` le privilège `UPDATE` sur `cards.snoozed_until`** ; crée les RPC `public.snooze_card(uuid, timestamptz)` et `public.wake_card(uuid)`, `SECURITY DEFINER`, propriétaire `postgres`. | Migrations 11, 14 et 16 : `cards`, ses privilèges de colonne et `card_events` doivent exister. | **Un privilège de colonne RETIRÉ, une contrainte remplacée, un trigger et trois fonctions ajoutés ; aucune table, aucune colonne, aucune politique nouvelles.** Le retrait de privilège est le seul point à conséquence : tout client qui écrirait `snoozed_until` par un `PATCH` reçoit désormais `403`. **Aucun n'existe** — MESURÉ, aucun composant de `webapp/` ne l'écrit (`docs/SPEC-cards.md` §15 bis.10). Retour arrière : `drop function public.snooze_card(uuid, timestamptz); drop function public.wake_card(uuid); drop trigger card_events_apres_maj_sommeil on public.cards; drop function app.card_events_apres_maj_sommeil(); grant update (snoozed_until) on public.cards to authenticated;` — la contrainte élargie peut RESTER, un vocabulaire plus large ne refuse rien de ce qui existait. **Ce que le retour arrière REND** : la colonne redevient une saisie libre non gardée, et les événements déjà écrits restent — `card_events` est append-only. | Vérifier après application que `\df+ public.snooze_card` ne montre pas `anon` — un `revoke ... from public` ne suffit pas dans le schéma `public` (décision 80), le `revoke` est nominatif — et que `has_column_privilege('authenticated','public.cards','snoozed_until','update')` rend **`f`**. Vérifier enfin qu'un appel avec une échéance passée rend `400` / `snooze_date_in_past` : un `200` signalerait une rédaction antérieure. |
| 45 — `CRM-060` | `supabase/migrations/0045_contacts_et_organisations.sql` | Première tranche des contacts et organisations (`docs/SPEC-contacts.md` §1 à §5). Crée les trois tables `public.organizations`, `public.contacts` et `public.card_contacts`, avec **FK composites** portant `workspace_id` pour interdire structurellement toute liaison entre workspaces différents (aucun trigger requis). RLS activée, quatre politiques nommées par table (lecture, insertion, MAJ, suppression). Lecture ouverte aux membres du workspace ; écriture ouverte au `business_developer` **et** à l'`admin` — `app.workspace_role(workspace_id) IN ('business_developer','admin')`. `card_contacts` compose `app.can_read_card` en lecture et `app.can_write_card` en écriture. Unicités **partielles** : `(workspace_id, lower(domain))` sur `organizations` et `(workspace_id, lower(email))` sur `contacts`, un objet sans domaine ou sans email étant licite. La FK `contacts → organizations` emploie **`ON DELETE SET NULL (organization_id)`** — la liste explicite évite d'annuler `workspace_id NOT NULL` (bug trouvé par la suite pgTAP, corrigé dans le même changement). | Migrations 1, 2 et 11 : `workspaces`, `app.workspace_role`, `app.is_workspace_member`, `app.can_read_card`, `app.can_write_card` et `cards` doivent exister ; PG ≥ 15 pour la syntaxe `ON DELETE SET NULL (colonne)`. | **Trois tables ajoutées, aucune existante modifiée.** Aucun consommateur existant ne dépend de ces tables : les décisions 132 et 295 laissaient explicitement les résolutions `contact` en attente jusqu'à cette unité. Retour arrière : `drop table if exists public.card_contacts, public.contacts, public.organizations cascade;` — rien du produit livré ne cesse de fonctionner, ces tables n'ont pas encore d'appelant. **Ce que le retour arrière REND** : rien à récupérer si le seed n'a pas été appliqué ; sinon, sauvegarder les trois tables avant le drop. | Vérifier après application que `to_regclass('public.organizations')`, `to_regclass('public.contacts')` et `to_regclass('public.card_contacts')` sont non nuls, que `select count(*) from pg_policies where tablename in ('organizations','contacts','card_contacts')` rend `12` (quatre par table), et qu'un `INSERT` par une lectrice reçoit `42501` sur les trois tables. Vérifier aussi que supprimer une organisation qui porte un contact détache le contact **sans** l'emporter et **sans** violer la contrainte NOT NULL sur `workspace_id`. |
| 46 — `CRM-060` | `supabase/migrations/0046_regle3_suggestion_classement.sql` | Tranche 2 des contacts : activation de la règle 3 du classement (`docs/SPEC-contacts.md` §8, `docs/SPEC-mail-subsystem.md` §16.2). Ajoute deux colonnes facultatives à `public.mail_messages` — `suggested_card_id` (FK `cards` `ON DELETE SET NULL`) et `suggested_at` — et **redéfinit** `public.classer_message_automatiquement(uuid, text, text[])` par `CREATE OR REPLACE` pour y insérer la règle 3 : un expéditeur contact rattaché à **exactement une** card active reçoit sa card en suggestion, le message restant **non classé** (`classification` inchangée, `card_id` nul, aucun `card_event`). La règle 3 n'est atteinte que si les règles 1 et 2 sont muettes. | Migrations 24, 25 et 45 : `mail_messages`, `classer_message_automatiquement` et les tables `contacts`/`card_contacts` doivent exister. | **Deux colonnes ajoutées à une table existante, une fonction redéfinie ; aucune politique, aucun privilège de table modifiés.** L'ACL de la fonction est préservée par `CREATE OR REPLACE` (signature identique) et ré-affirmée par prudence : `service_role` seul l'exécute. **Aucun appelant existant n'est cassé** : la fonction rend toujours la card classée ou `null`, contrat inchangé ; `mail-sync` la consomme sans modification. Retour arrière : restaurer le corps de la fonction depuis la migration `0025` (règles 1, 2, 4 seules), puis `alter table public.mail_messages drop column if exists suggested_at, drop column if exists suggested_card_id;`. **Ce que le retour arrière REND** : les suggestions déjà calculées disparaissent avec les colonnes ; rien du classement 1/2/4 ne change. | Vérifier après application que `has_column('public','mail_messages','suggested_card_id')`, qu'un message non classé d'un expéditeur contact à une seule card active reçoit `suggested_card_id` non nul en restant `unclassified`, et que `\df+ public.classer_message_automatiquement` ne montre pas `authenticated` (réservée à `service_role`). |
| 47 — `CRM-060` | `supabase/migrations/0047_resolution_champs_contact_user.sql` | Tranche 3 des contacts : **résolution** des champs de formulaire de type `contact` et `user` (`docs/SPEC-contacts.md` §9, `docs/SPEC-form-composer.md` §6.5, décision 295, INC-053). **Redéfinit** `app.card_field_values_valider()` par `CREATE OR REPLACE` : les deux types ne valident plus la seule FORME d'un `uuid`, ils exigent que la cible existe **dans le workspace de la valeur écrite** — une ligne de `public.contacts` pour `contact`, une ligne de `public.workspace_members` pour `user`. Le trigger `card_field_values_valider` est ré-affirmé à l'identique. **Aucune colonne, aucune table, aucune politique, aucun privilège de table ne bouge.** | Migrations 13 (la fonction et son trigger) et 45 (`public.contacts`). La 47 doit être appliquée **après** tout rejeu de la 13, qui la ramènerait à sa version sans résolution (INC-154). | **CE DÉPLOIEMENT RESSERRE UNE VALIDATION : des écritures aujourd'hui acceptées seront refusées.** Un client qui envoie un `uuid` de contact ou de membre inexistant recevra `400 invalid_field_value` là où il recevait `201`. **Les lignes DÉJÀ EN BASE ne sont pas revalidées** — le trigger est `BEFORE INSERT OR UPDATE` — mais toute mise à jour ultérieure d'une telle ligne sera refusée tant que sa valeur ne désigne rien. **À VÉRIFIER AVANT APPLICATION** : `select v.card_id, v.field_id, v.value from public.card_field_values v join public.form_fields f on f.id = v.field_id where f.type in ('contact','user') and v.value is not null and v.value <> 'null'::jsonb;` — si ce relevé n'est pas vide, confronter chaque valeur à `contacts` et `workspace_members` du même workspace avant de migrer. Retour arrière : rejouer `supabase/migrations/0013_valeurs_champs.sql` **puis** `0014_colonnes_protegees.sql`, `0019_transition_required_fields.sql` et `0035_commentaires_lot_g.sql`, la 13 redéfinissant aussi `move_card`. **Ce que le retour arrière REND** : les références mortes redeviennent acceptées ; aucune donnée n'est perdue. | Vérifier après application qu'un champ de type `contact` refuse un `uuid` inexistant en `400 invalid_field_value` avec un `details` contenant « ne désigne aucun contact de ce workspace », qu'un contact réel du workspace est accepté, qu'un champ `contact` reste **vidable** (`value: null` → `201`), et que `pg_get_functiondef('app.card_field_values_valider()')` contient « ne désigne aucun membre ». |
| 48 — `CRM-081` | `supabase/migrations/0048_snooze_fils.sql` | Tranche 2 c du sommeil : le sommeil d'un **fil de messagerie** (`docs/SPEC-cards.md` §16.14). Ajoute `app.cle_fil(text[], text)` (`immutable`, racine RFC 5322 d'un fil), l'index d'expression `mail_messages_cle_fil_idx`, la table `public.mail_thread_snoozes` (clé primaire `(workspace_id, thread_key)`, `snoozed_until` non nulle, `snoozed_by` FK `profiles` `ON DELETE SET NULL`), sa RLS et son unique politique de lecture, `app.fil_lisible(uuid, text)`, et les deux RPC `SECURITY DEFINER` `public.snooze_thread(uuid, text, timestamptz)` et `public.wake_thread(uuid, text)`. **Aucune colonne n'est ajoutée à `mail_messages`** ; aucune table existante n'est modifiée. | Migrations 24 (`mail_messages`), 25 (`app.peut_voir_message`) et 1 (`workspaces`, `profiles`, `app.set_updated_at`). | **PURE ADDITION : aucune écriture existante ne change de comportement, et aucun appelant n'est cassé** — le produit n'appelait ni ne lisait rien de ce qui est créé ici. **UN POINT DE SÛRETÉ À NE PAS MANQUER** : les `alter default privileges` de la plateforme accordent `all privileges` à `anon` et `authenticated` sur toute table créée dans `public` — MESURÉ le 2026-08-19. La migration referme cette porte par `revoke all … from anon, authenticated` avant ses `grant` nominatifs ; **une application partielle qui s'arrêterait entre la création de la table et ce `revoke` laisserait `mail_thread_snoozes` ouverte en écriture à un appelant anonyme**. Appliquer la migration ENTIÈRE, dans une seule transaction, et vérifier les privilèges après coup. Retour arrière : `drop function if exists public.snooze_thread(uuid, text, timestamptz), public.wake_thread(uuid, text); drop table if exists public.mail_thread_snoozes; drop index if exists public.mail_messages_cle_fil_idx; drop function if exists app.fil_lisible(uuid, text), app.cle_fil(text[], text);` **Ce que le retour arrière REND** : les états de sommeil de fil déjà posés sont perdus avec la table. **RÉVISÉ LE 2026-08-19 PAR LA TRANCHE 2 e** — la phrase disait « aucun écran ne les lisant encore », et ce n'est plus vrai : l'inbox lit `mail_thread_snoozes` et appelle les deux RPC (`docs/SPEC-cards.md` §16.15). Un retour arrière ferait donc échouer la lecture des fils endormis et les deux gestes de l'inbox ; l'écran retomberait sur « tous les fils éveillés » pour la lecture — `lireFilsEndormis` rend une table vide sur échec —, mais le geste, lui, rendrait un refus `inconnu`. Retirer d'abord la surface, ou l'accepter dégradée le temps du retour arrière. | Vérifier après application que `has_table_privilege('anon','public.mail_thread_snoozes','insert')` rend **false**, que `has_table_privilege('authenticated','public.mail_thread_snoozes','delete')` rend **false**, qu'un membre qui lit un message d'un fil obtient `200` sur `snooze_thread` et que la ligne apparaît, qu'un membre qui ne lit aucun message du fil obtient `400 thread_not_found`, et que `wake_thread` rejoué une seconde fois rend `false` sans refus. |
| 49 — `CRM-082` | `supabase/migrations/0049_objectifs.sql` | Tableau d'objectifs, « la lavagna » (`docs/SPEC-goals.md`, `docs/SCHEMA.md` §9 bis.1 à §9 bis.3). Ajoute les trois tables `public.goal_boards`, `public.goal_blocks` et `public.goal_links`, leurs contraintes de valeur, l'index unique `goal_boards_workspace_name_key` (par workspace, sur la forme normalisée par `app.btrim_blancs`), l'unicité `goal_links_source_target_key`, les deux fonctions de trigger `app.goal_boards_attribuer_position()` et `app.goal_links_verifier_tableau()`, les quatre fonctions d'appui `SECURITY DEFINER` `app.can_read_goal_board`, `app.can_write_goal_board`, `app.can_read_goal_block` et `app.can_write_goal_block`, la RLS et **douze politiques** — quatre par table. **Aucune table existante n'est modifiée, aucune RPC n'est ajoutée** : le client écrit directement dans les trois tables, la règle tenant entièrement dans les politiques. | Migrations 1 (`workspaces`, `profiles`, `app.set_updated_at`), 4 (`channels`), 10 (`app.can_read_channel`, `app.can_write_channel`) et 35 (`app.btrim_blancs`, employée par l'index unique). | **PURE ADDITION : aucune écriture existante ne change de comportement, et aucun appelant n'est cassé** — le produit n'appelait ni ne lisait rien de ce qui est créé ici, et `CRM-082` ne livre AUCUN écran. **LE MÊME POINT DE SÛRETÉ QUE LA MIGRATION 48, ET IL VAUT ICI POUR TROIS TABLES** : les `alter default privileges` de la plateforme accordent `all privileges` à `anon` et `authenticated` sur toute table créée dans `public`. La migration referme cette porte par `revoke all … from anon, authenticated` avant ses `grant` nominatifs ; **une application partielle qui s'arrêterait entre la création d'une table et son `revoke` la laisserait ouverte en écriture à un appelant anonyme**. Appliquer la migration ENTIÈRE, dans une seule transaction, et vérifier les privilèges après coup. Retour arrière : `drop table if exists public.goal_links, public.goal_blocks, public.goal_boards cascade; drop function if exists app.can_read_goal_board(uuid), app.can_write_goal_board(uuid), app.can_read_goal_block(uuid), app.can_write_goal_block(uuid), app.goal_boards_attribuer_position(), app.goal_links_verifier_tableau();` **Ce que le retour arrière REND** : tous les tableaux, blocs et flèches sont perdus avec les tables. Aucun autre objet n'en dépend — `goal_blocks.channel_id` est la seule référence sortante, et elle est `ON DELETE SET NULL`, donc supprimer un channel ne dépend d'aucune de ces tables. | Vérifier après application que `has_table_privilege('anon','public.goal_boards','insert')` rend **false** — et de même pour `goal_blocks` et `goal_links` —, que `select count(*) from pg_policies where tablename like 'goal%'` rend **12**, que les quatre fonctions d'appui sont `prosecdef` avec `search_path=""`, qu'un `viewer` obtient **403 / 42501** sur un `POST` de chacune des trois tables, et qu'un membre pouvant écrire qui ne détient que la LECTURE d'un channel obtient **403** en posant un bloc lié à ce channel, tout en pouvant **retirer** un lien existant (asymétrie du `using` et du `with check`, `docs/SPEC-goals.md` §4.2). |
| 50 — `CRM-084` | `supabase/migrations/0050_budgets.sql` | Enveloppes budgétaires d'un track (`docs/SPEC-costs.md` §2 et §3, `docs/SCHEMA.md` §9 bis.4 et §9 bis.5). Ajoute les deux tables `public.budgets` et `public.budget_occurrences`, leurs contraintes de valeur, l'index unique **PARTIEL** `budgets_track_name_ouvert_key` (`where closed_at is null`, sur la forme normalisée par `app.btrim_blancs`) — l'unicité du nom ne porte donc QUE sur les budgets ouverts, à la différence de celle de `goal_boards` —, l'unicité totale `budget_occurrences_budget_label_key`, les trois fonctions de trigger `app.budgets_attribuer_position()`, `app.budget_occurrences_verifier_recurrence()` et `app.budgets_verifier_recurrence()`, les deux fonctions d'appui `SECURITY DEFINER` `app.can_read_budget` et `app.can_write_budget`, la RLS et **huit politiques** — quatre par table. **Aucune table existante n'est modifiée, aucune RPC n'est ajoutée** : le client écrit directement dans les deux tables, la règle tenant entièrement dans les politiques — `app.can_read_track` pour la lecture, `app.is_workspace_admin` pour l'écriture. | Migrations 1 (`workspaces`, `profiles`, `app.set_updated_at`, `app.is_workspace_admin`), 3 (`tracks`), 10 (`app.can_read_track`) et 35 (`app.btrim_blancs`, employée par les deux index uniques). | **PURE ADDITION : aucune écriture existante ne change de comportement, et aucun appelant n'est cassé** — le produit n'appelait ni ne lisait rien de ce qui est créé ici, et `CRM-084` tranche 1 ne livre AUCUN écran. **LE MÊME POINT DE SÛRETÉ QUE LES MIGRATIONS 48 ET 49** : les `alter default privileges` de la plateforme accordent `all privileges` à `anon` et `authenticated` sur toute table créée dans `public`. La migration referme cette porte par `revoke all … from anon, authenticated` avant ses `grant` nominatifs ; **une application partielle qui s'arrêterait entre la création d'une table et son `revoke` la laisserait ouverte en écriture à un appelant anonyme**. Appliquer la migration ENTIÈRE, dans une seule transaction, et vérifier les privilèges après coup. Retour arrière : `drop table if exists public.budget_occurrences, public.budgets cascade; drop function if exists app.can_read_budget(uuid), app.can_write_budget(uuid), app.budgets_attribuer_position(), app.budget_occurrences_verifier_recurrence(), app.budgets_verifier_recurrence();` **Ce que le retour arrière REND** : tous les budgets et toutes les occurrences sont perdus avec les tables, donc l'historique des enveloppes et de leurs clôtures. Aucun autre objet n'en dépend AUJOURD'HUI ; **cela cessera d'être vrai avec `CRM-085`**, dont `card_costs.budget_id` sera `ON DELETE RESTRICT` : à partir de cette migration-là, le retour arrière ci-dessus emportera aussi les lignes de coût par la cascade, et devra être précédé du sien. | Vérifier après application que `has_table_privilege('anon','public.budgets','insert')` rend **false** — et de même pour `budget_occurrences` —, que `select count(*) from pg_policies where tablename in ('budgets','budget_occurrences')` rend **8**, que les deux fonctions d'appui sont `prosecdef` avec `search_path=""`, qu'un membre `business_developer` obtient **403 / 42501** sur un `POST` de `budgets` alors qu'il ÉCRIT les cards du même track, que la même personne obtient **200 avec zéro ligne** sur un `PATCH` de clôture — les deux formes du refus, et elles ne sont pas interchangeables —, et qu'une occurrence posée sur un budget `is_recurrent = false` obtient **400 / 23514**. |
| 51 — `CRM-085` | `supabase/migrations/0051_card_costs.sql` | Lignes de coût d'une affaire (`docs/SPEC-costs.md` §2.3 et §3, `docs/SCHEMA.md` §9 bis.6). Ajoute la table `public.card_costs`, sa contrainte de forme `card_costs_label_check`, ses trois index — dont `card_costs_sans_reel_idx`, **partiel** `where actual_cost is null`, qui sert l'onglet « À saisir » du §4.8 —, la fonction de trigger `app.card_costs_verifier_rattachement()` (récurrence dans les deux sens, appartenance de l'occurrence au budget, refus des clôtures à l'insertion **et** au changement de rattachement), la fonction de trigger `app.budgets_verifier_recurrence_lignes()` posée **sur `budgets`**, la fonction d'appui `SECURITY DEFINER` `app.budget_est_ouvert(uuid)`, la RLS et **quatre politiques**. **Aucune table existante n'est modifiée**, mais un trigger est AJOUTÉ sur `public.budgets` : `before update of is_recurrent`, il cohabite avec `budgets_verifier_recurrence` de la migration 50 et refuse de rendre récurrent un budget qui porte déjà des lignes. **Aucune RPC** : le client écrit directement dans la table. | Migrations 11 (`cards`, `app.can_read_card`), 13 (`app.can_write_card`), 35 (`app.btrim_blancs`) et **50** (`budgets`, `budget_occurrences`, `app.can_read_budget`). | **PURE ADDITION côté données** : aucune ligne existante n'est réécrite, et `CRM-085` tranche 1 ne livre AUCUN écran. **DEUX POINTS DE SÛRETÉ.** (1) Le même que les migrations 48 à 50 : les `alter default privileges` de la plateforme accordent `all privileges` à `anon` et `authenticated` sur toute table créée dans `public` ; la migration referme la porte par `revoke all … from anon, authenticated` avant ses `grant` nominatifs, donc **appliquer la migration ENTIÈRE, dans une seule transaction**. (2) Le trigger ajouté sur `budgets` **restreint un geste jusqu'ici libre** : passer `is_recurrent` de faux à vrai échoue désormais en `23514` si le budget porte des lignes de coût. Aucune donnée de production n'est concernée tant que `card_costs` est vide, mais un appelant qui automatiserait ce basculement doit être recensé avant application. Retour arrière : `drop table if exists public.card_costs cascade; drop function if exists app.card_costs_verifier_rattachement(), app.budgets_verifier_recurrence_lignes(), app.budget_est_ouvert(uuid);` — le `drop function … cascade` n'est PAS nécessaire, les triggers tombant avec la table pour le premier et étant explicitement supprimés pour le second. **Ce que le retour arrière REND** : toutes les lignes de coût sont perdues, donc la dépense constatée de chaque affaire. **Et il DOIT précéder celui de la migration 50** : `card_costs.budget_id` étant `on delete restrict`, le `drop table … budgets cascade` de la 50 emporterait sinon les lignes de coût par la cascade de la suppression de table. | Vérifier après application que `has_table_privilege('anon','public.card_costs','insert')` rend **false**, que `select count(*) from pg_policies where tablename = 'card_costs'` rend **4**, que `app.budget_est_ouvert` est `prosecdef` avec `search_path=""`, qu'un `POST` de ligne sur un budget **clôturé** rend **400 / 23514** — le trigger `BEFORE INSERT` s'exécute **avant** le `WITH CHECK` de la politique, mesuré, et c'est donc son message que le client reçoit, qu'un `PATCH` d'`actual_cost` sur ce même budget clos rend **200** — c'est la frontière du §2.3, et les deux résultats doivent différer —, qu'un `PATCH` de `budget_id` sur cette même ligne rend **400 / 23514**, et qu'une ligne dont la card est lisible mais le budget non lisible rend **200 avec zéro ligne**. |
| 52 — `CRM-086` | `supabase/migrations/0052_couts_a_saisir.sql` | Colonne calculée du droit d'écriture d'une ligne de coût (`docs/SPEC-costs.md` §4.8.1, `docs/SCHEMA.md` §9 bis.8). Ajoute **une seule fonction**, `public.reel_saisissable(public.card_costs) returns boolean`, `stable` et **`security invoker`**, dont le corps est `select app.can_write_card(ligne.card_id)`. C'est une **colonne calculée** au sens de PostgREST : exposée comme une colonne de plus de `card_costs`, elle se demande dans le même `select` et n'ajoute aucun aller-retour. Elle existe pour que l'onglet « À saisir » du §4.8 puisse rendre une ligne lisible mais non écrivable **en lecture seule avec son motif**, ce qui exige de connaître le droit AVANT de rendre le champ. **Aucune table n'est créée ni modifiée, aucune politique n'est touchée, aucun trigger n'est posé, aucune RPC n'est ajoutée.** | Migrations 13 (`app.can_write_card`) et **51** (`public.card_costs`, dont le type composite est l'argument de la fonction). | **PURE ADDITION, ET LA PLUS ÉTROITE DU DÉPÔT** : une fonction en lecture seule qui ne rend qu'un booléen sur une ligne que la RLS a **déjà** consentie — une ligne que l'appelant ne lit pas n'est pas rendue, et sa colonne calculée ne l'est donc pas non plus. Aucun `revoke` de table n'est en jeu, aucune écriture existante ne change de comportement, aucun appelant n'est cassé. **LE SEUL POINT DE SÛRETÉ, ET IL EST CRITIQUE : la fonction doit rester `SECURITY INVOKER`.** En `SECURITY DEFINER`, elle répondrait pour le propriétaire de la fonction — `postgres` — et rendrait donc `true` à **tout appelant**, y compris à un `viewer` ; l'onglet afficherait alors des champs de saisie dont chaque envoi serait refusé, et le §4.8 lirait à l'envers. La migration ne pose aucun `security definer` et aucun `set search_path` : le corps ne cite qu'une fonction pleinement qualifiée. **Après un `create or replace` en production, notifier PostgREST** — `notify pgrst, 'reload schema'` — sans quoi la colonne calculée reste invisible au cache de schéma jusqu'au prochain redémarrage du service `rest`. Retour arrière : `drop function if exists public.reel_saisissable(public.card_costs);` **Ce que le retour arrière REND** : rien — aucune donnée n'est portée par cette fonction. Il **casse** en revanche la lecture de l'onglet « À saisir », dont le `select` cite la colonne : PostgREST rendrait `400 / PGRST202`. Le retour arrière de la migration 52 exige donc de retirer l'onglet du même coup, ou de le précéder du retour arrière du déploiement de la webapp. | Vérifier après application que `select prosecdef, provolatile from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and proname = 'reel_saisissable'` rend **`false`** et **`s`** — `prosecdef` vrai serait la faute décrite ci-contre —, que `has_function_privilege('anon', 'public.reel_saisissable(public.card_costs)', 'execute')` rend **true**, puis, avec des jetons réels : qu'un appelant qui ÉCRIT l'affaire obtient `reel_saisissable = true` sur ses lignes, qu'un `viewer` obtient **`false`** sur les lignes qu'il lit, et qu'il n'obtient **aucune ligne** pour une affaire dont il ne lit pas le budget — la double condition du §3.1, inchangée par cette migration. |
| 53 — `CRM-062` | `supabase/migrations/0053_cards_figees.sql` | La notion de **card figée** descend en base (`docs/SPEC-relances.md` §2 et §3, `docs/SCHEMA.md` §9 bis.9). Ajoute **une seule fonction**, `public.cards_figees() returns table (…)`, `stable`, `set search_path to ''` et **`security invoker`**. Elle rend les affaires de l'appelant restées dans leur étape au-delà du seuil de relance de cette étape — `coalesce(workflow_steps.stale_after_days, workflow_nodes_catalog.default_stale_after_days)` —, hors cards archivées, en corbeille ou en sommeil. **Aucune table n'est créée ni modifiée, aucune politique n'est touchée, aucun trigger n'est posé, aucun job n'est enregistré, aucun email ne part.** | Migrations 12 (`cards`), 9 (`workflow_steps`, `workflow_nodes_catalog`), 13 (`app.can_read_card`) et 44 (`cards.snoozed_until`). | **PURE ADDITION EN LECTURE SEULE.** Aucune écriture existante ne change de comportement, aucun appelant n'est cassé. **DEUX POINTS DE SÛRETÉ, ET ILS SONT MESURÉS.** *Premier* : la fonction doit rester `SECURITY INVOKER` — en `DEFINER`, elle répondrait pour `postgres`, qui traverse toute la RLS, et rendrait à chaque appelant les affaires figées de **tout le monde**, droits fins de `CRM-012` compris. C'est une fuite, pas une commodité. *Second* : `anon` doit être révoqué **nommément**. `pg_default_acl` porte `alter default privileges in schema public … on functions to anon` : toute fonction neuve de `public` naît avec `anon=X`, et `revoke … from public` ne retire rien à un rôle nommé. La première écriture de cette migration ne révoquait que `public`, et l'appelant anonyme obtenait `200 []` au lieu de `401`. **Après un `create or replace` en production, notifier PostgREST** — `notify pgrst, 'reload schema'` — sans quoi `rpc/cards_figees` rend `404 / PGRST202` jusqu'au prochain redémarrage du service `rest`. Retour arrière : `drop function if exists public.cards_figees();` **Ce que le retour arrière REND** : rien — aucune donnée n'est portée par cette fonction, et aucun écran ne la lit à ce jour (la tranche 3 n'est pas livrée). | Vérifier après application que `select prosecdef, provolatile from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and proname = 'cards_figees'` rend **`false`** et **`s`** — `prosecdef` vrai serait la fuite décrite ci-contre —, que `has_function_privilege('anon', 'public.cards_figees()', 'execute')` rend **`false`** et que les mêmes appels pour `authenticated` et `service_role` rendent **`true`**, puis, avec des jetons réels : qu'un appelant obtient ses affaires figées et **zéro ligne** pour un channel qui lui est fermé, et qu'un appel anonyme rend **`401` / `42501`**. |
| 54 — `CRM-062` | `supabase/migrations/0054_relances_automatiques.sql` | La **relance automatique** des cards figées (`docs/SPEC-relances.md` §9, `docs/SCHEMA.md` §9 bis.10). Trois choses, et rien d'autre : le `card_events_type_check` passe de **quatorze à quinze** valeurs avec `stalled` — **RÉVISÉE le 2026-08-29** : sa convergence reçoit la SECONDE garde d'INC-144, présente sur les huit autres migrations qui réécrivent cette contrainte et omise ici au motif, vrai à l'époque et faux depuis la migration 70, qu'elle posait le vocabulaire le plus large du dépôt ; sans elle, une base PEUPLÉE portant un `mail_unclassified` ou un `contact_linked` et une contrainte réduite faisait **rétrécir** le vocabulaire, le rejeu du répertoire échouait ici en `23514` et les migrations 55 à 70 restaient non appliquées (INC-239). La révision ne touche aucune donnée et ne relâche aucune contrainte : elle ajoute une condition d'abstention. Une production déjà migrée n'a RIEN à appliquer de ce fait ; `app.relancer_cards_figees() returns integer` est créée, `volatile`, `security definer` propriétaire `postgres`, `set search_path to ''`, privilèges **révoqués des quatre rôles clients** ; le job `pg_cron` **`p2enjoy-relances-cards-figees`** est enregistré à `23 3 * * *`, base et rôle `postgres`. La fonction **appelle** `public.cards_figees()` au lieu de recopier son prédicat, et inscrit un `stalled` par **entrée dans l'étape** — `not exists (stalled avec created_at >= cards.entered_step_at)`. **Aucune table n'est créée ni modifiée, aucune colonne n'est ajoutée, aucune politique n'est touchée, aucun trigger n'est posé, aucune route n'est ajoutée, aucun email ne part.** | Migrations 16 (`card_events`, `app.card_event_ecrire`), 18 (`pg_cron`, extension et préchargement), 44 (les quatorze valeurs du `CHECK`) et **53** (`public.cards_figees`, que la fonction appelle). | **ADDITION, MAIS ELLE ÉCRIT** — c'est la première migration de `CRM-062` qui produise des lignes. **TROIS POINTS DE SÛRETÉ.** *Premier* : la contrainte est **remplacée**, jamais « ajoutée si absente ». Un rétrécissement manuel du vocabulaire en production est ainsi réparé ; un `add constraint` conditionnel l'aurait constaté sans le corriger. **PRÉCISÉ le 2026-08-29 (INC-239)** : la réparation n'a lieu que si les événements déjà écrits sont compatibles avec les quinze valeurs de cette migration. Sinon elle s'abstient, et c'est la migration **70** — qui connaît les dix-neuf valeurs — qui répare. Sans cette abstention, la « réparation » aurait été un rétrécissement que les lignes postérieures violent. *Deuxième* : les privilèges de la fonction sont révoqués des **quatre** rôles nommément — `revoke … from public` ne retire rien à un rôle nommé, point de sûreté payé par la migration 53. Un client ne doit pas pouvoir déclencher une relance. *Troisième* : **la cadence d'amorçage à `10 seconds` est TRANSITOIRE.** Le premier passage la promeut lui-même à `23 3 * * *`, dans la même transaction que ses écritures ; si la promotion échoue, le passage entier échoue et `cron.job_run_details` le dit. Une production qui constaterait le job encore à dix secondes plus d'une minute après la migration doit être considérée comme **en panne**, pas comme lente. Retour arrière : `select cron.unschedule('p2enjoy-relances-cards-figees'); drop function if exists app.relancer_cards_figees();` **Ce que le retour arrière NE REND PAS** : les événements `stalled` déjà écrits **restent** — ce sont des faits d'histoire, et `card_events` est immuable. Le `CHECK` conserve donc ses quinze valeurs ; le rétrécir invaliderait des lignes existantes. `pg_cron` n'est pas désinstallé : le heartbeat de `CRM-017` y vit. | Vérifier après application que `select count(*) from cron.job where jobname = 'p2enjoy-relances-cards-figees'` rend **1**, que sa `schedule` est **`23 3 * * *`** — et non `10 seconds` — au plus une minute après, que `cron.job_run_details` porte une ligne **`succeeded`** pour ce job, que `has_function_privilege('authenticated', 'app.relancer_cards_figees()', 'execute')` rend **`false`** ainsi que pour `anon` et `service_role`, que `pg_get_constraintdef` du `card_events_type_check` cite bien **`stalled`**, puis que les événements produits portent `actor_id` **nul** et un `payload` aux **deux** seules clés `seuil_jours` et `retard_jours`. |
| 55 — `CRM-063` | `supabase/migrations/0055_modeles_emails.sql` | Le **modèle d'email** (`docs/SPEC-modeles-emails.md` §2, `docs/SCHEMA.md` §7). Ajoute la table `public.mail_templates`, ses trois contraintes de borne, ses **deux contraintes de variables**, son index unique d'expression `mail_templates_workspace_name_key` sur `(workspace_id, app.btrim_blancs(name))`, son index de liste, le trigger `mail_templates_set_updated_at`, la RLS et **quatre politiques** ; ajoute les deux fonctions `immutable` `app.mail_template_variables()` et `app.mail_template_variables_inconnues(text)`. **Aucune table existante n'est modifiée, aucune politique, aucun privilège et aucun trigger d'une autre unité n'est touché, aucune RPC n'est ajoutée, aucun email ne part.** `mail_outbound_identities.signature_html` reste en particulier exactement dans l'état où `CRM-053` l'a laissée. | Migrations 5 (`workspaces`, `profiles`, `app.is_workspace_member`, `app.workspace_role`), 35 (`app.btrim_blancs`) et l'existence de `app.set_updated_at()`. | **PURE ADDITION** : aucune ligne existante n'est réécrite, aucun appelant n'est cassé, et la tranche 1 ne livre AUCUN écran. **UN POINT DE SÛRETÉ, le même que les migrations 48 à 54** : les `alter default privileges` de la plateforme accordent `all privileges` à `anon` et `authenticated` sur toute table créée dans `public`, et `EXECUTE` à `anon` sur toute fonction neuve de `public` — la migration referme les deux portes par des `revoke` **nominatifs** avant ses `grant`, donc **appliquer la migration ENTIÈRE, dans une seule transaction**. Les deux fonctions sont délibérément attribuées aux trois rôles clients : elles ne divulguent rien, la liste des variables étant destinée au manuel, et la contrainte doit pouvoir s'évaluer sous le rôle qui écrit. Retour arrière : `drop table if exists public.mail_templates cascade; drop function if exists app.mail_template_variables_inconnues(text); drop function if exists app.mail_template_variables();` — dans cet ordre, les contraintes appelant les fonctions. **Ce que le retour arrière REND** : tous les modèles d'email sont perdus. Rien d'autre n'en dépend tant que la tranche 4 n'est pas livrée. | Vérifier après application que `has_table_privilege('anon','public.mail_templates','insert')` rend **false**, que `select count(*) from pg_policies where tablename = 'mail_templates'` rend **4**, que `cardinality(app.mail_template_variables())` rend **12**, que les deux fonctions sont `provolatile = 'i'` — sans quoi les contraintes n'auraient pas pu être créées —, puis, avec des jetons réels : qu'un `POST` portant `{{card.titel}}` rend **400 / 23514** en nommant `mail_templates_subject_variables` ou `mail_templates_body_variables`, qu'un `viewer` reçoit **403 / 42501** sur un `POST` et **200 avec zéro ligne** sur un `PATCH`, et que l'anonyme reçoit **200 []** sur la lecture — un `401` signalerait que la politique de lecture a été refermée à `anon` et que le refus a cessé d'être un filtrage. |
| 56 — `CRM-063` | `supabase/migrations/0056_rendu_modeles_emails.sql` | Le **rendu** d'un modèle d'email (`docs/SPEC-modeles-emails.md` §8). Ajoute `app.mail_template_substituer(text, jsonb)` — `immutable` — et `public.rendre_modele_email(uuid, uuid, uuid, uuid)` — `stable`, **`security invoker`** —, qui rend `subject`, `body_text` et `variables_nulles`. **Aucune table, aucune colonne, aucune politique, aucun privilège et aucun trigger d'une autre unité n'est touché, aucun email ne part, aucun écran n'est livré.** `mail_outbound_identities.signature_html` reste exactement dans l'état où `CRM-053` l'a laissée (INC-215). | Migration 55 (`public.mail_templates`, `app.mail_template_variables()`), et l'existence de `cards`, `channels`, `workflow_steps`, `workflow_nodes_catalog`, `contacts`, `organizations`, `mail_outbound_identities` avec leur RLS. | **PURE ADDITION** : aucune ligne existante n'est réécrite et aucun appelant n'est cassé. **LE POINT DE SÛRETÉ DES MIGRATIONS 48 À 55 S'APPLIQUE ENCORE** : les `alter default privileges` de la plateforme accordent `EXECUTE` à `anon` sur toute fonction neuve de `public`, et la migration referme la porte par un `revoke ... from public, anon` **nominatif** avant son `grant` — donc **appliquer la migration ENTIÈRE, dans une seule transaction**. `public.rendre_modele_email` est délibérément **fermée à `anon`**, contrairement aux deux fonctions de la 55 : un appelant anonyme ne lit aucune affaire, et son refus doit être un `401` de privilège. Retour arrière : `drop function if exists public.rendre_modele_email(uuid, uuid, uuid, uuid); drop function if exists app.mail_template_substituer(text, jsonb);` — dans cet ordre, la première appelant la seconde. **Ce que le retour arrière REND** : plus aucun modèle ne se rend ; les modèles eux-mêmes sont intacts, la migration 55 étant indépendante. | Vérifier après application que `prosecdef` de `public.rendre_modele_email` rend **false** — une fonction `security definer` lirait tout, pour tout le monde —, que `provolatile` rend **`s`**, que `has_function_privilege('anon','public.rendre_modele_email(uuid, uuid, uuid, uuid)','execute')` rend **false**, puis, avec des jetons réels : que l'anonyme reçoit **401 / 42501**, qu'un appelant qui ne lit pas l'affaire visée reçoit **200 et `[]`** — jamais une erreur, et **indiscernable** d'un identifiant inconnu —, et qu'un modèle appliqué à une affaire sans montant rend le trou **vide** en nommant `card.amount` dans `variables_nulles`. |
| 57 — `CRM-063` | `supabase/migrations/0057_guichet_variables_modeles.sql` | Le **guichet public** de la liste fermée des variables (`docs/SPEC-modeles-emails.md` §9.3, `docs/SCHEMA.md` §7). Ajoute `public.mail_template_variables()` — `immutable`, **`security invoker`** —, qui **DÉLÈGUE** à `app.mail_template_variables()` et ne redéclare rien. **Aucune table, aucune colonne, aucune politique, aucune règle et aucun trigger n'est touché ; aucun email ne part.** Motif mesuré : `PGRST_DB_SCHEMAS` vaut `public,storage,graphql_public`, si bien que le schéma `app` n'est pas exposé et que l'écran de la sous-tranche 2b ne peut pas atteindre la source unique. | Migration 55 (`app.mail_template_variables()`). | **PURE ADDITION** : aucune ligne existante n'est réécrite et aucun appelant n'est cassé. **LE POINT DE SÛRETÉ DES MIGRATIONS 48 À 56 S'APPLIQUE ENCORE** : les `alter default privileges` de la plateforme accordent `EXECUTE` à `anon` sur toute fonction neuve de `public`, et la migration referme la porte par un `revoke ... from public, anon` **nominatif** avant son `grant` — donc **appliquer la migration ENTIÈRE, dans une seule transaction**. Retour arrière : `drop function if exists public.mail_template_variables();`. **Ce que le retour arrière REND** : la palette de variables de l'écran des modèles devient muette et le dit ; les modèles, leur validation et leur rendu sont intacts, la fonction déléguée étant indépendante. | Vérifier après application que `public.mail_template_variables() = app.mail_template_variables()` rend **true** — c'est l'assertion qui prouve que le guichet DÉLÈGUE au lieu de recopier —, que `provolatile` rend **`i`**, que `prosecdef` rend **false**, que `has_function_privilege('anon','public.mail_template_variables()','execute')` rend **false**, puis, avec des jetons réels : que l'anonyme reçoit **401 / 42501**, et que la lectrice et l'administratrice reçoivent la **même** liste de douze noms. |
| 58 — `CRM-063` | `supabase/migrations/0058_signature_identite_sortante.sql` | **LA SIGNATURE** (`docs/SPEC-modeles-emails.md` §10, `docs/SCHEMA.md` §7). **RENOMME** `public.mail_outbound_identities.signature_html` en **`signature_text`**, lui ajoute la borne `mail_outbound_identities_signature_borne` (2000 caractères) et repose son `grant select` de colonne ; ajoute `app.mail_corps_signe(text, text)` — `immutable`, `security invoker` ; **REDÉFINIT** `public.upsert_mail_outbound_identity` (paramètre `p_signature_html` renommé `p_signature_text`, et son `coalesce` remplacé par TROIS états) et `public.queue_outbound_email` (septième refus `body_required`, et corps stocké SIGNÉ). Aucune table n'est créée, aucune politique et aucun trigger d'une autre unité n'est touché. | Migrations 23 et 33 (`mail_outbound_identities` et son chemin d'écriture), 30 (`mail_outbox`, `queue_outbound_email`), 35 (`app.btrim_blancs`). | **CE N'EST PAS UNE PURE ADDITION, et c'est la PREMIÈRE migration du dépôt à renommer une colonne.** Trois précautions, toutes MESURÉES le 2026-08-25. **1.** Le renommage est possible SANS PERTE parce que la colonne est nulle partout, sans contrainte, sans vue dépendante et sans lecteur applicatif — vérifier ces quatre points en production AVANT d'appliquer, et si une signature y a été écrite entre-temps, elle est **conservée** par le renommage, qui ne touche pas les données. **2.** Les migrations **23 et 33 sont modifiées dans le même changement**, et il faut les réappliquer : le `grant select (…)` de la 23 nommait la colonne — `ERROR: column "signature_html" … does not exist` au rejeu —, et `create or replace function` REFUSE de changer le nom d'un paramètre d'entrée, les deux migrations retirant désormais la fonction avant de la reposer. **3.** Un privilège de colonne SUIT le renommage : aucune base ne perd le sien entre la 23 et la 58. **Appliquer la migration ENTIÈRE, dans une seule transaction.** Retour arrière : `alter table public.mail_outbound_identities drop constraint if exists mail_outbound_identities_signature_borne; alter table public.mail_outbound_identities rename column signature_text to signature_html;` puis **réappliquer les migrations 23, 30 et 33 dans leur version antérieure** — ce sont elles qui reposent les deux fonctions. **Ce que le retour arrière REND** : les signatures cessent d'être ajoutées aux corps mis en file, les corps DÉJÀ en file restant signés ; le refus `body_required` disparaît et un corps vide redevient refusé par `mail_outbox_corps`, avec le même `SQLSTATE`. | Vérifier après application que la colonne `signature_text` existe et que `signature_html` n'existe plus, que `mail_outbound_identities_signature_borne` est présente, que `has_column_privilege('authenticated','public.mail_outbound_identities','signature_text','select')` rend **true** et la même pour `anon` **false**, que `app.mail_corps_signe('a', null)` rend **`a`** et que `app.mail_corps_signe('a', 'b')` rend **`a\n\n-- \nb`** — l'espace du séparateur comprise —, puis, avec des jetons réels : qu'un `select=signature_html` rend **400 / 42703** (le cache de schéma a été propagé), qu'un appel portant `p_signature_text: ""` ramène la colonne à **`null`**, et qu'une mise en file depuis une identité qui signe stocke le corps **signé**. |
| 59 — `CRM-063` | `supabase/migrations/0059_sequences_relance.sql` | La **séquence de relance** et ses paliers (`docs/SPEC-modeles-emails.md` §11, `docs/SCHEMA.md` §7). Ajoute **deux tables** — `public.mail_sequences` et `public.mail_sequence_steps` —, leurs contraintes, leurs huit politiques RLS et leurs privilèges ; ajoute à `public.mail_templates` un index unique `(id, workspace_id)`, **seul objet existant touché**. Aucune fonction, aucun trigger et aucune politique d'une autre unité n'est modifié. La clé `mail_sequence_steps_template_id_fkey` est `ON DELETE RESTRICT` : **un modèle d'email employé par un palier cesse d'être supprimable**, et le refus est un `23503` — `409` par la route. | Migration 55 (`mail_templates`), 35 (`app.btrim_blancs`), et le trigger `app.set_updated_at()`. | **PURE ADDITION, à une réserve près qui doit être dite.** L'index ajouté à `mail_templates` n'ajoute aucune règle — `id` y est déjà unique seul — et ne refuse donc aucune écriture qui passait avant. En revanche, **dès qu'un palier référence un modèle, la suppression de ce modèle est refusée** : un exploitant qui supprimait des modèles par script doit s'attendre au `23503`. Aucune donnée n'est modifiée, aucune colonne n'est renommée. **Les clés étrangères du palier sont posées par `alter table` et NON en ligne**, et c'est mesuré : `create table if not exists` est un no-op sur une table existante, si bien qu'une règle déclarée en ligne ne serait jamais réparée sur une base déjà migrée. La migration est **rejouable**, ce que le harnais vérifie en l'appliquant trois fois de suite — ses deux contraintes uniques `(id, workspace_id)` sont posées **conditionnellement**, un `drop constraint if exists` y échouant dès le deuxième passage parce que les clés composites en dépendent. | Vérifier après application que `public.mail_sequences` et `public.mail_sequence_steps` existent, que `relrowsecurity` est **vrai** sur les deux et que `pg_policies` en compte **quatre** par table ; que `mail_sequence_steps_sequence_position_key` porte `condeferrable = true` et `condeferred = false` ; que la suppression d'un `mail_templates` employé par un palier rend **`23503`** et que celle d'un modèle libre passe ; puis, avec des jetons réels, qu'un `GET` anonyme sur les deux routes rend **`200 []`** et qu'un `POST` anonyme rend **`401 / 42501`**. |
| 60 — `CRM-063` | `supabase/migrations/0060_armement_sequences.sql` | L'**armement et l'exécution** des séquences (`docs/SPEC-modeles-emails.md` §12, `docs/SCHEMA.md` §7). Ajoute **une table** — `public.card_sequence_enrollments` —, ses contraintes, son **index unique PARTIEL** sur `(card_id) where status = 'active'`, son unique politique de LECTURE et ses privilèges ; ajoute `app.mail_outbox_inserer(...)`, `public.armer_sequence_relance(uuid, uuid, uuid)`, `public.interrompre_sequence_relance(uuid)` et `app.executer_sequences_relance()` ; enregistre le job `p2enjoy-sequences-relance` ; ajoute à `public.cards` un index unique `(id, workspace_id)`. **REDÉFINIT `public.queue_outbound_email`** : ses SEPT refus, leur ordre et leurs `SQLSTATE` sont INCHANGÉS, seule son insertion est déléguée à la porte extraite. | Migrations 30 et 58 (`mail_outbox`, `queue_outbound_email`), 59 (`mail_sequences`, `mail_sequence_steps`), 53 (`public.cards_figees()`), 56 (`public.rendre_modele_email`), 11 (`cards`), et le trigger `app.set_updated_at()`. | **ADDITION, avec DEUX conséquences qui doivent être dites.** **1. UN JOB QUOTIDIEN NOUVEAU SE MET À TOURNER**, `p2enjoy-sequences-relance`, cadence d'amorçage `10 seconds` promue à `41 3 * * *` par son premier passage. Tant qu'aucune inscription n'est armée, il ne fait RIEN — le vérifier avant d'appliquer en production, `select count(*) from public.card_sequence_enrollments` devant rendre **0** sur une base qui n'a jamais porté cette table. **2. `queue_outbound_email` EST REDÉFINIE** : le chemin d'envoi humain passe désormais par `app.mail_outbox_inserer`. Le corps stocké reste le corps SIGNÉ et aucun refus ne bouge, mais **la fonction doit être redéployée entièrement**. Les clés étrangères de la nouvelle table sont posées par `alter table` et NON en ligne (leçon de la migration 59). L'index ajouté à `cards` n'ajoute aucune règle — `id` y est déjà unique seul. **Retour arrière** : `select cron.unschedule('p2enjoy-sequences-relance');` puis `drop table public.card_sequence_enrollments;`, `drop function public.armer_sequence_relance(uuid,uuid,uuid);`, `drop function public.interrompre_sequence_relance(uuid);`, `drop function app.executer_sequences_relance();`, et **réappliquer la migration 58** — c'est elle qui repose `queue_outbound_email` dans sa version qui insère elle-même. `app.mail_outbox_inserer` peut rester : elle n'est alors appelée par personne. **Ce que le retour arrière REND** : aucune relance automatique ne part plus, les inscriptions sont PERDUES avec la table, et les messages déjà mis en file partent normalement. | Vérifier après application que `public.card_sequence_enrollments` existe, que `relrowsecurity` est **vrai** et que `pg_policies` en compte **une** ; que `card_sequence_enrollments_active_unique` porte bien un `indpred` **non nul** — l'index doit être PARTIEL, sans quoi une affaire ne pourrait porter qu'une inscription dans toute son histoire ; que le job `p2enjoy-sequences-relance` est présent et **actif** dans `cron.job`, et que sa minute (**41**) n'est celle d'aucun autre job ; que `has_table_privilege('authenticated','public.card_sequence_enrollments','INSERT')` rend **false** ; puis, avec des jetons réels, qu'un `POST` direct sur `/rest/v1/card_sequence_enrollments` rend **`403 / 42501`**, qu'un armement sur une affaire NON figée rend **`400 / card_not_stalled`**, et qu'un envoi humain par `queue_outbound_email` stocke toujours le corps **signé**. |
| 61 — `CRM-060` | `supabase/migrations/0061_fil_rattachements_contacts.sql` | Tranche 5 des contacts (`docs/SPEC-contacts.md` §19, arbitrage de la décision 517). Porte le vocabulaire de `card_events` de quinze à **dix-huit** valeurs — `contact_linked`, `contact_unlinked`, `contact_role_changed` — sous les DEUX gardes d'INC-144 ; ajoute `app.card_events_apres_maj_contacts()` et **trois triggers** sur `public.card_contacts` (insertion, suppression, `update of role`). | Migrations 16 (`card_events`, `app.card_event_ecrire`) et 45 (`card_contacts`). | **Une contrainte remplacée, une fonction et trois triggers ajoutés ; aucune table, aucune colonne, aucune politique, aucun privilège.** Conséquence à connaître : à partir de cette migration, tout rattachement de contact — y compris par la clé de service, un import ou le seed — écrit une ligne dans `card_events`, table **append-only** dont rien ne peut retirer une ligne. Retour arrière : `drop trigger card_events_apres_ajout_contact on public.card_contacts; drop trigger card_events_apres_retrait_contact on public.card_contacts; drop trigger card_events_apres_role_contact on public.card_contacts; drop function app.card_events_apres_maj_contacts();` — la contrainte élargie peut RESTER, un vocabulaire plus large ne refuse rien, et la rétrécir invaliderait les lignes déjà écrites. | Vérifier après application que `select count(*) from pg_trigger where tgrelid = 'public.card_contacts'::regclass and not tgisinternal` rend **3**, que la contrainte est **`VALID`**, et surtout qu'une SUPPRESSION d'affaire portant un contact réussit : sans la garde du trigger de suppression, la cascade faisait échouer la suppression entière en violation de clé étrangère (mesuré le 2026-08-25). |
| 62 — `CRM-063` | `supabase/migrations/0062_reordonnancement_paliers.sql` | La **RPC de réordonnancement** des paliers d'une séquence (`docs/SPEC-modeles-emails.md` §13.2, §13.3). Ajoute `public.reordonner_paliers_sequence(uuid, uuid[])`, `security invoker`, qui repose les positions dans l'ordre du tableau reçu **en UNE instruction** et rend le nombre de paliers repositionnés. Trois refus : `paliers_requis`, `paliers_dupliques`, `paliers_incomplets`, tous en `23514`. | Migration 59 (`mail_sequence_steps` et sa contrainte de position `deferrable initially immediate`). | **ADDITION PURE : une fonction, et rien d'autre.** Aucune table, aucune colonne, aucune contrainte, aucune politique, aucun privilège de table et aucun trigger n'est touché. **Elle n'émet AUCUN `set constraints`**, et c'est une mesure qui l'a décidé (§13.2) : la contrainte de position étant `deferrable initially immediate`, elle est vérifiée en FIN D'INSTRUCTION, et une permutation complète écrite en une instruction n'a jamais deux lignes en collision à cet instant-là. **`security invoker`** : la fonction n'ouvre AUCUN droit — un appelant que la politique d'écriture de la migration 59 ne consent pas obtient **`0`**, jamais une écriture. **Retour arrière** : `drop function public.reordonner_paliers_sequence(uuid, uuid[]);`. Ce que le retour arrière rend : les paliers restent à leurs positions, et l'écran des séquences ne sait plus les réordonner — aucune donnée n'est perdue. | Vérifier après application que `has_function_privilege('anon', 'public.reordonner_paliers_sequence(uuid, uuid[])', 'EXECUTE')` rend **false** et que le même appel pour `authenticated` rend **true** ; puis, avec des jetons réels, qu'un appel anonyme rend **`401 / 42501`**, qu'un appel d'une lectrice rend **`200` et `0`** en laissant les positions INCHANGÉES, et qu'un tableau ne nommant qu'une partie des paliers rend **`400 / paliers_incomplets`**. |
| 63 — `CRM-064` | `supabase/migrations/0063_mentions_commentaires.sql` | La **mention en base** (`docs/SPEC-notifications.md` §3 à §7). Crée `public.card_comment_mentions` — clé primaire `(comment_id, profile_id)`, trois clés étrangères, un index, un trigger de dérivation à trois refus, trois politiques et ses privilèges —, ajoute l'unicité `card_comments (id, workspace_id)` qu'exige la clé composite, **généralise la chaîne d'accès** par cinq fonctions `app` (`workspace_role_pour`, `resolve_channel_access_pour`, `can_read_channel_pour`, `can_read_card_pour`, `card_du_commentaire`), réécrit les quatre fonctions historiques en délégations d'une ligne, et **RETIRE `card_comments.mentions`**. | Migration 15 (`card_comments`), migration 35 (`app.card_comments_avant_maj`), migrations 2 et 10 (la chaîne d'accès généralisée ici). | **LA SEULE MIGRATION DESTRUCTRICE DE LA SÉRIE, ET ELLE SE GARDE ELLE-MÊME.** Le retrait de `card_comments.mentions` est précédé d'une garde qui **compte les lignes non vides et refuse d'agir** s'il en reste une (`card_comments_mentions_non_vide`) : la migration ne détruit pas ce qu'elle ne sait pas transposer. C'est la garde de la migration 19 pour `require_fields`. **Vérifier ce compte en production AVANT d'appliquer** : `select count(*) from public.card_comments where mentions <> '{}'::uuid[];` doit rendre **0**. S'il rend autre chose, NE PAS APPLIQUER et demander l'arbitrage : les mentions existantes devront être transposées vers la nouvelle relation d'abord. **Les quatre fonctions réécrites sont le point de vigilance n° 2** : elles gouvernent TOUTE la RLS du produit. Elles sont réécrites en délégations strictement équivalentes (`f(x) := f_pour(x, auth.uid())`), et la preuve de non-régression est que `0002_fonctions_autorisation.test.sql` et `0011_droits_fins.test.sql` restent verts **sans modification**. **Retour arrière** : `drop table public.card_comment_mentions;`, puis `alter table public.card_comments add column mentions uuid[] not null default '{}';`, puis réappliquer les migrations 15, 21 et 35 pour restaurer `app.card_comments_avant_maj` dans sa version d'avant `0063`. **ATTENTION, RÉVISÉ le 2026-08-29 par INC-240** : ces trois migrations comparaient `new.mentions` à `old.mentions` dans leurs portes étroites de détachement référentiel, et cette comparaison en a été RETIRÉE — elle décrivait une colonne que `0063` supprime, et tout rejeu s'arrêtant avant `0063` laissait le trigger en `42703` (`docs/SPEC-notifications.md` §7.4.1). Le retour arrière restaure donc la fonction SANS cette comparaison : ses portes restent aussi étroites sur toutes les autres colonnes, mais un détachement référentiel qui modifierait AUSSI `mentions` ne serait plus refusé par elles. Si le retour arrière doit rétablir ce refus, ajouter la comparaison à la main APRÈS avoir recréé la colonne, jamais dans le répertoire — qui ne doit citer aucune colonne supprimée. Enfin, `drop function` sur les cinq fonctions ajoutées après avoir réappliqué les migrations 2, 10 et 11 pour restaurer les quatre déléguées. Ce que le retour arrière rend : les mentions posées depuis l'application sont **perdues** — les prendre en sauvegarde avant toute bascule arrière. | Vérifier après application que `to_regclass('public.card_comment_mentions')` n'est pas nul, que `card_comments` n'a plus de colonne `mentions`, que `has_table_privilege('authenticated', 'public.card_comment_mentions', 'UPDATE')` rend **false**, que `has_function_privilege('authenticated', 'app.can_read_card_pour(uuid, uuid)', 'EXECUTE')` rend **true** et le même pour `anon` **false** ; puis, avec des jetons réels, qu'un `POST` mentionnant un profil sans accès à l'affaire rend **`400 / mention_destinataire_sans_acces`**, qu'un anonyme lisant la table rend **`200 []`** et non une erreur, et qu'un `PATCH` rend **`403 / 42501`**. |
| 64 — `CRM-064` | `supabase/migrations/0064_notifications.sql` | La **notification** (`docs/SPEC-notifications.md` §13 à §16). Crée `public.notifications` — clé primaire technique, trois clés étrangères dont une composite vers `cards (id, workspace_id)`, un `check` fermé sur `type`, deux index dont un **partiel** —, le trigger `AFTER INSERT` **`SECURITY DEFINER`** qui la produit à partir d'une mention, le trigger `BEFORE UPDATE` qui impose la date de lecture, deux politiques et ses privilèges. | Migration 63 (`card_comment_mentions`, et `app.can_read_card` que la politique de lecture appelle), migration 15 (l'unicité `cards (id, workspace_id)` qu'exige la clé composite). | **AUCUNE DESTRUCTION : cette migration n'ajoute que du neuf**, contrairement à la 63. Le point de vigilance est ailleurs — **le trigger producteur est `SECURITY DEFINER` par nécessité mesurée** : en `SECURITY INVOKER`, il s'exécuterait sous `authenticated`, qui n'a aucun privilège `INSERT` sur la table, et **la pose de toute mention échouerait par `42501`**, les deux étant dans la même transaction. Ne jamais le convertir en `INVOKER` « par prudence ». Second point : `grant update (read_at)` est un privilège de **colonne** ; un `grant update` nu ouvrirait `type`, `payload` et `recipient_id` à leur destinataire. **Retour arrière** : `drop table public.notifications cascade;` puis `drop function app.notifications_apres_mention(), app.notifications_avant_maj();`. Le trigger disparaissant avec la table, la pose d'une mention redevient sans conséquence et **rien d'autre n'est affecté** — c'est la contrepartie de l'absence de clé étrangère vers la mention. Ce que le retour arrière rend : les notifications produites depuis l'application sont **perdues**, et elles ne sont **pas reconstituables** depuis les mentions, une mention retirée n'ayant pas effacé la sienne. Les prendre en sauvegarde avant toute bascule arrière. | Vérifier après application que `to_regclass('public.notifications')` n'est pas nul, que `has_table_privilege('authenticated', 'public.notifications', 'INSERT')` rend **false** et le même pour `DELETE`, que le seul privilège `UPDATE` de `authenticated` porte sur la colonne `read_at`, et que la table **appartient** à `supabase_realtime` depuis la migration 65 — cette vérification exigeait le contraire jusqu'au 2026-08-26, et elle est **révisée par livraison**, la migration 65 publiant la table ; puis, avec des jetons réels, qu'un `POST` sur la table rend **`403 / 42501`**, qu'un anonyme la lisant rend **`200 []`** et non une erreur, et surtout qu'une **mention posée par la vraie route fait apparaître une notification** pour la personne désignée — la migration est inutile si la production n'a pas lieu. |
| 65 — `CRM-064` | `supabase/migrations/0065_notifications_temps_reel.sql` | La **publication au temps réel** de `public.notifications` (`docs/SPEC-notifications.md` §25.1). Un seul geste : `alter publication supabase_realtime add table public.notifications`, dans un bloc idempotent. Aucune colonne, aucune politique, aucun privilège ne bouge. | Migration 64 (la table), et la migration 15, qui a créé la publication `supabase_realtime` en y ajoutant `card_comments`. | **AUCUNE DESTRUCTION, et aucun changement de règle.** Le point de vigilance est qu'une table publiée devient une **surface d'autorisation** : `realtime.apply_rls` évalue la politique `SELECT` pour le rôle et les revendications de chaque abonné. La politique `notifications_lecture` exige `recipient_id = auth.uid()` **et** `app.can_read_card(subject_card_id)` — vérifier qu'elle est bien en place AVANT d'appliquer cette migration, faute de quoi la publication exposerait au flux ce que la lecture refuse déjà. **Retour arrière** : `alter publication supabase_realtime drop table public.notifications;`. Il est sans perte — aucune donnée n'est touchée —, mais la cloche du produit cesse alors de se mettre à jour toute seule : elle continue de lire à l'ouverture, et l'utilisateur garde son action de rechargement. | Vérifier après application que `select count(*) from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications'` rend **1** ; puis, avec des jetons réels, qu'un abonnement `postgres_changes` sur cette table **reçoit** l'événement d'une notification produite pour l'abonné, et qu'un second abonné à qui elle n'est pas adressée ne reçoit **rien** — c'est le silence qui prouve la surface d'autorisation, et il n'est probant que si le premier a reçu. |
| 66 — `CRM-064` | `supabase/migrations/0066_mentionnables.sql` | La **liste des personnes mentionnables** (`docs/SPEC-notifications.md` §34). Un seul objet : la fonction `public.mentionnables(card_id uuid)`, `stable`, `security invoker`, `search_path` vide, qui rend les membres du workspace de l'affaire pour lesquels `app.can_read_card_pour` est vrai, l'appelant excepté. Aucune table, aucune colonne, aucune politique, aucun privilège de table ne bouge. | Migration 63, qui a généralisé la chaîne `app.can_read_card_pour` et lui a accordé `execute` à `authenticated`. | **AUCUNE DESTRUCTION, et aucun changement de règle.** Deux points de vigilance. **`security invoker` est obligatoire** : en `definer`, la fonction répondrait pour `postgres` et rendrait les membres d'un workspace que l'appelant n'atteint pas, sur une affaire qui ne lui est pas ouverte — ne jamais la convertir « pour qu'elle réponde toujours ». **`anon` doit être révoqué NOMMÉMENT** : `pg_default_acl` accorde `execute` à `anon` sur toute fonction neuve de `public`, et `revoke … from public` ne lui retire rien — c'est la leçon payée par la migration 53. **Retour arrière** : `drop function public.mentionnables(uuid);`. Il est sans perte — la fonction ne lit que des tables existantes et n'écrit rien —, mais le sélecteur de mentions du composeur perd sa liste et rend son état d'erreur avec son action de reprise ; la publication d'un commentaire reste intacte. | Vérifier après application que `select prosecdef from pg_proc where proname = 'mentionnables'` rend **false**, que `has_function_privilege('anon', 'public.mentionnables(uuid)', 'EXECUTE')` rend **false** et le même pour `authenticated` rend **true** ; puis, avec des jetons réels, qu'un `POST /rest/v1/rpc/mentionnables` sur une affaire ouverte rend la liste **sans l'appelant**, qu'il rend **`200 []`** sur une affaire fermée — et non une erreur — et **`401 / 42501`** pour un appelant anonyme. |
| 67 — `CRM-064` | `supabase/migrations/0067_preferences_notifications.sql` | Les **préférences de notification** (`docs/SPEC-notifications.md` §43 à §46). La table `public.notification_preferences`, sa clé primaire naturelle `(profile_id, type)`, son `check` fermé sur `'mention'`, son trigger de date, son **unique** politique de lecture ; la fonction `app.notification_consentie(uuid, text)` (`stable`, `security invoker`) ; la RPC `public.definir_preference_notification(text, boolean)` (`security definer`), **seul chemin d'écriture** ; et la **troisième condition** ajoutée à la politique `notifications_lecture`. | Migration 64, qui crée `public.notifications` et sa politique `notifications_lecture`, remplacée ici. | **AUCUNE DESTRUCTION.** Trois points de vigilance. **Le filtrage est à la LECTURE, jamais à la production** (§44) : la table `notifications` continue de recevoir toutes les lignes, y compris pour qui a coupé — couper masque, cela ne détruit pas, et rétablir rend l'état d'avant. **Conséquence mesurée** : une notification masquée ne peut plus être marquée lue — `PATCH` rend `204` et zéro ligne touchée, PostgREST écrivant son `UPDATE` avec `RETURNING` que la politique `SELECT` filtre (§44.1). **L'absence de ligne vaut « je reçois »** (§43.4) : aucune migration de rattrapage n'est due, et aucune notification ne cesse d'arriver à l'application. **`anon` doit être révoqué NOMMÉMENT** sur la RPC, leçon de la migration 53, et `create or replace function` **conserve l'ACL existante** : sur une base où la fonction existe déjà, corriger une ACL fautive demande un `revoke` explicite. | **Retour arrière** : restaurer la politique `notifications_lecture` de la migration 64 (ses deux conditions seulement), puis `drop function public.definir_preference_notification(text, boolean); drop function app.notification_consentie(uuid, text); drop table public.notification_preferences;`. Il est **sans perte pour les notifications** — toutes les lignes sont là —, mais **toute préférence exprimée est perdue** : chacun se retrouve au défaut « je reçois ». | Vérifier après application que `select count(*) from pg_policy where polrelid = 'public.notification_preferences'::regclass` rend **1**, que `prosecdef` rend **false** pour `notification_consentie` et **true** pour `definir_preference_notification`, que `has_function_privilege('anon', 'public.definir_preference_notification(text, boolean)', 'EXECUTE')` rend **false** ; puis, avec des jetons réels, qu'un `POST` sur la RPC rend `200` et la ligne, qu'un second appel sur la même clé rend `200` **sans 409**, que le `PATCH` direct de la table rend **`403 / 42501`**, et que l'appelant anonyme reçoit **`401 / 42501`** sur la RPC et **`200 []`** sur la table. |
| 68 — `CRM-065` | `supabase/migrations/0068_recherche_globale.sql` | La **recherche globale plein texte** (`docs/SPEC-recherche.md` §3 à §6). Quatre sortes d'objets : l'extension **`unaccent`** dans le schéma `extensions` ; la configuration de recherche **`app.francais_sans_accent`** — `french` avec `unaccent` placé DEVANT le radicaliseur ; **cinq index GIN d'expression** pondérés sur `cards`, `contacts`, `organizations`, `card_comments` et `mail_messages` ; et la fonction `public.recherche_globale(text, integer)`, `stable`, `security invoker`, `search_path` vide. **Aucune table, aucune colonne, aucune politique, aucun privilège de table, aucun trigger ne bouge.** | Aucune. La migration ne lit que des tables existantes depuis `CRM-054`. | **AUCUNE DESTRUCTION, et aucun changement de règle.** Quatre points de vigilance. **`security invoker` est obligatoire** : en `definer`, la fonction répondrait pour `postgres`, qui traverse toute la RLS, et rendrait à chaque appelant les affaires, les contacts et les messages de TOUS — ne jamais la convertir « pour qu'elle réponde toujours ». **`anon` doit être révoqué NOMMÉMENT** : `pg_default_acl` accorde `execute` à `anon` sur toute fonction neuve de `public`, et `revoke … from public` ne lui retire rien — leçon de la migration 53 ; `create or replace function` conservant l'ACL existante, ces deux lignes sont aussi ce qui corrige une ACL fautive sur une base où la fonction existe déjà. **`default_text_search_config` n'est modifiée nulle part** : la configuration est nommée explicitement dans chaque index et dans la requête, et la changer altérerait silencieusement tout appel écrit ailleurs. **La création des cinq index GIN verrouille brièvement les tables** (`SHARE`) : sur une production peuplée, prévoir la fenêtre de maintenance du §3.1, ou convertir les cinq en `create index concurrently` HORS transaction — ce que le `migrations-runner` ne permet pas en l'état. | **Retour arrière** : `drop function public.recherche_globale(text, integer);` puis `drop index public.cards_recherche_idx, public.contacts_recherche_idx, public.organizations_recherche_idx, public.card_comments_recherche_idx, public.mail_messages_recherche_idx;` puis `drop text search configuration app.francais_sans_accent;` et enfin `drop extension unaccent;`. Il est **sans perte** — aucune donnée n'est portée par ces objets — et le produit perd la seule recherche transverse ; la recherche LOCALE de la vue liste, qui repose sur `cards.search_tsv` et `cards_search_tsv_idx` de la migration 11, reste **intacte**. | Vérifier après application que `select prosecdef from pg_proc where proname = 'recherche_globale'` rend **false**, que `has_function_privilege('anon', 'public.recherche_globale(text, integer)', 'EXECUTE')` rend **false** et le même pour `authenticated` rend **true** ; que les cinq index `%_recherche_idx` existent et sont `gin` ; puis, avec des jetons réels, qu'un `POST /rest/v1/rpc/recherche_globale` rend les lignes attendues pour un membre, **`200 []`** — et non une erreur — pour un profil qui ne lit pas l'objet, et **`401 / 42501`** pour un appelant anonyme. |
| 69 — `CRM-042` | `supabase/migrations/0069_vocabulaire_unique_recherche.sql` | **Un seul vocabulaire de recherche dans tout le produit** (`docs/JOURNAL.md` décision 532 §2, arbitrage du responsable fermant INC-230). La colonne générée `public.cards.search_tsv`, définie en `french` par la migration 11, est redéfinie en `app.francais_sans_accent` — la configuration livrée par la migration 68. **Aucune table, aucune colonne, aucune politique, aucun privilège, aucun trigger ne bouge** : `search_tsv` garde son nom, son type et sa nature de colonne générée, et la forme publique de `public.cards` est inchangée. | Migration 11 (la colonne) et migration 68 (la configuration). Les deux doivent être appliquées. | **AUCUNE DESTRUCTION.** Trois points de vigilance. **`alter column … set expression` RÉÉCRIT LA TABLE `cards` et reconstruit ses index** : sur une production peuplée, l'opération prend un verrou exclusif le temps de la réécriture — prévoir la même fenêtre de maintenance que les cinq index de la migration 68. **La migration est rejouable sans réécrire** : une garde constate l'expression déjà en place et n'émet qu'un `NOTICE`, ce qui n'est pas un confort mais la différence entre un rejeu instantané et un verrou. **`PGRST_DB_EXTRA_SEARCH_PATH` doit porter `app`, EN QUEUE** : PostgREST refuse un nom de configuration qualifié par un schéma dans `plfts` (mesuré, `PGRST100`), et `app` placé en tête changerait la fonction résolue pour l'homonyme `mail_template_variables`, qui existe dans `app` comme dans `public`. Sans cette variable, la vue liste rend `400` sur toute recherche. | **Retour arrière** : réappliquer l'expression d'origine — `alter table public.cards alter column search_tsv set expression as (to_tsvector('french', coalesce(title,'') || ' ' || coalesce(description,'')));` — et retirer `app` de `PGRST_DB_EXTRA_SEARCH_PATH`. Il est **sans perte** : la colonne est générée, donc entièrement recalculée depuis `title` et `description`. Le produit retrouve alors les deux vocabulaires d'INC-230. | Vérifier après application que `select pg_get_expr(adbin, adrelid) from pg_attrdef …` pour `cards.search_tsv` cite bien `francais_sans_accent`, que `cards_search_tsv_idx` existe toujours et est `gin`, et que `set search_path to public, extensions, app; select 'mail_template_variables'::regproc` résout toujours vers **`public`** ; puis, avec un jeton réel, qu'un `GET /rest/v1/cards?search_tsv=plfts(francais_sans_accent).<mot désaccentué>` rend **les mêmes lignes** que le même mot accentué. |
| 70 — `CRM-055` | `supabase/migrations/0070_declassement_messages.sql` | Le **déclassement d'un message** (`docs/SPEC-mail-subsystem.md` §16.5). Deux objets seulement : la contrainte `public.card_events_type_check`, dont le vocabulaire passe de **dix-huit à dix-neuf** valeurs par l'ajout de `mail_unclassified` ; et la fonction `public.unclassify_message(uuid)`, `security definer`, `search_path` vide, exécutable par `authenticated` et `service_role`. **Aucune table, aucune colonne, aucune politique, aucun trigger, aucun index ne bouge.** | Migration 25 (`classify_message`, `mail_received`), migration 28 (`app.peut_voir_message`, la garde des deux droits) et migration 61 (le vocabulaire à dix-huit valeurs). Les trois doivent être appliquées. | **AUCUNE DESTRUCTION, et aucun élargissement de droit.** Trois points de vigilance. **Le remplacement de la contrainte prend un verrou `ACCESS EXCLUSIVE` sur `card_events` et revalide la table** : sur une production peuplée, prévoir la fenêtre du §3.1 — la garde de la migration n'émet rien si la valeur est déjà connue, si bien qu'un rejeu est instantané. **La garde refuse aussi de s'appliquer si `card_events` porte un type que cette migration ignore** — une valeur posée par une migration POSTÉRIEURE : c'est voulu, et c'est ce qui empêche une migration ancienne de rétrécir le vocabulaire d'une base plus récente. **`anon` doit être révoqué NOMMÉMENT** : `pg_default_acl` accorde `execute` à `anon` sur toute fonction neuve de `public`, et `revoke … from public` ne lui retire rien — leçon de la migration 53. | **Retour arrière** : `drop function public.unclassify_message(uuid);` puis, seulement si aucune ligne ne porte le type — `select count(*) from public.card_events where type = 'mail_unclassified'` doit rendre **0** —, remplacer la contrainte par sa forme à dix-huit valeurs de la migration 61. Il est **sans perte** tant que ce compte est nul ; s'il ne l'est pas, **laisser la contrainte élargie** : la rétrécir refuserait des lignes d'historique déjà écrites, que rien ne permet de réécrire. Le produit perd alors le geste de retrait, et les messages déjà retirés le restent. | Vérifier après application que `pg_get_constraintdef` de `card_events_type_check` cite bien `mail_unclassified` ; que `has_function_privilege('anon', 'public.unclassify_message(uuid)', 'EXECUTE')` rend **false** et le même pour `authenticated` rend **true** ; puis, avec des jetons réels, qu'un `POST /rest/v1/rpc/unclassify_message` rend **403 / 42501** à un profil qui ne voit pas le message, **200** avec l'identifiant de la card quittée à un membre qui l'écrit, et **200 null** sur un message déjà non classé encore visible de l'appelant. |
| 71 — `CRM-083` | `supabase/migrations/0071_objectifs_ecriture_permise.sql` | La **capacité d'écriture d'un tableau d'objectifs, rendue comme une colonne calculée** (`docs/SPEC-goals.md` §5.7, `docs/SCHEMA.md` §9 bis.8 bis). Un seul objet : `public.ecriture_permise(public.goal_boards)`, `stable`, **`security invoker`**, corps `select app.can_write_goal_board(tableau.id)`, plus ses `revoke` / `grant` nominatifs. **Aucune table, aucune colonne, aucune politique, aucun trigger, aucun index ne bouge**, et aucun droit n'est élargi : la fonction appelée est exécutable par `anon` et `authenticated` depuis la migration 49, et la colonne n'est rendue que sur une ligne que la RLS a déjà consentie. | Migration 49 (`public.goal_boards` et `app.can_write_goal_board`). Elle seule. | **AUCUNE DESTRUCTION.** Deux points de vigilance. **`security invoker` est la propriété critique** : en `definer`, la fonction répondrait pour son propriétaire, qui traverse la RLS, et rendrait `true` à TOUT appelant — le canevas n'afficherait alors jamais son état de lecture seule, et la migration se lirait à l'envers. **`anon` doit être accordé NOMMÉMENT** : sans `execute`, un appelant anonyme atteignant `goal_boards` recevrait une erreur de privilège là où `docs/SPEC-permissions-rls.md` §7 exige zéro ligne. | **Retour arrière** : `drop function public.ecriture_permise(public.goal_boards);` — **sans aucune perte**, la fonction ne stockant rien. Le canevas retombe alors sur la ligne c du §5.7.4 : la colonne absente est traitée comme un refus, et l'écran rend le tableau en lecture seule pour tout le monde. Le retour arrière est donc sûr mais VISIBLE : le rejouer sans redéployer la webapp éteint les commandes du canevas pour les membres qui y écrivent. | Vérifier après application que `prosecdef` de `public.ecriture_permise` rend **false** ; que `has_function_privilege('anon', 'public.ecriture_permise(public.goal_boards)', 'EXECUTE')` rend **true** ; puis, avec des jetons réels, qu'un `GET /rest/v1/goal_boards?select=id,ecriture_permise` rend **`true`** à un membre qui écrit et **`false`** à un `viewer` sur le MÊME tableau — deux valeurs différentes sur la même ligne étant la seule preuve que la fonction s'exécute bien sous l'identité de l'appelant. |
| 72 — `CRM-084` | `supabase/migrations/0072_budgets_seuil_anciennete.sql` | Le **seuil d'ancienneté des lignes de coût d'un budget** (`docs/SPEC-costs.md` §2.1 bis, `docs/SCHEMA.md` §9 bis.4, arbitrage d'INC-183 — décision 549). Deux objets seulement : la colonne `public.budgets.stale_after_days`, `integer`, **nullable et sans défaut**, et sa contrainte `budgets_stale_check` — `stale_after_days is null or stale_after_days > 0`, forme et nom calqués sur `workflow_steps_stale_check`. **Aucune politique, aucun privilège, aucun trigger, aucune fonction, aucun index ne bouge** : l'écriture reste celle que la migration 50 a posée (`app.is_workspace_admin`), et la colonne n'est rendue que sur une ligne que la RLS a déjà consentie. | Migration 50 (`public.budgets`). Elle seule. | **AUCUNE DESTRUCTION, et aucune réécriture de table** : une colonne nullable ajoutée sans défaut ne réécrit pas les lignes existantes (PostgreSQL 11 et au-delà), donc pas de verrou long sur une table volumineuse. Le seul point de vigilance est **sémantique** : toutes les lignes existantes naissent avec `stale_after_days` à `null`, c'est-à-dire *aucun seuil décidé*, et le produit ne colore alors aucune ligne de coût. C'est le comportement voulu — *un seuil absent ne devient jamais un seuil par défaut* —, et non un effet de bord à corriger après coup par un `UPDATE` de masse. | **Retour arrière** : `alter table public.budgets drop column stale_after_days;` — la contrainte tombe avec la colonne. La perte est **réelle mais bornée** : les seuils saisis par les administrateurs disparaissent, et rien d'autre. Aucune ligne de coût, aucun budget n'est touché. Sauvegarder au préalable `select id, name, stale_after_days from public.budgets where stale_after_days is not null;` suffit à pouvoir les reposer. | Vérifier après application que `information_schema.columns` rend bien `stale_after_days` en `integer` **nullable** sur `public.budgets` ; que `pg_get_constraintdef` de `budgets_stale_check` rend `CHECK (((stale_after_days IS NULL) OR (stale_after_days > 0)))` ; puis, avec des jetons réels, qu'un `PATCH /rest/v1/budgets` posant `{"stale_after_days": 0}` rend **`23514`** à une administratrice, que `{"stale_after_days": 30}` rend **`200`** et une ligne, et que le même envoi par un membre non administrateur rend **`200` et zéro ligne** — la clause `USING` filtrant la ligne, jamais un `403`. |
| 73 — `CRM-066` | `supabase/migrations/0073_entonnoir_conversion.sql` | L'**entonnoir de conversion et le prévisionnel pondéré** (`docs/SPEC-analytique.md` §3 à §6, `docs/SCHEMA.md` §9 bis.11). Un seul objet : `public.entonnoir_conversion()`, `returns table` de quatorze colonnes, `language sql`, `stable`, **`security invoker`**, `set search_path to ''`, privilèges **révoqués de `public` ET d'`anon` nommément** puis accordés à `authenticated` et `service_role`. Elle agrège les affaires ACTIVES de l'appelant par `(channel, nœud du catalogue, devise)`. **Aucune table n'est créée ni modifiée, aucune colonne n'est ajoutée, aucune politique n'est touchée, aucun trigger n'est posé, aucune ligne n'est écrite, aucun email ne part.** | Migrations 6 (`workflow_nodes_catalog`, `workflow_steps` et leurs colonnes de probabilité), 12 (`cards`, `amount`, `currency`, `probability_override`) et 5 (`channels`, pour `track_id`). Aucune dépendance à `pg_cron` ni à une extension. | **ADDITION PURE, EN LECTURE SEULE.** **DEUX POINTS DE SÛRETÉ.** *Premier* : `security invoker` est la propriété centrale, pas un détail — en `definer`, la fonction répondrait pour `postgres` et rendrait à chaque appelant le portefeuille de tout le monde, droits fins compris ; un prévisionnel qui inclut une affaire interdite la divulgue par soustraction. *Second* : `anon` est révoqué **nommément**, `revoke … from public` ne retirant rien à un rôle nommé — point de sûreté payé par la migration 53. | **Retour arrière** : `drop function if exists public.entonnoir_conversion();` **Ce qu'il NE CASSE PAS** : aucune donnée n'est produite par cette fonction, et aucun autre objet ne l'appelle — ni migration, ni trigger, ni job `pg_cron`. | Vérifier après application que `select prosecdef from pg_proc where oid = 'public.entonnoir_conversion()'::regprocedure` rend **`false`**, que `has_function_privilege('anon', 'public.entonnoir_conversion()', 'execute')` rend **`false`** et que les deux autres rôles rendent **`true`**, puis qu'un appel anonyme à `/rest/v1/rpc/entonnoir_conversion` rend **`401` / `42501`** et non `200` avec un tableau vide. |
| 74 — `CRM-092` | `supabase/migrations/0074_revendications_du_jeton.sql` | Les quatre fonctions **`auth.uid()`, `auth.role()`, `auth.email()` et `auth.jwt()`**, sous la forme exacte que GoTrue installait : lecture de `request.jwt.claim.<x>`, puis de `request.jwt.claims ->> '<x>'` (`docs/SPEC-session-sso.md` §7.1). Sans GoTrue, une base neuve garde la forme de l'image, qui ignore `request.jwt.claims` : `auth.uid()` y rend `NULL` et toute la RLS refuse tout (décision 580, K11). **Rien d'autre n'est créé.** | **S'EXÉCUTE SOUS `supabase_admin`**, déclaré par `-- @migration-role: supabase_admin` : ces fonctions appartiennent à `supabase_auth_admin`, dont `postgres` n'est pas membre — mesuré (K12, décision 581). Aucune dépendance applicative. | **SANS EFFET SUR LA PRODUCTION ACTUELLE** : GoTrue y a déjà posé une définition identique, que la migration réécrit à l'identique, propriétaire compris. Elle ne devient nécessaire qu'une fois GoTrue retiré. | **Retour arrière** : aucun à faire tant que GoTrue a tourné sur la base — la définition antérieure est la même. Sur une base neuve, revenir à la forme de l'image rendrait `auth.uid()` nul : ne jamais le faire. | Vérifier après application, sous `postgres`, qu'`auth.uid()` rend le `sub` posé par `select set_config('request.jwt.claims', '{"sub":"<uuid>"}', true)` dans une transaction, et que `select pg_get_userbyid(proowner) from pg_proc where oid = 'auth.uid'::regproc` rend **`supabase_auth_admin`**. |
| 75 — `CRM-092` | `supabase/migrations/0075_identite_sso.sql` | **L'identité par le seul SSO, côté base** (`docs/SPEC-session-sso.md` §6, §7.2, `docs/SCHEMA.md` §1). Trois objets : le **retrait de la clé étrangère `profiles.id → auth.users`** (un profil naît désormais d'un `sub` LeLabs) ; la table **`public.workspace_invitations`** — les attentes d'un espace, adresse et rôle —, avec ses contraintes, son index, **trois politiques** (lecture, inscription en son propre nom, retrait, par un administrateur de l'espace) et ses privilèges, **aucune mise à jour** ; la fonction **`public.ouvrir_session_sso(uuid, text, text)`**, `SECURITY DEFINER`, propriétaire `postgres`, `search_path` vide, exécutable par **`service_role` seul**, qui consomme les attentes d'une adresse, crée le profil s'il le faut et dit si la personne est admise. **Aucune ligne existante n'est modifiée.** | Migrations 1 (`profiles`, `workspaces`, `workspace_members`) et 2 (`app.is_workspace_admin`), et 21 (la garde du dernier administrateur, jamais sollicitée : la fonction n'insère que). | **ADDITION, ET UN RELÂCHEMENT D'INTÉGRITÉ VOULU** : sans la clé, supprimer une ligne d'`auth.users` n'emporte plus le profil. En production, la seule ligne d'`auth.users` est celle du compte invité de l'amorçage ; sa reprise est une opération distincte, décrite avec T7. | **Retour arrière** : `drop function public.ouvrir_session_sso(uuid, text, text); drop table public.workspace_invitations;` — les attentes non consommées sont perdues, rien d'autre. Rétablir la clé (`alter table public.profiles add constraint profiles_id_fkey foreign key (id) references auth.users (id) on delete cascade;`) **échoue** dès qu'un profil est né d'un `sub` LeLabs : il faudrait d'abord retirer ces profils, ce qui est destructif. Le retour arrière recommandé laisse donc la clé absente. | Vérifier après application qu'aucune ligne de `pg_constraint` ne relie `public.profiles` à `auth.users` ; que `has_function_privilege('authenticated', 'public.ouvrir_session_sso(uuid, text, text)', 'execute')` rend **`false`** et `service_role` **`true`** ; que `select count(*) from pg_policies where tablename = 'workspace_invitations'` rend **3** ; et qu'un `PATCH /rest/v1/workspace_invitations` par une administratrice rend **`401` / `42501`**. |
| 76 — `CRM-092` | `supabase/migrations/0076_sessions_serveur.sql` | **Les sessions serveur du client confidentiel** (`docs/SPEC-session-sso.md` §5.6, §7.4 ; décision 586). La table **`public.sessions_sso`** — `sub` (clé vers `profiles` en cascade), **empreinte SHA-256** de la poignée (32 octets, unique), jeton de rafraîchissement LeLabs **chiffré**, échéance d'inactivité —, RLS activée **sans aucune politique** et tous privilèges retirés à `anon` et `authenticated` ; et quatre fonctions `SECURITY DEFINER`, propriétaire `postgres`, `search_path` vide, exécutables par **`service_role` seul** : `ouvrir_session_serveur`, `lire_session_serveur`, `renouveler_session_serveur`, `fermer_session_serveur`. **Aucune ligne existante n'est modifiée.** | Migration 75 (`public.ouvrir_session_sso`, que `ouvrir_session_serveur` et `renouveler_session_serveur` appliquent). | **ADDITION PURE** : une table vide et quatre fonctions que seul l'échangeur de session appelle. | **Retour arrière** : `drop function public.fermer_session_serveur(bytea); drop function public.renouveler_session_serveur(bytea, uuid, text, text, text, timestamptz); drop function public.lire_session_serveur(bytea); drop function public.ouvrir_session_serveur(uuid, text, text, bytea, text, timestamptz); drop table public.sessions_sso;` — les sessions ouvertes sont perdues : chaque navigateur connecté devra se reconnecter, sans autre effet. | Vérifier après application que `select relrowsecurity from pg_class where oid = 'public.sessions_sso'::regclass` rend **`true`** et `select count(*) from pg_policies where tablename = 'sessions_sso'` **0** ; que `has_table_privilege('authenticated', 'public.sessions_sso', 'select')` rend **`false`** ; et que `has_function_privilege('authenticated', 'public.lire_session_serveur(bytea)', 'execute')` rend **`false`** et `service_role` **`true`**. |
| 77 — `CRM-092` | `supabase/migrations/0077_retrait_gotrue.sql` | **Le retrait de GoTrue, côté base** (`docs/SPEC-session-sso.md` §7.5 ; décision 589). Retire le trigger `on_auth_user_created` d'`auth.users` et la fonction `app.handle_new_user()` : plus rien n'écrit dans `auth.users`, et un profil naît de l'admission (`public.ouvrir_session_sso`). **Rien d'autre** : les tables du schéma `auth` restent, inertes (§15 de la spécification). | Migrations 1 (le trigger) et 21 (la dernière définition de la fonction). **Ordinaire, non élevée** : mesuré, `postgres` retire ce trigger (décision 589, correction). Idempotente : `drop … if exists`. | **Sans effet sur les données** : aucune ligne n'est lue ni écrite. À appliquer avec l'arrêt de GoTrue (§12 de la spécification, points 4 et 5). | **Retour arrière** : rejouer la migration 1 puis la 21, qui reposent la fonction et le trigger — sans objet tant que GoTrue n'est pas rétabli. | Vérifier après application que `select count(*) from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal` rend **0** et que `select to_regprocedure('app.handle_new_user()')` rend **NULL**. |
| 78 — `CRM-092` | `supabase/migrations/0078_admission_patiente.sql` | **L'admission patiente** (`docs/SPEC-session-sso.md` §6.2, §7.6 ; décision 593, INC-249). Redéfinit `public.ouvrir_session_sso` : une attente qui ferait d'une personne le premier membre non administrateur d'un espace sans administrateur reste **en suspens** au lieu de faire échouer toute la connexion ; l'objet rendu porte `en_suspens`. Signature, propriétaire, `search_path` et privilèges inchangés. | Migration 75. Ordinaire, idempotente (`create or replace`). | **Aucune donnée n'est modifiée.** En production, l'espace `crm` réamorcé n'attend que son administratrice : la migration n'y change rien, elle protège les attentes suivantes. | **Retour arrière** : rejouer la migration 75, qui repose l'ancienne définition — et avec elle le défaut d'INC-249. | Vérifier après application que `select public.ouvrir_session_sso(gen_random_uuid(), 'personne@exemple.tld', 'x') ->> 'en_suspens'` rend **`0`** dans une transaction annulée, et que `has_function_privilege('authenticated', 'public.ouvrir_session_sso(uuid, text, text, boolean)', 'execute')` rend toujours **`false`** — la signature à quatre arguments, la 79 étant livrée avec elle. |
| 79 — `CRM-092` | `supabase/migrations/0079_admin_du_domaine.sql` | **La règle du domaine sur `admin`** (`docs/SPEC-session-sso.md` §6.1 bis, §7.7 ; décision 597). `app.est_admin_lelabs()` lit la revendication `lelabs_admin` du jeton interne ; `app.is_workspace_member`, `app.is_workspace_admin`, `app.workspace_role` et `app.workspace_role_pour` — pour l'appelant — en font un administrateur de tout espace, **sans rien écrire** ; `public.ouvrir_session_sso` et les deux fonctions de session serveur reçoivent `p_admin_lelabs` (anciennes signatures retirées) ; `public.mon_role_espace(ws)` pour l'interface. | Migrations 63, 75, 76 et 78, dont elle redéfinit les fonctions. **L'échangeur de session livré avec elle** pose la revendication : sans lui, la migration ne change aucun droit. Ordinaire, idempotente ; le runner la rejoue après celles qu'elle redéfinit. | **Aucune donnée n'est modifiée.** Effet en production : toute personne portant `admin` chez LeLabs devient administratrice de l'espace `crm` dès sa connexion — c'est la règle du domaine, et c'est le cas attendu de `martino@p2enjoy.studio`. | **Retour arrière** : rejouer les migrations 63, 75, 76 et 78, puis retirer `app.est_admin_lelabs()` et `public.mon_role_espace(uuid)` ; la webapp livrée avec T8 appelle `mon_role_espace` et perdrait alors les aides d'écran de l'administrateur, sans perte de droit — le retour arrière se fait donc avec la révision précédente de la webapp. | Après application, dans une transaction annulée : `select app.est_admin_lelabs()` rend **`false`** hors revendication, `select public.ouvrir_session_sso(gen_random_uuid(), 'personne@exemple.tld', 'x') ->> 'admis'` rend **`false`**, et `to_regprocedure('public.ouvrir_session_sso(uuid, text, text)')` rend **`null`**. |
| 80 — `CRM-094` | `supabase/migrations/0080_workflow_de_depart.sql` | **Le workflow de départ** (`docs/SPEC-workflow-engine.md` §7 quater ; décision 606). Ajoute `public.creer_workflow_de_depart(uuid)`, `SECURITY INVOKER`, `search_path` vide, `EXECUTE` à `authenticated`, révoqué nommément à `public` et `anon`. **Aucune table, aucune politique, aucun privilège de table ne change.** | Les tables `workspaces`, `workflow_nodes_catalog`, `workflows`, `workflow_steps` et `workflow_transitions`, et `app.is_workspace_admin` révisée par la 79. | **PURE ADDITION.** Retour arrière : `drop function if exists public.creer_workflow_de_depart(uuid);` — le geste disparaît, les workflows déjà posés restent, ce sont des données ordinaires. | Vérifier après application que `has_function_privilege('anon','public.creer_workflow_de_depart(uuid)','execute')` rend **false** et que `prosecdef` rend **false** ; puis, avec un jeton réel, qu'un `business_developer` reçoit **403 / 42501**. Le geste lui-même est éprouvé par le responsable depuis le guide (§2.7). |
| 81 — `CRM-095` | `supabase/migrations/0081_creer_affaire.sql` | **Créer une affaire depuis le board** (`docs/SPEC-cards.md` §18.2 ; décision 609). Ajoute `public.creer_affaire(uuid, text)`, `SECURITY INVOKER`, `search_path` vide, `EXECUTE` à `authenticated`, révoqué nommément à `public` et `anon` : l'affaire naît à l'**étape initiale** du workflow de son channel, avec le seul titre. **Aucune table, aucune politique, aucun privilège de table ne change.** | Les tables `channels`, `workflow_steps` et `cards`, la politique `cards_insertion` (`app.can_write_channel`) et les triggers de `cards` — position, adresse, événement « créée ». | **PURE ADDITION.** Retour arrière : `drop function if exists public.creer_affaire(uuid, text);` — le bouton « Nouvelle affaire » rendrait alors un refus, et les affaires déjà créées restent, ce sont des données ordinaires ; le retour arrière se fait donc avec la révision précédente de la webapp. | Vérifier après application que `has_function_privilege('anon','public.creer_affaire(uuid, text)','execute')` rend **false**, que `has_function_privilege('authenticated', …)` rend **true** et que `prosecdef` rend **false** ; puis, par la route publique, qu'un appel anonyme rend **401**. Le geste lui-même est éprouvé par le responsable depuis le board (§2.8) — aucune affaire n'est créée en production pour la preuve. |
| 82 — `CRM-096` | `supabase/migrations/0082_registre_migrations.sql` | **Le registre des migrations** (`docs/DAT.md` §3.2 bis ; `docs/SCHEMA.md` §8 ; décision 616). Crée la table `app.migrations_appliquees` — nom de fichier, empreinte SHA-256, mode `application` ou `adoption`, date —, RLS activée **sans politique**, aucun privilège pour `anon`, `authenticated` ni `service_role`. **Pure addition** : aucune table existante, aucune politique, aucune donnée métier ne change ; la table naît vide. C'est le runner de `CRM-096` T2 qui l'alimente : au premier passage, il **adopte** la base — rejeu complet, puis inscription des fichiers rejoués. | Migration 1 : le schéma `app`. **Aucune autre.** | `drop table app.migrations_appliquees;` — le runner revient alors au rejeu intégral et adopte la base au passage suivant. Rien d'autre à défaire. |
| 83 — `CRM-097` | `supabase/migrations/0083_suggestions_ia.sql` | **Les suggestions de l'assistant IA** (`docs/SPEC-ia.md` §5, §11 ; `docs/SCHEMA.md` §9 ter ; décision 617). Crée `suggestions_ia` et `suggestions_ia_revisions`, RLS **réservée aux administrateurs** de l'espace, privilèges de colonne nommés : un client crée, verrouille, abandonne et corrige ; une révision du modèle ne s'écrit que par la clé de service ; l'acceptation est refusée à `authenticated` ; une suggestion décidée est figée ; les révisions sont immuables en modification. **Pure addition** : aucune table existante, aucune politique, aucune donnée métier ne change ; les tables naissent vides. | Migrations 1 (`app`, `workspaces`, `profiles`), 6 (`workflows`), 39 (`workflow_versions`), 74 (`auth.uid()`), et `app.workflow_composition_fingerprint` (32/39). **Aucune autre.** | `drop table public.suggestions_ia_revisions; drop table public.suggestions_ia;` puis `drop function` des quatre fonctions de garde `app.suggestions_ia_*`. Rien d'autre à défaire : aucune configuration n'a été écrite par une suggestion avant `CRM-097` T2. |
| 84 — `CRM-097` | `supabase/migrations/0084_accepter_suggestion_ia.sql` | **L'acceptation d'une suggestion et le contrôle en base** (`docs/SPEC-ia.md` §12 ; `docs/SCHEMA.md` §9 ter ; décision 618). Ajoute `app.defauts_proposition_ia` (les défauts d'une proposition), révise le trigger de création des révisions (défauts écrits par la base, correction refusée pendant une génération), retire à `authenticated` le privilège `insert` de `suggestions_ia_revisions.defauts`, ajoute `public.accepter_suggestion_ia(uuid)` (`security definer`), et révise les deux triggers de gel de `0083`, qui refusaient l'effacement d'un lien `on delete set null` (un workflow créé par une acceptation, ou un profil, ne se supprimaient plus). **Aucune table, aucune donnée métier ne change** ; les révisions existantes gardent leurs défauts écrits. | Migration 83, et `unaccent` (68). | Retour arrière : `drop function public.accepter_suggestion_ia(uuid); drop function app.defauts_proposition_ia(uuid, jsonb);`, puis rejouer la définition du trigger de la migration 83 et son `grant insert (…, defauts)`. Les workflows créés par des acceptations restent : ce sont des configurations ordinaires, qu'on archive depuis l'éditeur. |
| 85 — INC-268 | `supabase/migrations/0085_suppression_espace.sql` | **Un espace de travail entier se supprime** (`docs/SCHEMA.md`, « Migration `0085` » ; décision 619). Huit clés étrangères passent de `ON DELETE RESTRICT` à `ON DELETE NO ACTION DEFERRABLE INITIALLY IMMEDIATE` — mêmes noms, mêmes colonnes — et un déclencheur `BEFORE DELETE` sur `workspaces` ajourne leur contrôle à la validation de la transaction qui supprime un espace. **Aucune donnée ne change** ; une suppression directe d'un objet référencé reste refusée en `23503`. | Migrations 4 à 6 (channels, catalogue, étapes), 49 et 50 (budgets, coûts), 59 et 60 (modèles, séquences, inscriptions). Indépendante de 83 et 84. | `ALTER TABLE` de pose de clé : un bref verrou exclusif sur `workflow_steps`, `channels`, `card_costs`, `mail_sequence_steps`, `card_sequence_enrollments` — volumes faibles en production. Retour arrière : reposer les huit clés en `ON DELETE RESTRICT` (définitions en tête du fichier) et `drop trigger workspaces_avant_suppression on public.workspaces; drop function app.workspaces_avant_suppression();`. |
| 86 — `CRM-097` | `supabase/migrations/0086_suggestions_ia_modification.sql` | **Suggérer dans un workflow existant** (`docs/SPEC-ia.md` §13 ; `docs/SCHEMA.md`, « Migration `0086` » ; décision 620). Admet `remappages` dans la forme d'une proposition ; remplace `app.defauts_proposition_ia(uuid, jsonb)` par une version à trois arguments (le workflow ciblé, cinq codes d'une modification) et révise le trigger des révisions qui l'appelle ; **extrait le cœur de `restore_workflow_version` dans `app.appliquer_composition`** et redéfinit la restauration pour l'appeler ; **corrige INC-270** — le cœur pose les étapes rétablies avant de déplacer les affaires, et `workflow_steps_workflow_id_node_id_key` est reposée `DEFERRABLE INITIALLY IMMEDIATE` (même nom, mêmes colonnes ; seul le cœur l'ajourne) ; ajoute `public.proposition_du_workflow`, `public.occupation_du_workflow`, `app.document_cible_ia` ; étend `public.accepter_suggestion_ia` à la modification d'un workflow (point de retour, remappages, `PT409` si le workflow a bougé). **Aucune table, aucune donnée ne change.** | Migration 84 (et donc 83), et la restauration de `CRM-078` (42). La contrainte reposée reconstruit son index : un bref verrou exclusif sur `workflow_steps`, volume faible en production. | Retour arrière : reposer `workflow_steps_workflow_id_node_id_key` sans `DEFERRABLE` ; rejouer la migration 84 (elle repose `app.defauts_proposition_ia` à deux arguments, le trigger et `accepter_suggestion_ia`), puis la définition de `restore_workflow_version` de la migration 42 ; `drop function` de `app.defauts_proposition_ia(uuid, jsonb, uuid)`, `app.appliquer_composition`, `app.document_cible_ia`, `public.proposition_du_workflow`, `public.occupation_du_workflow`. Les workflows modifiés par des acceptations restent : chacun a son point de retour, qu'une restauration rejoue. |
| 87 — `CRM-098` | `supabase/migrations/0087_saisie_temps.sql` | **La saisie de temps et le coût du personnel** (`docs/SPEC-temps.md` §3 à §6 ; `docs/SCHEMA.md` §9 quater, « Migration `0087` » ; décision 621). Deux tables neuves, `couts_personnel` (coût d'un quart, versionné par date d'effet, immuable, non rétroactif sauf la première version, supprimable avant son effet) et `saisies_temps` (minutes par personne, jour et cible ; plafond de 420 minutes par personne, espace et jour, sérialisé par verrou consultatif) ; sept politiques ; `app.saisie_temps_permise` ; `public.temps_valorise`. **Aucune table existante ne change, aucune donnée n'est reprise.** | Tracks, channels, cards (clés composées avec l'espace), profils. Indépendante des migrations 83 à 86. | Aucun verrou sur une table existante. Retour arrière : `drop function public.temps_valorise(date, date, uuid, uuid, uuid)`, `drop table public.saisies_temps, public.couts_personnel`, puis `drop function` de `app.couts_personnel_avant_insertion`, `app.couts_personnel_immuable`, `app.couts_personnel_avant_suppression`, `app.saisies_temps_auteur`, `app.saisies_temps_plafond`, `app.saisie_temps_permise` — rien d'antérieur n'en dépend ; le temps et les coûts saisis entre-temps seraient perdus, l'instantané les garde. |
| 88 — `CRM-099` | `supabase/migrations/0088_reels_multiples.sql` | **Plusieurs coûts réels par ligne de coût, jusqu'à « Soldé »** (`docs/SPEC-costs.md` §2.3 bis ; `docs/SCHEMA.md` §9 quater, « Migration `0088` » ; décision 622). Table `card_cost_actuals` (réels : montant, date, libellé facultatif) et ses quatre politiques ; colonnes `card_costs.settled_at`, `settled_by` ; **`actual_cost` devient dérivé** — somme des réels, `0` soldée sans réel, nul sinon —, tenu par déclencheur, refusé en écriture directe ; une ligne soldée est figée ; l'index partiel de l'onglet « À saisir » passe à `settled_at is null`. **Reprise de données** : chaque ligne dont le réel est connu reçoit un réel de ce montant et **reste ouverte** — elle revient dans l'onglet « À saisir » (décision 622, point 3). | Migrations 49 à 52 (budgets, lignes de coût, onglet). Indépendante de 87. | Un bref verrou sur `card_costs` (colonnes, déclencheur, index) ; volumes faibles en production. Retour arrière : `drop trigger card_costs_reel_derive on public.card_costs`, `drop table public.card_cost_actuals` — le réel de chaque ligne reste à sa dernière somme —, `alter table public.card_costs drop column settled_at, drop column settled_by`, reposer l'index `card_costs_sans_reel_idx` (`where actual_cost is null`, migration 51) et `drop function` des fonctions `app.card_cost_*`. **La webapp précédente écrit `actual_cost` directement : elle ne peut tourner qu'après ce retour arrière.** |
| 89 — `CRM-101` | `supabase/migrations/0089_plateforme.sql` | **La plateforme et son superadministrateur** (`docs/SPEC-plateforme.md` §2 à §6 ; `docs/SCHEMA.md` §1 bis ; décision 627). Deux tables neuves, fermées à l'API : `superadmins` (drapeau en base) et `plateforme_journal` (gestes de la plateforme, ajout seul) ; `app.est_superadmin`, `app.exiger_superadmin`, `app.amorcer_superadmin` (amorçage unique sous verrou consultatif, tant que la table est vide) ; quatorze fonctions `public.plateforme_*` et `public.est_superadmin`, `SECURITY DEFINER` gardées ; **admission révisée** : `ouvrir_session_sso` admet un superadministrateur en base sans appartenance, et `ouvrir_session_serveur` / `renouveler_session_serveur` reçoivent `p_superadmins_initiaux` (anciennes signatures retirées). **Aucune donnée existante n'est modifiée.** | Migrations 75 à 79 (attentes, sessions serveur, revendication `lelabs_admin`), 85 (suppression d'un espace). **La fonction `session` qui transmet la liste vient avec `CRM-101` T2** : déployée avant elle, la 89 laisse l'échangeur actuel appeler l'ancienne arité, résolue sur la nouvelle fonction avec une liste vide — aucun amorçage, comportement inchangé. | Aucun verrou sur une table existante. Retour arrière : reposer `ouvrir_session_sso`, `ouvrir_session_serveur` et `renouveler_session_serveur` de la migration 79 (retirer d'abord les signatures à huit arguments), `drop function` des quinze fonctions publiques et des fonctions `app.est_superadmin*`, `app.exiger_superadmin`, `app.journaliser_plateforme`, `app.amorcer_superadmin`, `app.plateforme_*`, puis `drop table public.plateforme_journal, public.superadmins` — le drapeau et le journal seraient perdus, l'instantané les garde. |
| 90 — `CRM-102` | `supabase/migrations/0090_connecteur_mcp.sql` | **Le registre du connecteur MCP** (`docs/SPEC-mcp.md` §6.3, §7 ; `docs/SCHEMA.md` §9 quinquies ; décision 627). Trois tables neuves, fermées à l'API (RLS sans politique, privilèges retirés nommément) : `mcp_comptes` (comptes vérifiés connectés), `mcp_droits` (la matrice compte × espace × famille × action, `check` fermés, cascades depuis `mcp_comptes` et `workspaces`), `mcp_journal` (un appel par ligne, sans argument) ; `public.mcp_autorise` pour `authenticated` (superadministrateur ou case de la matrice ; `22023` pour une famille ou une action inconnue) ; `mcp_inscrire_compte` (avec l'amorçage de la plateforme), `mcp_etat_compte` et `mcp_journaliser` pour `service_role` seul. **Aucune donnée existante n'est modifiée.** | Migration 89 (`app.amorcer_superadmin`, `app.est_superadmin`, `app.est_superadmin_pour`). Sans le service `mcp`, rien ne la lit : la livrer seule ne change rien pour la webapp. | Aucun verrou sur une table existante ; idempotente (réappliquée deux fois en développement). Retour arrière : `drop function` des quatre fonctions `public.mcp_*`, puis `drop table public.mcp_journal, public.mcp_droits, public.mcp_comptes` — la matrice et le journal seraient perdus, l'instantané les garde. |
| 91 — `CRM-093` | `supabase/migrations/0091_droits_interface.sql` | **La capacité d'écriture, lisible par l'interface** (`docs/SPEC-droits-interface.md` §2.1 ; `docs/SCHEMA.md` §9 bis.8 ter ; décision 628). Deux colonnes calculées au patron de la migration 71 : `public.ecriture_permise(channels)` et `public.ecriture_permise(cards)`, `stable`, **`security invoker`**, corps `app.can_write_channel` ; `execute` à `anon`, `authenticated`, `service_role`. **Aucune table, politique, déclencheur ni donnée n'est touché.** | Migration 12 (`app.can_write_channel`) ; 71 (la surcharge `goal_boards`, inchangée). La webapp de `CRM-093` T2 à T5 lit ces colonnes ; livrée seule, la migration ne change rien à l'écran. | Aucun verrou. **Première vérification après application** : avec le jeton de la lectrice du seed — en production, un compte `viewer` —, `GET /rest/v1/channels?select=id,ecriture_permise` ne doit pas rendre `true` partout (en `definer`, elle le ferait). Retour arrière : `drop function public.ecriture_permise(public.channels)` et `drop function public.ecriture_permise(public.cards)` — la surcharge `goal_boards` reste. |
| 92 — `CRM-093` | `supabase/migrations/0092_droits_interface_espace.sql` | **Les capacités de l'espace, lisibles par l'interface** (`docs/SPEC-droits-interface.md` §2.2 ; `docs/SCHEMA.md` §9 bis.8 ter ; décision 628 et sa précision). Deux colonnes calculées de `workspaces` : `public.administration_permise` (`app.is_workspace_admin`) et `public.edition_permise` (`app.workspace_role` dans `admin`, `business_developer`), `stable`, **`security invoker`**, `execute` à `anon`, `authenticated`, `service_role`. **Aucune table, politique, déclencheur ni donnée n'est touché.** | Migration 79 (`app.workspace_role`, `app.is_workspace_admin` révisées pour l'administrateur LeLabs). Indépendante de 91. | Aucun verrou. **Vérification après application** : avec un jeton `viewer`, `GET /rest/v1/workspaces?select=administration_permise,edition_permise` rend `false/false`. Retour arrière : `drop function public.administration_permise(public.workspaces)` et `drop function public.edition_permise(public.workspaces)`. |
| 93 — `CRM-101` T6 | `supabase/migrations/0093_plateforme_utilisateurs.sql` | **La liste des utilisateurs de la plateforme** (`docs/SPEC-plateforme.md` §6.5 ; `docs/SCHEMA.md` §1 bis ; décision 627, A6). Une fonction de lecture, `public.plateforme_utilisateurs(text, integer)`, `SECURITY DEFINER`, gardée par `app.exiger_superadmin()`, `execute` à `authenticated` seul. **Aucune table, politique, déclencheur ni donnée n'est touché ; rien n'est journalisé.** | Migrations 89 (`app.exiger_superadmin`, `superadmins`) et 90 (`mcp_comptes`). Indépendante de 91 et 92, mais appliquée après elles : le registre refuse un fichier antérieur au dernier inscrit. | Aucun verrou. **Vérification après application** : sans session, `POST /rest/v1/rpc/plateforme_utilisateurs` rend `401` ; le responsable voit l'onglet « Utilisateurs » de `/plateforme`. Retour arrière : `drop function public.plateforme_utilisateurs(text, integer)`. |
| 94 — `CRM-103` T1 | `supabase/migrations/0094_administration_connecteur.sql` | **L'administration du connecteur, en base** (`docs/SPEC-mcp.md` §8.2 ; `docs/SCHEMA.md` §10 ; décision 627, A5 et D9). D'abord la bascule : les droits d'un `sub` sans profil sont retirés (nombre écrit par `raise notice`), puis `mcp_droits_sub_fkey` vise `public.profiles (id)` en cascade au lieu de `mcp_comptes`. Ensuite quatre fonctions `SECURITY DEFINER` gardées par le drapeau, `execute` à `authenticated` (et `service_role` par les privilèges par défaut, comme les `plateforme_*`) : `mcp_comptes_liste`, `mcp_compte`, `mcp_poser_droits` (seule à écrire ; journalise `mcp_droits_poses`), `mcp_journal_liste`. | Migrations 89 (`app.exiger_superadmin`, `app.journaliser_plateforme`, le geste `mcp_droits_poses` déjà admis) et 90 (registre). Appliquée après 93. | Verrou bref sur `mcp_droits` (registre vide en production au 2026-10-21). **Vérification après application** : `pg_get_constraintdef` de `mcp_droits_sub_fkey` vise `profiles(id)` ; sans session, `POST /rest/v1/rpc/mcp_comptes_liste` rend `401`. Retour arrière : `drop function` des quatre fonctions, puis retirer les droits d'un profil jamais venu au connecteur et reposer la clé vers `mcp_comptes (sub)`. |
| 95 — `CRM-108` T2 | `supabase/migrations/0095_recettes.sql` | **Les recettes d'une affaire et la rentabilité** (`docs/SPEC-recettes.md` §2 à §5 et §7 ; `docs/SCHEMA.md` §9 sexies ; décision 632). Deux tables neuves, `card_revenues` et `card_revenue_actuals`, leurs huit politiques (celles de l'affaire), le réel dérivé et la ligne soldée figée tenus par déclencheurs (la forme de la 88) ; un déclencheur `before update of currency` sur `cards`, qui refuse de changer la devise d'une affaire portant des recettes ; la colonne calculée `public.recette_saisissable` ; `public.rentabilite_affaires`, `security invoker`, refusée en `42501` à qui n'administre aucun espace ; la famille `recettes` dans le `check` de `mcp_droits`, `mcp_autorise`, `mcp_compte` et `mcp_poser_droits` (`create or replace`). **Aucune donnée existante n'est modifiée.** | Migrations 51 (`card_costs`), 87 (`temps_valorise`), 88 (`card_cost_actuals`), 90 et 94 (fonctions du connecteur remplacées). Appliquée après 94. | Verrou bref sur `cards` (création du déclencheur) et sur `mcp_droits` (contrainte remplacée). **Vérification après application** : avec un jeton non administrateur, `POST /rest/v1/rpc/rentabilite_affaires` rend `403` (`42501`) ; avec celui d'un administrateur, `200`. Retour arrière : supprimer les droits `recettes` de la matrice, reposer la contrainte à sept familles et les trois fonctions du connecteur de la 94 ; `drop function public.rentabilite_affaires(date, date, uuid)`, `public.recette_saisissable(public.card_revenues)` ; `drop trigger cards_devise_verrouillee on public.cards` ; `drop table public.card_revenue_actuals, public.card_revenues` — les recettes saisies seraient perdues, l'instantané les garde. |
| 96 — `CRM-070` T1 | `supabase/migrations/0096_acces_effectif_membre.sql` | **L'accès effectif d'un membre, lu par l'administrateur de son espace** (`docs/SPEC-membres.md` §3.3 ; `docs/SCHEMA.md` §9 bis.8 quater ; décision 635). Une fonction de lecture `public.acces_effectif_membre(uuid, uuid)`, `security definer`, `search_path` vide, garde `app.is_workspace_admin` en premier (`42501` sinon) ; `execute` révoqué à `public` et `anon`, accordé à `authenticated`. **Aucune table, politique ni donnée n'est touchée.** | Migrations 2 (`app.resolve_access`), 34 (lecture transitive d'un track), 63 (`app.workspace_role_pour`, `app.resolve_channel_access_pour`), 79 (`app.is_workspace_admin`). Indépendante de 91 à 95. | Aucun verrou. **Vérification après application** : avec un jeton `viewer`, `POST /rest/v1/rpc/acces_effectif_membre` rend `403` `reserve_aux_administrateurs`. Retour arrière : `drop function public.acces_effectif_membre(uuid, uuid)`. |
| 97 — `CRM-070` T3 | `supabase/migrations/0097_inscrire_attente.sql` | **Inscrire ou remplacer une attente en une transaction** (`docs/SPEC-membres.md` §3.2, §5 point 3 ; `docs/SCHEMA.md` §9 bis.8 quinquies). Une fonction `public.inscrire_attente(uuid, text, text)`, `security invoker` — les politiques existantes de `workspace_invitations` décident —, `search_path` vide, garde nommée `app.is_workspace_admin` (`42501` `reserve_aux_administrateurs`), adresse normalisée, refus `22023` `adresse_invalide` et `role_invalide` ; `execute` révoqué à `public` et `anon`, accordé à `authenticated`. **Aucune table, politique ni donnée n'est touchée.** | Migrations 75 (`workspace_invitations` et ses politiques) et 79 (`app.is_workspace_admin`). Indépendante de 91 à 96. | Aucun verrou. **Vérification après application** : avec un jeton `viewer`, `POST /rest/v1/rpc/inscrire_attente` rend `403` `reserve_aux_administrateurs`. Retour arrière : `drop function public.inscrire_attente(uuid, text, text)`. |
| 98 — `CRM-109` T1 | `supabase/migrations/0098_refus_admission.sql` | **Le journal des refus d'admission d'une adresse attendue** (`docs/SPEC-refus-admission.md` §3 ; `docs/SCHEMA.md` §9 bis.8 sexies ; décisions 640 et 644). Une table `public.admission_refus` (une trace par attente, cascade sur `workspace_invitations`, RLS en lecture pour l'administrateur de l'espace, 90 jours), une fonction `public.journaliser_refus_admission(text, text)` `security definer` exécutable par `service_role` seul, une fonction `app.purger_refus_admission()` et un job `pg_cron` quotidien `p2enjoy-purge-refus-admission` (3 h 53, minute distincte des trois autres jobs). **Aucune donnée existante n'est touchée.** | Migrations 18 (`pg_cron`), 75 (`workspace_invitations`), 79 (`app.is_workspace_admin`). Indépendante de 91 à 97. **L'échangeur (`supabase/functions/session`) l'alimente depuis `CRM-109` T2** : son code part avec la livraison de `main`. **Ordre sans risque dans les deux sens** : un échangeur arrivé avant la migration voit son appel échouer, consigne `refus_non_journalise` et rend la même réponse ; une migration arrivée seule laisse la table vide. | Verrou bref à la création de la clé étrangère sur `workspace_invitations`. **Vérification après application** : `select jobname, schedule from cron.job where jobname = 'p2enjoy-purge-refus-admission'` rend `53 3 * * *` ; avec un jeton `viewer`, `GET /rest/v1/admission_refus` rend `[]`. Retour arrière : `select cron.unschedule('p2enjoy-purge-refus-admission')`, puis `drop function app.purger_refus_admission()`, `drop function public.journaliser_refus_admission(text, text)`, `drop table public.admission_refus`. |
| 99 — `CRM-109` T3 | `supabase/migrations/0099_attentes_refus.sql` | **La plateforme lit la trace du dernier refus avec chaque attente** (`docs/SPEC-refus-admission.md` §3, §5 ; `docs/SCHEMA.md` §9 bis.8 sexies). `public.plateforme_attentes(uuid)` est **retirée puis recréée** — son type de retour gagne `refus_motif`, `refus_premier`, `refus_dernier`, `refus_nombre`, `NULL` sans trace ou au-delà de 90 jours —, avec la même garde `app.exiger_superadmin`, le même `search_path` vide et les mêmes privilèges (`execute` à `authenticated` et `service_role`). **Aucune table ni donnée touchée.** | Migrations 89 (`plateforme_attentes`) et 98 (`admission_refus`). **La webapp de la même révision lit les quatre colonnes** : livrer la migration et la webapp ensemble ; une webapp plus ancienne ignore les colonnes en trop, une webapp neuve sur l'ancienne fonction lit `NULL` et dit « Aucune tentative refusée ». | Aucun verrou durable (le `drop` et le `create` sont dans la transaction de la migration). **Vérification après application** : `select pg_get_function_result('public.plateforme_attentes(uuid)'::regprocedure)` cite `refus_nombre integer` ; sans session, `POST /rest/v1/rpc/plateforme_attentes` rend `401`. Retour arrière : recréer la fonction de la migration 89 (`supabase/migrations/0089_plateforme.sql`), même nom, même garde. |
| 100 — `CRM-067` T1 | `supabase/migrations/0100_activites.sql` | **Les activités réalisées d'une affaire et leurs participants** (`docs/SPEC-activites.md` §3 ; `docs/SCHEMA.md` §5 ; décisions 647 à 650). Deux tables neuves, `card_activities` (type `call`/`meeting`/`visio`, `occurred_at` jamais futur, `duration_minutes`, `subject`, `body`, pierre tombale) et `card_activity_participants` (un contact lié à l'affaire ou un membre de l'espace) ; triggers d'insertion, de correction et de retrait ; sept politiques — celles d'un commentaire, modération bornée au retrait — ; privilèges de colonne. **Aucune donnée existante n'est touchée.** | Migrations 11 (`cards`), 45 (`contacts`, `card_contacts`), et les fonctions `app.can_read_card`, `app.can_write_card`, `app.is_workspace_admin`. **La webapp ne lit les activités qu'avec `CRM-067` T2** : livrée seule, la migration ne change rien à l'écran. | Verrou bref à la création des clés étrangères vers `cards`, `contacts` et `profiles`. **Vérification après application** : `select count(*) from pg_policies where tablename in ('card_activities','card_activity_participants')` rend 7 ; sans session, `GET /rest/v1/card_activities` rend `401`. Retour arrière : `drop table public.card_activity_participants, public.card_activities` puis `drop function app.card_activities_verifier_date(timestamptz), app.card_activities_avant_insertion(), app.card_activities_avant_maj(), app.card_activities_apres_retrait(), app.card_activity_participants_verifier()`. |
| 101 — `CRM-114` T1 | `supabase/migrations/0101_famille_organizations.sql` | **La neuvième famille du connecteur MCP, `organizations`** (`docs/SPEC-organisations.md` §5 ; décisions 658, 659, 660 et 663), ajoutée après `contacts` aux quatre listes fermées : la contrainte `mcp_droits_famille`, `public.mcp_autorise`, `public.mcp_compte` et `public.mcp_poser_droits`, reprises de `0095` à l'identique hormis la liste. **Aucune table, aucune politique, aucune donnée ne change.** | Migrations 90, 94 et 95 (le registre du connecteur et ses fonctions). | Aucun verrou notable. **Vérification après application** : `select pg_get_constraintdef(oid) from pg_constraint where conname = 'mcp_droits_famille'` cite `organizations` ; `mcp_autorise(ws, 'organizations', 'consulter')` rend un booléen et non `22023`. Retour arrière : `delete from public.mcp_droits where famille = 'organizations'`, puis réappliquer la section 8 de `0095`. |
| 102 — `CRM-113` T1 | `supabase/migrations/0102_generateur_ia_affaire.sql` | **Le générateur de workflow connaît les champs natifs de l'affaire et réutilise le catalogue sous un libellé surchargé** (`docs/SPEC-ia.md` §14 ; décisions 646 et 677). Deux fonctions neuves, `app.reserved_native_fields()` et `app.ai_step_overrides` ; cinq reprises de `0086` aux seuls ajouts près : la forme admet `libelle` et `probabilite` d'une étape, deux défauts nouveaux (`step_probability_invalid`, `native_field`), la composition vivante rend les noms effectifs, les deux acceptations écrivent les surcharges d'étape. **Aucune table, aucune donnée ne change.** | Migrations 83, 84 et 86 (l'assistant IA). **Doit précéder la bascule de `CRM-111`**, qui réécrira `app.defauts_proposition_ia` (décision 677). La fonction `ia` et l'écran ne la mettent à profit qu'avec `CRM-113` T2 et T3 : livrée seule, elle ne change rien à l'écran, et une révision déjà enregistrée reste valide. | Aucun verrou notable. **Vérification après application** : `select count(*) from app.reserved_native_fields()` rend 35 (la clé de l'étape se vérifie après la 103). Retour arrière : réappliquer les sections 1, 2, 4, 5 et 6 de `0086`, puis `drop function app.ai_step_overrides(uuid, jsonb, text, numeric, boolean), app.reserved_native_fields()` ; les surcharges d'étape déjà écrites restent des surcharges ordinaires. |
| 103 — `CRM-113` T5 | `supabase/migrations/0103_generateur_ia_anglais_casse.sql` | **Tout en anglais, la casse ignorée** (`docs/SPEC-ia.md` §14.3 à §14.5 ; décision 679, arbitrages du responsable). Quatre fonctions de `0102` reprises aux seuls changements près : l'étape porte `label` et `probability` (au lieu de `libelle` et `probabilite`), l'enveloppe des deux codes nouveaux devient `{key}` et `{key, native}`, et les libellés d'étape se comparent sans la casse. **Aucune table, aucune donnée ne change.** | **La 102, juste avant** : elle redéfinit quatre de ses fonctions. Livrée avec la fonction `ia` et la webapp de `CRM-113` T5, qui écrivent et lisent `label` et `probability` : une fonction `ia` antérieure produirait des étapes sans nom surchargé, que la base accepterait sans surcharge. | Aucun verrou notable. **Vérification après application** : `select public.proposition_du_workflow(id) -> 'etapes' -> 0 ? 'label' from public.workflows limit 1` rend `true`. Retour arrière : réappliquer les sections 2, 3, 4 et 5 de `0102`. |
| 104 — `CRM-013` (INC-238) | `supabase/migrations/0104_dates_lignes_protegees.sql` | **La date de naissance d'une ligne de coût et d'une ligne de recette ne se choisit plus** (`docs/SPEC-permissions-rls.md` §4.4.7 ; `docs/SCHEMA.md` « Migration `0104` » ; décision 687). `authenticated` perd `INSERT` et `UPDATE` sur `created_at` et `updated_at` de `card_costs` et de `card_revenues` ; les autres colonnes gardent leurs privilèges, colonne par colonne. **Aucune table, aucune donnée ne change.** | **Après la 51 et la 95**, qui posent le privilège de table : rejouées seules, elles rouvrent les deux dates. Aucune webapp, aucune fonction ni image `mcp` à redéployer : aucun appelant n'envoie ces colonnes (relu dans le code). | Aucun verrou notable (privilèges seulement). **Vérification après application** : `select has_column_privilege('authenticated', 'public.card_costs', 'created_at', 'insert')` rend `false`, et la même requête sur `label` rend `true`. Retour arrière : `grant insert, update on public.card_costs, public.card_revenues to authenticated`. |
| 105 — `CRM-057` tranche 2 | `supabase/migrations/0105_mail_message_reads.sql` | **Lu / non lu dans l'inbox** (`docs/SPEC-mail-subsystem.md` §18 bis ; `docs/SCHEMA.md` « Migration `0105` » ; décisions 715 et 716). La table `mail_message_reads` (lecture de ses lignes seules, aucune écriture directe), `mark_messages_read` et `mark_message_unread` (`SECURITY DEFINER`), la colonne calculée `is_read`, et `inbox_arborescence()` **retirée puis recréée** avec `unread_count` à côté de `nombre`. **Aucune donnée existante ne change, aucune lecture n'est fabriquée** : les messages déjà reçus naissent non lus pour tous. | **Après la 28** (`inbox_arborescence`, `app.peut_voir_message`). Livrée avec la webapp de `main` (l'écran lit `is_read` et `unread_count`) et l'**image `mcp` reconstruite** (le connecteur demande `is_read`) : une webapp antérieure ignore les deux colonnes sans erreur ; une webapp postérieure sans la migration verrait sa liste refusée (`42703`). | Aucun verrou notable (une table neuve et vide). **Vérification après application** : `select to_regclass('public.mail_message_reads')` n'est pas nul, et `select pg_get_function_result('public.inbox_arborescence'::regproc)` cite `unread_count`. Retour arrière : `drop function public.is_read(public.mail_messages), public.mark_message_unread(uuid), public.mark_messages_read(uuid[]); drop table public.mail_message_reads; drop function public.inbox_arborescence();` puis réappliquer la section 5 de `0028` (son type rendu diffère : un `create or replace` seul serait refusé). |
| 106 — `CRM-058` tranche 2 | `supabase/migrations/0106_envoi_cci_pieces_jointes.sql` | **Copie cachée et pièces jointes à l'envoi** (`docs/SPEC-mail-subsystem.md` §19 bis ; `docs/SCHEMA.md` « Migrations `0106` et `0107` » ; décisions 719 et 720). Deux colonnes de copie cachée, le bucket privé `mail-outbound-attachments`, deux prédicats de stockage, `queue_outbound_email` **retirée puis recréée** (`p_bcc`, `p_attachments`, trois refus de plus), `reserver_envois` et `marquer_envoi_reussi` recréées, `depots_envoi_abandonnes`. **Aucune donnée existante ne change.** | **Après la 60** (`app.mail_outbox_inserer`) **et la 30**. Livrée avec la webapp de `main` — une webapp antérieure continue de mettre en file, les deux paramètres nouveaux ayant une valeur par défaut, mais n'offre ni copie cachée ni pièce —, l'**image `mail-sync`** (sans elle, `reserver_envois` rend deux colonnes que l'ancien worker ignore : la copie cachée ne serait pas remise et les pièces pas jointes) et l'**image `mcp`**. | Aucun verrou notable. **Vérification après application** : `select has_function_privilege('authenticated', 'public.queue_outbound_email(uuid, uuid, text[], text, text, text[], uuid, text[], jsonb)', 'execute')` rend `true`, et `select public from storage.buckets where id = 'mail-outbound-attachments'` rend `false`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migrations `0106` et `0107` ». |
| 107 — `CRM-058` tranche 2 | `supabase/migrations/0107_envoi_pieces_jointes_stockage.sql` | **Les trois politiques de stockage des pièces à envoyer**, sous `supabase_admin` : dépôt dans son dossier, lecture et retrait de ses propres dépôts, toutes bornées au bucket `mail-outbound-attachments`. | **Après la 106**, dont elle appelle les prédicats. | Aucun verrou notable. **Vérification après application** : `select count(*) from pg_policies where schemaname = 'storage' and tablename = 'objects'` rend `4`. Retour arrière : `drop policy mail_outbound_attachments_depot, mail_outbound_attachments_lecture, mail_outbound_attachments_retrait on storage.objects` sous `supabase_admin`. |

**Ce que la migration 12 ajoute au contrat d'exploitation.** Un seul point, mais il casse
potentiellement des appelants existants :

- **`cards` n'est plus modifiable colonne par colonne comme avant.** Contrôle à exécuter **avant**
  application, sur la base cible : recenser les intégrations, jetons d'API et scripts qui font un
  `PATCH /rest/v1/cards` avec un jeton `authenticated`, et vérifier quelles colonnes ils écrivent.
  Celles qui touchent `current_step_id` doivent être portées sur `POST /rest/v1/rpc/move_card`
  **avant** l'application, faute de quoi elles tomberont en `403`. Le message de refus divulgue la
  commande `GRANT` à exécuter — comportement de PostgREST, INC-026 : ne pas la suivre, elle
  rouvrirait la garde.

**Ce que la migration 39 ajoute au contrat d'exploitation.** Un seul point, et il est de
vérification et non de rupture :

- **l'empreinte de composition doit être constatée inchangée sur la base cible AVANT et APRÈS
  l'application.** `workflows.source_composition_fingerprint` porte des valeurs figées par
  `copy_workflow_to_track`, et la vue `public.workflow_derivations` les compare à l'empreinte
  courante. Relever `select id, app.workflow_composition_fingerprint(id) from public.workflows;`
  avant application, puis après : les deux relevés doivent être **identiques ligne à ligne**. Une
  seule divergence signalerait que la forme canonique a bougé, et que toutes les copies de
  production vont se déclarer divergentes sans qu'aucune n'ait été modifiée.

**Ce que la migration 15 ajoute au contrat d'exploitation.** Trois points, et le premier est
d'exploitation pure :

- **La réplication logique devient une dépendance de fonctionnement.** `card_comments` est la
  première table publiée sur `supabase_realtime`. Si le service `realtime` est arrêté sans que son
  slot soit supprimé, PostgreSQL **conserve** le WAL que le slot n'a pas consommé, indéfiniment.
  Contrôle à inscrire dans la supervision : `select slot_name, active,
  pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)) from pg_replication_slots`.
  Un slot inactif dont le retard croît est une alerte, pas une curiosité.
- **La suppression d'un commentaire DÉTRUIT son contenu**, et c'est voulu (`docs/SPEC-cards.md`
  §13.4). Aucune restauration n'est possible autrement que par une sauvegarde antérieure. Si une
  obligation d'archivage devait s'appliquer aux commentaires, elle devrait être posée **avant**
  la mise en service, non après.
- **`authenticated` n'a jamais le privilège `DELETE`** sur cette table, ni aucune politique de
  suppression. Toute intégration qui tenterait un `DELETE /rest/v1/card_comments` recevra `403`.
  C'est le comportement voulu ; le message de refus divulgue la commande `GRANT` qui l'ouvrirait
  (INC-026) — ne pas la suivre.

**Ce que la migration 16 ajoute au contrat d'exploitation.** Quatre points, et les trois premiers
doivent être lus **avant** l'application sur une base déjà en service :

- **`card_events` CROÎT SANS BORNE, et rien ne la purge.** Chaque création de card, chaque
  déplacement, chaque changement de responsable, chaque archivage, chaque mise à la corbeille et
  chaque écriture de valeur de formulaire y ajoute une ligne. Aucune rétention n'est écrite : ce
  serait une décision de conformité que personne n'a prise (`docs/SPEC-cards.md` §14.13, point n° 2).
  Contrôle à inscrire dans la supervision : `select pg_size_pretty(pg_total_relation_size(
  'public.card_events'))`, et une alerte sur sa dérivée plutôt que sur sa valeur.
- **AUCUNE ÉCRITURE N'EST POSSIBLE, PAS MÊME AVEC LA CLÉ DE SERVICE.** C'est voulu — c'est ce que
  l'unité livre. Toute intégration, tout script de reprise, tout import qui tenterait un
  `POST /rest/v1/card_events` recevra `403`. Il n'existe **aucun** chemin d'écriture applicatif :
  seule une intervention du **propriétaire de la base** peut insérer une ligne, et elle
  contredirait la propriété que la table garantit.
- **La table est APPEND-ONLY, y compris pour l'exploitation.** Une correction de donnée par `UPDATE`
  est refusée par trigger, pour tous les rôles. Une reprise de données passe donc par une
  suppression et une réécriture sous le rôle propriétaire, ou par rien.
- **Une suppression physique de card emporte sa mémoire** (cascade). C'est la contrepartie assumée
  du maintien de ce geste d'exploitation ; le produit, lui, n'expose aucune suppression physique.

**Ce que la migration 13 ajoute au contrat d'exploitation.** Deux points, à lire avant de
l'appliquer sur une base déjà en service :

- **Des transitions qui passaient aujourd'hui seront refusées demain.** La sixième vérification
  refuse tout déplacement vers une étape dont un champ `required` n'est pas renseigné, et toute
  transition dont le `require_fields` n'est pas satisfait. Contrôle à exécuter **avant**
  application, sur la base cible : la requête ci-dessous liste les cards qui ne pourraient plus
  franchir la transition sortante de leur étape courante. Une liste non vide n'interdit pas
  d'appliquer la migration — c'est le comportement voulu —, mais elle doit être **connue**, et les
  valeurs manquantes saisies avant que les utilisateurs ne butent dessus.

À exécuter **avant** l'application de la migration 13 — elle emploie donc la définition de « non
renseigné » du §6.6 en clair, `app.valeur_de_champ_est_vide` n'existant pas encore sur la base
cible :

```sql
-- Cards dont une transition sortante serait désormais refusée pour champs manquants.
select c.id, c.title, t.label as transition, f.key as champ_manquant
  from public.cards c
  join public.workflow_transitions t
    on t.workflow_id = c.workflow_id and t.from_step_id = c.current_step_id
  join public.form_fields f
    on f.workflow_id = c.workflow_id and f.archived_at is null
 where c.archived_at is null and c.deleted_at is null
   and (exists (select 1 from public.form_field_rules r
                 where r.field_id = f.id and r.step_id = t.to_step_id
                   and r.visibility = 'required')
        or f.id = any (coalesce(t.require_fields, '{}'::uuid[])))
   and not exists (
       select 1 from public.card_field_values v
        where v.card_id = c.id and v.field_id = f.id
          and v.value is not null
          and jsonb_typeof(v.value) <> 'null'
          and not (jsonb_typeof(v.value) = 'string' and btrim(v.value #>> '{}') = '')
          and not (jsonb_typeof(v.value) = 'array'  and jsonb_array_length(v.value) = 0))
 order by c.title, f.position;
```

Sur une base **antérieure** à la migration 13, `public.card_field_values` n'existe pas : la
sous-requête est alors à retirer, et la liste obtenue est l'ensemble **complet** des transitions qui
deviendront refusées — ce qui est le cas le plus fréquent, aucune valeur n'ayant pu être saisie.

- **`public.cards` reçoit une contrainte d'unicité supplémentaire**, `cards_id_workflow_id_key`.
  Elle ne peut refuser aucune ligne — `id` est déjà clé primaire — et ne change donc aucun
  comportement ; mais elle crée un index, dont le coût est à connaître sur une table volumineuse.

**Ce que la migration 12 ne fait pas, et qui reste dû.** La **sixième** vérification de la garde —
« les champs requis de l'étape cible sont renseignés » — n'était **pas écrite** : elle lit
`card_field_values`. **LIVRÉE PAR LA MIGRATION 13** (`CRM-036`), qui redéfinit `move_card` : INC-047
est close, et la dépendance d'ordre 12 → 13 est inscrite au registre ci-dessus. Le commentaire
exigé par une transition n'est **conservé
nulle part** tant que `card_comments` n'existe pas (INC-048, `CRM-043`), et aucun `card_event` n'est
écrit (`CRM-044`). `email_local_part` **n'est plus modifiable directement depuis la migration 14**
(`CRM-013`) : INC-050 est close, et la dépendance d'ordre 12 → 14 est inscrite au registre
ci-dessus, au même titre que la 12 → 13.

**Ce que la migration 14 ajoute au contrat d'exploitation.** Trois points, et le premier est le
seul de tout ce registre qui puisse rendre une colonne silencieusement en lecture seule.

1. **Toute colonne ajoutée plus tard à `public.cards` sera FERMÉE par défaut.** Le mécanisme est
   un `grant update (…)` énumératif : une colonne absente de la liste n'est pas modifiable. Une
   migration ultérieure qui ajouterait une colonne destinée à l'écriture **doit** l'ajouter à
   l'énumération de la migration 14. `supabase/tests/0015_colonnes_protegees.test.sql` énumère les
   douze colonnes ouvertes une par une **et en compte le total**, de sorte que l'oubli fasse
   échouer la suite plutôt que de se découvrir en production.
2. **Un client qui renvoie la ligne entière en `PATCH` recevra désormais `403`.** Le privilège se
   vérifie sur les colonnes **nommées**, non sur les valeurs changées : réécrire
   `email_local_part` à sa valeur courante est refusé tout autant. MESURÉ. Aucun client du dépôt
   ne procède ainsi ; un intégrateur externe, peut-être.
3. **`service_role` conserve l'écriture.** Le seed en dépend. Un service porteur de cette clé —
   `mail-sync` à partir de `CRM-051` — n'est donc arrêté par rien s'il se trompe de colonne. La
   question devra être reposée à ce moment-là, et non découverte alors.

**Ce que la migration 14 ne fait pas, et qui reste dû à `CRM-013`.** Cinq de ses six cibles portent
sur des tables qui n'existent pas : `mail_inbound_accounts.secret_id` et
`mail_outbound_identities.secret_id` (`CRM-052`, `CRM-053`), `api_tokens.token_hash` (`CRM-073`),
`card_events` et `audit_log` (`CRM-044`, `CRM-072`). Les preuves de refus n° 6 et n° 8 de
`docs/SPEC-permissions-rls.md` §7 restent donc hors d'atteinte, et l'unité reste `[~]`.

**Ce que la migration 11 ajoute au contrat d'exploitation.** Deux points, à lire avant de
l'appliquer sur une base déjà en service :

1. **Un channel occupé ne change plus de workflow.** C'est la conséquence structurelle de la clé
   composite `cards (channel_id, workflow_id)`, et la règle n'a été décidée par personne — INC-046.
   Contrôle à exécuter **avant** application, sur la base cible : si des cards existent déjà et
   qu'une opération d'exploitation prévoit de repointer le workflow d'un channel, elle deviendra
   impossible sans vider ce channel.
2. **La garde d'archivage d'un nœud du catalogue devient active.** Un nœud qu'une card **active**
   occupe ne peut plus être archivé (`42501`, `node_occupied`). Une card archivée ou en corbeille
   n'occupe rien. Une procédure d'exploitation qui archivait des nœuds en masse doit donc être
   revue.

**Frontière historique de la migration 10, fermée par la 21.** La migration 10 n'écrit aucune
politique sur `public.profiles`, `public.workspaces` et `public.workspace_members`; la migration 21
les livre ensemble avec leurs ACL et la garde du dernier administrateur. Elle n'écrivait pas non
plus `app.can_read_card`, arrivée avec la migration 11.

**Frontière historique de la migration 9, fermée par la 19.** `copy_workflow_to_track`
(migration 7) était initialement écrite avant `form_fields` et ne copiait aucun formulaire.
La migration 19 redéfinit la fonction après la création des tables : champs, règles et exigences
sont remappés dans la même transaction. Une production arrêtée entre les migrations 9 et 19 garde
donc temporairement l'ancien comportement ; le runner doit aller jusqu'à la dernière migration
avant d'ouvrir l'API.

**VÉRIFICATION OBLIGATOIRE AVANT D'APPLIQUER LA MIGRATION 3.** Elle ajoute une clé étrangère sur
`public.track_members`. Si cette table contenait une ligne dont `track_id` ne correspond à aucun
track, l'`alter table` échouerait — et comme PostgREST attend la terminaison réussie du
`migrations-runner`, **la pile ne redémarrerait plus**. Aucun `not valid` n'est employé pour
contourner : il rendrait la contrainte décorative sur les lignes existantes
(`docs/JOURNAL.md`, décision 55).

```sql
-- Doit rendre zéro ligne. Sinon, arbitrer les orphelins AVANT d'appliquer la migration.
select tm.track_id, tm.user_id
  from public.track_members tm
 where not exists (select 1 from public.tracks t where t.id = tm.track_id);
```

**VÉRIFICATION OBLIGATOIRE AVANT D'APPLIQUER LA MIGRATION 4.** Même motif que la migration 3, sur
l'autre table de droits fins : elle ajoute une clé étrangère sur `public.channel_members`. Une
ligne orpheline ferait échouer l'`alter table` et **empêcherait la pile de redémarrer**.

```sql
-- Doit rendre zéro ligne. Sinon, arbitrer les orphelins AVANT d'appliquer la migration.
select cm.channel_id, cm.user_id
  from public.channel_members cm
 where not exists (select 1 from public.channels c where c.id = cm.channel_id);
```

**La migration 4 ajoute aussi une contrainte d'unicité à `public.tracks`**,
`tracks_id_workspace_id_key` sur `(id, workspace_id)`. L'ajout est **additif et sans risque** :
`(id)` étant déjà la clé primaire, le couple est unique par construction et ne peut refuser aucune
ligne existante. Il n'exige donc aucune vérification préalable, mais il coûte la construction d'un
index — négligeable à la cardinalité des tracks d'un workspace, à surveiller si elle devenait
grande. Cette contrainte est la **condition** de la clé composite de `channels` : la retirer
rendrait la seconde impossible à recréer (`docs/SPEC-channels.md` §2.4).

**VÉRIFICATION OBLIGATOIRE AVANT D'APPLIQUER LA MIGRATION 6.** Elle ajoute une clé étrangère sur
`public.channels`. Une ligne dont `workflow_id` ne correspondrait à aucun workflow ferait échouer
l'`alter table` et **empêcherait la pile de redémarrer**. Le cas est réel : `CRM-021` a livré la
colonne nullable, et toute valeur posée à la main avant cette migration serait orpheline.

```sql
-- Doit rendre zéro ligne. Sinon, arbitrer les orphelins AVANT d'appliquer la migration.
select c.id, c.workflow_id
  from public.channels c
 where c.workflow_id is not null
   and not exists (select 1 from public.workflows w
                    where w.id = c.workflow_id and w.workspace_id = c.workspace_id);
```

**La migration 6 ajoute aussi une contrainte d'unicité à `public.workflow_nodes_catalog`**,
`workflow_nodes_catalog_id_workspace_id_key` sur `(id, workspace_id)`. L'ajout est **additif et
sans risque**, pour la même raison que son jumeau sur `tracks` : `(id)` étant déjà la clé primaire,
le couple est unique par construction. Cette contrainte est la **condition** de la clé composite
des étapes ; la retirer rendrait la seconde impossible à recréer.

**La contrainte `NOT NULL` de `channels.workflow_id` n'est pas posée par cette migration.** Elle
reste due par `CRM-033` (INC-029). Une reprise des channels existants sera nécessaire ce jour-là :
tout channel sans workflow devra en recevoir un **avant** que la contrainte ne soit posée, sans quoi
l'`alter table` échouera et bloquera le démarrage de la pile.

**Particularité des migrations 3 à 6 : leurs contraintes de valeur sont convergentes.** Elles sont
posées par `drop constraint if exists` suivi d'`add constraint`, et non dans le `create table`,
qui porte `if not exists` et ne réparerait donc jamais une contrainte retirée à la main sur une
base existante. Conséquence en production : chaque passage **revalide** la table. Sur `tracks`,
`channels`, le catalogue et les workflows, dont la cardinalité est celle d'un workspace, le coût est
négligeable ; la propriété
achetée est que le schéma converge vers ce que le dépôt déclare.

**La migration 6 va plus loin, et c'est un correctif.** Ses **clés étrangères et ses unicités** sont
convergentes elles aussi, par un mécanisme qui compare la définition réelle rendue par
`pg_get_constraintdef` à celle attendue et ne reconstruit que si elles diffèrent — la
reconstruction d'un index n'étant pas le prix négligeable d'une revalidation de `CHECK`. Sans cela,
une clé composite remplacée à la main par une clé simple **du même nom** survivrait à tous les
rejeux : la base resterait durablement affaiblie et rien ne le signalerait
(`docs/JOURNAL.md`, décision 78). Les migrations 3, 4 et 5 **n'ont pas** cette propriété sur leurs
clés étrangères : `docs/INCONSISTENCY_REPORT.md`, **INC-035**, en attente d'arbitrage.

**Toutes les migrations du dépôt sont idempotentes.** Le conteneur `migrations-runner` ne tient
aucun registre : il rejoue l'intégralité du répertoire à chaque démarrage de la pile
(`docs/DAT.md` §3.2, `docs/JOURNAL.md` décision 20). Une migration réappliquée sur une base déjà
migrée doit donc réussir sans effet de bord — vérifié par `scripts/verify-migrations.sh`.

**En production, cette propriété cesse d'être un confort de développement pour devenir une propriété
de sûreté** (`docs/JOURNAL.md`, décision 489) : la production rejouant le répertoire entier à chaque
fenêtre, une migration qui échouerait au second passage arrêterait la migration en cours de
répertoire. Le mode d'échec exact a déjà été mesuré une fois, sur la contrainte de vocabulaire de
`public.card_events` — voir §7, INC-144, levé le 2026-08-18.

| 108 — `CRM-111` T2.1 | `supabase/migrations/0108_card_placements.sql` | **La table des rattachements et la reprise** (`docs/SPEC-rattachements.md` §3.1, §10, §14 ; `docs/SCHEMA.md` « Migration `0108` » ; décision 705). `card_placements`, un rattachement par affaire repris de `cards`, le miroir par déclencheur, `app.readable_channel_ids()` et la politique de lecture. **Rien de visible ne change** : aucun appelant ne lit encore la table. | Aucune : se livre seule, avec n'importe quelle webapp de `main` postérieure à la 105. | Une insertion par affaire, sous verrou de la table neuve ; `cards` n'est que lue. **Vérification après application** : `select count(*) from public.cards c left join public.card_placements p on p.card_id = c.id where p.id is null or (c.channel_id, c.current_step_id, c.position, c.owner_id, c.amount, c.next_action_at, c.archived_at) is distinct from (p.channel_id, p.current_step_id, p.position, p.owner_id, p.amount, p.next_action_at, p.archived_at)` rend **0**. **Retour arrière, sans perte** : `drop trigger card_placements_mirror_insert on public.cards; drop trigger card_placements_mirror_update on public.cards; drop function app.card_placements_mirror_insert(), app.card_placements_mirror_update(); drop table public.card_placements;`. |
| 109 — `CRM-111` T2.2 | `supabase/migrations/0109_card_placements_lectures.sql` | **Les lectures passent aux rattachements** (`docs/SPEC-rattachements.md` §2 bis.1, §3.3, §5 ; `docs/SCHEMA.md` « Migration `0109` »). `placement_id` dans `card_field_values`, `card_sequence_enrollments` et `card_events`, repris et posé par déclencheur ; vingt fonctions de lecture lisent `card_placements`, signatures inchangées. **Rien de visible ne change** : 45 empreintes de lecture identiques avant et après. | **Après la 108** (`card_placements`). Se livre avec n'importe quelle webapp de `main` postérieure. | Une mise à jour de chaque valeur, inscription et événement de rattachement ; la reprise de `card_events` suspend son déclencheur d'immuabilité le temps d'une instruction, sous garde d'empreinte (décision 670). **Vérification après application** : `select count(*) from public.card_events where (type in ('moved','assigned','channel_changed','workflow_changed','archived','unarchived','snoozed','woken','stalled','field_changed')) <> (placement_id is not null)` rend **0**, et `select count(*) from public.card_field_values where placement_id is null` rend **0**. **Retour arrière, sans perte** : réappliquer les définitions des vingt fonctions depuis leurs migrations d'origine (`docs/SCHEMA.md` « Migration `0109` » les nomme), `drop trigger card_field_values_fill_placement on public.card_field_values; drop trigger card_sequence_enrollments_fill_placement on public.card_sequence_enrollments; drop trigger card_events_fill_placement on public.card_events;`, `drop function app.fill_placement_from_card(), app.card_events_fill_placement();`, puis retirer les trois colonnes `placement_id` (celle de `card_events` exige de suspendre `card_events_refuser_maj` le temps de l'`alter`, ce qui n'écrit aucune ligne). |
| 110 — `CRM-111` T2.3.0 | `supabase/migrations/0110_card_placements_ecriture.sql` | **La fondation des écritures par rattachement** (`docs/SPEC-rattachements.md` §4, §5 ; `docs/SCHEMA.md` « Migration `0110` »). La timeline d'un rattachement écrite par `card_placements`, le miroir inverse vers `cards`, la mise à jour des sept colonnes ouvertes par `authenticated` sous `card_placements_update`. **Rien de visible ne change.** | **Après la 109.** | Aucune donnée touchée ; des déclencheurs et une politique. **Vérification après application** : `select count(*) from pg_trigger where tgrelid = 'public.card_placements'::regclass and tgname in ('card_placements_write_events', 'card_placements_mirror_to_card')` rend **2**, et `select count(*) from pg_trigger where tgname = 'card_events_apres_maj_sommeil'` rend **0**. **Retour arrière** : réappliquer `app.card_events_apres_maj_card` et `app.card_events_apres_maj_sommeil` de `0042` avec `create trigger card_events_apres_maj_sommeil after update of snoozed_until on public.cards for each row execute function app.card_events_apres_maj_sommeil();`, puis `drop trigger card_placements_write_events on public.card_placements; drop trigger card_placements_mirror_to_card on public.card_placements; drop function app.card_placements_write_events(), app.card_placements_mirror_to_card(), public.ecriture_permise(public.card_placements); drop policy card_placements_update on public.card_placements; revoke update on public.card_placements from authenticated;`. |
| 111 — `CRM-111` T2.3.1 | `supabase/migrations/0111_sommeil_par_rattachement.sql` | **Le sommeil d'un rattachement** (`docs/SPEC-rattachements.md` §5 ; `docs/SCHEMA.md` « Migration `0111` »). `snooze_card(p_placement, until)` et `wake_card(p_placement)` remplacent les formes par affaire, supprimées. | **Après la 110.** **Se livre avec la webapp et l'image `mcp` de `main`** : une webapp ou un connecteur antérieurs appelleraient la forme supprimée et verraient le geste refusé (`404` de PostgREST, fonction introuvable) ; aucune donnée n'est en jeu. | Deux fonctions remplacées. **Vérification après application** : `select pg_get_function_identity_arguments('public.snooze_card'::regproc)` rend `p_placement uuid, until timestamp with time zone`. **Retour arrière** : `drop function public.snooze_card(uuid, timestamptz), public.wake_card(uuid);` puis réappliquer les deux fonctions de `0044`, avec la webapp et l'image `mcp` d'avant. |
| 112 — `CRM-111` T2.3.2 | `supabase/migrations/0112_colonnes_ouvertes_par_rattachement.sql` | **Les colonnes ouvertes s'écrivent sur le rattachement** (`docs/SPEC-rattachements.md` §3.2 ; `docs/SCHEMA.md` « Migration `0112` »). Le responsable, le montant, la probabilité, la prochaine action et son échéance, la position et l'archivage se ferment sur `cards` pour `authenticated`. | **Après la 111.** **Se livre avec la webapp et l'image `mcp` de `main`**, qui écrivent ces colonnes sur `card_placements` : une webapp antérieure verrait l'écriture de l'en-tête refusée (`403`). Le seed de `main` y est accordé. | Des privilèges seulement. **Vérification après application** : `select count(*) from information_schema.column_privileges where table_schema = 'public' and table_name = 'cards' and grantee = 'authenticated' and privilege_type = 'UPDATE'` rend **4**. **Retour arrière** : `grant update (owner_id, amount, probability_override, next_action, next_action_at, position, archived_at) on public.cards to authenticated;`. |
| 116 — `CRM-116` T2 | `supabase/migrations/0116_couleur_channels.sql` | **La couleur d'un channel** (`docs/SPEC-administration-arborescence.md` §14 ; `docs/SCHEMA.md` « Migration `0116` » ; décision 729). Colonne `channels.color`, cinq jetons de la charte, `neutral` par défaut, et son privilège de mise à jour (`grant update (color)`, le privilège étant accordé colonne par colonne depuis la `0037`). Les channels existants prennent `neutral` ; aucune donnée n'est réécrite. | **Après la 115** (le runner refuse un fichier non inscrit qui précède le dernier inscrit, §3.1). **Se livre avec la webapp de `main`** : une webapp postérieure sans la migration verrait sa lecture des channels refusée (`42703`) ; une webapp antérieure ignore la colonne. | Aucun verrou notable : un ajout de colonne à défaut constant. **Vérification après application** : `select color, count(*) from public.channels group by 1` rend `neutral` seul ; `select has_column_privilege('authenticated', 'public.channels', 'color', 'UPDATE')` rend `true`. **Retrait** : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0116` ». |
| 114 — `CRM-111` T2.3.3 | `supabase/migrations/0114_faire_avancer_un_rattachement.sql` | **Faire avancer un rattachement** (`docs/SPEC-rattachements.md` §5 ; `docs/SCHEMA.md` « Migration `0114` »). `move_card(p_placement, to_step_id, comment)` remplace la forme par affaire, supprimée. | **Après la 113.** **Se livre avec la webapp et l'image `mcp` de `main`** : un board antérieur verrait chaque déplacement refusé (PostgREST ne trouve plus la forme par affaire) ; aucune donnée n'est en jeu. | Une fonction remplacée. **Vérification après application** : `select pg_get_function_identity_arguments('public.move_card'::regproc)` rend `p_placement uuid, to_step_id uuid, comment text`. **Retour arrière** : `drop function public.move_card(uuid, uuid, text);` puis réappliquer la fonction de `0035`, avec la webapp et l'image `mcp` d'avant. |
| 117 — `CRM-111` T2.3.4 | `supabase/migrations/0117_changer_de_channel_un_rattachement.sql` | **Changer de channel un rattachement** (`docs/SPEC-rattachements.md` §5 ; `docs/SCHEMA.md` « Migration `0117` » ; décision 731). `move_card_to_channel(p_placement, …)` remplace la forme par affaire et rend le rattachement ; refus nouveau `already_attached`. Avec l'image `mcp` de `main`. **Vérification** : `select pg_get_function_arguments('public.move_card_to_channel(uuid,uuid,uuid,boolean)'::regprocedure)` commence par `p_placement uuid`. **Retour arrière** : supprimer la fonction, réappliquer celle de la `0017` avec l'image d'avant. |
| 119 — `CRM-111` T2.3.5 | `supabase/migrations/0119_armer_une_cadence_par_rattachement.sql` | **Armer une cadence sur un rattachement** (`docs/SPEC-rattachements.md` §5, §7 ; `docs/SCHEMA.md` « Migration `0119` »). `armer_sequence_relance(p_placement, …)` remplace la forme par affaire ; l'index d'inscription active passe à `placement_id` ; l'exécuteur juge l'inéligibilité par rattachement. Avec la webapp de `main`. **Vérification** : `select pg_get_function_arguments('public.armer_sequence_relance(uuid,uuid,uuid)'::regprocedure)` commence par `p_placement uuid`. **Retour arrière** : la fonction, l'index et l'exécuteur de la `0060`, avec la webapp d'avant. |
| 126 — `CRM-117` T2 | `supabase/migrations/0126_bucket_du_manuel.sql` | **Le bucket privé du manuel** (`docs/SPEC-manual.md` §14.1 ; `docs/SCHEMA.md` §9 septies ; décision 751). Sous `postgres`. | **Après la 125, avant la 127.** Sans la publication qui la suit, le bucket est vide. | Aucun verrou. **Vérification** : `select public from storage.buckets where id = 'manual'` rend `false`. **Retrait** : vider le bucket par l'API de stockage, puis `delete from storage.buckets where id = 'manual';`. |
| 127 — `CRM-117` T2 | `supabase/migrations/0127_lecture_du_manuel.sql` | **La lecture du manuel** : une seule politique sur `storage.objects`, `manual_select`, en lecture pour `authenticated`, bornée au bucket. Sous `supabase_admin` (patron des 29 et 107). | **Après la 126, avant la 128.** Puis `scripts/manuel/publier.sh --spark`. | Aucun verrou. **Vérification** : `select count(*) from pg_policies where schemaname = 'storage' and policyname = 'manual_select'` rend `1`. **Retrait** : `drop policy manual_select on storage.objects;` sous `supabase_admin`. |
| 129 — `CRM-118` T2.a | `supabase/migrations/0129_famille_workflows.sql` | **La dixième famille du connecteur MCP, `workflows`** (`docs/SPEC-mcp.md` §9.2 undecies ; décisions 752, 754 et 755), ajoutée après `structure` aux quatre listes fermées : la contrainte `mcp_droits_famille`, `mcp_autorise`, `mcp_compte`, `mcp_poser_droits`, reprises de la 101 à l'identique. Sous `postgres`. | **Après la 128.** Avec l'image `mcp` et la webapp de `CRM-118`. | Aucun verrou notable. **Vérification** : `select pg_get_constraintdef(oid) from pg_constraint where conname = 'mcp_droits_famille'` nomme `workflows` après `structure`. **Retrait** : `delete from public.mcp_droits where famille = 'workflows';` puis la fin de la 101. |
| 130 — `CRM-118` T1.b | `supabase/migrations/0130_defaut_et_archivage_workflow.sql` | **Le workflow par défaut en une transaction, et la garde d'archivage** (`docs/SPEC-workflow-engine.md` §7 quinquies.1 ; décisions 758 et 760) : `public.set_default_workflow`, `app.workflows_garder_archivage` et son déclencheur. Sous `postgres`. | **Après la 129.** Avec la webapp de `CRM-118` T1.b. | Aucun verrou notable. **Vérification** : `select count(*) from pg_trigger where tgname = 'workflows_garder_archivage'` rend `1` ; archiver le workflow par défaut rend `workflow_is_default`. **Retrait** : `drop trigger workflows_garder_archivage on public.workflows; drop function app.workflows_garder_archivage(); drop function public.set_default_workflow(uuid);`. |
| 131 — `CRM-068` T4a | `supabase/migrations/0131_modeles_affaires.sql` | **Les modèles d'affaires** (`docs/SPEC-checklists.md` §3.5, §3.6 ; `docs/SCHEMA.md` « Migration `0131` »). Nouvelle table `card_templates`, `creer_affaire` gagne `p_template` (la version à deux arguments est retirée, ses appels gardent leur forme), `save_card_as_template`, et la validation d'une valeur de champ extraite en `app.valider_valeur_champ` (règles et messages inchangés). **Aucune donnée existante ne change.** | **Après la 130.** Livrée avec la **webapp de `main`**, dont les écrans des modèles (T4b1, T4b2) l'exigent. | Aucun verrou notable. **Vérification après application** : `select to_regclass('public.card_templates') is not null and to_regprocedure('public.creer_affaire(uuid,text,uuid)') is not null and to_regprocedure('public.save_card_as_template(uuid,text)') is not null` rend `true`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0131` ». |
| 132 — `CRM-069` T1 | `supabase/migrations/0132_etiquettes.sql` | **Les étiquettes** (`docs/SPEC-etiquettes-digest.md` §2 ; `docs/SCHEMA.md` « Migration `0132` »). Deux tables, `labels` et `card_labels`, trois fonctions `app.`, et deux types de plus dans `card_events_type_check`. **Aucune donnée existante ne change.** | **Après la 131.** Elle n'exige aucune webapp ; les écrans suivent avec `CRM-069` T2, et le connecteur avec T3. | Aucun verrou notable (la contrainte du fil est reposée ; `card_events` est relue entière une fois). **Vérification après application** : `select to_regclass('public.labels') is not null and to_regclass('public.card_labels') is not null` rend `true`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0132` ». |
| 133 — `CRM-069` T4 | `supabase/migrations/0133_digest_quotidien.sql` | **Le récapitulatif quotidien** (`docs/SPEC-etiquettes-digest.md` §5 ; `docs/SCHEMA.md` « Migration `0133` »). `profiles.email` (posée à chaque connexion, décision 773), le consentement, le journal des digests, la branche `digest` de `mail_outbox`, `reserver_envois` et `marquer_envoi_reussi` redéfinies (comportement inchangé pour un envoi d'affaire), les deux fonctions de session redéfinies, le job horaire `p2enjoy-digest-quotidien`. **Aucune donnée existante ne change** ; les adresses se remplissent aux connexions suivantes. | **Après la 132.** Avec l'**image `mail-sync`** de `main` (un digest sans `Reply-To`, le jeton `{site}`) et sa variable **`SITE_URL`** (Compose la lui passe désormais) ; avec la webapp de `main` pour la case du consentement (`CRM-069` T5). | Verrou bref sur `mail_outbox` (colonne avec défaut, contrainte). **Vérification après application** : `select count(*) from cron.job where jobname = 'p2enjoy-digest-quotidien'` rend `1` ; après une connexion, `profiles.email` de la personne est renseignée. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0133` ». |
| 134 — `CRM-111` T2.4.5 | `supabase/migrations/0134_retrait_colonnes_rattachement_cards.sql` | **Le retrait : les colonnes de rattachement quittent `cards`** (`docs/SPEC-rattachements.md` §3.2, §10 ; `docs/SCHEMA.md` « Migration `0134` » ; décisions 768 et 770). Miroirs retirés, création par `app.poser_premier_rattachement` sous un invariant différé, scores de santé sur le rattachement, purge et dépense bloquante par un prédicat partagé, politiques de `cards` sous la forme optimisée. | **Après la 108 à la 124, et avec la webapp, l'image `mcp` et l'image `mail-sync` de `main`** (toutes lisent les rattachements depuis T2.4.1 et T2.4.2) ; **sauvegarde préalable exigée** : les treize colonnes sont supprimées. | Verrou d'écriture bref sur `cards` (suppression de colonnes). **Vérification** : `select count(*) from information_schema.columns where table_name = 'cards' and column_name in ('channel_id','current_step_id','amount')` rend `0` ; `select count(*) from public.cards c where not exists (select 1 from public.card_placements p where p.card_id = c.id)` rend `0`. **Retour arrière** : possible tant que chaque affaire n'a qu'un rattachement (rajouter les colonnes, les recopier depuis `card_placements`, rejouer les définitions de la 0122 et d'avant). |
| 135 — `CRM-071` T1 | `supabase/migrations/0135_vues_sauvegardees.sql` | **Les vues sauvegardées** (`docs/SPEC-vues-import-export.md` §2 ; `docs/SCHEMA.md` « Migration `0135` »). Table `saved_views`, sa RLS, ses privilèges de colonne, la fonction de validation des filtres. **Aucune donnée existante ne change.** | **Après la 134.** Sans effet visible avant la webapp de `CRM-071` T2. | Aucun verrou notable (table neuve). **Vérification après application** : `select count(*) from pg_policies where tablename = 'saved_views'` rend `4`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0135` ». |
| 136 — `CRM-071` T4 | `supabase/migrations/0136_export_csv.sql` | **L'export CSV** (`docs/SPEC-vues-import-export.md` §5 ; `docs/SCHEMA.md` « Migration `0136` »). Deux fonctions d'export sous la RLS de la personne, le journal de chaque export, deux types d'objet de plus au journal d'audit. **Aucune donnée existante ne change.** | **Après la 135.** Avec la webapp de `main` pour les deux commandes « Exporter en CSV ». | Aucun verrou notable (une contrainte du journal réécrite). **Vérification après application** : `select count(*) from pg_proc where proname in ('export_cards', 'export_contacts')` rend `2`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0136` ». |
| 137 — `CRM-071` T5 | `supabase/migrations/0137_import_contacts.sql` | **L'import du carnet** (`docs/SPEC-vues-import-export.md` §6 ; `docs/SCHEMA.md` « Migration `0137` »). La fonction d'import sous la RLS de la personne, avec sa simulation ; la famille `import` et l'action `imported` au journal d'audit. **Aucune donnée existante ne change.** | **Après la 136.** Avec la webapp de `main` pour « Importer un fichier ». | Aucun verrou notable (deux contraintes du journal réécrites). **Vérification après application** : `select count(*) from pg_proc where proname = 'import_contacts'` rend `1`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0137` ». |
| 138 — `CRM-071` T6 | `supabase/migrations/0138_import_affaires.sql` | **L'import des affaires** (`docs/SPEC-vues-import-export.md` §6.3 ; `docs/SCHEMA.md` « Migration `0138` »). La fonction d'import sous la RLS de la personne, avec sa simulation ; quatre fonctions internes (le rattachement posé à l'étape nommée, le membre retrouvé par email ou par nom, deux lectures de valeurs) ; le déclencheur de création redéfini pour marquer l'origine « import ». **Aucune donnée existante ne change.** | **Après la 137.** Avec la webapp de `main` pour « Importer un fichier » dans la vue liste. | Aucun verrou notable (fonctions seulement). **Vérification après application** : `select count(*) from pg_proc where proname in ('import_cards', 'place_imported_card', 'workspace_member_by_contact')` rend `3`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0138` ». |
| 139 — `CRM-073` T1 | `supabase/migrations/0139_webhooks.sql` | **Les webhooks sortants en base** (`docs/SPEC-webhooks.md` §4 ; `docs/SCHEMA.md` « Migration `0139` »). Deux tables vides (webhooks d'un espace, remises), leurs politiques, les fonctions de l'administrateur et de la fonction edge, deux déclencheurs qui n'écrivent rien tant qu'aucun webhook n'existe, une tâche `pg_cron` de purge quotidienne, le type d'entité `webhook` du journal. **Aucune donnée existante ne change.** | **Après la 138.** Sans effet visible avant l'écran (`CRM-073` T3) ; la remise attend la fonction edge `webhooks` (T2). | Aucun verrou notable : `card_events` et `contacts` reçoivent chacun un déclencheur. **Vérification après application** : `select count(*) from pg_proc where proname in ('create_webhook_endpoint', 'claim_webhook_deliveries', 'record_webhook_attempt')` rend `3`, et `select count(*) from cron.job where jobname = 'p2enjoy-webhooks-purge'` rend `1`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0139` ». |
| 140 — `CRM-073` T2 | `supabase/migrations/0140_webhooks_remise.sql` | **La cadence de la remise des webhooks** (`docs/SPEC-webhooks.md` §2, §13 ; `docs/SCHEMA.md` « Migration `0140` »). Un secret d'appel tiré au hasard dans Vault, sa vérification réservée à la clé de service, la tâche `pg_cron` de la minute qui réveille la fonction edge `webhooks` par `pg_net` quand une remise est due. **Aucune donnée existante ne change ; aucune variable d'environnement nouvelle.** | **Après la 139.** Avec le code de `main` pour la fonction `webhooks` (`supabase/functions/webhooks/`, servie par le service `functions`, qui la charge sans redémarrage) et sa borne de 30 s (`main/environnement.ts`, prise au prochain démarrage du service : **redémarrer `functions`**). Le récepteur `webhook-sink` n'existe qu'en développement. | Aucun verrou notable. **Vérification après application** : `select count(*) from cron.job where jobname = 'p2enjoy-webhooks-remise'` rend `1`, et un `POST /functions/v1/webhooks/remettre` sans secret rend `401`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0140` ». |
| 141 — `CRM-074` T1 | `supabase/migrations/0141_texte_pieces_jointes.sql` | **Le texte extrait des pièces jointes** (`docs/SPEC-pieces-jointes.md` §3 ; `docs/SCHEMA.md` « Migration `0141` »). Cinq colonnes sur `mail_attachments`, l'éligibilité, le déclencheur qui passe à extraire une pièce saine d'un type retenu, deux fonctions réservées à la clé de service ; **les pièces déjà saines et éligibles passent à extraire** (aucune autre donnée ne change). | **Après la 140.** Sans la boucle d'extraction de `mail-sync` (`CRM-074` T2, image à reconstruire), les pièces restent à extraire, sans autre effet ; la webapp de `main` les lit quand T3 sera livrée. **`CRM-074` T2** : l'**image `mail-sync`** est à reconstruire explicitement (§4 — `pypdf` 6.21.4 et la boucle d'extraction) ; aucune variable nouvelle ; après la reconstruction, le journal du service porte `extraction_demarree`, puis un `attachment_text_recorded` par pièce reprise. **`CRM-074` T4** : l'**image `mcp`** est à reconstruire explicitement (§4) — l'outil `crm_mail_attachment_get` et les pièces listées par les deux lectures de la famille `messagerie` ; aucune case de matrice nouvelle ; vérifier ensuite que l'outil paraît pour un compte qui a « Messagerie ▸ Consulter ». **`CRM-074` T3** : la webapp de `main` porte l'aperçu ; aucune migration ni variable de plus ; après la livraison, constater « Aperçu » sur une pièce saine d'un PDF dans l'inbox. | `ALTER TABLE` bref sur `mail_attachments` (colonnes à valeur par défaut constante, sans réécriture). **Vérification après application** : `select count(*) from information_schema.columns where table_name = 'mail_attachments' and column_name like 'text%'` rend `4`, et `select has_function_privilege('authenticated', 'public.claim_attachment_texts(integer)', 'execute')` rend `false`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0141` ». |
| 142 — `CRM-055` INC-326 | `supabase/migrations/0142_heritage_affaire_pieces.sql` | **Une pièce jointe hérite de l'affaire de son message** (`docs/SCHEMA.md` « Migration `0142` » ; décision 795). Le déclencheur `mail_attachments_card_from_message` (avant insertion) pose sur une pièce sans affaire celle de son message ; **les pièces sans affaire d'un message classé la reçoivent** (aucune autre donnée ne change). | **Après la 141.** Aucune image ni webapp : `mail-sync` inscrit ses pièces comme avant, et la base complète la colonne. | `UPDATE` des seules pièces sans affaire d'un message classé (aucune en production le 2026-11-01 : la table est vide). **Vérification après application** : la requête de l'invariant (§3) rend `0`, et `select count(*) from pg_trigger where tgname = 'mail_attachments_card_from_message'` rend `1`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0142` ». |
| 143 — `CRM-120` T2 | `supabase/migrations/0143_refus_404.sql` | **Les refus « introuvable » rendent HTTP 404** (`docs/SPEC-refus-404.md` ; `docs/SCHEMA.md` « Migration `0143` » ; décisions 762 et 797). `app.raise_http_error` et vingt-huit fonctions redéfinies à l'identique hormis leur levée ; **aucune donnée ne change**. | **Après la 142.** Aucune image ni webapp : le corps rendu est le même, seul le statut change ; le connecteur traduit déjà un refus sous 500. | Aucun verrou notable (redéfinitions de fonctions). **Vérification après application** : la requête du §3 rend `404` ; `select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname in ('public','app') and p.prosrc ~* 'raise[^;]*errcode\s*=\s*''P0002'''` rend `0`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0143` ». |
| 144 — `CRM-123` T2 | `supabase/migrations/0144_prefixe_adresses_affaires.sql` | **Le préfixe des adresses d'affaire se règle par espace, et une régénération l'applique** (`docs/SPEC-cards.md` §3.6 ; `docs/SCHEMA.md` « Migration `0144` » ; décision 804). Colonne `workspaces.card_address_prefix` (`'c-'` par défaut), trigger et contrainte de la card élargis, `plateforme_modifier_espace` à quatre arguments, `plateforme_espaces` recréée, `platform_regenerate_card_addresses`. **Aucune adresse ne change à la migration.** | **Après la 143.** La webapp de `main` porte le réglage et la régénération ; la webapp précédente appelle `plateforme_modifier_espace` à trois arguments, qui résout toujours. | Verrou bref de `workspaces` et de `cards` (contrainte revalidée). **Vérification après application** : celles du §2.29. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0144` ». |
| 145 — `CRM-125` T2 | `supabase/migrations/0145_apercu_modele_jeu_exemple.sql` | **L'aperçu d'un modèle sur un jeu d'exemple** (`docs/SPEC-modeles-emails.md` §14 ; `docs/SCHEMA.md` « Migration `0145` » ; décision 809). Une fonction, `public.render_mail_template_sample` ; **aucune table, aucune donnée.** | **Après la 144.** La webapp de `main` l'appelle depuis l'« Aperçu » des paliers d'une séquence ; sans elle, l'aperçu rend son état d'erreur. | Aucun verrou notable (création de fonction). **Vérification après application** : `select count(*) from pg_proc where proname = 'render_mail_template_sample'` rend `1`, et `has_function_privilege('anon', 'public.render_mail_template_sample(uuid)', 'execute')` rend `false`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0145` ». |
| 148 — `CRM-111` T3 | `supabase/migrations/0148_rattacher_retirer.sql` | **Rattacher et retirer** (`docs/SPEC-rattachements.md` §4, §5 ; `docs/SCHEMA.md` « Migration `0148` »). `attach_card`, `detach_card`, `attached` et `detached` au fil, l'index d'un rattachement par affaire retiré. **Aucune donnée existante ne change.** | **Après la 134.** Aucune webapp ni image n'en dépend encore (T7, T9). | Verrou bref sur `card_events` (contrainte du fil reposée, table relue entière une fois). **Vérification** : `select to_regprocedure('public.attach_card(uuid,uuid)') is not null and to_regclass('public.card_placements_one_per_card_idx') is null` rend `true`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0148` ». |
| 149 — INC-335 T1 | `supabase/migrations/0149_identite_service_reservee.sql` | **L'identité de service ne s'emprunte plus** (`docs/SCHEMA.md` « Migration `0149` » ; décision 805). `queue_outbound_email` et `armer_sequence_relance` redéfinies à l'identique hormis leur règle d'emprunt (la sienne, et elle seule) ; la contrainte des motifs admet `identity_withdrawn` ; **les cadences actives armées avec l'identité de service sont fermées sous ce motif.** | **Après la 148.** La webapp de `main` ne propose plus l'identité de service ; la précédente la proposerait encore, et la base refuserait en `identity_not_available`, que l'écran traduit. Geste préalable des administrateurs (§2.26). | Verrou bref de `card_sequence_enrollments` (contrainte revalidée). **Vérification après application** : celles du §2.26. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0149` ». |
| 150 — `CRM-111` T4.1 | `supabase/migrations/0150_lectures_plusieurs_rattachements.sql` | **Les lectures à plusieurs rattachements** (`docs/SPEC-rattachements.md` §5, §6, §9 ; `docs/SCHEMA.md` « Migration `0150` » ; décision 814). `recherche_globale` nomme les channels lisibles d'une affaire, `temps_valorise` recréée avec `shared`, `rentabilite_affaires` compte une saisie partagée une fois, `app.relancer_cards_figees` relance le rattachement figé. **Aucune table, aucune donnée.** | **Après la 149.** **Avec la webapp et l'image `mcp` de `main`, dans la même fenêtre** : elles lisent `shared` et comptent une saisie partagée une fois ; tant qu'aucune affaire n'a plus d'un rattachement, rien ne change à l'écran. | Aucun verrou notable (fonctions seulement ; `temps_valorise` absente le temps de la transaction). **Vérification** : `select pg_get_function_result('public.temps_valorise(date,date,uuid,uuid,uuid)'::regprocedure) like '%shared boolean)'` rend `true`, et `has_function_privilege('anon', 'public.temps_valorise(date,date,uuid,uuid,uuid)', 'execute')` rend `false`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0150` ». |
| 153 — `CRM-111` T5.1 | `supabase/migrations/0153_rentabilite_par_rattachement.sql` | **La rentabilité par rattachement** (`docs/SPEC-rattachements.md` §6 ; `docs/SCHEMA.md` « Migration `0153` » ; décision 643). `rentabilite_affaires` recréée : une ligne par rattachement × devise, `shared`. **Aucune table, aucune donnée.** | **Après la 150 et la 152.** **Avec la webapp et l'image `mcp` de `main`, dans la même fenêtre** : elles comptent une affaire partagée une fois ; la webapp précédente additionnerait ses lignes. Tant qu'aucune affaire n'a plus d'un rattachement, rien ne change. | Aucun verrou notable (fonction seulement). **Vérification** : `select pg_get_function_result('public.rentabilite_affaires(date,date,uuid)'::regprocedure) like '%shared boolean)'` rend `true`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0153` ». |
| 154 — `CRM-111` T6.1 | `supabase/migrations/0154_dossier_affaire_hors_arborescence.sql` | **Le dossier d'une affaire hors de l'arborescence** (`docs/SPEC-rattachements.md` §7 ; `docs/SCHEMA.md` « Migration `0154` » ; décisions 657, 818 et 820). `chemin_dossier_card` rend `CRM/Affaires/<titre> (<8 derniers caractères de l'identifiant>)` ; `inbox_arborescence` rend les affaires sans track ni channel. **Aucune table, aucune donnée.** | **Après la 153.** **Avec l'image `mail-sync` et la webapp de `main`, dans la même fenêtre** : `mail-sync` n'inscrit plus de parents et renomme, à sa relève suivante, chaque dossier d'affaire existant vers `CRM/Affaires/…` (les dossiers `CRM/<track>/<channel>` restent, vides) ; la webapp lit l'arbre sans track ni channel. | Aucun verrou (fonctions). **Vérification** : `select public.chemin_dossier_card(id) from public.cards limit 1` commence par `CRM/Affaires/` ; après une relève, le client mail de la boîte système montre `CRM` › `Affaires` › les affaires, et `select count(*) from public.dossiers_a_renommer(<compte>)` rend `0`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0154` ». |
| 155 — `CRM-112` T2.a | `supabase/migrations/0155_exigence_champ_commun.sql` | **Une transition exige un champ commun** (`docs/SPEC-champs-communs.md` §5 et §6, décision 819 ; `docs/SCHEMA.md` « Migration `0155` »). Une table neuve, une unicité ajoutée à `workflow_transitions` (déjà vraie, `id` étant la clé primaire), deux déclencheurs. **Aucune donnée existante ne change**, et rien ne dépend encore de la table (`move_card` la lira en T2.b). Dépend de la 152. | Après la 154 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0155` ». |
| 156 — `CRM-112` T2.b | `supabase/migrations/0156_move_card_champs_communs.sql` | **`move_card` lit les champs communs exigés** (`docs/SPEC-champs-communs.md` §5 ; `docs/SCHEMA.md` « Migration `0156` »). Une fonction reprise de la `0128` avec un ajout à la vérification 6 ; aucune table, aucune donnée. Sans exigence posée, rien ne change. Dépend de la 155. | Après la 155 | Retrait : reposer `move_card` de la `0128`. |
| 157 — `CRM-112` T2.c.1 | `supabase/migrations/0157_versions_champs_communs.sql` | **Les champs communs exigés dans les versions et les copies** (`docs/SPEC-champs-communs.md` §5 ; `docs/SCHEMA.md` « Migration `0157` »). Trois fonctions reprises avec un ajout chacune, un déclencheur d'audit ; aucune table, aucune donnée. L'empreinte des compositions sans exigence est inchangée. Dépend de la 155. | Après la 156 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0157` ». |
| 158 — `CRM-111` T6.2 | `supabase/migrations/0158_rendu_modele_par_rattachement.sql` | **Le rendu d'un modèle par rattachement** (`docs/SPEC-modeles-emails.md` §15 ; `docs/SCHEMA.md` « Migration `0158` » ; décisions 657 et 821). `rendre_modele_email` reçoit `p_placement_id` (forme à quatre paramètres supprimée) ; l'exécuteur des relances passe le rattachement de l'inscription. **Aucune table, aucune donnée.** | **Après la 157.** **Avec la webapp de `main`, dans la même fenêtre** : la prévisualisation de la webapp de `main` n'envoie `p_placement_id` que pour une affaire à plusieurs rattachements, et l'ancienne webapp, sans ce paramètre, reste compatible. Aucune image à reconstruire : ni `mcp` ni `mail-sync` n'appellent la fonction. | Aucun verrou (fonctions). **Vérification** : `select pg_get_function_identity_arguments('public.rendre_modele_email'::regproc)` nomme `p_placement_id` ; `pg_get_functiondef('app.executer_sequences_relance()'::regprocedure)` contient `v_inscription.placement_id`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0158` ». |
| 159 — `CRM-112` T2.d.0 | `supabase/migrations/0159_suggestion_ia_garde_champs_communs.sql` | **Accepter une suggestion de l'assistant garde les champs communs exigés** (`docs/SCHEMA.md` « Migration `0159` »). Une fonction reprise avec un ajout ; corrige la `0157`, avec laquelle elle **part dans la même fenêtre**. | Après la 158 | Retrait : reposer `app.document_cible_ia` d'avant la `0159`. |
| 169 — `CRM-112` T7 | `supabase/migrations/0169_suggestion_ia_champs_communs.sql` | **Le générateur ne doublonne pas un champ de l'affaire** (`docs/SCHEMA.md` « Migration `0169` », décision 851). `app.defauts_proposition_ia` est reprise avec le défaut bloquant `common_field` ; aucune table, aucune donnée. **Avec la fonction `ia` redéployée** (la consigne au modèle) **et la webapp de `main`** (la traduction du défaut). **Vérification** : `select position('common_key' in pg_get_functiondef('app.defauts_proposition_ia'::regproc)) > 0` rend `true`. | Après la 168 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0169` ». |
| 168 — `CRM-112` T6 | `supabase/migrations/0168_recherche_champs_communs.sql` | **La recherche globale par les champs de l'affaire** (`docs/SCHEMA.md` « Migration `0168` », décisions 844 et 848). Une colonne `value_tsv` posée par la base et son index GIN, deux fonctions neuves et un déclencheur, deux fonctions reprises avec un ajout chacune ; aucune table, aucune donnée hors `value_tsv`. **Avec la webapp de `main`.** **Vérification** : `select count(*) from public.card_common_field_values v join public.card_common_fields f on f.id = v.field_id where f.type in ('text', 'textarea', 'email', 'phone', 'url', 'select', 'multiselect') and v.value is not null and v.value <> 'null'::jsonb and v.value_tsv is null` rend `0`. | Après la 167 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0168` ». |
| 167 — `CRM-112` T5 | `supabase/migrations/0167_modeles_champs_communs.sql` | **Les champs de l'affaire dans les modèles d'email** (`docs/SCHEMA.md` « Migration `0167` », décision 842). Deux contraintes remplacées par un déclencheur (même refus), quatre fonctions neuves, trois reprises ; aucune table, aucune donnée. **Avec la webapp de T5** (la palette lit le guichet neuf). **Vérification** : `select count(*) from pg_trigger where tgname = 'mail_templates_valider_variables'` rend `1`. | Après la 166 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0167` ». |
| 166 — `CRM-112` T4.c | `supabase/migrations/0166_filtres_references_fichiers.sql` | **Les filtres de champ personne, contact et fichier** (`docs/SCHEMA.md` « Migration `0166` », décision 839). Deux fonctions reprises avec un ajout chacune ; aucune table, aucune donnée. **Avec la webapp et l'image `mcp` de T4.c.** **Vérification** : `select app.common_field_filter_shape_valid('{"is": "filled"}')` rend `t`. | Après la 165 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0166` ». |
| 165 — `CRM-112` T4.d.1 | `supabase/migrations/0165_vues_filtres_communs.sql` | **Les filtres de champ d'une vue sauvegardée et de l'export** (`docs/SCHEMA.md` « Migration `0165` », décision 838). Deux fonctions neuves, la validation des vues et `export_cards` reprises avec un ajout chacune ; aucune table, aucune donnée. **Avec la webapp de T4.d.2 et l'image `mcp` de T4.d.3** (décision 838) ; seule, elle ne change rien de visible. **Vérification** : `select count(*) from pg_proc where proname in ('card_common_filters_match', 'common_field_filter_shape_valid')` rend `2`. | Après la 164 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0165` ». |
| 164 — `CRM-112` T4.b | `supabase/migrations/0164_filtres_champs_communs.sql` | **Les colonnes de recherche des valeurs communes, et leur lecture en semi-jointure** (`docs/SCHEMA.md` « Migration `0164` », décision 831). Trois colonnes posées par la base, une fonction neuve, la fonction de validation reprise, la politique de lecture réécrite (même droit) ; les valeurs existantes reprises sans toucher à `updated_at`. **Avec la webapp de `CRM-112` T4.b**, qui filtre sur ces colonnes. **Vérification** : `select count(*) from information_schema.columns where table_name = 'card_common_field_values' and column_name in ('value_search', 'value_date', 'value_timestamp')` rend `3`. | Après la 163 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0164` ». |
| 163 — `CRM-112` T3.d | `supabase/migrations/0163_fil_valeurs_communes.sql` | **Une valeur commune écrit `field_changed` au fil, sans rattachement** (`docs/SCHEMA.md` « Migration `0163` »). Une contrainte redéfinie, une fonction reprise, un déclencheur neuf ; aucune donnée. **Avec la webapp de `main`.** | Après la 162 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0163` ». |
| 161 — `CRM-112` T2.c.2 et T3.b | `supabase/migrations/0161_champs_communs_comparaisons_apercu.sql` | **Les champs communs exigés dans les comparaisons, et l'aperçu de leurs effets** (INC-344 ; `docs/SCHEMA.md` « Migration `0161` »). Trois fonctions reprises avec un ajout chacune, une fonction neuve ; aucune table, aucune donnée. **Avec la webapp de `main`.** | Après la 160 | Retrait : reposer les trois fonctions d'avant la `0161` et supprimer `preview_common_field_requirement`. |
| 162 — `CRM-128` T2 | `supabase/migrations/0162_mails_prepares.sql` | **Les mails préparés, et aucun envoi direct sous le jeton du connecteur** (décision 829, INC-341 ; `docs/SCHEMA.md` « Migration `0162` »). Une table neuve, `mail_drafts`, trois fonctions, et deux déclencheurs qui refusent toute insertion dans `mail_outbox` et `card_sequence_enrollments` sous le jeton du connecteur. Aucune donnée existante. **Dans la même fenêtre que l'image `mcp` et la webapp de `CRM-128`** : avant l'image, `crm_mail_send` est refusé (`review_required`) — sûr, mais l'outil ne marche plus. Verrou bref de `mail_outbox` et de `card_sequence_enrollments` (pose des déclencheurs). **Vérification** : `select count(*) from pg_trigger where tgname like '%refuser_connecteur'` rend `2`. | Après la 161 | Retrait : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0162` », avec l'image `mcp` d'avant. |
| 160 — `CRM-112` T2.d.2 | `supabase/migrations/0160_suggestion_ia_exigences_communes.sql` | **L'assistant exige des champs communs** (`docs/SPEC-ia.md` §6.1, décision 825 ; `docs/SCHEMA.md` « Migration `0160` »). Cinq fonctions reprises avec un ajout chacune ; aucune table, aucune donnée. **Avec la fonction edge `ia` de `main`** (T2.d.1), qui envoie les champs communs au modèle : le service `functions` est recréé dans la même fenêtre. | Après la 159 | Retrait : reposer les cinq fonctions d'avant la `0160`. |
| 151 — `CRM-127` T2 | `supabase/migrations/0151_tester_connexion_et_releve.sql` | **La relève date `last_sync_at`, et le droit de tester une connexion** (`docs/SPEC-mail-subsystem.md` §23.2, §23.3 ; `docs/SCHEMA.md` « Migration `0151` » ; décision 816, INC-340). `mail_inbound_account_record_sync` (réservée à `service_role`) et `authorize_mail_connection_test` (`authenticated`). **Aucune table, aucune donnée.** | **Après la 150.** **Avec l'image `mail-sync` de `main` et le redémarrage de `functions`, dans la même fenêtre** : l'image appelle la nouvelle fonction à chaque relève. | Aucun verrou notable (fonctions seulement). **Vérification** : quelques minutes après la fenêtre, `select count(*) from public.mail_inbound_accounts where last_sync_at is null` rend `0` pour les boîtes munies d'un secret ; `docker logs` de `mail-sync` ne porte aucun `veille_compte_echoue` nouveau ; `has_function_privilege('anon', 'public.authorize_mail_connection_test(text,uuid)', 'execute')` rend `false`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0151` ». |
| 152 — `CRM-112` T1 | `supabase/migrations/0152_champs_communs.sql` | **Les champs communs de portée espace, en base** (`docs/SPEC-champs-communs.md` §3, §4 ; `docs/SCHEMA.md` « Migration `0152` »). Deux tables neuves, leurs politiques, la validation par type factorisée ; **aucune donnée existante ne change**. | **Après la 144.** Avec la webapp de `main`, Réglages ▸ « Champs de l'affaire » paraît (`CRM-112` T3.a) : l'écran se sert de ces deux tables, sans autre migration. | Aucun verrou notable (tables neuves ; redéfinition d'une fonction). **Vérification après application** : `select count(*) from pg_class where relname in ('card_common_fields', 'card_common_field_values') and relrowsecurity` rend `2`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0152` ». |
| 121 — `CRM-111` T2.3.6 | `supabase/migrations/0121_valeurs_par_rattachement.sql` | **Les valeurs de bloc appartiennent au rattachement** (`docs/SPEC-rattachements.md` §3.3, §4 ; `docs/SCHEMA.md` « Migration `0121` »). Clé `(placement_id, field_id)`, charnière du workflow par le rattachement, politiques par le rattachement. **Avec la webapp et l'image `mcp` de `main`, dans la même fenêtre.** **Vérification** : `select pg_get_constraintdef(oid) from pg_constraint where conname = 'card_field_values_pkey'` rend `PRIMARY KEY (placement_id, field_id)`. **Retour arrière** : la clé, la charnière et les politiques par affaire, avec la webapp et l'image d'avant. |
| 122 — `CRM-111` T2.3.7 | `supabase/migrations/0122_remappages_par_rattachement.sql` | **Les remappages portent sur les rattachements** (`docs/SPEC-rattachements.md` §5 ; `docs/SCHEMA.md` « Migration `0122` » ; décision 738). `change_channel_workflow` rend `SETOF card_placements` ; `app.appliquer_composition` remappe les rattachements ; la clé channel/workflow des rattachements redevient immédiate. **Vérification** : `select pg_get_function_result('public.change_channel_workflow(uuid,uuid,jsonb,boolean)'::regprocedure)` rend `SETOF card_placements`. **Retour arrière** : les fonctions de la `0020` et de la `0086`, la clé `INITIALLY DEFERRED`. |
| 124 — `CRM-111` T2.4.3 | `supabase/migrations/0124_seed_ecrit_les_rattachements.sql` | **Le seed écrit les rattachements par la clé de service** (`docs/SPEC-rattachements.md` §12 ; `docs/SCHEMA.md` « Migration `0124` » ; décision 746). `service_role` insère dans `card_placements` et met à jour les colonnes que le seed pose ; `anon` et `authenticated` inchangés. Privilèges seulement : aucune table, aucune donnée. | **Après la 122** (et la 123 si elle est livrée). Aucune webapp ni image à reconstruire : seul le seed de développement s'en sert. | Aucun verrou notable. **Vérification** : `select has_table_privilege('service_role', 'public.card_placements', 'INSERT')` rend `true`, `has_table_privilege('authenticated', 'public.card_placements', 'INSERT')` rend `false`. **Retour arrière** : `revoke insert, update on public.card_placements from service_role`. |
| 113 — `CRM-066` tranche 4 | `supabase/migrations/0113_scores_sante.sql` | **Les deux scores de santé d'une affaire** (`docs/SPEC-analytique.md` §13 ; `docs/SCHEMA.md` « Migration `0113` » ; décisions 723 et 724). Deux colonnes calculées de `cards`, `health_momentum` et `health_commercial`, et trois fonctions d'appui dans `app`. **Aucune table, aucune donnée ne change** : calcul à la lecture. | **Après la 112** (colonnes de rattachement encore lues sur `cards`). Livrée avec la webapp de `main` (une webapp postérieure sans la migration verrait sa lecture du board refusée, `42703`) et l'**image `mcp` reconstruite**. | Aucun verrou notable. **Vérification après application** : `select public.health_momentum(c) from public.cards c where archived_at is null limit 1` rend un objet ou `null`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0113` ». |
| 115 — `CRM-072` T1 | `supabase/migrations/0115_journal_audit.sql` | **Le journal d'audit en base** (`docs/SPEC-audit.md` §3 à §6 ; `docs/SCHEMA.md` « Migration `0115` » ; décisions 725 à 727). Table `audit_log` lue par les administrateurs de l'espace, écrite par la base seule (déclencheurs sur les tables de droits, de configuration, de corbeille et sur `sessions_sso`) ; ajout seul tenu par déclencheur sur `audit_log`, `plateforme_journal` et `mcp_journal` ; purge d'un an quotidienne, tâche pg_cron `p2enjoy-purge-journaux` (`17 3 * * *`) ; geste `logs_purged` ajouté à la liste fermée de `plateforme_journal`. **Aucune donnée existante ne change** ; le journal commence vide en production. | **Après la 114.** Aucune webapp ni image requise. | Aucun verrou notable (des déclencheurs posés sur des tables métier, sans réécriture). **Vérification après application** : `notify pgrst, 'reload schema'`, puis une **connexion réelle** à l'application (en développement, une perte de `ouvrir_session_serveur` dans le cache de PostgREST a suivi l'application, sans cause établie) ; `select count(*) from cron.job where jobname = 'p2enjoy-purge-journaux'` rend `1` ; après la connexion, `select family, action from public.audit_log order by id desc limit 1` rend `sign_in`, `signed_in`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0115` ». |
| 118 — `CRM-072` T3 | `supabase/migrations/0118_rgpd_contact.sql` | **Le volet RGPD d'un contact** (`docs/SPEC-audit.md` §7 ; `docs/SCHEMA.md` « Migration `0118` » ; décisions 725, 726 et 732). Colonne `contacts.anonymized_at`, déclencheur qui fige un contact anonymisé, fonctions `export_contact` et `anonymize_contact` réservées aux administrateurs de l'espace. **Aucune donnée existante ne change.** | **Après la 117.** Livrée avec la **webapp de `main`** : une webapp postérieure sans la migration verrait la lecture de la fiche d'un contact refusée (`42703`). | Aucun verrou notable. **Vérification après application** : `notify pgrst, 'reload schema'` ; `select public.export_contact(…)` sous un jeton d'administrateur rend un objet `format` `p2enjoy-crm/contact-export/1` ; le même appel sous la clé anonyme est refusé. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0118` ». |
| 120 — `CRM-077` dixième tranche | `supabase/migrations/0120_corbeille_retention.sql` | **La rétention de la corbeille, l'effacement définitif et la corbeille personnelle** (`docs/SPEC-corbeille.md` §8 ; `docs/SCHEMA.md` « Migration `0120` » ; décisions 707, 734 et 735). Date de corbeille posée par le serveur ; rétention de 30 jours en un seul endroit ; purge nocturne `app.purge_trash()`, tâche pg_cron `p2enjoy-purge-corbeille` (`29 3 * * *`), énumérée et journalisée, qui reporte les saisies de temps sur le parent ; une ligne en corbeille lisible par l'administrateur et l'auteur du retrait seuls. | **Après la 119, et après la 115** (le journal d'audit qu'elle écrit). Livrée avec la **webapp de `main`** : une webapp postérieure sans la migration verrait la corbeille en erreur de rétention (« Inconnue »), une webapp antérieure ignore la fonction. | **RISQUE À CONSTATER AVANT LA FENÊTRE : la première nuit qui suit, tout objet en corbeille depuis plus de 30 jours en production est EFFACÉ DÉFINITIVEMENT.** Avant d'appliquer, compter en lecture seule : `select 'track', count(*) from public.tracks where deleted_at < now() - interval '30 days' union all select 'channel', count(*) from public.channels where deleted_at < now() - interval '30 days' union all select 'card', count(*) from public.cards where deleted_at < now() - interval '30 days'`, et faire valider ce compte par le responsable ; un objet à garder se restaure avant la nuit. Aucun verrou notable. **Vérification après application** : `notify pgrst, 'reload schema'` ; `select public.trash_retention_days()` rend `30` ; `select count(*) from cron.job where jobname = 'p2enjoy-purge-corbeille'` rend `1` ; le lendemain, `select entity_type, count(*) from public.audit_log where action = 'purged' and family = 'retention' group by 1` dit ce qui a été effacé. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0120` » — **ce qui a été purgé ne se restaure pas**. |
| 123 — `CRM-077` onzième tranche | `supabase/migrations/0123_reaffecter_depenses_corbeille.sql` | **Réaffecter les dépenses qui bloquent l'effacement d'un track** (`docs/SPEC-corbeille.md` §9 ; `docs/SCHEMA.md` « Migration `0123` » ; INC-316, décisions 741 à 743). Deux fonctions réservées à l'administrateur : lire les dépenses d'autres affaires imputées aux budgets d'un track en corbeille, et les réaffecter à un budget ouvert de la même devise. **Aucune donnée existante ne change.** | **Après la 120** (la corbeille datée par le serveur) **et la 122**. Livrée avec la **webapp de `main`** : une webapp antérieure ne montre pas la mention « Bloqué ». | Aucun verrou notable. **Vérification après application** : `notify pgrst, 'reload schema'` ; `select count(*) from pg_proc where proname in ('trash_blocking_costs', 'reassign_trashed_track_cost')` rend `2` ; l'appel de `trash_blocking_costs` sous la clé anonyme est refusé. Avant la première nuit après la 120, `select t.name, count(*) from public.card_costs l join public.budgets b on b.id = l.budget_id join public.tracks t on t.id = b.track_id join public.cards k on k.id = l.card_id where t.deleted_at is not null and k.channel_id not in (select id from public.channels where track_id = t.id) group by 1` dit les tracks que la purge laissera en corbeille. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0123` ». |
| 125 — `CRM-068` T1 | `supabase/migrations/0125_checklists.sql` | **Les checklists** (`docs/SPEC-checklists.md` §3 ; `docs/SCHEMA.md` « Migration `0125` » ; décisions 747 à 749). Trois tables — points d'une étape, points d'une affaire, points exigés par une transition —, l'ajout des points à l'entrée dans l'étape, le cochage posé et tracé par la base. **Aucune donnée existante ne change** ; aucune étape n'a encore de point. | **Après la 124.** Aucune webapp requise : aucun écran ne lit encore ces tables (T3). | Aucun verrou notable ; la contrainte `card_events_type_check` est redéfinie (deux types de plus), relue sur toute la table. **Vérification après application** : `notify pgrst, 'reload schema'` ; `select count(*) from information_schema.tables where table_name in ('workflow_step_checklist_items', 'card_checklist_items', 'workflow_transition_required_checklist_items')` rend `3`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0125` ». |
| 128 — `CRM-068` T2 | `supabase/migrations/0128_transition_exige_checklist.sql` | **Une transition exige des points de checklist cochés** (`docs/SPEC-checklists.md` §3.4 ; `docs/SCHEMA.md` « Migration `0128` »). `move_card` gagne l'étape 6 bis, `checklist_incomplete`. **Aucune donnée existante ne change** ; tant qu'aucune transition n'exige de point, aucun déplacement n'est refusé de plus. | **Après la 125 et la 127.** Livrée avec la **webapp de `main`**, qui nomme les points dans le bandeau du board ; une webapp antérieure afficherait un refus inconnu. **L'image `mcp`** rend le refus brut jusqu'à `CRM-068` T5. | Aucun verrou notable. **Vérification après application** : `select pg_get_functiondef('public.move_card(uuid,uuid,text)'::regprocedure) like '%checklist_incomplete%'` rend `true`. Retour arrière : la ligne « Retrait » de `docs/SCHEMA.md` « Migration `0128` ». |

### 3.3 Voie manuelle — fichier par fichier

**Voie de repli**, désormais que `CRM-087` est livrée : la procédure nominale du §3.1 ouvre la
fenêtre par `./runProd.sh --migrate`. Cette voie manuelle sert à appliquer une migration isolée
hors fenêtre, quand le rejeu intégral n'est pas souhaitable, ou à diagnostiquer une migration
donnée en dehors du chemin outillé.

```bash
# Depuis l'hôte de production, la pile démarrée.
# Une transaction par fichier, dans l'ordre du tableau ci-dessus.
for m in supabase/migrations/0001_identite_et_cloisonnement.sql \
         supabase/migrations/0002_fonctions_autorisation.sql; do
	docker exec -i p2enjoy-db psql -U postgres -d "$POSTGRES_DB" \
		--set ON_ERROR_STOP=1 --single-transaction -f - < "$m" || break
done
```

**Recharger ensuite le cache de schéma de PostgREST — étape obligatoire de la voie manuelle.**
MESURÉ : **18 migrations sur 52** se terminent par `notify pgrst, 'reload schema'` ; les 34 autres
non. En développement, cela n'a aucun effet, `rest` ne démarrant qu'après la fin du
`migrations-runner`. En production, où l'on applique **sur une pile en marche**, une table créée par
l'une des 34 reste invisible de l'API — `404` — jusqu'au redémarrage suivant :

```bash
docker exec -i p2enjoy-db psql -U postgres -d "$POSTGRES_DB" \
    -c "notify pgrst, 'reload schema';"
```

`CRM-087` supprime cette étape sur la voie nominale : `apply-migrations.sh` émet la notification
une seule fois en fin de passage réussi, pour toutes les migrations et pour tous les chemins. La
commande ci-dessus reste utile lorsque l'exploitant applique une migration à la main hors du
runner (voie de repli).

Après application, contrôler que les cinq tables portent bien RLS :

```sql
select relname, relrowsecurity from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'public'
   and relname in ('profiles','workspaces','workspace_members',
                   'track_members','channel_members');
```

Contrôler ensuite que les quatre fonctions d'autorisation sont présentes, `SECURITY DEFINER` là où
il le faut, et que **toutes** fixent `search_path` :

```sql
select proname, prosecdef, provolatile, proconfig
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname = 'app'
 order by proname;
```

Attendu : `resolve_access` en `SECURITY INVOKER` et `IMMUTABLE` (`prosecdef` faux, `provolatile`
`i`) ; `workspace_role`, `is_workspace_member` et `is_workspace_admin` en `SECURITY DEFINER` et
`STABLE` ; `proconfig` valant `{"search_path=\"\""}` sur chacune. Aucune politique RLS n'est
attendue à ce stade : `select count(*) from pg_policies where schemaname = 'public'` doit rendre
`0`.

## 4. Services à redéployer

| Service | Condition de redéploiement |
|---|---|
| `webapp` | À chaque changement d'interface — **et à chaque changement de `VITE_SUPABASE_URL` ou `VITE_SUPABASE_ANON_KEY`**, voir ci-dessous. **`CRM-092` T5** : la connexion passe par le seul SSO et l'échangeur de session, appelé par un chemin relatif que Caddy relaie déjà (`/functions/v1/*`) ; reconstruire avec `VITE_SSO_CLIENT_ID` au nouvel identifiant, et **seulement** avec les opérations de la reprise (§3) — une webapp neuve face à une base sans les migrations 74 à 76 ne connecterait personne |
| `mail-sync` | **`INC-393` (§2.98) : le plafond de mémoire passe à 512 Mio et ne s'applique qu'à la création du conteneur — la reconstruction de l'image ne suffit pas, le service est recréé.** À chaque changement du service de messagerie ou de ses dépendances. **`CRM-127` T2** : l'image de `main` date chaque relève par `mail_inbound_account_record_sync` — **reconstruire l'image dans la fenêtre de la migration 151, jamais avant elle** (§3). **`CRM-135`** : l'image écrit l'échec d'une relève par `mail_inbound_account_record_poll_failure` — **reconstruire dans la fenêtre de la migration 170, après elle** (§2.33) ; **`CRM-143`** : l'image écrit `av_skip_reason` et reprend les pièces non analysées par `mail_attachments_to_rescan` et `mail_attachment_record_scan` — **reconstruire dans la fenêtre de la migration 173, après elle et après le démarrage de `clamav`** (§2.35) **`CRM-158`** (§2.63) : la boucle d'envoi — reconstruire l'image avec le prochain lot, après avoir relu la file : tout envoi déjà dû part dans la minute. |
| Pile Supabase | À chaque changement de version épinglée d'un composant (tableau dans `docs/DAT.md` §3.7) |
| `functions` | À chaque changement sous `supabase/functions/` ou de l'image Edge Runtime ; `CRM-016` impose un premier déploiement conjoint avec Kong. **`CRM-092` T3 et T3 bis (en attente de la reprise complète, §3)** : nouvelle fonction `session`, et le conteneur reçoit `JWT_SECRET`, `SSO_OIDC_ISSUER`, `SSO_OIDC_CLIENT_ID` et **`OIDC_CLIENT_SECRET`**, que le service principal ne remet qu'au worker `session` — la phrase « ne reçoit pas `JWT_SECRET` » plus bas est révisée par la décision 584. Recréer `functions` **après** la pose du secret par l'administrateur du realm et la correction de `SSO_OIDC_CLIENT_ID` (§2.3). **`CRM-127` T3** : nouvelle fonction `mail-connection-test` ; le conteneur reçoit `MAIL_SYNC_URL` (posée par `docker-compose.yml`) et `MAIL_SYNC_INTERNAL_TOKEN` (déjà au `.env` pour `mail-sync`), que le service principal ne remet qu'à ce worker — **recréer `functions` dans la fenêtre de la migration 151** |
| `kong` | À chaque changement de `supabase/docker/volumes/api/kong.yml`, qui incrémente le label `com.p2enjoy.kong-config-revision` — **`crm-115`** depuis `CRM-115` T2 (Realtime joint par son alias réseau, §2.22) ; `crm-092` depuis `CRM-092` T6 : routes `/auth/v1/*` et `/.well-known/oauth-authorization-server` retirées, Kong répond 404 ; **INC-299** (décision 696, §2.21) : `KONG_UPSTREAM_KEEPALIVE_IDLE_TIMEOUT: 3` dans `docker-compose.yml` — la définition change, le `up` ordinaire recrée Kong |
| `caddy` | À chaque changement de `caddy/Caddyfile`, de `caddy/Caddyfile.spark` ou de `caddy/routes.caddy` — **`CRM-090` les modifie : routes extraites et `/functions/v1/*` relayé** ; **`CRM-092` T6** : `/auth/v1/*` répond 404, et le label `com.p2enjoy.caddy-routes-revision` (`crm-092`) fait recréer Caddy au `up` ordinaire ; **`CRM-102` T3** : l'hôte du connecteur MCP aiguillé vers `mcp` (`MCP_HOTE`, `mcp.invalid` tant qu'il est éteint), label `crm-102` ; **INC-299** (décision 696, §2.21) : `keepalive 3s` sur les deux `reverse_proxy`, label `crm-001` ; **`CRM-145`** (décision 899, §2.37) : `Cache-Control` sur la webapp, label `crm-145` |
| `mcp` | Sous le profil `mcp`, présent seulement si `CRM_MCP_HOTE` est posée (`CRM-102`, `docs/SPEC-mcp.md` §2.1). **Image construite dans la cellule** à sa première livraison (2026-10-21) ; comme pour `mail-sync`, `up -d` ne reconstruit jamais une image présente : **toute modification sous `mcp/` se livre par une reconstruction explicite** (`up -d --build --no-deps --wait mcp`, par `compose_prod`). Le volume `mcp-etat` (clients enregistrés, transactions, codes, chiffrés) survit aux recréations |
| `minio`, `minio-createbucket` | Cellule Spark seulement (`CRM-090`) : stockage objet interne, sans port publié. **En attente (décision 681)** : nouvelle image Chainguard épinglée par empreinte, procédure au §2.18 |
| `realtime` dans la cellule | À chaque montée de version de Realtime : reconstruire l'image dérivée, que `scripts/spark/livrer.sh` recharge (décision 571) |
| ~~`auth`~~, ~~`auth-templates`~~ | **Retirés de la pile par `CRM-092` T6** (décision 589). À la reprise : les arrêter et les supprimer explicitement (`docker rm -f p2enjoy-auth p2enjoy-auth-templates`) — `./runProd.sh` ne retire aucun orphelin —, après l'application de la migration 77 ; `scripts/spark/verifier.sh` contrôle qu'aucun ne subsiste. Caddy répond lui-même 404 sur `/auth/v1/*` |

**Fait le 2026-10-03 — `mail-sync` reconstruit dans la cellule** (§2.9, geste 3) : son image datait du premier
déploiement (2026-09-23), `up -d` ne reconstruisant jamais une image présente. Elle porte le verrou par compte d'INC-266
(constaté dans le conteneur) et l'écriture de `references_ids` de `CRM-081` tranche 2 f, que l'image du 2026-09-23
portait déjà. **Toute modification de `mail-sync` se livre donc par une reconstruction explicite**, la commande du geste 3.

**Opération en attente du prochain déploiement de production — activer les fonctions edge.** Tirer
`public.ecr.aws/supabase/edge-runtime:v1.74.2`, déployer le répertoire
`supabase/functions/` en lecture seule au chemin attendu par Compose, puis recréer `functions` et
`kong`. Aucune variable ni migration SQL n'est ajoutée : le service réemploie les clés Supabase
existantes et ne reçoit pas `JWT_SECRET`. Avant d'ouvrir le trafic, vérifier que le conteneur est
sain, ne publie aucun port et que ses journaux ne portent ni avertissement ni erreur.
Le label `com.p2enjoy.kong-config-revision=crm-016` doit être présent sur le conteneur Kong ; toute
future modification de `kong.yml` incrémente cette révision dans le même déploiement pour forcer
la prise en compte du bind mount.

**Opération en attente du prochain déploiement de production — activer `mail-sync` (`CRM-051`).**
Le service est désormais **déclaré dans l'assemblage commun** : `docker compose -f
docker-compose.yml -f docker-compose.prod.yml up -d --build mail-sync` le construit et le crée avec
son volume nommé. Deux variables doivent exister au préalable dans l'environnement de production :

- `MAIL_SYNC_INTERNAL_TOKEN`, distinct de toute clé Supabase, au moins 32 caractères — le service
  refuse de démarrer en deçà, avec le code de sortie `78` et une seule ligne `CRITICAL` qui ne cite
  pas la valeur ;
- `MAIL_SYNC_LOG_LEVEL`, `INFO` recommandé.

`P2ENJOY_ENV_PROFILE` **doit** valoir `prod` : c'est cette valeur, et elle seule, qui rend `404` la
route de preuve. Aucun port ne doit être publié et aucune `SERVICE_ROLE_KEY` ne doit être présente
dans son environnement à ce stade. Vérifier depuis le réseau Compose : santé positive, statut
refusé sans Bearer puis accepté avec le jeton. Contrôler aussi l'utilisateur non privilégié, la
racine en lecture seule et l'absence de `WARNING`/`ERROR` dans chaque ligne JSON des journaux.

Le volume ne contient que l'état opérationnel décrit dans `docs/SPEC-mail-subsystem.md` §12.4. Il
doit survivre aux recréations ordinaires du conteneur, mais ne remplace ni les sauvegardes
PostgreSQL ni celles de Storage. Ne pas appeler la route `/internal/v1/dev/checkpoint` : elle doit
rendre `404` sous `P2ENJOY_ENV_PROFILE=prod`.

**`clamav` en production : `CRM-143` T3, décision 889 (§2.35).** `CRM-050` avait livré ClamAV dans `docker-compose.dev.yml` seulement (`docs/JOURNAL.md` décision 236), et `CRM-054` a livré l'ingestion sans le service : en production, chaque pièce reçue naît `skipped` (quatre le 2026-11-10). `CRM-143` le déclare dans la surcouche de la cellule, `docker-compose.spark.yml` (image épinglée `clamav/clamav:1.4.3`, `mem_limit` 4 Go, volume `clamav-data` des signatures), et non dans `docker-compose.yml` : seule la cellule le démarre. Aucune variable nouvelle : `CLAMAV_HOST=clamav` est déjà celle de `mail-sync`. Le nombre de services attendus `healthy` par `scripts/spark/verify-spark.sh` change avec lui.

**Aucun des composants de `CRM-050` n'est destiné à la production.** Stalwart, Roundcube et le
provisionnement de boîtes `stalwart-init` sont des composants **exclusivement** de développement
(`docs/DAT.md` §3.6) : la production utilise les serveurs des utilisateurs, décrits au §2.2
ci-dessus. Aucune variable `STALWART_*`, `ROUNDCUBE_*` ni `MAIL_DEV_*` n'est à provisionner sur un
hôte de production.

**Une variable obligatoire ajoutée n'atteint pas un `.env` existant.** Les scripts n'amorcent que
les fichiers absents : un `.env` déjà en place ne gagne pas les variables introduites depuis. Le
cas n'est pas silencieux — la validation de `CRM-002` refuse le démarrage et **nomme** la variable
manquante lorsque son exemple est non vide :

```
  manquante PASSWORD_MIN_LENGTH
ERREUR 1 variable(s) à corriger dans /chemin/.env. Le contrat est .env.example.
```

Comportement mesuré lors de la livraison de `CRM-011`. La marche à suivre est d'ajouter la
variable au fichier d'environnement de l'hôte, puis de recréer le service `auth`.
Une variable facultative à exemple vide peut en revanche être omise : c'est le contrat de
compatibilité introduit par `CRM-015` pour `NPM_CA_FILE`, sans affaiblir les variables obligatoires.

**La webapp de production n'est pas une image : c'est un répertoire.** `npm run build` produit
`webapp/dist` sur l'hôte, et `docker-compose.prod.yml` le monte en lecture seule dans Caddy. Le
déploiement d'une nouvelle interface consiste donc à **rebuilder puis recharger Caddy**, pas à
reconstruire une image.

**Les deux variables `VITE_*` sont figées au build**, pas lues au démarrage : elles sont inscrites
dans le bundle JavaScript. Les changer sans rebuilder n'a **aucun effet** — l'application
continuerait de viser l'ancienne adresse. Livrées par `CRM-007` :

| Variable | Rôle | Format |
|---|---|---|
| `VITE_SUPABASE_URL` | Adresse publique de l'API, telle que le **navigateur** doit la joindre | URL absolue |
| `VITE_SUPABASE_ANON_KEY` | Clé anonyme, publique par construction | JWT |

Absentes au build, l'application démarre et affiche « Configuration incomplète » : elle ne tombe
pas en panne silencieuse, mais elle ne sert à rien non plus. Le contrôle après déploiement est donc
d'ouvrir l'application et de vérifier que **cet écran n'apparaît pas**.

`WEBAPP_DEV_PORT`, également livrée par `CRM-007`, n'a **aucun effet en production** : elle ne sert
qu'à l'overlay de développement.

**Prérequis d'hôte à vérifier avant le premier démarrage.** Realtime réclame
`STACK_RLIMIT_NOFILE` descripteurs de fichiers (défaut `10000`, ramené de `100000` par la
décision 366 : la valeur haute était celle du pooler, retiré de la pile). Si la limite dure de
l'hôte est inférieure, le service redémarre en boucle : contrôler `ulimit -Hn` et, le cas échéant,
relever la limite du démon Docker ou abaisser la variable.

**Deux variables disparaissent du contrat, et aucune opération n'en découle.** `VAULT_ENC_KEY` et
les six `POOLER_*` étaient exigées pour le pooler Supavisor, retiré par la décision 366. La
production n'ayant **jamais été déployée** (§1), il n'y a ni conteneur à arrêter, ni base
`_supabase` à supprimer, ni secret à révoquer : ces variables n'ont simplement plus à être
provisionnées. `VAULT_ENC_KEY` était de surcroît décrite ici comme la clé des secrets de
messagerie, ce qu'elle n'a jamais été — voir INC-098.

## 5. Vérifications après déploiement

À exécuter avant de déclarer un déploiement réussi :

1. Tous les conteneurs sont sains.
2. La connexion à l'application fonctionne avec un compte réel.
3. Une card peut être créée et déplacée dans son workflow.
4. Un test de connexion IMAP et SMTP réussit depuis les réglages.
5. Un email envoyé à l'adresse d'une card est ingéré et classé.
6. Une réponse envoyée depuis une card parvient au destinataire avec le bon `Reply-To`.
7. Les preuves d'autorisation sont rejouées contre l'environnement déployé.
7 bis. **Le catalogue de nœuds du workspace n'est pas vide**, et sa lecture est refusée à un
   appelant anonyme : `GET /rest/v1/workflow_nodes_catalog` avec la seule clé anonyme doit rendre
   `200` et `[]`, et le même appel avec le jeton d'un membre doit rendre ses nœuds. Un catalogue
   vide en production signifie qu'aucun workflow ne pourra être assemblé (`CRM-031`).
8. Les sauvegardes s'exécutent et une restauration a été testée au moins une fois.
9. **La sauvegarde couvre le volume `db-config`**, et pas seulement la base : sans
   `pgsodium_root.key`, une restauration laisse les secrets de messagerie chiffrés et
   indéchiffrables. Contrôle rapide sur l'environnement restauré, avec le rôle `service_role` :
   `select decrypted_secret from vault.decrypted_secrets limit 1;` doit renvoyer une valeur, et
   non `invalid ciphertext`.
10. **La route edge traverse réellement Kong** : `POST /functions/v1/example` avec la clé
    publique de l'environnement rend 200 et le JSON exact de `docs/SPEC-edge-functions.md` §6 ;
    le même appel sans clé rend 401. Aucun port de `functions` n'est publié sur l'hôte et ses
    journaux restent sans `warning`, `error`, `panic` ni terminaison d'isolate.
11. **Les identités sont consenties sans sur-accès** : avec le JWT d'un membre, `profiles` rend les
    profils de son équipe, `workspaces` uniquement ses espaces et `workspace_members` leurs
    appartenances ; la même lecture anonyme rend `[]`. Une tentative réelle de rétrograder ou
    supprimer l'unique administrateur rend `400`, code `23514`, message `last_workspace_admin`.
12. **Le cache de schéma de PostgREST reflète la migration qui vient d'être appliquée** : une table
    ou une colonne introduite par la dernière migration du répertoire est lisible par l'API **sans
    redémarrage** de `rest`. Un `404` sur une table qui existe bien en base signe un cache resté sur
    l'ancien schéma : émettre `notify pgrst, 'reload schema';` (§3.3). C'est la seule preuve du
    rechargement, et elle vaut pour les deux voies d'application.

## 6. Procédure de retour arrière

**La reprise nominale d'une fenêtre de migration est la restauration de l'instantané de la machine
virtuelle** (`docs/JOURNAL.md`, décision 489). La production prend un instantané complet du système
de fichiers avant la fenêtre ; le reprendre annule la migration **et tout le reste** de la même
main, sans jugement à porter sur l'ordre des annulations SQL.

**Ce que cette reprise coûte, et il faut l'avoir dit avant de la choisir.** Restaurer le point de
contrôle **détruit tout ce qui a été écrit depuis l'instantané** : courrier ingéré, cards déplacées,
commentaires postés, envois placés en file. C'est la raison pour laquelle la migration est une
fenêtre de maintenance à accès fermé (§3.1) et non un geste passé sur une production ouverte : plus
la fenêtre est longue et vivante, plus la reprise est chère.

**Les annulations SQL du §3 restent utiles pour un cas précis** : annuler une migration donnée
**sans** perdre ce qui a été écrit depuis. Elles sont alors préférables à l'instantané, et exigent
la même prudence qu'auparavant — l'ordre des dépendances, et le fait que certaines soient
destructives ou élargissent des accès.

| Situation | Action |
|---|---|
| Régression applicative | Redéployer l'image précédente ; le schéma restant compatible, aucune action base n'est requise |
| Fenêtre de migration défaillante | **Restaurer l'instantané de VM pris à l'étape 3 du §3.1.** Ce qui a été écrit pendant la fenêtre est perdu, ce que la fermeture de l'accès a rendu négligeable |
| Migration défectueuse, sans pouvoir perdre les écritures récentes | Appliquer l'annulation chirurgicale de la ligne correspondante du §3.2, en respectant l'ordre des dépendances ; à défaut, restaurer la sauvegarde antérieure |
| Restauration de base sans la clé racine de Vault | **Aucun retour arrière possible** : le chiffré est intact mais définitivement illisible. Restaurer le volume `db-config` d'origine ; à défaut, chaque mot de passe IMAP/SMTP doit être ressaisi dans l'application |
| Messagerie défaillante | Arrêter `mail-sync` : le CRM reste utilisable, la file d'envoi est persistante et reprendra |
| Runtime edge défaillant après `CRM-016` | Restaurer la configuration Kong précédente, recréer `kong`, puis arrêter `functions`. Aucune donnée n'est perdue : la fonction `example` est sans effet et le service n'a aucun volume persistant |

Toute migration non réversible doit **documenter explicitement pourquoi** et être précédée d'une
sauvegarde vérifiée. L'instantané de VM **ne remplace pas** les sauvegardes chiffrées de `CRM-080` :
il est local à l'hôte et vit avec lui, quand l'archive est chiffrée, hors site et éprouvée par
exercice (`docs/RUNBOOK-sauvegardes.md`). L'instantané couvre la fenêtre de maintenance ; la
sauvegarde couvre la perte de l'hôte.

## 7. Risques connus

- **~~Le rejeu des migrations échouait sur une base contenant des événements récents.~~ LEVÉ le
  2026-08-18, et à connaître avant tout redémarrage.** Le `migrations-runner` rejoue **tout** le
  répertoire à chaque démarrage de la pile. Cinq migrations — 16, 17, 20, 25 et 30 — réinstallaient
  la contrainte de vocabulaire de `public.card_events` avec la liste de leur époque. Sur une base
  **peuplée**, dont les lignes emploient `mail_received`, `mail_sent`, `snoozed` ou `woken`,
  PostgreSQL refusait la contrainte étroite et **le démarrage échouait**. Le défaut était invisible
  sur une base neuve. Chacune ne pose désormais sa liste que si aucune ligne n'emploie un type qui
  en est absent (INC-144, `docs/JOURNAL.md` décision 431).
  **Conséquence pour le déploiement : AUCUNE opération supplémentaire.** Les cinq migrations
  figurent déjà au §3 parmi les migrations en attente, leur contenu corrigé, et l'état final de la
  contrainte est inchangé — les quatorze types. Rien à appliquer à part, rien à rejouer dans un
  ordre particulier. Le risque est nommé ici parce qu'il portait sur le **redémarrage**, geste que
  l'exploitant fera bien après le premier déploiement.
- **Aucune restauration n'a encore été testée.** Tant que ce n'est pas fait, la capacité de
  reprise est une hypothèse, pas un fait.
- **La clé racine de Vault est un point de défaillance unique.** Elle vit hors de `PGDATA` et
  n'est reconstituable par aucun moyen : une sauvegarde qui l'omet est une sauvegarde qui perd
  tous les accès de messagerie. Le fait est mesuré (`scripts/verify-vault.sh`), la parade
  documentée, mais **la restauration complète reste non éprouvée**.
- **Réputation d'expédition** : un domaine neuf utilisé pour l'envoi est susceptible d'être
  filtré. Prévoir une montée en charge progressive.
- **Données personnelles** : le produit stocke la correspondance de tiers. La rétention et la
  purge doivent être configurées avant la mise en service réelle (unité `CRM-072`).
- ~~**`POST /auth/v1/admin/users` contourne la politique de mot de passe.**~~ **Sans objet depuis
  `CRM-092` T6** : GoTrue a quitté la pile, le CRM ne crée plus aucun compte ni mot de passe, et
  l'amorçage d'un espace n'inscrit qu'une attente (`scripts/spark/amorcer-espace.sh`). L'arbitrage de
  la décision 265 (INC-018) — ce chemin interdit en production — reste consigné au journal.
- **Dépendance à LeLabs.** Toute nouvelle connexion passe par `oauth.lelabs.tech` : son indisponibilité
  empêche d'entrer, les sessions ouvertes survivant jusqu'à leur prolongation. Le secret du client
  confidentiel vit dans la cellule ; sa rotation se fait chez LeLabs puis en console, suivie de la
  recréation de `functions`.

## 8. Historique des déploiements

### 2026-09-23 — premier déploiement, cellule Spark `crm`

- **Révision `591472a2`**, `scripts/spark/livrer.sh -- --migrate --premier-deploiement` : base
  mesurée vierge, **73 migrations appliquées avec succès**, PostgREST recréé sur le schéma migré.
  Code `1` : Realtime redémarrait en boucle, son `sudo -u nobody` étant impossible dans la cellule
  (décision 575).
- **Révision `c180891b`**, image Realtime corrigée, `scripts/spark/livrer.sh` : code `0`, **treize
  conteneurs sains** ; Realtime applique ses propres migrations sous `nobody` (UID 64000).
  `scripts/spark/verifier.sh` : révision, santé, aucun redémarrage ni arrêt par manque de mémoire,
  seul le port `8080` publié, webapp, GoTrue, PostgREST et fonction edge par Caddy, fournisseur
  `keycloak` actif et inscription libre fermée, disque — **aucun échec**. Mémoire : ≈ 1 090 Mio
  utilisés sur 2 048 ; disque : 5,2 Go utilisés, 5,3 Go libres.
- **Amorçage du premier espace** (§7, décisions 573 et 574) — motif : premier espace de production,
  arbitré par le responsable. `scripts/spark/amorcer-espace.sh --email martino@p2enjoy.studio
  --espace "P2Enjoy CRM" --slug crm`, dans la cellule : compte **invité**, sans mot de passe ni
  courriel ; espace `crm` créé ; appartenance `admin` posée. Relevé en lecture : 1 compte, invité
  et non confirmé, 1 espace, 1 administrateur. L'invitation s'acceptera à la première connexion
  avec LeLabs, adresse vérifiée.
- **Route** : acceptée d'abord en `clair`, elle publiait le CRM en `http://` seul. Route `tls`
  reproposée par `proposer.sh --route-seule` (décision 576), **acceptée** : `https://crm.lelabs.tech`
  présente un certificat Let's Encrypt valide. `scripts/spark/verifier.sh` : route active en `tls`,
  webapp et API servies en `https://` — **26 contrôles, aucun échec**, la sonde du client seule en
  attente. Par la route publique : GoTrue annonce `keycloak` et l'inscription libre fermée,
  PostgREST rend `200` à la clé anonyme ; l'écran de connexion s'affiche, sans « Configuration
  incomplète », avec « Se connecter avec LeLabs », sans erreur console, en 1280 × 800 et 390 × 844.
- **Client OIDC** : sonde `400`, **non déclaré** — déclaration de `docs/SPEC-auth.md` §10.8 à coller
  par un administrateur du realm.
- `CHANGELOG.md` : rien n'est déplacé sous « Publié » — ni `https://` ni la connexion réelle ne
  sont vérifiés en production.

### Reprise `CRM-092`, étapes 1, 2 et 4 du §2.5 — 2026-09-24

Sur autorisation explicite du responsable (« j'autorise cette session à exécuter des commandes dans le
Spark distant de prod »).
- **Relevé préalable, lecture seule** : révision `23e5f407`, fichiers `.?` vides,
  `SSO_OIDC_CLIENT_ID="lelabs-crm"`, émetteur juste, `SSO_OIDC_CLIENT_SECRET` **déjà saisi** ; valeurs
  écrites entre guillemets par le plan de contrôle, d'où la correction de `proposer.sh` (décision 599,
  révision `016ad2a3`).
- **Étape 1** — `scripts/spark/livrer.sh --archive-seule` : révision **`016ad2a3`** déposée, sans build
  ni lancement ; sept fichiers supprimés depuis `23e5f407` retirés, dont les quatre gabarits de
  courriel de GoTrue — `p2enjoy-auth-templates`, qui les servait, est relevé `unhealthy` juste après,
  sans effet : aucun courriel de GoTrue ne partait (relais sans identifiants), et il est retiré à
  l'étape 7.
- **Étape 2** — `scripts/spark/proposer.sh --demandes-seules` : **seule** `SSO_OIDC_CLIENT_ID=lelabs-crm-serveur`
  est proposée ; ni l'émetteur, juste, ni le secret, posé. Variables inertes nommées :
  `ADDITIONAL_REDIRECT_URLS`, `SMTP_HOST`, `SMTP_PORT`, `SMTP_ADMIN_EMAIL`.
- **Étape 4** — lecture seule : `1|0|0|1`, la reprise peut continuer. Onze conteneurs, tous sains
  sauf `p2enjoy-auth-templates`.
- **En attente du responsable** : import de `SSO_OIDC_CLIENT_ID` en console (étape 3), instantané de VM
  (étape 5).
- **Étapes 3 et 5**, par le responsable : `SSO_OIDC_CLIENT_ID="lelabs-crm-serveur"` relu importé,
  aucune proposition pendante, secret posé ; instantané de VM confirmé par lui (non vérifiable depuis
  le poste).
- **Étape 6** — `scripts/spark/livrer.sh -- --migrate --instantane-verifie` : révision **`03dd22f0`**,
  webapp construite pour `https://crm.lelabs.tech` avec `lelabs-crm-serveur`, image Realtime
  inchangée, **migrations appliquées avec succès** (74 à 79), code `0`. **Aucun service redémarré** :
  `--migrate` rend la main après le runner ; `./runProd.sh --spark` lancé ensuite dans la cellule —
  tous les services `Healthy`, Kong, Caddy et `functions` recréés. Le contrat de l'étape 6 est corrigé
  en conséquence.
- **Contrôles publics** (le script `verifier.sh`, lecture seule, a été refusé par le contrôle de
  permissions de la session) : webapp `200`, bundle construit avec `lelabs-crm-serveur` ;
  `/auth/v1/health` **`404`** ; `POST /functions/v1/session/prolonger` sans session **`204`** ;
  `/rest/v1/workspaces` à la clé anonyme `200` ; sonde du client `302`, PKCE exigé.
- **Étape 7**, validée par le responsable (« ok 7 et 8 ») : `docker rm -f p2enjoy-auth
  p2enjoy-auth-templates` — les deux conteneurs retirés ; restent onze conteneurs, neuf en service et
  sains, `migrations` et `minio-createbucket` terminés en `0`.
- **Étape 8**, validée par le responsable : état relu `1|0|0|1` juste avant ; la suppression, refusée à
  la session par le contrôle de permissions, a été **exécutée par le responsable** avec la commande du
  §2.5, suivie de `amorcer-espace.sh` pour `martino@p2enjoy.studio`.
- **Étape 9** : `verifier.sh`, pourtant en lecture seule, refusé à la session ; tenu par les contrôles
  publics ci-dessus et par une lecture de la base — `public.mon_role_espace(uuid)`,
  `ouvrir_session_sso(uuid, text, text, boolean)`, `app.est_admin_lelabs()` et `sessions_sso` présents,
  ancienne signature à trois arguments absente ; `REVISION` = `03dd22f0`. Mémoire, ports et disque
  n'ont pas été relevés.
- **Étape 10** — connexion réelle du responsable par « Se connecter avec LeLabs » : relu en base, **un
  espace, un profil « Martino Bettucci », une appartenance `admin`, aucune attente restante, une
  session serveur dont le jeton est chiffré (`v1.…`)**. Écran de connexion de production capturé :
  une seule entrée, « Se connecter avec LeLabs » ; la page qui suit est celle de LeLabs (courriel, mot
  de passe, « Enregistrement »), servie au client `lelabs-crm-serveur`.
- **Étape 11** : sans objet, `lelabs-crm` ayant été supprimé avant (décision 598).
- **Étape 12** : les trois notes (`README`, `CONTRIBUTORS`, `INSTALL`) déposées en `.?` — les fichiers ne
  portaient que le gabarit vide du plan de contrôle — et relues identiques au dépôt ; **acceptation en
  console attendue**.
- `CHANGELOG.md` : tout le contenu de « Non publié » déplacé sous « Publié », entrée du 2026-09-24.

### `CRM-092` T9 — aucune page sans session, 2026-09-25

- `scripts/spark/livrer.sh` : révision **`d58eb9a7`**, webapp construite pour `https://crm.lelabs.tech`,
  image Realtime inchangée, `./runProd.sh --spark` sans `--migrate` — le runner, lancé par `up`, sort
  aussitôt (`APPLY_MIGRATIONS=false`) ; aucune migration, aucune variable, services sains.
- Constat en production, sans session : `/`, `/ma-journee?qui=tous`, `/tracks/conseil-ia/grands-comptes`
  et `/contacts` mènent à `/connexion`, sans navigation principale ni en-tête ; capture relue.
- `CHANGELOG.md` : l'entrée T9 déplacée sous « Publié », entrée du 2026-09-25.
- **Étape 12 close** : les trois notes du Spark acceptées en console par le responsable le 2026-09-25 ;
  relu le 2026-09-26, les notes en service sont identiques au dépôt.
- **Étape 9 close, 2026-09-26** — sur autorisation du responsable (« je t'autorise à travailler dans le
  Spark »), `scripts/spark/verifier.sh --revision d58eb9a7` : **26 contrôles, aucune anomalie** — onze
  conteneurs sains ou terminés en `0`, aucun conteneur de GoTrue, aucun arrêt par manque de mémoire ni
  redémarrage, seul le port `8080` publié, `/auth/v1/health` en `404`, échangeur en `204`, 6 Gio de
  disque libres, route `tls`, accès `https://` public, client `lelabs-crm-serveur` avec PKCE exigé.
  **La reprise `CRM-092` est close.**

### INC-253 et accès par IP — 2026-09-26

- `scripts/spark/livrer.sh`, la cellule jointe par `SPARK_SSH_HOTE` et `SPARK_SSH_REBOND` en IP (décision
  603) : révision **`e81d01a4`**, webapp seule, aucune migration ni variable. Premier essai arrêté avant
  tout geste distant : l'enveloppe ssh jetable imposait le fichier d'empreintes de la cellule à tous les
  hôtes, `git fetch` vers GitHub compris — restreinte aux deux IP.
- `scripts/spark/verifier.sh` : un premier passage a rendu la route « aucune » alors que
  `/etc/spark/routes` porte bien `crm.lelabs.tech 8080 tls` et que `https://` répond `200` — lecture ssh
  ponctuellement ratée ; rejoué aussitôt : **26 contrôles, aucune anomalie**.

### Secret sous `OIDC_CLIENT_SECRET` — 2026-09-26 (§2.6, décision 604)

- **Étape 1** : demande vide `OIDC_CLIENT_SECRET` déposée, étiquetée, après constat qu'aucune proposition
  n'était pendante. **Étape 2** : saisie par le responsable. **Étape 3** : comparées dans la cellule,
  sans affichage — **égales**, 86 caractères ; aucune proposition pendante.
- **Étape 4** : `scripts/spark/livrer.sh` par les IP, révision **`f99a9b32`** ; `functions` recréé, sain.
- **Étape 5** : `verifier.sh` — un premier passage a lu « 0 conteneur sur 11 », lecture ssh ratée au
  rebond (neuf services sains relus aussitôt, `https://` en `200`) ; rejoué : **26 contrôles, aucune
  anomalie**. `functions` porte `OIDC_CLIENT_SECRET` et plus l'ancien nom.
- **Étape 5, connexion réelle.** Deux premières tentatives du responsable, le 2026-09-27 à 21:55 UTC, ont
  rendu « le serveur n'a pas répondu » : l'échangeur a abandonné `ouvrir_session_serveur` à son délai de
  3 s (Kong : `499`), alors que l'écriture a ABOUTI — deux sessions créées à 21:55:49 et 21:55:56, jamais
  remises au navigateur. Mesuré ensuite : LeLabs accepte le secret des deux noms (`invalid_grant` sur un
  code inventé, et non `invalid_client`) ; la même écriture, annulée, prend 6 ms ; `lire_session_serveur`
  répond en 0,17 s par le même chemin ; aucun verrou, disque et mémoire normaux. Une latence d'écriture
  passagère de la cellule, donc (décision 605). Troisième tentative, 22:14:40 UTC : **session ouverte,
  jeton chiffré, renouvelée ensuite**.
- **Étape 7** : l'agent du dépôt du SSO prévenu (`sso-85`). **Étape 8** : note `CONTRIBUTORS` reproposée,
  identique au dépôt. **Restent au responsable** : retirer `SSO_OIDC_CLIENT_SECRET` (étape 6) et accepter
  la note en console.

### `CRM-094` — le workflow de départ et le guide flottant, 2026-09-28 (§2.7, décisions 606 à 608)

- **Geste 1** : instantané de VM pris par le responsable avant la fenêtre.
- **Geste 2** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP. Un premier passage
  a échoué **au transfert** — `ssh: connect … Connection timed out` au rebond — après avoir relu les
  variables publiques et construit la webapp : **rien n'a été déposé**, aucun fichier n'était à retirer
  depuis `f99a9b32`, la production est restée sur cette révision. Rejoué : révision **`561622ae`**,
  image Realtime identique, **« Migrations appliquées avec succès »** — la 80. Puis `./runProd.sh
  --spark` : les neuf services sains, les deux conteneurs à usage unique terminés en `0`.
- **Geste 3** : `verifier.sh` — un premier passage a lu la route « aucune », lecture ssh expirée au rebond
  (ligne `Connection timed out` juste avant) ; rejoué : **26 contrôles, aucune anomalie**. Ligne 80 du
  §3.2, en base : `anon` sans `EXECUTE`, `authenticated` avec, `prosecdef` faux, `search_path` vide ;
  par la route publique, l'appel anonyme rend **`401` / `42501`**. Le refus d'un `business_developer`
  n'est pas éprouvable en production — aucun compte de ce rôle n'y existe, et en créer un pour la preuve
  écrirait des données de production — : il l'est en développement, par `0074` (pgTAP) et
  `e2e/api/workflow-depart.spec.ts`.
- **Données avant le geste 4**, relues : 1 track, **0 workflow, 0 nœud, 0 channel** — l'état du défaut
  relevé par le responsable. **Reste au responsable** : le geste 4 — le workflow de départ, puis le
  premier channel, depuis la pastille.

### INC-254 — la barre latérale suit l'arborescence, 2026-09-28 (décision 608)

Webapp seule : aucune migration, aucune variable, aucun service nouveau. `scripts/spark/livrer.sh` par les
IP, révision **`99c12a26`**, image Realtime identique, `./runProd.sh --spark` enchaîné par le script ;
`verifier.sh` : **26 contrôles, aucune anomalie** du premier coup.

### INC-255 — le canevas d'objectifs montre ce qu'on écrit sur un bloc posé, 2026-09-29 (décision 609)

Webapp seule : aucune migration, aucune variable, aucun service nouveau. `scripts/spark/livrer.sh` par les
IP, révision **`4a6ff092`**, image Realtime identique, `./runProd.sh --spark` enchaîné par le script ;
`verifier.sh` : **26 contrôles, aucune anomalie**. Les brouillons non appliqués de `CRM-095` (migration
81 et ses preuves) ont été mis de côté pendant la livraison : la cellule n'a reçu que la révision poussée,
sans migration nouvelle — la baseline reste **80**.

### `CRM-095` — créer une affaire depuis le board, 2026-09-29 (§2.8, décisions 609 à 613)

- **Geste 1** : instantané de VM pris par le responsable avant la fenêtre (confirmé le 2026-09-29).
- **Geste 2** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP : révision
  **`796aa3c1`**, image Realtime identique, **« Migrations appliquées avec succès »** — la 81. Puis
  `./runProd.sh --spark` dans la cellule : les services sains, les deux conteneurs à usage unique
  terminés en `0`.
- **Geste 3** : `verifier.sh` — **26 contrôles, aucune anomalie**. Ligne 81 du §3.2, en base : `anon` sans
  `EXECUTE`, `authenticated` avec, `prosecdef` faux, `search_path` vide ; par la route publique, la clé
  anonyme lit (`200`) et l'appel anonyme de `creer_affaire` rend **`401` / `42501`** « permission denied
  for function creer_affaire » — rien n'est écrit. Le refus d'une lectrice n'est pas éprouvé en
  production, faute d'un compte de ce rôle — en créer un pour la preuve écrirait des données de
  production — : il l'est en développement, par `0075` (pgTAP), `e2e/api/creer-affaire.spec.ts` et
  `e2e/ui/nouvelle-affaire.spec.ts`.
- **Données avant le geste 4**, relues : 8 tracks, 1 workflow, 2 channels, **0 affaire**. **Reste au
  responsable** : le geste 4 — « Ouvrir le board et créer l'affaire » depuis le guide, puis « Nouvelle
  affaire » : la fiche s'ouvre.

### INC-262 et INC-263 — poser un bloc d'objectif sans chercher où il est, 2026-09-30 (décisions 614 et 615)

Webapp seule : aucune migration, aucune variable, aucun service nouveau ; INC-263 ne change qu'un scénario de
test. `scripts/spark/livrer.sh` par les IP, révision **`09d3abcc`**, image Realtime identique,
`./runProd.sh --spark` enchaîné par le script ; `verifier.sh` : **26 contrôles, aucune anomalie**. La route
publique sert le module d'objectifs de ce build (`200`). La baseline reste **81**.

### `CRM-096` — le registre des migrations, 2026-10-01 (décision 616)

- **Geste 1** : instantané de VM pris par le responsable avant la fenêtre (confirmé le 2026-10-01).
- **Geste 2** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP : révision
  **`2ff0c703`**, image Realtime identique, « Migrations appliquées avec succès ». Journal du runner dans la
  cellule : « registre absent ou vide — adoption : rejeu complet de 82 fichier(s) », puis « 82 fichier(s)
  inscrit(s) au registre en mode adoption ». Puis `./runProd.sh --spark` dans la cellule.
- **Geste 3** : `verifier.sh` — **26 contrôles, aucune anomalie**. Registre relu en lecture seule : **82
  lignes**, toutes en `adoption`, et leurs empreintes vérifiées par `sha256sum -c` contre les fichiers du dépôt
  livré — **conformes** ; par la route publique et la clé anonyme, `PGRST205` sur le schéma exposé et
  `PGRST106` sur le schéma `app`.
- **Constats des gestes 4 de `CRM-094` et `CRM-095`**, relus en lecture seule le même jour : le workflow de
  départ « Cycle commercial » (le geste de la migration 80) créé le 2026-09-28 à 02:52 sur une base qui n'en
  avait aucun ; **huit affaires** créées du 2026-09-29 16:12 au 2026-09-30 17:37, toutes entrées par l'étape
  initiale de leur workflow — deux par l'administrateur de l'espace, six par un second profil **sans ligne
  d'appartenance** à l'espace — **confirmé par le responsable le 2026-10-01** : les deux profils sont des
  administrateurs du SSO, que la règle du domaine (décision 597) fait administrateurs par leur jeton.

### `CRM-097` T4 — l'assistant IA, INC-266, INC-268 et INC-270, 2026-10-03 (décisions 617 à 620)

- **Geste 1** : instantané de VM pris et vérifié par le responsable, confirmé le 2026-10-03 avant la fenêtre.
- **Geste 2** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP : révision **`38237656`**, image
  Realtime identique, « Migrations appliquées avec succès ». Journal du runner : application de `0083` à `0086`, « 4
  fichier(s) appliqué(s) avec succès », cache de PostgREST rechargé. Puis `./runProd.sh --spark` dans la cellule : onze
  conteneurs sains ou terminés en 0.
- **Geste 3** : `mail-sync` reconstruit (`up -d --build --no-deps --wait mail-sync`) — image du 2026-09-23 remplacée,
  service sain, `_verrou_du_compte` présent dans le module d'ingestion.
- **Geste 4** : `verifier.sh` — **26 contrôles, aucune anomalie**. Registre relu en lecture seule : **86 lignes** ; les
  empreintes de `0083` à `0086` égales à celles du dépôt (`sha256sum`), en mode `application` ; les fonctions
  `proposition_du_workflow`, `occupation_du_workflow`, `appliquer_composition` et `accepter_suggestion_ia` présentes ;
  `workflow_steps_workflow_id_node_id_key` ajournable.
- **Gestes 5 et 6** : la cellule portait déjà les variables et la clé (présence seule). `GET /functions/v1/ia/etat`,
  par la route publique avec la clé anonyme : `{"disponible":false,"raison":"cle_refusee","modele":"gemma4:e2b"}` ; une
  sonde de `/api/tags` depuis la cellule rend **403 « origine non autorisée pour cette clé »** — la plage d'adresses de la
  cellule reste à autoriser par LeLabs. **En attente du responsable.**
- **Geste 6 fait par le responsable, geste 7 constaté le 2026-10-11** : LeLabs a autorisé la cellule ;
  `GET /functions/v1/ia/etat`, par la route publique avec la clé anonyme, rend `{"disponible":true,"modele":"gemma4:e2b"}`.
  Aucune génération n'est lancée par l'agent en production (aucune donnée de preuve n'y est écrite) : la première
  génération réelle, par le responsable, reste à constater avant de publier `CRM-097`.

### `CRM-098` T5 — la saisie de temps et le coût du personnel, avec la webapp de `CRM-100`, 2026-10-11 (décisions 621 et 623)

- **Geste 1** : instantané de VM pris par le responsable, confirmé le 2026-10-11 avant la fenêtre.
- **Geste 2** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP : révision **`521b3f5d`**, image
  Realtime identique, « Migrations appliquées avec succès — cache de schéma rechargé par le runner ». Puis
  `./runProd.sh --spark` dans la cellule : tous les conteneurs sains ou terminés en 0.
- **Geste 3** : `verifier.sh` — **26 contrôles, aucune anomalie**. Registre relu en lecture seule : **87 lignes**, la
  dernière `0087_saisie_temps.sql`, son empreinte égale à celle du dépôt (`sha256sum`) ; `saisies_temps` et
  `couts_personnel` présentes et vides, sept politiques ; `GET /rest/v1/saisies_temps` sans session par la route
  publique : **`401`** ; `/temps` servie (`200`). Aucune donnée de preuve n'est écrite en production.
- **Geste 4, à constater par le responsable** : une première version de coût dans Réglages ▸ « Coût du personnel », une
  journée saisie dans « Temps », relue dans le « Rapport mensuel ». Le geste 3 de `CRM-100` (§2.10) aussi.

### `CRM-099` T3 — plusieurs coûts réels par ligne de coût, 2026-10-11 (décision 622)

- **Geste 1** : instantané de VM pris par le responsable, confirmé le 2026-10-11 avant la fenêtre.
- **Geste 2** : relevé en lecture seule avant la fenêtre — 3 lignes de coût, dont **2** au réel connu (aucune à zéro) ;
  registre à 87 lignes.
- **Geste 3** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP : révision **`7d819786`**,
  « Migrations appliquées avec succès » ; puis `./runProd.sh --spark` dans la cellule, conteneurs sains.
- **Geste 4** : `verifier.sh` — **26 contrôles, aucune anomalie**. Registre : **88 lignes**, la 88 à l'empreinte du
  dépôt. Les deux lignes au réel connu portent chacune **un réel repris égal au réel d'avant** (210,00 et 200,00), et
  sont **ouvertes** — elles figurent désormais dans l'onglet « À saisir », comme la décision 622 le veut. Sans session,
  `card_cost_actuals` répond `401`. Aucune donnée de preuve écrite en production.
- **Geste 5, à constater par le responsable** : ajouter un réel à une ligne depuis la fiche d'une affaire, puis solder
  une ligne dans l'onglet « À saisir ».

### `CRM-101` T5 et `CRM-102` T5 — la plateforme et le connecteur MCP, 2026-10-21 (décision 627)

- **Préalables, relevés en lecture seule** : `CRM_MCP_HOTE` et `CRM_SUPERADMINS_INITIAUX` importées, route
  `crm.mcp.lelabs.tech 8080 tls` acceptée, DNS et certificat de la Forge en place (§2.14) ; client `lelabs-crm-serveur`
  redéclaré chez LeLabs — sonde `200` sur `https://crm.mcp.lelabs.tech/auth/callback` et sur le retour de la webapp, `400`
  sur une adresse témoin (`docs/SSO-client-lelabs-crm.md` §1).
- **Instantané** : le responsable a répondu « livre » à la demande qui posait l'instantané de VM pris comme condition de la
  livraison ; cette réponse vaut confirmation, consignée telle quelle. Il n'a pas été vérifié depuis le poste.
- **Avant la fenêtre**, en lecture seule : révision `7d819786`, registre à **88** lignes (`0088_reels_multiples.sql`), un
  espace et une appartenance, tous les conteneurs sains.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP — révision **`85d8bb7b`**, image
  Realtime identique, « Migrations appliquées avec succès — cache de schéma rechargé par le runner ». Puis
  `./runProd.sh --spark` dans la cellule : l'image `mcp` construite dans la cellule, `functions` (nouvelle variable) et
  `caddy` (révision `crm-102`) recréés, `mcp` démarré ; onze conteneurs sains ou terminés en 0.
- **Registre** : **90** lignes ; empreintes de `0089_plateforme.sql` et `0090_connecteur_mcp.sql` égales à celles du dépôt
  (`sha256sum`), en mode `application`. Catalogue relu : aucune fonction nouvelle exécutable par `anon` ;
  `mcp_inscrire_compte`, `mcp_etat_compte` et `mcp_journaliser` fermées à `authenticated` ; les `plateforme_*` ouvertes à
  `authenticated` et gardées par le drapeau.
- **`verifier.sh`** : **27 contrôles, 1 échec** — `p2enjoy-rest` compte un redémarrage. Il est **antérieur à la
  livraison** : le conteneur date du 2026-09-23 et n'a pas été recréé ; son redémarrage date du **2026-10-15 à 00:11:25
  UTC**, sans `OOMKilled` au relevé et sans aucune ligne de journal avant l'arrêt. Cause non établie (INC-277). Les 26
  autres contrôles, dont le client SSO (retour accepté, PKCE exigé), sont verts.
- **Connecteur, par la route publique** : `/sante` `200` ; `/pret` `200` `{"pret":true,"controles":{"sso":"ok","crm":"ok"}}`
  sur 15 essais sur 16 — **le premier essai, quelques minutes après le démarrage, n'a reçu aucune réponse** (`000`) ; les 15
  suivants ont réussi, comme les 7 essais de `/sante` : observé, non reproduit ; `POST /mcp` sans jeton `401` avec
  `resource_metadata="https://crm.mcp.lelabs.tech/.well-known/oauth-protected-resource/mcp"` ; métadonnées de la ressource
  et du serveur d'autorisation publiées (PKCE `S256`) ; enregistrement d'un client au retour
  `https://malveillant.exemple.test/cb` refusé `400 invalid_redirect_uri`, rien n'est donc écrit ; la racine sert la page
  d'accueil du connecteur. Ces contrôles sont faits à la main : `verifier.sh` ne les porte pas encore, reste de
  `CRM-102` T5.
- **Plateforme et registre** : sans session, `plateforme_espaces`, `est_superadmin` et `mcp_autorise` rendent `401`
  (`42501`), comme les tables `superadmins`, `plateforme_journal`, `mcp_comptes`, `mcp_droits` et `mcp_journal`. **Le
  drapeau est amorcé** : une ligne dans `superadmins` et l'entrée `superadmin_amorce` au journal de la plateforme, le
  2026-10-20 à 23:04:00 UTC, à la première connexion du responsable — deux minutes après le démarrage de la pile.
  Registre du connecteur vide. Aucune donnée de preuve n'est écrite en production.
- **Observé au passage, sans rapport établi avec la livraison** : Kong occupe 237 Mio sur sa limite de 256 Mio (93 %) ;
  aucune mesure antérieure ne permet de dire s'il croît (INC-277).
- **Reste à constater par le responsable** : `/plateforme` liste l'espace et ses membres (§2.13, geste 5) ; ajouter le
  connecteur dans Claude ou ChatGPT, se connecter avec « Stay signed in » et appeler `crm_workspace_list` (§2.14, geste 6
  — la matrice attend `CRM-103`).

### Fenêtre des migrations 91 à 98 — `CRM-093`, `CRM-101` T6, `CRM-103`, `CRM-105` à `CRM-108`, `CRM-070`, `CRM-109`, 2026-10-23

- **Instantané** : le responsable a répondu « Oui, pris maintenant, livre » à la question qui posait l'instantané de la
  base comme condition, au moment d'ouvrir la fenêtre ; réponse consignée telle quelle, non vérifiée depuis le poste.
- **Avant la fenêtre**, en lecture seule : révision `85d8bb7b`, registre à **90** lignes (`0090_connecteur_mcp.sql`),
  `mcp_droits` : 0 ligne, 0 droit orphelin (contrôle demandé par la session du connecteur avant la clé de la 94).
- **Arbre de travail** : `livrer.sh` refuse un arbre modifié ou porteur de fichiers non suivis — il construit la webapp
  depuis l'arbre. Trois sessions ont mis leur travail en cours hors du dépôt le temps de la livraison ; deux premiers
  essais ont été refusés (fichiers suivis, puis non suivis), sans rien déposer.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP — révision **`8026e90e`**,
  « Migrations appliquées avec succès — cache de schéma rechargé par le runner ».
- **Constat** : `scripts/spark/verifier.sh` **26 contrôles sur 27** ; le seul échec compte un redémarrage de
  `p2enjoy-kong` et de `p2enjoy-rest`, en marche depuis le 21 et le 15 octobre, donc antérieur à la fenêtre — `rest` a
  rechargé son cache (69 relations, 107 RPC). Registre à **98** ; clé `mcp_droits_sub_fkey` vers `profiles(id)` et
  toujours 0 droit ; jobs `pg_cron` sur 7, 23, 41 et 53 ; `401` sans session sur `plateforme_utilisateurs`,
  `mcp_comptes_liste`, `acces_effectif_membre`, `inscrire_attente`.
- **Reste** : reconstruire l'image `mcp` de production (`CRM-102` T6, outils « Recettes », `opentelemetry-api` 1.45.1),
  geste de la session du connecteur sur instruction du responsable ; constater visuellement en production les écrans
  livrés (une connexion LeLabs réelle est requise).

### Seconde fenêtre — migration 99, `CRM-109` T3, `CRM-110`, `CRM-103` T3, 2026-10-23

- **Instantané** : pris par le responsable une heure avant ; à la question posée au moment de livrer, il a répondu
  « l'instantané d'il y a 1 h suffit » — réponse consignée telle quelle, non vérifiée depuis le poste.
- **Avant la fenêtre** : campagne ui complète sur `main`, demandée par le responsable parce que `CRM-110` change
  l'en-tête de tous les écrans — **892/893**, l'unique échec, une preuve trop stricte de `CRM-109` T3, corrigé
  (`e9255249`) et rejoué 10/10. En lecture seule sur la production : révision `8026e90e`, registre à 98, aucune trace de
  refus.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP, arbre de travail propre —
  révision **`e9255249`**, « Migrations appliquées avec succès ».
- **Constat** : `verifier.sh` 26/27 (le même compteur de redémarrage de `kong` et `rest`, antérieur) ; registre à
  **99** ; `plateforme_attentes` à huit colonnes ; `401` sans session.
- **Reste** : l'image `mcp` ; le constat visuel en production des écrans livrés aujourd'hui.

### Troisième fenêtre — migration 100, `CRM-067` T1 à T3, 2026-10-23

- **Instantané** : à la question posée au moment de livrer, le responsable a répondu « Oui, instantané pris » — réponse
  consignée telle quelle, non vérifiée depuis le poste.
- **Avant la fenêtre** : campagnes complètes sur `main` — ui **905/905**, api **1169/1169** — et pgTAP 91 fichiers,
  3897 assertions ; arbre de travail propre.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP — révision **`77b17fa1`**,
  « Migrations appliquées avec succès — cache de schéma rechargé par le runner ».
- **Constat** : `verifier.sh` 26/27 (le même compteur de redémarrage de `kong` et `rest`, antérieur) ; en lecture
  seule, registre à **100** (`0100_activites.sql`), les deux tables présentes, **7** politiques, aucune ligne ; `401`
  sans session sur `card_activities`.
- **Reste** : l'image `mcp` ; le constat visuel du bloc « Activités » en production (une connexion LeLabs réelle est
  requise).

### Quatrième fenêtre — l'image `mcp`, 2026-10-23

- **Instruction** : le responsable a choisi « Oui, livre et reconstruis » — livrer sans migration, puis reconstruire
  l'image `mcp`.
- **Fenêtre** : `scripts/spark/livrer.sh` par les IP, **sans** `--migrate` (aucune migration en attente) — révision
  **`0242d845`** ; puis, dans la cellule, `compose_prod up -d --build --no-deps --wait mcp` (§4 : `up -d` ne
  reconstruit pas une image présente) — « Image p2enjoy-crm-mcp Built », conteneur sain.
- **Constat** : `verifier.sh` 26/27 (le même compteur de redémarrage de `kong` et `rest`, antérieur) ; dans le conteneur,
  le module `crm_mcp.outils.affaires` présent et `opentelemetry-api` 1.45.1 ;
  `https://crm.mcp.lelabs.tech/plateforme` rend `302` vers `https://crm.lelabs.tech/plateforme` (`CRM-102` T6) ; `/mcp`
  sans jeton rend `401`.
- **Ce que la reconstruction emporte** : `CRM-104` T2.a (sept outils de lecture des affaires), les huit outils
  « Recettes » de `CRM-108`, `CRM-102` T6, la revue de sécurité du 2026-10-23.
- **Reste** : le constat du responsable — un assistant connecté qui appelle un outil des affaires ou des recettes.

### Cinquième fenêtre — l'image `mcp`, écriture des affaires, 2026-10-23

- **Instruction** : « deploy every finished fonctionnality » (consigne de boucle du responsable) ; aucune migration,
  donc aucun instantané requis.
- **Fenêtre** : `scripts/spark/livrer.sh` par les IP, sans `--migrate` — révision **`b57de7b5`** ; puis
  `compose_prod up -d --build --no-deps --wait mcp` dans la cellule, sain.
- **Constat** : `verifier.sh` 26/27 (le même compteur antérieur) ; le module `crm_mcp.outils.affaires_ecriture` présent
  dans le conteneur ; `/mcp` sans jeton `401`.
- **Reste** : le constat du responsable — un assistant connecté qui crée ou modifie une affaire.

### 2026-10-24 — l'image `mcp`, structure et recherche (`CRM-104` T1)

- **Instruction** : la consigne de boucle du responsable, livrer chaque fonctionnalité terminée ; aucune migration.
- **Fenêtre** : `scripts/spark/livrer.sh` sans `--migrate` — révision **`20ad7541`** ; puis
  `compose_prod up -d --build --no-deps --wait mcp`, sain.
- **Constat** : `verifier.sh` 26/27 (le même compteur antérieur) ; le module `crm_mcp.outils.structure` présent ;
  `/mcp` sans jeton `401`.
- **Reste** : le constat du responsable, un assistant connecté qui lit l'arborescence ou cherche.

### 2026-10-24 — l'image `mcp`, contacts (`CRM-104` T3)

- **Fenêtre** : `scripts/spark/livrer.sh` sans `--migrate` — révision **`e4f8a8e5`** ; puis
  `compose_prod up -d --build --no-deps --wait mcp`, sain.
- **Constat** : `verifier.sh` 26/27 (le même compteur antérieur) ; le module `crm_mcp.outils.contacts` présent ; `/mcp`
  sans jeton `401`.
- **Reste** : le constat du responsable.

### 2026-10-24 — les organisations (`CRM-114` T1 à T4), migration 101

- **Instruction** : la consigne de boucle du responsable, livrer chaque fonctionnalité terminée ; **instantané de la base
  confirmé par le responsable** avant la migration.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP — révision **`5e55a437`**,
  migration **101** appliquée par le runner, cache de schéma rechargé ; puis
  `compose_prod up -d --build --no-deps --wait mcp` dans la cellule, sain.
- **Constat, en lecture seule** : registre à 101 lignes, la dernière `0101_famille_organizations.sql` ; la contrainte
  `mcp_droits_famille` cite `organizations` ; le module `crm_mcp.outils.organisations` présent ; `/mcp` sans jeton `401` ;
  `/contacts/organisations` servi ; `verifier.sh` 26/27 (le même compteur antérieur).
- **Reste** : le constat du responsable — l'onglet « Organisations », la création et la modification à l'écran ; un
  assistant connecté qui crée une organisation, une fois la case « Organisations » accordée dans l'onglet « Connecteur
  MCP ».

### 2026-10-24 — l'image `mcp`, coûts (`CRM-104` T4)

- **Instruction** : la consigne de boucle du responsable, livrer chaque fonctionnalité terminée ; aucune migration.
- **Fenêtre** : `scripts/spark/livrer.sh` sans `--migrate` — révision **`bf45dc14`** ; puis
  `compose_prod up -d --build --no-deps --wait mcp`, sain.
- **Constat** : `verifier.sh` 26/27 (le même compteur antérieur) ; le module `crm_mcp.outils.budgets` présent ; `/mcp`
  sans jeton `401`.
- **Reste** : le constat du responsable, un assistant connecté qui lit ou ajoute un coût.

### 2026-10-24 — l'image `mcp`, temps passé (`CRM-104` T5)

- **Instruction** : la consigne de boucle du responsable ; aucune migration.
- **Fenêtre** : une première tentative a été refusée par `livrer.sh` — l'arbre portait une modification non poussée
  d'une autre session (`CRM-111` T2) — ; la reconstruction de l'image lancée à sa suite a reconstruit la révision déjà en
  place (`bf45dc14`), sans effet. Seconde tentative, arbre propre : révision **`62654375`**, puis
  `compose_prod up -d --build --no-deps --wait mcp`, sain.
- **Constat** : `verifier.sh` 26/27 (le même compteur antérieur) ; le module `crm_mcp.outils.temps` présent ; `/mcp`
  sans jeton `401`.
- **Reste** : le constat du responsable, un assistant connecté qui saisit du temps.

### 2026-10-24 — l'image `mcp`, objectifs (`CRM-104` T6)

- **Instruction** : la consigne de boucle du responsable ; aucune migration.
- **Fenêtre** : `scripts/spark/livrer.sh` sans `--migrate` — révision **`a95e15f7`** ; puis
  `compose_prod up -d --build --no-deps --wait mcp`, sain.
- **Constat** : le module `crm_mcp.outils.objectifs` présent ; `/mcp` sans jeton `401` ; `verifier.sh` 25/27 — le
  compteur antérieur, et une révision comparée au `HEAD` local qu'une autre session venait d'avancer d'un commit de
  documentation seule (`88caf34f`), sans code livrable.
- **Reste** : le constat du responsable, un assistant connecté qui lit ou compose un canevas.

### 2026-11-20 — la migration 192, la webapp, l'image `mail-sync`, le manuel (`CRM-157`, `CRM-158`)

- **Instruction** : « Oui, livrer maintenant » (décision 956), après la campagne complète à `5c5bd641` sur base remise à
  zéro et le correctif de la preuve `corps-html` (`bda32430`), rejoué ; verrou pris avant la campagne (`5c5bd641`).
- **Avant la fenêtre** : `sauvegardes/avant-0192-20261120T103851Z.dump` (6,0 Mo, 3 543 entrées relues). La file d'envoi
  relue en lecture seule : un seul envoi `queued`, celui de Thomas du 2026-11-19 13:46 UTC ; ses deux autres, annulés par
  lui le 2026-11-20.
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 3df3bd7e… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migration 192 ; puis `mail-sync` reconstruit (`--build`), sain ; manuel publié (594 fichiers).
- **Constat, en lecture seule** : registre à **190** lignes, `max` = `0192_domaine_absent_envoi.sql` ; `index-B_4CryHK.js`
  servi ; `HEAD` à `3df3bd7e` ; journal de `mail-sync` : `outbox_loop_started` (intervalle 30), puis `envoi_reussi` et
  `outbox_flushed` (`reserved 1, sent 1`) deux secondes après — **le premier envoi de la production**, celui de Thomas,
  `sent` à 10:39:47 UTC ; `verifier.sh --revision` **35/36** (INC-277), le contrôle de la file d'envoi « OK ».
- **Reste au responsable** : les constats des §2.62 à §2.64 — un envoi réel qui part seul, le formulaire dans un espace sans
  domaine (à constater sur un espace de test, la production ayant désormais son domaine), le guide à huit étapes.


### 2026-11-20, le soir — la clé de l'assistant IA remplacée (`CRM-141`)

- **Instruction** du responsable : réémettre la clé, la poser en développement, la proposer à la cellule, l'accepter en
  console pour le seul Spark `crm`, redémarrer et constater.
- **Avant** : base de la passerelle LLM sauvegardée (`gateway.pre-reissue-crm-20261120.db`) ; secret de « internal-crm »
  réémis par la passerelle ; proposé dans `/run/spark/secrets.?`.
- **Console** (API locale du plan de contrôle sur la Forge) : proposition `secrets` du Spark `crm` acceptée, la ligne cochée
  secret — `imported`/`replaced` : `OLLAMA_API_KEY`, proposition vidée ; le secret lu et renvoyé sur la Forge même, jamais
  sorti. Empreinte de `/run/spark/secrets` relue égale à celle de la passerelle.
- **Redémarrage** : `functions` recréé depuis l'environnement fusionné de la cellule (`compose_prod up -d --no-deps --wait
  functions`), sain ; la cellule entière n'est pas redémarrée — un conteneur garde l'environnement de sa création.
- **Constat, en lecture seule** : passe des pastilles `evalues: 5, echecs: 0, simulee: false` ; la passerelle journalise
  `200` sur `/api/chat` pour « internal-crm » ; `mail_label_evaluations` : 10 `done`, 225 `pending` (le stock accumulé
  depuis le 2026-11-12, rattrapé par la passe) ; `verifier.sh --revision 3df3bd7e` **35/36** (INC-277).
- **Reste au responsable** : le constat de `CRM-141` dans l'inbox (pastilles posées par le modèle).

### 2026-11-21 — les migrations 193 et 194, la webapp, l'image `mcp`, le manuel (`CRM-159`, `CRM-160`)

- **Instruction** : « Oui, livrer maintenant » (décision 962), après la campagne complète à `35f268be` (INC-342 seule) et
  les captures observées (`dd9ac2c3`) ; verrou `158c4d1e`.
- **Avant la fenêtre** : `sauvegardes/avant-0193-20261121T081813Z.dump` (6,2 Mo, 3 528 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision dd9ac2c3… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 193 et 194, image `mcp` reconstruite dans la fenêtre (elle porte `hidden_mails`), saine ; manuel publié
  (596 fichiers).
- **Constat, en lecture seule** : registre à **192** lignes, `max` = `0194_concerne_reponses_affaire.sql` ; Spam seule
  cachée ; `concerns_me` lit `card_placements` ; `index-CHZfFhR0.js` servi ; `HEAD` à `dd9ac2c3` ; `verifier.sh --revision`
  **35/36** (INC-277).
- **Reste au responsable** : les constats des §2.65 et §2.66 — les 16 mails Spam masqués sous la mention, Spam activée qui
  les montre ; une réponse reçue dans une affaire visible dans « Seulement moi ».

### 2026-11-21, le soir — les migrations 195 à 199, la webapp, `functions`, le manuel (`CRM-161` T1 et T2, `CRM-162`, INC-364, `CRM-163`)

- **Instruction** : « Oui, livrer maintenant » (décision 977), après deux campagnes complètes — la première a trouvé trois
  défauts produits de `CRM-161` (décisions 974 à 976), la seconde n'a laissé qu'INC-342 et des verts rejoués seuls ; captures
  observées (`377ac6e5`) ; verrou `c2670b30`, élargi (décision 973).
- **Avant la fenêtre** : slug de l'unique espace relu (`crm`, hors des réservés) ; `sauvegardes/avant-0195-20261121T222217Z.dump`
  (6,2 Mo, 3 544 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 377ac6e5… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 195 à 199 ; puis `docker restart p2enjoy-functions` (sources montées), sain ; manuel publié (604 fichiers).
- **Constat, en lecture seule** : registre à **197** lignes, `max` = `0199_bail_passe_pastilles.sql` ; `cron.job` appelle toujours
  `select app.pastilles_reveiller();`, qui vise `http://functions:9000/ia/pastilles/evaluer` ; bail libre ; les 17 évaluations
  `pending` portent toutes sur des mails supprimés, que la passe écarte — aucune passe à observer avant le prochain mail reçu ;
  `/`, `/inbox` et `/crm/inbox` rendent `200` ; `index-CYoKL-SE.js` servi ; `verifier.sh --revision` **35/36** (INC-277).
- **Reste au responsable** : les constats des §2.67 à §2.72 — l'inbox sous `/crm/…` et ses anciennes adresses redirigées ; le bloc
  « Tracks » de Plateforme ▸ Espaces ; sur une journée, aucun `edge_request_failed` de `ia` et la voie `_ia-pastilles` au journal.

### 2026-11-24 — l'image `mcp` et la webapp (`CRM-164` ; les deux relevés de `CRM-161` T3.a)

- **Instruction** : « Oui, livrer maintenant » (décision 984), après la campagne complète à `c39bd5cd` (INC-342 et verts rejoués
  seuls ; deux preuves corrigées sans code produit, `b1946607`) et les captures observées (`4d836b4e`) ; verrou `c39bd5cd`.
- **Avant la fenêtre** : `sauvegardes/avant-crm164-20261124T085506Z.dump` (6,9 Mo, 3 608 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 4d836b4e… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, aucune migration ; l'image `mcp` **n'a pas été reconstruite par la fenêtre** (elle datait du 2026-11-21) : reconstruite
  ensuite par `compose_prod up -d --build --no-deps --wait mcp`, saine, volume `mcp-etat` conservé ; manuel publié (604 fichiers).
- **Constat, en lecture seule** : registre à **197** lignes (inchangé) ; l'image `mcp` porte `renouvellement_rejoue` ;
  `https://crm.mcp.lelabs.tech/sante` et `/pret` rendent `200` ; `index-5oYLKvU3.js` servi ; `HEAD` à `4d836b4e` ;
  `verifier.sh --revision` **35/36** (INC-277).
- **Reste au responsable** : un long travail ChatGPT qui va au bout sans reconnexion ; des lignes `protocole_erreur` au journal,
  sans jeton ni adresse ; sur un téléphone, les non-lus de chaque espace dans le menu (sans effet tant qu'il n'y a qu'un espace).

### 2026-11-24, le soir — la migration 200, l'image `mcp`, la webapp, le manuel (`CRM-165`, `CRM-161` T3.a, INC-365)

- **Instruction** : « Oui, livrer maintenant » (décision 987), après la campagne complète à `a50c3e43` (INC-342 et verts
  rejoués seuls, aucun défaut du lot) et les captures observées (`3e0bdc47`) ; verrou `6507c86b`.
- **Avant la fenêtre** : `sauvegardes/avant-0200-20261124T192953Z.dump` (7,1 Mo, 3 608 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 3e0bdc47… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migration 200 ; puis l'image `mcp` reconstruite explicitement après la 200 (`compose_prod up -d --build --no-deps
  --wait mcp`), saine, `mcp-etat` conservé ; manuel publié (606 fichiers).
- **Constat, en lecture seule** : registre à **198** lignes, `max` = `0200_consignes_connecteur.sql` ; journal de `mcp` :
  `socle_publie`, longueur 3 369 ; `connector_instructions.base` de 3 369 caractères, publiée à 19:30:53, texte de la plateforme
  vide ; `/sante` et `/pret` à 200 ; `index-fIR2mR_o.js` servi ; `verifier.sh --revision` **35/36** (INC-277).
- **Reste au responsable** : Plateforme ▸ Connecteur MCP — écrire un texte, Enregistrer, le journal de la plateforme dit
  « Consignes du connecteur modifiées » sans le texte, un assistant reconnecté le reçoit après les consignes fixes ; le
  squelette du bloc « Relance automatique » ; le filtre « Espace » (invisible tant qu'il n'y a qu'un espace).
- **Retour arrière** : vider le texte des consignes avant de revenir à une webapp antérieure (§2.77).

### 2026-11-24, tard — la webapp et le manuel (`CRM-161` T3.b)

- **Instruction** : « Oui, livrer maintenant » (décision 988), après la campagne complète à `797802d2` (INC-342 et verts rejoués
  seuls, aucun défaut du lot) et les captures observées (`ff2804ee`) ; verrou `d3809b6b`.
- **Avant la fenêtre** : `sauvegardes/avant-crm161t3b-20261124T221510Z.dump` (7,1 Mo, 3 627 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision ff2804ee… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, aucune migration ; manuel publié (606 fichiers).
- **Constat, en lecture seule** : registre à **198** lignes (inchangé) ; `index-DaTXuXtw.js` servi ; `HEAD` à `ff2804ee` ;
  `verifier.sh --revision` **35/36** (INC-277).
- **Reste au responsable** : rien de visible tant que la production n'a qu'un espace ; à deux espaces, l'espace de provenance et
  le filtre « Espace » sur Rentabilité, Coûts, Ma journée, le carnet, les objectifs, la cloche et la recherche.

### 2026-12-10, la nuit — les migrations 215 et 216, `mail-sync` à 512 Mio, `mcp`, `functions`, la webapp, le manuel (`INC-393`, `INC-286` lot 6)

- **Instruction** : la décision 1169 (lot vert, livré sans demander).
- **Avant** : `sauvegardes/avant-0215-0216-20261210T045722Z.dump` (3 758 entrées relues) ; lecture seule : révision `889d76af`,
  registre 211, les cinq anciens noms présents, aucun envoi `sending`, colonnes de la 0215 absentes, 472 messages.
- **Fenêtre** : `mail-sync` arrêté (§2.100 geste 3) ; `livrer.sh --revision 9c2d65f6… -- --migrate --instantane-verifie` — le runner :
  0215 appliquée, puis 0216 (« INC-286 lot 6 : 42 fonctions publiques renommées, huit reprises »), « 2 fichier(s) appliqué(s) » ;
  aussitôt `up -d --build --force-recreate --no-deps --wait mail-sync mcp` (sains ; plafond relu : `536870912`) puis `functions` recréée ;
  manuel publié (620 fichiers).
- **Constat, en lecture seule** : registre **213** sous `app.applied_migrations`, 0215 et 0216 en mode `application` (tranche 5c constatée,
  §2.97) ; 0 ancien nom, les noms anglais présents ; colonnes `body_skip_reason` et `raw_size_bytes` présentes, 0 message trop volumineux ;
  aucun envoi `sending` ; consignes du connecteur citant `body_skip_reason` ; `verifier.sh --revision` **36/36**.
- **Relevé, ANTÉRIEUR au lot** : la boîte entrante est en `error` depuis le **2026-12-02 02:46 UTC** (`host_unreachable`) ; depuis le
  conteneur, le nom se résout mais le port 993 **refuse la connexion** (`ECONNREFUSED`) : le serveur IMAP distant ne répond plus. Aucun
  courrier relevé depuis le 2 décembre. Hors du CRM : à regarder par le responsable (serveur de messagerie, pare-feu).
- **Reste** : le constat d'usage du responsable (§2.98 geste 3, §2.100 geste 9) ; la boîte entrante.

### 2026-12-01, le matin (2) — le runner des migrations à un seul nom (`INC-286` lot 5, tranche 5c)

- **Instruction** : la décision 1116 — le constat d'usage de 5b favorable (le responsable : « everything is fine ») ; 5c livrée seule,
  sans demander.
- **Avant** : lecture seule, `app.applied_migrations` présente, `app.migrations_appliquees` absente (§2.97 geste 1) ;
  `sauvegardes/avant-5c-20261201T055333Z.dump` (3 766 entrées relues).
- **Fenêtre** : `livrer.sh --revision 889d76af… -- --migrate --instantane-verifie` ; le runner : « registre de 211 fichier(s) ; 0 à
  appliquer », « 0 fichier(s) appliqué(s) avec succès » ; rien d'autre redémarré.
- **Constat** : registre à 211, ancien nom absent ; `REVISION` = `889d76af` ; `verifier.sh` **35/36** (`realtime`, INC-277).
- **Reste** : le premier passage qui applique une migration (la `0215`, lot 6) l'inscrit sous `app.applied_migrations` (§2.97 geste 3) ;
  le retrait de `CRM_SUPERADMINS_INITIAUX` par le responsable (§2.96 geste 8).

### 2026-12-01, le matin — la migration 214, la fonction `session`, les images `mcp` et `mail-sync`, la webapp, le manuel, le recompte d'`INC-383` (`INC-286` lot 5b, `INC-383`, `INC-392`)

- **Instruction** : la décision 1112 (lot vert, livré sans demander) ; le recompte de production sur la décision 1085 du responsable ;
  geste 0 (`CRM_INITIAL_SUPERADMINS`) posé par le responsable avant la fenêtre et relu en lecture seule (présente, égale à l'ancienne).
- **Avant la fenêtre** : `sauvegardes/avant-0214-20261201T051737Z.dump` (8,2 Mo, 3 758 entrées relues) ; lecture seule : registre à
  210 sous `app.migrations_appliquees`, `app.applied_migrations` absente ; `sessions_sso` 2 ; `admission_refus` vide. L'onglet connecté
  du geste 2 n'a pas été ouvert (livraison de nuit, sans demander) : le geste 7 le remplace par le constat du responsable.
- **Fenêtre** : `livrer.sh --revision 43bca0ad… -- --migrate --instantane-verifie` — migrations appliquées avec succès, webapp bâtie dans
  la cellule ; aussitôt `compose_prod up -d --force-recreate --wait functions` (fonction `session` nouvelle, sain), puis
  `up -d --build --wait mcp mail-sync` (sains) ; manuel publié (619 fichiers, 0 retiré).
- **Constat, en lecture seule** : registre à **211** sous `app.applied_migrations`, `0214` en mode `application` ;
  `app.migrations_appliquees` n'existe plus ; `sso_sessions` **2** (égal à l'avant), `admission_refusals` 0 ; **aucun ancien nom** dans
  les corps de fonctions de `public` et `app` (0) ; `CRM_INITIAL_SUPERADMINS` présente et non vide dans `functions` et `mcp` (longueur
  seule lue) ; `verifier.sh --revision` **35/36** (`realtime`, INC-277).
- **Recompte d'`INC-383` (§2.93 bis geste 3)**, par la fonction `recompter` (conteneur à part, 384 Mio ; hôte : 5,8 Gio disponibles) :
  3.0 code 0 ; 3.1 `sauvegardes/avant-recompte-INC383-20261201T052048Z.dump` ; 3.2 un compte entrant, la boîte système, avec secret ;
  3.3 T0 `2026-12-01 05:20:56` UTC, 88 pièces sur 49 messages ; 3.4 simulation **code 0** : 17 239 messages relus (14 564 sans pièce,
  2 628 jamais relevés, 47 complets, **0 avec écart**, 5 de plus de 20 Mio ignorés), pointe 212 Mio ; rejouée à `--taille-max-mio 30` :
  code 0, 0 écart, 2 de plus de 30 Mio ignorés, pointe 267 Mio. 3.5 : **rien à réparer** ; 3.6 à 3.8 sans objet. Les deux messages de
  plus de 30 Mio relèvent d'`INC-393` (borne de taille de la relève).
- **Reste** : le constat d'usage du responsable (§2.96 geste 7 : une session ouverte se prolonge, une connexion neuve aboutit,
  « Réglages ▸ Membres », « Plateforme ▸ Attentes ») ; puis le retrait de `CRM_SUPERADMINS_INITIAUX` (geste 8) ; la tranche 5c (§2.97),
  livraison à part.

### 2026-11-30, l'après-midi — les migrations 212 et 213, la fonction `ai`, les images `mcp` et `mail-sync`, la webapp, le manuel (`INC-286` lots 3 et 4, `INC-383`, runner 5a)

- **Instruction** : la décision 1094 (lot vert, livré sans demander) ; le recompte de production sur la décision 1085 du responsable.
- **Avant la fenêtre** : `sauvegardes/avant-0212-0213-20261130T141653Z.dump` (8,1 Mo, 3 741 entrées relues) ; lecture seule :
  registre à 208 ; `saisies_temps` 67 et `couts_personnel` 3 avec l'empreinte de leurs lignes ; suggestions 3 (abandonnées), révisions 4,
  `last_error` `delai_depasse` 1, défaut `noeud_deja_au_catalogue`, clés de proposition françaises, secret `p2enjoy-pastilles-dispatch`
  — toutes valeurs connues de la 0213.
- **Fenêtre** : `livrer.sh --revision b4fdd548… -- --migrate --instantane-verifie` — le runner à double nom : « registre lu sous le nom
  app.migrations_appliquees ; registre de 208 fichier(s) ; 2 à appliquer », 0212 puis 0213 appliquées ; webapp bâtie dans la cellule ;
  puis `compose_prod up -d --no-deps --force-recreate --wait functions` (fonction `ai`) et `up -d --build --no-deps --wait mcp mail-sync`
  (sains) ; manuel publié (619 fichiers).
- **Constat, en lecture seule** : registre à **210**, 0212 et 0213 en mode `application` aux empreintes des fichiers (tranche 5a
  constatée) ; `time_entries` 67 et `staff_costs` 3, empreintes des lignes ÉGALES à celles d'avant ; `saisies_temps` et
  `suggestions_ia` absentes ; suggestions converties (steps/workflow, abandoned) ; `last_error` `timeout` 1 ; clés anglaises ; secret
  `p2enjoy-labels-dispatch` ; un seul corps cite un ancien nom, dans la CLÉ d'un verrou consultatif de `app.time_entries_enforce_cap`
  (identique en développement, question posée à 30) ; `deposit-failure` 404 ; `index-DFqBcgDs.js` servi ; `verifier.sh --revision`
  **35/36** (`realtime`, INC-277).
- **Recompte d'`INC-383` (§2.93 bis geste 3)** : 3.0 code 0 ; 3.1 `sauvegardes/avant-recompte-INC383-20261130T141943Z.dump` ; 3.2 un
  compte (la boîte système) ; 3.3 T0 = 14:19:44 UTC, 85 lignes, 46 messages ; **3.4 code 137** — l'outil, lancé par `docker exec` dans
  le conteneur du service (limite 256 Mio), tué par le noyau (`OOMKilled=true`), service sain et non redémarré, **rien d'écrit** ;
  geste arrêté comme la procédure le veut, correction confiée à dd, à rejouer.
- **Reste au responsable** : les constats d'usage des §2.93 (le temps, le coût du personnel) et §2.94 (l'assistant IA).

### 2026-11-30, la nuit — seize empreintes réinscrites (INC-374), la migration 211, la webapp, le manuel (`INC-286` lot 2)

- **Instruction** : la décision 1079 (lot vert, livré sans demander) ; l'écriture des empreintes au registre de production sur
  instruction explicite du responsable (décisions 1050 (1), 1056 et 1066).
- **Avant la fenêtre** : `sauvegardes/avant-inc374-0211-20261130T034053Z.dump` (7,9 Mo, 3 741 entrées relues) et la copie du
  registre seul `sauvegardes/registre-avant-inc374-20261130T034053Z.sql` (§2.91 geste 0) ; lecture seule : registre à 207, les
  seize empreintes égales aux « anciennes » du contrat (16/16) ; `plateforme_journal` 7 lignes (attente_inscrite 3, espace_modifie 1,
  mcp_droits_poses 1, membre_pose 1, superadmin_amorce 1), toutes leurs clés de détail connues de la 0211 ; 1 superadministrateur.
- **Fenêtre** : §2.91 geste 2 — le script joué en une transaction (`psql --single-transaction --set ON_ERROR_STOP=1`) : `DO`, relu :
  0 empreinte « ancienne », 16 « nouvelles », registre toujours à 207 ; puis `livrer.sh --revision 7cc4d8ea… -- --migrate
  --instantane-verifie` — la 211 appliquée, la webapp bâtie dans la cellule ; manuel publié (619 fichiers).
- **Constat, en lecture seule** : registre à **208**, `max` = `0211_plateforme_anglais.sql` ; `plateforme_journal` absente,
  `platform_events` présente, mêmes comptes par action (invitation_created 3, workspace_updated 1, mcp_grants_set 1, member_set 1,
  superadmin_bootstrapped 1), clés converties ; 1 superadministrateur ; aucun corps de fonction ne cite un ancien nom ;
  `index-BOo2LcyW.js` servi ; `verifier.sh --revision` **35/36** (`realtime`, INC-277).
- **Reste au responsable** : §2.92 geste 6 — « Plateforme ▸ Journal » : les entrées d'avant se lisent ; créer puis supprimer un
  espace d'essai, poser puis retirer un membre ; « Superadministrateurs » et « Utilisateurs » s'ouvrent.

### 2026-11-29, le soir — la migration 210, la webapp, l'image `mcp`, le manuel (`CRM-130` T2 à T5, les couloirs du board)

- **Instruction** : la décision 1068 (lot vert, livré sans demander, sous l'objectif du responsable), après la campagne complète à
  `86c721d75` et le rejeu seul de ses rouges sur base remise à zéro.
- **Avant la fenêtre** : `sauvegardes/avant-0210-20261129T204018Z.dump` (7,9 Mo, 3 738 entrées relues) ; registre à 206 ; aucun
  couloir en production.
- **Fenêtre** (§2.90, dans son ordre) : `SPARK_HOTES_CONNUS=… livrer.sh --revision a052796a… -- --migrate --instantane-verifie` — la
  migration 210 d'abord, puis la webapp bâtie dans la cellule ; puis `compose_prod up -d --build --no-deps --wait mcp` (sain) ; manuel
  publié (619 fichiers).
- **Constat, en lecture seule** : registre à **207** lignes, `max` = `0210_couloirs_lecture_par_ensemble.sql` ; la lecture par
  ensemble présente ; `index-nk3Yvtmz.js` servi ; `/sante` du connecteur 200 ; `verifier.sh --revision` **35/36** (`realtime`, INC-277).
- **Reste au responsable** : le constat d'usage — sur un board, « Couloirs » : créer un couloir par règle et un par sélection, replier,
  importer ; depuis son assistant, `crm_lane_list` et `crm_lane_create`.

### 2026-11-29, la nuit — les migrations 208 et 209, l'image `mcp`, la webapp, le manuel (`INC-286` lot 1, `CRM-130` T1, `INC-311` a)

- **Instruction** : la décision 1035 (lot vert, livré sans demander, sous l'objectif du responsable), après la campagne complète à
  `70bf3608` et le rejeu de ses rouges, seuls, sur base remise à zéro.
- **Avant la fenêtre** : `sauvegardes/avant-0208-20261129T013341Z.dump` (7,8 Mo, 3 645 entrées relues) ; §2.88 geste 2, en lecture
  seule : 26 droits (9 familles × consulter/ajouter/modifier, `structure` sans modifier), journal `ok` 16 158, `erreur` 71,
  `refus_crm` 108 ; 2 comptes.
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision ce1a65d6… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 208 puis 209 ; puis `compose_prod up -d --build --no-deps --wait mcp` (sain) ; manuel publié (609 fichiers).
- **Constat, en lecture seule** (§2.88 geste 6, §2.89 geste 3) : registre à **206** lignes, `max` = `0209_couloirs.sql` ; les 26 droits
  retrouvés un pour un par la table de correspondance (affaires→cards, recettes→revenues, temps→time, objectifs→goals,
  messagerie→mail ; consulter→read, ajouter→create, modifier→update) ; `outcome` `ok` 16 158, `error` 71, `crm_denied` 108 ;
  2 comptes ; aucune fonction ne cite plus `mcp_droits|journal|comptes` ; `public.lanes` et `lane_create(…)` présents ; `/sante`
  et `/pret` du connecteur rendent 200 ; `index-CS_klJR8.js` servi ; `verifier.sh --revision` **35/36** (`realtime`, INC-277).
- **Reste au responsable** : §2.88 geste 7 — se reconnecter au connecteur depuis son assistant, constater ses outils et ses droits
  inchangés, et la matrice de « Plateforme ▸ Connecteur MCP » en anglais côté données (libellés français à l'écran).

### 2026-11-28, le soir — la migration 207, `functions` recréée, la webapp, le manuel (`CRM-166`, l'assistant IA de l'inbox)

- **Instruction** : la décision 1015 (lot vert, livré sans demander, sous l'objectif du responsable), après la campagne complète
  à `c9f4f073` le 2026-11-26 et le rejeu du 2026-11-28 (le correctif de preuve `1c4968f4`).
- **Avant la fenêtre** : `sauvegardes/avant-0207-20261128T190554Z.dump` (7,8 Mo, 3 636 entrées relues) ; registre à 203.
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision a297907d… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migration 207 ; puis `compose_prod up -d --no-deps --force-recreate --wait functions` (§2.87 geste 2, sain) ; manuel
  publié (609 fichiers). L'image `mcp` est inchangée dans ce lot.
- **Constat, en lecture seule** : registre à **204** lignes, `max` = `0207_assistant_inbox.sql` ; `index-D061TzYZ.js` servi ;
  `HEAD` à `a297907d` ; `GET /functions/v1/ia/etat` sans session rend `401` (la route existe et refuse l'anonyme) ;
  `verifier.sh --revision` **35/36** (le redémarrage unique de `realtime`, antérieur à la fenêtre, INC-277).
- **Reste au responsable** : le constat d'usage du §2.87 geste 5 — cocher deux conversations, ouvrir la bulle, demander un plan
  au vrai modèle (qualité et durée), « Accepter le plan », « Tout accepter ».

### 2026-11-26, le matin — les migrations 203, 204 et 206, la webapp, l'image `mcp`, le runner, le manuel (`CRM-161` T3.d à T5, `INC-216`, `INC-361`, `INC-342`, `INC-318`)

- **Instruction** : la décision 1003 (lot vert, livré sans demander, sous l'objectif du responsable), après la campagne complète
  à `411cfe37` et le rejeu après les correctifs de preuve `82c421b7` (décision 1002).
- **Avant la fenêtre** : lecture §2.81 geste 1 — 0 couple personne × jour au-delà de 420 minutes ; `sauvegardes/avant-0203-20261126T044710Z.dump`
  (7,3 Mo, 3 627 entrées relues).
- **Premier essai, à `67eb7d6e`** : interrompu au build de la webapp dans la cellule, avant toute écriture — la garde `prebuild`
  d'INC-177 exigeait `bash`, absent de `node:24-alpine` (INC-372, corrigée par `66a7bb3a`) ; `REVISION` inchangée.
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 66a7bb3a… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 203, 204 et 206 ; puis `compose_prod up -d --build --no-deps --wait mcp` (sain) ; manuel publié (608 fichiers).
- **Constat, en lecture seule** : registre à **203** lignes, `max` = `0206_digest_mentions_organisation.sql` ; `index-dPS-0TXh.js`
  servi ; `HEAD` à `66a7bb3a` ; `verifier.sh --revision` **35/36** (le redémarrage unique de `realtime`, antérieur à la fenêtre, INC-277).
- **Reste au responsable** : les constats des §2.81 à §2.86 — le fuseau de l'espace (Réglages, et les heures des e-mails rendus à
  Paris), les mentions d'organisation dans le résumé quotidien ; à deux espaces, le Pilotage et la saisie du temps de tous les espaces.

### 2026-11-25, le soir — les migrations 201 et 202, la webapp, le manuel (`CRM-161` T3.c), et `rest` recréé (INC-277)

- **Instruction** : la décision 993 (lot vert, livré sans demander, sous l'objectif du responsable) ; la livraison attendait depuis
  00:50 UTC que la Forge accepte de nouveau la clé SSH (maintenance de la Forge) ; accès revenu à 21:21 UTC.
- **Avant la fenêtre** : `sauvegardes/avant-0201-20261125T212143Z.dump` (7,3 Mo, 3 627 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision e550be2d… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 201 et 202 ; puis `compose_prod up -d --force-recreate --no-deps --wait rest` (décision 992, INC-277) :
  sain, compteur de redémarrages à 0 ; manuel publié (606 fichiers).
- **Constat, en lecture seule** : registre à **200** lignes, `max` = `0202_temps_valorise_espace.sql` ; `index-DUE75ltc.js` servi ;
  `HEAD` à `e550be2d` ; `verifier.sh --revision` **35/36** — le contrôle des redémarrages ne porte plus sur `rest` mais sur
  `realtime` (1 redémarrage, consécutif à la recréation de `rest`).
- **Reste au responsable** : rien de visible tant que la production n'a qu'un espace (la colonne et le filtre « Espace » des
  organisations et du rapport de temps).
### 2026-11-19 — les migrations 188 à 191, la webapp, l'image `mcp`, le manuel (`CRM-153`, `CRM-155`, `CRM-156`)

- **Instruction** : « Oui, livrer maintenant » (décision 950), après la campagne complète à `45a6ab5b` sur base remise à
  zéro et quatre correctifs de tests (`c289dce4`, `dbfd8e9b`), rejoués ; verrou pris avant la campagne (`9dd81fee`).
- **Avant la fenêtre** : `sauvegardes/avant-0188-20261119T132041Z.dump` (5,0 Mo, 3 367 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 39662806… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 188 à 191 ; puis `mcp` reconstruit (`--build`), sain ; manuel publié (591 fichiers).
- **Constat, en lecture seule** : registre à **189** lignes, `max` = `0191_preference_transfert_mails.sql` ;
  `index-BaBd0Cdn.js` servi ; `HEAD` à `39662806` ; `verifier.sh --revision` **34/35** (INC-277).
- **Relevé au passage, hors du lot** : l'espace `crm` n'a **pas de domaine entrant** (`workspaces.inbound_domain` nul) ;
  `queue_outbound_email` refuse alors tout envoi (`card_not_available`) — aucun mail n'est jamais parti de la production
  (`mail_outbox` vide). Geste du responsable : Plateforme ▸ Espaces ▸ « Modifier », domaine entrant et préfixe (§2.2).
- **Reste au responsable** : les constats des §2.58 à §2.61 — catégories et commentaires d'une organisation, les filtres
  rapides par pastilles, les actions groupées, le transfert, le blocage d'un expéditeur (sans bloquer d'adresse réelle) et
  les contacts depuis l'inbox.

### 2026-11-18 (seconde fenêtre) — les migrations 186 et 187, la webapp, l'image `mcp`, le manuel (`CRM-152`, `CRM-154`)

- **Instruction** : « Oui, livrer maintenant » (décision 941), après la campagne complète à `3803ca0d` sur base remise à
  zéro, deux correctifs de tests (`b102915d`, `3c27ac47`) et le correctif du tableau des organisations demandé par la
  décision 940 (`249813f1`), rejoué ; verrou pris avant la campagne (`3803ca0d`).
- **Avant la fenêtre** : `sauvegardes/avant-0186-20261118T093854Z.dump` (4,7 Mo, 3 358 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 249813f1… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 186 et 187 ; puis `mcp` reconstruit (`--build`), sain ; manuel publié (576 fichiers).
- **Constat, en lecture seule** : registre à **185** lignes, `max` = `0187_reorganiser_channels.sql` ; `organization_list`,
  `organization_tracks` et `reorder_channels` présentes ; `index-D9I9PlI9.js` servi ; `HEAD` à `249813f1` ;
  `verifier.sh --revision` **34/35** (INC-277).
- **Reste au responsable** : les constats des §2.55 à §2.57 — la liste des organisations (recherche, filtre par track,
  « avec recettes », tri, « Afficher plus », la colonne et la ligne « Tracks »), `crm_organization_list` depuis l'assistant,
  et la réorganisation des channels depuis la barre d'onglets d'un track (poignées, clavier) et par « Réorganiser ».

### 2026-11-18 — la migration 185, l'image `mcp`, la webapp, le manuel (`CRM-148`, `CRM-149`, `CRM-150`, `CRM-151`)

- **Instruction** : « Oui, livrer maintenant » (décision 937), après la campagne complète à `57d93f7e` et le correctif du
  pgTAP 0173 de `CRM-149` (`499cb253`) ; verrou élargi avant elle (`91d299b5`).
- **Avant la fenêtre** : `sauvegardes/avant-0185-20261118T004726Z.dump` (4,6 Mo, 3 332 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 499cb253… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migration 185 ; puis `mcp` reconstruit (`--build`), sain ; manuel publié (574 fichiers).
- **Constat, en lecture seule** : registre à **183** lignes, `max` = `0185_prompts_connecteur.sql` ; 5 prompts dans l'unique
  espace ; `index-DU2KLNsA.js` servi ; `HEAD` à `499cb253` ; `verifier.sh --revision` **34/35** (INC-277).
- **Reste au responsable** : les constats des §2.49 à §2.54 — l'infobulle épinglée, les prompts proposés par l'assistant et
  Réglages ▸ Prompts du connecteur, un refus du CRM journalisé « Refusé par le CRM », « Supprimer ici » et « Supprimer
  partout ».

### 2026-11-12 — migrations 183 et 184, la fonction `ia`, l'image `mcp`, la webapp, le manuel (`CRM-141`)

- **Instruction** : « Oui, laisser la passe tourner » (décision 927), après la campagne complète à `8e562148` sans défaut
  du lot ; verrou pris avant elle (`ba8dceb7`).
- **Avant la fenêtre** : `sauvegardes/avant-0183-20261112T001349Z.dump` (3,1 Mo, 3 264 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 1ccc1fbb… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 183 et 184 ; puis `functions` recréé (`--force-recreate`, la route `pastilles/evaluer`) et `mcp`
  reconstruit ; manuel publié (570 fichiers).
- **Constat, en lecture seule** : registre à **182** lignes, `max` = `0184_cadence_pastilles.sql` ; 9 pastilles ; 49
  évaluations `pending` ; `p2enjoy-pastilles-evaluation` (`* * * * *`) active ; `index-DxzH7Kpc.js` servi ; `HEAD` et
  `REVISION` à `1ccc1fbb`, `git status` vide ; `verifier.sh --revision` **34/35** (INC-277).
- **La clé de production est refusée** : `functions` journalise `passe_pastilles`, raison `cle_refusee`, `simulee: false`.
  Aucune évaluation n'aboutit ; la passe espace ses essais. **Reste au responsable** : une clé valide chez LeLabs (dans la
  cellule, `OLLAMA_API_KEY`, puis `functions` recréé), et les constats des §2.46 à §2.48.

### 2026-11-11 (seconde fenêtre) — migrations 179 à 182, images `mail-sync` et `mcp`, webapp, manuel (`CRM-134`, `CRM-138`, `CRM-140`)

- **Instruction** : « Oui, sans instantané » (décision 925), après la campagne complète à `a6717431` sans défaut du lot ;
  verrou pris avant elle (`3acbdc4f`).
- **Avant la fenêtre** : `sauvegardes/avant-0179-20261111T134024Z.dump` (3,0 Mo, 3 217 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 08cc9091… -- --migrate --instantane-verifie` — webapp bâtie dans la
  cellule, migrations 179 à 182 ; puis `mail-sync` et `mcp` reconstruits (après la 180 et la 182) ; manuel publié (565
  fichiers).
- **Constat, en lecture seule** : registre à **180** lignes, `max` = `0182_espace_message_corbeille.sql` ; `content_id`
  présente ; `delete_message`, `restore_message`, `mailbox_trash_permitted`, `trashed_message_workspace` présentes ;
  `mail-sync` au niveau INFO seul ; `index-CIP2Pw22.js` servi ; `HEAD` et `REVISION` à `08cc9091`, `git status` vide ;
  `verifier.sh --revision` **34/35** (INC-277).
- **Reste au responsable** : les constats des §2.43 à §2.45.

### 2026-11-11 — migrations 172 à 178, `clamav`, images `mail-sync` et `mcp`, `functions`, webapp, Caddy, manuel ; la première livraison par condensé (`CRM-133`, `CRM-136`, `CRM-137`, `CRM-139`, `CRM-143` à `CRM-147`)

- **Instruction** : « Oui, sans instantané » (décision 922), après la campagne complète à `ad14e3bd` et la correction de ses
  deux défauts (`5fd128b7`, `8ada0ab9`), revérifiées sur une extraction propre ; le responsable a choisi de livrer sur 8 Go
  (§2.35) et d'épingler la clé de GitHub dans un fichier de `spark-docker` (§2.42).
- **Avant la fenêtre** : preuve `freshclam` (§2.35, geste 1) ; clé d'hôte épinglée et `git ls-remote` constaté ;
  `sauvegardes/avant-0172-20261111T092515Z.dump` (2,9 Mo, 3 160 entrées relues).
- **Fenêtre** : `SPARK_HOTES_CONNUS=… livrer.sh --revision 8ada0ab9… -- --migrate --instantane-verifie` — conversion de
  `/srv/crm` en clone, webapp bâtie dans la cellule, migrations 172 à 178 ; puis `clamav` (`--wait`), `mail-sync` et `mcp`
  reconstruits, `functions` recréé (`--force-recreate`), Caddy recréé (label `crm-145`) ; manuel publié (559 fichiers).
- **Constat, en lecture seule** : registre à **176** lignes, `max` = `0178_quota_identite_effacable.sql` ;
  `classification_candidates` exécutable par `authenticated`, pas par `anon` ; `inbox_arborescence(p_only_me boolean)` ;
  aucun envoi sans `from_address` ; `organization_revenue_totals(p_organization_id uuid)` ;
  `upsert_mail_outbound_identity(…, p_daily_quota_set boolean)` ; colonnes `description` et `description_override` ;
  `mail-sync` sans « is ambiguous », reprise antivirus 16/16 saines ; en-têtes : `/` et `/board` en `no-cache`,
  `/assets/index-Bsz51EhZ.js` en `public, max-age=31536000, immutable`, HSTS, `nosniff`, `DENY` ; tous les services sains ;
  `verifier.sh --revision 8ada0ab9…` **34/35** (INC-277).
- **Reste au responsable** : les constats des §2.35 à §2.42 ; **un rechargement forcé une seule fois** (§2.37), la page
  étant encore en cache d'avant `CRM-145`.

### 2026-11-10 (troisième fenêtre) — migration 171 (`CRM-142`, INC-352)

- **Instruction** : « Oui, sans instantané » (décision 896), après la campagne complète sur une base recréée depuis `main`,
  sans défaut du lot ; verrou pris avant elle (`d514b7fb`).
- **Avant la fenêtre** : `sauvegardes/avant-0171-20261110T151850Z.dump` (2,8 Mo, 3 159 entrées relues).
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`e15dd487`** ; manuel publié.
- **Constat, en lecture seule** : registre à **169** lignes, `max` = `0171_sante_un_controle.sql` ; la requête exacte du board
  de « Partenariats marques » (script B d'INC-352, rôle `authenticated`, identité d'un administrateur) : **346 ms**, contre
  **8 586 ms** avant la fenêtre ; `verifier.sh` **33/34** (INC-277). INC-352 close sur ce constat.
- **Reste au responsable** : ouvrir le board de « Partenariats marques » et le voir s'afficher.

### 2026-11-10 (seconde fenêtre) — migration 170, l'image `mail-sync`, le manuel (`CRM-135`)

- **Instruction** : « Oui, sans instantané » (décision 894), après la campagne complète et deux défauts du lot corrigés par
  la session c2 (`44f2474c`) ; verrou pris avant elle (`bccb46e8`).
- **Avant la fenêtre** : `sauvegardes/avant-0170-20261110T113244Z.dump` (2,8 Mo, 3 164 entrées relues) ; l'arbre rendu
  propre par les trois sessions.
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`315adc18`** ; puis `compose_prod up -d --build
  --no-deps --wait mail-sync`, sain ; manuel publié (deux passes de 545 fichiers, aucun retrait).
- **Constat, en lecture seule** : registre à **168** lignes, `max` = `0170_releve_echec_ecrit.sql` ; la veille démarre et
  termine ses tours ; la boîte de production est **relevée avec succès** (`ok`, `last_sync_at` 2026-11-10 11:38 UTC,
  15 messages) — le refus IMAP de Gandi (INC-349) est levé côté fournisseur ; `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : lire l'état de la boîte dans « État de la messagerie », et les messages reçus dans l'inbox.

### 2026-11-10 — la webapp de `main` et le manuel (`CRM-129`, `CRM-131`)

- **Instruction** : « Oui, sans instantané » (décision 880), après la campagne complète, un défaut renvoyé à la session 2f
  et corrigé (`6001ce76`, INC-350), et le rejeu de ce qui dépend de la webapp sur seed frais.
- **Avant la fenêtre** : `sauvegardes/avant-129-131-20261110T095412Z.dump` (2,7 Mo, 3 164 entrées relues) ; l'arbre rendu
  propre par les sessions (le travail de `CRM-135` rangé hors de l'arbre le temps de la fenêtre).
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`b4e1b924`** ; aucune migration à appliquer ;
  manuel publié (545 fichiers ; la première passe retire l'image remplacée par `CRM-131`, la seconde rien).
- **Constat, en lecture seule** : registre inchangé à **167** lignes ; la route publique sert le bundle de ce build ;
  `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : ouvrir `/` (guide fini) et lire « Choisissez un channel » ; hors d'un track, lire « Ouvrez un
  track pour voir ses channels » dans la barre (§2.31, §2.32).

### 2026-11-09 — `functions` recréé, le port IMAP de la boîte entrante corrigé (INC-349)

- **Instruction** : décision 872 (« Maintenant » ; « Vous, sur mon instruction »), sur les mesures en lecture seule de la
  session d9. La sortie SMTP de l'hébergeur a été ouverte par le responsable ; 25, 465 et 587 répondent `220`.
- **Avant** : `sauvegardes/avant-inc349-20261109T192838Z.dump` (2,6 Mo, 3 156 entrées relues).
- **Gestes** : `compose_prod up -d --force-recreate --no-deps --wait functions` dans la cellule, à la révision `dc24db3c`
  (aucun code changé) : sain, `MAIL_SYNC_URL` et `MAIL_SYNC_INTERNAL_TOKEN` présents (noms seuls) ; puis la boîte
  `d7d6ddd0` passée de 587/`starttls` à 993/`ssl` (une ligne, le secret intact).
- **Constat** : la relève échoue encore (`veille_compte_echoue`, sans motif, `last_error` vide) ; cause en cours d'établissement
  en lecture seule par la session d9 (INC-349). « Tester la connexion » ne peut plus rendre le `502` dû à l'absence de la
  variable ; à constater par le responsable.

### 2026-11-06 — la webapp de `main` et le manuel (`CRM-112` T8)

- **Instruction** : « Oui, sans instantané » (décision 857), après la campagne complète à `053c75e6` (sept preuves renvoyées
  à la session 2f, corrigées en `a0de154c`, dont un défaut de la fiche, décision 856) et le rejeu de ce qui dépend de la
  webapp ; verrou pris avant elle (`053c75e6`).
- **Avant la fenêtre** : `sauvegardes/avant-t8-20261106T080233Z.dump` (2,3 Mo, 3 164 entrées relues).
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`dc24db3c`** ; aucune migration à appliquer ;
  manuel publié (deux passes de 545 fichiers, aucun retrait). Le jeu de démonstration de T8 et le correctif du
  récapitulatif (`CRM-069` T5) n'existent qu'en développement.
- **Constat, en lecture seule** : registre inchangé à **167** lignes ; la route publique sert le bundle de ce build ;
  `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : reprendre un déplacement refusé depuis la fiche d'une affaire qui porte des champs de
  l'affaire, et voir le champ exigé atteint ; relire au manuel les chapitres de l'affaire (09a), des modèles, séquences et
  signatures (14-16) et du compositeur (18).

### 2026-11-05 (seconde fenêtre) — migration 169, la fonction `ia`, la webapp de `main`, le manuel (`CRM-112` T7)

- **Instruction** : « Oui, sans instantané » (décision 854), après la campagne complète (sans défaut du lot) ; verrou pris
  avant elle (`c555c8ba`). Les sessions ont redémarré pendant le dépouillement ; la session de livraison s'appelle `be`.
- **Avant la fenêtre** : `sauvegardes/avant-0169-20261105T173106Z.dump` (2,2 Mo, 3 156 entrées relues). Le travail non
  committé de `CRM-112` T8 (session 2f) mis de côté pendant la fenêtre.
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`ae9888f9`** ; puis `docker restart
  p2enjoy-functions` (ses sources sont montées : `runProd.sh` ne le recrée pas, §2.19), sain ; manuel publié (deux passes
  de 545 fichiers, aucun retrait).
- **Constat, en lecture seule** : registre à **167** lignes, `max` = `0169_suggestion_ia_champs_communs.sql` ;
  `app.defauts_proposition_ia` connaît `common_field` ; la consigne de la fonction `ia` est celle de `main` dans la cellule ;
  la route publique sert le bundle de ce build ; `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : demander au générateur un workflow dont un champ reprend un champ de l'affaire, et lire le
  défaut bloquant.

### 2026-11-05 — migration 168, la webapp de `main`, l'image `mcp`, le manuel (`CRM-112` T6 et T9, `CRM-127` T4)

- **Instruction** : « Oui, sans instantané » (décision 852), après la campagne complète et le correctif de T9 (`b106a211`,
  `verify-mcp.sh` complet rejoué : 112 contrôles) ; verrou pris avant elle (`61d078b5`).
- **Avant la fenêtre** : `sauvegardes/avant-0168-20261105T143521Z.dump` (2,2 Mo, 3 149 entrées relues). Le travail non
  committé de `CRM-112` T7 (session b6) a été mis de côté pendant la fenêtre : `livrer.sh` refuse un arbre modifié.
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`b9fa4d11`** ; image `mcp` reconstruite dans la
  cellule, saine ; manuel publié (deux passes de 545 fichiers, aucun retrait).
- **Constat, en lecture seule** : registre à **166** lignes, `max` = `0168_recherche_champs_communs.sql` ; `value_tsv` et
  son index présents, aucune valeur sans `value_tsv` ; `recherche_globale` en `security invoker` ; la route publique sert
  le bundle de ce build ; `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : chercher une affaire par la valeur d'un de ses champs ; lire et écrire un champ par le
  connecteur ; « Tester la connexion » sur une boîte, puis sa date de relève sur l'écran d'état (§2.30).

### 2026-11-04 (quatrième fenêtre) — migration 167, la webapp de `main`, le manuel (`CRM-112` T5)

- **Instruction** : « Oui, sans instantané » (décision 845), après la campagne complète ; verrou pris avant elle.
- **Avant la fenêtre** : `sauvegardes/avant-0167-20261104T185638Z.dump` (2,2 Mo, 3 140 entrées relues).
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`a914f9b3`** ; image `mcp` inchangée (aucun outil,
  décision 841) ; manuel publié (deux passes de 544 fichiers, aucun retrait).
- **Constat, en lecture seule** : registre à **165** lignes, `max` = `0167_modeles_champs_communs.sql` ; le déclencheur
  présent, les deux CHECK retirés, le guichet et la fonction de rendu présents, 12 modèles intacts ; la route publique sert
  le bundle de ce build ; `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : citer un champ de l'affaire dans un modèle, le prévisualiser, puis tenter d'archiver ce champ.

### 2026-11-04 (troisième fenêtre) — migration 166, la webapp de `main`, l'image `mcp`, le manuel (`CRM-112` T4.c)

- **Instruction** : « Oui, sans instantané » (décision 843), après la campagne complète ; verrou pris avant elle.
- **Avant la fenêtre** : `sauvegardes/avant-0166-20261104T082224Z.dump` (2,2 Mo, 3 140 entrées relues).
- **Fenêtre** : `livrer.sh -- --migrate --instantane-verifie`, révision **`6a190ad9`** ; image `mcp` reconstruite, saine ;
  manuel publié (deux passes de 544 fichiers).
- **Constat, en lecture seule** : registre à **164** lignes, `max` = `0166_filtres_references_fichiers.sql` ; la forme
  `filled` acceptée ; `/tracks` rend `200` ; `verifier.sh` **33/34** (INC-277).
- **Reste au responsable** : filtrer la vue liste sur une personne, un contact, un fichier.

### 2026-11-04 (seconde fenêtre) — migration 165, la webapp de `main`, l'image `mcp`, le manuel (`CRM-112` T4.d)

- **Instruction** : « Oui, sans instantané » (décision 840), proposée par la session de livraison après la campagne
  complète (décisions 830 et 832) ; verrou pris avant la campagne ; les sessions 92, ac et 13 n'avaient rien pour ce lot.
- **Avant la fenêtre** : `sauvegardes/avant-0165-20261104T063113Z.dump` (2,2 Mo, 3 135 entrées relues par `pg_restore --list`).
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, révision **`d1dcff73`** ; migration appliquée,
  cache rechargé ; l'image `mcp` reconstruite dans la cellule, saine ; le manuel publié (deux passes de 544 fichiers).
- **Constat, en lecture seule** : `REVISION` = `d1dcff73` ; registre à **163** lignes, `max` = `0165_vues_filtres_communs.sql` ;
  les deux fonctions ; `conditions_filtres_communs` dans l'image `mcp` ; `/tracks` rend `200` ; `verifier.sh` **33/34**
  (INC-277, antérieur).
- **Reste au responsable** : poser un filtre de champ dans la vue liste, l'enregistrer comme vue, la rouvrir, exporter ;
  demander à un assistant de lister les affaires de cette vue.

### 2026-11-04 — migration 164, la webapp de `main`, le manuel (`CRM-112` T4.b)

- **Instruction** : « Oui, sans instantané » (décision 836), proposée par la session de livraison après la campagne
  complète sur une base fraîchement semée (décisions 830 et 832) ; verrou `docs/PROD_MIGRATIONS.md` pris avant la
  campagne ; les sessions 92, ac et 13 n'avaient rien pour ce lot.
- **Avant la fenêtre** : un `pg_dump -Fc` de la base dans la cellule (`sauvegardes/avant-0164-20261104T001247Z.dump`, 2,2 Mo,
  3 130 entrées relues par `pg_restore --list`) ; aucun instantané de VM nouveau.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP, révision **`1a6af590`** ;
  migration appliquée et cache de schéma rechargé par le runner ; aucun service à reconstruire ; le manuel :
  `scripts/manuel/publier.sh --spark`, deux passes de **544 fichiers**.
- **Constat, en lecture seule** : `REVISION` = `1a6af590` ; registre à **162** lignes, `max` =
  `0164_filtres_champs_communs.sql` ; les trois colonnes ; la politique en semi-jointure ; la fonction de calcul ;
  `https://crm.lelabs.tech/tracks` rend `200` ; `verifier.sh` **33/34** (INC-277, antérieur).
- **Reste au responsable**, en production : déclarer un champ de l'affaire, le renseigner sur une affaire, puis ouvrir
  « Champs de l'affaire » dans la vue liste d'un channel et filtrer.

### 2026-11-03 — migrations 162 et 163, la webapp de `main`, l'image `mcp`, le manuel (`CRM-128` T2 à T4, INC-341, `CRM-112` T3.c à T4.a)

- **Instruction** : « Oui, sans instantané » (décision 834), proposée par la session de livraison après la campagne
  complète (décisions 830 et 832). La session s'était annoncée seule (`e25f8ca0`) ; les sessions 92, ac et 13 en ont été
  prévenues. Le défaut que la campagne a trouvé dans `CRM-128` a été corrigé par sa session (`02e9e80c`).
- **Avant la fenêtre** : un `pg_dump -Fc` de la base dans la cellule (`sauvegardes/avant-0162-0163-20261103T220220Z.dump`,
  2,1 Mo, 3 099 entrées relues par `pg_restore --list`) ; aucun instantané de VM nouveau, comme pour les décisions 815 et 828.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP, révision **`52da28ac`** ;
  migrations appliquées et cache de schéma rechargé par le runner ; l'image `mcp` reconstruite dans la cellule
  (`compose_prod up -d --build --no-deps --wait mcp`, environnement de `runProd.sh --spark`), saine ; le manuel :
  `scripts/manuel/publier.sh --spark`, deux passes de **543 fichiers**.
- **Constat, en lecture seule** : `REVISION` = `52da28ac` ; registre à **161** lignes, `max` = `0163_fil_valeurs_communes.sql` ;
  deux déclencheurs `%refuser_connecteur` ; `mail_drafts` présente, vide ; la contrainte de `0163` relue ; `0` événement
  `field_changed` hors partie commune sans rattachement ; `crm_mail_prepare` dans l'image `mcp` ;
  `https://crm.lelabs.tech/inbox` rend `200` ; `verifier.sh` **33/34**, le seul échec étant le redémarrage antérieur de
  `rest` (INC-277).
- **Reste au responsable**, en production : demander à un assistant connecté de préparer un email, le relire dans
  l'inbox (« Mails préparés »), le mettre en file ou l'écarter (`CRM-128`, INC-341) ; renseigner un champ de l'affaire
  sur une fiche et le lire au fil ; cocher « Afficher dans la liste des affaires » et voir la colonne (`CRM-112`).

### 2026-11-03 — migration 161, la webapp de `main`, le manuel (`CRM-112` T2.c.2 et T3.b, INC-344)

- **Instruction** : « Yes, without a snapshot » (décision 828) — la migration 161 (fonctions seules, aucune table, aucune
  donnée) et la webapp de `main`. La session 3a s'est annoncée seule (`fbc71e59`, décision 813) ; les sessions 75, 25 et
  d1 en ont été prévenues et n'ont rien poussé qui change le lot.
- **Avant la fenêtre** : un `pg_dump -Fc` de la base dans la cellule (`sauvegardes/avant-0161-20261103T160453Z.dump`,
  2,1 Mo) ; aucun instantané de VM nouveau, comme pour la décision 815. Un premier lancement sans `--instantane-verifie`
  a été refusé par `runProd.sh` **avant** Docker, sans effet.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP, révision **`fbc71e59`** ;
  migration appliquée et cache de schéma rechargé par le runner. Aucun service à redémarrer : ni `functions`, ni `mcp`, ni
  `mail-sync` n'ont changé. Le manuel : `scripts/manuel/publier.sh --spark`, deux passes de **538 fichiers**.
- **Constat, en lecture seule** : `REVISION` = `fbc71e59` ; registre à **159** lignes, `max` =
  `0161_champs_communs_comparaisons_apercu.sql` ; `preview_common_field_requirement` présente ; 93 affaires ;
  `https://crm.lelabs.tech/reglages/champs` rend `200` ; `verifier.sh` **33/34**, le seul échec étant le redémarrage
  antérieur de `rest` (INC-277), déjà relevé à la fenêtre précédente.
- **Reste au responsable**, en production : ouvrir l'éditeur de workflows,
  choisir un champ de l'affaire dans « Exiger un champ » et lire l'aperçu ; comparer deux versions d'un workflow.

### 2026-11-03 — migrations 150 à 160, la webapp de `main`, les images `mcp` et `mail-sync`, le service `functions`, le manuel (`CRM-111` T4 à T9, `CRM-112` T1 à T3.a, `CRM-127` T2 et T3)

- **Instruction** : « Deliver now » et « Snapshot taken » (décision 827) — le lot des migrations 150 à 160, la webapp de
  `main`, l'image `mcp` reconstruite, l'instantané de VM pris par le responsable comme retour arrière. La session de
  livraison s'est annoncée seule (`e44d04aa`, décision 813) ; la session 3a en a été prévenue et n'a rien poussé pendant
  la fenêtre.
- **Avant la fenêtre** : un `pg_dump -Fc` de la base dans la cellule (`sauvegardes/avant-0150-0160-20261103T134118Z.dump`),
  en plus de l'instantané de VM.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP, révision **`e44d04aa`**, migrations
  appliquées et cache de schéma rechargé par le runner ; puis dans la cellule
  `compose_prod up -d --build --no-deps --wait mcp`, la même chose pour `mail-sync` (les deux sains), et
  `compose_prod restart functions` (la 151 et la 160 l'exigent). Le manuel : `scripts/manuel/publier.sh --spark`, deux
  passes de **537 fichiers**.
- **Constat, en lecture seule** : registre à **158** lignes, `max` = `0160_suggestion_ia_exigences_communes.sql`, les onze
  en `application` ; `rendre_modele_email` prend `p_placement_id` ; `attach_card`, `detach_card`,
  `mail_inbound_account_record_sync`, `authorize_mail_connection_test`, `app.validate_field_value` présentes ;
  `card_common_fields`, `card_common_field_values`, `workflow_transition_required_common_fields` présentes ; 93 affaires,
  93 rattachements, aucune sans rattachement ; bucket `manual` à 537 objets ; aucune erreur au journal de `functions`.
  `verifier.sh` **33/34** : le seul échec est `p2enjoy-rest` à `RestartCount=2`, dont le dernier démarrage date de
  **07:36 UTC**, six heures avant la fenêtre (INC-277, état du 2026-11-03) ; `rest` occupe 63 Mio sur 128, Kong 153 sur 256.
- **Un avertissement relevé, antérieur au lot** : `mail-sync` journalise `veille_compte_echoue` à chaque tour pour l'unique
  compte entrant de production, `pending` depuis le 2026-11-01 et jamais relevé. Le type de la panne n'est pas lisible :
  le formateur écarte les champs `panne` et `account_id` (INC-343). Le compte date d'avant le lot et n'a aucune relève
  réussie, donc rien ne rattache l'échec à la 151 ou à la 154.
- **Ce que la fenêtre n'emporte pas** : aucun `./runProd.sh --spark` ordinaire ; les §2.18, §2.21 et §2.22 gardent leur état.
- **Constat de `CRM-111`, favorable, le 2026-11-03** (décision 833) : rattacher puis retirer depuis la fiche, la pastille
  « +1 » du board, un assistant qui voit `crm_card_attach`.
- **Reste** : le constat du responsable. Sur une affaire, « Rattacher à un channel » puis « Retirer », la pastille « +1 »
  sur le board, le bloc « Rattachements » ; Réglages ▸ « Champs de l'affaire » ouvert à l'administrateur ; un assistant
  connecté qui voit `crm_card_attach` ; l'écran d'état de la messagerie qui date la dernière relève d'un compte configuré.

### 2026-11-01 — correction de donnée : le coût du personnel de Thomas et de Mathis au 2026-09-01 (décision 807)

- **Instruction** : « en prod, corrige la date de mise en route du coût du personnel : Thomas et Mathis, leur taux doit
  commencer au 1er septembre ».
- **Geste** : aucune livraison. Dans `p2enjoy-db`, sous `postgres`, une transaction avec `set local
  session_replication_role = replica`, qui suspend `couts_personnel_immuable` pour elle seule, puis `date_effet` des deux
  premières versions passée à `2026-09-01` (Thomas : avant 2026-10-01 ; Mathis : avant 2026-10-26). Lignes exportées
  en CSV avant l'écriture, simulation annulée au préalable.
- **Constat, en lecture seule** : les deux versions sont au 2026-09-01, et les trois déclencheurs de la table sont
  actifs ; plus aucune saisie non valorisée sur septembre ni sur octobre.
- **Retour arrière** : la même transaction, avec les dates d'avant.
- **Reste** : relire « Temps ▸ Rapport mensuel » de septembre pour Mathis, qui doit afficher un montant.

### 2026-11-01 — migration 143 (`CRM-120`)

- **Instruction** : « Oui, sans nouvel instantané » (décision 798).
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, révision **`c7dd1e57`**, « Migrations appliquées
  avec succès ».
- **Constat, en lecture seule** : registre à **143** lignes, `max` = `0143_refus_404.sql` ; plus aucune levée
  `errcode = 'P0002'` en `public` ni en `app` ; `record_attachment_text` sur une pièce inconnue rend **404** et
  `{"code":"P0002",…,"message":"attachment_not_found"}` ; `verifier.sh` **33/34**, le compteur antérieur de `rest`.
- **Reste** : le constat du responsable — un refus « introuvable » lu par un assistant connecté devient un refus nommé,
  et aucun 500 n'en naît dans la supervision.

### 2026-11-01 — migration 142 (INC-326)

- **Instruction** : « Oui, sans nouvel instantané » (décision 796) ; `mail_attachments` relue vide avant la fenêtre.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, révision **`98a6a032`**, « Migrations appliquées
  avec succès ».
- **Constat, en lecture seule** : registre à **142** lignes, `max` = `0142_heritage_affaire_pieces.sql` ; déclencheur
  `mail_attachments_card_from_message` présent ; invariant (aucune pièce ne diffère de son message) à `0` ;
  `verifier.sh` **33/34**, la révision égale au `HEAD`, le compteur antérieur de `rest`.
- **Reste** : rien de visible à constater ; la première pièce reçue sur un courrier classé portera son affaire.

### 2026-11-01 — MinIO sur l'image dérivée (§2.18, INC-329)

- **Instruction** : décision 793 (« Oui, les trois »), avec l'issue d'INC-329 arbitrée par la décision 794 (« Image
  dérivée ») ; même instantané.
- **Gestes** : `scripts/spark/livrer.sh --sans-lancer`, révision **`a2bf617c`** — « transfert de
  p2enjoy/minio-spark:RELEASE.2026-10-23T20-06-51Z », chargée sans erreur d'extraction ; dans la cellule,
  `compose_prod up -d --no-deps --wait minio`, puis `compose_prod up -d --no-deps minio-createbucket`.
- **Constat, en lecture seule** : `minio` sain, `minio version RELEASE.2026-10-23T20-06-51Z` ; `minio-createbucket`
  terminé en `0` ; `contents.json` du bucket `manual` lu par l'API de stockage avant et après, empreinte identique (200,
  30 495 octets, JSON valide) ; les autres services intacts ; `verifier.sh` **33/34**, la révision égale au `HEAD`, le
  seul échec étant le compteur antérieur de `rest`.
- **Retour arrière** : les images de `quay.io` restent dans le cache de la cellule ; ne pas les purger avant le constat.
- **Reste** : le constat du responsable — une pièce jointe se télécharge depuis l'application.

### 2026-11-01 — Kong, Caddy et Realtime recréés (§2.21, §2.22) ; MinIO bloqué (§2.18, INC-329)

- **Instruction** : « Oui, les trois » (décision 793), sous l'instantané du 2026-10-31 au matin.
- **MinIO** : `./runProd.sh --spark` échoue au tirage de l'image de Chainguard (UID 65532 hors de la plage du démon
  rootless) avant toute recréation : INC-329. `minio` reste sain sur l'image de `quay.io` ; rien n'a changé.
- **Kong, Caddy, Realtime** : dans la cellule, `compose_prod up -d --no-deps --wait realtime kong caddy`, les trois
  sains. **Constat, en lecture seule** : `upstream_keepalive_idle_timeout = 3` chez Kong, révision `crm-115` ; Caddy à
  `crm-001` ; `realtime-dev.realtime` résolu depuis Kong ; noms de conteneurs inchangés ; `verifier.sh` 32/34 — la
  révision de la cellule (`6d94d829`) précède le `HEAD` du poste de commits de documentation seulement, et le compteur
  de redémarrage antérieur de `rest` ; celui de `kong` est remis à zéro par la recréation.
- **Reste** : le constat du responsable — le temps réel à travers Kong (§2.22, geste 3), aucune ligne `prematurely
  closed` au journal de Kong sur une journée d'usage (§2.21, geste 3) ; l'arbitrage d'INC-329 pour MinIO.

### 2026-11-01 — migrations 106 à 141, la webapp de `main`, les images `mcp` et `mail-sync`, le manuel (`CRM-117` T6)

- **Instruction** : « Oui, avec la 0141 », « Celui de ce matin suffit », « Oui, les supprimer » (décision 792) — le lot de
  la décision 786 étendu à la 141, l'instantané de VM du 2026-10-31 au matin comme retour arrière. **Production relue
  inchangée avant la fenêtre**, en lecture seule : révision `8934079d`, registre à 105 lignes, `0105_mail_message_reads.sql`.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP, révision **`6e7d6266`**, « Migrations
  appliquées avec succès — cache de schéma rechargé par le runner » ; puis dans la cellule
  `compose_prod up -d --build --no-deps --wait mcp mail-sync` (les deux sains) et `docker restart p2enjoy-functions`.
- **Le manuel** : `scripts/manuel/publier.sh --spark` refusait dans la cellule (« jq est introuvable ») — INC-327, corrigé
  et prouvé (`6d94d829`), livré par `livrer.sh --sans-lancer` ; deux publications de **518 fichiers**, la seconde « 0 objet(s)
  retiré(s) ».
- **Constat, en lecture seule** : registre à **141** lignes, `max` = `0141_texte_pieces_jointes.sql` ; aucune affaire sans
  rattachement (94 affaires, 94 rattachements) ; aucune des colonnes retirées par la 134 sur `cards` ; les jobs
  `p2enjoy-digest-quotidien` et `p2enjoy-webhooks-remise` présents ; `POST /functions/v1/webhooks/remettre` sans secret
  `401` ; bucket `manual` privé, 518 objets ; `mail-sync` porte `extraction_demarree`, sans erreur (aucune pièce jointe en
  production à extraire), `anyio` 4.14.2 et `pypdf` 6.21.4 ; aucune ligne `edge_reponse_204` ; `verifier.sh` **33/34** —
  le seul échec est le compteur de redémarrage de `kong` et `rest`, antérieur et déjà relevé.
- **Ce que la fenêtre emporte** : `CRM-058` tranche 2, `CRM-066` tranche 4, `CRM-068`, `CRM-069`, `CRM-071`, `CRM-072`,
  `CRM-073`, `CRM-074`, `CRM-077` dixième et onzième tranches, `CRM-111` T2, `CRM-116`, `CRM-117`, `CRM-118`, `CRM-119`,
  INC-323, INC-327 ; et, par la même occasion, les gestes 1 et 2 du §2.19, la webapp du §2.20 et le §2.23.
- **Ce qu'elle n'emporte pas** : `--migrate` ne recrée que le runner, et aucun `./runProd.sh --spark` ordinaire n'a été
  joué. **MinIO (§2.18), Kong et Caddy (§2.21), Kong et Realtime (§2.22) gardent leur définition d'avant** — relevé en
  lecture seule : MinIO sur l'image de `quay.io`, Kong à la révision `crm-092`, Caddy à `crm-102`. Ces trois sections
  restent en attente de l'instruction du responsable ; la webapp livrée ne dépend d'aucune d'elles. *Ordonnées le même
  jour par la décision 793 : entrée suivante.*
- **Reste** : le constat du responsable — l'aide et le manuel connecté et déconnecté, l'aperçu d'une pièce jointe, un
  assistant connecté qui lit une pièce (`crm_mail_attachment_get`), un webhook réellement remis, le digest du matin, les
  imports et exports CSV, la corbeille, le journal d'audit.

### 2026-10-26 — migrations 102 à 105, la webapp de `main` et l'image `mcp` (`CRM-057` tranche 2, `CRM-113`, `CRM-013`)

- **Instruction** : « pense à déployer à la prochaine unité terminée, l'instantané de Spark est déjà pris » (décision 717) ;
  puis « Tout livrer, 102 à 105 » (décision 718), qui lève pour cette fenêtre la réserve de la décision 679 sur la 102 et
  la 103. Instantané confirmé par le responsable.
- **Fenêtre** : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` par les IP — révision **`8934079d`** ; le
  runner : « registre de 101 fichier(s) ; 4 à appliquer », `0102` à `0105` appliquées et inscrites, cache de schéma
  rechargé, « 4 fichier(s) appliqué(s) avec succès » ; puis `compose_prod up -d --build --no-deps --wait mcp` dans la
  cellule, sain.
- **Constat, en lecture seule** : registre à **105** lignes ; `to_regclass('public.mail_message_reads')` présent, vide —
  aucune lecture fabriquée ; `inbox_arborescence()` rend `unread_count` ; la 104 en place
  (`has_column_privilege('authenticated', 'public.card_costs', 'created_at', 'insert')` faux, `label` vrai) ;
  `verifier.sh` **33/34** — le seul échec est le compteur de redémarrage de `kong` et `rest`, antérieur à la fenêtre et
  déjà relevé aux fenêtres précédentes ; `/mcp` sans jeton `401`.
- **Ce que la fenêtre emporte** : `CRM-057` tranche 2 (lu / non lu, écran et connecteur), `CRM-113` T1 à T5 (migrations
  102 et 103, webapp), `CRM-013` INC-238 (migration 104), `CRM-104` T7 (image `mcp`, messagerie), `CRM-110` T5, et le
  reste de `main` à cette révision.
- **Reste** : le constat du responsable — l'inbox lue et non lue sur un vrai courrier, un assistant connecté qui lit un
  email ; la relecture de `docs/SPEC-ia.md` §14 (`CRM-113` T3).
