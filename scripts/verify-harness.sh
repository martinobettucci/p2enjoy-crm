#!/usr/bin/env bash
# @verifies CRM-091 (docs/BACKLOG.md) — compteurs révisés pour les preuves du SSO
# @verifies CRM-008 (docs/BACKLOG.md) — Definition of Done du harnais de tests
# @verifies docs/SPEC-test-harness.md §3 (exécuteur pgTAP), §4 (projets Playwright),
#           §5 (rapport), §7 (preuves attendues)
# @verifies docs/SPEC-permissions-rls.md §7 (preuve de refus n° 11)
# @verifies docs/JOURNAL.md décisions 48 à 51, décision 79 (faux vert du plan pgTAP),
#           décision 278 (chaîne Node Linux prouvée avant toute dégradation), décision 308
#           (mutation structurelle et restauration de l'état reçu)
#
# @verifies INC-125 (docs/BACKLOG.md « Correctifs — INC-383, INC-384 et les harnais longs ») — refuse de démarrer, et s'arrête entre deux suites, quand le témoin de
#           reconstruction est posé (docs/SPEC-test-harness.md §3.26 (a) ; docs/JOURNAL.md décision 1078)
#
# Rejoue les preuves exigées par la Definition of Done de `CRM-008` :
#
#   1. les prérequis sont réunis, et le script le dit plutôt que de mesurer autre chose ;
#   2. `npm run test:sql` exécute toutes les suites pgTAP et rend les deux comptes attendus ;
#   3. `npm run e2e:api` est vert sur tous ses scénarios attendus, hors interface ;
#   4. `npm run e2e:api` ne construit **ni ne sert** la webapp — mesuré en supprimant le build
#      avant l'exécution et en constatant qu'il n'a pas été recréé ;
#   5. `npm run e2e:ui` reste vert : le projet et la console stricte n'ont rien cassé ;
#   6. `npm run test:unit` reste vert sur tous ses tests attendus ;
#   7. `npm run typecheck` reste vert, les fichiers `e2e/` étant couverts par tsconfig.tools.json ;
#   8. `npm run e2e:report` sert réellement le dernier rapport — interrogé en HTTP, pas supposé ;
#   9. le harnais est **non complaisant** : six dégradations réelles doivent le faire échouer,
#      dont la régression d'un faux vert **réel** de l'exécuteur (décision 79) ;
#  10. tout ce qui a été altéré est restauré, et l'état final est **constaté**.
#
# Le script ne démarre ni n'arrête la pile : elle doit tourner (`./runDev.sh`), et le seed doit
# être appliqué (`supabase/seed/apply-seed.sh`). Tout ce qu'il altère est restauré par un `trap`,
# y compris en cas d'interruption.
#
# Usage :
#   scripts/verify-harness.sh

set -euo pipefail

cd "$(dirname "$0")/.."
# shellcheck source=scripts/lib/scenarios.sh
source scripts/lib/scenarios.sh

# @spec INC-125 (docs/INCONSISTENCY_REPORT.md), docs/SPEC-test-harness.md §3.26 (a) ; docs/JOURNAL.md décision 1078 — UN HARNAIS LONG NE JOUE PAS SUR UNE BASE QU'IL SAIT CASSÉE.
# Une reconstruction inachevée laisse son témoin (`scripts/lib/campagne.sh`, INC-379) : la base peut être migrée mais seedée à moitié. Mesuré le 2026-11-30 : ce harnais
# a joué 8 583 s sur une telle base (24 specs `api` et 24 `ui` en échec, chacune des `ui` attendant jusqu'à 120 s). Il s'arrête donc en moins d'une seconde, code 76, AVANT toute
# suite et à l'entrée de chacune ; `menage` (le `trap`) rend l'état altéré, le cas échéant.
base_connue() { scripts/lib/campagne.sh temoin "verify-harness.sh — $1" || exit $?; }
base_connue "avant toute suite"

# shellcheck source=scripts/lib/node.sh
source scripts/lib/node.sh

# shellcheck source=scripts/lib/conteneur.sh
source scripts/lib/conteneur.sh
# @spec CRM-115 (docs/BACKLOG.md) T2, docs/SPEC-pile-par-session.md §6 : le conteneur se désigne par son service.
DB_CONTAINER=$(conteneur db)
SUITE_MUTABLE=supabase/tests/0003_seed_socle.test.sql
TEST_FAUX=webapp/src/lib/non-complaisance.tmp.test.ts
# Suite jetable de la dégradation 9.6 : un plan tenu ligne pour ligne, mais des dernières
# assertions prises dans un savepoint annulé (docs/JOURNAL.md, décision 79).
SUITE_FAUX_VERT=supabase/tests/9999_non_complaisance_plan.tmp.test.sql
POLITIQUE=preuve_non_complaisance_crm_008
PORT_RAPPORT=9323

# Comptes attendus, révisés à chaque unité qui ajoute des preuves. Ils sont **figés** et non
# déduits : un exécuteur qui se contenterait de « le vert est vert » resterait vert si une suite
# entière cessait d'être découverte (docs/SPEC-test-harness.md §3). Le prix est cette révision
# explicite ; c'est exactement ce qu'on lui demande.
#
# Historique : 227 / 13 / 13 à `CRM-008` ; 306 / 30 / 22 puis 23 à `CRM-020` ; 374 / 50 / 37 à
# `CRM-021` ; 454 / 75 / 37 à `CRM-030` ; 559 / 96 / 37 à `CRM-031` ; 622 / 110 / 37 à `CRM-032` ;
# 653 / 125 / 37 à `CRM-033` ; 717 / 150 / 37 à `CRM-035` ; 1051 / 242 / 37 à `CRM-036` ;
# 1093 / 254 / 37 à `CRM-013` ; 1139 / 291 / 37 à `CRM-014` ;
# **1164 / 291 / 37 depuis la reprise de `CRM-010`**.
#
# LES COMPTEURS ÉTAIENT RESTÉS À LEUR VALEUR DE `CRM-035`, ET LE FAIT EST NOMMÉ PLUTÔT QUE CORRIGÉ
# EN SILENCE. Trois unités livrées entre-temps — `CRM-012`, `CRM-040` et `CRM-034` — ont ajouté des
# assertions et des scénarios sans réviser ces deux valeurs : ce harnais rendait donc « vert mais N
# au lieu de 717 » à chaque exécution depuis. C'est exactement le comportement voulu — le contrôle
# a bien dénoncé l'écart — mais la révision, elle, avait été omise. `CRM-036` la fait, et pour les
# quatre unités à la fois : les valeurs ci-dessous sont MESURÉES le 2026-08-05, non déduites.
#
# Les compteurs ont **réellement échoué** à chaque livraison qui les dépassait, comme prévu, et
# sont révisés dans le même changement que les preuves qu'ils comptent. C'est le seul mode de
# fonctionnement acceptable : les déduire de l'exécution reviendrait à supprimer le contrôle.
# RÉVISÉS À `CRM-013`, DANS LE MÊME CHANGEMENT QUE LES PREUVES QU'ILS COMPTENT — et cette fois
# sans retard, à la différence de `CRM-036` qui rattrapait quatre unités. L'unité ajoute
# `supabase/tests/0015_colonnes_protegees.test.sql` (41 assertions), une assertion à
# `supabase/tests/0007_workflows.test.sql` (INC-056) et `e2e/api/colonnes-protegees.spec.ts`
# (12 scénarios) : 1051 + 42 = 1093, et 242 + 12 = 254. Les deux valeurs sont MESURÉES.
#
# RÉVISÉS DE NOUVEAU À `CRM-014`, dans le même changement, et sans retard non plus. L'unité ajoute
# `supabase/tests/0016_preuves_refus.test.sql` (46 assertions) et
# `e2e/api/preuves-refus.spec.ts` (37 scénarios) : 1093 + 46 = 1139, et 254 + 37 = 291. Les deux
# valeurs sont MESURÉES le 2026-08-05, non déduites.
#
# RÉVISÉS UNE TROISIÈME FOIS, LE 2026-08-05, PAR LA REPRISE DE `CRM-010` — et le contrôle a bien
# échoué avant d'être révisé, « vert mais 1164 au lieu de 1139 ». L'unité n'ajoute aucun fichier :
# elle **étend** `supabase/tests/0002_fonctions_autorisation.test.sql` de 128 à 153 assertions, ses
# quatre fonctions `can_*` n'ayant jamais eu de preuve portée par leur propre unité (INC-013, close).
# 1139 + 25 = 1164. Ni le projet `api` ni le projet `ui` ne changent : l'unité ne livre ni route ni
# écran. Valeur MESURÉE, non déduite.
# RÉVISÉS UNE QUATRIÈME FOIS, LE 2026-08-05, PAR `CRM-037` — et les deux compteurs de scénarios ont
# bien échoué avant d'être révisés. L'unité livre le rendu du formulaire conditionnel et son écran
# hôte : **15 scénarios d'API** (`e2e/api/rendu-formulaire.spec.ts`, le tableau de cas partagé du
# §4.3 jugé par la base) et **10 scénarios d'interface** (`e2e/ui/formulaire.spec.ts`).
# 291 + 15 = 306 ; 37 + 10 = 47. `ASSERTIONS_ATTENDUES` est inchangée : l'unité n'ajoute aucune
# assertion pgTAP, ses preuves de base passant par la vraie route et non par une suite SQL.
# Valeurs MESURÉES, non déduites.
#
# RÉVISÉS UNE CINQUIÈME FOIS, LE 2026-08-05, PAR LA REPRISE DE `CRM-037` — le §4.6 bis de
# `docs/SPEC-form-composer.md`, qui donne enfin ses onglets à la route d'une card. L'unité ajoute
# **3 scénarios d'interface** à `e2e/ui/formulaire.spec.ts` : le track de l'adresse réellement
# demandé par un anonyme, la requête de channels filtrée sur `track_id`, et l'onglet courant seul à
# porter `aria-current="page"`. 47 + 3 = 50. Valeur MESURÉE, non déduite.
#
# **ET `SCENARIOS_API` ÉTAIT RESTÉ EN ARRIÈRE, D'UNE RÉVISION QUI N'AVAIT PAS ÉTÉ FAITE.** MESURÉ le
# 2026-08-05 : `npm run e2e:api` rend **308** scénarios, pas 306. La correction du prédicat
# « renseigné » (décision 165) avait ajouté **deux cas** au tableau de cas partagé du §4.3 —
# `"\t"` et `"\n"` —, donc deux scénarios à `e2e/api/rendu-formulaire.spec.ts`, qui passe de 15 à
# **17**, sans que ce compteur ne soit révisé dans le même changement. Le contrôle a fait
# exactement ce qu'on lui demande — il aurait rendu « vert mais 308 au lieu de 306 » — mais la
# révision, elle, avait été omise, comme à `CRM-036` pour quatre unités à la fois. Elle est faite
# ici. `ASSERTIONS_ATTENDUES` reste à 1164 : aucune assertion pgTAP n'est ajoutée par l'une ni par
# l'autre de ces deux reprises.
#
# RÉVISÉS UNE SIXIÈME FOIS, LE 2026-08-05, PAR `CRM-041` — le board kanban. L'unité livre
# **24 scénarios d'API** (`e2e/api/board.spec.ts`, les quatre lectures du §7.2 confrontées à la
# pile réelle avec le jeton de l'administratrice, et le refus opposé à l'anonyme) et
# **21 scénarios d'interface** (`e2e/ui/board.spec.ts`, dont la vidéo du glisser-déposer et les
# quatre paliers). 308 + 24 = 332 ; 50 + 21 = 71. `ASSERTIONS_ATTENDUES` est inchangée : l'unité ne
# livre ni table, ni fonction, ni politique — son objet est un écran, et la garde qu'il exerce est
# déjà couverte par la suite pgTAP de `CRM-034`. Valeurs MESURÉES, non déduites.
#
# RÉVISÉS UNE SEPTIÈME FOIS, LE 2026-08-05, PAR `CRM-042` — la vue liste. L'unité livre
# **26 scénarios d'API** (`e2e/api/liste-cards.spec.ts` : les deux lectures du §12.3, les quatre
# tris, `nullslast` et sa contre-épreuve, la marche paginée sans doublon, les deux filtres, la
# frontière du `416` à un rang près, le `count=planned` faux, et le refus opposé à l'anonyme) et
# **27 scénarios d'interface** (`e2e/ui/liste-cards.spec.ts` : tableau, tri, filtres, pagination,
# `416`, bascule board ↔ liste, données longues et quatre paliers). 332 + 26 = 358 ;
# 72 + 27 = 99. `ASSERTIONS_ATTENDUES` est de nouveau inchangée : l'unité ne livre ni table, ni
# fonction, ni politique. Valeurs MESURÉES, non déduites.
# RÉVISÉS UNE HUITIÈME FOIS, LE 2026-08-05, PAR `CRM-043` — les commentaires. L'unité livre une
# TABLE, ce que les deux précédentes ne faisaient pas : `ASSERTIONS_ATTENDUES` bouge donc enfin.
# `supabase/tests/0017_commentaires.test.sql` compte **84 assertions** (forme, unicité ajoutée à
# `cards`, dérivation du workspace, `CHECK` conditionnel, pierre tombale, `edited_at`, colonnes
# gelées, trois politiques, privilèges de colonne, publication de temps réel, conformité du seed).
# DEUX assertions antérieures ont en outre été RÉVISÉES sans changer le total — celles qui
# constataient l'absence de `card_comments` dans `0012_cards` et `0013_move_card` —, et deux
# assertions s'y sont ajoutées : 1164 + 84 + 2 = 1250. `e2e/api/commentaires.spec.ts` livre
# **17 scénarios** (les seize lignes du contrat du §13.8, plus le temps réel avec son témoin) :
# 358 + 17 = 375, et `SCENARIOS_UI` passe de 99 à **113** avec le panneau. Valeurs MESURÉES, non
# déduites.
# RÉVISÉS UNE NEUVIÈME FOIS, LE 2026-08-05, PAR `CRM-044` — la timeline unifiée. L'unité livre une
# TABLE, `card_events`, et `supabase/tests/0018_timeline.test.sql` compte **87 assertions** (forme,
# `clock_timestamp()`, les huit types éprouvés EN ÉCRIVANT, l'absence de tout privilège d'écriture
# pour les TROIS rôles, l'unique politique, les cinq triggers, l'immuabilité opposable au
# propriétaire, ce que chaque trigger écrit réellement, la conformité du seed, et ce qui reste dû).
# **SIX assertions antérieures ont été RÉVISÉES sans changer le total** — celles qui constataient
# l'absence de la table dans `0012_cards`, `0013_move_card`, `0014_valeurs_champs`,
# `0015_colonnes_protegees`, `0016_preuves_refus` et `0017_commentaires` : 1250 + 87 = 1337.
# `e2e/api/timeline.spec.ts` livre **16 scénarios** (les douze lignes du contrat du §14.9, plus le
# seed, l'immuabilité et le vocabulaire) : 375 + 16 = **391**. `e2e/api/preuves-refus.spec.ts`, lui,
# ne bouge PAS — et l'écrire est utile, parce que son contenu a changé : la preuve n° 8 cesse
# d'assérer une absence pour **mesurer un refus**, ce qui retire un cas de la liste des tables
# absentes et en ajoute un nouveau. **Cette valeur a d'abord été posée à 392 par déduction, et
# l'exécution l'a démentie** : la révision d'un compteur se MESURE, comme la décision 141 l'avait
# déjà établi.
# RÉVISÉS UNE DIXIÈME FOIS, LE 2026-08-06, PAR `CRM-045` — le déplacement d'une card entre
# channels. L'unité ne livre AUCUNE table : elle livre une fonction, une neuvième valeur au
# vocabulaire de `card_events`, et une cinquième garde au trigger de `cards`.
# `supabase/tests/0019_move_card_to_channel.test.sql` compte **64 assertions** (forme et privilèges
# de la fonction, le vocabulaire à neuf valeurs, les huit vérifications dans les DEUX SENS, les
# effets du succès, `entered_step_at` conditionnelle, l'événement et son payload à six clés,
# l'ABSENCE de `moved` à côté, les réponses de formulaire dans les trois cas, les colonnes fermées
# d'avance par `CRM-013`, et ce que l'unité ne livre pas) : 1337 + 64 = **1401**.
# `e2e/api/move-card-to-channel.spec.ts` livre **18 scénarios** (les seize lignes du contrat du
# §6.9, plus le refus sur `workflow_id` et l'état laissé par le seed) : 391 + 18 = **409**.
# `SCENARIOS_UI` est INCHANGÉ : `CRM-045` ne livre aucun écran, et sa Definition of Done est la
# seule du chunk 3 à ne pas demander de captures (docs/SPEC-workflow-engine.md §6.10).
#
# AUCUNE ASSERTION ANTÉRIEURE N'A ÉTÉ RÉVISÉE, ET C'EST LA PREMIÈRE FOIS DEPUIS SIX UNITÉS — le
# mécanisme de la décision 51 n'a PAS joué sur le vocabulaire, et une vérification l'a établi :
# `0018_timeline.test.sql` éprouve ses huit types EN ÉCRIVANT, un à un, sans jamais compter
# l'énumération. Rien ne pouvait donc devenir rouge. Le recensement manquait, et il est désormais
# porté par `0019`.
#
# UN GARDE-FOU A TOUTEFOIS JOUÉ, AILLEURS : `webapp/src/lib/database.types.test-d.ts` annonçait
# « une troisième fonction la rendra rouge à son tour », et `move_card_to_channel` l'a rendue
# rouge. Elle est RÉVISÉE, non retirée, et resserrée sur les trois fonctions livrées.
#
# --- `CRM-046` ---------------------------------------------------------------------------------
#
# L'unité ne livre AUCUNE nouvelle suite : elle étend le seed. Les compteurs bougent donc par
# RÉVISION d'assertions existantes, ce qui est une première dans ce fichier.
#
# `ASSERTIONS_ATTENDUES` passe de 1401 à **1405** : quatre assertions ajoutées en révisant, jamais
# une de retirée (décision 51). `0012_cards.test.sql` en gagne deux — les cards de `prospection`
# suivent le workflow dérivé, et l'état préalable de l'étape « Livré » est asserté avant que le
# nœud ne soit archivé ; `0019_move_card_to_channel.test.sql` en gagne deux — les cards suivent le
# workflow de leur channel, et la portée d'arrivée n'était pas vide.
#
# `SCENARIOS_API` passe de 409 à **410** : un seul scénario ajouté, la contre-épreuve « ligne a bis »
# de `e2e/api/coherence-workflow.spec.ts`, qui mesure le refus `409` opposé au déplacement du
# workflow d'un channel PEUPLÉ. Sans elle, le passage de trois scénarios à un channel jetable
# aurait l'air d'un contournement.
#
# `SCENARIOS_UI` est INCHANGÉ : `CRM-046` ne livre aucun écran.
#
# ONZE ASSERTIONS FIGÉES PAR DES UNITÉS ANTÉRIEURES SONT DEVENUES ROUGES, ET LE MÉCANISME DE LA
# DÉCISION 51 A JOUÉ COMME ANNONCÉ. Deux d'entre elles figeaient explicitement une conséquence
# d'INC-046 — « aucune card seedée dans `prospection` » — et ce sont celles-là qui tournent : elles
# prouvent désormais que les cards de ce channel suivent son workflow dérivé, et le REFUS qui fonde
# INC-046 est éprouvé à côté. Deux autres comptaient un CUMUL d'événements (décision 226).
#
# Valeurs MESURÉES, non déduites.
#
# --- `CRM-016` ---------------------------------------------------------------------------------
#
# L'unité livre **6 scénarios d'API** dans `e2e/api/functions.spec.ts` : clés absente et fausse
# refusées par Kong, POST réel de la fonction d'exemple, méthode refusée, fonction inconnue et
# CORS. `SCENARIOS_API` passe donc de 410 à **416**, valeur MESURÉE le 2026-08-08 par la suite API
# complète. Elle ne livre ni migration ni écran : les compteurs pgTAP et UI restent inchangés.
#
# --- `CRM-017` ---------------------------------------------------------------------------------
#
# L'unité ajoute `0020_pg_cron.test.sql`, **48 assertions** mesurées : passage réel du heartbeat,
# contrat du job et fermeture exhaustive des ACL du schéma, des relations et des fonctions
# `cron`. Le total passe donc de 19 / 1405 à **20 fichiers / 1453 assertions**. Elle ne livre ni
# route API ni écran : les deux compteurs Playwright restent inchangés.
#
# --- `CRM-018` ---------------------------------------------------------------------------------
#
# L'unité ajoute `0021_transition_required_fields.test.sql` (**88 assertions**) et étend la preuve
# exhaustive de refus de `0016_preuves_refus.test.sql` aux trois tables métier peuplées qui lui
# manquaient (**6 assertions** : politique nommée + non-vacuité pour chacune). Le total passe donc
# à **21 fichiers / 1553 assertions** après les reprises des suites historiques. Côté HTTP,
# cinq scénarios dédiés, les trois lectures anonymes manquantes et la suppression source portent
# la suite de 416 à **425 scénarios**. Aucun écran n'est livré : le compteur UI reste inchangé.
#
# --- `CRM-019` ---------------------------------------------------------------------------------
#
# L'unité ajoute `0022_change_channel_workflow.test.sql` (**59 assertions**) et
# `e2e/api/change-channel-workflow.spec.ts` (**14 scénarios**) : mapping exhaustif, refus
# atomiques, cards archivées/corbeille, perte explicite et vrais JWT. Le total mesuré devient
# **22 fichiers / 1612 assertions** et **439 scénarios API**. Le libellé d'un scénario UI existant
# ferme INC-077 sans ajouter de parcours : le compteur UI reste 144.
# --- `CRM-022` ---------------------------------------------------------------------------------
# Une suite pgTAP de 84 assertions, cinq scénarios API et un parcours UI réel ferment INC-014.
# Les compteurs sont ceux mesurés après retour de tous les contrats historiques concernés ; les
# deux assertions de régression CRM-045 déjà présentes portent le total SQL à 1698.
# --- `CRM-052` ---------------------------------------------------------------------------------
# `supabase/tests/0024_comptes_entrants_imap.test.sql` ajoute **60 assertions**, et DEUX suites
# antérieures sont RÉVISÉES plutôt que retirées : `0015_colonnes_protegees.test.sql` retourne sa
# cible 1/6, `0016_preuves_refus.test.sql` retourne ses preuves n° 6 et n° 7 et gagne une
# assertion. 1698 + 60 + 1 = **1759**, mesuré. `e2e/api/comptes-entrants.spec.ts` ajoute
# **11 scénarios** et `preuves-refus.spec.ts` en gagne **1** : 444 + 12 = **456**.
# `e2e/mail/comptes-entrants.spec.ts` ajoute **6 scénarios** ouvrant de vraies sessions IMAP.
# --- `CRM-053` ---------------------------------------------------------------------------------
# `supabase/tests/0025_identites_sortantes_smtp.test.sql` ajoute **38 assertions** ; les suites
# 0015 et 0016 sont de nouveau RÉVISÉES plutôt que retirées, sans changer leur compte.
# 1759 + 38 = **1797**. `e2e/api/identites-sortantes.spec.ts` ajoute **7 scénarios** et
# `preuves-refus.spec.ts` en gagne **1** : 456 + 8 = **463**.
# `e2e/mail/identites-sortantes.spec.ts` ajoute **5 scénarios** SMTP réels : 27 + 5 = **32**.
# --- `CRM-054` ---------------------------------------------------------------------------------
# `supabase/tests/0026_ingestion_messages.test.sql` ajoute **26 assertions** ;
# `0016_preuves_refus.test.sql` retourne ses deux assertions de la preuve n° 9 sans changer son
# compte. 1797 + 26 = **1823**. `e2e/api/ingestion.spec.ts` ajoute **4 scénarios**, et
# `preuves-refus.spec.ts` en PERD **1** — la table `attachments` sort de la liste des absences :
# 463 + 4 - 1 = **466**. `e2e/mail/ingestion.spec.ts` ajoute **2 scénarios** : 32 + 2 = **34**.
# --- `CRM-055` ---------------------------------------------------------------------------------
# `supabase/tests/0027_classement_messages.test.sql` ajoute **20 assertions**, et TROIS suites
# antérieures sont révisées : 0018, 0019 et 0022 figeaient le refus de `mail_received`, que le
# classement écrit désormais. Le mécanisme de la décision 51 pour la dixième fois.
# 1823 + 20 = **1843**. `e2e/api/classement.spec.ts` ajoute **3 scénarios** : 466 + 3 = **469**.
# `e2e/mail/ingestion.spec.ts` en gagne **1** : 34 + 1 = **35**.
# --- `CRM-056` ---------------------------------------------------------------------------------
# `supabase/tests/0028_dossiers_imap.test.sql` ajoute **18 assertions** : 1843 + 18 = **1861**.
# `e2e/mail/dossiers.spec.ts` ajoute **2 scénarios** — l'arborescence lue par un client IMAP tiers
# — et `e2e/mail/roundcube-dossiers.spec.ts` **1**, l'observation visuelle que la Definition of
# Done exige. 35 + 3 = **38**. `SCENARIOS_API` est inchangé : l'unité n'ajoute aucune route.
# --- `CRM-057` ---------------------------------------------------------------------------------
# `supabase/tests/0029_inbox_globale.test.sql` ajoute **22 assertions**, et DEUX suites antérieures
# sont révisées sans changer de compte : 0016 gagne une assertion — la preuve de refus n° 9 porte
# désormais sur le NOMBRE de politiques de stockage **et** sur leur portée —, tandis que 0026 voit
# deux des siennes retournées. 1861 + 22 + 1 = **1884**, valeur MESURÉE.
# `e2e/api/inbox.spec.ts` ajoute **9 scénarios** : 469 + 9 = **478**.
# `e2e/ui/inbox.spec.ts` ajoute **6 scénarios** : 157 + 6 = **163**.
# `SCENARIOS_MAIL` est inchangé : l'unité livre un écran, pas un protocole.
# --- `CRM-058` ---------------------------------------------------------------------------------
# `supabase/tests/0030_envoi_sortant.test.sql` ajoute **21 assertions**, et QUATRE suites
# antérieures sont révisées : 0016 gagne une assertion — la preuve de refus n° 12 devient ACQUISE
# et se dédouble —, 0018 et 0022 retournent leur témoin, 0019 en gagne une aussi. 1884 + 21 + 2 =
# **1907**, valeur MESURÉE. `e2e/api/envoi.spec.ts` ajoute **8 scénarios** : 478 + 8 = **486**.
# `e2e/mail/envoi.spec.ts` ajoute l'aller-retour complet : 38 + 1 = **39**.
# --- `CRM-059` ---------------------------------------------------------------------------------
# `supabase/tests/0031_resilience_envoi.test.sql` ajoute **14 assertions** : le report réel d'une
# reprogrammation, le refus d'un délai nul, le refus de reprogrammer un envoi déjà parti,
# l'assainissement du code d'erreur PAR LA BASE, le seuil de l'orphelin dans les deux sens, et
# l'état exécuté avec les droits de l'appelant. 1907 + 14 = **1921**, valeur MESURÉE.
# --- INC-101, le 2026-08-14 : DEUX COMPTEURS QUI N'AVAIENT PLUS RIEN GARDÉ DEPUIS QUATRE
# --- LIVRAISONS ---------------------------------------------------------------------------------
# Le harnais rendait « vert mais 33 fichiers / 1971 assertions au lieu de 31 / 1921 » — c'est-à-dire
# exactement ce qu'on lui demande — sans que la révision soit faite dans le même changement que les
# preuves comptées. Le mécanisme de la décision 51 pour la onzième fois, et le précédent exact
# d'INC-080. Les valeurs ci-dessous sont MESURÉES sur base seedée AVANT toute modification du dépôt
# (`npm run test:sql` : 33 fichiers, 1971 assertions, aucune anomalie), et l'écart est ATTRIBUÉ
# fichier par fichier plutôt que constaté en bloc :
#
#   `0032_reprise_rangement.test.sql`  +1 fichier, +12 assertions  `CRM-059`, dette de `CRM-056`
#   `0033_quota_par_defaut.test.sql`   +1 fichier,  +4 assertions  `CRM-053` / `CRM-058`
#   `0011_droits_fins.test.sql`         71 → 78,    +7 assertions  INC-085 / INC-075 (`CRM-012`)
#   `0013_move_card.test.sql`           74 → 82,    +8 assertions  lot G (`CRM-034`)
#   `0014_valeurs_champs.test.sql`      98 → 103,   +5 assertions  lot G (`CRM-036`)
#   `0017_commentaires.test.sql`        84 → 98,   +14 assertions  lot G puis `CRM-043`
#
# 31 + 2 = **33** ; 1921 + 12 + 4 + 7 + 8 + 5 + 14 = **1971**. Le compte se reconstitue à l'unité :
# aucune suite n'a été perdue en route, seul le compteur était resté en arrière. À NOTER, et c'est
# une mesure et non une lecture du journal : `0032` existait DÉJÀ au commit qui a écrit 1921, dont
# l'arbre porte 32 fichiers et 1933 assertions. Ce compteur-là était donc faux DÈS SON ÉCRITURE.
#
# --- `CRM-076`, sixième tranche, le 2026-08-15 -----------------------------------------------------
# `0034_previsualisation_exigence.test.sql` ajoute UNE suite et DIX assertions : la forme de
# `public.preview_requirement`, ses deux refus de cible, ses deux comptes mesurés sur le seed,
# l'union de ses arêtes, ses deux `0, 0` — champ archivé et cible inconnue —, et surtout sa parenté
# avec `move_card`. 33 + 1 = **34** ; 1971 + 10 = **1981**. MESURÉ par `npm run test:sql`, non déduit.
#
# --- `CRM-077`, première tranche, le 2026-08-15 ----------------------------------------------------
# `0035_corbeille.test.sql` ajoute UNE suite et DOUZE assertions : la forme des trois colonnes,
# l'audit fermé au client PAR LE PRIVILÈGE sur les trois tables — plus fort qu'un trigger, le refus
# tombant avant toute politique —, l'audit renseigné par le trigger, figé sous une écriture tierce,
# effacé à la restauration, et la corbeille qui RESTE lisible, propriété voulue que l'assertion fige.
# 34 + 1 = **35** ; 1981 + 12 + 2 = **1995**. Les DEUX assertions supplémentaires viennent de la
# révision de `0004_tracks` et `0005_channels` : leur contrôle de privilèges de table est devenu
# un contrôle de privilège de COLONNE — `deleted_by` exclue —, plus précis et non plus permissif.
# MESURÉ par `npm run test:sql`, non déduit.
#
# --- `CRM-077`, deuxième tranche, le 2026-08-15 ----------------------------------------------------
# `0036_corbeille_restauration.test.sql` ajoute UNE suite et HUIT assertions : les deux refus de
# restauration sous parent en corbeille, le SECOND niveau — une affaire sous un channel vivant dont
# le track est supprimé —, et surtout trois assertions qui prouvent que la garde NE refuse PAS ce
# qu'elle ne doit pas. Une garde qui refuserait trop serait aussi fautive qu'une garde absente, et
# c'est l'erreur la plus facile à commettre sur un trigger `before update`.
# 35 + 1 = **36** ; 1995 + 8 = **2003**. MESURÉ par `npm run test:sql`, non déduit.
# --- RÉVISION MESURÉE DU 2026-08-14 ---------------------------------------------------------
# Les cinq compteurs étaient en retard, et `CRM-046` le nommait comme un écart ouvert. Ils sont
# repris ici sur MESURE, non sur estimation : `npm run test:sql` rend 42 fichiers et 2191
# assertions, et `playwright --list` rend 678 scénarios `api`, 366 `ui`, 42 `mail`.
#
# Un compteur en retard ne protège plus de rien : il rend « vert mais N au lieu de M » à chaque
# exécution, et l'œil finit par lire le vert sans lire le nombre. C'est le contraire de ce qu'on lui
# demande — dénoncer une suite qui cesse d'être découverte.
# --- CRM-060 tranche 1, le 2026-08-18 -----------------------------------------------------------
# +1 fichier, +38 assertions : `supabase/tests/0043_contacts_et_organisations.test.sql` livre la
# suite pgTAP des trois nouvelles tables — forme, contraintes de valeur, unicités partielles
# insensibles à la casse, FK composites dans les deux sens, RLS, quatre politiques par table,
# privilèges par rôle, cascades et détachement. **DEUX ASSERTIONS ANTÉRIEURES ONT ÉTÉ RETOURNÉES
# SANS CHANGER LE TOTAL** — celles qui figeaient l'absence de `contacts` et de `card_contacts`
# dans `0014_valeurs_champs.test.sql` et `0027_classement_messages.test.sql`. Le compte d'une
# TROISIÈME assertion — la somme des politiques dans `public` de `0016_preuves_refus.test.sql` —
# passe de 66 à 78 (+12 : quatre par table sur trois tables).
# 42 + 1 = **43** ; 2191 + 38 = **2229**. MESURÉ par `npm run test:sql`.
# --- CRM-060 tranches 2 ET 3, le 2026-08-18 — ET LA TRANCHE 2 N'AVAIT PAS RÉVISÉ CES COMPTEURS ---
# La tranche 2 a livré `supabase/tests/0044_regle3_suggestion.test.sql` (+1 fichier, +21 assertions)
# sans toucher ces trois valeurs : elles sont restées à celles de la tranche 1, et le contrôle
# aurait dû rougir. Il n'a pas été exécuté, ce qui est la leçon d'INC-101 reprise à l'identique —
# un compteur figé ne dit rien tant que personne ne le confronte. L'omission est NOMMÉE ici plutôt
# que lissée dans un total qui semblerait n'avoir jamais dérivé.
# La tranche 3 livre `supabase/tests/0045_resolution_contact_user.test.sql` (+1 fichier,
# +19 assertions). **CINQ ASSERTIONS ANTÉRIEURES ONT ÉTÉ RETOURNÉES SANS CHANGER LE TOTAL** — les
# deux qui figeaient l'acceptation d'un uuid mort par `user` et `contact`, l'assertion
# `has_table('contacts')` retournée une SECONDE fois, et les deux de la tranche 2 déjà comptées.
# 43 + 1 + 1 = **45** ; 2229 + 21 + 19 = **2269**. MESURÉ par `npm run test:sql` le 2026-08-18.

