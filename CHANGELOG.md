# Changelog

Toutes les modifications notables du projet sont consignées ici.

Deux sections structurent ce fichier :

- **[Non publié]** — ce qui existe dans le code courant mais n'est **pas encore déployé et
  vérifié en production** ;
- **[Publié]** — uniquement ce qui est réellement actif et vérifié en production.

Un changement n'est jamais déclaré publié tant que la production n'a pas été constatée en train
d'exécuter le code attendu.

## [Non publié]

- **`INC-403` (clôture) : un garde de sources commun refuse qu'un harnais rejoue en nu une migration dont des objets ont été redéfinis depuis** (décision 1182, `docs/SPEC-test-harness.md` §3.35). `scripts/lib/rejeu-migrations.test.ts` : 108 tests ; capture vivante, reconstruction finale, ou liste fermée des écarts MÉCANIQUES vérifiés — le filtre `rejeu_renomme.py` seul ne suffit plus à un écart sémantique. Outillage de développement seul.
- **`INC-403` : un harnais restaure la définition VIVANTE d'un objet de base, non le texte de sa migration d'origine** (décision 1181, `docs/SPEC-test-harness.md` §3.35). `scripts/lib/restauration-vivante.sh` capture la définition vivante (fonction, politique, déclencheur, droits de table) AVANT de dégrader, dégrade CETTE définition, et la rend — constatée identique ; `verify-preferences-notifications`, `verify-recherche` et `verify-mail-classement` l'emploient (leurs dégradations, REFUSÉES par `psql` pour `recherche`, mordent désormais), avec un `trap` de secours qui rend la base même si le harnais est tué. Prouvé sur la base réelle : 18, 70, 61 et 60 contrôles, aucune anomalie. Outillage de développement seul.
- **`INC-400` (suite) : `verify-harness` compte les scénarios ignorés ATTENDUS, nommés ; les compteurs figés de `verify-mail-classement` se lisent au plan des suites ; les harnais d'écran lancent leurs scénarios** (décision 1181, `docs/SPEC-test-harness.md` §3.34). `scenarios_juger` : passés + ignorés attendus = énumérés, tout autre ignoré refusé (P3 de `pastilles-evaluation.spec.ts`, ignoré par construction) ; `verify-notifications-surface`, `verify-recherche` (comptes à l'instantané d'entrée), `verify-modeles-emails-ecran` et `verify-sequences-ecran` (le chemin de Chromium du CloudWorker n'est posé que s'il existe) jugent la propriété. Outillage de développement seul.
- **`INC-400` (suite, premières preuves) : quatre harnais `verify-*` jugent la propriété que leur unité garde, non un total que le seed d'une autre unité change** (décision 1176, `docs/SPEC-test-harness.md` §3.34). `verify-notifications` (neuf colonnes et quatre clés NOMMÉES, les notifications des mentions d'affaire), `verify-mentions-composeur` (la dégradation « UNE PAR UNE » lit le module tel qu'il est ; la restauration constatée contre la copie d'avant, non `git diff`), `verify-card-costs` (le cas croisé par les rattachements, `cards.channel_id` n'existant plus), `verify-mail-inbound` (une boîte système PAR espace) : rejoués sous verrou court — 44, 53, 52 et 66 contrôles, aucune anomalie. Outillage de développement seul.
- **`INC-397` (b) : le nettoyage de `e2e/ui/connecteur-vues.spec.ts` nomme les noms que la base connaît** (décisions 1167 et 1172, `docs/SPEC-test-harness.md` §3.29 (d)). Le spec supprimait sa case du connecteur par `famille=eq.affaires&action=eq.consulter` (les anciens noms de la matrice) : la requête était refusée, la case `cards:read` du business developer restait après `e2e:ui`, et quinze preuves d'intégration de `verify-mcp` rougissaient. Le filtre nomme `family=eq.cards&action=eq.read`, et `webapp/src/lib/e2e-grants-connecteur.test.ts` juge chaque filtre REST posé sur `mcp_grants` par les specs de `e2e/`. Rouge avant, vert après ; `verify-mcp` rejoué entier après les specs d'interface : 137 contrôles, aucune anomalie. Aucun effet en production (un spec E2E et un test).

## [Publié]

### Déployé en production, 2026-12-10 — les migrations 215 et 216, `mail-sync` à 512 Mio, `mcp`, `functions`, la webapp et le manuel

Cellule Spark `crm`, révision `9c2d65f6` (décision 1169, un `pg_dump -Fc` avant). **Vérifié** : registre à 213 ; 0216 : 42 fonctions publiques renommées, aucun ancien nom ; 0215 : colonnes du message trop volumineux ; `mail-sync` recréé à 512 Mio, `mcp` et `functions` sains ; manuel publié (620 fichiers) ; `verifier.sh` 36/36. **Reste** : le constat d'usage du responsable.

- **`INC-286` lot 6 : les fonctions publiques restantes en anglais, de bout en bout** (décisions 1050, 1056, 1076, 1107 et 1125, `docs/SPEC-fonctions-publiques-anglais.md`, `docs/SCHEMA.md` « Migration `0216` »). **Quarante-deux signatures** de l'API (`/rpc`) changent de nom, de **paramètres** et de **colonnes rendues** — `creer_affaire` → `create_card(p_title)`, `cards_figees` → `stale_cards` (`threshold_days`, `days_overdue`), `entonnoir_conversion` → `conversion_funnel`, `rentabilite_affaires` → `card_profitability`, `recherche_globale` → `global_search` (`kind`, `title`, `excerpt`, `rank`), les séquences de relance, les modèles d'e-mail, les fonctions de dossiers et de rangement de la messagerie, les six fonctions d'envoi, `inbox_arborescence` → `inbox_tree`… — ainsi que les **colonnes calculées** (`ecriture_permise` → `is_writable`, `edition_permise` → `is_editable`, `administration_permise` → `is_administrable`, `reel_saisissable` → `is_actual_writable`, `outbox_gestes_permis` → `is_manageable`) ; les cinq **valeurs** de `global_search.kind` passent à `card`, `contact`, `organization`, `comment`, `message`. **Aucune donnée n'est touchée** ; les **droits sont ceux d'avant**, un par un ; les clés `seuil_jours` et `retard_jours` de la charge des événements `stalled` (une donnée stockée) restent telles quelles. **Les images `mail-sync` et `mcp`, la fonction `ai`, la webapp et le seed suivent dans la même fenêtre.** **Le connecteur MCP** : l'outil de recherche rend désormais `kind` = `card`, `comment`, `organization`… (les valeurs de la base). Garde de clôture `scripts/verify-fonctions-anglais.sh` ; pgTAP `0200`. Les harnais `verify-*.sh` qui dégradent puis restaurent une migration passée la rejouent à travers `scripts/lib/rejeu_renomme.py` (table de la garde, une seule source ; test `scripts/lib/test_rejeu_renomme.py`), leurs motifs restant ceux du texte historique (décision 1147). Les rouges de harnais antérieurs au lot sont `INC-400`.
- **`INC-402` : trente et un harnais `verify-*` jugent la traçabilité d'un fichier sur tout son en-tête, non sur ses N premières lignes** (décision 1157, `docs/SPEC-test-harness.md` §3.33). `head -N "$f" | grep` et `head -n N "$f" | grep` — qui jugeaient la POSITION d'une ligne, et rougissaient dès qu'une unité ajoutait son `@spec` au-dessus d'une plus ancienne (neuf contrôles rouges mesurés) — cèdent la place à `entete_fichier` (`scripts/lib/entete.sh`, déjà là depuis la décision 704, aucune seconde fonction) ; un garde de sources refuse les deux graphies. **Un défaut de cette fonction est corrigé** : sous `pipefail`, `entete_fichier | grep -q` rendait faux quand `grep -q` fermait le tube avant la fin de l'écriture (97 échecs sur 12 000 sous charge, 0 après). Outillage de développement seul.
- **`INC-400` : quatre harnais `verify-*` jugent la propriété, non un état figé** (décision 1152). `verify-armement-sequences` (la clé vers `cards` différable depuis la `0197` ; la `0133`, quatrième écriture légitime dans la file, avec son contrôle), `verify-analytique` (le nœud de l'espace de l'étape ; la restauration constatée contre la copie d'avant), `verify-identite-service` (l'identité de service et celle de Camille de l'espace de l'affaire), `verify-objectifs-canevas` (la traçabilité lue sur tout l'en-tête) : rejoués sous verrou — 54 (un doublon de cron attendu jusqu'à la `0220`), 29, 9 et 55 contrôles. Outillage de développement seul.
- **`INC-394` : les scénarios `mail` choisissent leur affaire sans hasard** (décision 1151, `docs/SPEC-test-harness.md` §3.32). `roundcube-dossiers` (M6) rougissait — seul comme dans le projet entier — parce que « la première affaire » d'une lecture sans ordre était, depuis « Studio Lumen », une affaire du second espace, dont le courrier n'est pas rangé par la boîte système du premier. L'affaire est choisie par l'espace du seed et la plus petite clé (six lectures : `roundcube-dossiers`, `dossiers`, `ingestion`, API inbox). Le projet `mail` entier : 63 verts. Outillage de développement seul.
- **`INC-401` : un port de prévisualisation occupé par un orphelin se nomme avant le build** (décision 1150, `docs/SPEC-test-harness.md` §3.31). Un harnais tué par un délai (TERM puis KILL) laissait son `vite preview` sur le port ; les E2E suivants échouaient par « is already used », sans nommer le coupable. `scripts/lib/garde-port.mjs`, jouée au chargement de la configuration de Playwright, REFUSE un port occupé et nomme le détenteur (processus, ligne de commande, parent — « orphelin » si 1 —, âge) ; elle ne tue rien. Outillage de développement seul.
- **`INC-396` et `INC-392` : les rouges de campagne portent le relevé de la machine** (décision 1145, `docs/SPEC-test-harness.md` §3.30). Le journal d'une exécution unitaire rouge dit la charge, la mémoire et l'échange ; un scénario `ui` rouge joint le relevé de l'infrastructure (charge, mémoire, échange, services malsains ou redémarrés). Mesuré : la saturation du processeur seule (charge 40 sur seize cœurs) ne fait pas rougir `test:unit` ; la machine portait 6 Gio d'échange. Outillage de développement seul : aucune assertion n'est modifiée, un vert ne porte rien de plus.
- **`INC-396` (forme E2E) : la scène de la remise des webhooks part d'une file vide** (décision 1144, `docs/SPEC-test-harness.md` §3.30). `e2e/api/webhooks-remise.spec.ts` rougissait dans la fenêtre `api` entière : la fonction `webhooks` prend 50 remises dues par passage, un passage par minute, et un arriéré de plus de cent remises — les événements des scénarios précédents vers les webhooks actifs du seed — la fait attendre plus que ses 150 s. Mesuré : 160 remises dues insérées, le scénario seul échoue comme en campagne. Désormais la scène attend la file vide avant de commencer et un échec nomme l'arriéré. Outillage de développement seul ; la forme unitaire (la charge de la machine) reste ouverte.
- **`INC-393` (correctif) : le journal de `mail-sync` écrit enfin les deux tailles de `message_too_large`** (décision 1143). Le formateur n'écrit que sa liste blanche de champs ; `taille_mio` et `limite_mio`, passés à `log_event` par la relève, n'y figuraient pas et sortaient du journal en silence. Les deux nombres (la taille annoncée et la borne, en Mio) y sont admis, avec leur preuve sur la ligne qui sort — rouge avant, vert après.
- **`INC-398` : `scripts/verify-mail-ingestion.sh` ne rougit plus sur un code sain** (décision 1137). Trois de ses contrôles jugeaient la position d'une ligne, l'ordre d'un texte ou un nombre figé, non la propriété qu'ils nomment : la traçabilité lue sur l'en-tête entier, les deux membres de `app.piece_jointe_telechargeable` dans n'importe quel ordre, chaque compte seedé qui surveille les deux dossiers. Outillage de développement seul.
- **`INC-393` T4 : le connecteur MCP rend `body_skip_reason` et `raw_size_bytes` d'un message** (décisions 1107, 1111 et 1130, `docs/SPEC-mcp.md` §9.2, `docs/SPEC-mail-subsystem.md` §38.9). `crm_card_mail_list` et `crm_mail_get` disent pourquoi un message n'a pas de corps — `too_large` pour un message que le CRM n'a pas importé (seuls ses en-têtes sont gardés), et sa taille annoncée —, sans texte ni pièce ; les consignes au modèle et les descriptions des deux outils précisent qu'un tel message n'est pas vide et conseillent de l'ouvrir dans la boîte d'où il vient. Famille `mail`, action `read` : aucune case ni migration de la matrice. Preuves : pytest (5 rouges avant, 520 verts) et l'intégration contre la vraie pile (Driss, Camille et le message du seed). Le chapitre « Le connecteur MCP » du manuel le dit. L'image `mcp` est reconstruite à la livraison (`docs/PROD_MIGRATIONS.md` §2.98).
- **`INC-393` T2 : un message trop volumineux s'ouvre sur un bloc d'avertissement, le seed en porte un, le manuel l'explique** (décisions 1107 et 1126, `docs/SPEC-mail-subsystem.md` §38.7, `docs/DESIGN_SYSTEM.md` §5.120, `docs/SPEC-seed.md` §60). Le message annoncé au-dessus de la borne d'import n'a que ses en-têtes : l'inbox l'ouvre sur un encadré jaune (« Ce message pèse 41,5 Mo : il dépasse la taille que le CRM importe… ») à la place du texte, sans liste de pièces ; on peut le classer, y répondre, le mettre en sommeil. Le seed dépose un tel courrier par le vrai chemin (SMTP, puis la relève du vrai service) ; le chapitre « L'inbox » du manuel et son image le décrivent. Tests de composant, E2E `ui` (7, quatre paliers), captures observées. Contrat `docs/PROD_MIGRATIONS.md` §2.98 : la webapp se livre après la migration.
- **`INC-395` : le sélecteur de contact et de membre reste « occupé » tant que l'autorisation d'écrire n'est pas lue** (décisions 1107, 1109 et 1123, `docs/SPEC-contacts.md` §13.5 bis, `docs/DESIGN_SYSTEM.md` §5.22). Le sélecteur chargé restait désactivé ~100 ms SANS signal d'attente (ni `aria-busy`, ni motif) avant de devenir actif, le temps de lire `ecriture_permise` ; il reste désormais « occupé » — désactivé, `aria-busy`, « Chargement… » — jusqu'à la lecture de la capacité, puis actif ou désactivé AVEC son motif (la fiche et sa partie commune). Preuves rouge puis vert : trois tests de composant et un E2E `ui` déterministe (la lecture de la capacité retenue par le test). Aucun jeton, aucune couleur, aucune icône ni clé de traduction nouvelle.
- **`INC-393` T3 : le plafond de mémoire de `mail-sync` passe à 512 Mio, en développement comme dans la cellule** (décisions 1107 et 1122, `docs/SPEC-mail-subsystem.md` §38.8). La cellule limitait le service à 256 Mio — moins que l'analyse d'un message à la borne ; le développement n'avait AUCUN plafond, et ne prouvait donc rien de celui de la production. Les deux fichiers Compose portent désormais `mem_limit: 512m` ; un garde de sources (`webapp/src/lib/plafond-mail-sync.test.ts`, rouge avant) refuse tout écart entre eux et tout plafond sous `55 Mio + 10 × la borne d'un message`. **Mesuré** sur un exemplaire à 512 Mio : un message à pièce de 34,2 Mio annoncés tient à 348 Mio de pointe, un corps de texte de 37,5 Mio à 380 Mio — sous la formule, donc la formule tient. Contrat `docs/PROD_MIGRATIONS.md` §2.98 : le plafond ne s'applique qu'à la CRÉATION du conteneur, le service est recréé à la livraison.
- **`INC-393` T1 : un message trop volumineux se reçoit sans s'analyser — la borne `MAIL_MAX_MESSAGE_MB`, les tailles d'abord, les corps par lots, les en-têtes seuls, deux colonnes** (décisions 1107, 1109 et 1121, `docs/SPEC-mail-subsystem.md` §38). La relève de `mail-sync` rapatriait tous les messages d'un tour par un seul `FETCH RFC822` et les analysait en mémoire (≈ dix fois leur taille) : un message de 25 Mio de pièce pouvait faire tuer le service par le noyau, et le même message était relu au redémarrage — une boucle. Désormais : `RFC822.SIZE` d'abord (par deux cents), les corps par `BODY.PEEK[]` en lots de 8 Mio annoncés au plus, un message de taille inconnue seul ; **un message annoncé au-dessus de la borne (40 Mio par défaut, variable facultative `MAIL_MAX_MESSAGE_MB`) n'est jamais téléchargé** : ses seuls en-têtes sont lus, il s'enregistre sans corps ni pièce avec sa raison (`body_skip_reason = 'too_large'`) et sa taille annoncée (`raw_size_bytes`), son UID est tenu pour relevé, le journal dit `message_too_large`. Migration **`0215`** (deux colonnes nulles de `mail_messages`, les deux ou aucune, écriture réservée au service). Preuves : pytest (442 verts), pgTAP `0215` (16), API de contournement, et l'E2E `mail` sur un exemplaire jetable à 128 Mio — **rouge avant (le noyau tue le service, code 137), vert après (pointe 62 Mio)**. L'écran, le plafond de mémoire relevé, le seed, le manuel et le connecteur suivent (tranches T3, T2, T4). Contrat `docs/PROD_MIGRATIONS.md` §2.98.
- **`INC-397` : `scripts/verify-mcp.sh` cite chaque test en échec de l'intégration du connecteur** (décisions 1115 et 1117, `docs/SPEC-test-harness.md` §3.29). Un échec ne se résume plus aux deux derniers noms et au bilan (« 15 failed, 109 passed » sans les treize autres) : tous les tests en échec sont cités (quarante au plus, puis « et N autres »), avec le chemin du journal de chaque passage, désormais gardé (`scripts/lib/citer-echecs-pytest.sh`). Un harnais seulement ; la cause des quinze échecs de la campagne du 2026-12-01 reste à instruire.


### Déployé en production, 2026-12-01 matin (2) — le runner des migrations à un seul nom (`INC-286` lot 5, tranche 5c)

Cellule Spark `crm`, révision `889d76af` (décision 1116, un `pg_dump -Fc` avant). **Vérifié** : le passage du runner dit « registre de 211 fichier(s) ; 0 à appliquer », sans refus ; `app.applied_migrations` à 211, l'ancien nom absent ; `verifier.sh` 35/36 (`realtime`, INC-277). Le premier passage qui appliquera une migration (la `0215`) achèvera le constat (contrat §2.97 geste 3).

- **`INC-286` lot 5, tranche 5c : le runner des migrations ne connaît plus que `app.applied_migrations`** (décisions 1087, 1088, 1108 et 1114, `docs/SPEC-session-sso.md` §17.4). Le repli sur l'ancien nom du registre, qui a servi à livrer la `0214`, est retiré : le runner lit et inscrit sous un seul nom. **Une base qui porte encore l'ancien nom `app.migrations_appliquees` sans le nouveau est REFUSÉE avant tout** (rien n'est appliqué, le message dit d'appliquer d'abord la `0214` ou de reconstruire) — sinon un runner à un seul nom la prendrait pour un registre « absent » et l'adopterait, c'est-à-dire rejouerait tous les fichiers sur une base peuplée ; les deux noms ensemble ne sont plus un refus (le nouveau gouverne). `scripts/verify-registre-migrations.sh` rendu à un seul nom : **22 contrôles, aucune anomalie** ; avec le runner de la tranche 5a il rend 5 anomalies (rouge avant) ; le vrai répertoire (211 fichiers) rejoué contre un registre aux empreintes réelles : « 0 à appliquer » après la `0214`, refus avant. Outillage seul : aucune migration, aucune variable, rien ne change à l'écran. Contrat `docs/PROD_MIGRATIONS.md` §2.97 (livré **après** le constat de la tranche 5b).


### Déployé en production, 2026-12-01 matin — la migration 214, la fonction `session`, les images `mcp` et `mail-sync`, la webapp et le manuel ; le recompte d'`INC-383`

Cellule Spark `crm`, révision `43bca0ad` (décision 1112, un `pg_dump -Fc` avant). **Vérifié** : registre à 211 sous le nom renommé `app.applied_migrations`, `0214` en mode `application` ; `sso_sessions` égal à l'avant (2), aucun ancien nom dans les corps de fonctions ; `CRM_INITIAL_SUPERADMINS` présente dans `functions` et `mcp` ; `functions`, `mcp` et `mail-sync` sains ; manuel publié (619 fichiers) ; `verifier.sh` 35/36 (`realtime`, INC-277). **Recompte d'`INC-383`** (outil corrigé, conteneur à part) : 17 239 messages relus, aucun écart, rien à réparer. **Reste** : le constat d'usage du responsable (contrat §2.96 geste 7) et le retrait de `CRM_SUPERADMINS_INITIAUX` (geste 8).

- **`INC-392` (3) : la reconstruction de la base de développement redémarre `mcp`, qui publie le socle des consignes du connecteur** (décisions 1103 et 1106, `docs/SPEC-test-harness.md` §3.6 étape 6 bis et §3.28 (c)). `connector_instructions.base` est publié par le service `mcp` À SON DÉMARRAGE ; la base neuve le portait vide et `mcp` était conservé : `consignes-connecteur.spec.ts:93` rougissait 20 fois sur 20 jusqu'à un redémarrage manuel. `reconstruction_republier_socle` (`docker restart`, attente du socle puis de l'état `healthy`) ; `scripts/verify-reconstruction.sh` : constat du socle (section 2) et option `--socle-seul` — rouge « socle vide », vert « 3 341 caractères » ; script entier 46 contrôles sans anomalie. Outillage de développement seul.
- **`INC-392` (2) : le formulaire d'envoi ne reprend plus le focus que la personne a déplacé** (décisions 1103 et 1105, `docs/DESIGN_SYSTEM.md`, règle « ouvrir un formulaire déplace le focus »). `FormulaireEnvoi` ramenait le focus sur « Expédier depuis » chaque fois que la liste des identités d'envoi changeait, donc aussi quand elle arrivait APRÈS que la personne l'avait mis sur « Écarter » : l'Entrée suivante ne confirmait rien. Le focus n'entre plus qu'une fois par ouverture, et seulement s'il est encore là où l'ouverture l'a laissé. Test déterministe (lecture des identités retardée), rouge puis vert ; l'ancien scénario rejoué soixante fois : 5 rouges avant, 0 après. Aucun changement visuel.
- **`INC-392` (1) : le scénario clavier de `formulaire-selecteurs.spec.ts` ne rougit plus au hasard** (décisions 1103 et 1104, `docs/SPEC-test-harness.md` §3.28 (c)). Rejoué seul soixante fois : 13 rouges avant, 0 après. Cause : le sélecteur chargé reste désactivé ~100 ms après avoir quitté l'état « occupé », et `focus()` sur un contrôle désactivé est sans effet ; `selecteurPret` attend maintenant qu'il soit actif quand le scénario agit. Aucun changement du produit.
- **`INC-298` (b) : la reconstruction de la base de développement recharge Kong** (décisions 1101 et 1102, `docs/SPEC-test-harness.md` §3.25). L'A/B du 2026-11-30 — `storage` change d'adresse derrière un Kong de trois heures — a mesuré **seize workers sur seize en échec sans geste, aucun après `kong reload`** ; `scripts/lib/reconstruction.sh` appelle désormais `reconstruction_recharger_kong` après la remontée et avant la sonde d'`INC-366`. Garde de sources `remontee-recharge-kong.test.ts` ; section 5 de `scripts/verify-reconstruction.sh` (option `--kong-seul`) : rouge (16 workers en échec, rechargement absent), vert (aucun refus). Outillage de développement seul : rien n'est livré en production, où recharger Kong dans la fenêtre reste un arbitrage du responsable.
- **`INC-390` : `demarrage.spec.ts:125` et `:173` ne rougissent plus parce qu'un scénario laisse la boîte système `pending`** (décisions 1099 et 1100, `docs/SPEC-test-harness.md` §3.28 (b)). La mesure sous verrou — cinq fenêtres, un déclencheur jetable sur `mail_inbound_accounts`, l'instant de chaque test — a écarté `e2e:ui` (1 426 scénarios) et `e2e:mail` et nommé `api/comptes-entrants.spec.ts` : « un mot de passe fourni RÉÉCRIT le secret » rendait le mot de passe du seed mais pas l'état `ok` (le même appel remet `pending`), et `demarrage.spec.ts` courait contre la veille. Le scénario rend maintenant `status`, `last_error` et `last_checked_at` et le relit : `demarrage.spec.ts` rouge 6 fois sur 6 avant, 0 sur 6 après. Harnais d'essai seul : aucun changement du produit ni de la base.
### La session et l'admission en anglais, le registre renommé, `CRM_INITIAL_SUPERADMINS` — `INC-286` lot 5, tranche 5b (décisions 1050, 1056, 1057, 1086, 1087 et 1088)

- **`INC-286` lot 5 — la session et l'admission en anglais** (migration `0214`) : `sessions_sso` → `sso_sessions` et `admission_refus` → `admission_refusals`, leurs colonnes, index, contraintes, déclencheur et politique ; les sept fonctions (`open_sso_session`, `open_server_session`, `read_server_session`, `renew_server_session`, `close_server_session`, `log_admission_refusal`, `create_invitation`) et deux fonctions d'appui ; **les trois motifs de refus stockés convertis** (`address_unverified`, `awaiting_verification`, `awaiting_administrator`) ; la réponse d'admission aux clés `admitted`, `workspaces`, `joined`, `pending`, `name` ; la commande de la tâche `pg_cron` de purge ; **le registre du runner** (`app.applied_migrations`, que le runner à deux noms de la tranche 5a inscrit sous son nom nouveau). **Une session ouverte survit** (aucune ligne touchée) ; **les codes de refus rendus à la webapp restent français** (lot 7), traduits à la frontière par la fonction `session`.
- **`CRM_SUPERADMINS_INITIAUX` devient `CRM_INITIAL_SUPERADMINS`** (décisions 1056 et 1057) : la fonction `session`, le service `mcp`, Compose, `.env.example` et le seed lisent le nom nouveau, **sans période où les deux vaudraient** ; `./runDev.sh` reprend la valeur d'un `.env` antérieur, ou pose la variable vide. **Geste de production** : la variable posée avant tout, l'ancienne retirée après le constat (contrat `docs/PROD_MIGRATIONS.md` §2.96).
- Preuves : pgTAP `0199_session_admission_anglais` (48) et treize suites mises à jour ; le renommage sur une copie jetable de la base (la même poignée relue et renouvelée après) ; l'écart de fenêtre éprouvé en test unitaire (`502` sans effacer le cookie) ; E2E d'API et d'interface de la connexion et des membres ; `verify-scripts.sh` (la reprise de la variable).
- **À la livraison** : la migration `0214`, la fonction `session`, l'image `mcp` et la webapp **ensemble** (contrat §2.96) ; la variable **avant tout**.

### `verify-harness.sh` cite les tests en échec de chaque suite, y compris au §10 — `INC-391` (décision 1097)

- Outillage de preuve, sans effet sur le produit : la fonction `citer_suite` cite par leur nom les tests en échec (Playwright, vitest, pgTAP) puis la fin du journal ; le §10 garde la sortie de `test:sql` et `e2e:api` au lieu de la jeter. Garde de sources `webapp/src/lib/harnais-sortie-gardee.test.ts`, rouge avant, verte après.

### Déployé en production, 2026-11-30 après-midi — les migrations 212 et 213, la fonction `ai`, les images `mcp` et `mail-sync`, la webapp et le manuel

Cellule Spark `crm`, révision `b4fdd548` (décision 1094, un `pg_dump -Fc` avant). **Vérifié** : registre à 210 (runner à double nom) ;
temps et coûts du personnel à empreintes égales ; assistant IA converti ; services sains ; `verifier.sh` 35/36 (`realtime`) ;
manuel publié (619 fichiers). Le recompte de production d'INC-383 est arrêté (mémoire), à rejouer. Constats d'usage à faire (§2.93, §2.94).

### Le runner lit et inscrit sous l'un OU l'autre nom du registre — `INC-286` lot 5, tranche 5a (décisions 1087 et 1088)

- Première moitié du renommage du registre des migrations (`app.migrations_appliquees` → `app.applied_migrations`, que le responsable a voulu en **deux livraisons**) : `apply-migrations.sh` résout le registre **à l'exécution** — lecture par `to_regclass`, inscription par un bloc `DO` joué dans la transaction de la migration, après elle —, de sorte que la migration qui renommera le registre (la `0214`, tranche 5b) s'inscrira sous son nom nouveau, atomiquement. Les deux noms ensemble sont un refus ; le journal du passage dit sous quel nom le registre a été lu. **Aucun effet tant que le registre garde son ancien nom** (il le garde : la `0214` n'est pas livrée).
- Preuve : `scripts/verify-registre-migrations.sh` étendu (30 contrôles, dont trois dégradations, **rouge contre le runner d'avant**) ; le vrai répertoire (210 fichiers) rejoué contre la copie du registre réel ; `verify-scripts.sh` 124/124.
- **À la livraison** : le script seul, avec les migrations `0212` et `0213` (contrat de déploiement `docs/PROD_MIGRATIONS.md` §2.95) ; aucune migration propre, aucune variable, aucun service.

### L'assistant IA en anglais, de bout en bout — `INC-286` lot 4 (décisions 1050, 1076 et 1077)

- **`INC-286` lot 4 — l'assistant IA en anglais, de bout en bout** (migration `0213`, décisions 1050, 1076 et 1077 ; arbitré par le responsable : « tout », sans coexistence du français et de l'anglais). Les deux tables (`suggestions_ia`, `suggestions_ia_revisions` → `ai_suggestions`, `ai_suggestion_revisions`), leurs colonnes, contraintes, déclencheurs et politiques, les onze fonctions du domaine (`accept_ai_suggestion`, `workflow_proposal`, `ai_proposal_defects`…), la tâche `pg_cron` et les secrets du coffre de la passe des pastilles passent à l'anglais, **sans alias** ; **les valeurs stockées** (portée, statut, origine, derniers échecs des deux tables) **et les propositions déjà stockées sont converties** (format **`version: 2`**, clés anglaises, vocabulaire du document canonique), les défauts de chaque révision aussi (codes, chemins, clés de valeurs).
  **La fonction edge `ia` devient `ai`** et change de contrat : routes (`/ai/status`, `/ai/suggestions/:id/review`, `/ai/labels/evaluate`, `/ai/inbox/plan`), clés des corps et des réponses (`scope`, `request`, `instruction`, `error`, `reason`, `available`, `model`, `outcome`, `failure`…), codes (`invalid_request`, `suggestion_frozen`, `key_rejected`…), événements du flux et du journal, plan de l'assistant de l'inbox (`set_label`, `file_to_card`, `snooze`, `mark_read`, `forward_to_member`…), sortie des pastilles (`labels`) ; le **simulateur** devient `ollama-simulator` (`AI_SIMULATOR_HOST`, en-tête `x-ai-simulator`). La webapp, le seed, les tests et les documents suivent dans le même changement ; l'écran est identique à l'œil.
  La migration est **rejouable** (garde d'ensemble de `docs/SPEC-test-harness.md` §3.24), **refuse** une valeur, un code, une clé ou une version inconnus, vérifie la conversion de chaque proposition par sa conversion inverse, et **lève si un ancien nom subsiste** ; son inverse ramène les propositions en `version: 1`. Une garde de clôture (`scripts/verify-ia-anglais.sh`) balaye le catalogue et les fichiers du domaine : plus aucun ancien nom. Règle 10 du `docs/DAT.md` §12 bis : un lot de conversion couvre le domaine entier. Contrat §2.94 (à jouer **après** la `0212` du lot 3 et **avec** la fonction `ai` recréée et la webapp, dans la même fenêtre).

### La relève reprend les pièces d'un message connu — `INC-383` (décisions 1078 et 1083)

- Une relève interrompue entre deux pièces d'un message ne fait plus perdre les pièces suivantes : la relève suivante compare les pièces du message à celles de la base, par empreinte, et pose seulement celles qui manquent (sans redéposer ni dupliquer). L'échec d'une pièce est journalisé sans nom de fichier ni contenu (`piece_en_echec`).
- Un outil de recompte à la source, `python -m mail_sync.recompte --compte <uuid>` : lecture seule par défaut (IMAP en `EXAMINE`), `--reparer` pose les pièces manquantes — et laisse au service un message en base depuis moins de quinze minutes (`--delai-minutes`) ; il lit un message à la fois, ne télécharge pas un message de plus de 20 Mio et dit sa mémoire de pointe, et se joue dans un conteneur à part (contrat §2.93).
- **À la livraison** : l'image `mail-sync` seule (contrat de déploiement `docs/PROD_MIGRATIONS.md` §2.93) ; aucune migration, aucune variable.
### Campagnes : l'arrêt d'`ouvrir` arrête tout l'arbre, la section « Suites » de `verify-droits-fins.sh` se borne — `INC-386`, `INC-387` (décisions 1078 et 1081)

- `scripts/lib/campagne.sh ouvrir` : un `SIGTERM` reçu arrête la commande ET tous ses descendants (attente de 15 s, puis `KILL`) avant de rendre le verrou, au lieu de ne tuer que le fils direct.
- `scripts/verify-droits-fins.sh` : la section « Suites » joue les specs de son unité (`--suites-completes` pour les suites entières) et garde la sortie de chaque suite. Outillage de développement seulement : aucun effet sur le produit ni sur la production.
### Harnais longs : base cassée, journaux du seed, test aléatoire — `INC-125` (a), `INC-383` (b), `INC-384` (c) (décisions 1078 et 1080)

- `verify-harness.sh` refuse de démarrer, et s'arrête entre deux suites, quand le témoin « reconstruction inachevée » est posé : il ne joue plus 2 h 23 sur une base seedée à moitié.
- L'échec final du seed d'une reconstruction verse dans son journal la fin des journaux de `mail-sync`, `clamav`, `storage` et `kong`.
- `supabase/functions/session/chiffrement.test.ts` n'est plus faux une fois sur 2 500 par hasard. Outillage de développement seulement : aucun effet sur le produit ni sur la production.

### Le temps et le coût du personnel en anglais — `INC-286` lot 3 (décisions 1050, 1056 et 1073)

- **Migration `0212`** : `saisies_temps` devient `time_entries` (`jour` → `worked_on`), `couts_personnel` `staff_costs` (`date_effet` → `effective_on`, `cout_quart` → `day_quarter_cost` — le coût d'un quart de journée —, `devise` → `currency`), `temps_valorise` `valued_time` (`montant`, `devise` → `amount`, `currency`), sept politiques, six fonctions d'appui renommées, sept reprises. **Un renommage pur : aucune ligne touchée**, empreinte comparée avant et après ; rejouable ; migration inverse hors du runner. La webapp, le service `mcp`, le seed, les tests et les documents suivent. **À livrer avec la webapp et l'image `mcp`, dans la même fenêtre, après la `0211`** (contrat `docs/PROD_MIGRATIONS.md` §2.93). Les écrans « Temps » et « Coût du personnel » sont identiques à l'œil.

### Déployé en production, 2026-11-30 — seize empreintes réinscrites, la migration 211, la webapp et le manuel

Cellule Spark `crm`, révision `7cc4d8ea` (décision 1079, un `pg_dump -Fc` et une copie du registre avant). **Vérifié** : seize
empreintes égales aux fichiers ; registre à 208 ; journal de la plateforme converti à comptes égaux ; `index-BOo2LcyW.js` servi ;
`verifier.sh` 35/36 (`realtime`) ; manuel publié (619 fichiers). Le constat d'usage du responsable reste à faire (contrat §2.92).

### Reconstruction de la base de développement — `INC-298` (a) (décisions 1067 et 1074)

- La remontée de `reconstruire_base_dev` ne recrée plus les services qu'elle n'a pas retirés (`up --wait --no-recreate`) : une image de `webapp` reconstruite par un autre harnais ne fait plus recréer `webapp`, qui décalait les adresses du réseau et faisait servir la page de Studio à la place de `/rest/v1/` (le seed échouait en 404 HTML). Outillage de développement seulement : aucun effet sur le produit ni sur la production.
### Seize migrations rejouables — `INC-374` (décisions 1056, 1066 et 1070)

- Les migrations `0106`, `0125`, `0132`, `0134`, `0148`, `0152`, `0174`, `0176`, `0178`, `0179`, `0180`, `0183`, `0185`, `0197`, `0201` et `0208` se rejouent désormais sans erreur sur l'état qu'elles produisent ; ce qu'elles posent au premier passage ne change pas, aucun effet de schéma. `verify-migrations.sh` n'a plus d'exemption et ses copies à transaction propre sont jouées sans leurs instructions de transaction.
- **À la livraison** : la réinscription des seize empreintes au registre de production, **avant** tout `--migrate` (contrat de déploiement `docs/PROD_MIGRATIONS.md` §2.91). Aucune migration nouvelle, aucune variable, aucun service à redéployer.

### Preuves d'interface des couloirs et du cadre isolé — `CRM-130` T4, `INC-382` (décisions 1069 et 1072)

- **Les E2E des couloirs sur le channel du jeu** : `couloirs-board` lit le channel « Couloirs » (quatre bandes, « Hors couloir », repli de la lectrice) sans y écrire ; replier, déplier et les gestes (créer, importer, ordonner, supprimer, refus) travaillent sur un channel jetable de `studio-web`, retiré avec ses couloirs après chaque test ; `maintenance` n'est plus employé par ces preuves ; `verify-couloirs.sh` constate qu'aucune preuve n'a laissé de reste (38 contrôles). Outillage de développement : rien ne change dans le produit livré.
- **Le message de trace du cadre isolé n'est plus consommé avant la naissance du cadre** : un scénario qui ouvre un mail à image intégrée attend le rendu du cadre avant de consommer le message nommé de Playwright (`pastilles-inbox`, `filtres-rapides-pastilles`) ; un scénario déterministe (`cadre-isole-tardif`, stockage retardé) le prouve. Outillage de développement : rien ne change dans le produit livré.

### Déployé en production, 2026-11-29 au soir — la migration 210, la webapp, l'image `mcp` et le manuel

Cellule Spark `crm`, révision `a052796a` (décision 1068, un `pg_dump -Fc` avant). **Vérifié** : registre à 207 lignes ; `mcp`
reconstruite, saine ; `index-nk3Yvtmz.js` servi ; `verifier.sh` 35/36 (`realtime`) ; manuel publié (619 fichiers). Le constat
d'usage du responsable reste à faire (contrat §2.90).

- **INC-278, « Aujourd'hui » est toujours aujourd'hui** : `campagne.sh seed-du-jour` et `ouvrir --seed-du-jour` rejouent le seed entier quand le jour de son dernier passage n'est pas le jour courant (les mesures d'échéances de « Ma journée » ne rougissent plus le lendemain). Outillage de développement : rien ne change dans le produit livré.
- **INC-150, l'alias npm `verify:identites` est retiré** : les harnais gardent une façade unique, leurs scripts. Outillage de développement : rien ne change dans le produit livré.
- **INC-379, une reconstruction interrompue laisse un témoin** : la garde de campagne et `./runDev.sh` refusent (code 76) tant qu'elle n'est pas réparée, en nommant la commande (`./resetMe.sh --yes`). Outillage de développement : rien ne change dans le produit livré.
- **INC-339 (1), les comptes de tracks, de workspaces et de lignes lisibles** de `verify-seed.sh`, `verify-authz.sh` et `verify-droits-fins.sh` sont nommés ou calculés : la corbeille de `legacy-2023` et le second espace « Studio Lumen » ne les périment plus. Outillage de preuve : rien ne change dans le produit livré.
- **INC-312, le seed attend l'envoi de démonstration au-delà de la reprise du worker** (150 s au lieu de 60) et cite son état à l'échec. Outillage de développement : rien ne change dans le produit livré.
- **INC-376 et INC-377, deux harnais qui n'abîment plus la base ni le verrou** : `verify-tracks.sh` ne rejoue que les specs de son unité ; `verify-migrations.sh` restaure la base même quand il échoue. Outillage de preuve : rien ne change dans le produit livré.
- **`CRM-130` T4 — le jeu de démonstration, le manuel et le harnais des couloirs** (décisions 1034 et 1059) : le jeu de démonstration porte un channel « Couloirs » dans « Studio web » — dix affaires, quatre couloirs (un par sélection, deux par règle, un général importé, un replié et vide), quatre affaires hors couloir — créé par les vraies fonctions, sous les jetons de l'administratrice et de Driss ; le manuel gagne la section « Les couloirs d'un tableau » (chapitre 9, dix images prises sur ce channel) ; l'écran des droits du connecteur dit que « Structure » couvre aussi les couloirs du board ; `scripts/verify-couloirs.sh` rejoue les preuves de l'unité avec sa contre-épreuve. Le channel de démonstration ajoute un dixième channel et dix affaires aux comptes de l'espace : les harnais qui les comptent sont révisés dans le même changement.
- **`CRM-130` T4 / `INC-381` — la lecture des couloirs d'un channel par ensemble** (migration `0210`, décision 1054) : un channel de cent affaires et cinq couloirs de règle ouvrait son board en **31 secondes** (la base relisait la carte une fois par affaire et par règle) ; il l'ouvre en **0,15 seconde**, et « Couloirs » (dix affaires) en 0,09 seconde au lieu de 0,9. Les couloirs contiennent exactement les mêmes affaires qu'avant (preuve : `0196_couloirs_lecture_par_ensemble`, 36 assertions). Aucune signature, aucune table, aucun droit ne change ; **la migration part avant la webapp**. En production, aucun couloir n'existe encore : rien n'y change.
- **`CRM-130` T3 et T5, revue de `p2enjoy-crm-06`** (décision 1049) : retirer une affaire par le connecteur ne sort plus l'affaire d'un AUTRE couloir que celui qu'on nomme (refus `card_not_in_lane`, rien d'écrit) ; « Modifier » un couloir de règle ne réécrit plus le fuseau ni ne supprime le filtre d'un champ archivé, et reste éteint sans changement ; les lectures qui échouent dans le formulaire le disent avec « Réessayer » ; la confirmation « supprimer pour tous » dit le nombre de channels relu ; le connecteur refuse un identifiant d'affaire mal formé en nommant l'argument et ne rend plus « 0 » pour un aperçu illisible.
- **`CRM-130` T3 — créer, modifier, ranger et importer les couloirs depuis le board** (décisions 1031 et 1047) : un bouton « Couloirs » dans la barre du board ouvre « Nouveau couloir par règle… » (nom, portée, critères de la vue liste, aperçu du nombre d'affaires retenues, règle vide refusée), « Nouveau couloir par sélection… » (une case sous chaque carte, le glisser-déposer d'étape suspendu, l'exclusivité dite avant le geste) et « Importer un couloir… » (les couloirs du track et de l'espace, le conflit refusé avec son nombre d'affaires). Chaque bande porte un menu « Actions du couloir » : modifier, monter, descendre, ajouter ou sortir des affaires, retirer du channel (sans confirmation), supprimer — avec confirmation qui nomme le couloir, et le nombre de channels pour un couloir général. Les commandes qu'un droit refuse restent visibles, éteintes, avec leur motif ; la base décide. Design system §5.119. **Livrée avec T2 et T5, et avec le manuel de T4.**
- **`CRM-130` T2 — le board d'un channel rend ses couloirs** (décisions 860 à 864 et 1046) : un channel qui porte des couloirs montre **une bande par couloir** sous une rangée d'en-têtes de colonnes unique, précédée de « Hors couloir » pour les affaires qu'aucun couloir ne retient ; chaque bande se **replie** (pour tout le monde si vous écrivez les affaires du channel, pour vous seul sinon), dit son nombre d'affaires, sa nature (règle ou sélection) et si elle est importée ; une lecture de couloirs qui échoue laisse le board, avec un bandeau et « Réessayer ». Un channel sans couloir se rend comme avant. **Créer, modifier, importer et ordonner à l'écran est la tranche T3** : jusque-là, seul le connecteur crée un couloir. Design system §5.118.
- **`CRM-130` T5 — le connecteur MCP lit et écrit les couloirs du board** (famille `structure`, décisions 1032 et 1045) : six outils, `crm_lane_list` (les couloirs d'un channel dans l'ordre du board, règle dite en clair, effectif, affaires hors couloir), `crm_lane_rule_preview` (combien d'affaires une règle retiendrait, à appeler avant de créer), `crm_lane_create` (par règle ou manuel, portée déduite), `crm_lane_import`, `crm_lane_update` (nom, règle, affaires d'un couloir manuel avec son exclusivité par channel, rang) et `crm_lane_delete` (supprimer, ou retirer d'un channel un couloir importé ; jamais une suppression pour tous par défaut). Le CRM décide : un couloir de track ou d'espace reste réservé aux administrateurs. Aucune migration ; l'image `mcp` seule part (`docs/PROD_MIGRATIONS.md` §2.90). Manuel, chapitre 33 : la famille « Structure ». **L'E2E d'interface (un couloir créé par l'assistant paraît comme bande du board) attend T2.**
- **`INC-378` — deux preuves de vues du connecteur indépendantes de l'état accumulé** (`mcp/tests/test_integration_vues.py`, décision 1041). Elles posent leurs affaires de sonde dans « Refonte de site » au lieu de lire celles du jeu, que les campagnes d'interface déplacent. Test de développement seul.
- **`INC-286` lot 2 — la plateforme en anglais** (migration `0211`, décisions 1050 et 1053). Le journal de la plateforme (`plateforme_journal` → `platform_events`, ses colonnes `actor_id`, `action`, `details`, `created_at`), les deux colonnes du drapeau superadministrateur
  (`granted_by`, `granted_at`), les seize fonctions `plateforme_*` et `est_superadmin` (→ `platform_list_*`, `platform_create_*`, `platform_set_*`…, `is_superadmin`) et les onze fonctions d'appui du domaine passent à l'anglais, **sans alias** ; **le journal déjà écrit est converti**
  (actions et clés du détail — une entrée d'avant se lit comme avant), le drapeau déjà accordé est conservé, les privilèges de chaque fonction sont repris un par un. La webapp, le seed, les tests et les documents suivent dans le même changement ; l'écran « Plateforme » est identique à l'œil.
  La migration refuse une action ou une clé inconnue, lève si un corps de fonction cite encore un ancien nom, et est **rejouable** (garde d'ensemble de `docs/SPEC-test-harness.md` §3.24 : son rejeu sur une base qui l'a déjà ne change rien). Contrat §2.92 ; l'application en production se joue **après** le geste du §2.91 (seize empreintes) et **avec** la webapp du même changement.
  Au passage, deux contrôles de `scripts/verify-plateforme.sh` périmés avant ce lot sont corrigés (le seed porte deux espaces depuis `CRM-161`, la citation de `CRM-101` se cherche dans l'en-tête et non dans ses six premières lignes), et les dégradations des harnais `verify-plateforme.sh` et `verify-prefixe-adresses.sh` prennent leurs blocs de fonction au catalogue, non dans les anciennes migrations.

### Déployé en production, 2026-11-29 — les migrations 208 et 209, l'image `mcp`, la webapp et le manuel

Cellule Spark `crm`, révision `ce1a65d6` (décision 1035, un `pg_dump -Fc` avant). **Vérifié** : registre à 206 lignes ; droits et
journal du connecteur égaux avant et après par la table de correspondance ; `mcp` reconstruite, saine ; `index-CS_klJR8.js` servi ;
`verifier.sh` 35/36 (`realtime`) ; manuel publié (609 fichiers). Le constat d'usage du responsable reste à faire (contrat §2.88).

- **CRM-130 T1, les couloirs du board en base** (migration `0209`, décisions 860 à 864, 1007, 1009 et 1028) : trois tables et treize fonctions ; l'appartenance d'une affaire à un couloir est calculée en base, une fois, pour l'écran et pour le connecteur ; l'exclusivité d'un rattachement dans un seul couloir manuel d'un channel est tenue par un déclencheur ; un couloir de portée `channel` ou `track` suit son track quand le super-administrateur le déplace. Aucun écran avant la tranche T2 : le board se rend comme avant.
- **Lot G, les harnais gardent la sortie du seed et nomment leurs listes** : sept harnais citent la fin du journal du seed à son échec (au lieu de la jeter) ; `verify-catalogue.sh` et `verify-channels.sh` nomment leurs déclencheurs et leurs channels. Outillage de preuve : rien ne change dans le produit livré.
- **INC-339 (3), le contrôle des jetons suit les fonctions qui reconstruisent** : `verify-cards.sh`, `verify-channels.sh`, `verify-copie-workflow.sh` et `verify-droits-fins.sh` redemandent leurs jetons (300 s) après une reconstruction. Outillage de preuve : rien ne change dans le produit livré.
- **INC-355, `verify-mail-inbox.sh` nomme les politiques de `storage.objects`** : les cinq, chacune bornée à son bucket, au lieu d'en compter une ; deux dégradations depuis la base prouvent qu'il mord. Outillage de preuve : rien ne change dans le produit livré.
- **INC-275, le témoin du temps réel de `commentaires.spec.ts` attend l'événement de preuve lui-même** : un canari tardif ne conclut plus la preuve (rouge avant par injection d'un canari tardif, 3 sur 3 ; vert après, 3 sur 3). Preuve seule, produit inchangé.
- **`INC-286` lot 1 — le connecteur MCP en anglais** (décisions 992, 1004 et 1030). Les trois tables du registre (`mcp_accounts`, `mcp_grants`, `mcp_calls`), leurs colonnes, huit fonctions, les familles (`cards`, `revenues`, `time`, `goals`, `mail`), les actions (`read`, `create`, `update`, `delete`)
  et les issues du journal passent à l'anglais, **sans alias** ; les droits déjà accordés et les lignes du journal sont convertis, aucun n'est perdu. Le service `mcp`, la webapp, le seed et les tests suivent dans le même changement. Aucun changement visible : l'écran « Connecteur MCP »
  est le même. Les codes d'erreur et le journal de la plateforme restent (lots suivants). Contrat §2.88.

### Déployé en production, 2026-11-28 au soir — la migration 207, `functions` recréée, la webapp et le manuel

Cellule Spark `crm`, révision `a297907d` (décision 1015, un `pg_dump -Fc` avant). **Vérifié** : registre à 204 lignes ;
`index-D061TzYZ.js` servi ; `functions` recréée, saine ; `verifier.sh` 35/36 (`realtime`, un redémarrage antérieur à la fenêtre) ;
manuel publié (609 fichiers). Le constat d'usage du responsable reste à faire (contrat §2.87).

- **INC-375, la pile de développement ne redémarre plus d'elle-même** au démarrage de la machine (décision 1011) : `docker-compose.dev.yml` pose `restart: "no"` pour chacun des 21 services ; après un redémarrage de la machine, relancer `./runDev.sh`. La production et la cellule Spark ne changent pas. Outillage de développement.
- **INC-142 c, `move-card.spec.ts` ne laisse plus de point d'étape** sur la card seedée `…0c3` (audit suite par suite avec `mesurer-residus.sh`). Outillage de preuve : rien ne change dans le produit livré.
- **INC-373, `verify-workflows.sh` ne rejoue que les specs de son unité** (`--suites-completes` rétablit les suites entières) et nomme les triggers et les workflows globaux du seed au lieu de les compter. Outillage de développement : rien ne change dans le produit livré.
- **Tri du lot des intermittents d'interface** (INC-310 et fiches liées) : sous `lg`, la commande de recherche à icône donne le focus au champ, et `Échap` ferme la palette (INC-284) ; la grille de temps accepte une flèche frappée dès la prise de focus d'une case remplie (INC-287) ; les captures attendent la fin des transitions de la barre latérale (INC-237). Les fiches non reproduites au rejeu restent ouvertes jusqu'à la prochaine campagne complète ; les 503 de transport de `session/prolonger` sont ajoutés à INC-311.
- **`CRM-166` T1 — la fonction de l'assistant de l'inbox** (décisions 994 et 997). `POST /ia/inbox/plan` lit, avec le jeton de la personne, des fils choisis (cinq au plus par lot), les envoie au modèle avec
  la demande écrite, les pastilles, les affaires et les membres de l'espace, contrôle la sortie — une clé, un fil ou une action inconnus sont rejetés et comptés — et rend un plan, sans rien écrire
  dans la messagerie. Voie `_ia-inbox` : le plan ne bloque ni l'assistant de conception ni la passe des pastilles. Trois fonctions de lecture en base. L'écran suit (T2). Contrat §2.87.
- **`CRM-166` T2 et T3 — l'assistant IA de l'inbox, son écran et son manuel** (décisions 994, 997 et 1006). Une bulle « Assistant IA » en bas à droite de la liste des messages ouvre un panneau qui ne bloque pas la page : on y écrit une demande pour les
  fils cochés (ou tout le filtre, 50 au plus), le plan arrive lot après lot (cinq fils par lot, progression, annulation), chaque fil s'accepte ou se refuse (« Accepter le plan », « Refuser le plan »), « Tout accepter » applique ce qui n'a pas de confirmation.
  Chaque action passe par le geste de la page ; supprimer partout et bloquer l'expéditeur gardent leurs confirmations. L'état sans IA est dit. Aucun droit nouveau, aucune variable : le plan emploie le serveur de modèle de l'assistant de conception.
  Le manuel (chapitre 12, « Demander un plan à l'assistant IA ») et ses images suivent. Contrat §2.87.

### Déployé en production, 2026-11-26 au matin — les migrations 203, 204 et 206, la webapp, l'image `mcp`, le runner et le manuel

Cellule Spark `crm`, révision `66a7bb3a` (décision 1003, un `pg_dump -Fc` avant). **Vérifié** : registre à 203 lignes ;
`index-dPS-0TXh.js` servi ; `mcp` reconstruite, saine ; `verifier.sh` 35/36 (`realtime`, un redémarrage antérieur à la fenêtre) ;
manuel publié (608 fichiers). Le constat du responsable reste à faire (contrat §2.81 à §2.86).

- **INC-372, le build ne dépend plus de bash** : la garde `prebuild` d'INC-177 (verrou de campagne) n'est lancée que si `bash` existe ; le build de la livraison dans `node:24-alpine` n'est plus interrompu. Outillage de développement.
- **INC-370, `verify-colonnes-protegees.sh` redemande ses jetons** après chaque reconstruction de la base (le jeton interne d'un script vaut 300 s) ; INC-371 : même correction pour `verify-workflows.sh` et contrôle de sources contre la récidive. Outillage de développement : rien ne change dans le produit livré.
- **INC-368, les harnais d'unité ne rejouent que les specs de leur unité** : `verify-cards.sh` et `verify-colonnes-protegees.sh` ne relancent plus les suites `e2e` entières (`verify-cards.sh` : 63 min → 21 min) ; `--suites-completes` les rétablit. Outillage de développement : rien ne change dans le produit livré.
- **INC-369, `verify-board.sh` montre la cause de son rouge** : au rejeu final des tests unitaires, un échec affiche les lignes en échec, le bilan et la fin du journal. Outillage de développement : rien ne change dans le produit livré.
- **INC-139 b, `verify-board.sh` au contrat actuel** : le harnais lit les routes d'un espace (`enEspace(…)`), exige son motif de dégradation en entier — il pouvait « dégrader » sans rien modifier — et ne compte que les cards du seed ; 73 contrôles, aucune anomalie. Outillage de développement : rien ne change dans le produit livré.
- **INC-367, aucun harnais sans borne de temps** : le verrou de campagne a une durée maximale (`CAMPAGNE_DUREE_MAX`, six heures par défaut : l'arbre de la
  commande est arrêté, le verrou libéré, code 124) et les constructions d'image des harnais sont bornées (`borner`, `VERIFY_BUILD_DELAI`, 1200 s), le
  dépassement étant nommé. Outillage de développement : rien ne change dans le produit livré.

- **INC-318, le runner refuse une migration qui porte sa propre transaction** : `apply-migrations.sh` refuse, avant d'appliquer, un fichier qui contient `begin;`, `commit;`, `rollback;` ou `start transaction;` de premier niveau, sauf les onze fichiers déjà inscrits
  (`0034` à `0043`, `0116`). Sans effet sur la production tant qu'aucun fichier nouveau ne porte de transaction ; part avec le script du runner, sans geste du responsable.

- **INC-361, le récapitulatif du matin cite aussi les mentions du fil d'une organisation** (migration 206, décisions 992 et 1000) : sous « On vous a mentionné », une mention non lue
  dans le fil d'une organisation paraît avec son nom suivi de « (organisation) » et le lien de sa fiche, à l'ancre du commentaire, mêlée aux mentions d'affaires par ordre de
  création ; l'objet du mail la compte, et elle suffit à produire un récapitulatif. Une organisation que la personne ne peut pas lire n'y figure jamais. Le jeu ne pose pas de mention d'organisation (docs/SPEC-seed.md §58) ; manuel §5.6.

- **INC-342 (lot D), trois preuves ne dépendent plus de l'état accumulé de la base de développement** : l'historique des webhooks (E2E et manuel 34) et le compte des
  non lus de `inbox-lecture` ciblent leurs propres lignes et ne retirent que ce qu'ils écrivent, sans relâcher d'assertion. Outillage de test : rien ne change dans le produit livré.

- **INC-142, le relevé des résidus de données** : `scripts/mesurer-residus.sh` relève les lignes de chaque table avant et après une exécution et nomme celles qu'une preuve laisse derrière elle ; `scripts/verify-residus.sh` le prouve (8 contrôles).
  Outillage de développement : rien ne change dans le produit livré.

- **CRM-161 T5, le manuel : « Changer d'espace » complète la liste des pages à bouton « Espace »** (décision 999) : les organisations, le rapport
  mensuel du temps et le Pilotage y entrent ; une capture du panneau du filtre ; créer depuis une page qui rassemble plusieurs espaces nomme
  l'espace de création ; la journée de 7 heures compte tous les espaces ; le chapitre du connecteur dit qu'un outil agit dans un seul espace et que
  le lien de relecture d'un mail préparé ouvre l'espace du mail.

- **INC-194, le focus revient à la commande du bas** : sur l'écran des comptes entrants, annuler le formulaire ouvert depuis la commande du bas (ou celle de l'état vide) rend le focus à cette commande,
  au lieu de le perdre sur la page. Accessibilité clavier ; aucun changement visuel.

- **CRM-161 T4, le connecteur : le lien de relecture d'un mail préparé porte le slug de l'espace** (décision 998) : `crm_mail_prepare` et
  `crm_mail_draft_list` rendent `<site>/<slug de l'espace>/inbox?brouillon=<id>` — l'adresse définitive, qui ouvre la relecture dans l'espace du
  mail sans passer par la redirection ; le slug est lu sous le jeton de la personne avant de préparer quoi que ce soit, et un slug illisible refuse
  au lieu de retomber sur l'ancienne adresse. L'audit des 135 outils du catalogue (29 ancrés sur un espace nommé, 104 sur un objet, 2 multi-espaces)
  devient une garde automatique. Aucune famille, aucune case, aucun outil nouveau ; image `mcp` à redéployer (contrat §2.84).

- **INC-126, la proposition de clé translittère les ligatures** : « Nœud de preuve » propose `noeud-de-preuve` (et non plus `n-ud-de-preuve`) ; `œ`, `æ` et `ß` deviennent `oe`, `ae` et `ss` dans la clé proposée d'un nœud,
  d'un track ou d'un channel. La proposition reste modifiable ; aucun slug existant ne change.

- **INC-366, une reconstruction ne laisse plus une base vide en silence** : `reconstruire_base_dev` attend qu'une route REST réponde en JSON avant de seeder,
  rejoue le seed une fois s'il échoue, et écrit « BASE NON SEEDÉE » si les deux essais échouent. Outillage de développement : rien ne change dans le produit livré.
  **Partie b** : `verify-rendu-modeles-emails.sh` dégrade depuis la définition en base au lieu de rejouer la `0056` — il ne laisse plus de seconde surcharge de `rendre_modele_email`.

- **INC-216 T1, le fuseau de l'espace : les horodatages d'un e-mail se rendent à l'heure de l'espace** (migration 204, décisions 992 et
  996) : `workspaces.timezone` (`Europe/Paris` par défaut, validé), réglé par l'administrateur de l'espace ou un superadministrateur
  (`workspace_set_timezone`, refus en base) ; `card.next_action_at` et les champs communs « date et heure » d'un modèle d'e-mail se
  rendent à ce fuseau, et non plus en UTC. « Studio Lumen »
  est seedé à `America/Montreal`.

- **INC-216 T2, l'écran « Fuseau horaire » des Réglages** (décision 1000) : un administrateur lit et règle le fuseau de son espace sans passer par l'API ; la liste est celle du navigateur, rangée
  par région (le fuseau déjà réglé y figure toujours), l'heure qu'il est dans le fuseau choisi et l'écart avec l'appareil s'écrivent sous le champ, tout membre lit, les autres voient champ et commande
  grisés avec le motif. Le journal d'audit nomme « fuseau horaire ». **Le manuel** (§14.4) dit désormais que les heures des messages suivent le fuseau de l'espace — il disait encore « UTC ».

- **INC-165, une migration ne se pousse plus sans ses types** (décision 992) : le crochet `pre-push` refuse un commit qui ajoute ou modifie
  une migration de `supabase/migrations/` sans modifier `webapp/src/lib/database.types.ts` dans le même commit, sauf si la migration porte le
  commentaire `-- sans effet de types : <motif>`. Outillage de développement : rien ne change dans le produit livré.

- **INC-177, un verrou de campagne entre les preuves qui partagent la pile** (décision 990) : `npm run test:sql`, `e2e:api|ui|mail`,
  le seed, la reconstruction de la base et un `npm run build` pendant que l'aperçu sert `webapp/dist` refusent désormais de se
  lancer de front avec une autre campagne (code 75, détenteur nommé). Une campagne s'ouvre en une fois par
  `scripts/lib/campagne.sh ouvrir -- <commande>` ; `CAMPAGNE_ATTENDRE` attend, `CAMPAGNE_FORCER=1` passe outre. Outillage de
  développement : rien ne change dans le produit livré.

- **Le contrôle des classes voit les gabarits et ne confond plus une comparaison** (`INC-314`, `INC-334`, `INC-184` ; décision 992). Le contrôle qui
  vérifie que chaque classe citée existe dans le CSS produit ne lisait pas les gabarits à interpolation et prenait `role === 'alert'` pour une classe.
  Corrigé, il a révélé trois classes jamais engendrées, désormais remplacées : le retrait des listes à puces de « Plateforme ▸ Tracks » (`pl-6`), l'alignement de leur
  icône (`mt-[2px]`) et la largeur du champ de délai d'un palier de séquence (`w-[128px]`). Contrat §2.82.

- **CRM-161 T3.d, le Pilotage et la saisie du temps de tous les espaces** : pour une personne de plusieurs espaces, le Pilotage
  rassemble les affaires de tous — les deux nombres de tête sur tous les espaces affichés, puis une section par espace avec ses
  propres étapes, un bouton « Espace » pour n'en garder que certains, la portée (track, channel) offerte quand un seul est gardé ;
  la saisie du temps devient une grille de tous les espaces, groupée par espace, chaque case s'enregistrant dans l'espace de sa
  ligne, les totaux du jour comptant tous les espaces ; « Saisir pour » range les collègues par espace administré ; le rapport de
  temps propose les membres de tous les espaces administrés. **Le plafond de 7 heures par jour compte désormais tous les
  espaces de la personne** (migration 203) : un refus ne dit ni les heures déjà saisies ni l'espace. Rien ne change pour une
  personne d'un seul espace. Le manuel (chapitres 28 et 30) le décrit.

### Déployé en production, 2026-11-25 au soir — les migrations 201 et 202, la webapp et le manuel

Cellule Spark `crm`, révision `e550be2d` (décision 993, un `pg_dump -Fc` avant). **Vérifié** : registre à 200 lignes ;
`index-DUE75ltc.js` servi ; `rest` recréé (INC-277), sain ; `verifier.sh` 35/36 (`realtime`, un redémarrage) ; manuel publié
(606 fichiers). Le constat du responsable reste à faire (visible à partir de deux espaces).

- **CRM-161 T3.c, les migrations 201 et 202** : la liste des organisations peut lire plusieurs espaces à la fois et dit
  l'espace de chaque organisation, et le temps valorisé dit l'espace de chaque ligne. Rien ne change encore à l'écran : les
  écrans Organisations et Temps ▸ Rapport, qui s'en serviront, suivent. La webapp et le connecteur livrés continuent de
  fonctionner sans changement.

- **CRM-161 T3.c, les organisations et le rapport de temps de tous les espaces** : pour une personne de plusieurs espaces,
  l'onglet « Organisations » rassemble les organisations de tous, avec une colonne « Espace » et un bouton « Espace » qui
  en isole certains ; les cases « Tracks » et « Catégories » se rangent sous le nom de chaque espace ; la création dit dans
  quel espace elle se fait. Le rapport de temps nomme l'espace de chaque ligne et se filtre de même. Rien ne change pour une
  personne d'un seul espace. Le manuel (chapitres 10 et 28) le décrit.

### Déployé en production, 2026-11-24, tard — la webapp et le manuel

Cellule Spark `crm`, révision `ff2804ee` (décision 988, un `pg_dump -Fc` avant ; aucune migration). **Vérifié** : registre à 198
lignes ; `index-DaTXuXtw.js` servi ; `verifier.sh` 35/36 (INC-277) ; manuel publié (606 fichiers). Le constat du responsable
reste à faire (visible à partir de deux espaces).

### Ajouté

- **Les onglets « À saisir » des coûts et de la rentabilité nomment l'espace de chaque affaire** (`CRM-161` T3.b.2) : à
  partir de deux espaces, sous le titre de l'affaire ; pas sur l'écran de coûts d'un track. Manuel §27 et §29.4.
- **La cloche et la recherche nomment l'espace de chaque élément** (`CRM-161` T3.b.2) : à partir de deux espaces, sous
  chaque notification et chaque résultat ; deux homonymes de deux espaces s'y distinguent. Sans filtre (décision 963).
  Manuel §4.6 et §5.2.
- **La liste des objectifs montre les tableaux de tous vos espaces** (`CRM-161` T3.b.2) : à partir de deux espaces, une
  section par espace, titrée de son nom, chacune avec son ordre ; le bouton « Espace » ; un tableau se crée dans l'espace
  où vous vous trouvez, que le formulaire nomme. Manuel §8.1.
- **Le carnet de contacts montre tous vos espaces** (`CRM-161` T3.b.2) : à partir de deux espaces, une colonne « Espace »
  (deux homonymes s'y distinguent) et le bouton « Espace » ; « Nouveau contact », l'export et l'import restent dans
  l'espace où vous vous trouvez et le disent (« Dans l'espace X »). Manuel chapitre 10.

- **« Ma journée » nomme l'espace de chaque affaire** (`CRM-161` T3.b.2) : à partir de deux espaces, le nom de l'espace
  sous le titre de chaque affaire, le bouton « Espace » sous les onglets de portée ; changer de portée garde le filtre.
  Manuel §6.2.
- **« Rentabilité » et « Coûts » montrent tous vos espaces et disent de quel espace vient chaque track** (`CRM-161` T3.b.1,
  `docs/SPEC-espace-courant.md` §16.3, `docs/DESIGN_SYSTEM.md` §5.115). À partir de deux espaces : la ligne de chaque track
  de « Rentabilité » porte le nom de son espace, le tableau de « Coûts » l'écrit sous chaque track ; le bouton « Espace »
  (dans la barre de filtres de « Rentabilité », au-dessus des graphiques de « Coûts ») isole des espaces, le choix vit dans
  l'adresse (`?espaces=`), et les totaux de « Coûts » suivent. Pour une personne d'un seul espace, rien ne change. Manuel
  §3.2 bis, §26.1 et §29.3. Aucune migration.

### Corrigé

- **Le formulaire d'un contact n'offre plus que les organisations de son espace** (`CRM-161` T3.b.2,
  `docs/SPEC-espace-courant.md` §16.4) : à la création comme à la modification, le sélecteur proposait les organisations de
  tous vos espaces, et choisir celle d'un autre espace finissait sur un refus de la base.

### Déployé en production, 2026-11-24 au soir — la migration 200, l'image `mcp`, la webapp et le manuel

Cellule Spark `crm`, révision `3e0bdc47` (décision 987, un `pg_dump -Fc` avant). **Vérifié** : registre à 198 lignes, la dernière
`0200_consignes_connecteur.sql` ; `mcp` reconstruit après la 200, socle des consignes publié (3 369 caractères) ;
`index-fIR2mR_o.js` servi ; `verifier.sh` 35/36 (INC-277) ; manuel publié (606 fichiers). Le constat du responsable reste à
faire.

- **`CRM-165` T1 — les consignes de la plateforme, en base** (migration 200, décisions 980 et 983). Une table d'une ligne
  garde un texte que le super-administrateur écrit pour compléter les consignes fixes que le connecteur MCP donne aux
  assistants. Seul le super-administrateur le lit et l'écrit, par `platform_set_connector_instructions` ; le service `mcp`
  le lit et publie ses consignes fixes à la clé de service seule. Le texte est borné à 4 000 caractères ; chaque
  modification laisse au journal de la plateforme le geste `connector_instructions_set` avec les longueurs avant et après,
  jamais le texte. Rien n'est encore visible : le service `mcp` (T2) et l'écran (T3) suivent. Migration 200 à appliquer.
- **`CRM-165` T2 — le connecteur envoie les consignes de la plateforme** (décisions 980 et 983). À chaque connexion d'un
  assistant, le connecteur envoie ses consignes fixes, puis, sous un intitulé, le texte de la plateforme ; un texte vide
  n'ajoute rien, et un texte changé vaut à la connexion suivante. Si le texte ne peut pas être lu, les consignes fixes
  partent seules et le journal du service le dit, sans contenu. Le service publie ses consignes fixes en base au démarrage,
  pour que l'écran les montre. Image `mcp` à reconstruire, après la migration 200.
- **`CRM-165` T3 — les consignes de la plateforme se règlent dans l'écran.** Plateforme ▸ Connecteur MCP gagne un bloc
  « Consignes aux assistants », avant le journal des appels : le texte (4 000 caractères au plus, avec un compteur), le
  rappel de n'y écrire ni donnée personnelle ni secret, « Enregistrer », l'auteur et la date de la dernière modification, et
  les consignes fixes du connecteur, repliées. Le journal de la plateforme dit « Consignes du connecteur modifiées », avec
  les longueurs avant et après, jamais le texte. Le manuel gagne le §33.8. Le jeu de démonstration écrit trois consignes
  d'usage.
- **`CRM-161` T3.a — le filtre « Espace » et la provenance, sur « Affaires figées »** (`docs/DESIGN_SYSTEM.md` §5.115). Pour
  une personne de plusieurs espaces, chaque groupe de la page « Affaires figées » nomme son espace, et un bouton
  « Espace » au-dessus de la liste n'en garde que certains ; le choix vit dans l'adresse (`?espaces=`), et un choix sans
  résultat le dit, avec « Afficher tous les espaces ». Une personne d'un seul espace ne voit aucun changement. Premier
  composant partagé des pages globales, que les suivantes reprendront. Aucune migration ; webapp à livrer.
- **`INC-365` — le bloc « Relance automatique » n'affirme plus rien avant d'avoir lu** (décisions 985 et 986). Sur la fiche
  d'une affaire, le bloc rendait « Aucune relance n'est armée » et offrait d'armer pendant la lecture de l'inscription, puis
  basculait sur une relance armée ; ses deux listes affirmaient de même « aucune séquence » ou « aucune adresse ». Il rend
  désormais un squelette tant que les trois lectures sont en cours (`docs/DESIGN_SYSTEM.md` §5.42). Contrat §2.78.

### Déployé en production, 2026-11-24 — l'image `mcp` et la webapp

Cellule Spark `crm`, révision `4d836b4e` (décision 984, un `pg_dump -Fc` avant ; aucune migration). **Vérifié** : registre à 197
lignes ; `mcp` reconstruit, sain, portant la fenêtre de renouvellement ; `/sante` et `/pret` à 200 ; `index-5oYLKvU3.js` servi ;
`verifier.sh` 35/36 (INC-277) ; manuel publié (604 fichiers). Le constat du responsable reste à faire.

- **CRM-164 — le connecteur ne coupe plus la session d'un assistant qui renouvelle deux fois le même jeton** (décisions 978
  et 979). Pendant 30 s, un jeton de renouvellement tout juste remplacé rend, pour le même client, la même paire que le
  premier renouvellement. Rien n'est émis ni allongé, et la fenêtre se ferme dès que la paire rendue n'est plus vivante.
  Deux renouvellements simultanés n'en font qu'un. Hors de la fenêtre, le refus reste. Toute erreur de protocole (statut
  HTTP en erreur, `error` JSON-RPC, exception) laisse au journal une ligne `protocole_erreur` ou `protocole_exception` :
  méthode, outil, code, durée, taille, et jamais le message, un argument ni un jeton. Image `mcp` à reconstruire.
- **`CRM-161` T3.a — les non-lus de chaque espace, aussi sur un petit écran.** Sur un téléphone, la section « Espaces » du
  repli du fil d'Ariane montre désormais les messages non lus de chaque espace dès son ouverture : ils sont lus une fois par
  page, et le menu des espaces comme le repli les partagent.
- **`CRM-161` T3.a — « Expédier depuis » n'offre que les identités de l'espace de l'affaire.** Une personne qui a une identité
  d'expédition dans un autre espace ne la voit plus proposée dans le formulaire d'envoi d'une affaire, où elle ne pouvait pas
  servir.

### Déployé en production, 2026-11-21 au soir — les migrations 195 à 199, la webapp, `functions` et le manuel

Cellule Spark `crm`, révision `377ac6e5` (décision 977, un `pg_dump -Fc` avant). **Vérifié** : registre à 197 lignes, la
dernière `0199_bail_passe_pastilles.sql` ; slug `crm` ; `functions` redémarré et sain ; la tâche des pastilles vise toujours
la même adresse ; `/crm/inbox` servi ; `index-CYoKL-SE.js` ; `verifier.sh` 35/36 (INC-277) ; manuel publié (604 fichiers). Le
constat du responsable reste à faire.

- **CRM-162 T1 — déplacer un track entier d'un espace à un autre, en base** (migration 197, décisions 964, 966, 968, 969
  et 972). Au super-administrateur seul : un aperçu chiffré (ce qui part, les référentiels réutilisés ou créés, la valeur
  des temps au départ et à l'arrivée, les mails déjà présents, les refus listés), puis le déplacement en une transaction,
  confirmé par le nom du track et journalisé. L'ancienne adresse d'une affaire continue d'aboutir ; l'ancienne adresse du
  track se résout en sa nouvelle ; le déplacement inverse rend l'état de départ.
- **CRM-162 T2 — l'écran du déplacement d'un track** (migration 198). Plateforme ▸ Espaces ▸ la fiche d'un espace gagne un
  bloc « Tracks » : chaque track, ses channels et ses affaires, et « Déplacer vers un autre espace ». Le choix de l'arrivée
  montre l'aperçu chiffré ; s'il y a des refus, ils sont listés et la commande n'est pas offerte ; sinon, la saisie du nom
  du track ouvre « Déplacer le track ». Le succès mène à la fiche de l'espace d'arrivée. Le journal de la plateforme dit
  « Track déplacé », l'historique de chaque affaire « Déplacée avec son track » ; un bloc d'objectifs qui cite un channel
  d'un autre espace nomme cet espace.
- **CRM-162 T3 — l'ancienne adresse d'un track déplacé, et le manuel.**
  - **L'ancienne adresse** : `/<départ>/tracks/<track>` mène à la nouvelle, channel et vue compris, sans entrée d'historique.
    Une personne qui n'est pas membre de l'espace d'arrivée reste sur « Track introuvable ».
  - **Le manuel** : la section 32.6 bis « Déplacer un track vers un autre espace », avec sept images. Le §32.1 dit l'exception
    du superadministrateur : la fiche et l'aperçu d'un déplacement lui nomment des tracks, des affaires et des personnes
    d'un espace dont il n'est pas membre.
  - **Les données de démonstration** : « Studio Lumen » porte des homonymes, si bien que l'aperçu d'un track du seed
    montre des référentiels réutilisés et créés, et un refus.
- **CRM-163 — l'assistant répond pendant une passe des pastilles** (migration 199, décision 973). Pendant qu'une passe
  évaluait les pastilles des mails, tout autre appel à l'assistant échouait au bout de 10 s, et la passe suivante aussi :
  11 échecs en 20 h en production. La passe a désormais sa propre voie dans le runtime des fonctions, et une passe n'est
  plus réveillée tant que la précédente tourne. Reste une limite : deux générations de l'assistant lancées en même temps
  se bloquent encore.
- **`CRM-161` T1 — l'inbox d'un espace.** Un membre de plusieurs espaces voyait, dans « Non classés » et dans les compteurs de
  l'inbox, les mails de tous ses espaces. La base ne rend plus que l'espace demandé :
  - la liste, la mention des fils masqués et l'arborescence prennent l'espace, obligatoire (migration `0195`) ;
  - les actions groupées l'exigent dans leur portée ;
  - l'outbox, les mails préparés et l'état de la messagerie sont filtrés par espace ;
  - une nouvelle lecture compte les non-lus de chaque espace, pour le menu des espaces à venir.
  Rien ne change à l'écran pour un espace unique. Contrat §2.67 : la migration et la webapp partent dans la même fenêtre.
- **`CRM-161` T2.a — l'espace en tête des adresses.** Les adresses de l'inbox, des tracks et des réglages portent le nom
  court de l'espace (`/crm/inbox`, `/crm/tracks/…`, `/crm/reglages/…`) : deux onglets travaillent sur deux espaces, chacun
  avec sa barre latérale et son fil d'Ariane, sans rien stocker. Les anciennes adresses et les liens déjà envoyés mènent à
  la même page, dans l'espace de leur ressource. Une adresse d'un espace inconnu dit « Espace introuvable ». Un espace ne
  peut plus prendre pour nom court un mot que l'application emploie dans ses adresses (migration `0196`). Contrat §2.68.
  Le carnet de contacts et le pilotage suivent eux aussi l'espace ouvert dans l'onglet : ils additionnaient tous les
  espaces de la personne (deux lignes « Prospection » au pilotage).
- **`CRM-161` T2.c — les réglages d'un espace ne montrent que lui.** Étiquettes, arborescence, workflows, catalogue, boîtes,
  identités, modèles d'affaires et d'emails, séquences de relance et corbeille ne listaient pas que l'espace ouvert : un
  membre de plusieurs espaces y voyait les éléments de tous. Changer d'espace recharge la page entière. Aussi les
  suggestions de l'IA en revue, dans Réglages ▸ Workflows. À l'ouverture d'un onglet, la page attend que les espaces soient
  lus, sous un squelette : elle s'affichait avant, et Réglages ▸ Workflows pouvait alors ouvrir le workflow par défaut d'un
  autre espace. Enfin, dans une affaire, les choix de contact (formulaire, bloc « Contacts ») et l'aperçu des
  modèles d'emails ne proposent plus que l'espace de l'affaire ou du modèle : un contact d'un autre espace y était offert,
  puis refusé à l'enregistrement. De même la grille de saisie du temps (les tracks d'un autre espace) et la relance
  automatique d'une affaire (ses séquences et ses identités).
- **`CRM-161` T2.b — le menu des espaces.** Pour qui est membre de plusieurs espaces, le premier niveau du fil d'Ariane
  devient un menu : l'espace ouvert coché, les messages non lus de chaque espace, un point bleu quand un autre espace en a.
  Choisir un espace mène à la même page dans l'autre espace (l'inbox depuis une affaire ou un track) ; le changement est
  annoncé aux lecteurs d'écran. Le manuel le décrit (§3.2 bis). Les données de démonstration portent un second espace,
  « Studio Lumen ». Sans effet visible pour qui n'a qu'un espace.

### Déployé en production, 2026-11-21 — les migrations 193 et 194, la webapp, l'image `mcp` et le manuel

Cellule Spark `crm`, révision `dd9ac2c3` (décision 962, un `pg_dump -Fc` avant). **Vérifié** : registre à 192 lignes, la
dernière `0194_concerne_reponses_affaire.sql` ; Spam cachée ; `concerns_me` lit `card_placements` ; `mcp` reconstruit et
sain ; `index-CHZfFhR0.js` servi ; `verifier.sh` 35/36 (INC-277) ; manuel publié (596 fichiers). Le constat du responsable
reste à faire.

- **CRM-160 — « Seulement moi » montre les réponses reçues dans une affaire** (migration 194, décisions 959 et 960). La
  réponse à un mail envoyé depuis une affaire n'est adressée qu'à l'adresse de l'affaire : elle ne concernait personne, et
  la case cochée la cachait à tous. Un message reçu et rattaché à une affaire concerne désormais aussi qui a écrit dans sa
  conversation et le responsable de chaque rattachement non archivé de l'affaire ; jamais les abonnés, et aucune
  notification. Les compteurs, la portée des actions groupées et `only_me` du connecteur suivent. L'état vide de la case
  le dit ; le manuel (§12.2) aussi. Données : seed §53, une réponse reçue à la seule adresse de Vertuo.

- **CRM-159 T1 — les pastilles cachées, en base** (migration 193, décisions 957 et 958). Une pastille de mail porte un
  drapeau « cachée » (`mail_labels.hidden`), réglé par qui administre l'espace ; « Spam » est cachée d'office dans chaque
  espace existant et créé. Un fil dont un message porte une pastille cachée n'est rendu par la liste de l'inbox
  (`inbox_messages`), ses compteurs, la portée des actions groupées et la recherche globale que si l'une de ses pastilles
  cachées est activée dans les filtres ; une mention les compte (`inbox_hidden_counts`, `search_hidden_mail_counts`).
  La fiche d'une affaire, le message ouvert et la corbeille ne masquent rien.
- **CRM-159 T2 — les pastilles cachées, à l'écran.** La liste de l'inbox est lue par la fonction de la base ; sous la
  liste, « N fils masqués (Spam) » active la pastille d'un geste, et le focus passe à sa bascule. La bascule d'une
  pastille cachée porte l'icône `EyeOff` et le dit dans son nom accessible. Réglages ▸ Pastilles des mails : la case
  « Cacher ses mails dans l'inbox » et la mention « Cachée ». La palette de recherche dit « N mails masqués (Spam) » et
  mène à l'inbox, la pastille activée.
- **CRM-159 T3 — le connecteur.** `crm_mail_label_list` rend `hidden` pour chaque pastille ; `crm_search` écarte les mails
  des fils masqués et rend `hidden_mails`, leur compte par pastille, là où la matrice ouvre la messagerie.
  `crm_card_mail_list` ne change pas, et aucun outil n'écrit le drapeau.
- **CRM-159 T4 — le seed, le manuel et le contrat.** Seed §52 : deux mails déposés dans la boîte système, relevés et
  pastillés par la vraie passe, l'un Spam, l'autre Spam et Lead. Manuel §4.6, §12.2 et §12.6, avec deux images nouvelles
  et la fiche d'une pastille renouvelée. Contrat §2.65 : la migration 193, la webapp et l'image `mcp` dans la même fenêtre.

### Déployé en production, 2026-11-20 — la migration 192, la webapp, l'image `mail-sync` et le manuel

Cellule Spark `crm`, révision `3df3bd7e` (décision 956, un `pg_dump -Fc` avant). **Vérifié** : registre à 190 lignes, la
dernière `0192_domaine_absent_envoi.sql` ; `mail-sync` reconstruit, sa boucle d'envoi démarrée (30 s) ; le mail en attente de
Thomas parti (`sent`), premier envoi réel de la production ; `index-B_4CryHK.js` servi ; `verifier.sh` 35/36 (INC-277), la
file d'envoi à jour ; manuel publié (594 fichiers). Le constat du responsable reste à faire.

### `CRM-157` T3 — la messagerie dans le guide de démarrage

- Le guide passe à huit étapes : « Raccorder une boîte de réception » cède la place à la boîte de réception de l'espace
  (testée), au domaine des adresses d'affaire (le lien vers la fiche de l'espace pour un super-administrateur, sinon qui
  le règle, et l'alias à créer chez l'hébergeur expliqué) et à votre adresse d'expédition (testée), mesurés dans l'espace
  ouvert.
- La mesure ne repart plus en entier quand l'espace courant arrive ; tant qu'il se lit, la messagerie reste en chargement.
- Seed §51 : l'adresse d'expédition de Camille testée par le vrai geste. Manuel §2 ; contrat §2.64.

### `CRM-157` T2 — l'envoi impossible sans domaine, dit avant qu'on rédige ; les refus d'envoi dits en clair

- Le formulaire d'envoi (et la relecture d'un mail préparé) prévient en tête quand l'espace n'a pas de domaine
  d'adresses d'affaire : « Mettre en file » est éteint avec ce motif, la rédaction reste possible, et le
  super-administrateur y trouve le lien vers la fiche de l'espace.
- Les refus de la mise en file sont dits un par cause : le domaine absent, l'affaire indisponible, le destinataire
  manquant, le message vide — et non plus « Cette affaire ne peut pas recevoir de réponse, ou le message n'a pas de
  destinataire ».
- Le refus d'armer une relance sans domaine a son texte ; une relance arrêtée faute de domaine est dite sur la fiche.
- Manuel §12.3, §16.5, §16.6 ; `docs/DESIGN_SYSTEM.md` §5.110 ; `docs/SPEC-mail-subsystem.md` §33.3, §33.4.

### `CRM-158` — la file d'envoi se vide seule : la boucle d'envoi de `mail-sync`

- **Défaut de production corrigé** (décision 952) : rien n'appelait la passe d'envoi, et aucun mail ne partait. `mail-sync`
  vide désormais la file **toutes les trente secondes**, par une boucle démarrée avec le service (`PiloteEnvoi`, décision
  954). Une passe pleine enchaîne aussitôt. Le backoff, la reprise des orphelins et le quota restent ceux d'avant.
- La route `POST /internal/v1/outbox/flush` et la boucle font la même passe (`envoi.executer_passe`).
- **La supervision dit si la file vieillit** :
  - `outbox_stale` en `WARNING` au-delà de cinq minutes de retard ;
  - un contrôle 10 dans `scripts/spark/verifier.sh` (`scripts/lib/file-envoi.sh`, éprouvé par
    `scripts/verify-file-envoi.sh`) ;
  - les compteurs de `outbox_flushed` et des lignes `envoi_*` sortent enfin au journal (`SAFE_FIELDS`).
- En développement seulement, une route `dev/outbox-loop/hold` retient la boucle pour les preuves qui mettent en file sans
  vouloir envoyer. Elle rend 404 hors de `dev` et expire seule en dix minutes au plus.
- Les preuves et le seed qui comptaient sur leur propre passe lisent le sort de leur envoi sur sa ligne (décision 51).
  `e2e/mail/envoi-automatique.spec.ts` prouve qu'un envoi part dans la minute, sans aucun appel à la route.
- **Livraison** : aucune migration, aucune variable ; l'image `mail-sync` est à reconstruire, après avoir relu la file
  (`docs/PROD_MIGRATIONS.md` §2.63).

### `CRM-157` T1 — l'espace sans domaine refusé par son nom, et une relance due arrêtée (migration 192)

- Sans domaine d'adresses d'affaire, `queue_outbound_email` (donc la mise en file d'un mail préparé) et
  `armer_sequence_relance` refusent par `workspace_reply_domain_missing`, et non plus par `card_not_available`.
- Une relance due dans un espace sans domaine ferme sa séquence (`closed_reason = workspace_reply_domain_missing`) au lieu
  de partir en file avec un destinataire vide.
- pgTAP `0179`, preuve d'API dans un espace jetable ; `docs/SPEC-mail-subsystem.md` §33.2 ; contrat §2.62.

### Déployé en production, 2026-11-19 — les migrations 188 à 191, la webapp, l'image `mcp` et le manuel

Cellule Spark `crm`, révision `39662806` (décision 950, un `pg_dump -Fc` avant). **Vérifié** : registre à 189 lignes, la
dernière `0191_preference_transfert_mails.sql` ; `mcp` reconstruit et sain ; `index-BaBd0Cdn.js` servi ; `verifier.sh`
34/35 (INC-277) ; manuel publié (591 fichiers). Le constat du responsable reste à faire.

### `CRM-155` T1 — les pastilles en filtres rapides dans l'inbox (décisions 943 et 948)

- En tête de la liste des mails, « Filtrer par pastille » : un bouton à bascule par pastille active de l'espace courant,
  toutes visibles et à la ligne, à la souris et au clavier. Plusieurs pastilles actives se combinent en OU : la liste garde
  les messages qui portent l'une d'elles, posée. Les filtres rapides remplacent la liste déroulante « Pastille ».
- Les pastilles archivées sont dans un volet « Pastilles archivées », replié par défaut, ouvert d'office quand l'adresse
  en active une ; « Toutes les pastilles » désactive tout.
- La clé d'adresse `pastille` se répète, une valeur par pastille ; une valeur mal formée ou d'un autre espace est ignorée.
  Le vide nomme la ou les pastilles. Aucune migration.
- Manuel §12.2 et son image ; `docs/DESIGN_SYSTEM.md` §5.108 ; `docs/SPEC-mail-subsystem.md` §31.12.

### `CRM-155` T2 — le connecteur filtre les mails d'une affaire par pastilles

- `crm_card_mail_list` gagne l'argument `labels` : les mails qui portent l'une des pastilles données, posée ; un
  identifiant mal formé est refusé par l'outil. Chaque mail rendu dit ses pastilles posées (`labels`). Famille
  `messagerie`, case « Consulter », aucune case nouvelle. Manuel §33.5 ; `docs/SPEC-mcp.md` §9.2 duovicies.
- `CRM-155` T3 : le seed vérifié sans ajout ; contrat de déploiement §2.61 (webapp et image `mcp`, aucune migration).

### `CRM-156` T5 — les données de démonstration et le manuel des actions groupées

- Les données de démonstration portent un mail de « Nora Nouveau », expéditrice inconnue d'Atelier Lumen, transféré par
  Camille à Driss, et l'adresse « offres@promo-flash.example » bloquée, avec deux mails dans la corbeille de l'inbox : un
  reçu avant le blocage, un relevé après. Tous passent par la vraie relève et les gestes de l'écran.
- Le manuel décrit les actions groupées, le filtre par expéditeur, le transfert, le blocage et la création de contacts
  (section 12.2), Réglages ▸ Expéditeurs bloqués (section 12.7), la notification d'un transfert (section 5.2) et sa
  préférence (section 5.6), avec leurs images.

### `CRM-156` T4 — filtrer sur un expéditeur, transférer, bloquer, créer des contacts depuis l'inbox (migration 191)

- Dans un message ouvert, « Filtrer sur cet expéditeur » ne montre plus que ses mails ; une ligne sous les filtres rapides
  nomme l'adresse et la retire. Un filtre par expéditeur ouvre « Tout sélectionner ».
- « Transférer », après « Pastilles » : on choisit un membre de l'espace, il lit ce mail et le retrouve sous « Seulement
  moi » ; aucun mail n'est envoyé. Les transferts se lisent sous les pastilles du message, et l'auteur comme le
  destinataire peuvent les retirer. Dans la barre groupée, « Transférer à un membre ».
- Le destinataire reçoit la notification « {auteur} vous a transféré 1 mail » (ou « {n} mails »), dont l'objet ouvre le
  mail ; Réglages ▸ Notifications gagne « Recevoir les transferts de mails ».
- Sous le seul filtre d'un expéditeur, un administrateur peut « Bloquer l'expéditeur » : deux confirmations, ses mails
  reçus vont à la corbeille de l'inbox, et les prochains y arriveront directement. Réglages ▸ Expéditeurs bloqués liste
  les adresses, qui les a bloquées et quand, et « Débloquer ».
- Dans la barre groupée, « Créer des contacts » : la liste des expéditeurs inconnus de la sélection, nom et organisation
  préremplis, à vérifier avant de créer ; le compte rendu reprend les mots de l'import.
- Migration 191 : la préférence « Recevoir les transferts de mails » s'enregistre (la fonction d'écriture des
  préférences refusait ce type).

### `CRM-156` T3 — l'écran des actions groupées de l'inbox

- Une **case par fil** dans la liste de l'inbox, et par message dans la corbeille. **« Tout sélectionner »** sous un filtre
  explicite (une pastille, « Seulement moi ») : tous les fils du filtre, au-delà de la page, comptés en base.
- Une **barre d'actions groupées** : marquer comme lu ou non lu, classer dans une affaire, retirer de l'affaire, poser ou
  retirer une pastille, réévaluer, mettre en sommeil, réveiller, supprimer ici ou partout ; « Restaurer » dans la corbeille.
  Chaque action ouvre une **confirmation** qui dit les nombres ; l'action se fait par paquets, avec une jauge, et un
  **compte rendu** dit ce qui a été fait et ce qui a été refusé, motif par motif.

### `CRM-156` T2 — transférer un mail, bloquer un expéditeur, créer des contacts depuis l'inbox, en base (migration 190)

- **Transférer à un membre** (`transfer_message`, et l'action groupée `transfer`) : aucun envoi ; le membre lit les mails
  transférés et les trouve dans son « Seulement moi » ; une notification `mail_transfer` par appel ; le transfert se
  retire par son auteur ou son destinataire (`remove_message_transfer`). Seuls les administrateurs et business
  developers transfèrent (décision 947).
- **Bloquer un expéditeur** (`block_sender`, `unblock_sender`, `blocked_sender_impact`), réservé à l'administrateur, pour
  tout l'espace : ses mails reçus vont à la corbeille de l'inbox, et les prochains y naissent, ni classés ni évalués.
- **Les expéditeurs inconnus** d'une sélection (`inbox_bulk_unknown_senders`) ; `import_contacts` accepte `p_source`, et
  les contacts créés depuis l'inbox naissent avec la source `email`.
- Aucun écran ne les appelle encore (T4).

### `CRM-156` T1 — les actions groupées de l'inbox, en base (migration 189)

- `inbox_bulk_count` compte les fils et les messages d'une sélection ; `inbox_bulk_apply` y applique une action —
  classer, déclasser, supprimer ici ou partout, restaurer, lu, non lu, sommeil, réveil, poser ou retirer une pastille,
  réévaluer — en passant chaque message par la fonction unitaire, et rend les faits et les refus par motif.
- La sélection se décrit par le dossier, les filtres et les fils cochés, ou « tout le filtre » : la base **refuse** « tout »
  sans filtre explicite (`filter_required`) et ne retient que les messages que la personne voit.
- Par paquets de 2 000 messages, avec un curseur, sous le délai de 8 s de la base (décision 949). Aucun écran ne
  l'appelle encore (T3).

### `CRM-153` T6 — le seed, le manuel et le contrat des catégories et commentaires d'une organisation

- Le seed de développement pose quatre catégories, dont une archivée, sur trois organisations, et un fil sur Vertigo
  Conseil : une mention, un commentaire corrigé, un autre modéré (`docs/SPEC-seed.md` §50).
- Le manuel décrit le filtre « Catégories », les catégories sous le nom et sur la fiche, Réglages ▸ Catégories
  d'organisations (§10.13), le fil d'une organisation (§10.14) et la mention qui y mène (§5.2), avec sept images.
- Réglages ▸ Notifications : « Recevoir les mentions » couvre aussi les mentions sur une organisation, et le dit.
- À livrer : la migration 0188, puis la webapp, le manuel et l'image `mcp` (`docs/PROD_MIGRATIONS.md` §2.58).

### `CRM-153` T5 — le connecteur : catégories et commentaires d'une organisation

- `crm_organization_list` filtre par catégorie et rend les catégories de chaque organisation ; `crm_organization_get`
  aussi (`docs/SPEC-mcp.md` §9.2 *quatervicies*).
- Quatre outils, sous les cases existantes de la famille `organizations` :
  - `crm_organization_category_list` : le catalogue ;
  - `crm_organization_comment_list` : le fil ;
  - `crm_organization_comment_add` : commenter et mentionner ;
  - `crm_organization_categories_set` : poser et retirer.
- Ni modification ni suppression d'un commentaire, ni administration du catalogue par le connecteur.
- À livrer : l'image `mcp` (aucune migration de plus que la 0188).

### `CRM-153` T4 — les catégories dans la liste des organisations

- Sous le nom de chaque organisation, ses catégories : trois au plus, puis « +n », qui nomme les autres
  (`docs/DESIGN_SYSTEM.md` §5.107, décision 942). Aucune colonne de plus : le tableau tient toujours dans son cadre.
- Le filtre « Catégories », après « Tracks » : un panneau de cases ; une organisation qui porte l'une des catégories
  cochées reste. Les catégories archivées filtrent encore. L'adresse porte `categories=`.
- Preuves : unitaires ; E2E `e2e/ui/organisations-categories-liste.spec.ts` ; captures. INC-362 ouvert (hauteur des
  rangées). La preuve d'API de T1 passe désormais le contrôle des types de la racine.

### `CRM-153` T3 — la fiche d'une organisation : ses catégories et son fil de commentaires

- **La ligne « Catégories »**, après « Tracks » : les pilules (une archivée le dit) et la commande « Catégories », qui ouvre
  un panneau de cases (`docs/SPEC-organisations.md` §9.3, `docs/DESIGN_SYSTEM.md` §5.107). Les catégories archivées
  encore posées se décochent seulement. Business developer et administrateur posent et retirent.
- **Le bloc « Commentaires »**, après les contacts : le fil d'une affaire, réemployé — mentions, correction, modération,
  pierres tombales. La lectrice lit, le composeur éteint avec le motif.
- **Une mention notifie** : « {auteur} vous a mentionné à propos de {organisation} », qui mène au commentaire sur la fiche.
- Le commentaire et le sélecteur de mentions sont désormais partagés (`CommentaireFil.tsx`), sans changement pour le fil
  d'une affaire.
- Preuves : unitaires ; E2E `e2e/ui/organisation-fiche-commentaires.spec.ts` ; captures `docs/captures/CRM-153/`.

### `CRM-153` T2 — Réglages ▸ Catégories d'organisations

- Un écran de réglages, `/reglages/categories-organisations`, juste après « Étiquettes » dans l'index
  (`docs/SPEC-organisations.md` §9.3, `docs/DESIGN_SYSTEM.md` §5.107) :
  - « Nouvelle catégorie », « Modifier », « Archiver » et « Désarchiver », ces deux derniers sans confirmation ;
  - « Afficher les archivées » ; un nom pris par une archivée est refusé, et le refus nomme cette case ;
  - tout membre lit l'écran ; qui n'administre pas l'espace voit les commandes éteintes, avec le motif.
- Preuves : unitaires `categories-organisations.test.ts` et `ReglagesCategoriesOrganisations.test.tsx` ; E2E
  `e2e/ui/categories-organisations-reglages.spec.ts` (souris, clavier, lectrice, quatre paliers) ; captures
  `docs/captures/CRM-153/`.
- Aucune migration de plus : l'écran écrit par la 0188 (T1).

### `CRM-153` T1 — les catégories et le fil de commentaires d'une organisation, en base

- Migration `0188_commentaires_categories_organisations.sql` (`docs/SCHEMA.md` « Migration `0188` ») :
  - le catalogue des catégories, géré par l'administrateur, vide à la naissance ; « supprimer » archive ;
  - les poses, faites par le business developer et l'administrateur ; une catégorie archivée ne se pose plus, mais se
    retire ;
  - le fil de commentaires d'une organisation, comme celui d'une affaire : la lectrice lit sans écrire, l'administrateur
    modère, une suppression laisse une pierre tombale ;
  - les mentions, qui notifient par `notifications.subject_organization_id` ;
  - le filtre `p_category_ids` de `organization_list`.
- Preuves :
  - pgTAP `0176` (46 assertions, rouge sous trois mutations) ; `0016`, `0062` et `0174` révisés et datés ;
  - API `e2e/api/commentaires-categories-organisations.spec.ts` aux jetons réels des trois profils ;
  - types régénérés et témoin.
- Aucun écran encore : la webapp et le connecteur livrés continuent d'appeler la liste sans le nouveau paramètre.
- Contrat §2.58 et §3 ; INC-361 (le résumé quotidien et les mentions d'une organisation) ouvert pour arbitrage.

### Déployé en production, 2026-11-18 (seconde fenêtre) — les migrations 186 et 187, la webapp, l'image `mcp` et le manuel

Cellule Spark `crm`, révision `249813f1` (décision 941, un `pg_dump -Fc` avant). **Vérifié** : registre à 185 lignes, la
dernière `0187_reorganiser_channels.sql` ; `organization_list`, `organization_tracks` et `reorder_channels` présentes ; `mcp`
reconstruit et sain ; `index-D9I9PlI9.js` servi ; `verifier.sh` 34/35 (INC-277) ; manuel publié (576 fichiers). Le tableau
des organisations tient dans son cadre à tous les paliers (décision 940). Le constat du responsable reste à faire.

#### `CRM-154` T4 — réorganiser les channels depuis la barre d'onglets d'un track (décisions 935 et 938)

- **Pour un administrateur de l'espace, chaque onglet de channel porte une poignée** : la tirer à la souris pose l'onglet
  ailleurs, et l'ordre est enregistré pour tout l'espace. Au clavier, la poignée saisit l'onglet (Espace ou Entrée), les
  flèches le déplacent, Entrée le pose, Échap annule ; chaque étape est annoncée.
- **« Réorganiser »**, après « Nouveau channel », ouvre Réglages ▸ Arborescence sur ce track. Il est rendu à tous : qui
  n'administre pas y consulte l'arborescence en lecture seule. Les autres membres n'ont pas de poignée.
- Sur un écran tactile, la poignée n'est pas proposée : « Réorganiser » y est le chemin.
- Un refus s'écrit sous la barre, et l'ordre d'avant revient. La webapp, avec ou après la migration 187
  (`docs/PROD_MIGRATIONS.md` §2.56, §2.57). Manuel §3.4 et §17.2.

#### `CRM-154` T3 — l'arborescence réordonne les channels d'un seul coup (décisions 935 et 938)

- **« Monter » et « Descendre » sur un channel** enregistrent désormais l'ordre entier des channels du track, en une
  fois. Une flèche de channel n'est plus jamais éteinte au milieu de la liste ; seule l'extrémité l'éteint.
- Si un channel a été créé, archivé ou retiré entre-temps, le déplacement n'est pas fait : un message le dit, et la
  liste est relue.
- L'adresse `/reglages/arborescence?track=…` ouvre l'écran sur ce track, déplié, le curseur sur lui ; le bouton
  « Réorganiser » de la barre d'onglets (T4) y mènera.
- Les tracks ne changent pas. Manuel §17.3. La webapp, avec ou après la migration 187 (`docs/PROD_MIGRATIONS.md` §2.56).

#### `CRM-154` T2 — réorganiser les channels d'un track, en base (décisions 935 et 938)

- **Une fonction nouvelle** pose d'un seul coup l'ordre des channels d'un track : elle reçoit la liste dans l'ordre voulu
  et numérote les channels de 1 à n. Tout ou rien : une liste qui ne correspond pas aux channels actifs du track, ou un
  appel par qui n'administre pas l'espace, est refusé sans qu'aucune position ne change.
- Rien ne change encore à l'écran : l'arborescence (T3) et la barre d'onglets (T4) suivent. Migration 187
  (`docs/PROD_MIGRATIONS.md` §2.56).

#### `CRM-152` T1 — les tracks d'une organisation et la liste paginée, en base (décisions 931 et 936)

- **Deux fonctions nouvelles** préparent l'écran Organisations et le connecteur. La première rend les tracks de chaque
  organisation, rattachée à un track par un de ses contacts lié à une affaire d'un channel du track. La seconde rend la
  liste cherchée, filtrée par track et par recettes, triée par nom ou par contacts, page par page, avec le total.
- Une affaire à la corbeille, un rattachement, un channel ou un track archivés ne comptent pas ; chacun ne voit que ce
  qu'il lit.
- Migration 186 (`docs/PROD_MIGRATIONS.md` §2.55).

#### `CRM-152` T2 — rechercher, filtrer et trier les organisations ; leurs tracks (décisions 931 et 936)

- **Contacts ▸ Organisations a une barre de filtres** : « Rechercher » dans le nom, le domaine et le site web, à la
  frappe ; « Tracks », des cases pour ne garder que les organisations rattachées à l'un des tracks cochés ; « Recettes » :
  toutes, avec ou sans ; « Effacer les filtres ».
- **Les en-têtes « Nom » et « Contacts » trient** la liste, ascendant puis descendant.
- **Une colonne « Tracks »**, après « Nom » : les tracks où un contact de l'organisation est lié à une affaire. La fiche
  d'une organisation les montre aussi, chacun en lien vers sa vue.
- **Le tableau tient dans l'écran** sans défiler, de 900 à 1440 px (décision 940) : le domaine et le site web partagent
  une colonne, sur deux lignes ; « Réel sur prévu » montre ses montants au-dessus de sa barre ; un texte trop long se
  termine par « … » et se lit en entier au survol.
- **La liste montre cinquante organisations**, puis « Afficher plus » ; « 50 sur 132 » est écrit dessous. Recherche,
  filtres et tri vivent dans l'adresse : un lien partagé ou une page rechargée les retrouve.

#### `CRM-152` T3 — le connecteur liste les organisations avec leurs tracks (décisions 931 et 936)

- **`crm_organization_list`** cherche aussi dans le site web, filtre par track (l'un de ceux donnés), rend les tracks de
  chaque organisation et le total. Famille « Organisations », case « consulter » : aucune case nouvelle. Image `mcp`
  (`docs/PROD_MIGRATIONS.md` §2.55).
- **Le manuel** (`CRM-152` T4) décrit la barre, le tri, la colonne et la ligne « Tracks », « Afficher plus » et l'adresse
  (§10.9, §10.10), et l'outil du connecteur ; une image nouvelle montre le panneau « Tracks ».

### Déployé en production, 2026-11-18 — la migration 185, l'image `mcp`, la webapp et le manuel

Cellule Spark `crm`, révision `499cb253` (décision 937, un `pg_dump -Fc` avant). **Vérifié** : registre à 183 lignes, la
dernière `0185_prompts_connecteur.sql` ; cinq prompts par défaut dans l'espace ; `mcp` reconstruit et sain ;
`index-DU2KLNsA.js` servi ; `verifier.sh` 34/35 (INC-277) ; manuel publié (574 fichiers). Le constat du responsable reste à
faire.

#### `CRM-151` — « Supprimer ici » et « Supprimer partout » (décisions 928 et 934)

- **Deux boutons remplacent « Effacer »** sous un message ouvert : « Supprimer ici » le met dans la corbeille de l'inbox
  du CRM, votre boîte mail le garde ; « Supprimer partout » le déplace aussi dans la corbeille de la boîte mail. Ce
  second bouton n'apparaît que pour qui peut écrire la boîte.
- **Chacun demande une confirmation courte**, qui rappelle ce qu'il va faire. Elle porte la case **« Ne plus demander
  pendant 1 heure »** : cochée, les deux boutons suppriment au clic pendant une heure, dans cet onglet seulement. La rangée
  le dit — « Sans confirmation jusqu'à 17:45 » — avec « Redemander ».
- La corbeille, la restauration et le fil de l'affaire ne changent pas ; ils gardent le mot « effacé ».
- La webapp seule ; aucune migration (`docs/PROD_MIGRATIONS.md` §2.54).

#### Le seed se rejoue sur une base remise à zéro (INC-359)

- **Le second passage du seed s'arrêtait** sur « 3 non classé(s) non lu(s) au lieu de 2 » : la garde comptait aussi
  l'invitation HTML du §44, créée plus loin dans le script. Elle compte désormais les deux messages qu'elle remet non lus.
- Le seed seul ; rien en production.

#### `CRM-138` — le seed repasse sur une base remise à zéro (INC-358)

- **Le seed s'arrêtait au §45 après un `resetMe`** : la corbeille de l'inbox classe un courrier dans l'affaire « Plateforme
  de billetterie — Musée des Confluences », que les rattachements multiples ne créent que plus loin. Le bloc est déplacé
  après eux, sans changer son contenu ; sur une base déjà seedée, rien ne change.
- Le seed seul ; rien en production.

#### `CRM-148` — l'infobulle de description s'épingle, et un texte long s'y lit (décision 929)

- **Un clic dans une infobulle de description l'épingle** : une croix paraît en haut à droite, et la bulle ne se ferme plus
  qu'à cette croix ou à `Échap` — ni quand la souris s'en va, ni à un clic ailleurs. Épinglée, elle suit son élément
  quand la page défile. Au clavier, `Flèche bas` l'épingle et y place le curseur ; `Tab` passe à la croix.
- **Son texte défile sans la refermer** : le défilement de la bulle elle-même la fermait, c'était la cause du défaut.
- Pour toutes ces bulles : track, channel, affaire, étape, et la pastille « aussi rattachée ».
- **Défaut corrigé au passage** : le texte masqué d'une description, dans une carte du board, faisait défiler la page
  entière en largeur.
- La webapp seule ; aucune migration (`docs/PROD_MIGRATIONS.md` §2.53).

#### `CRM-149` T4 — les prompts dans le seed et le manuel (décision 930)

- **Le seed** ajoute un sixième prompt, « Préparer le comité du lundi », comme un administrateur l'écrirait.
- **Le manuel** explique les prompts au §33.7 (« Les prompts : des parcours guidés »), avec deux images : la liste et la
  fiche d'un prompt. Les images du chapitre 11 et du chapitre 34 que l'index allongé ou une base fraîche faisaient sortir de
  la fenêtre sont reprises.
- Le seed et le manuel seuls ; le manuel part avec sa publication (`docs/PROD_MIGRATIONS.md` §2.52).

#### `CRM-149` T3 — Réglages ▸ Prompts du connecteur (décision 930)

- **Un écran pour les prompts du connecteur**, dans les réglages, après « Webhooks » : chaque prompt avec son identifiant
  et sa description. Les administrateurs de l'espace en ajoutent, les modifient et les suppriment (avec confirmation) ;
  les autres membres les lisent, les commandes inactives et la raison dite.
- Déploiement : la webapp, après la migration 185 (`docs/PROD_MIGRATIONS.md` §2.52).

#### `CRM-149` T2 — les prompts dans le connecteur MCP (décision 930)

- **Votre assistant propose des parcours guidés** : le connecteur annonce désormais des prompts, ceux de vos espaces. En
  choisir un insère son texte dans la conversation, précédé du nom de l'espace, et l'assistant suit les étapes qu'il
  décrit. Chaque prompt choisi est inscrit au journal des appels du connecteur.
- Un prompt n'ouvre aucun droit : les outils qu'il nomme restent soumis à la matrice du connecteur et à vos droits dans
  le CRM. Déploiement : l'image `mcp`, après la migration 185 (`docs/PROD_MIGRATIONS.md` §2.51).

#### `CRM-149` T1 — les prompts du connecteur, en base (décision 930)

- **Une table des prompts par espace** (`mcp_prompts`, migration 185) : un identifiant, un titre, une description et un
  texte. Tout membre les lit ; seuls les administrateurs de l'espace les ajoutent, les modifient et les suppriment — la
  règle est tenue en base, et prouvée par des requêtes directes.
- **Cinq prompts par défaut**, tirés de l'usage réel du connecteur, posés dans chaque espace existant et à la création d'un
  espace : créer une affaire complète, faire le point, faire avancer, retrouver une affaire, enregistrer une recette réelle.
- Rien n'est encore visible : le connecteur (T2) et l'écran de Réglages (T3) viennent ensuite. Déploiement :
  `docs/PROD_MIGRATIONS.md` §2.49.

#### `CRM-150` — le journal du connecteur ne compte plus comme « Erreur » une demande que l'assistant formule mal

- **Une étape mal nommée n'est plus une erreur** : quand l'assistant demande de déplacer une affaire vers une étape qui
  n'existe pas dans son workflow, ou se trompe dans un nom, une date ou un champ, le connecteur refuse en disant les
  valeurs possibles, et le journal des appels l'inscrit « Refusé par le CRM ». « Erreur » ne compte plus que les vraies
  pannes. Le manuel le dit (§33.4).
- Déploiement : l'image `mcp` seule (`docs/PROD_MIGRATIONS.md` §2.50).

### Déployé en production, 2026-11-12 — migrations 183 et 184, la fonction `ia`, l'image `mcp`, la webapp et le manuel

Cellule Spark `crm`, révision `1ccc1fbb` (décision 927, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** :
registre à 182 lignes, la dernière `0184_cadence_pastilles.sql` ; neuf pastilles, la passe d'évaluation active ;
`verifier.sh` 34/35 (INC-277). **La clé de LeLabs de la production est refusée** : les pastilles posées par le modèle
n'aboutissent pas tant qu'elle n'est pas corrigée ; les pastilles à la main fonctionnent. Le constat du responsable reste à
faire.

#### `CRM-141` T6 — le manuel des pastilles

- **Le manuel explique les pastilles** : leur place dans l'inbox, le filtre, la correction à la main et la réévaluation (§12.2), l'écran Réglages ▸ Pastilles des mails (§12.6, nouvelle section) et ce que l'assistant connecté peut en faire (§33). La rangée de boutons du message ouvert y est décrite avec ses cinq boutons.

#### `CRM-141` T5 — les pastilles dans le connecteur MCP

- **Un assistant connecté lit et pose les pastilles d'un mail** : il lit les pastilles de l'espace et le texte qui décrit chacune, voit celles qu'un mail porte et si l'IA du CRM l'a déjà évalué, puis en pose ou en retire, comme une personne dans l'inbox. Son choix compte comme un choix fait à la main : l'IA du CRM ne le défait jamais. Il n'utilise pas l'IA du CRM : il juge lui-même. Réservé à qui édite l'espace, dans la famille « Messagerie » du connecteur.
- Déploiement : l'image `mcp`, après la migration 183 (`docs/PROD_MIGRATIONS.md` §2.48).

#### `CRM-141` T4 — les pastilles dans l'inbox

- **Les pastilles se voient et se corrigent dans l'inbox** : chaque fil montre jusqu'à trois pastilles sous son objet ; un filtre « Pastille » en tête de la liste ne garde que les messages qui la portent. Le message ouvert dit ses pastilles, qui les a posées (l'IA ou une personne) et si l'évaluation est en attente ou a échoué. « Réévaluer les pastilles » relance l'IA ; « Pastilles » ouvre la liste à cocher, et un choix fait à la main n'est jamais défait par l'IA. Les lecteurs voient tout, mais les commandes sont inactives.
- Déploiement : la webapp, après la migration 183 (`docs/PROD_MIGRATIONS.md` §2.48).

#### `CRM-141` T3 — Réglages ▸ Pastilles des mails

- **Un nouvel écran, Réglages ▸ Pastilles des mails**, liste les pastilles de l'espace avec le descriptif que l'IA lit pour décider. L'administrateur en crée (nom, couleur, descriptif), les modifie, les archive — une archivée n'est plus posée, mais reste sur les mails qui la portent — et les désarchive. Tout membre consulte l'écran ; les autres voient les commandes inactives, avec le motif.
- Déploiement : la webapp seule ; aucune migration nouvelle (les migrations 183 et 184 de T1 et T2).

#### `CRM-141` T2 — l'évaluation des pastilles par le modèle de l'assistant IA

- **Chaque mail reçu est évalué en tâche de fond** : chaque minute, le CRM passe au modèle de son assistant IA les mails en attente, un par un, et lui fait choisir leurs pastilles parmi celles de l'espace. Seuls l'objet, l'expéditeur et le début du texte (2 000 caractères) lui sont envoyés, jamais une pièce jointe. Une pastille inventée par le modèle est écartée ; un choix fait à la main n'est jamais défait. Sans assistant configuré, rien n'est envoyé et les mails attendent. Rien ne s'affiche encore : l'écran vient avec les tranches suivantes.
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.47, la migration 184 et la fonction `ia`.

#### `CRM-141` T1 — les pastilles d'un mail, en base (décisions 883, 923, 924 et 926)

- **La base sait porter des pastilles sur les mails** (migration 183) : neuf pastilles par défaut dans chaque espace (Spam, Lead, Devis / commande, Facture / paiement, Support client, Partenariat, Recrutement, Newsletter, Administratif), les pastilles d'un message — une pose ou un retrait à la main n'est jamais défait par une réévaluation —, et une file d'évaluation où chaque mail reçu entre, ainsi que tous les mails reçus existants. Rien ne les évalue encore ni ne les affiche : l'évaluation, l'écran et le connecteur viennent avec les tranches suivantes.
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.46, la migration 183 seule.

### Déployé en production, 2026-11-11 (seconde fenêtre) — migrations 179 à 182, les images `mail-sync` et `mcp`, la webapp et le manuel

Cellule Spark `crm`, révision `08cc9091` (décision 925, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** :
registre à 180 lignes, la dernière `0182_espace_message_corbeille.sql` ; `mail-sync` et `mcp` reconstruits, sains ;
`verifier.sh` 34/35 (INC-277). Le constat fonctionnel du responsable reste à faire.

#### `CRM-134` T3 — le manuel : archiver un channel depuis sa vue

- Le manuel, au tableau d'un channel, explique « Archiver le channel », sa confirmation, le groupe « Archivés » au bout des onglets et « Désarchiver », avec trois images ; le chapitre de l'arborescence y renvoie.

#### `CRM-134` T2 — archiver ou désarchiver un channel depuis le connecteur MCP

- **Un assistant connecté peut archiver un channel, ou le désarchiver**, sous la case « Supprimer » de la famille « Structure ». Il demande confirmation avant de le faire. Comme à l'écran, seuls les administrateurs de l'espace y sont autorisés.
- Déploiement : reconstruire l'image `mcp` (`docs/PROD_MIGRATIONS.md` §2.44). Aucune migration.

#### `CRM-134` T1 — archiver un channel depuis sa vue, et le retrouver dans « Archivés »

- **« Archiver le channel »**, sur la barre d'outils du channel ouvert, à côté de « Tableau / Liste » : une confirmation dans la page nomme le channel et dit qu'il quitte les onglets pour tout l'espace, sans être supprimé. La vue passe au channel suivant.
- **« Archivés (n) »**, au bout des onglets d'un track qui en a, déplie la liste de ses channels archivés ; chacun se désarchive d'un clic et reprend sa place dans les onglets.
- Les mêmes droits que dans Réglages ▸ Tracks et channels : seuls les administrateurs de l'espace archivent et désarchivent ; les autres membres voient les archivés et des commandes grisées, avec leur motif.
- Aucune migration : la webapp seule (`docs/PROD_MIGRATIONS.md` §2.44).

#### `CRM-138` — effacer un message vers la corbeille de l'inbox, la boîte mail en option (décisions 878, 917, 920 et 921) — *tranches T1 à T5*

- **En base (T1)** : un message peut être mis à la corbeille (`delete_message`) par qui peut l'écrire, restauré
  (`restore_message`), et lu dans sa corbeille visible (`trashed_messages`) — ce qu'on a effacé soi-même, tout l'espace pour
  un administrateur. Effacé, il n'est plus lu nulle part. Avec la case, son déplacement dans la corbeille de la boîte est
  confié à `mail-sync`, réessayé ; purge à 30 jours, journalisée. Migration **180**.
- **Dans `mail-sync` (T2)** : chaque minute, le message effacé avec la case passe dans le dossier corbeille annoncé par la
  boîte ; une boîte muette est réessayée, jusqu'à dix fois. Chaque heure, les messages effacés depuis 30 jours sont purgés,
  leurs pièces jointes comprises. Image `mail-sync` à reconstruire.
- **Dans l'inbox (T3)** : le message ouvert porte une rangée de trois boutons libellés — « Mettre le message en
  sommeil », « Marquer comme non lu » (ou « lu »), qui remplace l'icône seule, et « Effacer ». Le sommeil dit désormais
  « message » au lieu de « fil ». « Effacer » ouvre une confirmation sous la rangée, jamais une fenêtre ; la case
  « L'effacer aussi dans la boîte mail » n'y paraît que si la base dit que la personne peut écrire une boîte où le
  message figure (colonne calculée `mailbox_trash_permitted`, migration **181**). Un dossier « Corbeille », le dernier de
  la tête, liste les messages effacés visibles, avec la date d'effacement définitif, l'état du déplacement dans la boîte
  et « Restaurer ». Le fil d'une affaire porte « Message effacé » et « Message restauré ».
- **Dans le connecteur MCP (T4)** : cinq outils de la famille « Messagerie », sans case nouvelle — marquer lu ou non lu
  (`crm_mail_set_read`), mettre en sommeil ou réveiller (`crm_mail_snooze`), effacer (`crm_mail_delete`, case
  « Supprimer », avec l'option boîte mail), restaurer (`crm_mail_restore`) et lire la corbeille (`crm_mail_trash_list`). Un
  message effacé n'étant plus lisible, sa restauration se résout par une fonction de la base (migration **182**). Image
  `mcp` à reconstruire.
- **Dans le seed (T5)** : un courrier non classé de la boîte de Camille, effacé avec sa boîte et déplacé par le vrai
  `mail-sync` ; un courrier classé dans « Plateforme de billetterie — Musée des Confluences », effacé puis restauré
  (`docs/SPEC-seed.md` §45).
- **Dans le manuel (T5)** : §12.2 (la rangée de boutons, le sommeil d'un message, « Effacer », la case de la boîte mail,
  la corbeille, l'historique) et §33 (les outils de l'inbox) ; cinq images du chapitre 12, dont deux nouvelles,
  « effacer-un-message » et « corbeille ». Contrat de déploiement §2.45.

#### `CRM-140` — le corps HTML d'un mail rendu dans un cadre confiné, ses images distantes sur demande (décisions 881 et 918)

- **L'inbox affiche la mise en forme d'un courrier HTML**, dans un cadre isolé qui défile en lui-même : aucun script,
  aucun formulaire, liens ouverts dans un nouvel onglet sans référent. Le HTML est nettoyé par DOMPurify (dépendance
  nouvelle, `docs/DAT.md` §15) et le cadre porte sa propre politique de contenu.
- **Les images distantes sont bloquées** jusqu'à « Afficher les images », qui vaut pour le message ouvert seulement. Les
  images intégrées (`cid:`) s'affichent sans attendre lorsque leur pièce est saine.
- **Un message sans HTML** garde son texte, et ses adresses web deviennent des liens.
- **`mail-sync`** relève le `Content-ID` des pièces et garde l'image intégrée sans nom, qu'il perdait jusqu'ici
  (migration 0179).
- Seed : un courrier HTML réellement soumis et relevé (`docs/SPEC-seed.md` §44). Il porte « Sogexia » : la recherche de
  ce terme rend cinq lignes à l'administratrice, et non plus quatre (`docs/SPEC-recherche.md` M19, révisé). Manuel : §12.2,
  et l'image du §4.2.
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.43.

### Déployé en production, 2026-11-11 — migrations 172 à 178, ClamAV, les images `mail-sync` et `mcp`, `functions`, la webapp, Caddy et le manuel

Cellule Spark `crm`, révision `8ada0ab9`, **la première livrée par condensé** (`CRM-147`, décision 922, sans nouvel
instantané, un `pg_dump -Fc` avant). **Vérifié** : registre à 176 lignes, la dernière `0178_quota_identite_effacable.sql` ;
`/srv/crm` clone propre sur le condensé ; ClamAV sain (pic de 1,85 Gio au rechargement, plafond 4 Gio), 16 pièces reprises,
toutes saines ; en-têtes `Cache-Control` lus ; `verifier.sh` 34/35 (INC-277). Le constat fonctionnel du responsable reste à
faire ; la page demande **un rechargement forcé, une seule fois**.

#### `CRM-147` — une livraison prend un condensé choisi, récupéré par git dans la cellule (décisions 905, 909, 911, 912 et 915)

- **`scripts/spark/livrer.sh --revision <condensé>`**, obligatoire : une livraison n'emporte plus tout `main`. Le condensé
  doit être dans `origin/main`. Dans la cellule, `/srv/crm` devient le clone git, mis à jour par `spark-docker` avec sa
  propre clé et placé sur le condensé ; un fichier suivi modifié dans la cellule fait refuser au lieu d'être écrasé, et
  les données, non suivies, ne sont jamais touchées. La webapp se bâtit **dans la cellule**, dans un conteneur borné ; les
  images dérivées, depuis le condensé. La clé d'hôte de GitHub doit être épinglée (geste préalable).
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.42 — deux gestes préalables, puis la première livraison par condensé, sur
  instruction du responsable. Aucune migration.

#### `CRM-136` — historique, dossiers relevés et quota d'envoi réglables à l'écran (décisions 875, 884, 885 et 914)

- **Le quota journalier d'une identité redevient effaçable** : la fonction d'écriture des identités d'expédition accepte un drapeau qui écrit le quota tel quel, « aucun plafond » compris (migration 178). Sans le drapeau, le quota est conservé comme avant ; l'écran qui l'emploiera arrive avec la tranche des écrans.
- **Réglages ▸ Comptes de messagerie entrante** : le formulaire d'une boîte règle l'historique relevé, en mois (0 à 120) ; « Dossiers relevés », sur chaque ligne, lit les vrais dossiers de la boîte et propose de cocher ceux que le produit relève, un dossier disparu restant visible pour être décoché ; ce choix s'ouvre de lui-même après la création d'une boîte.
- **Réglages ▸ Identités d'expédition** : le formulaire règle le plafond d'envois par jour ; vide, aucun plafond.
- **Le jeu de démonstration** (développement seulement) montre une boîte à trois mois d'historique et une adresse plafonnée à 200 envois par jour.
- **Les commandes de chaque ligne de ces deux écrans passent sous la ligne**, pour que les lignes gardent la même hauteur et que rien ne soit coupé sur un petit écran.
- **Le test de connexion d'une boîte rend la liste de ses dossiers** (le service de messagerie et la fonction qui le relaie), sans les dossiers qu'on ne peut pas ouvrir ni ceux que le CRM crée lui-même : l'écran qui proposera de choisir les dossiers relevés arrive avec la tranche des écrans.

#### `CRM-146` T4 — le prévisionnel et le réel d'une organisation, dans le connecteur MCP

- **Un assistant connecté peut lire le prévu et le réel d'une organisation**, par devise, avec la part réalisée et le nombre d'affaires qui comptent : l'outil `crm_organization_revenues`, dans la famille « Recettes », sous la case « Consulter ». Il ne compte que les affaires que la personne lit, comme l'écran.
- L'onglet « Connecteur MCP » et le manuel (chapitre du connecteur) disent ce que la famille couvre désormais.
- Déploiement : reconstruire l'image `mcp` (`docs/PROD_MIGRATIONS.md` §2.40). Aucune migration nouvelle.

#### `CRM-146` T3 — le prévisionnel et le réel d'une organisation, dans le jeu de démonstration et le manuel

- **Le jeu de démonstration montre le prévu et le réel d'une organisation** : Vertigo Conseil en deux devises, l'affaire en euros partagée avec Atelier Lumen, Sogexia sans recette. Trois contacts du fichier de salon sont rattachés à deux affaires qui portent des recettes.
- **Le manuel, au chapitre du carnet**, décrit la colonne « Réel sur prévu » et le bloc « Recettes avec cette organisation », avec une image nouvelle.
- Aucune migration.

#### `CRM-146` T2 — le prévisionnel et le réel d'une organisation, à l'écran

- **La liste des organisations gagne la colonne « Réel sur prévu »** : par devise, une barre et le texte « 163 000,00 sur 210 000,00 EUR », ou « Rien de saisi sur … » quand aucun réel n'est saisi. Une organisation sans recette garde la cellule vide.
- **La fiche d'une organisation gagne le bloc « Recettes avec cette organisation »** : le prévu, le réel et la part réalisée par devise, le nombre d'affaires qui comptent, celles partagées avec une autre organisation, les lignes sans réel, et la portée (« Les affaires que vous lisez, hors corbeille. »). Son échec ne retire pas le reste de la fiche.
- Aucune migration nouvelle : l'écran lit la fonction de la migration 177.

#### `CRM-146` T1 — le prévisionnel et le réel d'une organisation, en base (décisions 900, 903 et 908)

- **La base calcule, sous vos droits, ce qu'une organisation a prévu et encaissé** : `organization_revenue_totals`, une ligne par organisation et par devise (migration 177). Une affaire compte pour une organisation dès qu'un de ses contacts rattachés en fait partie ; une affaire illisible ne compte pas. Rien ne l'affiche encore : la fiche, la liste et le connecteur viennent avec les tranches suivantes.
- Déploiement : `docs/PROD_MIGRATIONS.md`, la migration 177 seule, hors du lot annoncé.

#### `CRM-144` — l'outbox : annuler un envoi en file, réessayer un échec (décisions 898, 906 et 913)

- **Trois entrées dans l'inbox, « En file », « Envoyés » et « Échecs »**, sous « Mails préparés » : chacun y suit les envois des affaires qu'il peut lire. « En file » dit l'heure prévue, ou « au prochain passage », et les essais d'un envoi retardé par une panne ; « Échecs » dit le motif en toutes lettres et porte une pastille ; « Envoyés » se pagine. Le dossier ouvert vit dans l'adresse (`?envois=`).
- **Le détail d'un envoi** porte « Annuler l'envoi », confirmé dans le flux, ou « Réessayer », sans confirmation. Un envoi en cours d'envoi, ou dont un premier essai a été interrompu, n'a pas de commande et dit pourquoi ; pour qui n'est ni l'auteur ni un administrateur qui modifie l'affaire, les commandes sont grisées avec leur motif.
- **Le fil de l'affaire** montre « Envoi annulé », avec l'objet et la personne qui a annulé.
- **Le jeu de démonstration** (développement seulement) montre un envoi en file après une vraie panne, un vrai échec et un envoi annulé, par deux identités de démonstration de Camille.
- **Le connecteur MCP** lit l'outbox (`crm_mail_outbox_list`), annule un envoi en file (`crm_mail_outbox_cancel`, l'assistant demande confirmation) et réessaie un échec (`crm_mail_outbox_retry`), dans la famille « Messagerie » (consulter, modifier), sous les mêmes droits que l'écran.
- **Annuler et réessayer, contrôlés par la base** : `cancel_outbound_email` annule un envoi encore en file, `retry_outbound_email` remet en file un envoi échoué ; seuls l'auteur de l'envoi et les administrateurs de l'espace qui écrivent l'affaire le peuvent (migration 176). Un envoi parti, en cours, ou dont un premier essai a été interrompu (le message a pu partir) ne s'annule pas, et chaque refus est nommé.
- **La course contre la passe d'envoi** est tenue par le verrou de ligne et deux transitions conditionnelles : une annulation ne laisse jamais partir un message, et ne dit jamais annulé un message parti.
- **Le fil de l'affaire** garde une ligne « Envoi annulé », et chaque envoi garde son adresse d'expédition au moment de la mise en file.
- **Correctif (INC-354)** : la passe d'envoi échouait en entier dès qu'une identité avait dépassé son quota au moment d'envoyer ; l'envoi concerné passe désormais en échec `quota_exceeded`, et les autres partent.

#### `CRM-139` — « Seulement moi » dans l'inbox (décisions 879, 901 et 902)

- **L'inbox s'ouvre sur le courrier qui vous concerne** : la case « Seulement moi », cochée par défaut dans l'en-tête des dossiers, ne montre que les messages adressés (À, Cc, Cci) à l'une de vos adresses d'expédition personnelles, ou envoyés depuis elles. Les nombres des dossiers suivent la case. Décochée, l'inbox d'avant.
- **La base filtre, sous vos droits** : la colonne calculée `concerns_me` et `inbox_arborescence(p_only_me)` (migration 175). L'identité de service ne compte jamais, et ce n'est pas une règle d'accès : rien de ce que vous lisez ne devient illisible.
- **L'état vit dans l'adresse** (`?courrier=tous`), rien n'est stocké sur l'appareil. L'adresse d'un message qui ne vous concerne pas décoche la case.
- **Sans adresse d'expédition personnelle**, la case est désactivée et le dit, avec un lien vers vos identités sortantes ; tout est montré.
- **Le connecteur MCP** : `crm_card_mail_list` reçoit `only_me`, faux par défaut.
- Le manuel décrit aussi le classement par le connecteur (`CRM-137`), que le §33 taisait.
- Déploiement : `docs/PROD_MIGRATIONS.md`, la migration 175, puis la webapp et l'image `mcp`.

#### `CRM-145` — chaque livraison se voit au prochain chargement (décision 899)

- **La page de l'application n'est plus gardée en cache** : `index.html` et toutes ses routes sont servis avec
  `Cache-Control: no-cache`, donc revalidés à chaque chargement ; un navigateur ne montre plus l'ancienne version des
  heures après une livraison. Les fichiers hachés de `/assets/` sont gardés un an (`immutable`) : leur nom change à chaque
  build. Les en-têtes de sécurité sont inchangés.
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.37, `caddy/routes.caddy` et le label de Caddy `crm-145` ; aucune migration.

#### `CRM-137` — classer un mail : les affaires candidates, cherchables, l'expéditeur connu d'abord (décisions 877, 891 et 893)

- **Le formulaire « Classer dans une affaire » de l'inbox cherche** : un champ « Rechercher une affaire » remplace la liste déroulante, et filtre par le titre, le track ou le channel, sans tenir compte des majuscules ni des accents. Les flèches parcourent la liste et `Entrée` choisit.
- **La case « Expéditeur connu », cochée à chaque ouverture**, ne montre que les affaires dont un contact porte l'adresse de l'expéditeur. Quand il n'y en a qu'une, elle est déjà choisie. Décochée, la liste montre toutes les affaires, les connues en tête avec leur pilule. Si l'expéditeur n'est le contact d'aucune affaire, l'écran le dit et propose « Voir toutes les affaires ».
- **La liste vient du serveur, sous les droits de la personne** : `classification_candidates` (migration 172) ne rend jamais une affaire illisible, archivée ou en corbeille, et s'arrête à 50 affaires en le disant.
- **Le connecteur MCP classe aussi** (famille `messagerie`) : `crm_mail_classification_candidates` liste les affaires candidates, et `crm_mail_classify` range le message.
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.36. D'abord la migration 172, puis la webapp et l'image `mcp`.

#### `CRM-133` — une description sur le nœud du catalogue, surchargeable par l'étape (décisions 869, 870 et 882) — *tranches T1 à T4*

- **Un nœud du catalogue peut porter une description**, et une étape d'un workflow la surcharger, comme son libellé ; une
  surcharge vide rend celle du nœud. La surcharge suit les versions, la copie vers un track, la restauration, les
  comparaisons et le journal d'audit ; une suggestion acceptée de l'assistant la garde. Migration **174**.
- **À l'écran (T2)** : le champ « Description » du catalogue de nœuds, et « Description de l'étape » dans la surcharge
  d'une étape, dont l'aide cite celle du nœud. Sur le tableau et sur la fiche d'une affaire, un bouton **ⓘ** suit le nom
  d'une étape décrite : au survol, au focus ou à `Entrée`, une bulle en donne la description.
- **Dans le connecteur MCP (T3)**, famille `workflows` : un assistant lit et écrit la description d'un nœud et la
  surcharge d'une étape ; `crm_workflow_get` donne la description qui s'applique à chaque étape. Image `mcp` à
  reconstruire.
- **Dans le jeu de démonstration (T4)** : le nœud « Prospection » porte une description, et l'étape « Négociation » du
  workflow par défaut une surcharge, posée avant la copie vers « Conseil & IA » qui la reprend. Développement seulement.
- Déploiement : `docs/PROD_MIGRATIONS.md` §3, la migration 174 ; **à ne pas livrer avant la fin de l'unité**.

#### `CRM-112`, tranche INC-353 — le champ « SIRET » du jeu de démonstration garde le même identifiant (décision 895)

- **Développement seulement.** Le seed crée le champ de l'affaire `siret` sous un identifiant fixe, par la clé de service :
  l'empreinte du workflow par défaut, qui l'inclut, est désormais la même d'une base neuve à l'autre, et la preuve pgTAP
  `0037` qui la fige est de nouveau verte. Une base seedée avant ce changement le signale ; `./resetMe.sh` la reconstruit.
  Rien à livrer.

#### `CRM-143` — les pièces jointes non analysées, et ClamAV dans la cellule (décisions 889 et 892) — *les six tranches, vérifiées en développement*

- **Une pièce que l'antivirus n'a pas pu analyser dit pourquoi** : `mail_attachments.av_skip_reason` distingue l'antivirus injoignable (`scanner_unavailable`) de la pièce trop lourde, jamais stockée (`too_large`). La migration 173 reprend la raison des pièces déjà reçues depuis le stockage.
- **Elle se télécharge après une confirmation de la personne, enregistrée par le serveur** : `acknowledge_unscanned_attachment` inscrit la confirmation, et la règle de lecture du stockage l'exige. Une pièce saine se télécharge comme avant ; une pièce infectée, trop lourde ou en cours d'analyse, jamais. À l'écran, sa ligne dit pourquoi — « non analysée : antivirus indisponible » — et porte « Télécharger quand même », qui ouvre sous la pièce un avertissement ; « Je comprends le risque, télécharger » enregistre la confirmation, puis télécharge. Une collègue voit toujours l'avertissement : la confirmation est par personne.
- **`mail-sync` reprend les pièces non analysées** dès qu'il démarre puis toutes les 15 minutes, par lots de 20 : chaque pièce repasse par ClamAV et devient saine ou infectée. Il s'arrête au premier silence de l'antivirus et réessaie au tour suivant. La route interne `POST /internal/v1/attachments/rescan` lance un lot à la demande.
- **Un mail préparé peut porter des pièces** (`mail_drafts.attachments`, `prepare_email` à neuf arguments), contrôlées comme à l'envoi : dix au plus, 10 Mo au plus. Sa relecture dans l'inbox les précharge dans le formulaire d'envoi. **Le connecteur MCP** joint des fichiers au mail qu'il prépare (`crm_mail_prepare`, `attachments`), et ne lit une pièce non analysée que sur l'accusé explicite de la personne (`crm_mail_attachment_get`, `acknowledge_unscanned`), sa confirmation étant enregistrée comme à l'écran. Les statuts des pièces se précisent : `not_scanned_unavailable`, `not_scanned_too_large`, `scanning`.
- **ClamAV est déclaré dans la cellule de production** (`docker-compose.spark.yml`) : image épinglée, plafond de 4 Go, signatures dans un volume ; `scripts/verify-spark.sh` le contrôle. La cellule compte 16 Go depuis le 2026-11-10.
- **Le jeu de démonstration montre une pièce par statut** : un courrier porte l'échantillon EICAR, jugé infecté par l'antivirus, et une pièce trop volumineuse, non conservée.
- Déploiement : `docs/PROD_MIGRATIONS.md` §2.35 — la preuve de `freshclam`, la migration 173, puis `clamav`, puis les images `mail-sync` et `mcp`, puis la webapp.

### Déployé en production, 2026-11-10 (troisième fenêtre) — migration 171

Cellule Spark `crm`, révision `e15dd487` (décision 896, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** : registre
à 169 lignes, la dernière `0171_sante_un_controle.sql` ; le board de « Partenariats marques » en 346 ms (8 586 ms avant) ;
`verifier.sh` 33/34 (INC-277).

#### `CRM-142` — le board d'un channel chargé s'ouvre de nouveau (INC-352, décisions 887, 888 et 890)

- **Le board ne tombe plus en délai dépassé** quand un channel porte quelques dizaines d'affaires. En production, celui de
  « Partenariats marques » (53 rattachements) mettait 8,6 s et la base l'interrompait à 8 s ; la vue liste passait. La
  cause : les deux scores de santé de chaque carte relisaient l'affaire, ses activités et ses courriers en refaisant les
  contrôles de droits à chaque ligne. Ils se calculent désormais sous **un seul contrôle par rattachement** — le droit de
  lire son channel —, avec les mêmes résultats et les mêmes droits. Mesuré en développement sur 88 rattachements : 3 121 ms
  avant, 254 ms après.
- Migration **`0171`** : `app.health_context` reprise en `SECURITY DEFINER`, sans table ni donnée. Rien ne change à
  l'écran, ni dans le connecteur.

_Rien à publier pour le moment._

### Déployé en production, 2026-11-10 (seconde fenêtre) — migration 170, l'image `mail-sync`, le manuel

Cellule Spark `crm`, révision `315adc18` (décision 894, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** : registre
à 168 lignes, la dernière `0170_releve_echec_ecrit.sql` ; `mail-sync` reconstruit, sain ; la boîte de production relevée
avec succès ; `verifier.sh` 33/34 (INC-277). Le constat fonctionnel du responsable reste à faire.

#### `CRM-135` — la veille de la messagerie dit pourquoi elle échoue, et sait s'arrêter (INC-349, décisions 873 et 874)

- **Une relève en échec s'écrit sur la boîte** : `status = 'error'` et l'un des six codes en `last_error`, pour un refus
  d'authentification, un hôte injoignable, un échec TLS, un délai, etc. Une relève allée au bout rend la boîte « Connectée »
  et efface l'incident. L'écran « État de la messagerie » et les réglages des boîtes montrent donc le motif. Avant, une
  boîte refusée par son fournisseur paraissait saine. Un échec de la base ou du service n'est pas écrit sur la boîte.
- **Après un refus d'authentification**, la veille ne retente plus la boîte avant 5, 10, 20, 40 minutes, puis une heure
  au plus. Un nouveau mot de passe ou un test réussi relance la relève aussitôt. Les pannes de transport se retentent
  au tour suivant, comme avant.
- **Une boîte `disabled` n'est plus relevée** par la veille. Aucun écran ne pose encore cette valeur.
- **Le journal de `mail-sync`** porte le compte, le motif (code, classe d'exception, statut PostgREST) et les compteurs
  de la veille. Il ne porte jamais un secret, un hôte ou un identifiant de connexion (`SAFE_FIELDS` allongée de champs
  sûrs).
- Migration **`0170`** : `mail_inbound_account_record_poll_failure`, nouvelle, et `mail_inbound_account_record_sync`,
  reprise. Elle est à livrer **avec l'image `mail-sync`** (`docs/PROD_MIGRATIONS.md` §2.33).
- Preuves : pytest (`tests/test_veille_echecs.py`), pgTAP (`0159`), E2E `mail` (`releve-echec-ecrite.spec.ts`) et `ui`
  (`releve-en-echec.spec.ts`), `scripts/verify-mail-inbound.sh` §4 bis et ses dégradations.

### Déployé en production, 2026-11-10 — la webapp de `main` et le manuel

Cellule Spark `crm`, révision `b4e1b924` (décision 880, sans nouvel instantané, un `pg_dump -Fc` avant) ; aucune migration.
**Vérifié** : registre inchangé à 167 lignes ; la route publique sert le bundle de ce build ; `verifier.sh` 33/34 (INC-277).
Le constat fonctionnel du responsable reste à faire. Les harnais de `CRM-132` n'existent qu'en développement.

#### `CRM-132` — les harnais de la messagerie ne se disent plus verts sans avoir vu (INC-345, décision 867)

- **Outillage de développement seul**, rien à livrer. Les six harnais `verify-mail-*` qui jouaient pytest sur l'hôte
  passent par `scripts/lib/pytest-mail-sync.sh`, qui le joue au besoin dans un conteneur jetable.
- Une dégradation n'y est dite « vue » que si des tests échouent réellement (code 1). Avant, un pytest absent de l'hôte
  suffisait à la déclarer vue.
- Corrigés au passage :
  - une recherche par tube qui ratait des événements présents dans un long journal (`verify-mail-sync.sh`) ;
  - des contrôles d'en-tête trop courts ;
  - des comptes de scénarios figés ;
  - un motif de dégradation périmé ;
  - la liste des politiques de stockage ;
  - l'invariant de classement, qui comptait l'envoi archivé.
- Le README documente `pytest_mail_sync`.

#### `CRM-129` — l'accueil ne prétend plus une absence de channel (INC-346, décisions 858 et 859)

- Sur `/`, guide de démarrage fini ou masqué : « Aucun board à afficher — Aucun channel n'est disponible… » ne paraît plus
  que si la personne ne lit **aucun** channel. Sinon, et si cette mesure échoue, l'accueil dit « Choisissez un channel » et
  où le trouver (la barre latérale). La présence est le compte de l'étape « channel » du guide, déjà mesuré : aucune
  requête de plus. Sans session, rien ne change. **Avec la webapp de `main`** ; aucune migration.

#### `CRM-131` — hors d'un track, la barre des channels ne prétend plus une absence (INC-348, décisions 866 et 868)

- Sur une page qui n'est pas celle d'un track (accueil, Inbox, Contacts, Réglages…), la barre sous l'en-tête n'écrit plus
  « Aucun channel » qu'à qui n'en lit aucun ; sinon, et pendant ou après une mesure en échec, « Ouvrez un track pour voir
  ses channels ». Les channels comptés sont ceux de l'accueil ; la barre les lit par une lecture de présence d'une ligne,
  qui n'est pas un comptage du guide : une lectrice n'en reçoit toujours aucun (CRM-094, INC-350). Sans session, rien ne change. Le manuel (chapitre 3) et son image sont
  mis à jour. **Avec la webapp de `main`** ; aucune migration.

### Déployé en production, 2026-11-06 — la webapp de `main` et le manuel

Cellule Spark `crm`, révision `dc24db3c` (décision 857, sans nouvel instantané, un `pg_dump -Fc` avant) ; aucune migration.
**Vérifié** : registre inchangé à 167 lignes ; la route publique sert le bundle de ce build ; `verifier.sh` 33/34
(INC-277). Le constat fonctionnel du responsable reste à faire.

#### `CRM-112` T8 — le jeu de démonstration des champs de l'affaire, ses preuves et son manuel

*En développement seulement : le seed n'existe qu'en développement ; le manuel et ses images sont à livrer (décisions 853
et 855, `docs/SPEC-seed.md` §38).*

- Le seed pose cinq champs de l'affaire (SIRET et Secteur listés, Date de signature, Budget du client, un Ancien code client
  archivé qui garde sa valeur), treize valeurs sur cinq affaires, l'exigence du SIRET sur « Négociation → Signature » du
  workflow par défaut — posée avant sa copie, qui la porte aussi —, un modèle d'email qui cite le SIRET, et une suggestion
  de l'assistant qui le doublonne. « Refonte du monitoring — Vertuo » est bloquée vers Signature faute de SIRET.
- Une base de développement seedée avant cette version se recrée une fois (`./resetMe.sh`).
- Un E2E de bout en bout sur ce jeu, et ses captures aux quatre paliers ; les preuves qui supposaient un espace sans champ
  commun sont ajustées.
- Le manuel montre la fiche du jeu de démonstration ; ses images de la fiche, de l'éditeur et des modèles sont renouvelées.
- Correctif de la fiche : l'arrivée sur un champ demandé par un déplacement refusé, et sur la checklist, attend que les
  champs de l'affaire soient affichés ; ils la repoussaient sinon hors de la fenêtre (décision 856). **Avec la webapp de
  `main`.**

### Déployé en production, 2026-11-05 (seconde fenêtre) — migration 169, la fonction `ia`, la webapp de `main`, le manuel

Cellule Spark `crm`, révision `ae9888f9` (décision 854, sans nouvel instantané, un `pg_dump -Fc` avant) ; `functions`
redémarré. **Vérifié** : registre à 167 lignes, la dernière `0169_suggestion_ia_champs_communs.sql` ; le défaut
`common_field` connu de la base ; `verifier.sh` 33/34 (INC-277). Le constat fonctionnel du responsable reste à faire.

#### `CRM-112` T7 — le générateur de workflow ne doublonne pas un champ de l'affaire (migration `0169`)

*En développement seulement. Prouvé par la suite pgTAP `0158`, l'API et l'E2E du générateur contre le simulateur, et les
unitaires de la fonction `ia` et de l'écran (décision 851, docs/SPEC-ia.md §14.11).*

- La base relève le défaut bloquant `common_field` quand un champ nouveau proposé par l'IA reprend un champ de l'affaire
  actif de l'espace, par sa clé ou par son libellé ; l'acceptation reste refusée tant qu'il demeure. Un champ archivé ne
  compte pas, et un champ vivant d'un workflow existant n'est jamais relevé.
- La fonction `ia` envoie au modèle la consigne de ne pas déclarer de champ pour ces informations.
- L'aperçu de la suggestion nomme le champ de l'affaire repris par son libellé.
- Le simulateur de développement gagne le scénario `champ_commun`.
- Connecteur MCP : non concerné.

### Déployé en production, 2026-11-05 — migration 168, la webapp de `main`, l'image `mcp`, le manuel

Cellule Spark `crm`, révision `b9fa4d11` (décision 852, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** : registre à
166 lignes, la dernière `0168_recherche_champs_communs.sql` ; `value_tsv` et son index présents ; image `mcp` reconstruite,
saine ; `verifier.sh` 33/34 (INC-277). Le constat fonctionnel du responsable reste à faire.

#### `CRM-127` T4 — « Tester la connexion » sur les comptes entrants et les identités sortantes (webapp seule)

*En développement seulement. Prouvé par les unitaires des deux écrans, `e2e/ui/tester-connexion.spec.ts` (vraies sessions
IMAP et SMTP, échec par un mauvais mot de passe puis remise en état) et `e2e/mail/releve-datee.spec.ts` (décisions 849 et
850, `docs/SPEC-mail-subsystem.md` §23).*

- Réglages ▸ Comptes de messagerie entrante et Identités d'expédition : chaque ligne porte « Tester la connexion ». Le
  verdict s'écrit sous la ligne — « Connexion réussie. » ou « Échec : » et sa cause —, et la liste est relue.
- Un second test dans les 30 secondes, une ligne désactivée ou sans mot de passe, une session expirée ou un service muet
  sont dits chacun par leur phrase.
- Une boîte ou une identité en erreur nomme sa cause à côté de sa pastille ; l'état `pending` se lit « Non testée ».
- L'écran d'état de la messagerie montre la date de la dernière relève réussie (la relève la date depuis la migration
  151, en production).
- Le harnais `scripts/verify-mail-inbound.sh` est rejoué en entier : pytest passe par `scripts/lib/pytest-mail-sync.sh`
  sur un hôte sans `pip` (décision 847, INC-345).

#### `CRM-112` T6 — la recherche globale par les champs de l'affaire (migration `0168`)

*En développement seulement. Prouvé par la suite pgTAP `0157`, le test d'API `e2e/api/recherche-champs-communs.spec.ts`
et l'unitaire du module de recherche (décisions 844 et 848, docs/SPEC-champs-communs.md §10).*

- La palette de recherche trouve une affaire par ses champs de l'affaire : un texte, une adresse email, un téléphone,
  une adresse web, ou le libellé d'un choix. Les nombres, montants, dates, cases, personnes, contacts et fichiers ne se
  cherchent pas, ni les champs archivés.
- Le résultat dit par quel champ : « SIRET : 552 100 554 ». Une affaire trouvée par son titre garde un résultat sans
  extrait.
- Les droits sont ceux de l'affaire : une personne ne trouve que ce qu'elle lit. La recherche reste lue sous ses droits,
  et la valeur cherchable est posée par la base, qui la recalcule quand les choix d'un champ changent.
- Le connecteur MCP rend le même extrait par son outil de recherche ; aucun outil nouveau.

#### `CRM-112` T9 — les champs de l'affaire dans le connecteur MCP (image `mcp`, aucune migration)

*En développement seulement. Prouvé par les tests pytest du connecteur et par `scripts/verify-mcp.sh` contre la vraie
base (décision 846, docs/SPEC-mcp.md §9.2 sexdecies).*

- Nouvel outil `crm_common_field_list` (famille `affaires`, « Consulter ») : les champs de l'affaire de l'espace, avec
  leur clé, leur type, leur aide, leurs choix et leur devise ; les archivés sur demande.
- `crm_card_get` rend `common_fields`, la partie commune de la fiche : chaque champ actif, rempli ou `null`, puis les
  champs archivés qui gardent une valeur.
- `crm_card_update` écrit `common_fields` par clé, sous les politiques de l'écran : mise à jour, sinon insertion, et
  `null` vide la valeur. Une clé inconnue ou un champ archivé (`common_field_archived`) est refusé avant tout geste ;
  `invalid_field_value` est nommé avec sa clé.
- `crm_card_list` accepte `common_fields`, des filtres directs de la forme des vues, qui affinent ceux de la vue. Une
  clé inconnue ou archivée, ou une condition qui ne convient pas au type du champ, est refusée et nommée.
- Aucune case nouvelle dans la matrice du connecteur.

### Déployé en production, 2026-11-04 (quatrième fenêtre) — migration 167, la webapp de `main`, le manuel

Cellule Spark `crm`, révision `a914f9b3` (décision 845, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** : registre à
165 lignes, la dernière `0167_modeles_champs_communs.sql` ; le déclencheur des variables présent ; `verifier.sh` 33/34
(INC-277). Le constat fonctionnel du responsable reste à faire.

#### `CRM-112` T5 — les champs de l'affaire dans les modèles d'email (migration 167)

- Un modèle d'email peut citer un champ de l'affaire, `{{card.field.<clé>}}` : la palette de l'éditeur les propose dans un
  second groupe, « Champs de l'affaire », chacun sous son libellé. À l'envoi et dans les relances automatiques, la valeur
  est mise en forme selon le type ; un champ vide laisse un trou que la prévisualisation signale.
- Une variable de champ inconnue ou archivée est refusée comme les autres, sous le nom de son champ (objet ou corps).
- Archiver un champ cité par un modèle est refusé : le message, « Ce champ est employé — … », nomme les transitions et
  les modèles.
- **Migration `0167`**. Le connecteur MCP n'est pas concerné (décision 841).
- Manuel, §14.1 et §18.16 (image renouvelée).
- **À livrer ensemble** : la migration `0167` et la webapp.

### Déployé en production, 2026-11-04 (troisième fenêtre) — migration 166, la webapp de `main`, l'image `mcp`, le manuel

Cellule Spark `crm`, révision `6a190ad9` (décision 843, sans nouvel instantané, un `pg_dump -Fc` avant). **Vérifié** : registre à
164 lignes, la dernière `0166_filtres_references_fichiers.sql` ; `verifier.sh` 33/34 (INC-277). Le constat fonctionnel du
responsable reste à faire.

#### `CRM-112` T4.c — filtrer sur une personne, un contact, un fichier (migration 166)

- Le panneau « Champs de l'affaire » de la vue liste filtre aussi les champs qui désignent une personne (choisie parmi les
  membres de l'espace), un contact (choisi dans le carnet) ou un fichier (« Renseigné » ou « Vide »). Tous les types de
  champ se filtrent désormais ; une vue sauvegardée et l'export les retiennent.
- **Migration `0166`** : la forme `{"is": "filled"}` acceptée, les trois types interprétés en base comme à l'écran.
- **Image `mcp`** : `crm_card_list(view=…)` applique ces filtres.
- Manuel, §9.11.
- **À livrer ensemble** : la migration `0166`, la webapp et l'image `mcp`.

### Déployé en production, 2026-11-04 (seconde fenêtre) — migration 165, la webapp de `main`, l'image `mcp`, le manuel

Cellule Spark `crm`, révision `d1dcff73` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` (décision 840, sans
nouvel instantané, un `pg_dump -Fc` pris avant), l'image `mcp` reconstruite, le manuel publié (544 fichiers, deux passes).
**Vérifié, en lecture seule** : registre à 163 lignes, la dernière `0165_vues_filtres_communs.sql` ; les deux fonctions ;
`verifier.sh` 33/34 (INC-277, antérieur). Le constat fonctionnel du responsable reste à faire.

#### `CRM-112` T4.d — les filtres des champs de l'affaire dans les vues sauvegardées et l'export (migration 165)

- Une vue sauvegardée retient désormais les filtres posés dans « Champs de l'affaire » et les rouvre ; « Filtres
  modifiés depuis la vue » paraît dès qu'ils s'en écartent. « Exporter en CSV » les applique — une date et heure s'y lit
  à l'heure de l'appareil, comme dans la liste. Le panneau ne dit plus qu'ils sont ignorés.
- **Migration `0165`** : la vue garde ses filtres de champ sous une forme structurée (`common_fields`), validée par la
  base ; `export_cards` les interprète comme l'écran, et refuse un fuseau inconnu.
- **Image `mcp`** : `crm_view_list` rend les filtres de champ d'une vue (`filters.fields`), et `crm_card_list(view=…)`
  les applique, comme la vue liste — une date et heure s'y lit en UTC. Même famille « Affaires », aucune case nouvelle.
- Manuel, §9.11 (image renouvelée) et §33.
- **À livrer ensemble** : la migration `0165`, la webapp et l'image `mcp`.

### Déployé en production, 2026-11-04 — migration 164, la webapp de `main`, le manuel

Cellule Spark `crm`, révision `1a6af590` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` (décision 836,
sans nouvel instantané, un `pg_dump -Fc` pris dans la cellule avant la fenêtre), puis le manuel publié (544 fichiers, deux
passes). **Vérifié, en lecture seule** : registre à 162 lignes, la dernière `0164_filtres_champs_communs.sql` ; les trois
colonnes de recherche et la politique en semi-jointure ; `verifier.sh` 33/34 (INC-277, antérieur). Campagne E2E complète
jouée avant la fenêtre. Le constat fonctionnel du responsable reste à faire.

#### `CRM-112` T4.b — filtrer la vue liste sur les champs de l'affaire (migration 164)

- Le bouton « Champs de l'affaire » rejoint la barre de filtres de la vue liste, et ouvre sous elle un panneau : un filtre
  par champ, selon son type — un texte « Contient », sans tenir compte des majuscules ni des accents ; des choix à
  cocher ; un nombre ou un montant entre deux bornes ; une date entre deux jours ; une case oui, non ou vide. Rien ne
  filtre avant « Appliquer » ; le bouton dit combien de filtres sont actifs ; une borne illisible est refusée sous son
  champ. Les filtres s'appliquent au serveur, avec le compte et la pagination justes, et s'inscrivent dans l'adresse.
  « Effacer les filtres » les retire avec les autres. L'export CSV et les vues sauvegardées ne les retiennent pas encore,
  et le panneau le dit.
- **Migration `0164`** : trois colonnes de recherche posées par la base sur les valeurs communes (`value_search`,
  `value_date`, `value_timestamp`) ; la politique de lecture de ces valeurs devient une semi-jointure — le même droit,
  évalué une fois par requête au lieu d'une fois par valeur (mesuré : 37,7 → 24,6 ms, et un coût qui ne croît plus).
- Manuel, §9.11 avec une image, et §18.16.
- **À livrer ensemble** : la migration `0164` et la webapp.

### Déployé en production, 2026-11-03 (troisième fenêtre) — migrations 162 et 163, l'image `mcp`, la webapp de `main`, le manuel

Cellule Spark `crm`, révision `52da28ac` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` (décision 834,
sans nouvel instantané, un `pg_dump -Fc` pris dans la cellule avant la fenêtre), l'image `mcp` reconstruite dans la
cellule, puis le manuel publié (543 fichiers, deux passes). **Vérifié, en lecture seule** : registre à 161 lignes, la
dernière `0163_fil_valeurs_communes.sql` ; les deux déclencheurs qui refusent un envoi sous le jeton du connecteur ;
`mail_drafts` présente ; `crm_mail_prepare` dans l'image `mcp` ; `verifier.sh` 33/34 (INC-277, antérieur). Campagne E2E
complète jouée avant la fenêtre (décisions 830 et 832). Le constat fonctionnel du responsable reste à faire.

#### `CRM-112` T4.a — les champs de l'affaire en colonnes de la vue liste (sans migration)

- Dans Réglages ▸ « Champs de l'affaire », la case « Afficher dans la liste des affaires » fait d'un champ une colonne de
  la vue liste de chaque channel, après les colonnes habituelles ; la ligne du champ porte « Dans la liste ». Les champs
  personne, contact et fichier n'en ont pas : la case leur est refusée, avec sa raison.
- Une valeur se lit comme sur la fiche ; un montant a le format de la colonne « Montant ». Les valeurs viennent avec la
  page, sans lecture par ligne.

#### `CRM-112` T3.d — une valeur de l'affaire dans le fil (migration 163)

- Remplir ou changer un champ de l'affaire écrit une ligne « Champ renseigné » au fil, le champ nommé suivi de « champ de
  l'affaire ». La ligne appartient à l'affaire et non à l'un de ses rattachements : elle paraît sur la fiche de chacun.
  Une valeur réécrite à l'identique n'écrit rien.

#### `CRM-112` T3.c — les champs de l'affaire sur la fiche (sans migration)

- La fiche d'une affaire porte un bloc « Champs de l'affaire », juste après les rattachements : les champs communs de
  l'espace, remplis comme les questions du formulaire et enregistrés chacun à la sortie du champ. La valeur appartient à
  l'affaire, la même dans tous ses channels. Un champ archivé qui garde une valeur reste lisible, marqué « Archivé ».
- Un déplacement refusé parce qu'un champ de l'affaire est vide le nomme dans le bandeau du board, et « Renseigner ces
  champs » mène à lui, mis en évidence et focalisé.
- Manuel, §9.6 et §18.16, avec une image.

#### `CRM-128` — le connecteur MCP prépare les emails, il ne les envoie jamais (INC-341, décision 829)

- **T2 (migration `0162`)** : une file de **mails préparés**, `mail_drafts`, que seule la personne au nom de laquelle un
  mail a été préparé peut lire. `prepare_email` prépare un mail rattaché à son affaire ; `send_email_draft` l'envoie
  avec le contenu relu, par la même porte que l'écran (signature, quota, journal) ; `discard_email_draft` l'écarte.
  **La base refuse tout envoi venant du connecteur** : un déclencheur sur les deux files d'envoi rejette toute insertion
  sous son jeton (`review_required`), quelle que soit la fonction. Les relances automatiques ne changent pas.
- **T3 (image `mcp`)** : `crm_mail_send` est retiré. `crm_mail_prepare` prépare un email et rend le lien de relecture ;
  `crm_mail_draft_list` liste vos mails préparés en attente ; `crm_mail_draft_discard` en écarte un. Famille
  « Messagerie », aucune case nouvelle. Manuel §33.1 et §33.5.
- **T4 (webapp)** : dans l'inbox, l'entrée « Mails préparés » paraît en tête dès qu'un mail vous attend ; elle mène à
  la liste, du plus ancien au plus récent, puis à la relecture : un bandeau rappelle que le mail n'est pas envoyé, et le
  formulaire d'envoi habituel s'ouvre prérempli (adresse proposée, destinataires, copie, copie cachée, objet, message).
  « Mettre en file » envoie ce qui a été relu ; « Écarter » demande une confirmation. Le lien de l'assistant
  (`/inbox?brouillon=…`) ouvre la relecture. Sur la fiche, un encadré « Mail préparé, à relire » mène au même endroit.
  L'onglet « Connecteur MCP » dit que préparer compte comme « ajouter ». Manuel §12.4, avec trois images.
- **T5 (seed)** : deux mails préparés en attente pour Camille, comme un assistant les aurait préparés, et un écarté.
- **À livrer ensemble** : la migration `0162`, l'image `mcp` et la webapp de T4 (l'écran de relecture). Sans l'écran,
  un mail préparé ne peut pas être envoyé.

### Déployé en production, 2026-11-03 (seconde fenêtre) — migration 161, la webapp de `main`, le manuel

Cellule Spark `crm`, révision `fbc71e59` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` (décision 828,
sans nouvel instantané, un `pg_dump -Fc` pris dans la cellule avant la fenêtre), puis le manuel publié (538 fichiers,
deux passes). **Vérifié, en lecture seule** : registre à 159 lignes, la dernière `0161_champs_communs_comparaisons_apercu.sql`,
`preview_common_field_requirement` présente, `verifier.sh` 33/34 (INC-277, antérieur).

#### `CRM-112` T2.c.2 et T3.b — exiger un champ de l'affaire dans l'éditeur de workflows (migration 161)

- L'éditeur de workflows propose, dans « Exiger un champ », les champs de l'affaire après ceux du workflow, en deux
  groupes. L'aperçu dit combien d'affaires en cours ne pourraient plus emprunter le chemin, mesuré par la base
  (`preview_common_field_requirement`). Une exigence commune porte la mention « Champ de l'affaire », et « Ne plus
  exiger » la retire. Un workflow sans question active peut tout de même exiger un champ de l'affaire.
- **Corrigé (INC-344, livrée avec la 157)** : la comparaison de deux versions qui ne différaient que par un champ commun
  exigé disait « différentes » sans rien lister. Les deux comparaisons — versions, copie et source — portent désormais
  la collection « Champs de l'affaire exigés par une transition ».
- Manuel, §18.9 et §18.16, avec une image.

### Déployé en production, 2026-11-03 — migrations 150 à 160, la webapp de `main`, les images `mcp` et `mail-sync`, le service `functions`, le manuel

Cellule Spark `crm`, révision `e44d04aa` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` (décision 827),
sur l'instantané de VM confirmé par le responsable et un `pg_dump -Fc` pris dans la cellule avant la fenêtre ; puis les
images `mcp` et `mail-sync` reconstruites dans la cellule, le service `functions` redémarré, et le manuel publié (537
fichiers, deux passes). **Vérifié, en lecture seule** : registre à 158 lignes, la dernière
`0160_suggestion_ia_exigences_communes.sql`, les onze migrations 150 à 160 en `application` ; `rendre_modele_email`
prend `p_placement_id` ; `attach_card`, `detach_card`, `mail_inbound_account_record_sync`,
`authorize_mail_connection_test` et `app.validate_field_value` présents ; les trois tables des champs communs présentes ;
93 affaires, 93 rattachements, aucune affaire sans rattachement ; 537 objets dans le bucket `manual` ; `verifier.sh`
33/34 — le seul échec est le compteur de redémarrage de `rest` (INC-277), antérieur à la fenêtre. Le constat du
responsable reste à faire (`docs/PROD_MIGRATIONS.md` §8, entrée du 2026-11-03).

#### `CRM-111` T4 à T9 — rattachements multiples : les lectures, la fiche, la pastille, le seed, le connecteur

- **`CRM-111` T9 — le connecteur MCP et les rattachements** : trois outils, `crm_card_attach`, `crm_card_placement_update`,
  `crm_card_placement_archive` ; `crm_card_get` liste les rattachements lisibles, `crm_card_list` rend le rattachement de
  chaque ligne, et les déplacements, le sommeil et le réveil peuvent désigner un rattachement. Famille « Affaires »,
  aucune case nouvelle. Image `mcp` reconstruite. Manuel §33.5.

- **`CRM-111` T8 — le seed des rattachements multiples** : deux affaires posées par les vraies fonctions portent les
  cinq situations de la spécification — « Plateforme de billetterie — Musée des Confluences », dans « Grands comptes »
  et « Refonte de site » ; « Infogérance applicative — Groupe Ardent », active dans « Maintenance », archivée dans
  « Refonte de site », en sommeil dans « Grands comptes ». `scripts/verify-seed-rattachements.sh` les relit sous les
  jetons des trois profils. Les preuves qui comptaient les affaires du seed sont révisées. Aucune migration.

- **`CRM-111` T7.5 et T7.6 — la pastille « aussi rattachée à », et le manuel** : sur le board et dans la vue liste, une
  affaire rattachée à d'autres channels porte une pastille « +N » qui les nomme au survol et au focus clavier — elle ne
  compte que ceux que l'on lit. Le manuel rassemble les rattachements en une section 9.17, « Rattacher une affaire à
  plusieurs channels ». Webapp seule.

- **`CRM-111` T7.4 — retirer un rattachement depuis la fiche** : « Retirer », sur chaque ligne du bloc, réservé aux
  administrateurs de l'espace et inactif sur le dernier rattachement, chaque fois avec sa raison ; une confirmation
  nomme le rattachement et ce qui est perdu. Retirer celui de la fiche ouvre la fiche d'un rattachement restant. Le fil
  nomme « Rattachée à un channel » et « Rattachement retiré » au lieu de « Événement ». Webapp seule ; manuel §9.6.

- **`CRM-111` T7.3 — rattacher une affaire à un channel depuis sa fiche** : « Rattacher à un channel », sous la liste
  du bloc, propose les channels ouverts que l'on peut modifier et où l'affaire n'est pas encore ; l'affaire y entre à
  l'étape initiale, et sa fiche s'ouvre à l'adresse du nouveau rattachement. Chaque refus de la base a sa phrase. Webapp
  seule ; manuel §9.6.

- **`CRM-111` T7.2 — le bloc « Rattachements » de la fiche** : sous l'en-tête, une ligne par channel de l'affaire que
  l'on lit — celui de la fiche marqué « fiche ouverte », les autres en liens vers leur fiche avec leur étape, leur
  responsable, leur montant et leurs pastilles. « Archiver » et « Désarchiver » agissent sur un seul rattachement ; la
  commande d'un channel qu'on ne peut pas modifier est inactive, avec son motif en tête du bloc. Webapp seule ; manuel
  §9.6.

- **`CRM-111` T7.1 — la fiche au rattachement de l'adresse** : la fiche d'une affaire rattachée à plusieurs channels
  s'ouvre sur le rattachement du channel de son adresse — étape, formulaire et valeurs, responsable, montant, prochaine
  action, sommeil, checklist et relance sont les siens. Une adresse d'un channel où l'affaire n'est pas rattachée dit
  « Cette affaire n'est pas rattachée à ce channel » et propose ses rattachements lisibles (INC-065). Webapp seule ;
  manuel §9.6.

- **`CRM-111` T6.2 — le rendu d'un modèle par rattachement** (migration `0158`) : une relance automatique remplit
  l'étape, le montant, la prochaine action et le channel de son modèle avec le rattachement sur lequel sa séquence a été
  armée, et non plus avec le plus ancien. La prévisualisation de Réglages ▸ Modèles d'emails offre un choix
  « Rattachement » pour une affaire rattachée à plusieurs channels. Webapp livrée avec la migration ; manuel §14.2.

- **`CRM-111` T6.1 — le dossier d'une affaire hors de l'arborescence** (migration `0154`) : le dossier IMAP d'une affaire
  devient `CRM/Affaires/<titre> (<8 derniers caractères de l'identifiant>)`, et `mail-sync` y déplace les dossiers
  existants à sa relève suivante ; une affaire rattachée à plusieurs channels n'a qu'un dossier. L'inbox liste les
  affaires sous « Affaires », sans track ni channel. Image `mail-sync` et webapp livrées avec la migration ; manuel §12.2.

- **`CRM-111` T5.2 — la marque « partagée » de « Rentabilité »** : la ligne d'une affaire rattachée à plusieurs
  channels porte « partagée » dans la colonne de l'état, et une phrase sous le tableau dit que le sous-total d'un track
  et le total ne comptent ses montants qu'une fois. Webapp seule, avec la migration `0153` ; manuel §29.3.

- **`CRM-111` T5.1 — la rentabilité par rattachement** (migration `0153`) : une affaire rattachée à plusieurs channels
  paraît sous chacun dans « Rentabilité », avec l'état et le montant de ce rattachement ; ses recettes, coûts et
  personnel y sont rappelés, et le sous-total d'un track qui la porte deux fois, le total, les mentions et
  `crm_profitability_report` ne la comptent qu'une fois. Le filtre d'état porte sur l'état du rattachement. Tant
  qu'aucune affaire n'a plus d'un rattachement, rien ne change à l'écran ; la marque « partagée » vient avec T5.2.

- **`CRM-111` T4.2 — la marque « partagée » du rapport de temps** : une affaire rattachée à plusieurs channels paraît
  sous chacun dans le rapport mensuel, sa ligne marquée « partagée », et une phrase sous le tableau dit que le total ne
  compte sa saisie qu'une fois ; le bloc « Coût du personnel » d'un track le dit aussi quand l'affaire est rattachée à
  deux de ses channels. Webapp seule, avec la migration `0150` de T4.1 ; manuel §28.4.

- **`CRM-111` T4.1 — la recherche, le temps et la relance à plusieurs rattachements** (migration `0150`) : une
  affaire trouvée par la recherche est nommée par tous les channels où elle est rattachée et que l'on lit, dans l'ordre
  des tracks puis des channels, et son lien mène au premier ; elle se trouve aussi par la prochaine action de chacun. Le
  temps saisi sur une affaire paraît sous chacun de ses channels, marqué partagé, et les totaux du rapport, de la série
  « Personnel », de la fiche, de la rentabilité et de `crm_time_report` ne le comptent qu'une fois. La relance d'une
  affaire figée désigne le rattachement figé. Tant qu'aucune affaire n'a plus d'un rattachement, rien ne change à
  l'écran ; la marque « partagée » du rapport vient avec T4.2.

#### `CRM-112` T1 à T3.a — les champs communs de portée espace (migrations 152, 155 à 157, 159 et 160)

- Deux tables, `card_common_fields` (les définitions, propres à l'espace) et `card_common_field_values` (une valeur par
  affaire et par champ), avec leurs politiques. Un administrateur définit les champs, la lectrice lit sans écrire, et un
  membre qui écrit l'affaire écrit sa valeur.
- La validation par type est partagée par les champs de workflow et les champs communs (`app.validate_field_value`).
- Aucun écran ne les montre encore (T3). Les mesures du filtre et de la recherche sont au §8 et au §10 de
  `docs/SPEC-champs-communs.md`.
- **T2.a (migration 155)** : une transition peut exiger un champ commun (décision 819), dans une table distincte des
  exigences de champ de workflow. L'archivage d'un champ exigé est refusé, et le refus nomme les transitions. `move_card`
  en tiendra compte en T2.b.
- **T2.b (migration 156)** : `move_card` refuse le déplacement d'une affaire à laquelle manque un champ commun exigé par
  la transition. Le refus `missing_required_fields` nomme sa clé après celles des champs de workflow.
- **T2.c.1 (migration 157)** : les versions d'un workflow photographient les champs communs exigés. La restauration
  les rétablit et refuse un champ archivé ; la copie vers un track les reprend, et le journal d'audit les inscrit.
- **T2.d.0 (migration 159)** : accepter une suggestion de l'assistant garde les champs communs exigés. Elle corrige la
  157 et part avec elle.
- **T2.d.1 et T2.d.2 (migration 160, fonction `ia`)** : l'assistant connaît les champs communs de l'espace et peut en
  exiger un sur une transition, par sa clé, sans jamais en créer. Une clé inconnue, une transition absente ou un doublon
  sont relevés comme défauts.
- **T2.d.3 (webapp)** : le panneau de suggestion montre les champs communs exigés sous « Champs communs exigés », nommés
  par leur libellé, leur clé à côté, « Archivé » quand il y a lieu ; on les retire comme les autres exigences, et retirer
  une étape ou une transition emporte les siennes. Le différentiel d'une modification les compare au workflow vivant, et
  les trois défauts ont leur phrase. **Corrigé avant toute livraison** : « Enregistrer la correction » effaçait la liste
  que l'assistant avait proposée. Manuel, chapitre 18, avec une image.
- **T3.a (webapp)** : Réglages ▸ « Champs de l'affaire » (`/reglages/champs`), après « Workflows » dans l'index. On y
  déclare, modifie, réordonne, archive et restaure les champs communs, avec le formulaire et les commandes de l'éditeur
  de workflows, extraits dans un module partagé sans changer leur rendu. L'archivage d'un champ exigé par une transition
  est refusé, et le message nomme les transitions avec un lien vers l'éditeur. La lectrice consulte, commandes grisées
  avec leur raison. Manuel, section 18.16, avec deux images. La case « Afficher dans la liste » viendra avec la vue liste
  (T4).

#### `CRM-127` T2 et T3 — la relève date `last_sync_at`, et le test de connexion passe par une fonction edge (migration 151)

- **`CRM-127` T2 et T3 — la relève date `last_sync_at`, et le test de connexion d'un compte de messagerie passe par une
  fonction edge** (décision 816, INC-340 ; `docs/SPEC-mail-subsystem.md` §23). Migration `0151` :
  `mail_inbound_account_record_sync`, réservée à `service_role`, que `mail-sync` appelle à la fin de chaque relève allée
  au bout ; `authorize_mail_connection_test`, qui accorde le test au seul droit d'écrire la ligne, rend le même `404` pour
  une ligne absente ou interdite, refuse une ligne désactivée et un second test sous 30 s. Nouvelle fonction edge
  `mail-connection-test` : la base décide avec le jeton de l'appelant, puis la fonction relaie vers `mail-sync` avec son
  jeton interne, remis à elle seule. Défaut trouvé par la suite pgTAP avant tout commit : sur une ligne sans propriétaire,
  la comparaison au propriétaire valait `NULL` et le refus ne se déclenchait pas. L'écran d'état affichera la vraie date
  de dernière relève. Le bouton des écrans de réglages reste à livrer (T4). **Livrés ensemble** : migration `0151`, image
  `mail-sync`, service `functions`.

### Déployé en production, 2026-11-02 — migrations 144, 145, 148 et 149, la webapp de `main`, l'image `mcp`, le manuel

Cellule Spark `crm`, révision `9e64cb73` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, sur l'instantané
existant (décision 815), après la campagne de renouvellement des captures (`9e64cb73`) et la confirmation du geste
préalable d'INC-335 (§2.26, décision 817). L'image `mcp` est reconstruite dans la cellule, et le manuel publié (525
fichiers, deux passes). **Vérifié, en lecture seule** :
- registre à 147 lignes, dont 0144, 0145, 0148 et 0149 ;
- préfixe `c-` pour l'espace, aucune adresse d'affaire hors forme ;
- aucune cadence active sur l'identité de service ;
- `render_mail_template_sample`, `attach_card` et `detach_card` présentes ;
- `verifier.sh` 33/34 (le compteur de redémarrages de `rest`, antérieur).

Restent les constats du responsable et, pour `CRM-123`, l'alias `app-*` chez l'hébergeur avant toute régénération.

#### INC-335 — l'identité de service ne sert qu'aux envois automatiques, et l'envoi prend votre adresse par défaut

- **L'adresse « par défaut » sert enfin à quelque chose.** Le formulaire « Écrire un message » choisit d'avance votre
  identité par défaut. Sans défaut, il prend votre unique identité ; avec plusieurs identités sans défaut, il affiche
  « Choisir une adresse ». Auparavant, il prenait la première adresse par ordre alphabétique.
- **Le bloc d'armement d'une relance** présélectionne de même votre identité par défaut quand vous êtes le responsable
  du rattachement (décision 803) ; sinon, vous choisissez.
- **L'identité de service de l'espace ne s'emprunte plus**, ni pour envoyer ni pour armer une relance, même par une
  administratrice ou un administrateur. Elle ne sert qu'aux envois automatiques, comme le récapitulatif quotidien. La
  base la refuse (`identity_not_available`, migration `0149`), et l'écran ne la propose plus.
- **Les relances déjà armées avec l'identité de service sont fermées** par la migration, sous un nouveau motif,
  `identity_withdrawn`. Elles sont à réarmer avec une identité personnelle (contrat de déploiement).
- **Réglages ▸ Identités d'expédition nomme le propriétaire** de chaque adresse : « Service », ou le nom de la personne.
  Plusieurs pastilles « Par défaut » ne s'y contredisent plus, puisque chacune appartient à quelqu'un d'autre. La case
  devient « Identité par défaut de cette personne », ou « … des envois automatiques » pour l'identité de service.
- Connecteur MCP : `crm_mail_send` n'emprunte plus l'identité de service, et prend votre identité par défaut quand
  `from_address` est absente (décision 805, qui révise la décision 684).
- Seed : Camille, l'administratrice, a désormais sa propre identité (`admin@p2enjoy.test`), avec laquelle part l'envoi
  de démonstration.
- À livrer : la migration `0149`, la webapp et l'image `mcp`, après le geste préalable des administrateurs.

#### `CRM-125` — le composer des séquences prévisualise chaque palier, et la séquence entière

- Dans la fiche d'une séquence, un bouton « Aperçu » par palier et « Prévisualiser la séquence » montrent l'objet, le
  corps et la signature sur des données d'exemple (M. Dupont, ENTREPRISE INC, Projet exemple), avec les délais cumulés
  depuis l'armement. L'expéditeur est l'identité d'envoi de la personne, ou un expéditeur fictif signalé.
- Migration `0145` : la fonction `public.render_mail_template_sample`, sans table ni donnée.

#### `CRM-013` — les colonnes protégées sont closes ; les jetons d'API sont abandonnés (INC-338, décision 779)

- La cible `api_tokens.token_hash` n'attend plus de table : la décision 779 a abandonné les jetons d'API au profit du
  connecteur MCP. L'assertion pgTAP `0015` et le contrôle de `scripts/verify-colonnes-protegees.sh` sont **révisés** en
  témoins de cette décision : ils rougiraient si une table `api_tokens` naissait sans arbitrage. Aucun changement de
  schéma ni d'interface.

#### `CRM-126` — la rentabilité donne une balance par devise, dans un seul tableau

- L'écran « Rentabilité » ne rend plus un tableau par devise mais **un seul tableau**. Chaque case donne une valeur par
  devise, l'une sous l'autre, suivie de son code : le total montre une balance EUR et une balance CHF (ou USD), jamais
  leur somme. Les en-têtes de colonne ne nomment plus la devise.
- « Non calculable — plusieurs devises » disparaît. Une affaire dont les montants sont dans plusieurs devises a une
  marge dans chacune, et ne retire plus la marge de son channel, de son track et du total. Son taux de marge reste
  vide, comme celui des sous-totaux qui la contiennent.
- Le bloc « Rentabilité » de la fiche d'une affaire suit la même règle.
- Connecteur MCP : `crm_profitability_report` rend la marge de chaque devise, `multi_currency` à la place de
  `calculable`, et la marge des totaux par devise (`margin`). Aucune migration ; la webapp et le service `mcp` sont à
  redéployer.

#### `CRM-124` — la prévisualisation d'un modèle choisit le contact de l'affaire quand elle n'en a qu'un

- Dans « Réglages ▸ Modèles d'emails », la prévisualisation présélectionne le contact quand l'affaire choisie en a
  **un seul** rattaché. Aucun ou plusieurs : le champ reste sur « Aucun contact ». Un contact choisi à la main n'est
  jamais remplacé au changement d'affaire. Aucune migration.

#### INC-333 — le mois du rapport de temps se choisit dans tous les navigateurs

- Le rapport mensuel de l'écran « Temps » et le bloc « Coût du personnel » des coûts d'un track choisissent leur mois
  par « Mois précédent », « Mois suivant » et « Ce mois-ci ». Dans Firefox, le champ de mois ne se saisissait pas : le
  navigateur le rendait en champ texte, et l'écran le ramenait au mois du jour à chaque frappe.
- Le mois du bloc du track vit désormais dans l'adresse (`?mois=AAAA-MM`), comme celui du rapport. Il survit au
  rechargement.

#### INC-332 — à 390 px, l'en-tête garde une seule ligne de commandes

- Sous 768 px, le nom de la personne connectée passe en lecture d'écran seule, et l'avatar reste. L'icône « Aide » faisait
  passer la cloche et l'identité sur une deuxième ligne de commandes.

#### `CRM-123` — le préfixe des adresses d'affaire se règle par espace, et une régénération l'applique

- Sur la fiche d'un espace (Plateforme), « Modifier » règle le **préfixe des adresses d'affaire** — `app-` par exemple —,
  pour suivre l'alias que le serveur de messagerie remet au CRM. Le préfixe `c-` était fixe : une messagerie qui ne
  délègue qu'un motif d'alias sur son domaine ne remettait rien aux affaires.
- La section « Adresses des affaires » dit combien d'affaires ont une adresse hors du préfixe courant, et **« Régénérer
  les adresses »** leur en tire de nouvelles, après une confirmation qui dit ce que le geste coûte. Réservé aux
  superadministrateurs, refusé en base à tout autre.
- Migration `0144` : aucune adresse ne change à son application (`docs/PROD_MIGRATIONS.md` §2.29).

#### `CRM-122` — les captures versionnées ne changent plus qu'à la demande (outillage de test)

- `npm run e2e:ui` écrit ses captures dans `e2e/output/<unité>/` et ne les recopie dans `docs/captures/` que pour
  l'unité nommée par `CAPTURES_UNITES`, ou pour toutes avec `CAPTURES_RENOUVELLEMENT=1`. La vidéo du board suit la même
  règle. `npm run captures:rapport` trie un renouvellement par écart de pixels et rend le bruit à sa version committée.

#### INC-330 — le manifeste des images du manuel ne retient plus aucun secret

- `fusionnerManifeste` (`scripts/manuel/images.mjs`) écarte tout libellé relevé qui a la forme d'un secret : un secret
  de webhook `whsec_…`, un JWT, une suite d'au moins 32 chiffres hexadécimaux. Il purge aussi les entrées déjà inscrites.
  Le manifeste ne retenait qu'un seul libellé de cette forme, le secret de signature d'un webhook de la base de
  développement, montré par l'image `secret-de-signature`. Il en est retiré.
- La preuve du manuel (`scripts/verify-manual.sh`, contrôle 5) relit le manifeste. Elle nomme l'image et la forme, jamais
  la valeur. Sa contre-épreuve y pose un secret factice, composé à l'exécution.
- Origine : deux alertes du secret scanning de GitHub, le 2026-10-31. GitHub y voyait une clé Stripe ; c'est en
  réalité le secret d'un webhook du CRM, pointé sur un domaine réservé et détruit depuis. Rien n'est à révoquer.
- Aucun geste de déploiement : le manifeste n'est pas publié.

### Déployé en production, 2026-11-01 — migration 143 (`CRM-120`, décision 798) et verrous de `mcp/` renommés

Cellule Spark `crm`, révision `c7dd1e57` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`. **Vérifié, en
lecture seule** : registre à 143 lignes, plus aucune levée `P0002`, un refus « introuvable » réel en 404 au corps
inchangé ; `verifier.sh` 33/34. Les verrous renommés de `CRM-121` sont dans l'archive livrée ; l'image `mcp` les prendra
à sa prochaine reconstruction (contenu identique).

#### `CRM-120` — les refus « introuvable » rendent 404, et non 500

- **Migration `0143`** : vingt-huit fonctions lèvent leurs refus « introuvable » par `app.raise_http_error`. PostgREST
  les rend en **404**, et en 409 pour un envoi qui n'est plus reprogrammable. Le corps garde le code `P0002` et le
  message : la webapp classe comme avant. La supervision ne lit plus ces refus comme des pannes, et le connecteur MCP
  les traduit en refus nommés au lieu d'une erreur générique.

#### `CRM-121` — Dependabot surveille aussi les dépendances Python (outillage du dépôt)

- `.github/dependabot.yml` déclare npm à la racine et pip pour `mcp/` et `mail-sync/`. Les verrous de `mcp/` sont
  renommés `requirements.txt` et `requirements-dev.txt`, au contenu identique : l'image `mcp` installe les mêmes paquets.

### Déployé en production, 2026-11-01 — migration 142 (INC-326, décision 796)

Cellule Spark `crm`, révision `98a6a032` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`. **Vérifié, en
lecture seule** : registre à 142 lignes, déclencheur présent, aucune pièce qui diffère de son message ; `verifier.sh` 33/34.

#### INC-326 — une pièce jointe reçue porte l'affaire de son courrier

- **Migration `0142`** : une pièce inscrite sans affaire prend celle de son message, et les pièces existantes d'un
  courrier classé sont rattrapées. La relève classait le message avant d'en inscrire les pièces, qui naissaient sans
  affaire. Rien ne change à l'écran : le fil lit les pièces par leurs messages.

### Déployé en production, 2026-11-01 — MinIO, Kong, Caddy et Realtime (décisions 793 et 794)

Cellule Spark `crm`, révision `a2bf617c`. Kong, Caddy et Realtime recréés (contrat de déploiement §2.21, §2.22) ; MinIO
sur l'image dérivée (§2.18) après INC-329. **Vérifié, en lecture seule** : délai amont de Kong à 3 s, révisions
`crm-115` et `crm-001`, alias de Realtime résolu ; `minio` sain en `RELEASE.2026-10-23T20-06-51Z`, bucket recréé sans
erreur, un objet existant relu à l'identique ; `verifier.sh` 33/34. **Non constaté** : le temps réel à travers Kong, une
journée sans `502`, une pièce jointe téléchargée depuis l'application.

#### INC-329 — une image MinIO dérivée pour la cellule de production

- La cellule emploie une image MinIO dérivée de celle de Chainguard (`p2enjoy/minio-spark`), dont le compte `nonroot`
  est renuméroté dans la plage d'identifiants qu'elle sait représenter ; `scripts/spark/livrer.sh` la construit et la
  transfère, comme celle de Realtime. Sans changement en développement.

### Déployé en production, 2026-11-01 — migrations 106 à 141, la webapp de `main`, les images `mcp` et `mail-sync`, le manuel

Cellule Spark `crm`, révision `6e7d6266` puis `6d94d829` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`
sur l'instantané de VM du 2026-10-31 au matin, la production relue inchangée avant la fenêtre (décisions 786 et 792) ; les
migrations **106 à 141** appliquées par le runner ; les images `mcp` et `mail-sync` reconstruites, saines ; `functions`
redémarré ; le manuel publié par `scripts/manuel/publier.sh --spark` (518 fichiers, rejoué sans retrait) une fois INC-327
corrigé. **Vérifié, en lecture seule** : registre à 141 lignes ; rattachements complets ; colonnes de la 134 retirées ;
jobs du digest et des webhooks présents ; la fonction `webhooks` refuse sans secret (`401`) ; bucket `manual` privé à
518 objets ; boucle d'extraction démarrée sans erreur ; `verifier.sh` 33/34 (le compteur de redémarrage antérieur de
`kong` et `rest`). **Non constaté** : les écrans par le responsable, un assistant connecté, un webhook réellement remis,
le digest du matin. **Non livré** : les gestes d'infrastructure des §2.18, §2.21 et §2.22 du contrat de déploiement
(MinIO, Kong, Caddy, Realtime), qui attendent leur instruction. *Les entrées marquées « développement seulement » ou
« documentation » ne changent rien en production ; elles sont déplacées avec le reste, comme le veut la règle du
changelog.*

#### INC-327 — la publication du manuel s'exécute dans la cellule de production

- `scripts/manuel/publier.sh --spark` lit ses réponses JSON avec `python3`, et non plus avec `jq`, que la cellule n'a pas ;
  il prend le port et la clé de service dans la fusion des fichiers injectés. `scripts/verify-spark.sh` §9 le prouve
  dans une cellule simulée.

#### INC-323 — les imports et les exports CSV nommés au journal d'audit

- Le journal d'audit nomme l'import de contacts et d'affaires et l'export CSV du carnet et de la vue liste, avec leurs
  comptes ; le filtre « Famille » gagne « Imports ».

#### `CRM-074` — aperçu des pièces jointes et extraction de texte (T1 à T4)

- **Le texte extrait des pièces jointes, en base** (T1, migration `0141`) : chaque pièce saine d'un PDF, d'un fichier Word,
  Excel ou OpenDocument est marquée « à extraire » — les pièces déjà reçues comprises ; l'extraction elle-même et son
  affichage arrivent avec les tranches suivantes. Le texte se lit sous les mêmes droits que la pièce ; seule la clé de
  service l'écrit.
- **L'extraction** (T2, service `mail-sync`) : toutes les trente secondes, le service lit le texte des pièces à extraire —
  PDF par `pypdf`, Word, Excel et OpenDocument par la bibliothèque standard —, dans un processus séparé limité en temps et
  en mémoire ; un document numérisé est reconnu « sans texte lisible », un fichier qui n'est pas ce qu'il annonce « non
  reconnu ». Aucun service externe, aucune variable nouvelle ; l'image `mail-sync` est à reconstruire.
- **L'aperçu** (T3) : dans l'inbox et dans l'historique d'une affaire, chaque pièce montre sa taille ; une image, un PDF ou un
  fichier Office sain porte « Aperçu », qui ouvre sous la pièce l'image, le PDF dans le lecteur du navigateur, et le texte
  extrait avec « Copier le texte » — un document numérisé le dit. Le jeu de démonstration reçoit un courrier à cinq pièces.
  Manuel, chapitre 12 (et chapitre 33 pour le connecteur).
- **Le connecteur MCP lit les pièces jointes** (T4, famille « Messagerie », action « Consulter », aucune case nouvelle) :
  la lecture d'un message et celle du fil d'une affaire listent désormais les pièces (nom, type, taille, statut), et le
  nouvel outil `crm_mail_attachment_get` rend une pièce saine elle-même, jusqu'à 25 Mo — une image comme image, tout autre
  fichier en binaire —, pour que l'assistant la lise à sa façon. L'envoi d'une pièce par le connecteur reste exclu.
  L'image `mcp` est à reconstruire.

#### `CRM-073` — webhooks sortants signés (T1 à T3)

- **Migration `0139`, les webhooks en base** (T1) : les webhooks d'un espace, réservés à son administrateur, et leurs
  remises ; neuf événements d'affaires et de contacts, un filtre facultatif par channel ; le secret de signature rangé dans
  Vault et rendu une seule fois ; les remises inscrites dans la transaction du changement, prises et closes par la clé de
  service, renvoyables ; purge quotidienne des remises closes de plus de 30 jours ; la configuration au journal. Rien de
  visible tant que la remise (T2) et l'écran (T3) ne sont pas livrés.
- **La remise** (T2) : la fonction edge `webhooks` remet chaque événement dans la minute, signé en HMAC-SHA256 horodaté
  (`X-P2Enjoy-Signature`), refuse toute adresse interne, réessaie à 1 min, 5 min, 30 min et 2 h ; migration `0140`, la
  tâche `pg_cron` qui la réveille par `pg_net` avec un secret d'appel rangé dans Vault ; aucune variable d'environnement
  nouvelle. En développement, le récepteur local `webhook-sink` reçoit les remises en HTTPS.
- **Réglages ▸ Webhooks** (T3), réservé aux administrateurs : la liste des webhooks de l'espace (hôte seul, événements,
  channel, état, dernière remise), « Nouveau webhook » (adresse https, channel facultatif — les événements de contact
  s'éteignent sous un channel —, événements, « Actif »), le secret de signature montré une seule fois avec « Copier le
  secret », « Régénérer le secret » et « Supprimer » confirmés, l'historique des 50 dernières remises avec le corps envoyé et
  « Renvoyer ». Le journal d'audit nomme les gestes sur un webhook. Le jeu de démonstration porte trois webhooks, dont les
  remises passent par la vraie chaîne. Manuel, chapitre 34 « Les webhooks : prévenir vos autres outils », illustré.

#### `CRM-071` — vues sauvegardées, import et export CSV (T1 à T6)

- **Migration `0135`, les vues sauvegardées en base** (T1) : une vue de la vue liste d'un channel, privée ou publiée pour
  l'espace par un administrateur ; ses filtres limités aux six clés de l'écran ; la propriétaire et l'espace posés par la
  base.
- **Les vues sauvegardées à l'écran** (T2) : dans la vue liste d'un channel, la liste « Vue » (« Mes vues », « Vues de
  l'espace ») applique ses filtres ; l'adresse porte la vue choisie ; « Filtres modifiés depuis la vue » et « Mettre à
  jour la vue » ; « Enregistrer la vue », avec « Publier pour tout l'espace » pour un administrateur ; « Modifier » et
  « Supprimer la vue ». Une vue de l'espace se modifie par ses administrateurs. Le jeu de démonstration porte une vue de
  Driss et une vue de l'espace. Manuel 9.11.
- **Les vues dans le connecteur MCP** (T3) : `crm_view_list` lit les vues d'un channel, filtres en clair ;
  `crm_card_list` gagne `view`, qui applique les filtres et le tri d'une vue comme l'écran. Aucune écriture de vue. Image
  `mcp` à redéployer.
- **Migration `0136`, l'export CSV** (T4) : « Exporter en CSV » au bout de la barre de la vue liste — toutes les affaires
  que les filtres retiennent, dans l'ordre de la liste — et à côté de « Nouveau contact » dans le carnet. UTF-8 avec BOM,
  point-virgule, apostrophe devant une cellule à risque de formule ; 5 000 lignes au plus ; chaque export est inscrit au
  journal d'audit. Manuel 9.11 et 10.
- **Migration `0137`, l'import du carnet** (T5) : « Importer un fichier », après « Exporter en CSV » dans le carnet — un
  fichier CSV lu dans le navigateur (1 000 lignes, 2 Mo), ses colonnes associées d'après leurs en-têtes, une vérification
  qui juge chaque ligne sans rien écrire, puis l'import des lignes valides et un rapport téléchargeable. Doublons d'email
  ignorés, organisations retrouvées par leur domaine ou leur nom, ou créées, chaque import inscrit au journal d'audit (famille `import`).
  Le seed importe un fichier de salon par la même fonction. Manuel 10.
- **Migration `0138`, l'import des affaires** (T6) : « Importer un fichier » après « Exporter en CSV » dans la vue liste
  d'un channel — le même panneau en trois étapes, les en-têtes de l'export reconnus pour qu'un export retouché se
  réimporte. Chaque affaire est créée directement à l'étape nommée, avec son responsable (par email ou par nom), son
  montant, sa devise, sa probabilité, sa prochaine action et son contact ; une affaire du même titre dans le channel est
  ignorée. Le fil de l'affaire dit « Affaire créée par import » ; chaque import est inscrit au journal d'audit. Manuel 9.11.

#### `CRM-069` — les étiquettes et le digest quotidien

- **Le CRM n'ingère plus ses propres courriels** (T6, INC-321, décision 780) : le digest porte l'en-tête
  `Auto-Submitted: auto-generated`, et la relève d'une boîte synchronisée écarte un courriel automatique de l'identité de
  service de l'espace — le digest n'apparaît plus dans l'Inbox ni dans la recherche. Image `mail-sync` à reconstruire.
  Manuel 5.6.

*En développement seulement. La migration `0132` attend la prochaine fenêtre de production.*

- **Migration `0132`** (T1) : le catalogue d'étiquettes d'un espace, tenu par ses administrateurs (un nom, une couleur de
  la palette des tracks, archivable), et les étiquettes posées sur une affaire par qui peut l'écrire. Une étiquette
  archivée n'est plus posée. Le fil de l'affaire trace la pose et le retrait.
- **Les écrans des étiquettes** (T2) : **Réglages ▸ Étiquettes**, réservé aux administrateurs (nom, couleur parmi cinq,
  modifier, archiver, afficher les archivées). Sur la fiche, les pastilles sous le titre et le bouton « Étiquettes », dont
  chaque case pose ou retire une étiquette. Sur le tableau, trois pastilles au plus par carte, puis « +n ». Dans la vue
  liste, une colonne « Étiquettes » et un filtre « Étiquette » gardé dans l'adresse. Le fil dit « Étiquette posée » et
  « Étiquette retirée ». Le jeu de démonstration porte quatre étiquettes, dont une archivée.
- **Étiquettes dans le connecteur MCP** (T3) : une affaire lue dit ses étiquettes, la liste se filtre par étiquette, et
  `crm_card_label_set` pose ou retire des étiquettes par leur nom (famille « Affaires »).
- **Migration `0133`, le récapitulatif quotidien** (T4) : chaque matin vers 7 h, un email à chaque membre qui l'a demandé,
  avec ses actions en retard ou dues, ses mentions non lues et ses affaires figées, par l'identité de service de
  l'espace. Rien ne part les jours où il n'y a rien. L'adresse est celle que le SSO a vérifiée à la dernière connexion
  (décision 773) ; elle devient visible des membres de l'espace. `mail-sync` reçoit `SITE_URL` pour les liens.
- **Le consentement** (T5) : Réglages ▸ Notifications gagne « Par email », avec la case « Recevoir chaque matin le
  récapitulatif de {espace} », décochée par défaut.
- **Corrigé avant livraison** : une case du panneau « Étiquettes » ne se désactive plus pendant l'enregistrement (elle
  perdait le focus, et Échap ne refermait plus le panneau) ; le fil de la fiche raconte aussitôt une étiquette posée ou
  retirée.
- **Manuel** : 5.4, 5.6 et 5.7 décrivent le récapitulatif du matin (contenu, expéditeur, adresse, un espace à la fois) au
  lieu d'en nier l'existence ; 33.5 dit les étiquettes lues, filtrées, posées et retirées par l'assistant.

#### `CRM-119` — preuves croisées des droits fins (décision 757)

*Aucun changement du produit : des preuves seulement, rien à livrer.*

- **Un droit fin posé dans « Réglages ▸ Membres » est prouvé jusqu'à l'écran du membre** : « Aucun accès » lui cache la
  fiche et l'onglet du channel, « Lecture » éteint « Nouvelle affaire » avec son motif, « Hérité » lui rend l'écriture,
  sans reconnexion ; la base refuse la requête directe.
- **Le connecteur MCP respecte les droits fins**, prouvé contre la vraie pile : un droit qui rouvre l'écriture à une
  lectrice, un droit qui restreint un business developer en lecture, un droit posé pendant une session ouverte, appliqué
  dès l'appel suivant, l'administrateur jamais restreint, la recherche.
- INC-319 consigne une dépendance d'ordre, antérieure, entre deux fichiers d'intégration du connecteur.

#### `CRM-118` T1.b et T2.a à T2.e — les gestes d'écran des workflows, et la famille `workflows` du connecteur (décisions 752, 754, 756, 758 et 760)

*En développement seulement. Les migrations `0129` et `0130` attendent la prochaine fenêtre de production.*

- **Migration `0129`** : la matrice du connecteur MCP accepte une dixième famille, « Workflows », juste après
  « Structure ». Rien d'autre ne change en base.
- **Connecteur MCP, famille « Workflows »** : un assistant peut lister les workflows d'un espace, créer un workflow ou
  le workflow de départ, ajouter une étape, régler ses valeurs propres, la désigner initiale, changer l'ordre des
  étapes, déclarer un déplacement et le régler, retirer une étape ou un déplacement — comme l'éditeur de workflows, et
  pour les seuls administrateurs de l'espace. Ces retraits sont définitifs, comme dans l'éditeur.
- **Connecteur MCP, le formulaire d'un workflow (T2.b)** : un assistant peut lire le formulaire d'un workflow et la
  visibilité de chaque question à chaque étape, mesurer combien d'affaires une exigence toucherait, ajouter, modifier,
  réordonner et archiver une question, régler sa visibilité à une étape, et exiger une question pour un déplacement —
  comme l'éditeur, et pour les seuls administrateurs. Ni la clé ni le type d'une question ne changent.
- **Connecteur MCP, les versions d'un workflow (T2.c)** : un assistant peut lister les versions d'un workflow, comparer
  deux versions ou une copie avec sa source, publier une version, et restaurer une version après avoir montré le plan de
  ce qu'elle ferait des affaires — comme le bloc « Versions » de l'éditeur, et pour les seuls administrateurs.
- **Connecteur MCP, le catalogue de nœuds (T2.d)** : un assistant peut lister, créer, modifier, réordonner et archiver
  les nœuds dont les étapes sont faites — comme l'écran du catalogue, et pour les seuls administrateurs. La clé d'un
  nœud ne change jamais ; un nœud occupé par des affaires actives ne s'archive pas.
- **Connecteur MCP, les checklists d'une étape (T2.b, après l'éditeur de `CRM-068`)** : un assistant peut ajouter un
  point de checklist à une étape, le renommer, le réordonner, l'exiger pour un déplacement — un point de l'étape de
  départ — ou ne plus l'exiger, et l'archiver, comme le bloc « Checklists des étapes » de l'éditeur. Le désarchiver reste
  un geste de l'écran.
- **Connecteur MCP, l'en-tête d'un workflow et le workflow d'un channel (T2.e)** : un assistant peut renommer un workflow
  et le désigner par défaut, l'archiver (refusé, en le disant, tant que des channels le suivent ou pour le défaut), le
  copier vers un track, et changer le workflow d'un channel — une destination par étape occupée, rien de deviné, et les
  réponses de formulaire perdues seulement après votre accord. Rétablir un workflow archivé reste un geste de l'écran.
- **Plateforme ▸ Connecteur MCP** : la matrice des droits gagne la ligne « Workflows », après « Structure ».
- **Migration `0130` (T1.b)** : le workflow par défaut se désigne en une transaction (`set_default_workflow`,
  administrateur, workflow global seulement) ; la base refuse d'archiver un workflow qu'un channel emploie encore ou le
  workflow par défaut.
- **Éditeur de workflows, l'en-tête du workflow ouvert (T1.b)** : son nom et ses pastilles (portée, « Par défaut »,
  « Archivé »), et cinq commandes — **Renommer**, **Définir par défaut**, **Copier vers un track**, **Archiver** (avec
  confirmation ; refusé, en le disant, pour un workflow qu'emploient des channels ou pour le défaut) et **Rétablir**. La
  liste gagne la case **Afficher les archivés**.
- **Arborescence, « Changer de workflow » (T1.b)** : sur la ligne d'un channel, un panneau choisit le nouveau workflow et,
  pour chaque étape occupée, la destination de ses affaires — rien n'est choisi d'office. Les réponses de formulaire qui
  seraient perdues sont comptées, et ne le sont qu'avec votre accord explicite. Le formulaire de modification d'un
  channel qui porte des affaires renvoie désormais à cette commande.

#### `CRM-068` — les checklists et les modèles d'une affaire (T1 à T5, à livrer)

- **Base** — migration `0125` : les points d'une étape (`workflow_step_checklist_items`, écrits par l'administrateur), les
  points d'une affaire (`card_checklist_items`, libres ou ajoutés par la base à l'entrée d'un rattachement dans une
  étape), les points exigés par une transition ; l'heure et l'auteur d'un cochage posés par la base, le fil le trace
  (`checklist_checked`, `checklist_unchecked`). Migration `0128` : `move_card` refuse `checklist_incomplete` en nommant
  les points manquants.
- **Fiche** — le bloc « Checklist », après le formulaire : points de l'étape courante (avec « Exigé pour passer à … »),
  des étapes traversées, points libres ; cocher, décocher, ajouter et retirer un point libre ; le compte « 2 sur 3 ».
- **Board** — la carte porte le compte « n/m » des points de son étape, relu après un déplacement ; le bandeau d'un refus
  nomme les points à cocher.
- **Fil** — « Point de checklist coché » et « … décoché », famille « Champs ».
- **Seed** (`docs/SPEC-seed.md` §28, décision 755) — trois points d'étape sur le workflow par défaut, sans exigence ; un
  channel « Checklists » (track Studio web) servi par un workflow de démonstration et son exigence, trois affaires dont une
  bloquée.
- **Éditeur de workflows** (T3b, décision 759) — un bloc « Checklists des étapes » : ajouter, réordonner, renommer,
  archiver les points de chaque étape ; dans le bloc des exigences, les points exigés par chaque transition (« Exiger un
  point », borné à l'étape de départ ; « Ne plus exiger »). Le bandeau de refus du board mène à la fiche par « Cocher ces
  points », le premier point exigé non coché prenant le focus.
- **Modèles d'affaires, la base** (T4a) — migration `0131` : la table `card_templates` (écriture administrateur, lecture
  membre ; valeurs validées par la règle d'une valeur d'affaire), `creer_affaire` applique un modèle choisi, et
  `save_card_as_template` enregistre une affaire comme modèle.
- **Modèles d'affaires, les écrans** (T4b1, décision 765) — **Réglages ▸ Modèles d'affaires**, réservé aux
  administrateurs : les modèles rangés par workflow, « Nouveau modèle » (nom, titre proposé, description, montant,
  devise, points), « Modifier », « Archiver » / « Désarchiver », « Afficher les archivés ». **« Nouvelle affaire »** gagne
  une liste « Modèle » quand le workflow du channel en a un : le titre proposé remplit un titre vide, et l'affaire naît
  avec le modèle. **« Enregistrer comme modèle »** sur la fiche d'une affaire, après « Mettre en sommeil ». Le motif de
  l'index des réglages nomme les trois entrées réservées.
- **Seed** (`docs/SPEC-seed.md` §29) — trois modèles : « Audit flash » sur le workflow par défaut, « Parcours data »
  enregistré depuis l'affaire de Rennes, un modèle archivé.
- **Correction** — l'arrivée par « Cocher ces points » attend que les droits de la fiche soient lus : sous charge, la
  case n'était pas encore active et ne prenait pas le focus.
- **Les réponses d'un modèle** (T4b2, décision 766) — la fiche d'un modèle montre les questions du workflow, chacune avec
  son contrôle, enregistrées avec le modèle ; une question vide reste sans réponse ; les questions qui désignent une
  personne ou un fichier, et celles qui sont archivées, gardent la réponse reprise d'une affaire ; une réponse mal formée
  est refusée sous les champs.
- **Connecteur MCP** (T5, décision 767) — deux outils dans la famille « Affaires » : lire la checklist d'une affaire
  (`crm_card_checklist_list`, « Consulter ») et cocher ou décocher un point (`crm_card_checklist_set`, « Modifier »). La
  fiche et le fil le disent au nom de la personne. Aucun ajout, renommage ni retrait de point par l'assistant. Image `mcp`
  à reconstruire.
- **Manuel** — la checklist de la fiche (9.9), le modèle dans « Nouvelle affaire » (9.10), les checklists de l'éditeur
  (18.10), les modèles d'affaires (18.15) et les deux outils du connecteur ; l'aide de Réglages ▸ Modèles d'affaires
  mène à sa section. Les outils de l'éditeur des checklists sont livrés par `CRM-118`.

#### `CRM-117` — le manuel joignable depuis la webapp

- **Une icône « Aide » dans l'en-tête**, à côté de la cloche : un panneau mène au chapitre qui décrit l'écran courant, et au
  sommaire du manuel. Les pages `/aide` et `/aide/<chapitre>` lisent le manuel, réservé aux personnes connectées.
- **Migrations `0126` et `0127`** : le bucket privé `manual` et sa politique de lecture. Le seed publie le manuel.
- **Le fil d'Ariane** : un ancêtre au nom court, comme « Aide », n'est plus écarté du titre qui le suit.
- **Le manuel est rangé par sujet**, en trente-quatre chapitres numérotés simplement, et ses renvois sont des liens.
- **Le manuel est réécrit pour ses lecteurs**, et **illustré** : chaque bouton, champ ou fenêtre qu'il cite a son image,
  au plus près du texte.
- **479 images sur les 34 chapitres**, prises dans un navigateur en français (« Choisir un fichier », « jj/mm/aaaa ») sur
  la pile et le seed. Publication : 514 fichiers dans le bucket `manual`, rejouable sans effet.
- **Prête à livrer** (`[P]`) : avec le lot 0106 à 0140, par la session de livraison (`docs/PROD_MIGRATIONS.md` §3).

#### `CRM-077` onzième tranche — débloquer l'effacement d'un track

- **Un track dont un budget porte la dépense d'une affaire d'un autre track n'est pas effacé** : le produit ne détruit
  pas cette dépense. La corbeille le dit (« Bloqué ») et propose aux administrateurs **« Réaffecter les dépenses »** :
  pour chaque dépense, un budget ouvert d'un autre track, de la même devise. Une dépense sur un budget clôturé se
  réaffecte après sa réouverture, proposée sur place.
- **Migration `0123`** ; aucune donnée existante ne change.

#### `CRM-077` dixième tranche — la corbeille se vide seule au bout de 30 jours

- **Un objet reste 30 jours dans la corbeille, puis il est effacé définitivement**, chaque nuit, avec ce qu'il contient.
  Chaque effacement est inscrit au journal d'audit, avec ce qu'il a emporté. **Le temps saisi n'est pas perdu** : avant
  d'effacer une affaire, ses saisies de temps passent sur son channel ; celles d'un channel, sur son track.
- **L'écran « Corbeille » le dit** : une phrase en tête rappelle la règle, et une colonne **« Effacement »** donne la date
  à partir de laquelle chaque objet sera effacé. Aucun effacement manuel n'est offert.
- **Un membre qui n'administre pas l'espace ne voit dans la corbeille que ce qu'il y a lui-même mis**, et l'écran le lui
  dit. C'est une règle du serveur : une affaire qu'un autre a retirée lui est introuvable.
- **La date de mise à la corbeille est celle du serveur**, au moment du geste.
- **Migration `0120`** ; la première nuit qui suit sa livraison, ce qui est en corbeille depuis plus de 30 jours est
  effacé (`docs/PROD_MIGRATIONS.md`).

#### `CRM-072` T3 — exporter et anonymiser un contact (RGPD)

- **Sur la fiche d'un contact, une zone « Données personnelles (RGPD) »**, réservée aux administrateurs de l'espace :
  **exporter** toutes les données de la personne dans un fichier JSON téléchargé (fiche, organisation, affaires et
  rôles, activités, messages où son adresse paraît, champs qui la désignent), et l'**anonymiser** après avoir retapé
  son nom. Le nom, l'email, le téléphone et la fonction sont effacés ; les affaires gardent le contact, anonyme ; les
  messages ne sont pas modifiés.
- **Un contact anonymisé ne se modifie plus**, et la fiche le dit (« Anonymisé le … ») ; il reste supprimable. Les deux
  gestes sont inscrits au journal d'audit, **sans le nom de la personne**.
- **Migration `0118`** ; le seed démontre un contact exporté puis anonymisé, « Régis Anonyme ».

#### `CRM-116` — une couleur pour les channels, et un sélecteur de couleur lisible

- **La couleur d'un track ou d'un channel se choisit parmi cinq options nommées**, chacune avec sa pastille — Bleu, Vert,
  Jaune, Rouge, Gris —, à la place d'une liste de noms techniques (`brand`, `success`…). Un même groupe de boutons radio
  sert le formulaire de track et celui de channel, au clavier par `Tab` et les flèches ; il reprend le choix de couleur
  du canevas d'objectifs.
- **Les channels ont désormais leur propre couleur**, Gris par défaut, choisie à la création — depuis Réglages ▸
  Arborescence comme depuis « Nouveau channel » de la barre d'onglets, aller-retour vers l'éditeur de workflows compris —
  et en modification. Elle s'affiche en **pastille** devant le nom de l'onglet et en **pilule** dans l'arborescence.
- **Migration `0116`** : la colonne `channels.color` et son privilège de mise à jour ; les channels existants prennent
  Gris. **Le seed** colore cinq channels et en laisse au défaut. Pas de connecteur MCP (décision 729).

#### `CRM-072` T2 — l'écran « Journal d'audit »

- **« Réglages ▸ Journal d'audit »**, après « Membres » : les gestes sensibles de l'espace, les plus récents en tête, en
  tableau — date, acteur, geste en phrase, détail de ce qui a changé. Un contact y est nommé par le carnet, au moment de
  l'affichage ; le journal ne garde jamais son nom.
- **Filtres** par famille, par acteur et par période, inscrits dans l'adresse ; **« Entrées plus anciennes »** pour
  remonter le temps, cinquante entrées à la fois.
- **Réservé aux administrateurs** : pour un autre membre, l'entrée de l'index est grisée avec son motif, et l'adresse
  rend « Réservé aux administrateurs ». Le journal de la plateforme apprend le geste « Journaux purgés ».
- Aucune migration : l'écran lit la table de la migration `0115`.

#### `CRM-072` T1 — le journal d'audit en base

- **Les gestes sensibles d'un espace sont journalisés par la base elle-même** : appartenances, invitations et accès aux
  tracks et channels ; configuration (espace, tracks, channels, workflows et leurs publications, étapes, transitions,
  catalogue, champs, comptes et identités de messagerie) ; corbeille, restaurations, destructions et suppressions ;
  connexions. Un geste fait à l'écran, par l'API ou par le connecteur MCP est journalisé de la même façon, avec son
  auteur.
- **Lecture réservée aux administrateurs de l'espace** ; personne n'écrit le journal, clé de service comprise, et
  **personne ne le modifie ni ne le supprime**, propriétaire de la base compris. Le journal de la plateforme et celui du
  connecteur suivent la même règle.
- **Conservé un an**, puis effacé chaque nuit ; l'effacement est lui-même journalisé.
- **Migration `0115`** ; la preuve de refus n° 8 est désormais entière. L'écran du journal et le volet RGPD des contacts
  suivent (T2, T3).

#### `CRM-066` tranche 4 — les deux scores de santé d'une affaire

- **Deux notes sur 100**, calculées à chaque lecture : la **dynamique** (100 moins des pénalités affichées une à une —
  étape figée, prochaine action en retard ou absente, contact trop ancien) dit quoi faire ; la **santé commerciale**
  (moyenne pondérée de la probabilité, de la fraîcheur du contact, de la ponctualité de l'action et de l'ancienneté dans
  l'étape) dit les chances de gagner. Paliers communs : sain dès 70, à surveiller de 40 à 69, en danger sous 40, écrits en
  toutes lettres et teintés aux couleurs de la charte.
- **Sur la carte du board**, deux pastilles ; **sur la fiche**, le bloc « Santé de l'affaire » et leur détail. Une affaire
  gagnée, perdue, archivée ou à la corbeille n'a pas de score.
- **Le connecteur MCP** rend les deux scores dans `crm_card_get` et `crm_card_list` (décision 708).
- **Migration `0113`** : deux colonnes calculées `SECURITY INVOKER`, aucune donnée écrite. **Le seed** démontre les trois
  paliers des deux scores et le vérifie.

#### `CRM-058` tranche 2 — copie cachée et pièces jointes à l'envoi

- **« Ajouter Cci »** dans le formulaire d'envoi, depuis l'affaire comme depuis l'inbox : la copie cachée est remise par
  l'enveloppe, aucun en-tête ne la révèle aux destinataires ; elle reste lisible dans l'affaire (« Cci : … »).
- **« Joindre des fichiers »** : chaque fichier est déposé aussitôt dans un espace privé, avec sa taille et un bouton pour
  le retirer ; **10 fichiers et 10 Mo** au plus, le bouton d'envoi s'éteint avec son motif au-delà ; un nom accentué est
  simplifié. Les fichiers envoyés restent dans l'affaire comme ceux d'un message reçu ; quand l'antivirus est en place,
  un fichier infecté empêche le message de partir.
- **Le connecteur MCP** gagne `bcc` dans `crm_mail_send` ; aucune pièce jointe par le connecteur (décision 708).
- **Migrations `0106` et `0107`** : la copie cachée en file et en archive, le bucket privé `mail-outbound-attachments` et ses
  trois politiques, `queue_outbound_email` avec `p_bcc` et `p_attachments` (taille et type relus dans le stockage, trois
  refus de plus). **`mail-sync`** joint les pièces, archive avant d'envoyer, efface les dépôts abandonnés après 24 heures.
- **Le seed** fait partir un message réel avec copie cachée et pièce jointe depuis « Refonte du monitoring — Vertuo ».

- **`CRM-111` T3 — rattacher et retirer** (migration `0148`) : une affaire peut être rattachée à plusieurs channels, un
  par channel. `attach_card` la rattache à l'étape initiale (ou désarchive son rattachement au channel), `detach_card`
  retire un rattachement — réservé à l'administrateur, jamais le dernier, la perte des réponses du formulaire consentie.
  Le fil dit « rattachée » et « retirée ». Une affaire rattachée hors d'un track purgé survit à la purge (décision 802).
  **Aucun écran ne les emploie encore** (T7), ni le connecteur (T9).
- **`CRM-111` T2.4.5 — le retrait : l'affaire ne porte plus son channel, son étape ni ses montants** (migration `0134`,
  décisions 768 et 770). Les treize colonnes de rattachement quittent `cards`, avec les deux miroirs : le rattachement est
  désormais le seul endroit où vivent le channel, le workflow, l'étape, le rang, le responsable, le montant, la
  probabilité, la prochaine action, l'ancienneté, le sommeil et l'archivage. Une affaire naît par « Nouvelle affaire »
  (`creer_affaire`) avec son premier rattachement, et la base refuse une affaire sans rattachement ; l'événement
  « Affaire créée » naît avec ce rattachement. Les scores de santé, la purge de la corbeille et la dépense bloquante d'un
  track se calculent sur les rattachements. **Aucun changement visible.** À livrer avec la webapp, l'image `mcp` et
  l'image `mail-sync` de `main`, après une sauvegarde.
- **`CRM-111` T2.4.3 — le seed lit et met à jour les rattachements** (migration `0124`) : la clé de service peut écrire `card_placements` pour le seed (décision 746) ; sommeil, ancienneté, échéances, workflow et channel du jeu de démonstration se lisent et se réarment sur le rattachement. Aucun changement visible.
- **`CRM-111` T2.4.2 — le connecteur MCP et `mail-sync` lisent les rattachements** : la liste, « Ma journée », la fiche, le fil, les outils d'écriture, le compte d'un channel et la fiche contact du connecteur, ainsi que le classement des dossiers IMAP, lisent `card_placements`. Aucun changement de contrat ; le service `mcp` et `mail-sync` sont à redéployer avec la tranche.
- **`CRM-111` T2.4.1 — la webapp lit les rattachements** : le board, la vue liste, la fiche, Ma journée, l'inbox, la saisie de temps, les contacts, les notifications, la recherche, les coûts, les recettes, la rentabilité, les affaires figées et la corbeille lisent `card_placements` au lieu des colonnes de rattachement de `cards`. Aucun changement visible ; les affaires figées s'apparient désormais par rattachement (affaire et channel).
- **`CRM-111` T2.3.7 — changer le workflow d'un channel, ou restaurer une version, remappe les rattachements** (migration `0122`). Aucun changement visible ; le geste d'administration rend désormais les rattachements remappés.
- **`CRM-111` T2.3.6 — les réponses du formulaire appartiennent au rattachement** (migration `0121`). La fiche et le connecteur MCP enregistrent les réponses sur le rattachement de l'affaire ; une affaire pourra porter des réponses différentes dans chacun de ses channels, et chacune se lit selon les droits sur son channel.
- **`CRM-111` T2.3.5 — une cadence de relance s'arme sur un rattachement** (migration `0119`). Depuis la fiche, la relance s'arme sur le rattachement de l'affaire ; une affaire pourra porter une cadence par channel, et une cadence s'arrête quand son rattachement n'est plus figé.
- **`CRM-111` T2.3.4 — changer de channel un rattachement** (migration `0117`). Le connecteur MCP déplace le rattachement de l'affaire vers un autre channel ; les réponses perdues, quand le workflow change, sont celles de ce rattachement. Un refus nouveau, « déjà rattachée à ce channel », est prêt pour le jour où une affaire pourra appartenir à plusieurs channels.
- **`CRM-111` T2.3.3 — faire avancer un rattachement** (migration `0114`). Le board et le connecteur MCP font avancer le rattachement de l'affaire, dont les champs exigés se lisent sur ses propres valeurs. Rien de visible ne change.
- **`CRM-111` T2.3.2 — le responsable, le montant, la prochaine action et l'archivage appartiennent au rattachement** (migration `0112`). La fiche et le connecteur MCP les écrivent sur le rattachement de l'affaire ; le titre et la devise restent à elle. Rien de visible ne change.
- **`CRM-111` T2.3.1 — le sommeil appartient au rattachement** (migration `0111`). Mettre en sommeil et réveiller désignent le rattachement de l'affaire ; la fiche, le board et le connecteur MCP passent par lui. Rien de visible ne change.
- **`CRM-111` T2.3.0 — un rattachement s'écrit** (migration `0110`, décision 705). Le responsable, le montant, la probabilité, la prochaine action, la position et l'archivage s'écrivent désormais aussi sur le rattachement, par qui écrit son channel, et l'affaire suit ; la timeline d'un rattachement est tenue par sa propre table. Rien de visible ne change : c'est la fondation sur laquelle chaque geste passera au rattachement.
- **`CRM-111` T2.2 — les lectures passent aux rattachements** (migration `0109`, décision 705). Les valeurs de formulaire, les inscriptions aux cadences et les événements de déplacement, d'archivage, de sommeil ou de champ désignent désormais le rattachement qu'ils concernent ; les droits sur une affaire, les affaires figées, l'entonnoir, la recherche, la rentabilité, le temps valorisé et le classement du courrier se calculent sur les rattachements. Rien de visible ne change : mesuré, chaque lecture rend exactement ce qu'elle rendait.
- **`CRM-111` T2.1 — la table des rattachements** (migration `0108`, décision 705). Chaque affaire reçoit un rattachement, `card_placements`, qui reprend son channel, son étape, son responsable, son montant, sa prochaine action, son sommeil et son archivage ; un déclencheur le tient égal à l'affaire à chaque écriture. Rien de visible ne change : c'est la première des quatre étapes de la bascule vers plusieurs rattachements par affaire. La table se lit selon les droits du channel, et personne ne l'écrit directement.

### Déployé en production, 2026-10-26 — migrations 102 à 105, la webapp de `main` et l'image `mcp`

Cellule Spark `crm`, révision `8934079d` : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` après l'instantané
confirmé par le responsable (décisions 717 et 718), les migrations **102 à 105** appliquées par le runner (« 4 fichier(s)
appliqué(s) avec succès »), puis la reconstruction explicite de l'image `mcp`, saine. **Vérifié, en lecture seule** :
registre à 105 lignes ; `mail_message_reads` présente et vide ; `inbox_arborescence` rend `unread_count` ; la 104 ferme
`created_at` ; `verifier.sh` 33/34 — le compteur de redémarrage antérieur de `kong` et `rest`. **Non constaté** : l'écran
de l'inbox sur un vrai courrier, et un appel réel d'un assistant connecté. *Les entrées marquées « développement
seulement » ou « documentation » ne changent rien en production ; elles sont déplacées avec le reste, comme le veut la
règle du changelog.*

#### `CRM-057` tranche 2 — lu / non lu dans l'inbox

- **Chaque personne a son propre état de lecture** du courrier reçu. Une conversation non lue porte un trait bleu et un
  objet en gras ; l'ouvrir la marque lue tout entière. « Marquer comme non lu » dans l'en-tête du message et « Tout
  marquer comme lu » en tête de la liste complètent le geste. Le courrier envoyé n'est jamais non lu.
- **Les dossiers gardent leur total** et y ajoutent une pastille du nombre de non lus (décision 716).
- **Le connecteur MCP** rend l'état lu de la personne dans `crm_card_mail_list` et `crm_mail_get` ; le lire ne le marque
  pas, et aucun outil ne le change (décision 708).
- **Migration `0105`** : la table `mail_message_reads`, fermée à l'écriture directe ; `mark_messages_read` et
  `mark_message_unread` en sont les seules portes ; `inbox_arborescence` gagne `unread_count`. Les messages déjà reçus
  naissent non lus : aucune lecture n'est fabriquée.
- **Le seed** ouvre le fil « Demande de devis — refonte » pour le compte administrateur, par la vraie fonction, et rétablit
  cet état à chaque passage.

#### `CRM-115` T3 à T5 — une pile de développement par checkout (outillage, développement seulement)

- **`scripts/sessions.sh`** liste les piles de développement en cours sur le poste et libère un emplacement périmé ;
  **`scripts/lib/emplacement.sh`** attribue à chaque checkout un emplacement — nom de projet et quinze ports décalés
  de 100 — sans jamais en donner deux fois le même. Rien ne change pour une pile unique : l'emplacement 0 reproduit
  l'existant.
- **`./runDev.sh`** prend l'emplacement de son checkout et l'écrit dans `.env` (T4) : deux checkouts du même poste tiennent
  deux piles indépendantes, prouvées debout en même temps (T5). Une pile déjà en marche est reprise, jamais doublée.

#### `CRM-083` — le canevas d'objectifs a son chapitre au manuel

*Documentation et preuves seulement : rien ne change en production.*

- **Le manuel** décrit les tableaux d'objectifs et leur canevas (chapitre 3 *sexies*) : la liste et son administration,
  les blocs et leur remplissage saisi à la main, les flèches, la suppression, qui peut écrire.
- **« Lien perdu »** vaut pour un bloc dont le channel est à la corbeille ; après une destruction définitive, le bloc
  redevient libre (décision 709).

#### INC-309 — les harnais rouges de la série complète corrigés par famille (décision 704)

- `scripts/lib/entete.sh` : les contrôles de traçabilité lisent le bloc d'en-tête entier ; sept harnais.
- Compteurs constatés et mis à jour avec leur spécification (`corbeille`, `onboarding`, `session-sso`, `snooze`).
- Harnais alignés sur une règle qui avait changé : `armement-sequences` (`0085`), `card-costs` et `couts-ecrans`
  (`CRM-099`), `liste` (`CRM-105`, `CRM-092` T9), `board` (analyseur de routes), `rendu-modeles-emails`, `mail-infra`.
- `verify-plateforme.sh` dégrade et restaure le seul bloc de fonction visé, au lieu de rejouer `0089` (INC-304).
- `verify-scripts.sh` et `verify-mcp.sh` construisent derrière le proxy TLS (`BUILDX_BAKE_ENTITLEMENTS_FS`, `pip_ca`).
- `.env.example` documente chaque variable du connecteur MCP selon le contrat.
- `mail-sync` : `anyio==4.14.2` épinglé ; l'image se reconstruit à la prochaine livraison (`docs/PROD_MIGRATIONS.md` §2.23).

#### `CRM-115` T2 — plus aucun nom de conteneur en développement (décision 702)

*Outillage de développement : rien ne part en production.*

- Les harnais, les preuves Playwright, le seed et les modes d'emploi des suites pgTAP désignent un conteneur par son
  service Compose : `conteneur <service>` (`scripts/lib/conteneur.sh`, chargée aussi par `scripts/lib/env.sh`) et
  `conteneur()` (`e2e/conteneur.ts`). Le seed joint le connecteur par `http://mcp:8080`.
- `docker-compose.yml` et `docker-compose.dev.yml` ne nomment plus aucun conteneur : Compose les dérive du projet
  (`p2enjoy-crm-db-1`…). La production et la cellule gardent leurs noms, posés dans `docker-compose.prod.yml`, et
  prouvés identiques (décision 702, option A).
- Kong joint Realtime par l'alias réseau `realtime-dev.realtime` ; label `com.p2enjoy.kong-config-revision` à `crm-115`
  (décision 703 ; contrat de déploiement §2.22).
- `scripts/backup.sh` et `scripts/restore-drill.sh` : le service en développement, le nom de production à l'identique
  ailleurs (`conteneur_en_marche`, décision 703, option B).
- `scripts/verify-noms-conteneurs.sh` : la garde — aucun nom littéral hors exceptions nommées, noms de production
  inchangés, deux mutations dénoncées.

#### `CRM-001`, INC-299 — Kong et Caddy ne rendent plus de `502` sur une connexion que l'amont ferme (décision 696)

*Aucune migration, aucune fonction, aucun secret. Kong et Caddy sont recréés par le `up` ordinaire, la webapp est
reconstruite (`docs/PROD_MIGRATIONS.md` §2.21).*

- Kong gardait 60 s une connexion vers PostgREST, qui la ferme entre 30 et 60 s : une requête écrite à l'instant de la
  fermeture rendait `502` (`upstream prematurely closed connection`), sur des écrans sans rapport. Reproduit : 11 `502`
  sur 96 requêtes envoyées à cet instant.
- Kong (`KONG_UPSTREAM_KEEPALIVE_IDLE_TIMEOUT: 3`) et Caddy (`keepalive 3s`, label `crm-001`) ferment désormais une
  connexion amont inactive après 3 s, avant le plus court délai d'amont mesuré (5 s) — `docs/DAT.md` §3.5 bis.
- `scripts/verify-stack.sh` section 6 : délais lus dans le dépôt et dans Kong, chaque amont sondé, connexions de Kong et
  d'un Caddy jetable relues — 64 vérifications.
- **Seconde cause (décision 700)** : PostgREST répond à un `HEAD` sans longueur puis ferme la connexion sans
  l'annoncer, et Kong la remettait au pool — 15 erreurs par minute sous des `HEAD`, aucune sous des `GET`. La webapp
  compte désormais par `GET … limit=0` (`webapp/src/lib/compter.ts`, dix comptes : cloche, guide de démarrage,
  corbeille, état de la messagerie, clôture d'un budget). Garde unitaire contre tout `head: true` ; E2E
  `comptes-sans-head.spec.ts`. **La webapp est donc à reconstruire** avec cette livraison.

#### `CRM-044`, INC-301 — le fil d'activité nomme l'étape franchie comme le board (décision 693)

*Webapp seulement : aucune migration, aucune fonction, aucune variable. À livrer par reconstruction de la webapp.*

- *Étape franchie* nomme chaque étape par sa surcharge quand elle est posée, sinon par son nœud — la règle du board, de
  la fiche et d'Affaires figées. Un franchissement vers l'étape « Réalisation en cours » du seed se lisait
  « Signature → Réalisation ».
- `lireEtapesWorkflow` lit `label_override` et résout par `libelleEtape`. Unitaires rouges avant la correction ;
  preuve sur session réelle `e2e/ui/timeline-etape-surchargee.spec.ts`, qui fait naître puis supprime sa propre affaire
  d'essai ; `docs/manual.md` §4.10.

#### `CRM-084` — le manuel décrit l'administration des budgets d'un track, et une preuve le lie à l'écran

*Documentation et preuves seulement : aucun changement de l'application, rien à livrer en production.*

- `docs/manual.md` §5.4 *bis* : le tableau des budgets d'un track, la création et ses champs (enveloppe et seuil
  facultatifs, ce que veut dire le vide), la modification, le réordonnancement, la clôture qui compte les dépenses sans
  coût réel sans l'empêcher, la réouverture, ce que voit un membre non administrateur, et les messages de refus. Le
  §5.6 ne dit plus que ce chapitre manque ; il nomme les absences voulues (devises, occurrences automatiques, alertes,
  export).
- `e2e/ui/budgets.spec.ts` : trois scénarios exigent chaque libellé cité par le chapitre **à la fois** dans le manuel et
  à l'écran réel ; une phrase changée d'un seul côté rend la preuve rouge (deux mutations tuées).
- `scripts/verify-budgets.sh` : le contrôle du bouton de clôture suit la forme posée par `CRM-093`.

#### `CRM-037` — la fiche nomme l'étape comme le board, et le formulaire est prouvé à chacune des sept étapes (décision 690)

*Livré en développement ; la livraison en production (reconstruction de la webapp) attend l'instruction du responsable.*

- Sur la fiche d'une affaire, « Étape courante » et la mention « Requis à l'étape … » nomment désormais l'étape par le
  nom que l'administration lui a donné dans le workflow, comme le board : « Réalisation en cours » et non plus
  « Réalisation ».
- Nouvelle preuve d'interface sur session réelle, `e2e/ui/formulaire-etapes.spec.ts`, et sept captures
  `docs/captures/CRM-037/formulaire-etape-*-1440.jpg`.
- Aucune migration, aucune fonction, aucune variable.

#### `CRM-037`, INC-134 — la mention d'une question obligatoire nomme l'étape sans demander d'y « passer » (décision 688)

*Livré en développement ; la livraison en production (reconstruction de la webapp) attend l'instruction du responsable.*

- Sur la fiche d'une affaire, une question obligatoire à l'étape courante portait « Requis pour passer à <étape> », alors
  que l'étape nommée est toujours celle où l'affaire **se trouve** : la fiche demandait de rejoindre l'étape occupée. La
  mention dit désormais **« Requis à l'étape <étape> »**. L'étoile, l'alerte de question non renseignée et la mention
  « Exigé par le déplacement que vous avez demandé » sont inchangées.
- Aucune migration, aucune fonction, aucun changement du connecteur MCP. Manuel, chapitre du formulaire, mis à jour.

#### `CRM-013`, INC-238 — la date de création d'une ligne de coût ou de recette ne se choisit plus (décision 687)

*Livré en développement ; la livraison en production attend l'instruction du responsable (`docs/PROD_MIGRATIONS.md` §3,
migration 104).*

- L'ancienneté de l'onglet « À saisir » — et son seuil, qui allume une ligne de coût en retard — se lit sur la date de
  création de la ligne. Cette date pouvait être **choisie** à la création par toute personne qui écrit l'affaire, et
  le signal se falsifiait. Elle est désormais **posée par la base**, pour les lignes de coût comme pour les lignes de
  recette : une requête qui la fournit, ou qui la réécrit, est refusée (`403`). La date de mise à jour suit la même règle.
- Aucun écran ne change : ni la webapp ni le connecteur MCP n'envoient ces dates. Le jeu de démonstration antidate
  toujours sa ligne en retard, par la clé de service.
- Migration `0104` (privilèges seulement) ; suite pgTAP `0094`, preuve d'API `e2e/api/dates-lignes-protegees.spec.ts`,
  harnais `scripts/verify-colonnes-protegees.sh` (section 7 *bis*).

#### INC-292 — plus d'erreur de console intermittente à la restauration ou à la fermeture d'une session (décision 686)

*Livré en développement ; la livraison en production attend l'instruction du responsable (`docs/PROD_MIGRATIONS.md`
§2.19).*

- Le runtime des fonctions edge perdait parfois une réponse `204` (« aucun contenu ») et rendait `503` à la place :
  une page ouverte sans session, ou une déconnexion, pouvait laisser une erreur dans la console du navigateur.
  **Aucune fonction ne rend plus `204`** : la prolongation sans session répond `200` « absente », la fermeture `200`
  « fermee », le préflight `200`. Mesuré : 0 échec sur 6000 appels, contre 12 sur 3000 avant.
- La webapp lit le nouveau contrat et accepte encore l'ancien ; `verifier.sh` contrôle le nouveau. Aucune migration.

#### `CRM-104` T7 — le connecteur MCP lit et envoie les emails d'une affaire (décisions 676 et 684)

*Livré en développement ; la livraison en production attend l'instruction du responsable (`docs/PROD_MIGRATIONS.md`
§2.14).*

- **Trois outils** dans la famille « Messagerie » : lire les emails d'une affaire (extrait et nombre de pièces jointes),
  lire un email en entier (le texte, extrait du HTML comme à l'écran quand il n'y en a pas d'autre), et **envoyer un
  email depuis une affaire** par la file de l'écran, en réponse éventuelle à un email de cette affaire.
- **L'envoi est annoncé comme irréversible** à l'assistant, qui demande confirmation ; l'identité d'expédition est
  désignée par son adresse, jamais choisie implicitement parmi plusieurs ; les refus de la file sont nommés (droit
  d'écriture, identité, quota, affaire indisponible).
- **Ni les pièces jointes, ni le classement, ni les modèles** : ils restent des gestes de l'écran. Aucune migration.

#### `CRM-102` T5 — `verifier.sh` contrôle le connecteur MCP (décision 683)

*Outillage d'exploitation, exécuté depuis le poste en lecture seule : rien ne part en production.*

- `scripts/spark/verifier.sh` porte les contrôles du connecteur faits à la main jusque-là : connecteur éteint sans
  conteneur restant si `CRM_MCP_HOTE` est vide ; sinon conteneur présent, `/pret` par Caddy depuis la cellule, route en
  `tls`, et par la route publique `/pret`, `401` avec `resource_metadata`, client au retour non listé refusé,
  `/plateforme` en `302` vers `SITE_URL` (`scripts/lib/connecteur-mcp.sh`).
- `scripts/verify-controles-connecteur.sh` : 22 contrôles contre le vrai service et une cellule simulée devant un vrai
  Caddy, avec contre-épreuves ; dix mutations de la bibliothèque tuées.

#### `CRM-111` T1 bis — les harnais restaurent en reconstruisant la base de développement (décision 682)

*Outillage de développement : rien ne part en production.*

- `scripts/lib/reconstruction.sh` : `reconstruire_base_dev` reconstruit la base de développement et ses seuls dérivés
  (boîtes de Stalwart, état de `mail-sync`), construit le répertoire dans l'ordre par le vrai runner, rejoue le seed et
  constate le registre et la santé de la pile — en une minute environ. Refus hors profil `dev`, verrou entre sessions.
- `scripts/verify-reconstruction.sh` : 27 contrôles (refus sans rien arrêter, sentinelle effacée, conteneurs et volumes
  conservés, seed convergent).
- INC-298 : la sortie de la remontée et du seed d'une reconstruction est gardée dans un journal, et sa fin est citée
  dans le motif d'un échec ; `verify-reconstruction.sh` le constate (28 contrôles).
- `scripts/verify-migrations.sh` : la preuve d'adoption sur base peuplée, rouge depuis `0099` (INC-289), est remplacée
  par l'invariant révisé — base neuve construite dans l'ordre, chaque fichier rejoué sur l'état qu'il vient de produire
  (le vrai runner sur un répertoire doublé, structure identique à celle d'une base ordinaire), sentinelle non
  idempotente refusée, passage suivant vide. 36 contrôles, aucune anomalie.
- Les quinze autres harnais qui restauraient par rejeu complet reconstruisent la base ; leurs contrôles de rejeu sur
  base peuplée sont retirés ou retournés, motif écrit en place ; `scripts/lib/registre.sh` est retiré (décision 689).
- `scripts/verify-workflows.sh` restaure en reconstruisant la base (INC-302, décision 691), et reconstruit aussi dès sa
  section 2, derrière son rejeu isolé de `0006`, qui ramenait trois contraintes à leur forme d'avant `0085` et `0086` et
  rendait la suppression d'un espace impossible ; la réparation par le rejeu est mesurée avant la reconstruction, qui
  la rendrait sinon toujours vraie (décision 694). Les douze autres harnais qui rejouent une migration : INC-304.

#### `CRM-113` T5 — arbitrages du responsable (décision 679) : tout en anglais, la casse ignorée (migration 103)

*Livrée en développement le 2026-10-24 ; part en production avec T1 à T3, migrations 102 puis 103 (le responsable s'en
charge).*

- **Une différence de majuscules seule ne renomme plus une étape** : un nom égal à celui du nœud, à la casse près, ne
  crée pas de surcharge ; un nom déjà donné ne change pas si seules ses majuscules changent ; le différentiel ne la
  compte pas, et « Utiliser le nœud du catalogue » ne la garde pas.
- **Les clés nouvelles du format sont en anglais** : l'étape porte `label` et `probability` ; les défauts
  `native_field` et `step_probability_invalid` écrivent `key`. La migration 103 reprend quatre fonctions de la 102,
  qui n'est pas modifiée (registre des migrations, `docs/DAT.md` §3.2 bis).

#### INC-293 — à 1152 px, le titre long d'une affaire redevient lisible (`CRM-110` T5)

- Entre 1024 et 1279 px, le nom de la personne connectée laisse sa place au titre de la page : l'avatar reste, le nom
  reste annoncé aux lecteurs d'écran, et l'adresse reste en infobulle sur l'identité. Webapp seule.

#### INC-290 et INC-291 — la pile de développement monte sur un poste neuf ; MinIO depuis Chainguard

- **MinIO vient de `cgr.dev/chainguard/minio`, épinglé par empreinte, en développement et dans la cellule Spark**
  (décision 681) : `quay.io` ne sert plus MinIO, que son éditeur ne distribue plus en binaires. Une seule image pour
  le serveur et la création du bucket, en `root` comme avant : aucune donnée ne change de propriétaire. Le serveur
  passe de la publication du 2025-04-22 à celle du 2026-10-23. Le Dockerfile `bitnamilegacy` de la décision 679 est
  retiré. **Cellule** : la nouvelle image se tire à la prochaine livraison, sur instruction du responsable
  (`docs/PROD_MIGRATIONS.md` §2.18).
- **`./runDev.sh` construit sous Compose 5** : il exporte `BUILDX_BAKE_ENTITLEMENTS_FS=0`, sans quoi `bake` refuse de
  lire le paquet CA monté en secret de construction.

#### `CRM-113` T1 à T3 — le générateur de workflow connaît l'affaire et le catalogue : base (migration 102), fonction `ia`, écran

*Livrées en développement le 2026-10-24 ; la migration, la fonction `ia` et la webapp partent en production ensemble (T4),
sur instruction du responsable.*

- **Chaque étape d'une suggestion porte « Nom de l'étape » et « Probabilité de l'étape »** : vides, l'étape garde ceux
  de son nœud, montrés en exemple. **« Utiliser le nœud du catalogue » garde le nom** que la suggestion donnait à
  l'étape, et l'annonce. Les défauts d'un champ natif et d'une probabilité d'étape sont dits en clair. Une suggestion
  du scénario `catalogue` est au jeu de démonstration.

- **Le modèle apprend ce que l'affaire porte déjà** et la consigne de viser un nœud du catalogue sous le nom voulu
  plutôt que d'en déclarer un ; le catalogue qu'il reçoit donne la probabilité par défaut de chaque nœud. Sa sortie
  porte le nom et la probabilité de chaque étape (`null` quand le nœud convient), gardés par la fonction.

- **Une étape d'une suggestion porte son nom et sa probabilité** (`libelle`, `probabilite`, facultatifs) : à
  l'acceptation, ils deviennent la surcharge de l'étape quand ils diffèrent de ceux du nœud, et ne surchargent rien
  quand ils lui sont égaux. Dans une modification, une étape dont la suggestion ne dit rien garde ses surcharges.
- **Un champ proposé qui doublonne une information que l'affaire porte déjà** — montant, responsable, organisation… —
  est relevé par la base (`native_field`), par sa clé ou par son libellé, et bloque l'acceptation. Un champ qui existe
  déjà dans un workflow n'est jamais relevé.
- **Une probabilité d'étape hors de 0 à 100** est relevée (`step_probability_invalid`).
- **La composition vivante d'un workflow**, envoyée au modèle et lue par l'écran, nomme chaque étape comme l'écran la
  montre.

#### `CRM-103` T3 — le seed du connecteur (développement seulement)

*Les données de démonstration ne partent jamais en production ; le correctif de l'onglet a été livré le 2026-10-23.*

- **Données de démonstration du connecteur** : Farida en attente de droits, Camille en lecture sur les recettes, Driss
  refusé par le CRM sur le rapport de rentabilité ; les comptes et le journal naissent de vraies connexions au
  connecteur (`docs/SPEC-seed.md` §22).

### Déployé en production, 2026-10-24 — l'image `mcp`, objectifs

Cellule Spark `crm`, révision `a95e15f7` : `scripts/spark/livrer.sh` sans migration, puis la reconstruction explicite de
l'image `mcp`, saine. **Avant** : `verify-mcp.sh` 85 contrôles sans anomalie ; `connecteur-objectifs` 1/1. **Vérifié** :
le module `objectifs` présent ; `/mcp` sans jeton `401` ; `verifier.sh` 25/27 — le compteur de redémarrage antérieur, et
la révision comparée à un `HEAD` qu'une autre session venait d'avancer d'un commit de documentation seule (`88caf34f`,
INC-289), sans code. **Non constaté** : un appel réel d'un assistant connecté.

#### `CRM-104` T6 — le connecteur MCP tient les canevas d'objectifs (décisions 673 et 674)

- **Six outils** dans la famille « Objectifs » : lire les tableaux et un canevas en texte, ajouter un bloc (posé à
  droite des blocs existants) et une flèche, modifier le titre, le texte, l'avancement ou le channel d'un bloc, archiver
  ou désarchiver un tableau.
- **Aucune suppression** d'un bloc ni d'une flèche ; la géométrie du canevas reste un geste de l'écran.

### Déployé en production, 2026-10-24 — l'image `mcp`, temps passé

Cellule Spark `crm`, révision `62654375` : `scripts/spark/livrer.sh` sans migration, puis la reconstruction explicite de
l'image `mcp`, saine. **Avant** : `verify-mcp.sh` 82 contrôles sans anomalie ; `connecteur-temps` 1/1. **Vérifié** :
`verifier.sh` 26/27 (le même compteur antérieur) ; le module `temps` présent ; `/mcp` sans jeton `401`. **Non
constaté** : un appel réel d'un assistant connecté.

#### `CRM-104` T5 — le connecteur MCP tient le temps passé (décisions 671 et 672)

- **Trois outils** dans la famille « Temps » : lire ses saisies d'une période (ou celles d'un membre, pour un
  administrateur), lire le rapport valorisé, et poser une case de la grille — 0 la vide.
- **Le coût du personnel** reste un geste de l'écran.

### Déployé en production, 2026-10-24 — l'image `mcp`, coûts

Cellule Spark `crm`, révision `bf45dc14` : `scripts/spark/livrer.sh` sans migration, puis la reconstruction explicite de
l'image `mcp`, saine. **Avant** : `verify-mcp.sh` 79 contrôles sans anomalie ; `connecteur-budgets` 1/1. **Vérifié** :
`verifier.sh` 26/27 (le même compteur antérieur) ; le module `budgets` présent ; `/mcp` sans jeton `401`. **Non
constaté** : un appel réel d'un assistant connecté.

#### `CRM-104` T4 — le connecteur MCP tient les coûts d'une affaire (décisions 668 et 669)

- **Neuf outils** dans la famille « Budgets » :
  - lire les budgets (prévu et réel connu de leurs lignes), le détail d'un budget par occurrence, les lignes de coût
    d'une affaire avec leurs dépenses, et les lignes « à saisir » ;
  - ajouter une ligne de coût (budget ouvert, occurrence si le budget est récurrent) et une dépense réelle ;
  - corriger une ligne ou une dépense, solder ou rouvrir une ligne.
- **Aucune suppression**, et l'administration des budgets reste un geste de l'écran.

### Déployé en production, 2026-10-24 — les organisations (`CRM-114`), migration 101

Cellule Spark `crm`, révision `5e55a437` : instantané de la base confirmé par le responsable, puis
`scripts/spark/livrer.sh -- --migrate --instantane-verifie` (migration **101** appliquée par le runner, cache de schéma
rechargé), puis la reconstruction explicite de l'image `mcp`, saine. **Avant** : `verify-mcp.sh` 76 contrôles sans
anomalie ; `organisations` 7/7 et `connecteur-organisations` 1/1 ; API 1172/1172 ; unitaires 4314/4314. **Vérifié en
lecture seule** : le registre compte 101 migrations, la dernière `0101_famille_organizations.sql` ; la contrainte
`mcp_droits_famille` cite `organizations` ; le module `organisations` présent dans le conteneur ; `/mcp` sans jeton `401` ;
`/contacts/organisations` servi ; `verifier.sh` 26/27 (le même compteur antérieur). **Non constaté** : l'écran par le
responsable, et un appel réel d'un assistant connecté.

#### `CRM-114` T1 à T4 — les organisations : la famille du connecteur, l’onglet du carnet (décision 663)

- **Migration `0101`** : la matrice du connecteur MCP accepte une neuvième famille, « Organisations », entre
  « Contacts » et « Budgets ». Rien d'autre ne change en base.
- **Le carnet a deux onglets, « Contacts » et « Organisations »** (T2).
  - **L'onglet « Organisations »** liste les organisations de l'espace — domaine, site web, nombre de contacts —,
    celles sans contact comprises.
  - **« Nouvelle organisation »** crée une organisation (nom, domaine, site web), puis ouvre sa fiche.
  - **« Modifier »** sur la fiche change ses trois champs.
  - Ces deux gestes sont réservés aux business developers et aux administrateurs.
- **Le manuel** décrit l'onglet, la création et la modification d'une organisation (chapitre 3 *ter*) (T3).
- **Le connecteur MCP gère les organisations** (T4), dans leur propre famille « Organisations » : les lister (avec le
  nombre de contacts), en lire une avec ses contacts, en créer, en modifier. Aucun outil ne les supprime.
  - **La recherche du connecteur** ne montre plus une organisation qu'avec « Organisations ▸ Consulter » : « Contacts »
    ne l'ouvre plus (décision 666).
  - **L'onglet « Connecteur MCP »** de la plateforme gagne la ligne « Organisations » ; celle de « Contacts » se lit
    « Contacts du carnet ».

### Déployé en production, 2026-10-24 — l'image `mcp`, contacts

Cellule Spark `crm`, révision `e4f8a8e5` : `scripts/spark/livrer.sh` sans migration, puis la reconstruction explicite de
l'image `mcp`, saine. **Avant** : `verify-mcp.sh` 73 contrôles sans anomalie ; `connecteur-contacts` vert. **Vérifié** :
`verifier.sh` 26/27 (le même compteur antérieur) ; le module `contacts` présent ; `/mcp` sans jeton `401`. **Non
constaté** : un appel réel d'un assistant connecté.

#### `CRM-104` T3 — le connecteur MCP tient le carnet de contacts (décision 660)

- **Quatre outils** :
  - lister les contacts et lire la fiche d'un contact, avec ses affaires et son rôle dans chacune ;
  - créer et modifier un contact.
- **Aucune suppression** : le CRM ne sait que détruire un contact. Les organisations viendront avec `CRM-114`.

### Déployé en production, 2026-10-24 — l'image `mcp`, structure et recherche

Cellule Spark `crm`, révision `20ad7541` : `scripts/spark/livrer.sh` sans migration, puis la reconstruction explicite de
l'image `mcp`, saine. **Avant** : `verify-mcp.sh` 70 contrôles sans anomalie ; les quatre preuves d'interface du
connecteur 16/16. **Vérifié** : `verifier.sh` 26/27 (le même compteur antérieur) ; le module `structure` présent dans le
conteneur ; `/mcp` sans jeton `401`. **Non constaté** : un appel réel d'un assistant connecté.

#### `CRM-104` T1 — le connecteur MCP lit et range l'arborescence, et cherche (décision 656)

- **La recherche** : affaires, contacts, organisations, commentaires et messages. Chaque résultat suit la matrice de sa
  famille.
- **Structure** :
  - lire les tracks, les channels et les workflows, avec leurs étapes, leurs déplacements et ce qu'ils exigent ;
  - créer un track ou un channel, les renommer, les mettre à la corbeille — réservé par le CRM aux administrateurs.

### Déployé en production, 2026-10-23 — cinquième fenêtre : l'image `mcp`, écriture des affaires

Cellule Spark `crm`, révision `b57de7b5` : `scripts/spark/livrer.sh` sans migration, puis la reconstruction explicite de
l'image `mcp` dans la cellule, saine. **Avant** : `verify-mcp.sh` 67 contrôles sans anomalie ; `plateforme-mcp`,
`connecteur-mcp` et `connecteur-affaires` 15/15. **Vérifié** : `verifier.sh` 26 contrôles sur 27 (le même compteur
antérieur) ; dans le conteneur, le module `affaires_ecriture` présent ; `/mcp` sans jeton rend `401`. **Non constaté** :
un appel réel d'un assistant connecté.

#### `CRM-104` T2.b — le connecteur MCP écrit sur les affaires (décision 655)

- **Douze outils**, aux règles de l'écran et signés du nom de la personne dans l'historique :
  - créer une affaire, la commenter, y consigner une activité et la corriger ;
  - modifier son en-tête et ses réponses au formulaire ;
  - la déplacer dans les étapes que le workflow déclare, ou la changer de channel — la perte des réponses doit être
    acceptée explicitement ;
  - la mettre en sommeil ou la réveiller ;
  - lier ou délier un contact ;
  - la mettre à la corbeille.
- **Le motif d'un refus** — déplacement non déclaré, motif exigé, question obligatoire sans réponse — est rendu à
  l'assistant.

### Déployé en production, 2026-10-23 — quatrième fenêtre : l'image `mcp`

Cellule Spark `crm`, révision `0242d845`, sur instruction du responsable : `scripts/spark/livrer.sh` **sans** migration
(aucune en attente), puis la **reconstruction explicite** de l'image `mcp` dans la cellule
(`compose_prod up -d --build --no-deps --wait mcp`), sain. **Avant** : `scripts/verify-mcp.sh` en développement,
64 contrôles sans anomalie. **Vérifié** : `verifier.sh` 26 contrôles sur 27 (le même compteur de
redémarrage de `kong` et `rest`, antérieur) ; dans le conteneur, le module `affaires` présent et `opentelemetry-api`
1.45.1 ; `https://crm.mcp.lelabs.tech/plateforme` rend `302` vers `https://crm.lelabs.tech/plateforme` ; `/mcp` sans jeton
rend `401`. **Non constaté** : un appel réel d'un assistant connecté, qui demande la connexion LeLabs du responsable.

#### `CRM-104` T2.a — le connecteur MCP lit les affaires (décisions 652 à 654)

- **Sept outils de lecture** (« Affaires ▸ Consulter ») :
  - lister les affaires d'un espace, avec des filtres : channel, mots du titre, étape, échéance ;
  - lire une affaire : en-tête, description, probabilité, contacts liés, réponses au formulaire, et si la personne
    peut la modifier ;
  - son historique, ses commentaires, ses activités ;
  - les affaires figées ;
  - « Ma journée ».
- **Les mêmes lectures que la webapp**, sous l'identité de la personne : une affaire qu'elle ne lit pas reste
  introuvable pour l'assistant.

#### `CRM-108` — la famille « Recettes » du connecteur MCP

- **Connecteur MCP** : la huitième famille **« Recettes »** paraît dans la matrice de l'onglet « Connecteur MCP », avec
  ses huit outils (lister les lignes d'une affaire, les recettes à saisir, le rapport de rentabilité ; ajouter une ligne
  ou une recette réelle ; corriger, solder ou rouvrir) — prouvés devant un CRM simulé et contre la vraie base, par un
  vrai client MCP ; une ligne écrite par le connecteur se lit dans la fiche.

#### Sécurité — revue des dépendances du 2026-10-23

- **Connecteur MCP** : `opentelemetry-api` 1.45.1 (CVE-2026-114603, une requête authentifiée pouvait occuper le service
  plusieurs secondes). C'est une dépendance imposée par le SDK MCP, inerte : le CRM n'a aucune télémétrie.
- **Tests de `mail-sync`** : `httpx2` 2.13.1 (cinq avis, sans effet en production).

#### `CRM-102` T6 — du connecteur MCP vers son administration (décision 627)

- **L'accueil du connecteur mène à la plateforme du CRM** par le lien « Ouvrir la plateforme du CRM ».
- **`/plateforme` et `/admin` sur l'hôte du connecteur** redirigent vers la plateforme de la webapp. Ils rendaient une
  erreur `404`.
- Le connecteur reçoit l'origine de la webapp, `SITE_URL`, déjà obligatoire, et refuse de démarrer sans elle.

### Déployé en production, 2026-10-23 — troisième fenêtre

Cellule Spark `crm`, révision `77b17fa1`, sur l'instantané confirmé par le responsable au moment de livrer :
`scripts/spark/livrer.sh -- --migrate --instantane-verifie` ; le registre est passé de **99 à 100**
(`0100_activites.sql`, `CRM-067` T1). **Avant** : campagnes complètes ui **905/905** et api **1169/1169**, pgTAP 91
fichiers et 3897 assertions. **Vérifié** : `verifier.sh` 26 contrôles sur 27 (le même compteur de redémarrage de `kong`
et `rest`, antérieur aux fenêtres) ; registre à 100 ; `card_activities` et `card_activity_participants` présentes, sept
politiques, aucune ligne ; `401` sans session. **Non reconstruit** : l'image `mcp`. **Non vérifié visuellement en
production** : une connexion LeLabs réelle est requise. Le seed n'est pas joué en production.

#### `CRM-067` T1 à T3 — les activités d'une affaire (décisions 647 à 651)

- **Migration `0100`** : une affaire peut porter des **activités réalisées** — appel, réunion ou visio —, avec leur
  date (jamais dans le futur), leur durée, leur sujet, leur compte rendu et leurs participants, pris parmi les contacts
  de l'affaire et les membres de l'espace. Les droits sont ceux d'un commentaire : qui écrit sur l'affaire consigne,
  l'auteur corrige et retire, un administrateur de l'espace retire sans pouvoir réécrire. Retirer laisse une trace
  vide à sa place.
- **Fiche d'une affaire, bloc « Activités »** (T2), juste après les contacts.
  - **La liste**, la plus récente en tête : type, date et heure, durée, auteur, participants nommés, et le compte rendu
    à déplier.
  - **« Consigner une activité »** ouvre un formulaire dans la page, avec le type, la date (maintenant par défaut), la
    durée, le sujet, le compte rendu et les participants.
  - **L'auteur corrige et retire** ; un administrateur retire l'activité d'un autre. Le retrait est confirmé sur la
    ligne.
  - **Le fil de l'affaire** montre chaque activité à la date où elle a eu lieu, avec un sixième filtre « Activités ».
  - **Jeu de démonstration** (T3) : quatre activités sur « Migration ERP Sogexia » et « Assistant IA support — Nordis »,
    dont une corrigée par son auteur et une retirée par la modération. Manuel, chapitre 4.7 *quater*.

### Déployé en production, 2026-10-23 — seconde fenêtre

Cellule Spark `crm`, révision `e9255249`, sur l'instantané pris par le responsable une heure plus tôt et confirmé par
lui pour cette fenêtre : `scripts/spark/livrer.sh -- --migrate --instantane-verifie` ; le registre est passé de **98 à
99** (`0099_attentes_refus.sql`, `CRM-109` T3). **Avant** : campagne ui complète sur `main` à la demande du
responsable, `CRM-110` changeant l'en-tête de tous les écrans — **892/893**, l'unique échec étant une preuve trop
stricte de `CRM-109` T3, corrigée (`e9255249`) et rejouée 10/10. **Vérifié** : `verifier.sh` 26 contrôles sur 27 (le
même compteur de redémarrage de `kong` et `rest`, antérieur aux deux fenêtres) ; registre à 99 ; `plateforme_attentes`
rend ses quatre colonnes nouvelles et `401` sans session. **Non reconstruit** : l'image `mcp`. **Non vérifié
visuellement en production** : une connexion LeLabs réelle est requise.

### `CRM-110` — le fil d'Ariane de l'en-tête nomme l'arborescence, du workspace à l'objet ouvert (décisions 636 et 641)

*En développement seulement. Prouvé en tests unitaires et en E2E sur la pile seedée, captures observées aux quatre
paliers, manuel à la section 3.1 bis. Aucune migration, aucune fonction, aucune variable : la livraison est une
reconstruction de la webapp.*

- **Le fil d'Ariane dit où l'on est** : `Workspace / Track / Channel / Affaire` sur une affaire, `Workspace / Track /
  Channel` sur le tableau ou la liste d'un channel, `Workspace / Track / Coûts` et `… / Coûts / budget` sur les écrans
  de coûts, `Workspace / page` partout ailleurs. Chaque niveau qui précède le titre est un lien vers sa page.
- **Le workspace remplace « P2Enjoy CRM »** en tête du fil, et le nom de l'espace qui s'affichait seul à droite de
  l'en-tête est retiré.
- **Le titre d'un channel ouvert est désormais le nom du channel**, et celui des coûts d'un track « Coûts » : le track
  les précède dans le fil.
- **Sous 1 024 px, le fil a sa propre ligne** sous la recherche, les notifications et le profil. Sous 768 px, il ne
  montre que le niveau précédent et le titre, et un bouton « … », utilisable au clavier, ouvre les niveaux masqués.
  Corrige au passage un défaut antérieur : à 390 px, le titre de la page était réduit à quelques lettres (« B. » pour
  « Board »).
- **Le fil ne nomme que ce que la base a rendu** : un channel refusé ou un nom tapé dans l'adresse n'y apparaît jamais.

### `CRM-109` T3 — la « Dernière tentative » d'une attente (décisions 640 et 644)

*En développement seulement. Prouvée en pgTAP, en tests unitaires et en E2E sur la pile seedée ; manuel, chapitres 10.5
et 10 bis.5. La migration `0099` attend la prochaine fenêtre de production.*

- **Réglages ▸ Membres et la fiche d'un espace de la plateforme** : la liste des attentes gagne une colonne **« Dernière
  tentative »** — « Refusée le 21/10 : compte LeLabs pas encore vérifié (3 fois depuis le 18/10) », ou « Aucune
  tentative refusée ». Le motif dit ce qu'il faut faire : adresse à vérifier chez LeLabs, compte à faire vérifier, ou
  administrateur à nommer.
- **Migration `0099`** : la fonction de la plateforme qui lit les attentes rend aussi leur trace de refus.

### `CRM-103` T3 — les preuves de l'administration du connecteur, et son seed (décision 627)

- **L'onglet « Connecteur MCP » à 900 px et en dessous** : le nom d'un compte et sa mention « Sans profil dans le CRM »
  tiennent sur une ligne, et « Toute la famille » ne se casse plus dans la grille ; les tableaux défilent dans leur
  cadre.
- Preuves : les quatre fonctions en requête directe aux vrais jetons, l'écran à la souris et au clavier avec l'effet
  constaté par un vrai client MCP.

### Déployé en production, 2026-10-23

Cellule Spark `crm`, révision `8026e90e`, fenêtre de migration après l'instantané de la base confirmé par le responsable
le jour même : `scripts/spark/livrer.sh -- --migrate --instantane-verifie`, qui a construit la webapp sur le poste,
déposé l'archive et lancé `./runProd.sh --spark --migrate --instantane-verifie` ; le registre est passé de **90 à 98**
(migrations **91 à 98** : `CRM-093` capacités, `CRM-101` T6 utilisateurs de la plateforme, `CRM-103` administration du
connecteur, `CRM-108` recettes, `CRM-070` accès effectif et attentes, `CRM-109` refus d'admission). **Vérifié** :
`verifier.sh` 26 contrôles sur 27 — le seul échec compte un redémarrage de `p2enjoy-kong` et de `p2enjoy-rest`, en
marche depuis le 21 et le 15 octobre, donc antérieur à la fenêtre ; registre à `0098_refus_admission.sql` ; cache de
schéma rechargé (69 relations, 107 RPC) ; `mcp_droits_sub_fkey` vers `profiles(id)`, 0 droit orphelin avant la
fenêtre et 0 droit après ; quatre jobs `pg_cron` actifs sur des minutes distinctes ; sans session,
`rpc/plateforme_utilisateurs`, `rpc/mcp_comptes_liste`, `rpc/acces_effectif_membre` et `rpc/inscrire_attente` rendent
`401`. **Non reconstruit** : l'image `mcp` de production — geste de la session qui tient le connecteur, sur
instruction du responsable ; `CRM-102` T6, les outils « Recettes » et le correctif `opentelemetry-api` restent donc
sous « Non publié ». **Non vérifié visuellement en production** : les écrans demandent une connexion LeLabs réelle.

Les sous-sections ci-dessous sont celles qui attendaient sous « Non publié » ; leurs mentions « en développement
seulement » décrivent leur état avant cette livraison. Plusieurs avaient en réalité été livrées par des fenêtres
antérieures (migrations 87 à 90), que ce journal n'avait pas reportées : elles sont toutes actives depuis cette révision.

### `CRM-108` — recettes d'une affaire et rapport de rentabilité (décision 632)

*En développement seulement. Prouvé en pgTAP, en tests unitaires et en E2E sur la pile seedée (API et navigateur),
captures observées, manuel au chapitre 5 duodecies ; l'intégration réelle des outils MCP reste à faire. La migration
`0095` attend la prochaine fenêtre de production, après `CRM-106` et `CRM-107` (décision du responsable).*

- **Migration `0095`** : une affaire porte des **lignes de recette** (« Acompte », « Solde »…), chacune avec un prévu et
  plusieurs **recettes réelles** datées jusqu'à « Soldé » — les mêmes règles que les lignes de coût. La devise est celle
  de l'affaire, qui ne change plus tant qu'elle porte des recettes. `rentabilite_affaires` rend recettes, coûts et coût
  du personnel par affaire et par devise ; elle est **réservée aux administrateurs** de l'espace.
- **Fiche d'une affaire** : un bloc **« Recettes »** avant « Coûts » (lignes, réels dépliés, « Soldé ») et un bloc
  **« Rentabilité »** après « Temps passé » (prévu et réel, marge, taux, marge « partielle »), absent pour qui n'est pas
  administrateur.
- **Écran « Rentabilité »** (`/rentabilite`, après « Pilotage ») : un tableau par devise, track › channel › affaire avec
  sous-totaux ; période, état, vues « Réel » et « Prévu » ; un onglet **« À saisir »** pour saisir les recettes réelles à
  la suite, ouvert à tout membre.

### `CRM-070` — Réglages ▸ Membres : les membres d'un espace et leurs rôles (décisions 634 et 635)

*En développement seulement. Tranches T1 à T4 : prouvées en pgTAP, aux jetons réels (API), en tests unitaires et en
E2E sur la pile seedée, captures observées ; manuel, chapitre 10 bis. Les migrations `0096` et `0097` attendent la
prochaine fenêtre de production.*

- **Écran « Membres »** (`/reglages/membres`, après « Arborescence » dans l'index des réglages) : la liste des membres
  de l'espace, administrateurs d'abord. Un administrateur de l'espace y **change un rôle** — enregistré dès le choix — et
  **retire un membre** après une confirmation qui nomme la personne et dit ce qui part avec elle, et qui prévient quand
  on se retire soi-même. Les autres membres consultent la liste ; les commandes restent visibles, inactives, sous un
  bandeau qui dit pourquoi.
- **Un espace garde toujours un administrateur** : la base refuse de rétrograder ou de retirer le dernier, et l'écran
  le dit.
- **Attentes** : sous la liste, l'administrateur de l'espace — lui seul la voit — inscrit une personne attendue par son
  adresse et un rôle, la **remplace** en réinscrivant la même adresse (le message dit le rôle d'avant et d'après), et
  la retire. Une attente « en suspens » est signalée. **Migration `0097`** : `inscrire_attente`, qui retire et
  réinscrit en une seule transaction, sous les règles d'accès existantes.
- **Droits fins** : en dernière section, l'administrateur choisit un membre et lit, track par track et channel par
  channel, le droit posé et l'**accès effectif** qui en résulte, calculé par le CRM. Il pose « Membre », « Lecture » ou
  « Aucun accès », ou revient à « Hérité » ; l'accès est relu après chaque choix. Un administrateur n'est jamais
  restreint, et l'écran le dit.
- **Migration `0096`** : `acces_effectif_membre`, la lecture des droits fins posés pour une personne et de l'accès qui
  en résulte, **réservée à l'administrateur de l'espace**.
- **Plateforme** : le tableau des membres et le bloc des attentes de la fiche d'un espace sont désormais partagés avec
  cet écran ; leur rendu ne change pas.

### `CRM-109` — le journal des refus d'admission d'une adresse attendue (décisions 640 et 644)

*En développement seulement, tranches T1 et T2 : la base et l'échangeur de session. Prouvées en pgTAP, en tests
unitaires et contre le Keycloak local ; les écrans la montreront avec T3. La migration `0098` attend la prochaine
fenêtre de production.*

- **Migration `0098`** : une table `admission_refus` garde, **pour chaque attente**, le dernier refus de connexion de
  l'adresse attendue — adresse non vérifiée chez LeLabs, compte LeLabs non vérifié, espace sans administrateur —, avec
  la date du premier et du dernier refus et leur nombre. **Une adresse que personne n'attend ne laisse aucune trace.**
  La trace part avec l'attente (consommée, retirée ou remplacée) et au plus tard **90 jours** après le dernier refus,
  par une purge quotidienne. Seul l'administrateur de l'espace la lit ; seul l'échangeur de session l'écrit.
- **Échangeur de session** : chaque refus d'une adresse attendue est journalisé avant la réponse ; un échec de
  journalisation ne change jamais la réponse.

### Sécurité — revue des dépendances du 2026-10-23 (outillage)

- **Outillage npm** : `vite` 8.3.5 et `vitest` 4.1.12 ; dans le verrou, `undici` 8.12.3 (via `jsdom`), `nanoid` 3.3.20
  et `source-map-js` 1.2.2. Les 21 alertes GitHub portaient sur ces seuls paquets d'outillage ; `npm audit` n'en
  compte plus aucune. La webapp de production est construite par `vite` : la prochaine livraison la construit avec la
  8.3.5, sans autre geste.

### `CRM-107` — calculer le coût par quart depuis le coût mensuel (décision 631)

*Webapp seulement. Prouvé en tests unitaires et en E2E sur la pile ; manuel, chapitre 5 undecies.5.*

- Dans Réglages ▸ « Coût du personnel », le formulaire **« Nouvelle version »** se complète d'un calculateur, **« Calculer
  depuis le coût mensuel »** : salaire brut mensuel, charges sociales en % du brut, frais de gestion et avantages par
  mois, jours travaillés par an (**218** par défaut).
- Le coût mensuel complet et le coût par quart se lisent en direct — `coût mensuel × 12 ÷ (jours × 4)` ; **« Utiliser ce
  coût »** remplit le champ « Coût par quart ». Seul ce coût est enregistré, par « Enregistrer la version » ; rien
  d'autre n'est conservé.

### `CRM-106` — saisir son temps depuis la fiche d'une affaire (décision 630)

*Webapp seulement. Prouvé en tests unitaires, d'API et E2E sur la pile ; manuel, chapitre 5 undecies.6 bis.*

- **Le bloc « Temps passé » de la fiche porte « Votre semaine »** : sept cases du lundi au dimanche, les mêmes que sur
  l'écran « Temps » — en quarts ou en heures, enregistrées seules ; une valeur remplace celle du jour, une case vidée
  retire le temps.
- Chacun n'y saisit **que son propre temps**, administrateur compris. Le total de chaque jour compte toutes les cibles,
  et une valeur qui dépasserait la journée de 7 heures est annoncée avant l'envoi.
- Semaine précédente, suivante, « Cette semaine » ; **« Ouvrir dans Temps »** mène à la matrice de la même semaine. Le
  résumé du bloc se met à jour après chaque saisie. Le total de la semaine sur l'affaire s'affiche sous la bande.
- **Correction (INC-282)** : sur l'écran « Temps », une case quittée puis reprise pendant son enregistrement pouvait
  retirer le temps qu'elle venait d'enregistrer, et `Entrée` pouvait déplacer le curseur alors qu'on était déjà passé à
  une autre case.

### `CRM-103` T2 — l'onglet « Connecteur MCP » de la plateforme (décision 627, A3 et A5)

*Webapp seulement. Prouvé en tests unitaires ; parcours réel et captures avec la tranche T3.*

- **Les comptes venus au connecteur**, avec leur dernière activité, le nombre d'espaces où ils ont des droits, et la
  mention « Sans profil dans le CRM » quand c'est le cas.
- **« Accorder des droits à un utilisateur »** cherche par nom parmi tous les utilisateurs du CRM, même ceux qui ne se
  sont jamais connectés au connecteur. L'onglet « Utilisateurs » mène aussi aux droits du connecteur de chacun.
- **La fiche d'un utilisateur** : un espace à choisir, son rôle dans cet espace (ou un avertissement s'il n'en est pas
  membre), et la grille des droits, sept familles × quatre actions, enregistrée en une fois. Un superadministrateur
  franchit la grille ; un compte sans profil n'en a pas.
- **Le journal des appels**, filtrable par résultat, et le détail des droits posés au journal de la plateforme.

### `CRM-093` — l'interface n'offre plus les gestes que le serveur refuse (décision 628)

*Migrations `0091` et `0092` ; webapp. Prouvé en développement ; à livrer (`docs/PROD_MIGRATIONS.md`, lignes 91 et 92).*

- **Trois capacités lues sur la ligne que la base rend**, par les fonctions mêmes de la RLS : écrire sur un channel ou
  une affaire (`ecriture_permise`), administrer l'espace (`administration_permise`), éditer le carnet et les modèles
  (`edition_permise`). Aucun rôle n'est lu par l'écran pour éteindre une commande ; les droits fins par track et par
  channel sont suivis.
- **Une commande refusée reste à sa place, désactivée et lisible**, et un bandeau neutre (`MotifLectureSeule`) dit en
  tête du bloc pourquoi ; chaque commande y renvoie par `aria-describedby`. Pendant la lecture des droits : éteinte
  sans motif. Droits illisibles : offerte, le serveur répond.
- **Écrans couverts** : carnet, fiche et suppression de contact ; modèles et séquences ; arborescence, formulaire de
  channel, workflows, versions, catalogue, budgets et occurrences ; guide de démarrage ; board, liste, « Nouvelle
  affaire », « Nouveau channel » ; la fiche d'une affaire et tous ses blocs ; coût du personnel ; corbeille (par
  ligne) ; inbox (suggestion, retrait) ; comptes entrants et identités mail (la sienne reste offerte) ; navigation des
  réglages (« Coût du personnel » devient un texte).
- **Correctif INC-279** : dix-sept commandes rallumées par un `disabled` posé après la capacité ; gardé par
  `commandes-refusees.test.ts`.
- **Preuves** : pgTAP `0086` (29), API `droits-interface.spec.ts` (5), unitaires (3 981 au total), E2E par rôle
  `e2e/ui/droits-interface.spec.ts` (6, vu rouge sous mutation), captures `docs/captures/CRM-093/` observées ; manuel,
  section 3.6.

### `CRM-103` T1 — l'administration du connecteur MCP, en base (décision 627, A5 et D9)

*Migration `0094`. L'écran qui s'en sert vient avec la tranche T2.*

- **Les droits du connecteur s'accordent à tout utilisateur du CRM**, même avant sa première connexion au connecteur :
  ils visent désormais le profil de la personne.
- **Quatre fonctions réservées aux superadministrateurs** : la liste des comptes venus au connecteur ; la fiche d'un
  utilisateur, avec tous les espaces, son rôle et ses droits dans chacun ; le remplacement de ses droits dans un espace,
  inscrit au journal de la plateforme ; le journal des appels, filtrable par compte et par issue.

### `CRM-105` — la description d'un track, d'un channel et d'une affaire en infobulle (décision 629)

*Webapp et seed de développement ; aucune migration. Prouvé en développement ; à livrer (`docs/PROD_MIGRATIONS.md` §2.15).*

- **La description paraît en infobulle** au survol (après 400 ms) et au focus clavier, sur la pilule d'un track, l'onglet
  d'un channel et le titre d'une affaire — carte du board et ligne de la vue liste. La bulle nomme l'objet puis le décrit,
  retours à la ligne préservés ; elle reste ouverte sous le pointeur, se ferme à `Échap`, et tient dans la fenêtre aux
  quatre paliers. Sans description, l'élément est rendu comme avant, `title` compris.
- **Composant partagé** `webapp/src/components/ui/Infobulle.tsx`, rendu à la racine du document ; règle de cadre dans
  `webapp/src/lib/infobulle.ts`. La description est aussi citée par `aria-describedby`.
- **Quatre lectures gagnent `description`** : barre latérale, barre d'onglets, cards du board, page de la vue liste.
- **Seed** : descriptions sur deux tracks, trois channels et trois affaires (`docs/SPEC-seed.md` §20).

### `CRM-101` T6 — l'onglet « Utilisateurs » de la plateforme (décision 627, arbitrage A6)

*Migration `0093` (une fonction de lecture, aucune table touchée) et webapp. Prouvé en développement ; à livrer.*

- **La plateforme liste tous les utilisateurs du CRM**, avec une recherche par nom qui ignore accents et majuscules.
  Pour chacun : ses espaces et son rôle dans chacun (un clic ouvre la fiche de l'espace), le drapeau
  superadministrateur, sa dernière activité au connecteur MCP ou « Jamais connecté », et la date de son admission.
- L'onglet ne modifie rien : les appartenances se posent dans la fiche d'un espace, le drapeau dans l'onglet des
  superadministrateurs.

### Correctif du 2026-10-21 — INC-257

*Preuves seulement : rien à livrer.*

- **La preuve B5 du board ne dépend plus du jour** : elle vérifie que la card archivée du seed garde l'ancienneté de sa
  création, au lieu de compter les jours écoulés — elle ne rougit plus 24 heures après chaque reconstruction de la base.

### `CRM-102` T1 à T4 — le connecteur MCP : son registre en base, son service, sa place dans la pile (décision 627)

*Migration `0090`, service `mcp/` et pile prouvés en développement de bout en bout (pgTAP, unitaires, intégration contre le vrai Keycloak, à travers le Caddy de la cellule, un vrai client MCP dans le navigateur). **Livré en production le 2026-10-21** (`85d8bb7b`, migration 90 appliquée par une fenêtre avec instantané ; `https://crm.mcp.lelabs.tech` répond, client LeLabs redéclaré) ; publié après le constat du responsable (`docs/PROD_MIGRATIONS.md` §2.14).*

- **Trois tables fermées à l'API** : les comptes qui se sont connectés au connecteur, la **matrice** de leurs droits
  (par espace, famille — structure, affaires, contacts, budgets, temps, objectifs, messagerie — et action — consulter,
  ajouter, modifier, supprimer), et le journal des appels, sans aucun argument.
- **`mcp_autorise`**, appelée sous l'identité de la personne : un superadministrateur franchit la matrice, tout autre
  compte doit y porter la case. Elle n'ouvre jamais ce que le CRM ferme.
- **Trois fonctions réservées au service** : l'inscription d'un compte (avec l'amorçage de la plateforme), son état
  (drapeau et matrice) et le journal d'un appel.
- **T2 — le service `mcp/`** (Python, FastMCP) : connexion par le SSO LeLabs avec la case « Stay signed in », admission
  des seuls comptes vérifiés, page « Droits en attente » ; chaque appel agit **sous l'identité de la personne** (la
  RLS du CRM s'applique), après le contrôle de la matrice ; un outil caché reste inconnu ; chaque appel est journalisé
  sans ses arguments. Un premier outil : la liste des espaces ouverts au connecteur.
- **T3 — le connecteur dans la pile** : un service Compose qui n'existe que configuré — toujours actif en développement
  sur `http://localhost:18490/mcp`, allumé en production par la seule variable `CRM_MCP_HOTE` (sinon éteint, sans aucun
  secret) — ; Caddy aiguille l'hôte du connecteur vers lui ; la page de consentement porte la charte P2Enjoy et ne
  charge plus rien d'un domaine tiers ; `proposer.sh --connecteur-mcp` propose l'hôte et la seconde route à la cellule.
- **T4 — la déclaration du client LeLabs** à remettre à l'administrateur du realm (`docs/SPEC-mcp.md` §3.2) : le client
  confidentiel du CRM, `lelabs-crm-serveur`, avec le retour du connecteur et `HORS_LIGNE=oui` ; la note d'intégration du
  SSO alignée sur la référence du service.

### `CRM-101` T1 à T4 — la plateforme et son superadministrateur : la base, la connexion, l'écran, le seed (décision 627)

*Migration `0089`, fonction `session`, écran et seed, prouvés en développement de bout en bout (pgTAP, unitaires, API, E2E aux quatre paliers, captures observées). **Livré en production le 2026-10-21** (`85d8bb7b`, migration 89 appliquée par une fenêtre avec instantané ; le drapeau du responsable amorcé à sa première connexion) ; publié après le constat du responsable (`docs/PROD_MIGRATIONS.md` §2.13).*

- **Un superadministrateur de la plateforme** : le porteur du rôle `admin` LeLabs, ou un drapeau en base, amorcé une
  seule fois à la première connexion d'une adresse listée dans `CRM_SUPERADMINS_INITIAUX`.
- **Les fonctions de la plateforme**, réservées aux superadministrateurs :
  - créer, renommer et supprimer un espace (suppression confirmée par son identifiant court) ;
  - poser, changer et retirer une appartenance (les droits fins de la personne dans l'espace partent avec elle) ;
  - inscrire et retirer une attente ;
  - accorder et retirer le drapeau (le dernier ne se retire pas) ;
  - lire le journal de chaque geste.
- **Un superadministrateur en base est admis sans appartenance** : il peut créer le premier espace.
- **T3 — l'écran « Plateforme »**, réservé aux superadministrateurs, avec son entrée dans la barre latérale :
  - **Espaces :** la liste, la création, et la fiche d'un espace (identité, membres et leur rôle, attentes, suppression
    confirmée par l'identifiant court) ;
  - **Superadministrateurs :** accorder et retirer le drapeau ;
  - **Journal :** chaque geste de la plateforme.
- **T2 — l'amorçage passe par la vraie connexion** : la fonction de session reçoit `CRM_SUPERADMINS_INITIAUX`
  (facultative) et la transmet ; en développement, le compte de démonstration « Sabine Plateforme » est amorcé à sa
  première connexion.
- **T4 — le seed amorce « Sabine Plateforme »** par une vraie connexion, sans espace de plus ; le manuel reçoit son
  chapitre 10 (« La plateforme : espaces, membres et superadministrateurs »). Un porteur du rôle `admin` LeLabs voit
  désormais l'entrée « Plateforme » dans la barre latérale.

### Correctif du 2026-10-12 — INC-273 (décision 626)

*Développement seulement : aucun code produit, aucune migration, rien à livrer.*

- **Le serveur de messagerie de développement ne bannit plus les services de la pile** : les preuves qui essaient
  volontairement un mot de passe faux ne coupent plus `mail-sync` ni Roundcube du serveur ; le bannissement reste actif
  pour toute autre origine.

### Correctif du 2026-10-12 — INC-272 (décision 625)

*Développement seulement : aucun code produit, aucune migration, rien à livrer.*

- **Le serveur de messagerie de développement accepte plusieurs campagnes de preuves par heure** : sa limite d'envoi
  par expéditeur et par destinataire passe de 25 à 1000 messages par heure, posée et relue par le provisionnement.

### Correctif du 2026-10-12 — INC-271 (décision 624)

*Preuves seulement : aucun code produit, aucune migration, rien à livrer.*

- **Les preuves de messagerie n'entrent plus en collision avec la veille de fond** : elles jugent leur contrat sur
  l'état, rendent chaque boîte et la base dans l'état trouvé (copies rangées et dossiers nés compris), et la preuve du
  premier contact du backfill s'exécute sur un exemplaire du service sans veille. Rejouées sous une veille accélérée à
  5 s comme à l'intervalle nominal, elles restent vertes et ne laissent rien derrière elles.

### `CRM-099` — Plusieurs coûts réels par ligne de coût, jusqu'à « Soldé »

*Décision 622. **Livré en production le 2026-10-11** (`7d819786`, migration 88 appliquée par une fenêtre avec instantané ;
les deux réels de production repris à l'identique) ; publié après le constat du responsable (`docs/PROD_MIGRATIONS.md` §2.12).*

- **Une ligne de coût reçoit plusieurs réels** — une facture, puis une autre —, chacun avec son montant, sa date et un
  libellé facultatif ; le réel de la ligne est leur somme, tenue par la base. Dans la fiche d'une affaire, les réels
  d'une ligne se déplient, se corrigent et se retirent ; le formulaire d'une ligne ne porte plus de réel.
- **La case « Soldé »** ferme une ligne quand toutes ses factures sont arrivées : elle quitte l'onglet « À saisir » ;
  soldée sans réel, elle vaut zéro. Une ligne soldée ne se modifie plus tant qu'on ne la décoche pas.
- **L'onglet « À saisir »** liste les lignes non soldées, montre ce qui est déjà saisi et ajoute un réel de plus au
  clavier ; le détail d'un budget dit quelles lignes sont soldées.
- **À la livraison**, chaque réel déjà saisi devient le premier réel de sa ligne, et ces lignes reviennent dans « À
  saisir » jusqu'à ce qu'on les solde.

### `CRM-098` — La saisie de temps et le coût du personnel

*Décision 621. **Livré en production le 2026-10-11** (`521b3f5d`, migration 87 appliquée par une fenêtre avec instantané) ;
**publié après le constat du responsable** — une version de coût, une journée saisie, le rapport relu
(`docs/PROD_MIGRATIONS.md` §2.11).*

- **Le temps passé et le coût du personnel, en base** (migration `0087`) : chaque membre saisit, en minutes, le temps
  passé par jour sur un track, un channel ou une affaire — un quart de journée vaut 1 h 45, une journée 7 heures, au plus
  par personne et par jour ; chaque personne a un coût par quart, versionné par date d'effet, qui ne se modifie pas et
  ne prend pas effet dans le passé ; le temps est valorisé par la version en vigueur le jour travaillé. Chacun ne lit que
  son temps et son coût, les administrateurs ceux de tous, et un administrateur peut saisir pour un membre.
- **L'écran « Temps »** (entrée de barre latérale après « Pilotage ») : la matrice de la semaine — chaque track, ses
  channels et les affaires qui portent du temps, une cellule par jour du lundi au dimanche, qui s'enregistre seule ;
  saisie au quart de journée, ou en heures au quart d'heure en cochant « En heures » sur la journée ; total du jour et
  de la semaine ; navigation de semaine en semaine ; ajout d'une affaire par recherche ; « Saisir pour » réservé aux
  administrateurs.
- **Le rapport mensuel** (onglet de l'écran « Temps ») : le temps du mois par track, channel et affaire, et son coût,
  par devise ; un administrateur choisit une personne ou « Toute l'équipe » ; le temps d'une personne sans coût défini
  est compté et dit « non valorisé ».
- **Réglages ▸ « Coût du personnel »** (administrateurs) : le coût d'un quart de chacun, son historique, une nouvelle
  version à partir d'une date, le retrait d'une version programmée.
- **Le coût du personnel à côté des coûts** : sous l'histogramme de l'écran de coûts d'un track, le temps et le coût du
  mois par channel ; dans la fiche d'une affaire, le temps passé et son coût. Un membre n'y lit que son propre temps,
  et l'écran le dit.
- **Démonstration et documentation** : le jeu de démonstration porte trois versions de coût — dont une augmentation
  programmée — et quatre semaines de temps, dont une journée en heures ; le manuel gagne son chapitre 5 undecies.

### `CRM-100` — Créer un channel depuis le track, et un workflow depuis le formulaire du channel

*Décision 623. Webapp seule : aucune migration, aucune variable, aucun droit changé (`docs/PROD_MIGRATIONS.md` §2.10).
**Livré en production le 2026-10-11** avec `CRM-098` (`521b3f5d`) ; publié après le constat du responsable (geste 3).*

- **« Nouveau channel » dans la barre d'onglets d'un track**, après les channels et avant « Coûts » : le formulaire
  s'ouvre en haut de la page, sans passer par les réglages ; **Créer** ouvre le tableau du nouveau channel, dont
  l'onglet paraît aussitôt ; **Annuler** ou **Échap** referment sans rien créer. Un track sans channel le dit et
  nomme cette commande (l'état vide ne renvoie plus à l'arborescence).
- **« Nouveau workflow » dans le formulaire de création d'un channel** — dans la vue du track comme dans
  l'arborescence : l'éditeur de workflows s'ouvre création ouverte, portée réglée sur le track ; un bandeau ramène
  ensuite au formulaire du channel, nom, identifiant et description conservés, le workflow créé — à la main ou par
  « Créer avec l'IA » — déjà choisi. Un workflow créé propre à un autre track est signalé comme non affectable.
- Le formulaire de channel est désormais un composant partagé entre l'arborescence et la vue du track ; une erreur de
  lecture de la liste des workflows y est dite, au lieu d'un blanc.
- **Corrigé avant toute livraison** : dans l'éditeur, le formulaire de création ne reprend plus le focus — ni ne perd
  la saisie — quand une relecture de la liste le remonte, par exemple après le workflow de départ posé depuis le guide.

### `CRM-097` — L'assistant IA de configuration (en cours : T1, le socle ; T2, créer un workflow ; T3, faire évoluer un workflow)

*Décisions 617, 618 et 620. **Livré en production le 2026-10-03** (`38237656`, migrations 83 à 86 appliquées par une
fenêtre avec instantané, fonction `ia` et webapp) ; **publié quand l'assistant répondra en production** : le serveur
LLM de LeLabs, qui refusait la cellule le 2026-10-03, l'autorise depuis — l'assistant répond « disponible » le
2026-10-11 — ; reste une première génération réelle, constatée par le responsable (`docs/PROD_MIGRATIONS.md` §2.9).*

- **Les suggestions de l'IA et leur historique**, en base (migration `0083`) : réservés aux administrateurs ;
  une suggestion se corrige, se fait revoir, s'abandonne ; rien n'entre dans la configuration avant son
  acceptation, qui viendra avec T2.
- **Le service de l'assistant** (fonction `ia`) appelle le serveur Ollama de LeLabs côté serveur — la clé ne
  quitte jamais la pile — et met chaque proposition du modèle en forme, clés normalisées ; ses défauts — une
  seule étape initiale, transitions et règles cohérentes — sont relevés par la base, conservés et nommés,
  jamais corrigés en silence. Sans clé, l'assistant se déclare indisponible et rien d'autre n'est empêché.
- **Pour les développeurs** : un simulateur Ollama local (`ollama-simule`) sert les preuves ; le vrai serveur
  n'est appelé par aucune campagne. `IA_SERVEUR_REEL=1` active un contrôle facultatif contre lui.
- **T2 — accepter une suggestion crée le workflow entier** (migration `0084`) : en un seul geste revalidé par la
  base, le workflow, ses nouveaux nœuds de catalogue, ses étapes, transitions, champs — clés de choix dérivées
  des libellés —, règles de visibilité et exigences. Une proposition qui porte des défauts n'est pas acceptée.
- **T2 — la base juge seule les défauts d'une proposition**, qu'elle vienne du modèle ou d'une correction à la
  main : vingt-neuf règles, écrites une fois ; une correction est refusée pendant une génération.
- **T2 — une génération échouée se reprend** sans réécrire de consigne ; une suggestion abandonnée pendant une
  génération n'en reçoit pas le résultat.
- **T2 — « Créer avec l'IA » dans l'éditeur de workflows** : décrire le workflow voulu, attendre la suggestion —
  l'écran dit l'attente —, la relire avec ses défauts, la corriger à la main (noms, natures, probabilités, étape
  initiale, transitions, champs, visibilités, exigences ; un retrait emporte ce qui en dépend), la faire revoir
  par une consigne, puis l'accepter — le workflow créé devient le workflow choisi — ou l'abandonner. Les
  suggestions en revue sont listées sous les workflows, conservées et partagées entre administrateurs ; les
  autres membres reçoivent le refus du serveur. Le jeu de démonstration en porte une.
- **Corrigé avant toute livraison** : un workflow créé par une acceptation, ou le profil d'un administrateur qui
  avait décidé une suggestion, ne pouvaient plus être supprimés — le gel des suggestions décidées refusait
  l'effacement du lien.
- **T3 — accepter une suggestion sur un workflow existant le fait évoluer** (migration `0086`,
  l'assistant et l'écran) : étapes, transitions et champs ajoutés, modifiés ou
  retirés ; les affaires d'une étape retirée vont à la destination choisie, jamais devinée ; un champ retiré est
  archivé, jamais supprimé ; la version d'avant est gardée comme point de retour, qui se restaure. Une suggestion
  sur un workflow modifié entre-temps est refusée : il faut la relire. La restauration d'une version et
  l'acceptation partagent désormais le même code.
- **T3 — l'assistant fait évoluer les étapes, les transitions ou les champs d'un workflow** : il reçoit le workflow
  tel qu'il est et le nombre d'affaires de chaque étape — rien d'autre des affaires —, et rend le workflow cible
  entier, en proposant au besoin où vont les affaires d'une étape retirée.
- **T3 — « Suggérer » dans l'éditeur de workflows**, en tête des étapes, des transitions et des champs : la demande
  s'ouvre dans la colonne du workflow, qui reste visible ; la relecture montre ce qui serait ajouté, modifié ou
  retiré, et, pour chaque étape retirée qui porte des affaires, leur nombre et le choix de leur destination — jamais
  devinée. Après l'acceptation, le workflow et ses versions sont relus et l'annonce nomme le point de retour.
  Le jeu de démonstration porte une suggestion de ce genre sur le workflow par défaut, à relire.

### Correctif du 2026-09-30 — INC-262 (décision 614)

*Livré en production le 2026-09-30 (`09d3abcc`, webapp seule) ; publié quand le responsable aura constaté
la pose d'un bloc sur son canevas.*

- **Poser un bloc d'objectif ne demande plus de le chercher.** « Poser un bloc » place le repère sur la
  première place libre de la partie visible du canevas, sans le faire défiler ; le repère suit la souris,
  et toute la partie visible reçoit le clic. Il partait d'un point fixe, par-dessus le premier bloc.
- **Le bloc posé est aussitôt désigné** : sa fiche s'ouvre à la place de celle du bloc précédent, le focus
  entre dans son titre, sélectionné — la frappe le remplace, `Entrée` l'enregistre.
- **Le bloc qu'on travaille passe devant les autres** : celui dont la fiche est ouverte, et celui qu'on
  déplace ou redimensionne. L'ordre de tabulation reste celui de la lecture.
- **Pendant la pose, un clic sur un bloc existant pose seulement** ; il ouvrait en plus la fiche du bloc
  cliqué.

### Déployé en production, 2026-10-03

Cellule Spark `crm`, révision `38237656`, fenêtre de migration après l'instantané de VM confirmé par le responsable :
le registre applique les seules migrations **83 à 86** — « 4 fichier(s) appliqué(s) avec succès » —, puis
`./runProd.sh --spark` et la reconstruction explicite de `mail-sync`. **Vérifié** : `verifier.sh` 26 contrôles sans
anomalie ; registre relu en lecture seule — **86** lignes, les empreintes des 83 à 86 égales à celles du dépôt livré ;
les fonctions de `CRM-097` présentes, la clé `workflow_steps_workflow_id_node_id_key` ajournable (INC-270) ; l'image de
`mail-sync` porte le verrou par compte (INC-266). La fonction `ia` répond par la route publique ; l'assistant lui-même
n'est pas encore publié (section « Non publié »).

#### Correctif du 2026-10-03 — INC-270 (décision 620)

*Migration **86**, appliquée le 2026-10-03 avec celles de `CRM-097`.*

- **Restaurer une version peut renvoyer des affaires vers une étape que la restauration rétablit.** Choisir, pour
  les affaires d'une étape retirée, une étape que la version fait revenir — l'écran de restauration le propose —
  échouait avec un refus du serveur ; seules les étapes encore présentes pouvaient être choisies. C'est aussi ce qui
  permet d'annuler l'acceptation d'une suggestion de l'IA qui a retiré une étape occupée.

#### Correctif du 2026-10-03 — INC-268 (décision 619)

*Migration **85**, appliquée le 2026-10-03.*

- **Un espace de travail se supprime en entier**, workflows, catalogue, affaires, coûts et séquences compris : la
  suppression échouait dès qu'un workflow portait des étapes (déjà constaté par INC-039, puis contourné). Supprimer
  directement un objet encore employé — un nœud qu'une étape vise, un budget qui porte des dépenses, un modèle
  qu'emploie une séquence… — reste refusé, comme avant.

#### Correctif du 2026-10-03 — INC-266 (décision 619)

*`mail-sync` reconstruit dans la cellule le 2026-10-03 : son image datait du 2026-09-23.*

- **Une boîte de réception n'est plus relevée deux fois à la fois.** La relève de fond et une relève demandée
  pouvaient traiter la même boîte en même temps : après le renommage d'un track, la seconde retentait le renommage
  déjà fait et écrivait à tort un refus (`folder_rename_refused`) dans le journal du service — le dossier, lui, était
  bien renommé. Les relèves d'une même boîte se suivent désormais.

### Déployé en production, 2026-10-01

Cellule Spark `crm`. Livraisons successives : `CRM-094` et INC-254 le 2026-09-28 (`99c12a26`, migration 80),
INC-255 et `CRM-095` le 2026-09-29 (`4a6ff092`, puis `796aa3c1`, migration 81), et `CRM-096` le 2026-10-01
(`2ff0c703`, migration 82, fenêtre avec instantané). **Vérifié** : `verifier.sh` 26 contrôles sans anomalie
après chaque livraison ; le registre de production relu — 82 fichiers inscrits en adoption, empreintes égales
à celles du dépôt livré, table introuvable par l'API publique ; les gestes du responsable constatés en base,
en lecture seule — le workflow de départ « Cycle commercial » posé le 2026-09-28, et huit affaires créées
depuis l'écran du 2026-09-29 au 2026-09-30, toutes entrées par l'étape initiale de leur workflow.

#### `CRM-096` — Le registre des migrations

*Décision 616 (INC-264). Migration **82** appliquée le 2026-10-01 par une fenêtre avec instantané ; le
registre de production porte les 82 fichiers aux empreintes du dépôt livré.*

- **La table du registre**, `app.migrations_appliquees` (migration `0082`) : une ligne par migration
  appliquée, avec l'empreinte SHA-256 de son fichier. Aucun rôle de l'API n'y accède.
- **Le runner n'applique plus que les migrations qui manquent** à la base, chacune inscrite dans la
  transaction de son application. Il **refuse**, avant d'appliquer quoi que ce soit, une migration déjà
  appliquée puis modifiée, une migration inscrite absente du dépôt, et une migration insérée avant la
  dernière appliquée. Une base sans registre est adoptée : tout est rejoué une dernière fois, puis inscrit.
  Il rejouait jusqu'ici les 81 fichiers à chaque fenêtre, production comprise.
- **Pour les développeurs** : une migration appliquée ne se corrige plus en place — sa correction est une
  migration nouvelle ; `./resetMe.sh` reconstruit la base locale pendant la mise au point. Les harnais qui
  restaurent la base par le runner vident d'abord le registre de développement.

#### `CRM-095` — Créer une affaire depuis le board

*Décisions 609, 611 et 612. Migration **81** appliquée le 2026-09-29 (`docs/PROD_MIGRATIONS.md` §2.8).*

- **Le geste serveur de création d'une affaire** : fonction `public.creer_affaire` (migration `0081`),
  avec le titre seul ; l'affaire naît à l'**étape initiale** du workflow de son channel — règle que rien
  ne tenait jusqu'ici. La base refuse un channel archivé ou à la corbeille, un workflow sans étape
  initiale, un titre blanc, et quiconque ne peut pas écrire le channel (T1).
- **« Nouvelle affaire »** en tête de la barre du tableau d'un channel et de la barre de filtres de sa
  vue liste ; la colonne vide de l'étape initiale porte **« Créer une affaire »**. Un formulaire dans la
  page, le titre seul ; la fiche s'ouvre sur l'affaire créée. Au clavier : `Entrée` crée, `Échap` referme.
  Les refus s'écrivent sous le champ sans effacer la saisie, et celui d'un workflow sans étape initiale
  mène à l'éditeur de workflows (T2).
- **Le guide de démarrage mène au board du premier channel** — « Ouvrir le board et créer l'affaire » —
  dès qu'un channel existe, là où il menait à l'arborescence, d'où rien ne menait à un board (T3,
  INC-256).
- **Les états vides disent où se fait le geste** : un channel sans affaire désigne « Nouvelle affaire » ;
  un track sans channel désigne « Nouveau channel » et mène à l'arborescence ; un workflow sans étape mène
  à l'éditeur ; une affaire dans un espace sans contact mène au carnet. Ils disaient « par l'API » ou
  « non livré » (T2 bis et T2 ter, INC-258 et INC-259).
- **La saisie du motif d'un déplacement dit qu'il est conservé** dans l'historique de l'affaire, ce que
  le serveur fait ; elle disait le contraire (INC-259).
- **La recherche de l'en-tête se referme quand on la quitte au clavier** (`Tab`, `Maj+Tab`), au lieu de
  rester ouverte par-dessus les onglets (INC-260).

#### Correctif du 2026-09-29 — INC-255 (décision 609)

- **Le canevas d'objectifs montre aussitôt ce qu'on écrit sur un bloc qu'on vient de poser** : le channel
  visé reste choisi et sa pilule paraît sur le bloc, un titre écrit le renomme ; de même, la direction
  corrigée d'une flèche qu'on vient de tracer. Tout était enregistré, mais ne s'affichait qu'après
  rechargement — « la sélection ne persiste pas ».

#### Correctif arbitré le 2026-09-28 — INC-254 (décision 608)

- **La barre latérale suit l'administration de l'arborescence** : un track créé, renommé, recoloré,
  réordonné, archivé, désarchivé ou mis à la corbeille — ou restauré depuis la corbeille — y paraît, y
  change ou la quitte sans rechargement. Elle écrivait « Aucun track » après la création du premier
  track tant qu'on restait dans les réglages. La mise à jour garde l'ancienne liste affichée : aucun
  clignotement.

#### `CRM-094` — Démarrer un espace neuf : le workflow de départ et le guide flottant

*Décisions 606 et 607. Migration **80** appliquée le 2026-09-28 (`docs/PROD_MIGRATIONS.md` §2.7).*

- **Un espace neuf peut enfin recevoir son premier channel.** Il n'avait ni workflow ni nœud de
  catalogue — le workflow par défaut ne venait que du jeu de démonstration —, et un channel exige un
  workflow. Un administrateur pose désormais, depuis le guide de démarrage, le **workflow de départ**
  en un geste : « Cycle commercial », sept étapes, onze transitions, puis modifiable dans l'éditeur.
  Fonction `public.creer_workflow_de_depart` (migration `0080`), réservée aux administrateurs et
  refusée par la base à tout autre rôle (T1).
- **Le guide compte six étapes**, le workflow avant le channel. Un workflow déjà présent n'est pas une
  erreur : l'étape passe à « Fait » et l'annonce le dit (T2).
- **Le formulaire « Nouveau channel » sans workflow affectable mène à l'éditeur de workflows**, et
  l'éditeur ne dit plus d'un catalogue vide que « tous ses nœuds sont déjà des étapes » : il dit qu'il
  est vide, et mène au catalogue (T2).
- **Pour un administrateur, le guide suit sur toutes les pages** : une pastille en bas à droite,
  « Démarrage · 2 sur 6 », qui s'ouvre en panneau non modal. Suivre l'un de ses liens ne le referme
  plus, la progression est re-mesurée à chaque page, `Échap` le referme ; sa forme est retenue pour
  la session seulement (T3).
- **L'écran ouvert sous le panneau se met à jour** quand le workflow de départ est posé : éditeur de
  workflows, catalogue de nœuds, formulaire de channel ouvert — dont la saisie est conservée (T2).

### Déployé en production, 2026-09-27

Cellule Spark `crm`, révision `f99a9b32` : `OIDC_CLIENT_SECRET` posé à la même valeur AVANT la livraison,
`functions` recréé (`docs/PROD_MIGRATIONS.md` §2.6). Vérifié : `verifier.sh` 26 contrôles sans anomalie,
connexion réelle du responsable le 2026-09-27 à 22:14 UTC.

#### Déploiement

- **Le secret du client LeLabs se lit sous `OIDC_CLIENT_SECRET`**, le nom commun à toutes les intégrations
  du SSO (décision 604) ; `SSO_OIDC_CLIENT_SECRET` n'est plus lu. Un `.env` de développement antérieur
  reçoit le nouveau nom à la même valeur au prochain `./runDev.sh`. En production, la variable doit être
  posée AVANT la livraison (`docs/PROD_MIGRATIONS.md` §2.6).

### Déployé en production, 2026-09-26

Cellule Spark `crm`, révision `e81d01a4`, livrée par les seules adresses IP : aucune migration, aucune
variable (`docs/PROD_MIGRATIONS.md` §8). `scripts/spark/verifier.sh` : 26 contrôles, aucune anomalie.

#### Correctif arbitré le 2026-09-26 (décision 603)

- **La case « Afficher les affaires en sommeil » mesure 24 px**, comme toute case du produit : elle en
  mesurait 16, sous la taille que le design system fixe (INC-253).

#### Déploiement

- **Les scripts du poste joignent la cellule par ses adresses IP, jamais par un alias** (décision 603) :
  `SPARK_SSH_HOTE` porte l'IP de la cellule et devient obligatoire — un nom d'hôte est refusé avant
  tout ssh —, `SPARK_SSH_REBOND` porte `utilisateur@IP` du rebond, passé par `-J`.

### Déployé en production, 2026-09-25

Cellule Spark `crm`, révision `d58eb9a7`, webapp seule : aucune migration, aucune variable (`docs/PROD_MIGRATIONS.md`
§8). Vérifié en production : quatre adresses ouvertes sans session — la racine, `/ma-journee?qui=tous`, le
board d'un channel et `/contacts` — mènent à `/connexion`, sans navigation ni en-tête.

#### `CRM-092` T9 — Aucune page sans session

- **Toute adresse du CRM ouverte sans session mène à l'écran de connexion**, qui ramène à l'adresse
  demandée — paramètres compris — une fois la connexion faite. Un visiteur anonyme ne voit plus la
  coquille : ni menus, ni écrans vides, ni « Se connecter » dans l'en-tête. Relevé en production le
  2026-09-24 ; aucune donnée ne fuyait, la base refusant tout à l'anonyme, mais l'accès est réservé
  aux personnes inscrites (décision 601).
- Seules `/connexion` et l'URL de retour du SSO restent publiques ; pendant la restauration de la
  session, seul l'écran de chargement est rendu.
- Les preuves d'interface qui naviguaient sans session se connectent désormais, et le manuel ne décrit
  plus de parcours anonyme.

### Déployé en production, 2026-09-24

Cellule Spark `crm`, révision `03dd22f0` (`docs/PROD_MIGRATIONS.md` §2.5 et §8). Aucune entrée n'avait
encore été publiée : le premier déploiement du 2026-09-23 n'avait pas pu vérifier la connexion, que
`CRM-092` apportait. Tout ce qui suit est actif et vérifié en production depuis la connexion réelle du
responsable.

- **Opérations de déploiement** : client confidentiel `lelabs-crm-serveur` déclaré chez LeLabs et son
  secret saisi dans la cellule ; `SSO_OIDC_CLIENT_ID` importé en console ; instantané de VM ;
  **migrations 74 à 79 appliquées** ; pile redémarrée, Kong, Caddy et `functions` recréés ; **GoTrue et
  ses gabarits retirés** ; espace `crm` vide et profil du compte invité supprimés, puis attente
  administratrice de `martino@p2enjoy.studio` réinscrite ; notes du Spark reproposées.
- **Vérifié** : webapp `200` construite avec `lelabs-crm-serveur`, `/auth/v1/health` `404`, échangeur `204`
  sans session, sonde du client `302` avec PKCE exigé ; connexion réelle par LeLabs — attente consommée,
  profil et appartenance `admin` créés, une session serveur au jeton chiffré.
- Le client public `lelabs-crm` a été supprimé du realm avant le déploiement (décision 598).

#### Déploiement

- **`proposer.sh --demandes-seules` lit les valeurs de la cellule entre guillemets**, comme le plan de
  contrôle les écrit : un émetteur déjà juste n'est plus redemandé, et un secret réduit à `""` est
  demandé au lieu d'être tenu pour posé (décision 599).

#### Correctifs arbitrés le 2026-09-24 (décisions 592 et 594)

- **« Ma journée » n'annonce plus une portée avec le total d'une autre** (INC-189). Au clic sur « Tout
  l'espace de travail », l'écran rendait un instant la nouvelle portée avec les affaires de l'ancienne,
  et un lecteur d'écran pouvait entendre un total faux ; il rend désormais le chargement.
- **Un geste posé sur le canevas d'objectifs juste après son chargement n'est plus perdu** (INC-189) :
  un redimensionnement au clavier pouvait, sur un poste chargé, n'être jamais enregistré.
- **Le jeu de démonstration de « Ma journée » suit le jour local** (INC-248) : la section
  « Aujourd'hui » n'est plus vide entre minuit local et minuit UTC ; le seed honore `TZ`.
- **La mention de lecture seule des objectifs retrouve son fond, et les mentions des préférences de
  notification s'alignent sous leur libellé** (INC-231).
- **Preuves** : trois preuves attendent un signal observable au lieu d'une lecture instantanée, et
  toute exécution rouge de `npm run test:unit` laisse son journal dans `e2e/output/journaux-unitaires/`,
  quel que soit le harnais qui l'a lancée.

#### `CRM-092` — Le SSO, seule source d'identité (tranches T1 à T8)

Décision du responsable (décisions 578 et 579) : le SSO LeLabs devient la **seule** source d'identité
du CRM, en développement comme en production ; GoTrue et la connexion par mot de passe quittent la
pile. Contrat : `docs/SPEC-session-sso.md`.

- **On ne se connecte plus qu'avec LeLabs** (tranche T5). L'écran de connexion n'a plus qu'une
  action, « Se connecter avec LeLabs » : plus de champ, plus de mot de passe dans le CRM.
- **Un accès en attente se dit comme tel.** Une personne dont l'adresse n'est pas encore vérifiée chez
  LeLabs, dont le compte LeLabs n'est pas encore vérifié par un administrateur, ou qu'aucun espace
  n'attend voit un message « Accès en attente » qui nomme son adresse et dit quel geste manque — sur
  une surface distincte d'un refus.
- **La session tient au navigateur, pas à l'onglet.** Un rechargement ou un nouvel onglet retrouvent
  la session ; elle se prolonge d'elle-même, et un droit retiré — rôle `verified` chez LeLabs,
  appartenance à l'espace — ferme l'accès au plus tard cinq minutes après. Une session close chez
  LeLabs ramène à l'écran de connexion, qui dit pourquoi. « Se déconnecter » ferme la session du CRM,
  pas celle de LeLabs.
- **Le jeu de démonstration naît par LeLabs** (tranche T4). Le seed ne crée plus de compte : il inscrit
  les personnes attendues par l'espace et les connecte par la vraie connexion LeLabs ; l'attente
  d'`attendu@`, que LeLabs n'a pas vérifié, reste en place. Les preuves obtiennent leurs jetons de la
  même façon, et créent leurs personnes de passage dans le LeLabs de développement. Au démarrage,
  `./runDev.sh` ne rappelle plus de mot de passe pour la webapp : seul celui du LeLabs de
  développement existe, lu dans son realm.
- **L'amorçage d'un espace de production n'inscrit plus qu'une attente** administratrice : la personne
  devient administratrice à sa première connexion LeLabs.
- **Les administrateurs de LeLabs administrent le CRM** (tranche T8, décision 597). C'est une règle de
  tout le domaine `lelabs.tech` : qui porte le rôle d'administration de LeLabs entre sans être inscrit
  et administre chaque espace ; retiré chez LeLabs, ce droit tombe dans les cinq minutes. Rien n'est
  écrit dans les espaces : le droit est porté par la session. Aucune application n'est accessible
  sans compte vérifié par LeLabs, ce que le CRM exigeait déjà. Migration 79.
- **GoTrue a quitté la pile** (tranche T6, décisions 589 et 590). Plus de service d'authentification
  propre, ni ses gabarits de courriel, ni Inbucket, qui ne recevait que ses courriels ; plus aucune
  variable d'inscription, de mot de passe ou de relais SMTP. `/auth/v1/*` répond 404, y compris
  derrière Caddy. La migration `0077_retrait_gotrue.sql` retire le trigger qui créait un profil pour
  chaque compte GoTrue : un profil ne naît plus que de la première connexion LeLabs admise. Les
  tables du schéma `auth` restent, inertes. `scripts/verify-auth.sh` est retiré avec son objet, et
  `docs/SPEC-auth.md` n'est plus qu'un renvoi vers `docs/SPEC-session-sso.md`.
- **Un espace neuf n'empêche plus d'entrer** (correctif INC-249, décision 593). Une personne attendue
  avec un autre rôle qu'administrateur dans un espace dont l'administrateur ne s'est pas encore
  connecté faisait échouer toute sa connexion, autres espaces compris. Son attente reste désormais en
  place, elle entre là où elle le peut, et l'écran lui dit « Un espace du CRM vous attend […], mais son
  administrateur ne s'y est pas encore connecté ». Migration `0078_admission_patiente.sql`.
- **La reprise en production est écrite** (tranche T7, `docs/PROD_MIGRATIONS.md` §2.5) : treize gestes
  ordonnés, du client confidentiel à la connexion réelle, avec retour arrière. Caddy porte désormais un
  label de révision de ses routes, comme Kong, pour être recréé quand elles changent — sans lui, la
  production aurait continué de relayer `/auth/v1/*`.
- **Reposer les demandes à une cellule en service** : `scripts/spark/proposer.sh --demandes-seules`
  propose le client serveur et la demande de son secret, sans tirer aucun secret, et nomme les
  anciennes variables de GoTrue restées inertes dans la cellule.
- **Plus aucun jeton sur l'appareil** (tranche T3 bis, décision 586) : le CRM est un client
  **confidentiel** de LeLabs. Le navigateur remet le code de connexion à l'échangeur de session, qui
  l'échange avec le secret du client, garde le jeton de rafraîchissement **chiffré** en base
  (`0076_sessions_serveur.sql`) et ne rend qu'un jeton interne, gardé en mémoire, et une poignée
  opaque dans un cookie `httpOnly`, `SameSite=Strict`.

- **La base sait lire un jeton sans GoTrue** : `0074_revendications_du_jeton.sql`, exécutée sous
  `supabase_admin`, pose `auth.uid()` et ses trois sœurs sous la forme que GoTrue installait. Mesuré :
  sur une base neuve sans GoTrue, `auth.uid()` rendait `NULL` et toute la RLS aurait tout refusé.
- **Un profil peut naître d'un `sub` LeLabs** : `0075_identite_sso.sql` retire la clé
  `profiles.id → auth.users`, crée les **attentes d'un espace** (`workspace_invitations` : une adresse
  et un rôle, gérés par les administrateurs de l'espace, sans mise à jour) et la fonction
  `ouvrir_session_sso`, réservée à la clé de service, qui changera une attente en appartenance à la
  première connexion LeLabs vérifiée.
- **Preuves** : suite pgTAP `0069_identite_sso.test.sql` (58 assertions) ; harnais de l'unité
  `scripts/verify-session-sso.sh` (16 vérifications, dont la base neuve sans GoTrue et quatre
  dégradations détectées) ; trois suites historiques révisées, jamais retirées.
- **Production** : migrations 74 à 78 en attente, et un nouveau client confidentiel
  `lelabs-crm-serveur` à déclarer chez LeLabs avec son secret `SSO_OIDC_CLIENT_SECRET`, à n'appliquer
  qu'avec la reprise complète de `CRM-092` (`docs/PROD_MIGRATIONS.md` §2.3, §3).
- **Le LeLabs de développement est préchargé** (tranche T2) : les comptes de démonstration y ont leur
  identifiant stable comme identité SSO, les rôles par défaut du LeLabs réel, et **le même mot de passe
  que le reste du développement, `SeedDev2026Local`** — `SsoDev2026Local` disparaît. Deux comptes
  s'ajoutent pour démontrer les attentes : `attendu@` (pas encore vérifié par LeLabs) et
  `adresse-non-verifiee@`.
- **L'échangeur de session existe** (tranche T3) : `POST /functions/v1/session` reçoit le jeton
  d'accès LeLabs, le vérifie — algorithme asymétrique seul, clés relues à chaque échange et suivies
  en rotation, émetteur, application, échéance —, exige une adresse vérifiée et le rôle `verified`,
  rattache les attentes, et rend un jeton interne de 300 s au plus, jamais au-delà du jeton LeLabs,
  que PostgREST, Realtime et Storage acceptent. Refus nommés : `jeton_refuse`,
  `adresse_non_verifiee`, `attente_verification`, `attente_espace`. Révisé par la tranche T3 bis : il
  porte désormais trois gestes — ouvrir par le code, prolonger et fermer par la poignée.
- **La clé de signature n'atteint que l'échangeur** : le conteneur des fonctions la reçoit, mais le
  service principal ne la remet qu'au worker `session`.

#### `CRM-091` — Se connecter avec LeLabs

- **Une seconde façon d'entrer**, sous le formulaire de connexion : « Se connecter avec LeLabs »
  mène à la page de connexion du SSO `oauth.lelabs.tech` et revient dans le CRM, à l'adresse d'où
  l'on était parti. Le mot de passe reste possible.
- **Le SSO prouve une identité, le CRM décide de l'accès.** Un compte LeLabs n'ouvre le CRM que si
  un compte y existe à la même adresse et que cette adresse est vérifiée ; c'est le serveur qui en
  juge. Les rôles du SSO ne donnent aucun droit dans le CRM.
- **Une invitation peut s'accepter par le SSO**, comme par le lien du courriel.
- **Chaque refus a son message** : aucun compte correspondant, connexion annulée, retour non
  vérifiable, serveur injoignable.
- **Rien n'est conservé sur l'appareil** au-delà de l'onglet, et les jetons du SSO ne sont jamais
  gardés.
- **En développement, un LeLabs local** reproduit le SSO réel — mêmes règles, comptes alignés sur la
  démonstration.

#### `CRM-090` — La production sur la cellule Spark « crm »

- **Un troisième assemblage, pour la cellule qui accueillera la production** : Caddy y sert en
  clair derrière la Forge, qui porte le certificat ; un stockage objet interne remplace le S3
  externe, pour que les sauvegardes emportent les pièces jointes ; chaque service a une limite
  mémoire, la pile entière tenant dans environ 1 Gio mesuré.
- **Aucun fichier de configuration écrit sur la cellule** : `./runProd.sh --spark` reconstruit
  l'environnement depuis les variables et les secrets posés par la console du plan de contrôle, et
  le soumet aux mêmes gardes que toute production.
- **Le premier déploiement fonctionne enfin** : sur une base vierge, la pile ne démarrait pas avant
  ses migrations, et les migrations supposaient la pile démarrée. `--premier-deploiement` démarre ce
  qu'il faut, mesure que la base est vierge, migre, puis démarre tout — et refuse une base peuplée.
- **`scripts/spark/livrer.sh` livre depuis un poste** une révision poussée, webapp construite pour la
  cellule ; **`scripts/spark/proposer.sh`** propose au propriétaire du Spark les variables, les
  secrets — tirés dans la cellule, jamais affichés — et la route, **en `tls`** : une route `clair`
  n'est publiée qu'en `http://`. `--route-seule` la repropose quand des secrets sont en service.
- **Les routes de Caddy relaient désormais `/functions/v1/`**, comme Kong le déclare depuis
  `CRM-016` ; elles vivent dans un fragment partagé par les deux Caddyfile.
- **MinIO se tire de `quay.io`** : son dépôt Docker Hub n'existe plus, et la pile de développement
  ne démarrait plus sur un poste neuf.
- **Realtime tourne dans la cellule sur une image dérivée**, construite sur le poste qui livre :
  l'image d'origine attribue des fichiers à un identifiant d'utilisateur que la cellule ne sait pas
  représenter, ne pouvait pas y être installée, et lançait ses migrations sous ce même compte. La
  dérivée renumérote ce compte, sans rien changer d'autre.

#### `CRM-066` — « Pilotage » : les étapes sans affaire, nommées (tranche 3 c)

- **Sous les tableaux, l'écran nomme les étapes du catalogue où aucune affaire ne se tient** — « Aucune
  affaire active aux étapes Signature et Perdu. », dans l'ordre du catalogue. C'est la lecture la
  plus utile sous une portée restreinte : elle dit **où est le trou** du chemin.
- **Jamais une ligne « à zéro ».** Un zéro aurait affirmé une mesure que l'écran n'a pas faite, et il
  aurait fallu le poser dans une devise qu'aucune affaire ne porte à cette étape.
- **Une étape archivée n'y figure pas** : elle n'est plus une étape du chemin, et la nommer « sans
  affaire » inviterait à y en remettre une.

#### `CRM-066` — « Pilotage » : choisir la portée mesurée (tranche 3 b)

- **Un champ « Portée » en tête de l'écran** : tout l'espace de travail, un track entier, ou un
  channel. Les options sont groupées par track, et chacune nomme le sien — « Studio web — tout le
  track », « Studio web — Refonte de site ».
- **Changer de portée ne recharge rien.** Les tableaux, les deux nombres de tête et les mentions se
  replient instantanément : l'écran a lu une seule fois, et la portée ne fait que choisir ce qu'il
  additionne.
- **L'adresse porte le choix et se partage** — `/pilotage?track=studio-web&channel=refonte`. Les
  deux clés sont nécessaires pour un channel : un nom court de channel n'est unique qu'à
  l'intérieur de son track.
- **Une adresse que l'écran ne sait pas résoudre ne provoque aucune erreur** : il retombe sur la
  portée la plus large qu'il a comprise, et le champ affiche celle qui est réellement appliquée.
  Rien ne dit si le nom tapé existe ailleurs — ce serait renseigner sur ce que les droits ferment.
- **Une portée sans affaire garde son champ**, pour qu'on puisse en choisir une autre sans repasser
  par l'adresse.
- **Le sélecteur n'ouvre aucun droit** : on ne s'y voit offrir que ce qu'on lit déjà, et forcer une
  portée dans l'adresse ne rend rien de plus.

#### `CRM-066` — l'écran « Pilotage » : votre portefeuille en une page (tranche 3 a)

- **Une nouvelle entrée dans la barre latérale, « Pilotage »**, entre « Coûts » et « Ma journée ».
  Les deux premières lectures agrégées du produit sont désormais voisines : ce que l'espace de
  travail a coûté, et ce qu'il peut rapporter.
- **En tête d'écran, les deux nombres qu'on vient chercher** : le **prévisionnel pondéré**, par
  devise, et le **taux de conversion des affaires décidées**, accompagné de son compte en toutes
  lettres — « 7 gagnées sur 8 décidées ». Un pourcentage seul ne dit pas sur combien il porte.
- **En dessous, l'entonnoir** : une ligne par étape, dans l'ordre de vos boards, avec le nombre
  d'affaires qui s'y tiennent, leur montant et leur montant pondéré. Une colonne « Genre » dit si
  l'étape est ouverte, gagnée ou perdue — c'est elle qui explique pourquoi « Livré » ne compte pas
  dans le prévisionnel.
- **Ce que l'écran dit et qu'un total tait** : « n affaire(s) sans montant renseigné » et
  « n affaire(s) sans probabilité renseignée », dès qu'il y en a. Sans ces deux phrases, un
  prévisionnel bas se lirait comme un portefeuille pauvre alors qu'il est mal renseigné.
- **Vos nombres sont les vôtres.** L'écran écrit sous les tableaux que ses totaux ne portent que sur
  ce que vous avez le droit de lire, et qu'un collègue aux droits différents en lit d'autres sur les
  mêmes données. Mesuré : 381 042,50 € pour l'administratrice, 344 892,50 € pour la lectrice, un
  écart de 36 150,00 € qui est exactement ce qui lui est fermé — et jamais signalé, car le signaler
  le divulguerait.
- **Les devises ne se mélangent pas** : un tableau par devise, jamais un total commun, faute d'un
  taux de change que le produit ne connaît pas.
- **On n'y écrit rien, et rien n'y est cliquable** : cet écran mesure. Les probabilités se saisissent
  là où elles l'ont toujours été — au catalogue, dans l'éditeur de workflows, sur la fiche d'une
  affaire.
- **Deux chapitres de manuel** : « L'entonnoir de conversion » et « Le prévisionnel pondéré et le
  taux de conversion ».
- **Ce qui reste dû, et qui est écrit plutôt que tu** : le filtre par track ou par channel, et
  l'affichage des étapes où aucune affaire ne se tient.

#### `CRM-066` — le produit sait enfin ce que vaut son portefeuille (tranche 2 a)

- **Une probabilité qu'on vous fait saisir depuis longtemps se met à servir.** Les écrans
  d'administration permettent de poser une probabilité par défaut sur une étape du catalogue, de la
  surcharger pour un workflow, puis pour une affaire précise. Jusqu'ici, **rien** ne relisait ces
  trois valeurs : le produit les demandait sans jamais en faire un nombre.
- **Ce que le serveur sait désormais rendre** : pour chaque étape du parcours, combien d'affaires
  actives s'y tiennent, pour quel montant, et pour quel montant **pondéré** — le montant multiplié
  par la probabilité de l'emporter. Le tout par channel et par devise, en une seule demande.
- **Chacun voit son propre portefeuille, et pas celui des autres.** Le total est calculé sous
  l'identité de la personne qui le demande : une affaire dont un channel vous est fermé n'entre pas
  dans votre total. Un chiffre qui l'inclurait la révélerait par soustraction. Mesuré sur les
  données de démonstration : l'administratrice voit 39 affaires et un prévisionnel de 333 715,00 €,
  la lectrice 35 affaires et 297 565,00 € — la même demande, deux réponses justes.
- **Une affaire sans montant ne compte pas pour zéro**, et une affaire dont personne n'a estimé les
  chances non plus : les deux sont comptées **à part**, pour qu'un prévisionnel bas ne se lise pas
  comme un portefeuille pauvre alors qu'il est simplement mal renseigné.
- **Une affaire mise en sommeil reste au portefeuille.** Demander le silence sur une affaire ne la
  fait pas disparaître d'un total — c'est la différence avec la liste des affaires figées, qui,
  elle, l'écarte à bon droit.
- **Deux chiffres de plus, calculés là où ils ne peuvent pas mentir** : le **prévisionnel pondéré**
  par devise — les seules affaires ouvertes, une affaire gagnée n'étant plus une prévision — et le
  **taux de conversion des affaires décidées**, la part gagnée parmi celles qui ont abouti. Quand
  aucune affaire n'est encore décidée, le produit répond « inconnu » et non « 0 % » : les deux ne
  veulent pas dire la même chose.
- **Les devises ne sont jamais additionnées.** Chacune garde son total, faute de taux de change que
  quiconque ait arrêté.
- **Aucun écran encore** : l'adresse `/pilotage` et son entonnoir sont la tranche suivante, avec
  les chapitres 28 et 29 du manuel. Aucune donnée n'est modifiée, aucun email ne part.
- **Migration `0073_entonnoir_conversion.sql`** — addition pure, en lecture seule ; voir
  `docs/PROD_MIGRATIONS.md`.

#### `CRM-066` — l'espace de démonstration exerce enfin les trois niveaux de probabilité (tranche 2 c)

- **Ce qui change pour qui découvre le produit** : l'espace de démonstration montrait une
  probabilité posée à un seul endroit, le catalogue. Il en pose désormais **trois**, empilées sur la
  même affaire — 50 % pour l'étape « Négociation » du catalogue, **65 %** pour cette même étape dans
  le cycle commercial standard, et **30 %** pour l'affaire « Reprise du dossier Marchand ». La règle
  du produit — la valeur la plus précise l'emporte — se voit donc sur les données livrées, au lieu
  d'être seulement décrite.
- **Les trois valeurs ne sont pas prises au hasard** : elles s'encadrent, la plus précise étant la
  plus basse. Trois valeurs qui monteraient dans le même sens que la précision laisseraient passer
  un produit qui prendrait simplement la plus grande des trois — et personne ne verrait la
  différence.
- **Le prévisionnel de démonstration change de valeur, et c'est la conséquence attendue** :
  381 042,50 € pour l'administratrice, 344 892,50 € pour la lectrice. L'écart entre les deux ne
  bouge pas, aucune des affaires qu'elle ne voit pas n'étant à ce stade du parcours. Les montants,
  eux, sont inchangés : une probabilité ne change pas ce qu'une affaire vaut, seulement ce qu'on en
  espère.
- **Aucun écran, aucune migration, aucun email** : seules les données de démonstration bougent. Un
  espace déjà installé les reçoit au prochain passage du seed ; personne n'a rien à appliquer en
  production.

#### `CRM-041` — la preuve qui surveille la barre d'onglets vérifie enfin la règle qu'elle cite (INC-241)

- **Aucun changement visible dans l'application** : c'est une preuve interne qui est corrigée, pas
  un écran. La règle qu'elle protège, elle, est inchangée — tout écran ouvert sur un track affiche
  ses onglets à partir d'une **seule** lecture partagée, pour qu'un channel archivé ne disparaisse
  jamais d'un écran tout en restant visible sur un autre.
- **Ce que le contrôle faisait de travers** : il comptait les fichiers du code qui interrogent la
  liste des channels et exigeait qu'il n'y en ait qu'un. Or quatre écrans transverses — Réglages ▸
  Arborescence, Corbeille, l'Inbox et l'écriture d'un objectif — ont besoin de cette liste pour
  autre chose qu'une barre d'onglets. Le contrôle était donc rouge depuis leur livraison, sans que
  rien ne soit cassé dans le produit.
- **Il était aussi trop indulgent, ce qui est plus grave** : il serait resté vert si un écran de
  track avait glissé une seconde lecture, différente, à l'intérieur du fichier partagé lui-même —
  exactement la divergence qu'il était censé empêcher.
- **La preuve lit désormais le routeur de l'application** : elle recense toute route qui affiche un
  track, vérifie que chacune passe par la lecture partagée, qu'aucune ne réécrit la sienne, et que
  la lecture partagée reste unique. Elle se mesure à chaque exécution et suit donc le produit
  quand il grandit, au lieu de figer un décompte qui vieillit. Elle est elle-même éprouvée à
  l'envers, sur un routeur factice délibérément fautif, dans les quatre cas qu'elle doit refuser.
- Aucune migration et aucune opération manuelle de déploiement ne sont dues.

#### `CRM-062` — le rejeu des migrations ne casse plus une base dont l'historique des affaires a régressé (INC-239)

- **Une migration rétrécissait le vocabulaire de la timeline au lieu de le laisser s'élargir.** La
  liste des types d'événements qu'une affaire peut porter s'est étoffée au fil des livraisons — de
  huit valeurs à l'origine à dix-neuf aujourd'hui. La migration qui a ajouté la relance automatique
  la reposait telle qu'elle était à son époque, quinze valeurs, dès qu'elle la trouvait plus courte
  que prévu.
- **Ce que cela coûtait quand cela se produisait** : les événements écrits depuis — un message
  déclassé, un contact rattaché — devenaient interdits par la règle qu'on venait de reposer, le
  rejeu s'arrêtait au milieu du répertoire, et **les quinze migrations suivantes ne s'appliquaient
  plus du tout**. Relancer l'environnement de développement ne réparait rien ; il fallait le
  détruire et le reconstruire.
- **La correction aligne cette migration sur les huit autres qui touchent la même règle** : aucune
  ne repose le vocabulaire si les événements déjà écrits en emploient un qu'elle ne connaît pas —
  c'est alors à la migration plus récente, qui les connaît, de le faire. L'état final de la base est
  **identique** ; seul le comportement d'un rejeu partant d'un état régressé change. Aucune
  opération manuelle de déploiement n'est due.
- **Une preuve durable est ajoutée au harnais du répertoire de migrations** : toute migration future
  qui toucherait cette règle sans cette précaution est signalée d'elle-même.

#### `CRM-064` — un commentaire reste modifiable même si le rejeu des migrations s'arrête en chemin (INC-240)

- **Deux migrations décrivaient encore une colonne qui n'existe plus.** `0021` et `0035`
  comparaient `card_comments.mentions`, que `0063` a supprimée en même temps qu'elle a remplacé
  cette colonne par une vraie table de mentions. Tant que le répertoire est rejoué en entier, la
  dernière écriture gagne et rien ne se voit ; mais tout rejeu qui s'arrête, ou qui vise une
  migration antérieure, reposait la définition périmée du garde-fou de mise à jour des
  commentaires.
- **Ce que cela coûtait quand cela se produisait** : plus aucun commentaire ne pouvait être modifié
  ni supprimé, et la suppression d'un compte échouait — le mécanisme qui anonymise la parole d'une
  personne partie passe précisément par ce garde-fou.
- **La correction retire les trois comparaisons devenues sans objet, et rien d'autre.** Aucune règle
  n'est rejugée, aucune porte n'est élargie, l'état final du schéma est identique : seul le
  comportement d'un rejeu interrompu change. Aucune opération manuelle de déploiement n'est due.
- **Une preuve durable est ajoutée au harnais du répertoire de migrations** : aucune migration ne
  peut désormais référencer cette colonne disparue sans que le harnais ne le dise.

#### `CRM-081` — la boîte se souvient de ce qu'elle montrait, et un channel entièrement endormi le dit

- **La case « Afficher les fils en sommeil » de la boîte de réception se retient dans l'adresse.**
  Elle repartait décochée à chaque rechargement : celui qui voulait voir ses conversations endormies
  devait la recocher après un `F5`, après un lien partagé, après un retour au produit. L'adresse
  porte désormais `?sommeil=visibles`, la page se met en favori et se partage telle qu'on la
  regardait, et le bouton « Précédent » défait la bascule comme n'importe quel autre geste.
- **C'est le même mécanisme que les deux autres écrans qui portent cette case** — le tableau et la
  vue liste d'un channel — : même clé, même valeur, même règle du défaut jamais écrit dans
  l'adresse. Trois écrans faisaient la même chose de deux façons ; ils n'en font plus qu'une.
- **Un channel dont toutes les affaires dorment ne prétend plus être vide.** Le message qui le dit
  existait depuis la tranche 2 b ; rien ne l'avait jamais éprouvé sans qu'un autre filtre soit posé.
  Il l'est désormais dans les deux vues, l'état étant provoqué par le vrai geste du produit puis
  défait, sans qu'aucune donnée de démonstration ne change.
- Arbitrages rendus : les **deux** écarts que l'unité portait depuis la tranche 2 f sont tranchés et
  livrés. Le premier reposait sur deux prémisses fausses, mesurées avant d'être corrigées.
- **Aucune migration, aucun changement de jeu de démonstration, aucun chemin serveur nouveau.**
- Documentation : `docs/SPEC-cards.md` §16.17 et §16.15.5, `docs/DESIGN_SYSTEM.md` §5.3 septies et
  §5.36 — dont un motif **faux** est corrigé : la case de sommeil change l'adresse depuis le
  2026-08-17, et ce n'est donc pas ce qui la distingue d'une paire de liens —, `docs/manual.md`
  §4.15.

#### `CRM-084` — une ligne de coût oubliée finit par se voir

- **Un budget peut désormais déclarer au bout de combien de jours une dépense sans coût réel est
  « en retard ».** Le champ est facultatif, se règle au formulaire d'administration du budget, et
  s'exprime en jours.
- **La colonne « Ancienneté » de l'onglet « À saisir » colore alors les lignes qui dépassent ce
  seuil**, exactement comme la pastille d'ancienneté d'une affaire sur le tableau. Elle disait déjà
  « 120 jours » ; elle ne disait pas que c'était trop.
- **Un budget qui ne déclare aucun seuil ne colore rien, jamais**, et c'est délibéré : le produit
  n'invente pas un rythme que personne n'a décidé. C'est déjà ce que fait une affaire sur une étape
  sans seuil de relance.
- **La distinction ne repose pas sur la seule couleur** : la cellule dit à voix haute « 120 jours,
  au delà du seuil de 30 jours fixé pour ce budget ».
- Arbitrage rendu, **INC-183** close après neuf jours : le seuil est une donnée du budget, et non une
  constante que le produit se serait donnée à lui-même.
- Migration **72** — une colonne et sa contrainte ; aucune politique, aucun privilège, aucun trigger.
- Documentation : `docs/SPEC-costs.md` §2.1 bis, §4.1 et §4.8.1, `docs/SCHEMA.md` §9 bis.4,
  `docs/DESIGN_SYSTEM.md` §5.31, `docs/PROD_MIGRATIONS.md`. **INC-238** consignée : la date de
  création d'une ligne de coût est encore posable par son auteur, ce qui appartient à `CRM-013`.

#### `CRM-083` — un tableau d'objectifs qu'on ne peut pas modifier le dit d'emblée

- **Le canevas d'objectifs porte un état de lecture seule.** Quelqu'un qui ne peut pas écrire dans
  un tableau voit désormais, en tête du canevas, une mention disant qu'il le consulte sans pouvoir
  le modifier ; les commandes de pose et de tracé sont éteintes mais restent **lisibles**, et la
  fiche d'un bloc s'ouvre toujours, ses champs désactivés — le corps complet d'un bloc ne se lit
  nulle part ailleurs.
- **Avant, chaque geste partait et revenait sans rien dire** : deux refus sur trois se traduisent
  côté base par « aucune ligne modifiée », c'est-à-dire ni un succès ni une erreur. Le canevas
  enseignait donc la règle après l'avoir fait transgresser.
- **Aucun bloc, aucune flèche n'est masqué**, et la lecture est inchangée : l'état ne retranche
  rien de lisible.
- **L'écran ne déduit aucun droit d'un rôle** : c'est la base qui rend la capacité, sur la ligne du
  tableau, comme elle le fait déjà pour la table de saisie des coûts réels.
- Migration **71** — une seule fonction, `public.ecriture_permise(goal_boards)` ; aucune table,
  aucune politique, aucun droit élargi.
- Documentation : `docs/SPEC-goals.md` §5.4 et §5.7, `docs/SCHEMA.md` §9 bis.8 bis,
  `docs/DESIGN_SYSTEM.md` §5.29 ter, `docs/PROD_MIGRATIONS.md` §3.2 ; arbitrage rendu,
  **INC-170** close.

#### `CRM-086` — l'onglet « À saisir » dit ce que son compteur compte

- **Le badge de l'onglet « À saisir » et la mention « n lignes sans coût réel saisi » affichent deux
  nombres différents, et l'écran l'explique désormais** au lieu de laisser l'écart passer pour une
  erreur de calcul. Le badge compte toutes les lignes en attente de l'écran, budgets clôturés
  compris et toutes devises confondues ; la mention ne compte que les budgets de l'histogramme
  au-dessus d'elle, qui exclut les budgets clos et sépare les devises.
- **Ce que cela change à l'écran** : le nom accessible du badge nomme ce qu'il compte, et une phrase
  de portée est rendue sous la barre d'onglets dès que le badge paraît.
- **Aucun nombre ne change, aucune ligne n'apparaît ni ne disparaît** : la lecture de l'onglet est
  inchangée, comme la lecture des histogrammes.
- Documentation : `docs/SPEC-costs.md` §4.8 et §4.8.3, `docs/DESIGN_SYSTEM.md` §5.31 ;
  arbitrage rendu, **INC-182** close.

#### `CRM-082` — le nom d'un tableau d'objectifs archivé reste pris, et le refus dit où le retrouver

- **Rien ne change dans le comportement du produit** : un tableau archivé retenait déjà son nom, et
  il le retient toujours. Ce qui change est que cette règle est désormais **tranchée, écrite et
  gardée** au lieu d'être un état de fait que personne n'assumait — l'écart était consigné au
  registre depuis le 2026-08-19.
- **Le refus de doublon nomme la voie de recours.** Il disait « choisissez-en un autre » ; il dit
  maintenant de cocher « Afficher les archivés » pour retrouver le tableau qui bloque. Cette case
  n'existait pas quand le texte a été écrit : le tableau bloquant n'était alors rendu par aucun
  écran, et le seul conseil possible était de contourner.
- **Pourquoi ce n'est pas l'inverse qui a été décidé.** Un track et un channel archivés retiennent
  eux aussi leur identifiant, et un tableau archivé se **désarchive** : libérer son nom rendrait
  cette reprise faillible sur un doublon que rien n'annoncerait, sur un geste qui ne détruit rien.
  Un budget clôturé, lui, libère le sien — clôturer une période comptable n'est pas archiver.
- **Aucune migration, aucune politique, aucun privilège.**
- Documentation : `docs/SPEC-goals.md` §2.1 bis, `docs/SCHEMA.md` §9 bis.1,
  `docs/DESIGN_SYSTEM.md` §5.29 bis.

#### `CRM-084` — un budget récurrent peut enfin recevoir des occurrences

- **Un budget récurrent est utilisable.** Sous « Réglages ▸ Arborescence », le nombre d'occurrences
  d'un budget récurrent est devenu cliquable : il déplie la liste de ses occurrences et laisse en
  ouvrir, libeller, doter, clôturer, rouvrir et retirer.
- **Ce que cela corrige** : cocher « récurrent » produisait un budget auquel **aucune ligne de coût
  ne pouvait jamais être rattachée**. Le sélecteur de la fiche d'affaire écarte un budget récurrent
  sans occurrence, et aucun écran n'en créait — les deux occurrences visibles jusqu'ici existaient
  parce que les données de démonstration les posaient directement en base.
- **Les occurrences clôturées restent affichées**, contrairement aux budgets : les factures arrivent
  souvent après la clôture, et l'onglet « À saisir » liste précisément leurs lignes.
- **Clôturer et rouvrir ne demandent pas de confirmation** — ces gestes se défont d'un clic. Le
  retrait, lui, en demande une, et il est refusé quand des lignes de coût sont rattachées :
  l'écran propose alors la clôture, qui n'efface aucune dépense constatée.
- **Vider un champ facultatif l'efface réellement** : une enveloppe ou une période posée par erreur
  se retire en laissant le champ vide.
- Documentation : `docs/manual.md` chapitre 5.5, `docs/SPEC-costs.md` §4.1 bis,
  `docs/DESIGN_SYSTEM.md` §5.47.

#### `CRM-055` — un message rangé dans la mauvaise affaire peut en être retiré

- **Un message classé n'y est plus enfermé.** Sous le message ouvert de l'inbox, « Retirer de
  l'affaire » le renvoie dans les messages non classés, d'où il peut être rangé ailleurs. Le geste
  demande confirmation et se fait entièrement au clavier.
- **Ce que cela corrige** : un classement — automatique ou manuel — était définitif. Un message
  rangé dans la mauvaise affaire y restait, et la seule issue était d'écrire en base. La
  spécification nommait cette absence depuis `CRM-055` et la renvoyait « à l'unité qui livrera
  l'écran » ; cette unité est livrée depuis le 2026-08-11 sans avoir tranché.
- **Rien n'est supprimé, et l'historique n'est pas réécrit.** L'affaire garde sa ligne « Message
  reçu » — le courrier y est bien arrivé — et reçoit une ligne « Message retiré de l'affaire » qui
  porte l'objet du message et son auteur. Le vocabulaire de l'historique passe de dix-huit à
  dix-neuf types.
- **La confirmation nomme une conséquence mesurée** : un membre qui ne voyait ce message que par
  son affaire cesse de le voir une fois le retrait fait. La phrase le dit avant le geste, jamais
  après.
- **Aucun droit nouveau** : le retrait exige exactement les deux droits du classement — voir le
  message, et écrire l'affaire. Migration `0070`, aucune table, aucune politique, aucun trigger.

#### `CRM-083` — un tableau d'objectifs archivé peut être repris

- **L'archivage d'un tableau n'est plus sans retour.** Une case « Afficher les archivés » dans la
  liste des tableaux ramène ceux qui l'ont été, et une commande « Désarchiver » les remet en place —
  à leur position d'origine, avec tout leur contenu.
- **Ce que cela corrige** : un tableau d'objectifs s'archive **au lieu** de se supprimer. Archivé par
  erreur, il était donc perdu pour l'utilisateur alors que rien n'avait bougé en base, et aucun écran
  ne permettait de le retrouver. La confirmation d'archivage disait même « aucun écran ne le rend
  plus » ; elle nomme désormais la case et la reprise.
- **Une ligne archivée est marquée « Archivé », n'ouvre aucun canevas et ne porte que la commande de
  reprise** — la même présentation que les tracks et les channels archivés en administration.
- **Aucune migration, aucun changement de droits** : la base autorisait déjà ce geste, seul l'écran
  manquait. Un membre en lecture seule ne peut pas reprendre un tableau, et l'écran le lui dit.
- Le jeu de démonstration porte désormais un tableau archivé, « Objectifs 2025 (clos) ».

#### `CRM-042` — la recherche comprend les accents de la même façon partout

- **Chercher « securite » trouve désormais « sécurité »**, et inversement, dans la vue liste comme
  dans la palette `Cmd+K`. Le produit n'a plus qu'une seule façon de comprendre un accent.
- **Ce que cela corrige** : la vue liste trouvait « Amélie » en tapant `amelie`, mais ne trouvait
  **pas** « créance » en tapant `creance` — un comportement juste une fois sur deux, qui apprenait
  une règle fausse. Mesuré sur les données de démonstration : `securite` ne rendait aucune affaire
  là où « Audit sécurité applicative » existait bel et bien.
- Aucune donnée n'est touchée, et rien ne change dans ce que la recherche a le droit de montrer.
- **Opération de déploiement** : migration 69, qui réécrit la table des affaires — voir
  `docs/PROD_MIGRATIONS.md`. La variable d'environnement `PGRST_DB_EXTRA_SEARCH_PATH` doit porter
  `app` en fin de liste.

#### `CRM-065` sous-tranche 2c — la boîte de réception s'ouvre sur le bon message

- **Un résultat de recherche de la famille « message » ouvre désormais le message lui-même**, et
  plus seulement la boîte de réception. C'est l'écart que la sous-tranche précédente avait annoncé
  et laissé ouvert ; il est comblé.
- **Le dossier suit le message** : celui de son affaire quand il est classé, « Non classés » quand
  il ne l'est pas. On arrive donc là où le message se trouve réellement, sans avoir à le retrouver
  dans une liste.
- **L'adresse qui y a mené ne reste pas dans la barre du navigateur.** Recharger la page laisse
  dans la boîte, sans rouvrir un message quitté depuis longtemps — et le bouton « Précédent » ne le
  rouvre pas non plus.
- **Un message effacé, ou qu'on n'a pas le droit de lire, n'affiche aucune erreur** : la boîte
  s'ouvre simplement sans sélection, exactement comme si l'on y était venu directement. Un refus ne
  se distingue pas d'une absence.
- Documentation utilisateur : `docs/manual.md` §9.4 et §9.6.

#### `CRM-065` sous-tranche 2b — la recherche, enfin à l'écran

- **Un champ de recherche apparaît en haut de chaque écran, et `Cmd+K` / `Ctrl+K` l'ouvre de
  partout** — y compris pendant qu'on écrit un commentaire. Le raccourci est rappelé dans le champ
  lui-même : il n'y a rien à apprendre par cœur.
- **Une seule frappe cherche dans les affaires, les contacts, les organisations, les commentaires
  et les messages à la fois.** Chaque résultat dit à quelle famille il appartient, où il vit, et
  montre un extrait du passage trouvé quand il en a un.
- **Tout se fait au clavier** : les flèches parcourent la liste, `Entrée` ouvre, `Échap` referme.
  **La main ne quitte jamais le champ** — on corrige son terme sans avoir à y revenir.
- **Chaque résultat mène à son écran.** Un commentaire mène à l'affaire commentée, là où il se lit.
- **La recherche n'ouvre rien** : on ne trouve que ce qu'on a déjà le droit de lire, et rien ne
  signale qu'on cache quelque chose.
- **Aucune fenêtre par-dessus l'écran.** La liste se déroule sous le champ et laisse voir l'écran
  d'où l'on cherche — c'est précisément lui qui donne son contexte à ce que l'on cherche.
- **Ce que l'on cherche n'est jamais enregistré** : ni le terme, ni le moment. Aucun historique.
- **La liste s'arrête à vingt résultats et le dit en toutes lettres** plutôt que de laisser croire
  qu'elle est complète.
- **Un écart connu et écrit** : un résultat de la famille « message » menait à la boîte de
  réception, mais pas encore au message lui-même. **Comblé par la sous-tranche 2c ci-dessus.**
- **En corrigeant l'en-tête pour lui faire place, un défaut ancien a été trouvé** : à partir de
  1024 px et en dessous, le nom du produit occupait une place qu'il ne cédait jamais, au point de
  faire disparaître le titre de l'écran courant. Il s'efface désormais plus tôt.
- Documentation utilisateur : `docs/manual.md` §9.

#### `CRM-065` sous-tranche 2a — de quoi mener à l'objet trouvé (aucun écran encore)

- **La recherche sait désormais où mènent ses résultats.** La base rend ce qu'elle a trouvé, mais
  jamais l'adresse où l'on va le lire : une affaire vit sous son track et son channel, et un
  commentaire n'a pas d'adresse à lui. Le produit compose donc l'adresse de chaque résultat, en
  **une seule requête** pour toute une page de résultats — jamais une par ligne.
- **Un commentaire mène à l'affaire commentée**, là où il se lit. C'était l'objet de la précaution
  prise à la tranche 1 : un commentaire dont l'affaire est à la corbeille ne se cherche plus, sans
  quoi la recherche aurait proposé une porte qui ne s'ouvre pas.
- **Un résultat dont l'adresse ne se retrouve pas reste affiché, simplement sans lien.** Le faire
  disparaître retirerait un résultat de la liste qui existe pour les montrer ; l'envoyer vers une
  adresse incomplète mènerait à un écran qu'on croirait cassé.
- **Ce que l'on cherche n'est ni enregistré, ni conservé** : ni le terme, ni le moment, ni le
  nombre de résultats.
- **Aucun écran encore** : le champ de recherche et son raccourci sont la sous-tranche 2b. Cette
  sous-tranche se prouve entièrement hors interface — 19 tests de logique et 8 scénarios sur la
  pile réelle avec les comptes du jeu de démonstration.
- Aucune migration. Contrat écrit et publié **avant la première ligne de code** —
  `docs/SPEC-recherche.md` §10 à §17, `docs/DESIGN_SYSTEM.md` §5.46.

#### `CRM-065` tranche 1 — la recherche globale, en base (aucun écran encore)

- **Le produit sait désormais chercher un objet par son texte, où qu'il vive.** Une seule requête
  cherche à la fois dans les **affaires**, les **contacts**, les **organisations**, les
  **commentaires** et les **messages** de la messagerie, et rend chaque résultat avec son contexte
  et un extrait du passage trouvé.
- **La recherche n'ouvre rien.** Chacun ne trouve que ce qu'il avait déjà le droit de lire : une
  affaire fermée, son commentaire ou un message non classé restent invisibles, et ils se taisent
  au lieu de refuser — un objet qu'on ne peut pas lire ne se distingue pas d'un objet qui n'existe
  pas.
- **Les accents ne trompent plus.** « creance » trouve « créance », « Élise » se trouve saisie
  « elise », et l'inverse. La configuration française livrée avec la base ne le faisait qu'une
  fois sur deux — mesuré —, ce qui apprenait à l'utilisateur une règle fausse.
- **Il suffit de commencer un mot** : « audi » trouve déjà « Audit sécurité applicative ». Deux
  mots saisis doivent être présents tous les deux.
- **Ce qui est à la corbeille ne se cherche pas**, y compris les commentaires d'une affaire mise à
  la corbeille.
- **Aucun écran encore** : le raccourci et la palette sont la tranche 2. Cette tranche se prouve
  entièrement hors interface, avec les comptes réels du jeu de démonstration.
- Migration `0068`. Contrat écrit et publié avant la première ligne de code —
  `docs/SPEC-recherche.md`.
- **Un écart connu est consigné sans être corrigé** (`INC-230`) : la recherche **locale** de la vue
  liste des affaires continue d'employer l'ancienne configuration, et reste donc sensible aux
  accents. Les deux recherches du produit n'ont pas le même vocabulaire ; l'arbitrage est demandé.

#### `CRM-064` sous-tranche 3b — l'état vide du sélecteur de mentions est désormais éprouvé

- **Aucun changement de comportement.** Le message « personne d'autre ne peut lire cette affaire »
  existe depuis la livraison de la sous-tranche 3b ; ce qui manquait était la preuve qu'il paraît
  vraiment à l'écran d'un utilisateur réel. Il n'était éprouvé que par la suite unitaire, aucune
  affaire du jeu de démonstration ne laissant son lecteur seul.
- **Le parcours l'éprouve maintenant sur une affaire réelle**, dans un espace de travail jetable
  créé puis détruit par la preuve elle-même : le jeu de démonstration n'est ni étendu ni modifié.
- Contrat écrit avant le code — `docs/SPEC-notifications.md` §50 —, et le point ouvert n° 4 du §39
  est refermé.

#### `CRM-064` tranche 4 — les préférences de notification (en cours)

- **Chacun décide désormais de ce qu'il reçoit.** Une nouvelle section personnelle des réglages —
  « Notifications » — porte une case par type de notification, cochée par défaut. La décocher coupe
  la cloche, le compteur **et** l'arrivée en temps réel ; la recocher les rend.
- **Couper ne détruit rien.** Les notifications continuent d'être produites et conservées : elles
  sont simplement **masquées** tant que la case est décochée. Rétablir la case rend l'historique
  complet, non lu, tel qu'il était.
- **La décision est privée.** Personne d'autre — pas même l'administratrice de l'espace — ne peut
  lire, ni même constater l'existence de la préférence de quelqu'un. C'est la raison pour laquelle
  elle ne vit pas sur la fiche de profil, que toute l'équipe lit.
- **Il n'y a qu'un canal, et l'écran ne promet rien d'autre.** Ni email, ni résumé quotidien : le
  produit n'envoie aucune notification hors de l'application, et une case qui le laisserait croire
  serait une promesse fausse. Le jour où un canal sortant existera, il amènera son réglage.
- **Un seul réglage écrit, sans bouton « Enregistrer ».** Basculer la case écrit immédiatement, et
  la case ne se coche qu'**après** la confirmation de la base — jamais par anticipation.
- **Migration `0067`**, sans destruction : la table `notification_preferences`, sa règle de lecture,
  et la troisième condition ajoutée à la lecture des notifications. Sur une base existante, rien ne
  change tant que personne n'a rien décidé : l'absence de décision vaut « je reçois ».
- **Conséquence nommée** : une notification masquée par une préférence ne peut plus être marquée
  lue tant qu'elle l'est. On ne la voit pas, donc on ne la marque pas.

#### `CRM-064` sous-tranche 3b — l'émission d'une mention

- **Le composeur d'un commentaire porte désormais un sélecteur de personnes.** Sous la zone de
  saisie, la commande « Mentionner » ouvre la liste de celles que ce commentaire peut prévenir ;
  cochez, publiez, et chacune reçoit sa notification. La commande porte le nombre de personnes
  cochées, **même repliée**.
- **Il n'y a aucune syntaxe à connaître.** Taper « @ » dans le texte ne fait rien : le produit ne
  lit pas votre commentaire pour y deviner des noms. Vous voyez qui vous prévenez avant d'envoyer.
- **La liste ne contient que les personnes qui peuvent lire cette affaire, et elle change d'une
  affaire à l'autre.** Ce n'est pas l'écran qui décide : la liste est calculée **en base**, par la
  même règle d'autorisation que partout ailleurs. Vous n'y figurez jamais vous-même — se
  mentionner n'enverrait rien.
- **Quand une mention échoue, votre commentaire reste publié**, et un message **nomme la personne**
  qui n'a pas été prévenue. Les personnes refusées restent cochées, pour que vous sachiez ce qu'il
  reste à faire. Retirer le commentaire effacerait un propos réellement tenu.
- **Mentionner reste facultatif** : un commentaire sans mention se publie exactement comme avant.
- **Migration `0066`** : `public.mentionnables(card_id)`, `security invoker`, `stable`, `anon`
  révoqué nommément. Voir `docs/PROD_MIGRATIONS.md`.

#### `CRM-064` sous-tranche 3a — la surface de réception

- **Une cloche apparaît dans l'en-tête, sur tous les écrans**, entre le nom de l'espace de travail
  et votre identité. Elle porte le nombre de vos notifications **non lues** — jamais le total —, et
  ce chiffre est absent tant qu'il n'est pas connu comme il l'est à zéro : un « 0 » affiché pendant
  la lecture affirmerait que tout est lu alors que rien n'a été lu.
- **Un panneau s'ouvre sous elle, sans quitter l'écran où vous êtes.** Ni modale, ni route : on
  jette un œil à sa boîte, on suit un lien, et l'on retourne à ce qu'on faisait. `Échap`, un clic à
  l'extérieur ou la commande de fermeture le referment, et le focus revient à la cloche.
- **Chaque ligne nomme qui vous a mentionné, montre ce qui a été écrit, et mène à l'affaire.** Le
  contenu est **relu** à travers les règles d'accès au moment où il s'affiche, jamais recopié : une
  notification ne devient donc jamais une copie divergente du produit, et un propos retiré ne reste
  pas lisible dans la notification de celui qui y était nommé.
- **Une ligne dont le propos n'est plus lisible garde sa place**, avec son affaire, sa date et son
  lien, mais sans auteur ni extrait — et le produit ne dit **ni** que le message a été supprimé
  **ni** que vous n'y avez plus accès : les deux causes sont indistinguables, et les nommer
  divulguerait la seconde.
- **Marquer lu, et marquer non lu.** Les deux sens, parce qu'on ouvre une notification par mégarde.
  **Suivre le lien d'une affaire ne marque rien** : ce sont deux gestes. Si vos droits ont changé
  depuis l'ouverture du panneau, l'écran écrit « Aucune notification n'a été modifiée » plutôt que
  d'annoncer une modification qui n'a pas eu lieu.
- **La cloche et le panneau se mettent à jour sans rechargement** (migration `0065`) : la table est
  publiée au temps réel, dans le même changement que l'écran qui l'écoute. Le flux est une
  **surface d'autorisation** — un membre qui n'est pas le destinataire ne reçoit rien, et un
  anonyme non plus.
- **Le panneau montre les vingt plus récentes et le dit en toutes lettres** ; le compteur, lui, les
  compte toutes. Ce n'est pas une pagination : aucune notification ne s'efface ni n'expire, et
  décider d'une rétention appartient au responsable.
- **Aucun email, aucun son, aucun titre d'onglet modifié, aucune préférence, aucun regroupement, et
  aucun « tout marquer comme lu »** — chacune de ces absences est motivée dans la spécification.
- **Poser une mention depuis l'interface reste à livrer** (sous-tranche 3b) : cette sous-tranche
  livre la réception, pas l'émission.
- **`docs/manual.md` gagne son chapitre 8**, le premier de `CRM-064` : les deux tranches
  précédentes ne livraient aucune surface.

#### `CRM-064` tranche 2 — la notification

- **`public.notifications` est livrée** (migration `0064`). Mentionner quelqu'un dans un
  commentaire lui adresse désormais un message : la personne désignée porte une notification, non
  lue à sa naissance, qui nomme l'affaire concernée et le commentaire qui l'a produite.
- **Elle est PRODUITE, jamais écrite par un client.** Un trigger `AFTER INSERT` sur la mention en
  est le seul chemin ; aucun rôle applicatif n'a de privilège `INSERT` ni de politique pour en
  poser une. Sans ce refus, un client s'écrirait des messages — ou en écrirait à quelqu'un d'autre.
- **Une auto-mention ne prévient personne.** Se mentionner soi-même reste accepté — c'est un fait,
  et la tranche 1 ne l'a jamais interdit —, mais ne produit aucun message : se prévenir de ce qu'on
  vient d'écrire n'est pas une information.
- **Le destinataire marque lu, et non lu.** Les deux sens sont ouverts ; la date est celle du geste,
  imposée par la base, jamais celle que le client envoie. Toutes les autres colonnes sont fermées
  par un privilège de **colonne**.
- **Retirer une mention n'efface pas le message qu'elle a produit** : une notification est un
  message déjà délivré, possiblement déjà lu, et l'effacer réécrirait le passé du destinataire.
  Elle n'échappe pas pour autant à la règle d'accès — sa lecture **délègue** à
  `app.can_read_card`, si bien qu'une perte d'accès la masque sans détruire aucune ligne.
- **La charge utile ne porte aucun contenu**, seulement de quoi désigner : un instantané du texte
  survivrait à l'effacement de ce texte, et la suppression d'un commentaire cesserait d'être une
  suppression.
- **Aucune surface, aucun temps réel, aucune préférence** — tranches 3 et 4. La table n'est pas
  publiée : elle le sera dans le même changement que l'écran qui l'écoute.
- **Le seed provoque ses deux notifications** au lieu de les fabriquer : ce sont ses deux mentions
  existantes, posées par le vrai chemin, qui les produisent. Trois gardes le mesurent.
- Preuves : `supabase/tests/0062_notifications.test.sql` (**42 assertions**),
  `e2e/api/notifications.spec.ts` (**16 lignes de contrat, 9 scénarios**),
  `scripts/verify-notifications.sh` (**43 contrôles, huit dégradations**).

#### Ajouté

- **UNE MENTION EST DÉSORMAIS UNE RELATION, ET NON PLUS UN TABLEAU D'IDENTIFIANTS SANS RÈGLE**
  (`CRM-064` tranche 1, migration 63, `docs/SPEC-notifications.md`). Depuis `CRM-043`, un
  commentaire portait une colonne `mentions uuid[]` que le dépôt décrivait comme « alimentée par
  rien ». **La mesure a établi qu'elle n'était pas inerte** : le privilège `INSERT` de
  `card_comments` étant *de table*, n'importe quel client authentifié pouvait y écrire — un
  identifiant ne désignant **aucun compte** était accepté, et une personne **n'ayant aucun accès à
  l'affaire** l'était tout autant.
  `public.card_comment_mentions` la remplace. Une mention y porte de vraies clés étrangères, ne
  peut plus désigner deux fois la même personne, et surtout **ne peut désigner que quelqu'un qui
  peut lire l'affaire** — règle appliquée par la base, refusée avec `mention_destinataire_sans_acces`,
  et sans jamais dire *qui* : le refus nomme la règle, jamais la personne ni ses droits.
  Poser une mention **ne prévient encore personne** : c'est un fait, pas un message. La
  notification, la surface et les préférences sont les tranches 2 à 4.

#### Modifié

- **La chaîne d'autorisation est généralisée, et la règle n'a toujours qu'une seule écriture**
  (`CRM-064`, migration 63). Les fonctions d'accès jugeaient toutes *l'appelant* ; l'éligibilité
  d'une mention porte sur un *tiers*. Plutôt qu'un second prédicat qui aurait relu les mêmes tables
  — et divergé du premier au premier droit ajouté —, la chaîne reçoit un paramètre et les quatre
  fonctions existantes deviennent des délégations d'une ligne. `app.resolve_access`, qui porte la
  règle elle-même, n'est pas touchée.

#### Retiré

- **`card_comments.mentions`** (`CRM-064`, migration 63). Le retrait est protégé par une garde qui
  compte les lignes non vides et **refuse d'agir** s'il en reste une : la migration ne détruit pas
  ce qu'elle ne sait pas transposer.

- **LES SÉQUENCES DE RELANCE ONT ENFIN LEURS ÉCRANS** (`CRM-063` sous-tranche 4c, migration 62,
  `docs/SPEC-modeles-emails.md` §13, `docs/DESIGN_SYSTEM.md` §5.41 et §5.42, manuel chapitre
  **7 ter**). Les tranches précédentes avaient livré la cadence et son exécution ; **aucun écran ne
  les atteignait**, si bien qu'une séquence n'existait que pour les preuves qui l'appelaient.
  « Réglages ▸ Séquences de relance » écrit désormais la cadence : un nom, puis des **paliers**
  portant chacun un modèle et un délai en jours, réordonnés par deux flèches. Le délai se compte
  **depuis le palier précédent** — « J+3 », « J+7 », « J+14 » —, si bien qu'insérer une relance au
  milieu ne renumérote rien.
  Et le bloc **« Relance automatique »**, dans la fiche d'une affaire, **arme** la cadence puis
  l'**interrompt**. Il dit où en est la relance — « Aucun palier envoyé », puis « Palier 2 envoyé le
  … » — et **jamais la date du prochain envoi** : la cadence glisse sur les envois réels, et une
  date annoncée serait fausse au premier décalage.
  L'écran **ne calcule pas** si l'affaire est figée : c'est la base qui le sait, et son refus est
  **traduit** en disant ce qu'il faudrait pour que le geste devienne possible.

- **LA SUPPRESSION D'UN MODÈLE DIT DÉSORMAIS CE QUI PEUT L'EMPÊCHER** (`CRM-063` sous-tranche 4c,
  `docs/SPEC-modeles-emails.md` §13.9). Depuis que les séquences référencent les modèles, un modèle
  employé par une cadence **ne se supprime plus**. La confirmation l'annonce avant que vous ne
  cliquiez — « Un modèle employé par une séquence de relance ne peut pas être supprimé » —, et le
  refus, quand il tombe, est rendu en toutes lettres plutôt qu'en « l'enregistrement a échoué ».
  Elle n'annonce **aucun nombre** : l'écran des modèles ne lit pas les paliers, et un chiffre lu
  pour l'occasion pourrait changer entre la lecture et le geste.

- **UN CONTACT PEUT ENFIN ÊTRE SUPPRIMÉ** (`CRM-060` tranche 6, `docs/SPEC-contacts.md` §20).
  Sa fiche portait cinq gestes — modifier, rattacher une affaire, la détacher, corriger un rôle —
  et pas celui-là : un contact créé par erreur, ou une personne qui demande son effacement,
  restaient dans le carnet sans recours. La commande vit à côté de « Modifier », et sa confirmation
  **dit les deux conséquences** avant d'agir : combien d'affaires perdent ce contact — et que
  **chacune en gardera la trace dans son historique** —, et que les formulaires qui le désignent
  **conservent** leur valeur plutôt que de se vider. Une suppression réussie ramène au carnet, qui
  ne porte plus la ligne. Aucune migration : le droit existait depuis la première tranche, aucun
  écran ne l'exerçait.

- **L'HISTORIQUE D'UNE AFFAIRE APPREND ENFIN QUI TRAVAILLE DESSUS** (`CRM-060` tranche 5,
  `docs/SPEC-contacts.md` §19). Rattacher un contact à une affaire, changer son rôle ou le détacher
  laisse désormais une ligne dans le fil : « Contact rattaché — Élise Fabre (decideur) », avec son
  icône, sa date et le nom de qui a fait le geste. Jusqu'ici ces trois gestes ne laissaient **aucune
  trace** : l'affaire changeait d'interlocuteur sans que son histoire le sache. Le nom est lu au
  moment où vous ouvrez le fil, jamais recopié dans la trace — un contact renommé apparaît sous son
  nom d'aujourd'hui, et un contact supprimé laisse une ligne sans nom plutôt qu'un nom faux. Les
  trois lignes se rangent dans le filtre *Organisation*.

- **LES RELANCES AUTOMATIQUES PARTENT VRAIMENT** (`CRM-063` sous-tranche 4b, migration 60,
  `docs/SPEC-modeles-emails.md` §12, `docs/SCHEMA.md` §7). La sous-tranche 4a avait livré la
  cadence — un objet éditorial que personne n'appliquait. Celle-ci livre l'**application** : on
  arme une cadence sur une affaire qui dort, et les messages partent tout seuls, à la cadence
  prévue, jusqu'à ce que quelque chose y mette fin.

  **Armer est un GESTE, et il choisit l'adresse expéditrice.** Le workspace porte plusieurs
  identités sortantes et la séquence n'en porte aucune : aucun automatisme ne peut choisir entre
  elles sans inventer une règle arbitraire. L'affaire doit être **figée** au sens de `CRM-062`, et
  une affaire ne porte **qu'une inscription active à la fois** — deux cadences armées enverraient
  deux messages le même jour.

  **Une réponse du destinataire ARRÊTE la relance.** C'est le seul défaut qu'un système de relance
  ne doit jamais avoir : relancer quelqu'un qui vient de répondre. La détection est ancrée sur
  l'instant où le produit a **vu** le message, et non sur la date que son en-tête déclare — celle-ci
  est vide sur tous les messages du jeu de démonstration.

  **Déplacer l'affaire d'étape, l'endormir, l'archiver ou la mettre en corbeille arrête aussi la
  relance** — par un seul et même mécanisme, l'affaire cessant alors d'être « figée ». Aucune de
  ces quatre règles n'est réécrite : elles étaient déjà là, et la relance s'y adosse.

  **Un seul message part par passage**, même si plusieurs paliers sont échus : un système resté
  arrêté trois jours ne déverse pas trois relances d'un coup chez le destinataire.

  Le jeu de démonstration **n'arme aucune cadence**, et c'est délibéré : il montrerait la
  fonctionnalité en expédiant réellement des messages aux adresses de démonstration.

- **LES SÉQUENCES DE RELANCE EXISTENT EN BASE** (`CRM-063` sous-tranche 4a, migration 59,
  `docs/SPEC-modeles-emails.md` §11, `docs/SCHEMA.md` §7). Une séquence est une **cadence
  éditoriale nommée** : « au bout de trois jours, envoyer ce texte ; sept jours après, celui-là ;
  quatorze jours après, le premier de nouveau ». Deux tables la portent — la séquence et ses
  paliers —, avec leurs contraintes, leurs politiques et leurs privilèges. Le jeu de démonstration
  pose « Relance en trois temps », dont le troisième palier réemploie le modèle du premier.

  **Les délais sont comptés depuis le palier précédent**, et non depuis l'armement. Insérer une
  relance au milieu d'une cadence ne renumérote alors rien ; en absolu, il aurait fallu réécrire le
  décalage de tous les paliers suivants, et un oubli aurait produit deux envois le même jour sans
  qu'aucune contrainte ne le voie.

  **Un modèle d'email employé par une séquence ne se supprime plus.** La contrainte avait été
  écrite quatre tranches à l'avance, pour que celle-ci ne la découvre pas. L'écran des modèles
  annonce encore une suppression inconditionnelle : c'est faux depuis cette migration, et sa
  révision appartient à l'écran des séquences (sous-tranche 4c).

  **Ce que cette sous-tranche NE fait PAS**, et qui n'est pas masqué : aucune affaire n'est encore
  **armée** sur une séquence, aucun message n'est mis en file, aucun écran n'est livré. Qui arme
  une séquence, ce qui l'interrompt et ce qu'une réponse du destinataire produit sont les trois
  questions de la sous-tranche 4b, cadrées au §11.12.

- **UNE IDENTITÉ SORTANTE PEUT ENFIN SIGNER SES MESSAGES** (`CRM-063` tranche 3, migration 58,
  `docs/SPEC-modeles-emails.md` §10, `docs/DESIGN_SYSTEM.md` §5.35). La colonne existait depuis
  `CRM-053` et **personne ne la lisait** : ni l'envoi, ni l'écran. « Réglages ▸ Identités
  d'expédition » porte désormais un champ **Signature**, et tout message expédié depuis cette
  identité la reçoit à la fin, après une ligne de séparation — celle que les clients de messagerie
  reconnaissent pour la replier.

  **Ce qui est stocké est ce qui part.** La signature est ajoutée au moment de la **mise en file**,
  et non à l'envoi : le message conservé par le CRM est donc, caractère pour caractère, celui que
  le destinataire a reçu. L'autre solution aurait fait diverger l'archive et l'envoi, et l'écart ne
  se serait vu qu'en comparant deux systèmes.

  **Le champ sait revenir en arrière**, et c'est ce qui a permis de l'ouvrir : le vider supprime la
  signature. L'écriture précédente ne savait que l'ajouter — une signature posée par erreur y serait
  restée pour toujours —, et c'est précisément pour cela que l'écran refusait ce champ jusqu'ici.

  **La colonne a été renommée**, de `signature_html` à `signature_text` : son nom annonçait du HTML
  là où toute la messagerie du produit expédie du texte. Un message qui ne porte que sa signature ne
  part pas : un corps vide est refusé, et il l'est avant que la signature n'y soit ajoutée.

- **LES MODÈLES D'EMAILS ONT LEUR ÉCRAN, ET IL PRÉVISUALISE SUR UNE AFFAIRE RÉELLE** (`CRM-063`
  tranche 2, sous-tranche 2b, migration 57, `docs/SPEC-modeles-emails.md` §9,
  `docs/DESIGN_SYSTEM.md` §5.39). Les deux sous-tranches précédentes avaient posé les textes à
  trous et su les remplir ; personne ne pouvait encore les écrire autrement qu'en appelant l'API.
  « Réglages ▸ Modèles d'emails » liste les modèles de l'espace de travail, en crée, en modifie, en
  supprime derrière une confirmation qui les nomme, et applique n'importe lequel à une affaire
  réelle pour montrer **exactement ce qui partira**.

  **La liste des douze variables n'est PAS recopiée dans l'écran, et c'est une migration qui l'a
  permis.** Le schéma qui la porte n'est pas exposé par l'API : l'écran ne pouvait pas l'atteindre.
  Plutôt que d'en écrire une seconde copie en TypeScript — qui aurait divergé à la première
  variable ajoutée, sans qu'aucune preuve ne le voie —, une fonction publique **délègue** à la
  source unique. Une assertion exige l'égalité des deux, et une dégradation du harnais fait cesser
  la délégation pour vérifier que la preuve le dénonce.

  **La prévisualisation ne présélectionne RIEN**, pas même l'affaire, qui est pourtant obligatoire :
  choisir la première du tri ferait rendre un texte au sujet d'une affaire que personne n'a
  désignée. Le sélecteur de contact porte **tous** les contacts lisibles et non les seuls rattachés
  à l'affaire — mesuré, le jeu de démonstration ne rattache un contact qu'à 2 affaires sur 41, et un
  sélecteur restreint aurait été vide presque partout, c'est-à-dire inutile là où il sert le plus.

  **Les trous sans valeur sont nommés sous le message**, avec leur compte en toutes lettres et leur
  graphie exacte, et la mention disparaît quand il n'y en a aucun. C'est ce qui permet de voir le
  manque **avant** l'envoi plutôt que le destinataire après.

  **La confirmation de suppression n'annonce aucune cascade**, et c'est une mesure : rien, dans la
  base, ne référence un modèle aujourd'hui. Promettre une rupture de séquence décrirait un objet que
  la tranche 4 n'a pas encore posé ; promettre son futur refus mentirait dans l'autre sens. Elle dit
  ce qui est vrai : le nom, et que le texte est définitivement perdu.

  **Aucune commande n'est éteinte selon le rôle et aucun champ ne porte de garde de saisie** : c'est
  le serveur qui refuse, et l'écran traduit son refus par un dictionnaire fermé — aucune phrase du
  serveur n'atteint l'utilisateur, le détail d'un refus de contrainte contenant le corps entier du
  modèle. La lectrice qui tente d'écrire lit « Aucun modèle n'a été enregistré », jamais un succès
  qui n'a pas eu lieu.

  Preuves : pgTAP `0055` **11 assertions**, unitaires **37 tests**, contrat d'API **4 scénarios**,
  parcours E2E **10 scénarios** avec captures observées, harnais dédié
  `scripts/verify-modeles-emails-ecran.sh` **37 contrôles, aucune anomalie**, cinq dégradations
  réelles toutes mordantes. Manuel : chapitre **7**, annoncé par le sommaire depuis `CRM-000`.

  Ce que la sous-tranche ne livre pas, et qui est dit : **aucun envoi**, **aucune signature**,
  **aucune séquence** — tranches 3 et 4 —, et les horodatages restent rendus en **UTC** (INC-216).

- **UN MODÈLE D'EMAIL SE REND** (`CRM-063` tranche 2, sous-tranche 2a, migration 56,
  `docs/SPEC-modeles-emails.md` §8). La tranche 1 avait posé les textes à trous ; personne ne
  savait encore les remplir. `public.rendre_modele_email` prend un modèle et une affaire — plus,
  si on les lui donne, un contact et une identité d'expédition — et rend l'objet et le corps
  **substitués**, prêts à partir.

  **Ce qu'un trou dont la source est nulle devient était la question laissée ouverte, et elle est
  tranchée : il rend le vide, et le rendu le NOMME.** Un troisième retour énumère les variables
  dont la source était nulle. Un tiret aurait inventé une valeur — « au sujet de X (— EUR) » se lit
  comme un montant, pas comme une absence ; refuser d'emblée aurait privé la prévisualisation à
  venir de ce qu'elle sert précisément à montrer. Le vide seul, lui, serait parti chez le
  destinataire sans que rien ne le signale : c'est l'inventaire qui rend ce choix tenable, et c'est
  lui que l'écran de la sous-tranche suivante affichera.

  **Le rendu ne devine JAMAIS le destinataire ni l'expéditeur.** Une affaire peut porter plusieurs
  contacts, et « l'identité par défaut du workspace » n'existe pas — deux identités du jeu de
  démonstration portent ce drapeau, l'unicité étant par personne. Ne pas passer un contact fait
  donc trois trous nommés, jamais un choix arbitraire : écrire au mauvais destinataire est la faute
  la moins rattrapable de tout le sous-système.

  **Chacun lit ce qu'il a le droit de lire, et rien de plus.** La fonction n'ajoute aucune règle
  d'autorisation et n'en recopie aucune : une affaire fermée à la lectrice ne rend **rien**, de
  façon **indiscernable** d'un identifiant qui n'existe pas — l'écran ne nomme jamais ce qu'il
  cache. Un appelant anonyme est refusé avant tout, faute de privilège.

  **Une limite est nommée plutôt que tue** : une échéance rendue dans un email l'est en **UTC**,
  aucun fuseau n'existant dans le produit. Un destinataire français lira 09:00 là où le rendez-vous
  est à 11:00 en heure d'été. L'écart est consigné (INC-216) et attend un arbitrage : à qui
  appartient le fuseau d'un email sortant ?

  **Aucun écran, aucun envoi** : l'administration des modèles et leur prévisualisation sont la
  sous-tranche 2b, la signature la tranche 3, la séquence de relance la tranche 4.

- **LES MODÈLES D'EMAIL EXISTENT** (`CRM-063` tranche 1, migration 55,
  `docs/SPEC-modeles-emails.md` §2). Un workspace peut désormais tenir des textes réutilisables et
  nommés — « Relance sans réponse », « Prise de contact » —, à trous, employés par toutes ses
  compositions. C'est le premier des trois objets que `CRM-062`, `CRM-058` et `CRM-089` renvoyaient
  nommément à cette unité, faute de quoi une relance ne pouvait pas partir par email.

  **La liste des trous est fermée, et le refus vit en base.** Un modèle portant `{{card.titel}}`
  est refusé à l'écriture, en nommant la colonne fautive — l'objet ou le corps —, plutôt que de
  s'écrire sans bruit et de ne se voir qu'à l'arrivée chez le destinataire. Les douze variables
  désignent chacune une colonne réelle du produit, écrite en regard dans la migration.

  **Une lectrice lit les modèles et n'en écrit aucun** : le patron d'autorisation est exactement
  celui des tableaux d'objectifs — lecture pour tout membre, écriture pour l'administrateur et le
  business developer —, et le refus se mesure hors interface, en zéro ligne pour une modification
  et en `403` pour une création.

  Cette tranche ne livre **aucun écran** et **n'envoie aucun email** : ce sont les tranches 2 et 3,
  cadrées au §7 de la spécification.

#### Corrigé

- **NEUF LIGNES DE L'HISTORIQUE SE LISAIENT « ÉVÉNEMENT »** (`docs/INCONSISTENCY_REPORT.md`
  INC-220). Le produit inscrit un fait dans le fil chaque fois qu'un courrier PART d'une affaire, et
  il le faisait depuis la livraison de l'envoi sortant — mais l'écran n'avait jamais appris à le
  nommer : la ligne s'affichait sous le mot générique « Événement », sans objet ni correspondant.
  Elle se lit désormais « Message envoyé », avec son objet et son destinataire, et se range dans le
  filtre *Discussion* avec le courrier reçu — filtrer une conversation ne montre plus la moitié de
  ce qui s'est dit.

- **SUPPRIMER UNE AFFAIRE QUI PORTE DES CONTACTS ÉCHOUAIT**, le temps d'une journée de
  développement : le trigger livré par la tranche 5 tentait d'écrire « contact détaché » dans le fil
  d'une affaire déjà supprimée. Trouvé par une preuve existante avant toute livraison, corrigé à sa
  cause et prouvé par une assertion dédiée.

- **LA COMPARAISON D'UN WORKFLOW À SA SOURCE NE SE TEINTE PLUS EN AVERTISSEMENT** (`CRM-076`,
  INC-130, `docs/DESIGN_SYSTEM.md` §5.15). Le document qui énumère les écarts posait sa surface
  sans poser son encre : il héritait donc de la couleur de la mention qui l'annonce, et rendait
  **deux couleurs différentes** selon un état — « la source a changé » ou non — qu'il ne décrit
  pas. Quand la source avait changé, le rapport prenait le jaune sombre que le produit réserve à
  l'avertissement. Il porte désormais l'encre du corps. Ce n'était pas un défaut de contraste : les
  deux teintes tenaient l'AA, et le défaut était de **sens**.

- **ARCHIVER UN TABLEAU D'OBJECTIFS AU CLAVIER NE FAIT PLUS PERDRE SA PLACE** (`CRM-083`
  tranche 2 g, `docs/SPEC-goals.md` §5.5 bis). Le focus revenait à la commande de la ligne que
  l'archivage venait de faire disparaître : il retombait donc sur le document, et la tabulation
  suivante repartait du tout début de la page. Il revient désormais à **« Créer un tableau »**, la
  seule commande de cet écran qui survive au geste — et qui reste offerte même quand la liste
  devient vide.
- **LA CONFIRMATION D'ARCHIVAGE N'AFFICHE PLUS LE MESSAGE DU GESTE PRÉCÉDENT** (`CRM-083`
  tranche 2 g, `docs/SPEC-goals.md` §5.5 bis.5). Ouverte juste après une création réussie, elle
  portait « Tableau créé » en vert **sous son bouton rouge** — l'issue d'un geste qu'elle n'avait
  pas causé, lue à l'endroit exact où l'on s'apprête à en commettre un autre. Défaut trouvé en
  regardant une capture.

#### Ajouté

- **« ÉCHAP » REFERME LES TROIS SURFACES DE LA LISTE DES TABLEAUX D'OBJECTIFS** (`CRM-083`
  tranche 2 g) : le formulaire de création, celui de renommage et la confirmation d'archivage, depuis
  n'importe lequel de leurs champs, en rendant le focus à la commande qui les a ouverts. La fiche
  d'un bloc du même écran se refermait déjà ainsi ; la liste, elle, ignorait la touche. Renoncer
  n'envoie rien : le nom saisi est abandonné, le tableau n'est pas archivé.
- **UN ÉCRAN QUI LISTE TOUT CE QUI DORT** (`CRM-062` tranche 3, `docs/SPEC-relances.md` §10). Une
  nouvelle entrée de barre latérale, **Affaires figées**, sous *Ma journée* : elle rassemble les
  affaires restées dans leur étape au-delà du seuil de relance de cette étape, groupées par dossier
  et rangées du plus gros retard au plus petit. Chaque ligne dit le retard, l'étape, le seuil et le
  dossier ; le titre mène à la fiche, la pilule ouvre le dossier. L'écran **lit** et n'écrit rien :
  reporter, endormir ou traiter une affaire reste le geste de sa fiche. Les affaires archivées, à
  la corbeille et en sommeil n'y figurent jamais, et une étape sans seuil ne fige rien.
- **LA RELANCE NOCTURNE EST ENFIN LISIBLE DANS L'AFFAIRE** (`CRM-062` tranche 3b). La tranche 2
  inscrivait déjà une trace chaque nuit, mais le fil l'affichait sous le mot « Événement », sans
  rien dire de plus. Elle s'y lit désormais **« Relance automatique — 16 jours de retard, pour un
  seuil de 14 jours »**, avec son icône et sa teinte.
- **L'ESPACE DE DÉMONSTRATION MONTRE QUATRE AFFAIRES FIGÉES au lieu d'une** (`CRM-062` tranche 3a),
  dans quatre dossiers de trois tracks, avec des retards de 35, 18, 16 et 7 jours : le classement
  et le regroupement du nouvel écran s'y démontrent sur une donnée permanente, et la lectrice en
  voit trois — le quatrième dossier lui est fermé.

- **LES AFFAIRES QUI DORMENT SE SIGNALENT TOUTES SEULES** (`CRM-062` tranche 2, migration `0054`,
  `docs/SCHEMA.md` §9 bis.10). Chaque nuit, une affaire restée dans son étape au-delà du seuil de
  relance de cette étape reçoit une inscription dans sa timeline : « relancée », avec le seuil
  franchi et le nombre de jours de retard. Personne n'a plus à chercher ce qui dort — le CRM le
  dit de lui-même, à l'ouverture de l'affaire.

  **Une affaire ne reçoit qu'UNE inscription par séjour dans son étape.** Une affaire figée depuis
  six semaines n'accumule pas quarante-deux lignes ; en revanche, dès qu'elle est déplacée puis
  s'endort de nouveau, elle est signalée une seconde fois. L'inscription n'a **aucun auteur
  humain** : ce n'est pas un geste, c'est un fait de l'horloge. Elle ne porte **aucun libellé
  recopié** — le nom de l'étape se lit là où il est à jour, jamais dans une trace figée.

  **Elle n'ouvre aucune porte** : la trace suit l'affaire, et qui ne voit pas l'affaire ne voit pas
  sa relance. Aucun client ne peut déclencher les relances, et aucune route ne les expose.
  **Aucun email ne part** : une relance de `CRM-062` est un fait inscrit dans le produit ; l'envoi
  suppose un modèle, un expéditeur et une cadence, les trois objets de `CRM-063`.

  Le jeu de démonstration montre la relance de son affaire figée, **écrite par la fonction du
  produit** et non par une fixture.

- **LA RELANCE AUTOMATIQUE EST SPÉCIFIÉE AVANT D'ÊTRE ÉCRITE** (`CRM-062` tranche 2,
  `docs/SPEC-relances.md` §9). Onze sections rédigées le 2026-08-24 **après mesure** sur la pile
  debout et seedée, et **avant** la première ligne de la migration. Les trois propriétés que la
  tranche 1 avait laissées ouvertes y sont tranchées : l'idempotence est ancrée sur l'entrée dans
  l'étape — au plus un `stalled` par entrée, ce qui réarme la relance après tout déplacement sans
  qu'aucune ligne ne le prévoie ; l'acteur est **nul**, non parce qu'on l'affecte mais parce que
  `auth.uid()` rend `NULL` hors d'une requête PostgREST, **mesuré** ; le `payload` se réduit au
  seuil et au retard, sans aucun libellé qui dirait demain ce qui était vrai aujourd'hui.

  Deux mesures ont décidé de l'architecture au lieu de la supposer. `postgres` porte `BYPASSRLS` :
  le job peut donc **appeler `public.cards_figees()`** plutôt que recopier son prédicat, et
  « figée » garde ainsi **une seule** définition en base. Et le `CHECK` du vocabulaire refuse
  toujours `stalled` en `23514`, troisième constat de cette garde : la quinzième valeur sera
  ajoutée par la même migration que la fonction qui l'écrit, jamais avant.

- **LA NOTION DE « CARD FIGÉE » EST SPÉCIFIÉE, ET ELLE DESCEND EN BASE** (`CRM-062`,
  `docs/SPEC-relances.md`). Une card figée est une affaire restée dans son étape au-delà du seuil
  de relance de cette étape. La règle existait depuis `CRM-041`, mais **uniquement dans un
  composant d'interface** : `board.ts` allume la pastille `danger` du §7.4 et rien en base ne dit
  ce qu'être figée signifie. Un ordonnanceur n'a pas de `board.ts`, et un écran qui listerait ces
  affaires devrait télécharger toutes les cards pour en écarter la quasi-totalité.

  La spécification est écrite **après mesure** sur la pile réelle, sonde créée puis détruite : les
  trois exclusions — archivée, en corbeille, en sommeil — vérifiées **dans les deux sens** par
  vieillissement de quatre-vingt-dix jours en transaction annulée, et les deux côtés de la borne
  relevés à la main. Deux points y sont tranchés et écrits plutôt que subis : les nœuds terminaux
  ne sont pas nommés par la règle, l'absence de seuil les écartant déjà ; et une échéance de
  sommeil **échue** ne protège plus, ce que le seed démontre en portant les deux cas.

- **`public.cards_figees()` — LES AFFAIRES FIGÉES SE LISENT DÉSORMAIS EN BASE** (`CRM-062`
  tranche 1, migration `0053`, `docs/SCHEMA.md` §9 bis.9). Une fonction en lecture seule, `stable`
  et **`security invoker`**, qui rend à l'appelant — et à lui seul — ses affaires restées dans leur
  étape au-delà du seuil de relance de cette étape, avec leur seuil, leur ancienneté et leur retard.
  Trois exclusions et aucune quatrième : archivée, en corbeille, en sommeil. La RLS de `cards`
  décide seule, et le refus est **zéro ligne**, jamais une erreur ; l'anonyme, lui, est refusé par
  le **privilège**.

  **UN DÉFAUT DE PRIVILÈGE A ÉTÉ TROUVÉ PAR LA MESURE PAR L'API, ET PAR ELLE SEULE.** La première
  écriture ne révoquait que `public` — le geste habituel du dépôt. L'anonyme obtenait alors `200 []`
  au lieu de `401` : `pg_default_acl` accorde `execute` à `anon` **nommément** à la création de
  toute fonction de `public`, et `revoke … from public` ne le lui retire pas. La suite pgTAP serait
  restée verte.

  **La règle « figée » n'a plus qu'une déclaration de chaque côté.** Le seuil effectif, les jours
  révolus et la borne descendent de `board.ts` dans `webapp/src/lib/carte-figee.ts` ; la pastille
  d'ancienneté du board est inchangée au caractère près, et deux scénarios d'API confrontent
  désormais le verdict SQL et le verdict TypeScript sur toutes les affaires lues. **Aucun écran,
  aucune relance automatique, aucun email** : ce sont les tranches 2 et 3.

- **« MA JOURNÉE » A SON HARNAIS DE PREUVES REJOUABLE ET NON COMPLAISANT**
  (`CRM-061` tranche 2, `scripts/verify-ma-journee.sh`, `docs/SPEC-cards.md` §17.11). Il rejoue en
  une commande tout ce que la Definition of Done de l'unité exige : la traçabilité des sept
  fichiers, le contrat du seed **mesuré en base** — les trois sections de l'administratrice
  peuplées quel que soit le jour, la portée élargie strictement plus fournie, l'unique affaire
  endormie de l'horizon —, l'absence de tout chemin d'écriture et de tout stockage sur l'appareil,
  la chaîne de colonnes réellement envoyée, les quatre suites de preuves, le build et les six
  captures.

  **Douze dégradations volontaires** éprouvent qu'il n'est pas complaisant : ordre non total, borne
  d'horizon retirée, filtre de sommeil réécrit, affaires archivées ramenées, filtre par responsable
  envoyé sous la portée élargie, échéance absente rangée en 1970, portée inconnue atteignant la
  requête, horizon porté à trente jours, bornes passées en UTC, section vide rendue, `aria-current`
  posé sur les deux portées, et pilule de channel privée de sa destination. Chacune doit faire
  **réellement** échouer une preuve, et le harnais constate ensuite — plutôt qu'il ne suppose — que
  les trois fichiers sont rendus intacts et que le seed porte les mêmes trois sections qu'à
  l'entrée.

  **Les bornes du fuseau du lecteur sont éprouvées ailleurs qu'en UTC.** Sur un hôte réglé en UTC,
  `setHours` et `setUTCHours` coïncident, et une suite verte ne dirait pas laquelle est écrite : le
  contrôle rejoue donc les deux suites de l'unité sous `TZ=Pacific/Auckland`, où elles divergent de
  treize heures.

- **LA VUE « MA JOURNÉE » EST LIVRÉE, ET L'ENTRÉE DE BARRE LATÉRALE MÈNE ENFIN QUELQUE PART**
  (`CRM-061` tranche 1, `docs/SPEC-cards.md` §17, `docs/manual.md` chapitre 3 *quater*). L'adresse
  `/ma-journee` rendait un état vide **inconditionnel** depuis `CRM-007`, alors que son modèle —
  `next_action`, `next_action_at` et l'index `cards_workspace_next_action_idx` — est livré depuis
  `CRM-040`. L'écran rassemble les affaires à échéance de tout l'espace de travail, en trois
  sections : **En retard** — sans aucune limite d'ancienneté —, **Aujourd'hui**, et **À venir dans
  sept jours**. Deux portées, « mes affaires » et « tout l'espace de travail », dont le choix vit
  dans l'adresse et non dans un stockage sur l'appareil.

  Les affaires **archivées**, **à la corbeille** et **en sommeil** en sont absentes ; l'exclusion du
  sommeil réemploie le filtre existant plutôt que de le réécrire. L'écran **lit** et n'écrit pas :
  reporter une échéance reste le geste de l'en-tête de la fiche, et un second chemin en ferait une
  seconde définition.

- **LE JEU DE DÉMONSTRATION SUIT DÉSORMAIS LE CALENDRIER** (`docs/SPEC-seed.md` §13). Une
  translation unique porte les échéances de l'ancre du contrat vers le jour courant : la
  distribution du §9 est préservée à la journée près, et le seed **échoue** si les trois sections ne
  sont plus démontrables. Mesuré à l'exécution : Camille Aubert porte une affaire en retard, une
  aujourd'hui, une à venir ; tout l'espace de travail en rend sept, dont une endormie écartée.

#### Corrigé — trouvés par les preuves de `CRM-061`

- **UNE PILULE PORTAIT L'ICÔNE DE SORTIE SANS MENER NULLE PART.** Trouvé **en regardant une
  capture** (`CLAUDE.md` §16) : la pilule « Track › Channel » de « Ma journée » était rendue en
  simple texte, alors que le §5.29 du design system la définit comme « l'ouverture du channel au
  clic ». Une icône qui promet une navigation inexistante est la commande morte que le §5.10
  proscrit. Elle est désormais un lien, et son nom accessible nomme sa destination.

- **UN GABARIT DE TRADUCTION ATTEIGNAIT L'ÉCRAN.** Le titre du second état vide écrit son horizon,
  et le paramètre n'y était pas passé : « Aucune échéance dans les {jours} prochains jours ».
  Invisible partout ailleurs — ce vide n'est atteint que par une portée élargie sans aucune
  échéance. Trouvé par la preuve unitaire.

- **SOUS 390 PX, LE REPLI D'UNE LIGNE ÉTAIT IRRÉGULIER.** Le titre se rangeait tantôt à côté de la
  date, tantôt en dessous, selon sa longueur : quatre lignes voisines n'avaient pas la même forme
  sans qu'aucune donnée ne le justifie.

#### Spécifié

- **LA VUE « MA JOURNÉE » A ENFIN UN CONTRAT** (`CRM-061`, `docs/JOURNAL.md` décision 502).
  L'unité tenait en **une ligne de table** au backlog, et sept endroits du dépôt la nommaient sans
  la décrire : `docs/SCHEMA.md` §5 et `docs/SPEC-cards.md` §2.1 pour la colonne qui « alimente »
  la vue, §2.8 pour l'index `cards_workspace_next_action_idx` dont la colonne « Usage » porte son
  nom, §9 pour les données du seed posées « sans quoi la vue serait livrée sans rien pour
  l'exercer », `docs/DESIGN_SYSTEM.md` §4 pour son entrée de barre latérale — présente depuis
  `CRM-000` —, `docs/SPEC-webapp.md` §5.2 pour son adresse, et `docs/manual.md` §9 pour un chapitre
  « à livrer ». Sept renvois, aucun contrat.

  `docs/SPEC-cards.md` §17 est ce contrat, en douze sous-chapitres écrits **après mesure** sur la
  pile réelle avec les jetons des trois profils seedés : ce que la vue lit et en combien de
  requêtes (**une**), les trois sections et les deux bornes qui les découpent, l'horizon de sept
  jours et pourquoi il rend la pagination inutile, les neuf lignes du contrat d'API, les six états,
  et ce que la tranche ne livrera pas. `docs/DESIGN_SYSTEM.md` §5.36 dit de quoi l'écran a l'air,
  en écarts seulement.

- **LA PORTÉE PAR DÉFAUT DE CET ÉCRAN EST UN CHOIX NOMMÉ, ET IL EST RÉVERSIBLE** (§17.3). Deux
  lectures du dépôt se contredisaient : le **nom** dit « **Ma** journée », l'**index** déclaré par
  `CRM-040` porte `(workspace_id, next_action_at)` et non `(owner_id, …)`. Le choix retenu — « mes
  affaires » par défaut, « tout l'espace de travail » sur un lien dont l'état vit dans l'adresse —
  tient les deux : le prédicat sélectif de la requête est l'**intervalle d'échéance**, donc l'index
  déclaré sert exactement cette lecture, et le filtre par responsable ne porte que sur le reliquat.
  Rien n'est caché, et la RLS reste seule juge de ce qui est lisible.

- **LE JEU DE DÉMONSTRATION NE DÉMONTRAIT PAS CETTE VUE, ET C'EST MESURÉ** (`docs/SPEC-seed.md`
  §13). Les échéances du seed sont des **dates littérales** ; elles étaient justes le jour où le
  contrat a été écrit, puis le calendrier les a défaites — exactement le défaut que le §9.12 avait
  corrigé pour l'ancienneté dans l'étape. MESURÉ le 2026-08-21 sur les 26 affaires actives portant
  une échéance : cinq « en retard » qu'aucun contrat n'avait voulues, **zéro** dans le jour courant,
  une seule dans les sept jours à venir. La section centrale de l'écran — celle qui lui donne son
  nom — n'avait aucune donnée pour l'exercer, et n'en aurait jamais eu.

  Le remède est spécifié avant d'être écrit : une **translation unique** des échéances, depuis
  l'ancre du contrat vers le jour courant, appliquée après l'écriture des cards et donc convergente.
  Le contrat du §9 reste lisible et n'est pas réécrit ; trois de ses échéances seulement sont
  révisées, chacune avec son motif.

#### Corrigé

- **DEUX MESURES QUE LE CODE ANNONÇAIT ET QUE L'ÉCRAN NE RENDAIT PAS** (`CRM-040`, `CRM-081`,
  `CRM-085`, `docs/INCONSISTENCY_REPORT.md` INC-204). Trois endroits de l'interface demandaient
  une hauteur ou un rembourrage au moyen d'une classe qui **n'existe pas** dans le CSS produit :
  la règle n'était donc pas appliquée du tout, en silence, et l'élément rendait la valeur par
  défaut du navigateur. Le champ d'échéance de la mise en sommeil, dans l'en-tête d'une fiche
  d'affaire, passait ainsi **sous la cible interactive de 40 px** alors que le même champ, dans le
  fil de l'inbox, la respecte ; la pastille « en sommeil » d'une carte de board et la pilule
  « clôturé » d'une ligne de coût perdaient leur rembourrage vertical. Les trois s'écrivent
  désormais dans la forme que le design system prescrit pour une mesure hors de son échelle, et le
  relevé des classes absentes du CSS produit tombe de trois à une.

- **LE GARDE-FOU DES SUITES D'INTERFACE ÉTAIT EN RETARD D'UN ÉCRAN** (`CRM-062`). Le harnais
  transverse fige le nombre de scénarios d'interface du dépôt, pour qu'aucun ne disparaisse en
  silence. L'écran des affaires figées et ses neuf scénarios avaient été livrés sans que ce nombre
  soit repris dans le même changement : le harnais signalait un écart alors que la suite est verte
  et que rien n'a disparu. Le compte est porté à sa valeur mesurée, cinq cent quatre-vingt-dix.

- **UN HARNAIS FERMAIT UN DOSSIER QUE LE PRODUIT OUVRE, ET SE DÉCLARAIT RESTAURÉ**
  (`CRM-012`, `docs/INCONSISTENCY_REPORT.md` INC-213). Le harnais des droits fins réappliquait sa
  seule migration d'origine pour se restaurer. Une migration ultérieure avait depuis élargi la
  règle — un dossier reste visible dès qu'une personne peut lire l'un de ses channels, sans quoi ce
  channel vivrait dans un dossier introuvable —, et cette réapplication isolée la retirait :
  mesuré, une lectrice passait de cinq dossiers visibles à quatre, et tout ce qui s'exécutait
  ensuite mesurait ce produit-là. Le contrôle de restauration ne pouvait pas le voir : il attendait
  précisément le nombre que l'état dégradé produit. La restauration passe désormais par le rejeu
  complet des migrations, et le compte attendu est corrigé — sans perdre le refus qu'il portait,
  désormais mesuré au niveau des channels, où il reste opposé.

- **UNE PREUVE ACCUSAIT UN FICHIER CONFORME** (`CRM-077`, `docs/INCONSISTENCY_REPORT.md` INC-192).
  Le harnais de la corbeille vérifie que chaque fichier de l'unité cite sa spécification en tête ;
  il ne lisait que les trois premières lignes. La fiche d'une affaire étant le point d'ancrage de
  neuf unités, sa citation de la corbeille arrive ligne 11 — correctement posée, mais hors de la
  fenêtre : le harnais rendait un échec sur un fichier en règle. Il lit désormais l'en-tête
  complet, jusqu'à la première ligne de code, et pas une ligne au-delà — une citation glissée au
  milieu du code n'est toujours pas acceptée. Aucun comportement du produit n'est touché.

- **METTRE À JOUR UNE PILE EXISTANTE POUVAIT LA LAISSER À MOITIÉ MIGRÉE** (`CRM-062`,
  `docs/INCONSISTENCY_REPORT.md` INC-210). Depuis que les relances automatiques écrivent un
  quinzième type d'événement, `stalled`, le rejeu de l'ensemble des migrations sur une base dont le
  vocabulaire des événements avait été réduit s'arrêtait en erreur au milieu du répertoire : les dix
  dernières migrations — contacts, objectifs, coûts, relances — ne s'appliquaient plus, et la base
  restait avec un vocabulaire amputé où toute écriture d'événement était refusée. La cause était une
  condition d'abstention manquante dans la migration de la mise en sommeil ; elle est posée, dans la
  forme exacte des trois migrations qui la portaient déjà. Le rejeu du répertoire entier redevient
  sûr, et un contrôle du harnais des relances le mesure désormais à chaque exécution.

- **UN SIXIÈME FICHIER DE PREUVES CESSAIT DE RENDRE LE PRODUIT DANS L'ÉTAT OÙ IL L'AVAIT TROUVÉ**
  (`CRM-034`, `CRM-046`, `docs/JOURNAL.md` décision 501). `e2e/api/move-card.spec.ts` déplace huit
  fois l'affaire seedée « Audit sécurité applicative » pour éprouver les gardes de `move_card`,
  puis remettait son étape et sa position — jamais son **ancienneté dans l'étape**, que `move_card`
  ramène à zéro par règle. Le fichier sortait donc en ayant effacé cette ancienneté.

  Tant que le jeu de démonstration ne portait aucune affaire en retard, la perte était invisible.
  Depuis que cette affaire est posée à trente jours, l'ancienneté est un **contrat**, et la perte
  s'est vue immédiatement : les deux preuves d'interface de la bascule, vertes isolément, étaient
  **rouges dans la campagne complète**. Le motif que le fichier invoquait pour ne pas restaurer —
  « il faudrait connaître la valeur d'origine à la microseconde » — était faux : sa propre lecture
  projette toute la ligne. Corrigé, avec son motif révisé sur place.

- **CINQ HARNAIS DE PREUVES CESSENT DE DÉGRADER LE PRODUIT DERRIÈRE EUX** (`CRM-018`, `CRM-019`,
  `CRM-020`, `CRM-021`, INC-198, INC-199, INC-200, `docs/JOURNAL.md` décision 499). Chacun
  affaiblissait volontairement la base pour prouver que ses gardes mordent — c'est leur rôle —, puis
  « restaurait » en rejouant SA migration seule, ce que le §3.5 de `docs/SPEC-test-harness.md`
  interdit depuis INC-142 : une migration cesse d'être la dernière autorité sur ses objets dès
  qu'une migration ultérieure les révise. La restauration passe désormais, dans les cinq fichiers,
  par le rejeu complet du répertoire par le `migrations-runner`.

  Les trois états qu'ils laissaient derrière eux sont mesurés, et non supposés :
  `card_events_type_check` réduite à neuf valeurs, `workflow_changed` absente — toute écriture
  serveur de la trace échouant alors en `23514` ; `public.move_card` ramenée avant le lot G, donc
  privée de `app.btrim_blancs`, de la borne de longueur et de la conservation du motif ; et surtout
  l'**`UPDATE` de TABLE rendu à `authenticated` sur `public.channels` et `public.tracks`**, que
  `0037_corbeille.sql` avait délibérément remplacé par une énumération de colonnes. La seule colonne
  que cette énumération exclut est `deleted_by` : après une exécution de ces deux harnais, un membre
  pouvait falsifier l'audit de mise en corbeille par un `PATCH` direct.

  Aucune assertion n'est retirée. Les deux contrôles d'empreinte qui rougissaient sont **retournés**
  (mécanisme de la décision 51) : ils exigeaient une neutralité que le dépôt a cessé d'avoir, ils
  mesurent désormais en deux temps que le rejeu isolé dérive bien — sans quoi le harnais aurait
  cessé de décrire le dépôt — et que le rejeu complet rend l'empreinte à l'octet près, `deleted_by`
  refermée.

- **`scripts/verify-auth.sh` mesure ce que la politique de `CRM-022` garantit, au lieu de figer une
  absence** (`CRM-011`, INC-201, même décision). Sa preuve n° 14 exigeait « 200 et zéro ligne » sur
  `profiles`, au motif écrit que « sans politique, la lecture rend zéro ligne » ; `CRM-022` a livré
  `profiles_lecture_equipe`, et un porteur de jeton lit désormais son propre profil. L'assertion est
  **retournée** : elle vérifie que le jeton est accepté, qu'il positionne la bonne identité et qu'il
  n'ouvre **rien de plus** — une ligne, et c'est `sub`. Une politique relâchée sur `profiles` la
  rendrait rouge, ce dont l'ancienne rédaction était devenue incapable.

- **`scripts/verify-move-card.sh` ne rougit plus de l'enrichissement du seed** (`CRM-034`, INC-191,
  `docs/JOURNAL.md` décision 497). Le harnais de la garde centrale comparait la population de cards
  seedées à un nombre écrit dans le fichier — quinze, valeur juste à `CRM-077` et fausse depuis que
  `CRM-085` et `CRM-086` ont seedé les affaires que leurs lignes de coût exigent. Il rendait donc
  « 1 anomalie » sur un dépôt sain, ce qu'une session pressée aurait pu lire comme une régression de
  `move_card`.

  L'assertion n'est pas relevée à quarante et une : elle est **retournée** en invariant (mécanisme
  de la décision 51). Le harnais relève la population à son ouverture et vérifie en sortant qu'il
  l'a rendue intacte, avec une **empreinte portant l'étape de chaque card** — un simple compte ne
  verrait pas une remise en place oubliée, MESURÉ : déplacer une card laisse le compte à 41 et
  change l'empreinte. Le contrôle est donc plus strict qu'avant, et il ne peut plus se refiger.

- **`scripts/verify-cards.sh` ne rougit plus de l'affaire que `CRM-077` a seedée** (`CRM-040`,
  INC-191, même décision). Il comparait l'état des fixtures à la chaîne « 14/1/1/14 » : quinze
  depuis la cinquième tranche de `CRM-077`. Trois de ces quatre nombres n'étaient qu'une même
  population recomptée. Le contrôle est éclaté en trois, chacun mesurant ce qu'il prétend mesurer —
  l'**unicité des adresses** écrite en comparaison de deux comptes, les deux états exceptionnels
  **nommés par leur identifiant** plutôt que comptés (un compte de « une archivée » resterait vert
  si l'archivage passait sur une autre ligne), et la population comparée à l'instantané
  d'ouverture. Aucun littéral ne subsiste.

- **`scripts/verify-authz.sh` mesure la discrimination des droits fins, plus l'âge du seed**
  (`CRM-010`, `CRM-012`, INC-191, INC-140, même décision). Trois contrôles figeaient « 4/6/14 » et
  « 4/4/8 » : MESURÉ le 2026-08-21, la base porte 5/8/41 et la lectrice en lit 5/6/35. Ils
  comparent désormais ce que chaque profil lit **aux totaux relevés en base au moment de
  l'exécution** — les deux rôles d'écriture lisent tout, la lectrice strictement moins. **Un piège
  est fermé au passage** : « lit strictement moins » serait vert sur une RLS qui refuserait tout,
  aussi un quatrième contrôle exige-t-il que la lectrice lise au moins une ligne de chaque table.
  C'est une discrimination qui est prouvée, pas un mur.

- **`scripts/verify-valeurs-champs.sh` n'exige plus « exactement une » donnée de démonstration**
  (`CRM-036`, INC-191, même décision). Le compte de valeurs seedées était figé à vingt et une —
  vingt-trois depuis les tranches de `CRM-060` — et trois contrôles exigeaient « exactement une »
  valeur vidée, une valeur sur champ archivé et une liaison de transition. Ce que la
  spécification demande est qu'une donnée **permanente** exerce chacune de ces règles, pas qu'il en
  existe une seule : les trois exigent désormais « au moins une », et zéro reste un échec. La
  population, elle, est comparée à l'instantané d'ouverture.

- **`scripts/verify-mail-inbound.sh` ne confond plus « aucune synchronisation simulée » et
  « aucune synchronisation »** (`CRM-052`, INC-191, même décision). Il exigeait `last_sync_at` ET
  `sync_state` vides, ce qui rougissait dès que la relève réelle de `CRM-054` écrivait les bornes
  d'UID d'une boîte. Les deux moitiés sont séparées : `last_sync_at` reste une **absence figée**
  assumée — aucune unité ne la remplit encore, et le contrôle rougira le jour venu pour désigner la
  preuve à écrire — tandis que `sync_state`, désormais écrite par le produit, est vérifiée dans sa
  **forme** : un état non vide porte les bornes d'UID entières que `mail-sync` y met, et rien
  d'autre ne peut l'avoir écrit.

- **`scripts/verify-mail-ingestion.sh` : deux absences figées retournées, dont une jamais nommée**
  (`CRM-054`, INC-191, même décision). La première annonçait « aucun message n'est classé » : le
  classement de `CRM-055` tourne, et le contrôle mesure désormais la **frontière** entre les deux
  unités — un message classé porte toujours la trace du geste qui l'a classé, l'ingestion n'en
  fabrique aucun —, avec son témoin de messages restés non classés.

  La seconde n'avait jamais été relevée : le harnais exigeait **zéro politique** sur
  `storage.objects`, le refus n° 9 étant à l'époque obtenu par le vide. La migration `0029` a livré
  depuis la politique de téléchargement des pièces jointes, si bien que le harnais annonçait
  « le téléchargement d'une pièce infected est possible » alors que la politique tient exactement
  le contraire. Trois contrôles remplacent le compte : la lecture est la **seule** politique
  admise, elle est bornée au bucket des pièces et gardée par `app.piece_jointe_telechargeable`, et
  cette fonction porte bien ses **deux** membres — statut `clean` et visibilité du message.

- **`scripts/verify-timeline.sh` : une dégradation qui ne mordait plus, et c'était la deuxième
  fois** (`CRM-044`, INC-191, même décision). Le harnais prétendait élargir le vocabulaire du fil à
  `mail_received` en recopiant la liste à la main. Ce vocabulaire porte quatorze valeurs depuis
  `CRM-057`, `CRM-058` et `CRM-081` : la « dégradation » était donc un **rétrécissement**, refusé
  par les lignes déjà écrites, et la « restauration » un rétrécissement plus grand encore. Les deux
  échouaient en silence et le harnais annonçait « dégradation non vue » alors que rien n'avait bougé
  — la forme la plus discrète de la preuve morte, et une note du fichier la décrivait déjà pour
  l'occurrence précédente.

  Le vocabulaire est désormais **lu en base** et la restauration réécrit la définition relevée à
  l'ouverture, à l'octet près : plus aucune liste recopiée, donc plus aucun rétrécissement possible.
  **Une seconde mesure a corrigé la dégradation elle-même** : ajouter un jeton inventé ne la faisait
  toujours pas mordre, l'assertion qui fige la définition entière vivant dans une autre suite. Le
  jeton ajouté est donc `commented`, que la suite rejouée par ce harnais exige de voir refusé — un
  commentaire n'écrit aucun événement, le fil est unifié à la lecture.

- **`scripts/verify-copie-workflow.sh` vérifie que la copie REPRODUIT sa source** (`CRM-032`,
  INC-191, même décision). Il figeait « sept étapes, onze transitions, sept champs… » ; la
  sous-tranche 4d de `CRM-060` a posé deux sélecteurs de plus sur le workflow source, et la copie
  les a fidèlement repris — le harnais rougissait donc au moment même où la copie faisait
  exactement ce qu'on lui demande. Les cinq dimensions sont désormais comparées **à la source**,
  comptée à l'exécution, avec un témoin qui interdit à l'égalité d'être verte sur deux workflows
  vides.

- **Deux défauts réels de harnais, trouvés par mesure et corrigés à leur cause** (INC-195 et
  INC-196, même décision). `scripts/verify-copie-workflow.sh` rejoue la migration 19, qui redéfinit
  `move_card` : la 19 n'en est plus la dernière autorité depuis le lot G, si bien que le harnais
  sortait sur une fonction **amputée** de la conservation du motif, de sa borne de longueur et des
  blancs Unicode — en annonçant « aucune anomalie ». Une session qui aurait enchaîné les harnais
  dans cet ordre aurait lu une régression de `move_card` là où il n'y en avait pas. Quatrième
  occurrence du mécanisme d'INC-154 ; chaque rejeu est désormais suivi du lot G.

  `scripts/verify-move-card.sh`, de son côté, déposait **un commentaire à chaque exécution** : la
  ligne de son contrat d'API qui éprouve le succès fournit un motif, et `move_card` conserve ce
  motif depuis le lot G. Le jeu de démonstration gonflait sans borne. Le motif est retiré, et le
  harnais compare maintenant la population de commentaires à son instantané d'ouverture — un
  résidu de cette famille se dénoncera désormais lui-même.

- **L'annexe A du manuel est remise au véritable état** (`CRM-047`, même décision) : seize
  questions de formulaire actives au lieu de douze, vingt-trois réponses au lieu de vingt et une.
  Le compte de commentaires, lui, n'a pas été « corrigé » — il était juste, et c'est la base qui
  était fausse, gonflée par le résidu ci-dessus. `scripts/verify-manual.sh` rend
  **127 contrôles, aucune anomalie**.

- **`scripts/verify-preuves-refus.sh` : trois garde-fous qui punissaient l'enrichissement**
  (`CRM-014`, INC-191, INC-175, même décision). Il exigeait **exactement** cinquante-cinq
  assertions et **exactement** soixante-six politiques ; la base en porte cinquante-huit et cent
  trois, les objectifs, budgets, coûts, contacts et la corbeille en ayant ajouté depuis. Un lecteur
  pressé aurait pu lire « 103 politiques attendues 66 » comme une brèche d'autorisation. Les deux
  deviennent des **planchers** — ce qui doit alarmer est une preuve ou une politique **retirée**,
  jamais ajoutée. Le compte de scénarios reste une égalité, et le motif est écrit : lu dans la
  sortie de Playwright, il dit « aucun scénario n'a été silencieusement sauté ».

- **Deux harnais appelaient `docker compose up` nu, et cassaient MinIO pour toute la suite de la
  série** (INC-197, même décision). `verify-colonnes-protegees.sh` et
  `verify-move-card-to-channel.sh` rejouaient le `migrations-runner` sans `--env-file` ni le second
  fichier de composition : le cas exact de la décision 471. MESURÉ ce jour — `storage` et `db`
  recréés avec la configuration de base, `AWS_ACCESS_KEY_ID` perdu, MinIO rendant
  `InvalidAccessKeyId`, et `verify-preuves-refus.sh` annonçant « la preuve n° 9 n'est pas exercée »,
  un verdict qui ne parle pas du produit. Les deux appels portent désormais la commande complète.

#### Ajouté

- **Le jeu de démonstration montre enfin une affaire EN RETARD, et sa pastille rouge**
  (`CRM-046` tranche 3, `docs/SPEC-seed.md` §9.12, `docs/SPEC-workflow-engine.md` §7.4,
  `docs/DESIGN_SYSTEM.md` §5.1). Chaque carte du board porte le temps passé à son étape, et cette
  pastille vire au rouge au-delà du seuil de relance : c'est le signal qui fait remonter l'affaire
  qu'on oublie. Sur le jeu de démonstration, il ne s'allumait **jamais** — le seed remettait
  l'ancienneté de ses quarante affaires à zéro à chaque application, contre des seuils de cinq à
  trente jours. Une personne qui découvrait le produit ne voyait donc jamais ce à quoi il sert.

  « Audit sécurité applicative » est désormais posée à **30 jours** d'une étape dont le seuil est de
  **14**, seule dans sa colonne, la colonne voisine gardant deux affaires fraîches : la bascule et
  son contraste — pastille rouge, pastille neutre, et pas de pastille du tout à l'étape « Livré »,
  qui ne porte aucun seuil — se voient sur le board sans rien fabriquer. Les trente-neuf autres
  affaires continuent de repartir à zéro : le pipeline de démonstration reste sain, avec un unique
  retard voulu.

  **Deux garde-fous sont retournés, jamais retirés** : un contrôle de `scripts/verify-board.sh` et
  un scénario de `e2e/api/board.spec.ts` figeaient l'absence que cette tranche comble. Ils mesurent
  désormais la présence — exactement une affaire au-delà de son seuil, et c'est celle-là —, et le
  harnais reçoit sa contre-épreuve : vieillir une seconde affaire le fait échouer. La bascule est
  en outre prouvée **à l'écran, sur la donnée réelle et sans aucune substitution réseau**
  (`e2e/ui/anciennete-board.spec.ts`), là où elle ne l'était que contre une réponse fabriquée.

- **Un écran pour déclarer les adresses d'expédition : « Réglages ▸ Identités d'expédition »**
  (`CRM-089`, `docs/SPEC-mail-subsystem.md` §22, `docs/DESIGN_SYSTEM.md` §5.35, `docs/manual.md`
  chapitre 4.13). Jumelle de l'écran ci-dessous, et elle referme l'écart « aucun écran » que
  `CRM-053` portait depuis sa livraison : la moitié **sortante** existe désormais.

  L'écran liste les identités visibles par l'appelant — la RLS posée par `CRM-053` décide seule de
  ce que chacun voit —, et son formulaire déclare ou corrige une identité par le seul chemin
  d'écriture ouvert par cette unité. L'adresse d'expédition est en tête de ligne, précédée du nom
  affiché quand il existe, sous la forme `Nom <adresse>` — celle que verra le destinataire.

  **Trois règles d'écriture, mesurées et non déduites.** Un mot de passe laissé vide n'est pas
  envoyé, et conserve donc le secret enregistré. Un nom d'expéditeur, lui, est **toujours** envoyé,
  y compris vide : l'omettre le rendrait ineffaçable. Le quota quotidien et la signature ne sont
  jamais envoyés, pour la même raison inverse — rien ne saurait les ramener à leur valeur d'origine
  une fois posés, et un champ qui ne sait pas revenir en arrière est un piège.

  **Une conséquence du modèle est dite plutôt que masquée** : l'adresse d'expédition fait partie de
  ce qui identifie une configuration, si bien que la changer **déclare une seconde identité** au
  lieu de renommer la première. L'écran l'écrit sous le champ, ne l'interdit pas, et relit la liste
  après l'enregistrement — les deux lignes apparaissent alors, plutôt que d'être devinées.

  Les refus de la base sont traduits par un dictionnaire fermé, et **aucun corps d'erreur du
  serveur n'est affiché** : il contient la ligne fautive entière, référence du secret comprise
  (`INC-193`, inchangée).

  Ce que l'écran ne fait pas, et qui est nommé : aucun test de connexion depuis l'interface — la
  route qui l'exécute est interne au service de messagerie et exige son jeton d'API —, aucune
  suppression, aucun quota, aucune signature.

- **Un écran pour déclarer les boîtes de réception : « Réglages ▸ Comptes de messagerie
  entrante »** (`CRM-088`, `docs/SPEC-mail-subsystem.md` §21, `docs/DESIGN_SYSTEM.md` §5.34,
  `docs/manual.md` chapitre 4.12). Le §2.3 du sous-système de messagerie décrivait ces formulaires
  depuis `CRM-000`, et le §13.1 les avait différés vers « une unité de réglages restant à créer »
  qu'aucune ligne du backlog ne portait : `CRM-052` et `CRM-053` traînaient depuis l'écart « aucun
  écran ». La moitié **entrante** est livrée.

  L'écran liste les boîtes visibles par l'appelant — la RLS posée par `CRM-052` décide seule de ce
  que chacun voit — et porte un formulaire qui **crée** ou **corrige** une boîte par le seul chemin
  d'écriture existant, `upsert_mail_inbound_account`. Aucune migration, aucune politique, aucune
  fonction nouvelle : tout le contrat backend existait, c'est la surface qui manquait.

  **Le mot de passe n'est jamais affiché, et un champ laissé vide CONSERVE le secret enregistré** —
  le paramètre est alors omis de l'appel, jamais envoyé vide. Sur une boîte qui n'existe pas encore
  il est obligatoire, et le texte d'aide le dit au lieu de promettre une conservation inexistante.

  **Aucune commande n'est éteinte d'avance selon le rôle** : une lectrice voit l'option « boîte
  système », l'envoie, et lit le refus traduit — mesuré, elle configure en revanche **sa propre
  boîte**, la fonction n'exigeant l'administration que pour la boîte système ou celle d'autrui.

  **Aucun corps d'erreur du serveur n'atteint l'écran** : les refus sont traduits par un
  dictionnaire fermé de onze issues, avec un repli nommé pour ce qui n'est pas reconnu. Le motif est
  mesuré, et il est sérieux — voir `INC-193` ci-dessous.

  **Écarts nommés plutôt que suggérés** : aucun bouton « Tester la connexion » depuis l'écran — la
  route interne du service exige un jeton qu'un navigateur ne peut pas porter —, aucune suppression
  de boîte, aucun paramètre d'ingestion éditable, et aucune identité sortante SMTP (`CRM-053` garde
  son écart).

- **Un harnais rejouable pour cet écran** (`scripts/verify-mail-comptes.sh`, `CRM-088`,
  `docs/SPEC-mail-subsystem.md` §21.11 bis). Les preuves de l'écran existaient mais n'étaient
  rejouables qu'à la main, commande par commande ; elles le sont désormais d'un seul geste, avec
  leurs compteurs figés et leurs trois dégradations réelles.

  Ce que le harnais ajoute et qu'aucune preuve existante ne couvrait : les **cinq noms de
  contrainte** sur lesquels l'écran classe ses refus sont relus **en base**. Ce sont des
  identifiants du schéma ; si une migration en renommait un, l'écran retomberait silencieusement
  sur son repli « refus inconnu » et toutes les preuves resteraient vertes, puisqu'elles simulent
  la réponse du serveur.

#### Décidé

- **Une colonne révoquée ressort par le corps d'un refus de contrainte** (`INC-193`,
  `docs/INCONSISTENCY_REPORT.md`, `docs/JOURNAL.md` décision 492). MESURÉ en écrivant `CRM-088` : le
  champ `details` d'un refus `23514` rendu par PostgREST contient la **ligne fautive entière**,
  `secret_id` compris — la seule colonne que `CRM-052` révoque à `authenticated`, et dont la preuve
  de refus n° 6 dit qu'« aucun chemin PostgREST ne peut l'exposer ». La référence relevée dans le
  `details` est exactement celle que la clé de service lit.

  **Le comportement est laissé inchangé** et l'arbitrage est demandé au responsable, la sécurité des
  données ne se tranchant pas seule (`CLAUDE.md` §26). Ce qui est acquis dès maintenant : l'écran de
  `CRM-088` n'affiche **jamais** ce corps d'erreur, ce qui borne la divulgation à qui appelle l'API
  directement — ce n'est pas une correction, et le dire autrement serait mentir.

- **La production migrera par le `migrations-runner`, sur geste explicite, et le retour arrière est
  l'instantané de la VM** (`docs/JOURNAL.md` décision 489, unité `CRM-087`, `docs/PROD_MIGRATIONS.md`
  §3.1 et §6). Le contrat de déploiement demandait à un humain d'appliquer 52 migrations une par
  une : cela ne passe pas à l'échelle d'une livraison ordinaire. La production les appliquera par le
  conteneur qui le fait déjà en développement — rejeu intégral du répertoire, une transaction par
  fichier, aucun registre — dans une **fenêtre de maintenance** ouverte par `./runProd.sh --migrate`.

  **`APPLY_MIGRATIONS=false` reste l'invariant du fichier d'environnement de production**, et la
  garde qui l'exige est conservée : un lancement ordinaire, un redémarrage d'hôte ou le
  redéploiement d'un service ne migrent rien. La surcharge vaut pour la seule invocation du geste et
  n'écrit jamais dans `.env` — une migration doit être un geste, pas un état.

  **Le retour arrière change de nature** : la production prend un instantané complet de sa machine
  virtuelle avant la fenêtre, et le restaurer annule la migration d'une seule main. Le prix est dit
  plutôt que découvert — restaurer le point de contrôle détruit **tout ce qui a été écrit depuis**,
  ce qui fait de la migration une fenêtre à accès fermé et non un geste sur une production ouverte.
  Les annulations SQL par migration restent documentées pour le cas où cette perte est inacceptable.

  **Un défaut du chemin manuel a été trouvé en le documentant, et sera fermé par l'unité.** MESURÉ :
  **18 migrations sur 52** émettent `notify pgrst, 'reload schema'`, les 34 autres non. L'écart est
  invisible en développement, où `rest` attend la fin du runner, et visible en production dès qu'on
  applique sur une pile en marche : une table neuve répond `404` jusqu'au redémarrage suivant.
  `CRM-087` fait émettre la notification par le runner, une fois, après un passage réussi.

  Rien de ce qui précédait n'était livré ; ce chunk livre la mécanique — voir « Ajouté » ci-dessous.
  La voie manuelle fichier par fichier reste disponible (`docs/PROD_MIGRATIONS.md` §3.3), utile pour
  appliquer une migration isolée hors fenêtre.

#### Ajouté

- **`./runProd.sh --migrate`** (`CRM-087`, `docs/JOURNAL.md` décision 489) — ouvre la fenêtre de
  maintenance décrite au §3.1 de `docs/PROD_MIGRATIONS.md`. Le script surcharge `APPLY_MIGRATIONS`
  **pour la seule invocation** par l'environnement passé à Compose, sans jamais réécrire `.env` (la
  garde `APPLY_MIGRATIONS=false` du lancement ordinaire est conservée telle quelle) ; il exige la
  confirmation que l'instantané de VM est pris — « oui » demandé au terminal, ou
  `--instantane-verifie` hors terminal ; il force la recréation du `migrations-runner`, conteneur à
  usage unique déjà sorti que Compose ne relancerait pas autrement. La confirmation est éprouvée
  AVANT `require_docker` : `scripts/verify-scripts.sh` peut prouver la garde sans démon Docker.

- **`supabase/docker/migrations-runner/apply-migrations.sh` recharge le cache de PostgREST** — après
  toutes les migrations, une seule fois, `notify pgrst, 'reload schema';`. MESURÉ : 18 des 52
  migrations émettaient déjà cette notification, les 34 autres non ; en développement l'écart est
  invisible (`rest` attend la fin du runner), en production sur pile en marche il faisait qu'une
  table créée par l'une des 34 répondait `404` jusqu'au redémarrage suivant. Le poser dans le
  runner ferme le défaut pour toutes les migrations à venir. La notification n'est jamais
  transactionnelle : son échec n'invalide pas le passage.

- **`scripts/verify-scripts.sh` éprouve les gardes de `--migrate` et le rechargement du cache**
  (six contrôles nouveaux) : refus hors TTY sans confirmation d'instantané, refus sur profil dev,
  refus sur `APPLY_MIGRATIONS=true`, `.env` inchangé, émission unique du `notify pgrst` en fin de
  passage réussi, et échec en cours de répertoire qui rend un code non nul, n'émet aucun notify et
  n'annonce aucun succès.

- **La garde de confirmation d'instantané est désormais éprouvée AU terminal, avec un vrai PTY**
  (`CRM-087`, `docs/JOURNAL.md` décision 491, `scripts/lib/spawn-pty.py`). Le harnais couvrait la
  branche « hors terminal interactif » — refus quand `[ -t 0 ]` est faux — et laissait la branche
  « au terminal » couverte par simple lecture de code, ce qui laissait `CRM-087` en `[~]` sur ce
  point. Deux contrôles nouveaux comblent l'écart : (i) la saisie « non » entraîne le refus, nomme
  la garde et n'atteint jamais Docker ; (ii) la saisie « oui » laisse la garde libérer le geste, et
  `require_docker` échoue immédiatement sur un `DOCKER_HOST` volontairement bidon — ce message ne
  peut apparaître qu'APRÈS la confirmation, il prouve donc son acceptation sans qu'aucun conteneur
  ne soit créé. Le petit utilitaire `scripts/lib/spawn-pty.py` n'a aucune dépendance externe et ne
  sert qu'au harnais.

- **La série entière des `scripts/verify-*.sh` REJOUÉE en une session, en mode `--rapide`** —
  soixante harnais, trente-six verts et vingt-quatre rouges, tous triés et consignés dans
  `docs/INCONSISTENCY_REPORT.md`. **INC-190, INC-191 et INC-192** posent le constat : la série
  entière tient dans une session dès qu'on emploie l'option `--rapide` sur les trente-sept harnais
  qui la portent ; le motif de forme invoqué par cinq unités du backlog (`CRM-080` tranches 1-3,
  `CRM-082`, `CRM-083`) est caduc. Chacune des cinq entrées a été **soldée** : `CRM-082` et
  `CRM-083` restent `[~]` pour d'autres raisons déjà consignées ; les trois tranches de `CRM-080`
  attendent un arbitrage du responsable sur le §INC-190 avant leur passage à `[x]`. Sept harnais
  figent une absence qu'une unité ultérieure a comblée (**INC-191**) et rougissent de leur propre
  succès ; un huitième (**INC-192**) cherche un `@spec` dans une fenêtre trop étroite de
  `RouteCard.tsx`.

- **Le harnais de preuves de la mise en sommeil** (`CRM-081`, `docs/SPEC-cards.md` §16 bis,
  `scripts/verify-snooze.sh`). Six tranches ont livré le sommeil des affaires puis des fils de
  messagerie, et leurs preuves vivaient dispersées entre treize fichiers : aucune commande ne
  disait, en un verdict, si l'unité tenait encore. C'est ce que ce harnais ajoute — et rien
  d'autre : il n'écrit aucune preuve nouvelle, il rejoue celles qui existent et refuse de rendre
  vert quand l'une d'elles a cessé de mesurer quelque chose.

  Il constate d'abord en base ce que les tranches ont posé : les quatre gestes avec leur signature
  entière, la fermeture en écriture directe de `cards.snoozed_until`, le vocabulaire du fil à
  quatorze valeurs, le trigger qui écrit la trace, et la table du sommeil de fil avec ses
  privilèges — lisible par le client, jamais écrivable. Le plus précieux de ces constats est la
  colonne fermée : rouverte, l'écran pourrait écrire une échéance sans passer par la garde, et les
  quatre refus deviendraient contournables **sans qu'aucune preuve d'API ne rougisse**, puisque
  celles-ci interrogent les fonctions et non la colonne.

  Il vérifie ensuite que le seed démontre les **deux** états — une affaire endormie, une affaire
  dont le sommeil est échu. L'une des deux disparaîtrait que la moitié des scénarios mesurerait un
  état absent : le filtre rendrait le même écran dans ses deux modes, et il rendrait vert.

  **Sa non-complaisance est éprouvée, pas affirmée** : cinq règles sont réellement retirées, une à
  la fois, et la suite qui tient chacune doit rougir — l'instant retiré du prédicat de sommeil, le
  filtre d'exclusion réduit à une forme qui écarterait toutes les affaires jamais endormies, le
  défaut de la bascule inversé, la racine des références ignorée, et le refus d'échéance passée
  retombé en « inconnu ». Les fichiers sont ensuite comparés octet à octet à leur instantané
  d'avant dégradation.

  **Le premier rejeu a trouvé un défaut du harnais lui-même, corrigé à sa cause.** Deux
  dégradations sont restées non vues : celles du filtre. Leur preuve n'était pas absente — elle
  vivait dans la suite de la vue liste, là où ces règles sont consommées. Chaque dégradation nomme
  désormais la suite qui doit la voir, ce qui dit **laquelle** des preuves tient **laquelle** des
  règles ; élargir le jeu rejoué aurait rendu vert au même prix, en perdant cette information.

- **L'exploitation des sauvegardes : supervision, runbook et rotation** (`CRM-080` tranche 3,
  `docs/SPEC-backups.md` §16 à §21, `docs/RUNBOOK-sauvegardes.md`, `docs/DAT.md` §10). Le dépôt
  savait produire une sauvegarde chiffrée, puis la restaurer et le prouver. Il sait maintenant
  **surveiller qu'elle a bien lieu** — ce qui est le mode d'échec le plus dangereux, parce qu'il est
  silencieux : une tâche planifiée qui ne tourne plus ne produit aucune erreur, et personne ne s'en
  aperçoit avant d'avoir besoin de l'archive.

  `scripts/backup-supervision.sh` regarde le répertoire de sauvegardes et rend un verdict sur neuf
  points : une archive existe-t-elle, est-elle récente, est-elle bien chiffrée, pour le bon nombre
  de destinataires, sa taille ne s'est-elle pas effondrée, une écriture est-elle morte en route, la
  rétention s'applique-t-elle encore, la copie hors site est-elle à jour, et l'exercice de
  restauration a-t-il eu lieu récemment. Lancé avec `--cron`, **il ne dit rien quand tout va bien** :
  un rapport vert quotidien apprend à ignorer les courriels de la sauvegarde, ce qui supprime
  l'alerte plus sûrement que de ne pas l'écrire.

  **Il ne détient aucune clé de déchiffrement, et c'est délibéré.** L'hôte qui sauvegarde ne peut
  relire aucune de ses propres archives — sa compromission ne livre donc pas l'historique. Ce que la
  supervision lit tient dans l'en-tête, qui est en clair : le fait que le fichier soit bien une
  archive chiffrée, et le nombre de destinataires pour lesquels elle l'a été. Elle ne peut donc pas
  prouver qu'une archive est restaurable — et elle ne le prétend pas : c'est l'exercice mensuel, sur
  un poste distinct, qui le prouve, et le neuvième contrôle surveille qu'il a bien lieu.

  **Une mesure a changé la conception, et évité une supervision qui aurait menti.** Une copie hors
  site faite par `cp` ou `rsync` reçoit une date de modification **fraîche**. Juger la fraîcheur sur
  cette date déclarerait « à jour » une copie vieille d'un mois qu'on vient de recopier — exactement
  le sinistre que ce contrôle existe pour détecter. La fraîcheur est donc calculée sur l'horodatage
  porté par le **nom** de l'archive, que rien ne réécrit ; et la preuve exige qu'une copie périmée
  mais recopiée à l'instant **reste** en alerte.

  **Un runbook de production** (`docs/RUNBOOK-sauvegardes.md`) porte ce qu'un humain doit faire :
  la planification quotidienne et la supervision horaire, sous `systemd` comme sous `cron` ; la
  copie hors site et ses deux règles ; la **rotation des clés de chiffrement**, qui ajoute la
  nouvelle avant de retirer l'ancienne et exige un exercice entre les deux ; la conservation des
  clés privées anciennes, sans lesquelles tout l'historique encore conservé devient illisible ; la
  conduite à tenir pour chacune des neuf alertes ; et la restauration d'une production, décrite pas
  à pas et **volontairement non automatisée**.

  **Une question laissée ouverte a été tranchée** : les rôles PostgreSQL et leurs mots de passe
  n'entrent pas dans l'archive. Ils relèvent de la configuration, non des données. En contrepartie,
  le runbook fait de la sauvegarde de cette configuration — le fichier d'environnement de
  production, les clés de chiffrement — une obligation d'exploitation à part entière : une archive
  parfaite et une configuration perdue ne restaurent rien.

  Preuve : `scripts/verify-exploitation.sh`, **59 contrôles, aucune anomalie**. Chaque contrôle est
  éprouvé par dégradation volontaire, et dans les deux sens — un contrôle qui alerterait toujours
  passerait sinon inaperçu.

- **La restauration prouvée des sauvegardes** (`CRM-080` tranche 2, `docs/SPEC-backups.md` §10 à
  §15, `docs/DAT.md` §10). `scripts/restore-drill.sh` prend une archive chiffrée et la **restaure
  pour de bon**, dans un environnement **jetable** qu'il monte lui-même et détruit ensuite. Une
  sauvegarde jamais restaurée n'est pas une sauvegarde ; le dépôt peut désormais le vérifier au
  lieu de l'espérer.

  L'exercice refuse un format d'archive qu'il ne connaît pas, vérifie **toutes** les empreintes du
  manifeste **avant** de restaurer quoi que ce soit, puis compare sept invariants avec la pile de
  référence : le nombre de tables, les politiques d'autorisation et leur activation, les comptes
  d'utilisateurs, d'affaires et de messages, le dépôt objet, et surtout le **déchiffrement effectif
  d'un mot de passe de messagerie**.

  **Ce dernier point est le cœur, et il a été mesuré plutôt que supposé.** Restaurée avec une clé
  de chiffrement étrangère, la base rend tous les autres contrôles **identiques** — mêmes tables,
  mêmes politiques, mêmes comptes. Seul le déchiffrement voit la différence. Un exercice qui se
  contenterait de compter des lignes rendrait donc vert sur une sauvegarde dont les mots de passe
  sont irrécupérables.

  **L'environnement jetable ne peut pas toucher la pile en fonctionnement.** Il ne publie aucun
  port, ne rejoint aucun réseau de la pile, et la destruction ne connaît que les deux noms que
  l'exercice a lui-même créés — jamais un motif, jamais une liste. Un nom déjà pris fait refuser
  l'exercice avant toute création, et le harnais vérifie que le conteneur étranger **survit**.

  `scripts/verify-restauration.sh` rejoue tout cela sur la vraie pile — **35 contrôles, aucune
  anomalie**, deux exécutions —, dont la dégradation volontaire de la clé de chiffrement, six refus
  éprouvés, et un objet témoin déposé avant la sauvegarde pour que le chemin des objets soit prouvé
  et non déduit d'un dossier vide.

  Nouvelle variable `RESTORE_AGE_IDENTITY_FILE`, documentée dans `.env.example`. Elle désigne la
  **clé privée** et vit sur un poste **distinct** de l'hôte qui sauvegarde : celui-ci ne détient
  que des clés publiques et ne peut relire aucune de ses propres archives.

- **Les sauvegardes chiffrées de la pile** (`CRM-080` tranche 1, `docs/SPEC-backups.md`,
  `docs/DAT.md` §10). `scripts/backup.sh` produit **une** archive chiffrée par exécution :
  `p2enjoy-sauvegarde-<horodatage UTC>.tar.age`. Elle porte le dump complet de la base, la **clé
  racine du coffre à secrets** et, quand le dépôt objet est local, son contenu.

  **La clé racine est obligatoire, et son absence fait échouer la sauvegarde.** Elle vit hors du
  répertoire de données de PostgreSQL : une sauvegarde qui n'emporterait que la base laisserait
  tous les mots de passe de messagerie chiffrés et **illisibles**, et il faudrait les ressaisir un
  par un. Le produit refuse donc de fabriquer une archive qui donnerait la confiance d'une
  sauvegarde sans en avoir la valeur.

  **Le chiffrement n'emploie que des clés publiques.** La machine qui sauvegarde ne peut relire
  aucune de ses propres archives : la clé privée vit ailleurs. Une machine de sauvegarde
  compromise ne livre donc pas l'historique.

  L'archive porte un **manifeste** lisible donnant l'empreinte de chacune de ses parties, elle
  n'apparaît sous son nom définitif qu'une fois **entièrement écrite** — jamais une écriture en
  cours ne peut être prise pour une sauvegarde valide —, et la **rétention** n'efface que les
  archives du produit, en **énumérant** chaque suppression. Trois réglages la gouvernent
  (`BACKUP_AGE_RECIPIENTS_FILE`, `BACKUP_OUTPUT_DIR`, `BACKUP_RETENTION_DAYS`), documentés dans
  `.env.example`.

  **Ce qui n'est PAS encore livré, et il faut le dire** : rien n'a encore été **restauré**. La
  restauration dans un environnement jetable, la comparaison des invariants et le runbook de
  production sont les tranches 2 et 3 de la même unité. Une sauvegarde jamais restaurée n'est pas
  une sauvegarde.

- **L'inbox montre enfin la suggestion de classement, et la range d'un seul geste** (`CRM-060`
  sous-tranche 2 bis, `docs/SPEC-contacts.md` §8.8, `docs/DESIGN_SYSTEM.md` §5.4 ter,
  `docs/manual.md` §4.15). Depuis le 2026-08-18, le produit **calcule** une suggestion à l'arrivée
  d'un courrier : quand l'expéditeur est un contact du carnet rattaché à **une seule** affaire en
  cours, cette affaire est retenue comme indice. Cette suggestion vivait en base sans qu'aucun
  écran ne la montre.

  Le panneau de lecture d'un message **non classé** porte désormais un encadré « **Suggestion de
  classement** » : il nomme l'affaire, la rend **cliquable** pour aller la vérifier, écrit la raison
  en toutes lettres — « l'expéditeur est un contact rattaché à cette affaire » — et propose
  « **Classer dans cette affaire** ».

  **C'est une suggestion, pas une décision.** Elle ne range rien toute seule ; « Classer dans une
  affaire » reste offert à côté avec la liste complète, parce qu'une suggestion peut désigner la
  mauvaise affaire ; elle n'accorde **aucun droit** — sans le droit d'écrire sur l'affaire proposée,
  le geste est refusé comme un rangement à la main ; et elle **n'apparaît pas du tout** lorsque
  l'affaire suggérée n'est pas lisible par celui qui regarde, le produit ne nommant jamais ce qu'il
  cache. Aucune date, aucun score : la règle ne produit ni l'une ni l'autre.

- **Un correspondant de démonstration, et un quatrième courrier qui arrive pour de bon**
  (`CRM-060` sous-tranche 2 bis, `docs/SPEC-mail-subsystem.md` §11.4, `docs/SPEC-seed.md` §2.19).
  L'environnement de développement provisionne une **boîte extérieure** — celle d'un contact du
  carnet, sur son propre domaine —, et le jeu de démonstration lui fait **réellement expédier** un
  message vers la boîte de l'espace de travail. Il y arrive non classé **et suggéré**, ce qui rend
  l'encadré ci-dessus démontrable sur des données réelles plutôt que sur un écran vide. Rien n'est
  forgé en base : la soumission est authentifiée et la relève est réelle. Cette boîte n'appartient
  pas au produit — le CRM n'y relève jamais.

- **L'onglet « À saisir » : les coûts réels se saisissent à la suite, sans ouvrir les affaires une
  par une** (`CRM-086` tranche 6b, `docs/SPEC-costs.md` §4.0 et §4.8, `docs/DESIGN_SYSTEM.md` §5.31,
  `docs/manual.md` §5 octies). Les deux écrans de coûts — celui d'un track et celui de l'espace de
  travail — portent désormais **deux onglets**. « Vue d'ensemble » est le graphique déjà livré ;
  **« À saisir »** liste les dépenses **en attente de leur coût réel**, de la plus ancienne à la
  plus récente, et permet de les renseigner **à la suite** : on tape un montant, `Entrée`, et le
  curseur passe à la ligne suivante. Il n'y a aucun bouton d'enregistrement — chaque ligne s'écrit
  pour elle-même —, et `Échap` annule la saisie en cours.

  **Une ligne enregistrée ne disparaît pas sous vos doigts** : elle reste à sa place, marquée
  « Enregistré », jusqu'au prochain chargement de l'onglet. La retirer aussitôt ferait remonter les
  lignes suivantes pendant que l'on tape, et écrire une valeur dans la mauvaise ligne. **Saisir `0`
  signifie « finalement rien dépensé »** et retire la ligne de l'attente ; laisser le champ vide l'y
  laisse — la distinction est écrite sous la table, avec la consigne clavier.

  **Les dépenses des budgets clôturés y figurent**, avec une pastille neutre « clôturé » : c'est
  précisément après la clôture que les factures arrivent, et les exclure viderait l'onglet de son
  usage. **Une ligne qu'on peut lire sans pouvoir la modifier reste affichée**, champ désactivé et
  motif écrit sous lui, jamais masquée ; et lorsque aucune n'est modifiable, la table le dit en
  tête. L'onglet porte un **compteur** — le nombre de lignes qu'il liste —, qui peut légitimement
  différer du nombre écrit sous le graphique : celui-ci exclut les budgets clos et compte par
  devise.

  L'onglet vit dans l'adresse (`?onglet=saisir`) : il se partage, se recharge, et le bouton
  « précédent » du navigateur y revient.

- **Le socle de l'onglet « À saisir » des écrans de coûts** (`CRM-086` tranche 6a,
  `docs/SPEC-costs.md` §4.8, §4.8.1 et §4.8.2, `docs/SCHEMA.md` §9 bis.8). Rien n'est encore visible
  à l'écran — la surface est la tranche 6b —, mais tout ce dont elle a besoin existe et est prouvé :
  la lecture des lignes de dépense **dont le coût réel n'est pas encore saisi**, dans la portée d'un
  track ou de tout l'espace de travail, **budgets et occurrences clôturés compris** — c'est
  précisément après la clôture que les factures arrivent ; l'ancienneté de chaque ligne, comptée
  depuis le jour où la dépense a été engagée ; et l'enregistrement du montant réel, qui n'écrit que
  lui et distingue le succès, le refus et le cas où l'écriture n'a rien touché.

  **La base dit désormais, ligne par ligne, qui a le droit de saisir.** L'onglet doit rendre une
  ligne qu'on peut lire mais pas modifier **en lecture seule avec son motif**, jamais la masquer :
  c'est le seul endroit du produit où l'écran doit connaître un droit d'écriture avant d'afficher
  son champ. Ce droit est donc rendu par la base elle-même, dans la même requête et sans appel
  supplémentaire, plutôt que déduit d'un rôle — un même utilisateur écrit certaines affaires et pas
  d'autres.

  Le jeu de démonstration gagne **« Impression plaquettes »**, une dépense sans coût réel sur un
  budget **clôturé** : c'est le seul cas qui peuple réellement l'onglet avec une ligne close, et il
  manquait.

- **Les coûts de tout l'espace de travail se lisent d'un écran** (`CRM-086` tranche 5,
  `docs/SPEC-costs.md` §4.0, §4.4, §4.5 et §4.7, `docs/DESIGN_SYSTEM.md` §4 et §5.33). Une entrée
  **« Coûts »** rejoint la barre latérale, aux côtés d'Inbox, Contacts et Objectifs. Elle mène à un
  écran qui compare, **track par track**, ce qui était prévu à ce qui a réellement été dépensé : un
  groupe de barres par track, cumulant tous ses budgets ouverts. Le nom d'un track y est un **lien**
  vers ses propres coûts, budget par budget. Les **devises ne se mélangent jamais** : un histogramme
  par devise présente, chacun avec son titre — et rien de cette mécanique n'apparaît lorsqu'une
  seule devise est en jeu. La phrase « n lignes sans coût réel saisi, pour m € de prévisionnel »
  accompagne chaque cumul, comme sur les deux autres écrans de coûts.
  **Ce que cet écran montre dépend de ce que vous avez le droit de lire**, et il le dit : un budget
  d'un track qui vous est fermé n'entre dans aucun total, et deux collègues aux droits différents y
  lisent donc deux nombres différents sur les mêmes données. C'est voulu — un total juste au centime
  près qui laisserait deviner par soustraction l'existence d'un budget fermé serait une fuite, pas
  une commodité. Un track archivé ou mis à la corbeille n'y figure pas ; ses budgets restent
  lisibles depuis son propre écran de coûts.
  **Reste à venir** : l'onglet « À saisir ». L'unité reste ouverte.
- **Le détail d'un budget est atteignable, occurrence par occurrence** (`CRM-086` tranche 4,
  `docs/SPEC-costs.md` §4.0, §4.3, §4.4 et §4.7, `docs/DESIGN_SYSTEM.md` §5.9 et §5.30). Depuis
  l'écran de coûts d'un track, le nom d'un budget est désormais un **lien** vers sa fiche. Celle-ci
  compare le prévisionnel au réel **une paire de barres par occurrence** — là où l'écran du track
  les agrège toutes en une seule —, et un budget non récurrent y rend une paire unique. Sous le
  graphique, la **liste de ses lignes de coût** : l'affaire, la nature de la dépense, l'estimé, le
  réel et l'auteur de la saisie, avec l'accès à l'affaire d'un clic. Un sélecteur **filtre par
  occurrence** dès que le budget en porte. Un coût réel non saisi laisse sa cellule **vide** et
  n'est jamais rendu comme un zéro : la phrase « n lignes sans coût réel saisi » reste la seule à
  compter ce qui manque. Une occurrence qui n'a rien coûté **garde sa paire de barres à zéro** —
  qu'il ne se soit rien passé sur une période est une information. La fiche s'ouvre aussi sur un
  **budget clôturé**, dont les lignes restent lisibles, et le dit ; un budget récurrent qui n'a
  encore aucune occurrence l'écrit, avec la conséquence — aucune dépense ne peut lui être rattachée.
  Un budget qui n'existe pas, un budget fermé à vos droits et une adresse mal formée rendent le
  **même** écran : le distinguer divulguerait l'existence d'un budget que vous n'avez pas le droit
  de voir.
  **Restent à venir** : le cumul de l'espace de travail, et l'onglet « À saisir ». L'unité reste
  ouverte.
- **L'écran de coûts d'un track est atteignable** (`CRM-086` tranche 3, `docs/SPEC-costs.md` §4.0,
  §4.2, §4.4 et §4.7, `docs/DESIGN_SYSTEM.md` §4, §5.30 et §12.1). Une entrée **« Coûts »** apparaît
  dans la barre d'onglets d'un track, à côté de ses channels et séparée d'eux : elle mène à un écran
  qui compare, budget par budget, ce qui était prévu à ce qui a réellement été dépensé. Un **budget
  récurrent y apparaît agrégé**, toutes ses occurrences confondues, en une seule paire de barres ;
  un **budget clôturé n'y figure pas**. Sous le graphique, la phrase « n lignes sans coût réel
  saisi, pour m € de prévisionnel » apparaît dès qu'un réel manque, et **disparaît** quand tout est
  saisi — un avertissement permanent cesserait d'être lu. Un track qui porte des budgets dans
  plusieurs devises rend un histogramme par devise, jamais un total qui les additionnerait. L'entrée
  est offerte **même sur un track sans channel** : les budgets d'un track existent indépendamment de
  ses channels. Ce que vous voyez est ce que vos droits vous consentent : un budget que vous n'avez
  pas le droit de lire n'entre pas dans le total, et l'écran ne signale aucun manque — le signaler
  reviendrait à divulguer ce qu'il cache.
  **Deux corrections viennent avec cet écran** : un budget qui ne porte encore aucune dépense écrit
  désormais « aucune dépense rattachée » sous ses deux barres nulles, là où il se taisait ; et les
  valeurs affichées au-dessus de deux barres voisines ne se rejoignent plus, « 1 000 €880 € » se
  lisant comme un seul nombre.
  **Les deux autres écrans de coûts restent à venir** — le détail d'un budget occurrence par
  occurrence, et le cumul de l'espace de travail —, ainsi que l'onglet « À saisir ». L'unité reste
  ouverte.
- **Les écrans de coûts ont leur socle** (`CRM-086` tranches 1 et 2, `docs/SPEC-costs.md` §4.0,
  §4.2, §4.4 et §4.5, `docs/DESIGN_SYSTEM.md` §5.30). L'agrégation que partageront les trois écrans
  de coûts existe et est prouvée : le prévisionnel, le réel, le **compte des lignes dont le coût
  réel n'est pas encore saisi** et le montant prévisionnel qu'elles représentent — c'est la mention
  « n lignes sans coût réel saisi, pour m € de prévisionnel » sans laquelle un réel bas se lirait
  comme une économie alors qu'il n'est qu'une saisie en retard. Les **devises ne se mélangent
  jamais** sur un même axe : un track qui porte un budget en euros et un autre en francs rend deux
  histogrammes, et non un total qui additionnerait les deux. L'**histogramme** lui-même est livré —
  deux barres adjacentes par budget, la barre du réel passant en rouge lorsqu'elle dépasse le
  prévisionnel, la légende qui nomme les séries, la valeur de chaque barre en clair, et un
  **tableau équivalent** rendu sous le graphique, qui est la version que lit un lecteur d'écran et
  celle qui reste juste si la couleur ne passe pas. L'axe part **toujours de zéro** et l'échelle est
  commune aux deux séries : une échelle resserrée exagérerait visuellement l'écart que ces écrans
  existent pour comparer. Enfin, **aucun total n'est demandé au serveur** : les lignes sont lues
  sous l'identité de celui qui regarde, puis additionnées. Le total d'un profil restreint est donc
  plus petit que celui d'un administrateur, et c'est voulu — un total juste au centime près qui
  révélerait par soustraction l'existence d'un budget interdit serait une fuite, pas une précision.
  **Aucun de ces écrans n'est encore atteignable** : ni route, ni entrée de navigation, ni onglet
  « À saisir ». L'unité reste ouverte.
- **Une affaire porte ses lignes de coût** (`CRM-085` tranche 1, `docs/SPEC-costs.md` §2.3 et §3,
  `docs/SCHEMA.md` §9 bis.6). La table `card_costs` existe : une affaire porte **autant de lignes
  qu'elle a de natures de dépense** — « Publicité, estimé 100, réel inconnu » et « Production,
  estimé 350, réel 375 » sur la même affaire —, chacune rattachée à un budget de son track, avec un
  **estimé obligatoire** et un **réel facultatif**. Un réel non saisi n'est **pas** un réel nul : la
  colonne reste nulle, et aucun agrégat ne la compte pour zéro. Une ligne exige une **occurrence si
  et seulement si** son budget est récurrent, et cette occurrence doit appartenir à ce budget. Un
  budget ou une occurrence **clôturés** n'acceptent plus aucune ligne neuve et aucun déplacement de
  ligne — dans les deux sens, celui qu'on quitte comme celui qu'on rejoint —, **mais la saisie du
  coût réel y reste possible** : on clôt une campagne, puis les factures arrivent. La **lecture
  exige les deux droits à la fois**, sur l'affaire et sur le budget : une affaire lisible rattachée
  à un budget d'un track fermé ne rend aucune ligne, faute de quoi le nom et le montant d'une
  enveloppe interdite fuiraient. L'**écriture** appartient à quiconque travaille l'affaire, quand
  celle du budget reste réservée à l'administrateur : le budget est un cadre, l'affectation un
  geste. Un budget qui porte des dépenses devient **indestructible par la base elle-même**. Aucun
  écran n'est livré par cette tranche.

- **Une affaire dit ce qu'elle coûte** (`CRM-085` tranche 2, `docs/SPEC-costs.md` §4.6). La fiche
  d'une affaire porte désormais une section **« Coûts »** : la liste de ses lignes — nature, budget
  et devise, occurrence, estimé, réel —, l'**ajout**, la **modification** et la **suppression**. Le
  sélecteur de budget ne propose que les budgets **ouverts du track de l'affaire** ; si le budget
  choisi est **récurrent**, un **second sélecteur d'occurrence apparaît et devient obligatoire**, et
  ne propose que les occurrences ouvertes. Un budget récurrent qui n'a **aucune occurrence ouverte**
  n'est pas proposé du tout : le rattachement y serait refusé.
- **Un coût réel non saisi ne s'écrit jamais « 0 »** : la cellule porte un tiret, et « coût réel non
  saisi » pour qui lit à la voix. Sous la table, le total distingue l'estimé du réel et **compte ce
  qui manque** — « 1 ligne(s) sans coût réel saisi, pour 100.00 EUR de prévisionnel » —, sans quoi
  un réel bas se lirait comme une économie alors qu'il n'est qu'une saisie en retard. Les **devises
  ne se mélangent pas** : un total par devise présente, et rien de cette mécanique n'est visible
  quand il n'y en a qu'une.
- **Une dépense rattachée à un budget clôturé garde son coût réel saisissable**, et le formulaire
  s'ouvre encore sur elle : on clôt une campagne, puis les factures arrivent. Seule sa
  **suppression** est éteinte, avec son motif écrit et jamais masquée — la base la refuse à tout le
  monde, ce n'est pas une question de droits. Le budget clôturé porte une pilule « clôturé » dans
  la table.
- **Une affaire lisible dont le budget ne l'est pas ne rend aucune ligne**, et la section le montre
  comme un état vide plutôt que par un total à zéro : un total calculé sur zéro ligne affirmerait
  que l'affaire n'a rien coûté.
- **La clôture d'un budget compte désormais les lignes sans coût réel** (`CRM-084`, §4.1), ce qui
  restait dû : la confirmation dit combien de lignes attendent leur réel et rappelle qu'elles
  resteront saisissables. Elle distingue le décompte en cours, le décompte nul et la mesure
  impossible — dire « rien à saisir » quand la lecture a échoué serait un mensonge tranquille.
- **Les lignes de coût ont leur harnais de preuves dédié**, `scripts/verify-card-costs.sh`
  (`CRM-085`), qui rejoue le modèle en base, les captures, les preuves unitaires, pgTAP, l'API et
  l'interface, puis **dégrade réellement le module trois fois** en exigeant qu'une preuve rougisse à
  chaque fois.

- **Les budgets d'un track s'administrent à l'écran** (`CRM-084` tranche 2,
  `docs/SPEC-costs.md` §4.1). Sous l'administration de l'arborescence, chaque track déplié porte
  désormais sa **table des budgets** — nom, devise, enveloppe, récurrence, nombre d'occurrences
  ouvertes, état — et les gestes de gestion : créer, renommer, doter, rendre récurrent, réordonner,
  clôturer, rouvrir. Le formulaire et la confirmation vivent dans le flux de la page, jamais dans
  une fenêtre modale, et le focus entre dans le premier champ.
- **Les budgets clôturés sortent du chemin sans quitter l'historique** : ils sont masqués par
  défaut, et un interrupteur « afficher les budgets clôturés » les rend, avec leur état écrit en
  toutes lettres. Un budget clôturé garde sa commande de **réouverture**, et perd celle de clôture.
- **La colonne « occurrences ouvertes » compte les occurrences, pas les budgets** : une occurrence
  se clôture indépendamment de son budget, et le jeu de démonstration le montre — « Publicité
  2026 » est ouvert, porte deux occurrences, et n'en affiche qu'**une** ouverte. La colonne reste
  **vide** pour un budget simple, qui n'en porte aucune par construction : un « 0 » y laisserait
  croire qu'il pourrait en avoir.
- **L'enveloppe reste facultative, et vide n'est pas zéro** : laisser le champ vide signifie
  « l'enveloppe n'est pas décidée », et la cellule reste vide ; saisir `0` signifie « zéro
  décidé ». Un montant négatif est accepté — un avoir ou un remboursement en sont.
- **La clôture avertit sans empêcher** : la confirmation dit ce qu'elle fait des lignes de coût et
  que le nom du budget redevient disponible, et son bouton n'est jamais éteint — c'est une
  décision de gestion. Le **décompte** des lignes sans coût réel exigé par le §4.1 est livré depuis
  `CRM-085` tranche 2, `card_costs` existant désormais.
- **Un membre non administrateur voit les mêmes commandes, et son écriture est refusée à l'écran**
  avec son motif : aucune commande n'est masquée sur la foi d'un rôle lu au chargement, ce qui
  cacherait un geste permis le jour où ce rôle a changé.
- **Les budgets ont leur harnais de preuves dédié**, `scripts/verify-budgets.sh` (`CRM-084`),
  **43 contrôles**. Il rejoue en une commande la traçabilité des deux tranches, les captures des
  quatre paliers, le modèle réellement en base — index d'unicité **partiel**, huit politiques,
  aucun trigger de génération d'occurrences —, la suite pgTAP, la preuve d'API et le parcours
  d'interface, puis vérifie que celui-ci **rend le seed intact**. Il **dégrade réellement le code
  trois fois** et exige qu'une preuve rougisse à chaque fois.

- **Les budgets d'un track existent en base : créer, doter, rendre récurrent, clôturer**
  (`CRM-084` tranche 1, `docs/SPEC-costs.md` §2 et §3, migration `0050`). Un track porte des
  enveloppes ; une enveloppe récurrente porte des occurrences — « Janvier 2026 », « Février 2026 »
  — que l'on crée **une par une**. Le produit n'engendre aucun calendrier et ne fabrique pas
  « Mars » : un mois sans occurrence est une information, et la générer la détruirait.
- **Un budget ne se supprime pas, il se clôture — et sa clôture est réversible.** Le nom d'un
  budget clos est **libéré** : clôturer « Salon 2025 » puis en ouvrir un nouveau l'année suivante
  est un geste normal. Le revers est écrit et mesuré : rouvrir l'ancien devient impossible si son
  nom a été repris entre-temps.
- **La ligne de partage entre le cadre et le geste est posée** (`docs/SPEC-costs.md` §3) : seul un
  **administrateur du workspace** crée, dote ou clôture un budget, quand la lecture suit
  simplement le droit sur le track — droits fins compris. Un membre qui écrit les affaires d'un
  track n'y crée donc aucune enveloppe, et une personne qui ne lit pas un track n'apprend ni le
  nom ni le montant de ses budgets.
- **La récurrence est tenue des deux côtés** : on ne pose pas d'occurrence sur un budget simple,
  et on ne retire pas la récurrence d'un budget qui en porte déjà. Clôturer un budget ne clôt pas
  ses occurrences, et clôturer la dernière occurrence ne clôt pas le budget.
- **Le jeu de démonstration porte quatre budgets** : un simple sur un track fermé à la lectrice,
  un récurrent à deux occurrences dont une clôturée, un budget clôturé, et un en `CHF` pour que le
  regroupement par devise des écrans à venir ait de quoi se démontrer. Les deux clôtures sont
  posées par le **vrai geste**, un `PATCH`, jamais par une colonne écrite à la création.

- **Le canevas d'objectifs a son harnais de preuves dédié**, `scripts/verify-objectifs-canevas.sh`
  (`CRM-083`). Il rejoue, en une commande, la traçabilité des fichiers de l'écran, les captures des
  quatre paliers, les trois suites Vitest, la preuve d'API des refus hors interface et le parcours
  d'interface complet sur la pile seedée — puis il **dégrade réellement le code sept fois** et exige
  qu'une preuve rougisse à chaque fois. Il contrôle en outre quatre règles que ni une suite ni une
  capture ne rendrait rouges : aucune couleur hexadécimale dans l'écran, aucune temporisation,
  aucune couleur de jugement sur la jauge, et aucun total de blocs stocké en base.
- **Une preuve manquante, trouvée par ce harnais et ajoutée** : la précédence du classement des
  refus de flèche — le code PostgreSQL avant le statut HTTP — n'était pincée que pour le refus de
  politique, jamais pour le doublon. Remonter la branche HTTP au-dessus du doublon ne rendait donc
  aucune preuve rouge, alors que le geste qui suit ces deux refus est opposé.

- **Les tableaux d'objectifs s'administrent depuis leur liste : créer, renommer, réordonner,
  archiver** (`CRM-083` tranche 2c, `docs/SPEC-goals.md` §2.1, §3 et §5.1). Le formulaire de
  création et celui de renommage vivent dans la page — aucune fenêtre modale —, et le focus y entre
  puis revient à la commande qui les a ouverts. Les commandes d'ordre restent **visibles et
  désactivées** aux extrémités de la liste. La confirmation d'archivage dit ce que le geste coûte :
  le tableau **quitte la liste**, aucun écran ne le rend plus, et **son nom reste pris**.
- **L'état « Aucun tableau d'objectifs » porte enfin l'action d'en créer un** : il était jusqu'ici
  un cul-de-sac dont rien dans le produit ne faisait sortir.
- **La liste ne clignote plus à chaque écriture** : un rechargement conserve la liste qu'il relit,
  et le squelette de chargement est réservé au premier affichage. Le focus qui devait revenir à une
  commande ne se perdait plus sur le document.

- **Le canevas d'objectifs s'écrit : on y pose des blocs, on les déplace, on les redimensionne**
  (`CRM-083` tranche 2a, `docs/SPEC-goals.md` §3 et §5.5). La commande « Poser un bloc » arme la
  pose ; un clic sur le canevas dépose le bloc **au point du clic**, et au clavier un **repère**
  déplaçable aux flèches se valide par `Entrée`. Un bloc se déplace au glissement ou aux flèches,
  se redimensionne à sa poignée d'angle ou par `Alt` + flèches, `Maj` donnant le pas fin. La
  position et la taille sont **persistées**, et la mesure est faite après rechargement.
- **La position d'un bloc vient toujours du geste**, jamais d'un placement automatique : le produit
  ne cherche aucune place libre, ne décale rien et n'aligne rien sur une grille.
- **Un bloc d'objectif se renseigne : titre, corps, couleur et remplissage** (`CRM-083`
  tranche 2b-1, `docs/SPEC-goals.md` §3 et §5.5). Sa fiche s'ouvre par `Entrée` au clavier ou d'un
  clic à la souris, sous le canevas, qui reste visible pendant la saisie. Le remplissage se règle
  **au curseur comme au champ numérique**, les deux portant la même valeur. `Échap` ferme la fiche
  et rend le focus au bloc.
- **La fiche n'a aucun bouton d'enregistrement** : chaque champ écrit sa propre valeur dès qu'elle
  est arrêtée, et n'envoie que sa propre colonne. Modifier un titre ne réécrit donc ni le corps, ni
  la couleur, ni le remplissage qu'un collègue vient de saisir.
- **Le remplissage reste saisi à la main, jamais calculé** : le produit n'a aucune opinion sur ce
  que « avancé à 60 % » signifie pour l'objectif de quelqu'un d'autre.
- **Un bloc d'objectif désigne le channel sur lequel il porte, et ce lien se retire** (`CRM-083`
  tranche 2b-2a, `docs/SPEC-goals.md` §3). Le champ « Channel visé » de la fiche propose les
  channels que vous lisez, **groupés par track** ; l'option « Aucun channel » retire le lien au
  clavier, un bouton « Retirer le lien » le double à la souris. Une fois le lien posé, le bloc porte
  la pilule « Track › Channel » et le clic y mène.
- **Lier un objectif à un dossier demande d'y écrire, le délier non.** Un refus le dit dans ses
  propres termes, plutôt que d'accuser un droit sur le tableau qui n'est pas en cause.
- **Une flèche se trace entre deux blocs, et sa direction se choisit avant** (`CRM-083`
  tranche 2b-2b, `docs/SPEC-goals.md` §2.3 et §3). `Espace` sur un bloc au clavier, ou la commande
  « Tracer une flèche » puis deux clics à la souris ; la direction — l'un des trois sens — se
  choisit dans le bandeau **avant** le second bloc, et se corrige ensuite depuis la liste des liens.
- **Un bloc et une flèche se suppriment** (`CRM-083` tranche 2b-2c, `docs/SPEC-goals.md` §3). La
  commande d'un bloc vit au pied de sa fiche, celle d'une flèche sur sa ligne de la liste des
  liens ; chacune demande une confirmation **qui nomme ce qu'elle détruit**. Supprimer un bloc
  emporte les flèches qui le relient, et la confirmation l'annonce avant le geste. Un bloc se
  supprime réellement — il ne s'archive pas, et il n'y a aucune reprise.
- **Un refus silencieux de suppression est dit en toutes lettres** : lorsque la base ne retire
  aucune ligne, l'écran écrit « aucun bloc n'a été supprimé », garde le bloc et invite à recharger,
  plutôt que d'annoncer une suppression qui n'a pas eu lieu.

#### Corrigé

- **Un déplacement n'écrit plus la taille d'un bloc, ni un redimensionnement sa position.** Écrit
  d'abord avec les quatre colonnes à chaque geste, l'écran écrasait le redimensionnement d'un
  collègue avec la valeur qu'il avait chargée. Défaut trouvé par la preuve, avant toute livraison.
- **La marque de la poignée de redimensionnement**, qui se lisait comme une languette accrochée au
  coin de chaque bloc. Défaut trouvé en **regardant une capture**, pas en lisant un test.
- **Un clic sur un bloc n'écrit plus sa position.** Poser puis relever le doigt sans bouger envoyait
  une écriture identique à ce que la base portait déjà — et cette écriture aurait écrasé, entre
  temps, le déplacement d'un collègue. Un clic ouvre désormais la fiche du bloc ; seul un
  déplacement réel écrit.
- **La largeur du champ numérique du remplissage**, qui occupait toute la fiche : deux classes de
  largeur s'y disputaient sans arbitre. Défaut trouvé en **regardant une capture**.

#### Documentation

- **Un onglet « À saisir » complète les écrans de coûts** (décision 433, demandée le 2026-08-19).
  Le §4.4 exigeait déjà que l'écran annonce « n lignes sans coût réel saisi » : il **comptait** le
  manque sans offrir le geste. L'onglet liste toutes les lignes en attente, du plus ancien au plus
  récent, avec **saisie en place**.
- **La clôture d'un budget ne gèle pas ses lignes.** Point d'ambiguïté tranché : on clôt une
  campagne **puis** les factures arrivent. Le trigger refuse l'insertion et le changement de
  rattachement, **jamais la mise à jour d'`actual_cost`** — frontière écrite au §2.3 et prouvée par
  contre-épreuve, sans quoi le trigger le plus simple viderait l'onglet de son usage.
- **Clôturer un budget portant des réels non saisis avertit et compte**, sans empêcher : la clôture
  reste une décision de gestion, elle cesse d'être silencieuse.
- **Trois règles de saisie** font la différence entre un tableau et un outil : `Entrée` enregistre
  **et porte le focus sur la ligne suivante** ; une ligne enregistrée **ne quitte pas la table à
  chaud**, sans quoi les lignes suivantes remontent sous les doigts et la valeur suivante part dans
  la mauvaise ligne ; **`0` est une valeur** — « finalement rien dépensé » — quand un champ vide
  laisse la ligne en attente.
- **Rien n'est masqué** : les lignes des budgets clôturés sont listées avec une pilule qui le dit,
  et celles que l'appelant ne peut pas écrire sont **désactivées avec leur motif**, jamais retirées.
- **Garde-fou de cohérence** : le badge de l'onglet porte le même nombre que la mention de la vue
  d'ensemble, et la preuve les compare — deux compteurs de la même grandeur sont deux occasions de
  mentir.
- `docs/SPEC-costs.md` §2.3, §4.1, §4.8 ; `docs/DESIGN_SYSTEM.md` §5.31 ; Definition of Done de
  `CRM-086` étendue plutôt que scindée — c'est un onglet du même écran, pas un écran de plus.

#### Ajouté

- **`CRM-083` — le canevas d'objectifs, tranche 1 : on VOIT enfin ses tableaux.** Une entrée
  « Objectifs » dans la navigation, la liste des tableaux avec le nombre de blocs que l'appelant
  peut lire, et le canevas lui-même : blocs à liseré de couleur, jauge de remplissage, pilule
  « Track › Channel » qui **ouvre le channel au clic**, flèches aux trois directions et libellés
  posés dessus. Le canevas se déplace et se zoome, ses blocs sont atteignables au clavier, et une
  **liste textuelle équivalente** du diagramme accompagne le dessin pour les lecteurs d'écran — un
  diagramme qui n'existe que visuellement n'est pas accessible.
- **Ce que la règle de visibilité donne à voir, et à ne pas voir.** Un bloc lié à un channel fermé
  n'est pas rendu, et **rien de la page ne le nomme** : ni le dessin, ni la liste textuelle, ni une
  infobulle. La flèche qui y menait reste, en **pointillés vers le vide** et sans libellé. Mesuré à
  l'écran avec les jetons réels de deux profils du seed : l'administratrice voit six blocs, la
  lectrice cinq.
- **Ce que cette tranche ne fait pas encore**, nommé plutôt que suggéré par des commandes mortes :
  poser, déplacer, redimensionner, remplir et lier un bloc restent à livrer.

- **`CRM-082` — le tableau d'objectifs existe en base : modèle, RLS et API.** Trois tables
  (`goal_boards`, `goal_blocks`, `goal_links`), leurs gardes et leurs douze politiques
  (`supabase/migrations/0049_objectifs.sql`). **Aucun écran** : le canevas est `CRM-083`. Un
  utilisateur pose des blocs, indique **à la main** où chacun en est, et les relie par des flèches
  à trois directions ; un bloc peut désigner un channel.
- **Un bloc lié à un channel qu'on ne lit pas est INVISIBLE, pas grisé.** Le griser révélerait
  qu'un objectif existe sur un dossier interdit, et son titre en dirait déjà trop. Conséquence
  assumée et prouvée : deux personnes du même workspace ne voient pas le même dessin — la lectrice
  seedée lit cinq blocs sur six. Ses flèches, elles, restent lisibles : l'écran les rendra « vers
  le vide » plutôt que de faire disparaître le diagramme.
- **Poser un lien vers un channel exige le droit d'y ÉCRIRE, le retirer non.** Un lien est une
  affirmation publique — « cet objectif porte sur ce dossier » — que verront tous ceux qui lisent
  le channel ; on peut en revanche toujours défaire ce qui gêne. L'asymétrie est portée par le
  `using` et le `with check` de la même politique, et les deux refus ne se mesurent pas de la même
  façon : le premier **filtre** sans erreur, le second lève **403 / 42501**.
- **Aucun refus de cycle, et c'est délibéré** : « A nourrit B, B nourrit A » est une intention
  légitime. Une assertion pgTAP et un scénario d'API le figent, parce que refuser les cycles
  paraîtrait un durcissement de bonne foi.
- **Un `viewer` n'écrit rien**, tableau libre compris — y compris la lectrice seedée, qui détient
  pourtant un droit fin d'écriture sur un channel. La garde des objectifs tient au **rôle de
  workspace**, et une assertion l'établit sur ce cas précis.
- **Le seed porte un tableau démontrable** : six blocs dont trois liés et un fermé à la lectrice,
  quatre flèches couvrant les trois directions, et des remplissages qui incluent les **deux
  bornes**, 0 et 100 — une jauge n'est fausse qu'aux bords. Le seed vérifie lui-même la règle de
  visibilité avec le **vrai jeton** de la lectrice, jamais avec la clé de service.

#### Vérifié

- `supabase/tests/0047_objectifs.test.sql` — **45 assertions**, aucune anomalie.
- `e2e/api/objectifs.spec.ts` — **12 scénarios** avec les jetons réels des trois profils seedés.
- `scripts/verify-objectifs.sh` — **46 contrôles**, aucune anomalie, dont **six dégradations**
  volontaires qui font toutes réellement échouer une preuve.
- `database.types.ts` régénéré et son témoin figé révisé **dans le même changement** que la
  migration : vingt-neuf tables deviennent trente-deux.

#### Documentation

- **Deux fonctionnalités neuves sont spécifiées avant toute ligne de code** (décisions 431 et 432,
  demandées par le responsable le 2026-08-19) : le **tableau d'objectifs** et la **gestion des
  coûts**. Cinq unités neuves, `CRM-082` à `CRM-086`, en **chunk 6**. Aucun code n'est écrit tant
  que ce commit n'est pas poussé (`CLAUDE.md` §5).
- **`docs/SPEC-goals.md` — le tableau d'objectifs est une lavagna, pas une projection des données.**
  Le §1 pose en tête les quatre automatismes **interdits** : calculer le remplissage d'un bloc
  depuis les cards du channel lié, créer un lien automatiquement, bouger un bloc en réaction à un
  événement, déduire un chemin critique. Une évolution qui proposerait le calcul automatique est un
  **changement de nature**, à arbitrer comme tel.
- **Trois choix de modélisation motivés** : trois directions de flèche et non deux, parce que
  normaliser `<-` ferait sauter la flèche au rechargement ; `channel_id` en `set null` et non
  `cascade`, parce qu'un channel mis à la corbeille ne doit pas détruire un objectif ;
  `goal_links.board_id` redondant, parce qu'il rend impossible un lien entre deux tableaux.
- **Un bloc lié à un channel fermé est invisible, pas grisé.** Le griser révélerait qu'un objectif
  existe sur un channel interdit. Conséquence assumée : deux personnes du même workspace peuvent
  voir deux diagrammes différents du même tableau.
- **`docs/SPEC-costs.md` — une affaire porte des LIGNES de coût, pas une affectation.** Correction
  du responsable en cours de rédaction : une card cumule publicité (prévu 100, réel à saisir) et
  production (prévu 350, réel 375). Une affectation unique aurait été modélisée en colonnes sur
  `cards` et se serait révélée fausse au premier cas réel — la correction a coûté un paragraphe, elle
  aurait coûté une migration.
- **`actual_cost` nul n'est PAS zéro** : un réel inconnu ne compte pas dans les agrégats, et l'écran
  écrit obligatoirement « n lignes sans coût réel saisi ». Sans cette mention, un réel bas se lit
  comme une économie alors qu'il n'est qu'une saisie en retard.
- **Aucune génération automatique d'occurrences.** On crée janvier, puis février, et **pas mars**
  s'il ne s'est rien passé. `period_start` et `period_end` sont purement descriptives et ne
  refusent aucune ligne.
- **Autorisations** : la lavagna s'écrit par tout membre pouvant écrire — poser un **lien** exige en
  revanche le droit d'**écriture** sur le channel visé ; le budget est un cadre réservé aux
  administrateurs, la ligne de coût un geste ouvert à qui écrit la card. Lecture : la règle des
  tracks, droits fins et réouverture transitive compris.
- **Le cumul du workspace se calcule APRÈS la RLS**, jamais avec la clé de service : un total exact
  qui divulguerait par soustraction un budget fermé est un défaut d'autorisation, pas d'affichage.
  `card_costs` porte pour la même raison une **double** condition de lecture — card lisible **et**
  budget lisible.
- `docs/SCHEMA.md` §9 bis (six tables et leurs politiques), `docs/DAT.md` §7 bis (aucun service ni
  dépendance nouvelle), `docs/DESIGN_SYSTEM.md` §5.29 et §5.30, `docs/MASTER_PLAN.md` chunk 6 et
  `docs/BACKLOG.md` sont écrits dans le même changement.
#### `CRM-081` — l'inbox énumère des conversations, plus des messages isolés (tranche 2 f)

- **La liste de l'inbox groupe les messages en fils.** Une conversation — un message et les réponses
  qui le citent — tient sur une seule ligne, qui porte l'expéditeur, l'objet et la date de son
  dernier message, et un compte dès qu'elle en rassemble plusieurs. Une conversation d'un seul
  message rend exactement la ligne d'avant : ni badge, ni changement.
- **Le panneau de lecture sait parcourir une conversation.** Ouvrir une ligne affiche son message le
  plus récent ; un encadré « Messages de ce fil » donne accès aux autres, et changer de message n'y
  fait pas perdre à la ligne son repère de sélection.
- **Le sommeil masque désormais la conversation entière**, et sa pastille ne se répète plus sur
  chacun de ses messages. Aucune règle du sommeil ne change : seul son porteur devient le fil.
- **CORRECTION D'UN DÉFAUT QUI RENDAIT LE GROUPEMENT IMPOSSIBLE SUR LE COURRIER REÇU.** La chaîne
  `References` d'un message entrant n'était jamais persistée : le service composait sa charge
  d'insertion sans la colonne, qui retombait sur son défaut vide, et tout message reçu devenait sa
  propre racine. **Le service `mail-sync` est donc à redéployer.** Aucune reprise rétroactive : les
  messages ingérés avant ce correctif restent chacun sur leur ligne.
- **Le jeu de démonstration porte enfin une conversation de deux messages**, arrivée par le vrai
  mécanisme d'envoi et de relève, et le seed vérifie lui-même que son fil n'est pas coupé.
- **Aucune migration, aucun chemin serveur nouveau.** Les compteurs de dossiers continuent de
  compter des messages, et le motif de ce choix est écrit plutôt que subi.

#### `CRM-081` — le sommeil d'un fil de messagerie se voit et se commande (tranche 2 e)

- **L'inbox montre l'état du fil de chaque message et laisse l'endormir.** Sous l'en-tête du message
  ouvert, « Mettre le fil en sommeil » offre quatre échéances usuelles ou une échéance choisie ;
  « Réveiller le fil » le ramène sans confirmation. Une pastille — lune et date — marque les messages
  d'un fil endormi, dans la liste comme dans l'en-tête.
- **Les messages d'un fil endormi sortent de la liste par défaut**, et la case « Afficher les fils en
  sommeil » les ramène, marqués. Un dossier dont tous les fils dorment le dit au lieu d'afficher un
  vide muet, et porte la case qui l'en sort.
- **Le message ouvert n'est jamais masqué, sa ligne comprise** : rien ne disparaît sous le geste de
  celui qui vient d'appuyer.
- **Aucun chemin serveur nouveau** : les deux fonctions `snooze_thread` et `wake_thread` sont celles
  de la tranche 2 c. Le contrat de types, lui, était resté en arrière d'une tranche — il est
  régénéré, et deux témoins figés sont révisés avec leur motif.
- Reste dû sur `CRM-081` après la tranche 2 e : le **groupement** des messages en fils dans
  l'inbox — livré depuis par la tranche 2 f ci-dessus.

#### Ajouté

- **`CRM-081` — Snooze, tranche 2 c : le sommeil d'un FIL de messagerie, sa règle, sa garde et sa
  trace** (`docs/SPEC-cards.md` §16.14, migration `0048_snooze_fils.sql`). L'énoncé de l'unité
  nomme « les fils **et** les cards » ; les cards l'avaient depuis la migration 44, les fils
  n'avaient **rien** — MESURÉ, aucune colonne dont le nom porte `thread` n'existait dans tout le
  schéma `public`, et `public.threads` non plus. Un fil peut désormais être endormi jusqu'à une
  échéance et réveillé, par `public.snooze_thread` et `public.wake_thread`.
  **UN FIL EST IDENTIFIÉ PAR SA RACINE, ET AUCUNE COLONNE N'EST AJOUTÉE À `mail_messages`** :
  `app.cle_fil(references_ids, rfc822_message_id)` rend le premier `References` — la racine
  RFC 5322 — ou le `Message-ID` propre quand la chaîne est vide, cas courant mesuré sur le seed.
  Un index d'expression sert la garde ; une colonne générée aurait déplacé la liste des colonnes de
  la table, que plusieurs preuves figent, sans servir aucune règle de la tranche.
  **L'ÉTAT EST UNE LIGNE, ET SON ABSENCE EST « ÉVEILLÉ »** : `public.mail_thread_snoozes` porte
  l'échéance et son auteur ; le réveil **supprime** la ligne plutôt que de la vider, une ligne
  réveillée n'étant qu'une coquille que toute lecture devrait ensuite exclure.
  **TROIS REFUS, ET PAS QUATRE** — `thread_not_found`, `snooze_date_required`,
  `snooze_date_in_past`. Le sommeil d'une affaire oppose en plus un `forbidden`, parce que
  `app.can_write_channel` existe. Sur un fil, **aucun droit d'écriture n'est défini nulle part** :
  MESURÉ, le client détient `SELECT` et rien d'autre sur `mail_messages`. En inventer un aurait
  tranché une question de produit que personne n'a posée ; la règle retenue est celle que les
  données portent déjà — **qui lit le fil peut l'endormir**.
  **UNE TABLE NEUVE N'EST PAS FERMÉE, ET LA PREUVE L'A DÉMENTIE AVANT LE COMMIT.** La première
  rédaction de la spécification affirmait le contraire. MESURÉ : les `alter default privileges` de
  la plateforme accordent `all privileges` à `anon` et `authenticated` sur toute table créée dans
  `public` — à sa naissance, la table était ouverte en écriture **à un appelant anonyme**. Refermée
  par `revoke all` puis des `grant` nominatifs, et l'assertion qui l'a trouvée reste en place.
  **Aucune surface** : ni pastille, ni geste, ni filtre de l'inbox. `CRM-081` demeure `[~]`, et
  l'écart est nommé (§16.14.7). Aucun seed nouveau : l'asymétrie des trois profils sur les deux
  fils du seed suffit à prouver les refus.

- **`CRM-060` — Contacts et organisations, tranche 4j : la modification du rôle d'un rattachement,
  depuis la fiche d'un contact** (`docs/SPEC-contacts.md` §19, `docs/DESIGN_SYSTEM.md` §5.28).
  Corriger un rôle mal saisi obligeait jusqu'ici à **détacher puis rattacher** — à défaire le lien
  pour le refaire. Chaque ligne du tableau **Affaires** porte désormais un bouton **« Modifier le
  rôle »**, placé **avant** « Détacher » : le geste qui corrige vient avant celui qui retire. Il
  ouvre un formulaire sur une ligne à lui, qui **nomme l'affaire** et dont le champ est
  **prérempli** du rôle actuel. **Vider le champ EFFACE le rôle sans défaire le rattachement**, et
  le texte d'aide le dit. Toutes les lignes portent la commande, **y compris celle d'une affaire
  archivée**. C'est le **premier `UPDATE` du produit sur `card_contacts`** : la politique
  `card_contacts_maj` existait depuis la tranche 1 et aucun écran ne l'avait exercée — le §12.8,
  puis le §17.8, puis le §18.8 le nommaient trois fois.
  **UNE MODIFICATION PEUT N'AVOIR AUCUN EFFET, ET LE PRODUIT LE DIT SANS REFERMER LE FORMULAIRE.**
  Mesuré : un compte sans droit d'écriture sur l'affaire reçoit `200` et zéro ligne, **sans la
  moindre erreur**, sur une ligne qui existe et qui garde son rôle — la clause `USING` la rend
  invisible à l'écriture. Le formulaire **reste ouvert**, la saisie est **conservée**, la cellule
  garde son ancienne valeur, et le message ne tranche pas entre le refus et la disparition, que le
  serveur ne distingue pas. **Aucune commande n'est éteinte d'avance selon le rôle** : mesuré, la
  lectrice **réussit** ce geste sur une affaire et reçoit le silence sur une autre, toutes deux
  lisibles par elle.
  **UNE MESURE A DÉCIDÉ DE CE QUE LA REQUÊTE ENVOIE** : un `PATCH` portant `card_id` **déplace** le
  rattachement d'une affaire à l'autre — capacité réelle de la base, encadrée des deux côtés par la
  politique, que l'écran **n'exerce pas**. La fonction envoie `role`, et rien d'autre. **Aucune
  migration.** Preuves : `contacts.test.ts` (8 scénarios ajoutés), `FicheContact.test.tsx` (18),
  `e2e/api` (15 mesures avec les jetons réels), `e2e/ui` (5 scénarios, console vierge), captures
  observées sous `docs/captures/CRM-060/`.
- **Un défaut de mise en page trouvé par la vérification visuelle à 390 px, corrigé à sa cause**
  (`docs/DESIGN_SYSTEM.md` §5.28) : à deux commandes, la colonne « Commandes » se repliait et la
  **ligne du tableau gagnait de la hauteur**, contre la règle du §5.9. La colonne ne se replie plus
  — un tableau répond au manque de place en **défilant**, ce qui est déjà son contrat.

- **`CRM-060` — Contacts et organisations, tranche 4i : le détachement d'une affaire depuis la
  fiche d'un contact** (`docs/SPEC-contacts.md` §18, `docs/DESIGN_SYSTEM.md` §5.27). La fiche
  **listait** les affaires d'un contact depuis 4f, le **corrigeait** depuis 4g et le **rattachait**
  depuis 4h, mais défaire un rattachement obligeait encore à quitter la personne que l'on a sous
  les yeux, à ouvrir l'affaire, et à y retrouver le contact d'où l'on venait. Chaque ligne du
  tableau **Affaires** porte désormais un bouton **« Détacher »**, dans une dernière colonne
  « Commandes », **y compris la ligne d'une affaire archivée** — la base accepte ce détachement, et
  corriger l'historique d'une affaire close est un geste ordinaire. La **confirmation** occupe une
  ligne à elle, juste sous celle qu'elle concerne, **nomme l'affaire** et rappelle que le rôle du
  contact part avec le rattachement ; une seule confirmation reste ouverte à la fois.
  **UN DÉTACHEMENT PEUT N'AVOIR AUCUN EFFET, ET LE PRODUIT LE DIT PLUTÔT QUE DE FAIRE DISPARAÎTRE
  LA LIGNE.** Mesuré : un compte sans droit d'écriture sur l'affaire reçoit `200` et zéro ligne,
  **sans la moindre erreur**, sur un rattachement qui existe et qui reste en base — la clause
  `USING` de la politique rend la ligne invisible à l'écriture. Un rattachement déjà retiré par
  quelqu'un d'autre rend **exactement la même chose** : un seul message couvre les deux causes, il
  n'affirme ni le refus ni la disparition, et **la ligne reste affichée**. Le tableau est **relu**
  dans les trois issues, jamais amputé localement. **Aucune commande n'est grisée selon le rôle** :
  mesuré, un compte en lecture seule **réussit** ce détachement sur une affaire et se voit opposer
  le silence sur une autre, les droits se réglant affaire par affaire. **Aucune migration**, et la
  fonction de suppression est celle livrée par 4c, inchangée. `docs/manual.md` chapitre 3 *ter*.

- **`CRM-060` — Contacts et organisations, tranche 4h : le rattachement d'une affaire depuis la
  fiche d'un contact** (`docs/SPEC-contacts.md` §17, `docs/DESIGN_SYSTEM.md` §5.26). La fiche d'un
  contact **listait** ses affaires depuis 4f et **corrigeait** le contact depuis 4g, mais elle ne
  savait pas le rattacher à une affaire de plus : le geste n'existait que dans l'autre sens, depuis
  la fiche de l'affaire, ce qui obligeait à quitter le contact que l'on a sous les yeux, à retrouver
  l'affaire, puis à y chercher le contact d'où l'on venait. Le bloc **Affaires** porte désormais un
  bouton **« Rattacher à une affaire »** qui ouvre, dans le flux du document, un sélecteur d'affaire
  et un champ de rôle facultatif ; le tableau reste visible dessous, puisqu'il est précisément ce
  qui dit à quelles affaires la personne est **déjà** rattachée. Après un succès, la zone est
  **relue** : la nouvelle affaire y apparaît avec son rôle, son état et son lien.
  **Une affaire archivée est proposée, et l'option le dit** — la base accepte ce rattachement, et
  rattacher quelqu'un à une affaire close est un geste ordinaire de mise à jour d'un historique.
  **Une affaire en corbeille ne l'est pas**, bien que la base l'accepte elle aussi : la fiche ne la
  listerait jamais, et le rattachement serait invisible dès sa création.
  **Aucune commande n'est éteinte d'avance selon le rôle**, et une mesure le justifie plus fortement
  que jamais : les droits fins se règlent **affaire par affaire**, si bien qu'un même compte réussit
  sur l'une et se voit refuser l'autre. Le refus est ici **explicite**, contrairement au silence de
  la modification. Ce qui reste dû est nommé : aucun **détachement** depuis cette page — il vit sur
  la fiche de l'affaire, qu'un clic atteint —, et toujours aucune **suppression** de contact, qui
  attend l'arbitrage du responsable.

- **`CRM-060` — Contacts et organisations, tranche 4g : la modification d'un contact depuis sa
  fiche** (`docs/SPEC-contacts.md` §16, `docs/DESIGN_SYSTEM.md` §5.25). Un contact créé au carnet
  était jusqu'ici **définitif** : une coquille dans un nom, un email qui change d'employeur, une
  fonction promue n'avaient aucune surface pour se corriger, alors que la politique de mise à jour
  existait en base depuis la tranche 1 sans qu'aucun écran ne l'exerce. La fiche porte désormais un
  bouton **« Modifier »** qui ouvre, dans le flux du document, un formulaire **prérempli** des cinq
  valeurs courantes ; la ligne rendue par le serveur remplace les caractéristiques **sans
  relecture**, et le titre de la route suit le nouveau nom. Le tableau des affaires n'est pas
  touché.

  **Un refus d'autorisation est ici SILENCIEUX, et le produit le dit.** Mesuré : la clause `USING`
  de la politique rend la ligne invisible à l'écriture, si bien que le serveur répond `200` avec
  **aucune ligne modifiée** au lieu du `403` explicite que rend la création. Ce silence est
  indistinguable d'un contact disparu entre l'ouverture de la fiche et l'envoi : un **seul**
  message couvre les deux, n'affirme ni l'un ni l'autre, et invite à recharger la fiche. Refermer
  le formulaire sur ce silence aurait fait croire à une modification qui n'a pas eu lieu.

  Les cinq champs sont **extraits et partagés** avec le formulaire de création
  (`webapp/src/app/ChampsContact.tsx`), dont le comportement est inchangé — `Carnet.test.tsx` reste
  vert sans modification.

  **La suppression d'un contact n'est délibérément pas livrée** : elle dépend de l'arbitrage non
  tranché du §6 point 4 de la spécification — supprimer un contact laisse en place les valeurs
  `jsonb` qui le désignaient. Une commande morte aurait été pire que l'absence.

  Aucune migration : cette sous-tranche n'ouvre aucune politique et ne crée aucune colonne.

- **`CRM-060` — Contacts et organisations, tranche 4f : la fiche d'un contact**
  (`docs/SPEC-contacts.md` §15, `docs/DESIGN_SYSTEM.md` §5.24). Le contact était le seul objet de
  la tranche à n'avoir **aucune page** : quatre surfaces le nommaient — le carnet, la fiche
  d'organisation, le bloc d'une affaire, le sélecteur du formulaire — et aucune ne menait à lui.
  Sa fiche rend ce qui le caractérise — fonction, organisation, email, téléphone — et **ses
  affaires**, avec le rôle qu'il tient dans chacune et un lien vers chacune. C'est l'**historique
  transverse** que la Definition of Done de l'unité nomme, livré jusqu'ici dans l'autre sens
  seulement : la tranche 4c disait les contacts d'une affaire, 4f dit les affaires d'un contact.

  Le **nom d'un contact devient un lien** dans le carnet et dans la fiche d'organisation. Les deux
  règles qui figeaient son absence — « il n'existe pas de fiche de contact, et un lien y serait
  mort » — tombent par **livraison**, jamais par contournement, et les preuves qui les figeaient
  sont **révisées avec leur motif écrit dans le fichier**.

  Une affaire **archivée** reste listée avec sa pilule ; une affaire **à la corbeille** n'est pas
  listée. Un identifiant inconnu, un appelant sans droit et une adresse mal formée rendent le
  **même** écran « contact introuvable », et une adresse mal formée n'émet **aucune requête**.

  **Aucune migration** : la fiche ne fait que lire sous la RLS de la migration `0045` et sous les
  droits fins de `cards`. **Le seed n'est pas modifié** — ses trois contacts couvrent déjà toutes
  les branches sauf l'affaire archivée, dont l'ajout déplacerait une garde de convergence et le
  compteur que lit la règle 3 du classement ; l'écart est nommé et éprouvé par une preuve unitaire.

- **`CRM-060` — Contacts et organisations, tranche 4e : la création d'un contact depuis le
  carnet** (`docs/SPEC-contacts.md` §14, `docs/DESIGN_SYSTEM.md` §5.23). Le carnet était en lecture
  seule depuis sa livraison : les seuls contacts du produit étaient ceux du seed. Il porte désormais
  un geste **« Nouveau contact »** qui ouvre, **dans le flux du document** et au-dessus du tableau,
  un formulaire aux cinq colonnes de la ligne — nom, organisation, fonction, email, téléphone. Le
  contact créé **rejoint le tableau à sa place de tri**, sans rechargement. Les **cinq refus** de la
  base sont traduits par un dictionnaire fermé, dont deux que le code HTTP seul confondrait — un
  email déjà porté et une organisation disparue rendent tous deux `409` — et **aucun refus n'efface
  la saisie**. La lectrice **voit** le geste et reçoit le refus traduit : aucune commande n'est
  éteinte d'avance selon le rôle. Aucune migration, aucune politique nouvelle : seule la politique
  d'insertion posée par la migration `0045` est exercée.

- **`CRM-060` — Contacts et organisations, tranche 4d : les deux sélecteurs du formulaire, et le
  seed qui les démontre** (`docs/SPEC-contacts.md` §13, `docs/DESIGN_SYSTEM.md` §5.22). Une question
  de formulaire dont le type est **`contact`** ou **`user`** n'est plus un champ texte où l'on
  saisissait un identifiant que le produit ne montrait nulle part : elle offre désormais la **liste
  des noms** — les contacts du carnet, avec leur organisation pour distinguer deux homonymes, ou les
  membres de l'espace de travail. La section repliée « Informations d'autres étapes » **résout** ces
  deux types en toutes lettres, là où elle affichait trente-six caractères qui ne nommaient
  personne. Cinq états sont traités, dont deux qui n'existaient nulle part ailleurs : une **liste
  illisible** offre une action de reprise qui la relit, et une **valeur qui ne désigne plus
  personne** — un contact supprimé depuis, cas mesuré — garde son option retenue sous la mention
  « Référence inconnue », plutôt que de laisser la liste afficher son premier nom comme s'il avait
  été choisi. Aucune requête n'est ajoutée à une fiche qui n'en a pas besoin : chaque liste n'est lue
  que si le formulaire porte au moins une question de son type. **Le seed s'enrichit de deux
  questions** — « Contact principal » et « Référent technique » — et de leurs deux réponses sur
  « Migration ERP Sogexia », ce qui porte le formulaire du workflow global à **neuf** questions et
  le seed à **vingt-trois** valeurs ; les **onze preuves** qui comparaient ces nombres sont révisées
  dans le même changement, avec leur motif écrit. La section des contacts du seed passe **avant**
  celle des valeurs : le validateur résout ces deux types, et une valeur écrite avant que son
  contact n'existe est refusée. Aucune migration, aucune politique nouvelle.

- **`CRM-060` — Contacts et organisations, tranche 4c : le rattachement d'un contact à une
  affaire** (`docs/SPEC-contacts.md` §12, `docs/DESIGN_SYSTEM.md` §5.21). La fiche d'une affaire
  porte, entre son formulaire et son geste de mise à la corbeille, le bloc **« Contacts de
  l'affaire »** : une ligne par contact rattaché, avec son organisation en lien vers sa fiche et son
  **rôle dans l'affaire**, rôle libre que la base n'énumère pas. Deux gestes, les **premiers** que
  le carnet de contacts exerce en écriture : **rattacher** un contact — la liste n'offre que ceux
  qui ne le sont pas encore, un rôle facultatif l'accompagne, et un rôle laissé vide est envoyé à
  `null` plutôt qu'à une chaîne vide que la base refuse — et **détacher**, avec une confirmation qui
  nomme la personne. Les deux commandes restent offertes quel que soit le rôle de l'appelant : la
  règle vit dans les politiques `card_contacts_insertion` et `card_contacts_suppression`, et l'écran
  traduit ce que le serveur répond. Les refus sont dits par un **dictionnaire fermé** — déjà
  rattaché, contact inconnu, droit manquant, réseau, inattendu —, classés sur le **code PostgreSQL
  avant le code HTTP, `23505` et `23503` rendant tous deux `409`. Un détachement refusé rend `200` et
  zéro ligne : l'écran écrit « Aucun rattachement n'a été retiré » plutôt que d'annoncer un retrait
  qui n'a pas eu lieu. Trois états vides distincts sont traités : aucun contact rattaché — qui garde
  son formulaire —, tous déjà rattachés, et un carnet vide. Aucune migration, aucune politique
  nouvelle : le modèle est celui de la tranche 1 (migration `0045`).

- **`CRM-060` — Contacts et organisations, tranche 4b : la fiche d'organisation**
  (`docs/SPEC-contacts.md` §11, `docs/DESIGN_SYSTEM.md` §5.20). Le nom d'organisation du carnet
  devient un **lien** et ouvre la fiche de cette organisation, à l'adresse
  `/contacts/organisations/:idOrganisation`. La fiche porte le nom en titre, puis ce qui
  caractérise l'organisation — son **domaine** et son **site web**, ce dernier en lien externe
  s'ouvrant dans un nouvel onglet — et le tableau de **ses contacts**, à quatre colonnes : nom,
  fonction, email et téléphone. Une organisation sans contact rattaché le dit explicitement au
  lieu d'afficher un tableau vide. Une adresse inconnue, une organisation refusée à l'appelant et
  une adresse mal formée rendent toutes le **même** écran « Organisation introuvable », avec un
  retour au carnet : les distinguer révélerait à quelqu'un sans droit qu'une organisation existe.
  La fiche est atteinte **depuis le carnet uniquement** ; il n'existe pas de liste des
  organisations, et aucun geste d'écriture n'est livré — les écarts sont nommés au §11.8.
  Le seed s'enrichit de deux données que la fiche exige : un site web sur Sogexia, seule donnée
  qui rende le lien externe, et une troisième organisation « Comptoir Vasseur » sans aucun
  contact, seule à exercer l'état vide. Aucun compteur figé n'est déplacé.
  Preuves : 27 tests unitaires (`contacts.test.ts`, `FicheOrganisation.test.tsx`), 20 scénarios
  E2E sur la pile seedée, captures observées sous `docs/captures/CRM-060/`.

#### Corrigé

- **`CRM-060` tranche 4e — fermer le formulaire du carnet perdait le focus.** Activer « Annuler »
  au clavier laissait le focus sur le document et renvoyait donc en tête de page, au lieu de le
  rendre à la commande « Nouveau contact » comme `docs/DESIGN_SYSTEM.md` §5.21 et §5.23 l'exigent.
  La cause : cette commande est **démontée** tant que le formulaire est ouvert — les deux
  s'excluent —, si bien que le `focus()` appelé depuis le gestionnaire de fermeture visait une
  référence déjà nulle. Trouvé par la preuve unitaire du cas c, corrigé à sa cause par le remède
  que la preuve clavier de `CRM-077` avait déjà établi pour le bloc des contacts d'une affaire :
  le focus est rendu par un effet, au tour de rendu suivant, quand la commande est remontée —
  **aucune temporisation**. Le même retour vaut désormais après une création réussie, le
  formulaire se refermant par le même chemin.

- **`CRM-060` tranche 4b — une règle responsive employait un palier qui n'existe pas.** La liste
  de définitions de la fiche citait `sm:grid-cols-2`, absente du CSS produit : `tokens.css`
  réinitialise tous les paliers (`--breakpoint-*: initial`) et n'en définit que trois — `md`,
  `lg`, `xl`. Un `sm:` est donc un variant inconnu, dont la classe entière est supprimée sans
  aucun signalement. Mesuré en **observant** la capture, la fiche restant empilée à 1440 px.
  Corrigé en `md:grid-cols-2`, et la règle est écrite au §5.20 du design system pour ne pas se
  redécouvrir.

- **`CRM-060` — Contacts et organisations, tranche 4a : le carnet de contacts a son écran**
  (`docs/SPEC-contacts.md` §10, `docs/DESIGN_SYSTEM.md` §5.19). L'entrée **Contacts** de la barre
  latérale ouvre le carnet de l'espace de travail : les personnes avec qui les affaires se
  traitent, leur organisation, leur fonction, leur email et leur téléphone, une ligne par
  personne, rangées par nom. Jusqu'ici les contacts existaient en base sans qu'aucun écran ne les
  montre. Tout membre lit le carnet, y compris un compte en lecture seule ; sans session la page
  s'affiche vide, le serveur ne consentant aucune ligne à un visiteur anonyme.
  Le carnet est une route de **premier niveau** — `/contacts` —, et non une section de
  « Réglages » : un contact est le matériau quotidien d'un commercial, pas un réglage de
  structure. Ce que cette tranche ne livre **pas** est écrit plutôt que laissé à deviner : aucun
  geste de création, de modification ou de suppression, aucune fiche d'organisation, aucune
  recherche et aucune pagination. Manuel : section 3 *ter*.

- **`CRM-060` — Contacts et organisations, tranche 3 : un champ « contact » ou « responsable » ne
  peut plus désigner quelqu'un qui n'existe pas** (`docs/SPEC-contacts.md` §9, migration `0047`).
  Jusqu'ici, un formulaire d'affaire acceptait dans un champ de type `contact` ou `user` n'importe
  quel identifiant bien formé, y compris un identifiant ne correspondant à **personne** : la donnée
  paraissait valide et ne l'était pas. Désormais la base **résout** la cible — un champ `contact`
  n'accepte qu'un contact du carnet du **même espace de travail**, un champ `user` qu'un **membre**
  de cet espace de travail —, et refuse le reste avec un message qui nomme le champ et la raison.
  Vider un tel champ reste possible : la résolution n'a pas rendu obligatoire un champ facultatif.
  La règle est appliquée **en base**, donc opposable à tout client, interface comprise. Exécution de
  l'arbitrage de la décision 295 ; **INC-053 est close** après dix jours. Suite pgTAP `0045`
  **19/19** — dont le contact d'un autre espace de travail, le profil existant mais non membre, et
  la limite assumée : supprimer un contact laisse en place les valeurs qui le désignaient, un
  `jsonb` ne portant pas de clé étrangère. Preuve d'API **6 scénarios** par la vraie route, harnais
  `verify-valeurs-champs.sh` étendu — **41 contrôles, aucune anomalie**. **Aucun écran** ne livre
  encore de sélecteur de contact : la saisie reste un champ texte, et les deux sélecteurs sont dus
  par la tranche 4, avec le carnet et la donnée de démonstration.

- **`CRM-060` — Contacts et organisations, tranche 2 : la règle 3 du classement suggère par
  expéditeur connu** (`docs/SPEC-contacts.md` §8, migration `0046`). Quand un message arrive et
  qu'aucune adresse de card ni filiation ne le classe, le CRM regarde son **expéditeur** : si c'est
  un contact rattaché à **exactement une** affaire active, cette affaire devient une **suggestion**
  portée par le message (`mail_messages.suggested_card_id`) — un indice de tri, **jamais** un
  classement. Le message reste non classé tant qu'un membre ne l'a pas rangé à la main. La règle se
  tait quand elle ne peut pas trancher : zéro affaire active, deux ou plus, une affaire archivée ou
  en corbeille, un expéditeur inconnu ; la casse de l'email est ignorée et le cloisonnement par
  workspace est respecté. La suggestion n'accorde **aucun** droit : l'accepter passe toujours par
  `classify_message`, qui exige de voir le message et d'écrire l'affaire. Suite pgTAP `0044`
  **21/21** (cas a à h), preuve d'API **5/5** (dont deux scénarios de règle 3 via la clé de
  service), harnais `verify-mail-classement.sh` **révisé** — la garde qui figeait la désactivation
  devient une preuve de la règle active, avec témoin — **25 contrôles, aucune anomalie**. **La
  preuve visible de la suggestion attend l'écran de l'inbox (`CRM-057`)** ; les tranches 3
  (résolution du champ `contact`) et 4 (écrans) restent dues, l'unité demeure `[~]`.

- **`CRM-060` — Contacts et organisations, tranche 1 : le modèle est livré et prouvé**
  (`docs/SPEC-contacts.md`, migration `0045`, décision 445). Le carnet de contacts d'un
  workspace repose sur trois tables — `organizations`, `contacts`, `card_contacts` — avec des
  clés étrangères composites portant `workspace_id` qui interdisent structurellement toute
  liaison entre deux workspaces (aucun trigger requis). Une organisation porte un domaine
  unique par workspace, stocké en forme canonique minuscule (RFC 1035) ; un contact un email
  unique insensible à la casse — l'un et l'autre facultatifs. L'écriture est ouverte au
  `business_developer` **et** à l'`admin` : un contact est le matériau quotidien d'un
  commercial, non une décision de structure. `card_contacts` compose `app.can_read_card` en
  lecture et `app.can_write_card` en écriture, sans exiger le droit d'écriture des contacts en
  plus — un `business_developer` fermé sur un track ne rattache pas un contact à une affaire
  qu'il ne peut pas écrire. Suite pgTAP **38/38**, preuve d'API **18/18** avec les jetons réels
  des trois profils seedés, seed enrichi (deux organisations, trois contacts, deux
  rattachements) avec Léo Marchand sur **exactement une** card active — l'état précis que la
  règle 3 du classement (`CRM-055`) lira. **Trois tranches restent dues** : activation de la
  règle 3 du classement, résolution du champ `contact` dans le formulaire (`CRM-036` §6.5), et
  les écrans.

  **UN DÉFAUT DE MA MIGRATION, TROUVÉ PAR LE TEST DE CASCADE**, corrigé dans le même
  changement : `on delete set null` sur la FK composite `(organization_id, workspace_id)`
  annulait les DEUX colonnes de la clé, ce qui violait le `NOT NULL` sur `contacts.workspace_id`.
  Sans le test, supprimer une organisation aurait rejeté tous ses contacts en production. Corrigé
  par `on delete set null (organization_id)` — syntaxe explicite disponible depuis PG15, mesurée
  sur ce PG17.

- **Une affaire se met en sommeil depuis la carte du tableau, sans quitter l'écran** (`CRM-081`
  tranche 2 d, `docs/SPEC-cards.md` §16.13). Les trois tranches précédentes laissaient la **fiche**
  comme seul chemin : ranger une affaire depuis le tableau demandait de l'ouvrir, d'agir, puis de
  revenir. Le menu d'une carte devient celui de ses **actions** et porte deux parties — les
  déplacements déclarés, puis **Sommeil** —, avec les quatre mêmes échéances usuelles rendues dès
  l'ouverture. La carte **quitte alors le tableau** et le compteur de sa colonne suit ; la bascule
  « Afficher les affaires en sommeil » la retrouve, marquée de sa pastille, et le menu y porte
  **Réveiller** à la place des échéances.

  Ce menu **cesse d'être éteint** lorsque l'étape ne déclare aucune transition — cas mesuré sur le
  seed avec l'affaire livrée « Socle analytique — Vertuo », qui n'avait donc, jusqu'ici, aucun geste
  du tout alors qu'une affaire livrée est précisément celle qu'on range. La phrase « Aucun
  déplacement déclaré depuis cette étape » n'est pas perdue : elle entre dans le menu. Un refus
  laisse le menu **ouvert** et affiche la mention même de la fiche ; le geste n'est jamais éteint
  d'avance, le serveur restant seul juge. L'échéance libre reste réservée à la fiche : une carte de
  288 px n'a pas la place d'un champ de date.

- **Une affaire en sommeil sort des vues par défaut, et une bascule la ramène** (`CRM-081`
  tranche 2 b, `docs/SPEC-cards.md` §16.12). La tranche 2 a avait livré la pastille de la fiche en
  nommant elle-même son écart : les deux vues d'un channel montraient l'affaire endormie comme
  avant, si bien que l'endormir ne changeait rien pour l'utilisateur. Le **tableau** et la **vue
  liste** la masquent désormais par défaut, et une case à cocher **« Afficher les affaires en
  sommeil »** — au-dessus des colonnes du tableau, dans les filtres de la liste — les ramène. Rendue
  visible, une affaire endormie est **marquée** d'une pastille compacte portant l'icône de lune et sa
  date de réveil : sans marque, « afficher » reviendrait à noyer. Le réglage vit dans **l'adresse**,
  se partage, survit au rechargement et **se conserve** au passage d'une vue à l'autre — lui seul, le
  tri et la recherche n'ayant aucun sens sur un tableau. « Effacer les filtres » le ramène à son
  défaut avec les deux autres. Les **compteurs suivent ce qui est montré** : le compte d'une colonne,
  son cumul de montants et le total de la liste portent sur les affaires affichées. Enfin, les
  **états vides cessent de mentir** : un tableau sans carte dont toutes les affaires dorment annonce
  « Toutes les affaires de ce channel sont en sommeil » plutôt que « aucune affaire », et la liste
  dit « Aucune affaire éveillée dans ce channel » — les deux offrant le geste qui lève le vide, et
  sans qu'aucune requête supplémentaire soit émise pour cela. Une échéance **échue** reste, comme
  ailleurs, visible partout et sans pastille.

- **Le sommeil d'une affaire se voit et se pilote depuis sa fiche** (`CRM-081` tranche 2 a,
  `docs/SPEC-cards.md` §16.11). La tranche 1 avait posé la règle en base sans aucune surface : une
  affaire endormie restait indistinguable d'une autre. L'en-tête porte désormais une **pastille**
  « En sommeil jusqu'au … » à côté de la pilule d'archivage — les deux coexistent —, et un geste à
  deux visages : « Mettre en sommeil » ouvre un panneau de quatre échéances usuelles — demain, dans
  trois jours, la semaine prochaine, le mois prochain — et d'une échéance choisie ; « Réveiller »
  appelle la fonction directement, sans panneau ni confirmation, le geste étant réversible. Une
  échéance **échue** n'est pas un sommeil : la colonne conserve sa valeur, l'écran ne montre rien,
  et aucun état « sommeil expiré » n'est inventé. Aucune garde de saisie ne double la base — une
  échéance passée est **envoyée**, refusée par la base, et le refus est écrit sous le champ. Le fil
  de l'affaire nomme les deux gestes, « Affaire mise en sommeil » et « Affaire réveillée », avec
  leur échéance. Le seed pose deux affaires de démonstration, l'une endormie et l'autre au sommeil
  échu, sans quoi l'écran ne serait démontrable dans aucun des deux états.

- **Une affaire peut être mise en sommeil, et le geste est gardé** (`CRM-081` tranche 1,
  `docs/SPEC-cards.md` §16). `cards.snoozed_until` existait depuis `CRM-040` sans geste, sans règle
  et sans lecteur, ouverte en écriture libre à tout membre. Deux RPC la prennent en charge —
  `snooze_card(card_id, until)` et `wake_card(card_id)` —, et la colonne est **retirée** des
  écritures directes : elle devient le constat d'un geste, non une saisie. Quatre refus, dans
  l'ordre où la garde les oppose : une affaire archivée, en corbeille ou invisible est **absente**
  plutôt qu'interdite ; un lecteur reçoit `403` ; une échéance manquante ou passée est refusée —
  une échéance passée serait acceptée sans effet observable, le sommeil étant défini comme « non
  nul ET futur ». Cette définition rend inutile tout réveil planifié : le temps suffit à en sortir.
  Le fil de l'affaire porte deux événements nouveaux, `snoozed` et `woken`, écrits par un trigger
  de table — une écriture par la clé de service laisse donc elle aussi sa trace. Preuves :
  `supabase/tests/0042_snooze_cards.test.sql` (**30 assertions**) et `e2e/api/snooze.spec.ts`
  (**9 scénarios**, jetons réels). **Aucun écran** : la mise en sommeil ne se voit pas encore dans
  le board ni dans la vue liste, et l'affaire y reste visible — tranche 2 (§16.10).

- **La vue liste prouve ses données longues et sa seconde page dans l'écran réel** (`CRM-046`
  tranche 2, `docs/SPEC-seed.md` §9.11.7 preuves n° 4 et n° 6). Les deux scénarios de données
  longues de `e2e/ui/liste-cards.spec.ts` servaient une affaire **fabriquée sur le réseau**, le seed
  n'en portant aucune ; ils se connectent désormais au clavier avec le compte de l'administratrice,
  ouvrent « Studio web / Maintenance » et **relisent dans l'écran** les longueurs que la base porte —
  128 et 134 caractères. Un troisième scénario franchit la **seconde page par le bouton du produit**
  et constate ses deux affaires, « Page suivante » devenant inactif au bout de la plage. Trois
  captures observées, dont `docs/captures/CRM-046/liste-seconde-page-1440.jpg`. Le récapitulatif du
  seed, qui annonçait quinze cards là où la base en porte quarante et une, compte enfin le volume.

- **L'écran d'administration ne propose plus qu'on le croie sur parole : sa liste de workflows est
  mesurée, et le refus qui la double aussi** (`CRM-033`, `docs/SPEC-workflow-engine.md` §4.12.9).
  Affecter un workflow à un channel obéit à une règle de base depuis `CRM-033` — un workflow
  `global` du workspace, ou un workflow `track` du track du channel. L'écran de `CRM-075` filtre sa
  liste en conséquence, et **rien ne le vérifiait**. Deux scénarios d'interface le font désormais :
  le premier compare la liste entière, track par track — « Conseil & IA » propose sa copie de portée
  `track`, « Studio web » ne la propose pas — plutôt que de constater une absence, qu'un sélecteur
  vide suffirait à satisfaire ; le second reproduit la **course** que la spécification nommait sans
  l'éprouver : un workflow déplacé vers un autre track pendant que le formulaire est ouvert, puis
  l'envoi **refusé par la base**, l'écran affichant « Ce workflow n'est pas affectable à ce track. »
  et aucune ligne n'étant écrite. Trois captures observées, dont
  `docs/captures/CRM-033/refus-workflow-hors-track.jpg`.

#### Corrigé

- **Trois harnais de vérification laissaient `move_card` amputée en sortant** (INC-154). Ils
  rejouent la migration `0013` pour poser leurs dégradations, puis restauraient la fonction depuis
  la migration `0019` — qui n'en est plus la dernière autorité depuis le lot G (migration `0035`,
  blancs Unicode et conservation du commentaire de transition). Chaque exécution réinstallait donc
  une version d'avant le lot G, et la suite pgTAP `0014` rougissait à l'exécution suivante, sur des
  assertions qui ne parlaient pas du harnais fautif. Cinquième occurrence de la même classe
  (décisions 108, 135, 143, 145, INC-153). La chaîne de restauration de `verify-valeurs-champs.sh`,
  `verify-move-card.sh` et `verify-colonnes-protegees.sh` rejoue désormais le lot G, et la migration
  `0047` derrière la `0013` pour la même raison.

- **Le harnais des preuves de refus mourait sur sa propre réussite** (`CRM-014`, INC-147,
  `docs/JOURNAL.md` décision 444). La correction d'INC-147 avait renommé la cible du contrôle de la
  preuve n° 9 en `SPEC_PREUVE_9` sans reprendre le message de sa branche verte, resté sur l'ancien
  `SPEC_INGESTION`. Sous `set -u`, `scripts/verify-preuves-refus.sh` s'interrompait donc sur
  « unbound variable » **exactement quand la preuve passait** — la branche rouge, elle, fonctionnait.
  Le défaut n'était visible qu'en exécutant, et la pile était tombée le jour de l'écriture. Le
  libellé nomme désormais la variable existante et décrit ce que le contrôle mesure réellement : la
  preuve saine de `CRM-057`, témoin positif compris.

- **Le harnais des scripts ne rend plus sept verdicts qui parlaient du shell de l'appelant**
  (`CRM-001`, `CRM-002`, `docs/JOURNAL.md` décision 442). `scripts/verify-scripts.sh` lance
  `./runDev.sh --bootstrap` et `./resetMe.sh --yes` en ne posant que `P2ENJOY_ENV_FILE`. Une
  variable `NPM_CA_FILE` exportée dans le shell — ce que `docs/CloudWorker.md` §2.1 impose pour que
  `npm ci` traverse un proxy TLS interposé — fuyait donc dans chacun de ces appels, et `runDev.sh`
  lui donnait, correctement, priorité sur le `.env` de travail. Les six contrôles qui écrivent une
  valeur invalide et attendent un refus recevaient une **acceptation**, et le septième, écrit pour
  prouver que `resetMe.sh` refuse **avant toute destruction**, provoquait la destruction réelle du
  cluster. La variable est désormais neutralisée une fois en tête du harnais ; les trois contrôles
  qui éprouvent la priorité du shell la posent eux-mêmes sur leur ligne de commande, et aucune
  couverture n'est perdue. Dans la foulée, le refus d'un fichier **illisible** est **déclaré non
  exécutable** lorsque le harnais tourne sous `root` — `chmod 000` n'oppose rien à `root` et la
  lecture aboutit, si bien que la prémisse du contrôle ne peut pas être fabriquée ; il reste
  pleinement exercé sous un compte ordinaire. Mesuré depuis un shell exportant la variable : le
  bilan passe de **8 anomalies** à **1**.

- **La pile redémarre de nouveau sur une base contenant du courrier ou du sommeil** (INC-144,
  `docs/JOURNAL.md` décision 431). Le `migrations-runner` rejoue tout le répertoire à chaque
  démarrage. Cinq migrations — 16, 17, 20, 25 et 30 — réinstallaient la contrainte de vocabulaire
  des événements d'affaire avec la liste de leur époque. Sur une base **peuplée**, les lignes
  existantes emploient depuis longtemps `mail_received`, `mail_sent`, `snoozed` et `woken` :
  PostgreSQL refusait alors la contrainte étroite, et **le démarrage échouait**. Le défaut
  n'apparaissait jamais sur une base neuve, où chaque migration pose sa liste avant que la suivante
  ne l'élargisse.

  Chaque migration ne pose désormais sa liste que si **aucune ligne n'emploie un type qui en est
  absent**. Le vocabulaire appartient ainsi à la dernière migration qui l'étend. Aucun changement
  sur une base neuve ; sur une base peuplée, les migrations anciennes s'abstiennent au lieu
  d'échouer. Le vocabulaire compte **quatorze** types, et non douze comme plusieurs contrôles le
  supposaient encore.

  *Aucune opération de déploiement n'est requise* : la correction porte sur des migrations
  idempotentes, et l'état final de la contrainte est inchangé.

- **Un harnais annonçait « aucune anomalie » en sautant quatre contrôles** (INC-145). La sonde de
  disponibilité de `scripts/verify-scripts.sh` était `docker info`, qui échoue sur un poste dont
  les greffons CLI sont cassés alors que le démon répond. Le harnais rendait un vert obtenu par
  omission. La sonde interroge désormais l'outil que les contrôles emploient réellement ; ils
  passent de 95 à **104**. Deux autres défauts corrigés au même endroit : un contrôle qui accusait
  la garde des ports d'un défaut inexistant lorsque `docker ps` est muet, et une liste de marqueurs
  de rôle de migration restée à un seul fichier alors que `CRM-057` en a livré un second.

- **Deux preuves du harnais du jeu de démonstration révisées, aucune retirée** (`CRM-046`,
  `scripts/verify-seed-demo.sh`, désormais **69 contrôles sans anomalie**). Sa dégradation
  volontaire n° 1 vidait l'étape « Livré » en archivant **une** affaire désignée par son
  identifiant : le volume posé par la même unité l'avait rendue muette, et le contrôle qu'elle
  devait faire mordre restait vert sans rien prouver. Elle archive maintenant **toute** affaire
  active de l'étape, et les comptes d'écritures attendus s'en déduisent. Sa preuve n° 13 figeait le
  fait qu'un lecteur ne voyait pas le track portant le channel ouvert par son droit fin : la
  décision 333 a tranché l'inverse et rendu la lecture d'un track transitive, la preuve dit
  désormais la règle en vigueur, et `docs/SPEC-seed.md` §9.7 cesse d'annoncer INC-075 comme ouverte.

- **Spécification de la tranche « volume et données longues » du jeu de démonstration**
  (`CRM-046`, `docs/SPEC-seed.md` §9.11, sept sous-chapitres). Écrite **après mesure sur la pile
  réelle** : le titre le plus long du seed fait **36** caractères, la prochaine action la plus
  longue **34**, et le channel le plus chargé porte **4** cards actives là où la vue liste pagine
  à 25. Les données longues et la seconde page de `CRM-042` sont donc, à ce jour, prouvées contre
  des réponses substituées seulement. Le contrat pose vingt-six cards dans `maintenance` — vingt-sept
  actives, une première page pleine et une seconde page de deux lignes —, dont une portant un titre
  de 128 caractères et une prochaine action de 134, et **exclut** les étapes `realisation` et
  `perdu`, dont les exigences de transition rendraient toute card sans valeur une trace fabriquée.

- **Le jeu de démonstration porte enfin du volume et des données longues** (`CRM-046` tranche 2,
  `docs/SPEC-seed.md` §9.11). Vingt-six cards dans « Maintenance », qui passe de 1 à **27** affaires
  actives : la vue liste y a une **première page pleine** de 25 lignes et une **seconde page** de
  deux, et l'une des affaires porte un titre de 128 caractères et une prochaine action de 134. La
  seconde page et les données longues cessent d'être prouvées contre des réponses substituées : six
  scénarios de `e2e/api/liste-cards.spec.ts` les établissent avec le jeton réel de l'administratrice,
  et deux captures les montrent sur une session réellement connectée. Le seed s'interdit désormais
  de poser du volume sur l'étape « Signature » : mesuré, cela détruisait l'inversion de comptes que
  l'écran de prévisualisation des exigences démontre.

- **Le parcours « transition bloquée → saisie → transition réussie » est éprouvé de bout en bout,
  sur une session réelle** (`CRM-037`, `docs/SPEC-form-composer.md` §4 quater). Les trois gestes
  existaient et étaient prouvés séparément, mais chacun contre des **réponses réseau substituées** :
  rien ne garantissait que le serveur rende bien le refus attendu, ni que l'écriture émise par la
  fiche suffise à le lever. `e2e/ui/parcours-transition.spec.ts` enchaîne désormais le tout sans
  aucune substitution — connexion par le formulaire, refus de la garde, reprise suivie au clic,
  saisie au clavier, second déplacement réussi — et **relit deux fois hors interface** : la valeur
  écrite, puis l'étape de l'affaire. Un affichage confirmé n'est pas une écriture confirmée.
  Sa **contre-épreuve** a établi deux faits qui n'étaient pas supposés : une ligne de valeur
  **présente mais vide** ne lève pas le refus — la garde lit la valeur, pas l'existence de la ligne
  —, et sur un champ `url` la **chaîne vide n'est pas exprimable**, la validation la refusant avant
  la garde.

- **Les six champs d'en-tête d'une affaire se MODIFIENT depuis sa fiche** (`CRM-040`,
  `docs/SPEC-cards.md` §15 bis, `docs/DESIGN_SYSTEM.md` §5.3 ter). L'en-tête livré plus tôt les
  montrait sans permettre de les corriger ; l'écart était nommé — « rien en base ne la bloque, ce
  qui manque est le geste ». Une commande « Modifier » bascule l'en-tête en édition : titre,
  responsable, montant, devise, prochaine action et échéance y sont **tous** rendus, y compris ceux
  dont la lecture omet la ligne — sans ce mode, il n'existerait aucun endroit où saisir le montant
  d'une affaire qui n'en a pas.
  Chaque champ **écrit sa propre valeur** dès qu'elle est arrêtée, sans bouton d'enregistrement :
  chaque colonne ayant son refus propre, un envoi groupé ferait échouer le titre saisi à cause d'une
  devise mal formée. La liste des responsables n'est lue qu'à l'ouverture de l'édition, jamais au
  chargement de la fiche.
  **La commande n'est jamais éteinte d'avance, quel que soit le rôle.** Un lecteur seul l'ouvre,
  écrit, et lit « rien n'a été enregistré » — mesuré, la politique rend `200` avec **zéro ligne** et
  non un refus : annoncer « Enregistré » aurait été une simulation de succès. Aucune garde de saisie
  ne double une contrainte de la base : un titre vide et un montant négatif sont envoyés, et c'est
  la base qui tranche — le second est d'ailleurs accepté, aucune contrainte de signe n'existant.
  Changer le responsable est la seule des six écritures qui laisse une trace dans le fil, un
  événement `assigned` posé par le serveur ; l'écart est nommé et non comblé au passage.

- **La fiche d'une affaire montre enfin ce qu'elle EST : son responsable, son montant, sa prochaine
  action et son adresse email** (`CRM-040`, `docs/SPEC-cards.md` §15, `docs/DESIGN_SYSTEM.md`
  §5.3 bis). Le §5.3 du design system nommait ces champs depuis `CRM-000` et rien ne les rendait :
  la fiche livrée par `CRM-037` ouvrait directement sur le formulaire, et le titre n'était visible
  que dans l'en-tête d'application. Le motif écrit partout — « exige une session, INC-021 » — avait
  survécu à sa cause de neuf unités, INC-021 étant close depuis `CRM-009`.
  L'en-tête est en **haut** de la colonne gauche, au-dessus du formulaire : on lit l'identité d'une
  affaire avant son dossier, et le bas de cette colonne est déjà pris par le geste de retrait.
  **Une donnée absente n'est jamais un tiret** : la ligne du montant et celle de la prochaine action
  disparaissent entièrement, tandis que le responsable absent porte une **phrase** — n'avoir
  personne à qui s'adresser est un fait de l'affaire, là où une affaire sans montant chiffré est le
  cas ordinaire d'un début de qualification. Une affaire **archivée** porte sa pilule « Archivé » à
  côté de son titre, sans quoi sa fiche serait indistinguable de celle d'une affaire en cours.
  **L'adresse email est composée à l'écran, jamais lue en colonne** — `email_local_part` vient de
  la card, le domaine du workspace de la relation embarquée —, et sans domaine **aucune** adresse
  n'est rendue : une adresse amputée ne serait pas incomplète, elle serait fausse. La commande de
  copie appelle réellement le presse-papiers, remplace son libellé par « Copié » deux secondes, et
  **dit son échec** avec la manœuvre de remplacement lorsque le navigateur la refuse.
  Aucune requête supplémentaire : le `select` que la fiche émettait déjà est élargi. La relation du
  responsable est nommée par sa contrainte — mesuré, un `profiles(full_name)` nu est refusé en
  `PGRST201`, trois clés étrangères de `cards` désignant `profiles`.
  **L'écriture de ces six champs reste due** : les privilèges existent en base, le geste
  d'interface non (§15.1).

- **Un déplacement refusé pour réponses manquantes se reprend depuis la fiche de l'affaire**
  (`CRM-037`, `docs/SPEC-form-composer.md` §4 ter, `docs/DESIGN_SYSTEM.md` §5.7 quater). Le §4.5
  posait depuis `CRM-000` que « l'interface met en évidence les champs concernés et fait défiler
  jusqu'au premier » ; la phrase était restée lettre morte faute de geste déclencheur, et
  `CRM-041` l'a livré. Le bandeau de refus du board porte désormais un lien **« Renseigner ces
  champs »** qui ouvre la fiche en lui transmettant, **dans son adresse**, les clés que `move_card`
  a nommées — un vrai lien, donc partageable et résistant au rechargement.
  **La règle qui commande tout est imposée par une mesure, pas préférée** : sur le seed, dix-neuf
  couples (affaire, transition) sont refusables pour champs manquants, et dans **dix** d'entre eux
  le champ nommé est `motif-perte`, dont la règle à l'étape de départ est `hidden`. Or un champ
  masqué et vide n'est rendu par **aucune** des trois destinations du §4.2 : le refus désignait donc
  un champ que la fiche ne montrait nulle part, et marquer une affaire perdue était impossible
  depuis l'interface. Un champ nommé par le refus rejoint désormais le formulaire, saisissable,
  quelle que soit sa règle — **quatrième destination**, bornée par l'archivage, qui garde sa
  primauté.
  **Le premier champ concerné prend le focus**, pas seulement le défilement : faire défiler sans
  déplacer le focus laisserait l'utilisateur au clavier en tête de page. Le geste ne se produit
  qu'une fois par adresse — le rejouer volerait le focus pendant la saisie — et respecte
  `prefers-reduced-motion`. La mise en évidence emploie `--color-brand` et **non** `--color-danger` :
  le champ est demandé, il n'est pas fautif.
  **Ce qui n'est pas fait est écrit** : l'étape de destination n'est pas nommée dans la mention —
  l'adresse ne la porte pas, et l'inventer serait une invention —, et le déplacement n'est **pas
  rejoué** après saisie.

- **On peut enfin répondre aux questions d'une affaire depuis sa fiche** (`CRM-037`,
  `docs/SPEC-form-composer.md` §4 bis, `docs/DESIGN_SYSTEM.md` §5.7 ter). Le §4.7 posait « aucune
  écriture depuis l'écran » **en invoquant INC-021**, close depuis `CRM-009` : la limite avait
  survécu à son motif. La décision 334 la lève et ramène l'unité à sa Definition of Done d'origine,
  qui exige depuis toujours la **saisie**. Aucune règle métier n'est créée : `CRM-036` livrait déjà
  la table, ses politiques et sa validation ; il manquait le chemin vers elles.
  **Aucun bouton « Enregistrer » : chaque question s'écrit pour elle-même** — perte du focus pour
  les saisies, changement pour les cases et les listes. Ce n'est pas un goût d'interface, c'est une
  mesure : un lot est une transaction, et le scénario `S2` de la preuve d'API constate qu'une seule
  valeur invalide empêche l'enregistrement de **toutes** les autres. Un écran à bouton unique
  perdrait donc une saisie correcte à cause d'une saisie voisine, et n'aurait qu'un refus global à
  montrer là où le §4.5 exige une erreur **par champ**.
  **Quatre états par question** : rien, « Enregistrement… », « Enregistré », ou le refus, lu sous la
  question et pris à un dictionnaire fermé — jamais le texte du serveur. **Un refus n'efface pas la
  saisie** : elle reste à l'écran avec son explication, c'est la valeur enregistrée qui ne bouge
  pas. **Le contrôle n'est jamais éteint**, ni pendant l'envoi — un contrôle désactivé perd le focus
  du clavier —, ni selon le rôle : la règle vit dans la politique RLS, et l'écran montre le refus
  plutôt que de l'anticiper.
  **Répondre à une question obligatoire fait disparaître son alerte sans rechargement**, et la vider
  la fait revenir : « renseigné » est recalculé par le **même** prédicat que le chargement, celui
  que la garde de `move_card` partage. **Vider est une écriture, pas une suppression** — personne ne
  supprime une valeur. **La section repliée reste en lecture seule** : elle porte des réponses que
  l'étape courante ne demande pas.
  **`updated_by` n'est pas renseignée, et c'est mesuré** : la colonne est ouverte en écriture au
  rôle authentifié et aucun trigger ne la dérive, mais la remplir depuis le client serait une
  déclaration, pas une preuve. La trace faisant foi de l'auteur vient du serveur — l'`actor_id` de
  `card_events`, posé depuis la session réelle, et la preuve d'API le constate.
  Le bandeau « Consultation seule » a disparu avec la livraison. `CRM-037` reste `[~]` : le parcours
  « transition bloquée → saisie → transition réussie » exige un contrôle de transition, dû par
  `CRM-041` (INC-062).

- **L'éditeur de workflows offre enfin le geste « Comparer à la source »** (`CRM-032`,
  `docs/SPEC-workflow-engine.md` §4 quater, `docs/DESIGN_SYSTEM.md` §5.15). Le §4.1 le promettait
  depuis l'origine ; la fonction existait depuis la tranche précédente, mais aucun écran ne
  l'appelait. Sur un workflow copié, la mention de divergence porte désormais une commande, et le
  résultat s'écrit sous elle : soit « Cette copie est identique à sa source. », soit les compteurs
  d'écarts et les **cinq** collections — étapes, transitions, champs, règles, exigences — avec, pour
  chaque modification, l'attribut nommé et son avant → après. **Aucune écriture, et aucune
  resynchronisation** : la règle du §4.1 est intacte, seule l'interdiction de *comparer* tombe, et
  elle tombe parce que le geste existe désormais.
  **La commande est offerte même quand la source n'a pas changé**, et ce n'est pas une symétrie
  gratuite : le signal de divergence dit que la SOURCE a bougé, jamais que la copie s'en écarte —
  une copie modifiée dont la source est intacte diverge pourtant, et ne l'offrir que sur le signal
  cacherait exactement ce cas. **Elle n'est pas réservée à l'administrateur**, à la différence de
  tous les autres gestes de cet éditeur : comparer est une lecture, et un `viewer` obtient le même
  document. **Le résultat s'efface dès qu'il devient faux** — au changement de workflow, et à tout
  geste qui réécrit la structure : un document de comparaison décrit un instant.
  **Ce que l'écran n'a pas regardé, il le dit** : le nom, la portée et le track ne sont pas
  comparés, la copie ne les reprenant pas de sa source, et une ligne l'écrit plutôt qu'un intitulé
  toujours vide qui laisserait croire à une mesure jamais faite.
  Un workflow qui n'est la copie de personne ne rend toujours **rien** — ni mention, ni commande.
  `CRM-032` est **close**.

- **Un workflow copié peut enfin dire EN QUOI il s'écarte de sa source** (`CRM-032`,
  `docs/SPEC-workflow-engine.md` §4 ter, migration 43). Le §4 bis disait **qu'**une source avait
  changé ; il ne disait pas **quoi**. La nouvelle RPC `compare_workflow_with_source(workflow_id)`
  rend, pour une copie donnée, quelles étapes, arêtes, questions, règles et exigences la
  distinguent de sa source vivante — et pour chaque modification, quel attribut a changé, de quelle
  valeur à quelle valeur. Elle est `STABLE` et **n'écrit rien** : le §4.1 interdit toute
  réapplication automatique, et comparer n'est pas resynchroniser. `SECURITY INVOKER`, comme
  `compare_workflow_versions` et pour le même motif : la politique de lecture de `workflows` est
  déjà la règle d'autorisation exacte du geste, et deux formulations d'une même règle finissent par
  diverger. Un `viewer` compare donc, et obtient le même document qu'un administrateur.
  **La comparaison de `CRM-078` ne pouvait pas servir**, et ce n'est pas une opinion : une copie ne
  partage **aucun** identifiant de composition avec sa source — mesuré, zéro étape commune sur la
  copie du seed —, de sorte qu'un appariement par identifiant rendrait « sept étapes retirées, sept
  ajoutées » sur deux workflows rigoureusement identiques. L'appariement se fait donc sur **les
  clés naturelles qui ont servi au remappage** : `node_id` pour une étape, le couple de nœuds pour
  une arête, `key` pour un champ. Conséquence assumée et figée par une preuve : renommer un champ
  dans la copie rend **un retrait et un ajout**, jamais une modification. L'algorithme de
  différence de `CRM-078` est réutilisé tel quel, appelé cinq fois, plutôt que réécrit. Quatre
  refus : appelant non authentifié, `workflow introuvable` — le même message pour un identifiant
  inventé et pour un workflow d'un autre workspace, la fonction n'étant pas un oracle
  d'existence —, `workflow non derive`, et `source introuvable`. **Aucun écran** : le geste
  d'interface qui appellera cette comparaison reste dû, et la mention du §4 bis demeure sans
  commande.

- **Un workflow copié dit d'où il vient, et si sa source a changé depuis** (`CRM-032`,
  `docs/SPEC-workflow-engine.md` §4 bis, `docs/DESIGN_SYSTEM.md` §5.15). La copie d'un workflow
  vers un track est une divergence assumée : modifier l'original ne se propage pas. La donnée qui
  porte ce fait — la vue `workflow_derivations` et son empreinte de composition — existait depuis
  `CRM-032`, mais rien ne l'affichait, l'unité étant alors suspendue à l'absence d'écran
  d'administration authentifié. L'éditeur de workflows écrit désormais, en tête du workflow
  choisi : « Ce workflow dérive de *X*. », puis « La source n'a pas changé depuis la copie du
  *jj/mm/aaaa hh:mm*. » ou « La source a changé depuis la copie du *…*. Les modifications ne sont
  pas reportées automatiquement. », et « Cette source est archivée. » lorsque c'est le cas. Un
  workflow qui n'est la copie de personne ne rend **rien** — c'est le cas normal. La mention ne
  porte **aucune commande** : ni resynchronisation ni comparaison n'existent dans le produit, et un
  bouton grisé enseignerait un geste qui n'existe pas. La date affichée est celle de la **copie**,
  jamais celle de la modification : cette dernière ne voit pas les suppressions dans la source, et
  l'afficher ferait mentir l'écran. Preuves : 11 assertions unitaires, 8 scénarios de composant,
  3 scénarios d'interface — dont un qui **provoque réellement** la divergence en modifiant la
  source puis la restaure — et 3 captures observées.

- **Un workflow se crée depuis l'éditeur d'administration** (`CRM-031`,
  `docs/SPEC-workflow-engine.md` §3 bis, `docs/DESIGN_SYSTEM.md` §5.15). L'éditeur livré par
  `CRM-076` composait les workflows existants et renvoyait leur création à l'API : l'état vide de
  l'écran était donc un cul-de-sac, et un espace de travail neuf — qui n'a aucun workflow — restait
  sans issue. Le geste est livré : un bouton « Nouveau workflow » au-dessus de la liste **et dans
  l'état vide**, un formulaire de deux ou trois champs — nom, portée globale ou propre à un track,
  et le track sous cette seconde portée seulement. Le sélecteur de track est **absent** sous la
  portée globale, non grisé, et la bascule de portée **oublie** le track choisi de sorte qu'aucun
  `track_id` résiduel ne parte avec une portée globale. Aucune case « par défaut » n'est offerte :
  elle serait refusée sur tout espace de travail ayant déjà son défaut. Le workflow naît **vide**,
  devient aussitôt le workflow choisi, et son bloc d'étapes affiche « Ce workflow n'a aucune
  étape. » — le brouillon que la spécification décrit depuis `CRM-031`, montré plutôt que raconté.
  Preuves : 13 assertions unitaires, 11 scénarios de composant dont l'état vide, 11 scénarios
  d'API rejouant les dix refus mesurés — dont deux que l'écran ne peut pas produire —, 7 scénarios
  d'interface à la souris et au clavier avec la ligne confirmée en base, et 6 captures observées.

- **Le catalogue de nœuds a son écran d'administration** (`CRM-030`,
  `docs/SPEC-workflow-engine.md` §2 bis, `docs/DESIGN_SYSTEM.md` §5.18). Cinquième surface
  d'administration, atteinte par « Réglages ▸ Catalogue de nœuds ». Elle liste le catalogue entier
  — **les nœuds archivés compris, à leur place** —, crée un nœud, en modifie le libellé, le type, la
  couleur, la probabilité et le seuil de relance, l'archive et le rétablit. La **clé ne se modifie
  pas**, et l'écran le dit en phrase plutôt qu'en champ grisé : la comparabilité analytique repose
  sur elle. Les deux valeurs numériques sont facultatives, et un champ laissé vide arrive en base à
  `NULL` — jamais à `0`, qui est une valeur du produit et non son absence.
- **Le catalogue de nœuds se réordonne depuis son écran** (`CRM-030`,
  `docs/SPEC-workflow-engine.md` §2 ter, `docs/DESIGN_SYSTEM.md` §5.18, `docs/manual.md`
  §5 *quater*.5). Deux flèches par ligne active la font monter ou descendre d'un cran, à la souris
  comme au clavier ; chaque clic écrit une seule position sur une seule ligne, la liste n'étant
  jamais renumérotée. Les flèches sont **éteintes aux extrémités et jamais masquées**, avec une
  infobulle qui distingue « déjà en tête de liste » de « les positions ne se distinguent plus » —
  deux causes que confondre aurait rendu un message faux. Un nœud **archivé** ne se déplace pas mais
  **garde sa place**, et le calcul le compte comme voisine : c'est la liste affichée qui fait foi,
  pas une sous-liste que personne ne voit. Le calcul de `CRM-075` est réutilisé, jamais dupliqué.
  **Mesuré** : déplacer un nœud qu'occupent des affaires actives est **accepté** — la garde du §2.6
  ne se déclenche qu'à l'archivage —, et un `viewer` reçoit `200` et zéro ligne, sa position relue
  inchangée. C'était le dernier manque de `CRM-030`.
- **Le refus d'archiver un nœud occupé est traduit avec son compte d'affaires** (`CRM-030`,
  `docs/SPEC-workflow-engine.md` §2 bis.5). La commande n'est jamais éteinte d'avance : l'écran
  envoie, la base refuse, et l'alerte écrit combien d'affaires en cours occupent le nœud avec la
  manœuvre à faire. Ce refus partage son `SQLSTATE` avec celui de la RLS ; les confondre aurait fait
  lire un refus **rattrapable** comme un refus de droit.

#### Corrigé

- **Le §2.6 de `docs/SPEC-workflow-engine.md` décrivait comme « non livrable » une garde livrée
  depuis `CRM-040`.** La garde d'archivage d'un nœud occupé est posée par la migration 11 depuis le
  2026-08-08 ; le chapitre écrit en août 2026 n'avait pas été relu. Le texte d'origine est conservé
  pour son motif, et la mesure du 2026-08-16 est ajoutée. Sa preuve d'API — le refus reçu et sa
  contre-épreuve sur un nœud libre — manquait aussi : elle est écrite.

- **Le guide de démarrage est éprouvé sur un espace de travail réellement vide** (`CRM-079`,
  `docs/SPEC-onboarding.md` §8 ter). C'est l'écran du **vrai premier lancement**, celui d'un compte
  dont l'espace ne porte encore aucun objet : « 1 étape(s) sur 5 », la première accomplie par la
  connexion, les quatre autres à faire avec la phrase qui dit ce que l'appelant **voit**, et leurs
  liens jamais éteints. Aucune preuve d'interface ne montrait cet état, que le seed ne porte pas.
  Il établit au passage la distinction du §6.2 que rien n'éprouvait : les quatre étapes sont
  **à faire** et non « non mesurable », `mail_inbound_accounts` rendant `200` et zéro pour une
  session ouverte — le `401` connu est celui de la clé **anonyme**.
  **Le seed n'est pas étendu** : `CRM-005` pose « un workspace » et `scripts/verify-seed.sh` le
  vérifie ; la preuve fabrique son espace vide et le détruit, puis **constate** qu'il ne reste
  qu'un workspace en base. `CRM-079` est **close**.
- **Le harnais dédié du guide de démarrage** (`CRM-079`, `scripts/verify-onboarding.sh`,
  `docs/SPEC-onboarding.md` §8 bis). Il rassemble en une commande les preuves que le §8 laissait
  dispersées entre cinq fichiers — traçabilité, captures, Vitest, API, interface — et **fige les
  fichiers autant que les tests**, un compte qui monte étant un écart au même titre qu'un compte
  qui descend. **27 contrôles, aucune anomalie.** Son contrat a été écrit et committé **avant sa
  première ligne de code**.
- **Le harnais est non complaisant** : il dégrade réellement les deux fichiers de l'unité — filtre
  de corbeille, refus du `count` absent, seuil d'accomplissement, maintien du guide sur une étape
  non mesurable, garde de session — et exige que la suite unitaire rougisse à chaque fois. La
  restauration est **constatée octet à octet** contre un instantané pris avant, jamais contre
  `HEAD`. Une dégradation d'abord inapplicable a été **signalée comme telle plutôt que comptée
  verte**, puis corrigée.
- **Le chapitre 1 *bis* du manuel** décrit le parcours du premier lancement : les cinq étapes, où
  chacune se fait, le fait que leur état est **mesuré à chaque affichage** et jamais mémorisé, que
  le guide rapporte ce que le compte **voit** et non ce qui existe, et que le masquage est limité à
  la session sans rien écrire durablement sur l'appareil. Le sommaire gagne sa ligne.
- **Les écrans du versionnement des workflows** (`CRM-078`, cinquième tranche,
  `docs/SPEC-workflow-engine.md` §7 ter.14). Un sixième bloc, au bas de l'éditeur de workflows,
  rend accessibles à un administrateur les quatre gestes que les tranches précédentes n'offraient
  que par l'API : la **liste des versions** avec leur auteur nommé, la **publication** d'une
  composition avec sa note facultative, l'**aperçu de comparaison** de deux versions rangé en six
  familles, et l'**aperçu du plan** de restauration avec son verdict, ses compteurs et sa liste
  d'affaires dont la troncature est écrite.
- **Les instructions de remappage se saisissent sur les étapes retirées**, une liste déroulante par
  étape, dont les destinations sont les étapes de la version — seul endroit où une étape que la base
  ne porte plus est encore nommée. **Aucune destination n'est pré-remplie** : le produit ne devine
  pas, et une étape sans instruction laisse le plan non applicable. Chaque choix **relance le calcul
  du plan** plutôt que de recalculer le verdict dans le navigateur.
- **Rien n'est calculé par l'écran, et aucune commande n'est éteinte d'avance.** « Restaurer » reste
  offerte même lorsque le plan n'est pas applicable : la garde est la vérification 7 de la fonction,
  et un bouton grisé ferait passer une règle de base pour une décision d'interface. Les refus de la
  base sont traduits par un **dictionnaire fermé** de quinze messages, jamais affichés bruts.
- **Le chapitre 5 bis.6 du manuel** décrit les quatre gestes, ce qui n'est pas restauré et pourquoi,
  et ce qui reste hors interface. La ligne 20 bis du sommaire passe de « partiellement livré côté
  serveur, sans écran » à **livré**.
- **Restaurer une version de workflow** (`CRM-078`, quatrième tranche,
  `docs/SPEC-workflow-engine.md` §7 ter.13). La RPC `public.restore_workflow_version` rend la
  composition vivante d'un workflow égale à celle qu'une version a photographiée, **en une
  transaction ou pas du tout**. Elle **rejoue le plan de remappage dans sa propre transaction** —
  un plan pré-calculé n'est jamais accepté, la structure vivante ayant pu bouger — et ses huit
  refus remontent tels quels : la règle de remappage n'est écrite qu'une fois.
- **Le retour arrière est un point de retour publié**, et non un journal parallèle. Avant d'écrire,
  la composition vivante est publiée comme version par la vraie RPC `publish_workflow_version` —
  sauf lorsque la dernière version joue déjà ce rôle. Revenir en arrière est alors la restauration
  elle-même appliquée à ce point : **le même code**, éprouvé par les mêmes preuves.
- **Un champ surnuméraire est archivé, jamais supprimé.** MESURÉ : `form_fields` ne porte aucune
  politique `delete` et `authenticated` n'a que `select`, `insert`, `update` ; supprimer un champ
  pour rétablir une structure aurait détruit les saisies de `card_field_values`, qu'aucune version
  ne conserve. La conséquence est rendue plutôt que masquée : `matches_version` dit si l'empreinte
  obtenue égale celle de la version.
- **L'identité du workflow n'est pas restaurée** — nom, portée, track, défaut et archivage sont le
  placement et non la composition. Les restaurer aurait été un déménagement caché dans un
  rétablissement.

#### Corrigé

- **La concurrence optimiste de la restauration rend enfin le `409` qu'elle annonçait**
  (`CRM-078`, quatrième tranche). Lorsque `expected_live_fingerprint` est périmée, l'appel rendait
  en pratique un `400` : PostgREST rend `400` pour tout `SQLSTATE` `P0001`, et seul un `SQLSTATE` de
  la forme `PT<statut>` fait choisir son code HTTP à une fonction. La spécification exigeait
  `P0001` **et** `409`, ce qui était inconciliable ; c'est le `SQLSTATE` qui a cédé, le code HTTP
  étant le seul des deux qu'elle argumentait. Pour un écran, la différence n'est pas cosmétique :
  un `400` dit « votre demande est mal formée », là où le `409` dit « votre demande était valide,
  mais la structure a bougé — redemandez le plan ». Le message et le `detail` sont inchangés.

#### Documentation

- **Le registre repasse à zéro entrée ouverte** (décisions 428 à 430). Les trois entrées consignées
  par les sessions de `CRM-077` et `CRM-078` sont arbitrées ; l'index passe à **cent vingt-deux**.
- **INC-120 était INC-094 rouverte.** La garde des élévations de privilège avait déjà été tranchée
  le 2026-08-13 par la décision 363 ; faute de mise en œuvre, le harnais est resté rouge quatre
  jours et une session ultérieure a reconsigné le même fait sous un numéro neuf. La garde cesse
  d'énumérer les fichiers autorisés : elle vérifie une **propriété mécanique** — le `raise exception`
  sur `current_user` — et le motif mesuré en en-tête. Une liste blanche a déjà échoué une fois, pour
  la raison même qui la rendait séduisante.
- **INC-121 — un compteur se calcule, une preuve due reste rouge.** Les deux compteurs périmés de
  `verify-preuves-refus.sh` sont remplacés par un comptage en base ; le troisième contrôle **reste
  en échec** et nomme les neuf preuves de refus dues par `CRM-013` et `CRM-014`. Les réaligner
  aurait verdi un produit dont les trois quarts des preuves de refus n'existent pas.
- **INC-122 — une empreinte « inchangée » se compare à elle-même.** Aucun des deux remèdes proposés
  n'est retenu : l'assertion n'a pas besoin d'une constante, elle mesure l'empreinte avant et après
  l'extraction du document. Elle garde tout son pouvoir d'anti-régression et devient valable sur
  n'importe quelle base ; le workflow dérivé se désigne par son nom, ce qui répare la seconde
  assertion par le même geste.

#### Ajouté

- **Avant de restaurer une version, le produit dit card par card où l'affaire atterrit —
  `CRM-078`, troisième tranche** (`supabase/migrations/0041_plan_remappage_cards.sql`,
  `docs/SPEC-workflow-engine.md` §7 ter.12). Restaurer une version rend le workflow égal à la
  composition photographiée, donc les étapes créées **depuis** disparaissent — et des affaires s'y
  trouvent. Une restauration muette sur ces affaires échouerait en base, ou pire, les déplacerait
  sans que personne l'ait demandé.
  - **Le plan, en un appel.** `POST /rest/v1/rpc/plan_card_remapping` rend, pour une version
    cible : les étapes **retirées** et **rétablies**, un compte par résolution, et la liste des
    affaires avec leur destination.
  - **Aucune destination n'est devinée.** Une seule issue est automatique — `unchanged`, quand
    l'étape existe des deux côtés avec le même identifiant, et la card ne bouge pas. Toute autre
    destination vient d'un humain, par `step_overrides`, dont la forme est **celle déjà employée
    par `change_channel_workflow`**. Une affaire sans instruction reste `unresolved`, et
    `ready` est faux : le produit préfère dire « je ne sais pas » plutôt que choisir à la place de
    l'administrateur.
  - **Une étape rétablie n'est jamais proposée comme destination.** Elle est vide par construction,
    et il aurait été tentant d'y verser les affaires des étapes retirées « puisqu'elle revient » :
    ce serait une supposition sur l'intention. Elle est **nommée**, jamais choisie.
  - **Les affaires archivées et celles en corbeille sont dans le plan.** Ce ne sont pas des lignes
    disparues : elles portent un `current_step_id` réel et une clé étrangère opposable. Les exclure
    aurait rendu un plan qui se dit complet et une restauration qui échoue sur une affaire que
    personne ne regardait plus. Chacune porte son `state`.
  - **La liste est bornée, et sa troncature est annoncée.** `card_limit` vaut 200 par défaut et
    1000 au plus ; `total`, `returned` et `truncated` disent exactement ce qui manque. Les
    **compteurs**, eux, portent toujours sur la totalité — un verdict qui dépendrait de la taille
    de la page ne serait pas un verdict. L'ordre place les affaires **bloquantes en tête**, pour
    qu'une troncature ne masque jamais ce qui empêche d'appliquer.
  - **Réservé aux administrateurs, et c'est la condition de justesse du résultat.** `cards`
    applique les droits fins dès sa politique de lecture ; un plan partiel serait pire qu'un refus.
    MESURÉ sur la pile seedée : l'administratrice lit **13 affaires sur 13** malgré un
    `track_members.access = 'none'` sur le track qui en porte six, là où la lectrice n'en lit que
    **7 sur 13**.
  - **Huit refus** : appelant non authentifié (`42501`), `version introuvable` — le même message
    pour une version d'autrui que pour un identifiant inexistant —, `plan reserve aux
    administrateurs` (`42501`), `limite invalide`, `remappage invalide`, `remappage ambigu`,
    `origine de remappage inconnue` et `cible de remappage absente de la version`.
  - **La fonction n'écrit rien** : elle est `STABLE`, ne réserve rien, et ne crée aucune table
    temporaire. Appliquer le plan, et son retour arrière, restent la quatrième tranche ; les écrans
    la cinquième.

- **Deux versions d'un workflow se comparent — `CRM-078`, deuxième tranche**
  (`supabase/migrations/0040_comparaison_versions_workflow.sql`,
  `docs/SPEC-workflow-engine.md` §7 ter.11). La première tranche conservait des photographies ;
  elle ne les lisait pas. Deux versions étaient deux blocs `jsonb` de plusieurs milliers de
  caractères, et dire ce qui avait changé entre les deux supposait de les parcourir à l'œil.
  - **La comparaison, en un appel.**
    `POST /rest/v1/rpc/compare_workflow_versions` rend quelles étapes, arêtes, questions, règles et
    exigences ont été **ajoutées, retirées ou modifiées**, et pour chaque modification **quel
    attribut a changé, de quelle valeur à quelle valeur**. Un élément ajouté ou retiré est rendu
    avec son document complet : un écran peut nommer l'étape disparue, que la base ne porte plus.
  - **Aucune correspondance n'est devinée**, et c'est la règle de fond. Deux éléments sont le même
    élément si et seulement si leur identité — faite d'identifiants réels et d'eux seuls — est
    égale. Un renommage reste **une** étape modifiée ; une étape supprimée puis recréée à
    l'identique rend **un retrait et un ajout**, jamais un inchangé.
  - **Comparer est une lecture**, et rien d'autre : la fonction est `stable`, elle n'écrit aucune
    ligne, et elle est `security invoker` — la politique de lecture des versions est déjà sa règle
    d'autorisation exacte. Un `viewer` compare ; publier reste réservé aux administrateurs.
  - **Quatre refus** : appelant non authentifié, version de base introuvable, version cible
    introuvable — **le même message**, la fonction n'étant pas un oracle d'existence —, et deux
    versions de workflows différents, qui rendraient « tout retiré, tout ajouté ».
  - **Restent dus sous `CRM-078`** : le plan de remappage des cards, son application
    transactionnelle et son retour arrière, et tout écran.

- **Un workflow peut désormais garder trace de ce qu'il était — `CRM-078`, première tranche**
  (`supabase/migrations/0039_versionnement_workflows.sql`, `docs/SPEC-workflow-engine.md` §7 ter).
  Un workflow est une structure vivante : l'éditeur en change les étapes, les arêtes, les champs et
  les règles à tout moment, et rien ne gardait trace de ce qu'il était hier. Une affaire ayant
  circulé sous un graphe donné devenait illisible dès que ce graphe changeait.
  - **Une photographie immuable, à la demande d'un administrateur.**
    `POST /rest/v1/rpc/publish_workflow_version` fige la composition complète du workflow —
    étapes, arêtes, champs, règles de visibilité, exigences de transition —, la numérote dans la
    portée du workflow, la date et l'attribue à son auteur réel.
  - **Immuable pour de bon, et pas seulement par convention** : aucune politique d'écriture, aucun
    privilège pour `anon` ni `authenticated`, et un trigger qui refuse la mise à jour **y compris
    sous la clé de service**. Une version réécrite en silence ne serait plus une preuve de rien.
  - **Publier deux fois la même composition est refusé** : deux versions indiscernables rendraient
    toute comparaison future inexploitable. Republier une composition identique à une version plus
    **ancienne** reste accepté, après un aller-retour : une version dit « voici la structure à cette
    date », pas « voici une structure jamais vue ».
  - **Publier ne change rien au comportement du produit** : les affaires continuent de circuler sur
    la structure vivante, et la garde de transition ne consulte aucune version. Une version est un
    témoin, pas une cible d'exécution.
  - **Le seed publie une version du workflow par défaut** par la véritable RPC, avec le jeton réel
    de l'administratrice — `published_by` porte donc une personne, et le seed le vérifie plutôt que
    de le supposer. Deux passages laissent une seule version.
  - **Prouvé** : 31 assertions pgTAP, 14 scénarios d'API avec les jetons réels des trois profils.

- **Une commande unique dit si la corbeille tient encore — `CRM-077`**
  (`scripts/verify-corbeille.sh`, `docs/SPEC-corbeille.md` §5 bis). Les preuves de la corbeille
  étaient dispersées entre **neuf fichiers** : aucune commande ne rendait un verdict d'ensemble.
  - **Sept preuves rejouées en un passage** : la traçabilité des douze fichiers de l'unité, les
    captures des quatre paliers, les deux suites de base de données, les tests du modèle, de l'écran
    et de la fiche d'affaire, les scénarios d'API avec les jetons réels des trois profils, et le
    parcours d'interface au clavier et à la souris.
  - **Les comptes sont figés, fichiers ET assertions** : une suite entière qui disparaîtrait sans
    faire baisser le nombre d'assertions serait vue, et l'inverse aussi.
  - **Le harnais refuse d'être complaisant** : il retire réellement, une par une, quatre règles dont
    la disparition serait invisible à l'écran — le filtre qui ne montre que ce qui est retiré,
    l'omission des décomptes nuls, le refus nommé de restaurer sous un parent retiré, et la réponse
    « sans effet » d'un retrait refusé en silence — et **exige que les tests rougissent** à chaque
    fois. Les fichiers sont ensuite comparés **octet à octet** à leur état d'avant.
  - `--rapide` omet les parcours navigateur, et **l'annonce dans sa sortie** plutôt que de le taire.

- **Une affaire se met à la corbeille depuis sa fiche — `CRM-077`** (`webapp/src/app/RouteCard.tsx`,
  `webapp/src/lib/corbeille.ts`, `docs/SPEC-corbeille.md` §4 ter). Le geste existait pour un track et
  un channel ; **une affaire ne se retirait depuis aucun écran**.
  - **« Mettre à la corbeille » en bas de la fiche d'une affaire**, sous son formulaire. Ni le
    tableau kanban ni la vue liste ne l'offrent, et les deux motifs sont écrits : le menu d'une carte
    du tableau ne présente que les déplacements déclarés par le workflow, et le tableau de la vue
    liste ne déclare aucune colonne d'actions.
  - **La confirmation nomme l'affaire et ne porte AUCUN décompte** : une affaire n'a pas d'objet qui
    deviendrait inaccessible avec elle. Tant qu'elle n'est pas validée, rien n'est écrit.
  - **Après le retrait, l'écran dit que l'affaire est à la corbeille**, et non « Card introuvable » —
    ce serait faux pour qui vient de la retirer. Il offre **deux chemins** : revenir au channel, ou
    ouvrir la corbeille pour l'y restaurer.
  - **Le geste n'est PAS réservé aux administrateurs**, contrairement à celui d'un track. MESURÉ avec
    les jetons réels : un business developer réussit, la règle portant sur le droit d'écriture du
    channel. Une personne en lecture seule reçoit une réponse **sans effet**, que l'écran nomme.
  - **L'historique de l'affaire enregistre le retrait**, avec son auteur et sa date, écrit par la
    base seule — l'écran n'écrit que la date de retrait.
  - **Le manuel gagne le chapitre 4.7 *bis***, et le chapitre de la corbeille cesse d'annoncer
    qu'une affaire ne peut être retirée d'aucun écran.

- **La corbeille se remplit enfin par un GESTE — `CRM-077`**
  (`webapp/src/app/AdministrationArborescence.tsx`, `docs/SPEC-corbeille.md` §4 bis). L'écran de
  corbeille et son énumération existaient ; **aucun écran ne permettait d'y mettre quoi que ce
  soit**, et seul le jeu de démonstration pouvait la remplir.
  - **« Mettre à la corbeille » sur un track et sur un channel**, depuis « Réglages ▸ Arborescence »,
    à côté d'« Archiver » — et **distincte** d'elle : les deux états sont indépendants, un objet
    archivé se retire et **reste archivé** quand on le restaure.
  - **La confirmation dit ce qui devient inaccessible** avec l'objet retiré, en réutilisant
    l'énumération livrée précédemment — c'est l'appelant qui lui manquait. Le décompte a quatre
    états distincts, dont « n'a pas pu être mesuré », et **aucun n'empêche de confirmer** : une
    énumération informe, elle n'autorise pas.
  - **L'administration montrait ce qu'elle allait permettre de retirer.** MESURÉ avant d'y toucher :
    ses deux lectures rendaient le track et le channel déjà en corbeille du jeu de démonstration, la
    livraison précédente n'ayant filtré que la barre latérale, l'adresse d'un track et la barre
    d'onglets. Le filtre est ajouté, **séparé** de celui de l'archivage — la case « Afficher les
    archivés » ne ramène jamais un objet retiré.
  - **Rien n'est deviné du droit d'écrire** : la commande est offerte à tout le monde, l'écriture
    part, et le refus vient du serveur. MESURÉ avec les jetons réels : un membre non administrateur
    reçoit une réponse **sans effet**, jamais une erreur, et l'écran le nomme au lieu d'annoncer un
    retrait qui n'a pas eu lieu.
  - **L'audit reste écrit par la base** : la demande ne porte que la date de retrait, et une demande
    qui prétendrait désigner l'auteur est refusée en entier.
  - **Le manuel gagne le chapitre de la corbeille**, qui manquait depuis la livraison de l'écran, et
    celui de l'arborescence décrit le nouveau geste et ce qui le distingue de l'archivage.

#### Documentation

- **`docs/CloudWorker.md` : la campagne de preuves quitte l'ouverture de session** (décision 420).
  Le §2.3 ordonnait « la pile debout, tu DOIS exécuter les vraies preuves applicables » — huit
  commandes plus tous les `verify-*.sh` — **avant** les chapitres qui disent quoi faire et comment
  choisir l'unité. Sur une tâche horaire, quarante à soixante-dix minutes étaient dépensées à
  mesurer un dépôt que la session n'avait pas encore modifié.
- **La séquence est désormais écrite en une ligne au §0** : Git → pile → choisir l'unité → spéc
  complète committée → coder → committer et pousser **au fil de l'eau, sans attendre d'avoir
  prouvé** → prouver son unité → campagne complète en fin de session → boucle de correction.
- **Un §3.2 neuf porte l'ordre de travail**, avec l'exception qui manquait : on ne réécrit **pas** la
  spécification d'une unité `[~]` dont la spéc existe déjà et couvre le reste à livrer — on code.
- **Le §4.3 porte une boucle de correction explicite** : corriger la cause, pousser la correction
  immédiatement, rejouer la preuve concernée seule, la campagne une dernière fois seulement. Sortie
  de boucle sans mensonge, et budget explicite si le temps manque.
- **Le §2.4 devient un diagnostic** : la ligne de base ne s'établit que lorsqu'une preuve rougit, et
  sur cette preuve seule.
- **Rien n'est relâché** : aucune preuve supprimée, aucune Definition of Done allégée. Ce qui change
  est **quand** la campagne s'exécute, pas **si**.

#### Documentation

- **Le registre des contradictions est vide** (décisions 408 à 419). Les dix-neuf dernières entrées
  ouvertes sont arbitrées, sur instruction du responsable de trancher automatiquement tout ce qui
  restait en suspens, et retirées vers l'index — qui passe de **cent à cent dix-neuf**. Le document
  tombe de **1 091 à 194 lignes**. Toute la dette restante est une dette de **mise en œuvre**,
  suivie dans `docs/ARBITRAGES.md` §1 et dans le backlog.
- **Douze décisions pour dix-neuf entrées**, parce que plusieurs partageaient un mode de défaillance
  unique. Les quatre règles générales qui en sortent valent au-delà de leurs entrées :
  - **une dégradation n'emploie jamais une valeur que le produit peut livrer un jour** (408) — deux
    contrôles de non-complaisance étaient devenus des décors, l'un parce que `retirerEspaces` **est**
    `trim()` depuis la décision 374, l'autre parce que `mail_received` est un type légitime depuis
    la messagerie ;
  - **un harnais rejoue le préfixe complet des migrations, jamais un fichier isolé** (409) —
    `verify-tracks.sh` rouvrait `tracks.deleted_by` à l'écriture du client en restaurant par `0003`,
    et laissait la base durablement dégradée pour toutes les preuves suivantes ;
  - **une preuve décrit un état, jamais un historique** (411) — S3 lisait le journal du conteneur
    depuis son démarrage, et une seule ligne `WARNING` volontairement provoquée par une autre preuve
    le rendait rouge à vie ;
  - **un chiffre publié est vérifié par un harnais ou daté comme un état passé** (413) — cinq
    occurrences du même mécanisme, dont deux comptes contradictoires du registre sur lui-même.
- **Les harnais ne se chaînent pas** (410) : chacun restaure à l'entrée, purge même après échec, et
  cible sa propre trace par identifiant. La section d'aller-retour du seed devient convergente **dès
  le premier rejeu**, plutôt que d'affaiblir la promesse du §9.8.
- **Le seed converge ou se tait** (415) : il ne peut plus annoncer « retiré par un TIERS » sur une
  base où il n'a rien retiré.
- **Deux entrées sont fermées sans code** : INC-110, dont le symptôme n'est plus observable — on
  instrumente et on ferme, plutôt que de laisser ouvert un fait qu'aucun travail ne peut faire
  avancer —, et INC-111, dont la vérification portera désormais sur le fond de la consigne et non
  sur le rang d'un appel d'outil.

#### Documentation

- **`docs/INCONSISTENCY_REPORT.md` change de règle de retrait, et cinquante-deux entrées en
  sortent** (décision 407). Une entrée est désormais retirée dès que son arbitrage est consigné
  dans `docs/JOURNAL.md`, que sa mise en œuvre soit ou non déjà livrée et prouvée — le travail
  restant dû reste suivi par `docs/ARBITRAGES.md` et par `docs/BACKLOG.md`. L'agent tente en outre
  de résoudre une incohérence par sa propre décision avant d'ouvrir une entrée, qui n'est réservée
  qu'aux choix où l'arbitrage du responsable est strictement nécessaire. Cinquante-deux des
  soixante-huit entrées alors en texte complet avaient déjà reçu un arbitrage et rejoignent
  l'index ; dix-neuf restent ouvertes, trois de plus consignées entre-temps par une session
  concurrente (INC-117 à INC-119).

#### Ajouté

- **La corbeille énumère ce qu'un geste rendrait inaccessible — `CRM-077`**
  (`webapp/src/lib/corbeille.ts`, `docs/SPEC-corbeille.md` §3.5). Mettre un parent à la corbeille ne
  descend pas sur ses enfants ; c'est l'**énumération** qui remplace cette descente, et elle manquait.
  - **Trois règles de comptage, et chacune répond à une question précise.** Un enfant **déjà** en
    corbeille n'est pas compté : il ne *devient* pas inaccessible, il l'est, et il porte sa propre
    entrée où il se restaure séparément. Un enfant **archivé** est compté, lui : l'archivage est
    réversible, si bien que le retour attendu d'un objet archivé est exactement ce que la mise à la
    corbeille de son parent immobilise. Les affaires d'un channel lui-même en corbeille ne comptent
    pas pour le track : elles sont retenues un cran plus bas.
  - **Le compte est celui de l'appelant**, les deux lectures passant par les politiques existantes :
    sur le même track, l'administratrice lit trois channels et sept affaires, la lectrice un et
    deux. Aucune politique n'est ouverte ni élargie ici.
  - **Une affaire de démonstration sous l'enfant vivant** (`docs/SPEC-seed.md` §10.4 bis), annoncée
    par la livraison précédente : elle donne son compte non nul à l'énumération et devient le seul
    cas du jeu où la garde de restauration se déclenche par le **second** niveau d'ascendance — un
    channel vivant dont le track est en corbeille.
  - **Deux grandeurs de l'inventaire du manuel étaient devenues fausses** en même temps que la
    corbeille arrivait aux tracks et aux channels : « tracks actifs » et « channels actifs » y
    comptaient les objets retirés. Leurs mesures excluent désormais la corbeille, et deux grandeurs
    nouvelles la montrent séparément.

- **Le seed démontre enfin la corbeille — `CRM-077`** (`docs/SPEC-seed.md` §10). Les migrations
  `0037` et `0038` avaient livré la corbeille et sa garde de restauration, et **aucune donnée ne les
  exerçait** : la corbeille du seed ne contenait qu'une card, si bien que le refus de restaurer un
  enfant sous parent en corbeille n'avait aucun cas de démonstration.
  - **Trois objets, chacun démontrant ce que les autres ne démontrent pas** : le track
    `legacy-2023` **en corbeille**, seul cas dont la restauration RÉUSSIT — son unique ascendant est
    le workspace ; le channel `annexes-2023` **en corbeille sous lui**, dont la restauration est
    refusée par `parent_en_corbeille` ; et le channel `dossiers-2023` **actif sous lui**, qui ne
    porte **aucun `deleted_at`** et devient injoignable du seul fait que son track ne se résout
    plus. Sans ce dernier, « enfant d'un parent en corbeille » passerait pour un état unique.
  - **La corbeille est posée par un GESTE, jamais déclarée dans une charge de création.** La clé de
    service ne porte aucune revendication `sub` : un objet né avec `deleted_at` renseigné par elle
    porterait un `deleted_by` **nul**, que le trigger figerait ensuite. Les trois objets naissent
    donc actifs, puis sont mis en corbeille avec le **jeton réel de l'administratrice** — le patron
    déjà employé pour le commentaire retiré par la modération. Le seed vérifie l'auteur relevé et
    échoue en le disant sinon.
  - **Le rejeu du seed reste convergent**, et c'est ce qui dicte la règle précédente : une charge
    qui enverrait `deleted_at: null` demanderait à chaque passage la restauration d'un objet dont le
    parent est en corbeille — restauration que la base refuse, et le seed échouerait au second
    passage.
  - **Comptes du seed révisés dans le même changement, aucun contourné** : quatre tracks deviennent
    cinq, six channels deviennent huit. Chaque preuve révisée porte son motif, et affirme désormais
    « dont un archivé **et un en corbeille** » là où elle affirmait « dont un archivé ».

- **La corbeille retire les objets des listes, et l'enfant d'un parent en corbeille devient
  inaccessible — `CRM-077`** (`docs/SPEC-corbeille.md` §3.1, §3.3 et §4). Les migrations `0037` et
  `0038` avaient posé le modèle et sa garde ; les écrans, eux, montraient encore un track ou un
  channel mis à la corbeille.
  - **Un filtre SÉPARÉ de l'archivage**, sur les trois lectures de listes — la barre latérale des
    tracks, la résolution d'un track par son adresse, et la barre d'onglets des channels. Séparé, et
    non fondu dans le filtre existant : archiver conserve un dossier clos, mettre à la corbeille
    retire une erreur, et un track archivé PUIS mis à la corbeille ne doit pas réapparaître le jour
    où on le désarchive.
  - **L'adresse directe ne contourne plus rien.** Sans le filtre sur la résolution par slug, un
    track en corbeille serait resté ouvrable en saisissant son URL, avec ses onglets et son board :
    le produit aurait dit « retiré » et montré le contraire. Le track rendu `null`, la page affiche
    son état d'absence, comme pour un slug inconnu.
  - **L'enfant n'est pas horodaté, il est rendu inaccessible.** Un channel dont le track est en
    corbeille ne porte aucun `deleted_at` : il devient injoignable parce que son track ne se résout
    plus. C'est la règle du §3.3, et non un oubli — descendre l'horodatage aurait rendu la
    restauration ambiguë, plus rien ne distinguant les enfants emportés par leur parent de ceux déjà
    en corbeille avant lui.
  - **La corbeille reste LISIBLE**, et c'est ce qui rendra l'écran de corbeille possible : le
    retrait se joue à la lecture de liste, jamais par une politique qui masquerait les lignes.

- **L'éditeur administrateur de workflows, sixième tranche : la prévisualisation des effets —
  `CRM-076`** (`docs/SPEC-workflow-engine.md` §7 bis.13). Le **dernier** manque de comportement de
  l'unité est levé : avant d'ajouter une exigence, l'administrateur voit ce qu'elle fera aux
  affaires déjà en cours.
  - **DEUX nombres, et ils ne se déduisent pas l'un de l'autre** : les affaires **déjà** à l'étape —
    jamais chassées, leur fiche signalera le manque — et celles qui **ne pourront plus y entrer**.
    MESURÉ sur le seed pour `date-signature-prevue` : `Prospection` rend 4 et 0, `Signature` rend
    l'inverse 0 et 1, `Perdu` rend 1 et 8. Un écran à un seul nombre aurait annoncé « aucun effet »
    sur deux étapes du workflow par défaut.
  - **Le compte est fait par la BASE, et c'est une décision motivée** : « vide » est
    `app.valeur_de_champ_est_vide` — vingt-quatre points de code d'espaces (`CRM-036`) — et le
    réécrire en TypeScript aurait dupliqué la définition que `move_card` possède ; compter côté
    navigateur aurait exigé une lecture non bornée des affaires et de leurs valeurs ; et la fonction
    est **`security invoker`**, si bien que le nombre annoncé est borné par la RLS de son lecteur.
  - **Seul le geste qui contraint demande une confirmation.** « Exigé » ouvre une confirmation
    portant les deux nombres et n'écrit **rien** avant acceptation ; « Par défaut », « Masqué » et
    « Affiché » restent immédiats. Le formulaire d'exigence d'une transition affiche son compte sous
    le choix du champ, sans confirmation supplémentaire.
  - **Un échec de mesure ne bloque pas le geste**, et l'écran le dit : le compte est une aide à la
    décision, la garde reste `move_card`.
  - **Migration `0036`** : `public.previsualiser_exigence(uuid, uuid, uuid)`, en lecture seule,
    sans aucun changement de schéma. Refuse un appel sans cible ou à deux cibles
    (`previsualisation_cible`) ; rend `0, 0` sur un champ archivé ou une cible inconnue.
  - **Un défaut trouvé et corrigé par les preuves** : l'effet du formulaire d'exigence dépendait
    d'une callback recréée à chaque rendu, ce qui provoquait une boucle d'appels sans fin. Corrigé,
    et fixé par une preuve unitaire qui compte les appels.
  - **Preuves** : 10 assertions pgTAP dont la **parenté avec `move_card`** — une affaire comptée
    « à l'entrée » se voit réellement refuser son déplacement —, unitaires sur l'appel et la
    composition des messages, E2E sur la vraie base des deux gestes avec l'**absence** de ligne
    comme preuve du renoncement, captures aux quatre paliers produites et observées.
  - **Deux preuves antérieures révisées, non supprimées** : les deux scénarios qui réglaient une
    case sur « Exigé » et attendaient une écriture immédiate passent désormais par la confirmation ;
    le motif est écrit dans les fichiers. La règle prouvée est inchangée.

- **L'éditeur administrateur de workflows, cinquième tranche : les exigences de transition —
  `CRM-076`** (`docs/SPEC-workflow-engine.md` §7 bis.12). Le premier des deux manques nommés au
  §7 bis.11.7 est levé : les **champs exigés pour franchir une transition**, livrés en base par
  `CRM-018` et restés sans écran depuis, se règlent dans un cinquième bloc sous la grille.
  - **Le bloc rend les exigences EFFECTIVES, pas la table.** La sixième garde de `move_card` exige
    l'union des champs `required` par règle à l'étape d'arrivée et des champs liés à la transition,
    restreinte aux champs non archivés. Un écran qui n'aurait montré que la table de liaison aurait
    écrit « aucune exigence » là où l'étape d'arrivée en impose déjà. Chaque ligne porte son
    origine — règle, transition, ou les deux.
  - **Une exigence héritée d'une règle n'offre aucun retrait ici**, et le bloc renvoie à la grille :
    deux écrans qui écriraient la même ligne se contrediraient.
  - **L'écriture N'EST PAS un `upsert`, à l'inverse de la tranche précédente, et c'est mesuré** :
    la migration de `CRM-018` n'accorde que `insert` et `delete` — sa spécification §2 pose
    qu'aucune valeur n'est mutable —, si bien qu'un `POST` avec `resolution=merge-duplicates` rend
    **`403`** / `42501` et un `PATCH` aussi. Le `POST` est donc simple, et son `23505` devient un
    refus métier lisible — « déjà exigé » — au lieu d'un repli générique.
  - **Les champs archivés sont écartés des choix**, la base acceptant pourtant la liaison (`201`)
    alors que `move_card` la filtre : une liaison existante vers un champ archivé est **nommée sans
    effet** et n'est pas supprimée.
  - **La lecture est filtrée par jointure interne** `workflow_transitions!inner` : la table de
    liaison ne dénormalise aucun `workflow_id`, et une lecture sans filtre rendrait les exigences
    d'un autre workflow.
  - **Aucune migration** : `workflow_transition_required_fields`, ses triggers et ses politiques
    datent de `CRM-018`.
  - **Preuves** : unitaires sur la couche de données et sur l'écran, **E2E sur la vraie base** — les
    deux gestes à la souris et au clavier confirmés en base après coup, le retrait vérifié par
    l'**absence** de ligne, l'exigence héritée affichée sans commande de retrait, le refus réel
    `23505` consommé —, captures aux quatre paliers et formulaire ouvert, produites et observées.
  - **INC-108 relevée, non corrigée** : trois documents comptent « dix-sept règles » là où le seed
    en pose quinze par workflow. Arbitrage demandé.

- **L'éditeur administrateur de workflows, quatrième tranche : la grille champ × étape —
  `CRM-076`** (`docs/SPEC-workflow-engine.md` §7 bis.11). La seconde moitié du deuxième manque
  nommé au §7 bis.10.7 est levée : la **visibilité de chaque champ à chaque étape** se règle depuis
  `/reglages/workflows`, dans un quatrième bloc sous les champs, et « en un seul écran » comme
  `docs/SPEC-form-composer.md` §5 l'exigeait.
  - **Un vrai tableau** — une ligne par champ actif, une colonne par étape, une liste déroulante
    par case dont le libellé accessible nomme le champ **et** l'étape. Il défile dans son propre
    conteneur ; la page ne défile jamais horizontalement.
  - **Quatre états par case, pas trois** : `Par défaut`, `Masqué`, `Affiché`, `Exigé`. L'absence de
    règle vaut `visible` (§3.1 du composeur), mais une règle `visible` explicite existe aussi — le
    seed en pose deux —, et replier l'une sur l'autre les aurait supprimées au premier réglage
    voisin. L'écran écrit sous le tableau que les deux produisent le même formulaire.
  - **Le réglage est un `upsert`, et c'est mesuré** : `POST` d'un couple absent rend `201`, le même
    `POST` avec `resolution=merge-duplicates` rend `200` sur un couple existant, et **sans** cette
    résolution il rend `409` / `23505`. Un écran qui choisirait entre insertion et modification
    d'après ce qu'il a lu prendrait ce refus dès qu'un autre administrateur a réglé la même case
    entre-temps. Le retour au défaut, lui, **supprime** la règle : c'est le seul `DELETE` de cet
    éditeur de formulaire, et la décision 96 l'autorise là où un champ ne se supprime pas.
  - **Les champs archivés sont écartés de la grille**, et une phrase le dit : ils ne figurent dans
    aucun formulaire, leurs règles sont conservées et redeviennent effectives à leur restauration.
  - **Aucune migration** : `form_field_rules` et ses politiques datent de `CRM-035`.
  - **Preuves** : 16 unitaires sur la couche de données, 13 sur l'écran, **9 scénarios E2E** sur la
    vraie base — les deux gestes à la souris et au clavier confirmés en base après coup, le retour
    au défaut vérifié par l'**absence** de ligne, le compte des quinze règles seedées retrouvé
    après la campagne, et les captures aux quatre paliers observées.

- **L'éditeur administrateur de workflows, troisième tranche : les champs du formulaire —
  `CRM-076`** (`docs/SPEC-workflow-engine.md` §7 bis.10). La moitié du deuxième manque nommé au
  §7 bis.7 est levée : les **questions** posées sur chaque affaire s'éditent depuis
  `/reglages/workflows`, dans un troisième bloc sous les transitions.
  - **Cinq gestes contre la vraie base** : déclarer un champ — clé, libellé, type, aide, options —,
    modifier son libellé, son aide et ses options, le réordonner, l'archiver après confirmation et
    le restaurer. Les champs archivés **restent dans la liste**, nommés comme tels.
  - **Aucune suppression n'est offerte, et c'est mesuré** : `DELETE /form_fields` rend `403` /
    `42501` même à l'administratrice — aucun privilège `DELETE` n'est accordé (`docs/SPEC-form-composer.md`
    §2.7). L'archivage est le seul retrait du produit, et il conserve les réponses déjà saisies.
  - **La clé et le type ne se modifient pas depuis l'écran**, alors que la base l'accepterait — les
    deux mesures sont écrites au §7 bis.10.3. Changer le type d'un champ rempli laisse en base des
    valeurs que le produit refuse ensuite de réécrire (`P0001`, « attend un nombre, reçu string »),
    la validation ne revisitant aucune ligne existante : la conversion est un plan de remappage,
    c'est-à-dire `CRM-078`. La clé, elle, est citée par les exports et les messages d'erreur de
    `move_card`. L'écran affiche les deux en phrase, avec leur motif, plutôt qu'en champ grisé.
  - **Le premier contrôle d'écran qui ne soit pas un raccourci** : la base accepte un `select`
    portant deux choix de **même clé** — mesuré, `201` —, un `CHECK` ne pouvant pas déplier un
    tableau `jsonb`. L'unicité des clés de choix et la forme `{key, label}` sont donc tenues par
    l'éditeur seul, et par ses preuves.
  - **Aucune migration** : `form_fields` et ses politiques datent de `CRM-035`.
  - **Preuves** : 24 unitaires sur la couche de données, 16 sur l'écran, **9 scénarios E2E** sur la
    vraie base — cinq gestes à la souris confirmés en base après chaque geste, refus réel d'une clé
    déjà prise, parcours au clavier seul, quatre paliers et captures observées. `docs/manual.md`
    chapitre 5 bis.4 et `docs/DESIGN_SYSTEM.md` §5.15 complétés dans le même changement.

- **L'éditeur administrateur de workflows, deuxième tranche : les transitions — `CRM-076`**
  (`docs/SPEC-workflow-engine.md` §7 bis.9). Le premier des quatre manques nommés au §7 bis.7 est
  levé : les **arêtes** du graphe s'éditent depuis `/reglages/workflows`, sous la liste des étapes.
  - **Le graphe est rendu groupé par étape de départ**, dans l'ordre des étapes et non celui des
    identifiants — `workflow_transitions` ne porte pas la position des étapes, donc l'ordre
    lisible est composé par l'écran depuis les étapes déjà lues. Une étape sans sortie garde son
    groupe et l'annonce : « Aucune sortie : les cards s'y arrêtent. »
  - **Trois gestes contre la vraie base** : déclarer une arête (les arrivées déjà déclarées et
    l'étape de départ elle-même ne sont pas offertes — une aide d'interface, pas une garde),
    modifier son libellé et son motif exigé, la retirer après confirmation. Un libellé vidé
    redevient `null`, ce qui fait afficher le libellé de l'étape d'arrivée dans le menu d'une
    affaire.
  - **Le `23503` change de sens et le code le dit** : rien ne retient une arête — aucune colonne
    de `cards` ne désigne une transition —, donc il ne peut plus vouloir dire « occupée » comme
    sur une étape. `classerRefusTransition` n'a volontairement pas de paramètre `geste`.
  - **Aucune migration** : `workflow_transitions` existe depuis `CRM-031` avec ses contraintes et
    ses politiques. Ce qui manquait était l'écran.
  - Preuves : 22 unitaires ajoutées sur la couche de données, 18 sur l'écran monté, 8 scénarios
    E2E sur pile réelle — souris, clavier seul, quatre paliers, captures observées — dont le refus
    d'unicité obtenu par une **course réelle** (un second administrateur déclare l'arête par la clé
    de service pendant que le formulaire est ouvert). Reste dû sous `CRM-076` : champs de
    formulaire, règles, prévisualisation des effets.
  - Documentation : `docs/manual.md` gagne son **chapitre 5 bis**, absent jusqu'ici alors que la
    première tranche avait déjà livré l'écran ; `docs/DESIGN_SYSTEM.md` §5.15 pose les règles
    visuelles d'un graphe rendu en listes groupées.

- **L'éditeur administrateur de workflows, première tranche — `CRM-076`**
  (`docs/SPEC-workflow-engine.md` §7 bis). La règle portée depuis `CRM-000` — « l'éditeur de
  workflow est réservé aux administrateurs » — cesse d'être un énoncé d'intention : la route
  `/reglages/workflows`, atteinte depuis l'index des réglages, compose un workflow existant.
  - **Six gestes contre la vraie base** : ajouter une étape depuis le catalogue actif (lu à
    l'ouverture du sélecteur, filtré des nœuds déjà employés), monter/descendre par une seule
    écriture de position, surcharger libellé, probabilité et seuil de relance, retirer une
    surcharge en renvoyant `null` (`0` reste une valeur, §2.5), désigner l'étape initiale en
    éteignant avant d'allumer (§3.5), retirer une étape après confirmation — le refus d'une
    étape occupée venant du `on delete restrict`, traduit et nommé.
  - **Aucun droit calculé côté client** : l'écran envoie, la base tranche, le refus est traduit.
  - Preuves : 28 unitaires sur la couche de données, 22 sur l'écran monté, 8 scénarios E2E sur
    pile réelle — souris, clavier seul, refus réel 409, quatre paliers, captures observées.
    `test:sql` rejoué après la campagne : aucun résidu. Reste dû sous `CRM-076` : transitions,
    champs, règles, prévisualisation (§7 bis.7).

- **Le détecteur de textes en dur lit la grammaire, plus le texte — INC-070 close**
  (décisions 296 et 381). `webapp/src/i18n/i18n.test.ts` parse chaque composant avec l'analyseur
  TypeScript qui compile déjà le projet : un texte visible est un nœud `JsxText`, une chaîne
  rendue comme enfant de JSX ou la valeur d'un attribut visible — les deux dernières formes
  échappaient à l'ancienne expression régulière, qui comptait en revanche la queue d'un ternaire
  pour un texte. Une fixture éprouve le détecteur **dans les deux sens**, et plus aucune forme
  d'écriture du dépôt n'est imposée par l'outil : les trois contournements documentés
  (`RouteTrack`, `PanneauTimeline`, `AdministrationArborescence`) sont levés.

- **La routine horaire est réorientée : le produit d'abord** (décision 382, instruction du
  responsable). `docs/CloudWorker.md` §4 : le registre d'incohérences n'est plus une file de
  travail — l'unité d'une session vient du backlog dans l'ordre du plan, toute session avec du
  comportement à livrer doit pousser du code, et la documentation redevient proportionnée.

- **La modération d'un commentaire a enfin un geste dans le produit — INC-072 close**
  (conception : décision 376 ; règle serveur livrée le même jour par la décision 374). La règle
  existait, prouvée en pgTAP, et **personne ne pouvait s'en servir** : `PanneauTimeline.tsx`
  calculait `actionsOffertes = estAuteur && !supprime`, et la webapp n'avait aucune notion du rôle
  de workspace de l'utilisateur courant. C'est la forme d'INC-085 — *un droit qui n'a pas de chemin
  n'est pas un droit*.
  - **Le rôle courant est lu côté client**, dans `workspace_members` filtré sur
    `(workspace_id, user_id)` — nouveau module `webapp/src/lib/roles.ts`. Ce n'est **pas** une
    autorisation (`CLAUDE.md` §10) : la politique `card_comments_moderation` tient la règle, et le
    doute — rôle en chargement, illisible, inconnu de la contrainte — ne vaut jamais permission.
  - **Une seule action sur le commentaire d'un tiers : *Supprimer*.** Jamais *Modifier*, et pas
    même désactivé — un contrôle grisé annonce un droit temporairement indisponible, quand
    celui-ci ne le sera jamais. La forme porte ainsi la borne du trigger au lieu de la contredire.
  - **Elle n'est offerte qu'à qui peut aboutir.** MESURÉ : un non-administrateur qui tenterait le
    geste reçoit `200` et **zéro ligne**, soit un bouton qui ne dit rien et ne fait rien. Offrir
    *Supprimer* à tous en laissant le `USING` filtrer aurait été plus court, et c'est ce que le
    §5.10 du design system refuse déjà à propos de la pierre tombale.
  - **Une confirmation distincte de celle de l'auteur** : elle nomme que le commentaire appartient
    à quelqu'un d'autre, et que **le retrait sera enregistré sous votre nom**.
  - **La pierre tombale dit si un tiers est intervenu** — « Commentaire retiré par la modération »
    au lieu de « Commentaire supprimé ». La distinction vient de la donnée : `deleted_by` non nul
    **et différent** d'`author_id`. Une colonne d'audit que rien ne lit n'audite rien. Le **nom** du
    modérateur reste hors de l'écran : dire *qu'un tiers* a retiré un propos et dire *qui* l'a
    retiré ne sont pas la même divulgation, et aucun document ne porte la seconde.
  - **Deux `P0001` disaient deux choses opposées, et le classificateur n'en voyait qu'une.**
    `comment_moderation_limitee` était rendu comme `comment_deleted` : un administrateur bloqué
    lisait « ce commentaire a été supprimé » alors que le commentaire était vivant et que c'était
    son geste qui était borné. Les deux natures sont désormais distinguées par le symbole levé,
    jamais par une phrase humaine.
  - **Le seed retire `…0d4` avec le jeton RÉEL de l'administratrice**, et non plus par la clé de
    service dont `auth.uid()` est nul : `deleted_by` restait alors nul, et la pierre tombale ne
    démontrait que la destruction du corps. Le propos, « Note interne publiée par erreur sur la
    mauvaise affaire » écrit par Driss Lemoine, est le cas de modération exact du §13.6.
  - **Deux défauts réels trouvés en exécutant les preuves, pas à la lecture.** Le prédicat de
    modération, écrit `!== null`, lisait une colonne **absente** comme un retrait par un tiers :
    une pierre tombale supprimée par son propre auteur s'annonçait « retirée par la modération » sur
    une réponse substituée qui ne portait pas encore `deleted_by`. Une réponse dégradée ne doit
    accuser personne. Et une preuve d'interface attendait indéfiniment un texte que la confirmation
    venait de remplacer — la confirmation **prend la place** du corps.
  - **`scripts/verify-commentaires.sh` était ROUGE depuis la migration `0035`, et personne ne
    l'avait vu.** Trois gardes figées ont joué et sont **révisées, aucune retirée** : l'inventaire
    des politiques ignorait `card_comments_moderation` ; le compte d'assertions restait à 84 quand la
    suite en portait 96 ; et la restauration rejouait `0015` puis `0021` **sans `0035`**, donc
    réinstallait une version antérieure du trigger et laissait la suite `0017` rouge — le harnais
    accusait le produit d'un défaut qu'il venait lui-même d'introduire. Deux dégradations
    volontaires s'ajoutent, dont le retrait de la seule politique de modération, que la migration
    `0035` annonçait comme mesurable. Bilan : **78 contrôles, aucune anomalie.**
  - **Les types versionnés sont régénérés, et `npm run types:check` redevient vert.** La migration
    `0035` avait créé `card_comments.deleted_by` sans eux, et le compilateur refusait la colonne :
    l'unité ne pouvait pas être livrée sans régénérer. La régénération importe trois écarts
    **étrangers** — `mail_messages.filed_at`, la colonne `attempts` du retour de `reserver_envois`,
    et deux fonctions du rangement réservées au worker —, tous nommés, aucun ne changeant un
    comportement. L'assertion figée du catalogue de fonctions a joué et est révisée.
- **La règle la plus visible de la modération est enfin OBSERVÉE, et pas seulement éprouvée**
  (décision 379, `CLAUDE.md` §16). *Une seule action sur le commentaire d'un tiers* était tenue par
  deux assertions — `actions-moderation` à 1, `Modifier` à 0 — et **ne figurait sur aucune capture** :
  la seule qui aurait pu la montrer est prise **après** le clic, quand la confirmation a déjà pris la
  place du corps. Une forme qu'aucune capture ne montre n'est pas vérifiée visuellement, elle est
  seulement affirmée. Nouvelle capture `moderation-actions-1440.jpg`, prise avant le clic, et portée
  à l'inventaire de `scripts/verify-commentaires.sh`.
  - **Deux défauts de la capture elle-même, trouvés en la REGARDANT.** La première version ne
    montrait **rien** : les actions sont rendues `opacity-0` et révélées par `group-hover` ou
    `group-focus-within` (§5.10), si bien que la capture fixait une rangée vide et prouvait le
    contraire de ce qu'elle prétendait. La seconde, prise après survol, montrait un « Supprimer »
    **à demi transparent** : pour Playwright, un élément `opacity-0` qui occupe une surface **est**
    visible, et `toBeVisible()` passait donc pendant le fondu. Le scénario attend désormais que
    l'opacité **réellement calculée** atteigne `1` — une observation de l'état de l'écran, non une
    temporisation arbitraire (`CLAUDE.md` §18).
- **INC-101 relevée, mesurée et NON corrigée** : les cinq compteurs globaux de
  `scripts/verify-harness.sh` sont périmés — 33 fichiers / 1971 assertions contre 31 / 1921, 507
  scénarios d'API contre 504, 185 d'interface contre 182, 42 de messagerie contre 41. **Deux
  assertions et trois scénarios d'interface seulement** viennent de cette session ; les compteurs
  d'API et de messagerie étaient déjà faux sur la ligne de base. Le harnais appartient à `CRM-008`,
  et réviser ses totaux ici reviendrait à adopter les nombres de quatre autres unités sans rejouer
  leurs preuves.
- **INC-100 relevée, mesurée et NON corrigée** : la liste « Ce que le fil ne fait pas encore » du
  §4.10 de `docs/manual.md` affirme deux choses que le produit **et le manuel lui-même** démentent —
  « aucun nom d'auteur n'est affiché », faux depuis `CRM-022`, et « le motif d'un déplacement n'est
  conservé nulle part », faux depuis la migration `0035`. Les deux lignes appartiennent à `CRM-022`
  et à `CRM-034` ; le chapitre a été mis à jour sur les seuls points de modération.
- **INC-099 constatée une seconde fois, dans un troisième harnais** : le résidu de
  `e2e/ui/administration-arborescence.spec.ts` a fait passer `test:sql` au rouge après `e2e:ui`, puis
  après `verify-harness.sh`. Le nettoyage manuel des quatre lignes suffit à rendre la suite verte.
  Tout comptage `test:sql` publié après un `e2e:ui` est donc faux tant que l'entrée vit. Le défaut
  appartient à `CRM-075` et reste intact. **Les deux constats ci-dessus sont soldés depuis, dans la
  même section : voir « Lot I+J » sous *Corrigé*.** Ils sont conservés tels quels parce qu'ils
  décrivent ce que la session du lot G a réellement mesuré et livré, et qu'une entrée de changelog
  n'est pas réécrite après coup ; le renvoi évite qu'ils se lisent comme l'état courant.

#### Corrigé

- **Lot I+J : les preuves d'arborescence rendent la table dans l'état où elles l'ont trouvée, et
  les cinq garde-fous globaux gardent de nouveau quelque chose** (ordre de reprise : décisions 377
  et 379 ; forme retenue : décision 380). Deux entrées, deux unités, un seul lot — celui que la
  décision 367 plaçait après le lot G.
  - **INC-099 close** (`CRM-075`). Les quatre scénarios de
    `e2e/ui/administration-arborescence.spec.ts` laissaient **deux tracks et deux channels**
    derrière eux à chaque exécution. Ils avaient pourtant un `finally` : il **archivait** au lieu de
    supprimer, au motif que « la suppression n'existe pas » — vrai du produit, sans effet sur ce
    qu'une preuve doit rendre. Une ligne archivée reste une ligne. Le `finally` **purge** désormais
    par slug, avec la clé de service, appliquant à la lettre la règle que la décision 362 avait
    rendue pour INC-091 sur `mail_messages`. Le nettoyage d'entrée est conservé : il protège du
    `23505` d'une exécution tuée avant son épilogue.
  - **La correction est CONTRE-ÉPROUVÉE, pas seulement affirmée.** Avant : `e2e:ui` puis
    `test:sql` rend `0004_tracks.test.sql` rouge sur deux assertions — `have: 6 want: 4`, puis
    `have: 3 want: 1`. Après, sur le même conteneur et sans qu'aucune assertion ne soit touchée :
    `test:sql` rend **33 fichiers, 1971 assertions, aucune anomalie**, y compris après les **trois**
    projets Playwright joués à la suite. `e2e:api`, que le résidu faisait tomber à **496 verts et
    11 rouges** lorsqu'il suivait `e2e:ui`, rend ses **507**.
  - **L'assertion n'est ni désarmée ni assouplie** : elle reste le détecteur, et c'est elle qui a
    prononcé la reproduction du défaut avant la correction.
  - **INC-101 close** (`CRM-008`). Les cinq compteurs figés de `scripts/verify-harness.sh` étaient
    périmés : `31 / 1921 / 504 / 182 / 41` contre **33 / 1971 / 507 / 185 / 42** mesurés. L'écart
    est attribué fichier par fichier plutôt que constaté en bloc — deux suites pgTAP ajoutées
    (`CRM-059`, `CRM-053`/`CRM-058`), quatre étendues (INC-085, lot G, `CRM-043`), trois scénarios
    d'interface par le geste de modération, un scénario de messagerie par `backfill.spec.ts`.
  - **Et une mesure que l'entrée n'avait pas faite : `SCENARIOS_API` n'a jamais été juste.** Les
    trois autres compteurs avaient dérivé, dépassés par des livraisons postérieures. Celui-ci non :
    depuis le commit qui a écrit `504`, **aucun scénario d'API n'a été ajouté ni retiré** — le seul
    fichier modifié depuis l'a été par le *renommage* d'un scénario. Le compte déclaré était déjà de
    507 à l'instant de l'écriture. Un compteur figé peut donc mentir sans qu'aucune livraison ne
    l'ait dépassé, ce qui élargit la leçon d'INC-080.

- **Lot G : le motif d'une transition est enfin conservé, « vide » s'entend des blancs Unicode, et
  la modération d'un commentaire devient possible et auditée** (arbitrage : décision 367 ; mise en
  œuvre : décision 374 ; migration `0035_commentaires_lot_g.sql`). Quatre entrées du registre
  fermées ou avancées en un seul geste, parce qu'elles touchent une seule table.
  - **INC-048 close.** `move_card` exigeait un motif, le contrôlait, et ne l'écrivait **nulle
    part** : un utilisateur qui motivait une affaire perdue voyait sa transition acceptée et sa
    raison disparaître. Le motif est désormais inséré dans `card_comments` **dans la transaction du
    déplacement** — soit les deux, soit ni l'un ni l'autre — et **dès qu'il est fourni**, non
    seulement lorsqu'il est exigé. Devenu un commentaire ordinaire, il en hérite les bornes : une
    vérification **n° 5 bis** rend `comment_too_long` au-delà de 10 000 caractères, plutôt que de
    laisser remonter une violation de contrainte illisible depuis un appel de fonction.
  - **INC-052 close, aux deux endroits à la fois.** La normalisation employait `btrim` à un
    argument, qui ne retire que l'espace `U+0020` : une **tabulation seule passait pour un motif**
    d'affaire perdue, et une valeur réduite à `"\t"` satisfaisait un champ `required`.
    `app.btrim_blancs(text)` porte désormais, **une seule fois**, la classe exacte de
    `String.prototype.trim()` — énumérée en points de code, jamais `\s` ni `[[:space:]]`, qui
    dépendent du `ctype` de l'instance. Conséquence la plus utile : le prédicat de l'interface cesse
    d'être une réimplémentation de `btrim` et redevient un appel à `trim()`. La convergence exigée
    par le §4.3 de `docs/SPEC-form-composer.md` tient **par construction**, et non plus par une
    recopie que la décision 165 avait dû corriger après un défaut mesuré.
  - **INC-071 close, sans une ligne de code.** L'énoncé de `CRM-043` promettait la rédaction à
    « tout membre pouvant **lire** la card », à côté d'une Definition of Done exigeant la preuve du
    **refus** opposé à un `viewer`. Le comportement livré était le bon depuis la migration 15 ;
    c'est l'énoncé qui est corrigé.
  - **INC-072 : la règle est livrée, le geste ne l'est pas encore.** La suppression d'un commentaire
    s'ouvre aux `admin` du workspace — la modification leur reste fermée, réécrire le propos d'autrui
    étant une falsification et non une modération. La borne est portée par le **trigger**, seul
    endroit qui voie `OLD`, `NEW` et `auth.uid()` ensemble : une politique RLS n'a pas d'`OLD`, et
    le privilège de colonne est attaché au rôle que l'auteur et le modérateur partagent. Le retrait
    est **audité** par `card_comments.deleted_by`. **L'écran n'offre encore aucun geste de
    modération** : `CRM-043` repasse `[~]` et l'entrée reste ouverte — un droit qui n'a pas de chemin
    n'est pas un droit (leçon d'INC-085).
  - Preuves rejouées sur pile complète : `test:sql` **33 fichiers / 1969 assertions**, `test:unit`
    **744**, `e2e:api` **507**, `e2e:ui` **182**, `e2e:mail` **42**, `pytest` **242**,
    `verify-manual.sh` **107 contrôles**, `typecheck` et `build`.
- **INC-099 relevée, mesurée et NON corrigée** : deux scénarios de `e2e/ui/administration-arborescence.spec.ts`
  créent un track et un channel, les archivent, et **ne les retirent jamais** — le nettoyage existe,
  mais à l'entrée du scénario et non dans un `finally`. Les quatre lignes résiduelles font rougir
  **neuf** assertions réparties sur trois harnais (`0004_tracks.test.sql`, `e2e:api` sur six
  scénarios de comptage, `verify-manual.sh` sur deux grandeurs de l'annexe A), de sorte que l'ordre
  d'exécution des suites décide de leur couleur. Même famille qu'INC-091, sur d'autres tables. Le
  défaut est étranger à l'unité de la session : il est consigné avec sa mesure, et le comportement
  est laissé inchangé.
- **INC-096 close, et le lot A soldé : les preuves de pile sont de nouveau exécutables**
  (décision 373). Deux faits, tous deux mesurés. Le responsable a transmis **hors dépôt** un jeton
  d'accès Docker Hub, qui est exactement l'action humaine que l'entrée attendait depuis le
  2026-08-12 ; le jeton n'entre ni dans le dépôt, ni dans un fichier d'exemple, ni dans un journal
  committé. Et le `429 Too Many Requests` avait une **seconde cause, jusque-là non identifiée** :
  `docker compose` tire les dix-huit images **en parallèle**, et c'est cette rafale qui atteint la
  limite. Le même tirage relancé **seul** réussit ; un tirage **séquentiel avec temporisation
  croissante** a rapatrié les dix-huit images sans un seul échec définitif. Une limite horaire
  épuisée ne se contournerait pas ainsi.
- **`CRM-059` revient à `[x]` : la preuve rétrogradée le 2026-08-12 est verte au rejeu**
  (décisions 369, 370). Le défaut annoncé — « le backfill descend tout l'historique dès la première
  relève » — **n'existait pas dans le produit** : il avait été mesuré sur une pile où `rest`,
  `mail-sync` et `webapp` étaient absents. Sur une pile complète (**17/17 `healthy`**, vérifiée
  AVANT la mesure et non après coup), `e2e/mail/backfill.spec.ts` passe, `e2e:mail` passe entière
  (**42**), `pytest` passe (**242**) et `scripts/verify-mail-resilience.sh` rend **56 contrôles sans
  anomalie**, mutations de non-complaisance comprises.
- **INC-091 close : deux preuves ne laissent plus de message dans une boîte réelle** (décision 371).
  `e2e/mail/resilience.spec.ts` et `e2e/mail/infrastructure.spec.ts` purgent désormais la **boîte**
  IMAP dans leur `finally`, et non plus seulement la table — un `DELETE` en base rend `204` sans
  rien effacer tant que le compte n'a pas été relevé, et le message restait alors dans la boîte de
  son destinataire, d'où la veille permanente de `CRM-059` le remontait en non classé. La fuite
  avait été **reproduite et chiffrée** avant correction : six messages pour deux exécutions de la
  suite, soit deux scénarios × deux passages pour chacun des deux fichiers.
- **`npm run test:sql` redevient intégralement vert** : **33 fichiers, 1944 assertions**, dont les
  22 de `0029_inbox_globale.test.sql`. L'assertion 9 — « un membre ordinaire ne voit AUCUN non
  classé » — **reste armée sur la table entière** : elle avait vu une fuite que rien d'autre ne
  voyait, et la désarmer aurait supprimé le détecteur au lieu de la cause.
- **Cinquième collision de numéro de décision corrigée** : deux entrées « 341 » coexistaient depuis
  le 2026-08-12. La moins citée est renumérotée en **368**, son unique renvoi mis à jour, aucune
  référence cassée. Contrairement aux précédentes, celle-ci ne vient pas d'une exécution concurrente
  mais d'une absence de relecture du compteur — le verrou du lot C ne l'aurait pas arrêtée.

#### Ajouté

- **`retirerDeLaBoite` dans `e2e/mail/protocoles.ts`** : purge IMAP d'une boîte réelle par sujet,
  écrite en `node:net` et **sans aucune bibliothèque** (décision 238). Elle balaie **tous** les
  dossiers de la boîte, et non le seul `INBOX` — entre le dépôt et la purge, la veille a pu ranger
  le message dans le dossier de sa card.

#### Documentation

- **INC-096 reçoit une mesure contraire, et reste pourtant ouverte** (décision 369) : le tirage
  d'images réussit sur l'exécution du 2026-08-14, alors qu'il rendait `429` le 2026-08-12. L'entrée
  n'est pas close parce que la limite de tirage **anonyme** de Docker Hub se recharge et dépend de
  l'adresse de sortie partagée : une exécution qui passe ne prouve rien pour la suivante.
- **INC-092 reste ouverte, et le lot B n'est pas soldé** : ce défaut est un **journal** et non une
  donnée — un `WARNING` légitime qu'aucune purge n'empêche —, et trois rejeux verts de la suite
  mesurent seulement que la course ne s'est pas produite.
- **Lot D soldé : quatre entrées closes, corrigées et non déclarées** (décision 367). Le registre
  passe de 62 à **58 entrées ouvertes**, puis à **57** avec la clôture d'INC-091.
- **INC-019 — le bandeau du `README.md` est réécrit depuis l'état réel du backlog**, et distingue
  désormais trois catégories que le lecteur confondait : livré **et vérifié** (`[x]`), écrit mais
  **insuffisamment vérifié** (`[~]`), pas commencé (`[ ]`). Il annonce aussi INC-096 en tête, parce
  qu'aucune preuve de pile n'est exécutable aujourd'hui. Règle posée : **ce bandeau se relit à
  chaque livraison, au même titre que ce fichier**.
- **INC-017 close** : la limite « `supabase_vault` et `pg_cron` non vérifiées » a bien disparu du
  §11, constaté et non supposé.
- **INC-008 close, et tranchée dans le sens des scripts** : `npm run stop`, `npm run db:migrate` et
  `npm run db:seed` **n'existeront pas**. Deux façades pour un même geste font diverger la
  documentation de l'une des deux ; le `package.json` reste borné à la chaîne Node. Les lignes « à
  venir » correspondantes sont retirées du `README.md` §5 et de `docs/DAT.md` §13.
- **INC-006 close** : la pile officielle épinglée est confirmée comme référence. La question de
  l'origine est d'ailleurs devenue sans objet — la pile a divergé de la distribution officielle par
  des décisions propres, dont le retrait de Supavisor.
- **`README.md` §11 corrigé sur deux points mesurés faux** : l'administration de l'arborescence a
  son écran depuis `CRM-075`, et la messagerie du produit n'est plus « rien ne la lit » mais
  « écrite, et aucune de ses unités intégralement prouvée ».

#### Documentation

- **Les 61 entrées ouvertes du registre reçoivent chacune une disposition** (décision 367),
  présentées au responsable en treize lots et arbitrées une par une. Le filtre qui avait écarté
  cinquante-six d'entre elles comme « déjà tranchées » était posé par l'agent, pas par lui : une
  entrée arbitrée mais non livrée **est** un bloqueur pour qui lit le registre.
- **Contrainte de tête, INC-096** : le registre d'images étant injoignable, aucune preuve de pile
  n'est exécutable. Seuls les lots prouvables **sans la pile** sont traités — rien ne sera déclaré
  livré sans sa preuve.
- **Aucune entrée n'est fermée par déclaration.** À chaque lot, l'issue qui aurait fait descendre le
  compteur sans rien réparer a été explicitement écartée : désarmer l'assertion qui a trouvé la
  fuite, clore les écarts documentaires sans les corriger, valider les quinze entrées de
  modélisation sur la seule matrice sans revérifier le code.
- **`docs/BACKLOG.md` porte le plan d'exécution** — quels lots sont faisables aujourd'hui, lesquels
  attendent la pile.

#### Supprimé

- **Le pooler de connexions Supavisor est retiré de la pile** (décision 366). Il était démarré,
  sondé et publié depuis `CRM-001` sans aucun consommateur : les quatre services qui parlent SQL
  ouvrent leur propre pool vers la base en direct, `mail-sync` passe par PostgREST, l'outillage SQL
  de l'hôte passe par `POSTGRES_DIRECT_PORT`, et la production ne lui publiait aucun port. Partent
  avec lui la base interne `_supabase`, le schéma `_supavisor`, `pooler.exs`, le mot de passe du
  rôle `pgbouncer` — le rôle appartient à l'image et y reste —, les deux ports publiés en
  développement et la sonde correspondante du harnais.
- **Six variables `POOLER_*` et `VAULT_ENC_KEY` quittent le contrat d'environnement.** Supavisor
  était l'unique consommateur de `VAULT_ENC_KEY` ; le contrat de déploiement et le README la
  décrivaient à tort comme la clé des secrets de messagerie, qui vivent en réalité dans le Vault de
  la base (INC-098). Le contrôle n° 1 de `scripts/verify-scripts.sh`, qui refuse toute variable du
  gabarit que rien n'interpole, imposait de lui-même ce retrait dans le même changement.

#### Modifié

- **`STACK_RLIMIT_NOFILE` passe de `100000` à `10000`.** La valeur haute était la demande de
  Supavisor ; Realtime en réclame 10 000. Un hôte dont la limite dure est plus basse continue d'être
  détecté à l'amorçage. Le changement n'élargit que l'ensemble des hôtes qui démarrent sans réglage.
- **`CRM-001` repasse à `[~]`.** Le retrait touche des scripts d'initialisation qui ne rejouent qu'à
  la création du cluster PostgreSQL ; tant que le démarrage à froid et `scripts/verify-stack.sh`
  n'ont pas été rejoués, la preuve de l'unité est périmée. Non rejoués le 2026-08-13 : le démon
  Docker n'était pas joignable depuis la session.

#### Documentation

- **Plus aucune décision n'est suspendue dans le registre** (décisions 362 à 365). Les six entrées
  ouvertes après le 2026-08-11 sont tranchées ; INC-096 n'appelait pas un choix mais une action hors
  dépôt. Les **61 entrées ouvertes attendent toutes une mise en œuvre et une preuve**, jamais un
  arbitrage.
- **INC-091 et INC-092 — chaque preuve purge par IMAP ce qu'elle dépose** dans une boîte seedée, dans
  son propre `finally`, qu'elle l'ait relevée ou non. **L'assertion 9 de `0029` reste armée sur la
  table entière** : elle a vu une fuite que rien d'autre ne voyait, et la désarmer serait corriger le
  défaut en supprimant son détecteur. Piège nommé pour la mise en œuvre : purger la **table** n'est
  pas purger la **boîte** — le `finally` actuel de `resilience.spec.ts` rend `204` en n'effaçant rien.
- **INC-094 — une élévation de privilège se justifie, elle ne s'énumère pas.** Toute migration portant
  `-- @migration-role:` cite son motif mesuré en en-tête, et le harnais contrôle cette justification
  au lieu d'énumérer les fichiers autorisés. La liste close avait rendu `verify-scripts.sh` rouge en
  permanence depuis `CRM-057` — un harnais durablement rouge cesse d'être lu.
- **INC-089 et INC-097 — la sérialisation devient une garde du dépôt.** Le crochet `pre-commit`
  refusera un numéro de décision déjà pris et une seconde exécution concurrente. Le compteur global
  est **conservé** : plus de trois cent soixante décisions sont citées par leur numéro, et un schéma
  mixte serait moins lisible que le défaut.
- **INC-095 — un contrat de déploiement se remplit par celui qui a décidé.** `CRM-053`, `CRM-056` et
  `CRM-059` écrivent les lignes de leurs propres migrations ; un contrôle refusera toute migration
  absente du contrat, posé **avec** le contenu et jamais avant.
- **`docs/BACKLOG.md` nomme les porteurs** de ces quatre arbitrages dans une section dédiée. Aucune
  unité n'est créée : le travail rejoint des unités existantes ou la méthode de travail.

#### Documentation

- **Le registre des contradictions ne conserve plus que ce qui est ouvert** (décision 361). Le texte
  intégral des **36 entrées closes** est retiré de `docs/INCONSISTENCY_REPORT.md` et remplacé par un
  index d'une ligne chacune — objet, date de clôture, unité qui l'a fermée, décision du journal.
  **5 028 → 2 959 lignes**, INC-097 et l'index d'état compris. Chaque retrait a été précédé de
  la vérification que la décision et la preuve existent ailleurs ; quatre entrées — INC-014, INC-075,
  INC-085, INC-093 — étaient closes **dans leur corps sans que leur titre le dise**, et un tri sur
  l'en-tête les aurait manquées.
- **`docs/ARBITRAGES.md` applique enfin sa propre règle d'ouverture** — « une entrée disparaît d'ici
  lorsque la décision est prise » —, jamais mise en œuvre jusqu'ici : **183 → 88 lignes**. La
  photographie du 2026-08-06 et l'ordre d'exécution que trois décisions plus récentes avaient
  renversé sont retirés ; une section nomme désormais **les sept entrées qui attendent réellement une
  décision**, et l'ordre de solde de la décision 336 est mis à jour — INC-076 et INC-085/INC-075
  étant closes, **INC-072 est le terme restant**.
- **INC-097 ouverte, et sa correction appliquée** : `docs/JOURNAL.md` portait **deux décisions 340**,
  troisième collision du document après les deux décisions 180. L'entrée non citée est renumérotée
  **360** — la règle de la décision 258 impose le suffixe seulement lorsque les deux sont citées, ce
  qui n'était pas le cas, et aucune référence n'est cassée. **La cause n'est pas traitée** : rien
  n'empêche encore une écriture de reprendre un numéro déjà pris.

#### Corrigé

- **INC-085 et INC-075 closes, `CRM-012` passe `[x]` : un track est désormais lisible dès qu'un de
  ses channels l'est.** Un `channel_members.access = 'member'` posé sous un track fermé rouvrait
  bien le channel — le backend le rendait, une assertion pgTAP le prouvait — mais l'interface ne
  liste les channels qu'une fois un track ouvert : **aucun geste de navigation n'y menait**, et
  l'adresse saisie à la main rendait « Track introuvable ». Un droit accordé qui n'a pas de chemin
  n'est pas un droit. `supabase/migrations/0034_lecture_track_transitive.sql` livre
  `app.track_has_readable_channel(uuid)` et élargit `tracks_lecture_membre` à « le track est lisible
  **ou** l'un de ses channels l'est » — « le plus spécifique gagne » devient **transitif**
  (`docs/JOURNAL.md` décisions 333 et 357, `docs/SPEC-permissions-rls.md` §3.3 bis). Aucun
  changement de schéma ; **aucun channel supplémentaire ouvert** et **aucun droit d'écriture
  conféré**. Mesuré avant/après avec le jeton du `viewer` seedé : tracks rendus **3 → 4**, channels
  **4 → 4 inchangés**, channels du track réapparu **« Prospection » seul**, `PATCH` du `viewer`
  **zéro ligne touchée**, `insert … returning` d'administrateur **201** — le défaut de la
  décision 107 n'est pas réintroduit. `npm run test:sql` **33 fichiers / 1944 assertions**,
  `npm run e2e:api` **504/504**, `npm run e2e:ui` **182/182**, `scripts/verify-authz.sh` **35
  contrôles**, `scripts/verify-seed.sh` **55 contrôles**, `npm run typecheck` — sans anomalie. Sept
  captures observées dans `docs/captures/CRM-012/`, dont le track rendu avec son unique onglet aux
  quatre paliers. Quatre preuves qui encodaient l'ancienne règle ont été **révisées en expliquant
  pourquoi dans le fichier même**, aucune supprimée ni relâchée — le triplet du `viewer` de
  `verify-authz.sh` passe de `3/4/8` à `4/4/8`, ce qui **dit strictement plus** : seuls les tracks
  ont bougé.

- **INC-093 close : le contournement TLS `pip_ca` de `mail-sync` est enfin câblé, et `runDev.sh`
  remonte la pile derrière un proxy à certificat interposé.** `mail-sync/Dockerfile` portait la
  branche facultative `--mount=type=secret,id=pip_ca` depuis la décision 280, mais **aucun fichier
  Compose ne la câblait** : le service déclarait `build:` sans clé `secrets:`, la branche testait un
  montage absent (`pip_ca: inactif`), `pip install` échouait en `CERTIFICATE_VERIFY_FAILED` et
  `./runDev.sh` s'arrêtait avant de démarrer le moindre service — la pile entière indisponible pour
  une seule image. `docker-compose.yml` déclare désormais le secret `pip_ca`, de source
  `${PIP_CA_FILE:-/dev/null}`, et le référence sous le `build:` du service ; le secret est porté par
  le fichier de base et non par l'overlay de développement, la production construisant la même
  image. La garde de forme `env_require_dev_npm_ca_file` devient `env_require_dev_ca_file
  <VARIABLE>`, paramétrée plutôt que dupliquée, et `runDev.sh` comme `resetMe.sh` la réclament pour
  `NPM_CA_FILE` **et** `PIP_CA_FILE`. Rejeu mesuré : `mail-sync` se construit sans erreur TLS et les
  **18 services** de l'assemblage de développement sont `healthy`. Sans la variable, la branche
  reste strictement inerte. `docs/JOURNAL.md` décision 356 ; `README.md`, `.env.example` et
  `docs/DAT.md` documentent la nouvelle variable facultative.

#### Ajouté

- **Le travail hors de `main` est désormais refusé par Git, au commit comme au push** (décision
  358). `.githooks/lib/exige-main.sh` fournit un contrôle de branche appelé par `.githooks/pre-commit`
  et par le nouveau `.githooks/pre-push` : une branche courante autre que `main`, un `HEAD` détaché,
  ou une référence distante visée autre que `refs/heads/main` sont refusés, avec le message dicté par
  le responsable et le geste de rattachement qui ne perd rien. La règle de `CLAUDE.md` §13 cesse
  d'être une consigne en prose, oubliée par chaque session, comme la décision 345 l'avait fait pour
  l'identité des commits — dont le contrôle n'est pas relâché. Preuve :
  `scripts/verify-crochets-git.sh`, **20 vérifications**, aucune anomalie, dans des dépôts jetables.

- **INC-076 close : suppression d'un compte auteur de commentaires, prouvée sur une pile réelle.**
  Les trois preuves demandées par le constat statique du 2026-08-11 sont rejouées et vertes :
  `npm run test:sql` (suite `0023`, **1937 assertions**, aucune anomalie), `scripts/verify-seed.sh`
  (**55 contrôles**, aucune anomalie), et un véritable `DELETE /auth/v1/admin/users/<id>` sur le
  compte de Driss Lemoine (auteur réel de deux commentaires du seed) — **`HTTP 200`**, les deux
  commentaires survivant avec `author_id` devenu `null`. Aucun code modifié : le comportement était
  déjà correct depuis `CRM-022` (2026-08-09), seule la preuve d'exécution manquait. `docs/JOURNAL.md`
  décision 355 ; `docs/INCONSISTENCY_REPORT.md` INC-076 clôturée, l'ordre de la décision 336 reprend
  désormais à INC-085/INC-075.
- **`CRM-059` passe `[x]` : la passe d'historique du backfill est désormais prouvée de bout en
  bout.** Dernier écart nommé de l'unité — `e2e/mail/backfill.spec.ts` dépose de l'historique
  RÉEL dans une boîte seedée par `APPEND` IMAP daté (RFC 3501 §6.3.11), porte `backfill_months`
  à 6 par le vrai chemin d'écriture, puis envoie un message du jour par SMTP réel : le premier
  contact ne descend QUE le jour, la relève suivante reprend l'historique intégralement, un
  troisième appel confirme l'idempotence. `docs/JOURNAL.md` décision 352.
  - **Corrigé au passage** (décision 351) : `mail-sync` ne déclarait `depends_on` ni sur `kong` ni
    sur `rest` — sur un amorçage à froid, sa boucle de veille pouvait démarrer avant l'API et
    journalisait `veille_source_indisponible` en `WARNING`, rendant `e2e/mail/mail-sync.spec.ts`
    S3 rouge sans qu'aucun compte ne soit réellement en panne. `docker-compose.yml` attend
    désormais les deux services sains.
  - **Consignés, non corrigés** — INC-091 et INC-092 (`docs/INCONSISTENCY_REPORT.md`) : la veille
    permanente de cette unité révèle qu'`e2e/mail/resilience.spec.ts` et
    `e2e/mail/infrastructure.spec.ts` laissent un message réellement délivré dans une boîte seedée
    sans jamais le retirer, ce qui finit par casser une garantie RLS figée à dessein
    (`0029_inbox_globale.test.sql`, §18.1) — et qu'elle fait aussi, plus rarement, rougir
    `mail-sync.spec.ts` S3 sur un échec ATTENDU d'`e2e/mail/comptes-entrants.spec.ts`. Hors du
    périmètre de `CRM-059` : l'arbitrage revient au responsable.
- **`CRM-059` — la relève cesse de redescendre la boîte entière à chaque tour.** MESURÉ dans
  `mail_sync/ingestion.py` : chaque relève exécutait `search(["ALL"])` puis `fetch` sur tout. La
  base dédoublonnait, donc rien n'était dupliqué — mais avec la boucle de veille livrée juste avant,
  une boîte de dix mille messages relevée toutes les minutes aurait produit dix mille `FETCH` par
  minute pour zéro message neuf. `mail_sync/backfill.py` solde cette dette, après que
  `docs/SPEC-mail-subsystem.md` **§20.6 bis** en a écrit l'algorithme (décision 342).
  - **Deux passes, le courrier du jour d'abord** : le neuf n'est jamais borné, l'historique l'est à
    200 messages par tour et par dossier, et il descend du plus récent vers le plus ancien.
  - **`sync_state` porte une PLAGE** `{uid_min, uid_max}` et non un seul UID : le plancher dit
    jusqu'où l'historique est descendu, pas où commence le courrier neuf. Sa lecture est
    **tolérante** — une forme illisible est traitée comme vierge plutôt que de faire échouer la
    relève d'un compte.
  - **Un premier contact descend le courrier du jour, pas la boîte** : tout ce qui précède le
    branchement est de l'historique, et l'historique ne descend que si l'exploitant l'a demandé.
    `backfill_months = 0` — le défaut — **supprime la passe**, il ne la borne pas à zéro mois.
  - **La progression n'est écrite qu'après un rapatriement réel**, et hors du `finally` de la
    session IMAP : une relève qui échoue ne fait pas avancer le plancher.
  - **Aucune migration** : `service_role` a déjà tous les privilèges sur la table, et la RPC de
    secrets n'est pas élargie — lui faire porter deux colonnes de configuration élargirait la seule
    voie par laquelle un secret sort de la base.
  - Preuves : **48 assertions pytest** (suite complète **235 tests**, verts), dont le **premier test
    unitaire de `relever_compte`**. Non complaisantes : cinq mutations font toutes rougir la suite.
  - **Non traité et nommé** : un changement d'`UIDVALIDITY` invalide l'état enregistré — le dossier
    redescendrait son courant sans rien perdre, mais son historique paraîtrait complet à tort
    (§20.6 bis.6). `LOT_BACKFILL = 200` est un ordre de grandeur choisi, **pas une mesure**.

- **`CRM-059` — la boucle de veille consomme enfin `MAIL_SYNC_POLL_INTERVAL`.** La variable était
  déclarée dans `.env.example` et dans le `README.md` depuis `CRM-051`, et **lue par rien** : une
  promesse tenue par personne. `mail-sync/src/mail_sync/veille.py` la prend, après que
  `docs/SPEC-mail-subsystem.md` **§20.10** en a décrit la forme — spécification committée **avant**
  le code (décision 341).
  - **La décision est pure, l'attente ne l'est pas.** Quels comptes relever, dans quel ordre, quel
    délai avant le tour suivant : des fonctions sans effet, **prouvées sans dormir une seule fois**.
    Une preuve qui attendrait soixante secondes serait la temporisation arbitraire que `CLAUDE.md`
    §18 proscrit.
  - **Un fil d'arrière-plan, pas `asyncio`** — le service est synchrone de bout en bout. L'attente
    s'appuie sur un `threading.Event` : un arrêt l'interrompt au lieu de retenir le conteneur.
  - **Le délai ne se réduit pas de la durée du tour** : deux relèves du même compte ne se
    chevauchent jamais, et une série de tours lents ne produit pas de rafale de rattrapage.
  - **Un compte en panne n'arrête pas la veille** et ne masque pas les autres. L'absorption **n'est
    pas un silence** : le journal porte l'identifiant du compte et le **type** de la panne, jamais
    son texte, qui peut refléter un identifiant de connexion.
  - **`0` désactive explicitement**, et toute autre valeur doit tenir entre **5 secondes et 1
    heure** — hors bornes, le service **refuse de démarrer** plutôt que de corriger en silence.
  - **La veille n'invente pas une seconde façon de relever** : elle appelle `relever_compte` avec
    les mêmes arguments que la route interne de `CRM-054`, pour qu'aucun chemin ne diverge.
  - Preuves : **31 assertions pytest** (suite complète **187 tests**, verts), non complaisantes —
    quatre mutations font toutes rougir la suite. `README.md` et `.env.example` cessent d'annoncer
    la variable comme « en attente de `CRM-054` ».
  - **Non livré à cette étape** : le backfill par lots (§20.6) et l'écran d'état (§20.7), livrés
    séparément ci-dessous ou restant dus.

- **`CRM-059` — la reprise d'un rangement manqué, dette nommée de `CRM-056`.** `CRM-056` tentait le
  rangement à la PREMIÈRE vue d'un message et journalisait un refus sans le rejouer : un dossier
  introuvable au moment du classement, ou une copie IMAP refusée, laissait le message classé en
  base et absent de son dossier pour toujours. La dette est réglée — `docs/SPEC-mail-subsystem.md`
  §20.5, migration 32, décision 342 (renumérotée depuis une collision avec une décision parallèle,
  voir `docs/JOURNAL.md`).
  - **`mail_messages.filed_at` dit QUAND un message a été COPIÉ**, jamais quand il a été classé —
    nul pour un message non classé, ou classé mais dont le rangement a échoué. C'est ce second cas
    que la relève suivante reprend, sans nouveau message pour le déclencher.
  - **`messages_a_ranger(account_id)` vit en base**, pas dans le service : elle rend un message
    classé et non rangé avec l'occurrence la PLUS ANCIENNE de ce compte, déterministe et
    indépendante de l'ordre de retour du serveur.
  - **`marquer_message_range` ferme le fait UNIQUEMENT après une copie IMAP réussie**, jamais à la
    classification — la marquer avant de savoir si la copie a réussi masquerait un échec à la
    relève suivante.
  - **La reprise appelle la MÊME primitive que la classification** (`ranger_dans_dossier`), sans en
    inventer une seconde, et porte sur tout le compte — pas seulement les dossiers surveillés du
    tour courant, puisqu'un message peut avoir été vu dans un dossier retiré de `watch_folders`
    depuis, sans avoir quitté la boîte pour autant.
  - **La route interne `POST /internal/v1/inbound-accounts/{id}/poll` rend `filed_retried`**, distinct
    de `filed` — le décompte des rangements neufs ne doit pas se confondre avec celui des reprises,
    faute de quoi l'écran d'état du §20.7 mentirait sur ce qui vient de se passer.
  - Preuves : **12 assertions pgTAP** (suite complète **32 fichiers, 1933 assertions**, verte) et
    **5 assertions pytest** (suite complète **192 tests**, verte), non complaisantes — deux
    mutations (marquer le fait sans condition de succès) font rougir les deux assertions qui
    protègent exactement cette règle. **Round-trip réel exécuté sur la pile de développement** — la
    première depuis que `CRM-059` existe (`docs/JOURNAL.md` décision 343) : un message déjà classé
    et rangé par le seed voit son `filed_at` remis à nul pour simuler un rangement manqué passé, la
    route de relève interne est appelée contre le VRAI Stalwart et la VRAIE base, et
    `filed_retried: 1` est rendu tandis que `filed_at` redevient non nul en base.
  - **Non exécuté, et `CRM-059` reste `[~]`** : preuve E2E `mail` par Playwright d'une copie
    réellement refusée puis reprise (le round-trip ci-dessus est manuel, pas automatisé), preuve
    d'API des refus d'autorisation, écran d'état, backfill par lots et harnais
    `scripts/verify-mail-resilience.sh`.

- **`CRM-075` — l'écran d'administration des tracks et des channels.** Le geste le plus courant de
  l'administration d'un CRM — créer un track — avait un CRUD prouvé et **aucune surface** (INC-086).
  Il en a une : « Réglages ▸ Arborescence ». Créer, renommer, réordonner, archiver et désarchiver un
  track comme un channel, avec le rattachement du channel à son track et le choix de son workflow.
  - **`/reglages` devient l'index des sections**, `/reglages/arborescence` porte l'écran. L'écran est
    chargé à la demande (**21 ko** en paquet séparé) et sa route est déclarée **hors** de la table
    `ROUTES`, qui doit couvrir exactement les entrées de la barre latérale — patron déjà employé par
    le détail d'une card et la vue liste.
  - **Les commandes ne sont masquées pour personne.** Un rôle lu au chargement peut être périmé à
    l'instant de l'écriture : une commande masquée sur cette foi cacherait un geste **permis**. Le
    refus du backend est traduit champ par champ, et la saisie est conservée.
  - **Aucune modale**, aucune suppression, aucun défaut de workflow présélectionné.
  - **Un cinquième geste est livré : le désarchivage**, que l'énoncé de `CRM-075` ne citait pas.
    Sans lui, « archiver reste réversible » décrit une propriété de la base et non du produit.
    **Arbitré par le responsable (INC-090, option 1A, décision 339)** : le geste reste dans l'unité,
    dont l'énoncé est corrigé pour citer cinq verbes. INC-090 est close.
  - **Trois défauts réels trouvés par les preuves et corrigés dans le même changement** : un refus de
    déplacement calculé mais affiché nulle part ; une infobulle de commande désactivée qui annonçait
    « Déjà en tête de liste » alors que la cause était tout autre ; et la classe `size-10`, qui
    n'existe pas — 40 px n'étant pas dans l'échelle du §3 — et disparaissait **en silence**, le mode
    de défaillance que `docs/DESIGN_SYSTEM.md` §11 décrit.
  - **Une assertion existante a joué et a été révisée, non contournée** : `routes.test.tsx` exigeait
    un état vide de chaque route, et `/reglages` a cessé d'en être un. Même mécanisme que la révision
    de `CRM-057` pour l'inbox.
  - Preuves : **34 assertions de rendu** montant le vrai écran, `npm run typecheck`,
    `npm run test:unit` (**714 tests, 31 fichiers**), `npm run build` et le contrôle des classes CSS
    réellement engendrées — tous verts. `docs/manual.md` gagne son chapitre 5.
  - **Non exécuté, et l'unité reste `[~]`** : preuves d'API, E2E clavier et souris, captures aux
    quatre paliers, et harnais dédié. Tous exigent la pile de développement, absente de
    l'environnement où ce changement a été produit.

- **`CRM-075` — la couche d'accès aux données de l'administration de l'arborescence.**
  `webapp/src/lib/administration-arborescence.ts` porte les trois lectures — tracks, channels d'un
  track, workflows affectables — et les huit écritures : créer, renommer, déplacer, archiver et
  désarchiver un track comme un channel. **Aucune règle backend nouvelle** : chaque refus traduit est
  déjà posé et mesuré par `CRM-020`, `CRM-021` ou `CRM-033`.
  - **Réordonner écrit une seule position**, le milieu des deux voisines, au lieu d'une permutation
    en deux `UPDATE` non atomiques. Les cas où l'arithmétique ne peut pas produire une position
    distincte — voisines de position égale, première position nulle ou négative, précision flottante
    épuisée — sont **refusés et nommés**, jamais écrits à vide.
  - **Les refus sont classés sur le code PostgreSQL d'abord**, le code HTTP ensuite, jamais sur le
    texte du message. Les deux refus qui partagent le `SQLSTATE 23514` — contrainte d'affectation
    d'un workflow et `CHECK` de forme — sont séparés par le **nom de la contrainte**, seule
    inspection de texte du module.
  - **Un `PATCH` rendant `200` et zéro ligne est traité comme « sans effet »**, ni succès ni erreur :
    le `USING` de la politique a filtré la ligne, et afficher un succès montrerait une modification
    qui n'a pas eu lieu.
  - **`position` est envoyée à `null` à l'insertion** pour que le trigger place l'objet en fin de
    liste — comportement mesuré par `docs/SPEC-tracks.md` §3. Le générateur de types ne voyant pas
    les triggers déclare la colonne obligatoire ; l'écart est écrit à l'endroit exact où il est
    contourné, plutôt que tu.
  - Preuves : **51 assertions unitaires**, éprouvant la requête réellement émise autant que la
    valeur rendue. Non-complaisance vérifiée par trois mutations qui font bien rougir la suite.
    `npm run typecheck`, `npm run test:unit` (675 tests, 30 fichiers) et `npm run build` verts.
  - **Non livré par ce changement** : l'écran lui-même, ses textes, sa route, ses preuves E2E et ses
    captures. `CRM-075` reste `[~]`.

- **`CRM-075` — la preuve d'API des huit écritures, hors interface.**
  `e2e/api/administration-arborescence.spec.ts` prouve, avec les jetons réels du `viewer` et du
  `business_developer`, le refus de création, renommage, déplacement et archivage d'un track comme
  d'un channel.
  - **Deux formes de refus, mesurées et non supposées** : une création porte une ligne qui n'existe
    pas encore, et `WITH CHECK` la refuse en `403` / `42501` à l'insertion. Un renommage, un
    déplacement ou un archivage portent sur une ligne existante que la politique `USING` rend
    **invisible** à un non-administrateur : PostgREST n'y trouve rien à modifier, et rend `200` avec
    un corps **vide** — l'état « sans-effet » que `docs/SPEC-administration-arborescence.md` §9
    nomme, jamais une erreur. Une première rédaction attendait `403` pour les huit écritures ; rejouée
    contre la pile réelle, elle a échoué sur les douze scénarios d'`UPDATE` (`docs/JOURNAL.md`
    décision 348).
  - Preuves : **16 scénarios verts**, rejoués sans régression sur les **502 scénarios** de
    `npm run e2e:api`.

- **`CRM-075` ferme sa Definition of Done — l'écran est prouvé au clavier et à la souris.**
  `e2e/ui/administration-arborescence.spec.ts` : les cinq gestes — créer, renommer, réordonner,
  archiver, désarchiver — pour un track puis pour un channel, une fois à la souris et une fois
  entièrement au clavier (focus atteint par `Tab`, jamais par `focus()`). **8 scénarios verts**,
  captures aux quatre paliers dans `docs/captures/CRM-075/`, rejoués sans régression sur les
  **181 scénarios** de `npm run e2e:ui`.
  - **Un défaut réel trouvé en observant la capture à 390 px, pas en lisant un test**
    (`CLAUDE.md` §16) : le groupe de commandes d'une ligne au nom long débordait de la liste, et
    `<main>` (`AppShell.tsx`) porte son propre `overflow-x-auto` **sans** l'indication de
    débordement que `docs/DESIGN_SYSTEM.md` §12.6 impose — le bouton « Archiver » disparaissait au
    bord, sans aucun signal qu'il y avait plus à voir. Corrigé : les deux listes (tracks, channels)
    portent désormais `.indique-debordement-x`, le même patron déjà employé par la barre d'onglets,
    le board, la vue liste et le tableau de `CRM-059`.
  - **Deux preuves transverses périmées depuis que `/reglages` a cessé d'être un état vide,
    révélées ici pour la première fois** : `e2e/ui/coquille.spec.ts` et `e2e/ui/manuel.spec.ts`
    n'avaient jamais pu être rejouées contre la vraie pile depuis ce changement. Corrigées ;
    `docs/manual.md` §5 gagne la phrase qui manquait sur l'index des réglages.
  - **Un troisième défaut, dans `e2e/ui/etat-messagerie.spec.ts` (`CRM-059`)** : l'identifiant du
    compte mail de Driss y était recopié d'une exécution antérieure du seed, alors que
    `mail_inbound_accounts.id` n'a aucun littéral stable. Corrigé pour filtrer par `label`.
  - `scripts/verify-administration-arborescence.sh` est **LIVRÉ** — **27 contrôles, aucune
    anomalie**, non complaisant (trois dégradations réelles font rougir la suite avant
    restauration).
  - INC-086 est soldée : `docs/SPEC-tracks.md` §10 et `docs/SPEC-channels.md` §10 portent leur
    limite barrée avec renvoi vers cette unité. **`CRM-075` passe `[x]`.**

- **`CRM-059` — la boucle de veille n'avait jamais relevé un seul compte, et le défaut est corrigé.**
  `mail-sync/src/mail_sync/postgrest.py` interrogeait une colonne qui n'existe dans aucune
  migration (`password_secret_id`) au lieu de la réelle (`secret_id`, migration `0024`) : chaque
  tour de veille échouait dès sa première requête, absorbé silencieusement par la garde de
  résilience du §20.10.3 et journalisé en `veille_source_indisponible`. **Trouvé en surveillant les
  journaux du conteneur pendant la vérification de `CRM-075`** — la première fois que cette boucle
  s'exécute contre la vraie base (`docs/JOURNAL.md` décision 343 : « aucune session précédente
  n'avait atteint ce point »). Aucun test ne l'attrapait : `test_veille.py` alimente la décision par
  un double qui n'appelle jamais `PostgrestClient`.
  - Corrigé, et fixé par un nouveau fichier de preuve — `mail-sync/tests/test_postgrest.py`
    (2 assertions) — qui intercepte l'appel HTTP réel plutôt que de le contourner par un double.
  - Preuves : **242 assertions pytest** (240 + 2), **41 scénarios `e2e:mail`** verts sur un
    conteneur reconstruit à neuf, `scripts/verify-mail-resilience.sh` rejoué sans régression
    (**56 contrôles, aucune anomalie**). `docs/JOURNAL.md` décision 350.

- **`CRM-059` — l'écran d'état de la messagerie lit les comptes et la file sortante.**
  `/reglages/messagerie` (`webapp/src/app/EtatMessagerie.tsx`), atteint depuis l'index des réglages,
  n'ouvre aucune politique nouvelle : il lit `mail_inbound_accounts` sous la RLS de `CRM-052` et
  deux comptages sur `mail_outbox` sous celle de `CRM-058`. Tableau des comptes conforme à
  `docs/DESIGN_SYSTEM.md` §5.9, dictionnaire fermé des six codes d'incident (`docs/SPEC-mail-subsystem.md`
  §20.11.4), deux compteurs sobres pour la file sortante. Spécifié avant d'être écrit —
  `docs/SPEC-mail-subsystem.md` §20.11, décision 346.
  - Preuves : **45 assertions unitaires** (lecture + écran), `npm run typecheck` et `npm run build`
    verts, aucune classe Tailwind absente du CSS produit. `e2e/ui/etat-messagerie.spec.ts`
    (**6 scénarios**, captures aux quatre paliers) et `e2e/api/comptes-entrants.spec.ts`
    (**11 scénarios**, réutilisé de `CRM-052`) livrés et rejoués dans le même changement.
    `docs/manual.md` chapitre 6.
  - **`scripts/verify-mail-resilience.sh` est LIVRÉ** — **56 contrôles, aucune anomalie**, non
    complaisant (trois dégradations réelles font rougir la suite avant restauration). Il rejoue
    pytest sur `mail-sync/tests` (240 assertions), pgTAP sur `0031`/`0032`/`0033` (30 assertions),
    l'API, l'E2E `mail` (coupure SMTP réelle) et l'E2E `ui` (écran d'état).
  - **`CRM-059` reste `[~]`** : le seul écart nommé est la passe historique du backfill
    (`docs/SPEC-mail-subsystem.md` §20.6 bis.3), jamais exercée par une relève réelle faute d'un
    compte seedé avec `backfill_months > 0` — prouvée au niveau unitaire (pytest) seulement.

#### Corrigé

- **`CRM-053`/`CRM-058` — `upsert_mail_outbound_identity` réinstallait `daily_quota = 0` à chaque
  appel sans plafond précisé, bloquant tout envoi.** La migration `0030` avait posé `NULL` comme
  défaut de la colonne (« aucun plafond »), mais n'avait jamais retouché la branche `INSERT` de son
  unique chemin d'écriture, restée sur `coalesce(p_daily_quota, 0)` depuis `CRM-053`. MESURÉ en
  tentant de rejouer `e2e/mail/resilience.spec.ts` pour `CRM-059` : chaque réapplication du seed
  réinstallait silencieusement le zéro sur les deux identités sortantes du seed, et le premier envoi
  échouait en `quota_exceeded`. Migration `0033` : une ligne changée, le reste de la fonction
  recopié à l'identique. `supabase/tests/0033_quota_par_defaut.test.sql` (4 assertions) fixe la
  garantie ; suite pgTAP complète rejouée, **1937 assertions vertes, aucune régression** ;
  `e2e/mail/resilience.spec.ts` et `e2e/mail/envoi.spec.ts` rejoués après réapplication du seed.
  `docs/JOURNAL.md`, décision 347.

- **L'attribution du commit `e373900` est rétablie.** Il portait `Claude <noreply@anthropic.com>` au
  lieu de l'identité du responsable, la configuration Git de l'environnement d'exécution écrasant
  celle du dépôt — ce que `CLAUDE.md` §13 interdit. Corrigé **sur instruction explicite** par
  `filter-branch` sur cinq commits : dates préservées, messages inchangés, **arbre du sommet
  identique bit pour bit**, poussé par `--force-with-lease`. `docs/JOURNAL.md`, décision 340, qui
  note aussi le remède durable manquant — un crochet `pre-commit` refusant une adresse non conforme,
  qui n'appartient à aucune unité.

#### Documentation

- **`CRM-075` est spécifiée avant d'être écrite.** `docs/SPEC-administration-arborescence.md` décrit
  l'écran d'administration des tracks et des channels — adresses, gestes, requêtes émises, refus
  traduits, états —, et `docs/DESIGN_SYSTEM.md` **§5.13** en donne les règles visuelles. L'unité ne
  livre **aucune règle backend nouvelle** : tout ce que l'écran exerce est déjà posé et prouvé par
  `CRM-020`, `CRM-021` et `CRM-033`, et le §2 de la spécification cite chaque garantie avec l'endroit
  où elle est mesurée. Cinq points que l'énoncé laissait ouverts sont tranchés (décision 338) :
  `/reglages` devient un index et `/reglages/arborescence` porte l'écran ; réordonner écrit **une**
  position par index fractionnaire et jamais une permutation en deux `UPDATE` ; le **désarchivage**
  est livré avec l'archivage, sans quoi « archiver reste réversible » est faux dans le produit
  (**arbitrage attendu du responsable**) ; les commandes ne sont **pas** masquées pour un
  non-administrateur, un rôle lu au chargement pouvant être périmé à l'instant de l'écriture ;
  aucune modale, le design system n'en déclarant aucune. **Aucun code n'est livré par ce
  changement.**

- **Le registre des contradictions n'a plus aucune question ouverte au responsable.** Les deux
  dernières entrées sans arbitrage sont tranchées : **INC-085** — qui recouvrait **INC-075**, le
  même défaut relevé deux fois à trois jours d'écart — et **INC-088**. Les cinquante-six autres
  entrées ouvertes attendent une **mise en œuvre et une preuve**, jamais une décision (décisions 333
  à 336).
- **INC-085 et INC-075 sont arbitrées : « le plus spécifique gagne » devient transitif.** Un track
  redevient lisible dès que l'un de ses channels l'est, et son ouverture n'affiche que les channels
  consentis — la politique de lecture des `channels` filtre déjà, aucune règle n'est créée. Le
  contrat est écrit **avant le code** en `docs/SPEC-permissions-rls.md` **§3.3 bis**, avec ce que la
  reprise de `CRM-012` devra prouver. **Non livré** : le §8 du même document dit ce qui s'applique
  réellement en attendant.
- **INC-088 est arbitrée : l'écriture depuis la fiche d'une affaire appartient à `CRM-037`.** Sa
  Definition of Done exige déjà « transition bloquée, **saisie**, transition réussie » — l'unité
  n'est pas élargie, elle est ramenée à son énoncé, et `CRM-036` livre déjà la table, ses politiques
  et sa validation. Règle générale posée dans le même geste : **toute limite qui cite une entrée du
  registre est réexaminée le jour où cette entrée est close**.
- **Collision d'identifiant corrigée dans le backlog** : `CRM-075` désignait à la fois « Snooze des
  fils et des cards » et l'administration de l'arborescence créée la veille — le mode de défaillance
  d'INC-069 (deux décisions n° 180) transposé à un backlog où les numéros portent des dépendances
  d'ordre. **Le snooze devient `CRM-081`**, l'unité la moins référencée étant celle qu'on renumérote.
  `docs/MASTER_PLAN.md` cesse de borner le chunk 5 à `CRM-075` et de déclarer les propositions
  `CRM-P01` → `CRM-P12` en attente d'arbitrage, alors que la décision 299 les a toutes tranchées.
- **L'ordre de solde du registre est fixé** (décision 336) : les défauts réels d'abord — **INC-076**
  (un compte devenu indestructible dès qu'il a commenté, `500` sur toute base seedée), puis
  **INC-085/INC-075**, puis **INC-072** —, le lot documentaire ensuite. Il est le moins cher et ne
  répare rien.
- **INC-076 : constat, non clôture.** Le premier défaut que la décision 336 place en tête —
  « un compte devenu indestructible dès qu'il a commenté » — semble déjà corrigé depuis le
  **2026-08-09** par `CRM-022` (`author_id` nullable, `ON DELETE SET NULL`, prouvé par les
  assertions 5, 6, 81 à 83 de `supabase/tests/0023_identites_et_memberships_surs.test.sql`), deux
  jours avant que la décision 336 ne le classe encore comme non corrigé — probable conséquence
  d'INC-089, juste en dessous. La correction de `docs/BACKLOG.md` (`CRM-011`, le mot « cascade »
  était inexact) est faite ; la clôture ne l'est pas, faute de pile locale pour rejouer la preuve
  (décision 337).
- **INC-089 ouverte** : une exécution concurrente de la routine a committé, à 16h58 et sous son
  propre message, les cinq documents d'arbitrage écrits par une autre — les décisions 333 à 336 sont
  intactes dans `d7b35d5` mais introuvables par son message, qui traite de la résilience d'envoi de
  `CRM-059`. Aucun contenu n'est perdu ; c'est la traçabilité et l'atomicité du commit qui le sont.
  Même cause qu'INC-059 et que le point 1 d'INC-034 : la sérialisation de la routine, décidée le
  2026-08-08, est **hors dépôt** et n'est pas appliquée. Historique **non réécrit**, `CLAUDE.md` §13
  réservant ce geste à une instruction explicite.
- **INC-086 est arbitrée et close** : l'absence de toute surface d'administration des tracks et des
  channels, constatée par le responsable **en essayant le produit**, reçoit une unité dédiée —
  **`CRM-075`**, placée avant `CRM-076` dont elle est le préalable. Elle ne livrera **aucune règle
  d'accès** : le CRUD et ses droits existent en base depuis `CRM-020` et `CRM-021`.
- **INC-088 ouverte** : la fiche d'une affaire reste en lecture seule au nom d'INC-021, **close
  depuis `CRM-009`**. Le motif invoqué a disparu sans que la limite soit levée — un formulaire
  complet, validé et prouvé côté base, qu'aucun utilisateur ne peut remplir.

#### Documentation

- **`CRM-059` est spécifiée avant d'être écrite** (`docs/SPEC-mail-subsystem.md` §20, décision 331),
  sur quatre mesures : `UID SEARCH SINCE` est honoré — le backfill est une sélection, pas un tri —,
  `IDLE` est annoncé mais ne sera pas employé, et `MAIL_SYNC_POLL_INTERVAL` est documentée depuis
  `CRM-051` sans que rien ne la lise.
- **La règle qui gouverne la reprise est écrite** : une panne se rejoue, un refus non. Le backoff —
  1, 4, 16, 64 minutes, puis échec définitif — ne s'applique qu'aux codes de transport.

#### Documentation

- **`CRM-058` est spécifiée avant d'être écrite** (`docs/SPEC-mail-subsystem.md` §19, décision 330),
  sur quatre mesures faites contre le serveur réel : le `Message-ID` du produit est conservé, le
  `Reply-To` n'est vérifié par personne d'autre que nous, les en-têtes de fil passent tels quels, et
  un principal ne peut expédier que depuis ses propres adresses.
- **INC-087 est CLOSE** : `contact@p2enjoy.test` rejoint le principal de Driss dans le
  provisionnement, ce qui rend applicable la divergence entrant/sortant que le seed promettait
  depuis `CRM-053`. Vérifié : la soumission depuis cette adresse est désormais acceptée.

#### Documentation

- **`CRM-057` est spécifiée avant d'être écrite** (`docs/SPEC-mail-subsystem.md` §18, décision 327).
  La question laissée ouverte par `CRM-054` — qui voit un message que personne n'a encore classé —
  est tranchée **sans notion nouvelle** : la visibilité d'un non classé est celle de la **boîte** où
  il a été vu, règle que `mail_message_occurrences` porte déjà. Un membre ordinaire n'en voit donc
  aucun, limite nommée et figée par une assertion à venir.
- **Un défaut de contrôle d'accès est documenté avant d'être corrigé** : `classify_message` ne
  vérifiait que le droit d'écriture sur la card cible. Avec un écran qui expose les identifiants de
  messages, un membre pourrait classer chez lui un message qu'il n'a pas le droit de lire, puis le
  lire. Le classement exigera **les deux** droits.
- **Le contrat de déploiement rattrape trois migrations** — 25, 26 et 27 — qui avaient été livrées
  sans y être décrites, avec leurs dépendances d'ordre et leurs retours arrière.
- `docs/DESIGN_SYSTEM.md` §5.4, `docs/SPEC-permissions-rls.md` §5, `docs/SCHEMA.md` §7 et
  `docs/SPEC-seed.md` §2.19 sont mis en cohérence dans le même changement.

#### Ajouté

- **`CRM-059` — une coupure SMTP ne perd plus de message.** Le backoff est livré : 1, 4, 16, 64
  minutes, puis échec définitif. Il ne s'applique **qu'aux pannes de transport** — un mot de passe
  faux ou une adresse refusée passent en échec immédiatement, parce qu'attendre ne les rendra pas
  justes. Un envoi abandonné par un worker mort est repris au lieu de rester bloqué.
  Preuves : **13 tests** de la règle sans serveur, **14 assertions** pgTAP de ce que la base
  garantit, **2 scénarios `mail`** avec une coupure réelle — l'identité pointée vers un port fermé,
  puis rétablie.
- **`CRM-058` — le dos de l'envoi est livré, et l'aller-retour est prouvé de bout en bout.** Le
  produit met un message en file par sa garde, son worker le soumet réellement en SMTP authentifié,
  le destinataire le **reçoit dans sa boîte**, y répond à l'adresse que le produit a mise en
  `Reply-To`, et la relève ramène cette réponse **dans la même affaire**. Rien n'est simulé : un
  `Reply-To` faux rendrait ce scénario rouge.
  Un envoi réussi produit trois effets solidaires — file marquée, message archivé en `outbound`,
  timeline écrite —, et la timeline compte désormais **douze** types d'événements.
  Preuves : 1 scénario `mail` d'aller-retour complet, 10 tests de composition sans serveur.
- **Composer et répondre depuis l'écran** — par le **même chemin de code** depuis la card et
  depuis l'inbox, comme le §19.6 l'exige. Répondre pré-remplit le destinataire et l'objet, et cite
  le message parent : c'est ce dont le worker tirera `In-Reply-To` et la chaîne `References`. Un
  message non classé n'offre **pas** de réponse — sans affaire, il n'a pas d'adresse de retour, et
  l'écran propose le classement à la place plutôt qu'une action qui échouerait.
  L'écran annonce « mis en file », jamais « envoyé » : le worker n'a pas encore parlé.
- **Harnais dédié `scripts/verify-mail-envoi.sh`** : **43 contrôles, aucune anomalie**, témoin
  compris et **quatre** dégradations — dont le `Reply-To` remplacé par l'expéditeur, qui empêcherait
  toute réponse de revenir, et la chaîne `References` réduite à son dernier maillon.
- **`docs/manual.md` gagne le chapitre 4.16**, « Écrire et répondre », qui dit notamment pourquoi
  « mis en file » n'est pas « envoyé ».
- **Le quota journalier cesse d'être une promesse.** Il se compte sur la journée UTC, **en vol
  compris**, et se vérifie deux fois : à la mise en file par politesse, à l'envoi par autorité.
- **`CRM-057` — l'inbox globale est livrée.** Trois panneaux — dossiers, liste, message —, une
  **pile** sous 1024 px, une arborescence qui ne montre que ce qui porte du courrier, et
  « Non classés » toujours en tête, même à zéro. Un message classé se retrouve **des deux côtés** :
  dans son affaire et sous son dossier. Le fil d'une card nomme désormais le courrier reçu — objet
  et expéditeur — au lieu d'annoncer un événement sans détail.
  Preuves : `scripts/verify-mail-inbox.sh` **45/45**, **22 assertions** pgTAP, 9 scénarios d'API
  hors interface, 6 scénarios d'écran au clavier et à la souris, 27 tests du module, captures aux
  quatre paliers observées. Compteurs : 29 fichiers SQL, 1884 assertions, 478 `api`, 163 `ui`.
- **Le seed fait ARRIVER du courrier** : deux messages réellement soumis en SMTP authentifié puis
  relevés, l'un classé par la règle 1, l'autre laissé au tri. Aucune trace n'est fabriquée en base.
- **La pièce jointe saine devient téléchargeable**, et elle seule : `infected`, `pending` et
  `skipped` restent refusées à tous, l'anonyme sur les quatre.

#### Sécurité

- **LA PREUVE DE REFUS N° 12 EST ACQUISE**, et l'inventaire de `docs/SPEC-permissions-rls.md` §7
  passe à « **onze acquises, une à moitié** ». Un membre n'emprunte pas l'identité de service du
  workspace, une administratrice n'emprunte pas l'identité personnelle d'un collègue, et la clé de
  service elle-même est refusée : un envoi part toujours au nom de quelqu'un. Mesuré hors interface.
- **La liste des adresses d'expédition ne propose plus ce que la garde refuserait.** Mesuré : la
  RLS ouvre la **lecture** des identités aux administrateurs sur tout le workspace — une règle de
  supervision, pas d'usage —, si bien que l'écran proposait à une administratrice d'expédier au nom
  d'un collègue, refusé au premier envoi. Le filtre est une aide d'interface ; la règle reste dans
  la garde.
- **Un refus ne doit pas ressembler à une panne** : `identity_not_available` portait d'abord
  `P0002`, que PostgREST traduit en **500**. Il porte désormais `42501`, donc `403` — un exploitant
  n'ira pas chercher un incident là où le produit a simplement dit non.
- **Un contournement du contrôle d'accès est fermé.** `classify_message` ne vérifiait que le droit
  d'écriture sur l'affaire de destination : un membre pouvait classer **chez lui** un message qu'il
  n'avait pas le droit de lire, puis le lire en toute légitimité. Le classement exige désormais les
  **deux** droits — voir le message, écrire dans l'affaire —, et le refus est mesuré hors interface
  avec un vrai jeton. Le défaut existait depuis `CRM-055` ; c'est la spécification de l'écran qui
  l'a mis en évidence.
- **Le HTML d'un expéditeur n'atteint jamais le DOM.** Le corps d'un message est réduit en texte —
  scripts et styles retirés avec leur contenu —, ce qui ferme l'exécution de scripts, le chargement
  d'images distantes et le pistage à l'ouverture. L'absence de rendu HTML est figée par des tests.
- **La preuve de refus n° 9 devient concluante.** Elle mesurait jusqu'ici l'impossibilité de
  télécharger des objets **jamais déposés** — vrai aussi d'un bucket vide. Quatre objets sont
  désormais réellement déposés, et la pièce saine sert de témoin.

#### Corrigé

- **`daily_quota` valait zéro, donc interdisait tout envoi.** `CRM-053` l'avait créée
  `not null default 0` en écrivant qu'aucun consommateur n'existait ; dès qu'un consommateur a
  existé, ce zéro a interdit **tout** envoi à **toutes** les identités — mesuré au premier appel de
  la garde. `NULL` signifie désormais « aucun plafond », `0` garde son sens littéral, et les zéros
  jamais configurés sont convertis.
- **Trois défauts d'interface que seule l'observation pouvait montrer** (décision 328) : un bouton
  de flexbox qui refusait de rétrécir et débordait de son panneau en emportant son compteur hors de
  l'écran ; quatre classes d'espacement **inexistantes** — l'échelle du design system est fermée —
  qui disparaissaient sans erreur et donnaient trois panneaux de 1000 px ; une capture prise
  pendant la transition de la barre latérale.
- **Un refus de plus dans la console, retiré.** La timeline demandait les messages d'une card sur
  **toutes** les fiches, y compris sans session : chaque preuve d'interface anonyme y laissait un
  `401`. Elle ne les demande plus que si le fil porte réellement un courrier.
- **Le service journalisait un avertissement à chaque relève** dès qu'un dossier portait un
  caractère non ASCII (décision 329). La cause n'était pas le nom : c'est que l'arborescence était
  **recréée** à chaque passage, le serveur répondait « already exists », et la bibliothèque
  journalisait en tentant de décoder cette erreur en ASCII. La liste des dossiers est désormais lue
  avant toute création, et la souscription vérifiée séparément. Une erreur attendue à chaque
  passage finit par masquer celles qui ne le sont pas.
- **Une sonde IMAP qui ne savait pas encoder.** Le contrôle d'arborescence de `CRM-056` échouait
  dès qu'un dossier portait un caractère non ASCII : `imaplib` transmet le nom tel quel et le
  serveur l'attend en UTF-7 modifié. La sonde encode désormais comme la bibliothèque du produit.
- **Les types TypeScript versionnés rattrapent deux fonctions** livrées par `CRM-056` sans
  régénération. L'assertion qui fige la liste des fonctions exposées a joué — avec un chunk de
  retard, `scripts/verify-types.sh` n'appartenant pas au harnais global.

#### Documentation

- `docs/manual.md` gagne le chapitre **4.15**, « L'inbox : lire et trier le courrier reçu ».
- **INC-087 ouvert** : l'identité sortante seedée expédie depuis une adresse que le serveur de
  développement refuse au principal qui l'authentifie — mesuré. La correction appartient à
  `CRM-058`, qui soumettra réellement du courrier.

- **`CRM-056` tient ses trois preuves.** L'arborescence est vérifiée par un **client IMAP tiers**
  qui décode lui-même l'UTF-7 modifié, **observée dans Roundcube** avec ses vrais noms, et le
  renommage d'un track y déplace les trois niveaux d'un seul `RENAME`. Le message est **copié** et
  reste dans `INBOX`.
  Preuves : `scripts/verify-mail-dossiers.sh` **37/37**, **18 assertions** pgTAP, 3 scénarios
  `mail`, 2 captures observées. Compteurs : 28 fichiers SQL, 1861 assertions, 38 `mail`.

#### Corrigé

- **Les dossiers créés étaient invisibles pour l'utilisateur.** Un client de messagerie n'affiche
  que les dossiers **souscrits** : l'arborescence existait côté serveur, l'API la voyait, et
  personne ne la voyait à l'écran. `SUBSCRIBE` suit désormais chaque création et chaque renommage.
  Défaut trouvé par l'observation visuelle, et par elle seule (décision 326).

#### Corrigé

- **Le redémarrage de la pile était cassé, et c'était bloquant.** Le `migrations-runner` rejoue tout
  le répertoire à chaque démarrage ; les migrations 17 et 20 rétrécissaient le vocabulaire de
  `card_events`, et l'arrivée de `mail_received` les faisait échouer en `23514` — PostgREST
  n'aurait jamais démarré. Leur convergence ne s'applique plus que si le type qu'elles introduisent
  est absent. Deux migrations se disputaient en outre la signature d'une fonction ; une seule la
  déclare désormais (décision 325).

- **`CRM-056` avance : les messages sont rangés dans une arborescence IMAP réelle.**
  `mail_folder_map`, l'assainissement des noms, le chemin `CRM/<Track>/<Channel>/<Card>` et la
  création paresseuse sont livrés ; un vrai email a créé
  `CRM/Conseil & IA/Grands comptes/Audit sécurité applicative`. Le message est **copié**, jamais
  déplacé : retirer un message de la boîte de quelqu'un serait destructif. Un serveur à labels
  (Gmail) écarte le modèle de dossiers. Restent dus le renommage propagé et l'observation dans
  Roundcube, que la Definition of Done exige.
- **Une mesure a été corrigée par la suivante, et les deux sont écrites** : lu avec `imaplib`, un
  nom de dossier revient ré-encodé ; lu avec la bibliothèque que le produit emploie, il revient
  intact. Une sonde doit parler la même langue que le code (décision 324).

- **`CRM-055` est livrée : un email adressé à une card y est classé tout seul.** Les règles 1, 2
  et 4 du §4.4 sont en base, arrêtées à la première satisfaite. Une adresse se reconnaît à sa
  **forme et à son domaine**, et une card archivée ne reçoit pas — la filiation ne contourne pas
  ce refus. Le classement manuel exige le droit d'**écriture**, journalise son auteur, écrit une
  trace dans la timeline, et reste idempotent.
- **La règle 3 est désactivée**, comme la Definition of Done le prévoit : elle suppose des
  contacts. Son absence est figée par une assertion qui devra tomber à `CRM-060`.
  Preuves : `scripts/verify-mail-classement.sh` **22/22**, **20 assertions** pgTAP, **3 scénarios**
  d'API, un vrai email classé automatiquement. Compteurs : 27 fichiers SQL, 1843 assertions,
  469 scénarios d'API, 35 `mail`.

#### Corrigé

- **Deux preuves se croyaient propres** : elles retiraient l'événement de timeline qu'elles avaient
  créé, alors que `card_events` n'accorde aucune écriture à personne. Le refus était silencieux, et
  le scénario croyait nettoyer ce qu'il laissait derrière lui.
- **Un harnais mourait en silence** : une dégradation impossible à appliquer le faisait s'arrêter
  sous `set -e`, au milieu de sa section la plus importante. Elle est désormais rapportée.

- **`CRM-054` est livrée : un email réellement envoyé est relevé, dédoublonné, et ses pièces
  jointes analysées.** Les trois tables de l'ingestion naissent avec leur bucket **privé**, et
  aucune écriture n'est ouverte au client : un message est un fait reçu. La relève est
  **idempotente** — rejouée, elle n'ajoute rien —, une pièce EICAR est détectée `infected` par le
  vrai ClamAV, un PDF déclaré générique est typé **par son contenu**, et `../rapport.pdf` est
  assaini sans que le nom d'origine soit perdu.
- **La preuve de refus n° 9 est ACQUISE** : une pièce `infected` et une pièce `pending` ne se
  téléchargent ni anonymement, ni avec le jeton de l'administratrice. L'inventaire de couverture
  passe à « dix acquises, une à moitié, une absente ».
  Preuves : `scripts/verify-mail-ingestion.sh` **35/35** dont six dégradations, **26 assertions**
  pgTAP, **4 scénarios** d'API, **2 scénarios** `mail` dont un email réellement envoyé, `pytest`
  **114**. Compteurs globaux : 26 fichiers SQL, 1823 assertions, 466 scénarios d'API, 34 `mail`.

#### Corrigé

- **Une relève rejouée échouait** : `Prefer: resolution=ignore-duplicates` ne s'applique pas sans
  le paramètre `on_conflict`, et PostgREST rendait un `409`.
- **Un faux serveur de preuve rendait un verdict faux une fois sur trois** : il lisait le flux par
  un unique `recv` puis fermait, et le client recevait un `BrokenPipeError` en poursuivant son
  envoi. Un test qui échoue une fois sur trois est pire qu'un test absent.

- **`CRM-054` est spécifiée avant d'être écrite** : `docs/SPEC-mail-subsystem.md` §15, et une
  mesure y change le produit — un message externe soumis **sans authentification** est classé dans
  `Junk Mail`, pas dans `INBOX`. Un worker aveugle à ce dossier ne verrait jamais arriver un vrai
  message. Le seed surveillera les deux dossiers ; le défaut de la colonne reste `{INBOX}`, et le
  filtre anti-spam n'est pas désactivé pour faire plaisir aux preuves (décision 320).

- **`CRM-053` est livrée : une adresse d'expédition se déclare, et la connexion SMTP est
  réellement essayée.** `mail_outbound_identities` naît jumelle de la table des comptes entrants —
  mêmes politiques, mêmes privilèges, même chemin vers Vault, même catalogue de codes. Le seed
  démontre enfin le cas d'usage promis depuis le socle documentaire : Driss reçoit sur `bizdev@`
  et expédie depuis `contact@`.
- **Une identité par défaut existe toujours, et en déclarer une nouvelle DÉPLACE la marque** au
  lieu d'exiger qu'on retire l'ancienne. L'adresse d'expédition est vérifiée à l'enregistrement :
  c'est la seule donnée que le destinataire verra.
- **La preuve de refus n° 7 est désormais ENTIÈRE**, et la n° 6 porte ses deux tables. L'inventaire
  de couverture passe à « neuf acquises, une à moitié, deux absentes ».
  Preuves : `scripts/verify-mail-outbound.sh` **51/51** dont huit dégradations, **38 assertions**
  pgTAP, **7 scénarios** d'API, **5 scénarios** SMTP réels, `pytest` **83**. Compteurs globaux :
  25 fichiers SQL, 1797 assertions, 463 scénarios d'API, 32 scénarios `mail`.
- **`docs/manual.md` chapitre 4.13** : recevoir et expédier sont deux choses distinctes, et le
  quota déclaré n'est appliqué par rien tant que l'envoi n'est pas livré.

#### Corrigé

- **Un invariant arrivait après son gardien** : le trigger qui rabat l'identité par défaut était
  `AFTER`, si bien que l'index unique refusait la seconde identité avant tout rabattement. Il est
  `BEFORE`, et une assertion lit son type pour que la régression soit visible.

- **`CRM-053` est spécifiée avant d'être écrite** : `docs/SPEC-mail-subsystem.md` §14, et une
  mesure y change le contrat — Stalwart applique un **délai de pénalité de dix secondes** sur un
  échec d'authentification SMTP, si bien qu'un test réglé sur dix secondes rapporterait un mot de
  passe faux comme un `timeout`. Le diagnostic mentirait. Le test SMTP emploie trente secondes,
  dans une variable distincte de celle d'IMAP (décision 318).

- **`CRM-052` est livrée : une boîte de réception se déclare, son mot de passe est chiffré, et la
  connexion est RÉELLEMENT essayée.** `mail_inbound_accounts` naît avec ses deux index uniques
  partiels — un catch-all par espace, une boîte par personne —, deux politiques de lecture et
  aucune écriture directe : le seul chemin correct est une fonction qui met le mot de passe dans
  Vault au lieu de la table. `secret_id` est **révoquée en lecture** à toute personne connectée,
  administrateur compris ; seul `mail-sync` déchiffre, par une fonction réservée à `service_role`.
- **Le service ouvre une vraie session IMAP et écrit son verdict.**
  `POST /internal/v1/inbound-accounts/{id}/test` lit le compte, déchiffre, se connecte, liste les
  dossiers, et enregistre `status`, `last_error` et `last_checked_at`. `last_error` porte un
  **code stable**, jamais la phrase du serveur distant — laquelle peut contenir l'identifiant
  essayé ou une adresse interne, et finirait affichée puis capturée.
- **Les preuves de refus n° 6 et n° 7 sont ACQUISES**, après avoir été figées comme non
  satisfaisables depuis `CRM-013` et `CRM-014`. Les sept assertions qui figeaient l'absence sont
  **retournées, non retirées**, et l'inventaire de couverture passe de « sept acquises, quatre
  absentes » à « huit acquises, deux à moitié, deux absentes ».
  Preuves : `scripts/verify-mail-inbound.sh` **47/47** dont sept dégradations, **60 assertions**
  pgTAP dédiées, **11 scénarios** d'API avec les jetons réels, **6 scénarios** `mail` sans aucune
  substitution, `pytest mail-sync/tests` **70**. Compteurs globaux : 24 fichiers SQL, 1759
  assertions, 456 scénarios d'API, 27 scénarios `mail`.
- **`docs/manual.md` chapitre 4.12**, écrit d'après le produit réellement exécuté : ce que le
  produit garantit sur un mot de passe, qui voit quelle boîte, les six causes d'échec en français,
  et le fait qu'aucun écran ne permet encore de déclarer une boîte.

#### Corrigé

- **Une borne de tableau ne bornait rien** : `array_length('{}', 1)` rend NULL, et un `check` qui
  vaut NULL est réputé satisfait — un compte pouvait donc ne surveiller aucun dossier.
- **Recréer une boîte supprimée échouait** : le nom d'un secret Vault est unique, et le secret
  orphelin bloquait la création suivante avec un `23505` inexplicable. Il est désormais repris.
- **La section de non-complaisance d'un harnais pouvait rendre six faux verts** : une suite déjà
  rouge fait passer chaque dégradation pour « vue ». Un témoin exige maintenant que la suite soit
  verte avant la première dégradation.
- **`scripts/verify-mail-sync.sh` lançait son conteneur de profil `prod` sans les deux variables
  devenues obligatoires**, et trois de ses contrôles échouaient pour une raison qui ne les
  regardait pas. Le harnais de `CRM-051` a dénoncé le changement de `CRM-052` ; la révision se
  fait dans le même changement que la cause.

- **`CRM-052` est spécifiée avant d'être écrite** : `docs/SPEC-mail-subsystem.md` §13, dix
  sous-chapitres opposables rédigés **après mesure** sur la pile réelle — Vault refusé à
  `authenticated` dès le schéma, `service_role` seul à pouvoir déchiffrer, et six comportements du
  vrai Stalwart, dont le fait qu'un mot de passe faux et un compte inconnu rendent le même refus.
  `docs/SCHEMA.md` §12 gagne `last_checked_at` et ses deux index uniques partiels,
  `docs/PROD_MIGRATIONS.md` sa migration 22, `docs/DAT.md` §3.3 le contrat d'accès aux secrets, et
  `docs/JOURNAL.md` la décision 316. Aucune ligne de code n'accompagne ce changement : c'est le
  contrat que l'implémentation devra respecter.

- **`CRM-043` est terminée : « Modifier » et « Supprimer » sont enfin offerts par le fil.** L'écart
  tenait à une cause nommée — reconnaître *ses* commentaires suppose une session, donc INC-021 —,
  et cette cause a disparu avec `CRM-009`. Les deux boutons tertiaires apparaissent au survol **et
  au focus clavier**, la correction ouvre un champ qui reçoit le focus curseur **en fin de texte**,
  et la suppression demande une confirmation qui nomme l'irréversible dans le libellé de son
  action. Une ligne déjà supprimée n'offre plus rien : le trigger refuserait.
- **La comparaison à l'identifiant de session n'est pas un contrôle d'accès.** Elle évite d'offrir
  un geste voué au refus ; la règle reste tenue par la politique `UPDATE`. Le cas où l'écran se
  trompe est **affiché** : un `PATCH` filtré rend `200` et zéro ligne, et l'écran le dit au lieu de
  montrer une modification qui n'a pas eu lieu.
  Preuves : `scripts/verify-commentaires.sh` **71/71**, `e2e/ui/commentaires-gestes.spec.ts`
  **5 scénarios sans aucune substitution** — session réelle, écriture par l'écran, relecture par
  l'API —, `npm run test:unit` **585**, et cinq captures nouvelles observées une à une.

#### Corrigé

- **Le fil se vidait entièrement le temps d'une relecture, et une capture seule le montrait.**
  Après une publication, une correction ou une suppression, `recharger()` rejouait tout l'effet :
  état de chargement, canal de temps réel retiré puis recréé. Toute la conversation disparaissait
  une seconde, et une reconnexion était payée à chaque écriture. La relecture ne touche plus au
  canal, et l'état de chargement n'est posé que lorsqu'il n'y a rien à montrer (décision 315).
- **Un commentaire supprimé pouvait réapparaître.** Deux lectures en vol revenaient dans le
  désordre et la plus ancienne écrasait la plus récente. Le rang de garde est désormais pris **par
  lecture** et non par abonnement.
- **Publier au clavier renvoyait l'utilisateur en haut de la page.** « Publier » devient désactivé
  dès que le brouillon est vidé, et le navigateur rendait alors le focus au `body`. Le champ de
  composition le reçoit désormais, prêt pour le message suivant ; sur un refus, en revanche, le
  focus ne bouge pas — l'éloigner du message d'erreur serait pire.
- **Une preuve clavier verte montrait un bouton sans anneau de focus.** Elle atteignait la cible
  par `focus()`, que Chromium ne considère pas comme un focus visible ; elle presse `Shift+Tab`.
- **Un échec de `scripts/verify-commentaires.sh` était illisible** : le journal cité était effacé
  par le `trap` du script lui-même. Les journaux d'échec survivent sous `e2e/output/` et leurs
  dernières lignes sont imprimées.
- **Le compteur `SCENARIOS_UI` du harnais global était resté en arrière** : 145 attendus, 152
  livrés — sept scénarios de droits fins ajoutés sans révision dans le même changement. Porté à
  **157** avec les cinq scénarios de cette livraison. `SCENARIOS_MAIL` souffrait du même mal —
  16 attendus, 21 livrés par `CRM-051` — et passe à **21** : le harnais global était rouge par
  construction.
- **`npm run test:unit` échouait au hasard** : le délai par défaut de Vitest, 5 s, était atteint
  sous la charge de la pile Docker par un rendu qui coûte 0,1 s à vide. Le plafond passe à 20 s,
  sans qu'aucune assertion soit assouplie.

#### Ajouté

- **`CRM-051` est livrée : le service `mail-sync` existe, tourne et se prouve.** Le conteneur est
  déclaré dans l'assemblage **commun**, donc identique en développement et en production : image
  `python:3.13.13-slim-bookworm` épinglée, utilisateur `10001` non privilégié, racine en lecture
  seule, capacités Linux retirées, `no-new-privileges`, **aucun port publié** et volume nommé pour
  le seul état opérationnel. `./runDev.sh` amorce son jeton — y compris sur un `.env` antérieur à
  l'unité — et `./runDev.sh --withLog mail-sync` suit réellement ses journaux.
  Preuves : `pytest mail-sync/tests` **40/40**, `scripts/verify-mail-sync.sh --contre-epreuve`
  **64/64**, `npm run e2e:mail` **21/21**. La reprise est prouvée sur le vrai conteneur — un UUID
  écrit par l'API interne survit à `stop`/`start`, `boot_count` passe de *n* à *n+1* et `boot_id`
  change. Les workers IMAP et SMTP annoncent `waiting_for_configuration` : l'unité ne simule
  aucune synchronisation.
- **Un refus de configuration ne peut plus publier le secret qu'il refuse.** `ValidationError`
  reproduit la valeur fautive dans son texte **et** sur `__context__` ; le chargement passe donc
  par `load_settings`, qui ne conserve que le nom de la variable et la règle, et lève son refus
  hors du gestionnaire d'exception. Le processus rend `78` après une unique ligne `CRITICAL`,
  sans ouvrir de socket ni créer d'état (décision 313).
- **`CRM-005` est terminée : le cul-de-sac du workflow par défaut est comblé.** La transition
  `Réalisation en cours → Perdu` est déclarée, avec commentaire exigé comme les quatre autres
  sorties vers Perdu — INC-003 close. Le graphe passe de dix à **onze** arêtes, la copie dérivée
  l'hérite, et il a été **relu en entier** : seules `Livré` et `Perdu` n'ont pas de sortie, et les
  deux sont justifiées par leur issue.
- **Douze preuves figeaient l'ABSENCE de cette transition et vérifient désormais sa PRÉSENCE.**
  `scripts/verify-workflows.sh` prouvait en permanence que « le point ouvert n° 1 est tenu » : une
  absence prouvée ne se distingue plus d'une règle, et c'est ce qui rendait l'oubli durable. Quatre
  harnais, trois suites Playwright, une fixture pgTAP et quatre paragraphes de spécification sont
  retournés (décision 314).
- **`CRM-012` obtient enfin sa preuve d'interface, neuf unités après l'avoir nommée comme
  manquante.** INC-021 bloquait toute vérification visuelle des droits fins : sans écran de
  connexion, la webapp restait anonyme, et un droit fin est invisible à qui n'a déjà aucun accès.
  INC-021 étant close depuis `CRM-009`, `e2e/ui/droits-fins.spec.ts` livre **7 scénarios verts** :
  Farida Nowak, connectée au clavier, ne voit pas le track que son droit fin ferme ; Camille Aubert
  **porte la même ligne `access = 'none'`** et voit pourtant les quatre tracks. Saisir l'adresse du
  track fermé rend « Track introuvable », sans révéler qu'il existe. Six captures observées, dont
  les quatre paliers.
- **Deux limites de `CRM-012` étaient périmées et sont levées** : `app.can_read_card` a été livrée
  par `CRM-040`, et les politiques des tables d'identité par `CRM-022`. Il ne reste que la preuve
  de refus n° 7, qui attend `mail_inbound_accounts` en `CRM-052`.
- **INC-085 est ouverte, et c'est cette preuve d'interface qui l'a trouvée.** Un droit fin de
  channel **accordé** sous un track fermé est rendu par l'API mais inatteignable à l'écran : la
  barre d'onglets ne liste les channels qu'une fois un track ouvert. Un droit **retiré** est
  correctement observable, un droit **accordé** ne l'est pas. Ni défaut de RLS, ni masquage : une
  surface manquante. Consignée avec ses trois options, non résolue.
- **`./runDev.sh` rappelle les identifiants de développement au démarrage.** Les trois comptes
  seedés et leur mot de passe commun, les trois boîtes mail, puis l'administration de PostgreSQL,
  Stalwart, MinIO et de l'API interne de `mail-sync`. Le mot de passe des comptes est lu dans
  `supabase/seed/apply-seed.sh` — seule source de vérité, jamais recopiée. Le rendu vit dans
  `scripts/lib/env.sh` afin d'être prouvé **sans démarrer la pile** : `scripts/verify-scripts.sh`
  passe de **84** à **104** contrôles.
- **Un `.env` amorcé avant une unité n'est plus un cul-de-sac.** `env_ensure_dev_completions`
  complète les variables introduites depuis : secret connu tiré au hasard, défaut du gabarit
  recopié, valeur `CHANGE_ME_` laissée à l'humain. Une valeur déjà renseignée n'est jamais
  réécrite.

- **`CRM-051` possédait son contrat stable avant code.** `mail-sync` est un service Python commun,
  non publié et sans clé `service_role` tant qu'il ne consomme aucune donnée. Santé minimale,
  statut Bearer, checkpoint strictement dev, état opérationnel atomique et journaux JSONL bornent
  une preuve réelle d'arrêt/redémarrage. Python 3.13.13, FastAPI 0.139.2, Uvicorn 0.51.0 et
  Starlette 1.3.1, Pydantic Settings 2.14.2 sont épinglés. IMAPClient 3.1.0 est choisi pour les futures unités
  IMAP mais n'est pas installé avant son premier usage. La preuve API emploie HTTPX2 2.7.0,
  exigé par le TestClient. Starlette 1.6.0, publiée le 8 août, se bloque elle aussi sur le lifespan
  dans cet environnement ; la dernière 1.3.1 éprouvée entre et sort correctement.
- **INC-080 est close et `CRM-050` est entièrement terminée.** Les harnais historiques restaurent
  désormais les migrations par le runner complet et synchrone, jamais par une liste de suffixes.
  Les dix preuves qui avaient révélé l'interférence passent sur la même pile : migrations
  **25/25**, authz **35/35**, cards **46/46**, board **56/56**, refus **21/21**, commentaires
  **46/46**, liste **54/54**, formulaire **27/27**, webapp **42/42** et seed **69/69**. La campagne
  qui suit reste verte à **1698 SQL**, **444 API** et **145 UI**, console Chromium silencieuse.
  L'infrastructure mail est simultanément reprouvée **84/84**, sa contre-épreuve produit les
  **6 anomalies** attendues et les **16** parcours mail réels passent. Le méta-harnais final rend
  **28/28**, rapport HTTP réel et restauration SQL/API compris.
- **INC-061 est close sans affaiblir les comptes du seed.** Le harnais cards retire désormais son
  jeu d'essai avant SQL/API/UI et mesure l'absence de résidu. Sa première campagne complète a
  reproduit les deux faux rouges historiques ; la seconde rend **46/46**, dont **1698 SQL**,
  **444 API** et **145 UI** avec console stricte.
- **`CRM-022` livre les identités d'équipe et les memberships sûrs.** Sept politiques rendent au
  membre son workspace, ses appartenances et les profils de ses collègues ; seul l'admin gère les
  rôles, et une contrainte différable protège le dernier administrateur jusque dans le cas zéro
  membre. Le profil propre n'expose que nom/avatar. La suppression d'un compte conserve sa parole
  par `ON DELETE SET NULL`. En-tête, board, liste, commentaires et timeline rendent noms et avatars
  par relations embarquées, sans UUID ni requête par ligne. Preuves : pgTAP dédié **84/84**, API
  **5/5** plus **2/2** refus dernier admin, UI réelle avec quatre captures et console silencieuse,
  harnais ciblé **23/23** après sept dégradations ; campagne globale **23 fichiers / 1698
  assertions**, **444 API**, **145 UI**, **16 mail**, **564 unitaires**, quatre compilations et
  méta-harnais **28/28**. Invitation et écran d'administration restent à `CRM-070`.
- **Le méta-harnais ne dépend plus d'un ancien plan pgTAP ni d'un arbre Git propre.** Ses
  dégradations trouvent structurellement `plan(N)` et sa restauration compare au snapshot reçu.
  Le défaut découvert sur CRM022 faisait passer à tort plan tronqué et erreur SQL sans les avoir
  injectés ; les six contre-épreuves mordent de nouveau avant restauration complète.
- **`CRM-019` livre le remappage atomique du workflow d'un channel entier.**
  `change_channel_workflow(channel_id, workflow_id, step_mapping, discard_field_values)` reçoit un
  tableau JSON dont les sources doivent égaler exactement les étapes occupées, accepte les
  regroupements plusieurs-vers-une, inclut les cards archivées et en corbeille et refuse toute
  perte de réponse sans opt-in. La migration 20 rend la clé composite différable mais initialement
  immédiate ; la RPC seule la diffère, verrouille le lot, remappe toutes les cards et force la FK
  avant de rendre. Chaque card écrit un unique `workflow_changed`, distinct de `moved` et
  `channel_changed`. La timeline ferme INC-077 selon la décision 298 : « Dossier changé » et
  « Workflow modifié » vivent dans la famille « Organisation ». Preuves froides : suite dédiée
  **59/59**, API **14/14**, harnais **23/23** avec course réelle et six dégradations ; global
  **22 fichiers / 1612 assertions**, **439 API**, **144 UI** à console stricte, **16 mail**,
  **532 unitaires**, quatre compilations, méta-harnais **28/28** et pile **55/55**.
- **`CRM-018` remplace le tableau de champs exigés par une relation à deux clés étrangères.**
  `workflow_transition_required_fields (transition_id, field_id)` garantit les deux parents, leur
  appartenance au même workflow et les deux suppressions en cascade. La migration 19 reprend les
  anciens tableaux effectifs, refuse les UUID morts et les croisements de workspace, recense puis
  écarte les anciennes exigences dérivées inertes. `move_card`, `copy_workflow_to_track`, le seed,
  les types attendus et les preuves historiques sont révisés ensemble. La copie remappe aussi
  les sept champs, les quinze règles et l'exigence, puis conserve l'empreinte SHA-256 canonique de
  la source afin de détecter jusqu'à ses suppressions. Le seed exerce les champs dérivés et porte
  désormais 21 valeurs sur 11 cards. Preuve froide : 21 fichiers / 1553 assertions pgTAP, 425
  scénarios API, 144 UI à console stricte, 16 mail, 531 unitaires et quatre compilations. Une copie
  utilisateur supplémentaire n'est plus supprimée au nom de la convergence : les états ambigus
  sont refusés. La reprise exceptionnelle d'une ancienne fixture refuse également de cascader une
  timeline utilisateur : seule l'absence d'événement ou l'unique `created` technique sans acteur
  autorise la reconstruction.
- **La preuve anonyme exhaustive cesse d'oublier des tables métier.** `card_comments`,
  `card_events` et la nouvelle liaison rejoignent l'inventaire : quinze tables seedées sont
  d'abord constatées non vides par la clé de service, puis rendues `200` / `[]` à l'anonyme. Le
  harnais associé passe à 52 assertions, 40 scénarios et 48 politiques nommées ; son ancien compte
  de neuf cards est également ramené aux quatorze du seed courant.
- **`CRM-017` porte l'ordonnancement applicatif dans `pg_cron`.** La migration 18 installe le
  heartbeat privé, ferme schéma, relations et fonction aux rôles API, et converge vers un unique
  job nommé sans changer son `jobid`. La suite dédiée compte 48 assertions et le harnais éprouve
  passage réel, réparation et ACL. Après reset froid, le harnais ciblé rend 14/14 et la campagne
  globale 1553 SQL, 425 API, 144 UI à console stricte, 16 mail et 531 unitaires ; l'unité est close.

- **`CRM-016` livre les fonctions edge de bout en bout.** Le service commun `functions` épingle
  Supabase Edge Runtime 1.74.2, monte `supabase/functions/` en lecture seule, ne publie aucun port
  et crée un worker `oneshot` borné pour chaque invocation. Kong protège
  `/functions/v1/`, recharge sa configuration grâce à une révision déclarative et exécute la
  fonction sans effet `example` avec le JSON exact. Le routeur refuse les noms invalides ou
  absents, ne transmet que les trois variables Supabase nécessaires et ne reçoit jamais
  `JWT_SECRET`. Après remise à zéro froide : Edge **13/13**, pile **55/55**, scripts **80/80**,
  harnais global **28/28** — 19 fichiers / 1405 assertions pgTAP, **416 API**, **144 UI** sans
  avertissement, **16 mail**, **531 Vitest**, quatre compilations et rapport HTTP 200. La relecture
  différée des journaux reste vide ; seed et captures sont inchangés. INC-007 est close.
- **Le déplacement connecté attend désormais son succès backend avant la relecture.** Le board
  place la card optimistement ; le parcours Chromium pouvait donc interroger PostgREST avant le
  retour de `move_card` et produire un faux rouge. Il attend maintenant la région live « Affaire
  déplacée » que l'utilisateur reçoit seulement après la réponse réelle. Le scénario ciblé puis
  les **144 parcours UI** complets passent avec console stricte.

- **`CRM-015` livre le secret de build npm facultatif.** `NPM_CA_FILE` est un chemin PEM absolu
  fourni par l'environnement, validé avant Docker et transporté comme secret BuildKit vers
  `npm_ca`; absent, vide ou omis d'un ancien `.env`, `/dev/null` rend l'assemblage inerte. Deux
  builds sans cache exercent les branches active et inactive ; l'image finale ne contient ni
  secret, ni `cafile`, ni `.npmrc` non vide. `./runDev.sh` aboutit réellement dans les deux
  configurations. Preuves : scripts **80/80**, pile **50/50**, webapp **42/42**, harnais **28/28**
  dont UI **144/144** sans avertissement. Aucun certificat versionné, aucune opération de
  production ; INC-032 et INC-042 sont closes.

- **`CRM-008` est close sur une base froide et depuis le vrai shell WSL.** Le harnais refuse
  désormais `npm.exe`, résout Node **v24.14.1** / npm **11.11.0** dans les installations NVM
  locales avant toute mutation et éprouve ce choix dans quatre environnements isolés. La garde
  couvre désormais les **22 harnais** Node/npm autonomes, preuve statique comprise (**5/5**).
  Son résumé SQL n'affiche plus trois fichiers en dur : il extrait et vérifie **19 fichiers / 1405
  assertions**. La publication réelle attend son annonce de succès avant la relecture API, et
  Playwright ne produit plus le conflit `NO_COLOR` / `FORCE_COLOR`. Rejeu complet : **28/28**, API
  **410**, UI Chromium **144** avec console navigateur et sortie sans avertissement, erreur ni
  `pageerror`, mail **16**, Vitest **525**, quatre compilations et rapport HTTP **200**, puis état
  SQL et RLS restauré. INC-083 et INC-084 sont closes.

- **`CRM-009` est livrée de bout en bout.** Quatre gabarits transactionnels français sont servis
  à GoTrue par le Caddy interne commun `auth-templates`; invitation et récupération sont validées
  sur leur contenu SMTP réel, et un repli anglais provoqué est explicitement refusé. Le parcours
  destinataire ouvre Inbucket dans Chromium, lit et clique l'action réellement contrastée, puis
  constate la session GoTrue dans `sessionStorage`, l'URL nettoyée et `localStorage` vide. Preuves :
  `verify-auth` **62/62**, suite d'authentification **8/8**, suite UI complète **144/144**, console
  sans avertissement, erreur ni `pageerror`. INC-016 est close.
- **Le service de gabarits est inclus dans la santé de la pile.** `verify-stack.sh` contrôle
  désormais exhaustivement les 16 services persistants, les 3 tâches one-shot et les 10 services
  réservés au développement : **50/50**. La garde de lancement refuse aussi avant Docker toute
  divergence entre `SITE_URL`, l'origine Vite réellement publiée et les redirections autorisées ;
  `verify-scripts.sh` rend **61/61**.
- **Un favicon SVG de marque est servi explicitement.** La requête implicite et bruyante de
  Chromium vers `/favicon.ico` disparaît ; le build reste en quatre chunks (maximum 477,86 kB),
  les **525 tests unitaires** et les **144 scénarios UI** passent.

- **Les décisions du responsable restées hors de `main` sont réinsérées** — les dix-huit entrées
  que la branche `claude/happy-goldberg-qt5vfi` retenait seule, dont cinq arbitrages explicites,
  reprennent leur place dans `docs/JOURNAL.md` sous les numéros 249 à 266, texte inchangé. La
  renumérotation était contrainte : les deux lignes avaient donné les numéros 235 à 252 à des
  sujets différents. La correspondance vit dans `docs/ARBITRAGES.md` (fusionnée depuis l'ancien
  `docs/ARBITRAGES_RECUPERES.md` le 2026-08-15). Depuis cette récupération, les fonctions edge sont closes et les mises en œuvre
  `pg_cron` / table de liaison étaient écrites mais attendaient leur preuve froide ;
  `change_channel_workflow` restait alors à livrer. Ces trois suites sont désormais closes dans
  les entrées `CRM-017` à `CRM-019` ci-dessus.

- **Passe de cohérence : les décisions du responsable sont propagées dans tout le documentaire** —
  six unités créées (`CRM-009`, `CRM-015` à `CRM-019`), `CRM-031` et `CRM-035` **rouvertes**,
  `CRM-051` amputée de son `scheduler`. `docs/MASTER_PLAN.md` insère `CRM-009` entre `CRM-007` et
  `CRM-008` ; `docs/DAT.md` passe à `pg_cron` et accueille `edge-runtime` ; `docs/SCHEMA.md` §9
  nomme `change_channel_workflow` et §3 la table de liaison décidée ; `docs/SPEC-auth.md` §4.1 et
  `docs/PROD_MIGRATIONS.md` §7 encadrent le chemin d'administration de GoTrue ; `README.md` §10,
  `docs/manual.md` chapitre 17 et `.env.example` sont alignés. Seize entrées du registre reçoivent
  leur arbitrage et INC-005 est close. **Aucune ligne de code n'est modifiée** : les mises en œuvre
  décidées restent dues, chacune rattachée à son unité.

#### Corrigé

- **`scripts/verify-commentaires.sh` échouait sur tout hôte où Playwright résout son navigateur.**
  Il imposait `PLAYWRIGHT_CHROMIUM_PATH=/opt/pw-browsers/chromium` **par défaut**, un chemin propre
  à un seul environnement ; la variable redevient une porte que l'hôte ouvre, comme
  `e2e/playwright.config.ts` le documente. Il exigeait en outre **1250** assertions pgTAP globales,
  chiffre que toute unité ultérieure dément : c'est désormais un plancher, le compte propre à
  l'unité restant exigé à l'exactitude.

- **Le socle `mail-sync` n'ajoute plus de lifespan applicatif**, conformément à
  `docs/SPEC-mail-subsystem.md` §12.3, que le code ne suivait pas encore. Le motif invoqué par la
  décision 312 — un blocage de `TestClient` sous Starlette 1.3.1 — **ne se reproduit pas** : mesuré,
  une application munie d'un lifespan entre et sort en 23 ms. Le motif retenu est celui qui tient
  seul : aucune ressource asynchrone n'est ouverte par cette unité. L'état est donc ouvert dans
  `create_app`, avant l'écoute ; `ready` est vrai, ou l'application n'existe pas (décision 313).
- **Deux preuves du service se contredisaient et l'une ne pouvait pas passer.** Le contrôle
  d'en-têtes exigeait à la fois que `X-Request-ID` reprenne l'identifiant fourni par l'appelant et
  qu'il soit un UUID. Seuls les appels sans identifiant en reçoivent un.

- **INC-023 est arbitrée : chaque harnais naît avec son sujet.** Le responsable retient l'option 2
  (décision 277) : `CRM-008` couvre les commandes exécutables de son périmètre ;
  `pytest mail-sync/tests` appartient exclusivement à `CRM-051`. `e2e:mail`, déjà réel depuis
  `CRM-050`, reste la preuve des protocoles ; l'aller-retour du produit reste dû par `CRM-054` et
  `CRM-058`. Aucun projet vide n'est créé et aucune preuve n'est comptée deux fois.

- **`CRM-002` est de nouveau close : la garde de ports n'a plus d'angle mort sur un Linux
  minimal.** Après `ss` puis `netstat`, elle lit `/proc/net/tcp` et `/proc/net/tcp6`, convertit les
  ports hexadécimaux sans extension awk et ne retient que `LISTEN`. La preuve force ce chemin,
  retrouve une socket réellement ouverte puis ne retrouve plus son port après fermeture :
  `verify-scripts.sh` **64/64**. INC-044 est close.

- **Le parcours de connexion est rattaché à `CRM-009`, non à `CRM-011`** — `docs/SPEC-auth.md` §9
  l'avait rattaché « selon l'option la plus étroite », c'est-à-dire l'option 1 des trois soumises,
  alors que le responsable avait retenu l'option 2, une unité dédiée (décision 253, INC-021). Le
  comportement livré est conforme et **inchangé** ; seuls le rattachement et la traçabilité sont
  corrigés, dans `docs/SPEC-auth.md`, `docs/DAT.md` §3.1 et `docs/BACKLOG.md`. Les commentaires
  `@spec` du code et les `@verifies` des preuves sont maintenant repris sous `CRM-009`.

#### Supprimé

- **Les quarante et une branches `claude/happy-goldberg-*` sont supprimées** d'`origin`, sur
  instruction du responsable : leur existence violait `CLAUDE.md` §13, qui impose de travailler sur
  `main` exclusivement. Quarante ne portaient que des réimplémentations parallèles d'unités que
  `main` porte déjà sous ses noms retenus. `docs/BRANCHES_SUPPRIMEES.md` conserve l'inventaire, le
  détail des vérifications et les empreintes des têtes, qui rendent une restauration possible tant
  que le ramasse-miettes d'`origin` n'est pas passé. Aucun code applicatif n'est modifié.

- **Le parcours utilisateur authentifié est livré** — écran `/connexion`, retour à la page
  demandée, restauration de session limitée à l'onglet, identité et déconnexion dans l'en-tête.
  Six scénarios Playwright sans substitution prouvent les gestes réels : commentaire publié et
  relu par l'API, déplacement d'une card d'essai et étape relue, refus du `viewer` sur les deux
  actions sans perte du brouillon ni de la position. `localStorage` reste vide. Les cinq nouvelles
  captures d'application de `CRM-011` ont été observées aux quatre paliers et en session chargée.
- **INC-021 et INC-022 closes.** `CRM-011`, `CRM-041`, `CRM-043` et `CRM-044` passent `[x]` ; les
  réponses substituées de leurs suites historiques restent utiles aux états rares mais ne sont
  plus la seule preuve d'un écran chargé.
- **Spécification du parcours utilisateur authentifié** — reprise de `CRM-011`,
  `docs/SPEC-auth.md` §9, écrite avant le code. L'écran de connexion est rattaché à l'unité qui
  porte déjà connexion et déconnexion ; la session est limitée à `sessionStorage`, avec repli
  mémoire, jamais au `localStorage`. La preuve exigée va jusqu'aux vraies actions du chunk 3 :
  commentaire publié et card déplacée depuis l'interface, effets relus par l'API, plus le refus du
  `viewer`. INC-021 et INC-022 portaient l'arbitrage désormais clos par les preuves ci-dessus.

- **Spécification de l'infrastructure mail de développement** — `CRM-050`,
  `docs/SPEC-mail-subsystem.md` §11, écrite **après mesure sur des conteneurs réellement démarrés**
  et avant toute ligne de code. L'unité tenait en quatre lignes de backlog ; le document dit
  désormais quelles images sont épinglées, où chacune est déclarée et pourquoi, quels ports sont
  publiés, quels domaines et quelles boîtes existent, par quel mécanisme réel elles sont créées, et
  par quelles preuves l'unité se ferme.
- **Trois pièges de Stalwart payés avant d'être écrits** (`docs/JOURNAL.md` décision 235) : une
  liaison `[::]` **tue le serveur en silence** sur un conteneur sans IPv6, le traceur fichier
  échoue tant que son répertoire n'existe pas, et un principal créé sans rôle s'authentifie puis
  refuse toute commande sans rien renvoyer au client.
- **ClamAV est déclaré là où il est exercé** (`docs/JOURNAL.md` décision 236) : l'overlay de
  développement, son unique consommateur — l'ingestion des pièces jointes — arrivant à `CRM-054`.
  Son passage dans l'assemblage commun est inscrit comme opération due dans
  `docs/PROD_MIGRATIONS.md` §4, plutôt que d'imposer à la production un service que rien n'appelle.
- **`CRM_INBOUND_DOMAIN` converge avec le seed** (`docs/JOURNAL.md` décision 237) :
  `crm.p2enjoy.test`, et non plus `crm.exemple.tld`. Les deux valeurs divergeaient depuis l'origine
  sans que rien ne les compare — à partir de `CRM-050`, une divergence rendrait la boîte système
  incapable d'attraper les seules adresses que le produit génère.
- **L'infrastructure mail de développement est livrée** — `CRM-050`. `./runDev.sh` démarre
  désormais **Stalwart** (vrai serveur IMAP/SMTP, ports 1143, 1025 et 1587), **Roundcube**
  (webmail de contrôle, http://localhost:8080), **ClamAV** (`clamd` sur 3310) et un service jetable
  qui provisionne les boîtes. Inbucket est **conservé** pour les emails transactionnels : les deux
  serveurs ne servent pas le même usage.
- **Le démarrage mail est déterministe et son journal reste propre après usage réel.** Stalwart
  importe un bundle webadmin local versionné au lieu d'une release GitHub `latest`, écrit ses
  réglages modifiables par l'API, désactive ARC/DKIM dans le serveur local sans clés de production,
  et refuse avant Docker un domaine catch-all divergent du seed. Preuves sur volume neuf :
  `runDev.sh` vert, `verify-mail-infra.sh` **84/84**, `e2e:mail` **16/16**, puis zéro
  `WARN`/`ERROR`. INC-079 est close.
- **Trois boîtes, créées par la véritable API de gestion de Stalwart** et non par une écriture dans
  son magasin : `systeme@crm.p2enjoy.test` — boîte système, **catch-all** de tout le domaine des
  cards —, `admin@p2enjoy.test` et `bizdev@p2enjoy.test`. Le provisionnement est **convergent** :
  rejoué, il rétablit les attributs sans dupliquer ni détruire un message. Farida Nowak (`viewer`)
  n'a pas de boîte, et c'est délibéré (décision 239).
- **Le catch-all est prouvé de bout en bout, hors interface** : un message soumis en SMTP
  authentifié à une adresse de card **jamais déclarée** est accepté, remis dans la boîte système et
  relu par IMAP avec son `Message-ID`, son sujet et son destinataire intacts.
- **Le projet Playwright `mail` est déclaré**, pour la première fois — `npm run e2e:mail`,
  **16 scénarios verts**. Il était annoncé par `README.md` §7 et laissé vide par `CRM-008` faute de
  sujet (INC-023). Il ne parle qu'aux serveurs : ni build, ni `webServer`. **Aucune bibliothèque
  IMAP ou SMTP n'est ajoutée au dépôt** — les clients sont écrits sur une socket `node:net`, et le
  choix d'une bibliothèque pour `mail-sync` reste ouvert pour `CRM-051` (décision 238).
- **ClamAV est prouvé opérant, pas seulement vivant** : `zINSTREAM` de la chaîne de test EICAR rend
  `stream: Eicar-Test-Signature FOUND`, et une contre-épreuve sur un contenu anodin rend `OK`. Un
  `PONG` prouve qu'un processus écoute, pas qu'il sait détecter.
- **Test unitaire dédié sur la configuration du serveur** — `stalwart/config.test.ts`, 24
  assertions, dont deux payées par une panne réelle : une régression sur la liaison `[::]` rend la
  pile silencieusement morte, et c'est le seul contrôle capable de l'attraper sans démarrer quoi
  que ce soit. `npm run test:unit` : **523 tests** sur l'état courant.
- **Harnais de preuves rejouable** `scripts/verify-mail-infra.sh` : **84 contrôles**, et **non
  complaisant** — cinq dégradations posées sur une **copie** produisent 6 anomalies.
- **Vérification visuelle observée** : `docs/captures/CRM-050/`, trois images regardées une à une.
  La boîte système y montre les messages que le catch-all a captés.
- **Preuve à froid, après destruction complète** : cluster et **tous** les volumes détruits — le
  RocksDB de Stalwart compris —, la pile remonte en **33 secondes**, les seize services sont sains,
  et les deux domaines et trois boîtes sont recréés sans aucune intervention.
- **INC-080, consignée et non résolue**, en deux points. D'abord, quatre garde-fous périmés,
  mesurés **à froid** donc réels : `verify-authz.sh`, `verify-cards.sh`, `verify-board.sh` et
  `verify-preuves-refus.sh` comptent neuf cards là où `CRM-046` en a livré quatorze, et
  `verify-commentaires.sh` cherche un composant que `CRM-044` a dissous. Ensuite, et c'est le point
  le plus important : **le rejeu séquentiel des harnais dégrade l'environnement qu'il mesure** —
  `verify-seed-demo.sh` rend 2 anomalies en séquence et **aucune** seul, et le conteneur de
  migrations finit `exited (3)` sur un `deadlock`. Un balayage global n'est donc pas une mesure de
  l'état du dépôt, ce qui rend suspecte toute livraison antérieure annonçant « les vingt-trois
  harnais rejoués ». Aucun de ces points ne vient de `CRM-050`, qui ne touche ni table, ni
  politique, ni seed.
- **INC-079 close** : la console Stalwart distante et mouvante est remplacée par une page locale ;
  l'API de gestion et Roundcube conservent leurs rôles respectifs. Le démarrage à froid et le
  journal après protocoles sont prouvés sans avertissement.
- **Spécification du manuel utilisateur du chunk 3** — `CRM-047`, `docs/SPEC-manual.md`, écrite
  **après mesure sur la pile réelle** et avant toute correction. L'unité tenait en une ligne de
  backlog ; le document dit désormais quelle unité vit dans quel chapitre, ce qu'un chapitre doit
  satisfaire, où vivent les chiffres, ce que « captures renouvelées » exige, et par quelles preuves
  l'unité se ferme.
- **La dérive du manuel est chiffrée : treize écarts**, chacun avec sa mesure
  (`docs/SPEC-manual.md` §6). Quatre affirmations ont été rendues fausses par une unité
  **ultérieure** à celle qui les avait écrites, deux chiffres l'ont été par `CRM-046`, un libellé
  cité n'existe pas dans le produit — « Affaire introuvable » là où l'écran dit « Card introuvable »
  —, et un chapitre promis par le sommaire n'était écrit nulle part.
- **INC-077, consignée et non résolue** : `card_events.type` admet neuf valeurs, le fil en sait
  nommer huit. `channel_changed`, écrit par `CRM-045` et présent deux fois dans la base, s'affiche
  « Événement » — un fait dont le fil ne dit pas lequel. Le comportement reste inchangé ; trois
  questions sont nommées pour l'arbitrage (décision 232). L'écran n'est **pas** modifié : le manuel
  dit désormais ce que le fil montre réellement.
- **Le manuel utilisateur du chunk 3 est à jour du produit exécuté** — `CRM-047`, `docs/manual.md`.
  Douze écarts refermés : les affaires ont **trois** écrans et non aucun, un déplacement **laisse**
  une trace et **a** son écran, la fiche affiche « **Card introuvable** » et porte son fil, et
  `CRM-045` n'est plus rangé parmi ce qui n'est pas livré.
- **Un chapitre qui manquait est écrit** — §4.11, « Ranger une affaire dans un autre dossier ».
  `CRM-045` était promis par le sommaire et n'existait nulle part dans le document.
- **Annexe A, mesurée** : les vingt et un volumes de l'espace de démonstration vivent désormais dans
  une table unique, comparée à la base à chaque vérification. La prose des chapitres n'écrit plus
  aucun nombre mesurable.
- **Preuve d'interface dédiée** `e2e/ui/manuel.spec.ts` : **9 scénarios**, dont huit exercent les
  huit adresses citées par le manuel **en visiteur anonyme réel, sans aucune substitution**, et
  exigent le libellé **exact** promis au lecteur. Le neuvième **mesure** INC-077.
- **Harnais de preuves rejouable** `scripts/verify-manual.sh` : **105 contrôles**, et **non
  complaisant** — cinq dégradations posées sur une copie du manuel produisent six anomalies.
- **INC-078, consignée et non résolue** : quatre harnais du chunk 3 n'apparaissent dans aucune liste
  du `README.md`. Corriger quatre lignes appartenant à quatre autres unités mêlerait quatre sujets à
  un commit qui n'en traite qu'un.

#### Corrigé

- **Le chargement initial de la webapp repasse sous le seuil Vite sans relever ce seuil.**
  `RouteTrack` et `RouteCard` sont chargées à la navigation avec un squelette accessible : le
  chunk initial passe de **530,59 kB** à **477,86 kB**, trois chunks métier sont séparés et le
  build n'écrit plus d'avertissement. Les **525 tests unitaires** et les **144 scénarios UI**
  passent sur le build de production.
- **La console navigateur fait désormais partie du verdict de chaque scénario UI.** Aucun
  `warning`, `error` ou `pageerror` résiduel n'est toléré ; les erreurs réseau volontairement
  provoquées par les preuves de refus sont vérifiées côté écran puis consommées par égalité exacte,
  sans filtre global.
- **Les classes silencieusement absentes du CSS sont corrigées, et leur contrôleur aussi**
  (décision 267) : les composants emploient les jetons `text-3` et le palier `md` réellement
  déclarés, l'apostrophe de `before:content-['·']` est correctement échappée, et la plage
  locale-dépendante qui faisait écrire `grep: Invalid collation character` est remplacée.
  **167/167 classes** sont présentes ; une vraie dégradation `px-7` reste refusée.

- **Le build Docker de développement ne copie plus les secrets ni les données du poste.** Un
  `.dockerignore` racine exclut `.env`, `.git`, les dépendances, sorties de preuve et volumes
  locaux. Le défaut a été mesuré dans l'ancienne image, qui contenait réellement `/app/.env` et
  `/app/.git` ; elle n'existe plus. Contexte ramené de 233,04 Mo à 11,56 Mo et reconstruction
  prouvée par les **61 contrôles** de `verify-scripts.sh`.

- **Deux défauts de `CRM-047` trouvés en exécutant ses propres preuves** (décision 234). L'annexe A
  portait « 38 événements », recopié de `CRM-046` : un total d'événements ne fait que croître, et la
  première exécution après la suite d'API a rendu « le manuel dit 38, la base dit 73 ». La grandeur
  sort de la table, son absence est expliquée, et l'invariant qui la remplace est vérifié. Le second
  était dans le harnais : deux contrôles terminés par `condition && ok` faisaient rendre `1` à leur
  fonction sous `set -e`, interrompant le script au premier écart — **invisible à toute exécution
  verte**, et trouvé parce que la contre-épreuve exige un nombre minimal d'anomalies.

- **Le jeu de démonstration complet** — `CRM-046`, `supabase/seed/apply-seed.sh`. Cinq cards et
  quatre valeurs de formulaire ferment les trois manques mesurés du socle : les **sept** étapes du
  workflow global portent chacune une card **active**, le workflow **dérivé** en porte deux à deux
  étapes distinctes, et **aucun channel actif n'est vide**. Le seed livre désormais 14 cards dont 12
  actives, 18 valeurs, 5 commentaires et 38 événements au sortir d'un cluster neuf.
- **Une card peut enfin vivre dans « Prospection »**, et aucune règle n'a été relâchée pour cela :
  les deux écritures inutiles du seed — le `workflow_id` réécrit en section 4, la séquence de
  libération en section 7 — sont devenues **conditionnées par une relecture**. Sur une base
  conforme, la section 7 ne fait plus aucune écriture. À cette étape, **INC-046 n'était pas
  levée** : le PATCH d'un channel peuplé restait refusé en `409`, ce que trois preuves mesurent
  désormais — un refus prouve la règle là où un vide ne prouvait que l'absence d'occasion de
  l'enfreindre.
- **Deux clés étrangères du seed sont résolues à l'exécution**, et c'est le produit qui l'impose :
  `copy_workflow_to_track` frappe la copie et ses sept étapes avec `gen_random_uuid()`. Les cards du
  workflow dérivé retrouvent leur étape par la **clé de nœud** du catalogue, jamais par une
  constante ; si la copie manque, le seed **échoue en le disant** plutôt que de poser ces cards sur
  le workflow global (décision 222).
- **La reproductibilité du seed est prouvée par une destruction réelle** — `./resetMe.sh --yes` a
  détruit le cluster et ses volumes, les dix-sept migrations ont été rejouées à froid, et
  l'empreinte est **identique** de part et d'autre. `card_events` porte exactement 38 lignes sur la
  base neuve, ce qui confirme ce nombre pour ce qu'il est : un état, non un invariant.
- **Harnais de preuves rejouable** `scripts/verify-seed-demo.sh` : **62 contrôles**, dont ce que
  chacun des trois profils lit réellement, et **non complaisant** — trois dégradations posées par la
  vraie route le font mordre. Sa restauration porte sur l'**état** ; la **mémoire** ne revient pas,
  et l'écart de la timeline est mesuré à la valeur près.

#### Corrigé

- **Deux défauts de `CRM-046` trouvés par son propre harnais, avant tout commit de code.**
  Conditionner toute la réparation de la section 7 à la conformité de la copie faisait perdre la
  convergence pour toute dérive réparable — seules `scope` et `track_id` exigent de libérer le
  channel (décision 225). Et « 38 événements » n'est pas un invariant mais un **état** : le harnais
  lui-même en écrit quatre par exécution, seul « un `created` par card » se fige par une égalité
  (décision 226).
- **`email_local_part` ne pouvait pas figurer dans une empreinte de reproductibilité** : l'adresse
  d'une card est tirée au hasard par le trigger de la migration 11. L'inclure aurait rendu la preuve
  de reconstruction rouge par construction, et fait conclure à une non-reproductibilité inexistante.
  Deux empreintes distinctes désormais, et la valeur est remplacée par sa forme et son unicité
  (décision 227).
- **Une preuve d'API restait verte sans plus rien prouver.** La ligne *b* de
  `e2e/api/coherence-workflow.spec.ts` remettait un channel à son workflow global **sans rien
  asserter** ; l'écriture échouait en silence et l'assertion suivante réaffectait une valeur déjà en
  place. Trois scénarios opèrent désormais sur un channel qu'ils créent et détruisent, et l'état de
  départ est asserté.
- **Onze assertions figées par des unités antérieures ont été révisées, jamais retirées**
  (décision 51), dans quatre suites pgTAP et sept preuves d'API. Deux d'entre elles figeaient
  explicitement une conséquence d'INC-046.

- **Spécification du jeu de démonstration complet** — `CRM-046`, `docs/SPEC-seed.md` §9, écrite
  **après mesure de la pile réelle** et avant toute ligne de code. Dix sous-chapitres opposables :
  ce que le socle satisfait déjà, les trois manques chiffrés, la levée de l'obstruction du §9.1 de
  `docs/SPEC-cards.md` par convergence, les cinq cards ajoutées, les deux identifiants que le
  produit tire lui-même, le formulaire vide du workflow dérivé, ce que chaque profil voit, le
  contrat de reproductibilité de `resetMe.sh`, quatorze preuves exigées et ce que le jeu ne livre
  toujours pas.
- **Trois manques du seed, mesurés et non supposés** — `realisation` **0 card**, `livre` **1 card
  archivée**, `perdu` **0 card**, le workflow **dérivé** 0 card à ses sept étapes, et le channel
  actif `prospection` 0 card : l'écran vide que l'énoncé de `CRM-046` proscrit. Quatre des six
  exigences de l'énoncé sont en revanche **déjà satisfaites** par le socle, et l'unité ne les
  refait pas (décision 220).
- **L'obstruction du §9.1 re-mesurée** — une card posée dans `prospection` fait échouer le seed
  **en section 4**, HTTP `409`, `23503`, code de sortie `1` ; la card retirée, le seed repasse en
  `0`. La levée retenue est une **convergence par état** — relire avant d'écrire, en section 4 et
  en section 7 —, et non un relâchement de la clé étrangère, qui trancherait INC-046 par
  implémentation (décision 221).
- **INC-075** — un channel consenti par le backend est **inatteignable par la navigation du
  produit**. MESURÉ avec le jeton réel du `viewer` : il lit `prospection` par droit fin sous un
  track fermé, et ne lit pas le track `conseil-ia` ; la coquille résolvant le track avant ses
  channels, la route rend « Track introuvable ». Trois issues nommées, aucune tranchée
  (décision 224).

- **Déplacement d'une card entre channels** — `CRM-045`,
  `supabase/migrations/0017_move_card_to_channel.sql`. La RPC `move_card_to_channel` déplace une
  card d'un graphe de workflow à un **autre** : aucune arête n'est franchie, aucune transition
  n'est consultée, et le remappage de l'étape est **fourni par l'appelant** — jamais deviné, deux
  workflows pouvant porter le même nœud sans que le déplacement soit équivalent. Huit refus, le
  droit d'écriture exigé sur les **deux** channels, et `channel_changed` comme **neuvième** type de
  la timeline. **Aucun privilège de colonne n'est posé** : `CRM-013` avait déjà fermé `channel_id`
  et `workflow_id`, et la garde était donc close avant d'exister (décision 214).
- **Les réponses de formulaire d'une card qui change de workflow sont détruites, et jamais en
  silence** — `discard_field_values` vaut `false`, et le refus porte le **nombre** de réponses
  perdues. La mémoire survit à la donnée : les `field_changed` de la timeline sont conservés
  (décision 216). MESURÉ : sans ce traitement, la fonction rendait un `23503` pour **six cards du
  seed sur neuf**.
- **Un déplacement écrit UN événement, jamais deux** : la garde `moved` est conditionnée à
  `channel_id` inchangé, `moved` signifiant « la card a franchi une arête du graphe » (décision
  215). L'événement est écrit par le **trigger de la table**, donc aussi pour un `PATCH` direct
  sous `service_role`.
- **Le seed démontre enfin une card sur un workflow dérivé**, en transit : un aller-retour réel de
  `…0c5` vers `prospection` par la vraie RPC, avec le jeton de l'administratrice. 29 événements au
  sortir du seed, convergent au rejeu. INC-046 n'était pas levée par ce seul geste (décision 218) ;
  `CRM-019` la ferme plus haut sans changer cette fonction unitaire.
- **Preuves** : `supabase/tests/0019_move_card_to_channel.test.sql` (**64 assertions**, les huit
  vérifications dans les deux sens) — `npm run test:sql` passe de 1337 à **1401** ;
  `e2e/api/move-card-to-channel.spec.ts` (**18 scénarios** hors interface, jetons réels des trois
  profils) — `npm run e2e:api` passe de 391 à **409** ;
  `scripts/verify-move-card-to-channel.sh` (**43 contrôles**, cinq dégradations volontaires).

#### Corrigé

- **La pile ne redémarrait plus sur une base seedée** — `CRM-045`, décision 219, INC-074. La
  migration 16 ramenait le vocabulaire de `card_events` à huit valeurs à chaque rejeu du
  `migrations-runner`, avant que la 17 ne le rétablisse ; PostgreSQL refusant une contrainte que
  les lignes présentes violent, le runner sortait en **code 3**. Le défaut était invisible sur une
  base neuve — les migrations tournent avant le seed — et invisible de toute suite pgTAP, de toute
  preuve d'API et de tout harnais dédié, qui s'exécutent contre une base déjà migrée. Il a été
  trouvé par le balayage de non-régression. L'autorité sur le vocabulaire passe désormais à la
  dernière migration qui l'étend ; aucune garantie de convergence n'est perdue.
- **Une preuve de `CRM-045` rendait cinq autres suites dépendantes de son succès** — décision 229.
  Trois scénarios déplaçaient une card du seed et ne la rendaient que si toutes leurs assertions
  passaient ; une seule card mal rangée a rendu rouges **dix-sept assertions réparties sur cinq
  suites**. Ils opèrent désormais sur des cards créées et détruites par la preuve elle-même.
  Vérifié après remise à froid : les 409 scénarios d'API laissent les neuf cards du seed à leur
  channel, leur étape et leur rang exacts.
- **Deux défauts de `scripts/verify-timeline.sh`, tous deux nés de `CRM-045`.** Sa dégradation
  « CHECK élargi à `mail_received` » **cessait de mordre** — ses listes omettaient
  `channel_changed`, l'`ALTER` échouait en silence, et le harnais rendait « dégradation non vue ».
  Sa **restauration** rejouait la seule migration 16, qui remplaçait le trigger par sa forme à
  quatre gardes et rendait rouges neuf assertions **longtemps après** l'exécution du harnais. La
  migration 17 rejoint la séquence de restauration, et un contrôle constate que la cinquième garde
  est rendue : 74 → **76 contrôles**.
- **INC-076** — `card_comments.author_id` n'a aucune action `ON DELETE`, et supprimer un compte qui
  a commenté rend `500` / `23503`, contre la Definition of Done de `CRM-011`. **Antérieur à
  `CRM-045`**, relevé par son balayage, laissé inchangé : la colonne appartient à `CRM-043` et
  `author_id` étant `not null`, la correction n'est pas mécanique. Consigné, non résolu.
- **Le contrôle d'INC-046 du harnais de `CRM-045` a été révisé après `CRM-046`** — deux exécutions
  de la routine en parallèle, INC-059. Il vérifiait que `prospection` était vide ; elle porte
  désormais deux cards sur le workflow dérivé. Ce qui prouvait alors INC-046 n'était plus un vide
  mais un **refus** : le PATCH direct d'un channel peuplé reste impossible, mesuré en `23503` ; la
  RPC explicite de `CRM-019` ferme depuis le geste légitime.
  43 → **45 contrôles**.
- **Un garde-fou de types de `CRM-034` a joué comme il l'annonçait** et a été **révisé, non
  retiré** : `webapp/src/lib/database.types.test-d.ts` est resserré sur les **trois** fonctions
  appelables de `public`, avec la signature et le retour de la nouvelle.
- **Une affirmation fausse de cette unité, corrigée par vérification** : le commentaire annonçait
  qu'une assertion « huit valeurs » de `CRM-044` serait retournée. Cette suite éprouve ses types
  **en écrivant** et n'a jamais compté l'énumération ; aucun garde-fou ne pouvait jouer. Le
  recensement manquait, et il est désormais porté par la suite de `CRM-045`.

- **INC-074** — la convergence d'INC-035 ne sait pas exprimer « une contrainte dont la définition
  canonique avance avec les migrations », et **aucun harnais du dépôt ne rejoue le
  `migrations-runner` sur une base seedée**. Consignée sans être résolue au-delà de la correction
  locale que la panne imposait.

- **Spécification du déplacement d'une card entre channels** — `CRM-045`,
  `docs/SPEC-workflow-engine.md` §6, `docs/SCHEMA.md` §5 et §9, `docs/SPEC-cards.md` §14.4 et
  §14.6, `docs/SPEC-seed.md` §2.16. Écrite **avant toute ligne de code** et **après mesure sur la
  pile réelle**. Le chapitre tenait en dix lignes ; il est réécrit en treize sous-chapitres
  opposables : huit vérifications avec leur `SQLSTATE` et leur code HTTP mesurés, ce que la
  fonction écrit, l'événement `channel_changed` — neuvième type de la timeline —, les privilèges,
  seize lignes de contrat d'API, et ce que l'unité ne livre pas. Quatre faits mesurés changent ce
  que la fonction doit faire : `channel_id` et `workflow_id` sont **déjà** fermés à `authenticated`
  depuis `CRM-013`, un changement de channel est aujourd'hui **silencieux** dans la timeline, le
  `CHECK` de `card_events` **refuse** le type nouveau, et `card_field_values` **interdit** le
  changement de workflow d'une card qui porte une réponse — six cards du seed sur neuf.
  `discard_field_values` rend la perte explicite plutôt que silencieuse (décisions 213 à 218).
- **INC-073** — `docs/SCHEMA.md` §9 et `docs/SPEC-workflow-engine.md` §6 décrivaient deux fonctions
  différentes sous le même nom : `step_mapping` annonce un déplacement **en lot** qu'aucune unité
  du backlog ne porte. La lecture la plus faible est retenue, la contradiction est consignée sans
  être résolue implicitement.

- **Spécification de la mémoire d'une affaire** — `CRM-044`, `docs/SPEC-cards.md` §14,
  `docs/DESIGN_SYSTEM.md` §5.11, `docs/SPEC-seed.md` §2.15, `docs/SCHEMA.md` §5. Écrite **avant
  toute ligne de code** et **après mesure sur la pile réelle** : quatre documents nommaient la
  timeline sans la décrire, et l'unité tenait en deux lignes au backlog.

  Ce que la spécification tranche : les **huit** types d'événements réellement livrables et le refus
  des deux que la messagerie apportera ; l'horodatage à `clock_timestamp()` plutôt qu'à `now()`,
  mesuré, sans quoi trois événements nés d'une même instruction seraient rangés au hasard ;
  l'écriture réservée aux **triggers**, refusée à tout le monde y compris au compte de service, de
  sorte que le jeu de démonstration ne **puisse pas** fabriquer une trace ; l'immuabilité et la
  seule porte qu'elle laisse ouverte ; la fusion du fil des commentaires et du fil des événements
  **à la lecture**, sans duplication.

  Aucun code n'accompagne ce changement.

- **La mémoire d'une affaire, côté serveur** — `CRM-044`, `docs/SPEC-cards.md` §14. Une affaire se
  souvient désormais de ce qui lui est arrivé : sa création, chaque franchissement d'étape, chaque
  changement de responsable, son archivage, sa mise à la corbeille et leurs retours, et chaque
  valeur de formulaire écrite ou modifiée. Chaque trace porte sa date, son auteur lorsqu'il y en a
  un, et l'état d'avant comme celui d'après.

  **Personne ne peut écrire dans cette mémoire, et personne ne peut la corriger.** Ni un
  utilisateur, ni un administrateur, ni même le compte technique qui installe le jeu de
  démonstration : c'est la base elle-même qui écrit, au moment où l'acte a lieu. Une trace posée ne
  peut plus être modifiée, par qui que ce soit. Ce que la mémoire d'une affaire montre a donc
  réellement eu lieu — ce n'est plus une convention de développement, c'est une propriété du
  produit.

  **Une écriture qui ne change rien ne laisse aucune trace** : réenregistrer une fiche sans la
  modifier n'ajoute pas de ligne. Le jeu de démonstration en profite pour montrer une affaire
  déplacée puis ramenée à son étape, et une affaire réattribuée puis rendue à son responsable — les
  deux histoires sont réelles, et l'état de démonstration reste exactement celui d'hier.

  **Ce que cette livraison ne fait pas encore** : elle n'a pas d'écran. La colonne de droite d'une
  affaire montre toujours la seule discussion. Le motif qu'on saisit en déplaçant une affaire perdue
  n'est toujours conservé nulle part. Les emails et les activités — appels, réunions — n'ont pas
  encore de table, et n'apparaissent donc pas dans le fil.

  **À savoir avant tout déploiement** : cette table grandit sans limite et rien ne la purge ; aucune
  règle de conservation n'a été décidée. Le détail est dans `docs/PROD_MIGRATIONS.md`.

- **L'affaire raconte son histoire, et la discussion s'y range** — `CRM-044`,
  `docs/DESIGN_SYSTEM.md` §5.11, `docs/manual.md` chapitre 4.10. La colonne de droite d'une affaire
  ne porte plus la seule discussion : c'est désormais **un seul fil**, où ce qui a été *dit* et ce
  qui est *arrivé* se lisent ensemble, du plus ancien au plus récent.

  On y voit l'affaire naître, changer d'étape — avec les deux étapes nommées —, changer de
  responsable, être archivée, mise à la corbeille ou restaurée, et chaque réponse de formulaire
  saisie ou modifiée, avec le nom du champ. **Quatre bascules** trient le fil par famille :
  discussion, étapes, champs, cycle de vie. Le nombre porté par chacune compte ce que l'affaire
  contient et ne bouge pas quand on éteint la famille ; éteindre tout dit qu'on filtre, ce qui ne se
  confond pas avec une affaire sans histoire. **Rien n'est retenu sur l'appareil** : rouvrir la
  fiche rétablit le fil complet.

  **Ce que le fil ne fait pas** : on y lit, on y filtre, on n'y agit pas. Il ne dit pas **qui** a
  agi — aucun nom de personne n'est lisible dans le produit aujourd'hui. Les faits ne s'affichent pas
  d'eux-mêmes pendant qu'on regarde la fiche, à la différence des commentaires. Et le motif saisi en
  marquant une affaire perdue n'est toujours conservé nulle part.

  **Cinq défauts d'affichage ont été trouvés en regardant les captures**, alors que les 127 scénarios
  d'interface étaient verts : un compte collé à son libellé, une pastille d'icône sans taille ni
  fond, une barre de filtres coupée au bord du panneau, et des filtres proposés sur une affaire qui
  n'a rien à filtrer. Tous corrigés dans le même changement.

- **Les commentaires d'une affaire, côté serveur** — `CRM-043`, `docs/SPEC-cards.md` §13. Une
  affaire peut désormais porter une **discussion** : chaque membre qui a le droit d'écrire dans son
  channel peut y publier un commentaire, le corriger, ou le supprimer — et **lui seul** peut
  toucher aux siens. Un lecteur seul lit la discussion sans pouvoir y écrire.

  **Supprimer supprime vraiment.** Un commentaire retiré ne disparaît pas de la conversation — sa
  place reste tenue —, mais **son texte est détruit** : il n'est ni masqué, ni conservé quelque
  part. Le geste est définitif, et rien ne permet de le défaire. Cette place laissée est ce qui
  permet à la suppression de se propager instantanément aux écrans des autres.

  **Le fil se met à jour tout seul.** C'est la première donnée du produit diffusée en temps réel :
  un commentaire publié apparaît chez les autres membres sans qu'ils rechargent quoi que ce soit —
  et **uniquement** chez ceux qui ont accès à l'affaire. Un collègue à qui le dossier est fermé ne
  reçoit rien, ce qui a été vérifié en écoutant des deux côtés à la fois.

  Le jeu de démonstration porte cinq commentaires sur trois affaires, écrits par les trois comptes,
  dont un corrigé et un supprimé — les deux états sont produits par l'application elle-même, jamais
  fabriqués.

  **La discussion a son écran.** Elle occupe la colonne de droite de la fiche d'une affaire — sous
  le formulaire quand l'écran est étroit —, du plus ancien commentaire en haut au plus récent en
  bas. Un commentaire corrigé porte la mention *modifié* ; un commentaire supprimé **garde sa
  place**, réduit à la mention *Commentaire supprimé*, pour qu'on voie qu'un tour de parole a
  existé.

  Le champ d'écriture est **toujours affiché** : ce n'est pas l'interface qui décide qui peut
  commenter, c'est le serveur. Si la publication est refusée, le message l'explique et **votre
  texte reste dans le champ** — il n'y a rien à ressaisir. Aucun nom d'auteur n'est encore affiché :
  aucun nom de personne n'est aujourd'hui lisible dans le produit, et il est préféré de ne rien
  montrer plutôt qu'un identifiant technique.

  **Corriger et supprimer restent sans bouton** : la règle existe et le serveur l'applique — seul
  l'auteur peut le faire —, mais l'écran ne propose pas encore le geste. L'unité reste donc en
  cours. `docs/manual.md` gagne son chapitre 4.10.

- **La spécification des commentaires** — `CRM-043`, `docs/SPEC-cards.md` §13. Aucune ligne de code
  n'est livrée ici : le document précède l'implémentation, comme pour chaque unité. Le chapitre dit
  ce qu'un commentaire est, ce qu'il devient quand on le supprime — une **pierre tombale réellement
  vidée de son contenu**, et non un contenu masqué par l'interface —, qui peut l'écrire, qui peut le
  modifier, et comment le fil se met à jour **sans recharger la page**.

  Trois documents se contredisaient sur la question la plus simple : *qui peut commenter ?* Le
  schéma disait « qui peut lire la card », les règles d'autorisation disaient « qui peut écrire sur
  le channel », et l'énoncé de l'unité reprenait le premier tout en exigeant, dans sa propre
  recette, la preuve du refus opposé à un lecteur seul. Les deux contradictions sont **écrites**
  (`INC-071`, `INC-072`) plutôt que tranchées en silence ; le comportement retenu est celui des
  sources concordantes — **commenter est un droit d'écriture** —, et la modification comme la
  suppression restent réservées à **l'auteur**.

  `docs/DESIGN_SYSTEM.md` gagne son **§5.10**, les règles du premier fil de discussion du produit :
  ordre chronologique croissant, commentaire supprimé qui **garde sa place** dans la conversation,
  refus d'écriture affiché **sans perdre le texte saisi**, et aucun nom d'auteur — cette donnée
  n'est lisible par personne aujourd'hui, et le produit préfère ne rien afficher plutôt qu'afficher
  du vide.

- **La vue liste d'un channel** — `CRM-042`, `docs/SPEC-cards.md` §12. Un channel se lit désormais
  de **deux façons** : le tableau kanban, qui reste la vue par défaut, et une **liste** que la
  bascule *Tableau / Liste* ouvre sur sa propre adresse. Chaque ligne porte le titre de l'affaire —
  lien vers sa fiche —, son étape en pastille, son montant, sa prochaine action et son échéance, sur
  **une seule ligne de texte** : une liste se balaye, là où une carte se lit. Une case sans valeur
  reste **vide**, sans tiret ni « non renseigné ».

  **Trois colonnes se trient**, à la souris comme au clavier, et une affaire sans montant ou sans
  échéance se range toujours en dernier. **Deux filtres** — par étape, et par recherche plein texte
  dans le titre et la description — s'appliquent **côté serveur**, avant la pagination : un filtre
  appliqué après ne verrait que les lignes déjà rapportées. La liste affiche **25 affaires par
  page**, et le tri, les filtres et le rang de page vivent dans l'**adresse** : recharger la page y
  ramène, et l'adresse se partage. Aucune donnée n'est écrite sur l'appareil.

  **Un tri paginé qui n'est pas total perd des lignes, et cela a été mesuré** : sur une sonde de
  200 000 lignes de clé égale, une marche page par page rend **20 lignes dont 17 distinctes** —
  trois affaires que l'utilisateur n'aurait jamais vues, sans que rien ne le signale. Tout ordre de
  la liste se termine donc par la clé primaire. **Une page devenue inexistante** — parce qu'une
  affaire a été archivée ailleurs pendant que l'onglet était ouvert — affiche « Cette page n'existe
  plus » et propose de revenir à la première, jamais un message d'erreur technique.

  `docs/DESIGN_SYSTEM.md` gagne son **§5.9**, les règles du premier tableau du produit. Trois
  défauts ont été trouvés **en regardant une capture** : un état vide rendu au-dessus des filtres
  qui en étaient la cause, une action dupliquée, et une carcasse de tableau sous le message. Les
  trois sont corrigés et figés par des assertions.

#### Corrigé

- **Le repli du libellé d'une transition était construit par concaténation dans le composant**, ce
  que `docs/SPEC-workflow-engine.md` §7.5 interdit nommément au profit d'une **clé de traduction
  paramétrée** (`CLAUDE.md` §23). L'ordre des mots du français s'y trouvait figé dans du JSX. La
  fonction `t` accepte désormais des paramètres — format minimal, marqueurs `{nom}`, ni pluriel ni
  genre —, et la clé devient « Passer à {etape} ». **Aucune preuve n'exerçait cette branche** : les
  dix transitions du seed portent toutes un libellé. Deux ont été ajoutées, l'une unitaire et l'autre
  d'interface, avec un jeu de rechange ; elles vérifient aussi que le marqueur ne fuit jamais jusqu'à
  l'écran (décision 180).

#### Documentation

- **Les neuf harnais laissés en attente par `CRM-042` ont été rejoués, et huit sont verts** —
  `verify-catalogue` 39, `verify-workflows` 49, `verify-copie-workflow` 34,
  `verify-coherence-workflow` 33, `verify-champs-formulaire` 38, `verify-droits-fins` 42,
  `verify-colonnes-protegees` 50, `verify-preuves-refus` 26, **aucune anomalie**. Ce que l'unité
  tenait pour probable est désormais mesuré. Aucune ligne de produit n'a changé.

- **INC-061 reçoit une troisième occurrence, et sa cause est isolée hors du harnais fautif.**
  `scripts/verify-cards.sh` rejoue les suites globales **avant** de retirer ses cinq cards de
  preuve : il se mesure lui-même en train de tenir son jeu d'essai. La cause a été reproduite par le
  **vrai chemin applicatif** — cinq cards créées en `201`, base portée à 14 —, et l'ampleur a
  **quintuplé en deux unités** : onze scénarios d'API échouent, dont **sept** appartiennent à la
  preuve d'intégration dédiée de la vue liste. Base ramenée à 9 cards, les suites redeviennent
  intégralement vertes — **1164 assertions** et **358 scénarios**. Ni le produit ni les preuves ne
  sont en cause ; **aucune assertion n'a été relâchée** pour rendre le harnais vert, et le harnais
  n'est pas corrigé ici : il appartient à `CRM-040`, et l'arbitrage du responsable est dû pour la
  troisième fois.

- **INC-068 consignée, non résolue** : les pastilles d'étiquettes du §5.1 du design system n'ont ni
  table dans `docs/SCHEMA.md`, ni unité dans `docs/MASTER_PLAN.md`. `CRM-041` avait nommé l'absence
  sur la carte ; la **prescription** restait, elle, sans porteur. Distinct de l'avatar du
  responsable, qui manque faute de droit de lecture et non faute de modèle de données.

#### Modifié

- **Le harnais E2E accepte un navigateur fourni par l'environnement**, par la variable facultative
  `PLAYWRIGHT_CHROMIUM_PATH` (`docs/SPEC-test-harness.md` §4.4 bis, décision 181). Sur une image qui
  préinstalle ses navigateurs et interdit `playwright install`, Playwright réclame la révision qu'il
  épingle et **tous** les scénarios `ui` du dépôt échouent au lancement. Absente, rien ne change ;
  elle ne désactive aucun contrôle et ne substitue aucune réponse, seul le binaire diffère.
#### Documentation

- **La vue liste d'un channel est spécifiée avant d'être écrite** — `CRM-042`,
  `docs/SPEC-cards.md` §12, douze sous-chapitres. L'unité tenait en deux lignes au backlog, et
  quatre documents la nommaient sans jamais dire ce qu'elle lit, dans quel ordre, ni ce qu'il faut
  en prouver. Le chapitre est écrit **après mesure de la pile réelle** : le `Content-Range` d'une
  page, le **`416`** que PostgREST rend dès que le rang dépasse le total d'une unité, l'estimation
  de `count=planned` **fausse d'un facteur trois**, et une sonde de 200 000 lignes qui établit
  qu'une marche paginée sur un tri **non total** perd réellement des lignes — 20 rendues, **17
  distinctes**. `docs/DESIGN_SYSTEM.md` gagne son §5.9, les règles du **premier tableau du
  produit**, et la portée de son §12.6 s'étend à la vue liste comme elle l'annonçait.

- **Une contradiction mesurée sur `cards.amount`, consignée sans être résolue — INC-067.** Le type
  engendré déclare `number`, `e2e/api/cards.spec.ts` déclare `string`, et la pile — MESURÉE — rend
  `{"amount":48000.00}`, un **nombre** JSON. Le constat cesse d'être anodin avec le board : son
  cumul de colonne additionne sans convertir, et `0 + "48000.00"` rend `"048000.00"` en JavaScript.
  Un basculement de représentation concaténerait donc **en silence**, sans qu'aucune preuve ne le
  voie. Comportement inchangé, trois options portées au responsable.

#### Ajouté

- **Le board kanban d'un channel** — `CRM-041`, `docs/SPEC-workflow-engine.md` §7. Ouvrir un onglet
  de channel affiche désormais **une colonne par étape de son workflow**, dans l'ordre de ces
  étapes, avec son compteur et le montant cumulé de ses affaires — refusé lorsque deux devises s'y
  mêlent, plutôt qu'une addition fausse. Chaque affaire porte le liseré de son étape, son titre
  menant à sa fiche, son montant, sa prochaine action et son ancienneté dans l'étape, qui passe au
  rouge au-delà du seuil de relance. Les affaires archivées et en corbeille en sont exclues **par
  le serveur**, comme la première vérification de `move_card` les exclut.
- **Le déplacement d'une affaire, à la souris et au clavier.** Le glisser-déposer natif appelle
  `move_card`, seul chemin par lequel une affaire change d'étape ; le menu « Déplacer » liste
  **exactement** les transitions déclarées depuis l'étape courante et constitue le chemin clavier.
  Une colonne non atteignable **n'est pas une cible de dépôt** : le navigateur refuse le geste, et
  aucun appel n'est émis. Le déplacement est **optimiste**, et un refus replace l'affaire
  exactement où elle était en affichant sa raison — déplacement non déclaré, droit insuffisant,
  affaire inaccessible, ou **liste des questions restées sans réponse, nommées par leur libellé**.
  Un refus que l'écran ne connaît pas n'est **jamais absorbé** : son message brut est montré.
- **Une transition exigeant un motif n'est jamais optimiste** : l'écran demande le motif **avant**
  d'appeler, et l'affaire ne bouge pas tant qu'il manque. La saisie **dit** que ce motif valide le
  déplacement et n'est pas encore conservé (INC-048) — laisser croire à un enregistrement aurait été
  une valeur par défaut trompeuse.
- **Preuves** : `webapp/src/lib/board.test.ts` (43 tests) et `webapp/src/app/Board.test.tsx`
  (24 tests) portent `npm run test:unit` de 234 à **308** ; `e2e/api/board.spec.ts` (**24
  scénarios**) confronte les quatre lectures du board à la pile réelle avec le jeton de
  l'administratrice et constate le `200`/`[]` opposé à l'anonyme ; `e2e/ui/board.spec.ts` (**21
  scénarios**) exerce l'écran contre le build de production, dont un scénario **sans aucune
  substitution**. `scripts/verify-board.sh` : **56 contrôles, aucune anomalie**, éprouvé par **huit**
  dégradations volontaires. Onze captures et la **vidéo `.webm` du glisser-déposer** ont été
  produites et observées.

#### Corrigé (relevé par les preuves de `CRM-041`)

- **Une preuve d'interface était complaisante, et c'est sa propre dégradation qui l'a dit** —
  décision 174. Le refus d'un dépôt sur une colonne non atteignable n'était constaté que par
  « aucun appel émis », alors que le composant portait trois gardes redondantes. Deux mesures ont
  été nécessaires pour rendre le refus **visuel** observable : `dragleave` a un `relatedTarget`
  **nul** pendant un glissement — l'écouteur est donc **retiré**, ce qui supprime au passage un
  clignotement de l'indication de dépôt —, et un `mouse.move` qui s'**arrête** sur une colonne n'y
  fait dispatcher **aucun** `dragover`.
- **Le liseré d'une carte dont l'étape est neutre était invisible** — décision 175, trouvé en
  regardant une capture. Écrit en couleur de bordure, il disparaissait sur la surface blanche.
  Corrigé par le jeton du point neutre d'un badge, et la règle est écrite au §5.2 bis du design
  system.
- **Les channels servis par la preuve d'interface de `CRM-021` portaient des identifiants qui ne
  sont pas des UUID** — décision 178. Sans conséquence tant que le contenu d'un channel était vide ;
  le board les envoie à la vraie API, qui refuse en `400`, et l'écran capturé montrait l'état
  d'erreur. Les fixtures emploient désormais les identifiants du seed : une fixture n'a pas le droit
  de servir une ligne que la base ne pourrait pas produire.

#### Documentation

- **Le chapitre « Interface » du moteur de workflow est réécrit en contrat vérifiable, avant toute
  ligne de code de `CRM-041`** — `docs/SPEC-workflow-engine.md` §7, décisions 168 à 173. Il tenait
  en **cinq lignes** écrites à `CRM-000` : elles posent des règles justes — une colonne par étape,
  un menu listant exactement les transitions déclarées, un dépôt impossible sans appel, un refus qui
  replace la card — sans jamais dire ce que le board **lit**, en combien de requêtes, dans quel ordre
  les colonnes et les cards se rangent, ni ce qu'il faut prouver. Réécrit en quatorze sous-chapitres
  **après mesure de la pile réelle** — les quatre lectures avec le jeton réel de l'administratrice,
  les **sept** refus de `move_card` un par un avec leur `code` et leur `details`, l'absence de
  colonne `position` sur `workflow_transitions`, le `[]` que `profiles` rend **même à
  l'administratrice** —, les cinq règles d'origine **citées mot pour mot**. Le glisser-déposer natif
  HTML5 y est prescrit **parce qu'il a été mesuré pilotable** par le Playwright épinglé, condition
  sans laquelle la vidéo `.webm` exigée par la Definition of Done serait inatteignable.
  `docs/SPEC-channels.md` §5 acte au passage que `workflow_id` rejoint la lecture **partagée** des
  channels, plutôt qu'une seconde lecture des mêmes lignes soit écrite pour le board.

- **Une contradiction consignée sans être résolue** — **INC-066** : l'éditeur de workflow que le §7
  prescrit depuis `CRM-000` n'est rattaché à **aucune unité** du backlog, alors que sept unités ont
  livré sa matière sans une ligne d'interface. La phrase est conservée intacte, explicitement hors
  du périmètre de `CRM-041`, et trois options d'arbitrage sont portées au responsable.

#### Corrigé

- **La barre d'onglets restait vide sur la route d'une card, contre le §4 du design system** —
  décision 167, `docs/SPEC-form-composer.md` §4.6 bis, `docs/SPEC-channels.md` §5.4. La route livrée
  la veille transmettait `slugTrack` à la coquille **sans** les channels du track porteur : toute
  fiche d'affaire s'ouvrait sous « Aucun channel », là où `docs/DESIGN_SYSTEM.md` §4 pose « Onglets :
  les channels du track courant ». Le défaut avait été relevé sur une capture et laissé en l'état
  pour ne pas mêler deux sujets dans un commit ; il est corrigé ici. `RouteCard` charge le track
  porteur par le **même** chargeur que la route d'un track — aucune lecture propre à cet écran — et
  la projection d'un état de contenu de track en état de channels quitte `RouteTrack` pour
  `webapp/src/lib/channels.ts`, désormais partagée par les deux routes. L'onglet courant n'est pas
  calculé : `NavLink` le résout par préfixe de segments, l'adresse d'une card commençant par celle de
  son channel. Trois scénarios d'interface l'établissent — le track de l'adresse réellement demandé
  par un anonyme, la requête de channels filtrée sur `track_id`, l'onglet courant **seul** à porter
  `aria-current="page"` — et `scripts/verify-formulaire.sh` gagne la dégradation **D7**, qui remet la
  route dans son état fautif et exige que la preuve d'interface tombe.

- **L'adresse employée par la preuve d'interface de `CRM-037` n'était l'adresse de rien** — INC-065.
  Elle nommait `/tracks/inter-entreprises/formations/…` quand la card `…0000c6` appartient, MESURÉ en
  base, au channel `inter-entreprises` du track `formation` : les deux segments étaient intervertis
  et le second n'existait pas. **Aucune assertion ne pouvait le voir**, la card étant résolue par son
  seul identifiant. L'adresse redevient celle du produit ; le fait que rien ne confronte le couple
  `(slugTrack, slugChannel)` à la card reste **non tranché**, comportement inchangé, arbitrage
  demandé.

- **Deux compteurs figés de `scripts/verify-harness.sh` révisés, dont un que la correction
  précédente avait omis.** `SCENARIOS_UI` passe de 47 à **50** — les trois scénarios de la barre
  d'onglets ci-dessus. `SCENARIOS_API` passe de 306 à **308** : la correction du prédicat
  « renseigné » avait ajouté deux cas au tableau de cas partagé, donc deux scénarios à
  `e2e/api/rendu-formulaire.spec.ts` (15 → 17), sans réviser ce compteur dans le même changement.
  Le garde-fou a fait exactement ce qu'on lui demande — il aurait rendu « vert mais 308 au lieu de
  306 » — ; c'est la révision qui manquait. `ASSERTIONS_ATTENDUES` reste à 1164. Les deux valeurs
  sont MESURÉES.

- **Un contrôle de restitution comparait au dernier commit, et ne pouvait donc pas être vert pendant
  qu'on travaille** — décision 166, INC-064. La section 7 de `scripts/verify-formulaire.sh` vérifiait
  que le harnais avait bien restauré les trois fichiers qu'il dégrade, par `git diff --quiet`. Ce
  contrôle ne distingue pas « une dégradation n'a pas été restaurée » de « le fichier porte un
  changement non encore committé ». MESURÉ : `46 contrôles, 1 en échec` sur un fichier **parfaitement
  restauré**, au seul motif que la correction n'était pas encore committée — et il en aurait été
  ainsi de toute modification de ces fichiers, donc à chaque emploi du harnais. Le script prend
  désormais une **empreinte à son entrée** et compare à elle. Ce n'est pas un défaut de complaisance
  mais son inverse, et il est dangereux autrement : un contrôle qui ne peut pas être vert pendant
  qu'on travaille finit par être ignoré. Les autres harnais n'ont **pas** été relus à ce titre — ce
  sont les livrables d'autres unités, INC-064.

- **Le prédicat « renseigné » de l'interface divergeait de la garde sur les blancs non-espaces** —
  décision 165, INC-052 seconde occurrence. `webapp/src/lib/valeur-renseignee.ts` transcrivait la
  clause « chaîne vide après `btrim` » du §6.6 par `String.prototype.trim()`. MESURÉ contre la base
  réelle : `btrim(texte)` sans second argument ne retire que l'espace U+0020, là où `trim()` retire
  toute l'espace blanche Unicode. Une valeur réduite à `"\t"` ou `"\n"` est donc **renseignée** pour
  `app.valeur_de_champ_est_vide` et satisfait un champ `required` — l'interface, elle, l'annonçait
  vide et la transition bloquée. C'est exactement le défaut que le §4.3 existe pour rendre
  impossible, et il était livré. **Reproduit avant d'être corrigé** : les deux cas ajoutés au
  tableau de cas partagé ont rendu deux tests unitaires **et** deux scénarios d'API rouges contre la
  base, avant qu'une ligne du prédicat ne soit touchée. Corrigé en **reproduisant fidèlement
  `btrim`**, jamais en élargissant la règle : ce que le produit tient pour vide reste une décision
  ouverte (INC-052). `scripts/verify-formulaire.sh` gagne la dégradation **D2 bis**, qui remet
  `trim()` en place et confronte le résultat à la base — seule cette confrontation attrape ce
  défaut. Le mécanisme de comparaison était bon ; le tableau ne contenait pas le cas.
#### Ajouté

- **`CRM-037` — le formulaire conditionnel d'une card est rendu, et il a un écran.** Première unité
  du chunk 3 à livrer une route affichant une donnée métier :
  `/tracks/:slugTrack/:slugChannel/cards/:idCard`, seul hôte possible du formulaire — le procédé de
  `CRM-021`, qui avait livré la route d'un track parce que la barre d'onglets n'en avait aucun.
  Rien d'autre du détail de card n'est livré : timeline, commentaires et champs d'en-tête restent
  dus par `CRM-044`, `CRM-043` et `CRM-040`.
  - **La composition part des champs, jamais des règles** (`docs/SPEC-form-composer.md` §4.1) :
    l'absence de règle vaut `visible`, et une lecture par les règles perdrait tous les champs par
    défaut. MESURÉ sur le seed : à `Prospection`, cinq règles pour six champs actifs.
  - **Trois destinations, dont une que le §4 ne nommait pas** : formulaire de l'étape, section
    repliée « Informations d'autres étapes » — qui recueille aussi les valeurs des champs
    **archivés**, ce que le §5 posait depuis `CRM-000` sans que le §4 le dise —, et rien du tout.
  - **L'interface et la garde lisent « renseigné » de la même façon, et c'est mesuré.** Le §6.6
    l'exigeait sans qu'aucune preuve ne le tienne. Un tableau de cas partagé de douze valeurs vit
    dans `webapp/src/lib/valeur-renseignee.ts` ; le test unitaire l'exerce contre le prédicat
    TypeScript, et `e2e/api/rendu-formulaire.spec.ts` écrit **les mêmes valeurs** dans de vraies
    lignes `card_field_values`, par la vraie route, puis lit le jugement de `move_card`. La card ne
    bouge jamais : `budget` étant vide par contrat de seed, c'est la liste des clés manquantes qui
    porte l'information, et le seed sort intact.
  - **Accessibilité prouvée sur le composant réel** : `for`, astérisque décoratif doublé d'un texte
    lisible par lecteur d'écran, mention « requis pour passer à <étape> », `role="alert"` cité par
    `aria-describedby`, `aria-invalid`, section repliée ouverte **au clavier** dans le navigateur.
  - **Aucune écriture, et l'écran dit pourquoi** : enregistrer exige une session (INC-021). Les
    contrôles sont indisponibles et restent lisibles, ce que `docs/DESIGN_SYSTEM.md` §8 exige.
  - Preuves : `npm run test:unit` **227 tests** (164 auparavant), `npm run e2e:api` **306
    scénarios** (291), `npm run e2e:ui` **47 scénarios** (37), `npm run test:sql` **1164
    assertions** inchangées, `scripts/verify-formulaire.sh` **45 contrôles** avec six dégradations
    volontaires qui le font réellement échouer, huit captures produites **et observées**.
  - **Le parcours « transition bloquée → saisie → transition réussie » de la Definition of Done
    n'est pas atteignable** : il exige une session et un contrôle de transition dû par `CRM-041`,
    que le plan ordonne après cette unité. **INC-062**, trois options, arbitrage attendu. L'unité
    reste `[~]`.

#### Corrigé

- **Une case à cocher de 20 px n'existait pas dans le CSS produit** — décision 162, trouvée par
  `scripts/lib/classes-css.mjs` et non à l'œil. L'échelle d'espacement de `docs/DESIGN_SYSTEM.md`
  §3 est fermée et `--spacing-5` n'est pas déclarée : la classe `size-5` n'était **pas engendrée du
  tout**, en silence, et la case perdait sa taille. Portée à `size-6` (24 px), valeur de l'échelle.
  Deuxième occurrence du mode de défaillance qui avait fait disparaître `min-w-0` à `CRM-007`.

- **Un harnais déclarait vert un rejeu de migrations qu'il n'attendait pas, et rendait la main sur
  une base à moitié migrée** — INC-060, décision 157. L'étape 2 de `scripts/verify-authz.sh`
  enchaînait `docker compose up -d migrations-runner` et la lecture de `.State.ExitCode`. MESURÉ :
  l'inspection lit `0` alors que `Status` vaut encore `running` — c'est le code de l'exécution
  **précédente**. Deux conséquences : le contrôle était **complaisant**, et le harnais rendait la
  main pendant que le runner rejouait encore le répertoire. Entre les migrations 3 et 10,
  `tracks_lecture_membre` revenait à sa forme de `CRM-003` — les droits fins de `CRM-012` cessant
  d'être appliqués —, et `npm run test:sql` lancé dans cette fenêtre rendait **trois assertions
  rouges** dans `0011_droits_fins.test.sql`, dont la **preuve de refus n° 4**. Corrigé par
  `docker compose run --rm`, **synchrone**, et par un contrôle de plus qui vérifie l'**état final
  de la base** plutôt qu'un code de conteneur. Troisième occurrence du mécanisme des décisions 108
  et 135. Aucun comportement du produit n'est modifié.
  **`scripts/verify-migrations.sh` porte le même défaut et n'est pas corrigé** : livrable de
  `CRM-003`, unité `[x]` — INC-060, arbitrage attendu.
- **Un harnais de preuves désactivait la garde centrale de `CRM-034` derrière lui** — INC-055,
  décision 143. `scripts/verify-cards.sh` restaurait son état en rejouant `0011_cards.sql` **seul**,
  dont la section 7 rend à `authenticated` l'`UPDATE` de table sur `cards` — ce que
  `0012_move_card.sql` retire précisément pour rendre `move_card` incontournable. MESURÉ sur une
  base saine, avant et après son passage : le privilège passait de `false` à `true`, et
  `npm run test:sql` de « aucune anomalie » à **huit assertions en échec**. Le harnais annonçait
  pendant ce temps « aucune anomalie » : il disait vrai de ce qu'il mesurait, et laissait derrière
  lui une base où la porte qu'il venait de vérifier était rouverte. **Le défaut est antérieur à
  `CRM-036` : il date de `CRM-034`.** Il rejoue désormais sa migration **et celles qui la
  complètent**, c'est-à-dire ce que le `migrations-runner` produit. Aucun comportement du produit
  n'est modifié.
- **Une dégradation qui ne prouvait plus rien, réécrite plus fort.** Découverte par la correction
  ci-dessus : la dégradation *b* de `scripts/verify-cards.sh` exerçait le `WITH CHECK` de
  `cards_maj` par un `PATCH` de `channel_id`, colonne fermée au niveau **privilège** depuis
  `CRM-034`. Elle ne l'exerçait donc que grâce à l'état dégradé décrit ci-dessus — c'est-à-dire
  grâce au défaut lui-même. Réécrite **en deux temps** — refus par le seul privilège, puis
  `WITH CHECK` réellement exercé une fois le privilège rendu —, elle mesure désormais chaque
  barrière séparément. Le harnais passe de 37 à **38 contrôles hors suites** (44 à 45 au total).

#### Ajouté

- **L'identité Git de l'exécution a dû être corrigée, et le fait est consigné** — INC-034 point 2,
  troisième occurrence, décision 159. Le conteneur neuf rend `user.email` =
  `noreply@anthropic.com` ; le commit documentaire de l'unité a été créé et poussé sous cette
  identité avant que l'écart ne soit vu. Configuration locale reposée à
  `P2Enjoy <contact@p2enjoy.studio>`, les deux commits de l'exécution réécrits et republiés. Aucun
  commit antérieur n'est touché. Le correctif durable — script d'amorçage ou variable
  d'environnement — reste dû.
- **`CRM-010` est close : ses six fonctions sont enfin toutes prouvées, et INC-013 s'éteint.**
  Les quatre fonctions qu'INC-013 avait retirées à l'unité faute de tables — `app.can_read_track`,
  `app.can_read_channel`, `app.can_write_channel`, `app.can_read_card` — existent depuis `CRM-012`
  et `CRM-040`. Sa Definition of Done n'est **pas** réécrite à quatre : elle est redevenue
  satisfaisable telle qu'elle est, et l'unité a été reprise pour la satisfaire (décision 155).
  - `docs/SPEC-permissions-rls.md` **§3.8**, écrit après mesure et committé avant tout code : les
    trois exigences rendues vérifiables — l'égalité que les quatre fonctions doivent respecter, le
    tableau des six cas de récursion avec leurs résultats mesurés, et le recensement des
    `SECURITY DEFINER`.
  - **La matrice à travers des lignes réelles** — ce qu'INC-013 nommait comme manquant : 64
    triplets construits par des lignes distinctes, aucune divergence avec `app.resolve_access`, et
    une discrimination qui interdit l'oracle dégénéré — 10 tracks sur 16, 38 channels sur 64 en
    lecture, 27 sur 64 en écriture. `can_read_card` délègue strictement à `can_read_channel`.
  - **L'absence de récursion démontrée en la provoquant sur `tracks`, `channels` et `cards`** : la
    fonction livrée répond avec le filtrage exact de la matrice, sa jumelle `SECURITY INVOKER`
    épuise la pile en **`54001`**, les trois fois. `docs/SPEC-permissions-rls.md` §3.3 l'affirmait
    depuis `CRM-012` sans qu'aucune assertion ne le tienne.
  - **Le `search_path` devient un recensement** plutôt qu'une liste : aucune fonction
    `SECURITY DEFINER` d'`app` ou de `public` sans `search_path` vide — 18 sur 29 —, et la preuve
    tombera d'elle-même le jour où une unité en ajoutera une sans le sien.
  - **Preuve d'intégration hors interface sur les quatre fonctions** : sous PostgREST, avec les
    jetons réels des trois profils du seed, `tracks`, `channels` et `cards` rendent 4/6/9 à
    l'administratrice et au business developer, **3/4/4** au `viewer` fermé sur un track par un
    droit fin, et zéro ligne avec un `200` à l'anonyme.
  - `supabase/tests/0002_fonctions_autorisation.test.sql` passe de 128 à **153 assertions** ;
    `scripts/verify-authz.sh` de 26 à **35 contrôles**, dont **quatre dégradations nouvelles** qui
    font tomber la suite lorsque l'une des quatre fonctions est réécrite de travers.
  - **Aucune migration n'est modifiée** : le produit est inchangé, ce sont ses preuves qui le
    rattrapent.
  - **Un garde-fou figé a échoué comme prévu et a été révisé** : le compteur d'assertions de
    `scripts/verify-harness.sh` passe de 1139 à **1164**, dans le même changement que les preuves
    qu'il compte. `SCENARIOS_API` et `SCENARIOS_UI` restent à 291 et 37.
  - **Deux anomalies relevées par le rejeu des vingt-trois harnais ne viennent pas de cette unité,
    et aucune n'est masquée** : `scripts/verify-scripts.sh` 51 sur 52 (INC-044, défaut d'hôte
    connu) et `scripts/verify-cards.sh` 44 sur 45 — **défaut réel et nouveau, INC-061** : sa
    section 10 rejoue `npm run test:sql` avant que son `trap` ne retire ses cinq cards de preuve,
    et trois assertions de `0015_colonnes_protegees.test.sql` comptent les neuf cards du seed.
    Livrable de `CRM-040`, non corrigé ici — arbitrage attendu.

- **`CRM-014` — les douze preuves de refus sont rassemblées, comptées, et l'absence des cinq
  impossibles est figée.** `e2e/api/preuves-refus.spec.ts`,
  `supabase/tests/0016_preuves_refus.test.sql`, `scripts/verify-preuves-refus.sh`,
  `docs/SPEC-permissions-rls.md` §7.1 à §7.4.
  - **Sept preuves sur douze sont acquises, et le périmètre est mesuré, non estimé** (décision 146).
    Les douze scénarios de `docs/SPEC-permissions-rls.md` §7 ont été rejoués à la main contre la
    pile réelle **avant** d'écrire la spécification : n° 1 à 5, n° 10 et n° 11 sont livrables ; les
    n° 6, 7, 8, 9 et 12 portent sur des tables ou une fonction **qui n'existent pas**.
  - **La preuve n° 3 sur les cards n'existait nulle part**, alors que l'en-tête de
    `e2e/api/cards.spec.ts` l'annonçait — INC-057, consignée sans être corrigée dans le fichier
    d'une autre unité. Elle est livrée ici, sur une chaîne complète créée dans un second workspace
    — workspace, track, workflow, nœud, étape, channel, card —, constatée présente avec la clé de
    service puis invisible aux trois profils du workspace A.
  - **La preuve n° 11 passe de trois tables à douze.** `CRM-008` l'exerçait sur les seules tables du
    socle, `track_members` et `channel_members` étant alors vides. Les douze tables métier sont
    aujourd'hui peuplées et **énumérées**, jamais échantillonnées.
  - **La preuve n° 10 obtient son effet sans porter sa règle, et le dit** (décision 148). Un
    administrateur qui tente de se retirer son rôle est bien sans effet — mesuré —, mais parce que
    `workspace_members` ne porte **aucune** politique (INC-014), non parce qu'une règle protège le
    dernier administrateur. Trois assertions figent ce zéro : le jour où INC-014 sera arbitrée,
    elles deviendront rouges, et c'est alors que la règle devra être écrite.
  - **Les cinq absences sont figées par des assertions**, jamais compensées par une preuve de
    substitution : `404` / `PGRST205` pour une table, `404` / `PGRST202` pour une fonction,
    inventaire vide pour `storage.buckets`. Chacune deviendra rouge à la naissance de son objet.
  - **UNE PRÉDICTION DE LA SPÉCIFICATION ÉTAIT FAUSSE, ET LA DÉGRADATION L'A ÉTABLIE**
    (décision 151). Le §7.4 annonçait que retirer `cards_lecture` ferait échouer trois scénarios ;
    MESURÉ, **aucun** n'échoue et le fichier reste vert sur ses trente-sept. Ce n'est pas un défaut
    du fichier mais une propriété structurelle : une suite de preuves de refus mesure une **borne
    supérieure** des droits — un produit devenu plus strict satisfait toutes ses assertions. La
    détection du sur-refus est donc portée par l'inventaire pgTAP des 41 politiques, et celle du
    sur-accès par les scénarios. La spécification est corrigée, pas le contrôle relâché.
  - **Test unitaire dédié** : `supabase/tests/0016_preuves_refus.test.sql`, **46 assertions** —
    l'inventaire des politiques nom par nom **et** par un compte, la RLS activée sur toutes les
    tables, les douze conditions de validité de la preuve n° 11, les causes en base des preuves
    n° 1, 4 et 5, et les sept assertions d'absence.
  - **Test d'intégration dédié, hors interface** : `e2e/api/preuves-refus.spec.ts`, **37
    scénarios**, avec les jetons réels des trois profils obtenus par la véritable route de
    connexion.
  - **Harnais rejouable et non complaisant** : `scripts/verify-preuves-refus.sh`, **26 contrôles**,
    21 hors suites. Il dégrade réellement le produit **dans les deux sens** — politique retirée,
    politique permissive —, mesure ce qui échoue et **où**, et compare l'inventaire des politiques
    à celui relevé avant dégradation.
  - **Il ne rejoue aucune migration** (décision 150). Quatre harnais ont laissé la base dégradée en
    rejouant un préfixe incomplet de l'historique (INC-055) ; celui-ci recrée la politique retirée
    à partir de sa définition **lue en base** avant retrait, jamais réécrite de mémoire.
  - Compteurs de `scripts/verify-harness.sh` révisés dans le **même** changement : 1093 → **1139**
    assertions, 254 → **291** scénarios d'API.

- **`CRM-013` — l'adresse d'une affaire cesse d'être réécrivable.**
  `supabase/migrations/0014_colonnes_protegees.sql`, `docs/SPEC-permissions-rls.md` §4.4.
  - **`cards.email_local_part` n'est plus modifiable par un client.** Le privilège `UPDATE` est
    retiré à `authenticated` sur cette seule colonne, par la forme énumérative que PostgreSQL
    impose : `revoke update` de table, puis `grant update (…)` sur les **douze** colonnes qui
    restent ouvertes.
  - **Ce que cela corrige était une propriété de sécurité fausse, pas un confort.** MESURÉ avant
    correction, avec le jeton réel de l'administratrice : un `PATCH` remplaçait les quarante bits
    de hasard de l'adresse par `c-00000000`, en `200`. La non-devinabilité sur laquelle
    `docs/SCHEMA.md` §5 fonde l'adresse entrante d'une affaire était rendue au client par une
    simple mise à jour.
  - **La lecture reste ouverte, et l'insertion inchangée.** Une adresse de card est une
    **identité**, non un secret. Et le chemin d'insertion était déjà sûr — MESURÉ : le trigger de
    `CRM-040` écrase la valeur fournie. Le fermer aurait refusé une requête que le produit accepte
    sans dommage.
  - **INC-050 est close, par exécution et non par arbitrage** : les deux branches attendues ne
    portaient que sur l'attribution de la colonne à une unité, non sur son état final. L'état posé
    coïncide désormais exactement avec le bloc `GRANT` du §5.5 de `docs/SPEC-workflow-engine.md`.
  - **Preuves** : `supabase/tests/0015_colonnes_protegees.test.sql` (41 assertions),
    `e2e/api/colonnes-protegees.spec.ts` (12 scénarios, jetons réels des trois profils),
    `scripts/verify-colonnes-protegees.sh` (50 contrôles, non complaisant).
  - **`CRM-013` reste `[~]`** : cinq de ses six cibles portent sur des tables qui n'existent pas
    encore, et les preuves de refus n° 6 et n° 8 restent hors d'atteinte. Chaque absence est figée
    par une assertion qui deviendra rouge à la naissance de sa table.

- **`CRM-036` — les valeurs de formulaire, et la sixième vérification de `move_card`.**
  `supabase/migrations/0013_valeurs_champs.sql`, `docs/SPEC-form-composer.md` §6.
  - **La table `public.card_field_values`**, réponse d'une card aux questions de son workflow, avec
    sa clé primaire composite `(card_id, field_id)` : une card porte au plus une valeur par champ.
  - **Trois clés étrangères composites** articulées autour de `workflow_id` : une valeur ne peut
    **pas** répondre, pour une card donnée, à la question d'un autre workflow. MESURÉ dans les deux
    sens. La première exigeait une unicité que `cards` ne portait pas — `UNIQUE (id, workflow_id)`
    lui est ajoutée, sans changer aucun comportement puisque `id` est déjà clé primaire.
  - **La validation par type est un trigger, et un `CHECK` ne pouvait pas la porter** : MESURÉ,
    « cannot use subquery in check constraint ». Les quinze types sont validés — `money` refuse une
    chaîne, `checkbox` refuse « true », `date` refuse ce qui ne se convertit pas, `url` refuse
    `javascript:`, et **un `select` refuse une clé absente de ses `choices`**, ce qui clôt le point
    ouvert n° 4 du §8 du côté qui compte, celui des réponses.
  - **LA SIXIÈME VÉRIFICATION DE `move_card` EST ÉCRITE — INC-047 est close.** `CRM-034` en livrait
    cinq sur six. La sixième contrôle l'**union** des champs `required` de l'étape cible et des
    `require_fields` de la transition empruntée, **moins** les champs archivés et les identifiants
    que la jointure ne résout pas. Refus `missing_required_fields`, `400`, dont le `DETAIL` porte
    **la liste des clés manquantes** ordonnée par position — le message que la Definition of Done de
    `CRM-034` nommait sans pouvoir le livrer.
  - **`app.valeur_de_champ_est_vide`**, seule définition de « non renseigné » du produit :
    `NULL`, `'null'::jsonb`, chaîne vide ou d'espaces, tableau vide. `false`, `0` et `"0"` sont des
    **réponses** — confondre les deux rendrait une case à cocher impossible à satisfaire par la
    négative.
  - **`app.can_write_card`**, symétrique d'`app.can_read_card` : une table fille ne dispose que d'un
    `card_id`, et aucune politique d'écriture ne peut atteindre le channel sans cette jointure.
    `app.can_read_card`, livrée sans usage par `CRM-040`, a ici son **premier appelant réel**.
  - Trois politiques RLS, **aucune suppression exposée** — vider un champ, c'est écrire une valeur
    vide —, et un refus **double** : ni privilège `DELETE`, ni politique.
  - **Seed repris dans le même changement** : quatorze valeurs sur six cards, dont une **vidée
    explicitement** pour que « une ligne présente n'est pas une valeur renseignée » soit démontré en
    permanence, une portée par un champ **archivé**, et une paire de cards à la même étape dont
    l'une passe et l'autre non. `require_fields` cesse d'être vide : « Démarrer la réalisation »
    exige `lien-proposition`, seule donnée qui exerce le second membre de l'union.
  - `supabase/tests/0014_valeurs_champs.test.sql` : **98 assertions**.
    `e2e/api/valeurs-champs.spec.ts` : **22 scénarios**, jetons réels des trois profils.
    `scripts/verify-valeurs-champs.sh` : **33 contrôles**, éprouvé par trois dégradations réelles.

#### Corrigé

- **Trois garde-fous mesuraient l'âge de la base, non le produit — INC-056.** Sur une base créée de
  zéro, trois contrôles de `CRM-031`, `CRM-035` et `CRM-036` échouaient : ils comptaient à l'échelle
  du workspace les transitions à `require_fields` non vide, et le seed pose ce tableau **avant** de
  créer la copie de workflow, laquelle en hérite (INC-037). Le comportement du produit est
  **inchangé** ; les trois contrôles comptent désormais sur le workflow global, et l'héritage de la
  copie est compté séparément plutôt que masqué.
- **Un harnais laissait le produit dégradé en sortant, et c'est `npm run test:sql` qui l'a dit.**
  La première écriture de `scripts/verify-colonnes-protegees.sh` rejouait la migration 12 puis la
  14, sans la 13 — qui redéfinit `move_card` avec sa sixième vérification. Troisième occurrence du
  même mode de défaillance (décisions 108, 135). La séquence de restauration est désormais
  12 → 13 → 14, et un contrôle explicite constate que `move_card` a retrouvé sa sixième garde.
- **`scripts/verify-valeurs-champs.sh` rouvrait `cards.email_local_part` en sortant**, et
  annonçait pendant ce temps « 33 contrôles, aucune anomalie ». Il rejoue la migration 12 en trois
  endroits sans rejouer la 14 derrière — un défaut que la livraison de `CRM-013` a **créé
  rétroactivement**, ce harnais étant antérieur à cette migration. La 14 suit désormais chacun des
  trois rejeux, le ménage de sortie la rejoue, et un contrôle neuf **constate** la colonne
  refermée. `scripts/verify-cards.sh` reçoit la même chaîne.
- **Les vingt-deux harnais ont été passés un par un**, l'état du privilège étant relevé après
  chacun : c'était le seul à fuir.

- **`value` est nullable, et une mesure l'a imposé — INC-054.** `docs/SCHEMA.md` §4 exigeait
  `NOT NULL` avec `'null'::jsonb` pour « explicitement vide ». MESURÉ : PostgREST convertit un
  `null` JSON en **SQL NULL** et ne sait produire `'null'::jsonb` par aucune écriture. La contrainte
  rendait donc « vider un champ `money` » **impossible depuis le produit** — chaîne vide refusée par
  la validation de type, SQL NULL par la colonne, aucune suppression exposée. Défaut trouvé par
  l'échec du **seed**, premier client réel du produit.
- **Un `revoke all` manquait sur `card_field_values`, et le « refus double » n'existait pas.**
  MESURÉ : les privilèges par défaut de l'image Supabase accordent `DELETE`, `INSERT` et `UPDATE` à
  `anon` **et** `authenticated` sur toute table neuve — c'est la décision 80 sur les *fonctions*,
  dont la conséquence pour les *tables* n'avait jamais été tirée. Défaut trouvé par la suite pgTAP
  de l'unité elle-même, corrigé dans le même changement.
- **Deux lignes du contrat d'API corrigées après mesure**, plutôt que les tests relâchés : une
  violation de clé étrangère rend `409` et non `400` ; un `DELETE` refusé à un rôle **authentifié**
  rend `403` et non `401`.

#### Modifié

- **Six garde-fous figés par des unités précédentes sont devenus rouges comme prévu, et ont été
  révisés — aucun n'a été retiré** (mécanisme de la décision 51, neuvième occurrence) : les deux
  assertions d'INC-047 dans `0013_move_card.test.sql` et `move-card.spec.ts` sont **retournées** ;
  les trois constats de `require_fields` vide **comptent** désormais ; et l'assertion d'absence de
  `card_field_values` dans `0012_cards.test.sql` constate la présence, plus la conséquence qui
  comptait — `app.can_read_card` a son premier appelant.
- **INC-037 est aggravée, non corrigée** : MESURÉ, `copy_workflow_to_track` recopie le
  `require_fields` de sa source, alors que la copie ne reçoit aucun champ. Une exigence déclarée sur
  une copie n'exige donc **rien**. Le comportement reste inchangé — il appartient à `CRM-032` — et
  l'écart est **compté** par un scénario.
- `docs/SPEC-permissions-rls.md` §3.7 et §4, `docs/SCHEMA.md` §4, `docs/SPEC-workflow-engine.md`
  §5.3, §5.7, §5.9, §8 et §9, `docs/SPEC-seed.md` §2.13, `docs/PROD_MIGRATIONS.md` §3,
  `docs/DAT.md`, `docs/manual.md` chapitres 4.3, 5, 6, 23 et 24, `webapp/src/lib/database.types.ts`
  et son test de types mis à jour dans le même changement.

#### Ajouté (unités précédentes)

- **`CRM-034` — `move_card` : le graphe du workflow devient opposable.**
  `supabase/migrations/0012_move_card.sql`, `docs/SPEC-workflow-engine.md` §5.
  - **La fonction `public.move_card(card_id, to_step_id, comment)`**, seul chemin par lequel une
    card change d'étape. Elle rend la ligne mise à jour — donc un **objet** JSON pour PostgREST, non
    un tableau —, ce qui évite au client une relecture qu'une politique pourrait refuser entre-temps.
  - **Cinq vérifications, dans un ordre qui compte** : la card existe, est visible et **active** ;
    l'appelant a le droit d'**écriture** sur son channel ; l'étape cible appartient au workflow de la
    card ; une transition est **déclarée** de l'étape courante vers elle ; le commentaire est fourni
    si la transition l'exige. Une card archivée ou en corbeille est traitée comme absente.
  - **La règle de discrétion** : une card d'un channel fermé par un droit fin rend `card_not_found`,
    jamais `forbidden` — répondre « interdit » confirmerait son existence à qui n'a pas le droit de
    la connaître. Un lecteur de son propre workspace obtient bien `forbidden`.
  - **`entered_step_at` remise à l'instant du déplacement** et **`position` recalculée en fin de la
    colonne d'arrivée** : le trigger d'attribution de `CRM-040` est un `BEFORE INSERT` et ne voyait
    pas les déplacements, ce qui aurait laissé deux cards au même rang.
  - **LA PROTECTION DE COLONNE, sans laquelle la garde ne garderait rien.** `authenticated` perd
    l'`UPDATE` de **table** sur `cards` ; treize colonnes lui sont rendues nommément. Mesuré avec le
    jeton réel de l'administratrice : `PATCH` de `current_step_id` → **`403`/`42501`**, `PATCH` de
    `description` → `204`. C'est la **preuve de refus n° 5** de `docs/SPEC-permissions-rls.md` §7,
    et le chevauchement de Definition of Done avec `CRM-013` est tranché de ce côté (INC-049).
  - **Preuve de refus n° 1 acquise**, et la discrétion prouvée **par le même jeton** dans ses deux
    sens — seule façon d'exclure que l'écart vienne du profil plutôt que de la règle.
  - `supabase/tests/0013_move_card.test.sql` : **73 assertions**, les cinq vérifications chacune
    dans les **deux** sens, les colonnes ouvertes énumérées une par une, et le contournement refusé
    sous le rôle réel.
  - `e2e/api/move-card.spec.ts` : **26 scénarios** hors interface, les treize lignes du contrat du
    §5.8, chaque refus **relisant la ligne** pour la constater inchangée.
  - `scripts/verify-move-card.sh` : **56 contrôles**, éprouvé par **trois dégradations réelles** —
    privilège de colonne rendu, `anon` retrouvant `EXECUTE`, vérification n° 4 retirée. Il prouve en
    outre la **convergence** : un `grant update on public.cards to authenticated` posé à la main est
    **refermé** par un rejeu de la migration.

#### Modifié

- **Quatre assertions figées par des unités précédentes ont été retournées**, aucune retirée
  (mécanisme de la décision 51, onzième occurrence) : trois dans `supabase/tests/0012_cards.test.sql`
  — dont un `lives_ok` devenu `throws_ok` et un droit de **table** devenu un droit de **colonne** —,
  et une dans `webapp/src/lib/database.types.test-d.ts`, qui annonçait littéralement « une fonction
  de plus les rendrait rouges ».
- `webapp/src/lib/database.types.ts` régénéré : `move_card` est la deuxième fonction appelable de
  `public`, et son type de retour confirme qu'elle rend la ligne.
- `README.md` : `scripts/verify-cards.sh` et `scripts/verify-droits-fins.sh` manquaient à la liste
  des harnais, omission de leurs unités respectives ; ajoutés avec `scripts/verify-move-card.sh`.

#### Limites nommées

- **La sixième vérification n'est pas écrite** — INC-047. « Les champs requis de l'étape cible sont
  renseignés » lit `card_field_values`, due par `CRM-036`. Refuser toute transition dont l'ensemble
  exigé n'est pas vide interdirait — mesuré sur le seed — les entrées en négociation, en signature
  et les **quatre** transitions « Marquer perdu », c'est-à-dire le parcours que la garde est censée
  garder ; prétendre vérifier sans vérifier serait un faux vert. **Le message listant les clés
  manquantes n'existe donc pas non plus.** `CRM-034` reste `[~]`.
- **Le commentaire fourni n'est conservé nulle part** — INC-048, `CRM-043`. Il est exigé, contrôlé,
  et perdu.
- **Aucun `card_event`** n'est écrit (`CRM-044`), et aucune cadence de relance n'est arrêtée : aucune
  table n'en porte, aucune unité n'en prévoit.
- **Aucun écran, aucune capture** : le board est `CRM-041`, et la webapp reste un appelant anonyme
  faute d'écran de connexion (INC-021) — onzième unité consécutive.
- **Trois contradictions relevées et NON résolues**, consignées pour arbitrage : INC-050, le §5.5 se
  contredit sur `email_local_part` — comportement **laissé inchangé**, la colonne reste ouverte
  jusqu'à `CRM-013` ; INC-051, la ligne i du §5.8 nomme un profil que le seed ne peut pas mettre en
  défaut ; INC-052, « un commentaire vide n'est pas un commentaire » ne refuse pas une tabulation,
  `btrim` à un argument ne retirant que des espaces.

#### Contrat de déploiement

- **Migration 12 — changement de contrat pour tout appelant existant.** `authenticated` perd
  l'`UPDATE` de table sur `cards` : toute intégration qui écrivait `current_step_id` par un `PATCH`
  direct recevra `403` et **doit passer par `move_card`**. `service_role` n'est pas touché.
  `docs/PROD_MIGRATIONS.md` §3 en porte le détail, le contrôle préalable et le retour arrière.

#### Ajouté

- **`CRM-040` — les cards : l'objet métier principal existe enfin.**
  `supabase/migrations/0011_cards.sql`, `docs/SPEC-cards.md`.
  - **La table `public.cards`** : titre, description, responsable, montant et devise, probabilité de
    surcharge, prochaine action et échéance, position fractionnaire, archivage, corbeille, et une
    colonne générée `search_tsv` indexée en GIN. Cinq index, dont l'unicité **globale** de l'adresse.
  - **Trois clés étrangères composites plutôt que trois triggers** (décision 109) : une card ne peut
    mentir ni sur son workspace, ni sur le workflow de son channel, ni sur l'appartenance de son
    étape à ce workflow. La troisième livre **gratuitement la vérification n° 3 des six de
    `move_card`**, que `CRM-034` n'aura pas à écrire.
  - **L'adresse email de la card est générée** — `c-<8 caractères base32 Crockford>`, environ
    1,1 × 10¹² possibilités —, et une valeur fournie par le client est **ignorée et remplacée**. La
    boucle de réessai du trigger ne garantit rien : c'est l'index unique qui garantit, et le §3.3 de
    la spécification le dit explicitement (décision 112).
  - **`app.can_read_card` est livrée, et INC-013 est close** — la quatrième et dernière des fonctions
    d'autorisation différées. Elle n'est **pas** employée par les politiques de `cards`, qui jugent
    sur `channel_id`, colonne de la ligne : une politique qui relirait sa propre table ferait rendre
    `403` à toute création (décision 110, leçon de la décision 107). Ses appelants sont les tables
    filles à venir.
  - **Les droits fins s'appliquent dès la première card** : contrairement à `tracks` et à `channels`,
    cette table naît avec `app.can_read_channel` et `app.can_write_channel` dans ses politiques.
    INC-024 et INC-030 n'ont pas d'équivalent ici.
  - **La garde d'archivage d'un nœud occupé est écrite, et INC-031 est close** (décision 111). Un
    nœud du catalogue qu'une card **active** occupe ne peut plus être archivé (`42501`,
    `node_occupied`) ; une card archivée ou en corbeille n'occupe rien. Deux harnais livrés par des
    unités précédentes l'exigeaient nommément.
  - **Archiver et mettre à la corbeille sont deux gestes distincts**, tous deux réversibles. Aucun
    privilège `DELETE` n'est accordé, à personne.
  - **Seed** : neuf cards, dont une archivée, une en corbeille et une sans responsable ni montant,
    sur quatre channels et trois tracks.
  - **Preuves** : `supabase/tests/0012_cards.test.sql` **88 assertions** ; `e2e/api/cards.spec.ts`
    **24 scénarios** avec les jetons réels des trois profils seedés ; `scripts/verify-cards.sh`
    **44 contrôles**, éprouvé par trois dégradations réelles.

#### Corrigé

- **`docs/SPEC-cards.md` §6.1 rectifié avant d'être publié** : le `WITH CHECK` d'une politique
  `for update` y était présenté comme indispensable. MESURÉ sur une politique sonde, il ne l'est
  pas — PostgreSQL **réutilise le `USING`** lorsque `with check` est omis. La clause est conservée
  pour la lisibilité, le fait qu'elle soit redondante est écrit, et la dégradation du harnais la rend
  **permissive** plutôt que de la retirer : la retirer ne dégradait rien et rendait la preuve
  complaisante sans que rien ne le signale.

#### Modifié

- **Sept assertions figées par des unités précédentes ont échoué comme prévu, et ont été révisées**
  (mécanisme de la décision 51, dixième occurrence) : dans `0002`, `0006`, `0007` et `0011`, ainsi
  que dans `scripts/verify-authz.sh`, `scripts/verify-catalogue.sh` et `scripts/verify-workflows.sh`.
  **Aucune n'a été retirée** : chacune est **retournée** — de « la fonction est absente » à « la
  fonction est livrée », de « deux triggers » à « trois triggers, et le troisième est nommé », et la
  dégradation d'INC-013 crée désormais l'inverse de ce qu'elle créait.
- **`e2e/api/coherence-workflow.spec.ts` K4 révisé, et dédoublé** : sur un channel **occupé**, c'est
  désormais la clé de `cards` qui refuse d'abord un workflow introuvable. Un second scénario, sur un
  channel vide, conserve la preuve d'origine de `CRM-033`.
- **`scripts/verify-coherence-workflow.sh`, dégradation a** : elle visait un channel du seed devenu
  occupé, et mesurait donc la clé de `CRM-040` au lieu du trigger de `CRM-033`. Elle porte désormais
  sur un channel **jetable**, créé pour elle et détruit aussitôt.

- **`CRM-012` — les droits fins par track et par channel deviennent opposables.**
  `supabase/migrations/0010_droits_fins.sql`.
  - **Trois des quatre fonctions `can_*`** que `docs/SPEC-permissions-rls.md` §3 annonçait depuis
    `CRM-000` sont livrées : `app.can_read_track`, `app.can_read_channel`, `app.can_write_channel`.
    Leur motif d'attente — la table de destination n'existait pas — est éteint depuis `CRM-020` et
    `CRM-021`. `app.can_read_card` reste différée, `cards` arrivant à `CRM-040` (INC-013,
    décision 103).
  - **Les politiques de lecture de `tracks` et de `channels` appliquent le droit fin** : un
    `track_members.access = 'none'` masque désormais le track **et tous ses channels**, et un
    `channel_members.access = 'member'` en rouvre un sous un track fermé. INC-024 et INC-030 sont
    closes.
  - **`track_members` et `channel_members` portent enfin des politiques** — aucun chapitre ne les
    nommait, lacune ouverte en INC-045. Lecture par l'administrateur du workspace **et** par
    l'intéressé pour sa propre ligne ; insertion, mise à jour et **suppression** réservées à
    l'administrateur, la suppression étant exposée parce que retirer un droit fin n'est pas
    supprimer une donnée mais revenir à l'accès hérité (décision 105).
  - **Un administrateur n'est jamais restreint** : une ligne restrictive posée sur son compte est
    acceptée, lisible, et sans effet tant qu'il administre. Le seed en pose une pour que la règle
    soit démontrée en permanence, et non seulement dans une suite de tests.
  - **Le seed pose quatre droits fins** (`docs/SPEC-seed.md` §2.11), un par situation de la matrice
    du §2.2. Farida Nowak ne voit plus que trois des quatre tracks, et un seul des trois channels
    de « Conseil & IA ». C'est la première fois qu'un compte du seed voit autre chose qu'un autre.
  - Preuves : `supabase/tests/0011_droits_fins.test.sql` (**71 assertions**),
    `e2e/api/droits-fins.spec.ts` (**15 scénarios**, les treize lignes du contrat d'API du §4.2 avec
    les jetons réels des trois profils), et `scripts/verify-droits-fins.sh`, non complaisant —
    éprouvé par trois dégradations réelles, chacune restaurée et la restauration **constatée**.

#### Corrigé

- **`CRM-012` — une politique qui relit sa propre table casse `insert … returning`.** Défaut réel,
  introduit puis corrigé dans le même changement, et trouvé par les preuves de `CRM-020`. Le
  `RETURNING` d'un `INSERT` est soumis à la politique `SELECT` ; une fonction `STABLE` ne voit pas
  la ligne écrite par l'instruction en cours. Toute création de track ou de channel par un
  administrateur rendait `403`. Les politiques évaluent désormais les **colonnes de la ligne**
  (`app.resolve_track_access`, `app.resolve_channel_access`) au lieu de relire la table. Règle
  générale écrite en `docs/SPEC-permissions-rls.md` §3.5, régression figée par quatre assertions
  (décision 107).
- **`CRM-012` — un refus de suppression ne lève aucune erreur.** Le `USING` d'une politique
  `for delete` **filtre** les lignes : la commande réussit, rien n'est supprimé, PostgREST rend
  `200`. Une preuve de suppression refusée qui ne relit pas la ligne est verte que la règle tienne
  ou qu'elle ait été retirée. Le contrat du §4.1 et quatre assertions ont été corrigés en
  conséquence (décision 106).
- **`CRM-020`, `CRM-021` — deux scénarios d'API détruisaient des données du seed.** `T6` et `C6`
  supprimaient par prédicat des lignes de droits fins qu'ils n'avaient pas toutes créées, et
  amputaient le seed à chaque exécution de `npm run e2e:api`. Invisible tant que les tables
  restaient vides (décision 108).
- **`CRM-020` — `scripts/verify-tracks.sh` laissait le produit dégradé.** Il réappliquait
  `0003_tracks.sql` seule, ce qui ramenait `tracks_lecture_membre` à sa version sans droits fins.
  Il rejoue désormais la paire `0003` + `0010`, dans l'ordre du `migrations-runner`. La dépendance
  d'ordre est inscrite dans `docs/PROD_MIGRATIONS.md` §3.

- **`CRM-035` — un workflow porte désormais son formulaire.**
  `supabase/migrations/0009_champs_formulaire.sql`.
  - **`public.form_fields`** : les questions posées à propos d'une card, déclarées pour un
    **workflow** et non pour un channel. Quinze types, unicité **totale** de la clé par workflow —
    un champ archivé garde la sienne (décision 96) —, `position` attribuée par trigger dans la
    portée du workflow, et deux exigences d'options que la base tient plutôt que de laisser naître
    un formulaire cassé : un `select` a au moins un choix, un `money` a une devise ISO 4217
    (décision 94).
  - **`public.form_field_rules`** : la visibilité d'un champ à une étape — `hidden`, `visible`,
    `required` —, l'**absence** de règle valant `visible`. **Trois clés étrangères composites**
    articulées autour de `workflow_id` rendent structurellement impossible une règle croisant deux
    workflows, mesuré dans les **deux** sens : quel que soit le workflow déclaré, l'une des deux
    clés attrape l'erreur (décision 95).
  - **Sept politiques RLS** : lecture par les membres du workspace, écriture par les `admin`, et une
    asymétrie de suppression assumée — une **règle** se supprime, un **champ** s'archive, sans
    politique ni privilège `DELETE`. Le refus est double, et la dégradation n° 3 du harnais le
    prouve en accordant le privilège pour constater que la politique tient encore.
  - **Seed** : sept champs sur le workflow par défaut, dont **un archivé**, couvrant sept types ;
    quinze règles couvrant les trois visibilités, dont deux `visible` **explicites** ; et vingt-sept
    couples champ × étape laissés **sans règle**, sans quoi la valeur par défaut serait écrite sans
    être démontrée.
  - **Preuves** : `supabase/tests/0010_champs_formulaire.test.sql` (61 assertions),
    `e2e/api/champs-formulaire.spec.ts` (25 scénarios, jetons réels des trois profils),
    `scripts/verify-champs-formulaire.sh` (30 contrôles hors suites, trois dégradations réelles).
  - **Aucun écran** : la grille champ × étape suppose un écran d'administration authentifié
    (INC-021). Les règles sont prouvées en base et par l'API.
  - **Deux limites nommées, non masquées.** `required` est une **déclaration sans garde** tant que
    `move_card` n'existe pas (`CRM-034`, non commencée faute de cible — INC-043), et un workflow
    **copié** vers un track naît **sans champ** : `copy_workflow_to_track` n'en copie aucun, le
    comportement reste inchangé, et l'écart est **compté** par trois assertions révisées (INC-037,
    décision 93).

- **`CRM-033` — un channel suit désormais un workflow, et pas n'importe lequel.**
  `supabase/migrations/0008_coherence_workflow_channel.sql`.
  - **Deux triggers, pas un.** `channels_verifier_workflow` sur `public.channels`
    (`workflow_id`, `track_id`, `workspace_id`) et `workflows_verifier_portee_occupee` sur
    `public.workflows` (`scope`, `track_id`). La Definition of Done n'en demandait qu'un ; la mesure
    a établi que **deux des quatre** écritures capables de casser la cohérence passent par
    `workflows` — dont la bascule du workflow par défaut de `global` à `track`, qui invalidait d'un
    seul `UPDATE` le rattachement des six channels du seed. INC-040, décision 89.
  - **INC-029 soldée**, trois unités après son ouverture : `channels.workflow_id` est **non nulle**.
    Créer un channel exige de désigner un workflow, et **aucun défaut de colonne** ne l'adoucit
    (décision 91).
  - **`23514` pour le refus d'incompatibilité**, mesuré à `400` ; le trigger **se tait** lorsque le
    workflow est introuvable, la clé étrangère composite rendant `409` / `23503` en nommant
    elle-même la contrainte (décision 90).
  - **Preuves** : `supabase/tests/0009_coherence_workflow_channel.test.sql` (31 assertions),
    `e2e/api/coherence-workflow.spec.ts` (15 scénarios, jetons réels),
    `scripts/verify-coherence-workflow.sh` (26 contrôles hors suites, trois dégradations réelles).
  - **Aucun écran** : affecter un workflow à un channel suppose un écran d'administration
    authentifié (INC-021). La règle est prouvée en base et par l'API.

#### Corrigé

- **`CRM-002` — `./runDev.sh` ne démarrait pas sur un poste WSL, pour quatre raisons d'hôte.**
  Aucune ne touche au métier ; toutes tenaient à ce que le dépôt supposait de l'hôte sans le
  vérifier. Chaque garde est inerte là où elle ne s'applique pas, ce qui explique que rien de tout
  cela n'ait jamais été visible dans le conteneur d'intégration. Décisions 98 à 101.
  - **Magasin d'identifiants Docker.** Un `credsStore` valant `desktop.exe` fait passer chaque
    accès au registre par un binaire Windows. Mesuré : **52 sorties vides sur 150 appels
    simultanés**, et Compose tire ses images en parallèle — d'où l'arrêt sur
    « error getting credentials ». `require_docker` dérive désormais une
    configuration Docker privée des assistants `.exe`, contexte, proxies et greffons conservés,
    hors du dépôt et en mode `600`.
  - **Ports déjà pris.** Quatre des dix ports publiés étaient tenus par un autre projet du poste.
    `require_free_ports` refuse **avant** tout démarrage, en nommant le port, son détenteur et la
    variable de `.env`. Les ports de la pile elle-même sont ignorés — les plages annoncées par
    Docker sont développées port par port —, et `runDev.sh --dev` écarte celui de la webapp.
  - **`storage` déclaré `unhealthy` alors qu'il allait bien.** Le service n'écoute qu'en IPv4 et
    son contrôle de santé visait `localhost`, que `/etc/hosts` résout aussi en `::1`. Le contrôle
    vise `127.0.0.1` (`docker-compose.yml`).
  - **Ce que la pile écrivait sur l'hôte lui échappait.** `./resetMe.sh` ne pouvait plus effacer le
    cluster PostgreSQL, refermé en `0750` par le compte du conteneur : la destruction passe par un
    conteneur jetable, sans `sudo`. `./runDev.sh` laissait un `node_modules` appartenant à `root` à
    la racine du dépôt, ce qui faisait ensuite échouer `npm install` en `EACCES` et **cinq preuves**
    sans rapport ; le point de montage est créé avant Compose.
  - **Preuves** : `scripts/verify-scripts.sh` passe de 38 à **52 contrôles**, dont 14 nouveaux sur
    ces gardes, et reste non complaisant — neutraliser les gardes en fait échouer 9. Démarrage
    à froid réel : `./resetMe.sh --yes` puis `./runDev.sh`, 11 services `healthy`,
    `verify-stack.sh` 33/33, `verify-seed.sh` 49/49.
- **`CRM-035` — deux contraintes `CHECK` ne refusaient rien, faute d'un `coalesce`.**
  Trouvé par la suite pgTAP de l'unité, dans le même changement que le code qu'elle vérifie.
  Écrites `type not in (…) or (jsonb_typeof(options -> 'choices') = 'array' and …)`, elles
  refusaient `{"choices": []}` et **laissaient passer l'absence pure** — qui est pourtant le cas le
  plus courant, `{}` étant le défaut de la colonne. La cause est la logique ternaire de SQL : un
  accès `jsonb` absent rend `NULL`, la conjonction rend `NULL`, et **un `CHECK` qui rend `NULL`
  accepte la ligne**. Les deux expressions sont enveloppées d'un `coalesce(…, false)`, et
  `jsonb_array_length` — qui **lève une erreur** sur un scalaire, dans un `AND` dont l'ordre
  d'évaluation n'est pas garanti — est remplacé par une comparaison `jsonb`. Décision 102.

- **`CRM-032` — le seed était idempotent sans être convergent, et il en créait des doublons.**
  INC-041. La copie du workflow était cherchée par sa source **et** son track ; le `track_id` déplacé,
  la recherche ne la trouvait plus et un rejeu en créait une **seconde**. Le contrat en déclare une.
  - **Reproduit en quatre gestes**, et corrigé en trois : recherche par la seule dérivation, track et
    nom **ramenés** aux valeurs déclarées, copies surnuméraires supprimées.
  - Troisième forme de la décision 57, et la **première sur un seed** — ce qui explique qu'aucun des
    garde-fous posés pour les deux précédentes ne l'ait vue.

#### Modifié

- **Le seed crée le workflow par défaut avant les channels** (section 3 bis), que `NOT NULL` oblige à
  le désigner. Le `PATCH` de rattachement posé par `CRM-031` disparaît. `prospection` suit désormais
  la copie de portée `track` de son propre track, pour que le cas accepté le plus intéressant de la
  règle soit démontrable et non seulement documenté.
- **Sept garde-fous d'unités précédentes révisés** après être devenus rouges comme prévu : deux
  assertions pgTAP, une assertion de type, deux scénarios d'API, trois contrôles de harnais, et les
  compteurs de `scripts/verify-harness.sh` (622 / 110 / 37 → **653 / 125 / 37**). Décision 51,
  sixième occurrence.

#### Documentation

- **`CRM-033` — spécification de la cohérence workflow ↔ channel, écrite après mesure et avant tout
  code.** `docs/SPEC-workflow-engine.md` §4.12 réécrit en huit sous-chapitres.
  - **Quatre portes mesurées, là où la spécification n'en nommait que deux** : les deux écritures
    connues passent par `channels` ; les deux autres passent par `workflows` — changer le `track_id`
    d'un workflow `track` sous ses channels, et faire passer le workflow par défaut de `global` à
    `track`, cette dernière invalidant d'un seul `UPDATE` le rattachement des **six** channels du
    seed. Les quatre ont été appliquées sur la base réelle et **acceptées**. INC-040.
  - **Deux triggers plutôt qu'un** : un invariant gardé d'un seul côté n'est pas un invariant
    (décision 89).
  - **`23514` et non `P0001`** pour le refus d'incompatibilité — les deux rendent `400`, mesuré, mais
    le premier dit de quelle nature est le refus. Le trigger **se tait** lorsque le workflow est
    introuvable : la clé étrangère composite rend alors `409` / `23503` en nommant la contrainte
    (décision 90).
  - **La dette `NOT NULL` d'INC-029 est datée** : posable sans reprise — mesuré, zéro ligne nulle —,
    elle change le contrat de création d'un channel et impose de réordonner le seed. Aucun défaut de
    colonne ne vient l'adoucir (décision 91).
  - **Un défaut réel du seed de `CRM-032` trouvé et reproduit** : la copie cherchée par sa dérivation
    **et** son track, un déplacement de la copie fait naître une **seconde** copie au rejeu. Troisième
    forme de la décision 57, la première sur un seed. INC-041, correction rattachée à `CRM-033`.

#### Corrigé

- **`CRM-008` — un faux vert réel de l'exécuteur pgTAP, trouvé, reproduit et corrigé.**
  `scripts/run-sql-tests.sh` déclarait verte une suite que pgTAP déclarait tronquée.
  - **Cause mesurée** : pgTAP tient **deux** comptes — la numérotation des lignes, portée par une
    séquence que rien n'annule, et le compte relu par `finish()`, porté par une table qu'un
    `rollback to savepoint` annule. Une suite dont les **dernières** assertions sont prises dans un
    savepoint annulé émet donc exactement autant de lignes que son plan en annonce, et passait le
    quatrième contrôle du contrat.
  - **Mesuré en déposant le fichier dans `supabase/tests/`** : « 1 fichiers, 3 assertions, aucune
    anomalie », code de sortie `0`, alors que pgTAP annonçait « planned 3 but ran 1 » et que les
    deux dernières preuves n'avaient pas été enregistrées.
  - **Correction** : un **cinquième contrôle** au contrat de `docs/SPEC-test-harness.md` §3.2 —
    tout diagnostic `# Looks like you planned` fait échouer le fichier. Il compare le plan au compte
    **enregistré** là où le quatrième le compare aux lignes **émises**.
  - **Contrainte d'écriture** qui en découle, portée par le §3.2 : une suite se termine **hors
    savepoint**, par une assertion de fond.
  - **Régression figée** : septième dégradation de `scripts/verify-harness.sh`, qui constate
    d'abord que la suite piégée émet bien ses trois lignes — sans quoi le contrôle ne prouverait
    rien —, puis exige l'échec de `npm run test:sql`. Le harnais passe de **22** à **25 contrôles**.
  - **La cause laissée ouverte par la décision 76 est élucidée** : la différence entre les suites
    qui dérivent et celles qui ne dérivent pas tient à la **position du dernier `rollback`**.
  - **Aucune suite livrée n'était concernée**, vérifié fichier par fichier : les sept sont vertes,
    plan tenu, aucun diagnostic.

#### Documenté

- **`CRM-032` — spécification de la copie d'un workflow vers un track, écrite après mesure et avant
  tout code.** `docs/SPEC-workflow-engine.md` §4 est réécrit : le chapitre datait de `CRM-000`,
  tenait en vingt-cinq lignes et n'engageait qu'une signature et une intention. L'algorithme de
  copie a été appliqué à la main sur la pile réelle dans une transaction annulée, et les codes HTTP
  relevés contre PostgREST avec le jeton réel de l'administrateur seedé ; sondes créées puis
  détruites, absence de reste constatée.
  - **Décision 80 — sur un objet neuf du schéma `public`, révoquer à `public` ne protège rien.**
    Mesuré : une fonction « protégée » par `revoke all … from public` reste **exécutable par la clé
    anonyme**, l'image livrant des `ALTER DEFAULT PRIVILEGES` qui accordent nommément à `anon`,
    `authenticated` et `service_role` l'exécution de toute fonction et **tous** les droits de toute
    vue nouvelle. Les rôles sont désormais révoqués nommément.
  - **Décision 81 — le `404` est atteignable, et il est écarté.** Mesuré : `P0001` → `400`,
    `P0002` → **`500`**, `42501` → `403`, `23505` → `409` ; et un `SQLSTATE` conventionnel `PGRST`
    permet bien d'imposer `404`. Il est refusé : une fonction SQL qui connaît les codes HTTP de son
    client cesse d'être portable.
  - **Décision 82 — un workflow d'un autre workspace rend « introuvable », jamais « interdit ».**
    La visibilité est vérifiée avant le rôle ; répondre « interdit » confirmerait l'existence de la
    ligne à qui n'a pas le droit de la connaître.
  - **Décision 83 — les arêtes sont remappées par le nœud**, clé naturelle d'une étape depuis
    l'unicité `(workflow_id, node_id)`. Mesuré : zéro arête de la copie ne pointe vers la source ;
    `is_default` doit être **forcé à faux**, faute de quoi la copie d'un workflow par défaut est
    refusée en `23505` ; les `position` fractionnaires sont conservées.
  - **Décision 84 — le signalement de divergence est une vue**, `security_invoker = true`, mesurée
    soumise à la RLS. Son angle mort est mesuré, non supposé : une **suppression** dans la source
    ne modifie aucun `updated_at` et n'est donc pas détectée.
  - **Décision 85 — une copie ne se copie pas** : un workflow déjà de portée `track` est refusé.
  - **`INC-037` ouverte** : la Definition of Done exige la copie de champs dont la table arrive à
    `CRM-035`.
  - **`INC-038` ouverte** : l'angle mort du signal de divergence, avec ses trois options.
  - **`INC-039` ouverte** : la suppression d'un workspace échoue en `23503` dès qu'un de ses
    workflows instancie ses nœuds — interaction mesurée entre deux clés étrangères correctes.

- **`CRM-031` — spécification des workflows, écrite après mesure et avant tout code.**
  `docs/SPEC-workflow-engine.md` §3 est réécrit : le chapitre datait de `CRM-000`, tenait en
  vingt-six lignes et n'engageait que l'intention. Trois tables sondes jetables ont été créées sur
  la pile réelle, éprouvées, puis détruites — l'absence de reste étant constatée.
  - **Décision 72 — « exactement une étape initiale » n'est pas imposable à l'écriture.** Mesuré :
    un `constraint trigger` différé accepte l'insertion isolée d'un workflow puis **fait échouer le
    `commit`**, c'est-à-dire rend la création impossible par l'API. La base garantit « au plus
    une » ; « au moins une » devient une condition d'emploi, vérifiée par `CRM-033` et `CRM-040`.
  - **Décision 73 — une transition ne sort pas de son workflow parce que la base l'interdit.**
    Clés étrangères composites `(step_id, workflow_id)` : refus mesuré en `23503`. Elles exigent
    une unicité `(id, workflow_id)`, sans quoi leur création échoue en `42830`.
  - **Décision 74 — la suppression physique est ouverte aux étapes et aux transitions, et à elles
    seules.** Elles sont la composition d'un workflow, non des objets à durée de vie propre, et
    `docs/SCHEMA.md` §3 ne leur donne aucun `archived_at`.
  - **Décision 75 — le commentaire exigé sur les transitions vers « Perdu »** est un choix pris
    faute d'énoncé d'origine, nommé comme tel et renversable.
  - **`INC-033` ouverte** : `require_fields` étant un `uuid[]`, aucune clé étrangère n'est possible
    — mesuré, et propriété du type, non différé d'ordonnancement.
  - **`INC-029` et `INC-031` mises à jour**, sans être closes.

#### Ajouté

- **`CRM-032` — Copie d'un workflow vers un track (`[~]`).** La fonction
  `public.copy_workflow_to_track(workflow_id, track_id, new_name)` duplique un workflow global vers
  un track — sept étapes, dix arêtes **remappées par le nœud**, surcharges et positions
  fractionnaires conservées, `is_default` forcé à faux, lignage renseigné —, et la vue
  `public.workflow_derivations` porte le signal de divergence. Le seed livre une copie de
  démonstration sur le track « Conseil & IA », créée par le **véritable appel RPC**, avec le jeton
  de l'administrateur obtenu par la vraie route de connexion.
  - **Un défaut d'origine de l'image, trouvé par la mesure et corrigé** : `revoke all … from public`
    ne protège rien dans le schéma `public`. La fonction ainsi « protégée » a été appelée **avec
    succès par la clé anonyme**. Les rôles sont désormais révoqués nommément, et le harnais rend le
    droit à `anon` pour vérifier que le refus disparaît, puis que le rejeu le retire.
  - **Quatre refus, avec leurs codes HTTP mesurés** : `workflow_not_found` et `track_not_found`
    (`400`), `forbidden` (`403`), `workflow_not_global` (`400`) ; l'anonyme obtient **`401`**, refusé
    par le privilège avant tout contrôle.
  - **Règle de discrétion** : un workflow d'un autre workspace rend « introuvable », jamais
    « interdit ». La visibilité est vérifiée avant le rôle, et l'ordre est éprouvé par une assertion.
  - **Preuves** : `supabase/tests/0008_copie_workflow.test.sql` (**63 assertions**),
    `e2e/api/copie-workflow.spec.ts` (**14 scénarios**), `scripts/verify-copie-workflow.sh`
    (**33 contrôles**, trois dégradations réelles et restauration constatée).
  - **Sans écran** : la mention de divergence exige un écran d'administration authentifié, suspendu
    à INC-021. La donnée qui la porterait est livrée et prouvée par l'API.
  - **Six garde-fous d'unités précédentes ont échoué comme prévu et ont été resserrés** : deux
    assertions de type de `CRM-006`, deux scénarios d'API et deux contrôles de harnais de
    `CRM-031`, et les compteurs du harnais de tests (559 / 96 / 37 → **622 / 110 / 37**).

- **`CRM-031` — Workflows, étapes et transitions (`[~]`).** Le graphe des états d'une card :
  `workflows`, `workflow_steps`, `workflow_transitions`, **neuf politiques RLS**, et le workflow par
  défaut du seed — « Cycle commercial standard », sept étapes, dix transitions.
  - **Une transition ne peut pas sortir de son workflow, et c'est structurel** : clés étrangères
    **composites** `(step_id, workflow_id)`, refus mesuré en `23503`. Trois autres cohérences suivent
    le même procédé — le track d'un workflow, le nœud d'une étape et le workflow d'un channel
    appartiennent tous au workspace attendu, garanti par la base et non surveillé par un trigger.
  - **Au plus une étape initiale par workflow**, par index unique partiel. « Au moins une » n'est
    **pas** imposable à l'écriture : mesuré, un `constraint trigger` différé rendrait la création
    d'un workflow impossible par l'API. Un workflow sans étape initiale est un brouillon, écrit dans
    la spécification plutôt que découvert plus tard.
  - **La suppression est exposée aux étapes et aux transitions, et à elles seules** : seul endroit
    du produit livré où un client peut supprimer une ligne. Un workflow s'archive ; sa suppression
    est refusée **par le privilège**, avant même la politique.
  - **Preuves de refus n° 2, n° 3 et n° 11** acquises au niveau des workflows, hors interface, avec
    les jetons réels des trois profils.
  - **`INC-029` levée pour la clé étrangère** : `channels.workflow_id` est enfin référencée, de
    façon composite, et les six channels du seed portent le workflow par défaut. La contrainte
    `NOT NULL` reste due par `CRM-033`.
  - **Preuves** : `supabase/tests/0007_workflows.test.sql` **106 assertions**,
    `e2e/api/workflows.spec.ts` **21 scénarios**, `scripts/verify-workflows.sh` **47 contrôles**,
    non complaisant — quatre dégradations réelles, restauration constatée.
  - **Quatre garde-fous figés par les unités précédentes sont devenus rouges et ont été révisés**
    dans le même changement, dont les compteurs du harnais (454 / 75 / 37 → **559 / 96 / 37**).
  - **Décisions 76 et 77** : le comptage de pgTAP est sensible aux savepoints, et une ligne
    doublement fautive est refusée par sa contrainte de valeur avant son unicité. Les deux ont été
    établies par un échec d'assertion, non par une lecture de documentation.

#### Corrigé

- **Décision 78 — les contraintes nommées d'une migration doivent être convergentes, pas seulement
  idempotentes.** Défaut réel trouvé par une exécution parallèle de la routine : une contrainte
  posée en `if not exists (… where conname = …)` n'est jamais réparée, si bien qu'une clé composite
  remplacée à la main par une clé simple portant le même nom survit à tous les rejeux de la
  migration. La base reste durablement affaiblie — une transition peut alors sortir de son
  workflow — et **rien ne le signale**. Les douze contraintes nommées de `0006_workflows.sql`
  passent désormais par un mécanisme unique qui compare la définition réelle à celle attendue, et
  la dégradation qui a trouvé le défaut devient le quatrième contrôle de non-complaisance du
  harnais. C'est la troisième forme du défaut de la décision 57.
- **Deux exécutions parallèles de la routine ont livré `CRM-031`.** Conformément à la décision 66,
  l'implémentation **déjà poussée fait foi** ; le travail parallèle est conservé localement sans
  être poussé, et **seul le défaut ci-dessus** en est reporté. Toutes les preuves ont été rejouées
  sur ce socle après intégration.

#### Signalé

- **`INC-035`** — les clés étrangères des migrations `0003`, `0004` et `0005` portent le défaut
  corrigé ci-dessus. Non corrigées : ce sont des livrables d'unités vérifiées, et les reprendre
  dans un commit consacré à une troisième unité irait contre `CLAUDE.md` §13. Trois options
  d'arbitrage.
- **`INC-036`** — les navigateurs préinstallés de l'environnement d'exécution ne correspondent pas
  au Playwright épinglé par le dépôt : `npm run e2e:ui` échoue sur ses 37 scénarios avec
  « Executable doesn't exist ». Contourné hors dépôt, comme INC-032. Trois options d'arbitrage.
  - **Reste dû, et nommé** : aucun éditeur d'administration, aucun E2E d'interface, aucune capture —
    la webapp est un appelant anonyme (INC-021). L'unité reste `[~]`.

#### Intégré

- **`CRM-030` reportée sur `main`, puis intégralement revérifiée sur ce socle.** L'unité avait été
  poussée sur une branche parallèle, sur un état du dépôt qui ignorait le correctif d'idempotence
  de `CRM-021`. Ses deux commits — spécification, puis implémentation — sont reportés sans être
  refaits, et **toutes** ses preuves rejouées sur `main` : `scripts/verify-catalogue.sh` 36/36, et
  les douze harnais précédents, **439 contrôles au total, aucune anomalie**.
  - **Quatre décisions du journal renumérotées 67 → 70** : elles portaient les numéros 64 à 67,
    déjà pris par `CRM-021`. Les onze références croisées — migration, suite pgTAP, harnais,
    scénarios d'API, spécification du moteur de workflow, backlog — suivent dans le même
    changement.
  - **Un décompte du backlog corrigé** : `scripts/verify-channels.sh` vaut **30** contrôles et non
    28 depuis le correctif d'idempotence, ce que le décompte écrit sur la branche parallèle ne
    pouvait pas connaître.
  - **`INC-032` ouverte** : `./runDev.sh` ne peut pas démarrer à froid derrière un proxy TLS
    interposé — la construction de l'image `webapp` s'arrête sur `SELF_SIGNED_CERT_IN_CHAIN`, alors
    que `webapp/Dockerfile` prévoit le secret `npm_ca` pour ce cas exact et que
    `docker-compose.dev.yml` ne le câble pas. Comportement **inchangé**, arbitrage attendu.
  - **Trois captures régénérées par le rejeu ont été restaurées** après observation : l'une
    montrait deux entrées de navigation mises en valeur, artefact du survol laissé par le pilote
    Playwright. Ce passage ne touche aucun écran.

#### Ajouté

- **`CRM-030` — Catalogue de nœuds (`[~]`).** Le vocabulaire des états d'une affaire, et la
  **première preuve de refus n° 2** du projet.
  - **`supabase/migrations/0005_workflow_nodes_catalog.sql`** : table
    `public.workflow_nodes_catalog` — clé stable unique **par workspace**, libellé, type
    `open`/`won`/`lost`, jeton de couleur, probabilité par défaut, seuil de relance, `position`
    numérique, archivage doux, horodatages. Trigger d'attribution automatique de `position` **dans
    la portée du workspace**, et non du track comme pour les channels : le catalogue est une liste
    unique par workspace, sans conteneur intermédiaire.
  - **Six contraintes de valeur, convergentes** : forme de la clé, libellé non blanc, `kind`, jeton
    de couleur — jamais un hexadécimal —, bornes de la probabilité et seuil de relance
    **strictement positif**. Un seuil de zéro jour signalerait toute card dès son arrivée et
    masquerait l'absence de seuil sous une valeur qui a l'air d'en être une. Un rejeu de la
    migration **répare** une contrainte retirée à la main.
  - **Trois politiques RLS**, prouvées hors interface avec les jetons réels des trois profils
    seedés : lecture par les membres du workspace, insertion et mise à jour par ses
    administrateurs. **Aucune suppression n'est exposée** — le refus se manifeste dès le privilège.
    L'absence de droit fin n'est pas un écart ici, contrairement à `tracks` et `channels` : le
    catalogue n'appartient ni à un track ni à un channel, et sa politique s'arrête au rôle de
    workspace **par conception**.
  - **Preuve de refus n° 2 acquise pour la première fois** : un `business_developer` ne modifie pas
    le vocabulaire du workspace. Les n° 3 et n° 11 le sont également au niveau du catalogue.
  - **Seed étendu** : les sept nœuds du workflow de référence plus un **archivé**. Les trois types
    sont représentés, les **cinq** jetons du design system exercés, et les deux nœuds terminaux
    portent un seuil de relance nul — une affaire livrée ou perdue n'est pas en retard.
  - **Un écart assumé, consigné et figé par des assertions** : le refus d'archiver un nœud occupé
    n'est pas livré, sa cible traversant `workflow_steps` et `cards` qui n'existent pas encore
    (**INC-031**). Mesuré : PostgreSQL accepte la création d'une fonction PL/pgSQL référençant une
    table absente, et l'échec ne survient qu'au premier appel — un trigger écrit aujourd'hui ferait
    échouer toute mise à jour du catalogue sans rien protéger.

#### Corrigé

- **La spécification attribuait à PostgREST un comportement du moteur** (`CRM-030`). Le §2.8
  affirmait qu'une mise à jour refusée rend `200` et un tableau vide « sous PostgREST ». C'est faux
  en SQL direct aussi : une clause `USING` ne refuse pas une ligne, elle la rend **invisible**, et
  l'ordre `UPDATE` réussit alors sur zéro ligne. L'erreur a été établie par une **assertion pgTAP
  qui a échoué** — écrite en `throws_ok('42501')` par symétrie avec l'insertion, elle a rendu
  « caught: no exception ». Conséquence au-delà de cette unité : toute preuve de refus de mise à
  jour doit relire la ligne et la constater inchangée.

- **`CRM-021` — Channels (`[~]`).** Second niveau d'organisation, et **premier cloisonnement
  garanti par une contrainte plutôt que par une politique**.
  - **`supabase/migrations/0004_channels.sql`** : table `public.channels` — nom, slug unique **par
    track**, description, `position` numérique, archivage doux, horodatages. Trigger d'attribution
    automatique de `position` **dans la portée du track**, et non du workspace : les onglets d'un
    track forment une barre à eux seuls, et compter à l'échelle du workspace produirait des barres
    commençant à 7 sans que rien ne l'explique.
  - **Clé étrangère composite `(track_id, workspace_id) → tracks (id, workspace_id)`**, avec la
    contrainte d'unicité qu'elle exige sur `tracks`. `channels.workspace_id` est dénormalisé et
    c'est lui que la politique RLS interroge : s'il pouvait différer du workspace de son track, la
    politique cloisonnerait sur une valeur fausse, et aucune règle RLS ne le rattraperait. Le refus
    est mesuré **y compris à `postgres`**, donc indépendamment de toute politique, et à la mise à
    jour comme à l'insertion.
  - **Trois politiques RLS**, prouvées hors interface avec les jetons réels des trois profils
    seedés : lecture par les membres du workspace, insertion et mise à jour par ses
    administrateurs. **Aucune suppression n'est exposée** — le refus se manifeste dès le privilège.
  - **INC-010 refermée** : la clé étrangère `channel_members.channel_id → channels.id` est posée.
    Deux assertions figées par des unités précédentes ont **réellement échoué** en la posant, puis
    ont été révisées dans le même changement.
  - **INC-025 refermée** : `created_at` et `updated_at` sont livrées, et le tableau de `channels`
    de `docs/SCHEMA.md` §2 complété.
  - **Seed étendu** : six channels sur trois tracks, dont un **archivé** et un track n'en portant
    qu'un — une barre à un seul onglet est un cas d'affichage réel, distinct de la barre vide.
    `workflow_id` reste nul partout, ce qui est l'état réel du produit jusqu'à `CRM-031`.
  - **Route d'un track** `/tracks/:slug[/:channel]` : la destination que `CRM-020` avait annoncée
    sans pouvoir la livrer. Les pilules de la barre latérale deviennent des liens, et l'écart
    `docs/DESIGN_SYSTEM.md` §12.4 est **refermé**. L'état actif s'ajoute à la couleur du track sans
    la remplacer.
  - **Barre d'onglets réelle**, en navigation par liens et non en `tablist` : nos onglets changent
    l'URL, un `tablist` décrit des panneaux qui s'échangent dans la même page, et son `tabindex`
    glissant retirerait la navigation par `Tab`. L'écart §12.1 cesse d'être temporaire pour devenir
    une position motivée.
  - **Un slug refusé et un slug inexistant produisent le même écran**, délibérément : les
    distinguer renseignerait un appelant sans droit sur l'existence d'un track.
  - **Deux écarts assumés, consignés et figés par des assertions** : `workflow_id` livrée nullable
    et sans clé étrangère, la table `workflows` n'arrivant qu'avec `CRM-031` (**INC-029**) ; et la
    lecture qui n'applique aucun droit fin, `app.can_read_channel` restant différée (**INC-030**).

#### Corrigé

- **La migration des channels était idempotente sans être réparatrice** (`CRM-021`). L'unicité
  `(track_id, slug)` était écrite **dans le `create table`**, qui porte `if not exists` : après
  qu'une contrainte a été remplacée à la main — ou par la dégradation d'un harnais —, la
  réapplication du fichier se terminait **sans erreur** en laissant la base durablement affaiblie.
  Un channel `prospection` devenait alors impossible dans deux tracks du même workspace, alors que
  `docs/SCHEMA.md` §2 l'autorise expressément. Reproduit sur la base de développement avant
  correction.
  - C'est exactement le défaut que `CRM-020` avait rencontré sur `tracks_color_check` : la leçon
    avait été appliquée aux contraintes `CHECK` sans être généralisée aux autres contraintes de
    table.
  - La contrainte est posée hors du `create table`, de façon convergente **et conditionnelle** :
    `pg_get_constraintdef` est comparé à la définition attendue, et la contrainte n'est refaite que
    si elle diffère. Un `drop`/`add` inconditionnel aurait **reconstruit son index à chaque
    démarrage de la pile**, ce qui n'est pas le prix négligeable d'une revalidation de `CHECK` —
    vérifié : à rejeu identique, l'OID de la contrainte ne change pas.
  - **Le défaut ne pouvait pas se voir autrement.** Toutes les autres preuves s'exécutent sur une
    base fraîchement migrée, où la contrainte est correcte ; seule la **restauration** après
    dégradation l'expose. `scripts/verify-channels.sh` ne dégradait pas cette contrainte : la
    dégradation manquante est ajoutée, et la restauration de l'unicité est désormais constatée
    séparément — un contrôle global l'aurait manquée.
- **`scripts/verify-webapp.sh` vérifiait la propreté de l'arbre de travail au lieu de sa propre
  restauration** (`CRM-007`). Son contrôle final employait `git diff`, donc une comparaison avec le
  **dernier commit**, et passait au rouge dès qu'un des fichiers qu'il altère portait une
  modification légitime non committée — c'est-à-dire dans son cas d'usage principal, juste avant un
  commit. Toute unité touchant `TabBar.tsx` ou `workspaces.ts`, ce que `CRM-021` fait, voyait ce
  contrôle échouer alors que le harnais avait parfaitement restauré ce qu'il avait altéré. Il
  compare désormais avec les sauvegardes prises avant la première altération, comme
  `scripts/verify-tracks.sh` le faisait déjà pour son fichier de jetons.
- **Le débordement horizontal de la barre d'onglets n'était pas signalé** (`CRM-021`). À 390 px, le
  dernier libellé était coupé net au bord du conteneur. Le §7 du design system était respecté — la
  page ne défilait pas — et le §4 violé : « défilable, jamais tronqué **sans indication** ».
  **Aucune assertion ne pouvait l'attraper**, les deux règles étant vérifiées séparément ; le défaut
  a été trouvé en regardant une capture. Corrigé par une classe `.indique-debordement-x` en CSS pur,
  sans JavaScript ni écoute d'événement : l'indication n'apparaît que lorsqu'il reste réellement
  quelque chose à voir de ce côté. Règle consignée en `docs/DESIGN_SYSTEM.md` §12.6.
- **Une capture de référence montrait un écran incohérent** (`CRM-021`) — un track ouvert avec ses
  onglets, et une barre latérale affirmant qu'aucun track n'existe — parce que la substitution
  réseau ne servait le track qu'à une des deux requêtes qui l'interrogent.
- **Les compteurs figés de `scripts/verify-harness.sh` ont échoué comme prévu** (`CRM-021`) : ils
  interdisent qu'une suite cessant d'être découverte passe pour verte, et toute unité qui ajoute
  des preuves doit donc les réviser explicitement. Portés à 374 assertions pgTAP, 50 scénarios
  d'API et 37 scénarios d'interface.
- **`scripts/verify-webapp.sh` était devenu complaisant en silence** (`CRM-021`) : ses contrôles de
  non-complaisance dégradent la barre d'onglets par substitution de chaîne, et cette unité a
  réécrit ce composant. Une substitution qui ne s'applique plus dégrade zéro ligne, et le contrôle
  passe alors sans rien mesurer. Le harnais a réellement échoué, et ses motifs ont été révisés dans
  le même changement.

- **`CRM-020` — le contraste des pilules de track était déclaré, non mesuré.** `docs/DESIGN_SYSTEM.md`
  §8 exige 4,5:1 « y compris pour les badges colorés », et aucune preuve du dépôt ne calculait un
  contraste. Mesuré sur le rendu réel : `success` à **3,82:1** — la couleur du track `studio-web` du
  seed — et `danger` à **3,29:1**. `accent`, à 1,45:1, avait déjà été corrigé parce qu'illisible ;
  les deux autres sont **lisibles sans être conformes** et ne pouvaient être trouvés qu'en mesurant.
  - Quatre jetons **`--color-*-on-soft`** : le jeton conservant sa teinte, assombri juste assez pour
    tenir les 4,5:1 — 7,64 / 4,85 / 4,72 / 4,67. Valeurs **calculées** à partir du jeton plein,
    comme les fonds doux ; `tokens.css` reste le seul fichier à contenir une couleur.
  - `accent` repasse de `text-ink` à `text-accent-on-soft` : le repli sur l'encre était conforme
    mais faisait de lui une **exception** dans un tableau qui devra s'étendre aux badges. Une règle
    unique se propage, une exception se recopie mal.
  - **Preuve ajoutée, et c'est elle le livrable** : `e2e/ui/tracks.spec.ts` mesure le contraste sur
    les couleurs **réellement rendues**, peintes sur un canevas d'un pixel. Lire `getComputedStyle`
    serait faux — Chromium mêle canaux 0–1 (`color-mix`) et octets (couleurs littérales) ; la
    première version de la mesure rendait 2,31:1 pour un contraste de 7,64:1.
  - Le scénario sert désormais **les cinq jetons**, dont `danger` et `neutral` qu'aucun track du
    seed n'emploie : un jeton que rien ne rend n'est jamais mesuré.
  - **Le mappage exact est figé** par `webapp/src/app/presentation-tracks.test.ts`. Les trois
    assertions qui existaient — « non vide », « pas d'hexadécimal », « fond et texte distincts » —
    étaient toutes vertes avec `text-success` : une propriété générale ne remplace pas la valeur
    attendue.
  - **`scripts/verify-tracks.sh` : 43 contrôles, aucune anomalie**, et une **huitième dégradation** —
    le jeton de contraste ramené à la couleur pleine doit faire échouer le projet `ui`. Sans elle,
    rien ne distinguerait « la conformité AA est mesurée » de « la conformité AA est déclarée ».
  - `scripts/verify-harness.sh` : **22 → 23** scénarios `ui` épinglés.
  - Contradiction consignée en **INC-028** : `docs/DESIGN_SYSTEM.md` §5.6 (« texte à la couleur
    pleine ») et §8 sont incompatibles pour trois jetons sur cinq, depuis `CRM-000`. Trois questions
    dépassent cette unité et sont portées à l'arbitrage — réécrire le §5.6 pour tout le produit,
    étendre les jetons aux badges et liserés de card, et maintenir ou non `accent` comme couleur de
    donnée.
  - `docs/DESIGN_SYSTEM.md` §1, §5.6 et **§12.5** (nouvel écart), `docs/JOURNAL.md` mis à jour dans
    le même changement.

#### Ajouté

- **`CRM-020` — Tracks (`[~]`).** Premier objet métier du produit, et **premières politiques RLS**.
  - **`supabase/migrations/0003_tracks.sql`** : table `public.tracks` — nom, slug unique par
    workspace, couleur contrainte aux jetons du design system, icône, `position` numérique,
    archivage doux, horodatages. Trigger d'attribution automatique de `position` en fin de liste du
    workspace, et **clé étrangère `track_members.track_id → tracks.id`**, moitié d'INC-010 refermée.
  - **Trois politiques RLS, prouvées hors interface avec les jetons réels des trois profils
    seedés** : lecture par les membres du workspace, insertion et mise à jour par ses
    administrateurs. **Aucune suppression n'est exposée** — ni politique, ni privilège : l'archivage
    tient lieu de suppression, et le refus est mesuré (`403`, `42501`).
  - Le `WITH CHECK` de la mise à jour interdit de **déplacer** un track vers un workspace où
    l'appelant n'est pas administrateur — refus que le `USING` seul aurait laissé passer.
  - **Contraintes de valeur convergentes** : posées par `drop constraint if exists` puis
    `add constraint`, de sorte qu'un rejeu **répare** une contrainte retirée à la main. Défaut réel
    trouvé par le contrôle de restauration du harnais, où `create table if not exists` laissait la
    base durablement affaiblie.
  - **Seed étendu** : quatre tracks dans l'espace de démonstration, dont un **archivé**, pour que
    l'état « archivé » soit démontrable et non seulement documenté. Écriture convergente par la
    véritable API REST.
  - **Barre latérale** : la section « Tracks » lit désormais `public.tracks` — filtrée sur les non
    archivés **côté serveur**, ordonnée par `position` puis par nom. Pilules colorées par jeton,
    précédées de leur icône Lucide, avec repli documenté sur `neutral` et `Folder`.
  - **La zone principale regarde les deux chargements** : un échec sur les tracks n'est plus avalé
    par une barre latérale qui n'a pas la place de l'expliquer.
  - **Preuves** : `supabase/tests/0004_tracks.test.sql` (**78 assertions**),
    `e2e/api/tracks.spec.ts` (**17 scénarios**, dont les preuves de refus n° 3 et n° 11 au niveau
    des tracks), `e2e/ui/tracks.spec.ts` (**9 scénarios**), `webapp/src/lib/tracks.test.ts`,
    `webapp/src/app/presentation-tracks.test.ts`, `webapp/src/app/SectionTracks.test.tsx`
    (**133 tests unitaires** au total), et `scripts/verify-tracks.sh` — **40 contrôles, aucune
    anomalie**.
  - **Harnais non complaisant, éprouvé par sept dégradations réelles** : écriture ouverte aux
    membres, `WITH CHECK` retiré, contrainte de couleur retirée, `DELETE` accordé, trigger de
    position retiré, lecture ouverte à tous, seed privé de son track archivé. Chacune fait échouer
    les preuves ; la restauration est ensuite **constatée**, pas supposée.
  - **Deux défauts trouvés en observant les captures**, alors que toutes les preuves étaient
    vertes : l'écran affirmait « Aucun track n'est accessible » en listant trois tracks, et la
    pilule `accent` n'atteignait pas le contraste AA en texte jaune. Corrigés.
  - **Trois assertions figées par des unités précédentes ont échoué comme prévu et ont été
    révisées** : la clé étrangère absente (`CRM-003`), la liste des tables et les relations de
    `track_members` dans les types (`CRM-006`), les comptes de preuves du harnais (`CRM-008`).
  - **Reste dû, et l'unité reste `[~]` pour cela** : aucun track n'apparaît dans l'interface, et
    aucune interface ne permet de les gérer — la webapp est un appelant anonyme faute d'écran de
    connexion (**INC-021**). Les droits fins ne sont pas appliqués (**INC-024**).
  - Contradictions consignées sans être résolues : **INC-024**, **INC-025**, **INC-026**,
    **INC-027**.

- **`CRM-008` — Harnais de tests (`[~]`).**
  - **`npm run test:sql`** : les trois suites pgTAP de `supabase/tests/`, **227 assertions**, avec
    un verdict **calculé** et non emprunté. Quatre conditions d'échec indépendantes, dont l'écart
    entre le plan annoncé et le nombre d'assertions réellement émises — le seul contrôle qui
    attrape une suite tronquée, pgTAP restant muet lorsque `finish()` manque.
  - **Projet Playwright `api`** et **`npm run e2e:api`** : **13 scénarios verts**, entièrement hors
    interface, aucun navigateur lancé. Refus de la passerelle, schéma `app` non exposé, **preuve
    de refus n° 11**, absence de privilège des trois profils seedés, et refus d'écriture `403`
    doublé de la vérification que la ligne n'a été créée nulle part.
  - **Les jetons viennent de la véritable route de connexion**, jamais fabriqués. `e2e/api/jetons.ts`
    est le livrable durable : `CRM-014` s'y appuiera pour ses douze scénarios.
  - **« Zéro ligne » n'est affirmé que là où il prouve quelque chose** : les tables sont d'abord
    constatées **non vides** avec la clé de service ; les deux tables réellement vides sont exclues.
  - **`npm run e2e:api` ne construit ni ne sert la webapp**, mesuré en supprimant `webapp/dist` et
    en constatant qu'il n'est pas recréé. Playwright démarrant son `webServer` pour toute
    exécution, le besoin est déclaré par `E2E_PROJETS`.
  - **`npm run e2e:report`** : rapporteur `html` avec `open: 'never'`, sortie ignorée par git, et
    rapport **réellement servi** — interrogé en HTTP, `200` constaté.
  - **Aucune régression** : `e2e:ui` reste à 13 scénarios, `test:unit` à 96 tests, `typecheck` vert
    sur les quatre projets ; les neuf harnais précédents rejoués (33, 38, 23, 26, 26, 42, 49, 30,
    41 contrôles).
  - Harnais rejouable `scripts/verify-harness.sh` : **22 contrôles, aucune anomalie**, éprouvé par
    **six dégradations réelles** — assertion fausse, plan tronqué sans `finish()`, erreur SQL,
    **politique RLS permissive réellement posée**, test unitaire faux — chacune devant faire
    échouer la commande visée. Restauration constatée, aucune politique résiduelle.
  - **Reste dû, et l'unité reste `[~]` pour cela** : `pytest mail-sync/tests` et
    `npm run e2e:mail`, dont les sujets arrivent au chunk 4 (INC-023).
- **`docs/SPEC-test-harness.md` — spécification du harnais de tests, écrite avant tout code.**
  L'énoncé de `CRM-008` nommait quatre outils sans dire ce que chacun doit rendre, ni comment un
  harnais peut mentir. Rédigée **après mesure** du comportement réel des outils épinglés, pas de
  mémoire. Mesure fondatrice : `psql` rend `0` sur une suite pgTAP dont **toutes** les assertions
  échouent, et pgTAP n'émet **aucun** diagnostic de plan lorsque `finish()` manque — le code de
  sortie ne peut donc pas servir de verdict, ni le diagnostic de pgTAP le remplacer.
  Décisions 48 à 51 consignées au journal.
- **Contradiction consignée, sans être résolue : INC-023.** La Definition of Done de `CRM-008`
  exige que « chaque commande du `README.md` §7 s'exécute », or deux d'entre elles —
  `pytest mail-sync/tests` et `npm run e2e:mail` — n'ont aucun sujet à exercer avant le chunk 4.
  Les déclarer vides serait une fausse complétion ; fabriquer leur sujet serait préempter
  `CRM-051` et `CRM-054`. Trois options d'arbitrage sont posées, `CRM-008` restera `[~]`.
- **Contradiction consignée, sans être résolue : INC-022.** `docs/DAT.md` §3.1 portait, à quatre
  lignes d'intervalle, « session persistée par la bibliothèque » et « sans persistance de
  session ». La première annonce comme acquise une écriture persistante dans `localStorage` que
  `CLAUDE.md` §11 n'autorise pas sans consentement explicite. La ligne est **signalée sur place**
  comme non tranchée, le comportement livré est **inchangé**, et l'arbitrage — trois postures
  posées — est demandé avant que l'écran de connexion ne soit écrit.
- **Constat d'exploitation consigné au journal : deux exécutions concurrentes de la routine ont
  livré `CRM-007` en double.** Le doublon a été abandonné sans être poussé, la livraison la mieux
  prouvée conservée, et ses affirmations rejouées indépendamment — `typecheck`, 96 tests
  unitaires et `build` verts depuis un `node_modules` reconstruit. La sérialisation de la routine
  est proposée au responsable.

- **`CRM-007` — Squelette de la webapp (`[x]`).**
  - Chaîne complète : Vite 8, React 19, TypeScript strict, Tailwind 4, React Router 8,
    `@supabase/supabase-js`, Lucide. `npm run dev`, `build`, `preview`, `test:unit`, `e2e:ui`.
  - **Jetons du design system en variables CSS**, `webapp/src/styles/tokens.css` étant le seul
    fichier du dépôt autorisé à porter un hexadécimal. Les espaces de noms de Tailwind sont
    **remis à zéro** : `bg-red-500` et `p-7` n'existent pas comme classes.
  - Coquille conforme à `docs/DESIGN_SYSTEM.md` §4 — barre latérale repliable, en-tête, barre
    d'onglets, quatre routes — et **quatre états explicites** : chargement, vide, erreur, refus,
    plus l'état de configuration incomplète. Aucune page blanche.
  - **Les états sont provoqués sur le réseau, pas simulés** : réponse retardée, requête réellement
    abandonnée, `403` réel. La reprise **relance la requête**, ce qu'un scénario prouve en rendant
    la seconde réponse différente de la première.
  - **Preuve d'intégration décisive, hors interface** : la requête de la coquille rend `200` et
    `[]` **avec la clé anonyme comme avec le jeton réel d'un compte seedé**, alors que la base
    contient bien une ligne. L'écran vide est le refus par défaut de `CRM-003`, faute de politiques
    RLS (`CRM-012`) — pas un défaut d'interface.
  - `scripts/verify-webapp.sh` : **41 contrôles, aucune anomalie**, non complaisant et éprouvé en
    dégradant réellement le produit puis en le rebuildant — couleur hexadécimale dans un composant,
    texte visible en dur, espacement hors échelle, colonne inexistante dans une requête.
  - `scripts/lib/classes-css.mjs` : garde née d'un défaut réel — une classe dont le jeton manque
    n'était **pas engendrée, en silence**, et la page défilait horizontalement sous 768 px.
  - **96 tests unitaires** (Vitest, jsdom) et **13 scénarios E2E** (Playwright) contre le **build
    de production** servi, pas contre le serveur de développement.
  - **Deux défauts trouvés en regardant les captures**, alors que tout était vert : à 390 px le
    titre de la route disparaissait ; repliée, la barre latérale rognait sa propre bascule et le
    repli devenait irréversible. Corrigés, et figés par des assertions E2E.
  - Service `webapp` conteneurisé (`node:24-alpine`) : `runDev.sh` cesse de l'annoncer comme dû, et
    **le prérequis Node 24 du dépôt y est exercé pour la première fois** — build, tests et
    compilation rejoués verts dans le conteneur.
  - **Aucune écriture sur l'appareil** : `localStorage` vérifié vide après un parcours complet ;
    le repli de la barre vit en `sessionStorage` ; le client est créé **sans persistance de
    session**, faute de consentement recueilli (`CLAUDE.md` §11).
  - **Aucun texte visible en dur** : dictionnaire typé de 50 clés, `t` refusant une clé inconnue à
    la compilation, et un test qui échoue sur une clé morte.
  - Décisions 45 à 47 consignées dans `docs/JOURNAL.md`, avec les deux défauts que seules les
    captures ont révélés. `docs/DESIGN_SYSTEM.md` §1, §11 et §12 mis à jour ;
    `docs/manual.md` gagne son chapitre 3, écrit depuis l'application exécutée.
  - Les huit harnais précédents rejoués — 33, 38, 23, 26, 26, 42, 49 et 30 contrôles — aucune
    régression.

- **`CRM-006` — Build de la webapp acquis, unité close (`[x]`).**
  - La seule preuve qui manquait à `CRM-006` est acquise par `CRM-007`, exactement comme
    **INC-020** l'avait prévu : `npm run build` est vert et le code importe réellement les types
    générés. Les types étant effacés à la compilation, ce qui établit qu'ils **contraignent** le
    code est un contrôle non complaisant — une colonne inexistante fait échouer `npm run typecheck`.
  - **INC-020 close.**

- **`CRM-007` — Spécification du squelette de la webapp, écrite avant tout code.**
  - `docs/SPEC-webapp.md` : où vit la webapp, comment elle se build, comment les jetons du design
    system deviennent des variables CSS, quelle coquille est livrée, et **ce que chaque état de
    l'interface signifie** — chargement, vide, erreur, absence de droit.
  - Spécification rédigée **après mesure** de la chaîne réellement installée, et non de mémoire :
    `vite@8.2.0` (build vert, 1 782 modules en 219 ms), `tailwindcss@4.3.3` (jetons émis sur
    `:root,:host`, utilitaires en `var(--…)`), `vitest@4.1.10` sur `jsdom`, et
    `@playwright/test@1.62.1` dont le navigateur attendu a été **réellement téléchargé** puis a
    produit une capture.
  - Mesure fondatrice du §6.3 : sous la clé anonyme, `GET /rest/v1/workspaces` rend `200` et `[]`.
    L'état vide de l'interface sera donc **le refus du backend**, pas un défaut de l'interface.
  - Décisions 40 à 44 consignées dans `docs/JOURNAL.md` : React 19 avec `docs/DAT.md` corrigé
    plutôt que contourné ; TypeScript conservé à `5.9.3` après réexamen **mesuré** de `7.0.2`
    (décision 39 close) ; projet npm unique avec Vite pointé sur `webapp/` ; aucune bibliothèque
    d'internationalisation ; client Supabase **sans persistance de session**, faute de
    consentement recueilli (`CLAUDE.md` §11).
  - **INC-021** ouverte : aucune unité ne porte l'écran de connexion, que la Definition of Done de
    `CRM-011` présuppose pourtant. Trois options d'arbitrage sont posées, **aucune n'est prise** ;
    l'écran n'est pas écrit par anticipation.

- **`CRM-006` — Spécification des types générés, écrite avant tout code.**
  - `docs/SPEC-types.md` : d'où viennent les types TypeScript du produit, où ils vivent, comment
    ils se régénèrent, et **ce qui prouve qu'ils n'ont pas dérivé** du schéma réellement migré.
  - Spécification rédigée **après mesure** du comportement réel de
    `supabase/postgres-meta:v0.96.6`, la version épinglée : route, code `200`, sortie de 300 lignes
    et 8 527 octets sur le schéma d'amorçage, **déterminisme constaté** sur deux appels successifs.
  - Mesure notable : le service `meta` **ne publie aucun port** sur l'hôte — la génération passe
    nécessairement par `docker exec`, et exige donc la pile de développement démarrée.
  - Mesure notable : `detect_one_to_one_relationships=true` ajoute `isOneToOne` aux relations ;
    sans lui, `supabase-js` type mal une relation embarquée.
  - Limite nommée d'emblée : les contraintes `CHECK` **ne survivent pas** à la génération —
    `workspace_members.role` se type `string`, pas `'admin' | 'business_developer' | 'viewer'`.
    Seule la base refuse une valeur hors vocabulaire.
  - Décisions 36 à 38 consignées dans `docs/JOURNAL.md` : fichier **versionné** plutôt que produit
    au build, générateur `postgres-meta` déjà présent plutôt que CLI à télécharger, et
    `package.json` introduit par cette unité **réduit aux commandes que sa DoD nomme**.
  - **INC-008** mise à jour : sa première question est réglée par nécessité, la seconde — une
    façade `npm` par-dessus les scripts — reste **ouverte et non préemptée**.

- **`CRM-006` — Types TypeScript générés depuis le schéma (`[~]`).**
  - `webapp/src/lib/database.types.ts` : les types du socle d'identité, **générés depuis la base
    réellement migrée** et versionnés, en-tête de traçabilité réémis à chaque génération.
  - `scripts/generate-types.sh` : trois modes — régénération, `--check` qui compare sans écrire,
    `--stdout`. Aucune dépendance nouvelle : le générateur est le service `meta` déjà présent pour
    Studio (décision 37).
  - `package.json` et `tsconfig.json` : `npm run types:generate`, `npm run types:check`,
    `npm run typecheck`, en mode `strict`. **Aucun alias `npm` des scripts de lancement** — la
    façade `npm` reste un arbitrage ouvert (décision 38, INC-008).
  - `webapp/src/lib/database.types.test-d.ts` : **19 assertions de type** vérifiées à la
    compilation, dont deux qui **figent des limites connues** et échoueront volontairement quand
    leur cause disparaîtra — le vocabulaire des rôles s'il devient un type énuméré, les relations
    incomplètes à `CRM-020` et `CRM-021`.
  - `scripts/verify-types.sh` : **30 contrôles, aucune anomalie**. Garde anti-dérive éprouvée
    **par le fichier et par le schéma** — une table réellement créée en base la fait échouer, puis
    son retrait rend la sortie identique au fichier versionné. Générateur arrêté : échec explicite
    et **aucun fichier écrit**, vérifié par empreinte.
  - Les sept harnais des unités précédentes rejoués — 33, 38, 23, 26, 26, 42 et 49 contrôles —
    aucune régression.
  - **Reste ouvert** : le build de la webapp qu'exige la Definition of Done, impossible avant
    `CRM-007` faute de webapp. Contradiction d'ordonnancement consignée en **INC-020**, remplacée
    par un `tsc --noEmit` strict qui est **moins qu'un build** et le dit.
  - Limites nommées : les contraintes `CHECK` ne survivent pas à la génération (`role` se type
    `string`) ; les types n'expriment aucun droit ; le prérequis Node 24 du dépôt n'a pas été
    exercé, les preuves ayant été obtenues sur Node 22.22.2.

- **`CRM-005` — Spécification du seed, écrite avant tout code.**
  - `docs/SPEC-seed.md` : contrat des données de développement — l'espace de travail, les trois
    comptes et leurs rôles, les identifiants **stables**, le mot de passe de développement, les
    gardes, et les **12 preuves** exigées, toutes exécutées hors interface.
  - Spécification rédigée **après mesure** du comportement réel de `supabase/gotrue:v2.189.0` et
    de `postgrest/postgrest:v14.12`, et non de mémoire.
  - Mesure notable : l'API d'administration GoTrue **accepte un identifiant fourni** par
    l'appelant, ce qui rend les identifiants stables tenables sans lecture préalable.
  - Mesure notable : mettre à jour les métadonnées d'un compte **ne met pas à jour son profil** —
    le trigger de `CRM-003` est `AFTER INSERT` et ne réécrit jamais un profil existant. Le seed
    converge donc `profiles` explicitement, au lieu de le supposer.
  - Mesure notable : l'API d'administration **n'applique pas** la politique de mot de passe qu'un
    utilisateur subit — un mot de passe de 8 caractères crée un compte qui se connecte réellement.
  - Décisions 32 à 34 consignées dans `docs/JOURNAL.md` ; contradiction **INC-018** (politique de
    mot de passe démentie sur le chemin d'administration) consignée **sans résolution implicite**.

- **`CRM-005` — Seed socle livré et prouvé (`[x]`).**
  - `supabase/seed/apply-seed.sh` : un espace de travail **P2Enjoy SAS** et trois comptes couvrant
    les trois rôles de workspace — `admin`, `business_developer`, `viewer`.
  - **Produit par les vrais mécanismes** : comptes par l'API d'administration GoTrue, profils par
    le trigger de `CRM-003`, espace de travail et appartenances par l'API REST. **Aucun `psql`,
    aucun `INSERT` direct** (décision 32).
  - **Identifiants stables**, fixés et préfixés `5eed` pour qu'une ligne seedée se reconnaisse sans
    requête (décision 33). Rendu possible par une mesure : l'API accepte un `id` fourni.
  - **Convergent** (décision 34) : rejoué sans doublon, il rattrape une dérive réellement
    provoquée. Le profil est convergé par un `PATCH` explicite, une mise à jour de métadonnées ne
    déclenchant pas le trigger de `CRM-003`.
  - **Garde** : refuse tout profil d'environnement autre que `dev`, et il est vérifié qu'aucune
    écriture n'a lieu pendant ce refus. La production n'applique jamais de seed.
  - `supabase/tests/0003_seed_socle.test.sql` : **30 assertions** pgTAP, le même contrat vu au
    niveau SQL. `scripts/verify-seed.sh` : **49 contrôles, aucune anomalie**, couvrant les 12
    preuves de `docs/SPEC-seed.md` §7 hors interface, dont la **connexion réelle** des trois
    comptes et la conformité du `sub` de leur jeton.
  - Harnais **non complaisant, éprouvé en faussant réellement le seed** : rôle faussé → 4
    anomalies ; identifiant faussé → jusqu'à 7 anomalies ; code de sortie `1` à chaque fois.
  - Vérification visuelle observée : `docs/captures/CRM-005/` — comptes, profils, workspace et
    appartenances dans Studio.

- **`CRM-011` — Spécification de l'authentification, écrite avant tout code.**
  - `docs/SPEC-auth.md` : cycle de vie d'un compte de bout en bout — inscription libre refusée,
    invitation, acceptation, connexion, session, déconnexion, réinitialisation de mot de passe —,
    politique de mot de passe, contenu du jeton, et les **20 preuves de refus et d'acceptation**
    exigées, toutes exécutées hors interface.
  - Spécification rédigée **après mesure** du comportement réel de `supabase/gotrue:v2.189.0` et
    non de mémoire : GoTrue est un service tiers dont le comportement fait autorité.
  - Mesure notable : le refus d'inscription libre **n'est pas contournable par le privilège** — la
    clé `service_role` est refusée exactement comme la clé anonyme.
  - Mesure notable : l'API ne renseigne pas sur l'existence d'un compte — adresse inconnue et mot
    de passe erroné rendent le même message, et `recover` sur une adresse inconnue rend `200` sans
    émettre d'email.
  - Décisions 29 à 31 consignées dans `docs/JOURNAL.md` ; contradictions **INC-015** (parcours
    d'invitation sans composant pour le porter) et **INC-016** (gabarits d'emails, repli silencieux
    vers l'anglais) consignées sans résolution implicite.

- **`CRM-011` — Authentification durcie et prouvée hors interface (partiel : ni écran ni E2E
  d'interface avant `CRM-007`).**
  - **La longueur minimale de mot de passe passe de 6 à 12** (décision 29). Le défaut de GoTrue
    n'était pas théorique : un mot de passe de six caractères était **réellement accepté**.
    Nouvelle variable `PASSWORD_MIN_LENGTH`, documentée dans `.env.example` et câblée dans le
    service `auth`. Prouvée dans les deux sens — onze caractères refusés, douze acceptés.
  - `scripts/verify-auth.sh` : harnais de preuves rejouable, **42 contrôles, aucune anomalie**,
    couvrant les vingt scénarios de `docs/SPEC-auth.md` §7 — invitation, acceptation **en suivant
    le lien de l'email reçu**, connexion, refus, contenu du jeton, session, déconnexion,
    réinitialisation menée à son terme, suppression.
  - **Le harnais commence par comparer la configuration réellement appliquée au conteneur aux
    valeurs du `.env`** : sans ce contrôle, tous les suivants mesureraient les défauts de l'image
    en croyant mesurer le produit.
  - **Non-complaisance éprouvée dans les deux sens** : un GoTrue **jetable**, même version
    épinglée, portant le réglage affaibli, doit accepter ce que la pile refuse ; et le harnais a été
    **réellement mis en échec** contre la pile affaiblie — `DISABLE_SIGNUP=false` produit
    6 anomalies, `PASSWORD_MIN_LENGTH=6` en produit 2.
  - **Vérification visuelle observée** : `docs/captures/CRM-011/` — moniteur Inbucket et les deux
    emails ouverts. Constat relevé à cette occasion : les emails de GoTrue sont en **HTML seul**,
    sans partie `text/plain` (INC-016).
  - **Comportement d'exploitation mesuré et documenté** : une variable ajoutée au gabarit
    n'atteint pas un `.env` existant, mais la garde de `CRM-002` refuse le démarrage et **nomme**
    la variable manquante. Marche à suivre écrite dans `docs/PROD_MIGRATIONS.md` §4.
  - `README.md` §7, §9, §10 et §11, `docs/DAT.md` §4.1 et §7, `docs/PROD_MIGRATIONS.md` §2 et §4,
    `docs/manual.md` mis à jour. **INC-017** relevée au passage : `README.md` §11 annonce encore
    comme non vérifié ce que `CRM-004` a mesuré — consignée, non corrigée ici, car elle relève
    d'un autre périmètre.

- **`CRM-010` — Fonctions d'autorisation (partiel : 4 fonctions sur 6, voir INC-013).**
  - `supabase/migrations/0002_fonctions_autorisation.sql` : `app.resolve_access`,
    `app.workspace_role`, `app.is_workspace_member`, `app.is_workspace_admin`. **Aucune politique
    RLS** — le refus par défaut posé par `CRM-003` reste intact, ce que les preuves vérifient
    explicitement.
  - **L'algorithme de résolution des droits fins est isolé des tables qu'il ne peut pas encore
    lire** (décision 25). `app.resolve_access(ws_role, track_access, channel_access)` est une
    fonction **pure** : elle se prouve par énumération **exhaustive** de ses **64 combinaisons**
    d'entrées, sans fixture ni compte. Les quatre fonctions différées n'auront plus qu'à lire leur
    ligne et l'appeler.
  - **L'absence de récursion est démontrée en la provoquant** (décision 27) : une politique
    auto-référente échoue en `42P17`, une jumelle `SECURITY INVOKER` épuise la pile en `54001`, et
    la même politique adossée à la fonction livrée répond sans erreur avec le filtrage attendu.
    Fait relevé au passage, contraire à l'attente : PostgreSQL **ne détecte pas** la récursion
    lorsqu'elle traverse une fonction.
  - **Les droits ne sont pas portés par le jeton** : l'appartenance retirée, le même jeton non
    expiré cesse immédiatement d'ouvrir des droits. Mesuré en base **et** sous PostgREST.
  - **`EXECUTE` est accordé à `anon`** (décision 26), pour que le refus d'un appelant anonyme reste
    **zéro ligne** au lieu d'une erreur de privilège. Le droit n'ouvre rien, et `PUBLIC` reste
    exclu — vérifié sur l'ACL des quatre fonctions.
  - `scripts/verify-authz.sh` : harnais de preuves rejouable, **26 contrôles, aucune anomalie**, et
    non complaisant — sept affaiblissements volontaires le font échouer. Suite pgTAP
    `supabase/tests/0002_fonctions_autorisation.test.sql` : **127 assertions, aucune anomalie**.
  - Preuves **hors interface** avec les jetons réels de trois profils : chaque profil ne voit que
    son workspace, l'anonyme obtient `200` et `[]` (preuve n° 11), un `viewer` ne modifie rien, un
    administrateur d'un autre workspace non plus (preuve n° 3). Le schéma `app` n'étant pas exposé
    par l'API, deux politiques d'instrumentation sont posées temporairement puis retirées, et
    l'absence de toute politique résiduelle est vérifiée (décision 28).
  - `docs/INCONSISTENCY_REPORT.md` : **INC-013 ouverte** — quatre des six fonctions dépendent de
    `tracks`, `channels` et `cards`, livrées deux chunks plus tard ; trois options d'arbitrage sont
    proposées, à trancher avant `CRM-012`. **INC-014 ouverte** — aucune unité ne porte nommément
    les politiques RLS des tables d'identité, ni la preuve de refus n° 10.
  - `docs/SCHEMA.md` §9, `docs/SPEC-permissions-rls.md` §3, §3.1, §3.2, `docs/DAT.md` §7,
    `docs/PROD_MIGRATIONS.md` §3, `README.md` §5 et §7 mis à jour dans le même changement.
  - **L'unité reste `[~]`** : les quatre fonctions `can_*` ne sont pas livrables dans l'ordre
    actuel du plan.

- **`CRM-004` — Chiffrement des secrets de messagerie : hypothèse levée, décision prise.**
  - `scripts/verify-vault.sh` : harnais de preuves rejouable et **autonome** — il ne dépend ni de
    `.env` ni de la pile en cours d'exécution, crée ses propres conteneur et volumes jetables et
    les détruit en sortant. **26 vérifications, aucune anomalie.**
  - L'image **réellement épinglée** par `docker-compose.yml` est mesurée, et non supposée :
    `supabase_vault` **0.3.1** présente, déjà installée et préchargée ; `pg_cron` **1.6.4**
    disponible, préchargé et fonctionnel ; `pgcrypto` 1.3, `pg_net` 0.20.3, `pgtap` 1.3.3.
  - **Vault est retenu ; le repli `pgcrypto` est abandonné** (décision 23). Entretenir un second
    chemin de chiffrement que rien n'obligerait à exercer reviendrait à ne jamais l'éprouver avant
    le jour où il servirait.
  - Cloisonnement mesuré **hors interface** avec les rôles réels : `anon` et `authenticated` sont
    refusés sur le schéma `vault` tout entier — donc plus fortement qu'un `REVOKE` de colonne —,
    tandis que `service_role` lit, déchiffre et crée. Le `REVOKE` sur `secret_id` reste exigé : il
    porte sur des tables de `public`, exposées par PostgREST.
  - **La clé racine de Vault vit hors de `PGDATA`** (décision 24), dans le volume `db-config`.
    Mesuré : PGDATA restauré sans elle, le chiffré subsiste et le déchiffrement échoue. Elle
    devient un **élément obligatoire du périmètre de sauvegarde** — `docs/DAT.md` §10 et
    `docs/PROD_MIGRATIONS.md` §2.1, §5, §6, §7.
  - `docs/INCONSISTENCY_REPORT.md` : **INC-001 close**, avec sa mesure et sa décision. **INC-012
    ouverte** : la mesure dément le motif principal de la décision 8 — `pg_cron` est disponible.
    Le résultat de la décision est conservé, son énoncé corrigé dans `docs/DAT.md` §3.3 et §12, et
    la réouverture de l'arbitrage est laissée au responsable.
  - `docs/DAT.md` §8, §10, §12, §15, `docs/SCHEMA.md` §11, `docs/SPEC-mail-subsystem.md` §2.3,
    `README.md` §5, §7, §12 mis à jour dans le même changement.
  - **Débloque `CRM-052` et `CRM-053`.**

- **`CRM-003` — Migrations d'amorçage : identité et cloisonnement.**
  - `supabase/migrations/0001_identite_et_cloisonnement.sql` : extension `pgcrypto`, schéma `app`
    (non exposé par l'API REST), et les cinq tables de `docs/SCHEMA.md` §1 — `profiles`,
    `workspaces`, `workspace_members`, `track_members`, `channel_members`.
  - Création automatique du profil à l'ouverture d'un compte, par trigger sur `auth.users` : le
    seul point qui capte tous les modes de création — invitation, seed, API d'administration.
  - **Refus par défaut** : RLS activée sur les cinq tables, sans aucune politique. Une lecture
    anonyme ou authentifiée retourne zéro ligne, une écriture est refusée, jusqu'aux politiques de
    `CRM-010` et `CRM-012`. Les privilèges de table sont posés explicitement plutôt qu'hérités des
    privilèges par défaut de l'image.
  - Les migrations du dépôt sont **idempotentes** : le `migrations-runner` ne tient aucun registre
    et rejoue tout le répertoire à chaque démarrage.
  - `supabase/tests/0001_identite_et_cloisonnement.test.sql` : suite pgTAP de l'unité
    (**70 assertions**).
  - `scripts/verify-migrations.sh` : harnais rejouable des preuves de l'unité (**23 contrôles**),
    dont la création d'un compte par l'API d'administration GoTrue et les refus mesurés hors
    interface avec les jetons réels.
- **`CRM-002` — Scripts de lancement et contrat d'environnement.** *(unité `[~]` : une preuve
  reste bloquée par une dépendance, voir les notes)*
  - `.env.example` : gabarit documenté des **76** variables — rôle, format, caractère
    obligatoire, valeur d'exemple non sensible. Aucun secret réel ; les valeurs sensibles portent
    un marqueur `CHANGE_ME_*`.
  - `runDev.sh` : amorce `.env` au premier lancement en **tirant chaque secret au hasard**, en
    mode `600`, sans jamais écraser un fichier existant. `ANON_KEY` et `SERVICE_ROLE_KEY` sont
    dérivées du `JWT_SECRET` produit, sous forme de jetons HS256 valides. Options `--dev`,
    `--withLog <composant>`, `--bootstrap`, `--stop`.
  - `runProd.sh` : démarre l'assemblage de production. N'amorce jamais de fichier
    d'environnement et n'invente aucun secret ; refuse un profil de développement et refuse
    `APPLY_MIGRATIONS=true`.
  - `resetMe.sh` : détruit la base et les volumes locaux, redémarre à froid, rejoue les
    migrations, puis le seed s'il existe. Refuse tout profil autre que `dev` et exige une
    confirmation explicite.
  - `scripts/lib/env.sh` : socle commun — lecture du fichier d'environnement, amorçage,
    validation contre le gabarit, gardes de profil.
  - `scripts/verify-scripts.sh` : harnais rejouable des preuves de l'unité (**38 contrôles**).
  - Nouvelle variable `P2ENJOY_ENV_PROFILE` (`dev` ou `prod`), garde des trois scripts.
  - `STACK_RLIMIT_NOFILE` s'ajuste à la limite dure de l'hôte lors de l'amorçage, et le signale.
- **`CRM-001` — Pile Supabase self-hosted, à versions épinglées.**
  - `docker-compose.yml` : assemblage commun — PostgreSQL 17, GoTrue, PostgREST, Realtime,
    Storage, Supavisor, Kong, et un conteneur `migrations-runner` qui rejoue
    `supabase/migrations/*.sql` au démarrage.
  - `docker-compose.dev.yml` : Supabase Studio, `postgres-meta`, MinIO et Inbucket, tous publiés
    sur l'interface de bouclage uniquement.
  - `docker-compose.prod.yml` : Caddy pour TLS et fichiers statiques, aucun outillage de
    développement, ni Kong ni PostgreSQL exposés.
  - `supabase/docker/` : configuration déclarative de Kong et scripts d'initialisation de la
    base, repris de la distribution self-hosted officielle.
  - `caddy/Caddyfile` : terminaison TLS, en-têtes de sécurité, application monopage.
  - `scripts/verify-stack.sh` : harnais rejouable des preuves de la Definition of Done
    (33 contrôles).
  - Le stockage vise **toujours** S3 : MinIO en développement, fournisseur réel en production.
  - Captures de vérification visuelle : `docs/captures/CRM-001/`.
- Amorçage du dépôt : `.gitignore`, `.editorconfig`, `.nvmrc` (Node 24).
- Documentation de référence complète, rédigée et committée **avant tout code**, conformément à
  la règle de persistance immédiate des décisions :
  - `README.md` — objectif, stack, prérequis, commandes, variables, structure, limites connues ;
  - `docs/DAT.md` — architecture technique, composants, flux, déploiement, compromis ;
  - `docs/SCHEMA.md` — modèle de données complet et contraintes ;
  - `docs/DESIGN_SYSTEM.md` — charte P2Enjoy appliquée au CRM, tokens, composants, accessibilité ;
  - `docs/SPEC-workflow-engine.md` — catalogue de nœuds partagé, workflows dérivables par track,
    transitions contraintes appliquées côté base ;
  - `docs/SPEC-form-composer.md` — champs conditionnels par étape et validation au moment de la
    transition ;
  - `docs/SPEC-mail-subsystem.md` — comptes entrants IMAP et identités sortantes SMTP découplés,
    classement des messages, dossiers imbriqués, file d'envoi résiliente ;
  - `docs/SPEC-permissions-rls.md` — rôles, politiques RLS et preuves de refus exigées ;
  - `docs/MASTER_PLAN.md` — index d'exécution autoritatif référencé par les commentaires `@spec` ;
  - `docs/BACKLOG.md` — unités `CRM-NNN` avec leur Definition of Done ;
  - `docs/JOURNAL.md` — décisions de conception et leurs justifications ;
  - `docs/PROD_MIGRATIONS.md` — contrat de déploiement et prérequis manuels ;
  - `docs/manual.md` — manuel utilisateur ;
  - `docs/INCONSISTENCY_REPORT.md` — registre des contradictions en attente d'arbitrage.

#### Corrigé

- **`CRM-002` passe `[x]`.** Sa dernière case ouverte — « `resetMe.sh` rejoue le seed » — est
  levée : `./resetMe.sh --yes` détruit le cluster, rejoue les migrations à blanc **puis applique
  le seed**, en 45,6 s, et les trois comptes sont constatés sur la base neuve. INC-009 peut être
  close par le responsable.
- **Suite pgTAP de `CRM-003` corrigée** (décision 35) : elle supposait une base vide — décompte
  global des profils, et slug `p2enjoy` réservé, ce dernier provoquant une **erreur d'insertion**
  qui interrompait tout ce qui suivait. Elle ne porte plus que sur ses propres fixtures et repasse
  à **70/70**. Aucune régression sur les sept harnais : **237 contrôles** au total.
- Contradiction **INC-019** consignée : le bandeau d'état du `README.md` décrit encore un dépôt
  sans migrations, dépassé depuis `CRM-003`. **Non corrigée ici** — elle relève de l'état global du
  dépôt, pas du périmètre de cette unité.

#### Notes

- La pile d'exécution et son outillage de lancement sont livrés et vérifiés, mais **aucun code
  applicatif ni aucune migration** ne l'est encore : `supabase/migrations/` est vide, il n'y a ni
  webapp ni service `mail-sync`.
- `CRM-002` reste `[~]` : la branche « rejoue le seed » de `resetMe.sh` **n'a pas pu être
  prouvée**, faute de seed — c'est l'objet de `CRM-005`, planifiée plus tard. Contradiction
  d'ordonnancement consignée dans `docs/INCONSISTENCY_REPORT.md`, INC-009. Aucun seed factice
  n'a été fabriqué pour rendre la preuve verte.
- Limites de vérification nommées dans `docs/BACKLOG.md` (`CRM-001`, `CRM-002`) : valeur par
  défaut de `STACK_RLIMIT_NOFILE` non éprouvée, certificat ACME non obtenu, production démarrée
  contre un fournisseur S3 simulé.
- Les commandes `npm` annoncées sans `package.json` — dont `npm run stop`, attribué à `CRM-002` —
  sont consignées dans `docs/INCONSISTENCY_REPORT.md`, INC-008. L'arrêt propre passe par
  `./runDev.sh --stop` et `./runProd.sh --stop`.

#### Modifié

- **La forme canonique de la composition d'un workflow n'a plus qu'une seule définition —
  `CRM-078`.** `app.workflow_composition_fingerprint` construisait un document `jsonb` canonique et
  n'en rendait que l'empreinte : le document était jeté. Il est extrait dans
  `app.workflow_composition_document`, dont l'empreinte devient l'appelant. **La valeur rendue est
  inchangée**, et deux assertions pgTAP figent les empreintes des deux workflows du seed pour qu'un
  écart futur rougisse avant que toutes les copies du produit ne se déclarent divergentes.