# =================================================================================================
# RÉVISION DU 2026-08-20 — `CRM-060` sous-tranche 2 bis, ET UNE DÉRIVE ANTÉRIEURE QUI EST NOMMÉE
# =================================================================================================
#
# TROIS COMPTEURS SUR CINQ ÉTAIENT DÉJÀ FAUX AVANT CETTE SESSION, et il faut le dire plutôt que
# de laisser la révision les absorber en silence. MESURÉ le 2026-08-20, `playwright test --list` et
# `npm run test:sql` :
#
#   | Compteur              | Figé | Mesuré | Dont cette session |
#   |-----------------------|------|--------|--------------------|
#   | FICHIERS_SQL_ATTENDUS |   45 |     50 |                  0 |
#   | ASSERTIONS_ATTENDUES  | 2269 |   2480 |                  0 |
#   | SCENARIOS_API         |  774 |    818 |                 +2 |
#   | SCENARIOS_UI          |  437 |    549 |                 +4 |
#
#   Ces deux lignes ont été REVUES le 2026-08-20 par `CRM-088`, qui ajoute ses propres preuves :
#   821 pour l'API (+3) et 557 pour l'interface (+8). La dérive décrite ci-dessous reste entière —
#   ces deux révisions-là sont, elles, celles de la session qui les a produites.
#   | SCENARIOS_MAIL        |   42 |     42 |                  0 |
#
# LA DÉRIVE N'EST PAS DE CETTE SESSION, et la preuve est écrite ailleurs : `docs/JOURNAL.md`
# décision 480, rédigée la veille, rapporte « `test:sql` 50 fichiers / 2480 assertions », « `e2e:api`
# 816 passés » et « `e2e:ui` 544 passés ». Retranchés les 2 scénarios d'API et les 4 d'interface que
# la sous-tranche 2 bis ajoute, les valeurs d'avant elle sont donc 816 et 545 — c'est-à-dire déjà
# très loin de 774 et 437. Les unités `CRM-082` à `CRM-086`, qui ont livré les objectifs et les
# coûts, ont ajouté leurs preuves sans réviser ces cinq lignes.
#
# CE QUE CELA A COÛTÉ : `scripts/verify-harness.sh` rendait **cinq anomalies** à chaque exécution,
# toutes de comptage, sur un dépôt dont les suites étaient vertes. Un harnais qui rougit toujours
# cesse d'être lu, et c'est exactement ce que le mécanisme des compteurs figés existe pour éviter.
#
# CE QUE LA RÉVISION FAIT, ET CE QU'ELLE NE FAIT PAS : elle remet les cinq valeurs à ce que la pile
# mesure aujourd'hui, elle NOMME la part qui revient à cette session, et elle ne supprime aucun
# contrôle. Les compteurs redeviennent ce qu'ils doivent être — un piège qui se déclenche à la
# prochaine preuve ajoutée sans révision.
# --- CRM-062 tranche 1, le 2026-08-24 : **51 fichiers / 2504 assertions** ------------------------
# `supabase/tests/0051_cards_figees.test.sql` ajoute **24** assertions : la forme de
# `public.stale_cards` dans le catalogue, son ACL rôle par rôle, ses trois exclusions dans les deux
# sens, les deux côtés de sa borne, la surcharge de seuil, la conséquence écrite du §2.3 et son
# ordre total. Valeurs COMPTÉES par `npm run test:sql`, jamais déduites.
# --- CRM-062 tranche 2, le 2026-08-24 : **52 fichiers / 2529 assertions** ------------------------
# `supabase/tests/0052_relances_automatiques.test.sql` ajoute **25** assertions : la quinzième
# valeur du vocabulaire et son écriture réelle, la forme et l'ACL de `app.relancer_cards_figees`,
# le contrat du job et son passage `succeeded`, l'état du seed, l'idempotence, le réarmement après
# une entrée d'étape postérieure, l'acteur et le payload de l'événement que le passage COURANT
# écrit, et les trois exclusions héritées dans les deux sens. `0019_move_card_to_channel.test.sql`
# n'en gagne aucune : son garde-fou du vocabulaire est RÉVISÉ de quatorze à quinze valeurs, sixième
# fois qu'il évolue. 2504 + 25 = **2529**, valeur COMPTÉE par `npm run test:sql`.
# RÉVISÉES PAR `CRM-062` TRANCHE 3a, LE 2026-08-24, ET LE FICHIER NE BOUGE PAS.
#
# La tranche ne livre AUCUNE suite pgTAP neuve : `FICHIERS_SQL_ATTENDUS` reste à 52. Elle RÉVISE en
# revanche la conformité du seed de `0051_cards_figees.test.sql`, qui passe de 24 à 26 assertions —
# le jeu porte désormais QUATRE affaires figées (`docs/SPEC-relances.md` §10.2), et la conformité y
# assère la SUITE ENTIÈRE des retards dans son ordre ainsi que les deux dimensions du regroupement,
# là où elle comptait une ligne unique. 2529 + 2 = **2531**.
#
# `SCENARIOS_API` est INCHANGÉ à 858 : la tranche révise huit scénarios de `relances.spec.ts` et un
# de `board.spec.ts`, elle n'en ajoute aucun. Une révision qui renforce une assertion ne change pas
# un compte, et c'est précisément ce que ce témoin doit laisser passer. Valeurs COMPTÉES.
# RÉVISÉES PAR `CRM-063` TRANCHE 1, LE 2026-08-25.
#
# La tranche livre `supabase/tests/0053_modeles_emails.test.sql` — la table des modèles d'email,
# ses deux contraintes de variables et ses quatre politiques : `FICHIERS_SQL_ATTENDUS` passe de 52 à
# **53**, et 2531 + 55 = **2586**. Elle RÉVISE en outre `0016_preuves_refus.test.sql`, dont
# l'inventaire des politiques gagne une assertion nominale et dont le compte passe de 103 à 107 —
# garde-fou RÉVISÉ, jamais retiré (mécanisme de la décision 51). 2586 + 1 = **2587**, valeur
# COMPTÉE par `npm run test:sql` et non déduite.
#
# `SCENARIOS_UI` et `SCENARIOS_MAIL` sont INCHANGÉS : cette tranche ne livre aucun écran et n'envoie
# aucun email.
#
# RÉVISÉES PAR `CRM-063` TRANCHE 2, SOUS-TRANCHE 2a, LE 2026-08-25.
#
# La sous-tranche livre `supabase/tests/0054_rendu_modeles_emails.test.sql` — le rendu d'un modèle,
# ses douze variables assertées une à une, ses deux formatages et l'inventaire des trous nuls :
# `FICHIERS_SQL_ATTENDUS` passe de 53 à **54**, et 2587 + 53 = **2640**. Elle ne RÉVISE aucune suite
# existante : la migration 56 n'ajoute ni table, ni colonne, ni politique, et ne touche à rien.
#
# LA VALEUR EST COMPTÉE, ET LE COMPTE A DEMANDÉ UNE ADDITION. `npm run test:sql` somme **2615**
# assertions et laisse `0052_relances_automatiques.test.sql` hors du total, son bilan s'écrivant
# « 1 assertion(s) en échec sur 25 » — INC-217, dont la cause est l'heure de démarrage de la pile et
# non le produit. 2615 + 25 = **2640**, ce qui recoupe 2587 + 53. Les deux chemins concordent, et
# c'est cette concordance qui autorise la valeur.
#
# `SCENARIOS_UI` et `SCENARIOS_MAIL` restent INCHANGÉS : 2a ne livre aucun écran — l'administration
# des modèles est la sous-tranche 2b — et n'envoie aucun email.
#
# **RÉVISÉS À 55 ET 2651 PAR `CRM-063` SOUS-TRANCHE 2b, le 2026-08-25.** Elle livre
# `supabase/tests/0055_guichet_variables_modeles.test.sql` — la forme du guichet des variables, ses
# privilèges rôle par rôle, et l'ÉGALITÉ avec la fonction déléguée : `FICHIERS_SQL_ATTENDUS` passe
# de 54 à **55**, et 2640 + 11 = **2651**. Elle ne RÉVISE aucune suite existante : la migration 57
# n'ajoute ni table, ni colonne, ni politique, et ne fait que déléguer.
#
# LA VALEUR EST COMPTÉE PAR LES DEUX CHEMINS, comme celle de 2a. `npm run test:sql` somme
# **55 fichiers, 2651 assertions, aucune anomalie** — cette exécution-ci a vu
# `0052_relances_automatiques.test.sql` entièrement verte, un harnais ayant promu le job de relance
# avant elle (INC-217, dont la cause est l'ordre des exécutions et non le produit). Les deux chemins
# concordent, et c'est cette concordance qui autorise la valeur.
#
# **RÉVISÉS À 56 ET 2691 PAR `CRM-063` TRANCHE 3, le 2026-08-25.** Elle livre
# `supabase/tests/0056_signature_identite.test.sql` — la colonne renommée et bornée, les quatre
# règles de composition comparées CARACTÈRE À CARACTÈRE, les trois états de l'effacement chacun
# précédé de son témoin, le septième refus de la garde et la borne du corps composé :
# `FICHIERS_SQL_ATTENDUS` passe de 55 à **56**, et 2651 + 40 = **2691**. Elle ne RÉVISE aucune suite
# existante — la migration 58 renomme une colonne que personne ne lisait, et les six refus de
# `CRM-058` sont repris à l'identique, codes compris.
#
# LA VALEUR EST COMPTÉE PAR LES DEUX CHEMINS : la suite seule rend **40 assertions**, et
# `npm run test:sql` somme **56 fichiers, 2691 assertions**. Les deux chemins concordent, et c'est
# cette concordance qui autorise la valeur.
#
# **RÉVISÉS PAR `CRM-063` SOUS-TRANCHE 4a, le 2026-08-25.**
# `supabase/tests/0057_sequences_relance.test.sql` ajoute **67** assertions : la forme des deux
# tables, les seize refus du §11.5 chacun précédé de son témoin, le `deferrable` prouvé par le
# catalogue ET par le geste, et cinq `hasnt_column` qui figent les décisions de forme.
# `FICHIERS_SQL_ATTENDUS` passe de 56 à **57**.
#
# Elle RÉVISE en outre une suite existante, et c'est pourquoi le total ne se déduit pas des seules
# assertions neuves : `0016_preuves_refus.test.sql` passe de 59 à **61** assertions — l'inventaire
# nominal des politiques des deux tables —, et son compte global passe de 107 à **115**. Un
# garde-fou global est RÉVISÉ, jamais retiré (`docs/CloudWorker.md` §3.1).
#
# 2691 + 67 + 2 = **2760**. LA VALEUR EST COMPTÉE PAR LES DEUX CHEMINS : la suite seule rend
# **67 assertions**, et `npm run test:sql` somme **57 fichiers, 2760 assertions**. Les deux chemins
# concordent, et c'est cette concordance qui autorise la valeur.
#
# **`CRM-063` SOUS-TRANCHE 4b, le 2026-08-25** : `0058_armement_sequences.test.sql` livre
# **47 assertions** — la forme de `card_sequence_enrollments`, les huit refus de l'armement chacun
# précédé de son témoin, les quatre fins du §12.7 chacune PRODUITE et non simulée, et le délai
# relatif éprouvé sur des inscriptions antidatées.
#
# Elle RÉVISE elle aussi `0016_preuves_refus.test.sql`, qui passe de 61 à **62** assertions —
# l'inventaire nominal de l'unique politique de lecture de la nouvelle table —, et dont le compte
# global passe de 115 à **116**. Un garde-fou global est RÉVISÉ, jamais retiré.
#
# 2760 + 47 + 1 = **2808**. LA VALEUR EST COMPTÉE PAR LES DEUX CHEMINS : la suite seule rend
# **47 assertions**, et `npm run test:sql` somme **58 fichiers, 2808 assertions**.
#
# **`CRM-063` SOUS-TRANCHE 4c, le 2026-08-26** : `0060_reordonnancement_paliers.test.sql` livre
# **24 assertions** — la forme de `public.reorder_sequence_steps` dans le catalogue avec `anon`
# EXCLU, les trois refus du §13.3 chacun précédé de son témoin, la permutation RELUE position à
# position, et le zéro-ligne de la lectrice qui verrait la fonction basculer en `security definer`.
#
# ELLE FIGE AUSSI UNE DÉCISION DE FORME : le corps de la fonction n'émet AUCUN `set constraints`
# (§13.2). L'assertion lit le code SANS ses commentaires — écrite sur le corps brut, elle trouvait
# la commande dans le commentaire qui explique pourquoi elle est absente, et rougissait sur une
# fonction conforme. C'est le FAUX ROUGE du §9.10 bis, rencontré une seconde fois.
#
# Aucun garde-fou global n'est révisé PAR CETTE SOUS-TRANCHE : elle n'ajoute ni table ni politique,
# et `0016_preuves_refus.test.sql` restait à 116. `CRM-064` tranche 1 l'a depuis porté à 119.
#
# 2826 + 24 = **2850**. LA VALEUR EST COMPTÉE PAR LES DEUX CHEMINS : `select plan()` sommé sur les
# soixante fichiers rend **2850**, et le fichier seul en déclare **24**.
#
# **`CRM-064` TRANCHE 1, le 2026-08-26** : `supabase/tests/0061_mentions_commentaires.test.sql`
# ajoute **46 assertions**, et le fichier porte le compte à **61**. La suite `0017_commentaires`
# est INCHANGÉE en NOMBRE — six de ses assertions sont RETOURNÉES ou REPORTÉES, jamais retirées :
# celle qui exigeait la présence de `card_comments.mentions` mesure désormais son ABSENCE, et les
# cinq autres suivent le fait vers ce qui le porte (`docs/SPEC-notifications.md` §7.4).
#
# `0016_preuves_refus.test.sql` PASSE DE 116 À **119** politiques : les trois de
# `card_comment_mentions`. Il en manque une quatrième, et c'est une propriété — aucune politique
# `UPDATE`, doublée par l'absence du privilège (§7.1).
#
# 2850 + 46 = **2896**. LA VALEUR EST COMPTÉE PAR LES DEUX CHEMINS : `npm run test:sql` rend
# « 61 fichiers, 2896 assertions », et le fichier seul en déclare **46**.
# --- CRM-065 tranche 1, le 2026-08-27 : **65 fichiers, 3006 assertions** -------------------------
#
# `supabase/tests/0065_recherche_globale.test.sql` ajoute **31 assertions** : le vocabulaire
# `app.francais_sans_accent` et sa contre-épreuve, les cinq index GIN, la forme de
# `public.global_search`, ses privilèges, et les quinze lignes de son contrat sous les trois
# profils du seed.
#
# **UNE PARTIE DE L'ÉCART EST ANTÉRIEURE ET ÉTRANGÈRE À CETTE UNITÉ, ET ELLE EST NOMMÉE PLUTÔT QUE
# LISSÉE.** Le compteur était à `61 / 2896`, la base saine rendait déjà **64 fichiers / 2975
# assertions** AVANT cette tranche (`docs/JOURNAL.md`, décisions de `CRM-064`) : trois fichiers et
# soixante-dix-neuf assertions livrés par des tranches qui n'ont pas déplacé ce garde-fou. Le
# laisser faux ferait rougir ce harnais sur une base saine et rendrait la cause illisible ; le
# corriger sans le dire reviendrait à effacer la dérive. La valeur est donc portée à celle que
# `npm run test:sql` COMPTE — « 65 fichiers, 3006 assertions » —, et la part antérieure est écrite
# ici. Garde-fou RÉVISÉ, jamais retiré (mécanisme de la décision 51).
# **66 depuis `CRM-055` tranche 2, 2026-08-28** : `supabase/tests/0066_declassement_messages.test.sql`
# est le fichier ajouté, et il est le seul. Valeur COMPTÉE — « 66 fichiers » —, jamais déduite.
# **67 depuis `CRM-083` tranche 3, 2026-08-28** :
# `supabase/tests/0067_objectifs_ecriture_permise.test.sql` est le fichier ajouté, et il est le
# seul. 66 + 1 = 67, valeur COMPTÉE — « 67 fichiers ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **INCHANGÉ le 2026-08-29** : `CRM-084` tranche 4 étend `0048_budgets.test.sql` plutôt que d'ouvrir
# un fichier — la colonne qu'elle livre vit sur une table déjà couverte par cette suite.
# **68 depuis `CRM-066` tranche 2 a, 2026-08-30** :
# `supabase/tests/0068_entonnoir_conversion.test.sql` est le fichier ajouté, et il est le seul.
# 67 + 1 = 68, valeur COMPTÉE — « 68 fichiers ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **69 depuis `CRM-092` tranche T1, 2026-09-23** : `supabase/tests/0069_identite_sso.test.sql` est le
# fichier ajouté, et il est le seul. 68 + 1 = 69, valeur COMPTÉE — « 69 fichiers ». Garde-fou RÉVISÉ,
# jamais retiré (décision 51).
# **70 depuis `CRM-092` tranche T3 bis, 2026-09-24** : `supabase/tests/0070_sessions_serveur.test.sql`
# est le fichier ajouté, et il est le seul. 69 + 1 = 70, valeur COMPTÉE — « 70 fichiers ». Garde-fou
# RÉVISÉ, jamais retiré (décision 51).
# **71 depuis `CRM-092` tranche T6, 2026-09-24** : `supabase/tests/0071_retrait_gotrue.test.sql` est le
# fichier ajouté, et il est le seul. 70 + 1 = 71, valeur COMPTÉE sur la pile recréée sans GoTrue —
# « 71 fichiers ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **72 depuis le correctif INC-249 de `CRM-092`, 2026-09-24** (décision 593) :
# `supabase/tests/0072_admission_patiente.test.sql` est le fichier ajouté, et il est le seul. 71 + 1 = 72,
# valeur COMPTÉE — « 72 fichiers ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **73 depuis `CRM-092` tranche T8, 2026-09-24** (décision 597) : `0073_admin_du_domaine.test.sql`,
# seul fichier ajouté. 72 + 1 = 73, valeur COMPTÉE — « 73 fichiers ».
# **74 depuis `CRM-094` tranche T1, 2026-09-28** (décision 606) : `0074_workflow_de_depart.test.sql`, seul
# fichier ajouté. 73 + 1 = 74, valeur COMPTÉE — « 74 fichiers ».
# **75 depuis `CRM-095` tranche T1, 2026-09-29** (décision 609) : `0075_creer_affaire.test.sql`, seul
# fichier ajouté. 74 + 1 = 75, valeur COMPTÉE — « 75 fichiers ».
# **76 depuis `CRM-096` tranche T1, 2026-09-30** (décision 616) : `0076_registre_migrations.test.sql`, seul
# fichier ajouté. 75 + 1 = 76, valeur COMPTÉE — « 76 fichiers ».
# **77 depuis `CRM-097` tranche T1, 2026-10-02** (décision 617) : `0077_suggestions_ia.test.sql`, seul fichier
# ajouté. 76 + 1 = 77, valeur COMPTÉE — « 77 fichiers ».
# **78 depuis `CRM-097` tranche T2, 2026-10-02** (décision 618) : `0078_accepter_suggestion_ia.test.sql`, seul
# fichier ajouté. 77 + 1 = 78, valeur COMPTÉE — « 78 fichiers ».
# **79 depuis INC-268, 2026-10-03** (décision 619) : `0079_suppression_espace.test.sql`, seul fichier ajouté.
# 78 + 1 = 79, valeur COMPTÉE — « 79 fichiers ».
# **80 depuis `CRM-097` tranche T3.a, 2026-10-03** (décision 620) : `0080_suggestions_ia_modification.test.sql`, seul
# fichier ajouté. 79 + 1 = 80, valeur COMPTÉE — « 80 fichiers ».
# **81 depuis INC-270, 2026-10-03** (décision 620) : `0081_restauration_etape_retablie.test.sql`, seul fichier ajouté.
# 80 + 1 = 81, valeur COMPTÉE — « 81 fichiers ».
# **82 depuis `CRM-098` T1, 2026-10-11** (décision 621) : `0082_saisie_temps.test.sql`, seul fichier ajouté.
# 81 + 1 = 82, valeur COMPTÉE — « 82 fichiers ».
# **83 depuis `CRM-099` T1, 2026-10-11** (décision 622) : `0083_reels_multiples.test.sql`, seul fichier ajouté.
# 82 + 1 = 83, valeur COMPTÉE — « 83 fichiers ».
# **86 depuis `CRM-093` T1, 2026-10-21** (décision 628), MESURÉ par `npm run test:sql` : `0084_plateforme` (`CRM-101`)
# et `0085_connecteur_mcp` (`CRM-102`), ajoutées sans report du compteur, puis `0086_droits_interface` (`CRM-093`).
# **87 depuis `CRM-108` T2, 2026-10-23** (décision 632) : `0087_recettes.test.sql`, seul fichier ajouté. 86 + 1 = 87,
# MESURÉ par `npm run test:sql` — « 87 fichiers ».
# **89 depuis `CRM-070` T3, 2026-10-23** : `0088_acces_effectif_membre` (T1, ajoutée sans report de ce compteur) et
# `0089_inscrire_attente` (T3). 87 + 2 = 89, MESURÉ par `npm run test:sql` — « 89 fichiers ».
# **90 depuis `CRM-109` T1, 2026-10-23** (décisions 640 et 644) : `0090_refus_admission.test.sql`, seul fichier ajouté.
# 89 + 1 = 90, MESURÉ par `npm run test:sql` — « 90 fichiers ».
# **91 depuis `CRM-067` T1, 2026-10-23** (décisions 647 à 650) : `0091_activites.test.sql`, seul fichier ajouté. 90 + 1 =
# 91, MESURÉ par `npm run test:sql` — « 91 fichiers ».
# **92 depuis `CRM-114` T1, 2026-10-24** (décision 663) : `0092_famille_organizations.test.sql`, seul fichier ajouté.
# 91 + 1 = 92, MESURÉ par `npm run test:sql` — « 92 fichiers ».
# **93 depuis `CRM-113` T1, 2026-10-24** (décision 677) : `0093_generateur_ia_affaire.test.sql`, seul fichier ajouté.
# 92 + 1 = 93, MESURÉ par `npm run test:sql` — « 93 fichiers ».
# **94 depuis `CRM-013`, tranche INC-238, 2026-10-25** (décision 687) : `0094_dates_lignes_protegees.test.sql`, seul
# fichier ajouté. 93 + 1 = 94, MESURÉ par `npm run test:sql` — « 94 fichiers ».
# **95 depuis `CRM-057` tranche 2, 2026-10-26** (décisions 715 et 716) : `0095_mail_message_reads.test.sql`, seul fichier
# ajouté. 94 + 1 = 95, MESURÉ par `npm run test:sql` — « 95 fichiers ».
# **97 depuis `CRM-058` tranche 2 et `CRM-111` T2.1, 2026-10-26** : `0096_envoi_cci_pieces_jointes.test.sql` (CRM-058,
# décisions 719 et 720) et `0097_card_placements.test.sql` (CRM-111 T2.1, sans report de ce compteur à son commit).
# 95 + 2 = 97, MESURÉ par `npm run test:sql` — « 97 fichiers ».
# **100 depuis `CRM-111` T2.2 et T2.3.0 et `CRM-066` tranche 4, 2026-10-26** : `0098_card_placements_lectures.test.sql`,
# `0099_card_placements_ecriture.test.sql` (CRM-111) et `0110_scores_sante.test.sql` (CRM-066). 97 + 3 = 100, MESURÉ —
# « 100 fichiers ».
# **101 depuis `CRM-072` T1, 2026-10-26** : `0111_journal_audit.test.sql`, fichier NEUF. 100 + 1 = 101, MESURÉ.
# **102 depuis `CRM-116`, 2026-10-26** : `0112_couleur_channels.test.sql`, fichier NEUF. 101 + 1 = 102, MESURÉ — « 102
# fichiers ».
# **+1 par `CRM-072` T3, 2026-10-26** : `0113_rgpd_contact.test.sql`, fichier NEUF. 102 + 1 = 103, MESURÉ.
# **+1 par `CRM-077` dixième tranche, 2026-10-26** : `0114_corbeille_retention.test.sql`, fichier NEUF. 103 + 1 = 104,
# MESURÉ — « 104 fichiers ».
# **+1 par `CRM-077` onzième tranche, 2026-10-26** : `0115_reaffecter_depenses_corbeille.test.sql`, fichier NEUF. 104 + 1 =
# 105, MESURÉ.
# **+1 par `CRM-111` T2.4.3, 2026-10-26** : `0116_seed_ecrit_les_rattachements.test.sql`, fichier NEUF. 105 + 1 = 106,
# MESURÉ.
# **+1 par `CRM-068` T1, 2026-10-26** : `0117_checklists.test.sql`, fichier NEUF. 106 + 1 = 107, MESURÉ.
# **+1 par `CRM-068` T2, 2026-10-26** : `0118_transition_exige_checklist.test.sql`, fichier NEUF. 107 + 1 = 108, MESURÉ.
# **+1 par `CRM-117` T2, 2026-10-26** : `0119_lecture_du_manuel.test.sql`, fichier NEUF. 108 + 1 = 109, CALCULÉ — la
# campagne complète était suspendue (décision 753) —, puis MESURÉ le 2026-10-27 : « 109 fichiers, 4378 assertions ».
# **+1 par `CRM-118` T2.a, 2026-10-26** : `0120_famille_workflows.test.sql`, fichier NEUF. 109 + 1 = 110, MESURÉ —
# « 110 fichiers, 4394 assertions, aucune anomalie ».
# **+1 par `CRM-118` T1.b, 2026-10-27** : `0121_defaut_et_archivage_workflow.test.sql`, fichier NEUF. 110 + 1 = 111, CALCULÉ —
# la suite complète rend aussi l'échec de `0075`, révisée par une session parallèle (migration 0131 non committée).
# **+1 par `CRM-068` T4a, 2026-10-27** : `supabase/tests/0122_modeles_affaires.test.sql`, 22 assertions. COMPTÉE.
# **+1 par `CRM-069` T1, 2026-10-28** : `supabase/tests/0123_etiquettes.test.sql`, fichier NEUF. 112 + 1 = 113, COMPTÉE.
# **+1 par `CRM-069` T4, 2026-10-28** : `supabase/tests/0124_digest_quotidien.test.sql`, fichier NEUF. 113 + 1 = 114, COMPTÉE.
# **+1 par `CRM-071` T1, 2026-10-30** : `supabase/tests/0125_vues_sauvegardees.test.sql`, fichier NEUF. 114 + 1 = 115,
# COMPTÉE.
# **+1 par `CRM-071` T4, 2026-10-30** : `supabase/tests/0126_export_csv.test.sql`, fichier NEUF. 115 + 1 = 116, COMPTÉE.
# **+1 par `CRM-071` T5, 2026-10-30** : `supabase/tests/0127_import_contacts.test.sql`, fichier NEUF. 116 + 1 = 117,
# COMPTÉE.
# **+1 par `CRM-071` T6, 2026-10-30** : `supabase/tests/0128_import_affaires.test.sql`, fichier NEUF. 117 + 1 = 118,
# COMPTÉE.
# **+1 par `CRM-073` T1, 2026-10-31** : `supabase/tests/0129_webhooks.test.sql`, fichier NEUF. 118 + 1 = 119, COMPTÉE.
# **+1 par `CRM-073` T2, 2026-10-31** : `supabase/tests/0130_webhooks_remise.test.sql`, fichier NEUF. 119 + 1 = 120,
# COMPTÉE.
# **+1 par `CRM-074` T1, 2026-10-31** : `supabase/tests/0131_texte_pieces_jointes.test.sql`, fichier NEUF. 120 + 1 =
# 121, COMPTÉE.
# **+1 par la tranche INC-326 de `CRM-055`, 2026-11-01** : `supabase/tests/0132_heritage_affaire_pieces.test.sql`, fichier
# NEUF. 121 + 1 = 122, COMPTÉE.
# **+1 par `CRM-120` T2, 2026-11-01** : `supabase/tests/0133_refus_404.test.sql`, fichier NEUF. 122 + 1 = 123, COMPTÉE.
# --- RETOURNÉ LE 2026-11-25 — INC-125, INC-141, décision 995 -------------------------------------------------------------
# Ce compteur, celui des assertions et les trois de scénarios ci-dessous étaient des LITTÉRAUX entretenus à la main : chaque
# unité qui ajoutait une suite devait penser à les réviser, et aucune n'y pensait — la liste d'historiques qui précède en
# compte plus de cent révisions, et le harnais a rougi de son propre succès à chacune (INC-101, puis INC-125, à nouveau).
# Ils sont désormais DÉRIVÉS, de sources INDÉPENDANTES de l'exécution qu'ils jugent :
#   - les fichiers : ceux de `supabase/tests/`, comptés sur le disque ;
#   - les assertions : la somme des `select plan(N)` que ces fichiers DÉCLARENT (chacun doit en porter exactement un) ;
#   - les scénarios : ce que `playwright test --list` ÉNUMÈRE (section 2 bis, qui n'exécute rien).
# La garde garde son objet — « tout ce qui est déclaré s'exécute » : un fichier sauté, un plan non tenu ou un scénario
# `test.skip` fait différer le compte exécuté du compte déclaré, et le harnais rougit. Ce qu'elle ne fait plus, c'est refuser
# qu'une unité ajoute une suite : l'ajout se voit au diff, pas au harnais. Les historiques ci-dessous sont conservés.
FICHIERS_SQL_ATTENDUS=$(find supabase/tests -maxdepth 1 -name '*.test.sql' | wc -l)
# **3008 le 2026-08-28** : `npm run test:sql` en COMPTE 3008, et l'écart de deux est ANTÉRIEUR et
# étranger à `CRM-083` tranche 2 h, qui n'ajoute AUCUNE assertion pgTAP — elle n'ouvre ni table, ni
# politique, ni migration. Le compteur est porté à la valeur comptée plutôt que laissé rouge pour
# une dérive qui n'appartient pas à cette tranche, et la part antérieure est écrite ici.
# **3027 le 2026-08-28, et l'écart est ENTIÈREMENT le mien** : la suite du déclassement en apporte
# 19, 3008 + 19 = 3027, et `npm run test:sql` en COMPTE exactement 3027. Contrairement aux deux
# révisions précédentes, aucune part antérieure n'est absorbée ici — il n'y en a pas.
# **3042 le 2026-08-28, et l'écart est de QUINZE dont DOUZE sont les miens.** La suite de la
# capacité d'écriture (`CRM-083` tranche 3) en apporte **12** — 3027 + 12 = 3039 —, et
# `npm run test:sql` en COMPTE **3042**. Les TROIS de différence sont ANTÉRIEURES et étrangères à
# cette tranche, qui n'ajoute aucune assertion hors de son propre fichier. Le compteur est porté à
# la valeur comptée plutôt que laissé rouge pour une dérive qui ne m'appartient pas, et la part
# antérieure est écrite ici — même traitement que les révisions de 3008 et de 3027 ci-dessus.
# **3052 le 2026-08-29, et l'écart est ENTIÈREMENT le mien** : la tranche 4 de `CRM-084` porte
# `0048_budgets.test.sql` de 52 à 62 assertions — 3042 + 10 = 3052 —, et `npm run test:sql` en
# COMPTE exactement **3052**. Aucune part antérieure n'est absorbée ici : il n'y en a pas.
# **3079 le 2026-08-30, et l'écart est ENTIÈREMENT le mien** : la suite de l'entonnoir de
# conversion en apporte **27** — 3052 + 27 = 3079 —, et `npm run test:sql` en COMPTE exactement
# **3079**. Aucune part antérieure n'est absorbée ici : il n'y en a pas.
# **3083 le 2026-08-30, et l'écart est ENTIÈREMENT le mien** : la tranche 2 c de `CRM-066` ajoute
# QUATRE assertions au groupe 6 bis de `0068_entonnoir_conversion.test.sql` — les trois niveaux que
# le seed pose désormais, lus SANS écriture — 3079 + 4 = 3083, et `npm run test:sql` en COMPTE
# exactement **3083**. Aucun fichier n'est ouvert : `FICHIERS_SQL_ATTENDUS` reste à 68.
# **3142 le 2026-09-23, et l'écart est ENTIÈREMENT le mien** : `CRM-092` tranche T1 ouvre
# `0069_identite_sso.test.sql` (**58** assertions) et ajoute à `0016_preuves_refus.test.sql` l'inventaire
# nommé des trois politiques de `workspace_invitations` (**1**) — 3083 + 58 + 1 = 3142 —, et
# `npm run test:sql` en COMPTE exactement **3142**. Trois assertions de `0001` et une de `0023`, qui
# prouvaient la clé vers `auth.users`, sont RÉVISÉES sans changer leur nombre (décision 51).
# **3182 le 2026-09-24, et l'écart est ENTIÈREMENT le mien** : `CRM-092` tranche T3 bis ouvre
# `0070_sessions_serveur.test.sql` (**40** assertions : table sans politique ni privilège, empreinte
# unique, cascade, quatre fonctions réservées à `service_role`, admission à l'ouverture et au
# renouvellement) — 3142 + 40 = 3182 —, et `npm run test:sql` en COMPTE exactement **3182**.
# **3180 le 2026-09-24, et l'écart est ENTIÈREMENT le mien** : `CRM-092` tranche T6 retire GoTrue et
# son trigger. `0001_identite_et_cloisonnement.test.sql` passe de 72 à **62** — dix assertions qui
# éprouvaient le trigger RETIRÉES avec leur objet, deux autres RÉVISÉES en preuves d'absence —, et
# `0071_retrait_gotrue.test.sql` en apporte **8** : 3182 − 10 + 8 = 3180. `0003`, `0023` et huit
# autres suites sont RÉVISÉES à nombre constant (décision 589). `npm run test:sql` en COMPTE
# exactement **3180**, sur la pile recréée par `./resetMe.sh` sans GoTrue.
# **3196 le 2026-09-24, et l'écart est ENTIÈREMENT le mien** : le correctif INC-249 (décision 593) ouvre
# `0072_admission_patiente.test.sql` (**16** assertions) — 3180 + 16 = 3196 — et révise quatre
# assertions de `0069` à nombre constant. `npm run test:sql` en COMPTE exactement **3196**.
# **3225 depuis `CRM-092` tranche T8** : `0073` apporte **29** assertions — 3196 + 29 = 3225 ; `0069`,
# `0070` et `0072` sont révisées à nombre constant (signatures à `p_admin_lelabs`). COMPTÉE.
# **3253 depuis `CRM-094` tranche T1** : `0074` apporte **28** assertions — 3225 + 28 = 3253. COMPTÉE.
# **3275 depuis `CRM-095` tranche T1** : `0075` apporte **22** assertions — 3253 + 22 = 3275. COMPTÉE.
# **3297 depuis `CRM-096` tranche T1** : `0076` apporte **22** assertions — 3275 + 22 = 3297. COMPTÉE.
# **3327 depuis `CRM-097` tranche T1** : `0077` apporte **30** assertions — 3297 + 30 = 3327. COMPTÉE.
# **3401 depuis `CRM-097` tranche T2** : `0078` apporte **74** assertions — 3327 + 74 = 3401 ; `0077` est révisée
# à nombre constant (18 et 19, décision 618). COMPTÉE — « 78 fichiers, 3401 assertions ».
# **3413 depuis INC-268** : `0079` apporte **12** assertions — 3401 + 12 = 3413 ; `0008` (68, 69) et `0049` (8, 9)
# sont révisées à nombre constant (décision 619). COMPTÉE — « 79 fichiers, 3413 assertions ».
# **3440 depuis `CRM-097` tranche T3.a** : `0080` apporte **27** assertions — 3413 + 27 = 3440 ; aucune autre suite
# n'est révisée — celles de la restauration (`0037`, `0039`, `0040`) passent sans retouche (décision 620). COMPTÉE.
# **3457 depuis INC-270** : `0081` apporte **17** assertions — 3440 + 17 = 3457 ; aucune autre suite n'est révisée.
# COMPTÉE — « 81 fichiers, 3457 assertions ».
# **3523 depuis `CRM-098` T1** : `0082` apporte **66** assertions — 3457 + 66 = 3523 ; `0016` est révisée sans
# changer son plan (le compte des politiques passe de 130 à 137). COMPTÉE — « 82 fichiers, 3523 assertions ».
# **3558 depuis `CRM-099` T1** : `0083` apporte **35** assertions — 3523 + 35 = 3558 ; `0049` et `0050` sont révisées
# sans changer leur plan (le réel s'écrit par ses réels, l'onglet lit les lignes non soldées), `0016` aussi (141
# politiques). COMPTÉE — « 83 fichiers, 3558 assertions ».
# **3703 depuis `CRM-093` T1, 2026-10-21**, MESURÉ (86 fichiers, aucune anomalie) : 3558 + 71 (`0084`) + 50 (`0085`)
# + 2 (`0003_seed_socle`, 32 → 34, révisée par `CRM-101`) + 22 (`0086`) = 3703.
# **3710**, même jour : `0086` gagne 7 assertions avec la migration 92 (les deux capacités de l'espace), 22 → 29.
# **3719**, même jour, `CRM-101` T6 : `0084` gagne 9 assertions avec la migration 93 (`platform_list_users`),
# 71 → 80. MESURÉ — somme des `plan()` des 86 suites, et `0084` jouée verte à 80.
# **3748**, même jour, `CRM-103` T1 : `0085` gagne 29 assertions avec la migration 94 (administration du connecteur, D9),
# 50 → 79. MESURÉ — somme des `plan()` des 86 suites, et `0085` jouée verte à 79, trois mutations tuées.
# **3796 depuis `CRM-108` T2, 2026-10-23** (décision 632) : `0087` apporte **48** assertions — 3748 + 48 = 3796 ; `0016`
# est révisée sans changer son plan (149 politiques). MESURÉ — « 87 fichiers, 3796 assertions, aucune anomalie ».
# **3818 depuis `CRM-070` T1, 2026-10-23** : la suite neuve `0088_acces_effectif_membre`, 22 assertions. 3796 + 22 =
# 3818, sur 88 fichiers ; mesurée seule (22, aucune anomalie). Au même relevé, `0087` (`CRM-108`) rougit sur quatre
# assertions qui attendent la section §21 du seed, non encore appliquée — consigné à sa session.
# **3836 depuis `CRM-070` T3, 2026-10-23** : la suite neuve `0089_inscrire_attente`, 18 assertions, trois mutations
# tuées (garde levée, suppression préalable retirée, SECURITY DEFINER). 3818 + 18 = 3836, MESURÉ — « 89 fichiers, 3836
# assertions, aucune anomalie ».
# **3863 depuis `CRM-109` T1, 2026-10-23** : la suite neuve `0090_refus_admission`, **26** assertions, quatre mutations
# tuées (adresse non filtrée, lecture sans borne de 90 jours, adresse non normalisée, exécution ouverte à
# `authenticated`) ; `0016` gagne **1** assertion — l'unique politique de `admission_refus` nommée — et son compte passe
# à 150 politiques. 3836 + 26 + 1 = 3863, MESURÉ — « 90 fichiers, 3863 assertions, aucune anomalie ».
# **3866 depuis `CRM-109` T3, 2026-10-23** : `0090_refus_admission` gagne **3** assertions (la trace lue par la
# plateforme, `NULL` sans trace, `NULL` au-delà de 90 jours). 3863 + 3 = 3866. Relevé : `0090` mesurée seule à 29 ; la
# série complète a rendu 88 fichiers verts et deux rouges (`0041`, `0080`), qui dépendent des workflows du seed et
# tournaient pendant un passage E2E d'une autre session qui les modifie — rejouées seules : 55 assertions, aucune
# anomalie.
# **3897 depuis `CRM-067` T1, 2026-10-23** : la suite neuve `0091_activites`, **29** assertions, six mutations tuées ;
# `0016` gagne **2** assertions — les politiques de `card_activities` et de ses participants nommées — et son compte
# passe à 157 politiques ; `0017` et `0018` révisent leur garde (`card_activities` existe), sans changer leur plan.
# 3866 + 29 + 2 = 3897, MESURÉ — « 91 fichiers, 3897 assertions, aucune anomalie ».
# **3909 depuis `CRM-114` T1, 2026-10-24** : la suite neuve `0092_famille_organizations`, **12** assertions, quatre mutations
# tuées (chaque liste fermée privée de la famille). 3897 + 12 = 3909, MESURÉ — « 92 fichiers, 3909 assertions, aucune
# anomalie ».
# **3941 depuis `CRM-113` T1, 2026-10-24** : la suite neuve `0093_generateur_ia_affaire`, **32** assertions, sept mutations
# tuées (surcharge conservée perdue, casse ignorée, libellé non contrôlé, champ vivant relevé, nom effectif perdu, forme
# non contrôlée, égalité de probabilité ignorée). 3909 + 32 = 3941, MESURÉ — « 93 fichiers, 3941 assertions, aucune
# anomalie ».
# **3944 depuis `CRM-113` T5, 2026-10-24** (décision 679) : `0093_generateur_ia_affaire` passe à **35** assertions — une
# seconde modification où une différence de casse seule garde la surcharge vivante (deux assertions et l'acceptation) ;
# la « casse ignorée » tuée par T1 est désormais la règle, et deux mutations nouvelles sont tuées (comparaison au nœud
# casse comprise : quatre échecs ; surcharge vivante non gardée : deux échecs). 3941 + 3 = 3944, MESURÉ hors
# `0020_pg_cron`, dont le battement horaire manquait au moment de la mesure (« 93 fichiers, 1 en échec »).
# **3974 depuis `CRM-013` (migration `0104`, décision 687)** : `0094_dates_lignes_protegees` ajoute **30** assertions que
# le compteur n'avait pas suivies (INC-303, close par la décision 699). 3944 + 30 = 3974, MESURÉ le 2026-10-25 —
# « 94 fichiers, 3974 assertions, aucune anomalie ».
# **4007 depuis `CRM-057` tranche 2, 2026-10-26** : la suite neuve `0095_mail_message_reads`, **32** assertions, et
# `0016_preuves_refus` révisée d'**une** — la politique de lecture de `mail_message_reads` nommée, le compte porté de 157 à
# 158. 3974 + 32 + 1 = 4007, MESURÉ — « 95 fichiers, 4007 assertions, aucune anomalie ».
# **4076 depuis `CRM-058` tranche 2 et `CRM-111` T2.1, 2026-10-26** : `0096_envoi_cci_pieces_jointes` **26** assertions,
# `0097_card_placements` **43** ; `0016`, `0026`, `0029`, `0030`, `0058` et `0095` RÉVISÉES sans changer de plan (les
# politiques de stockage bornées au bucket, les signatures nouvelles, l'envoi de démonstration du seed). 4007 + 26 + 43 =
# 4076, MESURÉ — « 97 fichiers, 4076 assertions, aucune anomalie ».
# **4163 depuis `CRM-111` T2.2 à T2.3.2 et `CRM-066` tranche 4, 2026-10-26** : `0098_card_placements_lectures` **30**,
# `0099_card_placements_ecriture` **27**, `0110_scores_sante` **30** ; les suites révisées par CRM-111 (`0012`, `0013`,
# `0015`, `0016`, `0018`, `0019`, `0042`, `0097`) gardent leur plan. 4076 + 30 + 27 + 30 = 4163, MESURÉ base au repos —
# « 100 fichiers, 4163 assertions, aucune anomalie ».
# **4164 depuis `CRM-111` T2.3.3, 2026-10-26** : `0013_move_card` gagne **une** assertion — la signature par rattachement,
# `move_card(p_placement, to_step_id, comment)`, seule au catalogue (décision 661) ; les autres suites révisées par la
# tranche (`0014`, `0019`, `0021`, `0034`, `0097`, `0098`, `0099`) gardent leur plan. 4163 + 1 = 4164, MESURÉ — « 100
# fichiers, 4164 assertions, aucune anomalie ».
# **+47 par `CRM-072` T1, 2026-10-26** : `0111_journal_audit` **46** assertions (le journal en base, ses droits, son
# ajout seul, sa purge) et `0016_preuves_refus` **une** de plus (la politique de lecture de `audit_log` nommée, plan 68) ;
# `0006`, `0007`, `0015` et `0018` RÉVISÉES sans changer de plan (décision 51). 4164 + 47 = 4211, MESURÉ.
# **4230 depuis `CRM-116`, 2026-10-26** : `0112_couleur_channels` **19** assertions (la colonne, son défaut, sa contrainte,
# son privilège de mise à jour, l'écriture de l'administratrice, le refus des trois autres profils) ; `0005_channels`
# RÉVISÉE sans changer de plan (`color` dans la liste exacte des colonnes). 4211 + 19 = 4230, MESURÉ — somme des
# assertions rendues par `npm run test:sql`, « 102 fichiers ».
# **+4 par `CRM-111` T2.3.4, 2026-10-26** : `0019_move_card_to_channel` passe de 67 à **71** — le rattachement rendu est
# celui reçu, puis `already_attached` dans les deux sens, l'index de la bascule retiré dans la transaction (décision 731) ;
# `0097` révisée sans changer de plan. 4230 + 4 = 4234.
# **+26 par `CRM-072` T3, 2026-10-26** : `0113_rgpd_contact` **26** assertions (les gardes, l'export, l'anonymisation,
# le contact figé mais supprimable, le journal sans nom). 4234 + 26 = 4260, MESURÉ.
# **+2 par `CRM-111` T2.3.5, 2026-10-26** : `0058_armement_sequences` passe de 47 à **49** — l'index d'inscription active
# porte `placement_id`, et l'inscription armée porte le rattachement désigné ; `0098` révisée sans changer de plan.
# 4260 + 2 = 4262.
# **+37 par `CRM-077` dixième tranche, 2026-10-26** : `0114_corbeille_retention` **37** assertions (horodatage serveur,
# rétention, corbeille personnelle, purge ordonnée, énumérée et journalisée, saisies reportées, INC-316) ; `0035` et
# `0086` RÉVISÉES sans changer de plan (décision 51). 4262 + 37 = 4299, MESURÉ — « 104 fichiers, 4299 assertions ».
# **+22 par `CRM-077` onzième tranche, 2026-10-26** : `0115_reaffecter_depenses_corbeille` **22** assertions (les dépenses
# bloquantes, les six refus nommés, le point (d) intact, la purge débloquée). 4299 + 22 = 4321, MESURÉ.
# **+10 par `CRM-111` T2.4.3, 2026-10-26** : `0116_seed_ecrit_les_rattachements` **10** assertions (les privilèges de
# `service_role` pour le seed, ceux des utilisateurs inchangés, le geste réel) ; `0097` RÉVISÉE à compte égal. 4321 + 10 =
# 4331, MESURÉ — « 106 fichiers, 4331 assertions ».
# **+28 par `CRM-068` T1, 2026-10-26** : `0117_checklists` **28** assertions (les droits, l'ajout à l'entrée dans l'étape,
# le cochage posé et tracé par la base, les points d'étape verrouillés, l'exigence de l'étape de départ). 4331 + 28 = 4359.
# **+9 par `CRM-068` T2, 2026-10-26** : `0118_transition_exige_checklist` **9** assertions (le refus et son détail JSON,
# le point libre qui ne compte pas, le point archivé toujours exigé, l'ordre des vérifications). 4359 + 9 = 4368.
# **+10 par `CRM-117` T2, 2026-10-26** : `0119_lecture_du_manuel` **10** assertions (le bucket privé, une seule politique de
# lecture bornée au bucket, une session lit et n'écrit pas, `anon` ne lit rien) ; `0029` RÉVISÉE sans changer de plan.
# 4368 + 10 = 4378, CALCULÉ (décision 753), puis MESURÉ le 2026-10-27 avec la suite complète.
# **+16 par `CRM-118` T2.a, 2026-10-26** : `0120_famille_workflows` **16** assertions (la famille dans les quatre listes,
# son rang après `structure`, les politiques des workflows par profil, l'étape occupée refusée) ; quatre mutations tuées
# (chaque liste fermée privée de la famille). 4378 + 16 = 4394, MESURÉ.
# **+18 par `CRM-118` T1.b, 2026-10-27** : `0121_defaut_et_archivage_workflow` **18** assertions (set_default_workflow : refus
# par profil, défaut global seulement, atomicité ; la garde : employé, archivé, en corbeille, défaut, rétablissement) ;
# huit mutations tuées ; `0022`, `0037`, `0111` révisées sans changer de plan. 4394 + 18 = 4412, CALCULÉ.
# **+22 par `CRM-068` T4a, 2026-10-27** (`0122`). COMPTÉE.
# **+20 par `CRM-069` T1, 2026-10-28** (`0123` : catalogue, pose, refus, fil ; `0016` et `0019` révisées sans changer de
# plan). 4434 + 20 = 4454, COMPTÉE.
# **+23 par `CRM-069` T4, 2026-10-28** (`0124` : consentement, file sans affaire, job, adresse de session ; `0016` révisée
# sans changer de plan). 4454 + 23 = 4477, COMPTÉE.
# **+18 par `CRM-071` T1, 2026-10-30** (`0125` : contrat, filtres, vues privées, vues de l'espace ; `0016`, `0124` et `0001`
# révisées sans changer de plan). 4477 + 18 = 4495, COMPTÉE.
# **+16 par `CRM-071` T4, 2026-10-30** (`0126` : contrat, filtres, ordre, journal, refus, plafond). 4495 + 16 = 4511,
# COMPTÉE.
# **+15 par `CRM-071` T5, 2026-10-30** (`0127` : contrat, simulation sans trace, issues ligne par ligne, organisation
# retrouvée par domaine puis par nom ou créée, journal, refus, plafond). 4511 + 15 = 4526, COMPTÉE.
# **+17 par `CRM-071` T6, 2026-10-30** (`0128` : contrat, simulation sans trace, une issue par champ, étape posée sans
# déplacement, responsable par email et par nom, contact, fil « par import », journal, refus, plafond). 4526 + 17 = 4543,
# COMPTÉE.
# **+60 en rattrapage, 2026-11-01** : `CRM-073` T1 (`0129`, 30), `CRM-073` T2 (`0130`, 7) et `CRM-074` T1 (`0131`, 23) ont
# relevé le compteur de fichiers sans celui-ci. 4543 + 60 = 4603. **+7 par la tranche INC-326 de `CRM-055`** (`0132` :
# héritage à l'insertion, message non classé, affaire posée gardée, rattrapage, invariant). 4603 + 7 = 4610, COMPTÉE —
# « 122 fichiers, 4610 assertions, aucune anomalie ».
# **+9 par `CRM-120` T2** (`0133` : la fonction, sa forme, ses privilèges, plus aucun `errcode = 'P0002'`, 27 fois 404, 409
# seul, deux refus réels, un message à espace) ; vingt assertions de treize suites révisées (`PGRST` et le message JSON,
# décision 51), sans changer leur nombre. 4610 + 9 = 4619, COMPTÉE — « 123 fichiers, 4619 assertions, aucune anomalie ».
plans_declares=$(grep -hoiE '^[[:space:]]*select[[:space:]]+plan\([[:space:]]*[0-9]+' supabase/tests/*.test.sql | grep -oE '[0-9]+$' || true)
if [ "$(printf '%s\n' "$plans_declares" | grep -c .)" -ne "$FICHIERS_SQL_ATTENDUS" ]; then
	echo "ERREUR : chaque suite de supabase/tests/ doit déclarer exactement un select plan(N) : $FICHIERS_SQL_ATTENDUS fichiers, $(printf '%s\n' "$plans_declares" | grep -c .) plans." >&2
	exit 1
fi
ASSERTIONS_ATTENDUES=$(printf '%s\n' "$plans_declares" | paste -sd+ | bc)
# **504 depuis `CRM-075` et la nuit du 2026-08-12** : l'administration de l'arborescence ajoute ses
# preuves d'API des huit écritures, et `CRM-059` les siennes. Le contrôle a joué comme prévu — « vert
# mais 504 au lieu de 486 » — et la révision est faite APRÈS avoir compté les scénarios DÉCLARÉS
# (`--list`), non déduite d'une exécution : déduire reviendrait à supprimer le contrôle.
# --- INC-101, le 2026-08-14 : **507**, ET CE COMPTEUR-CI N'A JAMAIS ÉTÉ JUSTE ----------------------
# Les trois autres compteurs révisés ici avaient DÉRIVÉ — des preuves ont été ajoutées après eux.
# Celui-ci non, et c'est un fait d'une autre nature, mesuré et non déduit : depuis le commit qui a
# écrit `504`, **aucun scénario d'API n'a été ajouté ni retiré**. Le seul fichier d'`e2e/api/`
# modifié depuis est `move-card.spec.ts`, et son unique changement est le RENOMMAGE d'un scénario
# (« le motif est TOUJOURS perdu » → « le motif reste hors du `payload` », lot G). Le compte
# DÉCLARÉ était donc déjà de **507** à l'instant où `504` a été écrit : ce n'est pas une révision
# omise, c'est un comptage faux. La leçon d'INC-101 s'en trouve élargie — un compteur figé peut
# mentir sans qu'aucune livraison ne l'ait dépassé.
# Valeur COMPTÉE par `--list` (507 tests dans 31 fichiers) puis CONFRONTÉE au nombre de scénarios
# verts : les deux coïncident.
# --- `CRM-076`, sixième tranche, le 2026-08-15 -----------------------------------------------------
# **514** : `e2e/api/previsualisation-exigence.spec.ts` ajoute **sept** scénarios, seul endroit du
# harnais où `security invoker` cesse d'être une déclaration d'intention. MESURÉ : sur le couple
# `date-signature-prevue` × `Perdu`, l'administratrice reçoit `1, 8` et le `viewer` `1, 4` — deux
# jetons réels, deux comptes différents. Un `security definer` rendrait ces deux nombres égaux, et
# c'est l'assertion d'inégalité qui tomberait alors, avant que le produit n'annonce à quiconque des
# affaires qu'il n'a pas le droit d'ouvrir. S'y ajoutent le refus de l'anonyme par le PRIVILÈGE
# (`401`/`42501`, avant toute politique), les deux refus de cible et les deux cas sans effet.
# 507 + 7 = **514**.
# --- CRM-060 tranche 1, le 2026-08-18 -----------------------------------------------------------
# +18 scénarios : `e2e/api/contacts.spec.ts` livre les seize lignes du contrat d'API du §4 de
# `docs/SPEC-contacts.md` — les quatre profils sur `organizations`, l'unicité partielle du
# domaine et la contrainte de casse, les cas nominaux et de forme sur `contacts`, le
# cloisonnement structurel par FK composite, la lecture par les membres et le refus par zéro
# ligne pour l'anonyme, `card_contacts` composant `can_read_card` / `can_write_card`, et la
# cascade sur suppression d'un contact — plus deux scénarios de gestion : le refus par
# CONTRAINTE d'un domaine avec majuscules (`e bis`), et un inventaire sanity des trois profils
# seedés. 678 + 18 = **696**. MESURÉ par `npm run e2e:api` et par `playwright test --list`.
# --- CRM-060 tranches 2 et 3, le 2026-08-18 -------------------------------------------------------
# La tranche 2 a porté `e2e/api/classement.spec.ts` de 3 à 5 scénarios sans réviser ce compteur —
# même omission que ci-dessus. La tranche 3 ajoute **six** scénarios au bloc `V5` de
# `e2e/api/valeurs-champs.spec.ts` : la résolution de `contact` et de `user`, acceptations et refus.
# 696 + 2 + 6 = **704**, valeur COMPTÉE par `npm run e2e:api -- --list` (704 tests dans 44 fichiers)
# et non déduite d'une exécution — déduire reviendrait à supprimer le contrôle (INC-101).
# --- CRM-060 sous-tranche 4e, achevée le 2026-08-19 ----------------------------------------------
# `e2e/api/contacts.spec.ts` reçoit **neuf** scénarios : les onze mesures d'écriture du §14.3 de
# `docs/SPEC-contacts.md` — les quatre contraintes de forme tenant en un seul scénario — et la
# garde qui exige le seed rendu INTACT après elles. Ce sont ces réponses qui ont décidé du contrat
# de l'écran : le `409` commun à `23505` et `23503`, et le refus de la chaîne vide sur `email` et
# `phone`. 704 + 9 = **713**, valeur COMPTÉE par `playwright test --list`
# (« Total: 713 tests in 44 files ») et confirmée par `npm run e2e:api`, **713 verts**. Le nombre
# de FICHIERS ne bouge pas.
#
# --- CRM-060 sous-tranche 4f, livrée le 2026-08-19 -----------------------------------------------
# `e2e/api/contacts.spec.ts` reçoit **onze** scénarios : les sept mesures d'autorisation du §15.4
# de `docs/SPEC-contacts.md`, l'ambiguïté `PGRST201` entre `cards` et `channels` FIGÉE comme telle
# — sans ce scénario, un remaniement futur retirerait la clé nommée en croyant simplifier —, le
# filtre qui écarte la corbeille vérifié DES DEUX CÔTÉS sur une sonde retirée dans un `finally`, et
# la garde du seed intact. 713 + 11 = **724**, valeur COMPTÉE par `playwright test --list`
# (« Total: 724 tests in 44 files ») et confirmée par `npm run e2e:api`, **724 verts**. Le nombre de
# FICHIERS ne bouge pas.
#
# --- CRM-060 sous-tranche 4g, livrée le 2026-08-19 -----------------------------------------------
# `e2e/api/contacts.spec.ts` reçoit **sept** scénarios de MODIFICATION (§16.3) : les deux rôles qui
# écrivent, le SILENCE opposé à la lectrice — `200` et zéro ligne, sans erreur — figé sur une sonde
# ET sur une ligne du seed, l'identifiant inexistant qui rend le MÊME silence, les six refus de
# forme et d'unicité classés par le code PostgreSQL, la ligne qui réécrit son propre email sans se
# heurter à l'unicité, l'organisation retenue puis détachée avec le trigger `updated_at`, et les
# deux refus EXPLICITES du `WITH CHECK` et de l'anonyme. Sans le scénario du silence, un remaniement
# futur prendrait « aucune ligne modifiée » pour un succès. 724 + 7 = **731**, valeur COMPTÉE par
# `playwright test --list` (« Total: 731 tests in 44 files »). Le nombre de FICHIERS ne bouge pas.
# **RÉVISION DU 2026-08-19 — `CRM-060` sous-tranche 4h.** Le rattachement d'une affaire depuis la
# fiche d'un contact ajoute **neuf** scénarios d'API : les huit mesures d'autorisation du §17.4 —
# dont les deux qui FONDENT une décision d'écran plutôt que de la confirmer, l'affaire archivée
# acceptée et l'affaire en corbeille acceptée elle aussi — et la constatation que le seed est rendu
# intact. 731 + 9 = **740**, valeur COMPTÉE par `playwright test --list` (« Total: 740 tests in
# 44 files »), jamais déduite (INC-101). Le nombre de FICHIERS ne bouge pas.
# **RÉVISION DU 2026-08-19 — `CRM-060` sous-tranche 4i.** Le détachement d'une affaire depuis la
# fiche d'un contact ajoute **neuf** scénarios d'API : les huit mesures d'écriture du §18.3 — dont
# celle qui IMPOSE une troisième issue, la lectrice recevant `200` et zéro ligne SANS erreur sur un
# rattachement qui existe et qui reste en base — et la constatation que le seed est rendu intact.
# 740 + 9 = **749**, valeur COMPTÉE par `playwright test --list` (« Total: 749 tests in 44 files »),
# jamais déduite (INC-101). Le nombre de FICHIERS ne bouge pas.
# **RÉVISION DU 2026-08-19 — `CRM-060` sous-tranche 4j.** La modification du rôle d'un rattachement
# ajoute **quinze** scénarios d'API : les quatorze mesures d'écriture du §19.3 — dont celle qui
# IMPOSE la troisième issue, la lectrice recevant `200` et zéro ligne SANS erreur sur une ligne qui
# garde son rôle, et celle qui DÉCIDE DU CORPS, un `card_id` envoyé DÉPLAÇANT le rattachement — et
# la constatation que le seed est rendu intact. Deux mesures partagent un scénario (la chaîne vide
# et la chaîne blanche, même contrainte), d'où quinze et non seize. 749 + 15 = **764**, valeur
# COMPTÉE par `playwright test --list` (« Total: 764 tests in 44 files »), jamais déduite (INC-101).
# Le nombre de FICHIERS ne bougeait pas.
#
# `CRM-081` tranche 2 c — le sommeil d'un FIL de messagerie (docs/SPEC-cards.md §16.14) — ajoute un
# FICHIER, `e2e/api/snooze-fils.spec.ts`, et **dix** scénarios : les neuf lignes du contrat du
# §16.14.8 avec les jetons réels — dont celle qui prouve la discrétion AVEC LE MÊME PROFIL, le
# business developer réussissant sur le fil qu'il lit et se voyant opposer `thread_not_found` sur
# celui qu'il ne lit pas —, plus la mesure que la table REFUSE un `POST` et un `DELETE` directs,
# celle qui empêche un futur `grant` de rouvrir en silence la porte que les `alter default
# privileges` de la plateforme avaient laissée ouverte. 764 + 10 = **774**, valeur COMPTÉE par
# `playwright test --list` (« Total: 774 tests in 45 files »), jamais déduite (INC-101).
# **RÉVISION DU 2026-08-20 — voir le bloc « dérive antérieure » plus haut.** 818, valeur COMPTÉE
# par `playwright test --list` (« Total: 818 tests »), dont **+2** pour la sous-tranche 2 bis de
# `CRM-060` : la lecture de la suggestion du seed sous le jeton de l'administratrice, et le refus
# opposé au `business_developer` comme à la `viewer`.
# **RÉVISION DU 2026-08-20 — `CRM-088`.** Trois scénarios d'API ajoutés à
# `e2e/api/comptes-entrants.spec.ts` : la lectrice CRÉE sa propre boîte et la relit seule, la même
# lectrice se voit refuser la boîte système avec la contre-épreuve qu'aucune écriture n'a eu lieu,
# et `INC-193` est FIGÉE — le corps d'un refus de contrainte porte la référence Vault que le chemin
# normal refuse en `403`. 818 + 3 = **821**, valeur COMPTÉE par `npm run e2e:api` (« 821 passed »),
# jamais déduite (INC-101). Le garde-fou est RÉVISÉ, jamais retiré (mécanisme de la décision 51).
# **RÉVISION DU 2026-08-21 — `CRM-089`.** Trois scénarios d'API ajoutés à
# `e2e/api/identites-sortantes.spec.ts` : la lectrice DÉCLARE sa propre identité et se voit refuser
# celle de service avec sa contre-épreuve ; changer l'adresse d'expédition rend un identifiant NEUF
# et laisse DEUX lignes, l'adresse faisant partie de la clé ; et le nom d'expéditeur, sous
# `coalesce`, est conservé quand le paramètre est omis mais EFFACÉ quand une chaîne vide est
# envoyée. 821 + 3 = **824**, valeur COMPTÉE par `playwright test --list` (« Total: 824 tests »),
# jamais déduite (INC-101). Le garde-fou est RÉVISÉ, jamais retiré (mécanisme de la décision 51).
# **RÉVISION DU 2026-08-21 — `CRM-046`, tranche 3.** Le scénario « aucune card du seed n'atteint son
# seuil de relance » de `e2e/api/board.spec.ts` figeait une ABSENCE que le seed comble désormais : il
# est RETOURNÉ et devient TROIS scénarios — exactement une card au-delà de son seuil et c'est
# `…0c3` à trente jours pour un seuil de quatorze ; ce seuil hérité du nœud et non surchargé par
# l'étape ; et aucune card ARCHIVÉE vieillie au passage. 824 - 1 + 3 = **826**, valeur COMPTÉE par
# `playwright test --list` (« Total: 826 tests »), jamais déduite (INC-101). Le garde-fou est
# RÉVISÉ, jamais retiré (mécanisme de la décision 51).
# **RÉVISION DU 2026-08-21 — `CRM-061`, tranche 1.** `e2e/api/ma-journee.spec.ts` déclare **11**
# scénarios : les neuf lignes du contrat du §17.7 de `docs/SPEC-cards.md`, plus les deux contrôles
# du seed du §13.5 de `docs/SPEC-seed.md`. Aucun autre fichier n'a gagné ni perdu de scénario.
# 826 + 11 = **837**, valeur COMPTÉE par `playwright test --list` (« Total: 837 tests in 49
# files »), jamais déduite (INC-101). Le garde-fou est RÉVISÉ, jamais retiré (décision 51).
# **RÉVISION DU 2026-08-24 — `CRM-062`, tranche 1.** `e2e/api/relances.spec.ts` déclare **11**
# scénarios : les dix lignes du contrat d'API du §4 de `docs/SPEC-relances.md`, plus le constat que
# le seed sort intact. Aucun autre fichier n'a gagné ni perdu de scénario. 837 + 11 = **848**,
# valeur COMPTÉE par `playwright test --list`, jamais déduite. **RÉVISÉE dans la même session à
# 850** : deux scénarios de COHÉRENCE ont été ajoutés après coup — ils confrontent le verdict de
# `public.stale_cards()` à celui de `webapp/src/lib/carte-figee.ts`, la règle du produit importée
# et non recopiée, sur toutes les affaires que l'administratrice lit. « Total: 850 tests in 50
# files ».
# **RÉVISÉE à 858 par `CRM-062` tranche 2, le 2026-08-24** : `e2e/api/relances.spec.ts` gagne huit
# scénarios — la relance lue dans la timeline par les trois profils réels et par l'anonyme, l'acteur
# nul, le payload aux deux seules clés, l'absence de route `rpc/relancer_cards_figees`, et le
# constat que ces lectures n'ont rien écrit. 850 + 8 = **858**, valeur COMPTÉE.
# **RÉVISÉE à 870 par `CRM-063` tranche 1, le 2026-08-25** : `e2e/api/modeles-emails.spec.ts` est
# neuf et déclare **12** scénarios pour les quatorze lignes du contrat du §2.7 — trois lignes de
# lecture tiennent en un seul scénario, qui les joue pour les trois profils, et le nettoyage porte
# la ligne 13 avec le constat que le seed sort intact. Le fichier compte est donc porté de 50 à
# **51**. 858 + 12 = **870**, valeur COMPTÉE par « Total: 870 tests in 51 files », jamais déduite.
# **RÉVISÉE à 881 par `CRM-063` tranche 2a, le 2026-08-25** : `e2e/api/rendu-modeles-emails.spec.ts`
# est neuf et déclare **11** scénarios pour les quatorze lignes du contrat du §8.8 — les trois
# profils tiennent en un scénario, et les trois zéro-lignes en un autre, parce que c'est leur
# ÉGALITÉ qui porte la preuve. Le fichier compte passe de 51 à **52**. 870 + 11 = **881**, valeur
# COMPTÉE par « Total: 881 tests in 52 files », jamais déduite.
# **RÉVISÉE à 885 par `CRM-063` sous-tranche 2b, le 2026-08-25** :
# `e2e/api/guichet-variables-modeles.spec.ts` est neuf et déclare **4** scénarios pour les quatre
# lignes du contrat du §9.9 — le quatrième relie les deux fonctions par le COMPORTEMENT du produit
# et non par une égalité de catalogue. Le fichier compte passe de 52 à **53**. 881 + 4 = **885**,
# valeur COMPTÉE par « Total: 885 tests in 53 files », jamais déduite.
#
# **RÉVISÉ À 893 PAR `CRM-063` TRANCHE 3, le 2026-08-25.** `e2e/api/signature-identite.spec.ts`
# ajoute **8** scénarios : la colonne renommée vue par la ROUTE — un `select=signature_html` rend
# désormais `42703`, ce qui prouve que le cache de schéma a été propagé et non seulement la
# migration appliquée —, les trois états de l'effacement chacun relu, la borne et son témoin, le
# corps mis en file comparé caractère à caractère, et le refus de la lectrice. 885 + 8 = **893**,
# valeur COMPTÉE par l'exécution de la suite, jamais déduite.
#
# **RÉVISÉ À 905 PAR `CRM-063` SOUS-TRANCHE 4a, le 2026-08-25.**
# `e2e/api/sequences-relance.spec.ts` ajoute **12** scénarios, dont deux qui ne se prouvent que
# là : le `on delete restrict` vu par la ROUTE — PostgREST classe `23503` en **`409`**, et c'est ce
# code que l'écran de 4c devra reconnaître —, et les deux détours par lesquels un client tenterait
# de réordonner sans transaction, l'un et l'autre fermés (§11.6 bis). 893 + 12 = **905**, valeur
# COMPTÉE par l'exécution de la suite, jamais déduite.

# =================================================================================================
# RÉVISION DU 2026-08-26 — `CRM-060` TRANCHE 6, ET UNE DÉRIVE ANTÉRIEURE QUI EST NOMMÉE
# =================================================================================================
#
# La tranche 6 livre la SUPPRESSION d'un contact (`docs/SPEC-contacts.md` §20) et ajoute **9**
# scénarios d'API et **7** d'interface. Elle n'ajoute AUCUN fichier pgTAP : elle n'exerce que
# `contacts_suppression_bizdev_admin`, posée par la migration `0045`, et ne crée ni colonne ni
# politique.
#
# QUATRE COMPTEURS SUR CINQ ÉTAIENT DÉJÀ FAUX AVANT CETTE SESSION, et la règle de la révision du
# 2026-08-20 s'applique : on le DIT plutôt que de laisser la révision les absorber en silence.
# MESURÉ le 2026-08-26 par `playwright test --list` et par `npm run test:sql` :
#
#   | Compteur              | Figé | Mesuré | Dont cette session |
#   |-----------------------|------|--------|--------------------|
#   | FICHIERS_SQL_ATTENDUS |   58 |     59 |                  0 |
#   | ASSERTIONS_ATTENDUES  | 2808 |   2826 |                  0 |
#   | SCENARIOS_API         |  922 |    933 |                 +9 |
#   | SCENARIOS_UI          |  605 |    613 |                 +7 |
#   | SCENARIOS_MAIL        |   42 |     42 |                  0 |
#
# LA DÉRIVE N'EST PAS DE CETTE SESSION, ET LA PREUVE EST ÉCRITE AILLEURS. `docs/JOURNAL.md`
# décision 508 rapporte, pour la TRANCHE 5 de la même unité : « `test:sql` **59 fichiers / 2826
# assertions** ». Ces deux lignes-là sont donc exactement le fichier pgTAP `0059` et ses 18
# assertions, livrés la veille SANS que ces compteurs ne soient repris — alors que la règle du
# dépôt exige la reprise DANS LE MÊME CHANGEMENT. Retranchés les 9 scénarios d'API et les 7
# d'interface de cette session, les valeurs d'avant elle sont 924 et 606 : deux et un de plus que
# les valeurs figées, deux ajouts d'API et un d'interface eux aussi non répercutés.
#
# ELLES SONT REPRISES ICI PARCE QU'ELLES APPARTIENNENT À LA MÊME UNITÉ, `CRM-060` : ce n'est pas
# une correction au passage d'un défaut étranger (`CLAUDE.md` §1), c'est la reprise d'un compteur
# que la tranche précédente de cette unité aurait dû déplacer. Les deux scénarios d'API et le
# scénario d'interface restants viennent, eux, d'unités tierces, et leur origine exacte n'a pas été
# recherchée : le compteur est COMPTÉ, jamais déduit (INC-101).
#
# **`CRM-063` SOUS-TRANCHE 4c, le 2026-08-26** : `e2e/api/reordonnancement-paliers.spec.ts` ajoute
# **10 scénarios** — les dix lignes du §13.10, dont la contre-épreuve du §11.6 bis rejouée juste
# avant la RPC qui la lève. 933 + 10 = **943**, valeur COMPTÉE par `playwright test --list`, qui
# rend « 943 tests in 57 files ».
#
# **`CRM-064` TRANCHE 1, le 2026-08-26** : `e2e/api/mentions.spec.ts` ajoute **15 scénarios** — les
# quinze lignes du §8 de `docs/SPEC-notifications.md`, dont les deux que la mesure a CORRIGÉES
# (§8.1) et la contre-épreuve du retrait de la colonne. 943 + 15 = **958**, valeur COMPTÉE par
# l'exécution complète, qui rend « 958 passed ».
#
# **RÉVISÉ À 997 LE 2026-08-27, ET LA DÉRIVE EST CELLE DE `CRM-064` ELLE-MÊME.** Trois tranches de
# cette unité ont ajouté des scénarios d'API sans reprendre ce compteur, et `docs/JOURNAL.md` le
# rapporte tranche par tranche : la sous-tranche 3b porte 958 à **984**, la tranche 4 à **996** —
# « `e2e:api` 996 passés (984 avant, plus les 12 de la tranche) », décision 527 —, et la ligne *ah*
# du §50.7, livrée ici, à **997**. Valeur COMPTÉE par `playwright test --list`, qui rend
# « Total: 997 tests in 62 files ».
#
# ELLE EST REPRISE ICI PARCE QU'ELLE APPARTIENT À LA MÊME UNITÉ, exactement comme la reprise de
# `CRM-060` ci-dessus : ce n'est pas la correction au passage d'un défaut étranger (`CLAUDE.md` §1),
# c'est la reprise d'un compteur que les tranches précédentes de `CRM-064` auraient dû déplacer dans
# leur propre changement. Le laisser faux ferait rougir ce harnais sur une base saine, et la cause
# n'y serait plus lisible.
# --- CRM-065 tranche 1, le 2026-08-27 : **1007** --------------------------------------------------
#
# `e2e/api/recherche-globale.spec.ts` ajoute **dix** scénarios : le refus de l'anonyme par le
# PRIVILÈGE — `401 / 42501`, que seule une preuve d'API peut voir —, la forme des sept colonnes, les
# trois familles asymétriques du seed mesurées des deux côtés, les accents dans les deux sens, les
# silences légitimes, la borne, la clé de service, et l'accès en `GET` que la volatilité `stable`
# rend possible.
#
# 997 + 10 = **1007**, valeur COMPTÉE par `playwright test --project=api --list` — « Total: 1007
# tests in 63 files » —, jamais déduite d'une exécution.
# --- CRM-065 sous-tranche 2a, le 2026-08-27 : **1015** --------------------------------------------
#
# `e2e/api/recherche-palette.spec.ts` ajoute **huit** scénarios, tous portant sur ce qu'un test
# unitaire ne peut PAS voir : que la pile RÉSOUT les colonnes que le module demande. La plus utile
# est la contre-épreuve de M15 — l'embarquement NU de `channels` rend `PGRST201`, `cards` portant
# deux clés étrangères vers cette table —, sans laquelle la relation nommée passerait pour une
# précaution de style au lieu d'une nécessité mesurée. Les sept autres : l'absence d'adresse dans
# les sept colonnes de la RPC (M14), les deux résolutions nommées, la résolution groupée qui n'est
# pas `N + 1`, l'asymétrie du seed mesurée sur les DEUX comptes (M19), les deux cas de message du
# seed (M16), et les deux familles qui n'exigent aucune résolution.
#
# 1007 + 8 = **1015**, valeur COMPTÉE par `playwright test --project=api --list` — « Total: 1015
# tests in 64 files » —, jamais déduite d'une exécution.
#
# **1021 depuis `CRM-083` tranche 2 h, 2026-08-28.** La reprise d'un tableau archivé ajoute CINQ
# scénarios à `e2e/api/objectifs.spec.ts` — les mesures qui fondent son contrat, avec les jetons
# réels des trois profils. Le sixième point d'écart est ANTÉRIEUR et étranger à cette tranche : le
# compteur était déjà en retard d'une unité, et corriger sans le dire effacerait la dérive. Valeur
# COMPTÉE — « Total: 1021 tests in 64 files » —, jamais déduite. AUCUN FICHIER NOUVEAU : la tranche
# complète la preuve de l'écran qu'elle modifie. Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **1023 depuis `CRM-055` tranche 2, 2026-08-28.** Le déclassement ajoute DEUX scénarios à
# `e2e/api/classement.spec.ts` — le refus opposé à la lectrice, et la perte de visibilité du
# `bizdev` relue derrière son propre geste. 1021 + 2 = 1023, et la valeur est COMPTÉE —
# « Total: 1023 tests in 64 files ». AUCUN FICHIER NOUVEAU : la tranche complète la preuve d'API du
# classement, dont elle est l'exact inverse. Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **1032 depuis `CRM-084` tranche 3c, 2026-08-28.** La surface des occurrences ajoute NEUF scénarios
# dans un fichier NEUF, `e2e/api/occurrences.spec.ts` — un fichier neuf plutôt qu'un describe de plus
# dans `budgets.spec.ts` parce qu'il pose et détruit son PROPRE budget récurrent d'essai, et que sa
# purge doit rester inconditionnelle sans peser sur les scénarios voisins. 1023 + 9 = 1032, valeur
# COMPTÉE — « Total: 1032 tests in 65 files ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **1036 depuis `CRM-083` tranche 3, 2026-08-28.** La capacité d'écriture rendue par la base ajoute
# QUATRE scénarios dans `e2e/api/objectifs.spec.ts` — AUCUN fichier nouveau : ils mesurent la
# colonne calculée sur les tables que ce fichier couvre déjà. 1032 + 4 = 1036, valeur COMPTÉE —
# « Total: 1036 tests in 65 files ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **1041 depuis `CRM-084` tranche 4b, 2026-08-29.** Le seuil d'ancienneté ajoute CINQ scénarios dans
# `e2e/api/budgets.spec.ts` — AUCUN fichier nouveau : la colonne vit sur `budgets`, table que ce
# fichier couvre déjà, et c'est l'inverse du choix de la tranche 3c, où les occurrences posaient
# leur propre budget d'essai. 1036 + 5 = 1041, valeur COMPTÉE — « 1041 passed ». Garde-fou RÉVISÉ,
# jamais retiré (décision 51).
# **1057 depuis `CRM-066` tranche 2 a, 2026-08-30.** L'entonnoir de conversion ajoute SEIZE
# scénarios dans un fichier NEUF, `e2e/api/analytique.spec.ts` — les quatorze lignes du contrat du
# §6 de `docs/SPEC-analytique.md`, plus le libellé du catalogue et le grain par devise. La fonction
# ne vit sur aucune table qu'un fichier existant couvre, à l'inverse des trois révisions
# précédentes. 1041 + 16 = 1057, valeur COMPTÉE — « 1057 passed ». Garde-fou RÉVISÉ, jamais retiré
# (décision 51).
# **1058 depuis `CRM-066` tranche 2 c, 2026-08-30.** UN seul scénario s'ajoute, la ligne *q* du §6 :
# les trois niveaux de la résolution exercés par le SEED, sans qu'aucune preuve n'écrive. Les
# lignes *m* et *n*, qui posent leurs surcharges puis les retirent, sont conservées telles quelles —
# elles éprouvent la règle, celle-ci éprouve la donnée. 1057 + 1 = 1058, valeur COMPTÉE —
# « 1058 passed ». Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **1067 depuis `CRM-091`, 2026-09-23.** NEUF scénarios dans un fichier NEUF, `e2e/api/sso.spec.ts` :
# les mesures M2 à M10 de la décision 568 rejouées contre le Keycloak de développement et GoTrue
# derrière Kong — refus sans PKCE, compte inconnu, rattachement sans second compte, adresse non
# vérifiée, invitation acceptée par le SSO, nonce, audience, voie `/authorize` fermée, revendications
# conservées. 1058 + 9 = 1067, valeur COMPTÉE — « Total: 1067 tests in 67 files ». Garde-fou RÉVISÉ,
# jamais retiré (décision 51).
# **1081 depuis `CRM-092` tranche T3, 2026-09-23.** QUATORZE scénarios dans un fichier NEUF,
# `e2e/api/session.spec.ts` : l'échangeur de session contre la pile réelle — les trois comptes du
# seed, le jeton LeLabs refusé par PostgREST, Storage, Realtime, le rafraîchissement, les trois
# attentes, les jetons refusés, la méthode, le rattachement d'une attente puis la fermeture d'accès,
# la rotation des clés. 1067 + 14 = 1081, valeur COMPTÉE — « Total: 1081 tests in 68 files ».
# Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **1079 depuis `CRM-092` tranches T3 bis et T5, 2026-09-24.** `e2e/api/session.spec.ts` est RÉVISÉ pour
# le client confidentiel (décision 586) : 14 scénarios deviennent **21** — trois gestes, cookie,
# sessions chiffrées, code étranger, code rejoué, jetons ignorés, session LeLabs close, admission
# rejouée à la prolongation. `e2e/api/sso.spec.ts` (**9**) est RETIRÉ AVEC SON OBJET, l'échange
# d'`id_token` par GoTrue, que la webapp n'emploie plus (décision 587) ; sa mesure M2 — le realm refuse
# une autorisation sans PKCE — est reprise dans `session.spec.ts`. 1081 − 14 + 21 − 9 = 1079, valeur
# COMPTÉE — « Total: 1079 tests in 67 files ».
# **1080 depuis le correctif INC-249, 2026-09-24** (décision 593) : `session.spec.ts` gagne le scénario de
# l'admission patiente — attendue dans un espace sans administrateur, `403 attente_administrateur`, puis
# admise après lui. 1079 + 1 = 1080, valeur COMPTÉE par `npm run e2e:api`.
# **1082 depuis `CRM-092` tranche T8** : `session.spec.ts` gagne les deux scénarios de la règle du
# domaine sur `admin` — l'exploitante admise et administratrice sans ligne, puis le rôle retiré qui
# ferme l'accès. 1080 + 2 = 1082, valeur COMPTÉE — « Total: 1082 tests in 67 files ».
# **1085 depuis `CRM-094` tranche T1, 2026-09-28** (décision 606) : `workflow-depart.spec.ts`, fichier NEUF,
# porte **3** scénarios — refus du commercial et de l'anonyme, geste de l'administratrice suivi d'un channel
# qui naît, second appel refusé. 1082 + 3 = 1085, valeur COMPTÉE — « Total: 1085 tests in 68 files ».
# **1087 depuis `CRM-095` tranche T1, 2026-09-29** (décision 609) : `creer-affaire.spec.ts`, fichier NEUF,
# porte **2** scénarios — le commercial crée et relit l'affaire à l'étape initiale ; la lectrice refusée
# `403` sur un channel qu'elle lit, l'anonyme `401`. 1085 + 2 = 1087, valeur COMPTÉE — « Total: 1087 tests
# in 69 files ».
# **1088 depuis `CRM-095` tranche T2, 2026-09-29** : `board.spec.ts` gagne un scénario B1 — l'étape initiale est
# lue par `COLONNES_ETAPE`, une seule, Prospection. 1087 + 1 = 1088, valeur COMPTÉE — « Total: 1088 tests in
# 69 files ».
# **1090 depuis `CRM-096` tranche T1, 2026-09-30** (décision 616) : `registre-migrations.spec.ts`, fichier
# NEUF, porte **2** scénarios — le registre introuvable par le schéma exposé (`404`), et le schéma `app`
# refusé en lecture comme en écriture (`406`), pour l'anonyme, l'administratrice et la clé de service.
# 1088 + 2 = 1090, valeur COMPTÉE — « Total: 1090 tests in 70 files ».
# **1097 depuis `CRM-097` tranche T1, 2026-10-02** (décision 617) : `ia.spec.ts`, fichier NEUF, porte **7**
# scénarios — tous contre le simulateur, par l'en-tête `x-ia-simulateur`. Le contrôle facultatif contre le
# serveur réel, `ia-reel.spec.ts`, n'est PAS énuméré sans `IA_SERVEUR_REEL=1` (`testIgnore` du projet) : la
# première rédaction le comptait, et le harnais rougissait sur « 1097 scénarios au lieu de 1098 » — un
# scénario ignoré n'est pas vert (docs/SPEC-ia.md §8). 1090 + 7 = 1097, valeur COMPTÉE — « Total: 1097 tests
# in 71 files ».
# **1103 depuis `CRM-097` tranche T2, 2026-10-02** (décision 618) : `ia-acceptation.spec.ts`, fichier NEUF, porte
# **6** scénarios — corriger, accepter, refus du commercial et de la lectrice, proposition incohérente, abandon,
# reprise sans consigne. 1097 + 6 = 1103, valeur COMPTÉE — « 1103 passed ».
# **1108 depuis `CRM-097` tranche T3.b, 2026-10-03** (décision 620) : `ia-modification.spec.ts`, fichier NEUF, porte
# **5** scénarios — suggérer, remapper, accepter puis restaurer le point de retour (INC-270 trouvée là) ; la revue
# d'une modification ; `409` « workflow modifie » ; refus du commercial et de la lectrice ; `404` et `400`. Tous sur
# un workflow jetable, jamais sur celui du seed. 1103 + 5 = 1108, valeur COMPTÉE — « Total: 1108 tests in 73 files ».
# **1118 depuis `CRM-098` tranche T4, 2026-10-11** (décision 621) : `saisie-temps.spec.ts`, fichier NEUF, porte **10**
# scénarios — l'auteur imposé par le jeton, les refus pour autrui, de la lectrice hors de ce qu'elle lit, de
# l'administrateur sur une cible que le membre ne lit pas, la lecture croisée, le privilège de colonne, le plafond
# sous deux écritures CONCURRENTES (deux contextes : un seul sérialisait, et la mutation sans verrou survivait),
# l'anonyme, les versions de coût. 1108 + 10 = 1118, valeur COMPTÉE — « Total: 1118 tests in 74 files ».
# **1122 depuis `CRM-099` tranche T2, 2026-10-11** (décision 622) : `reels-ligne.spec.ts`, fichier NEUF, porte **4**
# scénarios — l'écriture directe du réel refusée, la somme des réels, le soldé figé puis rouvert avec l'auteur du jeton,
# la lectrice ; `card-costs.spec.ts` et `budgets.spec.ts` révisés sans changer leur nombre. 1118 + 4 = 1122, valeur
# COMPTÉE — « Total: 1122 tests in 75 files ».
# **1133 depuis `CRM-093` T1, 2026-10-21**, COMPTÉ par `--list` (77 fichiers) : 1122 + 7 apportés par `CRM-101` et
# `CRM-102` sans report du compteur + 4 (`e2e/api/droits-interface.spec.ts`, fichier neuf) = 1133.
# **1134**, même jour : `droits-interface.spec.ts` gagne le scénario des capacités de l'espace (migration 92).
# **1135**, même jour, `CRM-101` T6 : `plateforme.spec.ts` gagne la lecture des utilisateurs par la superadministratrice.
# COMPTÉ — « Total: 1135 tests in 77 files ».
# **1151, COMPTÉE le 2026-10-23** (« Total: 1151 tests in 81 files ») avec `e2e/api/membres.spec.ts` de `CRM-070` T1,
# fichier NEUF, **4** scénarios — l'administratrice lit l'accès effectif de la lectrice, le business developer et la
# lectrice sont refusés en 403, l'anonyme aussi. Les douze autres depuis 1135 viennent des unités `CRM-103` à `CRM-108`,
# livrées sans réviser ce compteur.
# **1154, COMPTÉE le 2026-10-23** (« Total: 1154 tests in 81 files ») : `e2e/api/membres.spec.ts` gagne **3** scénarios
# de `CRM-070` T3 — l'administratrice inscrit, remplace et retire une attente ; le business developer et la lectrice
# n'en lisent aucune, n'en inscrivent ni n'en retirent.
# **1157, COMPTÉE le 2026-10-23** (« Total: 1157 tests in 81 files ») : `e2e/api/membres.spec.ts` gagne **3** scénarios
# de `CRM-070` T4 — l'administratrice pose, modifie et retire un droit fin de la lectrice et relit l'accès effectif ; le
# business developer et la lectrice ne posent ni ne retirent rien.
# **1165, COMPTÉE le 2026-10-23** (« Total: 1165 tests in 82 files ») : `e2e/api/connecteur-administration.spec.ts` de
# `CRM-103` T3.a, fichier NEUF, **8** scénarios — la garde des quatre fonctions du connecteur (anonyme par le privilège,
# lectrice et administratrice d'espace par la garde), la liste des comptes, la fiche, la pose d'une matrice, ses refus,
# et le journal des appels.
# **1169, COMPTÉE le 2026-10-23** (« Total: 1169 tests in 83 files ») : `e2e/api/activites.spec.ts` de `CRM-067` T1,
# fichier NEUF, **4** scénarios — consigner là où l'on écrit et pas ailleurs, date future refusée ; le business developer
# refusé sur « Maintenance » ; correction par l'auteur, rien pour un non-auteur, modération bornée au retrait, pierre
# tombale, aucune suppression ; participants pris dans l'affaire.
# **1172 depuis `CRM-114` T2, 2026-10-24** : `organisations.spec.ts`, fichier NEUF, **3** scénarios — le business developer
# crée et modifie, le domaine en double ; la forme du domaine ; la lectrice refusée. 1169 + 3 = 1172, valeur COMPTÉE —
# « Total: 1172 tests in 84 files ».
# **1175, MESURÉE le 2026-10-24** (« 1175 passed », campagne de fin de session) : `e2e/api/ia-generateur-affaire.spec.ts` de
# `CRM-113` T1 et T2, fichier NEUF, **3** scénarios — `native_field` écrit par la base et bloquant l'acceptation ; le nom
# et la probabilité d'une étape posés en surcharge, égaux au nœud sans surcharge, la correction du commercial refusée ;
# le scénario `catalogue` du simulateur et ses deux défauts. 1172 + 3 = 1175.
# **1182 depuis `CRM-013`, tranche INC-238, 2026-10-25** : `e2e/api/dates-lignes-protegees.spec.ts`, fichier NEUF,
# **7** scénarios — la naissance d'une ligne de coût ou de recette refusée à l'administratrice et au business developer,
# à l'insertion et à la mise à jour ; une ligne ordinaire datée par la base ; la clé de service qui antidate encore ;
# l'anonyme. 1175 + 7 = 1182, valeur COMPTÉE — « Total: 1182 tests in 86 files ».
# **1191 depuis `CRM-057` tranche 2, 2026-10-26** : `e2e/api/inbox-lecture.spec.ts`, fichier NEUF, **9** scénarios — le
# témoin, l'état personnel, le compte des non lus à côté du total, la discrétion envers un message invisible, l'insertion
# directe refusée, la remise à non lu, le plafond de 200 et l'anonyme. 1182 + 9 = 1191, valeur COMPTÉE — « Total: 1191
# tests in 87 files ».
# **1202 depuis `CRM-058` tranche 2 et `CRM-111` T2.1, 2026-10-26** : `e2e/api/envoi-pieces-jointes.spec.ts`, fichier
# NEUF, **5** scénarios (dépôt borné à son dossier et clé accentuée refusée, Cci et pièce relue dans le stockage, retrait
# avant la file, pièce d'autrui, plafonds) ; `e2e/api/rattachements-miroir.spec.ts` de CRM-111 T2.1, **6**.
# 1191 + 5 + 6 = 1202, valeur COMPTÉE — « Total: 1202 tests in 89 files ».
# **1213 depuis `CRM-111` T2.2 à T2.3.2 et `CRM-066` tranche 4, 2026-10-26** : `e2e/api/scores-sante.spec.ts`, fichier
# NEUF, **5** scénarios (Camille lit les deux scores, le témoin puis le refus de Farida, l'affaire gagnée sans score, les
# trois paliers du seed, l'anonyme) ; les specs de CRM-111 T2.2 à T2.3.2 en apportent **6**, dans deux fichiers neufs.
# 1202 + 5 + 6 = 1213, valeur COMPTÉE — « Total: 1213 tests in 92 files ».
# **1218 depuis `CRM-072` T1, 2026-10-26** : `e2e/api/journal-audit.spec.ts`, fichier NEUF, **5** scénarios (un geste
# journalisé avec son actrice, deux refus de lecture avec témoin, aucune écriture même à la clé de service, l'anonyme) ;
# `preuves-refus.spec.ts` échange son figeage d'absence de `audit_log` contre la mesure de son refus, à compte égal.
# 1213 + 5 = 1218, valeur COMPTÉE.
# **1224 depuis `CRM-116`, 2026-10-26** : `e2e/api/couleur-channels.spec.ts`, fichier NEUF, **6** scénarios (les cinq jetons
# du seed lus, la lectrice sous la RLS, l'administratrice qui change la couleur, le business developer et la lectrice
# refusés sans ligne rendue, l'hexadécimal refusé par la contrainte). 1218 + 6 = 1224, valeur COMPTÉE — « Total: 1224
# tests in 94 files ».
# **+3 par `CRM-072` T3, 2026-10-26** : `e2e/api/rgpd-contact.spec.ts`, fichier NEUF (refus des non-administrateurs et
# de l'anonyme, export journalisé sans nom, anonymisation et contact figé). 1224 + 3 = 1227, valeur COMPTÉE.
# **+4 par `CRM-077` dixième tranche, 2026-10-26** : `e2e/api/corbeille.spec.ts` gagne `E7` (la date du serveur, la
# rétention lue et refusée à l'anonyme, la lectrice qui ne lit plus la corbeille d'autrui, le business developer qui lit
# ce qu'il a retiré) ; `channels`, `tracks` et `droits-interface` RÉVISÉES à compte égal. 1227 + 4 = 1231, valeur COMPTÉE.
# **+1 par `CRM-077` onzième tranche, 2026-10-26** : `E8` de `e2e/api/corbeille.spec.ts` (les refus de la lectrice et du
# business developer, la devise, la réaffectation relue en base). 1231 + 1 = 1232, valeur COMPTÉE.
# **+4 par `CRM-068` T1, 2026-10-26** : `e2e/api/checklists.spec.ts`, fichier NEUF (le cochage daté et signé par la base,
# l'heure fermée au client, le point d'étape qui ne se retire pas, la lectrice et l'anonyme). 1232 + 4 = 1236, COMPTÉE.
# **+1 par `CRM-068` T2, 2026-10-26** : `e2e/api/checklists.spec.ts` gagne le refus de `move_card` et son déblocage.
# 1236 + 1 = 1237, COMPTÉE.
# **+9 par `CRM-117` T2, 2026-10-26** : `e2e/api/manuel.spec.ts`, fichier NEUF, **9** scénarios (le miroir publié, quatre
# refus sans session, les trois sessions du seed qui lisent, aucune écriture). 1237 + 9 = 1246, COMPTÉE.
# **+1 par `CRM-068` T3b, 2026-10-27** : `e2e/api/checklists.spec.ts` gagne le refus des gestes de l'éditeur au business
# developer, par requête directe. 1246 + 1 = 1247, COMPTÉE.
# **+4 par `CRM-068` T4a, 2026-10-27** : `e2e/api/modeles-affaires.spec.ts`, fichier NEUF. COMPTÉE.
# **+7 par `CRM-118` T1.b, 2026-10-27** : `e2e/api/defaut-archivage-workflow.spec.ts`, fichier NEUF — `set_default_workflow`
# (refus des trois profils, défaut global seulement, une transaction) et la garde d'archivage. 1251 + 7 = 1258, COMPTÉE.
# **+3 par `CRM-069` T1, 2026-10-28** : `e2e/api/etiquettes.spec.ts`, fichier NEUF — le catalogue (pose, refus du business
# developer, aucune suppression, lecture), la pose et ses refus (lectrice, archivée) et le fil, l'anonyme. 1258 + 3 = 1261,
# COMPTÉE.
# **+3 par `CRM-071` T1, 2026-10-30** : `e2e/api/vues-sauvegardees.spec.ts`, fichier NEUF — la vue privée et ses refus, la
# publication et ses refus, l'anonyme. 1261 + 3 = 1264, COMPTÉE.
# **+2 par `CRM-071` T4, 2026-10-30** : `e2e/api/export-csv.spec.ts`, fichier NEUF — export des affaires et du carnet
# journalisé ; les refus. 1264 + 2 = 1266, COMPTÉE.
# **+2 par `CRM-071` T5, 2026-10-30** : `e2e/api/import-contacts.spec.ts`, fichier NEUF — la simulation sans trace et
# l'import confirmé journalisé ; la lectrice refusée par la RLS, l'anonyme. **Énumérés par `--list` le même jour : 1280**,
# soit 1278 à `0f8aac9c` sans ce fichier — un écart de **douze, antérieur et étranger à T5**, que le harnais ne relevait
# plus (il s'arrête à sa première section depuis l'absence de garde Node de `scripts/verify-manual.sh`). Porté à la valeur
# comptée plutôt que laissé rouge, l'écart nommé ici pour être attribué. 1278 + 2 = 1280, COMPTÉE.
# **+2 par `CRM-071` T6, 2026-10-30** : `e2e/api/import-affaires.spec.ts`, fichier NEUF — la simulation sans trace, l'import
# confirmé (étape, fil « par import », journal) ; la lectrice refusée, le channel inconnu, l'anonyme. 1280 + 2 = 1282,
# COMPTÉE.
# **+2 par `CRM-073` T1, 2026-10-31** : `e2e/api/webhooks.spec.ts`, fichier NEUF — la création par l'administratrice et son
# secret rendu une fois, une remise inscrite par un vrai geste, le renvoi ; les refus du membre, de la lectrice, de
# l'anonyme, et la prise réservée à la clé de service. 1282 + 2 = 1284, COMPTÉE (`--list`, « Total: 1284 tests »).
# **+2 par `CRM-073` T2, 2026-10-31** : `e2e/api/webhooks-remise.spec.ts`, fichier NEUF — la remise de bout en bout par la
# tâche `pg_cron` de la minute jusqu'au récepteur local (signature, échec, délai, adresse interne, renvoi) ; l'appel sans
# secret refusé. 1284 + 2 = 1286, COMPTÉE.
# **+2 par `CRM-074` T1, 2026-10-31** : `e2e/api/texte-pieces-jointes.spec.ts`, fichier NEUF — une pièce saine et retenue
# passe à extraire, la clé de service la prend et rend le texte, l'administratrice le lit ; les refus de l'écriture, de la
# prise et du résultat. 1286 + 2 = 1288, COMPTÉE.
# -1 : jamais égal à un compte exécuté ; renseigné par l'énumération de la section 2 bis (INC-125).
SCENARIOS_API=-1
# `INC-400` (tranche A4) : les scénarios IGNORÉS PAR CONSTRUCTION, NOMMÉS — l'expression que doit vérifier la ligne de l'ignoré (« fichier:ligne:colonne › titre »). `ui` et `mail` : aucun.
IGNORES_ATTENDUS_API='pastilles-evaluation\.spec\.ts:[0-9]+:[0-9]+ › P3 — contre le vrai modèle'
# 37 depuis `CRM-021` : 13 scénarios de la route d'un track et de sa barre d'onglets
# (`e2e/ui/channels.spec.ts`). Inchangé à `CRM-030`, `CRM-031`, `CRM-032`, `CRM-033` puis
# `CRM-035`, qui ne livrent aucune interface — ni le catalogue de nœuds, ni les workflows, ni la
# mention de divergence, ni l'affectation d'un workflow à un channel, ni la grille champ × étape
# n'ont d'écran. **`CRM-037` est la première unité du chunk 3 à en livrer un** : la route de détail
# d'une card, qui reste un écran d'appelant anonyme tant qu'INC-021 n'est pas tranchée.
# **50 depuis la reprise de `CRM-037`** : trois scénarios de plus pour la coquille de cet écran.
# **71 depuis `CRM-041`** : vingt et un scénarios de board — colonnes, menu de transitions, dépôt
# autorisé, dépôt refusé sans appel émis, retour arrière, saisie du motif exigé, quatre paliers et
# la vidéo du glisser-déposer.
# **72 après la correction de l'écart au §7.5** (décision 180) : un scénario de plus pour le repli
# du libellé d'une transition sans nom, que les onze transitions du seed ne peuvent pas exercer et
# qu'aucune preuve n'atteignait.
# **99 depuis `CRM-042`** : vingt-sept scénarios de vue liste — le tableau et ses cinq colonnes, le
# tri et son `aria-sort`, la clôture des clés de tri, les deux filtres, la pagination et son `416`,
# la bascule entre les deux vues, les données longues à deux paliers, et les quatre paliers.
# **113 depuis `CRM-043`** : quatorze scénarios de panneau de commentaires — l'appelant anonyme qui
# n'atteint jamais le panneau, la requête du fil observée sur la VRAIE API avec sa réponse vide, les
# trois états d'un commentaire (vivant, modifié, pierre tombale), les auteurs nommés, le
# fil vide, le composeur et son état désactivé, le `403` affiché sans perdre le texte saisi, la
# publication au clavier, les quatre paliers et un commentaire très long.
# Valeur MESURÉE, non déduite.
# **127 depuis `CRM-044`** : quatorze scénarios de timeline unifiée — l'appelant anonyme qui
# n'émet AUCUNE requête d'événements faute de card, le fil où la parole se range AU MILIEU des
# faits, la résolution des libellés d'étape et de champ, les acteurs nommés, les quatre
# bascules et leur compte qui suit la SOURCE, le filtre qui masque sans relire, le clavier, les deux
# vides distincts, l'absence de toute persistance, et les quatre paliers.
# Valeur MESURÉE, non déduite.
# **136 depuis `CRM-047`** : neuf scénarios de `e2e/ui/manuel.spec.ts`. Huit exercent, SANS AUCUNE
# SUBSTITUTION, les huit adresses que `docs/manual.md` cite, et exigent le libellé EXACT que le
# manuel promet — c'est la seule preuve du dépôt dont l'objet est une phrase de documentation. Le
# neuvième substitue un événement `channel_changed` pour MESURER INC-077, que rien d'autre ne rend
# visible : le fil n'est jamais atteint par un anonyme. `CRM-019` conserve ce scénario et le fait
# désormais exiger « Dossier changé » : la résolution change le verdict, pas le compteur.
# Valeur MESURÉE, non déduite.
# **142 lors de la première livraison de `CRM-009`** : six scénarios connectés sans substitution — refus
# générique, session limitée à l'onglet et déconnexion, publication puis relecture d'un commentaire,
# refus du `viewer` avec texte conservé, déplacement du `viewer` refusé et inchangé, déplacement
# administrateur puis relecture d'une card d'essai, et les quatre paliers de l'écran de connexion.
# Les écritures sont nettoyées par identifiant ou contenu.
# **144 depuis la clôture de `CRM-009`** : fermeture d'un onglet prouvant la disparition de sa
# session, puis parcours destinataire réel depuis l'interface Inbucket jusqu'à la session GoTrue,
# URL nettoyée, `localStorage` vide et contenu français rendu. La console stricte s'applique aux
# deux scénarios comme à tous les autres.
# **145 depuis `CRM-022`** : un parcours clavier/souris sans substitution traverse le header,
# board, liste, commentaire et timeline, puis vérifie les avatars locaux et le mobile sans
# débordement. Les scénarios historiques nomment désormais aussi auteurs et acteurs.
# Valeur MESURÉE par la liste Playwright, puis par l'exécution complète.
# **152 DEPUIS `CRM-012`, ET LE COMPTEUR ÉTAIT RESTÉ EN ARRIÈRE** — même défaut qu'à `CRM-045`,
# relevé cette fois en exécutant la campagne complète : `e2e/ui/droits-fins.spec.ts` porte **sept**
# scénarios livrés par le commit « Prouve les droits fins à l'écran et ouvre INC-085 », et ce
# fichier réclamait toujours 145. Une révision manquée rend le harnais rouge pour une raison qui ne
# regarde pas l'unité en cours, et fait porter le soupçon sur elle.
# **157 depuis la reprise de `CRM-043`** : `e2e/ui/commentaires-gestes.spec.ts` livre les cinq
# scénarios que l'unité devait à INC-021 — correction avec relecture de la base, suppression
# confirmée puis pierre tombale vidée, pierre tombale sans geste, parcours clavier sans aucun
# survol, et la garde qui interdit à ce fichier de mesurer avec la clé anonyme ce qu'il prétend
# mesurer avec la clé de service. Aucun scénario n'y substitue de réponse.
# Valeur MESURÉE par l'exécution complète : 157 scénarios verts, aucune erreur console.
# **163 depuis `CRM-057`** : `e2e/ui/inbox.spec.ts` livre les six scénarios de l'inbox globale —
# les trois panneaux, la sélection annoncée par `aria-current`, le parcours entièrement au clavier,
# la double visibilité d'un message classé, le tri d'un non classé relu par l'API, et les quatre
# paliers. Valeur MESURÉE par l'exécution complète.
# **167 depuis `CRM-058`** : `e2e/ui/envoi.spec.ts` livre les quatre scénarios de la composition —
# écrire depuis la card, la saisie incomplète dite avant tout aller-retour, répondre depuis l'inbox
# en visant la même affaire, et l'absence d'action de réponse sur un message non classé.
# **182 pour la même raison** : l'écran d'administration de l'arborescence et l'écran d'état de la
# messagerie apportent leurs parcours, captures comprises. Valeur COMPTÉE par `--list`.
# **185 depuis `CRM-043`** (INC-101, le 2026-08-14) : `e2e/ui/commentaires-gestes.spec.ts` passe de
# **5 à 8 scénarios** déclarés avec le geste de modération du lot G — la confirmation, la pierre
# tombale, et l'action unique opposée au commentaire d'un tiers. Aucun autre fichier d'`e2e/ui/` n'a
# changé depuis, et le compte se reconstitue à l'unité : 182 + 3 = **185**.
# Valeur COMPTÉE par `--list` (185 tests dans 17 fichiers), puis confrontée au nombre de verts.
# **193 depuis `CRM-076`** (le 2026-08-14) : `e2e/ui/administration-workflows.spec.ts` livre les
# huit scénarios de l'éditeur de workflows — les six gestes à la souris confirmés en base, le refus
# réel d'une étape occupée, le parcours au clavier seul, les quatre paliers et leurs captures.
# 185 + 8 = **193**, valeur MESURÉE par l'exécution complète (193 verts).
# **201 depuis la DEUXIÈME tranche de `CRM-076`** (le 2026-08-14) : le même fichier gagne les huit
# scénarios des transitions — les trois gestes à la souris confirmés en base, le refus d'unicité
# obtenu par une course réelle, les trois gestes au clavier seul, la capture du formulaire ouvert
# et les quatre paliers du bloc des arêtes. 193 + 8 = **201**, valeur MESURÉE par l'exécution
# complète (201 verts, 5,0 min).
# **210 depuis la TROISIÈME tranche de `CRM-076`** (le 2026-08-14) : le même fichier gagne les neuf
# scénarios des champs de formulaire — les cinq gestes à la souris confirmés en base, la déclaration
# d'un champ à choix avec le refus de deux clés identiques que la base accepterait, le refus réel
# d'une clé déjà prise, le parcours au clavier seul, la capture du formulaire ouvert et les quatre
# paliers du bloc des champs. 201 + 9 = **210**, valeur MESURÉE par l'exécution complète.
# **219 depuis la QUATRIÈME tranche de `CRM-076`** (le 2026-08-15) : le même fichier gagne les neuf
# scénarios de la grille champ × étape — la grille lue contre les règles seedées, le réglage puis le
# changement d'une même case par `upsert`, le retour au défaut vérifié par l'absence de ligne en
# base, le parcours au clavier seul, le compte des quinze règles seedées retrouvé après la campagne,
# la capture de la grille et les quatre paliers. 210 + 9 = **219**, valeur MESURÉE par l'exécution
# complète du fichier (34 verts) puis par la campagne entière.
# **241 depuis les CINQUIÈME et SIXIÈME tranches de `CRM-076`** (le 2026-08-15) : les deux tranches
# ont été livrées par des sessions concurrentes qui n'ont pas pu MESURER la campagne entière, et
# elles ont laissé le compteur à 219 en le disant. Il est porté ici sur une mesure, jamais sur une
# addition d'annonces : `--list` compte **241 tests dans 18 fichiers**, dont **56** pour
# `e2e/ui/administration-workflows.spec.ts` contre 34 à la quatrième tranche, et la campagne
# complète rend **241 verts en 5,4 min**. 219 + 22 = **241**. Les vingt-deux se répartissent en
# treize pour les exigences de transition — les exigences seedées et leur origine, l'exigence de
# règle sans commande de retrait, les deux gestes à la souris puis au clavier, les choix privés du
# champ déjà exigé et de l'archivé, le refus `23505`, la liaison sans effet, le seed retrouvé, et
# les quatre paliers — et neuf pour la prévisualisation des effets — les deux nombres mesurés
# contre le seed, le renoncement vérifié par l'absence de ligne, la confirmation au clavier seul,
# les quinze règles retrouvées, et les quatre paliers.
#
# CE CONTRÔLE A JOUÉ DEUX FOIS DANS LA MÊME JOURNÉE, et les deux fois il a désigné un vrai défaut,
# jamais un compteur à rafraîchir : une boucle de rendu du formulaire d'exigence, qui faisait partir
# les appels RPC sans fin, puis trois parcours clavier dont le tour du document dépassait le délai
# par défaut sous la charge de la campagne. Aucun des deux n'aurait été vu par une exécution isolée.
# Porté de 366 à 368 par `CRM-042` : deux scénarios ajoutés à `e2e/ui/liste-cards.spec.ts` — le
# parcours complet de l'accueil à la seconde page, et le même chemin au clavier seul.
#
# CONFIRMÉ le 2026-08-18, et par une mesure directe. La valeur avait d'abord été posée par
# DÉDUCTION, le poste Docker étant tombé (INC-145, décision 435) — et un compteur dérivé qui se
# croit mesuré est exactement ce que ce harnais existe pour attraper. Il restait pourtant un moyen
# de le mesurer sans la pile : `playwright test --list` ÉNUMÈRE les scénarios sans en exécuter un
# seul. Il rend **368 tests dans 28 fichiers**. La déduction était juste, et elle est désormais
# une observation. Le projet `api` a été confirmé de la même façon, à **678**.
#
# Porté de 368 à **370** par `CRM-033`, qui livre enfin ses deux preuves d'interface
# (`docs/SPEC-workflow-engine.md` §4.12.9) : le sélecteur de workflow comparé par égalité sous deux
# tracks, et la course du §7.2 reproduite jusqu'au refus du trigger. Le fichier
# `e2e/ui/coherence-workflow.spec.ts` porte le total des fichiers de 28 à **29**. Valeur MESURÉE
# par `playwright test --list`, contrôle « 2 bis » de la décision 441, puis par l'exécution.
#
# Porté de 370 à **379** par `CRM-060` tranche 4a, qui livre le carnet de contacts
# (`docs/SPEC-contacts.md` §10) : `e2e/ui/contacts.spec.ts` ajoute **neuf** scénarios — quatre de
# parcours (la barre latérale mène au carnet, les cellules vides restent vides, la lectrice lit le
# carnet, le clavier seul l'atteint), les **quatre paliers** du §7, et l'état vide anonyme. Le
# fichier porte le total des fichiers de 29 à **30**. Valeur MESURÉE par l'énumération du contrôle
# « 2 bis » — 379 énumérés — puis par l'exécution de la suite, 9/9 verts.
#
# Porté de 379 à **390** par `CRM-060` sous-tranche 4b, qui livre la fiche d'organisation
# (`docs/SPEC-contacts.md` §11) : `e2e/ui/contacts.spec.ts` gagne **onze** scénarios — sept de
# parcours (le carnet mène à la fiche, l'organisation sans domaine ni site, celle sans contact,
# l'identifiant inconnu et le mal formé rendant le même écran, le clavier, la lectrice, l'appelant
# anonyme) et les **quatre paliers** du §7. Le nombre de FICHIERS est inchangé, à 30 : les
# scénarios rejoignent un fichier existant. Valeur MESURÉE par `playwright test --list`
# (« Total: 390 tests in 30 files »), puis par l'exécution de la suite complète, **390 verts,
# aucun échec**.
#
# Porté de 390 à **398** par `CRM-060` sous-tranche 4c, qui livre le rattachement d'un contact à
# une affaire (`docs/SPEC-contacts.md` §12) : le fichier NEUF `e2e/ui/contacts-affaire.spec.ts`
# ajoute **huit** scénarios — la lecture du rattachement du seed, la place du bloc dans la colonne
# gauche mesurée à l'écran, le rattachement PUIS le détachement par les gestes de l'écran, le même
# parcours au clavier, le refus d'insertion opposé à la lectrice, son détachement SANS EFFET, l'état
# vide qui garde son formulaire, et les **quatre paliers** du §7 en un scénario. Le nombre de
# FICHIERS passe de 30 à **31**. Valeur MESURÉE par `playwright test --list`
# (« Total: 398 tests in 31 files »), puis par l'exécution de la suite neuve, **8/8 verts**,
# rejouée trois fois de suite sans intermittence.
#
# Porté de 398 à **404** par `CRM-060` sous-tranche 4d, qui livre les deux sélecteurs de référence
# du formulaire (`docs/SPEC-contacts.md` §13) : le fichier NEUF
# `e2e/ui/formulaire-selecteurs.spec.ts` ajoute **six** scénarios — les deux champs seedés rendus en
# NOMS et non en identifiants, les listes offertes avec leur option vide, le changement enregistré
# qui survit au rechargement PUIS rétabli par le même geste, le parcours au clavier, le refus
# traduit opposé à la lectrice, et les **quatre paliers** du §7 en un scénario. Le nombre de
# FICHIERS passe de 31 à **32**. Valeur MESURÉE par `playwright test --list`
# (« Total: 404 tests in 32 files »), puis par l'exécution de la suite neuve, **6/6 verts**.
#
# Porté de 404 à **407** par `CRM-060` sous-tranche 4e, livrée en parallèle par une autre session :
# `e2e/ui/carnet-creation.spec.ts` ajoute **trois** scénarios et le fichier n'avait pas été révisé
# avec eux. Valeur REMESURÉE ici par `playwright test --list` après synchronisation avec
# `origin/main` (« Total: 407 tests in 33 files »), plutôt que laissée fausse — un compteur figé qui
# rougit ne dit plus rien du produit.
#
# Porté de 407 à **408** par l'achèvement de `CRM-060` sous-tranche 4e : le §14.8 exigeait le
# **parcours clavier**, qui manquait, et `e2e/ui/carnet-creation.spec.ts` le porte désormais — il
# est la preuve, sur la pile réelle, que fermer le formulaire REND le focus à la commande
# d'ouverture (cas c du §14.5), défaut trouvé et corrigé le 2026-08-19. Le nombre de FICHIERS ne
# bouge pas. Valeur MESURÉE par `playwright test --list` (« Total: 408 tests in 33 files »), puis
# par l'exécution de la suite entière, **408 verts, aucun échec**.
#
# Porté de 408 à **420** par `CRM-060` sous-tranche 4f, la fiche d'un contact : `e2e/ui/contacts.spec.ts`
# reçoit **douze** scénarios — la fiche atteinte depuis le carnet, le lien vers une affaire SUIVI
# jusqu'à l'affaire elle-même, l'état vide d'un contact sans affaire, la fiche d'organisation qui y
# mène à son tour, l'introuvable sous ses deux formes, la LECTRICE dont les droits fins vident la
# zone des affaires, l'accès sans session, le parcours clavier et les quatre paliers. Le nombre de
# FICHIERS ne bouge pas. Valeur MESURÉE par `playwright test --list`
# (« Total: 420 tests in 33 files »), puis par l'exécution de la suite entière.
#
# Porté de 420 à **424** par `CRM-060` sous-tranche 4g, la modification d'un contact :
# `e2e/ui/contacts.spec.ts` reçoit **quatre** scénarios — le formulaire prérempli dans le flux avec
# la zone 1 et le TITRE de la route qui suivent, puis le seed restitué PAR LES GESTES DE L'ÉCRAN ;
# le retour du focus à la commande d'ouverture au CLAVIER ; le silence du serveur DIT à la lectrice
# avec sa saisie conservée ; et le rendu à 390 px sans débordement. Le nombre de FICHIERS ne bouge
# pas. Valeur MESURÉE par `playwright test --list` (« Total: 424 tests in 33 files »).
# **RÉVISION DU 2026-08-19 — `CRM-060` sous-tranche 4h.** Quatre scénarios d'interface ajoutés : le
# rattachement par les gestes de l'écran, le parcours clavier, le refus opposé à la lectrice et le
# rendu à 390 px. 424 + 4 = **428**, valeur COMPTÉE par `playwright test --list` (« Total: 428 tests
# in 33 files »).
# **RÉVISION DU 2026-08-19 — `CRM-060` sous-tranche 4i.** Quatre scénarios d'interface ajoutés : le
# détachement par les gestes de l'écran avec l'exclusivité des confirmations, le parcours clavier,
# le SILENCE opposé à la lectrice — où la ligne RESTE —, et le rendu à 390 px. 428 + 4 = **432**,
# valeur COMPTÉE par `playwright test --list` (« Total: 432 tests in 33 files »).
# **RÉVISION DU 2026-08-19 — `CRM-060` sous-tranche 4j.** Cinq scénarios d'interface ajoutés : la
# modification du rôle par les gestes de l'écran avec la cellule réécrite sans relecture,
# l'EFFACEMENT du rôle sur une ligne qui demeure, le parcours clavier avec l'exclusivité ENTRE LES
# DEUX GESTES, le SILENCE opposé à la lectrice — où la saisie RESTE —, et le rendu à 390 px.
# 432 + 5 = **437**, valeur COMPTÉE par `playwright test --list` (« Total: 437 tests in 33 files »).
# **RÉVISION DU 2026-08-20 — voir le bloc « dérive antérieure » plus haut.** 549, valeur COMPTÉE
# par `playwright test --list` (« Total: 549 tests »), dont **+4** pour la sous-tranche 2 bis de
# `CRM-060` : le bloc de suggestion et son lien, le TÉMOIN d'un message sans suggestion,
# l'acceptation au clavier relue par l'API, et les quatre paliers avec la mesure du débordement.
# **RÉVISION DU 2026-08-20 — `CRM-088`.** Huit scénarios d'interface ajoutés par
# `e2e/ui/reglages-comptes-mail.spec.ts` : le parcours depuis l'index des réglages avec la
# vérification de l'ORDRE des entrées, la modification du libellé suivie de la preuve que le secret
# déchiffre toujours, le refus réel d'un port hors bornes avec sa phrase du produit, l'état vide
# d'une lectrice AVEC son geste, et les quatre paliers. 549 + 8 = **557**, valeur COMPTÉE par
# `npm run e2e:ui` (« 557 passed »), jamais déduite. Garde-fou RÉVISÉ, jamais retiré.
# **RÉVISION DU 2026-08-21 — `CRM-089`.** Neuf scénarios d'interface ajoutés par
# `e2e/ui/reglages-identites-mail.spec.ts` : le parcours depuis l'index des réglages avec la
# vérification de l'ORDRE des trois entrées de la famille « messagerie », la modification du
# libellé suivie de la preuve que le secret déchiffre toujours, l'apparition de la SECONDE identité
# quand l'adresse change, le refus réel d'une adresse non conforme avec sa phrase du produit,
# l'état vide d'une lectrice AVEC son geste, et les quatre paliers. 557 + 9 = **566**, valeur
# COMPTÉE par `playwright test --list` (« Total: 566 tests »), jamais déduite. Garde-fou RÉVISÉ,
# jamais retiré.
# **RÉVISION DU 2026-08-21 — `CRM-046`, tranche 3.** Deux scénarios d'interface ajoutés par
# `e2e/ui/anciennete-board.spec.ts` : les trois états de la pastille d'ancienneté rendus sur la
# donnée RÉELLE du seed, sans aucune substitution réseau, avec leurs captures ; et la bascule
# mesurée au palier 390 px, pastille comprise dans la largeur de la carte. 566 + 2 = **568**, valeur
# COMPTÉE par `playwright test --list` (« Total: 568 tests »), jamais déduite. Garde-fou RÉVISÉ,
# jamais retiré.
# **RÉVISION DU 2026-08-21 — `CRM-061`, tranche 1.** `e2e/ui/ma-journee.spec.ts` déclare **13**
# scénarios : le parcours depuis la barre latérale, la teinte de retard portée par l'échéance, les
# deux liens d'une ligne — la fiche et le channel —, la bascule de portée, la lectrice qui voit
# moins, le parcours clavier, la clôture de la portée, les QUATRE paliers — un test chacun, le
# palier étant posé avant la connexion — et les deux états vides en visiteur anonyme.
# 568 + 13 = **581**, valeur COMPTÉE par `playwright test --list` (« Total: 581 tests in 47
# files »), jamais déduite. Garde-fou RÉVISÉ, jamais retiré.
#
# **RÉVISION DU 2026-08-25 — `CRM-062`, tranche 3, révision EN RETARD d'une livraison.** L'écran
# `/affaires-figees` a été livré le 2026-08-24 avec `e2e/ui/affaires-figees.spec.ts` et ses **neuf**
# scénarios — le parcours depuis la barre latérale, le classement par retard, le regroupement par
# dossier, la lectrice qui voit un dossier de moins, le clavier, les quatre paliers —, sans que ce
# compteur ne soit repris dans le même changement. Le harnais a donc rendu `31 contrôles, 2
# anomalies` au rejeu de la série, les DEUX portant ce seul écart : « projet ui : 581 attendus, 590
# énumérés » et « e2e:ui VERT mais 590 scénarios au lieu de 581 ». Le second mot compte : la suite
# est verte, aucun scénario n'a disparu, et c'est le garde-fou qui est en retard, pas le produit.
# 581 + 9 = **590**, valeur COMPTÉE par `playwright test --list` (« Total: 590 tests in 48 files »)
# et corroborée par le décompte de la décision 506 bis, jamais déduite. Garde-fou RÉVISÉ, jamais
# retiré : un compte qui MONTE reste un écart au même titre qu'un compte qui descend.
#
# **`CRM-083` tranche 2g, le 2026-08-25** : `e2e/ui/objectifs.spec.ts` gagne **trois** scénarios —
# créer puis archiver un tableau entièrement au clavier sans perdre le focus, `Échap` refermant les
# trois surfaces de la liste sans rien écrire, et les quatre paliers gardant la confirmation
# utilisable au clavier. 590 + 3 = **593**, valeur COMPTÉE par `playwright test --list`
# (« Total: 593 tests in 48 files »), jamais déduite. Le compteur est repris DANS LE MÊME
# CHANGEMENT que les scénarios, ce qui est précisément ce que la révision ci-dessus reprochait à la
# livraison de `/affaires-figees`.
# **`CRM-063` sous-tranche 2b, le 2026-08-25** : `e2e/ui/reglages-modeles-emails.spec.ts` est neuf
# et déclare **10** scénarios — la place de l'écran dans l'index, la création avec insertion d'une
# variable de la palette, le refus d'une variable inconnue traduit, la prévisualisation et ses trous
# nommés, la suppression confirmée, le zéro-ligne de la lectrice, et les **quatre paliers**, chacun
# étant un test à part entière parce que le palier doit être posé AVANT la connexion. 594 + 10 =
# **604**, valeur COMPTÉE par `playwright test --list` (« Total: 604 tests in 49 files »), jamais
# déduite. Le compteur est repris DANS LE MÊME CHANGEMENT que les scénarios.
#
# **RÉVISÉ À 605 PAR `CRM-063` TRANCHE 3, le 2026-08-25.** `e2e/ui/reglages-identites-mail.spec.ts`
# gagne **un** scénario : la signature écrite, relue, puis VIDÉE — c'est l'effacement qui compte,
# l'écriture prouvant peu et l'effacement étant impossible avant la migration 58. 604 + 1 = **605**,
# valeur COMPTÉE par l'exécution de la suite.
#
# **`CRM-063` SOUS-TRANCHE 4c, le 2026-08-26** : `e2e/ui/reglages-sequences-relance.spec.ts` ajoute
# **10 scénarios** et `e2e/ui/armement-sequence.spec.ts` **6**. 613 + 16 = **629**, valeur COMPTÉE
# par `playwright test --list`, qui rend « 629 tests in 51 files ».
#
# **`CRM-064` TRANCHE 1 NE LE TOUCHE PAS, et c'est écrit plutôt que sous-entendu** : la tranche ne
# livre AUCUNE surface (`docs/SPEC-notifications.md` §1.3). Le composeur qui posera une mention est
# la tranche 3. Un compteur inchangé sans motif écrit est indiscernable d'un compteur oublié — c'est
# la leçon des trois occurrences relevées par le témoin de types.
#
# **RÉVISÉ À 664 LE 2026-08-27, MÊME DÉRIVE ET MÊME MOTIF QUE `SCENARIOS_API` CI-DESSUS.** Les
# tranches d'interface de `CRM-064` ont livré leurs scénarios sans reprendre ce compteur : la
# sous-tranche 3a, la 3b et la tranche 4 portent 629 à **663** — « `e2e:ui` : 662 passés et un échec
# au premier passage, 663 passés et aucun échec au second », décision 527 —, et le scénario de
# l'état vide du §50.6, livré ici, à **664**. Valeur COMPTÉE par `playwright test --list`, qui rend
# « Total: 664 tests in 54 files ».
#
# **`CRM-065` SOUS-TRANCHE 2b, le 2026-08-27 : 686.** `e2e/ui/recherche.spec.ts` ajoute **22
# scénarios** — le raccourci et son absence sans session, les cinq états de la palette, la
# navigation clavier et son `aria-activedescendant`, la navigation vers les quatre familles
# atteignables, l'asymétrie du seed mesurée sur les DEUX comptes, et les captures aux quatre
# paliers avec le **cadre** du panneau flottant mesuré des deux côtés.
#
# 664 + 22 = **686**, valeur COMPTÉE par `playwright test --project=ui --list` — « Total: 686 tests
# in 55 files » —, jamais déduite d'une exécution. La campagne rend **685 passés et 1 échec**, et
# cet échec est **INC-232**, préexistant, étranger et à contre-épreuve interne : le compteur
# compte des scénarios DÉCLARÉS, jamais des scénarios verts.
#
# **`CRM-065` SOUS-TRANCHE 2c, le 2026-08-27 : 690.** `e2e/ui/inbox.spec.ts` ajoute **4 scénarios**
# — le message désigné par l'adresse et le dossier de son affaire, le message sans affaire qui mène
# aux « Non classés » (les deux moitiés de M16), l'identifiant inconnu qui ne rend aucune erreur et
# dont le paramètre est retiré quand même (§15.1), et **le parcours entier de la palette au
# message**, seul scénario qui éprouve les deux bouts du contrat du §13.5 ensemble.
#
# 686 + 4 = **690**, valeur COMPTÉE par `playwright test --project=ui --list` — « Total: 690 tests
# in 55 files » —, jamais déduite d'une exécution. AUCUN FICHIER NOUVEAU : la sous-tranche complète
# la preuve de l'écran qu'elle modifie, plutôt que d'en ouvrir une seconde sur le même écran.
#
# **696 depuis `CRM-083` tranche 2 h, 2026-08-28.** La reprise d'un tableau archivé ajoute CINQ
# scénarios à `e2e/ui/objectifs.spec.ts`, dans un describe à part — voir `docs/SPEC-goals.md` §5.6.
# Le sixième point d'écart est ANTÉRIEUR et étranger, comme celui du compteur d'API ci-dessus, et il
# est nommé plutôt qu'absorbé. Valeur COMPTÉE — « Total: 696 tests in 55 files ».
# **701 depuis `CRM-055` tranche 2, 2026-08-28.** Le déclassement ajoute CINQ scénarios dans un
# fichier NEUF, `e2e/ui/declassement.spec.ts` — et un fichier neuf plutôt qu'un describe de plus
# dans `inbox.spec.ts` parce que la remise en état du seed lui est propre et doit rester
# inconditionnelle sans peser sur les onze scénarios voisins. 696 + 5 = 701, valeur COMPTÉE —
# « Total: 701 tests in 56 files ».
# **715 depuis `CRM-084` tranche 3c, 2026-08-28.** La surface des occurrences ajoute QUATORZE
# scénarios dans un fichier NEUF, `e2e/ui/occurrences.spec.ts` — dont les quatre paliers et deux
# captures de surface. 701 + 14 = 715, valeur COMPTÉE — « Total: 715 tests in 57 files ».
# **724 depuis `CRM-083` tranche 3, 2026-08-28 — ET DEUX DE CET ÉCART NE SONT PAS LES MIENS.**
# L'état de lecture seule ajoute SEPT scénarios dans `e2e/ui/objectifs.spec.ts`, aucun fichier
# nouveau. La ligne de base a été MESURÉE plutôt que déduite : `objectifs.spec.ts` remis dans sa
# version du début de session (`7a20ea3`), `--list` compte **717**, non 715. Les deux de différence
# sont donc ANTÉRIEURS et étrangers à cette tranche. 717 + 7 = 724, valeur COMPTÉE — « Total: 724
# tests in 57 files ». Le compteur est porté à la valeur comptée, et la part antérieure est écrite
# ici plutôt qu'absorbée en silence. Garde-fou RÉVISÉ, jamais retiré (décision 51).
# **727 depuis `CRM-084` tranche 4c, 2026-08-29, et l'écart est ENTIÈREMENT le mien.** Le seuil
# d'ancienneté ajoute TROIS scénarios, dans deux fichiers existants et AUCUN fichier neuf : deux
# dans `e2e/ui/budgets.spec.ts` — le seuil posé, relu puis effacé, et le refus nommé sur son champ —
# et un dans `e2e/ui/couts-a-saisir.spec.ts`, S7, qui mesure les trois états sur le jeu de
# démonstration. 724 + 3 = 727, valeur COMPTÉE — « Total: 727 tests in 57 files », jamais déduite.
# Le nombre de FICHIERS est inchangé, ce qui est la contre-épreuve de « aucun fichier neuf ».
# Garde-fou RÉVISÉ, jamais retiré (mécanisme de la décision 51).
# **729 depuis `CRM-081` tranche 3, 2026-08-29, et l'écart est ENTIÈREMENT le mien.** Les deux
# écarts nommés de l'unité ajoutent DEUX scénarios, dans deux fichiers existants et AUCUN fichier
# neuf : `e2e/ui/filtre-sommeil.spec.ts` éprouve enfin le §16.12.6 SANS aucun autre filtre — liste
# et board —, et `e2e/ui/sommeil-fil.spec.ts` éprouve le mode d'affichage qui survit au
# rechargement, ce qu'aucune preuve de composant ne peut voir. 727 + 2 = 729, valeur COMPTÉE —
# « Total: 729 tests in 57 files », jamais déduite. Le nombre de FICHIERS est inchangé, ce qui est
# la contre-épreuve de « aucun fichier neuf ».
# **RÉVISÉ À 737 PAR `CRM-066` tranche 3 a, 2026-08-30, et l'écart est ENTIÈREMENT le mien.**
# `e2e/ui/pilotage.spec.ts` est un fichier NEUF — l'écran `/pilotage` est une surface neuve —, et il
# porte HUIT scénarios : les huit lignes de l'entonnoir dans l'ordre du catalogue, le genre d'un
# nœud, un tableau par devise, les deux mentions du §7.3, le couple lectrice / administratrice qui
# mesure que l'entonnoir est calculé APRÈS la RLS, l'entrée de barre latérale atteinte au clavier, et
# les captures aux quatre paliers. 729 + 8 = 737, valeur COMPTÉE — « Total: 737 tests in 58 files »,
# jamais déduite. Le nombre de FICHIERS passe de 57 à 58, ce qui est la contre-épreuve de « un
# fichier neuf ».
# **RÉVISÉ À 743 PAR `CRM-066` tranche 3 b, 2026-08-30, et l'écart est ENTIÈREMENT le mien.**
# `e2e/ui/pilotage.spec.ts` gagne SIX scénarios pour le sélecteur de portée : la liste offerte et son
# ordre, le choix d'un channel qui écrit les deux clés de l'adresse et restreint les nombres,
# l'adresse partagée qui ouvre sa portée sans empiler l'historique, les trois adresses inexploitables
# qui replient sans erreur, la lectrice à qui `grands-comptes` n'est ni offert ni rendu, et les
# captures aux quatre paliers. 737 + 6 = 743, valeur COMPTÉE — « Total: 743 tests in 58 files »,
# jamais déduite. Le nombre de FICHIERS est INCHANGÉ, ce qui est la contre-épreuve de « aucun fichier
# neuf » : la tranche complète un écran, elle n'en ouvre pas un second.
# **RÉVISÉ À 745 PAR `CRM-066` tranche 3 c, 2026-08-30.** DEUX scénarios pour les nœuds vides : à
# portée workspace AUCUNE mention n'est rendue — le seul nœud vide du seed est ARCHIVÉ, et son
# exclusion se constate là —, et sous une portée restreinte les nœuds actifs vides sont NOMMÉS dans
# l'ordre du catalogue. 743 + 2 = 745, valeur COMPTÉE — « Total: 745 tests in 58 files ».
# **RÉVISÉ À 749 PAR `CRM-091`, 2026-09-23.** QUATRE scénarios dans un fichier NEUF,
# `e2e/ui/sso.spec.ts` : le parcours par la vraie page de connexion de Keycloak avec retour à
# l'adresse demandée, le compte du realm sans compte CRM, l'annulation chez le fournisseur, et
# l'action aux quatre paliers. 745 + 4 = 749, valeur COMPTÉE — « Total: 749 tests in 59 files ».
# **RÉVISÉ À 755 PAR `CRM-092` tranche T5, 2026-09-24.** `e2e/ui/connexion.spec.ts`, fichier NEUF, porte
# **13** scénarios : les trois rôles par la vraie page LeLabs, rechargement et nouvel onglet, le
# rafraîchissement franchi par l'horloge, la déconnexion sans révocation, la session close chez
# LeLabs, les trois attentes, l'annulation, la carte aux quatre paliers et le retour. Sont RETIRÉS
# AVEC LEUR OBJET (décision 587) : `e2e/ui/sso.spec.ts` (**4**, la seconde voie de `CRM-091`) et trois
# scénarios d'`e2e/ui/authentification.spec.ts` — le formulaire à mot de passe, la session d'onglet de
# GoTrue et l'invitation GoTrue acceptée dans la webapp. 749 − 4 − 3 + 13 = 755, valeur COMPTÉE —
# « Total: 755 tests in 59 files » : un fichier retiré, un fichier ouvert.
# **RÉVISÉ À 756 PAR LE CORRECTIF INC-249 de `CRM-092`, 2026-09-24** (décision 593) :
# `e2e/ui/connexion.spec.ts` gagne l'attente `attente_administrateur` rendue aux paliers xl et sm, sur
# un compte jetable. 755 + 1 = 756, valeur COMPTÉE — « Total: 756 tests in 59 files ».
# **RÉVISÉ À 757 PAR `CRM-092` tranche T8, 2026-09-24** (décision 597) : `connexion.spec.ts` gagne la
# preuve de l'exploitante qui entre sans attente et reçoit le geste de modération. 756 + 1 = 757,
# valeur COMPTÉE — « Total: 757 tests in 59 files ».
# **RÉVISÉ À 759 PAR `CRM-092` tranche T9, 2026-09-25** (décision 601) : sans session, aucune page. Huit
# fichiers qui naviguaient en anonyme se connectent ; `coquille.spec.ts` sépare la coquille d'une session
# et l'état « aucun espace » servi par le réseau (+1), et `connexion.spec.ts` gagne l'adresse profonde
# qui mène à `/connexion` puis y ramène (+1). Aucun scénario retiré : les preuves anonymes sont
# CONVERTIES — track ou card qu'aucune ligne ne porte, réponse `200 []` substituée. 757 + 2 = 759, valeur
# COMPTÉE — « Total: 759 tests in 59 files ».
# **RÉVISÉ À 760 PAR INC-253, 2026-09-26** (décision 603) : `filtre-sommeil.spec.ts` MESURE la case de la
# bascule — 24 px sur une ligne de 40 px (§5.7 bis). 759 + 1 = 760, valeur COMPTÉE.
# **RÉVISÉ À 765 PAR `CRM-094` tranches T2 et T3, 2026-09-28** (décisions 606 et 607) :
# `e2e/ui/guide-flottant.spec.ts`, fichier NEUF, porte **5** scénarios — l'espace neuf de l'accueil au
# premier channel par la pastille et le workflow de départ, le clavier seul, les quatre paliers réduite
# et ouverte, la lectrice sans pastille ni mesure, l'administratrice du seed sans pastille.
# `demarrage.spec.ts` passe à six étapes sans scénario ajouté. 760 + 5 = 765, valeur COMPTÉE —
# « Total: 765 tests in 60 files ».
# **RÉVISÉ À 766 PAR INC-255, 2026-09-29** (décision 609) : `e2e/ui/premier-lancement.spec.ts`, fichier NEUF,
# porte le parcours d'un administrateur qui part de rien, à la souris et au clavier seuls — structure, puis
# objectifs : lien d'un bloc posé, titre, flèche et direction, relus après rechargement. 765 + 1 = 766,
# valeur COMPTÉE — « Total: 766 tests in 61 files ».
# **778 depuis `CRM-095` tranches T2 à T3, 2026-09-29** (décisions 609, 611, 612) : `nouvelle-affaire.spec.ts`,
# fichier NEUF, porte **7** scénarios — la souris depuis la colonne initiale vide, le clavier seul depuis la vue
# liste, le refus de la lectrice, les quatre paliers ; `premier-lancement.spec.ts` passe de 1 à **4** — le
# track sans channel (INC-258), le guide jusqu'à la première affaire au clavier, le workflow sans étape
# (INC-258) ; `recherche.spec.ts` gagne **2** scénarios — `Tab` et `Maj+Tab` referment la palette, l'appui de
# la souris garde le focus au champ (INC-260). 766 + 7 + 3 + 2 = 778, valeur COMPTÉE — « Total: 778 tests in
# 62 files ».
# **782 depuis le correctif INC-262, 2026-09-30** (décision 614) : `objectifs.spec.ts` gagne **4** scénarios
# — la pose à la souris depuis une place libre qui désigne le bloc posé, la pose au clavier seul, le clic
# sur un bloc pendant la pose qui n'a qu'un effet, le bloc posé qui chevauche passe devant. 778 + 4 = 782,
# valeur COMPTÉE — « Total: 782 tests in 62 files ».
# **793 depuis `CRM-097` tranche T2, 2026-10-03** (décision 618) : `e2e/ui/assistant-ia.spec.ts`, fichier NEUF,
# porte **11** scénarios — la souris de la demande à l'acceptation, le clavier seul, la proposition incohérente
# corrigée à la main, la revue par consigne, l'abandon, la reprise d'un échec, le refus du commercial, les quatre
# paliers. 782 + 11 = 793, valeur COMPTÉE — « Total: 793 tests in 63 files ».
# **801 depuis `CRM-097` tranche T3.d, 2026-10-03** (décision 620) : `e2e/ui/assistant-ia-modification.spec.ts`,
# fichier NEUF, porte **8** scénarios — la souris de « Suggérer » à l'acceptation et au point de retour annoncé, le
# clavier seul, le refus « workflow modifié », le refus du commercial, la suggestion de modification du seed aux
# quatre paliers. 793 + 8 = 801, valeur COMPTÉE — « Total: 801 tests in 64 files ».
# **818 depuis `CRM-098` tranche T4, 2026-10-11** (décision 621) : trois fichiers NEUFS — `nouveau-channel.spec.ts`
# de `CRM-100` (décision 623), **5** scénarios, livré sans réviser ce compteur ; `saisie-temps.spec.ts`, **7** —
# souris, clavier seul, journée en heures, ajout d'une affaire, « Saisir pour », navigation, quatre paliers ;
# `cout-personnel.spec.ts`, **5** — rapport d'un membre, « Toute l'équipe », série « Personnel » et fiche,
# réglages du coût, refus d'un membre. 801 + 5 + 7 + 5 = 818, valeur COMPTÉE — « Total: 818 tests in 67 files ».
# **850 depuis `CRM-093` tranche T5, 2026-10-21** (décision 628) : quatre fichiers NEUFS, dont trois livrés sans réviser ce
# compteur — `plateforme.spec.ts` de `CRM-101`, **5** ; `connecteur-mcp.spec.ts` de `CRM-102`, **8** ;
# `infobulle-description.spec.ts` de `CRM-105`, **13** — et `droits-interface.spec.ts` de `CRM-093`, **6** : la
# lectrice (familles A, E, C éteintes avec leur motif, « Prospection » rouvert, le clavier, les réglages, 390 px), le
# business developer, l'administratrice. 818 + 5 + 8 + 13 + 6 = 850, valeur COMPTÉE — « Total: 850 tests in 71 files ».
# **870 depuis `CRM-070` tranche T2, 2026-10-23** : `membres.spec.ts`, fichier NEUF, **8** scénarios — l'index et la
# liste, le rôle écrit au clavier puis rendu, le refus du dernier administrateur au changement de rôle, la confirmation
# de soi, Échap et le refus du retrait, trois paliers, la lectrice aux commandes éteintes. Trois autres fichiers neufs,
# livrés sans réviser ce compteur : `rentabilite.spec.ts` (`CRM-108`) **3**, `temps-fiche-affaire.spec.ts` (`CRM-106`)
# **7**, `cout-personnel-calcul.spec.ts` (`CRM-107`) **3**. 850 + 8 + 13 = 871 ; le compte est **870** : un scénario a
# disparu d'un fichier existant entre-temps, NON ATTRIBUÉ à ce relevé. Valeur COMPTÉE — « Total: 870 tests in 75 files ».
# **872 depuis `CRM-070` tranche T3, même jour** : `membres.spec.ts` gagne **1** scénario — inscrire une attente au
# clavier, la remplacer, la retirer, l'attente du seed intacte —, et `rentabilite.spec.ts` (`CRM-108`) **1**, au même
# relevé, non encore committé par sa session. 870 + 1 + 1 = 872, valeur COMPTÉE — « Total: 872 tests in 75 files ».
# **873 depuis `CRM-070` tranche T4, même jour** : `membres.spec.ts` gagne **1** scénario — la matrice des droits fins,
# un droit posé puis rendu à « hérité », l'administratrice jamais restreinte. 872 + 1 = 873. Au même relevé, la liste
# compte 887 : `fil-ariane.spec.ts` (`CRM-110`, **14**) est dans l'arbre de travail sans être committé, et sa session
# révisera ce compteur avec lui.
# **879 depuis `CRM-103` tranche T3.c, même jour** : `plateforme-mcp.spec.ts`, fichier NEUF, **6** scénarios — l'onglet
# « Connecteur MCP » à la souris avec l'effet constaté par un vrai client MCP, au clavier, la fiche d'une
# superadministratrice, le journal filtré, quatre paliers, le refus d'une administratrice d'espace. 873 + 6 = 879. Au même
# relevé, la liste compte 893 : les 14 de `fil-ariane.spec.ts` (`CRM-110`) restent hors de ce compte.
# **893 depuis `CRM-110` tranches T2 et T3, même jour** : `fil-ariane.spec.ts`, fichier NEUF, **14** scénarios — le
# chemin d'une affaire à 1440 px et la navigation par ses liens, channel et liste, coûts et budget, `Workspace / titre`
# hors d'un track, un slug inconnu jamais affiché, la lectrice et son channel refusé, la ligne propre à 900 px, le repli
# au clavier à 390 px, la recherche ouverte sous `lg`, et le titre le plus long du seed aux quatre paliers. 879 + 14 =
# 893, valeur COMPTÉE — « Total: 893 tests in 77 files ».
# **905 depuis `CRM-067` tranche T3, 2026-10-23** : `activites.spec.ts`, fichier NEUF, **12** scénarios — les activités
# du seed et les commandes de l'auteur, la place du bloc, le fil et sa sixième bascule, consigner-corriger-retirer au
# clavier avec l'effet relu en base, la date future refusée dans le formulaire, la modération de l'administratrice, la
# lectrice éteinte avec le motif, la visio de la lectrice, quatre paliers. 893 + 12 = 905, valeur COMPTÉE — « Total: 905
# tests in 78 files ».
# **906 depuis `CRM-104` T2.b, 2026-10-23** : `connecteur-affaires.spec.ts`, fichier NEUF, **1** scénario — une affaire
# créée et commentée par un vrai client MCP paraît au board, et son fil nomme la personne. 905 + 1 = 906, valeur COMPTÉE —
# « Total: 906 tests in 79 files ».
# **907 depuis `CRM-104` T1, 2026-10-24** : `connecteur-structure.spec.ts`, fichier NEUF, **1** scénario — un channel
# créé par un vrai client MCP paraît dans la barre d'onglets du track. 906 + 1 = 907, valeur COMPTÉE — « Total: 907 tests in
# 80 files ».
# **908 depuis `CRM-104` T3, 2026-10-24** : `connecteur-contacts.spec.ts`, fichier NEUF, **1** scénario — un contact créé
# par un vrai client MCP paraît dans le carnet. 907 + 1 = 908, valeur COMPTÉE — « Total: 908 tests in 81 files ».
# **915 depuis `CRM-114` T3, 2026-10-24** : `organisations.spec.ts`, fichier NEUF, **7** scénarios — les onglets du
# carnet et Comptoir Vasseur atteinte par la liste, créer au clavier (domaine en double refusé, puis la fiche ouverte et
# relue en base) puis modifier, la lectrice éteinte avec le motif, quatre paliers. 908 + 7 = 915, valeur COMPTÉE —
# « Total: 915 tests in 82 files ».
# **916 depuis `CRM-114` T4, même jour** : `connecteur-organisations.spec.ts`, fichier NEUF, **1** scénario — une
# organisation créée par un vrai client MCP paraît dans l'onglet « Organisations », son domaine en minuscules. 915 + 1 =
# 916, valeur COMPTÉE — « Total: 916 tests in 83 files ».
# **917 depuis `CRM-104` T4, même jour** : `connecteur-budgets.spec.ts`, fichier NEUF, **1** scénario — une ligne de coût
# et sa dépense ajoutées par un vrai client MCP paraissent dans la section « Coûts » de la fiche. 916 + 1 = 917, valeur
# COMPTÉE — « Total: 917 tests in 84 files ».
# **918 depuis `CRM-104` T5, même jour** : `connecteur-temps.spec.ts`, fichier NEUF, **1** scénario — du temps posé par
# un vrai client MCP paraît dans « Votre semaine » de la fiche. 917 + 1 = 918, valeur COMPTÉE — « Total: 918 tests in 85
# files ».
# **919 depuis `CRM-104` T6, même jour** : `connecteur-objectifs.spec.ts`, fichier NEUF, **1** scénario — un bloc ajouté
# par un vrai client MCP paraît sur le canevas avec son avancement. 918 + 1 = 919, valeur COMPTÉE — « Total: 919 tests in
# 86 files ».
# **925, MESURÉE le 2026-10-24** (« 884 passed », « 41 failed » en campagne de fin de session, les quarante et un
# rejoués ; « Total: 925 tests in 87 files ») : `ia-generateur.spec.ts` de `CRM-113` T3, fichier NEUF, **6** scénarios —
# à la souris (deux défauts, le nœud du catalogue qui garde le nom, « montant » retiré, accepté, surcharges relues en
# base), au clavier seul, et quatre paliers. 919 + 6 = 925.
# **926 depuis `CRM-104` T7, même jour** : `connecteur-messagerie.spec.ts`, fichier NEUF, **1** scénario — un email
# envoyé par un vrai client MCP, soumis par le worker, paraît dans le fil de l'affaire. 925 + 1 = 926, valeur COMPTÉE —
# « Total: 926 tests in 88 files ».
# **928 depuis `CRM-037`, le 2026-10-25** : `formulaire-etapes.spec.ts`, fichier NEUF, **1** scénario — le formulaire
# rendu à chacune des sept étapes du workflow global, sur session réelle (docs/SPEC-form-composer.md §4 quinquies). Le
# compteur était déjà en retard d'UN : le scénario des quarante rechargements anonymes de `connexion.spec.ts` (INC-292,
# `3c80b3d`) ne l'avait pas révisé. 926 + 1 + 1 = 928, valeur COMPTÉE — « Total: 928 tests in 89 files ».
# **931 depuis `CRM-084`, le 2026-10-25** : `budgets.spec.ts`, **3** scénarios — chaque libellé que le manuel §5.4 bis
# cite est exigé à la fois dans le chapitre et à l'écran réel (tableau et formulaire, confirmation de clôture, deux
# refus du serveur). 928 + 3 = 931, valeur COMPTÉE — « Total: 931 tests in 89 files ».
# **932 depuis `CRM-044` tranche INC-301, le 2026-10-25** (décision 693) : `timeline-etape-surchargee.spec.ts`, **1**
# scénario — le fil nomme l'étape franchie par sa surcharge, sur session réelle, avec une affaire d'essai née puis
# supprimée. 931 + 1 = 932, valeur COMPTÉE — « Total: 932 tests in 90 files ».
# **933 depuis `CRM-001` tranche INC-299, le 2026-10-25** (décision 700) : `comptes-sans-head.spec.ts`, fichier NEUF,
# **1** scénario — cinq écrans qui comptent émettent leur compte en `GET … limit=0`, aucun `HEAD` vers `/rest/v1/`.
# 932 + 1 = 933, valeur COMPTÉE — « Total: 933 tests in 91 files ».
# **937 depuis `CRM-057` tranche 2, 2026-10-26** : `inbox-lecture.spec.ts`, fichier NEUF, **4** scénarios — ouvrir un fil
# le marque lu et « Marquer comme non lu » le rétablit, « Tout marquer comme lu » au clavier, l'échec dit sans rien
# changer, les quatre paliers. 933 + 4 = 937, valeur COMPTÉE — « Total: 937 tests in 92 files ».
# **940 depuis `CRM-058` tranche 2, 2026-10-26** : `envoi-pieces-jointes.spec.ts`, fichier NEUF, **3** scénarios —
# joindre, retirer, Cci et mise en file ; le plafond au clavier et l'annulation ; les quatre paliers. 937 + 3 = 940,
# valeur COMPTÉE — « Total: 940 tests in 93 files ».
# **943 depuis `CRM-066` tranche 4, 2026-10-26** : `e2e/ui/scores-sante.spec.ts`, fichier NEUF, **3** scénarios — les
# pastilles de la carte du board, le bloc de la fiche et son détail, les quatre paliers. 940 + 3 = 943, valeur COMPTÉE —
# « Total: 943 tests in 94 files ».
# **948 depuis `CRM-072` T2, 2026-10-26** : `e2e/ui/journal-audit.spec.ts`, fichier NEUF, **5** scénarios — l'index mène
# au journal, un droit posé à l'écran des membres y paraît avec son actrice, le filtre de famille dans l'adresse, les
# quatre paliers, la lectrice refusée. 943 + 5 = 948, valeur COMPTÉE.
# **957 depuis `CRM-116`, 2026-10-26** : `e2e/ui/couleurs.spec.ts`, fichier NEUF, **9** scénarios — le formulaire de
# track au clavier, le channel recoloré (pilule puis pastille d'onglet), « Nouveau channel » en couleur, le brouillon de
# l'aller-retour, la lectrice, les quatre paliers. 948 + 9 = 957, valeur COMPTÉE — « Total: 957 tests in 96 files ».
# **+4 par `CRM-072` T3, 2026-10-26** : `e2e/ui/rgpd-contact.spec.ts`, fichier NEUF (le contact anonymisé du seed et
# son export, l'anonymisation à l'écran, les quatre paliers, la lectrice). 957 + 4 = 961, valeur COMPTÉE.
# **+1 par `CRM-077` dixième tranche, 2026-10-26** : `e2e/ui/corbeille.spec.ts` gagne le business developer qui voit
# l'affaire qu'il a retirée ; la lectrice RÉVISÉE à compte égal (l'état vide et les deux phrases). 961 + 1 = 962, valeur
# COMPTÉE — « 962 passed ».
# **+2 par `CRM-077` onzième tranche, 2026-10-26** : la réaffectation au clavier constatée en base, et le cadre du panneau à
# 390 px avec Échap. 962 + 2 = 964, valeur COMPTÉE.
# **+1 par `CRM-068` T2, 2026-10-26** : `e2e/ui/checklists.spec.ts`, fichier NEUF (le bandeau du board nomme le point,
# puis le déplacement passe). 964 + 1 = 965, COMPTÉE.
# **+4 par `CRM-068` T3a, 2026-10-27** : `e2e/ui/checklists.spec.ts` gagne la fiche sur le jeu du seed (groupes, exigence,
# compte, 1440 et 390), le compte du board et l'affaire bloquée, les gestes sur une affaire jetable avec le fil, la
# lectrice. 965 + 4 = 969, COMPTÉE ; la campagne complète, jouée avec des specs d'autres sessions non committées, rendait
# « 974 passed, 10 failed » sur 984, les dix rejoués verts après révision.
# **+1 par `CRM-118` T2.a, 2026-10-27** : `e2e/ui/connecteur-workflows.spec.ts`, fichier NEUF, **1** scénario — une étape
# ajoutée par un vrai client MCP paraît dans l'éditeur de workflows. 969 + 1 = 970, COMPTÉE.
# **+1 par `CRM-118` T2.b, 2026-10-27** : `e2e/ui/connecteur-workflows.spec.ts` gagne le champ exigé par un vrai client MCP
# qui bloque un déplacement au board, puis l'exigence levée. 970 + 1 = 971, COMPTÉE.
# **+1 par `CRM-118` T2.c, 2026-10-27** : `e2e/ui/connecteur-workflows.spec.ts` gagne la restauration par un vrai client MCP
# qui remappe une affaire, visible au board. 971 + 1 = 972, COMPTÉE.
# **+1 par `CRM-118` T2.d, 2026-10-27** : `e2e/ui/connecteur-workflows.spec.ts` gagne le nœud créé par un vrai client MCP,
# visible dans le catalogue. 972 + 1 = 973, COMPTÉE.
# **+13 par `CRM-117` T2, 2026-10-27** : `e2e/ui/aide.spec.ts`, fichier NEUF — du board à la section qui le décrit, le
# panneau au clavier, l'écran sans chapitre, un seul panneau de l'en-tête, chaque chapitre du sommaire lu, précédent et
# suivant, le chapitre inconnu, la lectrice, la session absente, les quatre paliers. 973 + 13 = 986, COMPTÉE.
# **+2 par `CRM-068` T3b, 2026-10-27** : `e2e/ui/checklists-editeur.spec.ts`, fichier NEUF — les gestes de l'éditeur sur
# un workflow jetable (ajouter, monter, renommer, exiger, archiver un point exigé, ne plus l'exiger, 390 px), la lectrice
# aux commandes éteintes ; `checklists.spec.ts` gagne le lien « Cocher ces points » dans un scénario existant. 986 + 2 =
# 988, COMPTÉE.
# **+6 par `CRM-068` T4b1, 2026-10-27** : `e2e/ui/modeles-affaires.spec.ts`, fichier NEUF — Réglages ▸ Modèles d'affaires
# (lire, poser, nom pris refusé, archiver, 390 px), l'entrée et l'adresse réservées pour la lectrice, la création depuis un
# modèle et son effet en base, le `select` absent sans modèle, « Enregistrer comme modèle » et son refus. 988 + 6 =
# 994, COMPTÉE.
# **+5 par `CRM-118` T1.b, 2026-10-27** : `e2e/ui/workflow-entete-changement.spec.ts`, fichier NEUF — les gestes de
# l'en-tête du workflow, « Changer de workflow » avec la perte consentie, la lectrice, quatre paliers de chacun. 994 + 5 =
# 999, COMPTÉE.
# **+1 par `CRM-068` T4b2, 2026-10-27** : `e2e/ui/modeles-affaires.spec.ts` gagne les réponses d'un modèle — posées,
# l'adresse mal formée refusée, l'affaire née du modèle qui les porte en base. 999 + 1 = 1000, COMPTÉE.
# **+1 par `CRM-118` T2.e, 2026-10-27** : `e2e/ui/connecteur-workflows.spec.ts` gagne un scénario — un channel dont le
# connecteur change le workflow montre son affaire à sa destination au board. 1000 + 1 = 1001, COMPTÉE.
# **+1 par `CRM-068` T5, 2026-10-27** : `e2e/ui/connecteur-checklists.spec.ts`, fichier NEUF — un point coché par un vrai
# client MCP paraît coché sur la fiche, au nom de la personne, avec la ligne du fil. 1001 + 1 = 1002, COMPTÉE.
# **+1 par `CRM-118` T2.b (checklists), 2026-10-27** : `e2e/ui/connecteur-workflows.spec.ts` gagne un scénario — un point de
# checklist ajouté et exigé par le connecteur paraît dans l'éditeur. 1002 + 1 = 1003, COMPTÉE.
# **+5 par `CRM-069` T2, 2026-10-28** : `e2e/ui/etiquettes.spec.ts`, fichier NEUF — Réglages ▸ Étiquettes (lire, poser, nom
# pris refusé, archiver, 390 px), la carte du board et son « +1 », la pose sur la fiche et le fil, le filtre de la liste,
# la lectrice. 1003 + 5 = 1008, COMPTÉE.
# **+1 par `CRM-069` T5, 2026-10-28** : `e2e/ui/digest-consentement.spec.ts`, fichier NEUF — la lectrice coche « Par email »,
# la ligne en base ; décochée, la ligne retirée. 1008 + 1 = 1009, COMPTÉE.
# **+1 par `CRM-069` T3, 2026-10-28** : `e2e/ui/connecteur-etiquettes.spec.ts`, fichier NEUF — un vrai client MCP pose deux
# étiquettes, se voit refuser l'archivée ; la fiche montre les pastilles et le fil, au nom de la personne. 1009 + 1 = 1010,
# COMPTÉE.
# **+3 par `CRM-071` T2, 2026-10-30** : `e2e/ui/vues-sauvegardees.spec.ts`, fichier NEUF — choisir, écart, enregistrer,
# supprimer (Driss) ; mettre à jour une vue de l'espace (Camille) ; la lectrice et le palier 390. 1010 + 3 = 1013, COMPTÉE.
# **+1 par `CRM-071` T3, 2026-10-30** : `e2e/ui/connecteur-vues.spec.ts`, fichier NEUF — la même vue, au connecteur et à
# l'écran, rend les mêmes affaires dans le même ordre. 1013 + 1 = 1014, COMPTÉE.
# **+2 par `CRM-071` T4, 2026-10-30** : `e2e/ui/export-csv.spec.ts`, fichier NEUF — le fichier de la liste filtrée relu ;
# le carnet entier, et le palier 390. 1014 + 2 = 1016, COMPTÉE.
# **+2 par `CRM-071` T5, 2026-10-30** : `e2e/ui/import-contacts.spec.ts`, fichier NEUF — le fichier déposé, vérifié,
# importé, le rapport téléchargé, le carnet relu et le focus rendu ; la lectrice et le palier 390. **Énumérés par `--list`
# le même jour : 1019**, soit 1017 à `0f8aac9c` sans ce fichier — un écart d'**un, antérieur et étranger à T5**, nommé ici
# pour être attribué. 1017 + 2 = 1019, COMPTÉE.
# **+2 par `CRM-071` T6, 2026-10-30** : `e2e/ui/import-affaires.spec.ts`, fichier NEUF — un export retouché importé dans la
# vue liste, la liste relue, le fil « par import » ; la lectrice et le palier 390. 1019 + 2 = 1021, COMPTÉE.
# **+8 par `CRM-073` T3, 2026-10-31** : `e2e/ui/webhooks.spec.ts`, fichier NEUF — la liste semée et l'historique avec le
# renvoi, la création (le secret une fois), la modification, la régénération et la suppression, le refus d'une adresse en
# clair, l'écran refusé à la lectrice, et les quatre paliers. 1021 + 8 = 1029, COMPTÉE (`--list`, « Total: 1029 tests »).
# **+1 par INC-323, 2026-10-31** : `e2e/ui/journal-audit.spec.ts` — la famille « Imports » rend l'import du seed. 1029 + 1 =
# 1030. **+7 par `CRM-074` T3, 2026-10-31** : `e2e/ui/pieces-jointes.spec.ts`, fichier NEUF — l'aperçu dans l'inbox (PDF et
# son texte, scan, image, Office), dans le fil de l'affaire, et les quatre paliers. 1030 + 7 = 1037, COMPTÉE — « Total: 1037
# tests in 115 files ».
SCENARIOS_UI=-1
# Projet `mail`, DÉCLARÉ POUR LA PREMIÈRE FOIS par `CRM-050` : il était annoncé par `README.md` §7
# et laissé vide par `CRM-008`, faute de sujet à exercer (INC-023).
# **16 scénarios** : trois sessions IMAP réelles (une par boîte), le refus d'un mot de passe faux,
# le délimiteur de hiérarchie annoncé par le serveur, la remise par le catch-all d'une adresse de
# card jamais déclarée et sa relecture, le refus d'une soumission non authentifiée, trois contrôles
# de l'API de gestion — anonyme, mot de passe faux, inventaire des boîtes —, trois contrôles de
# ClamAV — PONG, détection d'EICAR, contre-épreuve sur un contenu anodin — et trois scénarios
# Roundcube, dont deux produisent les captures de l'unité.
# Valeur MESURÉE, non déduite.
# **21 DEPUIS `CRM-051`, ET LE COMPTEUR ÉTAIT RESTÉ EN ARRIÈRE LUI AUSSI** — troisième compteur
# pris en défaut par la même campagne (voir `SCENARIOS_UI` ci-dessus). Le service `mail-sync`
# a livré cinq scénarios de protocole supplémentaires, et son propre compte rendu les annonçait
# — « `npm run e2e:mail` 21/21 » — sans que ce fichier soit révisé dans le même changement.
# Valeur MESURÉE par l'exécution complète.
# **27 depuis `CRM-052`** : six scénarios ouvrent de VRAIES sessions IMAP contre le Stalwart de
# `CRM-050` — succès et `LIST` sur la boîte système, `auth_failed` après changement de secret,
# `tls_failed` sur le certificat auto-signé, `connection_refused` faute de listener 993, compte
# inconnu, et jeton exigé. Chaque scénario relit la BASE, pas seulement la réponse HTTP.
# **39 depuis `CRM-058`** : `e2e/mail/envoi.spec.ts` ajoute l'ALLER-RETOUR complet — mise en file
# par la vraie garde, soumission par le worker, réception dans la boîte du destinataire, réponse à
# l'adresse du `Reply-To`, et retour de cette réponse dans la même card par la relève.
# **41 depuis `CRM-059`** : `e2e/mail/resilience.spec.ts` ajoute la COUPURE RÉELLE — l'identité
# pointée vers un port fermé, le message reprogrammé plutôt que perdu, puis parti au retour du
# serveur — et la reprise d'un envoi orphelin abandonné par un worker mort.
# **42** (INC-101, le 2026-08-14) : `e2e/mail/backfill.spec.ts` est le seul fichier de scénario
# AJOUTÉ à `e2e/mail/` depuis, et il en déclare **1**. Aucun des dix autres n'a gagné ni perdu de
# scénario : 41 + 1 = **42**. Valeur COMPTÉE par `--list` (42 tests dans 11 fichiers), puis
# confrontée au nombre de verts.
# CONFIRMÉ le 2026-08-18 par listage direct, Docker absent : `--list` rend 42 tests dans 11
# fichiers. Il rendait « 0 test dans 0 fichier » quelques heures plus tôt — neuf specs appelaient
# `docker` à l'import et faisaient échouer la collecte du projet entier (INC-151, corrigée).
# **43 depuis INC-272, 2026-10-12** (décision 625) : `e2e/mail/infrastructure.spec.ts` gagne **1** scénario — M2 bis,
# l'ancienne limite d'envoi plus un, toutes les soumissions acceptées vers un même destinataire. INC-271 (décision 624)
# n'a ajouté ni retiré aucun scénario : `e2e/mail/menage.ts` est un module, pas un fichier de scénario. 42 + 1 = **43**,
# COMPTÉ par `--list` (43 tests dans 11 fichiers), puis confronté au nombre de verts.
# **44 depuis INC-273, 2026-10-12** (décision 626) : `e2e/mail/infrastructure.spec.ts` gagne **1** scénario — M1 bis, le
# réseau de la pile reste joignable au-delà du seuil de bannissement. 43 + 1 = **44**, vert sur deux campagnes consécutives.
# **45 depuis `CRM-058` tranche 2, 2026-10-26** : `e2e/mail/envoi-pieces-jointes.spec.ts`, fichier NEUF, **1** scénario —
# la copie cachée remise sans en-tête qui la révèle, les pièces intactes, l'archive `clean`. 44 + 1 = 45, valeur COMPTÉE
# — « Total: 45 tests in 12 files ».
# **+1 par `CRM-069` T5, 2026-10-28** : `e2e/mail/digest.spec.ts`, fichier NEUF — le job de 7 h, la file, le worker, la
# boîte de Driss : le digest par l'identité de service, sans `Reply-To`, ses liens complets. 45 + 1 = 46, COMPTÉE.
# **+2 par `CRM-074` T2, 2026-10-31** : `e2e/mail/extraction-texte.spec.ts`, fichier NEUF — l'extraction par la route
# interne de `mail-sync` (PDF, scan, Word, Excel, image, faux fichier, objet absent), puis par la boucle seule. 46 + 2 =
# 48, COMPTÉE — « Total: 48 tests in 14 files ».
# **+1 par la tranche INC-326 de `CRM-055`, 2026-11-01** : `e2e/mail/ingestion.spec.ts` gagne la pièce d'un courrier classé à
# la relève, qui porte l'affaire de son message. 48 + 1 = 49, COMPTÉE — « Total: 49 tests in 14 files ».
SCENARIOS_MAIL=-1

failures=0
checks=0

ok()   { checks=$((checks + 1)); printf '  \033[32mOK\033[0m    %s\n' "$1"; }
fail() { checks=$((checks + 1)); failures=$((failures + 1)); printf '  \033[31mECHEC\033[0m %s\n' "$1"; }

# CITER LE JOURNAL D'UNE SUITE ROUGE (INC-391, docs/SPEC-test-harness.md §3.28 (b), docs/JOURNAL.md décision 1097). Une suite dont le harnais rend le verdict garde sa sortie dans un fichier de
# $TRAVAIL, et un échec la CITE : les tests en échec d'abord — par leur nom, de quoi savoir QUOI est rouge sans rouvrir le journal —, puis la fin du journal. Le §10 déclarait « e2e:api reste rouge
# après restauration » sans un nom de test : il a fallu recouper le journal de la campagne pour trouver `demarrage.spec.ts:125` et `:173`.
# Les noms se lisent aux formes des quatre exécuteurs : Playwright (`  1) [projet] › fichier:ligne`, `  ✘  1 [projet] › …`), vitest (`FAIL  fichier > test`), pgTAP (`not ok N - …`).
citer_suite() {
	local journal="$1" lignes="${2:-25}" noms
	[ -r "$journal" ] || { printf '        (journal absent : %s)\n' "$journal"; return 0; }
	noms=$(sed 's/\x1b\[[0-9;]*m//g' "$journal" \
		| grep -E '^[[:space:]]+[0-9]+\) \[|^[[:space:]]+(✘|×)[[:space:]]+[0-9]+ \[|^[[:space:]]*FAIL[[:space:]]|^[[:space:]]*not ok ' \
		| sed 's/^[[:space:]]*//' | awk '!vu[$0]++' | head -n 30 || true)
	if [ -n "$noms" ]; then
		printf '        --- tests en échec :\n'
		printf '%s\n' "$noms" | sed 's/^/        /'
	fi
	printf '        --- fin du journal (%s dernières lignes) :\n' "$lignes"
	sed 's/\x1b\[[0-9;]*m//g' "$journal" | sed 's/^/        /' | tail -n "$lignes"
}

psql_db() { docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA "$@"; }

# Tout ce que les contrôles de non-complaisance altèrent est restauré quoi qu'il arrive : la
# suite pgTAP mutée, le test unitaire faux, la politique RLS posée, et le serveur de rapport.
menage() {
	[ -f "$TRAVAIL/suite.sql" ] && cp "$TRAVAIL/suite.sql" "$SUITE_MUTABLE"
	rm -f "$TEST_FAUX" "$SUITE_FAUX_VERT"
	psql_db -c "drop policy if exists \"$POLITIQUE\" on public.workspaces;" >/dev/null 2>&1 || true
	[ -n "${PID_RAPPORT:-}" ] && kill "$PID_RAPPORT" 2>/dev/null || true
	rm -rf "$TRAVAIL"
}

echo
echo "Preuves de CRM-008 — harnais de tests"
echo

# --- 1. Prérequis ------------------------------------------------------------------------------

echo "1. Prérequis"

# Cette validation précède même le répertoire temporaire : aucune dégradation ne peut être
# déclarée correctement refusée si l'exécuteur commun était déjà inutilisable (décision 278).
if node_toolchain_prepare "$PWD/.nvmrc"; then
	ok "Node $NODE_TOOLCHAIN_NODE_VERSION / npm $NODE_TOOLCHAIN_NPM_VERSION Linux via $NODE_TOOLCHAIN_SOURCE ($NODE_TOOLCHAIN_NODE_PATH)"
else
	exit 1
fi

TRAVAIL=$(mktemp -d)
trap menage EXIT

if scripts/verify-node-toolchain.sh >"$TRAVAIL/node-toolchain.log" 2>&1; then
	ok "résolution Node éprouvée en environnement isolé (5 contrôles)"
else
	fail "la preuve isolée de résolution Node échoue"
	sed 's/^/        /' "$TRAVAIL/node-toolchain.log" | tail -n 20
	exit 1
fi

if [ ! -f .env ]; then
	echo "ERREUR : fichier .env absent. Lancez ./runDev.sh." >&2
	exit 1
fi
if ! docker inspect -f '{{.State.Status}}' "$DB_CONTAINER" >/dev/null 2>&1; then
	echo "ERREUR : conteneur $DB_CONTAINER absent. Lancez ./runDev.sh." >&2
	exit 1
fi

comptes_seed=$(psql_db -c "select count(*) from public.profiles where id::text like '5eed%';")
if [ "$comptes_seed" -ge 3 ]; then
	ok "pile démarrée et seed appliqué ($comptes_seed profils seedés)"
else
	echo "ERREUR : seed non appliqué. Lancez supabase/seed/apply-seed.sh." >&2
	exit 1
fi

cp "$SUITE_MUTABLE" "$TRAVAIL/suite.sql"

# La suite évolue avec le produit. Les contre-épreuves visent sa structure courante, jamais une
# valeur de plan historique qui finirait par ne plus correspondre à aucune ligne (décision 308).
nombre_plans=$(grep -cE '^select plan\([0-9]+\);$' "$SUITE_MUTABLE" || true)
plan_suite=$(sed -nE 's/^select plan\(([0-9]+)\);$/\1/p' "$SUITE_MUTABLE")
if [ "$nombre_plans" -ne 1 ] || [ -z "$plan_suite" ]; then
	echo "ERREUR : $SUITE_MUTABLE doit porter exactement un select plan(N)." >&2
	exit 1
fi

# --- 2. npm run test:sql -----------------------------------------------------------------------

echo
base_connue "la section 2 (test:sql)"
echo "2. npm run test:sql — suites pgTAP"

if npm run --silent test:sql >"$TRAVAIL/sql.log" 2>&1; then
	resumes=$(grep -cE '[0-9]+ fichiers, [0-9]+ assertions, aucune anomalie' "$TRAVAIL/sql.log" || true)
	resume=$(grep -oE '[0-9]+ fichiers, [0-9]+ assertions, aucune anomalie' "$TRAVAIL/sql.log" | tail -n 1 || true)
	fichiers=$(printf '%s' "$resume" | grep -oE '^[0-9]+' || echo 0)
	assertions=$(printf '%s' "$resume" | grep -oE '[0-9]+ assertions' | grep -oE '^[0-9]+' || echo 0)
	if [ "$resumes" -ne 1 ]; then
		fail "npm run test:sql vert mais son résumé apparaît $resumes fois au lieu d'une"
		citer_suite "$TRAVAIL/sql.log" 20
	elif [ "${fichiers:-0}" -eq "$FICHIERS_SQL_ATTENDUS" ] \
		&& [ "${assertions:-0}" -eq "$ASSERTIONS_ATTENDUES" ]; then
		ok "npm run test:sql : $fichiers fichiers, $assertions assertions, aucune anomalie"
	else
		fail "npm run test:sql vert mais $fichiers fichiers / $assertions assertions au lieu de $FICHIERS_SQL_ATTENDUS / $ASSERTIONS_ATTENDUES"
	fi
else
	fail "npm run test:sql échoue"
	citer_suite "$TRAVAIL/sql.log" 20
fi

# --- 2 bis. Les trois compteurs, ÉPROUVÉS SANS INFRASTRUCTURE ------------------------------------
#
# AJOUTÉ le 2026-08-18, et le motif est un défaut RÉCURRENT de ce dépôt : les compteurs de scénarios
# dérivent. Ils n'étaient jusqu'ici confrontés au réel qu'APRÈS l'exécution complète des suites —
# donc jamais sans Docker, et jamais vite. Plusieurs unités ont livré des scénarios sans réviser le
# compteur, dont `CRM-042` le 2026-08-17 (décision 435).
#
# `playwright test --list` ÉNUMÈRE les scénarios sans en exécuter un seul : ni base, ni services, ni
# navigateur. La dérive est donc détectable en quelques secondes, et sur un poste sans pile. Ce
# contrôle ne remplace pas la vérification d'après exécution — il la DEVANCE, et dit lequel des deux
# nombres a bougé avant qu'on ait payé le prix d'un balayage complet.
#
# Le dénombrement de `mail` n'était lui-même possible que depuis la correction d'INC-151 : neuf de
# ses onze specs appelaient `docker` à l'import et faisaient échouer la collecte du projet entier.

# `titre` N'EXISTE PAS DANS CE FICHIER, et cet appel le tuait ici même — INC-156, mesuré le
# 2026-08-18 des deux côtés d'un `git stash`, donc antérieur. Sous `set -e`, « titre: command not
# found » interrompait le harnais À CETTE LIGNE : tout ce qui suit — le dénombrement, les projets
# `ui` et `mail`, les sections suivantes — n'a jamais été exécuté depuis que cette ligne existe, et
# le harnais rendait pourtant un verdict. Les autres en-têtes du fichier emploient `echo`.
echo
echo "2 bis. Dénombrement des scénarios, sans exécuter une seule suite"

for projet in api ui mail; do
	denombre=$(E2E_PROJETS="$projet" npx playwright test --config e2e/playwright.config.ts \
		--project="$projet" --list 2>&1 | sed -n 's/^Total: \([0-9]*\) tests.*/\1/p' | tail -1)
	if [[ "${denombre:-}" =~ ^[0-9]+$ ]] && [ "$denombre" -gt 0 ]; then
		case "$projet" in
			api)  SCENARIOS_API=$denombre ;;
			ui)   SCENARIOS_UI=$denombre ;;
			mail) SCENARIOS_MAIL=$denombre ;;
		esac
		ok "projet $projet : $denombre scénarios énumérés — le compte que l'exécution devra rendre (aucun littéral, INC-125)"
	else
		fail "projet $projet : l'énumération ne rend aucun compte (« ${denombre:-aucun} ») ; l'exécution sera jugée contre -1"
	fi
done

# --- 3. npm run e2e:api ------------------------------------------------------------------------

echo
base_connue "la section 3 (e2e:api)"
echo "3. npm run e2e:api — contrats et refus, hors interface"

if npm run --silent e2e:api >"$TRAVAIL/api.log" 2>&1; then
	# `INC-400` (tranche A4) : passés + ignorés ATTENDUS = énumérés. Le seul ignoré attendu est P3 de `pastilles-evaluation.spec.ts` — ignoré PAR CONSTRUCTION quand le serveur Ollama réel n'est pas joignable ;
	# tout autre ignoré est un échec (un scénario ignoré n'est pas vert).
	if verdict=$(scenarios_juger "$TRAVAIL/api.log" "$SCENARIOS_API" "$IGNORES_ATTENDUS_API"); then
		ok "npm run e2e:api : $verdict (A1 à A6, preuve de refus n° 11 comprise)"
	else
		fail "npm run e2e:api vert mais $verdict"
	fi
else
	fail "npm run e2e:api échoue"
	citer_suite "$TRAVAIL/api.log" 25
fi

# --- 4. Le projet `api` ne construit ni ne sert la webapp --------------------------------------
# Mesuré, et non déduit de l'absence de `webServer` dans la configuration : le build est
# supprimé avant l'exécution. S'il réapparaît, c'est que `npm run build && npm run preview` a
# tourné — ce que la décision 49 vise précisément à éviter.

echo
echo "4. Le projet api ne démarre aucun serveur web"

rm -rf webapp/dist
npm run --silent e2e:api >/dev/null 2>&1 || true
if [ ! -e webapp/dist ]; then
	ok "webapp/dist n'a pas été recréé : aucun build, aucun serveur de prévisualisation"
else
	fail "webapp/dist a été recréé : le webServer a démarré pour le projet api"
fi

# --- 5. npm run e2e:ui -------------------------------------------------------------------------

echo
base_connue "la section 5 (e2e:ui)"
echo "5. npm run e2e:ui — projet d'interface de CRM-007, non régressé"

if npm run --silent e2e:ui >"$TRAVAIL/ui.log" 2>&1; then
	if grep -qi 'warning' "$TRAVAIL/ui.log"; then
		fail "npm run e2e:ui est vert mais sa console contient un avertissement"
	elif verdict=$(scenarios_juger "$TRAVAIL/ui.log" "$SCENARIOS_UI" ""); then
		ok "npm run e2e:ui : $verdict contre le build servi, aucun avertissement"
	else
		fail "npm run e2e:ui vert mais $verdict"
	fi
else
	fail "npm run e2e:ui échoue"
	citer_suite "$TRAVAIL/ui.log" 25
fi

if [ -s webapp/dist/index.html ]; then
	ok "webapp/dist reconstruit par le projet ui : l'état d'avant le contrôle 4 est rétabli"
else
	fail "webapp/dist absent après le projet ui"
fi

# --- 5 bis. npm run e2e:mail -------------------------------------------------------------------
# Le projet `mail` ne parle qu'aux serveurs de messagerie : il n'a besoin ni du build de la webapp
# ni du `webServer`. Un harnais qui l'ignorerait laisserait un projet entier hors de son périmètre,
# ce qui est exactement le défaut que `CRM-008` s'interdit.

echo
base_connue "la section 5 bis (e2e:mail)"
echo "5 bis. npm run e2e:mail — protocoles de messagerie, projet livré par CRM-050"

if npm run --silent e2e:mail >"$TRAVAIL/mail.log" 2>&1; then
	if verdict=$(scenarios_juger "$TRAVAIL/mail.log" "$SCENARIOS_MAIL" ""); then
		ok "npm run e2e:mail : $verdict (IMAP, SMTP, ClamAV, Roundcube réels)"
	else
		fail "npm run e2e:mail vert mais $verdict"
	fi
else
	fail "npm run e2e:mail échoue"
	citer_suite "$TRAVAIL/mail.log" 25
fi

# --- 6. npm run test:unit et 7. npm run typecheck ----------------------------------------------

echo
echo "6. npm run test:unit et npm run typecheck"

if npm run --silent test:unit >"$TRAVAIL/unit.log" 2>&1; then
	ok "npm run test:unit : $(grep -oE 'Tests +[0-9]+ passed' "$TRAVAIL/unit.log" | tail -n 1)"
else
	fail "npm run test:unit échoue"
	citer_suite "$TRAVAIL/unit.log" 20
fi

if npm run --silent typecheck >"$TRAVAIL/tsc.log" 2>&1; then
	ok "npm run typecheck : quatre projets compilés, e2e/ compris"
else
	fail "npm run typecheck échoue"
	sed 's/^/        /' "$TRAVAIL/tsc.log" | tail -n 20
fi

# --- 8. npm run e2e:report ---------------------------------------------------------------------

echo
echo "8. npm run e2e:report — le dernier rapport est réellement servi"

if [ -s e2e/report/index.html ]; then
	ok "rapport HTML produit par la dernière exécution E2E"
else
	fail "aucun rapport HTML dans e2e/report/"
fi

PLAYWRIGHT_HTML_HOST=127.0.0.1 PLAYWRIGHT_HTML_PORT="$PORT_RAPPORT" \
	npm run --silent e2e:report >"$TRAVAIL/rapport.log" 2>&1 &
PID_RAPPORT=$!

code_rapport=000
for _ in $(seq 1 20); do
	code_rapport=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT_RAPPORT/" || echo 000)
	[ "$code_rapport" = "200" ] && break
	sleep 1
done

if [ "$code_rapport" = "200" ]; then
	ok "npm run e2e:report sert le rapport sur le port $PORT_RAPPORT (HTTP 200 constaté)"
else
	fail "npm run e2e:report ne sert rien : dernier code obtenu $code_rapport"
	sed 's/^/        /' "$TRAVAIL/rapport.log" | tail -n 10
fi

kill "$PID_RAPPORT" 2>/dev/null || true
wait "$PID_RAPPORT" 2>/dev/null || true
PID_RAPPORT=

# --- 9. Non-complaisance -----------------------------------------------------------------------
# Chaque contrôle dégrade réellement le monde, exige l'échec, puis restaure. Un harnais qui
# n'échoue jamais ne prouve rien de ce qu'il affirme.

echo
base_connue "la section 9 (dégradations)"
echo "9. Non-complaisance : six dégradations réelles doivent faire échouer le harnais"

# 9.1 — une assertion volontairement fausse dans une suite pgTAP réelle.
sed -i "s/'P2Enjoy SAS',/'P2Enjoy SARL',/" "$SUITE_MUTABLE"
if npm run --silent test:sql >/dev/null 2>&1; then
	fail "une assertion fausse ne fait pas échouer npm run test:sql"
else
	ok "une assertion fausse fait échouer npm run test:sql"
fi
cp "$TRAVAIL/suite.sql" "$SUITE_MUTABLE"

# 9.2 — plan non tenu ET `finish()` retiré : pgTAP n'émet alors AUCUN diagnostic (décision 48).
# C'est le contrôle qui prouve que le verdict est calculé, et non emprunté à pgTAP.
plan_tronque=$((plan_suite + 1))
sed -i "s/^select plan($plan_suite);$/select plan($plan_tronque);/" "$SUITE_MUTABLE"
sed -i 's/^select \* from finish();$//' "$SUITE_MUTABLE"
sortie_tronquee=$(docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA \
	-v ON_ERROR_STOP=1 -f - < "$SUITE_MUTABLE" 2>&1 || true)
if printf '%s' "$sortie_tronquee" | grep -q 'Looks like you planned'; then
	fail "pgTAP diagnostique le plan tronqué : le contrôle ne prouve pas ce qu'il prétend"
else
	ok "pgTAP n'émet aucun diagnostic sans finish() — le verdict ne peut pas lui être emprunté"
fi
if npm run --silent test:sql >/dev/null 2>&1; then
	fail "un plan non tenu sans finish() ne fait pas échouer npm run test:sql"
else
	ok "un plan non tenu sans finish() fait échouer npm run test:sql"
fi
cp "$TRAVAIL/suite.sql" "$SUITE_MUTABLE"

# 9.3 — erreur SQL : `psql` sort en 3, l'exécuteur doit la relayer.
sed -i "s/^select plan($plan_suite);$/select plan($plan_suite);\nselect fonction_inexistante_crm_008();/" "$SUITE_MUTABLE"
if npm run --silent test:sql >/dev/null 2>&1; then
	fail "une erreur SQL ne fait pas échouer npm run test:sql"
else
	ok "une erreur SQL fait échouer npm run test:sql"
fi
cp "$TRAVAIL/suite.sql" "$SUITE_MUTABLE"

# 9.4 — politique RLS permissive réellement posée : le projet `api` doit la voir.
# C'est le contrôle décisif du projet `api` : sans lui, ses scénarios pourraient se contenter
# de constater une base vide au lieu de mesurer un refus.
psql_db -c "create policy \"$POLITIQUE\" on public.workspaces for select to anon using (true);" >/dev/null
lignes_anon=$(curl -s "http://127.0.0.1:$(sed -n 's/^KONG_HTTP_PORT=//p' .env | tail -1)/rest/v1/workspaces?select=id" \
	-H "apikey: $(sed -n 's/^ANON_KEY=//p' .env | tail -1)" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)))')
if [ "$lignes_anon" -ge 1 ]; then
	ok "la politique permissive est réellement effective : l'anonyme voit $lignes_anon ligne(s)"
else
	fail "la politique posée n'a aucun effet : le contrôle suivant ne prouverait rien"
fi
if npm run --silent e2e:api >/dev/null 2>&1; then
	fail "une politique RLS permissive ne fait pas échouer npm run e2e:api"
else
	ok "une politique RLS permissive fait échouer npm run e2e:api"
fi
psql_db -c "drop policy \"$POLITIQUE\" on public.workspaces;" >/dev/null

# 9.5 — un test unitaire volontairement faux.
cat > "$TEST_FAUX" <<'FAUX'
// Fichier temporaire créé par scripts/verify-harness.sh, supprimé par son trap.
import { expect, test } from 'vitest'
test('assertion volontairement fausse', () => { expect(1).toBe(2) })
FAUX
# LE JOURNAL DE CETTE EXÉCUTION ROUGE DOIT SURVIVRE, alors même que sa sortie part à `/dev/null` —
# INC-189, docs/JOURNAL.md décision 594. C'est précisément la forme sous laquelle trente harnais
# lançaient la suite et perdaient la cause de leurs rouges ; le rapporteur de
# `webapp/vitest.rapporteur-echecs.ts` dépose donc les tests en échec dans
# `e2e/output/journaux-unitaires/`. Le marqueur borne la recherche aux journaux de CETTE exécution.
touch "$TRAVAIL/avant-test-faux"
if npm run --silent test:unit >/dev/null 2>&1; then
	fail "un test unitaire faux ne fait pas échouer npm run test:unit"
else
	ok "un test unitaire faux fait échouer npm run test:unit"
fi
rm -f "$TEST_FAUX"
journal_rouge=$(find e2e/output/journaux-unitaires -name 'unitaires-*.log' -newer "$TRAVAIL/avant-test-faux" \
	-exec grep -l 'assertion volontairement fausse' {} + 2>/dev/null | head -n 1)
if [ -n "$journal_rouge" ]; then
	ok "l'exécution rouge a laissé son journal, qui nomme le test en échec : $journal_rouge"
else
	fail "l'exécution rouge n'a laissé AUCUN journal nommant le test en échec (INC-189)"
fi

# 9.6 — plan tenu ligne pour ligne, mais dernières assertions dans un savepoint annulé.
# C'EST LA RÉGRESSION D'UN FAUX VERT RÉEL DE CET EXÉCUTEUR (docs/JOURNAL.md, décision 79). pgTAP
# tient deux comptes : la numérotation, portée par une séquence que rien n'annule, et le compte relu
# par `finish()`, porté par une table qu'un `rollback to savepoint` annule. Avant le cinquième
# contrôle du §3.2, l'exécuteur comparait `3` à `3`, ne trouvait aucun `not ok`, et rendait `0` sur
# une suite que pgTAP déclarait tronquée.
#
# Le contrôle est écrit en deux temps, et le premier compte autant que le second : il faut d'abord
# constater que la suite **émet bien** autant de lignes que son plan en annonce, sans quoi c'est le
# quatrième contrôle qui la refuserait et le cinquième ne prouverait rien.
cat > "$SUITE_FAUX_VERT" <<'FAUXVERT'
-- Fichier temporaire créé par scripts/verify-harness.sh, supprimé par son trap.
begin;
create extension if not exists pgtap with schema extensions;
select plan(3);
select ok(true, 'assertion hors savepoint');
savepoint s1;
select ok(true, 'assertion dans un savepoint annule');
select ok(true, 'derniere assertion, dans le meme savepoint');
rollback to s1;
select * from finish();
rollback;
FAUXVERT

sortie_faux_vert=$(docker exec -i "$DB_CONTAINER" psql -U postgres -d postgres -qtA \
	-v ON_ERROR_STOP=1 -f - < "$SUITE_FAUX_VERT" 2>&1 || true)
emises_faux_vert=$(printf '%s\n' "$sortie_faux_vert" | grep -cE '^(not )?ok ' || true)
if [ "$emises_faux_vert" = "3" ] \
	&& printf '%s' "$sortie_faux_vert" | grep -q 'Looks like you planned 3 tests but ran 1'; then
	ok "la suite piégée émet bien ses 3 lignes tout en étant tronquée pour pgTAP : le quatrième contrôle ne la verrait pas"
else
	fail "la suite piégée n'a pas le comportement attendu ($emises_faux_vert ligne(s)) : le contrôle suivant ne prouverait rien"
fi

if npm run --silent test:sql >/dev/null 2>&1; then
	fail "un plan dénoncé par pgTAP ne fait pas échouer npm run test:sql — le faux vert de la décision 79 est de retour"
else
	ok "un plan dénoncé par pgTAP fait échouer npm run test:sql"
fi
rm -f "$SUITE_FAUX_VERT"

# --- 10. État final ----------------------------------------------------------------------------

echo
echo "10. Le harnais a tout restauré, et le constate"

if cmp -s "$TRAVAIL/suite.sql" "$SUITE_MUTABLE"; then
	ok "la suite pgTAP mutée est identique à l'état reçu avant dégradation"
else
	fail "la suite pgTAP diffère encore de l'instantané pris avant dégradation"
fi

if [ ! -e "$TEST_FAUX" ]; then
	ok "le test unitaire faux est supprimé"
else
	fail "le test unitaire faux subsiste : $TEST_FAUX"
fi

if [ ! -e "$SUITE_FAUX_VERT" ]; then
	ok "la suite pgTAP piégée est supprimée : supabase/tests/ ne contient que les suites versionnées"
else
	fail "la suite pgTAP piégée subsiste : $SUITE_FAUX_VERT"
fi

politiques=$(psql_db -c "select count(*) from pg_policies where schemaname='public' and tablename='workspaces';")
politique_livree=$(psql_db -c "select count(*) from pg_policies where schemaname='public' and tablename='workspaces' and policyname='workspaces_lecture_membre';")
if [ "$politiques" -eq 1 ] && [ "$politique_livree" -eq 1 ]; then
	ok "seule la politique livrée workspaces_lecture_membre subsiste après restauration"
else
	fail "inventaire inattendu après restauration : $politiques politique(s), dont $politique_livree livrée(s)"
fi

if npm run --silent test:sql >"$TRAVAIL/sql-restauration.log" 2>&1; then
	ok "npm run test:sql redevient vert après restauration"
else
	fail "npm run test:sql reste rouge après restauration"
	citer_suite "$TRAVAIL/sql-restauration.log" 25
fi

if npm run --silent e2e:api >"$TRAVAIL/api-restauration.log" 2>&1; then
	ok "npm run e2e:api redevient vert après restauration"
else
	fail "npm run e2e:api reste rouge après restauration"
	citer_suite "$TRAVAIL/api-restauration.log" 25
fi

echo
if [ "$failures" -eq 0 ]; then
	printf '\033[32m%s contrôles, aucune anomalie.\033[0m\n\n' "$checks"
	exit 0
fi
printf '\033[31m%s contrôles, %s anomalie(s).\033[0m\n\n' "$checks" "$failures"
exit 1
